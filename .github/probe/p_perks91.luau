local PART={perks91=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpvTA`0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^(AT1bV!wN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caT?C{AYy>Z#|31g*EkQup+YAfAlzvh5Q)k=v`t7T0Z4EMQ4oF1RA5I$N^?bd)MXmgU$^Tn%4G=zjwhF<8`}{41?5^}NH`8X-%yn&vA57csoBy|8Z_2o5tqGs{Z$5R~*skSgc0AdpNoBV(T|!OggX}b8`7x)do0}<Jq$Y0U05q8t3AUy^=vGxnVfueTr|aCGrdIbFguf!sp{$8Df?}u5?5Us9?~`7uCVZXGJ-=hfy3aa>4Es5?LyB@&;E+6^E)#4C1wzm7<y1yNwb6cgK#@>hJKc8v4HGve-!670GCX1WU46W+U0dDetDVmCX~Yns*UDQVEC`bcS1PK>&^dMe4g0-gC=uy@LRJa(ZD;2&mwzs!pUZVl0w+t6;K}yBesk%X{_`{zJfN|lL1RG#8Vd^0SWpo$yc^hQvu|tuzfN9VDVpGAdr?x3{CQ<~c)+P5gUfQS&6Q=%b*=JB`G(4a@F&n4y8T(%wQFx(+5ZeO5wD8tv0o}Jr^+o>ZIX$^v3$+!|Giy(`udR4ai@AGmQbOs-{9_BA-6;XRU*BrOzr#4lHcn3a_+mRf$vvDtV(;~N3FS&w%;F%75<SLVi*Pt{`3qF@B7GASKEBS{X(~HAHTQO>fnPY4hSfqfWwi10tyiDz`_KA11JuM0S-V=dB6cl0}h9TqAjAiO}h~|RNUr2^{#XR1t8$4xTU}b=u20<Yuw8ylIN0n^S{??&OhB<gu%eKl6`LX?YEmaM!VN3RPNl{_ux;QCyt&n@79de>#O*kwFtBtfpVuV)?ewqY5ual4d657`CK*KXJ_|Yj=&b^K5@`h2YbKA5{HSze>Gd8i{pL6PB1r<3OYCkog`EGDuotHW<<RzBTD~(%GQITR+{mTigyvTH*AM5n`-JBdl@zd%*LwE?;v5yqkKbuNv<mA|I>H8l*g~LCyuj|)9FKISNEQiw5A3jr78N`fCGXCi35R!gsJe|YQNNZF$<=C-Y}86di(nE+kH@?%%58ZxyQNq&-7e=x4t`b*1VI2-;(wBFVVJ*DSSBtWz;vtVH+<u=XHh>8jXCv@9F(>&&H!B#0hVrm3ItukVs@i@mjNlQmOp1R!U2n!q4y-N?_{0_X!GG$FO~ZLipaRu-x~C$LpW&<SEOK@jjL_rAx!@*zK+=gnsSYI;KuinJ8vaQpnM)%!R7RrgVkjCNJj{M|>>`PRTEzi;K)8=n{pR`au!2;^*AcZ*|L%+wv}UPvQ>E5p+e!{8A{Be}=2{`NODUz2|to{hF*YzOB{fr5M5_<xSN-Qnrq~jFmwVfil`D(&K%_1_fNn|HZxr^Rf0Q<E}q(Oj{?Xk9>`F+jDo+gNSwd`#*UTcF?^!Spipl6Lk0&>QU9WxAi_`W#$Lr(&gPLxnCVug>YD1pHuj)Ut3+v+IAoRD`s^~Z;sjXAzN+=T*)_c!cE;!)FcK&>LdwB1n3g5Qsv}{Dqs<!WoYAJAs{Ew5?7hJvP)ZSc8&F7f%peVvaw7^=|T1z|KNkvhCXdAVqnoK;d(S;Y=m^2!tD2y!-wvk=1BM5<7Uv~5+5(aOD3@4QIvJU3!$0IZJV+Hp<w|-k<ara=yKtGA|6nfkVq6BY>@Fmd`*)^vnnDBNNpm?Lb5c^L`h;!Boe|6rht?X%ShhDKtS+jJkLdJ?PBR>UF0TJ(vot6tjMSc5pk)|tP2E+AU+R61q+V{%`gHyi9(D6K+O=T`@s@Hpin7gWMpLMB?6Qd77AfO5yB&NAd0;}<RjWhL*qeAZjtQLN*9icgu0Z8=o-P|fWa;h5HYn*2xtQXGLfmZ35Ar(_&kv(0^yAj5`nx*tc&lvyLAu4!?WT76-22$g~S+%7wz>okYJS172k-lpafyVHf6#aGZ0oGOhK^0UyZC7VR$;07&p`9lF5-W#RrN}L7qmE#zrwH0Wzk1@<JgQ9%9OiBU(JU5-SV_qAVRt1*JMrN(rK9E)NcdhseSbfpjziacHZcO^}>a=n^@dOpi`J7>kR<#QVkyu>!+@aDf`wIKTi#YUt~gZtKh2b|Ig__9m14)&0so`*KtGwbS%bW_c5A?QKgc`uy29^@VWR*{O4Wk4cuhxnHN;{ITn0jbT-Z1M_?Cw^o^Eb``g8VbcVi!+R?^OeRksWcTa%{Y%Ykqc-cFK~;W0#MyoLtbHqUy81LrT#-xR_B>f@-Q-`X1JZk@hWS>?m)ufv)}W?vYAOK~`5&+cWR#E~V`Sr><Wb%`@212>iqQ4lhj2LhB@&lZR=Xvz;;()3&%R&kTK>2z)T>b5E1|3$KmSXb)%nB%&wZ0f%^bM7_`3TrU+Sm2%ycqgM^Wg^_K_gnr5kzfxnB~wyA}oH>DCCvH(L)zO@Jmq_>(w&hUzGeAG`kZw$HuoeNSE8w(7R?b^5B?bPsUu|DXL{dAnPk-PQl)OWfHB)0%fADL-&uN5r>#A?m7~s^B*pfJCG?5jetStMDKWhDq{r)6v%7#8D=cer;wMD5FtjA|y_v+lMBT*x@xKv-S6o_+!55)LHw-yuG=*zirhRvd59fmp!J9VnKeeiKgz+-KL2+!SKjL+{!#z$FHmG)>l_oQXINFck2gN((E0up|a`;D{Fo{h$!BJjd0rblZiTTvz31RHPy8o;|5$!7Ism}HuCm%f{j4bM#kcFB2LG`dLyetk>X-Wnuw!16V!xgf`Tq>BmG<DQ5?VHmDHapm-=+Op>^NF{noDVd+!B&m0LAe+d5Yq29QxNvyujhPa2*CHc3Ug*RXX-Q1-dKerz8_-9k>LcwLEGcVB=YSKr&!;Xd7j&3d<KIy>;XXaCx5dh7Pf3g1eOV+FO*+&40l8O$xD(IkbURrMG;<!0}6QC#BePa!+(?rpgWzI@dw(xhg^3C2;=v?4PdndCr$9bq7B(M0kbx+0S@UR7}Ux!#15)^7(K&K(jgc;oHO-=xbL_B{t?3pqh8b{?KyhV<NXFqZ?G68>x5yvhBJsmslTsw*8#tsJ}+?S86lC6!i*ZfCiDB@NuX&fd<!D0VPXvbqwe>fEWrF2lAkdpF6u8AGSfMa0UMf<9NTTxb5z4<B2Fu-iuUS#>!ecp)|^E3;*(fXdW&Kl`@4t8nGoAhj}Y`|EDcU|&iJklmTTGv^w6FM(-oCtAP+k_J{tfuYNHv|tFnSmB9r017AxNF1JRKhpscP~cTIi0hQ~sdFdiXD<a4&c6$vd-$}!3-1Po>chf9glG>9Jy8dCSV(aa{&w6=sd%M9($*RFQ^&3SwQu^U1mw`gLczdXmTmXbhmA4h=KCJgch}gH6qwfo=t5;-Ull(03;AEug-8GdcDblmc>cEK{I}`)nptx@xj|k0FyHa`o4Yy?XiL9++W-YLR2&B=K;Zx?yH|B^-E#-O$NTh`w?pTxPHC7l=VkgV+pR;9?tAZ8QfIGK9QtWG?Uml{&kRz~p-U;jjC=lf=U<mNxAT`Nv(4UEGgEu+y&kc0sR$7og!vIt<JJd8jL89KPq?3;C(M4i><-<WzyDoc?^XGFvw5>-?hm~|7aWf4e0c$><gl^Gx5!1peFsr45;|kc<vH~dAu~Ca07c&(+z*D%LBB1mP#h()Z_NCwOC~S-mD*2@StF#IwVP-|y=8IJZj^2=mbjbLO;cTnv+j1J&0a3)-v7ep#+h1|^A2S0Bk!rwG-O`TJ%^gfwdqQn9E6&$9$6l4d%w7dw$<D8oTjUGg9C)zzWfX&+rZ!aB00m1G8xtUCeXn_6E5_Gk5@zG7ga$0B-LClmgqHAuqkZZD)nyis}?ot(tm<JagdpDrnNbJ=<r@sZ@nthUPqX1s!X9~t5PgKG7~3Je!8xSf@C42xCu{Gl3r7h`bE+1xyS9k+`aB`vTMuQ%t5BUSuZ*ORlF4b`J24+?grSfAB9Rq9i0D7B&|V0X?V`zyY@bOmbA-$%~4obbzq?Z1t#7c>aRU)WzU7~@<FHCyxK1JnIEsm{@yz$e=gmzrxwXTPfgo<l;MS_$cp24b>9#DRk?3&J<gJe5bbi(YBsM7CVHMgfB<<}yW|c!`){TUxAJ4UyPF?fEZ8<7YhpyoiIEceB?_BeHZ-myi$X?;m=z2S2pcglEEx|D8RL1JuQv*8aA*z=?En}4gUu5f)}qwia#gUMC`ielt@cZ0Wb~)sKoHC(qSz)z(xqru!jqomx!2xvnzFIOKC9jehrU(C2#B?|%S@ZP34%kE`k@4wi!{DJ$!~*<l6wF8Nr{;$h?g>Si;q;ZP%5!3f}xRA5jn+Bq%3}VtP&5Da0v;C3dXw6{pRd^7#J7}6YYg?;<iCsr0m=Eb&}=Hm-v%H*@`n={*#5Qq^C+DMv#)EOyH0zDk`AJu1p3KH;9O<ny#AOSCb#nE~yX1MT9<&Eg>o_I5!odJyNi2V9D?Gw(YSfLX%PTr2ds58&6+-latX65~T%2PT%V{ZXQ{GWs!}@2niMGc0tiI^$+6eR!YgUDN71k{T|WEj>K1>ONHl25Xz{ZF6%=<1s(r1^X>>-Rhg`%%VVsb@xRVx2TA@QX*phyf@E-6=`q))(2|G|1`+$Qf~CTK6cG`hXSy0m48;dQEMDMhRqr6|>_N>6qDkppY2t(Ag+wGr$5HVl=#e6<iHAij)a=SEQDbYwG2xg{hY6Z&P>kLZEEcsIu|Q3u+9pzA!XbezI;ju~hyvlVPm%FhCK*KAKyqCYBt&uZMN*`>Dphgg(M4-dAsDGyB;`k%U0AwY6coh_)w#Tt>(Yt1U|cdK1*vC+kx@j%N{rZvNDR-2NTVQuMQkjYn@x;(Hk-|6Wk-S|@hnOdE}V`;g~}+XF3mVHJTzPPv`k~QPUEBqt%T9A7&{TvgN-L;N)HwWik^akqD7?vWztw0pUq~oc{VavcOwu7!~>o^yLiMgu?@+HY^qo!EDwdJBr-CXrFViUHI^93-$5i+YW8?luOIn1C0mC(BFxgBF0hndM~ziN8*fN@21Q~8mKTR={%2i}HOFa((`klCWLoPOXR}4L)>`w(9;Bn8kpYP`4MAm4FOF*KR<xm!5S%Jqmgcg#tarIgY#zrdd<LQDSR^sU;xY&6WFivG;dm%2I2;ezx-}#rk}{QGQ{}o)eA2QYfG*WhCIot(r&&7&A*Ih8bhf_ivmqXy1)lgs4Jx?B;84S)Coh4pK^^otc7V&$p>egUSV2xeaoRF7NZ;P*a3nB|kzNHgkQN?C1_lB~IC~AbK!qNPNSJ^tn`;e179ue`#7+-jmBo}PWm71Tt0^|1crl`?UbK8WJto)-dM%G>w87))P>7KC=&bnQ;czxc3P<(Qe^f-7DiXtwPPWyk<2aGTTqQ_|DnJxAh$hlPbl}O1%vh<S_F8p<CTQFnZ-mc`*vW{llN^{qeAe!_5za+kWb1Sy4x~8wNDd7Mi(qi5hDJtUVhlhd!x8`l!vjV^P6(ChnsdrfV^eoXl%C^-<H;!Yg!&US6ErRDgMpxt0Xb6A#-P<AY(>PSB61>PWyFX^f;3D62nOzSI-O)r#22-kXfH}RkzS&9dA75*(@Cq6a@MZm#2_Q$)Zk0*W$DvLMa1A~o1mB}ILr)13eL#L;0ei{<fz(e6CjXEnU>~J5k1KG50y(nFbx<e#Kce!Fc}GAQv^kcqlfHKvqO(d@zIDAQR9Npn6R*DY2nad1)wl6Ac#$kB`psmayBSzWLiX!>7)Hd5D&|gX=0|k7UZ#rBXJb8B8J6^Q3DAFSXi>GW$6Tfk&cvH``(?vfSNDjp+QDCOM@sv14k!u#4OahXiJ8N7%dYTreQ6{*j(#Eg{#Trb*Z^QvO`sBm=27E7#SWgX+cBc5y5P7lazcgo0Tb9E*HzH@(7|gIh@DcQ~VTqSEi(qAe<m(x_KTLVujq~V^QP*1cD+8Nh>Nxa|sNkNHYim9jhCbPUkf?;i6Gxp2kTJ)V38Sf@K3?7RU>v(cp5qbdWHdCo^uRf?egr7(1QR$8u6RnA9}VAhAN{O=tuIX$6})L5mm!2xzaATwoGG)7mq^BGhFiVbH~uV{7>s-Q6+Bf?#+^3ji2GLdF9I3kk)C0U||$F_Gy4c<-VwE;bv>Mk6<}y{N>tDNa-b04M^pFaR7J5)S0ycr+YO^f>W8wBd*p4A2C`Kq(wlQ5ho{Y7{|Wga8I05C8xGrDa(fzgkD_+0?bBbZXUaxFl%8D%oraZ(54e-PlgEL@JtS&aDmZ(VNy|13zL-T4g8h(xGixQdDz-P@&5Ulq$qhKLJHL<JdAG_5r57x)TNmI3G2dY!L{7D+C>mLvIQAa_khIZK=u@LCvY^S1pwrXr7badY%jDgZ;Iy7q$IOYK>qDY_PL!tWe)ihZnFD(AY^CRBw81sMJ)H7?@;AsDwo{|BC+*M1F))ku>5iwM0B%pQ5*)C7NuZ0;uszp_={?P9;16>SvT7BSM^zlO{sKT9y91AkzTp?f}aW8^2A2bI;GRQ^k#feGqs9s;?@XulH^iY=DZ|xJo>gnZu;;K$aVga8Gf-EXPN(rJ^fz?95>5-$0Cc?-2`=U$N1YFMN;)b3jxK%#O(S|Cjg>^Jj2bg6B^qsyk^vRN?#XpHkoP4mL>$r}IquJ#B{3I^B|jkL-RQ88&LVivNqibK0HAimzDIH1X&R*b@E{d9McOuVv2&UFUREipZZoB!ld%E%T6bi`kGsw_k^2SQ_tio{I#O#4KZYfA?Z`YOyC+pea}7f4tJ_+*Y1SgtEQ!?%Fb5d7EAz#E+mveid32|7(V9PGHFw^R<R=vBY|Ae%4_Vy9h$Iaub+4z)6lQ?3`$zS8(b2P)t<jch-r&J4P;oCypf?i5@afZ^}d!{lrcIsSbzIK*#r9t7><-RgFU8VuO|d*j&4F<mJ`{2d%Gn%yjP!4;Q0xGRBiC>k9Yd47f-ha8RZQLaj$>;9QHctOd?mKnpIOSG#5^+j)`)9(uiQJ(A?t*T6xso-dUSGlS#jWcDG~d+X)7c*#>M!^@FvbxB82+z&#4NXjroFAkdFK!iQ@PXXSTpYpvbl1jkpBLo&H7{V$TuEV(kIW~OkzJXc8vEZbkOz43p-aLOtb3kzn&IOAGA}g=~K{=nQ?VD?>NJoaS(t-z_D|>tk0)zGFvD^@{djv;)+W16sCipX!$Fb-GoInc^9x6G?b31viNUy?H)6S(ddqqnAfjz*%oPvv2{z$9-BXCw#3<6oOUzJRnvhP5&c}g>{vLcCkB~iSUY^qd5b7C}>Qhnel%~lgbt{K)~$Bd^Pb-bGS>L<WnH|V%Bk<~QD@>I+9$i2e+EvpQC9Y1sQ<rOy6-qJqcH6D_1ltxXidT&eI{#+oh%bX7J<?RX%SviSz*us;YucngG(P|#|)N3mu(MU~oIKmURhORhYmdj%Nop><K^kw4Kx9JX#G1t^mv}bC6Ax`+BmAVI@@k`oWY}l#%VROg77z5Dtpo3N&E!IN2Lxv+h_2lCe^=4a-n}A3u9w|sRWe1zCp)tpTE>npnflWgK@^;?=j&>|@N3Ay$Y5y8H(S%jBFUaG!;hmVt4EVWE`jafX9#%6e!@4bKdjMNG9P;d(i>$UeB>SH5<NSi#t&c}qwq1;-C-6`8k^jQtMm<VN@Qo^_%V>nBAh;UUiMhu#21*rEhzW*pU!J55%-YX8ZY*x<Db)b^8v@MZ0vl-uP4cnPDcxGWtwE9i;eQHvI3ljn4j;gdIQB*P#lC(};~}fS58ASxL3gR`TR1km6<!Pb0^7;vyer#$x%B+N(OReQd-<y^kyI@~;zUW0JAg;;o!!1kc}_>3B8@%fMC&pl=`?Pz|C!nUmS|zVOa#nWt05RkSDONZW$&P<ViR|gmjQ+CLwny0<OrL^MoU^vb#g}%lO*EpHDQPs;<?##H5VV~>#tSzs9dD6_j;abj-I*14>2`;`Ekt~J~&3=g+j{{shKq<D7}ujSm^yp9<~Hb6A4j|D#U4kA+$|IxU1@Ef4nSS$v07RujU_<jWz9kMxs{Ke(=aY(sV0QOf{eQ=p8Z|y~W=ya8f3?>ouzFBx<3$Blh>j{*BmD)BgOWiAIFTmA#D9?F}}3Odtyy*2zuK0cy%{Ta@rtK{8tuuzxP`<ETjlbK+r1t}G<hG(O094{kPI(?IpfjnPLloMIlxtcFIcu4z%${=()DJV&Q`uSYKhemHIH;nHyOHiQnV8HJ(->HLdIFibq42tqO4NCD#vj(7$3`kaNC$UWE)4~;XbV;ZVpqe$0SAl)>yY!Js1tA04x|0Jci*=k$kv0HfFPsEx@)vUu!$wZOowey0~6Q3H3kqYNU)-q~60NtjOa`BQ;ifFv?8Uyy)Av7kx_Ixoz7b}SOaok2jFgA|)!qXW8YQzZC_2~F2{A1eW9e|yFjfl{om*^}|6$@!bM0+q+Fiu*w0yVv%=#$_Jv&X3CLDwENQu8GkG$x?oJL$Np&DFk~zd<B}%&zp$+v2m3KU)u3%r%?sHIh3kRp8!1073bJfm?gHJlMJJ0HU7yXRv`gCj*c{oF$a8u2g7A@6vUqrSn5#+`*-7iu_Ow=Jag5>PB?XMM|a>2GN4({?I2N^cJaZ<;Mur2q35^N)qb`AXG+jKkuuVKrrMrIFBc@eP3I_iKg_k143HxU-UBckV<sPgo+qL%$xE|UWnViD`)+BKTq_7OVmSKmkg(Yw?M4x+y!D$^B;#ZJ`|G53y9j@4eB6c-sX!oZ5<(ZV}L_~jM@FdcCWMJ9I>YtTP*3^?GWsNBmIwr%OK}!hRXISPV}D4fRokcvJws^ci#V``J8_I0asu=l&JKvd`x^zq_4G>K&@Bf8A++9G>MBxPDzp&{vm&*@Y71b>q;3@rqa~-Hwr3Bs<qce_^+PXnMPZaVle2YT?|?4Qg~{+yS0IZ#gMkStXHy$F`b64H}(Tu{m0jrWSTHTml))w>22UlT1svMvUVK+dA@O2%XIkFsw5!VfnIT$IV|j!lJP1Sx&y^;n;)nrs5m;9aSRE3M&f>2C!x<u5Ol)}7D@kreH?Go@*hhY9fcc^jzR&tPIhY5#ZD?23q7o@c3IYTz6>lIRRS$2P7Tv0?%W5ln}ctBBZB-Z+;#2G*eS_x<P@HW;sBgj!a;H%bXIHG-`;UF4eWH)v9g9cPP-T*y4SFSQoUNzSFK;a-T2kXw>RX9gV%jNC)j&%TiWSmxsj8<laRmypPSOvsx+)#Sb7c=7$jA6)P)x{|3VUow$tE3j>4HIUKPrN)M*Gh$1^b?_pp_wI~kSCCFJiyelNRo0_!^oP`|5RwsbETvJ#hI`v56r{>3dZdayx<dwr2@sybb*;UGutO1_NC=5H%c!d9DWEk_G!eQwxRV;cY(P{BGW@jcV@v5j=1HgYV{e!g<;BSN#W=L;|>trZG8mfiW$umy(EyO{JAh<iL&j}&3f+Mkr+DMDr=>+J7MZCW*XA8Ol*PYjlGLCb*Tag`2aQ7Q=Iz`L$G2lhk36iZ$ui8d@KY0a=<LE=Nq;TE<xp;Xuy#(UIJ8t=a9*yF#E-FS5c8dQ(#@d{<Gja7sK?MF!4u}x<&OMxcrbmJP<k_f2G6#qazJ%3;f0i{*TAcfpJ2_+{fOL*Pk9{8F*1%5rH{PW6r$Y<FF`8>Q%!k3f)weIJ9mm7vM_GYa#_2_VOZ0;%_EHrDO2-TPi>7sS6Mv{tFy-9N9Yq(;o<uTHO^rn#YSruJ~$vQ-vTG&NfvyWKd_;JTzRiuNP{Pe}~*=pIf&8S|w550nFq5c$=V=`7<kKI*j<?(f|HC4hPAew-XZf*v~?RIl+ZjJZE8qhYZ?e1EseE%Y$0wKK%XXHaY?`=_Hzst44)yZKctNEH<ro`;WFvRFYX{`~4S~t`QJC8~EqBF8ybVi_jNuavutX7>6+d!_`{TZFDYumoS{LmgcitnzM>!i~N7`O4B?=oY%Q)Q#%`QzCJVAY*gkzE5u;EGaArVWbZT>8UWaxh&di*}itivS;)73L{NKajEE{gH;mBxd33)sq1^KUW~Nl;KN1p`~!ch7LY4E!T*gIiSergChHFzJD7Ku(q|?x_2j280$J1d><o<<_x4HoX!_#t$4l$1+!)KT-NczIK1x`5)jcPF-szB`6I$!R1ErMqTkmdgUtgHGFaIonoIFO=a1u&fDKjX!7_>+?&ft9i~<~l@@{1R^p{NTb;@^!RcJMZQ#HI3+FoQ7L+L@z8@9?uQ_@`e=@=1;`i>99x0sz@q2UAVd<KG`gutaVkA&ig94xpXM6BxB|MmyXWgsmc2L3`IFtXoS48pDHK(b*Fx&(WykXxR=J2<G1Ag>QYFM?Rj#R^^ly$LxO4g6orNvmQ-f#xb~d5)&Zx&NWfq!i8h8tBpgA@1YDo$cJniXtwoRQO0geY;jcVDra24P<`^5-dcp($i2#NA0nA&B<cRkeM=20YDaLvc$(|>q#x(3+8x_|M4ZbYV>^~!>mHyA`jM7DUx0vLSR&`cP&DHXVd4nCDYouk6x3sMbTIK_C!rA7y2@C5)G2UXr%s+j$g$dcCcaMF@j5Sh;2DgnjlH}S0ica)go6a-GR)lh7K#~ME-AP@@h4kU3#+_{=fjjMvi9rJZAzmr@A7pMU(}Ln0_PHIBoADM+FqR(5R6(SFY)1P(#%s{7%OEuYUNF33>Y$hkz_H0}QoN5P6`)zr3xLdH#idkUmuy7v&jjBEx9+8*N_S{1iPHga|t!uMx>cR@)kU+AdjXf0tsyNC@=3trGc36X5wl2@|GRa}jiQVcvC81w$O0gio~Q8{tKE>vm!3PViHn99SWVZ$*`JT5T#IX_@YYqsVyXja;u*sZiwKMHK*E20Xat4&Oy?icoyr1~s8H&RADp-;&O{gfFhj^$|dutC)eMJ+Zv3Nj2r3%5IH;X}5C&6`KJ4S@4DCw8DRRN~P>EiJx2(+Sig)fZJH^Ln|M735RFOizy7a`re{*>-7V@{71=&*!1yB`=VU;F*u*sf8s^%=r-6HT@}&%mo(G7=LWt(bf57JD7>B!=+*OU=_f_Hr4Z!m?mW3Gx0VlM`k~-XelNmG^XVIqx)74igdg%Ow2({?i!4Dah>ZcJp~Vr&WM1cRB|(C6YXd^@DhdQbZlpo;lMc}@0Npsa=*1UEet(}8Kcz>20PrMJkYfEsrE!`)QJ}~n01&PgU~(8MZ^M${Aaedq22HGg@aPZ7nor{cD@*1rb26f*->+v?#b9V{raLlX&?jI=79Tp1Jr4s8S?t||xW7~9giRBYd~e%F@kX=DlnV9iN$&EfJE7GA{XL<}NVV`7Qeu(sY>3#2?LzF&SOm%>f;;ht)Do;i?SaUb`5-lN--<q`Woz0cy47f<=jAEgmVr?7Zi@%bebjehc(FozAbVqVqUPa3<^1)<3i|JB+Po#7GzlR>)b`IszZOEoa@s#Ke^G8`snPm}-sUwREA<ne(wfmMAvt&;^j`t!enk=ee$HIJQ{oGEMxJJEvInblE6XL6G{-03`Gn5T&>3P}#tMZW5hQPo$kAs_WQv2^uR+54gR(rJ;f3soraCV%?|#rWhB&CI(9>ULJSj=TX$El2`fhE`74}7jQQA`8z%~Kgfc1HR;iD&2J&e4&VUbIBz;7a>*4?^0VYMs=FOX=E^%d5YXQP`7phPoZ5k$nDOj9@??2W<pbea%*zhGp5^RdSF3uM{SSkok8aen^S?oA!LcDT07m23TQhd7I~$a19y(oC?_EvqP$I)gWuuBoKggr4bUu;B+xLSY~=u*}{tzYP*8={Qdzrg|AMut!5Q<Zy#YUb#DrbxI3CrlMO}x>a?V{6oAmRq=gB-H^gniv`LD(qc~hy8sof@&_U{?+O7j9Dt_3q@B7Tq6`pCg42W^&hhv>6YFqYLlcqV4Iu5#uV`oXeG{KlD%TcZ{B*dZE^tXdX9r?GyRIOlyZhg(M@=*-$ExMFiwACJl|#I?kfdD_w&bs}Vl|Nr<Jeh{egteEzUXm4P$YR6e!}&T$g<#giI!SJr_HEzs>fkbH4MxM*)($z+oap*V|NtWFeG87>tpevo{T2{*3Q(e5*?1sQTM4`T#0c`bIMcw1u4Y+kPG(1mg@8_x9D7<M=0;G*N4>_KhQ=%1N?0cnKoviY#5=P6E(&9Pjn?sPd4E=?*_~P$Ewj-apAI0?xy_(4`3ZBs2+JuP12MUg#jNhx=GxX9`IM0!v{d9oqqH?LP3;r9X&mo%X6kx@E57XAo_}xu4NXy^&+`e|E#T(w#-B70e;L>eAzDi28cpLj&2*^o_8k4h1tKV?ByDoZ}}q@N&*yiCkKiO3>a;W@-FC7r0pD;SA5q!h(NV@a11QOxPcs$p=nRYeTYE3mtro5^Z`uW)CID-aB-I+D~EKLQR{Y{Dy~B;^P%x<TVU^2>ZJH5(g)$s&oy-KsL87kM0aEc5D1VNLq+IYD&T=AaCG4-z%v|OqL$SQB8>j^q2vioaIwcSrUt>GSC2{DAnGjO)$f49Dx^X>S^Ydz?}VN?uSA}NoymqL8ioSnjH(B31aT-m)54TdWo%iZ;rJg|1Nv;Vm>nVvA~(qo#%2<!cu+Ph*Q1^&lG0BC<?ojo(&<zbO$nAVV0rP70qGUCM0Btx<$xC8^F@-*`7IfP9=A9;9u77ZNZ7lZZ5KXkaQ4tCi89Cw`oc(yNJ(hVIeN6+n#wY?#fY&0f?=BAZxK?@TrNx^N;S<wS{nJJVXkUSUlQI^>3xzeBtMd=U!;ZkvLGv9+hYpPi|lCASv7^3J}lPz`2ZB8oPNZ_b`0yA1{j7SM;?ii3cPStKjx!%$@Fh<h=AmoQ0!{bCAMz{BCU1o4bw4L(qn<)2)U^CS(*~}=wCm^z(Gy0=pPD1)<Qz2ynFFjJ~6GMYu+zjGpiK)rhg-g0l%<DRtSzPj-Q-q{2e`XQ(|cv@GI1`gfF!3TFU8y-_W{24x|5K3oNT<@CH>9g!VtA8d6!el0lR7V=)|veZ#=`DX@0-h_?Mi2+dTeMtl5!#*HGM7dhX5UnpZXlxN+!dex7Fn^ABK+p#Pp^wE2Qv*2xdPN=z%N!XU48C#WA9rHuXc;|hd+dRyz64Y5GZhYF&F6LBzOBI)iHlOl%dwL>%-V>L;C?q78TwV_>Y)_!(JaOA7v6kXqoSQGXLG-0<KgjgV4ZTAP5)^$TNY5GniVe7y{IR!B5-vqbOMGC%u+^6U63O{Ruc+5V4>wC<a>~lX><+I|c1>hSYLo#*+tklO51ZH;y{J=55vNdzt`Oo7*m6+$$TI|d)hp@z+=C9(()|X)JssVeR}5?j+PMiqtX=sDv*Nx&mo8t8m}PWrZ$Zy>xenf1TM@GVkki`4X?g9>zIj0y|NUsemc{eS>qNspL)b#aeuM9F*k)(c)Nt?+`rqQm@v9+Xqsav2CtSlC=@Rpw1Cm;wgFYOr5u&0omdN%ckPTKr7*;S6K>}kBfsAM_O^RE2zyQe~epd(9=)Bhy)uK>50Voz2QjQbQhDVGC@|Rgb@d=Rxz`m7WVY(>g5HJB1j1+C)X#0DT90-+j^T=<hlFXn)3`v^t^|*?kK4U?3&oh(YFXj`#aVKPECh=DlMCoI1$Ad<#)k6s70QZ0HGI5Pw-nED~B+?kU^k^jwvUG5u37&d1s3{Q-U*Msqfs<7__pUh~?WU|4r*uNP;NwrK8P}iF**zGhBK3iw!9ctY<*(NilKG|5#SU^h9)4hyTn$3%lLJTeBxw|eDb0X*utm-092b(Y2*VIGMPLd}gGy+qU}61V1t8cnqqETIw!ogdz{TC1tJL^a3}S8DsWr;<D$MB*E^h%in7C6h3xu8^phhX3yovfM$NqxLH{)`uGw)#@8cWntjKaJ5tVEubGbmY}IgUwvap`v8+GhSC_t!?FWo>A%rjpnThu$H73`ad&>Cu|KvELWg+b$BG>K{vUt@-YQpnL1lNA$PLi6^;ZHH37S#l~ke#9q;zlHz)FME8&IQ~8=5yp3@HFXWm7@RU9Ki^Ot@rbR*b<y{jGgPL^vYXQx89X(`eY24Tyx7P<qFGms9<f1^>rAB8QF^3<YkEtSfAlJjbpIU$rHNm8zuUFtegyASz$39IHR#Gg%-l9oeXE$WJNNYs#i1;uLBI5kii=<MByAo6!pizs!rzWFM{BtD~?r~eSyBgLjMK<qe(m=%QZb2W;3=e}#V<b*d7{Md|S+RtCnspcSct%>iqz$2`rKQzXlygrp#s<2S=8`Z+k<^)Ezt9iaEQ4_9xr06|k&Qk^*lJ3~t(-kL+KF&o;5A+XF9;ugG*M-xm+)GXKTrG_pqSwd@5A$dQY9lp9YV>>4Z5Ks7mBLn0W^IXhhb8Rh&V#V<jzX6T|0E#C1xYo#B5~>q`rOC?<O%5?&Cc+=r#uCi73F|XTAAD@ihVshJqQ1=9!i*2JJhnWbnlyEBvgC@f6@C{~n8ooVZNsdsG4#boSYlA$|zBx=N>k2W7gv2}KN|RtjdrgX(1OY^xAq3Dh*wg^m@$J~EXo5N0ZJgnWq1jlz+1o1{CfMIP8J12*ihg{TfnE7kP;YobGy0c<`;B#AmKM&sMfW(!@fLW&AB-ae4EEE#B{_HL4p89nN9Pq;Vg-h#dJ=aFhJMWq&_Ger0MbEX7gz80!%EbQz(bE@$G%$jAZ5EUDjI!ba7s|Z*OODw)ZgJFdV>{CS{u-72%c<sp~sn;qi6Hpoc2)xZJ)CCt22u4WSrR8{lUKM#R3U=zSbG;0_u-630Y*0m-(GqlvY}HoFKtz8%4ir1+#|2Y>1LZGf0oVUhQq6#R<)i1xDQE_o=-PL)tz@lT_+Ll9@}Y5Wfe-kzCp5>rOh9iqAu5cg-qu)cUNbT_tOD%5Bt+160aXNr#)?M8S$L^}p(24C!?kCNPIne7;q%Hpk-4IP+X_1Y9h-t5+6VG>_|S;Z@3-v+>O?aFNt&(JvFce~nrhqkYRih2Tfj6{<2tCuxb$y8;U)%~DClH|Okj5CI|#U5F5UDDNrOgWc7*2nt5OfvVRL_g%o>RbaBG6ia|=A!caup63RPx8F6FFU16!YBa6Nn+A=Jvra9CEk0F5@7#p%ArgVNenuJf}fjLLKQ7`cpMO1IoKhW%TMRhHDTj~0uW8o9ukwU%|FLDgkGt8dV$?-XV443fw^!@qmx(;7(?*+-WHvCNNS$o&7O#)lmqK4_AH%-cAPFV9>n+{qsVW;91!?#YpUq$s%*f@YsryL2f-kkk@V2(PZ~uPA@%C=f5^TAASH<{8PfpY2j4YBC_sX~Ha8Vvqw_P@t0;i{jf9EGyFDH^$Lhoqw7#MB0|a@YY!ZR}$=>2R)H_B9`aS_*GX83|Hq-ZoG$GSF)M})X;|$pmq&B?E3bNonKdCoDgtn02DtGYIhLUl1FmOpw5*mIh9%(d)jagB4JM#bw}hcVi_O~7P(?22L$_;1)6ocWT|-lYh-DJKsl}DdUdWPqir&9uL!O(aKCXIT^eOaz9jFApR|myxgb!ILGD2M7>+RbU-(Y2gN<6Rc;sF+*}29AkzX)vHZa1s1;7Pi2O{8D986kyAZFERUY}qj(+8;h5t*kCWqJ~O)P7M_CN+!VsI?$UIcm++n_D1K$A3!+em3EYF~<?Kd3)0r`9?MuwZ??M0@$#6LPvZ&!l?^@<5mDGt(7nXZKZvr*gTN{a#%Zc<aAVjX7Z<0F~fU)B%4E@5SNsZzB}#6rrhqq%2{VRt}57tDDdm$!1J`s-o4fM1=T`PoM=Eq6@!r=ld*t4P9C7WU^uB#;i)X)gy-C?7eHtSqP!DL2t6d<JjwJ;vEgtt6v2-%t>*!l{B=+vj?C9RwF-UKzL_yu3X7C^gLH+RI{t7TI4K>6#HK@@jVeaycFiXp*I8m0#iWjP2`${s)Jz>6Qq|Jj_vgnQGhs;kJ!2n>V8?XPE0mI$HHQ`YsiAbx7)oS#y)riCwgSc*sLDbY0cHz0-n<>s&|^IbMK$hIx8v{gk?l8xO@zfDHVC73MzB@~g_vL)6fHn;kWxvX-gFMy9pxVtXJ}t#SF(q(%Oh&UNXs^-)-lxTO16Ijr6&f{o@OmNUHSE#U=6CJuty0t4L~YfOc%|=Dc5u2=Lt1@P{`2tg)K#)f*$|iM6!=PFlF`Ug}bq2L@G5fiq{oeZT*W{$86Ou-Fp^*XZ>gT<5+kK0~*KyrW-H$*=;+<3DEgexIm>LfYWuSr#6|!xVk{x51>k5p^Sn}oydgXFc*Py)Evhqq<&ipdu8rT+)rhwZsfk-AnmMY=<t@a<1CeyyYHw!BCwlGmCW)W!N3`JL~>vFw2!U1h`bmjT72<Eeg6{s5-9=?^Ge@y$(p?)n~vK_qvK3!4qW0xD!yRw&S~^Ng2;Tor!0?}1PV#+N{`A7`O!0LHo7U)62zd4&XUOjT{qx3N8*&U5p04t`j6zSAPI6%g9hy(He(JT%^yTChG;7&RULK6v_56@rBT7=E{-plxy`+R*n)}=j15qU9J@eBZ;I}~E^vygzvisdrOw0+(4Y1STY+So;1li)aA9z(Nf)><?y8WK$zMY<$~kDPE9X1|XaPNxdgv6o(nTAYJZ*#x{>F2ga!md{@5eK90<;WPnj!TB{<OWyBNPk9I~wNOzI$b!*}I91IuxkWjZz~C92jeknQL#C&KJz}`ZQvaI;IzeOyvgX^7s<_Bj+Xc>-hwYsXmbgu#rl{x*o*{?jU^%DqtVUxr>;dkXi-#j4d#s#0cqTDz^e+@u!9=EP<m^TF&3ky5!jir!`a8gd!2l7auWiGt>ma4KB~!3mjM&bQaC;3%OyIK}ZNYm|Fk9JeqK+vpuw0o<7S{nz95&C{-tC*ZXVDd(xdWVf}qz+HPS2!x?`q=o@yE7@Y$=pSwBztLbf`@ld#v3E&CMzk7XdWXd}Xl8a>%TuEOd5-yf$(D*KeA2piynMx)8-}<n8S3MOODS3Cs0q&nJ4kBNu#YC_*x>0qHd|$vn4nljsm*gKlU+WP!(dJ6SAuI`qZOn&2{1<Ae-3E_aN)o&b{aQ$G%E<gGq2UEa8-Z&p1!l*5`O_`~jWZzu$2Hd9-)@?5@=Ipp@>>F*Z)i7)G2DVd&7v4Vw?tgAYyeTu&!&HT-?z^>5Xiz`18xMu;%&e|uR6$>fViAf4!{5@W|elhDlrtQiWc3vL^O2CM8z*!zm^FdYoEE6WEQw%v9Q;dAyKNs-%g;2<W~{)@TsLq7lcElRr3jj%vz0GASTD92*5$`35Mbn_hqSiH%$r^v!Hbdp8ywPg%C10sOvE~ImAs}RIyUB{?DItu6R54xE%H0M1ors+Otk}y9}i>|ImGsG0hta&Zb0dLf*p)e;%_e(Xiz-)Mz&W`VNx?v+9kN8Oe6mO4X==3K9;`e+kM4q_9hBV0pxbK_?ziE{LRlbGd<(-1ejy;GFD|vMSQtx%P``({5_v4hImxsPqnIlq?tDPatxSQEgh$RM($zR;LJ_oR182WT1QEF<=XFMgsIn%q6j}CG~I6jnMhGOv_#n-oWj$k0LJ9u#^maf&~YC!0bFy#VaBjx9AoMz(kV-5vW;8qoMaU5l*Hfyv0kHagv6o99tgDbs{g=JUdFZ-&Z^e@m2y{XijxlJag5J$a2;v2&n8)<UBf>owvtt%u)h&WlGLP7+a#e1SbrZlUiJ(nKvkRX83xqfJL^vb~6AAyjt)z0>E7hqAdK+-Ld5#Y#Qh1@C!1cErJKQj%>jgelIni)R{jpg#pvoyHxJ_d)Th>i80rhfQO7h@H>ufqDZr-(z>iAGh^Rf0i7$E!<riLzwnRlWlXfAb4}9M*&-QwEgW2h*zSs?7-i?>R#`tB5FSllc(&HPWC~R~K7~Kf9?TrMOAC&+)z_p$IggNB7@B!gmY+sEn?*2c(}1(Hbwv;-KN_=K2vSj<IWUknrJ$AF>hs)(T7{2(QPk#?`gmGc&F*IYm@|&H#sn~HtQ=7vG3+41KRJ~Dp6mBMN%=}LU-$^f^G@}i`0SxT_wcVoP4M>Mps{WXTF#%R_%%BSN@4K6w;0@;(FK1+C4Uu=o$5(6q}9Is^)~(6Fke-5F3HxaH(Tp4Kc%)#*O95-b&yfS&`0G#vNyZM$O&pjvr9L%FVhPD&9n#x^9rmBY`7dS;{vbX_%z2gjGZhn#u{_fZ&jDq7ecPlmS@x#w=v0OHaJ5tOu(>Hn>(5HEQu$T$(yRiZ`T+z{P`GZrF`qoTr}5RMcn4h0g1rNiPLdS9CI3##P_fr1eJ2BMK@viG(!dY=F1L0N`j{<U?%t6?_2>_x6!{ej?@#~*N0}#pc!@w3W&3#fQSDrChj@+7JUH~fzLSuZZl)%j6PjzQ9^h{HSoMB(QzC__>=zg?|OPj-hE?*u$&8gqqCS^{U6mSXlP2FpBGgqj>NsU`n#2P*D5|!LJhL)f=KlvirdZHZc{lacOS5PTtu=s_H>ecN|c7}GysE)5^)WX%Rk$_FLo4)UNz1SNU|~vrsfv9a8bS1QV)V75HJ1DX@nqCM^Z16RAiCe@LS)s>iK4wRNb_O8~|I~8U(p5#A&tZHkmhA{!Y_y7P35kSDV~cm~7QuY8xwcb_@2E%9@U7EGjDNOUthk)~<;FNX|9yEM0a2uJ2EHZr4$#yMH|3){^S4HEkUY+djFwRFAaU{n#nJoWtFjSW&0?4TUA_Y0SZtbsVUsaaMbk0tGtxu?yG;V69w1(+c6V!Eet#CM})|;2fd`HoP~}Ti$FItqbI5VB^#<Dsv||(H7LMacgvKqU{F8w!mGhd+F`po1yPi6O0G03`r&mC<s@E9BuBM?$>@akH0z#$--1G+f-59)ILovarWM2>yeZ7=nm%tCLS}j42|3wbl^w0VHXle97!c71B_!R5Cjh@H+X^=d}ai8OQu#$d=kc!nir}*xlvSw?|Kj&g=&+?#B|5{R!z_JO9Fc^=96kwHLKOK2{Tg$4+}{q?6_J(SZrq_g<I#w)c2S6(LR7>B;#d@Nw___H}108s?D%4GM<iFPI8wPOk)o~tI<`(RHunqVs2Am4ZNksfLY_6BCJXAiRwtQQvYzlv!Ib~LeBV>_6Lp2ep9QHJmsFoZJss7Fpoc=EV0P^P_s82I+pE8!NYcQ*I|ictv~Fuz0w5!ie>?&XD%2<$$I<Npj2YFu&EOzA82(XHX9muVv&x1{^b-BO`De*?ClyxrrN#A`+C$<g7WuOGjwE%?J`L<PpD%-rJ3Ta>5yqKLH^0U5goA4b1V!d@1It8fXcjmy}-Qyt#l!gFF~uA^argVcE{H!B;YP*%#6RFVdA52x<kkNM7iDox3_mE^mtLgP+EdB^dd;1%&Jx1;gXv(p%8pFvLTUo7Us^zZ~>D<rvRo9P-aF9XfSC}X>w(W7bxJAsZ`I0Kh^la9Yk{~5hOr)qBWr|zb4`V^S70QsFv~P|IhL=9N;BOdo0+yCGRmK_LA^FsXWF^LTvy94s2ZLR)&LwX(#_j`u#h(ba2Z75yqky_c-)t=0;0$^QPa39k8r*0^M9d+JmOB7Lre{ZuQh`;PJ>itlO*_cqXXTXxg*qK@8GMk-J=5lr37px1WsR+kE<eG|}6|J{3Gs%g+BOYPV9GcoqXfelr0>vT4uaNTSR@;UBzCX#y1d^sWx5pGHEc+vutTq7^s>hrEzv_Ora9%7}>Ys-B(9!8bG&hp=pM(MXCKHqCMyVC#jDB49RrIJ<niZ+NcL=?s3=)^XfPcsdVF1OAS4g!pffyAZnjO8=IUzO%)@Em6BJ{9hw6bmuRnL<I})fE(8IJ4!Aq=$V+6MAsBlk;o{kV~*O&PTabu=@;=SE${svHE37&a^YVZfsK~i=~x>Zx4i&9A{%t8P)$U{xy7V$^~fw{pv#Y2bqo(^`kkEIsujh2mftkt4zj@+ngS!R?-Y_ieNN1f2cc6pV5gsZxE5A9ORXZX@e;pXZL(mUkzS$%bkb{zzKan~jq{lubCd3J8e2(B*=@tmN0_^&^uXLBe)1@C4%WBDIZ_u?UWW$%7k7)u5wP{spkn|H>yPxI;p!7123YzK`^mZ#18l%&H)ABM60;o%tnCsdQty~1Pg%HJ4RszN20^`)P^O0CN%n|}EjRryROGVD?C>AH6X|N(7omWe5zvSQR0T?-NI2^d{(*x+2%jPFgnm)o;#3m--*q&(8l@;Y?2ncL(fCga8-rw+99_*L6-8NgI*YFxQDQaG4Mzq4id&VIVRr2iXl+Dvc|6fb6yr3It}s@b?#-(!)`xP4@F5Z7VaX7uio8k%K)OOCanD&mh-CRPDik|*om~4*<$#P^4UE)A=ZgHi>BE&G`ell)2Vt^}nG@y8p~+mTTtj}zFcX=%`48s!XTp-Gl6149vjslND3f`wjO%~*U{;RnN;;WtN~&s*lPwDSFfBbv=h|%{RR;!bG?1WE0S<mPz+xA@VrHrSZ%7T;e9j6}eSx&4G*#pbD;)Z`j5(>6ie2pXmilXFn<e%KwvG2#wAXZsyv(Yfz3KMR7q&bWCy2$@`ef!5Eo#*uFa}TsC^p6+qM$GIMI}+WL2dIan>S_KWeZ?H4<`F&Hi5@huLTe)z13j-rI|H03{pUCgx?64H$Jd40tlRUU3HZK@TkzKpakTJDE@1bD46_?VS;(n+$0)(ff@l?Q>=r*g`UVai~u#wvC+GjW-@Wrt5I#J6>%>i08fFehyZNR+$eVuv<?~M?UYkX+rJCkaXD&K<~(uUNUW<hMO<xY)d4y`pA7YHqGDj)P*vO6?zuSXveJ?)!l1=hheRn>{uzb|&GOb<^JOQ*=JDBL!(9+4KXiXjPSbip)AngCLKiXh9<G)xku~gBaX^seXw3>dq10(G3^HbL{n*I?8KiY=9MOp|s-Kh-KAl8vmt~2;_hb8AD%QamN=y_&Z+#sxZaeI;d|>AvNzimD(CaPCJapA1f{4|El@VI2E{D*qM}O>+qFSigSo2FwvCk65E*iM?f(tyM3d91ap?{5sTbTL61+K}6xgLM#Jib~B0*j&{#@zSWt6>gP&`Qw)K5lztTyi-eNwRBXO`wJ(b_}KZDQITR*(-x+hZDk#C?Wn`MQL#9fI91-eu|)t5(^5#kKxYDyo#B&M_4+O>~sObDZa%|sRGbkD0s4P_c?w&B{o3n`c4OXv8>Cq=?WB=I!>yd{jHpoRMoV4-K1Sq_MBK+)bepiNhGr>{VXlB&I3azM4ZcybQ(wY-MGd3>_eYjTJY7&Ph!($wlxbjVYff}_`TbufJD;iXV>l}ph(g)dBuN1Bztd^y3!IoWnuJ_Q;FYR%HB2ZM0wefa61;&A@_wdDJ=_AbJN{4&9R5{(nLs?)inv3B@A^mBEXR>8of{}<r#SxV+<qwDKp#FcI*&MH6TbA59}3-7vaH8#$%duhy$yzuivB_I(!@9tpN0c!sX#2pgMf4AsLZ2w!rKfCoSvN%1j}kxUHsk)UWw;s4oE7(f#|C|KSQBpk&B14vTekM0u>_hNE0YLV0<RE>6OC(l+ECm%zP{y<Pze{s_X$Bxscm?UB%YpD?UV)VTN#AjO}w$p)w-jyut)wadobGir78OJdiWHVTXjZN{ZMVQP5COxQE{`l~cz&Mf!!p-MqyzbF`OT=$w=Jv1_#6HN{LL{6N);1-x{q7C3;^(l`t!N~(qY8yWLuYD(Q0oJ#IsOr{5&h_~>@_-Q}`SqG?A%cxfkqP7Z^#kr%H|uQt-7X0(eE@@^JXNoHBPL7Z6i*>Q9(h7At$uy3{!dEhlQTtzh9ZvUohaN-Bawonwe-)IEUNynQ8l6djZj|x7P>g0>{gD@F1JJYJZUIsMp1&-+k=<=<$p>FaIx+r_>NQ`Khe+~XQGvQ6@DBL^7Dbsp`X)?AYRyUz9FPT)jaSt4x8op953=hexH<w<EVcQ4J%7dAoo1}vJ!s?)!Rk2&(upNjQk+DdbINZLMhb}O!!_3F{N2a*H>-V2Ps;#OYH7NPGBJoSBQA?=_SAMV`NZpkn}{{?xO!VAJ|MvYerV9j_q_cQf|qvI2=Y@FZa7qo~uw)X6%IAqWW2M2Mw!_29E({wie}8KVmx_qhQ^z#ojyRlnKS2%m2)9&ZIR0;+!ca`779Sy`yCJr-2d}8grGL4EnHG!+xtj(9KhFCFoJl_i>$PD;ygnJTh<ri4jaD3MwOJh!$?%5P;)aDDeEO+Q70T&%c(ytpvHo)y-}cRLUweSEW~i6k&qEiXH%};_|!2`^Y~n_US>@i{c=W?m@`~42(AUSu>dAU=1oq&9Zi3p+K1idsz|pTaxmdl(w2D*I5)`gZrv~fmO*9OV*ET*Yrs-hQ?@MsoLE1o~4_BJ+{*53&-rt;19LvBVQAc=$3QZI#s1NK>SbqTTXQbz-_$b6(Cc_P?WWOC5oFe-R4|jq1@!bakQ?;*mF&xt4Z$9V{}w!Ver8*c@O(j=eUn2J@GryWlIJmcAe*DW%R^6mLg09vJZqNB1R7hhZ{f{pzibZ;3ry#dnZ9pm*A`8V;eGwfVey(%D#sHxQe*vP;0wa)8Q_lF6Ka5FwHV<wT6L6lfsUe0tE%Cb9>DvRG~JE$71#VqE5AsD%iDN$-rl5SZ00cW2Ed?OQkzR!5F~RaNmO7Zca^d#(#=IZbjg4>rx;0U}aa{3BFNm(o2t(Kxx&+n^4^e>ID#!IX_$eTsps$R$^tPfmn;_2IFmeKbG)Mx4jcLT~7wBk-7(2j7^tzdMU23VWg(mzJ-YjFU}TK(cdnkFiczC`D9h%lUaBr$wCNj4*fw-P>x<3dWgnsPy3k|Rvde=tvULkSV=|vYW2J#2mNfkR_34#$$=Q1tezG}zK{H(r_3hWU9MTH9N&vJUnTWw_Z&3HD_eK~Fs0rw6@Y%ZC1(rgddK2pe6&Y~p|lXPP!R7B+yN`a(@Dw)ylEcTT(uQkS`l5?&Dog<{fD*4bgW(bFB<Jj*XToD7Y7e=+9WXtF0SKLwu5O@k&-?=My8orVEjNiiBb+d5bsKFV2~DqbP~<muteqxrQnK1>{c(aOEdD47kEQC9BAvXBG;4HtbT)(tfZkbDs$2$Yp5#K6J#<+xI}X`G1v4U96C-qENKBRp7?}~2rE*w)T=ETN-rd2VC)Pb@YrMo$uQ5aD)_|t33nP}?9FR7Pzg>b<3d}@8B(^UU7*P%RrK3ApR`sMprTdYFL5}uiN|dPUGLq*h?`<*65X)dSR<-aF>UJ|I^ny8kH~L?`Js#<&SDY}YB)k3V=W*iNvbaQ=@V=R)v!i$yB+0u!%~%=A1vv;B8pw2VoTc<6_ZbK|Fa6}{C?t4bi*s7nFNf!S^?BTf5>X!I!gmei&AVy*h#RReT<eEsY||glSN&*6hY}eg^}*21{Rhf5Nf0J(2z)+{?wCVfd!p#e*?}^>#Lb}-0-LNbFrD5GJc?*gno8GL3>NcJcu(pOMin397Pau&#j#Zfm0*Mz@bwdIgX_*bjW2c7<2vjTJ;b5fuVdA<Ed^!*wVTk;Ll6yQu#YQu6(Va9ymaIC1kZ^GDm5n?s+vJSWZUew4wHm4eI@8czKVi99z#r!BwixQrqhQO1S1&wAhg|H!3OcVdLbZ)u~yAZpoI#Ptks|I6^G+1058d@N%PEi+)(Mh!=0f*UG~5q%*Z8%mJ7>1S%&Gb<`e=v*jQFDtXl{wiIOBI&D^%uJ_{biY5L)`&QFS=d8W<0vpos8SU6d5Z?AIKw^Qcv>NikYTlH}h!bf~-hK{#p1x{6=iaydQALOwB2-xN=6^`htQNJTZqJT0oJRgl&w|9Z^I&!G#`|+6mD^in56*1a_>Y{qqI+8+SYa<g!&LX#{GQPLk>kMfff@@QW{+eM@hA0Z^~n<B#*hk9T+Viu*dAXNY#~5FMI0$bH1^c9kC`o#Wg)<<(d{#Vyi-uZr|RBpvl!W1%=mhRr$M`)55fRIhSxDRq1Gw{%H01P&`r6hmiPt_WEjWN+5xp(*Sl(NP&aFErjs1ATvPN-=h2>;d4gODJp@pJAVR1GIv~D9j%-5qeQ_hb#GsjqUrjJPTkF`fg0{qiO2gY2rMp;_d@^^E)W@AJv9?3$V`N6&&2y3$Tb0z)cu*XFmy;B&p0WlmpvuGCedHjZ4y&#2!;p?_+?eXVb8z&ZwbQ(CkK**;5ze2Zk}|qGpm_t%M>Y(?$up%cS8vJdT;7KX5Gbz(Qd_09*}@a2(y<s|jkIT5LZebA{RsB8+}p>^*}Xh|Qc7+$>hw=&jpmZ&Hk0NW+%DFUV!5nhUb=o!Zp_?Lz*6Q@-H_16q@|AM(VYkfuq+5#7u<Eys*&GjB7pU<-yfb4K?TrMtNR$xKz(fN&~bk=OYo;BZ3<(dIM@PeNQD-fnk5xvSb#HBK%A<wdKTEDqPj3Gek|87VA^}eh>wf|D}|AlzJ~eL!bzFjp)kcUFd}AH42~kvCe3|nI~V%#96a9Ghv=AB4lstm4`!!oF(`{cImF>`8(e}b@Kt2iMXYTpOElj38*KZwB|e~k95hX{-thSQbYHv{4^5=103*OwSd>9*b`}uF09scjN)@v~z=v3cw=dW-@|fvEQN5V)1#MS#tS;y=*0SQ&3lUGWN)ZngU{Zf>5@}~JP3b=Y5<xQ_+lglFv8c2n?=>ch-NCaAF&_g}FUmH3&(IMA${m2>(5M-+AdvUt(U$8qMEa=D8s7q53WBovZvK}ssD+d@`iA?}U#TRwtQ<o;7F7iCA%(^LDk7L@%gYnkovv_atL567NRI;UCAh`_NCR{5eO)I<B)$w{#}B6C6?z*KSvaCN>Xp-_{!@-S73+Z&(Qb@3<5i?-B;v4RC?`@eq<jrEy9M$^U?1F`(S_inWCUz;jGofNTY(9F(_B;`=|Cas7Mc|3r;N-0->i_Wf4*;Bi6ub{>mrlhqNAcY(F>q1d(?>|%p*FT>i9cj-11SBXK~ExG8res*ecLL(=1b2l4%GIxi_*2#8A3*h|g$mfKqT0q;$^R(bF{=+&RY(CDWxh<@~_upC%P1{>qGz1D&r=?#in)LRZ>*8WOYpVNshBxj;#%>bK+|iEz~pE}uu>hGrd@_19PxB!ju)*yMUFQlJLoJzTtqL$isMMy{{0WNfRKH5Q4qhxo8<78T85EXK|K$glr9O0u?Svu6vDJ{zD>1vj^XdCYZLdfzx`-u}o|(yzSoQ<t7aBGAm20zcyrAU%8b8~d#sC-=eQKD(qxXCO;bgTlIzCQJETMQ=UP0c??c_SH?pIK3O!^gx{pkLt(h!ooTh33BxW0F+F>oSQ6Q_0FE)Ah{R_6j}r4XnlEQ9SFv3>5M~zFL;#D&jOsI=;?<NA!5lpG1&~A9xTjoSHa^>nmgJ6OkVrds;dv3cVVDnQR>`f9do8{-p)FAXye+`IIwU*GEsE6t#JtYgdz^9f}fWvkriB$GILF;`NqA|CsVQGMWW}58`tAD(*N*G!S+B+xgwtOlSqX605&3Q&yD24zXMy4t>KP_H$0d+*>8UZY7v>!l7C^U@zmo2_9_iLZI`XuZ7a!Shr6li?}<9<z>3{V64G7{AqlM84as@;+e-eyN4jcaMr~wt4gaUP^fSeSkl=Dh4EkHU2XM0aU{kplF2Km*MH2Rb=75$(u4~{+1}RvWt|$nj9!Ct)Q^|I}5!{B7hMSs0SZhW|#ix*5&>PD>Ym5x6kJ=x9DZ^&G=Vmh)kHxX--lE}sL6>MNk$?FI-CG&4&6xT%80x}YsBez5uywJXDHf(aFaIx}RC%FL!r+bpk~92Y17AE@?UGY7kpS%=ZQKOF;lS}uPR|%~=RDx56PJu!8^MFqn<vO_rOewrRZKy45m<BMQb&Jhf<ayoF@fn_xxr`%37|LkT>F(6*GbX_m?n?DyQmbftlX#2#kxuWZsz|{u<xc-?qY1u0>b{2t0ly)n%G^OB{Qw$BakKE3!n44)2rq}L_ISIxW@ZbPSwZ|-JkQyw$gK0D{wVSI4Q19WNON6%L``!_RXQ+i@V{n8kN@^KQ<Y;{xG80WvJIY0u8P%RG7Rtbu87n(5Sl#4q(Ofk2wVm$fw$0UJcb{M~Ck7nd>fT*OZnuzM4jf|D!mn$|TIfIO~R?(#5Gwy*FZzbYl7Ar{Lpc&ZcL@%~`3mds(aK;DAqqh$;xALSHpYpNtd1m!X<}iq_4-7Ghbs=u;=<Y4Qk1@H^+k7Gn9YNnQ~Qb7d<xSHZ3?e2V9vam9T%u=iZZSa4h>kAkJORM<s3Xi+XyD&KNLdOjdHp@n_NRqvYX#`lewlU&adaI`1xa!B$UjyY2Bi855@5zMO5<CgY&#1_=5nd~{*I2{^c`S(8wR<bt(un0v9pPj|Kn%8^q(_~`jG{56s^~NK&Lp3JK4uB;&q$qf8go`jBd|qf#<jco<iZ&d0jQ=B1oMQx&;~7JUk+T*M7XQf?AuzSbD5_wRC}pz5MUNrISMb>Y<vE*BNJwme_W*PW`*8Vzpy0<O(-%sE6L%eJ+-cB&k2hM!H@5<h?;aU(Ld+ppv0-LW&WxJiPu~#vhk?OSJ=%MM*-Z~S3r7M*x4qxsGZZxr26WZih_22pCS~Qm+5+Y|4v)nu0m_lr+_&+o9pF)v@d{jm0tM(jKEPuqsGi6bn@};ia&-vojK^Bj;xN2N9RTkGHQS=fo>j(C26CHDrjJR1rxRr<ZYi5gnT){HYL79R-y0i6V~v#E_^|wa8px|a@wr=X*4`6dYiq1Sg)ZkSVBnqW%SKJT5GH6FNI?GQv_GL;cBxV%m3RP8HiH-y^dr5yVAd3pG5Rw;b_IrnJ18L5LtuZ+9s_}^Z(179;KQXytwfCP`DV;lFji1t;@47V!qLUdSw=e-s(f<?i8JS>0mNgGC`wCTB*FQF77_>m5d+HtIIxo*PiK-q668in(i`*4;SAWX0=4U5<^IsZh5Qu6iMZuTB;?J#H(@E@&?e)+T`LmnYCOmx-!5Yx9~i%WH<G5t{rTOkWdgt9o9~M<t8p;(6<kd;GA1|w(90cRFwiQ(9_R%d$Svx*nMlXkxMooM?!&VN6No0)77WJ`rSZeez|ww@$at%Xx(TZgWy(Eg33kd*L4t_UMbOoISam1o;AI>de}AjJ{z$TF?i0yZ?3EGu0&2I}-51}qhoZY|ffo@Hq<E)l%jIoM$4HzmzU$TY5o1yNL)!Mby-f1<X%6Y;#BM#F8WW2SLZaUS(>lfX#WaZ_Rm_9bC1n?!+RH0X$TNsq_h(WuS~1YejDRhJVX`fx@N3%9MggxO>rrP*TCoPDj_dq06{8*g*VaPzrpTr2?f^=w`n?Y){V9G8!z($T0yA9&u>WM8Xy9*I-c&pz!s$V-4*+@C50)Od$HgGC2d-vE5jycpspAjP{j8CN$g1g6NbqR<WkfY83)UyS(IjC`JIwa&6W`IA)IOVtNY97??w5TA7ef1KSJntRd_<kEhesEx{u;JKKJ&+n=0v6oq!cZi3V#wdVmOhlqJOXn)-v%QqhcO}y$?F0I@ThGtR_g;ENa=4GcrmS0g|JIt}Ki1B7^qHBzK2+{r0YOc}M~V1`j@;@X@D{*~#MfNZmE<NSIUKo^5iX+*$9svb`n9gyq4d2RAdLH6NZL7w#g^Z2e+f&uSvT6-H)bD&%(V)PLkoxs2iSC@@2FHZAByMWt+O4(l>=c7&z5>0uZ;f|j>IObHUiI&cZlJbiWY>p@w*XDv6>lxGUT1N%pxK~ya7TI)3xTi+`rMi@gOET+<x1)O3fc*TJ2so*P)nnNGGwbOJTa^LW^0iEWQjCa^U8EX9y+h64gFEqWpIr<RV8>ney)#A$|ZCN<{*)p_OcMZ)6d$j4nZ(1h>$cP}Po|Vq(H}CD3`Wa`v2r+6Jc-`*}z@re)YsiJWMzY5k>RgFg$WlNI|0Znx37D8x`cWXAYN28s^r#&U)(97(Jsmy8l{;_v#O*r~Y1g^8JR;}#x!r9|PVSw~Yc4=+fv8{ah;Vy3%vWl>3XWV(?)cXF-kY^bD5iueN@hK>*{s5Jbz~2yJa{^ktD&ZJC^Ni+y%^2-1+^V+{^V3`hfyH`4i&?i8U5pbICY{?xnFC>k^>pf;B+z@q3F!jVm3**i0a;c?%6+V)G`~D!gZOq*d&3cM4g-C5{;8&iK;J%5%k=BmMf>$XyQavurPveMZquPMs+UrztH1O%#jj&S{~y6eGm}r4qdJ^)hjMp<(y}2m`U}QnQh~Dfq{r{Bbu17DgM6<kb)7GWf39pAhAUkyIYOzw(2oJ=jS2CmMNIVf!K-T371f5L5PZ)4VMzMGE*Kuq7zGuX4A84bHDdWU@Fl_R#;P+GL7$mOW+-3%yL8!Y<s`osP4ObfwcFzxH}o30s}TUc41}P#%vF+O$^GXJi#V^p3GWj16@$Y2!!G$CpE>ljTXnK6;9}6RXk=}92*YXJV#i$65K}1CB3a5-Bbi0fTi+HqnPow4*MkE{R_T<_U8~6&XA5iz(L{K&fO_jvJtPvM1lTKLwyqaJY|Z+d<m_RQ+F=b|9+gqD`KY=*5Pms1)zs&C?H#%J*Zt{@#JgJP$l=*<Mg{6JhfCk1IWrqV~`b-r-l?fo@sKZsVPp^Cyqyvi-~@Y3RM`)@|}IN`@7)zmuLRx!Mx^Dde~#eIT%Q@%@UVL6o9G>@F#;0_2rhcy4)pSvna?PyQ7+QZCc82Ak(a7CK{RrmJ_29+tCx+!lkl`T>G~ik-wAUUa6Gg=v3W%d%Z~K0y+1C;YS$jY}`N4LilO6i!~o<mnFHWFiPjv**^@{mab%+1@x#|nBaxAtGJ0vanJFJ4-!V9M&9FFSq5EJ%QA9kT)7&IJD!t+jJ$h|%ta7A{Qsi^)q>XddT~E|A(FT|fZnW^F-tcdG5Rp|;~RbrI@+?2^?0jzY9y#08nxIH2KA%{qXrxz%!?<UOmyszCaedLzdMkXjh%2v-%j$8#($Wn2hj1b|L};ql=PY%F@R<pG4aCl+Fw4i*4$WRA;x&vy<e3P`LF*1Sj$FJ(JDpdQ7=F{-808w$9cV<#!Pn|KH5(5s)aEP7?NP*vIFJ#MFZj52>Ej^gpSZvP~OItdNGpCYRh(}FpTEHa8R_nWhaz79J0lkUsobVY*`4N_mF**u^1$HQ~nBIEotL$Z>a|bp;sn^ojVV3zS|To&rZ&IW-1+lN2+(zFiqFT7lC#^w?oc?zI9Pf9c#N!oNiuBv?7WHi6epw3=A#}C<3!%^}(FDjGQJmvLJ3n;D@-i57*e545;OWe~-}%R)l@rr1BK{=;)%k8+*a!Ms4pxG#hpV^I9}=a8Yfv?+>a$)sCaIQ3PK<zA6p!oyqcq7QRbXXEW$sus|(p@-{TnZ?-11ssNsllY11^BoD1iSz<UmU&I|v3M#0^%SK5fa?r~;4em&thm(HFsYEAmw;3YM-~{xuBznB#wY?W(^k&44s61Cs0$%euDk3g+2MYlc>xW@umUZR|*~yOhYXev#;q~f-Jm5w2rV2I08f7?>4h=JdJ3*WauY~lqFey84-UP)$0KU3lu<IPa4we{c1zs4Ic>QwXO1dvQ8BuDC>cR?Iy%Z}(bhqhv%z~j4%dviPr>!5z)onA49lIUaL-^>dq9C|NEF8XcJm~+gNCG^hRFps3X1zXSJ9G3aB=Ufn$;s3e77SH=aElSYK5_Q3ixDvavIH?fa(pw;Dq9|?FLYQf_!iT#f%{la;6MY#Jg!jEmdQ%R8qXrG%Ll~uAv>C0nlbSz+h<(#4!D1yV8x;q@WzQ5QpWJI_kMOsynaq{!{$+j4)m{T6C2rK%kb;Uz^_zGQzrDTlbt4vxmX2<>5<B$9;LE9(W}WUGH#2I8!G!H8Iz3o(hjaqWp8}iKJD;T(_C~sWsaL%EyMHKV9LCe5=y@P*2nSC=HFnSAx(Uz2XbJIVH+PHhauo=U6?=!Gz&kDNThO`&6z59Ht2@};l^Yh0n+0c<keOSpu=NZY?d3YRa6_;tDlPC_#`og)u0B`eLZh7H8OWc`yJ#=<Y3^UA|C}9&`Uehc3NrW3^+g+Xba$*hCRz#-P|rfKjO-lLnUH3h<EV3EQgG33tnc}>s(zw+yU5&-b*wiLzm<*w<)Q4794FO7B54+4sj~A*zH|zpxFSt3H5`m74#x$mvbe&z5+eFR}CY$r(DogHH}`GcW$>u{uX%~)2Tc)=Lp&>8lt`2l;jIRiq_c_S}lWniB)*~Ivy>*QHiPZH)0K}bGb6PLp&3!?vUI-#A48U5R6Xs>r+MGKH(!PJ_<kdu)u7}(WpAWNX92JJ&Zq|kzEtdeup+zIkzB1`#e>J;v3jtcT@3)iQ@Htu!xMTq;UlSw5Yoq0PhwyY-qUr(q2uO$y=m%SqRj}YC42ug>^h7)p8|Q*kTZ3mL$0X@$Z)q!v}Zcs(IZ%8qE1QFq+=(FbXrd=9Qnv<t8nb@py9pV62oy92D);L5GY<-FyH#<=DSe{8rc?*3|_pt=KyjteYX*BV%|Smq6?HTV%*jYMfH>&j?1AWw*HK=Q&_%jY~6c5;(Ic7%Y6)_=N`4yBlHd`4IZ`3Bx<ll5PLhFpxZj0BNq4%Y1@Qk8yu6(UCcK6fMn_R)_9`VUrt{_mHp)-BxumGvCfGLu|3gKS{ZEjbz}ctW^umo1KY_rzh*TD|ATL9TYLmB_CwPinsORFCaN@MCVsuTY=J;d_kH`wmUj7k#0cXyl<lUDvh&MH)Bp6nTJ6Ah5|(eoxt&QaKtn`nJv(FwC8J2pGVKg6qVE4vV#Eo6+9iOehy&|B8cO`i^b~xjHLyWyVBWYT4251@~IW>=k3JY##B1MJ0*O9KAE6ke8spKl}wchi^;jGbVQZA-W$;*+0(Z$buU(jF_s4+XE~xGd)T6<pFBbupp%EF%TkLZRxFDpUreDNFVedvuPYr3bF#kw9;n0gt^x#3u#6Pc+A{(jA2#J|lPp63v&_yVj0h2?yRp%RPThnv(zRUPZItYRG8bTSq#S<bDcQkDk_|F**i2}*`R!yI?$~ZS!ise?d$VVe*ac-l-Ajp<j46lGRhLtV@Qa+F;03FQbKM?E=+qL98zb4Q(1}EF3vdKs;GEZYX+G%}Dm0HScY(W0D|#RX4=*;gek1a%CB!wo$)@t-Sfc}tpb6fLk%YFwt~K<iQM6gWy!8p?w__gv-GcH{zAJj_SOi2q{D`xAi0A_Vsgj#Kv@DaMEz<01MjV8C73jGr)l7lli$gUtsj0ZkYngs8tr$85;bp+VK4<!ZvN2*MoRDao<&PG7sN(C>h%TivvhXIuvRg(bbSmaYv-j-K&8|79<ULdYg{mc<P}-{79ZookVnXm=+MXHN3Q_d4BkZmx(Js~zg6gg!V3iZdqL}OCXLeu+5kF1rCPSL=_RNCHSYTI09n?*}f-3ByxpO!eUzq3crl~zYW7z~uhZPVp;wFE7tDZ}ZiNrlm%{*)~c^Dr;LAgQH{m@eqKr>1<#D_u|#%xw<Rj}e|nAf@T?rG2zqs^QCLHQCJJ>)FWn?mc=##X9i_f$3&y2N}6mVTO*X7dL75D{WPDlV}Y5yL1h<t*iL0?3plK75MJrIy7FN#bgnl5}TXP!S{6>|nI%O^#vok{P7M1!!6`j5|7s89!`_8&$BdwJE*BwxKwwDL!mdxPyFMbo88Zhia^(2PNuBi#avg;OY^YEawBo7O&^DN~n&izCra&!KX}vs;|-*^8VHq##*I0NkA@PVh-FJ)<&^VbI78lYfUh6ITeusi}Jo2U^Q-zi`1S;J}Zt9m}1fpOs*9%oE3v!*g4hFGdS}FuqG39S3(!P{DJazv3)_iSF64+DOKCpWTUs454o<Gsl|&>!aVmgq#~)I32CKRNvJ;vSLL<BWoGxfu$(yRNmZ1qx6#M#e6w^E*Cb3NNBMn1RrH5_l<v$g6?a0ToB>m?5lq3;U<!_eDFnsWZxs$=21UV3|F1^?gML*o)eDwAL&pdB-s81hOcV~O54aWRe<VfvyfEk6rn*Y*F~(6gWxr~WRKwjRut4I^kMO09Z{$5Jn~*gD(0>9=!$7>QoOb^Zz0jFud7uOG&*=4$r|-jag1}JI9OX&n6c2ffsd?tlxHqZEp|x2ETsZhoF=_;V9bT`>P8wELMX%j}>=dT1ROYYE+Cdb`r^0t<<#zv+)KgR^QOgjB)FEUZrz$5S%@nHceI6+ttoIVAMDFf%t}lBcQ&QH@j+=3RD{@6M=`37)!3f`Usfl8;CY&>k-jJ<Eh>&R&;vxnW98&f>#YgEkXh3@tP;L{_D+8?3;RE-8GD}hf)i@@^Sg;3cO!1Dc9@wC%u?0R9KA1pzSVp)Xm~L|4=7D$dM<Xq;P^J<jY#Zft1ld!~7}-c|MEqc!J^U6YG7Gw2m;xts<;fBNG@OJkM!AXA{Tn%8jv6j*wV>>71lDXPAB6^LeX3BL$Ayh^I#WJfLT2?N7JuBdM2JH!_^n@oB1sj)|2JM-?`n2y3(EduLhw!*6_IHRyO6Fi25yg>p(nr>&_EB0eDL*u7Jh|a6DzRFdS~|60Q6ah9|&SM;Sy`Wq(#pq@8lZuZGXd=6ja#jRgdhg{)ED*h3EfftrchO@!$;watCEmCtBZUcKc3_-f=L3h+zSAIL<Iu2wBii6&fUSKf5xW0g=bgOz0*U;g}|jlV?wB^D9K4l)iwu882nux?0S>Qn^cAFRX2@kADYtJv`NJK8W*4Qq0<5ymdwzVUK#UYh4-JnmeHrsH3#Ym0YI+_wZvUT>Mbk3<Ly?-dvJD#bIGj_r+>>8d;Et(QKtzH<rBsQtI!O2JW~KMi%1qPq>EYZy?~G7@G9Q(i%lZ?G<3K_G~d~ohw+Wt<m}nBKgK9Sgp92)g%Xnv{)^*jI@2HdVxa0;zTQ8z)qiW4KrNsv=GO9|4Y+Nq$zrif5`CXZaSb9`qloYDN+I$1qhaaOmA%L2eJ+8v|Fta-+s#8w-Rb#o^Drv#ya0P`}eAF$f2H1`nuchLU!;rcn{qk=Qs#wM>9bW8*n%+k~4HVRTQc@Z0=d5n;)jaiJ`s6IQas@<!Wa&zM#qqEz0SM{Y;SU3(WwQ-gG(yU(NjS!@LjdO_ONzjA=LEbl*+XR)La>H}7W2__V!`ZlbZsylS0TfT?-Cx(sL|>_b}A=*3%W7=UZL6<aliN4^OLXsY#S?__A&Kt}8o``akG+}t`qWLzcj_fD3vUs5y?*;g8GN3ZNC=ZzFsAz7ff!z%%qz2wy-c2T1i*84wUc7P6<{TZc(yF`B!e*D<$@q&hS%%h)ts+|1cI9!yf*@6XN*|D<^ZN;hT;khK%b7s7AUg~M+rX|um_enscm|!Mk4wOCxYk<U^E!V1}m^i$u<c4g~sG*Axvl9Ob5+ba_D7p$A8Bor;>5b~qN$u){gkka`yIHpG5SO3$7Gd$-3RWQ^F|Gp<Po7zVGWyeKZlxXwmZ3$AEFgkdF=O=Q2wCdd%+q$5VXW8L3gj^q!+sVrH^3(Ik#TH3=LmFd&rI?B0#jIF$;3jL(8*4e9v06KKu-k=mwv@<nFgY=k0a`=Jw@n-rG0>v1AT6sLS3T&E216xmrCrH_d+%bj%FTCex3_1kTTn)t<6EM$zBEHSV&-xPu61K#1N@0(CO2zz!$bsYn8p~Cs-G3w=6FXocZBL4E(v^iCu6f;z<~Ge{r=n>owgZc;AwMtrv4aAD3#?4iJg`U22*?tV+=+!D;8#roIfH_-s93d;|+a$k8JPX(K^V360)n&Q^@^<mPTIEYQs3^_}wAr~&o8xEAJBv=kb0sn>Y`6j2IjwB$jY6}wN$yruHUs^D0qMthKs-sj#Re0;W*2v_q}q@#o|K!%m`<2OvszOLi~FV`;X7X?N;?8BB(RimDg%QUR@gL>d2FwQtkP}8k$Cl#sY9NM=;YclvGP#QE5vRuLs#5-Fyl@K(nqb^>T{#jC&e6^yadZ;j!i%|3TIMCEcW9Ku&{iN6_PfjT<UF%_kCYyS0?$^)gjVf>xg@r%_cN4)b62_|M{GN_@e!0UYACyXfSnO_=M!VEF<)H;CQ+WPFh93(6aC3aF5vdp)F2#o;--7{CqDW4v?p8VFeGgsio)Bgtcj3u8Dwp*7y~5?<h(4dADga9&|3h;Qs<nF#)(Iv*oiicg>T)j5_Uh6AwAbXW-CD(HlrMU*Hx4|21zi-a6O;v?Y6Ew>leJsTEdsHbEki?eRYYUO@~9C#@ARV*g6lHD|E>S=_yMEks`x#v9C2y_1sfiEK^2Sy8nsND3sA}TQAYj_qAM$QGlF4`H3e_bqA#nqn?1Zt95e{I3KA8SptgYCZD!~c8ys$5NCLqG$g!WWzUcG`tZ6{zlXkc4|D}Wy4v<}<uB3}Ffg?N8K^isIg;k4k?6JXJ702^EMHHZ$%hJSp7%7|wCT9WPhz%de7hXEarodHS&}1#sW@w0>XkZO7rjx;pA!c`47+`8&Is0;yYHb(<Ma&{gRyXhf34>xHB?pHT3)gSt*`yBN!2mc{LNkCUIV3Tv(ne`>1tgMu?iTbmjR*o9K9}U+hq@H~OAO5_eK5F!fiDX9xf1H0G6TsqL^Ka&lP%nuPrs8hiscX76^eORCfjk_Pg|z(=P8_EW;m>m>OFhY7OfK|S+A2<0c=hGSZMqTg|rc$wVoaTRU={W4TKkPVLX_9tK2bsICaXNwp-<`KE+1xnimC7Exdt0qn?wi&hrNv4Xb(Dlxh6K1bDnvd%8<jcx-YSlqm=EUNff#Qs)L_@}TQIBotmwbJv@M$X(Y7MfzjGe~rD-DKi-gcUU^>Xt1;7#rT-w*_2*#fg3NLuEk|>Z|+hU<(tNG%c`v&CMsTi0<q&m1Y-@cmH@z-jcRs@r&=ytS+1ZV)AKP{e>q1=vsiMV^zwbfNeiWim#AM%?t4d411OM+G|(c516Nr~%8%E?4BhVh&~2)t1lf$JAt=ERy`bNw^uM}fBgedRnJU$Bjnf-mqkRiNt68g@5`Q|}ei5P0!bT?S8}5OqL}gK*73FLq=U~wsnXo_^#D%&gwO};ZHS=kn(7p=&Z#-vKm4(xNf0XLn!8EEi%?3!0+|YCkv68}(Pd^2hgd0jnY`A^!UjfhA8MK{p{ESKh<;&uPNslTYnYD_wJjCv4RgpKX{y}bQ2)fGGvWJ-OrkhNmE`n;ZM&60n3VBC>^dT)UDO%X7#_JwRi3?a-{;bi99?m@@Hi0F9CL`nPXRrqh24=m3LddV+b<Y8}kXIPoE#LWTPz-}oLq08~fQijVJmKJ2o{BRd^f?Wvjy6M^E`;OdkjIiUnaJ@M2h<X%@8dRQrYeT|D-n^^rLZEq`MO1{AT^1eUXW$8WHhhSN83qfrN){rl>{_rmDO3KkG%a3=<3p@rYN=wGCo+R!Jj1dc0W%-%tMdK?9B|aj!hzd7b?MVjQ($`gZ$ooi!=ylPO>Ee4g=~p&mN$G;Uu{q6fqPh7LAzTXA!^6x0;=L+fnveN$N-B=+-vj<>LqPzW(5r2j2$*qM&zI2#{pV*xstnUetp9?ZSA)&Fy)yc>tN}r?*f3$OM=Jc%$#!kt2vb=I<8x4m-rT8dnzHFS#6%OUCG3GEVWv>j+tGD-crN_^WIK(BA1nPIe>Js=Zd}Yox$AE2Z3_<1BaRU5!N$@9lsl@_8O6zA=Qi%)Y9l#qi{AW(#MY(0pn|Sq(DrqWMA>&7n`VWIanX0M=V)u!Qq>sUdW$9<9$V_W?g9?12V1A%Zz3qv@w&t;3|t3G6i~9D!ZC2}qxxof*bFs%zi7$y(K6vL%8&+K;;`&>gwa?Pn$A@m=Bjx-tp7zY@S9d-=yt<7&9L3I!~UUXB&LT`M`W;w8%*OcoGwesLu7)C3tNd36dNwPu{gLAB^|JGbvzjI9?e4m-VkU5E7HnSH7EXIWYP(QTw^aMO}n(YBHLW+UZQ<O=o7Z%6+E7}lXP4eb<eGc=x{g0V($Os_0WxVQA^_bJ&Lnx(3yb8&UU$6J^N9(Jy$c2w{ws13U|W%9*XK))FM)5zHFnO!~_1a#UO@A{szcDl8vN7r~2O|OIkB`Nfp&7eB!3ja^Y1&`CN2zG<we+A|}Lb#~Eg^$#SCPDS*DYb(VT_L1va8?-&8-n;zTh#Upa0w$A>MreK+MNQLc3Rex!Zil5BTvsr=%B9eKT|^BnTU-_g!Yy{tcfN@F}8KG8d&oU!PawsNM?_)8=rcc13Xe@F^zM0KvbpJ2aq?f#dQO(w4898Bppn{H;1MKF1e!B%k|w<LZoQA3xLX#7i1@)<3+yJH;z;aJnuuETA4mHA%MTegbH)1v;3LUY*K?4x_o)yc)Z?`^8rTioP%A4n<CSLpt{YbO!5^KC={C?3^k9s#k76r?nig{@^ihIp-Oc)kqlqn7ux`<$j7Fq(p>~1feE6tGNLwB@vw@19Qdk{HxICIvvYYE)PHBbq{#fgf9?U@>(^(ca62-g0+v96@5cAMOluzZB=!BpG?r9fjnk)^Y0NI*V24VcQdZ{&zRjP4(c@jJ=eGYLYA`3gr?lEmwJvhYv2be%{_Wbqa4L)2VJw3VQ90%><RgMUC_9g7fjmVV>MYNyUtg(|q0UpuJOB~RcGBH)W3=*|WQ*Z<Zz@FmNJiI%D_uoLjB`?u0^qEgeB659^W)s_R6{D$Ih0{!FfuLAnFy+UhAi<^@H)WGTif5$?fDqn3f_SLMB=Yr@0VNx9x1zJGqn!mf3nbjSj3WB>lijL*Ba3x?56<_00&WH-wh`~Fb0Up80pDzZoLf%z@%9j@<Te{4o8-FyRVGx53Hn%?Kfc|89orDJ>@Vgppm3~LY@yVb>AYEewz*+Dlb`SQx;;Dd})vt-ePHsbRrIlqc@1Dg!buLBZm7jne-#X4O_53(OW82w_yf&0_oGDhMQEH>%G#$gMeaO%RhNJbGEQ|py5ysNZ5*$={O0PLXKgZeY(#lL9qrybKdXGnv}Y={L*i$wP@~cxFF6VjT`(ODA-F}y!##AeJIHQA>nDhYZ|L&Hmx)!9I9}m&i@uz6L+qwSU?xct&V6oRF2RhSknc6JVGqRHdnCx6sGDCW+g#`1KF0$LRp9Fzm-`UL?GRl;S|O`tf=8?c{tUl<$1t1PBlU^Z}jRQYjg@)97BpH&T~F^Ho|d79Cd9&7gD=Jw6R9_p7K0}07*mdK7VXD@+{=aAdm|onO09c+#96A{xbEG3iQ+vEtNoL_FJKpHKw!S>HB|q9WN%Fr5$uL4_CkO=Q8ItQ!TymWSvmbVY}fxU$qQL`z<E(p=Pu7IjecU#K(Kk@(t8Ihkz-l1#_m$v(f%UF|9r{7N5me9ZA`~30*aZ?I!#*9^B=y+Xia!azsq(QDF{(;^V4~*|H8dby-pVcvyvwVyBtewWoC!j`4XqMcLgk<kVJ($hg2T+5`(>>7yST%O6~)`+b-wlwSF}634N${m+sWT+Zu0ctMl6H51*|2Y6WQ90ARSb!<L<&&_)PQqQ)PH`uQpZC7?t<lWjF%1lIk4lHCZa9yzh1BIkVE(=<RU#Vo5g68B=EWC?9yP||Y^J;l#2B5M13Ore)g|J7IAu|#~KiDfZQAT6L4E2W1JR*i^=4IdA`A;vcxd#jdbb;REX<Lz_x}n+zJV(MTwy~K9p%x?;SB{c`^`PN^Sir<@0_rWqf23Ii?Po=Jxqi{}KW%U`b<gv%GYK!$){AbkxZp#fdN<l2#BT$(XPCv~mxxsh+}Q;WPhhyzh&7)tcFKoKvCC>t`={-Y=6_&mq1kLp@=BSRszT>Gu-4?3=qZqTQPFM2Xz0f`^NFhld0jKHPNLY}cI>m!iZoy7HV!4tJh_Xd9(G~)o#-hiMIs6vf^IZ?GtT8)N`ER@=oA%NM0h)r12xC)3oYx`PL6`Q6k~j1A>Z%NP~`b;<Go@gOt^OOhmVP@!a!Q7ufxrC2$mc>(k@yY6RzG++IAq7699#RWXUk~Y8F{@cUU#jg{Z*~E{JxgFf1P8mV=MrlrY8ml5j`ZQclqi@uAkXu{;M;uENfg!lvk8Pf$-5_`qPS+y5y`g66q3#`%d6wowq)RU2OvMV?>iNH!+JhJh6qe0^wq@d<y%!WUo(#iC4a1Rm}yG!#kW%pVI84hNIjv$S#6!ol6KEYCEn5QR%Tf$lhB$-rmD)sqF*g)=Z%$)=UYG}$K>1K({!^hq5PJQZ3p{?#yc`_?>4G=3_`_0YBm7OI7G8Omu!u{7LAL=RV(`pEHEA`|V@!YY8IU5;fC&%RNcaBSclAsZ}1rHSBaJCG6dSN|g9EujE2!ovW5?3iT&U=F*DWE&M*Mx7^UTqWzUvcg*TN^Bu+RJ30s!;yJDrE-*!F)nDv;Uwo?F;1JqcjYK^&ag+K6cq~oi$$VPt1o_e4>qykU^6AU76nIKhGlVJIV;9dMK;198q0OG$<5-@jK9o7>1DdDD@ul$F>phzFU4C6g{C{WE}Te2$z7h~PwXXgHk>m`R+NUXkrNF-(M=`T#3#C_f|}6$!533EtHRm@917(p$;DUk=<Fw(4bSM3cGeaH6HCe^`>`~5LyyD?7HoIC&i(<mUnH@G!BRohs!=<u0_D`;fCwIA&z?*PwsLaxp&l;FWdOZEr<a|<K~M8Q3r75Dd>2zmd&ANkaz1VDfE_C^$BjOeFe)!?ToYyHn}EAjwkF_fn3OS`iw-?mZ3!A254b*{?n5=EO(<+m8VD#oY>W>U_=|c8)ExOx{*#n#3hKDA^iYfA<@~Aj`=S_)^GmYUFYh>w#+MnZAduR@Sv7euBzf~~7K_e+Zi~Lq0FC{~Y-6_RRdF=`JuJV}6yntsd$A4jl0@S{>Oa5CxM@ePGvP`Q{|pourDZ%Nq~G=s8D3d@o7Dy`egx{Km=9ChFt!vBdJ&wB%6zD%R{<?_?@C?(YdXwFCEmPg#7GLcgnL%T!B{44TCZJC;C}kC;R}xZ`~qpTDVL-R46cn>bl^3O;Xio~QDZEBp$QPRam2?OSWlnlAbBvs;o_X=?}1!%WA){bExC@wU;i-cgB90gKGb{dSeqA6(Fx~#p$R1NhNe{O2&CMH7Xgbg0f8Q<$m40QqC!R>*pKZAdhKK(q8^DOoP}m!vTdS^clWM`?`{WtfeFOMv?JgUE=)Ues~K!#^d@0!k-0QRVz}QW)-d<Q*mjq>{c}Q2cijb{`Cp-YiO!U7h<R_ZDvuL~G_6uh0)H`oCt^L_(YZMQq24ZYJ;^m$byKHj$>vtzk&;wfb@Diis4rBNso8v7L3me0(~0?@5sb{Gl1%YVlt3j~wF5XMD1kdJf5k(7r!7<g3DMn`nILW0E%48EokPk;4pEOFT<Aw(E0-R*(mEAJb0>0~h8HxKb_k24#e18ba=#_J>`E^&rG{c(SfkqHIE*cYT{sL9m<!;hoyy_&QTP{0M%Lone6R?-`c(R$7bcD<Ur3AHF*qy?4kZ*LUwE^F@#3iqm**#RZlypSpXEPYv~?W6lOlU*K6kqInlg~i&+^jh2Q-o*fH^fB2qa(B!bn$L9VWX9!de3Uq}Oh%<Yk5@q-4NztoD0Zjnda>{>&-Lg0`vlADhy7i3ucMZ~ZdW_{V>OHTw?l(I7Wnku)lsbGqV<g?bLd`?5$+3{@qTmeOK1<{-FPU)JN>mgv(H<|M>YV6&XFsf%o#Sj$(arAo49Bc~TxR(FtJv<`+@B+N{y79m~!Id&X2;Y{jz6d-Ss7yRv#abC<}?ET1pRhW~ut6?2FCNJ5`>O1?J_b1MAH%3N-I&$b<M6tkrLy(lW)c&=Q%FL&?;~5K5W=R7sC9XSc(;V7_hKw%^f)NK*+FF~JI3<~m?j+Q87bih+&-5)eBB1E37U+L3=+`iVU_o^5<Q<A3FeuW5OT%#0?e2cCaZFb=aL-ucIo)1!j;MC1lk|e<0Nk!+M>rJZ+pL>A%*%H(h>ZllM7w7)I2?RN&Vj=`l-aH8nlA!G@_!T5=A7VSQ)+RY&K}SK_=+I`tCSf_pi@XtPakRz24)#2kTBi#N0`9v{D?vdtD0*TU@LElf_R(NprG$d#w6o5BQ;TtR4xL!H1b|GXJlFlHW)2K!ODy1O+m_?zdLrU2JOI`Jc%*`1@)BuY@-cwi(j<twcY0a#yv!>cJ|{t3*&U;-8+sk>C$OyMxqvxcX9}5RA0uGZDhDW2RR6%T?a|60XFcHaw7|%TZ+fb*>*uvvm4V-%8o?vg-{Jo-1<AO92#q@?wr`n>>Zr=-`JCb<3TBwqxxU22n%&%hFngLJw$}e8c}(=f&D|s-m(m8C)3(KT_-LKg)PXgOh0CaAJ8?TK0r0yrD{WpXo?q0;C78!UbYLQa+}1J>-{syOJsboTc|@1bX0b{j7YZc%S69|MkH3=&4$WG7cQ=wtXptTfQ?UOXGJ!~vW%+mZDn}5VhF;CM0Bs{bam0kAK*4vC1uYh-Qvzj*X3$*(W+^17;vZS>P!Nj#;kZNylz2T+9jWv%PZv>-ysFb<tgfhSYivg56rMj+_Jp?+~4WVa`~EzH=*jk?Jix6>DjY10{Zwr1_vq>zBr&uY*4@Fz0)tVCrNZ&mR$p-Ru9?zI`(YN@s^=Sf(5hbMQ#BUchUshXJ;OiUfSO*Ag;<5^!ZAw*cU7{C9%42bVaHkffCtElGqIeneb;0l6zizk8(u^<*QQhaxA5SOGXOPr$KgJEmIg{<j)1@*a`4BtE6mZl~m`VQB1cBY~RgbkYC$#R=%lo_dv9B!aH=V0a|tPdVD8$a})_3znGYsL2dGX$?+0bhA!CbEYg4|v=U)r8aJv#Qlw5!>{;-VsA?)qs~ArG`HssreLo1rO4|^kh5NJ#!Fuo!ZT@#l?cl(w6D%vZ0iE6mNb}lNbTG-P5g6zj!c5#k)PrBBnpepAipP;Bk{oHs2!({?hnu9Q1!NecZJr@(a_tPP-;J&2Pc6#%D$pa%RK^#cD;;{0JHR=v*S>D-bS+&~@K|$jTmflBEMy&PCEqpo4&ohSD5GdB5}G8RCHw|x&NRY@xl<Al8{0~<MQx|72;HI0KrrlIyVcJmKx8VE0f*x%`!(OIO8Goor#?-q(S~NldHx5w7RI*<-m|g-mT;d2>`pcN7l0-s*vOXQoyPH}OKFk6!>CGnoJh|J{Z3)%tVCaT{6>+fEv(j_ZVLA_xIHF5B}QtE$Rlr>^2%vy-p(>Z%pJ2^Jy5i?o%$3PXsY%3>8vzxr3WtM2-Rb!B*$XiIOf#aA9aB`Ej&(66o!7<><_2=a4X6o7|*(iHPHYIT~qMw<3|sJf%k6`os`I;+th<Z3-GxpJ%H%a1OVq*$^P8+ue&Y5_l1Ossqim%aitod#SP%TZzgaYXs|9NamJP*T^;T-7$sV##z$8!g40?Yqmw0p;%0}{4S>Zk_)6+hSNr*B1S)cVodDEBx!oG5t$qNvcqZD-SztZ+N%0{T*t>sVSJ3B&ngM8-P5iC9sOl#*`wR^{<;PXvMZWYbunYOL5BOv@<HR33D**9JRGek|XazA&HheNKP9eCxE|nb_cu(%*8UO2~nQRG<qZiz_1<2FMDsz&Kzp?xOrnAC4F2R)~N5}n5(ZXt2-U7HEBDh#DNC#UJ4$(=oD&mX^G?qt6u&iWkOZ2>p2r~#iq$u2pb;e+OB?k_Dnz-bhgtiZ|15<%bauSz(@N}ktx}Ij^m|~R7pR?<Lbt2Z867ZCVs7iBv-xjRd0PIrm4w;KL@h|BV&OF~<D=~pO<A*%k&ycA$=z_IVCl6#8!YnPGE4o0Zs7m%6)`=dGgwpRT--^Oa|98R_GFk=GZc%iL!2uG$_}jj`ps^S;jqs`{go$Y_LE;AcOGcp4&_R^bt&`r-H+f7`#dH~OdQsnDH!?^#C;gasYPd1VPjqLhM9OQ?Q(WLLldonK2=n4nE#N|!C>ggSS5(mhW*Y>4ecsBO^s^71;+IF93TMl?+GnV7urs)8P!TZiIEQb~^;fnd+i}MV#In7oV%9aX#KUQ3b;052WE>(2xsOd2PMa}S5W;D7^;!nR8#w{#fV0vV_N7nJO<NklxSDnQDsifbTbxdETU1Cy(V`zsLGnql^O|T#J*HgFtZltY+V`;84Qfe~aCwEdNM}#TCI&5(SKHvAI0@Fzj`bQHhwIINF|OTjEUx=wJNY|>!r!tMHj_To=+ywqs>E4~Z6>8_nQ*wOzD89VMJl#3ARATALvN)9sMW$20+~Rx8pVAP?Rn_x#=(_7nmm?sEeAvFp#>Xa$6>VepGkw<EyFVKEbL3-5G{)XnXGQMmNIl}-^#?>3hZr<7^FzusX5i+RfTg(qu^PY8<fU3*e>)b_s!T3^P00vCUJVFeE|YYJ~~@ljdNG_C>;AkqwiDB?wwfQp1${ZXjI4lP1WIm{}Ey$I4?hx132RVem<ujLsG=j0$1(vWL7O$5srd|qpQ@^taoabb|}?Fa!+(A=LfDGo_7ySAlNp~W9n3L_wn)}!B1dI<=#Jj#HC_y23%pkZ*yt{lRyMiC?b7}=~Wi7O(;lJAQjq8O{m8KqCTW1tlxr)L(c}L8WfhYzdc#z94$>Xk)N>%aCc2t^O`(6B~A+7r){xTzXHJyt6wrn0B*mq$ZH!NE#dEJLceN?PVz1P$o{KTt&f~N6)YeL8g9f;$N)^8K>C^eK&^HEtgjZx5>VNnaQws+IPn2$A|~EYg($dpDLySP25hEE<$rg92@};?ObetBaxhEQX;}r}cM^fmLt>0ZFLrDJu0#e}Z@u$6zBan;VW3~=Laj+L59TQ)PJQqK3jWe@%_BP8kgyM3-Gy+?+19`4C@`1A`U`m0_Vm7L_(5*fpit6Ct=bOq1=hH!Wc~Yb{57u0VDe$Pdd{xP^#y3UG!${AYh!|*egfS6rD!U~pg2~Q>?X&xbxO|yK7z(FM`)t>98o^^QNKOJAhMB5JmJ#|+uczC1cj1Q>S{g&Y{8SHnbWE?%2jYZ&D#9*+5*oCjV!V-ybQcm@r%Jb_u*(h3C&vF3jsWb#_tMyB`8H4)eIQ*ok|a>oU>s$FNqD!{C%9>KG{olLER}#P55kxNpAxguW)(L1*mJKA#nW{(mJHSDp};q(yN8mLO7`@D44ycz(=(ZSJLpciN{r1PFlB4gJoCoVVT^)K!f!EYGPpP#<HahunnsfMMg(q-5JKaW(m&Oh3X>xU#j;e>V1B#t3u<cHfURS3d!7L2u+Ba<Y{XVo3OGS2CZF(DEw@7_VHMM32cP1sTdaOO0h_F;`CGru3c)@Y+sBpiscNoGO41uX9@aqH(op;qYYS;`4Vbi3B7sZ<E0X?DBT!xqhPRN_1Ow6*Wt^12P$IyU}zaTj($yE9+mPh{eZEgbHb`wl{Qj&9R!PxLWJv#NbyKBZVnj2-GL1i5zvk%SKd&NOjA#P!h|3}yQXaxbQb^$uG=TQPnJF@O+gnRs~?)Z#;>}hPQ)<MW6or1WDW3CKxkken}bB!uI%yMEb8e<U_ftMrSt+!L*!T1oe%RZRIG*6T$l^);KG?HR7Ul=#X|m_R~d-FY(&h)r{B?`N$^6~Bwb)MBP=WM%us**Jj50U_y$rTq0f#Yo=8bJ5fCp90$=bVL@P5vplZ%Y1ixw|dxHj=&0*cNnH$HT9_^DC&P@cWbG_XoI3r`3ps8obet3(=_!L{$(Gs_t2b3l6GiYw8Na^*gQf*JK1(!yv9D`)?05`9IzW}{C3?PVWBlH<w67PVbXz#<e?Vg;$RF<nuI}w}*KHzpJsTM`?!ae=iUi1-+`Lk<c?~bi>FyQ3mfW$K{eS&5$9p+y{8BLH8IJQM)-LGx$KAetjvn&ij0XR3@r(v~Wk?Tqxvj;+bt@&xFH$O6UPY>P!9H9q#7?{-<oIqv6aq2Bz;UpkMWTR26S77!6O&(%Hh;W%P4bg{__N;@wKT|<@7eJ2Hav71Yny#(}?_A_fSBKUcwP{VV{Rb5#&P>ig#<b!U-P_&e1hHB7qR}iGm4(6*akg4Ty_XDK4u3Gc-THjHTL<sz*=JSx4+WC_m$Wy$8)l}VKXs3EhFEKP)7|}poIy=sWM+~Q?sb<m5S<&kid}ZV3D+}a?pF-OXd|*!VK+_LBspP>3-lOSk|<fcI1Zd&Lo%-KOpd3Sfub9;4uYoHYkUpKhO#1`1Tu;>t+j_o4<XB%8(JybE#UY#>wTw}XT!aO3uetUP3iN9kNW8%TVCFw(gx+q?rH3sE0H<RC&9>HIf8<~q=w+ZUe&(dXRp*&#A$F|Kk9^#FPN?PzOkCuqm?BsA(6f4FdRg*)QFcnp%}<@+Xf;)%QtJ>BC?4CT72;3_%_4nbP!Ss;Mgxdn)HeYkR@)kV$RuvR=(S>ZTrjZ<5u?Ra>6?7rLUF^9FW%juQa?Aj;>jALZ`)mY4(Bt?10G$ZOQy_u(8<ll^6LpptwTL5YrfgnwIL9<b0iH__w5Hj<tyfwo^CE*p96My{x5$*ATbuTp0-l@Y}3)N#Yrxa3DuhB=o^~sw6{L1seIi!ax!wRe&mT(GIEb1>$i5AWCa&>u${zkhT*)tqEW1Gy!~XdO#e)GdWJajFn(WyZT2{3E`BmiN?7Ip{Q-KbDiRQ@_6V1RKz>TS2}LaO~N7WeNte8?ieTg62lagg8coRQTiJ?V?cP%syhk~aNW9!FK@*wabEu(OyzPu0j1JMWuwyWqLj_IyBa5eJ@E&P5r~@kg`a`f(kK8vs}zPWrC(qxKhH8p-PV$6ZX$<Ho~<IKz}1|`wVp>nwm)B-6^+0h)b44XX^_9GYTdOK*5O|CcYEQ`9lBkP9CeW|vZo=UIq*!HBPhOZX>A2sb}WM}^S&InIN+U_n9`-{t!g0?TO)!U6pc1<o^mEO<GD$(6YpY3zRWFNvR)*FqBsW3S&$G{>F3dFkO$L(qwD)LbkhTX6&LTbK0kFSx2P#-fSqZp&I+)aC0&lHp><!E&K_LrFU^|e#`24g<9Ea-=Tsar7vO^|(n*(V$$1Auj+1z`0!P>gSQeXxUa-g)@b|nCRd{4@q!N0mUlYRbN4Oj2c>nZ{pVx)4uR!*RztogHMca0DI5MGWNEmTy+y=@ySP$Hb`Og7PR&&YYX=f>xVpUsxJ_Cn62)xX=nJ=d`mRz0O_rfAma7p}9u9^B5?tJOt&|5kfcFgiRVT-tDk)ZR6EHk-<+<u|jMk&ZXmjZ)Ek-ss`-iUE^*lhy&O9&*&jdhEN(WF=KWdnZInXsPsghL5H?e$!CmL7jR{(RTohl^T(;!OTtx_$y+A+jx|U@I!n?P_V?(inA8CKkl_Ef#$6gqQ&J=L7td^<^nS()Y-J5*iKGB%>TBsUV!K3u9O|maZ1XUzQkS<in!@(Bz{##euL!M8$Ej9veT8<A@k-;c4Q5O}uQ8Z)w3*IqH6;l{s11n?!~(A7Hnkq&i30yIk3JTT)WN_TEBN)sqT%K+vP(3>tz`r3ENl>V;vUV}7zy3r5l-Su62Oxp{4nUW{nky2cwIHjrv2t`eK5G%#`_<1+T3<K7rH0n7j%bV-^gU4+Jp7`2ncaV=XOj<mvkKxfLT$0Vpg{DNO0EwmUj?YNLe^nAr9A~#?Nk6?rEZuuT7pE4v2$$A?m>ndkZH_X7sL9H-E!&U*j!Ui<Sgex%*2x%Q2o3(q|?dT0hfQAf*B=B5PnIo8JMC_|-9ZMpJCoGUZjlbMrmdiv<ooBX9OP!_rjpjCqVqQehYQ+X1d85S>5ckVweg)XxKAFI;9#hLaOMDDzgh0Ekjw55p;hDT$3RQ#<o0M|UBnt{NT_>ij`+C2|^eqdfcONWa=@%93J8nBJ!J&q{Z_@IUI&_^%Jco>1K&d#U8gekmN-_a=>(AAz-WZ$2osqhNmJ4<!qA|R3_yUNo$Izb{YBjhW)UXT;M3K0_1i&l)w{N1d<TGSLv>f#VCJ#6+sO>|x!Ku9~byDL#KJ3;#1JO4{V3uo9T2&Sf1YiS${Gm(`68GgVrWrcT%j*tEAGA3ppY_H&J5rNj1R@<fMeBTxM5VJda22VO-YT~5nYun_N2Vm)oxYzJt5S!4R2Ma0$$&B}XAw<<T*R$`CaZFv`-w^d4+WAElfhes03l^Uk0Abbjka8Ks&%dYUiJezsTdsbhg7fa4;9!l8$yXr*=<2yypG~}rEqXl^snkEpTC@P!3PV&jK3olP$tKWs||*+BO+{|Jvc(R&*I6}&rTo|io8e+qLzEhliAc;ea%-6g3kB6<<vYK!wom*Q1DMVFRKy?4zh4upH{r4Y&7Q{iB<WleNT!23Q_^d!>FiPDf}WMRL~F=r@pX-B<gE=St`f7Ey}BhRD2+9W1azPS=QF3Yf~YVthNg#WG(sjFl;cpWh2Jl$Epxizy2swde<>Ry5InNWKNM#fcu_=Su+~LK_Y<y=B#G7Zn6}w*`=-r2?^*=w9(T7HxQZHIm=un5D({a=BWYUgq$Y*2H5=GzIuvYlDJA!(TNPqn}VLY3SXAn9R<5J+oT{m8Tdr`rPEb>*^eJhv9eutl3bE%IwB17VZX*J!5*Kr5rrVm)JLebuU*@#3X)hYru+AwhUTsO_Cz}r+wg?~?{ng`tQ6y$L@0E3Hy5Fs;P6mh0?}rv6IU(|31hN{dc3lm7;4f?=<U;jq(g$8@qc7{gkF%3gA^{9!5#CA;pb<TjYB2sbpb;vr|J=k6(H3FnS}9aG3~0_7Z4hQM$c4(m|ctvEB3Zm%mR7Wvg@Ra1)N9gX7LGFP`Fce2AsV|+vyfq(C$HjH!+_~{8;u;lQgkRvpE|R8a|V0fXy&_XK}z~T(_}4wYV3H5X%-RP7{qaI8}?b+{ErO>-44EuQ-fS9bM%}#^2qy=0i7u)yd>B5(-Gqv0BEohY{Ynl+0Tnrk@SJGyxUVP>(O;prNKAybVrBO3upZ%>d|gFcY*Ftb&(<^8ChT#NmuCM0=YFXv`_##=eTVk`1I^^QUv}%jqu0fW`ac7ZhfKPFZL^eq65e!&F1Fwkorkq&p4gh}4`KtuaALT{!9FEhY52nKauOk<*q%jX1D9Y=l50r@U4KtVcocc$?Y|4idp{r_yM~m$dO~u1*;viQ2Rl^{~5f0e-q8QoYvvStm@9gb5hg6*WFNZ$NvY$<9dsdr>iQcjvl<M-S*EoMGL5d3AI+TLnQ#yIM&)UweXG{n2yJbWh+w$IB<`i=JV}UiS^$mGVS?xFnqMjF-$n<c%cWoy}iQqZo$++2O?X{Uf0N_X7_TIltM=nE5!4h6u*hW7PBp1y~zAgy3k@@2{J&k$VKm?^XkS0%O$a$q?<KYGA~18BpxJs}y6X$6Wa#@<65vC;Q-<VmNBc{}w8;4B8F3zF~%%swB;1n%=T&tzbboF(he|fHF4vdY#h)D}$b!4pu2>VIui^IeztV{OKr{8cefnCgqp+#EUYm(SQ~#H?7icker*Y&_p|)b*vNeS<F6o$cj-1k>e|5-O2S;#LFlG<FsNe|9dyYM97v#YC2~8(jrD;o)^3|YyaH=vb*xADqc{t*<ThY{|$w5^)@J_#Ccv^ydVHl^B1o@#2_()R3k2B_AD|GeiU>y0Z1RTsv*=`@BtJ2+TNnc8f{h(Xm(ly=4!^M)lV6`bM+;oDv=wy9y-f@WrmqxH;R+pO{hNZp}-Ffvj1Bcz|SYl!Ba<Ga@0M>DB4QO3y2c)YiRs#HzEoPOzaNr8L;yb$Y`Z@{m+XnEvb@{V+sSGEuefIM|HYr!tdS)3729bvSL&I6mF0QpF{W|qHw6f9P)kEOVjX!{K`)d4mMNtK3#DyNO$|5*hyBwGX26I04F)Hv59rhQgv`3X~0y{xqk||*F>ijV=r8RhGLVLIk)PJLdVhAAXrUD+|_bQKSpaY<&cIJL1=Lx<Q+M)8EVwxJ~J^&1_K2GFt8gea$$SZ7_beT;FDD$T&pm{p~){xB7cVNA)b6B-@fjL5S?Dq7Q$6kgq7amY)w`R-@v?LkjJa<Tn<l{U89inKh^Xn8@Pkh^ntgAf<gE7^#R$`#BjY(vKkj?oo3OMH$*Ctt=OaD*8>9RIr2Mw7j~6!z-10(*-kByv!eJg*c}pUgYTIhLi{7;Fan}QGP=YzE;z`nb%rv{xymp`cwxZ?f(17As_HHBiRF^#sFiU_dV9@#$lE}ppgNx#(#52AjD>2^uJ1%R^gV8b&c(wICe2RT*bWE1<RXrO7KbXHeJ3KVGghb)he@Q=s?&LqvH7LA7!r)u7Q<}*RzWpe(&7U4DEu~R`j)-c?VX{eBB~*X^et|NeN^O<EkFfds;Q59dUeZR&T?ZlqYfSlxmx;0B3}vHNbaRfr7;$iX348*GuRc5;J~&gVq3nz`w#l0%51~^oIM_olQoyM0OCHWm?TriBBBlB>q0nI-xKh`xeT4(qD(N;A<Gp{0NjEm%4+A%PHK2WJy;yFQzsxKJOD7j@5EiRa=ADHzCu)8fRF_S8Gxo!)aDbwk`=J)*S4{8;`|G&{s8Jh$O|a|Yl<5Mj3AIkw6N5{z|al3Yeu<`?1$Z!gPxiwlSqucEFj(g|L8xItpK(Fu>jTUjZ~9o3^GO?foM&HoI0v_U+IFvp6BgRfMLDjQYshKRXpZ7-g-varz}&;a<s2J9uSr}<8IfC|I1oIKWu`Z=5_#37ez5nNZ8i2@2FMc^nuT<Dh{yhuNIj4G7bZbD(uK+NAAca#*;zH+%QT=$!byedl7;uCVIN$9-ot#n~=r$ph#VE<n4Cd=S#TL`aB6qJ|i$6NJ=maby0cSFv{2NB6fzoGQ=<p_gb(kM#MHxOhSgZJ<nTR{Nf+m?O<xmZ}C?ebW%s(u{evAkw|1Vk%&80;}~-7ogLuV*QItD6vcZ{%uWnH$C8E5`?chyc90q%)ZxK`<iHSBz5Fd%mON)Em%SJ$?!sVP4X2nU%WcI;=s}Iq-rr<Mm(<B9Ef^1#Rt(KikJMsepe_{k5vYq|D2ig<qQ_P3T2-a$p29_&+v(FR?1h?3=Rydh)xy;lI19Oz+;9)B3W<cHag;4pTgj^NjGtK+FH`XAXc$e;Ypn6Hp#a!3JYX;85(0rt6ZN=EWY^^(J3WLs!4SHg$QSLzykMGQGqjUN<7vbcJDM=<*9u80pVSz0=y5dWX!~^@dizb<ZzpELX&FA_YewwL+US(AtKbstaIlAa-I<eNBVu%g=-hfgU~XK|n}%1g9?cspX2GfKLgOg!HOAJkJF=sydT40lG*V?gWeT^<E!;9qcpH|;R}f%N5y60g2-zaW5(Jg(l;Gh<Xx`I*P$rfIK9-O)UoWq<uqYb-r&lA9N+*j$fMa(Vg<`Q-mZPo`pmLt#OfR8lM()<;&SjUry#EpW!JszPCz2w@96s|&1X%NaR^?chRXJMmnef={nF+sX*KT(wsGYCO*F3MA_*~tmH?AAVsXot9!mTdU@;!|;vJtn;LhtqV+PIw4(T15m8tEYahvX!y!Br*)i*2aXSjuSu0HZ(vARZ8i#PM)6Ceh?2bstng#}3L*M2SSEQJEMSWN3;69AL&6L%?7F2%7+N;n+pu1$vU-elwO);)UVWM~M2yU5ZH+<@2Fg*n$qHWR?uP%kpj2!Gc)K!I0cKiI-a0&)_|6vC-VS`eCCth+$N{O0IigD}4VkZg3!DY6Oo6%}5gU{mmI=4rR?>eNn|sLsiQYeOSu7x-A{hD3`x<W0t@4t#urM<QHh}*9<(y?qbN4h_kPcNobOXe<JpntXGs{;Vz*^wa?`J>VgNnCa^!{5sEiCQ@<|eF39Lne`Wm&|ASgUY4X&9g2fy!drxl8l8i02W$p$mb6xM*2(==Kk{xj5Y-iZ0(W2Oa8`+dCus<Iq(u+jGBGNk!9y1onutDk%3XuT_w)~8}paD{(0(Yf!%7N3QU6{;!9Pin3y;6R}aSSpjodiGw?1&YpLqNTg3|vEjWl_57`qWtC)7sG4R2Mzor9%@a(nY|E4lP#&05IgH_kaHO{a-37Po4&I6*xeB+Wo>TL`RV@S&Kjww>9t%;;i<I*vSS*BDd78wI;VAEIk0UNj=i{HDD*&Z@)8pTM$YIduK{za*ev4N67awoA((*OT1@nxhSdM>qYe3nn=9j=q7SmvH`kh5FL@dzp+G&8L4t|Tv@@>MyTzj{fhb!nKt*>!v_M8WRw>?Ud*LO&Q}zhWh(6)M<pDZ2vSP8))>W+nMDBC9OTcAx->l!#az5FAx)oJ5D4Qagso0B<<!98uOs{<q<3S0@at;^_3#<D$KyeL2;`Ck?~C)io4{77D_i_Mj7+$vV5v#1Wx=KjJI#CL6Sh_2YkxDOe&{!nAx`AD5tuLaQ15CBX8pE6#r=+LgtIz5PeF11R@4;*DT{Kd2+fDn_^SKpoU_Zs`&>?#My-Uk2L)Xg1MQJ-P}NC)M_1F{t;*SYEo0tC*A5s5<s5j+cIsVZPq=7mBne2ffNTO^xNg56Or(Z)i~r(5=6}g@d5+7hMGZn>B=c3eMDXARd+(dj<_0v!UxltIR|1owoOx`EU3<zwg0Z|RL1MfIk?7K8A_;|;q3z3z+%9V_rI^Hcp#Y2J53ZAKSdv~S2;h16{b~+2f^`;Y&wkpD7g<C2Y&mXDd`U}v7=9P;`ajBUdai(l+bt=Ll4u+X){Sqd&fNpF5-+zXAIX(b3CrQ5U7iF+O5n7@Z!^<gQA^3(PP<Qn78&wO!sly_-&pY^yV?_V_`s<3Kxtd7U4~-4Bt8#|oX=`yVNoaz+rhdkx#S567~6Dz+!<xsz4<Q6D2Qcu_^j(2qc|{rrG`|8xc9NFxyTu@{QH{nsQj1*gnQ1sPbgF_M;=ME0S2(MkQFs6Ed(3ojp^fM{e(hX%cK_d9FL2kvL6*eDpW2{OwDgA3IbB9|H4dF?^U(SDkXo8_W71dIw5eLt{V<s&?7SBjjtYF8!=s_T3{$!Ys~yr<McN_@%=2aSFo|ZH1=4i_kxQ}0e0+%tr;#+cM!E<`k{hcVq3j)>sn`g-l+{`!~S|CB)*kHL_S^s`fi~|Cy0Wxh<ONq`bxf}Da?S%-kp!wcgb4KW)w-?UELC`wfe8Iigs@c_TG<0(Gdh`p9KG{h^R&+x;>1zHpA~Vs3<B2ENLdC4ug|1ru}}3E(0Gk`Zj8O<P{z%i<(Nl-_XGKK)T$QaixG#c@h(oR#rS(TlV8+u-ji{C|EThl%i{<=lSZh!A^6H%r!xycBpp4(zMmb`%x(p)JK8C*(KSnb*K0IS6soQkl~@dmEtMXa7kwg`S)0l<d^f7#h-<jrkG4zFNEvKCBSA7SPxiG>|PvX+++kS+I$Gpuofm~1V9d4)-8_#&(V#KhDuNY?L)eiJ?!zUZWjY6Y7_=I9E)srwH~K0hZal$LVj@Er~(6IJEnACfR;Z~JmhHY-j2gCaYV;N{3o{sF6Q6d5^l{Nc}8ar8PCBD2i*=lV+OgUj`Mzm0*Pqen5s}QZAkH6QHUzSEGWp*ZB&a&NORjfxI!1WrihmY)NH6_jKs4Q884^60=(DQXu&j^k+%e0PqH-&h`xH>X5DZ(RX~7j=9Ccuw6)%5yv&K#aS34wFCq9ZUW3~?4*jfrg#kEDC8(+Zf@u(k`}6WlNK^s_ODmbFr}r`TS$i05CjpHF5Kuh~x)L}=lx_B)QEEib$X&t`SIMkeWRtIFo4EF0_Kgh$G{M?xcQI&p+8nmCd-T*<66v9CpbAotj|^%riR`W={dWwuBm|R!&2+oP3lDaBT1RW;)qci1ht-NPx7WZ6{?cYdV9)i@524q!UJA-OBcb3D46cP8*w$gKF;F|$YH)X)oyL+n9h<Br<s|l_^9fm}5BiQqn+3slRJO(hJAEBVxW+@6`Y|RO5J-d5oo&kN*WV_pQjg}#BC4y21cz>#t?9WBjXgo@ERgF1ZH-@S(kMoeC0L8^hX_-F_v|)tO+U7vc~01ua9h(N!94C$d1R>Absm{l^7LbmAO{y_L4gP&Ee=K3HE0(#md3?^&|rAECC`OsoE@|Yg6z#JgK!Bryyf(uZuHlOXRV=!VYJ@F^Re2s;FUl7D8SCs+~!!U1|Zy<-Nr_&s{j;AU>BE0@W`A)NiYY=Tw51D7iUqlx5BG2&c%iu7*|!q@@ktQ7eCKnfCT7Tav~olr{IiLEc8}61|rabakdFMjTGeLpD~>Bi(Pj9%_l&j%5Qs__|mH4pZL@dx3vrZ#|_i}s)*Lz1-lw9R*Ouw0<vAud~yyZWZrK_A;gTWUGK~CG?zy2vvJ#$j7(ay5exJoJppUQ^(r{p!ahpC%S38d4G~}zn%iU!Q9T5;!WZJe>9QNUb5n=Sm$;4ofM3dK0{I9~dKaiQB~D-=1#k$+$fwOK%jCO3re7a^HlcV@5+XVVCLG08yqC8zK)J+`_ICTEu^hJQo}51sPE(J7zWu(<%!l{0qn##iad1ZUY@k8p^7h0n>sUkYe&aI5h&4pDYhtAjjx5Q*6$OljC}M@L*I~FmK7C)<x|vbt4xcnWcZv&D!&nDT^#cK4!UF*5xb(OjQqpX6DT3DjY9T#$49Z@Sin>9bz4ys`A3<WR2~u9C0+D^HSy57dBVLs;jF%;Eoh5AAb--Eo{!0pc`6iFI?rR>Y0!Ac!g1jNBh}B)%g&A@nak^}N3N-V1Rj*>CG*fY*uEoU2B^<+JfN*|T#(VZ)@DfV`J1AGoeUHOkf<LsSmUkI=c`I`C5+C&;*cZv(rBJtv-{(>sv+Uu^RD3x(>CWDpvP}+^ZsFf5&wEH)I*IV&0XV6VDHttfeI;ow8RNNm&<u-&`6p$hjEIE(Eay^+7}~;TEocQxX9GwHpSVNqky!?A3H$@3u5uEde=RXvJ1h;?o(cXlo$x~IGy011&p?b?X1+<QhY>;g0=jU9mDetLZ)P~Zlkl{aHMk5K78z4=@cU7Gei1&ovKwK*8YPNae&toY$}qY*i*63dJh!j?{P%@BT`KFB16!`@<6?i__o;5+k<1UxesM4aXDnG9N{^qML9#dY>4uE=&ISKjrAlqK3|{oGAxtl|Ez?09Gw{A5!|{N(g&cC#t*^Yq-A_9j%qMdO+{N6>0Wa3$F29fx$jzFuIbf~@It`|EtlQUK_Gei=Z>mR=&hJD@##NU4sn6-ELj*#YWvG@ZLE{isamCO~@%5%~lW0=+Gm}LdJyuO1wKeTEzk}qnGJ@b}>v9aVYKl4}=2_WHZ4oiLeXl)ht^<eBvL=n)U9Gl7Qd@`<%etK0ui5Yeq+P)$8@)GV;de{)*~H7s3`uy~*NnS~V9BBA-QH5P)A096Yy#oUzLij3HQN{XfOFGPHJtl;wJ@<4MSOqIQ^W|QtZ^fz!xsiR;P&Y`yOnzKO_91QJSUlYZ45R3vDN7So$6%qyZsQ+oa$v@3O!vCThv#?@roTg`Ds)CRI;EpM+X}A%gPWSkxCV9huv^X%1ZGA)qzBz+1y95eK*n~7sYN&Oc-BJMK~;^d0;4)b{|&j+smOy&)TYz>mDXfwPpp*EEc#EbtL18VX=>q@G+0$7hu#R^(F<zR@=Cb_-QoTkLR3gKaHM^Aq27To?)e~?_j#n{aDb!e46&`Q2cNbTUGJ{ZB!TH?*BWHlD&}C8v`S9LV6rBmr)t1OS<=>rfQ?(>g&_;*sp&3wEWaN6B}BcOTlb>7x4EYM@_b+@8>6fj;1dAE#GJK%ZgqF2ENd64GHj=gLwJ`2jkHlX1TmkUbkwES;?+Uey0HpQ*IT?bp__;{Linsjz36nwa!sdHrP}WNxXC610tVIGZQ-ZjaVZ~IgomV0RY*Zye8a4d>Qd*Vx+Wk3xbc2uykS+MIdNN?jWhN5LpkBn>pmWdz)l)>ROkXbM7KUB9OQWr&q1bVYOS2h-A{EMqWX-U{6Yk8YS!nO+O78Nl2+=Qb9F_t2QH!4DQ}hl#!4^!iO=68S4&t;yy53JSBl%mq(YYsQsymy1#1jO8PQohv9=Mtnq*x_d;4@yePV|7iqKEF*|+G+MXH$`bF_v@ISUGnk=(le+fumUlaHxAp+m0*2E|zLH#(uF?ot{+L${yKG26@aC}4sN!)5TJiBgHt+<7P{FS$B;_k`7e+I5R<{PGYS%R1JSflRGVJ$ABI;xo;C@%x?9;qRBcO7|jQ5DSq6Ldv%)|KoQH|~z=bKE8G?{ot6(te6W1ir+&5#naCKn-i^@0Rr@+s!|XreVDYZjXZD+nd2WTF+JiV*`or#li%}z6(5!AL$<|dG;8Ole0z-88?1JTQ!q>3}s`d_byl%2@nj%ha0z{QdO!0%th4GneoS+u-wjkE^zfk?F6~R#RZTFhDcK2Dx(O<3kX+X%YoKj=E3$Zr|aStxJwgShs@=2z3eF4Px*JX8B{pTs+VLsbyt!#Myz015cp@4#5PC34Z;+akUpOtd1LT1opGR5s~-S?%#>X%1dBn=Y(^M%J&_@8L4@P(Ru1Eiz!tYIONHIpUHaWUi_6EUvuCq#F|!TG+zA-(QPO_fa#uz!A~emsA$4r%1s8gTD>xj2jbZIWX=si#^Nm0ghtTYqbsRp|Wx|AKxT>gv6{leW?M^k{W71ZVGkCf;y{c^(3=z4z)7&qan2tVdIg*a9L^zF(?oESYxQ>!-)NOigsRa|v$($QUykHF%cUA}fUqGcGSL_qlb}4Z$aXStdR9P(oqzmDtbQ1dOFvlnvm|GRi7WvVf702VdSM?G;T3Su9y6!PnNKqzM4}oP3FTCf|8LG0+q)s+E^~*8z4T+8RiK9L+0(x#K*bZlOoZgJCMCGkDdPCpnnxpO+WEHW-5uj?+)@Jwzt?vOuI@+;WMx;5|+&0=7a8_GoBVX3Z4(XD4qg6ReQcP2_1zL=drWQLdcNOj^n~me3W$;zc)~!3YKS(+Q*&=|<0ZCVoMwzx36QaWy8kKQVl?pGJfIU{atezQ1taQ79Vd^kxnf;LOfQ-4d;%WES{!f1~TX4C1Ob9km0oc+F<rXEl;DV5ivB#&S@O(o1!>mq2W90C13n?QApfkqtut?W4y3UFBIat=pqI?kd@mS_1I&GvBcOk<VC4w7#*=49Lo&nl7NJgk!2l%*o<#RWw6LoD6-&VL)+5DPVFqS>*4Go@8ey;GoEWu!!osq|AIFldYio1Lkr?zE<>r^WYctBA;G`d?9Tqu=I7vaGe#|#4UsF2T5dhmY3eVS1eC~9f{#947_IQZCt0_|~P*IU{|<AYZCT$XLJnnPL!k8pP|@~42M<g%sirR#>Z_;)7t?bdPtsmoDNh~rjGGf|M3Bf;1PhK_H5a6RcDW3raDs%0$;U0B*5+K5#lTGb;3(AEqYZ)YLg?swO^uC(E8FIz%JwlhIUDx=lmgO9;%1RBP;3fD*?CCBb81l&J1*ny}$pD*xEOoMM=HKuQ`DNP`Pj4;%qnKIv_(pLI(XrMPjc%SBMy@F&zk0eM2ac1#GpKQufngL7@v`&sugj@r#?oC>F!6h7pV*DbxP}uWCv1mW@zi{T9kUE|t8L=_)@|CMd^kc}ddRhEISu;k$&W2dfpJ+okqR9~gHoZ;|c~QVZ6hnqUghk;D+k880YhnXgHkQM{c-gwS!K(uRa$@v_0#^JB!(l|t_6oPbqUkIoA-@%)Z+d9?J*IBamR=|Cj90=P*StbJ09s7Kl~3h7h;TgbQ41)&UO?t7iTq`g;*dS+&V~l8nA>rf%JU(SF1RWhRTUDlIl19oRXc7;Sk_HG{#Z=Xtmffa6~wwiM?&XAmxV^MHtjdqY5eTY;JTxx8&fS%&}0~sMk-So#Kn8<&}L2f#8+njC9B(>E-r3^S0UEO<k)onbGqm}gM}Pyf?FZMrfa#F%$01w6>^%b<Y~OT`OKyyM{IfeX{42TU?&PVDD0h|Q-w}45c*MzvV(Sj^lTbG<p9lEpJyi!8%%NsrxX}lH@C(&nM!^_xj6_TdK*K}Ww$Dqb;v6`8)xxx=9flzpe^)1oaCeUB^he~jYt^^o-C68+y&p*={F|dgn+rSJgUsfsAKL6_kIl~1?Kh&SAH;X?WmSYfol55Uy4qDzZ-XfONz@NDoJr`58aEk$KzW2j3$f5@kLFkg3P)Z^4?XT&QmxArnJt>^$tmeQadGNs#_*TrlBP*0AucYf!RylH<W|$?@aWXV0vu7;8+w*f>D(Jd4P}R(oX(4HDSAn37(B&WAX@Sih6-~5*D$o4WTn<fo<kfDi_%ZM7=%sBrVCA3Q^gOC<&cQjacB`yp@={P=U(0%@nCcK>muY->k7R+90nYief%ntX%$l>v7q@Qu5vBXOEiOUF9@_$~@FkD7*f_yMVU#^jBMD<_2o_#z^MDaSNqa>BgJ^gBCWD)8<>p8{hTR6YgTUz@L<lUOjG6K1-ntvv)>9N{5I)Zx+5Y#tE?{gXu>{wCcsa?-u&?E%XO)9o1F=6^F#r_$2npLx>kQO5yVKgX6F)WPzZmsDlk;h%tAVzQR^+as^N^=1}{;KuPe*_`(=&VWQ9>D&P1l#TqFivRU5^=saX0#+?k!Po7i1{A@QzTIm&0gGAZ(Rs3C!=7*pOZet`FtY6-E<$}A!$ygL2LR9Ji8*Ru(Boq;vXNT+buwWAu5<zr60T?&(N3abGyCuQ0B41D#Ak~|9L3{*_aB*8GJyA&5{eD}WJs(d8q-Oh3_@Q#yoW5lV4>F%z|8@#^j_@d;d;+RCKW}OuiRzNVd71r<QTEL@D@ivw$|LhWIh@f+0k`3dG|R9Z23ekw70z3=+`2V+aI)dJz4j#U){40BJ1aEuaFa-y>#fZ8=A79yZN3<j?Pw^2jR{DXd!GtYUm0eh?IB5t#q~D~Y!W~~!@#NYi=63kMq9rIR9=V0^ZCeI!MqY?6hgR%-6py<f8jeO7{F^4-|Gg2(es<B;*^5o<n)pp)jZx{j7VqnE6fRJF*1%vqbdNm<w#=(&V*N9BpgCnenIr6l=y*Nu@J!0Zv4bJHny7TOKftjrkRKhVDwsbn)%Vs3iv1h2|VBhz>LYMOJ=!NUHvDOSWqp~IOfdVAJ&sB%oAB1S|jIQc!gJ>lviG-NvL$0**;{Ko8@XXe!?)*Vq5_@`P#q@;ZZrPT0QFoTM%d7mRG&JjdVm?w^pWN9fg-X8j4;Xp<oG8j$buwYjzW)5)8!_fQIeN0S!T>YzngRO5Lxd0FF$N_(~vN#}&Lb^M*x{<o#p|0QQ)}oG29C{mKK^RCBa07gWfwqGKiCK>6!eTp18A5owHn+%34kAZ-&#YS)z3WyP4vvZ?-4>riw$wO-&?YD+6}`Qv7?=*_C0D}?Nnq$G!%WlP=XrjIkK&wR$QDNwflazK}rd_75o7jBlJo19_96~X$4`D~EBHoWeY8A_-1=d2t`3jlRhnqq!i`9zNjbV5~1r~jyeZ*mp}0a+LWQ#GFH;1&rF<2GT!vjQaU1HsXd_lXppH35JE5EAMmEe)94GDf2_0x&=Xt-NHx218#2f<_;o<YOp{p0aR1vrag)Lh$AhprQt#IC+w&S-drA&1^V0Lr?`*V;AFIzL!U~N^58H4WFkp6jOVPo&_v5wgIU?`3}I$Y&z^WYT(3gy(y8?1K-KrLKk45eT$bIM)OGO*tg=#o1$%C5<AQ=o76P8gX}GE@IQb4eR6Ylwy|~H0wmHg=DUnDz-<JMZyZY@QT&DF%nCYZMuWx7Lg6@ZO7(BU0YMF(uCw(X;M#G+16D#s7W?)iT)RivU!8%A0}6Z?0R1&ZXa!1X2=#N9CONpYbQq9~Ycvh(it(ulB4&)@QeTuWIFj8W6?LEpT94Jri>qvw(4?CdSObDV>+feqI`C^i@}|Ss8FNoJ$?Tg^7K%!f=8l|(CT)l%f~Y(NoneZswrm%PV*mlKM~_Q)IzZZOmfh$vAb05APs|#I4(nHNi<9m~Ei<7+&j3J|k#3_~)I&Sn-uf~q-*zyX2H*l0BtRQ6E<7aEij5lyaH$55`S5s*9F`+$*|D;e4TNzP6RBP$0D^gXKc7-oaKFmwz0HNCOC}}l=4OwSJYJhzQIQy+nYcy>)mQW0UPCE!QtF@CkA2yYNj)iUqC<+>3-4xm|Bq8|tc<vRD|RZ^2@}&txLBc587p=k=9+HjueY9?N<kyaJL4susIRh&l&@mV=}a^ZZe#J8#NbUoNVEJ{Q*TIPm*h`Kk9#Jk|6l;BkK3K1gwHh0e1;dHqM$!<hRgi>1sj{=0}ImqOFKzYx7<1d6}y0h*3VvwQD^{++Ot*$IlKs9=CX49UqCE@bN*Tlp2{~){tD)Z_E+LIc|qp`Ey4RwUN%N5pA%56S;3)otsyeF27iIa7~WCAai)$w(QoR?{Cp0>`tjwt<;sc2U59X7cDKM-Hlx-<7Hl&!R87d}rz@O(u>8Aa1C*Kj%!NTn+X#(K&IJ%3^C%=0^A3<1j6t>!WfxKOJ@44|Ub-U8ZQ8jtPq`3O0odC}P0cv%QIf!PFwtF$^1{Zl$Zn$t_J<lEZNeoYfj4$kfx$0To;`7Dz6=ZZaAgRZzE6^ACQWtcZv}H|m9gojR_YvE+Dl~2C^jEMSJ~-#OMe@H9c6nm6luP_%Xt$>yjtM4+Eg)8){;Y*oeT~9I(ppdVW$|W7Kvziag4U#<*E`OtI(PyZhiFoM@<lxtUxSetMAQK<3u3rh=OU7FC0~`Kw<$=DOd*jC1)$ELPdFMrxa@;srx#rLtugi4PFYyZyOjA&Jt($1;R0`N);INB-{B*zXQw*)D9Sa1J#O^bM>5w7R-ndp;so6a&MjiZ7}iAKbhRfHhC&`^#C;y01!G?6NhLqA{tddMKcCL_G5QgApH@*QOzclGLS5?iVvewjXZDP<6vGq2AzmmI$7R#p%7zm*4axHfC-uEKZPzTq6rcGc{eTV1{6?4a0i42#fJo%%xZAV3|2Ti*bDc+q0{I|>1;v+8%=P=Ael1PzOoA_=F;UzOY5d}rrZmkkvb;lUM+CouhqIS(16BqI<F-a7jSNyUcM5pvKc*>TGjIr&3F1`<r^9Sk;)1E`JDnhbOS0K0W(MNOo-G0ERG&m2l$jmWs%|L(8|#2jRAYmN+T_RS2BW(Ogvy{4OAhhjj^gI-6F6vkyE9VGNqIvzuakWBTM8k1J65bMFZRdFau8m7R-|@bjCc!rlG1UZ&qcR9}b$uG&>({Lvlf(LPkc0q^WlLmZ5nPT@QZz8~1r*E?Z+$Z^s?n?{W3@OO~E5&$8-f`397x7u$J;sR!%)eA%jQ*(7hQL}NaDrsdozN^1-*I)o-OG&kr-F_>a8<M?^9Dx=ZkhOG`^lO5Z^mCwm;E}6IAzHAZxYp)w`yZ22-*S`E7I(t03Y|Tv!gMqF{RYz`eo~haKI_O+<_wOtpbg1hNql~+eRlbDI+2aIumm1+~_};FRm~dePpI!d*Mtu_Qd+y&o$gU0lId|R=qC(=5k<lnPa2)3`g3<1;hiy)xW|3%Gn=mdudu?oN)Z-;--jbF4;xapw&&djYX|v#gN-T^<RMj#kA!V2lgNqId5oBbjR$Lf7i4eg<5%B>@qd8{>%$ygE1PCA<9CR=u4nXDud+122nU-d<b83fT@7Rh?IR`8Ek<(Gn0|7XYjarLA0|po@GT1y9d&Q5sETQB#y^Eh|zQ?@H9GK?j?f>XT+_QOX|JuDVwqCpsZq>Q_5JtL=FtqR7J%5^g@2sP4N%H%Ve_tN|zgsqL+jC<X?Tbw%5{YXh3JU!%zUPje>*scAs~bnqW%HZ+-`XQDd*dDLzc!5V!F}m(;d1jwsM{>peTRTLqJ;V^qr0cy&%I@T{McFg`}m&R?ziqm$QxS8?bJKEsN2q6yXWA0@MUE8_s;A4G|cY|{dFbtKacFu-P;(YbC4lBC_^+J2$}c&xA%TdKK!@OIr!}EGCqGAWt89j7P@P1?e*s%yJLm%p)-4YaM`(B=p?&~y%-r^SFYR^TXy_ykGb9Y>N<ol>O$CVMEzle-P`XWM-OOZa&+hB{T}ynU~|hGJW>bi=xwNA#LX{yZ?}HQvF+UXF+oJg=4aW_xn;`<KKReO*>zkvLo}5+bzYP{Ob`(er4ptRrjiE2KrR{q@`Hg8O-M(A<1Tvzz2R&kyl=3maL|FMh;%e9J3vA}oezd{RW=b3JSw3LM+GE-f&&s=dgG%r!J+ZkbUqU(CLmWj90?T^9!wGw8!#D>*KVcLgf<x#Q3pt*!oh)~1LV`ObW}PVm<bgQh*Qzvob=dmbTlp?QAQI1^U-j4u%qGrGZhaE$L0g1`Do~v5ZPpSY%C8%K5ZFZ5>&}N2TOOe1_Q!w0>kl<Ol<;z2Q-2XI0=b~Wr&z0B&f+X_n4%S4DrfnRL8(>uj2-It2*jAzuuE@1a0a^1R$zz#8(2$QMaEuCP^4AIcJr)KYhJ$V@sTV0PeE?=q6_iTkE8eWrQQLaI<7ce~H_{aBIKD1HcHId3|B;%D1i0m${#emvnE{{YCYjXe_DE+I^m7cJZ;oNP*}Qe(z~yi9z&6$FTUIk;;&zC`A5Gibhvjt(jGHw&n)r!kz^8ZTE|<RbW5KW|f?Z$MsxbvOoj689K-1?eCA?`tYOl?>(qGv2a;3d&dM`Lg8F|u(>-QkK~2z72}FE1JZEUHv%2y%5}aUpRH+fK=VpW@^&BgRe`vh0JqDk?_EM(===QjHMf6!B2=Suc7;+TIe>#Kfy6Q-t=>A<<%4stq<Thb!L}d#_p19|BIzR=!Drp?b!VtjLgh=}xz)XCF)>jvRZJA74AV4Wkm$DhV}0)M=(DV6G5B7kMu*<kNxe|oC|tHq#PjiCD{Vfin@t9_*>EH#IZ2wJ6$+tITxj541J)!_h+dc$CQx_~;Sc>COh`;bL_C1d4T*-aLlue(A^#VnBqzCd;#}mVcv}C)Z4@_sj8%#Ow|W(2Q4qD;yPK1rFlAEo2f4juW`C`+dVhN32iRH$WBgwIDC<FkoAq9NQi`A+*rh>DmS&={8V!TN#iVFFH8rLrVe^7{!3Fc8tSLzbz3K*In-@$8l9Padu+ySK6BHo~croWzuCi3zD2b{nSM^Zx{jge?x5-8$&CO}4d~86f*!FF^AZ1~^y)d3}WzC9ZI5rtp@tcLwY_TddFZ#h?_{<F6HkYF<w2s8P);gPvDlzJ!I+;ddpvIvc64Olw!@1}yV=r{)@}G-Q@<M-7{!8cRaiwmE4?g~tyZrrP>|ZJ0I)1wm&%JktVE560Jnx(*iHP?R8y7lQiS}&>Z;!nn;m#%g{p$w~;Zh`d#VCZ|Zd*sMOGhp0qJ3ujXlIT(tTH(+TKni+P?E#f_&o?2u8h1RQyLk70}=dW=`G)5TNtAS2n-b_*B3j&=l>uFv|T=i+|j|;818mUevc)$ZyEk;u6cT-7~45IX#^{2ERl3HB7NAX*D+jn>CLS}($|&U_+3=j4*JMw9WRG%-sZcVKp#(v3mT9*)t`hWm>^h8(?kUb3=xwBlZDDjEV6SN+!zHeZ`uF>iZf#(BA-e6TzIBm%io+ZCoA?*!oo*VA!6N1fWj;h5<Vd##KgJ?b_nhXjt(0oq>@m9#3t-yqg{u3UV~m7&gLSc#H6w`eJ1n3P@D##d1!uD*_$)j{LoE?!9@qjlI&hzk1du#-Mjn5T!a(lV#8n$$N(`pm>?iQKmiXAVOoGnHo$vfO+X^5G;nS|Ht@%<G0mKsjZ|&iP$*Us{eMsmY(T;Q(9VD{7b|wLcTo>lg9gs+#gY&pO_4`Zl`t`j&tB{#<LjnTv6FVvG$dAmVLVhT>_XutC`71;sNiD&o(3V0^9sg@a6!Ta2@ek{sZha#xogb}6|#ZwaBP$%Wr;Wwk;n?+gm5M$B!h^uG%^|wBBdZGe`d%2x7$Ivjy?9Y-_Fi4W7@J6vINKzlalr8K3~)Y>0Gu1a+w`_F6Cnk#(kGNs>0wPLw-@Nlb2)gp#<z&Qi-X=Uc<MWiSGeqGL<<qX9i?WN!n+jEUj#@3WSP`!G)^!#$_3%@!<a8v>Q<+0*hdh0vLelNOeOK!GHiT2SKA88<t5s7A^@Mm<*?5qa7FvlXhG%6HHq1P!S1);G>g)5LkdZn#?-r(Gi7+RG#D5fK)CV9S#Krg#{SU2Id39sZ?xihC>I2gXy4vqe21Hksts8WRPGT+zX$IC{*FV>mCgk00a>R2_|^Z;o$+wglsAmkLY7#L1cjd8jOd62^Jd8#w#41jm2}Bkm0#xF5Llw&_XeGU_hS{T|zRHg|ZGEsH?-|#fdRbi`r;#mxfElEReivl|?O2lxM_IkM#aI__AHQ2;FVR@9)^mP`clZy86qmoz}$!RcNCZRWRrT5F<NHjERU$$_$Zjx4rhEFo`lP%!^$f{eV0j5Y_3lBu(m6Jvun8uPwprRm`ck1sb4oJ`j>}MpD@~sEkqxldz>8zM|<xGm@e4h%yya6cIT8w@4PtF0b^mo4@{EXALE@f2ibkW+o5W-WxSK+ei}0<dz+KCTCJ8w)28{fo>F5-k1t`+j=rZ-X1SCMI;JW8up`=%F=$%)muxs+eAc!trcIRh}d2tAyk{R>urM$9%g2gew!W=GmM2UbvBH;n3FwS)sGGLWvO2hdvU2>iB%M15awpSwil&3FU<g<1iCK1m^KjT@td$qgs~Qbi%WxuNJE;7AdZkus8&q3v2(c2Q98#TgUvKLiSzAo``0`=-L@?<^(U9T*N*z2$9i=1v0XzL*SUvK|Ft)e#FTMBQ)K?Q7AU=Q96cVAy2JORI&cy$!odrp8=za}Z*Y5e+cB?$e}47~0x9Sc(Yb*GhiUVXDC@AnsJHCF)Z=0N`ZyH{%WR7>>0%1aomfcWhC=K)B<WP0lakPu3Zeevj9i=PzlR%QPzI%Cqa#sPK}kr{lq%*_t<Vb(1A#^=NhYgIY3eg$6y-CWUOp9u;8AO&OiP)6#h5cju}g!*URu$@vQ#pE>2^+RS%!bBp>pkBSB(0oj2#Wcyr_(RH;J+ogaV>;UX#k27Dz|=2S1liHD`tDR4+nVTs9TU?}Dy*&5%h6Q3s#?YxWeTA;k3tL{0Z_83i+;LbStCYf==XbMhcnSrx5Zv2_E1B$C!Zp2w6nDa`_bK#g%4RZ$nk=Y(?FUsYHo9o@C!H7^y)Lrp#pvmX<r<C3x@s*)@orUre=f@x4n1~)=Ey&$U2CZimxx;P`sVIqs9a*b4a>GtACnK;dzmX4fb(I-Xe<e4LngeeI_NiQA8$Kz6=Q&E=ml+}UFa<if?_H7@2-(IS#GXti<sKoaOI-3Ci005Iv02m-B6iLM4U^Ey7S(@nwB%(+ZOi(4{Kq;PwfDE#XGYk{~82|zRKo9^j&@-Q%*9iwa=IBCdJ*i3($lU}ghc#;H3~_qZX%HF~mVh`8ywTE(|G*4GfzGptbw0AGc;YBIpqpPyF3owJ1<|h>8cfQE+(Yf{7K=bqj+`3F*><q&Kno+|yOL9N1nDdvN0{w2VZiCUrwOVEo=oT_cy@Y+pY6i!8H@W?JYi~#0Hv4zP;6`{oyd(%sdn%1G$4IP%o8v{vgAJkMrVHV%=#HKjaO4)M|Y2y{35GjwhIc4uHI6at!;@s|NJ*DBYY!eRi9xpGbqYzkpT0xCCi)RH^9<7CR@6g*Hj++H7^r>VkoYX>I~F;jL(k!vA>7A4!09Ce=9M+xu%Opd*#|3Pg^Vj3-WuwXvM^zL!P0#!;miI$k_h`HT|h$p<+Q~$O5E~sS@Z`TVqS&x%s0Efo!wD`cqD%&d!r{Vzmn>ztL;Kp~3RET9n)Gd7{^m783k6ccYCDYS>-0?6RBHmpl?lP5?&7>NOgH`N2yAA7Lg1gCon_z`*nqN_7BmBt{Z{ysIE%t-?WhjjbF|8uX)gFfGUOC>GwHcu@gmxIA+Vxy01x5iP-n?$UcDgJ(cQq7fT56Z#)Qiq~qOG(s9!=a#Xil#d0lqlrmrO$`WKiMl!@hwH<a-UTH|0cF#pgq=_RCd(ct@JGC~oMk22F5BmZNxW?VURwQOtTO*U0ows;8K#6F>cSPlhGF<f6r4HHtudN*=74`m>Rll-zjBv|>VAJ^I{_?R0z;8BCy25%1cswd-)H)%0wZ1qjTe!+&16s<FIxCz-?2<eC{S1j`^&z+h4SI#Qgl=x;~BkzB0hYD-hf6e@*}8GXAT;1A5ESoVYkss(9#PrQ%+?xof|;Vmk&=WYvNxs^+XIYv|}EBS;nP?C==q=9|rWL7=69_Jk!H`HKs`P$LjZU0q(%*RecA{{*yLkvmZPq0Gr%iCkz3)=fE!18%z}aSJad7R=kFd4J*0C{ZsX?*Fr;F*YJ<g&@(uS&lmtKr2p)PA)!O@lyp3s+nuCv5>r<Lg{bt<wkJ@CvB5XPvS5%0e}znx9G}IgZL9q?E3<br!W~WkQl%C6I3SkceEDYZm{>lDLL^p4Uwfo8d(&!mOuJiI8=Y~-v@&++=fH0PxBTzpRE9&g4v&ctzcUdet<3TRG5`Jc=ch`zp<hS|_e7Yjk)e_u3UGVx`yFn4M_Y_cD^RZr_wZTa=33gUCJP~ULfmpY)D)O~$_HB|>5}&3VI402*ZIZ7ZJ&v_vvsn9*DsMbTINEHNJKGFRo*DsF<49kdVChjKBW@NG^a|-`zbBcr(TldTpd_OBB!sSPBlVzD%}G=sg+XFfN{E<W8vi-bvxAuBKdG<LeL{MxdfANF_k8X$<d`1VcPc6bo<pp1hUV-F7pL@Zlo|MqnN|YrJwD%7v_&tv-QnJ_oMIco<8y&HsO=*9sQ`-Jw4YGLVCZ3tDX;H$_W}7;rx&Z_anDXpXQ-Zy6@77R-&%6P2FoZfIhYHNfgfNERSp<@Z`AoTzGpH1~`Ue4Y$0^rjo7gf=n|FYy`d`_L*oB`#_LMc(uXsO1zQ~-%{f3meJ5m9mWA>vcSsex8->2-Wdlt=1ah(aWS4agXm2LgKF2><hqEQ#2t|04od;;45$hJrg5h8L(7X4E<#IW5hSP|EnD2X58WH~^Rt&V<o#DF^<v>`&3*rhEA2_e-Y+W?Xdgora)5Ep62<nt-Bt;P*Cx5eQo}~A0IySIPgxIF8->`3t97*-S8KSjn9M(xXYj?fnBVlzAz)%Y`ZQsdWa3jUL)ByzYnNJvBVB?G;{Q|RWTwR5X@8((f$gQ*n$N^=c9_&GZ%ldLX^_eaBaFYn7wIucNl)0iHF-lZm~Q~+*>jt%=ra*rZ~~Fcgt!Tg4PbGDe@Vp<JWbS1aQqvaH8c9o1oM1#=_p`+R4j6lH6l@;ImnPyP?}=QhR{1Zw0I7QFJ`tFFg$Bn^DECW6Q3pdmpY(u7upH2d@^kHw9cGS>m&9ykq&1CjeL;7WL%2ArJTKSQ9CDzy9}BNO=XQX$_enu1IUT}!LOW;le_N7VT1tC*#HR$1zmM|F({TZbCRl*sG?OrGv0n|jiYkT@Ib?J25H>bkV>n0m(n`jeEh%EiqD9iG$MdzHU;A5pnC{5_qNVJYd9LY7F-EG;R-weE1+oW+x%|hWi!{KtZk~8DkYHhtPGzbmJYds!)^9o!Q}XAbQt!*Yu*SnkKOa^Qn|QDQfbqLd=FiJ;H*`n8R=F}09n*0)2KZLM+#uZ1V?dhNh2IZT1VeCidF&@Adb56&=~-v(HS|*HjWCoX^s8}N4C|Sf%kh+u-{a^Q3~yO#!yWu8qGOM=$@liljb?r8bGjK@C>#*61CaY`snyV2=WdUB6GG-g)twYM#UE+)oC>TAs7PS8t16U2^2qwsK$_0CkA}4i&LML4L1i*Kl$Obm5KEUeS=kMJO`wYvjSLsVsKBjOB1@2(gulcXg)fjWvVqg12|$)S$-aIDZ9Qs)~oxRv^Zhm=<>0AxNpf&hw{&FBM%}rNeQeZA=@r0Mvy_K?9@0#`EaAj5!PY;%f|`9PlzM-iZcvcM{yVEi&5l=#OZ+d;G#5;;rK}!ai@vuF?j6om@sTt)Pg01!ckgH+WI}{FndbN{b%G?e9XG0Q#Coe^o-zL5Dd2U);W^usnkL#;RIU0gyNw6$%ckw=&h2VsYUyW%X!#yzDpEcGy(VZswP)fh_DTjwOpX&1;_lbly_b3KLgo{t8a`d+ONFZ)IlH;kkfT|EXG|Vp4E(aOuw5Lfc!DLGZu#UKs>^abzCX5GfPc|c<c^j=DVn86jbEFBN;^LwGoB=!l{$1G|w4%2T(^J3jw{@O6Bz=qV#(2#;9Ok<vrrEA7L_uMCnct>ogd1p?>hTb!;w3Vbr~2xsbd%q`FwThnruzuE5Nv5Kyeu^3XrfLXS_XT3UYRdsv%;fLq*y8Ay!a7cG&L+KC1UrfOwE@<T7?jkf0XQNhHy!Htlm{gdVMxy3h_@`f=M;?J#u+*CK|i_=#(omHb@$9xu-^eM3y`Wbo(gb5eo7i4&W_vq?VpO!LfLN0k3*-~AO9iROd&9KJ`R_l}4IL48oiW+QGet(nd1vOi(NTQYftf+!)v5+gorg$o#tvRe5^*?!QCff54bASuN2Xp3A3rr)+pj06|JA;1O<3s#5u~L@HIDE=p!Mik~dY-1~l)gk{);d*R(oKC5xyrWtBU2lfd3ZCgg2%`GuSf1YCzA@$)Jk_&5ZwbX%ba}s*s+CA2D+3;*0qFx74tfZ+p!Gp*t5{+>ITb_EN?y%%BMf(d9)F;!J~PBOrBg6s|c1>+2MKfq*RGc`7I})$@r#wl|&vP*dV`0le$dsvco8l>+t2R5eIbycBZ@i7o}ASR`Mq&87Yz;wjw|PgBIC6%-jGcVk{Z+=u<K$TZs_1y+RYvdsQ2&HKtFHc4Tp!F1Z0+<^l;l4Vln)hZKYW47ei*p^2Cdi#!lg&h;tVG9?Eo%<Y0bRm94#4{E|8?+lf8xjkyr%2ffkg4Z;<kJLv@WJkT>qq(ro85*bk;`M%9!F%|CLo0ZSxGJl?VCgda^rCq4g>sbC^Xdy65Z1?(9rdFk*8AD?HuHqoCkh<%p^DXQV_M2&8qtwK!NHc@)XuE`n@j}-4fznRl2~IK3#|wzA6w?d441SS)0trBmgw^iY9T3kss`Wtv}<u9fn%^L$4)Er)Hsi)A!NhEoGJiyT5ppaI1*rA4uHX*M+|vbD+{?6`+=*x0JbX(cH5-)gt+JHF%8ky0UMu03FV!eD|f7haZ?}mr0ht}Q;zDr{~}*=#gq?!HH8(#e6N_AB-EqV>VN*AX}H3_wK~bN{%lCiR%;5cH)POgtUPYZK7wyspk$tR|NgMc0l@;{Qy2Al7o%_4jO4zisP-MLw#fqAn-54xv4V@+-MviZYSos5_=<x#PK6=ysP!sP^rIuph}q%Kq=gQ6Y7$C`4O?}Wkj*>*8fqwlgpZUGI?~n5R8{~v<i7UnR6Lq2M`w86RMEW#Ntt98iBh&f!<G#-LyYm_0rR*0K-^Ij0MUyVCipB)g(UjDk$PIAX?O61c^Z#_8tG^|bbbk7yBw4)<(<BP)Mnu%wI}Hg207(iiQQ60J_)dDv9*D5Uhn0|<KU%R5MV9yGpB$N?s0xL&9TQNln#&+8RW|s!qiHPdvWq#-05u>@#G7)wbeQ_(puuk8ykV_Es8_>n<~ut?MZP!t2vxPLZ(H>2j^;b#Guvy=)+jsifpS!el|f`>e`mvMTWnD)$6+ClVGe?3K3#ZlHbXsi`pkjPK^nGp9LiO{G6<JMaSi);m<z`I=v6+OoC^1Z;6QgN&BtCj`?7JllhW-NM&$Q+T}=cgmLX$w-`0&pllaF^dMbr7lj9KfuCrQ7BU|B+OOh0z&O`Uigfm{CL~{2Zm>hFJb9rVe~o*V8h?p=G)u%;n|}xaKKY0j!pK*{*EAMjf&}xzUM$M4hW|3ncO%cONZtN#=He|3?x?bXI&l7(nz6@W<2Lf~^`%>hD?Yv^1AQYJ&IbR=J0YxVNhG%OD;LneleQVvEWw?1M_GO62j+W}rLi))_J2R}zq$~IA0|uz1UGN;t3>`<^>(&lmU+%*f;1A^#cl}Y`n&9B_#w1R3p?a*?e0oE*d&_@{!L(bYBPo`G~^g0s#udDvqE@h7~YjzXb1H0TC$(OBv_EC4J`dw*EF1YP2)J1T{geKnub$k5fC6Ur0`h@Ep)SRI!#>OAB@Xzas<KyY!MuR_Q3=F`I3?f`}>o90=#bOtNcpIt?lvtF0R!O4ZgN%IZj8hBPb_!btS3&nZ8u&VCm&|($^@JdH4cAp4I$=1HTIp?7yUizK6A8X5Qf!%1m;6SP*V;xTWhWwzq`nsgf{esyI(v<%w(WR~&1@>auRc2VK5kXGM(xbChDEsbs)bJx~x<&VYe`;E>|+4u$`*P=5-Yt<KZ%g{2kZsfvBbam~W7<t2*(Q9>em9}qx?hhzDGtQm30%X^%}pA$-KfCF*=CGzbbCPCQNKDE}7N<{<k46dT?T;c(}jJAr`x{K{|Bq3W}AQCgYB%oC<h2vhZ)qx+2GVV#*N8>%sCKsr{T5)sVQvYi6v5A$aSIpAkr2IBI;i=cBXO93~xhB!!vShO^Sz1MU<)%bK0bSYm|6^8=OyGqcz^-h~_mP%TawDX(pCU}j=CN>;tkQ!~l`PYI*!x8j>YNO4WY172U)I`hDaJ77>qA-`wbSdv+{Rd8bI@mFwV7z+%X0*X*}G&1k8fV|W>8{0(n7i|xB168zb=H>637!~4pg{9xxq#IInb(`MA|dRFGxi}pRejxk`D-u@S8Wyu`fPlQ+y%MlL4}_=X21#923pCZ#H5Z$&%c$T95KfhK&J$s_Fr>*s`ny1Vm)PE{;JK)N?T>5DLl!ezgQ-vC^0_A_na<O?uF7TG^5eO>Ef9YqJ}3mgu|hJuyJqSAbjwrCo$M2Kisys(z&(`)#}kLt-26_!#R5Tl@p1EDEXtM&fNnx9~AZ`Kzly!wIAxyf0HgGKe<K6z{IcC*#cB_R^%|^k(z0d9DKx!jtpMMgrFOXjdA!A^Bw1aQ`RATRx7nki!I_u>a&9$S2jz;7=x=7Nqzm|78CsPx`qfA3S|Gg*wOlOX+p=(lK1(4VM|b1d>WcN-T`xtY_A;W|s8)CO19k>b82B0EhvW+-TpGl-86{^}Y1$_lx1bWCn>h-PVyc-uf={P(jC4nZ3n%-v{QVx?_<LBn^&-19`s=&=KO%&aeV{qIcJ~2xxvLy6W92Veej%#%d2<`N`>`B#w+t_H=_WoiL3l8~qo0*0)zN-096_`D{JaIMj#|f{M?#HaGlhk#Jex@DnKi-yfht_7Fkvtp@3HZ6vV^gD{S(-J48aPWyShA`(+v%0}nXapm@A&91u~H!lGQXg<~AO11J=s1^DR+Db@@*sUxTXkNX)l#xWU@$cz@;{pNvL(o8}bcx#O;_*xIm~<Rce+fd1Rd>>BQSacW5%S9PMcQHo*_{@O01Bx*A4VqzcT(xkqA5I*rEZmF;ca4+@CN#w8vTPRHG3u;Y4s2O#Wljl5bg9+>AXYf2JDFR;2d$;WIf<Nno8zFyO}{^mPqniDIe)^B7Qm0(3dV#Lp_^sALrrJ!Lh`ZxMQEbJ_RHHytp~cb-7vq1rNC$wQp!>C<Q-;*@E<5eyTE#L%E&PY|_4j`_mvsm|qy(qKSmN6isk~OmbQ}TaT<yhxI?y#A4`Fz71*SPMFvDn}^5v^@nA`g<4=h$dEEO`MO3ocrB-~t}kUNq{UVzK;ivNyBpsS6i0-M$Qwmnr<_0u%fDyjRnN_U&(H}ZL5_rFED;{?5K);ERo>p_(;6rkOH%hJDWWA<DVxTqaY>Xr{9W?GDDGFxpnm5fqhkA}t-@J#k}y{xm^)Au@DPY_0O@x;est%I%O7r<7!O|Yeun)L`q0##pv{436ub(pkm!bRK8{{5VGQdql0RC!2k{1BywMV*VL3nw5PqVf1)ajCr7R(%if|j3h^#~tU#9j9U_`CNA~Vt`Hs#sO$JZ^>?%OUjS)q55h$b`DE$7Mu-=~!%IlN_*iMd3(brL$Q2oy;Jsyln>?~&#aLTm^Gco0`&k1fpqIfpf-<~2HRFqTam(<y6o<uEsnCzmr#Z@Qj-z1b*}Jc_S;t`&yhGqGh0SbxhGpXjgvC{bhqr>QS~0fN&-*-#@^OwyN1!R^H83zNQ<7O%q8vKGpHOd_&`LP~-f-b1Xm7gFEt{WFV@HB%65R}BjtK2jDDLhSSTC^v$Mya_N}IkigZyVlwvT~_&$DRx_#+6`XrJC5<&(ldkbnLA%`pt$LBr{AgWJNOHF+=3B35EG?k%icgFPo^;Fp3nA6X81%V2%Hy4qlK&wHEM<YtdhC4nmy`acg}EYs5U&Nix@!P45+`cXGO+JdD&mczFS0YxGGmQh_MfKS)zF?l5=$8f$|_#k%|aijVx7xG~0&-1ffCO%^ao>6%{_@ZSOZ4(Mww{`Nj<in;SGb)#(Uvg`yCz5p&0r(OkEooq`b7`jH`}e3O9-J`W*N>-eEDHNglxL7AP?WVcurIoRU~g3`(+Z@oqX5@QgPAH_V?6a&nOVJDyfQm7LDxI$HY&$y&I<ie$oS&l(J&Xbb=qmoX%jo-ms*`GIDZka`-kZ!jL4M$6E>Ez~g6V8&Gt+_L%bWB%j8vxMbWS*8|^@DwWR4Aj}Fa&~;y8uk^T9E`(NIC<#Gz3C-dVIoJxsnZDzt&tiUrBF{1Xq4e0Y(`?Er0dMz6G-V^uW7}9GxW8F^GK@O^Y>lIxvVDN9qR|0jUf?5Fr-yfN{TJcleVIXjlh@-xiQ>xAc^ZIG+}f-8Qad75kQUsH_V+A;fz{$A8C>2lhLkAm(dO77=^(7;c<pf`z@7%yoRbUi3mr2$?}6Fx;-tYW=Z`fdM}gM2UB`9S8{pc8Ok2OC&&wYE_Mgyw_#H^oi+T>ET>4LVHXH&I*^d)(=pS@eipO@#rlljzHk>#K7f2%9AaL68f^8PQTRZ6u^hN^>REKv?DK<5VY2-Z1*yc9k`E#=lu6*6rZ0(@-cqpq?G|?yO7&k`nQjS*HNR<P4LVkhya=mOOr6T9i?AAL!X6#DJn{Gn(Ls-RGutwg`5R1tV9KxGER5Yo(+gpv^keqIWmK0TS1cl1%MZtmIF-RpOsJ?_Lv0Rgzk*+ST{6M_{gK4ESz!s=7UZ_8GtNxrO~f%(%R+9`sS$*%~@@a9SYRK@T4DF{rO%<i8w8XCtyESwmQN5gbCo0k_hxh3=4zUi=nD86nKE>*_?4Py9D~W@#m(ixy`tl+m8I6T8!hRN@+Z1>4oGX3eA77k_eU`D1-E8PX-Z8wK;X1JLy;jsFH*v%@8RaQnAVs2V5Jz$7z<F$r{A2*%{B+o50z{B*{Gx{KCSF$=&X&s#G(P#28-3QGVI|%7KMhG_7m^z$^Qe4)D^zP{zf>EKX1~mSN<X!T^9yhSB|i=_SCN&3A$ekK2lb_Z;Pi+Wdzfo6K!e8JCORvHokiC)0w6r2d)lj{c{k)xz}dHlh1U^;~v#Q!cmhT>GYXk$LLot=3VJ14X|M>0B9zoCY@jUf3RF<`1Vj#lg#V_GkF$JZKBt-jV?exSJ}P3+CtccS9kPq4OE1!Yg*{{+O#@D4`WCsZ%B#ycuWyfWFHWHFu+3X4k~JgrqOhBK?<l|7FS~3LmxCx^jF@Bg%i_;;T)2;zYK%h#q@>i-_HE#Z+ttH4;Q@7S;6w(yvF4qEBmG>yfv{`~wrD`J0nkpn$L=S*v&wUjR*WnRmeUkV3P9YFmoKoJ<TjKQi0}ocC~9Yr31_Ki%4M5YBt(T)2C)NWipy9^!^TUF?$wq$Izr`;%4*!8TR^LBfvL(57z1g?qRgTtwi|VbWb81y#(nL<jngFZ9PlS${1B9vq_;47~&|JL1F%?s435L?L<FvJphgQCht8`;H0bt(QkC2;bN1h_Prbtmco0{K?iqd{uT2xD2qX;yjh`{3#LCA1H!vpqMWNxI11GY4&56<UocoBoQchF|?O^HP|-xijnDbpgv2ma2=+^ouYyo3_OXSLHxiWB>BZG-NH4Euq;j}m>?}zu~RB+YAdMF`#@7bzpJ!HwO2kSQvIC*PiLd+NsYh?GHB@DJ@v%@uy}!sY7I@TtOBW1|KTot@}h6!m6TZ+W2mXh2BinK8?}U=%KZ!uq3wFd;Z~&$<q=quwk_AffS)M*L{_iMg)V&SQZAJa)Qvgez){AJ;1;|=&Q}r1CU78JrAeBi=0@3RrBt-jmFrd)jz%#76Pq(5zh2fvi*a3uA(Faukckj%8G>Iy)kj{SDA+rNy9T?n1~J1ta%kR4u{t*AuL-W*u62@wuu2w+YFm;948@z4Fw4<<y`HcH8$H!p!oxN?BL^p{p>{)uHHSkD1GvN&mP0oXaUP|pB!3%0s<YwV!C}g*$Iye5*qEYFA@gszNmE#!FvE_(0($v4PFWItQLdxFM%q7*CST^kL6Wk`>V#ncK9sOsGLb|biO*ia&(I58#ylc)-4nCf4T)Mw8vwz#6U{JUwkW3+Ckk_>jK+LX4qcEmbIY}B#b?1i3)^FJQ$WVu!1xttkjydAjw(;HWKpJEj~s{!##2PfBTj@uyewfpj;$2!$>E`*f>38bFQH~B53NzW<moD-<M~ApZnY`X9$Kqj9gED6`Xa-~oF$@Ee9~75PcwsX?~tGxbeXFh9k?Xuu7U+0tA5Qcw~6cV$vtaYB6gS6ciFq`GjtEP)b%{2lk7XdBl;_Yxt<=t_w(;<4j9hZ3%nb6hPauEdaCn^x*48r(;GuOsd<N>o{1rJq1;!xgK8nLq8j_3;1TOJF-ZfQXvlvJ4AR!vyr5v6Z~zAn0M9n`kwRP|t(|_sowI`nGTq7Eoicdg%UtU9TFQ;XYn9(GrE>eqJNY2Ytv{jVO|4tOHtY-#yS(x+#@4udEG<Wuwyz<lZa1`vBhG+ltf0k(jur4z4KR#9fmGZSu4`7gnET=H!?pujhO_K(Vt@Mlw6i>2fafg9x1CC@puQ;)=l^L}UuDgGuyyKAIw;5`%Raj|hNdEoz-<hZdj-`J3(B=($;VB#D_)4eaZX24-F%3{Ij)lKox`00V_QPnRZu<?i-^b*UJRCOl?KpE?8eEM8JA7-)tFvFVbiJKi@gBsg<Ei@89*w3cDl<l!<uuBwn(sJ+PH2EC_~UhW6xEWDp=YBp7UTt_+2^`5=>S|DCU5|*)%2z6e*8Q%91KbX2bOG1v4UViv70NCd@zC+umUjt{eH&V1%<wbkAR(FC$rHMq-L*s?Ry4N^!(!M16o*$;DL1#Fa^f@tAhrR`vexMF+E0yf(B@1(crcpM)CqJ;g;`sE87sw1LJ8Ap-e<?GYSeG8q9%jRhs6OSqYoEqu=0`Q2#(0+~egx#@jeVNuE=oUHB61l7}KkVy^k8^R^D3H4SB9~7Sr*3%#aG2vYW%TZ>QuXd&q?nYhW$C(C>FyAo{^~w|Nwt7iqu`SW-gfC{8>MeQqD5``<vNv-%3;5BsQ=L>sf20C(Csc*<)8ERAp>(VdR(MpGa=R2C>9!9QR}hY&*yT>KZ=Rd-+JRVQg#gFkJGNiC(+Mkyzas%5eQQR-L(YnDLD_XLW;pNoUh!kZw(kFMSzIx7VnxCr$wVxaLAb0%d}#=tPj%k_og&0@UrDWepb3>-ji?2B@TBg)r?c?(w6y!wv|6F^Ia#SloGWL$4iKR;Hj$qn2u6>6*p{js$%u=5h3VN`60}n@Q0W!cIb2$+YllIgY-}A48f8-sS(-oBHFEzp5T@j+!RewO&J<YuHjy2mwzxzd9uHKyF&#mc&yN?%A1jtEutYfaA{OOTcJ=L1-*l9dxzXxLWTxf4UvFY|U~5=eDE%s2Pyf9b)M!U2Y2DFiJ9+Va?)EQk;&@OdOgx9G;v7`^-v<Z2y3eb5s^ypekUHFaC+NQ&=H#Lo9tt{aq`CBAFycIGlPRvBVq1RWY1XAeS(u~+3qnj>h*N)%qPZ()*ADbSF5*}6+u-%Tcc30|xk4+fE@oagZQOW4#>vT@S2%`pIB2&7<C7DJaUfeDDF3Qt@r#N!uGdi0QK}Lvh40PB`sEvGF*ra%*nU?u@ktoo2}i<Jxv3KeIn!pn2&s*<s|-plMHq^g%OzFkmcI&rgUdJcF^RTK659MDag6ds5lnIMfjOW?A_!9LT$#jaLc+44waXIpV}{s?Ez}u?&}(OyKtBFh5tAop<T+dI7!8DM15KY9Z+6+pJW{dQNXdy}-a!pz9^7%o9NqVTH|fn}3j<mTdbT~)H?`bDvyi;_z@y1SeMGEWR@%B0qB`%c!~Cd6l4Qdf(FN5j8oF2njei|IelVWM?;34UINrbxLs&3irV6x+xQ9~kI#XPsLwS`K>v?=owPh_ChsQ@(o>Ng`L(Jl{1SX#~48-e3aTO{x2g|0a6PCF$s4*+qwkVNR!~+e>lk-s8)|%#vJFD#b3BSiaN%L$Z?Iv{u%!D+VyA)1xQq2Ht#|NDYIsE+5u&tyWj77kO4&KCD7se8S=+4+_$$SVe$~T2vvQtJAlf`s=rXX}h3G$0w{jxvHy!c>KgZDJo-Hba$L8%6j-rZ~$zUnG^BavQEbxKk&Rmo^+Kzs27B!h`qg<u6gW9BGBYf4ls6B2@+W2+i<FnDHDhDb*q@LTs%a;#nCVJDfhT`(pk*9iG_eAGZ#lW5557MoFgJn!&YPRTA2*RV7^MR1${kyHUqcFh8!lnhmuLVAIxUD8L%5`^9eSj$Gnc@Cmcsb#PdWh#kdszllPK?=rOwE$x71e08yUzc6RaD~;>IU0mu9-Iq$dBuieBOM`TpAh{~9<rhk82@)&-Mmex{i+|8^Lz?Jf?jP3N5Y43NS&-aIf&yR&w~)p{1NrbPtJ%8T!6Xdg2pa1BBX?ZJDKob&aEm|U_pN%k0FOuWl>73Xw@rghJ@XRaaHXCAk{JMj#OraBX>>2lR~x0MR&=TTq%_Zy5d;^6X8P}3=&ASei~huuSc0FNh$|{ual5WFqi25zP`H9n(r>B%28joMGc7@Ykk7n=VR5}naLnkU3KK|u@wK<Ko>=b(7PGd^posg5v#Qpw-eUd91%s@D8Uc*42TFZ(WEE%Hh+0tbdJ$S8YeVK_*l;d!5wb7>^wjf)elIp%=o3EPGdP7yZqy_Y9@#K-bX?>s#sBZ6ZZFm^|>vBdBT-76z$K&poz(j{BDw`x<8yCV~$Uqk)6@h0vm4`_!-UcIj#W2n^x2%&Ju{0bDmnRtuT~cHf)Lrcsb%=uu<I$_3J4~t!GbtG;arz9Y_YUj}s}dHfH|wC`9|l|7H^o%nOkfg&o0X_<%+v0&6(*Gqzz)3I-M<nhRahL0sE{_kP_<qg6Um!Akb&N}|zO<7?%UGhyd9;A&4tnc0^{DGQFogaHspiX47w)_5tj^Ge@gFCD0NH7SLboH8zqTHJE+^qQzvWXm{PUw}bNJ5nW^hErkJltKK^gh7Pe98n&It#d_aHQmns3Rr#C*wqacnEqj^5pTC`5zJ1zO?5K(_$gbhjaEH3>`<KbCkW!4aLmz=B{HSV$4amS1RqC*-DX<bb<BM>RWjNPMB6AuzJbATb(nXRR4Q^A3HQ`zF_THWwYx~}VUZi=E0SDG15CWHII3n2D00g|xsWcikxs*sHap<vx#7XUWvhI}?jVh-5sdb-+RM6^efdOPi&4}L6|#3Q{-_x|Tv8BicrnPzJdCiA&GQaHN#k2-T>>;@jecfHKB?FH%)}9<h<Gk#Ro^^uF;wT|X-WFKnuNhK+2vOtv{8oQveuO)RaOUgO8hpGG7(le)-fYh3fIq~$L*tCK#XVgr{FOg8`iCEgTU8871i2vFoDw-?nd6pN2Pj|%(%<H<YBI5+h(qwxAiwIh@EYX2u*X7oCgQ9a~=evP6#T!!%C%V&5+yD#pOokS^h~T4a{K+8A{_DT^y2w>H{4T*PLs0G(#m+ip>P9b;I<+`(YY6zS=`VNG9?+p5VAvgw|BZp~r~ANzI?D%(MB86GAMM%<=cX*m6upz~xZZ?43FU6h6bDZf>ioicgl;^cx2z^yaOuU?Qk-=4%~CgL`}{CsNOjAdY$+AXrSgb>L$Cei}5UjpDJYyKjZl{ClR6Sz&Tm<b(#|Ex!xf6Ue<ZMVj;w;AsVH^R{49q@)Rm2LO9Y*)Y0&`QDs-li#pn7hW+kpSnuJ&M6w<Z5aqKCCgxXc_Wz)whRNJ<X`y|TRItx4UJ7l_G`Q}wrm#0z)F_cx}NP6*+o<`zye(v`f>_yyW*;K<8e5zcym#dCK_TRYO)_X^#7P0XyZD*{GELQVz4c60S<6OvM@EHm8lG^R+xfoR!Pkx2`tB@zBDUsq~)?=5^GOR<~lh3<*P@i$t1jcTPRaXXtCl(=Sq~1wVa(7{>`A+WG~oo)bVmIYT(o)tnM7ozQch)a5hWRG8k@z<)m7PB+Qfke6jxGRlFIAXh`S`8$N-<Go)41U^}(4mC=z3vw`42tL19kH=<kCOdXTI*}~al4{ZkWRzg7RK_ti?Le$+ld5}tTg=q%L8*`rKQsRGQdg(gEbd?*_=UfD*g1EXN<_oQjP!0<Of+Q1kG2M(9!SNS4!U!S;QXe5biT@U*M*>xOZn8yupU#75IU>|s4rnxIZCv8N_|L<h5`+aV&D}W`6G`SS1aQAfTPw;iBk?ho1=NVjF1)IN1bX;D(!SyHVR$sNTN=s84lwFaT4r++s00wo&f!rl6>We4RSq^6bBaPI`hH^(+&tRX+p~)lC2C8s%GtZL=OIhGZ0AHLju>|}!XY~dmqw!|8ytPpyvE*QH|j05IkD<}9G^2!pWFNlBLIW#2zV+tVxaut+wWFOQz0x-RromiVKRhO6U1}Q%!SO~#yTLvu-Axrk+gBU?cqZLOq2`cyq4`LLL66Aavz;+>%3KN0twlf(Z6kF`QRojSPRWizG{gEdjd4h$mn%uQ&2@c$o02b5rEBa>C2J|+ERy_^0g$&@Ozh>VoyF4k~19BlRy$^v#KH_#!q8_FE*fc_OTe30WSG(MX0dnNZ{kRKmiw$bsElHzRi=L!G$UEr;7<~3<_LWtpP<iOQ!N>6-I)HmKg?AydZul2tcUXk_2>tb~Qg9Ub1GM=67DWETF%z%VvM~rEUeU=dm?H3nn!sW3#wC+ahZUY5HU<e@j>+X3quzU*$Fjl2of!vp_6rftM;uHDY#ui(qJ;D2GuX`2@?uh0-phSZQ<I(*qc&{y`fU&zb#YxK(c5%Y;7DptW<FCe*h+VW=)NP5@aUOeXEL=3upHq+?S~M*@faS~lDZAkJe7*e-x~6bac2t2`^l)g^^?6l6lP*JBI9LC@%9s$4y)$JjmEGlPvrv)ReMu%#B}8f_>cZhodr@|Von-J3DEBs|==EdCoyYjf(HAaq;gmQwmW)b^OZ6WYC<PLnl`u@!2J!P-ASS`0KbjJI|C)H*4u>qohG<3E`N*O%NzYAz$dl?z#^)GKKsz^f87Z2Ia$hnW-NqxM0Mjvioo!?r;N1V-Q9!nMrvCtR1}(1Q&{{0WRJJf5oX-knA;oAkY3>F{VdcUDKA(uA7j$m5~9=l#VKn3dW?AEDzP+uW5u`ek~IEhNiDGvI|<vDlwFa9V1?hz3j~0B}#Z(jS+Cy*D6X@h+RU+SJ1f+?Al4R&d-m*$v2Yw43d&jO7&faH_`NbJZ<!G-Er2YIV<%pRrW{7d4@(^sEqTpY*I99Iwx&K+E$?5CmCzp(1<ZM!R}TjHj|ds~S1L1(!J=OshvGJX!fvJU#U#BL>+Z%qScX`2_WwUdlTxx95Hi6*|aGO0}8@&i5f?cAN?X@eZ6Qr3B({Z*8?ac{S*@o54zawlC7{STZ2|<e(WSKP9GMD=(el>%M9D^Ldz{sDSkVBs*)fNu10K{NWf!vUfjt^tr9O5|I#2Wg=hC+F+}ziK#NxNfo``VoNhuVyHpkMhyy2e6+$vmx=CahD1U!*q_cO3KBwL8r;9A?g#?29+4AWQUj~go)*#6!L;v9Wpd9ST#Y$FAb5I)a_nNYMt~a+k8;?gEGwTRn^U4Dy32m~6aLqjq(Z!+ziVn`azd*jFI|KP7WjEJ>y%TLj*0pvu%c>8g5-O@NC;ZHq|e0@o+#Id-;>qBjVrmk&ap|<<bT5?s-QDPFn20J|6C@U(m~r>0k)!1Q&YoXf+|TO-5UCX%YYp_#CsMr-?L*-R@qy}4gJ8?@ND}ji{vo4&cMNpEwd`gy64JBNt4fo>iYJ?;wb#vQ90;&sQB{Scwx4~t4IZK_S_d2hrZWFURQsfg4h^T64b(O%cjf|@pd%R+X%vx1ySNnCU)YD9)(u>unU^w&ID2<##1R8OI(}x3|}cj!+lA3>U?eb49(+D5m%E1=GBP>l`_FJMf+~tqym|>`!RrI-rJ^ccV(=g2lOf5bAie#;5THQN8B~VSId5nghL7zzJS8HUV5R`lJxpI56~>S<!tdoG9-?my(~gFc7%OMqT%azGxTulB+lmpDl`h@{88-w(wT;dU}7RUz}!^n6~+J|&2qq`POaHbBC#ik|9|N2(HkNt`r_7d3NAo`h+~K+gfkUH{dnf&+$81!`CQl=y9#2BO1hgFP*wH@R!fPf2RHhrJ#j{St9g^FazpV|$@?e?00AHbK(Yo_Ix~I>7lsM62F{!vBvw;-gll3#$?F7Q6<3o#^TBb^G$fc0lPrg~Tadb$>P6HKYIxg{H}}Yu50Pe=8=|f8@N~h^!6P1eY7DT%A880%S;LRpInK**Igk)0`oniv{K#1MJgsId0a;(-9<Uy9@ayiXF%D99Yo9aImX5so@;DSZ`D~5(*cUE`ZhymI9Swieo?O=u-qPrOl$VZR8BdC;G@$Qp`m<zV&c{<M5S*A1Sk?>Z;LyysozNG0iFy-Ga?cNCq51@nLC;JnKVL$j$3jNmj1NZZ<t=H1!JF;UsNgOIUq_7)IEK!cXklHYAfAGW)_ilNV!TkeThLLzOatReq#%%)1=t|G)>Q|>02XgjACjRxL{K|a6Z<@3vsMUpu#I-Q`D5^Ckw^xf?c5xq8e&b)3^%b(t8FZdJd2k&SQO|e8d0*z%SE(BcJ~eZ7^6s*U`K?=hWE?Id$veFYGyFfFQ77jRDa(a<)iqRV==yQZoDfz2$%7F2yIB02%$(fX#VUdu(vKuhRXkA;cR3JC}b4VGM9dx7Hfqf6)s8*7-!^ABh+55=lKMnaz`-tG056(h*aGCM>8A<SBoG>RGs+BLDaEQ(q{D{?}qhE?xZ{a+O*2ps#9k~EBPTU6|+$9VYxf#<QwW=;8AkH=#n7Q32Xpe?qM__XNK0JUJ8A`s6Q~A8*mn0<Q9cUCFitlS{w8w71b-15`r?HL20PdMPNGRYHC{Mfu5{?+{pqn79A!mxLEU+uPQ5MRyyEJjciN~X%#{%y}l~tb4BEj59<ltXnT_yMmBa#2aBHogbtE#IkHUIK*>H!Iu+<7veQ`m1+qsR*DZDqV8dOD*qQO`Em-@@D3ABf+)2CnSXsw&R$a$I6A=_~jDXN%xST7e|8(#-hKg+@ggn|O`&dVT0cb$sXrqq9g#u=z$nT`>Fbj+C0hepU4nfJgb2fv;soDr=J_4Ao4S-Q5j&hwN^>=lmD7TohmjD$QK2jJKw?b)W$EyAkO{OtejV&yJ!DwC7cP<F&x_xLh&473^02woZp|h-)E63I#^ILa^(qcmy4?O?<m$&%o>dmFsHBsC3&Nw^_7sH;n-uSIU>NC<>7p>ur{F`@teFg72p|phT&X+#U2m_W~a;nip5*H7YQ;0nC9@-%ID!pT|7-}&&s$tMuwJvd8b*OJa-=?A1(R@1YFq?2OPT9@^l0Xh<NInM;&=m$HbQNoj{*5Uopbs!U#^8k6Rm?mMX&KKL2^V69)Fd|lFI84kjrs`!5|vc#@8f3#RGOzUPQ0o~7wcO9APKMxz(h)eSiDv+W7A!td-z65`{sJlYQT(5lL6op;K2ihUHT0NNfQJ30mfM57SFfUQ8Gw3aDmTK2OQ|p?vjE?He~%c3n&F8dJXt*1Jq&o?^Dx)=|s8OC$sT);0Qh%sXP3vT&DLI_OGWA)OR6U!QLyHEamw7+w<!(QOGkx4Fis|`hY>$R;FT@V-RM#qvlW{&_slhtb-bK0Q<StqMyMr69+qP?2zJdLCoqjTvq9V9-N73#JjnSx(m6pHgo^vnSv(-_0}@{{hRTl?uI^U3GIR2%H*MPDN%bo+zM1jknCY1BM}-KIx00gz<&lo4(7pJThgdA-4dOoa$=1m4;scdy_o)Uq1`)>$r+(_?`x^26ILpAVF|%y(7XHYetmX%i*P{6ILv#%1o8HFtfAjUr8zONiZqjBVj|v|t}^g+^rVE>1+YqD_}x~7N_yURe^C3SwJ}~UxEfUz9mZyWCaF2m5rfIMsQ0Hhoz;wawAXNOgkq!XNV-A!%?dT=RmYX7OGP-n^Y$335Si_g{`4TON8_b<nEhgb6aqZ?pbCi3zVfX55qh#Ayjv~TOA_3&irMQ{uE{Efy(`of)0>o0HL`&@!RA8RdY^{(yPhEyUaj?j>5mo_^JMrZTZZAiAi69YKF7q^@7f1mC;!(XCIFRGBaxXMowW#;J0zY>JmaSw9f-h|dJg29ITb4xT6lZhPKn+miZlNoM3&3p-zu8qg-PWTxi0A!=F9#+NeraxRe^aSG(u%vTvour?vNOURJ3UowFp<<<dtia42`kGDq^OdZNOL=fem?-FFa<(A=5v|_HpxvGD)1M19J&lOX?-4Py{6-D^`&@_e3-KO#BsY_Cze$r?p{R2XPX#1k6uAUJad#0LcFO%GM0aJ&BNKS72IMIY~uDJ@t)V<>F<F_y1Ggo;G0sU1!%N07py^V2bkAn@{|$Bf<2P)R2?dZTMuq9+f+0<RbJccZoj$76CB`8wUV20;<9*2f)Zy>|8O+LqpL0HG=vp6CDHz1A<^D&=qF7ubB%2<mT~E&lTir;_WImP)$%)c?lka_h?<nMwp(|WBj#2J*Bgmh?W%DT&f+rt%xJh!bw>uAk^7IU_*QOsnN2-r_@iOH3&tViG`CPL6$YN3F_PQu1tJeQG{(!R*EVb54RnE(*Ja;njB!z<-))SHA<YQYZwTZwZpu)x;~7ZLM|B%!O>L`r&1R|Xm4s(Cw0ipD`tRTAx5c<?Kz-Jk2qORGo{O7FAR7U!H^~~V1Pcf1P3;)BzY5r0NLRD8S-Oi%J0zfeIPBKECqU0Wr1b|;SlHOZe?;YHkDp28TtOsVAKc!5|_^c8@L6<y>6BQp_$Qb3k|{+kBp1rh7c*fwKg`cXs2X*Z|nLd9~INE%UKDSoXKxh{Mr&Bs6yCD8e2sA1QHUm>w=`=nV^)EQn-~0E*sh_V!)GUgp%-_M^GW*v4urTNUA@8kQ5A>%i@9Xqpk%hCf<Rq+=opYJtRo>DCRpRG=bze5hAN<i9BE-PW;dcdR)B^UBZv_cu+)ibT?C|5i&)z3H1LhPA`B>LpinviR+A7D3gEAtajE!^ylgr6*NA?2{A!+(-fDHe69Yxq^U9OHXw@S=gR@T_*T_259&yLDiyWW1JNow-`{H5JAHb>I9ZSjJPE%LP(Vm6CWaN6iHVU4n4z$LgusxuQV@}k&RupE_tvoN9dmdAKG0RcvnfJ|RzGoM6uFxJYxI7DZ6{9C5@>*CB(Xqf9}+5+RORZdTy|e)7g;Ze`KqgbP8|pR+10ZyIrU*TE+md~q-nVXfng6|3boAC&zEcxK+zqg-FCvJ=rfO+$>b(cu7<1xUkKvWn6X>{S5g0J<^Rvl0l=RQ3J1VoOvMW7{oza{i+O3pIc5<)8<ph0ms4s&R$D)`Xt>3Z?S<!hHn_}O`l)wxLf?zt0KVC#xBck1VjErUFT-)O6_ObwJ6ClA(j{oyJ9|@E)M0%DT)1tOg{g-pTsGZg)4OLex`PL}F(OqCDP>2NVaxe%Bw7{lW9PtkW^qld6Trt3JHR6467FT11RGOm(LQ+uh0h{yXLzY#-0WhJ@<cn9oMM&LMubjyo{troNfU{<u<>DFxEQq>ssv;EqH=!<1p8+Rz2sem!$?#3x>EI-UQMX8E8-&VILklO>a)+f-lnn6P$svq#vN{#BZxNx@K!->3?0cMlioN;Kut654e=j~0(wRi7gRWi*_YvXc^`s8;kXOu^L6x0NQuillAwI`5~>ps^Yd!*&Ndq$l)*9R2xJ~<?5=p#1)KXhFy5ce^P4Ov>@ge`(LqBykxlkV^zjr8P~+KC>bQQ|X=Q-(>Bseid6*~FLpktJ{3`G!0ir0ff{xJ@tI!5YyUb9H4A+fq6uq#`LD9#5{XuPeq)zCgNBhiSdUEvwCj!;r@&Rbm+S9wMFlvudLwA4Rmp!0>$pd8Wch6HbgS9V?twK=Hb@=hAId|5fKC!ed^Rh%S0EHrvq7d{>1Rh_&%K)*Djn)Du*hTa<!L+%o#!)@@R$y^YCGh4l+<8+SSF0odvC$O~PASmak!9Y;;{i1)dcMa8PCSd7l=iNZww#nHePNdc;s*c&ygJVH#2T)o-r{`E9myt0GW3YEbU=3C5U3h!{wbFPyje|TV*k`;NYZ|Iy9i!HeRPT19v}Bi172)718uY9wsWq&0+3lupRh$y7>jz(Nv?$vKK&^~8~cE$eOQOBUL&Zc-~3+B!JUo(TCxKJq<%BZd}j)RTtq77WW>wn#ks9Q5+(Js{v=&*n$WBmBW!*e9U7ezXFh%jIceDiU}7~*`4nLmk?=wiESsGHs=^HalwKR`f)m0u!2pnUhhBFEQ-W50(TG|@n@4U`D;mxYEVGhN%?(gi#`=I5T-|Su%zv=|*WCSIPlbViQnWs}Hk;>2qgYjXWr=?3?1c7T;eQJ};$?=-JvVoG@h?-zz4w^mW&Xf)S@km(yA_+_qO8ui`X+z-J(XTqBSw~q6wFZ2NtXQ{48EGxScr*P?!*4ZO~GD&TD~-;#(`cLHS#N(4J2|QrjwgrD6V%msmC1xnGkfkk<scTwRWEA`bKd3N^c%KYG$rRMy9KZ_*LVl9w6{mP9e7p&h7t)L5jhjrMz3`=KGy%Mh*Kv1hGOM<1hjcYZo@BVn)EqvN!d^AWr}XNi|6<yW$v?56|P-fnk=(*{typyUED+Fwrw0KcrOb@F-_-bD@%y+RawEw7*?TR<rzNCp$ZrKhmX$2qiTnNqC+6CIQZ9mKQbdAy9PXj7?%vtyFS9R<$?;dC|5x^m_!q8{}wW`3@3#3By3ku0m~LEtA0D+fzb_I3dSCs;P%OD_VJU^D?>IMihlZZ2#pEnorkVO>~ReI9;Hwp0f$rHf*|25tO2y1Ua@9XmP>EkwqIA0i8-jb{z$U)|*fceklP;1s)kI-VxlugF-NISO&I}p2x^klF7F=Q?Md7#c6=T4E9O7;cp_Mdm3cdM68`M)#ff%<}<CgKw60|fAtimKz+g=YpJg$$i#8vVA9)MzMU#uQv`<ru1V{|48a+~Qd!LiNb31qkFroR6b|O@s9O)4+ehP(DMUQ}Rih6{MF#X=o(Hl%((5D4$*W}-=Yg|<?<WyAkJ-15Ma8QqoR-2jl}6)p6nsx?LkN)JeyFi^(E#$urGH$Q1QQNZu=t;a5(NM^SR0Gi+T8O}J{(pXMhoTj<agj>C+@U7O*a}P>vqx4))BYkW|bbZ$fbGJ`{pdwpR*$J)^)JFe0ln+HHN|*<y*PXx&14oOZszmj-;1jU3;;LWnqq5yOrH4(Kb@etFqf&+_Xdj>H}Pu!J_>LB~Bv20S#DQ0NBRTsU{eraBgqRMxP>*i**bgm<=##sNrb<jbC0@tl(c4e}S&wphaW*H}bV4MVt>B;fVu8*{dc>Ydti^V`JP6wM}bX+Ss-*a4TT;@MJ)`pfxN<Icn6iBX-;?3U%0x=S0_vDa0d;WW^S4K$Mdw_6$9;XyV|+`T&c#sCLY{j?Y)fH^n}EhQLt(-Ewh8zOGl_8<Ct_Uz$-*S{Rgvww2*eNW!W6OELac{|tNcxE|^Vf;rOJU(Yiz0A>AFvU89(R{iVaKSYU~s+|7{e&PM2!1FXy=%qWKTVd-nj(j8y>Q03S(B!s~xE)+pc3WAuV%yW5_O6)C+K*M#itsN3A;ifsv(T^0JCWXSQUrVlH3WYba&{T+yWvT~`g&lg&sc#039PAUruKqwQ5eMGPlK@Gg&}nHUBudzWbiqxh)Db52fdbt)aVqzQ9--2+D8LR{QQ8UgfNi5P8&8C6&}_D#-_3Xfmry>MglZGdHh?K94ZBRQM_{lIref_gvra(n%C`$x#AA7dt-0-uJxZNtZG^wO@53XQ(*s2HI3D<s0fKyWskrQ_#aru=?g-2PoN*mbOgCtg&T#0fHv>>=#1CSoK2_#yim9oT{7JbvOh;mDexM%paKz84I9N^xC|JtxO`dU=?bJ0qt(vKxyDlg<Z}<rt4vU@KN~c8#4hS2M0_=07*}5Zq@Es#-JQ!*Z1j}DEi4=G_2r$Q>_`Y>2$ypn?5LA23_1Ma<b6lv<0;@R4SE)r0C`+fg_G*V<IF&7yA^$$sKg>JP%}-0t_-_eNy`j38;N})P-0;d<2ccmFug|k5}$Z4P5XC?U5GkRAqd!~ifvgko)h+OXsYkK3Z;6QNBnfrm`S2h%#UFo#22OE)rF}jt>)e&xB?ekM!|g%8-9Nxz0+z)uYNYI7Ve;LW75F6q*TYfLvtLHAK$Oc>;4@mGEL=%yg6a1xpbi>N{`K`q@3v?TBxk^XII_lDI#6fv?>sU{4GAWV@zt<{Fw49gIuK!n=5I5Ze9ui4};~wh0tO0&Uk8Z^smDNV?uvN{l!W*sx{;s3zm6}bs{Z+bo9L@Y*o@+IW7&5^H*|qQXPZ%X6{X?Z%dR=nO?Q;)QVIF$``8evX4X@mQnN<AyQs#KTsPx(Ag__^Rx=U&T#Wsj#7_JK;uPw(AHHl`BY#ykUgyc1~g@i$ybYuMq4^}Ln}9$YnhcG4UHRV0Ln1_008l!7H(&i<`AIoaFBYkcqxp(T4=$&qnh|msB#j4m$U#5AlD~>gYY&}Dr6DN2vN*iCMKCU1Nl^6_(UQjA<%M{CLgnMfpex0CMBZy!bW7Dtb@E6o21c&+*4tN8R%^NQpwDZA9bJyLCy^_5ynn>BX$qA!f2EvqR3=oo12qDMCh@IU9=`sy)^;~81_b~Y2tS^;$W{PIlkk?ci*z>2}b0I`OA(MRB2qSv?FXONvDKC4*{N5++6WRx$Ho7&XU){<PP;!xLYmdjOzUzf&4p2t&(6t*qeREp>a1Q*_I6U$YHBe!!`}@o9IbO<*^S)HJTdL?qQ2lD^zlvZK_}Z4G=%3(v)KoyizaQxT!VR5RS1z<1}c2%6uLq9_Pw8lB=z31AZu2kzp<iap%t9<P~=W#clKk7(mZt<%Pvx`YJPf3Yj$PFI$DUoS{$Vy*%O|gE8zg3X}nq5CCn_8|~&Al)Dm(Yyd26Brt0%v1z>4F;(C_N9Z3|4T*?#ZqX7QHDv5)6|=9kJFLD1Qzjr6mMH&3(~`|cBpJimcPWo@L!4EZ<hEXexX{RH_6rA)J)pwLY6!_}dY~Bjx8m86Z^hAbHvsSmuoh}a49~$c*e)rNcdGhSO^*bl6#NUB%R9ITY~vLt5{R3dtU3*q7KDE-h6Faa(2t=isR1~m);BfQEDHc298=;jt1<9V>d*v0AsD1C4<2O|>E>=H(SS(`iim}6v%`tGrH=VjT|ML<Ic)vFpd4R0?^rcH4S_W`JkP;e`+ls4r<{f|v4fif!EAHNZI!8G(x(kp%kvUHp(8}Ux`e^E0av#k1t&-b89+jmiI%!@UZeYf>oFgt#<C0|`?)neSmo7qsYYvbs>7uvOAPXBM<?1Y4ot>4vOhZ<>mR&~_V_yDR~^u6+Twr&*_>kP39jhL&>3@fO6E!Ay2iCN8H!d1{J1e-Mny8zDc*ct3yj)o=#TvrK~MCVD$bxm-JHe=5g?SeY<{)UMJry`P3)1>DQpml<%JKc)+iOh{-j*Y8(h-x=uFqC;FI<V+PGKQsjMoO5^qN|*91U66=%0zO9bC5R?y$E->e_nIlHHMECmsyxvm0jKTp86C~%e>2<Ma`vLH>;a%PL71Tfid&6b*gAUd<E(VJJ1BGL(6T$-iJYuUfW+WK951vQ@R($Uv52!iou1)aUB*Y81OfO`T~I4LJMCzF4x!=-6surS!T_xM8&JkEs}RdG#LuZsOM>o6FZL#cxsrgszoeU-T8#GesQ)Jmv}e_GN{GH7zq{qiZVS4|ru4xmJ~arcMdO@nB?mILBOj+pxA*^rCYXE`ZM{8%okA&57#$RzYXLEjL0Q%b+~Dou@e8=!pzBwxbBkQ9!_hS!TXE$02O7CRWO#bIe69H&*+y3X$?8RRJpwzIO7OgYPI#=l5rf1oQsm(w^jc$yEE)XSosB!KC`l{Zu9?5!F7tRU^&21D#bC%@EEnMUOrN9S8y^XgY^wtkCgNp~`+D@>;x%ZOoOd7_RPB5wOmt$W`eSZLo;?o46pX?R8QA;LSYY|71U6e30Q%DGi;6#~9{X8SN9eZDq)^18oYS%v{dj+o|pRl7B`M$Nz}9&iAkcr3?=W_ms4u0GsZm&{^_Z$WKH8OUXx`1&x3oC#v|y>U-9Hx~yx&u_7o66vOT*|7os!J&8sa~J>>1<3&mo-|M5lCtp$|D4(JM(pT7NbrX&GAE1;AkFEi5MQD?!W8<@#B?#FT18fbT?a5XCNBVE+UzJIEI|fiS8_^|1I^p?06;?LP^(IhNN}7BQ{RrGa>&Yn1%=i)NGmMKlofgb+ylCUL~5(k{}|#gLBx15T)uHRG#&tXjR9|=QbQv$IH4%E*zDzi>IO3n>=7eGhVln$pfi~N3gU~K2azFt{p&-9v$+O&6%;W8xI1j#P-32qyH*nE1QIWiE*T0UDb!=dR&{_**1Di&vRDB0_woKkL6GPx<nN^*kH*zsjczE&Ta$P+0#ww>`(lqF%LDSNlLqFiDe~vV)pX8_#4;yL%^DwQRPGOm9NsdQXk!c@RRA?g0B(Pb1GmTQZ~Jaki+1%;R}VbNr2?xeCZ2y`d(4S4toHC@g{@{*GsTr?Z)WifU1`&n;58b$`Tifm?!B^#Fm3ttzD0&vP+H^_QAf-AOtAWh$0Q_k;|uw7-e1nbOQV^o7<Y}mLahOp0HoieyF7$fTO^Xc!ogLFOKblmZn{?su^x(oyc++Fcjmq}UC?JNgsk5btt_T^epqF&_nFWX`Wt@g6)0#M<{W|Bfj2_V<CrX%UsRY|M!WY=4?q|@oZEY_<pu(vSKf!7f2n+8G!9V8w^eNh=eLT`=d@i`w-9cPz)A#<0BCWmxu2#@{%T!UGcrYTV~#;peERAC`)1V~S*^O#QvKAWkylPukJpg%d^QykOL;{CpL$Y_7+Q{@nTN1_D~j-x4g)y_)L{kkm(_(I=%H|<llgQJXB)kChkK;Yx6*5wP%4eh<O+=Pt8#UlJ#N!m2xj2M&V>LQ;}|e}6;g^A(12&tjEGYN(Q5>xz{KsCW3*+g6J=>t#`LnyLC|Qa6(D+%B_i?RSU*%oqnI0%fA|rNu5tCUT#zvQ!Lbk8w@`B60udr01UvbNI*Ca5QC;!hvS!jqAd}ZFw0Fqvzlo?%+fi$pEa;^vettvN6z$@A+|_V~7P)%_&oWCAgq`yMIa%zd*zC-P2)lXd3O>REOxNBiV%=pFkb;(g;3S6H8l5Us(o2vcH!$*p^9NuQ5|FpsMJb`5;HpFx{N#SDS82QugC&Xgn-K;{@J^|;Tjdb>o0KqI{rNNvoFEOPNw7e)4Nv1=GmWar7<W!}4wul&6QAJ_>nE|_AlR&(>Ond5@msjt2ehI<0g8R1;F26De1i{I4RNESP3d6}%H_4bc{+9P15rB8n=>(ZG<_l8gS-Pfj|Foj7q70~K#PVQFp8?77_yBS;Xax7Fg+!4izn$iNjF?142h5IZUM{|R?lieKta*pjK&lMPdHpCTB-f`!X9=4xh-%AL_kjl3!ZciMN|-?c3wrLq$yVf&^c|u{FV(jz~axYwESb1Ve7LNdqE=Vm%NsI|B}~0hI#?oDbUhdXLF3Pb!m1+)6c(OdvsmXHOYcP2~Rn`JM`AbfN2-3Zhcv%F|O4e7Eslx_){B1b_*!z2r9G3DqMyvyZEsW*fA81>j=fYo6Iq{X}Qp8XB-bVVeNZ%#!h-O`U=zc2$w?Nt-@hr_H?UcCp6hMzo{4yVUU@cs+6<>zC&69aF2-7A$+|HVgKRwGWLbyAGiW-R;`h68c(CQNX6plV;;KeDO=7B_|`ogk;MtTd%4Ku^=ySp20#C^D@!~K4~bm%g6V#kl~ec<Ep4i0)dMJe;G70sEaMc(R8@JYoBbGSTVRSQw8+vsg%ao4AZm`4kNl<9;W!SWyXcuoIXc?)y-}khYHKM4UFRXcd>=mR;h|@aj@gE;*$CtvBl+i^IeUkzhqLM74UgZGY5hA7<O<|?I}E791MsEp_2ejpGvKqEsfqpL6{QulQ7EmaSfSUy3+B~BEmPTy^8;ET4MHfTzzlxGAspL!_5Sk8@?q{QlW)(5G-jX<j-O^0HaVr$$wjA+^t<3|KDX9U#}|s_0eW<N1c#y?8?-%-DRBWxVsvBOH#jE|8}$<@A%D@?{V4-u{dqV(uD?25=xZ~V#skO*1R3mkKW4rOUZPslnb^GKDoI;O$0Hgc>r0LzaMn7zB;;Lkq!nfij{aUfrcthlwNos0g_FfR0jD36VJh~GzW25wd%WTmIDiQ=V`Ty4A>H+5!S^!tIg_6n!f(3W!dXeZ3tp_xNk5+FmJmSgWSTl_g@U=p=ZLu^1+`|}7jX2@ndj;7%lV|-JJO9vH!UIL*NY)aJuJG9gKI`*^8i;fp8N-0wL@U#QY?O~QX^zWof`+;S#@3r{m4qJCJ>AHW50&{4#fetdGMW#uFx-7ir}@@|9QJKp`|I>r!Aa0EA&pj@P}tA2L0yJe6%d{&%_2c=*sTWqsD2P{+r@>oY3IgqeFBDZ04F&#~C!hd2o}!tb%M?{}cCQLc#}lWkl+D1ng>zC2I}SBo<l4J7U_|F&}vlb_ZojxsFJw!~{%BrR(H8urg|C{7zw);Ih3fJT_1)<fA3^rr^S;YWc7L?%cG+z4hAkz}@=}muP-+uWm?KA`*TOWH3I)Ep&yet4eo+5wB?p-PH*T^wCkb#7Y!{h}N5~jvbbaW8jq<N$nw9%6c^#sMcY!;9#QKRc@g!gqnST$J;nt0l8ePy#a;@tHrLnfacsZ=SBwR-<5QVm^%mYGlAox+n(y;Qtb#-8q#5xFA!bU{pnmYet~A|O@{qq|H@u_dJZ+&LqZWAcjuOoVXkS2iC{m~QZNJydC)ak2sA7Vu|(!M!aTX7Y3k8nlR96X30~e-x-}R*2IGWt5Co9JDv8m3sea_HoLW;(8jj9CsnK-+I2fz#;t<XJq-$hb!CqtnC~2-|!I0b*0A#j5R^8Alubk_UP;mX01#@EZc0Dc&S?EPfs54n+O=D|t%PA#Ge&3D4w*R|TxkFoUtGueVUbus%h@cbza&y~vrU`**B}r?>5{xrJN1W(J2tjfXAukhBP4$f)dUKCuh88lPw-AcsQxtwr)G(V1FrQ(TERyNMO*>I1f?f#CvM9T0Q3^Q&z5kDb2cnt|z(GSqjN>M;<3qLm8U~)bcQqKR+nzI!t)aV~C^aY+8Gc>x_|;v%-~%1yIia>ymKW^qaBOj8YngHaWDG0<io|4lBjHy;r&UCxA=dvh=uK*4WJu;K7>6n-JZVD|Uy|nA<Zfw1Qj2QAog&*$tgJzsAr}4dbx#OYW@^0=#%{#2vxqyh66Bl619XY#<Ec5h=TPHgDGO#si%wpcxhqpqCwAx;b)=83-|9A&uGFEd16*tZ(Iz^`GUZ)2FIp`SVmvE|3XTNf(zrtP_39L&jyU75kI*UWd|KC|wq1Ecsgr}CN8w~AAWJE@XH2*F$0(|?lnaxIPak$G`QQn>QK=F#@X*-D=E9D=+hC=^gPo8StjWS8D1N}wCKL(~9#%rZl;9;td>Qy`yQdiOYVlk3EC8oBqu_kvK6yGEh*&~dU^&cwuz3T~r%-@G7Zyq=m1_V&Oo*)^_#358_Ut_w$AxD@0FT)C^`hQg@Qwk&(&Kc-MYo8!L?x*B+83yV(|W-we2Q`n6p5n4Zc@%c;!Zl3u)KQ_ymA_@0TwF{xWmvR#cXNz#sqHxAy%58-mh3xUM$Ey+<My(XQVTl+pqjC2|TIKZm@0mZVnYaStxCKX2I+U7;t7reBFyIL2r*{?pqc~>WZ~1#AXvE%ecNRDNb(!HpWq}67B?t2k2~o%AR~+5)gfB|Da60MlbB34R2(sOcufXh%s!2K(uu+o_^KYy!dS$g_MQr<Wd7>A)C1u)yv`d+8Wp4jz=TvRoSTPm<($J3&>r=7Kxu_+Y%o+bh8c@Et`Zrv=WZl4lY>g=f+Bqi`<66_Ka61lB$L(yI-hB`qTVGDL34)8sv_0e?AJ!YsHM@Ku8Wjrk;>@s*s>0-GMslknFH2cs7V+5F$HhzzZ`{Q$J<&yz53C-fEeOYVu?f)CH-E<JHB9avql@-8d<!R^BH=?-DV>F@jJ7f@WWQ=SOk~+ZUwx#;VvbR7i+T!?n=9dN59^VYJmnG!_pkB|(H?W=kdCf@g;xeFkOX-sWKS3I#E;tPQ&li>r#2<@{3f_9i6TQBYX`Sb<?&K&}|0xzc{>YnzfpX$wa+ZPzf`l@?EWiuFQ2+7)0XQ)sS~h-PDSOkwN7d!9Qgl3;T-Ak>VB*2q-CLw5E#Ug-JNILgyUG9hf{!0#D^%`DKQ)N8L-kvHnpME1_v)={1(B$>$x%=F!JPr00m<o?+)tku%XH#>}b42Q8i&#X0O)tpup9qIc99`uZmKu_ECjm~h`%|;F|m5~py%UKUtj)7!0jbE;TsUZUzE1BoM&t*p-Al}_6>rae=bI+vy*^P#z3w}<$Le?0kg;$X$1b+`;uhp8JKYM<ojYNbeV-qyZ{8dw(Qj`VIbYB47YwmLayeRG!3RG>iy?u}@x}3H_qNv;P7y<vnz;w-pFcPwK0O+?@_QRoY9n#g-BCzfbx{Y3;@eML0>dFE}eR8>rF0s#xToh=yFT89Us(|CF%Tu55)%mN!aWFb8?W{$1?R?i8SJ7F^s~^qbW$OT@wVJZ1x9XPAg#_dJdSuQ=@lSfQ+r3M;4z#1nm)YayJPv%yyiE`~NLmf4yKy(lsF2cWSCQidqE1u}_p5>(5ZZPs9@rhU*laeU`S)W(bFX+yM(d@PEGp%fCDZNnV98}Hy{%-YUz6$3qWoX2I`v!YsOTLs+f}jTP*vw%tojzV(l{c?G1zJoDsMKU<Q)xAtZAtLMje6BjaOH$_DiQN>{xEa4eX3qU+R=z8$h4vHQAq8Pv@W40NJ*~7@c1<btNZI3Kf_~No722fKOt0NKC)6gr~2GIa;xx5)vrqSM*<a_K~x|X-v^!O}v!KrI0|PkQoqeRRvha6v%C<-zJUp{~xZ>u~&r9Eln~YjG4j_=}*@M6%oVeY%JT%kOLKMIKMQ7TLmC8#uVF`6lv#<)*JJRYlRCFEZir)e&PRemtbL=_2r7VG&^DWvghsF!f1zLY)!aNwUUUHEpAgQ_};`O#;5X$X9?}t933WE6-OQp$DOxrH=tmH)O&^=<0jtHLUJ1L`Ms+X+oKsMC(*-S3=3Zuu(UKHOf4fPXKg0j%PurE5Cy0l;X>?*w+5X<QEatPzUI8LDOFAO>G}s)vf+vjC%~2`^VBAE{QbdLrg%D+Kz=VbdZaebz+Y=N%jv7(n^i|>Yi3+Dr@3}OEqazWFy_X4Sd)ksj69b=Y2F#iTgUzpe0>^G+9vk(nyd%93BRnk%&jtO-c+Qw5u$B^lz{EHz&_bkmya|t9?N+dvel^z16FFXU0ZI7bp?h@HMNDmek?8)4oyI?3U;oiVLxw!&u>&9hCacL498egy-XqP)XlNp%E`(+0RI_7rWtg!VXVkjgBhYOL#027PM6^^Y@68P#x?;tuu+7h%w>C(2)#P_CZ`az1N-p1AKVNuze=&22SC%=G3B-$$-?K{Yj3T2$DY#v5of8{mykhE_A3t%Q#3u>dlKEuLwvdEKTY}n|BBY@SdbonKA=8=y_3YSrh{R%H%tu3GBRzaMmYQv_6mk~FHspYZRp@qegUxDJP#DJslnjQLd12!(a@%AoA^N5T<H9`Fon|+k#}l*qJ^Z^VppB)(1sB%rSaBNur)z-Gk=je$Iq~40Ffu{w3H9s+_K>(95#F|4M-{U*~bD7S}Q>O_Ei1aWE|s13GqF#58IXsDs>V`kkt1wJ_F2bmbmWM2`)>{%6sULsT0Qi=F~8Bbc%<P`gMmfS0ZFT*aTW0^HXBzSqidHt{&|!Ts6Y0u(>JJ)5u{^9lsukOY{w`Sva5hmj665x3$eMbHO1mwP=mLPw0U7h!JC31LI8fLIrbUXdKk!S$Kb|had8)A?)Ci@<o-Qe<70|E<v4I&^goUqMgt&oR9cQ8@51Mv`K;@8(+V>_BdVzGmJ!Og)Z=&E^|`E0ir!-wm-a3tFLQ1yZAOP@yN1OU&*E*(Dk~FBQz`A9D%JR@C*Oukp&Y!Ti5|?Fh%jcBTsQv2a}U{?`KiZ9c5*(N5SNA!N=iRBE6~^L>)+R&?u9tt281+Sq2%j8^qcZy#$KZoKy^H&H=ah)B8fmG{^*H_ZYd92xVrmxFw`=MB5^MJHRS`@lIGO4^4CEu!IuAE=Sg50lv4gpjt9D>B%hqsW+d-py1)&Mxn`%n>;SFNzV<>TiQ?SN*O><X02VGZq+7m03u*iaaWWp8vgUr8JYwTn3L{b*I4TwG2%q8fM1#qtjgOS@~~x=*`+JH(gR|{kd{?s+Od%v3WHOvAx6B!$JVV4Ebg9LeHILf6op3?(^(yY&4~!fR6;UDYPBM#6L7Sjdnf}{Y(D}W3vFCb%OVn#k#T(Y_wAxIZl0jN&pdUoI@G-Bzreh{8@l_kdLAK4pS(&?(z_hW!9Zt>gfA7vM5Mh&t#<Evjjf1@R9m-0wRLcx1f4>6`xk1b@~5x3kQ`^I@g~{+*PM${_Y7r#ge{&~Em5~ae#<HL{wvinF8mq02=Vmy+>UoMo0A#OpHK`&5=^gpz<j-h;zPHR^pyaMbNm}%BQI>FWhwDkN`hThGR^Pcm592)XmzUxA%-EOS(k0k465Q2%c4C0$yJiC89l-l#8jqXhp)rd4?VnKVyN|!D8~@K`-SsTq6cE<_JL%@#!t6vX6(0!39;dfv(%P@DqAcX5&Ss;Yt^Hf<4HLKMZZ}b(rtQj7bN*?JDN<J`eV}qtw7i)^N87qNm|3vV0eKi<q;|G*H_oPv$1MVHyhMs0Tt1$vAFz9qy26wE1QwtdDe0cg2^F5h=d8X-Bjap6gg_?r(%HED?FfuL>tOjN#_jc8@g(}%)!up4~3sgbS|D?0)2I01Kv^eMu$E0LOeM6bTL|}lFiEGm02HXTCf_EQ6(3zKN=P<i<*x1i+F*%AQ5qAcQU^%!_Kl%30&5X=*e(JV2=<<kigc`pklPY7e09-rr~A?mwC95q<ax`Dj@NvepR2nG=7<k=I7Jqq3#ec;><p;vL}Opu0rGTMpb!v6_ph$Tl8xo1RlllNhg%x%M%l&FTro?P_|N74l3fj7q&Xwd!Fpou73<7<Wz-L@&%g={qOSm8V;&>oEk4#jITD3(nD7rzXl)7P_l=#aopG<o;|a`2VzL}UW?k?bZ9x$z?X1qBN#ojE-c1>dEEy9xoh%-^+KkjD%i>lVp(cU^*6;=F%toBxUyt7+GPnj16#;ZlgpH8SX8dgo{CsU!3HKvqt)E_p#_cZL*+>UZ0H)B=C3rh?70s8+W;wr%4;o}K4jC8^t`gp{5BrhkO&tZf?HOb4OGm1Oc=G~gw`Dl9G#4pHie|3#F*Q-qvrkv*wS@fDA`M-A-s1?{ws%wTTx{V@{&1`@MK$CBoH}fN8=t#=UTkwKuh9yKk?t_@&1owmZYgR0E&#N1WcQR3wF!*6Ax|yRF0aJVp4LItZb~``&U+v71FW76L+Y;LSi>130#dxeF9@7)#iz_gjqr))WQ{sN9&<bLL-J}sUP8Gs5rcvSCEIz4r-b>c;(n3gIK}a_((j*jwUa3uSM0cT1^_<pN68)+%Ino6UIm_fWhDE)P-z{H|AEqZ>D2pS6d6Rif`JrPCmZS!Jp`o=pY#g1V6(dw!5Xb!Nji2RuJu+n+N^uV?}MOb|cK(XFG^d6Qe8`Ws5_j3lJn_$hy(S^WW736c*NKPCimM@Q3r9<|Z!2goCh9d&lJxY!8mvao{s}_uRn9ljY(}^x=m2R5d#iqk&>Za>SKL2j5&mRoY?4)28X!3F}|{kj05xLH@evB(w3o2O1u52tbFjl(sKYI~13C*E2mse4&*totj_gfGV+!Nrt_TEb0TG+^zMw?VKCr$G4)8kGYYgC(SlaS?9+T(1FCY4wvdAPn1>4sZOF6yg%#zG8fOOO!V6*#OUqTp^tJ+F;^hkD-bLW1fZC`KQE^Cp}_3__-+QCl2RC-@DK|gd?sKX?ISsVla>;glY0zu|EY*zg-eU2XTjou<3eCY!aB|fmX$>7044<oRs0TAKtG|n3k>6Tr=bchSdJlk88(27EHzbwj`bLNN2|eP_l84_M%7dO7!XM!@RqgF8HYs6P-5hQDGdKEAbkR%@lY$k48ZZ=AcX_%5S2EW-fVp%L;y<#ROZCDQj)iQXO)u#88YJ*d}WzLDR>2>2@Xy^NdHB?MN?(u1q>{10(t^-Bmci?%S!tYj72R}Pk0~A$m66>U;lC7J^lcDo@7`ZwX*zn0&6pDij~uPC{SchPrYmfH|$?zJLAeF5j{ZQ04hKl2!Rwz+2ini#yV7q;n~$GsnF0`u0WsWyJF^YeDGXif#E-cKg0!6=Er~sp+KV8l4gCEvoJ<>5tfgY46=S$iMyXA>WU@8G%DVl+jLP&c}Wt@8B{MztuaN$2et)w6n5jwk`6|F4)PPbZ7|;FEYeldl_}nOH$bQ(Na#S|{)rzDX|71Mb(+K=f#Wv`(U@Y+GCG9p*A}P}IHw1aC|1A-do+!|f+G7CM$j0{R>_n@B3dmIi)G!bLa5pwj{+|B^UqF6V|~C_Y#syfrkN5qmonm%aJlMS4eaBvN$6$|;@zuc6h+$+;;jwRpwS!i<Q-kJjSqi#n3M25gcDccx8=EQsR|u4ve5UJ7GXyZvj8-zPR~G936alQHF7j%l@<e0A+}c!ft3%+s^I#YC|uPmsS{t*g#szUUvC(%a_8fT?N9Ahsv__3Y~+cuNXHMi*JvlpDp`g1iTSU5ybNnPfsnKc8bHmN!$M&M<_BC^LqF-;_U#bU5It<bZQH9O!zTQvEWAn0?v<&PATqX2<3}<e+JVCWGww8)!|E-D|1-;`)}aT?TWXeWz)~@nHiy;|jr-_LQwo{<6DlSHG$6@wJJ-vo`0P;O2~cEd@yJI?0wk^jy4koWOyH0>Z7|Fsh8bp<0sSED1b?8V_BklI)@WT3ce}XTP(a@dt^XEb22(?$;`;sLTA<~5iw9a%ucEShbIVNWEfW#R2ZIF2FoPq^yjcRC0&4;wGJ41l$~B?vzFb-D|4W5LlgiZQuump#zFbvYZ(KoJHE5YRrV6^FZb$?xl~JX+d>egwf1v!hRHtcT0O-ee=c_YL`eNumPRbo1{T^TY|5N%pD{aQc)wX?)%Xd9(%9b;F_nS>*Z9=59LR2EE4afSvp_DdtmnDvIW+<?+t+Su)&&{+QlOL5;wo_Z1ZBOr~Xq?SncG?OZR%a-&mu}g1m9RS(r2QVLlIw~cZ#VX%P2sR8DG6;z7n@2R<_7xq%u4X1Y}I#FDJnvi41xr7sb`_N(H>>Ar|IIuWCCwQa-paBJAbzuC+f40wko@4vw!4CODQ2w#KdB%UClqoSo<1?9Pyx)9@U^@m138<UcqJ-F}Hg!s;b<Tja2_8xf@%e%bm|Vaj^;%mx)u#HR>hX(Nk8a4<8IKzsI5`B2iUoLu#N+wDQw8RmopZZh|nHNGH$LU>?KiT&}sY&%Iny$<(Ja-Aw|g=Gx9a(@JOUZqkZ{aCX1S`|~S;fQS(v3@EV);rMtIEFsE}Hb_Vt8}IlblUg&$Ujx}$BR7SrsK&M1Fqo$!s*Ua?ad~I_;`&X=ErFXsf8S3;QB?&Uv~l)om|cmPMGm;^7b9k|tg%+3w~UoasU{xF-jrWs>Hka5`18rNYAF7=X8UFJ--XqS`sdizX#Pp)?vHanuHc`i5Jy+3NN7UBFSN2X8mk$(6fZ!LO4q$OE+n1c<uuiPuDHA+TQSl`;Dxo2Tv{sSDrvvS5s513;gC4Xwr-o7PgEhu5CI2M2MHbp_1>4L!W@PkKfR?#J4sIH@_Qwd3bP8;xP<a{5VrQwF)(JN6P1HJ+Iyg?1`G;bD}q$qVjP4<ffCLGp<SiFerNwbd7vHOtlAZ0z7M|Q>X9H{#0T7k3##h16+QCj^O-er`>JXZUbad2<+fLHDUa&$0U^yQVV&>^2=jG2j^iRlA~`v!xY~e5yEc|~Ou3PjUjd|wYN3#)Lkj1Bb^@W8`7&RMnL%6ym_cp<CaR)f)pDvfsu2^eE-BPfTx4qk88%o~iG^dLjX0J2JjJ<`N~aSGR}BRvLCt6U`cwt4Y;N->Y!;jlJN<zW;Oy;`Y$_Rcdt<lLa(}m$#X-4Slij0~3_F#izCR!8bD^|4On|gz0T^WB(8_HwKno^_T(S{%E*S^fOt#`)TlOa;M{1Vcch9wz6&9jfYrWllq@@(0t|47emwkvNikQUz#0d-;A9&feGk<Ohxkjsk(yKWue{Jq>Pu^>EyR2li8g9mqAKj8*wGcP&2SCMK`(nX`$I3Rgn6a|@DU2=Dnx%l21Z=ev$Oi;QbkN$Ch=>s)RRHhaA{;zmg9#BL{Ka}|!PTST1rIe`mx*DZ(JJ=ff>TP!L|61aCJw1;ybyy$kwmAi=#tn&;`)w{4p=v+GcJe_q(FVJ-|;{N(gTJJT6~xtG=mOc#|MoU9-Od&3l%hoF#-mrj}PeaVOw-CCj}qaK+Rx*2sfCn%Nz<f6ikOkV(MhNJ~1DWU}`sv7^bz+sKd#not$9W$CHsZLN3+GWkuGS2?iUJVg-g}#FAnK)3VZ5RzxT)89OH9Q;LlfD$FEYV$Lrt#bsHC&<V&Ja@N@Ivb}5V+RdjEZ8)9%zTXlbru)~!#D+wOhzALVPzLt|g%~e9$cD{?2YVUWomzLrdAAZLUd?yraXLBS6A@Pu`Dh9RDa2M|{&`7A3h`yWArt(^%!>gGYmH4zlN~(QEb(ld2=P_5QwdffFfzB0JZS}iBY%A=Eq1om2Xy+;R)2=lL?Wbt6eZFM2s6m-cr4D#;5_9t6do8j)_Wu-a7s9`^0&e%QJlspwGPL<c~vo2Rmx4tz=I4%A){3&NLI5-%#iNah)4H?+eb-sVUVCgW<fJJP}Hq1<<1rbg<{tn%RsWXGZl)H#ukjNF@`P9tj)CcGR%z{3(~x=i$ztn%Zl+r1LNb%m_!rnFD0bz(c%0E;pA}MpR&<{I^IANz5^kplu&|Zl#^$h)g6l_`>V6C8D8EQOX)Lul|Db1d+&X@o&`X#0(CPh$JZyDzUQFSal^9uEQi(E_^TrqxntzNn@Bn4o9-}^9I~HfqA9s@eDH3r%@3X1&{y{yV@IanX7vx}sQoRae1C88ADo$&I2~a-cL}w6alA*28%sGThxEo#N#D4CaP3XHSZ9#%Le|(>vHzhurPn0N>9P6f_!`~Twy|>S4$9q_LrVGBb6M=|YwnHb`{l+IcHfNgk#43{RmyFML7&be6p5k8qJ(O{ccIS1G;F@?oxiYb#`iu2Z^H|_Bje^bwV}6qiAEz5q!cLHeX%vPd3hlCS}>Oxbif32Zra({&8QX~X~hB~Zsc0gJS;0J&A|DuajBu4Ey2zNcba$FJHyza`r&gna;tpv>fzSnXcvf8N*YP21r5t|QOz&iy^ZuTDtB`+#@D4KyWFcv1DD0&1NEI+bXR-6AEmLYwDX&XPqZ0CAK+2v{C0X1&uJr1(<u|NTu$Vj>tHtG5;?lsC<Tu)QAXq-i<Yc(9f#u9qJf(^d&(L8-H(JOBa<dECYdxzLHZO7i+kC8>=7Nvg;`iwKqVA{T$g|r05JqzBHT(2<Uq5?d9VUJLWD&y7ET0H0X^!4cp)Zy4*K5kgXHM&@DULsLTpBG2YZMZAvu&qNTjoHagpz`pstB717eZO)L-lyg1~$tSL9KZyds?q?&g_DMAA3AA{Cel6)Hwp)@deSqTb~i7&Cr-#CydbefQ<UMtPHeUKsUY94IkL)!mp{cpG!4r1KIg>G-JPl6z6ygcyclB+o!=S;eq;LX*Np*_i9H=dx=JTb#$k?H!B8`<^^JGRX`G_Gko}6EpERo)r=F*%~G_dsmLBP+5GhHLG!tgq>10k;EvpN3idx)26eaq@45m@8U<VPnkMr8RwLijkBkf68e9L4VNh3ou_&vs)<%Ci&LTJIkI(BoYO7n@sCB}9BO4ZdyU@te4JZ6G}6v=f1gi8@u8OG>DeB;+ma=+^Re>H_h)t7y`*1-BPzZ&qI`sc3Sqt;3rhtX^Yc5<kjxfGB3m3qwQzvJ;d9;ld@gnJ%JGx=v?(`uaWOZksog1U#xpWcPENAfqo%qqZ(`cj%c$|Vl&eX(nnsF^vh2>en{l@>{BX*>G)`ttG?K<-?#osAz{wu0&>Chy?Qq^1F<iiho+(jWb%xZq!NyEdHE!9}WV&mM7uP*ucxk`CW2$_Z2maqtbr_wgsZeP^<H~HbzFFzI%beVP^JZXd%*}2kH36wVs6^SCB?S}#lP~}r8juLY;dn3@jHYQCsUM_4h*ZiC#0bNcpgaat5Dhuv2r~whfq@x}G)Vy1E2Bh@o^p}AN}W~$VD58+<cP%5M~?$wJQuvS(2j?WRxrmG2{csN(Dv4T6)=#9^GNO|nN54gP9IbC?+L;1lEGz~;I1okS!*h7{wPqCXO3!CpD1<j>v{Vti$*pm#c#P7Xkv+PI1%+N0$(*OrbN+2GQF}Y>Ff@>*d`h+|D?2nnMD@>Ej~jY(Z>eGbJ`|}D^YToMeEsHVgr=^nMOt@`_m#3nc}Do1Y+zYESygdy-TGE*25z&$<>-$dRPhiHvzg7A@|i`NEh3z70w|(K_S!%hRldwK81!C^Zm|$#0ncdzHBV+S*m+^#)8y`fgBbF!*E?j(YTt7QbGHSuS3egDp$ZXAh(NmTWk|O9X1Ll>-24KnSH*}T4A_Qxj-=0(;D<NMgS@eZZ#;?Hd$;SYk__a>||0yH=$b|q4<oyP4;CDWL=_CWlR1l`EUh=mpj^<QNJo%MWOzR5)l`U5jrlJ97C0a%|%$Rt;zC}Cbf>3>50mHD)6A_s>PB1g`V(3q7>-<Rii%9Cg0=cVAB)WR9<6eGVsfbt1#~g$4(j-vP8pTerL=R8DO#SJ6i;^k$F3$ICMk5i%c2Ko@-C-8q9TNbODY+r;!o3)zo6@FW3hP1iH*Cs|t)SG2VAM5I+Y%o|u=3E^&yV1Kk}Y#WLCZStAB-7VfQRY*LV8L80M#sufmpL6$ZCpzk?nQZD`YTRbfU*(+E4%JdsXUGN+<@n}(M1-JCBd`~F$f&hDN&cGSw%!AnBg2ID7JZMdbfh;I98Y=YFxqr>|k$)fgSz47T7q?4|hgI7$Ej+5)PV3c3K(aa>HA#I&+(xJH>aHRbPr;0awzW%G9+x0&{k?2Nj8X3wsM0w018hH+Q);#yVCSl{44Zcc+2J*dK?gj;*`1^G1z|PbqMM+3AT{lXaWn5e_t$U;!?OEnBpldEeI45ys9SP}u^Yk6S6FQPir3Iv*x|N`u_N$&&g!z?V)E1iVZ=_1M5GR5pClTVqf$Y$LvWvl%I3jTgH-n99tXsMi|Gf&2cYr*-7aR>(%KY3F@1oZt+g#hNX!YsVz9;$C;0}rqhP}vzO|8(vl94;&SWwUwADaW)>MG8baN93N#3;Mzd9ardC|-jnjVh%t@oa^&31u`OsMR{jSd-R2FWE6fp1jSVy<f8N!peytmH`;b6>0?7zctC7HuOneObghL>c18QX{Mr`_+R#h@_Z4#r+P!FX9nrcp8nU*}+9D<yqH&#_M+wV7J;d<{4fxXG8BNgg_mSIe}~eQ?Y=@!<G+T#-*2>CX(nA@*&Kv4v4n<RA8f>tF%tgT?Qzjxx}EpmxGxc5TCE*8j#uj=7zeJm&G<8dYtY5Q1rFE)N}$lEJ1cmQkWO=b{kXx@8SWym_*#Tz5YUt5Ka_V4Q0uV;~3jUr+LM}yS<z1<<Bm8`hS$0Q&`<d$IeYWNzhCxC&vz+etDN#xWzEuESAp8bC7K-Lv?PTw9o{#QZ;gEDz?X>s`z>O%AQh+9)4`A^o`?3z3}!CV0!-DdkioaJCQFAD5<A)s$DW06CoRIsUbiro;Qmo^$%cpa1odx-ICt1;&@w-TyKj(NL+{C@#j*5Mquw@Pclq;+=?Z-4p3TDt`CY8Bo4@(1Rbl`Jv0O<T>XY}JL@FDlj2fJ4$u%4IEuZI6d^3drEF8!5KeLSr96Y)p*-mQ)B_$Bd%!mjh_(|@`!Ru3%zeyNxsad=hY=Fad7j|pX9<Wpp}g36(=#mwwT-En`dfAo&)v!(Zt6ma@L+26$q}J#?h*-KJ7UXrJ)zyu4>>UoCfSEu)d?Gs*>XbEPzVd%ub>E(SjokfU!*_6VAFf}N%}|)$gBf3AjUP`5{?$O>;57(p}#<2ICs%!#CBrQO&2V^L>?vyh09YQBZr^u6$c9FKca%l7(JqlyF{>^BIjwvb5!kWZgC20-d|!_1s|;vYaUB~J1P$N)L8ytLDpCT>-aD3F24oMU6{6|yKde0d?88csajUK$&t*_C(~_EQ1r3r>nfB^Mz|N6pv+AEAr%3lvQIRG9V6WUKB7+Ex<{)V$|pB@jt3i-lRNN*U0r~Xy<o5drHM33!b0d-USzNK6?!kDLdUpZs&l<`YK-^ziwflu*7f&44mKJLuE0CdP@?KQopCz;qG3jGeTa^U>(f<6WwJY;sKnbw`YW~5K>{T;$wcGYi(*W+<y>h9J9?AB3ROxY#F0El+9pqOvAj}ryj8-{m5?#<U=Ux5=`HG(HI;h&=8M+4%862QRHN2I>>d{(FWW`K=PvLda@<S%1CQs5{Y*6NQ8gLIjvV5%zB$d*f{8H@8g42SJSWvg2v6SkrVDw*Qx*r(fN0;PByk(PA$Me+<3h%R5C8eVPiSW0aCPJgiEUnb?g5_B=&m63F1Sz9ENxN}_2{A6iBOBErprtrC<vV~9lv=(AP;IlhCGU&-Kxm?(>H1mC7Fit$o}4EtGLnvBnuDPLpkGT5~gyD!2*E>+jyV>A&Qdg0g+)%{NuL7%z}X!ScaVH_JBHmNB|yeV%CJZD-2hBXyc!|j%bBr3N#edoDL1Okj?7PN!9i%mtAB9x<PcBT1ni!boh_K2wO03ONbD^c#Fl3ulKlU$)*@GDt@?vScV=FUgB6Z%?a2o1ddsR6Oq7@F%<Y@F*Y|87}YQ;=-5yh1-%aKh=6JwQoPrwqxQ>NgM;NMU4p_u7*0y5r3p54K*a%N^kJ4M&LoS@4)}dm3jpb&)P1-Sm*dMstJX3#JthA4t}{g1>xipLhd!{d`q|dQhaF9~;X9^R{0`RK@Hm-L^Lq2*{F0Z<wHV^VtqVZX1jUVy`tsNAqT;kc;?ZOZbEY0I(J5AXGi}*auV%KWJk@=1611(U)T)Dgl?`qFM<FOJo<X#N*PlEn+ScTEB8V1pxoZSvDZq>kW6Ee(yy);7Ryui)az({6St<R?AQL!~g;*wFbKtcC2()UT6#jJvD;IXenj)+pa2^TLkdpITdfE*#-ZkyrmSSX7$vfy;uT=R$9G4rf{JfwstFTyivg|E)0WmlEw>xzO@3(*2!^&gv_yT-P(8Vq)UaatcY1}0G5L;G}NsD?BiL~+IK8a*#Yng)<?}KJ-9e8YEXqs}AY5dUfNN_AVUC^VHa8iw!4&Apa811n%9G==77?$RQG`8MSU^OycP^%{n;;LI?1y6f!=WrHTAgx6$evoE{M|sf+d7JikmDG+m`k4qTH`ATT31n+lNRs8&<5{7|{Q1ZD0I6_Giv6|$O*Ls5+;L45agDL#Ta!YkoHj|U_ll%keK$-|Cc_I{)_p0SV%0HoC8EP2`PLLV7?p;RJ<G+R_LYBa4}E(Xe0Rhbdr%?me5vqA;q%b8@YdMu;sFv>_Wg!XPy~kyyIuE?6>a5V5p2y$j3JMH0jUUb2;k_NHlV;3?W#N8wpHCs7JbBdDW5>UBB+>Z$x={)9Q`9zdYD}`;{Dmh#9<04!YtbS^LsLp`SnHTx2vk=g@@Laa?xn+lxzS$BiSDOJOEqxsZl^B7*U}-%qy|^nev+QhPXMR&+k)mOn7jbt{IElJShBH`1ID;63v$o3UfZ}ZL@*G<C;|nQJD1XHHQytHiBLcuvMaN9-B~{YKIf@C*pStR{+=u%$47X)4dZ>;o~Ox5yywJ2OLG=Q+ASszDuuaed^j5x_v}39>Tx|9|>OCshq(Ca`n*bM4M`bRd+X-udmMFCmH0V6u7Hevd-Rq{07DuM$Ebg{KTLJ@7(~($?1o*Ze6uQlCwq>Vo{XCI;L?l6gz7*>UAl-EEVY(sZVVOnNZ!sdCz*E6yw^cjbVIsSw%3u3=lNAoD(ms)pi*X0@M5Da)M*HzCn3gSf07>lG?n!=JGhKg)pUl2Yn*A(xntn2Z|{tTDGW6_`jwhupd*hS!2X{f3_gBvI22jFh3CskD%lyv>C&=;u&`IHFf@*>R$iVOci~k`rI55J;GOOn`y?)2+w3m#iucp6BCm&K2sbA6QBjkV*5VQYZ514oEX%%j+NU9{YKPeXI;HWtltm3*U$)1)O_)hs;kY$7#JPGb0-%OJVF0a^SNeVsZsIM4@r)2N>02*SSUxDe5ym0M|2mV`6a+t#a7++4cW6*OF41i@}|&%8Uh-Q53+tBP*S8(P^hOKp4kj(ogh{*t$LGf?@sTnOT9XSdTl>s29siv7$b4doy;8W&~#%{uTc;RxqQRQwjW$2yqA>p&eUM*dJ`vF+!65OT%mcSQz<CH<=0qS14YRk5x^;q<WT1-pG2({8*W&FIQw9}f9$!`wC46f#D!X{a>@>j*n*Eai~JWQHO)p8wC#-cg+odUu&>aokeBGvW}*Y#{0rTsSN-c{Jw@GHotQ?_F|P#mZM@(Va9*gQ8ekWYKQ%DT)hk|jtMUs)H-I4o($f}8yXcHW5rKO^A~!#S@=if*J49y<+hH(p$Rx8vXg)4tqP{;4(e2g04Ybu!B$b268%RlE>qB0kz~2_p#?dMC`BA`}yDk|*Wh)b9r$#vX$4KgQWPks))wO)qmMVqXX*j&n58=x72s2=@DXPNC9aV~JQGM<xw4F6nn+<Mze*#4`eIA>47_r@AsH*}sW~uQ3z?vry-4OZ=8(YDIW9}jf+X&VJp=M)Y-qQng0urJsn3KGsfoP0VvHN<KAZUb~4KdF`L%<;+9D&!Pr{+ToCobI35wG;*!Z+SK$H3Sd{|&o+DO7tJJ~C6NAPgUG_G<TX)p3<t0})4UGRTjBlXUkS{IU#RB*{5DxD$_r#)q5NKSY$JoeWBHHdmn^Sx^hPyV=RzNCJx6IzCQriv)nDEnMV>7me!sN6Uv)!7K$XAgQqk2^NGlaN7p#I`j>z4JI1vk42ZQ3?>z*aTygLjV{3Y>ILnrZ7<+G4`6WM>u_lYq}2X5HaNT4Wf;Ip_jPo?<FKlGf?TY_sQFDWBDQySIxsKf*Je@M=cM=_&g2iv=pObt9MXx+pC?+mrf*@~-P_NU<aQ>tnckkfc$F&yT1wZA))X+}V)&;OV%L0x!add}pF8CQc;-#W#F$%w5iCPu0+c#}wR)0^p;u??tJ`XOsi1%P5}`MNSWaIpKk#{zBt+R;2lsb&xuDXwT={HiMR+>P<q)nq@$&@cOp+BLP<IOC;zf)o2CrB^bXF<Zd<moqlOJ_-R1eW|`?Yq*X1?8kzuec+Z=-<^!!-v%oAqj{T8gtDhhkh7q#&k700__zg8l6&e#^6k)aZ~ssqGjIJ`wo#m(N|cnAQMkZ1Ng#rv%SU3u0fhlk_+JT>!4s^r=JZ4SoWoT$IaGf}CXH+KKb1Ywar@I6G-hq|@z`HZ9eJ@Pu>5tRdCteY0L>_q}y-!$rP8Y9T>f(3HXe6OUt#vJ!y_%JB2<hH2#FT@NN)slEcD{)<Gs3F+=&$TP@ZmO<GNsPJ_JEYE%r=7)m)+J7=ngH(U=&Jkm|3P9+ChXuR`-fnb_t&Qv=3nT6Obn{P5P9YILd3&Mvc65b1nhF1a1mJskea@{L$@1*WD1$uC`cUf2P*KwTx!}h*Fi4F)weJ!DsOr^`0IU5K6u~>}<F_S8(8IC~;tI0WeH6=H5uv9O*%6Zk@rbIZV%hwCVy4_5!L4J5G`?u==+`(psumj)-pyoq)ILh-OYt={IgX1>C6$OhM!uSZv}Qf6z?w0>me5z&MQeT{H}^o>8Y5EO)*2+cv$io*!-nnC=(%GxR%X-ji9pL-{k0@gLPXPAB2N(6SQfC4sK7BvYt_vupJagw?fA<msgtmpiABR6ujKbijXV?|ydERgTVEq6pYayX=ES(pdYc?hgQTPlQ@|9`6S@7?Zr3Syv{ML?kn<@@;Ng_o<)tZ^4;A;WDhoTjmSoT;w*Q+>KJ?DMA-g8?19Sv;t!|0XAen_=2eZvXI}(yULm^sk3M)D{%?~GlszvU>T2K*~5DJ1H>BA_l2s$2ATsq`hhyrF%%*lc(!UX3)cd;c8L2whtQ|)uT@d4U!l9tE{Kp&|(b47u&RJS29MaOy^*B>l52V~iEu%|@^8S_i}2lK^$y(gY}gdjsGMhSJ3|3TH;bUsYR;n7yZ-24}|%L0UUKs;dwb>R{QC>#$N6WWbmQGqyIh_y>YK_K)HBwmD&!^JK9<hm$s)cmr5nNvX9>#Sj)JIfcWN~}#DT{8-X(K64uh<9yCy%M)0-9|<4C{fvo@cILP+_}va(3+-@vBQ+C)?6#{((PU{H3m3IEkA4#CGX7=kPXY&8P;KjMvK^iE-FX(F;^~Vibl+xXv8G5Q{$zVN^cE0&6OGt3d+lPUMBt%B3`x#HxQ!A@8R(Kg<Yaz*EIE=ZoosnS8BzA10zZ-Ja;E_<V{MT(PJ8?5VP`A;K}dU=cdrkSAO~UXshINpFc(*Llxac2l*BbQ)8=&F%<G<g@dl<7*Q0D<s5TdH;nQvJ7f|L{F7v{e|i0`A8bff(deJX#BQc7G+CemAPedJx}gbC@pxw?SB-F&JkE}L!R|se;R^zHeh$_Qj>^jkksSteqJZ`x2YFC`m|<={i~4<+SXI#oT)d{!Pf5c|sFz^(VWd_I500rl1o#Vz1Uvr69h}_&?s}lhv)c5~4h2{PSZu{M^6Rv}8_Fi7bww#S#mnhF#K}(rzF29Hs^B+>G?&&^pXruF>C;Aa90qsB_Ab#KXS#9Lr4$%2Oe$7(M1Cm&5a<s>?;D-x-Y_ApRdL_i3Q!%?pr*r<D6?3XI8p@6W^15L3pt}p^wJ)nJOW|T*u_uO1?~PQZY|?%@OF!W&KY1^{{$ZlAksNjf4-G?AfmjsCLxK8FpUkFvspuK2UPoK>8jMc)o|<us`C^y75oY{L8@)E;Wh_(1a2J0=ki#586VU89@Hw0?;V9*(h<T`pg6@Fo(U>$`1Mm+J|oVjRb-Bas9&Xmuxpiu+}S0<oe;fCGtcd;&0etVQQUhi^aKV6B6xtm90xrYWwwiB!70totKA}IsXZG;iFE*nkw!_h`cbHqq!JS7m98E#+>X0#{&E^ROGC=DLrd?}RIaL0z(o3;|6~5!W#$9-PTyV3j`(iI^-(vI&FB0!V#Y*2-+}E`yM+=r{4Bx@{DyGIuCTeqMQ(L?FoZtJhPx5Hq>Ym<Ts{;<?tPNohM<(6zC$un;2(i7yqcG#Jd(CiiWLdlk93BxS&w3!s^cZ;m&|<hg?x+;qZ5fZrAl;=qZUcp6+7gvm4w2hORg8k-?&J?mq_ts1;Vu91VHw~JpAG)%C?XoyF=h)42w4tnU0JT(q9%K{Bt;)fN%oH8FM!|N+%SESvDy~%)Ka-#E%8HX=6zU?V{Y~VYZvouu(V!&lX)dFdCF+_X^_yy~j>FZ@yTIofTPTb%*WbxsYwJGtqN=ui`Y<AX(gRV#xc_SyezmZGeM^6?>l^@ip~GodI#y#p0+L@zIJ5x7lU~*>)I{KiJ^Aa1aCG9UlH9QY<G`>TZCTy6%KMoDKIN2PAYzmMlA6;t3{tnx_|PQbhpR+_LbWez+si`?FiG+yYw<AIvBP26ZEiqYT!UErM_`3{W>gu?8*?%qUW~02<?IMTvf;rnzrL^`y99!A-5WbJR&Dnd!8hoV}uFJGVUVq^1YejmIF#uO+iG3`0XQ<=Z#HVeuF0$UzS;{_7~RSD;A=YNZ5mSNq-OuYSG=8lV&d(T}civ?@eJRSM;B6ApuB%sCh*M@<Jx%f${3?;mNes6GG;cAEg#FdsLGx1p)XMDw%(;<*rhTbyv=fO+QaX5g)CK`5kBh4bM9M`b0AC}J0uvkEhw0m6ex<ofKJcUh)s_?Txp+An;{GYc4Cb<3*R3mnLwhb>$<JpGPu(+5UC;4Lf!@1#8K%yW5F$2EzU9moS*U<C05=q!R6Z1oI=V9vFCNX-&vqT?~xJzwks{kL=P)6mE6<IM*eu5o=8xlqq|wVTap!R>QPo!e{w*yT;u3@F!g;3nLjLB(e<9d(NykCsi~wc3mE-Emx>S>iN{kTnGP040+;G`*<Xtee}Wkc>8T+7`sKa%Wo0-bWWmbG|b?bC>6g>d$>wGO8JZAE%yM`z{m85;m>;fB0hwX4YB+=;GoD%NQeD1JXrb_8tK^&dtXcrvVuZM~h=BiYG=hI*%sOf-w#1sJkMC%5XbS(dQ+T5t2iLoBLCD>VhHY^RSq33q-)AmH-pf!tm_S<kGmGus%vQt)M0ry20B!g3{{*CxiuRZ32k6yxWA}X3rlWa#K<!PKFdepgDP!j0UK4JP~Yvpyh0X0n3J@Xh%eW@8qeh^9bebXN*CUz++)D6=^8ttrfUpdc(?3$Bi^TfXgbG+^nlo_AA$L(TbOf$Oqgk+DuXX6iPVkcq&U&#R`H}eyV6K;|3o_7{-IHWL@NO`Jli1QbxxLwCL``qq1b|e*}qi%^1WV!M*=*C`l7HJeLM*6))k!F=GR&-l5VYQ?<Wt#)1veMF$vPkKYL|87o9IA=`+8{{*_NWOTm-SR`Bt;f{eNLOgvkq##av4RT6PTG?TQk=l(y_}`r5B+iE)G0S*FCft|jEu|+cl1Ko_yLi$-%+her*>!h1sUYz^Wg{}S=SE9`NyW+znb_&#VSXS}ZNtMGhIr#m7JRi|s}P^-4k5Da_Eqhpp;j6-3kjI=I`tPJ;B9Bc>m7AW2lbl0`mP96Z@_3`=%i4b(9ujm1I=ZLH6Q~&+*mPOWn*51ufca!I8Xm7{T!Hwj|^W>hboyA-0&5C9*xmDUVHPw;4uDzT3T~CZdol#=+{9PVKwn~-a+3t%^z(h>Xg^po!NVQ>hxBsXgxx2Va&0=oA);({oIF1=Jp<Fwdh&O(gh!GC#=L&)LdnX%%@TmrdWqzH63|Ogm$vR!M^mC{lbT%$h(d}c3(Ia$rij{p4q-^$kb^H77IXBsO)6C0Vzqj&_>6wZZ`&r(rP`c%z2&xjF3{EfCgkC^MEvf*+X~?={rL^m5eCsg6)HFGcoL>-td2_<-&gmyL7|)r5YSqH2?wsO>)lRqI8>AqYPG*OcRpUNw;fy947c3_ow)dDkqGapQSd;IL6yf>TWKO@8R2Uq-|_iA>#0-{1q?!_jv0?b*pu{(~YYs6uHxnKp`kryFcaNQX$rOyiKWYhwcs8?a-uUS_ckMO2~Ud-t}03fHbV%UpxD~HT<q_DFpZ5<ykOecHf78R~L&tr#kkL#V?K1m4m5sLZfA~K?gD313D`*teu?xnwQ{!^s7Be9{G6kVsBZqZ~P61Yjk{PpXLl6^cXZ6<5alFV)wxsMRM^lo<9Ic2S$0^ZC!$`x+bO=U1VtBaE##XSBERw#3e{;_iyK%S@p|_Q+ks*oQVZ@JVOYTgs@68e8N01b?i$21QA^?`v9Hm&}oXT-NNjZBdul#@^@@cn!(y%Ljg?vTLP;Y^LB}hoe_9qJCe6a*A<wiIvmewa66Kd-Q;oI1*B$g5cL-(w4wK&2Jp^w#IW}!!+kH&iVqcaC)DjE`tg!nUaV)U=wl#NR%z|<RyV5Wj$CN&=L9}Nao0K|igjHpx}{spifagl0w<$)&el(Uc-pta0sonJ=VS47lmJpa7U5^&Drf2vI$;OSF4ZdatwCLAOmkXdwtbVQk^=zm5mA}85jo9}^7UtPmv1)jX(1iftu->b1!bHrN<b0f0sH5ge_@xCRoT=#1)9cLID|E>RRF3Loy$yRId}!cOe5wHs@PXJHZ$0eERd#*Z~j7_bnw`Nbpkyh_$nxgEsg94J8&08-B0aEyF4H(5orph#8&uCp(=G;TLa2tEmRb|V*vJ{l(iJNPdntNbv)Up@9hOW#K$7q49~O;+y>zK@Cy)mfl5V%Uo5iZa^8=i?IOnd;PxLFOhF}my9;~HMgbN?SAP$;Zn$H$d-E5UfV@#ZgJY=-(^AI0J^i=776nIs%WIR1JfI0K=8a^(M(;7sv&b~wHpyxw>60O1FRP3aGI@RZo`^O^DL9EGm$eqTpPfj{hJ)U)OKFD%kz9YVY?Y?|(K82{_Yqpwl{Sr4B_`ecL_-AENSf+uuH0z~HNf3v953r;N8LL#BeXax_RaavX3y%M7)+h&#{y>M^7GvRcHRtJps57)B{F7^?U<kR3Wf*An;nkq{${;qUX)raHdy&nY7n4acMA&pcKUqg)>1qc@MLqR5YTYi6+%Iqw;mu^eZS;?=x}mbbfCvLn$c!yWIwjZJ9XHfJhkfgAXj|Z5469XM{;u87y2(_SEg<q&OK>of&3?%T0W01#3>ZbGnZ-k)a<0&?E?l-96dL(0nJn51KPdWBd%b2{t<o=$%aIlB&Owvf`Y4(<7Rq3J2!|AIE4_OavY7|=N_!Qh4MDbH)ghSH3t_H3WtUq?(iKaZu2rTQ!ltG=z%r_%Ukg>bwj^yYm`NM({?e{nE~#%on}!5C)Syv{9f2$C;JP&F_8Z^ppR)QgI2y7uWZDF@5_HYBVa;iJ+6(16&+tc0t@G9k_tO_NcaJ0u`SAPLqlAR$+lYRti;IT;JV1tX@@V_K`OYxuW`aDEt`Qgm7-E{w7^8Po0Ve|S&OJW$uWu2n9hP@p11Kb`yL}ljz*Tq-x5e4ZGV?U)-3xW3i5v}9bZs!hJnkeLsT&qc-1OmN@fol2hiAwL2E(Q;F=y=He;qbb|eTg5>8IoRx$KM$(q@?W&<Gc=QQ7#yX+)uixyO0l6OQcTU2iIbdTe!x_d~-->><2>t})*H23LmZHpF<zxqO8f^{2h1R`%SC~TjQ&yQUDRh{Fr=PSdvftCrpZ%a3L4cYK2z~Napj5M9Ck%|hH!H|GaHf?x5+!rF$)HQd~B*Wb0Op)I}42#%*2!m`;fd2%Il*Wj+sV(NEueDd>E)i=BT88$&_leBuE~_w+l1E;C0NGC!S^>h30SLjg#+7-D)8Zkrix)bt;}rsVMGC_7+a-K(+bWA-%j9pOgOcD@0Nyo&dwNE6J;c_-c=3udK`PuK7=PCGxyAXSkbl^^#eajjvSF0VC>c;)vL+wE2#%!(Y6^IYsE!xqk+;;5mM8Yj|GCXT-hHS=lQ;ZQ`DofS-qkC%w7BeGb+%qyccgH-7sHyppfwm(64LBGwjoP5qsLVEZSVh?Oya_dpIHNI2KZI&<}z873LKi(jO$rR_U;%i<t=LM-!o*8VT@uUi6gezAp9@_dfE-J+}FN!&LS-yQVD+NcW@dKeh|Ra&v&6XK=XR}!O2puTm42tl&Ke+mCVIx%fHIFW41g?Ejk-Ffs-7Kw~3Gsr@#k>9{DLFnPW0^2v2rD;;>16?=41-p)upTHm=Cf`rpjS4ciAJ(8F}iS1}U;kY3bfpGt|y%j|5~fzp|g(sgr{M0;zh(fI;W#?J5S8oSxy)K%0lJqdT}$(jTkuopXhCv^J<QwJ<C9M5<Pvl|;4H^~u&El#q06l4Y+>S2N<bt~V`QQftuO^-OucqIAR2Bk%?0S+QhmmC-_51qmlffXQyd3Fg@UP8Jcv*u>Iv`kSQ)(YpN*$0QmDUT{4)E_Jm0*MqkUhPx)y@FHbZeb~Q&_cB4ul$KX8x<XYb7AQA_3S%pp+HS)^bl5spG?b(4H6nx*CJ<O&V}HoSgX+uJs;ZtE(`ZcAW51=jO3ghGVxIcRXC*I?cLsBI?@d($?N#HBL>e@Lfhi>x;O|xXa>uR$*x71X@M(l3wRBVj?w`Ho$1g!SsJw&p1PB2%&oPpVVqlumZ|WXu@oC*<S?F@tJU+q_Vcf0jH!ZDg$xvIF2-6MixR!}8Orgc)T~MCIRUqjK2s^9(%;RsyG88|tFBH?H;EtU2{JUgUTbeMF+ZRUSW5Eg0HCrT^a8}S9)}8=itMqHFr2XR!%Ti}vkinV_vlEou$N)Y!qybXn8ti<6Tbodm8#7R3=s^bg6AT~BDjpG#tgsXTRb&=4H^ZTW8v-&cA3#zbI;&R;kzK>f8G#H=9<O9I;L5c-M@>Mm#Xy-^w$kZKpStsoUtl&oVx&YA+#J(C1q3UnwlFTl_PU@gq82mg5IJs<?j@*W<NlY8V@jUZs{?eD37vsTqbRB{TK0>VO7le`5oxr<-5(XorH$3%Y|lqvcb1VlS7znPbC$US=%k}#Dd3pJZQf+i7i&HEN)Q)j1xrr7z7F2iRJrtbX<Ru#DIz=s0F#A-y}*=ZHFl={vbsCd-VL+ljuR&R}F}MtTL~8&j+-Zg8XTT&jHoJ9p0SX8uaaQ3qS}Nss`-3W??|<I3H&H0$fB>&;=kmB81i1<~N}TXtdwmMw2*EJHIK6WSz<b>H|cRpQWo()3kRYnNV*t#^!x-Y&n~*);2izlGr9N^>)h90QC~>u?Dd!FyQk#DK;fC>tNjUOg!n}5#hxp$!fUtA%sV)Y`eOUT9SV@X9;26Auif&pb=s{4N`WHzG-Cno5T@Kspx#~&iM&ye}Km_1XQS+P2=bGB+_;!4DwiW-nQtZDwz1^xa~8*Ar^uQeLM$#`VY7Q<vitS_FExMR)xk8^5}B%PN(de{1#~bA1M-hRWv@9ywzWX2X^&e5b!W1(~vj=&ywp8bhXOFiY?#aYy(PRp(}0`3eI78aW(-BoJ7NMenMHp0-T>z&65uGMQJZ?;#3j`rMQ7n=AR7Dsb=U~*2Oe49$!>XewIOt%x)oAvM?E}F;XM*`#}IsH})!%c~oUBx8o<R{&eUIp=9fyfdNPX23t3|!VQ)JpwxK9<c4Iq0TjwK9w;9!GKK2~|B6P9Tt{8=^nz4wv9>L*Ckb`{c1lJHAd+~(5(H^eLN-1S@bU=XP2u?@ovsveNjDOLpzZ(hC+|vLNj+1~<wDy2yK^R>EQDMc%*}4w|BX1b*ISrn`rPlW$f0RwAHuO)$`zt}W_wo!>7%s0bnx{asdiTN5sC>+<DcJajiQ||(pUNwlMP`zcsOzTM?&+fskPca^xRKU+kZw&l#>E8T?jm0@7v>vsWa_DYR<X9&!jnglfF(k{M;Bneb`nGUr0#~2$mRINp^ag;~7K<*>rox9L~7m>4RFqD@Pi_FNq57apJt5aGmjz@?JqKikD>84Ho%|g6j8S;zx0f3+1U?Pmr>&2)$;cQ(62apJnNiW2X6}#Lh|g5Ulw*u460&hZ^7`4E5plf>TG{is17bk&?xrX(=VHXG0dX1<S13W)(zP__y=#aELeT0m)Nt&-}aTVimt;?By33ep5;HnW-1hd4cr~LYErNUm%=;5<P2YB!BaAQ`Q$46L=2d;xw}6s;osAhN4s^rv>TAxTao~p&?{iFhRHck;t729EK)3-~qZ8yRs-O|MGS3{99hmmWnMIGb+L8;Y?F&PQy9pMpq=ss}W{Tv0wye>3zIF31MXrg{pGkgRP}4Qu7J03v1LgCdBP2SNz^qg)#W>Y1W<Mqb$08)RH8JLfJk&0Ewc{8}g^QP3@BPxvv}dOhQdUEY+w)6kM!YhnNuB)CYd)<?MWf!z}M+Ima4o<pj6Qeifn`Mc>KCThx`IfMtrGVQ3hei$G&&%f96au6T|#-7Z#dQH8p%DXI+1tUtv*Yq%(Cmpp1Yw@{nc%ts)QJo@&ShFumkmYY<QNzV3XjP(-;))dC{0HRS+@Km1FB)QgMV|&&+dcofZf6Hundm<g(TitIALz)p-B=te);LxDycomhl@`pHhy6#05{=fAN5`MTWV-)iBe-Y?bwHAN&Idl7{Ohztnz-hOgQ!nYHu7auH&LQXkv$-B}tCA;YyAjcJF_k-VNkW%&X5#4mo{=tI!mTF-jUfllMTw_Mn*Pk<<a8e(t0bAOq_^a_1VS{d5h345s*fOHPC$sE@<dOr)L(gAyMs{8mVkBP1B#MO`up~7kO!mDQuwh`hYI62CM^(Jkd)$A%{@D~f5SK}am^qS^kIbSDqx5JrnP{2yC{8v-{<oX<u_BMrb5Z?RG2iDmXARm07`k=K|=LuP$`^VwZGyrDE5}Nst7ocGOB3+Nqx4q%xbd`sYpPr&-+w6;mzj2e;D23FG5;Am3VYT6BQoFH0+5|fMl##gQ{4p8kcf68BTAkY&of$I?;1ASTHuTyTp2|#z;7Ni-E%^5qChu?J>Q6v&G!FL_`KWfzdodQ0aR^Mx|+nP=g$KK!OS2MGSdD(cGWfFHswqbWjHyLYN|MP97CGl|^eLqGAg`3Lh7x6%txfi`0Clrz7+I5HIh9dcW5UV3V+507!hZ>9AaIQ*U;&l{R?Dv=7xRF2LR;qxT|I>wa@RIH{m0u%=^=9{G?B`|Hb0#!%M$UMa%*r(s5#XD*=(<fl$FPOWL}sYZs{3Qv%LTvCNv?potcv@txPk5&aour(2_KL(V+k|)MMXD4b|eF&NcmRfT{9DlGLWV&jy#Ha%@)OT`7kn1zVTRoPIbdJ;@iNhM}%v+EmhxHc9tmZFm$uVCtKqi1c;wxXq4bUwK6jWM#`r!M}jG$6wr(qOM5vPS^X!oDlI|mrr4B+vGn-{|s0tJs$#pdPv-Z@v^R&eaxLAc9d=_y$7n0t3zsY^H+dwPUGsX0%JfJ5kC2gnKof7Y=C;sqXvM4n3nhp*N{*o6MpKH-qy!R?7uf?0(KW8U83Fahk}T~0RH%fRJ(#m5eB{Cj(ma4W#h(Gg3kJN1OebX8Gw%-9q+9N_;u5mnXK4l<-Oc~{XJNgLw8htpeN8gT1%!R7;Onw$0jO$&bJ`@Ej>ns^b_U@+o()E7-HZZhSwhx*uEO=idYUcrOxQ{2_{_xAA<_2Kz4?Wj;7G#1enc*E<z8{-ffB^>>A7_xAF%2_uiNBQMknPBSTuorXCiY#U2=-391cDn{apP^`$sex|fntR3I?;rjGl#}_3#VcqPyM@K0@IZ$6j*(uatBNIxU7eTAcj&rrq>1i70id-jaPM>7zAWI<X!ym&*@1(<gG-6SB&tS18)PR@LzCB{%Ub?`-LMW*S=3l01PC}oBSK5acqDZsv6u(6^7MrTC~ynnzZHLD+)w(t=CvZ2vut8aDh~*iWRY;xwE%W{9L!uVK~*UVJ}kzFg0va+2|lY~GOB_j9*a2W-S07n*&1wQE`iyS?4!A`wUk6x-$UJMmkyM7gkG-x_-6?+9PQwj?Lh1zYGVvYodOCE)dOn`$}tq1r*{^)Ibp>?R4ha+s7rxe=o+nU2E>`opjzvz;s80<S?1@EoX2d&RiTbmd{k?a@A<|Uq2GH%T#9yD7vx1e`93Qr=g0thgyBjKVzvdF$J)XOxZQH9PqXwvpm)?L<i*ZGy;$CCjY^icM&S_f_v#=ORR)mCG&v^LXd&~qe-H)$6GLi%ZUt=axjWFeWZ=y%OfHJynY26AzAc&(Q8aj~#in;OTr>Dq(p@v^*eX{uu+HqQXKVr8a$eFN7ydOHoOsR&AnPc;QhQt_Kwu;jf((xSM_El^^MJSuIaL6zXViO*3tqsi<x0JWtyWXZ`F|DlJp9^0J^1#B3=X|U(IE{)eq{;(Zrt!ybRo%!7xY>psrg2~#7%L?OT*L)Vb=Fo?f4_^Rt{R{0Wx|L3VY4!xY~ms3Y{QxDAa*DM(X}pT2~W0KE3b`a^)q*yKbWJ>`LXT$jG68JLUDwU*RThCl3)Ag*IqXgL<xTIf-`MU2vFReN~uyT%&~<WWpg3I0q_VcyQ4~7Xvg`L+9!3E`jrE28|%nM$pJfVSuI+a7EM29c4AaZsmre=vRLo5ud?gAxf4I*>B`|Ag~b7e*tq7rT)eSKtNDMIJItz{8G*<>B3L8im+#jW%b)$>Uvs8SGnQ*`1Y{;C<=R@S~kn2htwv1UckGeeZ}F(<`pyGoS^2smZ-%;$vQkn5}Pb7UY<VbWkyjs<F|E3hlvqk{#G4$&uh-Dml~89zQ0HzC#@flPEv@VF2TQ|K=8_zo%DmJgq-$V_@K3J%D<w=i;l|XDhc1t_~jk+!nbFJS$Z7nAbeYX5S_}-LlvGm0Pd+}@hAUz5f=Tay{%=29;J0CmzCzOEG#0Y(<Yg+<_zsUA9UAN+8T`4HWMd?u_UX+u|aDQFo7)9WN0ifla1)mVPEN4^{82Ru<AHj&>#ZOt1Oo@oa}(%QCJ9f-H~E2c`7{Z-f6tPpm1OJVuH3vh8pH_1D@*>Z{f}A*!VveC&|!eAuu&WDQzhwcPlm_pdi86iD2a_RAv6z8M9KE2tbRR?06_*F=gNh*$fHzkfGVJby6~I>7gxyk9R78;(@-S{A{5n4?DeNC+a=&S!Pb!O3U6i^X}RR(lEh2X7hNv8B3#1Ia7^I))3fcjJ^R=(Sc<7bQkz`>cz%V2ypb0u}pbGDzI~AhqC0m2Z!^KtK(S^JLvbEUH6d3#csq*j@9`2lpv!JFtq@0v{mt|&c^%_a5fLUOao9`4n@w`dUxAL#sxq8ig2*d@7)JS(vq6-u~r(b^3>zK+D++R1m*?~hdsxhsbP}m9KF&?t1)C|vz{`Q0p*+Y+jf~3rj_t~h#PGgBM<r*N&vr95NHrLebldw?f6Nq8fm$WhQ6#Dy}cWh&3cbb=mw9MfyGRhQN1xk*#(4HeMq}~@jmq}*0dsRMg1p$3U049hvJ+ay}RvC&=Dzk61yaivqxLod2rmxQ@mIL*yasU(DDLG-5&)yCW-9I%yAZ>s-IVd9KF7lpmuLv3R9`E1Gz9injgQwC)Tj#&Q)RDjATMeg!r|hPW+WSVnAzY!QT4UTB;7{^^>b`taAB<NdP1+a*>;mlM7SD8z2`Ry_PHMuhBdYR}6X%#<|>ge{&BZA5u4b`B8Y@8I;-RloT_hQ7>!|%U;S8WKy8V;@FI)7RVpFx|vaPulT3brd6Rz)F)hI*;q)CIieEy%0?}3()`BDI;t1XnRB}9{H{gH3=ZEL@Or-mn9Dk0_koxg^2Z>|ccj|rUU9<S2(z()%q9K(u}!N2E78<#uWcG{tL@GH)DeZQbu>Bi;88H%pp02IRWjPWni+Sc0~F?}P83ABtdjYJ&p}G$J-?%{tM71vRkU|$vt~0G4HJ$t!Wizp$Wye#iaBO@fb>wu+dbSsM=nveH6>2q=4B~1=0WR7Po2d`J>!t&a0vbCN{?WX8E<{v=us{nRyMBM36iDm!a9RBf_ifeV(=hx90R(NyBFO~R||3WEVCB}{*Z=uDB1=ymV1_?l>H78yXbw?unGvf5qPu(105`XMUb&B^_ppYDfIiAvq@lyd02QzHJ@n-fnyvutB{8(HH#CML2BLzNOKkDf=h=*NLF!<iEBq%G&l3>Z#<tDm<IzU>aRAEvs?^Steb2=&1ci|cBVt(Tfez5-POi>Is_u%sr*!fDD@29#>AW>JDB3~Tz7}?Eqk+YRW;NGtH#aAHq`tgCZ)dE_yfCaFb`w634;=AoQqwBffQkYnAqrE2zn8j_UEd8v*~=rWUxG(z%Z6gT4mZrdo-E_V=<8*zZ8)nU3acNI?3rg`tj{_!?t-Yy7m&_`h*TzMLu(5($=fhTt2e+0u|qkM|XkxiMxzRM(s8mCy>S90F=d-wO|?s#aMZ5eZYJ2(2E`8SdMJNK|=|0!M64`E*_#lvggX;KKpWKsy`(CXNZmh{-^Wa-lf;qnwmEd|DG0OA{zkaOLoD5Mi2iUGsHBm2NJ0D+T&@<Ibq@S0ybOGpA8>l`V%rI=VPxnTjiLSy`5h?3GsDC4bXYSr^z4rYFpC!jmSgFz!SI^1@KmJWZG3<Ba<&rVlK$6ybp8a#zYo!hvGXu=Rj~YP!Ys4TAcI`52{B2iq~q07fI=oGBoW2QSy^uj00FiH}mWl)@Y@ZluyCBi$-~l+8L|3<|4$P8=wg<6d)_Ymu{H7SSAR1_+SM*y3dbsut#3=)lNNKrqgY-R;s~x0&SlPS6XRRO4hX0lK}@+Af7{pP&k)TVyna?i7g)vW6JjYr?yL1oyAel`)sAgUNY84B}DT9yd;6aG~_En)v}UGLM=Ky=cZ>T5gQsMcs}u!p1pBJlc)O|En`YybJh~l1iqSN)Fk0s{xM7}P&;RY(E?PWL!F2(Kf|vj5371mONlo#())CKs)%kgm8M_Fjr3TI)@$^PioAkq+egCTld6)I(3++|pR18VEczf@jF1bI*sk%p_u0EnOpx#2c&~jD0Euuls>7559|^$5=5g3`N$+SQpl3tKuef|l`vceg0y(k4#{duUllVCenMsL^Sx0?(0|jt8#f~ItYu2GT&JjNzcJdJzb(;(oZW*mU<+<6x`alBBK230X9&YYq8}#G2<cbef80e@I+__W>bi$5I%vVUhtkTR8!=gLD5MzGH`vcpVMXgtal}pxdg=9Hs@Khy+ggdx^7kiFv)TM`p*ziqci#Y&uI6v!#2qBs<;Fx$~tAKIhn@-St1``-sptmwtp=IdLPlZ~jo6TyNxKi}r=+Q%C9HO3(eQSuJ5`ADd%RD=bU<5FnucsYqDl01G-$@5v7)ieGVR|1XuOflit7l|JPn?NinYS+`NIR70BGMWeRAKfy>0=qR$3Y&&cnwh}r*38_UF7$m?tRO4OLEI@&?n$v^5k}EiS7sj-HefJqiXCoj^DRiQW0?*$!Xz7dDDImoi~)r4@mzkqUgH^l(jBokR@?Lz0W!VGJfq-3g_Q6w7YWL*`x-NnMM@FN)~=fBB8*&*O_N~8^X9nlBJQ3(w^#GX5O>ewVxhZo_vG~{_RD1{qBUs(YPULSFiepbJ8rF6{?;BE36An(_>mJqv^J1LDIguQMlIz&T@=)v}6GZ0*BUTYGPe}L1Y<74Oj~o$T2iTw}R3uO0>M}i;?ir<8Z{+xt0l`b{k);=OexOQ%{g%E1O4P{pseZeHs}lo(e>VsQoI|sU1&bJMrb0*MQX`t%+bY;#m>Ng4&Ez<NpPA!`nFvbKq!EL~M41r-@aZdta1Jhye(`{bAK4{gOCYGN?97u~{j;7Eqz~NtK;WDnxCgs%}IAd<$9B%s9X{4x1pJV0=LAqWBl4ZUL$9wwStN#nFnYgkq;kMf+^0pg<%{fU#T-_fAh#AEph`RNC2+(byZCXD!3K3>&&%(I|~dj3y(QmVG*p9n$}aR1LCeRP`r!lMtqw?a_B0(jhV&531>~z``Qg;rwLpPWS9*!7NvqFB84*e{0yloBv|WamK8j@hu{W)Fk0W@GYrw1PMFNh?&mB5<xw>1%SHH&8_iNjQxohtJ8*#Zy$P1ZY?C@vE12u+TjGu;KSa~T~bdgywKUT9^NQzWioaA?mn9ucsG8Qo+a^oc%nyVE%6{7KIyS;oh9$xQz~(^oKdStwNri1m3LZmz&7DOiG;t?ajLq5Yc=qBhTOvC4Y+XFlICtsk{9vtStcw1hSxaj%HkM6ZjYAnC>MyM4cU4km#Z7DD{N@&9cSJM+csD&R^2v|Nez6ENwmei`ROeYvkYPyN^O`cO|ON>KM`#J1j7M-t*p@1ddPjfD%x{Z?}iLto+omF8Z@4iE*B0=k}sNPXIf-IaE5rk^ijyU#=>Jn8Ysvrjze{!bB%@eWpEYu6kS>Jb5r#e;)qtZ@yi|?0wnOgv}cJc7>)O_`5QQ&WGM2_awUZ34D?Xdh_`J!0mK-!zvYrP^A=JIX2Mv|5BWrvo*bl!PQxFO*??f13uJKGe1bw9c<@3Y2Rhjg@g!k;ax%?>K<#e3ID7yU<HZ>;v1jop%gD}oLe}swr5Ui-ic?N;T64R;eNzoAbjIdI&<ZNM&TwVa>zmxuOyZAF%@L{RF;@~5AErklvWX+Hod|yK?SZRU>7u1H5hhO_^Rb6`q6olup`0K-*7PDSH-oa=<E~NBJ&rd=Q$F=~*Z(YU?9xhVol8hpqp@tbx0)G;=W~eX`@GCdA2)ILX48I*O7&%+q)=v;<R3cWELr^kC*sq<0<YIJ<TkK9(41*VM$w8H2@Rdf2r?&>BOt6i{j;fcg$hCvT{yqH7TkWUQH(0uP_>^?Ut}(_h8UNEW1~?ZVVgtq#dxs;j!$$4ZB9)AT!T6NRJ9}Ade9EJR)-cEvL>j6)DW5yiLHQjoIhZlM@r^IZepCE*qh^gsk6e()Nww=#XV_3T0N-LZ19&lEt?=CKkj@rm<B_9=?3#F=^p<9G%vs$WLnL2+K*75YSBdQY_v}=XBBT4KdOlflQKU>P}Do+xBY4+*ap3e9BeQ<2}E1}TG1H%3h<6o1>8u)*@HGgmfahw%*R$i%9%5iC=XS7*s6^}`A(5|0c3C^jT^|}t7U^%!OT^bnttEMkw~@C{~a1TJj5RrI^>)K9Z2M810Cpt%FUcB;ZK+T>Fo=-=;!41Lvn1{Yeh8Ajp>1eUuLFm?I?bdtpRxd!b=fKRYJAd1=@&~_|d`FS4v^~<1M~r3yaV`r?3xstUa3e_^Xj2=VxIZ`B<K!bUGM?K4%F1;5yXglYN<$dYjUP2yV#Ax+z~%*g5OIgy~GhL!fXBqSNvbp<m!~>~Vv2?V>9gqG$|tqs*!YM(%tsQjtSOtJq;Hk-e!V1HgTtvu}tcu)qF#cBmPL3Jjq>*nEil7d*<H5G~6%?%U^#CLGU=+8#!-O0jO$DH)x7(9FSoi1rD1NwaC@pmD<{+7ZYw6uD;2MPB2=)*IVcfgG3H+)O0U#p+!T8m+tv+aPoFs!<VpJ$juW28_xv!!*B`9v?ITfYjbIs0g&fY>)-}2K(HigA+xN=r}lu#I9SL!TxbPTLo=vPp2VWA9IWnep+t_{_)14<#{l>Ri=aLLvidr`U<m}Ij;Xne2kB6mpP`i?ZZLWoWPkZh=hRz`i&>wuTs=ai4AM(Llzq&=cLseF)6M+0p~phHPoT4a!^Nd?mY7J=uU>S@Q6f<EHdc3yJQTOe2g9VBjCIIHuvySkjyU@{kjKkZxp4zm0P<aT(?zRg@Md-s(T9l+<BE2PTfxzYLiwyJ=IzJk#wy}b9-|x;l2CDdmR3N2UvmCChs+%g8F>sEFyl<`?qiiM(=mZKvbO<6XYXTvw*+(WxSXFa>U9F^E?7271A2Bo?Q4QBtb+RCl{n31m?CPeQ^BE=X>VWszUD})K?MRTi(Y;c;w1e&EZh7{?bPS84S;_OSeral;V10ygZ!EnUIuu>CHPD6_aKHR6N#C+>Kz7vF{am!RTnE=)9Qjd56Tp4yRq`s(FyWov=#_n9zk?36Ga`i6X+tI#&yO$rNf+Z=25K$CvMN1uTjLLl2v{A3IjZLGlKC^j#;YD0w=1q19Y9)jw}p5W{5KDPjiUd1WIUPlK7KD`UW>8(^HI+Yw&SC8na8(1be(&lDh=;<;Z_ZlAfvl(CGhZWB1A@P6xBqSCye>%@e?u;Alerp$aI&cqmq6YsvPXLvz|UXHFgM~Q{J6>8e@>J;s(VLvQTkABe6B!D$;R4!cHzME~VbxcokjD;tpiQNPQ^EDQgPVlaq0{jn0P8K9P7()tNg)}p^=T|$gZzdDa#alb|mb+7>@x-kv``ve@+_iqDgcR#ssI1Z~dFYiwcow$TQ#v$W$!5Jh9?}kS16zJwuy{F~LawUK$h_b1nTl93_!~XQNzUkHiBlOyR@sm8`}J)nKlc4z_mvA><aWjPJ3Md(FjLId1weD;SM;qu?)`Eo2$L5A>3T{2&%590ZS10P6TIl+*TK{Uro8(tKiA7PjMWjD(aL2TX*G0*{E-t&eI6d9@yp5Jrc%s1Gd4uQXZ$z+bX;XHmtvI%P|4l;1;^BwZi^9;OEjhZ$NmLYrFf5pc~vy%%j_^mCelpW7R&CjHSXo}`2BbfS7D{uq`*wTO*hoLg8yhhGS-~TJsuJe#|DoY+*;?k=kiR_Rdf7m^z=cdZ<F9}0M5wT4h8mOnWFXYQgg%F3QFwhnfg&AIvZ#CueP;7e`1Y0XCd0+0_q<)3XwN~cwqAe=EjrX$Simd>l0Dc+YLjr`5-y(#?dWM)5r)YMkpDkuN*Np(g;crfh8;ka>8Buk+&8s%+-}LdNu<DTJi-5<Y8wTfyP4r$XTAWZbQ?Z_<k?)X_~UYX}haJ)n^iWI-3eo$gF!sxF=P7LKY`H1v-B-l6X_46sme`m2o7Y{)sMwXTKyX4X{lFs)`^B)f}^p>wg22C(gnW_N-?S1*Pk@qb#-QWz^ZcCC8nBC*+HVC^0=rKXLsbhy7@8fi!l(0#pP8M5ix^lA;v#-;3nL_3}%I6jURaR9HAd<12!PIobotf%k%<PfEAw+#@9j*|2Xg^!UXLlCtL(!MyiOi{ES-(PRq?N1?k}NN0Q-<A{9vt78k599i(2#y0~?hz?n9+R#BuyHZIsBJIKL>>X^qvZ!SP;!IbE97!Q18c`y+(b<ygAi-#0mgE+oZOkz_Dp!{x`4@rLv*+!z)`gCccUgxvO@@;CWz^%+6?@aH$8LGX4xLYf$kp8xYCywz21aRegw@SDeEw^{hkfY&I1Gu0&r_BeZdlS2k>U0}dZm_pA96rOwp$8rb`t8}K&vM%VE3zsVkp(%8p_b`P_^(0y;ymzratNc>?8?~R8KU3tu|OGyfhK;;Hn`d{9+XdD~3eD)d1K<ST&5?P41zW7=)UXHj+B1OVP!U9=A)n9E#vsNG|}xbyR#JXnjD??%z;Srb-HDZM2<gl_Y9W9@!QkFfvw9u}oX+skJW$IS)f(EV?=AMuQ8(vDxX*qMdo|ELQE?prEzpSF{2KAEhlAIid)F)$@b|+@gLvPvo#&{;IHvVTn;bLSm0=T-gG5=Cu>8P#U3qLRh`vVs}M`Y;sSY@i9X9Pjtx>TU8)|*Sktsj~@*5vRox6Y=bxk%Ut6-4i}8SDS@tL%6^8xQ%wpHf5;yyfH2EaqLEu#>WZ$#;U-*P>EWzj?!WY<&QExVRoaag2V~^tvKiC%7SYI;O=uIlXwv{qnb3IO4Ho+tQbs~)5NsMSlAqZN5b(e$$~>d+!Q6DfJ7m1$upk-4V@fe80#ZNF0HlezdRDWuKLt}Lh#a5?H01YMo~F%$>6D@c(&xQ34(nM;CmdQ3mwP|(q8vD|?>#}uALTZgaQ#?Yllnj&20#y;bGK-9NAr!`><S$ZWUDl2A%|)LS6bv=(t`GBxG+5fuXfL2irAbA1p`;$++h{_+JJyt#W@fGHXYaNwPRT5J2N|s-+f_u1PR8q42pomZB+7DtIz0(i(lRi^bZpjhENmhqJbNF1d)%di8U=9qfFNAais-<BKjqW<Sil^aS)jPRH&ZydE@+Zp{>WmawA)Ca=Xwu9IBG;!0R*!7}yii;Fe-oMUPafJEU)o*_aT9h^VAk)(JqNBdG+KnEW2l^&zyI+JRj1Zygo5LW3w{U*GoL?92Df@&CU9NBJuq(f3bY$_ymY`5z$~8|y}^EcK5E9kEf#%`Y7?9`<sVLmLgpmq-U=uS1MyNKPsu+?|f&Z+~eIAlwYbrE8D{qq!T76P?LNh<J|?4d{fYN#9RQf%EZrm~TFoA&Lsl8ue7r8<~z5I0Zcd+&CGv@%7c)JbEM^ML~s==$AWDa!t~l<)wadX<KKL;}ZUY^8rVKYws$r$>_}+Z>q9ZoUNA)$}^+!9y)ZZ%w@2g^?(=|^H_SlpW##jI#voXm)z*+xQA53lS6`#f3dkdteNbcZK59)%854Zh_4+daL7ob^EI_cZ#181a`%i65<V+f=mAK`;2%HBp%ded7o6)7qwzV>lpcGPN>$cl(H7@^ri2EFW{(fIOK2(18Mit*N7zRV#F&j{Q^0e(7{`-=T}|aa$ta0rPDGkH>Vr-RJF$*CG^W*&APF#El|BR|n}ejV=ik_JYsi#Ar_9}=Okq#aerSZAuN5flnPMy6a`O_<oHkGiy!Rw>=s>l^E1KS^@ltZOoF32E%<5NGjaeZcP+&`2;R?;VCT=W4W^!5j-Q~<8SbiwVlO;@#+2W70D@W}fD&r5J_Fu`XH@xG>yrxGU;N;ZamQg^L&{-6J;@d?Ue0Vq(OPZ?_|F!)WEl1cgbWiPAyiw?hh*Q_a(M!w*o3?lN*1~1k9oIIU5Eh^W<h`4u<(T=a=2TRPSwuhD4uHjO0rjZSSo-M?To0W9-5;%NLr41Vj=&dH84hovVHbS3h6}X>f4XJx$M?gZdB@`7aDe(0>;WDs5(ICuz#0wnjdXbVG0ljwPY*2jirDj|M%*CK4}OK1SAaa}u6VC{M*(B+#Z)&i$a)VkD&eLqBzRonlS0>TkvGLZPe~rFF6ayL*MWMl#F8g=AMC=AD??{qQNlh1QsK>MgUo@+hra?NBLl7CmN!i*>zjScF%^U4j|!w1kVZp|9JNiuR)g-x6-Zw64RWEzmztfA!W*GxU&}M^@jdMZs$#mt0Q!F$4H7!eVuj)^$|)tdAoO&`Vg`C$sr&vxxMd<nt>PvYy77^c<EBa0q)Fq(ZF$k*=PTrBsU}WWUIRs5fBA=>;Sv|WY4h<O7(@w%awdse?bL5pDU3G~y*aDP@ic2~E^tMCRxv-W=AOP7^}5T#E#k}nIUGOHIYDNo@81E2-1Q{rdl6SN<8in$5=4*<)y{Zw6nI3WW5+ZOwVD$VR-}!v2ZAYb;y-+xfa2{QM`k6=v_Q5>BNf>2oUAlebV$JA7JWup>aba-lMDmC_6Ul*gi3WXhxvC7cOl=FaX41=2MlDY%Teqej5rN~_vFkWXlNHfAD$K3`EZb=VU32rW^zSo0mj`qs7W6o0&e^me)hKXNj}E9kjK-*Hy??s%2rY9iMZaF^4axOIIJ~QP9ZMe?!+dm(NN;c_&Fzt`S2E1%(IZpS&H&vzQw{PTh|URW&cS!KDIib>{}%_4h;r9jiPH`Z_Kf81{Xcua*{ct9;5IP2P}0<rTe23oMTFTTeu3YQZ*aZAM^~K#UENbY#Ice#xLh38Tymm7->!~t+yfe%Di4HK0xQZx1}MQ0VOJX__6WtEOitqzw5;z!@`Insy4@xedQF!;Kyg2V3w3y+FpL`03dc8cVx0vW&lonI<H1PCWc%Hk=_3eTcdHAs%)KcxWxw(&+yN}gCp|TgMeTbU}blmzio3_3%pb^ymW&r4M1QGofVdN)uOgJUkZM)8n%9Vx61LX3u;th&-DibDy2GJ&ehf(($?bqQap<kUZin|pY%p9G|<#QB_933YKO(ghr*{Y{`K&}Mcz?d^LrPT%#3sDR2@orX_r1lk*FLP*nR4LGp;z^fhoNJ^@tTr4l;xbRZ5ksuXsQkTMkl6SPo6^Kk|~k3V!>{=ulH;gAcX&dGGykm3`Y|lh7d$;}x^Hi46|8%vhYSrw?MsrRwA^ZR2B~iXxVvNYH%t4=b(xvbBmYkyzj60N!>+U^cljBnf6VxBC(2F{Pyy1klD)Q`&K=jC&#yxacMoVr_zj{D6@{(K+ZB9b)jr8Y={#;G8%`U;!avwxy%{F6BPdg3OWH0x=}~DA8dTcJE<5()H|ayc-N2i=@)hEoS_bRfXO7DZ$Gd3J(c0$ANP!5R8XD<-V(v4%BgG#ZMGsNMtQ(;>)n$->m9PXYtXehUgDfX}Jmjk~qfK2WPK^tuj7sg!Ru#+I}W3Hz@KfzT~5A6U%jhe&w|<N2?J|$KmW1K&9((SxAm}>>2(7azjLew?Am4EI(l3>_u+{_s<nzTWu^?+m!pDIjp0`LTzC)#U!R06HH6$bSN+Yjs^T|MtZ0^9uj#-d9bNo4o#wIRMFc|HNK!4#*m@ZQ;7foi2cbV1!?g?$=81Tb72vIY)z<FM)|_g;8Yr`srZRvNr<Mu3XJ6Mm^1-l3Gc{K&Yz!2SGF#ex~g)i&_><CLTUQcGI##8X%+1tNL-aTks~s1?C+)q%wTI-^gfpbTdSI@Ls#r9y$?a(MX^#}qkW1TE;zVW2>7n`BRtBn+CSwrd`!r+*X`#h8fvZ^x_)QAVSh8E#9Uc7L(CR6Y$5^oPlP~tC&-H4E;zNbL_*FHTk51jl<`v7$%>sUax#yk@QDeuQInfJOgBMRN&aTP-moV~m@Z}P_yF}YiN{%59)Ub;FyW|zL<4P-3KI{WHzmV!mKRGr-(7R1xB?FK#>KR<u#xKk9!&&$#uE0y41`)Su?=8J`C^68AeEB?vR*n+KkMCG!zUcC$=oO|YjyDztF`O_ArA|(QG9pBYFQjBL&L!Iy)5PZGM$#S5VqMF*L8YGXi!ytUz9jcT*bX`W@BOun5p9dngjVc;DxX@qhG0z@Po80r20d6?ozTrfuNpbfS-D-(Aou3M(J*b^N4B-4$A+4IUm>|3l4l+`P5Z-z-zXvisO~~OS8Npbnqgn(z!2D(CN*+kyH*+FQQ65O9*b#ALEBs>270-Cpk)*|D=DHW}A*aNh&&S#bE#Bk<GTIB-Sp?6Mj)OdNZ|4!I8nXjXL>rs%Dl<cIHaGLRxbX%htx3AGlA87b%TQ-G(P~rJK%)b3_ps#L-HgF1-fn5G&+VKpO?I=NC)%J*)>zO1}h7>>1)<V<YweJ`VJTJN!3sbV7`Aoi#7ZQ%3N4z2$aN4}r2P`;vtTjLcN#PQ|2zCIZ(l@MFfvn}!$B#hd3o&o+@{o&2{7-yYw>qQpIpXqJxs)S0pDI3ISks-q!08_e3v0Bvc}lY=N)-&GX?&6x;4E_~v}xF1H^3Buo&$2PqrVzoe7cY;b#&PrvHMxT(mxdF$9n31F6;6;mnhRB7E=$_D21%~yXde9EGZ~bd`N1l6RzQ2^eBIkfe+A)ELd&)eEmpmFphU_qmBm={MSpw9?M)4{5V4@c(b>PMF*ShLcSYyAM_5bhrSzUv52f<Hm;Vzd{x~+Lv`ueV>K98<mYn-8j$6n+y97<3<(L2=7Q)K)MVoKx*gqL)OC27Bw+-Qqc#<6*>Qk5%t?D?;xFxz%~X}nOE-9*q}J9tyIR%(f3CPq4q&9P+za<x<PW4{9g!+Q*;a`wiUZBXRZkJ?1MTn3qZpwy`-oP=gJ-O@3E>4W&`_Nrg^I{TuS8Eb6!a-cyRFGCBO@&PbEfU#2x?aK>6{eIU^5ke)@wcz9}NnpQkq~J6XY0uk*>>031AN9aeX2mE;bnw$8&P%i-+k#FkGjT(`8n<`)ZHQc1JbS}}AUK-Kkkb-36vTNlL-<*x32V_R+KOR0(FzRjroWn^CTKzy+knp|Q&DYNDZ}&+Q|d?2x~6r8wNNPd?jkmVCP;d%fep$1o2rph`>?CZcvoY7@=sy`-8@V`lIWtLx@@TYrXvhQvap0MgEpBv9wgU_qqSpWr`Xvmvdy7=2fehCt^#WLNeL`rQ8&R5!V$}06%GIfyxJs^Clw_>u32FSoPbxh-oc>4?Zf~sq|PcKjJctncK)Vg#3=QWL>(F<;6P^GDK;l|iIl`Q!ns%R_Q>$yEvbWuO}s0*iQMb-WJky1jd!O3q{6B}Kv{Y>_|oVChqDn%mGSdFO_D_dbogeK%gA4#dr=GOl`PY7VBk^5#m_=~>k*`v0guFPB`o~^Rz#782V0}JNTn+sl-5r1V~^bdRh;x!cOD6nxD;Z@gHq|M_wgfl@J@guF^X2H-pa77g+#XA`P!~n`TugqBJw3{#;AH<lRrh{`%6X{W+!Snz%)b>^I%5;$7lX$LwDk{<=s|?A0IM}0YG|?lM4P0rY{7khjaT+u+$q+z#j_3c;$u<zZ0yG5pSaD#E&R#CWW$rBKQO1s8=uQ;~hxCgz?m=!keTxAf6!yhu3x6K~xVdhl5HppbfTV9nxEF*7Gl*df#Uk4Xz-LYk_x?*#c8Sfvi~lfNA%^5`bij@i1_rRea^Gti#xs&|9Xee4p;TOE~wbrM1S^Fo=DElJq2@g$0YjOjAhi{6o5w6-5^+&*is7oOdLfC;12FafdUpw_JGhYtri$kw8n_B>2~iYNLAs*lCIj<=ETBfR~}w4Bg&3)i{ikws33~VHpud|JG2v#wJh*>i)OH6u++i|Hvq&EC~4EhUnMrIrbm)zyZg1FHoqJ6y#j_bvOZP%#gSJj}X^MvM&C8lM9a_5&p(lx`opvUYGC`tI<16;V;H}-T{oZ?8}qLNej<BnhQE~W_qJ#uvWJY#;g(R_;F$*TVJUv#)_f|m9CtG^_pjWM=#|#@&J{FhGuInbLe+e)R%GXL0wA@d^u5V0*68MqM{oTP7gY;bgcYKCnC`b$i}4vSmc|ekl5B9KrlhfPvy5fD+r95f28yIWx%@Ez0-b{$;t`%N!*Fc->hGChkTz@H|dH4&ZwX!U4mE{-}(zcMyx*Rw-e(5Kqen|Fv9<1YASy?3!<DESjLFoJrcDH%}Y3a6|)CA3K6XYaUe!g5W2gKkOCr4vrzG~pk)H!tOBY;NVuK2=Obae^dbD3l9A8WFH`*q^3Ght;`Cx#{^MeZ5gPWBy=MiROxH-4lqWK7T{&lx2>^YFM0cl4^7H^Goh%BC1MmQ36v8-JNhyF5mIFEFH_$c<+iYe};GUhrS~-q!VKz^vK8xRvF&=kk)<%eZ*9{$huW64t7QJv4!~>uH7~Yku&$MP2J{7Ik=sdOG0w$qdn(_M&YzgLz%+smocOu~FH*LAMK)x*kFJUoh*1f<#V`$2C(u13tTvs04+D#_IOZS+(Q}<9LM)&vu;TjQh$$?+@u23lAHTJ>K2#tGpjyBoSP4|#co9=m&Dq&+B!WAx9ZZ6a)Ndc+Q(9SZ(-)_I=1^vG~a4r}q0#fwB6%-2f6A!_g5K0}wR6QyrvxxAzEsVj|Jwv@9pGd=16_@tk{%|B#&E?ixn95@v$Ge9Fqk%#X%~agshz~f*jJNB>=@1^Xp^*(sOR|wJOMPEpx#>kbr>WGhtI=yu+b8WqFDxU;)qW9#4BT>61((TW-5$Yub|cTfWF0|HR9Ei$klo797KrYrwUmr^JGEAAU!|Z&p)BNq4yJIGRm@hu=XbS^2;;{-nNY~*jO5^iC?zfLNXG<GPXa+$5osb{LwjYXX{5@Ckei1cO>Bp6)AeF-6tN&=!-!`dw+f2e78uDS!f4sX1K~ATAZ^%8RO7#BeloT>g>xF{4FPz6yYu}SWPBWAhe+%4|1`LRI{?r9r8i!$inf&)A3G8GOG0CKfcvr<NHyAWVEMTSt3qY$ua6Gjvl1m)3Mmu)Z0H9Gy@9YD-@927Jd2$&bMJ0?Z<hLbDMJ-8Q!G)5TMOYIK_l~@f0hN@JE~seE3eV)0nZMFRYnBMoK=T2%Vz3GP<Jj+Xu%k5Y}*jX<J=f!GAU#PPjOjLO8_&?%t=}&IaQv$4H6XH$!XfUc8Wbs1a6x?rEfDi=5xh24+%#w%gWJaeDYbhDdyO}#DMw0-jfwp3IGRTioKo}ssnYW!7f}bemv!kzSU~165SgfMX;hEAsEI~fM<*o1eGRRd|HpJe0u6}6d~r_f6UpQqf)$VLmCu|xV)Y-+1*BseG&-)8ls`yd1gJB1vRwR8xES-UlMheO2sA;*E-Y82xOgVwd0a*ki_hyW<$p@R>(m#bNfO2Mf>vr0~M+W+`uU5K*_10x56h(H=hp_4IW^jBCuNBPDDP$sL_zkyD~Q$Hw991_CRsdWsK2(We$_2%PG@|e{2vxU>z|q7@9Y%MAlpuN+`8^?2&w;JH4wxWXi<_#e+H>Jno$j=^-+IlkF?xvy(&Qk{(X4#1B5=!^7^~Dn#)6rlYjn<70uP5SgG#KXW%iX$~2@kUvz^90(nt^+U7a0n%vl2)jZNiwlLc=1&&j;VqUGDCvTk1L^K@vuDCeH<ZyJ5`su&l`&#E!EyL>39d~93kiKPdvs|Wekv+x)nb{2`V$MLL^uRu9bhwDvy=uU)|@@V^rhGscU9Wi_TcepPE&r%kDyzEC3v(0(GWs6QOQ`o>vs4{$&pu<+W_w~NW)7?#$78)&4AlzP>7Q>)a}i09^XHQgKNk~OJkh>Qi$OTMkZ|Qlk0MFqh11wIDp-voUE|RN@o4({qmCrG6ao1W10S-`I`M^l{DaqFoU3VXF6C%(qPDd*FbT^j;@lo(s;h>6x6540;fWc7LIjB<`0ep8aKbj(=)S1S*0D%$``UtSc>L2(v>cVh{aWL%66D#ZFP(~e^;AlHFOFX3FU=?oVkZSvgL<eW7xBITe-J4+CE<Nd2LtfH@eCpYXF+<lbIzfCyf^rQSbc~1G!UXw<*?8Fnx(~U}rXIe##G>5d-5pgE%v7JRlo=3UPWcdBi6<kzpvC5aEe~%@23E%oWypAcZXBzexD6U<W_Q#?%=8Bj)=a=70rzjik-bz#?@aPw9}qk-kRiAnU0GMmHr{ehP^#;bQ`JRMUeSQK%#S#|oHXxdtNp2DJ3m3!Wz%tgK^SzcMkTs-3(Rp8XJH(F}#|8kA!{Ze}_ev_fik1TbE{)g`8QP=fAB@B=>9@9>nEH8f}IsXUQmjIQ%qXInTGm}e~Dw2u>S_5EMp+b9*r6@285!US)lp>Y_z;U#m044(y18ac97i&P<u+w(S$Ju;`NH6h2<^}uR>+D&c}1)>J08Yi!ZtaVYaV&7xd51FfF#ue+!k-?EJO2z3$s8tEtYyIufxxVxfwllUj@8v*-l2@I-m1R}SDjBDYVT*n75uggaF&%zve9`!y5_4}epEkV?lv|8hvUgCGh7o+?x~@~IF|~OYw+J9@MM64_n+{&x9S@38GG};k^3fm>g{o|c%}LGmS3go@z+AWnN2vDXAfmw&z$CCCdsvEg(S+pX>bHZVOWF4`c@ve?o2{<+T2fq-xVur`e-Z9_%d42`uB?D#HDMxG+j6yWami4k6LaJmrV;T_2&bwHD=bb{T>*!JcaQu7#p**qBJj90J+kM7$XzV!k|;Pq-xwRjmExpL=#cS|54X^aWEa<+o^zfbhyv-ShsJav^9?vyU@5%r{$LBH!B)nf_=C-hRdgu+w4@iyT)sQ~5JX+kqPH~0L!6qSx+dZwT(e85H8ka%cYO<I=}H`XKV58avf)fC`XN}vnNkxcXaYbv;@jv64t=k=0>=X2)?f%v{Ync+Pu_j6-4FI`M^W5qbD*8a9U7a?BN%FCxIe;+47K0T^nv3UI}yaaSYA_E9dpC?vc`D%s0RQIFFndAA@e9(T>VG|^5w7d(=K4C!#Zic^=?$-qAbBoHrmiY=Jy-CFjCJ0d!<CG0Jf(V3?U=ZiTEyU7N6GK8b!$`*xdRsLnsP{Tv$3~sAP)@zudY3kU&{3w_aUyG-Rpe*4@={Umz~$YkD((PEtY-@HBl@G)|D_kTctpvgdp|Ayz|D0F!wX@xsVb>`x4J=e}r`wZoCicC`pb60u}Q9tYBXYF71+)sJuam7O05%_BPVic}Nt!Dpk3)skE)xr!6DGWs@r#zKFw$Y%lGo<s;2@oh||!FB9{mGF)6<E$|lt+!z+bFz)aHJBQ!XLIc6z$|Z23Bt(}V>z(#w)|I;S#fj%l^p>vku~vdR>aX{o9GH$F&6nTtHdZ+!fZ?y<Jxj!)KfNiBOUbIElF+Z&EQ2cIj33XiC~V#TNvxX5~FRp99{c4c`@B$^00xL@mo`P$Vx_^VzzbWe?I$ySGhb>@V2Wq_Gs@l-N}JW%mi#t%XB7DV^JBuk>s*T{CnzWuW{y;RBw~85x;j?EkRjB1~cF|d5sghA3uXiJ;Q=Dsqi!kHIaw`x*X0RXc~To;_fN`LEUWA3jwGwh;v^F!D~xM&2cKeI{xNxpAJa<v(Z1xSof}Nj-YJ1c)AYCzOAAN9ia?8R_6|v^kYbqOoo2KgWwspJzg^MGNHnZMzMf~0d$op@80yvq8N?|`}Knu>iPQHKlR9GaC~FLhoD+fS{mE}wnW2@#5IZvFq>X_;mQIK{eHPErgkZ-X?kZAzdRgE6qk{N?yGZyXFXnoJyc1_4}Ot)h}>)lv?Ta!MApW2$Xn%2Zvf3_JB}Q^yo<nna|sbzC8POuycqw}L5|eBy4g;LD!j4Qp)ENs&uZ^zF~AdkrqjDVhpGsxqw`mle=qb)3S-8#O21y|#II0}LbN_FIB!FNFkKo@Y&n>NlwOW!ybS;=e=cCJCgqQWn&E*9gB><cWw<*H<GM7Y;M^RtxV<ng)dFWGQ-I=?cg1@`sS)gni~@ifi;Gpy4g;JmX(c@Tea6J-TWFe+Q+p`I*a<Yps#`5~gXfyWhSG9BW#%RlL?m2OWU&+PWr=Xcy(2yRXYOh+6KS*mC#o@7aE(zdU6zl8s@VuI8vrNryO?N_->lh>Rk3~6f`RwoG#z~6aON!Hd2W)c6hp;<j>J4epddx201<~lo%z8>x2RppA8q!}{Il~hO1lQc<~a*wMkkD20Y23kKT_@_&2IShXe0gljlC{?I<~UqwkG#|d9&5X4t=EMyMFvc!lQe6{fN{)SAe2MXjlb>hs}qZWkf#sF=~DqlOMJ_YqH{Bik3mazA}(a9Iayi$GApKCMr8TeU10SRdfSKXy!%E#HH5!qgfND&IQVuQi58fK=N%&4S2|pW%&4;<#YXLWcqMPFvtXTXiLwwFt2D&r`+OKn%SuC#l!~*=($DW)JPS)JaS|T6M)xAynWLF@F|p;A~p+vD@z-f)5SxEwN<NI;${1@ON&Wk!;}JFg0G5p_X_-d&KBWT5~*@OQ=`}n26Y)<au&d{D)a$99pm%1j<J9R{jjsBYMlv!TGPf>GivZfXvu}0;zm)g^U2IfH4$w2Y)qxtI#~!HDR1wyg__&A$I%UC5dgGtBcckehZ@Pia!FJ)=*%=^Tto?KOu7pfqD=Hhl(pQ_Bptz<mo^?IRdDt8m=_j~x+7FViCu%}rs7=#46QOr;1bky;;%!jZ{fy{RNK5Qss(_r7*Yvr@wQn=q3{(HK^QjZN;2G^p+zRjd%2-diG*s4x`Cgv1cMNd`VWYPsb^}1V;#t;k*FS*k1TN5Cs>7FZVV>(krHp#p&`v%pVQ$dgv#zSiOWQ$ktz3SbY?U}$eC!??CE^-E1<E3<{Jh#uQJ_iYf=P`{g*Rk(qp^_kL(IFLPZrtTQusa*Cn{=c?mAo#$aja<YdAbS~|kBK={g=7A2W;FPc_(C8mv*-5A7A_?d=SdN@H9Lr>Nq9$A1td4qUV6WQ?Qejml)G!G$4c+`31+T*(0>qkqvz9~Po`s;HrE6f7LF-<8hg*?jpp1W~M+D*c_u1e+LLda2QvA~(C<eEIss%y_dN^m)U22Uu8d{K$8aIth9+PI@P^{{zTimC8IlStOPvE%PhP&(OSU42i+>Zn;&kK$4JV)3ANVJE7`N&(bFeAZ2$S~_Wq6oJ0ZjH-dK`bm2yP{@2gx~wB|P=Rcz{U)e!O&l%I`)HM=9Rk36{1pPWFfFKpV{{m+@NiTB6-sL=AOLU)VZpk^(h+s{?d^9snjvbcQjlnK>XWB~u=qrt#00lWjX@|;rp|1QN1x&q`;JUbvl%s19oAj8$;R!0biI(-DHk!-s-8kwUNoEq6SQKWu<wJ7e5Px}-b4SYIOK<56pLUPmLV9DhS0{II#iXGS^rFj-wL?x-?ku&du^?XjT5a(Z?p)LVq?WcHqw-T2l;rbqj(d6QkN&lKzK^04X?FYGAjH}xIFc!?9El6Jw?b6$fJOP&8+u6G$HKAa+V@1m-GFW+Z+>)T7c*=<a<C~s<<*)->Y*v*^v52d)4f@3N<&D%$Z4nTI<ZRf<@=VW-w{dpmsx^KWCgVVAkqCdygEB*(iQSsy%}IE#<;RLVn&lzfJ3(IA_C`1IMkuCtD=?IH*)W;oLPj;6o`DK9O1nPa4|srR}>DIGlrCPFDw~Jyu5%m?&UP1)j5E3kGg0vG?m&b=dTARqLdd1Kl4E8b$C7Q|SorHx{})`Bnf1(z(qR2Zfod5x^YP7d+F<zFHug5Dkg>^-Z+tw;$+lF@jU8Yy$4gGG5PDbmR%ygH|9df8sfm`w+!^ftK7&rD4$L|6y<!RVvf7hV*Nw2CSl6L!Gh_;JHik7{zuiLm!0ccy{XoLSo{wZxk;c5;+sh_HhJ#9}%rVB>c|!`Hqyn%-il%Pu`6DY_PVRw++iV--^)+<s&jiN$c@q;WXZ*l1lbs+12W0w%3qxpFrtb*!iF~ZE>tm0<5fNEOQOI=oHSUzcaoG`{JYaQGu{5$7rx7*Ez4`!;@it8G*!bqunMJ%sP0*GPQto^8sCcTHiUUIU701|FUWQG&%$%31&HK(c7tR69sBf1&HoIoxEN^kU)49>tNKb!pXdxsLy0n<X_0a#<by1_pj)Wt0AnpZ5jE+mr%|~CYMLxj!B>VBc84U3mopOcXFql+n$y<dY)Yzy*I$VqHeWy)9Uu4Q86fyBnAzVRVz-mhT2Gmkvd+<aNhFvQFVI&?|3PtAT6h&5;sZ%3UZjKaiQ5*W4*2LLeuS0<5z(xp<7l50=+Vmk*R1gC}IwiZ6A))h^17#K$V)SG<{7zKk33<5nb#L#?ZSY^k4^n*g%ay<G{3eI(ZhE4)O-%N9&dd*{LK=spf9kxele8g$P;9e%%Eb!(Qw-GyqB6Q}!h%Ui?CYj4=>$QI%W3m`@+lLbDCG#lFsj`lCiIF^1VUsd6j2Ls#SHiXD*M08Q6B(UI7X`{ZSCgmZa?r~zn~OuCXkh2E^x%d-N=?|AYSFbqT4%pg83P^Bmk7?(IZban`GMnz}q&Ii5rzheW^G5sW#<a8`SfLTrZ-{LKB!Kc95|DRMvCxQtPhc%QpcrfoKMspyWTqbS)YnU`JX3PYw6i7>eSs(xbDtLx409ftio25Gp!aU9)NwzE!!I+{j2syS1NQz6?;>uv=@BBbjW=FcymJ#<tzbmj2s99~zAvK#g`zij|elNG*nL(CsaXZs}-)<L_1mNwYcwhIP#(v3#v+ZpWIl|li%3sLdM{5xwXtEJaSJg^J!SqeKMp{YDPwG00BGJ6y8mk_dxSW(X@+HF)pY3UQ{;)U?_QVh`vFY2w!8*9i3*%kh2_>B)ng)w#2k%0t`IkfaQy1c}Oz|s!R1VveC*>#J%Jyhgv;iF&Rz1psTkfJUQ<=J3kSGltdFKXZc$4zOiDj>Pn=xfIG_kmrfr-h0VJ<w(_g4MzYlu0o5ikfVXc~Jc(j0a2^@o`Oi7YnrDvqbw7HRUl3j}{ex@NxnW`#tCZ3nm*I4AKIVSt#HMQdhiDju|k04H%McWF6_gv10!5yhdT1O`Es#9sq&^vIx!b+}pP%x(?X;&33At4r_3{W~`XSgW?177D-nKUJ_!<-@|eY`(p1$x(LvVhf@P1DjDxA%@$s5-+>Lj$8&?RyR@h017(7Aj3qr?~cpieo~Zk*2q#8vz|J<nB+05r%Gl7*;`k^b?4n>l@oAH>$R)dWqBZ6EL1|y@sFWD9|QS}Znv)}@{P+U<5D`fG&;~^+oWd(LC`extvrbwRYYC^3Uh`o@BMznlm61^iJg*aY4}rED30Jv-$i5OdeG=N?eTRDFp(*+z{qd8NF}yh(C+#5|AY#HGO|!1+ODR&$Hl2>irK{U8Pw8;r=5us)g*uB7tZu{0Kqem0ZL7B>nUCxjL5%zm@GLym;;({s{qOtQ@%TAsc&iM>ZsGF>*Yj7`x<^{l^Ms2CA1;=_VL?2kfds}5Rx9ky**StX!b$`T`s|efGjx=Oy*ai*$$hKpd9mtw3Ptn`lc&Tk2)|jGc&zn{{m7_P>}SXUPnFQ2gz(9`+i+YnNmtA(#oA}>sM6$1Wk|tp8%r()un%Wi?eu@(EHbR-ERYSzZMKk2I5V-ZHhcI7`ZX)2&AOV(x*iXla(eNNR`676mLsuRtEcFlb~(_hDnS~S{Pwu5PiT8ZC}RS^!2&;F>3!iX6O4f#$|2$(aKS4N80{1ht&4EKYibo{^z#K*KZPAXlQi_O4LP7ch=~t>b^1Ni@dneoxb;TSN?qg37xh#Eu@1{^3p;I7)eoJIdUXP(J#av#`YST8r5`9n(9Gl@qMbBl<eXp2Xc_8b63~YTf{Q|N{$Q!|1ap7l(F`Fw8?!uF0N#<uH0O_5C{{+gL_ElAaR%pGdT=<2swV1#KxYgM5;HLTV~Tq$Y2V|-{6$d&Hvf)HiNb3civ7^=OUZCO+T%JF;`11e0Lm?ScN1&0*o+;!O8_q?XE+LdJdmBs7N_%zW>w4bHx;_^iP<`K*ufcsdr2|ljl0XLLkDpxYBJPq#vg|Q5L0v&#wfKPNEtHlO0SR>#;dNgsLw}5a`P-5YQ;UpxO66Wh}Bdt6>n+SXOE{EW^24x~xfK<x(t;ba67nQE4MJ@=$gu7iKFurjiAjYKxoOLsrv_1mY+S$5lRJOjWnzlh-s|mb2!|Mp%J?Gy@(vym)0_1^;aXB6m$B1}2SWZ@zYuy2*$LiQbC~rYt7L!YtG9HA*033+5Vb6~9}>L#|lIR6_#Ssq6eJB<#0YQ|Yk;K7>?zs;+D8=dQK4*}9#Py%GtWfZyfU^PdN+F#WsF9^2buHWQXh<?`NHES6RlHKJ_E<DlzBk^1pu4B&}{CvqFPjowdPzkY^p*P+9XK8A~|qiUnLNo&Jk5F`{5422SrNSww%3<C8705zg}gnjUGFPF2<BM+vGb7KfQ!g|!V2GgjnIDY|Y7qZ|S0}s7Oc-<Ov3J_3G<VXq4YXp6_7a??^BHRdWLv`cgg+8SF%?F}e8~+T%8;ORxOihT$$@%&{t`%&=at#vILA18TaFh`womxG|nQ+<Y<zP;pq17)2S8iL$IbhEdnosC}1;eN<3O@u+WF`Qp3W1wx_k5!JFHv%$(Y|hgL6_!;JR?2cvZ7NqW@aS|OGNqhwFwt45m4WO8E|p3zv$5?@6nJR`a1YlzK;acxes}b(O+azpW1Y=5N#SZ%q6}a8@`*i#CGw+6yd<xCc52wbLqQYF$lvV*tM3|g%V387k%++oloBy1!2n5orjYtd!`Y3zlxf>)C6L`zy?mG;_!^2STn=FS@vpa50@z_v0D!45PbO=wp@%{iO?d;^Sm|+uTDN&pU2Gh{1Z+KltviqFiAcN{4Q4Jztlk7i5IIvGedMFDW9NU`;4H50?pk);9-L)R@<y2{`WVog<E1%e98YUdb_`_OI<e+T{5e1kT}j+UJUA-#|}U2;bWkQchUSzu%w$e1cIx1x&xBMm;XmXjw;Nb!l6|}nR7Y>LmjOkeoU|LW+WPZ5q{@v=bt?{HMV+f_%c}2v@3qSekhg>XL$|hOfnc(DS=}i3DM+q^FC+|99z+*ek<&PE_Hp&c&*aNuK(Hf^)DG4I;slIfm6B0hKAjRl~|`8x(%=)WqsD-|FLd#1tjj<!#z7p1Sm8Yv}|ClS7R7BGuLdhn6chv-s}Z6wRGGKDjaKPRIz4!H5<Z~4(V@U-lq~XSDlz>KDjF+TAR2zYoUfy-LdBba$w~L_rK^Rl2ZcoMK78@RMN{;virxDsL+l<o9Uz<f6a)wWo0~uYepXv(s457CR9|twMo!G4f@CQC8VgZ46Fdh+ufR1VLxjTWIuHC{Q9(rFWlh}pUAd+w^F+R6tTRpjZ6Z#h2Qaz7-L`sS|wKGa$8@a#JZqe|CT{9`}$Tvl3Hz<#-W^wU6-(rleJ6wFZ2$+B6UycWp1UnSO>Z-VK&*#tE$>iQ7pVQbc(e7i-4!Iw^MhA;v>1kTvz<qFGFtGWtr%w(mm-sG57edtlxNDFFzfFg_Y%zSKx-Ff$+8%P=^EYdh;y!O)^|_zlB(e`s?SM9p3c|Tqh#rWU*M15#M{_O5d9&bGE0~cl&!uQxI4MP+rgtI1gCT<8lA%;&sQgmUZ4=fn`U+hfAk&XM6>`JQ&3(yi}K|*y8K?pRJ+cWZ$7@n1Wd0)sZd%W{oLajh7LTs*P;H#+&y{a}?hPIj#94PS9ZwZDm{VG~hUW$CqxiVXQ-*=aC0@adhm(*btF%|8te+=d+{9)l4VUty$$<;css%Z{erdx+jdwks;Z8QI3sRrW9iDcM_{8UxgJsp~j{?iE$QVVjn}5*?ly6IrLkkzOoBr6-LCv0bTEf**l+1^&vh`ULdqU8u(!wCw|B}KFBm<rh9IHP0b!+26vrY!8%&6O`I1^7Ys0uwsls>&D{eB^W;j8_CNJ{=xvN#l3GIl{pSM4FRk}YPxu@^OS{%6>8lLRUH7BCP2oON3Uu95KwGsof^hex8vhar8^1b=@3;kREyawC$5^#w2(-^{8hh;hXt7e}Zsc9DwOMEutWDw0+T7t0`<Y`Zuk)f<(qBjjDm2g<(WjEsA$VRE)pStsP5>VqVw?Ee22p;1HLIm-rCkXYW7WNH8?Is!yF>tq;YAI&U@kUhsFA$)gD7UZYvbcG-^g*4xhrHavX^AVkf<l*eKW`Zy7-wsC_WTqxqe&zbejx09QEe9^0WqkXgUIJ0M{f-`q-2Ab7w0ZV_tO3cL1B5U*s7LkH>A5wl1;ilUKgNy$C@hI!>;f(}@&lAqQtpok&p;+3coxDL&1OHVB!jm7RU9?q6mW-s45aInB6OC4D$w1>p+v{xnIyn0`)?X3ZD;^rHu%e%jjbAi5#$;<nqOhP8cB@<2;}iy1lDXpGh3&<lXEYmAXA?aIPHo>k!bd9kP<gF$u#reC@?Ek+81wQPJa%_5*ZHDTVT+Y;Q%e?On#=v9aFFBiPgRo;wsSs4bVUafERR#5wZxWrDG580JYu2lm5-xHpnOVH2MgkS>n!?e7=-TB}o&6PeAnHGBE7lm7m7uFf*N6mP48cAz+IltJTQadc+F6l-l$Ygv_^_>Yrv>g9{MI+na`<){eu_-*vZDj_c!SFkFt4nH-jZgo^EZ{SFwjmbg$t2`d2<&7y!lx9jxlubyAjhSF;n2L_Dd!!M&eHgH;A=N=kOEDzbg-woE@+0g5KeD}c$3myvl3ZnQ)T*Zm%+U+18z34)b|*<GUE#tj`TCO*J8FYVehRh^;ablFwmkrPso23iJI(+r6!U)jV_*&k*BRTi<)QKtw!i1{jQvCM?2vx1kg~b!mnVxZ6&q@zc~t&kTq!{RE`68p|q=rp(3Gf!W2C3P!le9P<NHRY!3sCQc6^kSK4-|4PRSO*EZUus&iSZHdIiNJ`;Cc9R{8?pNDdnWjc5dqhSv)8?lM14Ur*~9Q4UE>n)1h!Z~*#;$}9S^srrA)(1PJ0G@Ah(<M8FZv<v{sz@#e7g>w1KK`>x@VKsr%*%m2<d4JALaF|q%zA-dfUD;6mA|2(S$w44lkXp_&I<SNRw!&+nwAoKA?kpah{#|)%B&#ThluDHPQcW1{0T>@|A3bxN4H!0?TW4Rd>{HZ2w4ufsV(pbNHX96ye@?%nBwu8NY(~DpaZytMwRvud_$kn0BmtEx>3sHV4?YIK|03)N9EuW$ypV)%!ij4{Zrt0(eJ}-TWj(TN#unBH$)8Rqb>5&I@5gUcNQo_$(aMoC6(i>(wI+90WHd%CRA8NOeXd4vEQCB8ws)1Ha}8q?)xrV^6qxJ4}gK1fIRRNJ2m(X6AO^LkdqYWicxR<1Z*S3)t566&p{-TL+~l~ba;nWw+7>G_S$D3(^CxX%D6xcegqQX9D%$<DS}KZR1vu$jX_vk8C3q-3(Lm*T}N%_dqt#WQw5Wcp%e^%K6Tf%^b*9<->65miXJ}dRc31__x<&tz!#jLvX5^h6<gk>NFE8+ltzrbsTp}Xov90Mc&Pmpa@x*4$YDeeZ$xow38yh>+pCs_5BIKvcm-jo9)``mr$)I?r>_0%WYI_=m%624h)CfDHSzmw#*C_l0!?TG)0w(CE;E&r&E&0Hv8TacNXvGI4$pakHsP4VxSq5aq>P!7RC44(3D9$wu;=*PC~HmF6P?C(e>elw>p-2h&@w<Sh}Z>@1h^_~Jjq>9I!YKcYaMV4p*msn*vGOUCC|_8vjj|B#FU6DU4Q*H(827e#~+h>6ivY*DSgUsT{09U%&cQK&5<`8T_7e+)U7FRTh=GQcH5#Chl_IZ)g>AoCHt`g{@|R;7F>9ZF1Cs!86p0Vdon*tS8jufFEXHem|&JZ(?v@D#&xQd7`7YFJ3bK!HRm0Bjh2w&g0mO{`E`XX%FtFpCj`gp5TP@i!Ah2xm)X{`gVe6PDRfC^FMBXy4`J{hBsy=LZIwd@MAzPff`dQ-#gy>mQLY6=4u{5j`+vm#oZT8lJbX?@G+wxndK;&B4I^2e*91BtvxvF@BoT@%#AhqLQ{Q`dJ7y{K>)8$rqwDV7=p=5XTPz)CJB)%pJgtC^Ew^WG#BPg#Q*`hOBA}wj&fO`4CZ0P*hZGCY=_WdH*}(7w_D)9$FImfQHqB9l5PzV-WHGc&Jhg%xH)-|<xn-O#XfU^iyAVi0lJjlv4(liWp<(T$(Y3d6ljczNsO|=oOW3N;JyGPw>F7OCRlG45qxe8wGndsoUvbzo8z-q8W#yGt-mKwVCV~u8TpNYOCLom;%DK>8!mZ1stm=6Y{o;}6zT^cKP&8SNE$K&4uqr=u<pF0ns1X1`K=H(%;b>s2U+ZE;aEzc)zs!~dX=xX!OQ1*eZf2k4u#*mt0c2)ac`3QRhL*zFK33uu2xygGj!*5A&@aJnocGN9agr1bujJ*YLgoW7w80)XFOHo@&csT%C`?@51;$Z)1d^n&E0RCTim2)bVI-ib;sq~88j9B1U1-~V4(9?uKEJ7RTZ8EO9cJ0ht?5(avWF)o3m2O|)nj!M=#bcusmhg@<z|JLcS3Mt$DEB1(XD35J#oXjQOEWSGzqmqPeX`Vs6@|~HhbD7Qx>6=Ah@5vNWy@A-Lc$zG7l#gwgJ59V>?EBwxcE!9KYg_^_=<^KQ&<%b-{aV*!XnT&x&cA8I+)0h9=g|=sHcH9(G9#bl)}on388D7_Vzo??P-=d#|e9C!cLoRSLw2Zoy2q&5TU6SPI+n89tyKYR`1I?}pl#a(;r*i05x`j}@j#kL}BV1e)>wi{`1mIBupxR8rKAZEI;Vuh`?21>E&<{&qSbpKM5S^7-bNF0kD2kV@tmj3oLU2^~nM-3EUDeE@oQ1s=qx+!`(riM}tv;m5b+K(z(eL1;kWkhz-T__RKHk*OAAWh+ZNu3W#q27lT>xo6%b0D})XZpyM`0>}X0QG;EJXk%Vd@s6uITk?><?7Oe%T6q%tvqM-|UQwQzK#F%-wvLR22ty?_p+N<+3t$FcxB~MF_%p5zxE43uHv4JPxi+O8#g7&^mXlTD>!h;SSg*0|L<pPQekQSJ5UI&F`GrQYi}1$#8UqyPZ_1TcN0-(}o#EyX`(C}(z{0+nEiJZFCxA1V0<@;VS@OL75V5X(Pd-)1F(p*DE;S1#PI3`*a(_wCDKw^eP#9|T-oTxmTttnh@a^3-o_L>g^9_`Uk{`p*bAon-L@U~SxSoA}6%wwpFcCbxGtz+0Vip4u0L?lwwV$=_ML3t!rjs`OE-Li0<n<+!P2RM<CbR;`kL{wzW2vTZUy%^{NMFSo0kK5(d0HSO!a8b>Itm`>_ug=rj<UsLF^v$$VSO;ija+wTA^!Q)BjA19M)?_k7~<@ok3Ju^_A=8>XFMUcKAd6|uEv*JQ7;OXi-<KYKauQfKZH?J7lFM!iVn8+LGQeC+F(}}!3TryJQl5ZuJ)D1NY*1)pSP9ZLc50s)uvtDKM?&;BKSnMgXLxt6_}G|Cb(E8_VP|lzkEPT5HbM^@*jpZ-D(WFWQRD;TD`wU-ku>pHqV!_b7ODIntaCZkD4}F&$5EB9<(3^4R`nj!s{BcIHFDwi@=5KnG_=`;_|#J$X;Oju}Xb+cW%Mp8>^?!xwjZDDD~tO9WqF2BBUjC!zHL57f;V`-{7fqq|2S#Mk<O>)TZ)5D%S;0%<CqpBA7pZ10<RPy6lW6Iv|ZG9RN@QoeB>PAPfz#Ppzy}D^#Ekc93kZ(RzLL^mX^2z4taZx<w|LQc5XO%N_Zi3<3cXU=^BY0%HPY0?X}A8JBfe|JgbufN?VD(qHty8h89E0U_O`cExgK%$jMIi7q|EP9~t+^*_LYfdeJ6IrlD{?^wh^*;i}0lCN^cFrzlZzl|lMT>noZW)#cym_JB;dDB~y<6&U-P&(#Um0WAk)Xofjb+cX?o7c0GNmdfYLp44|HTK-0-LZ>ES<VZq8ihjXJ?r?!(d{eFo~q1<Wy1#577b;Nr9~riYEt{uYz#-LOx7Q)sre*qr*}YA(I9w$Nscz^WKT5+-`qaqn%?p?rYdl!0MHrjY)8kK-*k;Fd)I4ujoD)H%nfzz#(1Cs+-CNm0Z!-PCN9=T(|jx^FH->jCg_)f67+78UJc<M>s+R*9*n({>MtwHXwS+&=5U=9C>LFlKHbT{%9eVx^61csffD7wp)Q~WV>RHs&23zbSts+w>z~<6cjks49BQ-F$CiH?GJ>$nUl(4^#RLoFrcpqYQl6>m#w5k#DV6boacMHt1><8Ohs(;iI1yl6oQx05xF81P+3GJLP2wnhce0H-y4UFBxw&myI-vP@fjH1Opc#!@I|_o|oMt|UChwWH@rT?Ff(8Ne*GV_`-0(8QX8JxjQ2Wg}Q0rSR)rJD%fGh~58l|l$Ali8Iz?V{w8$JUyG+Z?__!Zq{sBb5u!$S8iW94NhG10Bz<JHLz@|xQ<QAtd=mnxTYDM!e&y_I_6o=LSfm4^xzSoML$gB_1$7Hme@mn}9siJO7}CG8?{oOH4SQgBclFK*D+CnvF4M6z9ET(CY=&~~d?6Z<pdz@k_{{!D$Wt*(!1gP`UEPkTss5D~l8;`Z*ljAkcIT;hd>>PFQ!5f6*14x9^(Y5K{w15VfbJ#~eiK+0Ha{^U|iwrZ7CDU;N3d0byMTU+EN6U~&O2fh4eWc7?X3oT-^L3p2I+;ST~T>cKr(~m|GKg(_2M9a!Y(x<MS$rx&eca^XHKIB-1_;YO?a++#BtkKM=S>ZXb+;a5p?45k0k1;>%%}_4CWpA4<zvgEn=-kWN+^asyl4`TQ4SuYA%=?iXU!QmH_^-X@Z)Hzzxh|jQZD{fV%Jj*)J_=!*Hxd}iQuc~ZY1@(+w|+L8&8lPe>oA}ntbuv2x4U`Es6`E%c2AC9SvT9MW7{xQ;%M+h<;7&p8Zd>l+&}}|@WzbWbSCIQ+s*AfZk^=&v}dD^r9O22v#U?KF}vtn)9r3X$=EL?M2I9LMyO`Gbgc*#LSZTB1Xk#S3P-{^CxT5-P+&r1S^^#kl5o$YO?67w&nZhey-O399`@YiCZ#`+B*CM7NlMntbmEZI)s6HcNcVBNl0wSs{JbV(4B;ldG9<akK`!LI$KJey<K&agg=u;ut20Z-6jG)g5E)SqbgS~SN-uvN$8eEZv#u>0Fg}|#$<p$eE8{qk1PMmMB`746L)RP*<BUTN)ljt!4T*$<1B8Z#4cq{6C>#qiAUIA36j7g^Oj9QU^(kjWLagM5v0&gv!wqL60;RE7l!ieFjs|3@=2D@8Qu<)P1H^OVG;%6BMBIrmQo)MOokm{8fZ4%eQV57gF8;{iWza!%Jeb7Zb!vN8n@caXnYlIS*?aw_O6SatE3P)KI9J=bV;hlLqH{`{d+1f2;iBqe@2XSP@2cm&%tj}TaW~@ISa!2@(=S_@=}@))qB?&Tt;^<h*<+|!J!bozkKHD2#L0jFMK%?WrrI%^0NK}ul`GFu&?zDLu;~y{#y#;WuMRn8#^8({*UiuVOzpCW3%mCX=*m2TdQ`@&T_23{rM!8Mq=`n@hAHSSQ`#VXb#<$%?F?g(Z>EnAHzS!0+cWOdHLIOLaWvBhDkO1NUNkSA&JiI4?XuH=8dyCUE7J}oL1tCnZ=H^hjK=eyh5}4-sYEnLl)C8ie?;nI`z#ww$l7hK0yCR=HnUx=LL;J$(=Y<tI;pzs&+L7>bSmvS#5ub#;Bg4@$hDuQ*6CjF?zEcP+}!;n#LUURs?THsIrKYy>va>Ips1xsayLzH+FxGCJ+AI;Co6Hc?(+|74*gFa`gM0Hwc@^aIzST#y^h6QijiEnaN&aDumM#l6N?EJ6B^A3388zk;MYMBS!*@WSWIBhVgg43=nNzS6{x9H994n1RMhft@Nh9zE-XMat~eDXsaU9}4h9U!07)vK&vvcuvMKwfLm^E}JQr;tE=-X~q<~M(srm8r=c$YzUr(pPL#k&!eD14(Cf9?;tp=Qrh$M<kXnj&{YNL~PYv-?XIEO=(?Iu4?e;<u<rN@;2vRA8Yq90onR9lrT$}<Y(S+1*1^x$^>z;{`SF1>1ML_y8WdD0VSuXVy%Q&7iPgEL{-2yq-`HmPm8RF~L2pIv<)#&2ojkGtwlA3;7r(D%gu^geA;w~Zmv!y(@x7(fOk0<-|2fWyI&K?NU41Q`qpSQ3fjM4&JfJ_yjt!Qwcm9w?YW1ra9##)9A=f=C4yP~Zg6u~9*VI25J8W6@wy6vt7PhXEv<2nNHkV4wzxVw8>$44MuB6%rCqYwJ)HfB*pkTu@9%2LzyOQTdr3`p)$iNzx?Z=RH5#Seryu=SOn?^uaB|_F(qdn60X+Cp+Kgues!pgVZT!({`@Ez3wd8KFpfVxJjS1_im(*I?imC(V5Ds5k>deXg_0SmZJ8W$<?W@kX^HrTT`c~we5D+ZP{ehxETDssfHmNC2WF+Q7S|OcQ4xvn89Hk7bpOrK!#1#XSyk)a->5@2gicrK-s*TW!&AGztgY)|4Jef#5X~H?=dIk<m&0Jwy54+IoV>7Y{uS1JadNcS%2&LZ!A1Z964*4D;{zw`r@WFLsq$Pzz`8(1<MGtBBHrZCdozJlJrQ=YD-my8t&9hE@^{8p8fWspJ0`MY5H5v&TMvV-D0NSkn2yb@zQ0bq<k9H<EzTru}y7Ut8;*4IE_XW6txUnKGYm;Noo;Re|@AULD5D&Ma!TkNJlr#qS2-$(5zm~VyQOG(#!-_OW=WtxJ*o3PFi5Iz)ZkNwLm~rQ)VZX;&$<foC|^Yi6|P1v((0ko`$UKo}Jy9w?0lz&&RF0chBy+wP)ivn*>o7ntqTFWZ{Om<UGb5*o<{K7nvaIl5x>MKB6arqIK-8SV1LL=A1Y62UN{}_MCIA>C)ZXDbvQybIx3MJ$}ELb4&Gh73r*?j=ei;_8!aCgiv9FW6G@5))<w|B}0GWlj&VH<zx<>0jxwe%yh*O^a2x602B}pjl}VQKp+zJq|^8ThxhZ|8ByW=#7+ZtyMAv+OTHD!`~4*Q`&m(eF?wf-(pHLz^ZQA=%N3ol(&H2-ylj@jU;qSli>)hM_=_@jLg{q88U>mmsBV9ZLU|%tB;*w1VhV&_(8`TXNPPPs-ewhT-RMcV5}cxMY4Su`A0qG|S$E2+i?M0v*(RR`KHgM*12i;~jlb1GZI!Dx;dS8;A2=ofIeiNc8x4sA|F?qDogZERp&KS{z~GWkITe0hM;+v^DR$M&b<~?Ye3Gu2Lx&H{?*l-iFHnoOfY>u)tEl1Yq*M2a%qp@aG{gkKS2P|1YWOG%Nu`oVxQek+x~sIlaF}zgKAqZp4Qupkc9E1b-b;Zp)A%w}FdE5Dz-^8d&dDi5l)G)O3z^N>@4%Xi57}k1DHiOJLA!xx9S`H-X>0IEuDKCBoT37<fQ90BMTo2#%$q~`)Z6Wz)njt!gjH1U9(H(R`vSGc5l9=c1fqF7kbOJbDq}q#K`T)ppG(+4jB?Z3$_rYm71(#=!!dB!sqmm80u%g(%i&+oytB075=9K-!g%}X&KHk-f06j6n)#=Tp_Ks~0s;iQ4$X!j5^9jDe7d~+R^(UX{Pj-XRzAhbQs*wZ7;A&)SZ9W@A#;walW==V;cBc>pg2%pwI&k6vb(7rjPYEC;~twM7O;WWCX8}isf>pJ=%c;Y5g@RBNSvYgu>}eGv$3_B{A|6;ypx4wrvg$P|3KaX{B)|wue4wP%d6vHzBO>@1qggq0*80j83fGZ4ofM3o~rT(BN4rehI<08Am%U`GMj~+T;<_0d!t2z%mnLjj2`XBG8q%1qTG@x+hbGeo+^K-1O@CzgDQTBi<m`Vg7Rw}y!b!}!(b>e93`heT1vk$+s%qvfWowcp6TJyrwLwW%Smy+jV<$fCHQ6vElI~O0s)(i+>ThIjJN9$vXFTxhlg?xoD%s2ZMd(WiwU(%{ucCwKQiGyHg@YJTu-vsmpZ6ixN0F1e@AG1`GE(!3Gt87k^mWzBU#0OK9wuapDPW%EV`RX7O_a)iL-*Mw7=RKl6Xg)(UG{Narn`ls)}fp2%Gd>7h4`5utI%-9tN{C&SYtP*HF4`50AL58<}`nMGm<^7g+OiQT61HDIIY`IcH+=E9A-DIN~Q*t<w#37pSUtY_i_H&0bN{p=pT;tsCCG75)?4fAuB`0|?Yvp`y@b@lcEax;e0w88~kxuYVMCNIIudw+}VZx#`h@YW0xjZu5$)s5g;N@ZwFKSu`y`?=b*1if#edF-{Kd>ISEt+(8vsBfY*;tKu>&hCuXxnQHHpXlRxpz8MP6;mMtNmO*Y~sM*&7numFGk`-20cX*J&9md<uhsdw_0ATf>B7^yezTVT_DU0o+OCA$eM0q25BYy%FofJ~(32uUCcdQix*W~YYqX>l?+Y(>y7A0%ZA~I<QD6O&A0&*22Ttc7e&I>!L#u#LyH`?jDuMN1L5e@;v6rm73OI?dp(%whM!JH{nR!o*{Frt>UP(S=$QiVO>Tc~$vNch0E{ux42O+yRs`LZ0<d3(c`RakvIFXo;SoOG5Jaj^_w5cZ#Ae^YYZ-#-~Eby1q-p;r(qorA-?FJixdA5%3gkg?&Ab6`l(d2syr66m#94Ct#kgX12>hERQpmu%<tlKwx~$~@z8Q(AnA_?+Qhx6JfJD$F0odt#Jr&Tf1T;Vt*c!Y%U^<T(szvgyknv!yAx6<N1Riv>V_Mv&umoQV-g6XUT+@21S(q_(KGRJ5=sd$`QwD(HQl_fBad=*&=d1wJ%;1i>D%=r;#23t>cJBGI=Yw7Sc#o8yGuc|&wY7(mz{iyNF_Ey6mhZ5)v~|D8K5v+9n6$ZTDQm;tK)I1Kh&-<f;%YKH{~8bz`55*$rkKA8E0i~5Y~Zs#G)dBnW<I@DhVeBm%v?J4m+)4ku)?e9|krh>%K1!h_B`uW1NMLSAvTj?hb@1~FA>?KGjD0wiOxwnRs<+60JJ*cdkVyH82eh84sNNh?xjEfM`j4We-iqp5>hh)#ZO+H^G*k12Oq-rnbSF>bec(dyqnsvA2FfiSe^Fg5LK`lNfp5*qeQUau4FQQ(S6Eew;Ae=hiJ?reiXnoc#P7u%@hzcBYVF}fzz)X@h36QP}c@`o7$-oi1<}plvC-7}UGlsPC?_GrOh(djf+gHuU5hw^-&@;8pzh~__$TAcA8wHQ{p%kvDc%yp5gr?pk%<eBz@$e4<yshrjaHA~dBj}phEP1pZwA8Dps(aWPhVBj@d`-nyh3CL!If$ME-J7p+_z=d&@)m8lk4(LVeI*QnM7!}aCF&EkjBy}^4m4;b<)f=Y8#-{cmi!JfyedoRfNoX;3yY$Fg3y7}GS3}-q6510Ts<VI{pL?c8GQV#Gnw?U&;YS@oicr_{_$n8=)2rzB{4HONd%dI>quFYQWns89){0Gg`6D>jftGyEKGgZXol7`8uZ^XlpPB}dmte053oN<LR!=psCM0M&q#p5<}=EOoFZsKIhI#X;4J!=QP{?s1G+OU!rA7UC-JOI_QlS)vHekQ+~+@bjYNfP-Q}^Z#erd_C(|8}m=l|<VwKE$tfv(Ww>t1q0uKcVWAzw=1P3nfeit)5f2WWJLDR3{CosMZcM~Bn8c{paH9Aq)duP&=fCoXPBQ|2gEiE75*RkGFOKhj9+da|CbjZHg=_=UTjaz&J_m_^_;Z%fW#PD)!oRLA8S9TC;g3(>ry@Fot4-q4PW)D(@b@3J{wNghlxMJ%_qtM0@mvaOo4XH_^*pHJ+29b<VcnF$=xH5r<p}L7Z*%VKc#nM296gpH-1{~3ZqCky@t-%HQp09-h>b<v)o&dfg`-=t%eo!SLGiUB*^G+&J%7!?#z`RS)%jyUKmvVMC&r#I!6^Qu^rQn)xP+mD0t<RKH1{0pRkF~h7qSWSXu9Ez>SUhG9Uz55yXhuHTj?`H4a?+A1$r$qFp^$>VVG*dKeh3{2T-kD8z&D<ZfraRnc^ve?TNolb@Xn6@E|bmg#}<qrk<#=Bh;n{~R2!7lN3Gdm^`Uk5cp0$pz7g$xREF%g?nl-FQibxauJC`*i$7ZE7Dmes>Wuf@vf)tG%P<l2AfP<jlW+!+FEGi1$|DIO78!8uLm3&+wSJWdGhJ-TYL1G>2LgSe5ov$LLYOF)mnJ;g>Khpwp|VKX@o3`u7vtsIFxG^RT(5Otdp3VFCXRn>1yC9hzTi{nGKRyzQwyUa0RKnpT1<9O6i_mGqJy6EWREvvVt2;LgkQl92CB5!*tIHvLI7{HbWy;ukjIel&iQHtpxrL*9QvBZ%=pd2bLYZ^5~#9<2z9Z3lXcw;Rd%&gw65%2o?8Aef+yDvw&jzGtq`*wK&e+hY->!RW7>h5Q%tePD)R;0O~r_3g}Xpd)3?ol5JdO3A5YUbpk6`Cm?O<Jem&R@A0^kJg~n{~I$>~_bitpLHk#|_9uSHmAo~9#z^U#R9+P*74j~x9BJg3i)Dw#o&E@x;%9}C>-MEte{YtfR0{?y&V_kFrd~)60dj{y|SOG`W>1}xKTv9(6RhYtcvJ(yT>w#9wFIP8;7aChlq2>HITZ;5=WW;!tR8TvHb+7TSDVY#qdc3su7@DWawqpSZOj;jqSlma1zOI-)K+uCm9R2qI4uq!{fPmgu$uSNt0s=ADqSiQ|zkm2kJQqaFrNdXOpDq=yr%Ku&AV5Ks&(f8-r~(92Uif8#_3`aEL!T*~auQCqKuh-80Jf=i=mdR;I#Xb?LQ}@ry3^YpORmDmM`F6#p;xj38(i>AYw1~SolVC0CXVBPYub(=Ds5wV1!G0$g1J9jWbkoaH0+WE9;Owr;(M$*0$yztX8W~oA_F|Q47TZZo-LJ3RNyq+<>aZGD;kwxt%XHVz}VXQC*U#(f-ulgk{%hB!zH;3jgI8E`7_f2f)tl8X1h$^VsS^*+Lcp_w?^7-tSMh6GT++cD&7&;aj%&5mtKesb(}95!&0N7M%IA9%mMp!X|Z_Y#<R$N`vhxkWGD(4g(?9mW5pa$|NC#5kywO#GM29@035R!x{Q%8PAWMS;C3SWWNwp*)A%#sy!Fr%MYBMctiO$lvHyT@Ujvk|-1r9z0&?kx)rg}G3OxnTs{EhL0k<J0Sn1ARer$E)HSPqBf{Vvt!~(rPP90b3y1EC{zXh-R2RE`13*4wU1AY!MRJ-+$opDUq!vdGX<hm^kB8PmhSNbx++W$mJ8pAU#Kq_wx3+F8_8vI!^Bi0bGi(`|^NMQS93>F1PAzgS%;)kPaEq(+xgxkjtV1WAVU4j*a?Tc<{^k)Ktc^Bm6JrAw)_8NH4bcdL%87vw$?bR1rfEA(EID8aiWMpQ_FMtYWaq@1Awg#D}bzfo+xis}dZ<p9SWN(itE4E0R#IZ;4n+ayt7`|wykp#J?B`r@7^D2-achIu%{7mvsm*m|v89gz$_@`}eKdgN>RQPHyxSSL#`i$W?DT(!io<7DPR2c?RQn{#c%q#r<PZ1I(^)gF=U~u4ri~8#sJ4TGVjPIPh6^R(PsJHz))OgsrO1Gazd_3dZo(RfR-JOKx;=J;%bckPwN)aFMsr-Jr;5ncjXNB|O?F@qH!@EVa++bZqpDzi9W+bq*gg5H*<p)290_X_4t{8`du>2(wrav;|=+%6O6Jo>=B`4S#GI1f|das+fjtIXu3u}CMb~@Npd*I#?U=wP2yLp1=l>Y#C>KgykZ+J!ZVpV8P%4z91;nt`9r~l9PhfA-+n=<M27Yy)7LmBo9#BY$T#0Js;1>!0`2ecYE0E60V>VGAr@*aZSc}_!=!*7z?lzoCqe%~wbST6TJ$SJhWjv?#5b)5T#po&OLyLVmn5#kBq0fOkeK45?}Y>T~7MlnIz$Bgzex9c$Ju#xFEOuuGO{5s5qc%eHFB%r42s$g_j13<+*&<CwXwupRZh{%0A8H;Ro`{@iwX=K}u`)XW|M4yV40s|ZPNk<?d?)l1m@F5pB>weupdDDmw=GtEiG>sOlSmKi}19VnPOR_`YA8<B}oi`d5n3~RP>%kMagJsCWwt^3Aa$UE<8ol#><$JC7aL>J__m}4E;>Tn#(p?3fmIGA@f^D_d)gjp<nLx!KTA$Yq7$`JV1#+hycbbYeqZ?<C0AOxEA9_yRO1xPE3uRiKWi(yR0nu4O7elf(SJMxms3}6N5rf-ky?beV2C$>Vv0L9-UXyxLRWpigp_YfNVm!t2l5d&_%Tk0A2^4w8-dU50tmpRD^h}er1JxSTU#>zh(~mAHKR^EniRI;@TpZj!(QHvLuu!5QdnE3mM<6|>xC9)n5;vxKe=&JAL#g*{4qfG|@=#<@UJiuX5A4scoZ0Lh<{wkVelRH~LnV&2<8~3z&MjF3s>K+3Po8g*3DTYsoQ=^ECg|RRzCOoPH)!!H@e+T<r<oiJ{7{qt&nBgYYw_Fm{kDD%Y>`!lyuI0;gvF;ht!*_^SABRy7mQ<!R9RLD!fVis7gXkkd|?@tLjgLkJe)v6biCzQ&^;={?faqvuuS(qm^2+u6#A;Xq*<y=5pmQg(X*~t!vYJO?NMS=&I?7$ErH9Nl$$i%YacuUF5vEuKj0LHseidEWpP(V&ED)j?M?b#KFu<;iR@_Z#*Vp;a<T;Wkljz%8GQhg)hU5$Bxz*)&fr!h)cLbk(u@i|m}8)*dA?5VVaGHT2|Q<;JMA@1))nPDHo8lowV_R3>)QYf56*TD1bCM2?B#hUW0#nCB}#1ear39C`at^Z*xn_^2Is?m4Y=^6V9lb%4l@kDWLhnA!<JB*1=>BY2e=P^yn8mywlqm~G^i}$oq#XI%Byo#*^DxqC}-VuNMTKsaU&iYwa0TA8pEAi`3IR@c09ir#l`KHa%@bFiXlh7#P_$b&qO2^i0fVIf6wz-_XY^9L9QRqHA0_|ts+b5d*a8bHe4(ZN8x!uXVc}v6K9Z%4Q#aOOmI{yx{Aiik!vGzLq@}W?<IDGJ%iB{4)4mJX)OhE?t7mlV4%_8w!qYnPlNbsAQ+z|S{52^X9>ALKN}wL2c6Z_V&^UShwb}-ldJ;bRmj{DV4Zf%?)g$~&xq;)(pLg=qV!m${*Pl2+bdiE#ZlJps)Ieff3+2eLe)yScb3*WS>r=wnfoIBqr7)Axd#Z1JG)P9)<j+W{0h4y(J{7(iMW8^@aA^AGv^E7C9d$0WI+;NzdWR{EfF=~U^9QSroE$j7@SVOWGmVTE2bat9H@f4B(8m__eg$-6<PwpT>No=aY-sa8ye5G*TsI|M8@k&QIc#w5f~L?9LxY?+@Pu$CoAK;TXb>H)y|R;i2_Z}6n3sJQ9BDPqp8|aU|}h0G+StF_r{Qgg+VVw;z~4a&f%+&(-rG+(W-^Vy;~$9yVGBGZX^_^4^Z{O!OjpygOfT!@`VAh?2UOlrH7hcG*@AtbT>pNNsxwe^j>-_Juy>(0mI}VZBG~RdiriFm$*sY4z!-3@jD141|acf3F$r{(uXqiKev^%$>WiXo_#ENAcs$m5in~7BJ_i|J~*c&p^h}9t>PlZdg`Cte+L`mzNICXqdO8kv7M1D5k4PEQBBAh!M_dRF!9wVC6G6%eROH<@1DId3%{a|naC7W&a`eML6YQC;CJyG6{}J>R1!r>%i2lV0Mm$UlUvW}gb*!#rKprQx4ho7e49*nb5dEvdBVgPhqHWAUug&c5dy5+0rBD!&w^+k)mc#c<!|@u53s~|^<rk+8O*;7`)5jskuKpQ)+f}r#(8-{oelh&c~Y%aQLF}e)zQt1hqJr2dtR$8m}Ivj`!auhUxm}@a0~YbLmSau>c!%|XB|nNUMi}k7q-*u#ku*@D+dYX_<PmwY;<~LAK3RTn7FLhuY)n%xa#t9)LXzYrzn2Z76=%I&aK3SyCkpDV=1yYIVNN!$O=sMN*?)7ZPd<!bm#<G9xtdFxX9p52O?{!N0^02>&4{*0VrGrRdP~~BT+KCHz;GJMfXXhtS!di9SL<I9x7>Is94N1w!|JWp6OR-QH_MfzaohduC&YD)=X+e*e>QW`eTLE^>a6wABU&YanUweyu*ey$3&#&$JCJh{slUnr~P>>&-Vg#*|8l9siZtMGLb!I?J<KD%t%m3P}j`UnB|)Ua>trd2f4j1fB&gn>iXjB$?4OBS@im_UqsmqoUGjFdj}ZA5&)v4Pvk^51Wt=bN+d^dIlV5^;I1I3&C1C5NvFhe53@IuT#HUo=wl&Rk}gzw<GQnBNg}BcDS3?Gut>N5YcVgD{0b7s^GzKLZekmZVvxgbQr;0Uj-;8?zXR8pYubcw7#l^uKFK2wWW>!XFCU5K-#P6aBXGGu>Bc;~1@kpF#!*^Qj-q02wdLpTRkEK=7F@W7R=yG|jvAEQWQQ51CL#WaflEMIp{|G?eJ2t*&KyT|EUwG|Y996CCeCK*%CYl#c;PyugwtOE*ES8u;VwNWn8kxX8q63ubBHM>_yDC$D<;r-+i5D6Qc=cfRnW_-47O;qRoY>onz{|G=cuE|<2m?3YMdX6faBubZd$l{=4a$%YOUH$`_~$LUlRizC_AKiSUPP5DQ&WJ=uR+92gW;H1#*(Rqv|W!Sou4o$(2L-_y*606D%LxcZ&9DDkXDwy|TVM{{{LX0Tv1*U<h_xYXh9c1*<jJ56GbtIbf7Dt~RPt`~w+Bi3;U=C>>ab5|Cgf_a`TmI-WVerC8Vja7QFfAZU;&{z4aaTAg)f#+HZ|h*uo|GL2@)(br3$iv6jNy|TY7_n(BBmjB+1#3*Z8G($b?KTCW8d|{<tB1i%3%3llCrJJNpLnu0sFck1DomVC}*=Rm$@zC>6gLwy{YIuVRLPznZM~YMB*}gEgp?s51k}HvteXvY{v&A52UlI18haSyLYuH|B<bHK7jsC+sXn!dL7EoWs$9gs`t~(Nw0W!BK{<17Z;llM=C*kjkm0%aV(mvfoxdJEq4CDH~D5Vy1U0zUtv7ekjL@x#=I4*pmj~W-v#2BhM=2Fx6AetD_pYew>i6c0iuaTab+8uOAb0mP&IeG!*8#FDh2{R|cDGneZCmCTJyao716jBqfov2`toU(I2>|;<-qGtjGNL2+FH*YptqOcN)@G6IJi4E%qYKzSURDegb)t?C#PPg5MHz3?v^!>LjIP>|!aI7tSj};8}f|QzjyeG>zy`~nitzJYN^kI`gX$m&F{nB<gdB2-3o+j4t(%=bg2lu@JZ&=*Ki=R4+rhR!3$ct+H4Q>)F|A?tW++bl|nZz)PE@L(&o1Kve6Aj?dw?eCNp;0hGOrX7QX6UV?j-mx-PZ4jm-O0r}c=7#+$%!_(9Xx5>s)}ys5<C8V-@kS4(ll7W9^o;*eQ|-9j5O(kl%a~l&an#6-s9M)C-e}~ezT&EqMWuxA}6H!lIX>4pGVSM*ePcJd1;-1>)cPA5X}$tAFsLXX3{n8HaG;FRNivbGxSh4A^rfVf2Rj@jVfR)3brO}hij#I21c6zksH9+=?_7MV&6Lclke1ZaAELbIt!CgvT#bOzPG0BpHm~HBb8Xm#ydl~9a(>_JQH)E{Y29A9&s=^#8E{eMp)>P*Xt9gj_VWTF6^VLwT9`qYA^--!5%!9F2~i^9@?kI<_E;}U<hNh*0#b@$dbB*#0*1pqpEt%y8_%EJjQxX1)aLdblBQX=Z#8l?jzc~AKYH_Kh`lyHdn7Gz0fyoj}@_W$Hq96*wt`~xTGCU{j-M$U1)bF1|ts$Y#imqArOf;8_W>VX@5g@1x#OfTFE6@7Kv{^3~b7Uxs19%A9<#=1sahn5-l0`-wZ_s3b;(6!y?Qcx~j=s;0pNXy7^g=O<_V);>5Gh0lMBymFi3txu4peBn+Gg0$1{<ysl5Yk1pzSj{cS}Aaq)UFf??4=FN1TzqH+~&wclbh4=di*SZ(DjTLoIvT$1h3msLMzL0E+Md}U%dZGBUXZn&qk%$SODl>bV6~Hh>ndwxw{Af~v9qU;`%Y`Lm)>)mFd6t<jv&qJ@K#1@d>uWB<Nd5Z`R{YLVVc{yY)!C)j(IG~TPJ9n)Hw$hP>?7pC*++lMprrv_sVqOjE~wY+dK)y|K;mmoR5yryS@RnOIc}lmBiv!RaS8_<wsNm|5D@-c&NY2;S`viReSR!2%wSZ=gg6+6H;pQt{)!|$dI5%|AAi&sNYtMGV73?mmzbXi!8BCgQAx~uIAy`R!fa*v@8nA7Y~@h*kv!ijrQ%T}i!~C)YQ?*yt{3bu#*DB}$%nK;19I$+lgEPncb4LkHrL#wWZR*uf4~KDCumF>9WE7lP7xe^9MffbaA3ty&-QLGgQK1ppCUI-{6gI#CkiZC&h@RQlA0P(w5OrBq5&6Y8>I$r5xHLLRqvInTJb5Tf*uiW3Zjs0$f?LmSYsYvP*O;QIY%JADf;}K%z@y)@*Dv`fajcpjnA8*yXk~9hEC?}RxUDdPC!r1U=NBw!<$umR~XR^=!5i)?|NtOBu4Kc{?j9@3pD376?oCtiJ%lRLWhK1WX|RV&muGAV%Z{djvv01XspD1y~j`^{PUow?ti_F%jX+qq-!?dc@cA_(979{ytk^9V#XZpWHCvs4ju?gAcEyD10JHvLcmZ;S%9xCHN56I3*lx^CL#^E8sx`dIOsoPA}5(FjxXsv|KW7ChZIyBybhADj5EWBIw>R{<YlPvWZZ(T<QK|wN_*&O7jzLPLG2lLl_S@ane4v&0#Ky@A#WF~JKzU<w0*wp2zlW)YvF+{+ny`a4##7rDvGwDFNy@MB%rEB*n9@}lO%~Dqy-6hZ&FG<`SIB)L?D7A@Aw*=N~ayj-l|cPTv~si*1Qy{kS*@pbbUYsRa`MA3DDinH%rHI%9ju?l}wYiNyXr{ue<@HQ4F<6=EV6RNp|~*sqV|(8X0lhaSsiYs`uCe;9K@w`&U{<W}Qjah8KZSf@c0~3`65I`Z{CEV0+$9%qh;lqZ^be_mN?A)@nfr>i?hAus6F4`AWvaUs#OYNlFmYs&hu!CX%ww=zdXr{SYLCoyr)>zF#;P1_7$@4`bZvo2|E5iy#`|R*9519PnQ+j-9$Rq4F(<9Z(y5O4HmMK9!xH&OtRu=c`^vu9|@jbuwOjEpMr4c|YVd_*M;3E<fj!BLuOi7x1mDU0$$D5_*GYcc7itZbh?x9u9Q7ihs*(6-zW_1X@TAk&1Vf!sXVtCVO%e$9D9ALJ!(o1RNm}@1XO`Np=QlG1ND_9;=yyh~rW7hYWDtq-BM9bfjnwHdj%@JSJTe8)r!VeT?A>tsu_mu%8q2#E`7O6#UZKFQO!Ba&!$|KGRs0+em0my5kl8{V{r@qfSYgbiS5R;EW(blvGcKOjgbTgPZ2LgsnuhuqKil;+J7JEGY4a>l$pdW(_kEz4tkX-m9WBsG*vU1zvP5v80F&113RMqSFw{HgxY;L)Ky?WKvu}ss)m~6h)=F{0JD)vwJ!U4XG)AzIbt;DXV9K^@Jx!XIHUd4!c@usrMorQR0rYB?c!^5HHJ3!%)1Toc1`ytM`T?RfF8`$PB9-qHky-HqRK5olJKM1UHlxp*G+<IRPBP%ogmT-{l({E)Z0WN)~L>?F+<rFJbya!%(ma8Vd&<#zzLHj*r5Zb0ss5$VwzHj#yJ^ZYz$+;=~alZq8<rzJ|J`G?^1b4i`j#<uz#RwGc1eQ{o=tYv1%p?LftZ%7M+bP%5V!Kn71(HWJ+&mw8Y{?a%{JFgBg;O)^pPg?4VSoaL`o^R|@-;!<MLFt3O<y!a1J;gnJKyzzUEDbicofxz@6UtpK;he+Ltf@U~9YW;{e7mD+ThD5&+we%ZHN<^zJES!S-Q4vsB7Hj_wd`Ma`C!C-OI$#al)J#-l`}21EpJFye<b$0`4Nu_`HLD89YY39h6cHu!_ENej-AwNPx)FP$z93O7ret3sntCnT@TCo~7r)V!8wDGnEy6Afx)25+&YU{tf?t<NbVxoO(Kkf8zQ86qGXxlS7loFyiav#A8lF{dH^j;I4XBh_b!EDd??_xD!igRd{Kj1Rfv3<-*~i)_J8kbrg&=YW6}^XVC5Xi^$>EaC+k>j=dtPc5;R06yyDMB9SxcOW7#6QtIF7WL<J-^wA21%<=y&6>P;1GnX*iH7s#xs}Mh|2vLIGE!?k%|Dl2O%Kb$FvKxyZJaWJKRtRk@vgTMJuBTYJC(D!_nc)Bwws2itvJ9r02@R_2=-h>5Qm?H$!ycy8C3r9TOM-W45)3V5M+J3kh^-O0XNHfc!-{bEpM(0%R^%w_QIaehqZ`Fir~vELNTP+{2-NvJLmVTm0C)G=>rfQ_o$A$9|t6e|~4P*6m<&7l`@q~-{FzDI+1tA$i0rzhYc*rd?mO0<eN7uZ`SqwAx1;bU2@-Wje5*0dV$dy;3t%qLsF^|3TPx3>Gcp;Z|Uh)YYu9S{VqLI4-VF*(YQ<Rh>a!dzNu?bVpK#;qA{puDc8zcoXyR#zm?dUxy>4|{ms&Z>{qc9k2zAy_TFr>be+lDnTV&QktvwFu09K3fP)MYT9+y120}1M2NFWYX2T^a=9di%s#x;w08d9Ayn|SH%Vz0c?>o&*GF+wzM)~FdY{}f>y-48%fQI#h*zR(`M8~r9jHz+IABf-3ULd=D;c(@tH`h#na|l-yxJ9>=b7%RkPG3+n1}sz)kb>rcDyi1Ou<-C{~)f`uG)~gbt)GcxE$A1Pc4S!0<@4;x9RL!<*R!MB&2<5p!Nv1q?~fzDBGS-(gI2CW-$MIiT9iGtvufc3^C)2b_yi!Lx@?10<}<l?|Aso>~8zdONnmVQQ_*_jgf2n|LO{i%`<*sI&s9Q~nmcJ3^>G&_0tVmwhf8(a?E+z58EB6)nksFH;TxkIbv<#e>uaVEZO1At{4|a8`vXH3X_X@AH0Uc{pkzd)Qyj_LWN8AS|Ab@33Y&OuZz@a4e{1ES#6f6bAi}P>Qd`_v=lD2-G|v7TaBt?$xfL3|(qe(cvg|h`NE7#vJZ0^>UtOrk;@|s<6Ojy^b(be{WZwqyVP+Pm!cKqcLlZ!uX)*R(dK#4G;L<eEd;ZN(OQ&%t$z-rts(3d9qi?y<Y<0Tn*!7RH<TQx+@j|>ZnAv(OAifkt`UT51W0_05<ch6w|W|_}nCruCk8oJ+yCt&b-)OW<+egNWc(p)uQnJz!OWH@6$f*QV^Qi)!(=ST5S}$oMe5yl*Z)D->0jIGwFP2y&b90E<Vk2v<<Zl=!C6_Pl|(xuCmUsb}aZB_akY?x4ypN53D4TC1XJ94uuL_y-bOjw_wWby;Xj=VDWs<^msSBmz)gIZkI;;xa1#{Q@^ETYMO48FR@+>PudJP5+)okRYIGmf#y$3%5d1RAZ|Q{h^eQUa*pWqUE|@0y$O#rgD7%yqK00pB3s$3b;kUTNb4$A{a6~0Ok2*kl&h={*&)Vn=BK?K<=p1UE5o>&U#tNx)8~E1R?qzEnb-@S6Q_Rh`_An0#r%$Gn)A|YbtqKNxx5w3v(<ii=_#s?vpt?_*mScH3H8p64ZL%B!$eFrj9KkK{`xerVmTfb!C~w@o36``;h>TK$BA8LChV&fpv3vz8z|c#O-t_Be02!3Dw6RyVq+^qn^@lG=zBM{L`-m8k}L@><d<QY_gMpvD$XH(U1|wvgZU7Lggvsmj1}yW!>d5c>Nd}QcrS#(hoyzaj;GlrTzav-1=V+HMH~%e&qk_vEf#~Spin;d<Cn`rTxJbrz0NqI5-~tP7)h1rHGY-lE$P8QZ~KOSQDFfIml!sZO#{uwtNT_1=PKgKwMoH$4}aUk8XdjyM%`8p@S9LP9j^&E|H?HnUrjjgZGW;x=9I&vKlT~KumM8gc&w=3U^_6lrsjm#&c)iT`jm+_6QnEeD`Y?q-`w>V1z;9YW3>#J#{H&FI~&tKColC~k!6dN)wWEf0*6cHKvvWQQ9y#3Pos32YJEB0Aa!Q%fcNj*`giw1b|1;pVGy=S-)$dZmL3=woDwQC7fO7GB0L=hHTMN8oI9lJgvPU-`n9gtE=k?BH~UfBq#jnMLG9Kpis4k6%Lzud;Msf6mG0YT<;q<eHV>mpZLUc0#F{^P6>!&CO*?A`wk-$v(kmutEo!_fgW+8H=_v4;TOEaAi+L95hj^70p?um0K3lg&v8foW2leydlvzf`7DCIEL~~bOVyLVmokzlrQ5=e5t|N5Fgz1oziv^X;bYP^Gnnk#C6sQa^=Q907*n5?O)2V(;WE1MHzc?q%N1z_1flQbnydb}#(F+KC`rwO=v0f9jxRr@=li#fkp1F|8W@Mm%33qL>^M?4dEs>A!JvtC^TTDu&9I=SF$63)`4x)c5hew}H>%9Eb1_fN_72&R!Ys|?yJsXeL3(!*>%A2Gw`aS=(WIIt=Ru~&BkUf@o6V>S91#(wq1KKkc^zJ}U@!>$9mUX6B1zkze$&nYyBND@+0l#peug*otrnG+`Y8>iNX=0SnF&C-PHv!)UA1mX$AF#9mIrNrW`1GRgB+u5XFPv{!?P+(+o@l8m|6-*&@O0`4#O;-u2}ND;Vog3UCT~SK9&=(aSHNieYMv^D?Pei}X9ewPi-Sbo*Pyp-4g>kRS{`IQZ;91p1W7o*eyN5W_<}(#NWi!>PA*12hb*#wRz`TbF9tm~s}?=yx0ryvpZ0c9KvN{?SmAcneoA{Ve8{s~sNBo=C+)i78#vA{U^>&rH*WFEJ$pKWvg-rko%=c|NHoJ(uO35QHj?nhCd4=>`-HsHxnoNWYzl$c$kTvYkYvEMG-@TqMv8|NyP;}Gv`@IB2k~j2@r%^QHMNRL#qkwj-^pBXm=|azV=~Y)Gw@O}&m${`&7;iF2OA0m0@$*f(4YL?2I_-=@ncbd`&?pQJ1-`<fCEBw{3VjPW#cE!YPcTP7~qj8M%}a1AZXbST}O7?R$!msFwJARr4NU87%xc~aaoXYAyZ(if<AI9$pVMl=!Yr(LJ=9{g=P45@N%a2+oN$z=fNg}4K}AdmlKB7HTGd_(-)T{(cLL^De1IO#r%kZIbBVaw#{H^hjRScUs1&`z+g?X=kIvN)&2z@GUt8!FxyuY>O3_;%9BP@<&#A-BzCDzO+N!kjiv@c+STRa`X$?kIn8Oko4TuPjYBe5MpIzPj&X7DJN@4PAYSN_4%~-<YOvFrt~f>%idw@Q_Ywz6IG3QqX8u(t&1MKc=q(4V#~AR!(*6+LDc4{3bo_*vu-U&$aoP;Au4PKHQbivqi7^MwI;EXrB@7^q4QLBS9xSJu+QRxA88(TbrJ{i|hsy@c9S}VnOl%7kP=E`Q4Alf!?wfDmgq-<sC!WFe(URY46WyXlw8`?`8Q4ja+__8l<F@t5<`IEvneXtzN7$blgcD&8-DVIBD2Gv$CJ0VGEJ4ujP2vJ~-;z-|T|_*bY$oD?u^4b3Z2-q0rCjlreLw4Q2%1~52P_3WYJ?1!r_5-D<)QghI*h+mn`b~Z(Ys87ST_gWkFH}MUP0nY0l-qU*&;EJ`3OF5^*-bnTSj`H&w5L+X6)=z%-?b`?wwvh&buCckv?B&vbSmvD&2c+5Hp8v-|Nxx`ECg|Kuy<4-8v322)}njt*+{gw|hpG)YZh2<#W6RhcXoK&;*2aI|+F0NnrH|8Fuzr{S)c<dx+Wo$*T3K5HAFWZay4ZMsk<eohU4P+RjyLRIV_Evf|~aV%kf{%7z8^TP_E@qUgLqD&wHu_$Z*KTQ3OHgMjemtsz^9Y79M*ae4=U<yF-qdV-4LOAr=-8tC{cgaRQvEtX1ep9KZAMuS+ztt`}|0gt$QUvsj^+^X{-1C$3AQ^*LkAb3X?4M#hDG)<y{Ze1^AagW$+2I-YVXCU(c0GDXbmH#WS{U7iElC%<)s#Gy9c4`HMLLw<i%k1{mYg-;Rpj-633Cbb0T2g39S2&7(YE{3BvAVm%=LqSa^bd4bt|!{x!$r=BW}X~&LoyIHk-rW}M0YfyL_n;yMI?Z;@T$)GkW@*5<4)eVi^A^(W_1{tNMNJ|HuMYPV?CFY*Zzy-u=Z+|?aJ4uhnV6A2apu`=LR_6V8|A_arTNJMbDkN%35kC;&niyl2o1E5bHOqMFY3LbCoEm0wD=1jKl>nX|~0iu%lH3uv3ai3;mN*zDH)Z$}v{LV2u>Qf(7!N{8$Z7>@dN7wHwI^l?&Sj`|&X2{x^R{Go05m=|==5Q|oa^LRo8P^KQ^m5TL8{)>|;|%#ZTJ2w%cb=1sq{puJtI@9m`xiq8_QzJfp>vXmT@;oZDb%ART4j8%z7pJ;Y+Io4l*)UmVTe1Sd6(F8gE0RieHPd(GQcTi5`zyhjY4tU&7AcgKB-S?r8azTNvBsHMSnZ~Fxrjy-=3JY!#Jm^{sog2?wBzlS)Uc$>B9i?Lwco|qrSjz$7F+d5P_2Kf+sF1;-^rOwG0@lFTn?OYACJmWt4Fq_up^qC_+nFY~-2GorZ*{wc8D?<}N7H^wK7AOq)qgMj5n`4St2CIX!{~rN6?I(+`Z2F`1j--rT!F{4930{TSDm?3DVfXm=&9}$n?*$b!GB&ZJTLcvL^ExG^$PB1yy*nhnZMmpx!wKLp+IK^XglqOIcV=HB0R%T-q?1rTT-;UaNq`P^CyUNUf9|mQA^E13C)O>`GP<OfbOa;k@sNLU3BF94Mn$dP-x=bfNQ5ghqdHNo(R!U7<#aa9=Z4nL1VZT1dIcEI_|<isoW!7^UrQ3Q<!7OfGIeS=_o;id#bs2R&K`U!u(%XGqe{rY3KB{`Fc5OriDjvt$SN7HCWz@`-#Flm{&DLjUxE@p|+u{FcF1ewrr>Lo8*#2<jhK9EqfHd4=>K{odU8x8iaAj2KRDUsJEAJcJFaA<K`%`())XiCy~s<I%^58p1D~gou<?auhVYfdZAI5%fPd+THni4zP9l!o9S&0DoYc}=jjD{Jqm$noi*SxR<!OVW8@#)#v_>>YN8u(kfG?a?j>uTWdsH4FaeJh)G&{(@Dms^Nw|h@DqI1zli^RL!xKpntf8{v%}WY*kfbEEjKX3YTP-y?*w%0o0?UORI$~jW7$0}th<68>paIBQEV5rnOX?y63K_adV8*pcYdoH<d|t*zWQNW~M2&*d{E^p)^xv*ae?Yh6Q?{bu#RuyE=M3gseV;*s2H(=qlVMW<TrHA*2-c;WAi0VbJ-LvCW2u0T{=(`ablkl*lFJ_aQW+7DiuYWaT7GP?e%(8+V&<FB>jzP1M-i1)RE0hwNI?fO+(J|VUX}vkCYan@(6Z7>lYKy}H6EYR9o7GDpgj~u$Yccj@q}cb=PmkK??J$ruBpdlAn<tqR5czZa)o2;xfm_63*ni%!eWZhuYsEmxB<vOAJ|42*iSb__rq7-qdh$MY6&K@`o4}BPTrnHQheYR{Lf;fi?AXJl}&0^?cQt$`L@m+vnMt&tSLOQu}%#_fQj~dZo87N%>qC(eh{zO^Hji0KnREpp{_(<3K+<}{lL(M?X`T#<BOW)lBv@QN*c?W?1wDrWQ_{7G+RQ6U3Sx(RkZ)Fa^|Q^XEL<Y#8~;XiZOJ@fhuLLJ89d#mO2F{1mI#wx1>s1DJ?xn6s1nTvCP$(G@^;A0vt!KIA~&0f|Vj+x+*1%ZcB}gq!dspu%q0gT#tjOxR~nFXwFapk-V2fT=<C)D1%Q9irZ3TXc0D#joAdt&j#`s<yrb`DicNCi}7Rxxqtu#A}@HyoGmX)o!~U-nHlRQ`RcGj!G{Wk)ud(=B!EO(zLS+CFWB_Bxw8((Fkz!5y+0iM_S6kfih$_wTD(c2PnrH(@`F+tFug&%NNS2VHQbBCl=p(64E_*ox(bItj2zpyKRZb(XZ$BO(&44k8g^urg&(rFyANLfG3sJQG7zp=t=%=^^D<?X3-whIp_!(Cfl%Gj8xp6=GBT7q?mz8>zbMEQKJpbRX_JVjow8^Ol@B`Cl?VY(YieU)e!0qM61mn-@qaqX{*A=zZ6~28gH7TqwGV^Q>5AUOCvo*?JLUGCBWo!5MS{2o^B{0q(4o7RgDr}0^HpyJa-xcOu+9=m&gNkJgEIF6{>M{OM4k#nrRVy$xsS?J>P}%i@SsudPLZ>{S^rDLhJ#fsTU|5~O<c7i={vRn*iyP@-L&G~p#pj9x$b-9Hj{4?O;5Ozi2HTCNi?{oDF(h?sJd(SdEmGsDZz<MCTaI{n*017`(Br)A;C!*4caf|nAlz)sNV><Rsd4!-U5Hij8wnRrMD<Opv25v)=p<<(9|Ezs}(g>zf1)b_D%u@XwxXAz7Du|3_a<d$aR`~`sW4mA;)U;$tCQk#s00JHT4r8g#HJ7mcmp(8F(I8u8cH3128e?3ri<w7|DwVnPLPrQ1LTz%Df|f?d)d<h<rM0Z~?oq)`r)quZ%PH<=g<+m%a0sdTqRPfyu-jmOpU1;^4HYvQ+=2@aJe!@*V=snj!vn6YBM4RU&WDVcTLC=ly(LfFht-66d39R069s@@J*i7wiV2R-(K>kW6lq6Zf17(p>RmsC?C3C_KgFL2L;T{JkN@a@?xWUw~~Fr4)0m=i5T=TQo>&?Vpm`j)o{z@Z>evA&HPN_f|8#6XdqB6rROHuIH~kR8fm38XrtdjkqD>Zy_*>vZJ7&wL>V#l;dNEXifHwk1oVRD%dotI}=qDKo_mXK+JQ~i9~fBRX!9Fi-slAJ&uX){Edn&uSU<qn^Q_(28NC6$$?R=Onufu5zSZD9(g}UYSXp1ux$C6J_K&wvVv$+{9s)#eY?^F04suBM~vBGEl2?uts}R(o<|O8UJe=G{0|Cm--oD~RqCV;rECcE;w67ya>v}PQeY_>VN25H2XP@`y-#QGEF5S}dwjIGqvB5R^2ug@NcoQu8&L`WiIM!FOP7?nl!=XWF^9$2GvQ>)3$gsQiG7cWiAqJjdBS#Q?O@dS{}E7nCl`snV~A_mmZlO&DYIH#O{@fVJYuuEI96au^-(mSkIB6rnE{d7#|XB>Ey%~Z14Qa~_s$H6Xo6{KWyPU;jnO?Jj(CmGZr2TW#aXPCMXhN?7eV#yzfF4wk{ymQcbUOrD;R#FUBdm9BS|oIh@jJXY|Xf=bsG>q(1bd^NyYBE^dmZm`C?59(i85AR)|Nw9AwDDTGzf<EG<;ePH0btGM7L=7CDx}o(2=TIEB$2B2#=O5Wpv9<Flx4$AbjH`I~a|j{Kmql-5VCrI9l7Ws{eKH0Ic))-4x1a$k+gKJ8GMlr*(7Nd#@G*d4FmqjS@V!|DJ&Zuk64QkI|(d|aywKDz36O8GM*9O2{2m%>Lw&#gv9MLN_PI?A2Xf4Xv|{#a>6(!FUt=6nbx$4^^}^O)80cME!0b<RUdp1ks&Pru9{EcK6diu6yn@Azg?$%n<e{?YqvdaFb-sR-XUGFMX6-BJ+f0(dj!v?#)@qQck^97p5iD2jfM;?n2p8IE`)+$1Ng?njwX{cNKHcS<_uakI2O>y$~UF`9dLz1ObLe8{*^37H95FXc42V+BBukN~s`Z7(|@a}xyYDrO;^-7~e0vg?!X%qq@}TD*oGRuzj7=e8jka#%zd5K1yA@DPmLpJq%<sYBr>W>Y56%?TDA4)j`90|q0^K1|ql1Q*usE01+<;FNyubwj>dQk#=d9RnfxWF2_(j6fd^Im(;pb~F8`vx`)AYI>7aD&iZjdNrHpv;xEnPyxz>c`;TWUsG-Nl*fzUidiRKB>=2pNuO=PBbGBMC|W2%J!U<1h`R9)qtt#|SI}-Vt>^qc*kTO8iI4f%_f@`k^sLGg$AD?we0SZ#Qe&sko8d5+JN>C%psO1S`QtQsBb3-sK2%`s8_p8T$*9V!S-wG2OC8FXOIl-_o&$!1%su%@oCf~Ro+AobT1RBt7p6@ymp*zq4V^8Bqn#{gRMMXF3H+Cll~x(PB_V0E!2u7o!f@!)4Iu~OPhsK8ha@pt70BsI6d$xb)|dju(~kWE4t?Gw-UfauOdgv;zoJZ+C$E5YAgpeqNq!7-E!b7+T?g2xeR5IVtjdYwbZ}Cvp6iass2q|r?TMt!LB_+osWqtpw^|meU#jNL^cm9jl8w|u*zW5CaP3(a(*7R)-wbZTCHb`2@L2HcKcl(V!v_T5I1%L!QUK)5>x;{pawK|39v+PY8lR607od`Tq!R%KooXu45-<QID=^MZpBz=G!3WS4kJ{$RSe<_Y_9s8mQ`wrWw{!Z048nPJ;+AH=Za5=DX))tWyiYthanI;7K<MvXx-re@x<(WGH&Uo24rkm6l+5Z7aSAeOon#M8aiDg!(^eB+fl=l4xeGm&s@24BOVC8_24gOv@`e><P#+H{JI_?9o@)P_>?y^MlVYHV%V6AkBA%>iLGlj7RJ5>=a(i_{+doh)MGk-uo~4b_<hkBymfRtdpQLbGmO==vl8YB*w+G$smBA9CKV1Rq(1qLrm9hor8aM<eO0tmUJVC98-;Eaov#eNcDc)=NJ_`$>fh<|g1RK1mLzpT`*B;1Nr*Rsk$M9kyqDFM`@MJ27{1Fhh_=$;ZPW{Ab&bt8+`^)JBJRQ2DfdhAH*Y7mz%~%jWsGK^A=&T!dYfETMqi<Q@PQiB8AXfKcT}cW+jhRyzgKL78b?Jq)^*Y@hQSj!9)VtVX%gmL52+ksgajW`+CMwP2kGipR{mUE1Iyl2p>b&#IRz%aZ!>!~W<wv7+V1E>^bRNn|)zaZ$Cxat@2j3Mb=qPW1LnzRE$@ZfX1(8)PVo8Z8b9y3T56SeNU=D$~O{~;0?oqPR^5VD<k4DF%Xo$ZaioJB|w<0a!HV~hYQ7^3z*f4iRBS)9%QPS~J51@1@sWRWO3<iS?TdcAdG(t^yjO<D=<7M-kt@MILbdUA*R-9}j)$wQg{}%?R2x(WihtosMD*>4eQ8OYs3_XG_7g~wDXn#VcsyU+yL}MYiUl;iZ@`A?6x!jpt+HZBVe8Egt9ua&y(ALYxv`ftYw*Ai7zOuU6+f2)7=u+0$YV@mqnW=x~aN)U*>%YRI7+(OiCGWf*eJb})PL+&0yP5GQt<fGJT-5zSz7#hG!j&j7jNui8D?Qu_XO*@q=n(khw4wuSQJfbl7syG5%^&nriOf)V08vNgm}HxmYh;7LOx>)Kp=ex<>IQj7u%wd3yUb8+W(&XwRYdr@p;A*BF{NB`lqK+qw8U_VQH%YlB4$b_7xKyZVbD#pk>7V@Mp1ltQg9}xoq)uctl-&y`ZCB78Rtzh5H;3IYr-#6jGtX2L;20u)4chCj<#8>2V$^h!25i_6sI~ru23z2rNpqjsL}9)#9fMESQwJ?+F|NM@ws!~&w8K@g~V-vrP`%6VVxmrQKocUY|dJ!E`XA=O8JKq$CM%?gh)qLMG)W&M2Sxv7J*TydC-D-w*PJZcZ{pfl8+WSE;!Jq@WVjg8*4GU))i8%qMlk>FQh%fP0Jm2m|4+A%={3P$w}~SqF4SuE|*^v^8^^wqe2oo++sa<sxAXr#g)1Jm73x2*>R#CGPn7=&ttQm-${#0J<H<5rj&=?39_anF9~bPFN?y9ZRPfb$9<)B7Gw@63id5h2$S#f2O5HoJyw-Vo$R#ZgH@|eF|cjyNqbDGy!P$BV_EAeK&{7)D!5bV!D#xaRmTZ-?$?`1=k5YJY^02;8VZPxGeb(jlIMytBCjR40_@qXQiO1#C7k&(uX2&$Zz{wm6b9g;YG%RTKkUP9vCRC`_&L}_A_a5^e5Q%YG3uN7NcQnK0I;!Z3(L?f!O|3lRIN^Ya6j;bNaR}z#AZy9gShk>$Y>Pe$I*S$5ytOn$};Uf2;bu^?<rHHx>rT<JmXt)jPSU|TV)nN(1+3Vti}z9wKg2v7|l>fS<C$r1XRutUK!a)y^Qy=39Bd%l*MG>=sHwUll*UVZV4?{g1(Tn`zZl7&CPHhD7!A0rm2k}T1$QZ0M#unl<sDr81rhPiI?+_m9sJch+@0yFLkV^CDK@mnjl(L!h(S(%xK*Sid6Z(#-A(u@|t%GZu=YXbJAqLfbr|w>~dzcZ)LC327mlCbY5Fh-&CF?P&<2SRtM9}GqgTJ0puZ>QXeV0itY)aVW`ai%ZDQsdq&ODPulr`p`QYUzi@6C`7&LT<-_DsVGE}g0He;nk~XC53;$arQ~?Rz1a1+!!z`u(>ZhZ40kLnJBVL59W*PRQ0$ZjB@WjQipVdhaxiMwT8AqFo;VHB<99k!z5=zskhKi;hFelINj3yvJ_Am)fSXw2IWZCe|@EVKs<R)sSu0n1*(mNcVmb#nE<S8ght-&G2-+U0~P|P-g*tA~wC$Bi*^Rl!k<Z}rUh?DtU0#F~fd}`p`@x60*s>MlrFX9j)MU*And^bzXDlpIa+@YhbYbDcUhaS|L@B?5}u1XeUi<tU8gTe_gFX`C-m#JEY7+yG5?6z~~4IAkiFs`hIpspACYZ*YcMD!U%5v!ok7NE2+HK1AP!^#o~o^^RiY!#ZyA{Ff5ftM@#@Fg|fG8QQmv3)84T{}TcUXn>EA`8N3CvSjC7YtH&QvFk~;2LeM=Yc{b#cGvIvL1X$p#=UY0KH{-h6}k>#R_)b(&Y917Xtz@(%_-pAhw_AUF%4T2j?vhEg~Ygw|neZTBnGlV7hZ}Q%WtW<6_n!(!qqQxf(PjH?H*z#(<0F7&%XXIFt9Vh&`UV;*Gc=Hw<cu(C6f4ctN@pUJqc;XH;osfN44GR<LJlX?T!C0yH#Jo8$Z(r*sU0s)Td{MvNo^=mJbzu;VGb$4mwowGjdFUtLYM2@FjFJJl1QK+?j?7dRm5MH#PYQA>wFEnXJlIDo3st_~9@NSf8aF$eUK)*7NHTE^xh8pW~N$*W(_1ji~!%8$W%jN($P`LB%>)6TJs6F58Ngf*JH=&aOmge>pEBllWrGkEEb_e9}2DFFG@p)ogkN(Ti)EsTfMuU+gbl!_0Un}aii+ZT9Z3Q3g28i4X61~ZP(XH7_VY8T&G{%iKyY9UW0^ypEqsPzXg3C({tqQ6M=;;ENoVpWiUSPxpiiXdF3DJ@U6N*$vjquGLDM=jQ81TR6BltYBdQ)#`qCTLwlF}PA;>s>GT*I|PMM&l}Tr=gtYVm5FR@Fm?0$8=(SDMMrmh3P0ifyBT1i8Z{<SI8d;0Nma4*|L`awcz2X4uApk#I4j<QD>~)M;uN%tc|;ZzEg`BIrMa;E;CpGg84__1V7rQ%-STCB)C%$R!WjmqPI<IPJYRKz-hkpqQVM}L}Y_2lXXcghpQ^ia1WQ~JNH_>c4nHEOQnqBwJ_>lme-+ZN*=A0GL~5QKO%M`l`zJZagG+H6Zmt;TD^&Ru24Rq9~fw)dSUI_Bj#39wqU2k@pV6<8vG$nB5G4dm%va-Z!6laafLH;p{bsZ{ght?|BHz78_nD}9)ZDhkDA9kU&+w1Lfp%3VVx7#@^5Y@;VFxVDmIe$bGn6sOpbE`Cdxy3rBip%LH#zK!)5_$ir@3`mVMz#tVr~VMogdu6Pxr8Gh{wsQC?xO6{l>}A#g9i3X7LYp29PM=urY1?PagAiTMG%504hw#5~1~O=Kw7FdMd|g<{Jn5P)21C@Te80~fFS?k|XcY&{{HD_@8U1AsolUXjM+6ff{cfqNJDZqVm0qiX(^R8t6)iXzkc`8Du^LW6-549<iIG0WHJnG=`JII|fI!!>FBWn9cJdqh86FA}^azBy|L5^W_Q_SDGmug*;DF~V~j-<4z9>64{I4zy!HqmiWij21uL57`X%B?&THLqV>F4hT~RZ!^+;ET;ZwbTb4-X&+ZDKY>Rm7s(!9D_4i1vpFr<6uF!FNb0Ea*;!e=3?l+1ALz;3G2)nJjv<n+o^#Uls;e(Wi!RtN?(jG{X*>%;!oApBOF%OAD4jaIFRmM_9W|LYU@HL@JFsfg`N=-8n+i@k>u_kI!L<YS+kr<7KdZ!sK03!+rA8Zq<W2sNvVZ|M7f{_~e@?MoVI089hSj174vlq$&NCerUM7`pBQw!>UG5j*-o-XC=dNv0P4sJ5AvwC~)o30`=fPESg#jIN40-xKmVVjs2+>A3=oqlJz~ogs5kmXbB4DGm;^=wzGTS^T)zCr*nvQ@}n!E!kWc9=R(1LRxZ`p!K_?nBs(X2*|j^DFpP8>YqZZ*tPD_H*#c8Ef6tTp-`lu}$I#ey0!L>9S&>_2b2Pv+fi-|mx{w|g>Yk`y=o4O`a5P82Wih%hP71;{INT8n{*vy49{7~kPBLKvJWMo47DA^KV;-{2-((Gf5ozpWC!H^h0sK7vn8Pfh}p2OM{NV?5kJ88M)NnU_`A9(h8fAM|s(P}s*``_<v#nhkG=;qW?<QP<85ox^R6`lj*YU7TDLw&lMZFMuS>R=gK%*j&@z5D`ku@-*0k)WJjBoUH5I-(xdDDa3j&JZ8L<ewq=<pLxoXyg5#Max;ZH0Le7MLKZF=p?>h-ppjAEJ!sSXuL9$6)Eo$YiR}@9M(;+Or<d}Lon2or*8Ye|47xdkDQdpuKX}yQQky5c1P}=EdlY}XL3+J<7EQAbQ#K|N5K;cK?_0b<<TXdj5~<p4YNS{A8h-s!^5(fPjTIy2vFHEPJHTgUPn&2Y;aOrOfiXQVq&pBCKa$Q2nP`ln2J|SgkMI;)u&vSDg&Bi9ZU{;93fI9Mj7mpPu;?PDtbrb_I8;9YB8J0ffnSs%r9TtGK=Pe7vTWz@-j`Vk$u!LR)`ety5AJ6VWCKn(AC?7lVEC)ub*lTz!Zb6!Uf*~zehpX7z>5L-2&+$!aMT43K5wpHmlBGT_|LG5XIJL2Rmu#_*m<<yYVtj<O*pEC^TTh~-%YcZS0BU(W^-X_7RZDhR3f(h&<RUypuR2Q|Dm6P#f$T^T8^pl4dzQ)!plT5EkejTw2_5mz3<M507I_)$pzoq9!(y=Q@YBD^A_Ald?$vE|L0<9CoyOn*)W=t0l`vhTToGgiBR>2NkiJuASQ)h<&ZMzI(o3YR}C0O=^gk1b#N&vK@!+KD#2htXRv?NGb;zuH~9F4Xm@zTtGn>kEYQukBkj)7=;y!$s^hMX?lg5GE%*GSEAow^2`fiHls(&Wt!f>NQm)V?yxQxa(1sf>gH<Ucq_+Ft+VjFyKtUY9z1iSqE({0Q0`3lAyn^(t4M|&u8%1FV+DL%eeHv?cckyiQPt2K&EO{7}s@QGp7oVB)5;IzKBN@D+51%iyR7(LiZ<RDKk#oR+EklH4u0)^8p}4uba5S2!+b%t=DZ}^Vu$F3@TwgP5D|?GuW&1IslzlKDhk^lw0EYmG0N?pu(8LK{&+TM{L<q;aty8k!`REw_QA%+($n**j7F06HiP8TdsW)n70&_Fp_ay&RO3DgtLku|zl(qEt_m^If5OHwesC+vX><Z3{zw`fXS$Ff9`?K~PHP{Z-S+z!bS!)oy1TopNn8#7^oA2-M{wUd?t{$cT8IUj<L3ZZV#XeS*JA<1j{VQW!VVOB9&a@f$;KeWYOL~nFm1P<2IIdfnUAZYc1#+F1w1J8DUC-uZe|tVU>PPpwlRvly`cG<|+&1k(g3=;V@-nvnB_}{hY?wThbp;wt(f07dvS*{=ItMTQ(;7sMZQ<+b&6WLq-X|%|n5&}{3h|kLg)gcTX3K^Fl{BX$eHf1J(%n|1L=VFPjCC0OR8RFZ?dc>JM4#tz-_{(LiV}o_XsT@XqbRp%vV>rws?BM&3HpG7*Y8PcRYq2Rw)P$^vs{ku&d^S~DeY?WcQw#xu55Ae&6N6Yo9oJ#hSRZaqK=&9&ORKB9$6UI^||?C7smJ=%=w?naQV<yCa9j$b91c=lP`gc!8Fa$uMZl=83$k)j7R+I{W*{s*`7~1_Nu*maTp6L%QIM@Ne^Z$!;@bt471f#Cc>CsTjxcGFAG<TjiSw{SEw;Isw|4pcwrXcG}>?TVd34SLbj<tIor`UsFfqG?yQ}P<EYPVO;L`rv4?WQ`ErfHN%zJoVLNhb<k4G>=d5Jg_6z`XFaR7hKpc+=<l%5Um?Qz4ec?|5-=EPGj!GREhlKF!<PPFxdr5zG`UCsGC>3R#2t8u-(fAbP>&)S^_Tux>u)ii`X;)h%d`%!j>DME=+!#UaA^!=aJ0nxdUz~p5-alY75=2s#RigN>H6*exBE(5j=Cr5BQN6=7!uVe|y~a)a&a&@Vo7}+RtHtF`aD~`gA)d#!QugHSs1IG=0K`$I*xR+3&AANVNq~gKJhaR{G!-tTaIP7B;yOSe?7p%G)xAm0kVik3NfMI~Y49D;CoAMzm?IImU2I;ugxe!p`<%99-e#r>hNXGO7mWvNyI)92#+<aY@`2tB${mR`_L`-$a~djo=KDRWnP#o`i5X;r&R&>GL&iY~r<fcYOQl|r23s$>l=G&R<N*R@)tcFgXAF`2!>K#ZN=Sn*de-zy%(Fc6hep`X?@xcw6g4>>apfJu16VM@>_JEyUPLBiDwnLEZg*d7sA#QL8EBp-m1#h@h<oteU+p8Y*CAI(=Rl$`b?4NuqxGVOODh<)1B$SsY^cPmz0w3|hq4*+(fJX@4YGQ%h3alM27-Bs(O#GV$r`OZym1+jYC1*hR^RFI^pN^8h`B-cSNH+?{=EV6jL!2)`7sD5UDnl4Gi=ZP0a+oQ=@(9yk(t6|T&proqEOl>-uiV4kPnNHNc0WBDVlq_aOJ0d&HWMIVYF?$H5dQ-6egDNanaSzO20b~mgq7bDP%Zf%we`jnWE5~+v@T5SAeAr%-}t&JdxrlK!_biWsJ9WC`{y!ari_=2!SZzj>fJE(70qs6sjZGoljBy^&^O7d6IM^z;u9h<!BNtWR-9%4@Kb{`o=4GKcFAE<Y6Bs1xlX3i7&}$4OhH`h8u69)oq%@*f)5pyX8ZUMZ4j=J|vU+WIZZT{Q@4B7AD^@n0!^J>2WX#K%=D#o2kw8$0E)%gFjZ}Y@}lUow4;bBrtMDI=GeD(RAo>yD-k%i;tq@yS7v`=aJU}#hbmX73px~05K?}eYtn47#kqCfOr1D=#VwE<TBV0pKaRioWq~P#9~830UcK_OzphTEEspCqdef_CK{Aa-1^+$v-4gm>OcVJ>AVCxAit`ecMjP0*^i|-u9g%)hs8kkzH*3By40oQZW$b2G0hHF7||ReEt8-L(lQ^-a&=jLI^u82OYn<t5AMxQ$8KaOiRP}$`I$VmRED2gydc-w=sV4_SPU*^VLDpa6Joq<JQ(^L)+nHQwbIoq^tZF<HaA6qYJfe!eg_)70Wc~OK45)-uA|&%6v}BC-rasB$B{NIACyt5We7qNSHcjG&j%T%8Nj7Ols&Q-(SBnzBSpIvh9#RPqqZIipoFEv@&Bq)eoX78s=6;ZiS$(QK(M84AjK!ft60B~K-2#?c<m04^)}REKvPpbB#wv6RG2az!RV53vv*WsC2p}}RSBEs1R#P^u6U-Mc!XD|=k*~G%ks;`GUbDtdLaQ4+D2#7XE#2wc%=A#@8n0qtP?=66JED@pqwa}IJX=x5f_2&5ww9aBwv5vNxY5Qg(rMjE)4^4<e?vxdfnnuVU9P4)SW+Xnzl1|xA>L_97m-46%@WR(p7o99`?5GQ|M^gvRP$*LBc@X>c(#8J*=gw-=Kl?w<^Tb62o2`G4QpcXZxfytZ~SFIv=fK347rF2h)V34hkdBi<KBFrxKK^$OKqWo{#TsMc;oWWD%)3CDv5~$IX}_`sRECR2%KP7R{Y)Fb}4q+NYYIUYg@m-#g=4+#EYo;%$sZ)EYhoAG%}-J6MsmF6;q3pY#t-r2e+zA~Huvjypgz<ssWI30bIH0N7n$Id6Xz_sSXYAcsRw%xQ2M2VCI2sjD}Q1bC&A&-cYFx>f%#aYHxr%7A2*QZW_Es*6k)HzbqGGMJ^NP>v*L6}(a(ATeiIFB#AU6y4XK294Xu2o6puXU>fJ7<>@P>_co8ewnDzhB$wk(s;dza-xAv>W%w&p0DkUn@nPNg5PYI))q<Mh!g-!Fdjgjd^e$SyV0b9I?yRY#^8DH(h^Q?*#_iOn+C~hSyz6efeu_e_x27`Kcr2_z8XcAn<_&I@E&2!A(GRtv5N$FPsHl))?7l8AHOj~Yb+p7W<tveJ_!o=luC$K3otwP@$%HF0Iz<($3P#UixOAFjT=VFKB>BpO}ZzeYK0%BkZqVHZ^$qRU~<18#f7HO8pKAFEC8<U^~@jul(pAH4HV2N>57B7Zww$@2dcJda*E_uE+_X@pVc^?Y&U=}Pk<+ZmgaU2C)dhZ<-#6>c<f`ftqQJhe|%6ZM_L+MLc4ga^~HI;QeagsT5lh(jdyzLc`N37XCU)TV^L0aVVe0p+^MskOV?7y8tf54%PpXTHQ|d5A7F}?Nek~;yrk4d6|cc7BuP$&@lAKE?d^84;-olfL|XWkps;_KYbJ5cMK2{Fn&<@(Y&b;LOZR}*QOYy>a6fx30lnY@z2?{I8D<d>)#G6Ay%bF{rqgr#*7Hlv`)@@34;(u0822=IBAttN@1M|j8PVn{k-Gh-cc0X{yYhTdiy0$oRM)kl06iJ?p32$nGg>#!Ywl2X9-$}bjV6EEGbG4>T5JcBw6*WeVyx%bZ<+~o4>gpex4YK{zjZnfVw1x7X_;rPWT6&&ukb32{4kCankgaMnmg2Dm}wN{Kce={P@2pso9y+N?kHA6QKfViCCOsCc-jQBXjlbJ0SaOsq8aHj;sWeqle<O4G;dWQY`<OQ_oZW%@pBw7>6<xy4;&+Hh7Jqucj2_A!rnUs@T@|oJ2qrn93gNzwd8l@jTt%Pn76mbQTCEiEoS4McsW_cE1D7whuE8&VvlveMHEJg{<VaEUkG_ha*7}rWusKMA=S0G1PG-?ChZi}<d8c*!n{XvrJqbGb+YD|YH;`PXlK)~8IW#+igAdI5wCh!Y{UvP`*TYCCdam`feE_Wx2}Uq28isn4?u2o#F}P0_=#Yk3sUqNN(MId9z~NSxv@<_YR8EKwTUlv#bP~(O&tm5Jlwy^M9(|$5Te^<w}|@1pgy7}kEl2MPd*;hCNs9J&urVwr!hMI8Xc`ojE<L1sMl9LbM^?hHLyg*+g{QE1GqQx^b2z>&bZUSBByZI9^AAri^QW{QU>tlG`SH#+M1&;(@(M2jP0kWvaK%tqIc9IhqUjJsUChOTHY1+DY!8*u`h^=ow|%^lvA=Te1rVb^3@pvT?HBUx9jixKT=6_h<7e1bm%dEr6=PQ4)1CJBJIxNt33hmlhUR|@Hz_6?scYi7ipYev)#oi+wSB=IlQ2mYPQ=k>D9>-(nn7kwsS@XIk>L)@`nr4=%uUflZT%;@I-NdujC#n-aIAo;?{uT@<CF{=^Gr1HtkFz>LMEa+f1pT$U#UqP>M5Xm3MNS7W#~zg80A`J9@@Rqa220AV$WOK`WSnmvd%#RR6xSWB+wf>UM|}$0$k!MSC40P1#z9*xeUNEU2)9KmEA>CfJ%6ZiBinbEe@2&{8Lc==p7Iy$JA}h=lmLiK|P%Q7$Cv7@IXHLR4a(3+fGs>K=p9%4DR8LH&qWTf$YWewUF!T-1vck&ET23aJ)%1d52d`PJTa8yHa(O_QXoz43Tu@6MDtB?K++%K)h!;%HrLb9s#!sgpMzSuR6ePBOzd7n;-Zy+<T>3h$EWNU@8Uq*h#ZC2hbKLnF0ELn<lJ=op|@?Z53pgitNz9(B_IcAD$VDYV(e$W3^6U9lH}2VeVyx{{CfQ!Ld@19}&ILA;^PZRfEXN#ch@7Od+!zo6W9lM_GfJmUxdL${(>4B^_Y!$mR_ki;FP@wkJb*yosmLLs#uLJQ}Kg4KS8R*h73vv9``D-nsOZZl4~fdPiA)PZpLjE_B@7!}vW0^LkxtdS;TSUlZ;G)?hALkTqZ=*AS|WHpWB!3}5WszcQZBJm(F<Bz4V*yQE=UQ_VZwioArzrj?Tt=SrUi7^G2SpuAOHd!?R7lV;DBTyqf1BHRfXkBat=|pc2G@%Vp#M9KU*{49TXkbIWhwywm&ML=yBJSxip_+^vI89(06eNKS46bl~K-F~fq^_=8)zw&$!LOopY>Ft5w4fI%dTIRsegvwAK%KRNfqP-8$NwszpGf>jx|T4@N@PQN+B4^ZFU$Q)10;~L9ij3;sa`~$h1v3CKO>{$TU<&SooF0i9)!ud=f?v}j!ZsQTyTzz>{^HLT;E9zo`ctK@Q`Z?)zrz@F-=O!rZF{<6A&zl>*FaLd^)gzvid?#N(pt5($JIxYiJuqHk@3zWA}=I9)6AZ-Mlzbv<HbZx~F06xzs|s`OL;pd(vY&h4T^&jyP-FSsQAbqyGI|1*CR7#!@9T?o3_%JaWE_hm$Ru!W^rX5$VAB2zKXevl~k%YOu>@P4D3Cv|Ql-pwrifS_bfcStpak+PpuoKa^)yz9uqQrfz`yJjsfT+l&)PM35>op-vSK$GhR{_fHBjSDK^CDl%LE42(Hv?(WKv?FuIu!0(4^0{vObJu-z|!TxyERmk**@j^sM_&m~JC=*Kw1T!i|ZCDuiZ<94*DP>Lq>I|UkP+-e{9R1P>k?qf-z@`l2NaIM1-b${$P}@K7nN>=Jlgh><oi55p-<Xr8#4rU2GdjJ5KLP!vC+lZIgr4yJ$_eh|4ggvO=DF|zb?3D)YvSZtg_2SM+mApFur5<3!lWWl?M1FRC1K65>u0hxp80fVzi|hu>qGjd3hBW>p;-u6Gx66+oVdQ`kkSuSRe)&<k%kB@i4!03IwFjZQp{TZ0J#R}+KJK$r*@c+i1mY%oc4{9=a(vCeKf1s3FKS_n>8<3Zq#rCxAXwTEQ8F396b`Y2lzI+xoz{ND~LzggzV4;6&miT9}Gv$(<=9cEUhsB-E~Ax-vjg_Vl1WnTj!I6I2B2BVFSygSWhS?3R4R+QsgfaDJ@KSDEEz&WfK7|bOCo7XG7R-eJGk9ix@@iPA8gUQR=ZSn2-J*MVgk^wo4}=2^J2H6izHD!FpqCi%Ni@IN2VZqfo$Mc7+z<(JlDf;OiIp-WDCqZ0HcY#CAmW`w@ZFY%WL|^-fA=xEF|N^<m&y#hu>xAie+jKgIhKp`zxmbC!r9K%70*v0IC@qVKkIhfAt^+~g4C;~ZmOuJQ)%q97Qr$yUXWVn0&9rfR|+kjOV`)<tPNNK9C8?<nBjAR+I&&u$v2)|P;bKRO{R^~;ut8Q~5lz4e{dx1KrSm9e)jXkb&&c7&UVfu!`Tih;G1(xY6AN=M3L$pww9h|0j;C)}TZT*^#p_c*B70HrPie-_WMwiJ;w8oBHgNcjx&%8UMuq;3LMl8<SYt&pBd`h2L@(Ho*fD=8p-WM+tC2$hmu!*=P854gZg{UrF@-?Gkm4mtgM*`HrZ(71)7qFfu;M0|pdjO-AsJ07S1-oC=-q+iy8G<pK$fUxr!952gVp?Y8IN^+tHr9^D(NF<p^?tj&f!kFr+58b?`9j6y2B7st3;l)W4?dX3Yl3K}d3YAQY>VqXPVNuV{sq5sML+Rj&+fU*Eyq65wI~<=mz*7StU!!18!?g4Mh8!J$-I!!O=V7$N&19rS$ZH?2>|}*RP-Kd+LRQH6m7?FxlFL!yUBzvfSUQI@RETy*CWiHkZP^WE9C}bqBT*l*9+(=(viw4Xrlm8Qf=$w6Z|UkMGyKm4-FWbW!ncPKAA;yNosr@6(Q^7j_tldPU6x6}hblN!8~gR=`C-UWcV!M)8S{lNvYETo2WUL-0}fC`0EvvUsK4Q`kp#s@VYQak&!mX3PEH`0=Q3ST&C?QhL4B*(Gm?#b9KNJah(+up7l8i^sG?c!G5Jf;%%N(_!lJGvz^1P1#o`$0uBdJU-@teH>5Pfw5dun#VpoG?{|pSQkL*$T(pxqy%{<zLbSM^IJM_?skBDeZN7&Tk8MH()kPBhC(j3U8x7ofZP*U+WAWx-0w1#Dtv5dK#F4z6clZV?V(aR<wPErlM-^|qiLQ3sRLFC4B^3>|=XZC)KH_J|X@*&+fUvaLo7?J2e4w_tZAqGT8HLh`gZj22{T!0YLKeOy*6OoU5^FVUM-ynm%{5pZ_q`tqF{J%q?<O*5PNx4zM3|q2Ml*1E$YP1CviZXKkb6SnRiAefitN9&nTz>-^fdM@iW4usl=;9}UBPf|86lo9{@NzyPE*ypG6e*981OB-#yVK}P)4hqbQ4W#}69Nj@!bB$~E>^bVT<}cl>VBXZG|B5dXziMKU@T;6kIdXfYnp%(q0m9p>)Tl^V_$E?>0;))A+mBG0SvrtvEM?ip)0@Qkgi=cy&&WPdNOVR067aM?M2aVb{xKtU_Kj&-F(Et>6wAg3Z7h29s75<C4k;;06HVjGTZR$XO^tnSqP%ClbJbA5{^^1kS?XTF^UEu!<~CT)hau#jov<~No3_pR!hMpwdBr$G_BE>IS%Kg#SH@n?XhE&Ew)4mgR^M#^so<*<HWyAP<|cG#rQ}j<sKN1t)p#dv~q*56Qz?$RGA2rbL9*O;EqYCGGt<U#XKSN_va-X(mwFSN`ToIW;u%G(CzwcZlF_9<TSvI>(@zUx}|d^liH*zQH6_}Q#MGs46_AoRCJB)WwGK!9w$B@XcF{gUTV08b5lnp@8j|RMoTcaN&Ku1a)#LS(q#wKFP`f_V3(&GzcCNg9=sfMcPQR?-3_~nnrATKgeY0T|H@JC`xyml|CJ;%WBWiTtdD5F>_=w~I5h!G?O>==*<)_dF3ADrQ4+2y<CZ3kh+ChVgbA+r8=OQjl^y>?gnNyx%_Fq&EPb^mtXGAcgn9(r0R~k6p~|Kb*_Jw?f7F1$i@#?9HS=s5FyO8Y02RCB)ukcG7<ZC^k4y4=qfheKrQ(m&Yn06IuYt<@X@xNew||dBPM$4S9&-6YHUl@kA4xJv1C;zC3qV->Fi(wfi3Ti=G@w7tCI%yGNW#}miO(fAxQPUt^^f4M%vBuy3s#_-8Z>5d=_@Rw{z-#XI8?{tcImI9@-m|^hkHn@uk%`%XcK*?8p?_SkHOUtbEeo8dZtYs6tX!vvGOjVR9iQ~v2nI|4*Mu{V;Xw@yxNH30p;{h4cMa9@Xt*s7B_S8ahfNEQ;yJeDx$*&j*%|&<dtj{{8qGY_z#W3;%R(XP-i4wdpA@7ndg{^XA@OmFDzIibg10$TN$arM2mM_eoCT9<7k*2X9Dz@CY@@bB;YQ7Dqc-<>9}dTAPluKf<;1boz}tT|M;zQp|xkg(|b%?+oO9z$sBy66=I~~Rv;JDPp0H>im+B3$d2e<7@h(gI#9VgDh7dTW=`NN>yZSj)NIe{VSrVX1Gh>vc@>>PeoAcn^PDwnv5c(miS<M>>|_?zd%o-Cen*N5Fh70ccVX^O8KhD{=Uq7xK2JZH62kQykh5h{TrQ`7nm_vob52_o2?q2>Ij@j(mNOeZIHXbi1TVeD&Bv2|lns^I8Dl@oa0O)KP%)SVOKUlk>by+PDm}hp2MKkSrQzhLAmMyA+ySi8x6c`p2plm>y@$cvYeqvPOjbfD^Zy?E)+$AB?XNU_H+vY=SM>em<|hvxS!q_oAOJMl_;ut_N)zz!2<Fh0!90?qC$b*o!p*y5>4mg2sn2V>84%ugR3;@G70Qkt0p18TJ4WkRHp{k#sq<nl)(yUPL8OOs@>m#mk>>Cg1VTwIq6=oMyB*_sR-IB_s7#hDnU*WrQ51~VZOiHgBha?VR@p$RoS&nS?W8i+8G~hXBLQw93q%8QIMPT%coHINUhhKI_Poye{(ElaB8ZE>TjhBriE+JXdjlru*!CCGOY9(Z$Z_urrfE;qg@yPEQD({439(_{h;E&FuE<(fp;ltq0QWLfrAXrRpU@2AxW*la5-p~uV+Q?F`OED$Zcqaf6uNH4OC5|9R)JdvV~JwBTt;`ii*jI=q?ciOz<twugIPzC1$jtN$AAQCQnxvE?PHlGM@9e2l47wNy#inEV?(-)yrOjCyosS7PPVvjIXt)?0=1rgsV9djzy>9^Y;NQ;Ako$`WWBphzS?9-MD#^(B@t=7QKN{lCQ=G>?dXf1rXQ|d^1s!{ayBcZ169ysxslyC;%6^ZA{S`pK@?qT<Mf(OY6kr+t<Qk5n@Vw&>tpuhX_Q2VZzIC*e?7+0otbA4c4d%ppOez6bh!jx6MU~MyvYJs-`G3ED-`bG%<?<!sd)el!6c&V6AB`^r-JdaKRxQu%p(CQDw_-B)mE^H9EqpETvTsMKpYk#@}Kg&OdV)I6!w=>iMIXSzFE6t-8xdwC)f<X)yLaNvd6ti1HEZQYBS>nv|u5Cgm51*6+5{=`*1j2$wIQ4+b1@@bWV*}Ym)Qrf%Q>{fmoJ}KPZNBgkoU@NJwp)K8lj^B0`dqv;c>pLQq~6sgPaQz%awaOU)$`Z(08gcwPb4q`S`;RlnQc46R1ypg7D~V&8|0_o*Xom_LBb8N=MQ6S8O>=v;h8p3dKVVav0=tyY_a*)M%Ymw%oh$p*s7;sk^`sE!~Dd`AmsDxy+c;Q5>Xl5n<(RcW6ZJ%&<choBRt?H5L2(vj`npjjHMZH~E3dZ;STV{{Ftp+pi<;lpTIQDG6E&blii_>F2%Y)w2a_bZNwrh&`yz6X~oa)eXh0F5`W^%4M-Ksovp=d#e_4?LI82Yac?dO_J}ajs+r|4TlTh9I8JRl*f&$_lp{mA@-XO}!22zdy;%Ls1#Joq#+D^&<RUW4UPt65q4?aQKk20N_qBWRnC*NW!cU@DE^pg6r8+{sfo8(8<F-)Ig=<z=(p=0yrF^FlI`4=A6!VHD~GAt^T%)c)$t9Xa#?O_U)$m+PWiMxUboD``t825Gr!qF7)E#j3qwGkhGn+$&Umd+bSt1s9_3$$4t{u29rP>$UDXdr+T|su4{=QBdMz7B(?L<87`S=y>XMWgOorXnA3W5#><!N1Wf2~;=;Cw`x})b4N}}cmt6854JFrrqo8LxGHUEw3FTh(lJ}&SBhKWxty)M=3YLHzKBk0MJQ7CxpHLc<K+rJL5lydxk|?$!VG!uu84x2iq!Ce5;=-9$)@h)b9jFNr)td!QgK^cc$$@#H9|~-+DCmS1Re%503dK4EE(~ztX))(1ASz)-=D5YZ@1e{4^~kkka0Xb%SJEjGqcf{#fUc<jqqB;!x1|I$7um>+3Nr6V$GCHvRr!Qk$YsE(sPBgDcoHmKGJ53n%;=j0Rj=s9O&?4;X*~fG(f}dPaFD?lkVt(fduS_JPc&YDCK!E%N&>`O1>oGdscQjJ$~_B%N~X#j^N8U;rD^Pcxx%*kZ|0N_ZNSan2q6>W7&g@kt`~*C=3TGRhSi|GEOxNHDIrj*@4%_W5qu#nC(+7Xo9PuP0BKUDT-A_6-DOZn$p0g$%z~!IRa2T<SVqSIHXzY0WOFC2zX0kOQYnn-ojmh+ur$>vxfuzdn~NFC)vdvZ9+;da>_~vDbN`!DZ+)C9g$v)LH=vl%V6|_6NH9PWpvDG`HeUS`bHFHUu+UrJzi;_h&&(lh_l}v0rUSH1fhnHllV^J9z;C*+B84ZwMZjaRHUX{I5Crv<)noTI=+{!=A^cNuB0F$Yt7ejBPm>w&IC!Z3Q*_}u!^eR)aDj*fHSrB*^~N}GnO;1J1ht*W3`Jr?4*=$o?!-dOatD^O7$YAg@~?GPyaX#%S`BDPkHUn~bq||lyOV}>W$i=AVU5#m5dt)$K7TKegNbI8t>cO$25As7EdU4=O1`)!MoDI9APq|(OK+v1cLwsolu=&F2msA7h|1($uN1rG#|*f@#k62re&Pj2cGgm!&oVt$Y=KXL2k?}wGQ?s(c$gxF6jJ4f!XI9s-D?3~2qB|y5&x!VieHZv><)1*`M#XJyYxy0Qcp6VE__Fo;?bH`^K)@VOS#wSZ8-=qeG*@A4x!D^EsBee1lr>P)ey8^(0E0f$^eAChM-R^bG`kdWqr!UWr+7q=X%stzWO8{T7e_B9RwBdb>uf$B&k4xe+YZ%+G~#e)BChj{*OS;a{Y*Q@O$22aWZA3FHB#bD%~bot>2w3<X}{V$4&W#%Sc0aL<-R%Z@BSbUy(?ldRe^Dg}@aQI8C8})CupE3?Lhy9v(8<vpNH2D~7x&;`a{{|2D0G>2iI;&J?oYS799JCyu_K?$1vShz3Ol7bUUVDZ1IJqT2q8u&qziFO20Nbr&|qEcm5%&xax)V{Kq|X_dVwV{|e5C7Wzu+gv3$PpcY8BWo&}R)+bLP{QcT5{okw<}NN3+@cqtL!T-+cv>u{4J-Lta5b{d8Z{CvF%c9WT7EbUdLx4>o|mo>EPtm9dN*f<;bT0~;6apgCPy|#PTm~7Zi7{Qq6y~2_utm!aa;r}WS2s4J%w^~37+F@fa;7bWC;#+vz7oM;iAG_`~pGNk6;c$hyWGlf8$sfc4jmRCLIz7Vk`opR|kkQj#K8V<D7b#Vz^a`T%(0+c{Gg!x70>Fpy)tP(nWNj(1D)Hjo>H|Mv@8~?0pNLjaAEA7aYN|G+s5xBm9Fp*P0Jh^{)ugYCSe6AO#|5$!F`(M3~9da|~mp<c$S`kU<H+L!6R-c)NuBR5ny*Jq~VzeF439=8t>{>++U|4h*^7UDwbZtCWa6=JO(IdoPu{|7tq%-iTAE*F-VJA?e|Rw`ql%j}NdLv~jOTtNPfsg(g9&%(Z*pwjA1<VJu4wzNHd~q>xsqh>G&LQN2AsUdJe(6#AFgI2hQ`)P06v@R#rb;Z^fd8qWhpCHp58_OjwI-5KlTVf}x~&2Edm@u}=K9f%&1=Z^wiZz)BUNt&AG(fbcMDFq+%!Rme!?B5>l>y#m6iF|k0o+|j5qVLqX-7#5TR6rTIF|;^%mhKO$Jx$(S>8Mz_G#sVg>gcALs@S(>BgE>!pzU-7>x%vDs!o{<IDSS>i!B<I8W|nq>HrsN_m0+f(S==$O~+X^HC&YgIP)lnp6sIj&8Evm;?vp8aPPB9qQL*SwZXdEX9u1LTPA0Fev2<5qrF{%rJFxF;e1X!t!jB1AWYdE;YtDNQ(rO_kuT+UY0na{Lg5P!^aX$UR+71k#PaSt-5L-Rkj#|Yu6LCnzSu&YE$(44BF3;b9HEx)g<McCU@F0HMc3WU#ByDhFf@uI-0KKf21?bkaIxdQ#c*)uyk(~UojdLn?{L~26Q%7KMP2OEGq=$>-9cH}j*0+&UX-WuhOE~!I%N0zDY|gfd6{qX_w+6GqwgXt<-os^Gqn<y4o^ES7+h1xV{5YxgYjkjk>`{uF7b`sO+w5Odddkx?=i`<m~Qy_O~2s!Qp-)uvk6X2JVE<Q06C~Nyt569G&-2;f-N;kFmY46F7E!`*ckRUC1~?J5{%)xUAdc~w}D~mPI&GQZiTkwpKai9oCP5Sam0@|6{&CWj5nk8u$Jakal^PsZYMlpx?(Ra=ox<^-~$ecoYvnPrK6f^`FO7$I~oA;Nto^)!Y{ph`aUF5GLu531vE)Y!->A|biKXCG}&yfrk`ewjV9TD^l?p`uC7?i?+XIHaFGO&UGb`y^?xf8<BJ;S=ZUj<Sd>qs#W<|9P)DO2epV9y@)b{Lvz`#@n7YkQ))Iwk-izFbB0~K_1Dbfe4o@o>!}2w5a_zot8>nBP-FGN?J+8U8j+yhI+hS|pEScpIw~E#NNXNOi@ydr|mLzNpLS&jEGC|^9WHr>z=l<0LgrK)|JseWy?1{d;u)-;@<+|M;a6ZRo0HRSBB+f38D%-V6*fMdVHwy4Mq!XwpS(!nm->>NJP9kN|;>Htf9xTu#k24-C_c9u}I+4d1MP6=1lO$PG%cfQ|FL*#$6`DC|>V2XKH8GI1kp|=Q{)j=7M@i*U!G(+07r8<(Zs#Ost^|*Nd>mk)t(I!JHsoh1;Fu8_yF2l4p_d4EG^bTks`b6|iOX6{Sq9XwL(|~up(n(E4g5&;1eT+qNYgs^8a?D204~6(OYz>m5u<c}j>dzdSEwML4qA_;yAZaxu73KL@MYv-;B8Sb<~Wvv$p?*vm*A+r1C^q!^yKax=)%laJN@@i6znuSJjW@9yKM{MElHr?W8zIL-t3Fs8eZ}DFy4T50sv~h3GlixUYi^e(7|dz|CRPiP@aP3E7JNPZ+>TjJ>b{;VL;%zoglBM;@|%XXssnxf<e~^<)%@w<$$5-=#racWdSkUN6Sl532!ZMN@2YTxOvRY&i-XG({+9(I7DEa{|nTqK9iGBR-4G4x+PcrFR*qNkX7sq;OM3jAjvT;nJ4?GXZE3c`9tE5`WinRSXSU~X@RaYhZ$0q^7-f`P1e{b>dOzq=*^N=Rsxq9@eXm-WdSrIpATJMeH_zga7o@{3i>7FhLg}i#3X3BzX!N(8uR-UtWi>r@Pr2U^jG90(<V}K#7)rYdo>TcbHo2WMD_7j+N)x0^A@+#k}Ws1mzbujJ6)>(-*B$J{^40}saw2CIbaA`J7j>yc^8Na5l|ZCtvkA%hTtiPuWUg($qU}UJ(9rhaV)g{bwZaCg8VIsGjn|@Liv2yIZ)bB0Dr5$gu}V-lM8xCkmSKIEcHxix|{y4CKW~2Qr7sP>XPHFb{W}J>RqCFH2OSIaKBG7iM1ICLo~8AlqC!qoKHEP&UB_MjyC0=#E8G}R$JPQXJkjP%KL-An9R-FUG>=$LJMb<B+y6kToLG-xm6vGv2Q}(Y}ExjOkNWWCyd+bRT-Ds#zPURevPfL-hvc|6ELVggenO#R4EpilOg4xC;0KH?b3|^#5FwG0<vM=wY#}iVt(Y(EP%Y<dvEYC<`WX-O<xpV?R#S$>*@n;Q}U-(xRB4s6PGkWgeAsW&WnD_dBVX11Y8;K{55F*EBAeZi~Fx1fI>%&nNywNf24TZ4lCS=&UAj(X;uGH^Dd@Rx_5bo_xd&)=W)1tQ&(?c_2FgP1?-Xl=6kO;0F#pgvwqj109757QaX~|&d|z|0pLXqi<v5TZIAhnR{Y?*_?8tB5s`=}?TKrfOaIsX;RTQYi2%9)$(nbQ-9|Ny@=)OOK@|Y`kRUoy=Em8WvsT39RCe^<Weky9b|brA{!e^-O;zRQY?*If`{qV$>d(lDoDDO_1{E9wngbt^5st`nvub8CK7VVT`R#vGlX;mp&s(!0^R}<fZn^DxYwNCU^R!)`ds+W!7#A-^hl>VFCE{2Z&Zr+#eP^3ulA&cirE;EXj4`&~nyIsTZnLtsi0{p}9l5clb3DgEI@Bj5LT3LWGG)%%bGuAdZi%n_+3}(ibKkX}nYUwx%i7x5`5U(}hR)uTb&)k|oH=?uBqAN5l#*RmM&Hj%mW;W7V~pR@x3&LnzT2{0H-_EZ*1ub~pS7vJW}_!s_$@Z%^*+Y$t+;=z^)*o&2G;1hQRSKPRx|*}xGoFj*dJX(gZEgf=5n~HbPk>~B&M+CsPbG^fDkbP)ahtPheMzV0g2|M%U)V=;7d=Pru&U5pB0j>>*@_#$rlTf?j({DrJF>$QX-l#VXTW<JQj-z=Ayw`K}<>~Tm_GnsU!s2KoOnigWLdtDu7Ht05TH-fGm*3YOr8Rm67ID7^B%!g(z4q&4g@WRfZC9U8YL|2LVtllnO(m(OL#H9R&(B10b~2?{^HDEt6TFDb|VCt&)KP%BMpBr1Dsm$E31?ac5bH;1ja>h)5zxa7$`~Da)N~l`(x#da5xUpe$fiH8V{o2`Z0cYO?%m$z+%(?JeQB&fQj0CO+VvrmAKp#b8YxMoy<NSe|hwza^bz;zqq3Mx}DW;;`Z%;A7<T8R3wGY*HAcFsM+3IP7EP>UzCWKGtRG0KrHX=XD)kE>Hk{;;K@+*Nst(Ww9iUK#a)>h0naRD>g$jB9fFODYOO>iA)>=o}j4hG;UBkx&lyn0{j;9HmDmdP2;sF`RjzSL8?B-Gw?{vVua}FDP6<z?iQ-KmnBgdd9^9&Y^W<>;81#uP(&<PWYs^y5&Xll2&eGkq97L3q-S{kWf*#5tVFmPZaRmTeltPJa!`5MBZ(lB>rpL`u<j%AH!tajAvD4GZD4SLoKa2(9$mW7zuNSkzEuif-)u}aq^Xsw5l0NnhU@$4roYR_S-slfNH4f%SsQPpOsh4pAdWI77L=#j9a}tM8lFPw{2>bw%8yq{OcIhU#(z2H$W9>2p_6A47vkL_3NNyJDmqM@cx2zh7Wd{V>?L$KySK?qt0|Z_^p%6&R&r8<Fl4E2l#O`yv@Zug`VGWe4v<Pp_KZi)s@-2#lMzTOc0)OWl^9!&Ouv{AC)73@$|K7fE)pvm#HZ;n@KUDfRQL<jE~NWi!l#1G&5xsLNE!DLjAGM80rD-2FcZZ@cC5$cLZijwRhSF;&<=p4pU?IH6h2#fs0^V~tH!F*`6FiY(gUuIr9cIjLVI*bpk-QdqMFyIn1ogtW8p`Y#A^d;C$edL)Zaj5QfnVREy92O>AEtjxz~f{t6Xtq=l)5CWkk~^Rf=n&&<Et{wgy_z2KRm2l#S0^gIq(iOE+!U$R*Krf~qd?r1kg4Y<nDdcfGwWBI$|d7bzyOLhZQ$tRo${1YE4he5vz!6y`K_)2EJRk;ZX|%aTiILu7wOBPohlSO*CfvB?ip7#!!Dp69=h2eMeL-#*7;6bw~t@wQ1{al1a9v_-nvMmY|UJe#uVfJO(a0cP=DBpcVQj2Jc-Doa4Ai0Pi$X{Lh&dNFDlr8ylybb|>!5Qg&Gl>zc^3Znt3<KP+Ia}Pj$!`frNzB%<f$n-KZWihnzb*2@!DntgxKA^+q69T@Y(2u^Oq;#DVj8w?>i{^4XdBZEfMj52gI=-WZA5B1}e7*YBc}XQ1TRoBaRJ{F8^mp`Cytf!uP+bfKZ|HqScS}4WhA+l`6B7n#n7dOA!1)D$>G3xC;Yv_|dqWLwy=YUfF_cYtY(culr>&p75WL1PNK#j!Gnuae;vyMQbQpUY`^!|eKp-Nn9NaA&r*8)Q*ZJpehMsYcvUyOgk+La*^k;^K9v@nSLc1WfKWuVkj-td>6;xK@zd3Q{BH=#zrxoz72~PZa4qo{}MipXjA}eCal7Yv<%uU!(i^tWCq50OAr=gu{`buLe>6DWt1-pA>lOmHcu!?{j0q9s=Mw)LQggFMNq!6-L5t~4<I^W^BaS<0Pb5xIwp|XxF99hg12fSm-C}>$mz)eg_5F0wf@2wub>Wz^Lz5KqNKd2<u10aaqN>oiT0m5SoVbfp#@~Hn)kE0^FLwB_@*rw`FK1Jn@9Ghfbpj$fFWs~TlB3Zh#B2iKIn5z`NTd=y38DB6qV<GhTG6?^TD((+VQYPZjw=9c;Ov>H5n86A+2Q+u#CII5Ih)`D8@lxFI8nwQd33*cjjYjc7XuQnH<?JRG4e?#u&IM4Y1jEHBDcMp`rQ%X>V!`af|DFwM*Df+;Bu!25H3YI)`yhHkG+>TSJF>nZs;zgaXG~S&pAi-98lIb~^lLZTbiQTl=UwaH@_(Y5=omE&o)$L5Yn>c{0Drwx?p8M%vq~zt&NQ~ZpX(!Gz<wFpp;P*F5m*MgO{kh8X7|NSOtlAJT1{{BwF@|-;h1%%Tv=9tRz++}#nLNyH&&%vh^yfUzOQGR6xiW@DQ23GqXd~cffRR42K8c#y#%E+q7ZOr9b8k`X<3lsG1LH~QD5N}rtjwh?nCO|`-}CxznpyH!Mur6QD%@|JO5tOcbBL=zV7W`d%-t2nBbr<I-4}FM1yoI;IW2;`5_Cb(Po{2%fB**C(wV&O~=h)50$|L2@>2`{e%%QqDnUC3zK6a;E%VLuF9Jk8i<^dm<n-O@pOXUHMoq8=teigqdz8-CmOr+HnAl+hu+c)U57!q3`kp^gWi?-H?C>dTAnGcTP%lwF`+f$C1hIPUeTZ!@h=&e6HcF&Ds1TIL=(x61LAX{R8W2$sxJwBx!_b=;=;i1=g<tGgG5XWasVApVuv4tA3ziek6fWz)s)1B&bMs*dv|2cgA*o^_;af`DzT^?R}iJ|TOJcbhzJ-)0io<8U>Lz=wttN+Z=TIx0&Cn2K5arWJT9Yd6V#}|24CJYl9M;|Omb=MRl3`2m@OgYi+H(<MK`7_lV7C8q;qjnrQUS(F=>jQUO}G$n5G~4EfY=tKf(HAMWdzv0>br2rAO@pf%f0`yQxnSE_fiY051J5O&I?AwN>`G^G2C;(2{GhAN5GI&vgJ2g$PiX32`{L{eg!d>cR<DiE=1WiJ}oWiE^23B^3fCn!4Bd38tkhj-%W@2q=?~y&$|l3ivekLJN_Ks^UCXh}@gd!pak_Z*PdyX<vbEY3G`SAhbX?4r0F*rYbPfk5>$nU_(A8AoHIym7r?y;kW<bl1Z_9lisGRG17l85l5SukDw^%atj-Qk_F`POKK<>fh?)UG`NBx?qBzHR{No1FC>{*8I}=2=0OjK=aImsOw=;>cm9}l4&i3-O1ilfqC#-lwJr(cYGWR<<OG?)qasO5=v-%9siAa2p{rObYT?6242}1woW6u^HJ3OkIlFas+`t!2e+Xu;Sv-baxHiUa{0%QQG-M-&F`tzEs(&<{GrP2Z*^?d1E9d1TV4IKBsyg1Pd*0vTWH^6V9mFwcVLrTnM{5%Ofew;^DlSu^&U6k(PJxkZz<#L(+M@{C9Wh;x8j7d_EJKYXUX8p(M53>)XbrKa$4V`gbHn_#NE1CXQYo&nQ!5nKiS#QQ{|I)J=(H@DHC3c=s4ZSyxq`U4HOHSwXbaBVO%JV?2Ktk?!j7Vl8-+-UC@mpd)3u-|?F-om<Gd`olnKRA7+j|HhWE2&(bg}Fr^?m%L&TSc@ZFafWt+i>lG1#u=~Byh9Mh()`XZCFIPDz3ge>(tD+{A{GA%L(Gc6w1=nKhH{mOOEYRZ=}?SCjv^?Scl)51+_S~!GkTHIn%sBG;IqO{BnWSef7tI{0O6hoQUJ3%c+zGeR7PZ)<=oYu5f&xV-A<-1CW3yS{eP9jf35s&-LNLTs|R;dX;lyRmq7#97xz%4er*+3NYdbsaO`$uX!dVbbVZ!W3&)L-vD-BS5TA{r16Xcv%zX7@=UlCC|TAy)p-0yH1~KG?OzoBo+$-F{7i?iVp?XAM4A&TH70TzgY9Y+TC}vrGT2vt=SsZwSnO!dNkB2#9|a)2juXx=ED1m~h|`_L@b5ZJ{r1w%u1MzG~Fs9b*-sJKZ8Kpo>8SuV#i)p%6yv;_sm~Y8yO0;-8UdmxRtkE+tnqCroH;>9EmN_Z2-YeFFcDTxDxDlP9Ady0}ukzLbgoc%0H(gG4PWon@UAbw(+nv9%P7qV5RlM{?*CM6JbK_Y$38XOZ62bQ$l>|0zyWOVXO60Kq9fVHr)67qNnc<Ur&ulfl8i3_Y*tH*L?{m&IFx9>=pvsj?FG)ab&E=MuEb7y8Wqh>py0+b)tOV#>RYe1a%Oun_GhazofU#_xfP(}l7m)I1<{U^mibI?(8^W4Di?HnE0FW8uU(GW${~#2q>m^%)q})1t<hk<Y2iJ$RZ^1an41IW6J<3$X4f?nF;#TlD8MC09g}ZqX;2RzTl`ptZfLk@h9Uw;Bnf54<FZL9>^<ReD?7R^=?rs+5G&c^o0h%=Y8I^pQtOj}2FHWX+Nr?0$aw?l%MEI=rRM`|W^<c-AtKA|}jBytu)WvJ+VuSVDf`QaRb05Moj5ySjc-d)`sbOl~e$3)FI^q-0TO$mggid0dokwh$GmM3h=f5u9gNN?RA7u(NM;2v6$V1hLuoIQyvx$-5pb<p;NtYqycMas!*11%FYI1%HatC;?vcqP9WYabmG3X}*Suw=5MT#zN{UaqsX0xJ_I|BM?_GT^5sOTy(e^czSJxpkM@E2uGozH<^8DY0@l{m+&~(H{Xw`M38v_eaB%1Eh%oDD8m~!oZFl{Z9>+#C2K>Eg<lY8<f!bHTVWZt?=%dFl#gWC4}UV<qkkt5Ms)~=p#GqLXW3Vc@l6%uNRL2}CTlmYu|p0h)WZJ9U6d93!?FLT^VKN(a!|2kkk2-7nDG^D+~1i7RPvin_it8~iB5uDb6!i;_!v_VA)Zi&K;+|KbNFjddELWE;##{^p7bNNOq0c5^!kz+HH=1c4zJX=0*|~5{m~Wo;X93lO=D4<%F7gh+4%bv?trc>vcZL9$8WDEFrD?mEEISF*}!QLeH`KN9vY0T-k}XPd797a2*1Rh(<q=z{@|amx*`PD+`g5dC)A~0>2fHqcG4@S!W7rBKqsi?;6cMv)`Kx+QLajNp2Xn1)w3IdgFwUCTW>3KS3jfR#U7x3*h0#0PRi&RX2^VFJzK5-L`+`z8mmFyH<Yv#4H<n>wYb8R^%S)I1+F}-K7t4<tFVPJxK>jUck#7&It&PL?Tcvivm4_`epwaD^iaTfzNo)h0<Wjyr$KH*15hC=+w<w<)uf!Jey9eejv*V#GD}Ie9|)CJNPx?XXur~!EEPoyv#B=bOXWwoXsjigzswFIUJIWln$Rfe7;7Aw^w&_h7@>1V9W5Hp20HNxI=r-6wg$OIanH5d47IVvse;act=s3OfOaWBR^0nO|FPw{v^C~TMQtnQO43{plfa@P<HN0w619rg+iLGG_62Z|zU&-n(AA!pgJOibHhQH<vt9YHvn&fb>$7UC<~3y+NlzYZ#T7a+!yT)`H%Gnhzulg;^ITSjo*e@d26oGA(uFvnnsyAqBx~XuhS>-EP`|$DECBhoJE^L*s7x5~hnvDy60tHU*5{XfJRf!-pN_=)HY`nN>F!%QchPxoge>cbFlE|;d0#?s3#bDi=afvQm~2eVz1o$@nYb#SnG|!Xvh_Zi1GG)}c1_xnV?RsR<`)1ePh7!;kYWg5n9B}Fd#;J8X!hGX4(v>N%4Q0OG}B8VlWF>8v`rm|K#)-AKdhLM1Bi4#*)0=hS1rEG7RYJ^kPOX{QRJ|1P#iWIsG~ET8C8Khqa;YV!d&JhV~d2$q87Tw?81kvL)hqfhq|PLI^wjD^9LPOaFZ)KLwrmH2Y^jOr*5&N1B~+n8YO)-N5F1~s10a)=1b$;t!@ro^2<*iOp*t^FW48QZO_^RTIm03Cw-m*dy!RvTC+2+0j%sLQg-*Iosr)=5mDxl?5`+_0$jzpIRh~RQv+~X=c%K$O5uBp{_NyQOLq6jvA=15N4SiTnpl@fMHvnZ!ht^!QbJ4$`V@9@CwIcpct8OkjFJF~qC7xRBXAZT88jxYm@AzRk4i;^T|AJ42M?$VPXr2L9yo$L$&0y)!fg`@xLvFZ>#Fo!c%tz%7;?s|oJ0Y8ck1>s>hef~v4-1Z>(*RWKI@9l(m+V3Uu(P<F6mE@bYenOun=M0%i&<3d*4)Dug)2ACom>7oWohcqP_`z9ABO8rd>#VFQ&1<uX8)1C<=LKV}mlXk;<kY;Ye2bCMx8F{al0&;p^v5LWqgxdR&hC^+l{}fpARuKqLl{C;)6O6fXDDn!~ZU{r$R|o4)!cEXX`6L>|d`tL2c!BffA!O$vgu%mrdHq9}@@C<_oMC@SP$xZsY()ahtMyvKJ(0r&Ta%88Je$Vz8}QX9f2CI@`RN!38qIjIps&UT6m?~ftk13W&rK+V7d_T!1^PrVxil;|^}+7E~{9r+S+N)B;;jj$6+DW9nVOdx`SviK2jD!?%US$zNyz_Q_NP#`3M1TYs%A!H64_>1qKt^kjZj(w;>|2LpcpyILIZsU2erFU$2c%0^h?(;)%0SYjiX@E>cg9Qo`1;{`QgrNRMrf@MqS}1sciwPG~$D<?b^bIm-0LRBNDU>#IsWoy4GN?e|lpUgA5j+0Z`U>z+IFq_<3QU@%eYHLq0;V83MigbC0U1mX*o>fioE7$rw5g5L;kVbH5q`C>N(j57opyGVKBtr&zfwu1w6fA~INN${I%U6Ymml5Zw9%!{SRs}EbISP~7`5)Q+uCX+{HM`vZRlUErEx+SA)MZ}-<`Uh5K50uO)F=e@H;l84PC;X{js`jf1k7~Q_y-p{Aj22w^hoQcK*Z0z)H*%awSYiP?&IKcd$2_J^v#eT1rJ5|L%t_VYht?H$)!}?R4q%W%Md%{g!U!_kVQx9xJVu^0c<UBW5A2bvkVuXN<AE9kam}PT5YW&pLlP2gcRsbm_LKZA)WINL%__k1eTVwe5RLciT_t`%5Zee9p9Q=S%6Z-CO?q#CW{ZZu!<7)=F)5l5RPzMwRDcF(O7(>S5U}Ikt$F=u4v<+a+=utniz+eHAl|-u*JP2{c~o*bT<maK89z_lxsAj8}EaAFYJaqlNKh(n`&r_w!iW&|_s~2!U-g+cO=`S6!DKq{3M7$Jx__%Q*Y5_$}5M<E(gEbH~QzJ<5ne(SYv2(p(zNG%c3tc|4Din=XAI_^;;E(PVQ7iHOSBG(RkD5;2i<Mu%@|7b7U!YzSH7^vYge^R(D<vYahaO07>?1^JrkBwK{s+%~2tC>}L8_@K9Zv}$@OpXIx*KUGk*Y)~j(<=I%^gjD!rJ~GFyK@DvwVQj4(bgZBRFOJ{fs9a*j_u%c?fo)5z|MriIpUWeem1UOu_~+_R<b!b^i_`qi^3RPkKC3_1CrpI%Vfk%q!M>(js?jJ$YiUoPvM2oJO5wCWd(!W&EN8=)71n4YwOrq&yGw^{>GbwWrS$r;%1I-%Fh*HpkEqykMz>zO&dQV@XTxay>4Yt1rR;y#+VQ7^6oWLGw8>r*$62K4X&a+^TZd{gaY+UPIu7*SxFB6i1(};C%S3t@+zt}Q&RtamOZgXeC!7}pgN)DRa|v>rFjil|$exMQDwlEBRmCRXwJK~j-rZpE!A2h+)BTX#1A0_vXe(TZm~=A&D9yz6Wv!f6_%kxdbs(%kdBJ%>tpO_bbvdYRhY2vaV1wIz;1G#>Zv4%E+3&0URVx>14*TLsVd^ReQ>}L(6whDGfT?O38HB?(PU%1#km(%+0!<GB$r%}fD$MScC%g4j?~^)^lav1iW$*0_Yr9D4H|dEEXFB{|@mRzruS}<!(#`twZ{~J3s4Vw#HsZZh7+f;6%EI%3&uFsY7_+3(!EOh`G&-=s^?X7;TDt=vApN`DbQ`%=EundJ^=EC4L}?neu|+bHgCv82!IHyi_oG6aOdvqrikj|(s(9|3STL|)X%r(1kPp40B&{@nu%Sm>N8qHfBav?S4IgzugR~=5OF%05u)ZK3k8fu3CRZke;V?Qvja$oLQ6|J4A!^d0Q5f(5st<-WOw(nWue!L?vw)zD*7~{yp$*P)8M2I{A#quP;}V5546<AiNFwBJNL0C#N90Nxz3v}Ndi=DuT&O`fEtK$Ob0H8bUY5mTnLOcU3$k4lMc*)a^ai&un1m)Ri-ftd%7O@}n%2ES7|Xgs84F`!PGpfJRQ_7Ry*R5mk%UY0zPLq8bK?f~4cr^%4S_g(54i{9dl0hRHA0vh3T*)WbAMk&Fx4coz>PwofG`%w0#`&@<t&I)7VOA}163jk4oNUbLK1~A6HG8+3Q>r!$U>3W&n7<S_TdQX@Bjkc>fVUK>ta*3=4RPh?Q)p(sqquzlon&}GmZW=#T1X?^;lqeL>DCL3&YRcNQOe9_4|#>1q1>$5TufH8;1sW?!K$9>kk<ScAvLw<JovT6DQ+VZKQ0*3vwYx1aLEOMi}L8DE47a;;9~ch-Fs9ZSu2hY8!9YaKjv?X`)b-U73__U0HRx*3mFQ$J}5C%J@7H3)fXJZLlgTu8)d}OEfu*3WKZg{^;*P#*Dj~%+z2z?oa?g#)?#u15Zt_r+FgOTf*7J_uVF`I!q!_#c@Sc(M%Q#YZzmWu@8q?*V9@B72J!1rGm*>t-3z056U%fg)yWG)|$ly539nDj}OSj!G#=#|Khx?i83-UFe(ef{d_*nx()<$EpmxMj}qyOiy>q2HE}*Fk5ZpTE5E6g64nlEt|Q@FD}xu*L|kze2#Z3@!P-==R$Xf|f-+`AxFU=Q7KRA$wTt^}Q@Lj8o0h7bq2G)Mj1hq`M3~%eEDE=3W~}B`Sr{n&;>=~X7E%t^PgaKgHW&<3ph3BqKlxaCt^9L(I;D5!gI#WiZx-c3aq(+XH1cUAuj4%rOPUZnYdTt6pr!h-Sf+-S4AM>Vea60;kmC_YNMzZ~S=KBM&1ELn!L3EybT98+rr_2@*i7B!NEs^C_?9eK_VFp<yPe%EnL_?}pL3+V-=F?VD<Pbi+$gme->?4akbYl1Ez9k@KGM2h+p9x^2CMPq5@AuIY#GcLq)Q>BFY<9C>i_H>Po31B)F$7hqT#)g`Yp@ncJfC+^h<}cc70PiXF-3zK76Hi&}5bLWi-r9CL@l2Fp2XpzLn1|CvrkUI@zV=WK%kOhg1R0(Q3t+k1H`xXpD7yNSsb4RACjYn!uw=t6Qu0MXPPH2e+T@;8MAt4nj7ayJ?%vs6Af`_K~hfB<?b00v5qda;VK_8rcvC9__x3M)RoAO&f}mxT3<ADa*3UmW}4gi1d|Z)x|Aq9!(rKMEV&Y2M9;iWqEL3unW9%N0Nr`!8~C@^Jy0<n5CBKfYd6XG&n7<Q)#eJq;zcJU|0q+&R~>ukT^0-{-lv)?q(W~j0_Bn>0S;V%%QS?!jo0mquc?5liQkRgEL9f$lkLz;a0LN%d%00E5dt8rp<L5*Cv0MT6MLLC2~KSrf4#F&(XC|T}`d9fFJ?Gg2jZ13k%r7#ENL7N!;Gsb8A$(w>C9VNOFVmQl>|WzJWsA85V>7WI20-KYCxA=|;BRL^LE@19dpMZIAKig?qNh(p(ZtKukP<;FyEMidYdErJQ#*1fG2XUJ~}y{$%yUX_`Kjk7=4@rOekbP18ihbQmLs1bg3%2d`4y>Op#+`reIJA2u4K7Obv#`Kt~}xA5KB)OY1>&D_CltIx#?yc;)m7pyLbO2V}26CnVTiRpHjXdX<vv=(wVWK|C#D};g3T;$;=F+n^LlwgAmsQmdbR&Ux|`uyr@-_c#;a2flhH0zX@hoP;(eD>I%zZ$&B(xQd(jQ#qWZ&lv$ee*E0<BumW0(z&vXGeUq5hB`I+uKU5L%4fH+X^9w&%PWs*=p^7IvwIAB()RvIk9z8Yh>CmPDD8Qqt6Oqg-uFpCv~F2?(mq9a0wdmuEmXx2YzkO72!`IBc=RxQm>MovWyWEJih~rEm_`X(=gJ*aD_+N5CC`e0DJI2Bx0#W$&)ooHf60l{t#i3*5yNk(;ekJ@Jj5JxF-MMV##XIN_bhMx#k*_0OOREx{FN^ggr2W28_^sM)~IJzMlUIAvbe7nat%#Q)`-!t7Xurri`AEU0hsh61g<_ZBmj!)NS-3@k&MzD7ak+Ou@H9^4S^|rho!1k7JL!9;;ogU7`=&%%w3W^T=*C+HjggxmX=I151)g0^tw0do#^u#G#myTo1Ry9S;LT)4<v2Z8D7vWa2^vgpg6C(md24ZY_pHGb0jZ9HCIg*}ws;5vbJH*)5s@008s>(?9?m91_SR@^Ca53X&v`<UM3!36%=aB-Ah=kU~HNu?#cJIATBn3<zK#0RRB-<cYL6niNdJD<-RL8{~6UH{f-KCRA_3Nhe>ew*ZPVvM{_d?1`|r$Wy^_m<tjrWt@ureBiHsSZxy;Yw8VVlOR{`J9&QJ$XRZ?GFGZxg)kCD45~==tXU~SYdMLxM~ghhv{5K;a9so|lWpOvIlfoY#x-q`k~tXWI$Ko5LLJj;JBx|ap$94Jdqh^!<v)VDyr=h*lXki*?GZrkJFW<D<5%})@E7ka;5WNKv)^J*J9z&{K)iXk>9s|&;@jbp)#2_30Avkq<SoFp7C+4<aH{%$6+^xR?aiN7duR0@$a}){%XakbSFY;IXnbx6Nvc9i5WDvhF{=<W(!Sq1FT)JYs1uzfp&QtL+gGTyWH&ck93v&tp?S@IrneLM_IZ}ZNVbnZ`p9eWJ5b6wf_4a39ww9Z-ai$Wi~)VIYvBu53$Sz!DXcayftO)Yp<%KXq;bMm3i4irgtRgVORn;an~2IFcMbejIgC0w90&ig(#H3R9q#1aDO;tMlmp#rx2`lXJH?F<;9kU;Ki*C#R8=+1z~}3W(h!CY<7qM0pB@8r6Uh-MF6!LU9S3Hu4SaExpIe+@qhjsvaU7A8h6`WF6u7UT$)l>BHIgpoKe@;in5rgxmK#lsXipHq0>6f9^Fi$~O6c$tuBr3x63K3jqLQt}5}Q3d?o=_+W6~2_+~c#>ZiC`-El#OwAVPPBPmo-Vi`qN*aD}><m?V<UL^57~D-I2C(|uoofBl1JjO^VYLk$xbb|dKEdwFr+k4^zmDHXs{1|i&cCWPZ@8I|U^SFN>_0;pj+<edX6e<g*N!X>0xJ=_;Kj;ee`^eXE1OS+=;vl41W`l3<fe1J&iXam)y52Q>ZEcSI8&-Dl!5eU<&t2kThtiy1Dnb{yuG23p52nyuhS>@L4eC2F$Wt3YS;z=1r`Adw_L2d(0(YBceovK}Ohit6$371EV^xiV3^=E6=c`}6iZ4a+Pi{>?f0f4rV#D{TY4r>B@TpyyuHr`Oqv42qANVgJ*+8;MWjaHMd*b7H-XlVfA;e4zpbTXGy<8e8&<eaMBig0j|%gdwu^_bdBtP*z000Pc71h^lX=!j&!mXDOTgonb7%`Fy3j*!hZXHwiI;qz?rfGETX`>!6iT|&EM0es>Z$h{Fh<;_?g23-u4i=|PLTQ%p_<U2zHbM*%M%pK6vzUBS!ny5(=YQ*^v;$xeSys1Ns2Eezg<oQ>()+IPs_0=In0fOzb2kkM@h=O&LoB`~5%#kmaT7M4$3?UV;sjXP-&avPG02uw*6uYToz+4sjGKc7UCh7^0TVv3<gfCnJ%qT<Wdw%^ZzWpzo8G2>uEih%xg2bZb4Y7Gf-;!&ngSg)YAuEY+_Io4YVI+LSC5D6xc!ZTfoFap15@cQF_(~LrmXn*s6X&$e=x6=Fc#7`PpNkiEt4`fzOb3-zAfdJ=F&n3)TO@k@-q<0g>{2t7pIuJ6{b$ElP~y{HI^?4>gQWBf;ppX8{I@WC{rmZWDNtI&oKP`{og?1?I`4lz_R2iNansuvdm+T#2zOp27Y9%J`Q$(aS(rh!t-Vvp|DbWqeNO7kW2|CZ+F`74)DUGr53_>8<^Pi}D7^N6t?_ov7I~fgnvG*!U2CJl&v|@ffi^3!Xf=gSOQz1JGUu(Z!$;TB2a*``!plm*;)3)>rlVAMD~)R)PHic$h*~@;^s6PeKrldfh%mXbvk}(VqrwTS7b&}5+B%GZV&f!UM*$IIM@<M7w++?qxdur;|NG?{eM6GD@QPJ<Us3MP{%-$X{KdU*=R!^YTEfUKLj{tmye1XGcoLtj*pWh__o=%PWYW9iR`<}QJS2e?Ny$kQh_i$p=a+M@3-WgsfrSpFtyMpC!y-#U*H{w18s+~26k>pZHzN8C#5o-{$-U&MD6p$1m7?=#Z2thbMO9>#*n08i6<Nw{pQMCk#6(ywb~icly04TSVA*->VAh?vOF5IV3RI~Xj8Ap~rYInz!U{tVvjB9VtMq5QZ6^G!zFc&kS}ZP(m*eLy`@ElbFx0hx3SB{OWI@1Fy^DKupso*z!AG*(VxD|r(L)mQiJZuV;B$TYcwZCEFs0H9ETh}2rY0Rx6ASkhO^H=t1T>%xYR-TWI|DBMk3%u4ffJQ3&(6Ae1%)?i;UKq@cHg>|6aV}d5k&ECF;T&c5`^K9Wpu(+0l3FT5qv-agax~VTY-X0kAkDC)`ww-kT>AaZA~7%L2<uCYc7t-_8VA!28L)H?#k;sld%qlWc*_+AI1tOxUGHmb`Rse=C2Zj@578uYJj-?Sn&D{00)nsJNa0GKmJ5G3~>7uiYisu2Bm}3p`j{RK29=#9awGssZ`FM0rLc!7F8IaK{fVJqM;z)nz$u~<;EIQpi|C}B5}X|2bvoHpNXADtEwOL=;=2#RppFI<}zKrMN}I25DyCTz+ZcG=M`MWlu6XY*^gCQJ_LPQC=HvG9Mx#ALc($xJ}-991AHA%yHY{>!&s?xj$ED$>CG5f()KN#ry258>lzWNRy_*h4*%dZFhD&FkJuApC|K<qImaZ9Fy<Y~m`wZcIf#e|Yb2|G6qyp3-EV7eLM*>~523XU4E<yu?bVs!yv#{P#P}E{#eTJ?m|o#faa^0Gz0T?2GmPA3GVW*A+IRI2)mu6NQEdr<$PWqjbWg0MnV#GD=t(;674SmGpJg^Lu0{Qdq5eN*klilCe1m}1fC>{pV$stsa;Cn|*h7wMt+{GlEq_L(5O&gdzZ31z)D76!6^|1lUmKuyZcUv8)Ut-j63!f)gHSLj!V3CYPrCNq1g5LmS4mpnQ4gFiL}lH%e(lZ#fko?A&VbW@H^9;s?%fOur&T!#kFx}X@R!~V8O-G*99(ZY{|Br|Xe)t)?a3_ri)UNz$1;0=G)4{FP@_>7i;&J6w4Av3G}xI>Lc>WQziqiSZAFo1hT$=@(^cQPl;f(CyGR|cK}aEP4ix5HMYygvNado)iMhSQRETdGm8O<g))B_93|i}8uWl+2WtS{dGjeG+VTZJBOUXv$<L&;l88EF&Pyy|PI<ASl$yXf{&hD=u+ndUdq#T}!wL&MW@I7$<kjR+vT1ew8^IOK{w?f-$$PXXzy(kH1I`T6E5}WWjK0bOO`+$qox)_5r;m5+zzn(Ey-5#o2um#qpBFThB!!0NM_HMi{RnjQP;3yR@@}yz0MCB8n#!YHfYOhg+<AdIJA~1{Tae=sP@F4{CXE-?b8q7UKfI<jFpI(;R9LET6Ir>baSa!Bd?j$?{<0J|0jJl~%Nd63l$GX2C)cL)SyHxPpSljS$t$BGT8%TKJ<YuWQ(+9+0w8Jh(;d~)r57R3AIFBahoL89-8Z?JN*-_!9*-1qZyaQ}Jp1q0@(JXXe{B@eu$`<6DY_f|AYdOm>***fNJSK;D%+gU`GZFu=K6w64)(1$(Qf8wCt5w&5+3JhhmyP3V>BVfZ6B9yDQvmMmWlgy-)rXF7koqkd0N|)Os2v^6V;C63XJVMcZ^nQ@h{8ryhG?D$gFCXpn67;C${s2+6TBp4j5(cAn<-w|lsBKc6?_Yu8f4qlXn4rdQ%L${Cm6WkWBY-RB}xWHhL}OX`Bo)wZK}Btr9F~G{#<!(=*Bs6BVnN=aFG==dl!N&o!$n($*LU1;1oc&{xshzGN)T6&u?A)mLaZWHDc*&V%ePPBJEA8Zkobjxs7c5m^M_B3vdS6^ML03ipP;A_QDCFq7&a|M({ME#i`~3FwIQdBb7X#EqG&yj?9B1%m#X_)Tv6ESXBu<Q6B+T7YusmLX*MZt*Sb51=$P2X0Kg)1l<JVw7W=>sxOc~QHbJS>|sNzp>+tuFb#4IO{yNT;0mKwM-0ogM;oJ_k4MCq!93w-Jc#&6<PnBoyTIG95MpL>NeJsVKp-&}kgP*GTcwdCy90`lAFG-|T>|=B$-n8gc6@|xls)HU#ctvE<dm3w^jN8^VsmHMVnkxv?vRkRlC$G=EC+o6_V9+OHcLaTW*@@H3RTvW#Yh<SOEUP#9X61GeDS5n#pZG~Qou1!l2ERQOsuw$oQb3mLLH~@3~W%FIiV$a>Lfj^;eT8WRs#YlCm`MP+GD$NY6iM2VmEvV+K%Z#L}mlYZxHp^VQwL-+bS_A7rSgAs2UECEzPp=aZA+sbl7+dTRs^t40s}YlFla<G{0~jkrkq?s!JJ>C;hj7XOIaL(O#z9Birb|5H{p{M}$DCjj7v;&+)SQS5en9&Z!`ohs_dgCKXRT6GbmrQn0egop7C-G|qYW3`pPsau}BsgUCM4YTJNQfg!jpmv$rs7*}{D73n-O-@W`MI`Ih7c{VUVkAeK7w9LsC{BUOyYd(Y`m|{O6VmW~K_k`?jO*1XYQ2S%JJ}SQE4oeg%-AYO`q!#_e=+<3%ESPq+-5?mLLtrrT)6b?3|G-ogrDsJw=cID(vkKw`lG?FZD`4Z$gq7%N1peB%&5K|IJDZ{zcW>_$RS6}Pn!1610>|~jY<7}~RkkqG>$yz_#3v4j_;2vG_6m0!Fn{49LO<VUH)(tl8<X{)W?Gp%uA4}8TRKfx>@G#%j1<OMXnyw0NZCk-^=+Mdwc-ra)#KQm<qw!~=%Z7DcE~P&Ky=y__p`TUVEc={yXH=Jc=X)R1;Es|1xeY8c?BwEP+pacR)Pmo23{mV$Kc6((}W)@z7UqSJxI#46dZ&kjlXcBZ-}@@)Y`x;f}DfPrd|u&vr>ZLu}XDtTz}`RHG7DdS?2jO9Dh=s3Hj6)CVH(|8QiyoNUKwb+0_Z9u9ZxL#R}LAfHP?5;H)vSZyxIZshqGvnkluWzl<6|A&|k0BX|M>p~l5tXPJ<y{iAoZvwE+GE{_QdMyVbve96lS55;cIe1Q?{oG6M4Z-_yTUm+j^jEPZbXA_}ShAazBrF)@|T7lLLb-L6AvI`<*<AS}Z<>{6PU2b*QPE&S94$^rDknEU2RScMXljy1id&p!PEfG4pWniqPFvYtPRgHH%QUAids9atoOUEO@P)V2s*#sYb+~Gi)a<hs|5m^<}mcJ%!O%;Ex$~Yf4@{*8|>x>pB9KPo(NDSSgx>4xv1$8yH5ZcmU@)Sq4Tkz3?j`=^j=flWqjz-$Qa5izQ77w%J6vQku4S-xaLHN59djQyIUtH!Ibc|MraZC;-2sh>j<1W1e$id8NUijbyU#}6?0~VBf3yUAEq|}n7K)Dh^KXkl@yazuz9K3sysOlkuourvo0KzQrANY-ayg~K<9E2oBI-t6$Oup!A$&L@T>E~cnSQRhxLHJKt5GHF6#Jfj7Nz*mH23n3m%EHXpO#mkK8gyqgOd$F8%hE*3+`289<RTFaC{o@X)S3d#+>SD7T6l-@tQo5RE<{ima=P=EB@FNM@qo<xea5b@9Q(=6vvYnpxku~MhBEE-jnx`Ub_&FXYkiqyEAIl~nfw;vRt>4%Btil*;<7l0WMgqsvQLlMLDN&0tcf@sN00b{qZ&vazW|C_!68URdiZ`2V`aLE#Gb^8U#rYnvF3WI28lU@qT}tP%Dp3p!-qVF_9<`!HOy}f$5n||<}R7}2Ox<i`%U%aix!DlEFVo|^ju+tLk}Z-g6tsLTtxMCy9l|B?$39rAK$2)Y^4d?B`bGD)SLcuHhnt;rOaqn_gHw@`^(LPXz!(Z(1;{dz(NC=hT2Td-aQP&1uRXV(&j&vexBl0x};+%{_O%H#I82E91I5_Xd;N4lZy_I58>K&ymVxUo)e<JuX|~gJd^N&)Gk5a#V}bD7*15c^ia-1^o@2i;Bl~1xOySpJ@TYM6N@+l<+iOuS-k)FI_MY+d+){RY@ya!e`rjLJ@?&YsGUTQI87d~$;WU48;FeJmZxFpb-Xz33m0bS^(X%`v9MbN-+EHm4oR}xAwI!H6z#iW0agSN`vHBG?BeTZot=~m-A-)e0AT+_Ld(~fxEf+JY@tK$?47Nl+dX`)!IQd5Q`B%}=mEIekeMqcm3xMwh;oHX65NbGH7>NQwoaOIiVtbe25i|yeB=cR+ziFN!M==W<sDSO7c?4xMFKszkY`=*Q!hcREA4zA!V+ZzknF#gSfe7<hHV@=*`iBwW_vWotyK>7<i!>hytC9gYlW!I$Xiq@<UkXWO@Nc@iM**QO>B3r*@-y>Z#U;)|0-hzC(V#b*YK)XRd^_!6dy?dw`|2NyF;_y$yt9PN6Ap79JYvgNatpW#|f*tIb7<mfnf@7K`P4Bb=xJqB1rtRJw)954fx#&%JKp*r=}>+_UN*50Ah_dGB-G(Qs84`eRI63ol}k>G6~`qCdDDlB*HKcmrJ&+KVC7X$vq$j8HmJthR3t)(!o4nk$Rjc_eF-t4^b5=#YmJ<DTeTx&>*VGPwDnSs;1=f7cPwW&S?4jk{r+&ChOWlipa77PrNnW3<fE2X`oM~0iE)lnml@wsFd$z&Cr-LZ)PC*L+4hHT^kS5;aR4yq2#&FY$sgm!_&-eY$|xOUwm^In@q!qEjH~F#`K3~M#+u=`QXo#SfsZ@EJ8Xr8Ac1_F!;>|t-Q=|%ot<zCa_4PqUUp5dHUq5VHx*o6S1niUL-Z8^l4(@{W}~?TV2*LD*o(#{>FSLd1%Y?3{|HAr}G4x?!7=#l0hvQnQVExzb%b3&OJ8nE}#tdXAKzWdrQTEj(8iDaqIzIk0c!2j=(kb(#>pE<@kMT(i<aCN8Fpd?OxrT`ej3%c&@V`KtNV6=DH?ss=W4VpaBs5t)~s4U5KXldjZ|Uz)U6{I$(2+r>3Tw&H%-;(~$m)bsByDVok;dmW8yQem~DG;R7?dVw`AZ%tkvihITzYX!jr1pb&v71|=oGbmv6owsbO&idUP<XaRMSa?O^fcpACmZecu)7CGbN_V?R-$oQ}S{gG5~2$r`!$)dKBU08)M^9RaOR$F+Zhbj$Fr>zlj6gEzfP`dQszebvA80i?Wxl613QkRbN-4fepwavwZG{Tc;Sy&$bPe^bBN~ztnsa(e*{#`&YwDL6xw8yimmF=MLWfE>ih&c^6o!wh4r12T(G3Y+aI$r+u`UaQZya_Zk9X8J;$%DxZzzBs`W+*Oz3I~OKzX&=`9@9Y{Cw?`R?50_$LSwo$keqY*$tT;Z_fo%c0jUHDTd29G7-Xb;dCZ$HR+ne7&P)%car{vW!3qN)^-ms!4f5=tuUN)SGynU~Vy{!(j)I8<^j9SEE{i*PLC(Mw24a-AdeTG4l2yx>56Wi=GWx1;;K>9BrU@*rOr;+e-+|5%jb8=S`==dT*ESE*x>$M<8ck|l+)7dsZ=H47+*z0Sp078Tp3TsX)@9WsQB>9C+PI3ygh1x_u`ZaKDV2>9G9cffS2zEF7olckuA96bp~HN8D#ZalobDTxXlG;5c*S8;OQL#N2^EDg4=&Ghm$ss7Eu}6D?07)Ve1|HlV8FA_GfKs9QBDh9^MNSCoE&tPb(wv<d?{VsOS0SG4{Se~G|c3>oL-vM*6HGe4H1KHH8V)J8ZQ`|A}dXen;>ua|8fjw74nY~-NWT`RB)r9-^TYAJBz!hd572ftye^n0}=^7+nDWHSWM4bN5P8*g6C1ndY_3jYnWgD5#2c_?cL7;WAA3=6%I_qks8hpGP38^SxfV@D0Z-kx1c=~9gH-NhgQ3LbAqvZ0?WI;r~BnIFg``$)K#1I<t*Xbm$BY6QsR~}7%xLg**kbA?uD5SkYppra_@?`w~5o0%js`y4ra^Wol8I)w8#h#AEqw>*#jl;1Apif?n%$hrcf9CXuAztBf-GR{2qU(X)5y@576tRQ>*waOBuTGfx6k#bcY(`*4>-PN1;UZ7aa2<K{@_P)|huSGspL;rj7>TfZi;Im<~na)^*mQE={ak5$8eCQj8c!(DU7DH2R3t7`po%<$l~(9nsWV@vaYy6s!U74t(jMGfYc+1Yd$)&-X5y(eHEOYQ3ZhoEk@~(Gt)(L~jg0u+9Y<>}Mgx+op;O5CpR!@9H)R6C}Zfm}4Ba8F2B2*Ux8^|Ku^qiL9!h1OUM`pn`0p$mg@>fIOSLv@S_hKbf|aqy+9jZau}6M)`JUdh#8=`B_F)hqq%*f*fN#KZ5Gw%;YTgnF;4`Q?uNYn47%30V($w#kxfxZ>dbQlYBPHY3lN1pF`OkDeQ)3Uxl)vl5^)skkYv|s=uU{C77fP%7nMnT$3B7R<xyWu$7k7Rl8Ywj}*eVQU{+XMauBG#UFxd=!s?|KF=@xe)uH9ZlckuHF+MW8LQ}fG@J#A*!(9wjwD&eExlxe)OdKmT=oEE$+cc?Bqa)lEDVu8s(Zj~xd6)#B~mX&&`3|1M#2`l@Ax50HEDo~Xv;Ak20ftEn*Qwydwm8OG@W+g9?|l!z1_)9x;5HT=RgTIOk=L^tvo7YLugFhJTl=)WV$RPlRfUvUe;Lr=~lPw%veMf2%rT~5^fx?;Z_4qr?BT+%8JYq*lZ%7J}#+Mj$Xt%2><rjM?6q=m-Qu+!ycp-1StVAo7aMY3O*fX;S5z|GTJ{H)52uK*O4Usvt_@=Z90PdmILoYFMGS>q%h2~?UZ{EBTg0eLqP{;@CS=sd&TQDh=te$uB7JcdyC9>A1Lb_`@qa=x~z{uW%7{(^}k-9e?fuyLaGk~FB0ZVUbl~*y};Quw#UZs&KW<`wt)jS#2Wcmk679%)@%u?+E%0*=9Rt@0j(tyY)odiaLMw4Q2b0WCB;G3v^7H6>X-J>jj2kNM0l9_XP)8NP?ar`g6?E1g6`N4vM25b<p;O2t6)>n1Hd{$VbT8%OZ1(d8^<cfA;BgmU)^EYPCuR#r`#VQ)YDnd#Hw4n5dNC^q(5*v#I3A8nclaQ+exQuN(J)&(&5xw1Kokp3qjUr8ZFDPv6GB$S>Tajv)3WWu!;0X_8r`PufvA#UoNiwg4ohy*P}o$=QB}bW0d31hvM+Q*Dc;p>}walM~gG#m1YWP_?-wVmD?#66<Dy7nyPL^#i{Nju|dTx^Yq=$fYH*H=TnUJCjX(}B7(ZGB`|v+v~q?XTBWI4i`n7xm^g5Uie=M(6)8Y#iSm(QHg{jdY?$i0HI#1h;q}9#1a&VNnM9{(WMnEU>|`RlMKnB7y@Rr~*9tuiIRfn=z-wTK*#vas3M*3%J}?b&x~f&TOq)+{;0Dx*Tej+_w&cH9dX5KFcp^SwjjI`&F|`Dx2-HfBKno0e!K_CRdCh}k0M8)5*=C$6!%^060892UqAK(F32)mX7RSd*&?H1yK7y}lBL+-0AqX(&b{4f=ouXKn)2GB52z1uhHHv^`8n;G<231Waqd(BCMm;vwdHb!0XpSb3CGK2buF?GNs9I>wH$SD7%GbhRlf7`fuU2fRC}QrE6HbmSm&b%=)>&jxzM9)=p8p;>c(cV~jh(h9qXNPquK|1UvvFG+?AXlt78x2btfe|4g@|=CSVlsL>ceBpc4`x&C)^toZ^XHmiL@+};;%*ZO=idK!!c?4$iU=A(&8eLJPdNc&xW<}_L(TihZiDqW2u-NfLP4JF&Dm+1p<wltFOmd#cRM0_O85?N6$8ki`AhFg`~O$;&kb)wwB<J5sH6@Bh9TG&!mBkyhp5JfvnO<wsBx~t}NHhc&cxeVsY1B7S|x`kd=4@jekt>?*Y;<te#xal9h`Eu64N{Ahh8{0aG%Zi^;WX#j>dz=|_kzabakbs>N$*yvhS%(V@x?>xvp}Id$@8?59|AkVO-8X2HZ|ukcuiGxmQ26`ijMp;ABl=01kctM!q9dsymIPuH4UZ})N%2a`L>KXkNpl+?048*$tUEZ#j(D(S+bO+F;=o+PsZ^iM2za5)VFTfBjwjv0rh^-tw{f&05a^L~lK)RxwwLZUejq96(APFn<Geox*A9Rrjy3O9mQfTkdiv;UdilVw$%A$k+aIZ*dY<u+D-$bX+2{4kB?3IxRQCH3=n6!0pbL477$5?nx(7dOo^g$*!g_Y~a@Jt-@lZGIbD3G>!LVp0`(vZaOzpgUM0j9=8zn$7C|wQ;|fIP0yA-?5^NQ*wMaBH+X}aA!iJ^oUm>mt4c`Fwsn`Ged95XQ6ODixyddKm2x1K0f|+V&m%cLCqrt{67J>emIMe?Br4mg~xB3P-{*{K4v@5XYBQ!yn*RpwA4u)q0au`dpTs`3Iv|4i$y&_dPSwr=^7q$OIjS&yWs}roO<fW*17wzZy|imrO}2O>*QN7=POc=TD%iXftP_>;5UD1e*&reGyokG`cT7*1<A~OM;Rc5Wdf@MJ^%%D|Dg1348iiXsg1|pz5)dY933*w2m9*|$FzefJd&jo5}NoPL(c^=4q1Z(E}AU|f_bUNlX)Y57DNV}zPd*<pu*~R{Yd{hfrN@f2?o}<ntoa#B;on3Z$&5!da)@C+;$UF&NjfuT7emNk@)zA0d7{NK_iIHC!Cl!OOzqbtt^vZB6;1JI!NR3*>FfJ__YTVe%0UTnC<Jvc8SICF-94FUF;)%mA=KVU@Y26!uWNy($2r$ph0v9{rR_r19k_n%>-qzoE^O`ZxjVBHAJ>tf-i6hjX$Y8ekLGATokhN64#eS+3DZ6TJ$b96YZrM;n8{3<-vv$L&GQ$kOhY99jho&FbcmGsC`)dv{9jexrC+--P@QXvzD9t@oeM|*FWrLD4TMU1mCO_Nqq;1&{8`}(U({jkFuh0Z1wUYN(LmEmGB5HcjBubRS^ven?zImx>T-+i_7goZ4v?IL>T8o&ucC&AqaCJI45>&3)KijKmVO_e-(1oaJ;`ZZ@~=3-D_29_3veb;|-%zhwh|2hoh63Y_Sb<g|GRC)oYi5Ep_5tXnSS3rVbQg&=6~Bqo$=i0&$y;!K#7pZdM$hUBzUaPS`@OOLZk6FfNiTK0SdPz0j)tXLFsi@k0nFqL8$9#<)r9=-P{g-`lX^ckJW%-ke~s=mmqs>%i%M#Y%#Xc-6>O*Wgaq+f8gvtaSTZM~T^@OZW!>st0!aywm6%Y|eS33$<ZRw0u=PkNCW}z(&l5!ZY--hLl5{IfQfVL)w@XHw>~>;~d%+E~C%;G)eAOVM<}ufXB6IschdGt^afP@3^8w5-V-mhr#oe@bwM`IZ188X$z9dAtbn}-gE^D7;d{LoUceLAd8yAZ)1{aP*!fOh@GKv$kIO`Oc)%)W8xJBRX`&esZ#*khJ&W$Bhbi@30E{&j|P%$#*P=Ge4s#4rPW(8LmI{~hEOM^uw6V$voQWqkcZDfJ|j|jc_O)5Fd2uN_cTgDno_7v5uaN9g8p3>Bn5ugq{5=ct}{2dX*S$Ijc@o2x|O-&?h|sbcOkeLo6aD#;wG!V%-?a-c_i#eZJDsN<a$itoXYswEo>CSO|Ba{UlwLS<RMb7>rFMpQ3;i+*JWvt9MKO^a3_}8W%t4naFTl$qSsZ;XJ7*;?kk}R&HVH+Uqg^VMoRZ>>Va-N$CsL)u~+@DXU_KuZi5GisR0*CC|IZ6i|GB?Gpx7pPg+T;l!ppb<#4<W3QKO-PwTT{B=nHS-;-Ub*1u8}yT`*>xSizdsk17G(>YJbxIN73DSpI?xTFuke-09G%RJYaw;J)!&T<fc7;;E06wNU$II#*J6f#H}N|W4AA5c3GK7E%ghs$N8-4tO%Yn-;R{iu|I085bv@$%+4NghCQkCKG^|0*8AGU?I7?fKeY-^jxu<=AQN8*WSN!1;zL4BKlNuULC`Hb^UY?DYK?To%aNt~IQP+0eC9Qy`xZ%05`+4u_OBC;WF9KGY_3v@7j4sHHoUG2WlZVRxC`@zBBFJ-L~G5tfgF{9C^AhkP|aF~6P;CSrGg?OTXXxAq4J3#33;@<W$<O`150<W`<9HeKY6o5yn~epC8bl71pWVp(bF44AU^$6ADRx`hacPiar_#P5U$d#%PFkg3TZLSz8Qkn*BTiSW0$q|a?{XI!5};+~snhkA(ihYOm|;JI933G^$feBYF@+~a5>Q6Om;9@Q-(R7F(s^S;z(@uI-$CZoIic*{skV6u?6y*iMRm={8A^E2SD?TfV6o_}cspH<*wzb(hTiU)c2d!~|zL-wBHcPe#_n>FKdGl&XaVtD9fs2nAYuZHvVk-k^En(T=W8vjboyQ)q!o4AP`apdcvndJ?7=n?Aa{pn6Nvm5B71#IT)4K|+0JSxyj;SXnt3pr{()s?`8_+_<gispPj0vw`lgkG=_;VfPEMS=_=5#eLp=6hZmG=x!x&xa*C*7>oUUVau$-&EmxBO`36yg-sb_xzY2N)I#7MJq~LU#RV;%dxx2gDg(-vD8G60`Y6doM#X-yJ{&i=n5&{?sh)M8pg+oE4;lzVP%QRVFm$+pVJc3P^k!&*O@c6+SE)%96%O_I=@3);|5c(t4UEcK_-<y@a|oMm!$qdZ4X_EMJS>G*&0W0oXkME$r2&&^c}r0c-0TiClTx=j&PT8AxNOc@V!znYZ2o-huv2tBSAo>@lao}Mi}!FBN0rKrV}8Z+SX<pQ9|<1f*7CBuqa&oNhM|_2plt~1kBS=ISptjPYAb5l_EpGy?2B|Sql!Wsf($>e3f;TmrPPj&Fm@@u8JteWE#uUrmmNSYRTZ1V{B6WGKPWq*F#zy+U|42uGYPrg=jpSY+-UL>j4W07+E+~IF*;a_=>uEC65s%WwX3LhyK;Ps#a7(e_X>|ib-ER>Dv+%CD7b6WMrZ9h2|$>)+vy93cgd=wpp%zBJty;5bh+<-a@5(ad-S+q(sQ2IhI-Tn>H{{bL`GcbfDd&@_?3uV?=DH!EFt=#e)6A2kK)AXiV-7usb)%@3mJYv%5qZ<E7d{zEn2EVb|fgEbkD}>KT!DMhml05{Yb&<U29sU%sy0KPE;@S5`}a{fo<VUi6}}qpl~$>0`+nQcA2Yyd-Hly$!uq$?u{h2^%wdpRc$FdmWo#bXLJhVQpN4(v#|csRvY`5=%AOT&E=VJFEm4*D&PQr~Jia>&Ajq#88y--E+F*1s>?XS5@-;ZJh!4UcN>_kd^=`<nMTOZ3X5{AlK<z%&Jn#s!vs8f+ArYiNV8O-3rnSousCIHWIkZ$!UjLpwTi<WDJ}HT2%R;sMIHRLpGDVIvP|+$5NNwUuf!?)SWrDkz`qt9f#vu|DPM4f%JqU$Py!ZDqM>SsgU!yUq<ZYo`%OBG7waKSwYv~VA)Xh4nc$Wj)uRgBoi}8_)G>M@3|x~5?L!rD38#`?xB3)=)Ob^IXVn(nxJ^px@%w_qbVZH*!s>fJF*eHYrX7v5SYE00;D&jga+_Xq5*|wUbgP52DK3d4o5c%MaRH5-ldsLgqlxd+AB=gS*%aj7D>mc@&U2EH%!)^MGi1%kll39Pgby4`jEFJN~bbT%I}2)P@33_Vl(1M+c|AQKPR;xQuL&_J#ZN1qnrqrJ{EETQT+AWiH$EBURhs6EvNHN|1Wcv6O%?cXY@{{PQ7d6_^oDG(>fRMhmwH2UNpN2n6?IpBu=B&Pb=#t3Ru;znws`ZdbBfvObChSc6K7!JvBKqtMP!wSrk+hGR{a4^Yl?_V5P-H(HMq0U>)kdiHii&IRTR6t}|186{vyFJQ`lHhQ8n)5JH{|U&TzvlT6SW8M#zT@!E%~i#Hckk<7@f9vuR#htbE<QZ3nv0MO$dGyJ6k!)f4i@ZY5B)&BrVRRJWU4L^$&E<juCufL>V{xVFLmA*HN)L)7(upZW@Lvmn?J)_@yN0&K|6v?r9mLIavxAs`U&~iDy+~yx6RRelzH6W~?MU&(mJ%`+n4hnC4?wWSdi{ZV2lH3hqEzE;l5v)8GPfp_6{P3YM#|3au6xFtKK<FdF^%J(PmJrRobS+-OKs09ODQyGL_AFsfF*0gk9!1i<H0C-7AR4n6xIgQ%=@;tA@*&X6SteKq%)gs^1~2l|MhI23f<JwqO~VQr_<`3N_{!}9sRUYjGp{(9ex{U<3zva0oJCteRp|jIMaT$+MlfR&?viN2FL>m{HW@>R^urbu@S&(!YQX|wgpt~vFj|eIbk6(2WoTMV-U-dS4;Bf-rC9~|*dM9sF}T@y3Z_r2R~5L!*#LeBbY1HeZG+w82rAsmPu1V1!}UUCu<xEk!7kA(`QbP(3grZPZtD~1Ty&WgQ?sM9_rPqJ)FHcA=t+F!>I~$w1a9YBxw8Lhk64m2jKrhKi6H<R=wAl}CR%ERPSz)=>o-mejix(bvmmj8x2~T5kBqgL%^`#MfUcenU99C)>?xT1JEy{?mhcpACx>*=6IKv0e-XYnA7x_w2&02_#JZ?iY{LOT8AuJ#{2$d5R$&2SF2SXf1FNjxc>Gq*pKXgoK4X(U-gXqTs`g@*y|s-`|JYQWU^9oLgmd%3`bZ!bL&1<J<v1AW9XOLgMA_B2DA|oG*Rzhz=;DDPY4WWH)@kZsP1@cAY19&bR5AF|VWJ(s{<H(Ry&kuN)STiEwh%l7>G4dnGM7Kj;WCfcDNOF0U7TJ1*+HWd6o2*_KM9bk-;X0#BfCXK4jS3!%Yi8LHhzIxhxq)R&V9p3!XkCF+)seru7iZKvQ7%1=X238lqkN#4WK1jDUUir&Vv-)+U5S06pv{;F~bbypQuxRZL7?AU_arF^EOgaGLvJX9t&y++d*i9rz)$yMNs0m@&@#%kW;20aCKzBWlzF%l2pPSPxZ-|hfSU~kKWUEsHqU7M}z;^%Dl~8Y(6!VP5;rcq&X)rEH7UzVC1PWuAPdafE2ZTFIGEp8%)B9fR;9>ryr40%iqb+3r00x$_x{LD#Ey&)Bnbe$fXnj;28F_8(|A9nG+g5vpnY?`w)qQ8cpEB(htq>FXu?Rkm{VlL=g}lN`Z#fe?>?%9Z)Gz;D}h3(Owlzut%ssIs(Ih^F8Q1xQ(!{>VpcFyOmpmB0x`mb`-z$Z0*K^c@u=5$OKP@Vr|RPfrb)@bc;jbO$P~fga+fS_)l+}#>1Opf_*=neZ=X-U+;R2)1hNq7b4Bj3ohjz2LH#yV0x(!et?B(flp@_ro@Vj>G~_mR_$&L=e56-QZZ6TLbIBc`%1)f1!!vD?+ydrLPt;}9ud|T+gvl)sp>91_R!XUkdy1mR(PnqYwEF-UR{c&0w;;#>6mH3Z2OrPt#^6tG0<##2|w3xfO3)Bpj!X19^SB@<*iYD?nNuuvcePSlhH*72igc)hrALIieQWQ3K?lQ#I(Q-tx6?cBQpa~k;K7Ch(bEBJEvgyl++(bc!?v0Q^#j@(iB0GI715HOrW53MNJV)a77wOP1NA~JfV*2s8pD!`d?$D{mLW;;I<D9M;CzoYm~6ZbJVH4xYuWChI#apj4fR~r(j3`3~}X-E>}iow!uUE>_W|o$55}8Mmi9_OQ2(<*h5JQWQmv>6mbgC8h`7fS`Z&P^Qa+`mDdY!cg=yABHnfbjrkU%agyYwuiH7&VQ+3<WnW#(gcu8Ec4^&1o9yD#9}I5bqDF);XM3Y<&1NbysenZl0kX6Yr90SG@T-~6S%yH1O_C8}wwDFTeG<t)E3AE*XX!}B4$(mel)N(XtJVaThN#SPO~5GoZ*x`s(&dpLLK$si;(v8Ay*tf;t?|cejHGp85#n^~gQvW;s)@B;11g*rCJE6E6()H-h?;OM8pnUxeCl>&=#BjcIpP574(iys$+YMtXnw7f9VK?#a<FeUa*RP*^e29ekVssKLP|G6x4UYb_#DZd*VT=t)DX6LsNTpgd`xn?4T)?FD<!4@47!16{hvDM<vpzJN<b)Gv1G8!?Wic+r!PWe8kS;|ElyAJgI9~*M})7w^;rTyry%V8+{M-I^d~u7AJo3peWNvqtZ=#|FrxLl-eUj<5#aPB56D9zyj|M|FowTe-S<bpbzhQm$-X)8CE1<iqGJwN68DN1S1K-cBGeXGMGGnma6W<8B{;Kf|I8ZanQ((P96o|-d@C_{JAPGO_D=~`qTnz;gXj?!xyeJ=|CxCNd}^5xp(o#M0N*HaRsVx37pD9b?xnASSTYEYw4}knZHoWco$>mbllmcOq^FUo1&fFnGNzFnB&SUtxz++=URZZ9GSR|lgIT)8jPyDm^|~mo0V-Ysns=yQEHU@b4T<H0Ud|2se9o7GuN*Fu6JXJDT%0dsC&c6`AsgiUJOl$q098Qu^=@!dKUA*aNi+o196WZK=7NzJT-mD9B$4r8qrF{3UV9Xoi7?wWFk=wT`kIkM_Q@1m@Rk6UzbG)I3mVMC#8?5v)vksBkD`7^_+dJq+#W<)!&#CuZTCAD;Tt@<`<uEd<X6rX7|EBJwAbIFLoGM0VGp!ogz^haB4Gt&`VaKX0x${Ur<vsK-E5Fd#yum>9c)OD;uS;VC7(8z2T{t-z<>T-0B^G-y9wF+vt&he(|)Hznq*8Fv+rW2$rODdAZ(2Uu2pIe#|e2g$R8QcWtMfHq5rHgX5Q-4%y9qOsrnmTz~_R<;!;l}K<R^wF1eQHz=9XqS>zfM+-MXwPhY4mL?qw<a?Uo(=f4UaMH&JvU!<Lpp{k@M`apNOY61pJ#oH_%c)168Lu-j6_OVP$=_?q_Q5Lv3n6Su0|IxYk8^dOt>^yHC!lmr5BO6Ho5>hE&lh%qV)^vkK_U=#Lo!@e@=&?^VjV>Lp6c(&c_K!p?2+2-vzCc&U8QoEYZ`Wz_4u*YjVqwQdVL?IIy}}7=+I{1)oGBX|`jNJm-#ZEfT=@+*1|<^Lk<_vV1A86@v_Pu?diNFq@#U?R3&h*HNm|{GApyn=m;=pB>95OMk#q!zdcPqnMV2lXx^8PDcp~$JvC^_Oq<XD-oej?y5I7L6g+|6q`)-`M$kLkrYtGj}6{JiXci5op%P3Nu$=nn&5No8=kA%^p1D?vD76YF3%?qTq1Xqx#y+w|UD&Z$6txACrEak(<!UZ9>kGMcUJ10XfjO8cyRGt@W<Ps-G2;Wf(RXzsf06mj(TgMc*_dHP(UxvD=zSkuX1l*HFD<`oYZDI=KOA!f@DNQ+MLA&KJ;al$7x|L!G@hL_<b^QR+k2ppB@f)JLb;|6()vM5+S{TPG6pAE+24O|H?xPLd&~_!$MKH>(ZA+(q9yc5WMIeaYpCFPOnk_FzTsK^C5&%dMpm9QFFZvi`(@7ox6I?(Rx<@K!A1=hE9E{0^l`Y`LqAj?-SOD>Dj>~P{a|n=vkdKhVFDc-IlULw$-qEhG)%43if?WV<!7oLg8VOcKk_4^$y|za;)pgoSo{x*|1|R-i2rF%G<ikUS6g=NBG(~+~x~TyH3ClRrr<AukoNH=@8`~5*Y!f4dhvX&zo~#ShsLQMuYlROSn~yw4_7@t0UX?Y+g=zS#K+IOotxdi}29Yvue@O@7G<i63oG~JGB{s|E91<KEqJ_&2(ECX&JtAu?R2go`<59gxnv@uK*u*X)T*O{jDiv?yW)(7E+T$AIZOB@Pl&wXu7Q*wb;z-fSJci8#*6iC>c{K2!eoX{fh&i#Z03iol{Z9r-px_C51Sae&0u;uurXXI#gG@Dy+-AU=djgj#I%Pe<pAs-&nQ8fsvl~ZemVhj+RxB27j)<H2YYk6IHb3y4?OV417Nop=HZz3A%m0r8(i{95;AuaE-tcd9yb>nWU6`K{iJgABq5qeM@$WrzwcIYFsNbOs=l$qcA3CqUN90ztHeFuIpp37?Q*+Zm#t3~f=aHZ&yI;g2`r*^`a-g}OJLIBuI9v*o0CZ$s#eEPE1k^!91+f#b`mPGP3|g!?bo3;ifI+i<W+kLH#`|i`l?qK39n*~}@I488sjB!oT~0?a_zOin>cEp%Mk>vC!KkmYDglv7in5c?39~q)HzV7iXgPN()YLEf3>Ng6yxk585zx1P&sT1P@&!RKN172NdSd-SN$R%1p3+N+fZ*^|NgkcTknN#P@xx@S!&4n6fc_}mXp0#?VbCARnrIqRe*8lKlZLs7&HJ3dZ&=D|Rg&?%k>bi(3@46EsXIf|z5*V4{y~Z~v&4_7Rvxfpv!b)tZ*@3@tBXav$ZaBNgW3}Qwfa}jlvk{6K$dpH>9U$&SSLM#VqzbR!{X@wCeU#ImQfQ?6f}4;^b%If&^?nZmS0rj#>7hBuI@hNa+n`PwkZ$0d^fVcn0=H2C!P16f<~FT1XP$XKyhP+J~mQ&SnsYnJeAZGa$+0%wqhd}eg#9M6fVn|S5RjZ*F?u`Oo1J<GCh7s7RbSWf6?S1Or(H?Lwb$LvA)XRVCh4OnI^XBm2OJyo2?_)F0a_cT7Ua$Smun?83;5|2fAwV*rw}3N_rcf(2a?u9Wh~G`Hxo}27knK-AF;jAf*1Uix40X;0$_sJTM}BP0Yuap*=UakzvrUt+W-sPMd4qGDZn(jC#57-*;Bm!cNcqYgSRxJgTxsTXQgewtvcm{fFO}be@7C8}ruWnM^>p-UFf}*w{#oC;iaLwupA{0sHiI9ah_DshH4~=1f(n>rPcqTmvC~^6;~FJ!YesfI|-7C)JDwq7IA+TG^}vEISSnwj<y=B&bHW_|?GL<RK3L(3vaZizw$gc!=$%X(1&!P0&iOpR(5TG~8Wvj5jJZxLe31$bsEApm!uW`hYme^EMBo^o*TDQ8-RVyv<+h+lhiLh52VQ)oSySn$yTsL1^M^_RNkZwzvAga%Q-_;?<Cu*SW|y(N__)^cxCL!v@f$9!G4!NT9cYjdJo?nJp_68jyT|c$ay&ujxQb6*AE@aShh_)bOJ<6d_6%iGfj*htYg6a0or`hbXZ>8V(dz4-Ab**3hS5o=ApXcOwKKkCNH7a*;yFVeFxj+NVDCt>g~EC^^}5Q#vSWY94VGoiLLBpuc5uOLkmhl!m_Ifop|ban-Fg+h-GmImpqYVJ2mAWL2<(Ir=~*cFHnW%5j^O$jk^z=-yzk>tsb}=q)Xqrxw@UU_-fBJse43k3NAtddkJa(Ig>4a>*_oUty0`-W3wW%lqL1K<vV~S7%K!ZU>ibdQz1wEf@u`+I~-5_+$P%kY%e%YGy%|0-81frLSW279nsC=ss|&oid$)RS*>vzm_iW;kHY7O3eZ~+=@rYq$r)K?mEljno_g@7;1qf&&AUDf#XawP`OIK9;!9r4L=d{p88VoZ&eh{N3aqQ<ydRhfIA`A0(;wvC9dEFZpZnG50LqkLvv37sn?g1`^JiZy!+=(3t``i-0@X{t}xE{YoG@X+u{uT6;&tT{r7w63rUn2w}OUNLk0zujTP_)-bp#wDC-My-xDZ2E;P8OX7rn+zryPRuUn|!uD!M?lHCs}ytiYm%~xcO<Q->P!;Z-yob(sk!xmJp2@g4AxDmmm5?5>Gi`(2@QX%ctAD-<+Elbdsy}GTW+KW~YibOf=v{z)^Po8NW)AH<XH@?~{E{I;#GVa*xDMZF3On6rgtkmq?df}->2=zC<t&OaL+0yrQ_rffzpyO+Vgc4T|bI&JMVn__S65Gr|;_Qr`G?yZ&>KcLtQ<jDlvWfmhAe9rD_b&Y(jkP{f{;Cm6oTg<|Z1F18(_>-Dy=k5lVx&>rGJZZsb<5J+ldk7mLuDb|z*WZdFdP&EIEd$~TW^Zl&KEWD$~f)!_{a!3vp<__u{JJn^@<?S<gy{kgVZ)YQTt?l<UHsQ6DZ8HV3)Yr6cWeJKL<K?Dvd{<*cC0d*id<Gxd)7hDmo*eLj6|9iiUj?c2oP%luI9o7?Md5KQ|5;`z)Jz4}zdb<ct>)Ps0n%3Mw&ZfFF41KwA<;z|dfIv0wN_PtW3J6NKS8!Je()5TWabpPTGEPur|L{lL$|g^aTu=H&)B-F1fDJZP{;&Zi!VS=C3_(t<yQmHGzaYXcLWeFDF)t@(*t!3Ez1Fqim5%_SxqxQS!0V-T0($p@LVpO{KOYAWCs-F+Z>4jIDB025lhuG`K?Q><iDKpe@^^-G@nDRmL~m#%^DutJL7F|-PU(CU3UdM9v)LnBixP?%?mx5KJ6uD3@xz^m}SuBtUWhed*f_G_{%;=e!doQN4ytkf>r8|_KxSqBV3sJ3STfuKRqZ9K21S7|0#FIBZqn`bwm*f)5z8hvYUkbE|pPdl7;CenjbJVLr_gOPUeax*4HXBQ~;gpx%ipOn~3u;e4DA?fDz2(&qGDKtHk;fs2}8Qxg0nK~Q$G`oY~|4JGfaKn#qm_9`Mag@YTESyOwdd-rpzAF3yzmUzAAv_wOp8c|0%wdQPw5iYT6EJvUMrnF2e!~_4?&l8Kixwc})Jqy#ga#)SKUHuUQP*w%mK30Wje#S11!Thf&37V#4Y_rh*;my$nyD+;lU9GIG_Prp`4_t~nA8E5dOKv)(HXqp0bj1>d&I-FvQc<asSSTLn&}9-v`>VN7K{qny;ynq{zMy8s|`aw;g?b|LJXeb1OieC`7KCBaF<CHmqua3NYMM1(02bPgVYatQC5^&jX+=j>LvM7sFYLh3-;@to^n~9^(f;yIqUQ&hq_e2&(zyrCNMI-K%3OwuSL~&@m%8EV0sOSiV^Pmbqt{I$D&gVAnmCx|LtL|250u}^OY(lC=Z<*T>vbo1b2mwK=;Ttpjn3wf`?QdZ1uXDEziLLzIrcS@Ld-1Ey3;D-0hD=o{8p+0DGEifDqBU&7*p#!eZY%0?SZdAA3=}bj<0tjM&7!pUW$kpJXYw9}mw80kL=ym4xs1v7o9!C`GB{pCbZLNaPJ&_-J%_Sj`3OW)HNK$%@xM%~yzq)&IX^A5KYFFph0hJ5$v<a)dI9OlQfb)Y(ySdAXprSI{VfgB3Iw&=Q=zPXc|hRWNH0^T>PPZcMsHW2;$`q~ldb>FmPrCVCMtOVqBqz@+Qrz^8Wc+-Q{lGPz6YUc9L{x`u(H0?enTU@H!>mrvMKW%1S-XbMe@gBzBT^CBv&G!AGQK^H@|vPyniZQ|b~5jc@+EB+7^tXTRg5UaR+&V^AYo-}zUfjS&;UEoXzg<}%0N}@oBHCy<>TwGl38wqux{s4^o5&!@MTcBOh#E$bySi|(n6N4U~8^kNM_=cd8r3F{=)(+|Vosxxn)+FqAatj>$9s7plLV5cgbjux8Zb*vo$cNV~mePKYXSN)H(SA0elOCmb2cPLh!@tPbF|jmPxmno2aib1PIR;GFWGqGZS~G_U0l(Ch0O)C`<fK`VBt-T(Dg>w(hr3U<jdpyZ|Hu9|zLG&LKlduPWU)%~?Qf4QJ^!01dMpU6fM+APXR}`zIb?%X<=C(nPjUHRXPf?Sh~Q5L8lPNSKiJ#01*`qFZtnw(Us@a<RM0ACXWGQcTA1fRsXWVO0!kq-iHYg&^`09H;9bJ^8g&=Don)*5Ated2Jd#FO`az`=neqc7WbN}JA$ZlMl3UJ{>X0OuDuZi;f95B@sJnNX<576)h+CMF+SwA{_S7p$uW5;slztk?zvt)W%Y(_q0sS1>H<P7og#`<yA($X1q8l?6Rwabq)1|Ya5|ZM_SPpz~JQd#TX_nv;W(KCMK5wV&gvl2df}!^W!QAu12S_k@e=dnP4aExvsH^0*2(E3_Km6+zk36rJ^xfW=s+cAQooDhzD7|F`7>T%|xe1xYr9uB^c}md=IAw}67}|slfvp^r+XzB7AILdWdPE3FidUt6bPCr8I;uy7%NG;N2F4{B+iR^cf4X6ZD_?p<^{4>`#fC&ffAhHiE~HnL)>&+Wvpjxkz}KPODF-mad_4MlVO4+yvS%vKo%Q!>#(*#q+*ukmbQ5IcV4ELJ>SvL%2(y145i?=|yLUAdf`P;-D75~MmB-*#6*`)OJ|6c!q1-T!#e0>f_7IE0e5RKlJ6xfF@=Y?xGN?}$q)QHc1f5CGL%3f%oTq+t6_~w0YAo(8Rx1@c#<B$%u%uFTFSTSyU|~C)YT=)Pw6(dSk9}mlR9me1HM7k#_euW}O7DM>KrWCh<qrIEh8ez*pNVedHwN>id!e8eT7~x`As6s8G9{o>ngx_=jMB4C(s|;ME^$8>I$7bHlT`}Ty++>ekY*+{L6UH3@)ytGYzMb=co`$q=%|+M^V{WL)c9+67BAUwFa=&@RC>vo!&RLvgMzp?bLNMI5aBy{ZCU~<I!Ude$ck!KuGR4Z_RMMI@v+j~W<Ht!1tlgS8f@1Kx#91WE=0x9F`BGtFXSGnt#`Es>qq~v=I0)y>ck#gL(~CPO9*Ix9cnBFEvmcX)sl+_pi$43V&Qf>A{-+Y85y64mbR${rO2`@J^+JD3QKBLLS&WY4|#h2B;wOm&l(=1Ycj0kW;mir2I4&EPvx**Q(4u<-%X#K$=S$DEnyavMxi&HgYc`-*f0B?udVtsX51OPksUmDJ<9c+9`+qQeFDxyh+zG)U@;67%Kst$lC>XGah}AMpMctd8H=~g!EpGt`4K1R^}3&vp4vE|gC|SKQ3dM;U>$wGJ)#hv>mXt;Re}6X&dB`K+Z&~lPUXha#?nzXUsyfcNv<m>#u+j<3J&$Qw|dqQa3&X>??;v+pW3-Fbkf_JjEXP_&)oW#kr-*fbknGYSPmfLm45u*E1_$WSJ3ZD?!3wDp<c-p$N<6dA$T!$QIo2vwe8@X;Tx-W8MN{;Y|*ORV>0(?2I-G4cTZGsYCBgPD)6<|#@241hBziS1d6xu%tegZI-(UQ@$a`w7ZFV%I|PcLYwBwQyNHM#WDQu`3^7q;s<1?yjz?rKdf|o1w2Burb5(a5cFHMFv*7ce!2OF$4jOoa!PHmSn2-L2Q(wRC^Bx%cy01X?>HW|%jlKtjMM0Y8FZw!1qv;?UWX*URa+yt}vu1q?P-wi?Z{$+gF2*QPY`?j5zOEDUHQBv8%9Q4z*TgCO4e<yCt}$@B1cW#y0Q(70PzH|o6m}d|=5;6Nba^AKKW_N`QF_2isB1AGd){cBDer{GmgS{ceL$x_WQ%W5Px8c@$^gSIN5|IXCm@ii6jXZnG@ZeCtr0(zV_BgNl6IacJu;UQbhmyuZ94d!<!GnTX}}SR%?8ys*nspAyK)NJrW*JEwxlTxrZI|<>BKMgyWA&F#j3f1kb2#?Wr{Bx_s+>!&<B(=J&bC#5|lTwV~|Y||Cv;}y*~m%qpD@D3aZC?>2Bs3c6Bq-P_Ns42kwC=yT(MG@UO%4aFnq@v@GOCWO9mhM3&f~Yq}GUP_gY_s%Qv~5L9Sp9}IwgX)BXLNsceEl+yI1{TTmEkduXN(9><~AGE-y93+b|C~N|X<76UX#Gi9qlt+TqSjfKwOj}jcr9j8HKu{Lk%|j0M!L&r5LK<Oj1amVqY)POJ?x1WY4`AU8a0AqvT)AX+3M_&lalHWk0}fMD)k1X|65LeE&t7H;<}MOOu4KYpVeVV7nUF04W8pZwc#vN~H1l(~8W=C#d;cBhQXc``3^RL%aPcQzUKUxMkw}Jz?2gSCu8$!BkIF|0OD0REVs1#y-<#9TUO&ZSMUKjrCu#AY>t@wlRLmIP_V4>jfl}qm4^~lt!bA_NJ)l?nT~NDlVW8X+B(i=2ib9N}1b6tOI?%{O*By-lbWG2_m&{WCBCZ*J3FlfR4w>}{Ke{Le3sH0-sEAvIr`ac76vD{-7>1(1J(3bd2F{P@kr~7lCH0%!BS&2$M&6>%nql8J?dL+El1=r!p~rFHD*1zeQdz~^F;?K7yKhUes$l=(*F?Pi>uoEkngoa=N|Den&4amU;Oc>jM(R2!azfj++jo)*Ts%dfw6~t1faZVeU=%z@onK7!z74BraN@IdD$6b7R&~dB&?s<yo)JchtH2LUBOEwjT$*PrV+A#$_88+{5z?L9QjDg~LlJP!hY4YRxtju_R7EufVOdO!$)&X-Zl|MJRJFnl`4MG+_ym%GyQ4^Y?h>Q<fMvgdKleVB=hftZZ2LR@g<j-4g@M8eM@R63T-d*!3$$3I4S}SOQl}gPE9A~X5}%y*vL#vTalBM1KMGSeWF=Wa-12#719Gm^95#6b*JEh4s-f>V3EQ>6>v#}hbUDZ_pNND%$>(m@Uht-Mfhi;p4%KQ6YpTR5lYKy9EnE1H@;@lLm2Q_iu&w4@c${`6;2%T~O9kqCD7DQzkofb5?1Dvaf0v3q0mX(&8P#h7G{2<GF2vd;hhy}T3zEy6eSIW2a7ZowA*4Fb94VedWodWc>&M#eX~?1puV6$+;Gr68J>5(ovz83aLU_QJ${=o1lffPeOFv+c8s3<2Y}}B{4oflN5{JPCPalRi%hp^X6UZ&XWc;3?J}*Uv8;70N?ERAul(RXHs>0%JP7UaNyr+8R@&b!J$@%qI&h@2sFbT-%R$oJmNwHCsfbwE>(toJfDx_@>wpyM6!sOJMBTJ{bocgJzR8316W%LK*@ZAF5R?8MxY(#j#A~F{{3)CBdu1yyWmP{CYH@o|G-!}p9r)Qd|D#{XO=oDp;F3mTc3z<6X{!?VEU8~h?V{^j9(A`y7b=+40+ha>-krLw?-q)rHlEs`h9KrHCWZEwQQkLRM_MM+)jp3z1Y9O}j=}AFz$t6Au0g7wUfcJ5-)Dl~8znsZuR=gXl=#<PVtKWu7tUc*7lAV0+5Z7;uJ6;^yzzT%Kkvo*%#HUydtW9VZm8jC0^c)Pu)GmbUUqW3li0oEM<#&Pfx`Jw2&HTs9is{*WD$vy`8;Ik@_>%>v0KikBH}nJrf{(;|IlvR^se6K6$)JwfWTUP=f?PWWO0gJxI8_OtE8tzLpEI=iI55);qhoC49d^j<V;GifPS#`*(sCwbw{hxrIz~AT>e#hT+PI;+r)z#7O*PC6;@9!+{*{rcEY)mFI7@t=@SFQLfy;h+Ob=Ed>_X%XQ`@3rB8rN*Rvb!yK>@N$BP(KQY$Yfz{z|1jjw#Sb<nNQJ%@l~*nCz}}pdy>ce}asdKwva}7Dzci&+H0AI%|J(jZtvYK*PX}T{2a^k2S^Uxl<V99h!e+J{SL5&b%v=3k*m!O3`{5ML{z01&WER{72=DSs;-mq=k**^-~xwXI6)|;zl<Q0oZWpw517zdde=&gX~(RTbpzOZ0J8eCkx;Sm2C?a$7RNd5D2Y9HFhQ{`qyJlP&|Pg2c@bfkdmb*knL)I1ro2RFHxLoMH9@)tB?#pb<C<iu8)X5f#gy6b}I>zC*1hVI|<Uj^c$i;viP9NVedl-!y<XFfRj`NLd<2W6lq`)_z4}|D-V`E68~&TjwePDH$vZ@&KZN}d||SiMYyD7l`9CTj1>;TWEVzjM4dLO2(WuFRGb`8fl$GSNYs{c7|EGhl0XEY+X!!4lTe|k^+|2t^OYwpjg+a5%>_zEOhZjLVUB~1;P)}fk6Ol^1clYH7e_G&&89bWa%4Nc5Fd<I5yewDOkbhdkEvg=yh6}zixuS4zx~-_vn<LMsP>`einjY4bggJC1W(U6^Orf-AUaXmMq!Z1iIQl{3D!<c;{1R$a|hX%akQeY;{CnwfaDSoT*T5g^`lQZAXw6vtPE~=!~r-K+Fa*BUny{qVeAqOUx=~^6MXI#O2o$ek!5PH4_wK)vqYEy89eh(OBi;@04eGr6b}_2HkD|3G(pJ_hUgDr*uH1rMq>zaWQ1I!UQx^0OM1<n+L?gDw3J>i49#y$Dde<UMZq~{3rCHi1+;9shWauyEF|nW@HysiwofRX;6f7LoB+(^eb{3c7g+~rC3e}!vW;C^3TaGVX8an?*CedwuLkfy#oNNj1m9Lwb^S|gL&;zx8yX&-G3ZfV@-;=t2v_E6T`K5jx2D>N`8#wdC1Px|z`o+0F;N?ep;Rxx>k<E41TVtN9lyEtW}-y<YhEt9qi-snI~v^`FI-^d$sZyEpE+D0gM_^l&$T5izsU-pI|y(+YB>@?v0#H!?%tEQRQD{?ODpf9bRHJk(uQV{)y;vh1i`8VRXIIgx)H$=&}1RQb9^e4(#`zS(Ho_~aB(E<_PSSS`2{e7NLv^i`&s+W!HSW3@j?e^4L2hTitH>60(oEdR}<HD^#^wVWX-zVMrhzfz8N=lLbj2UwjmxnN_hL?1|nZ-)es5)=e!m#lT|vl8HS2B9jMpIS|#DB=SXXhya=+5hjjL_;aWo}NW6_Qpy>4DZ`|ch&<sTP6-oVsB9@8QWjkxxvggf)-E$gt3p+);fb+w;hZ$z`Bc@9nqmD29KRL0zfBw(4`66KJM6tBD!}=`(VN8Zl6LLQl42bwgOgJpK<N40%AsHdb!`&>vGpN$&Jfn?B21L%*>3Kr9TRC`L=Co0)kUx|*#R%Z6nczjY*O1-~_-ejH90ehiF4d9Zpb{WjZ&I=`{q^%6RlMK^N`vTDPYFC4u}}yBn#2g~E|w={ozCJt`7gOyi~@*9b?X6%B0l>b2%-QM;Ps`mg3Y?(qYxb;K;+tA*_&-p^CffRMzo2=eXEw*?gZ5oP-tce%!6gz^}+`DC53ioiJ1T}^e^G*%8OnV@bUH(r`AVL#vsSvS99v=sP^n~N)nS3!jIZRWOKA*(Mm%a!RJy}x}>~ToFl39(5%JK4ogc7v|q$3AaPSIIh`OBeMal`{Xr(dCH6o%S^X&yxX-flOc~3W0v!Qyk*cV%IaVc7EuKnk>RNb5L1q;$$~A!<49~{#EX7)5o6h6RrBnX>gyUm1lnTC93R*_?QsYJoU?Y~Lp6~F#u{7jn_%B8j1o4Fs05SQuJ#kF`vInA|FrrTUWCD*%MsIla=|6^S7X;NLNjS#pke-&|N@g^f5vX#omgB0yAIxjofEAPx`^FJ5f?4E{5Ip`G+%s)rw34Or>WH!7q%iC5jw$3u(B!uid}Yh+r{UrYU3<>QM#oSamuB%taujo!8odP+$p1S|;n{8xoj~o;G$FkJp&U;ryjjn@T}i9XUKXcFNZvw0u{+f#f!J7eX?t@*z>>lxAw#D7(7)+!X3o9;*1V+xc}dg>5@dEPuQn<E)EkNwbJ!$^z7x&NTjVVw?*e}`ai}d+5}cpNd5{zOlWZJ^E_`ONry&3pM8v<nwXbII!mTB=);Ao}L=ltR$uOMpC0iREH$+^{7^39}mAMGm0#9n-AI&=jBMcCLAT4*+i#njiH2nlRgITd<1g~AG9=hKGB6Q%Xwm~xRz%2@ko~?{r%&H)FpCZ+L7O5M-Uul?_ZM`yQo*-q_B(klLXmS1R6J>SF_3Bm~G5(L20hi)oCSJrDI2@Jwe-q#U3i0{1&52FtK|Uzt^=Nk$q+T}g&Gs7*V$MU`w>loQ!hO$mpoBlu=6Ov~$|z$1b^lPXT(%t+hnHty?*y%sH2Ba?fy+v;2XnaRWFp~h+ZklZxhLhIG3=XI(l_b7XIfbVOm$YZ*x~*(*~TiUU_o_w2+}my9pHp)D{J9?M4^C7SXJiFs+Agyf9qF=ikF|k$zM?Txw1Kcbk6}r3rr_W3Z17PH{CRgtAbd!B!L&+P!}kXeM1u%DJ=tFL?AX8`bXP7R{IP-X%+MlO>l~q+hOQtBrmc{=k5UR0y1S%{US!wrglGbB^XXVZf@f0EjCk(XEG<$7%>u3s7LppMQDQW0^?TBE!5`_T;^v0LXcJmu3%_KUsFCI50qPq@U4_SqJ|1?&v1HN!9DgEOfDOVoxUxpENTF#H^oEK{VQQw*0H!(<0;fiv5KF*N*12u+}*+hwC^+ff|4fRm++^l6r^wzP5J>C$p@G=UPftNJQgy}YF8M~;Td5?9US_oC)Jz*N1G84Z#tB)-S#pZUb>_O=VKy}S3Km>TNV}~8e5MPz{W%hg!E=+i?fa@Px8lQ+f=4My)uSLZAX!G%=KA-ay5)1uSgLBDFTmTSnApTYHJAZPi{S-h6C#4D};Ok)U<v{%Q?zKaY|GK`<?p)HZfG~Q~+~A+!x)S*EPh6f+Vgl?9iaiOYYm=$?DlqTuVNzgj8o!VN%Uen+&`+BaS(@pi(5*_6&ltt#m6v3IautzUSO<5OCi7rs()O3-LVH>#*05-nE0U`frA4<DowrF|dgb+im6>o5{*nM37EI`FN17WLk7P2(>rG5_yYeDv;&w`{2l_<K-I8H9Ho}fVi?~txSm+m4=?w`fA_}Jg4Bkcqo6<flAi)$>AR)f(`#vnKp$zgdaDh5C{SyYC*}}?!RI$w0rEhoby0u)Mv0CpNj<gkf!zu{6y^ErqYU6cg#O!ZnF|rbUN(XLcqEc!gv2~@R9DabL|A1&38aP42v4TD$rFfejlJ7w3*i9<}{3nu%SJ+Ip_o`VFmQ{5WpGh^MK;08zN9_oi7E7-6A66CL^GoqpeSIfPbmXc@D}4EEY-|2KKX*8Kz`p3R##edbp%SIP|8F$ho5_fVIhZ3Zh?FB+rh@=|T&NyOz4tueBW+&FF+C_As!GZ$2WPT|@dH2D@6<44^C+U6Z=U?wFUK@s$6<>X&*+fEn*&6ye$9Zs>K5y@@%Gnl&WOeNwd&>_z+pmffp>ERh<S;^Lt(9|Z@RU|FWJNwW5}oXqV!x%0|vu?mS4jseV?>7?d2$>B1^WgH_j$pcq~zumVY+`emedW%kbigwTO%#w#hND*nvsUT{M$Lm0we-rIITleFv?{enSBe6Z&bJw6wJQC>}K7XR_H^+2W*I^S<^Wl4;JlOdmP7VWHc2~RP%VYZc2nGx9oS<V~!|HOQwCSfjXRc<9<V`<hG+b=MgX&;?A#p7?twLeZdJ{btPt;^D@RE3D@DXDZ_cVR+pq~H<{eyeK0ESEqgOz$c0zoP70Xd#QR(bJ&U3N_Ba2g^k8*rVVzrvbrN9RH}x)`{@ZctGx2?;quw0WMmtu%AW=ntc}z)fENEGYF#FVOW|e*`2^ce~U{?2)LZW9?V3aM0rPojaf;)N3!<&H(oMiq0TEgo;dRE?Gq0iYHkCpH>hZpudf=Uj02zxhjk9m^2OsHOdEZtZNE^lsWk}rcEt8PndT_8c!<V>Ce1pCp>U5Ujk7tW-x`flsgqVUn}7OT6F2n)>^a*Zh8XP1nee&TE-PYo{)*jd+N33d;u5&Bw6|a<S7t1Yaa*S%;d~jW)dd?#bM{*UKAHQfjwOQZbZkcJ=<?qOJBspCkZxA3$QY&w6}KeO|L^N3|>xv9f61pI|Ssm+lrT<m`(V<1Ig<lg*nNOzOL(F*J0shiRf{g&W(YQfy@|OH^0EzJi1#U3~qw@0<Cw0j=4P8;iX|UD~&nO;I7oe<vvT5U_eQ|feDfg7mdZ=H-c{F<v(@rgX=M@0O73_j+iX-kyQo=6%Vil!=yN&`KNFWonOj5S$Da7CAAd-dPZ^C)eOL_lVeB|vO`VO3MZ|A5y1E#j$k?UO3BdCLf0knCMWs>2$2!XILl_k0k-~P1FA)6YE2vN7KwFq@^S6W8T3QnXX^>fHvV($jczwbfIjgM3`s~^4*u4T5P&Hse#&d138)C9A2ngDb2oo@C34d!))&f;lmvM1-(0SO!ONQ%g{iy>!NM#<C1GzT)Ietv1Gv`U=LXFQ*f3rx?VIe_FV1)r-kPK<+$U*@4di6=FZFg=ZKI(jQYQr1YjT?~+<Ej7LvUcDb0U?@D5z^VUMC!>VGXBumxu0$w9ZZBaJSKc%#09oCS}EG_VAkl>oQ!R_3tZnO%UH}Hd|`r5=X{nGobMx=)+8t@KvHH!cv9>v_zc|eC+WPucEmALpz3faOk=E$G;PrwA%EA=ma)@uCa#6ysFpTE%LcR)8fKZ6UqjJ-_QoYLSzZo85}ry3IDB=Wa)Fv7=k_%lf?jZ{n_!pBNd{4qk%l`zq|q-yFti+(ySwou0cn1HF2YE)<9zXu9}&_3=t)~{bJx*yWB=#T4V8f35&R4E5A8rB4}n2aZ_!h$v?~b8<%i**AY+jo6DnZv#i`LcFEB4{)wLPlnR2pPy@3ct{>Y1DK&#|<GPrPFoI`D4(ktC8EksK1q^#Io#X;0A2qU)A7k4pgazu};?A#jw!*DpD~gI`bjWB4SG&X61H~Ske#T!5*&P;wv}hKc?PQ$8vf<JG$n0_kGK@UtSFh}6pJT(9y^m_pDJQy{hK3);Y>Ehc^}9(xQ}$FfviOZW`!+Q7teMT0<}3kmD7EPi?tei{ZrN@0amR(mT!;u-U1fha6LrBOAJv>&_I8!1D87m~nN$p*E%>-~uN^nLTsGh%s&lb#(B70@V~Yr!h<o^50!qtS+*5IA?PNn1;yoV|7IGSuSmT0F-P@zbl5926>&?G6>P_1D@~)9Q7QE5?XnoLoglyRuJSBpTobAYA0sQrwTUk6{&aI?G=}=75(n5G8{!eBu6n%TiFMu^P+buzNj2_FNKRN*@JHH%;Bw->L6+D%c0Ks{h1%(x`FXZ*_c-Q^M#`qpHbErh&u2J@%k%uw5SmTeLdfK3+E%69)Y#W>{2Vt)Dy&101bge+dIhm<w)!VD+R9Tc%CW@ZhQz%iZmkW^RjAbgp=}ycU4Lp34sGx!lZZiXx?4#d^A8}ilJoK|F(lkLbf4}8gA!uRLG68~tkH-^SqAnQM4<2}fE9{DvL>K%LEN7LMzlgu-Ys2xf7r(ltY{0?-{00Et=*vVx1~jvq5V>+2(fmh=SRww`UV}-56R%fKF8O%Eqc5;cL=PAox;RaO`rn{B+XUa)+U<**0WA_t#j8rC4+N%dn_yRP7jf>K{-vDX)#l6Jq8iq;dmklk;0vOo!F%lns0iWMF3<(*S4JRFUXJsDmGktItbq(I8RQQqI^bve|FfYX3uqK!NsK!cwa5fJ;~2OpQ#ckcgKyaYT1Zw=cRlhTH+BsgRIe@?LtV_HGZW-qS_dYOgn-zYtCt+pi$c}*N~D#Ol^`oPv;mIg&YN&Vp@TN*UJxebzVNxwoGn<gQFbbPP_l~uq_QIyY>`%{u@*|^k8j$?)sdNrFd>RETahMu+-WZG)|n|cC3`U4NJu{v9kO&|aXoOzS{Hjwx5Q7n(a3=mdzD~uPs(z$Mpw3kSvU(@47@%wz*{kE{3HwkDCn)P-w`t>ru7aX#O2Tf6dHZ*RU%!_WRm~GQ^>jLU}T^2K@26bal{)y9TEK1o|Q_pl81J&MQ|cR4&X{_sRN*t$LfUmK(b`V=zrThd())e%f&l4PlG!G0_OzGJ!%9F3H3=ZaZIyaBPR&A+uZ-|u>qw&=Be(%lOV@9S7`@kF7mFTanJT#=6^Q<zpJ|19I0h@b}a1UobAQYgEm+=(SteGCU%~++LL{B*O8rI|IAeI=WcfkB-NK4bFeiYM<UJMWatS9d{|~9uBtbk&pCwboih~5z$HB7X00}c?4>uLqNyEOmgCJd@N+<Zasi%R7O?;8VQFJ`4S5@B7!F8kWtmLiGI=mtdvlsuUaa=!7EpwUzfb!|h5xFaAi@g^oJZtS`G=}%lsSvxf~y=Cl1&&3m^8{f{w1_Gt+>!_)6Q8uf|^~M_({)Hpssz*QACqY<7ShLaso?5xMNaCY&UEXrHl4~XCoG{b_6zU=@~#))`>13uUU{<08Q%+L)*TGccyp?T+?d$FPc`1xmcXjaAT+3vo>v#>-AB5O#u~eyA2<;d(AkBCa_dZ$Ks+}b<~T-m&=>n_%49Vibkm~g2pVLcu)oIir~S^#ue=H<lNKKTVuxMF3>awZyD+2GSa5ktU+Ky4IBH{s#m&a9~)N}L=I_@?g0Vekt#i9;&WQUwz$son(f%0TmYY#@r9Tw@sRC8(Y&o)Q|B;%Wi2}oe=((Fvk=mg7j0=M-U&c=?(-2e$`uNltL`I4_CptfWexi5e{esHawaf@Haz;8EMkEI^<dkf^c7x%wRLcB6B(oJ`0UPWL>Uw2?$+U6AXdwU%1P4gUJjsODkh*jLs2tx6Iq46*GsQ=)`Qr+jYa{#IFt6T=Lec~HsLd@GV@gmQ)rF?ZvY)+QwM<J@9s3;?14-nZIejG^0py|?-bsP34g6PO@s{FSP==sjB-H1V5mk=8Zwlo2!r_)kc(C@R9m!VwU^{0{>l^lLYP=p^ow`cc7cFO(8q213j_9}m;)I_?)oON4HHAmL4Sr(BGGJps+%d?FC#fAjP|;q<DE5z*4Iss?HOt|aKkbB_wHZ!Jd;#qqH5_)tJt8!-TJTRnRS#zD+ENDWT93!e-Mdt-jqf3saaN0)KlDCZD>0+izczPzz@QT858R-25RWZvRE&-c}Jz$IH$f^F;WgC_16h<lhq^ddj0&L*=|8SUOQSZ!#T^kUNGF9(_@@;QjT$S_t$aD1e8x^g0_a=tMpAv_cmPn^Y@P74Z<3OG`S&%wM$V0p)ON?!K{s_!F3H4%782a-T=r+$vmdlL`WOfQwkz?8pH9bBLsrJ;*f1lRznz-I@Eg3mqy|mU^>VdZb+aM3i_0gcpciku13xk;R^lOmB+uAOIn&1Z_KsSwfEbRM)_XmsGHu>s+X@v<LTR-y>}=pQi(-+M=4lY)p1fxPZ5&qvlNR&DT;l0S|$#kRd6Vrb@9yvsMcnWgE5l!zU#Dw`?XtPP*v+>wa#mYk*$EcGsgply6NhvX}-RHQ=Np)mTD@etM^H?$JeC9fEwMu*AuRvuyl<KrdT0{KC0~E_CHlc2{P->p`fk^A)*8eS;B%RPDA#Q(!Pif5n2p#d`cp!Q>zXLu_ECPSBOEu6*3OBPzaME>;)7iVjHNL@wZ^g0Gw;cy9=ZvyjtrC$K^tr1@3kv<QDXVrBApb9@;V6#a*N+sbw_y<W3^G7l-W`vqITXR6n9zRCvt{wS=L)Z|K9n%moYhmW9NnxD;^q5(5}?9j#=tB2yrb|Iy2HA{%Y(0c_DjPV_5wD*MRRfyjV}r@hqgH}vdpyLcj?xoLv4z*2T%T9PC53<9c#hkqVsB~^&G;zBK1eN`?Hlfp2PP8Bgw10<U4AuB6Wi`fRrwc>;(Dg)bc7+$JSQWMaR@CyvLGy}>#gn|p-Kw<axkWEV9yYJ93H{A?)%q1Ur^7g)Qwl%P@GH6(hqLYmleh-Lr{8<YownNbugXW~paZL&yzekv~Bo{C%0HIkZFnqcX$<f@Om|}4Bv~R<)2v8hQ@`!24`N$l}RdVM0E-|VbsG`4H31+V+H&S#@ySa~uIoXsboPA``_3-v$&OVEdsw`&HVgOALJy|K;FEg!G=$;v&ojA4mGyXZ(zN&FRFD|N!g1+&7wNuC|vogzt7=`1O&4^QLOwqSj-YXEr#QshJop%ogrlHv-axS6R$YR_c48K@kA_#p*4}GOxwg&=n=i;$3R7>Jz^DHpqpV7|0pEQcXa7e@li3|ak8!(9HHV+7&(V(ae1nL<Nqa^<}O#T^ljw13B|2c#qC%Aw?jM)s)4y;E--5$7aP>D3gG$0>Rq7W4rpG0Bf6a}i=nN^Vl=d<_L7G@mh(~1t?b4+kdL?9ih(3+uO60OT$IhD{fX(!0~OD?Gx1S5`D#q7^mb(KvkibrQ#SJncy=mAkJ3uJ3>un15Hqe6e)FmWUj=|GoNqm4->+3W7Z(kiaM0~8QLKtYLI+aLB5&E+di4i5@+QVVoAiy<`(3-?AdKozZFzE*jKcKdQ8$I%5}SzVn5lVD~P?t-M%GEl!)n9vYeef&TzcECU=vDC;=N6U2oeQ(k{qNy&@0+bwuEY-=&HRwpke!?c5WC|gT+xEZ#-Y7PU_=zBt<V3Cg1y4g*peZLx9U%3ro^fs~PY-I9>Wu4XL;w~wu(s3RrF8(C3#{nQMk^vZ>m{!|$xI=)j_7?JR|20NdNQB%>w~h6$nJ{IM^hfXj4KH@F$q}zFgh6MbQf4$7${;}Po`7$%Ir-^CFkmLVRS8d8s0xL1PC+22}W8$NE^F+Owu|5Pb~<-3t(GZaxf0~e{6oD6mgU!|KjIqRoFX~%iHHMrZL!&&eB3Rtv-V7c_SH~CQ}j`f$}l%(1&no0QWU9n+w_jW}Reg3a2}d*#waQ;MhddgcWs!AAy)bkzn_JHH=5AMEPS&Z3;Pk7nAy8(XZWjZha1zaXTTDSD;wL7~8BRK*4Ilg6jq8ps<;-pby*40LvtPk{Var&=xpXDpZlmP;_0qbA>7vdIstuXkQvOBI8Z!Ve4sF5V@qKHo5}akW-&>0PHWP)n^X)c+TxSsOJRl?31o?)D%gFzEE6hE3OZHLc>3=UEF(ys$-X%uiu3=sO*0}a>KLcGn$-ioQ$P7>2QoLglQgbk&X9W{TaT>?I3+Il;ra1Ck<>u6Mzqbbr5~u!CM-#7kfi(xAY(-7qq?5cB9CnwO%T%^SiW}E?hsUWcGUtlgbeDn$P){k2s}<^!<S{=lO=0Da#oBz3fZ87@w|0K8HL{CI#z$%=Y9XNhJ_$G0-We#|}pRh+{;aI^Aj4Rk7zGz>1K;n&lJ&U=J}nhFm1`UZ%=<8)aBBIlDO>u12A*qIxwy*>*ia$?>U)?D2;M(FQKO`tkciUAI46m{?osq{GjXRnQUv{99~Tk(BmatMZy|(KY_c;zPS|N=1LusLr2%a9GE<SsR1)iYeeAIPBQ264R0M0i60plO7h`8;XFdV*N+0QKK8>wgPl_TJ#nm>uqtn7%And5yU;Ai2+&XD{GFWsr&-;nK30u%pG|(@)N&kx&GWe$*sbL-xU8CExM|FnI#ZpEY%Z&83h)N0+|QRdU?caEFW@Lw@*A#FNbY|)Wr<j4ITOlC(a!yjCtnDL;Tq@%}rAyWS2M9G_pNd29S<LIBp57ND5@V)eX^1<R#VZH$mAl<{I`B#eYpaihP{aMe?kQrV{OF24W;8ge>9Be&UYC^s|0tJ!TrUNZs>4ZHDyPkHsa}!@aH{eWH<onne$=-;u*YpZ90b117DzimBKzA68odKGz?jUaG(o#626;(81$A$netzOYB;bTJn>BsWo77$e<{90ywf+QUPUC2Y}TEFSibv(W_cZr$WEEH-1U9LaZe-Ia@;7hYY>AP4uH%ED_0i!E}jbh>=X5BmAg;Ech<a79$+iFFS)S#77-&tbx3;fG%ao0MJaZykPcik_=_Ukpd6o^U|qW^|7;{>@`Kf+S}WJ?(iVJl~zo~h1BeSL|Lep&2jC$ltT!^VBzjWi9tDY@m(eIZZrar@g6mEBmvYzPCpak7-NcQB1R`1grjxlER14`jrun!csc=*kG2SqJYrQvw%hIPg)s%}5A~71#-eRbnD^Gh;=HGij`T!!U1%0lx;kJaqang;knMTpwAgL*Z0Q8wK+Z}!#O$eq>>t9)t5(`HDP<ncU%bB<zyR~r(bicc5OG%FmRYK0KoOLCE1cnt8?C*LKQ%!QQW}3m(nVnQQQHaEv|-3Cam5M6H@8TJ7@5uj4QCQaQJK7yP=avY|EfNDJ61iyKXUm+#&H8Yhh8}#y_FGA`V&bI3ra)NzYGN+Uc$P^JycN;k*yv83Vl*pGwy?$lX}=fFX1wzaUPy<Q8o|}$plD5l0R2LB+8J{*Ty_pQ3gutKJ`RYXcsTD3*A~)CEeBdkz@l9yAXeW@2wmy5kWKW^IT35>3|tMke2~gKsN%OL?qnD9W9#0B6dxJb>N2oliQsnKNS1I_qY9_BO>w%audp5rbK_!;Rk^2FD`|UAM0SjJuA>RJK^OlSlhmN8%SPodqCjmMeA-_lr~A1IF}2BwpHfxc2$G~K#7H%0BjdBDkq<@O1*#^tOg=YDvT!0&nOM?h^f)5hdF%WBSS6}b1G&x*q{>swLsGb%j7m4;rY-arT*o*Rk`YjXX6Hgx3I%!=+Of$+>9-(`R|`#OPKBS`{T(GjL7D(2>nQ#tILOBDP%J4$*A~TQ2S&><yIRo(j`;b_XvIfvdDMeqlZ=%wsdkjR@*`bQUZyBKm-!SH}#W{*NFZeWuDb^yUYuC=`#PRFLHA>SxWuowDq8Sb%N`;wxHbb%ECQ?k0n6y|FraTBG`osSj>3b<(E|-Gn;jmPj{4xe3KI&R*jLr)l9zR32(j@xG)P)u;7=%UFmLjF`*hO<ABHqsH*d#R$x+D4&+yvUY{uWV*&~tYW9(=16Hsl_(yJ;_8n?5;9Eh&V@&@8%7P`zPtqPGu^abp`&Orx<Za3?n+5Nn`OYz0mB5kt#KqLR3f<LQ1(>(9q5aYABP~j5aX4DA%Q<1QqwAyJIE;TI{MA&H$WGYFzXKyp8S2pFEZ~rfFP`mW5__AGYBdyh{)*r`2}&|z;!)O8a5=;CD{ztesY!Mag_@Xfz@zE{CEhYc#>w%Wv|}vLOyJ*;nQtBf)a|wnApr|m;3Tj1Vd+xxSE+wU&$o2eXxa>WQ$PC@&<2j9Hd)%~%%D)afH0XBFor=C!)w%ghL*DR60O5);?UV<G1E09$Xlfse2EVyt&?m55(&)jn+u>3iuujudnAevb=V0cAV`z&3I-(di1V>5c@($iA?Vt5lc_8q(iVW2Z0Y2Jl&NqA_C;<mIrH58-Q~v}&>G=^o~lNY&(sUIcI2(`!8AZ!y_GE#s3yc46)tqN)YNMRsxjeEioNT!^9f-RF49rSNo&9oWzg008-w5jl&ULKH8%dNE*(c{9aJW)t>$Lt7gx^zjbYA|85VDRMgAQ7Rw6WB_FPS|R^ysi2?16;k}Cr>HVB?O<C+kCl}zL7BaG>}yFPM<j62bu1}s;n)WAdS(QYZnD)WH;wfvwV_(*{3IXT8q8W449%EudM2!n0l2LZ?#^C6u^s`a$uGyRGD6G@r<SX_Rr3Q#oCa6YYZT#4!ZJcY<SNQ4gzwccGRjsQkOVhXJ-gC}J{WknkHG_1B+$zN1YS*^Ljf!KAiZj7G3LSjI99uA^@GdTq50%F)VWtmzO2#D9NY`ele&bP1N|2CQ$tKFsgpU~D$Lx<l^GvRWFM(QkM3L=3f_{jq7W>u$)d5-EnfP^^smSd6?a-;+q=hW+C)(CKKC+dc^6OkphwSS$b_;aew9l%5h0LS@7T>fn<%CH&$+!9^yzssxtaRQ!WF>0+~!{t$^`hhZ?NnM=nm{9&M?1hUwPDAz@ynfYIi2^4M+l~4yWkexB1ZoYS^M2U8r=|02J+N{-qmltL158T@;ChO;7J#--F@jwbO0yFm!<JKDoabNOWo$USANyB~h|NVTrUh>YUsTtv<Qf^zwdMc2|2ncFZ9fpJgD66@fdA%Ipardw0R;*RyM>fjTkDW=4|xiuxABUz-lORA#v#tO&;PYzRNlzA4Veo68kVmbn8NIA-p&nSWu};q^l3*G6vm_YD+B=58OXbGu#6)lny8B}yg>{+7n#r4MrAnA;;>_{X(sECx1!Ty>V%M?t5TuwlEkQ)ok=Bo0gi|}A64&|LCiW{G85S)VCDFp?5d8Q*Mn#>fnic+a?<gc5-5K;Yw!mF9%uc*V43}RskS=mvRK4w$+p}it17?L!fRuzcWkvNGDNbTV)KpX{bev8&To~y{9r>yHNhVQC50RF(i@wQcN+mr0M2F+>9$M$!Hr#o;Pf2?%J(2GM(|FC)B*5{ukplczLpTOQ&hR$!?!Ik3*_22GD4H_;1?{q5{!n8v4&2g_zY)3a(CePNGWBKG9}r)v+d<_KXF)mXBcS70>A>P0;?2;?PlysI|79`c+3lB(K*c!Z_;cP(|qlqu_KVVSje;-44=w&wxb`Q{V2tvS-{gF6bgB`6<AO~XGn*5s%fEuq7C$_<}@cZCsoBJkXcm^J{Jirwj-os&d#N}TrQV6Gd2>G3l9QdU_5*(8Yq=viJzX9$KDy9EgALK3?Gure&%R`V4X?d@fE2gttu9fIW15X8XZ_jrNRUdsteE*nKTiPhZ;b8JQXm^LdBc_!h@YuDm+l|*%)iprDJzP=G==$QV7(fFqyNVV@{d|ZlH`nCgtHZ_z%);z`rdH!uh0SGr+ct0wE?8@Ev)7KMC8uxe9b_7w`}m-~kHw?##)_0x%{Z1An-bgsJ^oz%oDs?JWZjyZ{dH(Nx|$1S7~G<5~e6aBaji5z*i$Oz{90VD^dH3R9STB0HBTI}iZ~id+%6UurKE$myGCf{r>Q2O1#ZZbbkg?t(x769yM169<-}Bx>%ui`H?f-z@+tGJGt=>xyTtQkgu;?^XaSt@7|Dln3`vp+pH0U5rq{M8lszKujE^O|pNZmPxrTA%+KjfZ1~}KFRNxTk^YWPh!x&r-KO+K<}i#XW6kotsO(x{g_*84LS>G17k<<o0O1yy?ylf?cba)Ff^is&fTtGl#Smz%h#mK%mL-uz5nOk&$W*H9>dvUI|p5p(<A)o{BOdRPQK&FFUr?i&xh{X@sk~=bFVe$T7$8>LCBI@N0<Ek;yZJT-Ilg^li#lWy_X)j+w*qOox|pKkD1@Y3+^AI{N@cKjNkS}8Q(u=7$L`vMZN{bjtILUyZn#sqjWFZU3@8@oj*$VBDa)FS=#FtAB>uZY!wsHGE@OD7;Hc@7Mjh#UusmgPqJTCBsST=4_l0BX}i?vRq1FQ^BIC=q)D}DG@eg=YnmcB9FA7iY>+VNVuxvBivvET%16apCx0kZgj@jTC=}vI$Lp>iWdBKtY_by%B0MYv2NM)TXplvWUSr53*BH9S@0`ci61I#He2^o5gR;N97aeReKKyPOp+9d3VgGZCi0~g>!WSWTblLyna~auVYY@8oZ_nSew-?*X=8)b0YuVg;l<qFVm;9V_l+Zy5y}9RDwtEk@w|*F<>)5b?F4JYR8KM?Inw>BS_bQtc2-Hz5<ID{U6<B9#U>!{2sll-n2N63_fp{QEP}-1EViH0#L}G$a#v%z0e-I7Ay@MO41fCsDe`q#98RdgnL^xst2QMfR3h{E)C|sFu{+?E@X%()~><G4Y$RA&>x7RLRdyZIJ*sozAmCE`GS_-SG=}$?eGcq?DnB9$&2nX4OgoQxCgq`3)R>7P5=Ki|5S>JE&4kUm~kYHl8yA(xHOMy&G^2t)z_OPisyHjUKEjS^wJ7dz02rOJ+hEUQ-?v&=7yBFHd9mBK&WxAAvzFRXxanZd4cU!QdW0~6}(gbzB@qtF?e@#BR3(cn0M9K(B+^4bqrt!U0Z>~jfXyqCMigGTmRST;ojsD4<=k)MLIF_|}W^=s~tsaN3TP{KOw&n}7MVR=`5=|jX6oMHdkw{l!_fw(n53;#A1U6Fo+`08>`JQ;qO;i&SP%BNZ0*?#oCbpHrY$6sG7E*=>bn6t+uZ?SsBR42nX8s7as}%JC1V}t&?kQ5Xhp$jxz6P_(!-T>R6zLRi&9yrRA6^F8J-E!f$##~QFuG-2WM~g>(lUz7zS4f%<h5(Hoy!EJ5fR0HfFvtj9jzuD$r#UBWe|O2sH&+T6J$n2n3xz@r~sLx#lWag4F9Z3)10Fa5R3}7sIbtGz`&>)%n4YC1d{nE#!Cke4kR2<P*thY*b#{IvY`U;+m18=M@=9_>I9WrJm<7A#vQ%4wcnf_X2pLDM52FX;%Ac7J<D+2GweJo(Mow^i)40!GDaefcdHkpm3B6(mgQ{b+e<e=)%<9i^qsX0VwNT9V6e9JYHaRcaCK`zy^?P8yrCp?Fs!t?p?&Q-NLX~&-D4F<DbS=1M1ffwTcvN!%)XBtTVgAP^h$6ztn4!}3CF12j`^B|WgQlX2M`f+JrhU7F*BD*X6Xf*4ld&|k%(e8V4zXRXf-bE&|0e1ZW-eq`wKaTJ|=h5Q#X&R(NI6}vfGVF<^_sa<aL8X#9yMizLv+cG(QqjXkv>k^r|fVD3KoFreF(8vVdYO$Uq^=@F;W{4vO-CR<~U=DAZTgVn{<3ph|SP<oduaxHKBfoEQuo-bwPcQP-l+m2qWcrmnjtXGxMiXYp$>LvlYopubens`n-Pdfq%*-m>|1?D?_yj9iA>`qms|%81_-Irrh(pHhD5rr6JBH=B^poEbK=LsevbBGr|#pUCBr$@n;I@jZu()ekD0vPor)F(o1%{l&n5FkaAzprClHf;0iq$`SlI-lypM=*;SuzGlVB`GsY37X-^Bh7;PF{O28)%J*x}*f|&#^=<vQ!Wnd5h6~-dzKhbk=HIS}XEB&tCmn}_!92G&?D%hb7Sn-oZh68){k5Msf1DHJnT$ghyS?<b@wMefkMAVxWjA~KT8W0XE34dAsri1!B)A%lY>jgZeJxigwok1g>BIclJcr{E{l7FzzfFkN>QZW8)YmaAxYiIICk*{TtQ}uqXhudx#*|g9KXF}?pU;OmVoir`&cugC_oF{GmrARxBJW|Ca(HLQ<V?@^A!b3Uw1YEcWV}psE}73vez`=AZiaT^*!#kWI}h<79yE*m7bE#7Uo{t>&qYT^FK93nr4@xmz(JLR+FkBe%e*ugtx~%-<Pd5Ig;sTWJC+QF|4s*MbrBAWC3<l<Xn4aKAQphB5~evx+E)P_+?>>cs;yQO>-5X^#l2}-3?47b$8LJ2XQ>!v=u!bl00R;X<CqL|YaDjEzC4)zRm@TpW_B>J9Sj(?Kv>3aFCcs}AeY8iUD`%;FPAGMNj$Zc8)1xczeTt4&52DaVPltas)K=A>Z3o*Batah7fcsm7xS8zofmjOICHcc)deGuST|4^v6qs%tz38#lO~bKs&1+XzibXl(_>Sy>!veA7~9CJce^ykDw{0Es!I)eNnA_SG<Vek)qo`l5Oac28;#d4E?5@BKs+}ZucK{Rm#d?~umq-(R98nt7m0NTVjYh;njY%8;6^qr9SSyB&z>~Y5`_wFdYD`f`eCXt;ek_-dB7&n%12M)LmF;!D$PA6CaAD<qP*tr@Z6&m3MG-~8Z7;Yc{rR3<9Mb>=fW}4$}*?4QB|7_l`$Jc6dfDRH94P(m-v2UbhW|S%<EdwG!>)R3JSuq2`s~~3x{J)4hXPmwGm=&BX!2?Yd0|=4=mEGB9#dgMR9=Hl`NM_U@DbYLnR^gw>Ee0CSW4WNZBn8##ObBc+g*Rv3t)wA_|>KMwWUaeLavs(x>mL<%f~&DZb_MJ(b7v^1qc^d<^xqgb1^+0h5F<GzLBE*kfNF`HziNFA{U)!LPEtEZq%pWBt*+Z&=ITzeHTLq6o;U=ErV?gh0`?#3K?Go}q2WRG1CS#tdOrudPf%uM)&v>OpLOR%>!Bev}-OywYel^gAt;4rxagp>0sg&$S&uwml@X`*wuh;y--dB<nOg)Y3iz@q-d?Tb!4UaoDx1>KtZI-Db!DfQk$wkPR(M$v;17?a!&9?j}t~)<BvWJ8VSDsXng)u5PFVd1|E*00000gFpZn93&eF#L;Ll7G`lIC?6E!2b0N-L<*yYpfm`pAe!MAMx;T+0U#j2K$8G{!9KOV1TP%j&DR_W1viij!(%f(36a;WxoB^U4vFcEf2N6oe^^{gxhGLy{b%cTyy<%{`XH}h*DEuUwa-2djU2*i+6&ZI8&2d2H`;?d&!nOwMr(|c;ES6%jemJLk`glED&d^bwGwY~=Xv5IrxY&x0L%Sxd?p1=N^GHVqRvdZ>579_Qkbc3aZslR0Eiwh{6ip(xDRWzSj1NtgdCqh?&)|49#>|C2x|GYZw6qBSbJTlWIFFEpe0s3?-k|R$7r&g^-A~zuG{R#;`<FXNnhg_mz}8J0TmG=j}vwdd4R;r5b;tei-re<5=!{mHrs4moW;7MS)t4e7RwM&<D?^1s9=1M2YE27SQtT8ZktlgSLw(ESm>y_0BW;U9n73y0tWryhbG7lILZYCE^3rdf!Q^t1CcoW1agnC4F=ug_ma;*WmpL&-7~Y1GF@DZ5Dad$@b~AAX*A1=K%n7$0bGm-C}XGq1TAwm;MRTvYi&)r(+hMHzfn#F)XwK6`mL+wKz97)r;>z;DumlDT44dPk1v)TF5b}0FkUDz|J7C1rWCyA(#=>ozH+lc`L1G^()2$NT4ML)DpU2*gP`Kgtc)5@WYro!y*&2WwYCV(d4iGWKIrE`<xKUT32~ayL$^HB+582#JW46308D9F(Fz+FDr|W>hQj>Se?5R)NT<184MDDc;~oMpz~FXX(J~zJp@pdTX#fGI0g>)09T86|7_F7=iJ<Hu0>a7mRd<cJ!y5oa0b<z#0!{wK@+5aZg6X|)XKw`@G5*{J2t~pj{tnd@Mz=vE-b1$Q{zPgxiNZp}Nzl-omRVC*C7gL=*nJO4yfoxnkt*o~WtIov<xpDERqxzLsTFwZEvMJGeqgf?Z=#G{AP~YjOT&Hh$8FKFb---<L?8t`&jKZxFs=*53G*HpaZ=x<HRQJr^i!I?Rpez5a*$8Lhk8%rgf$~jFU$TR6Ve%DzNg9dZ)K;KEOdz~WifX|u$R_+$}zp8JGygAmE%r|xL?v?nPs7U1~2`LrFAj@!(skbN~POXf$aWc-jmRJ=>!I@0A?T%xF@U%auoj{uAy&q_`qWEme(+&-l-Sao$Km9uKHHClr3Wq_u_6$=)Cs|(wyHk;fD2ngm3QlCZ>6pBLIOpSD1IgLxrBN6iaa=L2eZASKJ;3hWY%aK_T?K&Po4yk|Gy^IZI_W-g1z_Vyuuv&`jkaGEkF(Bh~V!RLaf?*!0_=hnUz9>f{BKvQnVi#3g-0`tM-1a|*c#ozDgNs}agClMGQDov75ZC~ba>2g(EwFoH!_=$i|>#=RI`%P%lqyG<~hVF`ZK@tD2WN4ILCcdmg>_(pI7x~$u`x+VpvmQON+{2;tJ-Q@0M92T?}BM&D-j&1~+W8nt__i%I@gGPU{*($C2c$&G?i-t${5)!TG8C(&Mgqjbb%Y$bdfI2BnCZ=5)<5G9`vzQ{NPx46%vtw0L%;H3Hi;Bm%Ss9k0QA;F*FIWLGdzHvj3|{bBPr<`onP5#k3YsU@4$IU&zDw1y)<C;E`Gdoq$3#jR!BR79(c#igeJon%ifCM>l{*~avasU2PX=DV!@Gx!gf+S5b*(3^ga&jj_`^F>S{nPNaw>X;)BuSrdPc6CC^Z&JoshQdBOB-nk*pYy;u2%OO)WVT|3bVeL+ags4VIap%N|iQ4(+-|yMlY-H%DeMdjJ(_Rn|wVQ&85sY+J69KUhK>0qsElS3Y1bDy8JPLI65feir|uS1vwUa`ZnT9(C>FdbIuep(Q<M=c643%KJF2Fzz}t3Q+P`V=R0~?}9bg;6W8IL@qo7TR&nUM3;&vm+m4pEx{JibOP8B?4#Oxdh7D39HG0eWoLPEORar5ABffwrErv>s&^ILDnu_hf)mBx-_FB8#ht6_c!ntfsPLOm)EY|#%XCXg|1ON|g(vr1yH<OCS5m<33ZGxkReh@4K!Y1N=My(oowXv{z>MU-fE}#o!g*AUavQg|z|F8<Qvq1X*{Kj4dr|IV7B!H{3+p*@PCD4xjlMizV`E)Pk`}eN@Yc4TwxC|}rI%ZavqU+(EY1??Iw-9paaxP_qs8*=ghg@%7)QrEZ0w<0g?NKNST}oA|E?{DFwhub&Q0N?s+;opu$=-{dVGNy=_Jd{VBuVv3t`&6jd0>Kv>|N8l1cAOXt#awJS_6|Nl#NpZ{0ysmPoFZLgA2tN@C#Q1uqC;Be3lau8^K{I^$*3I|7rnad}BGNfZJATow+lW={tL{cs`jlmxHg6g+{`9Y0MS*7@eJ-@sN1{m7?M3>ht~5)GLB7CLpA0J)+kk!&<zK_yBhIhS=%)tOm}HRmWsk^5%&Ennsb<&6^x6opyv{DZkdF3$kX=He?6y~q6KlB+C&cao{N`P%HR_c^4TUxK*J+NufKnK&Tob*Hkuewkuo!MTohRt-x!WI5~rC+oOOch&O2a}giIz~-}fwKW&BCkKv#_bWw1=<<+Z#0KFe7v&y`6-Xs7+CV4fY@kaWaUpnt&!zh0a~WdL{vT4T%K{_%xw^jF=<Qqk+3_XHP^!lY`LDwd)K$+bibG^q-a10Wni|t6fA;U`JOCwV+@;lhdT6H8fTO6|ievRkNLPx;=Jio~Dxl*1d4aR`-yw@Sn&8D{);Pv%6NS-Y@IeeFK=t@(JaiU*2QaN1L-rNQ=mh4CkF*@&=TQ_f{i<A(i<b+}7~=osm!Z|OI;vRqQ$4FBb=$(kc-mhmk60MSq*mT?ANlm77(sn}H3G>~ji%zI|7Flc9OBB$05SKxOGX(pk>+V898EUm$ap2&d~~2Q-~x32LXmad36mXqT?xm7rjhF1zeEFXu2!pyN*>3MFg{~uZic|CYbio!u6!(f4?ll|&Y3|ODQMfzGsmw}5!V7nSa%{!a<-`?(3=<qmP_`Z|H8chqpAudHY+YkX2Tfj2+XTwQ0rWW3@PoD#iX6GT^w)|QNt{Tvl+b9wHYyL(E*ep?TvC=EM}EcyRK(#a0}w8>wwWu;b=f*^Ccw&M)}1i7Pb5{+l^_sP#Mv_sUHnvqeo%I>Sk!zy}2SiW_*RQ=Xy_LCQ>xpv5zb?%`+g2bDh;9oMW#iE6>Ib9#DGmrMpkyjqIx9HuTdZm(D|GJTu^`GNCwxgQ=mAJ+I^q2|eg_M;M0_+Yn^&BubvUN{RVf_2W69@ySk}`yUmUV3GWz=JT>1!I~)*P7|jskP&EO9q~KH2S~jbC2G0wi3?QOBr`Nu%A9iM_JMckrgoHDCwFl{$S>rp4*FPa6%@(|Ov)NIBrNN5dkJttv-*f6F(09{`Aeb^+8R?0JtJGLjW)a%w1)EFsPK2Gdw-miGZfrs_=<h#3^pClnd}={&0KYNkoUK4vu$me=aL^_^M0jb^`UN*9#mYd>CK?S8mo^kiN;)LS+V-;iv4}}P*xxN;W-kB!8Hd$y1Uyd0@`#xtDs$T{eZ-;5vYp`@K1WK<7VXs^s_=SX+p=j23nG|7)6c>k&hf~T_H!6!v<op(z=+4=2lhZFt(`kxF(u6X^nbjmfzuvct#ti1r0zThtVY#MQiWKtSQ7wyKF@iSy8^_O}OBzY-hnZES}cEjxg7PD9uuDt%8v$#^LPdB{`+Gh3<}Tfvv!pLb1S)z-u#rTzt>rtfA!cRI;;O-BSfkBd$rJ7@Fe1+E_8xi!$5&_t?Yl^@OSmY?k#B%r_;UX!m;}==#M1vRc4vq;AFe_G|#RV2@xzw32z>o;l31RjMsQ3J%`Z<Q)qg_M9CIHoX3vcqLLcc^bHesc#k~>bv|GTJ2zr9l9PSfr-zVTzjah$#KSPEdV}99vvVbzU}CS!3vn{4gm&Z;AUpeNze_uQ5!1=g16ZG3_n&7>}3=N29i?XG)usMo^nuyWb-pM^~;PA3cWEdLPL)ojx<i)rEa)~pT%N&EAYXtJb$-2L*1pUJ>d8n%<vk_3n_5c7J$|v3a>v~KBGW(R`&4-kJnfRn|otq|EBVQ?TV?gF<c@AsLB0F7zNF%(^1K90!$sTM8VnbJ=zL(cMOV5DAcM}6(D|wj{l@_Kdifk2?W(zu#2x<75apUt|iFlHX*K3s~k7Js?E6_$umwq3C99Jl9Q8R#LHVWVre3#CpQQOlM9*Ru_ch=a-k$%at<CJCD)HfzFWF(mUlTidooM9xmSkq_tlKMDnIiSoV8Flm-hU%fv3?^u&FRQJRi~!=_#9vB*Grf=Hi712hP&&l=F)avkvCA_JZ`I%##<7sx22oxzX{v`B8T>xtf^#zn6ClaEP0t^D>^qp_U~&sE0Mu%S!cMo{y?}s$d6f7~Y7fielrgE1z}!!j`SziIi6^Hbb^VO}-68oQCwe8IH!&4AYAbl>BdQCcI3lkA~<BM|VsRgRH)UKrtJ8b*mI5A2z_moMWZS7FU?W?(V>ZU16aXSR1VmY$a((8#txbD)!dxsA8;(sJX{({&9C$aUGOedwstAUhSyb?m4YSt~7$iwK7VCBOj9}rr>!hZ8-gq1<txZe>H6bwBCtvV)PxUnH{-(z`pC*yJQ}I6ehq6vtMc!*yc59gKEJm{8~;$0WOcev@6W;9xjLR9$Ye!v8_B!g(Y@jD;}oilWx{_RXeRHOaaw2>JUeWV`&HjY9~1k+6l`1eHdEpl+h+;coZaWKMf8D^-Y1YHpJm|TXk5d=%D&UYr3D1vz6=##nIiRy(kLh|84>t&x1Q22!_HrHqlo*bFuyEf@Y==X7h1~q;)!}go#E)BX5{h_P^KJ_?ZGqQ^t@Z3wc0f(Y^pK82YJ#FVH_QEuv{JoS<VzbSOGtPCDR&d|w7Q9S3QZdt8HGPbrJMaaUj?itgNj`Ao!jZC47<ji7Gg;3|wrm{^v{JRtb(iFMNE$01n3pF9p7j!aFl+kiMr3<`LD5(2(bn4uQ)^wkjCq+g%c(dw&It%FCsb<IBXy!syU5LhsVob+)jtVu)clFKr0QJ&CXKUpo&xHBxL>jXW}1+>oHkMC2G-urkCi^B>K8jU2tOcoR{*EIMak{Hr3ah6;G0zt2ES5M9R5o&eA2PzCjp$fFom3QxDngn28Ov6jeU~8S*1@oQX0zs&P1<OIXK>Ep&E1Mnks(}F(CU6Ux-I8~BS1f6N0Fad9Y_SNGneVJ)Imz75%iRS~WROL6b+ZRMy#(RTV7Sk9kdY7H`uXM9>V4}*Gfl8SokS0A`sFzoUI|W`v+t4uxb}c1a3$qpl5ikhPd+|r63bAsASLDYHl>+Y;_=KqPG<E1M2<x24`Jm5dj#%dK<IahAT`2N_IKgZB9bN$<+H#VX5zmL@2bpG%K!-Y9+2)APXH0*n3`9pRKbN`!ZE({4@&=PRk)xuDwWZp)EyBDJs}XYt2yv=nLe@A?ZVNHdgMq$Zb3^fTtdz1$nx$-%}qI5?Fe{k&dbZ|V=RpA>iQX!-lYOTbRFjEGNj?JQ}+FPPW4oxV76fz`uvR+9@8HW57)#BVbJ$ydNNToXHmc<nus~K?iev$c`$E!R>0NWzP(i5PF?9T8Y2g}awds!9-43}#ugFmF*K2Gw_*{|gzQg%0Se0#uAzz2;j<yccNLnu7hDOQl2xUTkwsdW$FaiLF|%#HBq|F!EAt$R(a9mr)|*r9!$o*pXENxB{7tPC9lEsDC@99w77_o&m3EDj%}Z~LHik1qU>E|^^Ykvxi>tf_ZkJ7#V!zPN+TOmah_mDN5KYrLiZ5n|l{F1gl^vXiz1ErdMm;Ct36V;xr(H)G!2nw?<V!zqII0z88IO|9i0NFZk>*m)LQUr4T3`dc;tKOX!sq5i`Y#f9kyH<)`^!`rkNC*{*heU%_h|o@03-%FfPf;792_z$GV;|fJ;&41G6embjz+s|$@o>-@_%$YIB&;XK)$^g&BXjKiJ%`Z1~KHWI~?24<MWMb`PKi)>tLVX`h$-WbhX4J4&Ok1LS{|<%&E)1hCliWS-7gLIUj$AkRL&FCd(ICjfJ@Hu9P?2Dwb721DnpUik*rL^}(1pkF;qvyxRY@=dRt5qcJa#A}u#v``!3#soM(p-h^L>rhcA*ygum14o(oBtl17h=8eZMyoV}54;ra$i-G94AbSNb)R8d%V?aq?1ywxD+iY>rONEr8V(%0=h70^Y8Zq1Z7!w+p7?fReyuK9x5L+CRe0}5>a7HBg)1KXfT;eGSyZFL5t^j&{WfmZoDID7omq-m`?QX+`@ICX*sA5o!T!j`NumsHG6J`Hj)`Nt#o0$sTGml{iN+tsEZPKMH>5+h$HPE?H>VlM^GDNz>pu&Js{M0C4xK&REG;M~_6*znnZuuO^PIV2>h|U~>+X{oLJxeR_F_KH))q%MieTvxH1I8V9-SmeL-z6X&y~do)Ugprfi?xTH)Tse2^^n$a3V})#_pQmT{oTIlWWyhqd7@!)EB6P@IWa(r@f=&|HW#8@myVMyW0rwI1KH00!`{HrHgW3_a@VS(w-Bp?6PHJ_oG+P~5(Q+*EN`59E3zP`8B<D#z0Gp|>k(E8_WQ}1;+ya)PMlW>l~f6h%~%y#<-}{TLS@t8$-XBq?-(Z$!{fK{PY@gXP&Uzx;j_?DZ_QY4|F8NKEc8E15rIGUSYF<-Q`>=YaDVqyx^W`M_Tj{|zDE(a9lU=uvA_W*53Z6b$~H9;oPOflo-SF+3AyLG4g_{IKC>A+xheyi;jjPSSNY<WuRt^GQ+DzT(Al@vwrQcHWDXdnxvsw^m6C`OBOi;4uBWXs4w4%llO7`*Bi}pOw(j4r$6KuO;1`RTiYRj9xXM6McwCuM<vwbfcFL`$%9$u1u+=W}@W9)s$MJ1%j^n8UmQf@n#q_W0(3<f0MeYkK!0!&(@CtM#p4$rNTpqoYDG$J{JM|<I(*Iino7`hKT1T}xB^|YB2mt87p<W2*xbu$a;wz<{gC!brfkUt!O6+spJ<keIOya^m^AeV=T)54_Bnv57--s|pAR<+qz(N)R<=?SA@~rjA5k)Jf^Jw}Y#5rS>%e3nk!e^IudMYR%pw&(qpErgP>#RJ{BK6wf9a2ML5~^sJ?e;%|T8L$<k3tE6n1wYY(eObLdk@cxASE6Q#f5`L^_G`YVS9`ult`hv>&Br7)!l5T6#4?DV#8V<4iSPtP&h0U(z(arw?uWG`K=Eud+W@>@A5>vis%FTj?5aX=N##N5fF?L(|dpd8HuJ}BOJF7ATN)!F$7ebK1@3+tD&bIeYOfz&Xr$AQLldS(!yS%@vdBnDOkJ?VpkhljCKvl6JJRfc_nGNt2=#7vkTqT${nHvzxRtoOC|4i1?5~9PmNcmU)43~sy&mgWv%Su3H5kD`h&|C7O#a0q3O`axh1wxA0PJSiQaihto&US;H?ClOF98Z9{|cx{McvFNs$=4KSU{2K19$7LWwYP*)ly=ZX+=dmx>B$;q#NH%X{=J^ip<`Jz4{xO_uSZSpqulHQ9StOwM|6VhS@^EX<H*u>N(`PfE_}H&UCYSYnX_45MK7<h*{HAty6RA`c|ui*2;^WU{9m>D55+7MF?mb>ouJGH7D~4rQ#&??Vo3I*`X5S)vhf79vy%(Z3ImCT36tR3qE5)Z&PbqmJHgo<j*snHxVS4VPAlT~u2_g^48^SqC^OcxymIKXLd!Xn|8E(3((nD>@G>QbJz$FmGJ{-9aXruEusTxgyP>Qqw_Ict6R=5KEMG>iQFO<XzaQjX`r7pc*+oyG`G|VPp~|&Sel_g)koZHAmSsismU@^m6;U!M;lb5-MnPQ9U+fL_ZJtM%LJ|X4pniGx!Sxr<auUdMdGsME&1_n_5h^WPF!*3Bx#*a^K#Yj#@E|g98)+zNU(%4x0vLV1YV;6}1WWgV)<0tt@RJumpKq;VL!Xc%Pd2V`Lv0@Loe2O>g}aIh<GZsr7cH0N6!JT^UB-6&=Y!)8oDJR9>C+43CwMUP98tz|a$#-|S<ty;5*9Rs`03+`oCr-y!G49rs>?`tC^bQ=jg7)u~`csHNxemV~K)RPH;8u@EVBCMS6$S8AHaqW>>lajZ4pOTv{dY&pBYF-YT*GWF(Na*(?d1z!8^v^Bl-Ip<y=tu-G2X=TqQbBT%iJ2`a5Yrz^p!TrPk-<|-@%w+0`*OLt&B%2i@E=XRv4foBBkK9t`%^3BlLB;svTzu_gRyedd?f5NBjFaHcfB{&>&%P^1B9o~|c4cve>0(Gi7&yK9n$^+aNxoeximheTsssIb_OhIp3Zb>>2R0qwy}W~OY@r~(+AwUH`D@I6^mw@Uh}uOq9c>Ly-tIS!pvF}{b)5dn0<QHniEu)b;L9X*M`AO6$k$x6HZ;^1joP8gLPPWd)bqd~d7S(qBtH;D4+p*-O?L!+fb}jFqQRI;*_C)<tEuB7cySgqf*`-q+f(eoal3tdtBE6l)U=a|ppL%Dz^@Er0%6gWt)!I}Qep5ABX+M|ckd6#SZ?S6==`NKP<vFXV1_>HyjKjOW2RVE(1k5;-g`4@d2Vy|+@0-{uB)|%VAeqPJqHDkM9T>2LX;JU=_?^DIm-cljFDrNANowO*__ypilJxiKtf9i0l2bs^PX+OO6w!pcsAvVKZneS-mF@Jn5UwsCd)^d7PM(~WSd?=ls&{0zYXPFYK+2UrT!mSSw>i<aA9rgh`JUD`pJfw0f(LbqTkaNy3GZaP@4Uz2kLOFzD1qp9-A`43!r6rM@`RKr|D!$?o&R61p>lJjc}<H8@qic!<YdVCqrk?Kdk1b#pVD-LAV(Qi{8H%c%k=^snCts3>_9b_k5uM`<JA{t-NK>ID1cK5}(UJ?7sb5RHBZpLmovD48TGrU9C3=Ou4!Zi34idla!^9y-JD)=a}1jn;jJq6t+o(9T5Bg$%9bXuW!C@{<TJpxOB!jF1N@~IG^ubv2q{hir}#0zqm-fmL@blVJZxpHt;26DLB2NpMI6wXpl$_LKWI>Gm=%d0QBa@{L<lK2a=+^l^Owvo+F9Qg21Mj_{Aa*m7kvOr-AYhwTk?ROy#sAqW}41)dmGAwh7StPNX{wp}KVYM5Of=buFlHFO?5-hY<0RdDXy_QkV_WVHE<!SIJL%*oP(uWYh_3NJI$}46S>~!zR}-@NoFe{qnXcX%(42vM>tui=*3nzl>ugfRgV^m<bz61d&bLA)Xx;UdI50ZBw%C{2x!yqy8s(aCtoP&ID!hU3_l9KH7Eb_c6$20=<V#E4S7#K1GQU%b)%cUVA*SQn9B<yS&W|p1s|4Ddg?cVc+RFX$pYjqwn%JFi>9A3n^isIE|i8U#omgzj2mVdtSj$xP6GKt2zrA?vtZ%&z{0WRg85_riD_S*Eq6n)CX21GBb4mtlWxEnu$Xjz%l#r!aFTLdv!*w5j(X0^^I_y^Ge{whHO=eyIMDB;)ztC1<XL}9jc83)?RTOjv~f52`*n($uJ1b`?exJym908!QUar=7a-=-bPmWl%y*0wgG-6rM{@Iu_lsx!;CP_{Cw<_9(JxBVHP1ZjYiecCr2x+81l(Tr3HMX0n=yN9B%W->pKr}uo`D<uj?@QImOKOahVdIi09!^7|<h7m!Ym#Q3s`5+cE&~D40r%K*Xx9otSD;l3%!2VvVIH2OFKbN7zS%0znv(=)PK(&(7%Vk6{n{ydH*ajo#H^<Obxb8ezVA7?~(V`XNeZw+@jmX4Ms8iAs*(|0!Uw1qNq`)mRjUSRk2bGju9W=P72@(%T(igo9NV*ArQrIM2h*av54~JyWCVUCe2>DI?HR{cogFd4m!c+&-~J|J|0ykNRJNT6K!pU7{y-O4pGK_}iKKYmUh0@t|MLKK5EsA4Mf<(SB1)k)|jA1!~`X!(F^6)QJBfAs!!h7fi$?C`y^8OL?n|`Q30T;fUd-SA7kkxq&I;6KW<0ma4fAq2x%Ea+<wI9C@H2Gl$143Pzfe%hwsjP={fULc;D!_DJ2>eYGC%9zj#G$hYX~yn%;vTu>$lw2|3bnpmJkU<xC!u=Z>aI$=nU$zHWmt|W;V`Y?&%kJ^{ugg{HQQz^kFAD~zGK+81L0}5_Xs4k`{fI)ZLEgR$p5zvA}j5mMZ=&4t4pu?2q)Q1)ghx>hr{~Ad^4GYUm!C1$-yXC|43!B*&JxN!ux1F%*jdY@WJh|cQ(n~?oZ6#PM^d(z`N(*kPwS~gh?<g)o8CX?4^>60s5DuzHhG#VaaAS&N5bkN~YM`rVD1;yHK#QD#2g-;;DR_Cl4uMRwwXj4iY0`VtbPbJKONbuLuX-n%$AGk&w2jvkZemHAIX$XYP3910twTeAP#WJ43h?nBZU^4&h`H&|j7ZWJC7Twdp?)^BM3rT#6cWw{ca?B9>Kd!EbASUlb3ffGb?rt(G>Zoa@MDKL%zBb$ttLm|$Jy9h7t*s`7(L<dl>{ofvuZ|lA~W*91ilG_CjKN``@fM=Gln$n!;D@FTVMzQCt|9^d!)7*I5;u*npXSHT?;Cg3r5?HI5*E?@g$3T8|*KhAbPP?Y@WB<u#MI?nlmu&Wmv74sD~Rhz8CoLUYfJ8>@0B-7VCMHB{AJ3F$BQ`47xJM)0e(#qVW@=IpPuunwx^(Gx4gBJko+k)w82;<QNQ6Q@F8Xxuuy8v!!}K`9c_jf4#2EFU?T%$?M#)G+y1V>_8yM8?+jCTa5s_jvTu)<@$H(g+MgzbEwPP<tH15g1aBO3gk}fr_#JdCKE_g$^X@TPcEquLf!GmUOhphYj<-}lKz<(T?*P+g!;6ET|{H1%Lc7z(}p|&7b7vnHZ(P?*HN?SP_|8>JuRTZX#s+I8LWKSU|u-|16Rw02k#`ojPo?Y1!v+K4usZ<-0&!A^c~}p;y>F`rp$SLaG)f+0pDOr+cJQ}PG*>9Twx36gnHrClLb37_ys!HZfR9^9qVSY0-z^<HBoSQO7io`n)q|kfpRW;=F|lhqI4-kKCAlPcSFdW5;WzT1qnTG%0;SL=WDvY6+Hv$*1->DTu_2vif`gzSSXDn2{*D2{C04$7<9+=(qFGoQRSR9Qtm90L4lNAj*ONTdBN`4n>HrxI#g5u!t5ll+#j%(Kg!DcuHn;xU0+m#!6EGjrhE^)zapjKb5&-F{JPvj@Gsh{3j$^wFpjxKzflsjpam<<ZzAzvu>FBm5B<c;Ok}?F{r<X&I<z&K-dfRWWy{ep$9eewl!+>v#w;H34el<))1{y-hMWeztvx_?s1|zG6J1U@*a6RS|F}uQK9;kKs#1mIhT&HmVTCQ-gDR?ahUXkrGeqVD9I>aj7U^V(r2(yZOx1R8PVC-X=u1vt!lauz+m^-TQtmk7>I*Qlo-kJQ+j5khgJ^zP9pFp;t|^0Tf6ZhPkv}!<m=v~=sd6vJPFp{-9Fd=cY*D{i{*n3;tA(=ZuN)PyKQ<Impz1<ts=8<Iiq1-en1C}go72ruCUbJeIXf}jb(|d;lLH|N!L#s-=xTKQQzT&&5=63VR`)MN(W#NkIdR6CF;zbzFfvyVo^EEh5F_YQFjm_?)~cl`&elDNkzlUp760%hRE&B`7La5A&`y^<-?tnqX$P)!AM#j=I6LG|IZe`YuHa>y!KoaFs?E*3z@@sJiI_3Xe!+ZCxZ)OUK2&m8W4KO&tdlqQH_?AH1Xe}zsJgL<3q`Q5*+fW6y%+e4+nH5YH#jqUBg+*G3=cn*mLotIGf{{JJKFVW!-1nrGB>|3y5`87GyVu}YQzM~9Wd}t{W-mLE2oP>)OSAkWOPa(w$hKDJeQ==fGVdU{VRwfeyEi-P-<9k%gYdy9QhWJ0O62KqH)!+c;62*5L4Rt`~y+OyxBguWxm0{+%Cd10}7)@2BZ05>?>sXgF0l^>+cEbMJ*!(wT(vTyxK;%LGuOT?Mh?%yk0Cc!p1aK%!rHNHKe&biFG886%@!4MD=ei9cu5vqk>y#{c$2L`PedCd?e?j_3ro!<MIfzX?l8Ojr%6nU&*yTmcVe2Gh3OHJWzFFjlioyG61X6Bc#5_H73c>>+(8vYRAr360ibRY$nq?u!9J@g}T#RloEzG1^%QjLSjG7QcZK&R%wZ%v9Yc{X3?iVSgca&<$fD@auT(#pMX*U%aa<1+3?nxbJgEK<I2B)AA=D8E8@fjTq-2SC12}CuFC+cNG06Y(LNr?2*a~H!b+3sdUIdjT@|SJRJXt_PBCQ8$U|<<_xXt}01+>Lo;!B-mZ`yLx_f~}=e3G1x+%YIoGeR4GIQ(1+&K&kgMG#oSJq;DB1qwM`#M$m=i<u1CqzdHf^(f1$Z)d=k3?x--1>60sSZFCOPWsp#s6Xxdz$v~cn<q;B^>42ncWkHbYTO+F<DMALy4~BtLPvZ<_b0e@{a{DiA-;0dLq<|wepa{+mUX`aU8N7kRF?}hOldWA#b-Y3A#DCdM=5llf>;o8HRNg@E<tTLPQ?iqNTFqJ2q}qWDuTW91Y&}?;C>TS7h1VbWA7|vM~|#eLW7&aLav|7Ey_h&JD2ES+1+0#Q<tJl@sJvosw;Ouu?U-I#}jYLex*2d{t|bAJb3qDEY6~A=xetLUn5bSJ?)_NjXlS*|c1E_=GKkjm8$eK$Js#ZL2AxtrA3i2e4!(1ys6r0Xiz6lhK4YH74BnR1lNH>B<2#A|PFdg?z`RlogH$a_My-HD=JClL!+9Ds1$AQ&RwD<a<K))oRaUTWnUJvuSsxMbV0U4m^xYN@V+<dMd`*k#m{uoN;-gUhO4QmYSxcHFX(HzeHO8F!hClN?xL`T^ydtr+N7cHO!r7MVy1RU?*ceY>Kw6?V2da!Mp}{0u53}fgV+3>3<t!<r3kN{qux_4zYlsF{-U#qI5zJG>8}PUv}f;dp+y~Dgg0-@jcaL{DxoG>w0rSX!&Bz>C(j|`-b7P7eFR=s}9x0$%VXRSQh{fE?XHeQ+nYvf?p8?)1u>?lk|;Z&&E<BJjd3*35Zb;17i$?r<o@0+0SfEaI6N@FuulW`L<*On|WJgev||3m6^QHRf(bF59@q2tJIJeNOQLIG2jj(n4H6jwqK5xOoSHPp9w|6wp2<TfSjVDrumIC>+^;1(Z~Y^6;gQd{pLjU%15_s;;roMglS@lli6}QkvK{VL7SS#aba?ALS=xNxbH>P({HbkBVL)7v%ObJ%JysgWh!K^>fi&WHD&1yqHSQLnko3Eivu1ikY15$Iw-*CCOk%g@hWSx=K&SKVnr#wcZOlMHt^rXL0Q}97%VU-Gn*3MBs={YhsuhMQbF=OXF-9j$;z3$r^K`6q{NMcFU%sJ0Hw}nvroJ<269lJvL_uSTv_=&*FY%oW|ChR(Ka64<oIb@4Gp^M_OFQeQS+PtI^gRqcQF~^Jd8yF7O{9`z0GHa;((-NCEd8-#O(!G$h6p&2H7ElKox^wG*r|Bv@T%6zm(A@zX0$*H-LK$w{vZ5uU>Q^IyrPXhK>ER%|=_`eVYVeXbVdMK&{c_ESkpUyh&{rb?|bLLzF%AT&9Zd&y0E{2&<=mC5aD;opks&JpMt0oF{t$W@O!G0r4#c#8(yqJl!LF{F<MPr%(9XntP35162GAbs6mMf@dy38A=@lF!8_M=<)z>hh%d5O&qc!`!+aOqN5<@cVA*tX<zcYy&)3oFZF}7`xs0p+B2acOJ{Ug<;LG^d4ai<P;eTGc``9}@|da5(8dSMXI@kg-(xuL=Ud8!G@al9lQv2y^wM(Y;JT>%aB>l8DY7~H#x~R1;s>`f1}<$D2Dhz=EioDBu$cTfJ5CPvKT~TfH&xYz*Ewu{=P-c*;PHOu@K}!j;Wa}Wr^;pCSoFZJ|7vH)ktzk67du##$z*c|@t$CA9K^wH73sjs0GiDd8gx+Egv75k?ZlZlvd|)=HYy)yz0xGuVH^Z3SFQ@W{v@uGCk4a<8RW;8M^i7F7f$}pfMtCF)FPPS26WX9ta=+0wW?#I6eflK7w<N=J<S6VB|!`=O59URKt^Ej7q*j0gZSE@HC&J*DWayK8J?ohknENxjp7Y?U^NZImJjq$E?L4%zJ|@@l;wiak4tREDK!4H_-ZdpIej)($y^iS5`e^_gTzkP;u;g_=a*T|sS5P?lyIbuQzn@aPL@cCAqBNr{#cKsw9r~BgOH+cuNSetdcb9oulJjSU?Ue5oLgcj$z3DKX{2Y-iT0v_GQ?(_n$~+Vq3THF+;C|YeLqBS#>DxVPHYEpD|wwn^S)FuQ<nO+Ip{C9BssZAi>UrVEQZ}dcgk440?IMKs_zu`&14!5Gqzq2_)56J0BEFUxG%ysjJZbz1<2&ix<FVUMwfGUWS<pZ`pnegssKy_h1Z)CV@`4qH4(=4U$TbS1)a6Ad}08+c@o8g@(ZR}7X58oePR}LLg`bAOK|J)j85UKfJ;a))Q>E1KFNCGap!Gm0T9vp=|+>&Bh#90COA<LNe2EwfECDYi#{VzQxgrS_b_Aft)>dS9gGF&BIi%9!392z9~AU9dwj~(b1?$&AHN3Z<#Uf=5f)jL0oIti2z`E+z32Qg@E+UFLz=t{{bL)Jm<+*2ua7UX?L>Z%&G$j<GR9C(H1{K~xBHlU)1u-$ZcAtG^7X(!Qk!N5iE=0^UfJUbb!X{r0jE<fE3OUh=!#rrU>*YEn5ayl+jpga^-aiFhKwcy<hSQ|r13KKhybAYD*yC-<1hMV&2U3PL-H=`b7wTHDG#=@x1@3qp@uq6P(yyzVTE_F*<-KU@X+2UY(Y=gsT*4Yu%8J<u1pihgA!r@M2_wIwS>S9*s1xfYxXGuy$5lz;W0JOriWS;QMo*QOccQ~1g{_x1ZQS2cChbl^1tWo=LJ^Y5G`q#X061rE>0y`8~SQtq`c3OGzN(sM^=qpVeorUk^jLz;U2YHwAGK4mUkrT$wAp)cwjcu4l@bO{hoWhtb30^gb{pis)d=>s1kf_$*Udd8T_`7rhQ1T=`NyjbOJuxjQDi=<E9&@2>MrXVmjqo(_;uT0&S82>d}{)fr-nJIL@RAqaCgi#9Z<vmdzYn^C3cJtc$5o!Ab^66_MmeKaS%Z0`s{;I?c<3vT8%z4rQWR@uBAF4BNT0SiLgVnQz2OqtJ&zXs*9E0iClV$K(R&V^TS)YyaVFcVep=?{G5qD(v`YH{gt4_u7O;)BH#UZ{GRy)<J1hU0$t!)R4vXI{g!LJj#Ay+Tnk}ryjTupdxe|iGoow{Oumcx?JJxe_YX>iwDGjD?A#w_-|jw3xorXrOud{YYrekJ8BP7pJVyf`<7B;qC^R2kjJ67$(K@LN@@|}n4(k`*o)Q8YD~%Ix&B?nTsL)gh|Q`sEi77%NGEaaEZv%+(MfilUr=MN%V>@dQs1Eo9^>a>*v_y2{`Uv4Q&SG8lh-Lus#MeO#Yxd6is}G+m6mhG<F=}47|MS|YdcZ#?h}qFYkg<Eb+2)k>5Z{f!rNBZ@bEi!%uUhZe*Az3Vu%@|1{Li<yW4h1uUN4oc7wxpyWnM18U((<{ylrie==EUD+EyyJ(VpB;8oB2FOGKmT_4Y{jpzSAYMP(tqd3iAaC4(sF3cQ<h`^I>oF&EMy<c2>c;LL>eFNbC=dMrPo%q4d#hYwn%U$W2NJ<670+c#a=UA0mVg!9`ao!BW`Maa%mVOz94y066u{COw0&Rq%WWhxB@=#z26<s+-rDP5c3`n9}ZHb|WxuR^>GtNsT0>bh2Y2)5v?(5ZV*K@@+$dlIw<z70cGl+y-^u%Pdm~M8M{uncf_znu6bg7i{0FGL1988~6o12;3>98=%5dbHx@q$Umu&`3QqZI4#2+azBO!LM|^>)b&Lj5v4e*|Ab0n`v5@^D^G1@_s*p)R2pJ5U&u`SW(F9aOpnrS7i_ieV+j;3)BNR@ZoA51fZs*8yuv{wT!A+=Gq^@KIh%yH^B!6e*o?zLOQ~>iYBoA&5@@rA%UArm3oc4PeMR#ui*X3jRonz|+<&;i&~*O~Kf&X+_9mHJEPCI5E!_HLH%j;t$JWGqgiPsgO0*C&f?PU)b9B=>Akl4kd$z{J})PopF4MjHt~g&UfxMhJh$hK!@aSUcU{pxm%3<A3ec$X@<6>zi}H%`6*&_L<vzNB~@W|tCmGy)wo9Fb+4~DpH3??Xs0dOi8MlaF=#P?kTuQ>zn8o(={r3b^piWJ!LIjycwZ8!=U2=g2|pmha_xeuEXZ2i9kcsqIqokO#ILDi*(`04OFt;A&~sDvcu6u+;D8Owd<|KFEV-KrrY>2wCJ0a}-`*J}g+6)*<P&#KCU3P9(xI9#2Z;5`ht#HYnkZ*L1NAfy2b5Ge&m<ylRmoqraz)!|*1`ZH35dk0Tsw3OwgId#Y{CaC0UK7Fc<HhrD;>vqC1$Go4wj^ezT|#H^xpR{8ZD>L1%>rM3&A^vriv@gdgd!Fk#nFUlz*L=y-=n%7@C0sAsS#ETqEWS7JCdR+c3mD3>;!DHHfbmGD-mI|Emb{6azrpoq0H$Av8lcXO_+&<B!{;%j%GxVBz+i?xrW4xPhX7&iyn%$Qe5W)RweneC4nPowC`6W-^ZP2#&ru8Yfo-5z-yTeHu6fr7*3SbCM@JNA(}JIe~En|9Zy&dJ4C!Aw*+7XCPR*cdIZp2?!cv`BqM56XI%j)3GW$>@8unjR2&k>-GCTDyh_y=L1ZFkAnrR2`%aOH;k3RDasE+TN_}oA%KQyyfO2E0A`55F_va>_JVj2m~en`1d7AO>eCM>lM;5hM?z;1S{RVYV09@UvGt~?#032^P>M%*fdqGaNLh0}M#I?{I!n0(6(>;h9Vo66Dens(Q}P7PRfa@mFZd!u?y;@_{k_b7f$c_{Ki#J}k<j|1FvMzkxKH=RU8mTos}RV#-ypw0<#SfEV1@P@nozVH@AM$d&opRcETdy~12ohnX=yn^51|=Z%%d0LG#VJi0F84QLTG7W*oz2iH$@BBX_)2p7v(SctbT|#T){8YW&ZXiG0siIK|QXz{#&}iVH>+?`ifefl6~v($l?v1s2_+wg`OMDMd6x$G!~(p(t->a&XlE8RUxd>&wE{NAm@0ZvHJ&+)g*J4kAKlPPe*KOLt~d3{+L|(=q!>@agX>tNu)K?aUS3y5{(CRHV)k0bT^_wLysFdgaC@m{{peDw$^ZIVz<v|YsauU2IN`iFU%k&x&52ZEdOEs@K~Z|Oy|nOta%>I4lh$>+NGQ~y6?CWrO%+=f4A!AXO2mnwFMa2v8VsI7_S9FhNLCCc$wmfEi|5j4?@o96tuS&X@8Qd`1dFG={H(3SMA5&z6a%>rKX4UI!rCJ*CC_L9eJBPBuLgs<Awn#F&0@TEy#}jq!Uny5Cu{M2F6Bss3ec(2fZTE5y(oUj|A|4c%9%~@-$=}1zWzN?E(9}!l?yU=amVLVw+5bh)3}4S=>Wd9f{rU(%*R6*ZS9g?F(Tt-%<3GY3eE}ekooE)Vih}2Qq~(Vv1SDa3WhiKDI{>ya`h<em9=R(2_eJ*lV?W)*{Lce$7M)$Z_<|HNaVAst<D<>$GJpaj&AcG(BP|6q%p|^BuOYm7l>h=4ke35|f8U2Y(UdV<UB)MS|4W2h#m08Q>8{<p>BtqViC@2a|%8OcSIU$E69+H%ou-)t`vTTD)6IP)xfl&8DnJDjzUk>3(2JgH9$#x?K(_0IpOYZT{SNU`>zy3d=VB-<`7r30sbdKQikhU3kJ?>5-5`k!oKF8N_P}*0>USX(`L~WuRL(eGt?@+slvD<<U;?(av#FG-QQ>@c!XpoHfGCo3qC1zFDwBd-#Aw)`Df?WmU`NjSWMihnW#dmgbdmS<DritmLp5CSsYvi56bT;s0i^j@L$w7%+)ev}ti0s7p4R@ZRJWI*x2-pwwOv2r_V$ZSnEJnaTO)uLuci!P;f{o|nBXIkGW1SQ@snnjM!YI|y?Ok1~euhV&jmd`C3jj~2d@U<Ev;g-~snuVX#Q4X%G<bD`M7-?Brbx0_-_0MeI0_Ph?#@0EEDb7@gB2suj(GM;m|sek7@c8WXN&6JZC9>xPu$G(i0KENGW76&QM|H0hbabAc!fZ?6Xtb==!PKIx`?++;IzyYVI47m_{Us{0Ww^z4NY}_eLxNs~>J^4wyJrV-h6l2h=WSE7aFs!VvlyZ21EbdFmW`aw1k#Pwl$9ioEa_Dt2A3usyPvc<y4xpl_&KlZ~0hSyvZ3%$fY_XoSF#wyxKE{o7CrGjU60N_<b}VMC-@gA^tC-v2A*u7(D_)~^hD+BS$8uSkDRXQ*kCn$nC-2Adxq+$<yp9$^w18UfVB=@G-E`n^0Z94?i5w46K3<&!qX4nC=NKxmX>BfKO=dw^xm3&eiE)sI6hbX#br2fCg9$e#(K4onvm(Kq%z!32+J&qzL!6x0PuK}$J&f7XHzO+;bHX#IWPH-IMQB+1k5U9lT2|1YK>1k+l&p6z(Apo{O&X+tC}>dQnxsD9Kobx$-j;5%+uT-K0D9wErXYm0J!Q-?paY*MYj@>TlIsaUel@`(V-*=H6Zbo0(nt(5evn4V@FDCmky#ZfMSVx3S~D~wa6TA<Nljw3=2c5w^2_pY$)DjM?9|WBU6YH@g;PNWj8;IQ@tHnSR%1-<9+g{~HPSBMAap%BIEzTU4m!TPICKfS_tT~cEKs~*gs^PS-8tn&q5n!0bT%Dg)v_j0k|x3N5<IY6%u3HYxENdxxnyc7S<&|t)QABI7}jO<#bq|*a~>g6bmJRU@}m9*tuXtkFIb3OtpP_M4NbbIQzTsMHn+qWGOQd7996!+yUx#Z)M_9RURg!*N35ZLKgcamx}QA;WB6db1^dFmS@G-)^0H_E40^-=*)0cENoS*u@TW~9K!lQj*0UcSgm;U;1H#8Y63(p5ahQ@12K1q6Jb;c~l(Ec19vF#{!Gr54*LbO(j#uQE+9`OtW%jdXO05MW-;&jY$+tYl95|7em1L!-WQkNYehNv5>&lFkKwL6QJV<8k7m#nHi<V(GNbFN!c&CgL4wmwYQpxOr<n;rG%^L+<os>4X1jB)J@U{OyWyDn-U9%Qj%GZrW=-Y=_7pv~o2#B)c5sd1H&SfB36zX`tli_0*U&%%gOA%icAK=xhl3K{Q?#}fx%Z|;&p$HU6DGp4TrokP;<KpTbc!$7IXOxI2<(+>TB0eWxXZ)H$$SFxP@FO`h=^YLQh}U#&qZKmMpn%cAA2{?*us^~8t@!C&LIVxx^5OzaexrGaF0;bUr4`GaJp|O+Z59bF*re%dLbr9~Xduy!`dPx9KfCVkInAG}Niauhu(CD@8o&mXBDfN?K&72aG=u&U%YyKW#2EbY894w9q=C1PtIMpuwuEySg5GB1RfuJcvCxa7+@dX)<Twc5Ez%Rz3@6drgCPD?j~@F*U1eab|3^4!4rUI}CX@>s2%oyG<1uezvA7oO91cNjC463lOpEIvu))S4&ByH&@OSJh*g2aJ|1)oinC2?~BA$rXmq4i&B&m~y2G4`O*Odq%TDk%`iYc(2Uq=P`LJD=Eu8Lv2pSUDweb{=9!v|o{kV~)jIVYT9h>hNCgM5W9Uqsbju@7AZYNhcZmem2sra<C!K8*CsTx?%_Oq`}VO->1ImJ|=}bhM)pHo(haB-<8Sj_|r&cbF_TzrHeRomDm&02=wr_?n!&B^rM$kr-Gt6EZ=eZvMoY5erXnqNi_}xOD6!5EZ%wI@J!@0P06IBu?<oZ3!`DTUY8&3`DonBp5hI`a+vH>aS7>Mq~|%t}o)K<8>j3!YGxkT0zqkH`h(XfCEu_Q74Z~=RifktHFz#aBA1)5;&Ka?kR}QZ2oPQ7d`uwrE{o86BiIK^jhPUpGBMg>mFu_;ipl1*<Tm$A-N)auj&rhTleg3p>Yz3eBgYbL)m4RPDWWp$D?Kz2p|*r&ZH!{0b*veA|z;kvv33)!zySY(8_+(ELzHZ^b6g)59c0kHIA_D*nAnM^fKZVlbU`7e>jnZ?e`5;?^9jYx1}uv)h~$s$1mx;uOg=f5E7E4Qjq`JaNE{%1&J!uniHx&?Vm@M$MR&{fvk8?n)IZ~8R1&(S`W*#MJT98|1CDe?IEpQ@GY!iD2f*Q648_fhtLf~+&J{dR@jKuzKNHE_X6Ko^nx95W)YAQ$k0g+KkCx|Z@o5AZHBu=RS-dPix?z*LF<t(<S=(?^b6`W1k(@=hOi)e(D*n_k5nmBG_=8ONCvMn2mN*ZOZOASgdV*N{XD5h|3_OTzE<Ge!CYkel@yLY5V8W)Yb)oPTR8N`cWPkpMr=tzM;0RjAG3V)EqQ(e)356-K3&JIVOgf)VfAr(1tv*_J8Zmbtk`>nfs9RYf^gi&0Z1boBr56;Fd1~Vnxhbvc;mm;IrEL8p!|E>>b+d+=d{$U4lvS)5r_dRq9_W~{p@xeFI3Hw*e*&r5E-dNo`Z~&)W&p%wOwxp_hP<^)eBR5y_pNkK0;hIIyreY__sEMD0f`Je*ROt!JAWdbaZ6GwCfW#vz2!w86EfDL8;WMzJx6%8H7SP9>_{#=HP<En2CJ)u(Bx{kr`IzDc{b(6_xxC$$lp<vzSV&7FKbrETnr~6t4j_JjP%tH$z*IOFS7p3Xi+3%P^dF)0f?lh99a7P4ZW8k;PU<a(iF|t8jSz6>&2V|00A4W_%QpUF#=aNogvET)%m?ys~br95Huk`iU!gH98tE6VkWGEJ{PFi3N)wCBY+O)*?ncp2uCJS$k3#gI>4Fu##UhLC^NNs+1-x@eTj}anb&l=@ZWCc>L5Hu%Abt6Uwjxqtr#QY(pgLD^%VJ2N6#Uh_tRqHGP)A#hYLu&%E-~rymif&-a)v5?TT8r(A2Thp7fa+vu~90KMqtYwQ^C{D2vlEpA|zFEzc_X)B5LYC6AbzzE9s^?Ms$VV*_Oa9fn>S};z+0L<(`6bGcsHPwD-2eZ8n_-kPD73iX>gVn*JR}rJ!@2WWo51DK0jF-?dbUbRQ$*PJ>JBWN#{17K5A~7u@DW<8*WLhHYDbNCeX~_{j$SKK38yMg3BSibNx!?opqSmp$aZxiM>tkI<j26B-ZP>_s+w~&AGu*mUdu|f>D=J<evmlOzyK2JD>u?AG_9L7xmZeU6Ma&;iAgTW`p^Yw_g3ZzG3TOb|20>=Xy-n-L3t0~~^4B}AmLB--vcB_E4*3m6?x_)TfWKaBO1RWi7@Po}rQSaAi1@lkFyn<$68wWKr8(*t+nv|v-;T<B;IkPlT8asV#}ZjpK11!VE@3Ria)oI$srUI-Sn2%zBXIZ%^Kk|5>F#fz?LW6`jz~vcvJ=dMFA`HtoHr#Z7I>z?WkH6%U=C(`;i5`@(EO$4>1-aHunrFEMz{bNR?$i(MHZM^tjM#5I~n-Xeac10J<!M4uU74SC~gR$P_^&6EFGWhq=g9w0St)Az<f$>s0D9XMpQyy+;vHx4lh78eX!_nt8j=n?zWGnH60YbSr6Xt!f~tR@ArJ(#3$Fermk<58jpr2O-V$tDam`4w-X1r$v9Afufg06E+9LjVJ8BM80c#5SY=n=0m%nc=baV?;9oEl-9nY)U>LW=I)8y-4O~T1siQU9?}|oL-?}JLkz<qNS?*01&UdP!MRvymat_IMA_kf#Mlk#P8h=14|D;<P>@?7Xa)Z%P|5i+72X^_;?lHVXd_N2{PR<A2^IZDz0nOnR(pGy2p>k>0uTMAyLzgS`&w+?ad!PQ6=HmTCfd1PzVH@K*pCz#ZgCU=~Td2y!^s9?bb^0#}puZA6QmBltJn0+n*9BtFqYs=sFj2hK?wLdH2ZWj!N$sMpCBJXUxEp?CF;kRs6C3Io*tTA6O<epikqdutpH85;-`{f;eXzg&B);|%Irl(+cud%}Q)j&xu!5G_C$n+(R}NHO_cTds!juX$Tr6uC!zM|nBmv!CbByckFYgFUm=)pc6PCYtkFYccJGyJ396|Ov9rO#3MXe>075jNj_k!vMh|NBH!RH0!mUFn;gck?_q}`%2!1LymLG(YBfks(!U|@usuA&wp12`*sx~V;ml^}n)YI9UkQ;>nbA{fb%IYem!F>gwM-@@s4Wacj>DZpcYl|LHkM-ss*szs3c9O=5F0GcWvKQTKbJH}&W>l>w6OEf0GXu!dBA9yu7B2hOr_>5d4w?)QP%dK{fT9jG8w7*QBjfe)aK-e_Dq5pS$_SbbFzvG&x)fJ{LXEHI%X^~Mf*Ff#9{--wssaC7hZ1Kc^B$Jd?`y4<DWT#$zokg^5?2>Xi1I{yz@84+!x*+&GjW3VuOac8m_?oJ&xXo7zhy48^rY^b6R9z#|4pkXWVsI2QWf-*W$4uAh*6RoQE?TKjw|fBXCk@$}$|NFJ1fy>0g%*gSC)rlJ#lw1H+B6*q2T3NAUt;6-$Rf=Da8iRifo26Ua*=lLrm%Z4ZMy(-d<!!+<d`Xa*6P(W5_-Fwzv%#_F~-^&=9?IA-py>%OunnbO4@vN(NwitS5jY9qrP?(^;xao(iHbmdCH2dtxSnRd<MZ2O&clgl@C>cj0F`<&5ISgE|@XF2aCh1d)2WP-|HBb5-bNRewol!nh=aO%%XNXbid{*D!ZUN9O|lGK|${M5tT%#EnjMvush7ASYbvA4GAg2mj7~$%LM==M7=vg0VfNq4NaBj={T?-S-)GUk$DyAB82?|c?@W+AdQ||sU?(l334gKWLl&khvXN7egG}+BK?~`jivQpsdQ)l3~8(_urgN@DEsjW4Bu`F8)2lvTZ~V+AifisU*2K*;-t7=WA^=+0ztNx-)Ho1hZ!}8);iu;<{k_Bs)`P=I{|YBt`fMA=yY@;$ZAt{*@phtu0eF91VtWEKk~-9z>Fn_0vlA(mK4qH7oH1s9y@331wgf+IPxoETo3sML}Z7!Jy~x<;<j_KJ=r5n?}V(#tqPa#VP+s{uu`XE?b5ixD<!c=mL!{E!HxmmA-PpA6b?N<^l)a^^)YA+Hw}9`em%ht)C=Dp?^yYO06?9^VC!#r@6M0=_cjPIl0e0@3NHSug0V&Sx{3pZxglhLIi9-2o6DAmfdYr_bm4`T<DmJqG6xA}{(|vA^RPStTWI%CeRuR=o0cyM#{)UW;GY3~V*Q_jWACH(o+eqj{^xlOe^F6LWV7==k$^#VG*rG5IA`LxLs94-X=PmG-_@P?>Xsre0(QKTm<;T}#EWDe;A=iV&$8)dm>i;a$suE*D0*jLrt+hlCAR*9CQ7fYUFyu^cS+AdVOo6vADD^2z|C5J9+13v5u#g8fE^YUPz1b0F{H;sItd|Kzx!P@fWbyP24>~0(buU%q%=vrbrZRSh?o)->ObW8;_NOcOg9Y_X7~j2hN99cfUWi$!4uAd1v-*n7~6w6fM0w!&PgpdB0p#khpG;kkMlf4HB<yh+8ay;#?+$?I|wA-iOU^v8Qru8rJ@N#&ogz>uHGt1-RUIpJWT$Ulq6jQ|B$Ti9|ZrBeFbk7{6riof>Ij?SG_C={!x(%Wo!@4w9D*j5EB*=u0#iHAg#T8NeNB|z3DbKNbfxE%0l6;N3h6j%^w<7^G$JFXzM&$Y?rBj?#R`r7hK4d)aU2^YcZ<;dqUSGH*1z_o7s5!LX0+-?53G^kiL3`aiA_f=1mVsH(?+ukOK&L8jiu^jm-|vU2`*|uyl(swnD^MV&$0_8$B~9DoI3%FeIJ+{W3(fczto@#p&ZDXzN_u6YQPl{<FPaK&ByEm}}iI$Oz_W(WCeZe6<5&YOcfP-xosMH)tTxUhw7a^IJRu#V*j;A0F@q-L&WC$I{&b8nWuShU}#=z&h9i%+$4t<|gcafqz^)fv>tsJ*(^dcL__wyIVo+Sd<bt-$Bi&&KBL#jRwcgQbz^mrp4FG4OZ}tYLfKCQYjwr7CTc$qyb@dCNmjBL4kBn3m3LaPFXTX*JMUFwPGoc<gMB%1#Zv9SZ=V@;$O|B9Y3$06xzt_`5`Rf&u|)G3)0J(Dd|UUyDp?Mc?iJQVu8T=k7rTE08`f5D<1+0qjV1>C9jL42w>|bI|Ss@5P+k4m)i)UvHX0h&CWH+vcW6BlHf{$3ex0~OF5hUXe>5AOHAH#Yw84yCshS*N84a`Hc7?uyW`7$f~l$Iw0{8iwov&-s206cm*h4PMEIj&C`-0qHl!PX2wL{(Xijn9fF*Cu(KIR`e9<IQlVz07DG^?Myu_7byo-JVX|mt7d_YeEvGerY@3B$D*|B1VDq4Ot<X2{bT-htVQ7|LG!z%;x9TZZmCCAWg?FXp%K;-y;myYhaH|<haoxYJ10$W>A#({c&h)nKW2qdej=|&AtI(OV_Tzd?P!)8T)PhV1Q<#ItaVnO*|4H=23vaa2Gc+-uW+t~uAD+FwGVY9h%jk2GCK>9-tU^wA_pIZuKT0-P+hJYe}iS#nGhAi_KuN;)z%it5$LxF5AT8m3LfeVq~3-2X;b<9Q$vYk^{@Np64(%_^IVTXzyeykZ@yol$$dK-3Xh7X`OR3U&+IGKsO+C7RH9k7t{KzLG&eA*yjfdp#bNX2Of97}1=m|Z}NASLr*q&K2IuP9op(FQ@UyoO~And>}2ZwB(n1P}H*<WC$Od^q}^xa*MJV;^+oE^5doVU>3|oJ>3K9bdJw`y%P6&@agM7{pT^G$8NP7;QO-3m;x7EOEt{@Q)Wd_h!+4{WJ4vTZXG3T9NcKTK*&Qb6a-V|51AZ(74c#{1FLY%=w&{$BF<UY5@w$kl|%Tq+@S-4jd<5ql*rzSCBjLBZ;Rf=OFm3T-@p2iL_e~p}<q|9hcRsTl`%V5^vN1RyFzR51mbM7)sfof}wVrwZrW(iC2$XzV?7Itn#nme37^bSZOi5&@MN@DF#~@b}&Gy%GS^oAW1JH&}se7)>MNe`oN0gfM(c4uFyfXN+A?YP+0(8u$PVfJTuzDAFAuOTN`H15a1tb-bu?VMa`|^gUl$znpO7EVE|T>uYvtqU~=zOL)N0~{4RD9P-Ib+Y$RVD6SVy+{_|E0A>Mu6V-6ojfmV#hSc8;%b{s#di>16}Ky6;gAVN6C^q)rDDtVG6S5T-*Otd^Y$!FF13`P2|qkp1R_s&sNcW8Z(+KW&Vbq%L_n~dp^SBSV}rgM6w+3Xw<M`4`wMGbB40@bxnEe#v-8rMBl183rqj08ANSUkk~?fq<pZL_F13K2RXrxt@ugG<S2Aqy69Azv`r!O^ZuP-G-G9s_hx!jb=$JR4=tB0GtKT+VG-L)CDW*5f*_-ZgNsANOb1Gq(A&24pwuzna}t`VEm88p5lrT79^U<XF))GVEaW=E@O=IDygoQH=WaJh@{~JcnV%ZNPGpl}JIhSk{twQ!@k-6C;@9aC4s!qT(z||AZSb9C1JhiNRuJ0?4G_o?jO_423AIJsILNDcU4XVj$w~Wi0(@rsLk+Yi^LxY|-C#{+)gl1Qi_WyWXtT$z%8wtYXxy*Rv5itQdpncOJV3c|swktwhFclC%foAo^;DC!iOq%%jF93_P&K3hhMH9IosX1%oDGru-nnBY%joX(`~PXU&$$zshmwSzG-6sB#hOmKvbKhU|hO#obpo<BJGM1YP~@nW=xj$}(ii(GLUZqiMGa$1<GQFY;Um-9C|YX>rXz>)xu}fOV}-m<2MU&ei~uL|%@<am%xmDCcCGmXQ>KQy=V|S=Q8+Y>82x3KKR?m%F1UYuT95yhUFP$n6@QRZ*?rXMFZ&U04vfSaAKbAt665*+F!)u|3AR__!X)q)k@aBj5lnz->T+TW1gAae=y7v!Kr!Y9_X+Ad<Tw1Hfji(wf91E_ejM(8f`SY#(`~ppGQLG~pl4XYq_Y>P%ukd&I@zQ*^cIR*$uPO5$1enW8gC<;VTwFBmM`;o)u=5O0trS#NlSy+)qTA9&==_exDp<u$(=)Dw+?Nd*aQS&f8Sw%N<gvzH0yU0AzUT&&B`+{|VI?c?n~<CpXXDM)Lg!}3=8l6Z0qHZ2aesw>L+x(z<SvG{>dJd^pqx3K>-)_&n_jcF6m<EmSh^Klr9@N~EtT=wO9r7x_V2Wqr@v>+Sz8-`a|1CPC#wT`p7JOkidF4DkrUIfAuu^k&G<7jZ>3Q`4uR@3K^w5YOs)^2#r`zu(iyb*{0Q%D<yVfE~%A`zB%xL(x#9|J-Z;lfCjgv&;TLZZnK8uR<wZJZ{cJyXN+<yYWQqW04qG0i#>HSVS$-3BfhR0D4Gw821GH9etS`w?3$xL7VS$fQhS>#aIF3^AT&XYea%ss%;@3pO9Cu3(BwR4X2xJR$fJ!`ye2TTv6Pt4-<4j^g@1GqQKUz2^bK&8f>j5QAEG)xp!Ca2kHX(})kZ7gjORMW%UXCF%Z4^@eaWIHEckSDob5$;fWhNorkm6d#0+>i)Z$_CXx?)Nn%6vh(B+ZRj~OWB&^Z2kWwk0vW^Ae&GG+G`o#Kz|y{{Lf0$ZP=s2z9L!k5r0j?P5{#NMi8IN<GDb`zi<($`Z#V$>bbD#Okx#dwNY&*lPHWWRKPT41{Wd7f)Wc;mH(FQkr3U}1r=U?Ck_j|=NL~EKuF<j+(mYb>3%3_Do1BVL+ka&})L_HlJn^ilGQf?Xv>r~gty<Z_!;DLpmvmV9$OE`P`<AC{#=?K7K%3C}r`Gj6F$yTJfkUV1YS`*-Fep%kYP*5A0j4yvE>WFrZhP5@ewMS~tp~d9iEon1k4HCB=#dV-Nulzy!%1{OSMV^6F&;<hF%CIQ(|5O<4^$wppc_n6<aiNdI62Em|3HO>P(1c?i539Fm;#QiM=4{Hn~`bOXLkST=hn4WX9QKlYh7eZwTTsTY~+kwPQnks`dsT0V`}EcO!ajTj1<wVeo`tUsAF&mf@(TG*|g|rGihPxwXwr}Hd9cFZ?N%<{M#E!)5?;8QKn4hV3gpQ$?2f{(JMbGMqOcZVo77ClxhLXkMH#?;x*1u|Ej+{NCDyFHimn<5d&U%L6kwI@T3vl9s{JH{Fb2b<Hhij7)O}Us#Cm?^b!s9M2@D|xuSd<rN%_v!kOzlVEyeo-O>$c-VZjf>KJ`uDB}Y=)+n6Oj+beE@)Ui@e5dS0mwSH>;*9e|@O)(~6_<-SkN;&K&g6qugOq@tJGs#+RIV_H?$=wPlbWZJEQP*<f2F;o!mnrwUc(-qAfM|#&?JI(Z9;pNqx%zZ<lRUgX%I3uHN)$?qg*2cb#K?2W8IEnrgvJZMDNk+0Yutv<SiFVHlu-cq_FQ9W%4-3d)>o7TjxVbPkP`bR)+?NWL9Ebm@^*NxCm|}f1DWMb(~U;hTnzeQ9}HiU~@0!OK+~h!xI}T!wMPH5_21EPeHh=H6RC++f+JxqZ^!>_D}g$s+F{Q++#r|t$XKy=76+$wnaA6)1{i3sSu=DguG^^r<jw&lrz-B<R)K7fdUN#q`b<rE7YqYMvIis)ymNgn>`d@7hQBRouF_}R(its=~_Nk@-lr)*kPEoNQVM&i-Da0fzPj1cchT@`KQp0)TP95mo4(&84#+TCL*>Tu7fc;6#-7rO$$#r@DIP=&NP6hO0XbHV;Dk~Px(@<nZU-Ac6f?(I<xh@Rh4PcXYgMc_JOS$J(bpnjgb8;W6_^HJ2$S365K_9OhcA9E`fvb8*&LwX^Qso*v+bZ08*lSRAs#01dobO`ZEm5NaEO~TqN(M6!b_k+Sxxr$)CP(Cn)}PWj`jd0}YgA;c+FFF;wQuAG`LAg6Ny^eQ@+n$rsjM*un>&q7g=hetYL4CSlhHK?RTB;UQX^d5|10^VNtsSpq2@Q(9Rl^5<8I7-UEGSPQoU&yV7r0VrZI)}-BJ_1Z+^vej+LVqp?NhQ+K9cJ>QR6rD*QJDh60qNaV1=G>Fi#(d~FwL(1!2wS3%tPqn>D|Fc0M~VWq(nd)g#tLRKOEgQ)EdSwK0(nRj2r348(R|S2BAP1dJC)4uhkAG@qA50;C()`A5e?EEY~E9xPo2!0Y_tksSL7DLCb!1|9&EDt<7+xBRSMButK3QX57pIl`eK68(QJKU0{CaVlMu0~VG|A`F^OxSb|_g<H}bYY|0PkW?F-aCa4*55R#YIqB^U!e_(frpY^-pyVF*45?rx=)fDcmge<+OA&uZ&tox@8H%SEJWORoZUoWCp#(U@D;QrCPFyc?_%7e72r;nP~!<M!eZPw852eOL^`#JUO6N_-5>suBw`(lJ}&KxYf)K9zJpcO1tA+`arNn`(V&+lUCx%9K`7Tn`Ia-_kik!I`hyGIZ-hp@ye8AhX;M{)ec$#c)w1q}(J+ww;k|gks&FPe-!=$-R6{b=}rt*0t1%76_R->{Vd=k5;casU(m5W_|_~3Q&(Nw8SKz{n`ICE1%9gf8bdTJ8T$&fG&URH5Cx3{V9pb3ejq3HQ2CHwrz}p-3P<9RW<B|AeeQk!6cn$`KgFYpD3qq(4po<OJ5#LKn2k2#T6!jPK>fAlXICm1cd^EIa?-DZ|76g%oW&H_==I7v1hmvrfs-fKRn+SG3KKJ+}br9EUIHv?mkYreKVp%L!oFPHMC*h!Y4F1&0gL^Y>)17fN1MOc9v41s(fc~nhx7rWDXQZd#ZCG8z>ht5q)2(Am)E(3midi4yZiE)d1F_W~xAm(|RWG?XtDB`a-aV9tQ}EJvN_|XZ@m&vEUkroTu_4T4GXEMGWWU1~645z{zgGufMpwE=4B*pl?jNJ$x@^gdb$aAcd(1W8@u9l=dDLUR9d&eq{Je8*${r70dN;P%d&5)H;QQAv$%c`T{F(Ef#OX*%ZXxAVXCg17lW$pr~U)-D}>|{NO`h^DPzSs0dN2&kQCi!6}MA(e~5+t38Ix2f)P3pvkz*rR{(KpWR+gy>(D{FNFpWJF9vM80vJdjNA>4OD_K^b-4aC@>KaK?4+KL!&gTI#nkI`(xL3y3Zw4B;;(#RRM|^?T>6YXGO}U^tM_-JK&f{`<=u{G6yTYF)y#P`50cAWGu!QD&T@nvEJ#l+;8rmSRdDKb=X5esJ<P+7xG}Lp#~gFMdl7a(lpnxmoriGjj3qOD@wFa>v|ggFE7N|r%OF`N9GVJf#Ze5^!*g`^%1Ix9i=w(kiv*yBDYV5x_Z;ovG7DQbEXE94g7EHchGI;iR6e!cNApX9$6ZR0RiQ$Dqdz3C0UFxe$_r_*>rl9-EU^Cg?23V-4}>Ivh>`t-^`iHsSDvL?y>-A}`0zH-jN-PoP?!Hrtf@TM;~JC&;(3Jp4YU9~N@qC_k3FOwL9X&k*g<QI_&POnDb~IIRRmJO-a|hb>`cB7jiTd2zFwa4;oR^_Dh*@9IX|w(WkDW=p(*+ZL=QWX9}bjf<TyuAD96HGW>?T;ZY}!nF#73zC|B51g6cAM;PxBg_5N|Ab|%4?b{xu>B2{elG)~q*#kjyUzPePOh0k!k=&r0YY(A*OskhfH_@Z)n1mq_n6C?CZ_~)02ChIYlA%^@DT#+*2J*7`QEI<_dIS1MNi=smF&mgn48^iPdl#CX<kcya$<BV&XYZ1T<a%4yX{E#n}kmIT0x6q<sy#I&@e7;OE72(4~K2gj>tnTENrw4@qxzX8~7u^5s-YTNfcJ}Y05LymQhIu#zR-Pzp@H6}gA0tib;~UVJZx??<ll8`?vl4FBAw<5|hXLQz-%*w7eDuE$%F@=mSHyHcE#p>u1&h+_>%4ixy-tzL26wsV{c)kdi9P-eW9h#xu~Ei^)5qn8r@$X|!@W8t2QJAmE&mV~Jl{Yjlz4wW2E={Sco$yA!zy;429G!mriLo$3Bu5QV2jI!<kZGv^?8Ndg6DwcNHNN^@IeK+;s=XC-aYdofDpV?;kzO&JMyMMs1m%QBmE;wjUS!-C<i?L){!elo8ip~=Db%^NR|<AmfHw35#zLVfeuDh8K%v!LYfuSq4J&FLKOciN=XsqsGv*<!|YQXk)<FOwVx$vcm-hhyaF+GBaC_|lY|c5uP3(!OYc_JBTdq=;#_i!L@%tE8}Um*&QUl_W36&ZcG@|PU&Nm**|Yswm}4MS<?Ef)WaC6Ts1PqJv|wJw`EnBH_&mcEQUbi&A9kp`iC+gG&jFVn4UQQaYSVcOB=jL(Vms=95bD6R(!5(7{bH+R=(q3u4aBpB3eS!p%}MV0pskoX7s|fYv#f5dP2Q-DfTQjC8-Uel;2}*Br@jKifR9|OT;rrgrxcb=I56o7U9q+|&MBxWbBfT(zdWpDBAat7fUJ2)hk+z*=M2*^)j4vOS{3?8@tq^rS@g%AbtV%;eVPMP3EdK+L&c2zsj3}T?4Kf(bC!Eojn6;TYv34BM>^{p&z?@nY#V$h?Oo7Qyr~AXr7a4c@kt>)V{&JtL27Dd+E`YwVp^#j>0+Xh8FP{>xFsV$fn2u)r}$P$)GAr<7OEL#_+OzqiJ++`4HYPIU<x0>Dq^)r;0FOfh}oiI@l$4;4zV)cOy6Z~$RS#85f5YW7rAn=)hxCR^L)zVr!=5zotX{_DqdlCrSg4b8@?IX<sT!$ll~5JY{Wr0&{jlT%8YGuaM+gZAcr3&3mX|$JBWc%@8Lj!G3Clp1QfG%u?n@Tf<!SBHmHDg4(0^Eink}@MLgu42^euxxOPP*W5byzf##wd8enCE#xO*793&gb;Xu->s8Z>;ihz-H-lq+5B)4aaeOSg#E<_6lOEy9U>yFL8&KqY1C85U+=WN<Hn18;I4DJfdLh`0x7h>)V;gelR>tD4C5xNdC628O}04t8*#V*8!F5oT?@C-&)f}C(;!wb>9rc&9_2P7}OkV|qwg#SdyZSe$qTm(lR8<v{5UXpuAvg1D#CgN`X`4-d72J>ViKqP{#%fz4W*lu&fnq!${cR{#=b{ME3wJLHU*Fke2IoFm!fAu+pAShQSRxhA*6cY|)b>KeCzD0L~h!sP4bu6^k_x=(?;`2Wg?tsLQ9(f_!2dPkw7{XZ1zE%i~a9Y~*s}Bjc6`DY{ao7;+LdXl_#f1&ga~}O5#bD`<>;JdtIDkVl^O=d<Op|LO;Ody6`BX|Fol%RU6ha~W--RgFy(mL|IJSP$zbdO7UCt0c;CGU1<@dOOF4{DGm!JO;9ch{2`J$uTN$V*mO_0&L#R(%(_3%2G$O8Y2jceep(NS@cke+%gupeOAk);5#zGtW<&yo4aLJ4oewggjm1?qe({^`e%@AMP+Ykozm3awvSveK@&R|tYlBU&VnYa}-7h9Fg?x)Zp%Njj7yw;XL}z+h?mZx>>}$~Y}TFL}XnjT)nx6c#k|(s2c%bQf}~w{@i%Y8sx0*(k;g%=kaNAVl6={ZPtnX*-VTA}<~=mZXPnRU1%jD4N~gVB6My*A;=@I>9a#riqR(&?@;8tr}qG>(M0}KxtV1WiLL13YAG5(zGNE+M>s<1gOEiKL{*_7Lh}~Z=S_f^O|HiAdySJ-vZf}%Ukd)3eABnh%*g2@P5%pW~Quh9;2Qf)nND$p?=16&ngX%foW!v(>hwPA+w*q2-OeJ55^D_Dh{sZsWQ}Cf#X3}_!Y6Av-Pz_#@h35ZOI<9yfU~mD9s{Kz3tiSCz)^t(fU@@7>IGYSzBdP&=8IGwP3%x;19cmbqXNOC6!myp2}Yp3oo?THV^S<r7XUK^hy$W1;-LFoA*Hl{YrTCH-%l`{e9Q+(S;xyqUc_%;&L!l$i6x_LbjgrRP8#0MhShiSciG!=O}}C-uv!Z>i-LE%YHf(JdaN*BfCOSd#3Eo50gpcCNkj;P?*E7hxE6ahCJEWIElP-2JUf3rei=ajw{Hx*%8!6v*()|%zEL!9%AwN2sA66;IR#&*gIs0XM--NPZ(o$g9zWN3->8qcxAJt3h`MnQ;S`k(8FRFo)Xb=-D;W2vw2N|TPc?=Iz^(_%R-CQ6AOkOxG!3Bw(80y8jM~hoF*!003qc76fiA$WJ`)hYaV;szI_)wMA3RmV^CClIl+9){JfJ0^A$n8WTloXt#^=+o1GNkbL=a)Gvm8rI)MC9F6d~B=h4ap8{xxEfKnND4n1JS=53;w8>5V<8z9jRctv{Wj7~iFfo12Clm@`f9NoM^R%)rNMxSF2^qYy_D(}s@dJ0M1YHYDHB#6M}dhjt$Vbj$&Nx!Wx>@HzYF4(LW0-HwVq(bPF;l&+P=r3EqM<K-Unc>ZF5lZ2trs%{lC;)pKse8w5jm53OB_Yw=ftioGWWdgo->BSO{ZN16v7P(^>3$Q@!pZNjoBa+xT&>x?mV};mpLP9thq6(y_t0Z)BDVQ5L;>g8RU~G@2y@zHUaSA~r9B?j6VXA7|KQ$M=tW&4Lx~4)nuaXM!*amcUYXM#rkZx_36V&*L8GnM_-aIiBNnCV1A^ES#6{rbvznwH^>l_9Q#mNaqWAhlh@F|b?~a<!7Cz@BdrtITK&Kix1z>kKWMhdfxksirJH9dC70Xliru(W6h|JTWr)6jhaUHB<W9$6XQiho`5FKp=G&W2TIo3P^v5HJ7^zYo(u&sU_yh3GwxKKEM=IdyS3st+k=aRUfbbvd*y+<)Es7NiMVa6W54vB;9pAw4y7U)y5EEl+Inuty4T5bAZ3xAXnG8PmRhc8{<0lw#pX<JE{F{{kK!8dDGz%34kk)Zg3#pyo`<~`4=-#sGpHq)BubinEnIyY*KS3G=egwJ%1QI<JPBZufI<}KeZ0js~(tWQj7Jl@;oK)mk^PRRtNOQch`-E6HR!dp?I!$SP$W{Dv$h1<)2CVtS=N%B}ACx3fjq!sLzl-6y1Gz!$ogLUs`B%uvvTK_3k2+TRgTKQ<+U9TJ@rLaJK{f<<F+kNJw0n%bE2u?+$WsW`(%Wf&RMd`0!+z(2?+IuYv;SZDiuK;uj)xN#QurGw9uI+nrT_e%UvrjbOqd-L-p-7YB&&-LOluJrRZW@EQeN$w`fQGjSBs3WILI|4ki*D@hHb1|psW~+|inByby8tFtQba(CT_9rm1aP^%B~!HsI5sE37z#oo;1-)O{1<Z^lELcgXvhU!N|j)SHnW$ED9z0uIFCK4jAP8d!+9{$Npt=Q4Ky!Q5m9a}Tfj_iIR=!_>|ww9a&9r5&mMRr!W+kRRAr2?t@t@^Rb;+p%{$7m-}6F_S_Zx<!l6|P0p7PtsE99~P~`Lu9mYIDulEU);Wj6gXdmFjd%+cL;zLG0SU{agKANpl6%&r{#-b>)J0DJV{hV+H$=EgyyT55er)-W6#F2+c@V}A?_mK7;SZ|p}dIH>HjhST)jfNPcZ>bQrNbzPK4PMPhVx9sjGyXAf5n9F5G}@q}5-}9YK17zTCfYCV*RytI;8-AUr8EJvac?}cwSNH0^(2pe+!R~lIe9!d&5#mA8_g~s5s69=Hb%SIl?1o7I#udE^KHR<aW`GY1+7lOc8&5Q@dx#`<8eC7rqQ|VB2l4~1hvBTvN*{NLt;tzo+gIRS&wii(UFVvC957uLy(@G%h=8LCBc;kjPWGy!jhFzhYYE%Z^(6$;80`g^|EBpUlhVn28XG>Cw@Z1FV~SeC99ST1PgKk`uUu&*8?buG+Ds-g+FZ*(>%XHCns)rdvqYAHCJR)l(A;x#eRj2Ldii|@?r}D%C`emz5OQabE`XHteWdpvKEfE3n4C(Q`Euo5XL(-g9(i<E`ksBi6V7Fy&Pgc;uDI-hvF~?f1ho@eZg}$UbbV?ej_Te9w{O*iF_m#_|D>2BB+{5wm>HCE}cUb8vvZ(k05=19DAKCbK&_l3F+2ImV$F;bwhfTyXktbvemTX_bM~!g_BTwcIj6yaO}7RuSY?{$4>1FP)&wnO{<YtFc4^lE?`f`pQ-^zGg|eSUu8#(zx&qyou^fZdD0`;hCn~`kqFCL1dwo=>08#rt4BJN!uX)qlsqqkdxLtR4iX=SF#)>&<wzA%)bvtCsV*y@pRTfFj)>a>;C?`KDcyzkg3U-d-oZUY5iZlDg^hS|NRQ;#W3qP}lrVk)1)adruwk((Ju)t8?L#PBP>4X~`>lGTnV9YgDG@Ml5uLC;-kgSorUWk8Hxy~OYQ@t+{qN>mdxmkDeR=Gk_IH?^F%YrM=p7#oa0@TlP)%RH18{gPJZzcacUhaid;n=OGAecA7%)a9uuC#_SgGgEEixdOC=)32(6YMAd#m1<d<n^PwZnIhXf(iK!6tr$4<Xdw>?R^zbxs!hDlg*M`F3YDA`V%5+?Y+-sQ#TvAf?j?u*Y7T@KFPm)?;@4WRN@(1K*Uq(Ak(DB{Aq!h;ON{EenLYZb4_N;rPvo@7Jwn-(2H59q5AGKcR#C=lr}-g>Rq^14V>aud@YP7B{+rjiNIoS$jVYl|b<o=54nqxZDj>Z|WrDtZj>A#6?|}gogkb^0=0rt4n8emZJO}FQAr-Es`A4p+8*brN{)d=j>Qvxc%UFH7lXa+#4#~IG2Yhi{quZ5e-#v3ERQ)hKZf3NhuKr4&x9;oXgC~iph}A6kzOU#t0A{9t!7upr+iVzYK#{#X55>z=PYXK?-MqLDUL9ulNiaCPQsJgA!DQMF1rLEPRLUEsX@!c}l>X(2z!6O0D#H0(5X_5O^!RKs^V5D;2?4II>*5)Um`&&GW+~&y9j9D1sQiINok0;1m<Bcrj@`#n;v3-gugsHrfBvlJn20iiP655e%`6&rV4dOcXN`%=LnFIT|?q2@S!HzEvQ6aXrnZ3qD+|M3&LmXeRETs1A0<^X6`4Zw3*gGo_vm;&&)TZhRFXhk`mSc*8To91i{x7T$Kao=M&PhC_8^Llav~3kS_8$B-<?y^IU+EA8p{_8bmws1OM!QTN~Ec>Z=)XTx8{IJFEu%WQ#kZ8DADU_DTLZ|7}%Ze8SIHRC2eQK{7~F<-1AJ)}5Q)Cw4#kUtEi2t#Nx6@^Vv<<w2W!Ew{-az=L4;Ix_7lD4t}r^`~9E-7YcTj@jC1_#v9WJ>NA6Ib)MxZI@<5p6AX84v<=fjHkS8kz1$E5Y}jxfwRL4%1YMvK6Kcd+F~#HI|?uCHZ-=MJJVWroi~oF1P4iwr(4JG-#KsZ_R8R{&{`y6OEh%>aVVq^si<=IBCdIbCBUgpNf`H2T_vCjdZo5*ePaeNTrylJn!}z5msDDtgu8Uc`puKW`IS~pPkcrEmN)tYDWK!j#b6#a5mV~;X?D+UI#~ufuY0rsMDpT;V@n23D(T?*Z(amrFda4B2*l5o1~Dso`owOIE|u!p4NB&(nbKZen7J}f94MSc`2vg<E6eE>LzfW9q4H)fed<}6;zCt?VN+wp6e2Epk&YEP@@gSMvv)*Oaz*(DY!tf@>u}NpxITFY&={_hKB|=Yq3(Y^A;{+%jrna|Mq9qz~_zouV2ZF{R~v8Hy!GxW0qzPFGRvf`q5IVm~L6&{zzURPf%VeIoZiop|HRL(;o|1p=C7&s*nq4hfZV%!AIhJ^+VL#BZZ6M)&~1vXF^nVC|4?QN0QUHf4rDtOPYw4Jy~cN%xd)T`6!o3;P{M8$4`ugPv40YkCtz?i)ix8JCxxZ(Fk+KM0W-P$h(w4axC;_7=u0__&o6d#P@y38O^!5-|yb8VsebS8>rkDLTveVmsryczavFPY8ES^okE(0%`+sq#T{b5eEP6e>TKUs%|ji&Vzov-wzSAe)!w8ax}Sx;ThXjk5CFs@ZUufMiv_@B6Q*a4E*Y(Pg2P(C$7w;7z1d~o8-X4R`xYTS<@B!4l7Bs3KyC)++y$&=r-WeU5NW9D&`b0siJ_mD#*DG4XV&V<VC$hd5`Z?UK2#KZ#6y1;=09pbH0ys4`FgAEF7|%vid~z-p;#vg>IcV@B5PuCXtd00Y%hgo6IuhA0R1fS)TWFMq%dA3on!!gBBDC)40ufaGFpbAix9|o@w7Dj0}Pwgms_SUP_}mH5vo|Z=5;Y6!eY-fs_D*1<WxSGJcMi%_6l=<P`1aF<~<~3!oG}#?=mwQX&kC6bQ>5Xc2i5??}0)>@Nsqyho2;u%CWJq;I4wMJ5Y?q!k47HC(_U<IRNXPm&5T<g*G(cpg<|Y?V#~W7lBRiP^=KVV(%~UjKm+@N;aTRGEm{LES*Mfc?B-S!wHoVeuL~yo6$mDTT*3w%+rD!umd*hY>tYGV?b&fef7^>aBF(GUTPk9grSYYVSB~b&FF4MJJNxY<+_z`!q!{QuxeBKPMAdHF%NTH8W<T8I*Wl4w02DChaumvVv>~P<kP^shnHu$k<<TWoV<-6MX{Ahs3gDS1h5|(@Z_dAaobr?=a?AZLZ|u&2R}k64Wg%m3@=6QR6r9Yi5w+VeBkYYjw)$kry-HKWXi9$E_&@c66QPO7=1P|uH9P{XeAL5b%dNHEk}Zwdwn|hq~46e$f!QGyeK2FVmrOOca6D$_M<sGN6RGF|E68DXaoZE!1TzwY2cb?3%?(YG9bOwy9)HsDn#{Lb?8q|qIZhA84-vyV==^lZ#UL-?KLH#$MXLUZCpc$P<!IQHKi9k@MP)3#ls3uq1w5P&K*$T>tSoO;)MqV9!7WR+fK;+)r-RuvWK|UB+lIyKf#;Wa22lm7_`Wp(yd~%ovNE;{SWo0$D2WHNlbSQX$r&lRw!}jwIY$Z^@s&j0&$7QXyU8OBrI-%fh6(MeXe38w2gmwqb*e&84qr}^~D6QBlQmEs7+V6{;VA<oJ26Fd4hkGp){aGK6MY5cOxfuzPlmk2eEMLV=hekZ9|&A4p?-t46(6f7lZiXr5G69tW#=mCnQ10jCPB%$~J5h65xUi7c!eS8O}?8w?XN+QYN8Tw<V;1JkUGt$Vv<FV;sSN-=$^{?$3hhq=KjJ76>1^aN3%eKgGHYIs+r3{;12k*)RoXsl$L%*o*;$QiCkE>+GuJ_8+%{F%MiAjI+!hBB~VY9VW@cOj)#){}8)klmh^QQ_l#ZPiWxwooI;}kroG(S9z!y>|=gE)Nf_kTzhqr<)=a|FJ2=ha};5#lPA<7u-S<msc;Qxf!n_bpCQ2V9WDb6qpXr0sD39j&sYaZNwOa9xy*?l+>{m*KCJH_`4&hJU$I;LBfj<OpQHXN4h6{hxQ^rk0U|QUz{$td^_gMMhtHz{I)1xa`0r0K8=pjbF-{JEwvO|-Q-+OV6$JR7SXK69Bc;OQn63XZ16nRopUvv2vJ&IO?o19YR@+=S8sXT(%EFLZhRAp>U3yq#){W&F;o%_KYY=<G6Q^Ti)4x9q#!Qu!gvVoaMUgtlBL@^{<7rPuR58BHc^>kMHFKX)G`oGIRwps~BD6~FN%D6=^$FLE8$G(c1{a#{s0F@<mYlAhBTDDxk#MGyI*Ti29MmpfBFN<%(O0n%(&gpHqy~d5KX;dQt^~z|>jG2^R1lzr<COKke7fpSh{;!-P6|Ma$~eo%)gmGUP*XwF`A&qV#*1PA$?m2Cy=bYxs=DkLTTl7kGpm(xjQIx2q#|p*EtX)eXBDHgMaUXXu0ndW;AGl`Mz;lMRaPFS0LVT4%AFRqua&H83DLr?x1Fl?z9a}!!VrR9MLxukPzgM~rY)UVm1u5<fd)QwXQ8E*8lAlvuxgLf&$qRO1EOL><TLpj!CY)sE~ILrBU=h2nY+PlXv{dEBkHwNA{y&!T>7oPaciOi>XZ0(9hp<FQ=K)-vPGrBb1CGU0-(R_reOsx3{+^8uHTcM(ZC^1pZcr#(Mvr)jLcsNAhkQ7T!hlOEn)E?SzG54-{fi099$Q)AR;;es)VZjI@(j(49;lw=qS3Aba(VXwcadHt80sMxClj>M1ZpZIcV9ZRshtC)R$ZgTYirea&4YoSatj^!01GoYB8LifnqXvGZugWPR6s&f!J$Y@yrZ{2$8}c+8q7G^W64c2Ni*-+xQR*Vt@xY&Z-Q({wCMnP$0+Cu*QJ{z1+y^bH;kPe%dD|7tTX>7dRz7^+)e{@#w}F|48mn#1MyJ7w{fFZQN-s!RG9J^|e(o#4sRN1$jHKL1GaWtMTR_Cr{vW#(KDNIFwUlF+^Kc_s|m(;A9{!@l%2ZH6>^iyXQwuuqy6-d}AJgxi+)~rwma2S?aYY`(k(M-y$eH<{Y>ciBa%oA4Vo5N{ot$;KXB@rv`rkn+VYFO8*117aJ;|?Q_#`n4Bjt_B0PZ&+C0Mcgftrt_DC<LZK^1A6yD0`GR5bQx)3QnhbY=06+7qTfNcn>1@sTyWTA&jys#}d&b9+4!}QG)O>KQb>4DD^a(I_U967*I9rFBtadsh!q|2Mk<K~b3`6O~>}kOvw`DN8BpGq7)hULGrwH3F>G8wvmbu{rNTy*9EFt=)7LXf(yqxS~=1Tt?10KJY3x#F3{mvxOt$N^yrI=Y8vfCA_x}>Q&z`B_X$aSM(6>x3PKE)aM@i66*0~nKI!i<~mkx50Ncp)-9Yv&9I&j=Gva_kjJ5Ml*@V|rNXFuN$q*-iJOz?yy0eOkT%BS}jrPC3hN2|bWgL&0|dowXbbL--?y`F~EilLW11+qj~7;rke`QCpgXV^5Tww$J9bN*lyQu+?d_#8bv$;nm2f%$7y{3>%9cSgZ1dV`lrT)!)pIt17z>c-U{GO#nzEnaTDk$Mxa$gn_2$QUFw(w@iZvchtxr@x#dQ;KeyTMH38YYK7yv%8IQW(u5G^kg)=ow%T*<W1|s_UHn1K?G9>;A~s35O&6mE1w}r%yLK@bsU=%-_FRK9@RLks;?ZxURv;Ot+eEy?Vx)1y^rdNatT{>O-^|VV24srWgD(UUnTl=(;)UxeKEz3Ga{B)P5;uz>EQdk3zr_hM{tnBbyQ)h{Yx?}zK<_{sL{NYS3?fu}xM}<igmrfpQ!UdsDoO@rYl?$IX0v{B<w{uuB@H3;zhs+hc6{OZOy3P86g26dZ+=lxHxl}3u^I>yw5v-YI`p1<3pZ(K1^(LX7Z-)+DZ9QzmZ0<z=$ry>symm>!dHo|WR!_8XM`jU8PffZX*1}lg$@f|%9Ae(NIr;>LbwTvTBy>6(Lb5yuOBHi2hRLK3>Bgv0`d?VZ{0??<{hzNLUozOz%#-Mva=Flv6=#31$7LGmNPIX9{6#{LKD*pHOK7y`JR&psS;tNW)!9w{Cdte-E#_^e&!siJn&U~UKq+IA0fN^&pK`nKQfQJw0l#*U(IQ3FvQ?UD7S5T@J5FzQM*;mb)CvuX$*Z<`><E~zy)l0@Kynu^ZscwEnxU}ipqtk@5}<$(Yjp(xK<j%4WoYVuA7Csd)cjokQGp}QT20xP|a<Q$khLPD?hU15<4ymoY4Lm33V%Zjm}uD{&^K9@8!j`k&i-0DdWKKjA;$*c@i`E961P~<WLY#eA{e@4d9@Qs4(^oNRxy^-~LZ7gWWk56k5GC*g}5*LIRFq=C0&P{GX445boN@c9aF;;|4_>!fZ~uH0T+(OgOI4i)2mHZdT}<qoE~ri1X6{IFLA*9p6^D<X1GY`BBebdVHyy%~$lT#t*I26faQ#v7QC4gElWb)&zkR&%zu^t#8?qXHGQs2E{VFNiO&D5L3sOSu07)>q0*WFYkW!`~(-v2*#jUQ5ABa<VN|;xyGOF%91hjLkTLfmRzJG2d33~#pX`_9y%ugR=X}*aVH`t3(efhuJ1Puh%`knXZ^z;-2A2&Q09y85bk#1KKJ`Jbc3$Nd7U#1GhJeWLRg3ba01UE(uLU7&E);$%K39Ds<+=W)uUkPQJnm+lkhfAv<S1MW&Jd<$clZo?C(n%jfit~QXxE$FpdFwuKimD+EG4Lq9Zs>F?If9y-SuCi^~0wNiQe?m8P{f8+F@^(|!w~&W&Ob^)xO=)iFOXk>OIP7N|0$+d;+m1=pda?L-S`c?gsh1NzhqCP45m3{e}b5{H`<8*g2!AAV+B3}&hpbu|TE!6&Lu>e!eYe1PB$=P=RC&=xgd?(W{SQ&Qzlge1Qo42#2qMTJ2EO9D~?%)%SUymQV88y6G>tZg<7E*vlpzzl#{ppjH6v!ZzefX@{Q5V`kGg+UOefdMWoSR|Cm>c(PfOem%9kl7@0*N{yLm}W6MVK5N8=r)y!WERW?P&3z&j1;ld<<e_LMm0(GH+Lw1c1AOK)FWY`f?|G}eD_|1FnaT2f85}=79)m*b#5$Wd+j;b-Ie#p9xIXCxqdfkvGGTVPn^k#e94sf?9DE^OMjIrPQJnwNqqVI{kzEWy+?NGCNjpVLV4`CnnZ?_>M8G7gA7V0%~`_#Dn@=;>2~M{c@kMx@S%GSJ+jA?=DaycB`ekB!3jk|cNrh|W9D3C^6fbp{k8P>l=!$?Me?$8kdGfj@Aocxd*^nES5Z<Xm4j2BD;2wU2|c>3I0r|Ojm6hqH#cTx?i`EN<W+IP6(=9XIb_&gQecFYbLX7v=j>6cSVaeRerMR^dlM&_NLh75cF&S3QX;#2SiR`{DUDfwbMc@3eyX_<V}Cbp)mGftL~>zaC$3eFXXZjxO;#%iW(4*VO^B*Pcy;6eSarJ#=>sO>XlL}H(J_ozRi$|`^;=|!<FZ^5r3*^ZYo1i%eHr_Sz+m=POY7VrYwH=5R+7s=sq@U-iLqcnMBZV+Am6fJ5sT@t>$xYwF^CHa2D3vmrA}#5y`(iMmPTMq&nQS!bP+_ffmkVtVfBVIVPmoa3;@#Q*U*?K^`5iCqCR!RdzF8}#Jc>PFrkmK?DN!ERK%%q92)|$EJoU`*a;$RtI!UDSRharMvO$W$tY?5yU)le_LqWsRYgU`v>J0CR!y+I8fK&^Hlo6NxChk`i6q`$tYTxG4oeWBJF%l$IX6pI-COH)I?-j4p>3KUI(c?t?#ztp=4p0TgQ<!&NyaKL*vB!>Zc7zVYt^jy_l@sjr|2M))^p}=f`UKXQ<Tj87z67iu@_9jy~hXNCFO6(P%B$DXVO(+deWpSx!rUiU8SH&gHnlOO}eO##}RR9T0MDSJ9|ns6r~@TW8UzYN)n`|3<uI_^5v|x*HSvWFli_SOcDjT_05`U?l}X)oi-+>(WR4G9W9nLcRqdYt*Bwb$fXXc4UI*kw!`W4Ubn@)7DdI#`l;HO-((R*mj2TB78Vgz4@#9;NXs)dosEMHg;rNLBs4T9Wf6_pA+2XWBJ~dpijq1u8^+)v0s@5v2MP-g%-h>N^XC@OLDv0PcLeul3n&QKD8H!zpqvjdZZ|Uw0r4I%eeXWr(W4k01i5~{G_l6!&pg9%8sWb8?|FoT<Q<uepZE9PDBUtWS7}8rc1s9Hq)8`Gh#)Q@N7tNla~u^w{5^N45P-u`FnfOZW3QV^PP%51zC^*V&nVLENTCRdqD}|Oe9R9C5jfI}rbNM3DwXIQ@{Ud(*_>7xY<Ak1x11bYt}Dh32s+47lxvFFsJ1yNfS5&BrD(S;l^MMQU`iB~WMRjencp?0(V4}WN8F$~1p<f|;<hm8HO$7+u^Tjov$LrXNty;4jWi*CFJcuSN(V;-%+PRkXhiHbG&VHeip~y+)>7Qf@v&zB2Ke=pY&AdzALD53*w30&2I}_m5*2y6uSscIUWunu?vd<<7x6IU&+LVE>~<17YiPPavAxF5&*$eQ?&EMck2P))&hs}l_H%GZ%u%ZMWaXFQplUED<Qjvh2JHr`6syreqHj{8(R7qwcIaDf2;JeoN9V4)9Y1^hjnbd%meIKen`;ifZ>_lq-8pR89Cgx=7$hVJb^kh}GD|Yfgg9|b%A>x&ZoTO7M2+hY0YYod+wJjD_3y|1;6J&~eTxd=hY&;}7(oQ|DL@sAR$?QCRKdmp2ikz<{^|rI0D%Nxf(4oYfk;({LexUWGCw%$UPhBclTsg+X=3K2i-Igf+s8u9h7JU_8s>*ZrAhQCpn+&Tkb&KY2MGg2(nDpNovyVs_-HoiiV(ysQfI@_*-Xgd7R$2ew~l3B&SC7tSkz=3NJT`<%O#RHA5u?XSUMcac65Tm)R><Ob6&8Am2rmkne}PuI#Vm7>)R?Dn-U^W{9N*mO>uC1z4#h*Px`;t7WCem;j1ggLD$bQ!?HaGrh#K-*uz2)nl#yS0SshE;E5B+U=Il*T$Xw~k|$%;FZ$|a^S&?%l@>&njmx{I1P|CT%>aKlrXQERFVAjY<LJ4+cg@|$*2)f<uRAc4^RLWD{Y(XFc0|@7F*swn6C{bF&+MTCdV$$&HX6;uWwZH@E8j-f6U;u*@9jDREmF8=?T|fZ*dO)wE>K`U72wAo9pk}#YY*A%F3=`Tk_D6pgX3l$RcJ!Xqn9;BEM3f?$obMrmt#4oi*#8OG$T^!0fTtJV86L*-R5xOAic1?hOTbkb9a1>{nMVgzfgHaF^~0kAois!CTiYOvJO_m05NWp6T)O4Oya6T#j>IZpguVSm|UBC|J?nzt~{3TsQu@WiD{H(0T9z;c>xpzgGY*_YuC{^-zs)w*kXK--$AyYK$pnL$I7>hQxt}__bNAO++O>Lv^k1Wr#Lik@gIU{vxhRoYKYYjq!$~0IL@|aYdncd7jAv>UFF5B)!uAF`LA>8HA-UItasB>h)(7q870B9I39+zJQ-4l>R7WQ^4J5cKg6m1d+v)uXL6dQbr3_)X0w*fX2TGe$FL^8MH3oX1VTy(7dQ`(t?sOjTtF9^iU;?s9V=iD4l-oZTAK(KVQ4g(=rPf9^K;xe9FE4Mp%E$542eUsM?LIKposuYX?|#XXt;dl%vjQc#$tRR9Du+=KG1-LIN$*WfPe(%N-D^#AV4OBebAs90+2D$m>Hk$=dLe~6JvZ)HD2^zZys+$9Lxyvb67ap?+X^#fbzeKK*S3a+lqWHtgo-=3SiLX)M~}5XotQM{x9<R!=_N*o&4nysRs@yPdga-Y5e7Ar1nWjyb1}0Hf<I-CZ#+3r=J$%L=kCwEMMpg+cTNYGn){I!rBTAwbrK!4h|M&#HE_k8SPn0qC;X)kl2p>Ri&t2`%T&)K*D2xilE-wL^?bqA|yH@G!-EsvHlGDi^Ey@)S{kY{?zLkHa-CibZU;lmeEIKFZM0HEeQyJqItMfc<C*Y00f`_Bw`3tip~Yef`yncMpO_BF~fi}1~32v1TZq21^`dsx60A;tfna-^#^1$;YG>Jkf39`-_WlNeH@wuG<c8+8!OAW=sMG&zdoE6*3n;;*bi6Szhd{RX18JS4}8<oUuR}V1fzO-Y^D%*g+f`N0XJ{N^LT|5Z+C7Qpa#z1OJC`wzXpRGg=chFBe8B~>tksODkTkLccj6&9OIW6XfI6oEy60RxeA8;uweBL-tZHwrA~N%ee7W;XlCJW#}?d%_IP1+gqQOxyl$zdd#wAbFCsC#kF{aA%mFm)pp~>c3}O&|s^%oB_D#rpnL4Q2k3dDbXYA)1)RCiJ$h%WH+K~YZ!2qRn2l(F*bt<((To76KNvFAL6+`DEqT7<$iW*hyFtlLX0q*v<Pb<CjW_E4y5=R-P$e_oR-BnL6U&wT#XKKAYHF`()iHBm#&D`~gdY7sEeKX--Fc*_=*~eQZhwz_t$v0X_E&97}IcQ|g({S4Slq&pR;AZLd1DG=XT)zMc?6mAotYw`)JW3*_VYPYHZKM*i%@A&MVFPU>PtmuDKGT$LQfZ>}D)Ca_Vx2Sq#j(x%wjAeqCb|^FhOW%!J`F|t(_W#1#l}}stl62iD5_&p*4Cz3t+-oOL8%!OdZLKxD39*CMCL;;h@O+-pZ}H?GBlsE$9keN7vs88^GNOKxj<xJcD0Ewya|-t3GC_A*J8I-5tfgZB;5%e&_bZ%2$fZTu^HsO7u&Wp%agTQpK)P_$&W~f`&9se<_t;WOcTz)M`523OuD;$^Z^MA@<|=;8KJm!5J8>+NBj`qD4nO*-AT<yiHUrXK&N)95Bx>Vq0f*;t6<aKl*E&&5S2<cs2MhH{T#sgl0YIIx{8~?hC|2E5PXV{FXS9N?<KXc=^J_I^a0SoTa!Y`Q}kX+83SjE8cqFks05Q+R*M=5$}leeH;gt!#8I$1r&5j3W7GGrY>P$XYsS(0@H_I=#{#(l<NG<4HcpJY)kp;Z;qhZhX6)}B!BQ<&q;&w2LFC!k5N*B~t$-=J6sqVI-cGb0&FD31d|yA@PNjp{IXQ)Mz>9H(X%AAHr2;pbzsgA53LE=9W!>mPajfnql=EQXK<YDSaM9=sOaKdIm#=s%hAbrJ<%L4qSYJ+MckR3v;GHK}DCnyynDF`Abm>E=XRQw#Lb2`*8W)|aGpeMYN=$K44<Y#`S{+}=(PD*OSt`w`5RMnjuy-rd5|XHq^yZobA5~ya#DT4B2sWIOv)&o5Qc8Dk537x(A{7H0%*w#_IOuC5(lj6p5eYBDJ4*lJFSLNnl0tIQ&26Qv<Ta;aPxA!(Nnus)i~MI=3_1)LO)kCLDn-0XgiiV(0CYF+Z>G+za&4A;vBL6RlShYFhmF<Tw`M$wrDoC`E^bD8!S!KOh0})1C5baiTq?<IqkH%zHz@?MRk6W)Wx}K1;HU};)qTz&AG<xYTbs`N7=qYQIf`PFXyg;*aHV2MBN#ODmF-t{gDETHSYV}bwtygh3TZq{8=*M)<qHO-GL-HPecu8*<_vmKm3%3JE$ojcuS9U4Q<lw21E1b;B#Pyj+aKnw>lV13dR>D%!@gA=GMPB*raTk6;!TEo)9dqIf4GSm;&0N<F+&K_VD)Dl(66X}5;yQb3Ssf)EoS4(bLW4ukwP@oC0VRM%#UwwaI|QA?y7fFam+B7Xh4f!t`oru-VH1-z&Fk+u<q2)=X2HQ=0HH77Ktf~=wFP9)7(^Ja`ezX-$T8XaYU+Z2#JhSVAa(v({a31shZ-^BJOyv6$1M;4;gUzsbf@0(j4ga@zI|>=yUukR@rCuu&DRMu21W%?6W=IuCi~<XxSJ2wd}i?_W!a+qT?V^N^6N~Z^nN@5mi&)+cx;wm2mCjxFHS;dCIF=!RQ-=<^%86_`^0tRp159ln@JD8_=en6cQ$K*>&RAkELwIokn=hkK`2GmI$5B*|2DMuu(loLPok%WeDY5vQ`Gj*<7r%u1Shz`QYl?3*W`|Hsf{ahPe$O;%To?#}AASwja{Bs!4SobQHn53l;96outnA>U<Qijbd@y5yCI^_!PWj?3U2Y(L;>H%uM}nJE`JgN3NemNnv4;sL3f&-=&<?n3j#$sdr+T%7NMh8tFi<#L2u7fWQPYfL~)U8pRVhZr$XZe26)L3N~a0s)e<jJUVHoB&?-qMGI@aq7f{zRSmGb3YrSM00lnZMSONU`e(#Gp9MH^TtGpv0L@B0>ZyYbMLmfk26&{vBD^nqU-NGM*qo?Yrii9vQZw3EBxl|$U0pg3$5IH*?HPbG`jS3d4~@A2^7<Um&uRnV2D{#DW%&le0#)b?MPnN0&ZCweHE8Aa<XD|Y;gB_9oajIxGltB)U;Pxl(*)dK+9+v~e9(v$<4eOj$EdVqMm+#0K8DP(DX<}jiw~*|L?aS+<o(icf>6;aN^}z9LWO@6>4tD$EH^^C*=y0b@gGeEN5^uRg9m9HAQS@@-~bD~<w~RP%10&;6eNiPDaxidw;%L7LU_>)3D|+Xpc3!Vx#L}-6svTM*6<Uja;d@xvk&E=%063e0gF>Hv5Jnl>*9gS@g7y4G%kdB56Bje&1sl1n?x-meCab5{~Cy?vSpsu53z@r69_=wMo?c2`Ev*ckOBe)bHzr)PUl`_4qbWzDp$aTZ^qOjI?x9o_Zu|_?Ef4DdCeE6Qt-sAj(&KI9clz9YY6lg+BJ>2Q;r()+(!B<R|!@BBm}~8f*qp4-`85M!VqeJjOSto*pT;1ige<nhAGd!6IrJfQWMixwos~lW436x^_v}A040Lrba31Fst|htbRu9EObSwcXsaZ~x6i9&bRW&)emsatlVDszi)e}L2pq2;GWr!fdycepz=Sg_Z3HK>)Z`BF;8yx(<m|bGaJ6_s7KG=)NmZ3z=X46(WLK52Rc2dx=zvA9LAvp^D5x$%SqbQ00N(Q5VV6hMPOM6t!1AGc$NtT(?XDutfn`FW%<jk|JA(p{^gRkhiw;DBygKjkci}=`=k{NjN_!_atYf7h(XmW~)^e0TA!gzjsQcl~P$naYGOr6u^0^KG84}JT3Q7*CC6vvRiu+;8>^4An$eMj)iSt7<FSrHiEDiZCt#fDAz(u_4+b=HO6|SVgkk)-&u^>q38tly(Ml=QUky=wUc9^@OBzc4I3=irZo1VSlwMzh?KBCQ>YEy95)dSni412PmCTw`f!23qHe%4HeM1*H(`|r-_;i-5~6rm+u{62b)7#I>*@?E}QlcV^^SfhLI?c6J9{6ieDkXPnmlk@Ls<*7j|59Ul?Wer<J457N%$377s-f9Um)^0)Oa>U%F%COF(C73ynqK%B37=w5+q{ECcloK>>E~=@oXC{wsua&e9VzV0(n18AxmGP^O7LUySF>eN)MM;P4I3*j4TxTZ1kpigHAlS61*mSU{7G;cTi>K=??6zLjfwxq4@wP2npdr6D;n<a?9=l2&>wa4^mU?Bk>(F3~dmEaWwJ>OM*;Uy@@;xv1dkaBUmw0dvTG;OVYb=+w+3wH;t*lI5g>t7;1G_;x&=|N9r9*rl*V>R6hqUQ$u9#PEWEsj#N9Dx%k_Rjx-G+b_or~XN640L}yR(ETk%zXo(vNSyRT@u;_7DuD^fNldGnTr)5t0wrY!zPAMFP+*PVlx4RCw|0a*kmv)7v?Np63+n7v~BZkHiaAEdB)KGWgLE$e)x$BGpcFuLenRVX1mIQGBb!b$O$U!1!?xaxwLv1Y`Mtl{7t=<1MP09V0dXHdW9}fWuY`NI`T!bu<Pb(vG92FVVZR81lcVZ$xGU&JTYB6ro}o>#t{s)`{Mxd8#L)xwm8<jIOWUdNN0X?NR&bkYh(yiel9O7H^>wW^CTmnz1<iAzSwO4TLN{FiB>jEKyZV9i7ByYtP%tRx;R({dv<q^*^>*<&*YjIe0+EFBO^Q$>4@(iX2iIO%B5(3ShHQ{=y#<5Av;uablIHn}4E0K0dD-rC;WfRSE6`&L8jga}5gdIJaa030$hbzxSs3H8@~th7lqe4xKQRd`Xgga$ILWj5YER_um0V5P!3K#v*a}Ktro-1&AE|`^NT4vvz4rdl&CXOJJnKc)(OeBK-yzQy+NI7*3tnUyasdFtdT_SsPYx__2Ri3$RqVQ)ME;=TO$<6B`h&c#yliSM&H%0wn8GO$<fUvIo%Y{Tgs|<F5wD95d+H@3)4Proare(b8?Nk0vE!XWg|83}TxnNc$M?u2Aj&YW1Ax{QMJ8lR(wdP<?Dhxg>mc$^p2h(kiJ;&61sPgKVzd8(H?{Bo4QISL<?s07tn6yv9h?Kz@rvrNCj!1bQi8tkLGzPU3vT?fvXJa@qp4M!udT$rCI=29yDJwhLD;T+%Q=FAmZmOpZPQn;~aR3GSjzZ>Cs_hv6B%@EXORdg-vWu5uJu0iqUw%?^m&jGBSY=gOUuW~QMp?h!FQV5<fqR5^5n-%A7{@O%DClilfRiwACoVb9me`|-sw-L9U0Z%bOd_!p#wezU5Nz^X{ps{0gNVGKB}dcgLOe=wm@5CHs7X%&4!Y<tO3{`^f%91VDnH4OTOH)g4|Brh32_a%UGe+2TlgcPREFMttybZK(WUW7qe$li*J7#cN*(rz72hMM`nNC9j*nUBO^QM^)A{$W|<{E&1blD8u$`T%f^;5^N*BLOfR3!ohg08u}4=bcDNnF%ZrMPw!x|8zFRoZYft_RVFZSbwV!?>TKUxk7;Y4U{Nslc{TFT#v?OVa=ceqtpZV?h^I_=i<7MBL8=A9VM}O#Iv4*_IR2wd+UBxJrRgWQ(J$enlAuYFcZ0z-a7K%YN=WYBX(VTx`7d;5sV*cFBU+tLITAnPiBDz7X^#3BLJ-`(P*SV73}G{RF4ZIhneBiHRBrwX)O=}@}p)sT92e?1m3Dse#G}}8fBCEC8decDx-uokU~_DhoOh|sSe~GVy}2?9(Brx2@a*6yX-ohN!YI{svPJ&<Pr}z&B4Mc77cZ;Q)MzDH4)P1`uICLA~TKdDcwF%$4I!S7#)n<eW_n+^(VYgWsepxOG0395F~wXi~osOpC<*FAZPW$Dwk<S5>`|&hshtn?LmE9%BK;K#gA{pYr20oKL0bK1))^ahClbgk|9G`h(LM5SbX;FfOAEhUX&Cn$}c5fTg+B7zDE1hn-b;-vmS#ukA}uvl~Z1hotCBK34}4P1wcl1U978zQg=65uUo~4oUON6m$yk&Y<+pu0vKIP4p3B_0aVRVv`te5tzoG3Ky(%}$;7j&MYX#_*`P7yR)6?BK_>J`+b9VF3fTAnK`%|%o>ShT6es%+wtMTK3ZawQpyjF@YRhr99|V2+p&A!((RsMU)4RTMN#SH>#gp1q&lj$*1R9iNBflnWdm@ds2>vijQV~IN98bc~bQzL$APD`rt>^LjOWnU4{#G01L+TE9A96L%t}b2lSbpz2?m<1jN+Tx2t~j0el~9=(8SNu@$|UP4GEbDMu!k-MD3q+Uyk|0$kJ-$Nqud*=0f^K=bW=}&*l2!4mN7^&d?k?aCFbP!b5~$uf~H1e=q>%|uv>NOl*Hf#Hv(&%iQL~BmMEl_66o@d+n)I&x9<49Ckf~V2(%zfw3u;+vLF%=Dr#B$N@z9Jn{;2h+O8T=vLq!3Gb{M`b1Elpc`C@*p`bN9EE;C@q{E<rXs!5;PmJij;wYyC4P-RFdM=X9&zBSaJ_!)+w>XNfp+|r=kTr!DIdrD-<q4!u0Er|J(+GH;RaN-Q4p5X{`@f_R+8~Bp5@ma*R7~V1a@5*jtZK9Zkw4WBdCE4lc^7D5LunP;fS%op0o&h^k}yX(u6QF2UOZ&j2vcnKx(&9QyxPB<yCrj@=fXsQT<SygzPrS-!PQ<Dwl-8^c+3|Hs9HO)j_Yd(t3vw*{{}AYY0(^8V)!z+bu)3)Jv911|G-cAwun0x!!`Ned!{&J8+u=pd-m{z)Fvs}Ot30Y&_v<~y}ZLPY_LAiJQv?~bEzB{%4?RqaKh6rE`hUJ)CWW;71uwxUOkXXGucS!w{#bmE}D4Ahb31oA@UcfnY`E`@5|NRq1P}?xscM``S(%`E{2NBpsi9&#NGL|*u4CPMZ;O*rOcYEWLD`F|EwwXti7&_!|sB}@g*sySS)P#pC5Inn0;J#g4<-4Au>2iy6)i3gGS)c6TD=i06t2HJsoNN+5tJcq)%%W16Mbo_J)cJq5~ieI04dSLn=inoaME`&hn@l52BXrSvb}VO%}Zyg2+gh4gW(ENe*)pTXwoZvut5`4C%`0nw19adNT0DvDP;vo^dloSz-XOUOVw5{`@j~+KR?kv?mscXZ=6ANh&pR5pdcJj`~}fS=<9^IC)tD!@;9f#!~$TW%}@T!{!?d0a_Y_HswPn)hoBJe0Kb?ozVlX5=|t8Kj1<LY%v~7fIJU?UT4+=ShxzzP*GQ$lKH;9ep^KaFtrR?7<Ny<jbFvDC(d^s`cK9$+QL8u<c*9docO}JP5+`np_f}?A~xT|0j`7f5r0H{3|j*w+9*bm@0~gk)=8I;fJ>VZR~XjCTrVD<LPC}86eVNc7Ui*!LH-^1BEU<Xm?bC=37sCIkQ0i;d#wjd_Q907=dV95u_sMY+~w>I(z{rde0Tt~5SvhYz6pD_vx4QykXbvdsB5u0ly9zD$2}NOnz<96d}ez1P_K(A^FGX+!;memU@jXE(wRFgQIPbzse?UEp!Z}g%dv4gxnZ6xzOEt@P+qD_cvFyxwnFi1L9jlP)~|$$8uZtpkbNWB$5v6r+l3H!kb#S^`cU%1t&t~)0#Vg{00aY3$!pko>h^su?q@!*vxW`Y=)m)i0{4^nCOb-(9tNIM<Ca7#0<`*2)|}ZNYk2EE{n9hGCsWoco-b!0Q#HVFyc>@IjNQf0lesv6=m9ws#K=xALUkDe{-+u!^8K6@MBeK&Z{^Pg&oocGcsV6qB9%^iZM67OJgloPxPBulYhnnu<gX%VAsfhvJtk2G=k~%l>9GHd=cuPxL$daQn*?{5#n4vEMb19K;!2|7j;SYWeyr<W9)L;ScY|Fw-lu^R#J|+GX&f<cX7O@qdG($y70@JuF5B7#Dj1F7t0Qb8{xURmK{rQ7lD8@r-<Nt5U3A%{;=ZIm-mQ%6k&qn#KuafMJ{fP#^P?IJG(tUDgCk(IXb7LN44DQOeq$v9!)g+csu`JjF_~^+3*A!b$1=!rWm*Y0(MT(DHc!l=sC!b??517z;AMuI>WZ+{zgw8|#X_y-Qj!9Tc^+>f6UR`v#H6iF?eL-W#j{wKU!a>a>@1(-MZ};uP=|wq2Lu@PN0#-*L;Xrc^PnQAM0cd~8>Ay0n*wr>TN)BREL~+P3dbric{Xm5@H4*o1fhhC?N}L2drKC^Q&Fg0vg}sD(^VEF85#F5!gR0E01-7`>yQqF*P}*#B4V&Gw(-;kimXT)ngIEz`1|xNW{Ng@+>c~`PE;($;6E1SzS=Mqm(B5JQzJ>X{W9(4pd$YG@$F^6Bx`~j=G#nDgmOfBtncR1MGJ{(Rw@cnFKRzS3dib%2CflA0bB@x@RA`MFQBMXs?YZb1`Ei!lGiJN+m=Twmy8{`uEs`Lj$9~{iyZQh!WSYLbVrA81jX#(lJzYWrwAz;B%gH%dCt8-#~Rwj%}_lBZbMmT8!}}S`~{yua})`S;`et_6Xd^B$Q6t!o`GD9)dg#~5~3+kT!thiCnm9fFsDf`<oy#1RXj}CNpIsq!G6$8EY!|{(|di&LP4aIec9fn2(8GhcrCDy^HUvxW=QUyxCo#f^IXZz<}vK^<Z$bL;wO|kTEP>H4VJdngq6wk#+dTL`5p9>cW1J_+F$!rhWf~3!=eO}#I{<sWplEkYbQN6kG;i?H^J|ztjJMDD;7+F;pAQjvjJL?n)Ik8CYJvfum_=ZR<Xq*!vRd*;WuXOk~DsNuv`56R5OJ3i9JRz)KZ_{(niz;y!#PEkN`&SkZomZ4jh0g5@)of>?DHVM5L+pO<^t$EsO($CycbB(2<dufE;O@ELariU#}#S)@HVN1#JfpuRsC40z@D?aSN7fOK(k|V_1_j#M?T;#er}6!Or~;%K~EoYDpb!^a7Jm736AkA*RU-H|4^P{oh8``(Oiv1Mx<%6lhkq+pZK~#_<)@!3==^u3oJahbbrI;b+1}<=h1cq`T3^aqTU@Pz=#dNU<om<(cXTk{i3xFM_`lOX5_-l<>MI>*Y7BQPuiByKJS~`af8=zltCQaNa}K963#Et<;Q7N6~+cT<2iam^>3l-WE@aNXv~H=11tn9`vNWe+r_uK=?<BIqeqvITIa?L@W_a>me$9n?7PA<gn4xBuXMEsI=d{nRoXU`87zogUrtT$6AfNCk`4wbLVnN%=*3$|Cl^oFjKp7WR$-Yr_Ll3-<@(zjGP%V8W#jWk2$D2kwimG5NVr9r=FVcdM#*-zuuf@IT%!ANeIUJ1Eg9gAgRk~wE&y#87jK~B*@YGN<O`zEJb7PfIof3Qr=27s#Bq}yA8pYkYG?X3?GdV$+us>b13^I*()47@#*e!fJb+XBd9HrgqxGe2S(Qe8BTzL8OQM-#-aqm9Kc4)6C`2(ayHO$CK{mJW=7{2$-05ZZI1(1YG`m-H3`5O0efs5(Gwat930aleHRyRv_pjO7vv(uaoyQbKrToSx*jBmHUM#`nWl=E%8r|X#))va#de@-_sJi8_5`=b?(e@#^oj~+9sV?OUox*xH^*|eA5Qr%4AG~LU4{aZXNb=;SxIb0w90p8%Q4Rp)1ePYmF_#DuAt6=+mE6y^P;X{a{9ypKwBK2RD^=lqG#dxm98QwCVnJC!%#MgKbmhcQTEM9+u1!dB$L_AR^5B1cTmG@^y1kgaotg*b-dbeVM)&udy9h2wzKJ=-`{XnX|bZ$qqt2MVkyIyDjKeJ(L5POljDI;UIdxEQRo+X)AGTO_3_UeI64hMOwg)vVFHaR&QJ%<;vL*V-|-p&4jdy1;d*DbbM__`{~TX3L;>qdXS{v7-rd}lCMlmcG7dI8L8X`1ytu<R;|$%nOGiw2=%^qSYO*t)8iMf2GrJ@jjJQHu@+N71DlYUNVWOB(htEi{am$Z)&Qr=#?zH_d>zuM&g?gIcq61vZenZY9cse$bg&i(x6|03rQs{*WOI}%*&|_Gpkf`i%s902e43;~|S7_F1*tG&H1kb2Y0zjlP6`^*4C}yr=oP2B5CTAf+5)qy9%!NP1K`gRNf2Prr^B%t($f3$6l)bLF^m_zQqsAo^Q%+;>b7GgJQ!1f%!tKlO^k$roBqSsp%<xp+!b?TT;BfT%recQM+!#yp{yn8F06LIgC-6b7;n92Pb&PrY1C(WFF>UY%&E^K)V%~00F=$oR<>i9C9|W_VPB1l}jbj<=b18p3#!uVNpaa%%t!Wh=ctmQ^nOjSvgUnMXKY_Y<b&&lOr`axGmJ21VO`VlOQQML@p+CTv!VaWy&Bwu1N+@&+gn%}Op>EgE3^E>$#>Oi?&G5*xj$&Iswa})O#A9>e_4*%pcY~=rR)I3+)#oNegnY3eeRWtE+JAy`&?G|!Zm9xn2w%`KSXp@)!O%<2=2&<PuWvZxRYpxIU$Gs>)#38O{xtRk(0Y`~1dfeZx$QLrfv-pxZb(Gf@&l}S;fFv8Y0E5cBV0LViw%7j;+l~3jhlSE$K>c@Qb}V9!D}(oI{otm0DD=^SwK{Q4OZ?-ZT5jex_fAA_FY(A6b0yuc3k6H<q{S#NUi?lVs{!;;a;mt2;%r)b*FD-FlFO+aiIOu8_7t!hn*4nro|z2#EA*<vjk(IApiYxm)<nM-2t+>=v2)8)Gi-L=8F9FK)qcBunMr?J)Xf^W+_Gww#L(qLe|$m$_rd2u2P$iXoekLurXq$jL=UxWuyb-9nQ1XgMxQej0$2I=tprk)XiU+2>h<A_F<9dw$N>jjZTV_ty#C7Y_syjQk&~+*>(8|Mq^>}=u!n?Q9a=;tk39zRJgXjdcrx6$N4FQ_rJQ9OdMq)zjEF!<`DmZG!keV;Ylj$y&Rk997e`Lg%8ZZ@!S1`aPus4>dEN6no2HY*Lr2j*oJMRvXs2*vS%Y0VcM_O_HY-zI)9p#4-W5mF%BN55I(S4CETZAhs@fn?F_dY!p+Y(pLfL^KuL{f#kehx3W1JMDsOb@U(LzisTYj*9+~kgc**S95F<9EDeK<hE%tW;EA#%@?Wrrk|L&$PxsYHnf{4h3xlbBJp2Q0Z@PH}HSDnE;U?&=o1v?d{MOdu7fcb5VUn3+p(eWE3Fg<Wfz)R_eeaZS<u!_Cy^sti9!}wZLEObq?PGUj(RhFh-Of4+=E8ujyJ%?SE6ISRJbwaI~cME+#Do1t|O2Wz}6ibsXYI?v~jNI8@h>m&K6`JeC`JMkM1SW2%c-uf^hjdhyhY~U{<rk_Gr-Bj=p2>S=(FS4btb6eR6+AxHba9^ED*Yu95E@bLOe=PxWbl#3@;eEKLrtEDlW}RK0VH@U&IVRkM*A>GP6-#yY7jf^6!<raENa+srwpVRXtqO$aLS0WwR*Iwctqy&?!?2XIc<(T>T)f-orNF1-l9CnDNii2Gh+r9BP81VKotq3T<NG`iHT?q4Ybx6Hl54TY+j`)LcwgRZBRI(fbtNJt11*=#m_LVb{=agE1mGzW6JRaOKQl&xdO1!Q{y0|C*Gthw&ZbJqbl!%_|*9%Gkc$c8i<gO@Cvw`{i2Yeh#@&i<L35z|5J>r1UzJ=Tnijjn<=$}yg$3(Fd_Wy2KW@LEd_c96dA}y3qv$vb1^oGmD)zq&rpoB&t3$FvqHf!w*rtG9cN6@>f5&%5`U(7*ImYZsK~>;brg||h2JYA@6_^$9x1Lo2z2EvJLJx{3NC07W4ajZ0?=M)N@iGON-&k|2ax5vnj|m^NXo3K?F#RM8(yYurA*vqq^O~v?g?O8(I{+jDJ$F$l^r$$NPPS~k`Obj0h!(*P4NBjIUz}A$hNd@339Px38l_=$x8!M=c*E;$m{fVM0(sXB|$F=)g7B1^=`rSddB?);Ap)(JA=5o53FV6cG_%4^SUZ&@9;tU{a?7@BQC|c)&M%DqoRG6=2aiGH4d-3;EaUGRA^MC;D(!bnhKVB(n)(3U0OgsujDQJff&|-7y#v;f)=M1x)k5bD>;{QV4k0$$}iUBkU^6X{db#NAc7Ov6YAe_VhuTVkoiKy;Pi=!v<A>nHm>yWJrI3K<i)b0{sxPCWJeXl?#vgkB%`=Pv3@PiA{H~XYsuF?xUc=WW5zsQn8a;qwq?M&0rGS<T?>9%x#~hz9ve><Bq>j4LY70jv-4cB!Kr0IU0S?I^kVaHi*v53!`7OM3`!nH63`LGb-t>NKrp?aNf5jdq#_9N3;HC483qAqW*Hv_1s@xa<PEgNn3mUu)ilExF4d*^AlV82!=<xh;6R{#zi`zW{nrq{g|oJ}=bk(5W$@}DYDD&idbQp98=&iD06>*RZG~3^?7h=%#Tv5X#C23esGqx6B<Bzu6zW~@jP57kD?r<=tno0Lhsr5nT&WEtzcEEOmQ{kiHNO@1gBCZ{J!a}jYQVNQRrGg#-NdUuVK#cTq$+wK8&0zJ8p5UQD7mun#7`?kxcs6?4BkoTx8>T0e(G9#O7Sgi`Y7*`oHegs$-O;lLDo?mYf&>3Bdk$!jP$(1orw*s{>G+&3veu!rV7<12PMcPaspw6b*a5X-K)w)up(KXO@SrKa@F9b)(2=kV)X?8ZC>fx0OHIpEyvL!P0}sb{C2fMhrbS?Zz2HEL(h{)pf)||D3LJtT8t4A$<qLvvC?>B>)F^1+jL@~KL+nLd{vql0bK2V=tpq%cI-q=tv1hNR1v=w3bX>Bj*QJEUT*YA%Qay|7;T40`xnHG#~*ED8V6Y;aB&fhJ=~a^YD5K!eQ1zC+bbVnr4IOZjOobmb(!r#Y@CRqa&L)DEd0JdwrNo)?F`1S1ivm%u5#A6I6feaSs88lySPoKo<PvFk36w>#1UNl-7z8Ds!1Y?m<|Dwy0+H2ZQNCxM>tSaCwJ~P-)wv4RXuPneK;<M;k7oego&Jj3&!z|u)#4Z_%zjO-rV?X<o5HRVXw<Fjo^u&ui()=Bm%|zCQ|6Tl9;<X*WH8!5-HkA*aTxIRe58U5TyH_+kwb)g17}+LoKqtsK{Sm!Yen=jE-Cj5C$YUBd{1yg)aPnQ7PqF<mZS*o?52wm4MO;+-1MaSztYnzj-o!CzGutrz2%7=As@7Q|#ubFKs#4B$~kT(+tV59n{RWP;UozRN}6!3AqwwC?BwXo3FtTQzLR(PKB#(#NhZ?%6lx!JYS-rFA?`QV{%ZOrcHmAKUf;W`0_<{U!H1J*!fh|K6Zz+Ve9Q}5J4H3Z}gs_Ljmy2;QeVI(0$dBs5yn)dQvDldaUo)yfvH#080vsL%Vw!j)**V47dvzfn~Gzs-Vtz0l9T;QkblEJGaHlV=NAVvw$Xkx4Hc#4uyO2zgV66$-n6enRy=LtB`cSylhBPlf0J&SbyXlPw?0*ea@;Wm6UU91Y0e=krK`q5I<<zS9kcJCwaz-&9fYPI(1=T%Ek|#m;di-;ONKPtF~z%wYI8_v(FV#jgm<g26zSSrKIGhFbH#Tfe**3*6{5DuSW=ys2D+s6F%f>jsJpIC)@Ql<;w&F%%4Og=B^=qG5K>cF;s3U2U@^|5c9NgKUEasa1_wUuRy&N0!Qb=(hvmHi;`wUviqTGDnvNJcoNM4<R()G)E01<Q2Aqgzeo8b&+KIE{uJboRFQzsZHY$I7W{wcEl(>0{d#q1XJkz*CJb5ZZbUzffefsrLgjsn3<L8OSv4oP5!5e0KU--|4?0xqr2u*+Huv6=3eOT!#=iL4cgK0ool}RF$##J~8*+>ZWPog~n=<MLBJh*#O9FCIlw(?^z>U$yxjU2kp}9R6`X>Fq9pPf=v4tbMtSKgq(k~NoWq2|MWp6_8>~BH}XM3s)Hf<lC7c@b-smW@y#2+#}xwjwdETEizv`nGTfSloMtqronMFbU^YaT*XFqRlWRs^O^I(mP@i^nYSM`YGy?@d=6#;Pj(%u0fsEU<rBXzj>yjK13`@pOfux0f@iS#hn+nq`D>PHC<7)F~m*vn|%PNRs|}ID*0^^{*M%W?M6^@(d$-)VaW1?>QF6D1pdQkroCgr7;2Ss4hKftdx8ZF6hmKFB=^JOApYmS7HSg7r4UvwQOD#@qU@C`Gz-Lu)J?b$Q@AUyL2WDDZxOF+_tDB6}JcQ>XG?mbPl-0P5viIvR0@zliTJ%Vcw;Gc`ghi((8x?W~9`YHE*T{v<_zNDB18FS|;_;>UEwl-=(DrD>vfY`CCh5oSdSRWRaL!U$t9$OmyP9ZGh%HYr6G(nf${TT9i-rW9gv0NDCqhWWvMNUW~5lnY0~HQ$&>ZF&K8wB1z7leZuodx4FFD1KMc8P<ZDvkEfbxq4Duv%zU`^BbR)9hCrxrt#cj_wXT+B%|`<ChLDLbip3VL$wLh&z$rthPhU<tAT~!l6;6kDrN4mgPTqDq(Vxt(0k@?JElX^XH!j$X{+Faj;r0K8HAQw}Fxj}hfUGA+smHAqZ7IHJ7sG1jv{#_b6^$haT^~?Ba7<6MUh`X@*8P}b?U1xqZ$qQY%=Jn`YK9=GflOjM(_}G6Zr|V3mGFRo@3tJ6pu_(_TZfu`I96)42nNEn1I*P7eXhC7!Gr5`){vFKr$SQEI#a|UEgtG7zU1aQshHPQ2BLASYbK*PF+_?5$O2Jpr16a6So^F2W9BgC^aYXh+A=U9+j-VlCWaT(zxnK@tb~+Gc}B#o9aTnDG`*9w9Hs=?xsr<i3TA9w=tFb~mk3M|DSFLB<G}i4Up*=8J2H#f8G}kdBMQ4OkIFe!YEJFQvX+3*yD(<5Hk8v3B8YUXAug0@@gG$=o$F<g5-?g_Q%09qh>CM++qG&z@Qb360~HWQ6*fEodQVuCTY2t1DQ!zk%n4a4lCUkQ52F5p;3BG%&fBLjATiNkF-{g;g0vEN4h<x0CCE*pVyIQy#hf(I&s!moIBYz?5Nqfj|2$^w6z6Dhf+dF@&{vS&Eiz`OQn)59;Y1ujqnLoaBB|8p>R26(nIm!50Q@4F;KN-eGn%!OB;~Ez7}`XTvFm_oFJzx<0KRlAB*}v!Z;GI(VHhU?AbN&e<lQTkKOC5^>sBXZb@97pZFgOPByM_g4Jd>ONiQE+F=^;6(y(RXu}9K?&-X9}mq|^>sQ_4Js;OE17y?mBot`=k(o1P1^Sle4$IbwgyCFK(KtpvmD|VO(68w8R4rCpJTnmye8UdVPUPj$JBy_mwYQAZMlq(!J^du~M#k!C$nKd?)jDKneeaaSIL*Zb=s**H>zW{8R+`WP-gUSSh1R#GL<a@Fe)!^GzZ>X?UfaIw_EJJjvYQb$IMB7CC9YG69spRL(HJ7a(ks#5-oyf{5zu-WE>1L2pxUOO;4}vu)80r{Xq?EK)*H$@$zuWAj!}t7Y_e4cal13<nK=l~e(5gZ5p6@cbeBT_A9(lEDLv+FxC~0_~t;FiSqwm7*1NA>vrzaY|7^G%%LWScIy@*=%;A?QY@TFE>*TBJ7pN2dMWian`Ouj<cVu$X1w2iWJAV+yegTdo~pzI+aZ(V7V4ze8x^z&tDNeYpCKNM~`n!%h4M?c%>s<?niX=D!p&l(Kuw|v@Zs{~QUvGTG7k(=xZFj&8$4?BFTn>PdhQHe|XMKjs}E?R<XYU|eVG(qT-77TId_?b&rRX|33{PcH)U(H=g89Y(n-EP~AK_ETp+m84;AhzTT<khv<_7mmAgo}Dw>Gi(*_KN(d-Rrjt<KTM$V1bbwq-n0&g@daUYpB*~xeNPEDCuMfUmq+(0yhp9w5r(Ujl!nDd5b04(n`n*{M`4r;nUCdN?;LFUgN*>9C>v7O77VRU|86UwgQk5a$HxqvEeJwFm$I}{nj5P*T8gZMJ*V2Nc76=0LvX@2g;FBY{Irkae{pd-;sgd0SeQ1gYBY(?Xk}-e7eYtm0%Qh*`#jdRrKIm($!kJqK|r?4sG|vzMUX9?FGr6@ByP#JDdzqnZ+j@St<l##bkTg0zIE&pLQED;9Vg&4FMWajaB8YnSoR?>u^U|6P1D@D4CR2IqJkfoZKl#^4|3VS~CfZxG29DwP|878X5ULlTE}`T(GgJ^YQ~(izW;i-<Xk>ph8PR&~0pTq7<|7w@ysy|2i7%rtTo6F@sNp4^`Xn>y*e~<iW=SZ7WtV7yBA5&M+VATNoWUS}k^>{7!+bZMn#ax2eSTD^eczizzdS=ESv}R9?#oVXUjv5YzESLa8ug<fq5~K6;&qwr6PAv5E&|wo@BqH|qefa%StR?}gliFPg}Biuhi4u?ll!S_!D6_0hV7{Y1&x<e@T2eH8<pWE+Ho?^|Ec{OI}U7V~?(e?_Fu;CT|#{XaC&IZd(rrsTbf0XV!@V~g?z32qU&B_?_>Pa$FABwlVYOaE5g1m)91I0lt)T^beqLvxn`{N8dGL#ZW!WELF~Sh!{v;RykK1g3^}r`~EXm)@yxU^1MM^lUy_<)7ImDd=3)ODwq?exANH%85y_dhnXR2rQ{b72_P7PueqvIM@yv|IEem83;~{=3!P@J}UZj|0Gj)F%ynIoQ6(PH{-kf-@?MR19E~DNKbKL=r0h<Z>gEn%5U}mhcZ{%$kG3lc{1n9JA6>|ZPcF5uO67_<U59ANxVAyCnnU4Uq}(#%u7<M79DSuB7hKvE!SN^d+lPa^}Pr;Pbt#N0Pmrm@(}hNT0DA6zHmYT|G5u2^DT!yK1w16a)h6v%j6|Nl|1<Fk+^JZ#*z^xe2Z(l_z|rkL!}3MiAfQb51<9nPkNv~z2iqg_0c=!^D!EkiQn;lCI04VcKi2vZK$FLetuw+KDBZU#BTF3{UVEa_TbRtuFsf}fXd93Bu)m76C^_H&_uA{>#<=cgvs}^8e=lgl8A?Ju}!&VnkO**o>gxdBpgHPv?xmIX9{8rA1W7|G835dtX|LarqsG_no$`TM_litr$Ks9=8wp&*EAkL1qS<)C#Ar3!^SW;0cy!%@7>As2dFbT3O{%hYecXe)#?$4kZGTMR_O+VM<`~Q7QaHz&)<;`Mv`$!>OUeA$>7$gJ4HDGtVkR}p;LY<h$K#EnI3iQTkp{E4z}7^Wpm0Arw;A&#Z&tr1Rlv1o$q3c30@096#wDwPGw(8!Q}*T+@6rjzg|Jqt)QihXx^2!g;`n5t?Im28Il9WSq}=bc@l^07OgF{ef3_<&x&u!pjHaL&}4G}YwPGC)g4MqZH?qtfi|}Wimy5l)B9@pYc?je`J6ei{;l+5(m=P(xe&xehM&X*-twVr>2_17hM#NJ{nCV%5eCn(4aBRQ0-{n%IzC@wN)k)ebozV4Qk?;X9lAA~HWdGV_wai=&@qD3>}3v&o7lZj=5(?8N_ud4>&u-CvW5YoAc|11d!=Zb6EB>zMX(8|v4fygzw<dC(w%kR*O#t#BK1{HWjU$Qs*lUdliTWhxonxuyxqH8MJG8PgjIH;{@qYR`;Zgfb6GM+{t6iOs6w-9dd>WV&uw6jR0H!S_oHeAI>^;LjSfVNb57pIHUUuUxa$PTY-km8cB;Jp<9T!GVLp!Q^t5jC0=g0LJ62N#H%}<}0)vmmOtO6GGAAoy7mxti=s(KFLU2p7QFtZbJXO+}QYwDdfKo?rfrl)b0n+-rBY(o=BsfTIfXM)F`l8zPfU+bcz84w$OSIAVyn{S&E>h0GTX5m?4cxfKa*7Ic*5X#j8oSz$ta32nIg1mIPV&U#>Hb*3^MU*h^F44~!l~=869!YOP&a5$2D;`zvm|Y~0UFn(>UY{YU;_tFKB1#G$Q^iZB_`&s=RXN>sNyKbKg%<+gy8C{`P?1!+kqWqsnD08B>Eg+Si06#4af4CLf1Y%u)%N`L3kLv2?>Bca;66Ur+jpt*Z;_)|8HIH=y41U9@Ow2X}V%r^52yu_o$Ev4V^D0wjx49T-O$16}Y%Ca}LdE#O4NS{k&b02aysqzEdXy!>=V*#SAd`$48Gp<&(EPtHE;J@-2iMRN*1711Zxv@24heAvXXJY?(OGr4fE0qi_0MnKzStsy7wtb4ulaoZL|!;_3#5zOsV0!FXnCjeFsIi`+z0^a>KFR-KQqA#f6S`AuvDtu0D`cEfzIN?@I-w}&`Ip+>lnH_M%foYnqRs6QuA3c4yK9-^T&Wz$0e<RD->NL<Gvd|THb6-E_Sa0ZSRhIt0K)X9fAQvsot{f`irH{=3nfF}7a7@2l3%0}~zbF4!4Eb!~^I{5l9?X`oqoD|r_f?2?0MTZk`)iRaT(D#ksHIb5go=FT9egVJu1qzyOGgD&9sY@dQU=es6i!nPX4GE!<Hmf1)O~)bj3c8w9nxbObV~<i6siIfUF?>VHvvwZ;ufR+!k1h4@3MT!9r!=kmq^=H0<=YDv-2%+4%EXtchoJ@YvLY?!NlV#5Kjn)3#AU(@s(W3BVhU01Fl;17s9Ps~|Dq{{r^c6Lu~T9M&5Caq9XIRy8YpJHL;|c)xb@tT8<R*3Gy=Zb)!C5TJH;t(^)Y(WhWv&9DTp{#&U6r}5Z{m5S<`{;08+8D?})J(sV_WvHX<3~tKcj2N~8zFYRK^{AUc6;U^;6BWc<#xMiVDc;lh7&76IxOr?_h@R&kdSz%jz6<!==N5Rnr(@c4%mQ4`81F_!D|eyd&>pCH-sNjMhSVz6%Ee?)-Nu_XjS^8NE5NL_x8%pukP&-C!#{sp4yTLmGVc%r=2Zs16JA|cX5Gvbi1#bB$ZBQ#V6wwW>j-Ud#5!ml?iN(sS~MCg~YD;zm4l4@M?j&thWL`a9rmfmG0LQ2f^e@`Mpw1^<xd{9nt#Uk?Qn{p$G4jm;-vRA(f?LR3`#CKcJUWAJ)H!feQ-^^(@rZYEs97JDrXdNjOJN*d;IAV|0M}6(8Nk7fIEp3M4OLRwJ&aV$xP+Tm##PfM}KVWbG+9I!X+l}C|RSK*ndxgL(sg-SQH(x3#4TRDU%u&!R6)u6jJvdHRFh?x@0Kyp+M0(md@IPGG8G&?JhXk;`MBfI#kjD7Os{7TMTTbh`k*&^FP*yKohZjhh1F(~3-zBSUf1n1nM3c1muLk<29j!LOR1B(ZKT=>Bd2wOrY&v`C*>-qh)VE66HhooqqMvzHIjZn8(>*urQjf{{*@+WqpBTzVC7D=xww{Am^(^E5H&cjhoOHh0$@uh>5Ir_X_M-=>=c5g-@jl|?(8+HQj&(R373VVmKtz;b0b{e^gKu5Bz!WG$Unul*jh|MFN5$V^2j>YPv~lZwh(TjO80$ai%WXN2NCk)~FL*pUdxRPi$)PA1!Tb(<8DoN_dPY)2k6cf((PLp=5gS<wyZQ;U<I5l|9)?%@4`ToTEK*e2&4I4tMzWL5?6SJ9TXc5|ZMyri+rD{TfpCZb<HBXRxJPru0r{O5a27e!iEPMnuMns=^f0IGS`n4&qh!j9Al{lDc3|U_c}GGJiE_cEUp00YRLRRumSHJ3FJ9$6tmd`n0mRUjL=WZaSzp01+Nca$xtwF`XJ(P%Tf#kK@kZ-_p|n0L+UCMCpJyWimFQpFW6b&@v%G;P%v1Ri>udLZ=n{VrQw7fN=_OIRG5TG|)uZ?dnU8O_6LmL<6Wx5synF(GbVsn#BLNxY?CAPwM&6$+tAU$5PCo`o-DHGxj=v|&SK_}e9fznS>$S<haLCm5eYJ8<M@<5o$7}i}!n|?i#2e!7UjHOH7Vb@&kExM#@&5Oil-LUxEyiO2IJ!!298LiNU9I$hO)&2{Q18j$zQJ2D!t8d7%53eaxFn*O0o4yWhEsa$E&qoQ!>8!0JWhm;MaDqEl%6$jHGxJlpy#XT{NFLIf+awpox)*ErPxF{W}1X9{^Na7UxKh+nNib<1bfCur5e+)RR)7ZF~`0TB2>4d$`E+QI(I0j1)=Lh<{x~z^4JjJpo{3FGD0BWkzOI(AsEP^mkd*6JHu492}vUXpmYlY+O?fSu|G(-uWk6H0n}nx2cUDw70nY^JE|{sJ6=$ju;qHX-hiu!#GpwfuaUcMi(X91X+NbsP4`Hm`Vb(3Jd&LUXz$TWb0!J>@k*+AAVW)8!3O5^cB?g|bDy5ecb+kcTe!D$GR#f0lN9qI@_y$efmEOOTYs_}BICrcsEC+GjB49dgA4iir8^<QtdSxjEGaZmfFsQkaT1PfaMRbxDP2g6up|AlXgBE5@Xw3CT4|dDGIYgKJ>)uuHog;QFm!C<;gMlWf)A=+u0APPQus|?Xs8<$Bt?nY1p^vG%o<@C43>~87R@)TmRL~eIK$tUXw3o2%{t0<Y#0?BjCV4Xc{Cqg(BjjcDWOG3#f!{if#vuOf`e11F~c$t73gn>W)VyBl%R8dct!*91&X!v5^iU1^HWwZB=%*X>ui})b&usA5z@k{DRoVs>ueNUBg?x?Qij;-`hwl7lfsw1`LvvFi9;Q4^`KxSLm_iJx$)TL^)sl!{4wY|sl8aYatd&${g5j%I%BL=3}t7k=FMkU6e4<U*q>^!z<FO@HryOyXBkGxl?>>6@1I>8rhp&*gXLG(KybCk=7}WuN+ho<jgoUmhca0E;QN%U<iTEV!a>(a$Z+~3bQZa1XCwWLTl?7On@cx!vD$3rdf`Co)A90Ur4Llf35rcyxHcS|{IP<A$Qj>?TWWZ`#udMA>_-+<fJ!vKI)+=fJ;7&aKYNUJEan!~j=U+Oaq47N3uq_U?KnlYZL-k@H&7@$+>{0f-K)EQMjQ}kxq-xUz4xL>csrJ#2-#*}5L_I~?v0#RFyY-85(yG|<>Pc$IU0pqwg&(eX-UKAq8qde0vd)}^)L4lIB@VIWEcSFa^E#;xGEUPdh9(0Ft>IB$gGI-oA7S&hevAw#^|pfY@9HAfsI)-V3p7-Ah=%aIG!!21I*7`qQ_tKLM*~6)7gKDAWh!-x+QTn$E$12?AG*l)xqZ6W641YG_%MvrkqQ9KEy38KF}1tH8H-5Cj|3oaJa4q<+cpDongA-O)IB05|a`*&_zOd^HCtw5%@t;7l9Z%{v0~#&_RK}!pZMkX<8B%dd#3cN(Ur>EQ0$HiQY>oKFy}P9w}2M*`EZlJVB~K_i|C6Knem_L-qRxT6{6cjMv7DQB4sThS|P!`pdaUL~0h#DJ!c;<YYumu5$OZA+Mpl$7PLv%$k9$G&s)8XSO}H_|Gh$^Ni?4WOlp`Ts<tpF8+00C$AVkxA;iNx@78_3Vs=AysSe`vaY6%b@`yt;Xj5mn5hUQX1Z8D1`;cA@YB-8{z+&y*vZC6rg$<gs|cW|&?oN*tOmz}K2qiGO?D$KKX14p5on7=<B1#llH@yx#xZm6sLxmbTw*jikn0A+hlT`3y=$Z{K|Lc&^Kx2l|DuOh=y<S9m_(QP)Bxp`hV*cO8%PCe%f5r}xKgDEmvxWLUqY(1T3f)w>PO7whpo4S>KEiO5+d#m-9r?V9LrCe7RD!&liAKz04{Yhlp@b%^o3y>Nuq3;`0j`Sj?-@%!v^#+v4{%{X7s59@|26gk;`(kCPF^}qTMZ&RBH|oLkS>z$cFF$E973oF27e`rukx<-iZ=GdBI9+k(wkfyNGV5%(M~@o$%9-c12*JyH^1#_Ln4=@x$TJ@acj52cRUuc~bZNxMz!jd1loZ1fzpy-_0`k8>G;p@Tj$%SG_x~%MvWkgPT-|w!v6x+d_k2&q2RL#CDcmp%EUCG$H8aV9*ulN&-(<s4K-n7foC!7Em=aViZ$M+y-gK$>{nxQSw1f;wW<RR{NW7h9qHbq*%_Xod`SF10#o?iL-VcqkAB$672k<mlQS`k|Z~uC2QAEEyH$oEhRs7qxc5#Z12jOl<;uN2qlg*q7~=ML<XW7lyTnyv9OsYVoN?jSc$6U72+`)_0I}(B*bWCqmIHfG$L<&>B4D(TTPvhQniilwBhSYt+p(6*gPiw_&G14N3m!AcsD~>uZcrMxxvwTi_2+wSD`9(uZxMN#YEC<;6wAn(1+hU930>%W+4oqGpI5Iq?`mdl7r+6HkB#}%Df!dpr49XjA+l!%zXkJ8&x#YjsL%cSZQqpn)%vWaVcNO<g@9ASy#o5h8=(H=XGlN?7YX^T2ms2*!a?FsF`lKV}+jezXfpH-qJN4hB1f@bEsi40&t^!kwou0Km3vabdHi9^My1F)8J-B#}ER;=FspBoOb5MQ6SKj8vW0Cm2i=84+FfXD+Df??t=%*(Sabd4a#Ji3?9qz1=8?I1^hGHDfuP|E_}@(h$4m$^g<+%?95wbvb8W<u5?vblARyl=H5=!Ha63Mr!x{}+JQdeLxp~|a-hYkZaIL$dl?==ivA^nPoh2l0(C4*kw$q`@i?7%D?2pm;*R|57o8>=q3mYI1W`ePZ7_Lw@u4`9kf@D=+h1%Jgq{Bivr|tf`7eS<#}O|`LVKYzDG&hxF^G)XtXo}Ma+guFde?ctUP3p`26hnw|HQVmeOG|1AZvsu5Q}q;wu~J*v(zB8sSQbatw7LPh@?joW)S@xi6t}*oh&kO<85<hJYDWH*jA-=xM-!CJ)So8v3-oBFOu=BmM1a8L)!<72?r(Rf5b$#IDg?`8mEPmUi1S`w7Q5Bt>~j``qr1lHI4CZb(6KC5K!ZVcW7NhY_q~U8^+X9ywoxNth2^YCFAJ%jwL-Lc-U1_#J{>*0IQ13Uf}6ehf?F*VQpyEitN>nU)|_YCEeKw+Qf_=3ciZbqew`I8Blfbkv!3DQaALR;ccW2nH#DBTG?!_USX+F`^dtxZ!*5j6RVS84Z2zo0E<L67+9%0rqC(E4x?d*;vV9h+BBiJY><>@15R8ohGV=>ro=9X9E`80)6he$&%~9$ki%lTtJ$PqUdV;Qr^P)>L8C6C)sqO?6Jwu*n_McGvx_8gXD|~kwy-O%X9^Y&W#tJCaEnX(j-lSy?6l~e^D^ER7X&)I@9-UKt-K21W(Rp1(RCGRA3E2*tFy98_0}5f3gS3=&6~gr!kD;O!nl3cpWOF#X*Egu7`*H_=T6n-x6>|3#qfF;8wTCed^`Ox&g(S{K&iA~s0U-wuxr;lBes=t9oOXnPp;@TV2P9E#OgVH;wdJNZOw{lM#zirj|LI$_UsUt5l2LeYq0NjWvMp`p5&|6BGefCp~*^U*(2zs>TJxsX^Gt&V#}XggKdUGJ3_Mjwul}K|L|{aM8^a&@lv7E6Pq!wq?9^27i<h7HyjJuZTKO=^W-So>)w(}6(#QPvHNm&WCDY|Ix%*8J#g^P_<UESQYKW_@lOh0+@sC~62|Nw3vr9?wbjnt<YnJ^(ord|@=S-NDKB0ncbGdUlB2<?PWI$e#$<Cc;IeI`c^cLZ9b|bUjiIU`C9xLTzGE7u-M=3fyLP$12QA(?alRlZqfYJAuO~{G4PGotJ4D1e7?%(r^1|n4O2lRpM9~Qtu$H@uAq_eUZJAqZMdT$hwpyYmTxh~D;y@gki?9dU+4H`hgp~Xwd1LN!^kp4VeMqy8adCWCXWF%qUQ`4W@o;zB_?>Q7j-ss@p%t{q>Rtm%!3+ERLIO;_)#lk5=H;nddgDsowi<c?cBkJ9*%pxaC-}+}!$b-dtL)C^GSdZ_&Txv-5--O!M;|2K$%v_4$xx~JtuUS|W)4xY#;h7$T>5%Sf#&)S128KEcyF;L8S#b$HD^88z5+jX4T|bM>&t2k^mxUKqJV>wD|^Y)of+<&OoE?bLk4<I^Pe8&G~`)ja1YN+o-+IZvGW4@Zj;9ISbpl7T4uS7{S8SsED4gOumv#9LW~&vSMamSJ;)eMhUpdWHh$K!mMjwN4y$=sETCJ$pK4@N1Tt4Vht<5G3ua7}ySsRCO|xk(e;7i1Y^0H!j9Vqz$A{(80A8E=@nWmhTVG=)hcL(`>BoG_rd5&}LS-x7Z*o1qAX@_52K_ZHA09)b6QscC2xBM~7>2>?k)bevoeC$SBC(t)04KKThJe_3AH8*Yl}|&$h2ZjLzTx!mN`flJrv$d|E7xG!4osgW-ICi<QFt4`p+lmZCdv*RjR8G6N@2+#pbk)7YqEISOsm3-Xs{p0@vO*x<X=W@pS|Edh(jv7G?C|S4Xq$b%SWvaSf;CMhwE@;E1+eb42V+lOtY5eo5H{K1V^D$^?hNmA(+mgBs6OKXJgG|5ZESHAx-sdaO0IZ9kDXunON;W753tss!YhM{@fSiD-Xi_at>mk+iro#x!k{|O>9IJk{(KKH(HMbb;;vf7-H(zbSZHaKbnDR7`SrQYKUOW=+%b2%HELg$e;QFe-`k%GuMFm5Cy|+Xof6w87`x3v~vb6(SI1lamhDnDYb%VtRIZ;D+brM`WJkj6O9O*@QRyUbTHFol;=I|R*;-XH}f8|p4BsspiR;}*h6KvZ+?Q*jXLYS-F%eraOLFr{OXp8Cj%i1%|m^wW&sZ-?h?c4jvB=%L9-HG#0dccsGlg4<lO360YGl(jA5F3!OZL(!x7jX4kDf(_LthXvpUBp>K4c<Ol1z9bqNy^j+0(WrdHy=N`Ui<3~E~E>cML{K{Xedioqs7IYE$oJ8)fRCW^+VdH?f6r`<Vi4OpVLo;xsl-|k9@KpPJO@=Sk@LD?{|fW=@)S%H*Fzh}G&sOa*GnP$*;3NlK1vSQTT6URt5TY?{zO<9DEX7peW-iZ{A;3|Zp5TS5;r!6I*v=4cb{;En0fmb0hAriCEybllq!bhAQZAwJ(QKxU(1MqF5_(LS1ovxvdK}M*T#uD!A{N1FWyS8E+ipXbfDC*a}AFxd0%FqG#oB@%MAVu@nk3rp}GlcR<V~ye7u6#0)R51N!p!&u;lupMcT3~q29;b=i`&4vwk@JP};$?(c7(X;of_LGDXc_4}3nV#NuJ{ZeRnM($=w_YyNVSmy-uSw?mZIJ0o1_hO$jgxV=&i2?SGHA9FM^0u1u0rydEk@gc1LxB-`Z_1Xa84;E3Kb|Xe2Y{YORc<<{(4NemGrO1W?1zL&avhhIzVqW{DU=(KQ#Q$}*#qprCVti+oRbF#ANey)Y?E1?5T_G=1L%)Ym9g$+k-S=ExKrP<OV-FUz#clR`#NT#Z(5>%B`g@WV(qkB*AtPr0wl$N=9?kC*xan~3a7W1L0jl8c!Cs1D|!EP*)NX;=X`NGNMc`2PPp7TsU&Tv)?16|Qm*;p!#c{4jBj!xEVK!2e}CB-_^zVdAO9!(BGmHz9CQ7?kEf)&|FFIkTWqy%{C}<NQdc?Aof8#ts1SlW$?q+s?%>jCxMKI4K%5X>3eyywo&PEL<h7%CZDpO0QYp5RknD!3}UcO85e2f(~+z<ua{;UubI`xNA-c(86}GYaqEH8vmY>W9ud)9a5H}1<Pm@!VxrRg*sT}3N6#7c>gsZH<(p`$oAol9gX?>f>kD@P!RIyb=Cv_z37RuxGQJc@Wm4c7f?q|`=QFmve3kMb-+S)1AMASV~20alkg$B!4EYYHIz%Xj9OG|6%@uW#H8w)N5y%3bv&Rf+0s2tZcl>B*vqS=W^9_%5z)mOf>8-rFxo<<Gqn4|cwAZfH4O0yGi6fB3XvlgB$;JW=Ml_!fdrn1h0{CY7L*f)$%s|ZU?_X+N(@O9H+3a>TBy7Ad1m6mVO{Oep(eD*!Er2wr&0xJ4qiI>T9MEVdj4<#Qg&!6N(uZ=Sak7^;R2&B5n4auOSEEtBv@U$s!a8cD`v8Y6L_$5B92<4%0LZn7B3x%ql|T>g-?Q<2IJepP5tJ8LDp>fa2)eTso#)!Q|aKI4<qq#>JhKqsF^p*Iw=)j*B@V>?uB^4mCuw5*b@ouiU}^C1aY{bQS$**z3nf<D&^p#7o=+rEj?*itt*nGMe`dc)#``P_yn_~9&piTd2&v^bj!5to8@?gZKXzFqa$-0%rJ^KMO`$2cA*MjQfGnoLCL|Q&UEPbx6a6MtU^-lFW_lGKYQ>%_<?K)Id9Ul0k!7VzUJCsYo%TCIk_EH-ihD{Mzv2HWxcb5yqtM$2MlbU>%*8@BQ^DCSFKyyGqBtMp!7hM@-R)^z>-E2MCPNpF<)7`4-^ErPbnMVKWB%LX;Q!eGECcDM+zR);vf+Al{CQ1he6xj34e~Qz0(~-eoJK{EMZ@bq%}A_Zu2lAuxpKKR~3V~7a)qrBZ8nLKuWZ)(Ie*$dfP3^OPy-xYQ+&XRiq#OsQ~cCaK37#RE&F3VQ{?{Vadh#p8r)|VKjwg>Ud-oP-<^JZYbX=jE~lMSXzpdz(OVMsm8TgSga~9CMv*+y{mEE$W!wHW1kRy<b3!ZEPDTDJ{C!SVEa<$l5wO2;!5iWgCu~7TmoDopY9sq)H!(YUw>~EVpA0D=V+g6FiL1WYKcyBf3IX=Tw!iM3S`ESzXtt<nR2!gaBu(!kNZq|u~#xJF!a_8t9`}H-boQmBf1Y&`(%DVG8aC7|N2dnvrcjXn<rDbx7RYcF-3mSVbVp=hk(2omu1o`=<*KYEA38+NYWSZW}kZ*Xxp2vdBH&g=!21@w*HP4l_N}@0QQJC#wlC9k|_{;vjT$_>oDOvo+#>Y(^>=8>#a9=_Ps`9n~`SrXfIiMo0ddgO+=)gBb20p<~`j8=VhZUz^94BU$Q(AjCPn@X2`2)b^%Mvo2U0M>fFp-P#dn*Ys~@!1Q2{I=}obOhj%vW^XQe*p4x^ri!`;7MgajBE{U`=8)g-6P79hP5XTpAF<lk;Xh4H`#R?^LsaQe+i)G3skwIP<D5FSVQGhIrMVRNnKpI9@Yn6AcgH6Y<F-7vNRIn3lRpvo>ja1!Rk+*|t@qoWg3HCJEHL4>gs;;YscH0zdFhgk#-b|rHSY{zlC^OKb4e)$2!AOqS#h<x^!<sgEPKXQSI*-+%Q`**NO2yX6EoWX6n5V$cVx-iD1w;)4dU%fS`){TxLD_;%V|@}YI{`*&*3R_6225&ucEOXc8wD(Ks>H>?$jcl8CO=gv0rp?MVzwlO3e0O|g`CX%EyN?&d@p<LE%mNP<1zHb1L03mV<>d->>XFq2MjiH$+br>$3=?fs*9zz+GF{9Aau5YX@isNE?#_`<P^p`dvqG71O#Q?Iy&E-X}E)antDhZ5JpOfN8<jOE(g}XMIpmVO_KCKAG9@9laq01(@P>37nCmwKgJ*BB=FviVyA(*!mxT4`b}GSEM(C8-F$?~LQK>q<bMWq3E*em=%eboO;SQ-%By^X2pxyO(SRBR0qo<YE(H+Uxd2sphQgD~tygLuWp;Ol4znHIYAed5=s~mGw_QDiRR7QXlIwpR=AerQSn%uE3hJ7#)+`*-`pH2MQs09s1!0N;B&Dp?<CP58I0S<e3%t;?S6Kib76$(|3_YqRtKPd<#Ps#<pcq?Dchq9CWz@+LWc2zOmjMNX=)qQZ@*mH>F6O{K(qk*W$^zNXLx($?5F!|Ug>)6?F7FPukiKka-~e<4@S@Jrb!Rw2+*oD6Kmv|^C0uv31Vy95ceS<u=PkT`%NF<>f_c<~k7TxKU-$?EzPi&EyuX)aY&I?F+^?Ua6FVqYOHi(K8;x#V64aP}QxSo`bMT4r!%4p|UEcei6zvGo*i|(Q)2DdsJg(8)Plk2G-%;$tG$@)l+^h5wkq9}3C0$`u<egkD8W%QwO1}j4*cUU$N3dCpFwoHKL(neeJ2enxE{ya8e9w5hYa_f7X5kMInACQo%y6sCpen2_T0+jdk`#793>4{M?+;9wwa_!Q*Q$Nl0{um2iVlThWA)ttoW<1ed9PO|-iamqjEyTte~G7SXrPIhjf3B>QcNU3O4ACM#QsmJONJ$Q%WqF=4^#S3WJ7(N=i&+Ex40>wku9X<8Dv$)KamY*E^fz{_82|Bb8R_pC1BHIyEMwM>8D5mY$IO7LN+<gbg-Iq;dse*hS8~i466}apo=B6>cCKo=IFnEt~5^_X0fw8oVP02yyN8E?9hT!y_>z>ns=@*z)9ioz#G%Zwr>13Z>l!;Cj=)cd*q5ZJ|U&v7x#HB5B&T3mU-w~1yb>ynzPbaMq%}#LgfQQ()|cju%zShF?YZ5;UtyM;-tCn>RT16w~Rc>Z`%3P;2|$1<Oi-oo}-^&WRD$LelPdbvqOQ5dc$giVuX$tOP)lykK@4HwgvLvk-xGSXw96X&lCDUgnA6SY8e=tZ(QMJHs}ivb3-UXO5Gy2lFYmxU!i&ZUS-D>xM^hF;mc83lq|bPI-X2P8NzzJ_h3Wy<^H)aAPgPa23xr#FwOA;a$1^KcL*)61dQ1Vr~o&D4Wb3oJA+|>Z<U}OYp~kB4JtJwms*)GAExkqRN0x4$(Kz$WpZ`tKsp4B;Z4+8iKdwL?$7U@j#2ZZVxj<9%jYWW7sU0t9q?7>uKCJ%=cc1BqZ*z3Ziz;7fcxA3w6iP6I&V>oPX(g!7D286`DTF-O4?1KK;#U<MdK(TbDux{WJC$^Mck*GPBHs@Dxb=wb-DV;VjJ&+u|TwKG-Y8Wx+cz{U(MP#5q=`Oj{Y<&X~K*eDwE4Pv!kwWf<ai9Rx6|}s7`bA|N0j}oF#dRXdZIe6D=2+quE&Kz#c*9vMi{?A-s`Zf@Y4cchDCnxC&pF?4pRacLjR#xL^@<B`Q;z>a?+l0`Ij>Rv1g5Ho_Bu6$W@f^q&KICXoKcXUXthe1nm<yg#h{J3#cdNF7A+gJvHAdClXFiAVKVpagl#n35DPk*^E~Mi)W3&jB0n0diXJVKXP=qN=h#l0cKlYO+Xuue868NXpkM{Mw_ZJ#q*B)xUQzZWKe)p{A>8fvlziC^&*em_RX`XXwxazA|qZUT^okr>(`Vzh}D{gJO)nn2IL8?ToVo4w7Ghjy()g6pb#31@<!>oaA}(+WmpeOBj9ulp|838VKaGbuX?DAWw9@ZD&9q`sc&e4kF;VB4uL?7c;J!Vy8)Fenec)0ez$uO1>VUT6q*2&ZF$-wLC(^c#iP0qh*O<V#B@EI)tb`*=QN&tXq(Pdzl|9TR8)7zy8ED49{R!L-g^KWW?MgTbkvhjlyBT$SNs2TDQ|wK^~d^H*CY64u`j6KFG@(<%KuP;*+>XlhuC%A&+`HZ;7s)d~yu02SZF3l@_P*8fEn$w`uNJv@#jG1w<wzm>j6v@ektI-WOFGaH`0tGIE}^+HvV}ocCtqyKHJ_R3Mu;kzxy7BjOQ)=UCdvDy%$FcDf84pAu``i>djhD(x{grdR?;OTWZXxBJs?qs;n3rS`a+Kd)K<P-t;{MMz&bTy4v<pz8P!E(yFwhtHynfj_FE04(WrY2O`DGNg#69xV-GyJ(|FFNXQ%x3Z^a+wh4%1ep;P;>~2!pzp(nvzx+b7#RI9%hy4wSdDp(58DU>pom8*HzyqXFPdT--P)(neUV*28*7r=bh3=8!AX;imufJ3RbpT(Og)wG9b;lb3QSH>h)acUmCzTn5NwlEK{vCGsn?w<$d&j4t>lE%=}0wt8>3SrBRj{>g*<JA>c{NdcBeS)!tq?!=RAOLW3jYT?y~t9x+!}iz^3>)dJe!c(<kPkmgfU3{#Q7h|0)eK%r)mVU^HGgFZL$M)JX$`^0pOyE^kskEmel-1I;Qj?FW|rAd*h~tMCpg0HbnsRxHppG7rwce?3}DfAl94eKMt^X9AB%PHQME!W{vnocVNOkExT)Tmy1-jhi6lLCe}STg7y_66Dpo!gRa(#@Ss%{{viEzi!qTwapo^shdxqTzt9koar3X5R5Qo^gLLzo#^XWzY0mFrpk{VS2JHi#eE4wa1-L@B^b$7VTDzd^=hb9qY-h|?td?d*~qlEKW*um7r3*YfdYGeoSnd#l-In3VAiUQ;F3WvjE_fbQUWP%1qKZ(Uh-hT`n#DpbO24=%qh6fNo-JH&vEAn<Ni?PT2%>mg=#YeJ!1p^A;UtXGgc#A!9lr>;G1h8#FfqCro-{S4swhRGTdCz@_6}Z%3nho$3$V?^GJOB3Gtb)<_A5uIz8CAF0Obh3{)NKuOq-0tX6)AFP{Mik-W7m1BwGOOsgb<Hbf#fF1N8Ib9sJJX`41r-WIPY*|CU(Df(GoqST3BHoKeOIecN#?rvXb6t3$==xjUpb3l#lbM|a6JEKY*j_6vc2tNX}!WlJ+M515IfO9}=H$}Cuc(N-9sm_ePN;^vi7@qz*xe*mt^Qo;88WyBcT`h+*IcnRb!%Xa6fFnL9<+XrWFS(8N*!5BGN1!tT{;!y$V0WE%mdtE4qgR8jz2cr`&@)ilqykBFb!%Z!<G_4U6xSILTtlryh1^nkuJthK=MPpVwhz&_)IN_W9uhT%x5#CljW{KJ)=8U8oog6055ht_emLb-rS;Q0*RyNNH=EB&BpOA(MbrAWtIEasF+45I+W`8ud=?%6olFN+uhdQc(}2{d8M-T_Oex7!M*c)?RaJfWc%K1K0Z0LkF*_>J8!fXlKB2_N_D*wANwk=UltV}MF*?%wMM5>6DEaTL9?B#>nN=6E^u<j~Mau47B4bN*$&l)&F$v95=bH9JhU~%>nHUzXwLL^SlgeYBkg++5#ikev^Ws7aE36iAO*{IK&pdv+>oU`nEn4dP_d2yCp4yM|)mqFCbm&m%!Ur^y4AIG)jBj5LGx0RR*B6v`Z;5WP;zT9M%ssBr3t5p;HHH@s4%2TChZ35I$<k+$zKm<;(y56rh#sowm}-{MCNj=8Y+Na^Owl7;!767|Me9QyHektoz6S>ndaC+G+|U(hD9PzzMr!e%syd!PrvBE%<K@`_t?<YLAs)$;=wZWcd#HD7#D-8Hgcs;Bz)-)KK@-Sa9JJ7KL$rVq3h)MKpn(N0aNvLnDo8+u2~?P10R#xJz<~oE7~nwx0!-L&!fb#As!Je-SpWtR0O$)ZJfuK_3@Rjm0yW?~yoPzefCT|E*uVk^13(}E2rU5u4_XFFfC&Z=pnwG6fd>Q#JrMb{KnDX9KmZH}C?LTJCQOvBwfXiVh0H^J92=V2kmL_YLF<@g<S6}_TqYvxD=k$vHT9uy?AZ>-kt(j4dRfWkfkwz!gJ(z|96sKNXNFyUq-rQW$&r?K-J1X2t40p)Bv(wtNKC>bci>;j!!tICHFc&_Pf;>0nI$~q(R5aeLa1TZlq#$CjU+RgQ)}fb*Fz7Wni9c!v>6wzd>Ba@weqUU5ShAoENknS@J%kK0})25IP6EcblPWmcSuF2yqe)E+O!WwjYc)<jOPJTBFC$!RhN-`@FZ9j4~vk{0jIN>8EF@OnBjw{Tt3a4Zu7A2Arsdts=^<;L!36Kh9qdpa!_IxdytOx%J-i2tKCG^y||f_@$y!43fF4X$%7soB%q)y=ZQ8*F<esBGV-0%zl2CN(N-2I;<cI$Z!+~uH<FUmUU^M$5=7vzIXTeqk+MK=haxRg$PeU5Ok64#o`OE#$tWD?DwT)fmx!vZeP|x#B_1JSmGr?ziCDUZA~W){wS<i6P&&$vxRRWccwutg55~g*LKLz`8zt^J{6*Mhi6jwYyI0XHo@$EE#E9e8J9kio4^*uyge%7n;Di-xMd>vqIZ~RS%o#H?JkTqNWPVxX%&eX_`LygK^dS8w@(;4=q^L&3L@N>B5PIg6w?aI$Md=DkZP?1RF-oRY4uyQSmg|?dOlrv^wwT72vTzS}rbKvvRO`vq=V=w!u~)O0?T)=ubfAZPqFhh(Qn6gh)tpg1Ln#xH6p0%o)&zMTNEUrX-LyftkgEA7lY&<Lev?0{)PqWQq?r$0C}Ybhj}wwqPm?`UbxWktnbNCsz$zpqf7)kWeyvQUP-o@PF@zwmnI-XEiPOo@uszL<5F(3<<8o#bD-_isseMx{)iQg~!?@nr&>~TzQZC6-(w%RA56__?Pq$2n{&`DLPs_#k$&N5aCgR}A%s7fpjlactSCqPCkE|a@+7O>elB<7}Z~9Uq9}>|9cP|>AHoV3p(#Rbt)yy~M+pV$oHq9NcpmOF;T^IU;P^DyM3A;OGdXibka`e7*+di2G3MVt;B%*Db$s8sl61OIk+7|bhbgh|WA^I{o5m}l}s#p{*Wpfar({3ph?7071(91;OW`=KRL7Q8Nm@*q-<y0mvU!AJ*G9-KcGv?8TI8>@Bt@Db=n~<@4sT6I_L1;#5Xl8^sVR%}`S?Z?P_H`o4>8e?-=QD}d_Rvi4FfybOn%5yw-zr2`$m$rcMWItUpIKdqB{E4!&j}BMT2=4swBTyxFsj#@iSa|bTjWa7{3Y8r4b7A%0g4r<q%MqWya5xW0Sp+13gVz~B*&RCsO|w|L5LS0nh2<2AvhYvr6?Mr07+S500bZ)01&{G$^g)7M7G6ztFSvB%IpaxSQ<nBs>8sIKx|RC8Q}(Zh_p&ztwMz*<j?Y}M$$B;(gZ2?Of7|{F-uNnUPUmh$t6%@2S>2{iN1J_!b-AKNXkS6f?I8VzV;P5Im<8~ZW@W{D=*&5rwOFzI5KI>?_ZAr%5OWw^S4R6m)u>y{zSu?v#X^P#sph+jA*TmeI`PpVYCCaYPb<fpLBc$^_=ZWwneX7<jmT2{texS`Ogj=G>!hZc|}SXUDpurr=c;K2>C_R(|Ctq`Fo}Pwa5I5JI8-^VMfYAXJ1=JD_rTInDh7Gz)d<|{XzKv>txqK_5_%|mGY+Eca4Lzb!0?+{(2J*$?!L$Id9SsE~3t*Mel>#ZW~Pxf<;iVPHY4hGV@{@x_%{gyVq|y8Zfjp(|%PW0{NySu+3=M;lZ1W5aCD<#vs_y?S-_j8vSJN@EKYw#!jWA;=<a9erF2SU!Q=S@%dtcQ=vsDp${M?blv}aZvMi0tr|p`gx{OweZs*@o>Ak#**f(GAp^H^L*<wAA$n0-g2=vQ#cqxO4HO=mT01MDX|(pVbrc9GRym)_5(%i$Pm~Gw*nCEDN3j2G7yb=(T&*;}c#X+5k>X{j+Lh=}#wQsDNy&dZvya7Jyr0i>^kt(WRO1bDZIx+5Oj{<Xg9i!$ce~$?*-P?9NY?`rcjTFpM3|5jjH1tr!cr3XlH7M1;cu%~OO%(cW`k+-_=zsv(Q1%E!qFl|k7NFdqzO$fjYt%5s`Y1+5>@dF-6v?{cZoXwF$x798fYa=fCm;tHM*c&dSDknL&5)(b5KY$Ish@Mn%0R;KD6+YHhyy(w2aK8K3twKQ8$~E8blgyMYorn_?S-k7nHE04Uf99=p<pLgl$lfY!4|#i}(i=+byNI?qm8n$akz9rrKZ;79Bc|uZvzTPc+cayE@FpE(98aG9CILklqbQ-|B#DbbKqNjw7MeRTzp8>`?&!6v`)3%#bSesjUMF1g;mIx>l6X6#R$}4zdUiY_WT4MK^RpF6!h{2x>Ybo)F9wUHMmPA)W9=ZJ@DMI8plr=d)jCw<a7;m*HSRqts)o4#g%}D{h{ahDQ}H3EJ=v-YKbMuqD^dSo(>cmnJ4ZFUmGdN=TwnU*lei=JlpZd^;r>nz~7IR=so}?mt4E`5Q;%4%Bq%dxD-vQP4m@M}!5lMh{r<6$fAaOwZ`D(Sijq1L6i)MfWQtNno_Uu=fVAvCcIT>9#MG-WLc0BMGyjonr<;Hwl6@+D-L9a8sgVQ!<e`TSr}FB?w9n=Z+R2kBR9chULwPD8;^hlwmrH_#_#beBUVZ8Tn&P!lJj5)V)bC=-{z;TYzc0YIrUA#0)aIJo<_6P)+`kWriD&wjkt@N}`y<zujGX(dx5{B-$GMDW4v`>C+aKVA`B~denTDjFl^K-<4>A69!c%gQHUm23z8Up#XOEMbX4-9M|{65_p$X&6ss|DCyC)6ZOAy9QP#-pf7PyCWx`ERFqG&cL}YCx<yqvdh!Qg9SEsXox6`(m1WOyr=#g?k5wO0^Yt{GqU>{IlhBlnQwiCq+MlhiPVLq0l@M2Il$OdCljKivRB&xgY&k^s2mB%y0%TZJp&eR%TL>;70Y#Mr7v@Y6i9=7+4)<K+5Kwu=;u%8xg)R&DAi-^(EX`&uW~MJBqyEKazn-T5>}+w0*JTkAzNefM2D#FYAhwZ{c!8=Ebd`uCsu}IL2(|qwmZ%y%M!OkU@w%0k>d)dKcJM?E{&eM)+weVd?ae?}rbDt;aa*f{bqOzYS8l359Bf~a%l~Wb`zy%=^){$#+9vp52EUnL@PV+Hv6J{H_*4cTA9G3rrA)u%^vL690`5<M(@qIXmJ+Rj9e^>5_J_4a0VtH;89qP@DO-t+oWBp3KmPUqDzu;i{sqB-daO;kKM5I#T7MO%uuBZ80gE7nVj!>QsE-GTif_sr=`&^!tp%hBey2hV6w)CG>V+Wy59JNG(NZ#*ToU&JB_tW^V3ZF4*PxwIJf{VF<O2?7Htci~Sc}n^1AwjjnYEH_E|=>9Q#wURxl+ltJI$Gz2u`ZL=g~^$0BkCFJFOwJ;F(rB>}_&}N-K$sDF$f-{KkaR@nEfL%8F4Z5J&+*BJ=-+YPjJ`s5F!B1>oAz4%5G%Jc<n_9JlThVhs}Z$c)L276f%{cU-I7661k5KZ~b#pBx0ummFvAChU1Dc`WJz-+SGIaaXrF?Ob62)X2#Q<~on+k{0k(+T=rw!#^7)O(9aIoFJ|g+4_;#nfN1^!~?8VLozA0g9@_(l>-g8^aF~YXE5GxNd4@>%@Sk(l`rw&AQE)3M8otRK6rC2`DB7E8NnmRc{>X%7pLEXu`szg5Tz96q%l3rXf1I#GL3MH{wd;HSwn0U(yzJ17PUv2mda9!M*au}=03=HMBQuTLuY@4!|Lf~2&XnK!JaCC%Dqo*9e$nn9srzjRMTLLPY@45d1G#C5_5z-;Php4D|uscX$E7oQCC%4l#j#aOX*$6g9GrO2a?bynjJgc54u3Hq%+DE=l%99*#?X;yax8lUN4|<0AbxCJ;Ma`3kdR+33ncLu(6lusJn^K3F1J=o_l7*6EHsI=0FM^QoM~DZDJ{T!N1YMb~4(=^>{>oh1#3bJTozyB#k0@&Ghy+LRsLE((T6tdIb1id#`KDz8lHGlp$MIpYlFot2$si;8#Rh7a|t!KMOZnI#7y?#S%pw=La{nh!PE^@Wt5ofkGoi1@g!FhPg6t;?GkyQ3#!CiSLWMf~Nx5Ldgh0wZKD>^qvq%|GfPEcc{w{vFjbR$8_kgcqdR~ODhYoN`Hq4j}c)dD|uyx;u5v8c<~EhoF)K&r2u1iT5((8mfhjCPNSL})lOE`v3U>?GoK8At*pI-AIcD%@0gg1Yy6x>88!Mbo3vR*E4oyOFEC<jb2Ut>*dVmPuWRKf#^d0rj9$IUnHfM#w2NxW8(;QP+05Y9F!HJDG;L=J47#H<5owAQ`+B@(mr2va=t0Cjo~RvVl13_$7V=#MP3U#vDV*f<`0nFVEQe8J7O>=Ok9H_A@Wg@brsl^)|0YoTNw%yOa=Tk#D*`3LE8MB}3@7l_asGy>cne&}?#X0^bJg+~?+(FCYhTYOwqcGH?cZb+<i*-^o@Ettt%9J}9I>LFg)MKwJR2M8e<jAxwI#H;t7*d=pW^-Khc0dLiMOJ<R5buc{9~+w*Hz%jp5O7<MT#`LA>OUv0GmTQc9QRuM=)zI<?!k*7#s&5L9<_;(qPAFVHV9n4s!-nQtnj@^MAQ-7d7B<w;=JoC<<U<ilRuZIbx_#PFN15tll=+t4KAK<Hr0}{O+@>h4Z^cDL0^tOH-^FV6JG(q$G6?@+8ZwD(LP+qfM6fXC;XtVIiAXV=<mz6_J~~oNXK5<zwaNQdy|i6lu;%6A2<GV*7K=yAL8tU(@j81M8R(B~(gZ8|5jPNcl=KdAOJfIHeq5!~hnlGBB!E;+Meh3a*yV5QSzIlCLv{J<>d;DbBUR+2Gj<Asv-|OiZy|u!B2W3@RReN7mNU;45c8a&dDl+=}#k0Ry>a`{BFyO9u1q>cC<Rf3mz1f(H{GzK96InC-Ldi!kTz;zGMe?lV+M=XXyP-{Qo-Q-V<=G0w2C9<1z)Y!q;sa}mt=I}w^IW$_DM)0hev=o3+F&>Hai82pTN)FUKbqm}46(7f`^>(vw;Z+rCE9?KBPBZ~?L&V0AP03wEJ{Vjcw!OdVb4Y7WQ9MzHcu*+;5N~Eb5KU;q_Gy{pr1B|EE+ii=ZH@f7qU^hIzDY7F&lb@Ox7cX}Js1FRx!Kwh5GAEwRlqhmO9p6pV<dk%awJ3tP4!AbmT4_U>VTmmCYY75m*<Wxx%S(ehlHl;LhbbYPHu{99v?npk%jlC&`ydyJw@pserJ>9WSKPu*1OSQ=ij?S_z5gz43=nWak_!u{-126JM|P&lus&sy+e^J-9ejsH@w4pA&!zlGU}!YkIBI)UL$xu8sg>ugc*z{Dq>t#UoUklbY!s>c#KIT)P_3<{mEuSW6=6nH*ihy)=e|FtG=2T%W-zEPr=r@Op}y=D_eB@B%S8fwgGl`f6)WvtQ-jaXWrRTC_I=Cm)yQuU>pusO<4=l#Qtc=qMh4QKu{Yq#;;vDB8tfDRleSP6R>_30?K&sxzFa~gMeV!Zt9_!SZGFG=ZZG6K4xdjvR#9<lOtC_*EhHH)+Z2b^SLJRCmXnG)wIa&D>~n%1EH>;>B~=brR;ANjZR6Mw(pfi3E|06<lM}WB+$P!c2gW}#vlffEol$tpwcMmS{s>?SFTvoXan&UmGbh;pS@9EM(A1CU2)VQRnW}X{vm6Z0tyrFJi%})fO!?+=p}s|Yo)SzzDk%p+L@tcd35eS^5n5W^Gl=Qw8PUSvqTsKXZ&9S@c4^0DUWK3N(_K(vN}zu+#oR-*4UwA}SLZptdKzF<?d>;+Mv}7zXzw=ch>Et=^i`)Jeken#sI%BETET!x%y7ZSC251z3nLm(WeK6Ch4B+DQQ3wFsu>^&2YiXRpAKXRgKN86sm*>GN)naofy9PBu@4m3$lMw*C>49cH4{wHSgvKRl;}(D)2E4lX+dG<<>3S<kfh;bsb41pmzL%3mA3P~?eeb~<0VKbs{kDvXl-73vq&ogByA^a@_<!Kj{SIdWKEl5trT?VQ7ZIlAQt1~fNWN81ZgQr2Mft6604SuB7SPg>$5ntN)I=oc-D|kjZ+pA!Mkh8(HiMTAjfA-?GOucGg`QHeJ`36VxXmoe6gf&I$!Ig6=H8ycnx=kmaXdaeH#)8sAc6CRfyTz*WL|Z6*ojsd?8}PvLD?#Elk{S+)n;&%s<BgUteM1!bT=8Vu@=LH-LLb7%m8wEsM5hjRxsy$Hl}3m5<-8Yt~%}R6SgxvBP~Sxz${PVyR*aAJptOE#g8EC}*5e%L!pgzvgcNg)Uc?W4I&)7pt#PAb_BDzFLGFfyDmUQE}%BA?;TyhAHG+`B~_3)cwV5Gkz?NU0@>-m9l#t7>sgs=btiDEHhntU3RMd6M%qY8EKN;8&t_xv`et~|4$lw&{0a-onja<U>*!$$~yn|Pr`lHu*Pvm7OK0;KFiXFED6nv*<1NtI1$xGAaF@hq*f}f*0ka#J`$(xkiZ1dv(b$}gZZ-J`CEzun^mg*^*`+tc>{w4y;@Q%ByJgub8E0qHq6L+s9;n}RlFfG<h2=a3l?oUde;<S>^tgLuTs+smvn&T{RO5iR*kj0hJ7_4%ZQ-Oi)F3H3AR~q)j}>YqNHhA)Gm*PSug%apmKm<vnk1FX-dZGTG7!I=hK$W#e_6Gzk%BNVP-Wznb;mU({|!|Ct+``2=7kfRNGdP_7d)ZYFqI{O6W(+U6;j-xjvxBV+!ECvB;<cb+XbgL+)^xw$03bNOs#mOPID8Pu@o%#G|!`tgqJSTdsca)S!Leo~yQ7_4F)0W|fRs);L+5&9SOIyzJlKVjdqL&$;?};?G2(b1zO$xgzN-HCu$}%2(CS0FC>)JSKl2wgXSHXbOdpa*j=~vVW$jAQx}C6VWdmMJV#AG=o<R3m$RUoeK`d51q870!ymckmkTd`VsVCuc$4e!pG_zTgxJbt<BtTMMjIpJ}rF2+O*^Ase`ZxQjE>VPP@X>@Yf!PvvJbpQCYX)GUy^hYL};do{BpEKf}+X(Ub5{(;=z9@$tA*tF7Iy%F<D3<ETqBn3fqHyo_-FVT4UYbudp(2?t)Bh^VWpkzX)Wyn_-S@h+Eq=?Dpc+rTDa4o*}e;*}eX=qEN=ek;f<LBjm-fcUHTZ_(NbxvEvQ)TpXI(eVinY@t{P^6k<aZCdIVbblhPx1%QvCQ-XA8_x2EBQv+?Z`;JCxbt-Et#nf_Jv4TH)RPfbRER|AOo59MibVme_T_go;Shihs}ixlG})<Rn&fCCgFKQBwH@Z-7}H)$Q_tY&vJr4n)<=@5B1>)W3$Umta;`lqZXgeMAq(!txV$2g)?{|9SC4w&mI%c7zw<;Pbub{L({=v?ZdLCQZxBx1lL{}0)2%l&h@g`q6A%Xh*vt(vbJE+{%ULklZ}EQ={!t@IC5rjFsO>b~E@LS3)*)#=ct(=7%hu|?K{G=)GwCkTi=qQ#WBCP?DS*7df(ByHSAw-x#OAAyw{vRD(%>W&9%Z<Lnx(<TwS}^uQpQb6re|F7qmwOgSm+->-Be=){XDlDrVlXp!3gHgS_GHZ*BJVuFGaoU+79%$gWpbIYHJcP!u=-b7=3D*ncj`UIKJ;E{AOA0$|4H46eUJjZeUuj)I)TDLZ6DWZ3@v+$E+P90I|nkvd1vLj3Vz&U_1Y;hq9Gqy&-_rL(f--R)?FQSeXQV*{ld!flB5&peM{!SC~&W9)9$l=HXK42drU3HX5(C4rDUjY62f1w~=?~Fp>gb@D}(?O*neQ;^r275=zoNwLF3a()KwE<S$e7@dsEEGx|ps^RrA%#ytY<bS|#}@=Ka=gs)N~<fj|XF8Qt`+)hnykYGtuw8MT(H9V=!zKi$(;hS%o^V38i26xqL$a*=^UtPMxNk#Kt#Gwrj%M)gt^%@E%2%vFQX>(0%11r--C+VuNUxd=+TxyIi&A3uYt$bpO!!ygpZ?X`D{+J4FbDbM*kXtKw`=n-p{qSBc$Ps*x!x3BGtY7%7NgEdU&+19u9roEaSW;PNG3jUPpE30Z14gJ-6sF{ui?v8y(>z}6`9;>$eGrcdx1ZzTS!2L$kK63^D3WTWbwJL4Kk+#qJO=O$rb>Tlm5uh0(eO^-=bn<2(xM>6gZz@9IeE_Tj-ShX8Cv*`dz6s1X_pTD+x-yi|CC%H0h+WTKY~n>;4^4a3s7B<jbd&9S9T{V(dye;G!7;70^El&T{)z%9=gc~>O~vP*jYYrKP1%zeaky3a$<(N-fk)v$3p#Y?}T>Op8W|w+illj%3EFafD;QYfQjf-m>y4UwGV8#z9-{ZbS*dbo-_E0D;HgC0cneZxAMZWOiB*&!v|sCzcA{c*ItXR^*$!ao?4_88g7o`h%N3yruVKh%3V_#XT7MY`o#$1+a_lm-TAv3aqRw3j!Ds#|8Sr=!2i3P4w`(X)su>gu5<z%7BaMt8d=e`PIiDn%h(M-%Cj?!f&lA&G!Ekc;sD+Np0sA$Ey7<WimPpVvF{uq6P#jfu!Cjg`eOXLWp3Z38L1UTBAU)3;-o98R1ry}s4G|4F)5L|K2ubmjmSN1*Ju?Lnwb<wp%=#&$R+JX8`f`z{JBMBy1bwoiMGuY=aEek&K!j##4MRAkLAGF-&S7|y`GInJbc%VJuPIZLw+1j=|BtF9okGGF13~Ui%3d0iNY&S=O$IWc&f6nj5G(~dq8RL$ZX0rg)}65O%Wt)XXkMGSy%rhNa*#li!8GtW^vkI8E=Ct@dw*s-l-4OG&645M7vJKGSR9Y+GP<n<&*7^;>ZV%rns>yLeBK8Z8kfkIQLaon$HOe2gf-vA|!gvyJ7u!jSyX{63V)%3LUCCoEG&ir+%BJhjm)A@;t1jhcwDjBHk&hj}DCLI-ke~wPwoD43Q!tFPbZ#3H#ZIf_LE5K16CoCZl{q!|GId^jPTfOw5RrzVz@oE|;+&5i{Ig3?h+UrYxkLFI_g`B1NhgLYi*YQ@F~sndnzNC7-N(OQuf7rH@3bl5jmya2zATM$yfwbx!?Szj*iLZ^|u?WQr<2C1Kh)!p%tbpg&I6Dx_p8bLlul0qtj~r$?lxT76w!KS|Z&lujgnPa_)JH1nb)a!*Z+jths{G`dWa*GxlW5{)kvvzXm_hh};e&B&OdB9keHU8Q<?@&tzxXXh&GRvr`Si54}P9Nm;9Q@Y2k86jVaLKY+LYl>;B^BJ<L)XP^Yq7q5ud1O*rcE_M9Pv)MC&@yC=Oh}y%mEuy#wAyY+ETfo4mFsbsVT-0@?>s71nx~u3R7p7YOyxC~$M_kshjq+@Mx)%1b*AHlLN<e@)l27Bm#AIWXO5V!SVkhMPCO%3_NX((hM$g}{B;U9l}u!D=^OOUw5CD*MvPU2|JblTIF$4vAAc;*FzB?Z@Y9DYKJL4zM~apz;t3hWQ-P{x=2bsNRJ8r&s!~NPCo*HF<s)NEVlKv68D&XpMxxy)WzLku`PKQ?Q*rzvpWUOnKP*kST~}9FxX#RV=st6qdWjU7<d>?-Nxq8V8Zs6sTFX(J8Yx!dRU5=%LY4>HniG*~o75W)bk)hH)>Dh|OB<5my!Gi6g=j?*TxX~98r@9Ir=%{HM`Cy?`+i{yqaHG2>ZfWc=KP4L-WqqtM6nH1B%!e@hp8e-HpBsj2dp!8o4Frzg$W=)3?xKBNgT+UnxqG`D|0vzbw5`{$^UtWRxRi^ODSA5!HQglXH`B^R@N^kgxUCaJd>H^l*KnlrP$&|DH1nRWO*!|$a`-FI0%xEyT!tFPzCr7u|{-)$xt)ap?`l9slmz!)Z3IOeqPx%Z@>#i=e~zWXL|B0XvFvXMz2VBw_s)@ZQP0(F@W{N=iSR9?{8*@Nom%?LpK_6n*tv0Lk7jbbM69RG_!_eDN0s?^6K)fV6jZcMK=fyN>woW6RGNe@YH*2oKYK!)N<Krx?;qJ3+GOB#9{MsRq|Vxq9Z0CJCu-rojf-#6t6&ynTmyg4G3ovEYUss$uJ=;QHsADw<+b{XYjZghbW3=+DQKarnUWMEYyMmHm8ctHfSOkUIGZ14h#^a!~gN8V;xJ=C?yoN)0s#Vvk|R}fTX~N?L5(uRM9fq3rbT~FT`@y(Ia+iOu7EXQWLLlAJ)DZ29(~~*z6r?vA^gYaE7^(kMiXBX^EJvaA+ie>uN*i5-2zktGR5kq>iIKqg5E)_>hOonqY)&$Ci#KFn=>~BAOgKjylYcuZoTu!OOfUqm0S?TqwANA<6UX)H$c`ilBivR?M$zs~Q3>bL+If4gXnjAoSeiU;xZbNPFh{t^zJ@ZuQL`T~;;p<bJ3|IluU$Ni$`dtVaC4R1{hHqjeog+f)gR^r*F#lb)DZQu|=N^+$VB)oA{AqJxwk%`VWA&mR7@bbMrd3dE9S-@BzEC7cO<wU9I2CT|y<a(@UOMcVJ&;AS8pzP9z7UaG1Vftkca)|$--p;SnP7DrA7n}!PVN&bXgS~=Kz^i8ie@rMr6?)|j4@XFwD?+Vb>MJlR;n2dD%qPP`S3#9Y-Pnz?TvI5UFb^l+#W=`88@sQQLh!rrrq*ZnS+-OlNh8jw~0}cYu?vpOUN8O(<$a|lwleE}9|J2WqYG~sgLRm2RNutoe4(DSmFTBcyP^dp^X!uz1ytsl38QH2D_}$UFNKl?$gE=A5!b3H!gyv5sKT-h|>ZsgLkr*=CCAmh=ImVQE0Ul!eXJ-IHVlf<s!Vkw}|F#!TWy@vDFPDu)AdqzBRg|kSzM-MfT2|-VlL=a-Nd7qq#Ar0Z*+Eip9YQSjD}vs+L6wZ|7#U7>L9NidDCo$~AOPeFO7khKD8mzJyGGQ`r$Q3;QRq<Z?C?|ix562Q1pvjmK;$Ty6NsDI1ng-qJtdHW=E)b(nC#FGQEs4wWoTS*{*pD3&g{c7HaEV$vdAFByH<<wk&qz|s6QSy>v*RuEbP<|*hW%iWpN9jjW4!*S{2sWOZXi`RMePfvj7A515F?(Am%cF$wZ-Z0}jMs{|4EFQNCzd|1kiYw)G4rKih3@&wQD6&?TU;>NQ%61uwxP2^dTy$w(TML;hIw_x05vsgI`%808C*hW~E8qOP<8D;!)YR!5Y*zh8CP(D^N<i(^%~o=1xLOJh1NNnp4|5c@Hk<aHqB%$1ZWkkF<Zn)9JKy=k%45HDpNgNBqob1U|9W$bp40|oY8O!_^Vr~+cJQKHwwhKlDAdc{bFeOhH>%Fe99vMJzvLZm8Hk+0hp&)tTYV|igGQvhiCS&IWB@P>@^#;w{Jcoh&Jh+f>yJF+UU>XY^>p8mHSgJ<+h41<55sqidDDYBTz;lcKx7&J2cmD)p2@Q>g#TA|TQ_yyS%!$i1&1_h`)JxzQ;msb(f%uU;fC7;92Az1&H0NRr34Q_uSNCR{Kbb>B?Nt%4~Rsr4CtZ!Cu#`IC>3W>~6!q}<Rp2zRQF{SHk7bv^r)_|?ML+Lbx_V0_=87mk`Lsp2PN@&6#n=dQkkP$hqwS3bhDAx;doyZb2Hk|!t<$$2zJj?{azzay{Kq&2jG!S}(dUu#rfjbtPTV?Eq!O1@v0`=O}`ijIv3sUn!nz%b+1PmoJRc*^k(P$!ZOoLA<C7u`sVAbA?5-vDE6BW5%(18tYn!F!AXVxl-tRMyp#*EDbtA`kN2OtzBb<Xu<<CT23<CSo>yp}>%tFbpuRRI6@haN)u^@$q5o*sqFefqychE=k0&{Qe!K$Cr6m)9cblwFMaob+%(rULefYv4#Rf6>&p29tc|Fn|^^&s8EA7~N1B&DaTaYI$L>ow?<cPdzuoLG#L7`2u4D1yOZ1C}P?rWie{>UUe{%^zU>h8o0_Sfq>G_Jc-szzl1&?kY=ZepASUIk1Ldxg&<s4qhq-|_3qO2BGPQ4)yu_sxOnbv^@+%f5b1(uea77Obh~4-@ojoAC0$(Ff-!><(5!ASS6^$DcVkP@3>>5a{hzF#tTYzPQJQo%IAjFCcJxyApxtHv)B5qw?T8xz244`r4cT)k(|-0((5U6!!Wdxt@4+np>S5ysZ`dmBBcN<GrP@Xx)vTnd2#{T2R86e(-gf#sm(k?_G#5GSu)0%I%vh4qso+!#LVk8rg^H|<I3M)MorU`-{<pv(>URaL{fRCF$v)%!M>eLn9dP*aM-Zi9z7gc`*VXraS7S0l)cBJm@z&eJ!uHs65oZ#nY}(+P=IbeyuUi=%l7N&=v|_sCGO(s<E3WiY2GF>eI>a$5b`L#V+$-7)iy(*cMmkjK->HV!*wIB_y3=>w7n2-bx;ZO-CY@fWy7m82qobC6(akOZDf~9(9n~rS@J}ABPq3v!%Cu0%Itf%}0j7b0=#$y!(CJ66sW!!zSB)8Cwt#$3Sqz4KUp1J&(R_o2plwX}ivk!*f+Q-3YxMYemT&xO>Ks3xks3uLf(|TMn}8dmM)>45HiNWNI8Yp83i;Bx%EQQdN=7ds7w2)4e>_-fGX#Yjw%9R%Nf_~E={$_LgsaHe8B>rt_G$1{w*^bsy|&4RljlwDQqk|)8*gg5p$EqY3cnc9zT@r)NNUCbAFHEAsS-2p<O_`3C5mFYq`K*V&E~ez2_&XJK>XdpMDWp}49?eC3&^<0mk#`A(--J6t9kl-$X23{I*6a5u{z6p5_N$$#^j_igl4X5qA(RUzr7A@V9yf~=@aP#3<+QWikVB3NgoawYSAc^4=}Ml{W@4Ea;?tNBsLotew|B?%iHsb|5L0*o}c>o<_OT0$5cW{7NE7tuTXmW-?Hq^3)7pg4DNi|YOOKV?J*T(j)))tFl_Nmn`ONEZ2hi+8VT+<h)*!RDGEtcFtk&Ax)Xvv?Q)6*tr+@%CHqcANGrHn6NL+l*rR}TT64=+F+KZhyr)~X^8b(~8s9}2C9U|{yQ4r8wNhs@A@ZUg@3Qu#WdMtXwOZt>(Mdb{1*9r@HPxY7BT_X}I7*Wy2xbXMR@$5Fa~)c#cB_%WM9Bx6vd}zcS$7iP30--X3P!<y{QbT2#qt43NJ4XZ#tH0Ln(VYqsNQ)~hUOBqW@^W+$(Kt8OeALE59N8u6x%BHo)!z*BvF9fPsg?5oDRfFH9XXNehxRN_X8XgKPhL!z%&(r_g-hiUPcry%eV0f36y&=Az(Hnd=vBcJ6}|5>^04}MK*+mt%5PL@tKO?jngDIDgMg78{m()?C>n6ZHd3Z?CIadabiH%qe5?)_Ou@jOXFvUXn05<_cAQa@jaE(xqmn9di+w;R)8wbpp@gyLx$Go6y+B(f5nD<3s)$?VFg@yz~T{1=wnQGe{<iD9DOTai3xwNTmc=n+1xYKG>pDCsiPpd<sOt{Vck&@L!kBwCvh6&k`HFpvFGLRp@!MxL*O!>jlNhNx*8Dks*vv-tiZ`9EOqXF<%{EAhU_Ic-2a%y3K3cDhwZZL%aLyK+|6o{3P?sA;~uEXAPk2Qgs-jW3j!7RdImD5g}e}zMj6-*4Pp-kum}9MYN*4dr+dbM{lMMOqM6tF3%WVU0!S(>E*hCa0uc&5aS`5XH-baL{iktLW;ToYL0B~OPg2)Xr&$B&MQmg&kkBeR9?y!z%bpsSVY`ajl2Qkvqrg+D=x3!!H-`z!Or-8U_kFAe>G6qrs@S}JAQ6!@TKOzqCV`hy&qewlS|Xg2p(w2AE!oV<(?s1kT4Xl*HK#h=2kUeZRAQ!xw*U;)l$PBXw+bUZ_O(>?P<oesio{M+cVD|CJR4~k{4cMzaBRn<>dI#u?ZA~ZE3bvc=PxH)-YYW0-p3y+rlhH{6tVNS%0m|k+%^KlYLI-jvs_(LDA+GvfygrfQb;%hUU2QBWvy6S{Rz_%!336r{(f|&RNl*X19l_w23VTfUSaqje5c|?kr5Ycodaqkbu&f)PaAdouj_c<cLkv8+CQWYb#EH>1iv5Omh8qrMn8UBa5wIsBjzId3pBvbVBps?DC(t@G9{UktdwbQX@fL?stO7<A?gAm13d#fH_rVfz2^6Q%Ob`7=Kf#zcJF!F#;GqlI)AR8Ylw#kF+!&5HRtBHopi|T5~@6vukQW33mu#ml_(c>D17Z2yM}%5_?$!cf6z5;UHQ6IUqfYl#}4+>z(`n@7*q}sE^vr2L4%5f2o)ecqsg3Zdfq5l8HupXwf^q`g2B&>YW0GwrIJ>p>)zGXj^Ft)W8hFe+<p1pYq#<F$A|dt6c!s4YpqLDgfF%Y-x&PoalK=|-d_IRgUvn5?~*(+Yu1dn?hJPwcE@%X7cS&aWcaY*GE08^Uf;gg^=;ktT)X8?KkC|WMnKSLG@7VVk1snB8Saj4#zx<>L<{Buhn6-A!jKD=cM_bI;4ljqNOPl)MqyaW*W!MR(Ba3nZ)5bGlm5xl@yqcGw@8XHvP&ydL64nFehyzdBvVCS_@H;MW2VnRP|L2DDSa=xj<6TRgX|u=*&;4hi*O(j0WIHVZuV~<e2)IM;<$ql0P<lR`a5ktv32L1&pV=zW#RB{li4wyN8~qFrJ?4AsabMP%|k?0Uz;Mn-Q4wpk)I<kWcZGqyIi--?z*3YfB*pU-1mx1?z+|8qR8#v%8!U;p_PRtLaTL&E<CLaX<a<7NMotFZMA&fBzMf}ZWp`Wad_)}*4J|JuWLMQl;W8iOWrZ5x?fAQ+^Vm)VVn)rFdK;@3ge|bpKLG~B57rVJ~m7S>o=ug{^PoqukY1gKWA496axYS1EYeKb+e?MKot;2ANzb-z~CKx9-G1e9+0?DKKD{Wg*f+~gD$@07?lF_si2@HDia)BR=`LhDLC;ePqA!dQ|4$0L|xV4koe%Xs;Yo!0HM%dzLW2_;alnCez*7ggRot~e%{ibbnL#-eRJIS?JHYC$5H;1lAHgT-(__2;gjp_A0fMg|C}NIn4|Rf;D3Do&C<W0bjkfB|G#{Z-?^Xchw!2F`0qV`e}v92#^<<SLfP%$zINCR*{VD>OWK8_QOs0%JX&QmlZK;9Bhj!4CnL!)47zVt8m%%JjVulAWSE0Fd7@ybWRxOV)uz&o#D}McJIUs=s-M*`eUw51`cOI@Na!}75OPL5h=@Ny>SQ-|s0o#EA>%d4!#b}e70h$-+_st<+Pn7lAw&rM_Q5{*_GMjIWG56)&;x?8*ladY0M?3rr$Qi=1sD%GqY10)`qr3(-_jJ#_sm&0-=J1RjFVI67Gf*|X(Qt(1Iff#P^M_k3lg6dIo3laDC7Z>0cGiQD2rxjOxRfT+DjiCJ1tHm^~BaUi8tj$t7+!kSd4Z-n>RW)GOTVI#8pXDA0-N~3;>B92Z%s`>VaaQ!9m44U2!J_eL$hC4K!$-PN(zebf5|0uqMp)lqrk3s76Udkj3NTLf2aBwYs!Rqv)bg^TG!KdZ7=SZ;``;!~_9AI8-R57EI1BM}-Iv+yO#TyWZ{b-Y$uuESzX!wWm9}v!diNaZrE&2Z<>2*v50iVyBR$x}S=v5;McC?YO-+2!s{Ae+QSPYhKU#&(Pa(WD!+JSa8E_C`Fw|#=YHEK~%*~2i@^>bf%{}R;yU$b-^`iP7CG~fZJ%41cf#Ip>vE&vOBmi&CSu>-@nSJ(O<59x5l^7J?GfnKls{tWRCG$_RGjE*Gb5)W6Ou`pL+|pJ$`)8-!hv^k^kNL-1YWy=nXykw)@9%=65VFh)5U!WY&HCzS~77n;imU({}vZ-nH^axL_5n3=1B%@7rFutnch3_d?h_!Gipb-ODa+OUTczEkDWYoZO8NKK>Wwlkd@;DQxqnx!ph5<a^M`r=JaW=$w<TD`WtH{5Ood8~5dl4-_aG(H<eUPo+(C^L7Y%{i{}|v#P41F^)+`>a>i`;>J|Vh<t-m#>De>j?Nd<=llBN%?!l|2jWDD8T4^(zf~X9Cw03YeBN#?w%nmQ8;{OLTMJ#=cwJ!~lE#6=TCQ;y?V2S!F4($=I=s7KhG{iZ5Glj%=ep^|g>obe#?f_>1@c<3u@tSf7IXJ@KfnIi9F^}m({@;Gy*o)1O<Yb^#F#zgOCs#?_Uy-)^F(7)sjJAs;Ve}rRr2&415-A2^h!mKU8!qbXRusA>w;<xgPCu#sDC_FlS)!e3q~o(6lKM4Of4%iZe2^AqEN4vYadYJ`n}0Ii=+v1$#Q@AT$709zB4MrUb0wh@f-8&Yl)LIc5|Po83~nnaC?)?F_$b&>pPOH%5|MCeAehB%M&vyzQ?wmSvB#db<%xF-X~dEF?Xq<UCG>Xx*C=;r7}Aat!>^3R56SUt1=jv4D0o=GFFZ}NgAIrSFNZ@b(@-wCJn!O)^2>0LLZOrLJ1=>acHzOH7cD*uCZA?=5wlcUnyMWrbzX(($JXH<uW&5z_89iTa~C$E>R|eMMSI&Wu22T>#Cc0E8Re=<5|d(H}PC9&YMldJR1{ioyPiH8tAjTa57i&)O{M}#>T|l=!ly4L+;)8pV@&Vt1y-ak5btQ2!-fhn;VviITuscp_XJNFUf`p$AY7rwRT%Q9>&?8mRmPGmj&}^HFc)vqMdeqE!s$%wV4yr2K^>8L&KuWvU8=J6$RjAP*6NPm(SF-aGOcsvuQzY;<)qXBp&JZ*rFusn43s6jMFfal#ytoVHgI3w{}c2Eq6>KMJ$tMk`$bwFnh(Ui|L?H3flSEN~4(+MQPUdM-Pdj%!#W8QM`42KGozm*EL(wW0Q(38pcBBG)<3)Rjgw1YDJ|}<k1V3h-uMi(xuIGEnShzs!%E#d+G@Gc$hP7r&T(Y2xw|nBy)*i&*aXW+tI0^!m3a~bxpA=u!)LIOe5j2BE~$G%Cx3~WrGbYSfC(T6$kD#8V=QPcaVbv35QNwjNzcV)I{Ne4J@oG1-;;-9}N<BlV%R{P;gj>BGPC!uEr^fCROFBtV<?Sd7qcHDjo`@JIqt*R3zq6)^Qk2FX#rAOdJaejYcUnnG95+R3sPHtSXZUiid}SvF>RrZB|h%l@t_*iso_(qRA0^k|s)nLPJ9>8WIh)(8`0-Ease%0!HgP)Z(LyBUu_uLo+j@v7BjoJWCU~sxB~xRTzv6)znFXgpEXk0}aaiCK4n_xIC(@w4##|Avl2t^wCrV@8KglQz!#`e+2pf5Rjlf)B=x(hG2Fe4Ld@(KpX+|3!_7L86iTr2r|F{y?*KNU_ptFA3Q*K&fCEu9s=AzN9Cfbh|tg<!a}@<eh(yNiQpW3FGhIa7Jvba$1y_p`#^?9C4#d<LpTW^UUZNUeSxP^N{0v`JO<KmILs2!Jokay2yY$2x&<sm?6?lQ5_s{!Yv2F~8ejoT2}}Ul2|Qlep?h=yqOu{}9e8L!p)&>IM}VdMo_1d|9fqOiB-4>Fvy4c3IPLR31hH1CQWT@!rc`lkG|fY!sg_0}3beRMt|gH<vUXiF1`{XTg8YE8O-!UYwU6!D#N>_fWRVr=LrkP<l;uq++Kp8WLaPQ*y|?MRrWOHd<6KzFfkHS8ziZ58<5n#QM8nh~BDTUv%uc|@#2kF^$&Y|{<o0fT4gwzuRG>lgQ>j#1rP7Uxi>h{TcqWAfCtd22QXlFP%?*)eGV=mape9);azaP-vK#=Bpw2<ID>MUtFTeMlA&sj#_3493fI1G{-+E)H=EkP2Ce^6QA=i=74`}U2!`lWWeXeIT;Q=x|PBgFpWpLhTxrkkMd|us8frE5m1NK0of&x@vfC?T<A&_XgjSX+EA+vto%WJJWD(+`ypo}-f67j#&=k0d;C(5UdpbHX}W^Y^cM}t1zu}Rq;<o0!U{<A~9dGfM#apTBIB=ENB*?U@%9ZslLc`oUE=6u9mZ5K-P^(l16@7kIU`emlxCE~P$emqr`*+OQa8R@QQZ6xuJ$)T(_v4Q8$ZwlH(Mx+3Dtn$%)NV!N17+_>EW!ev=qSM@OjyagRKg~*woM>Ltyl?#0!gW!cH1*Nta?woZ?4gzo7KzOSe`AKh6bS}}b=~BcvXw;cqUGs;v{I>f&k0+*aBf&KAC2a6g+89yp&gewHOiCA<wCJ|ut<W$CX0$N&jrfZa0`n`=b>)axw(lN=HWOzo(+a!TFp*|X?9C486-~zsWV}3c&Kjd$(t<CWRgzCTnb52^VA+qO$C&q<R(q%;sUyuD@K+_7G`33Dsp$d5-rxT@w!rZtje4c$(SgTG|I;Q#8O=g*>W1FM5r`3O1cvOK@b4*Pyiqvkck5Vc{CafLLkoLebj-+l#PwWNd%>kI0Zx$%^;$TBL)}%fPp~30036)_9M?^(Z<kKDHF80FHU#YAqwOhdLXHw89Y`Z3ef2y>T#F*x7R$Sq?np64E>dpHQZIrBNG?9W66<z$AQ0miKzwg2+MkCH!5vwcG*GNP=~9tMvy{hWBKHi?Ms*icq@pz0QR|pU0v>*&d8`;B6(cJX5L+;qrQ)RK6luYI1@u<y=0;C*oj8${%aC}$O~wECyGrDAtws=-0UGx*I1{4u2q=R1-7%kR_29%pD6+C#HF(UiL1?B6*gp^W1g|irEp*Cq+n`}y)0MvWY(eOGf2-Fz<7TPre);#(Gaetb9-8cGF1XTG4^R%XmVs2+YtY;wIK!9?bM9Gade*>LTrbCI5J*dA)Zj_VpwZrY+;(HN!)LhP@ocvbP~oTu?=CC?-b`Go?h7L31BfAHcJuq2TIEKcyuyCfy)x_-AiDpn2jRvC5}RVs`fz$P83nF$RyLcWMUVa<uUFLHpwL#Cm}0I5Kr5Zon#29CPQg+)Z!lPs<{L+r%s_{(g+wQ$XgqvGxs^GwV!*C-8=`8ql?OG2ux@SI5|%NflEXm;X#>WjYxad3o2Yf9rw>RQ>6H-gBi;d+I571j8(TOFv26V$Dg<OkN6*(NyiD8cf}E1>g4x`60}}O5wg9@H7~<7n`eIvj&7>+^UjTnM1fLhU-+OAyTEC#&rlA=fI@oOWbyapfZmHuGk$?~o=uCw(5^1yg5q=_F(4Xk0UC0wy#YCeG#ndDL~{C;_2%6Y$N&Go$l14Bt?&%ZqvkZ?z<PkW7DF@T2B(^ibGX{cABdt_SSkRKHkTQEz7%_RnT0Cps)BFGEVA!%S0@Tqm9V9KpAXX46+~vXU9f_H;gtW23#D7`E638OlP!%_7|f-32*)=3R3;g93qZRc9xocVvLc<|FeKld;hs96(yqZke4ro^DXcRZLB~7tc~SvUU9c5j<%Mu-ZEbYen7o3lN4fA79M<)g5^x&K?&zAf<09v2n}A>j@u`4-^47+m#LUIpI}AQRe9buPR)$i%7{|lk0BV_s*+tt^Bz8GY=Gtou6BMa|tgX>_3z`@&)xd8etD#Nn#hC5b;ul2cZ^T@C2ssC$s6sI}^iUYSJy%O_9@qXZkDFhCX=(S=n_?^C5J2;~x;2&OAt!I1uig&&W*H!unNEEWpNwB&UkvGFu;)!<XU~)z91^e3U>>%3O^Xe<rT+cj{;I0x4f}rdHkj-9$#DtxUZGcF#r3i*71ymx8TQ$tx$hJ?5S_&ZcG2F2r2%s>?TO)3je(t8;Vz-<;l)Ku9Ql~t|DG<nF-H^kE)V~>7vxP$G(|Vnf8;b-H*Z_?CQpBdRq&+vIL3o1<RIo6?2cm8|0q#mV8S4Vo$Oh+gQUcBju<(x+rluw<5T4Vnw&`<ooD?pIxINg0s6ZJ$-fIvTE#g6IxYW~#f7<b8-Nc`IE_e_8cqtq(}zB0UY@U~z4F2Kj;O*molg8yKIc>|9ih^saI~cp1Hzg4A<}>hPf^X^g0k@6RmX%nMF&8xW_P}#QX|!h8gdYM##5LEXC;_&X!znTtDLQbIcdmB-fI+85ch)3z=s>8p>qxMD;|>(;e{^aD@wj;yD@<pCtTlorIgutdJeOVC-lAk+_O(5Gf0C+`N#Z}$QXJ?+sYfjqo`kvP$Xrqq0%pRRfWOUAEE1DWChL8n+6pe;6mZAaz81@L`JoqYN-4Wms8@Y2tmPAU}6zL<c7jnQgrCnf6@^EqJ!JQy9aw$y;h18MGJ*@a>Oj9r_0ree7y)MEo*nFeZMqmaM>q+q<0r=7E5LcBnK2fs-8tf|CpGxd_Y-Y7Q)L{X2he#yMUp~CjVYF0O{ZbG(Hx}?(=j<ryUFFMACrl_Gh|FWGO(9v|LDr!d}Ul1xd9)sZG0bRH6%>MhF8OVE#!6C>)~V=*yUPkP$f(mSV3@H6(>9jDWL*SXg0LJL;<$LTF4g*bIP3`|ptCPVIo4UrPhjkO1^7<BhEa2nqeQ&{@MsOnHnu`Pt^g=4QPElsKMBZ=P`|2{4jG2f-x^0hP?^i2GXJ6?|8c*d&Z0n3{tq2J50@fJ`(<B*zYA$Ix|+70O^4Qk`q?WB9bNjkvm!wy`CNR8K#?yCD#fYK=0>Drk`x9$ti;w?I*SjxZ(jvB2q&g<l<mQcz&^Uzf4Ijv}Wpb_5OL(uyu$7gQ5Z-);Bs@;{A2#6JC|xC%fG?ZZV?!%ee?_f?L_+v0MXm!JXdly@a(tYh>$T)RYca#1EM>~BYp?ZHK8EA8nnySO6*_T+tiPI^u$_%`YJE}tpSfW*3qiI{U6>Vs=jR0b-FmkLcd>Xe}7?*fx!5s>Xq%xtL|g&Bdd45AFY*;xSjqT`aSAh@fgA;M@d`QPtTH=g1}?<!kK31Cgr$sGl0ZO(*SG+JDCBH`9X)CppFUdc)13rxt<Afc#ik7j{9*nTI55JOEQY>$k#xWzQvPu@fG?c9TH!)}Qs0RpA)h=V9OzCfd$^QYNgI=USC4J0<Y>0@TumGnwaofqI0w3qZ@`wu4Trh+^#UUBFKfOr^*hqEJOlX7K#ih+5Z2mL`)b#iP<fmL7!-mTN1+-_ovGL4dl`}<TgzDv}53S~U1f#H>__|VFfRg|(tH3*#X^}ofV<hSH*8s0v9?9SnZPWM<3x7#l*Q|2xfSfJelcJ+7jFFusxUs@TCjaL~pAo>79y>Y>X^rk~(jD{EW#pP>)GK$md&wc-i@@Q_Q>bTi%g2D76L$$I$1l>s2PMm|<K<x;nPy3@N<Z#KzDK^rSTy(iR@I+nyd3`M_kCja<!}agfQS<zj1CIo1Jj+k$I^*tMWOjcZnz_*n>k9ll3}mnJn`5uFv5&YHBw)<liHq7w9g&t&+R{FPcw!2O>X#@(FuVCbu~B_LOkqfB<R6Ei+qJ+yURo>8=qbL@?a<-|V8$AhYnBk8m8L76o?>`AVfBVaw<lr>{-V;pCG^b=b8w2llM01!CurEMvFrPM<|1F0N!Ao4<VFX1<NOg<P<zLs0p=cVt-=Uix*g%#*=kWo*#_7JygV^Qa6ZgJ<UeVLs-b;T8@AD;>Xi{E`X(LZ1RV&{`0<QY=Wb~ZAP=eA?;Dq}h%5M({qP}nc_nQVIX*b50RoBy3_bod?+zWa$_tY2cvN6=gVgO@bD9T-&i&3SGc!2yq{Kan(%nO<^qsI>rYRR>kl)C!ws(tXJd#rw@jA_fbkvLIDK!tv3D$T9T60pRJxAvr+9i1b_P-z9TmJ&HTyvVVL`YpKa-~Qyb-5J!S3TwTQjC555*@CHUf+FSP&FCJN68}gB7h`x*d4wex>{}ab<!?}u9m<@(i@-EZESS&a}TF)wIVI{(oWE%*%8jM#hPqT+5Rq(%CV*Q^yymsfxCV#_4M;IqgK(GcgYx$wGr%O7#9i21ZJRs<QQ&2nd$%^J=hrHshXaXHk$y1Xy*x_b1ojw*?(*^;8h&WQH560jZ7k5iTOX60a{>7AX!$p7ybNPI&f47Qg_vuQwgm-kqr6?uC>{scqqsuIbD>B111FO=wh6J#0o)eB(dk^r*?_-FY%Rm35KSuITiyepSA%WYH5#nT7)M*|E!UeS8V@hq5U=z*EF?&I&79pmKsh9@d?m$K5G@5O-3k*iwFb>3X{NH6Fm8zF+F#z%FO5>nQ2n%m@LImuycjo5<j#YTEj1cR`#q;Q8UH24%CvpaM*TRWh98|GS!GCkmp6~_V1Gcpla@Z$G?>KR;cp4K67&#NvzCtJkPT3mp}4L_9?}jVKamrpxRI8fbWVMk$pci|GFgd=)}Khb?Qw})t9B~NyGfjrWX>6QTua)2{ldrmXjyTO*Y}ay4C~C-gyl<xk!Erqgi3jlL%iQEF~Y&2a0eN<AnEDlQ=-e<Yo#xq6AbHk5L3<pZv<#z-`0EeMVVEe{zkg2P!D_;wF?0PpbL-^~(I_kp*fhBcAk8YCb|{(pUFCP=IHL9-~;C+m;92%)2j}UoYW!2~TDcj@3n%r)qh#f|57hCpnF`+_~n*L~GzTnNCzK9+xLAux&Vav0BoKAnd+AD^2Dky|1$u-y+_@O$TIx)@eqe(Bq?cNU?FFK0TAxPvS&c`ou@URr*Q^^AQSFF`EsN0-eKWf}~{1n6M{=YiHF<g7Re*loD<fyEv{W38;&YY+*5Fo;ntFQ)?UaxpObr+o~`@jboL`5*V3qpS<07(#V$Cg;CI6?g;-aaOm8d(7hlUj9w0@3DM%?ES5@R?3QCpcM8jB4J%g4^ec>N={Eu<72nh~?j|3q2o!-BX5hw4q@X4Nx1%<N7@BN*%ew%dCa&eowC<Wj|9_eM(+WaHu5}t>?I|XKvh^ZE5m<Tc#olt<45B~YE`t@;K&+<*V1JD*SWMT{1hB~kf-I!&OW>&<kvs6ZHD?GxW5g5kgF9_1ol}LGCb5`-!-0UMTJM5Hw`c?)Q}Li9$O!so@Xr@=qGima?)sObF3nPhCVzRh%xr(?22#aqZIgF9KOid6Ui3hBU<hn_TWc5D8PtI5tt@w74tuV{ho-?!$GN;pg47JrMud7HNK_q=>xCU?LO%!8N+`DYl^M+c0O_S9f`F9k6$+$^Op%PlO_q?ku)1z9Xw_=(BYJw0=OJFOdpVxbn)kM)(HAwZ=QD!JP_Zzslz>qJ1n*J}cAF?Z{Dm(4ERg>$NkSlri#irXp<b_nnAQqH*9wQN*8o6}<Lr16bYdS`4m$W4|KNW|fp0chKGy4|f}NQT$$aSe9i?wnc|uE9`h1guhkTXsbk(z_JL&L^$L*MGCn5u1Gi!7mKiCPLg5Rzce%(Ts<1*LP$Nuo-UL<0Rk^k+{oo3c7OR%by2P01c4=_P4B)oi~=3X|eK-=~VpMHspjgwGV?OswA<9`=Q%07#ivNr9s!vD|)6<E)<C((nxCU#!MY|Kp#foAku@PsKFID&d(T-wjoUwHY~J%<fSc^QX*{9%aH-Umq6e}@T1u}Ex6pK~BI|6tWUA)ZcEAoil$PqStSF<AM3vfliL09TAd-0GuwIpKL4PpjMyD;Vv2{}@hseL1U>)2O1Zvok+R`)N9!ReD0GS3<?`Pvda{8e^!~%M`jss?oT+%HVTk>h?D3k{gB+I@H6~OwBbWgLqu!)xbAYdqHSLMo{<7MYyWEV15?4D+bP=dCDhMC&abH9kifZixfL^-g(uTj_22R9nti_Z;wEYk$uN6-vB+F(lZtks6l~8Q#e;m7Mxj_j#qWD$aq8q6u}a}pt>F!5Vu2Mjsd1fyex3W{u16H1-~5pXK1-kRAbO6ye9lEUh{H41gR(;^=521_T%CIa?0DdcKxY4?70I~5MzLiMyJciTsS5u$V;<JLnV^WmzU}dij<SS?%!uRglW<nbBxFCOS|V*<U)y=B<m}-jlo+}2o-oRxbGk*qrbu0ixw}eIG$M4Dcf|86sT3>5Lx_4#PMF-UhbI=wRUJ%`qXqC?DvrQb;A5$;AD$$X=hi3L7=cnmy^{i4eB{10TXehM17Ja8CXD(tXjt%p8GEN38bvLN^`OI68hK{X(J=Du$q@!o@Ab6$s{lRE!hT8cuM6AMcb00sP~O~MAd>IY;r=T6IW=4=JXbFR;3ams`7hn+~`1xPW@)6(>fc1A-f9WCHjgHgPe$=F&0^-cGYt#KtWJzT?oT^*#m0iiS)>KkaW7??nYvYly|bTD`<t+b$e+2o3GB*CuH*Y?(D?3#|@}na0N4wf_N(*U)j&9CIs-9nN7p2=VZ4Iq>%Nkih%Mx@6_S=VG~EUkn9tDHCMk;6%*xQS8B+b6CdUjJUj^U5%QYLa70FuRmVz8S-^>PPRmU;lw1+W-NRf!;NlUx(HSl8)Y1ouOAj8%liX)-NApUybZtV5^7A4(*j-5`c#L{lu6=yP0w2(5*1=dI#c-$el8MVVBQkk2UdnuA)IV&0vDb@bUy0*|c??&fR7pZX7?V~_-q$#NX0fPIpe7#_{A@LsC6;qp#-zXyX2x=4DJ{CZUGR@~LwHxO9#w=UGQT0Y8usA|Bt3g;8y{&v%Jtyr>zo|?$Dsmc_OctLdayZOD=8u+U~RYn24wF-`Dr;O`EzEBvic~bzyBAUUjraGHLS0{<Cn`h%wR#BOBNu*pay1Vw=4YPy^3D(xFDOX0Jt1LaZ0bDvKgkk+g8LT$C;oZ;Yl0b7db|x0!Og4LB}5sIc2p9l-u~KX6Lq%Zhv-~=0r;qJ!H&EvbEzu0J>8U=+@?+tRmt4t-!MoXi#q`U;Nl;L_IJadti#US-fpE@PLY9X9kv4Q4Ho?jj6AkHeBmlr*NHy8Koo#9B&h?Zb8=q3y>wM*zI_J+;2J8AkqrNxjHJPf{CT8;gVccE4T5{7ycWuwX=;fj7z<sTQ=qwa(==mcJ7TICU-@?_y|W3e5^SmU%`?hVH>z*6Dh7eNfQEQFh_R8aQA+otnqU_8_R?yje?l=q>N$xjK48d(yNcAb;Z+8HHF&2;VKqfkR0=kvGg<Wsl&mOH4vI=WqAoj1%I85w9RU0M1Fxyvh|`OIn(ba;h9w1L(ow(T$J;d0E~}@(jnDLr;<pnVQ0}u;%@o6yTi}V0qN@T!jJq;Uf81V^#JarP6`q(OyhBFlmtKk=TBm<`K`?6a{D%MXsa~SuJr;bYL+HigVDG!1;poCsLkL&pl`6Q;Py*$(FB~cwzgJUI?|&EaxC*bwoH?*6SRgArJy-AFPM2NF?>YLq@qp6<BAPKl^i;oK7&!KlYHBzhe4W&zMe_8^Z{G`o<s9yrXfrT%;TZXF)Ou>MffRK$t>7FgbgQhu<Bih!+}UCbYL`yj^Jzf4k-s(G3+QH`892QN|soOTaSVZ!R)XW=Q~XYrTAn(ebKo>L@Tr=iyB!9uqHc|NWUx^p3_Q+wA3js*m=&$*KS^ZU-{_Q;*M^cw;aWiVC+(pF58Ne%+bw>UQXtbNaw`pDEfa)E^a0cN|iCgi)$PTNe~px`Wfb%R}Y{4uLTXS?Z0FktRrB}%tc^vMSQW!lr+9vl8hxrlS%YzToif_zHNx#B#^IYc11_qk!H5t6}_ZIQw&*RxR*EcT>S)m06s<pwd&FOJ}6~rM6~7|0u0*Uv^w<Fh<~iP{(WhFy>OL;bPtCBG_eTF(t$$Sk>&M%P%ipOQdwz2vcKlyMg=FFIk|f*0)5Rn0_2MMh6|dX_F~T=W#c)>z)|paGk#k{W+K?DkTBWreG`6aS)_9-M?>bG!EvbZ3@NOshV9LK);u4~y_%LC{I!<i@dd*W`J>x39W}7N7^KWOIhiyEZ@pDMEFSGyov<H~_e1xe!*i;fP5$z?76-Lt^SX-S3Qtc?8ZbEv8sH)AiI{}Krke)jfi0R}G*=vM&A+UeV}NsoWr1=8E|R;QM4odblwIH{vL#@^TRV!4XQ#G}(@|)H5}^A!*WaW}Mhp7&>bC)`h|O{kY*^7ZTB9GC5<+w^?q>-tm-H*u(&Eo_0~dL+x<LJ}kgQr=HoJk^w%LOQcF^8Q5n)qrWPNuyTP-$AtZ2iLg`34k<giKGWRc?$*b#cc2-_YLJiNb;b@y>uR~C5uK?F50tIwA~aa1B+Glle%xh?me-dKL5-K0@Z>@WnrqOgIz!#Bj%?E;BE6t5$;Wju(=jtgr%a%&zg-C@_y`>EP}Hl&P*Z+G-(px(M#aEn7|WV>Xy*s?clzp>v7LOjUr<MDCC@N$$vA9*$Ib59cX>J1v7;Trv_bezMHBE`35XP~na2!7}!F!blrBXS`LFh!XRy$^z1u$S7wYltlv<s9{yDq7naInEgV^-d1+5$9>7cs^J3lAWI1-Q(3rA7kY=#njWx1|O9$>`Jy#97UnDgxpI#LPA#mXVuXRBn8J*Ktvi@&RKRyOfughXec}nT~dwI^Y(_S?LtA@+YD6_c=`*WSGTKlEKKJFF^P&y9?`{H{Cg1G4ZLoLz+Sh)d*2rbV|T>BVNCjx;nLYps*-?em`+vYqqg<tZ_`K61+&jkBbKTzm{M1t8*&`ZEyp*iSFLUbvizE8jW}<j9<MlL-OUpg+8iaC-_wN@x95#d=7Ug)SwG-xEN=_)l15*TexZs+Xi%wIGIKH+Mtq&aOA6OIe84!0;pTY;1t3<NM21Dwmi<pJi_bnC%3sj`n3X9F#S^xJS>d`|%ahq1gJbK?iHSYw=|vxinP-ub&k$<StcUwi>ryghhOPPRi(riE>j+?LpstDeC>)<-l!Pv`EhbA$kp#EQ<9YQto5r{AHXV@mBqmAnZN^DV5IHg*7ien|lhGnmxS*Iu9PIBQC?<V{h>fZkdNJhL?YMx8_pYRH?g_*_L^1JALUzW}x(lUAXn7Pju0c5#q=3IC^=1BdRZl@Hn^C5MMqRM*!`@e~z>U6Gaw-G!RAp2|4bby)TJPxV`}+GC2ep}Vz01B5((p248)vh`FA5!^$zd|D?nwWdAhXCo42}$tox#eoESJnH13@DC-=weI&a*7fE4DzrUO`p$%|H{BAf2kPzBLQh5)OJdqXl12ZxOw<bEj16{V{9|$6j?@nw}jw#><|34WS;vBp^eFKSo+{VY52P)y>*K5dzh_|FkplW{xW7UNcV!k9<mqX;_kgrduK<9X4Z4g1n)Oe1j2I40V(s)(r1f6EsoAB8Mj>wSZ7D7c<X38W4G-bT3`A4vxXh2DIslH_;j^>hvdx85uM>XaiIc#u)>kN<Al>mAmU&{ksjuhnh~L$8Tkl!Pak^R`EN6HLcS1Vyr}{&X&XqtFu|rphAJp-%s)ODh0ZBxJhv%NipI<b6t~e-IE*csS}xb8)?PEDm)cznk6Fi^LqDs#!&g=Mm5-~#&n(DKZ*=_WCP+7Yknqv3pg$cY$*^uza1^QpriedPg16c<m^$5ex&!0@&{j<RG-_Z-FM~Su8HT#BG+ORU5)ORjps~-fh%;_S;9xEGT8tgWo!v;keFePK0M3jlgEJftj2$^v!8GB!D~bo_G(rN$g-1L#)>=tt$MIa-ikP-6ONmjRM`ZP%Y0G=uk5Nh1R`C8W1j~WAN6roXj&I?%~4>;7-dl>Bo?5TV?4^V;Y?|2HX9AkQq6{j@m8hc^vN1N(4R7NpQs)?A|9@VFJgr5O7w8O31!<9idAv-1vv?2Nmu_KcgQ2gy(-z=lR;(;ESx6Jve2wDKRS*q%ZSt5$yW{p%w1x&6!M@(E|iSELE$VQOGEq0INCStsKM0>l<JY^e!}_0?2T`<FT6n&Ne8Fk0Om~<yXk9AL5kzcU3F#Z!--3l3wkYRAueh7>O~_q*!eNWp`ebR5h5{w3dYhZtZ%f2mgj<1fz`m+sO2vVlz%CkZ4%wA(C|=Pr5mAqfNQWg#`r<4GFun_hbh(B(JLX2@*J9Tcqr02kDA~UO)9dm4AV@qBF0asOH!u>G|QSNH+na(q0us=&o!RdXJQo4(A-n{c>*DMK&(=+5u<=gF%adduk~81t@D||BFqgGAYWnj8x_<HEEXqi&wNV&Eiti0$6qlVm_*aa<@!Xs%PZbIw8N%`4zI6VYO>~1;p8AF7gX9$E&s^3h3VT?^^Xb?0Jdm^2q8Rgi#mwLkEq%R29KyxZzgv{b+V55SKg)3c)VE-X&?{@Z?FIjQ4L!bCQ&5}ElE_hh}C3?AF5P9KUImC{zp^?NummAY|<6%fiUbX?&9|4;vf8s>f;hy$7sEt*Tty9UKLda7Dlz)$7emJg1)S&1QjFjBfimu#&z<Hm8Vqy7y#>=Sd*%XIc8*hsQc&egB75$E8@g|GI`WuQreqpMdscsq^?1tl)!}(CzwWp*$#F5BaPz4>xm-DCc^Cf6-DiNs3PrG*5!1Rh&a@|$oBC#&}<MzUe_zLYpn@b6gXftliei+$^Eo1lqxqxhw4g$jON0>%t7d^HAvD92?v+&4aC>i+s6v=UfEl@91qVZqOS4?6Efv3q9M&ls@IvlFp2g?KBsZ3Qol~mGYju2Njz9&;**hTl(@bm3P9?9jG}HCfEdhRFD9<ye3!z!4TQf;e(^l@4e2^<wf6)j22(i!+lt>f1Ole;+kH1zr2}ATXFkNR^CRTxdQl6BJ761DRm(^a3Hbk;N5Q;qVIE~^kS&5>;TOm?Dc#T4D;##Ut?gHwLY`hky$HcdrS8@*jVN9Lvo&J+Szs;5XBHhAhf~hFl8MsJd|#iSM{MyVPOGV}FxbbPC$b~f;;Q948Lf|w+dX2jK_zbuvL|`&KUN?qe`cyy8c$XFxhUibD6h{IWOa558tX6U*W2Oio!%RmT=dVtP9)<rA+(WYlGMTgRp&Eeh^Khz$kU@hH|ojU-X-lz3_XIXBnf&4K|CyG+y6pQF6ODX3<L)`O}iaw__U;&!BkxN>H`tx#1l!!?nD#0DAZ{qx=%%V@-z}I#FAicj^uZIjV7rv@~+6|A`i=Gvvg-3+x@PQqBeF43o+K=B=nXEhAr}xbJ>#?k?-6aLqxE-eQCfJ+q&ff0NL+~Lm3Ob72lFM1F84OTH@!z(M4hWh7=nDEYTW;RD&i7(QQu4J4uvwo`1;ZS-{K{E>OHAp0cO)#5%n20H6O@HKxU_OF~Kl%G}Y0*|x~VP|zYlh0=V{7y_w+;`D70-)F9ea_%oRz&tC?M`9X$xD!S8Ln$gE*iF5YT05d!<asVjq~00>=`A@Cr5;D)e6uVdJ!3aXsEYR_p+1t7EgIdxW&dc(k_4}>Hn1-gB*+<22)ZoMM6e@8+!c=r8Mo_z&HmgTqoy+u7w2_aTd6=*HotzJQu%;oEt))aF_v=@fzU3o4ia6TnCsC&iqtYmL0&575z7cMa+jpV(Y+<CDmclD#CyW17>jx6$g_qDx*~OSk1MUOiT}oUB5q*nw629p;BqMAz~%=bHWz_()1pdw<6@1B$>Wj$N*5G{6W^WizdFUv_<(D@aVLWIqTjOE+fS$zeVr$8&jeX4Omh{h?fN`+GMOu3gVrrVFCl?_ySca==l>ecTKmrTD;#<?UQV4TnAO$_0R@7VU^&D#<Me)AMEP2+8xb_&H$7%<6kUuB3B^k;GbJjzOMmtQIx4cOU6k&VL-ZsG6;c;vBcp>|`Z$S#r%obxwK4h%Wp8~%n1B`rWPW|(831)B5QO_qJIhb1+7=?c`b$?ogKkBlBF<(wR_&CO4$>P&Ic9i>ZwlJOkgDG5_;X`1I|<QfD1WY2<BW_<FaN=}#;%j4iXhD%kNY|%a0XXY8bi&K-12mU6i~!Y8doS$oWpvF7ZE74t!L~y06G<zAa(F=2Tr7RiFkq_m2$6|<d4kNQe2-JXfs#!S>0x1%ys5E7?7gkfn2Iesuf4`C#j=`z{U9>KO|iUOK3kbEY185)sY7HL@T!Dy0HzA+5SK8D4PA2d5|D0IB3z335|y4UF$0FcI`%8I<*nSpkT?aKC}MpmA$<MR?ydvVqj2#LThSX7L}vusBepJ)+qJhuk-@OYd$3ZvM&)^d$?9h1Iz&u4wih0c&OTcW2B}a-4mCpf-ft0R5MI8zCU#}1#@59h7SgVT3)~&;e2BFX-yv-p+jZg^u1-xoPk7)fG=(&pu>r|RS~F$g_3??2R(Yy)kM$OmenNU7K2{LT|8P3a?28X;Y>{`F+?u^w9)L@AW<KT903uQKtgpag-Welqe?k6BQzVU`K1LE9xi)f6jA;QQRIPbdB*!)BU9@{@c_n5NI|uQQ3<HCj`z;}d+CEDL_{{(i-e%LC2zUP%YKX)@y4S&7l>S2V-T8=!!b)M6!JC}%v^NkKE&5}t~QR-4Yi7_5h8afcn2trSLLT4w3qFrOV0mVzXf_pBFrl~FiKMXd9tA0AjjgjnlB&M3*WV6mrho<vc`7!51Q{#FD3S4(7)FO_?b=;!)IG{l?2ua$zf5Cg;TiMVN|Z=aajF!g(GB*wHYwbLDQ^15Trb*zA9Ktgrf}X!7MSGniSr+GZY#n5FZ<8pA$pkFh2NU2wLID%2QMJUcxx*JUrRd`C`%go`zphQxF1Oe7_m4P#aUJ7R}9NRxFkXo$*}b?lI{bCQ0kvVW2$&&Q==j)Z)B5+l(KDtzKgekl^7&M5@5T2C!_I{W#L91C<Tq^01|sNRa^{TS5b$B;;}?$lm1^d8gw7^xm^v8AVNejM-;~HuXmw+ORskzemEjp|ilX(pH@A<$Mjiip~1gHe>iBn<04+GfqDmK_JYJ&Hh`<g-2><<&!CTBuT`c4?nYEdsIOjH&F~e(<58c@@EVrpT36hjofQx+5`9496h?{BIhMp)Fug*gx4e4v9_(*9ZeNIU?AKM?EpR<xDYaJ^Ic(T@ZI|x_Y2`M|5;4e15xn!8u!CT#EPXNg|Dd-k1v$ez>~F1jg~ZTHvPlG74T^cM7_<}vrd${Z5Da-CjCQbR<Gq<dQSJ^JT1(l=C8#hvorTO3^0h|yM?7LolxU&|AQNlQ#kOZpS~D$LV?+hAQ2{qvB;A~L7$_L>)7K(ikO#m*t!J?P>m)ipNd=Eb04m6aW_)3@~|g{Jhwfp6%?(T!tS1rZYzpMik$f)<rzV|p4rCT-+_U*2$Mu4ZAMxn4cGq=`NH%&wvm=6M%RZB7#lcDco;OYT#>uL80^8PXfJ7*18B677WS8q(*40n1L<lR<7j}2th3aG)tYNvN5%mw5f>n{&;18#{kqa4iPZ#fWaMpRoRL0H4aHyht5ZV{W<7x#a^oi#S!-emm&=TA1jVFU96764mV-?|g;WL0V09yY+40lC=mz2pFy4^rF@ULiPf#%)R{`9>G?n<)SaE$VU%rYdXE$|1jV$uaK#j>)H>LEhgTIpXrpaU1tS^ro3{nke94n;GbOAmI`*<4VR!57b7Sti^m877#G5LaU;rc=?{AUDJOYdqZ!7m9=Kfr`%A=wh&OKK!*C?~TPI(JKb*Y0@UgtfKC!vhZ?2Q9-dYf_Bv0CcYs`J3WsiSZgAO>Z!T-?&FR6G4k*%&7N88iK#6OK%HM)1~9<(3o%5(!1~;CStHtEoD%S&ldVIM^!IW+c1+|R#~9*Wll<s8c1%rBNOQk?<h4b0c^v`8=G%TNv4;&&|$+hY{@rPv*)_3o$(ESaRmV%EUo;yFaD0v_iSciDUFgkSAs_SoS;Fy2aDgb$hvey?TTJzCT~sG!hp>RF!c)|bM8wEa+3>%8XB`VjtkOAuXGX7yF%tc438fjM9dW(6(N1K3mraw=Ro3}3YjPGym8zoXWpBXisz#o#1rokh3;t-VpuuSXuis4Z9XUBn49As0jCV+jGeA&o(f(PCKa_zK0fJb?Xq7iAl5#Q1kg7UzzN&%YtB$v;i;8>qgLkcob<3-8lDc~#QTM}Fd&29GG)@Fr<}i61BZ2`+wcG@ASG~8PMA{`d;Y7yNIAos(Vl&YN$DEkE#Z<cCE$Myl8Ye8+a*rX6G8brBvL!S&e`_bK{HYS0y+H_4n?RDL}^!H(YQ<-<0l$g8&50Go65;QyJN%nv^Rs6Xn7&)amu6IQA=Z7?{@u<7Cl$&BE(F^(+<VscosdG-XUT~Q;r$8Mr6yTQ*-gVjU+69oQtdoqM4wG4uVG|nxcx$raz*_6WB%}&k|l8VJR@Z9@e%mD@Z7Tff3~K8vl(f_Bzy-@S_yX&EMeR3f@fT8p|JY9SrwF!6=RNQ*xjd>mgRgg&i3n2|HfGSS_xXDPi+eGw_~x@ebu365?S$nWd8o2=n!P@FPIR>2aL>MV?U4h$t9KDIo;OZiD!L^O@G+0TG&R9IO##!-JyG{+CD|IsW*aEG!^!!~*_S4KW28Nv@9^HfWNyck)2;cq{K^%>bkWt5|$Lshb2$L!bdJ-X?ew2<c?a9pe)p6)SAy(oSoy>~};i@eu)1rV-MQooUj6XV9tZVI2}gV8;9W1*!_RiTSV!HQ5kc`q-F}?29Sm*o};nYbkyu7Q%9Tetej{@f3D8VJBgKVk+N>BsQR}$=#c<p^Ir-@p!X`z}Ss6r1IuC!S>L*RZGf$qvHj~w*ED>kUH(5a;?$COtpsecRt}8<Ic1sm~ioM?KIsNNuSpKP`U!2fT^qp78)-{{06Vi{BbQL-VO>$!wx<rL@Xg3;vPS&51AvH+aDd4`;it6pKS=T5k<rkaReAIzuoo7tw&}+a>W)i&&#&f2NJ$~kIhK)P4JN!NNjE%5tFB-i(os@F{n>Lp{x>n@`nJd*@Dp)c4Sv$RYiUPdz0A-J3-r(DAspHu9Z)kbu`Ki^XNPWds0~F-OG0xa>#sN>=WR}a+u@jREWM7&Xgc?4ISRtYxpl03Eoj$^!6{Lby|bKxRMW^Bz?S&H2<>`q+k;Pk~k@(*_hdB<alJrdcbwn+J?tRs2$TeuqrB^&L4nBCZPBT;k<Tp14dwmdYJ$vxdEd!8TpXmEd_JDqSCFF$~h)>?S1AS{^|=Lnia~kv&(Y#cU!K<Gyu<gewyt1Gq7JgjAX5sO`-m6KI(DwS)lGA$8kh84M1L~9H+^-_67QBq}ST69@f2g1|x=|Lgq8r7T@NB4M@vdTgY?TV6(8p=>%)e{-=$Jjb~Y=6+_FVp0*$E_K4Clp=`Py(`xz1Z;rMD_pmtHTw*H(!y6Kj96vr_7I++l@(#A>-AD!<KM*tl_XkbLc8hM6;j#avX?mdNW=L{9*gm&Ddefe3p35rM`1av`V-T6J?or>nT!z2RTQVY?_tpa;umai_Z%NqQD8GQc>9gFh)WF;5;i{tEoBh@$k$@$PG|R=j+EvI!T)JdsoVsNcv<Q%vP%_&Ax8tm}Q?#4bPxHai2Yi?{nALNv4XWGpWC>MV+eod*EdLW!FboO7w=w>jK?Jx9qwnyPG%VIszl)?OB$8kv>K=n}%`4?GnYTn!3!V)im4eZF9N|gLZ0|;!l&6@T5#r4CcE@BRj1c}ae(Seqr}xPQi;i%xyJTN`EF37_>$D2>HSmW0Ipm$!Oh4u$lZE|KbMQ2fDW{>3U`Ci6X<MJt$j0l|c=Dzg@{%XXpyRn&!)1sKVEq>zbvX*Qjuchy5YkL(D_X{Zj>UEdb2?+kRUDOazg7Zz&J2N^!pKp&2B4UG@vwk9yA8)@@78@={cH3>tfOEI2xO?%g(QVyZjf?o&ynEa9Ny*CLcQnIuaHea>p5g=h*L`vU3&C)=7H&JUQy=rww_?{rv)WUQa1$T^O&sw8}>ZkFGORPAsVmG(@p!Pdc!o>^vpD|m^8+j3kOt-IBTc%%@?B1@tIkbScVXXgA0s)SsDSd?r~pI`cMH7RdYEv1&uB0GR44hG`9$fr=Sqk9f2+m4RlE>^L3^OfQ=OCj=#SF)=?mZrXaWcDm3V6axk@x=itN%rXN4m;gQ9vB-a=^qzh}{`p9<YjOCO##9-~vZ3?-qASORpymHe*{8!={De-8x<Rpmya~1`Ju~MI|5<c<}oZWm&N6mrS{k+lBFQB~1LG4=H^C#4+_+_{b%31h1v;~wWBf3bGEr870TIYf?V<ZW}(meINYi*Wko|(PYf+NY}IAx~<K0jb$;i}A0X}i)rY5i>2+6@!KV_~(di|P|DBthabjC<Qe*h#2(Hq0<jtL~XL%Vs#eC|X6LXxhSj?#{W5;8gr1NsZ(|1Mck>Q0`xg4wtJmyx;H3c|~4_u=j~RjQ#_c?#y7e3A;{MGz@w82_>rd0h*m8P#@#uTvW<7Us%9|)cF5)gLgMp;4@1;O)mp&6yK~8*QuT18FVoA{5?QO2c(=GcLP1`4aT5+%PmYNwqGB05i_1SlN)pq&NtrmkW-EY{XUE%5K14OGp&J`8wW(!5jUEI4z&Q%l*z9rA&3-x^-*L5R0fCovPsrFSddQI;xP=u?fWXNm<%LMQ^}+A(0wzG19q8q$Ew_lQy-ce^$S0za*@#2{cP-+RCgN7HsEwEG{vA1&dhb35^p&arKy2F$H}RT%c8C1-+K1|%_>*QI<VW9m;sgZf$FWpCK^tlFP_w$@R~krR4zfEB16R)s1*IRE2?3Rg6BFQi2VR8X&o2T<Grts0auDxm7<opYh<twb;H{BbqMa48v@PV;)~?<Ebz3u@ceZ1jkb@hnq7biIr@ROL@%9LwtcjB)jj9d(dm?lHP;5StLCuHHzYFaXj2k%`=T<`m^8f<nkog*B<-2IZ^#?+B;-F$->BDBm1GkV(!4U~$7p@TOg6OoH1y?asg!dzf>z-Juba3|L!Y9W6Bk;hg8f)xKXT{;z(DGVp9ttN^pzXxrybF3HxAimbw0SNApO(xtg%#}P#AmtX!@WGag20CGRV;OW<%OsT<Oy06}p7-;NH<eHPE^l=vfF%w`3b6<9cb79sLNpQ<bir>bVoUd_Z(Ux3*;fve`-O-sFd+UBMY@h`h_~F7lfLWm8bYE-N413u-6T0d0_qT-@H~oUlwwK-`mZxz;M<%B<!^UIH~UvCeXngDTF}7d#ptH<8GrmPH-G_r8E*TZ|9Jx{L6n@PLSICfkIiWD64%O<B7zR4$klmH)<BnEQW)^cO;Hg^q`J`k(@-+6Eye_2i5+EJ$Y;*l(27t2X+x4=Eo4OnlQnfWnj_54aIWW{$5(QxZ%OOLIA0Amp3nGbzqhA76)APWAKD5Mz9bA|&2P6}FLPQwxW!6|HQJkug$0!^j7Sl?k-Zz1|*&KZ`?z;y{TAnJ6F?j$rx~_0d6L2Fjz;{K-OU0bW$7ySc%!Znv@Nm)_nVe_0UC3T;Bc)`F<ZHSOCS0XSuhhazAI%UQsUdiEutUd8nmd8E(NTrAoCzF1z*X#pk;2Tm3Y_dDRG$*l4(U|#K53w7O>1U@lAJ3`kDR5FHw{&<)g42H{<Fx*<tYlw^+ZfQc)KF9F)S74N;s!$~dtlM?M%u#S51Z|W-u^&}KnTrjM@`JO7A#)B9v^ER|q~ncvtT_nQ2U???+7pfI(o1Dhuh<)XJNu~NH<lyF5SjBP>;G=VJt*M7Z<B^zu!1l_>UmO3*Ey7z@o`FGtKZROUa>4uLZ^aE+VjWBa<-;LQR7;iw^0j+d~~q)2$%GZLD^ellG~~#>~?}Y!$XLqZWVCi5+!}4jknb>?!f3Qwf$iQh3J8VUW%}<jiG&OObt(tiC4wML11g?zJ`aAFsh3~74B}Q5654>fv?g}yXjbjtVRT>h6<COWBhum>XKODL;Mp`1?1~W9^eiU-xb1dc-F9w@JJF9L~G$p9z|c*RXccf2m%4XEqGeC3INt=jZ|-)+3qU->WZ=(p;`zlKoWU=PevNp-AKcd$>JW89jM|v45+4HunKpyX)%u)(J$FacH2@I^XHzxUkUfEmo|?tFNsIs_7fWa$}qW#zn+AC3NXs(M=*5Y1A3Scw%QOpFXA1=#`f>^%MS^J2>fE<xIr;ojV4a{l}Qkc%&@>YQVUJ2mM=GaIBq&_XCq=gZY{l^KWI3t?}~G@Aq^U<sZXeAr;afAcUhm@yj<^{+FRxJm@lULfg~4%v^7`jU9d!iT)M6W-s9xDc_4kp>^Rlmcx81!6x+H4DwTQjlmH8FBYu6;Y+hlTv$Lg#17ZKn5J>MD&}}01{B8Q3bx7Ds?zGmJkh^!?d2wX^8ch5jav_%;o+n#XM$RhtM%)kR#rlYSj|92wvJPX%52B|mh9SxM4kF)0+hXEL2t-0iAfUM4OL`RkgtE5{*n{x8II_PYljqK>a+3$_r3~2gki`@T2ZHE|{@7eILYZQWxaVA@nibgb2*jsm;n5U@up{@(YAT{V*iF*=Tt&Uo)T$_!!J}(S?9i}x-cDg7&|#Otmf2sl*GzNp{I6*%uY5a4CKG9`Ty{?^dU2V=525YXdz?E(MaD`Umya%(k3DQPZR!q!(L!LLz?#yLIHt0cgmKYRC<q=X437l^)t)1QT`ysRh3{H1|3+GIuJ<ql#!9u8jO_~Lew)6+ys=6j6fY4SJiAsY1l!}Sn(D`xfxuE%DqL=DS`d25vldeV5JZviVk(=%e!0P$Xxh&_BgW*{R;OXELKE&TzZ<{{_zn~5|9O1HSZb)(?L!lDhkuRH0}S>7xIoL8ZvKq&b47k}6IC7==7@a;nY)*EL5l|rZa51#Gd4+=^P<3{AB?j4HN8H}j-%&OgjJ#jiWsc!B6yg&I9e1*t4rh1Y)1W=EQ4Wov=>S4Y{a32lvMkPI+;RlhYhY!w#UFA`n&vpSOO9sgUQIxP3Bm3qHSxIs?@D7Sh4bnm^%nlphxUT_k+;ce$<GXF%OC<AT(Rc%<5lzn|82{xO~0@_(3qo&<yEtU*izD`%=1(@d^OY$K@>_(sar=*puh)oN8OY{5X6B=oTsSDCeM$;0TdBq5o;HJ$_*hzX%>;Vj&$RQ)Up&heX9<L^)O_8O;(Cmj^xbiGZ)8_qZernhZN&@L6JNTSth1N#?R+h<S^fEaae1-y3-D9C6wPyMrUH)qrk>;V9n+O~RlXu0g_BG2%;h>Kz5gq6tTUaAF{pKJ`~1-V(9XoFy$ur=;pX0eT6OvFLo}<tSckyMR&jvfq>Bjc{yX=D*KCvSt!|UsD{ybfrC{dq7>DQfc6<E<9yT9||YSoT603$6LDKq`*5FmM&<A0};ou7}QK`kyTK!;sI;O#NSB_J=xN&18wp++N*eMRGIeWt_`!@=8xSER(6`TI-}!n!^R@lu(X5J*DV}73+jLwOIuw+L?(<r(VV_ty$NyILw7=b1QYCjjjUtZjJeDZYq?nr5fZt>TyX0h!#u&_V|wVM#^R}q2_e;78p@FzA)<66eUvSH14C>es_h$shSO#jE<=p+A}R1#m1)V5#2l&4X;vNh`=|dvxh4aW5ag;>nl*@NdT`_w@+ksvOox&k285GS&_niA2OPX%3Ouu?&JhnUxc{@K8Y2#?E6w4V{BhgVZUMjv0^)<K?@)BWQ&A@8i0`qgJ0G~yqD`=esg^)Jj41yOC{l%kp2kP`-rq_^%gj4K|Ch0p8i<^0h$$aD+-pm`Sme=`C3xvT+7l=U1fB(VU>42{exyTizcZIb7&m03j$r0$a*?W;Dun+8O_$`pCoFFi42k_BoAR16uEP9NOLA{gWx<7lq1IXdiA|~R40Un{$HAnd2^H@&1F`k3=)F2!(ct{lIk&P+U7ObEsoG3&>fET;V5u*@^u7U?p*mrP>S$`JxNQPiaP4Ee8yymlxdB*+Gjzr`Xgh1z4Px7cP5KPdxl`px`Y|ohMAK-v*&ZWkTC{1Rj!npD!%KnRD*9+J>WzrLh4=D+5H?I3iljCD<h_ziE#whk6vcY1Io0N}%VCWwv3}bG5r{MFP1Au<^UMB7d}UP_Rr!Ha(xuClK>%?AkY3ozW#v;DU#Ui^Fx7UfRuT687GE40Lq+HKWyXBaY`|!3_D*DRr3M{G!JIjss<Pso$aLn9fa>PJ7Af>67vOZ;zeoVBvUz8)m3A3{0mK7fJ79uG`^2Sonvp<og!o)l@o7ce1&dK~Z`R6YJ=W&-v#ugn_??pl8aC8ClXqo_P;PW$Q;4CCNE1h5z+>Mu0C~W-)Yzfkw<h|nC|WBJ<0>^~(iG4^m+#Is)6YGkkd@LoSP`eKL`yh74R&j$q<b?FW12Zew~#tF8F--6jPF&dPAEj;-?3CH46yE>I=yBwxI&6P+73cI&oHyT&f4=X=N$&#NW!Nw6J=8=pU|GXC=C}=s`$1_UAtugKZ0LMa8Vc7GFHr1V=YU;o+}9jWl{#cz#^!k|I5iaf`Dg$b^_kWV}X%o_{#nCHy=auHo3-uQMRpBR~s0aCB2#1o|#99y~Z$C(wwv;uvx<f0^;<yMVkD4$44`i`xaUED#Zfu!AD0RBa@C$@_k&T#q?*MS{SA|;?z~#cJJmz8ubLY^+G<_I_3I7w5tB>?Du|~guCRf*vcZLzyH}W5#_;6rbof(dbNtz5GG9Es^AKeC26peOiGS2N);O_P356dk5a-_9v%6@YFe*pO7I}=+a!Fj9Qr^g9%cC^!>>L&03BAxg~<~hi!CYga~dON2w;KH4+hc6PtdYrBduXOTV>=_j7@UOp3ib98+S(Sho`Z5Q%t5JR%A1JgnyM;Wwi5j>!ue@TIx1g+Vc^Q)eyos=4I2gX7_)!@lt-)VpMJg4%Ms|18Ho7$n+)Ok_Q<x`EpN-qhztFtaAWDSSx#K26TZtI51^tLH$s#>k@Dn&YmDUy40e{k3268hk8Q3Tt6<Xaw@e6NgSfFkhqg1--BeRVduMMu(er@5rBIt$QLT0wPPgcmD$iNT3s1SZ!MA?rLPv~-{0qN7r_Al7IhH7)?)Q1$6RjPm88g&bztFc0`UZ+2=_4-^qU61+%wK4j+y>U^GpeSW^5<CYwc$uR=7GMO!~wAY{*c~=2@mdr2b3DC*4GFs_?`^bm;{~CB!eTm8>O5+ZBp7r%P6X-#!15K$CI>Zd1U=VTZDY1Ke@0+W;v!uy;NHVvybW&+5v%t4PKN^s9FJq8?zY6O7bGfJ>DY|8<U~sZ<CP#|Imvq(#UQ;1WozH|V(h_4&w1q3g1)m17*)8eJ8?&FFSkuFjCsP6)*Jm0-c(897+SNd91Muf)d<=Ml+8g^!Q^Lt2$iyqJzpC%vQKvZ~`;a({AkkSpFb<*%9&8%x9S4>FkKLafd4Io6r!_v_3${*E*u7~ZrLno2ErLk$<}y!8>6t{$~P&rA%3h?MPFNRqLL0=uetEd74*0_^cd6?Jr$C4>s38WxoRc)aNK#a^J>Y2ye&1X~gi`_!<^T-G=7kculxd9k&%SkEs9sOz?%kYHIQHV_DjB?OKsNLL+LHH;!*DO!FXJ(9ahl>~@-9V786DrV`QqA+8qu8R}*o^mBTZB`{XvK^V3`kf~3)DX1IKYxDg5Xb?*bQ6yJ(5I^gn9;&sT3@n3O&6{E%;A#l6BOghY~p3o+Oo0vxRu4E_OrM~rmT}DlJ@!<Zw3wUjs}qdT>$Gqz?}T=S8`Dt8+d8*QC8Z7GK=p@K#5to|K|#$X@18t5NwRlR4K4?bAR#`jTW`1_@|gzy?;l)kfE$^F14bcS@X<C5JM6EpR=L$aUWB2KrayP9?P)tz`$5IYmCv+IBkz?KK>yDr0I6^njz#70O(ALQR|RvIr!q4tVse5Qbt7<i<W2ZRe}HvnZY9(Y(hT!IRi8`z^s4a>>!q3L$?sgQu1)I%?YSdH^P05aFIum$*nz?tvHm$U=mHK)+@$Wrn^N-<1hfrTTtp}j#Xyl^}BQ-MI(=%eu#{}0z@~+QSljSkjM<lE`CSk&d&;VMj;j(HIbNo{gFinG9O1AByrL*TT*Q?m!2;uv7jfXnV~`R(dj?DWo}Oc%Svn+<nJ6uCbu2f&=1n7@=RF3f!8|!GvV#z#EJPcp>&61N<R}ulQ_AY%ZYbLP_0vqlcaS~IzTZoNnYhC8MH1IhKy6yev4@pj+tgcz}a+Ua!>cZ^$Jb&P7w2t@X!z=xu>~J!aZ%Zp&PdsX3}QpR&zq9%d>tJgzk@jVc2nMH#;Pl+Hz$R{9NxuykpuWq+@pu7&4%ekBS7gR0#bq0_uv#^;y-(3qub7P=avl?#OI}<PyfkWWMewfApucYt6X3V0K44W*MJ=w}d67;+g9g_abTNG)Ci-Fnt=yj({}<TCtcNgKAkONHg86Xx1yjt;dFY%LA1WST^m)#j*jT2?k!bbM4A?2o`BpZj0fn@W8BGVPpN1lJtbEf&Z`%U=LKh;MJucQ3|qAH0)Ol3L!~oPPc1dn$&+HSPvtMD@o%>hy0J~>2ri&d^R3#%+ysLSkGqM`bH47T8%`mkkHK6NJ{<3LuTlb$wdjOC{9Z}ebtQiGPy|p8!F{?8^MgzkYjcshIbgBfsyflrY;9->U8>QYce5-^2H~;2!6$6A#N&ed6{>J>3xgfvDs>>qR-6P??Is%QwPaC&%)TF#Tz}N{GWK-xY{TVi}Ze>O%wwc5r=HMk_IM;<+q~*RKZarqc~Zw<-@@2xwg`{3a6B1qSfHr@xStdbRGo^f0a$!D1c=-uq!eqITz+fZCLBd(izFfVy$4@1r*fPxT|dOvYfOQNx7h?J+?r(aXKC8M;%f}!+NBcZY7519PP=qf8AvuSUs!xmb4A0Aj;WmwH~+_=t<(Rch?M(xCZ1c3(m39vb5|?gqL%(I})u0ke#!w|E}^Pj`dCapNwMXK@k&OeS9&?WZ%N3f%7;)&cwl>$n1f#LUYDhElI|8&KkyNGqG<HFrFb$x+~1{kmjHOa_Dey-*d6eh$OCCLbRnjr-d9Nq@c}IAXM2jrGOY%RcT%oAOP#7p5mHsV`bx*F|saL*n=3T$swN$OsraghHr1Sfs6Cf+_wZ_nl>B0PnXZ*=!ssT(xa8Bm4>SV@E^ol{j<7-nyR22MG2}%MHJQ#q5!;KO3UW;MYKekzra~mlcF^4uZ$?*V7zymwPrf;ypVX;`Gcc4IPv^=<hOjCi@_0(NrJSe!tNOetP{-@d**9WGvP9YU{(@r+zZ_r=ndieadxg6q<Eu-<Z95GSXjj(6Q4=g5wVKhv4$A9|EX>SEA@FsRd+oi<vj+aznTlh66^_?GMQru37RcD&ztK;4T4jnV6{o(dExO>ZI*v@)5YQN8%jJg>PTl}8oEWWMr&4?EUiH<rC*p=3NjQwXM>ioipO4A!src(8vOl~y!}m)<M!9ibXE|5dr+>9N;>qJgOzak=bcB*M5}a0FOf^E(W)HJ#EL}^=eW<zn_odFBQBvoIrh3rXN-e3oFL*@5RMH~&iG#za&(!l=|**eq@<zkvd8d26j!Bp?wAW1iWQ5pW2{xSlZjHz?rfknxNz(AgBf$$00l{_bcm7j@AJ%D!^L4q1G6$R*3KyO@i}0_sEe5x`7ye14?;HL@c!c8+;<IlG!_@|FqSc0E^}VG)^O`CCimywC2>MI$q;w<m`ITur?R2b<_B`l4$WjS59Y4h(!N9RLVC=zAg@r#(&pedYa0r)p$wj+i9=)n!AIhgaIVcT-Lr3ivs9yLl#~trQW&(J6x^d3w!BrB0%CfH7lwlNXM#t03kuR53hoFm$=S1@y5Rzz0lr{>^=)8%<@=ouRn`AcoF69*4k3bN)P*OQZRuK-6iw5D_UDdkenZ;Q{@s>}m3U|ud!GjwV`{F0$z~Qy!%Su2u>tO?hH^8g`fj!<n<34LDv@4W#_$)zs_wVVF!Y+d86@~p()D&6`SrZ2alR%BV6$~c#X$>1dvrCc67#xbYHT$?Xm!L!4%%QQ7<|p$0@l9gt3ChKueWmL_hg^BP9`kMus<v4?p%xjlJ7ZWU7NX<NayQ0hh>Im)HF%0(>i(q_7{YENJHEFll8s47#I;FMv=(UHc#h#^NFetthBFXzwC4)adc;H1}Zj1Rl|+GI*Dk8+!jJj*#nluU2_v4h;EZJiilQm|F8(!(tf+I!A%D!Lg_9@9MVFP*@=at&Oc%G<T-XxBuL_Zkau}%FG4XY(zCH06OnH4(RV^7bZq@f*7B_HHhcX7mP{m1ylyKj3EI6iPY8O6neB2AMwDQ>i&{oF>)EoA`)QiJjImDam9X{`B@ImaZR(lt@d`+B3|z1SICtA@M=lnP{&@yl{n9CJwa97Et##6{CKef*0%6PJ*HV80UP(CldhjaVWldplfbiBEtZ<Tz)Cx5JyyIWSceZx*CP(e_ZbQ~?5avPHvD;xl=ZJeZBl)y;^QuP0)-lb|>zN3S-p+f3Y#a%v&nif!dIMVv2~zqt_dzni$WM2B8WQ1rp@Dp4dkS*r)#=BD*QKa1D%U?9XPgkxpN<yzJ{Y;O=4t>7wnFM+dRQQ)Tjk@BLhXJ)m9TS(!c$K4qqw^r927J7b<jK?;TT2P-yxa{fmWa{8e1+hsGVmkMa4+njnfLwraD9&aVzg8eiVFIF5ZM$e~JmSYCs|ZXrpSd{ZL==dKFFft+g}U_P$&_|7hx~aXt$7lUn_&yibCGUVrDnPaoKwDiv2fVjfM-wb*%#iyXidU>ulKs&KMQ=a<!8CYVRUAMKERA2`R%8ls!UlPqMo65)o9v4u>~v=4&*M?$`OJOG_+1nE&r_sg8oSRpVMQ>V`Hd2X>=b(%F$*|a|2XNR){bw)8KwbTY?Y<KooJ})G?HP}svG%KRj4+%HFv)e)ahPQ)1S}vPzP0HeW^H50ld}h^nXOpRhOVxi$cXU&cU7REfPlSQXKGv8=Y?#<3WENJYmtsV3ngSk3R@M!@{hpd23UkOz5EmM=CCJe>dx^(T7ye*uc4%tN+D0~(W<-;hWBvZGz>+#BmBDuSxuzX~f>Alxb1;d)m3l15!DrxS^lnc4yIo})V}_f6u6EIX%L*Av7l2<nCg?ue9BT_+VO&9O)<PtBnzeI{XmzGkn^Xi6=|*$$j+QY|Yfd1pv=5r1M^daDZd*_YAFMA9C+QFtb<|)Jh*EsZluS?^%K&jlDX*N@Os}$eo88L4v7jnUB-ZPCvS`{AOK<Sy9R~A5o9o3v<$;DznLjo|`RRA5a-cfBs%AEW@86&vlW$o&J-7vk41J;V2Tk%5AB$;=pB_+!@bx%sfF{QeMd^rS348X!66#eSn86cif^X2QqB%y)yPIlHc;d(XWBZBF=_?t1W_a_NragB-8dxv*@ZY#|TWRkZGus{j(!@bp6zAr=CfoN}p&!TRY)Wv%&FiK0+*IYBBsM_vL<}zdp!*0%g-es*o#{z%f>Cyu+DFlkoBw3}$co<y<r*M>xpDF)FklA3mnH|03l=+$w0e1x9mZclE5X`<&FPXkwZ9dac|plbLO+#cRl+L5h+r-7wO3R|h(z6S9ZT<o&*4At8|rsf=lovCHa1AumAsOjSXyk<`gbN4#NYDd0xkNt6?O@eH*V+_C^BR;nzA7+bt`)VGC!lZ(HY>0??)QbZ)x)hl;@v7+&aR^nXes9kTuF$2ORS@9(4qDwow7{A_K1}nIE3>G_a&#b>@VKp$&xG<h)1s41I9SudH10B*RSTu~V=-UhO-1$~&e>>M<R4JElKkR0r>}-re`+iRx;cyQSCP#zBH7jOa7FN`sGMa`1jyc-8y7Ncr85V<U~in+7s&U9Buh%LWcY>ifEd!8xfM34{*^z_hW*oz5`0HIx-O@*L9s*x7_c93n)|zh~QmHnFt$BCq_%@~hg-YWwL%T<7Lvwh19Te^Q5AvIlPXVH7d0tsyYpg%;$klg|jt6SKUE@2awcs7Sw=Qab_~kFQN8va^v2AkoH2&@G1?TZA|0NYv&R;<KA>&`izEcf}jDyIs;H9kscddN2hnv{r68dFh{pMe>t%z~g5BYL@3o-v-d2yAWly1cV`emhsxAJvG10U|G`=aB2EY`R?o=(XuP22lM}5v3~dOLQp_q3c~-8)DW%E^B~7X?S(r_eo_Sr^MZeyK;|T~@>{xuGUfeO;Ho}ScepnLXz)M9FnQ?~>~j}Z61J$^<>Fva^V+LmC^3jSxh?v!B6TGLE*=oyga2YC=tzJM=Yj2hyo`MX3xo!&oP<YX&w&&|ZS=E~EHxZmw1TD*X&tGFudH6?vJ)F<#~hhfv@JsO$jey)#WZ-YYb|!PgIxu%F>Pp!@G%Jrms2ciUmP!C8VhOe%Cvw%7U3?>P|?a6B}lZ`zQzwaj_~jtIWDbHNs}!%CR<GfFWZdQ#~o$nxfVYg6yclu4GYk^i1*$(vnF~d%2w-Ue?Frf$i+v2$Zbc_!cdWjhru2(9`07w!8UXAr6zchT~4-}77G=)&}nLAs1n2$%Xr#RF<L@#AO!z`1V)4@Z=TUXof@qO!!-g{ZCIIctlI|}OqkDMnm0Cljov&Q2N4}3&?rM3#93z~&4fjI5>;tZ&JVqel+{RzeP_H!s4+lb9HZNxq*N~wPy4HK7F|&G(CxM(1a`Oh!P&NL9=Tv(&-boDR1do-7FVaqAdjlNPDodXVJr39igr{EFV7J>EvBLLafja+1A$X91Z)zWzJp{;qFCYrjA|ahP*=FUtTy_-_(Nn)>Do9wp@>Z!YXWa_?y6UamNWdy@sFO?2Ur%4_vZP;l+CXmZmoH;!J@gzwFB3MdWbmymPGw$ka&1^L(>=|Y>j}Ji_LdXO!kX>guFWXsMbK*3R^VMfw<O}M*6?QCql*a{qo6mhg!-;aKVQz?^*2CRr?J#&oBI!B{4YrCBXvnTBwha@=10XavhZ3XAqWyvDR^TQp{%ZP2#9}e=sQ6bvOg2faz^~DetHq@=CeD08qULL?Q+=V(ZzCG}CH^lR$2WQ=megdNA=leJ~LUfGO~076~eqBTxzKX0tKR!A#8xHz$BIkU_T>Ar>j3&Nh@-(~Qu`#RU(M7OK<WRh#8v3GG>73m@NPP@^bgL`wiF-eN%|?6%=8jQfz=RDFa30gbp-x8~YGJVz3=4myx8zUBt>d^IN{_^6Q9bX_}yUy@Hn^GhC~qF1qi_1(8rV2mM(->1QVn+L1e4fq+GW$qJr89zi*TAsbIYPE{ibgS3o<pl>>`g?#3{AFQWxj)Ip-Z%@g42oab>wcYXDy95)n$mI_G}+VXmh6qu?f?_tP*CqO)UFOYuXucf{Wf}_{6XX@;$^}XqtYK~hWU<h{9|(CEP>U5AGx+%gXI^VdxR^(pq0(Am`MEkU_b&F0?cR^r{+XU`~=k?=0*di`a?#%#UP{F5jv0exlQ0-P)!kGPaLmDBv790=d(br=n<+C{D?yEE;)}M?YO{Zyk8L3(x7n_$&%?LlrWu84zP7I=(g&Lc`Anp$gx$MTfRS1$zs*nO_>-ppqS?R0>FF+CMNuIr#gd(Kh~Rq3fI|7D^deOwRi51r7FB|g49U`EBb1e-v6jcte0Df<WF<bDXX(Vua!a=_dg3%lO=0WQnoe_n(smdd?ru~>yR;Sn;fsb{kma|T6k;7dIgMUj@CZHwM}r^$@#EVSG%9CVRa@GG2PV$mMhRrl4F9#k1;|)t`ub>fnNNOoan@;UaxGYoZxk!PUv<=cga)4k1@|dV+?`S#{?n7ZxJ{~Z|DgxDX@kr^GqS26QQ2Ago0S~=xnW|`PPT&ls4TcKM6>&f)Y_!J_x$!D=NgaJiI3;>Qx>_x*R8?%2y5CKyD!uuoFXdv{X8{bUl}3H=5cFgccyj!_a#Ky-KRowTPC(7!Ayl$4!`GQvHk_+O%01_S7&t)N2-Pbw+E!qk@3G#VjS2uBoPM;Ud~H!$@b9WJY4d1kx~d;H-yQG})^`AiyyQWuO&V7V1)dCXXYeq$CP!NWo7DS}4L~-g1dC**Z_S9h`1;Exv#wf3m_V3gQ^D8q;TixE{K}5{93>0;2D@<Uru2tHpywU8aLTU|(*onR;c>PMTgWzU(l8E(@Ap%n#**VMF9#OOz-`5cmi^C&efzT6pEjC~e;9N^-JvRiMZyGP9FFP#377m4^aCwBNeiIwx3k$d+Zc(}~ySUa7okRy#S82D;AC;bBOyZO7UI-n24Q|Fzyv!hT&P=SY^gAr=NO^AYsgn|AMSD8Q*miyWe^MG22`y)8xDqv`w~jzNp)mP$|y2&$`qm}xk2CDRjE!l;TJnw=P`41?A>=!X%w$ZlFX>^@+v3dy)09soPm*?!~!9{#t9sep&rhBFP|8*5Ym8`-G;5=0F+6<(^Cj@$>aoP-Be-W1X7{=}YAK1)6o8F%e2g<3bTI%t$1PW$o|pdQi5n*}?Rz{2X>N?KY(8CuF<LrJxNQq`))O26wld{W)UssfeXdQxe30q|T3B23(aNi1m2`pI3a6-Fvr1<XwRJ7wT`Vpk9<=K?{dFRjmCxm|vrx`M#jx$b&;YnxBwig8IZA0f^G`CJ^*a^(iKMViPk&y8GxuO!AiJ4x2LQ&SE+tHDPoHg>w&G1Df6p~JhHK)nz%Vm5HY0IkzXlGkHy@e7@=wlS;sO1O=U7+1xfm~opz4bmPTi&Yf2dAMpu5E_-l6zpmjy3yS-7hyuUKX|Jxl?r~Zk5H6l9ICvR;e%#nz%z{w^LKw3&;fZKAGJ4q*u4+@KFA;>x}q|NXA+j%We%QvP~Mt4S4vEByS)hGwlzeN=$GhUDQ?lyML4ks%!QqF=%Pu<*N~^E0#H$;ktGu0c@<zR3R?>oLs3g_+3qjfsg8V-G#9jd82MJkzM;BIL66(0dy5vMYh|ENjuYsEAe0Jq2R@xg%})z&1%<Ad?^miisXYTXnmbtA<HWNn&;B^@?%%Tq3)5%#&%4FKK}Sza;ozC?z$?y+gg3jRCN1q!3NSGE)TEevg24}>yJuZc8w_(H>F*-d<Inv(@ZsF0>2Cn}Vd}W<$KxgK5p_EG$NJrOKArue(CV(Wajw(t+(FNZ+|Zv0!4!BtVNp*hyV{r2$wX<eaM2x82O?y$d`<CN#wM(Q8sKE3QSFxu=eo20kJloCN!I}rxw4m2Rlr0erSZ3d58$iP_V9w}>oXy?>$zh@TyP62vWSyV<RP#^Fg%4`BX!|-NV$)*J#qT==-n_9uw(Q<RyOV-V*o!eVV>x~JZNM^@c(rQ6OGx4W1vIdf)jbF1;k=%Jo_svBwY(#G9s=j!+W=0b0UMevlP-?B@4qKmv=(pDQqfrpW?@_0RW?|Eq?5C+ZkX0I#v`KCk~YCDJ)=b^Jp#U(ffvBy^xNC!%h`%056eXnld<{wMrsFIkj8-utac){NpDX&@nVOE3`yVHhKFw%q?=Py2KqU@E1s+P8NH49oiS4YwZD@$M?M@N|z^#U<=TG{ED!-t7)u4Luvo8rLryV+B!t+==WCpFt!p*W6H1+n}jO&rXMrzrgIHGc;X;WWlHns#oCp7R11jm_ej&wn2Z={3J}*D4Wt_**Q=r{TVv}Cb((|}K#68!zxXNV9#$-ix9~ilSD2l+8Hdka!`^(xHeM2HLxgYcp__jSE@(ewb5RZ&9mAar36_G7Skse$$aYhe!e?n%Yqw?+@zk$0Hf)zWFzvtb2&bQqZuf^Vs&_)<zXPKRTr%j_U@Ab0-#-GQAh~aK?Z!0aw{VWLkNGzP5C#5r`&=CC6yU|{z~aiycRN*%!_4amYmB9LdjZx&TMwW~B-5$Hq0O&70|rW1trr-fo$3qW!q$PadZKYY^(c8?aeW*?&ItcYf5`l{olDt@Uw^w*l)Bc!`RZ`li-A+-qXl`6`)O|fq}?Wbd`*`x2uPm_DS~rYR2vQ%%n0lKOicg9k_7y|6_n#nP|`M-fV(;u;YQ*OL=ME(C&t>0R0;~m#xT6`b&|lS{#2>w6mM;#pWf<!Wbzk~7Gf1F3XgFAfX5>f(DLQ?5;~2!d3GP~uu?3_s!h46Az1S~1Jljv1fgfB8o$<X%AZb+`|0#-GivZ0a`jXWHLt2B=7C-br8$j3Ic?wJt~C;qMsNS?JZCVdiNiByk!pezP=J4F%JF%+N1$|Il^U&v>KI^AE!G2*-Yk@~{)}Z7Y1CqXSw)jtc|oF?;F=*D^zjo2`rc6Iq%(hXI{lbe?rVpon<(<wi1@x(yR-XQOdkdi1Jf3OiWpaVzn46i4f_+SOfTctpan<aT-JBtBj!`R>`KJt>shyS9(P!&sFauZDqN}4mC*LgM0k9>ri}Oilo%qXND%F$Ch@5=I)_7=Fh4Y&QN-KS0GgBiNlzRG<YC@Bh*L;2+L4A``}TWc#@S(s*&i7PDi?izXuT7|pHOX^lgI&zSFk*6XsKonq@;yh3^FNpK`~|+bnx;tbW#~#RHZx0uE>ucT0&!)vi}@ugd_FPl9URAXO`<yM;-~xDDavEDj!vq1PO#rMeoO=e06@O-A!TGR09Ri-u+K;Xrrk%Nb7aQ^kfoRiS5d`C)zP+5Qb94Soz_mCL%|A;AL%~f*~W#?Ici|LHzav%zQzfp_>Z<+$P<wbGpMqqx^-=3_q$bIn3XSDk!g0&>U~Y!$VA9ot}X?mF=p-9)cwTNP4kC8}IHia&U?mhKNv7RH(;-rtzGaPmrYh15QH!DU4rG&U1xeUPK;9h>?^DdCjwxE)RCsZy^37<*2|Uh8J)$nkZfy9Ik`P7N_)ITIQkT{6h`%(XmO?VjQW!naV;rQkrq*Bzr2@wBm1|^6+z?ARK^EJz;<$I;OABR4Q4%OdC?Jr?fHB+M=7y(xhj?%qT7wE+d2;s1*Af@6#iYG>-+$gb~Kb?i6=!2$8UmAY2|kP&|MKz+w>F3h5$Hh!^XDWonB_OnHYAQD^-4Z|6tda3IGMpioaz6Ea<YXTD7|JjZZ&ksyNzyzq`~*rS%)>gP2b<P6vDqcSafzMcjhvqwOmzvTkFfu$1x`@V%^EmKwMp1{JL086ULp#NOJG~slUF(H;|;h)r5gPjxbpX~SV=V=M|qpz4cslCoNB_yxcMC`E9G_UL!w2UtO=~5-g`gS2BQMJuX4}55Ls=y-S!zi{8b|cj}TOQ0c0Q-~?zjc1hy85xP`L{s9!_DG!@Q!032oe)ULrpr&I&_SrQoxJM|1)nyme%sQNstaNuB!?_h#u^8oD)%+Wyw^L0TpR!dkl-$e+3yS%`D*?g){YzDP+(AX&QpOm`jYwoXrcyzU)N>E%G6-LZA@WF^rkh?bS<QS7GZ#gkl=#|KXm*iR)0MJox0$jpM-SK6JGV^wTaKU2UF4H>0O{s-i4Kt7@sH(F+aKKU*ra-TznUzjOgNPz<5FO_OEJGIL&LumA}a5N->6My~t#E%=gp&rs()?c;*?Z^xV$Eg9W>nLOAPHx`IJFYa*<Q3!AL>A<)fI_M2C3ad`Qo1fJNCi~OoPJ)7O9BKvky%vCM$T7?Jh@rXJO84com0$WZ?IvB@aWzKFRa+iYwQG<bZ^m9DB6BGnU8RcZ(QCFc|K8#?Et)-z359Kp&E3-(j3hZY$w*?#H466QMuX_5;W<|`%7zn2{NZ&e_c0%Z`laS<NQJv`^pId37}@vKzFa8oT!t<ep8ht5$FPg-PBidHRI{wtpuI-sJ1PVxrcgbywB><bVjjW_MM6_ckz5^Uh)u_w>kUL&`s*{TK1?XDemo#rf!l-_EK{Cq5iruB0Ew3h-mD+dzKtM^q+ikj_|kkX7>7NW`a`e=1zb(Z|0il?5ZIv3eQKMB!f8^2qQgPd84F1<EQ9Jex%qy2t`%tr5VB;d%(ozP!5K&445zY&wAFUd4R|A@x2<)o%U($nfZi1DaM@T5lY_XKMH4ZMwp=SX9Lx27%$L~DkWw-DyAujhTN1mqfjOD-Z{h=N+R|$B4m}uJTa*heEiCQah{#Co7|gj;t<PA*XKL|+g6`PLWzLd$W|C;tOo>fyC@$F6H#zW<u}JQ7^6s^msV*ohD0g&v3*bPtdok>N>*JXFA<r6QKwv^Gu=Zf9xdl=d3H_jhFgbms)kXow-Oq%k4mJdJ?gHRd0?|nYPGc#l9KeXU&*!#)3Gr-MS}F%w!5lXD{XWV>^QzUZL2zZe7evIsaJ`)PHd*GmkVFgx!qSwnj6>V{4F7>7f?MsJ2lWVJa+<#HSCZLYBNot_&nwvQzO{ENzqmbM;OJ?sue@VlqI46*(i2$5P+DKi<F2Vt`m=$Hu=Nn%WP8@3sp&MYTKnX-Jm4E^__Mu1%*W38MfphJBhIZvgA8~y*;1nKiAPq?82;M_myf3)h1@6oZ#N@pn4JLD0A18i&bC0v1C9Dof%%Jd)1)XM^OQ+ucae~jS<wyS>lP4L)vz1vD5r5KnJ`~k%<ONS+)J+cJ~;w2e~ACa+bM2FDU2s720!c_8#5k0a(6C8mZKTMN7!?$E(^~%Xs8bm4*3u`abam2_gmm~&B)^88%PPd6=3lLw}5V5_R4B<fXA!nO3sTJ_by76v%rEQ7^4XJw6TeJH-(h?<&Zl(EdVt`ut!z{<~!}8glrurfPfB<KUpUf&pKn+R=(y8vC7}ZqQF`F?qUf8%lL4;MZ+;<iWJT(I8m>26<ubha>+Kc8Z1<oCCZ1~SZFg`rBxLT?_x75e96NIKm*C4r|Te2<4u6Rw?1El-nCZiS#<N++ZD4?x?J1E!++P50mkufZe7hmC<bUerFjEVo-Wrq#2h{>#G7k}Genx5mM{DRs<AIb=zle9b{V{Us3FWMf%8~4<`d*-nWdKZO(G~q0wl=tNLD0_7lg9j2MDti<EXF#g-(UoO1;=RO$wGnW;!M$hco&L23=x11Yp=S&h)XMO(=`r!-*M5Lmoli#cC9Z@Gw|4;e{}i*Rg~TT<zxvK+psdK|Xc7=?+vQ6eGQx6#b7iCCF2xs7E%O%R;B<f*IkutZpw5L0obl_z=A_Kpdf&JW)|)$cwt;4;``lBiwb~B)8|C31xh+Ob|uDy8L|~9hlM&)Rr+wvCDwb0oU~Av#`KOL@mr(ziP$x!-O5a#w)GeGXY$;ypoMJ(`TRQIJ3{UtkyIJ%IJ|BBUiOwlfGM@CCSp7yzZ$DX)M{Z^mj0S@S2bc&I`oPtrpIfXDPaUl%zMbbO%9+ZQ~EdVLeT8BUaY&u_F!Oq9-6U;s=?5*-Ro>axf&%B=h`_w@U_WF*}a_jWNcU7>^aTLr~cKU=PI#!r{VDdrlMq5Vf-MS-Q39(nq<jzpGDVJRHsn5Y4~F91?zt^5cc`RxOZ?6U0?4*bJ~I!RFVZd2{Bey0fn*dFyyh{9Im83`8LlI3U_#XhddVsw>DW{;mJc#BZy}W%sur<5M(%HbHEal_wjJOj3`L3+4F0fPBcn8*;+B4zUT)EGP&qI5x1YutwZ5Po*~RJDOpWu0GyeqXH636|p`7oZYP!kOiwDW!GJ47?5rDI0*o3VH^a`nG>sGIMwTG^9R&kJhJ$SJ)@Ce;qn_{eYW!2><Cv@#=fE(;hqJ|pv^xLyGe1^nU;a42&Eg+#t<Ebq$<R6{(bl1oF><iRPY<McNJt+rbp0JGk_eU*wAxh;0%;gOxR}^%5XqqZGN*>tCDLfy-9u1?k}4iHkD#(49O5&D7YtHe*mE0k;u(J*;s8s%79vV4=xU~4oVCdr`_zPX~K%-c`=NNU2H8=&iun~Qyc*tqS7>VW*?c}u06P~`9f}IGxEhk$jXH}pyttq$t8xY`gW3EYq)7Ku5um4m4^tnAj|Ot!`V=%^c<|dNt6@<P?vWJ!XkPrv(rBy>Z`uYF456P%o2vX3A@jx<CN`T<)M1$kpoA^4)zd~EBl=ojxz;jZ1$LOp>i#{8!$j-!IoNpja#Ka6?Q84CkT6-RF`cbjdp_n(68<&md>*Afc#F%@RAPh@n%|tBzLy*uh&LL$7UWz+B$X~ek>oF$voU<9yWaXK$0@+PhmTVD=1co3f8^`tDIML&0;Xh@a%Emz4v56q$8&bSEEUUEz0SVUFgT{Y%)m=b9@IR5KgieUr9p8vs@@J>mw~kZY%bgWJAD@Wf}eDn1v!;H`e(zmqq(HIs70?15k4p*f(#h(XQUr8yJfsY#?Bpd8-wCh>-AAlCwCT%X?H3N1j?^Kn2L(aq4}Et#c9{Lm=1kR5fYu`u*V`EV#7>8cb|KL7dK@5Uz?6z#eEopR=P(ODkN$g-3g3nxjac{FS<4!lOTB=(p*D6^Fh|phUVYrfz4H(1ZyK<4XjWd5xA)+{RR*;iyM6f(PW+&$`#UpWko1#j4>XfaNW?1~<fik0a=^cDVC55YRV88iK=>3zUaHkF|#56Y^&ko{iB<^3`2Qt4_2G^O}$+7h)dW;%Wfzz`=9SC&=*N_(GwXUUEkbo4BskurFN-G<j%8#V21iqo5>1x!d7RwTAlG5va#Y$qZPcqYMin=8ELQyiusk!8a-5szU;$-rOWAHKR6NHR;Q-S_Ec|^UU`C&W;(#R`haP@&6>NNUZq09jr16HDHae!<A3sK3_A)=)re4eMLq2s3c54kfcW1lkFOahb5=b-#hV-XBeE9aKB3)0mbD#N9thRjC8L&7ihNt7@9OBWFQckbdw^|??WhhY?O4ef~HuOz(6HggspbgRjs27b985cH@IsT00}$1+&syG-wRD7KLN&Wnl$j*=Gef_gUx8_xl{uza_yQ?fFu=c=aPj|CkZ8#WoT|a>b<3uQp%*rwzQvCU<Mu&7aEWNjR1xK2qjGlLH6WlN@;SMUVNzwLWt=+zfO==Y)q`-IEvl;6DoDc_oCXTH0$d+H-6RM`KkROAN^zMq14WdZ;}vgCsX?2XY-d06AS)qF6GlW5q@%QmVS%fLXqh<&N`Vc&Ryh0CYY!ZSAT8q>&j=B>R>9LQ<B?!eOHM=u1e8d*3B6mcOjN2(dFB;QoRHfEXTOkx~q5n_hwP4Zdl*Uarj~{X-%J0XRo%edp1;>mwMH)=l>!wn4lmL00&Mc_!BHJv|xd60j@rkcR@3;L+Z${BfFbozmB#W8NYEVXUm5yie>n7Xzf1P4X1o&W%t=;{=zhAWNPIq|L_Gua+o`9UXf^aEw&*pqt2H4arYWY|K@R=VQj#Z0=J5}?)p{Z%-#Q6pPRvU1@`nO_P;lqX|48FdX{<T`%-H|7UAoOjFeexTCGcjsb>4_&t=jqug=_t%fp1;hb`eyor6R4;cWHSXt*0g>-8|E`_`6*&^8)>e-006bGCh#CLtkuE5_&Rd;3)A{m<!ke6L92@$@<)Td!6grLEt4uRH;+R>g;7us#?T9!wO%4u`lj1YB90R~Pr<pa5J22uy(C3234~E50`L*Zex-y<Kp%T2Iwi6rish8x9d18{Vy4{{P$kepTQ0F9;Zh9#Vl#boD090}>rT3nx%72_XO`#g+o1!BQKNl<K_gU!v~o*O=ZE(|5w%=T(VQWWB3zO?BQM*7lCn#>S5fsI+@#HG%?jAOH*u2gPKPxnMrp0tRv52h>0b6`3Z<%^_Dz%W%d}Ffc#>FaUrAAOMbCV6*y;CEPr-;QzqbJroraO2_aBv4i;<1~RAg@$(Ae?0PUk#+Ow>yblpkI-#Fb))`#kep<C@8wYtI0>X9*o5Jb7+}kWzw1kTgDaYSw{^Ay|#wTf!G(sOlnq&e^#o|{-b^-+#&7zNmiN_3T4Di$Eyn#vwdKT0-VyXy2WvV%<2E<QuiG;B2I<P6e8GO&7-)EuLj#&eHc!4C%k(YFPBgWAUh8NO4P1PID$L1a<<jD0RA~eJAYe@mm6oESew~ou3Skv&l;9ppiS;z|Ec@OS!Bt)K@*e2JLTOv2#WtIDo-#dE}L~hl7q$0Eobc^kfvY#0!2->2sa4`>s%NA^I8jjyEyD=gZ?TM;6@-y9cD-R4eEU_O9a~;TSF!D>l?%(0{#D17%J%Txz7JusV!3RWD=U&Bd&eVAhC9}z890mbEkUAom|8NE3q$H3HjMRD8lqi6lMH(%R!def9%GRQs_kOfsI;5wg2Jdx!_N@Kji7!hTlrRgx_wLjb0O(uHI8pZx!T||64!nC>517DSKKk6ZyV<^S=;~Pylffmy0Cp$!?<3`$@C{_>wl)t3Yk7|mH0(Ac;Z1k$7J^W)3-WWO95ZBWhdTu)MRq(Y5IITBF_&Jzo0@lC(F3kggj`iV(N$3(!k6a7$|5?3HRjCus$IJI`}t6We0gL)Cw?J>I93sc4tp7Rp)I%saHSKJBpBYqsFAL)X(nG9pzgp8=XXSDE1VcJu<_<ctmeFHFhzWvO696o8%UemF*6pt(kRq2Ih(MuHPv8TG9C;&iJxZEzVQ@_)~=ZMp7~p>s-b`|mqdnvP=A@T!@yFc;$7N?F#<G30f$4Irf}C<EE1E2C4J#iWzF0Y6dB1}*D42FF|P#HN(rn2q;lnwx>cU0I)%gd{L4`fJp`t?!pe{^i`4MmP}}~R4l1mNS)b{uJ?sjUND#|}d<uI3gR;Psttv_+R7%4~0#9@wveA?ZM4Au=;QD|(uY}C>1wh+H-br#vNPx><K7|&nV2$VIHOZp}T6{Ge?4i&_8j_hMk2KI<%e~D?Y7W(7P7Wh!mctD4mqU=P)TO!dJvB!=JklunTdW*L#VDI4q{7hRGk(Sbqd+%(y~nAQOzOD;0!qjI+9ZsgLdEZs7CYJ*?vbK4fSN$GRyM?{5ViHnLalnMm&pqCURL2wTU91PLQ*5IY;UW^gsZ$5_RuaX1qYba4?v}MXA<u2B_sL=CGt6|0F0z5n;w9znm)sH9K$X-@!3n0d=11BZEWi`3UKu$J06!sAZ|Z9d4HTXc*Tu)>t(|GjdrOVIL%Kl8>SYoTMY3x^A#qW(v_i?vRHDO?#vXciTe=?ksOfW0K93_WgOj|rP4(>*|<%-HqOPwOI0Q3naPA{dp`LQ=`!t1^-X1SbH(ULESeFx#RP|Jo!mqn;4;`{cQeLX$TZ>2DZ_aNC)e2fs@TgvX{^URmNC-pYhj0t?Z*R4g%RaVIX(Fp%1tsJA-e9ckB3RVlU)>X3Rnx^IFmYm(<TkS;FJ#1`ZmWgfR2`oEG6VtipRAqa@NqU)t5V32^s4$)Hr#B@uY(RoL-+GHa~F9>uJx3;l;xk*bEWG^?7Xjt`H&&F_w7>Q+i7Hcxh|dfX+1E1g(x_{P$u4+Z!IpljehfuE<(9?jn^puH%Y7J8qpf;kah8evE7Kdy#{DtnU@O7UJ#c=hVI=d3nrvL_;s%H$^)ld4J^<G8=?wcH#ujYSH6xYaO(R<d)xy{n@cD1#Pn{^r(Qq7JHlOsHz>8^-eSk6raF_GQ5b1(&NLLO$hHMTD@zh9Nml3{%G1b_e0~z_^KFR1yMA#$Cky|O?aTDdO<|z?#N<le8JK9-FR{PnxmaymTBM1Ow8kX`#C_z%1Nl)-@RpZFOFe$aiG{?As`IPKp;P@^DTo*VWuwEeguU@@gbaIXwx5Wx~@NRN{cn+ss136`Uy+zKEd`{4aDd0w<$i4)2NrLG5H<}anHTQutH#C#BVrgx8}UFTEMPq%9QpYvaz+x^k8^wov|HYsgcaZp6R<x_L`9k>Epma=poevc)l<6W+Jbs{%Gif5OJc>ruI?D^Ns<KFGn!aRF=g~Em}^al8n6b2om5<r3yLZ1lVJ-kty)Cl-||m1*U3%OWmr+j|GL*)}MAWMY#xcOb$(*vS?J78?EU~=XyHQAE6YcW`3r?%N0WTi(<AcA4PDG54yGn$X>lo_(KM0*x5*&Mhth^lSc=Z+A?#BLgtUbNs2r5JThKs!!TA*@`6`#tqr5JR2871XH%>eJ{W0x4W=(@^dBM5(CVdJgQ0zEg4{0Qvw@o*GybdH)Y}xvt;FvdF+u*oWw4djefoG%VjC3fd9Z?Z!MCZxv+l!pGtXn-_`Za7g$+1CAl&MFvSUi!?jYHBm@Y^*HH9knS=o<SgL$tElbANPS0rKiqtvr-FzYPLu%rEt7-flGw?ZyjdhIck=0C3%eN|^)a*Ijwnj7&(+p$H7aB)*hOcOR+DpuB{W9&XcGY?aNd7JHXv-&vHC*UeGpSx&rOEWiP(A~?AsW;$oYa;~o5=IlgPLf<eJnBA?pno?^A_#{?U3|0(@432*P)dE4&anbThOP@_JgdU!B8?WF4oAlRfqGAO*f5b;C-fFsyDk9UNfU(JCDc|fdi*Fp@*tD59!^4Q4wKAGk|W_VkV7e3YT}mxC)zf*JrYr@tdGcK{(GT>+*Xor&V4?lBM-qM5XUNYu!xJT0EM)w=#T$L0~03{pzs~mf#d1LHG~Y;ldzjXGam6N>F}<#C5ma=804%7cLdq$j6~Gc%bld4mH7srKwxRM-fgHG7S-kCmro5`a8a@BYc<O_ah2hFt^v}At`18(X)o;3p{gw;RU)Mf`r^pSL41;izMoeAAKI3YDLS3JXX(Wspsoqm<76CnlGI)Tx~fvCyy(Y9hOl#cvOxYy4;pFT$3CN4^v_yhzVNtl-4YVgFA7=x9vBn!@3na*Ii9kJfG!g<AUAOrEE#vqj<g#D55a2ZFPiTLZl;FGUWAQLS03!P)Z&(szIb0u8m?vY=uS)+Ub{U43f~$dvMx9Zf7%L|#hSt%+mFDGx=XclBPV)C@gmJ9y9pc<ep8CZF!Aeigjuh{06h~DuS|?QA26;rV84pdsdCObK7t8`H#LO7Zi)3_=SANP!l)rv+yR1_pz76@6{ZOqF+h$bV_}XH_4TaMx(uZj%W95d;64UHgzvl3%qgAI%nVxEoy8+D_}<GniY-l$dDb;@L^&;6cpD$D-pw{y#)|!gvK3RKz+1q{j+erPzPb(21N+(R@*QH+^8+}u4puuQ62Z{FhqeruCzvbqOHkhB+Uv@FBsb7m`D=9(1yhP;6{uero4A|5*ZC+viy`ySg#8vG8L*iRib5L>QV+XnRZ+{bOz+>dgxK+yPS}r;Nm9j~@g<}>mE8Io&tkvYNrr;zO#ukhz=a!r;e4n4_djMjc=Xs0DG5lqea6WaMQ%S3fl{J~HvqTbJC-H9BVeB;;pCN*I<M>%s{WFS`gkBiJwl}$MCN6t?cARFR+5X=Kzbx2&STZ>b@3ZZr}VtJcA2^*gX0w6Mz}~}Bd%JFp7buKz4uPXSA^5k)9iF-gBNm}U@9NjK>-Gyoz!Ds<u(rxY2zBMYz}DuQjswNG9w|+ky@jZi+P~2F<n@b)bcL2$QSO0fMK-6y&+l}snz7{-Vd$EKqR`))X3o03N&WPK26(A$drA#peQ8jy(n?GNKiA&6oCrO#)){;Vs`%^NyHWYY{4=+=+&$;5)$eqHC}<^&~r%Y`^%)*3tg*W3&aKz4bM{zO%g^ZIAevlYlOAJ!GeDDs{!i|Ow)YpTmrdvzN;*4LAWst6Ti`@unDq!x?;cRP<_q3SomOU4_-JbmV^inE;I7c&MdyIgfuz$5cVarxs*(vQ3ERiDj|5ao`B`eoKxZ>v3I%n`iNS-E)B2}05y|<)y@q`1s)yE>jp!`VjnLn*r@J!rqhgO&knnA;cus$%XlM;W#6fNp+?WtTzcd!ZgUNFok!bo?Wlc>DY@AK+Z3FNTQ1N$zX05@3;KrtR3c<UkSG|p3UQ;IW(v*-E_Z9XsR<^cDDp5YFt9VNpi{t+GX640k%y|O^zoWf=2kuZu(^QtmQZYmS}wC=sZw_62rM^Vb`JH*Ii<vbeZmY@!~|LZQpTPY0qPwA(*VB*XuntwyZ`)BBC-H_8(H|}w4pA3$5zSa@XG?QK9Oc0AoJO?>-L>Tfm$I|Lp0%_Iudo58X<&fG)|n>i_aY=@+#dK+I4`L(HJe~^$VSWiewz}$9dJdG780~AJ2G5jmQ~f{Bld+e-s6BxhCFSGN<?n>8Vj%1$cCX+_^pbzSM7_of1!dylN|tVc?fQN4E(wzLIa8Lucb1dqL`KEW?BZu2gk2Lps+trETCtPLZ)hS~cj2z3if<zFD%SvQWW-fw|5;pd-?e#62Vg10HFJGSUHZIwlUMtQ>vKwX3ST_F%wcVKmI{0*WQ4_VKS2hKu`*0kIMp#4ctF`t=rf*xEq{gHUh-eEJT=ChMX1?jLDZJRn>*@E1;E3~gXS*q2;R%x>YGS69U*KuIkeCXF1PC!7c<_*^j}(wo$%i0w;y`OeE$EFfMCoqn9CLknC6W|l$$z`C@`3tX-AoVmpCp`JLtB6DIVqj;3#j=3j+?M`@U7u|R%>ob+ORO&|9Kr=$1+>LiX9lv^B^1qR=u;{cq8VKmnxHuvV11hSI&5Gu4EA{_kKet)o4-jRjUKA*|c@%R|z*D{ev#Fhg2ihd8C*FXABgYF5#C@R5bPW_W7?^f2Npj?LC}|_M;0o%9wxttTCpX#9{=B2s{f}GqYQ%|M#l$CVyOp6s*Q{1;;qZvR$#UM|0UNljnOfp_^XxZcu)w*nLgz>ET`#nP^(lv5f(*R(?vM@V2-kkPGPufn4amAc@Fi5=GO(*h&iVyNY0caAM+f-Q#qG8W<n9#3IC<iv3P!j>Dq|xxg()0`d<QOIunw&id8H)e8PAnl!bpg<tW+nz5?|@xBnEa{J`Vk9XPRcaXii4SboIm5F+H-WeFSKfyP6D({jwL;)(T^de39eW6ruEqt4J38vK7sTlpp<3H9|>$Ic*mxsq<zntrxyP+f`mIYaUqhZLo=SN4m&6w20Ao47Hr{nzuI>+DL-}!K(Cx2|A`>geK8O9~>-?HMi<^1iE#yZ%sAQ^l_~*h>Z%sGzt~ym~oeWIyRS%_IS1C%5kEoM>#CUV+57m>`*XbM5fi2$7)W4Ek>NiKV<;`S%xE)rfhmVb9fjP(riuajYv;a9oW+euLUyUQ>vJ+fYF!BN8^W9Z>(==4g768(p%Bg$?$w+UhT-AO0uKTQor(w<w!Gnehd}GZLI<Za*^1i^3J#%TLW^n08XnwF~IsMTrw#T<jQP<gY^A=T%t?JuoGZ*m#Wc|E`R_^`(_KrixEommaMHH01B-+360Hz$+dl!uZBgSCiYUBOHy>5u0}bh+vILLuiDBI^IjEl(FzQ#Ph``tP-SAc^z}V7gg5f7Nm!jkI$#OWtvGLpSa+j=%1uK|go4YHyNZuXM;SED7Gi@QFc0E10=Y)(W&<hXSX&;G&Q5_9EAf<nVJ3TBd%kD7Yg;ZDy%}5n8T#QES&+8UyA2c`@L;9Mnpy?GN_6c2jYsJkYM@u_zu77QJRSC65hz}`vD<ZiMmPYN;Hho$eTo^MxjH%{l1xCTi%Zz@%?tqHmC7f<eQ5q}cC0t`?89KBe(==hU>{J?Okm|Cq=#+}P?oB~w<iV2djiJ|_f*WLMBg`4lA-0lh9nZF7n@Ilaw`1syusiU=>F#yTvZ5D(ScR-?1md44>FxxPc4@TLv($*l2T$<9BRHR0a>AM#@N--H1ue#4?NhO7;~Y|Y?EWgWEJH!Rs%N>Yyk#)F&;h{mI=X-V!uSB(l72GBp;KoIRlSv1+WNyy(JBPxIRW98%LWh^&$zoSkUCdH1>hcOr7@dvTp>REGcrY>MXlhVKue(hZqP9blM>RZ(L2FOHCq!hDJQK4U}i>U=D{<U_>xqcMHtt{POLh@v(Hiuz!&p33wo472<XHQgj3`-Wt!5Ft0@z!!h!s?F3B_nF^H1`vfHjGp6geuy!g~bUA9tx+UOUxpo1KYRlai59_D$d2MK+DHqFSwJ+LWOO)j2<L0@-qzA*M<CW`u^Spo&R;cMi405948Z?yrzp0xfWdx%3db*733puO-w!q;B31?^W53K3&Ke~vJEY164_iE=ZMnSkaO@x+({vn~=o`xP0DDio21sKGyYAf4XK6P_qyCMm9mJb>+bU#O<QM7C|7SZ*Z{HuQ^f~f#JU2`z<$zDV36V%4{Ttdu@K{Vqvc*w!3rs@2i2}z=ouUuLH_E$XRW{jnQ%vZ{$Q=^pdqrW8=LZsGA&a1)u!AHLrDklns1!RefrGmlu1J>Y~LbxCiOCae+Lut3Y_cyM7Q!vUSP^zQk4jemS!U+1XEs3(NQ>xBfEpA(PMYdBZs`5qcG!w*WvQhyZGyBlYY}0MzXCcR&j<1r20%*v@xxZPf{jcW7g(1vO?7xYaOu}k!F683*HHn-oK`OrRYh<^;M3LSB2}vNRfz^Yr*#ZxrTrnYQ5b^N4Ty*IHNg*B0;7)qy%Z2QDUHy#i@Td67yluByC=o%TmQln$Z|nFhGvx&vG`FFUo2+VDUzeM}JhzmJs2<%y?tL)P1oX_C6umgQz-Fr9SNl1;TrrJ$PzUu9AAUh{#NPRd8)$E+pV#-*g&8ygZN%+gk9<o@hX4i`u|w`IbXroIirS<z0S|Wc2-yoLeo{mG5}36(LmV71LI2&hB!c|Kywu*oBd5H1#(6&qZxb@QYB2&fi-^=k$`oli$JTZp4ZgLlX1Cd_jYetV=8i%@K$mNZ58Hnj0z9>_QcM<+Jq6D!ZX^^-d9>Tmnzr&+Ha>hh5p^yY75qbmLXA+OP_P%^2qcpL@o$}}Mmz~ArvB8pLuL%g30Bwrk-T+ifXcwgg#pndT;vdVYE`5{5kx@0i0@Sq#Ug+gRw58-e*El;Zh+z`<kff0X+@+Z6+Q}lK$7x7F)3akLLXk$G@rt$y#pNWo2wXey$$WRl$uRHa1}haC#kkBs8B+B4Vw=7(>bUn{(SlB@S#aHp{*UTB+#k)6GhQkDS)%xIldeWX@n7|wi#o3XVja1b#0`{(*vIvk=X}3Z(Q79#*9Gg7T5yik!G@c+IMguz_;CU4-$+#t1o|TlHKW(1frlyApfbq7%mkf4Wf2m+)dYG#w{U{u#?BMgvDH@v&7PzE;79EsSzQhK^DsQ9T!o7qKC45?x{7~B(hSMnPAs}qO=*ZK`6wbFVU&2k-2MNtU!`)9sv%7#Z3-lj^lYkG@ru$9Z51gU$2&v_9k^Uw)-G9bO9%7Vm9LAI*#_x(`|ei@&#espE7=scS1V#IBZhJ!jUBrv-gpMD4AwTGDsVzDTS@c2mE!idllCy4SIN8NC@5+&EEyjxxx&%@!7-qadv+5GE$LEDC3#~)Gt&(!QVG)xW+`EP9l3S3uhCj$oXngbC0L%wTuAaWvBVeKB<0&6(ga3hDv+g#sS;rx;9BN^|Hdi^l@3gLz<n)%3mFjC5KGQgkQ%Jr*vH`=wn8t5=f}E=A*a@+$-?B@j%3hK|sd}mOI$ln{ljp;Qx)=&KWEuAlg>qEBh(hdxPhMc!=b(n42`g3gQ0XrOxL&`JXb0k33XEFK4S^p9BHZMG_$c;^bw}JhBmjJ+e+<7dgnWs$c+xOAHHaG*5@E3{U_N#o|t|&~tgqNcm~1GW(fxHaEhb{^TZcQaKA7VbzluWAf<@z5jf$Q4b*ypq#{eazwZpWtB$<2Ltfi#&4*Gd0t3}$7}PRv^$2E+yXe<DEF5U{zu}Ue2J}rrIB*(s-}1}7eF248Y7Z?Trsr<L*%*!wV8BH-pFzZS2KVx{3{G0xoFj~eqp`McB;aH!e;y`WC+Xryd~%u7<#_xWRF#U-UMr7)vphl|93%kNb(-M3+HCFoRQgWMZ`T|*LBa`2;y<@;Xn#9a!Y7T@69t1^x>(XysmVuz@q58Oij?Fo#I4|A(4-ss!xI+z+M7NKTp!()HW2xOgWTK7t^q|RNVAP^`-)Fd4)bE@U?cDSb#9^OAvfFoblquebIhcQLr_!D&9;=XvD2Vu#?p()}XXKKiyJ3-Fh%Z8^sOqn5fTcNsSN|(B3N|%7VlWHEe@^xu;jNUM07>&ET-<D-(2;Xj@Qg_`%zPp87J4-33}sxe!5F0NlEzw^x#5z#~o^)_(f|*JRSuQ9c4T7xShQf?dBEK!n0mCMoOueCdcI7)G*v+J&s-@Bn*WW>ZPdMc7;+LD+cqc$mWQABUlO6?v`J?Q3TEY!4xQnaw2=hPX9fihJVA3V6>A%7!+QQB{km$D&kOuBwJgDdB6@N&MxQQnw$XRNah|64p4pd6)zlDk1&@cqa3jzhGNq6e~=?un~Llt6*m_^apPQNV=ACO<X6Z4aUdIQl4L-UBcz$=>Y`*F-s{-GetFrm?2^dse}jc6z18wy>p`tDmZZg^~h@6>2IqV58VmDW#4+*@0bDZ0ccS#>=L+3t{;MMsoJHPU70qpliNj_@KrDsQhN<N1#f-D4uclP=!~YTrY!By$tr{O9brz%K}e<5YHSrlLbS=@ul~xjaFGr+j))CqI;uY#EaDJ9X$NOTN)wR)6(2J7g<Y$$m7Yt*ZxpVJC$3>pRcsYkX}XwGAfeBHqoj8#LXs{`U8&u$mVZ6>iitetwF%DE&Fo8|RuaXVX#gFes8-3MO_;w}!8Suy-v|A`eeeHN&Ua6umnW=7h8pm)Z@W%_o+J);D_w!=K=+8vo!KfE653{0i7Wb<Qf2~Dhv653#}nj})V!?d#mD|U@)(=-1gJmxG`icF@B%*u*!iNKn&b4pNyiYGQ(bN8Nq5&vZkiFMwXlLIqX;t#P<REGs-fp&Wr|d7V<Wq|LDnj`4p-GZ6x<!SF(Mrtvmxi3A&%b8)uOoBW=t$CFF`wbN%M$Ytl`gknEg1jQ3|7dy7e3l0<QX?->2J7DN|2K%6-mhSM@}K^^r9B2$pWU#VbKF_=FL;+!gC$oieKx?7t)Ko!k1>Se$Xom2g5Gy_L{{3lk!IHm<F-4|O&Y0Pew%YOklQYg=weKccG0^hr0c?_U{V=FM2;DByXia%S17u@d>4?|x|;wdu7q<x>cV{mRe_7>;8<-8*=NUdqqcK$2UD>!bLT*Ttm&g)84$#wkwP&{jQ1bg7)&r<z3oS%j1A^_)C@Zi4URu<><*A5H?NTf4ZG#C$fT@@1PRvur)dh$cpDbao;L0ME+tKNmnc_p$wj3)u)qD5^KLQXlQ(v!5?mxw5}Sa)_(}X{4gQeaJb;b-X}rV$!{r8Qv+s-TPT|$`BU#BJPhu-~u6zeTxs^wcJGwni^4*H1%VkBl8MOeazGqh?076d?#WoFaW7|uVJxIWXbIo!&^F;JY>@W5EX4*tbMriLZ8|saU@X@A5DeBG=<jebIhbj_N6Rdrs?5%HX{Ti0f9vaBAHw6!o-K%JCnqOZ;wim(Fo*G0ge78D0WDf4Xtg%4WAOyAVtTa8$4(|9|@Rs9DyB(Q~fZUa6Lv60NDa$gjr;fA6VXsJdNR-HWottZJ$-D6s-lFU=42=tL!l}c1P~JISsH0qw9b^Y@-2R^?^SvV|r+wl(p2Ig><BQtS;Ug?tPqwxc*q<n^Oy{U9k6$5D~|@3vEgJP|=0mBQ8b%IMM0l_CmsZcHXsid0wqx&oaD?CtvZ0yRbjkHTiR@WE-6Ja(VWIky_+u0#D;=q7CH+Mv5>B88Fd1xvjreV|f+#l#NO7aGslQ^yI;;5{xhz4L|U|Yk0aPOk*)~fMY%Phu5PvYkfvbdidMUIy#q@^&3IKXjQcwuXOO%_A)r3^Fv|2bqNHmu{;92oBDgH1wskF(xbd)AyyP!{i!V;pPQjaKodT}0e%ZeBdq)5lF`t05gV~HA~d)eir4D4L&6Ylg-eOLa!*0{n$!~aD6EvOOR(BJKae?NchU&7|4|HxP`6)IaDz8lqD~(8^iDiW*OqudAKl!6!}XT<3MDp^zm3hNS*i}diwK4mahF8OKzOtuy0J=f0^BVGiiZPSb!$Dip4;+sb+>orNeM@^^?4Ig{{Q4&fkYT;?+C<A=%G-&`j(%$vI5}w0)PP`@J(pFVAhdBy5o_geC}W>8@(mpnS3M(^3Ksr#%r{=x#Ns}w5kKuI9x<gHc#7%UO&ZCA%iQiiw1Ir(CP~=eZb990T4bE^~j>qp^eoY5lnsfJH*W=o*jkw)|p_bj+Vz2-7k>KBEpWZgW9|XstTqkgC6dg?DF;^Wm6A`Jv<PxLZb9O$d=Yt3?)ssCGujIEp1?YkZjWtL+ORDw*Vq~K0j9U_{T^M#f<lXL=?xdo<QGJ3*pTvGo5*?Z9GL((e2xQTEnHM#ahXFyZDC?O1WdzuT&R=y$>HnlI95F@P#sjH$)&_b=5q|@87%Urnw}wd~B3-!ixlOfMu6TG`%xb-Wk&57pCFr8{=4fds_zv+<~W63T1+15PihK3UF?$s<roT$&4VQ_kfZd<jta>O;J4;pC10wAT=I?|CCWRvbPZ!93<{%*%lA7UDP=jjr+m+!ny)v{Y@gd!@MZ(^J9}rNF&Dcbth7N9%1Qi5ALr+pYN)OJXt>!#Ci0pSRgCI&k7os`hEvZTs&QApZ9*xnR5rSs}TvWKKbI0nuzj3Fhh2L$q7jjW#jNDzEWB4bZMZ}2?=*{k`)|kv#eAyTtc|UO;uYP)o%O1m#j$c?oy0PwW?NOVZYHepBwC8VL=9flXFYa*j6-9z`F`NzisU>S}!7DlXp~1T_{M968kuHCKOPJ!h36kYSi)DefP2hHEPb_8+OP-1L&}lv53v_dPE6Rs=^vI6PSdw?HqDu!m2fA1WCg6tlX<*a6vlbc$ox*d2lp=y^6JYcX+#il|re!>Ez}JtohUeogkDIS`L`X>jI>he{Bk#CiXk>TV|T^gnLW=qZD%lKbzheW6KB;|3%$~|Eq;cOV}5Mdje0%MgRu-3yeg-?Qs*H0OoFW)0X43$gmmktZg-U9`s}u?f&vjlZqez^De_I6jMHyW+O9Ix@2e+mmMn{N`(LSejZwE+RfY?B;!=aih93NU&)`lpfw7B6l8RVtsu5L^25}ESSTziMv>kr+N~bf&16S-s?=4WT~Sd0);0)Md|SBm#3lh)%o>5Bx5ri8N4A?<Dcx?|T+k~gvsbQE^6Z)sX7y`8Y(NXVV~AK>Co5atf#(+8T`vO)i%25Rr7iyxoaMH*8#A=0-_+=VoMSQ+)irry$GzwQX3{%eeluvN$q<|rEK+bMwrgCAM1bal5S{AH6o~{_P7_yTEi<V4Sp<)<Z!d?Pq=?=p>vja?M{<|n+0yH!wgFJ}O6=9m%J0v1-OYHw1FcCJr*9%3Bp=Q&Glx<<S?%v$SVWsa3?O=LnJ0^YxHg(kS&8!DBHWlVC%Bvy-H`Xu!=)Y}x}$u1ZDV5a=RGWIH|+W$7@4LUQej!zoUvs@l#EyYOg&y)lTk6U7~RNHSkGTSCvcpl&ypRSWH$1R7WQpU#m#B^AIh;zA`iQn)}Ub<7Nf^(n5W{tp(DSHg}*@_8m+Oo5W*Hhd=C@4$7yRc5*!lD-QIov4$hl4YDiRb@6}SL0r_}*LCB_)G#;JMJvqbZY$Gik5{j<NKpW;l%N>FftK{S#c_nuoUb<sPXH=QIU)j#N(jwQ$vf*jV$YY+;>aD<c)g!w+G<nPXuV4(Yon^f*4}V1#Hw~q);Tr;YFLPxD=2|VHQdF6Mhaf7G`N7Dw0GK=}vsGp!=j&{|`>JdgM~mb(jUpA2@$_qJLzL~JjHpFRml^wGYxAM*KvyMNpz2_gE#KYK7Vb&^)683(GK&ikW$^f`Ss$?<+wIrDEFift*->RUk$z_HP8Zdws#gavpU*nOu#~Dr@+s+;wQTyj#u)DL{k5!{jY1k=qoiy2&>oz+*WBM4@*;_Je!e4lm~$eA+lgCg>Mehttg=Z~P+9U+<+fhGS6EQ+OiOW*RYC&AdT-&U030X+m@gD|@6W_jf?o2<W(atf%pIwqx`ZxY3!}QH`#M}DqI;Aa&F4I}AsruOM!73n>!Bz@^#lX$Y(nbsEr*S65*r;F@=f-$rXN`#Krlazo99}sVt3ipfRaH_h^ZH@bSiIXLiwmz=M6o*P%C)*of;ntr8lTDlx^#Cf8Mi{walmLvN(((#>!0l0?Lti8bknb+Z_D=|G%4R8(L+44-XMjcFHTpF(01c@4lJY%Vtqg`)%g^XN+_t*Z?KxQ8K!qn%q(*nNoUFlFm>r3sqI1DoUXNn*o6Vx)S<$R?mv^lbW_13jIsjUouMM8&8GW$CT)o1^(hye~1MF3<xwds(lcO>IlbER-b+Lk*qRk8A?W@fWF7jC99ZN414JxTF&+!k8+kmqo9o6T?VetyE5!+RTpChgPBaQVnwXx*WEA@8jah|#jfsS>b)mD2j(ZuMFagQ<*!JbCn3q@E6(GvBqK$<AIetx4D-6{U!(705yjl5QHFg?T2;8QviRVvuWU47z@9L8(`=nv{>lVxkp<Gqt6-J(`3a?5_{yTER5n)j>xWbsmu?B8avAPoBM!%->IqSvFuxwmx}P+ystm(<%xY2e`xFdKG3=^nlwdwy*ka2Y4>nyJ&&HzybU6Oah0r)6w;GM60-^c{lX-mhs#0e6-=iaHAJ`xmWP2VdSF6~Sp*>sLYubeteKd`U=lS<|E}l(>zsLO>+v3A}KI80uFYa@GGWG|4Dw3|9&~u=QEo~o7GG6n)yZL^U=tDrL)8LZn#)F826F7)OaFBWyq_SABwX9MyKumwJ@d%{~Q$8g6*gT?+56Luaf!oq?m{1E+?c7!ew4w83JAls$8&RPIS4BpsU_WF>MF<D??S!_RWQLF3Qt3Nkvj><E`y_7T!N9j{<rgJ$<%CY>)agvlt!Ax9*IO+6U`te2I^Ni160r%&<MeUCwg3YRl?wvA#*>qDx~GmzAKU7x4W_lt6BwbKO-<G{bWBU;Q?_%+-GQbZZ0cYciB8I*c}st4=|~xcGeAUkT^_qQIQN+cjU$q@U*{fVF^^pX8i-QcF70^OD3U;W)ey`|yPjy<wr$(?1GnvMd3(=f38DA)luRXd=0TUMkK1~4Mj$7v5K3C)S+HHA`w@bIFDf73$t2gOmaB6@bvi_(C42L1QES>fH8iL>^~R)~wzR&MrU^S}#u;+QpV}prJ|y#$l1coJ4v`l%3PAa`f%WFLqMXYc5HV8h+v>A<<8lWX-Dfk5+gl_#JTMX0TATNLnZK4jr#54@!<ybvBXJ@}5QZ>ne2_b?+*QYtHaZ&Db|w?8y3o#Q2X`c|qYeaFgku<{AxRw8%Vboes#%Z?8V(NytrOlSDb5Al$ytw2g2;$Nb#5IdRo=pV^jas+Zttktf-Jxwh4y|XEDJKOT-UwLlll<3gfN=?WaN-DySw9zPtF*b4LzC|CE{=vN^1h>0|caNNwu##BBI&wwXX+{VLL<pq?B$u%AHb1xVx(keUp0&y>qn*)%M9_L_U{sKG@Uioy6@4rnSr^K<L39N8a4b27La1cR`-oi1PE1{v!K??wLontEhN!7<E8F3=I`}zZWjRkTJg2mhNvh^x9e+yB~~<Wd-p3i>AGyDj!3>RFV*)Do$!z>v4MLBFb>P;YH<cTw-+g{d_oXFV42?=5VI^u3L>hxu6BN+B3+FN!sb|9U)81q4zX<(mK+jpx;`KfEl>=JkCua0^Xa?=Y&S+$*P<h62hsIv}Iq+QcwBZk}fgAdGkiMS|`iqY;k+F_UGE}d+t>ws-jSzH~<MHI+rH_qDtDP9+a>HpnhWBmTa87J;*y>cPd_4Ta|Svob*cS<Ac>33Y=jSukG$e+EXaSM~M_c55>+R6X$vPE7N4`arY{AQ4&O%dYU{Fd_XajRC&yk6G)|uvf;X3Q#ut+Gfs=CjcR|$sq>M{AK9me4$y}DdpHy>>54e0;stbJT%QYey~KsST?i?LeI#u>&np>;i%b-9RRcsX1Ovmc&qEOuVNtak#kvjhItNAWSu8E0PsMFPP4oIYz{)UvYT%wIKt*KT7#9ln>Gl*OnM(gzEm1DeyZDo`vS33T0Jwk6!2w0@$W5G7aK_E1!hpM<?W!ac%db$LOHuNB9$6>FSb~E-+CrG1E=wYjj?jumCb2PXwD@yK!1CdT^rPWT)s9{m7q4H`Ia!@_aE9(OKISw>qm*7r>p7fOhqIqg$i5wWA8SvE>cu4XJ#Db?V9{{0L3;k&Vm(+mkOw7m^OJI7kSA<C=_<V&VwBHUykXA?KkF<Sh{Z|w|IbI8dUMsADJMM`U%!b&Y1SDNYWS6!Q56zj(K1pY!K_jBS|X*ZQeW||h|@(y2nMRlTJ3f+S2<Rpq^LAnm*ofub1(oD79tRc<KcKX9?r5Dk^2Gkz(x`io(Px4%^~wBF2(T-WEil(00S^EFc@eE0N<B>MPST({FY!gJ(mV~%|Gdt8I0n{C-u0D-h0xSX!Vx3E0eMIOx~m(V@kR#R9x5WEDG|Y7GdLhG>$I@;#f*HgTQ|nJ6^{pmDU_fEiKf^4`_I?>1Kes9qM$7KbfMYtyAMKa3VivOP7sIoCrKd4cOlYzHT%bWP~%Lqlf9tc+KjTnw`j}ByjpPUuFWAUI!I4xu*%axTK#+SlrvV%RChs8+_+Haa*d3w}_A^SZpN)S)nuN)FL>?fcz0QxOe9`RT8DE5{q?Ek=a4)INDB0+0i9rf2PXWzlJ|W9l2ES8Zi$zmoz5Sl=nCib#E9^u37ikJ4<D9XsnUxlYT?<4Ebxv{@$llETs~^tIDL^J??@gwB2LfTap{Sc^j(wAWo#j8#;U;EoFg(r;8HN28Y>!@<vMZH4FD;5O>_Sl5L?545RIU0>7iROPUYB$)UiYKs)UYR5x2aoi%Q?hNFC1iFID|Le2^)6v>W@OKLw`;=y`CR?+oTRio?$JXi|wr7gy?G*NXJ*EkO3!y!y<I`UbD5M&)!Zev!z16DIs4ZpLZXGoG#8Q0aa=xi;Ssj+MZ2HT4ZrpqkVh*S*{Lf+a*L^$WZIigSqhzj}WY%n{~w60#5o_f8>uFynB9ib&lCk450kYw6o|0ghPOipi<I81<gI*kJ=eGZ899`q?N!SJBiAD*FAf&}<h!%Q8oWZ=md8z)iQN%B^#Q+kjb;2WU(kHd;8Lk0LT9C&Wh4k7Ars1#LBe#81n;uH#P^sgkz>I~c^HHWVr(s1ycIW1ky=K^LWIMbRCpF8b@PX&F<$=ES{aITKPn`HWT6u?`JQ&@(|$y(hTHFRuy*#J~=6+v);hIe0#gDM)cpdwCV%D;4i34%HT|8cX`sNQoFEg<7i_ycsSKXSTXF<Z+`@C`t2g?6p*l|da>$h&QgvNKD`_GJXPV=!3elKvZ&lcKDCp)gTPSeDr=9km8_1$+V@Q%l7$hjuBaMX+eMNPCK=NIh*{cV-0Xr|}hd1MZohDAAhm;c>ycf8@$?s>gK~pqi0)ZOCA@x}n+iDvcNa{F!3R4A*f3@6>lKW@j^g!?|Uhz{^N7h%P&UlbT{cM{FX!c*s>EuD2Y7>5|mAS4akBS$m?BWNBKsl-C&5f79Vm+x)gTU)~!m%gwWWq(9aMY92?~VE|vh0J=7sQvInRJ*bAP8nBcejkHtbX(-wG2s4K;>__p*?*(49Z_kG<qM6WjpC*winHW`Pbb!r3tWBH(shXwW%_Nx@<Mz|(l}j_FOe#Cs>RVX|i!W7fwQm+_?oo_~ZcbWfB2oW{$H<2YhXd$*YW2`<T3VBWJVh2_N+P!Q=#f&mPwS>=`Z_`;@kR^XiV8zfm9}Th3Ko*aGyj0WuIJaq5%q0(bu-1K4f&QxQeU9fLt!l90>2xKFOG(`5$y^dMeSCa!o;)TUpKB+@Y4HZZ^4CR{=()`481oIYobqV$>L!M^CF93o<tKbd}1?uAv@`$=&w$~*gP1LV;>J|+(_{rLgI)tlnc+|I#aNgZM`uSu^<+jH(+Q&{xyuohpRP>*-)FfAgK7=O***u-6xI|d48zWckzX?#AKO4cv+!$O}^uBp^}lJIcr2?iX=OcpC(j7f>ea&P|8&JUvVhhZ!q>OvvC4KGbhEuv7;Qr9To=9Yc#X5rw@??g02RvvT99okr~16l;GBW>aJ=n5mR_O8dp$hi*jnpDQ6VU_wemnG};rT_vo7Sa2xXb?F|05l6VpC+;d?DUI;dYg#5!q3z!HcSLoNk+B@@IW3mh;RnZVkH)<R$OdncM7h;#x=i>$%&DDl`*kPUIy&tih{8)a6^LE#WaPgcahJn_=39(I%sGx6mI{xa>Wx%Dprdj*u8y=`e+PElST4{C`@&}ESlAG~UDuxrjLmU<6egblOC&e1slGLj~9Lp)JS0dLr2$6~i^%c`{qXMA_mqPy)CI4f-v}4@g(DdP>4O8rtL=YG(^&}4kxHB2-^A~J>Xvop{MJXG(ogI{vGHKnn6-Ds<IcyVW=jS~RF7K0v)>^6|pQH<iG{nTu{}t0qj+^i*h=uu9Xso}nmrTL=XhrPzOnA8a|FK?r<#pjm4}HMdXEGiepi^qeFdF7PGv=%4{lkXrb=5y%1X^teD$lT#>)>giMgyOlLhyxB`h&wK=Nq*<61fz}bmx9dz}02@{uN(h5={Cb!9u`2%JKg_gO4tUAPFsR8t>d{Hlr9FRxZP9?*B|#p&Yr*SNMk=V_{!qKT~Xk1MF7wNs7?ze7wAGon1{oy#tUMT`g$%E=y0)bp>eT@fik)v{oD_wF`fMP=A-$>+P3uJkFJN85ZsKzckwe77s3cQ+AS2R|$}2=hfcE4N{XCo={U5<-XhJ?b*;dfl=}EOVv%y)LPA(vJ8UVWx7W@b`7Ca@xu=i#3%Lw{AIKgE9rT=j-PHwK*K*g3HR2tESp9mF9&QKbMb3$IU*IHKG%>PQjJ=_mq^`QV2*DuAS+7(es|Bd_+utE{Y>3~IsP<gtAI4x3-qx_zc@=dOsuY<$_h$!@7P=K{VIzH=!=+vP(5}81bgjctkfeNoBo>(Z@OFZup(+s*^SLMFBpJ%5jX0L1@y+%?MmO=cGNOw^asD>sZUB^>F_Q{ly(1pdGJ=b5_!N9ViE4<@`az81w8ErUkiTQZZ87lqRIWOn+K6H1Ird<WxCC;uYhU9{7r5<Us@Hzp^N0)DTQgWuIJM+-NChVJReGPW4c)tP)C$x1Gpyj%`IYDq}Nz{8ArYm9Q<T{|0tXmh{_qfo^F!J$HbYL9btD5^snL<Ky{HnYRduq61z~Bp!%6{`tNhi5WAUXe|HE=hn*O1G$L!q0m{%_6;Ux|0E0DEOPyv3mqWUA{oWv~{;#dU*O>~=PE25tuY!~oQ*z(IW~Gq*C#4`~_&$e_$tfx7=O-U3EJ9D6TBkU-!R=P&Agf+Z*<VDn+o*lcE20P(%Qcy$A7$af47!Pm=?)*;F#Sd+09*2J0XmbE6N?&Z-BiFKaHjv&<f^GYENpbMVH!EYD%i+GViCEX;$T!lFi4yl|MFX&dB-Xj7xH^l<y{<Y^BiO*Wv<in`?{&QY)gBHurQ;uMgt1}N#qbG)tXd--VW<FW^k!PAZhSECd)`&h8w7P9i`m}EYg`9p_CS?Qe`jTJc={BY}d~V2rI;wBHUSis?J<i5rE312w5*v`H43QcOVMwAvpdZ?8c;wL_uZuI5q_(m;mq-nuPFfm8)-3JuDtttbdd>(osg%!FNW_r001+N6v6?H)d!z19N{lAXQ(oeVrfts`~Ik!nbmm<$Ou3R=Y0IyZ8bpQ84vNOL{b{^8|mSt{|@K8!PzdnnHQiQcQJsyaazGsfd|(f|oru$g2FnBxl{Dql1JahFsw<*wYc!b^ax<D(~Q}R-9nYq}cPbFh}3$kn$k~`7kvTR$>hsWf~#qI5N4qnuNJ=bzQnj0wCH~b0JW8nUshc#7O(^jM&z*p4dDfkJjxJIeh~*$5fG}w4FgZS)>{B^&QL`0|7o-WbwZF%@E4<e)yAnZwt@1ercs+dN1c2=>7huBQkb3Ri&SFs^BhRD!u4d8L1#ZH3N_Kff83Zg>4+-;9*kj&AD<}a)?fLz!$TAJ2kJkiK$W92A;I{BqJV0{UMOPsma`OjR0ynL;IN;#7<Vwf<v<-A>VY>r3_Qlomf*O!?jVB$#h<Vj_3~9`-6JOhYB)ln?xhXqW&#$bE;<JvQ2z<W8RMwAbg?%#kHRBlVsplbzFhL-^1m0+y&BXIk(Yh+u>*c>)28vPN1poU~Jt5<T*RFJCyrm-3f!1ae%lq$~!0)eU{dsVi!M#yel@xT815Irl8E$+b@$9D}z{(Wd;KRMIaX8WD+gJWmyBm#hXyB-o+8J6V*~-Wo5L<DA`Zm!bgKsT^@u%`>lrWPRw5%WYxMmgja(BAmp6bVa$L)I^adtnDv+1xZvF0K4AmktF$Up4rl$^A88!{t*3<e6Y5tzzs|c?=5-387FoBTP9++*=3mF~U6y`Wk!j_qY`6Ufx%n<jj)bMi|15o?P=hkX6&I=kNJi?vz_G#$FKQIiIEgOGdi9iHnkDz0vQCm0?)yv0`{xJ(+7|B2Tr|t~Sf<XyP|5(d1?vW=dH`TI^cou1AayE7MV@v4<9&4k8RkF_`04jzan)kkUgxED5-ko-mj%N<MGj>QKsZvuy^Ppl*KL!XTcm$ETy1V8<?<&ry3dNf*e?Vv`pMm(p?4S40d0iI?TH8+3uZr9(N`WjLqZmk3mO&_3;QU;1I<*tqMr8;0f)`>dw_Gani6EL<&`P~jr4n^3ax}xr!Wd=_kLC*rX;6{?!sl`RP^Lh-IhS$<aaq6FV&?AqIKxc*~F{J!SEsOp@Jio%K_pQ^mHw)V250y^(DK`#@885px!Df50*vi>YV8e*gQ213ca>k0qF4WH~7Elq<|TfR#_7@y3iKjdg2C=D;gn4LT?p5JpDkm`-CV0&Se^x4m*NGgk6aDnfZ*aWYlU&1?@LD*i;R;*^VL22%Op=o$wE<IJw`(&Wn?I@dR}S(Ehg$*@{};ydzKB#$@r%juF)M2e#|vm``@~Zp~C*Xv$(<{Ma_pf-86zBViD{daC1CM^{H6aWxr~lg39ru`7{4vh!RS)e^otL9qsMy;#ya!C;K&#Xf-=i<kNVc9w!rB%oy9=#=bdlQ0#9ggc3&_9E>6qyMii)mj0rW55Q)WSzxn=xb`y9v$XW(<(z;q!abmb-x?Qc!Y`cn@n~Ou|AW_N@@W6$W)7aws3oBK};fCnw7o|o!l<lpw&w&dGUVd0PRV-uN{(?&;06zQa}#0AIWjKRfP5cMP-ruXL!TeyzNH|k2j2Ku>o(51s2YJil=v=l2e<s+0X*ay8%y{4C;lNvhz;;{4YNefO$6Gg00Yx<{%%$V!B<9_xRmr6Nr7%($eH`MG$F+F3CKg9;|lgFJ=o!flWdpdK6Dh8|<aoVeaE5a<V;fi6KbE{q+*+-z59jieL|BBeJnUZ~g$`b1L{rki8TR7=&9o!8>GlIIW@)G%i{IuiR=!XnIt_u7{T8#h-S_zUla=B-=nix3-xMz*soe42le%NJpn<hR=l0)z+EwVFx!(wT5T)N^mARVGIn!s%--ik}iv&y@X=!ZCGe(6yYdt&np3Z8kn69yXVG-zRy|5U_XC@=q-e6Ip7Cd#{DY>s9#%-`+i8b83Va&?U9Y5D4}T0k|aH&*|ZNknmTopZ-5?}^K%)id|E(0my^YJ&iH>t`yWyWLGfSZY}ufrM#%SXt4FszWi$jqdl-NV9Wt<x7wqcjnerh7Gna(Zvd?r&xmC&yy2-YsE2z92WR_S6gwkm7Yjd;q4Z!%%N}S;*;X=2h|9Fp^Sj{!qZ4!XnBun7}o$ePGWOI$eNN_OfAmjxLNbh=080eQ(fztx{Z(y2?Pj&&DxA$%Xxy*qG@|sNIKD-~F*Go_(!2l+LpupyN5+XJ1k}#IN9)WR~p77z(9)LT0X1EYSQs7|n$b^ESb3@}h$13IN+~BqG%XNHj<Jrl_))@bOl|oI$wuEfdLwRj^<s9MD@gTOg+#l6df!du^;(ld>%mWw|r^AWWrVyd~FQjpr&dLt24}=p|CMwig?9c`k;>6A8u^uN{oV)GE|791e#0Od<Ijc!ajzz)#f^fElnioE;Cg`Xwg&<WS!D#cYHLB0mocjtON*rL}ezH}E%1h1`a<Vp5k+x-K+|D|)!zbU&*uMEB8xbbrX-v_Cd}}4PVr>;D21m|CB98_2U|aBrBTLyt9RUgDvFeFy(V~-5%VW+`nqWEI;<$U1nVKSb_=csM2O_W(Ll<w23(22Dv2O2ez@ARo-OzDLmfUJXI-lS=1nq?KdNfJoHZ1D4NGKjTGaOul@9wH9l`DbUGKax>k842L&0%znG4<AmAzOx`QXF&UobR(A>4;lV!#v_j>w`C``8&Wa14D-$Fno}oNvg6kgLA19aA_RmoEq2`H=@5$McxhyUz4jw<F!KI!>Awy*RBOksrD#15bzEm0HQ)I(!FJw@`C2fI1s{_Ca~uq_X_99q5MK)1aXrQNC2?|N)1IxmERRwt>=lUGe}p6TNqw48qvtYWRe(U0+^JHZji<0a&pabS4v@XH>A<C(3%I0*Ik&J)YX1*2JNJ00<a$AaPm^fT}40rLlD>4o!;#{TzI1qwiVnBk`N;{^-}hq2cn3QL)10fIp2Ua%8uSwO3V{0LeGF*Z*aO+jeq$rPgWk8;ptr8oaRMQ6__K82%O%hy+Vl2QFA1xpzMIN-UQ5s4qt+v{OR9rSedpeJje?{=vA|g63zE}y-}goxRk>Uxw_7#$PLJP-otEF1BD8<DgW#>@NBknJA_sMA6Xh81n$|uM-8xfe6LS^=!RGSFk8TwbHfPbSinJn<RvMjw~tB0*X^rdNbp;7{G;Kg)WazqtZ-%zY;&{IU|e#NC0lLH2%xyRxuJzR`K@)}CF~+42?fiL0`)E3r^)#|)7vYU+Uxk~pi&x|gNys#Tuu<4+0-qC)u%V0jk2CUiyZyHX``87Uk7Gm`YZ9NRJ4pb{*2$MlFbspTSRluxMwN7BQB5kxeCGNr6ruBC&e`5zNQj=hY77b(K<1b=och_u#%iS@t8Ov8&BJj>k%K^gN%2e(>p}`VSx_ne<W9<MIJkx$1)3cG_0cDJygb_OKaI}inycW>nryII^c;r7_Qrm=uiZt6gabsA7JvbOlLqnWPag7afj<(QWDx+Wkn>y+qzV{j#z+%sDi_&8WppdjOq)@mVGS7Jy3lMX}yu1NEw2{3uln?`N`*EpMKXo;*=r7m8%|9jmkvr^m@F53Pr$+)r(;9DP+lQ(e#en_^;-lao|8fcl#A}7@JlvU48B1bs@Wmb2H|GLpgj2`dT1yy{UCSy6QEBD@l|X6W2Zjg@MXh*I-w{h#tx+gv})Ef*4#El=B~j1^_L@SDlrS+&4v+4&fY;V-uqr46;$*5KEm&?>5`J1}-^IfpGcOL@%u}Ja-~IrU+4CZ2)cOXXED4lUjJjavpa~iZ^!tWC1cEWu%0;QdlJ>$WAkudt5)_S|sd%s5h5HM*7;^x@vM5l)n}9=3|BSYn07|EEr@bH?9nY3TH<7^YIwKC9|NtaWcarjz2?^x@O-T`5_}@SZ;+1KMIaNS;ZHW?1N$qxyPo9+M|Wx%QtU=w^meP*BA*394P9q8yfBvnwQ;;GA_*rs#8hIx0-|hOT9Q{w{WUR_-U-8x|{DVcP+eGPkdu})xyeahTbvZ#B%ngg4BdbnQD3Df*l}qr0GA<rWeHk-<QN$jG(fifMePjL3t18xy$5CbW`3+7l4RHY|}@-Br7Sqx)EGg3L*`iND_B)m#p1GmAhVWgHtk1oXHd`upu3<1|7-!2B#)J4G%4YJx|`igAjPdN^IS!8Gl^}^j5DmH;r_gyeMHXBWw~sjqEykDOO*~ZYKS<bFzWtY-7vAR0nb>2&;`xm<;f15O>REcS1}m)RkWMW>Wll!s>~Ns7*QRQf5ttt`MPKKl`!)$e~L&BD#Dj*m|Lp(UTA>zomU?y;dWrj?lzuVrOeD$3OZa-beHMte<?-(KQd(kHNAVut*y)>|)+$L?ch=#Vr>OXf@Auq?^D|*D3W9Xkn=3U#r494}3H!-Fg*(DW7GFta--$yTv6nns2}Sfl(Z2y?DIh-%S!fFp?2)S<3GSWjyT{4O6p4kMMcZB($?I7f@rZhr-=ORAHGX3&(29%DgDpV8kZRSMP{k!TsvP6~biw=NpH$k=qIF%Yi65_iz@1kDmJ^*!?DMaJNyq|F#S-Rd)z?>R5Uou-r^42XsaB8WI6{RjzjXWR1BIKmEf|$)>boQYMvf3H|AnK1_+MVoLl}pE?yz*B26f;IyPuA4=)a&OmfR{*eF0JMP?x9GG`oS@k56*Y>vYRZ9baJ*w-ek-jX&Z;-+>u%t*Rc^{jkN3m+C9%8er2sjKwa$C9I*M7d!<T;->tv(gCsG?X$P^T+alT=aF<pIJThD}@jo1lKq>8?BNcs$_@>NzXiKE{HBsC?M)PKfwFlDsosh0Y{yFNnHr09xj2%hiNQV48mJwnjfe2j|oo2WrQbcS3Cxv&1}Fh$s)!&t^U1vs2=MhXl|kWtJ(cbnE}u>+G2q;9IuJWm*&=^a06fesS3-imhWn(jKb(k#-4OC3x;(=(PO*LTHnrLkBpr*oaya`tsz2ledK5K}_w#qJ~zV`P4)U%__|fV=>{|Y@#lI%ppj=a3hX-NRwcJ%}c1AG)q*Nt`^9O4nlqdY9^0i!cfjr|L&yf^JSYTl3W50$8mJ0qRfe*O&BYXa+1b24?&aFrRYpf&_Y6FiG<zjan2yVGc0^|Y%N%w;~0RZu6kUFB`w}_H@Oy6m_3vheyk(Bin5_Ao0GB+3@4GU(Tcp|X~l5rvYUitN>MrqDUd9{!k~2QVA_)OE7GCPdbI#s#DoF12DtGW;tDF9-B?@wYnNaecz-0aGGg)`JDBZ@?g?Fq)N*2cY+C(C4D%|aycIif6-Kg?D^M=kTq3D;gxH)r)1+>rwBk0QavOkD><zm&v~B;g88kqPh!f010|x8uF5pnLU-Bi_?obaKdV4)=d3%2ug`F3vrzp1e{GX%Rm=PyDd~3VO=bxHq2`9T&?-tlGpoDoYQZBgO4F696_S~eDg*IDdWV)N)$>0g7BOXA_($jeIh7rZ?Nm-=Od76&ezhbz&4!TVWso`%sN4+MUH;#d=Hj@EH!T`I)zHgcIoCRfvAFHud<yg2|ZsBG*Wnlbwyq6_boKyRTzr6^S!Vp7_r8+F@2hxYIq(1)xEnIib`^!pP(voOMGkc%?e+F$@L)@8+f1dWL6ZlKYXSsY)2AS#NFv%_yh8l7x04r_7$z$SAThe<3&x9-E%5dxXqCr}qFK+@HVcohs#;h3aOjGdJBn>t@jMpRGv}Im`_sZIn4-GB)Sl}-ApdIXRbT~90Krj&6>b&u0$Kw<OP$QI%2G^zfI0Y549*T5#@OVUg(00B^4@}9l-Z<{~^|22>0(@pc()n;J0{2Z?rw2vL=LKQwFdw~(f%9r<$!M5T#Plr~L0Fm>@dHRe5bYK>w=INZM!C<AV1S7yvVLxd(5PojJSn9uHvUyhv&FByWXl&kgC!|zm5e0*V3d3t98D3KD2Q&DSwbRbqdmd>N;wklu%F3uMv_&!08pVT<BFAD8@O^%u(zubWn$=FF-hEhR&HkbDu;J3-(5#S@c%O#d%Wa=Iv)+>v-(3kAa%!9lq5`IjX*gApFOm0BR;2FX2%JBg`rP67;LBQ3aa;BO9&(vV^)>E!&TDB<86DGGJ@vZFODFQi;e$O*Rsb3>23M&lv%R^j}xv0a8GaBT!ETkIYlkm5h64Qr4rDNGw5tDM_Y#u&o*;QQ((s?c0pn*>cVG{RBJ|{sF+HpzMB#9Bgr;XpBpF&u(<JUK)x^ov?Os1zm7g;G`Lvk8k+kFEVnpcTT^=Ke$q?}HPJ-R)^N9`Ih$tOMo9#QLDW#gJ$s2Uo8(ZTvA#i^C<vlEvt{<PcYc^3IID>W!P_9-12@cOMov-Qu`;zA)EmV(B`IBstHYHVVVsT9{K0z_4iSzM88hJ2vT#ZY8I!?|Z_E>?2-H_kckH-(+8|r+vP!`~IA07n<qu*gq#>l>_(X@7>-$DUsSkoXeJn!`n<X|m$Bv-ej-&jP9)c@#xB~39L&a+mPV(hK{C-NmNkwg(g_LaiA>r7ObW@iBF9>pR0uK(<FoCpwtn!UG^xC@noA(ZF2l71L``xF+uo5A#a)Wf%e8mgVt$^-XuwK_#<uY7B#&2fHm3CcS0f{%fL4$mbKe=1FZ#KQtG-^-?lCYm5+zYU<c^hG*QNJGudPIgyqDnuke{o2ZMQ>`&&PF?2_1VHj5ah&T8BiUDt*Tv%qX}P}iK+3iO`3`Z)GUlN$qdBm%HU4uTH)$i`p19sF4We<@iqh=owtO9w&$vsNKRqIfL3Pa@=Wft37Mk6x^Zm83xR)C70?N$61+<gfS0{sByn4IYJJh9o*1IVLqPIXMljY=FZDNzF0229I`*(b|E+L@IMu2Pj9bGi8Z+;@=2;`LQ@VbtQ$jSOLy|H`ok=l8OiTII6Uj24HZ5cW3Z?PROtXy{(>*TzToM98kg6Aq(dw*p$aNAK0ED;>DG2%f*WCzui~`1jEvj8^l<S9qCG&ub|H>H!HVU{k49hk2NF0<e*0I7cXHz|R;qarppyZv1%(l??50*Io^N+gXP2;)$C1y#R#y1PYd?tae`NcP6wFWK!*kTDw`)%3K(7T~YT4?{@nT2Dq&p9NR>Ua2)R2)$d@psNzTI6D%)p0Os5p#jq@&%KzGI(2drfwMU7YJz-2fFbCemI330s*5$fCG^A^=|zkt(pUL^P*phd<f2S>w{A}zq)2@poe+Z|CZEBAyePBG6^wQeki&3=<m+@BLb$p!bbwcJ7>!8_;3IeH6oRhIIxB-t&-Rk*Pj6=#zvr#OV5^^iC>%z0q8T5k^^}p;SFk2;ncPzQsO8FWUUJ8Sm}gARy3boj#yuz^d-3dg#t3rZIve*h#%>H<M-+S3>V#!Pivi192e)I&E#I1>}nkSSs~J~dD$4feaK1n0OZ~r;rc;@ps5&~&w>^3@V!cZlvv$kLI(kuS_mE0Nf^%|FZ!=cRV~mS7;5P{b*d?Pw_AoGIcNc#jvNP1Le3fIsQ2=Df#h{Ao(c#O)p*4mzmW8(?_;;hR#68_t$mj&L?FD@+MyUic6n2>q!8JQBbWMJmLq3kSqiMfmfx@j?@t}1RHQ<<X$DOD<n|O-PjA*Av_7k{IUUdClnLM7=LRezIVCNEEv+Y`(znm(>>(yCK*YPzrPY@+KZ)58^()n7s670g=SzZKeOlc6%0#YCM1$SHw7u{SE%=U0tH16(+9GkzROr1jU5(*DS%Hb2-R#eg6Ee#}uW-IVW4!E<&`F!tS1v+hBQkGHq}s~!;xHdP=399I|CnDKzT#FD4MZr%C7Q5$)Fq1H7={3*c^&Nol186ooEEnB07-0A@(_c`KN-8uJpCN{<{`!2JnR+&o)z&}PYCcs)FMl1S0*HeQ7mG)>(sSb4-Z`eyHsBDKDKj*8xY!maGRx``&kx<6W%G(*U=Qd`VW*IJRm$2jxQLTfPERqNUb{|U+0*3&0pcOMBDq;4Bw*#R!+gAt8+2-WH&v?N1`Q?C=ovaStXBI&Cg5I+(fP<MpbfIeMG7~e1v~avX;bU3pxha818s_3?1cAHmPo5lbnzgN*>Rqy4JJhM+6><s40dA4dgDR<sv8@wRxiIrqWbwkcla#ygbwmRs`;}K@2xGhMuIKC>Q%Gz9$T=Qg1RqX&99Rc?)xaYU34VY#(*ey$(!*BqvSiTbs}IszC}fb5KO>$X-4mh#Yp?b*c&;b43@>Jeef0F5$n5oa_>6@dlcAHy6g;_hOBj1TEc+9Hr^Xb%D+J(u}H)V2mz^SfoS_qHW;OJuQU2Y!pNaZ+TbYYpx7y9pxNMRhXBktKGma^twRGI)fLhnju0<*;q`ZbksFu`17`fJ+LknI~O$c+?|KQ0dE8|3jjj!KHY4G-gEsacsz!5Chm;{M`FYP%wkw^LaGs=kzKJ}fK)KP{bd63J-}T=Y04exzaCMkBF`MK5j41t34!ze<qt1OdfBF3^)aN4Q(QDC4-#~w?4JUOD0wlnXlaGJu1eUS_lQ*TcF{fekDNSMlmClU?6UpYXd#o$xsN7JLdK2}m>+3;4DNO+m_u(x0B{X?hR^L~V#8Ru(7D*ZsBf)k<-*mcLCQD>h?(SCzwWR9FcF$f3Q#?lBGa^SpbhE^H@gXRecSv6(4*t-gq6A#?N(@TPt>Q#ie#Y|(UO!J-|_5Y6f;8GJvC}uPn)C(!b@y~feouRqQ0Ti_IX8>f2W_2o^b3MEtq-q^ZR`R*aZtutBBBpg}J&zwe5d2fYcVZWw=MLzP$nJO-v3Z?87AnY)Bsc642Qz1U8`bW*fB6rE7O@_$7RWwc@LOb>k=+Cl9zU<EgNH!UUvcZoXM7nbs1W`g2~o0}c3^%8l@SXsqc@p0)~vO-#q?UQV*%>uJ07hABwz?jKJhwr_h#WV-VPz&DxLo`BsL3!)2<7W=;b3%hlffmzGM(+HE@0x6K--BZGlnR$0`FWL*!NQE-|E$i7e4@G6)I10%`xLHL49k@ir14c89H_s;k2K?;27i?_9)2i!&Fi@qHjaM<#*mI_`lj(J<=UzYw>2q@87vxc)JRf-Dkk(4U7f8cJ>)h14fN}ZH@CAH`lV|`#b#^4N0O#P8-gtUa3$zLqIFwdu$8$+cJr;}n5GXOsQ9qjySjc1b#@Mp@PZUU{G(l=udJrGvE?lh-SWY9%+Ij}&EN~_P)oabUBbVDO_Mm27q$@&D54Tkh7JR4S#|WX>UR#9n5O5<TN4u5;_4^s!BiEZNwY$;-;@*eC#bOc4h}Z*ERHQ4@p8B2OsN@J;^jlNhp=|b_DXh=W?5b$=I5{1$8yiFm_wYbWtjfv}<nunK{z_iV{VDTlYbdP<sOBEhEJKrHIAL^|Wx5x6=svj2*u3wh-l^!}ON)#pH5#Gon3oTCf{UsDZ#P<Zo+?RNl1s=%>q{Dz1wvY5%=T1WE<EW&5A)FSmS$@>B@M+PM}l;Kd?3yB6@_Vnh@mY)G7d+&74Q^?btt2Zy39lmEO!ecC<?^N2oVEn&LN0+W<n+2#8@V@0)Md}u)t>Pa80`xi>h*}{55TfEMm<=p<NVGX7C_u6E8B9It_uxyKZz%`X)dR*dlRDby1{vl(7-JdI&j*ym2Ai7GY!|1b|VICdaXd%TAb4(Hcy(BeyOCgl?y?n4DRbarCF)ZVYk5pKU7$(L5`R2@wlAQi*BOs+eo1cR*Pan~&rbiSVg*j8z<9GuCJTdL$#4)SrNaD%MyyuJ)wYh20ZqhSDlPg)4c3Ki_SOcT>Hu_scUm#t6%zk&k8dZDr16k2Yu@%a9t;syojnptkDXobO}7QdzN@*f;+H7kyIDqbdP6tUG8!0^@7n?afBe%rcb^SjLI2GQe-5K)8Y`DT{E*NHA2NxXRemD_j<6tGvPq>2?b3`23$tIYT8Nma%MbYZf;&=i`V;JY|*|qk)7?!kB`zqq!<E(UfBij&1(13|~OlEjKV%NuwxFnzK2UPr^)$7eD|(8bwVz*$~ZAG3?a`v%pf5gh`*e`M3A*cR=)E(}>73PKt7-spE_c!Uj?^7${|&dspn7F=Hwb`x4FjFSSbO6D+<XlWt=MtPpgjQMZmnN$=;b`4~W%5#W$8lXXabryd$j{=UolqcyHi(x`_(C0KA(YtKSUp5p~;U=;e-3i@In5QVHO$MRc=9nZo*46V(p2Nh%9Ni6)gWeR=~S*eWAzaC+4``;UNY3kJ@I1%3cy`l`HTv10LVhrs~L=%IvF>{8m15M`&jph%m%FQ{B6MV|x>IC`2BPn%JMKc~2lgGfrnY+REkS^STYC^KLe6_|IKJLE4Ld;MSs|WActML-!I}6O1f|_maolyrGp`enGBt(*ZbiqAoVP={l6~m>8ynE79xU++gqO$$XF_91;UZTkFj7UMQev6hg$r2+&2>EIA?Mamp=Olo-N0b}=%?b{dI{V*r+xDcdio%k>;?a~s-Gm=W5M0R^@F2?HRpELh0pyi|b<SuF%}x#6nm%zANMhuN$kKm!Ji^kgvT@J$F!>P72sLhBVs{ODt0(d)ifgYmhf?siU0!%~+~(&2lmo}+ZoX|}`fkoi-JMpt-eTWhK1AJ}zRP~YMJVB$hm^77bvS$BSuKYRwIEtjHvN8hLz%5xfkTvRB`ucKvew@U9{1z1K!V2~c&LAE&@x?T;o+NDE;6CfiUtV{gzCFGTbJ;nOJ`JP^AJ$psF2v%{Pk*p%H*_xVHsEcmYl?xQeg@u$A;&qyh^O?an^XeHQrp2L<Kj+KnO#wsiAJ}T-2q)QcST3q2yRs{^+AIQJFa)jkB)K>Nqt51ET2uGU-*F8Q3u(V>@;~0Af)*({STd6p4@UmK0eBJ}Rml5w(k)uf)fURT5TOmE^*FVVQ%?ltH&1kyGmqLI!`o=7BhEpgc;Sbu=~2*LHS9^uvk2XttuwIE3uE&WK+?I-UoTJhR+(bV81s$UsRY+3QL?LVttwtSs+A4c(U7OlQZM|179g)EPq_V&peAvFeiMNC9D>Bt^J11?Lf%%=$tTFouT>-yMG~*Tr6%!var!nDDl0!aA2ZIlk7OmxW*DLE}Jkz^s^M#0SZwFw2NdVT?4wdG*T*l8O*#V7rk9VtagIEXz|GncqR7GYZwP4Kq&Ib)Gyea9TTSnNT}A(ktcj7gO_L0A4O9gjKR1n2J6UB1%Cze<zENBEu&qBVlPtzFjK0Zu(M}lL|f<WGaM=yPmCs95<jG3D$EW#T_Tkn<LJz0TJ4nYJAY}jHkA#S7daJYr$~x3fp1C2ayEwzn+yxa%PN3n~7^$D2&<m4c{3pStU7dOdcYV41`}<EVfB;IpH8bSdeyscZ#%)qYZaCR2PO(3IXv(OIZXi(vSltZb(TcOW5}Lztb<6G1{*5`CGl=$HX?vQ9O@yGKthT@{$A<LmOdDhKQKg^#dX0+~x46M<=F}m&*ZtI*u8U>gcrbQu9&^d3g3}((^!ge0L!i>T}Xnt3HOlo1}cx4RtdlwdqJ#_e{x47mHfZ<rIWOz!D_dE)#k{i45c2-J4|@@8>4jsAo=b#6vQjVPQnc!<_sz3XHoQ_yWE(XREjAW}Hk{m1rnzoqvc1`iu?NfQD65#gs&;R#BeS1Iew1Af7!+o|QwbEV(LIM*CL!(vC@fgxLt(dil%dpxzGagJ{fe23o?=1Y%(1ZDC+B!XsUZYym-UNg#bOZc_rOBAGl%Y+Z0T{g(&y>g^r6EoZlt>l8wH?kV|eu{@3R!P#7raHIqRarrX(D3{co8W;Kl33nHq{vpR^Q^FbrW-=y8)R~FpqG5b%=s7kqdHN8mc+I^aR}kvPuTfR31&tp}(YC3c-gt>dMGOD(?(M<^cC=w-TB=a3+9&IGEXms$l^g&;?#s8$GLhwRY7gTEO&=vNohB}ap4lc5U&qH%4Xm7bKuN+d+Co$oAIo?5niT9VtVDr4fX<!9d((7w3uf5UbWW6ddm&<WHf4hTE>CaVXt~RBy7D!9FqD7*2=)~GdZmV)1g0RA+j;?ZB#eu41uu9cjcir3NEg(-NQdBLzuN;i7cn`?K&}6HPlQ&9aX_NeR<<T(KE5l7m;y_}(p(08m9(P^2TbXWU2E{tHL3Y8kdjI(3``cDuwko+8borSYE0D@xnH-FiRB_wPwFxz7duZjQX1kcQIPcx3k8Foz%e&qnF&yrRU%EQ7+_ieiAejEf5e`K$IIfhCKOiC^7SD)ATal4ttN#43s6OGv=7N{=DaQRQp499)V@SJ+5^4PwXRVFL-%b)zaC-;(A&6Ota@JXe)Jb0x9k;5(&S#amU>Vo<uB$xu@wIPEfj(|#7mK@=j#Q#F?mVZb#FFvB~tAVUSSxJ6|#@oVY_#4U%R7Cq?8VcBqMDE4?N5}?R>3I8CeJIECnwMw@2fuc}OP{At6~I_Q)s4l&DD3E$`=^;4m-C1O-qTK#y5cZc1^@ArTe#B-z!+g@si3m%O1L>=iB&M}Z)KOgR4Z<5>X(qKc*fYm9>89Z2I~q}StW2GeIcYVoq8B3Ju51F*#*62EjDu~1k7nR~R(dVs>H4KJ71{M>r(X1=6vYy#|dD3px3VXVLKns;vL07P)PNJ7DXK3IZwr<3d4N8*mGa2&G;OJBn&d_pBHU|o<(b=F+cbB$aP%vw);dd2dWTXY>#@x=)0K85c^DPb5}LDPDD-&rN<x)~NG-eP)VpZzc+2ikd>$c$@C{fo*{XqP9(9B{jEd8U#ENvwi#c(e$K=1boQ0r|`KY61jAu<(k!V87Gc4}i`b=1>Cxf_PImLm~GgBJyzWkJ>eK;PT<v<BcEM{Hp>4B96nh`Mzmk$`#I+7Fs_l$6LSjL6Tw;k)CC*FQ9q+G&@^%4WCaqlLSA%z8+RS6M-BZc~TE2l%9`70<fK4g}cD$mWiE()119Iaxw*>w!xsy(@{s@oKC8c0pE38^yNdytubC!l(QTD3&0pB02^f&c1_0=kU>?re2c0Nl+NLZM9T|;+70EUghU2qkAI-0m#EB@`Mh?U1vDjOpOJVNMWEf61(~Z4sgg=5WaMls_Rf=tlW^atwWHG;*INM>B(x%Rdcb~i%K`;kPPCsMCayvoC*-Tnr_v<tLhfbO^FUrqBx-0SGK_21FOaH$yl>MDp6l4E;D?DpyHyd3`7u;Vc09Rk1zTBgYwjE#-^-wCv=x~mdr;-w$hhvjvkMnqiHzKN#`@m{o%0fbAXf5X(;zO;Fm{CiYJS`8aFJcekSA9NW%_GOh>-IzD0G%%AQr<14Y>}C{$z>Xp!&UqLReS6jL8$f2`mQr<Lq;M=tt)oFQGjJrDeIg)veUlf(;lNaCQFNo2T?19`U<vSbOr<TWHPQMJm|^L0gH=Xkb8KBOp#s5PT`@f}X)R$|G{Nf*{)_U`i)-D@P6|OEpNC8jdf^V-KOOlm+Sfi0+I|j0-l^?9%;Np}<x6`^PgpHIllb?xMxjhDB&HDjnr-DTK+S956_H@?_sJrkHf*lvcqQN0x_QnOA8*y|_R89&{V@L|}lBGu(cmRHo!8BHF~1>{K*Kmj+yR5hdPR)eIoHMGr@n`*R6-$nxIeR6Xs?+$aiXg&%m@u9Ow3?BN?t@vHylX}cCrb{=-FTgGKqS~c0^)33*aui8x*d|{57U?+TR@CX+4{FIxUUmSFjk)%g$3QN(=9N^vbnE^iC#%OSuGZq5L_JJvl>3F_uc;<dwMBOX)Wq|hfDlyG~pu2rMI1S{6y_#MiLnB$f$zmKPZH)Y;I;R1h6hO6pcDRrN&ec<B^FHRaUi?Ma+KXzfpehR%$mAq$|GsAWmA3sT<k|;j-FRf5L5ebZY8q}?n*=GFS#i``l)^$s5qeufOb=;W=4Gs%#P()y3!k^nx8>NXZWm$Eg*LFM?zSWyW07wr<h}H=@YWX|R-FaLUU88bVxdn-iay9Y1+LtuP!1PD(#@sG#aimJ2&NEQ_J0=Ak*d2He}66M;+_PT<^!D-Hvq+OWli$%{({A6`tIJ1h!&RUy9^@7K8Li?_2jNFdZ**aSy(rWaL@HPu2xK%HT&{dlrk$6x7$h~8am-sE*4!s+MjA<i8aa`+v@TI(kwpUg#6IqQOei|)BE<O`QMI!4pL3c<rU*-k$ssFWvk*YVpG+t!T3JWHh{(oper*M9B~n#4*e#t^n2DEKoBu(hFTVZzcA6WhpBtAJ9VzGv5jfN|7X*aIJAP=9)}puZK2bxo=ToQ2_(_W_?2ZW$go`^Gi$M%|Hbo2PIR9Zrs&zvtXkc0;<;o@6%9uQR~%hYH1jy>>JAAS9gC^EPz85|F(PSriKG0Z>h>llbar7<C$VTsfFThKnIsqxH|^2@UfCF$zC`{(ojZBRPh*$Z^_&rl(P``f(uB(<Rl@Fja)wSeix!md?OoukEvF)dRGwNK7Q`EW;cij*!wQokVpI$e`LZv34_Dn!N?EfN)v4^$q*xX@%Ve=3nQN3xfjZnxE18Pk7c7gj)zg9&o=V>Zi>en!=CG>H&drr&R5DVTyFp=J1bfy>Ek@qd|Lmi0*sr8O##{-MyXsYqNC~DeM&4Q0%yE>1b3~N&nHpYfg&$t7E8*pB@ERdA5!B3uXu21*Eg;Bjbir`~AOoY4QZ1cNdQOF#Lg`$)PA)(~x)}DnO~s*g@^OPX2E;br%8-ZzS#6-%_p*F`(G-2=0O2%k`B>iQ5#u0q!I{pePD5BOa!%ta!5LRDs}|QrIWvXC6@A+xu73>93a)D+a7A|muC+%5#bH^;y4l(zk;`Q0-)gSu^d^5tIIL!qXRH_~Mtgw!-Y&xf#d{f<c07>J)B>TgG^^m`RLv<)P4UHpQ<+MUF{Zm-te}B0@eom}V)k1Xrh)!9@6Cc)5SCDol;z<WvES%YZzd*S?-s)TxWLkTE&(3;aSqa}*Au?O=}3Hn%~*zpEFY+y7wtX<i-+XB1HA8_Xd*nNgP_ja7Z~&a!n{#TScQF~Ulb|LgreVeeukwBSTKqeVd_C_%!yhK0if*f>=a`5v%L?7%J&rullLAVwS8V}1@dKJj)YK*sh<kJy<>vu8T50`!j@pxS4J8?Jr+PwV1UPeDh8c)A0zN~1+j~pH0-!9!$u7LV<6$2O~fD{%uV}!5wR*+TWub;?Z07)An^&U<pLS^t9&gdbo4vXh>&q|;vImvV3HC*M6;mN{j2MD9+WPg_E_gooG2n<<Q%q|eP|=;X0)`Soguc;R1R$V^5>Tu8RTwxZDK%`K_jM4EJ2aeUR@N}p)FiI(QGpH=yN`Ip2IAYLz)RV6#BL*>YP-=`7v$ItW*UcPjmQCKy08#?c~zP!?l`i2GNwlQ+T%tjR3O`$XzVYI6@PUvaE>4(v1aiNvw|dNnrl0L*}~)+vfUGwd2W2pmTukbH_sPCN3tg5D+d6B*3*$zGC5c#8{IbCJaSFcq{a@j2<0IbX~-FV!!=#V%dEsVu<OR$wN3>es}^D4Skg_@2x2rl*??d%)2qm(ThleNW;qKkfQitn9+R?SzK1oj0Q8MS<-gU;uaPhA%L&b=`j?ltpl$>{lXY*+!*;r;nABBZou8;K};c#v`>@+;N3!hSOzBe@V*G?T%Db8bW~)9rQLondR*gU4l@><SR)xwxr(YJUtL$#_OISLr6h|5yPA+F3#+HaZjVZ(racUVdIXp+ku>g^caTXEEe?%~ZgnJq09}QK<b{Yy6$F0t(xXs74l(Kjsa)lUG#2>-K>qMSSHDIsRHaI&`o5jfLJaY@WkDi5sAH98oh#Bmx$DMK92nmqX7rUIBudX=XZh2*G!L+Z1*4z-r)>D;Iw<nIs0T!s3|sDP{q^@z?HYp#8XDJ6&?5gX+B-oA{C%%EKuHC@%z@~qyo{j}+frUICyqwK_1j0|PzL?eHWG(nTfzv~hAkqvI-Vw*|FOiYrcYE*JOz_nT*H?3QWuv$7bwZot{;X*hbb2ZE)Gy+0CiqVLcHIQs_gbLiw|*2ymE98A$vQ<n&bbS94sc`3jc%S>_*yfBGH1|M0?+9<r_?P3-YPBd}>j2sTh0It|0ho#Efm*ra6(XyvtX`z?CA1I{(Pl!c~GUFVaWk@%K_k=;ss#u2>mqQ5f-o;?!FD0F-}eh*xLs)3K-3<{d>@+qUr)uH*!HwruOz?wC6R0S>*2?<2=R-vf(D{eo4F1>=k^fR+s4B5DQvSi)iv!`@KQ3NtQDM5C(w4hvd_{wZ-<$+}Ya2j7k0@q<KeX?;}tFb~PGiwY0_Af7gse?%mY>-s@_j*C?4IiNt_=sSQMQIssnoxMp*WYR;zlB6$}`B5s5?!zP8N#~iV6IZ9=t6XVw8@S}r_DA%=rIp1X%$-(e54f1C*V7YayBqWSZ~X423lnQ7j%LyBi}?~_WQlLQgDkbsRXE6Y#~0_t@5Z(aTPejgFR(-8Y^trR>I(K6)yg(I5O5$c;?w*@CBGl_Y7^K3MC@5Ea&B&wPYbuWYXbKJK>4?BGc@W)Cl5#Lg<Oc$_H6J%E}}On9ffBT@-<7pQP4uHv1VzP^0*a2-U6TzO+%jhgILYB;(P0TLlX?}lto<2A(-}{o+i7sh2H~Hhk$Mlj=uMo5?2$PmM4PYerfBEP}S6A?qyzslbB23zTEUsPWsXUQ3LtEeYg%0n5eMfD6;x?KvLLamZ}9ZQ@FA;!JfofqJugk*Je6##i#JWd0-asm}EtAf_oR(8F0J*#3vDSZ+uUgVX#^JQO6H+y9x4&>lkk=oMwWJp&cd*j5)|<>+&e{fMN??I-?qdN(i2hw59<f8w<XT0FnQO@dB|MnitC9ZDX=PUu6SE1eY{qOy?*+&~A2gvjIIS)tLLlX$JU{_MD3WJPEjpd$&n7Aj#R6!M<9#b2~S4=OxSA{n9I}Vs<alu4!OhA-_5Pr+bL7ZPLKiucXZRc0`0d#PFg}gaUNDa@`77dhlH@;OK@?kK@N-!Yf7V7V{T<@HCkdbum(jec%8^zNEVeg5!FnitzX~mJRS@0}yb}^az=RkKnc^fDZ5&1>!4tTM{QXR{x295lo`<RWgazFOzs;#Q=`0wF6_R$%x}Jl@X=4#xaSUPwC(2Vh(SMX_|#V!EW$5nueD9Oh`u1*8}ux4bVB7qHiN{cw^_!9ujqy?<_|%Ctk~g*<Jvb`1pJg(e>(q=^10;b!k-XG0Za3SC0;}lQ&!2FSvi{R929TbFs?>Rf1$3HizL8N8rX^!f*q14s6hd+Lwq1<{2JFiqhJpcrDDRoiB+`9kJEq&cuV?=G?v}bSn)u7S`sQzm#os<To=TektHYlPNO^x+oe99RnG(T7nGF6AhSojO;dY=#!B+b0`S(tP=Nozj?R|CJ_-JZB`kolvylZBz)>7gp{l$<DJo(Jn<pNM`2XFh?T)UM*`hjNhmRt{tzlw_oxq6XlI(eqCOGxrdP`WrK4!-ZzC^zGmUH&&~2nvCjhMDn&=5s<8mZqIelnI5qMG+9woI7KyzNcREk1CX#>A4F@;kk&EB*pcmijl@HH+;4_|fJ*-zNP@AEW$Q;%RmWR2|4s_Q!Xe$y6+T$pdw@r1AhJ1@&i69a+=W5h#g*My<YPjUOxs60d|5t8&cvQ7}#5OGv>Qykmhu7~I0RaGg%P{}zH<P(E8C3KVWh(=BUvWk<Mi_{=DUcw-qQUuU~3bXznBP@8}_NG+fmC&&|;L4#k5>xE{sEvd+$evmZ--YE&g0sQBBsSkg2l)Dbhz#1SH);pT+EdB<hF~Bjm85Io7+Y1fvi3=Lv&aX;1Qp~IQwH@g`Qs1B7sT<nGEgJ7mbCDC`-zK5V$Vwsnl+ooDiB<!BEh0eyiN&E(8yp#=t(ZbgyM`FDML*76OK4t39p>C@tMwo`HF(Xn`kMV+`aLtY`|F<xSSA6I?@P2>j41IHMOTum3_ZiLMnPI7Y|B?m*Y$*^yxMl8~Q#A0#ytonj@&PBSj<iAMvxeXFw_6#VXX!c}lKLDpti3S<J}*@7MP@F&o>FeMUX-TGPCcjl{kRoo<07w;&%}_1K1jv5LI;7gTRx##ebK@u|Or2CWXhcBO4X?1}RNZd&5W?8+p^@Uzur#%N=gc;NEn@Nw5sN5p!MfGy-N;hrJvPH~if&KtKm<;Hk$kzQZy-w)$q;=amp7a?|30tZKtpsQVX%Au@P`i~0rVEMw+J_uBu9S3!im(b`3AEp+#7_QD6l;ucCycnbrwlfE;`mwos6rrJ?*BwBf!rIWl5PK6(EP8Vq2USDY=mzQ};|&XlwB#eK7@)X->Ml2^Tl3)%QQm(cj8`E=KnQrqc%LGIjPb}mcZSR2`Vo$d5fi8U=`sQ3`YKQ;t+Ec($taRn!bK|{j!pNID+@f=Nh`(L{oT9<MQOj%+-Bs=%hA7&RwO3=WZWa*D7U|rH)OK}#rYacs?*IR10}u{^MM}I!Rt{mu<I#?jL`Hi_-Tkx<_r6-cXk>qW%G-TbWqAcl2SSv-Z0DB5uM3O3MK{l6bdz%C%v*j<j`rH=-Kpt3mJIkDqLhBF>9s8%rY_ZTKdmS1&a{7Z7s_-dS=;*&=FPqy=fU>T#;^3RvXY6x#3r9JtzHR8vdfv=&REnC-?$`fL0lnT&k1~9R8OKNjP{J=%v&M!C5u+cJNXNF(1TT-p5%M_wXwV6@?-t0l;AG;m>1Z44mPLuRbr<nHkqulLm7<6o~aN$zjrV;+@O4UCP0G=N6b0^Gvh(V{*b(O{;YJTlm6nBTye2Ef}XJR{nd0s#k%-Ff%bF;Dlsll0oL_>(XJ8&tF0ft9*HP5wzEZ?#nL?(yJj1V_%faNAf|+62ZA*{_Up5KVNX6+9t0T?5RmnS~EMyJ<+$lBcOmiq8QWAM-nSx-v>;~^?S!uwOHRl@>TZ&Uns=4YogH&=lo!tK;7B02AE^eR|X)kXcAhyXG)p@W4(k-opjy}FYHchUSxjQ`F?4$26FP}?ZvQJ8N?MO7{b0V+AFPPprOnx*$~nOd=@PUCV-E_h!Bf=Z@84!$42NXo4b$Y2%Jdc84lO-#v=WE##_S@F(PZIiK0}NQtm3e)12esTGj9c>Uikauc~ouKgMfpW8gn@t2!1@U|X-s_tr?2Ca|~mh%+oCpFfVVtS3PxYDit042TDS+dVjla?6|98>p_i>3$(5iNT2@+Xc<}TBz=5@2_m=<;Jb$(n>N>tSh|cnj4}nfT^O%u0AKM<ZgS7AnA%88sU0L&-gIX;t|JoU7!R4^b!%DQ~Q8M3Plf2|3Gtg{{dtdRN0fHi>I=TqM>uS1I-c+0r+Q1STgb;z)M&=5>+Aso#x{9*%tD>_s(i<qb0arhPsuczsOhyg@QjyT)(!T4lf=|Ri$+Q?dxY8ZIayNC>o@DtvpaVf7qR5l;%Ve3@XH6qGgl}6$tZpZ2rdKYG<%$<^R;eOR&hggMDWVw+UVYP|L3@*w`GxtFue2tg*leqiTUpJX7t%I94#scU`9td!T9@5(i-f(GdYs%gImV7(t_&w3pgt8XsAsfZ)9_d*n5KCln+PdZ2Y$eA(}%3#Vd3VZ&Gbl1nxlLHi0NmVAK9`A9uNv^S29j@_V`vBO1r7Z*zk2*55Prpz6%a8XF${3soUWL>>Ejg!FMe#Cm@{%p@U<OG#}M5gir1@u8Pa%b=wa?<yz{$sX*X6hc0aCDJL{gAbv`D+m>q!?(9O@_rmsUH0JQ=ONbvBZN)=Qsoi`<c%y4DaEuZ2rxytfjE)*EogJiif5a<x5QRW>q!QFKw1@S49zR*{#1akNCMqz|_lr&wO+*L*wPt=cYjSgFwa06xjFQz^yDZ!M!t1EPtMBvd$Z?Z$^J5BU}ZLMOQM=?b|5V+qa?t7Fe0Zx4WTvmGx$;7^^n|$$3agXIkM93ll$k#ZIaH_G_mC;)Tq#gg-IAr$Y4N3?$ZD<u<|T)q6|Tj^5`^lh=|Eaolk#YK*z#MT_7=(^t8QsBoA@b^(xo&f3cbAt)@b5A!mH!CC2d;2!&jYG3Y>WrvIy+tNS57c0bS6LrrL11(5vxjHLa>m_SFZC#3WFsjfCvA7@WI2ouPu*k&eTiY5||HpDd@Z16!k3c>Rgf6aRs#6M7%kSw!u3wXSF6;J~mV9Y1Bb^+f{Uq-ZY=#YY?jA_b3Z7nm^wgu>){{)_#xRn(_ldgQ10T&}?Mrwp(S7UGJE%mc>WQ<3(Y}PiSR}7c*2p-Mf?!m@SY%%(pYl3yC}mth%u-WQdS@yr0AmwQASi?U;~R8#9vd3ou%ju(Qe!WyB=d?Wij_Mx6cqNK0{TA0L046b4Le+_)a;g!ZT4OQzV+(gFvJPcgr`o4Qw-M|q*BrS9#B_)&AHRReZ}Ca`Q7E@-oFww5&+~Q^gl5aFG`v<|5t6)_SKT{ACliC3xcicTiPm(RhK02*cO=#mSM;tv_S-B<kT9dkz<MVy5jt$pj8P9%xIq=%w5(ns!wq-wBWM|!;;RdaD1o;+i-qeP?^#r^zFo7-}Hq;-Jwzaw~?fO9XkI6FnS*zPWozz9}Uc0O!_wF=udTRS?lgh30x64kKM%jg59O3n%Zz28x+H99)TIH383IP6T?+0-}l;3N<x;oBcfyn4j>|+azhQBZmh4$GpUz^UMkrq*cN$CFFzGb4EQ?|tGtx&#<q_XoiX94VysjBQqva)BkGG)tf^N^HcKn?m$NjlUwU>t1MxOdWZGsa!Ne}cC8AxT<X4z}PKbmJ-7{}NS}|M-q9>`ix!aT2H){#VjXS<ug+4&6@TX2AwlC=}oC7o@na$93q@{*C8iE9Qz|cNGsj`NN@gBl5+svgb)+9_CgWtP~#T_&Fa{!<(-MzGEKU`I0gYBo7qCf;@I+3e~O>jLYUX(W@bv4{x>DGASG~f?{(Ey3?u?Gu-dZMz-o7SXFnud0t8@mW0bzOS-u3B14h^Ccw*?b$1Vf5)nt1V?3LnHc_oCPTR*k0rj?Lkiy4|JS703zEX<q&&xccW|{O&uTZH_K*{$q7U>@QF6EC2TIH^6W=HHL1zPY%-TzM3}&i@!~jURFCJ$FY9JTPkLHNY852Sea(SIh)Hev9p^0XLjtUD5GMg9Xp=S_ea*b9W`X~z+d)ltPPhT|S$J@dw~1P;rm98xRF)AZ!hONQq2!<hi3-&lJLQBNg^E2Jpf8}#4OE>XPiWkn1e1nA5D#D21kohZ)rA3SWZZ@2SGh2PRd!|SvgK&CoCs9~MLF^3e_$eMH&NI@csE_{FkCt8ooK?v3YkWvDSge9B_~-oiE_<3BcY_L0*f#T_N+JHJs>1}yMS*chkZSihdCO0#oSl=d-o5Q?w<VMiW2a=DS>)NfY({t6n)HI?3-GByBNVf3m-ch!z5^;{2{&CyO5$B-j!{SX#dwyk8Z~~hvcuZ)8j@IXIzz;$9Tk_f>7TEI&)1DWQ0ehVlhCZQ7~Xw3pw{wyGNj4H7HUlffzsa_Xjh8t<h``X4T=ya2$pC2FxG=AD|H9`r2lfS5ITDNkirehzVGt!Hl2<;p*sF;a%P8z~Iqb#a_PNLxv5+4O%d>roW<K6|p&S!;?}2T!zZ;sbqC5v`+K9tyNQCwT~;_1i9zf$t{E!<d7$57k(BlO~O!1^>Dw{^W)S(`AZ5tjSs$hL~}`){cC+Twzd_2u4uMoz5N5GYA8yGf!b~K4D6*FU_*3t0wtl%2GQ88p|90^juidUu43)3n9{3|K8H-2<9xxY5E`GY&NlbK;HBt9=pq=V<}B7w2RQHKmk4gx1D<Bm!Ll60rHJD!6cf^oF$QT4htTUuHAWKQA3q~lL^dBaJ@{dg@M{mk0J!dSvKrXWly<@12pK$iBfvt7u`Kke475POjS~z-OX$_fge<$YYNSNN)c7H!#qbw&Ot(;nZtEh8E1M=E*~)jZt?yKyR_X)nsD>%`-<K{US)(1);I31FS$u7VyEhh|^HS7%Ha~&FINEZfSGU1ohGCx>KWYz^vj9pWtaP8T#04d7#l@#(ODF~1DiuUr9HaeWpQ3RHb>w!5rjo#bIc5J`2LhsmfX>-=818LlJl<NB!2}qJM^~;FnCFR_#pzpWC}YR!Y-Tv`{U5eRT|@T%2Da9O*Ls$d=(_QaHf#w8=U6$hOpp%(xlx9-VL-fBhssGNA4A`=WMuUS9a(n1+%?8;g*1AQVj>Ko)7UJiSG)SMT5--dr1hm1<VPHm#}q0FAKy+o+<Hc6ff))EvV*TpfH)5(h`^3I<HF#UV3Gf&0X{@9+ysZ{kE&vYu)~Up*P<5k<RG~&S(n7GR6`(sW3eybRysg6a5Mvat4Sm+608}Lr`K)ykse;Qh^3Y2Ak$A0pY#3Z)K89pNRl_$pYjXxUsf({35pJ+rIv%;@c~+%_7XK}Iw)l?7&P@AWC!?mb}E<l!%1m69=b$|h>y9L1Ou6Sgy0;i<bH=@a5{oxgiN2)XsK(Yc6(@4?1cn?vay6YGVUu}I6nv>*r)oTHKT2EvqH*$*Zg%n>iBIaE#$1+(!+3S=)Jd`b}xgwsU=@Z$%*4kb{FSgVbM918vk_@E06-WjVc^7ixDE1)V{N^k}olue&s-cUC#vNd7L{*_^5y$4qs?CLS8PLNxNSoyV4^Ee!o`a{mskrJ>XFqKG=W!x2EPPLbmzMTvZB=d~|_8u1=qgHa(m;XJmD)j)91V{4`mwz|wgdukPiXjS8&6laQ2r`xRkSd1Uu3+SE(zvf^12p`909TaRjU6Y%*y6@BjmukfV-FS664z2#9cbMp#FY8_N%>r=JaaNI~Q2cxxbkf0w~p=M5;&shvciPHh&`fjI>&*)MAka32}`Oqy^--S1_a9nmujyt)I%hrX63dKE5qrR;lkoz+}PKIAW3+^&F_WK4so5b_ciFeNP(XLh+vbULU<OAx}86mmTV0Hs~kb^>Lf-ORSK?_61lOCSg*OR=K2vi(={CZJ}<a1;KZ<6=I;%Tr}c#t@=cB2joC|-L6R$Flota>k$w5Js6b3^A2?_};@V#dgkLx`pp`!CEvW9~B6CFci{La!ZcYlC2gRs%#4yM7}&iQ^W(PLFm&cx$ZN^Nx4e9Xq`*c7pxq4#%f>l`#z`n2TL8sFy*-{FTHRb1WEWu3}l8Rsb2tfk8j)kzS;YzO%nVI#w^+3+XZkG8a8XIw|vHK@YOM#3yq>gaNQzqP@9Ux)a2@>HkN*{v11?aEw2K5}o2z-&YUM72>I3G;vT_U?l$U03&y&9eD1~)3Co4lGe5Mb`_29lxQW@S8N)(zEdo9oUy;drPCr>v$0Av21O|e(Cmpvb*^1QqXTvVuheL@vT>3_Jweb4k^_NI@qSunBdjx%bred+@$4;NmiS~NC1x-}UF|->Oax!`hmz6f8fsGY<VVZz>dXS^;{<XW#<{R-&#Ol;xg&=mZJq@uA7G+h6uBOuC$=hxfIiA+W;d|ltR{iU^x7cI?fHb0saaNh3ORx`;ZLgI2xDsD@lCR!SP{@SL`@n|_;vh&M2mbb8^|+Wnn7`R{c%L}#n)|%*>PbIPL>O)iE45Yi1Q4?Fd!)Z-jk*P$GQW2{RKFFx-dGAESmAmt(cr-LzhE`9c3}e1&&d|z!D$uwq4nYk75mg4SQoF>>rW{DGx`%){=_s+k9J`9I|51k=fN=b@e-h&lj-_=aNZZ`?B)9UZ@WyX4dVd2n={-IQqZWln8-_7JsynLtW3x^cvp!>FU$7kV~?Y7*1{G$D_Y0vGD4dihc1qqJr9@kYR3xad+&6Y~Ixwd7rY|%`mE>G`Ef%lEPX|b9X38siKwdpOu|L1R>8ibmz@N#ljuY6yJoXCyy4|k=NA7dO&c|3LM;Tn~jlc;<&z5b&i7BirycaX`S$ZMQHqhkq7qW0=9gC27&i@ps31N=A0`9>?u!|(k%im(47cMVV<8vo}#e`I*ieaXL`7`7ZXaVwy_jo?$?K&P3bqcsTsIJonL#53a7tGS7B?*0g+271y`-8x(bl-uIEa4-3RPe;RoebVl^#$gLqgmKML<#D(yXD-`z1QB9yO9vt9H_)1XVP0>O??Mk2q3AW*R;w3Y*R*EC?(Q6`>V1d3A2Yiq+@=^8V%#X5&v{z*g}l8i%%@Sa=A=7+~`=T=CTiesG71`TwUv9!2zw?eXXYF)Zp@%S{f;G)f7lRegIsoa3(u&l7a8H`3^odnm25nM8keFUCVPzaDs0wiC^E+rFEq(98NBwUSJerB>*Fhy1pIm&bKCUP+GKvyq(-;KTk;ld)byu!+>DOJxM^A>2BZdKry&Qt<i4fbhyi+Z)jfT*Pib>%s^FFUt(74+_QhFK?F!=*91`pC*h(yAaui<eft6(<Kx2h?Z8G=i!zneQNK*<jf3c*9N*T_5E7rwZ2++o6NA_cv849w)hh=)~gKu1khJFI*U=+Y1+N1vySg7Ha=FYN7^N^HiZssp~`g(oe=qHwVGLObUzGflHrZU>=E~&3cFSyql~eCx6v(KriXy=)%$27~$@VtsTbdS1ghDx(0k@xf$5`h&;oX(iJCRzaiT2APE@u6t3X)7#Mjg?c*pn4ND+y;P1hpV3MM~<RnRgX5c6uAZSeg{J*p3vsT)T<2el|GH=&+mxr|s>ML#AKE@dT_+c1_X8wt*MHM8^$f@5`fl&Qd=^2@~#U%~;bcda1cUpi(J;NA9Xf~O+5j3D{46cU4-;BY=-F9$F`&v#{-B9VMQP6}1Pi4gbYnVsdgsfe+0NJ8|p=gmo6!%dc+H6<N6}M_idcH2+jK4C%c&$2(5~Kl!Hp~PB5VJcRE~@V^ET#aGG!oJT{&OD+QIIubralB&J3jlTVBc3BK`w+H2*MUQ5gmle0<cNg*BrM74C8{Lw}>gm)1^FAg<lAHN%Dc$AZK@o5LC0YV@m;s;f)-srkRY6NM4Q0+BL~4>7{<rve@cYuNqgw$7842=vUpac9CVcI)Rgoj=7?oLDrVQJsJ_ycbT@j+f5o#=9We#p1KP4Xp$x)ALv^ZDLRg8R~+SoHepvtvV>c2E6SpoW6(GU2BY7JxJN;zM<N!w1ss=*uDAWfx|nHgn@C;?cv(yPp~9=NlvyRp<st8pS<#F8Wz1h+MiMJ1@B1ePXWn6K4ITZPWKH>~7!fwf%JB4he;Pn>(C}0TF0_Ej9Lu7gWEn^Y?-99_#LTWsb3M;2+NkKSAhA5HAAJFKvsTOnwkM2eVMV1FWeYM1x!5JPMicH#x<(d-s~QlhAy)W|)qq_v&RX{bX_P}sAnv{!B>zL$Ql$6HK@_p}S1?mJ0V)KlAnrd8HQhkV0~`k5HXSqeV<bc{$gx#$<MCvsstVkOaZD2~A`iJ2WlKlsSPHHs``2@BqGfiU0<<cMNNq3@&W<CkuTIu3J9xRK{#l<iZMbz(Tis}-Jr6_sdWg;Q5Nxp#eSuX<)8*@5_-T5a8B_XRhv2Dkt5cC*0gwQbP!MET%b^>|sGdga>tE5HkxLE80~UJ3DuqC16S1QGK$NbzZRBQzRBIV3ve$^+Gif7aUnRMC85a8QMbo4Gkcw}lLRmMc={_Q?V{tNKun<3Sxq$4!aIQPuyOi6dF}jnFEFjOXVmM`-6mMev;fl+0cQhMXPPB86qP!bT-&{HhYe^TIMIHPeB+}kgxSbTF`y^TLytW!$z_Veg<O{5}YkiRx`aE<}lyGUgKiz)y@*V{?Mv;&VC`gcmEM=Wx(^d?iA2=C<kEA;nlot&h^bLqbLVsV}^QpnIpYl?UmRB!deR#MzD7r|YkkFq)ZaTjMBqXhs6gQU@YLYek$O|#B{hyXUa@HYXL;ZMwmc$Jkv_yN2wW7lc$$um#Dal2*<7N7izWD!HG5Z;5sep%pTnG{#N<=d$b}mNKL#YF$Q3;ds-t>m@F77~26f2Lg?8>7-we+HZ(nxy}Oh?Nl;kkIZQ3<D|qW`9aLJqd&Sa7lI+qq~ALflxJbS^@o82k$;Q(&^%*O7#?@U(Dq>|gXn4OOFmgRHBoamcyQVz`-;>%kp{b|Z9w0Xj-h4mkj^r~@3dRV-zHRcw5)CtxhbsQvc$|393KDaJ_1ZdxFM|9|-|k|0t_nNo@j$utA(ZiT8UC{%>h0M`K80KHd3NZI<AL2<p*P)Q|gCe_TA?oXpb3ME|-x}dWrLJ23Ovy-9G!BJpa0<keB0@nipu)m@NU;?xZ0*2<PI6Rco0ARLm)1!3O>Zsvs48!^{48xvMjt%+aos^W6SOiX|?PO9>A{>wv<>?szS<1N7+2KEDi`7tCIF||IvNe-xe3*=s^>M~>k!7u2ubx0S@t)`8u`H1Ipl77Tcc)P<oUeXtt>k20nRzC=G?kcpOoVl8V%P<%*oBDHSW5!E*}3fUj_J=xj3&!W)|RO$QE=2=0x6L+B<LVLdMcmp^RvU)u}e+*`O!p8UXrEf$fZ#nku<U-FDqokb4sOZ0#0e8a&LD_3+ikvDD>fQ8KXx}ZCmt@4hEqA_3GW-%giSDC^$D-&al92srJZT+Q@bzDk4qvVGjqQ4|Yl6-*zIG4@stxR2(d?%GOVO$h9e4P3mX!Pw(Ya{cOGlRLBmpg$585N(|S8_?=-!lnDus7kI^no*>|kFcBikNGFt<7<a;l5G>_umSAlKnF2P;3)FuD&BPc_>;(_s^Kl6a{gAp04$9X``=An4uC3_K;!K4k)#gt65)rX5t7N4jL0Oq~7Rp0Gu~=48>c-gsad1qvR_nG=R&A}d_FgplXGhr2!LT^`E-CBi0|}$-cNDfC2ssHmL@Qb~QZ)n{NgfFXhK9za<AFG>YL*ug68iA3F{U^=GBywSw>1&YhA;Od(oU;I-VbFUh%H?{-CyeImrJMQ$?hahM_o{t3E}J)XDxYmY51hSi_D4T;^ZQKK5gUU1#K1Nx{6%*0*<VRQuX@y$f!af4~Kz|f{zBA4U<Tt37?LB^c*XT$*|ok^DsswMa3gUl+rPAbT-}wrPPsy!1^`;TxP)AbOnJvmex*!j1YrOhk_1-Tt6F5>};f}2<I&HRgN^;wpM#u(<!T*$yBS`x{+YAY%Ltyr^@24_XhYvZu$<x9JRnX6cZDawL&;chj(<MEtkcurq!yd9vMbwmK|9-uV$tuv&VJ1?!U2NKfi}Kn@4>2=#5j``*+-bIX$&)Al{NUf9yp~X4y{{X3gH+Bn>y5lv_;q66d(`BDD<Rt(pUp(?Ho@M^$~_8j%pJM7lRm0tg5Iqc8vz7?KDj!gw?iiIOZ#bAB)vRXiJqBSDLo-lY2*GBS}rs$d*8sFSS2S{WZpCp5<oZ%QoWS8a&I8`yVS>A-IPA!}Q1?MaYJx$lUP89X6^ZL=$#>X5o)O=QRwj2DL!+I`)exu1~jUOo@-o!VcEfdtz>VaDZs49=G#B(_@bA=)`3qzkDO&L-1*KdwbRZ$nvvsz3*Jzf~SFD`(cLOI(RAz4mm~@2T>4T`8Lw2*pI9q@x{LQn>M?vMtYVFA)>$-atSBhOdL)=NTaSDKYEN@-q%)b00HAU`JzwbIoN0ztUAJ(*!Ekf`B{-a3F&jYAB3|593~HX@1N<0vtM+V!Rge0KT+WL8otLTH1L9q7L%dQUPA<msx-$x1A@FkmT4!x)S<IP?DAJ^yFfxRgd-nQ*-+k<C!ox5>gc(Z|ln#uC*T7gJR(3=PqdYAFrWsOBfUN)5mX^qsd(Rrl5RAM%|N^AHv^xnAaaC-v2Vrk+eQ^*6U1+KgcE8DS<le3ix{<tIkurt7b`NX~XYzwF?D<UZrqXomMG_IRyLu2w?lL-JHrcQCZVk2e1-b+(VCn$|D3cT?jdg?_u>pU^GSomtg@U4L1+45|1k-$~m{~vTqKL-i(hh$)e~~FXbe!Di-LDt&hBPie&kL$I+nt{v&Ro>(-x?f~(gt`ZObmymWC<Q&|o#OgZfaSe#HYwVvxs7NeWC`a-UA(lZRUE*o3~gda@&{QYNr^a-pb@>L_lCm*|82mn@#u&~wqms;xf<{zx~fX$)SsDdXjA;$mP%EiDjZ~HCGo{f|jDo$A3OGS4zYc_vTLXsLVdjZd>!=yC&-wR3jve($`&hhJmMybuSE!U-~EgJTdNZ!A*S}vm0+l?=yozSUz8k<j=1sOBbD)1bsO5~mQBkQE`C}-5%^C8;B{8Fd|(~B9?oh`ixumT6?5*JbUlmsMfPI6zrjbq)e@zE-d!%0LU0O(w{lqPvh!C(69o%~vSCL`a#3)QMe{DBSTKB}XKr+Z)bI)*sifFBQxPEbxa@zS(BCZEtIc><mZnN8AIA4Bv=F1PH(8L7Ls^pZbvwPMc6wKkjVK56adM|)#zN42RE^8ADf*dFQyPAuSBBs9fp`#{!b*8?MlrVrX$fEQ;y`*d-h2DwYd)FyeNWapGJw8NZl*6%#;bOG6ZCz(AT{yb5h9zm(@P(gV6*a9tQ9ilWfVOQ~2POy2<kO;M&$26cnc|tq30!Gw%h<j`vkfKh6(#BS173^Sx*t2Wl!9mU*ENs2;o;kXNjyP$_4Iq`;bL9;uQou)I@7Mq=_=#9Lw&4&>t|OO4`~8f$uarXSqoq0p7&;`i(jUVn7DfSQ6eE8d-~24yq_2Wl+jq_1nnFYIh9k?8oZOUc=pXUCh9>vqj;DlC2`ud)mp;*+FrBH12U(5&Fy;~y2H}pCLKVG^f&iJ}e*^T=nm33Ne+w>Mi6*fK8q8xYGSxD3s_!7;XHqG@E)(d@KVL%t{RW0G6e^M><TnM17uFv(6M76g`(rAX=5ERfr@+z#p~?`LzmJWbArSMSt)pcN;DD|q85?G#SMA`piLMZd-lqNE!CAYkj(M`Bfuz{v?s)5SCgtj>)CRLFl@xa=aN>#s7QUl~TRBTUcoOs8lVgPi=v%)J9dTI?wFqhraMF_`;O?0KZs(^@N7lXW`DS~wfv6?U=v#*=d-M($+mt7A`%z@g$6=6rskjtFK7Y31I>LVrKPit&S^y%k%t-%bNX2{F$Fx{tR;5kYBNtEpLrWTC6Sf2-6&3IjTL$Oj-p!KKnjXjL42Nh|VwZ{GE7C}!?So&abxMN?HZ8O&0mX`C#lkGC3aEk+107m_4uF+BgQ#RqQR2Qb_6?k1Sdw-226C9eRrHdCWm9+0uN4wAXp*_>P4_n#<1DeBNu*fJF+m4ccy7Lb6^s(IDyx>`PymL{+vG4HE8|7(q00<M|JZGV%*=CPZDw)Sm~#-ga3P5U26Qi+t`Vwc%Fglui?!A9wRHG)IvY4a?6nf6+6Q^w<(+R**khX{qx<ER?HJU6l^I+^VLX6Gu|6U}qC-?{0Gh9&Fk|>X=50}AOBn*_`Ezl=dIny*Mu0*n>#|$cSPdy-LYtzmRx9c?CF+A&byyNfH3Ih)Ik0E5qE9}fZZkJjzx0x*sCf79hVkZsUSVL=a+^Ifo<OsE#_sVDbon`_aqu!np5Z63C3SSD2Kn?CXheH_WbW(Y{5d+5=Y5cJr_LfB^^w9cN<=M;#PO!}XB;I7`qiczl5uJowD?x?JF_Y9#57AN{;_i#u1N_GoZrqs%Q+7o=9OYJQ-K2MoO%33ut5!(SfPYt(`AAnEZ!EsZp`Gy@uteFf^)lZ*Bkx?0#eawE|OrkR%MFCNz53s#OKRFpbXqc6$3?<Uvcj7hRnf4lr2e%E}yTa>ll-k41Tu3iA}#Quc8YYxe|kXT%5F%baa-=<`d+n0zrqGo>lV`iOCVJAmA;wU<Fdh!+q{`Ra^>xytnKEEN^tFH%;Z+pIUI}HD$Y&iVEbA{c|a=eR>Z7GQyqTfJ|N{E8~K0aq6*c8@ZyME2k<P<R%c7K#~P%l#6V-Dq!%i?P0)Klci?hP-@5z$<KS01eQn!_z=Fo%xcD8vyIC{1PU##Be%_+`VOO0#Y(c8qQ8V5^;dFyZYWSD%FdK-h_6_r-=)Wox;q~h6U^~jF<!+c<_BZl+MrS<CT?+G1RdLUn4^5o&Lg)@)c3#^6(=XMY8{Fe2Z}n^RS+sOuNs1l+~<vGZlw~9W4u-YQF5UvVVxuAonZb8A?ri3P^Mz}3uXT*zS-kcvDrndFX>SfN#d5YkB%@Ix{7F9fGJ~9hdBt=j{&!<^yAulRnDN&lb}<roiuQ?Y4N+qxvV(_Oo@Pi*O5kf-|-tf`l}znDi4-4Jb`W`kU&!6?7_hkH#+<O_OJ9c@V8Y0wzT5m7cd&KYM^6AD+l)1S#vWrtZh!W;U3}&QKaF(!j(GM2Z)#Q^f9@P9)n6l*)WGg#*a3{!w7qPdd#kiI|i)~X4GmT+KM8n6aGthQKu(&ij%2JQ6`f<+L2uCiKuA>!j5G^bYh`WiP`DmCMr`ZYgRN^T}<>?E6t^b2bP`)gorQn5|*AJm;2KqNt)7#OBX~W)R(XUfZN@R>K%-aGCO<0wtf?ylLxoJ39l_c2gYI+`wKG(9^mYPd&eVRonFVwKD|SD!>)P_aW(h1S%EI!%VurRMfOm`BH-TQ&DP|x;ef)?sA)3wUD5Ia%zMyX=D#)7k3w_HL{^i|_26bF5q63$Fa`PB81}<26XSZmFBHy)$SpVYX#4Bzidky|h&<C>*0-y>2H_N=wJTn!l+8{SaOpD7r3d2yX|?``eP-dg4hOM?g6Zs798TCD<N0uM>A5jbkloD`=Tt(1UB>J)GLC#4n-h2Uu<`igb{&RvdXzN-Djv~Ty#_?Sr4&`v;<1uXED!5f@&_K6+?y2^NGkE2m15IB(`KXkOhI&0Y_iyiAensr4aju(;`bF-H~fVrrVb{z4_teWKnQ_~FIY!ZIzAZe@_SxaW$-TYmLay8UwvMdqg<!}!PL4i_FF!`%%3@0{`baP1gDM%KcA^dy8$t*OH9r4evn-caPiVP^Cp(MNg(b+O2FkTUat3g$;*5mv9MJkC}Y@h*o(IB)7;tEwg-e&N=%5z{78UQ1JrNyyu8^;vwtNgAoB#8CH0j+Wd@k{BTREXNv(P_p?GJ1gg+vtEPdwQlztANFA%`~J$IzJ=Yee@^Bakm14sucK3=TpCB$oTroX3`MCpssVmEa1@8dlev-{?a^T->@u-5oql-dS%aP+(FOThJw4wiElx`hbjCsK5f<3B~y@zHv^jS9PhQmLzK!e5$JI3;ftCitR~R)=vBL{f~JJ}6$TkNzb;Ingp05hW!x#c?4Ch=s@)6T1No*X6nu0YZpisjrNVO9e)>j1UK{51VrZ2R12Dnu)eL2SnxL>`UTYTuR{)4pKY<2MwzK>Bhv``e6~jPTA6?Ma|k(Sx<5PgPgV6GUjF=z=t0RgzT+&Qcbv5%kAE3K1C(FUf{ZSYXK_o8CX7oZce|`H`nPm+>-M*g^Gl}U?wr>m`ZECBMU%vVzqEtC{IWX=lK~!*K-W#vbk97LzljY6#voEtOCQAADFq|S(!3|wq=iZ6qw=78t><3BCE@tTl!>{4NWb58Pud3nYJJ-w-6i%Xr{2PTp8+1Deo31R0ageY<~dC*2j@DG&AA`dUKyZ6S((WN&5V@`W0oUr%nd&5$sjWGBmh!#g=~m{akq<n|@{E85JiGEH`gBFz49<e0dEz=QU~3eUR-n9!W{ed5eaC=DfW!xo^(PO6|0dOipU#Y&GxII%Co(wZ#^gQpQylTeZ~#e`7ws-_=B-pDCQ4v)VE!sgBi<y9@SG5ACIY!nz7E(k=gaD1Fr}$>QZz{?JYwMj%8nnj6edvDHbEH5d^YUU*`7Ws^lPD{TBG*&RJ6NGjZ^=0SOyi9Y!LDH@3kY<0&<_beE&Q;d|QywYVh$Rb{*YtNewvNEjEYaVsWDMi(J5pAeeD6sTyLXa7{yiyuKeToGV*n8M&>dOqUo)uF#FwCEgf&&Rf<x69`=*gfdfpkCJ^)#Hk2v-pD2A~M6%OuOpYNtVll6y++)Vm7P;@n2LW}<)pu|0{FUq&hrNGA_800y)k+~*3PG2Y9}@`TWLOf+>!-OOIIBgCG><0J_&?v9pX7Pd)m{{15C&`R<&AI!e7&p@h#5m5|E?Qqwhh9T)@S&e++@sI=TN7ysSAj!3T{zewYF854DQ(%T-ge?kWxD4D&#eRoJy?(0{ppLh=`u&YDkQ>v1H^QAhGNA(VBSkQ@OKGcnlAVC%v*{Pop6v>1N%uNb_4yLjqKvO`sI)ASvmqYpH&m|?B3vYFQJUuHXi)3)brhty0DT^QHGC0s6T7p{N^)`;{IB6N@yB5_1cY^sjNq4M^OoR!DI@K$Fo4&;Gy6MIvU@4`4wjV1QzL&^#Rw~|83vOHuiu$Yf|yEQGZl6Uk|5iqX=1)=0Kg#I?lX1muBS2f;yfEgsNbmdf&*#>m@-CCgCUNve2fAv#Z28O35Ca#jJb+(YSinmBW_VXf9P(7ikdEBh!|XNmX{jn1gZKI!z_%Q^Cn__{RN*tn&ahCQ<%(bgoHYBT-wdQVVMk|nQ3tTVv#YE6sW-z>#eeKM*6W+X7d@>mpXp__T*uRt_<0EklajA8a5HQmD{LsIwlvoZ^?|(AMk*CK|mL)*Z$4aouhMh#;_=evK`#10wz@UMW?c2t1I&bM=xCKV|?T-6_G0O!MyobJx}?v9?cLQM@VG4jI(8>*p6j<cJ}BdOlGW$0IsXGj&Fl49LL)(e?ADL;hUh`dTMrP&mVQVN5wsIhEa6NR32CZGp8jl)3xHSo=M5bP~cc}B=y-eK@$Rwg8YmF8hLyhmS0vB556|`AeqCrxFF6F0L>#}S)O>jfI@po9`d4k(>Xhe5r1zMM7r)J{q?Sf0cagB2Oj=hsX-8Vm3Q*rd!>gLLy+)&(@xcW(109cidU2f_8TLjCf=<iVRc2zOi6HO-NicQj%|cHJHOU?O`K70UinAi{@suyG}N|nmi0o2?sq(kuhwNH8j$<3WawYjoF#czHE(CO3p4=t)N>CnQ<z~2Co}Asy=6X|tcIS;y-$>MY*0JIQ|JbC&qEJ!?2HwFa#U-^sLqh&VmX$V$_pxwZ!M5@h{OOJNR{X0w?7;-9vkOTo-T$O2(042FN>1G+#r`JD1ZZSHjhEqx0*gcgZFmjvW7{Qy{P^b5=wFd-O?c_hAB<p<1U_gxj?$WNq`uyt714&`7PCVCQ>BdQh6<M@Mz;fKAFtNx@eX|Xl6unJA7daL%#XqtgfF<RN(#C1PZsL-hF`@#a51T3>q@Ir+zXKcJ>$u7Wa!o*1Y~yBOg>}Mry0mX&8u3MYOEbmZuz_zNdU9){&j?BTVJQ*wF$jYoqS(-c)SH7myPNE!Cn`Rq3eCqQ{g&Il3C9F+!J#`D0CHT7uSE0eI;Gv2=*VP=ykm-b#%C*I;Ru8iZC%Q~rwWtJfn>{sv_ekEeadbZ^}V^cgDao*GU;oYRDg`m2xSl-Asvp7A}_b4JtHMk7!t8960;W=m>6CY^e7a$trL1%IzN@XTqCbnYJ-Wmkns{eux66v)JvTmXYEqlJVKn&HntbOQx%M?=JkfGrHg6z}&Xx8sjEqmJMXql1dsMN%tBP#V@{MAF;Q$40gyhLJVeVqFtc60g<0uACU_u2m<QT2QxH-T5z?@pswsXqvr$^{_>384i+$mUgfLqQ2YK!Z9<DK5YaFvkzGMARQo=*yUC0<^c<?DWzP@m`?F*73&*DQS_>-@V%9gWrNBg)2ZdaDFw_~bOFGAdUb8YqVl8zohcz#eBrSK;P&CNL~f=6GCISrFU(~PWj`B6bc<MOs8%%@ZkHdq+m}lyi2dg`AsMfk{&k{Ha)~)V*~Sm{n{KF+f(kYTEs@J*5gRX{9B9SpCLfY7%-)Cz$}(GHZ$nK)(jc&w5ttK|v7g&$SSE3lNnIVW=%63`Y#Tjxdq#-S@u9KDhI-tfU*MnR)+R(+LT$3`hcFuYrh1*SgxdzNexIRm#fTev(~nEw3su+v(T_}p8DYmpN!RaISsCS*x~oEt>E~&Bf+WtmumwT127ur_{^ZIDK@`NkXpQoeAOWxHM*Gb}IEyO>VrGp^c0jvb)CIYD=ii@TEx9_W#*%Z|XE{iZCyM&|MQhBa`z{`Ue=$1K_D%5=RC4EL*P}(QC=5zs9J3lpi!dgCcr>l=sWKeG?{3#JT04|2d)oc>w!B9=h7peyVZ@0)SWW_|vwX}Q$Zt^6`YJF${X{CWB0dm)pWvPqL|gXP<$HN6hwq5Ai6h$^8$%XL(QZAyzdSz0jYY0t=b#R6>|x-dHCB${N!6>hFu~FvzX{DBSjf7$_k$b>WhEO+n+Gn=!A)rS3wE0YL2q5<i?N|zNIoSF2JBUz1blP!brEzIsz*Co@8}kBTkw0xmTkbEDV?UOvj9Vhd!HPQFKu}5ENnuNU-Jgt*ciV$<e?iYrf$eOF_oUCZs!_5oX?yB!ky|b-50d}@Nu1EU~Cn^t5)f~R^>aQ7?h38^)tD}d^-75|D$H;)}jfOaK8j>UBV#}z9fDGk~Nr05^BONnckB=4Q~+a@6{-^UFAKa*|2Ln=yvmU*lkc~dx-lg4Ty?U#NLm^P8e79j|f=Xhd2$}n+0Co<=D25X|Z+ZG<PS*XSD!xF>_kP)&0@MD&nC5<?;3pS{W0NHP0O4EE=V9s_>2j(nxT<;cZQ2K`?0~%zO5~T563nc$A#yW^4mRwdaeJ?{=G~oHqIw{?7T}2E$<coy77h!^4kJ@^K|wzxy3#<fb0%PWxh+LfNHgI>}%bWBM;hKe~V8wj6}#?)&-`J{!KYN2?xk^0$D+t(9gq%EHqa+S(&L_qw0JXBB(vdAgFnO4n0LkV1V=I%rv#z>9blBH$x}(72wIsI{m_Ara+<#^U8>U~=P(2uR6^!Rw!$-fIUMN?6WUYiqf=Mlc0&H---&RSNBpF9AAL1Q2r^wSbT5I{keA8O&70^gW-jX=Rn3OQ&yNf`b+qNYVvgrYYYwENo6o6n;|V!GAAan&ZZT!Lo~*e+rvtOvh%()YEL(NnLq{l{rs1>mUS{bT_wn2eu8M;=ON&m53=q5aAhNPvxe<iZH~Y$?QF;=^0!3#6|E%No3eL^12dg#aRLOje;VUAJ%*AoZ;{pD)%1fM!|hyL25-Xa}$FrJ8!<O%D7}QXbtfGfLpl*2_bd^C(XzHp`;9pe=QTx%Grl_yLsyr(&aV>L*p~!JCDchev01DLzVLg*qJbpQaaex3Ek8doMg;_Ge!}R1ML>K@wOx1E$N^8feG&-`|M9}W7kk_25bgGNjMjns-V3!VKnbb>ITH4@UD0n{C(J(>-KCDtj*;4VSi7}wyjX$&E$KBC=BiJDkgfuh7q^$+ytWRRG__*B>(@fUluGdA}B)%_@Y^Dx^rB0c(J87@n*-``#wCmcu4{DHAu~@33SH*kcrfT@IpPI^q?dN*Q%yuae5L8XMi4}kd#^>%u5J54TqI_O(nIR7-xxlO7BU!J&<-~V=j>a*b0rjSt;iYwb$s25~iOfx0G!fX@RtbA7vR`6Fo%Va6i$0_tmTRqN8}5X#)Hx?|Oj43DL*MBzc5|3vi;6O<oSyS;mYF!$2vU-)ZsAHS6x!V$h<U?!ikn2X$aUOb6})s2q+)4nOt#!al7!I2Wr}(B!|s=ur)^o4B<K{0o@t<aW48p(3I3tyV0G?x58aJwYeFJu0cd`L`luW3TDzWP%Dpl>+!cS&uBu0ZM2IVUE^HR&y|?)p$xN_o^6m_-s@9*lRMY(gq{~nz^ct!mZ)hBN9XzDNJWi(#l2c23d<y<rY*$F$;<uwLYEd&KJB_%d^Vg|64#$90%*)_n|<o_<DtJ3?)|M&!zclN7xSf0BV-$`Ew~|#gbk($ChHmqw|2O#*KdeB~S)rI$Qe_mf`$fm?*7}c!zg*e|@k51WC)Cl?HgublHfsC%jYHTby@tJzc*FFQ6}3j{vzmyB?;TZV$*ypiw66CHzG;kU;IfTLdooEE_d^abd@Xq5hLU*D6fZRcq%MA!U|e@EOL|u4Zdt0_nZ`rEkxrFVrS<66YPh=cv529dbQxG#CfR)Ha;jNQa{2boC&3I_TngHNU|G^lm}0U66_JqR^`$E;|fc+DiC_cZT_0k3iEitYbh6A`=1NW<*igeD+@ej-AZ~K$5<frtQDH-A#lr)Jo{(hK9f5PZYCFWM~px96}B_BJ!`FAaNtPLYI%8U)W5q$OWIDPQkDZlM-xDk}HC|cQ#E~5KY2M+bK3d2wI$xQ{w5_D3&KiZCymDMB`~SwSwMOg6N$Y3h{6R@P?I+%0)@t8lSZbb8AWCdl!+X3|=6{f&(IZjbcHOgjG%<=t8~57Xr@miU8jy(*FRfF%dfwZGFAOwTXL3Q2kf@5?Bz{ko1)33nfnaPD39(s9x5%j?(vSgl2}KoL^7z7e2oCDWQ|DvHfe|LChyiwH9lnh_Y0Bw!E!1JA;$Y>GWVb7xfRv7UbP18|vfG8}|MuTe$S|G7^%E{t}<2>S|2@o)Gc!;*#Leurzy(d&6^QNy^CDIQf-%*e1#C10qL57#M1#MJs-d8lsQi41tTPsPiHR)EOIjrm5pse2k}l5}g^?2tpjGHR_2D(bB<Q{9-ukYhhb(Q@Ngt4ZFX$7F&^~<jKEy;0;@ioB*0ygSgMa<{N<9U$erd4_^QORlAs#)C#ul>pR9}F5En-$aMcklc7tgLSe%D{KniO9fzU4@S*&|gFC)dhO-n&y&vU8Z@BC`g7zU2`a&p6iJ99L%1_ChL?3$ZV+CQDnd7CN^T?e<=TOklD!SAD3Lp_+mA_KDD;Lqf!16=rQTquPwq}o6ytIx(obdRO(0l~F-6zyR&3+Avx~!ozh3!7@@GuDt@h`j+Xp#t=2>8u9{a{E`LN<c*L;{v%C9$$>xh>**xN(leyxAr#P)Mp2r;nR>p}$;kh(IpDHxAMRK5xU1XCCr^5B?4RC>YK27XX~zvqfqhrz=JiE*&TciVOaz9Q?fr+l8^gP9Zl4{ef$lJ4vm1fm0GTv|<W=y-aPTOb5=OEG<)L-^NL>^V0whdral;8{#p}nRDgd2~;0+40~}$-7I93cKM~Ghl?DyREcX<vk|oqFR&-v)&Y#a!PhwpP4Qu(<=)y!Gk`XmC(2<3H9F8F@<5Lq#w{{maH#hQc<X&MoMOb-1uddkuaOrd4x9$Xi*WecXB0;vj(+LQVtk%1`N=fFt<BS3zBJkyT7GW5u9r_Sao@sC72~fTewKVzLlv3`4dS%F>ksN2O+%`QF=Rag)pKuF@wB&m?=3IGaL4w03kblsq)@<!U$ST_9k+wiF=iWnWkwZ(xD0;4q<PQ^$N3;l*Kx7ngZVMqvJg;z%6tu9yaURYYJjypv@h^Pfw)T#;Hf%KOY%s=2&MAt;Y`|WiR*NGgR}!HFY*`m+2@k5s;@FoW<^#dR;Y1<(-<IrNG0Y6CSuNqOC5A8N-ju4Kr^jBt%1N}yBo7kZvh_Lzc52~1lGH<ec6cpRanJ$)Kt*(b!fTO+Mh6bwZrR@MI>6hX&BrLf^9>d-&2^hF%y(^sUfuf4hV%{v0cb=p*Q!g8voTbqPHHH&qBJ!szyWWwgv(w*Cks1Rd1F7#MG@(8Ul<Zx&NQ@PVDPKFaFJk@06l{fzNNB1m_jNSXz_R<<!($v&Tla3(#Ucol;-?ypAV_A9*-xGUI!BXYxJJ@L+n=66q1m-Agu{W&Svlyd?;T%LS?etCgJdus%MVzW*o$Z9!;@|0<T5QCUH}z`0God3Z1*%}{Ois_?1kYV1stvRF(sp$NMZ1VKeHtG#h)Go%zn%;_Y;TBaL5lbig<u#1`4p=&cDBg;2()<cOg;~!H-_{^Ivlra?S+Xb(cJV4Iufv^>2@Ca*3OuI#3kqp%puu`dVQv5nZOW<XKckO!~0bj!wZ?_<lS6!hJ`3}iEr9XOkuxy*5(X3p*8Rw~$*MB%zN#0SjZzVPP3-E}h+RKsa9VaQiSr&*sE@X=YmFdpl&gCjarLE6Zy*kI>mS#@G5RNC8oLG3-Q;`$ZY*!SnZ2((N{&L!~&;D7X<}>a@6^}6%bR-)qP+GOC6fXyyfLHZHQQ@vXu1nyq^{D87GftgH69CLhZRkMb9gOL9irm8a+YvTSUBhi;#Fu`R$CK*!Xw;}rVRf{EUQKCiKCN}I(=8!0l9FfQasUdpWI=-qE$OF8zaQUMXH!plU81f<EZ*k-ApI3!;$zH??9nE5uhGE9FlvXUNIwHU`+-Qb0jtHdQ!g<I1=~<Vdf#GC{EZ3XFb}kIKpms7I6IV|cawkGshD$w1Jmi6&h%cT2?;HL1Le}QnfPC6=df29uLZ~s1>QcXk;P;0(-=F(9fr$+vLXjr-&`E(%2TQ!xU;}d^X%;V648QQ3dlrkdb}yjY-E{dCP-Dy;P2&w23oV`<419(vHY&#kh=@BRk=O&4jp(vdnTu1bkvc`DLcx2Ldk|N+Wo(N#Ri36AY+*_Z(xMu4e^R|sOn&}+`Wa8I|z-CXywKs>C3{~GJhftgy{4E0T$2tW`Z8@%INm{MB;4+R<QWq^{N+ZbpzL>j=~SDaP`8CA_$6f46ssxW?MUYs=qjVZv0RH;14jbOWot5!fX9_06$~`Ap0kH;br~|w`=M4_F3CTlJTp@EeTVxt^nKFEk4j8`j7&M0J@*8G!A<pE5UnpgvgoaMB6nV`EP^=oK^)~X7q5NoN<)tabE%tU#y+CNC|-qil^x%PH?E24CY5r7lxliUn%!rv+@QlEZf(GJ01Ovfk~<{)OV=<3fv=Am|IKfbYip8ktu%>2zUlnxH)Wn_1(FE=_&w#D<4b(`ZD_J;uiV~yB|v_cR1ysw;y&!O;@kjBk=l69;yM|vfV2Vb4$Tv;Fg>yvzQrXfzH%ETflDhXWh~CHc{ULKw#~rhsVN%{a=16-5W3`y#WQNc5(Q3%2{$CJixiJEPTIYhOBgP!2U1Ar1^eteW1Dx{n*<LpWyo~sAZfTeKdhQX5rf7rj~u<8IeJnPzj_l#?es&&@gsZcN08~)#cPl%z8IjYpDZZ<#ngBd3d!avy?6dEK1%&m>j+?!=Hn^dTY}H+Equ+`43bQ%Kg9(+3QFr`(dOYh(RuEXz2<=Ru9ERiDo7IW7<uQN&Uqd9WzQ;#9@YG-6Jz}$Hl!H4_JmEK?j|_jvbl0ytU?H=U8a}aOJaQ$R3|HF)$1i3kkc+{X<Ka9LEqqiB`3a7r1&5ktRvLj_ih^;n_V7HWDo{X^BH_C&y1#3y+G9?@n8GjhUcwh&u<iq?6g8Pcs_GFKPqX%%!z0JKMF&qWnzXGw{Hx4fS;?NK0`-Kd;13RH3uWSA#CygpaEwqHqVQ6VjP(0bHyq?K5DR2u-t6YLw=WGFkp6K)(+4Z^`ASRR}pM#c3I36^}(U99I>+=T7y`ux^NuLcs%{K7n(mkuHvc0skBAO{R-Pq<a0#;=-!6Q<U;oM6N0C$j$9g4?nA6qCbOuXsPKBt&*@4IuF`*4R*{RmT<(=W7K0sNhDHt>$U?O^~r!wL&u^Ppz|%L45zbfgNjEzypg>X6_t5djJ^ajcw0<nc@Qc{X5qvE+Umd1jY*uwm#s0O&Y*&uU|5%RK>Z4Zwta7N`K&)hDKCv^T3hV4d*a0+V2D!yquE<e77Ig_4r7~!h{?W%VDLyATqw2!NX?(H`T0|7)slGcfJ8lU!dy{tZ5~86+|Yl`>C-EvP;Fp5M_XxGKRxDreXL#1j!!SowUzFP3@sm7&<!l?2C7Sv7NcdW=pTdPfVlFyc^HCztMQNavZ?FfI&=Rok2dj!NeR^f<kQVc^8<pToQXn7vPPqatn+YaRSKhmz7ilUCBEy0I?@)YQvnJ8cqh3-{3&LM`^r^_RY6jN0sV8)6Hy!5`S%Mafs4E?zdWc<S4QYx6l7WE&<INfQJ6j<CQ4Kf-#1~LSvsAXpi~OWx2N%SgYv&Jcu@f{7;`E=dO5TfeM#U6`j0Og<((fx1O&>pE#7gKz8jkd{`f=?0yKSVSVFRWE=IQPd(fW{0f0!`MM#e=b~FpIRPMj6MvwuCQ|%G3_z*fetX!Y4CSh3l=-I4az;ucvF@B5Voe)>X{L}d7P-89;)tYCSz_XIeOy`3##--!faQPWSYt@UD_l80wGZVRr$x2J4EPH$eSJ*v}0X&zXoQ~mi`Wr*o<$DjrFq2xo5(D~Px4$i9ECkvi6;>J!U=@Ql3GouYo6PC?9$LBtE0-&n288NWf1uSgB>Ti>O@QDNM-!Ej{(yStw6ORtp*qE)ijM$z9rhXFP6c_W|5z#ulg6-6SqQ1%h_T|*qe(j=qi~>g0}=rT&vkyrl7n}ipUuk>MLwIgqj$OL8ychm;gg6e2r1RHIVZ@?jWFF`mep@yvf(1!4EHSzR4jBNjb?Dxv9@JhM9VOMu6TW!wi^&9y)4T7bq!D<CCOqx2M-YbiDn7p-R5CgaJq0J!VUJdsbZYv&!(7#2AJkF>`qXpKV_`)D&<NWf_mI;y#-^cJ7M=bnaTe^_#T0#hAO-OjneF1%v68~rN!;OXH?Fk<`X``A3&>qvKViqsfzT9-QQ3?<m0Go>7Uxj&8H1!f<*;uW*?g(zT9AdW{`;r0LIH4R<&ULECxV`E5s@oD;BQS$Pou!W+msHOYX7GNrbr&(M!MwHmkWjv`KCxF-eQZ?U?&N*QKJj)f;a&X|hjEt&s@%mE=dvAA{!yUkh8A9A+Mh7FYKU5dgp>;59~DwVMS3T0y!3(ZHe!d$*)YU#?^RwU#I|%I_8x>fB~sLnMbdPJ>p4&BgC1Du1pVvZ1rM#TMX%$b*49xojs4OB`hAdlnFhuTy?{m@a1zA8_&t)EMM0z)D4fohjsfczIIrLj^Cf+G^Hv#C=9m<$m7^<o`i{5hbrm*%<8yg2?Cy9&guQI`bFyv-3oLvidt6d|X0E7G&YG#6QPSZ2Yn%kloNV>;W<<^^%`~Ge`lDv3m_*Wj`NR`hJRX&NV4WL1FlOq<w)lziS|Au=<hSEA!$KU43VEQ+zli3<TZu6reRMNj*{_-UnA=lsCM?Tn85~aY6g2psleaM2y}-)D0}8F}v4b6)B&vNrB-jx|I}^W?qS7*eXTov9{_XCDXR`)f>7mn;O-=^|Eb{r4duTnk|D4>)}_I#^a&=@(J?p#QJC0|8we~O(<S4Nv!$INTRE5M_#<r#k7yLCiikAL8+y#d-2kjCqL6pBwJih)6}~GN2^_WJWUb=>%_#KU&|E5hgeJu0!##21Hy?K*p^*mpO*->_Un8GPbc0D>%{{L!ne{>b)vaVSSQX&h44<x5-6(^<p9*#iNA4NJ8|?y_(ZTnk}po;>l^h%5rTW|(-n}}8;Zjs{@xvXn;pYeUB@Od;q8PxIb*??`>P*WFd_`FeHH~{Of{n&C>VJ|Dj2c5_aG`%#2SYn1tso231HwzZoT}1kt#yk10pKR428b76_eD-^A>m*mF#yIo6kmA`X9lu=ui)E`yIx>{Ez?!>kec4++m#mFEC<Yk_N`on?Fq<ZehJA4O?F^!JV*^7^&2LY#f5IK%GLKoEJLLHkaBbmO(v5q+q1%H+@dHD-{NdyI}nNK*2b^EhzZJ80dY3HDsEEQA}L8>Z#8x%s_oO4X1;L`h&5wf>kwvFzO;Ws^G`da_SgQ9f5fN3&Um_bm?f6a{OPR;G{ZMt1G1K^E_2jAW6vrtv+T<YeLX3&Eu!SY$Egk1Qb4Zssj{6Q@KF}-q3RRWy`{&1J&Isw3X@Po$QWLCv+ymkZ0|(8`%Z}U0Z=|yS*!-cC#X1MZ+lGam#qApi^0mI@OeHGJm~c*s_bSr~yY}so#24{_(S=z*5nb#V$?>DlrKyc){Yz*;RH1`xf7I#frO(><}Y&A5w|oo1xIOQzhJwl#qcKdlaXoDm_vuSF{Doj)TLnK|SBQSfg8OObJuif-%;|X|Z-CDh%VFwOKxgQ`EVGhJQgWYx-!AAPcQBO>?)NFs8Dx+B2H0%XY~<eM!;>8SUk3h*1b+TmaIFB^+Se0WkWq#VDTy?%4HaD8hJ8+BR+RXWBYif+ZZqxJuiK-c^e4fP)PG!cdHqiVCV>6lD5eI-^89A&7VOf60F5`}v>jQzVE1J?NcFMX*zdBDBN+I6?6-3ij7Q-}3L@yU+9r3_(9z?C9MCI>4{&bAO8#YW@K5_phvlJNr|xM<_(Qtu#<zJX<8YKtx0T9>)QMM7%S8Z8e3-d)3n``CM|?{~%3jZS`ZcIvdNw1|cl>QL4x=fOz;I-j}&};0DDX6F+8Oq;40_@X&n?%jvO#Ul$IDIn+%6gmlb=+y2v*yli-3qX|pzUEVO;5c*r3r${|YPWSJ`8KlF+jHZgakM;n*k_5DAm9MNYVrN2yQkj-T7|sk0N0JdqqUG9cuk^KYs^l|B5N{U8e)kZQ-`hIjnP_k@d@lyU3BYP~%+51QNLi$JSA(p0rpadjXNfGM7Vh0)j5A=f=hB9^-exf>`iY@a{O#pBrisJ01AnXxKnTFc#N;9~O%7qWVKpTt^$xC$lhi&WO%g4D9+^Sj{p~!O0vWCyITt0y3ePyt*1a#H@hol^O5SI=s<5{ZDpEjgsv32M)!%8|Q`2Q3n=sEf6Ipza8LYz1Xr?<#H0O0hM|)yr+p{$nKIP5VHnS$6K<rp|ryu@Llx9%?j7;jQf0PVrZZ&+W+n1&B$SFISil?sqh~nPBWD}JN2u(5(AT-%8@s)z;!cq|XotIC42Ty2@+SE^a-i5CUR`f9V&<j&Y3%V`Fqray|AKsq&KGa#?gd@ye3WRR0b!nsY5BMc^@5?A!tcT;$3l>M`sMY&znnipHB<WC4IhiotK2Ya}XP1G`Ev10v@Y(4;3hnP0wzA*6_tMS0)pWA&opZL{breNS14?Bf)miv{V$}hAxqXu1!Yl?oAd6E|m>lAYO6?n-X59lp90gZ&)w>efp`nb0Mz<$BzL3i%N|)(rd>lrar+)m4J`nsp%)|_cjp_MB<yP6d3^lZ*B2Y|<dwSV+AGdF&Y_I91vwTv|>tH&3DPV=9ox9FTWHFLM;MMfHYx?yC`f8v<clglB*j*^zgBP}_vKuFnn2|(oNOC6h1sm9#2g?!{5y>-V7aJlh7bk^(^ML|{Dl1(U4oKUaTQqEcg8}oD6drf5Hf+Ls+|dcqD<|Vb43Y~d>dDk-Pl<`+tuPjC@54|u+lb=!HTkAX7^r%8A;M1xsecnZO!)7cv(|0e8wWj{=WB@&a$`noXO-vs5H=zhtQBu7uUeFJmD><B>#JCc%uEnCwRK}5R<dDnlm{W`^3z01r=hdkx^FZE!uk$`#WM_KuxeN#_LANHkk`Um+$Y^s3Y=?>HrlZIy6wPntfWNJ`{>fY2RJ133l|>?K!0`LuVNl!cg!WuN;P5bcwSXHtic2Tp`0ciV;B6#*rDL^$SDWfvgx~XORC8aeo6|-A9_cp+O!aky9PD<+Spot^;;uNY!$1her^$WV<qBEJ@Im`^_4De!;fu(uUvq!Q8loKP?ype5MeP}ZCF}%^3}6*sEJ6YBET@63hV5)L*3yNvmc5=3cPUP=nufeli+mV-1!RxHF;vq8~ybpbTyzW_Y*aap4L2GD=n@q?z?;U0H9R20~IKE#<3Y8YwKlUO%D6Kmjh)Wbkv;k9utzVU#V!k7rYQEXdP)LVSJa`5UX2s$)b8&O|tWuwi>$laTld;b}Fo^aJT7_Kz-f&Q`9EXFjg#cn{X_|x$-2^LlRYT@%L=Sc27paEMYLwcI4~*NfxS$-ip}_=0&n?O0Lw^g5rG4yDYn5>tL$nNaIa&Nu*B@G|zA2#}5H-7ADO|QlL;gJ>HGgi>qXixKLN7UW>%j_ZRYBH?C4T$|SRKZii_U7Wg_|;$=*tcsK+i^!><`>MypK#hk84^7D{Ka*0B6T08aZC!l1QxRJPtQ#-&=%p#C=QLED`Sk^Lg)fYtuXcfUeK7)G(9q;nWRGPuVMPb5Uz~~lQ+e~5zkzU24cQRTyF8o{&aX49_QCwVvzFN^D+QTii$=qI|QV$oSVJ{u0zKQQZ`n}@{%gyf-UV>h*X(jom2*|$_Yo`)7-vzY*mNN=8sv7QeOT3|BWm;-v_qC^iz#j2MN@LfK&YQiQOuRFL#0#QwheW4(gpo^BsD-!T9Q09#R>sr~<uS6PKL@yCP2a%j_Z{!+jpqLU5cwL29NmY<P|>?(dpfIIdZR3=f^rJD`zg?fNHko;t$xwHQ++$$M)C3ZUfBRXy-wP*8!b&4mrv}RfpiG16Wp;S+Rf4Q)4ZhhdGqQSppE$cEK%oy18t#g#%5Mc#=xJk0(M~<7~KGVz?r->$)jm%$L<QO{qe!F+MRc|7@?-C{Ig@bx}u!^f`xx1O@5Ce^xcz~zfNGWUyNVPS;5@a^#XLAwtJVNhgr0TiQ7fQJgH?3+Go$SP3PfPyY+PJ1Nn7b=C#^0>U#rN;`=cjj~vhDXkcMKxVIKCPP<DLF9shNuVvN6)?L^r)_$t-3Rhy3kvNLFbJAAF*eUsy_%HD;0GT~43e(THEi+h$(N?)<VRe+!(GNLlr00x@zzQ<bV0jZ(m5$|=UC6kxsqKH?>h1vuqvrZ`rP9fC669DQzaEW&auLt$6`p4N?7TvZaf>zAeY0J@U-1c(g!^H{VfZ)hEAhw|`;i4+Wl!ANlOg!RO};8_GjrKU#Zd@ZmE&z-EIM%nbSj3`JTG$~yc*#dq^z{6t?3Bz_n!4z^%clWsyAm{RdhO!Ls_B0q4*7YA>|H0OW8<*3rENTLI_3a|1pM3>>wyj8DLV8z-y~kYW_SdWH_3pXnq#NbRfVxCf4dQR*jT~ceQ`Zr(V(hU?J8TK&s`20Z%B6YkoRJZG5(rSzY!q{^UpT97y8rt<eF7_gexBCwzDSLzSC3PuEUikN{H42pZ<_)QWPHa;j5d;NCK?G8%3|!>Gl|QL1qzV0N(n&hu=qu%~u)*g1kNR(%EGsWu8q6Ztjpo&kp<Ho2gPMg<wiGtV&QHT(cqCleV`g!V86#<{V=WXYGOA(b+18quw`8UN3$<<;ktwhs6V5np;-E@dWZO))y15fw$Djg;Io#XH3hQ;>^7EZGR2T{7IT33hsE^ejc}5JhVxuI3T<V3X_+lOy~Y3GDWEykbMc&7i-LW3R3&$5ggX*&$qMqt6mrTT2=0DYixl5?-5}4z(1{sE>Ks!%5Y74$3<#u$lvC*tZEkAFw3CyI|v;$ud+toQJg6^jq42-z*O>f5=>m_YG>iA#eET;QSgxKTo6493KX)&=H|%XkM$!$G**UKHbY=DUC{EQFjMb8k9xUBUpB@m|P40S$M940x;K-U@b?ixx&v0EV#UrYe;AU#hRNF8T`}$V_5TI<lToN4~%`sAY_J`8(Z-)2KojXB;k^7#&j?^basGW$snr6N06r&TvsVCTYto6&0iyC1f*)Cg$uAu6(xRp%4%fE*^h|MaIE?eMa5*n%2c<A>r8ty<x`A@sBb3aw0U_!?L*WO_Nh;fcNVA{&Fl|*T6podMw1(#9{`Wpkr2+SF_%MZtXl{3MPhHasM#g+NVfK<6Hf~|>tizuk6WWRmz~C-|Fg#mL{~B!re&oZ<eu|Jvbt-o`ee~)b_v9-M@Y$<G3P*l4y>MO(4vW)@VCZF`G}ee@#Uk)nrbUg56%nT7RtsT*bfDC-S*TQcj*6pLJ3N`I@gazAnh72Jm&6wVGF^5eSQBhxkI4Q6GApmLG`j_T+1`c=t?m=%h8UV9lN<Ye$7py)PK_7OX-Rw{D2!PsbW=PCm1N_^lGns85+4ak}K?R5_qMS$}-$g*iS?*0OCj+8L;atI9KvI4OhCW9m$%SOerPJ3NxtUNQ{QQcOTru67KwpexI7{R&!mw_xazdI$a_r!K@@IQ4&BL8bVHMvJ8V_daMAul<!t{{&uh0k9k*f-Mjn2#vjet@3@?<Ei=;ioe`h@u6sfh1%e{H(q=X7XJZgn-!g!DtVTzqI8|shbj|k(M_M?7z%@aq_V7##ut5TF|9&U=HT`9(eHE!WJYc~1F>knoE51F9bxi@ah5^tYO$;*(murPUt$g7p<+BD9yJgVz22WQVDGvO-f6htX(TTdY{71>@Vn5TJyDEU-Z?$8frjmjpVhe>MYn?C#X2?7W;ZZT@fHzKc_HeNz5C7<6cKUd0!a_H?iYDX7bur5tvdd43rlf^2X!}BXG_`8&Ay!azn`j=$b$D#J-R{xx4I-hBtyK~6Ds7TQr#NVs4P!)1TbrI-vdEHi{M-+(d@))f*lCfxN3BLfQAVTPk`=3J9Hgk5($0<jBLA(4gLZTYpMXvjt2+D{-rEYY9v3vxz5pDNg&)#W`P_7qj2d!cHb;9F*;yj5X!;Q-S6)355=7xx3~KFFRN@s3gO!zVgoSEL$VT=y0-6&AC@++8y*1K5dGY9@spo=zuW%7Ks;KREA&4qddjUIv(zySXX9APvR@WrDkU*6{7gF8dKFgzj>4{26+`w3Q3ymO*lEDkZ0PZMBa=`@YfY8TZ8HZ4^7lLcuWbu6vKAMB={%r+EcqKav=7m`2DF;Na2BXSX8)eZ#O{$th6r#Mt4ODH$(W>j}3-$%apa&rkQUx3H#gSSgk<|V$bn+n0Ud7ekm5;IA8Irfv`}BZ;!WmYM73wiP#h!e5KN=$UJWWr;kC;zWP}$Fd+;~}RgW%dfy5f$>ZQSP5KHg3@W6j}+vk4(GX`@7Od@D4-2<VRf<;!`pU@z_uhgiuc?s<QVE$;kivn}gd+qS_y#J1IVR;j#TV8fqi$MTKKLv4%r6u99=@(G{khaY?tqHtmVtw>EIdgsMvv1xJF8kzZd+GdQZK(UddK~aMV@g4{iq_3Euv(7@=%Q32J)px3&v`{R^JTCn`-)%gqFXaJZ-y<v&K68*=axG+{)7DwcnnTbw4(?k;L-z1|L7^+KdaDht=s^xT*C=Z$P0sbFiFQLa{egbB!LnUY57>|gT6g1Il7pchKtBmq-%JqD1E4GjfV6cRxPQHavHenNAHPxVYpG?5S-D-0dK>*)?Al;REa#V_8j212k%&BT?9@LO9F8*z3UjDwbJc#kTZ+Ur{A*-S3pc%rV(4G^9HZJ=_GG4(%QojM;Fe2pUl-V<;c<x8)M5?&oFHE}j_0Uljg)n>G$NvzQB59)C5(KNtIJnfkgj!>7$A;%J!{Nl+Z_-&^YUZ&a#=f+RnhaOQ$;9zhL(D-?s{)^eIET&{l5r-g8FciCoh%pX;QD`R30TFz)q1mvZn$LVp)c<NU1oKZhG_laMXDXX%UDK6~TjSfUT9!H4U3k#f;})@rjmAR8(_q_$dScW*GeU5I}bmd0X9`&RXm+UOy{e7M4i6#G{T>=G%lfu`xDed70iU@-w_oPvChU*S86;_QhD;#(F08k0mD^Ew>nT6@y%It&CR)3k=uRQ+X?5_vfFS*~MsaZ%!;T(eJ5Z21DHT$`h4>2>bUJfvB*M3X6_5jT}M*M`6ki$I-<hT^|s!=~=(=7#Rj}4jcmuqk*}0wM)!b55ic&aUo&}aV<aq<H?5+<tdRD<Xh~j^C@2vC;5Q8Q_`3@NV>e|EIfV=@$NIBFGWMs(R)+57>Dw&mok&)Wk9&Iw$(%c?3R9w?rdD&FWCG#ufu~!gdJmrJs5;bQb?$}F@iPZo(kj?nr6c*(0+(xBTugRTb`RyVDH&fYQ%jWNl)!|A*X5IwQ;PiOYX%_4Ad_G2G=wbpsCpH&k7JScK1#xlLUlY6^sEd05AY70AfUBonjz3Bv1g*2!_|4Kl`eyYg_WrIY&KU5SC?b7(cD(wa68V!=a+c^VTUQHW0!NBO?+A9?U%FwTK?OIT8}ia-~h}l}YASHU5QkItFc4NXH0QvmNX}2C8%dh1`Z8`ZR=ic7ro^F><Y$kH@lb)JKkIvcoTu&()W(^R1(f-nE&eX;BQ~zEM<*SdbOGp+T2Rm$X@tPc?T)6HK@gyAl3On3%{4^BgAx9SnsQxl*UQECzxis50f!B&FrzKm=iMmSl-oG9n^!dUB9N4pSTg2?!yI5F{W1A}|6%6cLdTkr89f0b5B&k)ldk?IXE6C>jUv$!d-VvJ!l3;MK+G6^?8n5}Lj)wyABe^qIY3dq-*IP{@4KVP9EHP@4!6`gMq5=Y@qk!wzfnlrA5=5;sJcpm-q*yFuF$C``3q*peNqm{v3fe2mjJxI(DZ1hCyh+qKK>ko@?YzZ>Y_+JzkfDxfGE(zm}-!-MIn^TT4)s}M*zo>V(?g+h)xp`paL!<)cPkd!pZFbU>f;m|Vvrq@@kBdaolX)4u!r2iyhc3UdrYQ^BRp9ep7R|J5fXp97-(_D^rJrlR?Hq7oa-W^P23#kw=aSgYkA|h%5*c?@K7YkA^opBnonmXHK<Yc7HzoZ#B`D<i-@uo?QQwk44XKT@qwZw{urs*>@b(bDDU-0xCIGYp)hvtv#qBEGE=v5S~pkOLJ6l*P#&^GMkDie$1*SZirTa&l~k{&vA@k6Ansh{8A#bZw;)prPXDw(<|{s%Y#%?F}f)3GHdI{`UD>&F=>8-=Iib#>>Sd2(?>lGsGoShbH8n6X^=wOvB;h==X0EGG2VBfo0TUop)&v}<t6H>;ABm{Or{G#Bqk@_j_jqqO>cN!sgZ@C3L8(sC`%HE;TX6VNdSzriw+F>dqNJsV<F-Kg4@<de=uD9|4%j*Xy%6gh+5oWCi-=d167Qe}4ZJfR#-Cs2~f5K>`qWz*;wN2Lut+pNfcH$G&j3#1SsL=P(KuyVeX>nK=F5wbQu=_m&J--XDUYj7v`V5TqA-4MnHJS;$fJCv6I(2$W!#{t)E^t?zYB3R72aS_~w-%!MBl5102x;JE)X8VsV)%3AOO8gZ7S1y|ZGo>Q7O6*QlFAtwdH0z@333{DlLI{P^uuyEEAvsM_ReNx;G;TjWF^qtBn`Tjh!jN$UM6%$q^bW}<kD0!Q;=yd-E3(yS@j^7mmknVS{w9|goiZ1{)CoFeZh~usr21ka#it7v`$dSKR^1B^2PL9|1v&P0cQ<h0%XQpm&*f}^#+2@s8{8=~#gwljW+a1{0C-Ms5}OLWk~MP^a3}<<U-C?Ha(x2QvTY;G_9TI&>hI}N8knxvoMa;(6M(kpACp;gJ7;vi^=AZZk4nF^0$*2KkHcm-=ir2jl}WM3q&7JQZFM#Rf^LO?+j_*Yjxj-WJ+L-%q(Cfy5<_7HD(<wpBs5!FZZ7uz(Rs>T_jm#q@@E{@7&~WpFnLI<q9xAeDP~a~CUP5^;r}3>{6sInwW}NI(uJ72VTZA|3+AdKBz3PZ?z@USru)qRrYQ~mJ4#U9TFf*Ys=)9<+eZ%FtB+3Z+?EWznNC7NqYN-d^fS5915+&kf!vA+2YoS<*;$e2PDVvm&vpieknM#n>R(H#M&yat#~K|zAP(W$S~D|ZICre&&ojRJ4Gic@opGFu@&xO}Cbybd6>%N`r9}%YlF6tXPuP@kU)*$Ykk)33n&E*cuu5r;MF+kMlrbwX>oYgHGnn`##oRN8iHc|zHs7V7S$O=Fqs^c<{6HE128KRF`>r<CCHto`(ZFr#pa~hbU3)!BW;=`tK^z)vU|=fAW`YSOqzM+aB2T_aB*LJr_f?%vsv;Duhukw-Hl7O%FZ=!DdM<f$Fo(#@E%)nxn2~kV@63dJ;Pf+41~vfJZp<fXr2pNq0QSCz9Z*e@Hc$zmGyi{=Kt`t_T9;h8X=e#qS7OC1TWfy+bpUe!R^;g{5J0mOR#m@XzJUQl17*ZCs;gX;x$mxM#$82~giXwxf-1$Wa0@9)7G|GUTx^}<e_=&8U4LSk7%r-qR$(%Y{azorQmp6=h!``};R=TZ-&h?yp0PQqo$j4EqmgT~gGIN_?^l)HNv5Vn5JyzrmK0a&>$!E%TyFxV6?^2nb%>s+7<<I{ICe-h^m5r7oI86B&HlzO%5}Gn;-G7x&ynew2?}MKV$U~xD1+4whaZ0F$)_&Mg62ksdczt<lCQ1apjot|W6*_HWa-$QiB{y94oBwrS9nvxAx~RYdbg>xsig33WrfMp`z?Qbb_(lsq1HtdGpBYRGZiz%>GsW-c)Fuq&o1Msqn@8>&*if?Udy_EyH`d@WQOcjti45&QL>Tu`kS#Ln<d$LUMDN^bVN9Hukd87Kdqc{hExgTv2K|DBPv6jhV@2?_#&A<BUkIpig^*Dil3uZCuKVk94JU&a3}-}P~hRwVj;qVg@phDKn8@7fPg%Bu;6Y*9t;cw7#47Vf`tMG5EwX6$h7DjP7uUQ)zRl@{$mw!3>b`|!K24=S^SbvUp0z$ao<;!u(;`kC_;gH8TwSuQ8joa25mZ#DNK47yG&YyQ=`cgeOQnNG5U#%lD?`~HH7pgKg(*`u~MqE$k5%$V*!YWs6<vyTLS_K07Jq63<{qLgR!7svWN{brw7Eq#}$s3gbu?>;gKj@2m^(HARqt{02m%3F@^*ngkqq(LjanW7ysGRhx=!(*axbR7QqY%c-z90kURL=K&rd&#SrR9N`U13-%S+t?HF$lad%0=w4c><xdi^Q`t=Cf9>rTFDr#8eCWKH&8TE_IjR9xNMlaM*)yB?T%6`ffvUfk^Y|7c8*&XpZo-;uJ(tUZ(jdOHgUAaOq-IsS*F(#X>(se32%3`DVH97apdcuMEbTUi^{tPb+pW9v{tW~+Jm6WVF@~0VAb#9w7iV{59x_BH0bTC;gozTJ5+QM@F6^N5LeJ$sdCt;NzNu9N8cE`(pht5!HZ5_6*o=s{C$JBbvcZhTmR08(Nb4SRE!#MAClZ8Cd8f^N>+5B89gAbQ(+L<&dGiG6m$d0Hf`B{p5DQqw`Vtd*yGFa&pRD}G%Da=#QLkO@|veT{#DwbVaQn$2kk>WjfS>4A?__*yFX`BD@ZY3K8i|srnLuR%^v%k7wmM}5dWP>n<V;;|I{0$>kX)Znzu4X~W2lN51$ZJz`l!!RT^qI7LgzmQpaA#DiR8HUqe_Ta_3W7n!MMNHBM*8G(Hb56X`@pa=J9~Nl0X^wDOQ>EGVdq>)6a7^>Z%yqQ|4Q*upj0E^W|wCI<JFI!YhJm0U#ATJ#~lFhSUwt??)(W>W&+h1rw_7SKZ|v9GEvI&>ad&N<Dj{uTZa5X>nG!RsOV(6-E66kk;V)iQ;3FEw&h?;ufXSw)_5%mX#b2DDL`x7o-tglcNIapf(EB$rtN{g1Dtn?9G|98lYgM)fV8nJ3je4|L9YE<Q`r;L#&@TRExPL#B@&M4Yflrl+yB+bjWAl7VOEfhTq(1`DL+OvD?BJQ_G~|gb($QSq5`%Lzxqwko{e7e6AeM{ApUF8?txorf`t-*N1(NO(}8!bPA6<ka^SxS!I=pwSJ7rquBip7ZZYqR6o+o!erU&&ZbeIlEM;ge;tlF7%1KoP(YrD7G=v6+F<pV0(uNwH()NuGX}tt$m2^YAK|f2~NBJhq$d!I_ga-X|7Os#@-@&I7Fj2ReSVgWi?4adnU(MJ8DlM2yI$Pq1i}dq(o6()d!a9t-bGO*HL~LZ}Mz5xfF}!yss}h5?5+)F-VI<uf1fpPJI>zPO#ug8T_-^Bz()RJ;7BtwqRN@|)R$AUTH$p1TLD(ic#dK|W-bp_=!<kuTFqC;_JVax^@@+=h%9}#{RGg`FGyE{o;+s*Ue~>BP(wmP>MyX}10tvY)<SVra1h>cO4p}J(goS^K(&3nL@(h)xuLPi&M;`o|-0rT*fC$*@aqeV5=JQIxZg<8I55h?vK2y)#xzx%^iOcW}F+2#w(DGQ0){voxl!WSVVr4g)nQGOEG~AH<qBqU}W+~4fjTY}Teh&v7%V__G#2d(oq#%k&wjsNz3TucR*@&^SHNec9M($C0=aC;?GPe1ErnqGK-1dQF-Arl;pWL4PMA92AZZG);@i4)Eh6;gzrN%nO@?Y6Ce_rCI#hy$HrLb|1w`&>LClw;1b!<a>a=&(DCuH0rx#!*PD0j&M1RnwlE7SxX+(?_3LV~p@freQKh<;O<qzR1JAQ6XBT4Ct;zcC3*6X)O@9L_sFdA}v~<yMOtz?!8IhL4XE0dI(*QzuLj5yrUE2)-~e!;D-@e)1zTGaAr1Gmczg#F0Vp@7S;-u;_#5R%76l&-eeM(nWn1Sh5M&mR{ELUjDc^{{}<?UEZz{P5P=f(sesdd3u`Ip}N|jnP*h%spJR1e+;hP7B`xK0wV~bH50|*C}(+(x}cl>-YBw21EfZPYP^s(j4}mWDJ6<=QItSylW^S3!{tVddB^z0wDQJkK=#`OAy?deI7T$WuZn-Y!Eq=4<VgG5tDq4HHUtkT=OX<8%FYHDJ<5O#;cKFzEOy`679IvDiJz*-m|YZ^{sAEFD=3-|=I%l+HA)Bd61*Xsg%lgwpRiz>N@r%XYhD`8yE}|2mtsf{%-?Uy8q=uxjx~7^_Fd~B$&i<c!3EH1P3BT1MT2m~KK*hNF-m{l1R9_$RMKLIvyRo0@buk;)|amkL%3?PS7G;;#9ui%Z?z>`g-I>dk>b?!I@Mx3cma&Gq#C^;=~N1)P(N?-rMJJ2xS|EZHPfMC<2n2+=y<_WO`*PR3uLGX@=%at<3-W}i7P;SGrh8~=}zV3t3Es|q=|a!roJR6NP%#mE=!t&Xnm`>FB`KqiY{~ZTlt&C3li1hTE~|Mk|zfV=L>z6)RiBgEK+c6Y}x0V<izLP*X`T1jFwRHW;({Ft;%Efh(K$jIl=@w31Pi;%nYua`6?<eiugEhqjSAvy@W+t^W?dXOa;Z&2$aR=%#;oBCDDCAgb~b|y5|#)@*iPIrGy4#wAW9fNm^X01o8xA*`3q5?(EIZAgjI$tsl!p8roz48cfKiMTs0?i^rO|nmY(UoSplV*^;|C_u49yuC+CR&7~pf9gB^}oasT#=+y_cM7ZwNVOzd6z4(L5`{O8U2V?I98E~l6X5O22o)jl?i~0vZi*r!U+Znt?VN>UxjSk7`YSG+rFf;R1Hu)upg?T>_w8cYq6ya;l*D@R=Lsl{eQw%rx8PP#zu2JG>?bRnl9fP%)<C|VIdB;Mz(lT(uy6jXIdTy>2i*g6CtRU9Sz8uI8YcTbOx9$7;j>|%3`ijtf)fv7Qzzz|Dw1bYZ(VxxPW<Sf@J|noj6Z)kt=1}?^65FocZ$8H+ZdzwwytGh#6#V#Qq4uJ&m*vWH4l5z2{;%AmPF_JT?c7HcT+uUQ>Fp~x4GrS|Z4xN|g!35Y@|`UR8gWJc15pC^O<*O`!|1=VI-(SZN8<t@hr9v?C&aYqxCsBhByY#d#zWBXP+FsHZ@XU9cizQnA|dZrAyD&`*_*ZYvTYTc0;LO@Vf5e(QN8ZYiH-VMSyMTMlsU7xSF%bQQcW2lQ?hiSyGTt=tK<zs(x_F|{i;b~5qcY8M;e4v$<UDgPx6A161@{Rx@y)A@h{ePy0OS_Hji(es|0OQ3}|=Slh9@Wwl{FQ6~fD?r8&Re`Je#k0yuva+gk#eu(Y`de8o5_cRlIGgIcic#@$58ZF0I`{8>jX1UNtFhRrv^ob|hzqgz4=(Z#6diQ%xy?Gb0lnx1EeRjFI)AW6IBC+c{UEBdpNg3&1i9RUVwma@1z&s|j;|5NCq40V$UzY9S5f2PIk06=*9bGnoWPA<ZW0vOe-R=f;~#ZU65>jVuS!0(Q5wD9vtIm^0$1b8t#TY)s*cKaWv&AslA1?B>Z4MwxoKg#3yJ2#j4=3=?Nm87o?wCsj1{!3_6>KzojdhX~es$3v>Y>6{l6Cl-rBVNE~{~XO<MKs=JKMlo$F)E{u#)y~Ayhv>D;t}~n@S2cAl$SE7CWNGTsI$R_2yID@i-d`m&hY1mGGL7tKW-}gMKNxX9F0rnE)vf|FqZn!^Fq(2dad*VK4?UsY8@$y3}Sl#q46ZxJTCNKDhKwC$JiK=*w$p>PB7GhB^N%SFFZ2=eJpOg@SDv~4ME7U<cq1}Z+Yhla3jjk*phpW1c-Y=GJIIs5Ye16g{$#8bWn}I`rI`x*xZR0uQ<H@5eKQ9Q;+;*mdT@*SSZ~TbwtIiAw#^3yTTyN^f$<@Sx#PVopkS?tp<XR@;+LylXainT$`_7P>Z~yu?aUPoI$Ut?PMK<A}GSnrkfR2Gr`$*m2?+az!@8GJ)9P^N&YOM=|)?#SOLG86Ef=PlU)`DW}a#EGsk6AQnqz&bKuLmKEv{UGou>UN%D;$g+t6KJM8t%06%%B`Mw5D`t9YZ)uIDNlsfu{^oPS`K#rl3NHDDqzV3YB%F5OZ>wJ{s;EpBMt1@sXVUH?1bvW)N^+2o9fPcgi`IV?$FsxR6p2HFxUp`N%C!uS{(KCP+JD3NlH~}HB20*ot%bRm1etcDnm%?M{d&C2nHiJIzH*B=6{C6y^-erzf*-39j@l-UxS5tLrfi5r!+i-(ad)4HvLU|OgCho%FAzJa=QdqKB&cY6fPpLPm?f)~)<5TH<$x=C`sRwXMGb={3gE2i#xkJHY53Dp(3Q+-Kdf?w88A+kq!)`YK*T;<7&^&rkGAp@IK{gR)HB$+6qt*EmN=_mCcOV{(UlLd-i06}ynj~-gWlx4q1Q#<rh|^3AIbI(G(US&2A_3WRhNQuKAXF<M9Qw~>4Q14<Xj6!?*ylsakDS}49Sqq#8Bdmi`w<RLey!Ifh1@S5cqC2?P%x_8fo|{AQWmDd7`vzV2`d1h>bzKw)cx%t^>#Z4C;I?3x*O9Z)HLre`e8caeA?8mqBlRAT$~bdo%Z-e<R$UFtthELZP^Y$ytTYr1I}2OAF!KR%)r`;nsQjavccWV<lr2izjDNX+!2&eNwy4__1mBgmkP?7{Tr9R<l()3Onsm}Ho~*)l5Y<qx!{q$)M=7+3FG@N46zP<D9Cw<<YvZ!qa6;T-cew;UB^@3n)y~+-Z+1}v~o5a^ht_a&HG~JN4W(f^!7C*EL~Qro=XeIfH_Kod**83xrQ<Qhz%VZmN$lb)#>BHHnlJ1Wo?&xU|E#<0~iMO6)ot?co@r$;Q{mJj6YozR15KhF($@HVBg0lTBt<xQKLjCF}J^x=APHwGMpUE46*zSTvrd|d_e;&ZlMAIej?=<3ZWV!5EYI?V;|m8*+_F4@PgDSVw0$m%K_5IyqDdM9YogeA3^y#R?L2WDYnLlUadpwPhV&)Sm;syYCjw=pEn{6*XkHS5Y{({CyO)Y_8CdqYxp=o37A@y`c`y**JepA>oewmLF3Nl6GpW7)p6SaP9)8mGCHA5;1d1eM8Gtqt>7gTkw376l>!d*&S2^$1HnhZza<<*%_Wbp1g8e+X?JX)I#h5ildR)shOdgghm+Q~0?8KCEXaB5;4X-oT)qVO_&^qj6aUj#EBm{Be634!+35$ItI=MiQ3Gk}8Ygq<yoz%lSN?0t<D~1g)?nyG_0(s#)|rIPvx}iMM0xYHEp8BYJQxohTomYbyt@l3)Z^yo+DG1ffQewNK0KU)s&K2$nAEHu0+lp5qeTL{<t&8Mjjz_yRRKR_o+iuGRc!;yjNLdEUuA)f0V1$k%!0(+t6F@kCfGxZ1(b9fk=PLcETg0i5@Tab(3G`K6}Z?W?d+0=Ce2d2ZOO($+f~{YZ^e3A!;qpSDl%csc%BjFV_AQ2`UcCp6Q1IsPEFLgFU0Erd$Ir;7ar<K7G2~HH;5>WVPL*5Lfsf3^(^<>>=PK^t&^^}mf^z6(D?V-#6*Qs!d~UbHF&QC3`ksO*_4@?TMh%cd6%gvKKKB^jsGcOzB=<ycp}{zvB?34-O?u&PNosG!q|#2o-+Fp6mXK=jpQ>PU0h}l(LjWgL$sKflhphOR1GU2Lr`0;b9F&!TL8{B-_dOLLV;hdyh4C?^<++ayeY-kO`2Z6i}rbQ%0(FHjr4B*_cmzn8Q@FCv$4?(Ye?CnFEj9~l-$q$>Mrx!d*ar@@u`r3-h833N?6VS&pshhJllc@-5x3)c@c-y62>gEm*q87xUrhrU{I?e{_vk-O~sy-<M_@<8;Xkt$*}@kLc;#ca!y7$!gj{<2=tt8uJvgfIF%N(d<D<_Sx5mxHUZmggaO&&f7hQ7mxElnE#T@PL+G&$S7+Z|n&W~}K9h2jG%7VqFqL-O@|E2W$Cp2^I{xsR-dj&A>Z<Nk`*W-HjNU1n{Too_+JrsYpfq;?nvkSf)Yz&tcCj0@6#v}NLXuVU04#IxcAl^L<Ot#4C+_FAm@yDpes<ygb|uacA{f~<x%es6zN78EDf7*Qz87h#A&3VhkMR*joBv|7+>R_StZk8cd~J>RP6(|Un~cxT2Rjsg_fJ&$Z#KIX6_#Pva80=<h^0Wwl1OA7!*wQ}a-x&&B`m03f&a!$5rn^lCwUu!3A1mgj+{hG`+eVF>m3lzK+lg?)q19=WU%l=U`~8}yJ#=GwH7)nbyv>bHH$1F>iWW4thGfkyPX!8ct~k>Pg4pxqZFCMwGNxelRb$D3AeTs_|qD|)mK|d`3|k{f#Ye|X5!Wr+Z3}l?aXXvFpoE{1ggMY2-0n7670d^zf3N9!+&L}D6|SEGANmrjUq+F@FWz3nXBiFR5iMs5~n=dld<tfkr}>kL#*=Ii{{e;y%3urY?n#NNfM%%qWFu*14m|~S~kGyuK+}EgY9xRC^Etep0zQooGNlwX`DrHgT<acyzEmjq>^EXAH|F9>Ift)E1e-0u)3U|v!w{-+suZ*{zKf^{-RO}oOH}e<wf?vC!rS;T91tp{gcUp@Oo^&c_oeKSc=0!ld^F7FcLE;P!BWuf>N_%7Y!1eBRq`g7vZ`o3Ta)Am;ji)tNz}NN<uev2jEtkw^_1XI4%O;SCF6wB%0CJX=pfqXvCSVb46+hv^aM<HA9o0vu?>odV9=C@170c7ey37O`}`;s-m}bObA|scuv!EvTF504c(qo6#53Tc^W$iQoI-Q0)cbVPt7wqqfCemadK8v*SHZMP!Ne2ODm}%OJ;j5pt~t9f5%>B7@FW#F((*O8E<JDF%vop{*-!Eq+Nm0mCs2gCV?D&XrsUxgsrx(G{Ui*",563252),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100080},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R94"versionTag.Parent=hud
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
guard("perks91",function() 
local V=Vector3.new local X=R.origin local P=module("Perks")local pr=H.profile[me]local Co=module("Copter")
local has,dead_={},false local Fake={UserOwnsGamePassAsync=function(_,id,pass)if dead_ then error("no answer")end return has[id..":"..pass]==true end}
local profile,notes,guns,called={},{},{},{}local function person(id)local at={}local p={UserId=id,Parent=true}function p:GetAttribute(k)return at[k]end function p:SetAttribute(k,x)at[k]=x end profile[p]={owned={},life={}}return p end
for i,q in ipairs(P.ITEMS)do P.PASS[q.id]=900+i end
local S=P.server({players=function()return{}end,profile=profile,publish=function()end,owner=function(p)return p.UserId==1 end,service=Fake,note=function(p,t)notes[#notes+1]=t end,gun=function(p,k,on)profile[p].owned[k]=on or nil end,calls={scooter=function(p)called[#called+1]=p end}})
local boss,a=person(1),person(2)S.check(boss)for _,q in ipairs(P.ITEMS)do assert(S.has(boss,q.id),"the owner lacks "..q.id)end assert(profile[boss].owned.r91_bolide and profile[boss].owned.minigun)
S.check(a)assert(a:GetAttribute("Perks")==""and not profile[a].owned.r91_ramp)S.call(a,"scooter")assert(#called==0 and#notes==1,"called without paying")
S.bought(a,P.PASS.ramp,false)assert(not S.has(a,"ramp"))S.bought(a,P.PASS.ramp,true)assert(S.has(a,"ramp")and profile[a].owned.r91_ramp and not profile[a].owned.r91_bolide)
has["2:"..P.PASS.ramp]=true has["2:"..P.PASS.scooter]=true S.own[a]=nil S.check(a)assert(S.has(a,"scooter")and S.has(a,"ramp"))wait_(1.6)S.call(a,"scooter")assert(#called==1)S.call(a,"nonsense")S.call(a,5)
dead_=true S.own[a]=nil S.check(a)assert(profile[a].owned.r91_ramp and S.has(a,"ramp"),"Roblox did not answer and his car is gone")dead_=false has["2:"..P.PASS.ramp]=nil S.own[a]=nil S.check(a)assert(not profile[a].owned.r91_ramp,"a pass he does not have")
for _,q in ipairs(P.ITEMS)do P.PASS[q.id]=0 end report("PERKS91 rules fine")
local K=G.perks assert(K and H.atelier.perks,"not connected")local t0=os.clock()while not H.atelier.perks.has(me,"guard")and os.clock()-t0<30 do pr.boss=true H.atelier.perks.check(me)wait_(.5)end live_(.6)
report("PERKS91 mine",player:GetAttribute("Perks"))for _,q in ipairs(P.ITEMS)do assert(K.has(q.id),q.id)if q.car then assert(pr.owned[q.car],"not in the garage "..q.car)end end
for _,m in ipairs(Motors)do if m.robux then assert(P.byId[m.robux]and P.byId[m.robux].car==m.id,"wrong name "..m.id)assert(m.auctionOnly and not m.street)end end
local shot,pics=shooter()VIEW=Vector2.new(844,390)onFoot(V(X+0,4,1500))live_(.5)
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do
VIEW=Vector2.new(q[2],q[3])live_(.3)assert(K.open(q[1]=="phone"and "minigun"or nil))live_(3)shot(q[1].."_perks")
local gui=player.PlayerGui.NYDPerks local empty={}for _,it in ipairs(P.ITEMS)do local c=gui:FindFirstChild("Card_"..it.id,true)assert(c,"no card "..it.id)if it.id~="guard"and not(c:FindFirstChild("Photo",true)or c.Preview:FindFirstChildOfClass("Model"))then empty[#empty+1]=it.id end
for _,t in ipairs(c:GetDescendants())do if t:IsA("TextLabel")and t.Visible and t.Text~=""and not t.TextFits then error("text does not fit: "..t.Text.." "..tostring(t.AbsoluteSize).." "..tostring(t.TextBounds).." "..t.TextSize)end end end
report("PERKS91 shop",q[1],"without a picture",table.concat(empty," "))assert(#empty==0,"empty pictures")K.close()assert(not street.menu and not player.PlayerGui:FindFirstChild("NYDPerks"))live_(.2)
end
_G.DUMP=table.concat(pics,"\n")local keep=player:GetAttribute("Perks")player:SetAttribute("Perks","")VIEW=Vector2.new(844,390)K.open("bolide")live_(1)shot("phone_perks_new")K.acts.bolide()live_(.3)assert(K.note=="Скоро в продаже")K.close()player:SetAttribute("Perks",keep)
do local st=G.career.state if st then st.welcome=nil end end
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.2)G.career.open("today")live_(.8)shot(q[1].."_today91")local v_=G.career.test.view().root local a1,b1=v_:FindFirstChild("CarMarket",true),v_:FindFirstChild("Collection",true)if not(a1 and b1)then local names={}for _,x in ipairs(v_:GetDescendants())do if x:IsA("TextButton")then names[#names+1]=x.Name end end _G.DUMP=table.concat(pics,"\n")error("no buttons: "..table.concat(names," "))end local p1,s1,p2,s2=a1.AbsolutePosition,a1.AbsoluteSize,b1.AbsolutePosition,b1.AbsoluteSize assert(p1.X+s1.X<=p2.X or p2.X+s2.X<=p1.X,"on top of each other")assert(a1.TextFits and b1.TextFits,"text too long")G.career.close()end VIEW=Vector2.new(844,390)
local n=0 for _,d in ipairs(workspace:GetDescendants())do if d.Name=="NYDPerkBoard"then n+=1 assert(P.byId[d:GetAttribute("Perk")]and d:FindFirstChildOfClass("ProximityPrompt"))end end
for _,h in ipairs(G.estate and G.estate.halls or{})do for _,c in ipairs(h.cars)do if Motors[c.i].robux then n+=10 assert(not c.auction)end end end report("PERKS91 boards and cars outside",n)
do local at=H.heist.at onFoot(at+V(4,4,16))for _=1,60 do live_(.2)if G.heist.crate then break end end assert(G.heist.crate,"no case at the black market")local w=G.heist.crate:FindFirstChild("Weapon",true)local cf,s=G.heist.crate:GetBoundingBox()report("PERKS91 case",#G.heist.crate:GetDescendants(),"gun",w~=nil,string.format("%.1f %.1f %.1f",s.X,s.Y,s.Z))assert(w)end
onFoot(V(X-640+30,4,1500))local tool=hold_("minigun")live_(1)assert(tool and tool:FindFirstChild("Handle"),"no weapon in the hand")report("PERKS91 minigun parts",#tool:GetChildren(),"rounds",tool:GetAttribute("Rounds"),"rate",tool:GetAttribute("Rate"))
if not AR.state.fp then AR.view_()live_(.6)end assert(AR.state.fp,"no first person")local r0=pr.ammo.minigun.clip local t1=os.clock()street.firing=true local turned=0 while os.clock()-t1<2 do frames(1,1/60)AR.pull()turned=math.max(turned,AR.state.turn or 0)task.wait()end street.firing=false live_(.4)local shots=r0-pr.ammo.minigun.clip report("PERKS91 minigun fired",shots,"in two seconds, barrels turn",string.format("%.0f rad/s",turned),"stars",player:GetAttribute("Wanted"))assert(shots>=18 and turned>12)
live_(1.5)assert((AR.state.turn or 0)<turned*.5,"the barrels never stop")AR.view_()live_(.3)player:SetAttribute("Wanted",0)me:SetAttribute("Wanted",0)
local Gu=H.atelier.guards onFoot(V(X-640+30,4,1500))live_(.5)local note0 K.press(P.byId.guard)for _=1,40 do live_(.2)local g=Gu.escorted(me)if g and#g.men==2 then break end end local g=Gu.escorted(me)assert(g and#g.men==2,"nobody came")
local function far()local d=0 for _,m in ipairs(g.men)do d=math.max(d,(m.r.Position-player.Character.HumanoidRootPart.Position).Magnitude)end return d end live_(1)report("PERKS91 bodyguards at",string.format("%.1f",far()),"health",g.men[1].h.Health)assert(far()<12)
player.Character:PivotTo(player.Character:GetPivot()+V(0,0,90))live_(1.5)report("PERKS91 after 90 studs",string.format("%.1f",far()))assert(far()<20,"they stay behind")
local free_ for k=0,15 do local c0=player.Character:GetPivot().Position local d_=CFrame.Angles(0,k*math.pi/8,0).LookVector*30 local ray=RaycastParams.new()ray.FilterDescendantsInstances={player.Character,workspace:FindFirstChild("MidtownPatrol")}ray.RespectCanCollide=true local ok_=true for _,o_ in ipairs({V(0,1.5,0),V(5,1.5,0),V(-5,1.5,0),V(0,1.5,5),V(0,1.5,-5)})do if workspace:Raycast(c0+o_,d_-o_,ray)then ok_=false end end if ok_ then free_=c0+d_ break end end report("PERKS91 free line",free_~=nil)local cop=dummy(free_ or player.Character:GetPivot().Position+V(0,0,34),true)cop.Parent=workspace:FindFirstChild("MidtownPatrol")or workspace local ch_=cop:FindFirstChildOfClass("Humanoid")ch_.MaxHealth=100 ch_.Health=100 live_(2)report("PERKS91 a policeman, no stars: health",ch_.Health)assert(ch_.Health==100,"they fire at anybody")
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)local t2=os.clock()while ch_.Health>=100 and os.clock()-t2<12 do me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)live_(.3)end report("PERKS91 with stars: health",ch_.Health,"guards see",g.men[1].sight,g.men[1].aimAt,"fired",g.men[1].fired,g.men[2].fired,"cop in",cop.Parent and cop.Parent.Name,cop:GetAttribute("Police"),me:GetAttribute("Wanted"),"after",string.format("%.1f s",os.clock()-t2))assert(ch_.Health<100,"they only look on")cop:Destroy()me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
player:SetAttribute("OnFoot",false)live_(1.5)assert(#g.men==0,"they run beside the car")player:SetAttribute("OnFoot",true)for _=1,20 do live_(.2)if#g.men==2 then break end end assert(#g.men==2,"they did not come back")
for _,m in ipairs(g.men)do m.h.Health=0 end for _=1,20 do live_(.2)if not Gu.escorted(me)then break end end assert(not Gu.escorted(me),"dead men on duty")
local Sc=H.copter local Kc=G.copter onFoot(V(X-640+30,4,1500))live_(1.6)K.press(P.byId.scooter)for _=1,40 do live_(.2)if(player:GetAttribute("Copter")or ""):find("skybee")then break end end local q=Co.read(player:GetAttribute("Copter"))assert(q and q.id=="skybee","the scooter did not come")local o for _=1,40 do live_(.2)o=Kc.shown[player]if o and o.u then break end end assert(o and o.u,"not drawn")
local body=player.Character.HumanoidRootPart.Position report("PERKS91 scooter at",string.format("%.1f studs, y %.1f",(V(q.x,body.Y,q.z)-body).Magnitude,q.y),"parts",#o.u.parts)assert((V(q.x,body.Y,q.z)-body).Magnitude<22)
me:SetAttribute("Wanted",2)player:SetAttribute("Wanted",2)player.Character:PivotTo(CFrame.new(q.x-5,4,q.z))live_(.3)Sc.board(me)live_(.6)assert(Kc.flying and player:GetAttribute("Flying")=="skybee","cannot flee on it")local s=Kc.flying.s
local function fly(sec,x,y,l)Kc.press(x,y,l)for i=1,sec*30 do frames(1,1/30)if not Kc.flying then break end if i%3==0 then Sc.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)task.wait(.045)end end end
fly(4,0,0,1)report("PERKS91 scooter up",math.floor(s.y),"rider",o.man~=nil)assert(s.y>40,"slow to rise")assert(o.man)do local rp=o.u.cf:ToObjectSpace(o.man.HumanoidRootPart.CFrame).Position report("PERKS91 rider sits at",string.format("%.2f %.2f %.2f",rp.X,rp.Y,rp.Z))assert((rp-V(0,4.55,.55)).Magnitude<.2)end shot("phone_scooter")
fly(3,0,1,0)report("PERKS91 scooter speed",math.floor(math.sqrt(s.vx^2+s.vz^2)))me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)
for _=1,40 do fly(.7,0,0,-1)if s.ground then break end end assert(s.ground,"no landing")Kc.press(0,0,0)fly(.5,0,0,0)Sc.move(me,s.x,s.y,s.z,s.yaw,0,0)Sc.land(me,s.x,s.y,s.z,s.yaw)live_(.6)assert(not Kc.flying)
player:SetAttribute("OnFoot",false)local function pick(id)for i,m in ipairs(Motors)do if m.id==id then return i end end end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
index=pick("r91_ramp")spawn()straight(0,X-640+4.6,2000,0)assert(v.ramp,"no ramp on the car")flow.enabled=true flow.protect=flow.time+99 frames(20)local car for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then car=c break end end if car then break end frames(6,1/30)task.wait(.05)end assert(car,"no street car")
for _,c in ipairs(flow.cars)do if c~=car and c.obj then c.hidden=flow.time+60 end end car.wreck=nil car.hits=nil car.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}car.x,car.z,car.yaw=v.x,v.z-40,0 flow.protect=0 v.cool=0 v.speed=110 local hp=v.damage local high,least,upside=0,110,0
for i=1,240 do frames(1,1/60)if i<60 then least=math.min(least,v.speed)end if car.obj then local cf=car.obj:GetPivot()high=math.max(high,cf.Position.Y)upside=math.max(upside,1-cf.UpVector.Y)end end report("PERKS91 ramp: the other car up to",string.format("%.1f studs, turned %.2f, my least speed %.0f, blows %d",high,upside,least,v.serial))assert(high>7 and least>90,"it does not throw")car.free=nil car.wreck=nil car.hidden=flow.time+9 frames(3)
index=pick("r91_bolide")spawn()straight(0,X-640+4.6,2000,0)flow.protect=flow.time+99 flow.enabled=false report("PERKS91 state","street",street.on,"menu",street.menu,"limbo",G.limbo,"failed",v.failed,"NoCar",player:GetAttribute("NoCar"),"OnFoot",player:GetAttribute("OnFoot"),"flying",player:GetAttribute("Flying"),"park",player:GetAttribute("InParking"),"copter",G.copter.flying~=nil)street.menu=false G.limbo=false down[Enum.KeyCode.W]=true local x0=v.x local best=0 for i=1,900 do v.x=x0 v.yaw=0 v.travel=0 if v.z<-1500 then v.z=2600 end frames(1,1/60)best=math.max(best,v.speed)end down={}report("PERKS91 hypercar after 15 s",string.format("%.0f studs/s, top %s",best,tostring(spec.top)))assert(best>150)flow.enabled=true
index=pick("r91_fortress")spawn()report("PERKS91 fortress armour",spec.armour)assert(spec.armour and spec.armour<.5)
_G.DUMP=table.concat(pics,"\n")report("PERKS91 PASS")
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
