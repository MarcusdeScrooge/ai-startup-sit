local PART={route=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpk@#t0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eNLs0qW1-B|89Xh}#$dSg>I255Qs%D*`>yxSOqP3mfb)nRGV6BJ&&zX)!zJc>ywIFRkp}T-uUbPKF;y|3CT<C2|5n0yzQ+NQe_EoFgWs84FC6*+}EmZka5%F<irzEl*W7I2&k)%G$#!x>ePqqoq8=;Kr})ZDJNN5OYk6pfJ&~Fs*{YU@#cJ;FyUg=gq~-o^MEG6`t9^j8!~-<&8`D|EpYIk8+(QC`5YWM&g@?oU(^u83tk)3C9E7cm89dGLz02VV>+qj+CTCq2nb~^tY-`4DzR*F;6*ja*mMj36(L7Cp;7iM6wMWL?lQgA_X8_38dGj=<5y+BFJrE!EFWy*Gdi?Ad#02EFA)eXW#^2ut8DjyfC4ZrZl5VAHzFnBy+|sna-smGkNd%1Ukpz^G)8XyvKQ%WCA;o12KtDo(XX(i7ZwCnCJ@6+6ODdSaOUid@b#jSi17Dwf~L>6EGRF>$DJ%2<7Pp#jF4y3N+m5f2Gn^h@WBFoA>Fx4_!V)SRmqfD*eTCLQnug!~xh=V5sp@{0KlC8XN;e(_c!d;wV{{th^2oO{14rnl_4aRtSg(4Q~9el2VwaR+?1GdL^C?h{ysDCUj0Zr?ej-x{{m@AUsqF!-Z(NWPo5mWPx{V<e$~!?wy=-&RO2e>0rF$ld5$ZqUjf|NBByx^(m->v=WZdSNRVR4ibj?II1%Ge;av1vbyW+6$_taYvX{0hGAmI1(D+48_Wg@u@WN5I@AWX!BoJ2hyz3ehsYrjq(USVkbnUUK%{CdmeAlpKvp;(Q*3brB!XWn-NBS<<bVeM-f*QTdI=~%Bs`{9a%n~?ZFq24z=0#ee`3k+#q}wilu9c}5kSB<l9)zNoeU2XASB>-T4V}4-vtwnobx{boTfc=0@1m=-Webm7&?;BUig0NRDrL0<;fYJz4A>=A*HxR*SNSDWf!?;p)s?D+gdvnlxE|*rhTaC-#AsCN~RI>xYb4*7YmNmSQ{5K6PMX9%ExRWQ(+#Lo_WUtQ$79EdHr^mN>ax6QM6BG%&#wA#Ys21VtQWyi?XO(dbG%r93!31d{hjR_3>`>nP(%`vi1^@!oKS4!zB?H(Wfm?XBzZwf(|!n&;@F4^YHTen|raE8oIQ+ahQn{cf3p{LX^7M5zV<l8cu^lRoqH5w#KgFFv-S8S0sMu^FygPmL0KbJ)w`HliJHTf9N(1_uNN!t&>F4n9zh>F<^#gT>NW0S-7M!x^Yr_y)ze{e;3p0{nCuHIct&Ubn$rNdLeG>jjEjAnb4at{NfZz1t~5(N-o^uV!1@ZK#mb-=?KJxT<Q0uuC|91m4Zs#PUw?5Xe)Ky+H*AR3&keA&L~zKVSQL!?#zF8bt>4I(nkpM^q$Uyod+yfbGBs1(xAJXT|+m1CZ7y5HqGGPuG0AKjqe<;5hN8RUd>8Ud^~T54y)&`&3sf;rWoVEjAKc1#(56o<foy&HiEJ!QV7GmXMK{->lQ3#v@m;?#9<4Nq|tT8;ba)bbKMyke!X9=Jfq|XMu8c{F^lnwe8FhJhH#+SNMMAHD`)xguPesOvN+|sU@~mVE|*=dJC$o7pDxhG=`yLRs&a=;y-kA}OOjzV_b&EUDZY+Nj$<6RBrYKX6DM?r%6L$h<_M6q=Z&pBD@E$M&Pzv8emiuRYJ_iLV5MSluRZ*HI=7OwnsZVC`=7gh6umhtKf0&=KF_^$8w<JVb^2bn7qe&27h2vx#}#Ms`?S(WHZ~U<PpCcVGnsc!QyCvFn`GG2wcp5DtnBE|ntC^h2nrhqi~<C7%L+0_@uwQ6c05=d9~=&ilZNJt<J2FyY|m_T>|FxV7%Poa--pdD!$!se9c);CdJncU5Xns=g%}5biKxLuF>-mKZ&@QTBXk{6;mP33@&lOco)H!7&a&5C`4uA=nS=S`65iTM5wbjsiv!15QDMuyC9m_NU(d5G(7GHJ8yOf9RmO6L`IBYUnCiN+Cr>cfbjq7?YCOx>b)muO5y`Mw9wlTfG@ZexlBtz7&Iliz{45SfDZ{qhSTU$fVN9Hgg^gxPR{k|<za|&VMf4NNgauljrB!v(ul|#Jros``9Klhe{8++fkPgy^<U4GxHsUvBRH`sbL?osGMa`Iu$lt{iekrg~pGrRgga2cO3VdVIIp-zoiRD|@nYdw-SDlRwGd5i(bNHLol8tZTcJ9vjD1J8k*I1aNcwRC#!i%%!DClK!rD&a%kBn2XOBMZnbAA*jbkT!jb#J<^v{gClv-6)yGf!4>jH8VtE}3fE8^7h;c+St$dm10Ez>4&dGU1Y^jhUjoiAlue#jS>oemr|6=Pa>5qh$X@Yd>1tQbeOv<8*;a(nT{q;1@-QrRXYkiffx<;)2fBStfFILhYvOejHmyGG$~msB=|ygDzyq(<VpDZLjq5WMc!a{oUzV&N*^2OgC4gXp}OlbL!R*+vEo8NnC=tvh*9LBqFwS*}^%o@=#RUN~4<xH0Kr?W#LuBYiMYA8mn-!3dAZfyJwYm(SG49S6LR^Y&ILqDN946(zr_VEGUhmG!4){3lRc+bN#;Mi;BwCoY0K#=10cEG9ZS%ETbT=a-1tR<g5Wk2yAdjt6ai04Lv-7G9Wo!*Y(US^X7Y)<k1pny@!Uz%%Fx#xC5C-A;aA<<;TV~51pJ$()|R=3Dj}|UHgfY@F!X3zpm@LF3LOWcc;lC0V%+VWt6ih$z|bk*35ij?i6L=a;N<AJWVE@T^@FMx~i&50<8=6+M-;xc@oND90;5E1j;6`suh(`(5-1vIomk4nOtDjG73@<t17B;t8xkD7Nx2v)T2<&$xlV0s-}UdILXVr(lA#fZq0}K;lXqh9<-L{0Tr~b(mbLjPEBCeaJTJIPDT0QflqiqqotXF$K!3XY{PLDbWoOgK$+`@wLTnabCh){$blQ*a5$9P>C$);peeOH>gDHW#js^6zME2XeQ%pmeb0WAGfFAZ_>cZi8JoZNB)pMp$5Nyry>}2}*RZR-x8(@BCWDPKWgaOjgkiye{Nt?{&pB+;^xs9)LLT|!V7ull`MtEW(x>$~8l@Ng>q}ck^Iz+inu}Vkd6H(9Xe10jyQh<rB($Pt>svH>`1tAHrKp&&EC3!A89q<FE|j0BM3rl$$tHjT!$1HmB9cyJBC$YElO)$3wBw6aOOOPmXqJR2r;H*D3;;+V0000G2mqJ#Y&GdEi~*ZKy7j(131JB0tQpezw4q_!cM2TM(dS3!`_m-sn<rjA&O%`0IkQchpy8h|^a60wJzjg|ek}Dn_~UZJm)D?@b?<=zge9#su}m0noYzDlEH5*C?u{nb{yZ<2vhfW0l?&HWfK2om|7O3nfDjk7&BB__idMMIBXr}$G{~n5LqU@<jMp{cW%K7YJ#MXQkR<Q?JX@D4N|H4dGInCvRd9F{dwT3P<WOPXr-DuV+RZU-1W@`IM0cz}aSMLXW`uSL6^K$vm^#hrK4*S*w_2dO2SIKtZ<V$XY^n_~ko+$b)j0<!TAfKQ+w^@p0A%+tDTIs1C044PFhY^_1g1+(CLtOpqckzsn;oJ!+hOs2@sRW@X9peq(5PD!SGTd^n9TxEl$^(P-+uuhY6g%q1KnG9BjY!A$!Jyx5b8Ub$;m--$MCE8E^(YDA^6|$a!9Z?l2spkk59M`=U8Cw{10^0vB+g_`SX@y3D(fa7}Y*)?=KD&)2qJIitY_lG-Q@{Czvjbn2&T;A3?}18I?BRAkVl5;s;N@6xpp}7mjuUjj@C?f+7PLH~d-e6baSWR>)XH8G&kj3bR}?!-s%UME#B7aOUV+nw;oBC$5P76{b3A`{ywUl!(*Q*+IM1lKDQZrVH@a413`Dh>bLiJ%n)pX@^5SM0tYVup1?=XMW>?(!SnH-xstB6~(a~LC%ByA;;gH7j*`9B^dn)jxQ;!-r{#3_7(KXOcPZZ9UAp&7)D#i0bsWtbnR?73m%gTBa}`YNQ@-D{Z15S8HVL_#=<s2M#HQj%I133NV29)+B4X$G|Za94>)IU9Nh%7jg24`IauIc#=8p_t<FA5H-|g{)dS00W|erfRsZAtJ9Bh|LV0LHK38h!hD!VkBmSCbRI+MeIrb%tGddKjRmYOV^Cfs}ly%t%LK#nkbZiXobs!FFf%q|8nl<MafE=I=O;|7?v)#wUaB2s!`OwP&;#dN2dU*`ijGR;=L|DClbDfE5({w~9(K9K_A1X0ZfwgC7gML2mrwH1ZScz+LEA)&s`h?WT6UGNwfbHVz0aj@uIa!A4ohF(G0(Cl@4%<Lx)exAF>c4(&hJi~zw4kQQueosIaE_b$<tbCal1v7J^!O`8uNq2j_d+7nd}mudqLCqd^ekgMQ%qN*0gocECQ8r}F<rCJXGrm1^H}X>qk^Va3GMyzLuk8YaIx__y#p?eD^!glcX#hr-YhS{NMmbk?vC>7RyV>tzg}>JVoe2-Xml3WM$T3HTa7*Byn|o&QqD~(7t=Fhn5UmtKIxsrij+a77w8qqy<EMlSX2Z)e{lZ=z&_VW%=h`OKV&G>YUIR8sgR|}L>fWj*$VCK?&qPNO?6K_Qq`cU#ru3Qz_nwfFyq+Dabh*w&*N;ER||C=y2euv0&8<;<-pJmiz?w~QA)3j`pnGL8xia}nOT$wjs2P&mgQtK(`wbh{j`261y=_D?@6Jqfdo698%uktiRfL3?RTVCeQ)bHZd1!xKT0)z#pko;tOKSzi2m?{jyH=hhl|~5ynh9Gb^Yqs*v_lg18)}h%1WcQql<PQne8_H@B#$;I0#Qo(>H{~R!A1|mq?Oj)I$x?&76**H(ZdFUsn2Yyr2R=$0y=`xEFFpD6o~8!C<+~d=4hFSSySxVr#_gK~W_h{0dE}s{Y=lJ<u;>OeZBar6M1<+#Z*g;es5#3KF-Q>|ER}K_`Kn>7hfCZbd-(#AYrTEP6<b56&DMqOf8)k@6P7t9_jTjSgK5+pfjAA~vM-c(zN(Z=3^U&W`y<W$_$B88M3d35)C#oNRPlWU2nNlu8nEst5{gZ@k`Ps(-<rmEibzl6awKWW=k8zjsXA?xPgm4Nzkoghm&C(hheU>8z78T?hieYOLoQl!RLzaB|TW`x2t+ix0A-P%wC2oSs>wzIeE`sC4iv+`$rJV{kK%@Va@#*=@NYXyOs8W-D=dg7HyEj_nwN)494ExRJahT)w+VkK$GLd)-t+W^C=rAJ0Ble(uh*(~i~3(}0}Ve{9E1rfs>Ag;I*uFsO5BqRo<<VVL+^ilT6*Lu@nuy=}>y`N5pDHXZvk3Nrgc)a_sTZ23)9->lsI(4Nc0PlhU1NT-TnA3g*DgO;}R!!*GK;uh0z$oh2e1;Oqo0e~-osbfnxD)z#{BxOQrd5CO%DBC-FQcy1oy&AIT6G=P$q@BoVdEMGSnU1bLR^pT9$r~C6t0=i&bA8}2YKXe?!i9}EisE98xCOy<LrH5ohvuz~(U?5y)4b-C5RH{FID3N{NHT+-cUC^HEwUeHbatI-%J%Y}V4GGCTB74EOxjtY@%e-8*=xy$oOq7H*745m1%eurpbQahA|583x_lR-1UhPm3(EUmFDE#pj0H+(7|9@;S$BSF{m{eLJXmYH4P4^xuWhK=^OSWaCk`>PzbX(~T;=_nw@cMTgZ{LfHCUB$jwY9^W>Mjq3y<8|J=ajw5#%HSX3sc!s5B_|z0w34@PwT}Jc2SFBpD5EpFJ}Olia{KsKxO{Z&ID#2`ezE^7=3wz>7=|2EP|mL{hX3^y&%X@!8msViw!pXnQHg0Hlo>+^PV1=(byfwg86*j`XALbjv+xJhB-OHu{i&X<qa&Lb`nhtQRS6o(gkt%*{Sc^Gp2tB2P>8M58cUNByljJ(CVzikqAEY7H}2k{+9%8gL*+v~vU){3*CEr1#B&EIT)-om?o|3!)>kG7efXSvI>mMCwO~FAdeP==bpE^_36)mikv^4MwsNNjMVMl3qCyRb)2&#N_2y9)*Rd{@`m6o;|2jHvpiGhg0raNU5cfQjUgV3IHwo1onivDW-JHvYt-my)E^b2<+@kNUA~2S`Ec~+FH8VGfK{tk9FAzKvIMSZck8ABr`>%uAPyD5&jzn@ti8p%5ll84icy()7zsB!ztvPxuMW8lkUd*YePXxFS}pWp#3&EE(p=xT$)?Qc+ph@0YAxWd=dGw0v+&LSV?M;2U6nd??-#Oqt=-N{HlH*1aJWz*J7~wyzHCoPpi@ICaPw!p<5y4Ft+Wdp#D&?Y!`V;N&;&PB|4NXHr~~Vk9;iYQY7le(_`?;8;hWln_!95E!+3b&H}OoVIksAJp3`H(kk>lntchmu5`}m086U7B`V+qR|5&d&Z{5wbJW8zxD);oe!G!br~x`v)<)?Pd)+-640fz#9z)McEj1|N@Cuk=nk70Pv2L591yc|+wyUHYe=+SHcmWJ(KzMY6Owj0!h%X8ymy4oN36;5s#nFgOxa2`jQ3+^L71A3#6U0NN?Pzdd7M)3shPn|#32!pX{8fH26$`*qb7bM|n(s54Cyf#jf3F9kS<mSi>F8+`lPs|^^}yLPnr`RvMfOFljF>bPuh2)=qeaE4J*<L!Y$2D@thI?c{Nv&jtd9Z!^ua!krA=`RBY4#gP5jLsT2;-7@MnVsVS8JG5D;Fk`%bSd`ze(X2v=!u8h3_uAc?he%n?+@8@d!P0h@r*$R37kk#9P!wDA&zs1ZUlgJV33dKxl*t)~V5q6zwGyFx|UZ5BDgz=r5<wt7D>FDH{{1n&|8X$IOsIXAe6pwN7?_{R}~=st6kP8=+pg0^o^teQ?qLi9l9TOl3$1!Isl1+X~^qlQjAs!vpN9ZJW3-`718XYnkeY2lN+B6foa|Gej_2&TjZ3xaC5=T^fC2-Q4sF7lN|{6%EPh?&*<7$$??my35zr`bUH>yQJBL}w-d88rWKVo=wDn?W_FYB974HGfZs!f67`YfP^ChX$S&NE!GeK)wsQ_A|ICE~p<Kp(Vsq6ffzE5pe#=k>B)TA4DSveifT)D}0>bT`pwc5Fq8GRL->8aCHY@7ikgUSdOq+%^2e}m=097>zmVixuM)PH{_V#O?eanoNyRuq7>WApsxwVD|$J$>90Xr|BpC>HC*sIQc>n?dBC89vHrN@me+9@{|JRK(T3o@PevRW<B!T0hED|XrKXu=XX6M{fPgX}?Bgx_@K*FnG&DSOHCu04st|1mrRfP?Z78j(WG-PGIXV=E1Ag{+72~g3Ix>dS@GP=JK}obW`scC;R)Xm`P5fSO<CpOjeb5Xj%Iy4P9Ol^x9;hj-50@^36OM8JRA&sWeoM%<B2;v97Yp%OTI`585<}@h&ry%$fPybsU*~w;pb0F(fgL01?sS^iT<jC*4AXoCVRcV+=8EIdtBPj|FvT+Uz##Mh08TiHta;ZfE_}-=OzKu(Jh@v|PUi&1sJo97T=bvo0pZAqtTiFhd(5g{cuQWDn|?jB4bxURxPudEw}+m^(J?SiT#<M{F93v=#G`O^u|SkX!a!Cj9YX`7%zZ-*t8?Y13WCqAuTxJl7AljJ#EzHC*C)KhMR8-z<)ryAYi9Zc*taVJP8_SACR)@Sz7aTBZ{4XzPLU9jt{vxbYig%PzFsgA5zd(~Yuw<>sAV#EYE29ZO9<cn`0+fD$LV)gi4>H8m*wuyhuX@Es`|3i>Nu3$!mYfOp~wqYUcNOI$xuL4oQ0kdm6R~O_2NTf=;*3m8P??f^@J@b=elK@t_4P=K=Ww0pcj0rLQ`jc%64HT$hKrk@7iq#O?P7x$C}V+hXn2_>)tS+I_vd}IF_Y+_baFZ-Z|~8x*}Q(x}Y8J6X>yd=Du2&Yx&M!2k)A#yaa0|^ubZA2}9+iI_R^h%rnDca^n}H)!n(N44OY&#CD%3z_~%i>{Z!UP`uT&&y<qKRYby_vbtOPf~}((0*hzq!rpdEllMYhqqEQ8)beq^D_?VUw&D{pG*E}u<wx6!!5obl{L~J#AmaF0RZ=%K+dkr}A+cUh_L*-<EZ<+eFMwuB#CqZ_p7<CsK*Mx}MSmXzvj&5S^HRi=k+aK6g-FKLaj$dRQ=dEI`2v^SE#|TIz>PLM70bs{q)G%!b~K#<{@p1+@u{}t16`ttI;%7)!4$xD;)~nIF@(l3RwdzSF(VIsv37nV3X^CsE8ipI|Gw0&HwKZrRK1X{=%26<55qAD9v;mSNAQ)1DzVBTe&Y$%!_Zt{#!-{$chvs|&%zgq+qKhj5*{BdW5U5lvIaal;5ut%=mIlnVUI@stQqA9EEY8)*&JZ>YSE<WVn9>N!Ox#v20>#H5cIO4PUv~z3V5&k`1AIA?J8}B$3-D{u7MZrgSHo17+XeUILFZ~$h>HL4MO0UHp=LEBP%k*&~h6(L&1Ei&`aPk+ls2pXR(2eTQVv0rq>#soepsRnO)U~9&oG$#1`h5ky`cKN9!_W35I#A=rx!8t)AA_JCiF)C3~ejgt9?SW0{(RrvplS7t44jurDCl4P$dk##N4juzxf{=+~6d@R*d+jFtV%h}%AW*25jrA+V&7o{1?fq59B5{OjCnMT0KZXm2D;f3XyhX;ibeX^gv3)UTnRp=KusqdB6yfJb1fpt^0KWXy)<zpJ9zKAv**8Vu_^4#rF=vt7LHdN)u48K;X-vb`R875Rx5T7$Zi9%}R}rIVk}W~XA6dUB%x^hwr8%{Mpu5HD&8d#D94JLrh!8LmT{kc~0Hq(d1g1(cdlZ?1;}h&mSyT>*^#KTG;#AB~S;4JWgO3E5wZP*Z7L4#c2xn`))>I&ox%0%7Aq;RT-76^}5vT+BiVkh69M6nSCi@wXo2Fe^MP7Enz3=myhTk!s_D?`D~M`c{(BD!qFC1yPaXP`|^UMQD9wA4bcc>~Y24UUA)K#Ce5JM^wYB4)3p%V=S0qC+h2K;XM0rRCYknz>@8h_gli0S+%6%!(jwei-Y*QzOwz*-JpC`=}nU9$~uV}_J*U}M;n9{1n1Hfk7&j20g1Ku%w@agxrb!rQd%}+5Y|pwn346SVWGy?J7$+wd&c`FEBK=!MWTuvIse(FlUI@Et)_eu$g^%9%CtzWzo8q|xA*>ea+}jmfkKIht<h_;x9M@cGI#ps2CEb!YYwm2-d%|+ayg8_Fooz4YvitOl}d9rD3F&GXNRhQ|3kHGSG)4f;mu9iHmf{sUkYMKG>l>01X{a}bK_Hg98N#VhG)P#%B1F1f@K-<qPFeCn4SXJC$I#AtK3$nN#Q)GxY!NKA(4g2^`-Td1{9|BGrilJptW^k1jX)^C<<~=CueOqjWKXl8W*vHN5rX|&E`B+JB6_Nq*$lsUs(3zb%q<Rp2)S%7zu=(EVaH1*P^1&l`9a*Di-}Cvd+=1j*3bRzstbrb{%yRjmJN2g;_zd;>PAJbd{YX^v#7KFexwHz%Fm=6JHeel(=Kt!TreFuR9>IX6AU(nwtqgp%E?iU?h6OPFj}+r{sf73Oem{ED#{dv<6T_G_%+oM_*DYOE;aB>@wHDP0z2TN&3Djb|D!AbkUbf8F&-}k>buaXOmGr!@%kV5J68Ql^8)<;3ir?dA@?!!|~cQ2@ka2i2iRk)(9(N0BPaZvacSKz#@y}e8S9-<e=wdJ~dto{Fc~G=UQC;a^Hhez!p^K@kOE_%S!HUkpCn>5e!hGC<*|$<={9FF`Wg1+kc1U3nrW!u6AcAQ=s-dQ^19m!5<EHn6;id40^DsUgt;GHn`8i*#BverGm_(Mk4|tEC!zQxQTKd%=?J)+@BSsr!|%|dpjDr0p5{@*%98!Q*;&u3hRVkI#w@vtHo=;Sn-L`mFP@W;g(1t(Kcx>!<AO1965KC?X*va0f2pN-q_{1Xa^;SSFF&!N6;@*iGW<}end?PmK_9}D`x$PUgUvBSRys)KcKBbQ*ilwU0xkHXo=2D_Xam0_A8|D(k*W0rbL!0Nx!6WZa6EF<(j!=0=9*A?pO7NHO}OK-rjO{i#=wvm`3i{Hx2N{>ISXEH;i$l+)l&&Y+v=eb#E;@41U19C1~6FGDVO{`9KFn+<17N$X2j5BE=>AFiz4*E2T(k*aCINxZ?Su1kFbZy$>~;y-qmUXf_A_oN^>IljQz}ykl0z%E*6MLXWv|WpXR(ps38rp~uPUXw1AY3FrDfg&l*bvo$x=9&O8N&@d2q{Lr|R#2}Xw{QA;#K@rBsq50AE@tg4QX8@cU<+rvzTR4JAj_qyzfj=+B&h@7`y+Ys~$Gi;+A;NuWmNhkT7w*~ssBbLF8`34Bgpwpxc3=}WwHJnnVqWlb0jZ?&?YqV6c&*H1-4th^e-jyu`6XEj@rZOts7uYBs~=|58wQC^6e_}E0#RL52bdn-0{W(sn4lV>o<j_#?bS^LhF^C~@roY8W({XUFRcP@Ya-5Wl&`x2mbgpdJgX}w8L-uWHpfBSz1&c&%1huTykGrb_HgrD?em1EizJm~m@MJZNVf>6s4-TmJBhA+lrkFGk9eLK?^h9}>gVS$x6G`vr$gZU39C_A)%nen?eqQieM}P(*s3Lb9-@>4R*t&@ilxlDy!AZ{7)wz<Kdk>;WW6}x#AfI0!4-1_kbg~cb_{Kzzj=uM-;(ic<fs_zmUWHX0`xPWX_N_U8O7Jcj?L+esR=5^Q*+CSQZ@EBaiqqPi-!y-ajg;A!zXZ>bDcBUJg_Ge2Hpa^RNhqk>gq+YIJRn|DfnWf<Z5JWr^S&~9=lpgd%ZfK!5F(Me~DWt43p)F=pjz{9ZobANDwmwo&%X$M2{NB)6^rTHbimNwa{fHSp2bNSBo?hx{)T90yfdr?48AP(J(5v1nqv;^$XhQeUVsz`c|7wLIxLnH3mgqdSz*CL%lU3Ld(e03s25M{>(<#LHw90`QfrlXEbRzUxA}2_}I>S_}W@C_uy{3@UR9he@W!BVTdw7h<M!1QfOmPeB~GPpAn4|=HP*)P@MtQOo5NEm>)5OfBs$>+;s!zf%>&rjWi4qJU74B8k>RPUQhVii0T64KA$5Iyks1PM`2Jd!0XB{W4~wlTqnq{)h*#0nR|$^WI(iQZ6}J4_1xbt7C{Ab1s(|tM*|$AYS{5+6rY~=07CXoC!Z(<A9SRIh3d(V!n*FnRWJxu3ne1BTbC)&#1Nu^P08G`O%y`gI5G2R4o19kmPn8*ro^&YDNcPnnihTA#h%9{y%_;$An`A#zCdInZ10oI{|(aTYJ*PGKW1&=*c9kSXp&X)s|t4+liBfF)jw;ET1A2^Dqex1no3@nV%8nnBF4{hwyMyN(Juw8%Ch_N`D5Ev=_fp-FVb7Y)D2e@RK>9@#yj{w-b`yPDT(lTS^;$Ex_b!jaG91unc7fuJ81djF4@wrp=ew(N>3owt4W{YoP#PKjnKTgT1rEH0Cr35EBc@Si7ZuD60>rY%Uw+dUGXfW%QF~Rln&p^<tZ<&`QVwE+d-_>QZy}D{E=8PYi*@M*X)O!ctfN(wdeZ2jlIuJ07Dk!!gi1D%x=~O|Mx{mcwkTuss-807G;IfXD(Ne|EuB(35nX}q=(HSE@Hk-{`_0Wa`)V!oa}bHHSi(Q%U~})P3Bqgp-<06Jx~c+Qlp0Z!sHc7MO^tG7_eRJRoSd=*f>uv1kSd)mt*~i4<8(c^+z5sX+(*hCBLD;Ym%^Cx=jr>bVea!ks<P6^@sP@Xr~^qrK^#jE_xZG^JBs6(kpyVnM%Bw?Wk1aDqiOKSh8@sEQ|z&%xIR-!=Fl^=8KtixDUaJ<~s$|3TpHaA(EgxkBwp?QadFdgGf5YzQDD{3G*lo-U7D7ydr~sF2qIUSTMo>U6#}kX1!r(y*T^IJmc&=8ry^?ZIu`TzLm$*2db32e^5TC#vr3+G2I<h<&lV&r{+S=*7!p$((b#VrfAWA*bnR<qo1UkkO-sRe>6S;8E^OGX(?PEz3qVKCrG^@?G(&lkS-qXYhc<`@I(R>J<SU^wA{s1?8}V&^>U5fvb10$(BhF1I`w}CyM`nrR-%0+hdRK)2YGm~U=aeU4lJA^RebGyImjZ4!2z_Zk#C%S#EQe^QEzj{f+&Z+DK2kVJ46AO9hE(4)#CM>&Y?(m@Kee}9m9NB1N*<ZjR;nD_~NWMi*b>L$v_C|3z8ntt;vS4AwQNKPQoIC;(`ZSIkEueU5H5-`r(X=z`S0s_MwagUMs5SY->OZK@9};hG*_uKl8G7&`<~xIi&!G&=QW@S-y$I)gzoFhUM4&a1=l!!~xomCPt%qvCyR{1=sBFq%yNmlVF_M%OXR{q*PP*84(KE@$b`>v160SL=oJX(^6`c@rfjL5MnZ-$-DA2U>_`^NJ)b{??#s4gFgiC4djS=tv|5N9%f~s8NBFs7OwD)T)T8)&GO+I{#DH?xqDN{$^J(?_ja!_VXM@^0FyIgg<7~d*^wNo5McN^=tOKjhP<F(dYIMLp8?pUfMFf;pKK_n{irh;Rgp^3;dOzK3)&GZr-pjJ7vXrJ<HE)1fa|pt{=T>^GqDmExGni&9YM?@P%7W?!GO0=<`B9i!&YN`{q||h2K9V<g=am)=ze_v80L!>fW+#zEm=$<s3nV`i?ud6_Q9bcgmV{0Mh}c3_#D%Qu7*HJwc_a44aG2y?hz5-V!k_@I}M)7H`s<1Wzd0afLYi>-u>>fama~%V8U8Zv1f4e1^t4?>uU9%f`zTZjXn<C?An|Oe4GJ@@=tS`8dz1%*u3oXT}I<#H%austhfiO`EAZ1Uwi6rvhbQzN}ERC0r(qv1uKG(qiRk9Hf~NEROjH4%9jQV$FR-w+B#HPk>WC-Trq@Ypjf)z9c7>t3AIvTXNZLoYa|Kc8#T11+5WSja7zL-lk@Ah*-X}_Jl+akiR<!XaE=iMwmk$L;g)BWj)ju1SvY5J4wOoQ$$+`p`14yBWAFz<WWxnAk|cJt2F+|d#M{IX8wPKuBll*aF-~J?y8!`p1ruXU^!Zg`0QmvT_FB?Czukk7^bA%9q@y$0^C&`+|GrhY0V53zPE|z~En*Bi5IrF<o~~^pQsg$qXlHRsd5mhCqy6sTjTB&6P&x%ac`RUlNe)SrzSX~ka>P5tYY2?X2NbI~$};eg)vivOw^N2I-6U;Xq8i)AQRRW+<LPJ<D@EVT)={VlNu~e`=5dJLm#VtJxAlfx<=hr&wBg<)^ghi_59-)i+@^HkodoV?BQB!%2AfYF%VRXTgdX3_>HFJ+CZ07ktcq?4wKxd!@E}v|R$jbrz5zGO0w19hJJij6#Pl?3Q+7!0^d|Hs=VU+i2~LzrO&4)17s8%%U1oZ-t$&8y?PHc~2-$v?j_wx?O{UjGMD0pKol7@X@d9asoJrkcaN?hXsJ3}5Ep4PGDf~3j80Wa=;Yy?crWqnN@$W+H8`rQ!-#C;(c=i+{0@#18PD_Bqtr^3``&oZ1E+R|Z3NC$n2rxqGDRf_`w3`CPTjKr>H?a9hRow3o{ZKMDmhQBoInB%DP<K)sAy#v@F+pegioG{2I^q7X%{vc@5BBUV+R9+-n`maWqu0U=K^GYf1V>;L^VkGTbIgT(0%`?XGw{Gn4J>|Yh$!38xE4Ob5>^89I^%VKs!8`&&Qx~Av95=1JP%A1-eA7KsBC%=Nd%xl1n3D%DNY!Q1_iDNV%Aa+L6LC5?j@M-0WpD2y7y-ObGaYRMzzZ4J&#3%47{;={R|Wnd3|2e)A<GJa^TZl&^0H8{;<aL$nTtrmS>t&d)=IjunvXpL!bqkSUbrwB{?k|%u+WFChsF5)&>O<&3ZkMDY&mN$8>5;mzlbjmLS&xwZmBN-kiTWih)Jv2b(lBcue=#j&NY0ANRiUSmF1BV_dB;BN1zJ-!Vc0zxiOPRAzpx;trTILo|{WJpjMfTZ#-Jqw_&UhXjpQ)wL`E#T*M&W1=V#B}+6wpW^KFPac<&c$0LwY@HJ8rqYk-?C8=18X%mOgV=UohHMm##O%(Kk1zMh5}}80cLhiQTHJs)DBy1O9wpFN0djfhCw8wcD$$p<WCrBPl{FA=C??={S~7p4Xhbh=sk8)k=!j!el^@b1is5nGa;L!t%tkVp=vo`e%yU(VVB<vg#En&Jh4PfHBOr=Fcc0DwVv3u6!kx-r0eiR0It@?^JsNZLv8j)dDcBlT$dHa)AwD)vT!W63a~?U8Eut3tf(Tay8L@c_7ks8dSYBkdvOw?9w%Dr?(F;J4rs)udm~mPID3lPe+}m%PxU7fJG73OBie&h^#mm-UV@H#M1EZVhC3v_<l>H&=&-E+3^jBQ$YuONq*Erfqhv(lifW^F>3d2pw7=?W7l{HXUv9UB>)7j!;&I}DiNL@^OKg!g7;G!nW9@Qe?3m2&<V2XHyOV*$vR29cj070{qpdk$W0)kRH0R``oFb8lUk#$m63ev@`W{zYss?<<w!I)YuZP`(iQ?MGG4`!LMpYw>|CK+CkTwK#jL{RcNgutbFS~`flMH*b)B<CP*g-=r-HR`ld8{R{CrHw^yHvHx?5*j}kwNz7a;-W|Gc6>TMr7&XfNT*ZT0A7fisgHrP90rm_Un$dMd^oR{lj4#+i{0%G{5JhefSq<kUU~$bgEsfd!F-O#Y5XUZ@*V>v5|U|WzyGUvb&9z_x=3~o7I&PK28N?S>q}$6OLwG_gph-pOcsXpsw!^Y^7nx75y$Q8j@;CQMZiLE7w{z55(2{pN_}W#fMofxjkkW;zYabF47QoBK`e?Zx|8dd;cw~1(3Fz0zt4dr*;L}wd}?q)E^M?T7J-Gk^{NM)a)$oinzuaoGZ%f^lVA**+T39#5EuNlW06EVD}*g@az1#bpY$B5ta^^711L%qp)U`?_%n!WLR_X<rUSlyFP-ncU=D)$2gmB`6n2xPOMX${@4iFc(%>6qr~nQh`Gwfb%FUtO%Nk<^T@z*@A-04y1`9j!*e!X88^hrtU*jV2u@*LeV8%h1^6vYiKCAqHPY^p622fSftul9#`dx7^{d^=$XlUAUSc)ae*Sx!Ll_K`eqrmu-f#U@#PhDO3yQhBG--1R)th0iY);Op*vp1N!wT`*b{2$EU1com~Njz=o7z;Xcv9#Lcg1r5QsVg6z!Gd$zj-MroxIEdi$-?gw6*$gq)n(W}$146-=v{?%TLpH?d7}<j^@`}8(g;?}bYUwchBUheeLGhoyXcL;Pjaricj7XSs@JHnCfF=DU|SnB2&v)*Q^{3q#i1~R?j4rl8QF{=pxU8j8gPAmM?88c7^YV1+J#@IyAtI0j)|lajaS~LZ)m+3uy&swjUCdprZ){#%Y94$lQ`X9S4ts?7i7XPt8f7*a?JL<JJhi(E<6yC7pxQW73U_FKCQtgam<|YRDLJxjc2pU6g^lfD{}-dFte>=ak?0twx4{ks4b25XtPIa8iDHDb@UsLgIoo7qw17)B10;~m8Vs>j@P>mfi!p?h9BlD6^|Sg{SgZ(V|~{VU%MSB{j+Tg8dXy}<jRG#bVuN|ryeVbY2;;T3;iWVgp?F01B%Xibx&2U*1sBND%xW`eIatY32sImPlqp1oUpa!_*CUd7PJR$plmTjU7>Za=6o|Y4q%LhLcPIw%LpU=OySL18GTbbk`4SKi>&Or`eWE3hdjZ887tD={xb!>Xuvq-{4X*aA}0{sOZt{7krQ6Qr^u~2UR@8+5jnStd&yHd`LA10b1!AfWXkhSK$PpJh}E~RB_P<Wka&(8(cw&P6?^B5ek$AYcksmc<EHLkP?p5gVg$19OKeo>TL}SUy#<vU)>{$fJbEjo1sQpENEc6g(haW@*^|kS5suC$U!D6lVukh@8uo#J5)X<n?vrF&ih$~!ydf15AVNC9^~bT<{YKrNGt$-3VKQPufzEGbg5^b-h-0O|k`48K6i5WZ(NI)L{45{<exIEFff2n~At2Ey(Z2y~=pwD*2tsM)vA<{69=&neBCX&{vQ}+A7t(cA%){%kF0m=DllOX@X__wZLK>e*9ia5W4ZI2<<e~uabfcotXPtNHBaq^k1V9JCj86c@P_G=p1E>pUbjP3za*%(W`0=kwmi&0}cyNIkC;m`jDuYzb6F9(D!v~`#%_ADd%YUb{CJsq017M%C6SPdZxD8p;yRtm>j=Q`p=gqX<3b`Q2O?7rWI;oaf0Egww(Qpz9e%SEOQLZh=kaS6!C-;D{C_MiTWN1lL+yIZ|_4gs-$Mq{|LsqmAKRU>>v<Q*Ju51F8aa0JH8|Z=LJ4|-~N;c}jWZua?RyuEV)traep;H@ltpZ<%B+47zM#YinM^$2%CDB?Ac_oH28-Qp^4=cw-wB8Mv(d>vtA*L2IVd4+kgyUOG2iXo-Fkw8;^TC%CM3_U9v3TDPX-UW9qCQb}4Ec_of<cgnvTju<&IT;sC^8dS1H0o^oQKh6_|3*N^76w+{VDWq8r?DM0qv8%dBmpkTnsRFb2DI}>_RJFYh@}%=PxGFjel!J<$}g`XLM$=K`R?PMl1Fa8p{O5AmhG(V{*j&ArosSf+#T3`Lld@o$QE!7KPb!P5-+TGhM%ywU>>$ek0&2!QIoZZsn4Jog{ZlSs!ZB(Kc-pl|lXuV)VABv(QNg2VtkNW41*BWQX<29gw7&Y^@awO!9`rQpU|(iOv0mOk&AUR1IpSK~DCcn1$TNm3x52)+=(kHm_QX)1Aj`U}Fj`fuiFKkA_@}iNMR!cWIt|0*V*I6y0td5@|<rIb1~uXl35Pjd#qqbuqyfYxz_(=#1lb0>X>)_n2J<{Ex41^yye_2*^s>=#h>UKjgZHH-*Hjg2tm#_6$p^_q-x1h5~406=0o5Fgm5F*m8VH4FBgvecG^)1*HEax3<Rl3Y)(^620Lwa;UBgMUW1A9FAabIrVyOAiJ#Tc2SX)dC)&FiZ6byMY&od^Y`d4a%&3eus_oerV$X`v9@jLtOCSKh?$VU1t5kpQ%Put!Vx;fw{Q_O<Af5f6tGhORvCQcoghtAJW@dxJec96{_TliuLh}Sz=6zURt0P;!!w&VDfrH@XlNA0X%MlVlX1?Q7{wPDjyQ^MXS8W#p3G2Js`UO%(I8WdW&_C7U;JX}#KuL#%oVh0Dqex63rt7}3PZ##HIiF5bvG3Me=~;rxnr@gsRmgT{^fR+?zJJ9oHaszu)+kC@P35MO_xRrvT7XXVp{u=?+@#)g7RP#<2B;Bi409D6bBgCHotZ~s?U^Hb{F^<qo({%Q&VdVVqx%f4m?*x4i!iC{@}(&r!pAnmkz49>1?Z;O<3z~a!v05WU&&GB!m;Pc3p&gG@8jC{{-^6eeOCC7{+*C@t!TF8tx=3nY^NxYlD&jbW8fxxU&kZCx$!x19?`-0S87kx0eC!djIT>FI4&Awl7It`p715dSZd2DyaFAz33vr-}v)BDP9>c`MgW{@eK?V;+(`yH+K3B1;`^nK*t;n2Qa%fX@2|BB=+5GW7AbIRlikT^Rt(UnW(*u-R@EW=a?xKt=8_0@#hD#)m|H^Skh|>$!jWR0$etJ=l5W4>zkE!%_j022?g?RmfJ$!nu#G0eLlE~YN7KU6)#417i+#Ec)KJUeQ=#HxBD(a(%iCFIpocuwW$>-3|l#wE6{}JtRUnpsOq!{w`QX_zD8j(Gu|J+9<08bhI%|bw5AkV3jp}poDp&h+qrCwDJpr|1R%;5wheuUX5U?3`uc)ztgyka=v*_W4pV6EcXB?#jOGhLHWbz9cWRhsKq-^G%aj4*g!o|GP+&;skOFFu(D$&oW0(J(PosV(Sq*gQm!Ih*yc`c+pUm+yijR<hVj4@4Wu8^pR$^KyLI^@0r+4q*1LZBRnwY9)0Y3*tFo?BByKb9ED>ot%Az<YdQkF8@!;c!R&Yk-2TmhyqqPS}PSkm$T8kB>?#%Oq$UjTH04F$xa9n{uw$m#yDasZUN&qyP7J~)Uj`Cp_2nocIZ6pF+&UQu^59d{oRZb)5LsTTor_aVXJBPdDd)gBC22o%Y&^HR4+Yq-HFc0W?IECyyV9Wx=Ox}nugvxHl|3Z#1i&Q5^xE=_V-8vQV=_R&)vt$3I{V{QQlDq`UMF<<X?*R+ifcudD-BBkPRry-0J*d%BFy~~jztxOmDvq@`oV9Hh!!x&Mf`Y?Mg+DAHs{*}W&q9P05XN{7y#xH>$TR*V38g@M;%WC(>d=_EC)lWa^r`)6)Ib~lo>r9>$<|)M63DB$g=NaZT0n-uw1EUl;jT9PQb26rbU;}g9l0_Skq)?%UN)=&l-@%#=^j2YFBMkvPr%56n8zk_jbYQ&+?imNJ%ZWYIT6SmtVxXdgCtRWgPyYyREa|j5+<sl`$4ick6FG<qPD)Wl^)#%H2sGHOa7fV0AbXhobZNv6TnICOR#{SYcB6(YfGTw+;`IE8G7f?`a?W;=)xbo=Yvs)B1gLvRjDqDSddbhpm^6agntJ2rX$+=hS&^1drzqTPCtyn%e*jc!@U4yw>P1nKg&EDkmF4H)&3MTSCRqR^Sm!?G_{GphkIE&dRVafvZK0{_amI~dg+nY@BUh`ZiA9w^s`QZFM2s&Zxk;HbxKphO;M;%R4I`882rvW*a1QF@3(zfmf@hB;Oq{KkW5!ZBQ6T!KwGp+S76D2@t3>ZPyce@sG3KnNo_K#&C%XIf-ZDd$1rQeyOFM|zP?gPV?un`582cl2@+ypVGgN~0lkG^D!%u@aA?Y)=Z%ek`>oCWGmX1IN7^}^99KnW#jL~~DUO_ByP_v>1j>r$t^%>M|1{1$ZvIAmsHa~48SI>Zmdc{#!4o-+;J(O2J#`S*b0Hyn^B-Gc-5<(;*om_0>7C=v0m_|1zZ)SZg5)1?BhO$|ny77Z)cZ)-~m()^sf)fCmsK}r$Nz^aXkerSE+9yw?0DxAu##cf7Sad8NS+|bD`<;Ofr|FuSQ`4+8>>sD1bvV_M@$}^RL138_eA{(A!#EQ$Dax0rfLP5e!_Df;Z#a49Ghl{145Ni8aNJB2XeuH%G|K^+vHTw_u<TA71AIG<IMbev(vJspR(e^7qy`^~7-@HRMMUCS^$>18V`pb)+CMlK{Q=bh`2pRmSy449Fx|-M0YF1FjN7bkmW?Bm5VZkdv4-)S4hCS)l@N0+l}x40g-1y)<Ur^nA+mAr9qpl`V{Te=Q5ORQr!lA5z(JuQ;?(g)ehru9lP~hRUHJaq^@9((*w5wu?!s<{{~mn(u&u}4cOfVDzTvhz+>I^evXs!Dds0S+mTu)YjZQ|W@D48iGWf%OGCFp=4@&tTAG?pwwR{-kg7>>LbP_)J3(iG%FQt2fa}V1y!1$!QlOEqi2j%;R!EtdqCdP)RhK(>(DUn8XRTpk4TL9t#(%?fqHqF-b(58G0cp4aI(;9_D6B#`KQB;hLr1Jp)&B)}oIatTf<3N=@4?rBxMWI~Hm@@Ua*kGpAL|s?*Vj7dLslm~~F4p06Xy?+)q!()v2Tu;A6H<&3iIN~#Wy&pMl4b_0Koq5*Y68&AIl7d-S=gG>D{R~6<V*{vx+a}@SvZys^*(y{M&tb0v6Icx6~~jk@9G28K~12%q7)?|&8acEHuSWRaS>6{s3zpWf`M8kiUS9vi7_{`Lv1<$IwDO3g7xJ7<YGpwjR;acS1Ju)#evlxC<q<)YE^SWd=JXoX2rsmo24t2M}UB-CDQuGMhWty;?v@ZRHZp5xJNa@L;?|~R3dq!LKQ~Hd|*&s5XQWJp|Qoj=_3Ua2}xrpSul<Om7Z8>V{*!5A{;UfGo#w*p&{lGpt8`Iq3R@~!+!Tx_PglhvwQJD$d8|&zlJf&2&KDyes{1R%J(bTC5-=Y`9;YO<#YF%d%siY-5m2iH~YVj{*NE8Z~M^$_Sl@?-^Km+{QODg$NT!RD~!;glkmO6@3!3U9BffG|8tUIgs(+!(4C8rJ@&VCD7E2!_r`VK<rw*SM&xc#c_YJBc5h2j2|q4BZ?8QFqNje}=0{vtg2+5TU@k<~r1GX^S~!v2wkpdgcEf5$U=%amCMjF0xiFbN9RM^H*{t6-`*{*4nx7W8p;+nY3iA&L2ZMropp}h=EsX$^V$W5>Qc*NUJKJ)QNJ<^(cDeoip!??@nGH->96-=;;K8C_jL*;Gd;gZO`#F^A{ajqx57ouj((!u{MuzopV01Xx6oS>1QuPEd7=XFSlTvz9G}>ai%RC~>8^gwweY2AG^$Q@hB?3oy>g^nb`8DyK8qq`Z_5ae3lhA~lD%1C#W6Iz@N1NtG6Pi2-ZQeV=o6k<tz4y)^^nV{6d?GfHT$LtpGgV<`oB(Jfs-Op$WD2pehE0l<u}XkvdKPlUQ%#s`AL~7`ne!6^@3KAM;B1&$^oI=!48>+#WDGdp2wkp=wWVV{uw3hdiZ(BfP^>aQLhy;Nz`X)jRKWeLbIc#%p2xHA<37&)d4G(}>k_h?-7kdSjQMx}nql(=!si_iN3!EjbnEfmUGjSFy`eW;yqWo3yGupI`-sKx#&)Nm;JGe&@q_r{4tw_PN5}4$`CYu%bhSie*RSA7mY(PvUw#C9d5L()5cK?V>4(oX^K0n1bB4`cp&)q+0=0C#?wv92|N7_HU8M8n;(ARM9Y2ye4MG3jPX1rse_YFl9|8L{D8#*7Jnr&lj=s?=Dk>T(8g{!qVj|+)KXR7yk#AqGM0D5+3REVO!DJ{ny#G8A1RX|p{1`H`$G4Z)!T=`1fkEVX#YBW%fy=Z6%f(DY-a<@7-ZkuH0)wGoAdr!eh`?MVFc6oF0tw6|0zqUUC>9iW2$As71PsL6?r?-4&+TwzDAX-xdEn><W#CdtBy+pX$mgT+>{OsXA#^82g<|v#%u7Q9fr*L+#teeNBI04en+hgH@|32M5H$F}0O3rFM+2Q891PG!!I2~E_Yb9W0vC#jeQz1MeJf)_3HQ3~f6hVpQNbc}k+AHQE;{M*`7R)cSa1~(kqz*=!g5^5I5;>8v(DcT7qmkGDz*aq10`~aPDzD^wjT+j0S6#hSqUUk*r}wNX`jhQ;v&=`O^$>BM{}3ZE|>&^BT_nLd_pol3Z?@$o~oS*K+|Cg$cKlgH$VXp5C!@8&<~I1(UFMU?}hbkMz+_n-)Ap6$Bnk?$XM$})s>GUR1->jvw&Eo610lEH|pdTC262OI1BUIovW%JMw(dgj7%94Wo=b|(;HO}7;#qS0VSOjQd)k+m2MLXd(|X`rt79*-LaY$C)>1C)NHd9TQ`;;3y17YmdW&D&U>Xo@a#}{&ki<oUT*ti3Ax)}dXyYD*apXfhH6YG+!fKZHk?h1q$FkRU_(`?iRSDOZ8RVR-JxDws`aECqSt7SMv+0wkue4z>YHaAk5as-&)wMho3d`mQ+LWmsJoPeGDRFKW09G{mc{g0CQi4G&CF>tUrgqfWh*AmD_c}uPpq##LM7(@x~|n0KxyVcUQ}eV)pcDFpKMx{G1t{ZfPRxm_{Qg+LYPXJgn}b<IjJaO;>;O|FiyzCVI}IMOtpX+nbby`owNl|+B{*}VND4kb0g)i>jFtMgwlYZT;oZaFveJPlt{EHnoOaTN>jpx$L%zECZ;OLLjy_^DHUlYWm=kG4jQ=Dz~RzFlO`&aBu+1(iZ6m8v!Evo1p|SQ>99Zns=Dz61XM&sV|2-&I1?8b2*y;hO9hmmsC4#9N+JRR1tim97$hE%h(scRGz_CGtbWu&%TY*=1C;<R6qTY$h+{P4i~$4)24qA=5(ESa7#iA)<DOKiZ~fJ5(Ap1-jmYJ}&2e(W<-J&w2GmFbin~H$iz`wk;lQFYhH#OL02n5=bZxs%Y5aSG4s-CHIZ@xstcNEp7d_ajf&Sz~OGkTRFUs99WBq^&Ld`0(3*r~`=TEgym*%U*2e`$qc?flf(W`_Q$r?N*NC=xyp=p(ITu&P0AZS2C717Te^CH-8F9en{=;AT_JMwmE5v{Ze3*#GFBnhUj4&v|0&gJzP$gfVYh2VN>q_ptprNtyc(Z6%fR7igTabgP&hE&ren2q?37D22V5vHD*;`;5lkh@o}$SQ=M;<jsKyEj<SvQ;hF*|t-&;mq80m#F?ynnRC3piKoH(Ic`zFC}u~)&YG_q$5jZuufh&6_CC(tUGsutM^u?X#-IwKpqFQu4dbt^s!MS6sxsYnj#>OCy0iDdr~44<JVvB=q%-GaCQrFj7MV6QqMaxf+rlQF_6!jEGGooxCtR*xaEO*&m*s|V|}hd6g@tSVGwlYq;+IVT$x*6B4KRYC;+y<&H|Y%+Br!3Cri`*fXW)Kvm7P?I!l#(m@>>CO}Ri!tU@w>lS0#&2jSgZpaA&)A+GDW;j*%rkUM4#&RfE%GBa`}HGKq5k~0MVBNgRd2{L&7yDHSV>EQV%(K3FBLJyyJ%2JSII-xGQEM>^6h_Y3q414bns3kusNO5_7GLT@57erF#@5v}6cO8jxt7Di6=BDKNj{(maCP01&{Q`0o?G>#Yaw`vD+JMh`8MU_^kw6-E5)EX4ROXR@A_Bv+Div6C2fWKVSfv=zeK5&=`bMDruy#xnS}e5fS|DaBxu0pBucaP)_G7l1X#=<LST*wG+^6luEpjJjmGiv(1%OLOzK+^t03XwcsFNW4i~$_d!v`t&STiQ!-?bXii8<3R2CaDaTN6G18j3@=!YS^raM3kiYci6>nMnkVsFM3Y<b5P?M@LY@ZjlZbz>`1^(7<V6H5;~m1@22Bb|rgvt};J*5+6XTAV;@{W)PF!m(?Ba96*-?!x@sU2AQq2Tvc$L99dg@x-9qyKI3DzGExr`MuxH&4#GKPkDuUQMvB^=tUS`}S1CW{JIAGEw}7U|6z<$t7{?_ST3(>A|DE>>#1S~RwspW>6)=OvByUSfnN^7s@)=~kLNA^o^t%+|O|B(`i(P=9WT3Bc<x#U-N6=%yO?Sfee+X0kExy1aXunp<Fk68(=!|(sZVvO<KFXc4GPt)ZXa-o-lcsSTC;U={udzh!glnR!&Rr<a$aNCa#c(qQM9!f6@g{sriNY2RM$~Z<>-28xcOw}uT0v;kZVoL}+)bZ6fh%FNVLhNv0f0J9V0L}U600p5mwmucx2{iJ;IPGd^{%C=C{_c4hpM0rsMjw8TFfkZG*zg4G{Id%0_P5r#G}>)uBr1Yrt^g`^2GK?x{Ve=va9Bca|0D?v??vT5}8!U?Z`=j`zWrjtRj#R&m;(b!7OOIWnoc8$|2!VAUKuFsr#|R45mI~UkvVNY$bk>vX`pO{LNcKGJCTLD2Jxg0u$Bk@}_{FEwpcpox+gRMkoPqeb&WI(}ZWQ>)k0oByR_B3!t265yZ^=L(l=nV=qBhiwJu-<CU?cjFS5&(If)BU((oHP|kb{wO}C;HLR@@JO|O`--^Ij3>GfWH^cuu2RJKBsSaMEG(>Ni2R;R78u)G1gf4MDBu@r++*CgW{8+?KfKRQ>^Yn9=^Im4x?*!Kk%tEo<!r9oxoC)6`CF-IM`ZGh&yBARFj2b8257mPTd9b0~Z~|D<i@&t3fKe>OlO!((yF7hpK;{FaxKX~23Lgpx8zpFyTDc@!2Wa{oVtq@L0~N6zka3AWN;EkOG3q8Xa@q%N1!^2sT|m18qUV72ikE?bZTuMn_`+u<pr$t$zTpx!Pt0|y1?($0iQQwjt66NYN<gV>2U|R}tl`?VzT*Gf?#|tiVtX89L&DmiTtIJI3-PGEzAV@gmG>uILscZCepCSRA<j&7aAOE;5q3m~fdR@tgO7s;C%rcG2+u15MQqO`Ks4qG)^XH&*A#yevBlmx_8uNW9a;>>31$&Z#E~QxS~)GW3nMn9u*0Gin*S8kK7z0(P|t1hPF}2tZukXM<yz%bs9CaDe$%@XKDB*HCcA26LO5PXq17oA$r6Qfsr(A+6Bq2y_Z_oQl5&Roc*p&xDXW2_E{2_Qa<s~nxiu}ldzDbiG?r7zvon2HGKZ|R--=*~fPG4m`LfCc%0L74$>I$_TdGvvwxHa<P^`)@nmXpNe}vAQ155R0KsHE5KiPDqT#aAF_Aq51(#h#%nt<_P+LqjlI9e#Wu9gcLD1Y!G4?O@~zO+YKKVAFbVBnCOPk<0G>F9QZ`n$07rYhXK#gnl}Tum$tSCv_WXd$?#n26fG8@K@TQuE)GO#O4ERyqLF4~`z=(sVM#Cf?j`=s{w~62xr-Y8NEx8ulO8W6Ixx@r369xDA;%u36IL0)UnkV+<ON3_}!94>E2ob3wJJ?{b8f<Jsah9()RH@hpEjs$cj>G=ENhJM?0AXqv>JG%~a&M&d>2yl4i!N;C#qOz%FMo}X5hXyBppkY~a)kxfa5fGEJbS8`>tX9+_CMOc*eo!$EXn`lSjxDvb8IQ$k>#P#wjsGVhnq7^oj1{dzXn|$&jL!iWJM%`D7DO&+FuDA*lHU27Qr!1X~tt%~vTqW4dz_on3G9{8x@=GjefD%V}id8r^9vyB&06ampnVniN-DmH{Nq&eU)>2jgjf5`Cs6h}dXoG;Y&@Ar_i5#nQIXR<p#!J{-Qa%PL`ePd$Dp1nl1F(KWVt0fN+3Q9O7U(ic^^t_Wm8h&&ujruKB)Qb4JoBdwFz87}W&4F^07?zqe$bZt9)E$N0*w;hyq^E^hL$JuAE6VkG5g(^IH@bD=HEZw9RpS18wM$Uo`zjC4nXE~jPP2-c^h8Es+k&4G*nrFb%_8VK1&zuK=uAKf!ag5@n({F2X}md1O^iqXd^vC>!{y$b%M08a%w|GAjyuqbJ3uWewfH3#^ms$=z~dWg2RCok3a{<F`RJ$K#HpuTxV=y_?Vq=`jKIc-^acC#KBF&tnq?%Rab<NK8EV()CD~9Qb4PUk%nzEko_>-4r2rB;2JkFVSlwtpA1G?YK%*UXsIaiN6+N<yJho+BT5*ZnZ96=wXh(rxZf@@WU0URX#4!xR`k0H^}C=4aD!|g_egVvA_4K+oPvosYKpKb%=O-I^*Q?^DkZlXCoVsqHIBcC8}%E1Tpj1?2Vv32SGAq>$!ra2l^Adqj~DT44c=+%p402EA-;jgm2mB`o$=BKO&<31>c1QT{yG6z;cK@n{u~{!xfp0>*zQWRJ)uzyQf2iEt>=7vXOgtPNmS0Ic>;=FCxJpgL*(nc<UhLAN!3SP^v%3oaNgJ5y*cL5lMg)KEIxR3+CPxDc7*p|N_;nWC1dc05Ur+Kqu-HWDp?|iI^|wlVpU_T+dOfrTE&eA{jp>@{W&vZvZN*Z9j~%ujA`#?wz0+y+t+4ShMuZtnAf6X<3Q4L=@w-*7x89r%TG2HsgxK};!Q3!`a=LlgwD0xsSeT<{F6Zry<v7peJ4?!naL&NZHH}*5-ja8oITbU`}Eo*QupNJfAeLkQ^TledAPNh%)kO(k+qCZh1G8)bmu|Qh6{%|+Esv1H~DG2@Pja;iaqvybH9|7^!-PvMtAM}EvR%XU(AuW1)CHf72*JtZ{e^XI@`{P5{0aGV6UjV90_N_^Es`QNq~3%#J|;Sn#4i{oA*YKz(Y<I%OlqJZG5bMt5Ktoodlrcs-L6<doz>~cNA_cf6?-&Z<chDV~`vBhvEPHZQu8f8w5emom5v)_SNEfb$D=w%aaV82<WcyJhd5?1D@oY>ZA7r3yg!Z9CU=M@wA)sSO7DW5(|o3z<Uq7P#}eXJyV4E&JE!xbQ*EhoyZlKUax0-mA+79l)PkE>g4GU;u?=8<k{_&=h=-zooPU@v?I*}k`Iw{KgNE{lUVXS5WW@WGq5qRX_)N>%G(CNsZywUHx<yhY8brtJ@3{R7)^s*;Q`Z-=<y1Yke95yh11M)SjTa|JiYGRB6a5f-@IE=+h$jKq&HKMhz!okCRhQXxDwcSKqcq6PZPUbjWpV!N7U;cC4N-(_tH+h>V%WDRPXz!T-oZnP1hJ9t;I#XQzJlI%3YDyG^x>a09d$%62T&nt#J5dOpWV~X3@edEaK$e|BOCCP)+c=bOLhMEkj?tU?#|tD+Qjxci|($&<Qq;_w@eQ=b2EG`t#8yitZF2kBqn=L~9DWROdKg9k#oJ@Q%<db4F7@KV9B~;r^k&hS3fh$X=|jq;=gjQKg4z3Lfd~oEw35jLU~+iI|nyc)bbQ@X!vzlQwjE-YQp6Ut<xkZ^k5;C0!zC9A!XB&zN%R0`xahhWMppA>nTVgvEdmOcWUaZHFB0&nSm^Wi9!(ei!Bd_&l~FU+TF^fJv#ETbV4HL`sTZT!1s?p`FkYNyg9{7E-Kb2ySa6-J^3J0uEFT&sypzgqU@25u1O%Z6ZscPliZS044{O1nq;F92s1nM8ILKAnP*YWiO=S7c!C4p<+E4xn9wrooKqiW(xPq&yJQ1g@>8|&J*nxtwDwG^+j{~X~j4k%2*yg&EmI7k5p`pWGQ2bY}$gP`DY>FFYGM4IMMnZ&<oPaSLsKn%2coV`PFa5Isxks>zG(<NYV7>cg?vnP-OA(Z#rLLZR1C%J&(RcQU4Ov*ih_DVM(}ry}blw{<16fA4XwN?=wA%?u!{QZ6w`lP1BA2>*`UbQHCb{K`NbZx-Tx%>a`%zuc8N>XW;D}BH5HkHm`(D9`IeAl*_6|3nChBbfq@G$R~dpAxJ+8Q1IU(Cv1^NzIb=^g4t`rPS5<_CiqheRF>JgdQYu{X~2uJA&7j4o?M&!!S7j#r}hpI1Q@gFCEo`=gO{3mH@<s&eMYidT==75CgHjYa9B8CM=Plo>Pig<Ct2BynBCchVROA*1i~*0WBPhkM{tFN;z}&U-B|p+Ul6x9?AT3f2>Gp|L)s?MXpc_NGCQ44o@oI0cjj|wpKun~dAC45J4<jBAOdrrjG<?&0k0UZmRd2%j9#LhpD#$6u_N`-F}vA6Hy`<yj?EHG0=fHAtwuuQc4lLXSp~`H6sD_oXJ6Qh!pKV9t;pj)FBV*qFV?5`g<5FSGOyIHkUHTVNCIOi;im?R6ArSOt$?#Yfl9Cr+j2O>kD0RL2_j_a93~1B-+sSTP_98^or0hr3v^T3<8pd$0R~YzWw;&U|3L{zDp!asI!4XQZ{?5x1j1J_!r`(myP$4}`eoe&-BijFK_^iJ`QU6h6^D=U)+1o|p%C~Zpi}x@X|vQjTBE*%kD^v4%pgui(T&Q<yG=^blC70JN8D;&ZH#$kBHxd7r2vj!y)a-FSVywEZkPn-aU3GcjpN#kZ;{w`OJ-G64C4VfaY)q*pgXf68YOyFH{UBcv&r+e&Sk*G+VB3S5oc0VimW@3=t_>d+U(@=p=@P5{MfeOGHy6_E~BTl;u+LrkKn1h5o*pN!U}*8TmTtV5T1!3gz&iz$rt3m&Ai}LY}CIgSV;uf=Ag}RwI;aoG&u=@KQlU!{2euKW|?fB^FK*n`h9JR$GM<SLo-dDh}kZyBVbSdY*)i!00`8hAL@rw_$FewFHfNyN*Q^pm>IxGT#?VVz8cMjj%ak)3)k?7T=e}xKca{eN@_<$*TJO;BAhdqdG;ZdIDL>kXtjwX@QllLftr__<`^cpD7Jr}61mw5X4K>JpWDRez05qOIUuEO1ghFs_NvE3k!+Qs(I$JfR0$V@dh{XPsQZ+W+mfM6d&<RI33SGxgyB&Kd0KRL-h&lv%dc~>(TG$7qbAU>$bU>wMQU3>^=P9zU2F7FUuZ;h28kKv>5$5f_J&vqaOl8Q227hxKe<~a1<}t8`#}oDx7w2-O0xOF%rE>VyF|nrog4_w4R_}4u%zux)ok<f8eGGjAp)B8qwe_`P~Y1N++q?P(cCBrRs;Scz3gf5($2_d9K(}>(|~)GqSiwNo1TcKi(R7fnQE;c{SnT3BvPk~vxAtbd;8a|gg>Q)VDcIF4wcB<{G9D<pMGM471SM$yY-PE(s^!BOGDgh8NqfO*rBbN4Fl<6sCq}1{FW>Otm)atxZ9}?N<00m404zE+>*SkqW7wJz9cmRq(V>;cV{sX88cW1o%vE!{PtYa%EynH(cik@n@_S-;$BY0j^vLK<uQ;0S3H*>Z#l?5VLTjfu>hrh0~<3fO<B2}!4huI;}TydNs@SCNZ|3rO87FsuA)BYsin|OSdA5mz>0V-3mF@fV%d7;6?)=Nug_iCLMIxxC4qOp7=z#UXk#pu4)`1i#XV$Dykq-^qQN#~ijSa4(YRH_tgQu&auNH|wxyH!U42zWL5&SLK*<e|!~>y8ob5aU21e^0R_G}ChDXK~rrm-3n*a9gNZuHT_YGqM6Z<Y6%Wg3)d}SFGUPDuZcYKO~E2FoA1IWuD&nl#jz{s;NN4{osTrE!Agp27aya8EhczHeq+fYQ&wQEGOSDq3~JnNIPxl@v4I133rh`nN5lk~s{x?B-g7R#vZc$)vz;m_2VY2=3>lCUUDDctGEhG?Kn-4`*bbd-}~aWgZW$COgicqOajph)r(Fp)?YO-C=D)udWf=GzAI?WrE3@w$WuBl{KZ+c{J`d!UrE2Uqn1iW2RA>?qrc9T253d-?`-B`}gpypxJ8j<kytWnONsDGTD$Myjl(Vnk|7dO+-6*+HE<F$DcDeUj!u7#%VuL;+q}_L)KwUf8|~b16;lnvzRYN8Zv+4W7{&8<6K8wn-L$4$>U8270CmkPm7Y`DEd(9$2*-^oK>@lK^mN+65rZtlX6=BUr0C_{#<k-*$n0vN`n|u{oY1n+MS5iQ(z2*|OR0IOU5~{(LJFs+h0_Y^k8}X-2(N#n6`f1e~|^a?DQ=`wO55gBzTmz6WaB>f$M^IE`o71iHSAMC8IfdeLm1wI<i~oEc?2g+Cnz$2$rEAMtEQzlAFz|9rK_tWMRkzyq#0?3|%r&PJIFGjUmsoC{zU<Qp(3SyVA3DiEGr+lW{|lp3?l;nfU!8SfIqlF!*Dnezy!ZSWki;nmr;#3>F#pCJ*O*V{E!i@ZB9?QZff1%e7T5bRbby|f1vqSJ_DI?1?Wo*vy>+I4WCoJt55&<N|SV4b_o8FK%Looaz6l=d6Q+HB;RBOW1}{Ujcngu#(OPflmZCO~>F%^tpbqt2@Wuxxk~5^EK_qqoj##Jfxk0MBCjjN!y8p6>AKl4~Zs3misQ-Ok)|KRThTq9fWzI7_9w_+$%<?RGbuq~BdR$GB>1C_x+IJ@jP}1;qTb$|`tU8zv*JJy}hxuaAt9P4O4L?sJz=JlP(Sg5nu5sWSHaUI+*1k<%6J=r>lbwm#u|4XZ6CjMC9qU-SCz>3p*>P)O~?#Uri|$P^-!t7FWL{|5rp-C#>eD>L342X>Ryfqm0z;5z+!8Q|4wzJ2FPLdCfuyCw618&5`1sakOCVxX6XPz2GIYN9NM@{fLBcHcayV51s!muod=DGc`swm#T+D11DHGcwOz(MqgS!tp~NtgmR|W`JqiM^SMN8ASRK-EYsMh&^DK7LDz!n}nD$6NYII6}FKwSbzXV?fJ`V6fYsJA7Q_g9tnt-g8VLzp33(_faRh@3HJ%`Rfz_snZC)I!1Te#2)8cA_^g++kOY&HVHUoCTanYjes8k^^Iyj@%enSWSB!N>e9pW)Y)uGg*Mp6e2gkwCl7e&oQwe0@#79ED89P4i0ndv#;2MaqXwI`%Gc&P5w5;BgW&GFl7}%Ae3c1AExsydsD>#MHAcJ>FW!o>vloNUO%}Z<RK#$Qx9D#}k>-S#gNGd)@>>q4JVG3?y=Kwc8(H=kvVAp^ZAqMn_hp{Q)R=j&aWQ2+g6&uSVCIG=0wiER{Lj3@b&b8wH*PEFIDhu?PxgX+i6h`LegL8J+9hyPNG`dk0WpMGR+Kdm0YV>l)B$>4Ga-WeA<uQZv;l8QLj9{*Tjzf$kWZfRu1p17dSWoaG4{^k1Ohic`E4{6^`>#ZV1mD}npRX8u;}+y_Dgm0|kl<P-&G;IHrzmG)Oud-~)nCtD52A4v_s0sX^+(5@W#SB4*(W$lN^B-5w4|@}Hg6*IzV*Ks*MKFs9#CG6{ojJRP3fmQAGB_|*d5x!!PXTVYOu$69I<&+z-qf$UN#2U;B-UAb{)6~{f`Aa<yN8+MG_RlGk&;heX_#jhztUBj+YD*r0uv@C!)IM`E~?iTv-8KPFz$Dx;nbNaOB*D_C-XE-@-faWZ$Ouvj&{83WMpPrX&zyq^%95pt+not3OuqJ$Nw+5w@b*_V9m^?4?m3^}Gv8nX~uYiYP_y`xV|40}U@LvMLm|tEC=EK?C6o7!DcXyZ(<;{!k?xw%Ye&_FATh);o@mbB&9T1u9EgB$&m1gL@RSOEd>P@!~tTBE$`Cuywrv{622zH(f7p!D_uhkZ4Y=h31XJB04?&g4usxn;D(r><0`O#*xBSQA|2I@6|3bzuWER+SvGB42Tw-0|8X1ku~&YkISks?y0!tVHWnPHzyci(q+<plZa@K7a+N?azneR7;?lAwwHLQCCaF`6&4<bai)tbkXqq|rCtV!L#4j+;C`3y&f}Ktf!(`E6~(`!4_c>=t8A+qr!zPbNKICI$CD|*&l)#20}HAk?{L8p^+ENmmXf}YF*U6Qo)~dcfr*ti8`kyRDwHOHARqO3vOE2}5zJ{5+@=KtTzE~Z6s!`DTB6Gw&%xxaTSZKh$<fe500*3@pQFEY3?LLxa3VNGMOI8uvo{uG#zm5YoQ2>xsYyj?qMJ<)B3@xe_l5M$b{KVc)2c2Q<XeENxu;P>e^NH}4;H(WR=aFDh)4wpwteQJK9Y*>kRO^ICr8_$7p1!&c6ynTl!sk=03-y1;<}mpR8LQz(qMTs@&hxE3%axxo`v;1K;$&m@G|Nh2|N~{7)ejo4}`oYg^fu?^9rxpGNv{gnB42Iy1y&^>3tesyGYrhR?g!y&k&FJaOH26KDmEA_|)zrpbFtmg2&$=PX1{8d;qCZM6G)zg|ZDmSyyD^p35k2x-B75w_P$mGV*p1SV4czi&eo!RFK)&87E4o9Gy|MjWlPCdsf{Yn~cE~Np(6iK4&2#AB9oC2;!5AOdb!DVEl+5R-#aJ-1jWDj8XVFIO6UF9`pB6V(atoLjkPT1pEo-%OV*#glpmj&5t;Jaexp`Gr(wwvkqP~8CG63$CLdq;Z$ovpiZXrt5w_LbO@rpu3$tmFyW6}^IV$J?`$@IKwR{BEF{)Er&)lwXO-^bB{>zcSa4|ig#E@rf1O;bUT_8O>-atTb4?*K#xKEy?<<~m7)LJ&4bbe!y6R<LUsE@m+*1<^G3PFi_|B8|6y2*cIjLYstCP`lt@dpXFHTN#E`#=pn&Gu@8wZB;9!--Ai}%W`6c9Wy=#^sxJGvSVlFM`kmUDGb0#0?wp7mm9@i8f2r_)bW&~e6YuvmW3eJ#s`E)w}e4@iaN-;;rC@XYtP2<V3xTQ<=lp@`F79u#2f`fTLDFJA<wH8midqK|~L<Q*qeuo>GL^;Y7ZAa0;FuI2MEO|5kq6Rp`CULQq!Bt$U(lYs{Ul<cq5fud(<URdRP=m)?z+G`>JgqdYbDaVwIF$&FY!pg&x{8_%dR7hG-gCXM#>4uvxsVbl)_WuWDCF~zYS(LS-i%5PMHvjRqbX9Po(eU^RKGRFh!DBacISCZM)+E^X#7;f-?;>kYJh5{pOqDuLCI%a2c;@k~<gGVq`mu`g1seF3E<cmYxu~)s{({nS5=B7VC>7;uG#fMCJTYxNQ1tL~1M9HlDE{aA<zYw{E=<*~J<ccz3vKNjJF5V`$ty!;ePrJKaOzZPr@@1o!*(HSW@}{UZil$V&2P9@P*f}2^>_pjWsi*b6)5US$R$*uAi?U<?FH6r2mMvF3DM;T(na<WCnMA?I+CD!r*;(lH_r+MlyvJ6A4iU`=6+4H1#qRvK~EGgoJk-|=y#GYAJz*;j$%b!CR7qGIgkuippOT%uN>4A2l1Q(AP$bR@S#`pF!`QMHj^LI9ZgmW97-bhBZ^0DiISK@N~(MI5q+Sclm$wR*l;eh(`Yy@z)c)1e<7N#n`!)sZs{%P5uUC!eJ53SL8dZD`Ep{By6iFmB+eJ^5svw%Vl-~#F*5xsA@$V8c7mMkh2$wS3Zw?gTpnMg=8W5H+>78}5||1?G(ROWiY2xJDzb073ISsLwFeT8fKOhlv@>A7%w5`G2T?$cZm`}%v=WZ@LU4JOknp54-i5W`xcFcD_RaPO<taym*>YV^CzCBy7~I#$!}lW<^7Mm%<bEaFV|WVc)`;#9Ed?>13Sjq@+0)V~CVA)1<6mq)3hA^{2|bc-AP+g&npu=izaY;@xu@k~bvTMka;-E)Kx&-PwuuL3Iq;d-rol4?*N5;0NEm(O15+dyHlIh7qpZA8kLy4n<qluPD(7L*<{t2t0dC}2%Dh2~rcs&+CVd=m*z9--QuxSHbfdU(0H97q0<@@??t<q52c0I0fEwU*D5h$RjS|g0l1OQWiYm#*HGaSx#XK1ZFHK;(3Hjw2Vf{4heU33s%`u&`tdYrp%J|A8G*3!tI321i=#7v2;E)CZJc!GEA_&CGiM$_gPIXeJWWk|SpWV@IaK7joVfZ%l75r~7;c=&<zk;cGUI5h-SZpcsho>g|TV*-n>U$2{bf3D925JPgSTW|^Q}eZgX6T^td8d70KK2{snNi1!2jWz`XcgW0FT|24rq$@k+d7|*K$g^Sx7Dh33Ab07qH8Lph)_=nVdOt0M9Ga6?pBzpyceC8Seb-J<rjBKH&}S4nY;sN;tI=on!}zZZy*L;*!4>i0$6oBYNV>=oOWI+clB%pbURaA*fyf5`f)6Xx#I)dM?<r)0QG9rNoh&&d9m2L&~dbufPu`<6>~2!((Gp$jEy<SD4%Wc?ANe)j0DnGAWRUD3;f2U=gnIvV6<Q7YQ9}=S@C_&q(S;=N4>8S!@WKuOc(ORa#&Y(NHk992yS-OZua+!unSgLa*S^8nx)T)E?JVta^vdzA+;jpugqb7w<=IigELaG3{pX&TtJS#%sW_?p-uRVg@5-TPt1xPSt#soKzNLSaB`R9`5i9#cMv9>A7u<@dv5(WQ>@)R=aaOstQCJ|G8p-X{o~(w@yaaxAEsy!Zq?>vRTujHCyn`SY*i{@dq>{nrd9l`DVXe&SfWV5fZTGP7qmF91xrf4|DvT$c9q~MJ>`Onb9G?!l-mPi!=$5w3TR9;ZkjS!&v#lvmsda7$x{H5x~mNu;Nn)dOKED%WM4LvE_wNN@!A<30R4F1i)#~&BIuf#UQp_2?T$I51{tKJ5)u#1g5siK?`Tb=?L;R=!*`2J7G3a%a#BKQ5vHZ}L|)&kYY;GouVc6H38h{2^i%>fm+N2Uz4yU~uTAVbWLkG9KQbnDu4I;Rp8dXH89NOigsk`vh-=BCZtN)qX>{8MH@pdyj3LL*@p5irb0rlhd(NEleW>pi5%fSN)S>A7p**ZPr}ofR{BceX`l1)tFN=BMZAs+2;C5oET7gl0RJ0dCdKb?WN@y|N==d&o<_q@no1{WG`EUeIAF*(2^_E+?!~CbQTYNVOdffwSZCvPs5$`h*GpyYWp+sDz;9Umg4hUDhEmeB1yijDj5gY266=1xGEYWP<fHO%U0&d$t*4n@qa~+h!6LZ+nd#o%d1WZ4nOe!(03vt8?Xt@hFJAI%0wC@>{s(6CaK*|T9IG_D=hi-MjlGLHafXlVjYQ3#ivOc?`{kHx+Y0><m2jhx#+cVpxJwgwoVt>r6!B)Mhf0)`QZ3xdTF?7r>bbsasAW+y^+$?gJtq>aGA>2KhSt-q4CqivYVOjj9aO13OF`Edum$Dx)mjHH(0!HD;6b{EZUpSb9(H^vuZWJ}Hm?mnwPG>EkyjgZ=qI>xH7-P)W%2kyT4o3Vjn|&drjJOda^9bRXk^;jQrZa_|*C^YGSAZ}aRUa(=9VkI!2=4&<fdK;7xZ$PDKg-2pUm&F%P1hWq*V`_uZW_$IS^Kgpx!}I21h)<XhUOEVkRp*OWIYIDB6LeNt!b(W|5#0R5A{~MbKrX+CI?=3=30>~cuGSiggQ7OuFEt;-H_}c<y6M3YjspzSZb2T(fsHqFsU;-v$CC~SUso-NFzsqG)wjF2E{<@q1VI7s{3!g3BG6xappLug@v*?ccL8}eI4P!)hd$FWh!8$U}%;<mtokpSDbYtzu*0fr7rhD6?KAf1IN0D9}f8fnpzi~>IPXv<ff!&>>=1Jb-EuV)f3G)#JYCLRHy4r3`Dg*BI%FKFpJ-CrThQjx%(idNe4L&E-sD^Zlw93lGe&8@s)9LOr^#EH2DQ!WH5wKVNfV7hZ?MMVZR4XSNnT)4}RD2z#{bI#=J`|Bl{t3A+<B-t|AXaCYUiVeO-R`fXt9xbHjeqHto>}DLxLg)`Y_YMDOJApn`{^$?$)C(?*umb1c9yr&bCK3FzdoFVesuA{@we5!Tik%eCq&8sO5DYhCn3^=HQJG*sy#nSEGtER#Q1=!}JWIL;}Q30Oc8C<bZq2!q9yFxHj#!DuxRG%_nH%u`be1yrN0*Lbc%CToZ5@ES1``V)WVKfwcId|~Q*9e@F{pBqO&0sQmWaju_Lykk_}aNol#I*u~*x&0#5U_CTC|0oHpAvrp?3?t&$AeyrGTj-qLb;$mjNRRAuR6oi4BAMT0Chi@gt0z*74Q4KsCMFNr7$E1&Mt9qSAfNQcQl-u*u&EhKI{USqIH?J&dR1N+#2QGkC>D4bvpk?g69io^M3Yu@uN+0xgh~Hw@a;0eX<d$#8f;nQAWeI9I`=cFY4Nr>tg4FQMn%k(hC#jh=^kiHJ3cJc>1iHcV_cw7#>k|l*A^7JXggn<<&Xx10aZ8oS|YOof+`9J(@V*;fe#ilR8*y*bGfA2yjYLXWCrr60A_)p<Y+M~SRdV<f!-Q}w_9uISl*gkkB_=*a<CS8M0%>o5ss+{$r%_Z2!4!7Sq2#ATtU?zX8@(#AhC`XLU)R_LEJ|;xD>=o4FWSsti&{~Y|18k)1tG2*rcTE99P7tZPSVje{YvX09fp+*E&0_cK0#3#EPh80!_?=CN@N>&6r%2qjTQ@r^1xoKBtVtvX4BzqZs(^H@x~5g&^u3Ms36DWOTG0AzZmgGQ->0f6$y<<6#Au5p3@To#r9iPp3e5@e9JaAY_SyfTfU#q+K<sKjrLzsiY6vu1I}a2*c1Su-Wy*L^1v{Q{2ijFe?)anhE?S7!#Ew2u#TB*181p(@LU;YTqf7Q>j;7n&*flB@lkjz&YHuf1>KP(qCfFlFD~sSLi{9*$;+QD)Qxb80krGg$1|fCa>eKqL|Hl8PLZA$khNb#PYXRTXu$mxNyLCzccP^2CvMMjiVzPatp;0hn&0!Woc<HK{x|aR`18b>I}xv13{)@{$*SkF>k4c{E9TVUjwtKQ)Xu{EytT+R&#e^F+o7^l6Ly|57ASjIwh}fcnNo>vLa?Gv9@p&(LeznKe_)Ro25wGhhRogVlzbHnaLA7u;>L6G~b(S@8Or9fm96Q<K{DM@Hj7B<}h+FaUvmXn$<IUdW|wq8I>Vrs*FSnFj9N@DkF^e{5Ch2*paZO_EtT1;joWRgn{A0t5SEsqvR|XzMd$>oYk|t*p_^zQ4t5o?V0*n3m5cT3p-lzMA<?P8T-S0>MQvluxz%FNp3CocGla9cMR|Dmu)%*cZCs}owXK44HX}O$FK&_Y1b><w3JZD@IRv~s-Y4WOh0IQW(Tn-St9-$7HOyPRN?(dvkU`@AOC|m+Z2GuX&0Cl07#CF)ckK8cI)0hvu!peV1AJ}4lMSJQ^jy)=S~ByHdZO%JfHcZhu!+PQ2pG78rB#TEXZLP^@e&TMKE@B8JEY9MF@<d^A%jr*(zvH=bSx2(!h8_o|zXmfg$W27k3dsg-9N8ReptlC)rfBMe>#iOu3co*MP6Oi%zB(ljzJjG!o2DaICn0Q@Xr;?eso)e{J^Qkn>G*qx>aslRip_&%h$q*)Yl1*;IyEu6c-VxeK7!v3kZYi~R??7rG?;sAizLBLlZAeaQpzhL)PnX!C&#lp7xE+17%EI$#wHa|}S29>lx4Q#af6w<>(|i7R=Fr;<=$)KITIR`A++j!~?PtT__u*)d$c%3#evi*T5Lj+-eh>w_f}Gn8^RCGdsq57c7}fU>(s2*&_7NhxciU>>s)`fv?`uw7FfEy2T>Af-b^CeU_Y^J7EU$YaKutx>&^wg+MlXJbgoh{%x*Q}jG@cC_jJDM&k+tDGWc4A<^`kb2^ZnguIge;ufYq*hzAnc(w4i>tGR@1ptl9g_sIl6?^QSQ<OD#7bg0KgKr}3D%xW!#;V)L*_G^()2XYqjoY|6uOWZt-PS$!~?yAVEH|SHG&U)son0CV_#(gkTlhim^=x>r%PZqy^Ns*T7IN5Tj0U9Ie8#N#m2EaiaFAj#LxEOTLXmsBMW@Gq2CC<&WbUCHd4G=@D;%fj!uWVveW2Zy6hi?%J_H#2<<Fgh{K`ZS%*PNv&<WOtERc0V;6T3w;u^OUv@q?#r|JZIO2!UAQHwC);3swfc4cKX)3W(Cpx)=1#tM@{WZ=qNcn44uC0PVXk;0IKS)3AWN6Df+9}+VN@R{oHK=ArCjLh58IVCYG^S*HT%h{fM;{ORa}-D;_n*nEluKxB^tqEa%h4HE)WnY&DvspUETN_2V)gWUSs-$}EE?_@^pxGY%6TqU_asN5EJi9CHRCn~4nHePoQ;P9AER)aS*{QYg;?9US?CH@!6`B!O1fU<(yj<d8G90Eh2{EYgW23GFiz}q;#z~o;BxpMUZ>GEgDva0Sx6+{0OMP95qhOPC=)u2fbaiy95$zopon57lrJ8|s0;0*0#dznUs`QxGP;5dxG>Z1Pvi-&Xsw?pW6%x;=&0serh=r_yESW6$liV^EI#R}gfk{M5ioDy`lZ<(p35>bpwdN`4iv-ETzbvBULZ7!<q1p0;%GC0STbFWLYJsh?1Q1>nRzlGd=yh}I7{dWn7<s2W)@aub5q0`&xMQ`SsLcc1B@!H7M8)A_@_UKE)H^FpkSj>1$$9gux-GuR`L{XCZK*5mZx2Pl^rk$H8!Q|#h~!GiI@?|&8TyfcT%LR35dH+x~3sDWyPp3Ll0{KJOZkRrWR2={b?(SiK$N~D7PBVwZpz=O_lzTEY<QNb6#(|7ErtT*5CYu=LWJKsH%3bXqqvC$U{LIE2aHqA%lVmiK6*&0=V3z+YF>|-8b9j?_tT^Pqspg7?hKXMqX3SB!!l<87BsMp1tK1BZ@KFDiGy-UCNdeoDap`G>xy)h=e{&-_ab9==DgRpy)?oz7((nJ)s{gLBarv0xh>X>te=)>U-o1IiPN_cwTu}>5F)9K}5PEF}e9jrM#{jEWtB8-J!9fp?K6wRDR-r)DdZ)_#(fLD?)Ko6OzYp_iCNEfOMMEB*zKWPBhe^0CCWbH^+gFV)ArG3JbXn5MVqxSrsm_O;>cneXQXshQN%1Rrw2KBzf_P0A(&<6P-2Uxn7>{HpYK#dn>F~<d@ms2iMMidF)$To0iRHVnmyC9$b1S@04mOFITY%(jOJ#RFvVK9gJ1Idg(*tKWkF<U=u*8ES8_PfcZyt;m%K{8C0~4JUw1x-3Jr{z(cBLk5n1uMA44?8p{OR{a0_Erz3nOFmf8RPOl1vE0!_}cYkw4%Ym74Dto6>hsUiJ;kKN_Ekr?OP^35(nZ*(%#{6`YN~lTL1f16g+{myu6wV<?f9A8jSx3vr6oZ6Tg>`i*ItlVT+F_(FOp~ZhKaz8RV-=H0x%FI>lnp-B2LCTW+}iX+{uTk3f6J#Mi?Vd*Z+_=nYWmLTfV;GTJ>2wQC)G$_yv{y6BNTKcFDfdYLs#eyI^dvho!GR2zLt%3D~{@2i2VxUx$Z!G#Iz-CQM;tFc5lB6h_z^}LG?R?ZLPBO6VwI*VoQf%B7E#q&o&NYbjlDo2V$7FufwYcSuIh2I&y)j<!|wlsHpyUXOxo)8sg>H=9kB!HZp(2Rps?yy}=LN)E9*`1agL9z>OP7kBNDnfxt%i5pA6eVm?2@q$@CI3#5qv7VeH9&>lCGi2`0Ebjex*S#2uTEkY~%mIQn!f-fGRCmv7%hX8{BjR4)Fu0q?%KXE7W$<8kKshpG&41VEAlJsU_;Bh}9O%7+Xam}mT8a6i`P^T$5kW)mFc1g0<<l3U~F^=PQjjEsB+)G2wVxa|_+;{)`0xdcC*8cS{=kx6MT@(q^QchE+T!QYErvrW!MN!P}Sp4)L;pto}4sN0#{;O0tM1PJ%o*ivo0g;F0Veu|vd3a}uJZyu<Sh`5(9Z8ZT_Z?3G`m}D3VfkiZd?y000qS$6n0^k1kHH78t@x?#zPEek_VKQH{%_N4TZ3P%fBJT-)$z4|L;RrI8h&Wo-et?eW)O5RxLj#<fPT9;WKf&O804$B+RR|Z7@Te2Cia3mYeY@=0%x;#)4NXNO&5pnyFS)noP)gzy}1dTVYYcYGt6v(1I%V4&9<Z{x&edj89B>Q2__*6CP8}|mHh&u_E~HbqYtGxF{+Vh4${hnZydKhl@M5!rHS&rSE2oKg=Uw@qLUWJT?LQayTp~sSOoy^Ia8>Y%WtET=&uCMb1w5SUZzohMXH$Qy~t-T63svd5Si9$!&0cy3W_W%@Zw6MBoI_z{(aV<t%Y5${%IQ4Oh>Bey`t^Y8Pqw1>HC48wKfF7oUg_dhoGfeN_VY!XmhQ3)jDFs-=$jDus*$D)w<@JL;7FNpw;@TpRO{{&6F<jy363dD}7HNh&Ilg{#^B(PD@`<N}tVzB@%`AymRZmoD|v(?dhpNcSufTlErUU&%mSz=O4}sg7gQQrE?=8A9zcu0u$B6^{AE99ZJ#bP)14pa2#pg5a5_JLP5#|?>bBQBW<AiZAPg9V#@rxoIklEuBsl1`h+qthw6a10+aj-MJc_uap0K^7Cd5TYg`o)RAORCD<LN5Wg;vRBwn-2j6Aew(p~F=%1vrLiw7D*Wu<zfx4HAyQ-#Gu%d5%zFr_?4sqjwm{pJ}BBO$MyC}T?zJwc;oJ((X#t{Fki%TgcF8<b&j%k-=v`O5opwO5uwxH0gGyG?_%aiH=D#^~t{G~qG5&0RJlA=At`M0HV*B=)t`J4{c9hjH)GTShhYl(jj9ZVG%U{}<ay6-oD@JxP7#j`Pe9_Y7K5OHHdWFt3u9c;~siTVs`U3agckE(w>oI<!OGGf%W<hMYxBy73<ohuq=YAK!>(bC$7U98k)0E1CB-lZ18ImspI`pZgY)VbaZ-w=NLyl)otsRwhvzK8%=%z`*E=PgFAbKS^?yT9reec7<9k&7s%^u683OCXYmdq9a))oETqsGswrO%=PZ37{zO@PRyh5Nn!k9Wc3|rLdnDIy)&(#vkx<t?QVxJ+ic1@_K~>{JVIlmXD=EKu<CTZx(y{@HT<{)`xRnKE4Gn`wohqJ3^0lsL{;jbK(~T7Hz@)zy7upjDP01?sL~DUrM-ct#dx;-uy|<#e31AAOH*tyAB8UP2qyRluE9X$V7muP27M;38m%(<1|aY?+7;ad4tZex1lR(rfCve2jJp^t);j9olWHy#(`Mj#g>wZbq7s#6^XK$B2N%H19}R(16D)3&gc#RQp+q!!)COPjNEcE}OZi=^3wo&k{@W@{5{N-yBCqS3U0@L9=Wyha#+v-Pm^Tj6lqGY~-H=c~43c4UfjMZGZKT+Fxq$dupu;`zO07W$drT<=`DaV`3R`U}I3~t}@vYRFCxDjcw)gX->O8tE;Z}T#;dNqARUD@}UwSrqxUcCG*hr_1Y5I$|O)~HQ6v0<bNYS{D_M<P|K46sKWLXbz5Fw#+<`vzRI(N8))Oz6uZk+f}PtO+(Ebv%357Bm{UT22xe%6$7V_SM9%KIM+b-3VQ<EhJ0-ksXRZAv8(F<iIltum5X370PJpEVGpW)6I1aH>aK^+kt(A%<2rswTz%)pF~lxX-LGMc;-Dh9B3{&m`YQi0#bMFcQ_R37wPXt@;|QPVEivjBZL^ZRb$fmf#VykhpfkrTEZB-Z<zUO%5$-k*^bk|Fwv~1!b8L4ZarQ7bfys1<!kYmHgKRZp||<Oruk9P1#nMSTe)A&rqrlq<%eY>*2pYq34i;NDq3F$pw#n*K)u^>e2SL|Il3QFU;#Crv;9RX=jGXUcaWm`+)yWG1f-JP{r03;_A$dcM*)7xJ7DR0n0R`l_J1+43*;wS6fGUhgLY<9a8q?5Tv0ob!}_D$aFUwW<p9IP%;(u1Y00DOKw7d@F;R$ItdKOO$O)AXG-I^#kg%HrLDFm8a1$3NM<^OL3%)t@Em(ahT=vbalOh)Jp2q_T&&VX4M<!)`eO3D(i1Jl4htZHVNA(Y{^zd6g1~B4F@sc#w^J6bSg&+-FUe5-OLU_?<WS|<@f8-Y1?}cgw0onWidf;eM2(noq2;`bqVvKySv)*VgOcr4=a3q>oICwuhvS+Hv)Brbj&4Dqbwjmca)cw<Mae>~2y<G&1Dq$g6`C3zOA%pMzG`@Oqx^_d!<#Q%Y=H<#Xe{aP<G8Y2d6p3tL;HpIXd8D`kXy_$uN}V%V;Qt7Efe|=xs@(>P-UZ7t@TYSa<xgf8mWe_xhpxfVsn`n*F3>ELr9q>wkmppz`98eK3lfl9QA0AF7B5`A;B5HUN30FD*!c~BUP2dqeNlUFjzfe-e&b}d4i|}%$lB?5o@_tAQj@6R(-|<=@L$R8x(hhlKI3M@b^zr`AT-Ah@CZt625g;#Zp<mOn3P4ElM=*h=CDcOyJ}Sui8KCKYwZelJ!y$div|!eR;XVoSjpsIHkKmiR2t8)I`7tks}Lef%=wY3PX5R$Xm0{6XN_;PMvsW@%h8tyDQz=X4nCL_dMXD=Mjy%HY)5g3ogm$p~evjr~+{v_Nvlmp`g>Ye;)0(W;E=VmO)*!`P3<$+LE5y!VokJVo`-Of}WK7(XUb^l?sK#FYp!yujNf9?|8hO^%z(g^@BQTlg7)x=!)!^zmJEiBJ*y`C+YZQ85mcQ9>#m=K14a0w3K%e%k#8h=L$Hcq4-rhH|h0m1NIak0?rF83B<3z!pQ3oM^j>l(muht&p#RS6Z?G46ZuYr{&d0t!U-NTK39#S3fZgYnX+tJtzwAmBLiPuN@iN-yq`f)7<p=!0oI~Cj<#lEdc@!cBp1L^ot8Ew^Yz1Pfuy~|)0V<q%Q{-KM~DeAEdotkaeyF^W}e#;9lVuN1mfBWtBE9At1>1pZGd2ed;A=S^qVywjDA8B%i-16{3N#9#1IieY)IoN>PW3n)pVT0-BMZ#1`ZGw5c8vzwmy3bvD6=QP%D{EVYHRVEQIcp2(P74R^s^k%es`_x1OeTIvJKL+Sx~L*sB1J<ng2XE+rCAegRO(_6V2Ol`E$9<*&NnDC6_pGi2lJ+0}v{g{<04EKVv)CH6DE`MbDpu1bF1ZJ2~V9|?==Z7&nZ!sr)x^N`R<y}9XLdpz(0{T$wTxYxz)p-x#rHoaGa+}$$_T^S?_1%{=#?ML@f9CrQhG_{f~XQ3T%7&Erq{Rpsp6ESFnYBDg4({IqyL0DEISV>~KO7T5-V4);&T2=745QKHaR|}p@8Y=6SSIFit5G$LEHQU)x$xqslznaSUOoHNzNbME3gNu0;=klc+FE13U^UYn}@iy{#1^xg>Xr+Ncv>qXuVQY>0c_{E74X_}@2(JB~Sln{wsHN!ZF5_*O6|Lflmke8at2p7Qogj+b$C$Z&R=!y{swQVktAkjROR*M>5A54Hy1LZ4h@e}w*U#nvRND?fQ*glf$m0N8m3x7~MCvNJdzs3Na2+cCb<?#gz!@2q^4y6^`R&tBS)OIk+TgVjv`)NzvP4n0N(c1Wo>2awrZ1$gFWs<2)eEqQkO7n$Wwk(<*fRaE2(->nom;Qk90S6m`gxTmO+57tXVSNg%s}2TQEFgn%HFnLcd{ZC4Hq@sDcZ)Ir7R}%*xz~KGb9<R=vL7D=Dtb)P)Ph}gl0Hlw|djevR1z{yn_(0dB({z`{9=*Ae}aBvXiXOh6@R5-%Bm1Q3Z!%dIT{U&gmUci2BWjgzQi6%H!K*aO+Hmad>z)dqZ9>d%qm6(Ja<ASOGY^ZuJW{-&uGXyKw}3{=d3I8=0m}mM3#iE!9!bAf^{B3~MT3;5G8v07lUkd@Xy`0xZnr)#Kz=?cM_v*SL>db1J3}rN$#--+Ju7PJwsp<l{iu(UB;}B}tYb*-J!~5t1&s_aJu4J95&65KaU>mn5N%b9n(I`@IuNR;)FOkzX$uXQO!KC1d4})rvO{_HlTUd6%zyXnA5B+C*&Vd4r~)8riH}RM4<5t?UxT^7jw<t#5GC$QyWy!YEP-8{$Ew0<i~p4ie1Di|+!H!T(y0l7nG)6;n~(k&Anm>pqK37nE}au8r}Ei_bK0vuZ4J^a?L|UB3A)_7y8ma>kVSGu6>CjEIoLYm$MM{VD^w^UL;NFLF3=IGEpH>*vKzb76jGUGbnE%%Ijay4Msk!)tWAYKiJ9Nn3;i0ex7IlW^BAysYQP3l@0H_%-IN%mzy<KF&rA&Q;WiNUYchgMv>UGC^~s+reSAt`qJqv|1P`aD&xxjjEcYF&ax%jj)R3-DaCF!SO{=V`0i?qbToFke|Pm&JwQ)Xe%e|_&kQ3s4vkM9VE>KD{O`wV@+RJHaV%(F)Nod=Yu;N`|9D@#wB)ad(;4LRJ;(9TwwG_{FvBoyq=c=W9u_6fDd&INE@Z*B>;!Q#VBoC83MP_sp946L04RJ$SV5?0K-)e7-RXdVEYuzQBDS2XLCX4p-6LLi_C^7W{)9hnxL|Uhk*+d@8*!_#ABN=)nr#2LhuN~vNKcy%TzJH$X)XT8nN<bDM`fN&nVaT_`gY*y4i;174p1AD+<<40GLI`!~r@WV`dFX2D))H#nMtdv*h>#f&eF5-zAwwoi^{sdBB|!4k$=rKLJCyZkmJ@C}mcnIGX^Go1auEqbLWeydfQ-l0_a~;??BR0};^tmS2yk1ozTJc(dfA>1WswLBQiOovh!X!N)unF#TzCQAi2jERYpIVV~7B?RWX7RHYDe<1Mi5kVL8l_hS{@y-#%$d%8^iB#iQ<u7z4LvhSrIPUNc`b(6q-dGP3013B+%W{S6pq`{D(*cGzDQUUbZ+AkGUGy_r){hQKxTAnjkx*|2B0B;Q!3Ulc~JI<hbB;`om_3C*AJRC-brISjBtOtTs!zCQCm%(s(8wW|VsWO^P|7c(OZus6Zg+w8DLKD@UMyNKqpkGd96S*0XGufoLSUk>+#xOB1{&LFz<YKS?V;Ur+Sq*Bij@V?>rYZ?9MWGuGhEC8pTwk_WN>jKvQ_oQ9#{F?t%p2j=41qmTN*$<@Xv<KwyXl<~MS*=-1p;aoI<dKOw|>P!6=iP=?rJE@sAR;|$#B%J%N$!;;#HvVBOFo?PqZy^SCSGpzBZg@B<x6&cqPhZ<h!qy>ubv%-&1Ezp%Ckkuj+sMpO{*s?{)ETH`Kf8by8H|t+LjLEsxE$swmuLy`$K*80PLUOT$>!wBAow;(o+?o&Y#e;i>0(;TW>Ip2^}dh&slWS$l4^T|0jp&`RUKk?4GE#pxat6_`F!l(Gt6oPCOCk>rg9zLl|{iXS)4*Jq_d+}VvLgi8jn*gR!4=Nesrl>wK6A7*wCV>=<qv_P)VE()5d;aTG?`=GSOe3lFRfK&b$9nh&mCOI>9geS=e+{^&V)nphQfJ+L)0RS-E+eHKo)_OSb=p&^}DWybeH<$qi0*L{B0eAs+tQ4z1W1`JwzE^pp?j+De+mUb;XNd{_g+awnOlH)csxxLxN#`MTrb~+9R-bb1;#quXggfGv<MJwKNvH0QQnta3#7IdH#wO+o%h+gXupragqWD=a6+Npb;}k;61c@&uDN6V0W-UiwH7zQ|T~OEzU!WjssjCeM>p3|g-^n9M-7tMTL?u%(61#$PK7yaU!pe+RG@_xD;`mm=aK_}$wPMWdATlVV!-FmJCs74C7RBliEpF1tnn{*^e`H@do>V4JXUI44M->Nvx+(LBF+>I$I}+*iF?>8fmGIFN^l**LF+q%w@>KZ5fB}StMB{--5P*W{>|<$I!L#Hz%cv<U)i*w=u|)DZhnCm)J`Ksr<MWD|ZhFQ<Es9K{s;cBvH6bnjK@$}--H6BxLJ}*9*C3Ga_-9p;3=GQP;J^nv=nWJoib*h&9VnpS3fw@DAOy!tvbnISsGIac)qk4Hv7g<plu8}Knbt>hbPDIS^m__VoW|8iD7a~-eD5Jn4;d4yPC|A_xb5c_f~-j=Bn?h!n`pi700XYKh%^T;Q863ma9aD@)NzMm%8NBp=P)W^Y}ieCc8Fr~4MY=d>o5N(^OQC<6{OM25=$b=!rk4x<6w+OkYGRDf+@!uHDwqcb7fyTnY8fKMeC=>#(4<PxghC6cKXU$Vp|tUs3DCrgi#ZvDEcVn=DJ7=%ce|GO52e<i|C6KpGygaX6M?MqRaf@mmhgVFC|Os#+}BM`O}Fay(M$fST@x^hNz{QtC~-`C2Ur@)qMD}AM-3E0>@JsijuV<Ln~3`EBE+q(anZV6ro2+g<J$~KCvyQnX70sc8fCAAS(p0fxv(QE+q$y2+#$Z0A)gq39^`?Q{v?#=R-b`xvH<r_ViOW8xU@Pg*|&G)A8ybii$oa@>Zb>6EW4OE*7TKAqp|6>2;!_5+(XpxTx|yCwt`QI5_-45<<d6l+Z%o>{Bb3=-!jMU#+lRU3QWk<dcwIeHz0^!^d#*DU0=TNLNLR8)eW*!mmcS`eY_^j2dqql?M?`j!-Wn6E5qKnQ7eX$5U2LQCcdhEE%EAhE#maDPt1baTwCD_?vm@5_L>hhxCvQ$KMPRRU0?Nogs<T2vjGQ@3LfuROe?P;osSqExlqGin`Eqa>biD(M*4q%$S+RWF9-pOM6xEBqVGPw<!^yLVk16VU<Gp*%$AwHmP{3Gc{~olc|`lO|p)wI#<zWQS*?j5i+&Xv=kDjbR)y+E6NSEZi>40OUcwaL_?yorJ{#M>UCj)&`I{FFcM~jk&+W7vWj<~X(5(;N@{h=PwcRz5hW54-EL74#kiNEzY`p_sKmk+H`z%(v%Z?=4o7VpPDb>I&RY~?N2)H7)%``ygzrqntdZ-b6Dw9%yUqGzwjEYZvy60f1dYW~mbF!cpiaqWQKw+kB@|0thAJo?lCks6kYm=Ik!mL~6c%GK*6i|=zxK0|x|9e}IH4GthDf~#L!qEB>JKLg#c%O#Fcp_5p68I4n_57RcNI1MS)JCbwi>C4tYk`DZ<d>`D0ac`MANC4aC{+>k;VrJekju*YcKPx%oR7LWVWcP(V-ZIjJ~RS#!5|0J7n$k{pZ^fqKT-HySX^Qn6WHqufOV7?4(D+q>wpjq}ud$+ib^TNL%33_?+pO#ndy$ok%AA%b!`8wWZdR9aLg#SbV%B=EFwso3s(5r;;;PRi$ysB6CMG``e2=tP_VUi%#4Bl9{z(=(DlM7r(`PW-M~3wTH+LBK2ikIAJw75t1@Wf63%U7ZqnSkCfw~D1II+zcik`Ptk)YpHVEYiN~>WMIsvU2+oWw&KB)|Ocb{WM=6h?<wcJbEeq+hafq#oV=m%*hBdSMTxyLZ<p1S@l!%%88Bv%@WmSws8&ZQ1c}fNfs-l_5sN&g3rfiQh6%!?!*F1?#C}K928X8#<D^DkFr1SJE#>==Re3!__%?N)AsV$uiSA5+8ib<%%3vMpHvjF3T0Spp}Lh+C&Dz3RXlw%E2O3LKpcoYtg;(CyTAOZql06+i*Lqq_8AOLbOFhL=DVEdW?9qT#9b+)RxfANo5kxmVtAaj8;o}38|ESyy3PQas4ixtbg_3HYVr#r0*6!)VRKLgSeppaG!z^UtMCbr{n<q?#<8<Bfc{RF0w3kUOyX)+l=1~*|EIS+7ON+Crjyn<xQT*-r=sLc|~<Ejdx0qmxw=K<%k2n*++%CO+uMS=jyU3qtAuC;{*^ZLXnjIUY#|NXdWWL<jNjQvMIYd-a;r}a<titosjb<+}#6ZNR2cTi@9d6=Ud^<W3Ly#ZRPERXtQr+7bkQ$FLHqHCqst#1MWv&6Bv%|W=Bn;KAoq=F&*e$o!PJYvn3GUpU0pehF$e_pivIr8eUAu+C%C_wnXO|-T$lmT*{%gBwWlQmrOWDM(IFc0csT~vGtrJ<8W00J@^1iQO^?_i>*O}5Datkftho)(TxhaOeze|fT02B;)`Qb38F&1f!;8W!68w>?0`l~vTP2z&kCDQaeNa-kY)y_{95*V0E%*oUfYz$^qq79&-SmOAtwtcuK4h8rfynN7zmo|)Sst>)zpA#;HCZ+XmY?ziS!%K<@mfG(d}V+AiH%hAUeLzkCU<1vC#=tj6kPX9$*2oW}B5H>V*b{KaV+PK-uIc@M#QA{@21<xllYn29kO*bPn=3ZWzRCCKLa68Ex{6b>+_GJIeI$gBhkok<A;xd|23EyW!4!9J8(wg>1R7davQjEuU?o%&^M9&9+8u7sSt+QKc0J#l?as^-bjRC9SI5PV?;Yxyg;xsdJO#9$5PB0^2G@7T<J`CvPYilKsTX+BUYMQCXzynFa2=kh}SLplUbA(p{J-h4FGX>;?t*eQbdI4a4N>IGxs`{CCuB*rZdjkoGWhc@6->dPXqUT15Lm-1wl(d(>8QI-s_&yEqeQAUoq%DHsr@PagtKFWQKuAUwfDJIT%X@2W%9M81wA=m5aSl)k02p>HNANg57~f^s*JW+M`xr^>JRlQ~eV>ZQ6sRKr>^{%`Q9k{@TaWsc4&&HsC}frWe6%4=j4AeZQ;I^yvn<<Yn&><sqmgMdYH#q-9_x~EqmKXEv@`TvLoBJ--_b@uaX;KVbU@F3e>pGiRal$0Rntb`Wv^Y3arbCLC)9DMImlAUy2<mdA22hm4|$W^f4Dbt)OT7SQ(pFTDE+XwT~n*d!oRK|X}--LZL^)TJ<>A>+uOxEL9BkTlDeT%QV+Jo!#k?(i#JVSd{Ki^e}6x;<G*9!V3R`Wu<P&p3fl@$4(EPbc;7b<x_EBA*)p%Ty@3zqx)aJL-CgE|h_Z1yzs_gX^Ot}$VuQqf#?Jm0keEPQ_0b!TE>lRm4Y>)1HVS`1ksYKShkprs#l|0c%GLiD)=aF23j66JN-e_A;P#GJ5Sou`0m-S?;)bS;aNz{_e#6pfZ%TRa)tuU@5sN|XsJHPfQlotHc17WStPe{p6z>NHuAi7P9-qwl%RN8Y_%>+t#|!a_P1@Y9dtz3ozm8ry{N`%KM<r2;xh>is4>(dI?wi(bpQ9lO2oPve?L9?jEv*+wK!4hgOar#R8Y;9Fi(2~}uL7mXnQo43La-iqeQ5bSp00ZwD5|MH`1a2=!{g4e#t%JBpWK~H4i@%DtJTLyPCfr~gH_11O7JPaqmlVQKWIn9N`1uN8-UP<=H#ipnl0sjMfYhuvR%GTDl73w10?>}jS$*z7AUoH)M3ws-|{pG8GMZnXopSTr?F@!6>YPCSbU;az1w-C^(!fmTOfQijj=i{{nn+w3Zbx$YHom0o`3EQG;+Y|euxBELo7Yc^0or*rT|7|VvxL3(u@u$S)W=ltn(24AH&1d88)YY>ZEs&0F|JY9|srK6S$m;_g06w*PQcMIL2BNIAP)Y@nRW8fRP70((qX{FY9?#-k<?Ih{h%B--Fkwjl#742hBguTKHh#VmDx2GzL)3J0kbo<XT!WWkgZ0WMEwP=quG<fFJmlg&`)6$W;B_xsoM1($saI0M)MmuK}}|k57cC*aH^k{%3vI4Hl1N=hOdb^}f<hg&6^>&Y88gOgMn3)jV$l(fv1sG(<(q06XCUH}%-X{Ww7TcuPTHNb9g?arcc9r1o>6a_YyXx=up?+_kzwsLqgAiw{s|99Q_E8Ab0%%fc38?~HQ|Yr`pEN~W8ls0Da+w3hcg-LtO^$Kr~t=Y+*#O`i?vfbm|o4PWYZ-50|E%9OdO647I5{<JfACGor=H`)bk1Xg2ZgMqRK4lCmsLBWHICw_Z!E;S{+O1pxc_64{YU7(t$=|v|Ac=|e(g;&^bYkOlomnF)mQ4cjS_;-@#ghX67iVM|kmC>&m`7bhk0hOP?74T;hGyT8LVve?=P1B(E5Z><lX{C?&AY7YRfXlKG6^}7<m_!JuBS*DFMeayE3s6~ivb|?gbsB0Hz{>+Vdd-mL1q()GOWu38Aui%F@Cfjq3W4t8-ta;$54ZgfTZo*yd0NkA+DbakWevxJ_-E<}@blUbawuK1Mwyw@1lxe9Ywlh&GLt+V0v<JnR9lAAG1|iL?BeG|07mp?sm9!yO)+Cs_G4S+2LzD%X}FvN`kn(V?>vGFe583^l=F;C?z*e))bG0`8)h(ik9idUdd^@NvXKjE9k&zUbLKSM<QRMB66WTp7TIJSs-#x{VNX$(8`<K6e`YDr6bNzBf#(eRS&memWOFC~nq8}eK~T8j5hlH}{w}^ao*zwzv8MZv7HLSu6ro7At-}Z*Bus?dG^fMq+fRy>wRll~DT1b6ii)&?f|-Bf;be#aekE7N0@4G8;#_~Pg68Ec=l`T@uCdO?9B#p_iAbd53QO1ohj}i}+~o)#Qv6RKWdt!EwP0snyrnM*Q*$3qJlpcJ8a<I#nDuLm=b|ytsW;PKB|&^%*LdC^08zbez06`72+Mpf)73#omsBo??CaEwRK+{$ZUTWqVT<KKGaWc{HK#MjLyqy5;?@&X38()A)QhAyYdj+#5c2d7<{FW9Soz4F0`eNY7kt`0gNThd;M}H_rx;%d;kzEf{>!xq#L6CZ6s3GFA)4cs*-BoI1bLuQ+?Z1cTjT&eFcuNacKDrh8ij*Q&(^?&QG7nPxc-ujly#2J+;#bHpBZJ2o#DUdJF>ymt0!CGavChE-;)E}c{;(oGFfVN{0E7c0GU2e&NQtD+Y_J+6u6O@tJn3!su+-W&nf7Jb6S0<Z8j;A-s4CxB=}Z6uALyg|LbwEj6O;jn>nq2Sv!SXDZM8j2^(Q5uYPfYM;$>b%{LT|LiCpXC;r<@BTR9wb|)_Q)qu|3*@Ax|%n3ZfqFIN#go2>7mb5&829{U8Gwcok8;{)9tBkH?WKgrrt|{MZ7y~NTHKE<H`eI6z0T3;&%kkrmTtCVY3|g8_&V5AD`4t}Sz5@>D{LQpXuvQA*`4MfiEDBwZKAC>LxxC3vKuE<C)LWp=k7kNQc#(?KNXRDHH_jb8Ji>)D`>X5r(R5WT#Gn1xDg=7B;}R|+#!B8F`tD*jru=p$mi&KnI7<<j%f~s=%(Sr`mx#5++36oL2`x_cv5-V82)l?4m=Oi0In^S@K+yMI%?{^Xho+m1IaDaEi#2?~mr;D_7z%Fy<%1~eXEFOMdcrw)nY|R<H(e)Pk(DKU3}1X2i=4pn2T58zJIKd8OXQc!Yg%wCXAq0lhe1I6uhzPRvDVY`-((braaNbk3z(55nSGnchNu@>%MCO$H-f&%0oRBaDeis241I9H=M4WlT6Rl+uYTTTaZ3V$^$NWjQKES-rVpJo&@GW%SYFIOuRtHmoew#a$!TQQ_-%6Tnp<WNQz{4>e%VZCx%mG)y~^8j4O*rbZ0Dy=hQp3nR-hC-#}o57a-)fc;Ke^I%MtGTmU`ocp17Vr51a$jGvIvp9SKHf6~?7qnkBWao7%bEMebebOSt25dKYWPAI<w3@~CgkT&J8s$m)5}nD`dwiz(Ylv`>aptsLd$;H!NS8C*0tbm?Z6gFnRjGdztL5hI5M_0n7!Wgk`cK>Z~_T$-e;1eL^{sp~NmMrk8SB{P3Yl?I&7!W|(5I`tN*@I1O?x;4GSy%&OEY$4qu`I!1)0RxOLl~?rysYN~s@u+vPtvZNOsexF?zuKSn->TU1j^$x@cK@HJ-Ii9rk=W86+-bct(;ehCZw%EkH-;>@SQ9y@+^0O<qs6phq|IGts1jcj@bhEH1D9xYO2|FhD+eHD4}&ghSeG~NTy<GJb1AD3WuBK9Finm#yA`$$inS<av^d9G3tj5_o9Fv70od^o$QA)^_=5<7F9YOkj9v9z=;cTQq*fSZec$qD^b=2@cu^P#_XeY_x?<7HeutzTRYTPP@d6N_{0b>laHOJDXhgIMXXCRfz6A){iDGb9?X$zu81-h$eWJakPDTW{(7bbKx(3toSuAW|Qm8*GDEgw{TN0flgDTuF`sV<cpU{@zk=@iW8y`JRBN>cRhlZw72Ok?f6w3BqTDSb(cWBugk+Y^%RpzwL#YUXH^7y~jM`a#`p}~?CVLh3}Vro>=6ark5R75*%Juo-%Oi)k4ncM(?h`Z5tZ7ko>wZ_-{(A^(oT>=T9#nkIW%k1A%7GppqAY$Xb97w+v0H~#zVNYuk?+%*m4=-CB0HBv6O0%*pbLE!gr}}rJzZvf5EbVJ^c*wGMDf2*c5dB3!?bjzCqgiXjY`X&o`1_WL823A?wP<-+eywV|f{IR~`>shh;B)o~hr|4fE}TGT$B$He`ilpwcyIK7<?Nyyji5?#FPZ8ZKlbvby;Hv9ztlBm!df9jGQzG(P<(gs(s;O=+s{n%f}br=OcU-`Tsk7(h4??6n`hJI9$|s{iT~gg8IoP!`zlPp^;Sjs`)4f#b3v^Q1=g?GCH)^zVfQOd%E(D*e#@-vK7SjDHn&hTLH7Bt3XwSuCWaMG4K7>YK!x%<B(Q;#H3iP$iG<gx;1;+URvef9!t&+M0eV~3`7itfHb6iv_p7el)yh*WS1WgYr1G=LKl=*6iuF0bmmdKDvIqzW#$qQq;HSGuY@l2;GN<B1ASne-GUp3ic}WHnP4c^7Afg0I1T;}7*_yW-M&&z`e%n4=DZ{(VGa@ts?>Zr8>LF$+pVX&;a3lQQG>qbCcEk;I`DLlT->wwF%nsOOg@Jt51M2w<jQ#FWw4u#>z-ZXsRVLS4%O4m%F@BId5@?nH5*1t!)CorFa(kc@t%(?t{!7Pz+DiDRJeSe^N0MjkL!f^&nb48~=p?vLNMZaS2uL1DQSJmv-D)@~K-Qri6E)6{9FOMaYMVc-al>U<>seTyc#T3-7gVMI4uq)#x}3$%fWT_b;R9%3mgf-wn88Q9d1GhRnm8d5F!G;R<Sli5o249Ph5s<^0%VZ$vhWh6Hwps)&}SE*d`24NbO!gv(JfC#o2kE>f2XUb!=bD;lv5O53B}|2069C&gubMI7?S}y{!iT=(|L}50xt%|@=z+|0c3X+s-fb4rw(L}3+vse=?QK{3k{0I|HgJD%K5et)qz28`v0o?58W>yyEx2oHpLmDFl(nMMXF3(s7=Q0@H2)D)3mfuiQ%~<LA3r2N$ciuV)vVheu`K_K^7qk^WU(Szyi{1EJss*u>WK>UB>;f!?H6Nt{y0D&8cTQ*sjbDGMv?h_2jjcjwBv~MUMJkM$z{Uqn0fRy!)o`MBY0vFG=fneV3Eb(2>Q}ij0zKo|lL5=D0&Le<Arol2Aazir!ZhA?@6F`XXuSI3)N*AJn(>60)DeqovypV7F3hxUC2MI#?qK-%KL(;G0Cfv^g@RIN$-Z2PMYMS}!VG@zfcVhV#&1S<6XivXyr#A{hTexFGG!NwR|7>Ps$Z=)TZYhU?F%&4+L^74L#DtIF%TDlDmwF*RXbrGL>Cr{EKWdS{LZUZaLa;2K0Y0bi39)Y5@c??eupkrg{XpXVSv$hf}&6kiQT`pnKI`A0~^tNIb$SS^Z#ZED|a+AGT@^FAOKM)Sva_zRSntwVY*4wJsY>D53#BX>~e7283SjLgCparL&9KAGokM=ATol^Vo(DDhbFt>@XR?@byfzqC`U;JJGz0_#7BU@LX?vu<Sy5xPDJ)3HX*gWjo)dluEXby~qXc@{c_aPfu>f95hw5mZFf{|urYEK_q5#tu>seJ24=-eT2l)Rg;BB=m4!p}c!Ll10rQ>AoQwCwJ+qFEkx`(+Q@YP!1$Xww=NURS-FHd4rk#51o@nQ*OAho5D}oai_STwL?eEW3EZj2`q5y`#4q-yb|{WRYCoa$ILSJ2OaX>XH#mQrgZ#Hp!5VEi?s5)A1@ij2W%LUco!<{WI}(wHrlJa28?iq3;RXIj^qc}(g`gn_xk7h%j`S<ZY;(eJbAfm1?vat#UYo^Y@@^huJ+r(Sp>{&09s#^3?BelQfxhwR`AgbZy4I=D6PkAuH2dAM$Vb&|Nr-|5U>EO0I&dk#dc-Mti<C%=3#YKiLFx-vd$mmPXDqHeKV42qDc*%eHMvq30W^Y?(TY}RW+pkMKk{yx8ad_YG|9W54$m$Rc0c&-*JCGGuEQbXi_pIACj%aZs<0L@a*${+>&N2w4>p8j#?APjH&oHWtlVEK`JS}D(05xXL5Gz#5lzvTI}d<jxxNOT4Y38<;*zJDVfQbv}pKFoo2{KF=SpU3u($>XEsOEGCL)&tCt$TjA<>3Oz+mlx*B9BG?lj#lTyeo=j*ULDhX>MlIfNb#p<Vt(F|QVQ!$@a)fV0Anz_vBqRZ2~MMPsM)%o?fcboGm_cLl*ZdoL(qwQm?i|JfatG$lxi%PA}#>9=W;!XXR%5p+ubf&4^HBTL1sgKv9lSj^|<zMyK8QF8%)mJ;3qv)>hzp6}rYiORVP)W_5d5C`UdT#Djbx%!VB}YT*=c-&ZYZ?<qJv=;y_|89B)z~B{Bi)j9!zLV#iG8SV$z`?;DR(|zbQz<vE7_6FTurMY8IwUqGR<#X-t=fx)2ph^3UOq9cpCSAN_X&Rgu^*w*i9AHZO2nt`{P|ri9B6|>eESywX!I#m<i3$OJz$vrZ#GG@^q}sn-crDs&7S9z8aqEmHJS}!k*E6x%cV=ijoWx)jiu}np6?LNV@xuX5%UA`nyIW^z*$!*0abTJF+q)C;(vG(F6sK!2pH?1?u2|3<XRe0Fa_YfD0K63_#E#!tr5*0FnR#7mNxlM1Z&zop4bM2VPW&5TNcxHs^_$P(y<V7aAZ`ILUaB6$mt3K&Zf?!#CW@fgN*TaQILJ1PT=FWw0t_<N>)K=t08*6Cx}qfWSb*#R5hM2O$_{lz@bGU@&IFFa(ewL7*Q{U|?}1SMgC*whb0HM!K0PBj@U<@=uLgVO>SE`yRJeR;|>@$clU~o1I8C{@=A+vqpTJR<ElV=~B5@pFTFfwLQC!dQ;U-k+&(Tvzo1BCp2;f=txI)#fJUNvYX||zj=ius6!T%-IewY14a=H5{ttjITFN)m{L7sK@*}>7N$suA{m%O&L~2Nh=>FtA~GXV(6kMHZRXIw^Opt1;$Y5M4y6-PwETq?L{bnGYkz9WjnwY}@t_fl0QA}(S?TAjfI2YLSwn*$kG4^Zo>x-r*B*LOwv!ZmsEJi+%hn9bp=N{k0fvQk90{(g)h*ya<{S#&6P}%Z^^@>aB&0Y%Er^z_@RT4+uDE#`y_+Z)Gz&-xu8B^X0`g!@Q4Hn~)D}!4nhkKF&gb{0=Q5{)7CbmNRy6BOsP`}(XPlzZw-Qy(jTR4z3-;H(^G~1fYQO?BP&DzwoSQlkWDsc(pC)qjyxMSYDc%KQU{J~Iu;ZCQSw~I4ZrC$Uo{7|iLhMN6>^O@N&J#Hm=v4E>Sbh%=O#pef3ux+MdiMa;lbCngYs^<Ih}^o8VDtrD<STHH2a@gT%D}h$&mreeQ%<MO?J>Nd&bDkT^ifG*;#c%fq?Ot^5O#w0Q!kDVJM#IuZR#oI)~bE4Bfr}02GBMqW7K3Q0odD4S0y7p&)Lz@&B54GH5>P4@0~NiUG8v0oe=T+Y09Ig;!X&vYvq5OKym-<J#c`widF-#o`CGD%EDE&(YqrtmTEB%D6uV+tL?m9BvhXURvi0|2g?wo1R0fMh-AXs<Wf)>Qkp-aDPxP9jIRO5-v~*SnB+vk-~n-WrrHND4hOWaQdeA6ny(MeOCkx8%X8j^FouCQfb~BDPqQ*-{k28+P0|jrCRf5pj7T*x&q#(pTZAUBLPXE09BO44z12uJ->aCdYy%e#@Zm;!Ee14&sW@wX?cOW5Nt-m3(@epah%2H_74iXsi(?oP<dyiOPO>)mMQ_MbY511}N}QPFmb%Zr1&ZDp3#{>L$S#K9GDUU{uR((V<ENVGWVH+YV}_DVX;>u8WFxG0G*m5K<U^=Q9i9mJLggEob#i|}3$7kxv{Bs(?UMl<mJ%imdkQoqyteBf@t3-7jT5laaRA{p_SXC>()tC*&y@-ovc>V<UA5biOBBuuZXlBKEC4p?<ctLH=ydxUQ8oXyedhy|yxm0$Ozc+Wy6T$3g)p2}d}f*a9yw1)xQfPvF=gm?Nz|q-0LqW@GWisO96?#br$3^s)F%g6Neh=w1tAsB+?=yNyi34Z4P6j_w1oL_!Ts%m)(}4JH3jbW`<T=#VaRzavd6KpX+YgS!c{wLFPSefduaT*f<2x<kh~QmxKMhw1>{RtKcwXQAYkRt?n7PW;h(I~?Wg2)J6g&oZu}~p(~6&HqXIhw_?n#2j6~#Tk#h}QrZt*6V;Xk|Hi_yjn!-TCDbH{tnyHzz+Zh-XB+q`@w#AkJ*8ZQxTckxlnc(s&5!&TxWKOW29ZXs?pF*;Usx6*Z#K!(Whoa5cYQGAQh;Dt^OQ>zAjTy~vy{hP1{}ndBZ5%cEo7|zl(o}l`#W0VU7iBxzD|p2F^9Mz6=$VjrXI!_U2G)%Y@(xwna<Lg*pGd6qz>hqP<OZQ*c3SM35=a-)0JBA`>LtI92XxEpoF72=VEIQx61c$o0JI_~Ckogd8h0fwWKBIAm8N>QKuP2z2X2yq0)${-m14DZz>Ik{8I2CB;;!Tij`ex~4;EqW1AGBNoZ8aSC>5?%iGqG2_VkT+jo%yK%tf-j%lw>jVghCfV%llr(CdRV`!XGGAFFB($EX6HB=FpEfR8{rg~KirWvqf_c(eLpWyigXd%J}_*kT!%*BSqS@INS?xR6>^3}-hiAqADNzQR-d9Q?GYS(%?56TCk8M0<X<ffdrVvf1%_XX;$8CMk(LG{tkAPF^YXz&m(9-3REJimIVnjH-VQ0HXfw#klJ>$V7>#_tX~48YCY<3zXlTmq9noNrO@;u6jGok>450Luup!U|bCgT@j&+K;j_-71!cVzvbFCu}8)JXIDAweH2_EzCSPgKczey>I;;{f_dsG$NZN?uHnRHFE*U4rva#Z)<LmCzH-uOcO<sm=aw?d=GJ+&8h65A#|et|LC^dK&Z=d%rXH{?@tp^?01Eu>B$Gr}?`D5hmHJTt1B?g&jdMB=>c=GyIHW+fRe@nOs$s94w7_IL%_%Zwcu#yLaDsIolF$!tn)BQ-W5%>}LbE<tytVPvFE`E=0+!;fknYCpi$#p)FNgtzd)lX98+9%MQGS^L8(CCllJOUrz}l4#%{VLhS@sf11Hmg4ZVMt%v%BvAWX8ws=mmj>$1Da=Z*e?@n>NFsvFSd0sarU`A9^u$6Fs*&YPiAYFBfP(-Gs~L>33M$fJ?}}1(3O|on{&Sx*xK~-RU8{1cu=I;CknjE`K7KxS|Au4tL^aFPjH19mA7B`g1AK$1v8D<RX7RNJ>%m_7z51C(cnIqnGt0%s`R97Hox(z!sB55Cj||DF!{N1jBFRg(agnZRo@9M7PCmvq7_JnNbilY@8u4ujTNb&?K=Gb4We4K1`Fs06+PX=**8wmRZE3xB6~An*c@rNcAD>7(L;pt$!OtF5BioOg4J{o~SpB>2m7OR!s8t1p*|{*4>%;&G**KUQEof%iF_JMB`Cj-g^X`)g3Gud<V+AiG-u8?DyF39NK!L{in*8fX7^DkKj+qkWAZzd%$051TWOMW;PPvjZh-vnY}!aM;ij=b3m8;oRH|8wt!k6vr;WXcnD(r>nu!v0wsmW<2j%NPs{-)U(X97F|1^O5-vHG+|Z>_o>yob8H)p9;Q4zZBb-`fEa5o-B<)=!;008lUEUBM0Suz^nTjSdP&Uvcn26@1CG1&rcR{{&qZQ92S7XaGHXf#e<=cy0ho{V#%%?Fr16^5~&=}G}fjz%?4N<>_l9SEeoQDdBZ*q)@9mj;YBK|B0eZnL51IFbr)Ui%+-30QPi})_k@26(Ib%?d-KM9wOfygYFl~ctfaP`gW7M1Hy;(@i)B2Eud7HcNFz-`7o80R)WCHt$QE3hT1D0&_)wA{93jn@zklF$fQ2$LV>ecVWfoE$*Uf<aoD(M-@9<W`n9>a}4tU48|F9A)LD0Zlh5Ei}mszqlyqwMXn255w8h@4Y#z(AVKIVqP_~?rL%j_~d}h&OA4GFJ+?Wc#hEnMtV*h^JAeb<{R116`~MUBj{Wt+8w$-zVFl7&yfdfSdJtw9*A6AF0AM_5OIkNtGIJ_Y4BugumRr{WOwoi@idPm`AmehKLxNEYY{~|_*uXGSVW~We7>8<5}Uo=ZKPD~(J^?QN2)_|wy#oZhW)8<nZtNLw4cTTfcN4X=+0bLQ%r#79M%&4$c)V&y6lD|TX8_FqDG}QFQv&?RJx8DT25@?y$mT^<505QnoX)BboHth57BF5?k!*;tb{8s29AxO!}a(PEY{k&Q9f+Ij3vRlOvQ-gS6S?)T3GTGIc0z#1!<Ewxybo?zA#Qz<%~C0qjxN~0L5V*9RYps3p#UL@$8IsQsjy#`;GyOyIFR`JVw?aP?+YFpG~Pk5uJ0NF%>=gh+3yR?B(~eD+UaA02XV9D9{wy2C%V@O`4PWhUWm_3la(d{}F70ORwymY4rLO3gH93cqnpz0e1j{0E7UxS{{VNxE+jLEg53xQ8b~}APwUpyT}>(vi=?^9~m{9{0LYM5}=|XLLDdi%DfCqp55%GoGH@^I;~d~Mdwql-LHNti>X_E)v{_%x0TOpF}~B@d*`$jruI^qhVi84ocJfDKiyKV@7SNBzP@J%l!*3tNIKtutkT8fH+>;EahZa`gp5B4J<#iToRnJVWg*yE7=mEOgK`GL!s`NC=1kZburnPmAd?)66g$()bV$OGi{#c_?z-5}<q*TJD;HR#k?12!*FCZ^-IoS?liXknkg>Z7K{vTr1OU_}Ot(D+mP2d}jS5pYbC;YYNW_H8Wn_Y!6&@c44Z?zfHEA9+jfGH14R%TKvXT30iCqn%c_9BvKchsH#xN;g8KWT^`t4aos#IcBp;WwOxIvL(G(+$U0zeP54NoC|77mBoY_=E&x=FJ{m`vj$j!fGkFX|o(w}oG0E|Ak4c_Xz;&IxIS&eK9e9~)^g@O2i^;`zSs%NDr_0^4-60k#Dt&B0L3<^%M9UML>jpL7-x>ALCrqmJ#bKRhX=sOhWJq+k85Ri&sqfcv%dR+w_@)j?Yha#laE@Bi4R^$OV*dyH1Sm`?binZIkLyl>lwpgK|Yug`|ZKD|#59d?4-#FxUfD~06$cZDUWLn~`GQc_TmGzJqf5F8?uh@&ELI2uEM-sS@%QPPoM77~Lx4n}~EAmWH2A|xUrB0)xyq|gD;QqjWv`WnGj>kDKY&|SKvnQW44?!j>#T1^fvvuoN&`}KVfh~(;a(&%9OtOawj?WkVnj(G7Wd)<>&h!ieevHg@7SEYn{g@)gwufxGa;{>nMZAV|^_NZ$_De_f`h=d-+!B^kFGVbX_hB9zg#SxN?sJ-N#axOlhA~iYIO}b4UpG5}EUL^{5I2NHz>A<T{qe6J)zdN%C*4eKp^Co$)F4^Efe34La8X*?ysVdFr97p!Xw^)-hPVrokbR~{^5mY+|3*Qm@XVpYJJfv@`8GA4B#HSj4r5(I(f>_pgq4)WV>>6YX#rLeimMsPeye|{gXr|#srKCDFn6iHSAkrCB`jtpGheh<Kq-RFZd3auBhR7@0;nC0@@+s>MFROLbtTULDU<E{Fbc8@@(KmGH0QI5YQ#_0HA;ct>z3BIx979w>a;gloA2UIHUB~U<9VkS@fpSO#MSLQ>0^WX<8gBihj+dy*l43z2Qi%?+JRKz)x*o|2>TZ%tGfO0(hTcVVr-DNbZJ5Tyh-em6sa2cSlWj|k=Y(NwZcOBN!f5TW>8^H^x($R3a9-wK1}RE0RFv(gE(DlbDPj1MG+7K*aE<D$<Y(1)1PlIys9lU@8ONnhEiu0*Yoq(l1ziibJkXA0a&9*NLPQ`*ECK#>c!QR<0pV?!uB-YOnFnhENyGv(u>LJb{<9)QRLcgqf}4<SP&Fv>wOLV_Ypn7MlwHRn10mu57ac-&k)C|Q9qn@?)G0}PW9!pMm6{4lIz_Q{N})Sb(xI^y{2*gCES<hyYk%u5drt%=f6-Gie6r^`oHJm@t7?oGP5kMUA-}bX4T0A_T6KyUq{1c6kLslK6O`M9*Bzp%6T%O}7aFjis}lz0!xmKd6wGiV1DzR5Sz7-AbKhguA-MfUNrCSPVhRATN7${A=H7GOhY;XD9cOlpEvqR@Nn}UMUd2<`7CwU*G?>{v)n_kK{4p|8xtLs$if%1`wKE0)mQusCrbhv*XB!AkpSMkwacCY0A911pP$%%molaaO1<$${V)fq^I$oDO@l*i}3VbsG3-57Lr!8ZwZby}Yc#F-r+3}|?RoW&Jm9ruG->cjUaswi(3@d9zqikn=Nqy)R*k>t6ZLs|_9tGm7SH@tI8A8BZD2UQzOMnCaIb@qG+l&3mI!?_U)iCl1cf@aoS`j%y!)&QxDg{Q5u%J9CX!S>4`0w)aKh(@R64$Mm(&w~=gdoPOIeyy7Ykx|;+pV&!9%6%hV<H@sGBO~jf-IEDhOF@3yRtMGRpITocd56Rf&vXnS0N7<3*Y~{A`feVoQdXxs8_$m6QB+Of7&LBoEjh7fi%afdR->6Ktu}+DdlVrN}rTq{8TuIJ$N$}AQ*vE@uGY>p8lpB4mi}IMaKM*TgmEH1x-kKWk@h4KZN*^V`P{;?Rs!RrlPDabKL)7R5Pd$BdaI{s36?f?Boawvo0`YBvGy~_0hD(*N>R!1OL$+i-9UIsU`2=Gl=Kp0#&o{_m6kDk_5Sd?Y5i;6{IZ@k7rbysn$wy@#MyRn-j~~XPntima^>g)6*j}AU`_$!5}tLF7FXZ+9T`mBP_s|q>LdG5&O(iFwWzx^%9Jy4s$iln}yjKI5=%M3X__*h|9;A+2-1g;Ob=I2qzd&Yyy!!DU3YhvUX4!?iB$nKxiEV_*m<Kq53ux(*BkH0<t+^nL$Zq@b5wqL`{@(2+p7Gs~HQ-B5G;X#R;PjJ<`g;)RFX~Hz47YKUZ|;{p&~jcN1NNo3?>0!1*~q0~URxCtf6;z-6-D0JkXj+=UWi;+RKYa@@NOKP2LfHNWxGU^Lf-q-JtOWqVl6Rl&{$Vij;p_S3g&>}qgA7Jr5fwFSr3u|_QUm`~W9BEy05KEL`z^)#}(Q?{sOX&MjnlR@rx-wbaK75|*p!xCWa<)&{MLvDKWcjC=VpTDdI2dTiEv6;CKJYu+@0l@$^osicxVf3-!*#@v@qXN$eG{_y+R&(U=`woQL<xQ}<^;r?ok3d7K4o;k5$;pTqX~);tyu*|u{6d|xcZ8IT5OAMa`^AFEPm}XA=&nV6c3watHop|ACtmCdO|;Z^Xt;DjLj^DQ4^Wy$SWNWTc6W2a_(UE^ktT=5I{3RbvxlG2HV#9cw6DZC5X`)hDExmonaTh~Wp8~|U0MqiWCR%B<_PT_XLg|+Cx_#?GPpF6E5|_%GJS?#3tHi7lv6JjAF>6o!0r}$wQor^VYCJ3a{38R@Y!ea<p&5NY?^-%PkS;VP%GQuBHh{$fibU}TPnpPAdNkO+q_NLEQT&qarpiY@KXKrGT?tI^fQ0bsh!xgK(iQaoBcVbtFhJ?s)TukwE%O<c#nGc0mxof=a$j&it3C=?Hr7So4kv!j;Fxoq7D11!~<St@VzE$c7&Sn{!L*(Xz(5iY&hyeLJP?S5RD*)>qVI*cUX&aGgnJS8SML;goxN@t9C?_h+^BkPgrp<Ys6}=rUF@}poCib)o2O+TE|lwvDDu~eG>8;0RNb{`v>Y>ckjZC#gG7C$I|ho1o+HmG;I67hg^T#@E)MQZz7JAzWYDdWZ6p|wW#1k03$KB5#)RfNc&Oo!1A{t+e?Pn;z+pycnM4G;1&RDLe<DU=Yu}ccA#!Y(W+ou7hSu5tw2W|B)<eObR+J$vHa#V>1>Wt3z%x1{}PYcI>ruZ)P2MkdX?YsLZn6#8tMb;J55DzVQd9|(Yvt-8{=4?Fw=;?cVnYY4VBd90m&tZ2bEphCj-cj4#o!Mi3!-LZQC(owS4+=-h8$)RgxvUP{TrW>%&ujT~&>X__@Gk$_ll{PVtu?k<^;zW~FEGeXD{OMfgZ)9I&gDN!GceyODOe_~SWnl#zDi?!7XtcFVO1<f1Y4Y?GR3VlAH_Kbhj|V5ziclQEQe`G}IA<aFGu&spHvL*9*f1PR+a%mM1NqY1E8X%VL{Y(|7mRQE6F7=RXcXwhDmX1vT`MOc&Z_3<{msrgADTyvs$<e?Hf>~UdkHm_vT-8Y4a@3a3r-yA)9C@ctiq@3&IRQ?SlLn#+twDw#S%*`rFPgo%d`pzl^$4fok$?~3vMYLV1l<5bLdGM*=&P!09;4G<WJPTcZYMe;DX;^jS2?tkOY_cDvLYnKJ0)YI>?a+*`5j)3eKCu_qrquDdA>vGz|G>V`4|<)tV}*_p9WzbwA||HW^*8*|kN6<Gi<ck2?qE<$%P;k_I?dTw@nj)C4fk2$BZvZ!BZ38OXlN8=cAexO?3ya<i+s2Q<8>Rh*YlhC;#>wS1Qk$2E$oICMqehclz6uxd-r4_H73UN3+qJL74?K6FObc*!j$6B_^|@;Ro0v<Ga6A!!gY4sY0~+SWTZxKiL%}F<8ilHE0wWy&WTQN<fu?Q`6_$2_0G?=y{0GdSMjFP2CNk`CS+7&fx7{++NR+VDH{zv=$B^SBu0=lP986!iL`Hn(^Nf&8k`(B$wtXZEjV^cDm*4NkO*Q^WG^cwmowLVgU?a>z7`TXH>t8bmGt4YGFA{YRx2&3NK~)h;T)&3g0o!}oC9)@OJn;5PrBe9KC=CrMqYyb?9rgXKDUqFxv5-SrAi~k)+g`YiYuN9PXn6-NJCF7&t=#XXQ88(#_~J_G9&Lzhd~U@)-ZfudcDIH6{QZj2OFWPBlti&z~>Hdu#f#q>TCy@sO&uQ!Z5*Jz{-1%j+}SZ$!r>)`(6@IvU&DmwA$cP8~<OEe7ap{=;z+V5{QHy2imYJqjZ8HZHW7?gyye1xSZH8GcS@_QS3u-4o-z<96Pi3g{MAAa%V`!lx!zssigxr<pADO58!zgbX*|%e?Ud$LK2nmc{T<>Ug9xD1912_jEw+$D^?g3I2Ij4wq=l+Q+U!ALp||(J$EyTxKyQNCjJ9FhoprTGz}_9*N817i%I3+ma@T9g&=YMAp+YR#PVQtrI#HH+(Z3ftKA!?48+FK+3MFEvUwEpvDxe}UZmd+@YXNM1&L|zNw$&Eft@7c;g=EglX}L7f(0;0aFl4%ktUiw6)?3U*6L=Hh<E@Ydiegh`&4Q%v_XL1#htZq@+f73-7ZFi3f<J1`lc+jha_w9qj?ZcVMlLUF0h2J>r3|)S?utIO?u`Nwcv<)TWySH1lR2;w^9(lg#o<J0m`wo9VyUIB?t4&Q8c^V?cMPc%$|wf54LlE*-c4FN$$Et60(m!@PaE$7Y{%N0=ogC0qUf!Iz|u}KtX|xip<&XgsOH9K(<J+Scb@o#>!n%awyPtsnn<tO2v@aCc9ZpOhlTAh=<3CTmk2rOlvSMM3Nuswz>=(>AT_zSA-74!t$sv4Ta0dNDF{=C$~{kZO%>bM`}4&-=Ju?guxiVpuvShW0^WeR)>g&LnE4yB$387B$rG<EUH2|$EgTRsM;3LHt3U{g^)HI&6`)4dD%30pGtp~CvH5(u8biRIS>vOO>;If5Ktu`9R??*UyKbRC8aefCFMzJDJT!=LWjyp({@Gb!#VMY!r=lVI*N^xrnQWaOo~u2P{UXU8mJB@a+=GwdcY3VIxYiEkRZVW((s5h+Iif9rJ*$$mkBB(ixgET4|QQdb188s0dR4bp$fEnK;Z()Ah}5FQf-%(YgwzYxOJ=P00zeZld!@<0|qM{#>GJoP^U?ttsv)C`fqOfwWwn-$24eYnARXQ$s#Q(8dy}MWGX08lFGdPR1pPDRq>QGEr-!K;4hY%$X+!OFBgp5OXE=S(VP@mRhOWoz@Kz6#dVLX+kL${)i4{4p}HHvY)~Q1;slcmPDg0;Oxh5_Zka-e*H2V&%A^5sacPXHkB#S2|4HywkgnoSi=9)+_F@nY1hYxQEWB*npgK`dP&)MxgBT3vveN#gVj2u4BZr2SqqMLM)X)OkjG9`a(-6@aX<bSPfjIZATXJCVj@;R(+RapgB0@74TR&HKvN~H$PK@`cN||EciH)kikNRwPbuUcs%6PR!V5V=<-RQ~+Rb4-RvZlg6_Z9v<hXiXm+*(~$Z0!m^lRp3dF<a|a;}hCSXFthOrR39<-_2`P=B7XM1LdVO_~Anzqs)ry{^~B|oQ!6&kj0j97C@f=RuFrWjkHU_EOD1D?M?Wsxa`>xmK#~Y2f>08-H}giBmGP<rS3Xb=+RQS?7?!lbX9J)wc^3DN>h~^Zemv)^*-dJWZZY_vJo$`99#VGk%_T7M9j3>uc=W%n(0|ZPSaA-uH`~PN-&fx0W4Q?ttE$qa^k4tI10c;L%EX%AZ6G()tZ*p5{lZ@me!15+=|FyZo-2BE}U5F?+ZkAJs?RJD$cxYrf>dq=BaR5W8y@FM8ZtAzg$;QpC!j7=Kico9#)PB3Z;mcP>Ic#h#<i0SvO<k37=RK8xi~f@+4|gCyxa1(q?M%&P5Q0zU<X0`g^~Rg|J<8b#2ttiDdsCa-E#)P((JLB1Z;0FVsg&Ol+l!ZlxzLgGS@{TpjLgmpdkPR2bnO#<xZWFF&>~^X!$|_r(<uWY1ckal6DWXS))Ydu8HY&$!E)f2J~I>V%?-=}Z|y84zprD0EC^iaBLC5JT*Gk;&X%UV1tK0u;@@t66HJGOsReUJYw%R?EQr*J93e;ZhJrBLgG#Wj-%A)A#OHrub}=?P{mHJ8CyusNAninX}YP2J$E)K3ja`mA2XXqA%}rW@>ikt*b17IM}9qOiZ-5-<dMi?JGBNS0yL!!-oUuuBUY+;^ISJ-(EWMC#r1_8kwd9WUSng6&l!ZzfAkcV7+#sQpS~vF<n_j+Nqqakn$w1l*b=F{QOT+P%z1;cInDh5Y*2^{KrJ>qiNiwxVWfzX<~pTefUhZs8SW=xel2K6J_<;h`gg)Bus2~rn<Zh0@BSk*(zePh0A@sm>+w~yYrG$*=jPbmAbvCeV&l9$9HDf{OXJBso6_;wW@Q(I+?=XMCL35^MLL3$7jwoQ8C*Udn(6nygZ~>wpJ=cbt(dRus^XN?k3j=SJ$)Eq`O+DO=!2#<(!O^1{<jXBo~g4W&*Qe;W$`04MZQH3r>VCR0n{L*0h{7ivkuB5EiUpP@pi-L=Ba4q0~7i8qcRIdN5DwVVWpPP(rX^Fxm<kE(VhjuUkWVRjsN)Dwk7HQAw$LLUgavL`kVAl?I{o4Z#!y1U@<~$<SiaqF1(xTbb=v(?D~Bv~ObL<idMvB(0I4Zn}`fMJ2M2gw+159w<GI^R$!_2I(GXRdRI1f?1Cc3B!RRjLZy&17$8PgW>MdnoGNcGzt1kQ6?oZY7_x_(yq2LGSV>XK0!IqW!uJ+kq=PnXjF&O@$tZ8!9%hj=@UKYU~sTqP5fL4rOQP@FHh2wk@GM&iq2|MK<IJ-GAV<NL_s5Q$a{bgMKUJtPQxip8aW#qA`<D@xtg1;A`)l=f;37RhR2bRWKu>%G(Mth1qqOFX(@B*3Y;oNY8zB0H+9)6w7Mcp>`Yuqk##;VXctp&%;)#>SADg+x_oKoFTVS;{quLFi|Lx4vXhT7W$4k2C?3q2vZYoxB9wxzRQ8m>L>$n~7(aGWRo^N)RBeX;%<Y@W7~VE=uVmVv%Ip2v*~`tGnPR2FawdO?TPJ+o?z6V<zW;k>D>8On`Khn?&52k3$#HV}_9c{)s5F+UTH7G#0OL>q93GNM1QLNjB8WLY*9T<6N>a*A1jPU?7?naw$Qf#kF`&Qz5Da7>0Rh(zGF$h9v$l<@L%e7S3}O_TaZn}Sfcq$k0PxXJ%t@$WIR#bHvV+$1*=MZUHug~LPQ74M@%Zk*l`M)5rU}Wi9O$K{&u-ekqF=tYe7iRWY%i#&5(JjHISMY|GrC+qMKcL~uEw0W+~S<~Z<NYHx$vB(`v~MedX+&DSgZ0Qcnomz#B?e|pBB@_vB@VMKy;TMM?#GQS{$<$_21-1#W$QLyH1(c6xum?M3osDK=f1QxL>DwrQ<I`Ga7PWfN;{vuuVXPEc+5!hEdPV!3d`5daag0F6-HDWwivzus(u~KvyzoNz@Gfvp+(4spqvj=%{dg6=U}sYcjlrxnPU5;KF3;r@McDOH<6K2k4X4Pr?zwKHORr2k>g5hmZ$t8ynSVCZ4D4`09?-7`kyf6efVGXT~$os?B_xy6ibgA=6OI3nBt|Xg!dU^{~h_X}x-)#k{akH-eUHVIsROm2CTcdFUw4&s@kwj+#7uR&X?5a<#;}fA#g?r;J~tou?Cn3&w_`RJ~T1SJbq0AhnL3+R_z*(g2qeBF4*b$QY=HSgB2xxbSyFl!tb_R+{>9;f9Qz-M0dKOp4oA31ou%ft*R@%!ewKqSe^C<MJwTpdK%+P{@%kQkn;AOZvFg=(tQ?A(K6hZ$(a|^JTH)qrDj-LNdU3yjo9jmj7;glug(396wfsmnGoC+px7Evj~4;cfsRQl8fmeoQ@wxYoW|d|ICz(@OH`*_HoEYI8$uFU}j&>0XIZ^8tWJH5gRGy6nR2K!Jm2~X}os15iFylv!Hdv?(#4cIzY+CbXY|BI<fb$x|P3&Av=HjO^h!umAT`aqIA)Oa=U^0?V~(s)nN)t=js+Gw%Icq6~9;R1hI)Va;v3s=I`)M^2X|ns3%^#usC&B*_A4zTy!2{;Q;xUtK_6|w>10<Vf^T&^r^Y8_NL9VAG~c2OBw4p4Bd8Rz~j<VD}Z}k0n7pS8Z_%BAeV%liucjRFOes=&^Z5zkc?o0BIaU;69;8>E9jir$_R7g_&A9@W)7u6L}_F_6^qCPSp$f>f5L7l>f<t}z~S2we%nOGo+k~nz|?=2jBb(%_^{Ibht0<N3jprO6mW+)fQoTQBP%yDG?zEtsMvCY|F)a^u7AXz_K4kRQSMs-Bt*E9xvv8wJ+*PYXYr+#v<I@9ZR(#onpsl<Ly?mSXE4g}K%g)t#~4msdURA#rA$dtEVmB(u(}tU7ioI=u|aXH5e`vhP^g+fzFJ+n1`>U`i0*ZccDm7XmGzf!K5ic7F$y+<h?rWKWd*>1X?MKD3pZJjQrDutlWm=7Cyd}IfNhJ@g0m^{40l5?FZ816<G2w#ks@42OF)Lqw6E+IWOegFpxTea915u26UzjLgJXj&MF7^FjWko$)@We1GoF?)n^g9&hZw=YJy>xb_$gn|E6KGc9~lCs!)4k-@!&;T@aHu&1>dyiI!%-B@i#tkS8&X6>w{R<JPKK6;-5)AK9Z3OGDL=|GEv&hEjAWj5vj|2>39mT^H17A_;Q+JdCpiU?twrH9~^V)Y6Sdcv<d{qt(YmJt5Rt=`$DaWN>s=2wP4#m^vTFqDVh?bO8HQ?-&j`~cZ*s8<bE5TL5IhK1m`)XkBPYYXS!GIy3Q1*kP5T55J1A^(~N<~kpm&Fd8W44eTx!;p9p7&bGAE4W`4wya6AC`x;T88k$<{TRM=CPAU;bcZ`RLZ;zTe<%kacWS7#GEWTxuk&eme=n08#xp^UIXL>}>At{?{k%D$uU#|QcDcR1-(S+4FnniWr*`Xz=4d+V&XP~?tqWrBgQZ+L=Mk>x_xN^5Gp{@c0FPSp*t`Uex`et>p|$(vw2aVg^P+a1_V3z4H~WkJX{)_@-+WSr1fc>cip!7m6CS-z6w<}IB_N$fUdsWaw(dm5?uwt3FngTRUA(ms>&793Kkaqkhd?F{<cudfsR@kAivW_aQQ62FB3i_tr=@mJlWTuY1)Rs`G{0gmOO+PL9Yd#7aA8nF$HMuc!i)(o}LRj<^NaAmvHDwSh67p$8e+w$!$nm-NITI)13wC<>hPjQOTZByB@U}5&5ywtp0<+=&sbDlc)8R!tp@rm9^s)HGwRH!v!VkO8BR<943%~6k#h8bE;=bS?+uoX4y|0K-?&7nfSe1sU}d5o;c0cht@=;>PNt#hzU7!DO6aIfQQa{v%aYi7ccI7|Ec0lQ$N#MYV<qaW()FcF9qL4XzWNVl}3C?2S_XR+y}8eo|>zEdC>zQ6w)*Q7A;ZFHXlAAzAp?V~v{$G$O<wm$BoFgA$-RO1^}6_5|>vCPwIn4SMPVI}Lp=d^cmz_*`Wfm9I*38?;+I4;Oi{}5oZGfNv_tGXl<i+KsnOET;S6$qw#?w$4kBBAE4yGI9`N20ucmY{=pG2n7a(9*W>X5GFLO=nTNVc9TH)8QEE82)wTw&PjMZ0yR5ZL4$sa;g5STjx*!yLHI3^<JHYAjvpEeQA;tHuj{g0DqGKVizzw;td6lM|Jv%Yv8VD8%jrZ6-Oni8}Bu#kC5QQEv)p6*q(xVU;>f*y~%Ip7j~RW(7#Zu&&>nq9Z7AYBVM0q^%q`$7A`Als5&o2fs<D8?|nK)K!0}ItLe#my^WNK(`N;u`0yGbziDPU@wtvjs9m!AjU>*byY}0f%^ULXbWmWwIwUP)m3@}plkiTkj%t)(oxy7iw?8hPHpl`r#wE$Nnr}Ali=d7kS4G@GGw2PR;Q>|ypnf5SQs<J@*S}y3j*=qVo&==QLv}#|$aX7Hh<i|=s&xm&JTE8G`H8S?KH>V|c@Xg40pz?~i}mfthbu4!1(p$-LHtL-(rsONb~B7vCFR1~n+tq>^ZRM>eU!uPe5ie*Lhg#FD)s49HdJ)Sp3<SuA|nJ%ry1)ue!1HNer31;sChWY8D4ZFjR>#f5^n$mv6Js0W->7yYz%**=oVS)iUeY*C^J&Zt3d|plyDe<>4yvp;Rd9g8Iu0x3ul)SdNoJY04Y`K!`Sj58v?G3L>FipZh_zQc!_Yj<z#}PF(sIIOt^UR%ow|*=>$|uw9spQJj+H<G;Oj;Ll<W*9V>f;+p047*Hng3hOx=E>A7Rs)?e@^2&_jYqY2P5l2covmI0`4I%a7ZzsBTnS@)Irmi;Ag7QBEVsAUC^vXsNma>8hih|T(FS;tN(gvN2!iVNLW2Q)pdpobvwr%mk_DtFT}LPF=L(c2HjG*Nhy+N#8n(K7hd7rFW6+FHR<OrzvyB<~d=klEp3Cjd>}MU@NeeRgUw5*Iq>oT<v&v0Mqr;?#;Ph4jqiHTIxHrs=KC&4n|*Y$j)^(1qc?*!uk!W4S9PK{SvleTgfpFgmQf7@#FFGJPy7e86}hQLm6xtCrzZ<nY`m+D}#ta2jW`cGM96y(&>fb@*Y7j7-~Na54sGZN`9Pwk3d7rzgirq}zRP!v03Sk2m7*N)K7TK6>`<P^(Kv+d6oTjTtYmPYxN>?(Q>T=s&Vee>;XQnSuINkYsLMbdzio`4Q|Duv5j{qOaH6=|QfI0)T><B48xJrxE{<jwxz6xUyX2JKQeR6nv8k3c)KQ3AWive?Zh7n}4Ew*lcuC^c|13AQfB)c<rsJhsN1b?nRtogp&@2H|KhS*I6#qA=-_P*TpnP@!h-s^Ft!Kg~y6<&Bi_BrzpcczB?a~&SQ%>Mp$joL~M2nVAxbX9>-R@kXNc@c9HDfs3IGG^4L^Ri?hVgZy15ec<Xn#0K9(@XIzs@UK7V>e|=_zxEs!3SYO(O-nCKk1;MML>k~voA?*~tVOnBP&Kbo<7T~wMr#{52q`W+Z{hzZkVQ6}Cu3u%{&r|~bEBxg1sOtzgh@-#?K;=OWOC+ViK%o*gact6@D5ruE)|~}OjPfiDBTCi+{K<m-U^ot0^|u8Yd7oKckd`5iLm+OeL(P1>Y%}U`->xj-fm(gQn8Y@D0FT<IcNrAlm??1!DlY;5Bam+BVV4O)|0`E9i0;6rED%A*k!0{Nf2PTCc`2Ehb&!Dk5cj-}Iem_KENRTXN)qmJD(5Rpk+KF;?`HNQH&tF{bWm-YK1J1g^`&Z-_3cT>Di$fjLOJ;}Qz1*_mRSJ=aJ~8PPol4|R*ydqJK;RCqk33a9QKCT1Wnfk$fAIf!Yp=RXxS*E|4gSYN{^E!YDI}u#M{Ei%;UHyJL5GRl^t0$XABwpWi<v&dxZj7Mf5GaxOcq>dMR(CN}2lJsxFDqgzDmdaN5`CKpFWMf*~Q$eLB`31L?Wj(jpGz;g<Vw<c5d#l7HoF0+wy;z981$FONdUC`pkVi*^A#bFv%TRDp=!JjA{+4N!V&so>?jH@|(d5Ax_l;EEI`t%%*we;BjXz31b<VlPnepI?j^Y1(CMLDLt`TBdBWy&y=es#Ul@AoI;mS%n|kAK8zGpM29vh5Sk#EV!Z0o{pZM(%4pBC+%#Lg6)MMTN<{8bC&cI&U4*iXY*GnXlWnu7h*Y_^Bjdga+@aM;0JuVQ}0-40~NHhXwSCO9n(9Dly%K^Lh!)~2xULE!#a9eY{=3#c5@xdQ7(^MmRNzYq&I%O-8^_|5|Nfk0&FP~by5QEq8SMzXqs{F_?1v38jmgMPAt?Dfj}1m_LuzUUo17(2Q)oOgT<L~T%Hy$x&VVb<9N3TT<&1R><g=bjd2!{cTqm>LjI$^+_vaREGTTLO4zNuup!l6#1&3vyn#S=RAc|3d%-c7vyxG-+_vPg_quk1bh_%lU6^Bo;~hu_%VLGooTtl~CX{7SIU!j_VAApmN3$v++X^Z+()mrpFj!OADsNi;U8Bcoi2WhOt&y%mvVJNF2-x?p@CGw7CP1zaJr(nHS)i(R)Cc-Ny}dxaaDaj{10}_+mDnh-9T~y{bBUxl7>GcW!q|}0w6Bqo3-H3OzexIA^4Wj93S~0iqFD<^EmSBMA7098+a!|LIbTzKHPv74lW3as??@nl>UJ8xysx?AGfX>X**lO0Q%lDbk(of)t1%JKiRl%Q;3*2^cu;c@BrNwJBL#N8C#8-MH1R>R@#V8eR7%PyAYZkjws))&D09#jh-LL+&@i2!GR`yft$UP4rb%&>Yu8f^3l_rs^-&*YlAD$9$BE~!pAXJ278NBL>prcJf7@`1GV_&iY$ZOsQBZaiLqo|<rTo`p8*(fGjb))LG?kelHi{}NDf**3*4+s0And#h!cirmw^#F1X|;C}(5g~nJW>^9R9lW?d}^RT_?e9`J<b*jyctl1^kJ%)u2`f1hM@s!XKqZ5>@KT(O3R@oV_!XTo6AD!HDE2w;fQTU)42ga(Ivyyf3@`Z6?R0971h;$gQUIi*VDF~_|xu^UaKKWabB1LcjV~|{(T`~=2wqQhg{Zpial#L%Z%1I;bviTK%Etwwv+cfNBmE9OAbhFF;wb2>DbjkL7qY|QACbG<{MO7&JB5pTI-OHjFPiCrc9j)mO_)fd~gY&86R$igSt#sDuM{VJ4r0ggbc8_w|wsK&&`f=JH?r<^GF^^!E1#tE$G{SMWpPz!72QV3ab&Dx5j*HjOluOBZAGEs%>+%{e9BMfol%=RfuTx-^@Nf9WIc|;|%t)x$L4UtP~bQr*(X#WT^Q{&h;PY#*wj#4tCbR4yiyc^<a(~-o;b0GsgghnitFzzv88y^7zq`Zgo_LnY=FPZ=yKE!E*4&p=ZV|qXZ-QmV}H8VV%fdCSu0}rZF%_ncWbG?^pC!zHj_@wgOZ6L2jV6PA3@q$eV8vMtv~oN)>P*4J^b9uQOwDpT-nWRzLZneM8FT1`Z1Rd8ey44qdvU%Jh|tfOk*@C_)&XWf~Ez@}n~^3KGWRD)=Jf%FtO83RnYE9=<q6zs5u(R(`4wR76L?ktk1stOq)Xyo$>3;Hjm*d%zb+QVheSK>b5UcFKV^`uYi7C-R7TF3Wo-N^9#Pe&@`SNs%ce!=>+HlO8jA8lLsbOty!nL8g^}zXfGp1fj99wm`tQYK_apj?Na;OT8UILNT55Y{4H@gWgY0i5ARTLZ_(x@r=Tx76jMO(2G#S`qUi$w5ct?lHOg_V1C~z==t(aAJ2{?Wu=b?)jZ*KQyrT%CCgTY7wa)9pB4a(SLT5^d0P$2v%C$WRWjx4C4uxCN-SPRO|4@wI_EO+XB83eXL|IvHGjAhOO(9Amj-<VD2@w5V>Sn^i9lSQNXQmsYW6?MS~#@R*Il96+nF>8NDCdEf;ZqUL#Y&ERkZeoL3aQI>2!00iZ$d32YQa`e99m1d~G&sQYbF+P!3<E{gbk&S#n1FmcE(L>6;DoU3%ga(S)5eL&vpt!2wN(Tm~r&k3(wS_QKP~LtN^|y5}uxOTk8hQsxAX%rw>-R&1nRSx{0ue<0DcB}O!HvA8@=MHU9!W5C9F+#_gv_@i05NMBadDS8qLqQWo>C+g`y*ZI@LOdx9=2O*i!kK>TuotYv4o!<BPvuU??cDvBB!7DmqE!fwzu^XD`@(vHtkt}V5pQHFM64P%L19ez@9`j2Oz#ET6uLrw5>Z-w9Dqikt@i`~}%DMmwX%KXUp#e^5&v4Lx7cf)`n@7rbC-i(s2n%+6tSMmxa7%NXa@Ln}^j#&#;o`BfTUjBh1btIT!qBF2_$tpdT=*Cz)W*`5PZCuKjKZHwR|hJpWWCk%fBbR~Y<z1d(|DdA{&)ISxvx9kBvy9~+<+;0L*b)+XUhaH{7LT!g{G)%D_U@v^%EBCIaZb9u*yxL{(@@%JV-2gcw2Qlz4PwcE=^j28>&Lf@$XLfPd<%!M>b(!p<+%>8H)~&FmPS8sr<aiAhf5*#~vt5RUZo(r@FU)Jx?r{9+czi;ty>SVZ!%M8Y6dzx5-S8jMgKgpo(uqm6?`}+?ek|Z{W_T_-3pPs99yRcsDyq3%k)SYw}ojSyI&+Yl#-(rGZN$^DR+LL2R;7zg&2(Q@($LPYWGg4iCAgzh)u;wuqxRTG1&Bjh7)WE=bi;c){05``n02?u$42En9%;H-^!{P$s>i%9-C&z*FSMARVSh2d@O522|=WEc()?h;pS|IS<nUqNs$vSbnwnDgeK@=~-S3wXnY>#@TnOYu9pF_R@C}8|p8timE564J#vGJE`JyA)MkE>@XD;sEssm&DxkH2E$q8p;hYquz=xWEs60%7s-f>HZbeXCF%KYuaBfgaeVg06?U(R{99K9j#N1sIW}OeyBvGk#@HoomVdQyhW7e)mLewo@P)jh8wb{%5I{$%#V$9V8*x{mcIOnR8@0D?f%EJ<)$wgqma)vXbkH`Z5IJ#e84lHYGGZ{Q+Th9LuofvVaC1L760f_4mq;>uY#fzcC8zLRNZS<-;cZ9(^ZPx|a%}dsT)C2*N%uEMLqwzd2i|HwR74D4bp)$z4YGz}+JURZz*T^>%7dvj7t)Aqi#2X|=p8|oXYcN8`Z4}3Xt1*2Z`D%HF1hH|loL1caEA~0A^t!VJk6EIKc<}4;0Sam$$vcM%IdbEQvUq+fbgS_fp*;Av;hoafw3U__@1(Bwb@wXd6C<43IWMTYX<p~@@NhJ0!smEA|-ut2K<!b6(Au@KoX)OC>^EB?6fMiRb4wBbWDpG07EJBFcU!=-;jMrqH}Z_?x?^`0h~i9@UG~&ISC5R8p?h~Q8=My-T=5irUaCy4hcJ%uZA{wrM3dI)SYfmzD97h<3jRT%v=`6Bs7ITGNMTH%LIxKGAQju^Sg`Z6iwPu580E;caNOeG!&uvWr&+AJyGnLs}6@YCB!`DR7^uH!QH&D03VO*3||U1uLjU1V7NcU2GpGbHS{1TDx)ST)Z8PmvXXv~8JJ$C`?8xV5ym6W0gCm*g<Am+<zK7uxr)Qw16)2$W*Y&yc^l^}entlm3r1#EW*|t6-8dC)^v31pf|;RP7G>m7Mdu<1S75J?j72t*-(u<%5rY<2;jm`8Zb=v=<4&Xs0K8>>aQB~WXq>64rR?2vr2-U~dCT@E#s9{`(pfQ3^@kT`Syi+G7iu`;HMBy+07{QYl4HI^<V;IcD`IOfwfZ*S#m#6KQ(!?AVSSiwi5Z}7!~h6{-96wC&KZ$2a{dg=7s1_8y=d8bq`Wxo7JUENmWsl_b&!?))vR^mgoBX6T9>r4JVtUJU4mj9)8i*8gd`XV?GubQVt<lsoR++cK2C)<2m!}RPQnvgf?<G3qxu3M#2O`{%wRD2@M{UA6~pPDFIrjkn8QkuW7hs;j20$Me}xPg&wK$@u-fDfAQPLUX7%_$SmM-+OVB6I-~ij&UkgGI9zSoKy9racP|v^w95=!I_HRHhxS9W>Ge!kO5}$>QJ_NNU)CCrSi?LppJ;SP3jaccWxoSHVqPKMou24)jtB)2))##*ADr#l|xvtp?g~!<<?Mhmrfh;4fB%}u+ikN|mU9Kw?zIXK19b65I%9*q_X(0JB$|?S9K6`Kq$nShuIaRYg+L<&<+oeIy>s;}ykj-I7{J@R)Es;pF!FJg@2`jR+U@OhNh!zWL6lu7)mPILj3?dD+q$3mxMJ`mly=S?^dyZxT@>c25eXgvS=1V&t!<a)d;bT-g_`?^X83MexmAy_p!7e0HroR!yvqTLZRKPSh$q;5y{2&MW|8axGDKl0B#2EqbMU5}x@%o?J+fy-F4>b=vJTzozl^r6@?Gu$U+JeFZ#nrStoz9JbcL$mu0>ivq3dGwVf8anon(Q<~^x5+whC}T$uQf?o63-##pmGa-C|Jn<zb;<KbOw~`@gYqv+api?o<@gBEolcbSIxui%s<;71*VQ+)0zI!s}Ta@#9oO2e&s&WwgTN(di|tE&Y0vlAO3$k1q$)CKhsmd0c2;3-e%&}zO@)UeO0ED`r4BI+3p^~Q|Jp@NUHAik*plMM%#*dl@aaCl}&%s*#&4-&yP0;Us`h&%lITx;r-zA{6tk{s=MiG*~)+J5tEw+dPz;#^TKQYF0!~I?-&^3U>J^K6s|AT=g&`qR#fTljp@Un!jd1*Xm%8v>Ed%8{c3x0-KF^U+bR?W;E6!tRLl)M|FmOU*JxX)0C$Rr`t=7A)aXnfVXPuII9T90NI!b*&zL5NOM)5mirIrIG(}LF$_>ZPsRSe`_dMWi@hjA+U}RqNB4n)pO``Pm7||3qR8;K3$d9us`UR0~pUNUdjZE9{uKaO=A!e3GFr>qS+XJ3SGo3q$q6k6gW4y+Ea~{9j8P}#aQfpsq0v$)~<^T~8Q#_{?aht8(`EI$2whkwI^D8WGmV<eUG5h8#S)et~S)OE>s-MZyuc^Qj=B4?PrnS5eLT8#x0=2+E#njP))?x{Q2_#1%5{7I)`xfz&NVwq&ZT3!P78dS=;sz}v@Ak?gC3$hsGAon@lK>E}&37VtvOrRp{u|1gdmO4P)m^b`xb&VAO=nBTBV2K|JMtZwcs3sT-s}lMiV!APi#FG<{#ghciwOfV+4eV{<_hVmrMSt0X(9jnaS%c$fK|kg?K=P*MIC-a0!Lp4xY1MawCj=Qdfx6Evw|OeJHzBi&sW>)Bj>Kli20%k<?pOlk*%!podz)z`59yt2-#!JORFuI`)UFjf@I;!Dn_E3R`~5g1=a`SwOl-7q`H*<Be~o2FY9(08NltL_e-&RG(P?O=l2irWzLEOv?^(;={UW?_(;fzrdQ6SL64|Jtf}9%U)P+WM8O8s%CJu>g+rUX7wn1Peo!%BfCq=(qn05rVpdmJ?9ZD`VCbEiVovFud0(WiftM;6o^i)f<#*vGM=5%8yk}6!L4qhy0L-}^4?|#Rm%cs}x-hgcQ);3_tw{x%yz$k*kO|XTpnp1ly3U<o6^Lau|Jl(+f)joo#_^0GCSWTOI1RFvVb^aw=v6rQF5;Gw7jfys%Di>RG>NJTgZV7bF#6q{Vw&|_!2}njJ+Yv6j76MRpT2cm;?5W=B{A^o6de<$t$FJp+>jW_ooP0F38Av(0{4`FDr6SLa%2|RQZ^gk&acThcL%wFKmC30!T?L$5hL{NGc9h$kFLP{n{WS*okUfjTg8u-c7b83fg+&ERm~`<84@~aRWEOs(pY1a=`E^TFMahK8i0hg#?Tc5MdL}vb*Y0q$3(KQq7D`XNC7Tt+8??_x!{yWqwHxhPH}3I;_Ar0{H5T%C6m#?mR{h^uVJ$nt$&QmsF_trgg_W>>>$O!6Pylzp$5HODa{|0c9W!gSn^=F_A_LQ%?GZ8B1jQ7xp5%HC|IjvTEN|)h=@k?Chp$tSVEIowa&qy5C^yH{0rWCUdGJVhP*#U;IyJMb#}145^n|n$SsdN7f+{TTQlq;j2g8vDk7MmOf*0{aP}ZmhM4isoZ17cooe(Z{<Q<FeVfp=BYI*aqASSpph(B3qxGA4ARq>q+$V1hPe+$Htp`<VbUIEL-^(ZmZbHnH?*Gm#GSXz+9OZEUW4|>=#`b7cuU)<Ab?e;p1Y@Scq(|z~<rDFWwD7Oj*O3yy?nr>4Jw_d{FUlJMvIOkcH9!Y>&Fd&ILz81vtBPzIdtGAJwzu}6A(Yav=OBAhatv`<AVU;tT%)X3bd4ndE@CH<ZGm8I1|9gNI1ff`GX%j6j<Y;O_wU&V9wPdcv?}B!SP&LauAU&59>ir?6ccUs15Vgvsh_QkAmjnQ56xkM6zD<b&nl?2RM)^GG)f{n_C{77CV3wx`1H-KcA@}i<p8?YM}*<H1xl!;fL{~GO9Jaa@-qqQiip~DcqIUg<j(CEF?p`caTV|YWHL462r<Fmpsf}`9k@bg<a)xTYt<)?1lSFr@SGCvot8p_2G-`4`l%1s2N*1exRMk*Hk|}u0z<~CJY^XB`_MU~zN{j|w|dB-WNXpXyQ8S7MmPy(&ij9GJ-xbFo*}n_<BAO-<}(}?u=FdV#M+s^A|P)#8L^~bur#9)#3@UQ=Luzjd}Ni2owAJdhB6h~m4jkiMoNgp$`(kYS%$}$PHO@$6m#+e_z{UCFh4X>j8$qOxW6IjY)86DESET%oUyA?gK7XKge4Ag1I-wKyiZ-b3g@d{*@;@_waA3{5HibyLENb-fhf-u`Vo?O1qmVSS>_0W2<7Zdw@nmaAD5TH6~s1arAQI!9az_`7H7F@vnsN>s6LlmWx;5~5461=2kLsqblsnz()&QYhyrhR{ePK)L>(tVqxlz((SfA1;?eoEMXT2qMp|j=q*}>`nkj?j*8nmL*bSQ2XQ0J$NEXC%QmYMFGE@$Q=CwOoa%4VU?z7P;Y|M;F#w?WYh4fG%E&>qBvbf|-JG8Z=X^|sw&aOwgQ0n_$DD-<Q0}c4d+MeAde0(o_%RqfSD6kj^<Tj!>o!QIJ$}s=y2Scohku~&L5u<5c@byj@MS7Ju9KCO4=ph(kYz;Vr(fq7A`0SGdCCw|F;4u~(qss~)N=TOmzVnoK(<;Ow7Xd{%IIpD1>#6&=;Iucsm2ci}%A!imjv3lnBTp6~u8`ge=Ym0kt^&$hFM`m|ZUIcMMDo<bWXH)*I+GtCIeleJ1fN-pR6>pqe7)nN2hkRWdfN6;n6^)d(c}1Pq0~3AB^R;bW+JieVDG4FsP|(O&Gv`~$$mW~BGRo{6#i6)c>F%qreb%f1j*G3>E|@_eHYAS$9!y?We|k4B(?fX4jU~8rSB`9LA#4eCkjDSW!ahc7CVWE7qq6Drdc?pND<L@D2ax(GUne@Y{ow|%Ldr^hkA$+Y9an1uW$BN#@*fT4B(hVa)wAiV^}G(g)TUEaw5PwQwwppTqDJmLi%}697ZVWs}~VGBv%}{WH~^PnZ+{&1paVICLnlj>)e$*0)!k}^&uAg>4!%?*q=mp90|Zc!q?-f!BFc#D}U{e#sSlzVvPy?M;Sq5)yJ_9xWu=X?gw%2+z*Pcd+224Q;;FB!-b&}OOX05(@>OXkI5h}`?>^zKiu)>I_QqQTBtaIJBV9v``{M=m$fJg#Sx@WL|1-Qq{j+!+-)@ZLSTM0U0hdPlJQuZR+jKI>u=N!HMuVE;E%hdL;v5A#k8htKG&<4v#Q4i<<h^eQXear{fXT-74NZ<TtN|RvYHo0NRBdy8hMbOk_E#(1a0l0(?sYw0}%=eCCN{vS}JwR?3loi)-Um<1juJoF2a)`?JkZdDEhLXCJg_`w}K<$a8#VzJrIHKEi-M51^cdN5bThL$HdDp#owPSVk$5X5{EDwJ7r183NbBq0BjOpxqD86sg7kMFgFjt)H_&9zU*iA<Fta`SV<+m9RsM<Tzxu>8a+|Nu-=R)dieA~Ki%oBs1ne%7o1?+zs<I%D*ncEvnd}^xjCDhMjI!9o~YA4a-)P+X*vaHCffsG{zh)IK4!7{^h#{n)bq~(r6;csD&i^+s5kz9Agj>;nuHX^DQ%0t3e8{(D|vAjd_O6rNV$7$Q>}LRKFHP4%7hTINv&J{AvS5}*zHbVXKGVn(gYaa<KbfKAzg!PhNE(4ACGRV4&5j$X-Cr}eozheg*0Fr<t|~XsG-I$`do>=PNi!A%GaThjEGLr5%wXfsbAJHuB8My!xTO6!lI(BXon4KCV7lm^;0U^TU$K?XNoo-p(=Vnbb!b$NinEv814$QRB<$MPDH*c_A^R`XWnuPQD>V`a5chT+|5hTgz{&$UvpV{>k@_l%-#x3D#I%cA!opB0d<(Kqwtwe8%(dLVjajaLdF0kUmsO}AdJ({&!fsNuuPK%17rKd&FJSF8_QLS1Oi;g-Yf}R1B(Zd`O*5o8G--pqHvaDKK}NTXQaljXEg0(r;5gvWTzMK7VdU|oLtsUk3u#|A(k=;EoiaiUhK+=kleNqVLJ#wb4q6OUN?u%Jj(X9W`g;B@xFl?ieF(+?<ZrOT6$lJQ=!3yesUd^65r)4G+`M;(z!(_|J2lTnKZ0&-du0`i*H6(u_=E6!|B@VSfd$Zi(Pf#*?@D07|XT1^m+P9+hfNZ`{{I;xKc?|^11%#+%6d>_PH509<~F>&W`j3fF+~{Dgy5~cY|@B7NO@U4+$dqrPq(K1DXSR|Fj5&y2hzNE=oAeKu2JlkA1UyYGg$K97&G83;E7HNm){W0O#9KT{8QrvKyaG>>t57$jV8&f?qKFU@?<~MN0elb!o*pp7X3r%LM@zH=U8R-_;=?J2KGE0K91P5tr5qq&50BdoJLuE?>5<=Y~KWvNxIWKttW+LjW=VC_o(kS&xBj435s5>+Gw(t5#MNWQ0s8+qH{IJ_8r_Txxy5@u_jCNzptrzH+N;G4jNLVa8IN$zz#jNR0i!DHzb){q#V(Km|$~`-`htkCEzEZ{>AP{^AS_+o{e?glRFaj0o8$;aQ%y95upcK;g|Lyf{vrxkF)FH6OqVzUvW~xZD@Gw21)j1x$q{eQ8*eX?Rv_vgLRq{&d|s9uN1N7n==3t0n0~7doP`tAOn&AdZfU6}nf%@##|vp%kJeF?tOq2<C~*tjr$K?@2C(<)(@ERzj37_`(s}_~HRE38eT`^%?C<Fh3Js!jfj@2)zxVxdQQ*&qzt?V8+2J@!w_d`8&6y8Fp1V0A@}3jr^5kWQP|pIe|@OU}Mrurs&3KjpU0}unucvtrW{|l7X}gfpl4DY<icMT@;~1B>KmfG+3=H(Xwn`CA)40AsS&m=0xgLP*1tvcrbYy9K1QbU|D*8>JyDhTB|f<wuO&>_|T(0iEBE;=W_Kw=w#)Qye-jp|Mhz96chDR8vW1X2RJ#IE%1&^emvVu$?fYuRNaPb9dpD4RMsczlaj&~J$4n0d36yX1YKq3mGg@<Bu*#&!5XCG>%gwPaN6)5gp9fhLrupt>#qfCt;D9UGHTZdB%uNL&fP<3R=+WQ!R!|knUiJ-wUv%#ivDdHkJg;8S<z>6Gsw$IbZ@3+&MJ7h^RXd!u)ZaVsD7jt1I=C{b|1aso8N5xbYMzTR*F)@Kqerl0*7dEpj_3ZQv>c&;?FvxFp`>>i%WVJ2w=mcVMHL<d~9!v*n0I?>jL3?lU$Q{U&BgGNW69CE=^E=?KrJO=Yf(_TCHN@LVdf$d{&Ev%~y$&3(45w{!eliQe`E_yJ5-<6FOX_l|{(PshJb`)IX&b1*k&3s7d+(KBlS>nLm}{-q*Q+atxypO;Kkt4J=1zaDnpSEbpwQdiw;p2!3u~kpZKOQbWv86`u*sI0m4H@o+Fuiu><kZQKTV4Q4%)YP_sbvO&^gpyA5MV*<gW&(@|R<<GVE7ne8(T<%XnsN5an0gaLk@Yr2j4!-tM2U55TQvOytY#)k~n-03MUZ^A=wPA8vvpSGcUs4@Ab~#%5j6|uHAc!K9%y4WSJO1J<aBI8$TcFwBD_4N2gFozQV>8rw>p4T9;3AUF5M_NUQ7!-`y5S6UQGg*y{XnWv(4I%f55R>EorqFHQM-;&(m*s{PdoW#He$c^Y(fj&6!l;4a}MQKlD(jG69%QVz@}ZR6)vF{;32<V4}vU2N_f=@q@PU`6v7vBs<oCzjiN+};aTXm0i4EbB9v`xLm$tR3d9^wJEb}=1%9HUkOxW`9mXXNSXa!Ew`>-M4V-Oa|Bh!Rq>?4;TTPL<O=dkOX*C5Y-c+|#dpYo{fiRk{0bn>zCrruxo8(@vNiwJ)n<ucM6~kWfA&Kh+P7r!X=o$ko)Cu_~4t{oN{St3dH?&ug;@Sp;p%Jql4<xNj;8w_Pdl8ry^B3ZT(ua)3Ep<DHc=ZTG^oJesE<z>pri1{D%GSH6Y<JNZjQZ=qhL#B3gUL_5BjfxwvK%dP=q6<ghR#2Jtb>3^EpZoj3WY0U7W;)#n;R^yASWX^KGj%Z0fEFAKCO0G-5ErfVQF3wCs`T2q31=W&|*IsX}&q7yrR<&RZD)zO@#W45JK;xUnKNxH-s6ENwoy72wHs9_unMKZa$c2$M7`*Uq^J3GdM|r$UC`do>qE;=FE~*I&`kh_4z&1VW5ODihKbL1$JW_GmHaezjtOHN5022hylUtuoAP=a?75;x|Gt?AhCo_vw!MB)a%vbn!tbYT5UtfVMcEcsKbBq6K^n;gA5i$ECTE95f!_l#Z0z9^|11!ivMP~2U&HPBGt4fMfvY%@Kpap0-%tBewSF`zHBRuL>BYqh`UTv1qPY99Cxl?oEr34MYO8eV#HNd^Yg|0@AL593bo!t&$II@)8P%0fH41VPw$nWa#g;V%}~QVlSAN8`?0tQ3N++eayOddNR|zzqCF)tlB;J@rX*fBy&E%*bvJ6bg<cdMq+$buXMq(l0_C{iT>OO)5cWNah%i)Fwl0Jn&<#v9clM1WqJ&9?H%uD!Kjq`~Bf~Gf-0Lu-eZVq1$NhVgM2QDOu{D`@W>+yB@Z4yU5bN8YVH_EZJh(*<elhjnt2bG<Z}2Tx_9J66E2Q>7C=O;dmiXFCYdM_~iWQ<Wlkn0KvM)YQ4j|R3{*yrD^YXFTg!;GTC~~$21|*~D;=qzKxh5}Lqp3;|Z=VBmmV7?4AM7b<#G)VS!kDuuQ<-A?+M2-{Ur~5TQWCj(q36RiTx_<*XM;7D?^xKl?%*!sJ4M7p+(OKwOVkDVu(BP;ew*brb5f`pDcH{RgGr^Le}>hk!1?BeQEI6y2YSJV*qfCXVG2$EhW8<~*c)L)0%+;0Vg>sv1d%T@1i+%a5RInylSQDE2e9YAf&<-sd`LxAr7=bX_o?kN*?wPo^O`TBa}CG_qsoQ-8ku3Tc`LRqOb_$+Al&)vAq{a&bXBUzW+lZL3j#EfOU;(|0*H~&Zn+}EuwM-&8IG&s66pd*R~6&{XA!<*C#vSg=Ve65!NMSsPg~x$UFD~M5M>?TSMpyUdad(XUW1p+46F=<?r7jxYh`DEo{noj*D{iQ5YuaC!g&fNV9Iqd5n5AuBiu?)1UY10v;`xHHp6M*kpB@x#Zh#M;7#i?CW9`pPN|oq$e}<e%2Hrf0@ZuH4Tdl(ZSL(xqX{Q$4+Tyt6rD3|J>E)DBE#$xBKQfqWTg!CN<P2a*(-*uqNMp?fpfgP*AqsFPmfX8U4YQT5<a*SsCc-8njSW(uwVWW{M+HMzr>4#yshgsg*~!}3g5@&Hr{GY`lL*RUtJEsN>b4S-z@rIP-D8D;kw~|Q^*Xb39$&(3$cN$#`*~4F@)-J#Eu+-MM#xGa5QHcpeo7a#Ng>z^pg54y`D|TnxT%REA!-J<o(b~x{Yau_HN@irJwc$R{`7+hsZxRzuCIZE11r75&MOSIY;221k=bG1xCh6D&T$M2Vq9;sTcVBs%lkJ5lEr-jR(@s<ZFxmSq3~n(&~C9yT>H4dlNHy#68WVP0<hcV2~sGKTpXSDnXJ}k?Mq7@SoB*&5P3JAA?mQtjKzgDFNXOKYBVxDTe2uk+W66djEk!Jw2`SY<OnlM2dscRN)4y1KVy}ds|Fl8l*M?6^U#GLiqmx?n3hzLXAT-WeuT~BMza_fe5YenT=3@Khz5379ezU-2Q{)(+I7v8XAM~+Urqeh{`I(ip>1);jAYf*Q%s_PK}~%6ywD5Bg!u%2-ZXeRyKtBf`5^&gA-2vw0ux@)-z>@wzXopMlQn(L{*wALsiV^bi;3-w0=&k8W7>5|7RR`hh%x$fY7OTCtK6t`_w<l#L%%s`a~Ib6HFvxtWAmrKxjtb!a79eR<c0}yq(%@dJLd{2B^D}@!dJY;Rz!>=E4npv45^;tjGc?<7g;AAZtc#01N;OU;-f$RX75GkejbSd_?<m)6mfFjiEntmJw3RP9xhqa@UBy{P)eu?oB%*e^Zha9JikU27usTi~@fGcmfY99Iz!g=A7|48dwJ<kKz_449KwIXOz$frc|2=zHB8?U220CVL2NtC@KX&?ZQQYs=x(?a;WHNEG}S3E=*`DFcX=JgMdyaG~<NEDJifaWdbSh`zH=gDBnLo+0Y-(_#_eug(2QUI%j;C50g%!*DTtJPQ(_tL9?i;)m9hF1O}uHSu}WcE*7p-8jWTG0~Q|(Pqipc1TQ;w>yRAG7C7^O1p=|~RyFDeHfYdb)-i#!&3HL#nFf(nEx5;`Nb-sFFwex;{-du+O{HOE{~bn2`@P1N#s_7lH^@GJ@b`1l3f@pRy%~H^HT5Iospu$WTG6bouSi9r0x60zQD~P&ZH>w7@@AE~Dn*9M(6mg;RD5xX)uq;=wNg<P3(Sz5%BatYsK`A?g~~&*yHP#)eX*!kAfu@$z}qeL#y~N{@j2OilC;5p_|yf)-?ZW3>|&obxhO6w?+i4_$5ln+41?m=aQ!)BpKS4gy7`0JcnzA~zX{`?wrct~RTL6G$=6<VmBn^#Q#&#E#dNV^1XXGS#hQ@7zz8@i#{y@TmmLL)0$Y46ESOa-Fw}){KF{N0m~+pc_H5HvXm-&>!+fG@mBAQupw5WMh#I2;M%18+VX(t!9*ImQv;5_3u$#XYW4GxHA%!pHd<Zh1&PtY4Ht5=m&)@tt-)}y>U+fGKuOq|a3g^iQNJ9mL_<&AO;0U34U`ap6rY=5yKD!&_G%ChnfFp7t)`*tZqyY!c@1c9ebF-~jGd-{Q$?!H@s`$`oDh5M3U+i_6@T^W1omVe5y_tedNsq&RGES)-*uS?=Ec(P`_oEYreBJUL-T~wei^29UENob7aI^4U>k5$qZP6B+PsE$eX5-oe%<%wYL83L%q4;oy3Eov{b~~gI0!374Adpl6(vY^&NSVtz-ri1S2s)N3fjRXr+XUZY6kF+B^;D4O-f&h&d*e}yNt&&Zt+=i`TM-Dn;!4_7x8C4442ywR^In9-@_d+AXM)X}zib#4qaBE1%vI=2RF|zGpH7uJQ3(EQ-jJi`t$Dp$R|p6OY|98&jcPTJkUEaNnR4XsW;i*-z((EJ;5zMcI2=1L5W2Fi)IO6Fi(MmIx2qLt;M4~bDha1Ut5rEz3#5TWl@{PIYp{bcQh;KBuGM9kDYe6nDT+m`Av*}G)T86wWh%NTeNt@BO2wKB7czV@Xe?9;rW#lbqHVS_ac6Q`;jt8$_C|bc61LqZIVVQBW@gOsMAgql!+fF`H^msr7g*J6@0wPHD~{GAHuZwrM%rnu>)9YKQdJEWt}2B!6*sx4UTnp2+NN$Qy_fE8wNt53GdrRv#2n|Oiz-!`_af90PlW*k=i(Y-xo}lo#ci=f84Bn?u(ZWhwJq$pcEzp=bzd&r&Ee`KoJ4KOArO*W-DnrqW^$Ldi8d<~IXJ`)%7kTrRn^Z#h(lGQX6kZKMH{tM&>?Kv6Lz#Dl~-L=+xl!U5(m(!tsAYXwIZPbI(*qE*U`T@&qW^n8@fm6)>F3jT1d)@&jx-@_VnnW*XUEq3y#mCk{n=I#?ipoG|>j9dLS-Dk&|4sG(yQgVQ9h^rTcI8p6|s;=Yu|9ZJ6CqyV&m@nOVcr=8Uw(_rU!<_};w+4$(Rs9f`x?M5*%LIY;A*4u0?^gy{DqK5?hb@zh`bd<VOXlu{x)8E#6^D?BFu_Do`w{6oLV5EN$tLuW!{H{z=78!_ERx@$4t$LvyI=Pj}%*yc``Oy5E|p+?lY8i`mFrfZ7hx+{w;$UpVpD1}-6ydU4@3EKk$W2;D9m)C^4&_ON+VK;=j)es2RsZzJ8)#19~A`*7aqKL=V306NGn}2#SI~Q?aSA-*|Nb0oXkB5RQOEt0^5kXOpr4~Q9ejwCEWTN7cU`qoDDE%LdvQ3`FS+;m_>iQbhoyi|V4d>lWRqx7Tdu&EVv=(nV&uQ1pcs^`aB&q|3T5-&7i-JZJ^D%X%kT}V|LH?>HLJ|b9;DQSH0tWyLfFuB=)JiME?oy1gUC-X|Q7u)aJh(?B5g?eO2yw5{VwlZ{Xf6V~ITQiX@KlsqBMYT+)u;~*zpNc;qC6f~B}`n@jR+F{6jQ*sU?O(_N6VHA-h8V1v21GHFi-|)=fnaV3vVjML=7bBMxtt1(;7(BU1w{><*FvWSIj=vy+dG&tk;q9P_wybaq53-23ZP~0xd|V(|Lbq7V5$)UTM$x6#9GK{@>BPudlT_k>S30T83d!BHIOd)hE|LmN`cw8Et@#w9-sI|2dyiXRyC}dW%m@3FCGJb=M6LbpIYh2c6TOQG(w4y*Ib>_g8Disv8-Oc0)3v>~8rUoDH9wajo?+d8ki@VxC7vMg;mhJ3cDp6XOKia{K;h>fM3S$VaMdLO#@o?f1gzL%E+ooN<@UqqoSkP1|(AVM8WJ^~4`P@3EA7?4HB^q+uFPhds76v6h<W!o{P3t_o|7KOHcv&_<I!9EyuZf>7GDh6?G@sRig8U{PE81Oap$0q{E9^>p#Eo30n206qpkDJkMAB*GyxRWq6G@N-Wj0<~OStMRO>u7TWIqSho-sXDeW@c=t|b1mKPd5kuCC;D)m-F){a=G9`+Y{<Ik;GkOQe3Q5{7emeNhc^TxoAR)yRx8AncbcoZ4g~gK+`kzi3~>Y6u)&>B!llS3dET^fegg3Td7Ha@?Zu~ZxgqyEP;C%=uA6l7MVIaFeO3yvU-RiF#lR|_Klj*+72TqHaY~2YD0O%EXm9&`e}?fX4-|?=I@`znZGTXZ9i2=#ALPR+amhqZ7^!T~eSI<~jQxHm5{Pfz?;kvRx5Hh62r`IH@{oW55(tvR-}LxVO)2-k8QW%}EWU40_DU(C$VoSeH`Dy@Z?1T}x7jQPA)UN->7F+FoSi3Z*<N=`pzJ7{cWeLV8V29=ZcomhlMD6>&GX}1To3np@jQBaZ`A4J!5KP)fQa03U;BN|pid~FQnMsDUf|bE{Tx=a*3WKFdGK!Ra=O^Amsy87=k?aoA1CxAaZVU1l9n$g|L}o(7bBfee$EI^9?+ghCU0tl=tHE?`7qJw?8Z5rp|_7szU1#VsYF624|K+d_~d&SDW;QQB14BYlhU*u6H*6%zu3;tA7-Y|m!-lM-~W^CE-8h+mJl{<@MUuoLVoY{H#(z3$!|IZr;M!|x;s;UuEB58C5(^xIm0%s0|AH#2|T37^k357=(FVJ{rW{`_i&?p7@vK5du)!*IcctEbLyi1vGdu51wIM`AG2)d!W0#T1D~F#)b|KJn*m4=0D~|992_bVi6jz%G)==O(su-6iIWOXgw!}a9#jz_1Pvv~7(gHZ128g>0097iP#>5&!}$CKUwHt9X!o+eAQ$*ZMvFotiO2r;exiAH8VD{2Zjl=P5~(%==-gad;-%5e9uOh%_F>D1gOIXJI|TKli3kY*!#edZ>foFA&v{vDm)gDYy27PYNrmc+OI(l}$41@-z$D$An}ZbOwKibjv;-`@2tJv{NLi`2fOQW{-(g{pj$LacaSI%xjW>{qTw28fp}kMOMHARHLUc(;=WtFHUi1Yqp)hY$%mYrD6u3o5X*D5ZpQ75It{~WIF<0cy0^X~Q8Ys77KNsUQ{eF>-ej3Pg&QCKs2cftX_S}s#85idS>j!Yosfx>_8rj8PJU4tHE>JmpG)Dogys{f*lix_gr7lLA_1*LX$=-vi_8Du(SPC<I7gJpREAZSbt8{cFVZ{MSf19E}<CNzsa4BSO+kiy!Zcx{6gV|a@T`CKhqi_E_VXcIvps>2h;v5>~<!%{l3!)H9axDNX8UP=lSgn)t^_+T4s}%?&Df1J@RoBwjYCHdBUkqkDcm(cMRa%|7a}!JKub~H`E8y+-Y(f0OtUsizaXK+sQ_=5D_gO0TuAk~I9uKYP#o+*xusDF`2JlbA?kWy?w{TZYN%18J14zAhp|j}35-Nmc%A#FUb36}oRqz4%Ffd2ogaDP=y1p%*ZcMxGK*K@X$hTQ?$7}$=4TlgGAg#)I3qT_aP$7oTf<ZWWgo63w3{lNodWK0C#R|<KZNh-uT%5>F2OUGyZEGmD9k}zN97~wC`nCMr*Bf$-%CsF!pI6w*ax+rKN~qOJ>E-=QO5!v8tY5+32bIKHFIM(^tXdKS9#-=+Xfl0DbwU-n8FsnSG1)bylDw}p?<E}NBX_yQ^p(5o+!3}%a}2L{vjTGV>TUIMXS&l?E>XP}w-@H7j!fA97&9WkD`{VS`k_diwED#h%V2X6Z8wOafnID^B*$g~kN_Mod#QAqFOZMgfC6$?jq4o*bE7bH4c39n^-##?G?P1K0>WXC0n-Mhs-ik=1}M}C%2WlD)7NH^oneepI~!MYA4vq|499>UXzmKrEy;mEc<&Umq{FJD3%N0Eb^0iRxZLmxVUS3*d=s<0J%_w3h+!tD>RWGVP!`EEFwuOh@S}t*54nxB6&-QELj!^voU+UlQYI9K2^a6Z=+`s}&fy(8mn{8frnTkG$Vz&fLmeknEjoQGfp<i71w~!EolNVH5;YGrXU<2<r}=tqn(tI65C@VRC_e{J+6K<sn#2W#rhecvGznC!P#Z%75MilGf&*PBo87lThrg@8_7T6J(^7#)Qzw^qh1TEYkv2)4?!{oOhu}A{NjrSdEhba%Y)Jd|_2N=qIAjWsimsWGTlOUpB=@!#l&up-@Jz+`5w^qs^*}7J+sve<H<Pr|E*3PJS=81_z+@j{BiV+MXGoP?$jbcsm)aaKeEDL7jO#I~k4D*Js8ZKeDx?1UN(d-0QxKE1h?VZlZ20pFGd$G~qE%oh$u!CFJI#LBM!Bgz1`y*f!Jv0JYO>{%aUWF}?2`=>#w)h%^pE)|CZE|wVF97C=l=nnaWc(yuBmWw?L%O4U1zKoq5*xX!x{Sj3<y{!G#Mk=K4r3fCywq`d^^>fg3zT+%vvxUs}|_$*p$)CGz4V3weendlLp)P6JZ#CynYW|Md8V7RZX?DRn`~T@43k2{3iHBeoOCOljT(Z+!oKt!j7=&v1fl7$AyJG!+JC%g>10H{gVm?)Be2`K$M8Salyh10HKeQ$ZNR-9J<9?2a}eRJ<dx(q+~ggNqjAO;wl9{X_-CZ;L)V6Fs0hinh{znkdJ>pb%t@v>ol@3^e*FTyscbmkDYLwRfQY39sHk!IC);his){Cdh%jo(9*^```#;#>^z}o7L=D#lS}Q#wXFn^&k<*ne7ZfJoBlD9TNP8k2TmjMpt@+Mzx~LHomQx=c=6_>RiO(~mbVZg?KxVi`H+>P(Hu2346GUu>5$GpEw6bToCjiyH-yS;K{N$SvDaiR2nBQ9X4NlN0#ktJU9jo8o<i7#>%)Dp1Yab)!huEGPs|9(^9ui#snjnG4&(?{va~Vh%qbRD)v;B)&yy-qrfFLk&-I;ZsDL8MaG%`Cs%?8VGLV3!6~Z~qnJ=Z4gAhH4Vm{KB@JCA@UfBK1k*p%qU`Lae^yj{F8?QG`(HQNWUHt`*PHiN5DHz=0o_F8^_SKkNiMa4>t#It#h1|2%DE6=NB@5gLiN`y(l(%s_TX$NgczRn|L1AJ$MKkBa3u(w@0p)qcF>nYKN=Q|JeVvwUfTAG*Ybt|V)!ALih4(B;G2(p%t(17r^na7#u#nvetNX64HrmbAQE@$}h*oB=lH{yfl=(6H{>?#>UZ>t9|NIz4W;g%yG3piT=2zZ?LO0kD*h<AZQWovWHxgUHaSw@Q2ZD9~&!>~+NC0b~I~3)64b_5I+wrYl4jLUXLis|q2~8QNFK>=k@rf-VB6s9Q+gW_*yjG~xNM<=jM+W)Pwi)R?kpa{;VWvN=L2%WClpI;Za+s&>hlqbTxbT3GNSITOloV4;7JIeu@MK(uunR3oD+$>Yyf;a328v{JaRT1nFiR(%05ybgA#~16`VZs8pRi%9=XV7>mbdZp*n~Y=f&Qb1*E{sV4#$V1NCHGmcC1Bg`LL-Qt&_NkK?Dy}odSO;d&Cq_WK8Ukm2FATJg?4gk}~XwT||w?y$@T*RSFqba{d+>j2e4r%jg)YNVj8|3&PrEul;1z-i}$DL>_A~;EDs6`10iQN;bZ%&tVQt7H<%wnS#>96YnO?7iUOF<ROqvq@2au`a-_T+ndvz5U-jXVQa6$`_nHvQ+!P01H+iuX25qpjsfL7VF>+6@NFMzfa?a%wTXXdqI7DHJuq_{ndaz&3A>jExrEGkOjz4cUJk~s6nru|fsKhZu9d6XgI)!ng>?B=!W_w$wPQ%ybKX7cEKRgD8*t)7O%VcNyR!B-usv=@3N6D2DltZ}C*ei&--h_2kq3isA2V-QknnL!&!f<t=i5`Va%f*5b65FCViX$?Nffwq@BupCAm^eNDUOi;89tjxS`2ia^eK$WJj=IOHK_M<yR4@c+CsLSY+lpLbxr>)84_T47Ry5;2d80#G7tPFiphf{yP`f)Ba-gd{kHSQ#k`*VK_<^wqa93$0WMQrz5VeffMq352%Z-Hleubt>VGxiEah8vyWGC92C8>0NaaB43?o!TQ174DrtCJ4Dog2E<;#x_X%|NVFD{tiDp{c>qO#<8Nl8C&k!}8PEMDP)#EMYF(xQv=KZdp(@KpnBWQpT~Y0nH17NC2IP)-Ht?z3xXmH2|YHrQ&psb4P8EqwB`O8@O#wg@zypa@vQ+DO#m5<M?Yof&q84r#5)_7y{N0wXPX*;GAo&sjsRfOrqi?=-VPZCI}BICx!`P2%@MaK;|mybN_w2Wu(<;u<%B?^Nm-qfo(w)M6c>h0_Ql0vF7zBEyk8D<A@!9l^`MA{a`rNYDK?+!eaZ|Gzkh=ofvnMAShT2{Uh0u3S8HO;1q(J0_z<qE1dKnPO5}4<C3p5^iMqnvuEotgKEys!gX4`X!?Azk}Xr1C$x}EB<##qE&QAqPHUTX+arnQv@gqPP|+kf-&PwAuw=_0jDB@_d?rd49saH<Fnkc275)^_y(v5F4Q5Ii|51~Rs1tUIMxD>FNxFr;-IgFV-a>wO`rzx!!}Vx5nhga8(4yw6EF=+_x88cJKjq6F#$*I9o*z+-L9J=NasxU2C@FZK)QA8g{mrj;Hwz?+Uk#@PN?zbtB*iJc*V>&AgYkMt9&)W$`os&bM60q?7K~X#3RYkVE!}d6=W#}$1#k9l#$+ML1%)Y9MpnI)4XiX!!3nJ?sR4G=T&u%bVRT8ERkQ}b)NCY#|T+Zh$Y6nHNNt)QbP$>B9BhbEH9<>yDC5cz}Ehz^Vb(9WODS^Xz76La(g_*)l?R~;-bn{0GC5@b9N=U=JsGml~jDiaXy{kOTa>A?5(+gYPJX5S8t_LZE6?5#u3`MTkvi6>-tY|P=stb+D=T}dqGpQpW~Q%$hkEzKC2b^1kN~l76`X_2$vj*u-dX9TSR^ux!Q#Fju@C)+D6<fJ?roQkim}ypv%ah^`A*-i_>HbjreL+9{E47!p?C8$1Napz&uacGX_yZbRu^}Shaz(f5Fb_0!=kY;b5J!+pEcT)eGD{l~2FcklJcZ)}bWDQ0jLbX!Q^Pd9&dLnHNOlUm=SwtB^hjdI+cTQ{A*gq-;PuKZAkggJXM1YE?QKT$KoIZ|9yuv9P5zw(03arv&;cnsxbYn6d@&|MlH{qv&g&AdqY(5+*0*Te3j1%{fP>QTwC_cGP@4oP8hpr02}c$p(~{=Pg;atrO3@KAvB*pYBh1bo?cYGvyB%^G<WJlrKkw0OWd(knR9DYv-f0vw$aaZPgJqoRt|$y3t)II^aVEF7nPD0@Sm|u5$pe9>6Tp=*KL0wS6@zAbtNKEj1UxcTVuRyNPmynU6Cl;PnAUh0L+eLCha8@urf#rxFw|A|x_cSX--gLlyk?Nxj@F*ClK4<_YNBJDrKF?*ZwJ@l?QiOP)N|z%(QSNTe_;*5V==^Q`*kNC`5B46O9n5#KoY2~eqvNe*FHVZW6O#NggIlJFQ;K~J-!5WxgG$)r|-HAtC92a<5>0y;ihZ~q7XUYPVOOg_pc!N;RBeeGXLO3P;OZYWn~2l>%6JP#6(@fRl!oTdg5Cq;ZLA_jw3xvhj2s%{Z0L>l0_nHlx(4+ze$;%mjJtTM%daT{p(q-VjPNR=d=Zgm&46_te?#E1#86Opw<DLREV(wr}WBT6N`!U2@A@`tV7f=c`ibB63PZD@yB5im1W?2tzzaR*uei_|5k>w~eTefI{^T1uMrp~W!fSVLH%*!*lA3?fdbLHOG&q;`yfE3#x?6!WCYVpc^ILCV+6`NOvJn1&o`&L>~WknM*n1u0=-Z1RI``1Ss8d$bA~Q{0ZgYB>3jH%9F$Df%<^*O!%K7F|n&EQLHFBZNXb_ZS+sffaU@>oE~xr^9oL?2-0@76>0#!IyaZ;pwwWa6l`IV<U~TM?#J`-}W!Gq^OAPkgyk`1zI#yXkYB!wfwr0FLnd^1%<@2rZ_;2*c%^L_Qu|>wO!fS@&4MfrjU7CbceaRrBJ#1><xYSZT!c7s?6(IF)h3bY$h8(HY=m*NK1?wDX|!^OyFO}j^U&eZ}Q$K45QmT8+)6_gx?4JiuFC4g}OTae-mKHmjI@~MoHEzL3}Em%guMBSoQS00KI_>*oo@#Xmx#ELI44-W+gY9KPE69DxN$nEEQe&1Gi6ySHIiJ3HIEhS44XY&x8?3ODN*+W!S0<Ig;!|*u%qAG<fX{+mzJ_7s}q(+_+wTSW$|CIi*i4F+`k&{OuZ=TIAns3Lh3n0$SqC{uZ0SH^o=eLzHA<Fr#<jxk2zjNo^T@8OC{q42$-QU=>7Gvcdu62}Mu~t`+@#L(9nR%g%W)58}<XR2;s`pn>4vD=iowOftd71?E8#qYC3Y+A#unD};)*p|-5NZFO?nnDDmIoHp{*M1I==;$5==&J^#|p}-d@FU${&nDVW(JQRU|D?ws3*zd_b?Xx^DK{%sJWa`kN^32*y!p^k1wJWpu0pZ?FWh(s$r}E(4-*dVaHIZMin>L_d{QV)9ab7l|+;L(Bhy!2}s%fXW=}aS#ftNKs;8Vj94e>vlBsN#%>|W*27ne?tEbnX7%#xW7Y+^gJENF9&h4Dt`HOR1@lp_iwG4jrNz7V6plQ{06>BpCe10zEe_^~~Oj*&;=;PQ~PTH-p{ha{`>UA?|__r|kiiMZYLr5$BQ`(CIi6^q=7WY7`XYp^9!XmLqJ3(v({2#%gQH{MoN$7AcY6!5Sr;ym8OF?rzM14DHaD$%b^z4J`t6OtH`7%$5}l6ycCa9)ZH(zQ!n)rDh#xDcM#&b9@4#RsKkhR#4)MGJ;Bf{$AkJ(SK-SO&38k6x@CBs$@mN?vZ+)zq=c2#1jJcECD3a8O(2Jb}abzx?i~MYfLUKs9eY&<R6pK{ETVVXRCCzo4;rr`Q{Ey$Q@d?@t%2+({tluLL4exaN>j+SVPHe-Q(Pk*dOBF|9(EL;(ju#NEk*KJYL!(g;|bd@66wy%=D+q0t<EX6HTB?vg@`R)Gn$?59a00=Q&iDg?g_*KY~lc!O#V0!uNKG)mS8o*_tBCAo@xP*nk!ql&)J?u4vE6q!4(%32iEBMDxAI;9M_zu_U&3_b|##5B|&CIO8ePihrGld3O(I5^ZlDuUcXqH~n7uO*Ht_<|T5V7tmgwEbiQty3#Qyk=g3mo#okI3FufD|W#Sp2sf^M^yXR5~%VU8KNA}!P-)Q+YXEA`$2OH>$}%{Z=F&i|BsS%95nGr8hFVtM;73bUZx`~xzJupDq&dN)gzq{P*p!45S_#G*D(;6a-*ZJ(%e~A-}R>~j6Z&Fy4(_G+XM|iP)Ya`%KSi0AAmjZ6dEH#7hYGhhVc-jM&Qvoq=Gm1OWr|6D(rh0-aJoU44$S^>CDJ^{=O$siP|OhNq*T)WVk8w@E?(X<1DR7<obS(S7f1z_YB&bz`lK2?K|KwvFHPgt{u9U*R(LUdwOUbT9^9tw?4~J-3*MF319-0<rZNr_Bdl-IjB+Iv<2RZy5q+;;@yQN>5A#)7gX?(;aEIG=^{Rp+1(ky?iK9~Ec{LiHTXHIR$TO^OrjaM96!D@pRwTpc+KWAWkj<42&!^-D5NDe+^67XQAH>Zb`_i4;jF}UNAEe4sA`dqrN&M;e*{f+7&eo~iO6cWCF-A;ox@u5;N_n=*(Z98?_voot^(ce;=9yV5aDFB_mk}BgnUizyU^QXBBZvD1Sxty8lSn{m9pEF%L>v(;+XFth{gQk&J}xU6szPZm&qHNVrT|kHF02ksvE^yqT-cO0o~YeLpDe5pD4GV=WT|pR-ibNr(7h!7A4h=1Fpo`?K7jpaNmX8R{}W;Hlh7myWTflW@j_$I1k75!*|vJCjnX=CP2$HYg;Mt>F?QZchrkIVyYH-K@yS&RHn57<BPgB@6MZW5i6aD+W9L|Mbk_^1fRBcJ+yh3!6JrCaa{&C%Bzc=F!9!c2+|-|W{eH2`#R)|1DW!{OKl=A?%eaVu5A#>-G&UNIej6GpVk5j{-T9nL!F0Ze=7NfCyo!d)(L(PG%*Lk1Ut;E_M9X70cTftVh1gF2re4vPy!q|Vmgy?aoSPs{82e8@mJH)`v*P6nW7Jf=m*iS6`&cL{Ud&J6z@n-=N|{0W0;f;5OL;lfz0x87s^QR5H&UT-Rkq3I-Ms<DORSs$pm#Xl*Y6CGLi=QE&UU@lG}>}2LsL%3bcE&B0CwAIOHIyJn4u8-ZBFT13oKg*l|f1_gBn$un~IbTerwcl?0_&b}HYBHDk6!aw?(-|79m=lvq|i0L914gJ(jxP`FzcTqVH`wx<O>c|rUGguCRm_db>Er5WP-+6A_z^HQEoM*zGkP59~$0ZsY>9TXgfw!&1%C1cb%<yD*#=g&!^Lgiua#6+{3Q&rHlVUMk)4_2JMXqFY@{)zVReRoPo?I1GMH=9uUvrP03bK><G<ReF6FcVXPi)FJjMZ9NjTiZ(&g?kSTM~w}izgYeaH-S#I(@u<Kj9Q|cOJuY;C#Vad^EQ-L{J{GGn5QX1yaInK9^w#!)eV=w#*v3{RGBPMaH*Zhtebhphyz6yn_%k4+dRxK;s_U7WBHDwuvDvRg!*wEIy=^kg&{&F#KyKeRokj(BuNn%pNsZ06e7<BmXN^Bim1W$XNqrv+nVbMI8IgPsj_tiORzZtvY8Nb-#+;pjcD913{}H`Sc2b%x#jm*0EG6kO^GhaO_jX?{(a|GGafht_kMl|QEZLnnNYzrx}LHAka;LjRJkYFaNlYin-2{dw}N_f!z%BIRHO_4!Wm>T-#AN)*sE&9b<LRu1g;-_qpo~)TBHqBNk$#ps5Ru@B#ii{kROu%rCdb{SF(O=WA4LFM`~8E2w^?4YO~|tYW+(IN0~%ts&T#VEbBYEcA&Lm@7^?(x#NvnwY*s(0QnAIVyP2;xdaE*Cwqf1MCna&xeYqvor*hxyk@>0_ROIJnoksSz*cy%@ZcuvAV53L!~tT4KFK)6kzgR1%R6X^g6@`-Iy$|kaQauh&%Z}D)-!H!o?`zDiRL&r?5)T<VtCaKyILksec)#;dO+MzBc;(KI()qV6G3x;LTAc}9LxNK<`CVaDq1U2RJ=st9+-p{;Y`x@M~t?=vKWtpf)1BA`{}ck)?_nDUFp>eQE0+xdXF1I7jM7N7T5PPd%%67U2r5}ih*`tTzc06a{Z?nOPgTSsQdzLH;2v#xehF0wFfM{ApW7z9?T<nF1DkUy2`<Q#$L}bs(|a!zD_lb2Jj}Y@mjkH3ALPk!PB~Iqm^BEEmv44bjR}W$xEVH><M(0($s%=k_n*T&aXmNzHK~ExCg9C42*M-cz>uhNyc0`hBisQz3)(cpuI7Csnlt7{cJV9j3RpCk>IDHdd%(q0d&@|^gFbxkwefp99_<Vl0Z)?Tb^>2H?VOg1+r9S&8INOoERtMF3Wc`#%F4P8E(zd@wQ4N>DfWlOBYaaY*3l1mC0{a=t;5~1!ZuX!f$Z6$^np(-J4<7e)RuXFyww}tj<#xXaI^;13m#H?=~hs^lR4*TdQdB4gT^7h3m@$e1V}4W8zF2_#RU%gKph8^jj{9Ew^In>2gqFvSqmf#mX5v5e&#_!dJx=jj@QAS_$Cs<)p>oH4JWKBVOrE;2K{7)Js8Q&l$ZB<N3(!Y#I%6USv!hekhFP75vL?G4uDc`Y%Lz(1ZC0RG-T%QKzjoJ2*kTI_ftxHwsbhn<$l~8tZ74adPf=1`R^{@d_ne>R9NTx%%7sJuq8L>CKMRqqE<?8j+L!kr?AU7!Va+RV^n&`x6OznuX30MZy*?S$tP$@hme>ZX6JJI}9AmBnmE;2nkH;8@3i2A@<-w3vAy8QN8HBI-WSD?=j2j!3Ai;>kGmAO%?%(7{}7$$ZyIN!~Oo7;(g#Hj>AoLK)9T7#4iuGj0*nkK3Usa&9EHr$(b!1S)GzVEgEf=@NHSKne~2hb5_IdAroUxBRNV!VBE!0M#re4QB&MZ<WFL5O|Y|xFcG-gLrH+aE8Bn(ox<^1C?ZQ?6l$#H!%4u~A=+4wECuU)=2w1UPsmTx8*nf8p_?zvFO+tkWieBV2H{had}$=)vFHf(9Yq4(SLYi3H+qTvD`(Hp;gC}qiz4*lLGzk8<R)TZdTp*SJ~SKjIVqb-#C3P|hig)1mITtXwp9x?m6K}flV;S5;xAkrr8>xP@uxuqcV-U2`wzau*Q4yMqR2uBt&@{`w3J|dMh$SkXXN90E%k5WrP@jhuBVWl^)>CW0c%uk?z20EF3XL?pD^o^4f0>4B5nl^7&zfqSB?RkMc>8OcJ-C-XH(m*!@gVoF2;k@V3)7Jr#KXEZ2sG#_`4eUM6sHcQU44eaTR&BB*6<RLdEMElB{_PU1YW@!h~-YbbMH8>oh{8ks;9Y7hn2y{LqpBgu)BheaIrg-5;bRxH`c<8bP>Bm+_miE#oC-@T-QB_j{WkFOp}Q<`9zTL&u)F<58~21NlfItN}#*%HZ~HOz}l!GXFA2(l%a5UDUx!{+yObry%aMZ0V_h(D5bW^__rbe<7x$MMPapN~<X8Tg;T!ixgFHG_gZFs7F|9|9#vp=!0X`ds=!-G$co_=npv*N4E%s1Tms~L)e3NKuCX4(MP3-zaX5Oqt>VMg7C#H9-$zAT*j4Vp;Ha=eR0qOv?Sf8@sm^lBfZC5SeO-1S3bfJE2N7GfBcGu#|XNy=_=sT<#N6Hnwgda^K7c1U$P+#XcZi{5IJ*RK%UE_5+c&g%SpnmJ1^CXnZd+zegMBcJchXyc#(CkFL6gsq>)<9`MlB;0=4j<ha?gw7&dwVbzp@VZnEiZF0Hg_6XZIHgPI}%`zAvx*uw&pys_ELSjTSF3Cow{$BT4Hm-3>Gm*aG;FIO95T*>um77jQKf+K7yzQeG0fdGf+LIn+6%heuMWj~vmSldRaC;TsY1F4&r0er@K7$~7g|BS{O8HWt=w<fN|zkYEmx?KN}y#%&E;Nh70eYJKb!74Y{c&jQ|lxb}NRV*?Gx7Kz6Vzkizph*0PY$x!bU&qNj@Tm^)*kE0~73%5eYu9e9E)T&6&#~q=EVI`U{%tl8>{GmywY6d@w2gAtOl!cww(+$505U8&R^XG?adLi`<Ho2R@iXs(NzbnYyi~;LlhZ21SP_HH5vjL$J4_!cTLa<6UW%tM?Mocn&gl4etxbH1(aQOhqoMQ8xc3Fn=WX%hk6F$P3ru@q>=1oBObgZy7nSh8#K8{yux_Ed7cE$+m(&$u7fK+n(T5LwWBB`7?Pl|TKd6`6uVq^1K_=y_+OUwr#Wg9x!`$EVic3$SD`FjDd3Orm+gK_AWh{t-#d9vCX4&sW=h90FYr$Euf?WKjQ|55M4ZqpV+i-R}`)0XahiCJ%&!&5QbkFs)Wr&<>%+uOZh8wPJ67}F}zuz~y_V6(Q{sv;ju}Q2ngJsW!deGyt+X^UDZbRMN;~5gy;opj_pFi(L>=sGdkV`@t2RSgY4V7+q&jJooSx|=iNqOF3HIaf^drP$Bw*=}BT+_Zp$*kxNVF@LnQw31eB{t*To7M$oddZ;#7olh0VyB9EjBwaoP_;IQT}6EnWcoo7tnr>LW-1iM+w5}zri>OM@>EQp8*Cs6FvD#LNQ;-7N3Hh=lJzqeSQ}@cR-u$>EaA$l4ntw8SZdRYfa%NMZO~0F#o*6Q^&TXX#%NFvp|$Y<gQ4i*SfWt#*jHt$XS<H#rZJm~hixbE^cW$5V<(}4?Hw%Y5V1qcIsN&f*4Y6))7C|Fg&ae5>I`+dDSwZoyg^i$Ei#0tQc??W(+1IJZ64fk`N?g+Jx9EMAh!_03`$CuKj+&1v<u#ceNs+(u#pW?U;ulXtkh0e!r=O-9uXmBDHv=N-YcmwLKhZs2AxP8M>w$55g(qRI2XaCZuq+ljQ35h`ySDv(>%*BuJytJfV%$pp4F9F?6X2#fm?G$-?zi1GO%OE^@~jj;%}~5PJLt^@Cj0-YaxDZvy^kCKB9<uq1*DZIQ9^g>e*kCQR5x0xmgypFz}eAD85(#yacsz*&vGw{glR^+{!2<)OT6{zk40}&~Wh`-*icr6>!=Jy*Y>Y8OVijN&5wIR5cW>N_Y&N{&XP*?sg#P28%kO$!3A2tMd8!Afhhinf`}I>ZbYiLfAQbBA-5TNzg=j{e27n7nNlA)o3v-b?jiFVSD3PkD|Xxn?((xJ0QFNM3?f~Y_e8*4dUhJ@iVb0268w+=QzTOuoCe(P$q=W;ky@Qn!0RSs49_6%%(huS*JQN;zmb}XDJs+%8I9ZZT6$U;aZNiH;fm1E<p>E$nx~A6^^S=0vnXb;!pJyU#4eV2rn=_Y=xjZ=6C9Ftcs$)D4Yrv5>njDmoTOCOBpBGo}ij~3L3Xqi|GtCMoD(TLo_T3g2yUN9*i8#UX`m&Y8r_eMwSGFAG(kP9#O2J{OU{a)P0jIaB^S>$A#R;0?r0g3q`2A6OAx00O6`b8(rP$JWvRLqL_<&V(5_i!r#2EV3`|M>F>aU0ucWGNaEbJ8>w)sQIN(RF0WQo1#Qx&W2G_b)XD>&@5mF)H5(SE5-!yH%dqDL5PN7Z=Bao)X7@Hd0I)=^4}Yeudv)Evk9n2d2u23={XjWx3U_(4dXh4}U#(G5VJn77@myvfCQqmk&cn{Z7IOtu5qeo01A&VUT=(s8!Np)GrzeGE(91%s$#LW|dLDt(PP-f54*S;^#rB&TE<I@l7{8e#TLIvC8`s=O0yAwI`t`yxDv&J!vbWu$MM=Eu>d^#gFJRHEsHG5=CJZ>wah%Ho)FKmuum1nK9O4r5(4(iRkO36AGI}WX=q=1q%h+HzP1`LE!;p6l<L7})t!@6qLeDtr+&dt2hDLf5stDsZnP!h8P5sgS(w<8IYy{t$I^M>wUn{U3upb!e9(>H)NgTl9%e{Y&a31;ThR!u{2BMHts=Zp)eW`mHJa|Of9-nNcHw-3aJH@i-Wdc<%SM#Sl?V`Mr&~UqquI|;9>e6c%CD`o_uumHgYpI=R3q8P>>@|N9zs9fA6h?~DKFc)5E*biGO~SJJEUBUqdR^2m$-Au}NqqD_E_b~80xsC<2GkeJjP~f{^V;tP;EZJ(YUADeWx+Z_&SB!J+6m(kYB~sIfEd<wL6}0F`T@A3C3PZrE*iP`Xr9?5F0bf^1<(WA<_FM#@e!ft93ZD2<pSge6)Lx&p*>diQO>C+D+Z)Kae0`*qs!5@XH!d)0wQJx1LgKHAWEbAB8}r_jiipBLAYrR*xP!+xn|KL`rrVYFdHFVhnV~Rey|NCP=bubM!>?;rfYU)kJ0ZaC`#EzSEaKQ6A>CpP1N+V5-|oMhMloplTk>FE84Yz;<K&2A*BNt@hAm|>%B(wEcwHiRpf`MZD8D+Nw!+3JaK5C8Xzn~W03ly#L*0WZaXHwBfh;Lziyb=a6k4?|CF+1Vh){c7<eN&qX3c!$=83H2!E4oZB6?b1QE%BYu5#=-vG%VQOWB7<qClmMMz`n?Lc9bxc7AU-4lY=!{3yC99gOF{&77gCq+gaiNC6E?925u*x6%dVces;P{LMX!_-Y(l)2%_B8-y>P@gnf1WpIRc|NBm2_R-nYt1GCtSO;A2U7Jf9{%MHWORU>zXo({ia>dc+BoAvN-}gwQq34$0A;V=Wqikcr!`J98e+dXwy2fv12NMTHM@fM8!l`v3}qfiF~i;Ok6Sh$3}fw!(klQ`pf2(Q@c8200Ti|><5p`EH8XHruJT;;3P6xXU%xYvR>`BKX3G=I+#5N;D&q_t0lbp@39UZFR3;?YfQ5@~<COcuJ;r>Elb5zS#|~TKNFtX_|0T!yy}~_3`l2DSo+$6PsLilo{qVWi9**xN^XO&#*+IDS(&e9+3`F(AY~gqfXdaLl_52tA<)%31NjTuh$~YlElSe#N@3~Kan7NB?_eK`1_K9%fU>2V<&`b!jhqt;QSHTm85Z9*Rh72Xv1W_+V(v<y%5xm=wwRt+!iEJ~<a&7~64`^_PEY?zSQqUBtVb{?OswFG`lj1m!;i@POmiK9jtBML`0v!7|+~YTZYryMpSxQHsQ{kP{8`pdzkkCW=;Na|R050OpLYlv5drJ+#aZ6cXQj0m@FE!lhuL$=Y@VtulT@j*xdF<D->&4>c4QT>0SgZ-9CR&L?@b?$;H>c~gL0TgDgamPt#b3%3@CKKK{do{WN)3kpTv9K>92vM{uKbM>z9^T=tBOjvF|ryX1;D!-0h>#Ip1~BoGDRvRYio+r)1fcddjNz{A($@-&qdOOhY1Iv9!wGus=prX(xl}eJu+o?F%qmCxlh=){{Cfi=!Q^O>fzT|(=QeqP$?a@lZPhi>K;uC*(GtVu~PF3MWKVcV;6abz8q{&Sz!S;^Jf}>k#S0mX+mFMxj7uyN<hN6n^7Flwqf;+TDCNk0r$ri$OLjSU-r>+%wFyty67!M(oE^216gaeIXkD8c;3R(1Q;Eo^KSNb3<YwK$&QyP@zizP@lYK?clmh>G~m6np6`twqj0m_$#qt0ifo|2a7F|QJ!#jr<`jIGs@Bf@7q5heb?&@C0DK8z$$xwenTx=}v~G#OjYm3yJKKe9Dwk-|D9qpXOxMUZW+Hb*41E)An@<+ONA|vCi<7wED$Mv|e-1^>n_w~+SH?f_AEIDj)hB*Yi`)Vfa0FOj+f1<5Cf>r0>&y5YLuu%<+5n<fTTyr=>g14I^P*ikJXkQ=;cg&P_ZW#Gw<sUf9r|pmlW<3bx1KeQ#OQ59jUCHgmjR5|Y6u1nztslw-0io40_wguzej{P`z>(wj>!|>qL6qH{?BOeOxTJ(^#1cefG8~>4DMym%c23pl|_IsuKFv=jgxRDU#^1DVG<;HzAl<_@guyJuQIg_4kAv|Qx|7_$p#o=E2>v@g_#J;kp0Q>CN!3O`l64cWA<CmtOz$?xW_|KZ{c0AD^tk*<R6CdSOmSdiUvSCL7N6RBP75ROm*=ap%zhmy5=^jkZr~w@&X6Z&S>YZsE=-!vH>5)<P!hPU>U+KRmo4oLDsCtrGbDuhC0DRuGtl@;h&t~+us?t4AvUqk-y>5X0H=2!6?bRq5ZYS$`H2YB%XmLmm?Vf8b^)+`+^@Z^jaH9G)eW!A^#i=7vSwSMSw5Pr;^pArw`o%3<O!x7|~~*jVhJo(wWlzutPJli+33rr>&RCY5~q`4X25lGF?J*AVYN=Y9W*@pbTbXMc_MNU+PQ?00&X_ja1`jJP~ZHkhc9e62O0-_9tSDo<On#m5}|@>ht-JI|@*v7=Cm7rbPiYS2x=c2!d(^EvBpS@#sZRM|5w|o?OTz)4qauP-z&l=!{&YsNJ84)@X?0a!4c0sT$K2E)qP#&x?tAa)|}WH<?&mKa#Z75$QgQUa_R-tqJ;Ep<O-qk{)z<8XsOc^r)(6y`K#;W%&?4YxhG+pkbIO0w&$G5c43jM{>b~WSthdNEpm^8XG9x3$8seJZE@(>~d-2y8lbZWY@p&Z930SB!}|V%SB`y|6D~d@^A<dE7*U@r!t*+5xrsEl+5_am=Y}tQWq0V!;NxbV4c6xZY^b4igmJ33hU2y^(hhfV|xognk5)SVq1kn-@gGoTqXW1FiuI}CS>YPj};rO{;uhDEj_&n_Jd*?6{MnZL;Nm;^e_e=a&d#eTcUo{c6I}M8Ltl6)QDObi-QMQgQx($S+EVMwZB^R#bF(wj?8f+5=oqX-cD_UXN%@!{;n9_gm#!F^3t@?fe?(9Nh88_Z<7$h2R?c_jU9Iaqv|c3u@{G46Y>Q%bmi2F`Cg3{EA3RD%Z%nn{}kllUse8?h|v`K8f+UeFGi1>ySY~ZF*1O|9D<Y-KRxift@!@3+$I*O`Kxtw1e~!m`qha9Cf`;rp-1PEQ4B{n=5b%v;b6*0RfY-?*v=*$r?pWpr;B8DsJgOcl~-)H&?u9bC-#i-)<L=GU?O#wL!Px_<iS#wWC`rmy+UAVVYQ305JfW~P=J{j=RVdH$~8(>KfyYWmov4}q@M+DddJ<toLa67^#bYfdeWQ)?DvX*yfwuUwu)o5KZ-T<!cL1>fWcMzNI=+cmr+P;T?@5zXgniReT~piGIUq|=9ZQU6Hh*~2jo>@#m`XO+)2jFqMabD?N4-yLhqT!n}pGgx<raX@_!Ualx1S2vgY%ID^m7Fa?p{##hYbfOzWRI%Wy_8GV9`0Y?NR#hV%~n)DNwe+^B2xg!>OkLc7WOQXwDe{xin(q?V;qHKKA9R5@%h?CzY%i>U)!VxCP7OrrUe+Tzq)<-2Nm7%kqie?nS;>=BW0$`^Akd<6S&t&k{Z(vLDmZ;i-boe2h61Y0Vk`wz$p=v8>P#q7J{Px<o&uSdD-mX0sy{@FAGwwfb-kH@ALS5G<gm_)1QdCJ7r>w98;B#5TuL20@({cgw`G1way>7!O(n(8tsp@*p+lG$;}HsBj%A#I7(FoeM=^Pk1{O8~e$qsZJ1VN7Ua8&2gojX~^m`u4YyQ=<Bz(Gmpqp@Gh(=0h6{%ez8@Aia^ou3+AYDzaJrt@xMsC$hpAS2fX`hU9!M_h8pN7b#~*GbV?Pte1a{zwHGb=VPc@k=S~ge=4?S0TR>WwBYzijoFaLRYMrb5!~!3(A8k{>&{*V^sc65d9V)JHl9<bW~HZ9wkqHn7?kn81YBT%%sA%3SI?|HsMNH4|4hR!PJf`zkB4b-;m-`QTwr!LJd_m`71$+Bu#fn8{ItiVc6>bsTYZJ(#SObIcHdr}W5~i4pRQ2QsJ+Wxo%A)ALj|tT{;CW2vmmBOoe#8f7$X4j?>L`7_*`i!OszRK3WFQ)Pbr!QEb;;9=*S=V`)etp8^WQGpZ4@)qVuQ6#|MSgrTnp-M%sndT}U0|7G1+z7c_x-*O$n2K$KM-XvuR1(U>Z>`p6?3hE!x%pP65zzF?~oTg>?-76PWZ6lY@Q&fQ~zafD9_Sl<P=+BSoASe)PZ$qQefp;gLe(#smR8wUjlI7n-Rq<WL{GptDnZF6;$<rL@u{Z%(*fM{^U&wCErI2P^-r9oK)l>|f;JsX#4)ChW&WTuM6XzYPI?q1h<;iiQ!M*@S0vxLndjlyzyu0C!tl|g!M;elZ+#_#e8;czA^{w~A3YDVj1-3pv5V!nT>aEfaDM%RLFMaZ}#Qu&`cTz7E-#~^wEy#<((p=bvGhe=IiGDhx64&V`0{E&=BvD=cpq}`$&$n1{hv__OPCZ@z6;>z0RR)73l(F^3A*`N0P+yq1AJ~`Xl2<44<slXA6|5E*?V{0*3CRkwAqF78l!+t>{X!;k!_7IA8xLG@-p`h2a>pbgv#b+>l__hfI#yOsq{5ksT_=<l~X6*tCwHWxBRP%8{^#5EW&;Pm(^0C|}%TPi#<YvS~3tWqdO8`k=4YXiw+(=r@6{iV2n`tzhgZ<?-Iyx0U>1QoJ6ee;VtBiQdEe7nnvk%Y~S^-I^UC0(%8zu6cbxC_q`k$4ySloSRE6E!q0Lo<3DmxmEQs+ZkIUTEqn2Ohaa1$C_upsCR>$&YzKfVQl;|%hMK0ZwsEzB@dEqqtUbH+<dP(2P7*P+e&3%zgzGy!4b<&qEYOj0Sf>uG4?YiW?f$<2#;=7n<|-a?RI^3)vgScZ+zJFBCZ2mQ$Afb3$}k?uIW00kB>Cq23fP!T$vaRX37S9hEV=$v##@zM-8(hh+;eCo}`xQR^P8hD&B=>VID5+fUwYXo!ry30(`+Mqm8p+({E9K^<Kq>+rC{2mI8@kLRsCA)>Z!MlzztYgMy?+;H&&(oM=#^siR!bWDTbvXLNj6-nY5CqLHQK5%!k5%OCM$WDj+SU?Xgeyb433Q9uYOn-2hmx$h;eSBfHbu}>tYUgGj0HJ;o%JLl6x?AB;#M4zCd4T3VT;(p_Av|$ioV%EVb3EqfAivw=u*Y2*Q0uXNKFLv4`^1$Qa$gpqKtY^eChL2Co)ZKqJ!oP2Me9hZfR1d)Gv42*3OBTIjxvNkFhLh!`L2RB$BnyXhL8N=a!&!^nofZ2|RS8NqndAy_A+qZQI5>4V4Oti0#XB=_b@7?e`h@t=sk>sR|MObL5nfdI2}ISIP#Idj{YO;NA&PA*vLb6a8q)Ws0G_XUV0DL0S!vuX_QDa~8s{tDHam>t)PfxXWX<#8oEBEL%zv`BcqbepyICh3CWA&4n1wgdQxzpYffAVpu#iuv+C`Hds=Ol%**C0_ydJ`a!k%AP%)7aCUd>8p9E*^_&s0n1(;ynYAkh-kXX>5WmP?pj|Cs75x6b$~2TM_1`9C%W$#0c7`}XADSE^EJvyAoW!(#l1ewJ5n$}Z`<izxpOfPU={JH7!*|jo)wyxd0)mkC@D|Ro2v9=Q8gW-X&~-J{3mga?LLu488`DIbrwBI~)UZPharB7{8py2u@~kW)P)LI(wbZ08rRb`b?cAmgHWZI(6QQ!+`>e?Ub1BZyZr7ahVq@`OY3`TyS2;)-+V+vy+_247*h#dN<iXT)NE2$y>hFnfIZFw`fg0jRNpT<vivpHW5)8dSyad!MD|<?XoYw6i-G}WIQPt8$p~-B{=K^B|Qkr{|Vhk6g<91!^LsHB>O1S+bD={ImCvt=D=(yRKp%?Xu_a^e;ngDCPS|vWFC!Req_=M=QzmMg94v)Vdvqdw^dBLdw_TqFmy!F~E44E0v%pdjD#6ZI8f03ede>4P(jmM7exOrh|D&4G~br9v0o!=Y@JEsJu56w^1F|$Yv22Ml@XzRrus~Wr=mwoAC9T4O7ff=@j3D@Whg-(@lz+}xWBiK?2n<_G1v_*Sl{8EgCwgBQ~0{2?fF8V>na+4>4{u_<xQZ-*3f2MZ^1sE=98Wm@XXctB{<s%N;hJ>&cf<mK@M9Ddcs=e}r4ii}ZEd|TWzljNz8D4#MdRXE8ymX1Xmdr~dl_g^f*9<TDsEwhj7swrha9vE8CXRi1^ofA3K#I7T)N1>`zPZ}u24SVhgeYD~AQeef##GGw3WMH@0mbmm(vw-EszS5ahV}>xaCp;{5aUb7vGK!^g+Y@oF~=>nFiA&BczZ?X1PdegAE)P6zYpay_5rYiLa5%W8hj>&bP_BD;<g6SdL{^6b(+XK)Df2f94;jQlwT_xze_v>S%DLtj>_VVb#A4qk^f|Y;dFS&=8yjQGLOEpYPF4Q(IGm40Ha254qRG(JXZ$NWI$khhHO{)>_$Qx?>v*)4!a4y=Ov7f7)(gTsgdYyDv;AB4!ii^eRW-MD`C0mbDxK12xPDsDe>85tZyizfNA(W%Yc2gyCnnUVD3BHn<7DD?4~x}D@vCPvC>1&FQ7+~{MXDG(0(`Sekub>)E$olhVb=9gNcS-I!o-Z)U=(bps?vlqeg5akOaU5(|tpJyaNXu@X$}1Gx_P#|2f3-1pW61m%xNBb-5)8LuJB2_IgN`#p}L1_cN@a=(!<NZs^h4;hzZ+VtYWm-}PD|{r3|tz9P{ujDI(0{dLd$M|0Z!7gOzv-U%52Ry)A?2jh$5n(wumsXd=r?kjx-?KIVo&r{s=6|Nq*(Y<{pP?o<bvPQ51TkGHXg*g*b9t3wQ&7Sn;<}0hK%TjIRfoWxFMJmi17pRb{(uH<n14zO|O@x_2D+^BAu;xI^{%x66`22S_<obA7d~KVNWFWnbl)6Og>is~Y4H}X)JnlR^J^>K7$AZ0?9l-3*>xtm=G$rJjnO`sF+H3RMCK4Cz{3%%s;KPMHGT7sZj*h`zzbQ5`sPbM;se%?(ghWF)jbW}yH9U!_%1g0UOsSmLz=r9a5Dsl!1l;oz5I2sA70~Y340n!&qT8TKELZb189E1<di(p}1#hLCW;O&Ojm`mZ1{kAvDP};Ld?aj0EBXX(yA;;OtuC(}qpxECcQi}b1=I|4c8gXfNNqBM29?lnsynFio9UyIOrf)p_}ssbnwU0R6ef{8pXT^vB_`Oa_E<>Q3p;#-&81!3j+C!@*h><smwq596uIf_Fc?_o(m`~wN~s0hx3g|F7h2wVl}ztsEgmqxlG~D_PrP_FsMnu|yD1BS>Ll&0Wu^H>Pra?Kh^aX%%A-~B`=AA?bo5aEDA+yNG!N4;rfp^KCpcXCdEMIiSKY{J*#`JWLa<0L^fU|i(JhriVZRraKVm*()XRZ|Pv!R*2S8SJ*>HweRewVI?gQ?lX|9rEDc4tu{vvI;Py4B8l3ieS8acTt6^mKJvU`~sNn9x`@J8EFz8D;Jvv@c0Z(eL^Ysoe`ub!n{nK@9<2m#y!h!Xw*qQ#`Gs@$=9i(#XrRVJz=%|yw+vY}>uh}H}!#u62A7OAQzFQ2ATq;?b?io_2PJi@BO6hvfDezzj9_0?)Nh~O|&NNVl{F~)?GZiFRHWDAhm7I?aCFMiYZepzyYm0i`!8`!TJr2bTTvg99-V;|Ij6+1jhYVnvbkV+hD6e<}Hn8Cek|Bd-M-vK6!yX5t2Wa!5KRYz_Xe#Gre+QnAKF~_K`r?6#JVqBm0+_%qB#F*Pcvt_wh*rN^?2k)#va}EGKyF2>Mkf>e2d7+1>ZtyAPjfV<Xrn=4a5%8Vdhiuve#l3U~xrgvXZiAA^Xy!u-j@LcTO*13|;Wj^6D9tTd+kJAefDNzrxoK0&JkYRQP`z}J3{h;lD&fQVw|KjafOi{mRbDj-mKwPFZFN)SrA(Jk4r)rv;##2n4f!eJUmgp7mC(Q(fpjVjDK^j_3-G-&Ve1{++fjTOeio!uPp(*`<zQp90Gy|ohXpjb)&8#1gHHw4A-}9<6K$hC+n{#Mo$laoT^59ojAU1K`I8U*d{9z3^?+)jfbz*oRvf*i0^EVNMgIL;L2llT?wzE1JN8$~tAxTh4BB5I@j|{I?Fd?j1ln!PN&e@s2-Ze!7?&^>36@hNr+5NY*}Wuco^&i$oza#^Y=zQdTymSne%51Pu>KNC>A-;Rg2$%)-3)ysklZ%wl|B*V1|fSR`;4Zt;mOFuW-_4^S{5{NR%!tnGUX$1Cce;`AyPD3n)#R~OLcLl7W|I()w<f}gb(hs#Vgi($u`yvn-fe!JpN|gvrEyr4E1TWFHW{b*9Jx07M2mm<+Gdw-O^JNZiVr23a-xFp6aY-1zE2hx=cvXF3C=lNWz}EOOe?mg?`x^LN)Vm@#)!Kmt2#oP_g5~`;tSMMm*EH9WjHOxtayqma0M<dRsZ&y$E!9)|a}2ot`p6^C}JZEj4G3&YrUeuKxrvj(0_!17=2R;=oD{;jLi$ZgP2VvAElw?1<*4cWcx9;21(fk7h0^2`3=wB@?KrAV83<gVx@!gwv_u_Xi_;Nqyqm8@F_>!WhDB3KtqJwj)A`=Jk(+lrs0}r3~-@$Ydpk<R+u6p+9T74r|0A-QFg!BeJT1DrYd9Y6Klck|wamo#5k}glf$Ibh2hKhLY%$>8zBc_lT+r2^X6Tk|Mh{z4aZ=`|s_LdfZ8Z(|LMNUYAPhwwSuUh<=)CAfm}-UXEUp4n=KXP+Re&mJ@!?J4S$B<GdxnK5_K3YUiV>ILo~H@tT>K`pm=2rstPe-02|=B!Ga+9-XjJM`s=in;S-g(=OB$(lhKIR{D&+z&fB_Kt!c$^}H*kOH<N8gvM=-Dg77Y(hG6*1fXfW%Z9C<L&Z|YU+&wGz1>h2u&oc}t0O5Wt+8F39zq(JQi(A(w-wlNfPo$QJwFDI^7Igcf^N|hiTjb;_M&9PS@7hLfe~t?y(an@-FJ{S5Fx7te#MQ)OT`?OVsVpJqxn@?oq*;QE3hfatE@Z*!(Oo+f+$V!fSem%xy0Byg;vEZU!bEi4JucK5CWKS%pidJ)M+N!CV`yD`({#)SphQ`qcVmFAxGl|-6{8@Bw+*2Jn1~C-1aP12tFZXg&)EN;hQ#d&SJBsYM?PCuvNk)(8&1#T#zA*MfUyY%`?(4qg|@xG!nSj+wLM*RXBMSi&_gj>V8os%(b`Xcn`|W*Y@Pis}~VRe0{gSqME>XqBh#r!bHe}6IOKt`_zAMCD4*3gDD!2$2dky5%)ztDN`>|BX7mFzhvEs$n|p+nUNjhgKR!|zkSruslQa%vQ8)i+aUtiDZ2pUHGoDvRUtEk(d8eKYS|^f-*a!+^?M@uGI3l8Fj~not<ll+`f^L)K~~D~jkehpNhonoEO@7?4=xEtQm%tMc*n;Q(1^<SEmOh!E0#I3a#GRAD5``NkJIH#pS}~Lttu+TBYRU>aKhCpR0wS`F5*(qV{#==rDNG_F{>S0+4}LX#W=-xfMtVUiS4Bvj>a!f7)uXG^wJc|Z_+S>P+LWblxUd(2<$>4@vH6D^aOEg97&?q0>JqlEnOamlzV@OkQJORt|_P>WKh&@YX`vA<2(ZR+3R>F3Mu>^;t8g$Kap+YP9L9yH*&ACt`sFfYY*hBnp*G{`I!hz(cXx$DJM{8{BgETYIqkP`~9uBvlE@#!BN|aBH3uLW5<9N{XI-w+Q)<>*}z)DlKJ490-IYpQ79>4(%g=$NC~Ok6pbD1>Gp=r)NTU4v|d%gRAEB515{iIl0l#^;e$=Z9BKY*87+s`__EC%WRY%N(v)^md*+rnq_WOK4ZKOWutZDQCW4*F=q!d~2%XJ#W=G*3XH1ax+45CRTlBD$;#9*!v**cS5x`4Dr#5+QJx=SIVfEUZnDhAZp&|(JWl&N5qMr6fREliR$@G0hMuG0emYE^O{4y`pN(P;x`)h1C!!nh)nedimz>di;nX~*Mg_J=b?XN&41~GD<6IxcJ`a*}B5xIcT5LfPmA--!iPSGFh&ymZ%RQYps`FrNhO?tRLH)l?RESu&TI$WJv_T-a0HWI3eColn%7#e?ESjj^Lr1CIAY0w#zHbuR$<f)o0Wv~2-X{gmF?n^cewIFhh(E<#yvwlr;hnhD)#y3i^aFF$Qp}pDmB;YoM)KP7~JY;S1Xo<e@9q3YvM`d);8m3ilReK)`EIDm)WNQCocm<I-kuVdlxQ)P1#DgpXQYmq+B~F+fVVCZH>4ZXwNjw_=1dV6blSt54W^DJL?xGDTy?Qj4<CZm2e{pFOu1SUih5#d_)Jv<*XVxQFMYFMPx*sRNtlch5Q_z#B<xWxI-~7Ihqj#d$kv#o0fbgD><41TeRd2jUJ_seK?cPgr#ecr$h0_EQfJxuid}u+`B4V#^4;Oj$wr~f0w*_C06+D>wate>}+*US%2gqRPtzNt#4?u&1&<(>4kf+7AUMlgJ*0=@BD@oXz5SxMYp~{`!dCQjNTG7%`u3a7WgTF&buz7zcLaNhrIEspAtZfra;xJPkHMZ0Y!43Ru+wYQ@*zyVVd7T$LrawOO*x;z#*ZA2<TB3RQtFte{3rs({(882Q0#arE$NUySIH0^1fB5$0mgM^t_gwP3W62_A+80?e-rKyOhm3hZT#)t62R>EwqLIs0F{>^2e_(-!axLP+8_J)Af_r!KqVwnmzy*AaPp%?N595GjR&6J26~qBQx=eAlSb8PrlJ{L?UG=LBeSJ_|rhcg7Nv;&e)O|#Q{$oPBlamzIya_);FSIn|b)f)OwhexhVMcUloKyJ5^XB#icP16Pokk{@jZ229$5DD7^760k!A-`=`N;a4A&4B{Z~Be~^lDEE51^TJOblD#eXo>ur1bL|!j;}kCwe>@qKV6B2`~ei9P(u?M>sj?v3LItZjRi*+b>WSUQ$FUwwYuF&ZaHubm~K8T=fU`FZ7<M(&%KQGQ_yfhzXwUc8k;nU}w8qY?YouKXzLwAf0?YMIH-v>pEVSo|{3E;rH&xX71wP9R>oZ4q4SoK%`!jsD-_w{lvL{*f0j-2;{MIHJ-=^Z5D)kF)*?;O0DDj$Fd|F``#^1*87Uj_Y@#Uj^y}t7Efy59g4gP^|2%wI3x%k3OuPcSFQ0UpS4s#J%q#OKv!$b$8ru46_R@jjA<o~#K5>o7aXp+NaQqmMq#AFIl>ai4~~ejT81-OH<IH4X)P7c2*2)2IxS`~xA`kZZ|}7W=8Jh2tQbPkh)k%F#zB@<Uja=Np21xqH<UGU-Wu}XMFLi!;^F~n$)XhZh`}~NUkyeH%!}hUh#)S~HL?8U_)f}(;3Tdq+#s&Jn@jYQZ~)$PeJR%Fu*Aj7o*gKAx%0Yy7Lt07f|TVIvP3`YY&~3y9!IKV7`+UmtaF9s0yt)<;E^c|838i@{A%zTxpTn|e7!=hg_<>KLkIAf{dUEF@80iEK7l9tBmzMHasx1dWHN54>?&a!!^Y6HANG6x7VAfr0L)(F65<BTt7A(@Fmv&Ny+~+adXC`gKExU=^zr@}c%%J*pQ^gI)PNfQFAUwH@d#MM2z*f%l>~A~s2Ih6RJ6)F)+astDM?W=U0(oEtV^@C91g<^2Y)tpwXkN13@Vkfv75FIIj$C}uxq=ZQj~?^svL1}7|2bnE-5T!0YOW8S*xwRXW~5c<|#kMMBk8cxd7GXczK3JYL53hm?SpB&D+HCsjAk2l4qC|;ZBLtxT6LWUl>cXmhIvKs8_ooO%K!%!_G0g;RmoaQh+Zon^8blzr>1jDBYhOB2e7^QtFjB$rUj(2rV!-V~e3bahbFa)tnbrdQ?`DVde~=c(gjnOU%pIxTGScN_(c#|EwK)0db#3>Hjs4qp=PidaPV_6-L+VUpYp|RMUihA%R_sdlX3BUP{|QX4Rg4LkcW{Kng*C7Vg<bLuktbVxpuK;Jp=vO4k6t^ic>KiWly%pmOni@?YZPaU77H{Vr!z#ZaqtD>g!*uy9$XWYZWJvAB<0Iab%u)@bAT=&b0?>;)ZmvBCOA&S{la&~(+vhLRhifdEFF4?Zm7<5)*HrBuL?qYa7Q;q;+YN`(&ymEs`LI0ZWLIBbAAfm}w8&e|o46kRj7jzW>XZunLvD#sZc$Px1wGB`{!--n}EJa)u>DIS1Hw11~ohJ0ota0o4)fVAS6$pm;LX*hTNsSE=M6A?^_FjESl2zQ($#27B}+dX!Kn(P5(_5jeKi=DMix+eqEi4!SE!h$^O53HbbhlC<MsjivQ^)fCy&e<hb89;}nG<Sc{NGY9_4YKR8$Al?i2Ot0`2$1KDU7q`dldjA7wnoobQuI`;-*$h$kwr>AR9hDR0y|`)19lFVOA=uybd`&b<HsRqnD|fFK^^34xi%+rb<lYf1RlcE24Q5u*1<}`uBUp*eU*61Q9eY&*FBL6>}(Y<JTG53t2vbHJAodqER6NhrYgoAE*QLQ)CZD)8QQ&ZEe?x1>HDf}m(QINR_!M9r2%0qBL}Y<gn^%x>QHZ|1QH=os?&hVuPHmz`@exKH*hZ&iWVznQu#UnD#a)_Yv`8MEXOy5kXvd(BV1rc42d{|Dj;F2Aof?nX(D1nD8V21+5j}xYo{#Y!|D9DF;JJ1<m0+Jw)rsTaEG(x21`-4ho$d|n(L*=9y;HEU1u%`()!5=f-q)TJ9ZQQ7L<@8%+9;U**aYz7W_v;cC4-B1`&+h4RY`oeY=Lk`70ZGCwP-?>qH190Ow6@>dn?cg;t%P%EabyaU9qRHN$t~Cgysw`Whn?-W9uj&-36!qV%uOr9m;PxxDP4-3BbLXmnhXC3x57z+zE3w!dg}uyqV!@qMekwPU{sWz^ZMw`>e1;+^5$O`Vq7L?veiIW8Xw1PCm>@vl2jm;*UVYyHK`%fOVE8wHCFQj^DAclpFaqI8RhPC$xhCg<V>SS1rv&Nak0$;(GN+Y#_Op00G(8=4d@$$@6zq>5EG>9Qd#nSiS{#rOFi+FW&#fN69{Hmu*xYToE7^AcZRIctMPcHXUO?E(l?EYz9@j&3fEjE%G)kX$jXs$b!^dnUiz9NWJ`8pi0C$hhyD#k@)aP+U7esjInb_*2fhdQC|&BK<10Q;k+=mcXCh&_jf0vb$<nhRZTI=~d~fhgr2CcO~0M1l!dj#Ffn-;5bK3)=PCcg0qh{uUDXP6hjaAF!*z40y*Q3Wt&3`sz4d9T_LY^Y!es5?oz_)M4I)IxHf@76l)35ArQ3mW?ePn)QMYKa$i71kXJrR)E5BJ(>PcIZuLdvqltWbkXS$-2JZ~>MW#Mpc7wi)Z1+1M=sO}@QTUcqIg}nyC)D|)5p}vs0He7Mb-(L)^W9;JG_(Q_77mb}t+$Duf-?cP3Yt#%%C=R2(NH*BMR{;lY!!sND#$TarSAvaJ67LymF!K&a%Arsj~-EdR}Mi)s7(bp;9(~8PlT)E4V5%35=V3Iz6V(M-?)wEO{+L%P;>)6@6v9e>x@NB^u=I1S8}MrE}^h16Hj2*pTh=DBS$Hr^(Ym9NIOWyfMy(p>O~kCvd9HEANce?*(AByBnJBC$`PF3;<LF{3Gf-Oh@euTb4q;^r*YD@W&Y-sz!4O&%BsueA){}kd3WCGoeJiOAcMdwkv2u}X)t5a^PUOreMlU+`1;reSJH_1lp5sx7Yd54kb?yl_=WiLa-{kTv#3@A$ToS%#RQmc9o=5cXkYb~UIjraUlxX9yX;dBQNHLCXPel}YJUP3+SY4b+S*p48d1@-EAeEp|6UarsxYXl_8QkW6kN7tBk4OU@E5!5B1In3OH-UFl6$&_;+`jFVRwe_6Z3{sf=DYQB^u5LyLr#7FPF?rM3Uo%CFO%>={1KMi%%O(o84hB*B1)LiM)0cF?1aVNjbMR;{}tMcSLPCXf6T<a3*SOXG_o$VrGGt4#%!6I!PJ@F}-70MsAp#@B{^1+I9v$B~iE|U|+q+_<iToG}xMbUPQUp;;O(#wXmQ9Rc0z}-HX?OvbPwU9hV|w8!}S=WnyLc7yze2%7RFcP?rq2=Wi|k$ow1C`fI~0m;RO!<0301#aQAG*}20n*FFeMcuC%)mtQIzb8UHOu-08Nl->b);!q_zAc;6R!IB{WApjwSkcP(4fwgl^YZx`hmo+~Gs((e_G5is6*0zxlL}g}XX3GAXY(jgU(ExxeKzULENCHg)cwvG%0Rd6vg@qT^U056&8yg$iB6>;z%GG7Qo$9E+W}S}5lZnjR;qdq$ga^w)GC+YNiXcElG!y^`3<?!GOq9w*XmHx5gvrP-Y`_pQ>9zCdMQlRu(ZCLv+&B%awH~N}ph6f9XmTKs$~*@$X&{PY@<5q}P-a3O36RJJL{X>^MHenGh#XiNA(^EJfXIl1bWk4|<Yf$sC<28H%y+pgu%KZEP)If#g}sql;38u=Vib_jY(ycMNP~u@nsOuN)9|k4LmMWG0|!l{*?`!*64g@x;(#X8INHF}WTPO2^Lh_`(NEi5{q*t|@fxaoThG@Lo3DSKJ7Q~x{nv|4|M)chcKuuHF6YBde|B%Fn2DF_?%lK*{|>*?y<t8sdtTe--`Jneow4mM%*9UC<#%=L{HFb_6E(5hq4IO<wYr$;j@O^={_B{{&DWmVSih-j^J$_Z=V9w_yvvC1i;4J`cX{dB&Yap(J^hdo4_%R2v2Al6>$d&Pmi(SA+i_t-PxReO{r+cl%udGSKD}i9SN6n4_Qbn8^ixM<Oh#|Zz1cpwB~Wl+LWYPGQFKjieHU5kAy-@VS~v1Vkq!qz5K#oN!IXuKwOQz-#Ik!^blq#(n*kmeTrhZSDrh(?nn{32^wU$ca{B2}6j@3GgbEC%&4i+jIS*4GlL#EhuEG=%1ZRBF155-88UiRVDl9505=FYO2Nn^jk7Bu4cH8g9dSIbaqS9OAi3co7AevB^ODRGYK2~eEG#_T}sMh>|C^Cs4*aY9KStjfCn5?aD$Gv1XCrXwH^*Wh`hc1mxMhLeC^#P*mF0aG-CSfCjVs@LK9j|h!AZ1-Ed9FZGfr0agYI>XJi8-&?Pa_=<@~t}nI-bL&@EW@BQ2MILJf3l(>cY_OIVf=_8o%YW*Hf1$lTz@xwM<&k%JK4{T1^*E`XV%}25FrDQOw$921VExzd-41Iy%`#ouj_oY~smw<=yW)OTIns{cFplw=p#eQ_#Z$b*c04(6>AWvg9VVwr}j!n(DC9yN^HW)6S>8a_32J`6<y_-h{@%hEHRCJl^wGXsLR|FB7HX<sMFRG*HCh(W<+-II8%*e{1jPEA21kTvKB5<zY8Zjl|5#jsF}?WEtWjJMJgqz)QnQ2xLu=sEvieNFoa9z`NYeAM&AX7;7LyB+AH`P^)7?<Dia?C+d)pU=7rW)@Bm{C4@*65u2-H7d71thNMLlvIlx_chG|Ztw~m5@iHT`*2DMdE@t0$v_OGGu^L>mU7oX<r67OA;F{+jM2*hK34>G33YlUs87zcE3PhXT$Lni4<&^F7)V8%9y?iN!UKb<e6Sun*GrNWn#k`G&$z@@&K0cgtpfWfb74Y#9Ign&{xNfeUxb5mJq98Vm{_(NS<!hpUH1=dBni%PYwOQbm8$#fPYt?F0TgKT7@A-vyi<ss2C_|;Ynkoiby)>jkrfi~_ypWf#tHrL(7_w`Z$4=QJ1928H;_-Zzal;G=%<j36i%y~{uU#BX^m=#tox1=bF9hkCd=*Yc3;emQk*U)zs^XNbk)jr*Xw>7GvC?r=sfjx2;FFVyLS>C(s7jL50+eUT8ZD42rG%E0_LZ%o-opT>+=dYnk4E{99c9~L5VMph4$^9~#5(y?w&IqRvcfOzM3E*-WA?|td{eqfKcz%ri^ME_>ZRLd-*x);mZZreoh79CWS+_TmdlRmt@rTe`b5oqf9vXURgJ!jPlmP6p?t<a$T8iOk$XL}Fste9LI0`v43VAP(_vxwV@thPe(L0~0i#igYau--6X`{pmcUGWJIXnu7z@#TUFC1@UPN^Yibci6f<dWJP=O&?EEgCT7ZwakMT3hA3I-IE2PP0eB9SZ(Dkvxy(f|t<OcoCn6c`0yNCvQ|kVq8{Bo7=^G`Nr+P$UWl7Y0};6;h?aia-L32aAgZ3nl_65(O5vfFcRtL6THpNF<4+f&Mb>X8!Gt%(^hTRD0FwXq?RW*DhbU^*Q$)&7H5ycD?0%>$=^TRWGD>4?>b{<Y<FN=uqpsU5VG-uKpTx^QEsKGIW@%ByYRN^RyQ;nJ<2PM5{UF_twYiv#>!|uFSh9$JXC%G2Wr`kYWVFbhZ281{{e}I)SlcBPVuGn9|w#p?jK1+SnT@>Wh5M>4=uwo!&KXyw<xoP%rFDrJgL)>rH&F>K(tMr*&hzNJK$PE$!Waj*Ufdb|X`w8K7~r-6L6xp~a2S8D4H0^4dGqUP|SvZX&WP&j(tczwUUfQV3zhkzpY%mr6z9ol*yn8*H1LOnGf>UE{K}t9$z0Cd><FBYRZ#x{axsy05H>?qE8$lBtU+@zf6J+i9*nSLGXwxiCV#X!m)W!k3PPzIxj^)4Og9sSc-)FFhQ+$LD@+=-9B$&8(UGt4eKk59hW|ojbK{leE&?>AH}shOE21?LJLf;eL&uM(wr!;(j0Q(oBEe>S%22=9BaLa_x!7H7X)1ok-AThbX~ssk(iP9Qc&pk73?j#4q$i2CXGw>9yvvp7!GIYNtL(VI!F3?+z$Fzg}pUE@Vz^y2$R+15+_8^5Dz0eaR*~r|1xyz$Tyr@mvH=KnySdasBG;R4=!buD2CEUfva{)>A!+2or5M95yDaw~|2^2+p^YzzEgW-Lr>lkDVLljx#sd*L5>*rBc6CPvdC5r=eVZ9UX`a10)M14G6GEDh(c1^F|t~m(gLObm=p`5JyE+yqu<#7QA3G_F-;1qlBsrSp4E@NzT>yIG)~v0vsfDyL&64<!WLWpj-a1ZUQ}-NrVa`FsnriH(Hs<UB+o-0Kg!Eh$0J9p5n~DlB!?0d3R%<E)<GNZF1?`;watU)HpAREVZ=HO;X7%YT12=jMgc!6C4^!NFwdu{v4^vMm<gyDgFK|l2g_;T)O<9Tt(&i^x8PgPS2eUgdHfcQkm@`%S6Pry0-OBWIPp05O`3=&}W3gzla23Yngem<3E1uMx}J~HB|}rN=-*hrs}KhRa+g7=EBDE{-zd`DX3Hxn#$S{5Rf1!3gbWk7#fqw!~t<I9M1wd4gLfIij|8G1jI-sjx|K5oPmJQz`y_m5EK9q06^{p3V{{1bhyUP%nL-u<?S!sEJl(hW*r9V*-*p%W)5e{gUOI28hL~M#Nn$?zvM#s@-wZ9E|lxch>Vi-^=e3mGByBE_2d|EJIGzQ4OJ~H`k*g1q%Au+r%Jx`3ge(erRzkU2hLaIMt9=)pZi4xlN9(T^HP^sXw@D_i*2K0v`dh)`+`zABMt8&CIpnO;(qQt|Mmrev2x@{G2oIa*qtj$4NuJQbIxDJcRa|QrR0hAx%W2c(kua2^Gk?SA#vn(6e^xlh;0+(M#?)#INY&(EDS@tTO}q*#82)yiUU>nim{LgnAK4dV;{h<0hW5W&XP=A_8u5C4%8>S1LlRDONwfBc^zhm-1mtw9)#Iw`4rvoX`ev#X#i0Q%FqJeNEa4%=&*^r-<z*`kAEZk-t#uviFkN71J2pJ4%ir-iOqY55@Y;Ju*vbCrLeUv42^%vX2$euFH8aOlJ1Bwv9El#yZi-QKv@@JZ?eL(eutA%<k9?ME=k|F<na3dTQ*@%wA7@Qqmdr7w)#D$eBK@#xQEiaG1-=a&Rar~5gS;G5kh8}-8?XN%sL3stRmt%cA3wcBD4(Qd$Hq5q|cd4V98!^OF{gu-W!qDU7(dC_H<gljvJ4w?f%smfNIY}kDEkyYD?AB5{h{jg3q<T!w`=K=#$!TTZOgVqk%v$fU|OeG)PFH@%#hJPVc5R)@vjXGq^w64rx1@|0z+>k&MKwYo&A`d8gfb2?w4s`w8@AXc!aRyVY~;ZX{%V%kKhCC%@f?`y4qsqq`}sQ7;jD_^|C^O8Y)D`Lj(sohjb@UmgcNdyjM$OSXR^d=jW=3YtaZk~XssS%5IwgSnCiK9LIk4~Wk`SdPQ}{5LMJarAPIG2vOn+XorBH^!%jFFhM(QiI;IL@6p_V|>#(bzY`XHGvumPkOUhrvx&3mGf2~b)PV!NXbUl6cWLcwg5+gYl0sZBcRA4YvvXt6<}uf1;rnGljTyVG%mkdK@4V^*XA~gC42=mip)a|XnU}0ByZFJ=7h52HLYkYPnXlixQZ%2qGkkMSr$=(J0lU*>3F85yxQu@bl}Ni8r@vFVkstnpbv{u?WtYU*}<Z=vfhf{;8ZReQie9k;qs|`nN#sReQXLicSz;>-6;u3uCELg&SJ@_))XJfe%42HU*pBgaH{Q@S0meCr}+0$Z$}uUtpt9kUS@beS$N_x7PGmeFCWI#BLrcLm!gL&bnZYWW)1_h8w?s1(=14ov=D)CU<Km}RrwS${9V0jy9rQ+_vCp#+&A7JiiYqvS%wmsR7I1BkPwR}(Gfy__^G=$QZeVYmc>!To1a|m<bDLYQ`%V6&uF(9;+>E!z!_5mR&AwoEH~f&h%TST^i=Fdjz2b1upgCf4ruR<q0f;^?<M}VWZqnoY~|=HWNgvSakEph_P`lqQPf#-zSHbcb(WAAM<m1k%meg3;Jm+y*z8Gb2_O|n`#fj2+Tmv#wu#n9Hmh*!)3`GICntkYA{PYT|LbI)@mKZ5TnX4O*(b73QtnGGK1Ev@&{iu;-`wwx0dvEPW~?r6n=expae+c&gC!%|JeE;F<yD0MTBJwMyZPa0N@&&HQmgqu<}|@vi_MKX0KvZl>qx>EY8)9Xe<V85DS!shW<Ww%PaYH}$*L4hzD{rYwfW`g(}vD(e}Gk2NV5WiT-`_9^${<&!8qCf_E#X$_Z()ya4ymLR{$LmrO)9Por^;N<MA*<VMpJcZHGusyhxnRpE6C}57#G;t_0FLh>Gq*SekdQbNw)#Koh)IWf2SkTdIX*oLJQ6q!Wc{8RNJPO%mM#16Zqg(d+vR-s$izp+;EKvdLb2Ejnk(g>%w(4TYma!iXI$&b~|a7Ll2yJWGe&ziz=<sr4tt%%#`yXev=$ezX38*u$o1doLwM`73inV*L->MBR`VB<e0kD6l-KOx&~`Hgh>ug*Tdh+V<$Pi3WK;({mIuVAD~72o?|jbI;=Fp6hQ=Jb&$pR;X1UQ(8Uv7$QMWU}lc~E{T#fk@HVi<b(!z4&ajAuT8#Vp@`K-5C+y2sR7671!#N+5@@cTrOrzUJFp)D{sBGf4$P|r0C1=qIHlrT#;3f6FX|g-GlhykUggKvqn#;KC=#amrnn%S<pLv+OZH+&P|+k_-pU&}wY%R9GpakMFO^#C6Emb>7@;b-fOkYax*vHr1eUShhc%^X0>=450X96wAo8Z@lXWx$a>AhWmQ3w7f(2)wxJ#7>q)Zgs^L2xOPyzS=pX976<bR2!DiNs~4cTIgL26qda*Wmx-JSI`^2Pdhni_rL-P`9|DYrX{4fC-?Jh^=zi(a9ZkE!)Qf|nAis&=ha)BJhy#++;X0U^RrE@lD%94RR16g#Pt>@4Y0k^qoZozJT(|2h^+nx4zrE!=a$UhBoyF3wkrTd7wLBPo0cpSy?g5o-KauY2IR7NKy^*jPvX*es132#0z=vDatMnS4M=v0GZAKlXHYmY1*qHK9#E5)CC?tvis2qzog*&hH!N>lXYgTw}<G)(g{#4>+-aB=h^vpEJ;(b9uvPXmJ@u+B+>NLgqfZ%6axppRU^0x{CXLD+6Ga-B9?TMvD1kOPf@@tJc!Dwql4sMPll>vcc_=PzS<*WV$85aE-B20LS;txzB&(i-lByk(6XnM~6$VHdD0>EN}*Nu>R*X@H`*xT=_z?0-8@h=Z6HvGBMiD5J9G=o4GgNqdfP^4froF4l({$;)sPwuS<yjsBA>&$7IS{0~E#%IyTKs56bWTuzi%!wYnd0PQPrNSV8&N(o6`&Rnnwbv<Jf8o1#U8*f$v%QWgvOy7c)sgMV&dQz}3^{$v%{TVc?}L;r6~;k=vOp$k=qWZkyDMQ*~<7h+(`G4#n3jjQ?g9Je)_yk(;@vJKdB!5rc?1#Fp*N;}D$G;z*hVC@b;Ee5h0v-0*0`UHk@1~K&0ykU-=xu^DHGm5?-KxXSH8Xe_4AmPK&a{_&uj>b}#HX=+C0le8RH}euCG4CHwlx|mcli7i$8YzHkE~}wFgy;_;U>1R}I@(KuLJ<3fDhLD}f~D?qv+Yza)+c+X=fHF$iGTl<WfJ&hy{l;hpatsw<o?PS7Cq_-hjL9m2dfs2q1Ab(%vyJ?!N>5hGJX5sh*ca=-Xifc|050wtJ6lvalzW`FK1AN6(l$Ho_R^vja1dvuFB||=%!)GtP6^(N|(;O^F*=ABBy-vyph%gK1JW`=-(4lBXY3{;kSEmf0?VSFU@-nfDe8t^d}VRr^Bf@uP(8b-pE-7%KA*|WAPg%(R)jBOnacjyk!iiWcBfIjC<K<ZpRW~m!&C5XzKDDabu`-q*NhX4Zh%oH78S&ZrqGfVU|j0lfTIH5kYSfAsT3Kz#+g#4*(uNnw5m$P{}+Mat=w8Ed0<s9vD+SsKgCi^jb`ck06#H(hbgRb(=sTTQYQI!!OrGh@=BE!#PbZF$eI;fB}?B9~_sW@ZlIB(|j?Kyovp;SgHTMf&P@tZMl>Xv(6k>=Sm)FBOz)f-2CPf;u%sRB%#17b9(7vQx&iO{a|o|Wi`@Jpju<S6n(ayk3sk|OXDpbsL8$qPzB@D`q{@?AKnnLPVzmPN{5Bmpd_tfM<n>F@)xh_?yM5xEg>Rw%N}`aUJ<z=FjZJE-FV-+`dQ>Zjrc7_W&drKaN2USE2vxOI4iSI_TzMOGUHZ`4Hc@YQKlER^a4uxS*Q4zLBbj#=$FdDhw1CG<L0_@au0iWD_X^oxxY1>o&0d+qBRUJHgY3xm&e0K6c}k?PN50y#j*8RW^mAfld6pqI@r_-)wVj-)?BNfwAhkFbpB9>c4&fes>3!_6I+Jdrt=!72=iSK1Hv|HiLi`0J&o?zb4JKS8V2dvjiqY(=!HE8>z4zexLZ{aW#h6?1ewf1c`-|!oQ8OriJgkP6H5!lHhM&|YTt5FZ%3ssduZM@=FB@^E80L~_|iJCp{5V!CpGOD+Bt5G4)TO2=Z~Pe8LgN)YuGa9+Eh@#TLDh`aR+5J@8HvEyb(!}T~k-E#4(Q%Gf8`6EXgY4lZv~J*)US&Q2FmbU}F$Ni_4m@4D#~`cLB87Ik3+I9+ixN@0(L8uhoZ2dSBTKer&+KkqbfW@kwO@VW$yTu1SLd>cvmKDcTi4UH@l*bZ5?P`=(*w{~#zX!-!cIG%xWEQs<BjRjQ=@Kn!Pr2IRLpbcZ%y<O6)KV~kI^%1UyZtB-h3DFG&Z{Fi9taPZ=yybx-BAG3kKo*5p-+tDX|hn@`6!z^FF$&f?N1?uDch7vh{Rq8~lB??fn$BOIGEFj@-PT+~QCLcE7f8I`0+aA0O32sNaD}ar;h4#)Fu)efJ%{T98IcIJ**W4sVhGyhvZUoJB-+dM$?a|c}!FX>2E)g2Dsl1RwRo{3)YvhXth4sjRLO#00Y7MYKhw#TeLMGbGp3q!}RN5e_{RY8eL=Sg8H}NdR!0V&btT;vF;1Y;A+`Y_N&bvCN4MODI&G%KiG#msrr{{wVP=)b@_EfjLQ6eBzc;mRnwJ)9SHT;+8?eP_5L^zFda&9Ek^P6x)^FXTVA{hVxH{u+}8v^&TWt7x`g`zDnMfYOeDoCjiR;DUK{?wF`e83#wNmZTjpFMXzOqz+s&2f<g---3b>SZaGg+v;i7yr~yrN6=~c?CBh`ED86HClg40C{hxgXfC*V>IUC9x!Y6J~P8L$f4PZ{l<-DsXg@DB+`BBO#cY|)~4q;F`Sz#t;Yh~oO}YUIVh`9k|wK^+3<F6_2!4{Pb-Zv^n75{jpVX36Qa~DI?7FB)}pz>j6%`NWW(u(*y4qr(+fiLksh}shu9HQ-Uz-A=cJ%%(M_`Z4<80}TpiZ#IP^=aID+tk7A68<TU85;Y3X4rHXpYB=-!9#z9RtdJ~`>f7l8O0Cwu)qZT!WW4OGA4Ir{4m+=OkiJ-y&2ufhHGYU2MzjH?PS%CMn}kGDr{*BQZM3c%84P(q<f8({!>q$qa7|0EZ@U02OVBRs>*c&A>0*Q^}rB!p9=CUvLlTm**;Op!|U-qUlFhE{QI)C(_Lp_Wg{MtMpK8O-I^{mp$kIYYcVov(65_AGsdm85YQVSzyR)W7@jZ^J6YW&y;xVz6j@4A-pKZg-)RrGW(+UNNbSBeL*Q5BCHx66Lc}BTj6Lv486xg7ZT@(~VY^0u?SjhZB9!K^2_REt?UWSTCUo!EU52v7sXC&dPj3@xwtG1P(aK&Sd!nqcp#2s$X9G(}W}UV*XiZ2QdsTvZ;VL_ce`8Bnb-vjMD7^j%ZrU1qHM6+h1l*F?-3}9_ISC6H!s~hJY27{AIkD^&1VQ_jYuu<5Kg0#wSl%kpor=1{;W>jZs>3EP3zBhtk(<rYZ1F&ogld=fA)&J(h8r0MAQmgeUG5Htd{(gz~l36@jN&=;2Lfvw^e^GOZxAQtA<NyGnEq<AIZoIJ#~m(bAs857eX-9!&8>H`{51w%^bDw^k9pCkNND@l~npMOR$syna_b2q`kmji%{iwaacOw?o#%vZ;sMXAtjN3b`VFoNsJ^q6=L%#9sEZcwfp$q0`XSO3F(i8xUYDR6)bK;0%%_NTqykz$gFOHCYvQ&Zn!{Yl0MK2N>mg2OhMSZ0Zf(zW+nswe3VfO85C3^qx>tB33Md(dY9Qkjr}^{7jdGQVg=8dFwXW;y7|*STj}>3BC0(XYp^>2lhW#?a<vMt;^DPF`C<Dfc&YYObFH95=e8mw=z;A!Yfsg^4sKpRyDLG>jWAu>JCnB$2OrmxT*YP7n14^6c5GIPQzf>sJdZFx2u;dXM&PXJpJMDLiyL?M)J*CgGxz{&A@q}bnp~6y(DOsA;nto#%}!w50kqA;D-rl-mIVU!ElSs(HG%UHR#)kZn)H`LEON4;2{l**6KLnbj4p?MzEs650V-c_>)9l2q!7{-7Ajm#s400_!b6yalKh70LL1pX#}M2Di^r1jZ|011}=n|T?eMAexMyjGFXNX4z%E`=N|J_8VBx&<vNl+w~ah%nqTaA570qViT$m3Cvja7qonTU8$mZv7Ik&JWL|=ZvBx9}rZ&*T?M9tkkw~#>O$6sPip8OOrkDv!SVW7P#Ti@K;>w9ta#CZEB9@d_2C^L7v|$li&v@WM$_jNits>jLfRHn9HTYi6wHo71D66V~57r8(XVsm6ry;q-GRB=CeT?S;kukPPAb0x^V$Eh5L6{7DeE@*{2k71(U_374iOq2R0KcqI5tlKGL`F|QB@|$)4>o%`=MAHIdNpA2sb>vT-DF)(+IBZ;MDtf$ywKpFFM87c6UkwGcvqs9T@LgwhJ6W98g4tsJ7Uk15x2z;Twq+XtH`h44gkMzeg)mpbpn1A<ct8Kx>+pPNMUc#?Jq$<uMTlpi5LCN%X3NP&|5A+2dY2<bCjl9$f4&m$)thsnaAvzQvhEIL1D**_|-j=7#Vvadk2IC{YQvQa(W^Jfg5b-R3e6@eZzWZQXeOBInQ&VARBgxtvT7%p0kKTZt<s!o&B7!@I#N0?io?eeHCq~5X4S}C&qkpn_aiaty8af@}gr0cPvhtwb?Trtpa%h1t^Jv3eMwE$a0Ywz68_qMs(H=no~^;S2J~Uhgs=9^+zhXE#rJlPaRG9Fxs3YfO1;h!0P_&vF}vIZy6OgH>^Vq4nVZB{1UNAl;XSFZXnEOCM;u4b9&dAGy_0+tu?}}tmVbZBLsw&pzANSB|fl7jm<pFbJqhh)AM`-UGivi$qu(#x<C~d0JLQ5oHH_2l?QDf^sCfa10<)3M%bM(E^?m;9m3Wrv)rc<R@k(4<lAg?Mw#To=VWO)e{4j?$Z_}qM)6w3Q84%kjc`)UH>`~od8OCnTh=&J2-^vrxHC(mThuJadsh@#drZc(Jgy-lZjNHW;Zk%u3FY~Sp;^t^_n8{8T%bTRiN}?|E}D56@n`jUsc|F1UlSMRn5rR^30KuRbNw*eYySSQ7+-+JfdupZF@jXTc`*Zk{ZLSjQ}fy^jV{g#4a+}NcrLyN9L<m616NqM5B2(`O-mroKq&!FwY-VvA4j;M4EPLo7aTz4Y$<{Qm52^1OlX=qIy#`e9NNvnXPggsKmKRvnl8%CalP&zsvx#U3cihsaC(97iIHEzqM^ig3s)wpb*OeGPC<&0%~xfH>b%C>WW$<2#ym`=-zEG_s9rLVnP2pq62DPV%Np!fzRX}MXx{xap(LI-J=-eqhbk3Zv&J5O;C(2fKvF&+jQ<}I3_;&|p4cqsfm5I%JOWSSb?}KNF6y8RA(|m;^4sb@KU^-sr7<;mpv1GA`~{~v4#~4*tLuq~Oq*8&kY<Vc%t^`x_*M<~$SV3W@C{_}DL((Y(Y`-}*R*$NiK!mBoDxSBE#k-QXlTm0Fet9l$>sw<JR(!WID_ltZsd`34wTl!>F@a{XieKsI`;I4-Lq^zjPpRBbXq6q7;t%*VEmqsEh^l99uXPPj%{5)Zqyj>FW_~kQBaBsL@t6g4TF>O8w^v*y`~v!V9lJ6icA6v^p2^3c&MrJuj@ykny|81thFm%8{j(RZxfekGDYMn$dZr63q2g9b3#YZ*EM=)pYw#;h`T#uGCvJlomWewUI;xSfyV3!+DckT_pW2E@`N?2_@UdRXrfHqgCNr#V2$~PhpiQCXFy^SXtex(5ej;fb!W^wc=~WHoBwDRou%YAXD@`zL*IkcYSfSku@;6p<@&gxg&hbtRhCpy-X#!B5b#VYDTWqvh6;@-;g%j=^n}OmW@SxOZrS!=&#W<}gRIy?Mx7d^70EZXm*xvXTPc*F0d0GgGWj6`qvrP&tF>7Eq0Q0ONV?%qeD$;{(D)YR+@Y6nE@(&`?_jubb+#P>d%Zx#`6M;5H-L7?^~q}AnLQ5POR$Y_!ttn_N6Nb1zl%mDaKQ%kSB^-&5`<6l$au^1g8E~twtlaznT|OXDW|wxRBmU=gYe1LBov3)`5&-s^=mp)iLV@mWOOK3v128t*yQOPYhv{u=Ta2cL96{Mp&)PNgp~jPOmdLZ#5u+Jy0|B3uQ}PGpss=TNfYTSCa)<)y<HlSFwWx&aoPjAoq&=%G3B>rB7_fXq6~^ouvuGA-Ha2rpzREfa$E^6Hs(rb<;TTkEO!+EYR1YU3c5~4@PxQsea->lbZ^b+=6?65;r+Z5eG710?cd=wv9x6`lgA|&<Wm81j^I;WQ17{>;QC7ZvwFg`uP-7jXmCinw%z);i8qZ5znv|?o(O$k6_8lG+sW_Y&`-_@3Mz}GFdIu5MRC^5-qQw4jI^w2-4fwDkFmsv7uPzL-J=Tmvthbu8*UDl;2ww0q4$x*A_5UE*FD9X;m47KVzM-Tz7CoCOtM%Ww)oLzPQ!tN=GUZ4lYJaxzdodSjpk^C1hVrB>95Ix{>#;0?qN&zv4w1wFUl@h2z-mDk0S$@D}Zl(1mv6TM5Q>1hewTEVAw8PVJtE)<}ENxa~QZXjqjHXKf2~`7EkF}HZWpD!py!CvaVrH*h2lwG||i)y9^uR3oq4c-riiF!qH$fODiKi_0%0UiU7OX$M$`b=%s~ZNSQL9y>}#0PI?0Tca{>@am|IWfN*%{U~faT0L7BOE(&ETJWDjV2tk+~zS283jvWVuc3F#yT{pHtY1t}3kffF^(GpS`GlQ`bW1IZ1dcA*fI!|;#)Ej&Ajkrv^hf74AtD#$>w8U1ubsvlHW_{zi#S)j0f!<*IwX<0D3rUv>dx2z|`YY=`>|;fLDyZ}D2dMb7YK@{YAqEVu(q^ZQr7?&(c|AemH=Wj2BK54T5-DwzYk!DcTGbBAa@hf6WIBcQd}SX9Bcn`(4GQwCa_<s?31~y3Bj~Y^sG@iTvcLxchoz?CGk@ax;Xq{HUNrHR-NS0t_&VH5Rayz=jOeE=5@{VY543o1Jv#$i;WkpPiDBg;AffG6!>Z_ukQ*QFIiHO-RyP8x{B!EW%S`9l<J8k@^Uz^mCNYd+<m2Y8Lw2i5t7HpjaUt)uZ1ho)8}*%Fj@HtCk0lj^r)8e=)SdQ$d7wWeQDCqxTP4C$>`woE0p=%)hD!(T!iy=)uoDMhPJqX*(1}!7<rPlX9-q9W;_dD7-)%?X;_eq~eK*2Q^{}2-5Y}}KbUEFJie!;#uJnyU_izvoL&()577d5c5f&SQ1I|asMJG0qs0}TfF<D8A<@`1G)lpD9Hk&q#IUZ<lEkKXN743R%T+rVJ5ND;bT9oKZ56YeWBt))2y^SYGK9p|;@j|}n69sXPqC-p1Q$1!pkvY>f%I{GAqtZgXC2B(x=fnD#;cFr>z@-N`W*4^qiA}~tC5L6;PrZ#IQy2tKRqqIATKSe17ladzh&n97C0R;#Gw*^mcV?22X2X^^iaRi5vMS3K$IuveSnz9Qq<-M2&lJsHws{lGxj6(s)_Qqlz?xMeKJroGI}c={yLdiKMgnE+K^Pb;PYhOJzlXkzu)Gk`R^Nmy@80)<dHkyPKwD?xT?s_6(r01euOyo&sM~M8Vs8r0J@--D=@2Bbn{T)-w)BxWK04oK7#8bj#i#_|Vw%@HOxYZ2X}LH?_jLwGm`H?Chz-ZcZctV}r!8r?FLJa7-UV!QN!-^8fX_?~yHtqt&AUi_;D02(`Ut)-Y?OpR;;Y}^$yQqd&>h=&x|W~$*beP5b7wiE7Kz$evs;sGDJdC(3PY)4Yu-k+6XWDwcwPIL9E>M#dc~vy;8K?iQk}E`jn8ivo%UGj_xuAYzpJj6ai_tTP{i9?=0u@!8b56e1-zC|pn?X{Qh58J41^*Oj;1>s=i)^0N5RAxjN-l|js!KV-AQAUp>%&=Vc>*xf<4bf3eikUQD|n&yQoKhCEw!)rXHja!7|ZD-TleeQj`zuWa%qz)Kp3lNVVC6;SSy#pih~Ji^&pgqP;$^VEvPI&!$<f)QRRHSLRG<+iU!_ekP)BPo%8^0}IyEUOU?AfkSANQCR@c4d)70_-}$6+x4N`A&1?dVVr6g#wiO;zOLfo+RG?S^p40G=MB;>;Yv*G?-n7E-3f`VkqtJr>q}BTFD6HFR>mlVP=_i&D3?%R&qdXDuGTvl-)-DD&54Zq%#!_(FGljCU6~4MB9Pz_T#p62cE)--AO5wTokLH5v{#2D#RY#!8O&ls?BJB3f`mpevfqH1*$$OKDi?54hW4B?Y%A|Bco3GK%EA2<P`%nzYWL#+7(2Qhj?}52kLU`p5E&9Z6+?V9>6pcC;=*WG<JfmYvh6e{wv`a+@}FV3oK-I83D<|or|9iALpS_1kb)2lEpJux;tUq1rC2<)pu#hf;81f@swEqmTED*b0&4-6pexPhhKk#13C<fHMQ$(+W=k{(OZCdT31?_(SQ`fpf`d0HBq~!l`AtlsWRhAyqP)@wN?Z;nhtu<+y@wN_7H3Agv{H`<si_mkcXxuNDSzA_ku*Z~NW(;tPy!8@boun^6S*ehu{%UNMlA@*Js<t44|_5#v6+;@XGIR7yK#sQ-fWK@Xd(rEfC7sH>Z6t{{~2KlSoqrhx9*e3>l}~>dRlx7u@wM8)EtrT6?l{c1vMPubzASE{TId)|5ZxMODzGb--pXb>tGn%E?9xxA5amtCr#4Dr?aca@#q5Z9pL)Zy78qTw_KOc3_+V6NWtC0nW03d?b`CYl%*;u`JxpSl>5@DjNLUt9dvl9`KW>zq%MkCQzB|wfG148yhZSg7)5ArBE5c(A^)Tz&+9WRE5nUs`1@yj$<;riIAj%W3#r(!q`64w*jC?}UtSv)zvwzA?q;Xp(jkyib6{OT&Q;UyY}+p@7u{^cSR21z1=Z5#I>-Q{Mba+#CkIHo4+vkDh352<6Lf8EBm&iDal=v20Rium3IOR~<>AD^Vk4(qc|84BzSj}joRx06F6zLs#Je5_;ju~%>;cHyPKMA)8EL6RwgVv3$UF~Y-_sC|ysd|XpU2a;qL`M>cgITGb>MKI0Rks9IVj$Olc}Ohsj%15Amh?_ItiuG!SSESRS73g&46+Yc5D4Aiyr|Ie<{$lW1;0R{8`K4s8UN0b0D!@b2|SY`~G`Fv4SXKZsSnhKZ;8cS_tNfVPb=5@h+1qQVzDoW;6|y1%YQ9AfB3G0`6Z_;vh|{uMvkcaECFPON<{8*`nYnw$?5qGN`|tTOQ}^?^4Z4PS2?uWsA)CA1p(i%D}svlJS0V?mUh6S(ej}{5$Rwf9<9l#BketDJTYlvt4}40-BAo`Y-uR*LcHm!)Jnw$og4Q{y^VENE04L-k5D^0H8UCLwJTUPO#_a{fd&?_4ZLh0B3<hj`GyU{^?zO?e<nF_L{|am||{zQ#DRAIfrwdFgG?bh)4sjrrKqnJ!xiaz#hbk<Fddh(k3Luu;k<$#gp+z(5B$mVTp{Tpg}Ufip4{SeKeCZ%-?HcPz0Sy1T8C*3Q~^o93Ou}dAm!L5BKpnJ%v4r+Dn|2%_U8hkSpen=9MXCYBE6Z!AMe9!cpZeK+eB@-k-(&L}@#{+-6|{0pyg#p{0!8X!q87$ftJ^(W-hiOkUPU@*qU#QB0ykMY1nt8A(;_$GG;bcEc+gAqSvDgwp}AHXLh_v?M7_fUD&I6z~O2uN|U=qb|3J3A=9u`g>CIh;rZ$RipAJ{YAH;nw#`zri7UtFLiMmYCvZOpA6(FS!rBh4IyN3evqRU+h=g*%dMFB;Wz$R<h%y~KE$rPype5z+>j6ym>3uf+8^P*Y!AzvQS*u^G@0xq%>U`<#EHMs4gJF8!))(z;8I|L6;wLhH1$E~k!d92LlUiCm2w96Um9YoZrUv`K3eKzGwK!tzqS?2Zict=4gCK#LSwbV(Msoz28w=iJ-@$F97t_%a5Vxj`j@!nPSSC-rDy_D%Fx}di|}YW^I=Jbh$pGGKOFPa7zlk$@bwCKW%j=aVpE5e!ENYpdZ=&&mAvi@nAkTTDZax5Zc{et8a}Iu<_f6+TMQ6+AUzH{mkaf}1KZkw9D8_yfJ^0wpcm@Z+4Kk`xzGHeffLIxbZ;BH{yKmoQF1zwDI`?B0Fc>l1L&K;$RZkD5}Tf3D1*@#lml!~-`ZlkN5f==&DX~n5{HdkbFLpL?OU%wLx<SY;yQKt|AmHNb7U{ldHHfxfp1TZ8fXCsSdVDXkcwp0lpGVIEx$?0U9?=vHoJ)|l>>Ib)X@2nwZ$gX{gv?f26pwitMJvobV=@jo4xQr5EXm+3Z!)C>=BsCx>s<Z$$_>=Y6h~uKMrL}j7&*>$mV9c;*@iz#?^njSu}=NUd=7K9!mh>X^nTQ+QcFPqQom0;O`^lar!9jJ#AzUdkggSVOEr%MJ3wvsHmT9Y-ShdU^DgeS+*geW{*`hZX#{$Xx)Rp2t)|W@e5^3f+0xSfI_;c_s^*Bvt1IsZ;T!PG|jSkC~|j|Q9%?Upf)O=0;_JBFR*fV-38{v68HSzqQ;Xi#;uk*4@>iP4l(kYVe3{!pAYbMG4$L4upGR*h+YWUOt^Hz{t`b%5xVMg>$_!MI}v9dM<<Z|?p1T`fxpE1EkURlnd2~Qf@^aZbnv=z_KvF@O!i_2*P@XNW3v<}4wnMSU<!~8h6-d>NamfkF~o&tjRc0RI5h-O+(Q!RvH4&OylBYObh%BdNKF~7Ao{U>+{aC=Za)qlYBVX(O3#MySaJc#lpn_O;OnYvA9iT%sPQZ$N-8=6d=#6}tx*o>fePn?0$V>JEw9t(N4J(~8l_t!p4-a`4+g#8C;y$Q?igO-pfD##-RprEe)D4+3^9z0kqX{h^nZgI+H-DV3;CRSu{JEH8ye1vpD$Og;S!grBtZ_76_a{n!O)uYEqmc&#b)9w^F`#sTEvK^oOvA@((EQrO@TL<t~LN3%VzY)w2I&u4_N?NpA}ONpX@2yX3pB;b265a-#_OLHmHIcwV+*hWiB!8$7u{YXRbna=HMv=g;H1mA|i1@IB!qDNkJ%h`RamRu-b@&O?nsZ#?rX=TAz93r!75ISl9YDZWcC1T6`VlZOew<tf*}J+{%nmWb5oVW`d>R!V|Alzt}tZvFcb1AjEGo0dLLs<W<u}%}{_IRczX<G~XsQmS(K8FCkzaq5SEb3Uh%#A&o`r9uaui0)e1x5!x+R7uj=PAw4T6yu1GyjEY0BrWys7rD&UDH|%w$Fz&1R5*2aR5m0s^?P6n9(#k<%<Ou(9o8uZ0t4p4(iFdCd)*V${?U`iV$`hlfT&sJ>iGu*o8u(&Ynp5Da!|wCe$t%e~cPPu|H0AYq=6=9FH^2qQ^MKeX*O<`k-=a&rngf$3>yH;%-sr`ztYVXRy)UksM85JTYMB8Jd(f;*e-mVefD#*Tk&Sw}3L)j{cI8+4bmT7;fZ0?F4*Hmhz5K%h4gVc7MU%Vj#GK9&1m4v5fUHo&;?2Uy6WNhEn+Iu<Kc)9@jG|%V%WQ~eNzg&k%kk13Rd+!-5psFG^zYCmFX&6PZ4zPn+=~P964FmxwfZiZy#QqYwJf~*B!y4|cIgiEkIK3cB=`Qfs-8EXEJ4KJ+@`Qb*Q4kQAmMkIO(@tP1VKK8F~;(OS@@ouv=z$U{vFo<CA18?64MVmt1*OI?QkeGZZsUXhu|-lXi&_t{A&U~e2wRn9e2K6bQoch#KcR>eMT-Q#w*2d#Ha&~50?+LzTjrT27LLUZQNMUAn&Nc#q){AIA=BiRYqD-|Hy01(K_VwA~q?Y<~22952*aOt$i2jN-t4Cf!=psk8C-pGOb~LkB$3;?)<$+5qi%;6lAEpoypYrfwsb^=Z@G?v#c7d*O-?8HsVP==bNO=1s1PqRdS02fr+{#!WTr~Ul8nyg4Xc)TGf#FPh@N64YLZnM_`K-8kUbADpr6;7uls#=-$DOfdx~+U*$7Y92xDD&nH;08m|I{{K8{)JJ~TV(>a65%A5y`xS6uM+BQ;7Dd|edU$+`+Y$|U`t^sI0(ZSSvRcRtaIhcw|Sv`X-V}DRm$buy=Bvfqx$T*&s$SGs2OZOX*E}Qa)>AikmGcz~`v=+eBX-Z?ovIqvPtox-N;piO~38n}R2JjoWMIvy2LR>{%lN4tZqS7_O|0;Ul^&ki{`W2E%6~l1s65wBGFuyn^-4zW@F;?<(;whR}HOmfeIaih{4$y<<U<WdvK!SgRt5O1?67<j2D^GGF9UCP0O%chrNr_~$@-@nhqY^WDV=FD=qpIEfd%ugK0k~?o%pQlb(sii=sMtBv|3vJ)ahGoz?K6kx0e||<mq=Cc<}+Z@wJ$($K%iAjMo;i)vtxG=oVL~5(A2%qWG9G@t!eSPgxelVPBwvQ@sL9f_HaP^F7OCC68t!TrZEk{O!^B4!p*cB9nQ$;0egyo7MK`I7<-8y|15x?0%zolWW$ty3zglH2t0oH7Xsi}jf9X-se(3?Kjvq&FTX;8<~;Dh2Gc1lSz@#E%-|R;M*$FBE83)*V%&^}_n@Fj>)IlKN`P(&F35NW;Fe1tyaQs4|6^g7&2y)t-9+6_k^I346Cq$U;{mYZ(`(N(CV~mEL%ARl|H6Etglr6W+v?Wh0_THL3EzZ31A=g#4{dP3)qDH=yIN)pFolYw-ozq8%><)(fuscg;qu}0HwH1*NcpR_2BaRzb^}_cp$XX2k>{7<ieZR?22?bJPN0JxbzBz;#swm-9VYxgOyfGV>w^3<Hwwa&<2rdfDw|_Ty4me?_(<q^RZtlNn_dun#bJE!cgZ_JY?#8cisTph`1fqPDgf*izv~A(w*#}OALs8~;%t!yL(H?`!Y*_-F)pCW^lw5njc(1!wAe<>hUyrx!PwDTR=TpoD4fw`?Y`wT+#*yg1OL|O5dA_CA7EzE864WUWHqhpA~9+DS8ogj8$=v}20O6!RzN1;UL)Wn4r1#WZIbet%j!~-9hsqS1wIkKx-kF(Nq!7umaZgScA{3mhamLlE=y`AyrzD#@KgN2@lQdBh$+jZyhp?DHD*(OEElpwL1u0PHyFd`Pl-pQvX@Q|uo}MfBKE<GI+t<>6r~R7d6o;yIC^Uf?83YcKD5FEQ%5%+AWdk|RBzY--s+|A2;wn1;aLSWaAhXQP7T@70BnN2`6BygZeVYOK!`gVO|8#4cbgtM)8D!)0KXFA-?k{=stVXTr2~fDN%5LNkkaPZFgWIMmcac3rBWYOg0a!$wt<WLsdvmqpoJ<8cCv7RrZ6fJQnjVDfv#9Pg&caJrgVM%Cu^EBK$VsW{atEbakEg-;Iu&~Ik@NtPenEV03N;BGDxga--avNAaTi<m#jhy1EFwY)ZnGL;rXQbejUJd2{rbn^$m)7`}c<}&FI9H0z+q#HtFR#wlMvh4nM5}8yNSixTR?UmmN0q6SFA6{Jz})bg1mm%9pf52Wi(d5JE+@;lQg`LZ+Y|{!n>TgYJmGdT<nAs`(4?gc;6a`HKc-0|pU&Yt=ADgpW4-g`j+HVb)zUt?<Q0XOrHvSCDOzu%P27WNU1KJ&#i9&YE=C5hLg2VeIHZbbU$m7**~rqEd5Z#&AzbBTMy+tOou7$xG^~QBCP$!dF2WQr3VxRz_dYE}c#=b>112T2V(0#_c7`s1~!;V(JO>&a;Sh-RcV-o-W_NynXsGnXvmv%0}V~eR07x&r30=$#XtZp1?(Jf1BZ5*QWrSs1kefF2dHlu_$PO{5TgXfvWaiM@;L3E0Ew(8^+5~#syFGoI*$S9y;<AFb*%Yz+l}Qx1j;U)cyCjZp)9MD|H~?=;)1`3UTt91aWo0Jodws@aX{9VR13%1$D7fP$hH`R})w=S%ufL6AlEJ`nr@O+L%m_7H)ZfeXBy{X_w3^<*9;%xN?{-%RI^aDEu=rbm2H;)iDS(R?DSl@D+L@$5Vb%4o|^Vd7Q)3U&~W)xNkG#)J5HX=nkyq$NBJjgDnw+l3Nvd=Uq>rpQbYrnTQYVgxf>ja{)^dtDx|J{>6uV)_ma59&Tjt4#-yQ1S(53;EFP^HIXv-`pY-E&2jixsL{ky>&EE9ei<iNXaZpNq|Xf8;v5(jxU4V!jhQy~{s~zKbhW?-p1Zdbc6UN9!lm_wa||Idtn?=P<vYi&JEn8z06J|~^g>uoVRAR#FCPldFCAZB?L(+zWs&)(gc%b24l_lr=nP`EC@Wgi|5c(YT=|tIEc5=LFiRKRT?OZtX8=b;NZOQ=DmG{VX_DX)=CH>=*X6E>!`SfZS4r4~=tp{lfoSKPIpDQPN@lv7w-wdtsXLn_z+$ZgCp3vM1fAB_MJzVH@Wt?8L<F+S%}na<0)^H41EJIy2fqi{S(jRjBIl13yE~$mub3!%K>ncs&8*DfgWZJaxn~V2J_`GCksDvhd4`UVE#$JRcxCn;=(hY$dQr-`_0qa^LGyJAB_^bb+*jJCOjC)O0G(~=yY0aZZWe}jEO}}J;3$wlrUsTIsyrO*q4&Ds4Mt>B(b2D>@7(?*B%?H?QtjzR@}trLnlCKS>I@E)Mbf6hPyzw=Y{kXOTcSX-$SXaBT^q(RRpJk0(gYI<772TEK~}B&mpHTm+A1Wb=eYs92HVh>jcp|FoaoDue}J~r6c$i})C??>JZ-dOUJDdP?M`DJg&)mRV~Vip(Q-bL&84KgN3uRLfN1t^L2OzVSR7}JO&xyL*nFV`I?0JlI`B${DhJHKOR_lpnS8!>79Do0&M;?mu_NHTtSE|zb4-Zm2E6GFV9Sb#NZDhF++;xhVT;3}M{*T?1fv9^1ZrFIF0hU1DY-Jzb0)fH{O0Rz-KH|Mty{;wiQ7qX8G;660ogD)hDe-ibdH+BD5oyCD+weJ$#YBP*3K^PBI4X$Ct}m+lB?#gHf~H)S!*)3#!qM!K+mc<6+{Xmk)2F3ab0WK*xB)WVq0f{(jDEVWm~zowM)gnZTK5%YY-PviDe_o>glXuW9f{~KwtqG2ry(I(0~jC29SZk#H(P2ZOPlpiSEz1no)utcw`TyT&NkI3JwW2O-!H?HBa7&ZlX3e@sv2j<el?~YX;`_&28Mc8Bf%G0vKpjz37)mDn%_-i#C%%B9ON5d6)aYYJPe;By7u=&1oA<B&RcUb56Hxfm~XWr^3Xo&I|W7wRKUwy$D);0@_r`>KtOcouusj>qYQ|#Lv1YRIDdgaPZaz)NG}!6Pl}Q+Vt0(vCh@pKavMD6u<!o8Vv(D-~a;)NQf|?0ZF4l00l5$vH%4@63}QsB*`GKX;N)K!=x$tXY+&&Fn|IyCQT)d!F80Xys>3n6392)Rdna*S!>7c23;=h6{6o%U!7Z|FUhPeo$A(J|D8u#r-eROGv_9;wyO1B?D1$eAeS+tO^>iSOLX1*2hNvj{LaMY$jJP<43^@$BMqt9*yjI*G(;fn5ibR*G~U^9a;O+ouAw#8AegXKrK3=A1F@<NlzhSEivEFE<;E8#yfuKE9k+XAie=|xUB?;@*=G8B17syHadz#HN6lPx|Ma#h`F%!?v_;0nmhN^t+kb;_Cgz-kCFz=g1_Kx%4TtHxMa-k@)l1|Of3pjetzMshU-ca%SAWy>wC7N`WBP{9oZh{9@oGe!GerB{A<2}jMC)Q6jB=JVC|h0DtG&*WvA}orPVe6s7Yya#IrvCUyf3Z+VnIlP@j@h%iR<E&FoY%R>wF!=VfuSJP>;5C+z!&Y|DP;WZ-(E<KQ-bK-CwH<5vP~RD6`zQscP~wXWCXa$Rwh6K`9+46JaRS1hRxD>l8O?P3<F!BsQg{cqk|klUzg6W#VVG-`b~hHeI(&SEFqY=>}c~88N`PN+c0qrz*eQK@-t`<6GGiS8bd{n!J(P=aN*jRJxFm@#8nqM&j{oxFyoU`^1HWJB2=T_=_9Dbf-rm#;N53KHF60%N>;fLR-4JM?SL6bu$MioVF&{&M6cl6<b!u>TYv)-?=EGW=^Sj)agtIXS4HLI%oV$Gty0_`s=QCvlE-O-9~pymnBXi&b#OoQ$5|ps#2*lQ`@I@B<|{{pP@zEz1<{&$>v~zl*`-R&H<;wAbU+kOjGD`y<0gSl{k^1rc%8!M1lPde{+I0$YVqIR?OBZKg-5WO|80?N-s)J6rqmj(XpU|g^Pa{3rO5+yVn6hW6GM-=l=EC+D$cNT~|NC#@-gcKRf-_<SpS}K%MK_x*FlMc&<mBHAZYry`HXplXQcFs5_N|r$xM2x~p5wu_Q9lb(|BJ&NbJzi3bx^qub^(qMDqkd+JHVO_*VQa|#%-pmUnb01`fHgR6LXcv#&q7!;2&iYPS^1!~d+DG49o1V+6Fh{{C798UutgP{OH!a@RGmjEylg!csS@IEAF2MVM>LZ!6XY&Kb8@Zf?4sUUiuf`!z1B((B?3y?w<771SJ1-LCmiK0P)E>#loIvG$JDpuv;;U&iS@LW_lA}}!)k&jaN7>ozw;aGjo@o;!rB1WrsH*E|B2S)S`00ETPr{lfHqhQaTfaG2Sp0vJ-=t<5oC`%%%52HZSvDD+3bInKe9tw;O<vqnzsbFd(Opo!rryQS;XQ5FFDggKrGOz*x6&zl|O5-hHV3bx}E)GTMP$DSRc~VM`BvWx{C^$e1C=W*`AC5*c2-pM2!F(!@)4{aRLB?f4#S-DIFT#tkDil<n1ZWh1fQrPfwI|H9b(LuXemeG%h`MG^)VFn6vd=A(Ll|96j<MGY$RxjgIm=e(bbDL2-v0&BW!79<F6-aMy7;o0kcM4vRA;O(yiuDpeRV98YYqQVYKTNW-)(bk`~HcMX_Q8rFPEwtfH<n|d@<)-Ej1au(oUdCmib1aNL$2RsRoiaCU*Ey!pCJP^<oc8HnDWT1GP7x4dAml0N>-nAM%p-URAVEB#6{j^@m1-9Rg{{M3WifCjHzI_vQSUQPjUYp?*R&t0h;p^>v5vX6uLpd~;?=yc(9Z=c(!rKk;Yku8c&sNz(N$T}V%Al=}Gg%_9q{Mv;Vr!JH2X=M^z7%E9B{p&!!H*JYEm{q6K`rr%y!|Fg3xXDYYWmY%6BwSm^{?#S=C%FNl@o$ZgGmXXtivF1n0P0+24M=P^BvK2Q4fopUD3#2#<7NQ}G@Q%j11bI|!Fzt^tNkqb)ybJSS@+r)7ya;T%kin#Fcn0iWfb_3cY}t$XujXdm-LI_Jy7l{Dw60&tBqFy9EW2MfO%X3bVF3dz=WayXdTMUd*3^tp(yqIg8NX8qFK;+@xr!spyO02q_yqdcq|76cY*=1Va_wiCk?wmJPBT$fMdebc+3N%PaHxw-#OXks4rQ^v&3>Llg_1H5M|B)12ap5xRM-W!v&l=^dfO;v`%(?_Q<;HNU!6K9Pxig}0Ij*4iJDA%C+!x%sK-D$!tfBsAQRZ09cN^bs4si|r7y{*ZgC|%71Ff36BvM+-rU(vKNTG>R%MC34Xe$UKR3l@5N58M?xWQ9MNk*4`vNhzSxuizCglTZs$bV~d3no7(vaT%blZ-Zm7yy4=!z4R!A$fb*1inO2}EpQQiH@Xba9SB5y&_21g2c8shsXNR&)?fX9YA`Hyn`AY?T#VQ|e;S|At-aHa+Zh92l$$>DxDls+jii+x6RGv-I#FD=X;3O88%<N}d>*{`0G6<7CXOWDUn7v)x6QTWx%foV}d*J6w02GzRC~`O<uxI{p4A-FB<|U0%tXiKv|{?YpGhoY!6XSrexD;zak^uK3xMEsb=2w{1jO26J14*wAGd-)+l{?yr`Zii#;wVCL!D1u}>d$#I6gYnrN~F6<t;mfE^M6K8wooJWsu<YwAr5V+{b`hbXDS9RaqF}T07dQp+-kdW{mm;(bxvSAz4Ng8CG+cGbcOnSlqVcP5Xvn}I(<}4X$dHShPBo&v6E@l37$JV-Kt^X^%8(R#NxI7CW6DA4jneLmbTYr`bj{ya%vMQDAiAGnZi~fq8&%24rxXfj=?$8^*&bqTv02ZZlD-*x~7$%Jd9FS1J<u=c3PTO~5|5rafYHrt>vn31>)~hRhAvf&@O8xh?QucZ_Y2Z(6$q_bp`>sd1b}gmkFwNJ!dtDpS%dH<1MtPfUA}03TtPK%iq!=(@&Y?3%Y&jPy-b)JTZFK6%H9F)+-ELsk`rTDmn^obnB5Pi}y4^KHCNvtz_(<`n)Q+u(vj+t__4Y_8(DhnM#TT=}05P>~@IcNMmKWBwhIFQGB59Jhtq<d#4T(ImE2W;;ZoVfqk!qj|^}3!W)u_}|C{Hz*8kVV!Ud-G`8m&~Yy}LSIwwO4h)*ZK+KmJo?*zHEHeY?ce$udftnsbSs4N=@F^QNGHl+|ncme`rh(BRy1>-su~GOV*kiqz{6!eA8dM_fZgqEpxCej|3d4^2GGNSUcrDA2Q1j-_MEDzPfAEA}$kJh_fEx4Ra@$y&N=_-EOSRbkjObWxVM(j{`Hgzf?+(jd8?+L<6g)Hz9uY$PG+nSzu@65PK1a<?wCwqM-Fbdy(eOF3^+@B*n;A^7)4yfrg}W5*9+GRcNs{|JOJKqL&`+Ic6dJ6{Ml<Yx^+f~Eoz65v3jStI+IJI-xX*A3sbOkPcHsJ{Cf{r122rv8TAwiA0`Tql;y8^WxF!Rf;UPTG2Bb9UFBu3;@=Gzx|Rq{_Kuk|y#-m<!|^QJ}!BE^eut>upy|nC0AGsR~g<jw!mu#0n@EE3g4OBpt8HMW*p1f`HHRa8hBRKwm`#W#iCpD;SK{+DzgY8dyUEH#l|vjyEE+7?hY9Mi3~c2c*=#BIc3WY}k`)9>+!VP)qY3*b<}-80jgW+Oz+biEV@WD%Od9oKroBXFU*31Ot<uY-*MZlcItKDCs`Qtp@G$X5jt<gpyi}ly;X&8|AuQ;Lv+4*gz^NAgB6KmdKXW|IC}eK}b#4qWIk`7K?>_^VFuk*(A0a%2CV30i}UTQ^wBeOuKoLiy8Typ4V?nm(QI2Q!@cI($J*RqU%wSk2C=_wGWi*RlEvMziDAOOIs|KNrhH8s`Db_S5#CaM3U9HNK=MnPol5d+90}$pVm<#(Mhk2+9&BVA-o141SJnNq=|`%=b;e>b9oOSo@QcaCU4E4L$C@a<ADMqzaPVgi3N*_`M~`kP##dwS(_>Q1wmvmnVpnB)^YLa*@_%YJ}-k63YZaOATf~2K!ge-3<!e70MdOf7AOp0<WZjH%Fb0`n!Jr|Rwxhd@IW*a2PwT<e&O%_Q5X5i*pt8lR_G!|z6yPgOsAzo{#WhXbz|^Csos8hJqwlhs|pT@IEI(xW@Pmt5p|ieBtZc~!bJiZ3`Tk?l~o2r0tgY71R=o#d<ovOOqonH0WElx=8+aaq6Nr^D98(q_nI3}C`$7|d00j<%_BlYqru{W4yI$lBT-OMm)I~UkqJPWIwMPi2GCRdM|!YMmFj64qG0UPQIU8(68eKzWu;0*J<!{zPURzvDjkSQMI|NmC|^~95ClYo6|d6>@n8@dEC>w+QKNYf42?#kiLhhgSbRYVLWR?@Oel<Us={lZf&(w@PP!~2)=`}Fo+xG3dmRQU!385>N(rLN1G$8R1bfQj!DJETV`wxQ4dVh)Q}yxCz-z#luS!1}5z3CuLnmoMu}~Ng{;3LO*=%-Ub8;!Mg%zp2IV@4)wcx3q7w|XX(ndEPi^4t=R!YwhTZNCN*^zubj~8K88j9C_Gy27xmK{!q*I~gFX<Hmc2EiC(tlxS^$HHRcfHM5JTn|Sa#k57xg#|t=s#J+G6-_1j$YND05gJBA)A@4GYwMAgS`R{3b968d%W5<j5)m2=2V~6Hfe$H{N{*%K)aNmfk|qfO$Vf4S=y(_m1}|>QJt}=Q*GpTMBR@DWkntEVf(R{A=!YS~5r;U(kPZ258=Nj|<cm1fg8(0pBqUfw8qJd-P9TCNw(>=X(_rO$u&O5kDS^@0Tpk=muV+Wa<>SwzL4=EtHO8DnACiItqXc>Z&Gizdge;u}BbIm|@$ZqT9*SByEj*wRV5R&@=)nS`(+h&|9KX<sUIGS(^8h6r#Zmgg1cYe<FT2n|rU`W#=aE)tg9cE92f_m=A|*TpFmQvL2o=Ph6{p8RrkkxYaNNAk=CuxT+ytI)GQU1J6i9)r(}6gT;^0DRSU47hLL)6K5aROQ0u~#}0uKrf7v&Zo6k=no<+^+<yB$#SeH0A_Ms1@@caU+AVM!Sm1s0p9ky5htMC`F5h!-gcjDUzX?_rUi%!=SaVLP2p2bTkFMJWf;ib@WY6^K<B+KIH&NvcwEB2~30feo~1u@%%xl%ER|PXeFJf!dYe?C$d<cC*>61KbYoQ!HW*9FIzvqRheslmMSED2&v@ia-Iv!wQw)vQbUY1Eq!BZ9}~MFj{&Hix=_oMGqDc3l=b3(1;*fKvh&c4~iKIQW%cMxqxtixBzl17nm#b;Gip4rd_E~<oNYyB#wHbSFs>^FM<XQP*$Qu5v8+01vXM@%vm*}!X-Y$LIn8WL=iv`5i~k!p|wCom1L;k@E#>1voedl_gLdpmzqIbZJ77~w~;Eb!$w8IdkPMhlwe_5cw987K?yQ05vD|`R4AINp$Asva2VZQtwUgqFeQuR*!1j54Z}g<ML-Syf*uJR&+|w}ik@n)Zm>^!@Om7sp{eO~o-GHJd<w&0oWyvTvbr#!Xr9Xfu<~Rgs8lMwDv<JV;V=-Nb|6qq&U>%Z!CX)dCg+k^KA7W0=zK&zE>A+Bm=CabDF6e^Q-TMGFvu{*h*;01?gp}+N~^Y%@;d16b$45i=t02&7bF1eLxYWj1QPIh4hsbEB#?>-#J0dc1yfLHG!%^mY9@64jCmE8y{&AhE;GXB6064QB$+>xDP+P4N$u!zD}-TrwYRx72fa=OLNpcPGF!K7P+iB=A*)88rDk61S~4i0%@wJ~G2#fdSG%vfUz*M_(`5Q)MvaHn2Ti%TE22!~QqJtlnXYQO2%`syb62^anR^2I2^+ZWUhTbFW9!{=VN4@AfCnH9o9rO$Q*nL^_Hq9rFy0fu10)83H26~Xl>#t;13!82wB_b!F9)*nsASeTQmF_40098AKmZ&XoC)O7cr=<PdY*V6v>}Pq%MazVKq(v*f;vbt)F6WZ!2k?EAOHXWswRjeLX3FmJXad_buvAUTmU2+FDtkzrbyC(v!{0iG9&yYvTM;OD;%=-2fm_Heg>pV@t>tc(zr~CNhd@?c3oYld^vx?9uy`Lh?$x)otXh`gKEFR6Mc%rHRm4OfPiJqh%gOeV<X00Cy-*-&<zBXD8oI>Iq4*Qxo80%vV#-Sc25AE9@XN9v-{7n@QQ^L0Xf8nm#hk4h-_obJiVs8KU*bZCjf=hpcunbwQn~j$MyUSg|2TApLCqxhAcM@+rn823E-VUBv9)3x_iJock}{@{ZI0&x2ua1A%X|ejEJHajvUN0D7FcKfqO(FC_cuPO}oZwjDnv-qz-^u2?J-jAglJ%{re(=F1J%4KZ`>|{#5aEZp?=n{hk$Y9#BmLM^8tz!A5O)2ta~8oq>ich6c_S4s;CX@UFp<qGrmp;2?YE-<AlWJ7A%_v<?cY$vk?-uF*@(Od06nneZS)x-_Q2zdP2Q#W9K*kqO>I75M22KUt@^RvL8RGkUxvT_m+3y%)CB!$|tgn1WVh!Y?FQo{(C3*@%k3NEBriYprALVSdL81DMGV&U_=`j=MPe4|SqDV5t*bntwE$;p33>t(t0k-?$DK<}Rai-^u~i315asB~I!Kk2{zRmc%2yu(O1G^o1Y;<~Z9E=~J8&vtIU3@legO0I>}Fxs7nQ7Q{W)jp%A6PrWJ?sA9$KXx{62_B{WwqPfB{vr{fT1tnfMa<0h02;cPe*&!8lp7weGt2Wjlj`>s+erx}?zd$URou6Q9I`#%dnWx5;9yPPDx=$NuvC}d>_gf{J^Sz7Uxh8Q~tN$^5Ii@{k`-Wk9A>YTI&86J(7q>#baK3NwYPjcijdu<hUu9}B$h6%mm%pz=Qc=`TnO;DBCYx)gOxXl6jG*t@otf<{;b$kuAhUf8`zF0q<zGJCnDsD2tb$3}O?ITJ6P<K4R$e%?QZs}Nd>Jk8v4MSD{60|klNp}Q4rlNI{tX&H1=rav<Eu)3V^B}*QS21`?QD>tr$aYfB+#;BQyREsBXMCN7h3JH2A3Mc{-)xZubi861eTuPQa-VPlW30K8FPX?2QEt+*P|QE`5lyFWZ)c8wNmoYl>&i8P=UO{KLOii_PWL?^43x3P1M+;rSeQZuRdj;ij1C@hG?AL>@94h=e0_X)0beRxt9f;Ao`tpH}?rT``xRD2WvU7O*l%ne{rZpk5!=KG#HXKR`;y6TFg;qZj3$5JlD%7*b1=BvfJ+2R}EV{)F7Zi(Xs;(pEFG+1PLc<`w2;{;gy4C8Jh6Vip-&aU3tPL{};2DDJU*CzjJ?prVfTt>PI8;{@60yxsL|Q(0+8|r={?=md#r!SB!}hgdNaI_wP#8NtuEUywz1>!8<4@XWJTwXv6<f*$gihC4GqD+`?@pOq-4WcyBeOan`Q70sS{*2j_^v$*S*GUda)8<BGjje47{B>3hDIwa`L$lW>og!4Ovb@RwJa?tHe)E(6*12o@gfWH%?XB<gi5dw?3N=EQo!!(XdDd}1k&@?Y1K1eTNy+9nu>E-4H~>~HvJt<b6D+}s&zP>jTK6e>3DaC+8D4O7vxF(!*yUO88z3@I@WbT_4^MJ)9~T+ktY*2<`6&631&#~U6Q$I?9*)~?S<#w*MAr&(eke*+iPwn}HkeQC0-uBf#=wI$mNJ&DDPK>{IAcm^|$W=43qxuKCgcea<e;2r#X1OO2SF%Y?TF_Ny--@VCW?8UzwF*@qBx9ZoNZAvJU&4UCWiozXA@VY^u!1v$K2S5rr_?dixQQ>a@#5iW5@3nJr_!oedUeNtj<{PimMcf3>j+(2?yRoxQ{gxYBg_b>CEvPyh1=e-|`)mOon&Q?s$J}V5QndfLOIJCJYiZHHBfO~Ps~T<|wW6dXZ?)gkkSWA&`Wg$$yyc@8Xw)58wLK^t<}F)@J*+b6qNkic?Nt3~t5x&gJOZTk=H~7V$z&CC(M}Y$la6zGHAo)j^Hp1HC_|x4wamg*C~ZXVLwydAtxA;y4x<FXVHa_N`TE3VnW<hHFban#+FSV)FX`iTwLmt=cA|j|>K?A+b;&nGbOgsY_ul^BP2kN9AzNADX+N_}n&jDDV491`gQ0H|hD&v2ru|4!Y1bp79gc57I^X-n5B=R2MME0*EWDp)H6pM*@STb20Ia_iX9~v$u(SfU)RxZHMD&dbrGbKjG$wQ#^jM`3zk+vgP6JG|{tVq;YBiT1euYpdL}9L}!q+j7H7knMtN2d9r8ZR9jd*rK(P|$6Jun~mJ`ysPM-p+Ps9-PiM;=n=S|A=irN`1~sZ^6-F>csw4Qa(kB#)o6>@=}(`r`rv5}+j_KDxKil?c8w+I!2756!JW-v-%e&h%F&;W|Z_ba`AxXSvLE1_2`5A==x>6lt1^>xTA*u@^La3M1AuFw)f0u9z4NuovW!0AY_s(J-+RQHDy)Q_ih^4A8i;xM-pw1*&PSpw%FXJbg!dxf2|#fSX0=*}%SmDuNY`NiZny393PLyIosWqWm3DqwPNJz+)mw&3yTh0g{71iQ{PQYoikEwL2IxGmZ2&*n!^RV>q=9ao$k+hpCwuA@vSDleVtw?z3V4KsMd1ahE=J`-yEZvk0prB{PVvS))Jf(0j>Ay$13!WbRPktVAqb%<jVga~1}-R2&%cvYpo_av@2Y8bHtPa`n72%n5b;B;>3Bs#{Y9R8h~lKvWHun^&lSfaFO^N7b!Us+Y1l!wc1y106A@9KMR)&w+fs$x5&G(LQ42z@0_rCNHDW@i0XjsF=W0z5y&PNt@10MP9}@!hl1A>bJlSVnG<qDGl+fSHQEw5Z~fDxi3sSb9_y?cV30(<8{Jb_Nb=eRhL)fuT_6=E9fU8<=!}MwJ%x@UJ7z(eQR+hFn8P1M_2sq{i_V`g-Zz^AbRHb=Fe=V5cJ`}%Y0p|5K9YcUw6e<KQESl7jmHqO$g%z-XQOrPF>~@88nsFa=S~WV$#8E7IbP}hj7XmR~(&lU?*V!VIWid$_p=sX}ysa5`5+jzd?JG>_|_(fvvA27N&_*Jog4RvH=o{L#P-}MNaCA`m_i^F%7H?=Ad^}vX6f!w{dAH`URiEUAYQ&JTc|9(A!|5+&c89HheKHfYYf~Y#e3}D0R@M-<2!HrkYlZP7${Sj@T{fEG^0U&R4G5`@d@_*sBS|9#}_UYBZXRpdwxM@Iz(>A?KMQkBQvC*zdVuD_jJ00z1DYh?u6TxSMaH967&-eVx?gP)_vpuayvDtA<UN%ov#48cx7kUxmVJiXS{k`i_IkeJ0mPUtGw~$76jr*TUx_4Mz~QucP*tLuj&8`ad#^8@$!)5pvHkL7+E+@2sanU|T1j&LmKpHi2`wHhTS>$A%dV{=zPkQge(V1u32Evi6no;B&xY2ir&Lz;0XuY0cUQ{kN`Es#F}A6L8K+N-a&U=fAneiVa1rCFqlHe@rGd|A}Seq)_4dr7O8r7U02Uw_%-;ccbR+;aJ1A9S)~^x{uKBR4vhuKe5*!+ga!TTB63#X@&~iRk0E+huW59PgpIJW7D~yjArI)n&_7YH+epZC?Olz@g`vT%L0czOWi-b0T7I&?eX?8m*P5Z$G|j>8d@}>8%b3^7N{PUU8^ifH3duRo^yy~(C8p4GN2k4+ln?0+rpM<6y~ljdA=sSgTcCzp6DCmsFxiEVhl%X3~#2M<UDAEGAIm!6PiK!<%-?{O+7eO=YlW3R%ASLC@K4%6=5~?It00;WbdFY<T(JKSNTSf@3)Eq*mf}<ATJ56i+JGlrb%W(;&NzwGGABFL;OGun&v|hPqUX5Py@{Sv$?)8+$7ERB28;25{wi|J+RB&=k$B-tV)j8`<!%7VO|o@fy;ejKz=&Q6-Wbk#a+WtoSTf|b!EL{Rx(~`0!ZP3*IrOY*I5maR@n*LzTfz=YC1^-PNqHKqw4PpG-cpF^5U23#KQhAmC2fsuki@MYZvHj0<{%kMV$$+>M^+x@0PXyahG)!g(a9T2O16einL~1QV7<^L?TeYeo5HY2*e8S*ooG|BLB^==<%qBiDD0%d0woRNe{Ty_Z9mTzJNp+E%9u1ZE{l<&Q-`j-;O*<xA~1B>-M_1J;jF)f;y-didtty>t;udG*Cg4ZDKSc3AtCU99{xVuE{^0@5fuUmZf+f;}n5u19ss=;8#v=kf5O**MLT$v8D<8kX^#kMu2?s=W9|v1rFQ~BS~s9dNak+?A&SS%@>DGxp}4|QU~ssXj<FMo)8-YWv94@xGMSq?k%et3Uev8kff_BdIlv-LT6N>jt<SnMhjkMZK+UalV0P3kJWkcbU@RGY(S;ix+nFs0gc8hkw1t)3Ke&YGwUKyM7D7#Tr}vtw1WR;764w`+Kh!y^4(bqcd1MNs{ab0FLbe0#y(>66gXxYdN@{<rxT){O0{9xe*ZGBt@_JXwS6kNYh(CDDX4i*r>ZWb5fHnjB^)$?$L-Zi7qV27dAqvjxW(vSb0AL$KNT8BwJTAfqdF^@43JzYW{1=xE6SD98iBG3WNETesbCh$!|)KkJAa33-#9jOga$&TEGUiolcV|0BB}~E30{w#nk*pOJ76(U6mlNfvn+XEP|Xbb=!!L<I1>f+kqGz7i#1q)kA(>tZ=ShD>;ZxK06|e=S{7*1$d`t>s4;!9aNE`3BT0ewk&u3o&eQHL`IbE$lXae{cAbFWDRkDcK<_ge1Q4d^J$vpgc%PE(u$1KY3QEA9j+MKi)J>Nxf5VT^w3=ZOjx)#?9C<KssKeYi9eY$iFc=P17wes+6_m67N@KXeI0gvKLGO_>5QM*I-M!8ey<mQ~e==4@Y{0|r7vX30aL`w}uZ5qH`inaayyJziUm8K&3I#0rt**I&J&>_B(~f@$`D!Z+ZB9mxMVpxz=BiLPSC>|5=#!c+c(KP{qE64fSCo8Fv?(~Tf-Tu(Z@ZuQl)#0*X#M+$k|kdaIMOq(D_|LHv!0^8Z9(uh4l<Kmos;)g5tu8SUWTh}(qWI`WM+eE@!(wAr%rF}(UcL%+)mo_WhRcA5tTSyWuW2!xSfN%FRxhhaR(blGE5tp54hn<*AGbA>j+fk6g}8Y6~INX`@f;rb89&V<v*jY|7Lq@D{Ah1;AgaPMZVk8@#`ER99$0S!1Gq-c=q1)S)*epwVCI+B4I*6D;b|jhZHY6MpU?*rX*(RJXEpstx$^Y1vcJpG?C^d=7ffsIo+gN;^rAUHH{>El*NvV^!?2@Z^H1bAVwcs5l4ck-E#{`3<YrOln#(-Gr*_mmFMje<J-m?U%JJ1xyjf${uf1<VlC5O)Wx?@#K|TSatHG$<<Vw4GD#lzr0gkHZ@dv{2!8$*7<&>R#`G;2q4D865UUaHGK>4tZEPKDu$lCxL#DJ4J0`j0<7Zik^=139uS$eOCthvEir(sS^WKVEDY5^_YhVH?<~{MW-U{Azq7lf@)t1`9qCa9`j16=^LTh9Pby|<$QXRkzZu&1l(9;tUG&;!bITG-gajv&+1s?=nXh~Fb*bX-S1-V&}iiTj+Vs?ZnWuipBEDc{|p}EkK2QEo=jOcuJ6R^eTNKowBwTdw#^>U?Wfn$9blNZ)NPCt*1&@u`R8d#y~B6${E({5H37YO7WH^6tA<~Lk|3XC#RbiKz3%LAh+PoC8f_k3EwfE=jj&6_JCTwp^l=bI1&u<>#K0JOij8H<fjLAr=A;BmZC;&>We&h5-V8@RiSG;8fPUVI^QgMQq$^&J4LEkv^7VoVStgi53ix_`siweP)5fwu&`1`W}gz)Z*Nn(fHT80lq4(lCR4b61@bpqsoSZmCyPvh6Iv5Z+Y7Pl%cSd73XsX3(>uISbDNE(2r!9AU$rbLc`Bzzo9LJ)V=fUP{lGB&6Ti&fP{ZXPD;(^q^n@zxyAyx3oYfUTw?9-=|b*DM?__`>XUWX144cvSSpn&OZAwN2A%<;#)sV-N8$0&|+UDE$bPgcL(k;Evt_PYnQ~H`_WH-I9(0WaA1PyL9=fykp6YmUp4qN8-W*o={9R2iD=;Ko%~J6RwefiqhE=JB|j`;ni7(cu2utd*AKx{`jO;{MG0i}4n(C8Dyp@^!iRM6G5Nxf&D{&_rx?lw2rsMrj}gl}^qt;X*;h%Bo4Xo!)U=zkJ4FdOa<#F8NzV#xampaiffS^WSMKNVG(mwqk71<=ao4}rpwT~Y^~sD3v}a<TNqhKR2cpspU0C-)Z;*-Hk(gvDl*_707#$6ak#|c=i_#lzq7$lS=njziN0ti;=1vb3aMX{t4;FjvcXs-8Yq%(X4=ti&@$rS|M~%KwND$^sYoS5X6ec9BczRuH)Vs;&*mWp6-m|KOTnFx3GYi>=^7rY4hldX;%Lmf@rvegKxV<Qq;5XjpW+nQv?2=?4;k<8z@60E}^>Vw)!}8edKf_$|iZfsj<WBT3b+JkYpya^MQOJX&GCWb)0W^I9Vs!SIh-gGQdDRMuU2i%baA|WAm$rcmq^?ryIe1GG?gmshK(_!AI+DSttdYuDwQu;QDXJQXW;ZQWZo22Asj`%_=E@p5+p5PRJ!=>-nTNFC#Mf#-2$D4)1uk_a7pmlhh^%z$vXq&OVqKbXxZ!JD@?Jmy0hZj<DF&0>Hakm=6wag%gYKYlMTfRVN=ZUjKZw_DEPh*SOX|=|;cVGgUrtX3BMqTAp!hk23L{uW?f%ioRul^Vu0+Vm2bzixTv3)Bv<dqe<Tj%rbrCPvJ2YW}-utu4F<&0nhEeXjbJpQgewQy@do4%B#&O!Sobsz?Q7Od84B?KnSe^9`JT^;gm_k#qLWuu~qY&6@5N*ZwcMYtzM)m?Ui5)GRsCH~YcO(%bw)@)_98R_JMjZqmjb0r{2HpovYgr-T#8xdqKaq|1G7pvQabIY<0}19vU;IqD1HI$;UnmP2&;^6^OiqXH*1r?aP-Y8b{U7;Dwi=O;xqm<bp6>I=G2b|dK?jEl*Dtj-kWQet%&Nt(?MKUreouj^;lQovQk>N<qXQn9rB!61TXg2mVmVB;tcRF>$OMn@>v4TkKA=64w=)?U7yZ6+k3$XMBlw^2>T7wA<>Z&h-JQsMp^S@K`C3*6_1}B?$P0JmWqoj9@ELp3$nR32>F<@gPbL@8eI`eJnbzt7)-4wLk+8Xu6rVL1Hr+O(!BLy+Mc|1H7)&8&t1(p5yNsLHr>H`Y+{6gtvKz^9n$!Sijh>)-1<mAnX~`weH&Y34u(7^PU30+95i!rSIv%;aN;@YPR43hNKs0=HO=oooosu<0pPX@#9BIMY=vew9aU%E8jBdQ(_XR}w=QH8M27r%RA|RnQF6}p2%~o&_4hu3GAc57?(F9fmxD?cZxHGy?dv23^05WY=U4K*)J9!cVFF>#1;G=y^a*1AbvCn+5^a9IN7AHxL$TBX_hm3<zm6AbZ8=?$3dYbA>O~Kf<bQr#EOVEkb{T)Eh-i*iuA8PRrTI7dI=J7GQ)UMjF)&lhDvl{4g4Ng|QrOO}uD^)!m?$UrL{yKAaAPn)<>ZYL1c`P~g0-sy8`*^#zRkdzMATbPQCNNm!#fm84v|EKRtFNWp;!UhkhFOz7HyW+zT$6zg#Ej7*s7f$>)c_$M431TjXSyFwrp_K4P%!X8;YM6=7Z_Dslh}-l)}weNg)8m-B#p>KhQdd3`t#EvjZ}b$>J$e)t!#*8+nG$|u}kU$S3g_HP#Tjp0pinOv?`OyX>mlV8dEQ|qUz->Ka=3!&j?PH@DMTQ9rVDx-!jmRb*~y?UcHxNSSXQ>3J#5`BY@+i(B;W2Z_Z@RW~6{T5mj<nJ$0;>wSRmmR0_xNy>&#};mr`Y!${v+$;c+y?tKcb8x_*dHqam(&C8m9T2I+$s}cP9!5f^Ya3Yal^fg7@p+58)084O1R;hP_VK|{DKSn7NtEn-wNSlMMY&Vi*8d$L*%rmr@4=K}=1(-ZXKQk0{ig4v(Vy}=C@xa0d*?Hr*#|WR!B@fVEPmh94b81-Yk}v{NT~GH}VrPA(PP&BF*k+!NX6;qAs=2TF;}R9M_S~9hLQb9u_Drx_d07^RrGM!lCTK58#BIG6Hl<dA?i<+3LZ1O<54ah)-QDO=Ph(P8i>`noCm)sfHv}&5V-PZg41*(HtK)foupELUsq~XlOHbc&4yv8a9u;6{XJuEkhq22eg2YIxN^*@*y6cv%e>$mGg6Yr`I<96B>YSzx?l1f+VQgYRY9uIctiw5g=S=t$`gl+hkBJ8=MZtp3ZLn&xqZ|OZ`XIy|T5=#&hGCT5n6q-2+b(KY(&o}*6_`gpQt(GqxJg45NMX}8oQOKn%4PxRtWdb@)etb&M@<FV?DhtW`Xhj9b^e0h3f?qv20=_N+~)#w45h8wyL|PEhPT*$z+j<~yT8Gxv+g(pm&gwNUsrSA;HQUhv;1cP?Z9rJ7I$NEw=jyn6mz}uLW<JxMG8%@-xw!S0ce`HDaRPddxC657p1<9gn~A549F@zp#Pp)JjnuEJ$+AU7&V!7*iM<p?bZ3C4{PSAJ5)Owpo~r>Z}Q8k^YO4jOVZjaj#vVz&slL<c^n%~v5D3UEkG?k3ju$xF<iF`2~v7JIc4!Mk6*bYb3^Ti2@l4K3Le-RXa)(p)LClPcfbOrKFL2h>BLk=)<#y#e+6VI>D7sb%RtjfxV<Y7T#dUeBxQ=5k(+h!8m_9iXN*w*=))f?>=V_ml+RKUYTyNsW?G#kW6K-K>%AT>69bc#l0|HKV=p6o8jLhQG$bwI0{hH07O@6n>CV|GqDX9WBJ)DEdilqoA6~CrBc^}G3Mt@Jtd8W-FWI|kXUuRtSkV3Jv!?a+am7{FqZ45t()U^c81SDnbqI^FRg9BS1Cu0JVcLm?cas2nEiVoJAq2aw?eDse>a3`7Fsn0tlZdAHN6lgpJ%F&Y%a8ZsP<1yw(f0d8;W5&FBs=w>i9c+ORtfj4@w&_9Pi-WpFo6+E)seGX-df4ekCO^nPjp&aoQS|!hY6`XAU83x$|74Sx$IBRMxJv~@kkf$uJPRL1b@wRG;?=Y+{J(io_=V=1Mf2GIN(k2Bc;pR?nJCF2_MGs)KifWk*jK)>yhaq6I6j(mk2LM-);9x_Z>fcNVezGk{V(4YYq5Ke<YQV5J_mZNj^a2|4~lcc`_t}Qt(QsuWfjPj?6cNhA(cg1+K6ZSRL2pSGyaOPlA3N$=FMO{AnhNn=+Nla0z6-RfW;muyqL95v8-*Dg<(b1n9;;|K9BT9G1~!l=+Y$V%QuD?(v2`{LXpqKWd^f0E3xLp9gl^urgJF7I9EUbnCiVi=SG*&@3QJ|F(|FERgD3IIJHS*oLqFk%w+J6yyGJ<Iqe<4~J|D708qocvbdmPxq-3U#A!+utit*Rj*R=R3%$a`{Eh6A7o~gA*8gdwsV)W=!wjZ!)8hCf9{w&i&tYkm!JRYpCXwkmzwhp8_3ouuKUcvGzlnp86}DqEE-lb^KDti29AShggpW{;4s;QW%#4jXl}C(P#X>Osc=I-4?!Cig=fexAzQlvwS2!EB4rS@+b>Tt+LK^#7sV5IVyR9G%V%twmRAdRc7Ozo0xe-ew}k2S1RD2v)~4xBGx-^V;ylR7X@H0)<K5po4vhZJZ1ByAuq4)%7LKk^BZ$8(o3a;uZ8cH}mb`ZxV6wGO@O>-?By)OO;)>Ygmd-+95G<qT^3AM9^E#q+4u0%h!eyBOl7`JWG#+elVj~E7f-1>8?%|`-ye#vuIgvq!v~p}7<*1)Du&-=M*XRHZI?(o*CDSs|5mnOwzZlLo=&)@j6<DWIPE%950wS-NiZXe+9R-B(3eAa7z;n$+Zuy_OZius!Lx-Q+?!5>X3LaoQvIXh?y-KD3Ia^?8E2gRC6Gm5V<&3Rb#>mD4bfiZx|GESgH8tCogY_~qnuF>M&^2SVrs)kG*^n5-ZHN|#82uvucqD=JK{?+=A4<77$~5v1TyA<Xaz+;xXItxlJVTKkU*mt72X3~&rR_x9tx?k<frk<<_{~%Xb)1s6hHAhO1q5U_c$f5dQ7W_i0_2kBNgs&DN!^3p>+{g}iY223)^l?%+u15o0&3H&*0qo=j|muV99hJiR?8z$etMLDy7F_VZ7Bti?6n^O{IFGPkE2$UOdI~W83bWJfKVN;y3+Zh6u-2CpbabE_X%E~BR#>tL-NPJt9J!K&gAWbyaw)AZRlh7)nk%s^)G8-&36*jX>-+TJ-=j6JmI7MNp}0R7~O(eCXoV*$?wSFKL#z5>h{pPL%7Na%;K&+B%Y49mf21!j4_C*t)oRLF)=#4(Y`n`6wjD&cM80PkV(K{6Me_bWtkX=CL^u$Dmh%XvNUrxi4T#Kg(zz4T&=t2^s8jTxtr7DnmpS<^bfDP?IbGY>jrZm;8V9X_%@rpeW8SzRX}Sby&t`R5x0xIE{=+H^Ysp0*TWgSNCRm4F>S-k6_b#h0gGOPim0)G38D{&PQN~~NmPdLy5jR<8woz-DE=yc`6s>gOj<CwsQU69x(uDZ-uxHU`EMv(&gX@9DCXeafauMs8EZZDDR&1bGa*v85yb)K+)itp)WpxDeCk0mR_yUU72AJrQ2d%Y`5!|J5X7Hty<|HlsxCF%4oL20^xYVT!*a>J)(YvRQ}G~u*Myx=S4TJ>l2x?Ye&7^LcDDe=0wN^4FgPR@Bzx<S+(H{O>o%%xFa?yaI~2JyhgVyXyq;`T*CcYpt|}So!?|l3kx*#nE+-^x16&(CVktmcgELaO=OzITgzGC%g+}+Y4Y=6`Fh=Ja2!gIg*j^>V$d3m*r90=$ITP9^SA(IT`pgY}FddVMtF2vY(?GJ4{|A@g2@~!xrPP>Vc`nou;={BV?}aJA(}dT5roESldaw0<D-$+9PDU|h4Nk9uN_d%&G*%mZ0VZqk6vJL#{Ot`BKWr}OnXw`9jA9t!h=J1Pm6NvBAC2R$x+>Y6?AyjHifzcbF#+<fx-`tZ$D@aM1TZlu^Q6$@&a?x6$E~VXvc#cVaxzHx%!A6}!7Jq_(CarNAa_Z+M3(X)dDrZX>Rtb+gnaL$=(Ff3J1+!8tgniTz{NHIjTJtDvZ|?GOG%j3DS>FnC4|YU4fVx<Y;&fEjWNpg+e#sH0F4AlvSK>-L~qIjy^&rxuuRt4)a{c7N`%4oz_tRtwlVcUj8{y=R1(8D=QB#yNJ<!4x)f3SB3Tt5!YWj@+<lfa&nF7F@oG8liZEZpOSnx=O3}Q)pCZc~-aafRIf{WYH0$tG9i^*d;=tiA7Tw>h0Us|!0nsBIj777atnHWTn^ZVxVsZMlaS~g4<!+3TW-TN%S)z4G=2m<$Gx^-ut0!Nt`jkxD;(A`pj$yl0Qq&u{F6dHIobNlB20D-$fBeIN_NE+LgH<_L+Z-BP=WiC*<&2VN9yv7l{FI-j9kOfkXpqO}KL=#fVkNG(e1ZIAJV}(d3h47p?%VrPvK<1B7luScW-;xt5=pj;yGhdEPR|c?_arcHY-AXKln7V=nbfF&#p&S2kj*H2<E0P%%=M4%s@lJm<B>b2qH+bAcJ*Ou#9NY_s0S?EaS94b#y|gmmSw2J<0<XEU~f0GM@Q_tz~_P%p_{VF5)2TSaFLY^AIa@?{*S<6-4Y!+FWn$KTV7}5U@%;+ZxR@rMn~+xvbGawcY$2Dgp4r39U3dr@Yw;UkT?0>m1@X5L6>E(D#8k=$aW%b=H4KQVGTZib}``ObKcnB<b%4D=rdu7Zy)oqRcZUP*Z|<O39vpJ{H*XB(`6Pa!%KHXp^A$4lt5>+Jd*ELolKZGfs;=B<wRZ3{|suDSSWn88g-&Ptf}x4ri+8^1}@53Os)d9AqXD<sU*i5EbLf}1K)b~>5Xf_gFFdg^6bE0fMAZ0`+?;_q`v)q4^HL0p)e$#OFJt3mlH7D&M8Dmgk8V9X4v|>`v0;C9jbPD&8l%lvZ8Eb{Izu)Alol8iTjJ><-7XWWUk0^7lAks*lVd5$k+I>?TL4U8)WW06XM6d<y<tC!FBSWbpw{Uxo{E)tyARkS!MH*qb+A;m<m0Bgj2}Eu#J)hY~HBZ2^#_1XDJ!gS#R6Y0*LX8lI^Z@e%5XZ84mqc1~@lipEL?EbDI#VCrXpuH$%8RAv&S)gp}+P7k-7$ro$@?cA?uk<oK_3r%@gOlU~|Ah6}K4o)7s|Js&Z~rT4fxbe1q?ZWxWTDaR@_+j<5|BhhWDi5TV$iY(R5JHOIMm$p+R)Xbj%4TStoT}Sq0F1pOV_E2*X-7&=?7G$ZB%Coq5$STUhW*^0$C{aEMuZW}lpe?66P@-MC;Fd;&t2O=G^$ZY=j!LmHm<)?p^Lb2eQN$|D($hvpmM@{5h~<>xnM_MRi+tb)J(7`uhU)9W+h+I3utlXNEohZ8Y5I+^vfuwq;+veYRhbMRlb6lge9<Ygdy6Ba0!N!EQD0TdDFjdsql$5dK|oTmxRw4owe(g3;X+nTh-z~5saaU@kpFxC37*kN)u8VgR?1b}e8K3z(&=UQa7U0sS0C(nJ+z03i(Zc;89wL|LWsVE_DSmbzl)se1KIWp5@@6Ygq;oWSUjAnEfxQbyp1VO8$O-#Ys)R_T!8qJc81hatkH?LWdf~}Qth;}MElXdu|5`M19o7s-Rf8FBwOA)ibq*MN?JF*jR^&StaDgKFhvb@{QzktHwyKsBo=Q)+o_5j3_?Cl1kj|yWdEFH;4jhZPwlTS7O<{vCiI*`;Uf~qSFHrk0w(Gs1)+bZfZdS(aHs>gmH4la?I;7^TaRh*Hzy3?vEPs0T6*2cU}0XYC(tyEo){tv>+9-Hvgo=EsR`nfq3oSO)Db1|47zAG221IaE!y*aO-ZG?mj=4jD3vu{PX&P`ztc2VrK-BT0U)U^jl-KI_fy>E(h?T~M*LYWO@Jeg=C`dBlI%||H%vpzQQPt8qM}T!=MxX_wM*#waCf$=vfX^(7RA+)3YvUZnGYNGbao>5&2<I*rof>Gm}g}S_xf>vbFP$%W7|4WH1#878&A%X+t&<H3j^eScbg(TqAVs7(OXSfOt&(hWJ8uMdJ;Ze3LkMBW)IEf67fIT5RY+OtCDsOFg+)O5r2N3j~SLHzhwgiV=%Muj=&Agp@d~N+QDDs1UQWDa0AJ%#<0J9UcV}=DQ>xBam2*izx2rL<SPZU(&7+pl`-vr7|X84-1t;!-!Zn+cVKA%sGAxqPEIH)qD=fdN6`St0erS2JJ*Ib3KtZF9~L^Z)G20KCBV~3vojJnq39fbR(l}iB5_6xvIqNH8vz2+s<o<Tq{zyv_ECdkw69aW?FKlBUp3EFGqvwrnTH<iijhNk?kGKC8aT=Tr*|G4Lh8Xl|Ile=+RZ^9kG>Ci#G8W$z3GjgaN3R|&kE!GQI)#hn0_S2KBH#Hi$zsO&t%FXl($;nTgpC`geWZGJxMhiID!lRid}_QvxLW36gcuV+(}n!YH)ykyJg8}rw2`hv?RKda0!KsIYI;7_|<9wp8=d1)>@UL>vy8B?lz3ohvo!2QWe2{W!z!`pih_vEsoegH9LK7VuX{OO!_MbNl<Qi84yqpjo~?jCW$S7_ne2VyR|ap66oo#-SYaSm=27D5wW=^e7!vN;RCD-dBp@p%n(M8m&<~f%t)NRpWH=^P@QlYxuHvdZph3&5fpy;pKB6rmBt}V*sNig<=PbA`V;3QdK)=1T`q-2jeafD&Y;EiaIjtWv;{F<=po1Z<f{1}^P|RT>QBHCv$n+5QB|XqzH4F@WBq!Q_70X=v1tzVTB)kXpCmbOOGL1grJ*jJO;3_Rq7L9NEHVLJ3&@LfLsgCV3b6hxMF_sZ8NUWX3r<zbGBS~>M2DjN|7I12jNeXCz=xMmIP2Qz8zEY7PEk1g_RjK(ajP>t$$y2lV{WDPEfiVkAw|X_Huj?=MN9X;oWO(#LQ#m$FR+UI-_?nDtrZigc3mC9*GYp|9-e~GUXMf;W#-#gfTO8G(^sT>_M*|--`i3ZtH+QUF3%&jRdvpE?#P_PK4c+F)|J1Dy=NNqxp4*#CAuwF7G%G35nomqMXq`LORy2RCy3sKJua06yUP#O<7{W{B1I_o6u^neQVac1w`N{>uS=5)`fZ_J-S;x!8bSDTLG|8;_<+bD6>K_`k$Qdp2At!>j&&3po->y*%TbQhHCm84FVAgCaXD9rcd%~iD_{<|J`UVfUj;2D?NvMNs0NB{Ls(2cV~M@B6RK4Z^)&vY6HMzChANmwkTiV3{^%Wm-A|GZhlB#!jZ3&c4TBQAki#TlaTN&9p=ACW-RrrmC4fm0DkP@7Og5Gv&L>JiCx-w^=Ow>Q&Dw|kH?Ue&0u8f~2(UJ}vGBgEOZ>%sU8JB6`V=+oa>nldJMeXEY?_oA_2$vb6@y4mQXblG2~^)mNRBmFBx*)?NsW6`EVxrwbi1~s`?hnx8GIJyaDHFeUmz&*ut}_O&C~j52dCi=c!PM?zQ;aED2^>PJc)x>wqXNbv(GV~pz9FxZru#C015Gr_yrhmYyfNYa#}c5j1NYItpxFsDWc=v73<wiKt7rEo5ns0M|g5z1E?9D)TjykosQStpXMLW;z>Mj=OXA$IFX&_HG9c=Q|niWfiz+eWFoG9NOZUXNHpr6auWWTewg%RzUdRZN(|bL{5GV@!+Nz`7=URg$qx0ld$kx;Xv$;G9!nSLX74?gP)8|YQB=rpf&3hxK@oas5i_}n?Q~m?_^8Ue(v=v<ID5pbC`pL)<#);SttexUXft5w3^Sl{f0NM~`iN%{%Z}}|{0iCGy147Uu~Iw>X638ZIl+4J@Y}z_vv%Oc+KbYtUmPpFvPx*Rg_Px-%fUr<{G-(M37RW+5Ai(<#3|rRf$rsvuF!xGS?u0kLCYow2)2md`=e%j2H^Jg_Tp1A5E%F3!-TFoZ>NqfXKlpD&AuW3DQ|HHc6mmgrQv13nIdEN_q@X_TIUu#tePi)*d6PQ71{2WU(hKM(#K_G#@|@^lr6F=aX!<|7%`VEbb#q~a?1z4uV2ZD!jIm(eufTG%+rz6PZpGH6I2cuN1P53HR(Bf;8@__5Z8*0%;Oe%tytgRRTXsSU3uXL7rDcC=ppg&ke-5%e)uakXh(vyMkeCYFND)X9AaxCqSHbO${O*vbPUpvNbFAE)O%CXjvMhwTB2EvMCAz+p=RMZ&*A2+DWy_<@>^w&=phtO)kR^9MQK5q$Q?)u7lb9TF~$F;D`DbK={^aQu%_ax7)YM8Vbg@bM=Q@$t^>C-5!-wRw}(2@L;2GgkxbN(#z!&u_sNP9vKkM!p^n@maU=!|0u)x4Q6}2aN&!-gll<Q;vz%bBwjjRr4GniMRvMWk9s;4s+7*{X+=N4=dj*~9SQLGrjOoq`FX!FT1AQSaNq(>J_$QtY>J-%MS)(sh1OG$STChYP!c5r`PY18}RGcOSO%^fG;SHF+qC2lMjV21{zXWl?M5@;aaux@uKVUWU+$;ZfG^3($k{kKr+|tT)(LwPWkV<UX91bi)NzgyjgV02@R9kO8P+J*E#KUStxgc{jn5c^idrCr?F6#T?NdU|*AR1|^ipNug?!~V`_k@$RIMmLQeemf3HAYa1M~$hHIeb>am-`)mf1oWW28sa`Lh^2HX%N?bze6Ezkyt5ZjHH<ThLwClxv-+5NvT>V5*rqvpYadX8j8-Ur^V>TVV&>82y8|Q$Hm?xKc6-pW|VhOsV4c`C#+UB@aX5_qg4j+4rKw&RVwwty14LO&`Y>O41BuC^b!sQ1LyS=tYl%zWYKwa0)c5v!-Nw!6^?VlX<;A$&2}>LStgI2RN6QgD|d}x3@`j)_J!8BHE9b}rA;y%omC`&kxQQiNmG#RHZZ<+&EYb`UCGUfwVy-fkZ&!d=gDnjpDXEr2%%GQvj?O+R_jwzZvm~BPb2guU|S^G8Gm&WmoU27+-pf|L5_{z+zm^Su!grV?nE~;;+5;xl{8YSlAD<@gt`_yVGkg2@+bN9Wb_$BW5@@cE@yOB-p?+JY9UaUE8J6N5aY;JZ=h`^w;{mbF{Fl*rgLVwL)8^7>Fk!HB)#>wCuF-3#tHG&hF3EVH)}<2MBROk{>=-L&7p=$G8F65jsxRQ5WYH>R9ZDSmWPmMFTDCi!d6JtJ?)nq%pg>-MTq(W>Wt4YM}Cp0zQ`z5HE3)E#b86BQSaEbg1tlp#z$Dh)?M70eG)YHcf2Cdo$V5ZxU-V?t>m<-vPFKr4GQ#4wv@c%T;{;#syv4!7#{?5V0BC5<sYbM65Pjk)!lbSHznoVh;bJl!ez@*VLaW_SMYY=+$x2fJZ<iFa-zK2<!c3yk@;#swN+Z19W#2f9n%4}B%1f+S66$|Ol)79zCmuz&h2raujIXhS;xNDsBUg2!KSc%<ZDe2fC$D{7{^qsjAbDKVO4ahPKm*|X}&{WrxT$8`Gx3mS=rc2wb_hE$?X8&@dqg)Zn!IKP(Cy;P=Xr=bPR2#dJlc)nnLj?PWXU2XBb0uw4{RfIYb5(Ks&)!+y}{3(N>tDAB)t-v&|x-vm<@e5@w{+UPE$W>WfTbrew|OIPy9y3$8TLUCn)JU>Nl2Z60q#VhpsLE|eKUPS`l5t<-EOM2IK4cEl$ZgfE|2gJLaPR=M%AWWro&HisCvOa(MqvEHofj~-ZRXRAV|ieEL7gjy7Bx++f^$KFN97OQ&Mki+a)g(Ii15b|VGBVfIVn^WRbV_Myoq3-U(3lh>k3ro>ARIt1KkXO<I0X2g^TPs0ryowdg+_R@5_)8c@DE84T%gF6pmyD^})Zh$UsH05ts06H<&Vv2q4WR}bX91_rL)H*1%wLevX6^F7hJ#n6;H_JbuKr|`qYJ-Q<Xdn?<VP1q?uS5RqK#diJ9pgy0JGX_t=P%*5j&xr4y>P&{#@ER^JY?{3uF#2ovTH&!7>6+y0J&bG~C|@bN^!1sv_zbbK6UEK{TSEDVXfVP{wfKHRjJkeg-Z8H!qd~ZkI%WbCVfbJb^{T#V7-K<@*#dev$O}N9T~q`#-W<)$-zt#+4W)N@{I2>0l8_s|A@tuZzt(>3@P5x$m=Wc`LP7idILCSuI5brjs9qI)t2M@Q(gwV@$(qs}MPi-iL^c8VFDj$NiLfV2PfwPZc_+BLvoC`x%Nc^4s_P;F48_Qs&$tmdWLNb0dw)J4Q@IsOnam;m!?x!px+l3pP=zY({SW3tV~&fz$D1EfI}dcBw?SH49?FU=%19#AaVVui#Ph6@G<k3uVoYmv>8Rka@-M`sr4_Gmo6*d%itCD}8c55JC6*no{D1;MGa3j(f%p4%*WW%}KhJ6a4_uYB3Bnt4LwYh?+>1#s*(|>y(r8@F<sExLAAOh*HT|=0rfU_+G9jUnax(NP70Q-{72JjEhsMB!pk}qi|snI+mVtH3d+NQ^FF%<gf=*x-$L0AkFx`EOlM|?jk;5ZXns^MKi20NZ=<9aO%;M%R!BJLAgfTOuP&}=5Py~#$A~^V?Ua}`*}b?5!$6O#G0!EMU)*l()HioHutb=?PwBQGCN5Te5}@B1bsyqP6)OiOsOJNo->74Z0qjEa?ocJ_~{mft;C&S;8w~%#bCksfWmtzmHRc32;KoIh*(i$CBWPC$FBM3jdlK@Hutl?ZY}a6cSY2|!imOWj|=bv9cYROe-VUH8Eiq8+}PJZ%%_&3=-}9b)8&)~P-BAX0Osnf1avG?`Xfee8mwFKe`C=s(}@Cc*)MqX2|EYpWd4j&=^`Y?NXLsL2oOzuF^fv+(uI!7X^v5pe9e>NC+cOa+Y1`OwMYevp~h5mMOVZpdV66Wf_*ks4K#*hH-C{~v)uJvJV?dqIkVx_*oM{ErXh%k_!+2Nceb|Mno&N?#kr`Il)co{B9JLABX}=Q1K&!ytXqNxuU(`WM&f8zMZ%=Cm}Vj=A`_)y^EnH;G@U~{Qyhd(Vb)GmVB9vs<jJ!wJbx<?e}8H*1+V0=fE&Cz!U>rsvI-0WpvL#Iw$hk~5`zVA>BPgffg$vs1AX*`R0AC-=K>4IPDf5x<%WwG)X~z&K(R>B^*@2tRRpWMyE%07({QJ2K821w`5fO)=gsBaCp>I(&C1B#Q3E)WfGB|5yFFpe!c}H|r*n|BXlGRyvw1No|As-fUFY4~J={D_Z)KdYsmRb$$!9UYVQd&`F~;J3=C+j~gS&7JKzZqZFYWxtfn{9&Frn1A#w4(_Y&WSP7F*HxIl}qvS$ilsCUF*qmpK@fxK3M>#l{4^C05$IjDK98vs~7uc|UdZWo?Tm=GIu4T|tAisGS@2)o>!T3|jkBgm4a<Ez9hVJ+F@QXc3OY&knUP%dMwxdJ-^X?wC6l6gx9149~l*G)UbbQ0`{tf^Qjr6<F00<1X?V!95t4o6I)SkzE9@4Zn$7jV1Qg%x~@7yFcp%M<g`RbO{f%O~~v?9H=g(c6qz;A1rGYE!0|v{w%f;9g^IABX=Q6vU34M84461fYxj^-k87c&+px7{oT6i1Wl>L98tQ34i?YSZK@)<T{RdtrXZ}i*T-r2Fg$WUpCdt-<6W0R84!!{Fe>RV{=gRrU=n~JC0fEU>E(ioaU?3QfR8~twVz#(T+@J@Nba@wE_lWFz_oz;UO|ku@*x7Lr;^I&gFJMen*-YDa;<S?kwfl0=VU8!japydugpM5U**m8jM_BnO}jhLG!ztXe{S#(GdAXrc}y>6@ROdk1?~Qfh01d@AIda06f|C!Z|a~bT&dFYB6;{i?3-hBg<3}lE=?>pIpfC^*rZdQc54Urz&F>@Jpc-KkyB}UcBIreV#tQEaMKZ<E4X2&x4c8j2PvkJjp^&H)W?f<EL)zihhJQ3oj!y2Gv11LeC_kGx!SB+n*@L;cgcxlHlE2jG5#Xa4G8U=U<e<8u<}JBh3VV0oU7CYhS+ojbbDa~rT69Izrbin`300c4BU*I!G@5_ReH@V(6;mXl(-`5AY-F~fBpt=e(dZCSBInaX>AVg_>cKVa@<WT(8r9Vudn(vgk$d*PAmYP0~VX26%;)jykr88z#iqd_iH10C_YZlu+UC4X+?cvb{@GU6iLWEu{2aIz~bQMbX@!Uy)pyhQK!44-6Y~jExO4s2kFNRs6%rNq*gb`F$(~l;k0u`yMT5e<FaswJ>OTUFus;TgizFp0-SCLPquV1J`L}$sH^xC1xJ8!R1jR$(G_>&Urc@jP<Q;QR-jFBGsqGORR(#70yT69%&pR=T@X2k568ONsDCGV@pJ~W^Y)g6K27z8Hp#CK)k76tJwQw#rOm+O+H&2C*YW?wY?t`>Tj&sXURM2mC=bKJh)<J{&xqQ{NBZPoMe%gfl0hlgQ{#%HCp5%B*J)}@FR4VxpPnc9brA3d4c#$-Ee{xlE5ANQk;Nxd6OSTR4Qr45TOx`jE_IB#-D@8yEVFL$79P?rL5KO3s}Iug`#c=+UHXM}>Ad-fqv~<**Om>x(oDDnF)xpu;0d8*l@!3tx<4$XB(awZZbEAXS9I$4acSsk)|^GCV==Is2gTj$DPnSCPpEo^k&>c~X+~zKYKodS3>8-KhSFC2nG4m57#hca$%HA;jqcP!m-SLU*J^JzE^tA`5mR>1;k-gB6=$`<s*_hVJ_Grn!V*U@Dz-HiJ~km1!4r5*YerwIc_TZX<26f+4Ol}4g3+8`7U(h{+ZUlb$1NS;nO2V6rdU4jx%OT(kg}(wRUNko`KDZRZ*ecgC9;=8U?bQd_*jrD@6=a2Bp(@R9gbD8wuI@><tGpRh7QGAGxUKPti#h_35@~tD0Ce@ublgit1^icU*Qx!-Z>#YZFCA0rp4O@LlT^YQ*mD<P0L!;3L}pt{^A|)EJ8de8tvl>E+Z`*IDq!OHr$iBB0M|oITMTBMWp(xQ6U=4x%r&)Fy|iN8fU)pnTf!~80f0=WZZAy<JX@9Z|uAodePe#011%5&PAt`vR3bW$X1PetGZ!-o>xb5*hEVmgraa;paZm<(pth*0(|ospsx%j9Aw<7O7TNvKu2UTPZ=&?8KJ4T2p&p+`xAm=Z1jYc5@6gC=`X)FdJD-Yqn{{%W+DsY5WJ8VI3;-pv%4fOYTas}G8N%euxZGI>Z}@gUDOo2CzduVwh+#p+1pl3OnF`cFApSJ$`80$x13F!f<RrsNw($z6wmg63OCwAzmi05E2L>ZVEY-M|Bvq55nMaHkH#yV;NoYty9bYzr6{*(ShorboBpGuqO;+O7eb22tD=DcKx0+5P2yV+CD>>a6=-d=kcl?TPe>!DSEGIPauVwd#7m<0mW*I4XHWwi;l)N6SrOv8g^x}n`d=D#$)pi6ut?sRr@NK)-;U<L)WbfB(TpOew84e+&TyUKcI6L)D{H!qSCg*~y-I?wy?+rjNajOVfszAvgG;n3&o1R_J3VP{>YL;HI)yg*$fS{=RtBii9Ut7IEaims<@0F&QJ7}1KCEQ+e0y|O86D)XLlvJve#b(trEvrFq}BId0fyhoE78Q|0vw)>5<qd(*mn`gZDWHf#Klp6`!0WRm=2wl3#AF%2|I;y6V;(*MRAy%IW&tLSvCL_o|mt@tCFMmx8KAEZ8(VKn%^enHs3lo10d$q%8&1Zz!61kkA;_ER3BfQO)Nk|*oXQ~uwB9b9ij+7pucv-yg=VL!r-0jNsmZs>38`9_fm;rTJ1=c2U5tW$r|!)^JS5LoX{pzOBpG^Fm~rIx0by&y)+R`nq_rQ8v-a#AN+O+ZctA0(_Re4-HE(Jc?m$wm^tq6)pxo%4tZ+^&I@je9M$=md3=&mHdC0ikzOxHUjPgaGu}y_-Lk!~P~<8kh<*M*-v~<E+I?D~@YW%cVDg9>Y*hj6cgjv|kt<-kByU2zVk*BMT#sjW$gFo2ou^;}hxfw_-Es}U5_LXB7J;sy>5XK877%04+sYz=LU@#k)#E5YrmTC!W{`MaPCDqa)%A&<$7xVnVdZR8t;isxq_$D4Edvrz{3v(<NX4kPIt0v$cEk~WL09U-e_}Iyb-SuGKe8HO8OAO2B@A@poTc?n6YtFNnWGY#%W)?c6=sepf-nP-+Z%-$(Mb)0qrO@#kYX29a2*^gT6;On3ayc~mxa<-FCZzOn~5#f$SDSW2%w$sX&=`f^vM7TkzBT0{OAm;OW!Fu!l(wto1WN~a&v+AZz(DIT4g9{Q3BuiYQ^)$D0QzYM<A|PZ{5pvfK6;sHb64H>v}Yzt0(tX8KNSCs13|LE{7kC4>v$1U-$}mZQ2&<dlh>Yi<yJH&^I6ZCGF77dC&ww-3R!q2b1rm0BV{a64zcU{mW-RMO1ixFY#-iC}+>noeY<_hs6Fv0@~g?0a=0epIt@Exyo(1-mWk4U@n$Z+8Zg(`V+jlSD-jd_LNJ0HY#x=EYpdN;R)$I<Y;J{4J&6Pg=a+Q2KqXXQKDWm7My^=g*f-FBegeDrarws-WA2_7M2mcSK@M=$eD&3o4V6Qa<v~6)~TDV$A-@*t<?XNBDUv0c>`_2Qt16px}E4^4jo~_@&0BM1nP%wEOYRNUEgr=F8YAU#n|aF%xG==gHTuqRy&ZkeynDQ(G3?bK}){1?Yf8G;d~n*!!y)xE@GUc0v_5t4z@3!w$SQ9Tcb=}iVc<Nl)RT#hy8Sv=ri&<3;LmA>$E`T1I|z1GWWX>Vv$0;@7I`!?7hD@P-Uw6vr5Lz@(ZM$-ZG~gY4#5oIH$bQvu}qU?O|hSl|-sp_PU($x>nOzT)<!4i=Wks&Gn)l8&S?XvmK7y#{43*ktvOq>#^AE@9$tYD~3ZzuJmwi&<qsvHCtZX8>aM>wO2&edMNJ_Gv{_mH&-)#!x@&3UY^TF&69}Vmd;c2LEfG<!c&t+>26V0LW4CF5_G9$99W(%uJLh=EW02!yCTf%fUE;GPZf5N{A+XLgX`u_J-x@Z<lrq{D&7q}wkq_~vG(WxJ2t5rxuLIRj=A3!qJsR05(8Bu0VWlo9Q$Ef^y;}?Ppa@q0zBm=K-?w|PryT-?o`I63mB+)O=?(XM#}DKv1-^aK?P$7o2)xtYPW<7?Sr6*Gv10|15s15BsnnTb`5uo&fQ5hw^U0Zh;Sof`QQSWv!t1Bre_}yeTv&?XG+Y~p#{BW(bNQO=_YoB=K3h(=4o}jm0YPBktTq!^0w<_2%+MLc<m%)fJdnZAv0tqLhGQ~X%;h4*a&mYm$S|dflyhX!o$-Sn4Lp4lM=nwf=QGTho82%R$XYbx>{Swx4247m(GY0f>t_|hINRKrIokbA~c%fs`i*hH1GTMj=ub+Nbs)VN`aR#iRu3(XaF!>Dzb8mtKKED<um#|5BbE*IA(Rlim|F2Zo9<I2OoXRGNMcXxdRjQ3*VAha<xb3-yMdUyd^vK=romMIxs*np_MctG1<&wJ+&xb(hqoiNHje)Xe{QHj9^@65BTsv&5AQxl*UZxQU=49?p$mMy#0oVLeNUt5?mfF4ryfLK;bun0jE-IP}!e%oer9$#3&Sm!LKT7dala)NqFPS8tAs3yxZTenXzN!gx1gGDx2)nuy!E7hvqJpR2I77U>SDI2EUw+DW&Jzb~ajwhBE<M97e^zpF-{>{BM#Da)=RVd>Vrs0wpPsV<=XR%N3^T&JBO0SvZ``Z=fz-*6bTwhIg3iRxjlIwcULKSJhJyIS@%kUQ+~ey3unj+t#@|_76{vWDX0>ckzw%fEu#1)E-W&;(f!qtXBu$YV3K?h31EdIpV4=fUre+8?WQMUY?BY54wR8wlVd?tOKlx62wi&3I{fb(J2>h)&cEp72XJ6``#33u_Jyz#@T<G2(`nfy-SgTF25f<rUD;3)*ZI!Q(Q2#`ckjB9nH60-i^Ms=A5U>xdTRu54J8pTK0yqA`EKEvR0Dq>J>g}9Y0nwB41PWH_#kG2Y+QeLWL`Wsv<cN#4x2j#f)CG*atztd~#hV?iJMg8URsc_Ly3_2+k)$J<JiFv0Ec=PD0D5SRb~k`95|@`5)M7_j55~n(<9&EbHo(`m(Dnpb*{31SYqcy`iWpv-2u2*ltmyWdWg&^V3nYDZJ$=fx=ax$UB2JzAG6@;(!06E)KGrUEOrQHNcE=o6%HtW=4qBBCu3Fk=&$h5-2wZ1fxkG<E!Wuni~=#bs#s;9m@Z@i(0{rv#i8mX+G~<!bS`XCbH=3YzZa(Ei{fi{^S%P|A8QO33<y%Z_@+LD<)-bFTo+F!mY-|w^$kU;M#}_&#ce`mtgr?mJa*-2xHwTN2HCl;sX%e^}sW@2>i9VJ86mAsXNvm95}gyfJ25Ygum*&nEQ)!AvML56C^C{_sQ^~QYb9k_rpyD9?PuJ^3SOhci_Xsa`-?ZD^xIx>#=nCb2?-8*$c`-w+m91YWID>PMRCR=ne~tD>6pZG<!%1I4@K8MDWs*E*3lr3u308=oQ*`yp*-)y^;RXl*VbS<;4M;h@Lu+e)|Lu*d=sf1iC8x%rW|sc-6D}hJm+DW7SIEPwou1f0PZgow8pyo(x7XTw)wf#ZHyAk9i@Mc8V$&#~bL7>~Lk8(J3|&v8B&rTsr3x9jHbYARb^Rpd$`fKU3=zG1iGCTs$R;mpBH{x4s)iIJUoE^LxX2FGJT&!X!0R>7alvpTukqu$B=3AXm0kGm75?$u#V{bFYq$bU~DNt&$sZ%o_&)X;h@Vj4#+gqD)o`TLs#5f2nE1m_f=8eT59oV;U?mx_}nqt|?^%!*wVyxiCnUFZ|>tFX#%H1M|g%HW&A}HDwLO<~<_v0Rx18=a6ZaWikDvvQz0ME7^4xC5W#uyi~CLsmKFbisR8^*vVAZ7!sr15pS9?qEB0Dr#@5^Z!4C>J^}ou6XT|!pfgD3OV9HuqJ<9|f+Um3+R$85iWA`}H3E6B9UGs)olxn52bb~A6kK+3<T0aa+JC?vDC*@TKnFnhWpA*YHD76MkN`$k$~dPN&vHCfppP>$BwNM}_+%JH%*c|PD&=UNkR7_{GAF3Xhoibsrw<e3O~f<9qD@iDun9(c@kA<Ait6hKB*P`@)_RIc9V`%4H&iVO1VI5P9hgFRKkecDkap4In}eEb>x=ghs?sVU(m>KU5@M|7nE&wNjz8ZA*+hqd6;K&+LwtTtpi6&-#@#M+9oXVvCqLwZvp}vnqf?A@Gv05Ao<f<#Y>I7F`0r_G<8x(JaL`2O)|=iz`GOR^w@K8SN=q%2ts)876>KWmCHSr^b>%)0;EfD{IwUwLRu-$nx%FL2TS~y!uW6QZf+)(Dq6x=j1im!o=`4VdE{w5hz<6GKpuw22JW4$zph`Fx-8$Jk+-=HLREuJGQ?%QBb8-TAVQ5St4Ib-`>gp67cW=0!X3>6O=@j6Z*PKvx83SZp)STs2LOH5N6sk`Mu4SE2kxP5m^>;TghO0~r1XxA{gMU}s^s*&2O%~z279x`?iAx4!&=#xl*u2nPMZ1?iY9Z%g3WtUgInRw@tqhl88(1$caE=h5?hFT7x9;_HHql!ECP!@<3PvWfYSo*dGOdq8_E#K5u_Q;n&H}?iN@@&3nkiNs7}&zKQsHp1$*QlCdy7h`YI6xTN(dLQ#vaG64;yPJD@_QQUcHZqs}rVZCot&hFjZT`l)WdW46&FptpNLShEthwPkHUX^aw!Pw<M;zzj)J7@BrTQC$(#tLfl(|x2XL?Qfi!6M7}-RsN6kHgk@vx8&i>j7O!k<C*V&QzW4RUpNDq4&?deEC`euyuy;Fb;z07hsAeJTcwqiBfCl6V?Qm%jyw|kO_-g{HG||PNpPA6Gu)XB0$s1B*T<lRo4@A8VJDg-EkUiEJ$=%*KNmVWH<PBBLhFo2yjn%WrLIAbkD4LPjY`9R>;;@5Ln*w}j)Mxa*;f^)~2V+fnd`GOEm>`$PD$8UCAcK%_<b;~i4Gsv?vA>B2iF~pO(KDI&s;w+Dn89#EXAG9blbCbKH_>uvTHhw4#U}VKqZiZp9(PMHGo&*7u8d_vbAvRB;+jzG!zbfZ1m8h|Z2qDyBdG7W#kZ65(!IFTSU{C9$`~q*WgW=E(;TTU>Q`bxR@Ngadm^%+O?oLLdFJOU0p`NV(nX}7U%;Q;RpCfPEL+pcieO{A{GncGrPf}l0X{x?oC7jf+NCvzf5LZ3e6D(83+up25ggC>a6lR4Gjty}xVHD$KTO>Cp;2Ss=rHX8Z~Aogae;bj9s{k{&SMY%F`z}R@Nvcp%&B)5`C3L(>s}pUEFHPD05H|)w1i!NF~23n$R~{q1B$752&&(<)PvqR_{{D3nR`mZhBC!LxbGal_mA(plMZYg%+b~>$U8jBiZw$BI!C-AKF$NqxOvS+cqX@9&MwcqLx*J4L7GItfD#e(p%fTOpYd|loLcT$Y9=wa9<&Be#iI?R=1LWpB9Y{@3Gm>cPU5cCR<H&(Y!tLR64-XBOCY^@0{scE$y+k#W|KDoEw5+E?&S+^Pl+Hpy+!&T4<{U?=QTDOJD_7wp?BQLa0QKx?LSpRhe2v+|C|cNU{??hwCYiSrMt%sl838=)oUHpGZC^kr{G*fZR*IR6p-UNsjeRPy=DqfifB=|7TFQJ0|Py2NT)7!=Kmj}K>|$24*L@e`(NoCrODGk!;k<tO>?jFYK>#;op-*V>J9^Q%bouRrE~mP?%u^i_v)+CXSD5wvO^$aI0Ec(E<rdAHQV*Di2!?C^~RM`zrrI9n=3nwzspcaGawfer+*+9uC}KmFjNypJ92WfpFy#?Ml<-^o6ah5p(20$B=1+eX%KCmaqR|x>AO+2Eg$ES&AUMoX07_sjXxF{Vbn<$m})?5HwSGbApAuQoF2c10lK!K*t%kPL^r`guc=2HMutW&3B^3vk5<v8v04)X(^Zaqk7F6>Dnpal_@(i4y6g^FB7Jw3?gCX_E&|AGdt;t^q#omz-v6Q50rHUfNGLUJ75bwg#*c9y6UX0Z-tgsIvE#WwJJM7@6f9<Iww>LxwXD?i=)$BY5b!o|71Pl+Pt)eP69ti?Mf{+NP=X>@oJ)M!a&;MWk3&{dch93ni$*&LYeRQdiLmBTG-!cR(3o}e8XnPNVAwk;VX=^fY+modrC)q&=J{^H3Zf~-MNW}*FPE*1K32^w9}iSLpi%7#$cR_WC|i!;OI^))+MYLzb)Bs!HiiQ1Lq#SQ$ZF4I3LxkO1-f#Wc_hCe4l9ID(Jd3`u=CKvQqB-=C};tqUr_`$QN%$E39_|k7P^5+&$AMu&+$^IQ{+3V>Yn~nRZQ@$7L5XPod@R2b4C!PEOqJ8=1ALQ4}mdfHuBMv3GN%0B`po$e!>xuJ`Jy(&7Ss=uc>VhQ92Gc@~1y>@#ldjc11c9p10V2h^W)7Xu65v2}=UmU2L;HE<#lUL1;N8RP*}dY>H+HoOZT0<;(EI=gtx11F|4Njx69+8`&tH&}jeUYypkOuHBu1VZl7Z(kbtd8WXzL!omi{A~SrLsy!h<rKB`SOMXyUVLvsIH^Prrm1qrRG(tM|oO>gghtcIcoG~9Yos&}oWOADyYoEy};!0ic_}XQ?qV8k|d2nGAZPfE*nGk7xPY<#PtThVE)s!d=QbnpWhc+)!)dY44L=2h>SuEla#F#CIQ)qg)BgvO%|LiG4T&gJPlNF|YCaL`04vre>>VbwcCiZuWDe<Jet3PckWm6~Q68wzA6a!!DKm$5)cZUQclB~XFe<~;W#Q`>`(NrG7(qOYx+NDko4=qR;$?_*ySaSh|Y>xDnBE5oZR*Wx0d~nDVwI`{1m#tI1%i+&^LN7*-DvbhBVba;}6)qM>bod;+0OUpgpjB`XuP$y_C-MCB`-%t{l#@Lhpi4l}-ub(B4)?0bz$K=#k$FH~#;CAPka0fM+zsyf*6ysx5TG_&3Zl_f9bNVnPZ{^@o|n}U*TvIcrC-RW4D7*sVj!&;acVyb#&_u1QtAmbP%=3wBNOW(Bf<}YT+nRZ2nGsEK<XgEuXpXgeSDd?mk7BCU@9sDw}5^;1?Y_$9&TSQfMzq~{7hu9=!^}l!GYiIyZ0>drAQ^JQNwts^NVxhiN7>LUK;E8REyH!u`4W-<9UQ4il>_!FtN@<x@rScZ~@B^o8gcbUJ_eP0a>ElW+$x8>vK(^zzAl!k-@Y;%+9kgAbo!^fOK^E+K>oawo4YJ9ux?Yh~Ty-e-9d|esAXUFm))j2H*^ZX24c*GGH#JElqRPoYeW;?yI-)76kg3q$me}ekp=2d1Gw#SzuuUe%laqO|NCi4CHEv%siAUTf2ik1s7J~ExWjPpwLvMtd?5~ZP`|z$HD}&#DHtn3${&Lm`1>fd|k^5VB715LgO<iq@DPz3VHx|+li-Ppj{9ubulHa@<{Rl*eN7hGb(R|2^#^@SSEL%QUhm=dY*L+S_Bm}tftvC9P<xX(<4=Fc3ytq5h!VdRZhnCx)@)ODw|}J2W9s#tMF5rySF67*1B#b(lxIC7we5b`^gmG4yi4VK09)}EFZx<Hf3J$aO;l8xwr@}^zMXteYvh~`LfN!L{;Z65dZrSV?1hDOZ?91<BHwdA;yI{@?JC=Jy8sjU8a!QiB${KmA6`)=(qG#`NzamRPXk7j-qZ@Q&8j@aFexfe!ML#z%9WT;c&aAAjb$dv?>_nE=#j5rBr`6a$o{3JIsrmM;(W+Xx|c|xj(H=b^UwhoFW7-wkzWH4Ofs!r7X^8C7n$~ep>Z*5*FwHaiO%NDi{mLx_*kY3t;vCz5mp=Wv#kTte>?z{Eemv+K5OzJDQIn{FpkkY^F?+fFUWZ09POUVqkMQhNdgW|EUB6oLsW@2|~)V@$RCQgESH^;eO#Y8_)%Y(5v+69UOeMYtm?e6A>nBlOz7KkkbOBz0m@raEF5Gc)g`?b^!zX!`pT#V+`oKFHjPQXJm?g6i&ckAoz_^pvNW8_Z;9Bc}2l(GhV-jVwfg1<h@eFMidJ1BvyyzTX9BTLZ`bLZ}X%tg{)uLJQl*$#6!P0EG-=MBOaA#s~M<2fFiOFg+19J-L1e1QVtFIT5zk2puw0vGQnP#9@fRGG+);Rwa#MVks1hr5iM;RCHK;i@hyl3S0G~V*z+W8JPZ$k#UUa4-8NFZm@2Ws=$q4{Suj4Bq(OGh!CN98BOr70>;W2BAi?0E2o&W+qY;OG76seTR<n!Gb_!qZNx7^$VQs}<Z9IDR9SvUdwG5sU1+lS0Afz+{nXgLqhZdP15azt7h3+nzr^r#C-jMf%wq}yU;~$)dBw;~d_`a?0u+~2Jr!wM1>J_JoILGLqbgEEZz>rkELX+x~zuuUO?VWEMYdB)I-m9OyU<RBs=KT`;KYxjBYAkZs-ll6JALfC@`-R|@i9FH{8-%G6A;TXJ(d@dS=r@_P(2%E#0MI8<<U30Y08?A%w1hKOvLUo2JFSnYTdF{yEZ`D3T7`C|qUlSv)}i<11U$_Q&!CPGLZ>CUg$<hJtI&J*b~i={S{9;$_M;*Mx|27$T~@;F{SbIb$0=cjRsx3nm=E@oL=7i$y@Ms$XKT>gjXYb|!DN}@$pWC$VU9FNO;Bq|-dIM<&eow!oYzKc=k~@(+17$ZX7&lo@dzK0?92YZ=@RLW&IA=Nr~9d8-R96YLt$Qpmrz;#c7hkcukM;@;EsXiqSJ@iNprk1*>d%D;eyfccgJh=m#S(m%-gYmyBrTZ1b#i0Q{nX%XV?nLt}j&qP0R74T*Y?nxTOCxKFoV`=rh3D*(a+YwD6kG6a*?iNqIwT2K7)^xIaQJ2Y$OhvBwvUWqes>k@LZ8;ldL4DU<$xN=@kIGXxS1{yw8&Ac+5H>lUAZcVUDf-LG2Sd#9kf{f+UY{9q7P<N+N?7uNm$V@gQg<Q*y{;#<CPP29*RhSU`o%i?yP)pHgMdes>Im;@mPNK-O0jfeh1przOY*jHD=buTU{q4KvSQ&9GrGf*-YBhhLI^bJ>OooG6<fPbwq^iNFcMY6GXiBw9<$2Xq(E<ZFk0K&#3++1Q&Bj#V4)FTUtm4gsJySJbB0cUs)eW2yX%=G9{*N$yT^8El5@}D1n!aTk{rsrf<9o<*T&q;lu8su;m5x!hWY%Z)qsFo;^y9iB!BwSdT*==fhwTjYM*H!DGAff#xwhJ}<8Bo0-vi!e4{Q=$UH+Es;k1VNBav+i0;`=P4wUm2e|Nd6Zk`ll%$*C7U!&f)4o5|Bm)N=#B=*Ohd<0QQhtUh>6#!06mt=?0eNN%w$+}T8c^Kj&z%9xdmWq}|nsTLmcG1wqwhZil7bi_f7%QJ!3_m|?X6I(KpL1c4IEi-xnT?O{8l^%o1>{I;EO_K{(7+A^-$)6#c!x=dF+#bK@IQ4QB>Y)sFXwYlH*q5p^a#X1pS>o>ce<0%#+uvQY8X4CLzJUM)PFGLUry<*ql=_yzwGK@@oATcx#M0q9#tGOp3%Ut=N5caggSN3t3MViD19WF5^0bzVH$#Dyv?@b#$c}J_0VdwmIV19eKGJ^fH^kkqr4SQ2WhcZ=BU}6O2_IeQzg?bwUmS3vysT@pM2PH>q;ZO~h5HEU4LHP%-lTX5yGPfG4EJF*$yZ1>uwV&C@2*r`tRmzcqz{9dZc=%yw~!v*3>3Ge^W;fqMVH0~nq=mIgspU+kJErD;}|lsPlNa*9&0dv&ijp76H>a%d-%3)6b;x708U_}@i4!GXZI4lcE3H=$E^$ul02<;t-1uT$)}@$LwX%)|F=Nd5$`Y%!*{WmSc!y3_YfrkcfT;jmJlm@mlZ;Sf}w+mQW7R{AS)$UwJdQdY?W>ffocmQA|-;L8IjufA&X`CxqftKu`pleO}`yvsZZG!$6fI*6&|qSM)+|<PZ4YAQpqyl8{YBaue_enx?@!H@RKV*iBeM;;k!YMZuMmU1Eb~ZJ3#-bz(^L=RS77z-*Q&jZ7O>(Xa5Jg<I2Uwyv^Pcg8daXmswUb-_jeXJcR;X+pW}dK+8~kX)*CPHT$`9RrB&P`g;KH8|d;J#3{-R<_;J2MmscPTIFeMnTxM|CS~9dIx7s@uLr=uzsqs64P4L5v6!5Ag*o)_#|ay=i8>(^W<`1Kp&mMliDstBx~${J#%Jhs=Imqsr#1&7CJUEnBTNvLAFQ+y%3&;BM8HI|(<_mdI7qCuWVQkBapu0l3zvzjrRg>ipo?XSA#5<A=f>xIKCK5_dv?COG5+ZBcI6mF-q4vt8Hi}<z@qO35LRr^Kr_%gWI@-#d@3SIL4!Yv*(LF3&SAozl`id!0ce<i)F+FH0!)=OQ5f@3#JE6VNpm}YK)spMlvFa!ebILri`7f(T9F}!E>Jz5dMk2n8>*=R&xxnSk!<EM1Q?Q=M8}Z=q@dwJETHOF0gYqCe_1V}^|NkxHGZ-3A8hb6b?^1E^9b*+t(R!BINU=Sc{jEq(k@hX@!>_|m;6=B)!7BdOkfz)2z{m&d(weR8^E(C#i!i}(*j|Sf_d7O9ZH!w=fz$~VD0BE(Wx}hBCgx?mZ5>%%vZP#vUAPE|A}IG+wo%~!8MIpm`N5Ic=DW2Jt-K5KLeaTiUeTj@Y`r;nrV}Bd622(=#oLyiC8<z0D@yP3(Ixu{v3MhQi)7vrySmawa6!K<M)Y(fO+i#1RfKi&46dFub<9!fa@G9>n=JQ6Lwz?4y&Td`N^Rmurf@jW>JIR9kPXVA?k1q4T9d87#2Qo%TO1bf~Huf5?<_c<&@AN{$1HNj?Te!(gmn9*c2(V3R=$cAt8_*dyBG=&<aHdX*_P38;KKZ%wm76l!tbdB#&L;AYp}t!552PT5=G%;L~}-(S{5Pii>s?{M8b<>W|QfMY+jbb&cGx=-f+=$(y7XW3DAh;wAH1iWS>2_X)yxqNEsX$QDZ@=KdQ=10HI}*rjeBuoC5YjeH<+eUXG}jDGg-c5$_6BW4qYGV6)QaWc#ZRu?B223s<@AyaqR#3H~)%_N&fJhM@A;W+XnAsZ~)TpPjH7Ul@|%K)-|OXDO%?!qJvEm;aOIg4+NR4pAv7>;j<Y)G0Rw?v!mmmy;$si25YiXro+*d;k6<3-t!!$}?lgB&(_3QTh4r0kQ%l8P(`kedi4&p&Q*@o=-^bi-`S9=AutqUKS0w@XJ7dpom?$VWM{1?W-UWFyhV-o+%*I~tz9R=OhLw)$-oXC_k!z1%nt(VU><1dH6R6=!JVQm5kd@eU<8qH&5=ajibGa+I2K@a5%Z)u;bIhj{rBzBrX*^X+8C{u3@qfVH(fjwShSza$poWs!Kn($Ss8+20BFD+0EpCKY6~YKZZw;4nc~5aDs;?1_i4m90nL%Ho=wIiS~IdSx0?+tVz0gAv%sI7TRG16UdtpHId)5DA%?qc5$BNQam9u%ax`CP0(QHmh|FvzJZ6MMoS~I|Qxh2k9TE<8Y;`RTR7-Wd|!BHh~YJ_*;E<b&gC}KKd!!59(Rd@lO`NxBS#r?q{-k)EC>WpWJaC)RzydSx&rRX=i}NkbETxax8TL-Ll@f0cQ0hQ^c&CtKtp$_n6^QyTq&MYO!r4t3(-$)L-2)<Kd28)Rr@e9<{K;m6mamR6q3~$iZpcE}IQpx)CT(;XZ7^hDSMn^s3^lc+cRV$N*X#+?8A_s;P$)m0t5^7$dp6Bq*#DR=LdHX?;_Qiz{Qq<}G~Lc|6iGri36}FgO@dN&~N92JFehN7a(*$Ra?{NDLpF@;wj0p~&D+<l;o=-)B=zvD+AjtgUn;Y50fPIq-M}^T*z6$6AaK%T74w(|#!N8;4S`Gmv62v;-_7F9ZUinjgZsS`I}H!Db<v;2!psaPEkSaF#G{Rru+|-1QbNUq3JSw-JcB(vDb?aN%?0mP!+z@k@u=qD9jfw&A8CDPe9>#@4f%%>IZZVzdCmi=+A90)5HPo^OD`7-E<nXKI?(IED^?H9<E5CYX|>c}#e)O9h_f%2wTY=vhK~%O*(4hpsx4oO{%l&?P{p1Xm#S?&B~TE*c?KDX7FA!5Sqqp;haGb_6A6<M*p+{yohC%}9tIU)1Da!v;aeT-Tkjeng0RW-)?()2%EXd`j!o@y(rdMjU6<kJ}*zNLmVz>;(2vvaMD+_9%@l_E{S(S_)yTE$m7+7+~%#Hw|Zp7Z_4sjM!020Oo^2pwXu`hF&0XMA|~q=pAD>!r&6J!tDzc=!ZK0fzdlY=K<(wNI@DO<neSd>^O@dh1V*sd%TC5qLk2&l9iHH8i_y2ptU~)#wh9=sasaZkzEISmEb_q^tN@RGGr5UDBvqn`>~mZkymBD&MCqKP5v4%Q{H(8lQCkn^}C4i|LzIa*iF^Z;77VVw1yw&N5>m2RSSdAvW`z&q)PN#N*fh(z;UyRSOm6>%cpG27l`4-R-8wp4)i)Hl&^!4X0T>yn~ac_ZkAsn2V+_!jQ6S5kYDcd^ZYkqRcd||AZ;cI{vr99KJ75JT&2G%$){MXban*Iu(CvRU|KZqMJ|LPUVZc@r~_v1y%Y<`69mC|OU+lSsmzD;COl)fWe#cp3ubnrbK34qXn1&G@N;nuqpjU}iOUZfzejRcjyZ_}@=SeVj{#lxaKZm~q32eU8w-<iCtxFn(4c%1X8gf#;rz&hiRjlC%)YS%69%0+?Np+nBGbR4!&qGx1mW<<w?Qj+6~7;DR~l)5iGI&yU^pik`2Y^;P$p}r>tzH8hfl|H8<qjLBP9*jivod=V8#py2BggBg1ABgWLm5Cpim2}Ktk2bAK}P`<VW}{&V%nPz-}5O3c?nqK|!)FnTG0pUhKfa!D7TU(nz~%ewZJNuX{byzm>b`O(V6Kza4l&gLWG>nf*Qk9d!hYHbi~6oxil{we80J%{xT3clP^Zrm<h?=^kuDe5t^dFH?@%Lo1SX>N4ZXSb2QVR1Sh~*8#cKgx3C~%J~6coTyTB#@&$BY(jUkB4eYtLvuv5V*U454)MaQV>31zz6mJ)H~M7Yct8}(vHpd*gk?UNWxZ#|2ocd_Z6%#9X8kv0Z#RS5t!Ztg>x$Ni0t&J_q#rZj2c)b`KY5U@eXWC{<<a~G@1A3p=9U5yk0#M}Yx`yLB^4ix7U~d36O}E_BSZCl>Cvxv5Hl-pYr|@zYXaA;!>zifG2v7YTc2a>e^F<=tu8ND-a$CsDB+6ht}Z9|gD8XLUiQ%<DelpKyCO~A7Mq4s0`5dzos}Td7=gELH6yeqx^|hl*ioJ@Ii%pZ4Mh!iNyH#`fZ+re5mnyv`8Ie{P>$l_C8L7v?s|hU4SE(cyqW~yF{pyZFaEj2-Q|S6$MiA@C5f%ea%UiJVkNr?WOIc^16*ent0Tc=VtQG%kj$O*3hr|-m!^_VXBJ?%vJLh*tyOd!Z1;><<#)Ow((c}k?nYwXMMjx$i<1%%o_&uxu?||VQf=+XR2?pCDM(7m*<qthVHe7u2GKDpz@)62(w~)5eS=0Z*LJo1J`M&6!Jd=yO{Tk-fSsQoqI(S(%aiEiJK>?EDCqe4#MBS!mj73dm$))!A!cX62Sl|o5t^p)rqUlp>b1n4;V+5W=D@Uy>eQcioNUwWgOIJXji6bePpy!N2k*D?e_Coc=2e|M)}aG*>LGxX*Ba4tC#$vzAj1&4;&v+Of&9Eu^xtY6c^2eIb4MsDBwy6zmkf~Mk!`bWTa!;`VEb;&Sf4swF1JAsBU3p_d@D`pnRWt~&|Z7p=(Ma{Rpqkg(zrXMu{@H+MHPMg^^W)*W3hoEKP0*(pCw-#G^^7%8|JQmAYitYWr|waTM-VReUzoZ|NK@jMSxIhRtDVPS@z|>SH&`Q98KvwZAVL>me~3H=w22tFZhiTlWpO6n!Vj^mNc*>bGgA#?9IXP50lblufwoM^jJgBVeb-Qut|Bp?(~g9sV%ImJ#7u{>B#$m_|%!yf{{ncJLM@f)#yG8Kr=XBx8Sn1R66zPFwj)|`Kf8Lh|oi!cZ6!zAIY6rw;F|V>yNtNoEBauCptqvb@s>8eYh2M@ENb&$l7Rtg<zym?c>J+jKDhQc}+^LF^=#-*<Qt5pd4^HY5>S{SFC>!{WRT&&ApYw<SYCOx;Q2eP`(53$WJVAJ~UXsW_iXQw=Yi(Clw}qr?$H*7iR@y+}X*}PjR!xjv&B-8Ffl(((3$t1X(KBMGf(wLV4X9|F3?opm-wKvorxQ`H}Y_#^l}cVAq`I$CLq>%YgqD7-;#y#qL7`PWjOmARu2tz3oCe?Mtkg?YEsG;|d@v8J12cK1u|PGa7!VyRsSJBMP8LJs$4|xrP5lNG8GN$Gv9v2?_F4v&!Ja&eVA3|81!__$s@SK-Y2q6}7O|+K+&%hioU-TX1D<kB!t$V+soqnZaquVi5W6yJs^cj2`@XSGkMjy}|Z%2M&FjIDox`MhmiYO`TS#ljQdAftLclKFuItKBD}0j{1NVU@WVV_l!I^D$PB8TlAZTw9UG|=<Ey(;H*bD12p+tvmw+eE0;saqYaW)?WC6n8VF%ZALlB=>J)8h6UVgbWQ(nD6zW?6&U9kvTv4f8m=qU9Ci(&(L5rL2L<C?I@+NIwWy8ZxUqdBvf&NlJDro53cPiwhhx?}K+Sfw5!JEj@53n22C2&UxOuS>bY0FGwxuDrViohu#AS~H$**W25=TceVLT(h|?dTb-=n1n868+ASmA7PPA3}vNk2oDZkGa|qR6}5AAh|9P7<vGZa}V2Bx>4J4Wd+KzcBW(2HAu;f^T6sx#1YrH8h)f?zRVr%7Fa>3)9UK742V_)2&4<HN`sg$ManzxXbHv@q1zW9CNFN0=m4?BI*AP}hNCGkEDt-o1`Rx5yX6GkmU_}Q+FHw%mNalkFtHagW?XCHfh7yFI~3H0LGWjnz0N4IcnM(4WD-bXt30tC?VZBdw}8NAmLk-R)kbAS$I)S%@z<?SI3e+`(ReyUN;{P#8`11SZv_WP423O!hd>0JWqr|TeCP(@;3hsA^q+GjL%`Tf4>m?eLNtBuNrPCws=zR<>`P`Tu**f5tYEgfHgw~^Rpr}R_V7on6Qr(noa*CMm2GHK=$WbwGV2xC7XFm05*!b++gau;IlZoZ(Il)~I-A>#lSlO^?FF;Z*I3SOjac8#x%W0Qs$=~{-r<bjl44?z!&Jxtbm0K%Kc|5UQ^X?+OWGyNtTM1-9EA}_SFx$l<J2hGp&UOpOY2hJ4qRJ3?@pb-oo=45>r@i%(#!P)XHV<lE_wv`ixj+>ohAMLd1|Xn0t2W-M11?{RW`BBlz^&0q_dlv#Kr;9_Df83zXc?2m<_azD6FRT_H3nd?O4qqf5s+2?wY5}YqlUIF3{hn{l{DF91Pp6elbZ9sr`D%>z*Agq3WjzQCj@;EoHJ_uPFFw&4>y*QH%x$0<L6$d`+6Zn01(-f|nt!fu)+Z_VGA=?Np!mQksa|XT*y%3}zIcoL*e~s!Ryhy1=v;Rr*2;ATRT<_}2NX0^~a>HJ>1QlgG<E(1ADi$oA9T`9#0o;`Q(nGIfpA^umJ?N+nuEdw~M}D5vIO5pL45kB7Bmco^Q+&FHB6O5#5R<Y0SBuDyOJuxivO=}2v}qf-kk@=^`)vnm;EZ8yN=M7g@=uH^a(GQ2bv;;Pi97CkWsxZ|_LDrQ1)OkUZ^v1&Idy#x5EH<p`F-QqK?EY&Ad@DTHOI*&ZUW9<KSCuS20k*Cy3{SYt>CuvBVmUY2ZcYw}_`Y9I_4w%ght-|mX;0ZD01us_;rum39YcwyUpd1>vi|m!wA<iNWcArLULI~xY^C-R=;A^t)4fqF@l5D`bl57ggvce=i3uOEY&f`U;4x}MuiV^<nMA0Kz$d`%pr4E7E;1pXj8{ET3-3>Y3@ScfBRt-vBS4)EyR`CpFZZeDpsf=o3^>t%un}b@EY66nc3s|oW<K<fdes+C!IpUX+c@uzNTEn8yNvgFl%~(ion!^)fjy-L_#6Ya9&Vk6+B@_x<HGMo8z64SP6qdeSzk+U5o+Uk+fa{k!?QBIOY$$Ao%9vEq-?Pk!xqB|2@YMzkXSP2z0G!=CiN#Ps;6iK+-(oOmW%a#_me(PP+J;obuY*@|V~>6hFVCp%Us{J{3FmZIvqEm9avTKPh(gS@8j&iJW<VV<#NVV-iU_7hlNE0OPp+${54^mQB&GAV3%U!3cyRVf(mzU{#L2)0Acw|zS!1d$qb5}tNpGHD>TeCG)&aQS9h*ay7GCkYyBX{0NJ2nRwaU~&8{Q<lpIU**e8Xk6P?>wWS_cT6IXlQmlv|*o-x-$y1E#^mZ20;GeM*9Pb@Azf*Vq7AZO%pY*UtlFag1o7s<QeCjrc^WwnQN1A_+u;7pbhw@W(-O0EGCpN>-xiK(aYVF>Ui>4E0DqdDq=UtjiZ1F2M<bEdm<-8QRisq02tS@pXjbHZ*{i<WPjq^(&Dicvfw;XA^=;qE*Mia&v$yS|DD4w;Tp6#I=w@Ew6}oU|F=UVY}>7&U6x%t2<i;M1wyhHcB0fOL$=`{WupX3O4ziYvQAdt+-lmauNaHXHkkf&0b)ce}OVuA|ps?XPR{%1>rt+I=U{hFjO0K&bYUJ*0zh+WmK3(+xKhvJ`CQD$dq<^C>THqdVs+|nhh;^mQ%WGE;$P)(FY=%uws3QS^YIJ9UC(CWrhiz&s({&xa|FQ#c{iU39LeFknC%EeJy(DPj5Qt=nJ>U>q7=W&bUa2dj=Y%4_`5FccJ-+Wv>^FY-&Ie3q@meyNaSO8MHtAt#>o_d3LARyj!r(?DrpvDE43dZ;xnvO+#<GF!9P_t>;ZQ_74&cHQCY7gb>-+paVg)ZfGlZSqvwN%w)M=fk|rr23N(^ab?q7U<^^vqZmoTOuX(K8F&o|yP}dD_`F1AVa$32jq!((5_}q}i+ovRlzO!0CQdpmoHZ%@axQE2_&C%1u9xSAdl01zn{ke))QAuN=^`)zk8NxNWo5VQ?wc)<CC?{q<o^Ic35cXh@JIhzUr*61WmCk_pVtLEA($6T_Z?ue<n;h&39OLlT6Cm4MzmD2OWqv@VzF)G4$z=B!)_6##Gyd*;Qb(jv8mH>EH#SCW1^e%FX*r(zA}eTIv=)xs-oP{_37gt{FMHLZ1&Q1tr0kY>Hh!r)D%+J{INvnbb!g$0sra2k`vbeJZP|evF59<@-Kn7VwoZ8V@yCU)m|*~brHZnqM9wNB^r<21z;vL>;vR%%?Z~+e*OEQVmhF<@l1*KgGS+?oF;_O>1UKy844><l+7Im%4<@^^&S}Hkm|`0dvYIQx@KzKxvyAjWBF+z;Y%`--8=6Ah!IYiv+!jOQs=>20oPWZbSJH=31);avTS?~sjNSF@-9TGeg~@)x3{55{D}L2{8Yl1;_R@*U~Wpte}7~&l8nyiI=p|$U7E>!_gJMIuz7Es7g9M}xmnLQ&wWA+dZ0vV#g%p!5@BdJYsJ~Wy31nb!fT}uV9(%7W66(XVC&|tG(_9h`Z+gI2@{?zAWAXtz{RzkL_oGbU)!r%ft%FsjjriX{;s7eCF5{c;JaOLD3jf;go-l}?*iydDddr<jVcIDuPJ-VdPbH;UFUi^ZadOLDIlfm(QVxfBDPNOJ`~z-^hAkFY~H!ahC{hn5B0*fcsVGa6M7wpHs69ILQ22EzXlDMR`YIu@~xXL0OWS{nN@LAmmG^)HwD-WTlJ=<R!uU{(;Zres&tmXwN7c)Uv7+9e1m=m_2it$c=-U|fSOJxkd}5XaBrO6uPr!2PJL%FdGtX=HYmSeHR>Ek1}HV5&-yhZVn2c+VKV=pc>nXZEBgw~e)L~J3E^s7aa=|MXlhlSxrViYTxR!!*D!y5s7sqmWQler(XFiN8tOEx*n{w8#tp<-Eq}e%89qHMAO@GTUu!i}fQ3779uAL7*@8$-%qAcs|I7)xts<+3TS!7IR6~@4-N#&DuqE<uq1oW8c!wQ)hrcKQ8Q54`4=kF7oBmvfU!_UC^S;lO0Q8Q}WoPNZiUZAe>7>3XjZ&Nl@1^<!92QCEFnwMX1KqpOeamsHlk{ROgWn<W(i7qcbg~bix@=NWk#HeK-h0@vIrf~oKS?C;yTluo9k%xNcaL!b8)PXD7oh9k^)JrA>LVCulu+2rJdU>q2DQSK?hRwsO1?FvUO7(S!mA+ZS<VZmLKeUgp`>?5*;}t{^*=Ggz(%k(qpFhDKj7%mc?LCSDsupIKI-MX&;dSK#mq)JldMsANx9RWkot~f;bCPT7Z22xJGT!hYkJJ2k%5d1+;&ffO)eEU!sMAVg(Wz0#8{DSEN5&PU6hve0|}?xW|^Rr1@QbH)@O<_Vi*wX^T~sJB4P&&@dY;c-YwU&^3w#uke%M<wBE`Lx`hF<ajGc{$=E8mcVL1hBH@bo0I=2xW{UyjhA4Wd2+$4THUcj|Dia1%RB*m3h0&rb#1rtzpYoR*o2BSKs<6?vtEKdBfhpXcq9{dpEK4`UXUAyi3gWD6W>$c$V<{8t)mycqkNh55Zx}#3c*ikL$>H<ePEr)199x8Ppu`KpGhro0+46?WG5x;<cef9CvFc6=@Ev1~OH8Q&Et|CXq)xcb6VC<i)@v+|vIIE_ve!(&i+;NLs&~RBakm_;pw6osq7mtLLw}(`*CTgMjkG#S4^CnR_){eRe1%{LA5J$>8sxKxA(~VD0FdX53rhAOb+BPqoH~DAK2E#UkAb_IA^>Mxlp5H@p%fy}Aa|oggtR^m3!a9~=MU@)`Uly@Xvn=s^po897)6khMv)m`BTVTegkVQfF@YVMd#0|+*@08Ccc;1M#f0r7AjL(^V>O@*<}9x{P_2jn<*3Tt@e_SKFFTSFlfYYr03l@@9znv`HI7{M)Z|(n#U~89Dj6Klhg7Pz8-w4{j08fi^=v_O@tRfoOy6*aSXS?uUdK;Kr;s+kjlWZUTqrj&t_cj|^+hUidx8oX%*&Tohh%{;On(w@MCE_(T-emvzGht?1e0%@%Bh<l(;Dtx;Pg*x-eG(&kg#yQKFxYfhSAnNaw_Gorv4xUM5F@C!iFjUga9g41szAgOk7n6^@VQ)U$UluY`omvU*7Dn!v`yE%zI$1W)@<)(mkB~)wWyXxTW|HW*huFZiF;{tVE;*jIX6C?mBLfmKq>dhQ0~~u--F2+lMiXbt(|RoY35^P1f(cyc9l2(2{>zoIO|I29Bwn&A?XfMdI9Kp6U~>&1u+gNG|YQ)tkkVR!o`-dY3R$GiW(l`hwi<5WQd%CXi_MwkIk~J1528>*!@|D<xHDu1k_oM_REa?E82neDPTWD+CD8KEmqq@!b7Y!r-up?vwm9o7&0_CRzcl^bDo$=dh$@aK@L8EEL3Dg-JI-+)4QdrcI?XQF*BnZjk+C{5C!@)QOo;;!g`=9inl@Uy<$a^n!E_QhpH+?z}aI0m>}#&`LBn1`KXCRoN)k+K4EUNmv?-iKo@x`hX0)ex}~VY)h5AXgXdo&RYB?QpY5gXdbm)!Y7esVvpG&ID2PJ!M&hC+XhA4#11m?W7$UqZnwo|C524L{!H!wW5$>`*QZEl-JspnVzIIEfxO6zHfAj7R8hC(>al5Zu_rAY0FF(oqt_hCsNMam`4CTFbu)R?iUI^(X7ld$FyEO=33v;_bd=%OnvhxziSlU=nx29j&)_trB--+{8E87URn&)k6{Kq@pA$BFJW_R`tM<<TBAkL#_t$4G6|ntpez%yu=ejlw(D45B12LJPb{6X6$60l>q-yBLRyDSMy0yajg;sQ<O)e)@qpMh!DS#T!pEu43G;Imc(1Qrg1~}Y-`nCFDJ$&Q!HnnkZUL+_xwGVk}kJeOm87-o~r54}ee#Sk>%T8b30LA>Y8>mT<d|r&qR~omBH((WV<-Tq3y|kZ#-Ex<B<$<dW>72V?4mvvYRzY;6WUI<C_w{_7O7+}??x|oH^fR-X-ZPJ*){OvSOL<Xzwo;s#-<8~-dQ(6yO6PY^Bj#a`3Js+Y&xN?VRupV_=Qr^cGd197o2K$r#7%`<0Aqs(DI5(G{naKml8)g2-R{6flrd;J8KHYd3~aGqzBK>4hs4NPF*oK26QnKScnimoFQdlszp{vEsGEGZkZW655vR1JNxbRJ30o^W6As5EZF^M)E?+NOgJgkA%F#P2<%x!zi!lwaJ`ATJXQIJ=OKzp~6d-xns<%-!kh1<t<95kOa0L+y_^l<KN;hNn#D}c4ItWvtLeh!c9^zp{BrwkD)$(STK)R@xEv?yf9v;3$gyfTzadg@Z^nlpg+A6YN_)GDzRg~Wfj&_tb{G(*Nc1}(rfSUDK+MQ`APj?l^3wd@$7zj`j^nFs94`xN9>snlFr|oNFW}@r5SqU36`U?Q8W8+i(iQt{9FWDN26w}>=X7h_>NB~r$IEropYLz`Rese+azYoOtnUEb!^yalk-J_18WjcPtlM=r{4J&h_rQiZb?NB%aEG}1=u-N70%)PX<8#~9enpw8#^L>x{?V@46dr(V&ifOAAi}_D-!$0^5!Viw3lPk>6?`NmFt{3tz`vjk|nbGs<y1yXV+egVxTFa8r6lxfsWE+DR)=h%yVB^wARFZSw6f&iW4Jig$)=~?Faxt?%T^p@gNbFme&tNK`z-P-TZ4RxaIfvx4+On5}mC^zIW>nJ{ILQVeodpz#24Qxv@P&0wW570W$AjyC+=&FOK8Ubi7W4n?y9b~ArhH325Fxq@TU&tZs}HMlhx0x8QuulVicKCbmgYhVUBVj0r2py7pCIUtnWhi?G!)zv*Ov)ct0tHXNU~Ph*8?@ZuFNcA2-&I$6$2C~K*W)82;mqi2^eVL($02*ikwC8L&k<f;yUy()0@?Q6bvIU{b)`@W)l#{XzFuVrb+b#V`K*l9wb=6vsbe{k&i?!c}7_ocQx#5O@qAc8ilm;XDC&ax?^1QtjGRZ&Y^BG+U#Ca_Fw`!=^1o5#pzGt2!YE}AmL<+NO}`GXX+jjDHQ{JFR+=v6ffI_(Q0CtzvwDxVoO|H;0&qnY9|z~cVqDkElV^WSD|d$+@GjHNv5e60<^9_cY3AOU+d*+YS{Hu6cn^a&8xE|rpp8BjS?a(EzQzBWNG$={1__u;eHzdMEH;Tq$6;+1Ngr27(muquLU6YNx&r8Dv^i+#FNC~Samt*wNDvZnTw;Y)M14wo-%{6Pn?TAcu>mN5eZ^hXQ!ZnkZxjtb6;wA@69C-9&mtB^>ZPy3~B+&Qn8!Q>5|pPuP+H=ZSL4v++m;1ivfLe(5?a%W@roi{X?FEfdZo67}E6`%u<-<ajw4lFSt@<!5t8s1M64;A|!uE2a(B1UrZpa#`%!hiCSbw-Yn@1nnDE#H<O@|BMB9S$Sxt-k^Y%8<!#`GX&+*h&-i&(I(R`|&^4(t)DswyFay(kOk#y|%>H9A*(d*B;pj}HR)Q&3Qo2Etx9Vm?RgVzR&Ee&8Xt-<t?e$&y8`yp4wMr&ZI$sF2;(}@FDduKFJOfT@qG1V3;K!e$b1IpMR0uBZxK4$>SRZ_2VsWm)W1fIfZAO6k`yq)jSz(*t8CVn^H>O!dqdi}Z^rTVjaT-eeiH6gr_M`<8czNhKuUQBgTi=@IAEoNK>VLCRhg9;FaEji_wyK5_Ny7Q*z!EkmaPk`8#3$ojz0=xzu`&HssB?%*68Np(9Di(=6i9%v*3~NzcF*XqHBOEcck*=g6>qaOA}rWfA3)xS#EMPsO%(CKeEM_|eB;1{W!;e2uiPvfhr+G9b{>6rQCweF@{QJHrUEvJ6kjPXJX<z1zQ)IGjeVhbP5|gEj&A@up_#1f!o){V5!(+}jFdqAVGuc6_-var^jIJip`8#rmmwm>As;s{)e{-NhiTlL#>L*;FBNH*?x(`tO_-tBtSs|3K<4SM2W>(K`fPZAY&kPr7kE}V-5)unWEaFKNt%m*8h({Zl1HJaH~%^M(BVdgPI~Q8FA;OOfFoood4GnUNo)`Y5xlevSmXt~QUhfqc&9M@G>Mrs9!HTBCinu4nccvo^@otQ0T)>J8={lL_Ska+6yaqNU5T;^tl2LU1*qX|Q-7`KGAv{7+v1T;RpY?O&P}a(VVV_`AsuK<y29XRVz*Rl(-vz4r>aJ4i<<4VY)sTNB}=!^QX=<)RtF%nB#Zv-BkT@1skwq;CVk`L6|qgeuTuhwkY8abJ`74U6)xj>T}9?f%<-O`US<B~h+mwqVT6PaM<goJ<Y((^+3I-2bI<|0g_T2h(640C{a$K&a;oJ3&II-jVk9})Ym%A^f`X4RWuN855I_T2^PWpxmXZBHJNmJ9{RiR8jA8GN7-Z~mcL^=3$br(T97yT{BbmaLaGPZSjitVQQUUJ~l9gTcXkWz#O`yU~7V=D8+($EOSKjwyUK<~GA>)egrql*akPM`uK}UD8R!wU+1%Bnb7&H`L_A^)FJwh&q`!n;an1(hLYyCo4AK^at&4m#Iwd-!ElOXOm6jcybTY81GN~9OC%R9AXqhaz?u8-NF{(Dbs4hkIeVQFMDLcCzne}be>tS_dyS$NmsDTa)^s=&bwG<kho^Bz(wcWs!^D=5D!=DA~9TRKOrl;{;V-qB?(ZDk;OcmMYhbQ6iNxD&t8upDQ|!xE`sgW9a?949>o`b{vX18MmI3-%?>07ZpeB0fZ6`N?Ar9SH&SHv#%moDL-barFRDQ=Ur}E%GpcisLW(H>U^x#pQe<BomvF-QdCh|Ghqh+5qGL-vAVPD<vsugi?ccHcI0Yv8*1+huu=zDBrW=KvKQ!z&eivF+Le$iT#t-_%L$Gw9EeZ^r&Izn&)l(>eC%bI`yL@siropek62Fjj!6s`3Ewy<NlGKgVa76*ce1DaFLGI7?Q3VYG2NOJm^78Z8SQRN|5~59i1aK&R65CmbQE%c5KA(nb5sRA_Cb)=lvaoxXlA4>+P62WNj$wwi;i)#M52tT)Yto(tq`drW38B^F<Qo>O9G<ddi4m24k$o?!goo(IO=sozBPUx=UYTBAAFbxJcSv6VgRRbbb5%jP{K9y28;}MFnz1A{jOH1u{$%2HOJb6CcM;oDp|rw2>+$hLuW?2*$-%g?lU`zFaCS4$Hb7R%S7lWi{y{Np^K(7c-0l9Q^)}ou=pa(`0OWP8hx>GWYQMfnA+~81TB{H|5&6t<A=;d^}u3AIOgx;=LGBdCiH^Nf4Yf+7$~2b2CIHRu{Xi(znu$F|2aeB9Ulxlg-~{mfqX#9Uh}0{}*6omem{ppk3qcN6#6Mof%;>gM!z;*F<C4OqIYe&!^2k^^c^~+_s0^e@0N1Fc<yD7{P@plb-Ix9r8J0Z`2s|<o+;C^!@1#igNxj(T_G7e|&x<u2FKW$;YW&d+csMjPH*Vf9#2|bLxn+G=7ABhBbv8=^lX4S5<TTTRv-j{)19EKp|}T6z)_;Wn)oQn8Zm7jG1_ro@ihtUZ#_}#^tLYT^9z$&1)o!jg0|zgAmw_0b={?4AL@6AN{v#pIV*%xO1G?47rdi>3@mIxnIn$#eye(eBT9LYNb#pwxLkuyBg>ZboX^Z)tB4CCX<SYD-mCp&g<%qSeAEY^~89Dp3yVPkDqa+zqp8a@C8NHg>o;A`4fFWF!NDe)LhcwjGh|qyd6!9d?l3)>@uU*N3!wT8-rXJ8o$mrQz#ctmx`e3?pCQ>E*SP0S_H0lD{s2>aV+(B&bDorRkruN9nwkKWXJ48Qq-E9j*ZembMhm0Jq*LH#};WJN#9+@&f7eE*xl3f?^<kZocIlmlBKk=f!{ok*|{Dy5Nz(}Yjm75r75tPp7L9|%Z;qoK5o3Rq^a<cS0X_PbI@WPf-2{<zI63fFX}eGST~2;)z4^hW^|3Zl;VJP887Ip$vT-#rVW;~8QL<A8;%dC#8|qm0sx~x03aNXh{OSjI3^ouLh3#=!G=!>P{c`urZKq`nqy#$1(;C)5d*-$01!q50Ip%D-P25Lj#*B`^-+M$s$jM(RKfvTAxXr}h%hSUBCV_f<+D7$V?*6W+*qtw<>dwztK`DV#);9s5s?CZv3I_Ei&k(D)t$`1lUNF@&b9)?kO_Xa6I%~2eSd#{BLJEsIh;1C!5LW9Ip)}7S;6*S<2DBXW*+be)DWI1Ugn5Wt2Z~)VKbuKaHzW2Ex1CzKI^M3jWF`E17W30CWGE}lEfCRVa<fckzA#W1XlUn!xowf#=f}ApY7{%qd+YSG5>z@$&%pR)F8yzHvQo#XS!fwQ3cI-!~l8yLSLD>-s7i>e~s3Boa0``@li6}YHRoNs{GRo-`;Bm<tQZwo~dS^<ELM-lZN0aU0^<(TjvFC2dvV24f^JvHojBBBrED25xep$oiIeNJOy93QIY$m2|UoI@nkKk!g~FIu+p@7pfVMJWAhFB$7_V0msXR%D8hKMofv?ko^y)pxF1K(>ZcdOVBtmJDz>zP#e;mvYVVkP`M;NBOP;dC?Bw9o^dUR!BtWN_*f}qKDq3sMh3I&t{j1a69U0lu&w0o5CtNE4I0LDq;A=SVwNJ-0yM94H9d65riIHu0H;<l|TXT8aLrWX@maQl?2)?$e`I>}YvG7;sEm_;soSP5H9;JGW5o_0?J9$}aw2={e&3(WABh&9BXNlf)K8E58Li&)Y$oYn1bH~Y#TiOb><|APV6^sqFaJ&)imq)kVjmOvq1>X!crqPtlB#9sQSOngnn#=0viFLTW8dY`>5WZi{fJ9&Qy+)KY7J=x?(vCFCRh1l-I@gPjhZo_#l8v5}Aq#v`d+Yo6KD1i@Z{s&})kBOCmN>|&g1}I!*LhdxFzf09f%l_f5zhUw^0Mms26}Q7dez{`8hI;j%~#w<?moJ9|D?6SWVON>E4nYgY;^^lK{uQ<P&}K+Y!_!^^Gto7tc7eC)N+t4E2#%3r$C*P9H}UqTYvv}p!l3NBdWS@s6LIii(m*ZH;K5Csnig<jbzeFN(8^7A$#A5)_1-+>s2TTMk}lpWxQki;M!f}3$}Vy$cW(|6rxKpu{#ux=Dkm9TBlk4u|~7k4p*?aPQ(?e4Qurglvv`E{_@yDr5INvB4RP`c&m81|M8LS(Jbl7Qp39V!mm&k*x3^yxt*PxFuUV$WgWLlTEu(UUg7{2CFi+ORIVI8{L~6cx&-byzvOtk1uD<|mICCb6d*lv!a_?F-s^_5q@v8I@egjTd1a_&HvAbbnMNme(SNPhZPvT-xz{#jSN5YfFp(ni6k3MG<Eb)Uq{(W3ZY}v}^HQ>#t48aDG;eD>kukb@t;UHp&s1y>bUfPmQdr&5m>=HiAfy4}a9Kw7#j!M5VPUl|u@hNhPsXq4)XdR5R1eUGIu$DR46+GSMd2+G_Aj`BEMs9iN?T|IXm96(c_fj}F~;$s&3Iy$NJIn-dLt%Q>K_;ibptAvY8?KqF-B24p9LG?md2Zf;(>Nx3%`pClT*bdPz;)D7y_;!NDNkg3cc2oFD$I1P(Ys^wQm1>h)M*qCA|)MU=23232ZM#n=X*s{Oqx+;>8ujY#<@kmzzdfnL<Gl?|K2mS)kp+2)AEjQTsBAJfAFdD@f6ZM05`<%sK|U23JrPp|V7!Jq#LOrZ(4Sz6@5G(aHnPiry;dWqkcy0u0;n9%w1cNw!5`%TsG(@<OGg#AlzGo&=pyV_rd<Mk(ZG`ipP$Y~X4xg!_&L*UsN=a<wn@kw2=g!Tcz3Xuo8Q)rJ9E{rxX^JY)d06F$Cjml|a<4FEotao)>omL+NdCe2OO#0!b(Ngbdn2$BPQ)GigrXuUIzEM`73(C`bBirLeY&6vE4eN)$_rArW?8rcV|HQRP3WE<t1(AOwDxx}Q6I>s`lFNX)*6$l3rQ`ZI6h%ly%Gk`#U{*A~n-c^r3XBwhoCjLCxg4cZUt{?lyGyfT-BlshA!x`=X$0eyaIcy#u0fWew8;$-`3fW7kCImSu+cp!YrQXhDJ+Rrhd5A)*xF(&KAZjq;ayjPN6*(xUumE1LSg2sC7jMXiu=}qC-#UFQ-sWT|Gk-{c3c@}`;eBg`&G^jGU#%E1p^I_JUw8?_lp_3`uoV`#(3}EUWz?M}%lmP_ES_=-aV#A%C|>We!gHOBn==Imxtu_2bK%C=7txQ52R&E55JRpEmc+^r)Pf87BGtqnzhyI*H!KsZ0>VX8e;<C`&ca+fK9PhUl7$L8CUL|#IiId@!D&81==g;5Bo5O=*7?E!l>XK6WpP!p@xoPAu*lUZc;UPBo`~cCP-a4?7_2~`T=!rQT=eCxaUdA>zBOfP&v%g|l(XGs$Y*hraaXR+$8MkS{v|rN<L_n;@Q+w$!ac8do&F|iM34z$#}SYpz(LHIC9B{XkEG?M5oIB%)kGCOr`*ep-xFgk7RLcZPU5|SmkfjvLqt7nS=-Bp0ZTXi&C#c`M6fzj$Z9N6=FyM=eY|WhtZf-5E3a(@`Av~rs_`WfL|2?+UDIG>Bh3SF0>al2{$E7NnxP%h)Dn}=tGYoou=N>8mp$;450hH0V3Ll0PiIDC-GYQhG6IvmiB6fLDVTBz+L@k^qE~V2D1jy{P4{Zc1Cv@Gl}pR2!eaH}pt6zkF<8U~b6sP&XZt$5Cj>t+V?Yb&bUFLBscTT>yd`#L@Bzx-e*89{On(764NGez{ie&OPgyb~I{kM3o51^0{E~c{(^>A<Fw(+ey+)E5n~K$qk29ya^=K&Y<opuzDE$0Xhg2wutqJZ=g~F_;AG5*Q6sGFUZcDTLmz}ZmrhxE*s<_@rz|9<%Kdwt6IoH{Iqq<jQ!t<vEx~g;B$yt_@C|8I@yu|U@`Q{dB!^|*i;UpdeA&eCno6)B|S5|*_A@i;emq~fq*;O+=q5`{^^o}&oz?=*KJx^XD&mPow#1~~yC>_#tjNYNJ%e()i2sT1k{nuhnDRsjg_)zuh{G`@$x@;UBwTD?!ZpJaznZV!PSzTfzbrJz99B*oRD|iBQUWq$0O6KU0#7q^hP?i{9bnk^i_Lr!L8J|m4%aKjPqgy)aP#;$35i&gPl|_Xg_e?sT4C)BJ*V2jd>MsP@-=T|L_w56>nJ@?zn|Jp8G&4mU_Es*6@uLyY={?3hMIe&C<0HHwKiK_B=*}3jstonx<tuO$_eH+)VXaazi)u1?;E0t_#865;pbszj7ES`ZcZntk5sTrny_oJtcw#!P3^Pn!N^-+&eChz{09oDFV(7EKxl318S#DpB^nLv5=hdMqX&%e^-d|qV)AJoJH4LvM;ebxz%z~-0<-n@b0rGnXxwwL!x*nIsIm`V|;M}!cfV1uH2Yukur+?BEkmx^qB!__*?!MUkTb!~Qkf1HKABDGzT<!nY%)OX@@>RW@+?CO9eKrg9WHW0jd<8!u|B^=aI|DUH*{?Y|+mylVGY%;Y(4q)yFh2@5?CCVR<3z>Zo9#B>ni3t#F6WT#k7D{ygBRgwE*1Crfi0G*Vkw>%;R?_v`Dvl0o1rkI)5;qHlv3Cak>D3>b`2EYo2&SHs-iLgO5lFkL(8C4e((<3*sR=~%wlBaTrt0kj{X-YDTl#lvW>@+<Ui>sll>zAVs5!0g#2Zb_KXXvXuchbBZGbEd7PYxu1fhl&W%k^=KNge#8p15Aw*v=nw1Ei@_2wJsb0VylKri>vvEy#-!#KmY9bLeA;bZw?4AydXGDZDa2eKvr^yrut@sNnBjtro(D{4D?sk1R)Xkcq3`<jnLnXwwIoDkmqQpHv;Lh?d%)|mLimausMd$l}#P2Fqb=sZc+ZH(g5!ny)or2Aq0VyK@PwZL+3EMl{fTesZBPN0h)XNL|(Aeeff}&miG~awXow^`kFcY7nS}Kg|E*e<1gBD^G1VT?4*Fv#|J-fu5kskMejc8FOZ@r|W$Pr(4xXYukAaxYYr|a}U(|q1hKvt0k;ZsxFRBb0E#+p8nAKg_Lp(@B^l%b(k(o-&kn-~DXzm`Y%I*{hncJ6c^3f4f!fk@BBmFt*H-i~SZ4xb`CxSNg0`f7ern=uI}x5-z{-!*um0y(Rd-JgKEI;PX44x2z-z3*{7VxL$^udXGe1~~f>zO+kcd*D$}$M&t7e9be&r9e;t!HENV!MA9vju;irv?`OcH##;Nv#bETBtE_)sF#D_z(%lA*F6NRSsKQISxAs3qzpV*vvhrppHM&50`j|0pHXZpQq7ETmzQ4ofU`F72a*SaKX&jwrDt`t+UMcnLN<A&VMR8@D$3afiYW=;p#Pdj8u{GLyeQwe1Sd+UbKyjt*vOwAJy;`7CyN<~oMHhWwXe|K$xL>$>3v(}66<o2JCC+<1-S4))+8YgH5w2xe^x|?gP%VEp6yZ={#aW=&8{TN2Mo?{I7x=J-!=DK&y6d*I5KNLlcEZuO?NB?1+nqv#}|qo*5uMD8)41ha(|XG8tisjdq$zL?$GNl1Os>-7>;$xbNQg!;ri|_LRN3gKZGdRogn0!0LY2w-^ItVEJPf}Q<y3JdRnx^DmiG2URiK)>`6^nCa?otkix0+2R@+#=h!yJXgWfLzCh;=hPiF<f9MRS52K-T71gx3!#KR=@040m$eOd22cb%r$t?d!$l|%CPrJRQmXhb)ve3%XoJ|#1v%1ib%0gUMf5vuG>2S`rH1?3(&*EHIJ9Y-pMK)AqteF4PXX&M=Q)nSjSfodVSrHy&Sd_V&*lq7OuXqMB>p?LL3U+OG150UDwh-JJsC+BR6R7$xQ13sgfS_aeHbW(UqW-gwz^T%{LyZ_7$ZT6u;4ca0jR1)`$IiXTsRuXuTy+R?&u!uC4uFuj>sUs$)~?kXe8$|Oi*uex;`5}Tl~8(n)*Vhz{)_F1_)_lB1Rl)azRWSJ2KyB~9J3M)PL1j_T~3`mxjQ?A7)^ooM@^!k5dn>e2$`s+DTW{wT$+v*xTww#`G6wI#FH{%n2E?^;?Fs$x;276bhAp20|Iw41{@>DsJj7uZ{6po2tyy$Z423GB!?#<-r9J8ae?6>7dMN5=LSs;wg_f3=0B(%U7qCp#fEUs_=60PCS9Rr?|@=>^v4<n0P-xx%1W>Y?u$|0D75jzZB80V?*gxON%b<{!<9P>8F4DRZfGo(T@Yl`!6UfEuXNVox0UE5G)AgT@+-`7bp+09T;mSufPw9s8tRcgDRUP)dNHw!Ekw|L8<?HJK<KyeC1hkpn?XWWHK<kaL&L{AmPB2<LAorEdc$=42({F%%|9GJkOvlegkkw9)!BFBV+k4=$CzwYHK_z1v7)u_jfzhsTXAH&psv3q`;?#TvqNl}B+Q29Be9JPm+Eu}@$VvNHqs%PquBvezv*?x_-={RS0bZ_XEw|6mRSX-l$kjp56dB$y;j(7?o$6dovq}rweZkhq+agoD&g!(vvmMf2F@;DJvMG{2}R?QP-CZ06Z%l@%bSdLRjm}x80}(_KedmRZyXz-i+p!0is=YTDP*@+32G|z(AyCikH~*GqoG&k0T01L_j1)^P4+~UQ@`&1Igx;0-m;9E(Y%^97y!vDW$8A6BWf<nIt%7ViF0XQ(M4NI4V@N{w?kmyIsRDQDzo|TQKzys3lLS`chS>Jn=;;#=#WcNhw2eni0TO$L4`arNMs5ps#V?w;ZpOo2TKYSv*=h%b#ap9vC2{Fil@)5ffG%fmHWe}esPE^x`^|BP#IaqgelY?b&8Bo_+M**B%&NznS#&1V5U6}?o<vu*^KiL8Frise*3}80tkgT8X5hw0<uI7tz715#Ai9ZWwOcX2p;_#ZvvrsCa~gl!8!?-*ATWz{LwflFYek>V&c^NgUynt;j+m=OAEt7t*BESQgvvH8#*PN9(OR1GE({lxnYU*lJP$xd~t}BkfI?ed{XF^qA!K=oIwwsQoqfZGR_4EJv904b#*-K)iNX-`Z*IVb}LZg;N{3W;%M0qnW!S>xG=UQL&s@Ac$IW;sBf4BXux6Cb$J0}bMXVy=0=W`6IxT15l$9nb-&H1>uh*!G(>7Jj%<mAv{z!SM;|S5)(Cj3cNNl*!<ZbKs-&;Wvas_@>xF3U{Z4}lI6HISUJtZR=8PEqH=npkK7hm_L_(17pAS48VW3}!sD_T#tyhjvl%)wkPseDT?@`1YL0<Q+)bns2L>F2w5pgMOtW2>rKWRbk%vmhs<0D~$6nUkyeaYzAzNf<awAE3<PKnqopXg<jDJ7$6o1Q_?Xi>~&UiJ-r!U`#d{rT4OXku&SAhEVl9M!#7$Ls8uI7VJ9yeVlLCuIApsKG*~!KgX+EPiBxDEWDuRj|8XC;J+&ZXjNTsBQ>8Ony{;RXm6Q&(mHHqV5+!Jj*%%vX_*<(=nQZn!lX>IREk-mZ}Y0Wrw^CX|r{`;cu*co@iLzO)?}JPM7>`xq2nobj>SG-$BcUM){cXggAjn;2z4=Q~dZ80c@cA@h3Xz@O{_Vmvz@p%w^&$%OsNBNG@YKwZW>8ePqHmJ>s)LbZ8=CDSOa7EL9c*Xa*ryT{93%WVR)>KPS$~oGrPv<t5Ze!Sld*6m+A2Ie)Jeie(@$<2)7+t3lNjRI4a2Gy(kk%}WeH=MLzKe+=AgIC)AVMH3KHZLmxf{)CztuGc=2Tu~T_m_9Y;49JO{ulMmucEvAUp*Tzm^U(EVjs531&xf0$Joo0kPW#IvaRyw+FkDyx8!}<wJulfj{EjV9g0aTf=}G<)aB8Wnj8h}NTo2yCmsLZ+WYQ}|u-a#r4(ebHbv;$+sv9c&5-Znv33edVIyxzR9N0?uNMzbbczg(u%eTrI-An?rJ-aWJV{hE(l#sf4x&5YN@jOup;r^=$BBq@4^S|sLXCo$HHtLQ^a?mUpQ0&P{VuL54%PQ^d)u)^(vU7-nk50V(_zk3oNO6QpWOE`5*q}6%Poq_w@1bLk#vn9aarMW+2oCr6am4tU^N5wivF%1wHt3Cf7s=(3^LF=5B<OQ*7=fwpAF5uA-8|-ThHY-8c1**)ft>K96xGoVb#72Wqylzrw@BkdJ%vYGqL{ox2F>v#{1`NLiU-D>J|tSL(df#kcYb<eO0Oyk6%%8)V1X1|{y7;OI4z$Y>w;BHAW~L6_DQr*!*ZLbw^3*!V`aNgp;@cLbd;?l?(kc0yIdx!Aw%JkIv~?59okgPiL9P+v&HD_#!o7Ck{Qtkz=YW4D+@8?+NogjJd&FbFWIn5qli8w8pp2!bvY$D1ZU;;1j*?9GTtj6+9glk%8Mm8Lk&#ZN`E9Nh{!~CFr|lSo1`MlMB%}+>5@MWd;3_6+50%FsvdXHzSh98H&lm@+bikGQbMs~OzdoWE<2LNUfFQ)ksFKjEirzOVQkVkML<Vnw}5im!-2JaTB$j2PZX|q_7c9~h(pShbjDG@WJWeNH3^A|*VG*5I-1S|%ac5sni-edmXil48;%p%PnMrrQxJXuW_;c^iNC|a`2yjlCuJ2BC{|<>4FzzM0Mdo~>7ne?&nyHzNEc%J{<aY-1_Xc#I1|4BN)Ke)x-0VVyeMWJ<h)6~n?kI|iT~Jffw>JVOk-8xR)Ftyu;u8PU8;qWJ)?{7m5fSzgkY3?r`Rirgfsg`nxbcG!7WEU`^Fsv;k6e|9HNyUbhRvsq?otsCdi7rI&~c$Eqn3HHW9{8Lxdmz>gV>;?O=wAObW6IB*XzE6IB)6k*QV1{3klF43NoUqSHe^*-t*q&#Vr3BUkmU3|jOlIG?(CGfWz@mfx;r&h;{~b3ZA$YRsTq+l;@t%mZOjdP{0J{<Op<gT?%-Ijl_!H-%V-n|nuuZImuRRf)pb#TDB+b`vb@Ev6QLpN+%;!*dV8)OMqT8h5$~8=X*~CxIx95OTB6Q<S2UrjgqUxFW!D($HV`tA=NR=ghjyp+aLtmjQqS8V=)T@=&~#v9Z{^hiM0cguZWz>j*D09wwPhsvVGZFJB<Khu`8&B4(J%D>w7&<%<dtQy+nyly`(#9@P<#{db>v>@!xQz`hrh%kuXr##(cGJh+U$<TxvC80!bh=cY?G(g0w$!E}D8&VMLUjwiUuC@UC|C;Es0D{7i^H5}jYXZOT8g(t?wjL@t)GjGJWyB8ucCP0)wqRbJ1F){yiQ59$pLNfClvsF})R&vISYJm=*pinQj$H0o9+5KGfNn{trPf?T3+d+JJ#la$Rn~wzd8sOsOncDcu`tMh;!=(y6MT7=E9``DM(8OI@q3_|1QBZHJL(d#~c*(KNfBM{u0NN)^8DHC-6P)3HBF_K=u@q0*g~mx;c61PdM`ZsBQy{`0w*rB2h7Gn;3#JeFYo?GYJOasGE}kuF9#J=jL_*kPk<mHa9?-E{-K-+2ZD6RuVxmrJYgslv-C3n6{@ZsT$gl_L)N|w<6>pG~R{4=hzWwIgYcl*-cOE2)!VN>j<E7sEk5caT|F#8TCfc_uj5cE}=Jqvkd@AFJRa2?jAICvXh^tC;D^{>H>e`jCp_#B)*eZ?NvESPAwp#A$`&Vx1Q=9dg>6M4)G{qIiF=k;yPw&UV7MUf=mIP#v+rn$h8skn%ES5Cs!0A>2m}=G*yiDr3<Gyog&|)ZTUjlBpTr^RopiKZ<0q%}8Ce5fcdt0a9G$ZltfTC0YF81(nTS>DLMV9IcFJOX^yG!1i!Q?4Wo*TW^t?KvNQu;C?)oTYp!Kc^%zgNNURL*8-E*M>^mT#Mz_Y#HoYjS0Y#EKduH3GMNMbUh8Vv><k^vryn)Qs-BY@8GiDS}>{i^&@wr|4OCnf;FIg3^Qu$DZNli%Jkxj53+$Zi6dsi$7I1jbQHzC4O#SU6fJ`V6D-a*cNVyMSjGdoBBkvgK?;?>F`*AO+5H}CZYeP0BXeT0a08pFoHRQ)S;@>AGN_{lKsjsNArPe(p^tG$+ON#yA+Kb^h0}PX~IYp0AsiSE-MZX6PTH-JiSAGByf&e@5xiSiIe5P9IgFLtWA<>e(N%SzlF<Vq^>z36k9W^_F9WHxPtcLz!*-bK;xi}J&}M4%nS08!=(E1vE`E6;}lMmT*re#%MPkFnRUa=91V~R#B_yq7~bvHYvwzU#-K}+BzpAL=3GqR<2WG*G4H+1uqD{}R47W<=CNZF++>I_QL3E*^a?Ffqo5x#HJ*%P5hamLM^5gdEiaXoMXsa=Tryc;bM8G6fydZ|3=EjX>YfnG#Amf|Ojbs6{T(A%Gl8BvJSzBVtCLO6WnNWo2`hIpldsvBj=76?ONg16uR<OLSmd!!%PAAiu39*?8n{3LYnTw0K4atWrFxV-NW>rGMv%14i%7JgmM<zHSvEJDvh``UU)4ioQ#SmY)mLwNKF$Zib_`;ld`SiTBN9s&!@&TcSMuE^D}3g;dg@vWTi@a80s_Me^d>oOzB52S;ZnS^;Si2~9a=K+TJws(^y!5HMr{O(`ejL1*-kJ1&6PajF8Y-tQp(Di)<zcpx06Q=xJid1Sq}^eA_Br(O`?maBf``LRF*L)v;W+H5I!H-9Mv&FB16ie%zYRducY$^A9v=(B<KWirIU}~E=aLk&L+JyLQfBP2a$Cz@eLwwN*S8&lVP?Z0vcyC8$RS!0(t{8GXQbOYA?xdLxs<&lrvBrBQbosR+7~@J4;=_cb86$#1p#D<Kn##ji_DBm1k}oIPhs*rD(vVSk;@7$__Y_O>N&aBiW2kOO5I+iRL!_?C`z3<%I6oW_vH499#Bl$84J!lGct)jsFc-2f)ziSv$+Fh=S>stSztvlE}Gn*M`Q?p4Q(=b{kDiWoeGiAu(dGxXB4xC7BOa75y4NmBTulv?UT-1M^>9j=|CAL$S#?0C{pG(XlnX4fdtkQ}l?XN>xLM>c>f#oMLG4q({m4Dmf1z+t<b41eZvSP`q-3oT<7(s7?p3*@@H@`1Wnj57$$ffhggaBtLNq<fAnz{z?$%(Z1`uvG>6);^g^MKms&9*_I!uMgo$x|0oNrA)udlAnrs?aL9dzkl?WLx;A8jgMW6w&JZteo5LB~+1|9crRRe<ZlStc8T8t>z1ip!RbthgI)cMUxj_~mz~6h}bJX&@Wc!9`aZ)qwtrtTKP;dW)siD|lN_D;$s(btN31)%!{y+N^zh5NEM3A-{q_8a7kFS7uSEnT92-;1$lIe?({uJhNTeOlQuqS#xl4x|Uir<QZGYR<0Sy$-QG$2L)ten0)*b@(DpP3>wYh#aLwhDaHhn;py?Q)_pJ1od|<>9L#>|N@)&<<+38^iSb6tj~RyO{-gX;pA4EB$0@d1?}6UFYq3kFY^}X{+R?Dv=fm8Q$Mp=>ZOSk`(f_hGwyvnH!8X;zWT2l&;)Va|guq$RD&52Z{ohArGa3O7x~cpzb?-4{#oD0&dkql!rCVN40ZWpoUn7<23v-b&psrT`s7xC^{hzVa$I!+_Y+dO@fECU)wX?;D)_6ZnoG^QrNm9{WzPaWYsZqDiv{0B?hND3SccxYcY+{bHM#I>)44@ZJ@yGLDa*`7WujaYH+@VI)V*8$SMB43H|G(yp73hsOE?gS;>V7f#Q7#l5>~?4f=l2gbZZ&bom0d%1;X&i>b1}>Q#V6K8CFr-;HUSL*Nb1((=$8;WBwou_$_Ag}24u?Ht4&Lw>LzC9+B;32KB?ZEcFSiu4VH^;AThre;9CvHH#_^;oqp)L9P>eG;Ok`5X8h%UfVU08WyHyb0|d+8Jj&SJqe9Qg!WhyR69D0|Ouj1uiZo{E^E4V{}%*$n0$NtM%QKV*sM`R+>XAvydRPlK^1AHMt^?6E|3D`dg|r*=BdH2d$A}CT&L<t46TsCuYAlND)n>YZh6ypNQYMm%tDSPT-r-nbt3X-UM@7ok7-sAyJ@gXv)wpSI7JX0`hMqfx3pztz*cFy1z$6uN!7HHA61GmDD%`_rtd+zkfIb2g=$-TE5mojNH2-4}0k{K-6NUV~4R->!&!GiF*xneYma$Jb(yZQnuKnp&-M?c5f^4qGM-9Qh1ZZGD1GYDp)lxJx*AZ{M2p&N2%As1hknbHii1_&8IEXtNldYVBp^d1M5tV<;&-md)525j?+faNxKm!V&OYDW{Mv?xsM!7Z$<O~&G?OVQELMTaT9pd*sJ{Fm@iQqgr;_9F0tXv?pBxZ6k~qE+;b1|4z;EVK`Cx5uN%=Cm+&-0FR7Z*y{_h=^sfZ*JcNUOmhy;bs)jvzL-drIp@c_9Mc}&fe{B9d36|0*majQTwjun4n}=(*O7pLKJ6hQnycg~UukHeQ0X13XiUZvNU#GETYcjT2SO{(BjBZ}S{c@ImfH$*N?%slJ!DXr??w#!Keh1Li-#JQ}RQhyG6e+@+6Dt#Msn=Ee{s*rAb!eGmCIVoXAVc6$2+!!5xUH;J!o&eq>n39R7O378Ij(u`%++eX=N%+rKM`JY9}__&Zm_BEcKh*OUC7?4o9O0nA+>2v{;9?9LeKrO8S)2wa0Eq978`xftTP#}_sGSFY)=lcJ!5+BS+ju(8Vv)nC4a)Tswo@P%d^7rW+d*;?e9(@?Fl?l^w9K?o>!{vY(>oU{^ID2F&d0zpI1A?f;kFu71?LIy1G~WJs&PCw^vvGX&KS4l*m=oK<)daL;284GsxHT5axYrO1_;#0b5W5^c9uAtoB0zv@-(=5y>z|;B2U-1MniG;5Im0V0wcsD)A$nv4|iNvu>hdkudl1Z7k~fGgTWo$~Ro)b58hKu0KOcnNmtAGRmFyb~n&oh8bqg3=RRX0`>w^1N}6g9WLZ+@tv4a-Ql3<AGh{c8L~DW9kPiTGPoT|;fN5ONVRTBf-wge8jM85k?0{mnX%G(ZGAZrRr!2=*}dg#=NRP2%_;l_nKj&1es##6^Jfp)8M9Sx?+m`it^4j;-}7zASc_JMgH)5u{IsZXq7QFdZSXa}YwdM&?}hK$rFOdqpX%F$4qfZ*XJNZxKKJbYRbhn%4Ik&*(0%pgL#O}Ey}jE`cK)qfvzxf6*g)9WU>71ZO$+&u!ObgoEJh~mf`VZz%E0Jo)zOj3epNo^D6E;HaR2FUJNOM^=qeco5|WbP^C4rzNUqC>0}PN05H>b4FRF}<pnw7n1&WRb`otJDxWs6|RG2`bL4?iaBmzl<SP&a1F_FSVXpFg$mbax|ORc%)FF6ucQwt(M7J*U@9yrKY&oK^$R?lCyTj=0^<n48$`0jU=_v6CLtL*;TXF0Nd%srX)J<jU2Rfwk9y7|ZjHhykIy><J3jK25ghZ%zV{%Pl`pS$zt8M0-{F{AO(e=I2!N@E}j7uf&(ciYzZn?_7i-^VrN{iyDY`>k%Xef_9=vU~5HI_y`c%j?gj@<MISB_5CmUHZb;?bG?&>-O(&FYNdC50&|~{d21$3YS|pzxGnOb>sHU{X2(myWe}Y^)b8N>)KP{u7AJn*X{K^nA)wmb=w@jgC!V_bG!N;bMNj9nKyrf?)>#zbH3dT-}mQ(4?6R!>&DH=+TYxE+jP%e@AiAA+Zw8CaJxO$3w)jm6)JlS`MI*+<)*Ev?VNk5&T;#Y?d~~d<#)G_<M|NxbuVlFUsjD{P1gel0@?h$hYCK+`>$D<vBP~#qehWvf&%jTLVmpr8Ak4%e=~36r!JOYDlulPq=bkhCmty&D=8}}jAW5m0v%d|A(@X2hs9&!fuZ2i!DR4m!_nM5Dj}DTjED!*=>TGJlGzB!Xh=BeFkM$cPsPJC&|v1pTu8QATs}IKh(#dqKtkw1tEh+;2a2eoLW&yekO=y~;Z+{_vN52_+O`4BnN9lE)jwq+u$UqcNHW`pRtfCBRQ_xWf-)Fty-Df*d{(EADJ?(XRF`|gs8?etZO}*KgT`bT<d&zK%W|^kdyaRt)v+pk<^0xNe)uZbUbFj~BQO-qr&OP#yY2m^dlb;7?EmLmXic!bzN`m<fw^v>NeOh15|~s-F(yv0mx>)1%X-M^EAv0bFf5NCZ$eE!<y;`LKm(Z9^*&u?XMfG<&L8Ce?=mga>B8LxnSfKLP-yMF<K<0<16LjQw07F`AYrH48UcP#VQcm0OGS|bcokZdS9Ql#1)eGbn(Ai0H*~A6_1p7#xkWk@nXmPBI%q;MKyw>GgVqLxvpJ(SglOFpOwK1aEM*Dqtl6!V3FL2moNubLcCSkaU2c{Baf3xPL39yah&V)1bO9xmvwzbUgp*HEPc8SJFkdT6rww9tP$r!&Z6_R&&Qd7T$;@Onq)cW5T2O-^3we<f7zGUv+CNwfGAT(7F@uE*5-8eTdjyLL3knJe6WLM0?(s;4f`$_JYDrLo%No(zTb1B2c74jEW%+AOnc;N$Nunlr$;`XO2zMqCv2sDL-z{^vyZvmUSUomd2*=pQX1G@T5(UArjQW2MAqoj%RUA@8VInw`gJn3th!PwwMUDtjR@@+NutBUODnf9%o|w7E;s&t-)G8(>Xr!bO3ko9{4kJdL+N3cplOSoTRFgZXb=uTe&EooeU@b<Cib#fJdQ4wg<s>TOwaW0d6BVbm(N+c|uA81SDub6=(@3;r=W;<OZmhDXADn@0D!eha$!us`o}#YT>i1ZVOguHCDp3@Pz&1p2Bf>f;7#A>XY-~W7Nh4<)n5U$M?62$7Z?+n8K9<dGL6$w8$U3=+pUtYo4-CdcHW(7r?%Do3w@%?({Scu~0XP7`<HBa>{g}G<GE7{6A?p0c&wcwl4kS1Hb<3~0XX{j%;r=hw^mUy-YrK&Iy~mwVLQqP!$Cd)+=L4p*KCEq>Zo}qfAW(WLWVYU3Hg2vze6+1*psZQ+rV`|Dq@V%g$(HF6BN9XtHbjvHhKUO(A`GGoQ-jvq);N|e3Rph!00D{KwN6et5!AupM6OhSjA(FL{wgwbC>SWTsRSgJ21P|%z&Bx`jbeLZ*<xQiCQ&j~r~q0PG{V9SBstz8D~%>&fe%_R7m7M@g<K>Jo4`UauA1AdiR&VYWX8h*h6WG?w>?+C)Z&oMyE|I#xkze{WvmBqn1~`o5P%?{00^HDEg&fySjC_wKryL2Xifb+=-+1x6C)-AP5N|X<V}=xhe!=<fU*F<?O?6;rd6%4B#0_0?7@T9)IvcAfI3V#P-cZ_ZRjY5M({l|j%gdD5sU*`7}g~uv$8A{n#BbQE+{Gx5di1G2&eVMW>BD^f`$qZ5J|yMfrO|^MT=CDnc#e6a-l?-Xd+BZs1i+yCQ6iWFp($@4-N>ElqRJ1-L~A7xjCq9`*Ebsy{+w9$&k}+1-H?HaIvTQR+0wT8Zy*f-w^&<?&(+Er0Ig@*6ly24OVSAcM)u3D4~_mdUmhs@g9OCBId3~j2<L0LXf_Oq`|q=nn<L#9AIQ7>(k}2I3T*;MY<>!g#ZOu`N{0SP%t0>t4+Y<N5@B$n+#Qjkc)=~B$FVQ3{iquE)qnSkUWt<2t+m+2*C!=2IHa4g=|bpPAcC%G9(qt$3{be0tE~%o{r3g<sx#?R4zKyBZJK50y4oz<$`BZ!2%07M4-*7hEBx<t~Q6GEtp_(K?D*=00{~4c$8!+6^@BWCWA?a0VDu(;Y?s*14fhS3P?vrgJZF<!LfK)7{oJyjl2hP@wkVHWdy<w21+m`n~Hs^+ZAv|lcB)d!-k6pn~BQF2Ez~}Q{vflE}E*6p`ak7GLreIcq&lXcr+dp3wMZYEIu$HnN7z61q-(oE-pxjDl9x)JWigQ!iE{iY-pH(cup!G8GL|{bT%3wmCeV+LPg`zR00_whs^rfS$naAyDgGX)94X}KyKETuU7`5P@<;WmJ>BmLRuO(h#O=k-PCNQl2^tN(WKe0O7R4e*r|hdvNBQ0?>oIxxy&L?PL@*dnS{yG>ZC+s5v+QBpaExhmz2(82(&9hT|=A9k}zUipPDI>S+1z;3R?eEa)s6;tu-NL;xnzJ%vddMmK>aeJXN*TO6KwWe#ELw9AH!(PE4|dwdeU5NsG*BrLt}9wD-Y=`j_LCuR%}a?3ekoel3+Ldn@~)uJ`1Z??RN5AAj7~xu>nUbLr2`JkZLe@kDRepK3VBTieG8fjk}A?fzj#Xcdj3x$2T0T+>}=PFYpC?P>(~_2udDq^CN`=plm)qD+U9na<LnV@a<YvXaB`d`+c7BeF&=2qPMa8m*CZIx@0+N1%+EF-jH5Fr7<(&8L%Bx^tGD;|p>*sL`>Z<hqb5peRBYF=k#Q2FJ5Jo=-xQxGE8f>ARLB(TOcBoytz^hx189Dp&ioR<9+ksspqfQf~uAC0y;WX^fUG4*uF<YTTZuC3O<M4Q3)%l1Dl-NTQNN!Xss@A|@(g0Gour>sU5Zj1_4!`H8f_lBsC8s;7!oEQt~&+1#f;FPG?)L>Z41n>$?+mk6mOH=3lP1eBhP5$~jls$`{ljG4znp)ls*{7SGW!6=W%!<L3glT=A`jF4KgPn(oYs!AyJs%WW594Vsn7Zr&ln}!kvNfWdIB6diZHb`)2AEcI>j7MsusnUE%%`(xTRH{!x4x3gQ$fNV3sFBJ~YwLBCBu+-0_~B4if-Vx|uzhqwEEqPEL_sc58^@>?C#hP_6vFk@GF6+H(6VI44-B+C>?1*-m6=UOYp)ePR@beee|rzEx_$`VVejjwFg?6?zphYqo&P;{h48iQt5SS>@1EG!!FV{{dZP-8cM5&#B4`D-@<ek#R;TFJ75@G#p(h%eP&_Z`oO4sQ$;z_XSdx-3SflT##McNun*jg-0FzJv7$7JWNyPDJG>n2Qjr0Q~!pIa%P(|c8DGfwG22tdU0t7?`fB*oH1ORANl6Tn{pAcC#*ECVZEKpQHoW}jkERiGJWPm@XZm#^)_?<60oFA9E!1SzA_c;WI42!l>7qT|Mur&RB*>F^JBkrTuScXKSGXlpXHSOh*mooc1x2`P~HKmgP99<mCEATE5=x~}=ZV?b8Ns_?I8nW3%jRjX^?4BBLY!T`kWm7DI(^MW9`1v^yUvY)tc@!A|#_f$`5~3bh7Pz?HbJ(A#5tq85-vp1@jtN8Wsx;0*=X|W@q|MTUC+rJtx!-UalL(*ffm2+&r&eRZ1+iBocjqRlmhuWLf&zMN2_W@rMA@)dJo<^`JLA|Ur57M(L3V-Ej_nwahDpkm|3o9v+pP#F$?+rqKgzo=X|I*piZ>D0j4d_ZeYqgO#K=ZJJWxi*6VF2;o^gMks7w9~dqze=eE1CE(RFI6`<$T;BOaCPP>W#?gkG#f$Ro={-N1-$x$yUtiQ^?LvByhC<BEQ-8$D;<Rzv)b<)*J-ZsmWm&zCY=gVy+R+bA^}^H4v~wsnmzYHw7!V|kT49dc<b{kNM?%C1l+RP9sEReI<@ZsD6xDr0_~XL{JVgSZIqXA<aJ+)TMhGWO_^0Wh>O_4sx#(!{eBbWAaE%TPn8)aFD|KDXQ3lDt{0h4^}_cy79+YR1Oyvlpt=zGLd*GHyz|p@j~z0-@)Hn0y%?{hmU7ssu}MQy~ul5L;@Hi$s1u-3*6D1)$0+oR;Z?zmf+ZmEZrkdVy=p1hR44Ujmg3EKYKTtwEEbyKtY8Lp)7>yE%R_pdH|%`R#x;YGJ!19b7Q5VitbSIBdwO^XWust>78hcff{&qes#@o$MhIc_X6g^TwvWbFOkge@LDLHVNJ=uNxw^{}no@zN*Q@_ov~-cJKQzs!<Q@e9X?mr)FJY67Oi?A2<t);-V3ubKR3Q0J}lqNHaAT3S07br5>$Ux-IDZLJspIiX}XWB?9;vTM{R+dPmcNJ5+pgdIb};5Ir#VQ<A#;TowbR&^wlWrUXvC%Z{uK0*<muA)JCOM#+jdOjvplb_)SLjK$0Vt=No6TH4$STK9hBIZ#U(eXj!R&E5(2l7TWn0wy=o&fxTn-^FNryS8GIkbzYtCfOfJLJo*Yh9-Q<BCPKqJ(LL1dRo1T^+D;$V4jb5t2;+6P)}KAuHd1Xv!hs$_uTqM_}E+#@0`OaHt8FmJM^PImB0?Ye7d30mb2rGEovwjc%jzKje@TP^$@}_aYx-U2ijR|;@&-3^ohF13}^Ow*_e7VxqNi)Q#d!bo24-u@McWGsmVaQDwCON+e~92)MCr!G0Ku+rj?0`xuyQ{;9Nu^PsgKZpLQ{cB%cEp=h#VTn+nS3JE+riGAD4bi`M%fNRGC!PXU1Z^IRiaYVosimwaF#tw2Wwl4nsp&*As1dXPgTZ@~R?UxL!PkmZvxM&PGINK$JNR$0y+?O&wQ+|0yhh2CcctKKX6lK5ToT2(U}C>@^ljuxY`Y@h8)QQFnAb|nmw8EdQ5bF<)!3oy>}J>OICvy1E?eBz@TUI|bZ4w3w8ilu#rXqRB(_jV5nyR0Bagu@k4xf<JY(1L!3=cnv93btMadVX}A88H|>hfM0op1MORB}T6W6Ed^&gH8@bh=C6CmtyHe4TizBlK7U2or;#$?Z{fIHs;7bzOoLP#dpe1#;^sPhS8<2danGP1E;$b1yjB1&jh}P^XbHyH=<7A^~>cuIgdnRP$LL$uN*D_ELckJ<@8QBA%!ed#M+bdGexqTD_9pSBmW6jlWZ*=XzqOt2_mBN7AmY|@iqgpc!+c%1oa6D4_8F-&Hi)cK~ro6<KCPE7k7S3N5~!G6|_|mjhvL=_&ld&(Ti{)!#^ZazW${9VdN+$IPqgq%|nZ}SlVcxynxQrCJkG1gKS$QLM8E?H8hjJybXdibY(CSDE&{Fc<38t$YQn|qC?03!KjfAoqS$Z?4kp9B|PK51syY!bPU0BK5t24c@ljiAm#Z$QFs`OI%J8aDr!o0=mUcAQJ)+a^j_8z=qDgqIjL$FIO4Gse|uFIdLFp=x#%w#lN4`uM@mC)FH5o`;4b^WARViv);b;xdPU6P8JT$qd609SH`;$OgS<B%XT6m4;u9<$U9|%r4$yz>ZymqOY{sZts=-oc3_ep(r#KSah4;k>yUDN8eX(w^bwnG?r15kolyx;hVx)dg1nlo3Z2<pJ(6A1N)vKS@oV>+wpheg32TM-L1akII3>1Ly<V|)hH^-&BDPA6QwmUqek)NGO4^s5s6*&V%As8);%Coaued1}zwOF20AS0y?7_#UW#~^2|I}!O>azE8Ep<WDi!iCqRdlTjrbVV7!)@ai#=^+k`4{>1IWv_$@u;wvEe3-!~<|zL?k%p0ldM<9y6(QX7_G(1K0DA{VjYjw!f@%;}*zv#o69Jrn8Pi!QIiP!mKf_5k<jS=zEXUbb?6~KRdF*7tVanM3TTwgsGZ_;-WFDK1IKMhNp_9+Xr2H4O8L7#@5kJ>P$Y`*16G|G*NZnFgi|zK<daG9NLl)=Ut2}Y(edbtvS?lK;(V(v{+S*GFWY+>~c6<jif~^*{IS^za97u#ye8Mt6ukoK_U@XH~|NSzAcv|ZFbyySs;kkK2PJEUCufqx9!{l&(K!yb!=q;KkLOm0@0sc8rVlM*RA1y(cOh2`)A)uP(;TgQ5E=j}#dKHmb+=?-t{{va?!=JRqM8RM6$`|*7Umdt6+^_G~KGFB|)?Dx@Xqx+bOW`1+uL)M_4KY!N8fMn)1Oo`a8<-2!N`W#RuI{3Xw#2PAePLx<>d%UIw5M@dnuHf>0C4wuN@FdntJ?}^J5^QOMQejAWVM14rD&OUU>;|Pp<ps_YW9?$VC<%yIy7w@#zc_?L_58<=WdMmF@?Tos!jj*V&@}Z$?jas^nCN8KZO(XkQP*I`N==->ct_f-+m4;ouCv96YQ_5<8YT(7MrGVK1iVIdL7EvrD#FSg5N4*j`;?2_Qw}Wo?I@;g0!dUVVD?>#BS9=3GHP8>*S~gSK0{BuIL{3&T48Z-v5ZG=b{HBf&>?H1p1*&SXVnh8l9YFVN_DVqm!Pa%Pd=!IEnqe2{uFX{fh1k%QT(5Edj{wLFI*AKq!IA^`n?1PE_Z|FlMOp!yQPS9iVREx++A*z}SA<$z^QDQvPKWXhcPeQ1*Kmpn%mu{LCS1Mzlx)w40;E^UiL#OrPuU1oY%s!lwuVXWW&BrY1l&EAq(Eftt$GNvJA8SPwb6pw3P7X7F6_OA8zvM>ilNM`!(9B_Cj%pF^F~{1qprZqP9;;$5{8eG!t1FE20t;;af!y7-^;1WXw{bbVWupX^gV7K3BXQ<v5~z~g+~0O!~!S&S5jU%HJMYfN%J=vU3&D@v}3h0Y7)rn1RhLEbb-9Jc#@-J&D@on~nRB#bSetSyuO8*yjLYf@XDg!nAL%-$3nMM?5Il&$KW?sNxLpDp$6WP04*OSlQOxjc~LAVw;RsfqLpdLuSA_*eGbhiLfx{Gbk_?+6078nWgRojMN;!XLGE-!u7G4MgL^R9-O>8<q4}M;AP@_T1%EwFHop@~H|KxhJ-gq?mIHA3alL+X*r46P0uQBB$o6-=$BEZ-w3ueuIbVk_+8$VU1!v>1a>6CrHZm&Xd<-kHAeM?L6tr+|~+ObgXIEhFTXFy^>My@SWXdmD~d7G7ALfi^ZwzjlA7?juR!fn3_gNE3<d3;BoF<fc4kTg-aVJ#0r9RC<WL;c`&(6705#~ok6fM#jajazBZIdBRSCXC+k+!)LWkz=UKorXMj_XV=H+N8fw0oYIM_e`MQ!Bo^#niqorUWMsW3M0@9s7?Ur|4Hv_Dz7W*fl7}sYJbqn713(IbL3Nm<Up@KO2d=26M5N@{CsVh-ubE%*{+NC-C3tBdGQEusij3$craP&MH5#Y-%*6wrpqtFXm_a!Cwdn+&XhLmsQCF0en0iK$dB_w}=+fzTAgcn26n0jfJENPY8!G)m8BylcxmQVXYK`;p`x>zLwk8g5{|7lMV;I-}{KO|RmYn!HfG-W*6H_+y<i%vRs6`FLpGhzf%fha4lc5mrVN%4^WKUb%X<{F>#OED+|xLT*QIs07^2hj>#X9(Bw=*Aw#unsegAI51AVK4>yuAPm`f#%8JClyf8Dr{WJ8Zx^Gx4{@di!!kewU-a6)JhW4N0_xGYVms~h_&Id)}e<F^=y*Zq;B@rMJd4d0i}ij{F+_jrs2LSNi>rDAQghr%-lLLLOL=R8>+(=v;?(hD20#05lI7ob@DoF#PpG*O9M6Id7zi9u=d!S_&4wCw)Y#*)IH|{>Kyk>c(#D0efhGXnU){rOjCA^`X%RRb{!>O8X1PMR#%g_os#;(O?Dsh>wdk4Mg)&OdQM~XXQag;;#!2ditgX9F2!7_{E$hnoiT=Hi|L}JRv%e;8nDa%f#k~MR*6@;c^l-ZENF6<w-v5k7}ZY;K3-e)VsMDL<zFX=*H3-Y3Ds){|Gu5=VA3yR(znUj+m4je3<16KCmbJi*T~`m>xb_slO;ueX*oa7gO01lNj-G9#p@Q;24-}z2MoC&g8yh*J#JP4h6%sAr5E{D<&bW1`2m}j=o!;+4t+e(1ygk^ZPa%o^(xHi7-7+jy0+cum=%RmS~@yu`=ufJ@FhzZO7p_!2v$~!%f6h!_~ksst7ZNs<`HPUK%f16Sm1{7#=w=G>sjTM--w%@0)*!13f}^cUrdV+hSvW?`4Xl(hPnX|W02uP<Sb$u#jA~&(@roY=9r)P0Wy5f#!{Oy`_iW=W%r4$PXxfgOI8Z2jjsA&{n3C5Lt_!Y)ea5%-oAQrbNc&rCB^M2EI2&{WGgECsAXYj)I)lQxUOE1q9C&&`h>f%NAQ7lBGZ(}e|a>-_lfxUP}Z4~?P|XlTmonF#;@~NoSlL#8Nu=gchm#}32pSS5&*F+Nr-xk{TeTerLlBi7A20vO|+o446ve|mjA73+t%vvMF*rF2Sw)Y5usb4`;6G0J~+D<u1o}hmZDMC@0~i(d&`*r@CYr)7-LyD!)wIbemxY0l>_T`T`;Bl_N?e#6~mZ85b-#q(8dC|HUpz|Cg#QB>Kc#`GVD6ylh<W{l(bdMKbCXn?=%JJSJuN#$q0=S9oPv3E!z*57;`sL@vhO^Oh7;c@+6qc1Br`!63O;ujgEP#CllB=*g0|=G-zL5GD1Murm>wdo*md32~YhO!6?zX3-n{;uHxknX4w@mzw%cfA=gov(FyW2gb?Aijjg6G7R;rOKLcS218E{EMK|@qsHq(6z`0zJy#|OnHD$WDuxtA*fhy}5cd=LoQCguSumR{Kw37q9ZzwB?I^`Mt=afzft+C)V+xRG9J!>w3cjODEq<8?C^Dy(nxE9Ul@b%4HB{T<TkLfGcg)|a<wDt2Spe*93T!N?}t$yl?c>yL6Dg`63jhHA5s)FIFekk$*%d^SmzO5SQ8w2^7uI83;GjVouT&&rMm+GeRn9?huMBFxiQ1v0GIuMKOWNU-KOEo<;Fn`>!2*8&#oaQo88jn~(k_uj%_s6M~9D&Q{8RCl`Z=0;x#ZQtq5atBFjmZzFvwZ4BkVFOEz?8q&z4Up?j_Y@Mh`?L>#-#Ygz&PTX!_3jJ7K<VRm9ni);L0vOjLAp2-TwQT%gt>SruQA?6K%c<KfU5MNf_6g-Wg5TTtTM2k);0XgOC2}rPW`(D%ZMic?GxZFXcVA;5jQ(DwFdR$gS4!-3Lm)5Z}4eiw_NKWxbM8R_Mb|-OIo`cJ2c>5L$yRrmae57jRRn#1=el+6}hbcn$V1J9StqWAS66esl@ywBSv_VJJ6xdm*B9;c1>tf6VTRK^T%UkrvN!&#QW}S(nzT_y=dsJv}rWqznZ&ZxbLHY}9Z$^4o%apornBH71cDs%Bl+50JhJ`XCb4>(YREF%D^%Aj99A6at0hI@(;t6YYjI5yHF!w5NE(3MSx}SFm*QJX)7+cOGr+)T|SCHUGh_A5I^=fey60xkV1E_2F?hI=W?_UjR{A+gwi&rck4CRuJTRd|2C6c<e<?U-U)9bq^Eb3L&d-t))GTXb!O(9?H#He)GWr?Kp90yxfs1&T+@FCY#EVhnoQ+;!C~GOV&FclrO$CR6)N!po0TTb;+0xI)s$A#p36?8%Jvv-!kJ=!cm-3F@2y&zrii|V&d9o{YkU?z0ZO6jDd@Ajm3~#%By1Aek)N1!GStQf?4Zi<?oa}HL~&0JLvJ(r-`LXGvL;4n&)aMkzj&%{<2P~t68g{Fx-VK$h@a*{lc)PM2!80f}d_iw@D4D7lJVK%0BLiUo)0L#3~V_R$B&ALH<x9K29Riag_wUFbAqJg*v6!ZATSpB4u0;2QuNljbK6E0C;4+N#m@iV8CG%z9r^gaK#Zm))ah7=yFIZ;ovTl8Qh``5SCv=QXWVLuGEt7D4L_KX{BK729-+|7gwWf0LdK4;p?XBOpBQ=Xd-e<I!8u$NtMF0*zi$ZQ55YR!d+9}S&NuMkAlrRgqzb={x#vcfO|wXD5)aG2<;^bzM-UVpR*93`n|d(v*@X?l2mNd%hGp#J#a6(J#=&Y86YHOU^#&RrjSSqedgZ?`aiqvL6C4FJa)^kNyEhB3WR^7SeknDSr`k+DWK%zarSEJ|8jJNGO{aS?E1!DJQ9(8^bQ<aU>kbzr=Vz1hwj<C5-oM|%b5BEs(T`YsUwZG<O3%7c3K%CCIO_oLP2lMRM(i#Cc+CzJZ(w4Uwky&(Pg%DYbs=XTqGj^9YBu+rV#e=t^{Qp2FwkprhKRpwRB1-bRDkEcqjI$|DHQe>x=3U=xx+Q|Iiw+l!h*p&tX>$;i-aW@<X@V<^w4W?JshjIANYc)=c6%y!P>_g&-ih*7g7$;CGq-!B!iqXg)hO<9w!0ryyd7SSADBsqSOU@C3JGm+K{FY@5RaE-4>`o>rURvf(daKx&a9m^0A~d6|m({k$#D=If-*GuD6Ne!qZv*n=iOd24Gdx`m`gHUDGEg-r6CW(zs0gI_(+N#$eTKwJCob`PGzJg>E8a=A%<d{V&;*baCl$+6zG>|>#TxiSE2o;Y?`T<%*+e%qNY<m3}<B((haCEOqpb~C}QmVEANDxV%@FL+gVAmj?|ng>4#K9E)$@VO0Z!>+*L2P0`lLXd1XI4gV1J+OCgD@`9o8>>E10UbwUjYYTpbE?d?162#U=Sq0;a@sYzjP@QWow-2>YI13&8&?QJRS_hh4d;Ab0YO~Ed2rEe=+@d5S2Sf@#|@m<1*LSxr?h*1aBg_9H6iT{+}B+qwXR8<!MV<+A`}~6c6P%MWHU)dydx<r4QGpuEG^!4m$Fhb3ZHtvtgJb((C47{n(P>c+lgVvj8ojv*lJy+sXbts4z3t}OHYo$R5=DyIS4dbOD4r3McN@7x2WV5nqFH_Dsr`U!W8?2Ia@Xn6<4qChI_hE!udpsDeliFNXq1um=Z|pv)v_=lNb$^&q#WDvDG<oWeQRBY)rPi!hUG+fcXY^6)mXdNY7H<z3uv*`!+V>Yg*UaD0peewEPBZ?_o$LbAfMcveMnco0%Dh(G!^8jn8C3rWXAur9z1o1;GfhwLO-gn)}{vQog+>yM%8-4a?X;+3&@55kmZ%$W^5~mMkOG&f_7nQJuZX<ip3{`@y8d;1Q1tD~axHE0_Q9v>Bqj9jAHJPI!cS8@<(XxWVSClVbFhG>SW^DinXJTD|wZedoa;kD4X7SNy0Hu&JO0+!)$fE&%q|xDl<rUaN8!c$AuFmX~flVO8;WXc1C@WrQ$c7ggRXj<3`}2_$1Go}LueWBgw)SM2dy_PAH@(L#X{lC|gq4WaY~+!Wwige2V|tJNyFq4r}VdO$yBC@!^rs=0l$_M~E?S(FURc8tW|;Xc>ZMmWVLaSZLFJ+`$i6+Ds=0r?8<<hh<`r(mEmR9F?cW>X);g23JQNgPzo)?>1)^SOmYkj&t9U@waCO@V3rkGYWQqM8Gwu|S0z(@kJG`v9Z-vx3r&C4v<%A|=q-bKgYz=0bLvi>9ZuKP@T7dXL*-K{3Vt;w{vANbf~PW5A<ip;?d4>IMCFH>+_oalYBA)H|k&b4>OguXz~Yjn>J5%b)v4*1_OADM<>VtBKsyprE>uyQFtP51i+^v7&v7p7NWMhH~?p4<u3fAV{KJoXiJN^mLiCAdlnZ{evxqtGb_uK~*$dXEbi@_sV$*$C({uT8!uKWoJ!<p>}!0y4j^@L1GCwDY<**k`QX&^-5Ddt7x)$_)eE_V7y3CGY3<GgqL^XcO6NP{A!?S^BcH`k|bO0Jw=$3OV5`<wNWIUcqAI&0^C;As9e7cL7}iX-XyloAEY!X|4R@sg?+)a;!8>tseW2waU>yO-w^Rd3-|#-?1U%E6whP8|GZx=1RYYW=VQoNL+c0}2<?PE&tf-Qq8-0cQOkVf0AXIUhQbezxuTEGd!UarF|vgLE=6OuB~;}qe`m66=MNdSNwm^OQn_5+5E`P&wl2aP50ItJhDo6dpi)@4d<3Pa*1d1AoRQvD+G6z0z;1!CAnrp}zo!=n6aRPS7?}qXY9ZLJe1K_*THFp9bh06E;6wwjMH$SWh6*NVO>*XnJ8E5)-F9+!?urVP`DBkpjSG?j#yjVnhh|VMyrD|N+Ws$XobB(kPSj4XxDlS&w;yy#lZGco0>JHn>Aai6&sVC94Krx9J9y<0nJy`{TFWF3Iyvk?<MS~(plH?1uDt~>hFLCCI9*bL#cHF+$02^8BHVp9UmZR;+IEV<s|JN99E~nW+m#J5pTfZ$4xg=(?Z^6U@Dn%;8abx^RUUjAYT{w(TW8xt2s_7DHOy1+MRf_$jD)~bBADi&KbeUG$*u+h;nKX`th4H)c56*UL&AqFec#8n{{Sr0yrJ!Ft|s6KZvXcf6%eFWS)eY>dv$rx*gNgxVrlk0^acSa8;z0Ya2R8)aZhmeq(s{Z&TvlUJDLST%ra9nd-f}8m(kz5D{}w@)673fWlnF~*iphm!R#s0&oB@z1)^f)vWs_#AXdQWHHUpOML{~SwTdez2y{q&Y`)Yq@`%Afh>c)LKEx@%#1VJ?ymLX*74{g&Vx^yq6o2N54zy_X4N**sOv~y%%UtZ*H>!Dw-S6e~+65@C8}2TnpbO0~HJ1;De#yjJ%{zHBmH2}8qXq-Ub=b><S7}B7gEp-|nOP_b5ACnZ2>L;qE`LNZ%3RDxWF{91UB*NuMvj^eKN|t2tf!fkkgDeH2<ZXGe?&*qB1H7N7}V^W<Ua*=iwn17`sog8iY%YtH+x1)kC@1sC#1K%;dgkqrXvknnAvohp4N#+ZHt^?Wl3^fg5uWW&FY3GM>y8}S7lWz{kNEpJaM#{q9z&kmV-6VmSF;2ZMJa6lYx;YCi^|SCgsvUV1m8j8XQK3pgjWUe&hV(o4FZRz`~qm#3eWth!zgJL(gi>3f;=*3h{V3I+?J^t#|e7HApQR!2nS?4U9VwclIt{E3is4jpR|_naV9D%$B0j$VOvjm}5}kgdnX?A28PUHi<bFC85e_T2VEAQCsnc|2jWcuEJIP3KC2!7z1nbwF=WqVdoQYwZ%t)5Nn&8kfy{(Qkv<<qMqIhsEoe35)u0i!uEzil+hJ%ln3Lrb6|l5W!e>jWuof~TL90FT&hj$M2!Sxs3J6xO~a0qU^C(-zdzdc+*bT*q}B)iRZ9h|IIzYM&#-MA%x=ChlY&3Ii?O!jt1LbSCdW3c?B&gHTG2FgASd0&imc5G&qj0IX0h9K#(j80G<XrjY}82hz`_s?P`8R0O3I9caw2hKr#jAUhDdZql>kFG2%UCc?Ej&<oF=9kPVNl2OfM@5wuhuT9NK8tZNLd1vl14!f=KOb^XeJYGpT1rwpeY#$k%Qm$sy(O<Cu211U6=QEvzkC)_>5_-%q<V_ojU|!|1M!Zf+z!sS9r0NTjhWW<kzIo><}&R3{Uz<>b1WeBfc&Wm53fDDzZg`HRciE_vfoe=u0u=Byc3>VGWDRX`Y<H!dbxpyO<L^)~7LdRxHP0U1g=dq#q5Kz@tw(5~3IVsY~8+T9|>ueu7Zo)q*qU5Jfstq_#vMmf(8x^pm?QHKatdao5rdkuu4h0xK*5iI@5ku=X|3rb8L96%fdma;%uscQ~wO<{)G8mddhy6d}3#>t#CHi#G`)Tk{0acoiUP1WYAR))*6z#i2%SLxpTnR6Q!{&@V}&w9BVOyYUD=ava60tAfVtD30Mqyi_(H#m*WFN|iBE(j5{GxNS4XLW&9E7^PAK~R*hOPP`rcpZdFVtM?{T%!0E2M2cO1V-Jd(X1?wC3U8OP^32jmuDld)taLU4|Q5a&IF!FBoZ104M0kslBkWYzDM_vFtTx2+Qs??8)!Wo{aGYsw6@p<n29bpwSAxj0b7RwuJAYcWG$~xf5*V4GaE8cjdh)+BVa{CZ9&flk_;IELn_ND(|0)us4jNtP~)-HS0(_?bPEheLbA=VgVcXO3$j5L0Lh>89-ASG0U3tzk7n((sl~c%t<rcyC#zaIkL(6xW2rn=v=Y%5#U$S%cXD=6_?Ih=KqixG_ZCy8Y#?E0A2e5H2i{2cUco>0ViV7Q!x6*_xjK<woe(<0KlT+a*1?@Dk>>9J)J>CYt)nx?`n%`DlP}`INHahJF>Z)~4i1CZ1cl8!*2GR%6Q4rXrb(l_tNLL^CXt;JlOO)M+V!ke4QrB!I@<oxAfo>frFH6PAx^1+9fR;2LsAt8MKA3oAl{*tJyuNJiAJaIDtYI16}`0)Nw7PH+Ua&yXb@M~VQfO^K^Sc<MEvMdY8=oPPfpz7V@hL1b)$Fv6rBSrH0yMobRRo~Gq?B)&}kom0nJ_=h5!Ol*|iEZDwA{g93WdgXv0mN$g2IHfc7n;1B!9ez9otXv2xS)1#M_fE2rS4?hcO{sc4f9s8WP%vSRFEB@Nj2=}%g9z5R8OVzQQEk==F-x(u`t%XUt*<%n~)Egb3w8)-COvR(B}nKHI0yAf}x%@#Rm>js*+UT*sXoFEY`bih~Ch@qn&3Vy#^)$f1lszTs3FAgD{8acjmXcjULHCA>JruIh6U8Ql_ZHJ#3EGgLF%4<OnP2!lMQn~45GMKGl6U@WKjDl?|bAg+@+oJlW?sY_Ub`4-ZL){PT?!GGWLavNvg$h=?{$G|waFIHl#n*!<73*Exri!|tkgns=o+M59vdNN?^gXQtCbt3Y*+*h*0l2j9j;N$gH^U6aA(>}nt<$%1`I~Qk1{bE-7bYeUFeoTsl>ih`$ufn~RoDw&u`?L*<3%TG7!IM_P6x3HkIVe>c<HWDT)YeMj)b;K6Q6|Lmbw|dn8(ntFIdskEh+=zP>Vbw_UW^)hbnW;W?w%e91^TfE2-vFvkf7sHS;A&+^F^ab>r5Msgj0d(u?wsGnG(CvDc2cr*0x&*@Hnqew_QulCd1z%iMj~L2EM&8K|#)!qD(@!~pq1m}GUp%t@=o$_uAJj~x2@xokWNV4lYuuw?)zi5b9`W_i|*6Q&aF;DS5!#K*RWgWMz2R2My};;M7o8G?<f*@*Sqcy<JI2W=og93o(iS+1<uaWoHkGqff4{Ps5`Yx8MN1o2sNivWGpq<&<nlU;tS(2^xiClWIr(KdT7!H+0w7_W7FG=^0I){o&3jXKFJ$1fQfNohs^Ri<O5LQmmDz`kN;?)24mvO7h@|DQu1FFiowhi$_m2povL#ih(MI$RgWp&{x>>zkXm+4xw3@19jmH(6f4O64(e?kM#YNHVdUF!Err?osu{BVr|$lS$|Vj%~CQjv|;Iu+#=)o*6ho#Vhs`4V*S!Fk=jN6M)XsWC@c?5#d9Y3b@Or(Crv;Rd_Vm?eiUn&GnVw`LdgBbicEg&#Rii->d3QI22&JceNTmksqj39if^a{?e}R#Gj>IaX5NAn|_uHEu6?QaG?^&=}~sI%2NMmfLuR#!^j|iLsPhqj6<?8$4ikM)~rq0z}G`M_wosLZ+hSFusq29v}&jgO-lM&3@_YAIbSnzXf6D?f(i|<kD0c5Xd^?~&9~E(_$Je;7J@h+OrC?<pnP6T5L;o|4F63{H|O*AfFfE%ZMnOVcS=daFc1xT?&}_BKrd!pAy1H6s-&r)T+@K<q$X~axhIA7de1MGWEIwkO3g-8Yw*#tF8Tu9rkR8ptYx}Nr&Y^9ooVprK)oZlm^{bKrA#)XkM$I`^NHApKZOjo`*Muai5G(};8x0uxb+6kWI>#JQ+!!nFuuFGooFl}-B63YB61hwgKk;V4$~4UZ@}0iQ>+g^w4Y8$WrZ+3Y~B=;Q&Hpq_j@wL)YEz{&e(}kO=LWEF?0%(yXhPqbj|%YOm2#qQUq?N`s2@);^N)6u`2+n5urSLJWPO+?Af=WpIM@#?~_{3>i#_kr?AE!vfL0ETs4)`Kegw8gb{8{gi@1h$*g;FJi!_KVo1Zc=PdqlTo2;oQ~p)9vyttMg$P7Mw6hnY3?LrDapFpMG#K!X@tE`hyP-8BtLf5`fVz#{{x5jMo1WZ{6^d~3YF%h758Vl5Ut&}*@bGhO%vYP`kNnFFo7MSF)h7oJqUyg9R-JoBZdl@*wY6mx$SE<T)fO<!kfUK#NxI8#dyOikG4271t#Sjf?OD2TD15cP^hoT)zm)4JoKvL>EputHuQMXXV`<J7KBi#$30mtC|74BXhi@Fd4mVDRJ5d_{d|o4#Zyr0X>@O+nFyTo|+#t*yQio*>N~dkdI_i|1854=%>H~r?VR}PcVWdn~DgM4LD7%tq1LcZ_OggnlNM}NykMpGErAb3_<d!`qP}6q3p<uv-_qdUU+H8l<x9T>obvP6^n7n$?8yEvEtu}7~J?ZjJlfp1li*Dw4`PB9ejNG-Nlyn~exN!ONXNkQ4AwsI~VTW>fJM7d2u#bfQo+kmf^{Yud@}Z{;^BPEx8K6v<p;SUePwfUvf|!f22{nfUOVhjD8;1`O=b+n<Oz@N8oTnRtC3yNJ23fDtnO`HR8bnBqg!Wly+F)8Ja6)Ayu-~9Dh5N#*2#-u0eWS&1Vw~$6(v?PFk8l^Hr{n0T$^^3NrY}nt%o%i227=pf0h58?l@7;#<B0muQxsdqCum17r>Rdskfqy{;?+y&I4s1w9To`|ZQhV}4Ep}2Y7K7H)Omg_f-vcfUQ#Jr65{cghy*HGdbAC_yA2&RVj4)VL<j;A8-tC3)S7o70_gN6*2PnxLnPSgTN4lxFKvZLgnW#~+cY+TC2dv@ZQPB;T0@5PJkqrCq?OFVh_f&khpGVBObINT<Xps=vwOu*$t*=e0yhzwc7S+<WV1ynqu%&2?E>2g1V8Rz2X7u90p@@T6zyH1Bq)!0hgyTLBozg{!OCaHd;W(SI(qzHi)JHVKp~`<r|NVhKUpl)wI~9SxrPA(HQpMMbqvQuhrQ*wZxAW&TqKC*e_?z=wAvp*qGB>FXI96!X)xO^^1HG(T<AU^i!-c<tCW72h{+Ea=AC8Xrd8TO2A^wxv`0yGBisHgH83scvWn4QI2n45dJ8uCs`)|QroO{}k*jVJfR%T*Y0vQ=Z^-1)3JZ!Y1~Cvy7qN+ut9%vI*gemXfs+Kv7R8{ttC93lqhb(~tTdHOEvt<jnyz?OdiJ`{Clln4pk9^2W^zYOjBGOb6?iZuGaa=2azj2B4z+w<c3Mp?Xj&uf7u$YGtXp^*z>K*Tq+rrSZ*l%F<1p{ZBSGBpV_W8)^SjV7DR~VFj<FYd5z2dU`WF~P$526ygwz^t%7&jU8PHPUykFEo!^mJ#c70dXLIES-dwRIO(GYZccfLDV=j<2(EYy5+o=7o*!BLIpwEiWu2D2fWF5f_^_z)w;f;&(Guw(6C+LCE!R^tRqI3n6<y4S?Qo^PYH{tO7-48+?^xQSWj%q^b{hA7j?5%sY{#)Gr}{!?4m<b2(^Guc?xb!`rhIjPbX9@O}lA+sA9*0CS2clu>4e}O1=O)hA`?Tw(%WaLw+Fh}-bBaQ}k^hl&DqY|mGLY01Z1<YMc6W2}<sao5CSiRpbL5sqXoEV!5T_77LCnsK=sAoG0p94SW2g5Kdn#rU0#B}LM3%J;b0%5j<nS(`43m_x0(srY>RLXOcDnC^llY)RN2y>(OE{uRc`BVnWS9Qu_O$Pw@%xPmR#EBu_wi#wlxx}v&+fz!+^}MTr**2w>JE(_;fQGlg01=To8Yq$oGR!S2Z26dyjZ**e9+#>?iOp7&a717D?Znvz6@=I}8r}vdhhd3NaSNs(h18!+(?`Ks^=KG=!ZWr^ZwKb04dq{!x>z?4kV7e-UIs4tl}r@!nW2urahVwC6}B~TR#uzbW-Ob#t>~R|q0S`dk=JK6J}pV)Stemc%P1U@K`u!4oEi%<9hnE=HH}0w7ng7$gRhhS#a??L1<7o!^uI4NXrp$*qlWL-031v{QjQb2kB2xVc_t-$8ibb#jj}+c7X!SWAj5;1OllUi-^{5*0IOwSo$_FyA$^OHe_V*PpmWv*+Lx);_U*|UVP^`Xm<EFF@A22nu5TX)RPhM92gnfbke*T5+L)R1d8&w$B2X0KAzecUFiS7D%gQ9mR8nkLvuj~fm2l~rUfPAm`|cIlDys05#N3A{5I<r`cq?yzoRnx$n+Ng@2e6aQbREeO72c3;b3!#MLecvK;3s0=j|`0yW#XrlwDjOy%GduMmzgq0o*&ZyHJ(`1=oVr38&2okavioKKc8<~w<B9Z#IR0gX0l?HGR`BMED_9a+@|@osE_+cagbr%EQs4-sLPm)6td+u`!6s!-kR<hNAzJVQTx<@f^-PcQ+Ys`YJ%SqVYbG_vmk0SX$OraEGf_Nc#$&WLP!fAjB{7N^F-<tK3KBeGbb9nW9$+0n;BT?_Y1~Be9+MX=?kUcR>-wbu^G`7pdE0CwIO@inW8T2$}MrsrA5NA&@>h0sAu6YJ)62gj*^9v88HHV^tEZ3#-}He-QERX!1W?y&sR60eANF+hJu<(Og_&g3imEiBCk_J7+*(15{v|l_@<ZcpN}zQn06)&4$DCcuIGWGuAn=KMU6gAj<BO~`wR2`<<_z`p?MWW*QJLemYYP5SS#eeH(n=4q_POINoZ(ivfdu8>1Jv!-j-9bet@?C7-Se6@EIYs!Ye;3WEsnjBIF}OV1+djE1ikvYlOk|S|=pd8OLFhIf9aV#P%~fIi5J7$_Av+ap`Q_OXNN6g-jQjNo0KRT+m+Pp(i4WMXF10#!@VjF5Ojm78dkz>JV*^9)67!Kln8J`B)9IWIIZ8_lDjUVMNJ>LnPnEbuW>$CEjd@vL`Cq&2i)Mzx;oftM7oDE|+&qt5H8;RYP6eFXSQS76xTy7SefiEg!AKp5v@CF}5f+AFcT=p_uuUh5SnGtjndVHIjbL(?pa7DuK%r$&?7T?oe}R$<u5aL-GVx-7?zz8O{%!DgPnv`v6-|SuW{O&vKX*m0{79J*rtUwkfq6Wpq9}6_NykN`&vWiPx93x+Odhgle%2r`ared=;0S8p0v?*36N>w&2({zwPRqd{$e-etA;%#2=gG_GC)vrb_sQHb-p|qU1>E$c0`b1VL3@N^~o=OE%tDD&A6(5lVHPN3Df~OydkK^;CaMArBar%iaOPMO}w=Qrv;GOiP<qJ7ks&#9(s>Xa>oNBP^%N5qT&D6Z|j?>^eE0B*}*K5TF3g(HW))l5I8H{Q3J0Ou5VgLeW^5bXk^I$eMp{q7$!)V9$4)ZZzsdA7av0(`1{G5UqK<1Za!cZ3dJJ<;&h2W2*w5U>(q!L@GMG3Uqmu4$uHLa{BZHanc}{e+C{bP;kiW$P5y<8=27y^y0w=W`c`034BDcI`=AU>2_)TT<a+V+=s5Cud)CuT0g{*K?gyP*d`46c2Bw3W@-X7a3ag}T?AYz2@(`)*0PJwev)k@AS}4Jq<WASpn!;b?bQdNxsW@~5mwA4f2~x&keX+0Z6<&M4#{zpUaE68MUy;g`IDQ(yBczS_(A}$;*56y7+%HcrR0BlL2^!kM6kNoj!3*>#ohS8ISxjvrri<vAPOFpy+4>!&UMaGzw|NoHIVHg=lZR<%vi$X^yot0i{1p^d=`uXormXt_$pr`aWm{m#?Rm&`q+z7&{UZG+-p&(LPzMnVU}f!V{_Le1`uxGF2}ws7om-a=nl!--cGs~G1AJ`%7xpfobSkGxR9J;q!t)}aJsZtY@?DfmV3P)1PBV=0(WOGs({(7#zNvPasdL(467>Z2Y?`hmCgAU!b-p~V^FwYr5ePRa(hHYKm&@7tQIrLKY~NCn~Q~}%Q3wSQs>9V#SY_%7a=<4pRPB-S+|puTN~pJ4YXgtNTFd=Av9dq_pVECN1dm1M)Vf`V*&rPlVW2~fx2-2l7Ls@h%5@nT=?|P(n4vND&}tq`l>H<ohX-{7f&_f*}y$K{7oa!^hguO;=>ed4CmewemXN-Mb5BZwq#)BZ$wdJ%8Lh$bjrkd4l*sV!l!&2;Cg^O6q9OR9hmz^3^kJyQN*i2ZY?_`4MOi(sBdUghS$ap7JW~^2RD%B`lGW)wBvQV)YCnZ?hbE|V<sFmUJWW1z)aR2R<vMidr%t^{)eUP2?quq;EcaF5i=X#d_jm50=Zp>%sw?@W3FbjsU3T5n@2lRr)3zjv;HWlFD6cjP_|iCYcqDx1H+?b+uoy|>5LK2CF(rxKDZS9b@f(R2|b)E%5n-YlwE7b<HLh2RJ7PXNKR`{oO^qlcsRJq6o%o#0$&&a1Y{kTdc=sVBx2&a$$MQg<UV4Jvt&rN<PfAjR_G!yCum<S8e&7yMmtu72fO$jib490E}oxaCIunISPN}0<<3r;eTCKRwa?%FSYjQD(`>GL68;7eS&e;_sI^_f9UmcxqhFL>&p~Ss!2mpgN2p7UU%xs<8M&|*a{=d@_u_z-(1a%X)?aA1gl}$OdDIx4MrI+}Q4J7)v<wPnhz$?86>-Lquz`rr=GXw3(u_EgUg3Pg34%01dJ=Z+YN?4Pu*F{bwT2I^IJopdh<Rx*H*Xm$wP0?55Id$1NW$Iz=1}~{?SJ{~|1>HLb`%Ts!M$zZKpGxZnT!$MEn+7aCn96Bh$8M|yx0Yst~)#_h1{Qt8UAJ*aJD^V<3zV&gDA=Z=4m?l<L(7j%Delw4Ww94;~r2siNRp6Sw(=D7KJzL?`#U>`qN4w3N#M1l&<mYqTWDa2r-%5{8Dki_Q^c%PKU|{$FdGymQqXMnYeC*))zjYLcM0zN8n^S1jKKPeQH}em~IA2;xIS-m=UE<?5@|HZU-LX-c_{Q_Jk38^`vHI@-pp3cN)e53@%YA(l+UZY`}Yp#g4P~fd1}`yB1k~p}NLfkCmT{e3uG-1^|Cm#pbJN7dGHA$IbjCJ5ThhCv+VJv&+lWNBTm%PcfO~h}Q05ub3>}8MTD6f*5q<u4sn|nN%y4{4TPs13_l6ZND$A0GpyzP@>P%z7J)PF&8#-RG9`BGI86OvXotjD_*7Ym(P$wA3R>2t0yZ)BPq6ddAhF=HdhmKB5a%{(4)s}LN>GS*9Q@+cyCK27a60GQbe+@WgPv^7-hM5h58ViOjo>l4@oyx%7x+xx#K}jGcO_oi4zUvd@3pTOPF4)_M0j)U}FX(BV8IV5(xKHMCZcrN19c0Y%2?a*2B*}jYz&C2*!YVsLj>uub9^H=;J8%`rLina<L~o2b0)y(ZhJbIpITE#Seq>dH(HlU(*y0^X{lw4_o;_q@Sr!XbG5S3#p1+^w}#=biLCf4%Bm&mUWyFlPKTQB5)pawvJK7R{@-+#5ZL|UyxvopW=pqHLpH)<NBdtr6XIvfVX_^$)iUZHw?7}U^7?(Oy;<4a1%2ewi!H_=cng)EMX^lrc33uElRn~9Eo>rx6f_|K|amku^l=$HPuVl81mKxsIYo@*rqi*W+f3@DLM-;OVB%e?eqi=9L3N&L6_XZoOZjtwN>nVQpL)v++5roDIp4x*f?KAn-2w+aKX74L_bs5j&`{d3<b_@H)f1R_2_XO2XE7GkT}$X8i3NkStAB;f!hXucVN(L)qWsa^OUqnh<<wFIHK&k66FXDoH>6pP@`?5Rl8Nb&a|g>DFZ^CBkk21Dpo6v+i_G}o*CWs@KymHjDrL62-EwZiy9D>?1^<qPcE9Z9JRN=vQE|dZ?0qLiU&=xY#~38P%=3JEDn(E)xV$AYTK8%rXu@<GBd2Y{TWY4V1FZz$GrS~H)TnTIzjYDT=x5jjq0PV-+D|A`l{96G9KA&gVmJxUqK*v?+fq@nc{w$XOC9G!<4&6I>4;eaPkG+%%t-l^V8qVR9@kHS*xL4@k!ie&Dg&PBVZs$03CC+{2p9kaKq^%=4)dUtJ4uLWEe8+al<3QUc3;F(oD$+8?8x6p!S2G&iu#XPlH%v()f0USuopaGcX>@IHi3$D8mqn6zEpQ0jb@?dWZGQC3qWA2QQGa`ad>t&Luhn_*1$8^;!5FTH<cz^H5unfiFFHFg&9ZEH8JjpyV}d4K^o9adOA%d-DS5d+MMDxMmMuf(RBn(n?9~_m#<lh6O4t&MTV`f8gkR9WPqo7GOeg&eQ364H9OICXHua<zY3BI)6+kG+n?jYwa?DS9EkZnR4Wd*v=J*uo;YsfhQPiUN`(@QPdTFag63NZ-jNn0=&vS<N=uwbr&~C!-u!VNq6-zzfeJW_hw3ZKwVES&!f>Z?-XEe@}-h@;+ZkHIOLuO80=nDJv2J3z~T3f)Z#VrE%^i`iYB-p7Lv}cu*bpO9o~gAaQUR_NBpzK8(mjb;#|q)M~=phyC7ATwuuR%fU#e{s``bQ$d@!jW{nm^a-~9`??Kb632m^{1T6nr-#-Q5^}*Ksv?4LXj^nPYw;x)QCGR@QRD-SF+5}ZqGFc-TD;P|CA`{aJg<e-L&WrO`Ux8Am0MVGq{e^kr$k*Ro%?|r36!|HOLy2F*ym?Nc=9pQVt3;dWakWs1*lMRPtSN%4>bfcwgbXb{84#!>QG#vqi-uH$I-Hw`ICg9y?Eb?to(uhj5m&l&-ez&31Y<$~5<Qp!ZYueNJu@v&E$0+w+A4sUH}7wvUe6qFb@t_ze5#!^d~6|1sqV!Fqm$c0p`7espUS`2cp0&Bc+vp<Um^0vP#;#!d*`KD+U6$fyMm$d@r3ds5#im-zzSpK<>XZI%dI_jK`>|=Ih_v_7fiW$G2>=#)U@?Dg&AVxq>)9S60!rEgG<EeIm~0*d6B=mKoMG4x<k-IqNiR|OLc@K4R0@j5I`<Wfu}2aL@}-CVmPZuaf8X2<~V05SLyAeM#e8NOfQ`@=9}l~iwx!*Q5%>Ilry;T-W-~wnG4lpZN)H?ZW)=yOalLS+z&wR4$@M%&~6g)!m6riI3}VR6vg(N??Pm)F^=7>ajM23YYL3^_NoWLvM1!`s~tWf`Qmut?UMn}i{sVB&WqccIjyoIY&}Uil-Y)ji&lb^_)c<(K@if-2g9uv7tCq+Kpu?hgLbt17zjCqfkDuUea32e^)r!{h}O<wOH!jZ9I%$?RTS&7fk<_V8UgOX+*4!9e4MAOOaKRn9|L=OI|(sUPVL!5!n73hu`1v+d?EFI9)vo9N(2&&R0w>9(6PuJz7NOap8DdDX}}M><pwxAb@@_ipY&orS^0;S_YA9eNI*fIQ=>9iXi!J?5xGgQBRSLd_lnxQ7EM$wxJ9@yI;p0FFL379v`pVF_tbLaS*#QR5iJg)<Cc;;9wP-zX_}U6fq}%yK@qD7*MVhcA_7cs$iGymT%TsulHS&PObi(*&;F&-X9vtZX$>Knv1ceoJ}W`7k~<xKlMNmN1YM~SQvlTW`LxTp^POn3f~yswm;%8<M(zh^h82V$r41s@rc0fp(x31(3$XodnA%A-O7;TZ$YM~<&$0z1FV0BJjoUbT*cti^A9K|qbo1(1u1F4CS~&uIP*8L#JTyB?JeL$$V;w=Eamccp3v1=+elbVF$JcG8oD6ynrW(p)y<G`Z)QL^sI0)t+IC9{oj@*-Muv(Xw{DdAM8tD?&%?9o~6KO0d8At=dQFd5zSoUqb1I~_Fl=3}7XzS-@7=Tq~QOsJQ!LJODUo@cz_Xaev`ItW$rbupfRJl8xI9<epwT*E|`!)oOO(@{T{!V0+P(`_!V>-mjBI8BGg^NF0Q()zdVQ1s=tnLutY<pJ~(I<nfrUpB)V^sMC4O`_jAc{~{r@H&g9}8X!GJm7Vo{p6~P^@o$m<K9W==Z<o?l*X?M8OAC7Xd%tMv;AAlTw+}Q_G?C>dU>tWjUZ-^_rhxvwjMP8NwxwFbfRl_1sO)uy1=A*xWoCN>v3DdVCT%ipLPJ3AZzP!YROqw6>Oni)jkQOpg1Uh;T@abh9FN39M!FE%>*~##PApyzoyCXkZTRi&g6VN4ozLXn-aO?I`06I{9kP%m<jw!b>A)lArQF8L-6gPnvKSO%IFxtk&5wGBdiI_t4!@yUTJCmo`2++_hE$6#tq@HEG>^k8I_kypEb~j6yex=0;{7jGKbBek~2B^Ex8+k!52At?%Tt>xiMJs)fLER+4GX$P68V`6elU?Q5DcxLa-V39!8cxA`g{ocXV2lX(owc^+q6phse9psm&{@Kc{*04UxpjDKp)*998O8_d6GCVzx1L6`IRf@Yi>mgL5~d|YXaXaG9Qd^2GTn7i*^3ewFbG{n~E<fis$5iV=xBW3m!KK;(@Hnq@@bW8?hMUn2%geJ%gZLG5_$8jSCba?FtMulBeoeaJG`&^n&Y_3&gW3KZhLTb@{fn=3mio3_o1|L_*zg!3U3;5SG0oG%c13AlXm0L4S&=+I4@HZUG$CF80^s=Onl&p%DDQwlmRkREgH36N_$HL$H<JaEdmDydYd|vS<7%}bKJ8mxTlY#!&y@D796BRKD#6(Y`rsl-=%7mMk@|2OuXceTMk+~we=6zJXh-#CRWV5hPHgK+Uk}RB&S;Ec$Tb;01z_>Qs6qZPIhp{&g;^+{|aYA{Q0A0;1MISTP=dif}*Qp%wGLAu^IDDv3PPUQ?!C~WKcPK`zR^><(chC~#LHl93d6~T)Y(3JzwJ1BWAq+9^hFl|iHA8iFGhp^ox+sd}Lt=q9pf>$u#a$6a(SFH)D2g`A-uf2`v4O%n>~>F1bMvUI@ktEeQX;(!55g5I_n}&qgC4qJg8O=41CNn;8K^;gG{*JxVp@eWG`l{|>DK8>s&LR8dEHD=5fviP)<rK8+4$meaU9J9zTl7tK4IKNdnm0JARPJDmLQ-?1|bAiBlHnmoS`Bv4*9ouImc6V2>so0Go!FV=+RNs#S=AS0Ex<*599gNT7Q~;y5RZ>l${@kMFkg|ax0*`6Vh+VD{!D9u26|+Q2Ft7R>^wqyP#BeEG9Kj6hYg4$&my1<|<y|8otdc7!V#-&VC7^?A;dZ5?=3;%@*7rp5xdW{b$*-)%FMDr9zMg^}k7+>^0eox`myH{)lcuqps&iUQ&G@*rss#aJzX0PiaHW5t18Nq2wky#tG&>2tkoK_3rP{3u8-gg9@w0KpphT%hfM%$)}~`T&H|P)rN46s@QqH(dE{b^_D)c68s3l7AMUFZ<^!}aD&<;rASqb7Kq8`cKUz!Q%SSM=qoJ+Pmw^7MagP-4JB`arDASrXCwes58SvhVi^)wHf~}i5di53Ag3fcJVO4~`%pe2Wpb~Io7UsBQ4Dstn54N@x;zs=O2aaVfl+)_{?2BrIz41y1~}}@Crl)a!GeEZqHqii;A|SLJ0+IA<%AU9-Xb{=Tfmq=5uuWrH)@C821kuBQH$glnGc8h8weQ||GMXOblK_$<^sYn40j;!e^}Y%!Vid85MuIiwD6LaBefQ;b9NVyK%Iv<v=_tO<R;Rc!b7b=dXUzOo*NG?)Yip%+|S@_D)JTv&p}5LZ2KPJ3TDqEceC6LnVNY)7JP_9*rA8H#LA4(N%uQZi}Qfcx;h-Ml#P(5mp9OZ3JgGcxJ(vmmpCExYs){a|M2-*u?=~DgiEsC1x6SWhcm@vA1f(DFezd1z9ZxUxZT!Ee8EDD-`>)1ZsL%mCGLo8`Yu710zM@njwc}DJ~-Slr$xO*<vCkHhv<(2D-{q#fdz8Az~4{f=S&Y(o$!+&`pH}S=C!H&3>bxkVckdqWcaIKE&7JV9&Ns)9AB-lf!`@RC>EeYQLKA9*!_C$q5exkb`Q-M>2HWb7zmE<*#gcMFrSq*gn}uyH(Lr+OFL#C&Pr;mV-G`8F1H>+MWBa4t4q48s1t<MohPW|{Y8lg^!+y=xi#1F)BM>Lo^Q;OZLPA!EJ#NGiccb6IDX(Al-Hr11T|SY+heSmF4bf_{fzvzM(2&LHLOPbdukh$MUqD1PUB#O*GI~9_DVkUfI^gt>*pXQx`6zGpbC2=(nXT83ml7qU6&$?J{Io%&zvlM?2C45W%xzN*uJf2nC>&umoI()a5nnZ6)Fs~mRl_~!IQjNO}$0GQO?!WrKCOZ9n4ae|7D!=@Rd_=_~Ck*?LQXUf_!RIX(Rb;JXhahGLPRkJVbd}Ke4&soAGqSiW6MsL?e;clNHVx9OX|gT?AqTAUcc-Hi_C@A}vcawA;&X2b_?PU;mL2jU_sRz4~wX35crEg=uQgVo^5|Le9(a*F08+A6$Eg2R(>?qGvcIk7!%eN`%q0JIC(5{7-Q1`z*1-NADG$UTa))C8ThStQdm`?HyhZ0HKE|aD|=l<e_FD=si&1H^2=~L%yEINJACQ9nUTyr~QGiy6E2uS6LpWgkDoxFmsPu&t)UeA7BP17lA^7%J9QLIBD(Go+CU9VslhLniYWRm~nczfwipIzp4C_r=1MyrGl1x+*n8MFEq=u_OO412aftK==nVN1_Q#v=;pff;M@uu2osqhwb2XYQ=G=`oj;UZe{wFawHa~-$B0|eO`m6#to{~W3fSQsCV7b__H3my5kEqfP>#Xmtn7O%d|pC)B=#mJfrlRdC|Bv)D3;HS2jdL^%Z*eE9{Xyd_gX_+KE+8ofct*5;{@gl-1RQOyZwi@leY)q@ZGLUeP}%nUX=t^KX~V68-#YEPn|Mh!+-+ZoB2<{uNk)x{Ke3LMmQpK8dBR%-XiKwOP7Xc=B%#=NS)0en}ONT$mw~xFGaKL5DU2ki?>jT37N#78)J3Oax8eSTdAHC5b5_Zq@e&v@#Gv(HHbVN%!8yjs@JxGXuFvZt*Oj!>$H<Z;}5*Bw`Vq#5`s%7Zb9>(*=9F?nGWoX<JmN)n`S)r(E_y}^VD?MXp!)aQ$Il8kVs&QMY6^IG1KJnhxxK5BCR|kay9>?w}uoXhN|pGpm26XjXcygfJRFhD#&WW&QWL6^}Bz7t1;DwQ#khE6ag)Kj8JF@!=-pr=)$N-h<X^@DcfS-dfPqV4oA^41`nkE&k)Cn$TlE|4U??PN2{rxf4WLRtkaUpS3fKS$4lITmGaqAP?OpE#<!e+A+7X8>Ka)p*{jj8S{f#g`H5^-xP`hCYW4x5!{sRl^l`C14=@~6<G$_)n?~B4v-Fr`+T>K%P9z$iNzp}vgCNYJDnXLX46!W*qU-N$pL>Be$f{5T+5gSnA=x`3tf_o|Jf6Q{ZH8USK+dN9jGa-94ECTS5KLfLl!;Z7=SF*SzLO;+-v&QldT1D@tu$ije;mdMZx9?Hmk$!teJR9|yL)O?vosvNjcgUJ15jZs&Betf^V`+P$c%fDSy0lMo+XWBUCiV}fwyRdRR#qi2;v>KUWr&3lg;-yHe^sOVr<NWm^JaOX&G_GI_Z8FDAQW)B1JiEAw6#^+<F~tl=;=N7U1&kE6838=#?amnaW%SM3#8KZO-IfxuhITU{%0Gzx$huOBAh_`J6&{L{N<Qd;(xLkKpwTvuONONGbfRI+4&qu${YUs=Fz22Ks?r$`2GaPX-RGnn|*_v(G82?P<7qGCfslBo7m)c4Q~-5_(~gXJo?EuJY?azdasU%X8V={j+rGox@_`A8gwG1i*MKqOHVay&=NabBx$1$0tAk`|pT)`)|Z`%5g0Jay)^<6(y0;w~M4(M*ncNNahjs0x9cxo8gLnQe8rX;hC8}Ut{-`^}psGcO~%!c^TP71U9pts2*3Wa~HXpI1fDEZf=&bzlmiKfI1_J4s3NxmZ)_pH32{yXow6RWEuN^n@y~C48o8H9UBgW;nEnP>KO{X&@3_KuXfkP{n56pP@AU7&r_#{J|c>boq(gpS<x8rp~)exfpqmJjYn%LQ=q|<xu~KNy42{*V&<asq5AO9*Mi;33gW;*E+|gGdIt)hF%L<hV1Rka;J!>n*yHRQs%jBRJw3pMsw|>F=bto148)dzET|mLbFgv)5w?)pH5Yw6ls+|aK^2H~5+EBTpFKZvGSb2mkzkgPIQ=cKyYih^L$vF4#-@Renuv<2_@*3CRi@#BV|^<AtT!q|$08{+s>FFZr<k035gj@CwgE2m1C~LJC$Vg4$zI~=u&~Hm@o&@-T(&XLB5u7lm7)6(4(zjyswsbW)n3mw{9_I!7-61mdS=1;1T^4jMjhQ@e|sMjW(M`hG^mP>6{3FA6WnUw>|l)lC`Q@&U^M{&4?ED`<(Ccl2xTJlmi<AzX%0#FMmu9<P=^RZeT&g3Ss*I7xL_-C0)70)ltL!LI3i(Vu{h0ak78zl8rvGzoyNluZmQg>>r95J!v$olk&BG(vF(A+RCGj#o6VTRE?C<P;s6~i;pfN_%pzrmsd{GU6W=YrKHWR1g#I!%k>dl`?*eJ1xP(&|>)T&<M<9Gd+@U6zJ1aa~^6v1!Iww1?6h|F&CJCLz1W?(rRWUvHxYf1C9eMtNCkz~~O3vpX+i&6ZGSua<h_lQEk*O657$lLjMvBOgw-CVRn-yRA3E{oC#5dzS^M{ZLQjyQ1GONeU34R7BU4&|xQAr<k4dY=JdP_e$bg4pEFJzuf0kjk+Lz_12=(3PNg)R1rHYzCFZ9&Rx%L7fnuA><uxz08Gm*2cOO&pF5@zB}|EKDjh1+P*|8~ra{AscGAm9k9UyKsdi6uRdrR?Ng*wSiE23?g-=FCL<@ry9k_SHV&5J|Yfrx?zX&GCX|&qQ(!}hmfaHn<l?I=T%2pPMAJ>t~C#!j`yUIA(L;<@c5MLSF-(ptnsvr9o%NOu{LtC%IH`j!13fqLIs-I&Nse=*=|1^(AS-OP+4gokTJxPS<YUy#wv_<(pa$kRCulufr@x{vaDw@1I~A5_77vckWT-wqnwoBY<QZCjUo6TFc9s!{PnTN8+Q^BDvJPU(B*HNno7}Kz>xcHb??kq3Gni(SC9~DBlFBbz^Z4ONOz>POKJps4cqh`g5yEB=_=80q}C7Z;Tlc=z)--_IcVN`y~mfx?5r!x8Wlx)F-PJ*FLktOP%Q+bZ3|b_v#@Nv$>&G6Yfdz#SQ4`qP1=E7IYCHAEw6MmAeYUCC~NM!TA|gACN@&dbt;j`tj8j?CU{9Np(GHFY+ojlhctQOtLbIK`yl&0<QiOd_@aVW=SoG)W%@W(Hgl-Kpg85xI6tut-6F6p?}5pJU?(zG&XqKM!=<Dh^NJ>E+zp8&t%srxNmG1)9E0is`70jr9lMGZ-u1JAD+U9c`4GMb^3KM1pXG|rb7Oc@E=s7w01cP5qI`T8X!v;bDH=e#%)}4MTDZXUAl6Kn;D-mGO`9lHl=24tDK<c*cBcaFceL(#0%22a4sN-`&jtu2J_ra>mHeQ!n73RUVj&fAvRO~=?|~VWO>swB*5cXAY+n-y8Dd3y4ov}e{6%uk>szS#r~jduI8EiV*6Jw+{4L0wEIuGc$VDG)0YAZ=dxr?xvf<HH@B&ZkSO`<6ku&K;L5C`?gfPMQxKAh*i$yP}6ZwT0uVL=rM9bylN64m=h7?1GgxjBp;*o6he_sA;qc$OTPB0itC@Zn#W&&Apd^o`DJf?Ot)*G}Hr_wQ`(Jd`8(_naFpOy%XOJq6u0<J_M0NViryolSLZqm4Ei*skg1*L!_LHTL&gv&a6!g&X6yJ50e&MF&O^#w3pI>2E!%;<0ml6=ljjnRQ04;DGar*jG9^|F;ow|Nd2RP;Ea#^7_fK**?Q#wn8G>-rSsjr`ByI^WZrWR|eWu_cveh6S)PAM@MQ_Vv1kFg)VDtT@X(GG*q<G^a7GeLI}+(O9uQ+12`oR2pX7`5UreslNgdGr_(YI1_6IlcwU@B0X$P`rYw9t6l#t?kx4q;n_xQoS_X^?avx%?Vl-16TNiCU9(xOx6f5|rAdI!bCZj?F@jH&NvI1a=vf?!7EzZhMtX5yzIJp-x!}$P5~0?~h13cQ{dj-=r-SwU`Q((W`VcZe3sY-DBiTe>Pxy8{4ct>$gyXK1{wA^YWVXp5DmpyS#!lXvk-~RTzyH~S?C;jJQPba9@F5-{;r37~lmo-2_Xc6)X4GX)W)(DlU|ydSbw?e}e1#4fN}<Y|C|B-?TxA{9Ux*Z2@IQ~~FD-Z+=39%06?F1<*2+7Cak_RHry&YmzTGgY!?dOKWZD{&vT<ER=Qy7@_Cr^g>>B3Vo<>_72?uD*1Df8(t~kg_+WzOY8-SgREq;8H@0Bv!{9MNQm)rzx-@Ek7Zf3ES>$Xqul;M0Pf`?C4Gp<cjf#J(321@G19fW?HqCT*wGI>bFyAeB$wt|E*<fC!sbUTMtJ2eH>3XdBpw*_M8KsTg<-NGijR6KDsZDTXuTqwwBEv6CE2||c39+_ur7(eq|2+lSO-GEA&<^3mh)FX>(CLIVZUo0^2yD@v<B;=}v^Z8M!+S$6-x|e0CYzttFVl}JB_|V)<Ti|(NeCcwlo`!FAnH5C@5Rftx^`VYty)nny1&Z3!rS)P9b4@K{m=|3fvERi6A!IGp&j*@cEtPod&I6#qWX%g2`N}RjnBC-tPfGf)H*2Ls`8dEU9;eijK7`dE>OiW4YMC_LoDo5TI<}*2Fvh>=B~Y~Hq+&>O4y47O(3eieITQA}2gxne<TjJ#E+Gda+86d)dKU<=ah;uk-s;WA>mXsc>|Bpc@W_>;Yvol_NGye0+kEyzUx$AisVKFMe_S^pBe%M~+>NYDJjQ@{w6^`1u`q`|u$R@_=_*~}>3X@mP*IGTtF&>r#)J0M$|v|L2{VKVW?_S|G+VBgZ}6Cw04O#A`)GAXk`>;pC;{DwW5h=m_<q{MB73=2vt~%BQh4Ms&1w@QOtfXD4MaqwDwRcg0gL|ihcnQ}_AkgO#Kt8R7E#K34Y@bI^R!6jhAs@A>9K*;0rj$86=TocNMr(6#rRZ_UAIsbm(m%ZL0#Sizx0(UmcJs~_T|1Jb1@T+-tsP&Zj!T=k(%dYAgi6l-!-E|xG}CgjAI)xF?U<l=uI)h2kLYBpw_Q>jW2Qr7@?ZPi+E#wA&RcgrSS&%NCk`Ml_<JV6`_GP68~+#k(QyEIVqas(%;)OSZ7(pEX_U*NdVyrTHo8h(&8@guWrqvk}!0G8RPpaQAJ>Y!IP&787cN$lE~+WPRTM9GRFp6tVa;o4YiskN)wEIvQh?=s7i>}Lm{cS=jnE5m?sVvi2&tp97|19P!)+48Zj7Favc3@42n-S#~CQRu>et4cI$&**B(tYy8bh<K!Xs9sM{=0Wlg2x=rLx2XQhbWjRoc#5%R+28sY3l@T%JAqSvLfG+L31wd0InXcVV&Se#xVW@}gm-5A3i)+6L(Ijg80ojCX$*6{$OgGM^`AiRO9^%*t}bVY!FRJlG@R<%sH04oNaQw2I4=#e0HiYf)CqD8h2kYy%&pw5F8jASm=K`6(yBZ8cDqalXCl1k*=**l)!q+*|J1O-0yV_))Y(U8jxkwK*0c(fSr-dmke_VIuv#3B#(63H!MA{7Jr)5w(HmBjO*W98GbJSIDgIydW~ibjVgTn@$sAFJ|ydsu@#yUEu82+oVs9TTGBs~H55FFJ1sTa7fBWGgy61-2gD*sG?ASG<-Y1XP7q5?53$<{$*~4n%7?ooJ}0*k=XE?n6QEW|m%>HMMBBI&N)I<2?hw7YU`7T$S4Jlo=lL$Vo_r5tO7^-HYVkWc5KMfwUAOu#uUZGq{6;7@f+-3Ww?#_L)OxhK$vXr7TvRUT~H~6Q`()3Y-@-EK(S)%i77DH3I;{?A8e=Z_X5)<Hu(CD`d-1*Tr%)Af<rqToFnb^Xs<Gr|WcSgVk76!gT`f?FzGr)Vz<0QH?o)s6*31l8GK-qIxKxe3562nGjwUMEyoe;1U=F<$dKXJ0)5yI;93|<ZtjFcMIubjF9X&)Wnka&kv2ZC8;jGwLie#8sodAHaP$QZlfIm*d-eP2KIHvhAWFM8GGhP+CoJzoBRfzly++qi?48I9HLhC*aRtgJ!w>&9gK0cQSnKhIT=ONwL1F|@qm|*f?;$j`&1n*6%Gwn9AUOco(9-sH0(eSLBTmn%g+(uf=ucaK}A&EmXh&jLm70Ns2^L0p^67U>0fioJ<FjViq!#yB@q?AnFg;ifEy!|Gg|OaFT=__NW@i!)|-f3-?WC=1%B+>WpAzxI?q!T3dxT&uMh38N8LmzF!mORW;VcKA|&wxhUaPpCMwR>^qluC{2-6B^9_2OjO}O6C`%R;>yw^brDf_NeD`V7m7>eS`Hk%3+ys0Xl!HfUh8`hCe${gyK)2hWqSoOFjo}qe)g?W+>7`g8Tjr*bzrz}e&=x>NWp~LhNE;Jig7r@+Bzd7DS*o?9$B!y8?NCOoPb}*dpunt9UG|U^EF|-yux`2WCOlnM(LC?(1JR+zwGMDq%9eLl`oEtd*WA%xpW=9gf}5aQps)TR4*|-zi5U&ClwUxrsR%_B{ya}Tb3qUOV_zyfa$#Y8!fPTp@RWm@)fwrWO`1*6vuPUQUQoHS>Vg%WQj*|-tQK)B$_n0%b4%uS0TBJd${h|k!dyX+T)5{4vZ3QqYp%X?8Az~<EH!0gj+Pi&K&!!I^@fCxMb&lvJXD1kn6A0e%ScmedqTiXQGcQPVWR6VpP{onk_0iTg>&?YUrQ<QWY^$7Ci1+3W{H<@EEjYERb;>DXBC#c=Eda0{$F%#=oVG5reJdupeLvs;s2GkTy6tFGit%)gr~E$z5#uTH`xx%<=5LA97NX9xs@MD>=weis4Dp@?sB2()9Ws>fW6&tQwOq_Xgiu_A~ylEW(H$=JYO*n7llfz_NG&dK4(k07TO#QCr*RJIwvW|hX;`SOdV0k8w$Ft8AXQR924M~MhE@rvei805dG7nr2LdRJ94UxTq(^NFHPnoOquA;fObuPjCpW0^myExv7FUP+TiH3CU49j7avb*he^wNt@w4qA4v-eN|z3{B>XUDeKGD9Oj}l@5u5`hDr2iYNr>n$8kD*RCt#8%quE`r!YL2XQY60h6B^$$CNhSQ%3RBovMj#>wjTlYqX<hGl*9+tI2^!>(8s{2>AiHHn~5Wlw11}D>3EzU6FNnUC^@Zh!B{>*H#-K9AoK=3d51NlFNgrTZsxbs!HPo$<muMb%t+n5Ww>6Y#WA!B$k>?r*VE_1g7dTFj?7irvBjcfkH{B0un<5Q0=RB%&KK%R<mO#(P=H0KM!BiWgNT;JcBQ>UtOzSSgFHbjav4)<_D8O^5$pFMvG|1qSw9RtGd$LE2JlfsqBs1e`MF`%=y&?_z9FzQaSwCj+dAQE(Cr;!&YO&{d(~BQOFsO7oJm%Tw(ehXYOEnASEXk&fDqX*d;q`cUdM-ilf3Q&%H{|wOVE-yZ2(`KL9S+yt8vV}Q2jqgm6@3-ky$yi<@ySJ%rAXSv1e?5ucMT(#w#%eP+(~R|Mlvdx|de=&XnFV5fWPuB(7$V`}I&Wh61|+jRG{j`=d>1KBS})m_|&Rj&;5U!!XDG<)~w%*9ypOEA`oSQVq2mv>zs`^v7)Vwocz?!y;u{S!yeMSnZT=+j^DIISetMA6peSrq$RP?aAiF$OuT2RZSXox*zcC^cuk#B~R0*+FFDyTZG8xVt;{XhJTdNmZ*~qJdwzS9scQlzRgHcpM4lt=}x_W#-`Zl<l}*mP~G@urnQefWXK3SdX3>*wY9_C33@l*TeWF&)fLil^(V`A4qcAtrKp;Pii+g1<{0~t_4p?#Ekwud_d3L(tW6_L_JEVH+7p|kDtp$_lOT+wtaCG$dD(EP&s3M^RxdHx*i%Qk8U{+<)t#M<Rg6}5&r&Re)P17Ne}6$17(pV$0VXsb8Xd1e6Cq5NA(CZez|Pn^`<Zc6$USKj=J@jEGBHtO(Y+=3{puFykIH5S?gjr%f1%c<3I0dpY}V~Y-5qN2(qD|0wJx`~#&;QOJE<fc+wWM<jK$`h@-hFOcCDG#9>><-Rp+a$TD3Vh)-##;B>exkxih-xN#Ujh>gXmE2}w%)g;shdV>2Q5X01=OY*gJ!<HD>2@5UQX>f*MG%S8x>z{*<5SXL_5Rbu|)CKQ@rXCv}0-M;nqPBEE~g9HGOHcGVUMv<s;A`Gn)|KF=>5dvLE$Kn%BTF<&F|EbDKq0Sne6k^jx7-7XE^jK${vBrPQ!s%YydpbM6SBjeg@=Ei?rh!I4L-J{2W?{J*OWhxRqYSsqHE|ugtVf$lMM{Q}QlX&4)~1HtEKEWidv<J?qZY%K@k9vLp^>I_sAQYx!<s8@iYfN$GE2PffJh^t?8WE9IsimtDCguf4#)jHvjhVB0O`cl2lSCJr=A`PGDd{pX~1Bbo>TE-dpsUmWAmIQmawv3(k++Y$ZZ_cYXv@-GC`GeiAQ&JId0=(%S1{_rk*-zfh&#0HmKCd+RuP&YRMXdK%EaK8wI%J(YpI~-`2NV#BHG4;~GF}Q-jk=Y08*5grujNf%wG5rYHb`2dWyWY*28BLqWOkPaMl=R4S?T#44Kn@Y6W!Y!kfFo9U#`Uu-@s{pV4@_xm^Lm~80&+;1uMKi^W6M*F8||3{XxA!m|py2sNz7fNaa1$z(BA5w!-E(`)@SRur6g|uV2Hqc_Ol>h3|Js=rUuj@|t9H*qn5Z_w+{%%HWWCC&=qz0I~CP*ZPTI6Sn5)WjAU`n@s{cOiz*GNrJ{zQ9L{-3sFJ`V0LClDA1N8^k$zD0pzQ1kl>VCt@3$)Lf<+BU+VaiV-;FwRix)h3XdpeZhSgjj&Y23DN{89@SM5@7y2NC*({fMUdmf3cQe^z>=~u|rjn+J+XIrv{-xpQLbwZs>VP{W0NC!wpmuiQjJMX5A@K&5e!?SUadHU=SmCp@pz>0|E;qhYcIR2thZn4Mcz&9WBHdfrSn<fPsS#G9YzyK#mRzLj+1IAc2Rb!v!bwK)UX7E1FkaK5*8pM7mF{7l~Y|JB-$aStR;UV&RgK3wt_OmH}d!N-QoeW)chf#l*!$MWkYqa#=~?l$6j4m8<`9b;%?n1xj~`mzMj=I&s(a0h9uEhNLz6ed+JDdUfwo33Eul|IWWAI!Je36eu($K0r81G=$P4a>(`>&~;m?tNNU`fkL!lDnIlRsl9Jk7WcU)XeWlYdqbMwyLLe#STPw<_~o?m>AMF?56e`dqz(X^@m=~VjTCzkM6urR@EM=~oD;(yCxvO`uGa1BynMIARJsh!3~f(ZNtl89c3%()&UvAg1D3^Z(F@BDor;chGE#uLno1)$eZbfaLpH@~3ASU;Ix$K0x1BoRV>8<Nv!NuF_;|o%l%;rddt6S3+Ds5O6Wg$gjtv{?J&_eQBO5t=%4XCyycscP^Ups`-P3e(Pc{GnLaP9QClwjRlnE8&e<f<sEotr;g{}uEz;IcVj|u>^cBk9^+pbvA+Og{#GJ72}sVL#5U}Ww~Q+-*BVSd-;#*Fpg_o{j^O<YkQ#K?Fs<HL|d68lq1i2cWhbVdm2W;1^_8|{a~9}1@vA*Ga1erS}mDbxDy1xugR!Rq~LDWAr#@~P)?@4YRzb3#NnP&Kq_%=)BbZ)#weYqqZXtOmu={Hr1t+hgo`H4)RGkN!j1AUm%sL}gcv5bxgAdqVdXG^?8(qsPW3)A}8+QGL3Ua{hdd^Fez3XyXyOdlnGaN@H@wsIiy^rXim-Ci$BG5YC^ai&X^_V#pdfDRzdak71W2O3I<>m^HqwZewls4XmA8LrVF&Q(0@;$N$`P{%!7N-A7}5*~RcQom__&eEJ>IvW6kM0#yA?$9WgF=)0!l=8r+y>)zSmb$Fq3WYkPeb@*JXkVsS_Gf}~}#a57}<$d5=v0gfCL1H;aE$tR0Zr!VKbeW42AugnH!5tMB6~jO}XXa(5xn{sbI~2{~=kWZ7k<)y_=WJ|8nf#UGt;VNOM!2zTkr9j*C{oqDr*!vn_An?{Q?=EXW#y{=E6M{E1;DKLwnUWPG~}4{U2<?qZa}YJzYz(g8>MlNw08#~^NfFi@yb$6&%y6~CLBCy@KW*fxqL;@@*%7@BSJ)`fsxJgz`V+TKEHnk9gs;z^~6dXUFDtW55uBYY3bxnmoRS;&QU3yT$-e&)W)Wy(iKvvT<AI1!AsO5QdF_Xq(xT<6LRpyHM(xonpZMVL#b0q<G<^XkVHhn@<MV+5|eD6TvQyq=xdJXJ}j-GqVgHR;K%vM=ftPsrvhmnxlar4kmKkEngmFLST7uih4OjrCGZlUaB5)l9fpt^8yp`pf<yuu61~wJBS^>%)*vGCU$C&qcVA$ii4OB=klWb5==Wm*`amwoYm>YnoQ!t<D-;s(d)*KViv<f7Bq*vx86dS+eFjF%f5>~vKkVI>3w_0-J!xfOolA>RubAAqF=^rDZq5j&1vJ8W(bOaNu5c7umSu@d2biyFSusV%#6{_s>UQV0V}~oQ(`lYgCG&nuofeTK<^x?M`cP`2c$-d22tM^pXFk1!(ysU(v(31dS)~(A%z6dpBIsAdVd^L-n{!|1baBS76Kl*-Dk&SOQ!6F>ITO&d2?M6<OfPF3N};Gtg`L^4t!t6er(owjR>f~HE8Y8Re2&NSz0$!V#-abu<B2Lf7)5oQ`bT%C<cQ>WtbBC-<NW`KzY0YyJ{GkXsc0YF)l*TKpkF4PB4kA9iW8A5uC)~aJOIFR-Sc>ED}C+g!FZU;4ytQ8ijnwI`524ogwT?blJx$VnQqG@HRjWlG1GB;ax*74!&&5J`<-(a<1RP!^vSI<PGVB9h+i<b<)U~X?Ga*NhnSB)q*sLxG=LL6X4HCeOvcTSyG15$zHSENUSY(jZb`$7`TY5pDxcMXb6!z>7#)dWm^f&m!ep@DYjodXO0GY8F);e&UU!n2TjIh8F+fO%jG|*r8T%ijZi;(nx`{V4{o*K<lynJ*8-aA7Xd*IDQyi=Vs6_dS<sc}60Fy8P92$@a#L;*#7>tHtnyDY80mxH|PXq}AmY76}ryv+25l0w7Kp7yIfsuv@06J^Nu4=eWc`Iw9Nuq$#VRBL6mNNA**?^BXgu@mR;^CAb>UbuNMS`4Ey_G}76(H%H0{bMhMeh^pNSXlPLgG38W}P4SDSN;M%#?Rd6llu>M{Lz6liKdzdHt1(>NebVVBiWgb-XK@<8uy)?K%QrvdaYuy=67&Bn-R9CMjAzq_AMA@@Z?}fB++@qQjLX9}GhUlP^XB^3OA4qu2axk$6yJ*1-S~iwiNzXQh3o#vk=D;FaicAYdr0;EIm`9Yx6C`7pE>yR06-qdHj=R&zs|32sJE#)Jt7n+Ao1EPk$R)_o(EeR<Zp)Qclpru=8fR`%IQkmOR0dAhGd`oIEK*0ct<ckNLeuby!m7EX_8g>a31bJ8G~yz_GQm_iO7TxyJzF3t4nle9k7Fm%1XKLN%v9K(0+HyL5jjAxtdVgjUH#$;t(+#37n1iqII%cxPlBV5s%4p)|6-$cMZ&XNE}VT64vnBP$0nLJI)XsB&Ok$npNf#}r2Nc%$Azm}pE@cgO*FWb({F~>UeNN((01YoxG3+pQ8?J0k2&3>}>jN(+Z`2i2|k@QQKYqJ3)o{fXLQAftLzsjHNZwyO7=;t=<MA1Q)2^<&In$%xT3W6os1gnx3n5HAl&pUv64vs&O;UFw=8bkNcz3fFX*)PZwUTGHZtvF_LA)uhB#XQ-wS3=RHRoUR}T(P+>@Ud2Gra-qZ@6MLOe#S`nkZ6u!QPKhtdRI<)D2Y%0-OrpMLBb!ev}2nV3+8w*5tT#zP;3Hq2ZY|A%B8XYC;Y9FRWXMJOAY-h-7+17sNPs(^xHCICx>*YKa&>3=i<|rX|3jnjr`xtr{)VUc2xi`mqWae>)(NL41L6!5*U{=-;mR?E6jlQsh8-Dcc3{5ZwJO8AMFc83Hi}C#D9o@ni*3yE^qv=k@!~)@wW;Pke$IB-#LP7wi07eyv`l3+}VoP6PkE5+YEDq!aK}p1Htp<Wd}WYZX7~12y@p+G;M{Ij)p=MKMj?QL9_TOPP|>VaIG&zA2biB;|1DT{BNSY(G;8c0!pgAlZue=2wY(>Wv?iSkB={+0d20ON7u7@;u4)v5ea1nJXdj;{KvcEULb@4Q`Fz-YD#RiHKsH@9G-gjDx`0g2HJL<G({W7Cm}PaR^p_1uiOtd3vKi0n~31w{9V+Cu*!EFn43QIZ3*;e#8Q!ih+m!_VG%Xi<KjVNWSZD39D86*GnV-5I)-XsF`i-)J@^|kSc=p#+=d}f`%-g}+;EF%P{*+V(0;;%Wzet?O~WTZ38A{tS9rwnZ*w#QqDip~Rq0kS5)HbG0VUKIJmUSWiIjuz<+qX1-me2_$<uCLrrCVxZ*TwRX+13-*aD?67P4cK!WdO!x4|5E7v0R0(-g+<^R;VSaH6nOmkr~1Jm1dhQJNla+N#<;1FFe|<4ady5_!x%43OkoMhm5MkxXddm{h|hU<`vDVqv@t`uLs?ScP7c9h#sJ*ov1Uzb0Ie$diC<IZ{e%=Vw=F=eFLY7fz1>CZ>LO2!MGrrjq8sQI%XLZH==ok^RwbAc7tR&1Q>%|0BaSAAuRrj`hY6Nl*)t*tQr);;H{0clH{@Uw9w(hCsBBRWzXMc&<fb>R9j~@!Q<3cAjP3Q$Uc9O3X0PT_^TD5w=oXtxHhyDBP5!#J-f7W?O;{q2X^a!*j)TC}PN`45(F03N}2x^(ujS9t6@x-3xK$GJ+~JOeUc;TLouiM*=EODELdRxYmZ@7n~~lKidv&*|qokW|<I52NP`b8Wr@+-9%!D2fA~w+uHj&l*403B|CXB{56hQJ|`}Mix92f5%4w<E5DfN)u3_2A=O4$lyR^P<<<=vi|JYfVIPfDeCs15KZjlN1H6nm(EVD3r7nWu>K}TE(d7{pJ?A3bYVHU#07)QfhAg5uyIg#yW#=jGIl^E}+NcO?8IlCT13tbGE1R)#eQeJ3)EM1yK&>(P_o$?}lszU+H=xy|i`=?%t}YqTlUfkthLX&mGpbQn&<$dR^2+U<w9;#+aZ3%vqorz7r8jAaJ4U_%TtuC{r%(GijuAU;oF0Cg(YvQVyFdZKy<p)C^ad%Fghjt+G09&2C-q>7>W-;l>N57c)aIY_)5u4-VB)WS0Is=VfxK&vp=w^_O;yGpIIL#Z^ywg2pT3v+C(-lC3*JK051)f-AvUZDUo_Ic^1^I|sISJPQM`zWA&3mstwiGJSz6M`wKqi*OjAO(=8PE+gGxng-yqQ}OO4Aff6*GKoDemi6}39Vgd#~(8TT}dK+Z!#!7I0?KN;@PDMS-}sjlFlyFtF|P^T7Q*v>ZL`AwC}b2{)EdCWTh*{SQLyaHf)mUJF6AD09h^x7s}G*-Tv@Lz4gA}t?0=5co69!<>i;b$dr)$S)ul9LESTLDBt(9qp^d0AyNHggORLgy+q?+har2jNSg?-6TPDw?x*#}o*BruIB2zAf~a&&kp(g@~s2-6)tHMZ2nwB+S7!XjCI%pxd4!K~jHrc)RFPVvN#YLqm1fppKmsfXdr{))%)WDk_fJm<QWu0u`A88v<^eXGfg`ll8NswdD%XU>E>h`l4LXNGoGDeJN+4V4GT`BInzb1^&7WJkoF&bDVVhpi}Rbn^6&$8d!>Er`?PFQ6nL~kihg93g*1kjuVP1@*{0KrU+;ewI@Fz4B?R()-{;dewE*#MU#sDpx^M~iz&rEgSicOtN?-Jm|DeuVcDI{{l93zNg5%O7>o#m_!8c#V|ue&8zM^Dejnwpz*ZI2Pdv#2#&3JPdXxj2emHuCm^1bcTWeZoQ_lP6m%K9fMvQoFUEmX^ltw<)H=4eOD&Yrlu3W}VdpuxNr$MO$`Pyc+IO9XXkD+kWK+_t@R!!~O)X=Q%g*>#B50cfP{-g)uTPwI!(`bduR-~+<fpqPZ)96k0nBbLH>!W#VDas;~Wim74n_b)`n$d942#(G1?n(l@`1hGiHL)+be}VV_*CYrfB~@zqv|D++=@fcfx^F6shtPGsQt8Vwer})=c|ld!-INIB=`H^QNNzgi-6tSw!TF*eyE|zTG0-y6{q)hIVuhC3u`acXw|0=26!jTNTEP#$SQ0^5%lNedAEbNBHkZYrMU*47qq9xsf8=}@Y&P)o6P;eoUqanBDHxe-53V(>UWcXDp>u;4Bx5zwUy#Z%3|^>qlc}FrUE;xr<RIx5P5A-os1N7GnPE99>{Jp?ZuVutt=5<?pi|eUS-~U3E?662iSg?LdMfgJEveSqCNb4WGdRg-@5NdC#<*WXo?v?9<i1Ceay49~5}b(dwIBk^c8V2uf+a?-v$E@fLY$!!+pU(1mk^e7ZO?r^9KLTv=6g^m9pJ-&Q(g4(w#U_G>?uAKrR;+P4<P9d2X<@sLMpb)1rcn8b?aQ7KK_UvfpRjPqGE!A?oeE30qM(7nQh>RTPYq6ab-}VwG;IKf+zY1R0lY_8j$zLxLKEKOPsnC`$t=U0ywqkw%>ue{%MObRd<1%!IdKbKjwWH{74SH@Y7EL=3jt-w>Z4M`B7E1^7fv2qW|BYG)CCqG$Rm?eq2Z7O75z>UJ{*C?1;k;<8$mB5n|N^q({uyO3w4aIQu|{^JisQx7$r9BDKSX{1fTBL7o7HhS4H81-86Xw+FJ-{HTT^$&>6N@)UCtz|2d#T0LdF486Y|87`@Ib45aJD|KWN8NENIpJW@ghN@dIfY<zS{t-Vt4~@jsl0;(F9AHJ}4=2+7pfRyBf#k!q1eJ6LjaRH2eBrcD%gB%9(TGrF6lcQPXtkh>v1F*qAkr+2Q&SC+QNcsmN|x8Oec0*DJB)=`u?}Mb5LCz50X(eL?$ObPxc+u8Ty$7Z2t9t}ylc>N)X`j-@Q70jDcO1r^+Z6WLMc855fhPU9HKJgznf-<YgA)qMHl<R^J1SB7Z|>RIb2V8H1t1;i}BGFPc}NO>hjlAm-!W@O3_Ey^yc615vCRo4H*#4nI_AOCCx!QmRUy2sS-Fqg9Z#f(|LV8k~r7mM40-HblFyPY#dH@xb@G(ddBe`9~ub7STCAWb*tOx{?Z|U!Kql>6?#8uEY%Ds(g8>DnJ^Mx$%$mdg)tIi{zfMg3GZfTp6YPTs%5XdgzTAUrkp)+{AUDrC>qnroD2@WnRGD-RL4^E8a6AFl3w<Utd3%5k6Gh+sf*@Sm)N#Q-O?^e^+#S8r-E}E$_P8_dIdx;Lf$H@{i~-EdXiEAHft+f@BE2UdR#v>TVdZ6$Ok3N_m#Dcj-Y5HeL2Cw8|+f$lhW*{!6q+35cxnM{bkPP<i!9+CS>m|t8F$iV=X8NU65RqZqn>E)wWw1z7Nb)MxQ~i!oRqKu3sQ_y9niR1K=0@x`WD_khm7nQIG`nZM?uY@GxIS9bgy2&$^YT?}--}^zsWI6TmP(#q(ynS+%sf1krmy!Y-YIy(3o6E}=i%+s-&woaA4ZXcQO0FIX9u(Df>B1sd8>q}45=YEx3E8~jTq;JF9dY{SPHB^KiSO-*i_j75m6l(~(5N|VKf?EkN9cZr?3^p2kQ0vSs8J+*q%jTtd)nqIAX;g0e;*;_pWZkGtx^aJX}-#|4@v2bG#!t8pblvQCAbE+%(%xc9x+!8H@4K}_E8Q(>nwo$kTV!}q}zo)n9gt$~uI_JKkCvS{GzIj`jD2areR3t1*<Bfx12Ln`KLhWY@O)Tw@tv>Mw!#5i2oS`v^|MhPR$8c65D-2{fOc=V1x=a6ZO@(L`|4{s}At|eCPSN>d_h-T5k=RQIA!l4k%!k!q|4t%XKa0llRabaP<UvJodAiBfHwJC@w?2;67KxNeTbSLKmm1ZXN6Q+iCYJ)+CaL;}CGV|3#qkZ;IO2xk25K71y+tFfj5PJjxH2oo^e)a)QU;*8bT1HR&Kh}z>%apG=rAOcAzaF_&%ywh?swt7`bAlg0=+?$k!G6UB({s}^aw9j?<t|W)K&POYwsW8=pNg1(4$k7=TWrCCf;h@-PaEY>!wI*q28`|@$}COgwu74UQ8@fF1>$tL+rFin7A(V^iR@704ux+>Bx4A7?EXxO8~z^cLOR57(11c*gBYY{7IU^m*{zuiLKbxWW=tYBzu(e2H~Cy%M17Xmi?Zsg$UnZa{4!}j_4H2oh2#-L_yu72-8K`72bi~F3R`qLaMg>=o%iqME~2TvRge<VFrX^-=BWZ9r$>qc_`X^aZ}w>9DJ+-<L5)liW)H@pnNy%3HSQ##5PW&E2&AXvott#^w$RDuH?mQ<HZ_F`@nlQ_^hUK#M~YO|LL=t<m0H{NP?~8Cql}txdapB62hw<1ueY)eC-2mCsbo}nmBGvXFez(kWMipNU`3=)X$lH=`Ln<k*`keHxS>-@iQO-ba0}qO{hYlKkrj9z2WQz(DG9426UW_RK8`>9Uc5Leq1^e_5PHN0l{1T`{2ZH5j(Zyr0)G%%W(&^$MO_{;0MnNcn{vHI7j&{?1Bsir~EVMpO9Qf6aAi~b}#+Z6@G9g#RKkuX~AnMx2`*uw>*V1;lWUOWk)k=#_3TZFUZuv3&>X=mMd`@ud&Zt->+arrfJ1zXtEM)S~LXgimhX#sQ7Z^4Rs=XVV1}<mx~VDrc#5<{{P5mJS%`kL32lb4MS(OxX$8r&C!pL*A%oaDn^lG)36EY5~0W#s(F{z{0~*AHrs7InFS$etxx1497taSnP}J=RWhnA9D&tg82&U4I(FlCcXoCes5<?>GDWBmQBEcFLDDRmnfB2yKw@lDcDPIw#i1S<e@P#Y(z<3A(eA`6QT(wH2E>8Tl`-qf7l=vCg7~>nv2SP9LC&Q?SY#z9Ara|O+fJeArHU=wV}!`le7+s<49Y`Ew5jkzMbcN5_WRTpRtP@G|Jq4Dyk`%}F1YzYfx!Jyw|L%Q+G4rGBJ;2xX8~tWiPoD!kM4^0Lkpscs(Y{&R1_zC%1|Q>x5i=1pp%08!xoTejEoog7gXxk<Ge$c+uIO?4di&OFxP`qKuccIf?NSPBBd094LBzyI*d=ttS|EVGoLvK6MIhaa%7M@uTuYYm)4)(#F9s74xZvuC~X-({QUIiBV|4d+g{Y3E5oZS;J+xyF6^ipY0?cENC>Bd9s(w6ABQb5yHpMW<$5hK9Q7S+ZY7QEJBB>%3yc1n1lkFZE-YUgBd_?cii&Cmcm!fh(iSrNTlE)LJ0}fa-W?@1cDlHJgnUE)a|I!_3uHE!l0`4)vR^tV|4jG;1F0p9y$R#NXNJWwa_$U8n9*-hG!TKx(ZI0v5lvD>vtJtYSj4um<t4YRp|fAa;K@>P(?3r?b3??_Frox~X(+;Qukhk7q}WkFo#!&3U2m47V##S@Y8LJxQ_A~IVl{NxbWo53@dJ7C;n)Yfw=)`2Ugm8s^KsLk-N}>ci$%eE3!$m;uGkn#aWll;p>h-{id!Fp9<8(Kd<z_z5CZ=TO7!pDe&`Pd(WW=`M>FX+%McnbQGuQdo&LJB37vYp#*y(y+&vz@g?p#>5;gg-0ui5sZw5l;|3bnE|IktCdB{R+aCe3<2bo3ZrHdRt(UOc_)6kz%;w4~$VDDpZ8^sHjmsbWE1cmWb-oPDH=y2|OLRa=|`@#+jSi@ax<s13;ra=f2k<!{*sXoP<bf3@3x96Tr5v0>7F^C-*N&7M2)*9QHbUb(h+|L_RisCp|jq?KVVL+Hv+}RQGODRC0_8zi>>lyS0T({OEeCt?n{h(`V^C!8U1-VczBm<hY2r5_5GhLd9b_DwUAI`-tUPKMe_Cc}jGM0iBDiw5}@!R@7{dokUV6pqHt)vAJFzV-0GiBsw%w67Q47o<O7C@?tsY%h`S_LTOL(=H~ipK%pZ9{{P4)PhOI(*tg0rQC@hR645D;mBS6#J6W!XyI4HQ#V<sJP6p_qz5`@={j8W3*rWVjA?Kllpq+un40dI$$n5H_mJN8-cdsPM}Z(U=S9MC-h%&?Y1amU3d?ia%o=OmY7Sbr(tnG#~@6pL_Cl}I%Jbnm-yCF{h=XNJ=f;x)1Y7YZaG7Af2Z}{x{@tSOu9Sa%@4KA?s4zJyTQeXduN;>^}87X=RqU>Jo@y<*KSm|G;u3#Us$AZ!oluJ3@I>jtMddy=1_JWjc9dk)N!HoSwC{*C&AwYwEJl<l9GZTc}UHPdD-$Ky`Z#dky-s}9YQtqNaoa+m-K$hEWj^3pMO9)k)kPEW0W&$JV`(7XjYZtFFZ!mx;WX!xe9p`i`yk30*14Ju0!Ux78km#hJ>*v17}@WBr<vH$R?8|6CJ`F1M_P_I{<sl-LrU=y@!A{lkzBARpn#70mgQHsf7Fp+WCefs6n3_6(sj<!O4Nspp4zGY>(kRhNJT^$(d|Sk)HjAK$GX2c!ZrsZxi<FpkBl1#)8b-+ytF<3<lP>eNu8!`1I<&#+g=@FxB5nmd?mhR-ka(ZwAq(lQH>%ZQq3xF;K{1^<N@Ib5f!1rVz^zp>Rm7Xe~KdyhAzx&1XrxNTOG8T1!pJ1OPnkoAlHnZa;f}f9s<yaPPr6lQI%fw=-y%%Y50K5Dt!i6%!P7q4lArV%iLbaeh`i`q4CO9UK)#fC~nYTFI)0P%;@pr{{*iEAFgS%OmAuifC=@S6T!kb*~{XXdhL<zHAO*zYu6o^ko0PRFNhH5R_0*%CT3yWh9@zW+G_-B@3ty$U17PWGi~gE)Ou_)EO1e(QvlHRQ&XS_HcL)fp$yfdS+<ZK)HqqaGQBA#7LQ&OfwG85;dK50vC`x&!8%UD;FC2LcCQ-3En=60zwm3b^(<={bHIWPG+gx$G%}><yw@FdlRDX#o$P13IjaTnAE+5ASZOOq>IASR#|TPVDcfH@<R4bxu?~!ou@$CQ`XFbwgAIM(0V~`#87NjZ!iR`bNoXwmfmf2^gZ=4pBh+xJFf98?TNk_fZ(_n-|NW5)QMMQ8HWzt(l<%EZC+3>-trrba`lW>&n^Gkcs?F5(TKEiX2->=%ryOL0^~Q6(q^nsh(cYu`B4bXm-A}&;e{%1TVuzh1=(NDq_6BX)?ug&xPj+mdD$xs^52&nIQjXa>Pe38GRw>`)L}UjH>_Y<K}7*wD?P3Z0hBmAG7iS)^@DJkKlOAzI*NWGVVM<;lfM0+28+lj8A5eLQITL`^u|^6^8%s~8Ir{V{pmY>#Zdd?S<F%IC9j_{cmlORJi7o^HvCW7lT*2?hl*v(pvxQphi-w7;0mxdK}1A;%|f^^j0dQru9TaTX%QnDNrxr70eF_^2D*;XQf#m<&BN!~(Tp??H7soHgr&P-qrrxRDK}9TFevM-aWH8zs^rf?4J`fuiPsc~##Ppv%w-P{0j*JK{^9kXDY;L1!`a+ZA)=bf7O?xL_G<YxRxonhLP&E~U=IS|6C5O?v=}~^exDSXxIxq8k*w>oq-6={D?@k$uW++Q0MxM{3V9Dx-k><>q*|G(>+d;AEs&x+037l7T181YHlj0b<L~z)=vm3%{1R<(%>wZ%e4OCV>1yUexUPk8!Z~rj!#o3suN9*NN%{oO`M4VUjz^M-^YUCR04;?i8ZdbmsI-WA8`t>qbf_ID0DH^XkQj^2<S8eH@zq@xWef3f9c1b`_&5eNzI?`tP3?9mF5BJA8{3M!D%vvGdZUVvn5G<$f^DiCxhxs6GOS~IeFF$oY0%f{^JEt%wW*oX0R?<STVb2u`T@4D)YrVM*J5;4`7RDVe!`q5co)LE_q6Q$dXVd;4{>5G7sLR>X(h*)S|a3f4Co{))G``)LNXSvszPH_+8@YF$gWr3UHx~|1zLBgf)*1p+fcDLvey4iRM=<3%xi{dI#Xw(4+%$HG_*lf{FrE>6jpUA@~~!LY)%$VCM?y4llWzB0CS%flXopfYy;tV&5rP}F12a81S&ioTfWdyWs{wFJfM`93)#~r5%IF|Z{l317svuM@fAt7*P)}7%iKWr_T~pDlhi3tdo*MJb;0d}->gD$RBqUL(wXEA1t_;^QO*+@ug&=oUnLuKL6I${tTE!oic<DaJJVbRDG#@>u4{<2r{VYoKG?5;(7}=62YsOkWP12QINCVucq47OG(IJ}{Uu(Tg`=H4j)$#l6ztrIC4mGe_LN!G&7~r)@p$SZH$<0y%ni}h@@xZt8B$tbUEUKcfl0nF`2jk!Plce*(0T)a*Y-cVWSI87x2rW($qs5MdnL+?k{t_)!9iI|rTNg!w(f%FW;IZ!Ll2m@c)=`$_EC9}$679UXOxYHRd;Yir?CA4S`eYc06AC(rXQ1!qtmH`E0yg%6kt#=E&;+V-s_d4n1##&(Ulw5hUb?k2e?{}!NEI7KjV(;6Hgr1yXro(6r6z@V(?H>JG8+QChSOKmzG<Ix~{o;3AqscrWAw}=dOr@8>wG_zOI~%w(m8}!D8kTJ^@*mVv(r8Ky!>os7(6deA#>lozO;C%WJ}?S=vqi+DN2Q{T$#N)GBR?zD=AMI=vnEc87X$SMAlrN@>L39pmMU6{?ZK4OZeRf)C;9*7Ld8LO<fE0PmAGU+0!;g|-@QL<=IXimTA7pS}BN>veRc-R~MV8%osd3L1{4Lo@>|YbZ(aG-?6~gMcbdFS%ZV69z9ctCMECJ875TZ`Du*7`!c1egMRIl+0BbK=)iCI%C~RoB1U)?sSx}*YN~+ZNI_pyUizAG@}LnCX{&ycTHErs+F;&P=7f%7Eh>)>_9YD<Iu2=J(Bt8A>Ga-haWU~?h5<#t%ClNXSuEkO%>MKeV=-q;wyXkkZELwG?c=+05oOn>A9~44%1p}8oV=rQ$#5WQ*Ix2$ZzY2sHn%=0eXm!MRrY|85^k@z=2lack;rHN(BF`$P&qU)q%H_7)!xFe{cf<h3@(;>^Ua|aqoKKJtVZ@j=7!AUz|eb9T6F1>1JCvA%EDz82+XdwC4w@jhjmX=-_(0LdrJI$4DiMBrE&$&M`5XOapu26_pvc>q{(&NNki8Xolp%?f&`QEmLVgv;n((I;>%dW{bsCu`BX-TSD`$p&eakb+UxS48YGBi{KPV)11boZ%tkEa$JVM%VMzClR;yu7H6@3!<1|{7ybUL0jhqszzkEyeIE#@wW0MiwNrgj*1GVra8N%o^dBB=(H!1^=-Na?t)+ntX#bKRfet?&*ROFSzmVBhd{+|Ua(dd{hGQ2G4ixp!14OECPX1pC5B@_7^cjb}YFF&<b922Do&BX!t9cLBSFig*19*2OEvJ5A#WGe#-_sH*5a%pZ`{Y99G}nbtf7Et!87Z%u9h)5hz>vVv`%g9^nQ2t0-60vq8g*zk;U^{mzR#siTF@{S*+~g#fQQ%-KzyRf|A|Y-Jq~?Wzy4cuH!L3kn(MC0T(qWec+LsK7bq6@IWtS4z*n&w=pIGp&i<z#)H_s0Suq2*8As4MKS0$qmbGXnD6HNGFM~n9UE<XXl)r*rOxt5<&z@P6<rj?mlE-v024^wrhA+8z2=ybuS)69CFoZ)w97q#eySg5X#A+Vf>S48td=pOYH%qDM{>a@neh7e!Gofh#8aPF1luAddO;9{-0bBGh>JloJt5|avRQegZ8J5x4F>=H)vWUFOK(fyMOJKz6TnN!1HOA8Yy36kyY}h^KiP0WcE)l29JZMe~O-ZoXN3jd8Ewc>_Q(b3Al6gkr>_n*wxF?vbzm0PzVDFyO95V09Cs{5!Pz@#h#MG>y7L3P&6yZ7D({~9X>*GK_6SzV1M8QqA_~N1J3)3d3u;Jzqol}OZ_Dep9$OXj|YK={`lA8_qOl<RQqJr68RahPB9oCAG@2<CADc0ar6+mR`#S{Cmk~5$#bGBMd=9F6F`L4x55q$nO2nOYvUC=<w7>AbNHxFa&E$u57(P+U9oPWqEp4r)DSs_x$vu3<icE7?EAX_mWAcmGEXPRpl6_JreAXE{rN}@Xw6DG2%i2>glWzpVpbWIe-2yc1KK{IFJ&WVPK*y1o(o>C?_31<caPw9PTaa>dgpW?T`>$mI4i!&npt3dAt+zCd+S}H$UVMh`BpCS!kiw(p7EdRVZw`Ix;XwW+U!eT5RO+e#aeqU25H6M=&+LPptC>{7Sp|Kk@42G2SI=g-DWTj^GXNrG!V*p$xn6M%&_rUsier3N(&Lu5D#fBl{c-~J#e}I89mK^u%7?wmg)-n#|w_52Ccqjrr?Lt=GYnO1&O>LVcOTj-D+vy|ghg1w(zNc$;nwJF=<}LO4e1E{I%o4GIx@n9^uger1vpeI|x@9Buwfx%ns}Tqh6#B)`4P=_~l1v6o;X2t*#BG}PE@T8<Zp><~)haTrz&9+pRVZKv$}kQ2W@ah?ii=1Cn)rz3$56)|C}A>GQMZc}eean%<uX)cZb2q*(_I2v`HC8vCtr3S&?_+k8{BC_geGpVK)(j|L=vwsD?>-)EC{3U;v}0#e_Y)mIZPm_SKw#vNETQ6o-uv$10*%MQI3&Je6AmGj5~B{O&nAc>Fn$tt6v>wL2kh9j@sHmJatt#Kh8eDI97{P(Ww4{gR%rtZ1idekcS>v-E<2$F^E({?Q$MZ26`j!B$XQ%wXYR^N81lI0H>~ARv=-teIsKlK(-gK5f@%i5sG&FMDfClG~<)fYiTW{YAvw4tGX=qXRr$k`~BYS8q8(7fwFi#{x&sumJ;4APOpnY00JjiUYQIW!fpfv?6#tN>AuhhV%M3xwA12IutV6L#M^X*iaS%H7qL_iDweCn!Os^+&RuP_z~oY$+;2=pO4Vewg1KL`Jz^%rn^#3SbV}`qTB9TQ7RvvL$tx5jnZ75}wusUdu=8`xoBkS5gKcZBa7Xe5&5NZxNx?wW?6@v~+-Gt?d{(tvE)igRmUvv!^A~W7>yigDPA%ev&};}!x#sLxnQg)}n7IrqhJ!L5Q?KCE1$bm*k##x4>G&3sMpFZkg6H?SxTU<@=*{ezesgd>e7tP<Q=e1kV!hTlm&^6@zb{sf|B2a;%X;8^4H|e{gZ2txbh{9TBLJ{0fn8JR-bh7(2tv>r8d_Ypd{RED0*LJ!Q1t5lbG=ylJ}`9Gti8RlO^6pxxHH^yMsG)J{p=dKn`fsbT=G^v8><R(D!7@Vk}kf8hJ{5HKfG~zvX#%XaGT_qm5*h0)cVE=<_!lbpm^5v{R28ai^4LPV+kU^*q=9vQq;;Y>5IRRP(M9gz^)Q>Q1`h3r(f}`KN7SbjU^XABNp^z^|8|nv_nHpyNELgsZiBWmab_Sunx|^T$^>6{OhNIO^&GMnp%V=)D0Ngt+r86PLwX!iixxi20gMFg~V%JYjFDM{muw?b8>7{UptH3*~J!PM@UNA#FE_fxjvxwzkB`xi5x?@#V1ejqksY+Esn7#y&M1B*F;-ObPyte$;wVBl$$cezw=ZIbBM+oMJ!Vin86XS8#<a9+ix&BC%ByN5X7;WDD%9+`i9&pj;@3dH7{*pS{IXZvk!+d>-&#42)AA1YeXNU@np=6ANB)`ube}9Iz%0P<7)W-S#JUze`ZNs*qfj~x~KoQSR~SD7DSBE6l{;bu-q`qa-4UDJNwor(LHP7s<wpPx%p6vK5?A9XFDI_?>yU0xSMzItO8{vpq;ahIQM!QENsa9WNpdnD240_?ayR|0##cfI6spb`0=8Om-dJCmU;_258(7d`dC(k`KJ+5<?@wV^QekYPWDdRaCD+s_?Xr<86Ts?o*QtuAg#IUxl|0r2M9gJn~Vre{euEsij$<CIOcQo{yizXr6`Cu7Q!d?;x6S5+|wDtCX$F3p1!8GBzPkO(WvMBUE`lBsb$rft8G)=7CHnD|KKjQei|}~LN={^cW0{}+(L+Y0bSAl{pW9k%M}asY0|9H7Hcohfkv1<f9bUN#N1aw{;?DOJoH|{_^vJLo!EUe#Y9RLv}!%DIN@9AYktL~DHyLh7C0SJKl^7^!fj6s_(~G`o5LR+iU1t}UuE(0HMcSf`HMr(q?+TOM<{=&>FX!oGLGXC7YoX7MUht^CpxM)H=O6H420YT-j{KoLu;9QkVl|Oo(7LAu7bOqY(i6THa&2>RXF8^y&Q1LDSjG}T>QcJQ#^*Saypap$C<0Xk5Z~&${F~>DqZd+;5Y<Aan4G7)O^ZyINCwU1-Oo(EQ931Nek$~5P6N2NHrPu(jwQh9z`8ynd_>y465+k+wB)N;?Pu3Vw~I6{t}LInm;+3fk5V}scIT%*9zFYY~P_*f6e3<7-qPYHao6Xq|t8T_Y33%3Q~Ffz#P|8+M?|N1+U@J;yIF8-B(FXQ9S+o8?Q;Dl1`%!AMp-iK5cie{9!E5_TwYL7CbwrB0OU{fneD?>lif065Y^=0?9ma#fzu7ieNiB8G}<oT{9@TTfN{!Z=;L&dJXu(nsqb?&;C4w@4KjCJ3W3VJ+F#V7QIk1QAFOLZEg=3qv+cwdw7p>>*+mt)6oahXp_N9#a0mo7n;U0AcSV#2>yCGX+MIqtP-=hJspyBa^i{uG(uC?PwCTtrN+?5(p);l`oGP-KV|urX89sdJv5lkf9qFk#i6fZ)J^-#Pxd`+hYW72g<df0w*gm4C<vU4zMcUy1X?O)NlBS+%vt`7y-tBplR`Z`2p*+bJUOzObZcJQc>eURZa7@PXFDI?z>rS=3KzsG(AG2XOpX#dIdm*I{-UL=44?f^1S_MjAOD(!1Z|fAD@6DqF9d2;rRldn<h2jzm`UpnH{G!lbcs^Y3Ys}8ASezXM*P)j72=?IkIQ=QhIzakRybN`5V*P^51Zok>bVJSv2$Q66xnA|#m|tLCu~6|veL&TQ8`09AOu#LfQpMH#Qhkz1Ar%3R=n&?k;o)ZIEa6?0htq{t0-b(UA3<XT{LhlJ@#%j6qx>{cmxkYOu_$6$8rwR_0`28egzc6DSwa!e~j?vt3`9wKhT@={cPSsVmE^xN(ARJiJ*q4JmxS3&M~${Bs3rz5-KTmOR6M?!*Zw_K7czYqdEha)W@%Fp(7J-mgLhKex+Lkv-*|Lr`oNK>}<p6ghx?gu*46iyV_Dyv~mq;GZkf?Y>~7IlXB%lrCBj<^PYHc4W-Oe6a%tO4wO42L~cdNc~_&VpujJlN#~R$7!n-dh}aX@ub(&r8>V<19f}4A+Bd+CF|0%d+&|WY1ySIZ04Z4zJ*wA{d(`Zd_SU@!Pz{7yJszb&S+<ld8uFc*j^|UvTc2O*{dF_2D!+<@l~{-JskN|;9<A7_!D^RrHlo`RLV4Hh#&1+lKaG45IK-X8lX5{ttV{gSZ}S;@Lv7F3k{|0egE_h{1FBePoh(!9m9BB)ocJC~Ol*P;BPEjYF~c2e#<5R6YOagnQYPB@C?tdBVA!oXVZplg5IHoYU)sqn>X7>{bJ=7Gu^rB+?PepiK4|-HmB1P*jk&{92F(h^vpRh|o+p$wrFoi2GCzC0PvFig|8)O$pi3TLXx?sU)enZup=px_jN#jau{x|f$RkDNImXat0K7NM!&eR%P<NzC5--I!pKx`3sr%6`Nn7Tn$LiR|e50d_SVS1u&STqs4QRCfmY0JTBv6gO@6Q-SA$YTbe1p5@aUY6;*xTxFy8RIVa-6>JGz29FG5={ECkJ7=9pz+I91COf^F_RHgoA<v5zS%4T~Cp#x^Lfyz$;P3{uysb@r?O%hwP<5tqdnVNUK$z;WiQ-a%X<l*vY>7x2icp4w`Z00kq=4ywmAe&QT0u2z8SoK7k0y-U?Ud-NKLE9b`88)Kx4ZJ;~ntpg)nOktJp~<&I1QLcbARiBR6{P8ya7(vh6cD@3KcUQD|<`PHdo%MC@DuRYC!RyGzhJ6$$0A__GMN*M|mOA&M<*W4Nhe{UltXqd2LH-BKm+#`m55CjXsK)UBQWv86n?|Ydm20~QdH5;w}G=JD_u)su=8iV?z(~G9VlY`_M$aDvZe8d5XgfE|NRVM*ii8uQ}E-;?&vf6RS+ZUQGRvamzimoYn#WA1Q<LxC8AnsG^zd$?%sZS!R-ZnYdl*EL4%7_WIWF27?7&Ywt$p5)6g6a|%UbIFKRS7fJi8vPCBvZw<XykCey0)&3F*IV3>4A4kD&=(fYRq|ES^<sJtRBYR(P;U_%elueH$RSF#G}qqEY1L6G8rnypHNjpvb_<<g4gXlfVjm64)=*XH-V)zIOb32MvzsBPCay4O+4pt&+;&<Eu>}yg6?>BVwzfve3v%nzkTrys#=6vB0((i#FblT`9K!X8X1@97Beo`9HkesuXiIxz}TOMfi}6L%x|Fr>BYLU(^9sX8)eCJ-zUN{&Q(M5r3sj7Hv5`i@c`m_k^KNXy`5k~w(nfulCjTSrgIF$v5r4JeBWYzacMSIaXH|WUg#AY=rDA*GOW5Wv;ev@AL<(G(ZGH|cw&aevG;Pq___&fgF(0w<XSP)L{%SuuX$lm_5lwWf=B{f<9qlT7rf!jc71cZtqm>P`TTNr0V>0jZ4k}^86bM`@Ip&p00<ZWpr0Y^cAJ@~l4@|uBr{#BBjUwK>!rcvg`k82tWXSsVul<*j}$PR2{Y`QuObTqpB0k0?0`uJZj>2$^afMI#Q65|P+lByS%!O__@-S`6g!D;S!0Te$&D&&|4;%CgTNDYP$~qcFKEX&7X!j9Edg`VYy33BJr4B)CrK@SgR5ltc-Gq03(oJ~EO>`9YMfoRf{rE)19CbcHkPmQ8Z82Luhb99uA~|iq1#p&Lp0gl00>@)Xe!Uz>H*}Ni@3j}f#VUZApfn)A*TqOC%qsy!&tDlk0n>Fn-(nx=dJ`70Gs02PMkFMB56P6rI*s2@I1j2n~F`#kT$Q_X<pFoyh+@JQK|j#M%toASv(AR#7&5}8O7*=Kc=XeVjWlC?H_xBo7Y$r!{wi*`6cy~hEhC7Nf_O%Bmu#lL+1b_jKmxhx$=xz>Xg5t-$SjW>H3eKWcH>g!z;fG2$1ytMtJ-Iy;)__vVIsD4Qf1qHAjK*^MouFp!SMT=3;K<t%NMK<>I*@MW>l%a2kZw7M;s#u?8*8UfW9!WKdD^NpuQglb|S6q)AsK$<hHT4BqYfvIPq#Sc8?UGolGW*u@1lqY<-%+b@84tJY0?LvN(QnD@xzwKCcFk~t<zMDo=Xn*qOFQ1MQCT<MG-Nl3Mawm^KgVV~8+Jh-zwBd)a(b55i$CAe=2;I^oc%JS86850`b#rAB5IN^?sh%GQ20qgEiZZ*N$()bzVQ0N?havZwbk>osDx3q%58*pak%3KfaK+Pmw>jSkNxcN{bJ1<s)lql%rU>VRg8+^L;V<6@44Ylv*k46^6i`&3V3zRZ5Bikc5T#Ls&T^z9Nfysm2A!x5NHYlGiMxk`=lP+dysX2-;>O;6RN6Bm`G}f7ov*cGZbtiQ=q6A~s<EOnc;rRGD3-l6c=a3@dFUJDQM%KtPN|XCCKXLmem?e0oKeTivJd3?W|Ie3!mYV6F(Uf@#oP6ebs^*MfnuC~cas`(fS<$~q4`8-z0bmN+%gztbX>XQ;U73#j3>A9M4fp2e_Kdi?(`OvI&ANd;L1XVi3bAZ0Azxk(bdGOYQ9w)x6(BPzUe`K)o-t;y-V@BbXL~xkR19>YCiKk1(zCTASvIdvaH60u2JyarYMva8EWH3yV3Dr2RApPh+RDOTP-<#W>B!E16*9UXegQkBaoy;ZJ|LP8cG?B{akJ+FI2XBr*UYlF^{2M*Tfple*nxNi!@Ma6ihKium{r6W+KQWfG2lBBjF4YTHXm;cG7KIwTyBG34j3s;xHt1L>)pV|xkuDeGXdXWv=M2YTM$}^n@QmSBZ)A;2V^NXoabY8%n2epQgy^5W;f}~Kwvs2281!$!ZzzEWrfY7Gv=E*n{tNbTxcN1t`O9lqoL<|R=)Bt19{3-4gT&T*Dv*OVDH&6^NmcxM+n;2(mJd5K0*Caaw9`fab!?Iaih#S9t0^2ctRVIOUUPnn5t;Jeh&!Nufe=(L_G@jP5fFgDfk;Y+c!+R_P@oOqpfjJAk%qmq&*m8Y#CGQ1Y^@M+ttR87x>QR!-{B)%v-7sgo+oPVjT|(TtH>CBOwGzFvrQAdHrDS2haH7;}HR=dIGXRriGGh??|k*UqVPXaS+xAgkt~T>&Zt@(rK-Rw_YnbdsKxwc1GReHhJ^2E#>BLk)4a|W5`-SMzn{oE$HjPct81)MJdVI><g6amqSp=UWmik`C1D%m^Lu&QP7JFSjA;nZquOdg&tPt$Zo2#Te7ce?vc25fbwRV@C*OKYAWmE^Hwh$mY_RC2$Y+M4R0GbY+h@6M|AlqnWmX=Jf?#n@~X;RHMmm0!HsJiIu^1apqU##5D_-COEquH+x9j$99u%<m>8*X2G2UO%LX{;Dgzm0a!Xi@8veu=mBfUj>qb6HCV4?eh&jnwvhnWa{Xj`~ZAup49>F8&3>b@y{PtL=gn4yt_0i`~)uYeuPMWv75mO=1!_eoXKoBx2*7~-Uss_xF;TIz}YMfykyyMv>093deY`_4iMhQR_ho~jhKrhH?ZQ~=Wt$F?JxH@@VwJY?WAmlE*mvgDm4C;Dpq*XMM?iuy(H=1tiC{+s`H~}&Hmc!h3!Ew|d$VkcLGhNg-EOY%j+k$pvrBOZ)W$Y9g)Oa`H&;DF{9miDnc$8CQ4&1%~x3;m4ZQ0E6M)9GjGd)0tRKiyODMl{6qwNX+xM~lP@9fz_g%R*gfsv-boR_8|M(}<R>O!y@*gF()impAx{s$voGvs9Q4}uRLI(4%Jj7p^c6=!AfLa@U?vN88hMr1Q<`Lp(w_N1cJ>mC}*^G((Gk!y;-huFX?K&jxb2;BP$iyhY^<RKUpG37%27Gbqqv0E%%4b6^`$|<VWjs^w|R;>B7Ib<t}srEx2^bm~04?BKtazxifj0sD8dF{bA`=2)f7CVP=+amNskz7&c#u=$=4PdwtR+k252Uo9P*$Y=!I-sxDNhZyFU}=BKEcs{N`J!RG7f#X2nlPKS2%(iMXDieeSeE>_#|SEvqaZi@oL4X0t5}XgOef7tjB3ize2z7<x4f$P)^>s(KC#Ttq|@M^Fpy?yL5YXX1&>dt&{P)HPpsV-J_>vsAgeUax5Js))tLd$V!g?!{Fg?dE0+;S$$!{AN;#ufff%4Jcv{JapNwg`0R;U@meFc+fU0Z~r~H*}j}ou3Kqny!LvhLKsbIJ4|0iNVN(#NUZuGlq-ASxYlhDlFZBC+i>$;!17%i+1WRT{kG)+-x(7X%@N}Tr`O2pMVY}?nPZ1+y~gUi-A*z;kcVFaB%(`D(r>Mi8<wl3b;&4>>D@7fYuLzabjtJq3Ia6%$WTJY`NqO|K=F1aExWH<Kl6aS*QY94g|;Xy9PJj^Sd#*77^+W^#4iE;22c(HJsk1jnlV#ANfCcY2M;tNS)b&T=Cz=^HMcMe$vBRWwL5=_)<fl~Lq0*0Z#dZHt+xipPoBJaZyvvUuP<%#+N<{}s!^ZHVLjtTRaPz3M}UrdwIR3<wMexnq4K_q$K!^>f}#GeE>FXzwshhM0zGGBQqL3gN{i<>p_HSe~FNs-&o4-WD(+%{&N-1Gyb*dsrdxc6P7Yl*P^pl_vvw~`wU*?Pw0cgsc+hN@9*9LY~vQy6hw5-a#FO_ufxao#vCPpILy7@K{OEm!K7fu7t56`eW-@BP}k6k&eT=UeGr`J$p*3YB>2X?FaSFhPbyx0`1hQpll;kT;>)X__8onfayJHMb$Si}}b8_@74k%G!85BVg6xTGJWtm+?H%6{;!))@>T@aRntoMmM+ad8JVG0pVV6&P;_Z+-Cv_oI`6`YJzQ6!#DA#Kv-)Z<XDfzGsE*&lz(1!#L(>1<8Pbu?$3nVx{Xz<XK7Ikc9r0gUey)S_jOereeFz&rB>8Yt^MldZ_5*To>KD5#X#OSY>Qymc)ma;g&ClK@c)H$18ay2b4au(N;W&J)Hzw&FF&RT3<Y8>B(UKe_!iJ{1}tWoVUEU^463hPrLsef3eCAuH8WlSikr&#zzkL!huR<>yL^UCF8`6Bev&A`t(f{IMqw4z=3>`U3LmWE#55$F-dLRuw?&6l`KP_tr0BexXrLPxTqWT<FOR=5hQzIs8B97lans|+4&?pmy#^UH+WyJB2?(k1w%hv?sYQ6c2L*LHQXwK}u`=1Q(**?3a2S`xx2xaVxux5{8*4G9I-@JR0L&-EB<S`cxK~ob$rvki#Eej5iFy(p2a27=!N)j#4CK>?u9GDl#Xh`GG+G=K6rF&2X5fsSVTKLpuFX9&yb$fAe|Wn?l^B}+Mw_iNq`I}O!=~}fbz-#6-tlH-i0=d4A|#{SBfhz|oH#R;F{iPfE1hW-fkk=#B#gY%apww1UA0Z{M}vzoT5&PkGR0F)5-lglvkVCl55sYy`uo^GQmuaU2wIsF8w%)&tX!X65t-k7JC;FT9AObIRq{ksks7#cacbzW<=0#CvW%k|5O5C6ql|^gej?T7B^CnScDrG;xcmaz6#Or1?THz_x}V4oJvwqk&x|;zBVVzo&gqv20|VJb#2V1~$HKEp8itAIq=*<s-3gBNZ*d{@6m=Q<=H@U7<YiYT@yi?;0OXIon`cRLR^42qTQ_iAieErp>D86yjDJuGudr@Z0*D{t##=MJ)UWK$yykb%1vx~P@*E`PW`X!AUxA#P%fRrj`A#y6T*ty32D-E#q9q}DaxP6nkRRQ)IK1PA@@Wg0C}y6wuguDLV(c$5<p(&|imQAP7BCNyeNzlf(-{i^g&8_`b(77$@`s(7V$5;gCdaAdV6J*~9L^c}w#iB>LpQ(ob0ED~X-VC9%1UlF@Uh1=MWc_Kf~o~BGkmTd^aP(rJ~H^ckB6tZ-0?M3G+hnWx+T_C!dn?~XR5|BxH9fv)3~2<nb%!qqwhVtz6|dDiJ<l%{Vr)6I`LnW_cu<F;{p(su90>dwA?^*7$O<1he9S(ZR;VdPAFH<)Y%%Xs^j+=s%Nb72a+av__4-XDcYM9S7$$`xoB<asDgWdsz3q{8TMOl&IQL@<>XiUwH)@96G&C*zy%N5m9unc%RR6nen<_^AkwFbc))s0W&0Y-oXARe2#S#c)@^eg-joB@2fX;1->cKKdUeS6(`y*6Szr9l+70J0nJ?YZd|2JbKY(Te%y~?!xk~##?lUbkqn%AQ>E&d_4+BHRV@jlcjxs2@nSR*s{Ry^KZ;OL9c^4w2IA|4(?XL%1pf3QO9L}=01+xPEq?&kO=k40rN~w9HBF7roD5pO$JYN7ssNZZubNHcbP+b6V=Z)>J_i?7FM*Dx)^v@IPqpCvE1+XiNX#QU(&Zx}$BKxN4svqvRvmg4-Q9h*Ld%%OyB)XX%m@rsqR9jKRO4+)yx2Lw5N{O*JpVQ7gQ5u}xpLXWzZ2#xtn<bXitC=$L(edoj#K&L#jk!(>YsAm;aF^3TD!xBI&kvMgM!(yaIl6!`MdgDV@UJu+4xTQBOE#T)=#ghqLcSC~ROk!69Nlj4W;;ET1Q3m(t|*{t-N2QwREFf7^+`r(C28DL9{_M9>g<~joBQK^y>&Idq3TDd&zihO8#Eu)Ab{YL{PyKOqpkcs;r2Hp{o^S7=+spwpG8LQKCJl!+}YQNF48C%K%ES5EKLQNjuEUe|8e9oR^+b$82kkiBC&d`2MvL!!gfA6y4<Kh;U4uRh`69{3?t8Erbn|)@GiBl8x)Xe@eyR9tigUV&E!ZTsDn&?|6*5}rP*JemY<PYP2+*XyUT;-L=CKMrFi|6Xn7zAXO&4%^}#t7p1$%15_h3R`8CJ3>*S6K#9FA6ly0W{L_#Qe`i+ZkwiNZegtN6BKx-S*a>;_iO%|@bs#A}G>cG*jSY-RbcwDq>_KXc@w?txu78(4$a~T6Te~je`5Fu)@Ps8>j6a6nHBx?)U$(hp9$}Jf7%oBzTiFwR(Q$0o9;It*EO81FPooS37vnmIEv^Q7XxxLMu@ZP1ydy{^YhciL@llQie$@clYDWaDa`9R`gKjyqg2DW#mn&69EmIcfNLdJV)U(T&`W1dH<B!N~0)}3N*qL<>tS?q%8h}p<jjp=d-(0l%#S4%hgq+n-@SOOBamSEB)XCj9y8*<n>8mKWS0DJmu3ZoR38%K!8gPe&?naQuHGeH%if1t0iE3sP$qE&^7YeEgc+iub=?@qu;EEb`2*S|5R5(r?sRLMt8p({0c*;Obabat^Nq?f#gMrtSNOx{i*UUu_T0XyaWNx_f3&bZ}u3H9&h(G(?hU??@;q;mMbmPb^WtQW=L;XG5^h9!q3@pNRw-*lR7PI@=uPdZi6R5Y4-Cv&N)*c8wAi_7gZ2TU=`!0L2`GXc+zu9ND_1)ahGXgb>-=kl)5fGdl9fcW$7VtZy3MDVWHB><FIYulpMg&vmLsRO)()$7p;olQ<k<z37Di3)eKM?cH)rQuPz2;vq#g(6|2Q^^Qi;fwU2nsc{s*?};md}@}NK}3dW6R?>K0)4#Lsc5<6RC+~h1YbGsOtaaYmKahD!aN#7*4ETQPn<QrSLJ5vu#(N{JstuaWGdApzSR6p9Hf+1n+307LNwh$c{c0~1fsk0Wg(A@2d~x778{nfA2^5&cm0iV6DcZ#4ciPnZw!aoE?Z}gET*{R18g{h%4qZZCs(iccW@0`uhpuan{ri?uY>8Fn}Tat{7-ao7R&pyqUE``n$@t(^GBB6I9-;+hY|cy1~)61caja676`E3@@UYx;OvW4WC4}zs7%;bUGt)uIhTU+^l|ie?t04G9wbOprV6aNTZhVpwEZi)C5@n$E8w?jJzRuJv#bJ>F*m~fcL4thlSNsj>;A5gfOa-`l#td^&%M_CP$i$^#s*(|k=UphCIVRy6n7<QCv!%c0_ac{`NT0K_5u_;i70V4z9ml_MnGS=8h2&KWpTUj?>Gw4oA@-a>7qx@lizq2aZk;O{Ix50kBRs}T!gO_G@&YI1f)VJ*)%NOD(cpVQ}km&i(k6{UjE3t1uQQqt4GhY0ZObH0g`%HYK>^TXdd~YClUVNNi4n(rEs;H!F%G?wO=*(#URhTf?SPrU?LDu9gb6r6DT3hsoGa0JyQ}+wQVomS5%rv3K3o_Qzc~9$sSkJ*OBTn>Hv3$AnTQ9<fNYUS1#YO+S(Pcj)0-J@9*kyC+Z3L{BWu3t1?Dhi|Uc5OkJI6;x>$wZ5tCA2w&M&X!$oma(;L*6e6RQPDuQ39HHcSjHeu|nB`#gLIFVkXEN^bZ01@XyAJfo90Mw{rw7r`D6L{ZbnuYLT~(tX)@+Iwfah>T2KNQ94b??izRmzlmn8(NHFAbCliKn`O97%VMCuV`sy+LfXG+AmJEruBDJ>sSYPiw6<-i~r(okU{w@ll3Fu7~4<|0|x@%}?w8O_=N9iHb?mu~n4+jyQflA#s5o_!?4qTMbza@Qw)d^mstq{|45!Z7zNLDv8BHM-~g5Xs|kP4+)PS-t?!EGPAcy}d;_FL6G!N50Y932v?uro9ndPr&08G<=8=6D&1sJjA6G0YU3y<yvhw3dPthC5%l^Kn_uTJfSc)L3;>OLyXGAI@ytY)jbwM#>c}EkOrsTLjo}{YqDx2MdGF^#XxVIlk}sCG-h!xz=i9`GdEIvjiJH4!L!UwDx6tqIu%t&(W0zo+nYcD2}KNBT=H2X?HqEyM#NZj>V%F4R~L351O>E^%e?NlRV%1*b%;Bq=wpFLxu*zyL4@w=;ZH){V(|oxv{M&JRjkSa29tEuaoZnI+(O<AJv^il2SW3-XG!Jc?nQ=Y5=^S`G1{3+w2UY8ssJabIR93UcNpliJWD5R8FBn@T%&uEpRJ@ZrS6z4)DZH6$iEq-y?7%A7VMIx<bQ75shl~F#jSL`z{6`Gxev)nWj>*!C$%qLu*lTU#fd}Q%A%1cn~=P+gCcXFBQ+ZT96f0tiOa$(9ITr9u>hDY`vaaAimpQ_j4<;baF#dTghbI4@tE=$6#@B=XaLlNWIU@i*q``@83GOf1`RoVAu=KkynCdcK*;loG#-0$lV$8E*w4K!@FK!+U^DJS!XF0PWH9~M%^meoGz^?Qdb9kh>5gtRa=Scqc6H1m(Q+T~30y`Jt)#sv#&TE62fSxam?>g6T!aO#yPo1w(TW2~nHAzdVAn{m*S>(bG(UHDm_YDw{Tvc(kq{LI4r?DmYlk*2v^XH`At=A|n4<t!q@$kp`ynDzSWP!A(L|%H+s>L3Dn@jO0?QagG+^+a{@_SGQ^FfZ2OSRcR|!72;9<M!=aAkaJXx;O_Fy0(q!CFZmx|8)p6@um^@_$=hKQMyVtGFRjgLf>F_GLvNJ--zYl?4V5AfEMz%3(0ndx<}R>i((-yC5D0&rg2$)<h(rKNSrV!DDn#23%xv6HPMa1lS7fe`<-By;Ot^{d0xaD=FBacUpPJPgU*6VZb)cOLUE4Gsvm$+&a?vS6dw+Ih*D%=r-SQJVs#^Ca#2aVfU@k`Vaj<JXSl>8yb@|K4cDbDYYKuooe_NSshVwaw$!U9vdn2Z^LBBc=O8r9e3qeTBG;{CDTW#xWOKa7umNHVJ)x#&N9YHE8!)f@|mtyz!9w8r>^KLfDU2I82(+(-~*EpYFv8boh&dc%G!nJ^3_Z_F|6ov06Oti6=V6g`o7Wk|%C`9u^7J4<|R8JV%3xwsz0_ATdb8?jC@x4*p><cZ9)edC<8hs&byB&=R(xQmG`p7;WL@L5nItDD@nNr$wW>o<lkWdl3Ivl3<Z+7nRU5EXeU>09zy8Cu12C>bX&=2XVMRgW0lm3An>r7GHsPCaO}H71bgp4SLR>ivgM7TS~qAvm&h$wIAL(sCwxJTO(-M+xt`wkfa?V+-ZZkhjhq+s!*Y7_eJFp$tOAa5WyiF?#x*qjR-(NFKsDJ6bO|0g9QG0X;ZhCQ;`z+s;F6f_PhwRq2*Wh<2t6ap$NBw6q>ns$8CBo93jM8&D?FM<iF5nLymgCJ@^E0_bgc-gyh;bVxZmImLXZJB)E<J6(j`%ZQd>MS2YLkv|0<rBujd?>GWBseO#0QiT2?)x<x#T)kJ8B;ECND)t8?5xF<s-2Dk75A`(KIH72QTS<*B(*YS$kNYVAk-jv$D*HC+Z4LL|QH2A7Hhzg=;0VseMi*)OAuAY@+qmfR#N-RA}w_51V?jrV#osezm7(%4rd4(cRW)SavH#krJ@5oi0Em!a%qY^D8Nki7bK4EsgEft`7_9Wep*4?ZklN_jZN_cr<@xdYtxnMe*6|9kulnZapHW+2r+z0mzc^Zr~Kfn1wWf!sU8Iv9iT+Jt4f<SJlVNctbZhoPLs4w)4P(m(seEHmAxi?Z~$!}bPn?Ee)=i?@j`k`P{r}=<&BFH!9L^;_r6&07IEN90a)Y`dS<SY}Z+n`R7*2t($BttLYjcF5jSXNEeg_1%@YmNc6>u_M}RS&WYIWKV~aREvq+EZA=&|;D}Y0LTMX@#+z;1Za=d}6b_{Q_02&lTs#MY^YdRIkhJNFu)EKiA4n)bFh799OQvDh^X<FnWS4-?x)nAXqUPLvOJr2S#f|)Y!$wt#8=WV7s-acwT@<7#uIJEMU_<|M@KPf(uyOXH-jB{^n%Giu?r_h=FT8?GXOnz=&a>Yu}&ZF_=`E%vrzLa-r~}G754<e})b5>H><*1Kn-|Xg~dO=nd^lVwa1QDIp@-ZP+6)2u)xq76Ahcj{Qxjjiikq-DJh)g!)G)17zQv!z9#pxwBOk!(gsDOuy+|4PA*^YfhJ6&H`Y@OJvzXu|D2o&d2NW;n7&GUnz-{@1hMj#19wyEiWYd->(F2+DW>llH7nXI`bhb(wtqJV<#BS^cKoVD42PS@<kl6;4`(@K{w4Dw`YB=AFkEZY*70+G8!`0(K=x>LFQDyIp1W4GWh;VqkBPnD|N4Q)@zf<_RMLvdSt}_PJM>+BOp6Vfx_3mK5?*EU>kz9!ZBv=&S;4Ih@m$fl5&f-!>_FXjFQJaPo~RgkAu&`D~OM6kc(+#`@EC$ZQQG>xKB7f|M|wb|6<JZ2ygZvWsFQ^^j!A0Q=VvnB>>ED=Mf7T2<)uR3OFub)aC-k#dfT=Itlma<^<{}Eu^A(<-z8GSVQeO8BR~?e!G{3mn?-hI7z`p8p|yJnub*uVSf;;c3{#+qb(a$e3mKU=M)+~(2-AOIvso8ghM?k7+*;+Z3Tc^zPeueFUeoZju&tY;&IjrRp63?oAlU)8IX0iLP$Z>tm%Elb>-^P3ica(YNlKMJG?L*cb8vf6MA_hbf5`wk!)6DXnU1eG2pD`h1ju*1HqTtOufd^j9{n@S`$SAyWFkp{Nm>bdbcNlm%MU>OC}u-gEtD>{i`P!v!zW2q*F~Z+pScDiA1agO%A(0ar{Dth5bbD2?cyl3vk2+D<&|&oG?dzQ6OPXr{nv|?L!bV3xwQw;Uj{o-_s`IaMK3hCJk#QFF(XcvGSljWyDEQg(1#3h2J)~DX$p;$j$L0C=Y!K`cfx7pyR%%ZQMiy$}8pZ%kb7o(%+rW@~+Z{MT}OGy~P9ILMWI3muAtdBxM>0E2)9qegOenP$bD()1Su6lq-L!l~-ea?gl)U!<oJN%IC8+eqC$WGmVPi77-0%uX0FP_yF$gMfV8qO;&&?+0YcV*&^ia;E2{jxP@Vg?5H(@Fs<xKC~yD^33zN~zm8R%ME`jB)mdVsH3rORbpdD<49|Lu(V%A@AnL-q_<K|%q{o+%K6)7gx+8P8uGs{J(WOsQ)>0r@gA(MDicP!~xaH3?%>-iIhwE3)pQR;TwI8txuCG|HMcqGzo%k>?{xl=oCay13fK@y>Mq~^i9$u}eWb$+OMJ|(oTt!2NuC!(8JxqPuH(H6CCkn=XkndbvU`SGs)!*J48fe~p%t<HbMXh8SY3?bgekbT%zZsFlJhPk0%NCQ<{O(dWK#^H5B;{t{qQ;-ejh9GB=ZG^lVL>ro3hrdlI#*lf=~4({f-!1Rc8|zS>{OEWxdK<_;3&f8bUS7s<V?~jmac0*zZ54r>atBiOHys(Td=BqT%F~Oi%UFEvcxOsTJL1SYbOrjO2lVCIL;izK1x6+=_|gCt<>LHQ5!V*2%M~64b*47>(?lV<E@%`kJYR$xbKsnJ#gnCx;KhxS0F?dpC%Y9oW>8PFP7<?sTQjCDrI@6ktF4-M`~5Udnfni7obf9#(+`1dO&j^p97ouEn#$n3JG}2=&Gjv;A?#49~6j;lP8!44<lL|tjs9dnPGlZ?Ye_<F<^FGrWy=FaICySr<w51cCSThWm#$E_D1b&m{g{Ys0H<4b6Jy0AnLeO32X@=PWq$Bp(Tgg-lB@hnC6u97f5qRri!wk&WU0`9r7$OG9wCqo%d#6ZH>$&?^3WIkIR}m`J-3r+Nu7!D_?OK>=>hUSuF+Je>3(?kQO}n0$r)EbHa!yjskudl-HKZU~{B>%OudGAol$LGsD6~5iad=hZ9|f2xx2=&HE1@z0ps96Gu;oG1fHof;`>C6Q8+KukxIdxw5A{oYu(9%FI>7<<E(neye}+*oHJ>HeGypR(lGiOV+?YWZ^psQ<*h$n{ct)v7f>jt1V}%Zb}`^r)P7ob#l=876|~Rh3@24FPWs(@TK7sR*L&jNIPBdwYS`*Gj*(nW$8}(f=;y}j>PKqNDIx7Y)BP3N|AQ-)teAG|48JijH;O7{;h!1oOR1wThz##insf#?JEKfqH8qgc8E`bvv~iZk!47TO(jKQ7>Xr~`hd=#VoMl&%~Gnt&GuRv5`|@2K(qYs&rWyOU=bw`R7HW)gVk|8WeeVxt+19yU0&;D=#Xx{$eE-|D?M>IRE4M5eR5)o$&=idv|Oc@U(3ZDkf}JqU6Y$kd3bEjtfYx(^PC+s>t$b~Tk%tG%6dC^iGWi&PGcLIWlOc%tHfg`ZiC@6o2%iBW)2%vsrlZ<O1uaXa{2_)sly!II-7RMm;k{|{FHk23-Eb?B|yg->w7t1hvT`S1#R*Gcn?I{>8p0T;-<d7>*qHiAL{CInkfz06LA{h4HD}Q{DSWcC^l?<KeSb1h(I$r|85dH`$*iO1L-B%>s}4mZu+g$dclA{q9`$PF1v{G^o=l52-=6O$VCg&nmbzBRZtHdEttI99YYL&*A!L!KR(~5LcVFc)!LzwHWREp*BcgTIjA4sxrkr!7LBgfctzM>YHFaBO^mxTo`1Ly=mDUB4h*Iy6$Z<14U!JShDaGH<#0l~pkc4fr=nK|>M!kTDZc7QY&>Y+vgov)S4qwIQs8XbSj8FIJfgm=A|Atl$^9h^N!)Tj*0m74^X(?;c^d_})j604XmBgPks0a<=U*^}KBZeW)uD=T;+%0ZkmTpC_J&VxBfGt7hex`DcZS|ls06?f3lh3c&lbHGZyZ=!PReQx3d-Jg8>TYY(0QANDkIE3sZ<uqBH@3XrWO9UF25G$R)SLkA_X_z0|Dp?{*v~l*8vX<Zn=&rV70Ppg4ca{Un7;DI-Fu`MTC0z3XhTc-_|@LN#{|hBHW+_w{kxLFXu7=i?npK_Pu$)vICL@dsEr5<?cfcrj4R+yE#>zcun>OjioP{FpXVQRe&iu2?dIldd~42ijC~VXRmj^jvIcjL5_IoBhD_oxU6Ol7zm-DX=Ytfy^yo;i9QK_klP}@$VdE$rkg)9Q}z_8MhHm^3`SqQsH0~<P!ptF9qW6NssYFbksWODMTtQ^^c#*_D#CjdlXMdN@&MWZG^Mpib+<Avl3AL>00-`aDS}QruT+dP_9*T<DHrn<kAfwIy)S<W&qtPl2C{ZLV|ZO~@X1ThvX@MVZ9<IuUjeJ#jJyqE2zxm~wA7}-cgBwtcvFzf4bJdc52|8>sF;45$lx_S_NV~(_1sPf46H%ExzJu&zS}wLr(9id19}6^c+!UGq;~o!(I2rcA0Z-A>(>DB8pDA?1#o}eC{^dlXi^cbvmjW9Kf$;Cb4=sWgBT=kI)RjdGNk!e=g}ajF<su4ZSr5zV_his;X!!v;p7{m@+ORl`gMipn`XC-^fO*xjEZ@OR7+c~CFcbuCh}+~C3F(>Mz4xuUsF6?@6+*n;*RwGRaIEMMgKt8v!vPM`HX9Z(lbb8ThjmAT2FZ31E?5}!tw$6PG}kZELRhVq3Y#{DG5hybO7s9`(LC)u-=z*rDW{7lu0hJ?No_^DZSXd@$*{<jK)fqPTBDRimuCC`+546{3JB_5|{YdBkB&vd@?x@76Y6yu?E6Eu`)jHmoMW~pKP;(qU6hnjyq`s@?|SMACyZ%P6w9J)$e3QEkm>uPv3~yOCE)qT!J_fBQXe#5jjfYf!oe_jy%vNi8)w6eFGBE4EP04SRFou3a50(vlUV5sX`tY>MU-@Fwb*cOe;c%e)IX~03*}6i9mVs$frwnCYuEC0Ffxwbgh_P2vy3Wa9X8{42;4Ur)epLkb8PQ$NUP~W`UAF{D~YODXdQiIHzgzxV&e<c>U%K?@ZXv%K2go>ipTZnQPGk7eE&|<c~3|Tz4jJc9A9<;bnhQ`^_Rv4WFyd7qLrlzsURr&(7lkzOiYLPlA%|@<DeNYbE|c`7>6cmedel^l4c_cyn8B!U_IuAsPOKPyYSoC*dU>>4}3F|0J)*Bwn;3yNPLkwNFKba)W<itOozmPnF1I4Ch7HKz>!auaJTI<+QZW-#JhpKzAmflSdd00{J3kJ-BjE=sod}ym6t_5zG~W#3qV(vd6<yUSBv@DFQ_r$6Du!-K`5pV%1zsy@jAW_A<*mYB1UbWT6@U)rt77q0D@{9*_>OF)}nVue8z|sjbvUxi^`n>^W`G|GJu9yU0M_K9p{`5?t+$AOtOZrz^`)aV{0=En;sJ0i0_Ta%gn5tq+Y@`R;+}3$&J}p|Ml`st={aS`>PDpX-p<WVELIah!I)td|(E1ty?7e=400bp$VI`JU=2kBT=C^rT1&Arc!R1XZ0-Muglu>;Rn)>$)c&b#sUXp?gitS1eXc+!od-<@RI~VxW-$0%a=$W}Ftt$#zCDU8X$GKv&Vn*V>)0&)}`;{$)E`$sbdCsOHxF`uJ#?5@)|tv|hta@`OyD*78$;Jd5473c00TlOL_#8Y-_CtLRYQO3aWYMwwY>gK&@*4Fq_6a>$ZMv)HR_weF^{<spDio2oudVS!3~J#c^!T3`NYu?#yNt5_I2{ElW1JiFCoc|qVbWxY59Nk0fk1-j}AEf<;u_n06R=kzF(+@nA^6Bj|Xd}yf5)TH|<vCtokBr55354NGV6WGf{;NbL7`W2I7jH@71J&T>ON6n9(sRlz&AA|j?3hGPp46S;oJ5UyM%wmpgk3($ou_;FCrKP+*Tdk2*!7uUo0xPB@a%YDHd&Y2rtc}q{!Qe?mk3B!42vNxWCp+8Al;SluBpG5!(e)T;%R1Wse~Aj<>w1ShIROPKX|U^`Ex2j*$+%~!RX3n~r!#d5pLHs~9TD!P6gv|(8}5%!Kz8Jro(H5W+QI{jVv!5~tx|fY%10kWDxYh*sSlvE^8oIO0I(I38}lkhZ4#W?uer)i!BR=AAjd{1;6SCZ0*U4~8Fa}yI+2eJ$_Jz-W`(~=f;JJ^J4Xo*cJ^`t+_CeiK4Z51_Cy>bQ>N$I`D@siQSrf6Go(q^n342QZ>3-G7H>?ZKVrL#HrjrPxksI4YZ`O9D(%cx%n*G!c)>MPJdHm3#Pm~T!&9fx-P(QWMm0wgf&w2MpwC;_E5Lbpw9usVaT}j0FWp#515F4*mPuo5=7jj;1|+yY5iG3I$yCs#Qu+C~po2SUaO$5gm_Y)b#9wZkA!VsQ@>ugEOzKN#VSH85>hS!t!JLxeE&oCHmzJ=~-s>S)--HE6z(x8806EFb$>lcL`;1;yTgp|w1(IgK&1hf5xeMxc=4XTNpF_iS<fFMU%6~|RD=%d(wl$dRZnz2Jo<;P7-IY%k+>%XZyX`eJl4_zC#@b>R{+Ifixym-%okUd8OxrQtgCqH2$Ruc>4VA*X=S6Qk$ved-MrO5BL7T<21HL%^;4#p;89(Nm`5=^K?RbbVpz(&KdE$z%u!4xRl8%D^0e#X|yr|^6w?8Y*Q&UN}UFiGFMf#Bye|Qwb;<{UrdkduP<6xiHa;2=%RX=11K!azHnu4yZDKIAjpKgJZ%Q7{a5~KxFoG9-0nI?J_L?Up+EPiK@9Zb6(vXNFo7!k~1d`8oU4&+G`-r*qd;cl9_!pqJ}qh;`m#N;d4fIDlbs>Qm5xbFjiQ>LK&iWD}OBT!8vXs1KIj`Tkg@2@AXO#+o-%PGXNgue;YQOyoML;;T2D|>E+)EXq2AUe{A7x;|ZToPS;-O98fMeX4AdNzR|^Yo;YR!|zAa`V+G7GESyqX^^KtvoU1&7^}b5FY4Q-Qb8##es*dzYd|qp^YuC72X`Fa2|m$PZdV>Nljm9|CFE`!O)*&0GRlw`W4=&vboR-pY2Sn^rTx!auEN2iHo2OnN#VSPf!Xhtj0ANj{-$)0Am`ojZQKe0@#{iZTKFI-sB*rwJSxJ0|iHa2r7q%P%d-Yo8@R);T<+<#ROgV=C^FeP>QQFa|&A}WSe7Xi?@Rp{RQOEml4!SuP<2Esi|qW(rJ^qK<P+h?tMZvju>&tVyuIcBdD7`%yj~iwE`4!0_U=i+QUIpD4DKb1ab5LL~~5Gx4T63f4(b|1DIrt!2w-TIrcJu1Grpk_f<>7dA_gg=$8{ZUn#r5z}(Nf%vCGUuO)YnF();GYDA;+er1+0-Mt3Gu@c_%Vsh>)Fihc3bUuyvA}MVe>U0{B;haa8;}r1S<hPj<qi7wHtx(8K%4T+%5R!X3c!ZRE)*WL8kw$S_6IxK+%$124N@R;GO<#789(AGZoJ(P{6ZNTF4d$^>X*@WR@k~3)dGKKSVm5WCdb_35qki9=SR;r`Xi-S|{)afxOkIQF{jAxw)EYJAG=Oc4cMDORSgWpK5U}lxB<$c}eJMKEfE0PbSdN6d;SUmgQ?Fv!g2!1h8H9pemXsrJy|2v=;cX8H{%P`rp}rk@8BZb@ie`0x^o(3?zY8Gt$OSpkfy3`iRaG5R5wW^r<K+Vn02S!$qbXsqk7mC7NuIOx=Zks!bg9EJN!G4*qK<13z-U%<K_%*J+{&==%=f!hNDETmM4lDtEJ&(&380|g&9b(T^{dme_KYzqBZh>Gq{gn4KGjcI`!@xk8c10iLGZ{?@F;74`H(j|4zBwXPyUmXenrZ;fEIaE4w11)C2Lvk*D!`*1qD^x3DTDi^T1N5$DYzI{aB~9BecXf0|g^xdSpjV2hs*L+Ve-$k9WeItv)WAcRF(|sV2O{XWK+93TUY+bi&GPJkUUno_}%gt22TTLUA?R+knZQ>sSP?_%sIMQe@m(Z)~Y1$}lYssi?fDINf*xT3!hy0LLl<Q^UrD<v&#W(DgURWCGwXX->Kf5!*Q1bSX@RXXM7B5<|fPy|FFEZAn=PuNw0nGR3(8aO1@(RhY85g=WbgH{CDZVq7Onj6VB9D)!>bwMGlU`3BR?<*oGGlrTIa!^U?1e6R^N<V01`vKMumhr%?%5rI>S<ju6!-dTggTJj#RAeZg#m#N#YNK6o|>xi^S!=lSdm`2+!?36-^)T*oqPb08@C34cFo|eI>6|@y-aA?D`;^f(myBF?{<E6Na1&j-l*q`zc!_7l}W?~c179^ZHB}C1?hJT|+;Rhn-2#u!em+7F?ZB-S~5emDp$~|0`97iHy4DS{m@Wpw1d&waFgiczthZ7wN(A7kFH)f|x@Eeov*Do^E`{Uo@)zxRXaHJ$Ra%siv(%=L}6Ae2g<S57-P3F>DjG&G^2zS8vzPXh>NdZjn+^~$&1-j)j$giI&^ElGumqM5N>ifk)oe%K}8_q8Y88#xGI%Fp+pt7wBK(@0!MGg$!1%cdL&IzrRQL-E_dS9`%QWmUkzJ)_-Hdf0RQjP_4#XH6rl*0E3Ut_1`dT6EM{MCxzE0QIpNMl3NuVDpW_+LRGTE`1M-2(xd<_An^IcPz8ve$|RsljG#{{qG{L;gr}Qx9C|u){1-g6LJb+oi!D&cGon=LI5Ip`V#*%8}z;BDfJ}jo@Zv1QFEGU#t-9ux7THGr|Mc9TP|2x9N`Dy(d)69q78MZk@Apo@)sk%0m5=e;{G-zu{USMpmkpCHe%e@8IE<3sz%{$en!yqL^EfD~xLRWVtRhh>8F!8n}AD@S<_}J_GjUoENoj1vhy@2fjEM;4JnrHwG#tOZlO<F)tM;N+K%(dq*0laB}q%WtSS%IIy(@$_&^Niaj7m&MQE;JAwNQ;U~|)n{t`b6xXkZiYlz%!_jHevCi9`YjX5UDlZ}-kWgCQ=&wm6utdYAZ>MPB;u#Q`_^P6L06ym|*z)llXYR*}yr$i;<`w^?Xc!dSl~38k(JGdT^d*R7qQ8^r(|O;n*7I{MGW}#!tjGo}%$n8fys*^-Cs;-9B=brI-w57gIs=^pikd(?(<cz9Qv#u`deSpvm|xm(S8jQeW=6Ox9|Ks5>D;0ZHADq>961s}>EqEKZ*GD<-V^1oK&|s}m}GN2z*Ylsm1=D>UcNuObcZxBNyFt!zE!#1@R0B4?6<g;_9~8K>UNu%Uzf>|KLO04LQdn;J)iemK?2$84LcB3fw5?*HQ(P_qXs~Pmc*QteiS`BpRPFzIDnVWW-1iZmW3!w`V4=zxZg%1j{Y<!1W=9t*BCZFESK)eWkp3(W2PDdqexDv8$nnBH(jRqFSj{3z$JngEp<Fh^5^R94?nC3buTs(WuOK+O=Y_l9NK#_|K`-MjK5SyoU<I8g4!l=s6K$sBUdGm5YNmp<tPYLfbdGJHP3MSg0{gYuMk6(cB$0%(t*!-;ffGh^#4#}uOHh=@%rSdpr}|b9}~Fk7%ajs*9YtOkz#Mw#1PF}|I=YZgbGe2kIRrvBM<B=<;-}7kWe&(^<4NSBebyfH%dk^k0|T*cyb0U;Ft7w1H=Ufzjh^#qrzG@U4nX__a3=1@R7S|V+v?!iZZ_peG!C5BBaJm5PQg(7vZn`5|gzS_`{d4{p3ux^!!5=B$zzDoUkB&Gx>7Ai8%WPdLNE<)yEShAk>}jx+>k8#h`U#8dV>K{7*QTUB?2AF&!S4d_E$5PqR2BuqGwAE=}d|N@yXp41hD$$d$Z1S69q|IN@?-40<k#Tv3ToSS;^W)VQ0aW|=l&vZ*kEMhWG6v8&$!FP&s!Md2kCgeYi15bmSNBLE$&VJFmQ<wt6P`CO*?EWxRR6tP(|je7nf3T6T+46J$RYNI3Aq)1SyLMJo1i@X+SKeb1tAq4;gf4Kr*Ftw@mIAj=M;>ainJb)J~8J6BAlmgW)CMIg{8-PFG?2Bl3tKiM}Ti>OF`tS)ai9Nq6LW58yrlxOekgn=pRP-U725!_S>+o=4lVRHHs&9+F=~TpIu6j4Iyy}u1@Jermg1!$B`Ank`n+pB6V)P$^$Tor#T!tVH4e^XDc4#6kUHyyK#({RE$9Y*6_rh9LYMf|Knu_VCrbhf0nVd}??-ac6Me+UwdR5M`0&SEh=h-4}S|CwKXs~LS-J4B?HVPqQt|uk~YoRS(+=Q@#MJ$c2Tu$;W&&i@ZQh-=#sNey0s<<>6V?%S=q#?z%_K@s39E@~ao--8%AL|U}3TVzL%wXT5L3d+1e{MK9kRr3Udk;#ESs(oDXpe;HTgoO8NgKWuPP5iWiO%Mi>#Vzbf3sTAjZjr9oJ-mtK@z1T_yn`HJ+{%exKZP>LvU{OaynQv<S|?7aykloE%cl<w?^<ZnOwg(+6-%uU^T_9MQHvoX{-Uba3BYleruD<UH1_%&QkaOa}sdpr4Yj@eDN#I48sCjB3ZAfuPjE}+CNx-TU2oRU=u-S>L%!ZiX-nS`)qwB&l7KFxm8hBFM#51Vhu|XU%)AM=jv!<rVoFOrva<AwV6>iGCp^$9doo0K?)K_PT$vXNJ!+RH2&%Zgdk_cY-f@s;}pU`+zh|IIWk^FaX~P9@-=e$I^tfu{Tq3VFGgpmkEmGcx)&D<r=i{!a*~8)i>zM0q~_;+0_MKh_CYb^;%#jbpuZBa98l23f0-Z$<S%afJBZYWCxc}<qoJEz$Crm+Z;AjN9>If%7JmlV-r`jYPXXx%2P%v)A6i(h=Kmlk(_;Q9dYh1BQdinNw-d=GN;R_$j@|J%Ig<ntba<8gP=t0>@x1(6Z*s)3ACU9L_|s6sXFq-|Mqs;dF!C!enZS|EmJjPrC!hQ}9zRM+%+=9%;`zb)Rw?43o*f!`FEslK-fAPz>P}JA0z=G5!CGflts^-V8k2Y{fxVF7Y|S%AKYK%d^KwkZT;7U`6n_>FewaPT#cBV|dRxJU{;@~ZK@t~V{9F%c^vYO+tD;>|5D1-dKWS4&mh$leJN&&$@b&Zjqzj&0^bWunOo0)h=L`JN0wn>BQ>WTIm6Gd!1M;CyF|K-`=~9wGx9p`u$>mOpET+HCkud;Xc`ktEQdd0-`@=Gz5of{}yjryQ3z+0vt$g`DY}V;<m#IJQsFr3R_^8#6QW#*5^Bn>QWR+mhwL2zL%<(}E6&yz#r$8Yva><8QQjXv)mHJIqI=O}?#{}81VtW_FYXnk>NP(}*#DvZ)A%{&hg1Ca_^7ptuA{{DM>i{T8Hv!D2^7lB61%&z3ib<eHRj7hsnuNB&(gg0w#RF*$q$(GVntzT-4_cUEpp~xTw5byTaEwIihywtPUOo^AlZBbd4rzOHNg5<p1Or9p7SUb6h;3XM&HSA?RAr<IMcP7eFFt_r_5+RDT|Lugf@eR9tmgP~_dA2haSyjM(J#*LRr3eLX@hw7-tyQlwQ#P)EmY*n{anG+;0v`{BLq1cVR)5O$rzlziDsmfsQFp$$?z1-8{B?Q3&G0E<l%oQf8y$<g^itI?{AD4>?Iq0Is8Y*$$0_zfIFc9=MX^w|Lw4}5V8RMfnm9c3R$%nm;cIPYsypkNw%_nggy&_c8)`j62XC%YWUP|PmRV)3IoF#AuRo4{+mg8JomeoavPd-yOvEfzCeaCChL5wJo6gBT-FF|ehn%{0)aH&oqQDq&|yT1&0-bDXJiZiJhue`ULsw3^1^3f9>cbNd<=xtsue9jpXSV(89^Qs{Sn|PWC*S|Gm>iG%;2tZD58V{U(J8W0A7m>?r$APn{wt8lbjJV5S!|fMdRFv8@af$#-_D4cX*ZdM5jEdAMP?wp?CAZokC#?=tP~(NbK-ro3Qtmy|AM=p(ZSklRbcf3S*EV@zL5#SGaIe1ez6NDNCo0558}=Jk$%4GgunV7IFRifWr0($}#))Hr1y*V3$mp%aaeZk?1ekXJGF3S&}M}i`cZW<>5xpLSapMcu}-aObd&m+@h?@D_@~)=<>wBCmE|Rjly6DqgGY^L@B$2r|7#*4b~pCk|(;NvV!-V?yKAC7{0WFotKb*)qP#4VE%e8)oi-aP5(yuL#3Hb@}7%Ue0T=av;v}#F$qpr+>HVF1IUGq1JQcgkfM42`q<Ew{&$HiRD2ac*J5fb!CM1SEJZo$WRbKT{w3{(<j+NZ@nW|(B-Yk^R~{r`nh-)V;KF&>To;-VAOf(Ekjv@?4;Y_+_rEl9FE7ZzjLA%lop5AFI7~1jk%~(KhD<;<Va%#z*!8P<`hu%q3H}DSoVU#Q0!&E&P=-Zp7^U8E{ztXzl3TacrP-)m*#t#`XIOh9xKImjdpD3|AUQ^Iqz*P4$iD;(*IKGDK}lAJLoEPJIPZi#2IWP%(oS>8Jq;G=AFyzXYH@oM1keQbqrxRMR3RHGN(_2uwWSkFIix2G^F*x~OMYN5KYVSvneS$y@nXNw?CPxO4>DgH3!_86)!WUrwZtQ@r~jrUY343_#3-<21_eG_1cbM@N!}Lj2H3k|;#?Osw=A$<Y!~H=1~D0{Org{Z`JB-o{{|YivsTw|r~2>aCU0_k<+9L)wzVWTDD=v#^@*R|JRE+9afRKHK_CV-<*o=B{9umrgZpq05JiUe0(RrMQA;}l*#?1Srkt>D=SgHMy?2y5`C44T;CrkV!uC6xGU`a<NE>%%;_(3-PWL0S8H1%MDa52m+jwd9hhPrDR%wVL4CTNeS*19En11?I8(AEy<d=_*`=QMULEPj@Z@w)JaPA#6%ZVSw$fG9O0zgNu**^|hg39ygmO?|j^j_WN9YiEV#73}b{WJv3+86SYa0S+L%dIIt<004~V-mL}KBQeDe$C5`_d$mp6POSH#M`3;nosg3-aXF8hY{jHr|Kd?y3~fDyKNi%jpFJghSmXbNq(mVZ@>s!m#GMGj%G%m;0z|+s@`d5K&(%M-Zd@r%WEfi7E~iYi(x4%=tt7Fep(DiB)%OeOz4L$_%|i$mxw%WhGxb=&{9F$kg^jegoXR&L+*(!5D#1~iK07_)&O!y_9svn4EVFSybvpVmDS<D(x<k664*2PQECT64B>oE)2R&vC4#e}w1yNmG|0=sp}Bbcc8zOg>Rbo6e%|OSBl=D~N#}=1m208d-!JO*TAh%~RW%N*AC0%Tb0b|P5+^tNPJ^K7Gfj?*S2<z)9~g#nZoCH1HZ*vNYgVN}uL0F-f1!lYFj(MdP%(f%lzqpzAqidLGpF}#&WV1*l;6~?3Sltd&A&O~Ev8lzfSIBozd}@1DQDcM3C;GlG0}NSq8&8G127h1`6;?N!i)*e1X1c@dF0x2J8}K!Hk)<@-P#xscRaSYU7n+6)W5afH~BJ*E_8UAA^y*Vf~~whkY#<`-|1B+fX6K~0o-$)=y9;aeS!41?E9VN48&U`g;zw(19<p8fTw*OTFQpdya_moodtu_032HEEnOnLH7(QlzanNBaI5chW>%|{+60BX>E^l_k@jNZVBYBCFo?FZeVQ+Xm&P59aYt!B*p0Ym<w0HT6`pxXc>p5o6ezm0wNqe6t@QN=*ucd4ofGSETL3*N5jrpv$ywTjWvj)-=oV1pmyw+8X`7aG`(Mk`@Kr0UlMsO5v$)YO&Z8S?2jRF&va80zjc0Rr^xeJ(O}-}=HdS8DVCuWa-}U^8r?-2pBE)zAf@X$r=F>&{kw<Px^E4<~xy=GbsjQC|_{|M~OKnPzqO~sKku`$d9QP6~;}>PO6EN0ruc0<i$Xi8>wcjuzFa*ucL}yqMc~!!T3U*gQm4r~1@?{@oL*ohJARr_M4ZzO10IIH;aXJO`!nFl1f|I~txW!PRHykZ&&&bJ31|IIrJJAgQ#MlZ}JNXYSSt(c(S_q1lF}$YkX$m;?@vvW+y}Xdq$Bo!Qr}m2R{u*aHCKc)!UL2ZyhH7_0^Esi!c8lIt4%N1;xW$Brjk?LUf3c0w!}yIth*WxsF{|{tI#E+Lg69JK^*VdgiH5pRH5r`=u-wY0nhRB-CEG5AGNE)Snjr6Aa83eF{DOasl%C@+u7Nn@G@#u;&D)JBd1)nZS<>+z*yrUuCduFl$+zac6ocM|2M0d4g+!kX>4H)PK~biPp$uiPL91?6yy=a>o~tyN^=jtds|UFM5SD%b^Feag>wdIggWJiFB2bzM!G?7Cmg09v%FfKL0$%&5Yw5BeCdAXAyio_xX|O#!!*TJZ++vNPbQ!T`)B6BDUuzK{A9pUNZ)yWyRn*Re<Cs;0MrW*1q-KR#+6_6;AN(KXlOjn!JdBa$S34zvrjDzoTM;t4+GLwdm{+GU6ZUcmwpz67)nd8DSIdtZC>`2t2ZT1np0r<^S}~Gd$}#~-)UZGrR@WcgW+s*nXrzOaI0V-QA6*B<!&?+hd7CLMW6|`@Dt|3HN+;AvTq}ohY{XMumM}2?*Et~BV#=XyXO7tN^Dq{e^!NBxwDiR1t9y*RU`df(!nf@`6Mb4$kzx=TN7GeY6-qN?a#f~nRQRfDOl2&(DnB8x<NZCb1LA?Zs>FTM@1OXXF&jH(fu)M@8|hZnpkH>Jsj11RepR~stD-O*1u5201M8|j-*Pt0?2eX4XZ+6K;Se=qyCqA7I=xz98cYF{NC0LTOCx|!2Qx5(4mlzHvmJT9HB#{p$_GlhQ%Wf%ZQ9z{e*$xQ1Umpg073x&n4j;ZF)nMar<JSLt~CEjhlK5Qzx4Xf^xthi_u3ebR<|IfFRF8AjjpQh8>4&D6*v0R_rBbfe*^E=;DD}$JhgKj>AAtk$qf^5mNr|UtQvx~1ei&6z`Fy_9W-l${V=VmJI1sYMpz*#5A<mJHty8d>&1^z`vXrXL_)7)&PfHM(6oi)Pl#zc{WlSt>33dC)aRsiyQ!e;G{VC7cOk`W<Nyv(YF2~U%MSh68=k>4H(meQuKSJPO6kTZ*#)7&_X&NuCc3!G1fkSjU#e%-oO_YuOeXj*f*VX*>y0O|M`0h4tB80d3Ct3C5%(a}b6^haIoiYN@iP^31A|PglGT#Z0b(EshLK3kq9n<bL1xegLmNT5a!i<-4hsPjflI)fM}7+ahVH2+ZP-9MV&%50nsmQA>RFj57wn^3Qb4YQ<`w~2&<*)^gZG}57MzN?J&Kj-O@Z;Q-cL+KtqFoiG7{TLRpQjQy~r<bvpN1LFkr%$e-1T<Qjg9`r%J9f#FSo$LnYhd0;w3j<L!6c%*7tte3~kI`@VWDr?+!r#-8(TFe)iYCH(0oJ%}TXeTt|TBW(2oj>z$-m??;5#W&JQO(<OUASD%*nDLFh)Ub@%>5*KSfi|<m*y}|42$aEe1ucnElt7&&DRNd8gi3W~lE3Pw#;rW=0<}$@-|(l=F0Nmt(ilqksrw5Jm?dRF<UZUs^x`XL`CCJvl~e3QPVpS4k$n}b5$<jJkHz3>X#}p;ogwQ!c`Lw4fO=DiS3CEh&ru3^lhvt(A98s1JujydxcD8!DfgkeIM|?{8gY6$f!j||i{%QLOsTfP5GetmY_bpUm@2Q}z#96DUbC1JX)cD_Kb23{*tUXAapl`gQ9Sa)y5Nq(AegiWC{>P;R9fWn1k4)1u;=HQBWvTBOP<{p0SpJW=>}~a#U=x}D1R5d3-J22n*zv^GAZGzp?$+!=+~*7ZrREQN&ePt?;>DW@vlUuB>UTQ0|f<1m+~?BAxr@ToqwofcQVp<5(5?dkY^^%FPk$j5M_<1D<gl0uMafZZ~EL<Jj%&uUGhFiwm0_oH6@z{0fZN*Shi$IC9y@am&s7Nk_^NVk%IPNf{^u2)Z^#-uP0Jl*>Mowa{Wl^1#dZTGT(*`py*<tQLa8_6Dlv5g%Gfk5ZdF_tt5+iS!E4BD9hU0l#)2>u?L0WA-a8xa_T*~P6g2jQDUb-0brnjW{OSn$T0;)6o*!L`+Q;F)*1lAU?%~OJ}0}4|0kr)jelJO{w#wv8&1IPqHa-SPnur2%2=o8@-e0Apub3_YwIHgWsmn;kiZ|%RO_+KZnWT-@dYBV-2Qn)?E&lCq9v^$-pUly9R3)*TH7u9rC=UTINk}%_UBF8uN0+GYAnNS>Y_N7_>UX#2FV762+QKQ(GZx(Z8*9h$gDbm6Q`q?zyo`Dl|8Wr4ey#X*m)Z)TpjXn)8R<#M4Z*3JrTiClEarzH8BQM)CFkibtz;I9}P82>(;aTdV@~#Zt1(T6y%a}@KP*l1F5(qb1mzVZe3`~q(=<V2alNco)$0wwq(^fSUUsts&=qw3Of0qdH`?(IwC&P)sDIEwa!vhlt&ZJ7GJk0mUk6gR`+npcGgsf9V$F^fX3k3OK*xQ!VenuF_oQwpqc!#D770p{ZiWFJXFMgpQN1PRZxCFGOo_Tn{qL6c2{3aHj3h3!z2>>VjT6SKr+obMLH#L(cLbB{|urOTX;Rfq!_NfrtQ;nz_|{&15BOGTVvN2mgbJ2ppF_>Iz4e)nBM49A<Ij!Tf~-8kXI6P>};BG7GXA>!8G7Rf11r6U&FMB&TSW1!huf*Ae>u>*JIt4rjp3h7y4B&m`IpH8-^;lcJO}cr_Bk{0N(SFSe`%ps!4(#AK2j;m3-@-4qzfdL45nLv8=409Ex!fG$j0|_SlY=`X)h;tOrIc*X7#y5XrJ59Mx6hO-IEcRPC9g(kOA|`ChhSpm*xu#e}<<k)3QaW*n%gkId!bImP#Vq>X&8A=nl1=LX|w&G8*tU-p(jYP@q%PgRZeZ8~#LQL%2@QPTyBK4~^j(2&ZD(4}}!L%!^@O}t&;;82nN%xj4Fd725bIo*f`bnZM*b$1WXX&k4n4}c=|%O~vUei@^-g8E1;5Ga{hQ>;r%C|o6lfGugt(uphoua5ypb10|Iz646kA<;GCY#IQ9;<{>aHw8AbC2H?8J#SMF;hxdhFgl7RHUAjGX&Jln1PlU2r@bm?tTdLB`+Nvz9|K^m{=(ZZ=fFj}9I#uA(PH~Kr<3z^9tm(B?31%O?KZTZ;0mr$>}+A1q}<nHFA&MjZPMROh1XQS@=*_nraxV-gvW~3Vme5iL!x^bk_wCCxe^4V9bEvQB^r=T6MixB+QDi)#XeUO&Y?h*%PwUDlgM|Ga8`q3u2VQRsuutS`hK_z@m=I4?f3WNHI|n=DD}1uL?4gYVx7Zc0gaWkISJ1#KlFpHGAx-t)q`nBXSL!+iqGsiquw*+UxdT^?cB6&yAaV!VgG`+ZckKT%-YxYSHQh&BlOhoY;JVt{i2?fYmB);NR-+^??t@~rH*RDVgj9jHw-ILDieEZj%7XrEJM7ZbeB57fP;Dj7LMP7KI4ZupvdzfUHoEsoij8%Ll7D(PP$`OGds5uFQop;=s7L~Bil9k2os<#z<k@zIvBKcFE@MIm{}%?SIyHpsug}#`(ufx)%uBZiju+F?iA2^vZ`}~fe)q6r^j}4ZsMUbpA<O3#8|MwJD~B?*;%SH2#7!DvlzLZ;pB^6LS}3E&1!Z^L$KISUU3b<axIy88_6G?)#Rg(0bzL%Hw<dl0ThIqYp`*w9G_N!4Bm@ET}DRxnn<L`$xt!nzbn_O;Qqm>=fHUgI9DKdq3<kyPzoZn!LxHVXdV~G&7DueR4U+dgWJy)I~28IK7i(`naLz1DV!(-+~)%N4IwQ%Ad5I10GN_;ktpa80Q0#v_8Ndbrdh>c++?WSxBF#nmlL#X@7?R_7sw=2N-0HZxg(!fphyq^1^@%h0=@#h0?VUmJeHG~DS&?y^jkp*dN)b0j&P54F4NTuWACK;%gQM2Y5B(+uCoH=qD#`JI~rKo(o3t$ht3O>sD}-O0Xs0T!Ev!HIB#<sS7X-vJd*k1_0R03J9EPj4z*e8W6Qq`88hti7lxN(F@XYdt7Mc`o~h~v(ag%_DMj(Pz%&$vx$s!%0kbF==Yb21L-9Zg1}`AbR*(5;5=ZH~lWo+|y+$X`O}A}ZHlX=<Wg5Vy0i`r<?PvzSIn8_yP2Mx@<2Kg#LvH6lbAY*eopf{04KGJ*rY}STwclI=wZ7$2Z7LZjvm%sgl(wp5wDHD)FQpziJOwc@Trn{C72Q$Pw?pZ;&^o$z87nV42@~BKK3<*tnb+K|iAutRd#Q3cmvV$W+gqt8?wM3;V}Z!Hz^V>7F6>;EabQD~-MwXt%}(O3WI##7NE|1f{D2f26~~Jk^!3R}Y!o8dEGQPN5E<HTHEUvjh8kFv3&@|TkG0kHQFW;KUafv=NS*ZVDiEt>A}kOb4MyJP&1eO)f)*AQ)(ja`s)rQOstbP4e34g+K{bAro-?!HzZSIZ!#`<^sjb~YM7gqJ*|?3o|3BQAsg09eH^!VIr!u~6=uLXEZgOpO*Fi}X?5e)~xS6Vs3IovuP0m{sMV#tsEaYaReP;$^17CxUz_78JuBNZqWn;&_-&Fhic{x9-+W$Px(GJJ+o_^Nq?r`vx_IZdsLVZBE(9yf>j))5p4!Hpah@~Mz<spe_xe=*e0|DdONU%kcq8`-%P6zGBTJk>AJ<B8=Y5)+q&_4iH&gxRBb;(eQf+))6f|Lw(k&)phb8#paR0o%gCX<2LaKKy}4pbdXyO-BgHkW<)vb@Y87nT=|2PLCHzLd&L?Z9BhaWa=yypz61{Fcl)1z`IZ@kSrxSMwlr-|uRg<qA>$kGV!7B@uM)Wo_>DQI=Gj^=;5&J?8yLj<3(Vcl_60^S81mw_KOc^EfmT5KyL1*7eZ`+q{VYsVrr$_?5OTnQ`l9v)QaVX1@*t>cJZz@AY;!j~X`Zo*cijZnjg$wqdHo+2D!Fi^-ZbVESm80S2hyjUjH+nV<)4H@EY+b&~JXo{c(|3eow`u0H9;?4oZ?x4Ri7W50|5A&QVFp_=K^wItL>g{`0ySfLIooCxb22{utdfeDOh33wz(f_o-ys#CgtPFc$7U7EP`u;(T>DgA+@2p;WAQnF^I6Mv+xZloVUx{uS96jEO2=NUh^;VVOuiyY)W-h1rLKR8Z4*<hIFC0U(WI;M~^?TE;T>d>vq&n&(Cc^tz<X3e_h;BfKTtVxy}kGVn|CyF2eBEcn4NKg)4Z#WQ#INVSTRnx$bNH#n~U~JGpjf_L#P(XR$I2}+#eR@KgIufW)IVCb;B{vX`3)E<+;b=gpG!#~)fndZ&lUb_4WMn9%5C%X*JU31wr{Y7zod_cptmxcn<kbwA9~>rqWG=bbgTf0z2hq7e5_{LF?Okmyz0_vr)}Uwa^_wc4Gnd<)GA`?`{<C#R0ON$9OMlV-YTWUwga_#^wJVk@W7d#nnds6p>|_GEU4Ms-3?3?p&AEr+e8(aW%D!5|m3);m2s3I!__wiyDA)g!h#`vQddwfBzP#zJx$!bEdng_At4gjxQ$zXz!dEvdrm=ZFJ0ZzRs$5j#gQ&)yJG47?5i84yVO670D53Xz*70ql+gqGHRm(av!oh)qY7Pu#jwJ_1=G3J2so5YKsWMr6u%_ly<|1sTe?V2y9OwW^jyCFK&zWiuzPWvfYkJGqn5w{?0zijoXFECu`Ayf@vUj~4uQ79Qc&3KBc3*U`fZNO-Ys$=l1x|Ny6BYp)5TMA$a%rj^vx&^UHmq!UD(IDueAs-5DC3@ZmRE-yGiPwdj_c-Uf2MYs1cu!^2Xti)K|LyitX&=u<x6?<9!V30unkwxU8b}_`s(V|RofwqGv7=fA8tl68McSGPuHxr2DQ;l9jK4QU5U}eboxew5NMa(2He2v$yk|oC<!vF@_y@dcu*S8e;5idR1yis64@Y83Zu{e5~+{v<IsS7tlicsFteFwGuzcFFe2JG4JELxld8-9%-*+4$I`ApoHGjp9)}>0T>EKio$mGSPOGWS&D~Ez%$)qI`b;K}L%-9vUN_MRiduRkchmHy{pE$+<LcgavJ!XeKL4QR(EsG2Uw4;MEAD&e12l2a>sZ{SAQB81Fkny~G$2c5LSe!L3KJSl2>GCUqQI|%BH}?~t!1I1Fad%TCTt{t&OkC?ff|d&QI-gdMXgH%2#d*LaUr6y0v5-jB$f*nM|Ch@fCflX0e!Y>b(c-qHysMeqHP3*DH4ek@X0wfKc4<PmGR^2>105pdgjCDzAQAk95ilOa6BTCC^Dh-Nx7+wPTsAZzrNvCmF*@!PJbVba;3+V|FT!BY@#1q6;xZ5t;(}X<yo$)O}ubBd*H(?MVDSRHKL$q<~-?%v)4M|tShKvyuq2^&~O}OHmPm8RF~L2pIv<)#&2ojkGtwlA3;7r&^Q0n`?N{jHhxGCfBc81FA*L@#BQ~?z59;R?4*fHw7^i^sQN|%Vo|k$V}UVEKiO`;>3YArCy+AMnm@VJlC4^0)ym@@*O<-L7P-kpGo|Q3FTWXCJw)AwCb8KW-sg^S%WeE{`8znCel&{sS#I+ta;$t>(x<MS$rx$~?<!yYeaJnl4}Y$$Lrzo8hcTKtH8WlV%PmLm&fdv4`WW-G-VEjPTlTi;@@sxJ5(Yr2Jb)YkDBx^tTwuXR5<!Rs1uTigaUM_#Ap~gkz~MNkAS!sl1Q7?q#d^@-fye|ENZ@p6WT+3Pq7-;IHgKql<0uY@0VJpoM*?!;a9rR9iDH$Gj|`d)0TmJ?K&`DqQ2+u22w*`mAsrBavQ>VjhrV<DMUpg$_<7HdHr6Il)%lU!KZS71urJIW8?#kabxn4@&tG%N9|x&Z&ZfQ2^|#lZCEJHt(-}AEllET6nawDjsjM2&&qn(hGqV)6*N_UiI@J}jYj*M!wYJ^Px-FZG8aIQ#H`Ov^ql889K$QB}z}?GM18Q(s2Zjm&D4=0e^&#DqQ91JA<AZa-aiDD84KCyE*8JUu1^8DIks!Va@_UatDJNG?ceO?J?#js)i)1tQM&g+>e9!t@*MD>2S>ni9!(0K8OVJlMtr;>4#zO{)2rHN)ff->|NHq7!B)O<tk{;<<ZK=u-!=1XxC2i2hv)^9y6RZ$0O@GVTna!@PTg>zua{b9QUb?K5lux62d{tRHwyBM4^^FY0X*8m!sAbslq2_Q)Qj4(q>mxl0iZ=2oS_pb(I=X2T8f{tv&Fa-CEY+r2nwh|A2|z?#CMGT?DPW_3nShgOWiqNMvy)13!(1ZgJ|KP~il*W$wQ-`SAuGFQXLshUkCW5$ajWj#v%79Rscal)lj=g#5E5n<?uSdxW88twSeIjwnOPW$May_ZPXtBl*jq6}C06E~H+2Y9&42csbFJyp-P<YC#?5oiTz4<O-^{tCdb^5rW~gKD&YHc)ay1`haBxf^E44L<$_7KxpZH{YmrXgD8&_OyTyd_pbH_F!wM6HXHuuo0;-czf@2XSP@2a<E|I+E`Z1geiMtmE~ZnkdvWh*lss@7jr=g*>D=CXO^Wsjj^^_tm!=VP~t8*u`lKdj`H%ydNqf(`>w02C09Pvqf%Kp;tSl4<;P<sOIk^F2gU;r(KJ0(i8)w_KOz70LJeIs5x15|Kgl&JvZa^washK+Tme^nlVsW^~&WN}y)I9tG8`E3Ej7GVg?zS$g#qngQIp^+|;EBhaphR4a?f2-E<KJ2ipj?Fo5)$=hD=ld^}nbt=*1*|gV)P=@rsDUTaf)kkNWB?(Nt_42Bq5r*thQH%FgB4WY-g_T%9tpudeZ9kMX>=pdKG<fnl@B%g6(CY>aF@4pP-09-eK~79{a80u#NW;?)AWac>$frDC4%Byniby4h;t@m@Rl+A8OFp4n#U{c>Oh!FJLsReuA38{Gei8}a7#mBs-RQ#yb1rLsO{=@GMoZMLr*iINX_PZ|eP3}HrF|t}Xw(X*=WH9~-Ky3-ZfEQ_R?o%Ta73~l76iByyt-%Zhgv@kr7cNps0WWqRf7~_De^9zkX;1(=Ng}#_ONG7nw&MXiqx|Y9M0GtfjHnuN=Ecq&;<_k<(O}dt&3YAC`!$<E)B%x#WYyGaHX_@kWu+44BQ7)&{0Hv>;B<-{Og(TEDgEDNWnNH-d=R`#kudxBnUG-{~Iv~W}tCcEdhwb?hzPZ4FZwRv`eHFSwNis?G%toq`)i8IUX;J+7J}*nabE8pWEsL+kPTAj8-W`BEes|j-oK(j@2?^Jlnu=kIjfL-C)_qqjQzYpL{7K3#ZVCt)uSu_MkXJ0b~m*Hf2j?W%*RDOQ8GkWk({?JpX#U1(fO>oZsYr>dSk>HBLoPH-TW4C81V$++`3H#~n6_1gy#tfa4wn=h*WMTmXdgK8M{C2ItDditGUv4b>Cq;utMjkD+lh{9L)FscdsoY<O+*ON!W3h-P6(6K6FuVAkQ#d!gdP8^Z`xV)%{IkhMTX*bU!`y4)UVh}XZ%QClg_ML)N=KO<V2#Y!+@Habb1i{)n8O?AgcPR@mS2-)7el-+ugH%sYmoHuZ&KimXu{~d4j^N&DrA7xt#M0+o@_DWq;>O8%);JqgrW$DN%yV?Ao+k^tt<gB+}Pv7)D;T%1qUpZ00BwJIF`HZrHWwpOfKdibZdbh`%Kx7!AW2chb3NV^>hZZ0n-((>Vta}rAImi2G{mPuUJGvV(hn_OD0vFwOgSKwXZ>8#Ki#dAY5K5g1j9<}bcD}@10;xSPXh-0tUaY*DKby0=nGjb}Mrhrtj!9W}S|yJsJP*g52I{a-RB2h?SCN2L6j)^ja<@9bKg}Fc@G0uH-cA%&5?S0l1!<D?`~@o%93^aCG_O?_m<tSg5kQTWWrWMbk3)LB!Kqf=PZU=pt)U~TVoQu#AX=2{=RH_7Aj=@W!v!bJw1cwBc-k1AifyUFd)^H}5xc7Uz43s8so%{V`)gwW3+q3|wtYee^@4ZGVEgD&@WL3ui%HN92?5LLNFrNU0Wz~Y9Iq(T^3J;8oD$E(V$hl#%ht}+FhGcdCl~Hl2;l&IjSdkE(j(?_TT(+PeS**d;~5VL6rc(k(Puuj^j&seKjvHG-0n1IGYcb%5(xcg?($CPYq+twMnb|Z))cS_B(*58`W<=JVm91v_Xc+2$7Yc-!p9X#gAs9OAY{z`10gpj`u={iqEhd3*`C@zxZ)f<*7Zhrh!~8zb^lDJ3^@l3i_XT{Coh6ii!g!MihH}&P;5}u_q}8vUN6UR6G$8;<8qTL|8)D5z`dL@3k#`$!ocfE*yJU<<#Px!x$pT7TTzgEFkt7CH%sn%s@MvI-6`!e0J$12mP6u9@<6tT$s#TLFn`PXqLNZk=Dv09xr^7=oqJpSwBb=EzTZWu(CCo|_IQZz9Ke_%BbO%<XbRD#yA^DX_ax360%ybq!X~A-#Tgb`MQ`ikh@Rn}xzRss%yE#U)@^HMfaHIN!PoW8>!4qQu+T!gX9cf8Th*nnneVg6neixg{t|QQmNmXkz*iPugr-vPlqJn{$y?s~8>!#*0yAhF6wD?#F(I&{VVf&u;_!_0GF+Dlk{C-K_IdJH1f?F1ii!tOWUWZ$M4O+(%`!@w5)P9qgpel_4G{Y0_xmW^gX2)%uTj_=)REca$v&&ptd}=S&*57a=L1IOD%U&=I@YxmD@D)tjX8qUVGp8umJ>3$izr-{@1E!Ez=)oAEI}Y>FM{M{wJ_uAQ_h)#Hu;>cJ3N`9)nv*M>i#iIrA**c19J@M@<&aCKnH~q5}>bN<48`RFG1%EIxll?*HO+)9u6pa5q3xV%Ee=t7%sGXqcgi7RmDTaHt<&2U4@(Di?2|5PJA^?r}b1E%P&{Kt9$1ghFTpyfSL-2q|SowD7c*k+S^KV_;nb8<qfM}9hp@uyOl7v5Zcpas;)uS5yR#OTF|EzMV+qg9kk%UT5==Ea5%p}3vO8r=35jII-mtj%CsP~h8CQrQM604GMk&>nUMQunk?F(hgOP_^>Lbcb^Ml|rY~``_6$qs%`7E_dr32#L@B@Fj`I?IHo|>2D>M#r@G##xyGHgwT_Y=hi;uEnse=dtz4`;kLrIVT_#)q~64^7#;IsIQGE$}rdT^~}u;)pIs)7#rnFSa9tU~APRDU?;HreaWigo+quyGIk(jAF{VXey(VoC>6rl-AkLXmXXTwoP9?_rEqklh*K;~h8@fZFO29V7^#Z2z60zkHs6G)Pk4)snzY8vdR|V0Vab$kRBC!l2+wXCEGf9}v*D2*jpqT3-3D1GsCC*qV#BeWI84kN~ltBeS*HxA<KLTtR4uV-av6(}5L<!hrFP>;TjRt8`&yL%_NhB3=Ns7NitD1ssxcOl{R5$gLwUQNr{u=U|p(Pm>a_ADUJSB39CT2;zgd!W$1<y9vf*Gd<k~O9O`#ssS)LaHR=-mm1GlgNw2~UkVCX-@RFf{qPmjEgB5$0Tc=GBy&&3_gaZtR^8SH=3mYwug*_bOe5IrM={}P5Xc#Yg`3>m`*k2fj4`>}COoAY?GR>-jIik3Ir)tv0TB|5nFLGF5BWwMQq9S^N#|4~W5dXkk%Ela3c*Wt8fQe%+8Mq8$3OY|Ng|4Q99M%?VTgB*x|{m3OlU>VO)P>`quUM;S$@z|dw5m=)x(c!M9E!tqGHV08Q#>d483Vx#H@uBr4fJl@qdUZz_Ab{3@baR8ULtl7a=FOb|UG)#`V-f$_^r5)07VijDi;va^S*^7;>O%<%}yPM0rYQjyl}=1Bs-O=bem&%FnD`S}U3x7ntf{t){Z0_lfHt#><bP2854=B78v6Py&dW@_z>v_Vjc4@J~T}qK1OH&Lp1z3oa{DOm;IAP;PRSlAe*(-b5JF>rA63yqx_Ds_?S0LRGD*1h2iKsem&~##nMc=fhGE-n&HP!daP_F@lHRoeNeZup(U@){N>mMY1kdtd*3M_ob6IECZqqmR>h_9-UM?ML-Py@?8D6TCd_p4iY3xk(4Ew-y6_sDvGHU{vFy(BHavH5OwMMAvH1h6J#0iPs?!=FV^zs=_=8}b{o7c>}0f`tPiM-*7*4@2!bOJ`kxbEtHX_xBsrq(6%5f5_~3=~3@t^|`aP54P3c)T7c~rjeZo18y&ujH6<JXgZV~qg10-jxzzwmh)`B~K%cr0U18|+#L{R-&oz-$lSFsX*8g5NPAJDm!y8E7ttgI3UwI9$89{;r?B}8!NS4$pH=N)e=AaMJB23q!C?ggQDt86~dr9&e~^jy!tNppeUGKG~R!V%7Z06vpd4%hbkXL*TDK`hv|{P+4Pqe3sLyzK$O*b(Ac8a<a<n2fy1mr3v+(vBDUjIReLVPy+V&h89QHbpm`kcUWR3PUTDj4>u9HL%B0mN3{Nv8Z-{5xGnT7tRH1X;xcq%^>_Clkq?YZI!W%HoUx!S5hZjb5EkkFyXo&(IqE%h%P{f##wy?G~XygHj`d^3=HEk(58NI=0nD*U|^%9D@qMe(R_*Z3Kqo^_Ohv3z@_}JgM!OSdQ4s%E|Uo~dW7G2&mJG9Q(VN7HuoNj;tqDU15GV77;&(%#u8bNe8Y!(ULkQ{uMGA}b|E}N+g^4K6^M$;QawUV4J*`9$0!^Bm=*K(74x<FAR_+?$zV`9B<AqPqXT-4oFLqDKlrME8JNwT%b4ZDsFLpiJE-QDahpwDjQ<zM-J_@?W&$m-{xd4W{yaj6254>iF90ma_oWvWAjTf<dWw8f`DZ*A+ZK;tiJkv;)i=khl06v*x(P-O6Pz9wd?0^N*Et&3{q6o-!vrcSdJ#XTFm&4btIoKZg<*n=!;I1v#+1Vb(<}XyV9R5|L>j*t4n|5ghI8^3$`7tsGh9Iz*q^M)g%My2WL%np!&dtEN<zc(YqiG&HiTWTjL`tKl|lsTFgS`HSy0f_kBJ?#z-KxGh142&X>^>J(A_MW0^NR**`gIG*c?6^Vq}H@$Z&!R?s4+0!nUTSr>~;^9%>HtL%WyQjLP1EQ~GWOZIbXFK_nB#5b$!*OidC1B07mSLEgPU0^Lo^!tpc7FI|!^Gt1~R@oGM8zKy_wxuLwK_TqC=u;??4^CaWDAEf9pMpR{dp0dsH#<BL{CqG3nHI~bC4id!&K1$VJ!`Lwv?ne0z99E>uxP{;LTTtT_!qqxY+WPT2#CRL&3Ribh)y2-rMe{%&BPu;VV3YED#6QjhM>tf@2TX5!P9ItpsmB{^aP;|y05K!4)0yyyK3|dG@5i$aZ>B>NPh6Ehn*rlT+8Sp~jvz#g%td)FTN~CNB2LfiCjJrO`DWpa509M=_tQ>nAp+=x7Tzk<AuyG{slf<=Km0fRAiW?L+5zP>o;=CiC;g}Y&-RC_s6mxN>GCfdpd#s6%u66nmefrm2<s7uGxj-X_(%(4xV>@vHLRq6VgAmu6jAQ4J8;wTH6o#XU4g^6ocSPk_BuPsh6|^2mNx_ib;3M_chE)%PYA^bV%#+eBi^um=0+8Y@pT`MzBjyGhwLW|*nLBb8QlNtfD(;`Zd2gVHFZP<xx<1FDt^K~I3HUeb~_a!SM6kM((as{&IC&1MGM>qb3GjUj8_T=U|?k(p@>ZK)##8zTHJ)Cb_10|BMyG9JyW2m;$g*7QL!x0xmsFIJb{08VWa50p}N4loi;>IFM)fKK^`1#eBdE<3Rka*oDXb1)_N=VSa|w2H0LG!vIbh+qr%ewP!&h3tu|d9NPi^0D=zEnbBJyWai^+4eA?GeH_v7y<qU8SnAgX_o~ffoh*{ue=I3FC;7bFb8C&!sGGiw-{Qz#BJ3AS{xYE{}nZ~;SdsiI0^_}`+sW(+TqR1Aa1h3o5czR@_->iu&p%Ka+P$V$+w(LV>y4%vGGnfE8Q(Ke%O9hN6G&(UU=rI~1FqdoY;<!Ajfmk|FT%uw1NMk`WKo(4KG;y5hIZRBuY(itcWv`F4Ud*ckbYO5g4}{tb?51BC*X;Y{-*d%odQt{}N_=R?9Z(mY`%3{-t1<L&Jf|e1Qa&TO8>5v@?!E<JNr0&y$>J^LB`pfVGdXbhVWk$&PDl-{#&6yIj(v`GlvMzEyK^rxrcK+<K8+V|>)|dt7`Hf5wX9P85^ot_QWrFXiJDY6Gu;-y5v(e7+yGZc_hKK?cbST18QS+^lI<W>p=W;=pWzur!vA!lUsf^AgfX10p@e?Ud%MQB1Z)}oZ_>@Hee>Q%j;i?s&ciUpqq`;(_iNO6ntc~u!1uDK)k9k#I|8?2n9Kf?f?y9q+#&QSAslNKostG4Nu$N_0k<N<)StCO&4|XqoGenJMRv+xJtlS$1~TM9=B3DlwW7obkGn)pBfJTElyeWm!)WI~f_mwWr#vpn*y2pQXeIV%&VCDWM&v)`b$p3QhWfC915n;uws8YyFF=Md3k_i0u$fxS1P9OS3+_W~?ahd0C!kzoH297RQNU5M%By-+3E?%Hz?Izhd16gqz0nUE{o^sH8l%sxj3pUNc05rr(#0*#a_n>-RY^yNKJRbwlPO8>AR&>W2DI~hAiV*4ZIGwcZw|u;u~qO-2S4IbG7T5#hhs$^JkRNp`-!u%Vgu3IP{sX<IWC*Ba^%`*YoXy59~gZ10BP!M3Pm~cXCtg&+n4M!-}BYlwk=d^*3+OoGY~9$M627wjalLVvC4*d{k5~2y8OJE_7?elgd!^yyo$zJf|k=X20UNf>>0`)S@bIrEtLLKt>v*fo(8iHASt|j>xxWIpVw@)vryGiZq>y6y_!Dhmbo3#Kg4_YmHYdlL9)5jPHWV~z?ZN~Mmom5P!;6}mfYN|JGFcPeC7%*kYq6M_05Nrh$UhNI8*0uTZi^^6pqsqk*rHhFvc7V0}d2=E{VNdR@#%t#R~O6A{Ku%znEfCP#BFx+uQknl10WErKn)r&lZ@%7^h%>>u)%$7@d{zom&*tbNa}V$Xp89!1O9XA7ncRSw<8!p}-;y)Wo-QY>$f&uf?F30CAve+9<>~0H<=SN4(`4r@UKyz8g9Lu6ZMxaMGT<FW|Neffbx=BP4GO2tPMA!6_oH1fRMJtE3wtI$eTvDG9f&t5OGp91K9fL5=`?5!a^7qk3JM{&wc-xi7z-K*EJ0T9&YngEoGx@;snPN803%kfYizkVYX#@`n-N`T?SK0~nv0OOkK{E2t0xBH8t9GkL-e*73ll-H|0Y68&R4!<$GZ4N5UU$Q>Og4i07U1y72fH_`iO|9Y=IV|Xl_rjJ>eDSXZ-X(UG_S!<8*4i^<e=p&k{MMB>i8QFT97StxkoO>@JTK<=!#sRtImCEv^VOadOis18vvS%Du@>x}-j{(HUu$~3teNKE^qj^DRLFAU7-K#gipW)Tx8Q6{~{~wN@c`BBs<SIpx(uM23juPrG@cx;{dfgaf1msgdHwO^E3@!d0>9u0Po9=eWAoCB$syr_w>0;?%h;sK*FF5xRJ9Pf^(&m?5pqyS6*G!*YAtsp1-^*Y3*lACFz`k#(M2+swLf3GYO_!Il-Z~DPqRdnKG+@{kwE`|4NM7&n%g9X9mXIMds{s9rJkp;Mt)0c76a3I%b2Y)Rpmv7b`$$xnwE?Z2%Qpm|pbO0mQV^Xh#(eKO#*!CxNQ4wE^7|c0<3l`DX#jA=@=h(x>FL*}*hJcXMG=)DpS0_auv|_V+tp-uy~4b=EqvIS%)j&LFurJECedMF6*q9G`4`d<<$i%XJH`GaowIv^9_+a3h5jiwgV-oAruH!_6x=I_1T@-UZ_Lt!1aintDY(BDY?c4iHFdj>_KE4!V_x(buwNu%?W0I;^dtuu#o_|w+b4ku2Sk|`EF?69B3VZ#SK_X|(W5%b`1xds<!&=K)43K&DaK<VM6zqH6vKV8kB~%CDAK)*Tw{@%``6O>A^Bm&KgBnHV6dX?GK)<Jbpv_-ip^}mkAAnUF+HcfNv={|k0j5hgE23>Jj^5-#?mPap1NECIyVey0=UNG3jS6vj-pU*b@RLQDxc3=3;DT>EMKu!1REI9McsyOhIkgklo0YlU2Q$BJ2Cc%<2VXoaa{xE1oCa0c#2C`$~vE@S6Va5kN)a<EvN7-?&9{0S>5;1ct**Ydrj}azm7Al)&Rw$R(BJ+6=j@O4!Nw%m_?iH(hdPsW807@u01L{p1_x&!TF|~3ohp7rd7)`Ym9u^_sQjI3#!5GdNTNduS<%@(s9_Y5<E*MKPF+ipSjbq2`4G9Q~wnWHvY~sSrkw{-c91vV9V$Aos#-ZB>;EVnye4XKO35os1F7HFa%HIROAJmRflvx7JiS&0a;1I&?uS0Dh!^A-@c>49Q_`c9c*$5F*z?4Fs&V~j4&dDJC>>if@VzdA3~+m3R-6(Um~4HJVJn;wCIo{4u1lb>!&_enf*bt|31&O{81KZrHtC59=ccm8Se{tIY3oG&|fAie-Z#GZj%-pLSaF|9K|2(%!>(%kmhL12t98r%)=0+rX8Uml)<0TQOF|C7NW=cly6Hm+4qw0UN03m&<26JiZG;lsB=b@hK+$nuAR;W;6Jz1_g_lR0xExejK+rGx(#wNU}%kGv6rO{F6mzDg1_6ZOt>6Znvouv3E10L8rR>6Qi>qgy@LY$Y;rb<=q*Zui8&_zwYaE1#uLpk;Y5iLN3jrpi+<>XAYkntk#y<QuJuFmDgpNNgGqF5qPYl71UM18Fu*f8$&T6QZTk(=xi!0XC<NV9m7Qlp=>m%idN~S6;w!vyGi76(Mde7OR5^qj+W8-hTx=F>0uaq?zd{hg&~_i)k?^Xn?|Zd7nd&cu4rvj?82o53nyJp+d-~hy^=P!M@}hI0NApZdQ$W$tipoKt`z3qfK8WTZ%|Vztq~HB~``J#s=RL7#&{qP1?600<aN7s+j{tRO465e2M-0OrWz7C%Gm{))mH@mlOJu4qGy*3vsnwfxh7wB#Z&l);6l<+UIk{kkt3E3+S;r<v0vBRcRngs%V#lxVLu>Ahn+8tVBP+&dUR<yqV@~>SBUEwNFjl$S{bQJupMjz`jkMHJgba@8`VE~gDU`UhaFj8(9mO0yjICqvOZzD|Qq)?13~DRdOt_Cbeg}A;n-`3hhZK~7s9w<O{M5f(BMSBw_1To{;Tkp1DA1O$Nc>`KBZna5VBdgW{&%wfxG*SSIuMdk@^N0F&TsAQ`>1B6BV4iS#k+!XdsnyBc>>CL|H#C(JL15pg;$8=5Mi80HgqYtQm&7Ny0i}~>u)A}6~hz|hN0m(a5=5c_M|+0H9wx$wIPhjda@PFLY68LBHl3^Fy0Vn;BcVi;K}wmt%e%*>6mN#5N>4k#s|abb#QyqpI{xavia{t=`nx9La2zj9UE^#iG_<(<UCDg@qaO{cpl3^Vj#nTK*7;m90He!W`i*|-SSJTD?skTE0kH1C1)ZkhJnU=;VqLckcoJ@Y=J#<CAOAKGc!fR=@I5?vdGEQMN4ZPzFYxgziz%bWDC5|UUL$SbAVcpsiK@I?1y9PJHkL9g1}P#WWaSI?_;@U$fAGlJGKcGIfe!;fQ4Mk`?+p6Yub0}esI4U;ZE)az!<y_X)a4kc%dU)i%ZL<4N`Y&L#@W2KunGMJ?b&x^UZwpW`%H=B4j$fRDMiT;EVMHYr9}+cX8I!ndcUUg$`v@H;`sLO8XkzFj8ONy&gYUX(!$pZS{V7UHj7zrV|$lwTp+iZ93^aF?=?VHik67t}4r-?3!<~d&s&^_h9&1`_%n|C~I~z$VnG!CBhw$8)Htue=7%>2MedU%f6;ZTFYZpv(NJcHkW{^Gok}i;7>!W(`!T0k7f|E^ve%p25~hP3uymF;4)_N!Cgb^jxd!)59d30vHsb4`rSI}0_`jZj_6viQYwxj)mbCeSBI}#s``TAhnNx8Dftj4GytT%Fi9-3|DuSX(q`Ia@6~>s<_|_d?f{BOquV}GUZx0+4wCcP`GNbV9um-sQctx&k>gLoV4p}b1$LM>fW9g%Gr=f2)6j!qkS~7FRJ2=+uGhRNc*;v*<(w%3pI|)&`I#E@{%IwIG7or_6okXzBUsxMePB+ofFM3|Dq&tgaSq8A<IK1`8HG1*lh7n<@)IbddRjD_(?gtxPOA2E8PO=}`0*{f9)W`Z7wREK-y^&cXmB-EShd@ddL(j#5<npc&CMRiK<LpJ>p<u^4t<HzSS5#NmyyH$^MIcg-_}(BXZkVAwp4iD?mAQC#nOVlYgJW~3wqwdVyxyC{|KvUqS9ZErlA0eP*x_|DZH(_zXhs{1Y=OnZ3&thB$`1a80=mzPV$!={MGPuL(Dpij#nG-3zEkWL57!fQ%JIdXLx>1+`OJ{7Yh5Zc4%wQG!efLMlkOBLarg8slAK<paKCURu}Ab{?VhHyRgg}^2`(r#c&&mi<h7&T3mHiRHs+pKnNoe09BQ8zzqEFay|=jM37W2Y$^4+U}nKWL^L=O!2E(!u>ixMT{U{*0lAK}4Fi}8DdQTZ>l_dPC&!sX1vqO73!W^;^To2InW@q?oj3jpCwQ&RkX0=(i*!ET;qFL$>gn%WqqewlfoDpk$}+Yn>6T?$`%ha&K+dFZ1Bp%2f}W&qTw~*e^mPYiz>&Ol&M7c{higjJX_0|FYn6Qn3K*xU6fbKRN_WNsRy>gXNop3;niocyd?eMt(0_`2R}jM4xiut|Rlgr03<O9-K5XtzH(oE~M+`}XTlt8b<<y_8JWzLmh4(F{wxkB~ozvLKa9g&1x{e+o4J!A&r0Ov?YGfS#I)|mg#q$v3&12)D6jPg1&Kv~coS?h%eYww;7W9TKtb!I>JA~$$dN`LQtg1A{xh=WK2yT#kE*1DHm&57Hjr8PzY3;ZJgdW~oj6g!<ct_v2RP=^7qSiin?`|)Mb?3q^J2HTSNlQtm@CFWfj7{e~)xTLEPe}eHFgi=?z$9n|BlvinUtCcM_~pEZP|;{YY>l}7#bGwQ5jvQhz!mZx_0gD)I=LAG_*!tlc>z%&Qav+dvSut&a*4UDSjqm1G?7S`u&>?JBGjWexnoq#jG39!%FkbVF9FqX>J+;eD2$6FmdKGXphsF&?*pg#rQYs@2wkkihL$8mt-KPwQCbYS08SdwzwvY~8B$>W-2LKiLa50Mb<QW<&TeH-B>8IDQt!4r;iUZq7avZlB3_f437~^a3GESkX*6UibDe=Rk^fvd!@h|)d2VCa4T`1H3AiCf^sGAkg_Yl7%sOCKWR%GvOI^!`SZ8^;acaK92}2uVOb)6jSxBej#cIBru!_bV@07k1DFqO|6GC-WVedr#&^xhz9dU-&XVonw2!6&HR3;v+qvoSD)I+93W!FQDk0lNX2Py^NNU*sUChLs^6nH|WW5vzFh*!#5pgfTROPOSGdH}EgKh*U+!#||#)09Xd=n?>t1|zgMtuxUWxQ_QH?_YjQp}nQ4?dMI}4R!%OM7R4A%Ha&B7D2qBV>O2~G4>96%--RwL_|;6)UmvZijdo~nE$WLhvd*i>Yz!`0UiLx*0nme)3?>XN9-)R5Vi`V@m3JRG{5wJgUPK``F@s1M`I50E_!k3MtYGsgUYcWNRXEt3J#gNuf-rIg(#^MB)F~$k--y2%fdQSb!^A}dPJgG^ka_wA${|$P8)<SK&$J*>W+)L0ivPMm1s3tC&DzO!*Z-&^hLhIagDSdD3SHgTmuL^;fiIIYfI}mq$n2OE^$5&G*^p(VI%2fGWHv%N&Ie^7>1F+Gn)R|Xgk>wCog*TV;DojwA15nUd{+4gl2Vp^H^BhhH5$tkQ!U81_h%5GBsYYtC^+?u6fDmtXfsN(TcdpGD@;c-&sbvm3dp`TS-CofB;m$f6J)3mMed@+a7Yvr-iJ<zcu=pL;K|zaP0LC=UbS%>vchY$UojC7B~>_LeK5#3g5kJvRlT}2s;YfYh~#9YSP|i5Z>bgnat;U^7@0#6l?*xWeVr1-oL&ddv{Pr)2uV&s&b#~-an~UYGp~Zh;kB#KHeZrN$mNC&fbwJsglipz(c)Bf!Km@_j59`w?>TChpobgWh4DE{1B{T$=>$?o(*Y+Y;Epim0oVW|99KB$`FV%t;V(J33`D5(jLGi7bBLrz?zS7X?NMHRqBmfBhsLSy4vU7v0SZ<NM89HOkaIZto7R%KUVv#+zK>Ut+uDVX`z=Axyg8@Ho4VQFrW6>$~0A1)L1Lx&~+c1*JmM<mgv%ZkmoNZi!XAQSO@98HE_7fUZ8nk$(#)qHl@x(EAoKhSV03aEq-hy8dppTNxCjH10pL0B<`w<=4W*l{8-Kbz;?v<4zb)k&*$w7VQ;VqIZF|P9hTW-!5rXknw)RiPyiDc*o32~GVMB*UyNVqDs`dJY}!O1)~^90BtBNZtk{!mW(~=O4=!T2c{xlN;urcFODjGPV?rP?`Nw-7)g{lsEv8!?{;(c(E-DK;1Nsb*NA)Tj$dq%Zs%Y}*+0Nzxv@YD=g-qH+;RFX`XwRzBB36%d6>{;cK|W9Wsyj1wMKr>=9(n82=Q`@flGOPXvm)@wVFL3kKK^AOki1etOhzgKPL<A752$t+&u{keAOk}7xP3hA8>+SeRy>W~wcmCCdOe9icO1=F?gY`e4NW1zSYIRdYhMiJEcQStw%fdZ<r<-~l-gOMLmNBbbpxZu98X*7n~~<1J;NYsO@Lv&CY!0Gz4bq-9Hy#;B58X@YZHw^d4^0bJYPi3PJM4X_<>ovrE)6E$Y)bSvga6MYGTNBw{&){cKxVa(K3ppE0!DTtU{L2*hjM?7}V7_)V|G-m^sgi_}~Y)w_F5Mz9M^)7R*j(Surou5ffZkXNa$A(GNdB0ZZ)j9naAeVrNb4>vl0K#_FC6u#P}Vl3M1U|2-46biTZ=Bu}`DjC0wQh9bj3N!Y~q>7X~Nd@`^!KKL4ik+h*(U&QFTl|yC8k&rz_mFbr6(uo<inX+@wi61g~Td!t%JlQ^-2S&6oj@6q#t3w_61}VvQ>ZT7RmX-mUHZ0D<x#6W++2*YP?9=Kp9Qaqqt%4e2j%lW>FM-19<@iW%f}dtA3bEY0d*@PQD`$C~5xMtex@t?mmc}8|;^srGGV4Q@mhc<A260~nHhS;Mu#o^5z3rX{x9@D!Gw^y|gMwGbsr&lA^BqB*-&ss^cl7dagYGPs=Sq2;{PJunzozUF3*l)#q?<*OB_3R!iNm@o0SiEbw^TjjN9PhNmQAk=?qadCX}L@o4t^_mcmM{peYW>uXPuw50ZMCkT0$F>m4`5<B1vxP9UNna)z}&N0^j@76k=|17Bg@m|6MWg%%^Od!{_o~jxQ-TAcNWZu-r1=eYqZZkwaU9b}H?*f97R}kR7E4H68bmhPw=5{VdgYtBN@De7?<E@oFgs*Fj-#?g2^2OWa;Gg-~bYM<vQr|8O}Zqt|s@7OJG@5q<6(K0%cN5`J-SBzu#_)|2-wi%zPD1Lz`#{_q>N3K<f9<ITHWIbd&+c)Fuzp#3k`RK1!TR!M*{jTkK+$NaI+G=>chg7dM0$s0_Y!4>Ydhj#p--L$8SZHrJ``;ZkJ&^%&qdeMDmxiz4OfoarlO0|Qp`#*A|-_^`cvKenng$j6dWDaLV(H8}~oxSQM6y*AEnvK5B>=*F59i+U&&ph{$kn)CTohZD}{o76&19K^%j^#oD5p)huOQGgspzL$UdNHLVw^LWG>#B28chJrL-!{qB>O_m(=M%+(mgYfWkfsJEfq|nv%O@J$T)7Rx<{@&4#ufS=I@pKbi1IoMW@mzc<`RrA<Dy&=qt#W}5$XvaKLu8Cs~9jWPMAd?i5;>c*VsON0@1B;WMEqTcmT1*aUuwu7tCNo2&dAh+$|@DqD!PpNciF?&f3ov3gtO@bzJ5$+!Jk#Mn~ykE54#AlqJ$!rtb(_A`I*_+|Tq+u(xQ9&k6Vu5Rx>|UnZa}h=^#106`Fze3Uf!YJx!ibZTVg+Zxa_1**20a41;fPJDN+`n0trCi|VCh$_~_Bn~OZY!Ua~1iH?*=$}Fm&SxZb9zwrRu(4SJJ-V*3^6NBhJajW)Tk(oV62Ito_pj}>Ot&w483}<fv_zb!ucR)KgDNA?o-WY)HG_r_7Wy(~sTxoazoNs3u1Y<T5EKn13Ks<<U8ro@@`t9zlMkgQ(+S;)$k4uh#I_As8ERueYaD__@wn}wm&Hx8drXSq_J`H_s3Z48PE`OFD;sIFQ}3Z<v*b+3dGc0UbN&%m`z5#hCX2ZeK%=;M$|d+a3q^)1h)1t3Nc?FHiolj!!`YsB5W;zPtfm~umkY(pwJ5;jH|Uj6#@k#+jLrqJooB5~*GXRtrf*g|d-k`O0g<0}2EVvQgIHVPoW4Ced&BVIT)kty%=rE<^<g$nz{4@Qvw&}0{O9tlbOc@02cSLpb)HAxOx9kVFeI<-A9h&Aac_gj05f-f)W9gjr;VIms>P4>_yQ5R6$`>LsH}#mA*dU~(K3kiecLatjcfEO;uOaNZH2jW!R0I;mVn7%M@r;o%e;dOh@Fp?LOb^(NX@b3UZOu~stpv`0*3ev1-AU6MfLibpaXsqqTh^2WRi`mUt?qAICX(nqu5%Hgw~{G(7Q=2AoPb#=wPzra?8aJ{c*gNGO)3{#RUMs*lO_1?Il<Q=g7~D_+`Q?*xUQ?9n8zT$7%(mL?<mK_ikoqFqdP7lZy+q*m7MA_d|ER?a?6Vr}p{LF9XU>l!l(cAr7VLXP%-uAOKT$HHg3M1621GNZZVU?6cp=cBmtB>u7&GO<qkFIgx8IX&T>8OTtO_Ke?;-U-Ao>V{_rt`n>A&vo$DWwisQ=4se|2;3o8c7=Q?cE*MHLnpBZHeO1K)s+3@<dpSxR|M|EE-GLk=IB6aR{OD}!yq@913o-J5X$AU#-P3XZx)z&YUMy*|bk;TY=auSuP=?tYBkR125-ccyZmfQ*0NMFD6ZXEtdPEEx+<*jmgC&O}1Pw(XIu;E0>8j_B@0LTT2|V|OCBz9y=HW9u1Ky+SUq<)f#+xXDwMa>0?j{*^F*l^u+LyH>zKhD<p^T59e9BmGzTZP(!Z(A1Co*CVs*@rn5MGGMoOkf<GgOX_*btcDI3A8zeh$7H1lOgsRlHV6wKW_9^|t$f<$sTw=l|`=GwyX_c$-QG^WOj!B`_KER@kRKcV{=`oAl)fkl-nRyccb{Bo+}qg7mE!EDm&Qq}az<?+Mn|&V$AHTQ>Lq^aA{Z)uRLXx#7mWmBXM!zSjzIbLfV=zO<2MuMRM_>mS%UdKlz8bpsm>>G!vLH2F&0G%Qy>9iyKz>@A!EH@dA3_+5)E^a#wiGz#g7f>L-0r~NBWYo&;N1qV7GT4~K9U*Dbhe|%bP+i&Qe3_Tih$*JPy`qIjW1@v3KLvm3eZ?HMz2>ov<lSirr4b#t~_VzTBEkreio(Mj@8;oxq{oXu5D&orp3w;B<A1a_*LwJBnF>Id*qP9l&y^2y{*P|UCapJz}Y>_c8@<V2~2S!yP)3;y<e=-0^d%sTF<QU>?J&eT->5c-@w}@FF4?zH~&t@|#SHQL(hyaqhC$_4*;yBQ$721VF-ul&9k<+XT59>jH)833RL92OEBS}|s79B4nHyA;58SHaJ_n&kLI@w$?^tlHJoDt;OI>ZEXAfzJC3l52SX)=s-X=e=gfZq;OwZ<T61ceBmxKT1C+w*1m_?xscLKZeOFvPETu8`N1O!NTsjw+9oXQl@v;%5vf7<nKD5&!{OZHnwkHeRnpNYSM;?{bdzb@LDCjlZCm8Df2NF!=9Q5bUP$YQPr4Q>3fFD$}<838QM&O>s;wX|I10ebfz(7AEEZ3^z6+TvRI1$quXPiBm)HT6H54L*-3-%)Yy3oVpDICJfVh2J$0LnbCqYuxCrk=9~|iR06s{9-4*WolR417+pe9LD*Dd8`Qe1)4jD3K=q+StIH6;_P284Y`?R2N>Q!o7jh8L^sLKHVSxXi4MDb3oPA+0GMZ-JF;G=q@LW5cSqE)R&I_$N=z`}k2jWU8>2e>s6i*aj0BH=4)}oCTF1cA1xZw}Ofrv{Ru?zCdZ9$)Gb25ebd}qOB5^K^R5p<qktYaR<Gh$mH3gfVNakBJNRlpt?Yy*oSp1v*9UVs434+PTtgd4@AH`e_d?pfV_m<uoN>lmxw+|x62=lN&Pe?rVrV#Ng}Vhoe#PrY1ME*{G4)IiZktRiUVS@u9&wzbY&q9k+iV7y$b#P}j2M2t-@m*&eYAkj4_AgqF$WxQyC?aW|z)UFUl8HJ?sBGEc>0}lFhVN0$7nfD4C?3T;z9upfOMfndzRb;s~BU+^<m4sHY#aq^!K?w(C56Uy6<!<2`zJa3WIH>W#E!J75;hjxiJn(?RMHoS_5Ii3EONsNxeKw3JdMaHVEK;~3%AU<<r@okDbp%s-&j40}EOV+KaJD3i(=qu!zxH=m+jN`LL4yUq7K=Lpo5lLJpQzS%J>nT@eORvQn;Jzyb4P9CS3yM-uGq3bX>Sv)@JP#V)UNF)l08c@-8?h30*MIY;|=cQAX9JM;FY73;&SUKg2v(njT0hS$~plCr=O5nqfKi@0<*bj<9ZpL%hkkl66}2jrTmcaEP+NR4XSxE>6bPBKDG;iwK|pi;%vW8QMk$yxD)fUO=@BZrk3AmgJuV$s$~Hx*qE(?iEl6v{rK?=eGgnCG!a{cGM5nzW$a0JBzq`=T=zBOx|aNpme>9H#tN<`mDw70g}_GghR(@T7uMUpZZ6zGb|?Uqokg~XKuWsEB0$F4teWu=iW858RxT`K7bp_w&r_pz&Jq#DI0ujjOhNLh@hSXK-17%v#(PGdtsV&?4M@4h5Ylc_;nmg*eCRN(Te;jMMSflNcG2Xr581+CLX+fu8OeS_eyL2KLB;L*rg>KQsbHQv>s{`fH20%lS;^6Nu9h<#*-Jr!eqTbAfIm!;mkE|=3MDRCODZoCSZ*~@DJ<-Nk=rESCp2#aqYbJbpVy0qv)<-Vs8+NGdmw<de_S*$CZgHL_~$m#&6e;;?VNH#dVhp_utgYT;9y9P2CzIf0^ARZgijNB7;0>&SADsXqBv!@MJoE4N8mr}d(p4}V4gy4!7?miHf0WW%lgeWqca)Hd3Yq|x<9S{rWN9{u3)P^IU4=A@3nT%PXIFkAsA4Ef)ahGU?lhUOGlfY*Ye!L?|%|E%TFr;ZY&+yyKSWtZX>Dh*%ECA>6vZj-xiEY%+dBe(n0)f$I48qT@pGH^vF!ziSSlMDr6W7fHOn7^{Zd0MD`%wOKa`MAR%WmY!jK#1gyx8xzSSvK19NQr6tVVmYRd4nW0p0zqmiy3WC7wLg~`DuAPINe3b0ZU(9z*<?jxqolyjD5fYCD+XP6@9(eK<EG06PNE~B{S)&PVh=7PI&t_N7wt;n?;I;JWsrs_NvzS6KQ}rbMur-SnI7wPDP(zZ#*>uOb>4$x02(#6=KZ?qJ@&f2W{BwBUyvZ=8%=Il<K#L53-C#H?HC2WTaP48bJkd}de}_p2$|2Aq$9Buf4wK3R|H&IYBy_r)3SsNvw`6+%0MUOKRLmfC)MZcW5=VTA0P<?Fq$*-EYxOVLtE%)?rm5QujB*j>6A$4RwW_7AoUGEyB-&PyMoXbS+va=2C)sKOHU|Ec?Sf5}*8G&bkA<nnNCZa^s`Kg?`kcg8<QV#{zzy6vuI@3=uJSnu5(>s-QkH5S3^6UlcK3KtMDal~Nm7Uvfr>}CE0bK<9Gk!YbH4;Xw`z6dnGx+Y$v*&hJcFbv2jhVc%5rz7{Pd<Wo~5?asYuwWt75ui3Qf|D?6lwVTeo^I@_YLd$b(wB^Sm}GpMOokFqk_VhT@LlcAckEeBQw*sO>9x@NP$f1JNGO_BnJl`X8J7G4nS7CuNjg!!Bbgmrx=25gcj(NU6HM8@9<vV-2z1rFcNuG1H27-rn6MQ%WI*ZB+i43Mk$?2?EfjQF?u~ukIQ*a6jGY^p~_K3v^cx%W;>6y+0Ovtbx4+Dt!+;!0;IrPl8i`w6HuJMSKQ8B#trcrGir8DIVAq!_=pu$jF&?K)nRmuQni(+gZ$oR>eeAVb`%rN0FHL4Jf=!^8fdGFn56og*)&*&~fC!)JAvd_~qfR<Yj6*<W8L_{_Q-}X~c3Oj}F5NBDiOzd`+Gr7b%Hjk*hEPucVMivX&3*rg=(61%V(-nUWQnY>9H8c#^y}u8S%##f+z?6W0E{Ny}tjtlZteBGpS(=8i+!Ms(UbE~=f8*liabxvwB;C1`JNQM2h*v$3(owlRFqBC(vlN65QT)F)yb7)(TAfS>O+S0Tlnf}$mTp|GfJ*4j|p>2X2ws3TS2bj&-GU=xj=U5zOQZ`FP9DLbb>gijXDu8`gp1>fZ#bu9Lc#(GyTNniHAjBTm|OtpxBnt~#F*I5zdJ`rlH6^N8@;~hCp?s!?jbhCSiMD7Xezym;r_u3|U=7OR~0h%csRJH9&H%Q?*G}Qe62*Sb!cbd#XlRLP~4JL+{-h34ulTdzvP;1-?t1YY51<>^loq-kxP}}!QwJaryJgn1B#{MDCA1OUzXZ&Fja!4=rE%VYDR&p+HiyUTxS<F7fqA1$}cPA#wkN?id4j#%<Qt$uAPU#9=!pkUQy*dq7m2o9&Z&hNVBaq#5n^%itQA8#X`Al=B<LSB?=)S!X*(!(<aJ*a_RL?uSv6@IEP)#kAE0mw>s#7>ht`j=g_28~}inVT0YXagjsIARwsSMyRvNu~AP1xq+Do~;8y}y?4J*Mte==yu!uqqQ{+b4f5hA=`_vt8F`<f53b)ui-z!iCYQa_EPOimwoK@wtnYcH;ET>|wBSF#;gtV=2pN+(Q@ZVF?GXg;93`6a+YY76#rUAVIhLy)|q}rdB=zA0(1A^1XZ+5;H=(o)BZ;mWwZfRHN1__0FYWbn3N|96*)qKII2#^XWvbqyHd>3l7SJ*^GgZjzB?(p8LQW2A?v45OP&a2x+6aEks^%`Ob#ZNDTc~y;3>oFRn7_Zd$9^fn?30ubpDy%rO?~g(i%h?V)5RuV9;$UT7c=8iu{dIZ4N>e5*^@ugkkH(fzeSt6VUtDBms=S5jUrCJ<=ncr!(^DDv$h0dzuV=2+(_ihPf8VsN|}PQ23^D1V}^1DQebEMNk6gu+te<{DS#orZ%kT4(%?R*y*1opD7NG6u}w=`H#9_+O9WdfLURmm>Ij6C~OyXd!<18Q6}}`DAcswQ|!YUM~Zy(niQH+oBwDRw5)BDjf9vkbUmHW{OX#lJE-?oGIfjg2f-hy*cX^gFVchChUO(SJCcZ#X5oDz&sSRA(_CDOU)#&dr*1{oW#6Spr1Wf`U>fmReRj~kW>aXh0s>&<F{75pAG!98sY^T0LpBj(5O&e6OuL4r$gupDH0zR;My>x&pF|N&j~#!SGH(0X7qKavH6P_YCo|ngl#jqm-1d`F>2rhqVVhMO)gdR>gh=b@Xc;c_YlI;bjQNYukp*Bfz%h2-wmhsflERQwGfEM6)bw%QIzH8sghom;SeIJOXbOuJUisO0s|~_fBz(WLl<Yw1QJWLMBj8M(+JE@h7O(fwFM~9hR=C`v`6{`jLAr>RW9CgP+IxmG?7}}IMgj3Ax-t+P`EB3$v>?obMiEb$FLBvs8(@_$G!nQubUcgoS!NgkM+oZ2t>%U8?as<-|c0R-^N^v4VAm;0Ke2e`ZZ!!rLumSEE`zix<gK%9pMb`M22vXTlH>;CbGc+EwksBDRb9<#$$W2qj$8oyT=*4-oM)^ek}jj4*tMp`dSb482Pe^k=5&S83NFpi0B3z0Bg+;#ijY>*u8_o&x3=*&d-Yr)Y2~!Jb@;i5>=vRFraBRhGb{e9mSUO0+{nhHUD(2H$Rd4lY!Ek*}BTpYx<!qo%6HeHqEY%JtJshWJZ3xm-ab%QStRd`R|6h0nV&ojYs<j5<+XnGd3PX#wH=k6f$l*NfStOAjH3CsN#tQBh2ex7qTwet4<FtF@#)bjp<zFy)8=BKK7;TURGsss?}(ML@CBdim^j@mT?&{ePJ{N$=-;mW$T|byjM8md_u7<@=bd16lIhg*7c6D<O`A6B<-s)wb)sroK=*?d(fhw3>t{OzY67I9g+x?a9dl>=xjMr#&j(o0QI?S_u3dRXw``T@yY@=np?CE#D_H%uw|RCgqc&C#y~EH$nlhZtuhwkFrpO+&(?BCh5)_AQB9QP)L~9@6%8D*cb;{?0^x`nX!}mG)UBGn0R_8&%J)GI&$_f*ni<A*ACn4G6nOU>wuUd(ji-QXOkQC^u4Q{!_aQWiq?7!JB6O~1y{T>VysHc(Efx`)Th$#jQLmn76w1;CUj75t!Bmmd?wDU-Aewp|jtn1*AI)0_{!#o+;Np(uR~_qcm{e!F?9#pA1s&ksUr4+|F4^EzB3)5kBU<tdDukZE7owz?C(T1MKQe>4#62o$x4bVdY^u>QFdDe8hr}=G_gj?Wxec+?HtLV;0lUkMq48B^KriV4)T7sGN>1QAfE<;{!=~}?&5Ym>cG$UMvGD@_&1!o|1iEhc>gz!^Fpb7%>Ho(9Otv&axQFJ$r&qe94G|_H!VW!MFPGF35zu~CQ%NwRK$o~gRbQ9y`g4$m><I>y-oRIPv`oV63>@K{6yPeD7Wy3{|JLlz)GlpqG&_)*M(To9hib&D`dy-bHP~Tn7}wmxlNbXahZ~HoJ#tj;pKK~wJwZL=kz1p!K)5zzhHF_#CWIqVLX#y~tnQ_!WNx^EhCnpV5*;uMz%fhZH*r$Y{NaD!GlvcUtal{VlT5p;jBM1%D44Z7MCHS%Xps8~-X&RlmjTtz%m5gXMXg=;AvN76{^qd*V+3j~ks?n!ycW1j6mv~KImaSs+cfsP9T~6}A7>lt$y!H{1C$jT);+%bZ$$EW6TPAauxU;B#}s3OUC2=W;q^4ucd(mm78!vU&>8+dUo*wA$&WiU3SeP6EcR**_n?tWJB)mU=;glMI&tpt+y%T^-jH#C?G(E0Q4LW;iCRc0Uy9B37rri_YzrxW@pw@sQN#q&L9Yk|ct@1{RpLTba%kb41N-(f9m7mx<bzI*0S;VC_}kO>$+uXcE(?iNrB5xh7NP;6sAYzB=s-~>rg;bkV;cE(@CE#gitAr$c>o>x$wJOJ8e<!OD$r3!6_mLxEltWVCU9UI=QeBKk=V@lG^+6$*L3(W1m)r3>8vivcEg$SYol;uTbuYoW^tjo`L+XE4f`$$&B}Mg4h`304^l-!CsXY4!OEtSD)=XcqrK`>UQ|Y2l8G;cr_W?>6$~lw5v{^;)pue$_cP4Y{oq<K91eq54MS&-p&O#m<ngl%oVwzypLrOo9D<-|CVaH)t*~VE1rtD~i^HX;8kdms4~b!}06yFpZy#IH@Uj_BtleXV5%sy>zP@(?KhSaQ_cFv4-fYd#$g!InkZWIv^zkiE*yMo7DV1K(7-xmyag_9Qgy#34z)!dj0`qtSlalJ8?oEt%()d<6u6kTSR+;iZzr!eQ5W*k?O%|8l7=<d3z?Q{CUdn<Y118ykT!w<O6`n|Mr^VXg&vhWANlh}cjf5gmf|8#E&yyT%T+B*7kclqd(sTsDxRUz50Y+t9AkAHeVvMe<&4HbAekK5rlh{@EEBCnVun8ii5)2q|h#Bpj|1K<1ZtlDCFGllhk!^dUKP?(97ch2xYh5d>_RXCVTEUMmV%>C0I)vJr1mow9CUu}^u#whB7(j!P#rBb2tHhcK+fQx#zpgNmIPIXUy`@|b0QzZq`U_Xh{(tS0?W@gbwY+e?09ZFF79Rk>1j=8Egcy)u-8&ATTO4BspNlFr7tn%jQ~rza(lk^4RA6Cx6Hi#^xw&i-L^2Y?T-ay>3w%q3hSTcw4WWfE229bQ2aHenBch2CvIi(ZfTjB6(U}b=zFVYePyRv8wJPjy2jLEjR&m3Nn{cR*dVo0O=bJmkMa8T^KrHslt*jj-KaZUjqyMH@0r3?-0s!lAmZk=R=z>r5PK|W(_hNU{pNd()neUFq97Ewd0z7p7aIG8(c3k_xW;+3V%e7@0t_)R3V~}wHMw2=)`!ev#c$*g<#BM=!_R2>7K}Itd4A$D9f1{-Z$Mzpv6rloz><2^yyabv=9#)x1f!5{s>S>{29yefK4?Me~{SUV3MzIM0`0P{5=|+>{;7i6(dI|L;I$MeBr$K(R+&?!72K=oz9vvddT}x|8^5r`cD*Oil=;_H>=H*sVh_7`T$z$k~2ncYYgD>w-nf-HgwQm*=(c7$PVIiRq_PCs6ouYgS5YHW1Qc_nZ8?z+OgOhp9s?d~q<BAj*)1c@W<P;vnDd#Omg%PPM9=xF3P*5>K$38djN90ucdZilJRHd01Ztbw?f;Am34QCe;06;U15a<8q38ixbFd_qjKnJh1r6N4@dj$OHkq!}nsH=NMn*gmzfW0jR>`R&!d;z#e7L=7m8f)obsl}f?AIGVxw38uG3KFG_bIkEO(&~aJxy9FPBVBRKT=MGknfS2^faGOF5u@~pHO57^l^ZiPZWj)$@zg16D?`tvyf+&kXJHY8F+GMzlz@{0UG7F1^`Yl<|LCQmJcKe*qS6_Q`0zA3XeHcX6OvO%rjgwsfgiyx<CuR|;dEas;)lt9jTfsxc`DS8qB{7k|DY1N`L8Sbr$i5dakM7h5b4BzkpGnf-!TNqD%A?=NP~sv0OpHg)DIY5jqI5of}W>>*V(#oT!bUaO6$}sUhu0M1qlr2YUWPW^4=oIYN=>1-Byl1#VV&3$P~xu_<tG6KmV0AKhIY}7X$g&<=ffWnV;$q;8l2y$sLVb*|duGAE;nbJfUF~cV)>=X~O5Bo+EqM)CEweGK3bu?>6<&CbA^SkTPg9U=MTGL_f&ydmnnqOOIL*P)LGoWM%q|t7YO>#o_beYhC9a!`F`DUYdLreYF+>)#uVWNT;NO3xIDW4)mX3evcBSPhYGzPU!?e>#`_)@}4W2PY?=(g(Ok<xE6p(-5f8Ny-`CIFdmKG$(aL_mA57AU&7nUu=`vk%)EZ8s%Sq;R*~pb)pVy!8%GT=%#En}Smy&7>4y;4c3Z1u<W=^olO_C6u}{Uy@qV5qp|JM^9+IFy7;7RZ3Ouewt};Ls(4-VSA1TQf&c%kxSyPh)Krs7AHJhR2fBNAn*a`&yc!F@BYw>0x^QGd>(e&t<=FRNwZB91;Q4EiGYGT01jmcsteqnvf779>FLLzg^BE}R56kI$JzQ6DoSwMs=Lwpe*1|R$glSTT2(>%f-rKMfBE{C7*hbr#x!%Ye0rs?R{k54ln6nM<;U_cc_!D4aYKk>K$8(&2;q^1GY{8B~O#~+aZ^~5>1mO!F40dAZcImhx|#BPxnZm*AWESs6UG-3erj0rS1{nMY#Xa5k_iN?x9HW4MzZNdS0bwCG3lE-q?A4F(|Ty$M}ELZZPf>#qJd$3l_9%i%V;<71e0y;^ul}zks^>P_|2M}|lA-A)MW0(QEXuF!mX@slxzEmi>9)2mpV`UlmEDs6S!sh<rM$e~wviQEa?jr55P~U)B8CblRReR1i_kn3w;OC#?p+S?V9TcgKJeK_I5Ie4Io*zk#$^g;N_`|ls2hm(mAt(D6mF+Hd0PPs~jH)|O*b%B(9Wn9}uyor2@y5%n!m#q%^~b4ZZ3CU5VV8B}C_aE?<CY-oP^Y>W(1=c!r%zew3mlL5lBNhPfFwmvra?i%*{_Bq{!zz|e*gY4u8vagEwru55g=KU8PkAf9^4;V$L!~Zw!lWcXj0&s#RkyzVpfn7eMOv4?by);_x?T|@%4_NK;Jv`n!_ciU_!zQBRa^g+S{D5#dKQ%eKOjeNKRTV`Tl=vKU@2WTC;*^B)zymLS;^RWRQQB4g->{5*||2hGWkN`+=}%E9<2BO2RcX!tpUo#^QI?IS<T_fY<3G@4o1?>5kW4lDqq1Ckwu7@}$%M_aO8GUhvuHs*%@WGAbQcTyQxemr;F#hA!G8PBR7g^BrzEh5hg67_ZX!U^5&_hE}dwdk7CfWO*U%J?NnQHm9U(Am1;W@EO8?1yyHUBG<s^{+C2?n_NBKi>`JnJ*U(Sfd-2t*{A+_aU9-A(>)s3h6@4bEyY%XA0K)IFr#<A9qFYdV~?&sjP1GJ5*MA)LoO=S^8Yjno%rTSoVy6N?J+)V-qapTJ^RJ3-%A+5iLEHVQE#fe>Gqn~1qu<_ZH6jT{t|wqQWC5DeCtY3F^TOz{UFUlxaSthk#TF|kAbl!7gEv*4v-{RhP^OGxdwt;4Jc;{=d&?N(#D)Y?mK-Y_zK4Y%0m?-C`JRe=+@{;t%yrM@k9(wWkFMvk)%KPVSI|6w_CPvxc9WH>|>O&4rxI0yQh}l0`rKrVD}Kx0m#4F^jd<+y^&X_!}<4lh8GY2I|sv0rqMz;W&sD8H|wu8pDB}gMc4&A*Am{U84L|C4c|FaZA2b!9Il<T(`(VQO=HO$4`L#-(J{*=NU(pa3!7!=1QCnVMi;*S0gOS)#l>GO_SN_;22NTq$iSKw^-3L*Ouv%X=bsT*Lyr06I^UXny%E3@x<>c%7HEjXQ-QY>&&9cu*rtE(Y@YwlV6muH(lC%kmhy*<0crFhMyq<|fC5r2^<XiE6)cp}bNyR&V8-nOQm|_;g28oXu*IkcQv`aT{SgXF?{Md3T+Dsk)Xf-+zD-gh=YTWR^FZHzni3*2x-n%Jc}k+GkfXW4qB?=Zn(|VKrjReZcZi~d0Zi8oFi@C9ZODIBc`?O_w;I5XZm^AKC8jb0W+X(wYx|K4NnD0UMhy#rCDiO%#WqOxF{<SZjm(+vEg+1Bp=4LhgP(=rB|Hw4Ycu$EWaP+Oz2FDrUuY(tNA9K!=f=Et?De>BEe2Ly<@796UC4uT>Ki6T$7{%#YN$SqjSrOARwFEXuqbgzMTim5huW+cX6Z;*;s@f)CIaRlcqB&dBsV^hYpromR|BzI2536S(Y846GXmWw)9;-Lmo&QEXygfG{gS_O;>rb_{4l3^f^Jo?&e~$`ugu9Rg1ZcD=d+HBGSYqbDbSnRbThf3d|8Cfl^&v5oGH07bBACFN~gv+KmsfwxO+t!keKCgPUw4oD6x<K0DbvP6hQE5T|Az-$TE8h)4?*aY5FmjL4P#7xA?@S?T3ZLL06r~i`?6BUw*|(Ef$fIwL~zKxGK5oD^M?JIwGTBk3O~sAF#6181Z6N=y4BApvDWgek!%Y&kx0FjDCa6uuD_iOeySNnX!fB9^hZkM&(KbiwqI-nq2sYe75wwmF+1hIDJkdaN1!G9tEy0^7${ABek>=h0u&VJ=KrV(%+U0E<*ulcX0KfSrY64T~FlHQ(#QCJWnB1{A09pKUlXfQ4tX`o<DYY&S;F6ls32Imssfb(|nhq{7kT`8&83NFf-gy3HTEJBiZo)lR$2%7Ww9EY=Wtdh8I8Z&%a4W!wKykn!R&vJ+~TRD(xm@|4c!n_yPLiBMxWGhI7do?7tdWpLeHNCw8?z>F3~W*y?^Ol*&lg0%iT$LJ_If-<DUcWb7`f3fUFcxp4~~D2oUpN#l$Spm4}OYvKQ9Zm8DByoceQ2qJ<Onj<J1_-JvI5(XolAtM>9I>VpDpvHtwlXfcCQ8DW{GkZ5D!nO^0kudL3#4O67=4ejta-jf=i~vvARIa<D*RdB``r!Tdv>fqU4tk)WdPc~#H>su4_ZOo=j)A?;+4(^opxm03c_Ca2cUqAw$>cYo)0M7v^uQSx#}xB=s4(g15Hj`o71o3QqX=_9KyxVd>)0<`?H!C7U>Qe_YKT#UjWis91rS4ihmx4|zzVuNuJo<GN(7Hf9PJqY=#O!W!JO}OLYg&p=TyTQioZ_Q3j7yJ1SBfLPU)WflNU>InWE}`5a(iUUL2}v=HrU#1EF$zay2t?s^>G(r{lJPRyeQ4Wh@K9sD)&rLiOe+B85A@|H>f*5BLV@;3N36Df-CVm@6H`DF$@#K*ahz3%*G%t1S4@Qlw8zXMQLryvQLTrjjfcJaSj=q7LcneKKEbrT)Y}B<&2rLLlJct-x^{$}S$<FNoI|rnS<?>-(ABKP)nxEj}Z`-0j={AH=f~mBmw9QP>L)i)(B=^UY#d^t=A-JY&|6d#}PWC8}@-Ujy+X#mlqgdF$Ke{d+2O_=oagA2ba@jJ`V?(0?+3=ALKq!EqfO?Vv-6_|^YMtnMEg<LNL1PjXj#)k)zGi!B|>Po3Hmj-4a6mf^w$8`mJDaU0eNBCfA<9{2`h)7+79?!or?Z;3R@Y-^2Pl3k88tGh&0VK9E^)>T-TtLOYwqr|^V1Og7yEX6in{~@(}D5+I3U19?o=Rg20+?80tN?LeLY=G_y2KZ@PstT!?J9IGhU1^`{S33?pWDCbwd+)z{)&J%a>pkhIR*pA``L<vBTH)OBe$2LM<A;Kru5<LjHCa7qp&Z@Nj5=DKD+>57&WF}(37Gunl`2D6emyKmbHM;&QB1w%_;(IMEoA=n9-?M%?(m5Gxf-?Cso`7J#)nu~DB2oxS|!&Z;QqUe&;ii9OMFczmOi7KM9c%6fGpp$+r?mOQ(gPEMOCb7HxpPCuQB2t5ZXrgHM;D_5#`jb((x&rZ-krSPKd0GA|(yzOng)2eb?t6Tl3)`1RoR*U9h$~=>{13ag^cErBgpOqT!=z11TkWy^rU7jr*^}`%Ol4zcaI<_N+Xw&zR*_r*#QmKZ)Qg{~|1*P4e??&{(8^r|+C1>fS_xr}1k(m(Xa|Xfu<d+Y{f<(${q+RMfsFpJu+;q&~t8DjJm#{AmF)Q6(~7hdt-`sipP-`zf2@0V+dOBeeU18hM&UmxY#*7K=SuB7iGIq4yOY;W1WrzL_?Iy!=4>Q|cn<`$taJr?-<@YcB<FEwpJc+ydi<8Wt0$<)irce~XZau%?fmSLfcC5ZmnQ0?KG(o*3D&F@;JEaWQm%k&yE@IRcI{1%;tB5Dwpzp*2?%=o4s#*|LW}gHKKm+6mKUwk%WeB%WwIJa>_zSH?@zl2*}j!p?>UwYWeneYdS(q25W`cNS)OwZ2<Bac_U`?+;0q{fJ@Q>_YIGy5EJjND>M%j=zy-g5Wdpjbi-xw(|z03arMk=6aQ`hpC-FKn|b1c=R40l~@^xVQJ8If?;<oAV-ztDqK-7Z&6!uLOD7w0z8ImwpGopIpK3=eta=B_^jh~Cz$i!l4oJ0&EvrQl1z3Z-HqpW&ISE74vCFjloF@n&&s6QOj@3L$?NEn>@jno)soe3t=hH<ooD8XAbn3JnFR<Kn6+7JhyuJ4PP%+PHKlh=kX9<I0Nt0kQj1Z1sb``Mc&JdG3_|#>HjAs0n*dy0{=6!v1TGl0c@53Bz*$=}lgj3@ur?r2Lp~FjxcUS<JU$EdE?Yf#yV1Z2uuHM&LL00QO5`=387t0HZaJP?9C5lbEb~y)D&GfLOb0t#WJF^=&29u_@1e++e0^S{cYXXvli>Njn9S=A%Zwj;pdxyI7|iN~e&^yKRk(s8v-m-sg74qF3M+huO}w!9X==XqV$K0y5b-FS6`+F1zC^^tuqSF+BTbQT{s8AjINh@UsjY0Kce*E3ECI9<0k-IYGeB>3!{|eNi6fWfS_{UBD0s0IyFbL*^UDz)wc&^`xJ(TH4>bFfl0}p~LQs_S3?ST@aR7Aya{zu(pQRLMcV6^>U&4d!j6OLlI{Z-77&Slw;0Ac!i~LI^DLvxH#}3xg-``)>0t5&H10V6#Sg<Qt=cQir|6NrV^8xo~?HgjS{i$>6i|nwz7<dT+;L2XzMn!MFzrXvBvO8TnO5fv%D*8Y+=GDbhcB$h!6=@Dh_gv53WPf*_ef;blM{)<xI`4Hd<D{l#mJpMbk5MQ8M?Nq{V0`|;xPpw9XnSZ~c!Rlw;Kn&f@m|&)GIvGYO=GTX&+9x%DW<j>I-w7b`A^gxH6gBS_>J!czs%=uuEydc`lV?`_Bqc1C?F|6JNr$BRW7r;FSOHcO1oP8T{)MFg{us8@d%~<8pg7)b;)RG8b||U*ssbPBgj;AsH(6mf{X8EQ51Cz=KL>NxOC_Wf1X+?#DVE4^*l}P3;t316D4uRl$jO-AGG+T{EGe}kB?y(<+hDWnO(P}Y&{IegmV^;?5_zhw%IYLm6@9EtePp~GmnqEnxf3IDG#MaVaqR^l5R{j3V9XUXswFol%fyA>@MBAt*0b<7#4)KAv>v(Drs60Nh*N6uG>6M>kNx$^w1!Flf^!RaD%3b#|5g{oHm=F3nX;?ouoF5MXXf&hARMLFaS7UfHWWz2*lBNEQt~}`?MOWB|l%Up!GFm|A#MA3?zD&a-$6?S}JEM7b6Jy*`FO)9jv|0`av5jUh-&ZYw=o$iu2U#VwL^0-daZ+&%BoJYo-Us=S`ZPu(+IwY11LN3uPUpUrV-5?5v<Q<)H(&kr*YuHpLs^h_8wkOPR?n)&VtgC?|uFh<ar0?QUyv%6v2;4f}?z(7coF)%YZ%mlSZ6=*28-xDo56Xz2X7LOQEUKf{!8FDe3k#Y*~eUt~;GF*xGApdXK(={fNBh7ad065{)ZDjn}w_b@WC-^J$lgVd#|&Z$ixyS;k{fOm~v$+@WEjgb*G_aa$PoM{3^ruUl~t=0i&@UiwJq32A^N>W=Sd@=uZ_tui!$M<IS3G~i>(g^e*{hO>|OjrpIr~4j)NMW37nUk+7LoJ-%IV2gq7&i&c@0et4V$@>&1T5umul5a?e9S4oY1m^*QLLsyopcuc%5Hb@zXV4#*u`?f8R{-XGY4ga2kg??e1wV9jLIhry^W>Ri>KjA=s7T|t2uoSb|X#eJqYc0PwT3(-aD!$vA|Au{9{|}AXqB(It$VpvvAwLXTmeR?6t4Am@Rwa>tq$6Xv!SVfj2J2X6OU1dM#QwYYFq;*btsmLL<;@05{}&EeZjiv>4I|p>iBu=QWteO0H;}A?KW|^^XvK8y>N>Y55YQTSvz@{4pxOhaZesTx7o+w~x|DyLy`-!OK-As3t&#uho8d<G!qEs=-ec=`IST*U0m~G4Hc9F_Jy)R%mpbSWBDyk~<b0Q*7dpH|OKUv#`Fb1wRlS_1z@tYpnW6xZ;fL6oZ2Fptf?$ZBOoS!+kF4v!C?wo6J0qocun#^vr!is>$H8fEc$-4~>M;=<^V`iV;8?gG-&lT_U&<U>4b6H%nJjj@O}$gt7IVnp;1mv4psv5{|Z5_KV_(NDf_pM<&^iJt-G1$;`n`++OtuweE<^n5>)<5R-2pyDZ^*hMuE>j1cVlOaG5(j5;JcXY6!n=an=?W(tS98hIkilYK?<=R3u2(;|9*#`14H(GA(u@~jSM`L|-UJaa=3C4lKhy%v<EchW)h(ffw&IQfqR)HGini^nwLqmesh<P*o2C=RnGg~v+ipArYzB8YGa$V&6r5sITtkx3-wM1wHjI0_Xx2&KbRaRzyLCxg*KP4YQF3M}<Uk1l1&VF(>e>8}hbl8c<fnGvPjA9MBvpohE#OjK5k?nDr|{v`@)PJf9KJtgTvg*@b>pGB?(KD~Myl)o}hG?d0~cK}4&--aEFFi!@FKSr&n@dAwUM55lMEP@-NYj-|CGIUfL0z~WE`zm7WM*|}y5wLPyR4;LQ+c&Y7C8!FLE#_M{F*@_BrFBFc;TM`PN!hzi`D^b~D{m?Ujqhu{Q$51bMA+sy#f&T>zdza~gTi>34>-3pA8<Md?sg7U@pUxsr9#qNEL&*;Mq@^G-s2{fOLQX!1ywJzEma&=j^ZAjZ@{y*WAhYgc8TfcTJ63`1&-s|w?-|wp<i;TwMA@-{~-9N^AB@J&;RhdC8yVQoL?|*OL9YYo^|j8>#kd<AEuylA!8xw38C>7RAl;ap}cZTvV}qbk5{PZ*@1;KNLT5u3c4VU_FS40cim>xxH*-DtAT;MeWuTzYA{KT&H|K71V|%!3=YkmA8BmyDO(B5_vo-F#-VIk$I1=RLa{@=fuDGg(^Jw|3Iq9D_e&Za+BUk;%N$N>;&fVrabRq9nW>!f;^?dzk;UerorbWHU2DduGFBID#dabe2wKvH7xAkWn9Ro@Uo^jP><M^!9VcvuG7%omae<VK@;ehi(?=w}BgW)Alc8z``=l=KR)N{p(b&bPM*d7>k2B!6E@WEy@(+cS;jN71_2V8@<1%l3N>-$JB%MN-^}+aI-0c~Te4l!`q}3V1bzb=MR_copXKS`tt;7Q4`xXZ;!s5b&da*oA)};SYF+e^PTyQXEWUhyPSzmk&9@8A&;K60;&``~>V;*7@j<^U#OE?wedck9;G;rdRN;PKTk`~G-rKYVMNTCCWCqHxTj~zpfJRmV<u9+bw>z-A@qTIv&&NmAw++iET^PP$2mDWozV}Y*0YK_}<XOsec-Ld&G0j#P=xigq`CF4mL4=K0l3PsG8NhAbe^4JgW&_*tu$iXgcX+3#b@IoK|ghzjlHH>)=Xh<@%c=7rL?n601<r5&oQ1`}4PfEVZSif=t^aP!q2{)=@=?LXL-}2r;bG<qmEcS+r^?;6M$=!_^@?GH|1Aa2t2GGZ|+=HC3ao8VIUqRYGjFpK(xSk~Uv1iyyT`(3gxHg=@{x-ohB{_c*AkQeg4!u$SQ)m}TXoP<j9X4e*j%bd=<SmHz^o4-@$_V}@PU0mbnO|HV;W3v=-NO`GY^Ed7_z@g#xU7Go5V!pP(=7OzJDBbY<k!!KSe<QSn2CklDpXWOxSx;Qw8xARggHf^*t>I+X);;EE|bX?^i1BJt>ztI*7r6eRdA1ip0f}knu)L#;)H35g4C-YR`n@Kln@a*K9~6D;6r146jv4|0w6O>tEGr1oLoE~2G$SKerVr8dh%2O>6c;^jv$*VcwuwSKO=`PkfJ}9UKwyU<nvM39zeT6%`Le%`8=-2CWL7_dw;k$-WU$oPmj~*=?DjbplcR6RgBP*^e?5tw+=TFk_(c{!iFbHS=FGO8>V|R!sIV1Q@Kr<l!KPE+9sa3um)}hYC}k?_gK(97N{s%gwCg9p{oauAZ`0WgeR8Q<dRNjC(s%kMI9}<D0@uVcM1i{aQ3!9=h6Y$>|ATbJ3{amm{xM+LUpuX*w9nFo!K$!7bSw*Yy(J6)GL&xxYtFr>N8uj3jw{cEZiN?`hl&W@bu_DpL<Mnpv4IhkLrb^7m*p9Kj=6e#JPYVdvJ_BCABvT7l!GJCl3|B<`Ja7iPZ%Bj3u=xR2Q1@pwh5#>`_2^sY1lWJ_|GQ@IwM(f1MC;)lXU`3Wz(HlGt~aiGBZviILmFNN4>&?^u`!@<s9ID290!t@*hawT`p_Eca8g;uQn8&oKXGay~LHR&tGFL&voY`B^+~wnkAd+(^JF;K`E%xm@_d#k%A7T7*>E)$$oAD({g?M??y5twNzJ7BNFFR0<B(>-44d9{{;@o0aZ!|C0LlW#h{Ck~u$bNScLPMQJT?Z1|Nvne0%0cW)~lu=v#|rxs-`$dx8Q^GKA>l&TW9#czBqI9!r_4ijzkk%+t_IrkMCg`w3|CPVa0drU8kTLM~Q@f;^DwWG&EB(;KRDHLK_><{+8QN*1#ccr7zJi+1Cp+DOP27XPL-xc{F5PW2y^cr=45YrCcHzf4}?5?ErIRQXBUnV0CN?LnhlbNiLA|g_ZRYrwGU!eg0NG^AC-lf~hi9;onU*V<Ypct%Q?8<I}aXLLOR*L$3{1i&V-n2Ud>5WUl#^*U(x;K;Q|1(l<Jkp@Xc|{SdAi7OwM0fg6IsKvg>i$9)x*ay40}s{4zVlNTZ}Lv9rjBgZ9I78iCzWa-XipxEL%}FN;p179XZW%xp1CTj)@u7R;S<`aQWxei3MTqxJ0EjGH#5;ox_)7RBC6isIp+A!T`xpij$xC9=-jHds21IpSDUh*UaZE*cU)ggx&t4r1I{+Io<NgyYPm}z{W5@Y#z>z<p03G`L_cfO1Vw=Pt^o#LK2KsMZD$oug3(0qKQNw4x&{yoYO_5~AVy`z2H`tO#EWGRg$>J`u4Md-co>qW#NQ`TNJ|a9N)Fp^x=?+QM!`{@$|KdH%=B>tY&o6S6SFkbd_~a8X^SKVfY8L%fgX^*`Ig2F;$5wVz<5N6|G&~FX+b{k?g`lveS<RL`Xh$T6X|_H$=?DB)v6^zI>QYd#?$63Cg-83PRrBVGkVZXpZT=&CgP-jMGNylr}rc11%~0dn8t-VMo%*VbU`^Bp`HTDKmqgQ4&&&mi*_E3e*5Q9<PM?llHYgI#t=j@UJyvI3sawZbg^^}P}?*0x;>$z=VZa-(3~_e+gZo}KBRL=Ek;7rgf<7g>l-jN$(`g-_r*-kfXL(q3gq)ah5b*pNeB3sf`rG3<gx&Tfm|Tl!!$}#1Q=%pU+4&O8?-XJnLm8Yv&wyggXn%-`t|k=XfqO^xt(31<Z&gEA#N&WGShI%;y9aILrE%|bu<XrZF3JOiL!%e^p?oSimWFSSq^9-Q0`oB+BI~UBPTqqo&e1`M4k$5wIxEeI*Sra4+(;t<NwSA9@GI|5Xfh8VE}rJvbX&fC_kXNSvsjVq6wY$T@L@FD@l+=OXeOBCQj3w{kVh~eE*qOogD%84KU}DFcIpZL)a6#&hoSY&Diw>Wlj3din0hM@rJ8^+??8m`Q>?GXpgc|Mn996l=3*;`GAmG{pSTj>^L`pT7a><+xIBJEDQ^DI~X0rCbG`v&|f@4=&(Dl`>sB()CSw0ZHJ)m|H}=(0->jv`ao!`;D41l+<2SRwf}+;7kc}!Q~2#@|NBq94v1p{nAt!Q4MwABpyDG5{818km4VTK8k<%;_!B}`bEchyaH?<raKgP1J>3_z@rHL5A*@k{oJPIOUjGKDe>Z0nhiuCoXg_LrcE9fr&&_Zn030aS27r!P=1JBCQmY@$0!NK`*<X)&VejJ4<!da-H`Krj{lLOB3D4b0s!pC2S3YEFM79Ats2@#|p}i=-h=rake%PkQ_=x72babGLWhRH01SL1QPUK`v9`r$G(fl$G4Ck)bzmNq`@dV1bx%9VXq<+${9gd$^tW^5bsvLI|JnkO$>+9A;7KNh^nLt^y!Ke8v$ippmP|CF4L18NAhW7~)db-(0Vl<MU=fG+ycg8C6>+d6q5mpC4c43R@?Y_>Zib1khmSsM9ZIMLU0Vy569!A`l_g7|k<ye7V?!R;j%?shf+J|d<?Z4w0Bsj+ycv?n58*jlFNukn#Uj$4=MD)Vg<>yoQHnxTVaUek7A{bN+F@f`xQSuQr7k{WW8Ie&HBUn6y>rV!2{9~G%3*w$Zpx!f++IDXGl+4!GRB<8|^#Hjp)R+_0DMG(uBs+BH*YI?Hs5!Vhn+*a{&YVD5Rw07tBr`YkhXEl`@^0l|@_sdiEQHvc^USOno@EmIDuyXp#mV@pkNs{|eM^M)KAo~2xj|i4Nwx)H_bcL1EGE58NC?(*x|kQ>ZaO?Y+I*J`)V*O9Ofc&|imt-oS?<O##=(qgP<-jt4M2kR16HVXX54$Vhb#7xvc+HooTKUEt2UTkMta=S4icF7%EN(Cfx-D^xJOtepFV#DA_9zAvndR>o-GZt!K5lcVL^5Lqm&d-YsI9&cyo$jxT22?cawPVKA>6k2BE9@8$u(HK9InDNAQQP5T<cZJ)!d;7xv#>OE0yZiEdtdoPZ?1BdH?k2q5)TqS>8r*)bH3Eo^IRusBi%WZiJ@3M3btli3RS7k!dkxUouO5&bx0-Hip;GwPI*eQ2^^Nqp*&9~FV9F3+r99}u=plFH_3mD@R*FP)SpJ7Z)<HyCisU-U4*!;yhBvLxXbCwt$%w#VnL@0BJ?2M2L2yBsuE6D{LK>wW)0wY5EYUZNtYLu64e8U1$EEiQ^NnC@G?ik%yFcc%EfbVbU$3MItH4%C&tEJey624zVg$Gv+TL3A;#ju~{FN@VW8ag7rZ@X&WNUh3GT;5FP58%q@1Rdl*z1xgjRB=v=99dC2*RLD9CFG%Y_9r3VFlai+T+Q;Y+Ju2XL^u;zRdPO0)k3I4>+JX|-d6U5X$e7mOErjJ7Gt+#dQZEDQVC@Tj=~U0BL4{ij)q1y@d{xPk=um&XnIzJ^vBHSKL{tRk=IM)(W*?(n28hV$QdQQ51ghYO<+5pm{%^Wyh&E_uiYWY{jcaM4rWsfYX`um(?U0SbFNoQbyHVra-}Dh8(hu1}@60-busgns{Y(O@ZsgK(y<UPv(IyKqjeOtvc|{_u9{7T&d6LYv$-OqpC~$HV1*^*b^|-5<PlEDM_ZY;~R`5WM)L&#St9Oe$hlMTj0n@|`91Qd`#z3%S&;IDpEVpCb3q}u>YzDiP!m@sBnWB;i;nIjoR)ca>&sgLw;hNw<(j?>ZU~`?41(IvjPq=*PAe@R;!Oph=>t7)nV_B>EgG{0;ipN|aQDxgSa+Ek15q6b~3i}uqLFn~M*{NIwz!@gQIxeZWwfwUhK1(>#w^E-mzz5Rfk6hQ9G>h0pzRnjGAEzn~vA+VD!$*`uCN%B|c8q-9Oy>{h!bXvOi{U0+!M*sj-U!=59yU_1#qAGu?z=(~_zo7%dPKdf!1ELTj3C|C6~K;gAdJH@4>8kFTOM|PQXahDP`ETi-W-<p@$dv!#ke0VhNhyY!ZS#%uR?5)&a`Z`_$|($c%E=wi&Y!}ivBNveGfCJ(vbs!Lyf&J?7beKBen9~!e!~K$BrDuS@sfz^+M{@vK&7KZ<T!H8Xod&%)x~rlNpd}RPrGEHSyb*|0hs35pJz@O9gqb){FGJ(W0dtNVI471K>ky0q8uhkwO!R!6BH2pt=C@37)fO`7>M!rRQRPsL7j-qb91Q1;}z-$C%yWe>u&JY@*TNTXotU=K+>@kTBX(+qc`vYZZICr?1g~_PpVI6;@=jZKxc^5thi6A!U0Zr=L!LoK;dDQDf|qz+=;4qKdUV0DQ2Mw+p_ywvb4qG9jL%2n(Ho!7;7h-vl#AfAUB<tt)lI{+f+f2^|_2(kH<M+~o+6A6!5oxwIcm7F|Pxf(mtH8upum$UW#q5lJyrWm1-{Wlup2bbx@lB1IiN5>tzxunS7C5SZC33S4s|9W6_uC(r=cLJSaO3SQI4g=br|oe!-mUGpTW4-Li*Jg{dbXYYkC>|ca#&=X28{aLK!IqQ&$u!sv!yg5%hQAvA`=SJ)u+uR;BbFRe+XFwW`lTJ}K!dcJ;C@cOS9WF-dO9><wvY{DOXWn_rxN`){=#%u&lEFby(+$4XX|VKXJi+O?)7uIrQZ0y^KA7s*3L$Kv0n)(!Ad@0vNdXLKaL=;+;P3(<@2bU68aQ?pKzE0uTMz1~Pb^$*GbLW1ClmijtRep88{58o{Zl@~04|Fo=zEMG*pv{tUH}1`&90GwSq1uK)dm|brCdq{08X|T!KKwIAlhFyvYnhlvEa!S_Zo6gS_VO4`2Uv*BIt{|YUUhoWi$|L19EO5e@-0s3zCl^55O4K<#~z+AzGadHzR@GznHYHSOkoKkI5<XR1yw4A35rz+Q)ZO=qgQo;uaHLHu?rY1^1HxWwS1;EvbKg2K-=yJiP@T`j$id%$I2!)tG56Iw(7ej5k?Ey{krt`Zhu<7I^|Z0-lSt9RO_&!L_FdcI=psvMm+L{XQ2R*+Bqh(kx{5sLVRq=_2CtWIq*WAiVB|5eU;dCjaQH1B~X$_?SqfZM!B%Ddsh#&EMYJozP-bZ(vc!G(sU(|LwC9AFv|7)qs&?DQrO3ouNslm^20vt6wOGD4a16G4LPin<kn#nKMSoh^$Od%n2cD0f?SmGGj_(lx2oQSzNLiG+PRPXCSKoGS;NPXrNs7QOWh|so86OH-kG}4BgNAEiCA{Gos3~J=4i8id-squust{`xHCFLliNAkSgJee|Uj)uZ8$RmW<xM{9imfyXG>$dx*El153^BlT#{-dQ#zv!k1Mp8!fP!{E0V8CAm)r`lw#^wYcDX@|1z_U0-}^(X$R%#lxC`#*fk}Pa5PigZ?tiW&Z11)<?bo2vK)B^NzZXFE+$sD{!{Mg8+azj>9I4C{4P+fWtk4`8CJwto-hjTSG5qximiOd%sh$7@0A$6c$*YUB=kn{8>%8@^h~tDfN`Jpp10T9!?>iZ6j|{&Z@X=cxrf}sZTHj3T#1|f-2*hMF}8`NDxIc+M8Eqk<}2$90G6wo>OnCz}}_D+sc-*B1mPhpdtgkKiJ)$(rFKhJT{m#W2fe3C_ZY!FN$p$rC->VgVfC=9J79z!krFD62TIJ9<u7(PWh^fc`5w_0NWZWM)PddKquLua<S?<eaT})W1{##NP+F*SZ4RL06}`p$p_OSJl(O9!H27nbk<0jVTuP(<kJ5sG-$38WLaIJMX=mV7v$X>n@6AFCi#iT;Y<Ot9h_P@8kPlDBWM9Q-+x86PGoZlXe}%Y&-L`gjYO9|uJ&`^Mv67Klx122jmZQRZvP7e85ADvKtTph7~1E6vBXooP>#|uV`TKj4iLk+@%nK+&b=|k%u1=LFJHBNcc_Gs)aENTw1B2`ftLqb&==)Kq$@p<gbiPOpY;X1Fz<w*1D5IH(;+@uJg7;93qVy$MLlX|yl1<xmZ&m+RwqW4O|70TjuVwHEN%^1K9PrTTs4cINzkjLiY%qafz{dX4}YKbelB58FMQ|#J!&UsA>Fa1Se@a#lSEXGQnBt6<s{w?orT(xSW_JQdw;+*tuXPPgTg~6;}eC-zM*=eiR~(v`JS>Z2meltZ54xm+KSi+QXB?}qU`Q1e-k$`80BMy_9coBy`q|NpCJ>=CLlm`(@jd#^8gUC9xX>n>w+nRzHS$mlut?BE$WT?m1WYQWGK0UyP()Dt*A1jY2G_}%OW|Dw2wa6)Ng|Q`r+P%Z-+#Y?<?=Al*bhDp|qX`8`rN$W}`g@8yCQu)zj)vgB{j|R7)%kSItcy^{!p24Z2Jyl|JA}scrD7+FdN*6kDeM;|Q!)L=dWvqhkR_+@p-{XxcA2En>B9<DNp~gqxE;(3ib?`Wm(TJG*F!PfudiUVh7j<>+Bsn-YuscG4c`9=7ed2FD{}?FSMp_5AOIOW;KLs_7@j;R2y3=ZwVv7x`LQH5SJcN|zkfq<mpY|1!C6$v1ZuEdPIK$(uQjZd+>O?s_)9G~qg%?%_8?T(=&aLM^lxxj--AEMcU-PTk4GZnu|W%4oIVU6^2*T2<)bB99xF;rNXCZ>F8nxH%DC;<V)?THi4}T5PFjE?RL~i?aTXQUiZhl!yXNW{Vm9NcWEv9XX1<%tCY4`~CUoI|^Sv@I~aTq9n$6X^$Vn9g6>0W13(Pe;EVv9CO7bzNtGwh;>4<IN`~=L-N31!9KCc5x*V~vmiaISfg*<{c8l&E4(nDGb~5nZEjU;*+zn2W6hP(^m`Ltu6W0WrZ%2n4597H%MAY-G_2x;;QoMC=wtq|0$g+Q7A_U%?7aPwx&ddD8I2k?*}U>Tg$$c^F?*)?Hpl{%@zVr8K#-`s{te@Fph45Ye6_c|0T5YXmamkM2kup0izE=5QhuOJrb*?@sV_W9Z!ekt<A;ywXXde?1Qn2ZT*JbWT9oB@K;WT^7A2Z@{PbA=gCZ@y0C7GC_%yFV?~&9OM|GBEvnv)Qp;@NZ)AH8yM;#&K<;h-Sa*a)^8!clJU|$au@w<}L;9d~D#;HCoJU9N@S&j>{Q*BSZ`qpW29<*5O$y<`yF@(5cEsb=jZYXaE0B+UL0!AcGHzQ6YFjP}RHF$nrJ#G=Awr=1UB-5X)+juLyCEhCh{sHGZWX21MFM-y(6U)~wKEM_e!-u3KpT)L;QYEw*+TaSy<TxUE5KnGNAp`Mc2Z03eSldsnkq~-7N+_zDjtV4YUv(I}YP7@yiFwh^^D&S!jiP($r02JQ59$veG`$xUml`A7f!>jey>xRVF_WLw^5?bzoYb{-%f&B0D}j@YSDwSM4=7*i-O(gg$JpBF7gij(7DzK#?yadZCJ@(N3EcXR2r{yK{>e8RXSdM>z5#H1Oktw;_GcO8MmQP=cI?^$x^7S|U|n)p;JSM9U&54GkC(52;-AA?I!r!LE?fZTY$SL^v)aw>Mt~k>;z#4pSIFN^pUNyl8Sc_9gqQkSj<bn3uy@&idTYF5++n=uv;-K`tYzS`f4m7V)S?4}0Tr$kA;D*axUY=r!=(8a0;(B{#2oekuIYrfqAKnRA$C|bYcdEr|EWZciZW*gO?^uuWofI4DI?k|icY!(Vw56o6SH}w%+6k6_U3hTG3^O~vHh>8(+^rFuB^)0<92$k`ZuzMKcH2F$t1!nAn_%~J~n9lQGdfAJUfBZZ^N~|DzL!-*s=!DGwTd_mss<GF+bQ^ktsY2Tkg$bP*#HK8F3m&`U;*k#-9&R-(eibbg&G($6DhhY=0+tAcBmwvcHGD-ZYx)sm4*K6ZnG6i58^k6k^K}Ib!qa7~9;(_S|qbhNzZTQOl6IVE#f^faHr?dnifN`p2dCWn0c;Qy{+QhIn{iDSUi6Yv%;WD!N2SL{w;$Z?<ZxY66)8zcK{eAza!GXj~G*9$bZ1!9fT^RqWN$9#I7-Bb0A*szb>k1Ni67GMtF9AG#4Q3HlyX9o2uW$>Ga)7P>CULOCqm)0gXVY(?>-j@+|ai=)qKjr)C=Nvz#=aAZwelq}lFDSmW9Y;2h_PH!`O(&K=I_W{zvvk5y2JL3<2p8%Y-c7^Aq389x!dhCzlASP(9;aI;NW5+|^;NmITggoD99+%f?2ssaF8)sHj(VCh@{pB75Pk7S^aWdr+yzDG$Vj@e%nd0_QkZ)@Y)NedthIiY!YxmJ-De<KYFwokhH=nrO7>d0pkzVvVTfnFJndk#{(@>#h=*OQ=EFQJJ#P&o~-d|po_j5`F5V#uegc`JGmisD)%QT`tP)<i()qi&XK+Km~`U!cHAf@N%wA#K@pBPhH-TO<1_qKGMm+P)-O<W7C%K&ObkPJ5vlhXln{jP@sWGN`6c#!_z%{C~&0RE%t*w0sw=?eI){V$TEOft!oQqtd>_Puml003A4hXb|%pa97LnQ#3&TT_$i?hpY(!vNEOGonB<^4)q@RXe}`Jy-qr&$`;p-K^+s^`-O2zwVIxG5dS$zK<2R`F^{nja_@hbaLVg5*83q_0d=p^Hdnn`?8L1_uX-diF(*IrrV0U9i-PwYmRnt$4D&JG}75^yW!NOfQqHaIzA#QVg;-axR}gDn`9jXLTWh}ij|@HWfECa`o%Ma&`?-MRhc9UCEL7H<sp^oVvkc#VCyHz4^Beum4FXbd;4kr_NzyYrm6hC?c4docFDbMUweN`e$J)4ckShLtufvmjYSrWcz9Aun0q^&Us0Vp=l;)i{!{1o{@Zirrw`k6*;+sLZ*3J>m)rNg-N$6M#SBNzm(AYL^?TdoN7wdOb6=`!&8!YHi+NOu1RM}5K?q2O&&hVb*5}-{&D7RyPjAf5W%kq7(&2OeYkvOf?)G!X&ROw&>lPf%=yX?E({Cjt`QDJ4%BP@8#1i8KiWHsAW<56T=`aTiFeq8rGGj!ex-Mh*ncYUqBVE_kGHq#FI7rLvBWX&=J{v0esIbYhY$OszE0YC;70Og<RdB;ch?RIc1W-QcIzb6^IvYABod6dV0UfIoSrQ;HT>)Wmr2(`SsXQ8@3&T2c)rA^xS(rrvi2xJ}rAiM7#1;e0=D`DufeKIe+j~0a9RF)>z1NjnuX~*N{+yd<zwUUAhioX$feWhbIn%9k_r3!ddhf03Q|;bw$~9g2paF%mK@d`jSk(tx2?0Q~EOo#+kl~C-C{!@kPbmUTMR>y11_PlMmxDE+I84#*g|U;V`ariI4VDS_b9A|Mvu(V>lf7HBlwx5b8CQ4r!q$VuHl3|bd5GS1(|${mI3$c%Hw#WH6%84f)rbKg3OF1Engs_kDG^d4R4ydUhP_=~zgG&!vM`U3NxE9E3)9j;L+3Slmtw}&rkyOSB`HM$V3q~C5LAgU#Sn-98`ot?DA@k#907=Cy!7~IsiFY@AOR3i0I-7;-hmkwzmpWccW{gug+4%Y2A>qPA+>u5wdJ+?JThP~jom-TQ{lb+l0aTum6q`4y_ty2tH3VHJGl0eQ**QtxG&-0_M)i)wMK}qOeo*?;s>Do^wGU~T9T5Uto-wGGKDUFaz7}F%eih&;BL!D<Yk0KKqwJLH3>q)58Yo+>JWmc$Kzv-U;}zav(7!bEJI~|)5gAqFTm6%DBXgn>Z_|0F$@hiL+U2wj*hePwL`v3cmeML>Y~dMK_J!<{7u*k8jdf1GYwBrI`?ovgwDe&BLjrwlJVcOJZK3dpy-6h$%VLn5ryWmygkA)&l=fhm4^MzfPtwHXP<8}vup}C8@l13U!I%@QHisSq8HD)+Uci3#ew+p0A-<M+v#yr75r^>;)K*>H~u47lVVGu(=VpugqnkON@O{sd14ZQytNGmE#-1fMPI1xVqL@ib}EFs<Z-BmG_%`gbU0m<Sh`OFLpc^?hiNSth%cUiLU~{{?O-H*er<2@@cH^fNfF>$b*mhae<mA|7jTUK0W#c$_IwkLwyNTU6t6QCBdst-;~#J-xCRa{lhb6>zcYp6Wv5+|^nYE^b?-^L>w^wVuGq=8l1T^jXuDSBS!|X022|*;2gL+7O3_EPvc8~@O6EzF651SKRwmk3Zq*2mP<?OwuGGPG)9YpuNuF3;7cwaXcTX{(JJK<3fConl*Okv4VNSN2dg<t)G>$M_HeOI0B6L~XgH_adI&Qt;ApyrRne)8Y<M}<R_0s3S7kRkF5ZwII7ul{4sjXFK(J0yhl9VYMC1`X&8%=r<BcyS0XB4-eAKAirMJV+Q=4d2DpqDR~5S^2TLiawQfnX@xKM8=mqA;eiXAXN6KJg7e%(VSWDL1*-pvWv#Q<R|{-PydjR3WJ-FdO~YW<nq;3Vi6h)up>OxmQK9rr=s^AyaroY=kGuET^xiG1>{BhrIVcJ56gP<G~Xd!V)W7CoCL&n+;nI9+1l+5p}(d+g-`ciq4Zcj*4Rd_2}-@2jG1Hcz+znFuSU;e@E4pS}zm~YYrq+7Fkfxg{d}?H^w^2SB1`ve2rtj<gDn3F*pV*lU+bSLo7G#7*bB(S^nz;n;U`RadV0Xt7Vq1-VK7^(+!6n0kr`<%c!?~Z*m=rstC~uEPVpBxv$ym;yy*8B|xUpB_4T>iIhI0{=WAd`|xCS;IT8a88((!xx&Iwp!HnF(7vADGnY<$XO-lG-A&v~WG_0_UXTl(9t#Idqs>Pl=M1HboeRcevstWK7@jX)YHzZK(AZB13+N)3eVI`J1)3S{At?qts^lbe=&$nPQ%S7wg=}!+B3(WKk=X2LL58gWHGzyK40HHu`XZN)VuE^HcgG<hJ<Hqzt0N&-r0vN0BXd2flz=FkDf5a#=?;iQd5tscRCum!6}>S3fw5esV3el^?|yTR`=&H0GU7>97Jh?_<^EyL5ctdkQGsx40Ot@UN>>29ydu2b88GHs-qf{mM10Unx&wkC$mH_Azi+zp2MX0|Schc?J1WotAQkY#n4R;#XN}u64Z$CYxEg#7+bzgFNR_w@q@cIBSb#*;l3lXsQ-$Iq5tY&!uz^)jLXNzh^|K|sYk>eQK$_rlje|tv*DB++1;RiiejO=~)%C2bb(QoXxm>T#O(9|0zWnCUMh8<VP=ln$u4)-`_oGcr{{WW`ZRfbx4aA{giF&30C)U8CB6y|F>6LgstKQL$Ypw_XjAu<ux$i%9vnIl*89%+ChdYy<W`t*qnbMFN24J^VZ3<($EYo-lrHawuSGaxj?JwYUllr%R>AtH3%}09VQS=<C1}R_i$7~Sp5>|li3Ki`J-NDyP0$;AP$%Nz~e6HAndnhh|z92PESod~$z&!XuAx^zR-5|wL56qOH#vR>H9+7Kz<U<|oEhY<W#KE&zc7BK+<f>X!2|dM=Ok@|K0XA;2+>Mg{2uM<B>;`NiiR8R|OA)j_;cgwMPCN*A3I-6*O}n%0OecNF%mKiib`mdnt$p)~2CYZb%fMW4`j(y0LB&GJLjZEoz7I>q^w*jCa@&`~soD}>81TOD=K-I~Vp5&|y~A-fPcZmhqY%@HB^p&t(<^jdWtZ=**xyW8WfHcZ+v|fD;gYBpsWkc@&QN{=PEp`z3c&?45O9=lugM!$z867_zX0f16$Z%S$Bj~_%Gx;OJw|eP1J5MKrKOaZd4<+u*}q_yr?T9})S8jSrYzmeK-82_IUxX~_^AcBHvseS<NxAamj6XtA+9Vfu3tdlf1G@YKK5xZjV7GlB;>FL1pZ0+KhA`;CuW=C(AK}pq@#qfW&RUHx&^BXtPn=<z)))8&NggB4OE5(NvYCZnrJ~IUlN^wsVLO~B}>-V>fYiq6{$*YAAFKc8k|mEGzA2R6QKs7;<s@&XXxBBsNvNXclsYqqUgUxx8!u~pb2WY7$y<1LOvH53tKA(7i>sjJuLw-n#$H{c<5VCZ~=9(+h}ips4?u0nEXpa5SCyTbg8r&0p9{R$wUPX_9shL$KaNNAw;kHCT93kv9~3elyH(UB+pHM$;Xl4V=BT-rtf^1==ygv{v_Qk`>Gha%u7wWyPAN9YI6DJ@2Kq6k`6vjC_O}+<LsAxJS}{c5kqNC%jrMTt-2!uDQD-F9X9ac=npv9Yi*CcEdPyh8YdXa=AJanFt3iX&*%GFr{>}yU`C&7`BQ~585oh1p5^8>*v0>SEFSZSKDIXqN9Kd*gw!OTN7Nu)s3KxY_fO}x;1v4EF7DSF>K+O~2glWVl%x<K!1N6wvbp@*0TLr^FFOa`3M&m{j!G?TMki{0qwAkd>RS0HSE<RY`4L#4lvA#47Qv$Yu(7;qXaVN@>gtc$oi%9CqqF28WV&P73fvUM+~RT56KWMkw!bP0wf$M-NxLw*)Ct8=_)BK<Zbqhsv8-O0PnARbA-=Q?dEFNmiS0ZhnhAEh5k)P}J04V<`66SAQf)tg37PY06^76wrq-E%rnUpEQ5#-S3LqvoyD6VrYV(JBQh@6pPwm{~Q@bSxs-2V%Lx83KjI2VxC)+e^eK7ZjOEr#pyRp^c`GmuVKS4IIPx#b^UJNl1moF2En}q#QHn^mQZ+y}l(kkjVG+qso2<s5ZNi4df6&|s6vq>qly<O*x_R!QbGy|T;$1CmofM4KwqD)aFkqiiZD4ip9bMSEs39h}D9?i1o6HFdrz3pm|8b6_h-BzZX28-ZqXJww7^_usWwLPwxa;_a??&>&}itGbu7!t#Jbe>DP379=H?ll;h@IPgJC;T}=@@8zX;?VHRfAPc{M;lc#EwhqNq#lV22v*P~shW{dp|GQM+4s;c+Qu+GiUUa$C7~Z&%ZV7x$qOPaa9e?uhP<ajPvA;Pm@MQvAaJTdU93UZm`nTbvQB(N5JVeFzgc-{SClgTxl8dl>dtZ|ksdVO)#@-8ULxUT2I7MpnBA|LdTPYs(%n)N3WVsBAET*BtILV19Ad6dGWg}i?s@#XX#>n1T|5?;EUVQTGprT#NlV_im_V-L;BWj#bYza(7O6DZ#@KZP4U_<bL$Hy^%?7PwZPBfcYf4|h1)^}FyrCh}iLJPg-Q9=giWPhY0~P0i>`R~!7dphzi4W+iwPRB%Sf^#TkeyC<MwwrxTEfs4c->E{2w!YR;j_;yTv2k6!Ut$B19yZWt$J6Q_VvV{6cQjF(*&>2X_t)D`c(?863CfVKAf9@a3jfH`>}5KksH(F>sRvNX2~6Q|3AHtn}Tj0l5#KocCk%_${Dc{Kj(oiZji`TN-zc{QpdPtOxk`3F+9Xx{h!o5uZAF-hiKQvx|A#_ITZS$LRIi&X_PLv5H(jKD!9uDoM*13_KRP8*SIbTv+CS<scU?3{#KXvt~YQD1bxXBh@?^ZIRVXrPvMdULx<8R6b{HmZG!mX1cE5(zJ`gXEEP<~;&D|0?C>42P3T6W$Q6t>vqCejJ%<J-yMa<ru+9t8qY!a7-TwKP^_$7ddfevbd)E{O@;{(&46=eG6?Y`c0EJu6b;VGl%4=qcg`sEEiv;R)I49p`=+^R{OS#(Rl7RN$pG+vJ@7cvFlZZi3yHnq@nyV(gk;MvWBM}wJ+73hlg$8xCu=eAp<pKV10KfM<(<piwT*xrUf9)E&do@evdzb)~Rvf4WXNqTylaQD>f1oeTqa8$2o&X&J8xN?+h5)f+*nLjUt_7+ROg|`=4ObCxy>O?D;HsmP7Ph%xz$YO?Pj|&l_)bD#1NRk|^fFJ%Z2Xke_5hs;`QSpb<EG@(-JyUmvkJU)H)&{#J{~AD1r0hPekc}{J<T3>gkP!C7zv`SzmJiuwg|zg+t)Mb=|ny(Zw@8Ct#vZ0cOf(;IJ77j1~g*MYZz1d<a#Q}len9=KHm^T445<h={D=33h+_gYD3n<(E<JVz%p)A{NkQ0nu%Q4GiD?_%<F$I^O2PAA1D1s%4KX*1L<E!A@)b@KdPSi9k#T>t~lokAdH9@lJT^P8iLqY>ZL!sG2Zblli$>X0#kWr^^KJ9@^t((;H&C@CsAz&2Bn;z)bsO?X*4Gs(h;Ui+4SrXOe?fV0G*6ze5FV%E(a~`Q?E0a-d=MHEZ{VM4X8YrUG18tAENT#SpK+4SDL0HroUIyi9U&==_qJ9Y#QVmt3B5;TBzfPJHre?icaIEdfyd-U=(k*?C<uUw%9TCQh6${*ZY;<2v12w@m<|wD2b?Ize(*W#=ejU#w<Gx=gAT!=HRMGE%}LmzDc=!C;OI!e#38Z+`hNWQ5TaW+T2A94hf#DI=;XWqMvB@RUti#3aICsf$2ZK1u5y`Sx${{tOAfW$|w1{S9Y)#LHzgk%c{>WD&Kej2-&?@a_KQDk51PePFSpeK7F$Yw`EA_SrKj)Mo{{&>PD+cn!<b`_&;251f;-J?35f*O!lIVFKx=oOq7&QtYv#tv=jGg0>T#;HX)-ldK5tTF;{R;Ar1ZX|8mDc$2Do5m;ve>hqxwXqc$a1S|US|nVsI-=}aHKgGMZ(gUO7=2^1GfhRwL}B2}o9y`;_n(m+{c)Mo1)s0ACWAdd(5qjuoV$OI`jFjuoxdC`?d5QcW~v;Yd|qzUAEQk~mD9UxoZ{#Qm-d+(t&!iT9IsCp{S85WDDf$ERmG>b}|5IhmZ>*OxzF#E~94EIN9{*{JqQG_=6^igyI<m=qS(d@-f3-^AJ35DH5!-eyjm<DC6NA99Qf?8}0Jb`qROi9I_{&kxkf$g{hRvE=2)NHjOks%TxePZ#odqkY9JB%g(B-f3RaTEWuY`}^}59>_T;*bqoq4riN^t@V*#N^KM&`lnIM1IBI7z!^s@dut%a*>n>j)Q~aC5TI>&D`Hs!iBo_m2-Fsj_Qy+8cIx)S_v@+lca8(!Z8aqLRmtqCPqrRJzr~|W-G^cW~v{5HLLiUd0;JXdoW2b#g|s@q4z$x<GC(evt)e+i$%}7|NiAnFzW%j2DziNm*moLO;CcxCdabxsF<jYRtzQO+(Z-c09}!4J+tBm;#~fr)}2Lf`=W0;L-Y%;XJzn*Z1N*jkFRe^epW!n%1(yIWN|aISC@9b6|;eiSeC4A7sF+^SXgZtXr3#T>QA_;*WrS?+84#4(O*b=yiggsF0jg@sE}YkwSamXx&J%e?c=1q(gjd+<{8$Y`gx0W<YiS9s=T5Mx8^mWy?|<x?Xog`<D$E(>6ENneWwR;Me4;tjDYTAhaYV3KMe$$(S29gkL7sMg<SosWBZpM@R7wZJ(a4Ez!h)AHE*U#G?Xf{;a`yi&cnzRiD&>gU2{(tuIy8v7evcW7PbxPdda`0;ESaNF158Y1RS-4#kh<Lw8_ty9XKrVi$;j;wt9B-E0CcEF2NoylTx1))q@>wbc~lf6oBP9;&6$K5Zo7VZI!<=)^KD<T2x0YoV%Fg=OxZ$gPU|q)_zZR<4w-mLM!3$pJjq?#)>c3KcJqk=tloa3Y2U9#!s>H50-ezC>U=**KI~`@!#T9pUa0-iAKYDeb_a*lvmZwAP0I_T3DjTVCht$HI0Kd01bRGt7dSfs;_r)oDB&uStUgOn@l|)Z-D`l36nD9L7Q%R<O?gdy%-!yYCEyIxIDtsB<7T46_X?9Fo1<^TR*?2YO+Ci7jR8L#&V>F(pZ*lD9M&<@0_NfG_lyy!N!iugsI^c9!AFL>L_XOXhehZdbe6P-{s?nkHQep%vfT?9Ozu`j5rSz`&^Hb+zdz(pxV;g^uN-?C|%LzQN5QPZbajDxT1;6inOQzO-KS^X~foLIn)tg@n1r|{N>;#r!{y}fs$z4bzzUeQ%WNOq6s?YPIbH6Ac)1#YZgtSWjEo^^ZzJ@jUmAT|C)DTxi=pl7QEz82>hDs0i!!4k2msBM^XjG50G^<_t8K(Tg$ucSJpUEYwCj|r40>XFjS=g1IYOxz-iz!9T9&%y9cn}pwPxq%Zl5H=82C+F3FCBg~;)5s;+sKVp~;oU$%zy?s*8~O53;?_h7H-eu16xIBuJ}JIwBF_LP5(@$vz3Bw|iuRpY@;mn2wthYTwb7&}-kVfC&6)JV!z721gx5QBSOJv*^vV7Z@6Y;aYJWkm4yb^l@QIirF{sJ>sFvo11Qp#}HN>oz8+!y4Qm?JQqJy5MdEa<B|ZejlifmUC9+@xDYY4I_Hw8P14(Ux`%ljW_4&sILPaxHG(0<4pn_2WGb^=#wXwD_Xd%HZ0u-q3bjqd4w*HEET!^%?`uvTBBFJ(GtPls+Nvp;9>D$P_7*<SaFK?8t41reIbffmje$viYTT!s8O9MtSDJIyZ)*;=wR7AAJy9m{r+<pjfmzHRec-WZN_ZS7uV-PwGp`M*j#0U>0#D)pXw^bMT1Yw4mD23_t+_P#E}O=LBmS&7f3dviIU)vum|2t(+hKe^Vf<?ra3|?>;S?2#@ypS%y07pAUDoJ+UUp)U%7Fd<Ri`#t_@z(18zRr)`m?p2-xgTA*Hht9aa8_prM%g?NeFqsVEy|RZ>QsRU*mdWFVlXI&6~je7sQ~pfPq?aT%Zi6usX+2C3UNsT&<v&LB7xV)7y;yV<H~(9lx*4Ked+G-CyK(1}JN2>?RzFpq7A!(`&zGi)JTBWWIy;;zY92Jr0dDy+NRP}RUYo$?786z+Z1aNm}VqI~MkEm_vOGCLY*hxzkO-Vy01tAuQmDB|mi&ceR<-F#VNGB3zMf$s>43)NL`&-G+6Vl1&03&<squsfkH0T+Bq6XItDu%;d{AX^ns)HUvx(D_fJ_ZQV6FC&TQuu?TBy)C0n{1Vg4Hq-}rlH3bm%D<@Tf)~+R;6_arAfip#yh;EZYOje56s~a6jsxy*D3Imat+u+zNnn%?vn2scvICkLRWnDxZicE2XnW>M<NVaOhc5Z$Cl4mcgPvCZUt`-g+k~#QwGjuSF+E|TT~%J?UcM#V4-b&tJCn>vZ<&ZFzC`;gilRVp-3%K86$3H@-3=GAvt(z9e)uBQB}!6;!+LP|kBAl0E9j(7YG>nt1%xh&0wR%!2O^OXGzuIX88W7&b}OF_j!K1eS-1!f9z-la5F+may|>fXt5Fjwn^dsuQdv~il<u;V441KQF&xz(6E0ULX3i7w)GckU)lk_p=8Z+)RTgyBCgNNAoUmH-OUK|PMXVJpNL00UI#+19RyR?Wn=yV=iVKR2)-P6|Fx^DDg>Fuj!z>_N>y@Ed_o*KeB#nBc(NIbh%4g~Dm43dXknr)bYw-1Zj$ONd5tB{js2bI$lT@|x(1`CmCg%ZJ4@d+6oXdnuy)f={C{$+0%*)bEN0EVtqXOL0$2#eLur2Kci%5(_tS57cn3N)sNF)-mU_nJB@=-5X?1#ei`D93VL+@6BZf}X%k(ii#<)fiYj%bR=fsSx8HxV;VCXDz?<gU2j?KT2JprPvv%ndjmyQPTjvYA0ZfgL3#{Qzn6d7t?B9ANY*LF4;>--rPyAW;#a;3Mc*V4(y&(*aNb3#X%@yhnlwU@la?w;VR$7S0}f0URA4>W>3<cfhQG=yKzL9OUl}4M)Q%#@8J^1Q@6Q!-)sTR5VzaKw*H)%RmUGJKPBt7`!F&5MY6U#q{C${EXef1`f~&S)zPTGnYBxhG2sV^2O)T1PYL$`<%W25Tz4kQ?9^-_o<uH)lLXD60uQ=L@YR9gDC=>((8tCK8{ebq%ih#?&%RepY+Xtj~UWPBg5|){~7v}FaPOJ>HH$oo-E_DQ|@=z-QN+;C%-+$kFIe^+WpLwPWsPX!lsj7`=nID_#R}+-Yq-6_YFG|>BkwLGh`|Gb!3OLDYti&JU8-avp<J4emkB2{xrHj)_^`{`lt~oCMIA|pFfu?MUEc&epE^lr=8hf|6`_3pN7=YkH-F%4!`He>HJOK*&X(K!zm|~8!2UHc+vOfY{?Wx2q8B&Mzi$A=a#bLj2>I#+SxJoH)TngO342te>>%u*JSF=-%Z)2^!Atkpm!p58vVZ?ck{b<#Bg{^=6Blt=9B?)A-lj1o6lJ@b=2;I&FnI;2{IgG$m~JLFFNQZvxCw3gVt=h4(a#%hV((_c?x0enjMHzehsNALk4?{6M2F!I?Afs9`iwJ9Y&@o`e9_ZAcQ%CGeQ_EAjZ3)xj08DQ79R&DX2EqW-~>LWpW&jqts$UG^J3)dfkLJ*t3q9keGW-vBSb95|ft^_Hz@nD7|NqBYwizb9*ungZyznGAN~_Jz*8z@yh8Le9M}$jZ{Ro#OorrbTI1Q_r3A-DVh|BW1;gQp&irVY1`P_NdAA2F{Xea^&rpEaE%7l6hsBxLvv#aWYwVtLsm;XmB&-HP=_oINkW(wsye*xst#4iq1qEh(&?zWGOZq4u`N`o1R<r8W5?(CoOj9>sYi~|ndg4w=Re<s6iV97RL16>^1rA5{3zk055k|2OA*K)Vbh*GV<o=B$PdzX86W@82zBQ<8G8IDF+e60Hc@NpGz$cRn5I-K>p)E=4UxHMo!6|n0I3%0?eb2R$>cPs9U$7aW>FIR@77i0i}eD-L)VbEjKv2jr{IF74x?J8Sr!G^yINJ?Xk6uJ5V}eo9aHUqG{@tZy^mJ7ATdcmWHasbf0$Iu`8>k)s7-XS_tuM5#2Sb|wk!&$+F=3>2B2A1ANB*H`LcChx2Utl+?rIAuzqZ9q^xYSgPD~#4+_ZI222z`T#wFH7{7@+9+S67B$`|#`Uv-lD!bit<2D6R-cdGD`>DN(Jl@><CO1f7H(`p;W<Kj(0a1YLt;~mt-{SP>HB&zwP?lOd8dxus2A2$sq5%3ps5H^^wF^=CT=jEZ86D`Lf<hl1jQar*_;!v>=T3?vu%2ytoZNv#HcV2;B$?*`k-50o?{rx0sK6$Z2t+Csnd&4`0aZ7#Xh2~hB`9IQ`)exllH%Y!el2M%c~L@^NSN7kel9Wq_9ROp4B<h&ySRFAxUHFqn^>9AMZ4G-v1JTnGo#%YMJ63sM1v&&r3qnH!!%u{=qQUiISLVy$;lkE7isUb!Pu0~o56N8?u35>_0lTVNS_E7)@&_<)uzG?+Z&cQ#5(fm=RIofG3XwQs_u*trjAA%M3e+WX&^C4-%YKy$-+ulMxjtdm`bz~B#deqNT}+uq@#%_(!`D?Ry0u|q!DI<2_{=X8f_(67zKicIMDU7&_Yp%2a%{!wO-Gv7j+z;@iMxtV%9Qa?Sh0R3_%#b+HMz`O71wa5SLnl6_h~*B2^K|GgXqQm|*N&bGe8_A|`qg0;x<xL$_9)#a8VHkH=MAHx9^Ek!!=SM6J?577NMRkcC0ATHWbQ)Ok1{(A4qtGKvH7L|8p4q=EoZA`u4lRw96!p;Njjl|!NKY7ijGFMpSZF%6YOW$zx(#5m2pS$4H+!$>2_V|o6&vOJX4*hj<k+Ae#a_t1eP7HYd-+E7W5V0B24V3DSFL1AbTnjN-#c$jH*lbP7#wx0<A$W#*QIqU?I6~sUi*$lBBYpbgag6c4lNR_q~Qe`t)s*7EFwY@spRaFpU7hF&+4weh1Rx!%zusSGKtd+fR7m&)u7=;TQ)qEWtArFf~8#T<j)o~t1!oaw=pehVC6biAbHjk?@iA5SYii9yLhD^2A)aj@=%5(|oJ4^ci=I62Y`RBCqyeeX(t+dKxNu%XZaVi$0YQ-r%$9aeWp^`2jR2U#U$1cq+4%HZyE?Ow=eO)mi>;;6y0AXs%nL-t185J`XFQY2V`?fYycPV{Rqp|zBj~xetfmpVJ3`)J)z1#0O*W=_eesk!$)DF%n%BAAcR-|m+Z6Mr+bD)K6M%%mDU~G97s>5QL_*pW1o8CJ@uA5QYlEw$zXI_toSsqx+Ol@PCq)qkW>Q-#S$17XyKr&33;S8}{o>0es-ZV1ruYBvS7e<=BUAjO0_b4V6LKuYJ7Q1w|I963tXK}cMF*~N#h6W8+#rATMs3`Cm#x4d(mG4c`NkXk8-M2xYIhj0}kQXv{sc7(~AnbJCHI3^M5$xYDPM$7)Yt?ISE3_5D6tJH!9R|DFWK!yM=z?_oL8tHAKY5COGHyTZc;fdqe^7M#u3Azh3REvB0VSpc?KA&ECczVYVFBOG*u+SqU-n?7M9`C*iAKv9^g?>vkE~gT%@${>aA`A=96e*A&%&nM5PG~UM<!Jp3$hat6b~$DtD#XzDv5;uu|~FFBVTydKc2YVPdH6esM0Y_(@#ot4bwDHNQnI)yqMVLit)fzs7gIRyeF<z!{&pAJy|`<f>yiPUeo7l<cRZJj<Ae(J2Yd{H8_A~wrrdAC@X@3U>FsG5P%8AR69^G5QbeC8&%Z9s2W{duqJ`lO-vC^1SRO81Nk2P!PzXoqf-`hhTWJ(KV*MMobfRZBbkGS99pj&xXHqxMQ()bG#P9~uc&6|&2gCcX}6On@%qEgktLi_h7pj)$(&9}JEFTKn9lb+I<nP|J)4u=W$Xx_cu6M`O%W$_PPmdEq<}B3!;bU4`Pe_DlSwfjZ%mLeaZpTjV=r=~pymU5J{e?5v{yWoa(zbG^S9+bl%Uw?8y94V#c?<c192FNMgYsygX_Tq5@{g}LO>oy@l5=w`qK{(rl<W6?8R=826`2OR*1&lAFPE`?9m9$BVitmy$BD+pR(2Kc`WEf$dK{i>yGeUbj%gxUg4u=>L>H*KqkgE9Tv-wLB)rS@g@t4OJy0<c2o!igA|!yL#D3my;c&ll7GOppki6IV3$&C)d?op2E@HlmPb8wCi~~mBF*+_kvcU0XJx^U>|R6WOMAwtr`WN&K(-{KrfbNqUBg?$G?zwM1ur6Jmq`W5d9u|kxj9lQf6{lx<Sv^f<{#fO_CZ-0OlJ!cf#gGIKLSN_hKO7#Dj3z&h>rVHhGi?Dyb9D7)GDZA7GoC4M>TU{+wpLCs;9*1FbL&Rb=V9GftVm38(LPYXTvFVYGfl2*28Bv+y#d9lpJUBWOzI%E=aK8qg1J|9<gW{gCkPRkVqbl(a6);u%iv#X&F48PR2yt2@Q)h+N{W;siam%q)MGQBo%_m8mhiwh;h|M?D>mK-#>rWMjjQkEEY@L$?{rY70b;b$>OMb!^FWGy24x$FsuSq2*&bI4O3Mt1Br;LzFH$pRav7<g{iJavOpqG?KncIFQ}v!>Mfc9008s=(?9?m8WPAP0&z4LOOhZDL_c(*Nz@7u<>NRVkU~5Kp$sI-Kr%uA0|FR8005{HSdeu?z>q>`m&>mDc=Jz&irk*D`aIG$Iy#VU4@PkCga*P3(_|e%LTL8Q-uXy8d}?s%O=L2Tj1ou<g-G%U)Bi4Va^B#Szz*H8O!8d%956`7C|`Y3bSfJr3(hjOfmc=I5K9#+sVBVmdBTU%veo91f%dwzAUx9CvBp`{)7$CX;b*``<oL#rN;AkXRSgBKKRafCRHK4LTyU!_99z_mFbI{nONG!OPXJ#M<QV~f%`kReoYpmt<WVE@)x7j$$*)u7UyhOs*^SA?)U%9>y2_0YeZx|k^a3o7X>lVa7$=K=!U6hn>i2p74Xnp8AFXx61{v-A+QvY-iH^`L+{iH(lu{aOPSFPL?{<L!Q~X}#g1e1O9~SSGyd4nidugUcyM(U0g|jo2L<%ljI~v^G?SKn5KaG^maLU3jC6us4KZmVDzCZYL_Xs@uU;g7vqJe@#TbLfW8=ijR>i;7MF^o6|68&r(y(HKLw|J%Z0i(+Hg?6lw2f%^}LH*9LK`7G;tnoI`)C4Ee`k}nUG^v6YyO%pu5Y&IAvCX;|u`nZ53vu+E%3~UCw6uBG9TYG4nEuaJGpuFC$kf6(YrjsyWbzoF-0U5ry7)?%g@I6<5=HZqx+eyWmc^a46o>j$F>MB|!8j*4%q>Fbx0JPoVdz;X5imQeSchH(%z`t68R~;(s7VXeILL=E@gVVFsIC%J?cTCxf~?~mSWRKs{eeMx*5UqwZ0447vs@~hyd|C@@{3XfD<fBD_5iCZV+aCQ&u_TkVs_D|+9_=Sy?qibci^Hm!T9GmKC+XMa{(639k8$>PNKN?iq7)#6|EbwqWWQRHX;2!EES+rSnk{khX33Z-Y2v*pF50{c7l6El5E&JzK8Ol4oIkmbv_&p7X`BgQviy}pSNlh>GWFKA`VvR$g88627_XtpcEo=9u62Lkv<F}GLAGpkhS{(;HGD)1|i(N=>@G!yM&eLyAnKIcu1MyMFIg#=XI7NO$>krmhU$ts9wO^N3VBiqAc7H+vIiV?6*N51s!j*FI^lyTaOTMD1NomwWyt9wb1BQ)3`W=O<SGflVspQq*cfy1@E222S8|3%E9<@acj*cHsoaFu!X|8LsqEjRIPL5Lx>T?P3iSjvWu^Ob#_`kdO5tH&x0Eiv6&x36Xo2{k{XNRjwh`xZ9l_D7(9_n<d#$$!wE3g2Ccb@u?d_JMU^W`QT-M8%@2Q5YmMxbV1oO^tTYW>#6(mYp-i5mHzdc2U4j7>=dwm)<WsLNlyFcwZK@~B6&C*DjIiX0$mr|jlCD&^dJ(bWmu;#fyO_%!-C8lICrY;5;9rI6Q`?AaM$qYRQP!G}Ee6o6C$&wB@53uWAf<<5gQX;#Yl<`Z7^B0q>fs>RRf4j!vSPXa)6FC<G}=iRUAY8bh`J&_9!S%(CC^rPx;SBR5*@mN5|P^*0PYoK3EFl^u-Gg9_YBGIebP<V6?K0Bic&+Ar_A|aVbYd%=jVjH0zVDPKO?6CeH;prF=D=0#w^*tMDxVt@lN>v<0o@9T&bs?1mzri(>eC}N1zQbPdyF+Xp#?dGm0YW0`aVIRVZx^d6V3cr&Q#cZByz;-=jojqa(qYen2Xg<h_tIA1C|v#~cp?!w|JJ6z*?DUnrdRe2J5YI=>pvB2=8eALaiZq#OaDqb2F!UZ%@>S%P=2LXjgpHFsfA)H>CQV*4wK#=L;9sE)&m{ossxU^-_!^_jBx@3rI#<XfSm?x+Yq+fL!hI1CpXcSfHFdp|1jfgA-TK6dL7^7(p0tS!roucs8EF|mAWdxY-tYB{Bf3*65S9gpkJvW-HD_j9q#db<hjJ|o2%YQn%|%L^>0MD{WGvATAHW#C@xtU#I0{tt1Gw^8W_9pHGQxK)ngp(v5zoWd$=tf8pWGd6X8J;?i-Ic_XDAXK5p8VkZXoI5a=I?O22>na0X09p$di4H9w8ifmcOb^2@nFiAp#<i$}L@9J24M|`e-@o<65qD`5RX4E5kj7cb;ZNsxnpY^sTQh~(=xfH@9`WPtf20j~Px0tcNe#hOCke)jkMF49X-?VsMsiUuDCtg&Q}^gYQjD{zoRO~Ou-MdaqdzErlo&8zZ=e4*6yFS3cLs6#18&vt`}Ph*GYvEpGf6b{cMApWz$$sM69+FG#!Zi3z==<kOO+qj#m3UrPRVU!;vBb>UZGs&;3-+bDUp9rFABL%ikW@2yWpkEX4`tRB3rgkR7Qns+@xo>jC$@KQWj2s$oq<zWYx*$SQkZDV{kdUaHkC<>?tIeke)U{ifJ94C9l(!SrZbX0S8oI$^=WP`vhdoi1^>2hzm)k8QLeH-_Jg9HisX*KJ)VxhbkRNaC&si$rr^gKd~Gm4X&~E4TT^9gXXu>X_(0M+MjPWaf_Kq{D*=-MN<#RPd!zUKt(DrXKh^IGUU&4EoF!blMxloU-{>OE+|3i-b%)Du;Q3C<`*=^W9W!a02ed{Ou3!zbg$x7gg_8w*0{3T!H6<R$e)Uw4rQ9vp$y8+;7)%gy-Fa;pf{Ni`N@#@|CGZaKmxK*M&tmfn<;@0+BYCmoHKpZYM$`OtjrMsfMk$>=m5O6%l9Fcv0Vs&f6qCk2E9@1PisGiGatGLc1D_8rJx5W277W22Ncmr77YCC)AJ>$3boAk@&OU=+#jH!Y#DC97Jv!UOXq!p3}8;P;dE1v#6jjkhd7xioOHpj%z=_H$7b`fNwL!SxQR0X{@XE7(8LXt(S9L(MnHL_f)*#*VrLxdILt#)yz7ck=aeJ)4>s0)rs$J+)F^Y&O)wnhxsx){zPD?iAw*AUPmAY+o3YFVmx*XnLkZg)$GLCT(V2$B&QIe}i?n*4nkv*U5Wyb>q7k0)^2)b)?>hr#m!dNPh`fEtPe2Yb&poV!8N<ei&*xIstUQywKhrta`W_|Dt8|rh8j@N&B@F~BZeh6ZDQ$z;ryDE)tYzJM;N|$i?xN^F?YUhP76veSLc>~3R@gJ*<NIZv^SCb@X$$E^l~Cu$P8W}$N_M>5i9`Rqo49XqC{n#*<lZ1E8(%KE`qHffle{}kvY8!g7o^a}5tmkV0^TCINoOmpjxQe+gRq^oppf8!Ec^j<!pBj@F}mxHr*_04eUMY|2*kUk_YSA;@T?H`RR7A~he92#GUr;9L%M^ge^3okWW{m6fdnNxvu1pp1s;2E+FCM2d<5GQe6J^RhNj}p;!tuF?@+=WbgqtOv7&x5uKq;;w{8vfX!}bx^g^i~lU|w)h*Z2JS0R6DV-Nw)@>PCWg<}9&7mxU?5P!YT$VBx{pdN>i+r4}ejdgcacmAw7deG!fE|2*(CcB86u`)2c!<NX24a<8`9yHH&b36stqch1EFg71WYYetX-U}dwQ(_riO|q_RXe@R)lp&BsyZKFc6OekZZK!^9^?gt}*rja4T9H=&42rO)qG|P+S|j*pCyACMOnt47fqRu$sNc5ZY^4bHpJ^2{NuGpR5sg7$v)oW-Qln#|&!V?7E+;857s60A3pNJum@@Y{Tv9>xdMB&`rA>D@up(9>208P|ujSPh0yxeGB@bK#SGnCaWGaua5{5?IMZ_ZwBoX*FYg+v~nq!RQ5_VEdnJsjdt&;__Wd?nFv991yt$a&vbHJu2!Zr_E*oXx=O%6^}`UPQyHYFQ(3`F9=&ca#;vPu1rCncO<+3B3^9ktfZ$b*bbj&;X^{oPkF?@48rz3)HWF#bm|7Z@6xPHOy5&CWS}!vLgupynQ(7Sdpqf|uP2c)2I?;nuLPMt^@q`T(%&kl1fdy&qJBSmNV{bLc$2lVy``f+*<bba9`052_={T_a4Xzg`7_z@a|$ut}S<n%?uk^}<?nZVzJMQ%~`Y(AS9Nhk+zs>tb02I<;!Fh+B}M8apu;2fUF_Fz3wX<OyYObmE(pu(2iaP@Xbw3skCwo9|=1nLNbhCFqS9uMg^Q5#0}Ggzg9N@X)$<q2j>fi!y?hkd&R~FS_t=!;&hd^TuHgB?N`lLh`_EUu@aknI;jv+I(8}sCITyEUqG4Si!VT9q{ZifGbm5e9+20582`UW#(i2;@w*bRj?2JzN#^yJ%>g($>Yed>^XNGDSOVMUr^J6-yiWgf(uO2sh_uEYMpVU-_$-cJE}hx3%D}eir<@mg<Ts}z#=zv>#$ZH0q9&zJmNmPD3@bs*%j4PS>+g<#iE{QpBu(>eM|yYh9)6mN*H40+xTfw<H~|M3bZB<b}7sl`NS-{%_b-xE{&TJ_i#Z<cVbRHOpVUE&ow%(AuKYNs4v3xP4W|=-he^%W(NWWRqm3|0FWgm;6eQ)E-*N~rqBr;08ZAg3TcAtjvJzI{f5s7eJXy>i5su^rwZr|rQqCPF~tyu*<bVz8n>QsxB?!tU5V;64>lv5RWf2L@VkO1k3aVcfe4P+`G4t}iKgkXc)v-PhQ@O$3x_svth)#ur<Bmd_sqP2Lse7{fNN@esz`MvWX(8bwXmU|_3se~Y#iPw6dOo|UOgIKMWYOpE<!o?@d#VcA!A|4<_IYRxl~?r{1=p9_q{_u(IN%3&VJuvk+24}Y9Xg|rBV)6u1=07sG=z;lHE5|2UmL=ZBLCnI)*pSXyp7*pa{u*tiAD=>H?^nn*h;3R&I9tf&xkw{^Dy{<jsw<7fWr@O}57x$^mPl)(nWsEWpI6hekK>j;b2gFmktE9Wisc;3>=BA%X*9^On|4#sacal2iQ`i8CTC91GH$%z>07L(a4y(2h@>zl~95_I}ld-b;(?#P1W95T&TF?joueER7~(sCbIy9FP~m5sZB%U%)4K*v6DdJ14&?%D8rV*=|AkUNm%avdZ31CLou4k;xI03S2lTcs2jeJYk(RI%Gl|cAzFUu2yfuNLt^87ig=Z>>_~7jk2ap)3AStIjl&BrQ#JcX~Fs6n)hlZ6}=V%tbvEs_cQW0x&K@ihGyXclt0P(SeJyk-Q;gGBv3+BK7?n$JUtbYiRqv6^~Py+G>!SwLkvq`*xR1_TGh13kb`{j&Aswr42U{Onwz0`a+urG$>`1jp=UvL=Qw;+9{Ej>N=?9MR)v=%wR%+0<a=VgdDYunQ|LoOIw!#!KETeh0Khf=@L@wpd%e^2<Ld3O`BMy1DEwC7*LBMx^25K+t04!sbdZ1-=U7>0)x<kbIRffu*y89_uDryzz@CjM`0cQVTNamt;9)K>v1Md6brhZ2Su);)>hVo3<E+qkA^CKdWu_Kbi4FJCyVK>$48dg7_mruY+ddHnHW*{K1xnQGaOo9$^U^7mYV>oJ<j;K*As|cv@K9BrebZw3>ZBnrsxi$^@Hb|EDIvj52V{@gB-T`1YpzYzc<&-pRZK=&3~e*5&EW7|AyBQ59+30|a@fNshDfjM6@DUh3wQB~c`CN|@`!5k+Rr$^QX1*#x!Ms$M&12nsRInmELi=hd5|ND!%o4HQW>BQ0}B-XzhP}nk6e_YM13G=L&zZG+Jsff1^NSw<)kp}n(Z^O%Wk(|M92chH5<}#*~;2WkKk&9QMB0LW%-lW@;r<-MQZ0G`0A$E8?XPX1MQ&pMd>8vRw=dgP(ykKfwSJRGzF)PS%$Vf)msCUzqo4@W1;_fJk!ECl5rS&C8nnOBFZ#R%6hV{DTk8XE2j!pGwGsw;TeuHvhYDe_v=aG0g?MSgWcO5&>@idQUBG$e+{YQ&Ov_+c49yyE@luyC%vQCDe#)t*?Ai7&`#D+#>9I!Fv|8BY#_l<j1@^X`d1hRepZf;0-8G2*TXjv8;x1xHqvOQN%RT^?207u2xtoI&L%Ovo*?6O_VqX*ey3`oY`V7!(2t1-cj-xZcX3Nx@Z|28sZOFkwkqp^yNQ9dvRbf~R>S7n)viiwMV}vs+h8r}UBX)LUs!7<pDrWAS~nKScy=R>F=rxCelqS_7k~~EA{NZui#g$Ru|zIw1pN!n3i_fElhWodAP^K59p!RI$xGvMf^%UD$qCd>FH9I=DlWA!+^b`0AnWJ`Zqa&Z#X1^rN`M7hmBqO7UM{dCG)Skdc`L+%gacX<5J%8B=||^i@r`kI`DgYvGnS!H7;JOwAB=qdgo{a>T|PS3%Ub+l%qrHw!x3<{+(Iv&&(I>;a1a#vd*_v^s3Q`n7#dd)0HR<F+GY`b9BFF}YF}fHc}2R`(i`Vld7{xL^-n+3nF}LyVu_8H$!dDrUI#MlI0X=`ZFB&TT`Ez_$QhA(a+y(1Y(7s=G4T=p@N}+EOm{%3jiCTg<Z_Y-_Tryk@<nZ#Yj(Am9Tv`w>E^qJy39=QVscF+bf_en6!vUyn5SZfNlHq?6C9Tp&E0V+T;ip06wo#<-qtcKG9<SxP|AK{!_{*Lmr0emQ=v!p+~YwVxMZ`kDR0f-ncJr~K^!!JUjb?t`g}QP$)vg_jrN91V9+7PZ2-JHKuddIi~;sCaP}6>qr#B9KC+W2c$h#fz6yr<4}Nx8DE@p#9pD?q+g3%XD^E$<y;`{f3WA&@(dZBY7=cSuk2Q2LGBStD*)@*(u%xCTvF1pw<nrdu$Ox{P%KrkRcW4Zv)@XF%$b|u^r~QfqZkaT6r%_jWnpSE)RAOIe|C5J05=&*$#jjNM5vv%j&cT;GlGcgQrnZD|kIjZI=aU`p5ZX(2@nFPZCWfA>4V`Q>^GP2Q8>h709lb5x@a9eK1roQdZjFW<)K<#L5<Cs~VExQy(K+tBwAjK<L)iI|fAwy@P%*b@@&EKL5)+vNn`}+w5cr%J<OHyLeu0yKr^k7%^fq3nMh~!Da3XR^Rtk=F=U=i|37Z1Qzw_M5DzW2PQDPV)u7xK^j*vF!n~LqFMmWh5w>H5Qe7#~^N7T0WepYY^bG>fGSzHdHn{vt5#`gK*h$Qi`8Ksip8`D{6Gi&gVg^cWn6bBsFH04;~3_;s3`Tm(h_44-0MT7~{_O8Rj-DjQupI2A@LX0eK2MsFzp&+v@V5^k5zV7maO+P>~_XA=e(tl_b=`*-fP!?N<+$lTU9WDCC!rFODcgKNj1F>R_@Xrk`qRjCw^r;^Ie;aX;K{evUMC=0*DAU8VkuVk!4T~X!+XZ9#aQ(V<ThXq789ib*8+Jg;nPk+_dj4oU<LKuhqy_zy>Wh3Y=p{}NJF{v)w8FH%tXZf<H61I>QDUP&G#Z;XPUGC=MOhf0ZI`xN$i|MoSXNthq2zN?riVtWEl%SOtf&-H*NhJLV*0Jjq<LvvRNh+X1z|og90J^_MUZz`+~?F|4>pZJgIdR%Jc3<z=;y9Rc@)7j6g%Vk8h>FTFKrzSB19Qd&PZKzR~@InAwuHbzU$94(f(Xk*q|zYm#-nt(xOF@(;-{l|4x|eX`4w|weyZlw=9DGSgSJTJ$Bc~?20MVrDL|$UnrCY&u6|1zu0MjPu;y%$Xl88<%M77&e;-;Wk+{9#%dv3*d+W$@!)hk_C+oVS~(i&7%}5NAM``Nwm@bL^ifm9JtSQ$tVd=NTn6^jDWe|7noDeXQVfeaN)9#jVpQH(UmPV~7+doW<gHS5tr9P5+j{_Eo7ZsjN%L-D9%{DQ+=98bJ8VgHwS4O*2a;Y@?eJvHs+}tL;$TJuD_utdsRJg3G>MYN<z=6jPj^yw8^&)W#0^NcXDuS-;s1j`fiyrN6>9a;XLtF$YXZ>||035unW)X&DzLUgY_+YHuKE3+4^}!4J(WzGC7LTLD24#&a8~ovUYRheZ_54=&W*i5y0^k$pzWX!0G~pxCwNOS`f;_HFd`Rov;Yf%D*_B2-t!eC+Z`=KksgOEvWR7h*3}c178aeGu~2_2NTBAXn4S#;^nZvF$8QIpoSiy7qa*931<g4gd`{>%+ByCWGv>1^RQQhfXSZ-}tQAEaY~k_$2pNk9^)iSVcDixzX;5I77o_99|K;3Ine3C$&`i$QwfXX}Htbp6*pz0>&ur;a-dL;+(9YFSPNv%EZ9aH9QI(*9+~ua;J?Fn!(`%ne4L4O4SA4!+U_cf|vnlwT1mZEv9Eg)kd~Zp`)fllW>0NAfUE_C`$eLuB7=ve^WbMd?b77<Jf7;hOi$HSvrJw#VgnaWCorz7(Qua`X@l@o6gk`Ho8hs6x+b-hyUTcL|=AhU!n3OQJl=&5lGJlkKOAsy59$<7q<wim!=jR406u>s&peQ}JA8WGjo-u}{l1Ra^;-MfPc%n8*bhJobDcFIHRNE0~2d7iGw0{)vtlp<C301zcPseRN%n?QxkZnMV#=j%-Ybo9@!2rn+gx<BO-UIS`h72J!dm9bN0S<;-G$&r7L=4m_f^62(S%tpi$>K}$k~}|8dLFE76UItbZx5WuGuY+`N@rG+2IrMH#9$Ct2+X(vq2t=?`ARV4wG(>wSws!`gcTpBw@U#;GzY`=lB>{M8EwX^fLim6wcq*82Sns=nZQzc$js}>Tn~f{u^yWmUjNeF`8=I6;qnd()=B)&J(nd${noPyGDQ{$34<8CnXf^?kw81uw3QG!BLw?<jKbC;3tLUFCq6yb2WCbqRg!T_?lT$L59fjIDOvk<g<ep~xdua7?#|x4D9mgGXW?(12UePZp#qzVv#3RPBg4?NH3Lfk&?CYZ0+8jF{8$>jAYApM=ixC>Oc@ifGFi>EKVYiO1Bslf3=u9e*h{eV(x(V*uYGk`Q^X@@gNDLp<0cG*@RWkx&Is_jwZ6!9x8jXG!eB$m($z>|%M;rM%OfipQR=M3hC|mqkZYryEJf@?ZHPF*^0%Rut>-Fu5sA)r4&_lFo%!a;O_%S;2GNsX6e_vLw^0<^Fd*1l6hu59srb%9lsclsIQk_zR>d=;IYiyu=4)-s7wL1uf^9{`XaTNHodKGNTdvdr$*2fIQ0MO3Lj{szt*TQ^@*$LqI-7r69@u9h0ZEDV>n3tIC4aN#D)<wPQ4Zt&;zEjac_L_BSY&}#4q`iWT51Ll=`zEH-j4J+$XF{{!2nh|Cl-0Mzozl!m+ony?S0w3E1DrunB9#!=Qu%(K<+A3<WGRf&wn%qj^7&G_dJ|9qXpPA`PCFBzG@%4o7LV)h{b7hetmR657F_K42O;k^9j6lWp`U_v{kqo*b^Zz3GxpU^ao*i{OJ(gWCOsI<}CLF!^Y(ZI(j6lJ;<W(p<~%6IrIoh8&)FWjbO~<Bx-z08}PQ2GzQAXR7&PbXW{~7xnLyWP6x81nPege1DpZydrJL3N70VCgpCj`g%O`L9}&mTt;lZsBWaKXX;MCiy_{WC*D|*K>t1ZdsVAogP{$5$wLs0YtEqwy&OaS~mBl2k&<;NEXb{r>K#N{s(?G4Hr3GH@K^V<e=kvrxJ&r_P7U@u(ZbLti)K<Mmaad06Lmf~aNQ%au8Vl6;ZQc@aW8tJ%ffx3HM4(oB;|)r6UZnsAU_29IRa!mI!UFi*;@LvPoHJAJD9XiOR02?6G_ebjWx)vToW8<BJ;W%Z)YvLx%h6(7o|`_9%6gnQ$sDUQIoA%LZFK|DdE$OS>-cj@-t-R_WfmYDM-zkC@DaY9o!?iCvxs0tGoH@k`j=glrVkbiJhsQgmEuft7gP`|GfAAAVO%$<6F8_#(-tSx4Ee)I4=jb|L7K6lI^NrPo>|}s=h}0KZtY2sD0;saswy6hWpw@Z*(c0~q=3s5Z>nLc3PG%GM3CnZpTJ*okM6&&_1f<A^D?tiOd3>`$m$V3Ynj|1o)u5h1{)DIK(+E1SZ2AmC@PcwV%}GH1P(mHLHOY*b$X;=v%iw;whyKRmBOy>9IDRN;r?=TMgjp~80i0I`i|Wx<V+L<gN6tOlcs@xfr4dY5S?JyafLPlrYO-DP+6Rs7IXtaeH$|2Jp~@iV-GmNiE(K{jL@!lf5#Df4`r<xWWR9l-CU1SD=0sP^i!<1|L1U$4<}jMI>9Dc8rfrt$7-psp|o3g7V6ma&y8BW!~C$o$03V|V<|8sIX0Ykp1*%mrqF9!Hj{#@v!1?@^09^+82h^mDJrQpt)EE62qsKqgb8Q)cZOXwx#LyU)f7pd0cHt^K9-e1orm2t2bUs2^a!qztE>d$g4Rq%-2RsLKlUt^QrWqxHX7w1hzB`8e50@cMxTz=f|Ew;0H8vg{`OjKz31^`13YA%$rN^1LgN$$OeDxZTnWW3Wv9=G1B{v><Xh@j<9?GSGcOmo9)Y4$I3b^79at|~^>6&j8WT!fKR|e((Bs}&zzEY*3mINd_;77i64wj_VZ8zpY<_HJGG2^b#=B=);xtaG^1G4~)2^bz=#Oy-WPT0(YEGF_zu5j6S6N&!RZ-Rn>h8$lP~h-;PzavDorc2S|2`nbnZ!xWMFI+OSwItL_~uyfbk*L(%_UCC>4HuHmUVQ^bA;2}_Q13_(JJ-ZhpHHCLdoz46|Y2cx@6nJmI3DafIh?!&Jiuya7Sn2VuOzVH#FzzO$Y0QOEP*QU4L&U<*-)Jt{j3NHy5E27iX}crP#Aj__WS;O4aZ>Z(x2vD7-JO{)Xgdg03(DhYrWX)SE?4x<qUx`LGXHr;7dq>B4XVl9I*KCs+<EgXP=uO}7=xvW<U)D35z$K-euGQElh73avhK@z7(OanCnqw7!e+(sP&00ygn0eK!8b92m1c9x`_w+bk=aJIyLscVZkiFKb6rZ$Da}Z)Wh0zuhv1$jp29i?ng@^6PBH{tUDU3W4<nDA~ztz?0kwSZ0y}iM02M0JR(>I(bej`&P`O54fI#kkijoU_vbNVu4txoc5rLmre@>=476nI7iJg=X~vc=H5bXq@WLlDq^CS!y`X)_mdZNk5z7nmib_znt>G{tm>h$LZ{m3ad=HU>?h-7ih6wq#D8#Lx(-AdzD^-b?N6T+@x*Vn{j)s71h9-<`7;jVU&-kdW&Ey4qew{vOvy?)AP!`7QF^IpbzukV*D@gDVZX)aqut9fMs*uLHkz9q7q7jGLaoRo@Uc)<zH1OZr?=TWlS~W`pqPMf5G(&eq?W*JxhQoEuk+ZgJv=rCccYd|yU)Xy5v-R$wDH7f?x|}PF$SVB#lLH#>F;y{?~7U?s&>o?x!@iaD-{(}4|ch-xd?_jpOKE*LRPG~i18Qb{pG73x}&j9T7Wg<?`r6N=fC;I0mb`*Lhgj@It8jD(uZK4(j~U+kgW0Q=JcMx2?S<DsG*|D-@i_DVL~YJm0c4y_@t8&{^(+~ymx`209e<&t_F6_r9X6pNuBs&(+;6Ov-Bxo^ctdxo8(hGpm4lG+8WAwC`%#7)q_Plq@&hqm;&$w_i93Zr31=r!|Qhu+gZi_R#PW1Mr?b0+||6!qox~AkJ|UnzS?Mt?2OY2Ai#vz9ulnEVG`{Ln}9-i;kE>)CjnHTXb_l{r7Qpzz>L#91jW7=WH>mp`Kxo@W5Y5_K|s|$LC-hlPsK{8Hib!GKKDG#pE^6W<Gbf<m`)z?!{jaV4%hQ$9q5o!Xn^%aQN`arpbX*(i|dlPC{}R{6Q$HG_(=RqT}!0Umx=%rNZK6Ur@w{A9eRF66JKFxjuK|arOeQ~35Sip9gep`n)kq>4RY|xB<Kc;LHBJ$KUiRvcp%~?^~qeG?BTa4nzE%H9_YCSzNc4TFC03`mhTMkc8FY!R1lNdp;o>7X$qN5h&k~Wfn^tnScnUbVmIAC^!Vwq5bf3Z5caRy&}yjms+xNAMAwU3wgE0=0At3;GNJaFIaVAsz4T$Y4<KOTq|i4au5ZRM7}%9~SLn`yB<-^x6Z=Y*kZ-%Js(?Ct{z<KN;6C8CNw8(M8u2`cN7k44C)t3L4kg;?tddiqd9w`<`s{L9cth|eZPANdR~wGrljYZ7JZm+ESG!#axKRL=*|kge^|V}i5)$cK+#Y85%NBPCDBet3m}j5>wx;r(ckx(u#_#0k!)<!RYiYF@lTHcUKR8@8E6S@i#eR~yie|}u)J3iMYlPb4v*8_flnK112)U#vczEEpnSqDZdQMkL)iWT`9sGNF^R2A%v!b(yna88*@xf6E^E9G8f!pPUl|0HyS)OunndlO7eYZ(+03sDNra^|kSm(|Mcm|=1L4bw`jE}D3+!Wqe^<GY6L9d-6;6KXdfMJy^NRN3>)6j!p2xi$p{^J-7K^?IFh{CwQ$dSVhoE4R-S6Ay1qjj2DEf?MCO0MF^QCxP}{U`>|7xqr6#nQXO5|r(p8zNY0JSJ~TB+amG;Y=kGCsz~?(B`({=1+WD^RcbwS@y34F-_%*kRmUX^CA#cX=HuIGkgLK6BFBjN~73Xi;z~E*QCR{b6Kq~V}%JrTL6Oywn#P-diNmfJ;)fA*1Ke7qV|z{qRwt>D~b=mhXe(Ehj{E9)(il+&jKA!A-lrh^qF={m(h}VBHM2p$?^<oWRrj0(fNfIsB7dbiK1zA_kxsMIgVFD!VF&e7eYS^F!n>gJfgYCj~2mI@aZ9&1)Cm>{#f8x#xRgfq0uegj=2OjEYHn>SoFsvSl|v(7fKo{eMZ~(ePb-w^Y_=BT{8swwz_uBJ{Q^H8c)51rsmV=0eUKrFBw4id6;^0$@RmOOwuvkK%+I5yV<1N79u6BM(UD4rzdq+FyWp)G{SK8hxNZm5Re1}jDbZ0KEp(6p^e3FH2n_}V;k}H2%Xodd<>qRnH?#OmN2O;12f7uSahR-AGd8-mT!>WknsY2hi*A4_fRxi3bavCK5KJn8rX-9Ge74cS=OZR#PkGov221m(FTQCzRDuN!_Bf)nh1L)Kn#mhiPLz@fJkAXbP}_0EbiW+pgtx3k6XM-GSabmS|0^X)Flpv9ypg+&}1xV0;0c2CgF(``|6RX9kuEfh7|!kDryhi#E7`1K*Mpz&(}xe{d|r(3LE#}49=9to{uu1)%4UvnE->1%GASEahhT9P^h++8{t3H-qeU|h!4|GF{&6*E+_dgjh9kgB9=3y{pBs<SC0lcLUZ&oF($A5;99_2C#VZ&i^LMpJo@$RLzA~pjIUoWvZW;aVx?Zf{ZM+p`0+=l8;Gsx4c5KOkzBKpOp9u7(1d`j?RBUSwif(q;&Ya1&|)KogxKvRL-`d)QVj)dD>HJAeB>fhW{DD52Y}T(&}um=n@uPfdVhOU)_8xOU$r+EW=xsLHb;EpY}p!&_ZmkT^#CwVQGQY-Hdk7*`JQ~=b#ww=koaz??2%9tmf<;;mBVMZppC!*_vs8g!0q6U4V+4k77aaL#`$$(x3>q4*D~`w2x>j`p-4pPaSO?~amwH6xZHJm=)7!h5Ntyb)<f(@Tmdqt<aS(TL$eSj4MysQ#kMB}VW;kKd2511AMVrKU=FjH@o;^M8_#e64z?AKAV1T(d7t|DlBiDyK;{bCLCsyS?VkT6{KbLc_vAQwF_TrOvjmVNp4od9ar6XPMl)$eBsAH5R{`(&>qUM~!yNft`>ENAA77cjXzm+x2qw|4#zCW+(!>O7f$&{`5&-l~054@Q%QsK?aj%Jg&@k)Ml^%{|#bvZ#9VBm+WLp$SIye|L;Fz28gbADh%)rf-aWeY!-3_o^mMg};adXyFpFyX<D%Tc4gQrC!SYm?*$EF&uxNvF*f*t_Nj5Jw9gK?WKNCI=(QIX|`ALoP+2BRA-2{-7iUEE+;?&HG=V<_I_MJ$4cd&8n9t01wz{GdRB#C5Owe&t)?^6&`;EQgKrF$#ql>RR+c@IOysBj61wm1C_mb%um|8={KHc_M+S={A+g0DiFuB#G}AHqc&##B5Lzs;IJ2k28Aavkz%*%n>GV@plP>c#jfvynsul=Fk;#4Dr{nbbR+)!zZABvXzPUIh=j6AgsTe4?i3el!5P!VSeUp6OsJ0mUjB>a@g|tnr%tDI<Q|TBm*nurDH|M6`;Zh6n$!8Z+oQhTo{d5aL^$kH0%xVAHuF#UKE|T9s3``73jhx)tc^vAG0hbH)TKBuurDX7;+a1qD>*%g2-6pYGmZLRYI3n5@l5ZontBZY2gP<B|BuFMurR52H`j80yr0){+hTU0cs8AaoV-42O4MNZlG<9CQqZdc>*oFpi>101ZA+f690VYB+`mV`cCVUOjjis5ru9wSrbA)F6IvmAx;kpAD~N*%pVk_ZeVCfVm+bo2q8tMMc)sIIY*QBoE&%|g+Pqlh5?W$N(jx|SY&avEbifZLwyVU-W;&Uc&hSr=^o{<7&1vek#WI@Q@f!I+8Af4<t6mvrvY~9tW`pdJvP!y1z~#==l2jNJnD3YP6N_N8Yu<eaRA{en!53u&6;Ox&1~LnLKs2>wg-$uI3`>ixD=Q2!EY2mS6X(B7!#X=TqLc7p@7B32^eY3BGVHoyIitBuI=)qY(%p<6u<^CUnM0$Hs>_tV!nmw*qVNNG>5XKd3TVchhYhDGs&ef1>w&KWjfQ+(D0s?)Ojb7qoN-k3!@@FJgP`9gsrgsP!f%c)(ar}ho`8w0#|3u2j2}0qJ9E0U4qqXh};WDFVfrcTu338>L4M2GCJ(RLDJZCq?8XhFc6XRig^Gue6|Qz3bY7j9@|=;c|JNd#4kG|4{9c`x6JUE%OUK!+#>=%T_xnxV6@h)6}Lm;6#f}>5Opg9vD2uhti3$xl?MfCHG^;=nY%2jea#@u(gRA+XDsXz(f5|e1}UH@2#8T2Su(^nkDSmnlyN=>y6t->bi2zvef;g@H`$Zc3<O|th(>o25K@LIKbRF*x)uD5z213*cu&ZMp9LKqcp&Ty!ea`~7eNRna;R>__uWe8<uQ?l`fB<Mw@x<*WJyc9)j3G5v(xT&6&Kg#(aVs}eHVn(CO8NtBH<F=4w#)%*D@_%qXnADK+=)6w<7U1!lxStCh%=@5n!lfKyaSEmJ(jpUQ5;sAG$v0dXD`!tbt{9bB<CDt-C=dXFds0-h>#Un(uxSHN?vlU*?+Vh(}70k0ebrFLSfX%f2fewXa1Y&QDZ#a>?Rbz7Z5puZ_%uF~sDDcV#?qUr=J!S&a*eZT`uJ8_zN<`H(#ODn-Ihaai2Qa6!Mf+SkC_EO@bPVMd{Ug+@JK%>Ss7?u9MFg65;|$O7q&eF8CK+(pdshFBLY5%OR9pak|p50#3gWhcMy(80~V*79Wpt?=?hx(RM3b8{>$S-cp$@44=^aYz+=mW?>iBZ828fIqNt<YAxm{g7|;#F9)@Q<$b4QdbUNY#q~Z_g&28v{j0RfVzz<t$-o4!==q$!mS!G_^jqd8Alt;jrxHwcl2+3NIn`0fh)ii5JmE(x5hNzsomOP<}n<NpksBx<7bP}a23)k#a>qTR}eI;GTA!SyI36I8A?CIs=y_b11OUByEI*VZ--4VUrRDYxDxh^e2)@07?5M!xzyR&)4SvXSA9V#2$Ys&p>RUe?BbCkk?aET>8#pBRYUzWxK=cCpAO|>E@713lmi(}GzMvo?KBu_()5Gd&Trs|Oz#jWJIvRQT&+UUE>D0ry(8D%!3Y5Hw8M!rlXNheYtaxT4i0d02;r&5JMO*Dtqq5{Ts=fGvN!Ukq>01EAt+^LsBtWiSf?|{w}!s}Ee9Y5AN5w0m!WoNtOmHT4u;N&{zoVyp{13}e6<*E#TV3NN4zekY4Ua45G(OHL8884e|jYiuU=?u5ha-YXJ1PI);7u@kJa!q6~#5N(}}y=MOiTQu8{*WQm9W<{SLBc{?TDKKUv-=*la-2RAz+WXss#pWbg13W{2Zf9f^$NSL1Az=;kkJ$c~mvJcAWy&482av_IpOQ>L7$4n>kxDgf}JG!GD5BVuJrzgdK>JJll$J;0cR><^~eIUB!&fwAqNO(t7Yz`v+vX`a9-sC8e`No&tNo!=!^B1Q$@JmNZzF08OM4Dn;!52nIJv^u9=tr^^i0T=*B(Ay;7QXz7qeID@p3yori&Vo2gxGB0XVF%oB<<vENDd(UQN@4GEsuyD8Lr~K@l@p~ogA*(ZsVoBi*yl|PJr8qFV^2nBUL$)TS4B?G=G>+vVJYr%TT2K$xNu@={pM9-dRqiBX62cD9{$7_84p^tdA=p{T~)vhY>cg&b*cFhlO2Jd-^+edx9<?$9ZA=zhYh;*iw1?-4|$-3Zn45ZM2RrKN96yNR-fdQPOkLIp+U3f$X!Xgm_sIm>_U>ompB;$daugS4@#2)uX(VcXY8XI(plBQwLiRTCu(dd+n-HGtIbC02U}Ek5)&Wg-aI$U9@K+4GX?t<Gb^3CkWap;oQh0X|3LX5_ObzXH()<N0==35@U&3PY#)H%0ni7SyUN3S6-Qn#%&+Foxu;H211rK%<YuA~F&MQj4Bt`E0T!km<xKk1=K!pFy9|7k)qM(B<O=Hb8zIT}sEJ*z{b+;?!x`$XeOywJdhH@q(f+2JdO)#KWQMca1g7}U_Ee`?0?9o?nOr5)T`M0GSDjyj{mvi=-W+|o%%m@l$_6|5s1L-JPFYwxMsB%z(9%%$^qvSi*_Og)#nKFTvVZyQ3L=;6Hz*YB(Fx~1h*eF;=<*bxmh6IaHD;<Z5Rkn;vJo(?mo}VRJd>XN27p1+lQ!bgf<OQ(mMe`LG#G!2bP-jN=<Ka3oH!F-UbbQM))2T?=w+bpcFHk;)l27+zmzWc;kK)I$^-*V9?6GbQh1c9E;Y+C&S!i+jCAw0aMsev!EvlIKq)NX&{|Ajg_w!=PkjU7--1)nm%jxtg{w_!AUZ>@PDERaD=wr3+>P@c1DN?dD9!mMW74r|Ww*lNaT3P?&b0Tw6;Z(0(_Nu1<F6qO99CT#_{+791o_`Dx-lf-me&j#o`~7!X*Oa&54?kOu+ge7D1T4#@wh<ZUY5~sDu0E$3%rh@e%tpbK^(kAhVWiZZ*9K#i;#N+wT5ZP9N*Am4i6)jUPB%gPUtCu2_~-A%2(IiURp%jt5-hTi%XWEFMD;>NwpWPAeO`*+-Yx7ydSe^-uLC%n{Iry_b!ND(=y)4>#5}-!biL-pC+nVDkCE3g)gjjd_#o+0JGZvb&rEtJ$m$;56L#J9v7ZZVu2N-xf9xqrF4VSecG2I0n;`7U^qhz(8wm@xad^0XWo1NA2qk0pZv8IS>EJDdD-IG?CG&o_d{rDc<o_EDU}`a9OIjY>himu!VHy3v0vAI^hC>?5BR%yzNq!4u6Dj|$YI9my5l3Gb7m*rTyE<e6W5c$K#=PMAR1D)d01sfDUzYkA*H1#*PLHbmkBZE8x{@IRvj&sYNbx#`Wl)nF76GDgC3#^(`X<dUua`R$h-+XsSUewNm@kY#l48%>V^z63!!<(_hPvNAjoC(yrd5Gser>3-gnxU<TEgoR$VNq%G4pVxX}nLfUFqK9(Z)oHH^<{`%W76bx%|B75Ne4?5VjP4Nl>1rW-aBT%^-r&-7e4dmfjW47=7CA{*M3xNjXvLM{Tg1r*4v`lB`HJSK9th&_=Yc6qZmW|9yw)h;|$O0CJ;w$a;ZMlar&&|F=|2}4uH$fkgHpqADzciv5zXBtetG~Mya7rm-b3z#p=|5E7jNFMJPnVw0QXH_GQRnj<~G30nFn7gK`wLS-n1WooUe4-b(_Zq(ko>1(+S+!@IanV_UFNeY%MF)(~i^96`{Aw-YOe(xoO`kTF-9$lu2yNZx&9PeYS>$|*ibW7J`_=-Q!=4yv8!tB#py=%A314Vf6ll&B+XpLol2SeiEs$&`=Pd%zI|+DE`H<R<{hDbrW1Ct_K<e+Vhy}0u(Si|7eZQ_G7WJyNgj&HYwc`Kb-~WXymecq_t8Sm|3>?Za!x9t<xciivF>xqidREo2MF=_gqw{DJh^6)nLd(h2OvN7rF3~oX%L3{T8E~Y01lk&NYk6u2X3PL(=2EMxXl9py0bKoOI=w7M$-l%XgQ)|soNtMvW}CrL2R!@Q>k$vB%Bt|Bo9^}DD0e07qC1fuEy@w{*J7;%8&v33D<_5t;dd#Ek;|U;Aq3PC@)ao=ZC#cnDucw$RnP*gq3HgX1SO06b*(7J7{O6$NfYv=Mk%Kvir5c3ebQw&m|Wj~a_i}#4-mQmhtxZGnSimOB%j#bf2QieaxTGTV9JPWis2hn@jRff;?wC;xYtyz{_TaL2CH$Z^Of*ZP^2?Qx))d=iOvcg5$=(_;AWj3f@!Ke80NdWEzcnnzGBT^fVr$bS}JXf-0kqnFca+-0p>wh7-9jZG!GC{+5IbU2rx&wKaZk#`SYebV__8$_qh^V6Uw-9`)xp8=zHG_-$*o^8V%*OoYFKAIp{JP3blCygn>xmAC|a)o7RpN-lzI#rE!Y*Fv|a@^IvM=1*6<XzGu$YQ83g-WbR`83g3$rg=P$5`GE~05c0r=o|fR3!Jgx!Qc3}e&wbrc#La0s8e7*$a^d%2-D4g9j#7$pH&|6q!<@pm6u<vodRHU)hodW}4Gc@QtPQJ+Zrjh2ZL1pImY)JvQ1KaOpaV^Po|_6JCv7jYLzKuHQR8H`!b1K-X(Gg3yPR0pMk^H*mSdw-pgwV#%LOk;OyOXcVs$uZ6!5hWYR4qLja&gCS+;PLxp+|R8+mGXXaVFbAn+$jHH58bW=WaleO^apitrxKMC0|e2$P_ai-pnf)+U4c9{PlP_JitsZWda7&-#YY$PxP<am$_2ac{~U<b!OsTWSBO=d>Jwq&^Ecjc;H)2WK)^)PF=X6gg6;<Xouvh*ptEIqV5+5}9fD+I5D>gkP#70IE7vV#92x5-}Yi0t$q)L)Iso06T7{zaoD#zLODfez+;;OtJgmTSATPXZc$Xn@j(?fCm@cgL__>I%E^8e~i+XNVV|6W|Ixw5N$>a#J;+=A@*(9h1C}QTY>?0Kw8WkJVnyM?!@N7TrtmqBAcUg+e)$A$P#t;^q!qO^tN3*mtt)9PJb4Eozi%ekCY+|@>Z$oGnE3tVp~f_fDf{<a9xLaLEcgRsY1C%=x1E=`gHe(N1l(D@3@6Wu+CE7_D4&}c+XnAn~ATH_B~HuM?RROJ<v1I{ys_9)L2R^nSyh2a60|3V-@gn-=mC>p866)nhFn&{0ZS5M6*_x@-i@WB=-jWPHKk0ybh-b29@VpKk@~$@#m7SsW)B<pjeWtN^s4l{-H@#eb~IF#CNwcogSKbbt>KWNtM((FcR2BbGv7j-3-v5N_DE0amo~AFq;YT0+ZlVbq6A9e~=KWyo>aac(RHY>o{E>C}fX%moFxc4SXWWve!amUW3ps2jBLD(_DjaiU)}Y{?~D5TzIakwiDfk{(Lar=&zx?MG*93iak^PY*mAIxX9E_D5YJ^eoB}KaMWy^mc#rwF88CXd<?0AVi$`!(s4B)`3{=OWICLJMeF~o<`~&}I$3pCCv^W_otr4ldb~ny50QoD17G=J#uY~$J_;*Y290KDs_h`8H=68uXu7n6;nd$(fjfh*V#3<SYLB1;FI#|;MR-;Bg3B_|Gi-(gAYlwh=1o8P@FVL5*TO&i`h)Tu-k)>@xESVrWcVyw4tqHRaB`V_G9kO<7|i$XG(*F*3M>a(E?}ZA)SxUwCWy}wPs=+=;fa%Uviy9@y9`?<tD;xj01HoB8@={6!ECsI{kvyyri(j2%q1g~aBKnc`!oArYkakPhZhk$r~=OcD;;94;o+JUf+!Bm3GrdUMe>`%wzpu4PMsx-;G?mX>w|EJ=Vy#Qaju*bL3RCqamKErk<oiOH_cBShp-IMb#puICAK5AAy;e4{pfG1>1aQQ)v$<4NHn102(fHR9csb>7}b3iwbuRv7*^ADUbr2XpvDdbpK}jnR~vf<rN}MIJD_?=@tAfeUos{xm+ChoOIHp5;ki0WhShV1WB18mP6s%bj(Z^y>wx<C=#yC;CcRWWd_%D!^tqE+zp@R3vgGl#*u8zmon@NugU_c&;eG3=bM>Sz-D?W_tlt#QrGmm0AL3KJ_OmJuSKu-f0Ogjs7^5VV5BMHm0kuxA^LZzVfde0S(xn_<vBHBQ<bCH660JE;H+xwK<j1mvrrjoftkf~{Z&YF|I@0@b)PtE=bcOq{Nk)UQrK~Q^XYEq5*{HBT+8c>yor|SIAk}D8gY9^x*1y3-Cmp7gN7cvc0Ab(e-+o^QU77r|99ep2s_vqE1xG<f&iaQxi}8S(22-=6gEJyuWt@l9+R3m*A7vi@@Tb{tQhiK(qT+Zb7$yaY1qp9F-acKMW9AA}YjZ2l;$rj2R#=TM-!9#eNaC(bI8U{uu<w5hi7Pm5;LSE`fZF;Oaq|$X3ctB9`J&=g+n)E%<5DQ)X#hSyU~u1p$*M+g=?%XE4$0B~b@+9l1fOEdFBhHDMtmK<v-Le_kMyf~0gF!UH#OnK25F3&@Px6AuBuu80))o9{*8AE7lv^fy!yv4oo_gSrzU&2j|MUH@S;ei-f`VfU<C{aMFP~q5->DD9lFo)KHQEVU|zQXI*W&-^}9~4KmwLn3~4PBjF^|AGX*u_5jS};OBU$thpyq9%V(o_IB!tWW$G}x{7e@z21T>}iy|#y{I;3@&9N>(2QoX)t3S?`)4W?Z1a`gj&U<L+%s3JoWoru(eriP4fE~L9>u3A*01^=l#*Ro8k71JBAa}ito<gZjgOPGI0u-kvF-j96kQf&s#?%(+e|Qn@)L(N|urwx<L}s3Y3saSDd=dMb<{pSjtBS-52R^Kau8gE1zko2J44^1SyyV78O?Rlp<w0`@6-cdz!Et8(9{^Yx+Sv+<?)WyQoTn#sxRE*u`eTv}+98?-Fci#s!-U?5Wt)JoHVMmk{HH3G=h3~lbqf$96VudmDXc`qAowzObBcp~ty`r}Aw9A;;@`|WTS^56e{k!x7fCoZ(f|SG-&`_>1#YvMIa!?ig7fs{1*^{KH-y>&xxWAbthaI63i?jMAR*KE0><H!hCsi9*lN)kO5j&_?|pZiOF9C~7G@edT-=q?0G4qu8iC;pk4e~at`HB#)T5{({ba*b%t2lLhkrlN?`U4^$W__$B`t1ojI5d}3Pp4-o-Z&OCy;8xt4no8&kF$P<~O~L@P`uGA{3h7ZE2{3AMF^)ERh#+_|B<vwkmI1j$gT8ga8+S@T%}MfD<oJ1)-a$p~%V}z(kR`GXOmxm2pL~zlq+yxyx3_TO>&{l>4U5g$Ps<P<?eYi(F<$25BO6<~}mO6^i%n+dfvg+rRh&8C;FNEhVrKhz#V9gzBZW%taljo>xVru6-l-y7f!@&fCDnkJnBM1r(;J{D>_^&hgZDVxqy%XBE9BJ_o3>^gQmZ>*5aD1h?WbCsKTJo6_vTUE!t6)uvKbQ1O|LGs}vQR;BogQOi6OXI^QrP3gC}QRlH$46ra4_o1=2+CbuVhBS-BpyIH?q6YBn03=ZTU>5I}XEYzY?8oC@4`6v-TK{Fh|LPAFAi_VAtQ<^41pny5o~TD9@+&N$#73#(l>gPJIg!N549M~ft@X}Y?aB|NR112V^i#O+PYR2K0h)c)Ozr1X2!C(V*FF=w;3PcP7JrffEcxYFxWpS0{?pmJowUgr*H)%bXDC)74aTV-oldF;C%5!HRCf9&7ke&uD}5e!;CyL#iJf+g{`Cq#wm-f6m<gQ;ERATugM-!D9a6r!ucYtpQo~L_@wrk)Wleyg%am;zQGUs>%3i2K3Nq)GEtL)&*u_8G<k6X<tnvO?Xx;br)X_Z+SfS}1jVufOWAlf>8!`v5C0DcXA@Hy=cnsBKJi~h4zd=}zpC=qMJR}onDS}&~+O?bGul42~ic4fRxrIGp?3w8ELKZj!*lCULpAbM2mh&j;EEdbvsNRQpDrX+6l&~pIzaBeqed+8X3Ege)YuY=h;#HE6E>?&7zSN{*4(`D^(#t;?oj7yj>ol2DPtcUxX<dTv{A3C~Tfp0DSptJc#O>pV;$?b){vy!u?1IXs4}(u<cdzI76d3$eN)uZ}SsE?8G6Yhoxnxt!Jq4(Lp2n)aS_L;YJ5P+lU1Xt7W|M{A8RFt3#%g#gzX_^}Q3N&vS3AUsMMA_i#UbyzO(s>iv~g)7yY+5DL92Xy8AS&))Px(*<0osA(SxCv6+N?V4P(`{WL6KDZ@^&fHGPQzrf`p>KD4Fl%drihAS4doLwWo^rPWX$Lmx_sO3(zs!L+7!Te-j_l#&6N`%Beumx13kmZmNDKSpj$PuNrlsJ1iEcFxg67Mhy>9v#)FC!!#DJ=T{Io`~Vz6O<+cch#_s67~p8bPUhrflzj;=ASFjz4kw6;PBxUq!}1vti(U;czn!#)$#}7WE%<yCLC+o>h^t%ascY!weAbvKwm#PfAmdqm>Gm{<K0m!OH%2%Axk);Zl5rdQ@%JZc6&^6QvwDL$g5D^qMM5-s+U&CmbCr>ik3!}URu8r<Svd)#Wx-X|BuM+^&e(ZBDdHZi*kW}HhX`?j8hTNz%N-M9o<1`m89A5j?PEpVo3vxfgKqmQ-wU%gcGudAO<jK;H+m;0M>KxyOJz0xulU4t?w#_$;1#S8)xNb^NGb05m`diZAI>x#&WrrLcS(&p<N7Uov~A_><Ri&d?63U*D6OFSP1Y_KS54zV3{tLT29=eQB^@A@eVb+v&4*<J-m>U2ns`p#>|3FBDy{&kzyTjC6YIwaPhg9W{KlWApy&(qpS0^J`%K($g#fXrX*<a0AC~g<d^=Y5CbK0zg&lYf!`pMV!3~p!AS-W!FA0lF?#{!`Ld3J$fM7G?)5aIl_tg-DMYjj*Oij;zNNqC7+$&D-eIC##<qtxS+P+%f=U}jX>bpwA+SeP@KvzT6FXHICgqCl6c7QBHZr$0X-6oopVUZszKV=6pECb;?LeD|saRt-%(2@ec)9iY58OB>-Dq1ZhD!R@>;#&UWDbro{YP~w;u0uawXdlCwA^_muRwa+VwLFav!`rPu`J44sPds5CEC(8Rx6g5^rsA+`K!il)J;_7t*A0`P9$V=f-&Qw09c@{)FJI#)U1yi_Jt2v5WNtH=J>p+^`xd~2$l#XE1(!2LG_J=r7k$+k0@-V54uF666|ckl%K1G644=l^nAef*(*7RkqGBrhUfE%S|D^VL}-5q^+UzCm1qrF($TuGgftjrNCUY&lZ@6=kS`?UrFsQ%!G2QZuGH2H6lSLMm|^@6a%tr>yMYVlTDCBuG2B6$r_0w^XEsv;{(;XfAJv$nLk3itO&VZC?*p;yV#IZzPS|C+*492P0-44M3XJjyd>zDu{xt=&S8NZUOz{7zJFd^SY%ha{?9ecL#voFu_SP0vM}RZe@6t^_Uz%zdnm_oV6y5eU4eb^07!$FfP+DXK0_$*4A$S(K?)XJTe5NF{vxDRF2J}tV+)*~Z<CWLkp4}&C+#2KM7`*38DQ^zKic1!yb8iEpT`lJX3M?D9rRem`wYuYSI&1S%e0RPWm4?x*oXSiDK>%1E$l&x4(8hgBIi`6T&e#W5Ezakk7;O9t8CPC8aj!3-<p@X__}Rh;-Omd095{|N?-%Z;Yfd*ZFWSyh9LW8$%N}u!8DPJIP&M7pv7rn{al+mv6WPWL+Q##k+J5gl6Ns>>^+0~#Pg9w_gcjOy&OnOTu4=!X)swVIPe;98R*}kH4Xy8v50x59i{s5=3`AUCGUF}<9%do#uSntmmsoYYu8dsEV*R`sb&9GZZ(%RM3n=`c-7qt<<;4EZv3t7!|J?WC`}hB@HedL)PBJMIJA7cHCXD$I>L;I2!H5#)#KaE^=|NYWpdcgFJfIp{J;Nv(?`5>v$iK*$o*s+_zBQG*&ny~lDHV9ui1dS<85hJzFdK~A>kj8j>`{D&61Q4X<dp!s^rIykJGU^0s7exUpeaNV<tZ&kBQk|R&`OOM>|#l`tlcbDQ#+nbo+XG7SM^wvnCY{fhCm;%0CQi$DB7-DH=2}!03zYnD!)I2%B@2xj#Qjj%&}^Tfldge0Q^oOfoq+VcNZ4fFA=med(5K(Lvs>N=VbJopq}eb+POYtOM?jc7MfEt6>GQZfS1Tl2zR(5=GhTA7G3&V1Xq_@>LQNUia|+B2Q#&q<FK@VL3IOONheZnA-%mn6mJHN>;53CflKy>Oc*-@A?TcCTc!-bGll&D(UO{6V{=g@b|sd|6veqFw^*_aoys+NIC7qKW2Y4BW*ggM_tGf|WEp$K1@{#U7;v(Xj!TV?7J$oGb^*-kb;k0`&4NFQh!w;Kp%;i?zs=M!{bL>p8es%s@pJe$7tggJ-J$*XdFuRPu~IA_E3fRen@e74vM|tN!6V_W1`hGgh|{S6j6hdPgbd~@ctYsAY^)lm0S!)8{W2o#wrSD-b~U!B44kHHDSAHSQ$N8s7Rt>zlZ>u^HZ;Y=A;eMCY2tdDwh@0^+@iI+ZJB=UcGKzd0vw7pv5;mxb95yQSN76R;c|@@i=yvjWP*NUown`GX8|{b6cij`=m~$*pUj;7JFy9z3S>%AU=!Bt>QRl-ao9E%c+AnT4c$>QGl?Q^rg|6kz=A^!Rt+eALe7JqP?cokA9~X%$Cn3Tt9l|9>+QH&=7s*(fwdOom_Ck}Gy%i(#<x#x9Jpb2W#)jg5hzVl$5w|71)G-b7<OTRRyS$6XI~6~(n97h_!z*6E%Wf&Wq2q~3x&|Ze)Y4E!2fDl(2{OtgyYhMGW!(S?pb7aBNI!*l#TUnIWrz6tLB_-Z;n>32_ImtThgmT;fPItXc=%*5BTvOUf?WA@P9pE32KNcujv@u2LTDWhS%fQ_mleHKz!S;N{DZUw%O`zXoZqRE(8z!8Sb5Liuy%41~}t`VSgI#D;%;I1TQCeQUc{GZwk*VLDrpv{}V|haat!KOXZ(*=Eg7%V#!^V9^+{ZCIPCetHmbmPh(-*UbRuxfh9<jSvPtu1XWEH?mH8n4rwu;e#=^Fcmme1Zxk<$@x8yG`MI*e0M?g-_%1MyjEr=ihupL^EHDMVZ^<hOz((gyB3TLx7*Q-!&WJ5-#wU<kegOIzfY241qg!!`^f!snZBQ?ANY1?#?oMUOwE9Juw40=CU?qN?Lfl+RE^ZrB>c;3d)L>*J4N;GWMvL&lh``fU&fw}K7TnO!213ME2d7{V_P(OqlP{H9`j4#@Eusd6)z63+UXgX|Jy<S#89V)+R1j$ZLNy{oQ`rw?HiBbu2H-IeODT<Cz6x5N<H)lG9@;g^_yc{;r5x$^KnmFK6HR&%#?1%VBBruuVwmMJKC~;i(qGyL#US#40H!jW0fU?okULx|0Nutnyji+r048U;ku~1o@~UirMKr!gu8u~99<=#pUKXc!RG!XpIc<tWr@e%RNjyZEl$7gN!3=5`-l$m711S_gv%M7F|Ee{GfS-1M5`Y8Z|D_aM2<B<fSeiOkmtYlq2sVmU6h313*s0c<6Z&1;Kkq0HE4Y;?dSRV|7Nx&Gj}lzL;RNlFUM-wC3kVZDi{e!9wngvf-0EYYL9b^j9B!po53D#W0@^+2j38Jg<~iEH*Qtx=iK+v(hx7>@?A7P*L_7|^*odhn>ey}(e?O6|EMn7Wg(!~)>H4Rpw*%DPM0s~sUg?=Wpxk9E1vy2&Tw{C92njR5l{p$NQ=+dj(tBpV8jbC=a72&prf)KothFg~_`k%nAwG4}hE#>|;HCvVL_nBYOt$*puRw)%uP$7c2I`rx8Eih9#eyf&1fdUK9~-<2x8^mm>>rP<vl57OAm+fr^0^hKlN~T)8sQ)NX)8RI@&O4G7Q4VI98I~)z<z!-8SST<(|;j?gZ}WA>0M6?B`6Jk1d5p04JZgYM*_vcBvhcdD<T-TO^nz}we^D5_zjCB&(XTWQZ;9RP@JWo!*oQZhD5E=Gh5ENyEhz(oC|FLT$}jIsL6&Ucy<^rmbCn`AX7KFsBe`>6Rq(083;oA=BMJ`93F%Np}$r(0Tm@<qe}-lKYq@EJm73tcBNkJLdNqBg*t!AjeK3>Ch@N`*%L|QZmiZgE}-7ilT;Pa(y!K{T0mCFM@N7ro63~WeA?KTlg+nP?lE~SI(CS`pMbz*8ngMm8@NmflVfsEDuSzgh{x81wg)vmrA4Q`*0JlehU^bONNreR(t#%~6t7#gR}+me)9(jt-*M+M8P|duTDU<HkD==u1utjOtMf~x`{*#EU6Ec;B<-9IPr;zByQ_oqB}xB#1cL|fte^*7!(w=&lu<$B5m^7>6jDEA%1?|Vg6fblAu&#FDuu!}@FvQVc%qSB;3I;};0w+sPHeRcNZSA?P^ImLzRirMf)+jE1ez(iXVQfR+!nzFH)yQ1#Un(hom_JRCkks;kfZC<Xhz_M$)KXDG?+v!(qVJr>O-3oOQ0RSB{#wChoN^v@`F;(^;w`%A>^G<+$2e5I;Iizi~B9ko9zQZpk7Oo&DOzQAFd4YL#RM0kCL_WR{WF|V0{JAf%$Q!j=LX(%T?Cuj-cgWfKxsIeL+(Qzuw88GaG9?IuK_nQg5u^PJh}b3&h?<suJzBY@#T;Qtpt^`BDrk*dmqQ?5ssA`z95rDxkmtIvG$1a*>Qd?<sbz`wKM)5RlZ{h*3dqtosgDQnDjunOUAEG{VkbdjYcO`E1zs#*qhO>Z`vQnSM!vPp)UBT6HC?ii4_sx}Nf~O!%4tcI-x;RVbhtBMV4`(rPmNh8(XVsf~Spm%1*IMKKC7Rfrx-DVz*UC7k$hhHN0Sh4Kf+7?xvV19d|Kk61S7snf6)l*Tqt27T3I%DqITScBr<z<1k*`^LT_92st~<v)aW0{<9RGvTefkC?;rv8o}mIt1tq!#sA7vzR{*>6a48Ph^gWlB^0L4I+7WQ3PCfa?EMscIf-g!l{yA6c#>6Xjl%tCmqmgLGV()$tSK<z{{v)oMkQO;C+9Q2+kulx8@CC6N%Ri`B<`Z1`^QslQxK_4aPYeMitCa>XS>BA#&3-k3X^yf@4;R-@;l70pAn$aZQNzcry$4MAn*_`Lg?wk_zwL!b>d}JZ}@b?Afaj2w-i{6ZYRIHGf7hz(G-Us~p;=XC@Ug4QsNWs2ISX*K#Gr!A4n93<f77eZfo1YA%NMm^w#oufE%y?atkfc!<j%ot;TCL!++IeVyQfg*EQPT^>3a(mK7!fntr06*B_az6>14TZd=Go2wFWRsU?%6-GSGjdbgLWgK<)XRyYj+=l@s>!74uL@^mgXCXH4H{6p>yo!eXui7ze!J#poKK>01sHIJlqWh}(t7#1v=2acPYwB}@UaQfha+eLLyBEWzt<h}G;K0p$kl#9>N}nsg0s8zHtPIihFl6s3sZfI?BIsqet4iR*PD$-AIXdzHH5iFq%^7u4MNlJX)f5}7i}Cl`F|N-Vx@|=0H6~<BEw~L^>H7c_`D7Mtm};$?#Vq@<v4y)$k@qABTp*$LVnt|%7GQw;bnm6}y&#C-6}&y_^+_#}TQCTJrx1BjM)8KWb6mj6HchT#A#(-|PFcvTqDJ2Lq6`9sL>|1~S7FxPt8gV?g|K2-3pq$Z&;H={K(UO|hT(Vz`=d`#2hN%)qzuXr6i@k&%nFNntVq)QBlfQBGoX01H>?&v<y5pY-1cQIO%VZ9zjGam$DWFm7Jeg7F=ya~MrO0+H50x&#X9}L{ZcS<v7(7yjk>U%7pv&HZ{5hvL|I7DA2{bW=XMniURM&iCKzM17JNjzN2HTq{0;cH>72JwYQ1#W2qQukaSvvWr=@c>_EdbXi8fFU=BXso^3MW#YnC8tdV37DB$6h2YxB!TEebnd#?(j*1wN@ZU4eR!rdl>;pwPyVGao4_e;<8wD+LZ54OCLXb0~IUX(5|Lm(0vX`mVvU0PL1#`y}X&vadeqFH+DC(JzybBv_2&qKT3cKscW$JFbIu3wej${(}F=E5FA?9IsgnF$Vl+1a3FonrXVR{yL}WQ~Ze>n;)*r?3iemH^cg9y0D74R+b~4?if{cax6;95_QGxDfEKn+W`f+$sY3hg;2-D0OjG!2;@27=r&g#$v(`D_|ZpENrXJ3)>a*GpkJGgWr7y#loQAk_!vCiB_fV-y(IlNQ~lafTpDnvxOG-3@)rqByf!diCOzI$;$U?Pe6RqS0{~FiX}pnv=&Y-7x^lZV|2rpIftVJ5;6{BE<rgNWSt;p<H)|D91`H0EpQcp(Z?*?p1tL(l<64{rC=y(bSKYN04BXCEA=KY6MVWVI<8t2LGRfbNN~Q({l3Da_U=>8C!OLw6@D$F!Qp*SEuZo9Jb{^*dm2>bXSrHi;3<#_pb#(U$$YzFzs<vn%mKe9J)yyBVjpKEXO<;_^jQeusu$XX<x=!Sw#aRX#vA_0cx4OuMCl<(698O%2gV3=vS3o$Xh=n@k`baBpDBajNlqh`3olU^OLI-WaVIs_Cxqx(`VUu05+U&FwP;!O;#I_3;OqW*g*22{p!#BU>F`Sv#pU9muX^<v*+^vj$3yPPYk^z`*F+e{WSha*}M}0qZsEe71x>QfP)a1bN;+1B(XMDNYTqJWzD4dZi2K1k4@mn!CenP|AH#n{jcEp&d#Wjc!mgU?74jOI<t42`|VsiS!-y^r?zqt~F8zr)o;tlydqV!d9h-##nhgPvA(jZ3~;VSV`$9O2q>QwkN$`aqWN82#=<}TNl!S~;`hA5eM#0?g6`}hL$)VV_Z7-I85E*Bnai~Uhyqga1zU))nALH$!(Nc@|5sXpN&lDxV!PO=R+lj>?tWIU^|y3{^CZ7&WTkT2rE77WX5Vn?6vp5Ehd;AOj$`<@i*?9t%7?3kI2mNgnV>|uv5prlD}rnss*ro+dZGw_H&2?Qv_>fiitW1K{Kv&yB~(QY|DPXofC?-S~)dh~&{zUCq|dz_HBoeFU{PC7BML1a%evGkkQnPqy?Z#)I6dHgMsb1Dt++}jXd>il>{Je7J#Ew`IF85*h>G6Cr*f<cJeP4oXrc&dyS(KZR=!zYlS+D3%|O(b-5)K76lO`XP_va6yDZiI06$|3i%*=k5<rbpVn!ZMb`Fn#rO2v+9FjUJZ@<8KHw&D3|hj*skY@%DEksi8>G^b4{DLu(CpeF|Z1`irq1j^e5mh%OKAhl1^|$8)r!H#8lM7iJ_#fiKJ4$%M~01DvhsU+oS$P}#zRI5=O-me)T9$QQ^Vrw2f@;LBZ+X$#*n#N{$e%)VKVz(QjGSf`Htpyb~(-zu#;A%_&-K><Iaq1qak5<3Kwz4*s-#CBX=E^H_<84E}iNeKU9XpZQ)Q;#smQYK5B|2OS7voH*oC$uzFrwKra=L6DsMfSMN-TdPSyQb)%#Tfc5H&7i$d05~yH&FCVF2eg2^my8F^8&A={yKTSms@J;05#341Q`=n*&RZU;6MHiUqsTaM-E^p`4*yyLjW^#i}*s{(<Q$b3W%744MA<ZIGg{k{)73oo`5zi8S^T|L)dSNr%4@zkVSxj@2GLzbc4)aZC6N+khmeY?iNjo37eUzPK7MyWUTu5ssO(D6a5HEYnACdkwAPyL<0MXh)cGt_MCjmzEXoz6E{c~F8CfZeh?xJ^SB>=0eU}jbD*InJ#7-3VQY*eJjPHqF<K2zbu)!|2_+{v(f+n^JqQPKIJ@%ocwvAIT%SgC-YIoak1QRg-u%7kj}6;-x#;LkI*NrAg0K!SX1x<X2!!3K#hUTd463M|DW<MAw4Iv8p4dLl2PKOc>+%=-w5^(&Op}l4_;7rjGo@BUlS764b<*5y`^b}C<NOb2x8xuD@bG(@&%)X5f9|sAF~*#@z>2wh^^|{t(icEMTZ`*_>6`!VY53H(@WJLA1Ud$ZLqHDepQ7NeF7xO!$lr)4Tvu444eKIM1ptnL)MtCSg0!KpVPkX}GGypIViUA04t;gPJTw8RL+NKqX{5ZrR)d`F1_71-fjWhGxuhu#jFIzQ_>hiu<?-$1MlVh469SWZvc}vAjtwJMM{I~ykjC+`dcRG-#grAsWP1D_X`di}8kMw<hvZINZb_mPl)u<46Q#~7G6S3yPm&E9)?THHgyel>`<fW{YG{>ltk$vY76^%HSph4H2^YL6^R=R<`9i?9qT0|cxpu0b?o&~WujUd1`dWSP9!@+l?D7o;TkVV9GubWnZ&Df(-_{>R0XQOr4hdGO3GjEF#`$Zz;Bf&Fa)9J&DhYy9H#&gi!2%aoAV9$dGA?T&)euE+3&2mL6TUZBu3-NG?rQ+=j!BAOt-Tu_gA0-h+_g3&EBy&e&>tfn#j(r9Eg&Ene?;(!wg=&1oM|&As_ba@AK@1jnwwcSVcfA$TEN$S6_#OT;dMbR9UUWyO$;56rkPe`Hk;!c_nJ;*Lsom3Sxh2yi6&e57`Dw2U=VQ(zxDPFT>IN6nhZ3T8^JWlgNK-{<cyw)0F3Z(=7W4vojO#y0ZVUs*|HXsB5TafhsveX=rd;^`zRllrp?E-A`0fwF58YXWU5=IMSzCT35;q0Vwq@A1rc9gV0ZS&#!BwH?{qOgi@Ev;Iv@AJb$`^AA0am~PUOv^O0Em-2Sl_sx5g*7JJI)u<|L-LCVjlX$4E-AeI6T!W-9@PcAvP9W?^FLF{6LE<&Lq0;y{tdsqxS8Ia)RRGx56!b|Qkj@E!dv`<yUPW_wCNb|KhyD~^(hv_=jjUS-(~)b8_QonBhfiC)pOD^CA1Otl*H3>Vso3>u>YpQHAb+6L%_O?7eijisv{LS8dFSuVgY5Vh=t_;O>?y-k^3A?zmhQ3d#WCo%vOnh=q5x?=T<aj9YuVb_T{yTV%V72AP65R0pP(v7TnjFlVn0yX~(ll?=d;c5uSD!wFI5{PcAK@5tMK=~PAMQxLK!FYjU^!Jc7%n(wvD8Yi?m;`bZF9Sr_W{6^7X!YH^0eOQ65c=$!+Pe|~RzUWoD;rx}RBh*&OBgtJdD#YPHo8#@E&VFxfX4&j>oVfmghi8FT~y^%wkPCHKIjUBM#bQ%+&K=@uR&Z_TB2J#V}*7-RKTqUB-&XZR~j~Dz(E-8>j0%;kBP2gBPo|Gg&%K^&@8Y2?G*BdAn<frBc<3+%*#t}t~V%vkUr5>EhDKBm)|#<3@a{#BdrLM^9#v|IYlj~)rx}2F$w;B;4lgbi-8(+)eQ|nW4bR?!)5<RrJNemM77lJOIJ?LR@B->YMGK_hj?#{b%AuGWB=w44+4cS?lu;1fWN@eM*KuHljKdN{=!)vG|0<|&J9RCt4ke=<>>*{Q?=ShIy~T^xLH&Bw#gLWH$nk4(~yd8kQH;CJjq{iTnt=(&s{2E4-J_U`t@Z|N$hdSRICY=UdBpOoHztf*A^ih)Z7LUgBL1gT2Htsq-FM4Ny+Bw3xRiCc>?dM7_5YY!U;|a&RU|si_IkQ32c=I5zrpkf;k86*yIQK6WM`u<?^R~{;NXRU@i|`0AomNHx)|)bb;y<wlyxFp$(bxV-cQ@p@$BHivhTS5(~u84lwHhW7F2V^V=Z^D**0;rj=GSaL5Q1?N8#c_p1(%CKBbFF16Ok0Ulgp#i9*GVw(FLkVbYwh_67m2=mo5$^f-HvjWZwtz&GPW7)m8gM#HHNlJXU;^VO3SqWK1$}H%6;yr=VDtI%A7lC_iun`%0B$ur@!=mDnQ)?rw8x58B=@@$d+N^${5sjy0=jT#PFl3)LDwkA|SI<kulSaW+t^eTu=iS9UWT-fHx%vIO9tM^5&qr=}(tJjflkLn{nkOCnQ4ugb)jhI!<<<Z6bz%)P7i)ohOFbch-6R3vflMu__Z&de>KTg0@Y!`4WZ|N+HzQpEdAeqnivJ9hwAO`laG2bF?=o>d#IgBg_2pzxERj|<6wW-iXw55$5!n}4DI6o;MeF}R&pDxB*N-or6f?;Rj2#2v;B-<z;vc<~$!VwS?0RQ*LIY3{l2&_eIl%BRnZxS3Iqy-bo>^5!SSDNKM3_Vh(kiQ$^^^Io>zdN9n$8}7TbNGZ&a0nbeyDT%;{=KIDcwB$Od<eH5AM4~5*5L%=jfYP%oH8P$*e%M+ay!zKV0g3s0WdCR+{x7XalnW4sydT(N(%S>P`Qt918aE<2`!}aPuBORW&ucD066N-T39b?~}YQXcy;8xiSlKacR0iRul!BV|A8)?6788{+L0+SPf-jHd=chrpG7W@FGAKAX7&NHQ#wS1fG|CBbeKO)p0+=GQj?@`SjyQ6t(e*Y25|UYVdAh$Mz{rU*V73Tf%(Jyl4n%d+@n|H4-LzQ!^vRgJlEK$u;tpKqcewW*ptfjYQrZ+kO++TCPs|*TtHhd--#$zQ{!tT{qfsYz`nX_ko3z`+*n@fak(x6)JnwVyx%?zinygPjpKp8oaJ~Q$mw~N<xoCfBrFjJ@4C71T0B*6(8}^{IzzdevTgHU#ch)#61JM5Taq<edEUyCm>rYZDb?OlnmhcaM?|z2_H0AQk`W}=YUlMZm~``+kdV3r;@ul8oz|ucCIDEB1850PlBGidPAaLVuoG*M!dx`oJuA!9Sm`&Fo?&`7i%vH&`fqtB)=m*SVIc2geYamsD{~~x?q#bCdp`uld~Sk&!v;K>TGAxBv$^xqEEGgo8dvQB~6}83sPJDQ)GuJwg<JxT@C|`34FglC6jW=;`$YorEt7D(>r+PSOUa5ydF-e`ON^*WE>?sh<EFX^NM0b(;463^z{8ZpVA0x*~v;p9#izq*)fCd&))KXJEEhU@On=<;-#2gCFrf}IudIJP;TIHqlttuAWwL?XoYQHZ2<(2Cg&F&yY?)AY)Qh9uU56RP0Fg8x!w;Qr~+;4{NF4L5fM}&;w^PKe<rH;z6ZqXTfe<FKgCFoPTK1T+>1cw_~3-A7Q+%*@|VhDE$0}9$UChG8g3KnA`yi-;Xt@}|8ISgvRvK9AC&)v<Ctnac2_qb)xrqKFw#K~7I*+AArMLtUOdpmQ}a@=kp}$)G`&>3GF%8RCr#P%mnmhamlGN0qW&NPpFxvkS^gY^NFqVDu8n!5M+zv^88e6=+$#9brr%nKG@Vke#^8Gj!2cz^yK0a7XcY?leB5(0#R-S;=&?+wSRvC07{<FGKH3u+`x;@C6M%vE`P;mDlDLHIt484FLzQ*V6<A6vS!RWPHNXQ9*MD0IvwpsdY&s1rL3h&SF8*$(i#8Dn!S!H^V;?@=15wItNU<Rhi<wtgYx4LAA*PHImVwY+kSmrxGqSy)HyF@F=qvM0x-p}B;-NyYmlLy`#7}`qDLPc}Y5+nN|N6(d289*d^DUtqqB*~G+N$|T%mX@jfmz$(84B!yn5xO{unPPqL?+hQEyZI>35I3IbMgDZ&RfZcU#XA@?cb<my}0)eDabAzM$jeC(gz`q1F)BSt0Ty=+UDsFaO^c)7$^o_nt%z7C~@i{F)APg;87MS%vVM(!AsY2R?UjLv#zBiUY<=4{Sr}J+O{h0=1>OV3A~m-hyMvbpA=z~o1l0Gj4Q_=`}EnP`A5{Fw#e_T<%80w`TNPZ=%3K?tIV%s0#1v{kle1`yZwZnStJKse2`R!7qu86rE(TIz=k-7l2;RD&?fQCM9x@iUcf;f%TO7mJ{osT$6CfNcE%QhB7<0M@9^C{-`mVO(j;T!{{j?AFO6;p^YAy0<dYCnGLY*==Uh7O(y`f~?VncPr>@}ik~EbGOS8v8$7FN<k4Ud9QAW1d?Y%`NK1HfqmrS5h1Yg0}Y2)@bojR*~cXnf=;E_~pRF6mLLBTb{^E-p}Q;yla7i5;;fcP#a@U+epJ4$4E!m?lj#F+h#-n?oE+{}9$O#%@A15!Aw54%b!CNl?(d^*xO+Z<xj?dF-FJ|EtW2Qkz5nSuV$3Haqq02Qbrhh9VO88<GJGLfOK3gl-Ai^4uJ8BoP^q39CXw?47Sn=E8NM4X_j0rnFvy(NmDxv>++e<EVSi3mt!B1*`z%q-B_1N>{(RVFQm2(thp+-{Q#MoqsV>=wDL(&%${_AVKAf!6Fw_f#{IY^FYWk*?l&m8L6H#9LW<gKAvfczU4=!&8kr5FOK#Qrxbmc}xf#aEcyDu1^RaD7{@T-)aPvBxqfstFiU7M1I_9>!vfKw!U(uUs5;|ZiWd{l1_T7`*U`%w32!=-?KkO;m!4J<ru*CsAiz@p%JDA(&c7z%`OZi)8d;5E-HWTkK{PxLbS&N#no1d08v9|7m<^PU*b^%>CgMi58-(gfBq7$h3!hi+FWGjGZq?xw+&y{W93smQodDtL0-1D_`*N=v*J0kkBf_wSm7L34K^=sE-CV~pP-R`A&G#2p<Hy4loAZkka59mEAvosL0RDwg9fK=eDn)|Q<g?IU>rXx7H`nStZ2GXzJi13sZCg*Ij9)c*Q~{re+R<5tA##wob$LV7k{eZ0t<I3`zgfiOw~mn6OCm95I6N$i2_PcNd7wjuh~^mW3qN_LJ0H0V;5tIAw}sYJv&=JSa6TNiBiATDMq%j|MoSj;^+1Vr8KN&0|cyiewk@oB8Fi#zGV-(hLK(g$IME_5UAskoZZ`&>KLwgM!LM)i9>uM{8t~zhlV_K>3W)5C<=5j?06JvO3Feq2n3JFuD`HndvC|nwQR*Cqv9H?gz`8x1_)Z6JPRq%M}<HGg=%J!59)~g+hX}YUAhi0^&ie@iHQ9uakQAU-F8~P1*L$K2DT`E=TLH1I_MA5YFG*g&1~Mkit`~Ql+M3q8NHCeYD?}?+##VP(qoT1OIavOByvp2|I4qnK_xgHoS8fC5yP_K0+&V0xZ>Q}g^T&3g}}~dxg&5!+v0yQ190mMM5Qn+{1MVQ>hcRH5kt=96$cyaGTrAmwpnX6=j`Y$>vVZ^J!CuxC;P-RK|TXy)dwMmA@)#bB|FAz`%bs43cG~$IewdH-fi|4AbKO<oAf~6cD&dI?OqN@{MN%uS(-KA*s+ket$~WIwb%&T<O60y%8MNFA#Wf?B?tva$zV`uc=PkJyye43t$CDBBTcy@_)}VfB!k9vXiP3{Fn|@|s1;L!;!ZWZ5(KL9xGYA{OonP3Ktr%ZGEj`xeE^*`01j<PY^Z54H1F-Zz!i(kw0zHkrSAPVSMGC>+rQ&Du?l4O=9Zj%>yY@eMO{3=*A7Ne0lNa!0;2)}K!9jNd50eO00kNu4d8&RA1cekLsS(36I51Ho`lLJ76VhQ1|rZfv0Z`uwi+|RRv$|c+=Xlg8c=cB6+Ecj9SA@rfdxsGfwnBly4|uOVz>ogHUK0xG`e9zNufyQ<R{R`lo86L+J-7Cgb5Z%U((PZk&`Ides*!Qw%yVTkr$zxhV-A3)@k3%_n=#i`or4*BEsmU_4&`j3PlmhM<s;wy%=Mp@-n)x=#GB0mOj`Xzj}S>ufn2J?R$Ll-MZZxO#aFFKOMp;Bdl-EM{lf9N-CqhUg=kVKQDz=+Ly1sS?!Dw-ls01eAB{urJOO!NGpVq(q~_U)$RK?>-&Qjc!3i7oNv887^g#7T{?vi%K6@#Pc68At@fisT50{*v)Vd;`lFS;>bcmz&>E@~Li*hP*Z9@Sx6oyMYybKCYUQjCTHDqoPB`nNbrae8a^@jwECXaDzyNC~Hcf#)6|JqOeV$#8szuB2rUt5Bx5dRcW-K}5u3htc(lk`X95<cmmmjOD2M`Fv*L4{vN~5v|sj7#0xL(b<aH;Nxp5Vq<xIkfqIHe0iQDLr!?k>G<tqvhBnk&z~XqM9<*j$;M5ST!r3t|wcW7*u*U`EvS2PC_ldB8}T{{q7TfvV1$stdjvNP;hF%qoy&QT>3TH5JEkw>2FWRd_&*(>P9}aSR&m!kRhQUFEqZO3tW}-s>(*qrJHyfQN1efe<`SZXjIrL+3N%2p)7(9LlH_l6h03g{}%s=HD?DMspYpTh;}*<}xorPLzj}z`U$J5H7pi=b}P|h=}T5(nXW52^0}`aT@It=0z^^r_&sSB{=Dv_HZdUj^ntlg2i_+NCmnXDC5c*D!wotX&!g<ftk;Q!`WTSbwBk%ga!@~mIx0G5EI%Gu^aTkRI_xJ%^d%#=CLW9Q8Q64>_r#Fm|j=pzmJQr<9aSK-CZRQ4K_=Jeh>jfJ8;-0%-i$!x4fSA{^;Hyf(e3wrR#3XvaGgDSEF3g5;}IC3#0q;B{2o)bRp+dai@Zb3GT_FI@_1J_jXq>?CF}u*J$ImD*TRJ%|urDkOv_~L!o{TIt9VfyE<@{{+Z;fOVW*eNhl8KAw^L8$aTJ@*rSXOAHF1%z_O&<tQpg;ssq1rfA@0l9iM(2xf><y2Ve8kjyVGeJHlt-!cwNb#7Y$jE0HLtRN}65izL`RV&RJpfv(o#=~7O(mxq=arRB0Pu$rpogbWKTEe+YqcpMZI6ci^TqI%|$F~0gDee`?p9U5DiZni8ABw(}r#M&5n%H-{gbfZKhlh-h@KJgeObSY_MZuH5B+#E&={Z%Rp7&#RiF)}4_o7n9s@jFT;biNt`W3kv#ifE0|qp1vo{lS+6WS{o#y*5f38`pI)OxJWDAXqHjgoNpKZDAq77A|V0s(ZVWX@p@435rg|!s1$RA+!@^(ummNZG%XIN&^X6gqf+U)18TW%W#d}Yz#^Q(vr{#h0$zjS~sVg>TYy`WL%7O;alC4N9sn2YC=e-JJan`)u0O^O0&kOMLeO172buANT;Vgp{hWE?+Ko`>rO~a?&SrXUAMYdyA?BQmFZrWg9yWbLV}`0r+Y1QC^`!;F0-i;;ST1)U@)C~IiAX-B4Yp+77>xe0*WoprHbIa%;#|9-$k>b@zAvBcGsj~RQ&Q~j*DFsUzCgK-U&;h6Vgr;3JxAz6{E^gZ5$kD2>@~&1&Qn6fkR6u6e1F?#N;<VEnb*Vcc1QU%!c9z)|DW+mmzek4Z~xYbf!Cr%t$|CB?kQAMM@hF&~cm42FV1xJBJTvgpMC21z?R6xCajKfCW5+o3vF0XjK3O9-)dqt8NBZ0D7cg10T&DE8vI(vny5-lO#r0DbvsjkZm@Zdove6uPgg94@<Zyi84->!O>i9nN<>_us37nQ1WjE^|xGVc9>b1O^;qNhZepG?-fyqI;nXO`xqsClkUx1l2SuLpKLh>!iW}mI1fj($8!?hyWzPZ<`O1yTp6cDjx0mN5jm}MLO9JD)>duT+Mva)I5_^cu%NVB=sZM3yheetG?XCtl&^on^Q*tdp7D%Wz4*Dd-ENb%QIA?UM*Gu47|O#5eR~eFpuqVkZ=>%0XjA!+Usmd6^pBZ?>x?E_S_uMWGXJ1M3hU3yb>=}x*k^o+zpwXZT%&O+D~xYFc71-^)$2=3VLy3c_oKtm`LS)tcJq*;z1di}k+P}xB_mbn6=V`6di+G52Z7wd|CosJ$J-E_-P%ruz1?C$M%VzW<WZkggYs2aFo(n8RNEDysJ4tYBZ)-Mfn5lMAd3cH_p_;}rfsOZ!CZXx<<OXVeM6n<sWw4f90FDSki(f82*PMy(-h6sR6q=-R!M4!d=4#iPb6~YhR9P<^zri8B9TZGsi>%cyw&#=ot=}vqV!8qG$;=FK1zZFNkVWt5(#AGdsF|kl}*wX2MCdV(7+M_gaz9}H{+wPlkrg*-%IIrLQ5m3qtn8Vb5=>Ctxq39Td7Zn4-o#VTRJO!u)2jm>vUV6*BGmf)8{{rv&Og4>613f_iEi`rElMq{;H*tTIx|w`7D%kQs@yrtyaPcX&hlHOmFwZ6QfO6TE+d^ZZ#TVu(pBj#e~G|Q15m=J!$aJ7D|HyMN#U)TB}7M-BZN@X?vy0$7e%qkS}T18{u7y4b<3NjJAnLqllX0QyD(5M-CF{^}C{kO!Lv_<jXfv!Z(}l===J%Jx=IW#utnTJR0N+D<(lo0)<#bB$)$@R1_c_JOWKbbHJB(v+|^lydX;S42uH^jH}6v?vUvmM=*Ujs${_UtHyyqmj>c049utF>vAu3aa|sd#kmZnh>!=AU64rPAKn@oZf3wdH_N(IUDhI+0*|!KqHUUn0e$Z00k?=ozAi}b#g6@DTHegb;X>WZL4mL=(xgFCm&_}fi*3emRVdg!<mmDxgjULQ>=?)*yCQs;)c=t^Ij3hhm`Z+h7;_GoIWVAj^2@8=Q%A$9KIZnhi{sw@Lw>Q&M|r|ZDbtiedyp<bjdCrYSD3luzsARmq26;$`q$PO#@(a`HTd(R1}*HzIK0#)#|XQwMqhL`q*0ad;f~7XT~b5OT$zi^#U*8$v!+N$&kSm}<xrvjW2|zmex+Qquc@w^)b~PxBo1v5`oiKjoq0k+NT*E=GwgdB<=(JTkM*BEu5O4g&_{1l>NUhbZ#^TmteaUn-6qAdH#PtuvC)~D)XzTt-?Ui&y&ZO0Z9>}u>TVBmQ8CFp{kj}`_f}nN?d~07{ZTUblNwe{|C;H+pJ}S7qS(29wB0pNa{b`za{RhRho&Fg5vMDCG#Km*UyR}D3vZVOwdUhnd9N$tSn*4&Bh@ghgmD4uSeq++7#EynPq1J7+DZsv&p(e90pmhb%@+)_Zb;?AY3_FU+BITpRB=aWSl4**V^`Dj>#NXeO`Tv@K%WfTL|3c0W_5?|jFh&8E)5P154X7rRQg;EMzUd?g&;;3A~g)7tyGG*4BDtWb=|={NQ9O#DEnpPd_GD3VYcmo6^vecv$4K<{baY}K5jOG7pt0MLIwzD<o{r9Z_fBfT~UQ1RS$a<oLv}yeOPxq7!mO(7%-|rL|52|C`E9%kLF`pT*Zw7t-Gl7m};c~00000gFpZr91=+c;&3z=%Az#giw`8iN74z7gbAaSpg0PuD4HP|Wh6nw0U#iN!6pF!glu04w|T)Xt|;a2S7FRQV7W~aKtPCFe!}H}&n}iK$3T3B0%eqL;63{PC3q9HumD9;bF#p!NSMFA^(>V($`HKW^e~#RB;%{f7XPDdw0S0G1jNUMcm{I+iWc<yF$ntY@NWZ!-iYt>!mr+6ypEro(I2cX$=M>h@bH$@w;>byL(W6iIqco{$YrVeS{Um$DfuaA4zhfY)#$JL26~(*$8lL~2(Vm+G1$u5s66h2^Xg86#0#;neR*v`m=BC1PRep?+V9~NS4hq>btMc^H04$7=k-A$b}>PCl-eaE<Ip|+kT^^L&X-}C=?8xC7~CsrS^MC({K5KtrO9s2$*kh7mvUgD8rLbW(;ko>m^oWqV~iHblh%#qUVZ5RAh$G{@bwm^^V;PTZf?*9vZN~sJ@F;<;=xt;$~YkODO|Txe^DUDdTwKDeF3!o+nT3Z<vLi4-~w2Tuh^~`778Zgu__u&FiChLsGTNw$$9;Tr<RPUcZdVOgd=IT>Er+lv?yFDitZH`%I$4%kD4so2YfnV6Bn;|xc4htM284nji!^;_n=~Zbo&((6ZqUmpPD&fgPKF}p#PchCB~z}NMl}R)@8^g=Bh_us*XrnYOdDN3F0AYrVh%@`YvtL*Wr))6rho{m4BsWZ!lnLN&QdtHXmsxu1f$$oMkp?Anlc>m>V!cZf3pa%O6|x4zcP*H|jx_&k{|hM2O_7kp|qplUOKiij*QP7D&cUJz_M){C+x2q_N}Q$^=)*pQ?Ok7%Tf$Ni|w}RLX65p!am;<th^TJ{}N%6R{;63J!3id~&twW3}7&|5YJHAP*cYBGjWdk?c%!I(fi2xZkQuy(=&TZ#bD!-;cx-;_uH&s>UtAXYe`YEDF$(;8=3L=X8B&>KuLFRo<bogTc*sx0^JeG2WWGw^GYh`30VsA)TD?2AAGi@R}BJ^FzQjO?3Tc!)#KXSOhI)n%tJ<BRhN;PkM}F1aQBAwmH%RN^jfBL%*<a6nT*wy(mLe;XdT4t(@DGH-jw(d@5)1Ibh?E|IC4NY7*fahdH5JgaesK0u{=y8m<5E;J+y#DQxfl*x)*3B>=a&oU=>gT<UpLwr=Re&PxAn25GXwFg~3pa|+>THbEb70msV_4u4c>l9tAda<5z<(mIfnRTskN%11Phy?D=sHRlB^TX`@S2Bn`mYe1E|isVMBI)a512Ffl9d*rwyJ5NO`<m-X?cf?-EsMxfeU$CED9_!#DCoR&kGS0C|K4K4v@gWt~fH$PZcv6<>^WLi4YaPFBn_w#mfG~wM9dkit@!i9NN7fVxjK<26qq3#`RCqi`5>=#-pP06$t2Yz7aHY18vG`{#U*ByJ5ETD$3h7*1b!Wzqp9zYi27BxHzz*_=TUOzysYgcd&~rxk9tJ=vC8kY|VGfDAdv2(_5Wpyp)ME%#E`1nt_9sJMBfe~`X)0{0j5gpM>Xn5(lrw>`5JRwHT8!l0#T4k;koR~adE@%8Nd_U!15XT$d(^5?g2lBoX~<Z}C%O{|c+T=G)0$){!!$g~Ff^@*wFxyy<^$&PK}fxYkRwEr1Je?_MxW;nsy&K_ODO}$0l4wsQuYZ-H1`CmQ~Y>p(M3pX2-~aYs`1Fh37{`<9amW)CfFz^aii~qgz_BT6>Doc5PH$OO997muZ~XiB9K@&)vlaB942>Oxn~Nq63VB{X0VM()kxRO^y^C7PFK#K0p@ha3;8N1Q6C2!r2_?$2sD4thGb$_j)Ku)Y@v*FeIfO7FPE_O_!4_o=AAeP4jo8Q27H0{{g9qR9qr$pp^3#{Xk?4+*lKaShr5OQc*8>pJ<N^nmIhtYi$UIu8jW}_8j-hM*L(DD`%rnzb`Q%_#<ZLiYwNa^Sz;xx`-!hBf4`E`Otq7KG23KdsAOhPbwtue7h*3KPLKH$I>{7vV0b**9_URum~PW;Zy3?^NvIS6SaDDug`rv|8{~NkA?-3S-0T*N#a-ZBlvmVS`$)bRIe{4A;#*mml_<em5}Z*v=>JuTj5bR8EfCa_GF8S&+M{&_w<UAEd%)-krh)7LNfAC}%03LDr15-|I*gVZM#Ltd3|{Xl>9frzpf<vDg|DcYSY~Y0f6n$1BJTpzXjV;QV{tC4hfUzS1F&L>c4b1L%z%P;O^@PgSyg_bVt598^fZl&wx1p*{+aRo7tR7gBr9r+a60a(80BxL5ED5<Pu5wUYAn5Amc8S1hKvwn&!dO!ME?a`Pdi~DTIo!5<PocsIgUl$e`(r{-v}=_taL1YLNjTQy#bZ^%?OEyyF(k$-Vn~(^e*R|M1dXFfC1z+d(ftHYU^)~x__$WWdyPH;r@>axvi~M!pmz<KfU!CDCSg<Ami}wi@MKw`<f#&qDEvY#@@~aHy^5mgB(d+BV=M2NgoK$AU8rv;iuF|Qs<Uk`mNI+;RuYYpkx<8AzfTxqjkd8$C*U|Ct;_P%MMs7bWxpvpP^~@3fU#KR|gZTBg0*oA7HMC2lL)g>gq(_QF2&0=dy7Lj;psZ+y7Eo8!*a>w<j<(%L~)H7&kk8U-M|%2!yQU$l~aRkIF1S6649VJ$X6d=Ri;}p0{XVqJpo!-X%s<@d^{8m4h$O?QjE+mvxt@&To|4a_r!}-B^D6L?Hop8a<SSXCMUQZ-AkPe0QHsq#2E6q0AseuD@FC7Jl-LM?K~~8b5>p1ZS!R%}UI=*Ov^@^r<LIaM8FoqumTfo<2J(xN7@k<{GY6npH24XF(Ytad1$&L$vJmD@li`a$hz|u@T_-4~I=N+q>9`jW##!5J{+dczBj3-UpYT+;qfkW~SVSkRhfIw<VMyDpVNP2%r&a8eL5s*(g*HX1!<C*^p~eB*Zakwm$+JhmoEsF=SswHx498KZRi?-mtGdoBz>Fx3oaXz_SDVkvfZ2$ub+W#|jxi15#yyqDs#rCyrzU@i{mJ4e;tTO}MVwM!0_uhrIz8q#<OUXj)BdYs>*sfp9bS2pbqrFo<qLwxAngFHT0F-f|&kl|8Wow-mjuOY**Z0z+Zq<W?<v(L^wIVe+7g(To%l>T1%)<GLGdk`5$>Iu($3WIkQMX;N+vsUL^1QPZZUJ2cRgkq4=8XWxA{{nLgT8R^XCUgoburytQPmNK8LE3(Bt@^Fz(EpIuK1yD$XrG^tQp&<B`e|lJMzd&LW`sA(|7ssjggh@`fBet^7s7VSk`m9(XqC_RI1tE8t;NoaRQXYoZOq=Fa)T;i|$W*x96z%Vqwo&d_x|IUdFCirckLs-MuOsSjQIY(P?ojz@SM5@mx>v0Rm&Y!dfn8+MUV}ajVdXUP@ud2&dLq`(&Z1La>zWMwljr$2zYmu%8TIEHJu%w37w|!JZZlmi7OFDhVl{1KGKnVQc6nBT&^!kuY^#mh2aO1VFtrPb%ga;3`!uKn?u;1?N)`@Q>~Rggd-NWPmOzrE;}oNT@U#2yklVY$nxg~u>~fx|iy|D|Ng}VU4vI>z112fZLs|?W!x%DGuSaD9=Bzf7{#x&S{=do-@0|I4BRhA9RCPT?Rx&xJ%7RHkELhoTGdWOH<tfJ{>k3`LR+5&cLvQb)QKL*?+5o;~{~1hfL)fo3fo<5(@XSub(Mq?W0{h4;k@sb|Agg9;L5iY6)Q3{@vN6$j;_E2-z)3{7@t603iP*Q|-UvEkJ8|orFgE`h2=~5c6`e>*mV9G$GkLO(MAkKtVQ=V=A^Q1@FoEwUZy+GVU87Mv<o>{g1wr`qw`l=&8jSr+^CAJ5rg|HJQ~+$o{`CXd!?Tmw!f!*Fn;?34q;GaGWFt;k#cEY4SGVj1P=Mezp;A4JkAA6+Ao=2Zsij%ww6kGpl?OsZXb8H$6u+odWfsQH{%WzhJ+ZnNsvVf>4jU*X;FgZCx`Qg+|Dobp1;>tVZq-T7ZPm&l;8S{FQ#iNLvgyT>X0}v`o2f}XoeY=_nckXJli*yLvJ0tbl04TqNRrrcgU@%WxX8KPwjWo2C;_Qd>TGzVLpU?m6zH~~@YdUMWI=V2w{zM(b=~06aNndAV9nuvE|QMYormm;4|${{joPD*VzCW!@ZkJA%(yOIBx*#r)G2|FfdzXviS?q%X`{T+GKC<X206ffuT?`vVe+|HxI^dYbA_7f1N|vwSE;kzI;CEkN;zrRA216l;e2|d@OQ)*&`S(mEgC5kHB;+^sHE~u7W9jrZIB>$E`<y^<~CnmqN&<MgiSEA7Sd-eNmvZlYx;*7)(=TSh7ut5I77XYD@;KWE%i@on+E9EStSt-sQb!q57nCmIw^CvZDb>B>+rJyr-eC3Aj_(H%Z_fBX5yMPIOXR(e0R!0gXWJND7(it0(l0{59jP-h63WOiXw(#1c+8A#=0JM2|hGHoJvlBFjP6IP-umlM%6;mmOIKz@C*vKTY3F7#6YJwk_j}F7~7a+kC*o2aQgHW2KDcU4pq+c>=vN3l!C~Tujdd}v=;8N`Bhv;&9*(@rVP>1JW8@%UCb6-PpLj;D@>fE0kNCUnbX3~tZQ+|M2q8-XaOGY2>cI;fvH+#O=RI*sE>9zaw!ou7&5j^YP3GgREcb(jp8sy9G?@F1Lj|q7H=d#LwCT;9=nEPSC6yqd2-13Tp2r~g<rNK4qx3_21KDdk&aS_WX2Fo^P7NZ7n}rsyF(cjp$Sos?-<R`2g#6tASO<{J?fZoga6y0c=TGpxm+hYd7e1syKL<fiEN7}BEHx@wl^%1D0Mj0WA|KWO;oFp)LYpa{~dhV(h%r15SVv_QD??`B-0hSAeEa?rPJhQoznMkTGs8ESdvh{v?=gBGyhxCMOtvLKlTdqw84NmH7<6rTl{}u4xnqz!Fe5JBmX{l=`)3vypwG~r=RTtkTq6$s{rG8O<0gq%30T@aY<_V4n#;>6U|{qf1{_?ecM$ts_=I|COcqFGJ`&qxB`jX?rMu?eFz0@BZrub@kvN2_0Q~PDRg0x(2A(Yl!}>CY%UeWT61{1nDQE$3Vu~9-{jEM2rHcy_`#6@0gViVjQ03#D5Rq()r8YsCiA<KoCnS;3*_=dT8J(*aikQ;gvQn}whK4xc6oJZ@Cq6Vu-WkKNs=p@OrT}T4u`X}cy=gzUL9QLHO*f#2HVO3rml1JA?pps_W>pXil@ZZ*vXB5?j1~p#f=y}DMB$W#dL4dgYey9OkUa`-@kqLi2yld)@gig>sz~LgxNaipp1tjYx?fFXl60WmUm8=(`w*HR{95hspx0@^@_WwTGse*xRn|6U-o!pELfM*s_=c2UjY7PLIv&ELOd4ryMq<%wNj4Tg^Zh~OF@P&L;O&be*^DkQrdQ`>Ih59j6U`LO3Rp8dMYfAV7<~bB$nxgaa~I-_)D27d^E6r!pF?q8zRReDaJV4fu={L%qybhRL+5R{Fgcr&4V$EgnR>v3++dkO2aRwVT>dy!Va`8mX1Wr=mR^J3JX9CxLU?1yYQt{tKoI)(&Wq17FuHxk$r~j9QzG1$OMp|>>m<&St6<-*JYEiHYO*AijfI4DM!NmZR$h?2%*PhOy>tGpl->FIO^$fDmCNT%w%PccK|)63X=UXlf@u^YFeQn@t#)YKAuay{=uWlZwL9>IX$sA@nue}WYbl7P+kX&q0$ptCexfN9kEwMr`#KQXT~#wn_kDcQW^C`C>#$xu^|De5>3V1K`>gqq30LzTDoE5H?iSf9Pmn|GP0XvApL4m^AJJ#Q}ZuYdXdrLLaK(dwKvA%7nZoPu1ZLP<U~;MudE8CI0@A%TwDATN2~7|sdhTyc^p|TRms=(p}khiv7Vm=P~Z$E6?{}Z#LUYqQ~@}IjFr$?1`z3y4@|O9?<S^;z8PkmS==*;PQoEj5DZ62ugx8bmxyNlZ9M;h>PPy>tFCvj=Fy7~Dwq{K^wbTG*e7Q0oCY%HSdxkKn@lQqe}kn{e-lUl1PQew!E#lYSB5-(wL3&#Mxp=rhhgVs5qE5hdB3H>h10=_4=(sC@JOIht3MBy*x;I;+)~tOvh)GMnoh3cs=Ik7*k&N7w4wTkr3{Q_0MhRqoXWYrI7j{N2o-mu0U!G+a>WNRh&o^($sQ}o&B&{yHZOnF*a&K%oY^i@87p;*3}e^pM`M-bI{4R1Y3VhKkvy^}7)x+)3duNI`Gf{^@QL@vMS${8I}rE?&1L)U#0yjC(Y0yz=*V$?6Ue=C**=`W_>9wGXzFbbr{<QWEFftuYh2BFZ`9?M?rK4^OkH!tPVw(F(dcZ)q$j1r`fjmfd1e+ROn=`?oh<aiXG)GvXe@*Rts)ZIe&5KlgFk4nLadj=ZSk3s)P8;fLIo@@H6F&sC?`Fre)lrk4zaSswD_@zBWi13U@1?ISsDpn22;^1@!A6;N$IZ|z(lM@jSOegXuc|7Sl{#90y3XMnP`vDES%5BXSrY!O`RRZ0BB4tgwY=Nw20S7%J|e}{FrgCK`L41LlSfDFm_AquPg4KKsLT{_cB#i#KorrwL}#ez+5cRJcPd@{ieD;qjC?a3_!F?hFvw|!{7sZ3DTJS@}YX95^%rxm>n2ha2KbDMq;7?qYK4+*u=K|YwnakTL9kd`k;^8#5CrY4su&g3;vF2L-sZ@FbviT=2{Hi?bef+%o$&}<dVf*v@IyZ2WQ+%7r|Ocnki-CwCr?YL%xcr6A?ZrzrLX~coAW)%?_t?Mp1P(CWhXxap1Jb>|wWYiHq{uz&*?|gR5%TSt7VoLABa}lbuE`r3AAJU6T}|LTIz_4lE@DSdvgke`g&r1)@sOTNBuR8x)@KVs4G)xj=kTw~RQ(Y<>bc=st4iQNqStY3uGz$v#%QGUozdRDcv!`%7Ic+yW|S*kRyG8fZv}_cu9TQ6?NKwg^8T|HzkeML+xq^9TxW0DA+V08QrmOEz@XnDuVzc%5_8ZjV#ZR@d~Hjw?Ro`ksg?!n1tL)!dCNJWGMvFs59oK=3iEi)y-3ADa)8jvUNk3IgL|`i!`nr>>A=4vk}3EL|4oQsKq%cA?u^-;}}09}8F4+v1OeWVu}HHgy`mhli^QK+jr$GClS9OvJ@>0~$<=2_ls;ik)Q^MGZopVxXO0WgG;b(HGMsM)@MOrsE=s)13_~)#k*QH&)N7Mo)93XOBf7@W>^zyqU5P+!KjPVo{H;MUHRedQ7uqxmnjJRGkAAp2z4VfXsG^X~WvO>yDLJLHPPoi?<a$m<edazJ`xymt>NE#+MZd{z%RZQq_v-2Q_Dl7XlI>8t?&*Xz}0G8CYodKc2stEKN#Nu8|W%Q8PDb>z8tjfRHK>?)4X5%WgQ)mGPrdw+xsC0|cvdsf6fzX&v`&3kRkK*3>EDR6z@X+C%}f>UmA{=H6!<OZfs~68|BN{5e?&`u&Wnu%DSk**{q(l5va8zKf>WP_zV~84p1+w8^k9beNVk^>d+4Yq2&LE;;(LYa9FDoT-%UZyzLk*dbzDh;|i`nt~E?Ns2*nxCUXT#Vkh?b|vSK#nT%JgcO_mg5ooK7GD40KFBVUEaWnQL#2<NW{WTg{FU6=Jz~xq%k69t<a$R>Iq?UdK664BK-L#susITNP#l$$={DYb-7pMl$y0$Jq0j4ve`6hLAtxTQX8waWP~M_9jIT$_?$n+&3Z;+27x91A0*V^4&fP@6^Fr!^C2~XT2|Yg>1(FJ|wph5qo3JbbA4^k~?>Ld~Pzjj#non@k6kJ9u>_`z(N(Wv8Y4KD7NfCfx2OW<Fsczap=ZOS|l&w3pBz8r9Jtl>~A|Jx?za}T&l+|#lVGA>Ees&AYbg}A$D)ldT#%;~Pu)g4nsSV8Hkox~w_#Za9wW8N9wz)@?ug`AYRYmw+c<_eB;{-{gT~kI|VTB+aSSqW-s$=Y$LmEP-RD%2NK-IIcbRScP<Yo`dqP(Im=mQD(O2{7<xupn_jilwJ&}8e5gUh4JveVq8WiVqST$P!c@2xtT)uxDIoZmkE9mo-&!)da4=s3Y50x5XUezxI2*EaF2KmGtu_nQ6Wa7z~dV^$<X^Un>59tU&(t|_>gDA152mCJ3r7%=SW-jm%ycaB;i4ip8@Kt#C0tDFQUzWw}YYC_+IbdXxS#oUT3t!=%3j(l!abGj<pN%TxH^rsor`)g~m5D`31C(QX!iK5cs#_#&|$b$np3bSJ<-4|i~D~~+T<mE>Fyk`UwMX?y@%8#H63d+->AdGM9gk^~#j6Bj%q&LzoN)FAFv_w6^V4Ey>Z^NPR_qal?zh*NdFXKY}F?X|xEi~(CY3oUhtufNZp{_C31cKP34;4cU27#RSHJV^fsnYfM+P+PE=pd~W6moz9D3-M<9ouJ825_x`D;(f^;38&S6?ERorx?u<xe<;9S35CI3BHkNY(!^KReL>yr$oqNr8)R+y1<bX_38KGCA?pRu!;I_*6wam^bf8*()OinMpe9F#{XmTE+q#(r6-8L3RB;mtCbNK<VEAqa69a83ub@#yjA7>bDjA$0Hi|FOd=Xgeo{hQ!PJ<6UvNUDaXDc}Dz)OcJE5+vz+hSjJSsC9<`fg63t|j=?B)tt=&W|jmjqxu6aBI~BQWW`j&7Ukc7QBXP@hx1JGrB0v=T-Q+@Ex@i5i!q6C01Q>fu2Pd?Zhwrz<=zo%K3o=%iZ{Bhp8lR*)Q9L>Ixia%iBi_k_wYCkba_MhXxVxz3LXZ+v<dE)`SOKV|q_*z?~lE@glf=CIhXNRJ$|0UMDA{(nZp5|=`hN9;9pp6cWUGHUMNM5YSZD9%~QPgg_|7!tyIx|}9^EaQHx-5Y-f-$u4=5luYYm3*i4N2F$Nuq6M)6i;?~!rNTAE#<kU7R*VP<Ft>L>IRAfAy11a*Y?a(R%!<_q{17MQ3JHWysDL=Y9s)kLav=%%NuwJ>LEg10;?$?x|huceqBJ=I^64BpdKsE;KU1Asf;Oe7if>pdhR>+ZpX`AZ0hw|X;p`-6x-6T{$2*gd6smAUP4R?PrGAg?r8fufj$7CgxkAGMv+MTPOZpoCz8sLL$WV`g@BZqOEzyUNwV!Z&U*okH?T7e*T7=3SZ5zoI?k+WnOA<qk&%I%{)9K1ODA|WP;+4In{zMJEgsvCq2;Glf@P!Zth}@RbsQj)H1tRxZz$!_y*gM{H?hkI7NEi+GwAnG3qgKMYcqI=<@_!hf2k~ewyYI9o4QQzUm5zB;2ab)clGI&X$Ea}n;Xp~UgfUk(2rE4D`?9fzGE(|CHI-jr&(728@ka9D_CQu66Mv}{1s#M4uNs5H*LYEhR%=)oe=U%8p%ybbSAEv@!9RlNZNtqV%eeS1}O;U1OoyfwT;;TFro?97}nZQ8+^rf`^Is?Ic{4*fzTq8ukN;rQolEZMuPHZ>l{JKxwR(@{6&Yhs$<h5sM9T0Pk;;v>i5t2{u>tAAXF|GBj9h|L#zOp_;oSZ(=QpBJ_S=`197rD^DRf-0xcz*EnG3FK$jsqDsm9V^%ZHB<x>ToOX0>KdT7?Jg4d1JrjJJBR9Osz@%2N8^q=a}wa14{P|Kw59f%?V<m9wFck^0*oWwaN0n&818Xy0qzNscKj2D7Yd7XfU%@n<2Fx^lmKr`cnD7e*UoVrUCP62PMNwbW{ZcuX>n>3BfM!MoE9E>Tr2f{^a6jUZb*s7w3aLJ1)WN*wL0X!c9TV9WWsiD*j$Gy(SyX!;Pf!^R5H#DgkbrQz+%!hmeJz$YZkWH9TARp#e1Bz({!=~Nd{eF&T&{Bn&pms&SGN`4&U;sMra<cS`8!Cc6y5LegtNDKGMCBp>{k8=F+0a4vbwBsIACb_$1v6%)H>6sdFAERr9L}*|$>bDj{GxHScK<gG-F7yiw*ZL0S3+xek3!rCWnsbVmC%&|3YA52vz2fz7W^lQ{z8PIWTO$aUAoSDg@}TabkgAY22zcj##oL9H^@^z*Sjz4%$;E+eB_B~&tllxt@{6!NpveHBhrDT-0u4Y!*$3OCJgN+07wB3Q*Z(MnASC$^2?FqMJ^_~&_Cj4#kcJrPFH;kfI$Saw5(*xOI$59i69TC<*bu~Pob&n;OOK7uRecXmFg9Waw_XEb}H{Nuq=yW9A`O=vS<fweV7xXDf^Q~(zh6-_AaVIiQ0k2i_%m&$obAzps(9r!D-;d13<q0phSe*`edLx$9GMB(+Eqt6p>WybS|i|s+xweUvouR%Sc4Q8cYuWbUsrZZ;T&1hC@IO9ZW;YRPP>v=aR8CtLl;kAvqm`fJ@5!gka+MrxZ6<yfrfz3jtEl(~0&G*TNjoQd2bi5j5~Y61w3dWhhZq`Ocv%NEU%nS5I)%ITKWcxx%8bn$VwV-GMe*8L<u`&7ahwRBrt0%@}(}lLl($4{-b7w>6&izJ~Yj`GtyzIq9KBh|uliNEEU85_HE_U)|H>V%7f$KllC^(wuvq!}Pyl>x*P}L<Sn29yKRYBl#HlOiVc+H`W9TCBy1c17!tCdce`~?<?`GIG99MBWN;#$W@Xu2_iv@AO4|=d-Z_QagVF4Oy6kvt6DC({$wpCA>e~Rda9508p9jF5d*D9-O50TkCS1r2+>59XdeFXgdZr%)q>WRB+`2J4*SS)zyOB7&6eQz#3<#qeE`L%i%@k=rwZ$2BkPGd?c^<_+^RSIA6)y6g-72keblWTVw|&<0GRJhSxW%S|EvgpvLV1(y&XKOl`M;1uq-GbJ-;2wZ|Q#M?EvY3iSz^<C=h)E91pBHOP_ZRkS>G4@x;V~9Y)jwXR%DVt6%=QFd20E6;Uuuu%XG$ExNfw+e(sX*$-3-!**jwwV$6B4eUa~d=?@8my16R`!?yC)QS+}JQ=gSX{9WP6yndHURE-h5QSLPXV&;bz0jJp;b2M1OHr7HDz)ur7t=-U6b(A$Xg55@gg63=b-yL20qZEy7&~YLLGuA2bOtY5eTq&t+OHr!DFK;!(+do2IGrgs;(+~z(n?yy(@#t-3eX9kHsKLN9gMu={<ja@DYSa3NL|=VWV<4+Lu*F&amV~WF~<I*xKAH*uFCd~P(nX;WIt)U(ZQd7jysW*rQCUo>GJ5P?uRv}xDgqwFa+XrKg0gknlhK76=8Jjw;Yk&9JbE{H8SRRJAn=M=#m1OKb0PR13=zTz6n7o;vx>mxC{~Ka&nB(&Mp3;RVB^=dfj$^k4!5kbs;tQ%|bGNA(M6IcH<y8#g}jI$_FX4l}=kxgG9;ZIs_RE;|ufx#NW5)`{pLN2GS@-x@HW?#~}o1%(_CHoOyfrD3M|JiNfywB5R@7ydIw!d2=49#70ISt6{*GVeIj0zU03s-P@S1oom0LS4L>E(ckS=xsmq?JzeDJ2T<?2bzr($l1&ritz(&>WT4u?t6V!WrfX-G0Pnto=7XAl=zeIz(tRjv>i(Y?zh+-VQZY$V9yL18sU*T@K<{VRRsP}rNn%<y49jCKd|X8K9HNe--@30G;R#F7d!imF7RC@hL6)TBN$wloL*!4_rZwy8R{T|DurFHo^l7gQ>ZkT>m3qLv^u*~82@ip7VWh?2_WJPJxH^961f}axBGeUFk6%L7Qh&O5I(~}6lPu`;B@ghA=KSV4JwtvOEGQ?EQTV+_I`v8E95~?koP8GV@#x=%#pRvVxf{FF{{AKVvcLX+U&s>k6QU<AkyzQYue(Hm_nvAT$TsdET4Y(i)1qb2U{`;jG+_wF?FNJ~O;8%%y!L_4m_$9{*PJNHkQ$PlH{7UH^hx52oEO&On5vYF(T^}g2;5K#WMT7J;`d+UA5AtY@mFaqtd{^jN`&lmHB8<7L`vLEi&f!KjzIXq2h_xmSP-mE8Y`8?E^Ih}$?sK=r9^x!;g-&XV%i}$lT<x|@d3$2Z}Mx1XEM?F+^2alY|Rq6%rrj)%*%!?T##<25U~8-ZnpZcEj0Vps8~pn3w0P!d*sd@F3X4Hqa+2VBtYE$$@{5+q_0{R(<77M+nJ`;XZlxLpbtoD1UZ#`Zzc8k!?QM*GD2t>@@<{jh?OilUt88aZ_CV)^F6MVIcKN++=z_DY+T;iRRmLPZtO3zNWo0TC&DvH+TIX4b84i*5_ywC=%Pjj!u^6YBr<e`Ep5OR{j7mr2xwUxHwfy~H6P<`Nrv4dVX7-DUQ_FUX@Z!o2`6cs`0QI(Vm(pjD^{<bR6FD62_YIoy8ibQL0JC@T~_A@5@t?<c9ot_Pb50zT$C8i)f)X;|C-sz!zOYb<T*4Tp#)EPSb!&*+h%{@ko5_a_WL+zyuH(MEUwIz1QW<RL8-qJJ!KB{b`lgS!HE_-=|_fO6OWTZEaqg;cb((9<`p0n>_RW6qELBQtsKg%7xOhrPjIj<p^iw9YSa+oC0|qeOTvM-fF#gS`z=qTvxkj2#|T*p(8XePv2dz>3*;fruztFg7$JADr=;htZrb@dR-Vlnm!;<>-oDEnKGUA$4kFg_)Dif~pXp8@BzhXTh8!W{@^v9?)nuDY+4;uPurhS-<Td6089u!Om8f$NtvAya*=AnHXafoy6p{_X@HGZ{K2At#R$yxLJ>4R(_%<$dEw>=sa;9n+GUkJBQdC;Jr-K#?oDuq1gRVAtyRov)TsBMOXlxi18MDSYFOU^SR!$6&zUL)4RGo;S(8oL9Hq~Sd9%Z2JDlI9e#6Za{m?hqKKNzp$H$v&tbQDUdft(Humjs9*7*7@5>^26DEr8E)zCdxTvZ03FXwb%Yl(laTi*#3zIA1*A31f{2?OphD*$;tbiG3R5KSs%PC~fGAl&d1!s3$np2!M}hFzJ#^v3cDmC&Q2Ug90s_#5N&zb4$A@&2b*)fw9ZjIVaV}P3_nC&ZB`fb<-BhBYd5>G#oBiC)3`sKaMi1k1gA51TcwL4)NpXrz`65qA=q(JFG|a*y9Gn``hX_d^d4e_J|zQP@hI1`sD27d-OERMZ-VEK8DmMy5Wa#NArM#9%enEp3&exj#d~A4aBjMUSVgPLMGEGM^{|9PHR<0!m6;jmBA(>jBE8h9%D@fQvcQS8&P6S311N0f}zW8O<9}|aj_sWI@o)jx?$ceIst-R@rQPAgF5Ngs6)6L9$`SEbRg$N;s?pG?`s3X`5lzomXH4_{{&ON7S=Wp?uD+)5s}dmG#RfzGCFH7b&{JWnM%zlHvyUOd5BSqbO?hul`~;55IX@*<7K2|W6Uu@87L`*5C~mmD4X1Ua(s?QyUmN$r|6B&U^lE{XLNA!qfQxXb>~q5@A1XRYR{f}sW}BhzaBKPfYkOi=->v3Q*~n9K#}Fw8p_u<@~-P*b#HV}HxLg3mk^`Nz61eZK_@1NPv=T!|3Q4xEhWQcA0VB>%|gf@x9hv>;=NfC5syM3xbQ)(Hw|*gl8fMa89l^Ek)iZE1CZ)8+<9w9QjPSI&q=`Mx<Pos*9+GNNDY{6z!;0LQ1H|tN%n7?P=A^MiuiY~CV>&?il{Ooeg%10moIJSw~B?%N|NoId~=d$vhwLTIogI#K_d?Z4mOSX^_lhV>2k`mM!_;@PpfkhJAh|Rin}B(UtY5=Sp{^q<wpuh5*zVAf2IZ+kkT|vE?vr9hY3|-I3R@MRIM)1B5tRW`2J~$P@78BZFwpq&S8lTemf$i%Jfif^cP_l{ReRhBsMftJ6#SC4Wj}R6#!_PPnhMhhkW^1slMw(sr2eQ!0>8+Thf_tFivxr$vK1iOXyVt)*P(k7ZFT9d;<Mjpp7Z+cJxS*S^QLOagRo55^dCuwI&jrc#|OwDCJw<Ef*#{(bT`TsYRkUa~CXE)wST3c&}qB#f4N5qJz0^lO*!sg-VIVS$E5XygorYl{-E0bR=V${dUsF<8unv1h=J<9$@36Mw_ZW2!ez*cr0GaoC3V%szIfB5!df9V5nu3Xq;&&DCT>w%fr(JiLgndM5Dq_G;=0Uj(OB4D)`ovYrpHpX=6m%2E_?oz;@I`)CmP92!Kk8Qn?M8Nd}!FBF+9=f!sLKN9DF@jdI^Zke|e2fZKr~WR*hzmirU;tQG;m9l3i-g1x425(9dxIg3O1XxAhrppm@nP|KL^`7w&5mHCr`I8!5=7eL$Lfuqd<!Q1;f9XXB<?Azz;=bPipc?!EwiqnX30+jpMZHtAEW!d6NV!0vAJXJI<B(M;QGh(fqQR+4*&DvTj>9Yx4p6j5epf3?2{mO*X0csdHeoC0d8RsKz$%l;FQ2DM_+E-(|tD1mH@Nk+0Oj+KS-nkuN0vlqWspEzYxKTwhOJq66Ti&=v<^dk~l)m)eiOzh0@_(uRromOD+VXc@chx$>(SkeW$%yUE<4Bp*=u1(((I>;H+si#DS>CcDqoHqND-l_D@E1-X?8eCtB?T%=*r@X=l*9Le*)Vg)648)Ns|3j~l5rjNC-(=YHiAqe<9W2XdER1(?CmNt`-KS3?KNH@c~7`@Gu;p>NR70sLY`CIz7cdOm`h|_n6hrZeqGs0ZotkqwnbG6EBf(hlSKr+1V}iUe$m~P6+R#KGJ=}if~x=URD(gj$*7kx&PSy8AnT(`sxciQPGp+#tvl$oj7@}tVc@JAG$jS>;9M0N-@HF4R`3D^nRBNGSPj^K=URTxV6fSK9pk8Cg+b06XNXbFiYG^`j`K2p2<v`D7s#3<ieg-aRs%!K+0u@kWhHr5Hs7j!LO<0-TF=BYc*+T(glxhc2{ce`wa#+ggwx3quGWKu2A$IkPS#bzaaWJv%oaDsU?nU1lQ8=MQ8y%Ppw)HCW_-g58%66*E6HLKAUL#6xed*jB>jF8nVC_emg=s}=z}*KMIW+ddcMs>@WJwngch}L)hjAHgm@p``Ap~M+y$UTI9gPou6ajA=2JFN9w$nI@G>Xa8yb_D${36WSuMUcr~fLUDTF73;U6y&a!RrI|4;w_u62s1Xk@|SHWBG9e5?XkeWH<@CP<>HL8XSw-0cSw_6gzu0tmChg5B>VUdV79XX6k-8(JP_XYe%qCubST26jDgnFk%udgG(WC^k#q+DQzqC2JNNl@ySKf5p@a{LE~`#?Y#OCPo~wMj$r*SghhyES^-E@WLBzeo~fM1Y65P@$GktZwuVTq|LehgNVHi)I8H2yU>m+3Z845*;GNYK>*<<TRvL6c8})ZL~HSh)}hsO4wh@>|5+-({3YaQkUklyVxlp6$0*`dS>>zcD+)=iX=~`jIZ&MNHvnOy_eX@=3o_ThM8+^}Ob_&O(DAKH`Yf<VY7_AGsH1JH)v_}x(DAe3y6A;Q-hl;=1a}Ct<W6%GQId9&wmfUJa1$*aYLYO$U5@wxJ@|-ZMOX)jTqdwYYgh|#sKY?;ArZ6Nt?i`H@bp~YcmEYKY~+6H#9kPKdh&bd`9NWkC_^ixs%Gk5)?~`AS4Gj^LJa>He4Sa44+62PQg=8<8?Q@IHQ$z$%+Fgc(>l$i5eyMoDJQhRjCQfiKnr*J<JqP}P<og_=h;r2ZIW-sIS~#>oy0;4vOL8v_>y%FqfU@b)3OMbn7~4HKJKY_i9fvL2kTpDON151&aR{=T`2aw4_~e#u0-Uy+QL1}N%zB%70Uj2-tOV0sSze-=iTn&5I+m$tl6y$lK(q?SQvvyYNDejT=);|{mKA5Z&ctpm|Il=WDL~7M1~FPusAh~SkZ19Cmiai2uG@DUTZX3g<bl-?9hkn85PaeS|Uj$Z*;}Yu<o!L)3A5a<)<u)5u|qsNIf@fzJX^%JnN%=P{*Z>z$rrqm?O_sFj)`}0F7R2(J92U`d;@VLw0m&LHxW%!a_3FwpHj-9gQQOz7fR+6LeAETnJ2Ei$?vvcEJgK3O-PMlUI>~4@RjWOiXWSoT@t~4k0bk8;XuM>-9mJ3cKgM%4`ctEo_98Ufs26)+?b1Bgsa-1#Re#jb<Q13uU)<Ek*1%^==aI>l@rqHAvMd3Ls!Kd`QbkBVQXPQ?c7w7^7%_M7u{~+Y9y7_BfMvjbK}WnJ6!W9XkgN&M=~Ogj2q@(+`48U;;fle=(63e&DW_0c4)WHtd_*-{aJ1?gc-Kr94o!k1otCE9eqYe2X+X{O=FVMd>>?dJ9pprv*p7>$?h2I;f^-OJX2uX5k%CbGP2o(EgWe6&U?T*Pex}6I#HCi?7rTuPF#(ZsZ5rlxeZ`iAlD0WsrHjqKqymfMf!Mj&#Ql`ii?ti$r*WXs0X(ZFKNGEia6(kRJ#(@GMzeNy)Nr!Dc2iyEjs#L{vWLh!>ggLNOSmv~t6}J3ff88`b><ca+*+#B(wtI!$nSX2ns9A{O8m5MY6B3%YXz``f@+t#INh-`2>e(Lr7aHhN$gP6A-egk7owzzs!dq8DZUNk<GIpe%JG9G%#S4P733T}XpJQ%Z|{rOk?1i;{IBLL$LRs2~a8ds7@Zg-Dr|SO?rtPFqx(+C`lG38U7&E~+KLE${~NK^oPE?W^FuDGcDX;h;9=to2sKLOWtslViuJi)x#9mx>%Cew6o236U%;g2dQ5U?U?eHG&<OGhD79mAnMY;>SaqvKd7|%bSoPwq#T83S49{x5C@q=Eq`)SDursg-f`x7TSMV3lwI_bz<~{j!7&+I}9^Pk^~16E8+eU19WDi7m)F{BJRo3B1+l>s`b~<e(m$RE7js-l|bv3859~}n;yahsw0&FA+zQwA;mvK3avpEw|0Cd!`}Z2Eu1P!IhTVS7*4=A$>}Cx0Xd&CHr4b8Fsn_!ZjLv1p5!%jm52;dL-p7};_=5q7P#pEBF3es(FYj2-g$yID?=-}x&mPqzsZ#ox5lmYIi=_z05ip-1Gi9RuLDR;HGOn)Xe-)ED!2o@WW>-PYO(2}YJZ%i8Y4Hb`Q^;2Sm9fu;uKlydzhH#gQrxb90xnC+U<Bmieds$nBC6|rH`!>8)(wYmfD$pq3!LxeDr)YI+2>{hNzYyAP)hANyx$9oTDW6Gad-MAcjEd0O}u0t?{TbXg_P?Oxdpda)%6v7TXdyA<{;Z(Rc#4mScfAd<!r(oR}H(EDE@1fmpko*)XA=F|K;mr>Wu1e}j$j=4jF+y)VP6e42~a1Fh<7(y!XGJ|z`iKWts>qV^+y%8Jv4uHT=Nx!}GxlI4S`{JBh~@+mkfI8`N9x6%RfnG-DzJnvOfSp2eLSgMg1td@G6aFm5$<UflM1Ssr`t0bPA@b{^!qOl^h>LZrbsW}f;i{tL!o5IckQb44qiXQ$eF+N5BppSZwg#z*x78p${%-JDh&uIPfQVS3&n^q|M1K}!&T1`y@x9m%&oKsY~5Oa38!Xz|Uj3WW`gi``+A~g=W_Vu4T24a>8!@-l~Z!H($y(9nMD!h}ikt7Vc=O~Pjuw&O98}*<#1(^DM^A5rwt|NH$*T6)dLw;+4)a%e8e8twGq2Gi#OV_IxG88#&Sg~6ATecZhcvy^%TTclT?Ehac7@TobP*53F%+TqCeU@{fqeFewn-LTv*p!Z$h_#-JP?QAsYmjewA_tvR?#cAR^!C4ePV6SV4KtG_b@q?sYv0EWzfxk*sRw8y79N?kA31tWj%(5LPnw8wzCIp}p{K*cj$WROTOsxqvt-<k_650~j=-4=5yCv40OlQ67-JyYymT*qzXf9*zpk%vq5>&mz)R|%Qf!FVUBiXrENL;b#h}>rtt>wYhF`~NiB!j~#1;m*0>$eZ-jC(?iZn<zaIFel@1aYx+X#8oB$EVNi+{;PwYmGQ>(_~}3ip*ooWKgQYM7(_$mvW<Jrs33uR#RO3_GbhI%_CUGhmxJ<;g%5=4s}6uQ&fJd6uD9;fYM{PGqnFISs6`b9G#frqnBQKoaGk$`iaFG*5JnjB3^L`PPpl12^*inlSBRNeU}E0k}e2KoNkG+?0~}?=tDna_^tiSc2)|V0AVrUPJJP2=63C*R61ga?$v{=p@|8yBBXvWo@6#^BglDTNIzCAri|s(gZybGIW%1Vfbu78kpj4)I&Qzba~KVKUp0!f%t38Y*YXw?E^p@3H?tSWYO3`l5hw5EJAu1=>w+LR6<e{3M8Qh*X`55wyqlr)O<rnKq9L%Fh^i?`&s}z0wp~i6b+r=s}4>bf!}~7DdbRr>WhxiOF1qPq1m%xoY@ZMqyVNcSGL<R=Lel=l&P!-B5>8oV^*fwf+^1Ll>Cy`%4NdO-I`@{z?gKLHsaoY0n92`3`@g}9uTDU*gK$;8>5qw?QUuMKwnYX2KW|3quJPGh3FC0>i|}~Igg|BM;qn$KDn6~UA=bHd#R&PH>7I!Myg&%L4aC`7T{0h?o#iUr*kNdgt@o@K7B#JhCOlJh35+P2ECXg?1wDnZ$Lxdgc^rRh~!*c_t#?Z3c1a|hv1*)3}K6qIRS+}rh)?e&D(p|1urDE_sh!Ag6AKywDkxnCod>Z{xit(n-S=A^%zxa@hUp3<C^D6z~qO@-`a5xE8*MO&nO?c$LB#M4n*J&2^fAO)v3487=4DKOf%rrI8+vP<^_s7Z#@)>bc}*zLuFSN=17Q6&`#I9kD4yeCB={$W)6((JxHLTK`(>@doFGHd2_oHcUDq}WXWL0=rBH(KhIxyM{kMW2&2U7z=wZEHP(y!1#RI2qgiuTl1S5~J_J&-X~1CUh-Nsr8*y_6#PqxTAD+%^xnZ$27q1Ki?+r+y4kZarL_>N)XZXf_B2*nF$+}H)Zo?l|RIPo$QD|16+9*g+HnaciL-G|ST3sBlu`7jd6?F86eUzjONu!$xa5mk3TBb*aV$K4UCTieP3sDyoO*BCdXP_5SO>1)f29#*}epZ1b>|w;;L{bTrouOw3u7@1l9FNlIOjW5)OCyhRel0AO#=ob_+1*fa3ThucG+8_)hbFm(WP74G5`~s937wz2*JWW@-)mD$R(a7VN4yGC{m(p^kXcpNO$3&a3~_b33nhvyFoys``I>^A&O)<}CWXc;Bq^o)Lf4-~LvKl=n|m<7MOxAm49%4rSENh>=w5Xk#R->vt`+yC4oU<^dQfC0w0zTlCPOcHle}p!$pd0nDhpRPjNm(9C(VNZ9X{;ALh};v?^kE$2hCWbdBZk_^PDR76AF}BDxQ0L)%mHcj11D?aRw7{WFGRz)C)5T_+}>Z@=&_)w^U$F69ivd6;ykGrTY3oeaYyIp#^<w)1qk1887{z5#UjO8hwzcMggWLznNme9u<@CZ>owDyWb5=OVvBt;Kyo93^tQ6<;^wMrpB05t&Z-X6y1Xn%Ib9{u{N~|)IAVF9X5HO?>k-2cOXEZAWM~}XR`(hJlS#F6Jj=V`jj7nf}Q|59<rb|J_eNy`UG@z@D3Wh44OC~6l4(!u5lMLQck1G=JVC`5vFwa5wqc4iVQr$WwnoVdv&{1P9FZCC;AiG@x`ionM?j=D!D7XYpODt--m9zz+v*T(SUzDeOU_ZIEg3Rl0IrfQLOUPr=fS;MwUT=y?QRgbu5Qrg*8}!wz4(N5TRAb$lJ6)XJbFULfx=p1we~5kwtYgt*DSVo^=X>XX~#q!k(FHnRjh3&fKTxY83Z>tU<~FD00hIhOkx;!qBSdD2yyIy1UT{1bKAsRYTXfFO_b#6x`ZY7Y~u&j!9Ad6~p;fkUW~6{X`?QGK^Z*y5m9WQVdGy)Me6Y83<=y1fz)u#dB4qd!1=)%!;W3c!{8%&Fg2?=?LrlFvNfIM)#Px>(;csTO3Z@5_OPM(-O`Jnpfb;LZ{Pt^GNO-K}Ru2^aUu|g8Xn`PO;2&gvU@-X7D{i8zYgLbVz7!zsa0h%`Y*%-k3rt$d;LVOoN#{A~RAfMlY*ivO-5%f6Qs7VtA|$qPp*UfE*bO_IC0MaxuXD<J)iua+r0}{iN!)p~lZzFsA%x#ULpd^J>PiY+Z_FXpFD2yY-P_$uU6J$du9$=EX`+9#;$L`84W7=!wcfp&Ulg!Xwy8xuQAQL5S00_2?8PCWBx=g_|xvQqC%Fg#qyZ<^9;<B?p(4dkHxZha||CaTHQMtIQFa_0%S(LBz2Ip7Z8MY<hTSwc@c!BSfX!fz$LOJyd>w{pusI4;=~*vy1LtkC8?|tEvgI?mTA+dbfBXX;u5YnzMI^bGg+HQUELj6Ax<ncC|+1Y97fLhb3@|5`%g$$HQt8?q3|Y?m*;>=M`Mq<;!^#;EUM(nVgsVmAa-%hU~aSiq-~r<B14?8andrxuAaRP;u&&_Pj<QdDrVI+ya}q0N=(7bhil7rNup0x%^h`MyzW|*>BMLI?p!kRd!u1!mR`;@nxxXTsGAJqCS*#npyKf5}|~V0?i?DTI}XGS=o&J<Xi%8K=x7tTGd^&f3vWusS6nu5zE9scjSosvK7SX3tlMyi@<<IK-y?2usnoQ1J(fv!7WA)&USY312+F{s5-&0f`Z%)%2&Igjn)uP+0-IB!yk7c(hl^Og<X=CC@=q+0-<l*TW=)=*&jqvN1|Ivr+aM8Q|^=HMQpwCtNe_-2Z_|ebsH|z0YQ_E$<BT4@nUF{!i-0#e9s*eP;Tt2Q86wZ^eEW97&X?}nsP5M&jbTJ@5b&zeBL~1{BA0qiDO{n0e4m-IICxi)RqhDOBc-PwefQ6D(fig+-*+<$I^}e`9^u~uYo?uy7xiY5v)zMhhrU$LQ99u1k;1*;80%fmHe?*7EqSU^TJ8v$iVQ<8Y`&oaM-&;@eGEPvq-YPwii<9M%ztcZl#kBsvv#@`b&QRN$yeprR@h|?7n^+*Bk>6tTfu}%-P1P@NUgr!8M>R`ZBPgU@yG;k-TukAi$H6Vu4B6pa;TfFxoO2{J8w;FiJX~p1OwDr<lRr)a>@d0%kS(ivAi@mDOM%vFrLFt;RfSMIkcM6Dg!IUngUYrMUck#i44EnP5>9Ddtz0x{9jjIbWV*n*|?JuTsqESM27elyXO*{qu~CXJ*gy0Ken(vj&0!)(LI<I6O|<h5I;Bz<0yGefT87zM&=6@Y0AOP6J2$POVi3$(}RYk2+|qiy4hmq0`-eN)1C0XTeacthww^FGO?roJBEdLGkT%z=SYmGRThi{fwAp9-~reAFd*=R~ZKE<kK6>ZYU|!i^+>nnzHSL(%2gT$R>?FKxOO;ST(;ujFkc_+kNHH<f}{@5-wv0*0L9o6^Kzvls3k-t~Njh@JZEWU7uwpcJ%Xfaf`c(%RQ)+NTpb4FZPYgR1|IhH}wL;Sz&Yq4ZPK>8?oe6fJs!@RSOS8mtJ1burX%ZACuFrLD`hT|EfTf-TM!%>x~@N*BFJ4&M@m#<XXhi;lq6U<8Ncg+LhtIkQ_nL_$Szc0~I{>KqndhRXBOxk-B0fS@~C)#PM6P5-hm*I^)FRo4}oh8l7=a7G}&9S9x8Tak!4R*2GG*Mv7#GTosipTc<Pw&;V05*j-BTF?}~?W)l$%Njg95+WZV78M99pOQ?RfvS+fB*{>f4*pvvIv_VX58m(ggIzUAVkybyz>=9&RIJ>r*4o$Yr_uP#iu<bTLgynANFUcJYJ{$H4lY}&46QQ&ulX>7)IJ)_ns{@2e0a2mB*!-m>4MYgHL1FEIgh!bn<{Ub=nLM8WaqL$5eZ!X&Z-QfGY@{^OqdkJnG%ECB6kN{_Jtg1>Aar<2F9Dw-inP*C+>Wq5n=!OCsTA@Cn|p76Iml6W1P=G1=2Z!!nHXhsc$W*1H_^t6l5O*@@GeI<xoF}xf--qC{1hCY4_31AVlm^t$&xqzragtZx9cT0xdgRV7?%0^D`){UB~%ubk@s)Vr*QbO4-p91Ll5eGU3Z#P0O6J1#YwpRkg)Cs)25TExx0**&O7HC>8O*rv*qX(1!i%lbOJzNRS!?-?M7uutZz5-*QtWaDJHXuMId>s{8B(6hmjRjtWp}$)<|xp3mUzNWQ`bbd+ow<qoAEyA!PuybU$_gP$5X}g%RSL9qeFYb9vZdc}*#AyJON?aFaLK26XyVW=yf=jMQ$EvZ{KkJLWqW1<Q0VJL5HPF!x(cZ#U=A4-R{!$C5MfYOkiaQ%JVZ$WS{5I6n2kfZ|5ldY*0N3kjM>r0ADyme!l#g#bEEFa^Mj3bdNRCftQ;Wc^tFkPWw&$zfHik4|&OIXexkS^t$e%BUSNm>Mxwm*B{|=yjWez*F^*sk!w~JEl<siQ@!`RCsg%*z1D*B^^BL=ZBhKK|iOY%J+ROE>Jo|!qeC3>LfY7hrC9sW-Hq?4A{XGM21v!lCic88bRglA0D>3z+DXR)J3VnB@esj&Qw4n-qrUhh*{ThkrJgyt<BqJ8hvaDaL`;yJg%Ze_Pr3Kmy|{u*H5sz74CPUih=$JjFqBl4d5uDdSxe$)yDbpse)d@3)0d1hNxSW53jv5LOV_=DZ3QC=y!>Hzvq5FE4;m9+t}T>C;1+B4v48Faj?C{IbTV?|Lr79R;fY7=+Es@wD(tovO~dLw)-JjyKl(y2r#k$P1vCIgB*w_4wDS)lRU6PT7hM>mKZdhE1qgT04fQXA|*h0F|0$2Q*i4=R2cg}5?e2%C}4BPK|r7*G^H<8AZ~i7NdQqWLZ$%iGxdeS5s^XMsWmdz68sZR%h{BOHe#M|jN7rCe)xp?guV(XDHg+o8%S1(dEeB?Drmpo2Z@ug35Ou!;VDwZ;Em~zRJ0xeRf|-_|Nlmy;0-CO=oraj)I|MBkX5ZjpyQtP#U)O4sBGbl3P4&>L9VE{)k*~RC9B+6;ime)z{nb^)>V~cI$j9gUl4v4eI>J<eG)BSK`x5bVEQgvi9%_SlwRM0rwj^YfqnT(@!IwU{sG@;tM*qw$bu)i>EED?i8mpZmPpkiSBi+%K*B8^gV@HSTBVqugFV&Ab#{U`o8;uo!JLRteZ{aUn#V*APq-Y$b?7Iw)-<&g6HQkckekk+F!pvnvkP|f>91^UhfcCx6SO}gn8oT?uxnk%THL(8RuRTpQXhL2X#MBQYbXpRs5G%7S<r|hz5Um4>9Z1WBSSx{Z{<%YHHBnbWpYGRAA3ZF+~JFV%O3jcT`wU$%`BC68_#PE24*LrTgPFr+BktOjIb{vL@d-6#Kv2(gv#~0xNDf^KOj~v2u>1}v#Q=-n;NtVw|H<6SyTtm`A)}SJF?X-yY^2nC|C;lfb2NKFcq18jX>p8HCUkU_({%axCO(JJ(WO_P7Jo7-&l-O5y`#GOYA#kQUPdd;0=VuVwnG@K20hAai`WxsK8xkto<~LoC+g_tw6To8kL;K*LrJzL5&9{m|`o2=$p^(L}W$MDGo`NKf%F$VSCssC1`*kGZy;-G4jACB}J?jQW5Wr)8JI<1aX2b5akCfuWWiHK)aa>*dYiwQUoHHs9utwLnl(mCxcrBo0?5T41wj8CirnkN>MCO$3c?bS+eS+`Uz@@)^MC6_F|}MB$~|aaKW8!3<Db-j{*@#Q}?WXdTa2BQS;3+<tVgle#%Jqi`FU1N&fcBL657z#SBQ62U8{sZCM#!IQAC%6gfw&(fv%eG4!13H^5#;5M@pXLQq`qK(IpbFPA4^mqljkg+Jq1qGDtis#K<z5N7R=;Mo^Da(ZG%bXoLuNftT0+?WK*VWFpLY<Q|(T1d2o(;qKYf^rFKFT1^NX_Vi6W(n5<m^LJ+4!M{?i+?7;!{Eu3TT$Hj?m4f=nZXW>G6T?rbI?xEw>`unW84;0?F@in`MGfz`p8<(2z6LYkRn|Bql8n&E^?W?^tFq$5PDx4vnw20Jtui6=bk@%%oMGXU(J;;9Mw#LXdbTPY$JG(^;gnigo&{A)9e@^*E&XdO}1ap4i~Ck2F#gVAYKyvbK@EznC+zqi><Ue4Xd}~0cQg54GqmG?XKe~C($6c50_nc2~E^0Ze(925$NG2+M~$t2x`vQyBOkb&nR?d)f6jZJtY<dBF&8=+0;S240J}Z7c7d=K6%!iJ&a>Rw7Tr44P6?5d0P7wwKcg!Jsk6A@a}|mUJAppZ@#9OxuwDfGbzCPfrCQsM1BX2gA9-#>dmiyRKr9Fv}IGvWMCs_=Huj)R5b4T&eWIoGye>SKV5TQ@acL@oObIeDOiLa9^qV8=wLv>ictKj(H=dv3FYWGX@u-&4mO*%iKGisQuCOJ;9QLI3g0k0rZGC{usM41cO4y-5YCl$-Hrl@<48w5yKrfyb$YwCMhoQyX0+Qek>}g17;jDmyCEb@py~~Ftn{F|(~#cIJU%Z}&RYqU?s>RimHcw?WH@<s2o+~DH$P3AE-)%lABVxgc(@1$n!zqHRX)RIJ;LXUYsm3Mbzfms+oOK~QpRq*#)*9#wL(Le=UUaBeFPQ1{QC5m73gG-9pe50sy+xl2TOIjk4J42?|#f4rULz-+w|)2al9utXgPXZj`NK<@xe>ZF+T2>;ydu_NoJLO);-;IA~j^dL=cAV^T>1hD5*9M)|PwZ3=nUaoR-orUVsM0C=By|2X<OsQWJ;7DBQA06Xi&2D^+*Yq?B`HsqsM(M&H1Ffxgxg(TI5BgE8;Z9>+4xokclejt)FJemg`Jp@U8~tVBB#v_1u|ZsD)~Ro;QAl2=fjg~1Gnj+j%Bw$G8X6n+Zuw?cx_tCU6=)gYM>2RIo#hb6izYgZO%)NpPSqua$Y{fXp?km6`7(^j8eb1rg@;uq&nr0sbh&!k6~EcxSnp-6FZJUO!;6}ndp#EEi}(TqX?B<XOw&PjHb+;JKSvga9x6Ahe5;=k!qi#_z$ZFF`NfY5a?V?~lR%)@MGaKZA=5>af?ydj>-zvlF+Wn9j!lz6z4@DF8rk3inM?T6?6#IT~=>Fgv_71VvDfk8x%v71Fr4Ptd%%W-MaOX?#I09<Skm945GCjZJb8FKRtArgpJik)7`ESzJ8z43WH-CuF=_koxI)-hL%f9QVa2#?raNF^Aeaq2n-J_4VZDWNF43-?7DUp6JKd3VxBbcjK)CZz4zqwrl0Uf0ig^C{3Y9qqqunUVM8x(kqcY6_QWGheZKTIoCzi3uZ5&dE&>$bjbrNvS1x#fizbD|hj8M7DaEbPn%`@aEb(-uR`m6dz>P0^20R4|;==^12+0BxZaX*viO)?Ne1tBf5PNnYk#$!E<p*>sKN~<C{Sg7A1p&o|5;2nKL8>hdxZtFGLZ~&zA^Awmk{;iR;3F!jW76e{PsVfDP$M7XBb}QzYGJF-_`&kfR_><<756ZrCD-MKc+k%6z|*nt}luH9;7fm*uii>iVu!Zny>U3H*|FcokCH(HDH{FDKAo@`$RFxJk|fl9CFpLUCh~lB8*M+7>tUlUX!}9jNk3mLI&mF+xiE3_s?d{1%jCPbcuK1fWU6RW%H__1Q{dLgy<n=WNMOUrFn4_LWc#MslSry#rtynCj72!bKOA$^(jTjCCf6qj&w4Tu)l8@<>D}P+$q|BIasmi19LCpxJKWxouC=wj+Ex6=@Z|AZdujhyu@wM{H0r+a&XeQp*D%@KMS~2HQcqi{P#w;OSCVHC3;XSE8M<haMu8RAVC%Du_H(+i4N8L$`>jyDEGj?l(E9ZX9i7$y{BP1bV+^kR{qyjk{0&v4pX6EKFC<Oh1-Tt7+GY5K{+N-G5CauQq@W)#kn}(JNJaFZM%kOOO?l@I*vBomTCF2aN-Fib7;fw2oO%D4~WyW2g{Cm0*ryB~c|7^4+hbaBh_@`AN5a`rg2_jH06@rGRX~b64#_0Giq~oL<AY3FD+SS^p%?94p<O5t!ORM~mWd{lwuvoO-?ij-#e&U+!VyA|f5NVnUtk`l+L+C5aJOOC}=smIYilunxy%XTV9{W<5QK38H!eCD+;%{euy=m=<}TVP4qTzi2FZs3DP7H<C14_Ryb^ZaOZRZ^@hKfQh9k>}CzDYg4gye7OZSHJXhEdOnDm)ehVtittQ)X_j=@q~9<ZD#u}FZU*~d5`<99J%lo`Ew<^<GIHXBA4y80h>LOMYuoIw2BFeC{;oW_;WNWR%#AvuK%3DInlyNQ<K9X_03l$F!_C|tb5{P=czmv9=u2ac%~HdCf5vL;P61w8|0IjQlnZISfD|svd@GVQ=wFba<~4}5aAf*<Q0<~et{pm2JY+p26iz1^qU0c=UepmyvAXjfXKxt6UYV4?(MrZvXaf%Hx&|sxK%2D`(wW7s$Tnnl%`qE%$g`%G3qDtpnujS@7c05xD}{qJtYw4pa=2Bkj*YpfuWrMT>l-?%q&CP`4o~}PQy_D=hEEy996Z%B6B!sTYkNcbS?H$TkZI0s-GYM>?4p2?x10l-p7G}0*;3EZttexGB202^!2EX>fJ)YX2aBi*I4tj@S;A4?N;~;sjLyfbL9?IQK!O3mqo1cKw?t%O*1AOu0HR2y#iebd3SgFja)--?BdenXEND{wfdkn${<!?{@n%TJj9wMBpuc5G8nI**_8XXW;U63G_y;Dwv4x1e2JrWma>%xxi@wTkuIL5fJuw1TmX3e&dwxXH%Q~_Q%PcyACLpQBYnt1$oXvg?MC}&6us-fy(F9$JbwV-d1sG=Fqmjokh<xjx5PxYKX=Fqlgpv6e$DYGI8hu?j5OLdzDlI3;Vj8)Fp{PXojT^3+%$XkJ6;Cq2i8og|@}QDiJ!#}~=2bSAP9HS!R4FRe5$G*8`(wvceIhXdn_+Z<u%Y(luR{<$&sZTpL%)5FjUjSpEYV5TJlB^DiPbahnWN_TSf83sI_BTNl-YpAnE}Ahv<S7s&P;GGzCOnD&TmMIKtE%qQJoEG_a<%mm0EvM$iS;*EsE1j?og?u52V39EQT>sg|%^B>PGgWx`?KyFZ44G`VS2ZGNm@*LAN-hl-pr|6s{D2wjPPxMF!T^k^<0b2k=D5C_whO@nj@L&K-}FCW+D-I!`}`vBvuRB3$h%#V}<c{Vj2#CGno{#@rC=xR7XTFyJ#^iZnRt6X)lSWQ|GMssoeXn(%eKAv9gC|ENGV1F^AI%p%=#8x6>INozKoS)M15wf97K4WC-Aa*y?q9s|3hNNw25)51iMaS)TL$pioZX9D}5L^v}bh3Oq4mK&`x`7OyK>z^>|Qb3JQQqLO8k%ONE)C90@$cQUvtYf|FltTrCVKAu!BSl-PHy8)v-`a1T4%WwAw!)-a{_4TJIELs`cxnJIx}EtN=e&I+#0lw<RXbw;kLjT*Cmm0nZ!(UhLV`jSmCb$b-Nmm-JxE7wqJ5QqcDszu<#e>6XiLVD&K&iTJP<<W3($#X<}rd@{m8G+txsJfSybO-hiD7#NGDNh4TxE#pwktdj~}bpiJbCX&)UmT7HYvL{rF>rzdhNZ!xZl%rWS&taNG1y)QZj=N^a1L;C7ppN7Qae)Ey@{XoD<`MKkR2pu@APdm2<EFj5xDx$kWC8G&+3NsFQ{8l{VaC%fH;9-)P1`ZggmW^-gSn2Z2lWGwuD$><iAi!5!j?-UpKOHnoOc94gjEw)LFIiMFn6^F1(F34XUbh6+>VRo?~1jFrp%v?O4JuODEVHR(!b_4*nlGO-miVmqzA%AVqq-j3QdAn1>2KTvP$<Ff+Lf}}^Ti`N6MY{gm2X9g!Kv=xdanLIwu(50yR4r(e(&oFKQSq_Q3TpUgs7adCD3Bm9bVdX4!a#pjXNXOSq!wp0L%b0_9NGUjGbr<U$g6cV1^#9-+$^yE(0@+BtI?$r>obt4q7ROt8OgUt(wy)Bh0)Mnv!S3}WPrd@YSdvnE+_T$Jkb#9x*C*elm2m(FC@g&41pb#S^!gGjK=ZG&exD(Rh89yLQIrIjEm=~b!uF-OM;U(;Q|}V$!gKwO!E$hH*p>Sy;>|$u0W&ToL+f(&+tEv08a@&!(?RIR6VO&&xP{tW#Er#?n*|m<HLC)M0@!-xT6zJDtKeN5s+7lZ=nCvdoni1xCCI7nwG*G{I-@ME0F^Et;O(UsQ720Nohmd1aEFnt;`7;V2a_foPSN&F>gU1cu^>!e=g9E=V+T+j1$CXoIAyd`n$go$W?pZB69H=RS?S5CKSR~;v19q19lYi#lmxT=InkVc9Ow;?+iuA+bnSgg{Cc?8BcM(q#Smn3n|8h1j#4Gy<J#ftbeTly|5C%7qUuvVPD4=wmR#=R_OGxa#k~$7(lY=Eh&Y$;C4xiYp;mNHbK0W9sM-0eyQ?g*RQ}(X$tm5jN+1B+uJ}Noo)j%oDDwYp=SN<&u_fY8gc~c+x#$bs1#<>D|Osc%~%HodsZ4Da_yjyVzWw40tHRBE@$GcSy`IAs3*K7GHD}Z_1bEA>4w_RLF81Kkw+UfqElc~L!kwI&Zvibgj7jMyJ{bhGcAFaFxZFkY}TQ&uC5aD7aqJ`V*(W{cp`T+cTOsr30V^Ur~elZ{7~*&0z$;PPm)ZkqMmNuN&HtpNYfBu3tcqjgao8I<6VTt5(j4K?d;zM_24T!2IG+flAWai;ZYC)1R1JmzGTS(_}nrp<ps6p=HmYB>2CgA#pZ3aw_BZwp(pUR>1p)=DG{={k}yIpUaf|IXb92(d6`r)8mXyP3^Cnp_iBw;#!6H;yNfSufcKwB4&HTS+uGscvit@ELrO=a@^}WDc4{!*AicoKm?)1g%Z*<Zl$|o2W5qqD<aY8X=acX%4cF&*kHK@D6i>m}OAX`-@MJsxRU!1K7}&uZ<2_-K7x2JAKfMv-*Gdj!)bLUgP{<ay`4B79F>-w7MVd_kwCA<0Oyg+aJvb;=w=ujq-@uNwNxFjQatdvTLjbQo!YYalJ6@l@rT*MKySr>E9-x%wm1G#3jL&rHsMwhx0BAI@s|%vJH+GbQVU^wKdX$;TfIUFo2%=PKaG~T=C{K@f3=apx1-rgrasLka$WuKgYL|7PW~e>TjWZhm*eH?}!6NRxd26W+5$Muy-Own+ZJ!|ZRGU<E@kPBgfaNsV$E-WJ;QsdM6LQ_O&{~AxB+TY>?w|NouzNK!*#~^UM|;10vI<6rh|n1bbA2C_%t-!%C?f1t_W+5X`7n8nHyBhQZ%Nn=3!yk#;pxJ?G9y^p7OlkmwD~zEJRu3S+R^QinhglJo|UEWO^heRtwm%hMwciJKbGL^5a0Q;n4`7FAm)h;#XoMX70NU>wympZxD7(3J(Jxhx-BDR;2Zu?lq$v}V-E5Z#9I>UbcJJ`fxtF9c`wb;`aM8M<!wlvW>?rXz2gMIpJsV!ibIJ+7b6pC%-$B%61K4g>?&2o*V+4TsKkn|u!YB@<XkF?{-%@6kY5qJ`dZ>y$|f%?*TZhvsmu;VBT6$imb6>eEJQGn9$i;PB}F8sjb}qZ!UGLtS37>-6l<$-@2B^e!8pzrw?QSxn+!tu-jHKsG&yr5kq4<}>g%RxW#Kc`8#vvKz&0@Jq`bpS<I3b9BW2sTg4c?$%JHWlx%6ciYf(b4x(p^wdM&kv0o37j9vuK!st+u&l8G{xBd|G>Ovwb0T4nrosgfcnURA)g<()cLNaYt(&SHUx(!?e}-tWG6?+_;88`9`LKh~5$6YSVx*QR{u`CM)1`SmmPv)bt}kDZfZ?3lPREW>htcKEpOBG3E8lR+2;MTlVGoRp3(tw8?8$sVr#I)pw=dD2*8KDmFJ4n9(<(VNO@2N7E5Xgz^QC(?47vo^26!olzJ)4u$<1)p`9sb{!OT(|!Ep$OQBgslP#XRhjEg44rZhJ^^Na&o8+3Li>+V`z{F_1OWm_eYrBSM16Xt(}~eioq+UTb(pmgWtBn^JcSHo^4nyWK7e@w5pa&H&zOFplOQrAVvdnN~7A56dYg~VG~RF>?UP#+>&!Ki+OoOCBdkqB=nD&Q1|z(6u)a*EBjN01>fKtC0B^G%xOK^?~Lm%wPm`pSciZR@f0jTj2-o`2VJW8OOGlXMgovfDFT;$v@^5RQY<7Tzf6ouX?Owtp>otfEoYbJZW|Lv7uM`m%{ovD=bbwfjS7|XS3+A<s9w2E8iUkU6)EzdqDz2)X#ZvVyZTpbMa-l^KQ>W01-4recvdRV-KhlfP)|GNSVSGq$tl~RI2j7Rl;Mp6vUp2#j6RgYh3dS`8R!|jCw%eLtV?Uc;aQz01G$~BL+OxMHY;F6fH^GHBt!anUhJ)M+eHDqsqgb8(*YngYZo<t><;GYKD2$}CB%$t!*Jdc=q<9fesXLIR*mRb+EZ%Jq_A0#QI$9pr!As0@U$&s={BfSYg~pUn&?d3f^7DiJ=dw=uE55o2kp1t!_No_As2LBaTm72d4uc)NC#pM`Pb@ghu^#D(!|k46dB1v#6EtDoalVYppq;dihRFQob+s|63j>DS3)VYeCEUeW<sY(1RoK~Q0J=+CHR*_C59iiLk2<S{yI-7#WjYP5X}9VV(MtsDj@7hwua%6h5?`0(IG+cgV`D%+MO+8A~rl?KFKab;rFyd7U%jA7N1G)j3SUnQ~JsFm-V>~I!JKv#Dg9w`49s%cj<nWy}g0S_fI#3a^Lc-R9^$brXN-JNK%C*R(PEfus~XF1W}bCQ-OTC;hpQu)v(Q@DttFT{}sOQq)MyCOGO3r8hh7vvnIq2_eb7}Yb0w4V3th^A>s@pT4O?&wesr3J9zgN7Fp3!^hT$!FuRvN=sMn&#=kPTFp$A=wu%g>?6D9$f*3Y6Nh!a{a(EFqt1&&SqRbY$MzM`+o^^CTujOjXefN;F3!)$3KBO*woA7Dtcsciv>#|#WmJDipl5365(F?(#fUKI9|K6UpZBb4HG7$fEapW@?6_Pf+DnXLL$wb$c<a+(W>UW%0a5pxPSso|Eu<*)pFbed)eV1${^M4Vvh=F%%A_%cQQ;-&tyK<pCVM-{(zQ7>OauDsoR$7iBo{8u(V(~5v0;GeeF4a9qlI|^8DtbLt3wb6^@iRH$?_qrq3ux{wBK<GL?pQ&olAnl3c3KW#yzIjNZ5izQ5@1lP{Xn}TUdV(f2{tP<2<EZ3NhU@t1ksBXU?<h@jWd=KYSf4a)^Qvslrp>>Ov74}{fU;>+MHHqK%Rizu*<P}|M*)#9H&eD(94w!haJ9$PD%Bvqpodc>t9_FzIf;t{pb=P=9pmRae<L7Q&1Ztem+dV0H;GF1J9fn#CnSX8(Q5?2_Qo?q+^o%$Z1ni{c=&eiKD*X15O-{AMwIp+EPhF&dF%IYQV{T<HWl2oDTki1@+tc`;KOXkX=xYEKt{pz^Z`Ol{9gb81VsPSwWi8qMnAr=90-@sk-=Yi`LSGP6Jx95k|2SqQEGHNB2W00*TIcT-^(`b9m}KA&jxfo10Fy&3rvm<TA>p!`rSk_vC14ay;F)rx*VNF-!@b*B2gAc9)Ld_{sL$fvXqSZe4|j{Q^3Ktarjre?K54p{v%H7$Dchn{IubN)UAu)nTW+!AdB1Jdjiga;#c8{t$%v|B!O9XL(zR%gqFcmGBh+YT^~Y242)AlxTSof|DYZ9$K`?th--+C@B+#RS<JC?3Y8oTXkjAszauwJlvTcGzQZpyszkHtySMwVI+T9#02%;KZ_^<1Q$Fez?lyrL9of$R7eP2xD~TT`}fDgFD)EKmk0+YY&;lw6H9n7ak=5-oSn7psa;)o{_o;iKUpzQ6hDrHD>XNS+W%k(C@WyBeay0L8gUlK-$m2Gm_t}uqJ?p4%OVe`g!BRTTcUGJ*Yw>|sQ?>?2|?+?h6}G4I9K5%h|&OWXeQIdJ?{<a&pfX?P9zWu3ozQi;8dwOz=_X;X&L>;;|LPUyWmWdBl=WHFnEX6gyqqjwe7G`XJC$jM%-1q43%M%nwYbKlBE(>iTl}(DIKS>!lggPO|L6SMYC`rUjA0><WYH6w_RtVfyK3|we3Vh<bWg`u<W!4+^HF0`#il^xBBL*1zCA2UwLJ+6!y<VJ3OflCJr>M_05tDdsl4kjOLjfp*PbtMwp90c-oPF3=&pLmXvYm!>@Zz-NB;Lj^K0i{aVR0z0&M=s}oZ4Lio0re{(%PV&i`m_8=8Rb~ddMhOVF8cl*seg3>{5*U2oYM2+CP3!j<}*a57DKrxN9F4kKBuKdr%ncI7cXO8hDtx*V#QuGOk<XjBLeOk)7jbT!d%qd-WT$&)fB-&gqma~-+{y)TWwN7|^jqYLL+43ZoANG6;g@Z|(OXV`T3dONV4CX@w3Wt%@BS;QB&D=ag9?0d>Bw0Hh?WC4G{2Q#h$!VF8$E6W}|M2fVCz5z2!t<wv{Xq*Ju5o7(CiQ9f%#rruqn71m)L&$S`ddYf+GB|NVPeuY7W@CmUfZq&z6-ip%$z6`5Bp>jCK09H>t&|Vu~3hJO_?^f={HqgM4&%Mg2wp{65>94I)OmOjs*GFNC>Dx7*(T5-8ZZ&Ey>6HtJ`MQkKx=h!Ox?tBzcL*XG6#$f}^w6!*8FPuM$IsSsv*TI!s+IW#iUXo@Gs@Z`kk?9*^alBz)OU5_)e<;RP8Ih`pvK9cV{J#XeCAtaL?@1F7qrfhS-!W~Y|m)P~!jUZ3Ewit;J>Eo=ddk?X@S_sIF>`sCJ%3OJS=cBDpatCHO4bye3_UvsYUHPjmL?Q}9Cw0PT(vS87rU%S*49+$|&7J#^Y)ND|%Y``VKW+9-9$Dnd4M3n^P{Hp!v0gqSbai$Rlkq0*MdLVTwE4^&#4A<aI-k2vk1{m7%^&uU*q1ro1DFJcs9ynD2i~Angqdgm2d>k}X5l|iIEdaJ#rIQ$dm&EEfJ_b=dCu4zC+a(|?-YxJU?r(9hro>Xq*YtTEv)mBE!5BcwxQPywd02}LGl*Pb@ReR6eGcv?-h01nhMctko-a7e6aXvh6(<E8eeJCmwDv?+Y#q^W0tEE=WC$$4?i}QzW)H@-mx>ZR7XZA*bi3J>(e=-J6xqGmcYl36&Rc^Q(Zp}gEeB9M{D1-j!-4>((H5^L52J27Cg8&=Y*&=+2?ks^VO~eaSePHfoTo~vWhIO#HOtsOR31!8<d%|9Lhas92z|;_mVRF~;v;Qa%P*QQ`jhm3@zq83Nw(F0c~qhFVivm)o7dG~1g4a3hhV>_hNS}k`&~kay>|U)j{lsus*&A@rwrYxdwRnlwhQ@s$3+I{BL1W=wxX0(lLLc27RRnEm;V~%FIifPCo4|v)}+461$cC``tKhx0;4P>f9$ozBPD2n#m~49dj+|NQk~!whIXl(aV+!fT~~^=2gvqN60x1YTmXo?0O=wYIKwWzCU{f;k<;b~KEX4<sPPmL{+?=O>q=}NIMHr+Jr0D(0T`a#Ib%RhZ!gEDgF4c`7zn_>g%)Mg&)na=wRdXW5u0kACwj@%UUgNS=D_S`av)cWX1Z4%NQIa;u>G0HCEH;sj)_y;5Je^pZPrFXM}N{e)T0U~d*sL}k_Qpx0O#?;zr!p~(f)4A0tKF+7hR*(2>_D}L-7Q&q!g9NVZ)6Cr0&VXkukD9OeRkEG$TF{<*Wc#lq=lxPl594l1jqAK-5m!{5D`g0TXcR^h{FG7+@wbnkussK|fc<J*RomVSi9+pJ)0^`Edy-du<P^88DOXbypB%yO^^&ylDQu$zPNJ6)&z>Zv54clOzw+z{@eShpYWSdrlfB*CWH#b1gZADsvd10!Z_~J>>ZA+&^_~7SATKcoZ|inzhLrzQ$8@rs;aVLBPI)KRH*tL9j3Jt#Ztf`yT4)!5yD5UV<~jx~0C{rjB!YskAuQF<;MH71L;j<Mmbv#US8#H3f${xGL5gg@82$AjotWP*$e?G2_{BIakUu2G9;G3KFfXAkmhO_Zki>ZW%WXv;j#rztNQ0fY~MO2yBglSIGVgvfo>&B~Us%gwV(zbFJ<l-3NfKbA*v*q%Q>asi^Y#ds?FgViJvH9g99`&(1=m<SN%dZ6=L3?=QV}l7zIPJR7{I0p^F?!f7M<R^Bk{Xy6!<Y#&?+UwSH@wf7*EQKSDk&*CQ^tbz;ugrYXgZpsl)hU=?`Q7BGpS^_wiGUmb<EHt7r@6v`j_GAK)3BeSL<up3WYJ}K;FK!Ms0&@fbKk`uf@T2%0gFac%JLe$3SYvvhFp;&)yW@J^edrV^*|7eDue%pQ?H1PwOhlA*B$&z~Q%q?s&A8K$&D)?ugTSrNIVY@)Uizu{R&1`bpbb+2^jWquUb%@aumRCq0uVCrj}YUOhKsyWxl8?%|5F`a_qu3Wfj!2MMSXW|S=>QcsXYgiKDCQ78xG*s{8|oFxLnrCkY(kP=d#BMEt3SJ;8H;|Ev(iXuf~$Vy_h{RUdX0o?vH4n(g&XWyQbn@EV`G36~x-!V+Wy-B<Kefa`)>AJmb*W|M_mhP8J1KZqo+;5Qz6k|9)-T)v_DF;8FO815?9)nPmWb+Yl{${IOfZBy-Dzu7}$Y$~57Eg{?W{2Eg)4focF}5~sf6o5J7(rX*5;jPlnv^3@IZtL&7!(9vngSIL9e$_?gAZvmj|_qwXa!V7NW9ZQmDLlkm@L73fqE|rg_Md6oGSAI;q#WM&G^&RY88C)D77#XwTZEQ@djqA5(ji=PV(+>0f6O^HrXps&Vqh*B(`8%#7Sdi6Y^}0jo$XTKJ9Gv-rO`{<f>_BLH?2mx_YEC*QV&7rzHnstK;J%0h{8Rio2VfWp#~X!ZQOtZ`uY0=utL{S<WOAgoIIDUOdRCo>EOW(4)a;~Ag(+VowF<J<tD*a5KV7PQDgHd-W)ITU4j0GuK+j0OB_F-GSLZr{O@Jq1Kdjrv@_Qn$_c7@euOX*)6DOli+W72mJ!qiJgIA_;1D)}>VzpXr;CdGy(g8PnuzLtO%yrVHv1Mp*`5+#i8rg4cy!3pV%<V!<CC<hJX7*ozQ8BU@RT-XL*qU<W07pR&MwMF?IY>S*9zWQ&2?lFQcZbV>t5Yx_|Mz`PXjjUZuD{}2MTsN+Rh%^$6;YIvi1%o#e0Wz4<b`hKgElLlPzPo+3mg;Dx^jK6u6357Xi*LLn~ok6m;>qR-#v4wK+1^`B>SWC69acTd>ZD{{^4iKbAAe<&h@`0-@GU60#v`O_cWqZsUJySE*Rm)T+u_6nA|XXR>mR=YyoyEegd1=a&i#y7ulld^T%oPz6@quzQVL$?TD*a;`E&`_Kd_zRRIxfZgjAqG2%U?=}+Z#H*p<vqFDuW+dQ?&(OQG^$7U^U<WxF={tal?8H`^0cT0REBjKMt%ozL*B-@r@Awp7zSBo@j%Eg)KGr@^j_^JUvgxpRUxeQF22!N7rS2hi4Y6WmS5|~t08LCy+l=8Pfj2bGv^j4E#r2hsS<YlFjSh;DL$r~7X&OLBiXjJ>F(uU*|=SF~hE6#3cJJqUcz2LkX$)s8)EF_HYg)xk<fM}VJqdCrXZnekJU)f2d!^K2Q-Fr(}mgDMZLryy8z8F&c;L6wIv8EoM@Os%Y2mnM|O&wRjl&LC56$!LW5!U9X)njbXWhGoKFw7~*4j4sAX2eo4Y;|t5MMFo!CYIf|)cD@Q78fSi#gwj)?+Mbb@N<3s#PpCX5in!&4^bcEL0<(LJMjv6qh{TlFI7E^M9?D>3iHM`^z3gs8D@K_RcU=<iMYh-4=p$P@|Rfw+!I&0XhT{uOY(jVvhq)^Wxj@bm`uzIT!sp;Y7?Le_U^voW&)g~MPQ&-sj;+^43P%fr4OOZ6<V_8tUcFiH;yQ@S33#Y(pd**FK_FQJR!H8?2a<X9UPVCwiOkrwzR6Qj{bvIHC}X82_dI~GDOr~5<R`%#e3w{CrYY~H8&I~w7x`n@gx?vz#ek6Hn)%lIRJ7aLveP5K0G+UZ1PGq&X;~>#rl7$3vE{hF>YR`mC+jW6*C|VQ)2L;QqISs24m)O^qdc=cAQfk#=WQum;K);KY%A4CB}xMWe}(~A6-sg6)~ovFTBi~eJtbDFzE%}<v0m!43i>gY(8;5HqXN0BtrG{?Q){l4pNh(G2ffUkGkoyBk1ly0bA51`3M_%CN3PNYNa3DQ{aFO^$pN4Ta><b1Nk%_%vK&Dq7F2;7WS;_kCo_Bmv*Td)0|t{;#DDT1+F0q|CRu8V^kNWPsCC1`cn~rtni)HdB(4QV}WnM$D#CzqY{`V464A$ZiG$VZ5smNw;a0@b>ZS*V2JEa#)y6?twZ2UrB^bx1=dQZsE1lM`891ol!EKiBD*DHpk$ZCWM?flO?eZq3oIee?NJ!hlEa86Jpg^eD}y$Z@X>Q{ADokWMsq9WhB&d~>S#9P?oM4dI2P{Heo=@1T{AB&5-R>{>pjrO%b=RM^pkZ`EX{R<KnaZgMtYa6J4lL8{0Be2Qh4vc*GN2C=k7Wk=Is@Mxu6U+0C_*V->lomKXOm6b`ByjC}hJHk^EpsKWZI_%EE4#7Qvut9s)F!yiZOuJw{fnryW?nT^>%x^;)`#eBOWco5&tLgsCjdrF*zn>Ye9#uB~mfl3X76b6qV%LF-vWo}zSufa^|vT`m>DgoNTX$oIN}0|;;vI+SMnB3W0-A?Qq<aWjhpzNwN;2uurXLh!82?g^Pc4A&a!mi2@{Xmv~m7%*Hu3Z^jJJE}nw-4@(#3yoCz=`FUVcf)-H`M{i&2eTd=jH#_H-omomnYGP-o7x07xC)}AyftpHE#04`R~;kJsmN~<$whtNX4cRpI3(vFSgA=JXuSk9^NT60H)jxihtw9@VV#gPx?9BTxJ1kb^;Ogq7-E5Tv4WVY;t|+x60zj$czjpW`o?*hvaLR%rph?~**cdly<qwZfaQFSITymVNlxsmhODohV{UFgZFH$RFl6pZCC)eCo~0-xia?z)^STBw1W;=npZdN=fovm+GfQ6r7+FSme-b<6^MQU>WJNfY0!6*s5?n!3j~Idrl3~?57)HUr77WKCp3y2Oyw4M5ikh)mDkaFk-HUc1TG4H4ss1TF@Be}l(zfXtT+>z%A-twksfr?qS_ZG)?|%FrJz2tZgiXc1AeK85_(M3RM(P1Qi;4RQL+T^JF^LD%x(&5%RYd6Kya)LWp=#xcz?cgOb{;{V_>0V*+1-xSCyo5b=@sv9P=AIq@x2x7Z|-{O_$JHP>4$yt3b1t!`)t}>qF2{(jVWrmQQ&zY<o1n%?o|Nl2NS5Q1k(AbPoqQx+MNboJ)0N`;6i<<MUNYoU_4E>PCQ|i3fePBmSU)HQ6S>NbczI~jnUziWcJ2_3bqNZ#FV&E|BL@4_{|(o0}ZLfA3H(uT$?P%-Gw<L>GlE@$#-K;<Rb^gcjGpLPv=3=e07EtS_{Jv-<cdq<_h_g$XqWdh-`NCbsnQ3`jjh^7aT>DT3K|%<C#{*m`KuIVxD%j+gqzgzA6@}M33OK3U7pa5?OK#li(f{XX5UH_Cl34ncnYgP+ENDB!+*?z8Og0)c|rPG`|B`N?=x~Uz&MawJ6e;PO?Krbn&k=2aWNxRLt@lhF|TPgZ0C1BXMjoqwTxYp#tPZ2~y3fz|y98_EZjIEFY%nQDOR#N;(C0GZ?dI;3^4ecX~e2loKSMEdT`6sLolrA6d%uvO4RFjU8Sxj(2CXx|`4F;}95*-#gKsjI3ynv2)oVLVk}Ex%Jjs??<-Q3C;~8Wl(<msf-!5M7Z|V4=kbC2T9K2u?*apN`OC1pR&`B!2HQ_giyr432?lH4VNE<6U9ry^DKuDj*>4Jk6dn@!Qp3Cg@~wx;Svn8J-n5_TrE03rWx=@cxsSen5sC9O;huXJ93hd(_nhM+?O*VE$5Iw*kB?cGZ>CAn*!RdODtD?(nUmgjnpVd&Y-a8=|ZpO?tO-56CZg8KEz3MLO;EwW*w{dmC4jPlybBEARG;qHLo)m#U0Fxz^Sz5gYv%A_~UggP;~I(D&9%F{X$(9Mn{oi_)U#R3K;gr8oczag%)N1I{`6KY9W{-&bR!?FT8hK6iR(`3A<TdFy>!uFxmvwwz+i2?9H?sCuK%~kCUK>&eV!?PsX%hSvWltT|&;`La(r8NPx@CG9?sA`kZ1EOAxmI!@V+ArD2US)H!&&iW{Yt#)Z|Kwn)t4DTM57u;Jh1JW=9JynAWg5uC5QhJT5gD-p_^Lq;?h7Ea*En2an+bO8iF$cG2N$o76cM*r#g6o5$AEFbqCHd&9V!9EM#s`M5OMwg>-J_-AvT@I8ncndN=qY8=&+OGF~dYld0MiJ~66>M3LU08hyPw?tGt!n8O^x~RqQH4Vsj!cG$z}rb@Ni^&W-6|CFA6Niv{_*`odbKn|K<byZ54x=&s<3P{^EBTL4X8{*;%)@a-ip&6ouQ1NEQ7M!l7aRyA&oma{-~!AHlM0|xIx$<A&{Nm;iApnWumF+h^0O=o^9oY%H?D!`-$V}9Mp`}i{GZo6z`Fys(GNjjr2%MQoFahh@E``I(Yjw=rk6K*BbF4vd;1)qPWZyBAX>?@aEMThY~muZs>g*>|vZkrwv#jcDT#{8nk*)PM%)72(r`v6m)67lI@M`Uq?E_wgvyp=gi}lEmjzoZ!-o5nReHP$23bxrhp^ltPVt;t7_?<26{py((!Dj<KgZC=oWcfxE=@hJ4(Wsy}B{I!ID7VSq`kF)VFMEtUNbRuGPAa4oH9a($oMI%G&6GB$*&w?Unpw<~1cx1&Af7LeDrgK$Ix0<s$tkdzSrh_+d)$R}Y&<{n(fD4bJrjD-e$+o5Y&lvGGy)qB{~%7PeMmT{K(;@0jcq0{jLvUC=|M<42vHhS2h{2qkX1D~PqHt3N2G5y<V$gnLu;*3A8`#`JQ}xcMmKi5Ir-Gx%dsBHnLgWqA>Q#XceBEy5l)%O<XHg2Z-eGqf(UqO;~i>|8pvCGvYuQa}i>P(Hl>;W<+E+G#ITC@ZkKj1ew&VL}D&b>#@O=SIAitgYH<B48ew|NTv}%r%JgKJ1B%v^}QKa8!*2#|0(Av9BOr0&={KcVN4-6*QD_94xrx`1s+soxJNO2q|chgpePWrsjsQeA6Y9<UtZbnm{h|r|K)IRxJ^u(7<%--$-=n6wwc7T)KYgCfGpFJLm;=YS15lh^&98p%oxi-V|1FM6w`-rjGEOPYl1DDe{Xx>!!0Tv-*<>$$<n602yP|J>heXYZD<kCNPigfFu^O0S>@xUB;{2^IgnuC^lXbIpMnfWCnUiDVmea#1-^J!F>oRfMI3<G4Y77b39X^YnZgML9N$}p!CQD2;(~PcHCL}4z<T8##x)-fnB<*n=vt7gbW6kS(-`euw9Vqjbs;GNW;32rL$E_9XA?T@P7n1WU$_N(NCIz-L|9DXi2cV+x=HGi&4r-rKE29f5Fi&MyRpmIo~dHl(KP0#Vb<7F5ejI$ucW>18TcG#w(JjG%wsACFk<RGOjMyW%OL~tT9yaq*7jIZ`*L3`Pl!@fu!1hz%r(_@`A8Sx~xf!(w%<ta7V{_x)V740isiwNU}q(N%is43`!2PI`@3+_zyT|kBDyyrmwy<(kR21cb8dKX6E@w&@lLLUpC><iY5e+Ei@zoTHXio1LL_%H3R4I{z0t{Hw)4N@ZrkYNXdjHK@)VrL1}sr5OEL#?XQDImBAXniA+eO-mh=!uP~6+mR+s0Lgsp%2;x@m3L;MYAY|nON(n(PLf}rOrVVfz#yOCmcH}{x<Qom~tmMb4>?-c-cggPSJ)b!`d$I#m!aof<+HgG~A~$W?8Hv3UA&uY!z!+mpFz*HC0_g(i0x@n-*lw;#>E8Ww@c!0O#^?~;8@tI{CX-fq*bN?^B|6tkR;0^jiQbyKy>xi-L5g#S=9PXHic5+GPQIhGP~JPn_VFvSxr3#B(lEZsV-7M%skm<a?35;9rD1E}*!}<UVMq4O;$Cx$l!<hhR326=vi~O*+4viK&!OV(pN##D;kzZibD+Fed_rm8VDo!>FSd6#r6*BZDwBq`_&0~i^L9>olZteB4bLJSi|@X<=gr^iIH~+3R+__m?=3Gz8C{$-8DBsCW^b9qNo;7{yc=xJ$^XiuRHXkuZ<I;2#P^)y5MP|Ub{E~5ugGM2#Hi`!dRAU#CyueLO!~E{sj#_BCKUz2e87rCQ&MfIEsh!ht8aH9eaJ*D+8Jql4Mt5>r>Qa3U2IT`+vJ)mU2vM78>Lg*=U5SmjmCcQw67a7x17OgC%FrnxifRwfQT9-V?qAPV3Lg4u-_kv#~?H=8cdMQlsczb@tW4WSSqnWIir}U_#%ji12vr%7JEz)9+MSd01cpR-qAr-+B_%7MVpc|uQrdcSQwuX7W&m?z0FMqMx2}1B1_U`Gt(}{Dh5W9bds0^B&r(H?lxwPm@8w!3c0l&5)THC$YXk}>bBj8prG*H#s;G_ss&vdl8bhX0WttgeTZfRF@y3_fW&8{5V|@^O=n9iOZZ11inapZw#jckIVQ(SF-ni60ieJJ78s^69bnEpNOn3e4h+9l%t{hwZfsyTBrsZe*rfed6re*<VQGw$gj-5iLSlJ9P>bBkjW9;J&;6V%(ua&)sih4H(ysKnLIta+fT9Va30TEkQ)1@?6)JG1$Yx9vh;(GUKxJf4Lh8>QFkUjKLQ$)_nW*-pa|q3k&D2^q98zgxOTBG&OJkfSm9<!Hh(XtaGc-kWS0_jd8uVb9m1uMEt^y-s8EbQM@f+%9C9$H83DYi^X<=F{8E-(g@i9f_hjJ{K(V5H^7!Johu4IeW+Je3LaRyerc#wTJ$RgTq0xMF1_RV8wJ{fn;CC)AbbrU6-0txFX_(2lXg)uYXF<CWD_wE_>#rj@UKf%Djpq67VbD;{B7sHhB#Y$9ohg1xbh%$+ec{~hKAb~v|)k!yQl+|wMJe~+s;ZR4-5v4v9>u!xz%#E6!?PwLoq9kJ&8%*S}&Mr?FkaLrX;ocixW2yKco7Ok$XK~R)8dFiW#*Ej*YOsmt9UppkCT-53saCS&4yCJt`iWAV-f}#Uu2vA$QR(!tC|woEe@J?w7E_;QUg@T)lr=+VI!&;mG#yAOs#i1To~3M7f!b8mR6%c5?)^f8OL<Uiqf2MCIA*MA?tFb+5d)QxOB+@mn+#Vi$W!W{-D<p6RYl42sp?jHDkG9C^`-9_84}fyN|j|y>oYeV&I1pHR#!bHFf=D+l8y-}$h4o0v`03oY69VKAmy+I4-yeBC^TG9Xkg9F&sl$Gzy}%gGiC|h%otb>z|r;;13)_;Xx5s&sc8@p4}t0X<BlE0_aLa%*(a)LbnUD)ou?7*zyG(y#MB&_j3VsVn^!`o7wTK56@6ruO)^m$K@mwUVT;ebZtk_XK<a-B0Xm%pv(1rycKXwM%p{sfowA^Pdqz?8+;lloD1xHM<AF3Ib7X>q&NQP*S+EWc4)HbA9;G_6Nv$%-?WtqUl6r8pt{6Qa_@Gx+&uNCE>L#@SVi#SVqFuf?%*Y!6bGn#Jm)2VI=a|N3mu4L`2lXuwK-8ed7Y4n{a4sBK0v90z3r<BeZ6w%irU|wGh*dxqkS4({jRRZTIcJ22hGhYB98Lp`h7AKS2N?z%ii5*+*!%#Xw~7Kp&)eg`po|0#G$>psmdYw8V|G|*rQMW%3>me6Z8o!1CIc~yE>{|fhQVYoc_biak0qK(Vk-=W*Nm)kvSN4LQ2J!ehWhAdf&#{cBux<~{k3oX%|UlAlS730`!VKqVvHYEBS!t1^KDsr0OyQg`-X*;b*^9m4QO+J5{QU_qFWM?3ftQ&b^;c3b+wAIFt}mw1b0k3bnl^hKj|wZvPx7C9#kKGFt*p|4?Nq^SnW?tJO*Wz!cm;bVenX!-OOJ_T#VF3q#Uw(VK3y?XguE7lpu<=7@KNsQy3o~EaHfaV=L}32Y<Gj0GU`66AQAws#V2n-A$YWOoXgc64ft`1SDiaVgf`0R}vEw+rFT_I-QkXt;!dsQ@VV?!x7LxDfbv;8M#FAV$QPNnvj~e1%?ZxBWlm1!=vMuY^|keZPl1teC7(kKzn}476WAPSw|ydM0Vz+Hqf^ipDM}g{&RAoJQ!x%PHk4*kz|IKd>U-7Sq%l*^(b)05QTxF^NyV&B0e#3ztibFbInOQ-#<07e|${rStjpmc`%V+P6(<Pl$ivp7pw6}kvqBBY&_arg6MB!2)m(s$JdXUUvuW_8)g4vmhnON+=K7Vxffx-hAg>7r8=gCiD@$svv0FXvn1<8MCxN!AMN#h>*MDWHEz4)2oap)w#*?Ss_p!ZANsqCDz%3YL?Rf$1Jo&?35#}OBZYJU=RpVZfadyY1Rx+u0f@Lj5t1}bKvYr+n#&yN>~k4W4N+Q+Tq>xUnUt<dT1lPArJ4+$2y8LTk&8~1=qC`Z2Qskx@G#*ZnjRdM+tald2}YPvx*`Oz%jDsFcsLWf^yRWH>JDVz+t|6Ws>wRAl8~5~XzGkiY_W0ibS&#p3yRq>nMj2>HI}9qmTR`DrQ5Aq8r@!=6C_madx~6rbb5V!2j9!~f489b<_29`GY>xY7Bx*e|Hv?WObvTjD1w`2`&=L+?Fc?G0vzl?fdtIb&u98@tTsknpLER_HlY)P=t3!g&>qv~?3jAo*6giC-~Imfd33C;rTGlvOXE>pQ&CY(kjNOOg=S4|#58r(8++h@YGfh~hqKuP&+fh0U~C=~I_%G1zt{Ymd&rObng7Xm{MuzdC!hcM<wy7E9`yIVeZO?cjo-H9uw8ppM1Il17(c#d$NlavmtX9Uu=UI5*6y9(J@#|ivVDx+(LwkRKFR&KIhNf{O78Z!NfPvDPLeLNbFbU`ear6m4n7ItJBJds=N9|HD4W9<B|pcJ**R{=jNx-9-E&aJZ|%v}(i?J=GP18r5iK2j_`DK@f0X`S#%A6T@#sD-gidmM|0t!y=fFYv58Jnw5At%^9E0W_M+ZH|W!TKjE8m&DHP)u)BR<GS{=3&LI&l0XhJrh_p&m~ZiX=j1J$S&-;h@8TWI-WR7K3T0YA}vOIx~Pk$>##{kB{XL>0sFC1T@?qfeYbLAc1)@Qv(GV&uBp5K5^Bkbh?OwLS5V#-$%*BMCoVE2aX1;LiROg9@T{jt&d_BC9!lpgQC|<C%PZ|QDG*`qEL=VCkPAzLW6bJk9A$c%9D7ZdxouV-y3uM*IL9mdtPDE4w`w!?txmbWiyd$o|JvC9S&k#CufApLa4;mhDno?iU8WPLjbDPz4!0u?%3hmgs;}WB{RynYBK@E4B0k81+nm%BKi1ne6M#BIX38G{PzawyaJmdD;^!(VY;d|)csFh#WnYCBvSXPO538m4X#~uha}||q77m(#9|23M}{ITPPZm^Jf$a%w@vk~w#}@?&5TpE@9XMaH9>KfKk8M|$wDNnCVW=sv#{2OV*)@0vL;9rvIf|Gh?MjH?nU959d0}AgBk>JID6r6I1M863(LY?WTBBsAf${?q4V%;v1hRcq_M$xc+U8>1?=I$1{t*$M}kEgo6RQjOtg)gce*>BP6yS|5h+uS=|i%w9P%pINPy-vN7OwqU_|ERSkpttZfuB18*so%A6URj3}}D@2S8vhWg^W<1ZhUthmMLN034N$tEQ|}Sotvm0D^!3!%zSm9uo<q;b<%p$<i=S^gU-&m>o@*_7WDKErLl1ow7+V5{7#;d$023Ic?L=%J4p3Ppk+@e@(H|8u%`-^%q$iKooxEh}}yyuiViY2C0}=)^MbQXeEAsW5c*ca&8Y9qFz}<@23vf0Pg(tbOD=|T@9?bi=Gks)1ms~i1nG~ebqWQ!90IoYNB})E|r$OE;mI)BlO}{7Xp>TgOD?I9jzG?=DSy@m|`WhRpjy{Nto~X+Rii2V%^5e4x?%dcL)|lYe^;q3zOOwS6Uz8E~)LaAYvg1ZGPQ{W^AOBY<G#0IuA}f6wV=xWBRgm0R<7?JG+OYU3~!Att>QL;vswi`^C$&7<+7fa7oRQKAmivzk9f^5J<3ENKz|dbPGr~&69H@6&--@3`#mCy{F6mlozuowROpzvw-J)EEB2DqE5eTMas|Q8V-v1@*}<TA7HB2ebVq*X%bhH8mfWSzKRI;fouc@WQyKBH%k|Dg8>-A`|!pf*d)NXiev1I-l>f&RNJl5Xk*x=86jh_VlmhqYU3*W57FjpE78dcydjF%Ez0=mDO{`|OG)*ILcy3A8OFi?af;47^#knP-IS|`^j7i`H6%?E1XIcLQgQus9gCz#ecVqMzX@ytscAo@r3;nHjs)$x8f7hbl?O&~98(v16;K=~12)1sf!BV8RYZL`PhMpXELhCd(l;_5z#+c0rXq|GT@IO(RkUJW60nF-;+WoEmx5S1fl+v2K$lzO>ay5lzJ2qO`Q$fdH%c12XxqWUAGq3+G-oIxg2ZmJP^O5Ix#}n0Y_kZ1J!<KI8rEJTB6CCe)?#Y^%Y=Y-bStV_BBzg{9TG}FO{Y4r2>t+EkCYai0geSN-(9OxrLGmQI8}xH`<Z`0l645_ahWP4kFaxhyPQSGOr8h~A$AJcnFML?e{sUPF>0)(1J;w4DSx6B8>kKS+2~DT`4I@|Z<4j>)xO@krRlJ=sUjaR31IHi6Q3qxeowhaaL@t@aWU)wm5DFHT_%ABzquvS3lQdaF|%cKr&rNqL^kJ_ffD6bW8rqrY$YkyU7Abi+;XupktzRRwL*=)!3#HnGGXw|R^9X{<2V?t6xLV|UTgFNBU8L+AwO6><S1-pc!8^2@a0z83xRAJ5&z2b;VV<VgCrG4%ZOS+fU3TDROGe{_c~#@%32YF5#+#6fvSG3vp!_X0=q6{Iu|erFc%{2Bfq|h6vMIHnF-J+_}IOlAU(?@SLzGtmlBnwJ>!!z7>S-JbePOxPRxj+Atwkt@o}<jaCkSBaCtXdo*RaHds`9f*%c<0d1TjKhihK3<UK>K){TiNndksh%#?4aWMlM47t=h%&|h7PnG+*#S{L&Cw&XW3r(f@^OH$aPn><rrqE!^PGx|wxNv6X<shW%kB7pPTU|>{$MGu8c4z!DGC~ZE;@8lvcV)<H{IeZ0Q&0U229_oW@hr0?Cr^^jiH5-sY_IQ8_>e`^W$P2>nn8v`{5I)^iUy}9K=wT$?XQe`^114lPkRQ+sIP4>AaZ`WmllHUmkemTL=>lTWGp@iC<j(~&G%UK2He>sI<-GW{3em@R4**<e8d4&+tnjuV8FBfdNOf3S4Rr<flARUHAXZj;fzK{a3b2F46xWdBA{LXv1ZcVH&kY!b-*D3m+F_CEnh&=6{2^;w58_q9tu+LB?${X;nz!~OjmG-GjSDg)<eV9Zo$wiY;$`&RrGBqg213m$pMtpaO=BTv_mBELw&zy*7rK4iN;o6!V(~a<8CL%f!BfavnI4c(RWUh(+7{@D&QAC|F`Z77oy)zWVR$Bofe%P@MAGe{C*PnPe8+Pdo$Uv0!2zht0pV`yCR?y^8YY(M|HHo-Mp+MzXC>`A$-HGBfp-ynu$}0{(iKyOGNs;dF*Y(DnFq_wAN#4lbmeBBQ%ood6Rx_HdU7!G58`ZkLgqeB<qs^J`Ixyq9Ycm7GXicTzjZP(xOFd%hsu!TsJT_NfuJSRCT>c;gcxvtHp3(>EUy=6F2#*+?WM_Mqv&6h9Gyl?zX&(gYDF*jt_v+A%TFN9RUSVUYR=Nm2Jnkbkyd(!@HwWC^@6Su<hWBnPg0wCtc+#db%p|JesUfA+QFV;QY5X$$M^g5krB_&$31tjh|k|15dw>ZDXdswXTu{s%2VQeJns8AoWIHYNHk70+!th}T6j}P*fWh3;ghzHz$uiFG?3i|ACfhUT~zKRu)*KL#K@0WDBpJti22~XTp(6v#3oT=@5b1(6Z<%}jDzeSr`0iAKCeE!F0$gtq}V#KiV9TR%;}|CK(h|oc)&x?Lt$UhUIn)j{Q5O@Otl}eM!Izl(e*qIrdh~=j4;7rz&0~bQ9=@A;(zMSw9bSOar~2BaMhwRFHmT;WwdFZL)g(&(ESxy>)&FN=jp!7kTG?R0$Bm(^_C6MVvbx$RFcZNe=Ab!okn3sN6i~u9*F!d+fJ&j-C)Zy6|+EaxXjt%U+V+abR>mI1H1Kvq&Y2yQ%u^%AlRM<LoX$;-t;r%3*dB}a7Cx4b^Z~tyD<&c#++_Dije&VI71gpuZ@90mO3dq6Sk?){p+W~IkL|{Q&)nx{G_+#B0HIAc36()axC|WH4lCNEEPnXIhGQ|-qGT0zhhZKPa9bio_wHHfLExIqP2UU=`QjrB+57&Asov1`&pOAqXr&H$+%;Tf)si8bKjm`9ViA{27TV9OVLiiPKS71y)6uhXS5`^bKro415~82CDz{;RKs@#1gz9jtd|{Vxs-+pQ;0PSE?}ZR!>u`!@0lP?;f)Z8nU-F9AQ`d5rD*`+=p(_TAkD%wLkLKy3&C2lx)P(ri*!D3D)Or@v_-U};Yb2=5s~N?`=IR|W^ZEmCZ>L-hB<#1lt=v0l1p-IAc7n6mEwCmIlak;NX`HBigNFC9iUmC_9Dqs;C+-n0>@-ETI=sy$!Kl`Sk&Gr<HqfIpk>;KQ)(TNY8_$n#lHvI6+W`;D+KW|rEznh#^eUx-c8AEoGQhwkq!WY3Cfb3?RWd33oO>d1ppGg<hf}hS70%^23t)j)R|X^=F&R*<d;QYg86U^Dns|qIfZi)+}RtS_H=8OV!K@n<sp8fBlZiRmeJj_|FXo`{2Ag~m0=i2mb3)yLZU1ku3DCkY`f?sSD_5nGp4A<?YvH9^5ZuY^rH&K{`|E#;vtkP*N2TzZcCu%tRabiLDw~FJdqEvGdxD>Vjz+^`u<Pd^Vx^8O0s;(_ks1L6sC7?Phu5w@5{7%Qw?D}r{HWG!z45_&)XwRG_VxYy*WqSd-d*_)F{QE>fI4QKP-+`#-yb)E#ZfgUT^EoN}_Bk_K_zJnv}ExjZ}FBa$aCbDQ;;ktW4@Se!94%1kfDp5oMiAl0`Af*=<7(rKdyeu|dL^yZs!+qM0<--J9W~z~2b3Bx*T`P6iTIvL>e}1*fJ!vaw$y3cw(}SjD5GNHYq>dXaGu5+6JOu4WE6hWc(KrxIeZG~OpVT3{2&r3ixb6+rU`w=4bHe^_~tltK`M%vBY~5uq#cXbY#7JcJZq!({@Ie=EMO`e)(*WI!5zt!&Jr8y!g!z)r-aKI}GgdzqtTg-0a)GD?#2{!t$fbqUo<2T9r?l(Xf5tk0rA{c0-fU(wU=4C$r8xI<vhju2zA-}Rb?g7C6i?Ea+`Rdscc!QquWZoKda%z#9etajDiQ7on=%o}j-7wL>^EANJaBeoltDa*UloX=;l^5zK~JGTW>TJ(Q`bDZY)8W92^1i1^f)T|@oSW8Hx9D#<N@G`COQcl%39xJnJ7q5W6Uwz7eBt6+f^%BPwMX<d7JTHA7V*&(%bbgqtKa&T}4}qZ23nT~xwIc<Bs8I!i7d-#Z`X{drGBMLiqP;P$0!sQO^-YUUkiV8gkZR}cVTq=^UFGob_?QpBGTK{fPSW6BgKpLrx{jd}1u5i<<+3Z|6J@TJHczwE5-bHNIOH*SY8tYbcwkbckUkj5e3c=n5(TatIMa1xZLCg`KVH{`ZZGf`BDWcOCDUw>7!#aSAxlp1C{E<?yy%Hke?doVthH8QpS0n9H6Y9Ll8mTXq89lRoHbH{>l(W(;B{GyHc3S0{P$UE#fr|KX?D_0x=3b6ZuF?6Ou*Eda1G^CT{Mm_#~6Cd{q<d*3<yL}c&F|)g0KT$vF+C9xDd!k2Wr-kx$y4VCIRuJnPvu2w3%OM6x5{7d#iAO)&MjWqXn4Z#-jx+{OEQ<e)DC(L!Xuxh71&ipl)e9y3(XcH4@{aK?KJ!xcA#;#J+fMc#}=E9P}5Xg$X&o^OV|*<HZ4v9OriUULS4J$Nx}zK|oN*E%AVz<ohtUH@}SaqVY<KVsgSJIoC%mV`{L7*ZToGx0+w53B@3ig-kN!!21=Q)Eihq`A`|LRdX3QwxVx>bscYPA|mS9Y1f?vchUYw&#6%q3`F!vgp%7i5mLhU4(UcGp+l5+w<I@&sA{<pZm%;V^^JeFD)4oz9tk{Zs{;fjz<rP~0Z*kg7OH%x-rV6oQK5{&@a7;1p+r=Dx-qpq)f+0!9Rhbk7r+?6UV}-TWTi?0%r7blRfug_0{(SdXLmX#wTg$i<Nd8XeRBaUJRmkChffb`;wYOLlx10wbLJtL0Qy_$DZBS8kxQy>L+pzQEr;*`Nkd@mg7>)NVcPo|g=cnPHU_lsjeuo@;d9XaL`N{H*n@%3F<*6+a@CmC`9F$rqV|+o3%~xBZS%SKcMZcu+enMzs;JGggd^<JJ}Vk59&7o+ZM0%Z>n`493@~y@I};wem;&7wk{LZUNttfDg}z@3X5a+g=9}2P^dgu==jv*>`mq=3CIao0OhG349!{aZ(!53(jZta3A5aOTQ|SF+AN5f42dK1eIj&X4Hb&wD$HXa?D}rSt0_F~kY`>JxkrT%6I_U(<$jd^RQt?ST!dnCZva9AXEz4k5C$Ka8tj2vUE!DZ8Z3Sd9-(m)bK;J0jPHake021gPKnI-tjlCjCgk`3Yn%xRR(1R{0Ip3zQVGqm%#g3m}XJLzlb6<DKM(5(j#V05Trvzi&yjw8n6pTZzIf9~wFIo_t*By?jxpJTeDO}RBOEnadA(O(jL5aNaY{}*!fb7r;@`Js+zzDqO(y%O{{!v*&^`B=c?<DBiX(cW(sF&?3hTdZ?9DG?+;==s<wWiWMh6%IHm}!;QCrBKdMpBFgMX(A(k!F}|Q&1nX3~A1cAhLiVY~X)jeBHwR93OE}7SB=pQ_PwFQ&h)FJ_`%=LwUR}q~r>I2(vv(r1;syMfY_v0QS;&)hG8z6eAxc^7pj$)C-H>IuoWcbXk$kLs8gAhm11hSE!mIoOWa`k@VyYYe{I?GWAw8u5qKyARt4<MPqE?1U<ouYW(m(Qz_oH^8En^!kh>cBqmB_w#Kers6ix!o}2YfSkfWz7<3zhDn_dj**5J5e{jrUo6aGswQfoF<6RebaPzCWwz3}#wr$xY2Z73H55CLyV8_1UGr_Fx@&}U-1DupoqGvb|J>@@`<RFqy8lrj03c?Z^L;W@^@zeVt4PTe|k_A;+MF59W*ZKxl2+L4gxT2+lSNXr$Y_vC8$_9;{Y#nG>BpHq6L>|Zkpg*@^nR@af&SN6tPbIsdz>tx=(82hOx!+gV4%+?->m))(sRU`sN+UzjS`=5hYQI1V-Qj7NhJp&gUD?YU#<JD*9mW-ZZv6&vmUJOr90>qZ0h9|=$DjO35+p+3B6-C%U0cBTs}E%&Pcw%%Dj3EO6b;nWrzH*$vGRm^Fh{h2nZ16c30#B@4u3ytH;{sgHj7M3lmQ%x3t9A7oXA|440%jOU{Jx|F$Qro={I$R<vj**vG;lcr|(q~h4KFJ!mKIDwbUB?B{cTQLQw&Du;pz|3A+aN6ml#@CghhLznLHl6qv+iOHk;~y-Uf;$+63AWl{3p4Dxvs#c)#&sv1n%tLLnMG>$70hRb3r&r<TvZcY}4@YUlD%lnH1+dWIP+SQ4*Nmu`b9rA&5-6?&GTUV&HUw=MGx1ekE4ior{1tNSi8vyTZL)YNK_0^#^9<Go~au}-Pe42>Pzm_!sl_Lm1M_w}cZnQ`WRP?tcyb|Mg|L%J29%V3krd=0&qLOja<sE1gicQ|Z9f8GXS_ae6JlNL~+L&nzRD=yFO!x_EaC2EWQd9*_m34PQ=bM#1SLnz-D%|vabOIde2$;Yi%BcsE+gWYx=%%mgkP*+If(+ogTACe_<3>xjnQt_yjQwYen|6HNz}O^ZV0Vav5gw+`f#V0mAL;T55}F?1fLfD|HrED(<_e8%!M19qhe@X`cI{?C%=tRpJQU?jqyf%zfzMn?sZM{LbfGK`+hH9j!ZE2ab9SW4%dQ@P)j_7W>}zD|64V<)S7aa>*k`+#YKWOMrhzh1E2a1l8EnFx5B2kU?V&TpD|p}>FYL5YENE328Jjc@>k2U00zKKmw-9wRE5(iGW^{T5J(U>C(7?mRq7fpCDEt=Juh1@-no-$%@fTuoGf76uRQiM0?sOXy|D7S}>t?ubG(;Dy-Y-@qY76;5^T>+ev=~T@Q*D6*j{^4dP^u^eN9Za?t@l-GZZzOEDljPOnB}F$ZA?gW8nl2~c_l0#3ON;`UuVJn^&b4THi_%Jkao+QX4GoXF?oL~1`PV7r2w*X!XZFdO?iT-(oc-y`QyDQ;Ac#W@h2dNP)7pUQUy?OY)`vCfV8CO-ijy`Jcn46n%_AhYg4OZX5SQ)_NL1Qk$`J9?{jZ5L74#C7UrTbvRALsw|bnGg&qb)+)^Li>8PL-I9DJ-iqy!aVp9EiL<&9!R#AWQ$w@qK2_&E-&3gAuqp#V`rQu+)pB?#+_^X<!8l7P%H5Wvpjp$0Tjs@t)hiB>K$=}f6Gd4yvHx)UnqT1$Jf%KF(bmPJk@fH?#Rs9A*K#QmA#56L;*x@G{F&nBsG4UOomf6O8acmB?rd2vj>_QxN;0=$Ks(^X^{e=u@1*hJe31(NfD7!{X`Pp8GR;9m>xLnM}7c?rx+Mw>jSD_1~qKD4eRTIzJgqiC2L$^{xWMl|bF)hw=cXPk&@+a`pA&M5Trp{t;SSuOWcKwKN_VX0X?mW>XZ~bH_i8O*VWezBC`wx`5GHnE86cD%((f9AjDc%zIAS8wuKh*cv?*2tqq#=*lMzL?0Jk$M^g&wLH!g>NAh}^~THRu;)N~k2vx_F@aBZ9dWXYAsUo3<7l2rCR1VBYFFUGJhg$2pmecL^gSTgMVKU)L6sjqs?g9|(~Zz--wA2rOo&fPyNhJBAX&d!Mnv!3<g~Czvl%2SpJR&UH(}R(f_&XMPL<`|M$(e*R<fJLJIu0EmC<)X})`;Lf&ni(+&p%iI6ZCli9sHW`P9OY=XX)!j7qS783sZuY4d>6if8W;wjqZcEMW*%hHbjMdzXOwQ4l$e1qw><$F!Kj-s2R(Yu-bWZ{#RtlwfF(yVk&0~z+Od880e8<NDf)#V>4fGcGh~gr*+dib22o^H`J;LTmsVaib9K9trwDGq_Mi~=8!(gNehl>?~?Ren3b9`((9FeuQ(W+P7x1kK57LdLAq~kg>j!Tb1M<U>=KMN96w>7WlARvNiE-`v9?G%9JxlrS{oH7Epj}cJ#0Xwu%oWjq(V*w#*02Q@QXwBZ5iWelsyhk40FC%b0bcaI!(K!`Rs}L2K;OL$GkZBzj_N1$599IwP$M=q4TT_d#7+fli)qCFlG8PaVGMk(be#EAhPE0p!o>~pX#qLR|Q033uC%htuA|np$%&MpOC1-q;*6}$`2(3a4qP&-dJB68xjoeX}hlQY{H4Dj9Pp1s;^w0m+9p!e3ZUd2hgArdJSV{^r$bUhMv_j#NSur@5@6RB4)Y!1V2L-U$!8{o%X;m3h5f#d8VODXI|Aiex*NX%G!ZE9MJBqVj4M$VAf3}axGrpqNi#G?CHP=yNBx6tPFZle>7NJ8GEt*3T<P559g<v!>+Oq>GPqf#mxea8{76}G$vMDdhi9#vG>)uYssq|{prn6zmlo1<KL0o0+oz-}$#$R23n474PsL)QB(M4tF$+sSr%PRaG7dl=HllN)uJ8|qsH(OyR+&1mb**Cy*u9@i0sc}}nM#rPNVR<;UaSAiyCRA4UbUomj=14z5HDu|m?T<})ceaIWfTKo3KpIyQPdM?+MrLDeHyr$0VhhG|f*DNr-A5O(4kF5?M8MC>gI07U0(XrsuSRI^-R@xDZF+}h@QaMUik9)$)aYNi+a9_tW{yb+;vI#4Cp{W#P@IVR;874Xx-jU#V<GX#H7!Q+dQGX*SMOqbXw2;ifnt-z;Qqa;yye{Z7m&5J<1w}5BRP}%zi)i1V><~k(K7;zn}k_31744q$RWs)QqBe{+BFg?U~kL(H_EnNgwU0IHj`4w?L9SON?Wy@h1a}^tizv-5cFHVtns9%Fy7eKN`NMA@Hh5qGB;*!QBRS6shJ_Fu?wQ{6O7}cD)tA|J1w@$@{zVEzkb|}MkJhYVL@S$v0(SJELnJLPer^bm&+seQTR#T!V1`>J5n|$7TN+i355Ja#*9=&N6C2bc;XRCuOf~@GS0h42~jv8C-3;D(XST7vN<ohfGz~(JO}U{>lfpFFbdrJ!#@Zjl$O;jJKI5?omxJJ2PFd7dDgyJx)w50SVzIH=9=qte}&&UFpGSP;|2YxIYGh)&C?BwHbps4pSk!!v^6=Hn*N(y%<?T>1sD{mlQ<q4XD5{<Hb2xn7Xl4QXQ%JivZ9Zk<sqy^P+T=g@CCB&okF_?zw2fR?UP&MVo}Ms%M{;`1c~oMP_caFk|_9;fAQ;5f*CN5Yx4~{G`cET&U^t~ugm5}@8)r56Q3p%w?rKB^+MaZw?-n$LYc%pZmc0BUKWB1zP)=&j0CY_&_)5*cpdx$1Ma&pplnr1p6EV3<dM2XRc7bXhwD_Cl6*LOO@!C!v$+0paWVrEnN({PRU=#8o;Qts!F*nCpiqS3n+xo_Jo#7g!*;01l4z6Qh;ws*ahT9<oK87Kk_jAu1p>Mp5i#tJs<MtJac-+<xIE*j<%9eFl@E;M|J-Ql2K!U!#11vqy*Ca=8=cF(5M^&#r2?(A*=?Gukkipf+lgW!s<XNF9c<<3gL$jGB6Xj$v6(Kk$gcssAl!;_<S>x|BCDHzeAxM}JwJHaqcytEM!mGZMcGj;3piHsNRP1AWI0dbR+S@TC}C(S;7O{A{!^NA|D0`gu9bXW&*XP6W4((if-K|(j>Hi>RhKcaK3R*+mxtO}^%Szj_aw-RhVc+HHRyGR>_Wl@nQ%+&9<t;Nu@33D9Wo~lo1N>JIf4}Zkvs~$hCZ&98$`M3=w3R0gboM-OL=7OkA*{G3F1puB!Kb+*SHcqZEzzTW~mXC=$bUMEU~T5v7)38fkVlbS6RH<e7HyE?%w<Xs#JvjDV=`6Sm%9c!=B5AfkKzM$jq0am&r#G?<3SAvq<@IUrJcTF2;CF%CQ&{^@cI6h@6yCu`+pzF#@|*B^BeN*h^(5lYV-5Zbq6Siz71i)0>NgTgarbl0{PJRaT==Ae~PLA&qbn@a!PF3J!s=K$}x1eby)#nn1P@;Jy>MHS+j4^z4|rKc>uclrWhjl9LR#x?u94A#?x`w9OvAUW1DwMh#k;(AVKpkQ-k+w*4+%j9rTT4d<{;_k>ai3py|h69vocy`LiV3V*7*f({C7j6Y*h!1@$SC5e4{HPN-AfsQw8YU>Gk8=tIfuiF*reM11^X+wZ3ZQ%9vE{tNTXeVXMZEq4nVbIu^W?3ky1;OPe|4X5ZU^r&p`P*zhpDj<ywp}M22o<CCHX%l2X>CndF^~n_Xr(T%h#o)gyk9TuC~ycDl;{+6)xlHj5vxWF1~A|C`swj}Sgd}tpPt^098GLR&hcRI+6zg}LPPUiKikA+^8c~{LZ;3tHY_qNK)0vQ(}OX~(G@@sT+9bG7(yrUkh@HRlD$PaM6$W(Os@u27!5<l=MTQq3#jmKb{nvh^n?L5C_g45c4%7;Q9fajPYP|BbmfKM5+P+6yb{SGnJk-0$SbzSjPn@g*JGHt-sKi7zl6quAvdvRHN>A3p~{`#Qae3*!4Vli0mzquY{VQBq6$)JBo6k77iG%bHi3AJF%MyzUk?OAGS-q<WE_o{aa2BXnU`6KO0k^sC$9n%>KQc`XQ&oOD*@cU3d0sc1^H!!qwaOe5R%*GVTKg(em2FaA19q<ff|li*A8p3Y)B%Tmr39p%(nX_O<_$z@Jb@bpDkB8Ti{U2*LWjjhP<841c$WvE+T#31aF7HpBF-B?c?`yhca8wO0}m24?s^rPavV6L?b2=^>_;@xg#9|>A@2v4IEVRZpw1rr4IRZq&<TKb^yp32gM_e29dcGV$?&vFFL)<UbU>L?M-WOe`Q7jXu7;pb>X6#)zYQHYH%Cey)(B!jgNi=Qt&r=&#t@*g5sAuH(Cw|<qsXHtba#Ti;ka&m0$~#v;9Nm9`c7Q%33SL`>0opbq8cwn;1_orRN>!G{|o1-@v6L>7;rxjc6AR-Q62=&g`v_STw2zT@AVJr!hf+fJ+SLkB=?29%wQQ1z(QiLXFi7gy9!s+4>~IosuAcRbP-uymCZ4KfoI$0M5t?4oTe1!|hHuBf2je?W=%9<XCKk#&?0Bjh5W)2B}$SGKFTt#<I;$a{cTi-K|;P?7laN*5chKHFd**e*}2ZjfCb1*cw0Bx(GKh>MLY8>)NO33UYMYbeFB#yl}gJ5s+Lud?N}o@Os^o@KdEOc4>EJY<_t>Y4HD%tCUycbV1d@kx)^^n5>u1({GyGJAOfj>+r+K#2bpQqN^b0z9H=6D~JW+kCt01FHJ^z;WnGzwrp!{*Bsb02<j`BuNDCMgp;LW4qE+Nb&iqrAjsYxVDsd$Fj)4tEpAAv+E6aG5W*y79I}e0R~OAT!f3uc+{v>DlQ$r?h2B(ZK0v_!d6Sp^fN6zoJB7%ivKmoTgYpHE;srkitMRk<x!|PV@moL6RQxB!OJ3`S6^<p|PodYCR<lK8p*$B1#<kB0x-U1A5C~@>&i%Cd;Ud#<6oOnd*(s+DgP?$GTtk|Y6hk|K6AMWdz!=Cm+FFWo)H+6O$nXvdYQq|VOe^wUsSmM#*tn;-;E4bpwd4aLJtRFT-{jG3vWmprbEvsu2ykpff=p2($5BbF!hDRSoum+pzVWkb`Buo=@Mi+%Mn^GwH-{)=SGP|d(khbkmqU`$7zWcIf9UHhVs(G@(bn<aEIyFAs7+kW?Be$CAs`tw%XrH2%UsN-xhw_33$qj4wG)UDb2s3L(k0soBz6|Qz0d+Taik~T4EGsUd+Y_iMyH^mrAw4rV1WYhy<~~-=>8eXvb~rl;s=eh+@Rsprs^MXkX2>kgT(otGi;{>YOjr;!t(6SPCl9G__K7tGaPN2fTsZkwXn{m3^PHNQpkj3@_=iQ`xMD<Cn?Jwwzsuf#ekALEU*kfq$g?z6f6Zvh*b5c)eDt_cEv!Va!GKx75TTsXkTG8O&a#*G$g-RCZ_>xXTV$u-@XgTfp2oqA!E#nu2S)cWi>06YM3#|?Y6Fj=As6Um(vN0SLlCOxx4nsoQkcVH(Z$D0CC7wYu`&}Foq{La;E1mkJ_bZ9SSqikL3{HCb7k9o^<vl5{%Sp93;NbjNrLwCoqqZUio1&MQ>7ckgy-QRH{10?R`_9e7>ES>BQr-(U1dWXZ9UAa@rb7v1`ig3|j8a{arJp!SXrfrnv;MM?TYFwjWYu`b6#`VWdx6X`w3;^YF2vJ~knIOX<%`l3%3*MYVa^?*66`1Zvavnf@#cv{0b`ez|aOQrx=zXox`Y3$q%keNBms7whfoJzwyWFnb36Y?B>5`$13VD!d{6VdHVD*r!eld{R?h`tZYTjnFHiTZ7rk0CCkSLL~2X*kFvyzzef0(L1_pj`;Df5g!&NLJQIrv!prZP0uXLsGAj1k^kgp=Shc67#_yEJ}?rvRMkHDF8J-$9dtpeny2f#V9n*)`C);zudWy-&L^wGFpH$2<fmg#N|F(taDe6vF?HvOU>xA%&k$MT=pFdRp&Hswt_juDQl1^q8+el+ZZ~S<@UH7#HjV^kJZreAU1;juJCZDw^V+NX*KST2e`=MVKZQjKaGfmAIBx6dk#709(%=8jP~Sdd^72|2@I^6Yo=M+k{s^7A&>rtie{xZi%ohz`iNc=p_YOC8f2T8-??2b-yaKAsE6vH{fDO__>xO=>pV8Av8(|2~B_;joGgSiSsKHn8Y~{BIVJa_Bir64-C(q3lzK;pq8fgjXv`oQH4db1s=s8lCDhcBdur+<9OMKQqtZpwC+_dT`cuOS3a80~+&x|qK3c;dptZIgC+3&|Xj1J<GkkhtNw;HF@PoCv-5I3WUf?r~>xgLJCdzeCT;s+JT4MXCPu(R4IVFm`qA$o>Xu)@Ko@Fu?70Nonwemo!oX2hC4)5KUM=>P#K*a83jijh#+-chOiI*P+aYa#g=f2wH!dYrYhrwiNd_%Ncegi{6^bWJw|uFK{lVK-0&1gK*{+<*wT88JSt;!A`_l047KeYi_bCD?-t)MSYy{7m(Wod;g`gruFfGjKLS=H@pkSb|hQtR3cIqROG$nzb`3gA?q{OF2cVQeS!Zubvsup3JyqbK$V*596LrkCXt536L92330G&k~tn0CmUZ>9HeF9LN`(}P6Df~v?cbg{wdCLM&i`Ue+7lDFq~t6KO12f5|fgx*(1CN$BSNkMpk&E4pK7Yxpo3}R0xg^@WCr<xkT+L;-^GiL3UhDM`CTR)kY_+ZK(FU#5n6SalnH)pa6hZ;OKVZ%qGfeU0#*H*pP>j*q^g09<aY2TjYB~>0<|*swH30d{;RUz||8w?wF5EUhtYVcZ}LaF#G8$$!jqz_^P<=pnz^%vBC*EDJx8k6`Boh6LGuN*^F35*N2Yxdv*4rfx^~H^)a?8aiSY8bPVuI9+;aA{PY|&;r$1|37f<XDxr1OMuZ}8n!4anUfNupZ%aH$4{K|Sw05txf<zFRa%^gp=}P9C9ybGkV;6d+xD?j&N94fZv@DJ8aaG}q_=)$s1i0aAT>8;<;ozntp?-rLRu(oIURcTCpn%9gU|*FX8g2=pYK5wPPg2SDbj2QE*;q+ONsuP-1Ll9)#GLHOQhHCa<cw8^XMRkoY}h873`E)=LhbTKG*2!}s0|$*F66mE&K)8)dflu~HDHL^*f<wFv6d})tOxA>V6TmAYBBuJgawu&qyaXsUu9>h7em@blD`%Mpn1Uu6mvOg%lQ!+#<c53&k(0AMt)iqsZ0G-y2e$|h{aAk2^eF$GS6iWPK_5-Z_JCi^&ur_2hSV~jomSk!NMNN957*g%vbag=;?)b5`b(3CK1H?g+vmD8peKU<_jOL3qF+PiB)c_7o~(HRuo5Rmhyj^*J-E56c-4M!{Xq_{jAg0ki145E`{16IrqHNDzCs7QX`7D!NtcHVssaz0dSyHcPkPiKshKY*WREuClI4jfcl9c12GKoS)tZvXYe2aKXA10vc~VTutG**#Q7T1@_?CzJJyOZ5c9HQA8SEbU1p;mM+aPs<Dwet!-05Fr%9t%McS+fWW!gAt6{a&bD1T|CqS$$%M}-&M1W2Be_QH5w9Aybq7}z$zct54<YYCwR8{sUNUQ?}u$KFI9P1mgo7T?_caAkMg@SAVW`Mk6Ra8IRVyIQnMw^?zcE`*Ei1mwQFW;;>*IHjDR;3gCtwXQTB<6wc_);cG=FS|gaqD-SP034TRp-}_^gcIkUMfmah}O9QQhwW{?osxI(PA;TNc5B9ZbrREZCh|`iWy%gINL(?s^BZ^{vGJ)3zDOPD`Jjg)Xi#yWsF|&`KLgSK~F!lT{v@xwL~`;<U-<hm^FcydN}+T)F{Ttyn_p$Xp9x(+$l|hi1fA41d3Pz0hY&K^mZtN>{88IeP{q2na{|q5O&koZ&dL<jzCD$$U^9B@(Zm>YhlS1sK=~Cfc}!-lEb$<>8$}Sv5mAJm--|ca5pB!$-)!AlT=*9buMmqm0g7i$=}Iv-S!}n^+{Fy=h8KfOJO)bn^!HNt#ENCnL0MOoeI9*(0k)b(OF{r$<(mFqQzA3RGF__Do1Lcj@x=h;;jjUb2(ab$bm%bdjfF+GAA{ALsAH`^qz@G@~95H;i|8TEM`=Yuag3-x}G_TuVoe{9vWg{2|yWL@PQ#Q<Y&2_h8MlCGQHdYvC`tsQU%X4|2%#kl;Jp;I3l68DRaITw&6Lo*WBp3l`)RU#F?PuJP(_(URZJc+rb?f=4C&7V|>~V1C8F1t2$x}i2f{ZmWEex9J*MR-t#hPFWH7KN_Vfd%ubxVrr%r-SdQM(GZ-o|jBizVs#gG_%k{K(wGMI&0z<LB0eC$$9l%+G2lKSTJE}@VW+`O(=Z2D~$GrW?w%+;x&<|j-&F+xwh`q-Kg{Tzfq{MFvJ2rxq!gE~{DI7lCgWjUrF$PMANFh>)x9S!~4$VLLUaYoeO=B2Bh7LFT`GH)x7Zoq5@~=dIbt8VqX7E^v&v}!X%BHwA-PZBJNWJIFozKu>Sa)CpDPK*bYlN6R*}IUq%eJrC%V!>>bZ(w|MA|f;F<kRKyX+yFM_PDcY|Pg$NlF41#$ALEqOhcA1F$a83W;Eiib*SRimzOg1z_EDva8+@keL)@RHRX2jLRY>O^Zz?NYqW%T(W?Qdu44vvIe6>BnqeeiVVJnfP$;sWZ?-Jp0tE|`E#wlD1as11fPTUmokB(YB0*h)b0fOsx%bB?2o_q83?YV)P;Rpjk~o4kdA(p57j;h$`6rO*vMlhA71!tpdS@;F%;DH^z!Fcgb%c@^}Jo3Bhhyk?B(Xn>x9Ce^yXI|GJC|BYl(^IA_Uj&#O6hoBaxANeCwY{wY@8H!Gt<8%G9qUs3Q|5^*J)BdwO))Fh-k*7DrI>x#1k%SNfMQ!inf{jhcL0Q<sN<!4tL7g{vEyn2<uwDN#|?QiH(~WkGRgMUcHg-3khg2zHdiB%6+|l+$dhP2)14U@*m00_ri+&@yq0hl>gXy`5M-g=&FFp}#@su`m3gFf>vH`Av{);pofH%!*QFj1u1zEtTh<Jo8SCDD!C7>0387t7zA?U24qE<yiy3sYwVsx{K9;xD<BhONPW_Ju|ce(gw#hpI`(8b!)Y;k8j=?dW<xv!gnH-YAj;<ZJLif+hkkA1zB}M0oie2Y4z=2Ok8Sl#YbGIv$-4-7kUBbYp?0#TC^cC@PJ@%?7+Y)6AQTpo7762aGn6KP0TKa@L5h=ys^@|G7{yH)tpS#id`25SH)w3ZCz2DOvLa24!dh$<}F!)1q0}Zi%EY3dyNrBb{W{hQ6+JeJ{(d8$g!w`Dycc;u(sK4B2}*P#;4DdCmlLp?kF;bB-E$JL+UEmbA<>jD|~_VixjJnL9(-Qi4aRZbJlVn^#qv$p{wr4BQ3`}g0{xcK-V+F_M)q~P@gtA+7<$fi531M6opMB_iuww#|G-IEnx6B#F#k6YQ+{Ecc=lGrZTgdKfIHI<^q(e1F2?0YsbVl5PMpIgj!w$+L!}3DfT7gcq0-d5JIg6wEy1)x5WEwtFy`w$aCUNHEMrtO8^j&V))UCq6$^#DiSnCD-H-xA=71J>2tjq71Gh~FBS@7xtcGJM7klo`pRaAEM*~`9MH6hm???cOGzgvAO^Yf{!BD7fUseE4l(3AZCZQ{1jc3Y=F`mEyS6mKg*L0xV&kK5DPr8T&`;`uA|79%W}H+6xvOxZ)mqmpjNY$_lzfntTLVd7FY@VDgU#O=!@!6y&`tx(;I?en^0u`NE?&S!uWpJhq_`_be(cpLX9QG>o#bL;5hOYhYw5DI=JzCRA%}|0MEn4OA{D5aP#)k{B&|lbmF9+290@>J2%oV2a;Dg*!s^r%maPR8uZxJCwRYQH)F3S1c?9FkXF6up4rOe#l0e!-@J1@@Rtw)Ef!cp1QV_<95^9GE=W(725AH@!5FJ|qx)+nP<$Iv48pSH;l>dX>zQF#6kb?HG5k^={1Yg8SeOT^QvQ&HIk+BHm6OkP?b!|>uMA09tz`=NI48YW`14l5+XFLqfNng;-UQ^cc@DVHx##E)G9mVgY{Ys+&3;BXn)!WHkc8vjE8d`%^pB#M_l_)w&V*e=PEx)ovCnCR%2q7yg!7jt{)rpla9wg=Ise*$EJ86QXr;B}_<g(17hWn~+MQk?X-_fFPZ2@9&6Vqz|9ZWFpXp8jZ<U^Q49wWyRTOkO8V8!aLrUyi@ux!>e%>S4=fq?3-at?AdM8IQf_q(eu`p$Jj9X3sd|J_VTWF~O%#aS>UI|jMkDlK+>o{+w5m-#JnxYZRc%nN~58aL#)$G8ORvUkbM*ib;+-7wZLPI?UqfT6@*>hFbNv(@z;bXk+CNCyc3|FNdlX{=Yf@0AatT18LFqYSa0$BBaEJ7vyxNzgsXS;hblqRqU`rT8on%i3_0xhX%*f%EEY0SPN_p;nIBUWhB|HMWRTLR($E!9d7!Q*92(I@msn$`ccW&=Zo^t7vE}2V)l>mWlU0OSX&5A`HJLh^0@-2_H8VYseir8}LKj7hRoYKO^H~)fx&VkJk>uDx(<LQ8Xhf1zu-agG0@Zj|*k-YKh$Qkq842UAl>usN=w}_#F=rkE4$|vZ#6MLr&Uk?!fe4AWKJ5$nNX-;(XA=k&$)nwQ1dq%dRXDnG&F>feHI;J~(Z03G3Bc72{1j5bAM`#?Qou7U}9|7nMa-BJO^f3`l@8?0bZ@&DWP82<Os59_^uB!^{yMkkd0iUHchMnqwEy$E<jr*(|(QBuMry41Z-eRAQ;T8Wsil6m)W6wGOYG-vIY<WUcC=74DtkGe^M&f$zRNIYqq3X;uoV7V&NDLP^Ii&P}jpiGE1Hz#$K<OF8uRHx`4aAXC#QOoR$F_ki3=DKN=gvZc@6muhierok*Y9R_{{<bGji_AU3mVVx)wN^lt3Q?9@oUUa$kEG7`viO`8WRAf}^zg>2$mS^%Kl><Q4K^3HmY%mMz(9hmjFw+{%G)0KC;m7Fd0>-y@ILD(v{!J>-UX2sncXU;5d`R^6^y$r1bh;DirWfeZ7&|eOYL8fg!nOE}dj^e)ZcK+uGM5f`x6dHq57?5AIlz7LWlU-~aSc#Q<$!>Q@OMOoFPgTZsLKRhP7LCGPP$S@Y-yMT=XvY}gJj#yog&5qEu{X~AxwpcaSqzl_W4o_WSQp*2vVeTQS8$)x@Ff;sthY4?jY@B{I00-nwGi%$#H)n6e`D-xYMdZnFL>iz|{+McNTdRbw<d*Y^`XTK(L*qD(m>TdRydneoJ#SIOBN;8&l&*6ij43@kr+LR5ex9pw^KqK`9X1$e)MPe(jYn+6F=ce60=0V@x2pZjKl*R*kk-=}c;Zxh8UXiWpyoSQ<&oK2kzS;N#^Iz}Q0SLk`B1E~~J_d^bqQlm7Q|&vqn|uJ3o)OE`#X7M?+IObLiy{n!*UkJ8|4C>RucC7T*Yl~wIvw1g6OwML$yVX~DVulz6C&H67#6vQCcSbazj3e8yx%Qvxi@iMTVD9CTcrovpqa$OY>Dg-PYMMv|~jq13ne!u2`_i#pywmll&)0-V@upw1vj_r)XeZK{i32S2&!P|Th1EVZe1jeU8swcwW;1a^x&+pP_WZ~d5?}I`Dr_i7J(-YuqF#X%3R`UkO2j~CXLklNzqAUpyUe?f0?&i>Sm`mQgIzAoX_iH?$|4(LsFD#i+?BBPc@YKM@J&`89j~|+P>MZL_KryCPehbQ&WL60&EEC2E6NVbDK@|y(rvy0w0uKkX>;e536-Zu^{dbI4B&Zyh--S@e0Xw1yiNi;)QEq256HVY$X6PBGF<k$UrCkn%spPh3uaVPQKBXYUy9!er#Q_rk{c^pEMi$AjP~>BgW`9gc+RfK)Gr@El8kP9+feWm71&`RUF|EeC10qwbia@H71W?TBXED)%%C4Fic{%g_v=a+QY^A;~*_TH75mNqCdfRn3PsJ|wbcUM+%Q;V2`Wg0bX+)QXOvA^Zpaq#qHon7Lp!YoTq+?p=l7})@JeyH@%#o!RPzxeDUEQ`!uUFEmf|B+;#)fQxal>K=i|A_*#|{d5oX7Y^w&3?9RWAc}5(UH_Dya=)=h!NFPe%7yHUnC8L1mdM=*bg?&HSE%OU0RLdx-LB48<OGLBfLMuh{bwTC06NM0hy;gZ;(cG7TK|(BxXj%Hb<iwF3SUMqWo}-iiPm@*1L!v4mfi0^1Q>Nf3sGhEe&~mO{*(wUm!vT(?_sYltPSI(Af(oK8A(0dzFADgdx1+w0q7D8IdDyRBrPZUf&?vYClzds1B65XL-oANf@}Lb@mBs}RJ0`)d0>Gv;dcnR$+yKKLo!Kogp)5CPkU*U|ti<aM$>fNA11<MjMn-9UCD%+Yzp`|Rv+rBg8>g&g~QfmEJPCMn0?+hG)k8`AEU%ifTIzk1Pc8=(Wc-kPXAAl$e9ummcYUE&P*Q}#8~s$YcFw<+0Df#@{g`5nuZNO+?4`|KYEpCRQXRSWY097?%Q>Lv|LS0_=T<86Y#hou6E%gd8za%OiHre>1ebEcx;I-a5hJRv>9P}H`PbH=k<GIjkIFeFliMBQ}J{S#=J$|ROlCP(YXx)8{btBpxI8#c}eGXA-V2U-{4PjI}ktC${A74aXBB_ayVI8Ks(dWOmYFW|q~niWF%RegcM&xjeA@+CqTz)~)*0df`BRxt|!`4l%MOan(kNot5__*yTijzBhkxv+(xl^hj`;_f6=tq8ys01w|qMe!YLNuWI!GS9EGX&2h&5qbE^2tiG7q2#!8iraEduBdO!zhf!=2ohU4xQDK;^F{X}H$DioEZRQ=utU6;+Y5SX@T>_j?G<hhy=RpxWELpoyDFeFRn@+m?GXpKJ~zmIM<RDHq?HJES2yTMM1(4tV*erJF+2Lk%>C{zs(SCp+4K$nP)ahJ10$T*nlZx3l}$mqj}LZg9o7gB-EEiv@JEie)*`w_oyYut@%O8B;*qI;7NQQz_>z_)z1QBFcXW&@0Sl4+`9>?iLU7l`mOM8+Gqc9$G_TE-MVT#K>IXeEG%lE04Tfi2*TT)=))%(-!c629oYhlh2o@Yd160Y7_gg>v2oKrHv>`YEu&vBlWW68JBp#loL6T>KRLw6v&ze#q4XJ+YPx>(4dK0anriY$=T7%7}0ak9!3)eUT)w1WQH<V~{Kl}n4JC=|q0C-wMok9*iHONDmx%L=}(m@&vsgv(dTs4mbibl$Q32%!*$5BF*eg~!B!~H>@R-3JPq=q246%PYf3WK`?x#|$@9mOF;&HgN;Lx=EyA<z&^mujxF3RS>vXtlMM_H3#n@dKFnE#c3`i~1Tm+Oxv1U2qIQtI9`83ht{B@UmPRm$aVo*7mec9<ZQfGma|#jJ<C}j2_*jy4)Cn(nuh5Y||<V=IKn;!j~!`iwY`~$L&dl<|wgQk8yv*WIl|Cto6pkH`)>uSs-ME&bOZ)w(9yy638&@<W$E@s@&`{;TT%UD6jCvm}sfDXozw>dxVxCf)l;2jbhfOI$>G|S_D-~@uXt?3LQeL0<qIf51Q<pIL~fY<5jO<_M#0~zpw}|&_N}UOgRO(S*1H0xts-O8ozDy)))L*j8;38SPqXm1f;vIu2v&;7|p6K2;!08v0?SY2#ZrTd1AvHtJE1}kN{rKUEtMe#j;Ngpt_OV%}!FvB_S-6ae;phEw=yRfm9rPLMo1Y-%k7!|5~WnNa&4(Hfkhj*@UPsk*aFbH89YWSu!2OT#Q=Vt!!E<C?lIjNJv`wa|8gTvuBKZAN{UPrG0-XQmv|CqnFR&w^kN)fE<=V0a}c#_jZ|)<UO*22{o|X$nJ{ztLU%V1k(mUC;xxsw8vA_6I^!6NVnl<-b8({t|OxqHGOj(MQc-a)3(Tj&iVXfeMZm7XG+$?H<eQjMzW-z3N1JpvlAc4ypD%Usu{`eynr)j8k#O6)MGRBRf!zPsj<@=P=Kp`tVPta*JA1?XLnJ}z+MWsSms`yuhgOdVpW2lE&NgY0U9$>(<i05%gdT5@lUd~V^hvI!)3d{sSMC;Q2oHmA5KAGAq?X|rF7AGV^I>U47$X?&F=m*@X@esY^MbY@OqFF)x%+l8IN@>S?ALR$BIW95a=-DnsMYQt#y1bw{0y@!nQ3JH4wwvssvw6tFf!nYZ7EoHKP$o!4l55Q1PsABW^zA7iEFI)vE`DAj698!^TXN@nfdn;xZ%U9v+INj&+7i(;y+LVwIib3jFPtxPHA>KYem7v_$C?nkOOZm`CZ49^&2&OSr)MK#V(Eqe2pf0j74E9}NJ2*u1U23k2Dm#6zKip^RucFNidLu9n^n1SQ6Z2dUYUzeo{NPUqyXeHNg(rE(*6L-;rh+V~wIRH&&T?ZK=;PB}Q^SaLbFGJt9WJLTQn?iGbu2AOy+SU-*jUE*b!v%lPr6Tm%tR$~VeA2(Gw!SVw+tlgMCx4G_4Le~4U=2hCETm+E%*^g)OpO9ovzW`l01J5j=!}?KsU%7`IM`=a-<PW*2m<SF$`1r9lU`%=Z5r8W9S-DrL*ac)|#wSJe^G%gk1q}Q9X|pGau$`2FvX9nC!Aos)fa_@_nSRR6uBn5`&Hna;mN&`)4EX{&4RCJiX?gxgP))r#^lP#R8lwtajODDju#Uv<%cT9MoLFF(DNsT*?XrC*VUHbPXQB1MO3E21Hq=+LF`vS>yra=OlB7Ba+tKpMvtUDzn|BO?F70WddX|roz9$bOoa<kqj?mddzBk$Sl2o<bHXA*vM-do0>(cnxY)kK{qavsTHA5C$m|z~`IO$pN0n|<c72wnuj{vr#dxW5uvcM^~x}V))?wX*Nl7R(1Z!Hf~<mL@R-YE32KsJMxraHB0WQ&UbXBHzxJ(?QMqPXdZ;aw22ft5A!Su$?tSPBOfYOD<y0V3j;Y6w;0$iTx}*~<RgeM`U89w;}P%_xbElRu6<CV-AJ!G#RRT0<yF-4f>NnD&lENU4Ri%_g=uW;##hA+?~p(g(`4f)Zka%jKFKG;t3r9LZ*+?hO$Jjr;dW$Fmy;BcC+~LMILRgMSVnM~CO0(^~*f5RWSSzU+VUdOTkLad&+QoEbS=F4g)Y_ngBn9?DlX%mGPxB=tN^AObd$Nk&+oAwDxAY4!L%MRp*KI=o^6{p%5|))bvNAxfZOzb!YpH`28++h!+z%!9^zC6@%8|NQI&r7FaM;|1^{cr=nyEiS1pof|GOA)?N*EusS`h1Y^N5>*kG0Fv{X7oCiJ`ZHP2->RpE@tBg&<u#1F?M&R;86$@^FCRp=0i&G-)bUv!?F_i2$5P$m>JN<I^1{ebsaYdhikRFZG;1tx7NyZL_Xt_2k3w!Godpsb&S{=hwGp+sk$U5UI|D2k2cmc9%#^zE5H5y!JN#UXm=az<a2?EDI~zzpfZD8Npc3w{Ak8Y@z<T26oA*QuFd}M_IHB)ab9dUfgp2yaDP8R{k5mRMpY)Sjyd1o1_+d)7ctAILMwi{UocrreugIfD#p6xVzP-iAtUc=k$c8qBM{iS?n>YE^!`nXncIDP*r;h<LCmIDzr$F>5M$WW1TW!uxPEGD-r4!<>x^8ziFo5!H;Q1J7m(b6LaW?t}w_Y7+?qRCn@joI+b?J$d<=bFmOsB%+PIC%Ai``F;`yH7h$;!v_o=D{yEwd;3lTfhuInxI|>3R*~Cmq@DkaCq?Grxsp%Vx;pcQ4hlvYkUb@9%y?*Tj}34I9<zHFX(3(JQ;Gge|5@vQJB!h~%_+fq@&&&;ZK+XPZ5YOBED3E>m+O^DP!|jQ(ynFxdn{m(D_Cd#UQlcQ;Xi^779TugTHXEk@M@*vH{bT{dE{tpep>FIqO-h_1p}-i?$<#|ECpn(o+1sl~75PEgP0Bvf4hmUx4>&KH$Fz&(dxOFL)=BDvcOUgm}O3`%R(*QYnOynTQyEAjl%=Nl*Hxl#bX`4b4H5Rja7WB&{IMAR|}*b~#7D;w^>^yW9{;UJ(8nqgzr$?<$qQm&e8Ont(E?shS+YWlh=SUj_^#Gpaa?DV<*om*q$%TVq9#nrhQU|&MLe-k!rU7P|1y9_)Z&z_REudPcP=_ar)Uzce<oX>0l0V+mV)J10&8{-7A82-ZJ+vih;1S$s2uD&V`-W6H6dpK#nm-u}E%XhsbY0pZ8Av%7brTG8iMw4<L7D0`uD>yI(#?lV@y9N7h_dqR7_xb7NiZH3f?j!G4ZZPTDs9`(mYHs@hr^!VF+<P?34)n=S94FtH_8P^(fZ<qA&^h8ijwiBhVmWp(uj3%WW4pLj?)>LD7#S_j73Ay$5B+5B*oC|t&^o}?5pol)evX;GUe&QC68(<(bc3)==we)v_8yDA2pcL61}~ZAufS@-k*Dv)og2(flgRsh8lq43?7F{4b>k!_HQAY&=$JZcL&(V4cDlPRz2|Fws_%C?RRBOXw?1!)$!$J*;tky~3++&HaeNm*daB`{bOyQt#-E>%K{ZvGfTS&Q@U>FyspX{~R1>ojGaAi;DkDzOGbC{ny7?_7pQW{aK<Fr+CrsAB9{Dnhi7*AdOJrYPH*zes$?UyzDjX&JO9vugHN>k+yUG&%1j?7Rwn5eC11H)%wQ1HeAfa4W5A!{IpeBmHjTNHT0?YOvn9YIlwfCaN3q3={kD^3!kyaA7>CTkyNMBrO0AO*WIxVbND=U|)nXv?4)ZS-`^u@EhBl}D<@kL*vW9b<Yu&{#&jh{NFhL|MgjA4*RJnd-l2y8S%o2$~f!4}+qbUEpsRA<@DKgf0XpbW?`AujGi;56VTiiz{o_c~9N8SAOd8-7s5s8A`m9he0RbzrctvKcJ1Hds)JO)77z1DXwr%ZR<5@N^_Fo>0xAzyYJ{g36kqWWSI33{6d=$y-CHU+ETH=`Z;fpP!DXi0N~rZ55q#-oBF&0vdz@0_AU7YGx4o%<md+^W~)Obz{^b@WMB}Ilx9Gu3!MdIoi<A9XIfxgxoKgO`AmGCN;s=Nvf@Wpkux^1o{dpT<C|YA7JYj6iVmc$k5!<j3OcF7-3lEc`8LsUgJ?Wn?Kl4B{u#wpx-UlK0Fn3*{6m<bHcBTU^GXC8%tKC(Pq#8LQvkkX<@^E7R@rJ{p5}AKM~tl_K<S?A-mM8tuts+q#YNx#T3X-x6x|^6x;UXede8y$mRbH`7_Ja#ol96zN_(7-I&`BmuZO#*xCos7gfyxE%+9$bw&!k|9wG~ev<sa!vFwBrb8}!*xI*^)q%C01Opbo)>WXXGZROljJAo{KjTtDv4j~FHa|ik;HFC-=&Vi$$S^j5=V=Dh@01IG@L~lMIa6K!iUglt6bKejWmbKVo)&FSRR-4T&WpI$Ed!<ef0O#<gmg0l3;;W0fYVM?jv@B+kH|qKi?6rf4!_M{h`v$+5ki1kQ{h668VNcUDJz$$<g<C?sB0^TBDLBSsu8FxfDR}K++p7^-b%X@Cx!dTIEXtB87g1szl`kKv{cHnAT#5*7)ZR=+vlpA0BAly#Cz_x$g2e%@nU`aP+;Q6baettqJf|I@#g(~<Kvn&;8(m?!0X*hNBlN5#rV0SJg-~1&zCvyKsm!jIK@Q%QRt(ECvJTE^yUwS+Xs`WBoppSDUyHSPJPg6k_{-&K&;GHL3+S9UV)!Nce6ROi7|ge@6wE06r#zMIeO77XH)Nh>-a)txgk|r@*!sZi^i9g_5?gPe$QD&D>BTk(uzx6vM3<xe$RCXu7@b>ZcfSsGI?NdskH@aPkCPe&b>|DDYT&D>n$802S|hwXqzx&H$Y!}#RizgfyPX3O-u3vxh)Q@07K%%P9-~6!Wph?Xs;yun_+MK>%c>3YY1V`fTT%1u5%qIfNXnkQn1Itk5)j0pPJU8!;|xhU;1=p+2JT|O<7|jtyTl&v8n)})d<;fsNA6oc*Wj1k-JVkF-oy^Q}~vnZM3xfWe2$j_hQ}NOhBcj_#StTmwC{Sd+E-w1L}&{A%SpckezeYD>bGgIpV>LSqqP-G{TMv$PekbDIj4=Ip-t)DhtNXVAlK#>?J00Y2$L`on_%0-vy9#`FO`j(r>4Yd5E{Btgsw|;>w#WDE7c|BGW2xSiFOf4cof68UpTmF?`*257${R<N2}0n6#1qDDFxvjRQ;qAU%-v@L|ld5gX&5+(?FA(+pw}F)E2d{-TyFnfOi@I_D38`v|Dj^bAxk-bMQSdXZxgZ(&9hEba{je6#u}kFWSoGQ~SbgLLEqdY`ZlIUx=|2iPbZTfCqN<zSRI#wN(+iXEDGcsv<J4z5okQt~8}x6}BNLp`=!?}<FcP^GA#-cx7o;F{h_Jb{=c6Ig}Aro2`;7cTeOFi7G473=r$$>pAATg1kVQr540xj0kVi0f9vG9r7Su@V!@_~2Y-n#R*DLByuFr#maVb3(>OWp-gXcqLFtS|#Z!>(bAp!@D=ixWgki;c|zw)|f%jV4l>;$kDAF^l~WPCL8*`r@v4{8ZeTSAkqwvz%7x^P1M9rRF!oCR-|3`S?bH=`5BS+iE|nz(&Zwt79;g&BOwxd&`voAcJMd}Cm|fEpX1GxA$&wqgpB8-4i$@?6d_ne8r9uEuIBI7Hb<B318J$jP1x}DHEv%pV;9!w<jSaOcQl++d+4WJt!#nI=cc#B#mg%|zW;Ps2FECob75ImHhXEd!0);dJ~i(Jb-NeZiDxV=HOxX+^}&_P^J}~zP+r$@qjW9ZOQkNU9{!<WKgRMNgGEa?6j`S2gVayuhtK~y8fbST>fbZfmpvm~)m&ke67S674r(F@8jEDO?~*Khu&@EW)&J*kd1ylWpg4-R4`3|<r8VZqsP;2sL2;R6v&4i+5`_lfzb*WZ6~y9ks{{lR(#Dwo(jCqDaG3y$3_Di}2Tkm?%lSh8Bb0UN>J%1gs8X&*Ddz4!zRq);fTx7&m6s$f&;%@n>%M>BF-7jRIxz#=+~`Ku+MZqxd`SA3uBrQ=2}p=TQ~u^fi#VuFN;Xb`q|Im902<09KX)`*yv0F=3ESLKL4dtd9!#~w!hTMM)*wyJu<=FmUywVVc!b0z^OS)Naihj?ApUtTGF2bzI@r4b2b?AxCCj0d5t`x=O|meJojrE|4Fa52ABg)&b@<ci|NBeKr78rA28_v!YCF<JzRRD7LTxz_gGqT|g&d^TsDRkEBl0$zN{G*q+`J1U8!V+s6)Nz~gc>5|VQUTiXRpVl_vil5&?{9YK`InkV@+8Pa7T89s`_54wjYqhBEnX1jB*3W(vRU@WuOE~<lv1b9^}c_|4;<_a#JGE%m1s`1Q0g2(t~N)4c0TDK7T$HQJ>~@W)FK?IU2008)VdY1q3%{@U+3r$Uf0qW(eY<(z8G!$ein?kj!ER(izg=g}A)A;h4K$^8e{n`_*i!P0*^Bv0CiC%n|SJ;vW}TpV%M=4X|u0Q=pk9BZLy-n_TV4R8K-e8e^8RENmlvJ;i^83T+L3@{1XDB=2@{2jLw($Q%5tsvZvuY_(`!<u+aqZ;#^_C(9jLii9HA5Z=%h<OqbQJ$;g6Eloq9xyd!=Xi88Jv*nmm%J<k8`FYbHfxczc*@L2DsHJsnc1r5Zn^Q-e%)mt@Hvfq3+gtZ@TAQ)i<37S^nQoP^CEq&0k<HALT&FxN;+}IY<|opeI6)g8*wV(n9<094gG4>wVSxmub`C6}f^4(+ERzK1OL6q<Jpt^w<Ok7A&YUIZ=7pw-b&YTw(q%9BIJ~Li-6_%z62K>$?igYrI4r*WFAKU|YtFJw?4>odQvm=96XMnvd7z-e@A$CB5w-griH7_uHNeU`OBO`4*(u6o8%=})X-@KqogqUHENhM8Adh_fV4l9#lR~07j7(l%FUK3gy?=uI)n*fDI_z?Vs@y((RV%ASBnyXH5XO%W=jfRv@O^*g@o_4RdY7Zzb2+!DM}~S~c%290IgoNFNI0XtXAZ&!<WoMrdsn(r8B)(#^GP6HsoVAAjuA}H*%`OtGNm3eLT|pr;BP2}^MYEO2j;2r;e)>~+Xq(<)~$YnJmWUwz)$-m!-%Au%lC>EO5|S%fX|pJP13&lE2*o<?pU58JncseP&XtO7N{~mhAM*RhS+!p#<2bTFTD&&*(K`^+mrAuyrk-yo(TQ&$_ynK9FzN+#)BN>s-qB)lu@_c%X%jzK7=w?SA~v%OF#)&7i-|P9gp6I58Md$^)ODNa;HUG?(Y}oz+!r*ILokt=}u5fbf4)7Qe$?&Kqm?bj|{&YSBEp%@fzYVFj)yDDuCRJH@5h*f$&#Y)U8GCh1OxWmLD?OnZEQ5)s`1>7Ey#(!F1L(4G5bn%n4NnB+TM>c#CemUW##q>55KDhpj5=kein^`vR-WWUx9UfyGk`%yk50HP;nC&r?amkFzKaE<9J->%5gY?%1>oFam`nsTvlJtZ{q39>e&t>92m|w#XmL5{0aB2KH9Iv>$EW^idjg9V>l|2tM-;bW@2e`5m26%VSX76?7b56nCVwO&w_;x-D(C>OTgmWkM+(KU3^z^tSN#Sm5t`IN^uVX!e*W`CoMACN4?us4=5bM6RpGRhSWVAx&g!z(O200`IFsp`WGmCX@+5ut8qM&j}r{Zi#C|Bx)rKz*LKulp&@aVPX&}9KrG_4~*I$G0~4BsIknRI4`XOk$eJ!B;2S9s()m7RkS=*ev?5oXAJmkrFwE$m3DuLXo04VAEs7=Ey$;Md%okFf>H5Vb33h@eg>CZ5(y_1yyl`J{SkP2@L#RC&$k)$W~7mYMj`-zHRx2e(Q7|+&M_wH0k<Z`Y8oZ`Gk81mRoFv23MmVc@niDAH))xCWdYu@sgmzt&I2xO0h*$_c9K2bp=hGUaPt{SQ&f?+E0%FdY|(CT=yHcFQu6CnQuoYYzz#u>XA|0T%nhx72QX;78K)9nUPIWMlafLeVj%Vvt0}J={^Si~K$S+Z$d;AbTV-}vq9y;W#>t&K__L1XM9<Xg70q744Z!{qchok4v_vG1&0e=Y1%7{x1L{bgn|itWyU=7FE>>QCLjWZzYz6YJQ5&dGB>hY1#a;U&t0t@_Tbz{<eDKY2k(RPNs&!H1ZOZ%4>gEPItm=tXz*Q4{Y>_FQ<)om8GnW3H<j3OMjv{a?9q}!t{(4lF?BH*P4P`yN=q=mh{XRl`+<RKrav(5#0)*Hs5S0{*^)lIi6Y~8kC8PZzGogH)Lj*&SnhA-?n{5i<YxmMYeD~J#qPtxc;14LqO?Q@%DUksZK%v%gXWUf(Hw|1j%bxFN%>oFrb^M1#pvz&2a$QvZh;uMPAkUCuzjzS-A{i7PPP6$daIwZ9sz@2ot>Hfd7NXywkhga1DlmmAaU@u2wEfFd!i&Cec&-Th>Kz2867W+8fT?AGywmWUKdrALX{a%;ik?ba2<f|?JJzrEG-%<L-$&<otFciGd({S*sFF3^Hx|{zvsMANk3m6B9~aN0V{A_if9<N=iGQFh<eD6aJ&x-klTDL?=`O}U`|l@P<Ydp^BAKUoBYh>_<v^0pVp2CA$hVBq5{$p#kf*Mkjhh=tj_bf7vA|D1ZWUqrDoy;o;SNnwc^GxPIfYlUf?kT%9e}7Uz`(oS@5K*${1IRt>?LphPdzRfjd6)hy!~(ouPwKP8CPbIme!>`7kUv#MlbZrmp99Fj28p1?TLr}2y!yMl%QnW)^Mw!SH<WwOLbP*u^6DUf}V=TrTJf{&s+y0Xl<Cz5;Q0lBQ<FHMWNQU2a)iYPDvG8%hQ{|4U-}kCk@>7vX)0P(c4VTmTue77LJA1-?$zLO;4}6v520K^{TT&Ykt$Lay>7`2)*B%uKzKJms8@rt^mm<v+(h0=n%K`9gL@Q9<EWrkB${t1o&145`K?1u+5TZr&?HJNvR9>?CO!zaVAwSRV{R<!Tg}Iw8qCwL3LQRCQkrZphq2e_G5BRZlj7!x+D`d<MTY<#o)RCrDLnqzeg1C_J&*VUgKcQ?`3Nv_s!ydcdqx?g6A8Kj@=po=p3mWBu@e)CtyU)T#+L{KoGa*o0S1aM1d2}hGa0H^)f}syQV6eO8vZ3%!z(6nV4SM`5#;3F-DYNjxv_~6D+QF?E5(xNu9eDLZOS<mV-4gT!AiMu02lqJyLX8^+LA_q2AuZ(Al<8BLPY*^<v{(l+P{+rgDlT;3Vcf-}61MhLh({<3-wFXPkgg5;xy;-tHN~1qLVCBqIFzkh_JWuGYu{;uQhi?b?=`n-|JSb)8~Gn+D+on-DX7ZXv?Ud<K}%J51~s`=S<#|1+MKKyQ92-e6n1NfbCO<vmp_BaVZ~NKk+v<_n1mj{w4!vEZUSGhouTB~S%>JMni&2Nr14@MVIC9!SXjqv}|usPPOCvf-C%4rc8D<4PS<jk@O68iWH>zjqV_!h48Kah#$6xGC$Q;gUNv4iDqRVl5;@D+?O^!oc2<p^N9qDt6aTm_&Iy$YeU{4kub#Mh{sC8SOgbMqu5roVe2+hR6TcEe<SMdaU>>RFGX7I$)p)YlW+?@W00yh491?q_30=9J-G9_NWVS-MQ?F+rMbw-@ba(<lR`*T_tRnsnx4-v~j?~25#A+euJJzBJy{zXIf_;`TE6p+A8Sx(z=_y1)a-;TT=HObfFToD%~BUtDnSKVQG5dy|hN~4f$cmwJ`6f_dO{b7^I=MwE@G^LfA=DBQ>9->gddow15Agxa**=(p!@l{3*Qb3fhwAcB#=g_tVGNCFo&0GV>XN?du4Ej66_e&XC`>*I2^KZhx8KhjUKdpP)n*UWb86-Mz{T-`WhU!<zOHavr#4EDl<rmJa)r8&nDly}#nQMwcyGe<P-vD>O~7zV1S;yzl4rUY)!qiZah&W;t7z{9n`HN5r0lk=vdkkbsVuRvMPN_yk$9TQ0AB?4#n5tUkKgypJoD(iF!QgGW3=iwyGsG8RK9`$V>zO#X=R7(X^~q`R>tn4QsUiAu5wdXZjlBmSAO`0cdaK3_P?RBU1_EvMcy78RRdmriIk$1pXcWCE34!IU)}XHWgXy>{y?#t8tk!xN{9G>AMro-}=dhr)po-dKojt?3tYQ*PRyn4hG+lPk+{1nIsnWSUWJ=Tn)w8$K>)JcUVWu4=Z7rqqYd+z2B`R|*shNjc49j#H1b6Ut8;9vc1^(^6JRH}d5CM@XLw*B_xgAGo{zj48nwb?k`Wn@UmmghIeb8kQIWbv(U+5)$D890yiy3+a7F`t?uPn#t~;>2OqBig>UevXmXwxJsBc=s^#4BPBv`c6vQ6A$vapNb}$l=YGt#!_&I+&)J{3q{}4@Z=$5cz<LPpMMLGDZ1#CD2`$=&$}w~x6~KX<jOJB2gcfi<jBx=}KrqGxxyI5vH4MN+*SulI@CF$w_GMqG3G)(|<?^9F*O=8kFQMNVCgRv{$HG7KmobeSowsNzsX4v&yZ0v7;EEzqKs#%+e*70q<#qd%M}MUG-sK>m!}19*;mU5wwq~OH+cC5gD|dEMTyY3LuJGExDn@+MatI|RGt#wa55mQm2BzL0Ski6U&I#t<ry`wVy!rG-#-$b5!0B8P<N4#2XdA<m#RaJ_kYHBLx|E2oMcn8;iG?)5qlVt5J6^j~S7goR)@>^>Qw_w$3kMSY3k{Fvh^!~R<WEY*%jYW~PkKGbHgrh_JLOU*e|X-^5%3O*ii28(c9tv&iMC2<blRbyEcDnR75CL?UjPO6wZ5&~4tom{Y6R8^q#C(K#`*OiEp|C3#(QZ6s(%drko51o(Hq6(C?+2oe<;*zO0vxz*~9|1jIFi>T(S~-jc~u(G_q-Hxel+^^Pa^{yMl{W*QH31OQLX?MOb?U<Lh8jzMjD5KcDu9R`8X6OZtRi4NZ6*oTZy&HIBB_Z?TpH3W9lpGxUI8<_+?q?Y@sxC+r$+Y&T0#Ow})@&cuVfJ1d2Sv>H&v??7V7y-Yk2{0tT6>;Gd^a8Pz9rZ`}YGz#egfjBnu7v}@W4RdW5Wp$x?bl=DTg^OrRz9CAQ$FZj3G$CC$d91qzI7P}a@FpkP9)^+3qt}Z+ZlcG`IC?Fcpd|)Q3<$s1p|84i<Igb5Z^;+9$MB^vsDXz_{V+7l&p}{A&v;54#LUZ<F3Yh-4>4f8Oa6~YENO+1mt=1*Y@?tP{B6KKJMp%zj|T`ojC(Z5>RxQsQg16%(UlKRF2ZXx#Qc`h!dtH)SiMD?b`!K38ioe&U@~TwFY0zSf*5u0i>bDu3T9NzK4-ur`ng<^u5%t=R%E0~-%VUeVGA1~^@!2em^S_uR#sHDRszSHGGP6=sp+ZeC17lH{odO?|NplBU8XR%E!!93j^j@CylDZNLS^HlLI2=z<Soypu0td+1n4zdD2w_T{@8K>cqPzf9p`wPA<>k2)L;<fpe+l%H;j6GGVigl4a*jY&@$rJc%W>$@g)lN(@pv2P?HL50WDg#)AI}0$Ke_<L<w2BPv_X%(X{{Qc3=t}{S&7t*58)WCKH<)WHs4TsRp&JDjIC%?5Rt>V{*KO0wX=@?^2obw2A`@!8TPY<}T|V^}2TjnFT$x|J)39+M`C_J33*>$o`gd;aFRN;9(HAO;jx8g_Eu8lU`K#XQ54}BwFgkiSC_@MUh=4vH`Hc3BAzOVqFB?FJ7$}|Fu41cRB|hbZNkB{`M)Esj~(MGq=?PxlD_KS{fG7E12TxU(d2!lT-0&oewRbx-f}5WxE0$8|>#Sj&TCsh@pcF`pFtI>OqN=$c~TcDbUJUmnU|FI*Bq5AV`;K6NFrFnR|y`gk7#T5^-H&(yrcerrFTXnvc}47a1elcE)>k$16{63SW5cbT81XjSw)CXri}q`dQ>vtbJ0LL618Fz68tr67s+%^z#x_j8$Q7R27BP;TUT)CTpKXg9Fc)&|?@*(otxaW7?p=%#E|Zuu#g26(Jaa+Nh!+_@k0|oXsgn&9A@=oe3ljrcZ<TjRjo?`o8H2Ha!6ZX7>mwLm8$aITu5fP>@$Ua?o>HU_+uDBE__tv<oQ8RSDl*HX>NqbT=nq1SGJa8$~HxSdsmB9ncg^L-OB5#2Un?W?~k2dG<EAo*NTAxDQ=abSpep-RpuVGxs`iYjX${UlQjo2Rg<c`!;u)6)DIVenPiwY@1x3XOwHo@yYv?SG0TVM9eLG7L4ev#IG8^<9AI~7>c`Vbm$J()kw(4&RsB|rs;DOV=pr;RMdx5G_ONH5<m3GI*R1Fu4TVDC(fQ=TF89M6*N@NhObIHDg)@Twl1=r5my_jEgH1xL!(+~IWWjk9T%UOn8W}Sd|=D#;(op2HjZQ0eVre{+X%SIidh7EoV2svte+XP8nncrdrkyoTxydPC(*&J;a8AHn@Exz86Zy@8juRrYb|wPdJZBzSeJ{-5ND|&d_+f)gdYznbMyJVDGA}7v=!^rhe2D0usSy`S+%M{F7EB^IcnZF8?cp#9JjnhtM#=5`uWtN>HpY2t<T5^hfnjhiA+PYRCq%Wu}GeTCh69q9B;?}?oXu`xkB`h*=s=V>G2EXXKy>s|2{T4Ft31YjUMCnSrH=#4p}uVAgGu;-1mgfv}1OjRf~=#yYZF8POx<vpUUG07m#&{U=A|6gyQKt4|{yjD#dZH!6JgOR+e@r{I=+wWMt;ebRFOl+$&UfIM5{n@f5uQe6#o~%{i>5n4_l-03Dy~Y!c(aA6NGZc^>4~tPQ}gVC{9`(NwOR?+4UylE=Eee^5$}msesSu)}6d7LVSbI{MnykUAa#(65L{b-m2_koO|`hKO$P1w7oeP_zp74^zyBh;vyNH0ygbun_<f08YFThDweGd8Hpa6&oW+`t7C6iU^{J0GlqVf<Rcd>Io)DkSJoIaNNYZDGu8N1V}ZbPJwLB%)`cXe*$rh+|54j@o{P96mB#GeB3j8ag#1aoCrBCr0~b!aw+RvJ&J(*!Q+e=QJ<N1aVru@LicW4ji9xa(LQxx68%$@MHBQ;6aA*IJs~@E%TIY_q9Q-&VP0cN(r#icdtHLi%sXDF2>j^Pp-rKsI=o8`55+XG0p<H3<%Gtufb$Y-x%7rVya&nR&1&+3PLOpRKLLMyw;OGZcbEm!mit#f`7URo{soZdjh?r+a5_6yfTkmp`dJWF01X)@m4n0Lw@si$<t#w}L>AIFFMWm(sE#{_5Gjms%P!G3I0S<5L5a^N1l&UZ!;@iapbBmBQM#`Wb@s?G!>J@jIn!XH0>o|s(b(K)Ge9li-1OcpXYXZA`a_xnOhX2TzkTY8N5>!%H$j@~c8ocNtd>j05=hnzUu`#x*b^aycHa*YFNUvp(seqKkmCTxIEe=1s?TrWVFhUG<@5A7Hn7QrGZbSNo`tZMn6{txaaebQ1@>v*&@JH6SfKEW4ZTp%V_vTjCmUH>16?Tsld{EI#aafD7~&-SqW4%ZVeNb8DefPFF$Xp$J~Z2Rl|Ou=ciwV%DRpBjED=-}h1}nm>bg5}IK-9MGDXZU(STWQ;qVOZ_<2febjIPZWLEm5+qDAXo_v~YD;wGgp<LI@LPacI%>0)svJ$*a+-SXB>`+>Ifbg+M!N`U#KObs4w1QlAbXAsx+14<zOpbbUKGTHltl#zfx>feR&2Bli^-PZq?HSW}6z?N=*j4e6=;oh$z%Xz=4g49DWvMyU`A;_~@j_N-DM1X&9H)Alm4*;erxG87XHpOxs(ukl;Xgql{S#=tP0VYcu%e~RSRiV$DeFgF$gV{@7n(*M!X?J5sn72<S(V%9l5oxW?|2~7{{Yi3s-L;45CmPw%xmE{jVscm%o!uWr)tm;cYSWFI`%I8OAMt8E@+o~+bKq8m}<@QFkt_jItMN3oge{EQ<1`51BMp`hXk@q7^rta#DGC^|7koL_qO6`h!Y$f-)f8`n$kaYMgGP%e?lkFwm|~wTAH1hrgY#<9jxCfioh(ngSDoERWGn`b_@SAkM(8+U_<xhdE_hDWJs3?mbvDu7&xrQlv`qgetB9Zok**nXivFrRMcIAJ@a(q4f8x-Qs0q^nof#>m&?P^);d=M&4%fVGPDGW6|>S@N^d?>Sxxt>C1qaAJ8&ykKy!f~e`n6o9B=AZ2sRBHq{a|zPUYuQL%*jE-pb~4yKdRWS_3KnVicLlCU?QVvTwpnqBB?n%S`67TTn!Tc9Az)L;dC$Q<;&7M2ldxZCQoP-US%)raBP@d+$`5=jM_EIDqDts#~!Eb<5aN%+wLqyoi@u2@_;pf3F{DZ+}FRez(&L7l?lILMx2AmPUc<$XDwWQ=xb3ntJeQ3t%cPgu2}{ShzgEg5N1w<b@@$lb@5Va|Fm#+2vL|qskFVml^Vy4O@QNmjD7$X31IC2UTfTQG2oW6B~K@-bF{ELlwL;DUoM@6QBkEDaGDLH1H76c=h{&k??SI6@T54#`{7Fu)o6d>%p$6bsJW2Q|C{_jW>_m%l$edNfj_J6g*wOCa>IkIS9D#F*h)`G$eE?GGlkqecYp`q}zaXG&$!Po@ACMn&HyMHrJMlY;h_yDR<a{`h|6#Ocu8Qw(?Zlc$ra@RvEo*^AuJqbE8$Bp!&|9_Ida>E}Si5mgTK5Wvk>}a|}^c%=S9tmCxI5irj+zArr&k&62mNDRdA9#q!3k+(Zq_lc{IU?<)-%?OuSWw%eYkBBmi%G~4u^I7ljqE24RXI2hQ3?0~Lk6=0?%n|#w0vN{i!=R5Lh$tqv_p7+qj7Jz7%!IDJp{a~)+T|PV#Mrx=99tyxj5ltqnL&-UEyKMROCT8HQ7kaCbc{;sh?RFTU{}M+c4c6C~6{Uf%szYda?QBsT6=-ERuDH&UFF?4A3lItnDS2Fc%&;MsBS86T_81V!#*F4#r$Pdglm2jXYRUYM1|LBpK%OqjhPKlk5M|)nWZnG|MMmol9<GOTu4$sP%^-4U?_8%Mb1KEB5g-K5!9OLH_=&;+S>f?}${OLhVVJJwCubC`guzw|2hbGc%PR`<CM9rG=WX!hK5y{sU6l#BL}>+JkUyHJCOI4X#xL3~l`=%rv2y;`tqAJsNloVQLEP_-5SV3<cGVcRC&FflQe@nG$ioL{n$v(@R=ZKh)T<#~AmS&r%$R<0Z0LcwY5TuZmG;5#tI1q)6h<2nV+*b>X^D*b^y^63RE+H8fpHZiYkYlS(6(6<vp=aw1Yk8)MR}TCI=G+~{42hY7hOx|yVNd4*Xm=o7d6K7e4)g^;x?ApvJ-W!P=R73{4p*Qe;^}h%sY?`2tjdJr5O+m-17q@8Dk@`d}gBEmdV+KfEqpx1yoiX8tz}IWSu%;`k2A*=y<R(QvGAkNj{BZs}wKJ7}Oi#6RkG($cYKpfv8A(yVcL#8l=!UT2sbMZ4BV^|H!F$zXK;MOfE?#bl?VVlKQ&exhqF-cDK4{xDkP;ypw7e;5eh<(yb4k$AP5%Myy7#5sR3-2@@bn&BD=aCXl*nNBUkHz$lUAWoXF;dH*919<&bJ3Tg`Qk_P5E41nGUB&lPr0?K3Ko)47U&GFCSD?Tx?sZcs0;)>#x-9v1eCdGF6iVtpP3Av2ne0nMR6(JW-1X<j6dM&~#?AEM2oY*nF%r~VR2<%dELjgXjeP~A0LS#ljPuFG;#UTR>4Tbx-CvRwKG><+kJ#E;ANh>Dt^kGwKyuVc+&*_a1=H$8iScDmCBEc9wFXza$&r;#k`-6GfHqyo_lWfc-J`NyWz6VTP<ijShsV7(5DyQ%keVlG;M49p8uEz<bfpMjXK6+O{c@occl!Q&5L5AFwxG=QF&`PlT2%W~ymPRO;_-bh7|Irfi$d$S^baSJ^`_if#FgeeVWuGDQapXPZiS`s1+1odBsP16WC%nxXL77Lv+G%cm#nKpxm85?YTy24!rwW+H5EY43Tw3X<o=aos^f-NxqZ&iS2g2c1QxBarKniaw3Dhb4tb=mQ)nb#8MzA?P)Oi)B**2T&wU^*iKJ-t*36>-a1#-ukkQx)HD^7(n(Sw-OQ5?+I+^A3{E>zS~UX#czc~MVF%)fpSH?l}-Mgxn#W?i9F;rCLTTK<W-xK`RlR%}~tONRhY+MybU7N&L7A~0o%DUs+|uVkc%;k9=2;+!tzoUTmLf%@+fO31o|`5qF@@g+A@&0_O3w_^^tr#cE6kwHXk&lMjY|1~^qi{j}I-*exq_daQ0m(bzAlVTPZj^}HUh=!D?s~}-0mU4ibw-C`M`PQMoPW0b=#~Mmmro@XV*HR%?YONat!hQ_eUO=8hm2xeQi)%#k&0?;!IN?G|aK=dc*XtIT=z1pWrOQY)(T$eqgj0o~1M{bCkGf%`R*+qV`r|<toad$J?tC}mT45MKsG4cyu|nBiE@0RpDVI2yLC$NuxT=tAKU4NxnHFxxA(y(NLMQEQxp=+JM7RH}FWouU%KwAIOeq%iML2S}D}z9Wl~TPn*v^ig5|T#B9vth}!5EDKeCqkyLPaBxBT-<F(3G)?6@TcTMncl?enb$!q2DUq0m$@!&v2z%+SeZO3J8yfUQOWJ3hmK@iki;YzR4aE)Yg44p>>0f&~}kwh)}&eC5HH*?IDP8+TXwqpYMC2QgabWeqKf(QoIEjq-j7Y@31=%b`0UMBjD@c5>Ucyw{NMmE^^Rfd$Z7zgQ$~U)@^>}2L4XUxXFTRFdxVzzPWiCcK#|F0fNnZ;a?4r2EjeGp|(re2tkT(?K`j*?YhJ-?93Wgl5IQbX9rJCGCH^T801!rU+9l!m}#pS`EOq~tpE?Z32q+7lP{<hN(U35q0CuH{1>;8N7pUb*Bi26L@0`E<5tpJbOmK}%>$)<$2ZQDc2QI2jEGN4dZ&P+Q#Qks3M&-_Z}}!XYbJzN<Qdl5O`wrru?Ic#ZeLw<%8w6Y@Th93q`VL)Oy{9>;MQHid<)!6B&g3yuf8rIR%^9-&g^KKtm<f}%Q|?C98IkdrCMCyz5EjEsATmVx<=<T_2z43@)wwY%o!rc!dysoV#or*d<A8vb3p68;`|IKj*#i%GLkkr@4X91LnQqKxDnZJwgI+|u1D13Ul5TDv$k&rHPNm(&nnBvH2_hPwMbcduWVPt0R#_E?Y1XpyOd5Vz)k_8OZ#VM$ngY(vAapmL_4h-+mJr3nPqgmGUOF`#80=^Lb6G`tP6#G-CoX9&^p)(L78qMe09Up$?zK86$a#CY>LZKi0pAY9v$QKh7P4c4h>uUsyt?fCz|Dy+ewS=v<x+^6pg56Hpl<c-p2n26dy8%{oB9<c|?2x2$2C|+pLBDlhX=K8;TR`aRfq<-7-&bl$-0zt)`#F;SBXPX7p70NDIjo@Iuis>>NHtZ^D9Q+ja%6n@F#BiRXt!gv_7>cl-BFdHIeInedO*p=~0USGaFrFz29~kfwxz&pOOpn>#Qygvhk+;zS^QxQUo(tGiv(!q|6t50wS*Kd4f1j4J%oz`cVqYPX0aRo6w@7(|X|7*Mwl<v`zPHRKb^@#Tm5c7Coa1|S+$C4icISm@Z0(st!T6op#%>AuUnu_Pt3@Po=kHq~b+#$2J|HdZS+unVN{t>f&$karU<=XNFXj)a0?c)&%<X<s0vQ_M>O!*uH(nBi0NQX41cH@ISFV%q`QCiOx@pgtzwdL<{xyUu!U0LMubcuWT0%@%c93E@U-P9y_Zr5|<cyi;YXk=M;{n!HS<>MC0F%OZoQE2eGkzE)3*fkjOKiIhL;^9dRseLPH1Ot`T4N?QM>;Q2Sg<8OQX(dq;HDP{i8hPmpAmql?^nllp<7S3+xr<b2ZNT9~g0=4eMZvlQonS;8MATWObAbyD)u!|F-up&7EGu#pm3&;R~^bs+`jOs?D(gyrJ*-$GL0{PS&GG3SIfUR0CoHo}UN7@eWfu4E^B|6Ebp&u2unE!`ldONiz|C#sl=+k&$VIu&Fadhccm(6rwoaLeO`lOKrr(c*Q&8GL;Lmx-c!q>3x17V@DB4~jBzXQ=b+J`7$Y5=hADCQ1RSH99WeKo+%U3YF;`L3{39UdcJHvSwEhCDRFR6Jiq$dvA+Zzrf~wF&h<(J-iw`ruF#t%KX<c57E}jxTTleS}!Gd2}SwGKtqT;~v9Yl7?+rZ2Rq4hkB`iYPOJf2>NS7o_$@?MAtV(9zZ1CS`CjdUhV3CLRZ>IhCgGYCz_^?A_5cMvr-*r(V2YYHE8?^uXW3`ebU}uDGVz3^^JJ|gSo$$E!2PRQ>*Onz38<L=Qj8`i3K21l|Ah*6cF{{yXeR5p`#EMV66G5-1Oai;O2V)^fmyN>Qfc4C&K|ON(cZRfXh<Kl#)!-AG}0MO8`y)P5`qrKB2_N_D*wANwk=U6rm&g7#->TBB2^jl>GNrBtDr{akBKqO-$u3k+F5jkm{!~3C&XHn)XD7?7|h97#6OzJw!T_%443q3-!wPU+pHU?#0cdjF-0>*J{+sg9bu?zy>*A43|{3jC|+xFCkJ*w3S7Qc&%o`o6K}0DLL&GasdE@&53aEk+KLZ(lUj7$Cw?J=#7@6{V11C`z-GcspyouP5WTfXjG%lcow8Yj#p8uE+i#b6(1~OFff~$k#^x>h7Y20`8033&9Lqv6W1%M!XLXsoHnTDC6<E{v)CXV1Kdfj7>P-E<OKeuJUnBQ*qKf}MM=pl;Teynvsx5F4YQ_HS+#E@nb90izH$vMP)&(oJ=%<m_F*Jx)XJ+WLuBf5SsfF;$>j_b1cITg^3yWs0TN;Ygo9uR0zxi{1R}!&*k-pCO-n>of6dzz(a2wS;dd?KWyD^70(X=aJbAFSVEsCl|I~P*MUf6=#I?DS+MKGk{gRfuWh)lSLh8>fW`Ag0!A03OO+#M$#~Lgy?O5Q$9^Au3zHb?Ju-@Jh!@=*YbuSuxI#TiS(H2*Qg5}4q6!2Ju(S9ajPXieYva9|CP3%<JaV+*r5=_1jV`NrRr}srEp55(5J8zkK)cxkyuS?X>M4~)`p$Z_Ty0A&CF(B&~T*h-T$ynCGqd5!mn+PVRG%_yz4I#U3>fCU6$4D@~R{u;quWQsNl^d{QJ$#xHeA~;%Wb(S3_><GOrkR)hNQ@e_T2G&w$d(x}jcV3kkpo2@N1e!IN9{E-RO~SA%fBDElT8_)Z+A3`!@s>`r~^Crh(qK6hcKT}0>&=$vu>zCZqFRfgsxn?X2&a3u?TU#aUxteSW@<bTP%W$2TXvAEL}OXj(U8h33}cML_#U{P3hGm3Bm^v&k~BC1rHX)e48?(A9uYo?2|hE`>HLujfYUB*=I%%qAW%M05S;0xg3ygH~%{;@H&0%Zo{)gicp$MmA$t^B~b8<Siep(oTNU^kSGx@esP87nQ~zyxIw%gAN7<~n`&cBQp>=T58Fh?RW2g>7)PANXn2l)u5=%m@Rfm3P5SS_(A+}F0wEW$VgI!BN{@y$?XbCagE}~r#p*MP?@YyC@5*-hMF6QEsqYrqf{un5@f&;u(|jBYx1l5l2AtoO;{P*X&LzbwrR*q7lz+)TTd&Pl7As{*oM0StFw1*oQGy<j+m1N0wC@3vNaec&iTGVy=C*pS<!&i*ZfO&!&Qw8n8=VqBZ<{0<!*&QmNvmSG0873FRVU+CT=sMi(2TZ^B9qEe+2!6bL$pF%!m~oj9oir>>gw0@gy(@zNp|>=@hCyo(j1piAl@3ur842?1&A|OCY~s+sU*K@`1Wh)G8y5394+vRN7#Z~=>F5Hsy8@_cxQX#jqYf)attkCZmy%vm1<F=ieC<<9DmBuhfqq4f&ju7MjGj@E<DJS>9K9Y*)K#(SoVwOVb?G&S-H`K=n9p@bQ$2E73VV03a{LOxr$*!^&pJGS*&qk?w%lcCNQ%=^E_!4{cJPmn?QOZjxVa9|ALR&9RO&|rY}D(KzmI=HIfU3Y3T|jygbQJs%?chH6n>|WQnoex<p(=2OP;~wPQ?4vcHc?G%nBzq?qtah5tasjBL!-xm5mDD(FsQi_X;8W14?T46vF9ZgEuFv|v**&~PF@>KWqsHA0*;%kKF^*DsJA@-^&UA_lSwo)ysI?b;ouCmV>(6mCm)(<fG0bNyoONJ`1XgtIg1(F*jmfM&Xj0jw$=lLVCN8kSU*VbU@kvHVjT!p}aU)jzzzh-WYF6lf&U2!dR8MLU#!_6wiI&JJ}D8KTwm>$8suT@SRN$REn^!p#<t)}QviUSi1FSLq#9H)5>_s=Xn&#_&OF5qn{I4Q{M>5skC0vMLm(T@$H`Td8kxJb-{2`nr;M8v!R(7J3m^Vf!M6>wGr$XfJ!=@@4b5Gi=cEiQPuo+I5MlhWNm3Y#eSXD3n0-Z47TkI=5*s;$nDF2Yig$!4ONf03Bdm*&@|Cu$UXI9&WS=!mZTk9U#!(tGyeltWc*NiNx0k7D-z!2h9>HSI~*XinIJ>b_+&BM$)zEqp57ASBWEK(Rq~<W-TKU{g>sopBngaWS8M&^SnxpuACQ%zg$Wk+bl|7y9<vB#B1cmn6mzVIaAz&9(L9GAqy#GmrW{bpwlaeVP<nsej*ccQSpY4hF*D>vnX$q>Y9R)+}4;dAN(N!>H@JI9za)NIZt~;lF5J}R5OY~Af-$x$yDB6d*F8zn7{?i0mlKz0YsG3RkK{rXA-aNp_#rgGNcijzK;4<A-Y0V$9OFYoyz&l>Ow4$NkTZ`VNk2;eVrCutqP-ht?@ZAerR`#Tq&BrWc#L}nev1jiHS?)!c)-aI~hfRu2Ojzeu=2s+K1**Ug8lVR!JXhl!&EkC~~%zkTDCTqwI()$vKG^CfEI77zz-gkUiQcanIpL*ky?%5o5bo(JY>7iqFJ|<JLQOP=p4m))m5);{|ZSinXHj8gisGL76jVNHEYViDZ6R<jky|H~F;eBlIBsC-Meaby8F#VxpCZZwNhe%3C2G+M)%zg0eDgjFM?_<g>M0zr1BqOCGVsG`5t5d$2Pl!UCjPPo_RktGJH6n#F9sV=oryA$L8|OT}_2S93=745ds&QY3DWNFD>pqOYi%4#I_0%|DqGwCeYp{86PIRJtS0eCR?MTTXeLkfeH=?3t=tB8|?JUN#i43JLksKJ)TxWh#X_D~BH80(s3OzAJG$85*{yxe-ESadBMEY+{8dU2F60Cu4AIXlg@}D<B2UW0H}h^k<)ltgp1PsoChhC8^?mB^LvYkg*2OkQxdfZ^Sdhu0B#V6rbcs%e!vPfA3Wz$04_G(u~xKA`wkz5pmKLRjP<2Qq+|z?3mO=?)pqoeKsQZv|XcBRA^>W9EDySMIe{77ai7bhCK7RMPxEoF4ID42blv&LbPqBIFD?SaONl^A!f-`d8`6se_MS?^m;ZP@$g+c_Oy_t4*79BWq}s5JG7ZXTxu)xf9T{(?;?>`p3Y6Gc=1$aVHs%!;rpV!BeN;j6w;9JHARrHot?w!XI=f5AfeaGF0#xaW^vkI8Smgq++Y{xo%&EsGvk&`wChwX6Rql@oif!SseMy?t5nPEL56X?b7+yMQ7M;XDe2C)zlZ10kf&QFME|^{sHf%P`(#HLBNHjOGBb{%(@u@Q#d%khx@C{7A4l2{pGcCcf0b|gQX;1z5gpvUX!shFNF#ToR5Rb0Z@0$U+cbB)g36i8cwMNcQ04Gh!tPF)o@Cas9KA2ywok@D;bdl<M6_))Sz$6FaceTEZE=4|*P2NdqA!yZN0z3ODi(!H*$N`$wqi;JJMRA$^fFPnnc-Vn*fb|(%8;hP%Bf6TzB*OqWo(i?{~7aWLmVpAlt{DAD<W?~#_pw3w7G)NjMUJ~2yw#jw2ZUVO|k9k0k&!8MM>nIniw4yh1xW_Oq174Lt_$+FBP+x-Fk;+dKJycn4%(+DTiI9dU^5$hZ1M!D(hAr6X}T-HJKdUlqFNT$E_J5Uy4E&BkpU8X{+-YvZ~a}S1O_sN#uECBBkXqs63gE&@w~T$b{7SP$@2zOsnmN#4?I$RJoqQ3|llMd*@N9(mdUKrb@!GXDY9`JjTz6J*;CMG#cf8tTP=a6tWpKtzJ66x<u`|K6Au;#WE66b>bPRvPYdMHvDw-<gZgr`DA;fIMTq;6gPH7$eEtC&1Q!b=f3Jn^Ep9LaGVn(!XVLW-VN)=YlP@pl~C4ARp>%hhf~xz^)9D=o2GSIvho;K(?c5NC=u_J)yD#(y3Qx^L9LlGG()6_$cyI6XTp9qqTmah+J{K3$YhjnXjq*pj~)wMo{1q&`qIPWxLgK;M9gq|F^EKZnX-^}zI54$ixjD12x+=mPvI)l<`vPedP+W7`Ibzbj7uMhRwdzjqTo12gpHz`Q|p}iwSMvL$={S)UJc0<ReVZ<(v2hBj2<L^oUT<!$yDajafm!=&9+;Fzf2TY+xBALIYK5l#W>g`fo0|TV*I*g0wI7<fd>;b5I}<wFoA;sCTLKaAV3H~fdO%tz<Lh@v>i+!4;RD)iwHe1Ji}QN=8(e(@W4=kx5EbL2m}}m;=n+F2@-}*xCaG*-~j-K4m=oO0z^>2B7*k-4?4&|fB~Wo0GK2Y!whBwhYoBCVcBpSdcLbc0mB9fY_P!w7R)e%2NMQ}0|2l901ylT#B0C<3s~kQHsC-21&XN}LqX)15ps>l&;S4>SWp246G*@S0xb)MDkutOf=l2CFz}!bhKayJ!5|-u&;otp@WBTb6d*{zFm+k#4$h;b!er@whOObt>PyxJi8%@~8^szKm0vZ^-rOQ7&nwEBW|i@~LcdY<ADhVLs*G1_e9d;9=B~sSJ>yyF_e|6DM3-??Q<RCbLl$l-naJYOH|U*dO@sQ47^?{Xaaaw7k_zcD9Dgj&FzB?Z@Y9DYKJL4zM~apz;)#(misu1U&CIKQjHqb)%T=X{SWaZdPRmEen8aL+vogw(){I2EQOcYtiSw)TuczYpMLxSnb$?izaJ#OquyCE3Tj+-5txSDNL|SB$_fl0kiF_5qHDoMOw3egBF{fs1kzyrYb&$d?VtKHwkrPR3o75Wxy6WUp>#4=~r47k&-uiTkLbM_YuCr5ljc%sqQ&JbpBQZRceZR1UQ4g6h^;5MJbACirZ;d-+qS#@IBs6wam@1NFL)?CbdfFq>Q?0%(ub-sqaY`qWzo!vRjUlK+Ee-7J5%d7lgaHT?1&P66Q5=Y3rikhR6v4+6pO=V?2gbmN6fnjy6$613&j5e{0KfnM00oD7(7it3r*H?VF6)m7p7Q(f10nbpXPj&^F@tK7TJbxHkN3ddZcU`kn>TyQC0`*>_C6?Jp$LJv48={ygOV~7(3o~&9uLy|z%M<`-N^(ay{L7Dp@z)`mmvw_Bd!sK2o^Je&(6D&pF7WO?dWt=-wkwoS(CVrGB%iNK-FM#NOOgS&JvhtU3dkz7*cMX<+mH%6Gdv*+<K<;nXjMb@WRpcT$9_|v~oz?x+5(QwuVG7PUznh=aXceqfY+-HUu9KEwZCI8;1G7o#y33LP-|npTUikp<ImoT=)YY9W=of%LPMz=l@w5BI#a4M_lbWQUtP<Mdmc5WANNsx2$~?aLU7srv_(9C3>ym?*Q~u^}>IK{i|nz6F9X|&m0mB=tQta9er?|=c*1FJ9wlmGh+}ADb_2eh=Lh`K#dlf@Ru;#UCbVq6mPSCOn|i8$Fs`(C0OHg)&ck<h$TMmqbHzElKU&&Sd`c=fJl<<d;nOA5fHm-V-|=L^!Q1z1ck`D9dB2uqn*b5*=Dh-<>8TwG%O9x^igoLP1m<O7B(qlpVyU$qM00spM-&tnF)a^ROur+m?Y@w|J;b31z|j!@HcsOQpBJawSx6c!Y4V9wMt~7C`=n&Pg?L>2jw{LT(+x+0D)M%ctX<J<?v6<K;u8NNQUp0t)8YcOxnT^1`N^>sSr0H!~#e)Q=4NVHr*(i&<W@?VuDci4x&VdJXXygjMY+wYZ6yUU4!-wvDxr9r)Si7LwR!spSDvXPTY5FZh)bVzv2$M(STZr<R2Y3c}@;bXe+xBg@9HiFW%VI#TyRgyovQ~TT=kOQ8ZoEz-7+Wu1aL}=8#f*-E@4}I>r|0ZgD}sdF8Sj8Kn=Z+1D=K`jom^k?G&uPD~)0OAQz%2x{jJqdVV^YvJUnhINyEbcxFUAOC<p53Afnc>?y9w-Tnm$xb~R`!=D!o7<~bmp|08YUeHV1UR=gn{_5^YMyaRH(u9rtZp~L^<^Q9;{RHRd;$%(mG<q1OBa2do^7uN*KxeL-u{(h72!bhw!pPK=bq#q*6}9FBJ;fKn-y+jbR_eo7a7;#bNE#Qx|@qQ3A;V4LIVh%JT2{8MPKk0m<r7yIQv6Zp38bEo2yx<5NS}dOwm^uQI>P|q$3mTJ_%r<Cvn=(xSS686`FYdIv*sOWTF|@2J@22R`dv1JFaa7B2PX}L&iuyzBj=<(Q~z<PaxXv=urQ&IRYY}3*2q+k{iU_;=F;t92}t$uo?1+7x+Y^P^_fWBH9lFR-NSW1T0djAouszEuIA(P%A#6(0ZMUwL}`kUMW#2ZrPy?&_Je8l|sxJKnvrdqy+o<`WnLOSiiGs8^1T0V6qs^@ll`Po5(~6^MW@t$2!e^HnMDJ8d!{o$u_^oJ_Ttc>dIkLNf1eDw2&k@36~U(LI+0)BBaktw@uHNR%U_T5TRW(fC#T14E-K{86%v&21#@_4F!aK)8NK==f?$G&Bw=LhTA6OW3$Erjgi<&SCW?nEt&j)u><<6hRRS5oTAevKrBgg9kd-{v`v(NpGub^b^8gdtETJowst$ftu@%-vB%4lIBdznQl2XU6m!6B=9EaFR2?#;O)aEr9jZxfaKSIN4>I>qx`cQ@#>bbbWdx^njE%u~NtN+wfGD{RQu`MHO6x=xJ+L^?cw8>{MLLeqU{6JvYX!Cca>Sh?gT-+Bpsq#UvyUR7r>d9wnRYM^N!EG_GNkFPPxky?x<SNVk|ncPEXyXjSp-%;4ef*UV2;!*a2vQb^-4v^?QUS8V^?fA5&U0wi`x0V<6g@}n@JFEX1(w&V^bTvqbyvN6E<w5mpiS7g_H%$Ris&QvxQL3lxmKPCWg;jkArOR<HjLSj3q2x4&gdSf~o$V2l-&%;MZU<e(a4Di1({qvm11Qk<>kG#P=AtiTFVm)-3uNxRX(DaEgc91#$qELHLp4S7c)|BNLZ_EIj971-IskhZAKGHN2Hz6pZE#aP&YkWil(>+gm%DE`}uZjFrHMc`gURIwJP1oS`;FDkL7!>y0R)a3L8Rab!V9Dk*B0GRH&&2}<TsSQG}*6g!s2tbeQkmToigHzlP1*TZBM7UFa{{6-)Dq`@N-I7I6!uSnt#aH(xLW1(IkI$f%yz)&mQ-*Q9ys0))pI!++aAiu4fi&8f5_M<yNu@zc#0!fbvn8cz-I-%urx0Ch|y*TdSV+-Z=aFW{RFf2)Z8~u{p+lun7jiVmCg5;vr6jPb&AfarmY;vXR70w(9fWcts%yASaB<$t0NP0Q#uY1_hEp2&BQ4=|Uruc%yfLZm4ozR5Dy#`qWxyagS^f<wrWM@nh?@>GxsCmtY?9?rW5LC;GeY<B>C#f#EB_z)Nq~f523{Vd0;bx!na>-S}qfu@NWsj2(i^0qKM2#w*@CPN$D`A=%F<r{(Eh1pfNR0V!_#p7+X&>2IcU;Jl8r5Ktg8bbB)B^MW%#4LEh@T8(bXeraZ@21#2nUs4Sr(?#@o|h`zpoO;qO;rR<~KsTwDy%=*lt5Zct%#oI0dXLTA&&}<YbD;IS8K!g$*Mt*b924*Q+5YNNj6<Iyx_SV_3dax(-jGy0^*5u#dyH0^oY*N%H^B;H#{VcvH6n&Tq-woADm**$!fbi==<J5!D;3&xxT%U+<vkxP$woiD=XPSuEb~vwM=p_wx@{CXGi8v?(anm!CHi8fe4`Ph=La3JZn%>%)!5YW{&{dLe&U)kqE;z1M;B3AB9r5%o8;;ffDdiSpmFfDav|Cn*vJqo@Cj_W*X?hw%dXh>eIQ3x0_cF&HX8J`(o!Pr3?lLl#lajwg(SyOn!Uu0{;6Y6m@84N3kPke0IXr{fyjal#3X#1=aA#MTN`4Ah{PM|Uk*=l{LquCjt|`h^r=_Mp_*gjLHv3V@FkqxHEUAog(yV3bYx+0buE8pafW><bXVG?^?7cf1KI^;NEbT0t`|Cp$jBii;*U&=RP29B{%=O~h^X;clB71D;s06Y-YUt?x+S_s1)bC%b%2$VwRZseenh9}>-CTYwz?itKY`I|25ND7iaZF3z!5fC0d#-6MLCPr5jrr!dC=>ewJXs_SHHZSVx(7{KAc*AdS@J1(?m!kU$sUb4f9H99E;ue(Q*&{Gg!2x)APk+`D9Z#q5Le!S2@DT5~z{}(M*R54d?XM?*opp0_;nwLy=!@b3K;8;YXNiLa-mnJlqBoEmm#XcrK5tmq*xk~Z_r1x}d_Iwzo-srXu@v@}o>`+%Mx6NLaj71Lem%v^Zlm36x7CQi@GW2#+Uh#~e*ZGnGQ)4e+*{yl7D6}V^RDk(s4Yzm*4hA?@tr*#-4d7)7tO*is7(HXQeZ;LsG4JZr*9E;EFz=lvuwF)NRXqJ|FBeaTMGUVUZc&J9L*qwGJl7yaml&!N{;DQJPU>~Q4sE9qjQzX@6N8M!%ML228ee(75cv`Zb0ix{RFE7dEQh=JCG@l7Eqdhq1*ZhP{;9pXfDG<X>;=@{ZE2wB+dR>oPP&3LL_!!l)Su_?JQ(um67wG6OXdaAxDWELp#vXELF<UWYynxr6K>O{a4dOhz9BCsuJ!OSkRT#1WZ6PCq-Of`VSg5aiV!Ulq&X-cA^6Sb4@5ylGSn-DtoqYqpR6jU3WGtPtOV+zEJr6Kf>$8LgEYZ34<kC1;bgV_sQsf!z1|JxwA2|f3S}avjzjM>g(fy2&Qy1Ww$;BMA45lbB>E-_EVwf^HJd(kq+?o5RG&pzLN;s3iyHEJ9-_45)mlA-IGsb(AHwty(#Gf3K*a=3_V+RUVN)AFI|p4#;vEV-^_BQ7!bGl&(YQ!2R-e7gOep?_i2sXTyrp@_hqb_)#UWnx17UP;e5PX)(Bj{P13P1PpVUO9j#iqrxboGa4U{0wY0&eu8-6q6tL|*gzC<B|2F2o{AHeLHN1#s82W;^Jf>!oKodHC|c_~!sgCM`Zi(_GWYN*K3%c>+vsFz{&V~4pzGC)L;LRS4|#m?NA;&vdp+KcIdJZ|x!E=Nb>p0>a_w6F0o@1mcXj(4OCzTouZ%Jow)1)2b=d<U%^V8Q8e(b2-kJ9-RmhEwsg$88V-mm29KDI}H}h`p6zVL{)6j}=#Muo}E!$FN60&eKe_mM$u36G<MRJXEUsc=W{C%|+0$j{p*ZjJsH6C~S1l-6;7x)gQ?JKB{=@_94z)r5`{~K056V?oiUVW;yR?N{~n~j&ng_K(j-dC;W&@n)J6WGyD+wspl$iC;1*zw<O+eJzTE-S%H+Y3uHGl)F1v%=`FEyFbE5zJku(Z7wFJ2b#}P6!3zL2G<DWjRN5bpsEFFI8JdISz#ES`W`71VbE8JL!gSB7@;NF*ouvyybLja|$m*7&)%3dmG8f(Z1omZ}BH|d<N(t*nH(bc7=wP7TGzZH3Q-lH2HXAy^uupW#73W<|A^#GCd&-bbXHVIZ?>?7p{(We^VwOL91pO`sNUo&gl<lz8P@Of3{mSY&rZXd$hzQ6HX(UGi?*Ax~2#xcFaIQjEj=OJs0_yPqCaBAySjfZhSQd|w69|U^uVHSEFJHoFs-=s!c#K?yxF*2|lG-%2(Sj!KUZe2gA$Z!lJUDm#ZkU=%?XTo%QI|n9e{X)YG0l=48vm$g3>Dz$WR7QbNnXris16K(H@j_w43QcSa5VQSS+eNR*lC{?<^rSn(g7+!wgHw>07#!bY~{q!e*N^c)eAhZs3kohf?~$DA`Off;MBJMqo2T@#&4=0J*eIRE|4DZnYn8h`fx0cWdKtBlCWawgN;s)pHSmy216d5zl^}`;h6bP{fN9}>W9G*yeN*zi-?nK*CwoTmW7OPOX16ld~Zez>zvGV=0U72JN51y5pio8dy45l!K<6rZ&b=fg8Hum83&P$sbbVH?G*RI+H^j9bBY62@O)j!eJ4jq`$VnizXdd{&cOQiP4h`Hh0)hoCT`iDPYZb3==TuDv|?hW#;r|ez{t!DdKXRCrL|ctgYpXNn7EV2#&*;zkQQ6=M#!pA!x5-&1Ob!KNHlxb|L_s?YUk4@NmN4FBKFKkwj{wa4xxM5YsD`3&*Is;`3ZioOj0@B7B`UqL&;`_$sRkG!83CJ6HM(infLXKfrW_(?T3f7;<;GL&kAaaBQ~Pkqo1@};+!}JHXeK2Jp_k)x$K9lRJ0PUl`y3qb?-J~!J<YsU>hF=T#sA)=!`|gR^qfiNYnB)>LUuLko9L6oj~Pux)FPMHQEu0a;KOL1>eyMA7^n}OB^5E_x&zC*9BcYA52xV7yU7;Ax|~{jJlZN9$1NaK11iI>T**zu}%0sf93v$(RT&;edQu|AK`LjHLQ@GZeIZkc=XwWuU}#+kQv>kU3pVnSE2zOBf#sK5;R7engAChF~5hKZMW`4U2L2^*f_ugMf`wy0_j;r!|?DwW`r(bh4lw7!NdXK!V)q~!D=JCOH$ABS805nwpgzsP5%Qq)(*(3XKTlqsB?4_)8W+8Mt~en0PBG&M_|}V1aZp1r69(f*GH=VCdi_RW@;X_5rbHk^!0i!ACHFUPP$saua6PD&>-<j^l_VCRsc+R;?g8>6Nq5Y;wDSfu<{M5`<@DD$j)pr>R_9eKeOJ7I`~q3-os!pyAW)dfbBj31xH*Ac<r@Q2ZACW|J+JSDnaqYVY85B?bGlS@<6kme54A~v9E|F%VXJR^;#0BO6^)CztEC(&*OP`JARY|Z{a37{%8ZV*QdCd@j6(Kz6c)XTY?9?B~2TP8wa61IG4@V;XK^c#bzQC#?*3ZlynavO&xjURgxv`#;B%r*5KPv?!@uRUi|YBveV#0I#PN3*jT%Yhwj9V-D>nM4{CdaHORyCRm6L8iTYqWe}mu`aHsI7`mW6OH(o83od1P6(B~NVHh(vF<umWY-vCJt`D`qy39py`rbhCms4pv@m}!Ic9ZjYZoM350=%us(al0_Kf{XHar%Dmv2K5Y(Zj|3$X2X`H_@nqkYPnqSEU9r6GD5;CtsLP&2oV$k(Wkptay?e!RCi7ogH{zg-=Z{h7sPN2XN~I7E9dHRzF2hIcOu=&{XG#!Mp8pmxr}sdNu~V5UWSXOl>(ga5`odfy(%&NSc_a3r$aB51EDsJ<1p+8_EDBqyb7`TuIrH-szU6~wAT0?tyJ@$N~lwJQu4t=pUE?Dil#f;VJz(1mG4=LctPp+Yl>`O;PXPVOuPm;*b)ycsYe~wPbf(jw|@=t#!9lLl=!^Y<p!5|%aHf<Xa<y!A7{~IPx8<pGGJoS`+y4wjAlh&@viFlqqcwoIp4AGucbiM%#4OwboE(6)vW6Hb>mlXU)dqYXBIVFqx6_YXcD*KXSekNpZnv%;r&$rOQ8~e@2>{S-i=S?M;!nQDXtH=BpX43<!vgVA;G7`@CVuFpTP>P^12D*uNqC||0f6>+@qI}f%ZP>Dk0|>x`kH8!PR87g_tvljqSokWTDM&Cz+t|u*$e?%YsrB{kQkzdtA8{cWlkyM&y3u!}X}<w?OS)t8)n*7<JvLp&4%uCaFYlfe}XXubq4*DP@z0LZ#j0n!%+tX^R)?;NB3Rl=|%`Imt5#>1L3)Bk>u&1QB7>sKTu%0!o}c$-$%%(OR|BMDKMqq&ZcktaR8N=czg??i4WqI%Y<ZWua#c+KLdIs`}|PQEjNuX9ZpN?}DNvT>xGeVeJ&mPoWc45rA@MuDCu7E$YdgjiEXWK8>o)D}_Jw4{LjPyGB9@g9Nv@{Bojo-zpuAXmX17f7yfz4qBeDpoue&{%O&dE)|P&g93(^j#XOBxPKGmET93a`zm|RxptO|>CV<GMHi{Z$CKIRHCEhDT+TVsI3g#}{1HkAq(=iOvJMm&9VV^R8E-0?1`M^F35}4@Gm-uz)msl9NJYT_qEx16Kd5?V_(1{(tdkOKC3{*RHdOqJdh$JtCt<V$g|4D^{fk1}T@Glp+5?b%m|`Frg;+DQkr$R!2916m%Clsy+&rHUb8u6J^2jH=N5`UECrPmS`T-a`6FcpTf}lq%@ZIQA<7E_WK-95#?gVb=2rA7FdZ`wsza`ic%s9d;LYVIV6ZEI{VBrS@$hw6_583Xops&fLXUJY^VLN8Puml$OepP66MEe)&4PbH7G_Ig7y;Ld*Q3<w_x7WxM$-bNPf^`n33U|d~p$Q|IC}_4?)eBiPDQ(@4HvPvO=?Mg*B3lK_fk;$#ut26rSfTizF#qzu20Mq|iZ<7IDFeT0Z&d(Q*RvX5EP2=WB~WS<{5!-v|EQSZDM|~6e5A-IUF@$`*FJ>$tWk*!4YmP*;Tz|5#v+*J#Qg)fXIU;v7UXxSEby_QnJ_p5XqjLeY$PARpDBu*cm`2J-TqT;+QhTNm%d%4P5v7=jw(37x&(5WHWpJRE&247CTSCOB~=$bICn^~R!D_PXT`9Z#69OEx4X`e!3X*O=QR9_GP!YF<ka#T3msI)n(YjmI%DW$(X6z<ma5)2!ZVCmo$89o@bU5!2#Cev9hUyk4$c0W;{|x1A|S&B!n&qhvb41W!8HzselC{x3*z639PrT>mQKdUCS!7@`9)&}7nmJ2jG^r4bUKS<8Zw?w4>9sgl7W{cHoyx57KBhqr+zGaL`7;l!a(J8u(EI)MPS{$m-ZS3qsp%nMqDW$8S&G~Te{)W;X3Alj<kXrs$!#v{*%~s(Vgj2{SC0{fgJCDZr`mZ*xTEPk)3;OgSp?$dc^}F+=hchUwkULAD^{E*|OlU=JfyYQ={*%d)iKl6aSCa)dDaS(Eby)$fG~X8_@>{J2|pw#`$)hivs@JsZ$$*9eitq4?Q+$e*=!QQ?Fls@Z#*6z6K0)Au)oyU^NFHAStM$BJobjAnXMMsDEXDYeqVn^YvO807-iTX0MdY+9ftzAa#;yIOvN3AV=W-D2Asq_Mr#7IjaPwpo*YJ*9HJt`e)YtptxLJ2~&Df$jws8Sai*aC5ZSu;(4gIl{_56U@lyDL1s<L)QM=Cs2+H&q~}|SU?%Vt@F-nA>^G)VjJggX1+aG_J;SJKs_&kq$p$WPv|Y}Mc;PD+o5GYBjNd<NyVfJ)-8`8{>ew8OHIg94hvEcdl61c#=rEsVq7!byC11%94<7JcrznuSmY0)W%K}=Klc!APc{)g1K<v`y2(k$Oeoqq8p>T#l?7v7>k5re!pWK8cu<8iOWPA_8@M%#w(2!vI{aV>^xV&NOp9M>NotZmSKC>qj0M~`FF%9lv$Tk<SpJ=wWQ=;ea$R~0rn;R&w?`kZ-5*!H66v``<a~Nq`;;Ile!n6Gq<D(iw%qOH_0_oA|qfBuDsgy*!3C6N~*i=z>WO^-U6NIDbbmI$7CtO26sfFLYf7*Jhy1g)E>&hkEly}r3ZO{+P+^d!)0<o99W80-_Y^QBf9BWZ8$QIpXu=&}%L-`eljp|0V+;xe7X19Xa4?2tzO-b2G^gf-&=mVr5UZc87kR+gT!f)Nmv=Cs8@2Q;5=dNigk?b$*=>%EbHCrYW2f`|(=N<8_8V{N|vW1RceA|t--YR*a-YC*J8BKpZfTXjaeis~*8B9!oub5tYv;!NlEbzC}EvN%MGQn6oRkS5YH^#v9DqAOqdY?^xb*gE=T_IU_Ru9-8KJxH$pn`-15XHnmj+<h(L?cE0B;7yd&{#r++|u#c8D!q9pCw3d@O9c2d>3cdumqDACF2X#$_`>!=S_L(S=;ZVhpu5@1$*b#;X3rwyn}#j8Abu{=)Z%D$N#sI61;lxuiLh<bl?kAN+tmDcYsYeC0-H>t_h?b>lFHAFLW|z4pP;S@qV%ydfhWcAIhpY?@i1~A?%iqvVa3;4drb)cF~h6zOVzWHzP7F{S05ve?0?7yB7!5W>h@4Os~v@qn(m2(D~tl?CB4lvvB<0I_@u<0+%qQsrby=)GyXs%9b=WOpk=9;ZXb8NshCfR2@=Y?V?91P5~63_q(q`fk;G+B#kBUcf^r1-w+)Q0I7j7QL_qa|HPI>MzZb}{w`3upa7vH9M#@;0%<rN-SAYlfH|yzi`~Q13>>L-bN`cgnijUhzfk@;cJ06QQD71as&c88#);J@4b2f=_AK3f6V5fUY4qO$fEHUT!nf<GS-}r^zj@i5L|DmNkr9pAj~i7_IsNa6r@b!WfMm}i=qtJK_U_xaAxfw`y<5OvW%(vp*%1l^Ade73fiOC)*1yH8t@ch0d@Rp?3QZdrr&ro?Bof_Kr3%O|%<>kL@|{fp9#aaE=_G!EB_PBv{4j@f754Le2~lfdn+YpYf#v37KIy2y*%7k$p+*{3yBL?euo}^v9)3wNMU}|I;_d9{uHhA%<o{Ej-`HMgI7Q+z9&0i}j!C&=w%0TB%CUn=$$EXZa7Nbzzyey<j3q3v64^E*%>=&H7}rx^FTaXJL_|c$NMb?|$#!>TMS@FeENX$yozkEDKOGJ&0!IRM0?hGoj-T(sxKLVlhY`LzRkq)KQCH`2b((T?tpmNnHX>C7h3Z!h!@p8#1A{3BwDIm9Jw)mq0NRf3(0N-7jO9c+Fm2AVi(F!>LaM6W?(F^=`jgIC2|iB57vsrt^3w?Pe$P-Z5y{WnAOE|9ubHuo9K)r1=o~sfP{4pRps`%%+&p$Cee8b8QGqMH{rAVr(Zy-0NQvXdM(D2fgW&frq5Js%V03MLS%U7nPh%zdT)XH{Bg24OdSFQyNFZS#0)`3$0}~)Wp~;*sg5LtLB$2UA<$tgM<iVR6mbyYzH?kGUxihc2>-P=2AAFQvWPTEa&>c(oPZp5x-@?+dQ00$AGD6uxyvE{#FZo?Mbas6RVQdaw9&6-fGw;oS{NIuJqr3EXk|W3d$c`_1<Zh{9!?%#(bM|G0&Yiy7&;ELx69lTNsw!(=KIwuJ8UK!P#%3YB$V(=Hghw_CX^4i)a}*q>;IIo1B6G8kMrB%(V3Yi$j2|CthU`+p_n#Ag(d9AcG2Nhul(Ijf8p{FOz0~j{^oM9H`5a+<cXrJdx&suqb8c!Ol+I;zJpf}n*lxB73~dt;6cY}8_HJhnGK{a~L$){<%R5K|$cKH{$I<2^eR<9a-zEFd%ZK+iyFYV1B(I}ZMa>YiQfaoTnpFYG?naVlZ|_{A?ANk6c6_egzr>Ea-?>9~00IC4-E);pVs`4@Ald%Uw;vN~S<7;nSSyZE43qGL>d5hcWGtJ_1`?nOJ)R4JSO_{iqzO%$rTx_y8*}k_<UtcY_RQONsEA4+j40bfC!~zrI>!#iDnwYahAK=mW1&RQoEj)TDnGnlNQ8wHfK;F^*R?Y?2E7(p*L{58NI6i%Bc`uS-<AVutLE%*ho)hj_0P@DjtBLIL8?VzJxSp}AwUlb1{zoc_5p~9i|1A)PXarDLeUHu+I3ym<GLL4fJB6;aGSDBr5Z&6IV=_oj8#>AYgLW1N};BPkA=n90-M($i2@W66daJaSZWbW&f^ag3=DXQ0}{pj-X0LL0F^S-g#%Tndwjz$l~eQ~fCUK(Nb}&<GlaHVi0<;|VlKth_I20oeS;8C2)^ecx8%I_^}g5f-8E!^E+{OP_Q)P1(Dl$b$lNRkb-^>jFVDs`J-(ssg11$Jn-jsD3S6gA6cTj)i{DbJ)bFBZyuIcB!}nH_EB{Hn&wVB2=%91`?!gG%z3i6qx#Ulh?GigFHgxIIi|#=OIkLZe62gbvY%)c9&wb%LXV;JK@#V9-2RYyUTuTWg3>I`RLx<1ZNhf(f#9cpb&%K|F8r6a{1Hp^_4B0ty@B4OAJICnUI>H6%xpe1tl3j}Zpw#S~#4KZk{h*Yf^j`kA1or-Tx4Q>plOT*vg8S+8N9Ua6d_n~X<UNm)nI%67$^sH7JK-;5w@;;2czgdCTOYLay412R8v8K0B3H|}v|CdxL-JaTWK_WSZ|Pp+!e{81_il%ja2y;N=^l<f!HEa+z1cv_)2U$WH29}hjt?`($z-YLG6XR@or>AnfZD&<&J5pYUJi*_naco3sc;2E0`%bQTq@>-C|l=w=)_X%6k@`$aF(OW?CbF`4tvDyyXmPG=2<JcrU$c^|H208W>!QpIGoH3jmzqVCri@2aKOp1uy}YdpSjABolWtvNF6TXy!+;+mw1CrsfitPlc{2ymWd=u0(Dx3WjK6u$EHZ%u__|DL{%hNw1(3CRxf8ZES7Tc{8UvnDT=C;{XvfiMVV1s%|Y4u`B<~zWamsF$R-6@GM2T>D2g5sv)F|;?}fDy<XH`uiFsKlT3u(Wx+=kFg;H7Rkx#V8)0~K}R=Fw@j#;ThgZZ>)_BAJ8J3&m)2@`fTl0Jb|SS(@{g@i(kc`B7ir^F>gh6@)YOj?O}S5+TY<KH<XA}A!Trrkkem#IiXf(#dUSHdRv><7g3ZsN^h9t#e;ETF1l$txoWnpl>nqL@fic|S3#6%U2t7xPrEN`$e?HCqiEqNj*sv8bxGs5BZ!g;JR`=(H-63X6xwf-(1qt#xKu=t>q8hk~Yl0BC-Y9z`Nb!$L!2FB+4^TDJ0_G|QY*T11H5T0X0sNi~>;MuR!g^mw$AZCM(c!>mjP57yj>0fWuNAOgfT!wCZh3@{Iit*z{&>~`cmH4LZPOk{aHYiX*es-}ufIGRbrI4r|yRcmQ9D^ZP0!y@MFh{B<wS<0l=#@Y?Vr=w}};oT2|h(2pU;rLKHBPf>J&jZq&7%(AU1ZgMC^0Jsv85%NRi+I=teY#*CjMt54i1u8A{0K+_4tW3<cn*}u#|hOc@TcoD=R>kK<~Z$Jxba;-*K|6^<8BIKAdW{k?76#rLBoy-Ei0r9QM||GP!v{#aP)lhd4N`t0d08qj#WO(FH$599HK;<67h#p*=X`>uG#*>ils`LRIpW0Uu&ow*+FvR)Ppb>Of}uJ$6i8QC^i-STC)yKnL1E<*+q^m;|Y2Psb|Bnl}hD(PM9*s*|}&w3r+oXd^~ewH|DIiCm0NdVtFu#L4-||k}wa(k<odJWpcf^8+LAPpq6>K4<1j4IWlamd3lJY`-Jfj@py<_GkS=}E=!-liFziRu8gVci1<UZx`+`eO$P>s17oU`=u0$Hp`MDw%wK_&ZFHblDi5v9IZ2&?ps7(h{3>);IWl$I^u3!PX!6oTA=d06y-C7gvrmVN^<-t+h+EKw!_i$Qt<({G4s2QE&|3<6FiWfK+`|RKp%_$anaqR}r5^0anpl%HFPWucQxui2vAw8d?W?*^S%<4j%8xiXhj7Brph)ESN&g=|bpo}-?-`|GZ&D_ke69N}^vOk5dUGGSnu&U}f0LMFFLfl+=g_3qFT3UVdZqJb6L-{%k`OZXZ)R1%h@JGWQZt-bve<vb9n2DQ>Xt$1vZXX!0V#X)#9^@x8fIxaWIX6w*voobb`)6&mpM!2F6C`j9##F;qs$UU>-cz<IYv52q7ND#nHttkBCfG%LH0AUnBQ7B%SDp4-n29{CWXPw5F9wLi)dPb8U+JsCfLM;W^C`Atb2J~)EkFh0iOb>lsBq269D5t03aZc$paF3JRVLm9F4<$)PV<-&5Q*~M5TyC1w;_dD5DHC1Pnl6AV?Yj%dQn`xXWkiDa?k;y>*gVS2IGCbKc`^>g*O*Es%^XWN@}t_HinDvk#%wl;`S9$}SR%M#BX^Ur=sJCl@*&PIM6fWpo<VqPA?-|MCXYCq2i{;CWOQukpc0fbiEGE(O=hQDIxX!ig=pJt>J&mb`-*F=+aJE9V)kJ@#c%t&M_gc5}v>UeC30Qj*?B*xjfJRn0%?7a@!rDteCbgerZl@j}As!8Nc=2UuA`QO{i`TiT)wG>~7(CtIpnB=7x=fOiyS`+vIThAldO44k|2p*<8z=_C^AH|(%ganyESw=?_@9T2`26@CJ7@*);?Q;T4go<)!d=4nVwqfq7j(r5k~PN%4!r0qK`LTAxT(9sJ}o6qW~3MOK<3jCdGVLihT0Ulvp^x+o?M#CpRZSfn1QPxLM<G#)Jridn;P0#=%Y(R6uz0i28wcHx5gp2ax{})Y6@r-L5N;ze>yCD}r4`R(kyPmm!@uHXi%u66-_8>+865~O>aHmp^MRb)b*%EFrz!pH{h@sqvnXp2S%E-k(@U{Mf%@*%s>j;pnO{=_y{L68r2G2v8ooS2nDbvA8d@{^R6^|0pPU>XQQE?2g2wRTr9|4Q_M#_;Xb@Ihn<6(W;&4l;WZ1^{n{>snTq+al{&-L0(FJ~b}e<^EXr8Fo~I><n^H)yBJKFJz|ftWhNH~vCSho|S#1oQ34$JPG#kEVJ1%NhrR2-q^S5m+h^;cRfqs>>y4012NjiMHbULO1xg4cD6^d@tfq3{(lyytlhei&_xHNsC6O^7i5GED1l$7(-BjW3(?`#hR_pcHKdPng7jYrhioa2b;I(ORChHEhNf#u6poEa99oih|*A&JDZ2n+guX7A|)dAZw_NBPQdAstHjUfNY3LU<I2}mpbWIvbcU2!&tVFVGRw`Fx+3xvp;bl0<jVRc4ofYXI#)RjF?|l8Ipg$HZ~McKoB7JwS-bC)mRerMZsD<f45aBt2QE4qvVH(4$VGBOoP)jYQ9h){V6C*-&q8}fqR$aHh{Pt>*-DGdn$EoDh^S(aC$l1L*G7GMy-oBd$x>5<08za)>CfbP=dJm)6+4X1T?Ua*ZX6*wuu9}AN21z=M3D^xX1TRq%zj|?cupJP3zWROuRIk>ushAL5AxR4ilWd+f~wMeNfn*nQbHJyG5sw3lJ@G%VkbGzzUJX4mP^TB6B26cVN5<u(l$ZRtcDf46x#LZBP~0qXImJ;gmoFtsOrOYA}0k=sRSF(aD!-;gR~8m;^DWjTRtBJjkIv2hNSX1CvZL*6d%Y2Zp}4BHf_m~zy7$O$wxizFvs(XIs@qr7mckq3*>odyhvc$$QDg{QrC%~WhuyX2fBXSQ?<8yQX|vQ-fh!?YU_IAmSSkc@n(k!VEE!uZi$;O5hm(~-UotV)>(iK@oGGFPde$+2aSj48V@UhNeAeSCZ*Q0`>eCMf6kZ&3=wc?&|D~xhD9Yq@C892*uT*D8nPk`*pw3Dh}I1Ib2_*@Oq6FnvK^h2+7~RCCr7<5;A^flpp5)YF#@x*6NyUBbS0;Nj&f9Aa7OI&u++2WW?X|A<Q+#{WFsA!`YdZEE{A*M8;V(u+03MxNhUUCtpaU9467tSVj5X%n>~{$kJSm9uQ7rcME9`xnG+mB9`iDfka<OBxV}K%h#>}YH|e8$H|eygqz2UVC))ZRwG$MAIm!!S>inV`r&Qr!wYvIf<T%o|<Z8hGL<?lYZF9Neyc#{|;LtkjC!)%(6*0dp3+XZDjf)_JR>oodVA}YhHAp^<ksiZC6+^+GUA0_gI=PYkisw;{Yjt|SmV9#t!PXE^ao-^hZGLmpr}w>kKw4@6qI^Nm77eWjwgbArrKgs6*!5eb?6<@mhpg61Li3R4xR=i`kyqSC3S1Q|$?(syhU!L;vs-VOfJ+(g(|l;6Ppn3Q?`$o5S15Q3TH51ZeP9~TH*E$VXlyG~EA!T#tx&m;S<egfUMp1BBI8hKp?Y1A(FHA(Fy0cAHi4QI@^k6$a0Ows8b<-cM{kac^PSlFEH*8eA|0|m3MSJD5LXG}IY}9s&sG&vN&N=i!<JTh<o>LHCYGW`GxOKW*<oLWQS{-T`yXvU1h#xiPL$*2ZEz?|ql8F$86(D-UE*6$E?9h+$twVPx~}P9uPWn_9!kPl@fDw<>dKInXtM3?%iRaILI)NO<NxD8ReQ492}MR?@m1f_g(rCm-9hK7vWH#~)mpt%gvb6N-V4Vf9rsO-_sJPcbH2=|FJ^KaoW(bkwx9%96VBC*Bj7+o3f<4@ObZUAhVY1)3B_XHq%=`Q6kz*>=G4Q%c)#GcwF2gmpfyt+wVRwVS>z5&l+nW}LrvW?OoMTzo@x-(fB&xbHQU2MwVZ&SvUMtqup$eNpseoAmFPF<6k(b%xT)BZ!dbk#r`1&5U?9{9M7p~wIM3VAb@)}Yhu84ymN)*2{&R0SoeJGsSz}BT@csU1j4yNOijij#2~JFjhYIU@iFJGDxu*_fCh(<|089E)0ev}-oFD)073SNsw2j(ftN!Sk7dbF-(=twit8sqLEZUYWDGFv25i$H9%~vf@Ta9qDR<Q}_aixBIbguFTs1LK*H)<yA<-(?k<76>s`HG<J42;a3RfY8?Sd24ukeSNZgKEmi4{e}2O;6TPXndQy^BuIXHN<_u#VN&|XZu)SHYAa<)8LF1IzMss@SiXisU>obvp*ScCnBR}Q^Bd4niWMwUH7riyigxJ=BC($)cNZ3eV&<$xx>r}a3k0};Ms8cv{Bq54Ulpaw}<gSw_+M-*?&OCS?G(XG91w&*}``<LP8RKzjJTdCLB=Odd)H?(FRu7N{u_<i19<@$cJt445@{C;VfrO5azGP5xY}y?81gAL4dPMyr@18(_Ny3`1UoN2(pj6uXEmg!8H0KUx=vI6-MN{>%$e%-F<Xz&}UxZzNm0o3fisvb}O=Q{NSptmQp&gd$&RoiMhZf37umg9yZn*V|)s#*M~~~5AM=f8l#kr1jc}TV2#?aPFZU6TOZ-zL>$@daky|OO6vw1AK}`P$T4!F79bnWf1WJEHxrg{MlT}$Cf&5+@J3CbUsE_JJEJMv+X7-JWY;WKWj1t8yex$kO<->s^33&6?2s-CsNLMZIMqm*?jh_VWyz&Ss?ri^=&S46d95>(=^5rr3gD>Z<{JbLHKe_BL1%U(fN#`}qhq5m%kSB0<Vbx$`}u)2kMFUmzeCzV&o!iauBJKUMyVP&K2|ys)C`qLmHlvqZk+S3M4?d6t6G_mi&kE>#y2ak{#xk8%4>N?>{gD_Xtdt!j2smRR+xJPq`dYlgRs0#0{bhk*J5b0y2<O<ppMc<9IutvQ@`>`J*o8N6QR|6OF;}VYy2;?^Xf_B(D7BTVVqa5b|_;=A@iysa9*vtTWrKCEP&RPq@ILLaV=?T+_#=w`IPF7fpvYKP-q>wDB6tgx<4F0=mf`I*-A|P_DdR)teCS-<fOREWHX3H3Ct(JwrPT(Rpxe%<zg~dc$cVfQE-!EfUansJ)BgeQ)Ot9r<3<X5k=-OSUaB&Sm@|OnT5j;g^|F4;xpMk2{5Ugg%Lqps}6`$Q<**&n2Iq7Vy(fKc5qlWn9sX^eXxMn<LNctN~lZRN-^jvs+b^FT80|pN0N$qx9LrVuKsiOXjLxjB|Ei%`^`mA;ij5ZvWmp5p=kh6r%@%Y=l}*H5v(qWb#8Dy&*^^gE6})4J8nf~YpbbG07o#Q6Yxy@4kZxC-sUdKNIV?@2RHX2mmRnuPvAW_NsJs`)hbIy79{E^|1b6RLWF;*yFu;=a+Y79=A`RCC#-OS)B?}nT8d-6c6BS{l<FXk;*+8f2+Y)q>0>otkh|59X~#|qccnR{fc8C?AMC`UB0jBRuVO_Xe@~<foyD8h6la_thv<XJb<Ul-j|JsaAMI8cQhqQ1>yx6d!gK%glb^1SDzf@#0{`(ZVCU~(_0C!i+)er?5htiP_!8xx?ecdRyTyi1=|@&>75w13?V-8~wU^QNtO}T5B}w+tAn?H=OF}U-L>*XDWuPwP?Awt{D<&qYS;MB6^FHXqro3yq?`|-a8s0tCSAW+>B+oD5t1KC{N=;qIcyDn{NcStjzO2k{o2B^7SLF9GHr*PMsu9OJfJ2W_727i7VHaq?5y9uqDnyi<YcvgX*haI^0LWf1G|FF?w6raG_e(v7h!YPx-|i0MQjp>T;K`>^(D!Tdif#;E-o*&5^K6VPG(iws9em*ddIFu+T+dk#13dq`s(BhaZuN{3DF-1N#<oSU<^7@wG(`0^N;;-F%G!5VYd?m`s)_zG21HqRA7OIv7nx?+4^9k$U_NcA#O@b8QO~xlhkaQNc&FqvmE$=0`L?updWzkY*eE{Vf5X&D&NSbF)&D4qrB2WG24AdI3&Ce#5rDG*Lg)ssq7NM(<sK8T^*8cKm)k)E=NX-LPh(&rTQ4hEjeoFZqb9G|!Nr<17fQV8$)u4d_5ye^na0DJH!ovac5#KkyGthCA5RJgBfQEYiI^~`%2^~Id7VL4ub4W5slhGW{NIq-2~L=E&D27uM~|>^U@}1=CyTJbv^bEw!4jisdn{1^{k+X^)C?2uP^VD54;WuBcj8zrdidAqWgR-wOz2j3CW4^@RH&Y`T|r~(OvWN@z|1(cGbAv#n^rGn{+lh>P28)$A}&`~PmT+1S;1KwP;Ak%Gbes^9Ml`L&|F*M#$`=lqenUquG6t0w8+erkwqnRyUx3yBcvtS(`C4FqMi8PGC2~SWF(`~hagd|uM$UO8?#X{b_{5U3Djmlo9lyp0H`y8*6TYmxcq$5wvhMgFHH{y9S{k*f5mV@+6f3c*guROjuRrll%8&iD!RV(=Z&RoETY$#{n1u48hlKD_EvgjowchLL28^E?j9zG4DM4K-<rAG=V`SRsLoF6Ck!Yi4`!l61pjPnp7jp)Pl{7;y`3?2i8KNIv^mu}cS6insK=czs4#&gN!?UqCAH@F8GuxAlU&Lq>=wD^zo%Ru;MkaxU%cd(=er+^7RQ^Ljw(9nV9H(II*i0bTrywQPtI2}c#!XvjIU@=1Xl+CuG$s0yOE+{Hf(g;E2vvnU&}xAXK#66tC#NweJK{9sDEAWV&W)nf3M^t2MJ5GPrQJv+iZEp^du_}d0ppH0cQ3n2d0yOWtuH-Dy0<U(!`sqU=Q7(dW8w@&R+3M!MyU~_+Bt5@zd;)LKA|oZW7j!wNm!oxp#!A7LzIq5C5wK9E6zcHKd-gIQC6+(RUQK&hw0$!-pbm3wrTflA}jU^DHwi940eORLR9p8`7RV^9~4^5deWmBw&q&^NQYGu11^k8O?n(KO*hIGbitn+Ry(Dijs07Wc-!OpIT!`OJH7d88S<t>YW<sSj$E5-dRw9NEQVEH3U_^<b^qSNoB;k-ekK&gBY}J!<rdi#}is5U}t?`gY4;DLmbxA3>2M<<(ssOu!c*0b6_Q2l{x=_zWXnmavj(57T7sHf@0Q@S(5V1GX(4QCl`U!ggLclpsp>tbg+8JdT<Y$YNm%uo!CT&PNxfiWO_mjH%>u2r=3&b({Sw{myL0hX^bn7lj{^$tdBJ^gM!gKYqQGQB6Ck_x{yZV1~OoHw!tjabnt+iP$4g^w2oBMIdqef@uC>hrx(0dV)OIwI&i$s>e-Xl_gZ(bHm=f|q6m=D?VINc?lXS1$VFW)17itaY1aX{$1mM_A*J4Ws+MPzu##YjEzI4S#+WGVeywtVBqb+8S2G4<0M;@sj6-xC!P_W{OIuP?m~0Y}8yfKqDeq_U-7enFJ9ZaPaXd@ZuIixyGdmnk)c<Z4(dx~9A&Jz6JONXq{i?c`(HgJ~8|{sIwjlNPLy90U*~A1gX{bIh`z|dPJ{qj3hE7Qq><@gxorN;JoX$|RyU)I4D@`_fKFVqpSBQTc&VTeEKf<Ety9bm}TY5s`q*RVJ-0QXmPUX*CiJA-~P|<ffpZih75!+lV-CBNT!^C~Dc#@w5`FdPa{$b5Vfl9Af=u{8a{AYWrLKA$Vh{BRP@5pf;p=^f0lEH%8lJF)PQ|Et?mte|o?j{*659~RqZjQIkjJh_YXouZ)HuV9zh;Sz~b+Licru%c;j+|dUZ#3}?URbo91rO_HvcG9Qxlk-|6ayV?Ui69CWIcU<kOVz}1qxH1t6RRJev7Rm)f^Cef{=LAy2zo<z?BnQ`)H-24VB2L6e$lm6|8V_3Z@SXN(T=oV5!!DxasfxDddTK8dG~(UJSTCrXaN_FqMa|VZ{~c7mV}yh3>vYz<h3_+g`F@ex&gS{h3I|Wvt9W#khL?eO++iyN)()rbK)w&L{tGsQ>Fpj}$ja;QT{qNjHPQ`$8b~Xk@++_R}5JHRMrpo+Zx`tC-6Ia-fKlia2tlSk_yXgnF%tL|<!4YGmW4qs9#se4D)*XJcflds9*|gSQ&E8LgRU&R9)(Ed#!iEoYpRRKo~+W>sUhHBCuC*KwO<C1@ntwL#^9`W0!)843KjGwb>%`KrYN++xn6YC=A6xSqH-$01*6zptiM?0*J)wcMhQ67G^{&DjUU&cyO7aPRh!?4z8_YV%yq^qssjvk5msgohRz!cthqUp7&A*rC)|CF;U)OuAS$A{rZJivI{?u_oO?wA@<mj*N$MKbNhR<&H=nRBm}5R^WEsJ!nFHsBy|qMxWU<G96H_CmPF=y>nS(eOWB2)Jj&zZ^V?L!&^!Xsz+NQ<W)0zrk?cv3*GnO@+<qk-0bPv`B`GiKT}-U2dkCQ^~L-chi3ETNx9XjhDxwb&*s3?TWowVg4Sg*<G7$xCePM5FVxhq07JjhVs>A)fRO~CuOUAh;y9E>Ii-t?()Ba*%W(P8A;(#CA_-ZEq0p%UcMh3%a>zWN=8e@p>GY&2Tx1_pniRapdUQ{v>&&2$I>*+5YpYQrt|of*IGo$9gl(^;t;@V5zf|O!-0|5GzRQ^5LR|RVWv6t9fs;`4YptPf;Hg)w#-_YxPNr2&FL-M5#Ayldz!O9c=ka8>CY@ib2D*~u&8@ar+x&q>&+eICd$v|!?KwlK1qf73zCMC~8kg)-@B%GH@?=T=LAVu_dX%Rqk#70*4;|YMBB25xKK(lsit{3fqaDJ6;6CPKfJ8(a&sHARGLk<v#@4XASMe>9Qap>Vl=!$~r^b@rgZjBGVyK8rSW}riK!%U*DatLy1Ii92Y<p&j$d=xxKKSLwXxNOPc9hafv&D;!hmI1>CDpM_dZNbTSP~`A53j#uIh2(j!Pa*&h$w)<IQuxdbVp8JXK72`=;zaiaBeP#71W*23LyJ~&CVw1)09gzfZj^`jPvFAbH8?YA)+?@3OhhiQq@11BRrbh2O*3M`+_XZQuF_8=7883XE$f`SNYy?fksLPuPqW*x<|y%q^VohrK6y}ae7T$*{qZl`+qESw)UYvY~funBqI=>2?iFcNtWt4_PWuvS>!=xJoxX`a2Di|D|URVQzyw%fLH-X+U9l=&Z&LPV&M~)!Z_?-XjW^V6kien<|6<pQxS^C{As4ZGbKz%om>(OhE@6eeN+u?Vj@^gmL?uOop(%uj7db5tOJe{trU+x0s#p4EdFJ0n}&_rzLU@=rh9jy8*_g*w|h7>Bvs-z2XAB$c=}&MP$Q<!rbWG59YfVOvZCNB?O(Zx#Z>=BRY&SXr?j+!0rTVm@Qrn+2OCpbdB6gc03d=1kS`?5L9E~l<qan}o~qQT-pp6>vW54E8)!S`!VXL%KxPm)bC2iLht)GuTa1oj$ImXxPiqL0OBo>maXjoczd8MKRUlBne1V3^;Kio#1BI#`<a?yzCWK-J3$q-K$jfPAGT4rB3`;7KX@$f>{2>l%hB0TtxGech+>0Y%zPMtE7iq`xiaK2pHs(u~FOrU7Dmc%lSsWIXdm+nfO~4GbeW*W%gbRD*I_?iz*@<zjsiTa&q5q9QFv!J~wKpIg@AVDtD*0bU(&JUMIXKuLv~|u9Hc4@lZO%^ZpUXz}r}8Y5NP=iah^J0hE1vOeekC4?f}ts49JI2FZUimYlP@TZ9*m`ACWa5hattC<3O&WDn02DY-q(!*U!AZ&>PdM4r!^%>_sEsO1G2J(Z^{G219QggF_QiALT=sX>$-^63G^Crip8mELd{Dync8q=o}s!L>x{Vl%iX*lF>b43xPAC>#*Z|KTVu(w#Z#^kW)+nAH4)hGKj0>__9r)9A!@PDL-|woJ)tK|e<og-HJiQipP;=&4|R@9&w)1~Ffz@~gz$7j<+dkZZg${IyN24x@b!@otRBjO9|Crhj_Unm`R!*n^FUsCXhSsdsx<Add6!nnSS<KFat5h{qpJgcwPo;a<%N_}&%BzDcYx-}%j7(r@^<wbLCe9E8YgTZc&4fkz;9@&aG-^Z6a(aHb{TSoODYkNsUlP@Wd%^;qSipc&30B7;e29id3->V5P$W+;dW{ouGcN}bVn5i8%trtbu#h|h{a@Z_E^0T5Z&ds=v6r79f+dn&!P^AM9!Ea*_r?|Lw+kJQ{-!`;W;!?jlgJ60w7yA?QiJo<ym8QB+f!=ce8ASQGtz&k?Nva5biS_quCE=7c+^EGy}!y4P7C+j@ZD#N5ad>bn0)pFUO&M!WN3OavHDb9R~A)w)@FMHqNfbx3y=;Yo=_2jORKj*TQYk>`~LXuiaYkq;zq&kWi%)sYFsLu(-5XN}P`KvXiKe&qyy^%?}_8;FYMe)gUT&b`qR!GtQY!Vhv?hSwjufdZfmWz$0Q^%$ti&y#bQVkN`t+VVHTLsm&d9yN6@9KAZpz@nNx1^r;IT^`nK*YPUr%(q{)P$cQ<<Xh)#ymf)?nXrec0Fgf@YCWqEMt#syW85EUeL!BnUq=7Qk;9SM(vbG}se61uM@Uv!#7tq*f-od#8O*3GD#v0B}5kLuXgE0QC%~=Z<#0*Z3VTD#u99C4@BPNk(LQH*8N!`=~4pb<IybM5UB?JPk`0PllFk9P{gSLir4r(hvefVi$4*($gmF-eAt*q%?Ej@TPRc6W2tly4v%8+<%Gj^H9r<ydJ&eftGxu1p0q7)_e)#7_V(?2d<LXt#<v(L9Q_=Tl{j8*D$Qwo6e<V`;})AjxCez}Z8FB88X>K^7GQz5NATEMw<%>qyc7)iRUZ&5#BuG!$XC{5;?E)IG?L-{A^PXQ*1y^<u$?LfMYrjpH9yQ45%9KK40SVhbw>_s=TMsM4gK~jU4z`(B_STB>eI3LdYRO>Sur%K2t!}NKJZivby*^xM(a5^#w%~eK&)X~c==KDCUUNYt&_WDfX!hb1PcQ^QH#C~b0hEWgaU!5+H32C)a#c=)*X3e9xuu#7;W$X`a<IIIt=FF0rWXfds+&9bNJ~dXeE<O1@U(UTGaLP$+l8ef{At9*V-jCUgL5JlXts49MC{<d+d4YEgI4V>=!9T$9hf-XVu5};gx()tIliL~+G&R5_OWgG{W7x&!+Io@{^x{f_!~b+-_f|2@R8$9bg;Fb|P#7MYdC6P?QDX^@-8ebJ4-D8`M_m;+NQd87ZdvHg{yz3ZuRG!z0vzUCZHfv&l9}^4b=vY#mnIkI4pgS{nni-~Z)1B(%{I$>9bD&o&4AnasOs|J8RqOr6;BLIut=<H3@JfQk#WqeG=+YPisWh9hD&ycEPe*W)q=3F$E&|7=2t0_DF_*LZ_5fp0`4!iZzZ^=8p1aF{M$UQ*SOgoKNvB$cl<EX)*kc$CI4%+Nv|1`X#1DS^!%Fx=;f)n&nv78ui)^;X9+0FXj8-zIZ0)-F-cg`L<Iq?;os@i@S}ccb|Lrh`hEgiMRll{r};$)M@RG3|J%yG)u37;C^F6&Eo6l<EU?}>&3=lv*Irnd9F|FHUvIC6-+@#je5!u}@<?~EFFB&4-k9HJaeT6>B>OMuS>As_If&)?7yZJYI0tmZP;tOY35d#E9Jw?^V!<Ri=u5BBZb)E`>{$iYt<cPsHm+~}K#|1>eFGr|@N0dS&o!r8hT3#ThD*t=3^Uus-p5FX$UECRNtPTh(~A0a>F{WoSoj|f_6NntuJ^j;dSTi(F&9fjw85HG4q!NPW>ERWiIxf4D}y$_3d{Jb5fia#f$D%`?~ya{N5;V_dxTLIBFHw@z`N`UyfHx0l(h^)V$GYZ`74}xyB};$?>47#RDD!V9Ti9wQnZ*9kh43sF`c4Cv_rMu`sk12-ux0UEA9LlicLhv9D^XwCEr*h15}Y%X*lgbh$$*HEKWo6X>VB?^RwT;$~6pGNcin_fKz6}2!|n(TO~P=p{5?e{sZi?iQH#d;WhueGly7lr$n4gag+*d;D)Mt+B#(Roo8=y(L(Y83KhK)xgoK%cVibX{i|pBdqA`r228=W0L0@DI_E#MaDs>@A>eTos)T#`2una(<7FdiN&C{gV6**w<GtY1GM0uoC$+r%_nD7W_V};ZoJI0hLEZNfK384HFyc&`H9%s3K^kRQh%e$0UrW7&P|YsBkFl^#iRw>O16I>4SCmz<zO$BfM8S$MCorSKAN7{ffK5J#k1wJD^QlL2r3_3c2ao7h6Nd3WrK<7=m6-F=vtUAS*Kg7~J3$LyXb0zwS#M9gcxvf%@Xvu$)=S-|#lOGQVMTzpwA^rd!jROV3>eJrSWG8Gi<6kt$ETD2^s7Y*hMJuhZ6z2hb<P!n@0Oj4Sk2z`vaA8j+G!GuLZp^*-MmFTC%HlU*;YO7yrfK=#)E7WegcQ1cDy`>L$AC$(dH;8Iu$Ylq-?WyM4|$WaTg8s4bGzGj@KEwvr4=ZOUTA<Wl;4Md6*5!89e)2yP~mv5qcvZ&W)*XhC53SEZIKCQ8ACC_m~hMT6M4l0{5jIm3541yE$WQqN~*_jA(IC&8}+)8AmFk)i)Ue#+HK;nJCjpy7RtC1%G&b-|4N(5;aU$Q!KDX$G0PIvNkCpSsi+t6vpUxN+2Z}_gRdar=6MO5pGusG0pA*i2SggAfJ*4W&aVD67ZEhz!H}92k%_mOI=2R_nGpu1pz6nym`E#uGf4MUw!2o*}JAGaPX<g3BC*Jn<8WmlDBJ!=%(#0Z^UP+F`ItrIR)qwr&q&d)Y_?xFiF_jY_1@zcd@NzBX!Q#3j>ETB81LNt_*)f42^V5*tyx;(Rn<3`V#Djz_K443r!SrN=d6-+=ogEi=Rf`{P=tXV{pOT<>iCx#^>>f;~J6eN{aTaM>}`R)eY`Zt(35EPt^I8kws{L#2+Z2mq$1ymaF_`Dem2;f8oVIE|!7>1T3>d#7@%)PZ=6R!uSp)Uv}G~$XPQZp*ajvG}NmcwKk#t8wvc^^B+eN)!~`CQ%l!L8>{)TIkIIP0fGX85E+mbrL$4yAERF>Se2L-P&|p0t5fiFg&yok+Ro~gih*a7qWx<{_rJ<7XqLdB){7sXV-MKCWe1^SLSZ4=)2}Ql1ocVRq|nU1LJykjx5ZM%Czi-@IO2DJfWI!Or}<-iol`GN1j@+jD^iB=){}WMX-Xw3=<8>Tmz=C1c+BjSl5Y$HrZmc>d(JV1J!@Ng4Fq27B+a`Rc@L~yBf^`SExM~xYjN?SU6oq*A9<zZ!4p`eFl^6->iC~+KHiKTmA~B7CN7v2keAg7D$pQR4yyb@Ja;66ZrUGkM#ZF|))aKJ><tc09&E=e_6|EL1@pqMF*pFG*QodAn0)onHv{X9($F2Yf?}%twMG6m5v7jO`A0N?_`82z_#!{Y`<(HBAv;xzd4po21ee8q4cDKT;}7}xVWNYJPC?US{kfT3<d7l+zY_+it5aV&Ox2|P?zFkRZbDU=C9EX4K1tWwx%7?(cR68TMIgD;rj5xtp?PEECdeH-)!Q1mYAwqzu~~fzmIx(kxO8??z#&xpc4~ERhD?!A2wk12^_sNn)t*SmFTs~){DjVtjfN?9KGKGKj8pvg^BoUr^r{zQVqj$eoAa!#YxU!=B#uZ1=uO8a)oAD=awy5=(tI?YD!d?vUrZ0$vA}0NvT=bZB9XY7_c<$;3`B|Z=T!gWOknF+<vi1#BE?P|gpyd4u4A%&rj_3zV)o)%5~<*%H(#Z@iumd=?oW<OFm=abHc;h8cNz4*C{JW=3|>j1Q@?<`hN3v&DuSslQmPf8Z05l>`>Um!$x!|FKwJXBTAq_B0a>u2E|`=+_Om2mwAB`E8E_LGT4ysZu}*UYMPG}gL%r^Uslhs-S1Y<!k2q6K4;8jCRA^oFLhH3qBMw9&kLcTJxtN)RsVr1{QUxS3ec#EWp4ilvFRT2!^p*}E@uv00+s!Qf>125atDxDnMviYjO0j{9eSC4cvPe}=6?PQVsUxRLh{Soui)N$I`YO$JgtkY0?Ei=_FZ`3OgTF*O{4kSp6E~)bHgm2DTN^_Q!DfYnvGK-&k4leQRWvmWiX7po)5Vyvts8*>l=W8Hj6uKi+ZRR`j=n`^c@p@S{aOU=l7$}GvGDzm|KQAi23-*Ns_iHmOra`0v{h#U27gW0I3Y&q8VZnL32P3#C)Ic%m$0fKAJXjoFJYCBDwazR#Ov~xI;?>L;0d}u{iD^w%A=Nw9oZr_ebp{fT(P0+Yk^n#jCv}<{Pjwt^282}uJHT+kp+izffipnmXa<KwX|0<6TH|PB)+ih)Qrq{p;uZbaLAFAm;FH4h8h^!!C*vZ0%CtI3!RRoWHu2geOX-y3u#{06HrkA&8Q8%F*x^PQ>I%5{8kH59y6=OuLOIWAplg0E&%fM$|2~hMvZ3qF1uC5)$L$kr}AL)&QGh{ibL%BK;vnOdet4^K&`XW2@T8p1)LPC3#C{bsev@Ui9y1ak9=xKM3&%vpuP)EFIlqZiy!tLu~uQ6zFdR&_PO%?Oz&@MVl{5KV}#5d(M%d{QxC0p$v<f&A8E<?++@78e!(GR)*O&6Y5tzS_b}6Q{8Wy--T-D`2CVxRbB=t}!K0m~NWeL#457vf5df_fecymgq*;Ch#D{6wqmc-lIW$}E-B-PT`z*eaKLShX3Co&hZ(p%CWb7)O1D=_f0=Wre*djg=Q7H3NV7j)&G-~hy;2oc#uLcl1F6?GG%XvXW39Tsw(@L-Ngnfj|b}~j>2fqU%*t=9DGPzZ{p+}L-szGmEJi?8F3LMvNs0$A(6p`ah@TtwyUm%?0e1~!=T``3BfZ@I|&e`Q~NRZQBH<JGqyun?D)n~60w?rO(f&QY4Ui5e<tUPfuU7Tw@#breocJ*Ij)VX+h;d5jim%A}Z;hR*{#nkbYgoDf^@<H@6{#Mn}kS<4G!sAwPK)Hk4(7Vy#zA1OKI_UL0*31j6)lK%EZ8&menZhdKEe%hk-S((N6THa#Dxmhtsb3lBkvFItlV-dtQ6s#*t@Krq$kMAim~2H1v~vbquM(l`1h0;0XK*baYedicuL#A{NiZ624ydasjf|QY7Q)-BH9?*I6O){OFB+EUI+g)N9@qZ}hLmNb&0cPkki8AmDs3wMoSvwEVA@e_4W?!EIsUxdDEBjMjSUlPbQe%McPr<FC&>kXexWfGYdyq@D)kZ^`A>jVaJ1$o*xHah;3y?$vhqNbjJ9B>x;*9UP<BuC|G6%wWwI_!><R_7wE;=9PpA;=Fe*ia$k6%fZI#!8^nd)yjzT=_GI%dkMIrz?rduaX3v@fjO4A<b7wNpZun!laXh+~^8wO3qQJ{dvF@SMGL=2Sc1o?An9yl(X<68Q>obMYcf@suJMnzLjs8w089Com@7UN@TO;zVPyELvfSoAT%+}Tvu@&2<aOSPr``j&P8MA@+^MS99!B>Gx`_4$*Y^0U<np~A5gS40pOn14P|Wv>D)Mn|@+(n2>TA_dwCs-HGHYHCrWn>@gG$BbLwl8@B)Q~f60i3OzQoj8)5vF&8s$k9P(0`$s_fPw2O;7b?C58_(^myEC0H=x=oQ2l6GBVC`IG537LxpfWjMX4P8uUs9jA)AxtB}qcfCPx*mG#F33D{_Cf3b1PD13klM;ubOWdCeONYmK$fonz^ZC3L&v$2c-4QVJ)<e&%HoXpDiIoT{eeoi3hShcG?H(F6I1UX-5x(VmOa!boZ`vpT>!97-~-^&O~4K4A1E-vNW#gzF&#Kr*i#aTzRk@OC{}c>qcPgn#oE#_r!Y`e!ieSYU|KX#MT!Fcl~v%lPB%1PLK3Y`Of6^|&i{L(iTv?z%eG6|Rp6a8nb(lgu06WjHD+5NDu|_=QD4O367tK?x-ofaXoAj`JkS<zOJrCs^8}=$q0$V;VgmOw?>&(f*rPlC8W(1@G3fpGDpJ*P2sCAxhdI0z6kU{Lj@cxFHezA=EKcn(UF;q7E<0{P|<ci}}9k;i#;sW1h6yC{Emv7^~g)Gv$7hKme?dN*@MojfC34E}m8!0BqVT8Egp4>JDf_<c1#@`^B*83~T0OvWoBs2-2m~c!rQB(EMiHPe3<PKmrm_odhDEn5UFq7tI_%s~1v$yOQ@hIPOe|8X4mi=}ZZ|qWe<mo_Wpu9if5w3ZaFVlyuf=BT8_xU75(783p_RG71R9pop#V{hx>}AWBW5Dx1g_PBO`eI<bp&1XIK=Qx&q$a@tz>=qT>w?1K-j%uMCA=<QOKZWZZSNemDIAqcj^c(?3{UfeFHt>)9>UzLsO8fL>bapTI=r^To5G+Szv<ea5eng~0x#HZT5DCZ2@7)xqr^XD_kGb$>~+O=k6b9%V{=(r~iz6g21(71+x+M~Ou;&LQ5s0?VcW`v1;H(01o`R@=+lyVoAgClhT$}Q~J{EZm^`uU*X?laLqbivWZYCK3{$0Dr}0^CSzC%DftKhGWo&Xq9QImo8+U@C-I_B06XL4qFd?isdCzI^nUw!o^q%wZsmq$taW{rlUj>am_s3Oc~yCA8)=)IW`4K1|<GiTMb0qOW2&0@#P~L-L9#d>cHplkZHk`{{HO7W;|xCIGvSx>{<oi}yyg=A3AtGH(Nm*;j9`0nstqTlE@?F_$f*y{FBIKnk6ckMI@nVpz<4p~bG8ogi9`FexUZ1qnFZ8;~0g?nOb0*QgfD%HTz?uv)a%9BwtQTJ+{Pn{U-(lhE%Nit)6IQf<LiP5HQF`W^rRPCB7H#J?rOlL5J1ou;u>g{TL$P_j*{>)jLJTXJ(F_=qo0eu@UIG$osRY_8e>OLQeLypeHbbTxG8Y={nVy3jzmA);N%;;lFFsd6BZ1ZN^sQgf|#4N?c5|Azxq@_$9R_8daKEdizD5j1`|@WsU-M5SFg(;eY;Avs}}P==?FQfmLGan*S47IAk@Mw0Op@=jb5?e2mC<Ira0sc}g%6Zrw_SqNX#XPX!xr!6<b^l(F&rE2|6rV(jOY`zL*wMEp@U4ab`nk}%cNUj2Ehi&b@=9cOnff1W}cBpHH52Q}J4b)!yQ}(1@?!=l;5;aUlL<4ihEf*5U;2LlZqZCt&f)x(8MkPHUTAcqEo)ssQx4!WxH%%{S)Pm(++J9oHK~j?FhXerB^6t$)NisiNR!QZ42YD!FPk9?1nTci^yU9}Kl&NP}AKiuVcQ+iUl}4F`UAU{((}Yxu*ENCH*Ei|4`DaZxT&Q3P(_RqL`&z;0Wi>E)=(Ll}yKFx~o2-1Qm-<Jj;13e=uhL`fiXs!JwDEj`%6?qxfqx@o6rIFZzr7O>Dx<xWJkhSq$CmOFusm=jS|wXy%wDUC_XG2lBy`4*M}K5T|3jX;KLB3<t#*f1NN-UaVIs+$bb$@Kt_&=Dt-)WjC2C3A&hh(d>ek&Vpz`2?7>WVXMH1_un)S;cnLZNJPYHI?_y>Cx(CP9lItSR9`M~w!NTJi?9pC!tS;89#BxW`+1WU!-%N?4=A?7VP8=XDv900ABG)#p#F`k^rYlm<qWcvtF+N4#7+8Pw)f-v+4u_QCsm=$;(i!4KqFY@#o^Cp*XS5!QsmLM<b+bfA6$a74qFv=sZjRUO&J}|r0a!yKINp8@AjiA5koKjQlp32s-id%w(4|UJN*fcgdmPICqQGo=XmVC%0Q5UNlMqkX%TylZA^l6$v33b*3@l&7kC_CgY7d=I~m#s2aR7;20jDNjuxlk1}M`1&ir+|sARw^vYtc07ss<TU6{B?x1KA1{oy_Y!yLg3q))~@CAQw47J>`y1X^Zb;YgH1WWta*?4ze%Ml3hZibaFxgdHMRRroe9VQ35Eb*Fp1FeKw}y%pi_L@6_0E~Z6krLk+u1n@{UmxOL#FJb5)1J|8uve)$Nqh4=<uN8J<Gm`ZFhMuo<e?OS1vfLC?B$Z3lHdh&vLJFNE{l%*R*Fx^9RDhsPnrAiN%T2Ve2=V9T=HPaZ>qy=B&vtAHlAvX7xD&C*YznI!y4rhlg4b4A@!Gz$a8y^9Z0GdUVxwvnj${GG)-MK!vrrAQcq&sOevxH6;x4)>x9J3z~3WPc)4gX|qjw=}u9AwlM`7pT!{VOvs;#9&Q_T1d6h8tx$N)OZmwF0U$f0o!~W%@yG*`EQa*)n_86*%72Bk0o_EPd>=4t1m)oSZ7x<wBPrjvjtP8Hd?K-HQ%3bYX=e=Sa?jMxsAhVeh~ALnu&vd|8FBOq{|dAq=}4$Tql%I;)X8<e4^)wSh~?K)QJr5hDhlQ@c<lg#iXv&+4Sa=kYg%fPx%%FJf&7t2UfTrplZc`Czbf8#+%`kD}Rhhp$pr(C!DZVvqCaHJd7JyBdtH~IfX&)k(>S;L&Pg+4B(}A_Ao1Gg^Vz}C!_A&p(T{?HXeJ+!8c?G(i4Te9^oxk0LA~gQTIIqC5!<v0&7r2H`E7jdEL?vdL$a8k@nAt_;|<jrSWUqH3@tG=wv~`48b{Rlex=B?!cnT0nkS7y2pNVtGaD+(+9(xRacBXT%K_q1B7p`&23^QJWr9pGT_T79)W^bUhkQ`n!~Q(M>{k0jI8A~e-s+yWrA&3M>u^14iHji?5uU)vYgdlzdZKMx_X;e_`!Sai!jil;hr0Y-d*xVmz>^7zM|(YCjDSJICd>VWA~(4n_k5#^g$PPBCjy<pYDPWN=dRQjnz@slEs6!^A*-I@Wx;J>e<aLaZ`)e2@x#5vfK@>I7u;M-L|yOYQfdlE+g<>Pw=35RQGtVaE41yiGS^~V`D@c?kT_qD*djas&9#pSu7$oe;=!T#+yvnE(v~s3BaccNNN+5USBs>%I1>;-YG~ondb1tskb<G5_|A92j;!-*{0#z%VX69vX5zVAme*sG{H*^O|PA_mY|wzO*MK=zb|~PjZ?Eoom`s$OS22dx&fm%V3#&i7>X3pe$E5{dtp!gm?<{ygNYr?RFU$bX1&8ob6*TFv7<HwYg3kCvtb*y%E2WLGhK|YGEpBxJlb2ihkANc=6_RoUrNz{8sKm|Q#hkVJEVKVX%3kG?ckqw!T{<}sO*#72&*}zc#5<2A``K$w{`WM9#Y|Yw#vd>H?X=wNvN%}KqyL|^o+Y#hOt;e=ueMG>4^H23jJ6<Di;s-4$BLYf)i)R3xWn;RxbPuQw`X`21F4|=bnh>RXzyCf20W)QZ-l8R(zNp1?}yy3kHJA2aWA<ipk;hLaZ_b=v?YzbPdadM6&JF&PReV++Ms9GziNPFSej!-xo#%HK+*br=Zfr1v(OGU&MvzTfLXL$McYMKW)No9>mojPwHQd*~`nz)LKR51(_Qc=UeLpk;3Ft2XSda_h;mUh@Es-<aTzt4RumNPEB{BK7I8}K`WAnwe$A-4md_*xNH{pU|~K=#LRQ7O|HZ0fpExD32Eiyl>@SoKf6$cSUHr_3I)BGr!MZ-xRLHaq2wWK(;B=lkgOLTli(O0#$E?>5~t?Yyntx)x=LASo|PSd0Ju>NoRB6PIU)Shg4opfP`lfU<5+&9W)RHgIC`UA%^9ea;>)S*+a6h7Jq%d_sl~o9h6!FmqOkII&NOb_2;4vtEuQJB0hEd0UJil+QDj*g&>QVy6Y)6se<{*hu9EGt_A`v70>|Vbtl!VHj}v54KurJ3mrd|{D#txFkQfef(}K)CL!Nn$GV!Y#&;*M!+&1*v1;(2`WH|6`OhaP={R~q9x7i9~*2hg~A~E~5KTJeJ?3q<;MHCefJDITyQIzcDMD<DmXi6%{Amz7hfo1FRVsTB9Nm$B`1}h>8LO`atL&5nITpeY)a&8U1YU^EbE6}m1yD;*Y9xf!i(x%we{}`7e<B&i47y#zU#X(IxY_+DJ-cw~d>2!f<EiG{W?GR}_l&B%%3yKp6qJc-7yiYs!)-HZGFbhK1L39DPdyHg;w&rlykGNb`hT{&cv4#{09Jt*5Q=oArDlAZA1Ra_x37y8gVn_1?J6bvo6G^_JrAQthcd|+w+?bU$0ZR3ovQ=a3Fhbe#O&>F&OM9?Pjkw`kX2;H<-N5LAYLLL2%?PAJm!wLLD+6@Nl{*v>qO!isjHJC!&qykMYbe)-04B9_JB<OD1W&#koF-V@Z^P)JNz$i(wfmGopt_DAsS^9Q73M{9z9gTi6tylB5JstLf!#_`Stb&(b7-uoNn1QNQDvy>sLn}V;2!f)j@HNrfX1{-p=$gA7E;`D+sJ{8*$N-B#hXgdRMkJ2F<P~eM!IWTahTtZ?CJU7{BJ6a&Npw{7_JVEVPu^E%z4EsqWd=?H25Wh>O?gcYJ=YbCsPInmQzN~<*8Olk=4@%UnuzNY5KZ^6L4RAXxhdS5`SsOjs73G&Ehxzf<N|Xu7MsiRu^%aBZeP1`C;(eGf(lx1G-zoz?I~Me?;m%LnaNXJ0=ZJS7&RX%Zp%tXsj7&8KxRsZtJ45WOFt!39|2NA=B`rvJk-kCU8E?qoB@!y6O2V@-GhI`r=`t29S7zuG?q34x{lhd}+2}Z?W^xTz32YVRGP^Oos`9R{rD@Z%HA?VQLg)Tw62I>k(F+8+jEG?U`n=5O!6iDZxnNWC|_<oGv+hXUHOy!N61-C*w^HA6O@E>Tw!;Z5Xhd>YJGsH}8uxWA})=P>o}Ar+U0SRnYpsoV>)7F6)PB2*954p9VJ(V?AK8zR(#}JOvg%Rg$ZeSPtI>L0R)2kfLzPbc!^Q7Tegv#{M^bVfFjRMxdmKLaI$6&X6UQ4*JJOgYfNFD_jK+b8;Ee!GlS&c(=0nKFgQBv{fHRG{PnUQ*U9ORlgi8;dfuf6loOa$!Rw#d7f5Xs0N6b9PDdlLH)@H7X$KK;?ATtJecbeXTbJ9o?B#B1w#v0BH=HP>^zK6`TWr`cBO*y+i=T?w27$+qM%;7_`oQ%Vc141ar2LxdCS?|VVXFvi^z4ffL%cwG)uW=q48EFYgH@)UYth8Ld9gVaG686t|vdT>Dylxdk+ogi=As#q~o$4!pVX68X2uecTU*?Qu4CX*eyn9j*fcsb?`txn=WR^rmK98j?$VqN2#%p2KZ;`9akP7fky)0E)2r4vGf~98ys>39ujYvn<6zmB&RIIl{Q$Yz(P>wO|CFV>Y`a5M+Gbew15`mH;x+xN6HmMyPE*iM*&M^uqwd<80C61I5J^SyWHflArE@|M)w3n0D*qExF<ZTebi=BRG%nPN)>*zGg4WjY4x34j{rCTwQ*doKlE@ij!q$}S`k%Q_N*;s4S{7${4g)u_HFJ;V!vsc5eQ0!49gWGG=WDXP#?A{Te!JUZPo0Q<BEsCPKanUW!y1mV^DNn411f}r&~(Klov}xfLVtF$m&YYi{DJ}pN*T$a8w(E5z&_9_&M+<ysK2dYI*suY!ys(bH#Ewd#@V^rtBf<;Zn>KA{1Sit=&f#&OlrSSazLegMr}zeVXEswKb+V7p>o*rR+Tf5mKKt1Rnwk6k9Q*qf9Le_xqAQ5vry8JtuP<t1g?;eT07o2E#XWuPWQ~e4%Gq$l#=6f_3L431>!!s?E!gk{vL*fU&3qYqhK4f@voI7)NRJ2j#%7al0C0cQa5f%kLi!?fkmO2P<_$<l>moQ4sr(2J=8h30}WAITd1;2e$5Ef{C35V0ACE0LRN10$;)!8yinkHQlT-_5{HU5GdRta8oHMPC$wD$OuilxNsEG!dV(*r&&ss&=mk%2<pcfBLHR8Q6S+uD;8)3ikEL;>;z+9c_1i|-Q)9<YmOfjHWK$bQb69VH8<(;ZQdBcUxgXfb^Q=h>LoS+^<P58;$#Bq*lrnNjD}nMeE5fh=X^~Lz|WgqplcaWHV+V`WoQqVW>C@GZZ@1uu2cp~Pjn{JTz2=1^Ybn3P1KO6$q<%T4%cbLQdYi~X*oS}S1{9U>Z{4Vl1AY$u}75lE=le3=k<y`N4Q#JILd#Os|+nOs#w)Vnk0}}*3=_=X+H<RGF{MXTiRXU;@rc+Aq=o=bj5_c?6fuIu$DADHJh{<Cn)KdA)a+sxkAZI4tR1$sB2v2wj#cuwu(rbIN+Xma@e^>+oVK)NBEjRHigiu#7IdK(%H>W6Q-)AC1#F4({o2JVK%3Hcbjr=?$M1GsvP1YXI5=Y==4ZG!&xUYWmd<4;<Ty@lJl+I<cgYXm74XN^44~RD=$l{`~!kQ?yM1-Rewi^lAfx#SJd8K|54-2UT!5$;T-5(4w|O$I``|fQeZ{@vsg8muqw*jso??=wSWkkga_BG<cRy(@Ad9q40g?hSdAMmBW^~2%{;HRxlcRl9+)hKANv|I9@!Ya`J2L`(LQ@zCTOA+6N+X4st}U1iyt1RwHVn9F58!j@<rAqo%q<L`K30l=HGmDm;fqUC5i2G>5T!My<#MfL*sHiY7dCps26ewUPO;FMFh!a@?ix_a1w=)SW-^s87$`?JT=uRq0_HCL{QKwUZ+Mn^<+Sm8Z~4ixA3&qiQ4GbBnd77&Dtkl+QZ>OSDGBs<UKT8Whl1MpiF+Ig}oi3wODF$kR2g8P_rNxi^Wr_*S_lQs3TlQ@F)eQ2uQ*mQ*}w9N;Emc_^^{x-6dkW8)9m7Rw_Eu<k-7cAaP)qsVpq{J!K~Y9FDuBqKX=%WI-i>F`&8KaxY`{dXn%gP9Jiuz<=XESxFTI=^q&jsYyWmUFu-z#!nj{-D|s@5%@xN7Gka!?tm8ZJhN-PURl)5*2{e;JLI{uq4EpN5#_<)uv1wPF{x5}Hb+j_H43je?6DZ@sFym@A2NU1`^`$rEN2ijY|X{WV}tbct=^A5xeOC>a4}mEeb@eC=&_+y2jk)niOvPXgH5odmfC{RR!x<rZ*j&neYr}9q77<85Hv7f<LI?BMSZXff>X<_9A)DZB~k!;Glk^=EBl`hf|g4+iJ%D^s)>LoO>l@M^NS6T)fE}qHZkf9<6R!KE+YizZZZVYeQ>V|JLO<>1y|#<eewV{qPIgY@)%_dJ8|!gAW{Kg&g_~|G@!A+bwRGUPkcGuA$8$K1k4-9&Lv(JbowZ6D4H3S)8&=ph?Ru`Pv<+YQzs&(ktw@`6{wXI0cAI>lwrpDZBV7EAI3@-*U?Hy57BD)m0q@?g6aYwuoNy#>}1Rnz?=H{>4F>_E}9f$CYTjuU=Fc`li2P8#~m;Y;IFEj?V$}Hj<Z!*>3-X^^<jeHx|!G9odeb`__y45hMXetf0(l(57jH_a2lK>EZM1)1D|T}x#t@DE$vv{RBz}You+zT_z`J}m_~ut@%m>#t(E;U%Rcwe82C!!#t@FH&OZa-pVj4oCyi}@{r;3RG;;{`jD0>RHA)lFbezkTAq==<gjp)zzVDty-RudlrrdCR&<fdo`tEi=zR!Wk7c!BjKJ1bY{9(@%0F}8iD}$D+`-)~^ev`NG%n6Bk*KX~GC8)MyCVEBvON>`px{OZQ0K;NGgf3}Q@=JM2NhczS6cC9-PF@8Wi__MI!~oQyCR?7rohk%;E&D@^1o3ZC8^<I1b>(D14=&U#P0P$QX`uGQiT|NUN|kE|utr(rP$h5ig|5!`{Z+Mx&#;c33&!*~^6ZdpQTDtfo9f}qzzhC&TYMTc=Y}bNJmU;}Z7z{owtKg8c~kHJ0~$_CYJ(%*!Jv2itXp%zkY5sZ*WNu>+!+8Lj&7PT>W|;@j)da4mUTW>Nq>HngXp_3=l+y6Z?`{AyXv+e5Nb<KD<;CX30#G+jBA$Nz{MF0DeXzWXatA|w-eA^Gpi!w4pyWZ2xP-(Gxl`nI)eGP*Rv&bFFSw1)p@I=0ty-_0KAok_r3b!!?#FjKOJq>o_mUMfvk6kzsRpKc!BTSa07eorOW(rsry#;#IUbV=$=Zz0ny_?SvEt)2!3|rEz_a7lVr90pKVbk8rs$QK*MeKj%`p20Lj#O`ipe`>_+H+B62Dle-~{#5hE?v>}{?LeE=HGCI(|uSPU|$^{dMUu!pTJfB#LKx?ccEE2@iAA0>4uOt-g`v{60!kfvKHnIj?VipL^@bCjN@*SpY?CDF!A?E+UV3E2gIthwSk#%Rp|79rFvnVzG$#l_y1V8Q}Mf-iN}bQ9Mx@@k^iUb&0y+FKzsHDt-QIO!+h5Eic%p$Roq%KuX;48+34hG;L>-@`JqMT1S#XtuWrMpbU=G#1@R6w<3Ej_fHZ2;{u%D&doD0ReeW;TuX{bU95~{JkOapE2UT>fUDe0nSjuN#F|<nT_0wGo1Oj;-jU7fB(&4GQ#5>pS7s6bc5R%g7t<p-`u@K{D^!(>%q<?c<5Z`?=r2tv>ee-YEY4KGgVKYWq#{k&Lraa>`A5D&aet30yQ5_vmLYDxqVlewHwe5q$ZSm&?H%3r8mkO1PVh47H0Rp=#<*dg0sX>N^yh9KeKj?hyQ5}!6I=Y_AZ{Qc|sf}s-B|83gK?^0sClsxP(M?no57z|99Gzp$({20xGoIXCbtHX6o?IAm<ZiUG+f^mJ{R|k;zmOVqsf<qi)sjZ>-R+Yil?Q4p-iiORG;%fr3BH?UtX^OZ1x$;&Ou!X*XgWJ;4UwRCDedbxH&C-cInz1USPAa_wGlu2oIy-F~0T>2rgU|7K+-V`EbYhM&F$jb7@y<6~6AHw}uHbik@lX>~5{$QDWavx-IVNf1N^G|$vy-{z+gvXb14<_<cnOf7EJSIyr3Sh_f!Dy-B7p<C*5zxLhTwvWwh`y6c?WAGh*2y9P&%vDYPL0kwW_R^g_eX{CRHz1znPo9v1YB0QY!`ovgzEvYwKr^Tt#*acdQq_a?QLU!kOW)wzh{q;9=QOeY<Ynzy-VOoNwxYL4L2f6(;e&kZgP|ZeV86~4(Kmg%a|2vWO`A!Xs28via(c1utowy|CId(UYzt<E7{Pph^Q^j!GYZvEuhlic3`Yx))ED`2^W~NOJ)+Ytt*hxC7x)A)<ppm8uG{n|-u9dvwH3HoMu`Em4d+voiAAJl5OoHYBe*755=F#F?fn*A@3PG0KaAnq7W58M3PJdF<R8}wy{RyR@ya&_l8nddrJs6Qe@aI5%-bduIT-MY1cYrRslo$GmXQBJy0|WogpP#{Bn1b6E0Y#g#vSnzNa81vP`pq+0>m^pVn13^I$;F#xo%W{oFF9x-cCRjQFTi&c<5xj4gv69jdog@C@7+8I`ZtQTNQ)a=W2u8UR<#{C?NxkIwGlC9D{dcqSOs5H0fAXa@1-NQyVzUSaPnNMxz;+L;I5Q-bjYs^d4|K>5M*?sUl7P*B73-5xx8|)QfPqJXXULJQmM9G5PK_;^x%!On|n_BL?5oLvh*22A8o|hqEv(2w9+l&BUt;aAq5tk}ks%`Q@kfzp5(Cl>&J&9~Dm{LpbC;@sqCX?4Cg({!81ayf?!ye-d!eU3)`Zhpa8O<iDcsp``vp%@LyG$9YxSFK{XY<r!k2Ea(Lp8f-`>J5Y`L=fry-=;)?$4MSW@U(&P`D_@cg5%N>w8);}!nnh3`yw3~>mkTaK!Va3J7ia(JoWIRxLpfnV#>gq+E(rl9q)3q0LrNze=Gd^*O0eRQ5Qyi3F>I-=k6u$@Tj>M}gRuCKKrE*Yy23y}VTJ^gF?kKCeOp9Wd-8vgmV^jS?T-HJ>sbRk^7>fp4ARicn3fnHm;<DVFUY_@$^z7Zi-~|=UJF4P#UznVn{anXOXFmPf7-#M;$+CEmv?>9N~#*gP6Y5dw&M3owBY?{VW!sb{v$9Fat*$cRIt^~D+vi&RZIFP9}5!h8pz}*c7v)1?5;IcK9_Ob{l0v=iQNZN8>NcxtV792u%qd&hZwv4mL5EKE-nM{Sp>mpOdJGi@}Uny6(mKk>ofaawh^_e_U6KY#6eVqNr%%YZl^IJ5u*c<Or0lHAtd|UEaLtvJmrMvNfu@lSFHgjLoi6Y5Tu-WDNW|*yukP}ZV)uQ52y;4L;NB*W)ik{tAKr$?fnv|aozuAKPgzg!!0=4id7Nw4UYQ0<1(Pn(R6f}4$3<j>#I*SwEW34&>VhRXv=?wg}m;AxyS#q32y!vvV`4;J7b#jTdiWmRm4QNzNTjkyD#4YtTf;m8_t9`E_0)HOhi%PXe5^5heY`9XeP|#VfN5r@JL^4NLfQe-c34d>?9iUUWZ_SKOEI-2>(z#$H=~403e1Oj&_e+G%Z`XTTZNf^PkFd)BF=nppky0$IH2@{Ev9bzomK8kwhGC9R`EH6tcy`wFoU{OdeifHnmOW7$D@}mJ!_){uEMhW05zYjjihRWYkn90Q*CADK?s76f{aFnz6pPGs;LsSz+Xhr^{S`_r<qK7K&a{m{Y_aG7Q)zMxtQp%wc<fm>ZuiJ*cMou+qi>{lz@43`O{cEtPU&FvdN|eAjag=yfY}THWMbkAXbAsDNW9hVP(!e-WL*p(7j)5nfVXXRj$K@J9c2f&F?uJ0bK<pZdtKw(!@*gsG$Vs;={4{Z_6~Mxk7(chSQk-2hTqA6iw_HaRCfB~gV@1YqWtD!GS<cW^=!V3R{x8pyP9bptHKFK+9M)oD<&R}?^s+@Wli!w#gRJ~krOqHVX3T}Ku5fMNuDVx_5o{jRw9scnSa3JDYC^cy<q_Nv(obPll$vs#oNRt1*YHaCq!s)tZvm#kSb^dGdWT<N^j=xs)(Mfqp&pD1C3=B*X%8aLH@$)-p?I(hS&2CI&oP?V9LRlazp+3n`)eT+fQAdsV46uoak$*%3#V%>5+4ud|!sULy)p~HrNgG*pX{0=tC-ZeyVBLfjiIZUJBG-&?lD*do>;zU_!l!F{-{5Ze+1@#GntDY}(>gwztB8ao#rkrFpxt_T=S{Mf;rO9L2NZW83eun;o8{XST@JS=(_xnV$VpHY9F3Fm|Ey%kaXScG<0&T!7ji>!x@~(y<@+b;R3(rojwB9ohxuy_fY)c>t@`HAhF<D2lng_aSt)Dpam_IDR!yS*0o@0=09D@Y5EZ$x@GSF#ur7+*)?_50z;M*@RKj^4K63c5=c3YreYAN^+9#K;T1_iGk{MAQwVi;?PCJ24Z&PQUY%e_WxH$RLiTcA@a%(Q+-5skyk#D6WnUu*lc4Wj14oN8t+M!Xt-)xd+RF!bSo|I>Hx&v@^JJAf5g*k*hNuNS^qP4tOrb2dOY=Y#G9hvnVWba-%4B<Y8A4u-3(;KCE%8M>)m5A3i58otuGd|_KlNdKiE4Mu0`41KH!-dzzvKMu(q^A&)H5Zv<B2>9AgB}VGzit&j9=^y8kR0x_C$$Es$%UEqU-PZCvKwf&hXh<7~NnBKUGf%-TdBp<i#GYW6&_$jOX4b+Ps;NQw#VQt}6bNYbM)}OrrAjaRFai)!v*z(~i1T0*Fv6}65NJ3Rod4)&1EsnmgOmnpclN#q;x7S1`U_N*vwsZ4Ih02p6=_ZvDjlXE42J)8b(#YZFHXxV?Ez)%7w|v5^9r%dIgjapvntkHh1HP(Ibs>5ReBT32!rG$=sv0v$&2))8s7(%qY8Ga(1YTC0;}Xj>;i|WHH&z9k7CNp_X^lA!C%q~nV87(UHi`3#VOz<feb`&F7FCCu$j3q1R9~ma>?tqg=_UN@B<r@EUK70buL*CbRZM~U0z}R2YgD!Ly@f?8J>n@j0F^z0LJQvF)(v;Ak*k)VVdLjGK*H-t9#tluYA_{8J*uX;oaRcXw1qjrIaaCOG-ivUN0heRd93wd;oU<G38-fav9tC9)|F_JbD+Z3hIr;i8<~5R*(NRz>_&JY@7xH1A+qrEAn+=-bA7LIp5yWZ;!F*{BEbbQ~UF+v@a9pwNAFPFIVlOF1vDQApK@rUTVoIMgPjKla}+RP3feSz7N#yIl6Rg3KUeQuf^*D*X5x}k*Gtk!TSf4woT4*wyP!duRr}~J4sS0EF~r>vhq?S5=oLmMnOz4Glxcpm%wQpnP&W@z6s3x!1#3XCaO^-Gt;O;*kGQBBUb^>dG$lE0=2cP-<5jBx0yY*{NaLXgE>lV(+9tIxoI7GpZr2vO%98<s@T*DuXR^GZEWD@4V*Rv+&2p>tDM%=yH=st9rK7mrqato4V1jFE-u2z8*EfXm)U%Q>%NKI^Bn|lX-3X1u9KyK%+qAOvTh}f%B{3*BF2>iH=!IwmptN^TNvU{hQdmvN835RCPfuX42Kv2I5a`8Q*N}AF2fiiP{im?@7PJ-LqoO0y>O5uLI}`vw01gVKW{l*$Y%o0$ys|roC(50Vf}*st&Bwm2}FH%+{a!|7y1>;UDtUo*QsE2fq}7^MDJd6W`k_gPEU{y-M{VWHnEpeJy>Q$R6v@Vt52-TPG7ib#a!I|<sW0Yz;H}k9Oc#$&$<SNTDaqzPMZ{#G1K6|qS-Ji$W$bUBteXbjLb+d5{O8WB$W<)Df4hf&TyU6uqq8+$7o3OrCqmZkS_brf2Zo5f3jQVk6_gi*(Zl$d!>NpQhbE_(0+Ooj1C7rk`UWcM+!5RhUyyAU<#;TE})jL^FeS>wijeBaE$CZ?>qAv+gG8nEg0m|g|kJV*|~T4A{uky5P<4RY-$BhS~ky?w|PVSNYe+VYI{0bP}frpa9P^s9fa2<fCR~uY90;sw^hjzTY-mKhI5qMP!S#j(&x>aUDi&2m2?OKykPs2m>zxs98qFQyGRVNLx4vRXerggEwwjgtb2Xt<TX$fD@wxoc6LkV)@|+M^H|<B4whtTk4t}@5WVBlqv0EN-_kj!^~ARfmo081yoZj?5)HYYfJ!}<WKS85#STJxz=ZCB>v`2QZP1I6V%qNu?y$NrcN<Uh&xZ-eGZI^t;k$VyE2xhWlHFdao6Q_c+x2opn#wItQEu7<;X5E5_WR6nlERqaH8q_m{5CrgBx!xj=d1Eo?z7QucySK@Y+^yjAhHkLbqm|gRXqy}G(XR4z`{Wr_e67=DK<<j`%<9ID8PWvLIH)vxMGR02INkOK1V({up{7M*JC8LrxZ#iKe{3IgHxfsfyK`OA0+=Ryg^y$2B5IK^FMcUt8xI|m@u`cmn=MC0@=V?Y#H&vn)c`is&2w+hf>ezhjhg|((;9~=LyH3zM3zg6jZ;K=dY^i^BWZ%fKPd~v^9)?;^f}T;H3A?>b&V*;IE7`!M|1&QwOhtu3_~xTAhP&wzQHMHHS`A0lMbuhvl)t$t3MH_nf|ts=<JJ*4;E-Le0c=La)T1&AbExxok@f?9TT{P-O-x{n}T79|HEnoq^iA0Ep7>XEk-Ms?DKEmQ72>XlEl(V$!loHVi%i<3vaC_SZL0pJKk6m(fGS2!wNqfNmiS+y+hDMwY+avRmExuQDG?P{YG0o`~%|=tonQC}Mf&sTj8@B}JFo_y4_DZk*Egrf3T@Ep?<V!Cf!EnFZbEHzcYmBybzbTTTMGbptLH=1_4B5ww!%Er-uj7{wGQ)h)!5TR$4AQFZlrioldX%WpY<h2kr*{^B-%XqZ?8fsrE#3AA^=w=9TahZlKbya6IUM;b&#3`Fg9*z+86{$QMbr8z>Tsnju^eF=C1%ZE_y)QUL7gj8GwZwyaYKr7cqlfr45oB$)C_ae|(EpTj*wG}E@hr9x7rsHR;%BY+D4y`9I7OnXxL$Se_hY@1V7E)F`(*X2oF;us&AhAK{URl*2sLZ>l#Bi>0Nvwww<tFL9rfN%JA_B`*m>fKHIEuW^$cT|8Oxl{>xBDh|BbA2oz$(8;2J~^H&sT_Moo5M4W@3@)Ftu-$f<oOfbYSS-rB#9hawviZ*QUmbuTqu5+rNsljKW{{Ju#5AF*a4JhLOp%YQh8KHF!e~K+1BW%`?%0l*qiQR|{F)se)ICZYxZ?)J5;WoY!8MSieZRl-z))f(>Bfxlesi4!oB|(_3X+H303pm})%d2?0bz=4c=~8m1bekk$^RSWNj+;v}#hF{D?iZro)Q$zaHGA!b7n1c8>zuVTmjR@5(0?;JO0p7!?ig>)}tC6tgc0#p7dpr?fs-cs*Ti*PZ2t9++bdXj5ZDnB#Y9koF@#rFCS)?jnBm~{+emB`v;&>~m!tmh{m)i2^7wf0JnEgb~axFhlsNb=+95N&muH3gy2Wodb{;Y(@X@^-jFgzEah{fO&CCw}H>Y^V-;`#P^ay%_-W#>Mb<1=avv@S-u1UfDc?&{G|iNEEsXhllrZ`f$zeE-)q&(Cxl=^^EAi)RId#0kAS_oRztNCT=@aHX23&9)9$<GiD7Q_^_6DIUkvec%x%rlkDZG3eN;Tv{l<eP5LbB(BmefEwvoy$uPL_2wjMak86^~%!%O`E=(rr$T@_=;7{L*p=GH;OFvH>+tidYzVS5bfuct_3Wy`k9z^H9skWm$iPj0lsswUIXtYj~GBvrn0yR{Hm;N7EX-)8?BF+!ecQw$Q$goCO2u}d!7>6A17x@i&9+YmL$5@!FcnHAT@Fyq}Y{8y!8%Qu0y>pk+mhSvoxQk-Ti<HECBPz=x4f)p42Z)cX`VoU7>CtTP1js5nmwkJEJJXUGJu#*iqX(+>mbsWjkIgm(c&;X?uyfTYnmSw!um=BebxR+>zF{Iuanq}k5b!WF&8uaN-=m-<$C}BI1pw)`C2w3k9t8C!hBScP^IFTW4Na@~w=>mC>%&8o>1ffzaHyQ1EG_zH|FO05lDZaSIV#m<+`%QKyWNAz-Wxx?RVeZOnJ?xd6Zf}(YgmGnUxwB1{A8g)RSF|yPlOtz1qmV$^?*8CTgTFvM9S@G5@DTV!^__73_5k#Xf~^@<dGXooSAs;&HR}Ut3cCxc|JW<mL_Lu7r<tEh@}^!%28t5Hz+;SNi{DcZVbsX0g4QCpRrLde#$}hYBFmz2a{lGJrm8D78!fyGIx{7;SK|c^fgs7d<E!#&y(?%fK&#lSH3y{=cB}!@B@H!>(U2adl}tsha5>HEX&I_ywa7XP(GNYDn6Y~(JT(UTHW0(bjX(ZZUI_#SBj^jYoH1DL#<i+y4e#t2_WGOV*qI-sLwLs5F!@TjDU>ZZHs}_79V<WHngFdxka1MUqXuWP_1`5h40LKtnFvmvjqVS+4aUqBJZ)BQRdjW+a+&stg;JI_6ica64df=);OyevYSW>Sq~%HDB~AO>G?ZNsVkzx3JU8Zkk^Z)A@zQ-xk4a7iD&obm0iUAwXv*L0V^k{$v#PMm&i{!Pa|}Ytx;|PDpM40!OQUbM&-uMo;1LvynakX<myCdIPp0j1+lnwSkpuz7cOw3b?Q^X=L+o2nY3<mRx}Og{0P#}uATC5CKh_yhMOy^+-0o089loP4w1!>wc&=mF9_1b(GiC-^^)nf`J?%!TGIV?DBn9p?R#Xsb|4LN%KUUshGQR;07GB_go-gn?S*0hl`QHk-<70P0M(c}b<#+7e@))dt1Zm^?=USR4-yIx`J7csZFJ{8YT--~LVjFM$<cy@l{MI^e9d#&=s1mctuX{djJXU>5mU4i^>Ib-B<k@i6URuUJj2J)tnkuaR4oP2Z8c!5w}!o~<AS1kyIX1kh?MrYvkUf4Ym&d#nPNY)%S|QxPe2g*N`0r$?%rW}>a}2vsTTQdo`V<WwJhg92h41ac@|*i`5?{HS^&orp7rqHS(Cp2`0#_`HTVxoDLBBYmyj~xoALiyQsN>Lw_B(AlR=WGLOk}o?Be9iro_qCG6QJ%;SpG5$CIP(b}m_ueL7z_j?2g}Xs^2PYzRP6Yag`xiZ}P|r4YXowYgy?U+T^T;mW%4ZZ8I#r8A}DZXwy&x;245wJKdxx-#lBreBa#D*&M+X{(MQjfcAKw@Q$ig*F*00z;LMJG?-_#K|8(QcXd4Kv^UVvK1)g_Y}mIZjtD(STV(HXl%));D3bRt0N^S1t?bekfT70pOA?8`lvnxBx(w<dz>MYV!*l!P+MU#l-VRt?MY1NKgW+B@*reLHU|EAQ=IkBSFZp*PLa!YR$5M9LG|F+JX9(otW(AS<ay6-&N!Papqg6{`AWAl%UfO*+{XK?88#>iMgky1;M1y*DKay$`oS+d9k{&kly;aOTN+t1RS<gQ8o}xeeDb42^gKU9E*KLj>MXGF01tvKccDp^0I9=w)zIe33bcdf92=TCe|iZ&3-gTr{T$nR$pVXr!#349x<R4V!%N-|EOc0@kzl+<6Q9$u!<Q8fgaA1p<}~lqh2YS$<;asd2$Dz*EPI>kH46Ku6o{BSW9@aSp<tEDf}`8G^JL;BcBg4M+PO)xVmeC^&J!93r6{=+E7jd{e}muE!}2!52JhwfW@lgMizH$pCgg{Os(^yYj+h>_M@I=7TT&(haAaFQve8L;Y~i2q#cGD%6%B@sg9G(09K(7R8jkeE@3&q7R+U0~x^V9+s1p>`%c&#IHiD+p1$54x55^LC3*CN<7${<mF83LPAK$arF&xhO40P|CxsRkui99z3A$wYWNTFBrs56X?)voA2sreYeeV?JH@-LcLXJS*Wlajf+rdT#@>0^uv=vuJ@c(x2fr}WipKh80%0_~}SYO|Fj6rkNi=oQ!ol|e1AR==d5Cy?DEr*C|q4c)^R2mg$6Z1FqkTN27-hNh9@hZ^_S<h+#i#&$(hAF+XtiK!+d{;E5x>6TUl)l?#&|0I#mAyMl<BvphSJ`zH=J3@i*?UO`ucK2Ei_BI&?O;TeyS-+%*g)Kcpz&h+hpq%|PPI;2&kHsC-sx4=MOHc2I?~Alv4r6z>5kfS8ssAAW24OmFiZWjCRaQ;e!2QM6zB}Tx^FJ%IDx@YTJY1d99erWGPVj_T@?*qWn3)v1BQWj#-H^ChpLH~3-^Sx1c$lsaZSxh(k4rimAcaHfi?oGn^(1w7Mk5S=2a0GzG(qYX-PgWruXlCY+pL>u8u=mowZ$mc+qZCYhZhbp?k!a#)R3n#&kNc#_mXa=u${gbt64?<ged)gA5Z+)cN3P6a1|+7U@?@O;s2r*>;W&;N^Ge0UGOi}iNGvqBk1@ac@d3GRDQ@rDo&LLk&Bp}X#2F8@HgGYZTZ#;ppN$p-%rRg0>khSm5e#+xPe>h?mv819#R0T69GIpU-<_0vChhl5q!A)yjk#Bc-l?R+sPxrfh?okCW84|gb_g=SXUWmw9S!#rqK10tX{IMNo$fvQa5cU`Cl}`BO5E>mMW^W0qN}3D1-snCfh^nHVo?3dt9UsGo(sR_Z?%+mCDW8Z}_OVzH+EUk97AYI3k&diq)LMQ}@;QA?Xk&=~Y>`2oD(rHzR1DitS3Vf~li6&u|ro!=I?j8hk7U0k^3pG^-L{9~Tr_+BG#ysmGZS@s*he4G}R-_$^;antzswIrq%!asO(Uv-#-ulbp@(uA9v-Z$(-OM09mGTeO|Pjc)gyl1+=G4OlO?>rw7FbThb39mujCJI>*2qynJ;X_Td!GM{}VO5%0lU|a<4^SI>fJWxxNpQ5tnW0y%Kq()O#u}+4Ozz;CHXCh>S46E*4D<&P0^|mVpHE>{xOio+g+`VKj(+RWL%!C4V7YmdZip8sG3FZsN&nyA}ns#M;7r@HAeJz=;_!*rhMq@}>fMES&`HMAN?DEQkubF||JgOE+2npegy*&GMGNTtJ5EO_|t5UXhbGCtir!^*b43TCRM^;uwhwFl^W;dccy7sVeXhPr(Nha)aU!hzby-D#A;G|$W$ooo=Q}n16=<Zl{L#q~>4h>fkS%Y7_&`y%QSM!sTC;7HaL)oholE`0^GXDxfa6p9qPj8W91ZLzeJ**O-=pg*FbJ*ekI2y%X87>f>3`Fz_;c-lHm7s<xF}GbPlLw!mNO&#`Z@i8Xq=FQ5HrS<u*c*C<m6a|)ZsUuZo!iE8ThFQ5qCPqH5FLw_Hu@$2A}KiR))v8)TJOC=!T1D9M{j6ceAspaOH4HOeo9kWcrB%Kf1A+c2SN(u$pgBp&>%s;8mR*)ib4?t0i+Fi1R_zI^=U9b6ahfbf-e`lM#N|ed_q(o7&^n%$gqAOTW%?nOp$+Y$oJfKNe~3VD2oaNBmxKm>;a)3+aZx%wV@d8=I_XPW9J)I+qQQ{>qg?;zkPE-?TDDeD%n3atL&b!9<Dmfv3)snc!JRPYCObxYS*#sxvFu}b%w0ho+Pm6ySk-TGdA-51QZ#vn;`>8h}PLTk{8>v$l*~c?KcX>hZVBp)@Rt@nYA*J5_%&SF2ESYf}wXG3yFv!-$N`d(|=fNW{P(&b$Z=4l-SNahxHJ_ZR5nlly<jm@7b*_k!3L++I`(N`jlNL$WV6G3n8)3-u#rnmtHgV*k2LkLTU*ZX*Y1>E~n9FI*r^kx}l77^ne43z_=qEPl)5;KE(7!vBM-r3yu*5N)I&Qu<sO;REPQu*<45`289C1QG`hk7h+O`Q#jcXgGP9e0JxmN8x9$v&!Y(J2%mrhn2p5XLl}@EKj~zxgm6p%=-|m&!pul`q<`JnDWV~DLdk%h7XSw6IFDB;U(Aq_f}3zX2C(3`zHW|;m^WZBVu;*`aVX}ahX#*x5F{Zbu)S+&>8ssVm(zdn4u_oJkaEIGUqligMru?k{R_Qd!mk`BF-p)76BIpDcHjUV6$$L&*p1j%Qvz~M4xet|YGa0NFefUg?9k?y^}Hds!<`6;2t`T4Io{4$3|J4&02pB%4!WShEX9Y25>#L)LRPly7;+q|w1f6r1DkkBop1~(N@6@5WE}{3$#rGkxh=rMI{8rh1*nI>Cis|-)~7o4TEKb+2m}!B={dhRBn~bdUS2r9H!U&3vbL4GsEfL=as)n^7MYm`pA*W#0XCVgcJC*$igjJCsNx3Mw|y=%vxL%1mI$!)7&A&`QYjBKMcqp0eIv6{0cK`0ZjG2D%ig4v+KowF(9CIO{@r3<k*1RM!*aTuN~)SgMti>>6l>j_eM<L6`pl-4Xv$cT0AG{Fl#6g7>#m5Q1-VQIxil-HILo-N2=rk=(kF_f$i#iGdmy%)x`cwaMFhjuZ@f6Gle^}^Wf`&&LzT)EqYEcCD0SJD;_QOH$Z@EY>ZbUE@bYbO`J%~G5=F{lim6Lu$;2jZ8kY%FqH)o<VrZ51Wn~+_7?|<Q%nZkayD){Sxu_eXCc}Jh&5C}n>0EDCH1c6=j-#oR;k(^^_Zxli^}QUBu9J)ArEHf>J;H@+sdZ=hEi3g4eK)9;*nT7i4pP@x7kYQ*US^u>vISlo4KPlqsFTHjK#I_SJ+e=9@eM~JnV7_}C4&ag9nn0Uny6bcKpR#KTwNU0XM&*NM1$Y}1DgV$3`=;)8r?bT&G0NMqZ>eg%jmlq*%XjX`31dqsI@3&(4JifGj9+)ykk-eEX1TduI~Pv+umNycKWME-^Z*HwdvY}vT7H&4~i0y?D`~pprn%|A;FaM<B_tfcKQQB!g+i1+~};N(xXt$>vb`yb~f_6`T=0sdo%scqwVS{%Fds^{Eu16?8c~VT!Z+a7EmWkwA`Q&<TUn8&N^Mdc0ta<)HX}bW-GlVdah$}t2jO9y4l!teE+c5jKYD~&CS2PTYYTU1-xRs!X!w>t@t>>Hg)9yhr&Orh<91-p0dA-_1WsAHn3zgH4?5@k1Z*S<!WaZEvVH3Wf^}RKP+7miKVu=sP%60JbHkC1@}yu!aWJyuR$40%N^t^ARG3W1B2O)y}e0iwZ3`$23D5zwtDuny~Y<?CQ!>H!xHUA`sB+<YH6qj8G_R_l_+G{MOpY_p!QwPvU|g(8fF9&X#H5F*s{P7hR|+|I4O<U1z9W>i^byCWU;fjS=VK|&iQ^@WJJ_u<owD}ws+Fn57nF6w<5dg&k`H-Nc4L4K($(LYgJgOU3C`=`WL<J%gbg#4g+dA$)j`)WM_r@J=^I8`Gd5m+0<@ZSv-1eDy&F4^I)>%3H;vP(Q3JAG(<|bcFJ9$(tqo1DLV_+m>N@u5_hb3)Jv~!ZS+p@s<ZEOMpMzIH$5kfRL*XFZ0A~?2Ge>eam({QZWLP_SKVTf4qKnu9o}Rzy=YoYCuL;fOpG&pGehBiBG-?N?A(fC%ldsB6F>KAsCz=Sz^8GEHkRE&{}c>JufCu7G9Yb?t>`k6E@`wLN3X*7q^kc)Wvg5jX|2!I?y6KCe_EGsXFof2mL1({o3p8!u7egtun@tgw?LCGKLT5ba3g2!_LjA)HO=<All5bL_xZXaDDTs)oiENv-wi3N|M$LL(Kl&1zW0`Ca#HEi)3%8640am0T)jF7aO;YL0NoLC(phT#7`H2WcR)cS2NJjwcb>6lIjTC3UbC#5YBbrZ_^GTnb>(NwGR{nzC_;9j^l00<|BCbOBf<y@7E1hG4q={3xw5z2F2JvILff*!pDOF_PA!$y(iQ9Tp*6KY70=p@$ocG0P%~%YSbD1iv_7Rj>&Tw|{c%}q&Dd#WTkA@@JGY7w^xxxb`8yD!Kj`U7m0ziq(?QbNqwG*d*p9n{%;_@8hVSj&2wwMIX1=)_46UzMPJK!H?fgf%s%P9rPd{M|5><T0`7WcZaH*6^kN(p7=YG^(PTD3^fwuSbMTd#8%AS4VSau*s?PfdB&9ar)lilYjR)#rI`u+TRsWL99q)KJuGiMy>dn<ar^CwVYRvO#?cRJhj^BrUz^tEcYeJ;x@>_sN!Q_G5<0a9A|*7|UdW3@ONvY2VntCzYpw>7J{sDxTqZ2$ptFaQt|4o3tsiA*Mw#yE=S`_w>4lN28b8imd<af*sCnn6YZNCXN%U;qdZ03esh!vt!Bec0K^!`%Mq@<S*Mr&D_Dub$!LD?aGP|5MuEmVgA|{aM<ul2T1rzF#ID)a@y&K~T=aKnduW6cz$xld7Ld3|wIgl5sjq@oV#X+k<EII^Kfmptu}-*6|8t(r)fy;o<rWz)-{@oFNM1qI{=+yn~x)&7s%@34nMc%kt$<9Ss+4*ENb21P5q`wHIjN^e)>hfXbpFaGFM>n=1WesP=)<H)10MnU&WQ#PnnmMmXvJDVlprf`Qgu1rs81bhFe@XEfCu_XwJUWx_{NE0K7)ySocrl7bB;VoaP&;2Ub$V2oe}Oc$m+e#wj3Zgdm+OamiVWK$5DPMaE|o&cLRAI|YV9XBk~CTd%C)#wg_5;u^HFl*4MI6O|SffORN4+}9&4YRW6gD;YVxI_hv7Mqp^6|8q`NV!T(wAi{e=seBARtdY%nj$`>&OR0u!(Tw0&lIQp>E43ucL;Hng--}Za~u_{eaL*}0>Plm3M?Qd+a@Hj<n+m)I=(Y%%jcm@NN1w#UZC~uAtyHw=_?-Llmo<GOHCK6ry&y@5{6+(D_{pX!84Axvf*+JAau6sHjlZ3PD+$tJ4^3Umba0_%ruKg9@nt+^MQzoN_8Qq5hZzIEQ`|XVPMN^6mRq7Oat4sWy>dE__^)mc>_)M<|>P_6-m5TIbS2!AlqGAr6t6-yDG!rk2({ykGrN3F{aqy1MFCaj;d>;TRBhiiR?nm>Di4?wbsWfHHE(epf{40umivk@`g#ttjxeosgw6!A#o)&02cXJ+wnqPCx9>9-Jr3BLV!D?f*tM?X0%l8yy3vb4%Grg4=r}1-<{M24Guq$h4V<z`Cu_2j+i6)@`AyW;BSBz#7>i!D7=t%v%85$Q(ZiXN<!RPcw;nzBMWbyh?!(5&9qU2iTi}ft<9R0!k(_ljQ_$H=i}s_V`@{c@L~trwrB^c9&<7I_b&tMJ$=(Atn3|Yd(0OeCI;IIn+?J_p*MY}2Ji^7i|{DOJ{^NNV5OHGfi99RpI8BVW-9?lj6vya?mi=DCBJOG`1M(WjTXrwa|8q;q4x<`Vfb@Yy@y!H^TvZZ!97BED&b204mxk73bra!Ag_DqMKlW(CEn8v!ZWhQ@r;`D?{-TrxB<pZv$$V%aj3AGqQhR7XR{-Y(F$yC1`sd-UAkwjM=h}Vj$V(s(CtOJ#W28_@P;AEv96#1;UzBvrGX@ESJkV?Pe7Zg{cqr3@ga&1RDpHV63^C2%%E|S8wZ`29nib_+^7P3GMRPd60*dGBov)}t?%xirulg^EekLm0!PFTDi)zVxPj+k;RZp(hTz?|IP^@~STc-S4)m~3#LonrI?x*F?=GJTyoEu>Kl7C;DqjZJ5zWYrdjrToO7bk9Lx?U4g1Y_0prA2sZIb9awbII$TK58%HckeJ&dJFc$7UvE&s0T}z&JwkAS2&Y-y-<`uqCG0k9=$QkOLzqcn$Ab5q8XWcgY>-Qlc!J;&<)%io+|=5SEaRS*R_l@g+JGPZBF<d=(AwIxa&8Y>7PF`sg&oE89@%F1TABl_+W>xY~8k;%jjgE5Y;WqLIlkI=}7Fuy~H6*0);9J4Z#fmiBmdUbwvAnE`_O5;kH>8!~(d9f@xgG)lL<9z`kwWMcJ>Z|<TYx3yfWy0RZJb&<{o%3h>j!3luumd)E2TZSsnF1bDGR6>^_?LnV!Bwl&8E@M|6K)51Fb^(<oLy!Sflywc@7K}|nS)sj}gfnN<sta=XN0Hw{?)0l}l9`OwrA+p46v4qJhTTAZL&=61>JWRkZ7r&J)_IC(pKs;#(mqi927iw!qmgX0*abvn+zfiM@H}IGg4T(s8aqo_7>d{ViZI;}R&O1$N3?Q}W{*&d)CGk4=CW#}q0MhM3WoukpOhBQPK;k!+)T^?`rAVzkD(}C>nU75?#Z|f6O1>`uZG7~*pF4W_C=xm5HA^4ZlRSwrelz-atun&LourO&Qbz=l5O}@HgCvmSFmK$_!h&Q<Mv@G8Wbxuj9qq0F0Tjbuq2tcw(t3+gPpQ>I#p@>tkz?lfbyB+46pY$+*k-|N#r$^zCYodID3y2KE<U>Ase}n4>%neQeWiig}9F!UTHP~DrXe%WIN+N??|4IOcH`lkjv@<6wx?q`dF4^X=I0c1Y%b}BuNlSx=v2PR-Buuy$gD!l1bp1Or-+k*YUjWgz>(CY7*}EfH(N?*av2Xz&onIt-GH3Vj(1|dI`8`?*Pe*x&dqYCSlSDkCWG|dJoF>JQZ4xO}4Vx+MsXgdLf5}j@!|M@eIHC>bor~6~?Sm_a^)Gu&nL;;W(?O*{MCO?4=4#*m0ea!2Jy7X}f+5E$-jtGr>RLPWVj%5#_f(kk(kalIn-HpC*QHts$R}z6$K4K}Ob3dEC)`58K6f*bQH-C0Mwa7s$khPvphz0{O8H&2^h5$fMbjLPIDl1Ta7L{GC_T%}=*p1z-}&GMBA+hUmL0k{bTouXkX*19ghmllga!#BWtI4z32u@5)X*6)Mi@+KwQ6yEMsAW`PR|Vr{2z7a^+D%=5spaNv!m7YsIHz4;0((keLD`mjUzuK!9n%vak^m`4umjdOSfBAuSQ+(4kNv9lhTXLFUNV5}-$!~Hx<uLqV3PUWhvFh)ZXL0uJe-yB*zHzLM=m~)6dVNFWLD@=kLdV;%pA|0%!G4-I%4b<R|Vjnns(y8B-=AasgGGZR`y?J5Z-RuW*V5?KzQF%RRcV9HpfHR}2o*G#{O92dWvNfy)34PxzHty`K+R{VzoOoRXB_|h>Tk_fOolcVTIiS^bQ44~Wbt!fLWA%4c)aw#dXqsVjS^wr&KWBm0orrimiw)EhA)7ajNREi|#$#4O<mCCwJ6nM?dBpAYt0oLUtG>pma6}<8O@Ft0_ezLZLk`s<G+@iwgpE-Qz+i3Zqi{=`;3KgCsZ}7g!vk~)oK_uaxpiog=lt4HG%ZW!!WP8}{oWL@zQk;BVp|JH$_i~0)2?E!l3er~epv6nvZHnQp$?~Vs1YS_`feWTu~LJ>$}zRC74lYZ<>8{u%fZY}HP9#wX|m#9%#jMdFsL)?sVA>Oe_rx1X>O?~24?t$5{XX(N-aDhk5>ks`p8adoG;--$>lK~)Qy9j>Odz3KX}zd3dF%nDqKz0Kb4=Hz>Vav2|)Z<ygh?Jm|<nIqhw+99M}Lyb+xqeXIlKeZ_-7mKzk@3__2z@tKb+K+Gv$U815)tE3Am~o85F}tx3q^O=1C94xsQ{I`*8lru8i{-%lkK(&m})fejvR`5|thg1p;NZ?tC!rhWFOo0Y+l_jG~Tp0&HujYQ&5s*g?o|JXO`L=?ATf1<*yCJ_elB@HK{&06Bc++MA5dsq**QI%T@NQJ{NtpMA;Tegh>x<nk#98X}-E8SfUmF!op!dv*!bK4$^!!{%JH|((UG~ga-sy!cN;C8!+1B~zZZp8f~-!<3Hu6^C=6Avgx!GKJ}%t2@U2?IP=TUmr<tGt5(<cn6Gn0>_at=Zx<9^WwPvU@6&H0V74N3Bpy^XuBTN#AYw80V<k{`sZ2-^xtlUn*>0w;12H%vTtJGvPPG_*S`H?{-^KEr$ba`CSLK9L4Q!-_Th#V2Ofb>#=0Z{(T?{4okY>e;mU#_`H&=bSC+U=E<|Cxi6!jshjwnDe=#>US%1`&vF=pOxN{hFmE3w@dJq=MhF5nW7~l9wE1ZixQ-6B;K;Tas&u(%wD1ER`>;_mw=RakN~5``pk@=2CYK!&_3+KK%opRmkM=;s756&O+#?2kclnkde3{QymnLp`-tz5udZpG7fzo{-*X3`Xg7#D%%2yBRcne*0;9*BhPO~YZaYCE<Mhbo`BGrLXC-GKO?o*d`D+S_nE8!x{>fD8d^NMK6>Y-GWOcji8*6T(404mTr-y&pt8OY2i_w%C~U;>FO@^+eydPG8^C&<pm&uS@2{K`r~vxE)9k|0kd+a+WGC7%Xev@A$s^jainNQC28VH6&3yjA$tOWOxYH_Em)@FCUIYXD96)w`rC*wEECnQFgInB;=nC^v(v$!8@~zMFhPNbEDeRkq4)rk(r`w$&`eTV?B5Q6e#MGy>R53wLXsb#kFR!;U|^Y7#l=SZpIPN@>swQp%9Lz-))~oqv)}DmP%o1ftL!AH@+x|HTH%Ro9A-4I=0la?Du+wY&$T1h`Fq)vN`DU}`A3gb2+|Q7#nkxx6fd189fNN%d&umdDopiUVUq>r&6AQ>|f{qPI$C$KA~5$G&aGmz!;jV*%pZR=hBFrlts!rj_TI!Emu6f>DMaKd2iZig{*A_j6=gR7R8Nwq{(^6xuX%2PHY<R3eSs8r3H7iNnY7#)@LDBTO)+jW*}a%IFdI0HlT|eC@h8sTmFf4?YIG!;mRsJ9!S{H2VQ5zB4NAK{p$<`bV{;o`U3cTuPv4x7sN*&z=v$d?VtrA}?R7z9Z&twLwk2>(!%ddNK#}IM!eDoC4|5!y(>Z)c2K(VrCE={veQ?*h{Q%?uH@79XIN6d#J9=+=}32hl(o{PP=PDTv2P^Gyv!x2@1zaM2FCksP|$<SWvq508THHYwEQA2bjkX^e%F|nnw+7;rhJe`{S2btgZamAU8h;zQPFHtq}Fhso2}D<p-|d{%@G#LzYTSokV<NjYvN5pHvfcU&XzH%F_r9$#ohf_=L3agU7?jJ&Yd$el#7jN~HsW=Rlg2#Zzke&T@x$_-uJ1h;E85E9phpS~2W~E8#8!Rpm1A%adG5^9UoMfsGip1>9!z%&s(>8r%BjE%405HQkPLqi%Va7z0+BQMJItM57(O<{28Z6PTj?-Kf%t2j8u;`Y4Ih)I~0V7Y}KkNq7J5RHkSa>=I(gLm&v0m4vn4ON}Hdc3VB^nYRz(e=FERoci4b<kr|{P1L)J^YoFh6h)rEsGuO@zDW~E3*VT6Y1RAcZiA!MnLf>cf+4nh;@KR<baR*fJSBuGNW}mHd36SR$n}rRnnt{XphP}(HHYBTWiV36h-z;SWpNljGLJ0C(=4XG&K5U`Bd`u664UeTx?kM$VO<%#Jp8I8EyWW}ZVMeAYa_<*V^dMw)p${2;aHUu!A-@d)E2_EX7MW7n{oD!WR}3ES(})2060=VTy5gDx9y6RoI`}Ef%Ej1&WI=C|CF_kMXqB{BHDXYMfbygF0PK1eWqonv<(AKp=d4AFl79|5$qs`M1T@O;Q&H?*;;>jtHRds#QFs@A7XiKwP$J*tE;;WESM+gcSx;DG4%^;Art$-)x8Jys;;QuQ@tZT64$+RB>nFH^^x+Tk66a+)U!G6M8RiHdP5=@EMj~a81c#0i=#yV4Uyys^md-WjdvNR&Rz=m(X(5qNl*mMcsOUsb(HHo<njtZ!rx!0%K~CnxrGM8yv)(Hyt+kPCC%h(pi_ub?mRG+6i$<^8S&XxoH%>gUY@jlXe@g`avy|PN<~?)6~og*O$EfdK2z?o^2@~Nz{t%Ffkr!tdkF}J<H`W7T7){G24tt+HpO1*WEjd6BH)$q>1)#7hkN|L|1>W!qjOPT0pU^6rLf0q4m~z)74z&61-3L3XMAx3nRvt<jR7W?cl&{bH~DXJ=-;K2*jn43!19h|ZLERg)Dg8{XiQ+9A+p7CvDiCWVy%M~ziQ3t*Qw9U|8|NS0s8ZqLfF}Kfhd}*KEtyIDQR(~*+G~nT+U7>c1P6t!QZUZHBcv65^ftBmfNvKy8eJW%7*&|IW&U@Ra(v6-S^(GM@NO;UZ(39j@Jqt+_B6)<~VUl7B1@flD)Ot2_Y|S!rjD3Ka31)dqV}wcLj{O_DqJ#lzAiCam0#`s#GJ&IiASE>N%H+p=|o2U3s1B8%Q{R5{518c>xlUQR5KX={R7xemDIar19%V-aJZ>2un-kCtZ;8>8W>DQ|vGjzBJa5zIUi=&lw&<9oSWPwEH-2F5Cd2z20-pv->M7Xo>I+<s74Py}BAGt>S=2O_;pTkO$UQ2QBZ>guFV(m@qF=%q4&7yA?JOm#j*WoUU%sv8VO*;If~VcjP#iDl?b7nGCp>#FfR;OMI&w$nuDEKYY1=4mw&ANDJx$Y|zm0^mXW{eobJdg`~m4QgB7QFDP%bE?`8eD6&?u>`yXFC{2Nwchv6_MUMJZ?3fW_g7WIzAy|=8^FvIAVT>I;NJaPkB6p7;x>FApfC94-xOsBs&PB+6RG2YyiWlAIEhY#(X(V|^KKG%9cA%ZZkMdCz`M^GMG;h->eDHQuXrZ}~B)u)6hG4Kb3)F%+Xclj#%e#NZ8pH%;Y#)%BlY-U^O=IMYzE6)ax`h-QZ8@m5wMYFd+%_5oOjpbq=J^U;qoML7I;IqfSLsVWD+h2ky#SC(CUBqbXL7h?5-+qVjk-1+zGhqPflpSvbHPV)S7W*=Yzt<)1%&52Osx!!<uWPQA1f!tjzNNajDTV~L|9;%YJ@G~Sj-n77vo(*nE;;#@)m+=$^rUs(5QTo_X11_S}Ml``z?QIrpHgcbkTTyeCK0l5DkhE^g{?vpRrezGz+|1YJm33DD0UY@x}bFJaS*=<h*NgFp>&bRx^@X0kUb^s_sd=Z(wG9Bafl~SILIC^{ogDZboPL%%WN$jnzwZuICpmt`*i?2*xx>k8_|9lk|xd&$o&dK6I1fS3*;MX4=|mL#g3r6#~RMx0nOy(Q(52pFR<-Ikd~uDm+(uZ<&+6>(SAS_>Q7`jM|XjRacp};o9^~5Xguu2DmJ^Ax{l1v(HzpNQm?aX$yxkkb@PDzF5DHwl_RQY!#?ho}$a2y{h`3{~*6&zl@F3*tf5T)Wj?~hdpe>)rNf0FMh&j3w8s-66wH=T|z5;!*A^ikQML6tK&wY3@LFVhW-!RRTHq9xeS|V3asUb<6*(n4)idXPRZdri&(Qx-rfn~MNC)Ry|=!LAF{diAXBQ|{fMas{@(3Pkty~D3Nf45OaUuE5`-7vFZO1ATy*QNLA4HCs`1P2wG@z;|E6ik410I*FIrlr5l}LmU)JN$JVLR&af?cd=-et|GjO?z-;8>U=gtI>0r2dkPOxDL<yaAlxJfxJ*?3kn%{%8xCp*}!e*2W(O%Q#+FBsv`88L9rAsx?x$4Nu(>}2q}0GwHe;VWr~Cv1Rjh$qi{0rSCmeX94%En^i}cO#b`9rqGOJwT8A=wVm@XF?$DHyROgD=%b_S=A;Kc(F7kYFJu|_~2EzZ9ZTQ4Rt~P-OHJK&InXz^+iXrZnI=XNk>jsw4y#+t6o9k^M)Vd+YJ0JGMPjJ93e48sv@$_Cw7m0A8ESl>OuL|-{y<u3`IaJ5>%H-w{CBJXRyp{6FT6uMnCs9=x3tR=`ZoB#yz}UGWIeCkydwfuUgAt5hdZ_o>R{y576u>)7o1@h()Z;U03*qmSZfIyl=>!UnEq6<8{ZzX2*I?MNdGqxNJLlCDxGHb+}(#xcUDNqji{8CGo1S3L??EorW18q%!8To~rZ0)1LJ^Z(lxTwm1@Dv7Tos8$0sBXRePG?vpQuSr?M|7Z$H(B3JESM$YPL5)xpASwQEGuT}%wh7R!|E{`&iINod`EgOQru2558mUg(uXv%D{a^lFEW+HdG=JC=lIw*R`$P&jJ8A>U?z@w|Wv3H%Afd}kCG`((!3<YISjUpoDCy`8CBDck4S*U^%SV$99mAI*MX4HLyLDGQ;-8_WsLZh4LQSH1)@k87gO2Y?}H|(Ohj>*c|796Q05Yp=1wa@reeO>I=LoU7WkvhgMm_#%Fegyj<QjgM~K!hrvE=($T($ki(EO=L5w}OhW@`lU48yxS3y|0kw=@^rRWzxvJve35T2QqdWRMyRq33Nb_ht`M4_GVTZ4Akk!ib=#){MU<KV?ob%C)}{|qz&5)F1{PaMrxa7>>oJviKZm*_o6`1g_-GS=9Dp9tdD(_lcp7qFOYWm?6Xq$Q)sy`50j_jsBG2xvVmJe$V#DUKR2b2*(e7IUrZe)(jFkXRlP-1+{!xo8(?V!akbpas;<;1gf=y%&?p&wq-Ks?0*VExp=wIQA-b8L+VKy<!`D43CKGCV3C|?C8PV5RBXqQ&v^0hC^L$1oN?xR<>#UTS*jh2ujNulExT_GbKeFgW5(EpYWCd)_3#_oaqNqDg0;KyXbbQQWM~hfU2)52(Zz6q5m%(?zf0zc_NvwJ(V}A{#Z|!k|F(}rF4@Uq0FhQ^CKGOnSa%aJA?8q++l+D_JJaEp?k5z7T;T&s@7Nvqd|MG=B$#-vDrKvTKXa%t7FH$n~`beh-B67Z*A|o+4TxHLoInZ3Lq#FDI2)VhXvqK*lT+bkHd?ZOD6@>AajYSzlzP}sh4vB(0t_exj_HT_!@Wy<lo|vg8W(S%?7l?<DZxoOsQq`$BpG_U03I%MkN{Bes34s-+9wRq}SDCpP`U+FCaE}q6?UnqV;^84c?nF`37|~*(wvn&6z88i-$YQ{D6=r6H+$l}&5uCB;6JB3CKJ@J8=}vtz2HV(@px6q}1h@9KNrG5n#()Q){6du!vStGDr5zfxYiNzs@Tn;^v0xk{V@MMNp2kj4_gCe!+1@hSsT2hL8=vfMbNXboH7bfLdmWiB<Zbw0c>D~UoB}+tWe005F0;z<FhSiVPWk%FzKcHu@V-44dBYV;*jNG=Ydgg_SXfsr;~J_yI8z|MpT8lt^>%Ow7hB1bWL2z13LKBGaLbmB2a$Tq_ZoN$a7o4MZ?cAwsqvix7kxyk-Q{)Nl8J7mkpT)3Xx=CtWAmJUwRdGwxPc)uuFRDj!kEU~C?<-(`FOTUs@wb4s2OwLMUjAVqB12chlwOZlicqLmx`=nXRwJG(z>!)eW~-(%z?++1h!E&DmEVy#rR9wYglKfSU|=?f&)R4MKQww+LMX`dIY;Ag<}9nMV%$0+8H<;{J2R9QYtmN@U&%GL0AoTD?@JG9B0Kvh$M2K!sF3wt{zW5CYm_nYdbokt-}dxwDO|c4w!tn&e{bu!R6x;o;gM@L+NZ&#Hg&1?8r{W&}pnZ`y95W7P2!{YpAydewI>;e_)~vGV_U<*m`N&s{nXIo?_{+g2f4JL2;^C;KI|TKbrrB_hK_dTQI*3v}(|;G-3U=6oF}HA@{>ywV)!P5-@AfG9t67!x1%do+i<x5fGwhi68<9@ySC;E<{X^VC@J`P1E<A9}HE1Ziu=^r>IDnX$3ZJnW{0XW~Y*++)~MjeJFd>&0LsV_JA>L&3e=Zq(lDH*$9%{adK$Oba~hX1Y+!?sWiL5hB>RUCf(4}BakDJi6|j(PNxtLYAX_Dm^D7a%~A~y8olvU7PwhP7*~Qc&|dQf7M;&x(rQTa^eLf}MrHt|4bwHvii|nV;VVVQSDAD6lZU=T20}rySkol)IbrDbVByw6;D)q~5*seksQkla!T?c86Ig_G0?R)U?@0-f#VgkAzmqAjjWl%Wfm+={!j64vnOw}l$V4RS44#7cuZ<L{!wI6-wH+bzahLO_OLt6HIG0oKG!e{*9-~{tg3VhB*)raIa^B)NRnibH^#!M^T7B44ewV3DN0vTXqU*>H_Uu0|9RM$-!J8v%bJ|O^xqm|efNxE;yImt3X}a%{pOQlN5b%;I+QRFSS8%?=W0>LgX#0S{`|4j>*@c>474So0TmGRaC{lqy2834ar^Kb*Fj-BPdr0QSsfa3+EPq?AhR0P|G1{U;p$$uZ;QomDdY6V1s+XH(5zXkfKuZ*|KqmWfTSzXTsHBUVE$`lbX|9!V=}I6m#A4OQR{b1KkL77Y2oFWKg6u|bh)ndK3wHmS)2B5L&Zs4sQ%XpPPnWT8xHQyGz1sRMS}w+*H#yh_0ecPAO9n}kGh3I7&gEN!_t;9tngd(JE9F-ChX4wF<V3L+uYVvl+@|GvgA*ndAkCV;LdzK{sE+kw`U7<ZK6|mCOVVyta_y<|71KY9JVOt|2*0El)buDB(Mj)!{y@6v#kc*jH19Z4C_4FIai4Njh>vBuu`dz63$cNWUBF#%j9`Jr=I8<iuIJ1WRBo>>F}np6qqxgUCHFgbL7Z0a>)jtefg~7qNo?y-jR_E$ekr$gt+*q>DXR<qnIUOpGtP1>sDmQ?gOiH42j^_@vK=LK$MBw(w_%Jvew?P#nw*ixw*`nP%TEY3mlOP6zR*oz#q<V8YY=ixezOdKO2;Y;APSGkycLQnLP{D+Ces4Be_y5sNd!~R^BN1&h-U#(t{RreXuESk!S{(TrWy1z%|v}wX<*39vK00tZDja=m@+td)EqXUT#P9<IuwBegD$>&+K)8Xy;L>)A<RdiCW)!$pjf4C$I;{i=ye?mC4HH$E>9XvU&p@Fjh14S@`7lOvVgw#R_x6!s0Stj!hR_$;Qvcc;ppBIyz|MvUb(tnFG0Z0o7GC!R8v&~?*3pG!;V(Set<Spp?hoX9;-+>Tu6QzbBW*qwa8PPsr8N`i1J9hlvzRA9ybo+x0_5W1<8hGk$hZDNh^kTVSfq)Vc>#HP?VSV%;?gdxn|)iCQ;5T*>XuAe;raWTgjW%wP&xDIQj=cV}w)Due}2OMEy(w_5%;2F}mPj_BP5_n*ojNE&Exg)yfQWwbo?do$Rn2<2+8?9Wne2Jjth5pk~y@(aUSZrZno`hU%HSJoR45WKrz6U2wu{upBx06f9~kDboM*^Aog|c5>nOk#j~?&;&tFr0)bdKAn;lI2Ig{EcPVnnVXf9v&4;~ZY~>VTAk#)l#K7xG{4`2R3<t$X-shIg2#wsmY7+z=xcM3CG<f+4xv1~(#$#UNtnZr>boa^9dyfZ`Gk*4;4OG|DYXD&Gv1fhLB8_6Wmc5v1pwqo@Oe7^1E7Bnb6x|1FT82`VJo@eurhUT%Hkg%gUegM9>d|##!D3z5UES=Cfi_#`&v`|bqLjzB{}%ABFU+(!@$C5Xe|w-JbwP2EjKiLpdMik{Jc3w<{ILT#9IiH$!s!{$7%u)o<75+F@h~_9B$NS*K2anh6~#?(|o4$MwB_7DhkCJ4w)3fp78d4Q6ylLe>fO3KB`gMJhMzXqd7l>sotz=C(@mWkVBrTV7MXlJxs1cRU8oQ_e)u(S-7)00I}<-%3+ciMiI?#)S>Nue38rRdK!hhm<_G0<V~B&2=Oq4CurR3<&w(XRapS<w^L<crsdfCdBBGiB|2zxWSeV;$S!0*T1MxP7vYH-T!0KiT-J{pRRL<>W<vU9a#01};tW~{R<RgIdWXxt2hG+Um4&S4%HS~$9n@#4D=l0VD#`<q)<!?0T;Z(QNQh@l>@M)(Un7V(N?vv<*^3;)A`yp9|Cyc`Wu#>M6B~;LKYM_INqUe{oy8ak`S8sl7q^X}f7Sb}|E7?c^}C_0K>U4yF_XXbzRvS|>epz5=mw};R@dIQ(!tAY;Fvzy)2%?GsE-r@%Ugo<V4-z}PFQ^9r?4fPm0+NeWiK1@5v?S_S9XQJ)woEQmC13P+Z(s0WTA0|_TjbE2ZYIfd}Q>F=*j!p-FxQuBK{1b{sgpylJ|#rKiMMmVFpKDEqO&v%Hr~bMY!~xApP$yt_Cv)ICE$G;IFwR6hzJ~O%ho^_6-P`85-DL+}!vPh321#94_RDJD{XxypBkP6`E}wK%sN#ewQf{)IRIWfFlg(sjqB5YY>qH0d_)fxe-j(y7({ru>4l2tO#cJY81c&@pRGl;rt{XVC*_4E>a2V$z^_>1{{U1fR<I-VXlHc-N05TlsE}p*WO(^Z(J1IEn`uS?-Vhh&P>od{WB}M1wVRl#xa()r2<FPNXBD~vSD-oCZZuO`;LhAIFgvwK?WOsg3(vWkk=YJXtU8<{y+f(lX)`4TFz-ykODR(ha~!>z(4l}@z!;6-rHS-JbvpiKTOI+3nF^a-es)@H<lWIL~>!3r1W~2|67^v`Y??v!!zHc6TS<<pFK?u9m15A5rQtL%B++Nc0slPvod|G>9aChJ@2N3MH$|JVTqObIo{kFPid?m8kLRGWL73>Wjw^?XJ{BSDl@*g=5cUEHrfTaXtPT$k6g^G>)A(U3@r<q1lg)9W-R|grwctGIM23sKRQ@r^UE5;qxxtp5&6K^<4Hn_zXxu<>-_7#L0H1ZPGqU;Io`yrQKaaui4@UF2gc1RB9N&)u>*bgDn#u_u#w?G$Ji_1_0*gV?VH?6_fwqOpwmP>JH~;PvMuV&?alSSOW@BTaXsi2({4HYIf#;5aqDPPJru)$pXilcq>Gg>`|BQo0h>ktiua9U#rp}047(i4R^M#S#th=hJ=w0xD<0^^X~RFt;+Pr~8qgzWVjT6_p<PeNW%fLg)SNMj5_y{eYvZPFC7b^~>CsGdW35qP%}KG$dUfKpU{B?QtGuo*TvaraZL(Hp!hKrIR4<~!yI_nf6o1L%=DO<NWb({iBh;qZHHDKQ5aMkK48#f*r-8p>4^0fBZBXL26wuVoCAM<Ts89iFIzZEKtxjzaIUqZO>Ku~>AAH$j>*Z#kB_-|Z+b9+^j9<Yz{U6l0^_UJS_7VA#5N8=tttc_2X6w7>vh|N*;0nwT$A+q`m#CtP_*E7`DvCDrEnT~(ThcH&$O<rZ)xxkY{d&1%<H}kZldV^JLd6?)MqPSZ<ihIT38rt@nNkd2u_Q~CH3}-0+oyPhlE<W&V@(DxbdJ}%7NEJCDxl%r{xj_IP;#9aq-J(R(_h<if#JZw1&;}81Cp6EZ|Pv`Ii=`YM0-^^`P>tdKkQFGDvqm@UkT<B?32SN!yO_HbWzE^m-_RoRK#UL6O_*719Rj37>BqM?qME2m|iL5xHhgm!nlTIx40IbGvi2H_q!G1`ef*a;MyPq*N_u%E&hn0)+|f&Hd`+yD75hKWFs@6kf#edxz%d&a0!DV*t2+_=rR<j>&vtZGorpy%XkA-I>8BVnocRyiw6%*9SVvLm4fz?vWDcCj8~*tvtM>tZ2LR@ltp28r(_BS?tB855%UOjP76jm*y{>KKOVmfFeaBkKSc!6`@=?n#&iNWfmKe6$44Eg9~bpLGQ~rsI0h<hP^t-@*jZ4m>5DMbfK$TfYGLkvYjn{*^ApDY&9)B9Zc;o^PGBk&uwfFl55bjk;xrcG%ga6T1)DD+mJkmd-~fMK8${^x?p`F}0B_wKtj}3^>sopk{hTruOr-frY2{hf1}F*)?fFka`_pm01OjA>b0He;JnMS+ehwSKSxavwbTZL`yfIhpDg@om656V3Sd9O!IfCF5G98AD)DZbbNA3vWeECCWSIqGMah=<yz%y(Cqr3Ia-@@QssO{}`hqBGY#)!X~7QsTZAwye}A=0_+3<<C4=1pmu@ZYr=OI>$06n+LLOEAq;#iA%m^jb~<5GbV!VVX{+5{k0`ou^wKb*(Z6XG~wbBI5llocpG2%*tK>>V^9uCh1)}2*H!T5e3)8ZTir8ORQkF5zS=q5QZaC9tEw5-ZBB;#Kq0wiOaJ(&yyhc73#f#V`9v{srrteB(cbWO|gj6*Da<aVNoZXm10k}R0PP?<Drc{KP(K!XL!^6+>YK0Y5omlLSlD*h`Ez~05Jw>E)#hOQ<y`V01f&6q89s~C3Ee!uAAcvnP8OFBr3W&2jycFGlnJFgg6U8e>GoVrrt8_P6Ohic1OsS8+F)#Mb#e%sG3$)LS-Y9B2KCPZ=TAd*zHGNJ&ckDkKneoyZp29t_jIqKa#{%uM)D3QirO!wbqaT$bzAf`_uin(Q&Z0s#U(OB&z$1wSDT<Sr(7fa()&yp5`{@EiCg^ZqdLI0aGj8ymwwH=}BOBh;8VW^C*b-ZDAzFKrk`P7c5F;9_BEqJAxHn;>bm{d(JQldOi$LWFyzu2PSxZ-@gYq2Ka4xCg3Z8qQtlKRr)*k+_7bM<SWKlR?QKrO?`#Vq|utAM>t6GUB7_YmHbFMtkcve7^90hLyp-x?eACa8kq?qH&abuk%-LgX`#$3en2=!35Hkye(Q%rS=os_7vHVZg-+uc+ZXYlVR2f4#9{m^iy#TnM?kHPkMNFvoMBfhMYzT7!J!vp<kH)xlpNBb1hO4B4AsP|d;z=?@wf$6el2gS#LM#~@4ajhCQH-hm;E-2Zl^6_C-r2ZfRu1QI2w~u!^8Dkv{q`#qyJnV$7#Pd$SR*Q=M`D1EeI^z&mK9d8DCv3pk3c-9*r>{6%8_CWfr1Dzw=tCK-0^AeM6~p6(mAcgO9ToU=~?^j5z$m`no-T*~H6W^IE=F?Q1P=5!zSFH4CYU9ya!jy)6=2q#8{Cm;4IfN8$;8CLoddMJvajzH=9HcO*a<>QOW-&SLl6jVZNABo_l9;v4XX5iaw8hK7o?hWz`$)_?g~Q2y<#PwAIbqAPZ<dMJZ9*hutS(L9!G3-L}Z6n8sth1$70EH<L>E=e8YNK<5@-_xa}KSLps><sX$e7O9#l_aNO1IA++o?$r<FznTQ<QyE>v=~%2)spWyF7)JX!NliAV9x&@zUvGZK#qTCV0FsLxAQ8kiVaUy)dG>ip|Cq&Opf1OxH60zij!W@(8wjfT;J;&_8N<NTB|}ccwosP$tS^1J({cDU<*#(+_~68Bv^6Eun}Dowgv$Ax3daUY956i$YC!?CN}J;{6uoPPo@yfCD3O-!4&dH?y8CtOgt%~vS9Qg3uL&#7qnhu<782M^L>rbgnxcu$$vRSA_37CGF@9(`v6%Z1G0%qO8&_^N@`mJj9?JH#>-o<3W~A#Do@BOIuKCC-Ju{krlke+#>_+Nc)c_>#2`#v<o;g(1PEls<~-7_p<FtFF4>a)2qpYQheqL!PgjofK!R+GS~gEZ{yx~5t=%h*yFlI>u&3#e0-t}oV?w>*^lcUFrRN*CZrVxlyCHucbFSpph@R;`?;w3+F+Z@E40=^kTn!LsRrEGe+x+($FZ|!o)XXd}jbYK-XF4*#>Z!eQy4vsl`Vqf6lhNn&NAvqmTfi@4FOx99L4iAb@}0Vtk^H<2=vMBa+GHhXXM^mbN4;(p69}L-`Nh_4Ky?UDV6k!SsTzUMscb!8gk(&y@l*swoMunvPMzVogScW7&v8n92T3wULORBhn2#w7&#k1(=0?qsf{?xvW@ge{5VBrKmN@)+2#C~Uodg6kl_pG}--fp=o4d;zNI?YXam?0VKP2}@e;lWO8|1iNLXMkQxChy}E*X}$P*GA$L&fx}Ns!~>Q{_Qqn9S>U$YY0`Ifi}KlQe>)IzBl}02~UoC*fJo_LE8CF6{*3ho{cEd(C=oDYf{Sq~HD=IsSg6nDuIB;$ST7TpG=5w75+2)q%ui^0L+j)Kz5N&&VM1V&=LeX$&H>qji*t4y={8V@gfbx|2wh>?uXT+8(D$ipDlQUehw_cpt~xN9-NBV|s9F&XG~PyR`si@hvb7Hr=8})H|Z$-rzw!*CY)|7sXoTBy>|kwJOW>TomygG9-f`9ilk$9;*x{e&POo1c|*8Pl|p%8GZpRS~F>%Ecl5|q%2`f0lrRUdAK3RtK6uV>e7NHw->tdlaMpi9EQ;Uw>OYbaGS;|X`k_^r?uoj@iAwPx)CqlGmVc<X+TvQ98p|~QuMS{QRPUQIaSjTDDY(xPB!&@KqoI>){H{rGzq`0Lke$^_)Tr>FNz0$*hhNg?~llA?UlmgS9^MMOUz;pS*F=%)pcD@zmx@9+jJM<v&0<1LdkNza%AT6KaCoy{>5E781`|P&7?911&m0_>Bu;0Aj=X&-A!R0>c{>ny4q{xPYl92E`$84ZCLnTS@JoG5mF9uN&1E#ua}Q)%97M1sT#*U^UVmqYkD;{l{?lTW5VJgA2^CpILQzk)pnz7sFK1__s0aCO`GP-8IK<OwL4i-jh(Q(Od-})eNjW?P=G2;*P;#^Wi@4uPBa~(u_Gp5kPcJU>jUkNmCy=t1+D}l3&?gCcqM-z@)A1EybFCfuCvOhS2sxTQ6>Xf;t9<Wth^nQ3mljV$%)F92}r^bn5&7He{baMoXL(+zVaqN3n%;=mrBNbR0iG!!Ho=K?9tvq`E#A>DTA_So25miN4e-I8QxSAY6*}|Xmg|Q6DyFVIW=<xA3IWyNG*stm=kZ3=0~-1mpPB+++@P)I3Zx>j8lI7%qeYbii{=dv}+yqa=mEm@6fr+X>!Yz;C8?{q>EMjjKJunrDk)TaT4M>8KJ@A!ADn0ARISwNx<zBPs6U!IOa4XC?O*;yEMRc#0TNsN1gk1Jo2`{U&6F=+;@t+{ux^4>Kga)u)w?i)!&cdVWPfT-UU*2z`zkek@(ZzcPgdCsy!GL&SAMbr%It<wY?GRWRjTD50)lQwss7HH)t0s#p`0Y5%zozXpm3=i#CF-pGFT*N}*|J-w<LG(UD=?IcwEmnRG+toZ$^(L>lN3Vy-oI=-myI%ThBuM8MvEmE+BYQV>EG(#(%UkQ*M^%+AxYh<AjuF%n_aiJU0JT;DwkO;^UiEty%+%h+wj?Xk&mQfz@AIbl*1Sj*ej!YIZljWxyxT;huQ0S(aPn*4i!hH}eWWkdE*(3yvdo9}kRYEYYZrF4*^+u-nMW_~s_5>#0G=>0f^^ZW}_gJT1RXc~39OCnIBpdza}4dd~$ltt%-vba%g=^N$^z?9xib@FN=pXizVe}xP<GpfgBuoW9b26qV?^0AYTgVHGhyPXL&j^d)mE&j<W=3OU^z*mt*QFfQ0Nk_)NXsM8H7%~2>(iW>z*@5`MgMemoECQ>$aKYUEGE{biGO(pgXmG-fM0e*Mi#Q*aR+|Xt4@U6oC>4bqOZxzWr`sP0i8162Xv=_JtbpjQwU0DN?F}HJehr6#*%`0bKp|B?w9f5glFYOAwuJ=ANHs;Jlf8ux$~GeZ%;u+DbnLjor>k1@@s03JBLXCmpeE6_sa_*}BKa;xv^AIyXqP7zU$nL4X#k)aO3Lj=VjhN%YAZvO>-M)B4F0VL7xy+-FRAX7y1qO*W2W>u_xb?x^eCQ~#uIQ@3CkZ)OkKYpQ~%HUwh~9`-upt)zP*TcZa6mwWfs)sE^7gC3@S?il44i_dh1o6GvJ~PcCuK~=TZXSVb6<cwLnikSl}KVLMkNV;EVU`wiAG`*BK*#c(eJT<|Nh-6DiLYkvwOwkI#v)Y`_;LEv>08`d*nkAB$9YkwpMp)r~jS_x%}BQx-85^;)Tg&?$w#ulTxijx%2LO%LU~Uw?gG#<BfzUZaPjzvL}kSn0qn2b-T?BdjySDeWhR*!6r!IKC|0lernt6KXX;RsjC?{2+`*=(sdc#Li9IOCZKPm=3p3=b0?$yD_>W?XhYPs$YhyJ+jt`VyDq-F49ZXbxf5*sI~Q!d=GO2JtSR1ubFtQdV3Hp)e^jXcTb>%LVBTUP%QLxBc<_3Jhv$99NLGJUF4-;kS_eq{1nZ>!45QAIsoXO@nH#_14fiEQ!-JN>~yM$+Z<acl+bVNwarfn_kfeG81^EcxepYxp~U*Or8xY0K&*<Mi|xxlgSsnbrle?4uLXH->F%&QW0ZVH6L3^}Fnt*XSBZt0D>i@OaN`;*bNSC-m~t1{{9p%!p<;rpzupaG(C=_^y_ub>$;L@eMpf@RQ6`K}6j-6-dy7-Rc%Ui@UzgYhArL{?a%G~LROr4q+Y4`*o=283VRvlK*m>2w>l=0i9f8?Rl$DM7;pFo>;ylyc<sywjq1nlwm}fwg`A8%(%^TaL<0uqQ@qW?X#dk^Z0oZ`qIdW*MA%(ow8l`0*=%I|$u8FCukbsX|yH;El^aT7fLqacNK);&N4!3aNf6OQL-y?xE^Y<*Qdqf5~A)@=4Lz#judouHrf##r`_eFvQhGuIlSwN)?<`Ncp=3^EH&v=r}rnzcsDU1AqQOH^G+-p%S5llhWcpLk#Hnso#6wyAC`&IHRC<_+EB;TLnWde@l<eXx8xX|<<<-Wp&djA)@wPa?EcUFxB&a)(gb(56t>Q@FuCIigt%2cedbu3M!l}_!z`&gN$xBED^B(_dWHqxvZ=0!+?XL{_AfE6T*@95jBXwNKkG~BRD_%q`7)JVnsKy<m47bLi0dvD9yv3c&S-D(PEZVw@+aWHp-cQHP+!&M#<<!RH96962@TdO%50#f8P8D6$$a89$BI@11oZC{R(@vT^lr7MpS?=SGGFOkkFMe9qeyE;wOx|P+5EurG6@-5p!Fm0AKjydWDt_X1gYn$do|Bov~MOy%qIpo{}p>0-Tbi$RA**<Kn#A}+&)hdp8QC#|D6pJhLwd6H}&+x(B;sT*n#p46Ns~W_&FClQcnMN{#{)o4H;+4JDmfaUi@NXRsgi6dVfwH#4XrZ3JHtY3M|3;or&^fh)MciuSQ)08vr5q`U{AtP-?U9o3$JjOwjVk1C-GP3~W4q7a?I=NAZ*0I8Y2JUMjdG%fW?^4dje-F?V^wKl!}MzvxyT%5Iuz%yYduOUi;^ITa_W#KXA!y)HbOdW4<JIus&H%;j$yd@rQ+oMZv3mI7?LnA@d*p@YBW3kU&7_K!_x1%xd+JYgDUe|k}7RZ7h-jM<D1lyVW8yPKmzEHDKjVs>G<?sDg9;Inz{;1*r%QOfi=u}Qj8DHg4!g%qy>>DFA`C8#j@91HZ|?6JEGTc)DX>;slEy}5<~AppB^57-jf4|u*QyWJD!3x>1?_FsSJv&<uV6?E0$+E4!slD?vrv?;}{=H#o(Wx3QWt35$3PN2;_hG2|td@lVw4;XEG&2DI(OOW+Q>IQZPc6xSVTWD#?XlJD1RwlM>F`Kwu-m^HNr^lk$3`WC9W*Dq@^EYlL8VHzQaUOm>2G7!BH>$Ip^kpK|s+181XMFtN*Z36i_m-mgtfzQNE;!y*(m9HZzPArZYx#OW!Ws{+r~ly01WL%2tFJJI)Ig*s(7xqS_7_`Iee;n|Z!P6+CP^DRgp<(_`vb%3@<)GUPeU}esm%W4VDAZg5)_dOTaZUiF-^uF}2)1pGqs@H@2XD;3FqNW%T4Tm$}vI1VTH_6u3AbO=U1OwB6nIIMom<AGeVX=Fn6h~p@UbRW*reSiI7k)@i%h=p(SZjZwnWi@#+$LBspT0okHj4{Hf8ufh5r5+sdGdCUY3>8pp^+9j1ueoLpS963i3V*5P4=6J-DR|i3>x5|ZT}*4rt{Qni=P5$@?+w_qZJ8CUk~1{T~bQv&&pZoOrs|n?PVGXqUQD0-{q&IwtO9D6K9bC=qu3Y=o2WUjgUTI75jFN;<X>3MnfmSfv_wr<I0w!v-`HPrTS!6l}yCEV4<fTeL!*^)%JcS-@r#Pp2|FeDtgf^(laPg8=KQ%@#0in#;7)dIs*bbeSn0Sjo|Tu6h@xnwM+q9ZlKGFsrNR@$)7)U1F1+v8!yV+XF<yc$i8>7$xDo(Te0fzYbbm1hkE17wdJWjLNpc_%3PRd^$qhOGEuw>)UD<0uO}c^0jq#6663Ec{Vw-p&#upVPR0>H^gaRg8(&IE%c*MYa#OmY`d~I9{uMrIHZjs@^W}ms@7zTbh4?ORn=j$NIC_e9ks~LQ&GjE2BKC1gmgD0g@f4{46zH@#Kv)fZ%yrpB7y(g{RZpXK?%)x$uf{s17K%BNzyE9B>FUT{xOUByjH#ofYyR0S;=@E>^i?dKK=pFa(i^f)Kpg?KXfVNT-IbuaD$wdp(g%9YZF*Mec@O~M*i3_&`EP)v!umK%ZlXX(!SJZZJ=|>8N=qW&RaW0d^cG3Ru_pJ!TA&M}^y2#o!&|fYr6EFusXj!s+G3kJWcIhAhx4Yx)+C6W`gg4Z!`2cCl`DR#kWWUy^oU^yF~l^MUx7VH158Ah31)48Em@6q528!qb074>x(c#)#T#CwE*z3H#~_B4J2bA6&vyCA1RfC2=wd#mkT2H=sdwU#zhHaU`^_Nt!FC4`3~{&yIuG6r1jF(Ya#;ncxQD>=k4Gc$M^caD9*oc{bD@u6fQ{}%R`c}cv?<tAp&(D-2u^4fV0mXt4-hC$PsXBH;+?gN$OiLTMwG}JHA+%iVtBfaaf@5;UMpwWO_?Zh(awk280=CXE{RL*S0gC*ISQD8^SuVt&=rgtGyiPXO5iB_ZDmFZKGz>`1$k7kg;j$=Zie^VE&tk6hLAxE5tKU6oZtdIL)j_N(j^pQ-Ha(SP$ji~nfv$vL*1IYxw1*Bs+=f<-2(wdk03RXjxdsKb?6^j#p?_VMJE^Sg)ZxbnsC!M7+)qELksEgL#_agk6KHyHx(7#uvi(7s)V8-@8Gaa8#sq`5ooh>LjDqESPX%W`Fe>t$+BbU2__?9-jkEF`j>5Por9T2u$b{zBjz}^&e7-2Gt{q4BU3`8Qr|gB59u=1AnnI@Eak0N-4?5b0uAo=r%GVxK?wO@@Xt;IxtrJ-C^V!yM1bA|PiC%b8w$4r!9=XJ#lTb`v9D+r$}bG#;@`B)-*FQuBs{n%3~*7C$Xw*o6ql#|w*3eR$63+RsyfKplerH`M^5F>5fM5<ul=%n;V8*&)10a($OLJL{|*Px=b1@9pyt35aRsL-&meo)zL&Ykxf{-C6aUbaM2N{Tmn*?2yX;L}7nRV(WcWmNaNa!Q86AbFYruH+29F^@1E8-ju@V`r6_&=Qj1c?NBn;BgN_%Z8;om)f1iy}t1gj-WR&FN@2N)uIqmzE`Z8o($=9*r~*OPt3fhlJ^Se2_EJ1+(9KqFlD4htcLbOANyjHBvnF!SJ47lchQVe&lVPZB%o6~oQDR7tnLYaAEP4!4q5z?oY++zjuqo}013%d@Q@_VKLRyeA3J%<ppJDmYZp?Er~&f;K8)I2~j&?^^u>*{x3%*j^EtBW`TCm#D`)Pynxl{BXcl`lzBw`z<``@$D+&d5xEaR|{&rad8u(=AVxQ!v$XAHVr;xPX`P8J>Gz;kIvb3t@~B_hF>EPkG?Hpvwgc}hiv4Sv7j8r?N)(CJ!hv6Gdit7I<Ot&<UgP#<-%iW<W<9yAP2E|)y5SgE-QYu@_pM&z_*Z<3K`%EAh->k;sDAHWfCK8OTVKBbAin@(8i=qk`+)%XSTGw0&BJsbtqKKMR85^*ZL|Waq^88=7fNJnSmO?2WBsNO}+~zoRdHcOKF1;o${ob_2+-cc@NisTCK;LSnYT|wW8JgN99ak48i<(wIslj%1Z?4H1D`MbbDr3hKTQxCB60|&mLSzUpsP@n8qs+dYn_>heoRvk&_#6AAGqYAe(CF5%n<M9N~C>KP$sZntGTkuX=APc74J)DaOz6cNMGiTk$TipfEtghhrnNBk;~ng-LwbzBFBC)66#KNJRvBGRq%iFo{n#_nLuSOm3Tb-*ksV<!Sj(czp*uP~jN+2ol`HU*Y(jgQwxt!pK}VYG!CcW(P{SLv4#u%{mRnqD%z3HmI=(w8;y3030TPP5c|d!Y$4i<nSqaaVtztDuAG)3<z3z-vPlRYxr}1Pw=)Hr7LS5cGezazXH}`AL?Wu?;O$_XT4Gb3X*6l3QZ?^Ha5bHX3V4=87y)5t2poQ7{BY3sf>9q^82=$M;sW8%!aHQr`mJr5k`4rGkT0?z)1#7<Pqg8QTAj%6%)`}QQ7q7BcQ9nvhxWJYLXVcfoZ+P6boV*!MfZhhJcM&ZzT!r<z%t<q6;W~0!w(bh=G{u`v+TrnV~*y*#j0d<cN0lb!K74Tp%YY2DEcY88q4ogmXYi8-`tp3Nc9~Vt8eU$ssR{z(`OSuat_Dxo%_~y7*BJQZI0il3;A&fOuO&JHeIf0A@qqa0v#57(&9s!$F)RmwjY!O`SijgE<s?+N;KR@LT()%g`+GpS2Gu|APxTV7ARVd-}kFCpHK5Hwz^}h|t2$3q_&pght}o7Z@&m2Nt$Uc6xlI8=b_dveF^Enymu9MCSKEZH~$4D`M0idna7w;ld$5-P>U>q$58!f<YyPQ<UmHPf@ZPe^tlc-XlcdmY7G&r(?F0my?5uWQaht$liXhs)4ZQBy6;ra{?M<Uqnb85obxiNNwFk*JtCY6ZS2F+m09=Z8>(CEu&fxzS3j-W|&b`aY`!yO+u|jDiLtVA0uca^ye<vs)IH!hZ$)x#-E)4E7JDW29$ifk~O+gU8qG*gfKi20~j__g)wh(D-K+y1G&<kZL3wKSAoFRjNS!?`Z(Q!I#%9Tg1Ye`EM6s!B;@qd%zQ-I=~Yyh4rROPuRDEPLMf3Vp>MVPJu{K{Ve1!zyi`GPQ5xK>>r1kZ33$pgHhNS2JgUo>t{3z`Dg-))<p=0o6WN^6$wFx`($WNlnKT&N5<V(`Te5+4w9+ljWrNv_+S@Fd4Q7yDoaq=cxRV`0Fwvvqr%PDiU~7zDNpce0Xa)~p-}H}=-6|+cSbBiD9~u;tc}GMr@4FUyp&Rs}7`8u{V!fh|viue=xrqYL2N*FTOal=mVlPjKJt3W&j$5HT%Gm;K>?kwD`4PE*S4qLu*rLQ(=?E;fRhRlub~S%=m&M+8XG}X;!!xZ0wOkr+p0Oz?$W*;b?KG5_)91P|AW4a;OcL#9)fg=D9Te=ujD1AKd@5&9XG-?pMql<*(Ks1X5S1*(;j(D>eR~iSx^CglR@7j;whIEEYbR<NFiQZ`viZ%FxAJLAy2(_|t7&D?IWXuMsPX{}?QHK5r@Qg4p50|V!={H~6ZMJp;$U&^7gfF)U}cGb4s6;~2FxJlL*+BHk+68`>l-4*&q*iHpOK!i%)sSrGAm-0j7#F<xN&cfih)U&>MBP{GBi^zXMm6g5s35MW1kglU>FZoOwp6Q%w4Y5=ph-|!G;VYyh0K~b8yjXZ{gV>kqowe!3(JQzW|;I%eYrY6sgQNdWvHKI`a(TD3xZ}L^;spT$8=p4$nK0jq-L}N&~ipR^8!xrjEJ^VBWA5xGrQK%jdL?Cqwc@F^0Z0gEgix)3n*Tn)|S7;`tO_c(k7%5tK<j8wrpBOg$_bz#%YqfG=y`F$keRSg#aufYbdQZf-;ZjCnkM<?YbeKUMU-UyQO0$sowWa-tW(Oo7cQozIzAQumJ-V|hn6IYC&`6d$OVAY=|`kW|O%962Je)+|n9s}0!ZgOsXY(O}Z%Rq(#WBCqPN_4izht=tN$cQoYUFu8X9Dn6C~vec{{IQw+(Evg7)-v^3MIXQl#YST3QWe^?Riz9BQmZ2`ifAWoj|Gh&xjRS=%WcR^245))yBzMe>YOzS`(yKuQqb9H2t0i;sqKcsmg0AtetH@U@JJX;|6d$f2@~e_|sKQ_@mm4wNm-!Tz_8~8D%U-nkW9mZ;!aO(wVI$d~tbc=l%Dt2rCuACLo;BlG50r-fP)$LfcDwRHHS~X|mdTfo*dst<W|Hw{A7maiDzz(U3{uw{4F^X-vCMSZ<CnkirqWVD2QlPaTuD+&r5k;vP=3l)g|z%QB7$anUP@Ta@<9}EtdPzxaqN)K6T)gNQhnkQrD1rO+X`s{ji4M5LAs$0a<W4J62ljZNNMwC6lingi7KG%K(csLHHpLU%}Opv#JR6!6XgTx1g$4qPS&}_tk9pQvC4qB`=EHL<Eg0cCmRb3zr<A+t=IK7JTw-4lJwu6hyl(#_VYX(wjfkr@Ykq__4_{|RX_ubqy9j^zuEvk6<e|ZI-w=xfzFk4@FGdnlaTEGk4I~Q_8GEDF-9Rr0X{3QSkW{P_prg8FAECkEfA9%=Z)*X9+I~%G-cKL>+mZt$axV^SV2ef#%wm+d$r#FEJQ|ZSQsVF68Sygnsu;qO=eqx48%y;i$Qb3`pylG7tUQnxq7!tp20(NjbZrZA}q-|N1Sq{Q%=F|Rte7pIj|M0mdT85__~~~z788+h`_Xn@{4}0R^3-x^?~;UHh0pE*UU;b-5$hbjHDWNA=Z8-+B}O4Tar!*Rjkp#xJ_ESpqSBs1ygNIJ(JE#el#+knnt_1BrNP+fclWqrdwN5GRnlpLVc<Fl8>^@U<s=;v6m`r5=TioAkHy#ca&EfGL$H!$VwIH#j;dMy8N$<u;`vgaZUf+aaOX`Rs=HW2yZdlh_u@F6Qf+%dJ?F3FrRu$OpgH|H|)M3tPruJOqF}r4GVn{Fv{jkBWsG&!}Rk;;z{E;T!Mx(+^voV5K2S+`;5XAw(ngC`>DWpz+1vrU`B0SxLbMr6CkaS&ZUok39l#K2E|RC2pSjX$d(NqgR#Dmvof%2!w$!S3-OjZ){HlyMVq)-Jk~(la1Xx;{d5UDD)l>$h;tLWOuvr{*n-O>kv9v2I2-T>Ryi4stW7M3`DnA!97l8|;)3lBHZ9W~(p7a(Pcbi%NP_RQ%!RW{U6>-!w6H9(5RFM=5kSUukxAcpZ7gGXR1ji?J14=#8{~JOMg4xj1&a(^K+U{$f_~F1$t9dj2ll|410RpOa~8k0E*j8%R7&#f!UqA1H_m={rAX=1q~6RSa(;4d9J$-6L<##1BI)Lt@HiwEsx!Za6^Zp_e!Vx>g{}@n&hnT9cs<L+HhpJ#DstCnm03a$JP9r6Z@`EOQQAP4^fnCDDvl`ZP@D4eCKSbGNi~1@XpkM*3yPxkB+U^_Mz`BUF#;907<JnnUN;yaRM>5Ey3c>}SRROanHG+CJ{ZE1>RwhcAx4Ptl}YRlQ5kLk0^f8|{-YAWm69y+D=EvnRHBsUEUVE1THS9!KO7adCgxr59|$IX=~>r6y}mhns{Eka)1_pQFtLCy=Zz__yKnW8iCTLQJR}73z>C0)z+~)|*2k~i?fwEoSAlwX8r&a@bULXAJvMRT#)9&=HV+ADJCT@mtPSh%rjt9S2*six7e7;r%pM!&&YY9t&m48ER8oVCOD7&pjW26J!8HMsThk96E()vo(ymxZ6di*aC!2HQE}ivmdsrZEggw~YT?F;Uy0|wn7N1y_!6gSA()cY)8)GYvJIeY7*~-+_JuJU-#&{wKV}={UX#~KR_o^|m;Hlc)zwApExLqk@i7V~BT6W4N7M{2Y8E3`=2fS#SHhmsX(a`aVlDvoY7PD=r0wx4tZ}jUgB6j#8MapNF#h6=w<|N>}k5v=Jrp0nISxA`DOg`&TA!J<8QnA|)UJhH$l%PYfP$3okB6q9!HiJvBs(q1YxOQL~Db~7EXM|+22<qYC<djDr=A))b?c^0`jlk1yh8FBK3uV<Pm8ocrga-YIewljj0;F#$(~lKp%H@DO+aNRn0X}wqe<!=clepBph&Ad{232A9HGvjz4WNzN4Z0|29A!upxSHJZf<%neqz&VU@Gx#fKaBFrs)g<ioPbh0c*Kp{bhsY=+oavnZmTwq7%w7qB<1Q;Z#kMJDfzEJfJk;HY{Jybl&*Z(-r+mLV{f%_Hkk%fg9u<KRd8xslKwSUGN9p0(P+2A3a1$<gl=kkYn7EfyV=M>S5|rpczzY2zZx5PlTYe<144-<&MHR?H)x&$kpJ{kn_fLfM%SL_RGsb`QfeXN(-e#wBs<16B<R9#<$X|?fiYWNx~4<3!S3BoO6W97MhqfU=|t^1(-m6=?CQkgyEY^VarL&ErkS-FqJm@rW8I82au~70$`o>dtix}46;gH?Yv5>kG^#55)rClt4TIH0+jrTGXNWxQh@zm+&pebS@<6~roBewk=*FiB9_}KyM^>)w>2h)^aC^jv6E(1mOlDZU#+JK4&FRf)?bau?lp;$KAY|+gbMO#@cXEv)gaqskaQdarec7^HK)gu@T)x5MLZKs>)b|dll%liyPbM+6YY*x!50&gNlE#Ud&>T7#pY>J&vH#<tyujL1Vre`Q12!862m3s1&rt|G4Dri6#Zy1&KdBhZ7DBCw*aRmXyI42IINVc!2apqAExWQu*X^Pu@2ifx`7?U!goVw27Awc_pp+Xs8^evMpK*9peNM&Olbc6XMkH-H_@@2G;(cz`5e!1w?Cb_fwdm3?>N*fXI#+It>SufWQ3}j1>`<v1O(=a@q82nRUQVl75PITVNc;Fq%sf6Sh8jRdw0f!iy4P5&{ms<I+dd4Q74U*C*v?~37o{vlFE$4w&KE=^cULdw#21Jg|GLj))pxG{wmJB{Vu?|o*FOhvuA794`(3c?=Ec>RJxiddvk(LfyGJ1VTHYay&w{E>Z$Fv~$Ku=N6mXj=a?o|%BVAgqQ(mZ_eHw$zQZtxX-$}NL$&EihgrnZ;#sqLE?>+Ze!g6C18Xhu(ST(29y7vjO>vYP9eRN@LMQ28ct!_Go3$V&G@4B7&yUffr;|%HB!NQUr5@NnD#4vHGR98Xt0g)JSqp{jw+sbzhlq^RlNUM`&n=fxEl_cfeBT$1oMXF3f?hH0zY-}A@l;XJ3QN`-H9MSLa`;p^eqiZsDv!Gl(9m5=&X83!Go)2sKPUp&WBs}6O3_SC}4KFbvM6ahB9J!4Ch5E>A8z4q{dj)@p=m12Y#Bqt?#`j!oT2|WPoQ6Usg$<K}ohn#lO4R&ia{w&n3?kh0MqjB$LfxJXv08A$&@;P`zAT!QG<`y>uE{ka+D|oMflJuf!0N}y`c)R{tuKX@7_o+IAQw;{w3n89`a=(#7Y3qa*n&2{F|KgWLK(h{ype(9^5wXza&rP<lfqNUjt2F!gS0rvmm!U*iLHvmDeE<-SdS|MC#J@tDw2NrF{!7+Ak$qAW;Xbb`mesTEl`S<@LU5$^_QqcjH=U?<W@s6=}v)3Yz_V`uB4*1p3R~w*6?E+RgXY&gONbTjO}s^KQMg)Ffzk%`xa*~Lzyx7_j2&G30TwG6$Atpz9D=W`^-Rvs+r_MzkFChz%g@v@o7?RROl|85M`+HaAngP6!*<|hC(?-nk_t2&xZZL>Rq~J36nsbdZh)SV3$>bG{M|`p)7aDk1rLU7-Vv;hfbjt1XJxyaxZcYxI-zrbfRjZi+XSF#}iS`S>IzO1M&qCnph<n%lTLi|Li9#9$rBnrA}ayhP$GmRz>(T;2DMy6MCQ!1nc;X#}`)<GEkm`#CJ~x3!6~%uHVvyX-Q+~RuOI=WVti$qOL&hoCUGX_x-sDZf)w_Ug~~}s(kWOOZ_A)sJL%mi3G_Gq~u230ab=>nWed=9plmgtFo?2v`|E#3uMe7kt9{)Kh6687*LO6QCku_hB4v+Aez81i%7tZZSCbn^U2(LC;Fd}x!8GpGMW6vK47JNqxKn6(O;Pg$AysPe>F^azBFXz=s_|;$X?UWq(V=jMbOCnHz0`O(phq0Ztvc1WO;~KJ5S^0LoN?uSnicz{4@|^Pm2y>GCe)}BDLXWZ64LcM3k3TN5I?z$6(Y2{KDU81<PWsvWNZ?a7VXNsd^)9dl}-z<de}B*f(rb3JSx**V_>0aGf~NDxv0;XyhT0yLuKLSFu=C&Z&<3WoqD!^brtPqA<7f7&lX3bR$;^1q2R*DozAvOwZ6r8)SUG3bUW^ug4@UM8s-wR?XoVxEq5c;fob%mMBg6TMLKmVB+a9TzT*QhApj-P*}0b5v(`hg??zo6m7PQcq_^+6wt-g1A+zoTZcV-JE{#p{3WHid|zVp^Gi6i9n0M*2@#O~O=By8c?2``{H~XGXYDoQelRzd5;|CDC}U%Byj7fu;ECks<~m8FPwdbpG+}S|r74(MMhs{E!}eiyS@Sgj%k=x#SjcwlOE<KC-y|``CFcXBdMQcPmr@q1sy#S3ly@Z%C<9~Nz^<FmiSQYfsh3B8`e6h0G1*fuJauI52OdzWB;q;8ZGXIFv2g^5vy3`9@uYTM%az9dQjh5<K}w8Jai?!yXJ&eoo{SA_7phV6ER0|UYhkaOZ@jv_{hw>6uh2^&pL|<{i@Y|Xt<{LEclp^X+UbG|;G8LM&jC3ow%#T@Gf38f523IVcAZuZ@MsNHua+y%0(5@q${12)*6zi>wWdfebpd)EGpZ(?|5c9SJ-as&hPe`#GsLoySDFC7?uV4eFoFwuHnK*Tm72hxpYySYj5AGGvW2vKuTC7ANZ86O1q33S&3yo_w!#u@Ny1`blLh11p*FKNoIfH9si75^4E;JueY;FD3J?Pk))hOYC}-Z=5D3EP1rw}jbX~*7bg&9D`e}is38vlo;#>ma+Oe+YX-kZodze5pDq1nIE!r@aM;*=VD7e&PLb`)btd5nfhyyVsA4Avbx3wcp-aiC*$skGTE<UP&l|7XYUPDjN!J9mHj*pIRapH4E{PViVz#0aNwQ;+9c`B88uQtv%%oQBnyR243^$yQ?P4@Q8Vi%_Ck5#YB;$q8LsVm6Bw4SL+>Bw8sy2o+7)n*4fqxc%o_2vUMVQ^M%ae<Hd`MAoS>-+l0m$MD=-U?`2T{`#537l!PysYWOCSU@;l~7@Udpqj{Wehm<j7QD|kw=TEwmd{BtE`Ik`*XpNw`l0BwJ2xzR7ER)e!y7>^NlofcOfNq?GwSUV$p{TPBI2tnM1uDV1mH!E3}f>1$+DRPZLoEDBDP8epnUi!WV-|wmyDQ0Foy{xDUknJg{qubsqcJN=n_+6pQK?QHTEs0ac@lJhdd~<E@bn={l$#BQWn8smr<j%bbA}$w~PW^U8ItDHH~}px+Q|L}DN-LbuG4&FCjbZsK&;nJkWnRMKOxpq`V^?%bQbAw5~>oe~N0G16n`|FYSUxCzi-sc#fPlN#^L0C`RGo<j>4-#V&7N~mw5ZQuzx72S<gsbAFR@`IYbZ^;;y6%`OLpscgKz(qhL@iZer1drpQ4Do<x`bV4xR#JIQXOrm}-C)4__!{dqpJSC%{rF!B_u+2D0BR*75gX1H=j)HT-_Q=O7(@rB0KeQxY#2RHiY3^Z)e#VAH=r*Z!I-sO_Im(M=~R2QBf(~hO?Ra!)G(>%FwN19%7R0BEh27lqoUg{iM#+V16n{uF{JDu#|AAxXJA$W^B(mo69<B+Ps3th92n|Pj;}H2fXj?ta;V3Alz_DUXLO5BM=9%bYEyIcxa>6?A?)0(=6<yJ6->U};r62I?leQdd;>@xkv@D;Vb!ih`(F|A7X{C4D*XY2GOst}=QiD9?gElkH^6}!F!H3Gs4^NIa9}|jE`s_8#!MG{u0~3x1y9zF+#*UMjTyl@IF_`#gq&neHYC5^QRn>QVD(brzg@P(7rosIpp#v*ylNDOhx@HEXD%L|22K)Fvp6oAb8AM*Dl90p{ZZ5|8d?#0YO6Oy2F!ctbgsLEYlSqxxh1awjw}$t5_(`6ocz&8;tb-po?<1czvetP+V}Xm+e|SqdH}NrMynjpcvDUBCd`F=RxaSeI$vwomEu=e$_*bT7Y?;|s!PAJ_|h-53(+l_xJNrkGqeY1-@G7Ty#<eqa03JsrB+SC7rWbwdn+o;8}daDL93Hx($+chWn6|jQmXr-(g5PX|Fj*Tq@g#q<lFH9sIefcGv_%qUq3e3E)^H~N*lpw0><Nh&08rK8X?UJ{8cF$C+I8<<1>k4^x<F;V$HMDP6yr6WFM7k`pkm~V^BFN5H=Jx!7;0|G1g};bJZ1RH;0oGNIimLIvy!haq}1oMNh4&Fdwtc;j~44Dg&sph&Fe~fx=Fi9?Uu1j0(l<46*MjEvnMkQ?jL-WWrSWFJiGbpYw1Zv$OgMXVt<M=9bgLa2$H!sY>5HZ$DLQM;R|Y86`s7uIGbjw@$xRMt~ewY|NXK8J)E~*a3h18polmPGOPx3ix2E&1{gKczQ63OEB6=YIZ@ZS}0vG0QUMu95*>eD9r|$w}Na?Znj7aHIEs)B1rOTtUuH%FH*a_g#Enw(LQfxLV<?29SKLiqmWZp3&5Hf9uJ?YB!)A-&VYtWBbj@MO4~>cC_n^~nKu-xyV=m_rWZc?hMfz)Kq2SJ10dFHD6l`BtKuXBatZ4O8&Y0lZ6ee>7zHZpQ?&ONdf9tuk2r^RZ6FuqX$CC+DEcuLSvYOX$PhrYV@Sw><JJ~fKAP*^qyD|7JH6unH(+IZ=!qHFA&R%$7#jL9%>8P^L>tBT4<`4_5pzbAWV)~(hlDL}W&jW}2Yj-tB?17;+UrdYwPHLWopF=b^N*;gd%K}BGUe?DC{I;YDe*w!o<hIxp6qzs*zkRqgv0Xfbr<Q<3mS_J2dN<cd9(FXVEmt7fKnj{Q1-pf=Tw~+@+i}3_7pZ{2>k!&TY@wbGGThXM#&s~(~`S%)B78_y0Q07$q}NZ^WAaA<biT>&s+kZOE4(vMX+T{dBR>Xf1&fSUg@7&jV!WX8`kSci{ukZ8z9*Srk;q)n~iCqT5+(@<cv9`02jz9FuXd6fi9hXjrUKlhY&-rzV9(;rv5as06zAcyD*(1eT*hH-X1Q`SUHU6elwV-v~0|hpLl$`5Zq}VHk?dO9t}?=7L$-xQw=YKaRhNP$os}Bt~(A7i}Djp<^@XhKK)h0hw0+)miErGyaQ3o0%6-#Y!~fO?cgp)!#bpV@V3WrmW$o7+VnS=KKl%yV;c`ws76O5*VE1S1mt0*h#N%>Cy!kNp%TV7onDe;v#7<MRXh*$GOQig_VE7|&c@_Cuy~LEbg9Q3+ydQ|OGH;OI>62BM6g+CJp|Z2(r}JMnmBQ8Be)4bx|J8Te0RZ#MFgP^Q9cleIry0xm7*1`UPL^;cKDT+Cc;%ZPr*5q^1)rB^$D!u`<?{f%h2@THK>yV29xgqF_U^YE?v3w1wdXgA~zQX6^MJ~ZMw%OfcVkg@{Ax-lRHST<NIL`1O@{q8w!|2Lybd$?ePZu;9u}*goq_LYNi2bH@4L{Z+=sFz++sh4&~MvvtdFkXnk9)$|z11>QK}k*%qS6dsXTvv!eEh2|C9A6sQlGsx?!x>HLj@2*;d^s4|*j(vY=t4@*|_tX_|U3~@NI#Z6?_Bx>#8h1%Tilb(|>OX&(7Ltq*WD3U!OAcF|H-0FvG2I!U6O`MR{B4P)&q^eJx)D|-clM?cEL$-u0A+5N>Trr(_VBN~0L|h3HM>+a1tpjH<FAqV3R%<A7^H`PEcee>Nb5^DzV!*c$&OS70LiL%`6!kgMG2iZ49PQ`6%W0-TD98{e@nJMbS~#pUb~sHN>Jfckg)r+yXyd;9S*Hai(uK(YqwMnUPJdc@H&t1aQlo<?rbnh;_~NrQv@7}TQiC>%$@t&PABi9z$-Jz0041l;d6MUS7ao*zd059NWV6Vn?n<V#mIK<_@1uN&+GX5r(hNwW&f%t-0_cE#t*La_Gz~D&sp*xZWD!YQklNzTbU$0Ji2$Ni{z_^-oO2?&Tumy#hsr2aAEija0s+(p$p*j~9m%OVCqaee!4<f>XS7Vtqwtq`bC`Su!zLHzie~PjCNLqNE0+tX0ret6uL)5KVY=XBk&*ZRo!!OF&g#QreY5AZmf4=dx2O+Sw0s;al@A(r@l{RcU%0Dx0!I^wAx3z85KweQ)I9kqRDc`TRNdDFqZX3a05&C3<<|J5oKFr+fIO?_$g~$nB0rCQLSEEJ_UKOT97+xnfa6#=u^C)?$JJwb(b@o(*BQS4h+L^-IPt+~Fapw95DQdCS`l_an*;}H_)ZCpLat}~YWdf`tOb2qzyVbK$ZgbL^p~<ACHimcy5R}c?g|<TyVaP;uo#)iS5mfPmn&YlG5IHUg6vwNgD@SUDazuw`PRHkFPHk92`CPgI--3V7C_vHGln`fWA4D~Tqv`#lN<-;xbcQ@sN<;^*HMgr8z&8eUoWR0fbTl1k?|8%&}E#cezT>=^<}hQJ)QJXNwQGp4v+mqb~jq5?!)qA+&xmBi2Dsw5F|@6<r0L6Q&EF0TE80<N5-3suhOQ6FCT{iP4)CAwa^4G18scpq4hCIXFq6Z)+PjuiwKy#05c&#ms#Z+Tz&3Ij-}4fZQ?1iY&8~gPuXi<*Z?_{o%*ppnfXL2Mq&L1{J}eG9J+13qU+LD?-#~Nju*w+>#2yWTL=f;atN$t``1wd@wqM)1h||5EmWyB)T3afjxg$Z&R{?%G6x+&ESF-ZR=fgt?K)4gXNCkT?Ns6?djOmXmu&n)fJ@`{M}n1xyMPzXeB87NY?G{zM<56AzG@h9V~}+bWzUdtfEs%G*(hVLl}->5Ib5-+$%2nAT`Zv6JnL+|LxCd{CODz(p8vM=D1U;gX#1JL*#zew_2jxLvt=U&TNPuS#dFa;pARSMK?&q3=j%O5M3_8El=K)P1{=DI-|!k{=OtJ?0?YfK-70uVgwLala>6pI>`2HbcauS5SbCG=+67m{<c0MRYd*ebYSj0Iy~B*n@0#hJhCQyPf(ZME7+&N8p*q$JtFajti5VEM8M68hIWo0#G;*vPQqXy_1FMj{>8+)zA46!Wyt7n?C9lG}<=h-BC(i7aMMRGQ+u{5I;=lvDDvf)-cW7*on-3!>{;9BKO<Ul_GWK1xn_xjZk`vVoYd+#sxU2jCz>8h<Lx^9eMMFyr42RgsoyxFgjj_k~O>4CEQvbLQU!P7r3lB_U2_C<j1b9(NyjVL}QPi4XIyak}w(06gi&LzlygxsTr98UfVeMGib>OkBS71rWAq=KPt%&g!Br2488)TN7_|@1^<i}N{@rmgPCbh~SYrN6CZ!Q}s|I3XH^(~<dAtH%X5ZSG<y?TKSzPZN5_SvV2$QXS_z~5q4#PRE0Z-;<GvF9aqoo7Q9J4eF=F?i#RtXTFKEwPtBTolNaPOucu3cGsH=J*+_cRpYFI`if1fMpCrUuts^xM8P1-@!)sWCdg}{xmZT;7E%>>Rl;~Bc-K)-vc}IR61iyfBR7=H8#Vxgx5Q7UNwS8>|cihJj=WTf9otVa4TM5FcC}OM|;}G;`hx3fTUw7dgAKmv|i(bSPINa8+Uu*Gd<M+W@fPj5Kp@1EefTloJ;ryyqRUcVDF3-2P*!)K<7xoxc9v6+&FV50+ijE2%w9Z(miAr^^#pEcd7BiHMnH*hbQDsi5_valV;6*sE{QRA)uW8n|By)Vep*MdaAFgQeJHaSf4vN6?mggSE{(E7-P|n9EJB+hMPya)0h^qsqC*ly}<%Gg#EN5vht&8j{xUB#59F-t1(h~CMu?*aNlB7EeogOdvTae-{ka20QoQQ8N3lSA9U+brMYEGa+kfrB>(c-uOpdb<E8L|gr4RKx)O?vDu`$cr%T47P0T7TZ@{>3?>{Ncg-@a@51Ja)Y5<gdZzU#Vl*D1)!c{cuZXRtDY0g7#OAO`m@06*Rq(pozf}c%LP?G=4j!}H<pD`Xo%@SBdpeUj4Zb#h{<Ylv8d{4nhhB|qSZ++^!t#{J9>uWP@5uRzaz#Nrgj0IJ^$XqInhK-exuWF-ggrW0wVS}CFwC^7CUKx@xq79Df)bQ=2dk@1U|Ma%0o7E!ZXy<^|@0N>Y_+=iNemt?!!c6Gt?sBSNH#Y@;Y1%1D0dqp|xzFO%yoyNRe56qr!L3nqz9=a)_?8g?UQH{Y$eocZi2bg*?Q&&Xdsppl_6bVd(Ps$-aP@@fKRa*B?L&zL7GU*AzuKkKMzn2-koJP)k=hgH{Cz_xV>NGM^}WKLhbgDreM|Z=zIn|oeT~}18aL&K5M%b+pf_T;d-n6a3s)#kHvNhwxs80i3q}5NF<iV5Znu^=RUO7?3xh*JN?h&}$>Kg7!Hw;coZRMIf*;J$p$Ao)0tAV<@VR9_e?=+&vf;>Tm)>PW?}|wFaiU_GpwRIt3O2*JRUf6jI4KeO=?w+)Kk<j%FEW_9iv3=ZgQf<wBe8ZB<C!11LK3KjB|YLk19D2+I?n4(8E^$K5f?)t<h!tgc#8udL)okxtuiPI^8%^!m*WQJKSJtC(xfvydXS-|JRm)LJt(J?U;tQ%;h|pbymxcqK@8O<5y2+&GBvf2aREdLV*AYgL>1bXK7W(EjJ~p9GYuV{Dl-zi>JVZ-kS4R>E->-d^#mkOVP59!XlVr7sM3sHc+g4624CCQ2C&?r5=x5LLu=sC*P|nWv!e>vN}4iLF^B6=NjzaYw5qd)oq=grtUwJlZv$Nk)q-(W9#2GKbdoY$PwUNGo24V)cQ6|LP!iWcE=0ARU*&OnX^c_O{1oM_(^>RJx`5S${%g->v1rjBui<?PYVE?tKje%!A;SUV>_d(&5_^zMZj_Ug)N=loFv`xNdYnG1RmHPJ-xlS+{ebOyu-x_MdAekp&inqk<-(LB^5F`66>WFU9wX{ugf>8;-)GT-ZW@O@;)iI=01umUQ%D&<I;%t=j99~M`0HyPx*ewUVlKdZZQaLbFMlfQbJ)_`-|p4Xao=5DBf^hXVrB=HYu<WY20C!MD2!uWx*;CfnZUu42Scd!rAEK*$M)GE))L)SsvM7~mdi{jbFaF|Z!y*g*8LrA4|L3kve;n{n#5HG?r4K>v7ua-rS81=!61BN)JFR`R#;u!U`L?jQfl5uX)PXT1qQC5QZ6I7R&SDz`gZUcAC?y$bMf#>bTbEz)enoGD47=gy>%Uq$ZR!WJ{ZVnITCp{)c1g>2CK3YuC>C#<^YD10@wG}TMj=5XnRjQ>AZ2<BLJIr!I9j}AW=fCPO_9M<)LN|e#?FCjo9-)fqgz|Opv1&x)Z=??ieZ3GI!W18@=U0j{#;0I-Ell8O1Rwhq2CZ(nb!Xh=Ybw^mB?W<#jW7<YYu7(V`)7#%W!Gi##CFr6M2#jr1WLckwV5=7{hF!l)3lPTX`9E#FcnSkG`eDaZY(=aNa-N``d*#6VR+D9ZI9erSB?wh4E30wN6WiRd8Z^sbeyWLsC1m+2lbUn^<pJB%G|vLVKLrREibxb!`6#j}5mge^PqR7gBo?CGua<+P|@A!Xo6>q3onMDZHak<uFP^n|EYsNTqL5dvWDSnpTs3(}(r0GK3kgluTg;`GTxjL!=ZU;i)YyAP*no-X+?m2|@64(tKlyTHK7N2$`x5Xqck1FpCtt4jn02Log5cv@7bJNMu^ryPX;NHY0+-&Tv=2yDGmpf_UdnlJoQq|YUt!a?~URUgARMJqkon<y}t2WwDN774OK=7&;~HJI6+eg(*YHxKL%sEUG#nV($=KVkvDUm%tF5u|0ee|>rREg0mqn7ydv$g949REpfBG^|wqJ7~qF>;m_>)^VZj{gZ7JA>nm?8wW*+2-zm*a0PNYg&Yk33VUr|Nm+jClA2Nk{rAtLMR2RlzuL>tY972|mg739Hc=1MX2oF!S5Z&OWz~lQKZdR)h=^l_&Fm6fms^6y0!5#s104IQk>l@Z7Zb^3@=+x+(ThmQP)RbeT@)^Of_~mxaSR?U0IxyKKj(1~`$R_r-mtn@@0jEJISwxBzazxCDWV~_sB1VG*22pO0pYqm?`r92zfJNfA6y4tn>3NE*m3<kw_TT&@aub0a6|+|^xy&x7m9c%L{7--qNIrRNtKrd96PPGwPsBZU@!l=6e+=^n_khe1$o3Z;+@q9J%pZ>>O?(&4w1%f0HgIw4iOxNcrT<JGqGxoYj4^}v3s|Z3)F2ycyh;z<Frl_#JdO~DgG|vI#8O$YHcX}E!5!<aQO8$a{g-<4>cB_)3$q(G1Y^j*S7LNNd$MqX;c+t?ROqnVY*#iKR8W}h0UVUY>ysDyILX7Nd(t3Ep-HFlc?+fR$T?_Xy#G9P8tO}RbbK-O}W+jtnB6t(m5cvPBh{t0Iw^dG7N{dB7=mB4UoWV_z@#^@?=YRU_fiq9SRsgGZDN?h;~Z@;)AXIDelHqZw;hq6I@YCwjevy3y@VSBB2(v;Ilh~V4(-QedQuGCtNe^dCm}OP;IPZqcMTq(O|%BvV60_t0&<Y&McA~NAD=Yyg^DYxtt&0QU7aVDOl*e?K@Y{ub=Jn0z=g^ugME{kdZGLKD-zi6Drv*{pXuns+&g!P(5?7Y?m2v0Fa<54I)NMA~S_VaBwT)lb5BJPg!ZeLmBm2EW~V|$JVl#Y|joQdeaR`0Px6tanpz^WVQ0e>!I)35EWjV=q3)h|HS_AfZ(jNnQZ6$#5um9VxKn^r<=C+A(>^eo=tmh4I0O}g4z?u=BaF7EXdy|@Q;yqM5eBAFmWA+ZzVfczt~2l)s8z*;QXHP2jE;pJQ5UG3NRscU_<VR?}ePxiHeUUgimRn1Gho??)*)INnRZ9Lc`r%LkmD6f$mim1aKZ>r*SYff0x9Ka_u25gA&)OEhlrMC+Y1ppKN;eL(tSLFX)euY^B<MLVsN&?!e%`hwl!sHwD!I__F184W`h+3qenr2oE%)LP7@!C@y#gVICG&f8THHV#wmPO_IWi13bcOYZe=Ks9I`&i;bC5@5vQVJZX9*%&15pBCg&2Bv~|*OwugQzh-uNATsk9+cqApek@WRf>fZ#x^2yL<MLVTm?Bjnpj>2Nke@9MEA2FUNLBfz!)?y0D5f~Ru3zwC{cjs>^w!lrykI{73H%#K{w~3_r0H27;G8Js?G9UV)B{>jL+%b%-Y6C|W7J<3R~X9}eM+GbC5a7=b!0P<6ef!2q$kCX`(GbdL4uUTwFEpqV3T-o-c)cD4CxZ`ZtHHl%xJff_#N&BFJ=ztByrIRX}!@yr#147eESdU-E<}rgz$=mG-q;c8v{}8bmLYy(9(3d@&P;hqXbhh9o+@C(lh)~pTnE#G(>H+r^UJwHcl^b<VBpk&#zJKs_F^a?*L`H)iO)0TG&sAlhKT!Zbb>7LxPiPwo6lg|M5^lLQj)>XpDmrBE;aL?ysYnOo^PjSt#i@^bn3pC3Eu!TB}(y{cnvQ{KmaO%_?RsP)RnlbtbaWw&@+@&PtJ@=$oyPoOrvKbBg-{5*LU|Q!we$y$K=XdP!OFGF+LQ$!+lMctAyW+t?!p(adRoWcH&*?LCdy!0ZFQks??e$jQ)DV}KG`V5ISssojU$dC%I+jD(p1oM4Cm-2~KGf4U}j+X>KFc^2I+?gDWH3FfrOB`t@wm?$fqgx_%foO0y{&oydBI+!bBXp*$(?Cm@)PgGK!Zj_1Q;o=@#4_81C6XumL-tCbfb>PC8V}NN>7|rO-2V`Eow0eo0G)yx1>Y|{sr+13$jchjD^6Msd%EGIyj6n)hh5OOlfmKozbISt|r|MY{X3fGVb==%uvxq|V)yvaP6cO<(O-Ay&X{ZdNHmekt#f`~8G^MCfZD!^S=het6r6LLdESOBo!jvN?(M|;c^#qmFK3hoeE};gs{t77J%#QFz{;j}NQ*cQXDgq9r=n<aC+y<HEnqKsjC`_<_Z1NN-vC?u%OnF=f6rgHdnnDaPJE0rBkpTw(<1gvd8GN8P;s+4`7NFu2P2LEEFO6#kw>=}W7hjfl>fGp#2!Tnqy1)5R)6hB0`GIK|Ad~^6%E*mCxB?`0FaBm615Rbwt-FuBe8wQfH6RV)s4ZHvbd=kGzNUW1AFIDHtlGCtZ{D}UWnjqzH3}qwKRK(1^}64<Z9Q?WRf2q13GJU2$T9%s1;4B)mIWTCaz685BL&X+`rXQ5@jbks0{V0$7D3REYTDSuF7_jPE2|&Mf<Rj5Hb6Ip#$jVSRUhLuTEszAXCMlMp!nZ`NCYe=t=zOzMq*o9n;DPD!zlH(Tzv*p0bT(`0aE@_XNU1QQ&K}oSxlV@OV)hVe;16Dl!Qps*z_vMgT|wgB$0nmV__fN>C1)l)sU@CPUe*&$A~N~Q5kaa@?kwRLm^A3h9pR2C2a}xmJ6d_I!bw|M50a|ZP;^-h%~BbcUKZs4X06Gf|6Qo-yX{)RCzCyFUZ~NE(=4sM4Pzu<)U)&1RM#5qNpTLR?ShK2@IA68{??+3w_WBc}dA6bA66fLx#31wR)IHuqaEC;5W?zu`<qO)e0L2cfGmmsuBfK`Bd0^q!sH8Ai<Rea$Q$eo7ALBdW&i7w9Y$CO`70j$suKrd%8*UMo7TS&`2$~FDhIIPdCWM`9imSdCTXy3TIOjoCY}&O8KTYsFeUP)sm8ullC!1g1&lA9|U?JzMEmzlfba76caE~FB!sU*@^o1U}{yuLR{Rjghg@`IEs#^0*A|fNUR?Lu1PE`0Xu9)bqWc=XdfP$4GbI^LJ+XX@O4=eMruVXGPK$`BAlzbpo_E>sf=_ZM|SxA&FL%7_#N7Dj^sq<SZ`gG<j6@H>7en9M%4gLMssg>IqPweu^t~B8!rF-eUxP%(s6)CjO*3AyO)_e@G;<=wTv<0l8xG*os*I6I;d>04F`j4*l>g_C>*z)g`-4-T`C)vS7j^5N7xi@HHx!2PVePW<;Z+7jF1?}6DR-?f<n2#$DUw*ib)5a!b89%SkN;BTn;`E@$%_}vT9%#&_D!B`I;pV3P|gK6ah9%>d^v<`F{{lSO_wRJs*4UKu1WuA*3wDhY4YdvZ9hot|qN!OZQ0MA%&7^_?Vz`b%AlAV}pQfDZVeAiGu~$v8GrES-?adDlkpE;H5aM!ewhV{iQQjt%k2dp-{(AC=`m6@;Bs=2l{+I6qm=Oo_x@dRnz}5N&(GX)?S-!ZR=U7;}JF2=~TBhE4he7OKog>8s(<<-h||Kp^&F&aPGv!<YXlgj=JErKxk^B++tX5t@<;3XO{geowu5!$?U&Q*L?&#a`X?24CJGObjG7BdhFjA<@8aOdGK<)Ieu@-WR@MNsM)*ws<`2#e8P19IRDD&YB|DNu?-h=6_g#T)oS#W_2Qt67-u=OwrQ@VcPBBX!jhIbP){TzQb_u2R$57lgjpw@ypt1(T0yCqMTW<QMW?oPnI&plYpuPO3mxafjusV^qtAk}jxGlYUv_j9wrhMi2|G3`SnE*0e#tATsJL*!((yzbRx#?0jC_Q6tpB5p4vb8M9Ji~7vtg9$*<jf7#t)1FzNO1ZH!jt5luM`N$qw|>Q!FW#3E}MbvwotpG<?#Z1O`M&fGjf3hwVR)ta=2GF-xVC)OkTR57ujHYKi=;zW>{Q&T3Zf?lST>zxh=J_Kc7pgZZXYzDEeF*|WJ>?(BA6o=iW+$|I&R|1MvYba^9e-hTer)TwM{$e)esb|tG6D>+9s=egQu#0WP%l@Sn=hzKZXjO_0;LdqPadpB=G`u~+rTDeHywJ&V#KGB@M({3mO_<Wp+<^uzV2dp)O;U>vl)GcJmAdC#esHk*{-C3#3xPNa2n07m0Tivv7KiFbinpUM+T?LdT5Cz8Lcy8`txRH!B?FdqxCfI4Gsa7Cr7^!|dXu8&rR-4n<uuyj5WSEpJrnwKRvEd=B*jh-_2!#m9Br6JuCnk=kUS0-Mx2~-0MHJedL>j)Rps0YLY)~#b8y6WbbHeEmjl4_%4m0sGT|GQPmevacFg^~*bY!@IkSj;V;x95r)otJ$MPHrytfU$jZvrR+0+TQR6c`f8B;t516pE!`lt%p#H$c96Jh6pu4~z@W#>x~1%mdh=k$B7#5K-GqKpWQlACy5;-~v%CjiHiW%=3*rWA86Ht{{R0Se6)%s>o~ho9SX+HGsHLf(o;!a$TjuifH?Yp?ATOb|lW!ybAE<sZS`2DRXk{H_c?#?p$rc6v#`7;0gGPbD6>P$a?{VKg%29tdbeBR=tb%4CLB&^VpibHDDslQ=BR0c1=f<(95o{B&2$#`nwF~|E^|y20BVqJJf~;(u@3v^Xo7aTbNUZHgW=NN}!8wup6(nIpAc*OSEX!++6N%{|?Z3TPcsCEBA}Dt~e~E12a5E*g1%<+*nu-wN-axjxvMU9Kr+l_Jz!Z7`jHUmyn|sQ5HymRA6Fph;<)f33&{|$iagQX2b4m@Js@s;L=uw{QD_kk0{*sbsU~pMEqc!eNV+JqgTVaP>ZylpLym`hj*rZxvx`LI9?-zkqG#_JF__^?(nyG0u15ur(`rb1H!K(pnhYPGcc}P>MrEI)XG*8j}$PR9EN}(ro{zLf_(ZxH+-^x{-<DDvKajhP&xPkVC>4b#{~b(P<3$~ns@-vCZ6JzEvi5mE)|~q5c0A$INXg>Qyp0d^jrU+(?JkRWkBZXiJ>FmJ&UHR7y*A7lxW+LLKN8S2#%~U;UaK6p%g<+Wv>Gk=n)_i24VR@&l`;^`^Caqet)5o>aDrf1zWZ>tbsIdN(zj@m2VK=$1l%&X@v=Ix19$PD`@7tUVn64=ALlH*Q%U)m2RXARm5hN4QoW0?F5uz8psS1M127FU-m5yrW(=U=c5Ly<)g`IxyLFdZWJR=BXc8D<R1ijc$99OPXq_W`Um{sZ>jjO>k5*rF91e@`iD*`Jjw=zq=tl;&DowZb{4`Gr1Ub%RThr~6w!GsM*aLMa&iiW@yJTC!t1mZncaIEZkp2yc?du5{+{NaEFRr8VOsR|iUk5h9d+>rg2&}^S7axgw)*pQ9+*6DUbA^*pmJ@a)EwR40>R@Y>2*p}taFsT1^nPh$soeO?+)*jTxf)JoP;l6b%ZeCX2hc2WY0MgNSmMOK5a@}c)dH7$_r6vwF5$yx`vz&oH%L0`x4M0kkk7jiK(0F&=vXWW4eRyv5`;?Dd3GMlIJZNeBPuOI>C`xK*g2imA}*O92VuT>b$Y(VKXa->MipX#hy>|{WW6d86Qvdrlrj(Xz^u1C9o`(!F$j@n&17J+epJF8r+0#7@Eh3i-ka*%%eoP9kUGJ5a=%Y3U!{6wy&&=!@mpycjJCYPwpHyUdvNk+j_RQ$cNBCs^GnBW}740#r59Hc@5c~mF$qZ`NYVr;D-bX$DDI`D~u9JT6rmdF*UAmG-f_LZ8J(0Uo7N^SHWQ-aDD_4QX5P_%9TNTcq1|`cH91YEEGG><EFoA#2jz+l^r1VCJgAM%p44&{Z*h?uDFX?^9Z4FkiaV1{lYfc{(Ae>+f8uA%Wx1-!@a3mIj1zu`34j8NB!N#M7tc%-5~(CzI;$h218*%9SRrmo_x}iQWkJC@`-~zXuY4YMN{f;-|(~7QWjKHxt-_9`~59;*C<L%{tKk4$j<#p%-qLT_|FC1#~DeA5Bg-TAitfLZgGv+8p+Z^QLh>j`j>D9thQF198t@~3g?W*%XYbM0{c98h>6w|`PwwkKcChkZ`6JRoHIg|1ZT}aV!LWJihP^Z>RQD@%sflim7|DZ-EXqZ0Hh?-&%@#}R6E$JD1@DV)WJ1FCB27rbFhLbnc${|UxY?}4B4oYLS;T{dcXEe8I*`-_*97_+Y)dMW%<nFOT{g%^iW5LCC+Q~_#+okbPlo~w)j4`8urn`&p7<*E-G&7PDQlgw+aAYWANX60J=bwuxZ_i$YMuu{Vaj9uua+}z;(}#bTi&mfw2kXC;5;>#Y{dup&jjZ>~&vD&=?E2rJl0>k?ByTr5VkhX~-H;&klu5z^W~nn6#1{fA+}<UV4lBL1B%Ue(Mnp3}NHzc&IEIR=wv4#J`0hFzYzb-0&SJI8$~|ZXAcaf6M`iTm0Z-l!XKfOacqHr7cTDl$dl39J7#c!y;6;O2SR!Z^Y)0U7ZGCt$Edim!0AyZKC|IP02BHw0psS!C=2Z<2h}~FO!D0m3vbjF%Fk6Qp)U;A){?`?PjP7D3$a$x=V$-n&B<4Gymm{003Zzt4wO45roTBNGQXS#p-fTM<IE%V*>`XA0k(sCs$GRP$Q}Q735m7$>uqjK<&2+gK2kZYhgv9vt?o8dDU|e(V(-|r&l*QI_pO<mvT%5TS{22N~-v20PgUSMql)m(ap>Lm|>WGHMm_F(>8YQa8A!#{N6Z7wz+OZASK7l4UxX~WNHHr7O3E+Z=fl)Nx^Aa0kPR0nR}t8Ijx+VxTsaZ{HF)-t&UJ|^ErK#0OQPw$XcdV5T>}R52qaBjcB>4?3IE-S2ghr5}L1ph2~8)`J}c^AQKG=Tm!x!2m^*zSCDM8y%ZYj-JM5_?=b<qe(f-3jN#tE_GR9ET3zGm)|+KUH8$~Yil%<K8q>thcErC`aD^~wnOI_ErU*luV_h@Nq;-O@TtjvnN%n%Bl}yp1XnzN8v;c=|2Y-c$h0rq)z$hS;Dae-Kg_e%{Je?}MJ#i_TG_y^>hSee2?}^~D&{V8%oFO_s7;|ny!)>ILZsU*+r1fADW!o<d)2AErHI=CeALuOB-H|cmnG<j*ItJ{mn}8ECuDO-_65cjS;|chC5@TB3m<ya!U}K!P?3y+;LTlPo-{G1C*=4gJ(cgIp_2DFHqppq8rRT}{s+`Ba!6tP-3zMK5B6##x_2@J2sjFL^bw*g)GtWZj`m){KD1CAr(XEsMR$Ai2ap;CVcf;ux;@r=~jMqBaT3D<YU%dU)cMM=yBWj#ofJQExO?T8*ndfNH9P-{ne)QG!sPCQgtKRhqqNdxWvd>~La6hru0DEaUOm<-k!nF@N@24=ofGa9%&9xhP57ea<G^njU>-M2VZ3~TCPfmO^m&K5#SkL%K5HTe6<?nC!;rCzxW@I+W^NA2zxt<CX^NJtId{W%3Wi$A=hndnop_fg&#6O}V>G-8TYc0M11}pW%_%QUYW?imn;1~E*15u6thn0-;LS?Z&|DtYe98Y4#BD@i;GvyYQV6O;#nMg*&`IuqZt6;h3Dg49&x)wdz>H6X}vhBPLVGXAlz)zxaf-k)xs~-iQwHAN3WSpD<dyS%@OpVMgF<HFZjOCi_BROSl<b0Qid>%*usnoh?%TL0oKRr22=GAm*D{jIk{(zv@YcUGeV}{z!WJlFhw;3?t!Inc>HM;0(sYB3^uVPhXCMZqO7Wo#Uln=XHc{+wJB~8E@h#m;m4XP=iTJOLFo^2xoTEoU^WU?b3A_@0P+~lB2x0AwyLmN@N<~Wb6cFz&GK5A+ggsn+7D=t3VhW@&~Z$KW1J3ui`={2D(6v2ia6v2duplh`{*#rJg_Jraf!tQ){kgIfV?JHfkVl8L};Y7z4$)*MFU4c(rHw4(p)#p31XzS?#)l09}bDBiFmnSBiOnrq$VVsLo$QKkq-srP9BT$y07_hLFv@lpQI62MJ+K`3lQAGeQnu^Y@xevsLj!r6&4=J#W3rrq>V95;uaGtNmi9=PlGszpe$Y}L9_<Dy3HMCbzKVhPKZgjqRl$!!ja@JW6l+`#$Ijr1tS%t}b-^1m|4p}YuA-^5bBwk;cG|mf72vfF>6q6v{)SEh%WAvWJOL$Lml4U9}bRA-SN}sD!;Zm_|Ly>^4bwf}VI=Tg8#my~<gCRB*gjzEKk&>H!GOxQA_(<3#mS$i_N(KMOB6X3i$eRIFG;Yx3SUqkjN{Xqg>F>D?hLhH4776y`<?zDKuy1Vnpdi88L1Sgd6zZkNIAhh}nhX-FP&BC59C+%tNbhyuDs94C!Ys~HHe!i{3-1GYkC(L`y1$pbJu->=o<_@J=qr+Zd59)eM<LnQ9Bf<28yO~ArEXr-{trZqWC+}-wP2N2*gE5yBgG907|oCV;a&>g@BA`h@*5F|Fo8C}xDe77O`2TNi)QGZAUb&!Sr<eh$C=PT7N^r!yHXL^poLnFu1})abC2EdKE0IRBzsU|?-q2+&8sfFq|jhfy7{MQnKhm@kTvEC3&^-$Y;abza$V&@pewX+n)Qj+eS1NP=i*(}ORdVR^z}Pue}rDx2cnfS0-X|QV3<XrM!St+p$9&Qfvb)f@k}QeI}8{8Q7v_&JC6ZvJa`=awcnZ=8M|j<Yp2hdKb_iv=&**8p2`CHog4rKqQz&_om&#b@!5DEV)1kF1$zScK5giMa$TFUKc9FXUFmqK7QAa_I9n&Cr=l_U_|3Y@wA&!JgG3#&2lQrSGXsO=T8{Z#6<&h{VT=a&Q8l0^UmgHZ({^v#+8-!jt7Us9NFY4B5I{RuR|k~$*B78NK(zJ>!ct=-2ijqKhP@w;!{;z}=jj0{%(HQH^Z>){AxLK(u>#7s)i&-qZy)e{ftH;f`w(7N<7`&bqEtPACEvgDV~t(j*$gbEYmMuF<0^lN@r<7ciq?`_Y%zq5LPhslUI(Q$4U*~CooNudqkBnx<B7H0W$zMqqnUoD+o25B!L?O}6;^jB{rL%_M(k)z<hRX|2+lNN8FVZYYhGn_np)v;vIh?UkD9nkW2#K1Ga|=&ef=5+rXil$6+Q_eo*oXIfwmBEC3xp|`abIklg#~+$6-J>?mX6-3;nnaui6y++P5LN<t8jHTxJe!1m}d~^Xl--C#SsE2*6#2vGj)4BfRC{^%78NjjXcR_*cNntl}NWPO8kaT-ArXK7n$BrfxA-P!?&tU;`<q1CccUE;M{eQ8bZ^K}UW>c9&3=J`(6QYNLifhhq)iCK650Qkhx>*veupX#=h~X|h+1dEMYmXM2DL+p$vZEeyLMCjS4kAX4GLOGedpAFj`nsQVCH#zY$(SiIk6MV!aO-yQ0>#ObTX7;6HV+QCVmN2WT@Im%$2whZ#E{;I5r5>4g<4^`qdIt91}@onDD!V3#}7brVNA;rE|8YRiOQd<37XzfXKc*u4wcxghB$)Cjv(+&v{P1FHI29%H;rjVF!Si~g4{b@~QQJdB{PMg#HMQR!FTBLOYFv2`74Js>xlgy_Go!%(Drw~WV?wRVGu@5WAp#YYgg6*$b_fvw=o(XyeKaPZwic&2}==I(t3MS>z`595Wy>nl&!5|Cbl|!@>Cz^+yUx%|0a$+!$^0+O_hG+_49wM$`w02VV;&AK8bnWp;S)Y%_I{^IY;5<>|{N0CZB78S&{3}^cY+mPo=E_dWSm6J1?3IYdh3vjzl0otlqk}|GYC!9BhGxnzs1hA>g<bQz3UmzoS@kv9Sp>IpNpwDRFiwjy8mx>iPFVD~g|NjuEWUu|DMGN8!OD8DhYeU{-dHpwiteneTOApo4}dWW<;A$I7z{8rV8$R&dz%|yaWaF#wml>gF&($;GdOwW0H=Z`hK)~vC!0}R41BFV6LU8|=$KYTtHJ+aLIhPb*y~fUBiDsulZZ;**9B2NrUxs7?nNM{+zl(gjE{r~^D2Y)H2-fbji4}2o#!<~?fXuZ@34oiZH-rFGL9GwP^@}yL+0wj;xZ47^%KC%E3u@)Tq9>*{;V|-<7sqdZdn8ah;8(C%Fc^#5gxJf*Oki&Q)2PXiD%iPozK^R__7Q%ZAnD4$4JTYfY(mo4%(h+s0A(3^Pgi~eMGl~<g!)B$!lj&599^c70Nz9-2b52<dXHN+jIVb5P|Ah{cJB)AasomiFsQuszNAYUweKX?$9LOL%87Sq~0!qa5+Yq?h)&Ae=3@#rKIVPym@bIc5r&eFSWT5oO#0`)rU$*iI+7_{q1>^sEY#mLE(krH55bgg8UFQFhvCRR68CS6wbIC?Qi191aDM(9DJw>4FMcE{{>MS%6|w9$Ee`}BhwdU-?DOnh#iO_w`i?^$SLIx6;Cscp?GbGmDp;3yEAQk<ci%Efzt&yZcf0T$njT?45SWdvVd$3N2vd1@jg!HC9&jFe|yf`MH1*G%!PK7GZt^Rq{n2eNKhVhgz384B{=8KdYqG^Jenw9rg|W%{M+?S6a)5{2nK4}dE|vRN>rY(_!}F>1oH4QpwQv#_iH`_gnwqUY%D)-D0^~gL(6ukL_l%wk64keN|LjX*IGajg<u0G1jO;rh>%qaqq=qg?@ZD_VWya9NgkMQcvR_N>|GI`*5armkCrN6#o!_mSacg$q6tBcR-|_ASE)$`yzCRqr4|uff=K54?!X)3&ICzS8oaZKZeG1UwJ{}Kg3t-k@N*XphkJ$bpPwFm8Rf2th;NGOmow_4iR}<RikEyn0`V@zallS{(in(uWBjHxpaBvq)UK30Jy~^pl@AEpX#z0D3V+L#%6b)sVV2wqJj_&N|2vnBN`j(F;LT3u^j8*O6}I?AJjNWB%*VvPau&}wbf~1dvDjQXfEFFNc|42BJlXG#xoube)|kH{A7S$2?4cKw!n`3&(A&Fa+1;O(rXrbJp?w^sDAHB=Pf0-^*D>uNMy>eP_D1p|cwq=hMSyZbRqz2iy~$$gM@(c&os-$Ys>*IBMZlFK0+Hr_)@MKQmM_R&)bT@)iCSnBtMwS{4gbwTl6z+dOUnf2;M}O86PWq&|2BWU;3}vCH)GF!pdV4Im0cN%Mx@qQ|BAcks_`r;@LV6n!0E01Xy<ELWB;AmuU8tU#zI?`N)~L<tS7Ggj1BrZno><0|AN$u`qR~jE@`eQ)*4*_JRdExcX^LlXSwrWBjuj>pi(aBqVP6@EM-GFpKH_OP~rvZ4`o1#NhAY%a&e5cQ+c#q9QJ*l2%tL48Ks#%rq!1~d8gP$jmhxZ0E)`5A%EI~K}2<cJEl9ld!0a>;&U!Yn(k;bn|NO>DCCnpEl<D^A+wJ<_JJXWUCBj^|6w+|$7RIj3U6lVT2eFFEz)A>M}A}MNmWDI<gG&SwLPE(4lS-ylu3$}`9O9Ut_KXr$05zNY_F<0t8~4eMqodZNtou@B<z$jXo(q-+~3CENeevso&0-#({!l(DM2alPyw0y*c|-KtK7ZsHY{7Jt72lChGbIv5ChENrN<PZENG%eh7^s>Mv8SpPHpU4qK5=G2spboDIAn|69&q9EL*ZmNE26A_#mQ^U#>{OiS*wN%%Vxa0Go&-CrKS*^Yvj_JS_HD%gUmjAU@J5aPD9PE29{yv@m2wT1ocr@;%q&CVdQ4*}ju^uo;S-FLbDe)yd7)ruHNBHP^UDFSIB~C9txGTw6qKrRkKOipVPZ!(J}Y6bRQm6e{`a2nisI{qJy7TI6z~q+$W67TaVSp-S1Eg|J#m%=R5j{M;lh8=k<=JS?dkP_T*NB?Z<P?Eaes*orC-&WRoX8~KA$D-EEOqd<XC(>#?SUVU!?urr*`hsC1r7U#jrNiq;-bX?<tUlv`n621NYzq6}$O^5k261mj7<hE@8CoAGrJW(7(L@Ej1wLshzJ6jl;8V+)X^}%h-(kI6H5x}j_FPXS3c!$BLh=EU^{C)W8HMpH~pZ?jsEVsW6VFOv0X8f*6Rie-{Epj+dr1ay)nnS{{cd4xuuNy|)ueHH<2L8k!l}y1kEt7A5Oh`pu+NXvs<E`nCo=`a+^{WX#prP0YFrigonILV+$9A(=W<^N1ov{|ROm>+RdPT`3gFgP2sZJ4@%CtC6!P)f8CKTSX96%KrF#uxfkD97y1!@NEbFT>AmoY3LiDAJTe(4&UfpJ)(S0(J2y7W2O!<eCeFXz^azlbotNz0iy3iurpN6^W0v-4E|=lm+VT4skr4?f>D2P!MOd+wov3`hEvULzTl=Th#%=`0rKl)%?ZjGQna5#e-?P@Nrj4hZVaP{+sRYT;=xaPrC1OM`U5{CU@V{#7Nw_E?PV2SJTxzyaknM23vx!8n@^ZKKc*Q?Y58ukJ8k`M>1L@T(g{t`GWi2sABgqN)*KVT8Wy4k1=U^_tVR{#Q&C1#O06Fe{{)z|@Vvy%0G-vbjc|#2~{m7ps2hNK{z7=0?%X&e^Xp1ZecljM<yO6mS=>;AtQs%D-_|NkH#<1heOLbnpdRRt%Uyehg#Iw^+|PI#i7p0XIB?>m2ocgk!B4#fikhr}g(gN<!+Z%~3>ra%T7$Tb=J#NrAhi0!8S@j&r!C`#i8WJ42r{96Sag6eEYKy`(d;>NkRoHl$#M(pQ@<Ap}0Wkncq;lgafktY#JVnvIz%llTa5M5ou41ea}9CR&_?!UfbnUla*#kv<A3FS2w!KLa~698CV$l7w~nNSf|OaU4<O91TuT`t@fOoyEuv&4BWtNjsz^n_HMa37&5-bO#G)?LXO<oN(m<7x7jrr9xxwv+}Dy;rs<0#}~t*j_ut&0P`Mzs=FB}Tgp^aaEI)#OPTK@;s9VRRQnBZ%vB4x7juiTk6kO&70bDDr$|$`08;|t6eMMyrKyL2dBVnr!P)Vp{=$_MfFCNK>Mv1B;0y5GxW5!<Hcn~u1!@rr<<yZE6TQ9zc9mjV^2YE_hDV*2tT{JYWpc<_*j*Im8vt;G@uR-;rS+jX-YItK*~Fe#dRJ#vTE-t3*G0jccXxag<m{Zdb<(&T8~+D!mw=C_XfasTxl#q;%*;dvajYLK+>o0wiG5=g3N|=A%?G9hnM%RtBM|#xI1p74WzEFyuUapGT+d89e3h0S9Uwt&DgQ_gDO$(MVWkO0JU)y~Sw9ZklF|s*UPyVxN(t{s?WN^w6V?*@c91Mkr~vc!OZ{tn_Jk)w`{LXA0YrNqfHk~7rxO6-w-M#RA&8gGxV>dmVi1^bg%4XMis2V-asf-pF=-W>{WaD^?E;(6=^gGN6#OMTe4l7nTYalZvn|Iks{0aDl%lHjXwK`=ru-UFLr;6#b+u{GieFiUI8I!HC3S_b!i!eD-YMq&T?!tK>CsMZ@F#Mjg$z3!SkZ~S%8J<~#Z3@LLDsA#An~j_xsiTNp#;(*1TxPT`ZlaR!}9!zlO%145jWAkrihWS1%S~mtn>YuA2d6m0rcPGzLUXi;N)`)<OgGM0sBjo1gtoF<bAO_U!m7=yr15LUFjW2<-Gj<j3V-ql9mayfr}dpfFh7@VQgyxIm5vvYH|8a{Xnz}5cmnY%ktcMTA3KW?2;Mj96#LA56rmf!Vpk()1!a<Ksl~w(S^e89QmgKp<s4WUhQgasE8unPt18$V-RkgiFwue=^#z`F%%t(dD(5B3hk?(&Oa#b>M0O41Ius!b9<nQc3DAK_eYiA3>0~E6V~&Xkgi&8_R(SBK*q}wA&z2)bdB35{^92%zZomm1(v6%>0-SEkuvI&ECNyAtF5zpLVGD-XUznXYAJ41+{T|V(2z#EFxrSyEOrLXU0-|eI<;Mr{AMjzHDiV2Pe*Q1*PbaL1bcNmJi~H3y&SuZr?3M$H1K*;itV7Kk1vnlUPL%22EPUSbrqe@pC|m@rcPd$W{(4dnWj;DZ!s)@6T@%OWPIuV>}$^4DoedC5O<QESCzEj>GgWaz2uL7uvG=h0N^-CL<h;`3@)v0lNx&ESBl6y2`GZWHD!8FqS;dNe<dv-6DS%+)|l`&?x~+50IDduqJDCMA*pCdKH#w{lfp@+PohW$L{dF2{Hz;#rnr!KjeN}kR}etHo8|cdicGofzo&&`=EY9WZdCPY(0g8EcM;I%O%(3ejj=c@*#>rS;Q#Flr}YgJ%UKuQq8i9kpc;|=Fhz6Htp07YNG+QbQlC_<Pglx2INo2V@Xn~Kb?73PWXx##@Vi>~xJ!P6L`z@<w3HB0oKZ>O*IGt6*9|D6F5}iYU`ymd@XC<7sla}hVd0<)GxgC@8WjkX%IK3WxT>b&?fYZSp3)f{298F2pgHySLZgVb+%I0&;aS?M*Ry<;XEEqMz*&zh^Q|imlyO@D^Sx$%qKOx3oE=<Wb0svDyG-6)0jmGAc-I8&!}>!RO2}|5hrkL6L8ybmZUQ>M(z?Z91rR_yIBW{l9m&HyziZZ2G$!}$>M_1)dmAbL=$`Bj4F5Rgbnx6pSgPFOM>7hH-4?{ty2;!s%g(JrI>{JQ`@Rey^R&M$56dTb>yl~O2*(Hwx4p~5sQrzE+%yvg0DTcTl?-sBIJn>30^}e#@2xvMep_9K4E4{oqJIBg^>-N>t5UYAZ{r7*5JW+jbL>Qg8-lc}w-aXp83>PGg9v!XT2wGdd}Uc4+x$FJOPzk6NnHu{^Y-PLEy%)A@K9SO*0q2zxv@aB^+GM@D!mJCy@kI6C9nAGXX|HRPD2iE8Jix*P87||UV+Q~3!bpx;*FHZ|38(nV4G9p=6&7DS47wlatf+W^QYLXNe2xbMKZ4|LA-@zk?9pSw<P=bQw4hKcNTg(sIpO-{_B(?k(-T^EY&j$Nm?gU%W|r8Bg5Xtp@<#qo&zewcI3{JXgLk3qnknZc=-dnc2fb_p$j=_4d_p&P$(`4Y^BDi1~dn53SWv4sb+8lLQ&<>*#13vO#~t`O?XAknljKT2=xUn1)?&^Y-4$<U_;4zqdXP9GGMN7Ke=Yz^2S6Jo4VUdZS7xj*0fs)Xa(2jVw8gJ$dGRTrIwgX<=A&K^DK81`;*_4PGr1062}a>Nl)+hkX&oq!4o8yohthj0b<6gh=lg!zCS5xl6km*n2Hf02Le4Jm_ha;*A??knQOtROhrV4@#0{1P~g5LUMjZ!3oCOhy;LMM-s0L%hlV@cHV>r{3+=%P2<Au8#;~-Ro3tnF(fPwX-#b)dpl0x1$5Z#!H#gt-N}5W`tem0aLBNJ;Yb3!rlr8$m%MY6}riDk*1RgL#AK8PFvwxumm#9KdTETye%a(qSj%Geyx5>RDJ2yYuHZqj>*$fnT-En4LbxIJZ2<O0(GMLo0g;j*LvR2$OkKmE$amq82^c8&qPwTO(>uP%VRW1D6)m8p=(lzcM(3sAHQC-k0bL0Mio(FuOS=5j@!i>U#OJFfm<14OW#5B-KBAtrq74OkM%10Oyv_dsc=M*B^7Mp!2`3@(o8~LOFXoxg50sZiTPmUCE^r&HznP-}aAW|q@$~UYtQ-qnR`23j=%w(0xW#a3t5M8a_Ow!ti8B0u9!Bczkw#0C_0LmUcbC`xf4Zbxv;Gpoyg^o}%YmFLs=M0JHy5Pd}*J`D5P&;v0nTWRJ0R?~wp-t%^S8SYRrnwP>!}>T0d6Oa#P5ggvZj7E|^I7xelE>x}#V(+ZkW+I<5ucHJ%n6Yj>mz_qq_vc1VE0ZIOE9k=g#14VC{9{77uwT=n&qS7(x;(>PHUGBtf5ovRHV4>f~@FJYBI1mv=Y{PF3FIK9wUjrkw7NF@7z+$8D~iEjpj%S^9?TdvjuP{;|v;4JS-r4uZbsbYyM}HN8|Gc)q<!lxm||`x8W|<@r}~M<(f4-W0P`A{&TEF@!kp2H4n8i@AEVuV@x&5^a4DAgBYsVg(0!#isqUayAV!e)oRzP6MRCx)_Q?Bpx)fq1ML5`0V!OuyK#2=ggE5<@iWd{YD)+3rN7C7?^aU_{Bx@Vg1()d^}wwIhG1IA95S42phb6)^T|s!WR%05DCXGUl~sK)ID}s!J(dWAb`K@{SwU-`Bm~Ira9+AY&_2bw4W%Lq0Wgz(p7!oP9Ed+=^Qcod3pG$JQLsOd8j9<ILZ;XNFCd+g3U6eA`!EVM9huF~CdvG``ZA;<YX!O>L(mP}P2j>EJV&`)x<In_X4<Y=pQxw9(svFf^4RXYeC2e7^7Oy&=kd%GO?bO&?K9_&FUBzB#3{~Kh4w`G-H_e07^C^(K(OjqHRufAkjWGQsLxZuJ%V5eUpx=3`PU<Fh^h?8dUbIujL%caUF*d6Q$!=*6E_plke#TbGp%CM&@wG+E6ne{sMv%r;wREtd(o_@p7G(Lok|Wky7n+-geE3!kG*ly5<6>M(uELW8AD=1MI=DqN-lzo1#47lbgmql_*dLlRVrlR`l6i@KE+Gvb+KINW}U2^gyEvZc_eVOzveC1R|Jq0E*S6koM(FFXbA0*^QI&%Wl7*4ld9e%4mR<KqP}@NoX;sGspva9WrG$8T^2^zb08IWh67lGjA$hc+zfvMQI9DYKU%4b2t-9rOq71#s3RJPGt&qkGCGFsE=pTLGQqs=*d#roqx6VdVjx)t)Y$zn)!%a69fvwGAX_u183T8n4tMf`TGUgxc3ij{uU@bSe};fGy7wep27og-a^cW1x~EqIodloGeQ*WgYx}rmvCMOM<W?oUnC$Cw!)aaL0SYRD-MH@Un|KrynX=t#1vvcRc%bfOu#T^enAjhl{HL=9<*Ft;_XGNvU0RlgvmPa#(d(DFQ$tN;iEZ8VDi7u2TD5dA=fb-Fxm`Nhe_|6hc%Ia0jsGMrF>p`*^o4oTF?Fy|{a(;=Q<*Gd(*eN(t>E2wLVB9nEn|Xm8-WgmSPPN14y?5W=1m#9f|3pBB&J|(tq?6bA_sr|%_NA|?IXi25coHF4+zl=7g?><=}MTCI<(7M7Nz~u;=b&owh!!nZm+a$#PyQw_g-N6Ek(e0v0CLb?_)FbJALblwFMOWk9EKL)67#rr8C87ZW=bhk=yhLx#9+<Ohlf@fwE7Krd7qGz1Zujb)17;ZUq+|@5&Vy+uXeMpYG5i?fxo$A>wVjBv0@B`upCMOcw6<Cs9!UA~zk(H`*vj(N5S_3JeL-C1}n#4jMs4m?wX#FKPEYSUAEz?sOULj<YS{N}emTEi@dl5s!NqdBh;BP68Q8KJpH!8`;zPb{IB)LS$H-RY<s_wr3BZ-K<=fqc|*&&Jpn@Aoa%eq)L2~mG*u1Tbr<5RmiFqoE+5f<~T+MM9$hgJUe>T2&WzW)0>$8$L3BsLh=(gFf5f&=_<g*Ghl~ywqU1NByaz9s1qE`#rNq)W1Lq#C*aQU)aXFhTCKJVSM}sNXA5h`vD^ZxF_p(uQPya9sMnaI&{f6z!or>ufi^8h3vTB%Hky<Bcch%qPE1Zsl5)3+M=Bgo85pPg`-culKb%}W49p-ztkwCxrnt-<j0S}T=X)~&#+*LEsNSPW=tiOGlpuJ?oJQdy{l`9jq>(i|l7xY&FVWC*pCTNvxMR1%%3f5y`5fN8#)IBPqS|gq!fiu-Q)!GU{^EFls5_ydDj8DXcz<CKAUR|CfVW`s{tczsMX|Z9L7<*epZm0{G#(+XE=5HQ88{!$!=T%lfXsTfAr`4ojn!yI!^j>X*PBPn-adkOBV~4C{((!aO@O;6d0yo<CseauB>&tT=f2ZMBElaapQV8>Y@h61B;&(FtSE+<l5I%$92V`SyYWu5vFu((duW;`3_gqf7X%;OJc9l#XWrrn`WZd}eCgYRJsom9L3F*f9aXCd-7wj;F5)@f`#G3ZJjT?z7DrW1KUKfP4RoeKNyG%3i030heE1vfmvJE)qihveP-gNIWoD(UT?12Saj;|Rss<?jMug^z+=UE|Msi&=_{oS~;|_R}LbG~xK-X2=r5|5;K%(!(_O$=#a#a=kw&o*k5_jctb;-YAqltmEsS)s!%dvN2PDlp=DE;@~f6+88x}{+-zM|$QM9CSGzZr5vu1oBKwz%v78TI($LxYg2-gBBl-BP)X`uHLnx<tKLL4^Ns@8*^bW<(N1lky?CJTkPOS9j!%nK;mP^aK;<kF&sFj~cx=D^7UdIg?N=6!9M1BJ>ln&TS*;dlN&ST`k0p$pr!l<U&Cxf;Ry}6VcIilpuvJq6($YD|;vuz3fA7TD4&l_dYL3W<zl#gCpcoKSf;6Qy%dM4yALfl8WcrX=1NUxYStaGqw@vIpSL<Z@PVcXS0@WWD~BI42EibT-W=|MZ#ttN>U)KQ)4A(lL?ZAL8URZD(`Ep3_+B(k-DYX7!=FNuIn6t?&kIabUAr6j`0TF>xwH+#4w^6M#aWstQICCDAC^=_E$5D8-1Jc^2w;VWZnDQjU|iopBB?&WxfwT$@8Q*`sGsIR>$3680PC}B#2N5C_`1+!&-m|vIM<?q8XqI;m>C0FrnF7b@%uZ*AxfzC#xlJyKkSe!GN#l_*bP54F8pVKrJxWQL5;_AYnpma@#bA<>{#{AS%sRtGG%W4VUgze8Ht69#AOLsU^?~5wPPQHWgt^>`$enIrCP|(^PV86dRP=R8~kyn~2e3rfW9F+hQO)KtGF@GDkM1Kwk$UILYOrrje6Ri7u?vsuSSii^!iW6Qmi{*zr5pp#s}+fgLa%ZVgo=fNnM9qUa8~=>f`8iCUSMl5fAO2-)pc#MYRACXA*4MwERWOT)e=E`2uBVr8`h(Z1}}Va2XAq^6xMhPn7-$SS%4Lq#JNCM5!Eb$dizREY?4Ad$2WsWNzeBnPoQ%sWM-lcI=<k<PL6Q(lA<+O@mUTPU2c4wlAWhk|<H;MLh6C9lSxUGkNQNDfi~ewpd%b16l|7?L&w0A;Ng^e6%?F9!S)cma@eUKW;>#5lb$$x|PRp8Mi8cWMPhNXs}@8tf+o7&X!=Wg)j}a^4+0?;0hIg}!K12gp1rHZbM7z02GKjZt);B?&YT`?~*!1yTXcbu3jZk;CA)#g;N)%aZ{y=xrwCseCGqfLFnTEqX1Kg7lSs>8s}`b%{Hkd}coB`PLe7L0pd#4XDBCw+-2Bq;8aG-FpxO4mx>Gfxn>yOsF77E*FUIQI}RbEA1{w)Gov)2y~d&c?4HI(j5bUyiCYQHKPg3LbMM8pu@96Xg8c6IBo8=5j2%-Py>hlZ|KGqJOnZpM^~%mLR8G86k+`SOphA|6(0L2{&G!q#paF2Gzh~wm}Ft$5gY;Zo~3B$k4QmS-R?jQ!lb2zoE?v#Ma7<?))qm;N3`rqDd*~8i3jdH(#fL&hADO)MM|#0-sY{i>-BaX6L$%>dwMaCWfjB3Z;k|+PLer!mG|#khtN=&mmK(APVb-`izC=eLD;`4mc8A}3w>S4cVt1r*dT>)?4^h*owL(l7Xlk^!$$DNdmNcPE~p<d`9Fy70T*)8bKA%gc09a+ize_kfkc-M6SUUb3@4NLoKFgHgd*^V>_0E^2nSFcIff)%gd;6cag7wPMK=Wa@L;#>VM%LTFIeo&+ginM=#TAT`Kw5*O(m!(k8Gf7?be6T&{)U5#yc}~zo7$ZJa?~f(Vhq~elASGA!ct@8ROe%-anNc{@cX5-t*QzITAzPCDs8W=zfEtr`IU8BEb>qFf@WYX~;z2*b09TyZMu<ritLF7;sqw-+S0C;J~04oMZeKGkO&Or;~SMOt^rYiYoFgzriu+y{jmexIMQfE+pk>;TK<2CA>{X0nB(yQPh!;TmOxejv2W>YJw_S65L1&ZJ~T7pR>w$;|+}<kY(m5NXWC#6Nx(v8jkw3?!N-$WU#0Yc)s#>?M2u(aGBl5t;u@(ct|HUxoEt2KP>tqf=pZVO3{V*U*9Nc4c4ZZ(Fa0&iVVW!mzD%i_Dd*{AU9G*dQTQ-8<w8j{=~MlvAS7uikf|3T=Ov)*D@ApR*EAhWo$muyCk?B$mQcrgXef>nc&`YusroOasM$Yr(OO6z@qmwq5R`@%_cpl<AiU4K}6;7-<x2-6dRmWRtT*h+lIh{sb%Zx%p(TZludd`prxCj_!0AZsL<;+0dXYk2Z@E*BxB1NvwXgsD{ob({Xno%n3Gy{38X;Y57l5)<jke$_vMw)sBSn1%W2RDFocF2pViTL9ayxy%uaX9-03_yC*cT6kC@+%2MUrc{sMW>w8^j1tvg1;DIkU#wA2gkg?~Xd<A8|1v;!J`c5oD=^jMDt!}FzNAusY+_egvBL{nFiKat#hy-akIxr}63JU@&PAs0i7UKft_nd`=5T?T-ougFC){?=nPlz_HL!yTKW2IGrcM@p)}SYb67Z`3ToKo%jY<9j&E58m-#Yw1$3%0dP;3TSEODga`YIsyuUo?D`=6CwS3<jebB9ss*k1MT*p@gm6-)GtjECr)o)Hjk1<=<}S=9`SJbC?#=DAUhFsQD4|MMAZ}4i^`bh62#tE9lc(j{{Z1>DlwgGNaFxp;$YTOk|GTdxW1fQ1BAyIvYq|ufR^p?g<sea#WlBjBqXL@@#)f9m!THu4Nq9>#)-U5{-8G>U7y99*d5No_#71cDMh5!B4pk{ZA<CzV1RuYCc?W{FtQ6|0}DGn6XAs=Uocc!?WKRp5rKfgyF5#??385$%-R}B61Yi{m(TE8K7KXlvA+4BTtKoKd>rV)&t6}Kr8S1son4JLdshhMfH2mxPpWzu+*d;Wkv1S4IE4F0Q-0Lu3{GxZx-J~PM}ddw65i|>$#QTFAr`2@S*_4K5AjBJ`kpr-arcJ)`6FbRnW?ER2cEV?2+WY}Fy!dFdb|0GD#mT2D#Hqi_L7!+6p%zK^U|BwH$(hH-rbcUz<R<V)r8Ay6=Tp^yCe)pVq{;0Pi8)6ZT82QKs2?FVbX-(CNQMtt!(D|Otg^dcp#=vO~+OpJ{AQ*vD`S7)lMQ@hls%j1bD1%t5%&~?%A(tB@e?t{D9wq2T$pzEf0Ry=G)h)`!^$t^VDSrPJJY=Z}wF|O>Q0@F<pDvaOLbtiV&6s!m^LbNX{{x7Tme5a@>g?EeL1qD^5Fel7m=yav|P=N<E|z>PkRc!g&m6%26!GuSBp1+vrEeecX#j=LtIK#wt;()=BZ+B^2OP{=`b*UcUO5AxjnY%UG{Gpnz)Le?u*e_oX4%xp50WSShTbxhBfUN*51T+^|_oN>b9RrbK2lOS`kaX>5enI^4P?2^hii#7{;*VM|V2=A~Nt99nYd`wrT)nHEHpZ={I*9XTxI4=~v!Z>gG?lgn$2L@@+(hf31j1U?%ai5|dead+yaBcV_Z9h*q*LWpEzJ=yU<a}KDV3xi`vb(nbcr@iYrd#}BoHiXXf7-w=z4wQLMB5`+3Q2?*nz4{?L{19nU4kBKvPZxF!XV@ZdWW~kM$ZhCQVNYrH=pK(JB?AQUCE{;-DKZM~YXK%~Gg06m&>$MM^xw-tnh~PXk01Z!vaE5435iD}0`}l`d?KI&8#v_ZETc9nr%Y_zC+-_EYxjHmy$@=0fv9B;qk#xg9SCj&Lb?uS*<A_LSYPQv<|(5WOrH#I#qcNbKyaPj2$1otflSaju8h9!BQftE_+1IP*&Dd&mI1t#;;5(KJ_l3u6#+;@WEMoJRD~8KQXhi@pp94x03^`~rj#9hU3eX_IG~qI03n=P%zN?9aEF#)$L_^0nH2NtXCc;v*tJl-5GMdS{6VBRUVYxTuF}K<{}-rXG0j(`amT>$kNl8aDle}B&ILUgDCb@kp1cDA<{K~^Hz@HJFA9n=<-`CL^o9A62m$N`<ku+ZAENSxQfg}0k!(K<HwL1r-%#IydNetdcA8r|(d(LeDZVLikO1HvS)rY5NxgH(&OLyuTEheA0TbW}EzAJB-<48+o&wj~Cq1LqO6=PEdVS^y)o^4Magz>cO!N49i^YjvUct4PF}3fDWq){h_%g3GaYO=e4ZLmRxnkmECrPEVuMJIzMghT&X*^IeOACZYaATQMRJt!nhBUf3Ec=(D(0u<_^Q77hjq&Y<d-#4fH1_?DQaV9~X5q3gCd(G11Cc=?RQB<q;i%C7#HP;bP=cp<06Fyw)9xl?lD7B!9O0=a4?jM~OAVrcGiy9+4&e>T_BpV>w@(Y0s5)RHfJ8|U{(*n`Wu71I!$tA@B;DSC)RBYZ4`Ew2RahX9+PN?*^)d81ew2*dktvLN&kO$!&OHJ=;5$;JgG^sn6PfC~%Q67TeOdr^h#zDRv?d0{A&P~&-D&^Or9DS<1oskTxike){fO{`q=V19VY;=73)ziC2fCa05Z2^)!{*^2qT>qK#qMGzgb8t@hb^_34GS@&i~Mo}czrJ2-YRlq`x50>k#5Ev+`n<I>*Dd%3H0+5O|~LQR|f=La0nmaRtOap_V9EVhW5JcA93kxpGRaOoRd;2=|CfWWWJBI;{{B=38a%O%(E<<7@=nX9xGn5vW}2}_m;)^Qcpq(2nRk5f%6L^-AM-nOc6f5u8VwzeJwqU`veMT!{%?aM_s0~3K!@$4|5)pMvGf%W3CGRI3xEz`))=N+ON|9tM(DaX3*3i=(FSTqyPgXf~V_i1c_i1OOS@(;uE0f1H4eA@NPmEhFrW6eFHq2@_^XBbZqeUg53D%RKQ{@h=Zc4Ty2IF7w>=52$0^Oz|B7nV;!yRLfBPx+k|?ym!k4XBWky{IJ>p+VpL%GLIAC))^qfRsq4V||K<=Sbl)ls9<TTclc!juri6<5aZ*y;20UguQNs>(dakl$9t7&RgnupW^bjeR+590uJ3P=r=jMd_jCIcLr?oxV79fd?x&La=O)s#4+K{AN4?_0j?{FW1U6g>r4?(M>@u$wH_%)u%Q}|wwl6k{4p*q&L1C%VIfeFf4RQ!$UQ$w^v;SH_I$B~gbL|LYcDD?seoJ`mN(6r}RS#k%`6l=A?^1g^wb*X_sKV6*NvkhbZz1yImXrHccp5on?5oRjNa_AdEfVP5&L6;%Ui$mm`?=ccBok~qKDuuw?+XgSh_0#hzX-M5oXA{@xaXQWQsK667lN%)8wr4Kv!4>+lcqg{{I35u-W(q-=)fju&c*!1}JKKhMuoHnBpqUd!fQ3u)(S%o)oHSlWo56)s8UsUyv?U$x&_5y1Vd%f?n$`lq`Bga~jx1(rq79e%0Om7?JNDD`YN%xOM8~;+bUr2iGb!v?LTjQLHGQ!v4vC4SJfWu0R_w%Rqohc_e(<?#Ckh8tH9#}MpF2`9<2xEdCRmFv*>p$jUQ@B=wK5f{HZ|JSuJUq|5NK-h%2_Z$o)#0Zl6$$<fatRDZ|wEeW}nzOQLk9V(Zu&|R3MVHukCz4oL9kVT_%Gv0hpx3Au7CdFytXSL4av^nj12WxwdFCZT+YoP1?1A!U5oLkaReL>lGQ(4ib4%Hg8h2)NB@<-sMAXaZvld(e0`%q@-!(9YsYP@wy*ae&5t*!yT^q6Y;FI6zUQUs}QY#ZHo+~$uO8;xrQ2lH}im8bPBA~jZ@)@&L}^JZD5fmt)%I9&;RW5U*DgIOkq`jnqH-d6gFm|xWcQ{?gZieX>L{CQu3vpqXh6nZv~F(_PiC(2l*eA?;(DMMASnNR6?HCWg3hWTy&HFOu>1SUBZ|CSJ<jIRbVf8o>5o0`;{->9FE$C7h$Fmx$zi-nXImYQnL^7+Lxw@kMnMj+Qagx!%9(xk}7@n*Da`T&5#dQVE91<YXium)+XbSd6ODF(L<w*3}C6%O`9*U0>hu*#}&I}{uh}i@3qw%vp$k?qMAbHsSg(RM^KN=Ww~YDeXHwb54(?=QJZAIarojjj8D7D?FxI4uCO3s&jx<hRBgXp2jXY1fMRU%jnb*zPS8qHmxFR5FRfa~;v=YQ`s(Tp*hd{E0w?684c57N6gg^=A(OanK-OHZ{L=$9IeTz^Mes#qK=tTcy4GgTU02h>3JsqxQv!cKWN68*Gm^Zoezyj4BQ2N(k<}OUXiFl9EFyTK_cg=ny!<pk21!rO=|yDKNQiplY0TT>dL)FoU%50CJ6#WcC?-oN{8{VVR|530*OE^*_Hn76-ci4M$_hykMxKA%m*4!Mu<#E1;3Mn9BvYsh9jHod;8ZGn&uauleYin3OoqC!5aOMtV|5Pi%x5C&-dNt=DaeO)w1~TpP~EUea(aI{SaoE&JE<|eoDq`{Yc}de$5W>Y_1NI{k>1v}oxbT*9$huXw_er;;*GJYtJx-F+4jHK)TKPMp2d_$B-ZkV@j9o1ri5Yvb7QR$bV(BG_Q%D$A#U=RJGqBIKeZ=-hII_FxUwr8D4zsKP_Ad1dQZdAYL)KM)R<xY-&o?;+Cl*l0gg{=lgeO57(oM*vMcWMlDo~mLH>c09A_We>n94r_sUO8j*M-=<Ooe@f-x;C*XEL=KV<#n2)&L&IgWhM%&|5(mmC||2=Bvt!e71ie+%e#A#x=Iq~zaCP>x{;?04Ub;Uf-=VGkoD_3!$`2-yX|X5~_Zyr=@|K@l=~kwwVTi#>=yn73#{(2s%lqXjSkF}J_G5po5sCJ8Sp%Nz<*o+oST<Xr-?kQ(b_A=$}y!RS8%vxr*fnC)XBTl~-`6>BWy&@&dYmVO{4a3dLnoYed&D>N}c@T5nPF$R`|y}8Te<qwA&LUz<Ca^$>V77LGYeW^)o7*S4_vj6tCecD_lletF7-UmfU_-%olPb`66=GHK8O~`YAOSqmgMsI#mhSLD{n4v2nS1H((M3#_8gZ~wieag)`WJy;b<ey>TOtAcc8c?ABs}^3$PQCh_w4^*oY63)vW5HGY43}?kwvmi9uuZHnS3r|bcx9C#?v}w&_+oMI9&Jr{bl*FBh6eSW3{Y!_bcg;je|bXH<U@a-!}D&~_5%mSyl&{x%V@a1$PVhGTPC5b*1S&X?8k6pSQjc}!o1>rtV|ECm7n~K)XOb8vWPwz24hTOz-y&f`DY8FGjAcgQnA1nky#xS_#G-SO5Zy|?374$6tUSB5_fRas?x-2Uqv7TdC`OeUngVDUfxfjp3O#0{mJyn#R5PaEAKt(AhIqw<~f|zPTJ_&0`C5Nqu%A?x902`Uz@R8&%avs`A^&yI8-so6F*5>i;c|rUZV6q2#l5=cV*kFqh?)h_)l_V{U}WH$yixNsRud}#lKO{E0e81lU1vkF(peDimo9<gW{f}7SA}d1M$TO=9s4SK}yVI?=>&Wy)Oh+-flUy6(A{4N<RQrbvdPPCM*P7*|1G45M@7SX)b+lOu=}JWq`jA%z0nSu_A~fAwR?<ik$TS*@oAR1C_`g*fhW2)Mj7MHp-Qv#U<h-!l1VSOkl1=Y;cV8#2b<;D-hAK_vmQ~a@%^)2~xs`0S|$2aEDIODFkhglFQbiJIqdOYwJr%)6pe$w#S#~e+>{td9tEijr$LnDw)%q%6klmx@$0E)2vV5J9jck)@sM}b9zH+Fyy!$TOF4<Ikl2sSJkT7a@>tf)O3&4+t<GQhZ<D+03%3=kJI>GTH2GJWL-~+lsV_(#)TxwAB}KdNOA8z65FopK!)}hF4WncyWX^cl)J_QfpxS~rf%M733-s!+>Y|26YHPo6>lqqAS9i`z6}0sIUlS?ghm<ZD%T^HZQxZh*(hNeOB3~-aSh`3Ke%CPF_q7jKt<O9bQ^IMo4YntHOo%9G(!R{l|if0V`uAyiT4YYd@y%h4IPv~#Y)veL-3oMi`b2SADl)lbE13~oyE;g2zOU6FkN~5e_Hs2S8P#7Av-a-@0Mix`2FGAajaWDq7aBsy36hlG<Yr@)JHb6i~+)f%652m2%z^4T@BmK3$q}mU~FvaE|lcuMxB0%gt0G*-hUicCL6-&$DqJSNxLu6mV?s#Ijh8x%9KQ?-O-=7l9ZVtRMPa}k3$+XoSC5FbcMR69D!sEpZTb-=6iJl2H!vJ<ey9{=UhkDO>*>`pE|DeOArmQQ+~bo5-yy3S^z*oR|I{;8nTah9FWk_HPNmvYyK{dF6L-R-}HhgQ`O5yDN?ddRTs-69Pb)IwNyQe0d%g=b|`%LQO7`eHwG*3b_HcoWe2SLi!b0k0*uPtD9)cSGu489Y<v)AGvm5KfjZ2AQ<2ZSH>XnyU)oy?{poqH_Z(j?h@ft1e2`#?`C=z1T7~*>Hh7l-x#ORTmv#trW{4un6+Bi(dK!o7#3egFRG>%0b@R%-^V5&Bi_nv|xRezf&2}rS4H7tv%M%m~o`?^XH%vsQrpmjzu=Lz3bU`VH-R4Oin`D<VPK*k=UpZ9uYyCXZ(;xzPY*a4Z-zEcfnM1{505@C!5;|8=NwbCw&Kf3a04FpWxtSs>iIU|;csG{IKr&ChU*Pj#?~%3jTqfk`)5oduE+18gdVu0h(;XoSgj|+jZ)Qtg43$ZzLuu3VX-eZ{t2kvLP<pA_sr_z~=J~~VZh6sdG7@#jc#JRDa5Vv)?=*q6^3v_GK;D*xxMaAk7*#we_x)ZzK6$2llRCx(9cqOc%t}0GlNG$Ou{}`(gCE7O%MJ$jt1j5e#rE>zQ_?<ATY*3p{J^gs<IB_SN=4LGp4RPnZ53+VAl(~mbm?svsN>4L|7!C33soC>?L3+1=zLBUR1%NT!kXw}H=0C*VfgHcy2z_QF{wUpP7YsALKycEC#*={MM@-kwWwiFVWRwk*`3p-MNsd;=adbf+y9!7_^>`Ey0*>66@&}F%S3X%@3QZ63FUWTeHRcY3x`262rtV^CPsPGLwF4l--0C#6bDB|tVVc2A8CWnBq@_wHsLwre&Zl5wDHA)&uEG@WJe_pBi0!ds=@k<|E@aa1l<O#EY$^aYZ-wq5hr(l>dt3zB5@#h*4NKOfHGmqsU-?05&9M+G+M9m_<D?cxb5Wot<wIsj(Bm~muUQqz7UN43Hh@`3z*1dS7>#>QtVpdnkUP^w0b4MbPv|nN_}WEyAX_$dVhv#v>0jO6BO3bxckv#^2701(2E@w;bLn`jAXPxC&Zmx3qd=*(+N~bcV}y+8fJy_zNoJniN-~WG>Yvk04WJlsyfDhQ>-mK6R|WfcNR?51r*?JMz!lX0UWz2C}ol38HA7xHir2WB<Uzwgt<eqMVbH9p}=F&zc#J$qhix(niK;DT0QxT0-Ko!g#8yH{g}zofZe1ZaXTY3YD$^)k5(qw`cI8EF+8l^12(fy9-7!v3W<pph&vz+75}f~E;*dSs~s2SpU_x#qgpbx*(yaW&YSQwtpBk9X3XoVDm^$9=dhoQ46ggwydf7(Jx=DUH1v;9+3O$qyaRgE4(>b!JlE0J(2WKIFoj6EPYM0QQT!VScZ41jNP4HinB>)^nq5-UjI!7WCJ0_09B@WCQhm>`pyOIN1!dXV!&uG9C`=qyqQfiU{}x#-j%4mDT-OeR-F#+&Q*1~9*qP&F7dF7}ygb@Ecr_K@5g;&KZS$emtm_07tJ@-v!81S*+lsG{yzmzf^^-z<uyL9Hah|k#u|Q=2dW;NMT)Ef)6%)pR5#4kp?`6Grpmt=$LZvenZnqB<X5{DOX~mBz^_%P|7<R_S86&%+DFL<ZCn9Ra4-6y-PS^`RVHYr{=M7ic_nrc8|Co?)Uq~z1HNvwTpgW|CsM~VprNaN0MgJiMYyFx<DyI*ozP&P8S-;7zCaimkIeDR<h1~UupQgA9AV+(tA1n7Kw3Ne!>L{uVK`Gf8z4cI5V-W!fBkmMbuSpDKZ}>PSd8DiBzopJjcdLFbB}rX&lWg_kSYlpEuXo1s>2Y;U>DxvfweTAml;83okzv^YUh5=^M+zDmylt#R&X_?g(wvchAy%t{rxC-~9&Ow4XBn__+TY^uL3C3BdQTQix0&~A0gagJ$rjF+HN|jXf;llvVLYr8)O1WE#=mxgKQ!PfcM~3|j*Q6-2<g-tw3xE&(OAlF!%h+(4U<KhABBl~l`}Y*8s-Mq6=%G7)^Z+V=c+&f)Ig3v+xN^&&hlAeNu>uF{+gh}>SkKXyJK~A*o1={q&n_6*f4ZgAUaS6h+TuAR3!H89R3yTUvksc_u8iTLRY~-Cqh?|s~}ZnO3vwE;T5u-f)r$ZYWH#0<kX1zIm?HtBB3Wwtv%;9vUZySkX3LZ3o+g7h8RAy2cp0xxh5O_ql}}NB{z|Qh1l<8ry1x3NX8~U`GR@XpVH^;n~od;QSvomcD2IeU>|Cv@F+*Qg_(4eI7F`78+x5=2RW0^U*7DQ*YB03U>%gG+Fl!=p&Vp5Ppz+(rhuYh%u7*-&M>p-Mni@3nDp<%EIo;Yy&Xh$X0AhryA<gA(9d?U4DoA~tyDX9-AGuEk-3!=sWR!F^Jw<7tAG8>K-fIKx`8`a&XVUj6+xOO6Oi@5lAj1S;SOxAJzUr$3xXUolh<6?Sx2XYfpNvnF!F{*xitBvgbuq%)Tb`95OfqG>-c#_HR*XEKnLW*0Zq){ZwBJ}<-jxWmzwMRQr_>259ra|_p>|_jV*L`ZR(1?!1@+Um$WDz4TSi2L^!W7TL2r=-G`cX2a9o5@eFtgHae=J#|FB*IPpQm=m%~uJTL3yCGL%RG`|z>r=-I1W4-!$Dy!_W0C|)COP=L9`bP0+s2}9Vqguqp(o@v>Ahs!qpXnKKSW*{#YGHSP@*0~k^O@7|8t6P_xBq&mkWbl(%~IPU8=VF0UeKwbE7WumUG$?MMYjDzSQs7wA31VJ$_8@|<vK8PmMX1^4cij<1ev<fj1WM|{<Xq>cZg)Fn_sl{1a(fo)ae`5Sgic)agvsD)j6G>v&Mn|G@DENXGNbi%FsUHUgu1Ha!4bA1s#GsG8LwPn{q~xz83kJWWDByN(IBtYz?1D16uGt&z2lCy|t8~E-K_um*t;55OA%2Xz^<7G<$!d42dN*Z?#D@Ozpx16yu9o1q76f3%Dj9sgo7HU<ue?0&bOLX3P>?fbiN7#v(eXv;n6`G*EUp!vAC|K*Wh7cOJ#!`GmIOrr8~wK23MF(c%V9mnMJb(yC8<&0lu(Bjg|N$d(T5n8Mt4>S+gNYOzwgDx%L&^3n-1L|((TRK^%IFmmh`6MkKaU#qxMelBWJ>?UE&2zLK8yeLXcFt(r8fZqw4i-WDS`<3vj4HQ7mX`ea6t=W(l#KbDW?7#)T?MJ!~rI7FH*)E}zYxkOkgrB|=(bMlIHosu^L+0fRS6XCgIl(5;@aNyi!*>(<p}-(ng0kI!&&1GYkRa)#i2Gk0GC5v)-zz!l2<XW8(HJw4{dH6}UVcax+z!=K;%JtvCEuaO7Y@mnvONM9C}6eT!RA$wj`{3q9-=D)<1KtKplOiRTEdqkb`7*oWzRrb=QSJJ4j}gq^jMU<j9oM8T5~z008IgM(J~uLUgXIS2y$JO<%yT^0b12_+dhl*@57ZLvX%UOiSB)HU;3yJ?J(tX(pwj-qYoi$QAO$xB%&3fXmlQ1mC!$&-iESg<r(gIu*(#%sJ3||^sr@qvN%U&2uh|Kx~U(~h+Q{zU7x5;AylK8cw4PDCES{rJgMfO*W;Y3K0+23cPwW`Xzd~k(IWk&-O5Jl{P5wtp#syD%aZj9DsvGuvwM^ZW&<CZ`|u&S;lL_tVwXjAUYzL{xk9xzmvo!Y4|r``08*MFopb|Jc~{o5rekvj!Y7RZj<LbC6|75J$i@fi^pm1waPn2+4m(nb2&cf|In#`;^nj}+N!l;zU=upvCO4;=5ks1kPRN}$^|@c<JukNGtd#wXT)&Imp11Wt(Sk*}o36zw*hx^f_o!X>BZIH5hn}kPND~*6<3qK90c*oM*@QtURS=lT7iye83dm$Yo5UZv6RrvZyE)fpRCoP802BZqZN*~hr0Sy4FLDV21mw&JP#vR+kOIf^jiyJ1?>7^v$lVcKtvh1JoZpVfplH)n9gZawGcH<AFxR-Gy<D(1`O^Hn2tkAdRlLApri`fBT0HA^knQP)dT9puaATOLReJhO!I<#55-d79evfggszEsyw=H<HE!vl20X!$~Xnqv}r3MbP=H$3MRRk^piawE>Pv(o!dHarT9OJ5WV*^@^E*4CmcfNP#kQ0?GG;9EZbOR2|3G+ft(m|fY{Fxumfzc7ui%IB50c1G%B7MpyAHOeczFn1yrUQ}|*~CV)jDf(9XY%@w%9fL?F9Q*?JD%DHdr@m>7eEI>5i@ZSlEI@JFADYFB>kEn^Gte6UfGe!{3*%L$^2i+&?ypu@OLYS_TFe`mRR`+$~{Qp<6AYsjgJcJ8gEIxc<qPmZ?-iRNgHUwU72G5g$o}%gL-qaiADs{6*ECForeY+roKK@`oyf}4+%#f7()d=>!?)7<R@+;|92u0kSSU<VoDm}^LmR@qxhy__ssj*_i+sx<j+$fz{R;-#<<(fX?_AAe$AVMz8}WTi;~XPCg2cBsSfSRT)F`IQd9~Spe1Po56)w)wFAIK$(5USN=iai3<IJ7o&cNxEV}h0^!rt%cao`T4Z{tUw<Y6BeLc4dn(K{e5H?m7b<tyo+C25N{;f<k_pmj90nX${DNzd-S6$p3RD>D`0>;WCMn#@lh0s}IO&z3qG?cUj<z{|guhW2GM7f^p!(=7I8(-m68XGo-JigoFSVbVVpa>r?6AFV4ev^7*RrALyDZqK;rgqJoxrB6^mq^HPIMlz8;Q?;$4?ZYCjZCecpgCGmA?O!gk)>mICR&kaIvknfU!nP?>LncVv}L7tv#GRcO1`6ncek=(^7MYoAAc+IlxUX1s_F;k3jl<|QASLny2@3V`|gTH=o(cHriqy|sDq5#aEFYN!|e0M#a0=`8UKeB-Bj0~SRRB&jcE;&X=uOKN3Ikrx&RGhLJ1xq7`WI$%#D@6;~ATy+UeezGa9)zJ3}f0@AWrhMK;Tmt><;JB2PzzQ}+r_=4$<EC34CUQXQ-vJk|-*t%^fshLf<KC=thBC7C}XSL@6hQ!y_x6zQjE)k)bltvIGfzFX%+&vX!DZx9#94vB`Q%H{P0=gwY3jx+na8LdCcb+@S~3R-Hr(C5gMo_S^<plqFD&nGM>!D<4*1(zGX^yEHuSq_>T8S2rngpqWEe3gm{9A>IIdh|IO+kdPYdH@6?6fAlym&Gp$^;M#17x#Tt3CB$@Lk$7c%g{U3Q&b6FrGuc0PGp8rdKbG)T7*-h$rLRZNI{H#;!)C96|07W^d>*cYTB_<s<g<^-N<8h3hQ*C)<qOEr*<DRjhS(}eKRJW?r7Ju%XsRj=V#h;`5eb<SxfzPw_&bX5iN<#ko^Wrd!?gDB1$$Ai5#f()USIbL;?kK(f|kuqDsTzux!~&0#JA4;0P6u6$Ori31NXSXa)oYKmZ^B7QjGEisTTCfdG(0z2X1|7_5s<*o5Sae;vUIk=3pc%AU80N2z@<&qfZ{yi2*yY(^!UmNIuO!a4$4q$)c?ZIb3XR5M5mIJiqv%cv9%x<j)|(65q;iFfW<(tYDM8PQVxx0o(3odup{)2QJS0W8&RtyYb65t-S8T<Lubo$_`I|7_`wn)HEqeWPD@rhOP=CQr~(v$t&Mq8EWbhUpG6s}i}Y(h<_sKuS8#3q%3Tbb+<lHhmAq1#a7n>h>|<mO5Z>RpO<#R=*xNH_vgL1C&j`i%B5=d4|*AoY7i_Ov;Gfa{!6@ighzeD(`XkvvQ^+n~}rhAa<p>`UfO!O0U^AA7sF-3V6v?W523SAp01{QOHWfAuO<;A}SnzCvSPvG)rL5Jc|DIII0V;3{F6g9*04OGQ2<uXl#oyRDtG}-OUiVJ3&L4_AkhW7<vdqN+7WuRY}rA3Sf5U#8z!I0JrL$({Q&Hfh^8MyeSVt<NkM$#TwaTdEVY|v}%n>LHdzwTXtU*Rzn?G48~H`NXVii`>Kj?c4}UV-7TPLO){~99?Ps-o7Nd10Qa-+(OVyvNnZH0t@*7)g=l=KQI4_xudJe{i@4#luci$ttV;2AMm`xvVL0fPZ6;3+LIQd_ZZ)_E^57^-R0RmA0F+3S0^@O#H19$p(+FE*eH#}2hA_Px7|TZ@_N7e0Q0afU5*E#!GlAf+A3s4<GwLD+Y*0X-1&tOy(~E$-5yQ~9Fa<aq%uY4w3-d_%ih^|V6U)pvMLEvDG=UM*vJ;>Aup{~02h*zt%X7(x>W@H09WGEV>BAwsOz1H^S#gpBh}K?qT%(2b+-+=qdq#QqG`T_zvc)pbIL@=rS)-q*Jw23YG--iR-72q(msQT;o9m)){b{2JflQEk8LI4%YWK|4cNLf@wjfag8jRO*b66-hmYjF`FB&T^0C8lWPZn-*KaUKeAAaZI_4?0cWF=8t3A_qjAv=uR4g=>q)ji6{1{ysg0~vy^vL!5b+1QF2hF0N6RYz+gmQ25aQspZIFdu112z406qGPW*WOLOeLpL-QOf&Gzi1eD52Jr5$vG!7&+zTAg-_l^3kMAHRo0ff{4l)4rGBdsaZ)U~QlT*?y+##p8Ya&Md-)0j7!$##Tq&NetGS!Ryeq?>c2r&<<hENsMCRKhV{<tLDcvZ;cQhib!rn_FP?qHaK;`B`94Lv3lb1=yB{U^K~cEr`sUqD#L%f@?nt#v$ZOSMgXloCiS5hSi4cgF0bCBmIToM3w1Fu<;@lMCx_!a~~9v2I!^IsFL4sk(=9dpPSinESQ!YUk+3GP9f?lz0I|wUCeaGDC9H(SWb1UuAXWr#kzI)*H+4@hdqd=G!>>HtKkZ=kEVwn0KX!v<FMAtxpJ(=_EYqZ2<#}VoX%g#1+)LBhosTA8b3R1=iequ9T^?y2=4SKG&lPh^G>rM+T3694nuKiIB$dlBRDB$e{k8M00p?)gssg=h^*Lv2H($X4q3#L{F2INg8!>;RaIj*@wts*uqN9ejRNO5XaAb(Ammu&hgrZ(u%fLz_#i|biCM(G3<L4GlhC-OPKO@6KoB{Q@$SP{T$^3!PpsuN4a#`SoD;ghov~tE@)wcpcH2U#H?G-Mw(>b;yi$Rnz2Y_RDyySjrR$#t*^4{7vE`q#7y%GCz&G>!|i!SSpg!CDfu+@jfl&kT1T#|gjgT4V<D?N-#O{;R17qU%diA@9(pVSVt=v+IP$X}OdXKZ^!Da%A$h%{&|K-d-(>n_jgEVu4Q<<|g2>z61lYTW_Nx+e(EA+Z?tGFbFa|vm(b-AzQ)>_i9%(sS`(tcJx^lO}qRyp$=s59K&=9L+$O&$MnIU=mDxAgxuKqS3D941G2y4G89|V0%0{yjL0&6n?JS3i}GFd#h%1B4~@+L=FHVjs%a4Ee=4&joF#_QTybMdrnqqAuH0aU@?oM;vy&qIYweT<1TYtR>F>yhHf3mP!!0f{Is-5vVM#5L8Z?H*1SO@gjcP2(pcFqF*EAQy>-)1i0`kTkQ(<i4uts8e%m^*d4y0JZ5YjXOqa&^x829c=B!zgRw}D^&UZd3<9zlg#Au=@qp$mu!0-Hq{UYs%7-B^<f+oMk;{0QJFUpI6BnkXu;LTv&Pp+!#1dgv%U6jCGX^j)OcSVAqsHfHjSRWNai<i`7JbrDEX*9B&Q?{*CVDRYbsnetZLz<t8>K4Bipz5D7sZi*{9Q0I@*lLT*2I()~46S^%*)9gF4{uLx9|c4>`a}oc~Sd&x7+u_$a{fHLEBuyMo0HQex`$_(^wHfflMXQb=H3PzA&o9$$g`sAYORsHC2#9*5>}y#`~tj~^w%@wYseW1manO{p&%y`(=A`tz>^Hl@WuZK;<Azk0a?>21qN4kwW04#d9T?EY~)Ud430XWB0)+MYTZ9d8kN+1x1O?e;^2n~WinS{a0f!DU&flb`+-YY`|{{+3&s(Y7O&fi=?Ej^n~lwph8`{ATuYgDix%6n~zV`mFwIDc8h8BV)BPsZoSEb_fP-Chz32^KYK2hDUVtCA1|fI1?;eQ1yl5_5EiiaX+6-FPys}yg>o!y=0x%@w>eeY?OP2F_H^M0-1aIh8~VX!J<j|0)z1%I(qHC8tHltHffj^L-Y0iSVtg>Q-S=YMDEvE=yOGVlsNS#9{mk|j{-Jb7^M0vpUPI9r21!r5yMALpD^sy`0#hY_8Bjzc-{fB2?`(1Ag@$b$T|u^^c{A!YgS$Re+Jfr&ZpgRfB<)&M`t#3pH(s)W^3LY%RwzJBl5n?<$OT!Op50!FGr;pn`X1_ye<vlxIDg`w88aEd}FMPLktOa0RJYZFI4foFVcL!ym@!E9>7zmpPy8J2(Jvd1S)BZNq+DZ;sbG4frVzBIV7%Ty;ms3sTLEo%Yr8%DVSW%1^s+rvr=^k<h1(MB8L@@DeWPYA~?E1&=#XxA!(930>8npC985E&g|t@_4uWzh4#JStj&!_KisQUEmR&j+y#*j!R#d2ihx$MOHl)HincB>S#Y@9RC{{KOWG*_3ht)z5QUmE+z#oc^fsyje?zU~Q+p?5xo^IyW#AZQ4Mz8aaWYLiha6^)cWGDJR$<EY&|GseVi~nZ-EMduo^`e1Jz8WPHGAkFcfIx1p_0sfIO`3%5aK)Ok6M@H&J=_M^VE7FMqsn0zD@)TGu9Ayf++G9J_u4KbOi}qvJr%)u_+m$RyojRszqZmX#0f}k|TCDzhXI8GCLS@_#2N{0e{bi$5Hc1sgavZ2cB1a@qp`b&^zQU3*$H%JAC}a4RF4OpF1h|Mj-Xkw#T@Akf83znuM3mF{>9c-<>})wPv=pJyQl&yVu<~ek-m$zC#rS1?atPWsgI`=NfE{g)o8(REud*TZL1e=n*mmJj_HK*R&%p&K(KDd1cFhS^EW1U{+9;`L{1m#UpN8Kbf!*#r&5XWf<ukx8P-LlPr`ljJr^nb!f(-;BLlGZW|6Z?>v6MTnFe^X9j9Zn)A{N?uE_ceiH1gd3S4ORPIntyp2M_$ue<xuer4zKv2q+52m(`Yw)%oKb5%Ed1HWAD>p6#QX{Fn)OL>P1cL6KVT7LFf}0!<!|WgoFYHiA_Y2@E4xT{ziE#={+hwo{mEG(JH4sW1>aViRwYP4a!LG|_u{aF8v`nQFK>?Sz5Vr>o55+w+M1>6zZLM^E8XnlJ;jrY0hSU`!Nvyb~kTk`-H?U&~_7MB$8b9T-8O<+s;}LDi`mdlhW+6fz=2iBIlt}Vg-7a8Ztr+nHov{{hC*e%%W1BK%>f6Frf&LZ%OtLV;n6WR%y%!P8ZShn{3LOP*t<RkKFK{k1BBhvC8!Hf2IKl(kMB&0ghF*)w5N#myI}#4S?lR>I{G_!bij&MMn`s?FGIcfjJ#e)ax=Xg?uSk=vkGsGfxp-s$U;$Z>oRm(aY7ThehYRDFL(02zry6yRMu(747sSK>j#0e*xEFStlCF!jX1IfO0-bVe1`-}6d@)yZ1`UiGnGK3?qsl{do4?)6O8Q5|z${$2mM*&mU<$6io(Lx+!~I9+AT<v~xJTlLv?H-VVDgMwp?Y(rM7nq(MgBEyrmpuvu*|?Kf6=NGSaU)I2a4$>kU!o<vyuc$x>$&jW5XSRFN&EOKw_atYGkcjYMdo*soXC0c`XJ-H|9afdJqMmVkN0zAVrCKj<DJ|cY@8ai~l`+8|SstV--wGLN&WDICQ|0vhWxeG_@zfYw!#=swlDNO}<(0@`iA<?~mEfDS%QZQ@@^vGqa&_NEbWv5hZ=RO7N<?u7m;Ft+O0wa^aRFpuD?;>QWOE1Rb^o2ulW;x3vjanuGBLcaKP)<Q<u6(5m@XkYvh=At+CX3#pMY$gP$P7twGFXJXJSW4Ns-wXOT&f*^dq`L_$0+Nw3$^63?`KN2X}l^!2^64idZ547thW?H{f|9MbzJ0tW)di(vovfFD3_#*NP`1ofT|4{U~5BTkp+uxu0!JzGf2`t<^jTP7^gn@#f!9d#mH{vE66cI{5FnAm}4yjof^bVKJJrnATLAMPt>p$~a^gT<i=$*qh<ecWrPXt><!wzaWeN*0&ose0Fp3YV|p9=-IPeIWu2+5z?6cZUaX0kCfu$}+Al7)Erat&KRVh8C;kCkjX`jE657mOZ9-&q=|GXz(8x3N^;ojpE}`2ziu@BWMfDXH73FT{#vBhM(n;h=3mwQCZ4z8<B;0LYPGzP839rm-I#)yRr_H7$Sahz;ON2e{^KG%QD1#{KFq+nT?DWI4Qro$b;%=VmYf*SPZYpy4N{^qn#*6FObQWO2e?K0Zc*D0PoDm!n%+SmH)nhRih^>c4bvY}1|-H*D&_=-Z;We{;t3P+?iWXt<$!X|SYd>5vjx8{j%Ro(7;rFA!|VLB1KMOr*hIrKSP7ojGQ$SC4StO1nzRYGpW}*FfhSPp$QKtz>}k1c*6h`Zg6V@U}E`3sDooHKZ>Lnl%TJj&6N{97A%ftl<<V=bR!}wbuO;Q9d&fA8yr+Tl~ugGW)8-ssBU!Quugt)`kdTEYxGx5xrUDi01KTlt6W|YbI^1b7DWpBiGZCxH(iY72=j$qeEtyW$7f6!959w{jJ!;nY9{QPKim5;Yl$3m4FXFYRKYu_I>`@K`%@+gpipeO5z<w+r%G_KXC3g%29)IKg*zc+cS^9rx24~93Pg&f>aq1u<HDwr@?-AYCj>@Q2ECndUtUI^2=&4^gC9=dEabhDc@u^WJW&3knKrZnU<9FV*|f%jt65%Tg_o(k3aWhQ@kEfzj+}A-dOs=3M{g4?=X^K5N01Y8cwO7vNRl620%Ez=>OrmCTt;FnwVfE_Kthwol3u(f(*c~G|^0pGfbkmPgGFU4+Joy0n)m6<<<y^4NG-rsNAV-dY=JZ&oMOF9KD4;DWYeikzqCpl&0g>c&q4Mm+-+8%^#~h538mVY98&JBT!t-1f+*SVB&iT5(vCVKizp)7?mNX!AVz928}EC+=3G4v9uyGWPzlq_IFFch1)Tq4<lo;KE`O3+PwwYP$ke)^3S<ffp(>h-e69acgsi>q0Dcl$$}cIQr1=^5?WC#vBowJCJI`Ex(G4{E6sppY{+!Mf)zwth({C2S9uWI<n@yMx`U%M0~Nx$NqSXQ)TsTRgyIl`(EhUk4h)_(r|5Djujfvq8%r%);N5bx9B`s)3|j=iD*cN2;MXwP25k%V>U{eMn$Rw=Kld<yBb!NY+Z7$5D%q}LMZJ|PsAG#dm>(lhyY@hK)8wC-&=B$zg@)M`MwrwI>BzU`Awef8oLpMDIp}*Kj>wg%OLNNl9r`;XX~-6TTz(95*q4K!r^^7qG)_iBii$6>$<mGPb|*3mEU({DRkkt|rj3cx%qWnI+5<NIi~g+2>(v@f#$bKN)1v{o03HjHvT(E4KwA3dLA_fFX{>0o&yOzzX|cMqPcL;GT(`fhd=4hoISwl3k9JWHcz2W$1xs~_rbxh&H9=@e2EWRGQ9Ncfn$q7gxw$BrCQ<yzlw?zaH&A}3tP0SQ5UMJ<%oGcNliGa33QqHGim?;)+AsE^jA&^qp84x8q8|C*Vwohh-D_5b#$8}a$F9O!MUn*Q4)$1C^-v6Ye)m4SqR%+jt{v3|6;qxYNhI`7tYY^kITcX~Q2M^FsPq~T0up$sw44@SHV67Z7txU*;)s+;0bHGjk0L9kC`R29NwxQqiF*Cf|Cnw{0;R%$YK_4l`uyGNzUSHt>Itb|i{UhxB&2Q8l{KOTaon<zxK$AOZRLYUT^b+)6lGdN!3N@`Mn}18+L6tKlkCN)|0BWov!J>I4yM1Cy19i>4&ECGat~cE#$%|cOMf)3pi&Ve|3p~Hj2TjyI~fa+2r<~$l-F)=nS)~MS(Nzl?8xhX>A+AI^1!rSHAIy|MN||nd_!E_izp#zJx8S|Ax<1aixaKogdSC0=wjep;GcN;!09d0aT2x2I42@a>M^4fQu=xD^LxlPV7x)KD4$KG8L^}<ULB^!U*<+kr(u3}e2dwn&|ci7A1J0RJ}r{o4?Q{Uq8INDhAi6S_S#nIZV$(PDU8$ZE&I=df(CKRNiG|vl=XEpBM!hY%%tm0@5rq#rkWV5{i4g5DtSQXBs~E>Mi(Sl?WqD>^{HtsDz<fl#1uyU{%>t6n`G^|IWx}ebhD219x?aDfAF!j?>Md)j(D8%Tm^2dOR6Pv3~Y@u9Z-HN5$-_{5Kf@xI<6?zERM9c383Utm?G<n8eR`*WW@*?w)^v5vlLYq0P;i<7jVr3gs4R(VzK&z(7{mU1QJ!oKws|#)u#XFEPSuRxPW5g#>=Oza|RDQKb)kmRX$e`Lt{!4ZKOicrvVXo__O7UIn~|W9f0NFfrx-0gOE{%5CJhvIel4}JNYkc#R3-G`B{k!OhCX}n<pWg!I!Qe1<^F7en)8}@a=yWJnGxWal1Em&l#qD3tg@@Ui7|Yig-^}{P>IWfUFLY+8*%%_UYD7qlPLQdzmo0q**r4+R>2r*=d+c<CLu}G$7Kw9h?t1x({X91x)uA8hS)FYl#%TSjLt!ZCqnK?ZkYlYmc~p`T@4fZNJyGF3MW1l@*W6AG%t-e6b99@o3o<I}p^J6s|N-UaObo{4F4EJDg61oPQElyGVGm;;@@<Y9G=|tn6+r*uO}rYhNuaQ1A$SOlVsfly|Mbr5L$|Bh)SA!!w)u-4DSXfIM%a?aZpB+Bl}tUpzHmzJfR6SXJ}u_O$Ut#shPf%IgP)+&tOXvH4tQ*r_PG3L3VgPFe4Wk4ARuUC@muL%Ypf%)1wAb7%Pky=is|ZEA#1k#Y1SZoUgGV{0A{Gh>m#9Y@Mp+OsWR!0r*aoY$6Z1KQ#kS&AEY^hG8H{xM8YD#NwGe^NAv+Z=2{L|*6&IdVDJKo^F5V92wxzxE$coa-#d)OW`lLfm+LHSN|EqG_|tO&(>(1YGO#gqv6YmaQM4Jq3aR02qNsQ1=3B_AJ?AkxT$Vc99Ut3y+33zLGg#J%>+Zmjg1&;?h<{%P^+s1dhpdjppFC1~&+aQfphzsOfWaMj6G)NfM=0BSXU(jW{{X_A(JjLKO`!FIts|Pp%q0F)Xr)Y}~N3iID4vg=^PUJreETpF*Ob@S9fUgy7yS`g7sv(Qib#2u({fxVX_T7lz7KHa5ELiyHKVAIaS<;^BMjuJ#tOB~A{D%NYecCSU`rK}mj86!auQ^3_8Z98xe*2?j#|&nW@`",567679),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57882},{"Dynamics",27658},{"Geometry",155736},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52656},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",8300},{"Scenery",12130},{"Traffic",90906},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",50102},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6085},{"Roll",6068},{"Posts",4177},{"Dents",20458},{"Lock",13270},{"Ride",23753},{"Boutique",46879},{"Arms",94031},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50360},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"r96_panes",114194178688054}, 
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
local serverPace=60 game:GetService("RunService").Heartbeat:Connect(function(dt)serverPace+=(1/math.max(dt,.004)-serverPace)*.01 end) 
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
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,x=type(y.x)=="number"and y.x==y.x and math.clamp(y.x,-20000,20000)or 0,z=type(y.z)=="number"and y.z==y.z and math.clamp(y.z,-20000,20000)or 0,n=#Players:GetPlayers(),sv=math.floor(serverPace*10)/10,part=(function()local o={}if type(y.part)=="table"then for _,k in ipairs({"tex","mesh","inst","lua","snd","phy","script","gui","ping","kin","kout","cpu","gpu","draw","shad","tri","beat"})do local w=y.part[k]if type(w)=="number"and w==w then o[k]=math.floor(math.clamp(w,0,100000))end end end return o end)()})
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
pcall(function()part.ping=math.floor(player:GetNetworkPing()*1000)end)
local stats=game:GetService("Stats")
for k,q in pairs({kin={"DataReceiveKbps",1},kout={"DataSendKbps",1},cpu={"RenderCPUFrameTime",10},gpu={"RenderGPUFrameTime",10},draw={"SceneDrawcallCount",1},shad={"ShadowsDrawcallCount",1},tri={"SceneTriangleCount",.001},beat={"HeartbeatTime",10000}})do
pcall(function()local x=stats[q[1]]if type(x)=="number"and x==x then part[k]=math.floor(x*q[2])end end)
end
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
local shelves,turn={},0
local out=setmetatable({},{__mode="k"})
while true do
task.wait(.35)
turn+=1
local eye=camera.CFrame.Position
local tops=workspace:GetChildren()
if turn%3==0 or turn<40 then 
local list={}for _,m in ipairs(tops)do if(m:IsA("Model")or m:IsA("Folder"))and(m.Name:sub(1,3)=="NYD"or m.Name=="TideBank")then list[#list+1]=m end end
local m=list[turn%math.max(1,#list)+1]
if m then local l={}for _,p in ipairs(m:GetDescendants())do if p:IsA("Light")then l[#l+1]=p end end shelves[m]=#l>0 and l or nil end
end
for m,l in pairs(shelves)do
if not m.Parent then shelves[m]=nil continue end
for _,p in ipairs(l)do
local host=p.Parent local at=host and(host:IsA("BasePart")and host.Position or host:IsA("Attachment")and host.WorldPosition)
if at then
local far=(at-eye).Magnitude>p.Range*2+(G.quality==1 and 90 or 190)
if far then if p.Enabled then p.Enabled=false out[p]=true end
elseif out[p]then out[p]=nil p.Enabled=true end
end
end
end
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
