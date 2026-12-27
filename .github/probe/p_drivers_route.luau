local PART={drivers=true,route=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpux%?0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^(AU1lqfyN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caTm+&7Z3NGMpX2nFAfW7RhJ|2Czo`1Dv+aBR_SLnv2AMVoB%<mMCk^s?zFyy=R{p`{|E;(N2p>LMh2X+{{+2>^SNfQnX|rnPy0*j*rfv7l|J$!OW!$sYgirl9pSo>q*YYzvo@~>kvRj!hp{DaecAByLnA6nF&6F-u6E|`InoNoWThktNtE!_g{lB2ob?#47t9uQ?Uy<if*2Ee?vD0Su)KBU6Nv~BCzRu^K-!Wv}XB|U^{hZn%MY$_*NFGp^3ATg+q38E<Dx;v<Xumw5NGPwJZae>mi5rt|7dsOfo-qBcK3><Zt#0$xPUrbFVhGV|<*g7Fgvo>}71d<uoVxyo{oXN@i1a@ps|5SDvvZisKbO(Z<vJ&Ulch-TWP4w~xpYncc^V5I&{)u*u^<AC1qEm<sE8Qe4eYepw>AG?C$Fv)P4Ke4C@Dw&yfQpI;8c;pWx3bp%ChFVR(Yj-L*+sE6X*@y{;cfUwYRS9e+HR|SH<<%FO`;4<rb?p$wcB<zGn9S-mX4<eMsrJQ@s;QsL<ALaQCf{TOxugkzQ4%_WfqbZ*_e+_g&P$_bVb+rM>W@*4#<k?~la_|40on3<Cy#dWMJhedMaEZNA`sp<B0)-&<>S@Ie#@1Qbxf;YdIM1qgUxVFJMc6o<nA2Oy|C;DDq7heJZq7SY_M-3S~iZu6gdS2}?L5O7r7QeXr0rK{dG?qw9obIH8<-|IE!pYATgVBlNHKDYb!+f5v!-Rl%8ckb<b@F&g_M^Bk|YewqzRs7Cc1X_(ixl<SGuXNuue_7uK@R{;_uA1(%v->SaU<-7gIOwW_z29Sr!$ji0nk~`A@xEavn43uj9h`$sk|}+aLW?CcqF$8|rGG$W>p@W~&G<*fy9nAFw!@cAHFb@>44VUHW7X$(kTB&@zM;P)SC#Ys={sJ^<JZ{}$Jxp0^dYmWd(TN)Q-hGw6#Z?$0YQVrfxtq-RQPVSU+TP=1yet7m`Gi{ef{|DJ}6P<&n<)8<6Qh_dM>|P-<>&Y-pRsm$@=@3XxqjVzMO$F>YL)QjhCDAIztJKM!w(o^!~YL<53ghgg4R3I|e#PBr>9Styw~;RDM}2r6o<_XZQ>yF!kU21O=^Q*gioaeD76Q?t8=I^-p*5l;y{GAIq82rQvq$c2^ZbzxHh%QzxlR6tgHP<Y-prLRDl_y25aimvf3Ez7_?i<QLGzMP?Foi9${Npa@#=bMEQ4x@E|1c^A7Uafjvzx*}wLDU``S!&UnHVN|i+b3EUEO;#D-)@t)o3}KS;rfMH4TSs2T%Aklq8SND5@xEe%0<Pr$Vqb&#SbLOl*Pl41t&`J7zQ(%kxjX7X#5(=`pS%e>=-!;HfUCX<I{XXusA}BXdLObf^Mi2d^6r$}ua2uiIIOPEDg4&2t*&KlyN~}Bv%01?$L#r#EjI<O<eNF+rfwJvsgooi5ui)JN|lo*s(?j^mZ6P@g@BwyOI&5@$}VlS*)`US1>zqd$;L7vr3cw>{DTit8~U`hh=E0`gzM3Wu@Ta73bWr+4j;OEnj_tJkDEb{OMJWxFPXrGM^V-ZFN9_;w{6M-goXtSMLy4ypv#5#iFiO^LLyOkutCNL@ik2v&8mnjAhn4k3(3+v6D5f`kw^$Pm;zElEF*an0|CLC@jMr?wTq>jb&;D?NlVHNvLd4*M8u^+vn~)Qg7`cP6)Zd+G{Xq+BnmMO05wCT?gvW*fkLH}k&%(1mk3Z=SSW-AMF@}7fhhI@k&kF24UGpexka)|D_uA)66#VWqH6?;0|vW5K*ZEKA)pNm$V8^rCKOUC<MTwG2!uCANCfgKu`a&v?$$jF56_AVR1l^16cS@3UbNTWK!Q<1S9~MJf)a!c+ms1!%s^O$Fa^N|e>JjVgyHE}V%$uZOD0Fk6dx!?1$i1t8XLu+1jv~3$qR*Kc!()4j%e}ZN~|y#h_ZAn6_n~gDJ6)axjZ-+9wG}%1k%w6#G$Q%HbHVyp-bd+GCex^U@R^Y6Ym=<#0m@p!Ubwz;{XE~siCh|x~(s7+l71z+nY@GSNALX?8{Bz*G|(%ndMEewYM#)=<{da)EB~KXQ$5jJtkT1=6;=W^T)22HHK9s4$SYl-&$pw*;U-Wg-sK54)3kxFqu4kklnB2_b)ZGjoPex237e15oh<|v-Yjb>FU!gaYZhL+w)|tb(4Rk4oL5r8s=LmUvf*yS%aFwsi_1|<bS{(kWoT{jFF9hl1F*(yqgjiDMHtGAHw12mq=VvS?!j<iof>BKl^^EYx(1@P_IIHuY|I4{QNIzR_7B7Joil^HFMzR;_L3ie5s%6GSkU~9Yvut+ed<Qmu}>_=YC1#?phR(r&}Ww-)ub?H36Cc;ZNf98LFc=e(d_s+dlWU_dRuW+p62n*XgTn(>=hs|9|#-<?U{Dc31zGFL7rlOl#her2N2r9TDH|g{Z4`s)FBa01}bnMBoUQt-^yi7$(WfO-EaQ6Gxd)`n8#5po~V9iI6yvZXcRVVu#m|%+}vS;*a^JQ)lfT^Y-TM{<c+P$R0-?U-p<biUs+>CYriOcbg{S1j8c}aVzs=9lx%!TVGvWNpa}z+^rv6NwasrhRUiZtgQL*Afk8=Ho|G!PbTWX%~tyL*HqVXj2mz@S=dD>+sND72{r;z8ySn!i8vh#>y4}qMT(0hX(Ep5Oi&Y|2@1Njjr4DoM{)d)S5kkbT<X*9hSq%x_glNd@4XlBRc_T>ZR=cd7(hn7%t{(0K52Lo*d!I{Uc=TULD}c_`muc!bqhI};&ml%-F*RqTzzj>hx>FBHtXG{>FmJkp8adL>8;x@D|{<Cjuq5KbKl5JW-zyqMw1kZR@GzZl$*WNMRAF<KZWeDySL>k`0`b!NRyfsCm2Uf(~8V=WRe2~c7%bjMH9($=!#6rcvZpW=Xw)LTE87|ICn^};ElI8f0Hh2*!LWmE#w5X*m-z*8Papl!CZbB$^DM0%guzUD;-R&9K03neyVLHl~##vXSsbP4cxrW-p;`&b}&-1x)P}B+^NGZ!?rMcH_5vhL#NM0#LAX}K3A_?Xa3I*A6td6+eY<SbvYn-AvP&1vt_A(%G7s1`?kERaOK({wK8w}>u%3rUrGs(-I>2L=Nfx2foW|gTEGO723AOcq04u)U<kfg;fZko3MdIk9G-1I(*Y7t;8iw=>y-7Wb0_C#F9j3MzYCvx__V(Z?*@kI!@@#@Xb%lNQ3rNdNO2PWcHB*=c%?zo)*1Fw$F2RfZ~CYN<j}=J!N6RWZTHiMjWOir`ySJG*VvO3nAZd7LS<oJ6+ZV1`Crq8NB{(Oxu{oo{<h`(x9R$tS#vwNL0$YX-|_gHyE+hPOTT^F00lHu90w>s;Q%VTS9NgRa|gf2`}CK$L+7ndX_z$UW%?}JtwWLSd+%6MXRlQp`e{1tmEP{p3{udcODVyOd;WLlUza$y^Oq^J&E8luQ+w{c9<g$%2oV~D`4Lj%)(1w6$pL3ixSyaW%znA-4&9u;|6N}1Rrz|ed9!Bj54}Mb9FFXKc>$^9u(8Ou$VI|^2T?8(I%CV_IrS1DGdY$3Mc*FW4~EV`zb&j#93`@E%>1iMCNKMy+E0yHBcz+Pn`lG5WpUGPlx{ATxSP~XQ(cI&?slZjUM}h0|H9_RnOc|g4rJ~l@2S!>WM0rchnmT?=}Md&gqp7&SsreCzqp9D)!X!(rmJ>?1BBeZ{0t@Az~B5LIm3)H8P)tI(7{0yF7$+tS3~6&RY3hD)m$!?=rvWaDQw&-^=|U37B%Y9e}X=7keP9&wK;w0@Lp4Iy(-gQN0@D@Ord70QY=3*6DLuAx~_?WWFe%u2~Sj#UQ?0!MbYlL$L+q{z3y?cYs=cqL8iW0FFF8KycGWVo4oVx2H3D4g-S&ooc~QEtwBO*c+TOw_C9=;w99_YQCL`YV4(p8Cf*$CuRUyK&xP*tL8sch+AjB*AFs#$-a99MF5R)G7Rf+QP1}2v;f1KkisN^6-w*v&xo>Vg&XS1`?Q$@hw3^K;gNdFe5FkKa)-Jh&&i<Pz!>#<7?(XJC7Ynvc$eI|Da$=-}eu=_nmko{U$fA%@B4!0c1HwiO3`@p?L&kU>=j)9E8yuR0Lp#8Q|6uckhP5blw_Fu$Ckj&XXRG~E85#ZQHxLA~i72*-k#s5AmGGozdG59MoThB-u+OTu!l7?fF#=+(?K0D*Zi3(trG6+u<|2*nPx50;-yox;-oJiQVrB~Br3~HTBh@UFN-T?DXe3ocPB9cIi=Q5=!~-Q<LPDZ~vF>xfIXfQ)2FAifdm)^-ZO|4e`*wYuWO?%?{-jX0;!KzSWFaf*sZxj$q$DX5IHZb-3MjHGlflFdBI2s1tETtW<VUni>H~2Rq0eJWhzbkNO@(NW6f7H9@_W5)dn}63WK=z=k1%B8>8o#YG73da1`sR{((QtxXR7}}T-{13c{XK9L95>*TG^5K3UsOPJPAS>_0wg2D5#+0pJv`2fvYN$wRCxm)ieIrx$GdxA0#cu3sR5_E-O9e+7wz6F~T5XKUT0**pDJ2;`2;bBZ;B-Ac(~aT&?OIgq=O8SwS=@y(>+8ki3wH<mfmmo&-Hogf;O*EY$4EEKy@?#4+KRP=^VcY*38e5-b+A8nHl4quM4?VZtGSEjp<X3y1>YvQLrmSSA@n+dx{71PM{xe32Asu1Zzhcy!U)QwT<C7D@S$W*3$&7X?KzLv=21<+^ktE*O_gNkQsaVPq5$u@WP8A`-(hBGM>GU=bTj=4KNkp3P>nS=o``NIZ)Yg$t)6QK2#ls!KDD3=hrLJuTB%t<yLuLMvf3EXGa*^<d*knbL!Wfug6NplDHPK$$d_#%HtHY@UtG)!hih0r7xm&n_NuOl(6kBAY4}3Cly_DT#~>X6c<^N{uB(@^=u4m6|<X)$2z-PRZ8cjtH}~rwc5l*HL4Y(8e2*o<WgVf#t=an*UkXW6g2e;dGiI5}DRI#@TEUt+m!XvIpsCXk<VlO+!!_)Qh9qx)p6`Bm}2Qm!-LEF6%7~cDYP!9>*$t2BGL!Br(Ne#4-ozWFivG;dm%2I2;ezx-}#rk}{QGQ{}o)d^BlEl?4HGsg5!s(DOXa+A#<zedeIE^<|$8@$lpmpQu3vw-_91nDpc&5H_fTKF1DlSvoYXRuwDA2`CE-8WV@pmYG5N_C|*zfoY8NDyV_9@HjFs5HP~oYsdvE^iV{?1YFr%YY?&!iQyr3V&DO+vY0ZZYzifEHN^%LFGf_=i<WPv#{_#pujMg~Hh4T83K8-iofRKE9L@$w;iz8vkBTT$MPm5T$+jAG94C^Ps{{#A1&G21(L`E^4m_EW87o!PUaL;f1dV&+jqsTfI~mb+k^?h{&)WSq!nw$cY@JTTffOen$)N#Z5eyF1(8vf(i~(q5SOS1xc)%#g386Awb50p*Z0Zh)(sR6UJQ>BFP=A7Ef~KW?Fc35{AV*5t7_?f1t%$f(L{3Dkj2O{KkcMdh!N8qPr<2Ty_@b5*?L{dk(o57X&vw>!I%!o>&e~O+7-U488hpvUEPeW@h!{L=6BIKAhnb;B!5JADJR!N0993Iw0t8Yi)6zUDq6ZoOp>in*rU3(mm>B8-CL=*?il8WQ^pHJjcIa^_J{oZ%YFrQ+6BZUNEgTxG02BrW1hJ{Hq~(D`&IW~zOp6FIeYD>Q;$fLGP0V!Hf;<*+B#wes#IRT~Y9QeN3rm)@ES&%_(vgyD-@6kSQ1eARG{^{NX%Izd;OHcdn1xywZOQNuqh&(FG_1uKn`>RDa5b5{E;TnucBo1X(}A%NBf|qGEoewQBA88Xl9CT*voa;i<ziV?9zpabhx535il0L7%9Jz`gcHO}H_rn@tdN_0EQ&mUKu|;>X+`B|E`gyGX$C={V|ByQ>Ac1!Tr{f8(>UpY+P1<(uxudA0(pTn8eA@y4ibj*WXA1Ou&bOHW2ck)SWYSjlbS{vBv$CW35{SNtzc6pXc2<|0qvEN3rr$tT6-o~gu1LG47#{-Y%L$7yE_J15DX7#0RTft$auhDA))v%K%_`8CNf<B?_Ko8#b#sKXyj^2_^);I2C~Aa#I`9;R0IGh0<$mx92^o3<l%TU98dH(@jkTSh!hOa1jIlo98^&mBN=KGL12Uc1|Sds008zsps$lp5g64Pp%&P{XBirWRu4cPb^=CsZ3CinuO*dgiV`1_1QMFCHkwoM?+9WZfj5*IyNd)7kH)9yQno~yE$9L@-gi{fKf;ONDL~1V5^6+<6LQi-NLa7ZJ}+b%LAo7aGsMQXiE!?DlXt4PQSc7}Z$R}`h4b~^&4LY3Q5#o@r!sSx6h6pur^)Xr4w&WmNVZg>hK`*XO#K^(G4DNMVe%_BnyQKq5@E)Sih<b?`TqajC}Oq|E=%zIKt**Y?T0FS-~ChSJKn)23E^~}Nx!Gfu#>1;Qt*-8?<2!TO;_=M5qM539a-@ei<%|`q5)gNUn1|-0R6S>8KLW(j(8IJQ`TgVowa2ia&9pj66p5pa12Z1oz8QSV5OL44Dat=%uX%#1Pe6fs{D^vTAka<Q;ATvcivq)*(>i1?SuFcl*q3_i{gLHkj)7!`C`7-@GX{D&&|&|Y+~1D$X0Fwa|bxdk%gTT4fF~wT_1{x%KZF0@ps3_MexM2gd@>I=IKqDsG^_PDInG1P#Wm?-fLCuF1M;tNL*~T7XbHdcMb^My5OMo^^TeD-G&EN+xXab5@B7%ew+ap$peAR6rHN|C=HxzQI@s9Sqo^v^Ym)hOl8tf^1wr{*R4mA{Q4R=DAx0((qU$B{G80O=6Y|vJQpu{m}Yo6vJHLdD2n?*2#}N+hUmpXGaQJpr~WCx8}n1XSKLwwSbc=RA_YTOVa0X0q9DhHkDXmGYd98EIg|-K@Wh+v?`RGvj={NL(LiJcHXtbHQ?-3_Z58Rr5LR07V3}o)Z$V(N9zB*DLUxbfsC^utXwC$G#_~88eSi~aA;Lo?M|o~1&lTxa*lOAt<7Tf&$v?0MIG9s#@yZ`*)qe!es*0T=3-+s$NmKS6h&E4Y=2ccCQ6eXbC!9@{ifB%Z#!{*eJf+!cV#qba8tj<yw4;t!Ghh7#*y{!zS0=KW##o*<!ydU;n7?I}fv@9dj=sFYhT2=&2fW5Z5{}ZS$;J3>3Fe;*<aL?Tq4&LA!67T>Z4X;sxAWChGCDfo<DTtrMN~nlsSZbY;?~d==gSgejK34xubI9~-1;`%;W6f#T8j2e?JvZjU$j#905pC{yNeAwl|O9m_!rX&x*l|hucI|&Xm`kPTd1CVoT9{W>v0nhDaBJP$)@aJ(=`<NSkPrE(Il2`NI>51)6>z8CGKGQh9d1>11FlWiuMKhH8{KzGnoND_etO2W!J-MW@T8n1#J(!Er&y%opX^$IR~)clee8;aJ$>~NXxd1(ewoVsXp>wSlp;bDGBUSMXnl+@Dv1vq&hK=tj0j8VhS<A5bnz>$blJ{dMDh)O+BR=AZ18^d0b#4?Vw3MHaewS%eOU15+M9f0S`ySRodYL*b&FRD8JaZB5FKj75E`;)-&iXb)yT%*1*DRVP9Z7*$jbYn=hB1A2>Sx6n-y%bxV?}B}kko>2U|}=)JSsH!08Q$Wx@T$DC;0ktChQ4fa1X``;2R%$JFP8EZ8JBT2ba;QQ=-VpVM7PGvQ)xCq=&%o8HVsuMd$Vl|+%I+Exlk#9mBNxu;PnW$fuy@Rj3JYJ&O->xn?TBbSpOcg)C)%4kKrC<2q5Jx>~l_ywb#*C5lZp0O#=1yYR3@|0US2qHcrE^ReRx064Rm`pF<$J<!q#IV1d1iK?w3itZ#bQ#1h+9k5vlZjhd*!3exY78H$~&Q(e&wl@R_DQ~iPb&x-x>SD0)txqe(<edDJ55VN2sIk`{CgoO~j^G$H&u9Q;cnsgxLk%1ZCj;eIYYXNFv3=Lle1T;ijYPDaJR%+IZmtt*danHiq`Jc_8DmExTRTL~)lNCx1W`{b~u{ycGLUzHx^OhX%SJ&|24+9c85RUx45+nE*Frg=xhBcr$3?71HZ*{OTb05Q9IYoYBr{5T%VcyKX^>+0b^h9zmJ<45a##WdD9UxsA=?qj^06YX(;%9WF{g2hOzN0}66bYOI7*STC~NvFmw&(|v^NOCeXIbfa_(@zuUDG0EC<#0_0QMZCmuCmXWZILsGL9}$4jNRZUS@pbrg?ku|s<n({Ejou!}gFsmnGCCsigIU3NY2V7#?1Zm-L@lTtV~+$~BUZ9HUxv_5fVOq;<5?nC`$_ugR0fSP9su4Jw}t$<Ro^A9sDhr+tyz&~fCWSmup9{nTfyk5P6=#q2AZ$J8hCLsU>SoGM2Yo9y~=$Q;%A_rpCslEE_J%dhiYI>pY*J5pb1^1WD;f&J&5j4eZt;vk#$#oj6jb7f~udA*t!BjrIdS119SNdgO|iYKsC1a@_lJhSpP*JTPyO#lC2F=^h-OVqO=j!`|fQBv4L|6SMHMuk0t+u?`o|!k1nn<%Y*34njS=#?jH+hd?+N96(F^}8`MF@yhTxN$~r;rGzy1wBD4F2?OtXFOJYwi_EXZi+acHkbNnCasX@-wte5RmoakqnK`g6%ZY3N9^Sm!{^BEBNQ?J0NPf^Ks`4~i-NMD;&fvT{^rj$}oX%ZKYoRTClENlLz<ENE?*I_)S%<!pEz7$lHRBNyM`CmP=GmW+;#bD4)yRWj=B|O!3cWVO+=Ob-%S+8W1t~w1}Z|n!S`j4+K$uwbxE-}bU)7!wAw3OU5W$hpZ@_gg4mg$GARY|bD11;<_^P|`;CF4~vbO(xeN<UCf(5iJX<K!Fo{LTHeP9n0E;Dm=4ERy~K`#9dF<v$5GItn)+9fbmPo$S=Ai=9+57J67)?Xs-xd>L4#vjkdDoEoP6<hc)GH)rtpxd!=Hxa-=Vu~U-Y$SFJ##R1Q;goEVx?5wuMzrEvV8rbRBWMvI^oOUrrbgy9trFwy`ui6TKyYZ`&Z*RyI$I<(IPO$gjwzQM+aw8{yCm|UbKKIJ2RmEDp;2Rw%Fh~kFsf&7Q{)O-vZKuKYC51Cjyebq^snb4nj%Q*(9Ahg@cQPuOOUMa^{9bnF1lD&FIFeVtZ0TMwWUwy5_5o7L{EJ&+^k9Q-Mf)P#RCT&q!$FSP)r}dK&EHm@gsnE$T8@U>`rNRs#x?*nfR%Mp;(Mm)qaf)-ZRA*@{e0!xM}%f$n;~F+TPrN=nBDoQVH<y?6X*0P5cK%pMQNy^#h(PjlWNgcR@mQ3ZCbVWzV%Ki|Nbz4L8}4D=IRa1vQ$XHfp=YX4(x}5DVDrS5^Y#e(wbqzg2acI!!2xYLaDGZjQ6OcG~RvHvB!TSyKy88G^ife;}tq)8><Ml;*Y$zW1G%mmI6)K>BcpTI1x~p^ItfBiv55XGU2O+X&F*?5@JpgmaufEJ@7L<3e<Ya*!q>@kj1iRAba?pgfA%p+UC#sE;kHi?9Ezf>e1om*xXe<SZLNl5vnm4l56W+jU=qCdXwbHw}ZtN@nfV1=}jTa#wxlHlXZwTwXln}W*@P@@#BtIt4IeoRqTt&xYe?2n^7%(A9@AVLX;{h$JDjD-r%d$iV5sq0;_~WK+6Fk-P{a}H}K}%+!}AsH6XcI+ugP4`TiwU1wwik&i06U-rJ(YeiyfetCLPkR`WHzOo>^tVffmKvTY*_wQi^rb{><mYiDG2?TkQ?ra<M|S>0hFCW~CP`(Zm<m)w1U`C;006yFsz*GZ=lFm8KM-(|*jr^-gJ_{Xyiz^Xe5CA$WUFdwCuOdFIGy7Y&&<Y2l^7VR=O7XdypE6h_Sk|1Nl`y&mBNzB3pttSI=ey%`jDZ>}ILra;94V|@PTCOcRbF-7r(@yr=eE&8eU~Ox&b?;85Fm8!3_})$w%^4_MIGr!fTJi4>3NqDd^Q}{lad_XwHz00RV#aIO^16n-s2KE@PQR~3(xe9jcd#;(G?(ImJ}Ji|FC3~vhGi5x+|BDIiw8Ie<=x2s=`WewOXKg%N6~5u7j$?hw7tj<i_(LfH*E2brlh&_(=j51{v98RZ!tT+wZ#Y8#TEoXiOfrB{u{*+Iau&|iHQ8O|4m++%RpK@4E#|_U`oVuwS*gRf@G;BbP4uYAvcJBcW_YaN?sp^jw`X6ixs@W78G(YnlYg*gRhnqMb1^2<vE{j#}UYy(Nc8hZJ>wy2fdFA4)<{*DvG$UQsE>0^zB*&fwLs<H1JCzNU)F$OHV@~o$kou8!U@0!*I&LPykt=$r2x9N+`8}FPP&!{>PW#s?qm}3^PP}>xx)YrAT^xWP?$;-ZfPHolT$PmP~8sK6*{k7NKG3+Y>dhT<9asNvBE%qmlYQ1_&nhfWr(E!3bQa^lZzS(vK-R$x2DnudTUTX-LJk8X$PC6;;AJ<5;EHEYh0|_yZXbHgW{ZTD%dcp6YgSZKFhp>%alF!)ZrzJ2E)rOGAw$8Nqe8&Kj#$d5bzuiH*aM7}D+EIRpd|Wgx4=gUrJhfASJp>L(fSgS4tyIVz9+BZ*Jb-~aRU=11s379zL_)sI6qw;I);()JWf{TCM%MpA6~VU@^#!2o|4N|-Rk`q`kf3-bz=Dj4F}BwV#M-v}?VTX(2Sck-z6oW%-Bd@HJ))5@U%321dMvqi=kbmV%qN`-<=FRB3WGT^~Acla)H>V)F!_CyM$aV81-TIF;$H+(5tu8#oPT*V9$@(D3!O{yvPRCa3&OuL;MsMrMPLWM6hrxpH}T`FadN&MuR(7u+Wn(xMPAG!+5uh0obnK0o4Ngo;!|Gj>st*|I-2)lj$(jHU}(iq6$H_nnp)NM4r9#`So_Ll(NwnGWDL8#C8PRM*aQS{U!lmEY1z0(ow>h3gAKU~YNG3}w|e19u~O^fN9NnHYx$WST$pLR>8igmrP70`yA6HqRR$d0aafRbQ>Y|9j-cqMfU5jWgy16r%GUtrzOIOxL{IDX$Gusu8ogaGg&&mbjzM`duzdlH~Xp+zv>J<xI-_jtpS;7)V?O$JS@fADi45P_e@2UeCpUZw#>PrqN!s*1so08Mvf#L#xY?s`6SB1b3&kF?k>3NajToWwV0R3OVHnKIjHHv{w5)APdN34FFT9*p;dl96^{XW+yl)!8FrC*B>gUt{-dlL*j69IGXu58YSsFN#8F<U%X@lJc)PmuRS8d(UE2ciU!=)w^vDCy-H}48tpx9~79pYOn>5VyeksP<X2EzOIc}@@W!WLPdT5^Ym>YPb|&;C$qG*MybjTmIs?4iV?1BcnYxmZ)xvSM4_z)taW#a8%ydkF{9<akY?CuZi-T<Nr$ogL8)avY%X?O`e~i-#-%Na$%rs}%X7RxXCw3I<@2P}*Fc!m4`8fN{&7l3bWZQ#rlbcoR;%>^j`g}mke(8N$h_zl<m7sdWrJKYZI((V&_-x%6c>*aQx%KuyIZczbcfKrGMdA(BTZKjD`6dq09h|#9qc%og$gP(11zE+xl=V|=YyI=*pW^RG4>1H8Q4p0c``#P%Oh)u{4h?ZrR~VqWLGzIC!$$+DGnCL3M$!GY9dVs%f~&7gvOxpa3MAdpiS6wZzkK6l!+AvLn>>hCAPCcIwg&Y6(U_PEe3P6j)ocTl!TQF!z`3(A;{`hmM+Sw7L$D#_NMConx*bYPNmvFW}iUk3Mxhhh$nrXn^LF_21c``JvY9!uqoIs8XaAR_CzXlP<hm`jb+ILeD7kv!=ShL3MDl8W-@SkFCnAs0p>sIrNmz8uaFiL_`OJ2f*-|#9qoNW*Sw__G%;&@Q~6Z30wK@xp-wFF^W#$qAHZct2r@+OiTS@S!hQ@u{_6F8iUxO(bYq}g_xM%FlrTT7n<SWKOBB0gYy>~L@q!;n*Lv|bee|TKXf21h)mP<tjF3%Xg6;#bf1rV9TzFw$aBIQkvR2#ax~h!VS_89iBSrY|R$F_8U~5dc1N`lmO*RlnI}G6th!02qZ(WIwO^v9^?*-<7!>S>@xG1$x?9=uI&#+E7RgbV=O;UM_f&m{2@Feca8+faX!#^_A&c*gSLN7{r9i1LyeLB-BLX%X)AR@^sMrL;2dWT%Af7b8GTjrMa06%6bzHAq^6+|H*N4JpRqCK1Ih1rf)-uN0u!Tci@J^_lFCkI6Z297qjofq_n)UKe+3*_tG)u7t6e+U+(BSQ{C+O(&G4aG#JC_{IL{UN;p<pN<{a9bz?bccO{a>|^aDyq{AJi@WKV_4f%)P+cI(D89@-n9z=@gY>9j0(~mSR!ywk1F6Fd)TYNr6EkI*=|OH-_<=!b9B3Zm<53!I>-ghXG3?sQ@Q5OYHBVoAAgCHF0qL`u|z^5Lc4*g+IG_V5meV{wrSq?+6RA@UF|hmCU%Te#{eJhU7{*Rn&YP|Y{G&`eneUPX(;=aOm(+5M>Pf>$r<?sd1?IPC*%^v3DvXA<W#beYP7o^bWtKo(*TM&kWFNoQ*l6{sC@(OOV1lXDcW|?5q$?LwZJXLBoWRJ5m6Z2iZNB}=(2zx?-pnQoUk!ykG`ar;3GecQ5W<k(d7bYqp#%(3Kp(`I)e+|)EvJ>NKEK*sTonK3>wnX$U6;lsWJ7E@I$8elXM~dkxYG&7Jll2pa|QJDSTdJm`-Q+6lSJjv3?g1ppdfk;~KXEtgpUf7z!fuNJ=V(jjN)dkIqY`|5Zl>lFfuvuSvhZeKQbgtYdFX#~_Cv3xp%|g0*L9+Q&zK{V@iXL%~9SC?K*12?=16i@4Bdh}0KeF<`g|g!I^PMwQH2p~mXcma1ev|GCo8b?6bclLmyFg$E0ItK*J9B3>Tvqf;+HsAKRz?rEI2^m`$+qbb#S%sP||n#4Sd;VJE#sK=LxwX;XGZTUlJN=h}^<Ns&e6!{3C^Zolmdu>B`CC}BXo}S!{ieuc4V<GVg-?gI!vEp;)(1naVx2V+E6xr*TzhZ_Y@$=jUpKjIK&MM2u#}4gcA@j?TaY?k7F^?nL6D{{WUHC<D#=zueZ(%`e1!}pA+twj#=J;Z{nFbCDq;31rv}bPU9a@k`(Pu=0yKziyz*NiE#C>Aig_yN)46guOBVd4}ofBOaHQp<;YRM*}j<tn7M8$=#A|rm_G;~zQy{eiM$mbE7$7#Fplr9q##5x~)&qxOxilm<}ODl1G*h$37=EcK~vY*_rZ0)uU6JaoG%E*uLzw?W$T><VGyueuy<Zi&OEIup;tXxksdHGd?M8kw7&8GF&xeF|V_#kN)L<RN7d9r{+P~~paGhNw(ZX@3sP*O!Eh3^o2f{ecvV<X<d3`#N#v##1r4*YkUb?=esSp^GsHaSbjH@KpWFxx^EEbqT7B$Oa|jopj+G}T5e=!q^D@GY=aA^SIZuTMzrujN5J6@=v3U^}_x!3FNsqxqlVVWDCM!bd`Evom^XIC%I4&?3L%OCw;7QwgD0Te}*`9_GCtK(@bwKFkdgq7pV1&vqpM5>`PNZZHyG10x}UjA$-R@?Uv?0m&bJw+Ghfyw?=9MG*p`IDl4*W1iuTk<a`yn=C#dAOYC77A#C3rBnnap@NYT5*%fJPg)5=ac&v8T6&%tl!zgzGrk^L@w0F&s*VR|68y#N1~>|atkop`t%4|h?Cp3^%(Z$5VJ_hQ&%Ib&qss*@;)cXFCYM@Up}}(<95j_>k7hL`>fsA4^fYjCT<6|3$E@9y7vuC!NFRI@N;Po%Gfca8$5gyN5HuKx*P%4{n$R-8gu2*CQOAQJjGC)mNqwr~h%6<|!Vs<*P%F2n>pO>3GJs_mLZ=AK@o7*c4izk{|En+rd**c(`tBAKc2Byvw{(>nzlx!(Z97#*nZAWNy~5>50SAG5D#n4(6CBhiC6zZ(9Ol?peEDWyPL<~6oX2B{x{6VFZ=sclv~mWs%k#&-sV__34qDp)LgZfCXts<N4MtfK8*b72bC6;0hwDySGdcGA!anUq`coaMX`(gPfDm+tJ^F~=f;sUd1g%Dq4l@Y(j7HfjYIjobARQqA*e+hUH|o{o;6;+<mD}c^-?s@z^vOa%@%8!I1iTH0NL{!&2VgAw_b;F2bWDrl;N_i4JcF7Z^<x3eB!+p&+R|9DJ5;aNV_wcb*5tTAnB8{HI6j9PKOa*Ucp$5Xy`S0u5GBE+L0_-nK&--1Qpf&|Cajz*!LCJ1z0PjP1W0S-+!66H4g$6O)E7ymh`SP~7@<)vz^5*wfBADI6z*|bwVN8&{X{nBXV^ge>~4u3&P)!2OH3qAQFyx}|5>qsd>U#O^caV<dZZ1Z@k&eUoRf1;F~$zMl;$EYN0HQ-W53W386kskc({W;SfY)7jIi}c#%(!!3fhT=y1*-50$&gxerjT6r7z*NlRr=V8Mye{4DZA9KT;(l6&*s!%(1zlLM{}k<N;{<GFV|!3K2O%#<HE2pj|t393W;RAjE8C3Z&k8)$jN)6RzVuHt06S+KDJ&w9k6WL-A<@4rc!{lIA%r0S4{gt7Q1aA#?kz%<&W;Oa2{;h{SK1@_SSU7zFj%lo5UyaCMcYfk$Mzya`1NqE-uL1AgkH<7}%CAqmtS(uIl@!9FmRED&b0aD;qu%#DO2>6)Y~twr$HECV*|tA(fz94plz<!hpYD(Y)KM<j_lEJovN%w|hnuU?7@G~PatSy?h@qwQ^ykr_Sea!<Io$h`%<)6XNrUM{5;M%P34n{!SHl6)=nYb<2gdxod+0GOI(t05{Gmp)47Agd^_{FYe!LWAK774)Y<Az-gTzIg4)h)l0lD-%#T{0N+wSEvOSBM?SNv`fp;bY2yyC<=DbVe@(nys*&(klElvn$Z$;i)_{U%0NVaJ)ROfc*X@&qz1|l%=Om)@}8OjP35EKlT!=^nqai=rmZATyD-0w1oEK)+yWo?vnO=NyiCH_a6&4Kr`*<9&AiqzHf#de{S8FWbpbvEg@%eo#aZxDrJf?eErx4ni%#w=R)+J+c_O)T{<al6AvZRKAG8nhcDSJt(eF3z2I@pJ0%@16R;KD%UV6{A4`|CeDz|_gR^xS`#&GFxpubHFo2bgk4)I@hC~OdLUoMU58A%I`WcCOR_p4Gfsl#S}AeJ?f3J}x;+j9$Suy2z|3l!>PLN3W!y91j(WpH`;1tHXulL1#&nfn=SYQ^b>hX*BCt6XQOD2!(3@-eoIV%}}JYZm-l8>@_|v5&qKGc~!ueQGUhqCu_8JgaY@Q{NP2uNfr0Ji{UP%=dapHL^#Si?M7UXOQ`ePtAuNUVP9bfy}dUdS4!{R`|(32xK&mxa_eb{ajJ96oQ^Uuex-pfFP;mQ3zLE+e=Ys=_nvx%(XJX&CLVJv>)50XwhVVkkh0rn#3UZSWrSI8H>ahDOf0^#cvFwHw^zYt%9^IhvBWW1g<3LpAUK>@kA`oq4BG(ni;Onquh9(T~}f?1=OGq2cYH}c-ZxA5IeuF#5f`J(f}xa_S5bltZj+pmOz~=C^?nt?Rwhq9IUpUF7}Sdr^7Np5G?XyB_{~>EsHkmcF9ul`q#+P+JJIW<$C2@OQP*$;9e12CE$KzHo7D#j=Usq89!+sVYy(SB-89b`Y{|K_^0swG6x&6Uh&AiYO?c~1(Ba%Z59QDZ;K`i!X8Axg*ceB@?gxW)BHHWNY)3aj3P463}t#G_Q-xws!S@2#Zl`TN;%Y;)tlQoq>g_}5&Uez7h;YhXmj_bxA2YpENYDja0QTI^_GtK2!m5s0LQHWc2_H52HHydNU?b$0p+lE>gegH{><f1sUn8=<VbdhJ|Qj%BYk(8kxjYX1B$cGyjxYU+)&`x%YnyfnWcNH@oS`oqBYTgh$;pnLHJ?;eVjZ%d%<v0rNUEL!U@m0TNr@QRzrCwnh<(OzIl@An_|P^W+<W@V_MGxF!}35LL8Y>dupZlter4pvi%h)^9Jb(gLM4iJaG0o4v9^N%o$aT(CwP@Ij*zBE{aJV>k?YHo2e-|I;5(lx$n=9J2=9S7J0@#mbH%Qi&rQmF>4MhJX1sIpfQxl@Oouz%54RVH&B&@E&|LJaJ+dtq@ini5{hcBr*6j|;v?H{2%89tL2M9a>WpBm4pK0|HYi$v;vl7xKE3H2v^&Z_D$dZp%C2M&W0yzNh>?~NPOUYl)s<}j1WHc~raiV=bh`5EIl&rK+h30oY#M-6NS7{}hf}WS#Lp9I_@I!%><e3pLIpkk!HHxadtl1y&kJ{B$%s^HU=*(uw%R%pwT{`UUAp%y0MGi*^vALA6b3Yq157u5@3Z@Jj1!>qsc?ZxLjb4iPETzzUvYI2w;w>2z(N@Xn>vvR!C@`}=cqZ3O-TK=6!yy8o4B9KP~FIVzd_nr&vfA}XUFL%EqC8h$3tK@nJSs(L4tuZ?ug{R@M#}ga}jwlO0@Xmi~7(d_9apT9_E$4=OQ$FMK&F`lSapD)EofBhg5vw-JMh2e<Y6ieot8*H3>A2+?5`c8}g%P)@&G4s3nL&8J#7Q*ST)MagM|(X=Bm^Z}cC@SwRxypau=vLu|$zK$<^@V2s69P^wzzkZFC&=*yRa&0QQ{Fmr@^0kH)Y9~c{;5;=B(*xeM}fu-LRSAWe}r%RoQ8=w*G6}AG&wzVhR8HB>%R+BDpVcb<ADU-j3WR!EzSXa(@2G9a}5%thXait3@GI=5h8~lyAHszT7ecq2y<^*UNtTaRF3H)h$l}9KRjCVB5w|)1@JhOKb8FeU7ryHe45;!o{95dJ6u8}X8>-A~GBy~(L3Yp3c(B<(Z_GimW>eurL8dH5D4PXqFh;==R5!^xg6jZ=Il5-c;JR!9T@)=uTLWvR5%~Wm$#NtoiR9FIspR}C6pLNNz5sqc1t_ejVC@wx?-e#x?gd1F*yB9bxCFm@g-xqSjEQ62`b}+U6fq68AQfIqjwLE<moHS(#j8Ljh&aU^@n)jqTX~O#Zz_i`M1co#ITF^J_CNVk(2t9Xm`ghRVMB|}wClkOE8g%#i#mJO*7$g_VCb%NKL?m1+({k}$3O{Nz?=zK3{J-^K`L22@GE(yHj04<1T^vNdP>YFRYjmUP9{Ik&c^riHelN*Ce7@ErZlcYVhC^5q5Zjm!f%q@fQo9ZCwv;4z8Tz%5-jtE~RYJoHj5Y$-Rtn6H`SPb-1{!BV0*-5}zrWoy<K&mj#^tvJKHt!86l1srgPKJ#qHBq`s@MRco}W$s_`YwSb0CmzzXse0gvHx{gI;xzF(Ga_ryPI*Qp_sta8+U`R241Sa*1f@l8K66w0><3I@UgOEy*l!uwr4aFGF-xhu@k&5pAy`?BSC|lP(B{N>An!ijB1z*F8**OA#c4;G+t~DelWs^=_J^C}u&_5IzAe#0nu~a8TESZ*qujx~O8MWc{B%=Unl2>~T5jzlj7}D73Gf>~<MSXa1r4Bx9O46r4?o+JwA^75+SCS)yUfX*kes0`wgw3ue_@B{P!ktd*)!0~I73p#Kt-4M<^^)WDXA4TDZRpj;4%_vUf~DY@-Qv$Q$cWnWdKi*xN4)27|j!W|AEfKllk%xF_CzMnwk9;4c{qN%Pw<E%~*JUJf%=twp9#ACn~<ctK-lbB0lUrW>9pc|p{Z<&_8AiRNFS|3GRreP@=`UDFO`heNNql#BVG;Yx?6oAns38F-^ltx4EwIQ6`MR<#sFykZ*PdT<cnCnDduz7ZrY`?Dv6XHDsxX_&HnRw=^8<FL#PY_TcqsV!5G=pxB-<YLD=E{`hiZHfBO9@UGEGM<NMssOU?w;`VUIB}2d2L$&7I?Mb4+Ma_7DQS2pSxpAG}tuG&*2wjL|X(8a2?r#G5lU?e4{geU<w1KuXm~3_4hzr<r8DBF#!)5gWz|p+eDEHQKfZROJ-KRy8=4<F^4rZw145l+{>6~N9UT2ud_um^y)Ua3bEZ4NgB$|ovpIIG9Wyfyzp$T`@IyZc6<tdpgov5a+ekyZL6<IhjJbvxiB>IrffNlcvgsD6rllU=iiDT@_jUBxe%l>IdfnjZ%RQcyVd8pv$P5y{i3MNDLwJDu$tY?d?sfcZH)<F)>t{BKH|(lgnx1<|2=!}eUkDyWWMkbkkFm#h49%!f$rg7iJIW;!GT@f7POo{Pw{JZ5R{bQeQ$BHH=_&wic0=!8ave!T}Z2aIp%Hpw*|hcGF+0aRd2S|;c`lCovtH1z3U*Oh@p?lgJf@Zi;)x5jP{joid?1@{+nqL49^u<0N8LjV8)eP!SQL1YZyCOV2m~9=-H|+fiHwyqb<*<FK%O!%WQClV3>emr#8Pa>v<1PDwEq(jo+>@X87|l(n|T(ow;bPyNbBYnFA7mI}@klnmFb(Dv9r5I|wS}(tmEk@M(q$^v#zYev|}HRlrQ{x!<`0u5P1$X&k91x~~tPoIx|}6ci9=M*$E2TTI+@?k)NPDgqy92HdX2%o%+;$)betifXcXQFP-tits1>=il|+ki5;t3h_4=7({0=z4||@Q_#?qJU=h0P#lSSZ<%*1@2*vRri2<~*#(j6M-;c4x!tC6Qtm!r`M8K=aqQ`|`IIOP+i3s>871NxAeVo(dtdA*6uoMkACP2a81T$3bm5|Ut)*rIM<8DMpQQ*vrjDduB&o<EyWuypY1Q-1GAXZV4LJZtw>2nlThP*K(`_<uu>6Lm;VfiJ{I15gtuWcD`_492D(4pLbCfk5(O7g*))$LkC9GW&0U(=e-dVcrOk3Zd@Eob5PIv!!z^z5nUuzmQ8n#bzcc~t+wEMABdO3%?GqFZa^&1LH!PA(7DQhiIP0XzJN&*V>=3^Jo4!~NAf~Nk#X~Wr`eN0+}7Qi_z4QzO?ptrmsELs;>&cFtwVN~W$aH1`!UA5Ne+C;<+jBSCtR`=4|zc&@%sU{c?Tp5x~6i^VZ3_04|JKeASXdZuc7LtXjUbd;CxXF5&oZRfa%N`>q>(L#~2TVL>Y8e{2Gw8sNaKkPnkT{Y`P6iljP#_2%RBrGDG5E{~?3PTen&BjjCp9lreUhN43g7i0IttZhi;3xu^{tvN=$AzBV9Y1gs%loNWfNxR1|AlYOxSU?hOpSqMoO{Hjj4Yw?ZbKi%Sgt{6q9g!bg$NBvsIg6VPp;+wVbvtEttk0fL5ccim6T$v&7t{!WwuTjRCX9yE#~sv=h~lWTpP$f(t<--GrR+E$t5)mqn&lCwa;}joUnHieVmqKv`mu`JrZ5ICL!AlY)os=B~pM$69~b_j#oW{1wdtO3z#{jFR>CtwE{85@Ay(O3u#eNNhG8?!+P;eeugFB$`$%HQ3u#iA=S7mG||irvxSHt7eSI6x(Hziknc!f=V;RS<@lYV1oQ*eIq(xpXXQ@Ox{1O?f^M?`+9+U0Ym9RB42`58tD&OLF|sNQAogD&X^g0L6yWu-*ktL_la`70d8;aPAKf6fT6SmXXr(cE16ZRyi+7MXF?(P{9;2Q?<~xnjo|_&iB17bA)w5R7|>wSqSEBb60bzSDJ7|%vwo`afjfwbR3gZ9@<eMwrF~7r1Lkil2T?8K&;Ot0WjMe~miAb%cT3)5M(icwe<XQ~nS`tW2prhB(5(yyt<p~ZkMy5+a_Qif1N4hUFYa;ZU(1b_<mOGk5j$X6>jb*FfV2l~UM(bXT;1xa*}&tGcUZSsHSkPOtI@Rg&4XB;mm+t$wkYeef^R=z!ngVK|7fDOU41HeqL!V}QPggwHt{S5g#2a#hGf&8#j!z|fx<s{opuB$i0EA%P(O_XMYj=92Sh7y3=VlAZR}@xLzNK`;XXY(nS*a=Dh^@U;-ZmMFKn9SHo(>kAw|G!_*r)OzTWU$r}Gy4Dx%}KlkjvNn(zA^=LqrNB6lHl_m%!FC4Fbpep{k;UHHF7V(89aN{I><-T^nP>36hQR?yclE2*m~s3MV3R>vH*m7QF5PtzFUQ+nI`J!;Ud?k&Q<Gy)qfiPNz*Hg0<XoIy6|cAlDuh;uJV<LZ&2%RrY1x9XS@(DXZjxK%5P`7FO_!tY~)Gc*N8VBaYu0q>lcAum6tZs1El_qZ&qa+X>yVB;lzyR2lvIwOxn3A&`$6nz&XoEqmdTjM6(<y5nhn6lf3pRX-<P3da6NBrc`*c_~HU2~)^sJsph{x9wpkt1O1r$NU68rC1_L&Mc4LJY9<A@-AXDF)bp&u+#@SS4mV5?I?MN~GQ~O`fuFxf<#`LJWdTDWOaa$CK=l30v;&U#Q4sm)YSzd?(UnwJ$;eGYp^+3#bZ|Mv)ZOA^Zaeg%E~9;0gVry2Ys^`oHUFatBILbQl^f1)|!Y6gCFQFuAUpXD5oX?DY3TaV^4p!7WS$`xkd9Et~A(5l(GHTzN8qNGAqq(0^X6WX79!S3M5p1hYdT;vtejp^Bu+3xM>8NCKSWK#0WcGAb2yzB>8#Pvr#yw>lW<jN1PAsRV*6McvC3T@S*f6*DKwl|vJ*RJn%yvR)=Kb8{5T@y~=MQ6=eSM`tT}lu;%VTp8E@?!l~N)|I?5-IP?-Ag50h_F-Cjk`A!jLaGi7+Grp_rve=OY=Ffs3dGD({ok+`u=$)7rh4~iOKGae0#-N_Zy9qtEfu@i)-Cnd&NfTz4{RInv1qU9=6IP^Kl{h+qc3cEEKU%MugA&EDOz}{L0}A^3Q+8TLqtJe=!;6Ca)a9DSvIf4w#yd4fF4Zt&1?dXtzHX2QF^Pv`b#tGU>Kyx*$BT87jJxEXYCI-@4D(L1K^pUQ$Yz36H)xvWJ@sl9Sa2WrnyPj`2sZp)T3Ajg9|;8Zx{h;nl+<$F>z$#s#l}hP%GlzHUORiS>piMpt+IgBB&QKNYE*#miBoUxV3WB$jN!)yfs)?Yl^t6(5eG;o;w-p-$cd0yrHVLv&M6Acx9y}S%g80&kKoCto$<!6Po3%x#kN=h|S}(4TifQIezFKoSddTf~M`$T7)iQ>RnkaTOw=NugicSoza@PcS5PtU>Ib~;QF!K0y0SJ*f^pSVN^dUCk#1>+%C%!C-2AhyHrqvF_f4ngx-odV*GR1WBI^dK9Zp6QlP0@n0e@`O9U~f1uG-8R$Y#jTaTjHC5^ODvoYJ3nqr@2hFvspYx)*=LKTRqPecD2v$ilZfD2rF5pz8r%z1p(69g8GLX5eSvsViorl6IgMRwfwnz-b0K$2wF$eM@@N$eO(nN!eknzL61(GDks8Bs#~yNc4_(gAhWf%g<a8zmMLgdfA5nRyj6ZI7^YCfVr%gj0NrpHc;&xloj3;qG(%dP;17)b*XR^<r6<Y10)bE_Iw#J^NcZDXFSy^}0#BsO)*Gw5a9d*pWzPRXS8!W}OFyP>3OyAL%rXzPoXY_t}R&jkMsam%qWL%WP|2Yr<}S^uv3%O96=_$j`3bOF)sNXYzCZgzWX+D0QVJddkA+C#PDzy*RyV+==qCBjI)|szdGzXVOj<rq8CkX_~7J>7|K~E~{%2GBg<K3`BrKRy3NPR?0K-z{D6vI8J7^t?k$$Y-&IdBOcf*7B9ksn{~%D=MV>0VPC&VH*}mf!dn682ZhVSML>1<SVIINZR~Z~H6U8nt(Ag8Kowg}?WkY#=}=z)vZMR=EC0h4K0wKkXB-xf=!o)I=?X`=jD*|rAYGh<@1$+WJuZQJA-lH%7W@%bmr2knoz5enK|Wzvo2YT|9YBgdX_F058yt6{QEPyWxo6aR=a<B;HEk3a7ut+VdBW82j+roA@by<|#GF~~>qC`-$bL~U+PLn;wR&h|HYb`I_=%i2f58?o+2|U;#p+WYXM&Rlpwu>e_Fwx>-~y~~1yR*ei=6B8Z{z_ZNb>77*+SMDn<5kD@aqTMvu@Ve`1@B9T>1b8MR}@T^+rsV#wng+eLV7nU|P@mT>YQ4%O{723=Kt`!8=i0pGL+6No(n!FIo8fVWVn7{TrdY{4I2GLfNeap<Ql=@Ojcu(2Sx4ueS#;`^*276yRdrN$?%1K7OL1JI+Ka^(y>0Amrx*n?paRnKity<9tI%hpKttX&g4o@i~6sg?uw951CQ_90OJskwETw{G}iM5R<oyYM-f>P8j(?aP?>}0fbVjC7AHN6k<wOlCH1Xt`AbQXy4b}i=4nh8m<r#<kL%j<HyLLa3ARjt=&ccaS*VXl-7)_RvjbhYNXtfU0OJdx?b*gqdZrkD8bkXxi0my=nfiI9}Q*#%Cs!XtA4~^Iz~~sVT--L$te?xJ(vHP%A84S1eQ5dO!8N-=XyuU?oUf3Ff`_>EgAGPv4;Itf1re?<Vx_Mo^RMX&-ynuNO)x60um#bOcYc`%n&WyydeMwuux#`S+#*>8=ikHfm;dkfvcO{DDab2Xi`eA1S!G<ffYR<QN`s4iuaLGTI{@os=LHN#@vI_1sE7@@|<Qc$-x>_j+$kC!9sx>4fdNN?w};)H!1xyPp-2lzy|kK{{pL$Czh-q*RJW4VhoMZz;d#=={-v~0eftv(HD-{nZfaC(J;OyAki)7v~{XVZ-Drp_&1U241n8s$tysnjG-uN`$`lyW!lQQ!a}*pgX3sjk+J7KLRTZ(pU3E^&cfh>WAYyMr_OO7PkQ2aq7#-3NbEY#&C0roc`QYk2xK1!O+<_y5)L=OEI{3h>A`QY4);!io-V;x$HzA01_5z-Mtyw`0dN&s&!N_Kuckv%KwZp%v|xi}+^PoyktT&5F$D?=ROj}ZPmw}x7>~v3{Y9N>A62kxy^?{r(6G$<(#J??u9ix7h=Rd>tKq%{VcndX<cxm_gWQV1Z`GxK=)uaDyc2w*7@wCOD}i>ZjW>$A6VwZ^By)a<{JC^~DXqlHN~f?E^9sgW>wYZZpSF4@Zn|&`TC;NxvKX5#?L1OkVZ$0tv3)BL6<(atsiMDKMq!xNx%0`Y#3!@xl97cFY#aK6o^l+$HiQq2*`D?@ai%!-;!kt*L$Q*Ic*^Q|Md10_c&*Gq8Il7rI$1p}j(i{aMNgTPv%6fg)-Apl5xz=})$TcHkXN?w0N_5oVJZOqa!bw@&h?JP$M|TE3@m9OWTCL!A-Drpil>v*33$^yusL5VxU?byu$wa|5&HOQk$G3U_FpvGJFd}(ye<wN<g{sD4qRNvIco>gs3Ik1dW=jnvt;;zauTInbRgc9-oR)q1nDH2w@Qi36-vSWirB4QV&7%tB`@%XayZb|VMTx^v042FxmQU;WmIOFOV&_Ts&B_+j&O;JYGSVGK{#EUbXd{?Fg)=I8xdBdXsK6wF_d0N$iUbc!ql<Jh=yUFUsdpl^Ak2S#@L(JY@ib4PsW9|mNPVKO}jwTL#pWaZ9ZwOEI`GdykFuJXcHgW3fkMdiJ>*c(zLi?_p3%!r()WuJ9K7u3m?(h2=hZ3L)^b4AiZ#ee85^jOp;Vx?$amO4yvJt=62u7^M;NpJwI5|dqotxM8#;fD=H?R;vQuc)Z+cbq3DKJMl%T*eYFCpDgKbvz;%`eloqAf&Z?7OJNp<dF;bU&?QV*?aw&q+y#youN)0S5Lm<>f>7gN!IQ^+74FU@~;r<4krPlj0?>N>^?Jr_8cVGNKJqi8nf`ayzka-Yic9#AI6$*+V;x1Y{5dx=1kby&|IC30ITj<cmT)^b|@wL1k^aDfrD#laYgs`P`%f6o%$))m1dR(1aK|OGQ_DaZV$%Kp2hS&4@KCqmO$_+#9V;a=^&)M=GCpos}hJx!(ou#(d0kmz+v9Pcsr)X4C;KRnrN2`;q4Be6~i|3*JWO0P(<_9_vI^pF;x#;|`h7K?Og|C%`>Fs7}%ZvjsM+j6-AbO`g7-!2t08|pFTWl%FwsqR9FkSBj+!agwf%dKLmd;sweFQe7;WOH?k08A5S%Aa>S!p%ogVnq#m9-|)p1l1W{5*Zte9paZ`$vipH$<qg<jwz(qFF6!N!>0SXE=@go1O)UZRf%2;MMl$+9<cT$R3>8vhndabJg{>gsQ?`!hosnvl%;~`y<Bz+5<HfJj@=+BH~Z#(<+W7#*HBrq_~{zEU`VlEZ9PTCW<&xifHVqXCE_LCd)#AS)==80(qyPgiqDI8DTL(wwUqt3QvP}Kd*uTfDEr=Y(lM7n3B2wIiQ<zIxX=H9>_3`rL_ZUNv(I)+@NmO;7kxXX8EA#o6e&>HS+|yTzLqf0zrgO3v@tyiyYa6?EB(IdWk_Z6~7u)c(&HDX9aDE2Y!aPF-mu_D*0sYB&m<zTw-m9(#Ob*yxZX<Z?Gz<r}3aT{w^meT0LbATtJnFqWj1}Kpj?F--pE<*+?+eedpllC~K#A;U2~5!6TeMM<r!+chK<$oR4f6gp+4VUC!H**SWk8<sVR94Wzb8YqO;!PNicpz#0wDwiHFBPWln-Yq__No3nd){G^oJYSg=*&>GDS%WZDVHP~9LBgJxg!n}0-qTHCdHGiedr@A4bjY&%e&!amL4q#ajv@W>oq*Wth%|xW?VZT2-BZ3NvsaDA`pn>|>*rDV8W|k;VPudj5LUFJK)DZtHG&M^q=&b-}sDL<CWydVAM@4mETKrh9f4#K#j1eCh2UZFrFMSR3Plb~*xkF)!V_-zguoxUgqD`9n6mc%}<2iV|u~*PBfgE5Afgj9H)nZT<gK~&N);72VSKzD2tczINQkH1E^EcS`ZA*MW|2SxxX1(D#_vyZPy&RfIRRI`)t*|JA80Rb?jsdi;Oq42SgMbgQ3b$UcW#lo_hoX8hD+}7L>R4S6UaV!ss}~}kXq6%!D!`=vt|ZdVV4Bi@)FXmsJhl_f+G9~^jooWZ6uX0G8Dc($o?et~`ktX929!IH!=X_#W<eltyrV52Yl!qwpEbS(yc7gw^WFR}V^9kzYuyd^tG`l7Zdu8Mc+jZ`;zJ6H`&C3R(UzAduseO;&Q{B{HIW_#-0yFV0k8w+;QP8xj*xp91c@Kq#VhnSC_-;UanviPOZ_JicPiEcE27;PZLh0H8%V^V!B9@5qC)vPXLbwZi@-j(J);Z3N684-<`{jShqp=+{N}T$LSleI)D|=;&`%kc|G!xwTmO9Dx)Mu*7}iB5y+!Lpb95I#UG}IG$BajGI@J+%#z^F&D9_@U)i*Lu&ahRWgQi)gG8xkl99wT>{D+}*>kyyO-T<ZGBuMEjx}!I0G`Mq)Axbt%Z|e4e6FN;QO#GD@vjsX|pWKyKX@st{hchH*<inyiZE=CxPt|YfJ`&-o9qc@h00_-GFzZvXDoCnw#nHy~SfoG=#(TJU5f^0>D~()VVM)zaFKaBeXb<sW+bk*?xLAyv`;lM&myu*`(T2<xB4#!~qY7?rP4bxQvh==j(ERt2t)zc;<);@ti$tKAF9m+aAwYUQ>^JsXIZp0_$9;B5uggG|qy{N<BOjLXxr*L;iv!pq`RuEkhH-i~uIYg~7arA*(S?O|EE44E2>@u5emOT;Wa^zg!9j8{5OA{w&e8hv$~q9t)6yA-24C>FpPvOdN72)d8A8O8cVe;`I^kEC;jV(moium!`<J}-t94W#I`6_j#dOrU%R1&v-@Ki5?$E}yr*UB6CS;=Ma9iUL^a({AQUyORRU#|6BxNR*RP&8{r%xtV$BRVI6*sQOZKVI<nS$+sgK|X<<tLE{^#N=|*yb9^gMZnzApgQ0oo#q9b+X_73e+O9n<f9kRO6|~1?*KCc-qohwcA#bn+|t8)87+y)PWVdfFz{7975z*w;Pi4?zffvgO7C8#Ecrl=o<b{bLr=P2O+`bju`Z}b`RiW^TDQaFI<3;#fzli15NfUi!Rr|fDBTZFkMj)7(I>{q{ol#ehjz`B@K5khp@klkcv-Xv!FMYebyKmSn;$!{!)g`c+a0^FdmCzdA&uI`@$&ER`mYz54xZ-Vw*AbYXa1TxlrF6P+{w0JyR@9eO~^bIH~eNp@hL510?6{zXp(avf3r5W+DM1LE5+p$iji+ot&OA=5l$!RVOYPxi*4Fp*K&E-Ab9ad8(L#G$OF(#-)z_76gO5AYua3q;i9G5E4LdHo5jIG4_(AO)5<ueRokQU|C&Hp^HbA0L9Edo?zcLtK7v{lLdtR5LZhqT{W@0I7?<)ZATz9z85~{b*ER&g&28e5O9qbr<|&hvA93ym2IWxuvXw|mT*#Boyhc&*|rqU0FawQV;6T*WHl<UIeu(1az$Z8u}ej-c}y8xrKd1?acWJfbD>dp6&%2d=^t|n8e&hizq}fg%Z^su=Q9^r(yl2j>u@!V646I-RFz4Xg#pzKL#2yTn|g1=AnC;N4^P3z$(&8kikq`iY4?Oy(ZPX}1`$;dNQI|rmOdFLf-gfg{}ip8g)PLga?y}Z%G2Z#j^KChhAqT8Uz5Bd80K14Zmxn|G58eEKXZxuZeWwSkg?#nOdbVGYpJk{b`YIhsN}rmhV*<AaKiukj;r3;){XBQF(<j6CE#d}*5#1oHyjtF;1gx2&LcckqsJ{R@`x>{RoB>av~fB#tMczr60Brz24E427Ct+RcQvo~Afm~{&S`$fz3PoeZYyd`lpO#|a!64)+6Wh6K#050qR5wz_Y`e7@EHF`qBzG0CdV^|5F_UyAT0iqFG65yV^LJWByq=NiHjaXjIZFc0m@u9p^%W+05AOK687Q513|%$k)<zY1}E1#);P$Z0Uxifj&E)S9^XB};Dne%um;1-qMR8u;hes)@DEFZqk6RW1hbnSb`~-OjBb0s!KWf>91Q5Hw-H^Pdr8X5eYFM5a~vLvRRWYFueopIS33ZnC}Rq^ME?oUyLN!bPEb9OD>k8GlH%%+%o&fhro~}+k9zvu2Ryb#l|8E*q6}m!olIYi0#EtLQpHj>nKA-_snxDwG{46*ibfA9yYXSm`!v{Afy;BZZmYd#w$|4Ch6*pvSHQqK*O!eNZy`*gHjse)&uM=`+v!rJNGkCFo@}ZxDlkWScfqXtBV+VueC!Gg33pIHtcSq<nmq;rSKqWWp23Ijj#`Nr-}B9wuVBobz*MfK&V-|j;j)Z&PEq;h;1OreO#_I>B2j&ozDR=eNhc%_03rsK1-M@)J)X`afh5R{lB74dnZsePUzKRr!^-`kg$w!nhZAwjl}N~&dvC&0z@bgXfxA{D*3}%4L%v<cCq6K~_iiNJi~Do1Tg#Mu!^hnhWme;;=_|OJXk<)o{^5~3!eF3Pggwv;HjrD?b2E{SvvJKt_T7hP4JHsxJ}elH^-1H0nZcj^AY<`X{B#pmA#Rj=&JyfUh6+yJKs@AWt7x|z^qoWb6>T-clkZhwL3&I@ys~?@#&DZ#<YM#m4C*c)h!sJk5${B88STb(j1$tuFT4s7V(e;v?QE}>s7V_+&9PTb?5$HJW8!r|NVZ#GnxXi<xFaz%iFuH^NbG`BdwJyvc?NOl{){9>D+YR*5wK1$%&LVHeoYP9DBv|@J?d;pE7qXYah+(UVzk5m+FF|46uFe$9YASSzxUy!KgF+sbtUIhV5Y0-^`ERW3jB4-n_Oo^fIP_c0iXl>LB|94iWp?}z*XTWLPvWkb^IZ^pEa@&Ssr}~tsRY#jHo7M3Hqcrnk39=huLC%;yYT?)Mpdp=ovA<eW%ahLTC}~%IrXgkEruC>*zw&F~gQfT>hBRoCt4$l%i!*;ZMSj3nwy4^ba<{S|<KuRLldV_km$lM^EIC)dbR-MXhggMn>r(fNZqzl4bE-WY9i><n9o!-`<sO2}!`I;KAoJJNh&mJ6Vh!sk^2f33KY(vrSHvJL_FnwzmYC_&d1tU|VLi=EIxg!d=#xtzV4mSxp4E!pMwCh1_zT`p?!Wmoa=E1%_qLrq{fvsFV@SVSQuHjzBXvJq*J;(DF8@CP9K&2QC4cr>{;TJt)iftmTG2@=Wu0VCd*Gh>D3_Yo?~+-+P5b{bDF>#Z;rRfK#j_tQfF86=lUyT<9~lcAAny?i)@upwpa^@eVsEL#-cTL#sUDg{GH(Mjt|Z12v7TT6}q=EenUwS%yC9t}!@ak2WUwO*5nb84={vv(j1p=Di)0IpeGsAx2FDQ~SLEcogD!4Y_dFNcI>*ohva*QwoU6--N9{0Ta_oKis2JEmW0*9`(J!8sS2nr=#z;a_0@7xWy(SZ7=thN8}tow_mNvNwU*<aRrDi5cTUF5pFMs;!2JCz>&+z9p74CaI;p4xs*^v$*e~<n^ionj_d)It4@b<H5`-<WrlaK7o!=!pr6CdpPZ_FFDfL!p)^=CqkoJJr%p5~_p8TP0w3d9mQH326rDLw%qH>{(b3z_5BrDBRA!@6*emlEZ6xrNsB?2%qH%jHQS}8e!kD|yy5!UvO`M1d7Dn)`DELKOozA8H7kb=@IZ}d8%R~IX4+4VSq05yfZ^b36ob#*=GpYX8vTgh>Fc1+}L=zJ>#pss-QZPcNEFuIRB(~^ccdJ3%Ry_vj96F@f!UNNI3OjMk-x4bS2T@V8;Znj-X3B?0bYjuaY<hNW!1rDWOeGpg|7xm7rg0K*2?T?TS&oQyZSVIR)ghNJAoV^sbSEQGV88~)uApq&nC+9bi9z`k9N6T~liA;FAOOl3fl$Tdq~`Lr(c&1j!U>(Mife3(W5Z#a=LjoTYuji6q__2>D~aF(u+*|?6dc~x1)t=*f5A7<{v6`M8Pd@QSS4I*xI5*NHR83HaL@l~OiyB;r%aKUZ<|$e>du$?-;Z;6MeMY~IvlQ{0Q67|*JG<Q{Iu&Jo_yaKs^tE99CMe0r<ST`09jdM4ANin)MA3i!%GgeDaGmf#PKL{G11Rap$dapzC&(ye;3UC@}B=Zf!AD04|{Mp2LoxgSz-r?0#KC!{$%jMyWDbCm%C(O76ln$cT}^kO-uRXdrY%KylUl4Hs)XSNUnA#s}WZKlp`;4a>XjYyo`?D?toh_wYrnr{>}Pcj9;()$t(ybKkZL*hjx>Z*U_Z(e+>JB!J6Eaz*_<BNeiz6STom^xX_p!kMjUwp@iN&9@=EkQ)yWS?ip8TLjmKt-^a-0(a3hG(8K@ZIZ$2Ddap0;=M*A|YX{KHdevp=;t@k1roMf{@1UbC`$3PlGMq+&=AluGJz-EdYA}|)A;KQ<#M4B_=Fx<G0Qq1CQrXz$4e5I$A88y7^Yqdj56usc^h!yu*--<Cvk{XkJpcXSGqcQ%r4VAw_`3I1DI$OGFMw3pNc>r)7A5KhXs3JTIP5r>_tQM-uER&$NdmPnrqe<atXX!z8NUo5T)!ZH&V^70x(dpz*itX*u~}`|&ZLCVTo_J-cDF2la)&IoIP>dj!H6vj!IvJgkFpAb1aHb;0hJ|fWbG~Wpdj?hgqd^a)6I9A!sWurSr<&DW9mrtZoZ}I`uJ+k?&n{~S#-B9%E@4D_leWCi;12?u^?JRZ~=C~r2$1?cC5~p6PF><#717jtq2?rw>I1wTay7<yzuWadXtK<uVcNR|L0g&G<jpcw*07VU4-_*j$o#WMh-5jjTZYsHIdqJln9F8kH=TVKEAU}p3uT~vg&LGrVAFR7fs$+X8NDjgjN;6{Bd%RMw;Zoaw%&Ghv$omqe(#p)p#K&X+#csIj6xLsWWTR&n=bc1a2!sq#2w5bCyJpcigl0qK4j#*byb>>Pf(BzB@(4m+s&dU}7CEYz(c=Tp>HF5&vNTYizq-hL8u2h~6flhWw%oXVRfzrfMe`a^aPbzBVIe=gpg-SO~yZ=?iw91K5)iBdx#-l@hPtLR?A7WhZM%jp18ZK~I-r#fWYz9gkTsbYeO7OzyPxr?|Rprm<u9{dx!=omCVB*NCOSmyQSh{}oAqhm?wPJlm{ihHPh!e$7K3Ff%!Vy265?st;~4;@2n6K6Wu8CP0=TCP<EN23iTr1NA8mt4-cwIyP`0%LyE4pqR%MO4>46saWG##0B_(xISb@(~~kLUS<1?i{1hE4-~9e)B@f(F)Yd$UiRM4E{WIANp9FB%Fuy6P;Fu(J8T(#T^ab5YEsIC-gUCmgfSPZ;4ocJnbhl3wkLYUmqo^H5pqLLza(Rl5ntNDg{bU}Pur&*zG|9_9;VE3ldENTJ{wG#TT(*Fx8M3$8`}H?>@%c^?}R@N>?>^J?Bg&5e18iQ2!Up^#}OG*ZnFzh<<18EP$1lx%p*X0JcGR2Y5{b3Y>Ulu!?lWP1AFyT5gdpl#;_XHV7jm8O{PZX?r6V*oQWI^T;$@TNCJ9kXWGsmt=#(t=mKp4eABRJS*x4d1?Wdy`Esa43<vQJo|om2v2DT2RC=AO>(4p>d(nGaW@PA+90oKc#m$1FZB*f9sMjGkr53xr%MCOefH$Fj__TsvB<*tcgV$G}XZNaM1oxB+x~itpEA!6nw#eTiZ>u?#r{?ZJdqqQ7mzyGcAxP1JnnJ5(a4)e6k6*{5<u@uZb^b=IfpsodCU=NuVpS578;Dp8dJlrpseXN`2;3)p2*pQnh8`A}O*tA>PZ!DfM5c!^!ZWgK;@OkX#wzDFp=h6{%1wL&8|-fCIZPDa#10{Do>6jjl{>V*yT1WYTfNfI$=-He(HYOTptxCX(uenScx?)EZp!Gnf+>{6AR;G8m1Szb50k-NccZT1?u8F9&$L>!75$qL>buNK>L(RV+HWG{=A<Cr&5BqR{StFSh)P|l`Z<QdzZjubz{|K59xQ#=yAJG^F<~O>zmA#U=!Yoi<vAWst@zy!N>+roplAg*;AoYTGCwJtye<gnJ#_plL+Y=MbnXcdI`j#}d&{zKf7URDJmmn1t5#$_!ClX5e=`ACo7)sE`R=L%??Ygd2TO2>*@eSaWij*JaxPA6*~mEwU3*3{XcVBm#pS`y1jUml>$UxJu<H(hm|}+yZpDf{_2MERKMzFbP@n355^TFL%{<$sIyjL=K#;t10{F@e*jhJxr<BYKK=+0OWd;3F@LUwc0G`+u-glfYYe8Q}Z)6IQ)7%n+0Gp*covHqVf(IQ8@!$qsRewe$`jYv~*<~7`w+%X}weE}U<lNE}9mG4;zFME`qhPpVoQ%q)$|8%Y98fwy72o5HY?AB<S(vdG8;8}ESFy01Q<2STk=G#}Vh7O4L)2xdMWQK|#gZ?k5Q-P+0h8C=jfFW`-+vFiVR}~q>n2z)3To{cfsPN`Y_{!{A%IzC=j26%2-6+YXy>MG;uh(eDDO5(_T-ogFga2Vk@A$jU?j-~nK^7GwA=jlrVV#&w;f@{I-0%Nvq<cMvY<AlL`%kfL+O*tsYLiiPEhcIRm8b&A0u>X3CE2gYgXt)BDe)Of-rE->$_B(^a~Z5N0+;j-Q^EG5EF(M<5|BEdDaqQkKW`*`Ejh#B}UK$Z^kh~TVdB4dekV|EMTzug!0=_jQ>DE`6=K2JasGr3m<;O**!$`0f1D=O&(g7$<P)%_B107LcI#~TohlXK-tA1kD1g|0Oqw!sF&6Nor3Vf-e8~Cd_mb5`4LXoGR|^5i#=5F6=y`3I~iFVlVSNPBQrM@m!sKxcIf8I98|;}sw6_yGE69K)$I-^1w}C-_!w>PiEPa$`q>e7_mF58>j)}!R}rwvNnTORUh*?LFoas4CU!R=O?Z0>L1lEWtHKNFW?4ZMcG2899E>l_b9iIZo}Ytk0>;1!7#DFPKEIvLrN%_!o~LF9wwcU|522vkAnJb6DG7-gB^%;Hp$ua-yR#~o>oiQ@TzMBVXo_{_P5+>LiH#m|mgr5P_4;8eRkC|3n+jcGJ_SoZ%}TR*gMEkyF(4I}SapbDxR!F3a=G<m$`T(C#pY7W;szOUHBCvnvo6Sm5o;PS+Vm!CFnSRT(sBVbEe^&Voy3f1HN}l8SoqhJ-b&k0oYWK_wkg~}zAidUPPs!hR?>qK^`vQ>8f|d(2u+srfntl-b6O=-M^%HMdZyr0?m*R7X$&2IYYSto(wrn9moPC0?hR|Bpr<)x(bBah0lA!t$bdz8Uk&&fH^)V4&$OKt$J$FVX$U6QiWts{K`-o_>gXAq`2tvz3A!txFJAsYdAnG%pxvvL*_V{6ZEUh(+RTSsSIpGn#T;Rt`x$bM)X;>qQmiD@uY#-c{@^n6bzN9a9QC9s%GKNG19ZNbG>U8cC6c53KA|f5!#+xPikFHzp-~QdDcJF);IS_SXTKDJ;_J5x2Qh=9;HCf9BY;7_&X?+izn-Dv1H9?++Abyvhx7#83iLmcqH$g*@@-Q_CHEKuCY!QfRYj`dei2w8@#ir3(yur29+qvzngF^#fp}pcURQ3oe~4a;%(8^f0r_Y2`pDDw;W<HIsA-P!q;iUfJjT>K^Jm<fz2wl^ECkXU{HGWPg1-*0pJXQuE2|>RZa{VlQ&)2G*JkY?3N2INq_c8ge@f~ps*|W?2#o0vvV&8V6NY9Ab@V>Zjt;1M2~;9?cgoe5J(0O5YiP&Kxc?8iB93$x7rtO9Z@SdPC0P@<nMUutRwFIQwA^qJg9;8Q`<>#W^cytbw+U#m3F(yqDCzKldq9~bDS{3h6JjjbgEgjjM^_JQ(A3xhA5tDnpbsn~+z(90w{P>nyZECu7FZ}#tr513TRMVlo@R{vqBcT%FwP#Hh!dFw-P22f<+(Cn2_P3vLKmal#OnTy956=>7q?nab_oJ&wv#hL1GPR?D9+;w#yOoSaV{a#_YsRfZh9ZYp$q)h_dk)Ois7RhFRpiWwY3Fh|1lwWON@%hw1r(r*BDE-NAArNU;t>K2aP@Wo<9q}!q0{kSWdk&<ZFQLtix9Wu`6$hHK@^|=aP2<jQO^|;Y<oD?1iaE7F2&i;S{~|$FkPavi5kwh60O&vZxb(?=$;%Cr8*g7(rC806H9p6)OZG=%)$|lDVH<na+U7hi4{q6Vz`^6UNE2r?vSNB2Y@FKd-=&lK-vt<x^MJ!dC!moqOWnfn5(FwHpNDe3BHLHW+W6(LmUvaO_%l!?xy5j0EaP>T)Glp1{5E*zy)XJvIYLK%;+_<WF&U)zf|X8J<S}Bl0p^X?l%iFMwwHdnI-|Zf%i;$omtn^Z6Sn^(Tf8{jsz!kx?H77_5C&j9R%0)?RBwJ%f<Fu?bcqE@oB6K_M+xOD*+m-zig|P_QA<3SejH1+MXg%blj+nD2jS0*N$559|+F`20!-ltRB6`cy*7bmQJw)RT{~dHj6A)}sx~ty|QeTjv-D|6V5?Qm8+JK6Klom>rD`-b1&?IS#_v(M-_81{_Ws$r(CMl?qi3n|oI2=7p(nVrcIXPQJi!xY}8bFQ~Fai(-0WKND>GMl*oLH=Pc{S6lx0VebR;rb*O1W3n4?+IJJRRiWhK&AVALK5g%#n<y+YuUID*U}{dUE(6*K`;Znjdhym82B6w*#a4mgk>3OZnhHJII~kfbkP$n@{?>{vH@6ND8COaCy_03^mlRFJ_Laul(JOhBc_WIekQQj%;T1q;FMKu0T-2zQ_5M$o9iT&Ie~wba-J(AVA3yfmc!6O%=FuacDkpz94i}|rreFcE?CtEsTXCv-crJ<6oJH@PmueciX_++7eG(BVCYTAC1Eo*F8enl}%eBfVRvexxxglFLYUpCbti+Fkk_hWCimpOO29&dI`lEVul6G|hVKDi~PL{1Z#N{WxMOb{df>nq}jO#$emuHqB8U1ORTd4<vb!ZSH5)i>x%ouq&LYKNW^Ryji80&Sm19=R^FrS6Y4Y0|4WE`8%IRahVF;hIhzywxUGO<u5bg~nLhs84l&{M&}rC)Jdr-7*K<A^$IPZ7Fd=^tR_K%X10P?zZcifD%Zr4sw)y^xK9qm_q~pXY)Tq|7#HYjcoqvRA=4J`&jDleHQ+HAE^4bn>(-@P(|@T4k^L3D*VNEz64oM}Bw{1Ai`fVi(+r@Fa}gUtDd?dQCS8-lrsB>&0Bq$E8}e14Lqfmzw4et5Y;eaN4=GsV~DLK3fkMAHl*9a`cEn+DK4TLZi2tvlU}JxxHHp3pDe1U8g)YYCv@_u7!COEslm<>SZ1PMU(;>EqM@Y#r~5rZ>c=8C^%NB(H^9ur@1#MAD?X{!rXin=_nx#kYVNg_zjb@uPeF0%eBk;MS;-{`><tH)u^ZBG7W3}pdR=Lj57`s)O4%cNkytThxRSenhZV(lm<<NESK;D@y?b_B?JxYsEgO7f0ooGU#%#q9x6=bBGmjn4m35=*!j$GKPh&~lT%7d*Lv8X$)=v0`}H$=qYB(aVIdH~-9)g9gt6*5zo#RfU+%EU2c;4q7Q36J(JnPkd1!&k6rMkk;l~01+#H{4L@EY{OYxz|_h5jOD3X(^yH!qk-$NI>Cxn^EU3jvN$|b#iuW-3IqR;233c!-c|InO+YVDqbb%M!H=S+yWx}1x%y}C32?KQb;w^lJ4<%?eIjROy0K^H~q1ZBae+Q8lJWbIaSi$H8<%g_*A713C+JZePGJN>AH;JQrkf9rode!ytCDt=EZN1U2K!G?!kPz57_MlI9k0#x#Sl##!K=*o)Sj9{2!O~D(q=*z0@W)CkD2Mt25f<#3ns4bv(n;AOA28Y`hl0Yy4a_lFpFFJh!YZ{RGq}?t1e<`7a17w$|E9oLk;K+`2kVcJlVb!7>du(u5#qoSk5e4YxvNW+CMhfSF$yvZRV#5dWg_lmUDR9*nG+E2E85*J|8dyV&>0~fth}oSM2AJAc&b}O_S{nvI5wpmW)eSsA!l0N)$-yDT!u1<@HmSpRFaXY#&<r3-4oQrvv{Bkz0f{7^y9K>XBZ2^j&m}qdp)N)L5<{~}9}KQw;EMu&u7tX$%s_Gt5zRx{WDB?E)9>VrV)+Aig<{^7$#&fK)0S!cc?u_(84l~Cde7dpMeBq~*6ZX|09(^P78<`oA#KEGt)~Y-)kqk81K|Z+7!PLODt8PYPMxx+?N)iKPq7ia=0yQi3vb}hsORLW^ZbEE!)l&3Wg7o50UmGFp6-$r9-Ev7Wy-<4*UYJb)VTqfJm`8435A!_-1R0Qa@Tc2k^WflUt@1{%1nmB9hS~I8tg22F+QevHl>$b;KqxmYjIiJo4XW7`KGblvTCb`iHcXBK<xMs!B|7AB>=Eyqncgfsg?^@mMdt;^n47~U(S)zES4N7y?ozr(n9IsCF&QG``(e%01Bic4YUa2z*W|g^5ZozL$^CWberlZK{g|52ud(SFX*=^{jV<B$T9C+rb=~O<Mf8tXx{?RYSt>J#GekgUqq<0u#pM-hI=3?QCZYyMLC<uIaoADCM-|}aiMNWEf@`U&3u|Cw68+{8_$_lW#M$+AEi2XFpa8BvjLJLH#8kXtfX+{(@()A;fB%?8*U%`SHN?225qMtKckXB`LZ}+(xb{pX02i^53ze%Rpd>pe~{Z6g0Awl>>=j6=_XUCi=djUk$2*?Lf#P|eMk#TiWau2@w$gn;sTbIKWp@&hjY(}O<+l&$;kNn8SDXrfm!dM5b`T{-E+V#<P`>Y%Xj`76vLp@kWWh~U}EzTPdGT1r{W9<eNF?aqs`E!3*mS<<gw&TCUX460ks6``?yV+sfwZgN<?IJDXhqDzHSjKNKK-r7i8Hi8O`hT(RR{Vsj;R@B>~M@Wpx(mBX7S0y1KNfDT=Lvj1Sgn@F$7A-OrN{^Uz~5dozQqW0Q#Ag-UQ7qyL-gAisCtA`QZslWd8A!+`qDvj=EkI7#jYMGVD>MI$EoS;TMit!Ag*c9eZqlKK%jy0uMs`S^jnuRplu!S{iHDCpf40wftTwzsOY7qwu2yD(mHb9-KF9zdr0>Ftw0G6CiQ-sn4b<OpJq`MU+a!wzw-#+8NlOD;#`k}-Ohj8nYvIzm?43WSt5{wmu5w0F9Ylif(QYOhuL8YytjN-1~fILjS+S7Q;xdpn?se4dAiZw%orv#;uCF+91O*}|D8G@n{gR)b8uXui-zbLdkoS<ey;fc4fHEaCiJY6#t`N9(i8eZY?id!WHhh+vM%X!@yG>oDnZ0((sgM_|`(0@CMaXNED4>e}~ivQ~ANY>8lx_T#P!bVqJ<`&kKjd{_9su1v!2uLN+&UjFgZxEe05LIF#omt#e5*GkT;c*!yclLdsFUmS@%H9<y6UY&wRtr@3rP%XOL&h5JvW9tQr!%i<>*CBm)W?$<4Syq;RbQ`G}+_a=tv~8rm*+_X6xk5ej+tI%OhIQynLpz1r42>tKV5|`w(<@68?kzp~eM+{5W~r*_TwLAo@fN0mhn?%G9Tj{EYQwHgnS3!8&@V>+G%~h(W|xl!0iCwSyT0eFoo?;v(KTL0(<`AsNeaDYGpLTb!v7O;!Q-?mg599_Ux9g#5H9L(;Uo2-Nl^WHO6{OTR|x4EoK;4{h9G{_7PUPCT*3&3x=Xv5cBg=*otE{aaE(Fi$kQ_tI;iXW&y)~&CSs!!p}pk~Yodu!jBTB)2G)E-u=U&@lG!8d#;4xq0FRVeOye9L5LGGm0p!hVaoxZxEhpS2Ne9#L&7moQORi}3a(y?I5Gk7O0-*Bb1=&gHc#&`QjU$x;&-;+4R;CY42;i?Vp~771EPv)So7CWiE?*uv9<O)ge1H)==U|uNrpWXlsBW_<lYB)53dQCJL(QXZF>T+u`_Ub~{9G?)s8StHB*T~Y#Wuhy^0DcubQgh0V1g*EjHpdjJglN02fk|L%>yjl>|7oO_1~E<DKh`>pL;;}`t?~U+>T7BfF+RNyYW3Q)0)RUNqv7YjV0Ar<MgR!8nX*H*rAfAl-2oxZ}X>M^mv!*x$S?58q7)WDXq3st&7}pEZkaxf4g=toXX;M7|WnTRF3%z`G}wo%Fbh2AWsp8I?J=_*H<cKsPj}Z4?sk-opiU{7_B@f*<$$Jn+g#>lF@bHN>|Yl<D3+v0642AAGhB3{5bbJ)sV_`4rLe_j7-aOCW0!TAxk_JybiGQ*7o;wdp^dtf_ESQk@&0E`z4ovN6K#5Os&KCpDgqr7O~{kI))9*wMMiE`)R-fz(Lg5cf$z~i~(XYMtX9bTW<pbFlknX{E!Z~!;vN4?ki*a11srb`%PF#h7Uw(PdN+=Xe4Q$kmtio-M5IP-=>3y%1c(-l!cfjUmB!^w^-UDorr_t=nY~jp?$j6h~d6WCjAI;!xrpM^p;B1ZI}U`K>D<(;U<;ldav~GAfOo6@=spQoGt7fXgHJu61E~`I!*$nkYm_ppYHQXP^`hwocDXPCZ%pIzx3N`Et<O<E{L;8;|6~R3ic8g?|z4OA4)PnNO+p>n#QV`O)HHFhbr8t^S=ew#GUIZ7SP3Vt0Ni?l_RtW)^x!ij}S|-%@r&^g{gXkSxL~~K(-~bP}br4Z)KJS5lHuCIEAqfD{8n}9!~XXc^<HhQ;pEf8@)Qn8l8d`$B^QQ^PCT!jd0u%M_t>{h1Bj4ZLHC~r#w#~K+@2=&mS9(JPWxp2;@RYrqvS<_Xer3zfAq40zEZEOC`{m{Z=Stjp=N7`u<;D$BPMPX$RfR!_{y6xy*UZR7-C>Stpcq*lsw_S1m)*ev8R`sM&0N&T8H-@$nwCd;@jQAz%t>!JO&xY_va7Osfx##b@zVM^d(LLRZaUy9qyy2X{H_wt-r_91)XxRG5RH__%6gwyeWVT~?Go9#)~F*lA{V?P;BbV|<=YQFeC>IkgocGA=NTHo-zz`sl~T@(0)Hejg?ZrC0v0#BnTb|FdKTm-D(0UeF|N%|y5L0Uj1RM?kY-9h;BebMqd6)U$2n4fd-?+m&4udABx)G80js0}I&;Tvu$sKq2Xo%YxS7S1Q@1pgDOI3-993t|;NpyjtFw0cdQ$0#6ocA?y)l$c)6$5B5q;l+hS5L%m@$kBDKKdD(Y&{?kiq?g2vqU7+`P+E(PKZm6~a&yg^TZEWU2s0GQzm7}C!J!m)}7BKOffO-q@A88gr`&kiQu3z;0PaE7!-SfQcOu`Gb^`e_BF8ENW-i<a0@!Npy8D{bLC1TYAcXq+U6BsTvV$J7^o$}#Q?6TU^{%Jd;`5#zXXg1rDyi#VSs?hlktTnkMdJ3doRCJp$8v60geB!D>Ue`>llPI>g9s6vwBFz`NjYCN@Pwrx=hg}$cCwj_Bk%&Tvpc@U}jB`1c(w|BeIz@#R5#EmEK+UoHLd&|flcS(6#TcJh$oD%m6nVbec(0fV6RutS;bS7JFpyU2>u_@&f+fd}w2KzUgsV4{wjD_21VEu6Su#w$nnl*!9afEWA!_i03!>dA42y@j<=`VYB}}otB-|0UlvDIWe5kc;EYHD|tFSYruqis&6V#IhJ}?;T_J7Kfpm}bMaeiWiZ4`uc)y5Y^k>?jWl8wo*VPM4tUmqG@e8Qix@C8^xu_)6UfrtAF4Moy8^T$Gj!@*?sENz^%aBz1l%QMX?MBx%opgWFOGVob(^<;r{;S3B`vT3C;P4<b!z<1jaeNx8+Plc9@e>IHVzBP{$jh_l~J+v)?g=!&PhH{!wEDiS&(Zdy{K5{&k$V5A}unHh)mtz^kvv1TU92+=C$Og+$X(D*q4rB!V)xQXNODMpM@GyWMJ7$>xn8R)(*+#{dQRfL7SIIi8tgzO-5?hEH746r^aAclOsT^fwj0>7^ILWzJjML`uT{+5}GwhKlMTLU@Vv#7+>Wg3AgH3EW*i4D8MZpo5VObnl&WdqVk&Q5j#&R8Pa<jNJ<1h12dYNwPijrYw4BSxbOYzo1q3I5;3nvm$a+l}$6MM;=4d;xK6{X>8<U|8dbW;g7@rf>~pe8hb@Ws^4s<1WzheG*Da`9C>I{V3H!!x?1owdcl#FBE!ek={%&?B*e1=}63vwwi?7fEbkuvAdBYShlEKshxyAcDu(vnNx6t(+WvsE5mP89*=4>1Ahd(9=B7f)Rfj-^EnY-mo->oKKrOV8;r~aib3<jLJ(J*F>55Cg5(BtqJ%VCS?rgqC-zsTY?711FjFK`%sN(6AGJ?1_DYC8{>lo{-Rz2HAg;_|0HFbf;w(2J=EfOIe%*Xz9>fH{F1Eo%R5e^@nyy;2&8s!R!trZN#1;$#iBEy+oCTtKx02L+n8;7RUFNK56dq#g?Kf^UTlNBB++<~`p+*jZrai7Ot=!nKLZ6uX&Fxm>9;*ZhF2EfX0?HfAA!0l=EIaWj4cI(UIb^OG9RkxRX_{fyOI~cnhx_(i8pT=F_J<q;hvRoFqVm%)@#=jxSxJ(_<|!pzd#yo$|dOngKHxe9e7P+_)p$L)ELWOXaYoS9PzOR*3;)XNFGdZxHu>Jdmz``SbaHUORgjF*FVhqV8u0=5A|L<*5(CNbiz4bXab46p()im0x9?5MZjWAK%fUI@_3r7sE`o|_G5d3UOQQcs7K-mXQ3IGY@6uf-M#DKyW0U@U;?o*?Fcx83)7C=Y6jaFy-65bWG;=7818q8HOzf6w%uiJ|D2H1U3Wof{#PhpqBG?iV%}S<%HzZ#O{)}>z+cSYiC9l}bZ!nnsJF{pPjXFG-PGw>vbhy_q$Jf=ojlGW>I+q6YBnEN5Z)EhbYebe1S4~)BvZT-B~Xc0?Ep>*O5l#mU-6LNX$w_ALUi|KCP*803;c6k=aBM|L)0S(7y41y%B4rHv`&T5+=(2g;RVg59l|1M@!n>q+;7P)yV6TcsiD{x)~Gf)4r5DU7Y>62<^s5Br*imx6#hk$k+t|XA1nf|K9xS`g^44|7t&&P3=Ru}LkY#m7vAh(ym;!u<@pJnTPaY-XZcSTZ5_w&q{v>H&z-KlrVOO>v%IwW0ga>xU``DO0?8M(Fw#|5hsmyju$F*7>9yM`d70q}DH-q_tNmV9qx3bJKXZz*plz!C$EI{%Vgkw6Tfa;-{_&q+&A!8XG{{X?B#p}EoUV9dp`OF=zAVxcLsf~TrL<U$IS6jnm-YCzCHnM)ISH{8*evI4>LObw*76l<sgkVO$mvCv)g9y)t%G3}2{TiwMM#%_jva?hIFouF1<0G^1%JC_oELK#dq47D73QSvYFLMk$xHUK`p*95{fTqjjgiryjvTrdQ7o|E5G3U-wSO(7GV|%}c*cU1S<-+@iR%vAG>0~!A>#{!V8lU{w$|n)PD!StI|+5&#Ys@yGkuGV2q-$M1^V9$`ZdfTSP-2%d52;M42m@2(lA_gySpE39Me?|+%uMVPPf;bBdQ(hB)uRy0Jm$|5e^0UHtXgN^YYycVk5yX(e9ZH4hNr+bKo!!Wp?Yj=8FK4{NDt%IVZT-lv-S;vj=nlzG6tgDrLqJ=oAvv(}&uFfmy~0Busbx5hiduKcbMrs^*#n*vea?Al_y*DCql=G0C{iNKI5Dm5V?wjl5UQ8JSjs4MxjQu<{~$Q;>4!?~Wa-K|Am!Pom5~K|N(Z+h~K_;ukG@ZMV6<aSu_eo&EUE!Z;my_l{#sx^&u_k*G!Fog4xh)t7N)8yPOpK@P%b*FjQifDQbl+{gmxmf|sUwq20a?8fwyvLg|EAymT?xBkv6hsN5fJ0~_Xdj}`}H}>S<cu<PvsQ#BL!b07cA(xY54-p}=MpT||VE+)Zw=9F&$+Wgl*NF>5VGFV=(~sHV2Xu|74^T~asoIbtn&QP0xLsqGm+b<n+$M45djCxF5*Z)t7V6Lg9hDs~Ba-d=GSRP~5s8&|v!Sxlg^TMZ>lWM-VB=HSS&@ygETbxXTNz%i7=myj5#1{~U0w9?2e=JZN!hbWx41LXb-9{cv}zh02HfeoI+K8>F)Q8*uUpWTcFAYv@=AHecSu2Ud5XFrme@k>12gOrw=C~J_jh`;T)yVwO{n^ByGs{idiE@hfIj|@!GQ{eFAnGu8`ST4@AS*;NfKR`W!FHd)kAi_jy;=myk+Q-V8Lv9ky`-8oiqXW*_j8Wm-aUch^w*%eZJBv_618#Nvtj$U6JZXphWhPBz8kVCj6O$<et~wqg>HJ`KnaB980O-l97V+X^@>)%M`{K`Evm}b^<)kDk+;;CDplT6w~bj+jlb<<k$9`m2c|YJrM1j@D3eofL5Kn9^c8`97RIMFD9mDP@DW;a=gTqp$j%Ui!>k#twflZ#*ONb6seOFdltMTs+tPZDuz>kzT>h@-w#5u(l&%>;XZ9bupWFwoB!QXJ2<fF1j`C;K&LkX(!6#R9Za%n1P1zsFcY^B_23t(<`r_j;&J4OBu5%DLLnjf;U?*60T~8qn`g+HTss5ncVnyhQ;TxG3iL=bmGOn=N{6204sed^wXYjHT}xLLJk}f>S3nvO3t7in$#>1YgLuan$|xF(geJ*n3BLiFGmY?J?vw<?#<r4dQQIjiLU(905Dfd*ZuK(>5Sa>Pz~Q*ce$Dr)Qa%sYsZY~tw4qsXp8tWah4HO|_pGddCETY0yHm~n1)#|YHnL@Sr*Zu0Qd;EiFshOsC(?65zf%}GE78{-zfojr3#+xKo5DQ}ZjXsiiIG|(^2nQ}ymFeFx3kO;bI0sf4-_qJr#{66nreN1Ix7ua>48f*LiN}w$+1{BjybjVM_r&!3y+f%g`uA|`@`uz+=_At#<Ol>O*Ftl*A#sF_|d~);QgCKCnd7zHuWIU0(>q?4<NcU0l;}yvOjnI>uyW%eIa3DD*Ve`T&V_VaRa#Tn+Y5T8mvo6oUvs{SBLuyMv2y`@zIrw;ItOU=wwNtxY=QK17I->zLL7s)qXx2fr^}8Cjj+OZnp+%s~^BEo{4sI7FbVyQhbO7_U<3p74-R`W&j#y6MyS2s`^RIK0^af`EeC^kuN<9>_R^613sC}IPu5M3PAi46=&H#T0xAH4WG=5QwVOaOJzp}-jn-y#{W8LCR@Ve=mqy}0rGUR%ABO*Z|wfR>8vo1OK>I0(Q$uMw6GeMw*c;k2rkwO(!th*Lv+%tia4VJjpb1iEGrq?5<TxC!VH2BDGGODoiW&6$$>+kCN6m=q3wh0z*Jz9oWvy`Je?_^uBX{JrWhsj=j=LQorra&1U%&-s?uEFw*_l90J{{tL+0X5{7X88GtalzN=%^6_#w~sGi0g_x?t_p$paaNFiVT)iZ0M8s**j2b)rWkq4fL8x1uo9|DAA!j8?(4TNK@5aDW6b{<beKXe`D|BfKgKVPaZKkhsDAk`ZV$bP(lq>!f$|O&-%!F<r)+UetHkjSLdbNk1l@8g7j86Wy6Ak@8yf6c_l*<f~Z)!o0Xt3%C#_O2+NT6;<?r*#?1MpSSWR{p^FM_~j9&!r5}J_8Dp%><sQ2R0PaB&f(j0{gv&=cHFT7v25?Dn01XT@o<`1U2r%$8Hb2M?qidM(`Jkngm7A2y_Ny-MovIF;H)%;ed$wl)0Rdsu4di7N}Ouq7N?Wk78MdvwCG1ukbF|?ye1k_k13ZkYg@09_C0KNgIdxgTwdWV(%BQTi9rkH)iyXNPJ;EbW4%Vl;d(P*jBEEBi|hW_PX11z@VBgm&7==CdNqKuDsk3gn@Q<fCLFG+uThmok&3Mh$VQd(&|9eiYPGP1Kqe5aMsZ(6dmg&Fad4%NCXeM@%fS$PXu*cqaTqQAXVM^d%diYQ3;U8dM9bnpCaasRr3~HLw=(gz0(;vd1}Rc^YEHFyRpFe{D0o)p2Bq;0whMjAeKYpMyyh&ENu1tkUw{CUkIvRs<J^@!3djD?==+qjdneYnr|&%;8rAWCQ*}7te}tF_&dU$w0M0mopU<hskQA}Bz*T!ZnN<r`gri{L=qfce>z$gV9ZGeP+!I~O`GISP=iLJn2)51hm^zi*eY|`~@Dtclx%ZDBajDpw0aw`X+ngG~BoF}=ib&sLdX+_N6ADrlNQHJ&6Y6n*s1K<L>$jld(6fQ528E^UZ%>vvM@v&p<Y#OG++EYvye7|1iIal&X<Mw-uRyTF>X%FsfZH!D^4dm6OZa=5(65@JlYGlRvi~Yo>mz4R1q(=mh8r;yG5}L2kbY)AP;1>k>#GH_1XT7X96vDyPJDoxh>15;AqwtYician0h_5(`QKe&!bG(e(*o&(9L$n+T2=x0okZaCkQk%Uiyd2lE0KZLTkpJ%uZ?bd80Z(eP-{}mgLz7cQy;v5g1>ZJ^N0>NB<w?1cOhJJw)HPM3d|+3{sNx0J-x3Qevn%=D3ml(tG0uDfi-R_S^s_<e~oK0n0#2Sp0n$6eF2&-4Mkk(+L)lHp8$7%DVmBgD2`PnyUB5Fozk;_kD#&45t=AIN0iTf)Nc<lh-~B%Px$o0c6U?&L80W7x|$CGTks@l=Cmq}aur-pvo=4yw!pJOBa18yF9UB?{9^FVeK?v=LbF!)LIBU9@w>ua2}%)1H3LR{r_w_z=WJNcOJYMae;=o}Pxg{sP<IMb6FwVa(%V4BD_kCQ0qR<52weY#v<~U7N*4LD^lG8C5Kd|e3TE#q@KG(ql{9>9;&GLhlh&=%VA)lCSSEKc&>;Q4ni$x+v1};=Y{P0rk<n3DcZTt<S%PzRp}I)_m+HNVdY@nGs?d0<4cgY7LNYfQLKEU9dD<GpCai3SL2K6`3O`$&eLU7*0vlm$Du#u+QY=!PI6YN@YnPfe+ZQ8@VmU*tOsZ(^S%UuDjTcYIXag2yzJwZBLT{e<c&P*|N;ihwC>X3*eYOJ2b@=k$fr?l^7+S`TqhFJkN2UBrKVU5BoUm$ErHxcx2f?DF5aBu_QasX(n*)Y$cVI(B1hk{cl{XY5)6~<SFd<0Lu4$VE-35Sx>-I_Slci5eQ_uy->W5~p@vAPW6ETeRm@}CgSpz&35E|IW<{*)_D|>u5i+VZ|7|`2RDZK#G5c!pL=fivp6>A|i7v_RHxNv3)l~H|ev5<e~RR$t38xgbd>34K!61>ngNf#K+2+ImQGt^%{53$7ozJXLo=(D4UCsGnl1jLJjz!$s-(aKB^sG2hp!LJ(0-k^bIb67WR=EgCoNBiW3a}$B;TyOUX&d69MXzCfVAKv0IKE>8`w8ZV^0cFYi44NA%QhGhBRNK>Q!KKkE#~_(Jz|AY*FF<b&0|?^U2z`c^#5<rU+WW9=yC-KbmE|haP6X$H54aslszp(}a8EzB7kva{{_L9AyJIUI3^+MCAn}Y#pP<=Ghxyk~MiXQNj%`s{_iNj`52vHsEDJ+W0L~5fX;^Jo<hqi_?14~UYknH)&5umo(}Q;aN9chb24*z|Cs5gNoO+8_I0;A**=Q8&6_~w1lZV(4B3x!nL-gUKJ?mia&s0#}1(0L4Tt?)prmL&LI~RG=)uHu9ZCaCT|3O8GGm|rrF|Bw-_jY$VL2TB&Xf%sPWudS{oUK+-?<GT*!yim<w?5zQ*1@}a_E}Z_LxE)fCG8FGhM8&TPu(M(A=X;nba($CXHXLunVF=7d)*}sMCXRCVwW9o!u3p<`xQem+K6mb*iBP5NlqB!0zF2SBuW-9jsxe{kc{g)ljCV-py<Y|gP>{l8ec=Qp{&R!fsA5JYwh9DL&&n`hE~dU3phT`df(~g*>Er6f>|?7Q~EsOqkg)`mX~*^v_ZMDdm8)ZN@ULSNigzPj-VhgsUdi<SGBMA*(<dbaT=W0k2)db3uY_6Z>;9^Xk|%DNMtWM3<nV{HR2^tC<b!fwt)!H^358zh-~7379V^$zRfT?9fXtuIQEN=CcPp8WQiNCm~-}^mGAaz+x~L<xRrgnoUjgi>8oV}2c)(CD-AD&qifcj&}lJXntk9uJ797`TQWZ!Y%KPC<wgDtD6Wt*#5BgBrltBNIbY`){w=AQV{M{=?bHo3wqt8RFKcPxHN<T@S4M&X{5ES{l6VFv9LUiW34L&$D#;L5fku9>Fpxw^6`+b-v_mR<fp}a1h|(I{x?6Jvr0v8{Yr>a0O#t7U9uSA{OpcQ;V<i~UuKv+fLO3OCqH!)lC~8~mT&MV+JRZ6L74Z)8m5!TplW>T8pA?v&JI2Yr#4tsrAb)>nl>Ua!7!cmG>W;z#T(_>`%UkhEoY%hxQ@NZ^K&kXm*{HO;C}s2QuEq&qPy9h+1fphs;b-8rGzx&vDuv-o=@;0_&$G-?x3y%No5-P)XRAmla5d*~t>+Pt?avoyMI&$rwR@Up8szV)T6e95b+{M(-Cj6!hi;c6M_uHL>}iN-4m^|Q2#T*;T3dmZ9m`<Lyf4Qs4tOUfrgW)#t6Ip!)`(ySMWaoer<{q+cy3bc#Jd=hFLR5RtQQHPD2@Sh79_+~`g!yk<iWJy==wel-Shxp#l`!q&re;-EourHU}xH@vjVJUNtdH)Xx-PPvj^AuOS5LVvHarW_#N@dITeS@1^6I~bkgNoa^As^<0M|Kz!5eAmc^!_7cBAx{5@|(6&@KJsf1qY*M#u<5$=XL-aozL=XGK1E0BHSFEwRP(Y9S3j!bA85=NXFw}EmF)&uuq{&Rqn)m-v;+F6RFSk+da&%j|10xvUe=F4e~C08f+y|Bm>ToS*OYo`8%J70P@^p*~W9kaYn*dp#(B<Q>%%S>(|w_m8XQ3|rprNE$3<Zn!~H)32JcAG%{5(0^GW8ETRH0c$5*??blCamW@;ZOoldp(z(rN<wSKi{?Y;i49xIFrAZuAcx{h-`}~*oq2tyIR_}G)A42i3Kr!iv=G%Atpfm`2as<eOZc-^gZ&Qghqok$tcH3DhOxm!Wfo~rK?5pmnFs+`S54}H2LUGaUiS_QE^<X$Hvd&I3h+{c$#=%6E9ojTUu~cj=EoIWlk3MCXu1c2iR>Wsm@XME?2hQmXuVmy|)lm^`rtG5cKFcgNC3~X#onCdSO`Tn4hfFf|2w{)=E56ZeAOt7bBXsuJHzl4WychtHdTM4UF8#xQspMxHpDP05gCGU6STW7oo8tM(reVT+5b+Bdu^B(3!I8F$pRVzu;F$3oXV>J1(RVJzw#O$PF06BiP`(TfWE2rwj>0vfhTty2=^U4KuKDP%8}4uvGxBumMdn;Y!Q{LRyE%X6>GKJ9@(rpdrH{2|Sln<_IPl5&NoI$C3!*2@B*;<1aUu<uXxI=b3HOQfKLYqq$9@m=_VWTCo90-e~az#Qn0FUjeqaPbToI$J8><5+6evA<%BC<H#6tcqVU`LKPvzCZ!xS$%4X6*NG|XzTU4feanLB-3Lop`b7o%j@yn)aHt{go3#9-4qc}b&mrR$P%4h8h8zsCl1#we`g8TFH^wG$XQZy6<$|4wXbi6$z5t@@G4yAKS`BUoH7o-IQ6w%f0q~0d?VG49`3%_*El2%;$pelHYWt9FaBA;Loz%FG54&~GK=e%!nB`iOR+WVV0ocGGe<%}##C`dTX@*Yo^11`k2W^hYXT9;xj?`orfk?+r(K=rvQRyrVTt(`nw~Fn1rmoM~ktqpxr|;**s??z$)kV!$GN260Swzzy7jbK#$*SDvexj1VLxH5kWbjrYKuDR;BZ$9Uqb=8*YF(?pm;HcFDh5aVA=PX9Lj|_XhESqYc3Y4aucNqLDIDAs{i}M)=P##R@WH|`<L^iXl*uvUYJ*|yhzJ{K4~`J-vv{)gvl9q~A}<nysO8@BWH$9yU-OlNpz}R%IW<qmaKp_x6#P@p%c_KegDf1^rxmX$8_l^#VpaZX-;*MMf>c2AFe++R3ctt*6*NS}sV{6HiTavemdf#Ni}LCr6(303m}kIRmbJC%+EfT7tL=gbSxde>3>(aD*@*G?u_^@BuRqF^-gS(SE;zs*nNuVb;Jzne){Mq*kVv3_Ijh;Nn=Hj^cB$(@LIU~|ZS=Ij4Me7P&N5dC#KXCqd1^p7A*V^d0XDz4ub!fpB(Bm_bRq-url6;;!k6WCN5O8*HYtcs20l@K>2wue_TxuWtZY}EB$uR`jtIki*st+Qu*YX@L?MVX^$}|AYuEOwf+SXp>Hhtvp?NF6J<$%uHhiJL`<yr}E5-OG5enVi%|+-YI6Rb>K(txv#FfiK!kFx#9<S^shMF`Jdi%5>>5yP&{2$pKp%>)iAcYHNaK}7j`1zS-<4}ouUBHmasd|KB1xPhPCSiP9OuMS~1%$?+(KFQ`W)~yFioNX>vq0Xp>^kXU0q4=WS$qN(6z-Ir0cY>gcDe-?w0ltCP0S|~KbC#eBuy;SY|h4nhR<XgU^C3#SsZW~*KMp%E$+o4#Ii+-(?nwpPSv6<H?h0SI(;ekD-NSnM^`zL@pt#F`Or;ZbuxL3gaXoYtd=qDVT5-sCG*yY>1V?)O+W=T)Z@!IXsBrjZ-Wz(lCyGpGXVM=%mnQPtKg-eJioCSaX6z3(cWeP8gmM`v9DsTWCQ8f{OO$ga=ME#VDbL=1%;WQQx=+!AD8R=FxAkkt;%dB=}yBrA~mN*YfO+*7fw2PO9{PhCe3z6<g{f`BMxj28zB(MDX$d)>roIq-ln#LgGBJ#sWh7LC2jngt5e2EqBgBXJ?w5=fS>M&RIfFE)(KN2VFE^WMU79+8_-^8vNO{EUQ|rn-MKE|(E~aOXIQsiUL76IRzVQbu2z!H*PdWkfAril-4i&_@$!lKqG#B#*L?$br99CeE(vEm<0Uf?c_WE;XY<$7D8}JHb~tf;{|M;+{lLRS&Tlp|W<HLiA%b!B7&W~?0oDc&AvhZK`|D<G<Q_rtyVXFSz!-IUGDLf*8W?e01{6E*D#aM;F;{+wJdmlv$v(KI7>?TVzlDk{gLXr%Z<wK`DoHb$rnl@`D_9Ut3`yD~pp1>aUgz|{%An__gH;Mzm`MI!j$eHoe>%#g2GcB?N%`eH@uEy?G@u2`O{=sUB<H3pG|`S{9qWXA7PAi?vSQRh<oF6%cXE9d@iL0QIIURA|K1HT5wfL`nvNO2w1|<I=LK)g+JAR|?5;ejiWk&u_Ll|9e?y^My$wn!ah?|!F9?9t{KabzF-XiH)rd=(J&O#49|c`a0MZAoY6!I!e82?1wzp`qMw=A`nw{2wxtcL*^-~7#Tz$!?O5}#Fht9HJnPDc_jpAf?6RMAUDDXpr?Ee-9@bd|C@YIo)9CeQ|infyS0;0tH8XCXbjflbm6T3ru2JE~9GFqu!|MOx?ORA*gn8Ltk3n*X5QJpTD@Vhrc!ljsqtk{%4g&X9-=Ma8~C>*LVhkT#)(lq=azw#4=gUuAZPgmRv(%rr%c9K=FOuz64z)22lY+~KBR2>{h8Zeb~?w>;LHPI=>*b7&nq1Ys5&aFD5&~Y?22v*Y(ceR|-kI`C8Ii#UQ5Lz4vc}LD{h8nfF&rFPx!9alk4D1GrT-e?;25bW-_+(WG*DB0#X!6UF$e*Emh$kP(x3BvlM5mXug>Y3BVWoFCTa(qoH!!al<nih|m&4O#*C-_YPc{9?2JYZAec-L3V9<SieLyxfF<dW{ti}aer&)C64UtM@EB2`P^?(3+j{HvFg<T~aaG3*Hwo^;wtSCMVc8A2;;CrTr5dTOyjDTp7j4rW_3l1`CouN!~t}=`fURbb!V1bRjs(OojV!7lwYGs^~-d^(_@;1;YsLrQ`bTR22W1(8K>pKw+eUBTVbMf$lNwbqSw!=X$xrn2n#i5F4--$@;j1{WHVG=2|>U3UYY<?*&h6JOv#W0({RZz{Aw77sh3crn-zGbg<duM2=h-wHTeT$o69~HS|3sAwAYU-n&UfuGSv)owCsDp<>u9m)$$XCKPl6xsrX^aJ>S@LSy40eShII!)B*p@Hw{)0ZLGTU%JXOG9@WX)wQfVfX8Cdrhsh-kz3x)6@l_XK=!E<@+HC=<+d$a2LK0Jortvf8<`lNugT4;F{))CmX)4*(4CJ8{>nTrQ4)uMkxiAY_3-2B7H_wfO|FWCiT{wQa1NIR64Has=95bv{PGPKu}vC?G~cfC2-?DZz&6glVW0E(X{a|LrF~fc_2Q6-6@|i03#iTwnifTLg&R*JXEa+9|0eNko)Q?QDvoD9{ug2(|;b10)0=;d_5ai#vRm54Wj1j6eP7bL=@Ovvlb!smG#`(!C>u4*rWwp@gv`vxNTtbjFW6>7?+z*z)=P+t(ji`m?W`P`>-mDBJmIOQ!xjUsvda+q7xB`RJRlU37ok-`g*xoZC`94%vrt%J=$3D1B-;A=T%<yMHnI>q|Or_n=`NzM<$r03m-KXaDQx9;7~9*RCIt!~}f~oxb`0=%bO062^be`OTKqW3g)8T1gvGK|ma7BW)vXBMzj2Xl#5k_2Rs?K0+gU5mAybo^aY`t&93<h{?HDKR`O5&vP8*WV&8nkj1CN#1;0oOy+9VXM<v6cNqxC=K}&!t@1Fqs0u<^HA*<2TaxC^WsknRwTAEy_L|fhluRUy`GeC<A~4C@G3cT|AkalMk5B5~QjO-TQ&(N>t|gnQp6Mp&dV1&0efm`OB&*h7WeKget?cNa#4WR#YNLJL>r!o#$2nuHmTD8T_A$judi|JG6Oc#cnM|oyB>vcwYp-}^RK}HoK)ej2?nXa}1)an)>SweCtVUe1A?6VT2oP4M`ET?r6jDK~RY5RQey`e2bdt50Jy_N^%k5-jz>cuKB^}n<b(518-9%!{CESo0)ug(VrnjBd+N~AMXD!9&yQX}HK>Jmr>`GL$H#QjLUZ>{d*Af3N@m00n7Uqo5`{Yq2Kp&EOfFcgcvm8?e;%fVsCUz>e<hnE&ZK9@$XS&8ZRLd%hYFUf8<+mXV7W$9aW{btgk|hY;Hj8ReKeqdWB{5eJSC2=t8r3TGsXj4gGMPDLGEQAn#j=trwG|s%+g^4lmkV#`60H@nt9Y}|dAr`!Nn<9Jh=#FnOfVgitCwqUmN$-CkdO^^fK(wAN+_f1U|FDQJyn!WN))NOo0RC2R>hxKP&8M&IwY#Oq<uaemypY)hPZ?-(dBYsE=fK@*DmO~TC1EyNNet@!D(NwoI-8x0}-{0BP4mCR#qE1qtaB@<$5z$r!w|f)I1_WnqF3oY8_m?ngs}h&ZUnDB5t8y5Kl;J+rdR{qk<{}*$T3(fj}El^?ZDAmO0~=Li1}~))=i>%CNbq1((p}!Z;Gyt`ljJYD>Cpss^8{wsqLRvFpXbns2mWA!_aQv)Rur@d@L}WMl3pp>YC|B;C$QI9N}6`o#TRHDT3!?B7XA^T-nKYS(=_r@BE%C$X{!6UqsV_%#cU+kPKidnI9ySZyr%v1DqMG|8T^BR_@{hq2wnGd81h3C$;84v;6iza{V{ZQA?|Cv+-`9`L+bi^OgyUv+`my#Vg^-3XsbZ}}Y`ZhZd!V>7Wk`TbYYPb2{>JpyYPk+=W0_R|RdpXh2ryP^H;_W;7z``^`v!P!C*`Zj$1?{X=X>(#>dw;bz+ifDr9LS!N85JeG($oAWhzR)`~8!0MMO-8tM=gW7^?6qW=mED>_nvYFuhS}_5Fc}gCbFs#lu?l-(Avg&d7;t3J9Q$}yL(NdZ!h?y2@}YwYii(Me2NL^%;>r0smIMtR2&*PBrv6&OJiR9x_h8R<lDmzqO^YFWijzc5F!wq5TqO{?iKJ~~^P_YJsk?u46ZIO_cOD^~%Ww?X)r%4pvEh!2aYhOvu?Z=nRU1-7StJ`h*>D&OF6v|hN_C^MNUI@gh!C}ssLE)QKRqX>t05`{#uO3|x>8c7LP7^aUewwXPn5}>#H7ipCMenW<V$JqY72!pu9aeaU_hqnV!KL86h`a{12&(iI<*XL)g`5Is!g4$v6~8qP0jFjwJ$G&%TPdeE`!OSRAQv%xAt?o?M!caM_Ez*aNssXHS^&j7ZxyNWMnYQ)Dd(UmKfRg@aV8-$9L`N+v)Z@{K22S@j>bgx(4*=IqE-17RCAaIof)(46Km4={@SGf9S|Yjo4I*|D}m@3obx(B(+mLY-llDYLgv0Wrae~pM3jLI{M~g*)%eJ?x}mf*pRv@VRZ31@5d23I{AHjg!0`3`cvmPY8ap04ROSp=sA0{WS-9uzSAgQZvV?kXZQ4_kV=04S;7D5P8pw!v71s<&=8W)pF-$8H&WR#GK3tZ|2_#LKmU^w7bqHJWH<{B_+pO`jK{Eo($(nWC=rWu5yr))s}CPA`?HF;f03phXS=_oktv3+)=}_aBN;*=OR191wn}HgMTdn385z45Dh!uQn4pm`vEi^#trbM2Rt*aU2p}LFWGWyBAT^>zWY}6NWs!8Pn~@r1r{+t{lHt5Et9dX02h>GqY5{`<7;Q?Yx#()bx$RU^j}hd#iE51A&o7nd&-+0*IpnXppAN!(ujhPQc}H+BKf_Li@|&{Lke}m6OGo&=q4yZ|2tyBF^%Fw)9(C^eRSYH6ak`B}B5z?5EIb%zjL**eB6s9^dxqrG=dm_~?)~)kcOE;`5bl$6M%j>lY}x)CPPzS@HpA!PbWAE2I-SpP;foyGKYH|c%KdQ0Nc+9m9H;c|G<Dv8ljrv1=f{y{j1to69}(vfwxJN#La*6n`_q5!I@rQ(`kX_a%a7%Ugqpo8X!ou{ZV5JewQ!bqp`;^01YtuIRbY_dFcDD@Wtf<?>C7AMngukXhX_pGTLXbM5!+m7BG}Z&Dq%V`I4Lr0A{Zu`djgY2nV|RzIwdNaC;TP+Rrq}ACZ36c09dQgk`IqNRs$`zx-N_covhJy7Hw*aJSx)VAUF?8_xiu9w)(Lcjs+JW7)71qtD;k_!!rE;sPUAM#M5Ck2y~E$97GXd5hy?etN;Tx(gE)aiUN_3#elitWbo0WYnECq7&i6nPG?S$g)m|{(1Az;!21QQ@tj)KVkJdX3>YxC2E`OmKN_}6A!-{oebEt}@wtu3nYF}iu!f;kJa(<7A%QC_Ot>)dK>!Vdj)wn&V@%LMK?8+|h>c(nz=PUU)sQ?G3C#twP9^GdNj@LSb9t^h>F|-L4UUb7&q@-~LvIlFdn{?Q|9nxy_s;CC?W1p{Q;;4tO520m&?`v;<)<$KZFg?*DUGek*|B<-CJroJdYrVGR@@|%5u6`e)|R#SWbEdcF#<$V*PWwQ4v<<I>qwC(uX3tQAku6LE_V0z?8ebHBL1U{8uPIxw22lu00P>Ec0X7q8W4cS5G;H7K#4Y!p`zeX;kY_5+fm67ZHGohf~exLpb3oNBeQ`KY~W-p9L>@r^YMVJ$QKNVrE$qz5+q2Vpu+i3`KVmhg%8b90VY%FnBZbr;AAKaU;rH=G|Seou|6G(dcS7l2LR#2A%X-CIy^i$93G5iX+9sA44(`Juv9b?RM=p-FmGKl7>Y)tLWV|zL*sRDAh^z)9Tg7b_-J$}-DtpL@nk4`cKZw9VJ^%B_#QS~aFCI(KpD%U9UvY~W>dK;3o|jHgSl873KA~PN8^3?$W&Y`9+=Fgf`kg`R_3B`!NP-xqQXOk0~8-OWlIN>LHTrWK-Q&#O9#j%L+P+Gmr4ce;#`&mGxfk+G8-D44~Jz!Wn-xz%FG5s$YFU@E|?FFWn<A%0m5W>U?>kj8`mx?%CR_L1(f%mTPh&V6_v{-61hkOAlL>UU<!(;b(n}KD5Qwpdqgax!>l-V?rWg?HM;};?Xnd4s~Ek3tNYOagy$}Yd{4lAZojzP7{hps-#79fH@=oVUxYUVvb#YzIeMo!)yzVakn2NnN6BDNV|J$EZy(&506FDz?{E2fncqsd-Zb{x`0f58ofYNS`yc;FEEL^Hbw^FR^OU_b`bK=^w7~p`#~61yYZ9;LSK5rQ&~@pQ^6^jz>%_86sb{Ive5dM%ibjh}cI@}!bPhv<5q-Y&vVOKE0}%!s@Se-}+1?L6IR7n_a55NUl)Duz+o}6^P(U_}NMO!b6En)^FSF55@4d+PQxymcjj2(<esU8fwMUXBbghO(7+FI4`0<p_{U&_y&F3yD!|u7guv^uYx~Losjsq<YD}h8vM^S4aP@T}&?V{UE*raBtRjV|+;b<}(DU*4OMa#P$9ann`_qivlI5pmX6j;c;HWF;F5OtGn(8+DmMp~q`6ag=|)v$zQSTr9F0ZbAau*MG|g~BM5Zf^$Za~~gk{q0HW{vXS@D@Wu(-@l$azhPJ;5^+1bre1X-wXPv*h{dd&-nrz7?VhB5-bHVzg4o0-i{7j?QTrnFDK@qKoCE}FP0i>gpVk$~BRPqyVlx1tarY)Ibk&1-!)W;|gK5%5tu1cveqj7n)PBWUoGrm-ZIW7pP%$;SuB6>swfAm2NXa-=<yBk9;Y5#;R(%#+R2HDmdK^#ArLz^gQ`>gVFZ+Gczdknk+D>NI1zmIpqx;F*uH9_=k#>u4-`prYTC*WIA3rH)GeapC#`liH+O~@mO?Nn(A{k`%sqtX@FJq+ZfGK!_WmQ=ZlG`0R*{{1FySD=f9X7Ze&T=ZyRu2_a5MefvZ6H20DYkpG)o7Z-jh971sgJUaT|}MQQR}SiPNzZdu&ukbN)-F(O1Uszq1F~cjXx<Lhi#HlK4c=>E=UwCs_a6oyBGFC(>R>avPf-KWp$yqCQUY#S7T$jgoobFNu{<uoLc+Vq*ht51}QZ+P}I`)kaE|kb?X3QTTJ{ozNtx@r88rZsFlRA@Hr+?3o_wITPw*#RSGCiV3Zq;%v7r-WhMxcHfUfh3hb_GRXug$S(b5Od<{;Tg@+%8BUOg7+oU3qJe#?es*~kxl|(5`l(km%9ETH$ILFaMpSU`46o<oc?Q+s2Rg<q0iTA<D@{MG+o0?VCuq2Hn*~ChJRFKS5iDJ^kHbhj5h0=y*v6BuV60gLR!Eo#)P1O~$SNl*RRux(XDR*@-jv3Xi)P|Vb{3=NsX=+FlafwwV1}R@84-E{NNun5(sEl+J*GcLK*s(RHDpQv=josQTta03BJ6Kyx27`Hi)A?FHKZTL!q~7u)r4Z8h`LpSIm{CUWcKG6)4>qN-*<<%a<Ou&IoHrJZ2J(AEF%hA3&=l|cN&Nfy8csYv1&lDh2QTsT6M<V<DdFRGnXNQ3OGy`QQ{84WHI!*qy<9l=k-3oA%NV6}*>rk`R2D*j2O7ZY^dE&kUCTK$NN~Uq{l@vGj1Qyqz`m!^rN7BCI+xw=QIF9XcWjq1I(}X?Y|i%^ZG#T7C8!kG_%#y&0001!PyiSpCKCz7;b=IVW>J{w2joG>lM4_<^jIk(Paz$|LXa>}L}UO601S`-A3)6t;Wo?@X#ZRCi-A#{QW*qOkBN+TLbpk;<-PnB6Nuzx4P%$ydfwI|y}WS!n{}K4m(1#)TqQGzcD7iZh_=u2PCXpJUW<uYU8J`0VZW^Qg_9Z%L8X9Pa}MhBW&Yqn2d|Tf5{(lI@-?@2A?{weo5E=ueQANxF){L=_<PP{3p<Qp;T{?FZ%`8;wO&;h%(z`3ouXcnF=~%*TRk@{6d1@*8(2i;gxKLc8GT=yjB@_J7XBPOp4DQJ{hH^=I<lK=bSpQZd@zPf7W<bit!UC1Ip9kepsn%%f4v_$4LJyNS}-8P`BopMA3N3d7sGMh;=BvMcFc-WmH5)ifTcm-dk6oeu}6`AlZv(j^uk4~(E&>!ocC^t<IouI72!Mr5rIW)B2Bs+3aLS}T>0okU_DzRH05&8!A>*g-J0Ye>k`=&KyK3~;Gi@35)(AJNBK6NOq}OEPU}Y*D0Rx}nnSgft$ad4LN5m8nvFQW*nve7E|@@cA+5Stf^@7HD@_Jxighaxj-64AWI}(}&&;b|7E;ZhHv%X)B*GvCN$dCrQq8PT1Kqc&-(#?_u+ZER$(|W?i}O`WErL7(;^GNLLux18<F^odx?H|S`4B-1bf8@iYvFs)xxfJ1B&@a<Ld0=Mf#pf~G5T557H_5`BX~{kDhSF`2a0@+murjkiuFSo*W>rYfhu>I<!t?h&}aPUTL$Mj7?i5V0&ssy>Y%%22v@0UH4u0;wU6=t;3z?Pa-(%_3Wz#4GwQjrtuf$7nB2HBUgM_?FOI}LuVSRv3Ae6g*p<;>3^-g*42T78eXV1V(A>Gpl+EU(`c}Z0|JGDOh0?T3(p0#a3!N<wLufBwA(2X(Z(!6o7KGhnm?GV6haZ4kBLcq8#L_m3zttKOR2xJAh=s$oC%_0BZO!#**MDn6EO&f}v3v9!q(O0?d0)C@xZ`(Ni-Z`PjV82m*MIr&3URys030{=hre<ABySrHB-xEua6@*#^Whq5chA?_+pFVV{&n12r@++)Aq1t7d$Y4vO*6aIxmANMIZ98gC-8q!KQ6iV?}`Ij<-~XG19_t|7sQAxi;1XtBeh^KC1dIj6?S&2h0z$b%4G-p-E`a?&yL?D=7s#`7pqf>>PS$4pbct0_a1OcdFLq3JNMpZ?@E(C0B54bZ|z!28@O0(zQrKEQi45g-<EEZwJ7`#X>odw!CYo3>kub%TLg7IJMO2v_aANM*&r7B9@<4mzO(uKL^*X_g58tmdR9W{V7mkHGahY0QxMMKQg(ghpi9*}4NC6_KSBBCRpqEV;s#Jt8wG+QTH|=+S;02PMbedt{xH(%#v1mYH~T|>4N_zJZfFn~U5aMHqyK^+NWu*S3siC;AxM@YxBIH0>9U3pppyv`dBDwvTlZufr8v6K?b$_Q`Vxq=Nw}^}f^pZY<fO_0jk^Hj&yK2KXjKuKVjo%#Qh*9A6h+l|+}Uh#ol$gh*ngCJLnSXK=&2VAA)odAQGUE9l`rb8So00p3bupg^GX!kL&R;dx0tt>MA&$W<!d+p343U}Q8=&$wr*h#Z288I;Zn8bCTYtS|EAL$E`|$aN|St9A)lHUsz8=_yVNrrbV*Gx;op#xJ||w(Q3fr)eoxhQDLKZ!Q={hDV#-!@16o!RIsuZrSd7ULdP1|U2{*;yHBLaX&h3Vy&v?3^5KWrjIxr|G;3hNvo)tauUsBr~0ptd0=0t}D?EhS(qriOAgXO$snxu|Z$q?^BX~L2XX(fp$(ILU<W?mC$=(Sl^*3-e6o(}R$9cb4)8pDj4Xl?J`&qS<e5$Bu8#V9bE51=}WT`g3mPW=N;JBMSyNScB=V2w&@zXB-*a#DTp-Ok5`$?!-R!La&lP6BFSuUc3|d+=ErIxBOm#05lTZ%wvS;Ld050~vkRI&LaFPn!tgX)MTNeq(Ay$JtK+?d><q3Q)*^Q<!a*SOlO=961s$xJ{|U-K7fjM-hj&nYq1IW(kzi!+6DUny34-R@m43boOG0@%;Z<B_jJZQRi#MSedk)am=zj9&agQc}(D84`pz$JsnV@)z^~j^t>a5jAbMVr>j;{3fnxdq%v$QiC9wE24+dENoE>b!<h!FTU=5tDGOOW_%Wo*X^5)`Dcv{rl$5{e)A&_WhNh26wLO{C3ov2_bZrf+XM5<DH~ByN&^|gHHiBY@{&b-o%l6C>S{ouMC+q%=>JShxaxLtthz5#eL~4%702145>LnMY%@+FEsZV-0w*&1OigCj#sh-14U0R#7hJtqw%%!PsecNo&P4-6*wYr!_&j80G>W9YxsdTm{@>&}0Q|6z19KB_%y9w?H?+}kcoL)vEzjT4sF09$b<_3+)JUdk}z8|2PeQrP0!HzjI_(|mGuQ-}P|0oiH>c)yawVr<PC@`uh`K(_{BT7xXo>(4h$AqWvI&L*lBuA#-qz&PNaq#46<6oSB@fYcJ3)d*L+4ix(g6Meox1~#}@&FzMEmG06GvbW4B^v_6q7Rbvs+6W)5guXW=iX(X(%hr|3tz5`5pjyQYxh7&H=Ww{P~OWU6585U{Ev8l(n#}e8U=w6h@A59oG|~8czgu$bo?v=Sou@xo0u=+gN+Dp;Qo^E=dRkEc$~XvCf0UOtm_epORo@o-$pe0h5t?{F=FSOjU75_=T7w3z?C7pv(tN5ZcqgqDlY_0{RPvIeN&g>eW%q}0qRGFt!s9%0u$hl6<&hrkhHM$-R@mExq^wDZ9(Dgnctm23&&?tWrqbk+ruR}h>Z1K=0KuWFg=STYZD(e2;Is=(ocAyX4!iF$2=2vghRqdvrh7|bGzJ)=7sAo#Ok*axCv-FFj~exO|hr`9n&W+J1Oxt=`$o3h#d=YuxEJnJudsyyQPGk&>Y*tx70Ha2-LoFGc0!nxgblt<$8o(wZ?Fjxwo@=!N?Xa5_aJI)2hf@*2xtHV<07S_<0^39yIwZ=I}!UcK{cGC)tdsg~YsOh!W#All1|EVDQMBE~uD42Tp+fP*F96dcSV!gk^@vXfst`qo%%qT&3pzKm(UcKfHMb)MHTprNeekgPe+R7pjwn+4qX}iq52bOl{!{fG%u;_Mh+{!jp{RT-k>s_W+uX-CzS!o6SxFulj!>kG5~N+313hz18N#x^8m)Y=8C#$s+N>6U^KC4c{cJQe-Pgiu?Uppe}<hn}uS|9i7v3q-DLtP8I=xE@zbj$S;FHip8_Q)-e!B&bD0z@+1IP%sIIrMWE<RBS|EO-94$lSJ|3cgIF(;&Z8UyCO4qZT+O9-@-F=?|0zV?gv?XOC~<knPp1%BI8NCy+c-!eGgR2YA6Do-s4Cgs<xzAG>ZrwEZ&iH-zoJnx5}~>)JKPT+t-t-;k-e5i-|!s@FY{4Mq41Ew0pSJ{o6NWn8in_T5=K?*MIzXa$i}=MMWbu8ZnLj9=waL^ygR0bC)QYF+L@_gMYom$qe<P2&MdQUP6Yd!&=D?|pux5iJs%DRTj<1Wmn1XoOjO&JC?*doFBy4C9HxDm9A43nd{|<^P9}ZoIuGuUQnPKGN&s+LFOGycy0KpdAjh9C5E(eDiTBX?fD}>z{3<*%IrVsA?+NXxg=ldB;$O4`%Iv<D@7-9rfe)-mqC_wg+3Lf;2zj`#&Np+VzzTZq6?c=!Oz~P(oBO04e)uLWyt8b>cA|(DQc-zj3|bspJ?=7D@aYAX$@6}n8H{%s%ny9Bp)AiGbe6S9o;B6ezGcS4w2bYI4GGa&0gIt{yQ5q|wdL@Qhm0I4g(D7ChZRWpQ8Q+QX!rs8hpu`$g;LqEu8JmP&u0NTFcgt3ZA#8`62O_`ZtE|SS%W$i0}b|(XPS*?Q4E%(lx7yul)b>Ph2k1f&*6A2`J3t#=Mx3&iQ{(z{%lVC6Dx1Tx4!Gic{33{OJk5iX18s3NC&W!&E75bPECW9ZsAs6PXc5JadocdJw78p7pz*_+TD24`;t0zsPrwUsAX6u9atEc^N#_K_+Y)a14i^1IdnEd^#jJOU$~1qeM?&iPsM%T8jMCRmFUoH6aV@JNyzrm3!^@N(wF@;(c_=kTD0nrF7O{2QLL4H>DM|3TVSL5au8AlHzA^uuZzV-98{TXFm9Ea!r9*BO67}%>uD!%iN}S$w>J6jT%o;1$9MDa<M#|Y&XdVsf@ib0tc3gw`4+~|e6Y^+eMx+nB)d^kfZXIDoGC<Y%tvQyawG7qgX9#06uO`Qc%tXE9f!$#6_oFrTe?(GhO>v@GkN0jC_8!(%NvUX*bx1xQZ2~`XOA4M*@O-Ym9c&zw|((*u-V96q!usqi-q77EQQr<rpF6Rg3&#}*yWCDKI*9CGsST)2fy2T+E>eN??IgQ<qsE#Xk{@ICF6vKJA)xHpI@42{Ryr;M6^j}tp99vj=wbL7NnZ^=$iehky9>@SXDX!93c37^Sw%PmL+D!O?E#+I|4<cw%y8uQ0w0Xa)zx!cUm}+CvCT^#ADG%s&0*gv8S>OvN~JDASeB59&)``JY8c^b4zvCh1YKTBIX%rL>bKAUDL)eTMc*GYIy0gSA_+vSu#cKU-l%Tj{n-TMUjO$a@5Owu=R3|Y#;ytn}DM|6Y+=_UZhmmb)F6<0QPu($yZ8vV;}5;D%+aiz_p^~_*R9IxO2(YEG;*C`6X^$O-~;wzd+&4<0$&$*%2YwM!qOR|JB-+$(TrE4J$0PtXql*`3nq(Te<<UZJ6;>oweOp#WaJcyol)ig=1M+{m%_zP@ON!ws?GChGJ-vfj%&GA{A*^eqeK)6>)epq}<<Z?8E!Kb@fOnW+5v)X%;oPf?=e7dHT&kkWFD4H3+tYz+pEaTc$yBHL4q-UK7dzEC}Hr_UPLm3`f{%pW5uqI-?DF2G^*=bn)O`^IsLH;VbYt&mlXDHOb}%CCsXq(6|?0b>MaZ*?pb%(Y>c1=0a!$Fy41dU+tUo7OdR+#f)uC<=Tw(Q)Bmiv;hMBi;FrJyPE|@KkZL3y6A6!s2xsx_e<Guyzm^@f@ITb0SsVJ$ATnKrl`A_12`b75y~hWW!h%Z!N5b2k^%kMqr%+RI=09`8=3d@Wu%4Jq1x%3J||-=h&AZ*R&53_`|2M7Q1&I74CJ71#%Vb*1GE6@%eVS*wQmhVI#lHMqXGpbRK#-izMNVuwLJSA^o8e9)<3mc(+>p@FZ}kz93$XZnYb_X`eeBbs6-vo$6x|ih&)@4kups=te2w>QN+#xsIv4(vvpZoA|O4okraL)Bcf4EInb9fLBq8u%(HT=B|L<V7(;pq$Fb~XW)~ad4cp9;c_jK~5zqrU>`p*d1wdY^As>=fI^kfR+0-2ej#}J~|MC3hNDwClh2aw-0Y;9u6`~hq>GF>yfd=sXfPTF60rzLcj$E9V9G@Wh!CM)=k8hJPVhdacHlQcRC))(ZN7QaK{F(Hz82?o&_jSjdPC`Wq!s(RC4f80CHiL&QHZ5Q}shl{fRG$0i9z#g}{ZQ073%qYHaUUJiBHj^V;X9I4)B?637bl1X&_Ywv^Lw)O5Z2qOb|PsEEY<wKzb~zAr26;9jsn=08>YP^Pj*{yqEY<!s{4zsRq>{}9>815O>GaB_-+~)g<-N^XXuDqof)weh4^`A(6L5;#2i5Hqz&{wLD@=?2@GnwD7ij!D;vAPoxX!OE}Q)}K0j|y9d4}V^4V;iI1bS94WU<kT!`EDwsX0%uWY5y$IK7(q4A0!NUOoLxe;{jwLy5h(C$x@udWR|z7@|ax~$QAXmYU4>1P66PLm}Hdl#w-Yh{hoib=s4XWOe!2Pid@1OBNHuPBn&-0a&c?i_|d_`zyWjk*<Z>i$Tj&`&xn(q;%AHd^oDwafw{(kKe1@iN$S1xfiWDV7Q}$q+e`r|jrI($Xk$pQHk-8PI&x(azhgb0JYPB*Fjmp_6Og6|niNHd1D{e~ObL3Qx94Sk(<F&a%}5M9x%QJhb`@z?>03+|vA-<rQ_uL4H0Vp4v}#&V4rzC1j8TaX}nA+(TVZ^iLt2L0y-tuPo@93*$@>^$oe;j+u3m{`9AuIzselzM9KJP9UDBV@ThW<6Fl4l~-vKZjg;fi_4Ak8fyIiL$k7Sr@{{_O;{RwfmCx(w_tN+U$}GyZZjHAk}FSd#0(EVK33yPqC&K8MJE)~d&j%k8`ATLv53WJBRr*Mm5BaImak5(0SboDj4qPLEVc29z;s(>&H(uBo4<OXIG6<Za!R?A3KDM~4eTZAwhZyI55gV9qURqTbBx*TldWKB&5;gQ|DT&pEg&BV+$Cws+97GeInZw>(6NUl$`d;WBd_eK8>h|L2`CsIt&m56a3+jC<-kDfFbdULdJn<~KWWxdgV8zoN(la^1rzk)25Q+r#_6_=%Gp+JCKgwFoAFpHGm}B#js@qJ=QA@?)7A_QO@ZKfOQy;HhYO!ti0?B?<CDde-~_Kv;!@207tJBhf%@ln9Was~r4}35VGJrsBV-(pKo=L6*}ifT51t&a<HeeYYe^Bv|B-j5)0@mdw|MsVZXWK7&Slv-_)N&G0Ly&&f@&rf9hIzZc{<h0KACwMM1p9P!liV{Qgl1}ePKwfgDqCY?Q26DPekORG2}$hbJCHeNUPM^y&q^ivlPJyTdvGvP??)>h19HYWZ^N;TY>>@m0YcoVJ%%NeikcLGB~#t=}dO!*RL^JEmt&9FmoN45H5{ouGJycCxic7<z3j-1z|F^WY}AXB;6bty7LdJICGE4e!;G>)=-iClX0$EKLKa1TRTrZ@L8{Jsny2gbg=^S;|KoY`n)(tQ`%xfce+go>Z`ImpYZz#hb0<=<vE9Y9cW}yHMVK!(#TpBs0n~{%?usCZbax##JV_5&cFPSBKo|Y%2(sjb91H0Q(oi}Uy3jB0o{8nS;g#fR8Vl&k{+}J-8XFD5@#P>wpuO9WwVW-t0~&kq<`ycqyQw6LjdJ&<vG!stt$qsQ+G_oZ7`SSR#7Ia!X~Xh#SMsg1v}Xn0gObw^!Z8-6Up6C>4OL5iFDl~HP=*sOe|WUy8E`#p|HyCEdw`a=_{=-Z<`Qu;*LZH+yM*y8lki~SZ~|Vp#)xRwHv{AxC>+mUVtZI8xhHnS%>&6SAPs+EO)Xo>vy5G^Vi?Mo^o;eI`EbeD8^TBsp3JPNDm&_5L8V<nM2rzmTj?|rh|TzaFlJ30+2E=T2ryxr^NaVAcw!|0LO4p9SnmIyG7G8BIcw5+1-7WR!DB?N@YFSS%Ths*8IzMf-qct0ywe;p%I>oZJ;7H4Xp8MW6<^O#-i6OBr-$l{znLfZfm>&3JmE?{K}%M*MLs2u?xGsT2up4u&b_bT8@>e)A^^L*~3!<2o2sHI9r^wmLE1W#{H$z|D%^CDFX4~$*Y%#GskcevHG$v$9kzJ6@+2G@#K_fuvuO<Bk*5<*^V3d4t#=yDgGN}TuY>-@?$QMsdWakh8b~O^Rth%b#%PZ5%|(`h<IzGTyqs2&d`gW5pRZpC0$D7`+ku0RIUl2U+&GfFe0Iv(g9)W^D6K>>Z2jAz{a3jttgTK0C)*a%>jyc?MkM-jSQ&Fp$WpmSVEd|eB@J4ykoh$^NXh}Fd*MK`lSAg900TQ`X>H_<^<Yf28BD}J^c`w{k$5kA}(35w_6cbr=l^*!2|-PP(%hJio+m9a>G3wnjV0AHbxGcErDLoAc^Uk%row5OeDU3jOp;wq#7?qdI7MADf5k076iEm$|GIb!yqJ5F-R@Rt#>R0%1=tB8H<$QGuA}{1FUWRII<+?d)jTbc9f^<#*$t6Nm>uIkYKklxkSinohk-NoPbvx<pH{hmDRAY;w!NUc-9}X{#`Q|8{8O}Z3^&XITsnH*iUiZVKY9<<kQj|@4Lcf#M<h>Hw)z-*}Q<CS>!f`jH`;?u%v6|CsY1FRR65FKz|t1YX1|y72siB^<K6melPR!FbOHX#Gc~oR-={NQK?^TIaheaRs*}CR~awSoaBSuRUo}O8+oU7?y-e!N0YS;_+FJi1&eE&FBd2rnd$3JD^`Noi!krsLc)7mmQ&o<2AWhUg4Rx6nZB6|vr}STK{5+z30Lv^g*3BZV<@F=GRdRk!Y{!7L4{^Kp&-l1vme9$yQVwz`&IiH@+7Fw5O(zgrujmTvwCcGct-{t84nZO`GFHoppdR3A^z}`UKUN*%)5;CG8<dLt=Y-3N|l?OaTvBu&f;XT1>z3wzoE5Cwwy1}VcgxPND;LjGRut!9oeS?fbh#%B20rRG}xFC1i2pnv!$=Gi#%|bk|N@=!+^g+o>&-cDHo!}spw2Y3IAGl9vnk~8sdbPU%12(%Qzp%M&<DovgwE@RBF6@^NxM;kS~!csM#;;)M8y+>||aKd6(_Gc%biQWCbe(jioCg%_$ueK2W7^2nAofxY1v$(rm{j<UkE$xDa$u1R^^3>fg5a6_BwTpe{@B_ll?xIt7jzV?1Y`NqjraD5?9Yxmhs{vKUVEnZP-Rc`4=I%qs|)kf12b;9*)vzz8UjC08b|CyLQhqlV=*Gc4BLOnV}bZ@#Fb+6L)XM1j=eA5JD8d{M3OBz-K*E4sMCmQtj(>sLxixBh~|R@|{g0NJ9g^$6RfP8K?1&?gjc^k`4wN-liU6c|b%og2e&P*kSLZi~I3P2ms8A+Rc3n<PV{I7Ylsr5th#k;}vvzDDr_7_n)MGzhKv7H7IxLu9Gxgc9N3CIpXSvyW;(F=1a8?$f)oUt$V*^k`m<=5s97UlXO{oo^?hTNQmGD=Y~X4CShpKFgoRy~wx(o}LPtTwt4GbjDS1P;0^IBL|V(0CwVo<vI?G51~>x(!EB|@7etZ>Rx%^*|jUB6lV2TbnG_*(%=ApCb}b|z$!m7i`b1G%PlLY5h*4JDc`gUk=twqmx+Ocrz{(@G-*_akz-GS8qp4yF)0ed?%9*(*=-E0O%S-CzU$5AVyZW!6``~*My|#N4<DjPdhr&eGsj1aJE}`a*7iom9Dp%hpqGF<I5<-H$C992<Q-Wb6$)=WDoBp~gt{-nbgCM7RD>*|hc!b90=<En|43Qmnj+NYG9>6pBV^l4rV{AQrFKHt5Wz+2H?YN;%abMKf1s9P#H}zvFmx>IF*>C9;vE3n8>_I99jb|IJ7q;{=OVU~;dYYoiDx*3o35LYQkk*_f+tJn4NRWanO|+c7h=GdBQ;nKHbZVfMWqA!mB3~Nt<4yVcye|aj(S;yMnPG@l@t1g0HRv>Yc5P|kq@Q8g3%HxHzFjuW7j~6Ajd@?e4ZX|CQ8z|;zRO?gPU##J#=~F-m$~yf}Odfm%3DZtk=F=SSqDKmYwpk@MQm|<*)h#!&62yLUvCj&N#sF_;C!OPI;F>zSORbNk}PSkbmKpm+fB&QsKm~W*D-6O}La<gU#F|b0^poCN*qw$cctg!2Zu7bRj>-%ieZ6Y6W#siF0nIU5%A_ZZFlTI5|PVmss%Sz8NwVg+ip6&+#jG-&;6-U`tzlL|p-i55*O_S%&5lTjxCrYHtB22lCs<(sThj`I?BKG^uAeJNpvX7scnCVKswn;_3S9&I+pwNM9FAO3_rdUe4C`gX+P8eOXwrJm)ZWX?6^on~2dKomWgkyh>bUr#-;s3%(D(I;kpQ!Kwt1Ic(WYk557%MKa24V@bqEGksNnOe8`h#eMaL`Cj%lVJw<;D}Guz;e14jDfjaddadjqOaWZ=$x>M<{EXJCPmZ+tNY!!6%7hw%j9102&YgTw%v4Guhbe?F($huhQagT6-lrKVJM<+j2)wQdNPdL^sRKVITfq}6K1sI)Zl>s<pZYt$gBb-NqY}L}#h)mP;_nEN+P=)6ikioo)NEejE+H?W{<ZW$@ylR3FhY<{G!>+rPbMz4gZMCH6usWCW?*OVy^}Xz9GBeylH?k;WnE54i5d31O`skXPk1PKtB227YP-hK31QStZ>c*uRp@*UV9<!2{_=sWj^Z!3Gx?}GMo~EgqYTMg4nKP@+z72Lh*j4NRL}@yJWB^dSRMUcD1`Kb83}Ng*4|;1ArUhFc1M?r-RFI)s+z0UiX2KT*v95fY@ubs5?Vy0AuIe%mjO5sA$oV%ZnX&q)J|zciO`FA`;I!#J8ch8`%w+957G6NjgiFlGtTuY5mI6kAG1ne-XpGU3G^Tt7vU?yH=7}$9Zds0WMKlw1&lfj2!T+?YjCg%TSmwV`V&Nw3E7)1C2d(vm;R1R0pMeftT5^k@6iKspsE?u@mWrPtUdmqa$&<I(h)9#xN~K%Z=m`Hl(fwEuP02Kme>AzckO^zJ_QXLEM2|r_o7Y%IHP1JrN}Mi1&nex$hiADOZmnJI`oQj2q*%VK0zyhiq6*}ALvijX>WG|V(&p<Le3zeV5X7BrDww$&f^A|ihPR7^4psx#J`l?B>g!ERq<aOg$F}|XW6(;<qpz>RFgVt!Ut#wwK8`aT8O$iF?L4B{{|U)Hb=&i;qYNgyK~}EE+($nBZFQMk&+E0jI?rjty&PJOtnJz?%k^2sE}3+0_TwJR{|%lyrI#}61KxV^}CP{fNOwy9%nk!42lYhK#aHd<|^DRTfT_HC`oqt5*<xi*!&Szlli}3f+=z>!C?I-p+~A)ft8>bNVwHt3oHxCFf?{zUWLQu8r_+@keSj|6w31*9iCb5oF#;$MO)AQCi@w(USsh*z2xj--c*Ko8`50KN1FDKiS(h~!eA`rn{6%?#*_d1ta~_tFl(Y+3sFKYS8eu$sH(fWFcU5<Dc|sa>;mZueJv?L`N3N6AKXhQ+(qBQW(mOl%da4EUln7oZko~q=U4plnG%6i*33Rkwr^N;E{C*TnNp`D0r$mHsF)NiGXN2>#j&@}IWl`sNVTjI*NtJwVzv_@Kq7p#%-IfwVlC*r<Fpok_W4`zKRFMa+fLe@!UUk4S(0vxPDTL$%Yo8aTC2~Cx!=0eoMU0Q=z*HbP3Tw-vD^vj3TIwVYk8xXH@W`y1UGvVO;%7`X&)rVO5gq;WO77oq|K3*L2*`1QFy6AtD-nB1UbJlY$U=Ka8F6)fGXLWqG&6Rj5HjPY+J0klFhJo)e87pvv@*<b0nw+kv+V!FNiLY9QdHpGMR-zvZ#>EX^35v$#F0Ni+|MIj!-l_t=Q+tKSDT~jLc+0(`&1=Y)5d*W$LN`!@ZUer%bk6mkB-nX<tIg<OQL(k3ZRH$(+Oen9$Y@oH9%5kAPEdIZVmuP6>vX1@@Aw@at}u@o&{?$&>?0%x999F)yr{7^&-m*%#2yL`SO(qJEWLHCG#OkDv4rFug+=^wetuEXmuvI;7CRDEUA`<QWix+J4k23<?0^>TP1?zMz4HN0>~wb4g<)W|ywc3fcOP+vZ(jO9xN+v-;ZS8ndMPNJB#|z<!<Y?y}{9AkL=g{EujjY#^NM%x6c5R#80AAOYUmWLQs9)?@ng5*H#f7NZKG;yM?}SLO2Jk3D^tT=PvJvr-(Fh@#n%Bd>Z{lTu=pC9_;o6~d0dJZSkJ1ZmrXNT-_vnhuk`fn+6nVd>bgoijs`N)Grjm~ki}CeZW*$fhKC+vmtC(h!4iG$89|R4~vs!#2U1MbK9ZhTekt=)z1Jj*I_bRz*n7&F7;mj`~tmqLJ+nSg+bLl={4;Yij!h82^>*s*6(kK&NLfxR~)7GBOF;C5z;#{hWcv@p)#WYXwhhd_^n4d>~pNf5abhg-f*TSf`Y=<#4Bt-NL-If4xI$3z*aw#+|_FKu&lBx%2`{Gt+e*#o7QyH*2SH){X3P$+Ywg2{?$M`t$;S`N@Wzu0l`{i3%%@kH2ZVxZz*p6VNKKs<KFxbVY&t40-MJ>ASFZ*|*N2qh=weouj*vI;jBAi$jiSs)w`;sd6P4HgSjQ+Z>glHhCJCM>Uzcy3<y)<kK=b$`=R#3LSBgO)E}KDP_heG{HGymo8~##kM^yT3~Loe6@rtfPm@;56tsnml033Egirv-26QG+f#`J&=|S~m@0ud+XmOeONmdxsYF8{UX|*PVNGZf-27sM-pm0Opxx8dlO27a0|P;gj-Y@Ant8K%LzR$`uuepRXi_x1W&t_N8u^wuo0Rct9Alyy*Q^ymMF#xwBF@i@T5j@8Es!TT#7z43gK64dMSR$<HMTf<r`H?3-t>Chr&8NtJhjVKHy$<BYIYPZ!SEl>37p;&a~L#B#$z8Hc?hMKz++p-ssfTt>RA(KLUmR0tEbBQ&YC!<sE$OB$ud_>IPfHQsaa6gC}SmA{74_btN5);6f`ocsa2HLd|MT;D--<W&ZAu*!?V)We2j;kb<5j;_jO=K@Paz*V}=R56m|w$q+Ufr@bb0$P>03sXIJ{s`kNxe^_C1Fr8!NG`2*QG4*IBr1unhVs;0emm)k-m3kRUt-H9g}Lt+aUMA?^o9Ds<DgW4F^9I)OvL%A?Y##*iqFnV$D92?7P-=n>`6FN8+#$H>QbSfm-kAawQZJet-YTmMw5f;pJeEfe@KKVBAqad9XtBwG+hFfo-HuFQ8B;vFRC8KmUVrru5((-{$W`5{#{<VU!LZH$Y6C~o-huFs)t)t2>n1t&wyeLi#D1H?>Z`IK>6f5kbi&}0Vl!VP=GnrH`bPu^629#E7IS&IWjPwzJkYJam7i=S^%_Ba5ETA>4?2!bYOsDQKgoH)rgImu8n3{c<6cUsqi>=0h;{BU^iI#r06NiKVQbGYejm45xpRjuAY)NO+O%@w{XoO5J6ZdlRUtQOwa(HC<t68!Z&6joD5-FKl9m$p{Wo6dMFno^`J<j*iNB`o-zO$ejrFC6)FF@{uV^!79BcYmBrDj4a%-ZHrF{!@xoO&=Q|FZAV`ebtI-j-!bIPzG%fqk`q+8Xfgxe=#lY*JYk9XWYfa$0aE60&@5j(Ea3cyJ_^f}a}d$M_`O5hKiq{x%UL<BHgPBu7Z_GY}~U7mBU*%VElF#Luh~7<K^AzM*Z<ijPX-X!n`<$&bhC3|V*M%(wW21z{QyvzCo$&^qaQo<=r&#^X1pk_H+r0B(AT0<-E=ZW2^q_@9dgc0s{!1|adwDCmnvR!E-iz&;&IISG)cg$N64|6ox{euXJ{85HEv6ocfkQWHd`QK4QzXM?@~<YLS|-#s3&r!WMi50TKaqPO{QfS*zUYt?;=Bv<{HgS-RSi;mWXL}~spvv2sP86rJGEMRhoE{y_%HWNEX6$er){P5T@ML%etnx8O?>%4??qCbLOaB9f%w)i52J1A4m^DHoJ56QH!JrlJZgtdbpxM;=UOwd0@gCx65-&EtVXR@0WOU<PC(<p}?GiT<uc%#Xxuqg+e?S~kH{cz#;Kw`$Myw9qb=?r2&q)=<)tslA}bDqYED#G|2#C-h(c5VZcR>GjUi(Ou`=+PyPeW@T&Cwn)*vQoj(@XQEr8$<?htErZaI0^~yqB9-=BQvr;=-IxgVhp)HG%Id1ocnrN^g%)DR0`iSqI9EoG5_%CNFmY8OL!79wMSZIMuPk_A&_wcT4fi-Sq|V9;sS}9?^yy1jt9NLNUo<(>=HIL`IQ&uzCW~0Xap!QWo;D{fq62;YgNDsuC#FsZSgK;xp0Ee|4yiV14HQkR~#=T6|shyR9v}1_cCu&ZTFULVhrVl8VD93G;bHZV4u$-{|hjEY*wv`t3k1tI0F(pIhV_*MyvUSGSvLrS;S;isQwJK&<<BGX3-19sE37x_KyOzWpxh^45iw?7-gJi;3s6Ow4#@}`m8=Hz%+2EyL`gin>OkLaxP55c4X#sV|-)=rzjt^nSEb2zzZOp$4oFsfZ|gVpvy*imgcle6zw<=RkQnJ$H77PnAB989u+h0NZK`EL$ujkFB*P<$BYbZFcA9*^o#_Ty>}T+fet6YL|#t)&F|Xmm=hzsG`ZzW-<NzIn|8wS1SllPg42ma*sZW!pVk)xS;Ht;$A0%sD!6_scWMxnS%UwP_DH8p1l(fNl!|u|4FQqLGsdD<8_uD*5dV)4_vrM<+&Ehs(jahD;Vs-|o{zybEr(*lD%zxJ9M+Dm%4bDBB6G=2{K^}T@VP?|D-g`W%y#5CyzU|3;(1_Y;A{{&SYw+KCHp~450%?yA#DbkP}Rl$-N30m3Wk3}VghJ+@+^_KlnA|LG6JXAtVwI2{1Z_Vx(tlNZxc0FTRys3?m@OpK3b<q`THljnFA(l=dV_`=J<J4QQ_1CX8UQ0m|6O1spF`JO{Xl|^C>9IL50eJo^*CK`M2cd?5pw7H~yCK=#TCrL!RvDzn&UEPUcxQ;NK3n+I+&#O}|YXmM_-N@f1~mlY(10Lh<`htFFc)(iaV<MP<V9uR~jr`eN-;?dEnRUeNb{^3Vqe({Ruil+%j&zLom4@LANfv^{SbD8h5T)@DaJHaWvIg6$yUK=$+wl9aiHx01*+W*H{^Gv8p_X(9rdrAe(_?<!QRYgf}k2|F!RqCEQLqOYKv2J$qaAs10-P&E^lZw3qXGUmXQf;RHPBKP%m_(yee9Y#cja~l(NILG5T=x)Ovkr_LKT>)ST+)x=Xp;p#m$jhg$CPLU%{HH&z+<bO?t&eTGXS(IBnwMo$5gYh15Y4HYvO6XuoBYLCN*kH+eoce@?aqdaIW|##QM%_#z>QA1yNK%qsri3~NmI=TMVNM~AOBnrbk~#Hoq~vle9eaW!-RSwBkvFT$fZ<hJBE6e?(d0Zhym}}%?(}QDw<sQQ>~afIN;mtja1p7!Mb<H5nI#e2X=pZWn#UP?)n?Mq^S(gaEuhm!#YC2&K`cpbM!BO<V6rrX^<R)Z-Nfk?b-&JuYl?K+lZ*Jh0u6Y7laX@q#9S-3)IXRIf0ZD10Qr6I<C!0qF=8}=6c67XufcLF!H!on@eUPu{Fhqi6YHumL@a<C5rHDrx=iBv*J!CcQgW{lckK*(Sg@0TFqoLJ<A)wS1WOk#8O`@9Z)zG&k7eLt^umASF+z?Rc8y?&__lEt$N`Y&4StIhzwtj7mbHoPnv!{nBY)Tjx9CmFCBWA;2<Uf7IRyu$1w)H)rN;)b=u18i3Hn50D?kyy>5u0CmP?rsd57gDi4`OVM)B;E@L#12{17uJSB*A!F)j~3d*|yfUU~jz!bU&0dS*MH4?|}TbsmtMGuOTp1c^k05kzLE0aSA+*x*~oiR+(igo6UZht+@N5FqC^t`G8zBo+zla5?8LPN}a*miupeSF;=AuqDN?rz|g8sEp6e9(G^`B&ZM2R#hd^d0%(sfEB2iwGj@Q4KdI&p|FX$Z>{lgJt1Q(7KJ;@U(z!35@#^tH$)`?$=PNhI^zQ(mr9DcEd>Rb9c08^Di}~zAt<;ovVwn#1Q<ZVYnWl6Q$Aj=uuFuX7m?T*Fc85*<(qHIYCZgI&gF;;Nu{;@9>6iFw8Jq7(M#J<o86%MfC{^@?uOW8(u;W#)7b&<QOK=@}4}!V0($_RdDODV@De_Xs0tucKfakh)0QuYU#TAxV{+Nwa}3O)1a&p@fCdL6>NB_wSc1&0Pan5*AF)i5nUJIV4tr@y%n+uxO`JLf25RSq@Cq=XtM*+2k@t7XYyfZS}`pQoIQ;=)P>urjZE2G;KGiZ-DD15hNaj^a2J8t{>E|KZ?>R$6q&0e7%&mMjNupEzBm&fFeWTr&cR)QBjk)R2PubvQme~$gXw37=Rd{vGR*p83d=^gfWk*ne{w0C$Cz6vVqyK%ezJxRH7c3vD$`EFbaw-DKiah|qR4Q~f7K9zaJ6_rBF2=eoV|{bqy_9&<THcNh(daha$9{-t`3SL`H>$2KWh?9C|1`Fa{hY#@f;<~nTam41c5Ekl^8~K5n-rs>X~cm3;74zAr_7|BBum4DJ&bUrdh==u~8XiD~V7P86<&PyNIqLSNr{L#_Q=#nR_BYwP*)!&<hT)rK&gK%Sye?l&mIm$f`Il=^0i*pF@^EHcU@^sQ?@z7&$42A3X3hHaaNmC6;AD0t)yU==3Qm$<(siFYeyPRJU*)K!IJ0Q<)anTe$mWY|48Eh)!F6{L37De(7{bPGjJ}F&LqD{LWWE|3SeQ87i)kknfYAq8~&`07<lt14bP>LJR2YE06ujL)@>thlOi;_dxmX&L0QU3)=|b#F;Q@je-%ZMlo|v-Ea19Qht#^&H=9rfrx!9;DN%_9BcW)oJ?I<4F;AF;Am(FnPdsXxQ*8;VnFsXpaL_Y4zP?X=P3LjdRb>gnAo+B2M>Qg_uIzl70<DkpD67*XA4g!Lc}iHZTvGsn-~dNmj~<4<rj!Y_|0~m1Z_gD=T#ry7?CSp;tlu2`MbK9BNI19?Z&}WDm`<F4U{%Ct<2z&YOO_(6<>k@H{(N#V^KPe3_H;_PC(5WNP>~60rwnIKo?Dhl`lp)`VCVun<&tyM%aY;F3jw@dzrV41ewM|I<cRpp~?tU9bv^FKm|H$?>?RpfYm>h!SkvfDb`>Bfc6SAeLgDby81fJ%>KCq&EZ>7Y9-g(tAU9&Wm(DR77vtO?K`9%b`Ue*Z&gNGTY9!7hmwJb#T5gVs+IOhD?~U&mC%mG+0GP%=`oRi8>tRM9iPGr<}(UWJsFSBg9CUpM*sFRfk`huaKHW<WZt%0BYeR}G5w_g5XtX0QM@!my$Humc%T)w;Zb#1<x(>|Ip_8}X|4%X=EAlh1^dB5MqkN!Dt7gl?~t&3LHytZS!dFzJoxa^h|XN>p9?WAJtP(L69XY=W^2uVpPfbhdvh5TM~DJ6X0r26m0(Id6kDuYlk9z{5(o_^fJ#RX@LxgFgSjVb1zO=uQNoxjGFi3qAizk>71Mt%RC!LBl^5DGQA@m^!<t~@b|K9M7sY4j8^55Z6sPd9gG`V55X%(EawT89V@`dli0}u^9O8vS`AkN>W<d2ytXjD@@~wRFLZVvZBJ*~~rTxZu>BcusO9_q9sod~$0Y^+R-i-FgX9`z5^MDd?U^rQbuH=;qHF8$fG9mo<Ohh>0N5hwPV?`8iFLtLGig_&C$s<ga#ZAd@p$BdNCG5-PK!<RTP0>TNToK*ivVhIP4Rw72#c;9vzt}-3v)>+AxmWN#wpQ1tmHun82voitP(VutMXi1^(qu~<xb~&pO*^b(1@G_c1HruiC}$ODp|i2WeW6|@!u_3;XH~;aXh({K*kI35{Z{+Qa_0&!pG;KR*+kBG1XxD+@&v(HLk_Q!Ej5>h`-KaH1nAg6nu--{C`44K?2D5MIM`i+!w^>Vs-p7likW!jQXu*GESrmf)H6a%G8;^S+`4*Zvt*IhYRNV=(nv%9cQw<n+chqiRH0JkghV61Rlw)_1ZVhMP!;Z1Qk0!3#sFU5grqbG{1aw=U}YG$DO(^*`VQ;1Xev(vEw@o}`ioC2{re)xg)NJX|MS}}Y?5_~TG1ug5#wT2#jYUe*Rmm!q329|{v?>S1lhNbz*@6<F`wJ%9nc>D;6N6Vfddkc5M;s2005DQ)u#V)&=53!jf_+HN3X@gAld92k{lUDe_mJtv-kM+=NI{VF<q4)7!#>qIUFy=dy*ECFbpI;AxF0K>8aCAL^MRPmb#3&TBOP`=qXzW^Um!cuR%Nfe1eqW)9}sb8U$eBMancMAwoCfA@5sw*Iv^Wew5uH<3)wZj=MvD;eW-gjtBg}<+@{_jmnR}YZywmkM6y?_#Q?!LggJ7Gx(Ktr}gkfoFi1R!c>+MznHOPA=grC-?6957#S??c3R8g&gI^3FGMKhY4G^8WC=E9A$h`_j@a7#q5dFeYIz*`eYI9)SwwmiZUxPXaqvI#&SWNFY#q(jG9tsyHoOHclG_*Fjd?4lJq}(4LflH*7DQfM<b}&?hA_3ewVhk8_B>_x-i-H6=BlY-mHa4VJkyu;c!e&^sG^Qs+9^$b?%P8o>w=-dM^K(GMQ}<Llnwr6C#ENRgwi<j2!Tf^+T_tv@A;D*f(es!S@=MBsN!wJq<NqWi(*q;hq%audk^~rjRQF=VauveBTreVgC9oiliT)BC67ptJrrM#E`17F3Q+``Nx!|pD8CqHC?e~T1<&FOHOJ4H)V557`!q+}hz8Y2Atqg$MpPNeXRW|XN;*=v84X;VFWuqUt%_{Q1X?OVDl(QHSXc2(HTLP`^nr8YD1oF597CR<X+UJF7+PRy6;lr&bBq841lF|~0*KdK?xkk3-nCMK9G&~n70?SVJVdM4IMQd6&Um#B)r>V($EOL!{fwO`lSvTUJ|)^tI}u&>{n_zYDwL$sPua;=*Z;SjV;`wLqLK^o-W+L6E*Zi(LeOn4k7}L+phyrfM<Ih9vMD3-C@|-66QjP61(O#tILv0;6@Yc03R~r>xYOP`sF{HPSOjIPs1ZD@f3x&g%$h=^gvL=x{N*_1cx7$%bEl%WR@oj_TYt%ApuH^pT^ITg(97`6nHBfndN&aFRs6!p%_@*=Juzgj!xX!qRjb*vU{Pk9HeluLUKYvjmg+K}IUA%~8YB3^fJ#M#Ye>>}?5?)xRgm1QN@{odzO!`v1V7y=F<}N^Q~WDmxgaTGq}kpJq@d7lT<)xT6|6TY7Q&vaBkNp@(Gmm$IUZJ6vE+N=IUbuhb_Xs~R0Hva?DbJ0N(b>&V}f<^e{iT$s=mrl<xMXs)Cq@hF(o`HKD_SiAg-56tTV61ZSl3kU%nC2$H3OB$Qat(@@`8{iKkGs$a=&1u_$%3M$hA+;6mfQlppWma4;2)Rrv7KqnXc?Y34K%#G;=2H_<#iujc5Svq9G;@a~S_&Lh3?6p#Pc<S~cP@>AZUlir6F!@}a!_0Vpr1^?4NA4TQfawDyEK9{yZg_?W~<hsH<9F=MV85n?g6)}_FqKICB<yw|Z8nExVSL85s4Ryw1EgH-tFY1N0bbqqHM<hSB#2)2qhwjR4Z93_#1{VjQ{nj2AUZSD)tT+7o!-4FA6&yUk7JPq5o@M~{q5>)euZSI{YHBj;x|^R_P5PeMnHyX|JWWBu29IF0uWVrf;qphrUsv!w=mU|;m|4Q39CTX&n&XZG*EqN+wCjadISUe`D|RVT5ELT=yiyVbxKdG5ZyPzZOx)Jm%z4`s5>w>DR2Dc+06-DYv3ZYJ@JiYf*ACu0x<bU_D=ka#$)^rMC$aozL%0C&tF2M&ux+LE6L{B)<wFX!ZpU!sPny|HAubWhHg>tVN5xmznLYMdvmFJ@c5m~VD~5(|fCpz|?}OK-S;(GZ5!~tBrCyi=rjD>MtOFCIF67=^_>>EBp)BS$x9-UouUPiBmQ8p4&AK_mOi4;WkVCOJjXj@Dj~VUyB^qgoGf+<e8=N6hLyK@QC6Y9Y1*k$Z^iq1KhY2U@Yl2u1+Km@0+V~q9(Zv;SjYp1{e6IL)%wpeH4F)%$SUK1akj)th<dFTx?SHx4|BF5tkS?MBgB!G2hcw<)WtA4Mhh!)8W+`^*aUxF65TX|)q0=5DPPoSnGpw8Yi)OZ?3q!QTmK`W(559*-4SE~-gP4&gZF?$s^;0KX_B|NVHmgb?CW;iD{fkL~0(`o3WC!Dr@@BPXCp<Thx0TGgHP5YkMRDZEfm$@_oPeEAtB=%LVxjYmkZwgm8UfYJ0*mRHP9fq)FrWHa=i57^#2b8WewP)pZ6ht7ovZ7ZimogAF$n^No$$s9z>-)$taC$#3G6BzQ}A*LisJwPro^F7M$YrcQz*e;gJqk*HCpd)%JFH2)7vjKsRUNUDYS-VRT=pICWtxQ*99+&u<Y%h?2w=@itq>&CHn%=<yB2rVk+a_K`PN#kRPb_VFf0!pOU;5UsFYp9k#6_ixQ%_kkP)+qs*lzFieGa@xTq!6eU>Pph|?MC-6f_Jx-d(_C3Eh;>_v+5}fTKhJSf-lGsI56BkifoTPAAFX4ggl#Jga(DK;$i;iBlxEvbMk=&l<i4Gp6x>g0YfHpzs3MTz7rRYS~%n`M~gNn<vT?Pv2r-$Gw>Dh}h^Ri1e^=A-Z2KSUSkSawb_Y4y1gaC$R=;mRqtc$juSd=EN`D!X00+nE-tUG@FdmP8hIiPsc;4KDNHmiJOmCbgJ5)1wg8E+MgMQKAXO+lD?qObvXhub^6ThtnbOf6u3MH^S*R}2v>#2&f(Pp{$(9kG^WomYTIzW<J%d2DT+-a=gHaN2@zOc>K8RG8kp4Z(rvo&Q*ox1jl=d6~9lHObn4qw}Rwi_r@}7p#uLv!ONpQW6fsJfvagPtJE9(uuUfPpu=og5-9*j%$|NY00{tQ<2x$fB+{F)d#S3ZEJ40pj<pOH&?H~>aDmccpH?rbI%g)1Oh(A%%rUqSY8fR-TrQsR0&e4uHvm&+;U9<sas_j*G79<s!G0t+tT{{;jv9|6-+P{=k74(4oYE(YaP=$&9x9c)E;R7QN^z-a&WuL*NSd#(Eh3YLKv;t@UG7W#Kgg`?6rv!97LK(=VL7nz@|{!am*PDxYbYI04OI-X$^eqsYZ%B>f1pJYpr@?<khtm9dRB@ue0Uq4;A!;K0y;Jn%o6ryTAfbs-28m2WTw>fMTzgOmOU#-DKHoKCD##jOU(fUQ*v;tq02Ukh(^vM?!`DNp1n_)sMZXoIXqixgC+Vk4V0T0!92diE52^ss35vbM$CC9i9IQ4B(w70X@-F^~apIU+F<MR(Qmde@`QlSU<pW_8bh=B49bV;=2Bx(ha^%*^5>D5n*}*X9($-rR#Uyg{|DM`AojHofmHxvJDw#-LNPVkX_qvC|uzcwP?;{qLqRd3S-3c(;)U6#GG~}S_s>jG7yihfTw*4eO?hlitDJu@u1!BI#!gWI=rA&(+T9TrW;#dRS$6j!fCbveOdTaSpv*V=OtRx0vmPm7`*aXJ677(ppw7e8nzgWN92y*ds8ZWI2J*zDPzhOQf-cHXv6t?(j-G+nHh>GWp@|}06ihcOMR&dpHM%I>EyYV7EIfQ&OYzt95XHgIK#2Oj1wgUJCK=@-5tcz_7KAi^Ti<640x{?PFXy31=9+nAk33~&3^$ZXAe9`Cb)0C43bEaJ#i9nd`&M*S3@PFm>%SJ{_+G1J=04(mQwkiV<&bPkH{@i)7bz!bvg{f6gF{+-;rHB`EyI`H8@#NCkGR~m;>)IxHFWs95zEHshkl{)p}Xd)f<|tK|YI<abq)(k;7GDjHdl13xh4!nkF8kX;<e0I8jt51n+(KMlMG>W3kQz?(gF%7A5mAj~VI8*IZY7<q=XkS8q(kwYtYm#1%Z^V!|dEATfj!v6WWb_G*cgwqRoVav+VSf{W+4nK^SUx$oPmX+VD#1wSYE)Qu@1no|`j&;4X~)nYc?Ooig3lBR3Gnu>cW&6SWK*g5el<TGt|>o<|#gh=L6hXvF9>XBFCUs!gz(B+oi&?vg(BTOg3Sdbk_d~waK7`;m;nuSzro{Xa@WpXzN+n$y&lP|6@9h5UWz|Ue?ntoGiF{ioERKMEK>p-e0%72DjhFOo?b6xs}A?USsKLVF6K=xHavp{vbWc=lbr-I3?Al?hF>#gH5?Nsu}lf9)N3^Z{Z$>$aqFHCi2GkI<hkR2;I8fae9aA6=smjLhsm2uB9%w16eQ8#s<qFwlW?N9{~NCOQ$p{EiBcv%I405XXbxCk#VQ;imHb_rz+62y$+Jhkd-t<NelD1maggiFj;l7seWFx`k!dp0b<i|ygf#Yy76vz|n@C}wB#w?&!5F#u9}5y+1qMQ+_$3AA0eRUD0uK@`fjSU~ejh_o0W*`>4tRpDzzVT`@fYC_<*mKgTcVxQr8ap4W`Ha3x_qs^7@rKdtISc~>+VK~x-F#{(?E1{eC47r4W<r2=HF1?3Kt-%{Eormf<JNo@QaJ1skg0O{sa5r-0B1s`F?b>1KQrE*AfE`g3x99XfbgFx52;4&?Pn{@x<4mgRRvfT@431O7BvMNeZdnuHi$nmc3c=D~DylO)xHy)T6D0kq5V`yb&02EUgl`<$St<Up$!+ewGk}D1=RY_y-9odzC0Y9GyH=4+j!jf1$1&l21CP$WQgS}p77n(Xf1qq-g}cEcv?GNnb|qW;wYO>AIXc3tlodck1b{69eO4Pi9S>am#>|P8T1aMk;Q9nJ|Nr*_adQ+d8<!HFo6}ikBya0k!(~DyVSntBtR9-3)G0{j)nmd)rVqVIXy2e7LIX-FfiFypv_#MN>~^`UzEihVeTtgEp-@%G4*ksq!+NxHnu@HpF{-;$X>9n$Mm@#0w*i@8$u+=ZX+2RJ!E#nB342L=YDkzq?s*!oB{K(8&8yRtMUXc4q#&>vpD084-|Q`6yOfKl3W7sHBVhv~0G7Kun;Z?eQ2VswbmciJ(!LVwi|yRd8|~;O0Wiz*bn6W2fO}x`XnejtCj^yfL@8l#8}vWZhow=;;2cnlO3P9j8El^nICu<1DP=#y`90TE8fzzmY^>QB9y0vH($bNRw#%*p7@3rT8|lT4wD!e$qZEAJ>94{XY$KWN1p6KJf+l=TZm7pO%ykh<<Z<a4ej*Sp0&ur6$nc#s)@Nw`s)soWh2tN-c0V*}a#hl(1|KsG93r6ox!JyJOL<y$`AX}fp@VpgBxi3nEZ4cI?E5q3hS1;&Zm9EIhlVfC#GvZFE<t6o-W1o4DQ05^WIs7g-?bVWzt*k)>K}Rk5$kz3>?dJt1rvg3U{mwlg&Q^XE+=jBG{oQTNq9V?+QWeh;ao4|MXX8Hgx0jpP2>#;pl#sR_WN3R-XdWrFg9UZrFik;V=#b&0b!+jAB^eu`6a+{0>;Kvt~(DvKe$4!#<Jh`uvawZ#TmG1!)DYwq->T|_r%uOGctt&8duxzXhalRGRQ?ge%zTV!HWNzNr+_QY@*y`WO=okT1@mgNgD$>et8+{NAjt2GRrrmJ~JEW5af-VjwkZ$jj~?)_A8k<S6T2T)4Vsq*M^v;U7QbnL((-De~T^kKDx|{N--BV&gkMqZn`L-26|gs>kPP~sNAsE!YnVY#zr&GxFOpwN7OItFtMdyM9NN$;-y`g_@7h(4Z|EUQ)|bv4}Qj=?Ob<5)R&VwY8?Di$*CjHAh+eC9{}3b7IzZV$x5#HJP0j0+>0&ZLoPVW4fz`acD5Ep<rlL{(SdJp!Oe%l@aa%~Z}ih4@LQrz+48wN@yWC6#{=>)UWUr<=47en6+mmKyKJn8+J-gA792*JJNJ-cdD=3g%PJN1QF>5iy@elXk3-ObBs`3N%POJ2ix^99<xca>W7(<xxCc>rEcKTIHQZ`Bs9v8AdqaIpa%0g4uqncJ+kL{ao%gO0ezXu`D9AinpJRzRI!ATFm2|tXR*5vB7KT_HATnVkfT+for@<g?02DV#e20NPkEf}xV%)@5B4yjnRk_ldkenZiY9ePjm&*_p1z-ZSxK3-z8W=3yV%<TckE^CC8Y=yZ#ECq;yzmJ(-by)91GIY7qM2d95ns1~+Cu=<HD`|4Gw~e_!%vt~^+0C9h*|H>j)sP%i#i(i&_(6dplA%>YS@DAjaiTku0~N9(5FONWmHI^Ad5g;`2iRSo58iq#1O7JWYrXf2-L00-3#zAjnISI>->}lR}IrF1F|)JAwI?!Wy(p{AMC#Fq$$N|lO|dd4+~+$J9!8Vm>=`y_7*4rIDY`!1wpi6mHQpY$}K8YZnIWxw8$d6_jO99JF{L9F-eAaGwV~t_zl6<a7Aa9c$~2E=8mUI*KyL-sAE0SaHDS7iLRWky|&qS+$LiGVs*x_1FfZ_0A1m5Xj1OCZCGwCA<W0(CD8_L`Mt|TQ4!`#U<7Xn-<aX0W;vt_=E$5{rp533Ca8A3SWJjJ{)Yc1e-dL?>*wZ7OzbuFX@-}WpHu<%eGVLjj$tWy1tZXgO-CSdAPAB>IBu-+UlO9pob~SF(MMw>bG3z)=Rj28%GrJRr_Lw+IAv3wsA|D*{#UR*m+roLi;k^KSot|}xJ6CP(lue^CpM7UlPSVFwh4ONCl2yom#$KTwGApQ#Rs;U1v}5=c+EIojHhB((!fYiS<l5_?z>|mo)uPT<t~s?YaNG+I_${&shxWlAI`^pLQnbPuA@&iT)#xiDZR~vN~K|kM8v2~m2GOXJ)E8mBm>XwcwFI-#{jVpfKZ$O4FqW#?>a?tdf7t?t==v<<Xe<Di3&+2oL9dN`36sof~Xlu8hHsLbQXV^2mC|MY;@7pQ|6+MVF=3F^`1keDi@{~`9p5XN7!^lR*sxgCZ~-{lfW)sd9z>fj!6@7PD63l6gCif6i4wOD_**I`C&6S(=b7j-FdZ1!q#s+MAMyJf}4Hckj9&r$=yREJQnSJixoekG~aruuTBMySHPhn#i)e0Ar|u(^lkuh;Xsn6o$nLkh(x#u<J;t?i+~%_hh38J<u?*0z1t}xBU~@S`UoOyp5muK?>793G%*%Po#7FFr;qcRj&X;fws47LiTYy_VsKKSW(4gG0#JzBb-{6oiJ+zwNUCrn3Ivc>1=4W9847ODiKiYLkt(O(H%po>h^3|X7DFT6<gX{8Q0QRL@<@wd@@G|!4fIgh0i~ik6vJdhW9J|59)?&FKzo$PAXg3kg(1Olx-B@`g7R50K`1Z*`!r9%WS@s!PMX?}ckH2(%e|#TI1V&+5MW7%DN=(#d*>S}VQ`t{fX-<H#<!R-gE9YirRzJhj9V+TxCat3Kl82S`!2i2WdMuN#(^&K?(C784VZD|N7k<gdP#LHV)5bI6GJs1Vm0#qGzAN8JvNh@Z0q?26zo)7Ee26a0y3I_>gv%5mo>^hFa`s5Sw)<B2G%<Xb96N76_jmbV8dw4`L<+0s&|?%&G=3+Rq<UJ98tY@1dk`OO>U%#WwSAQjhZ==1Veip6HV~R38yK(`W5KO;daRO#V=FvU)t=Gkx-5&P+Ell2K5&n+NY;|vQc{jPa~Fdg5WoejQ%=a;WUG%ewHOu!f;2Cx{hFuGhQhxQ3952Q=&Q$31i4%j2G-EMRQzrFVNWkY?@-2zN0MO^@>pFYH&@(W2J$!)P-CxAZq747wKT5l@vOH-=S_<ROznp1Ps|HDv12n_tMp0-8H9t<zrY?=3_zcYUmN&9ah~@ViHi^xIpG)n!+FeYk1r_?;5RyMR0~ocB|pF-(NuujMmTZ^<gXYL^oeXKGZ6gbu>SptrZoz5DJXoCtBbDuva@QUY2C$2?r9%epFz_?&1uzPq3q@^(P-V0j$9VNAfXJNA_QcESK+5?h*YSbxqKld2SduP|DEtc6aAoeQYdGWPs$Nd*!Eil|^*pIJ<sjxv)#kJPm6js4g_79#O~hLUKuAx$}r~>ADE6N^MAJLRPdK&Eu^4alAmi97JGvPGkE;@vBa*<30J6A>5oL9s%p4ISW|&5`KH5Mo=EXZwR0qXqjm&<rQ(gPEhM*)6g`agz!SNyXNas7Y8pJA*i3>xq%HAJ3UFAwGcG2<*UT}uOPO?4GoTc=*+@8Z8#qZc1KGQg{Fmur267ZsCT@s-B!(xY%><v<V!C{P3e#sTyl#HR1ypsLY<pGIuqS5TrXIu%MuXm`xvMpFx}*m`B9Tk4$X!KiW^-R{6Dzum(YAuROi{CiH;c$rjUGR<nH`9(i>XD@sGgfH?HUV1#K<T<c>E>9?jGE6rrqW3fb%<vBoJkK=Tlqz!pSggZoG9$hCyQGtG!Z^Z0{m^2kRuWJrvoY9q<i+;L*@P+|Z?mlC1LbYsLh(c{*A_u$U?Qf4>dSiz}*p71V0oODcUf=y|KB|8SXEnFtsYI*y&nYvv&&^KLB;~qK$C?bNj2C@+)a`mj~>+BWj0z5H9OQNr<SnwYRb(5%6-Hh-Q^GcP$a$fdbApvP-Xo_d7whU@kn9EouTl+p1f}E#W2YAvXM-$Lwh1FuZa9gcWx$|g3z~Ib#tZcDkCo5%m2t5;TE-H5E-I_XsJ>_#6HqfRhH(fyILox+oSv>hdt^162cPo9UEgll#aY8LpH00KzVbc5~b`)Y=+Re~lCi|Qv(?E%35G&s~XHSybokKYp%S3zW-ar+qQZ|FuV}=v^AdNcCMzRX};y1{RZqxc?C|s|qQ)%UZ<}h}O;v7tVJQP_tRu^H_B=?M2T)o`-w!Hm|tg)eTy0%VXpqF!;!sAMgtjEhChXscTmN`hPskZ(Q!cyK|@GMXX3uwnIhh2*^;8$npRh-fVlFHRUu(uIv^=LqZNcIhDPh%a1Bxi1{VCSPEC|C)rSvBir-R#Vmpsva9RtCmks)gIrtg=ZC=4P0uc$@HOd}qsv;spU5VdZ;;l~QCtSS51*z>LN;-OxUVG5x1IEuEI4;e(myv2km?f2}QXMcy?W&<7PEgQ%AxzkKXhdf-!@t8FK(WrXhVNs9o6%!()AtY{H?N(|c@^1e#iZN1D4ftue1y3)&SLu<^#z8j2Tfr@4L5<uK$MeIoQ*-;C$Y~rp)Sw^uL#OQ<9T}6nT0qQmmcFQ+s2}JVhjjsU)2p`e2{pjR?tAd7JfzG(%s&g<VqYPY4tTFPXLyPXE(sfm$tDC|MxY~UDFzFo1o<Hx50BS1;uzYG)Im%N@s1QnCYNrcDL|c5FzpgtH)s7<CZcCwaPJJ&v=zx#_j@~lZ7@Ku4!?8x=!%RVUAbGtkYA3p*a!P2T?6HBt1vw<V(UWclyNng=mxVe_l!HY#C}fm86rX~o@=^<YiOE#EpASM_aezD_0Y))Wl<I?@YKl03uMAmU`5_;y&^iPPtpsVsS01!ULYj>rQDILBs)y2Ho|84ki0y353gq?3JuS5hzOe-MY01k-3&|p|PbGivMb#-@6j9(iPDL(CQIP0{A|(`&xKQUB=jbjnEho6$zrPf~BxXi3ZkD$9EDskVi`O*q0^&}^bCrw>(93Cec95kReo%#zHg6#fW>rH9I9O&+*y-;93-~8xAh<Ki*ZnY5da5<^jQvOjS3Hyu-AyL6s{ck3y!yAWS-E@V7CD@SKo;Ftz~t^QwjuZWgXce+*f5QDn?z<H-3j_s43PPQ=-)+t*00+<$ioFH#4g}UB05G2;xoA@s}-QHEm}R(_#mQ3^=NgB$)^@S0RT&25nHmg-Sb5l9p-Rdu=LjdD~uSVK!bg9{-}gq1ZNoLXUr$;60FbjqufWR5d5{ML^>K=jteCIxNtfXmT7ZFI7WDeJXuZvJH4P*^49T-b<cJ`DL)*1<_NzuM1a20sDM8e;^8&39bNvLPr4c(A(KKQrHMWDb<mw-i(4h<)8~rOFj6cDMs!Sw1RxONe=GcGC4qNgls5z9GJ~QCMh{_uz|up0GDIVWD{^i9qoN;_ALg@9nE(zus(ozOXaFzT^;Z<$lc^l+Dp~02>MQj38m0Yf*-S-z6#xM@<P=8i7|r!fUEivip+z-4sA)3=2t`Wg&!`NxQTMLcure}4Nr_oLt^tD06fAxmtD1b|3Pm6ovmIIv2oE4xM4lnF%YdkL9AQETp3L8t0-Hk1N~v!cmB#U?n5Ko0Bcf5%PY5?)j@;Mhcsw_e9;wo^I<BpalgbMj|85YANS;+~Y=d;H+Bn8B4b0$~%YjyHM;c$l5_e<^^tEIhtQW5YJdbcMJKz7;>{8;|59^%|P02-$sQd2DDC<)sfh!)!`!(2_p67qnmq!xJCEs9icLDDVKy>?$$9@9&K3!B0V?o7ca`>N24@^V}Ag5k#+FR`NPhIr96#|58Ydkx=8Z}Sz%~cfKy(EBNf_ZgYGeZhbIt%wL$nK$qS^*xl{iv%Yg1+|Fe7u~D$5-j?Y4CwA!x(<%vL9C)-V2w(7A@git38#o%ugaVA}`F6Nlw!ijk>_IP||p!@)SE0ifmiBo<;{L^?y!M8K;Pe?bFEzRYnLD|E)fy`^I?@VJ@K@c($`brMZYO^Nt65q>BTbhD$-v0YTzdVhbk}=?rmO59UA{x2gCd6d}`>H#kz-V8h_f=U(p0?t0lVFH0}qS=*bJkI+)&<&&F)NzK+$VkK4;xr)&nc7rwh!>AshoprhzE~m_BmLNMAzdj6`yDHrOc0bFssq(w!|7==Uv(ekf0bsZbbG4}#b78fp@A{yB%!6>E0%P}vA1VN1Q|C7@zti2G3J@ZNvyw@nSZ#Pz{%qkcf9kTPxdP?~w+7XVtvQL(Hyn+hy2|8_i#+vv{#NQE1|)i!1B7cf05e_|2M*ACtvPi3qjNaYB#0lc*$HwO@h-6=o4-&O;tL%VHQ{XJOgJ;AC~b+TfTpp0MJ4;_ZQtW8hL(Pt7FvRN_C>ERV7c~+VHjJrx+}KinV7zy9(!mtYKj=;1a4yZB&)CYG}pQ?BZ-MAGmuFGkH}0~E9MRknVko8H?w8{W3nMW#x|;@CCI?nH8PXY^C!roH7F<1K=sf&K4M_UtORMqBmHLW3f-%^&;SrMP|w7LfU00MI7h^{HImfM`DO#ILPDmC6=42`#T_<2Fkj-S@pT~ggZE7_RuKZ3y-f1)aGrzgwwbu{uY7SV2obk=acG^yNDGw(Umil_o9{s<waqyaT?eO`g_WNc`&gOqqo>GL*w^c<Oz8m0Wa4Fpm8s`FBYyoEeV0*5xQsgB!(HVzN}b|V%xWPhlWyk>5BRp*)FtAm!H=n$wvl)#Q}J}F`lUy7cTa=t@@?Z!M?Gig0>G?;%(S}C)T9Y3Lq2YGR=!WFJTkOdK?j-JP*OE6-xOh}U!=NRHAnV#+bahAsX{(s^pRd(wyP5Hs1tc|T3|S^Uw?xk)`_{<pCY~RHV-9FZR1Ejt?+KqL^k!)Q!LY#RuMH0{dzLoAOZ!q++(39b(=lodtW}F!2fCc=!G|nSo?<?1?v5K2XxqUV=woH$9Tz4rr%(Q>1SpL>L5%g+-d6_Iw~me&0*4>2Nq)rdeE>C@mEk|)}<p~)bEn6b&qPurF==ecNR{xnPIwU@iBX;VRWf9to1N#%}m;CFH*~KL~zQ0>bpcG>`m~wSvUzNhl48`yfixJ^#in9Wo7<URsS>@as2rHe2;p-=CBz{7lb=d|6Z>jQfHPSTz5Xf@EoUSiF7JeDdV1aYB(%AeWRqx+@Ybuk(WI;Eh7&;@EUr&ljY-3<{u68z?yua*sv*7YvkAv9KQ*~=OoMabFb=ocz<3hwvA-mxj>V#S{OtyCzL~cwTSE1pv#P9VHpEG)C5&=mh@lL(2uUwoOPJBd?j?tFJ=gZ+aX}Bh@8s`U?<WIS1rEFa$DdC<B_0p<I8Zr6x6ed5s7B4R32aMWKu=`Aft0;-Nz9%mChce3y|!k8xC(}SpXF_o2{2PVsJCpG1*#@-{?0-trPL;gcKlwA&S@hi%R!)FvRkFHHz3uD_Mg*B`S|Ujn-%=glTn<s{pNop-i@1qEQ85GicI;0_ncp5SW|hEb=IGzS+n3?rVY!`Ux)GBk%sR-x<xqPssEU;^q6*2ig6bI$<TOJ;gcK0+ukp?9pR~IQmLG)MnKTCVAFWLwt@E%>%eb@qm=qKQ2c}I~y`pZXMK7qQ8QiTU$NdDsDUj>@X(eSv0OFm;0R^!ch>|fwniUac@=rbqKGt8o*Dc%DW!V+47^kxQk-hs9+cAQY*Do&Ze6A;kg<UjBse89kfEX=s)hxI5H$Y3J-7GL9l}7jx5Q5L&8;RpOPc5P-@oqfd<0ZJ_gZy+Hgc5ixZnHLwz#eRS6(Xc4+^sePqEZYRyuc8pG~xq$`Wn_s=MpE3E4>?nvMZi@FPJdbuiqAR9MEx9Kx()QMU<+risy6AWjU@vL<LAXYn>kqGvPn<E!yF9Ei5VisX_=I~b&#4ed=TT=PF(xqw8x0H(X7Q>CFLbSS`<Kjia=EQ>Mk1nSuNmQ3sPd-dcv8fd@6ec(NrhgpVf?KkdS(@~~k^n!|lfF-UC3!9osJdmCVqqve`^#>Rg(A_MB_WTW&X<JsBOeKSYg*Xh(H_{<yN5hDH`LZiluOp=os3z0Q^J0Ik3=$kQ(w2+LI0NmUI7QXBP`YXpc)a&JtCv3!oqt*q@Gf^K+!8ahcJ6z0>*PbNsT7^XC&E7p!F9L$~=w`b&`POXpM?IOqoT=DfcNGu~*v=bnOS=M5*g-OS#PQF<KSiv+EfFYNpdUjGGrCBqU5;Zr5^$l;g%Z6-l{~t*`o=7s}o-BY<>TAhGeUbv?dYQhp@-c=Eb<ip%U90*l`zqc1v0p@-$|<i@3kA|csRC524XK<x%Ag3N)rhFR1k<ptSXYp@6#V9FAaHoFt^n=o7^3x>ed{bZSZSakd75m?D1Qw<<v%6qI6d0RCyh9;E5X(j(GqDduKe{$_Ah)A6C%OL1vKpxl*ix6k$^B)p32;XH5F6U`Md9QKL{FD*))iZ(0;>!97W#Hw_3*48uCoS+Sbl4p$5_u!GVw|+uS)5#t5F@-*p{c}X>CAPNMd78^y8^iVmor_w6CigEz4C%ld&Viw%(`i~y%wG9SqdL*z8U30(NeF^ue3%^!pRuH)#}w+!2gAf53l5U0Wl;98Ais+MjFIgWm}aL6!|dcO8r@8iQOp468BNI6^D!EN$<U=+2}oOAedtR^e(ql6TNARXFVJ>-NIxOVr*`>S`m+)Kip~qpVSi2tDPF+iLS?a5;}w1@Lz|nxWW+K9@i|UBI~1QsI@2b<f7wfV7qKC>;VcUmCKztl_`orS2xj;v!n)6e2L1$CJ_-VB3DC0(%deO!3$3+Vs>`i#%w7=+4CFYl1yGulQ?GH{bRDl*0cq{C!;L^mQL~%807PO4mTE!-WW@$Y3_;*RipV4m5S>ZCZo#dX$Vm9U|-TxW=lkAYBD<5wuyvfh$FhHH8u1{<H0VWMTR%DqlYt0gK$Jy@rQYyJv9piqqf7iSO5X>CE1P?fx*1q9@Pca59vYwV+g`3cEMpNFbF^ZQa|iY<&`f4hk13(W8+0;Y`UCRB4mJ_$;;Oqj}%r59wNl1;O8>L(hjGlj{ghBN_`9N=H2r_GO}t8z(LOT@jV!+PthvOw&kI51c)jPfxkh-^9~unAw+BJoIuiV42CoF4O|?Ijdf~430(P_m!H?zV{8Zc?hY{|?Utj1uj!2eq@)^3G#=WGH(f7ds{yAhlx2tK41!HS!CLqs64|M|D{@e(usk)}HyLveU;<>LESct;*N%_NUI@I{Kws!smuf=Vl~R?xt`eiaxuNPdpjIvX++Cvuv&mrlavWLp8^{<GU$N^$9jMW;w~kdMlTRvyq-uYB=$j)gnfQ3@K($}qi-SIJ4}~a45SIe+Eeyd!q+=9O^yfVb6ASwAk5fkArJ%}f6OCfcO;4VHfjjUfpk!tQ-#nRV-M^In0nk#AZ41$Z2gtyOI-PaH1s|d;woD0dP9R!ob^zfIwa7uRonKcCg(CLe-h!9Gr&*)NPCeA|JHvHob^i%p-&4CuZM#lTmr@dP1E?_t#*LmQgouNM4i#QV{6vo9B|2yrBH=-P3VpphDF;W5v(h@GK*<#Bc~_aJG8@P=R=p+gWdkh4faim5<`u-6U{~Hl{V$AhP_al3DtNsCLr>5f!v70|Y?UIxTh4;!3G&mz<^g)sM{j!oFz#h~`eqnBO27Oy<1%SDC`#4#oVQ*>b@n1rIM4nfZ3En0jwrX+sTRKat8Hy7aww(Ww5$-7EQ#gioKBk_J0A$2qF2)M4u1?)3={ljVK1M8;3^uVKgE#iV4Kpf8B|QwZipDN9i7-Cg7V&xY0cu;Y)cBuG;X?ZR2(g-PE!{eNf~UsqP#7Lfu&a-70ZaDZ%hUt<<?n!&KmlX-Sy<R$r(tiU<+jy*(mUvH4O=6jWd)wsJ!{)LU<;2lgE(Yg2{tk3P;~S(#WQfWE;QiPgLaHYK6w?*$*;Wk#eEsrC2_p8Y<*Ijwskt|MGY|HoOBb#mh0wWMY+U=ejYG3DMQ$YPcT9s)XM069rEnIw^36D95JE0KmP0NZ!|)CHnC1V@^Ky5c0i=4VYPNSQQ%0NuX~pT40SHo^@?BLr>h*32D!oUQ`5SV=v~QuHUidfz1MxamLk-P`GC+k%_OWM1d0FTJDfDPzUPAw!QY^P!U9UX!4|61jfwVS6x-iV%ngu4auMWfL<~>g|K$T7{FeO8f|eY&5!FG8Nb#?_6_FdI13g9ZYFgtvz7%&*Stv|_o`(A6){BTXc_?l?b_3c`T1o`pxR3ZfQGUGlPmm3(3@BdI9ujya}0DMrjLYfvV>_9LWLe6J0vCBX%mbhs3EoT0NyO&SM7w?k5%hQxL45L;}ClFN=WSeMxqo2MdbPDEr4Ju17}(dJZlL{b$mQV%zYTcJCCQY5Hr;;+x9^7J|o56o0dT?3IyuiVl}0&8Rt1jXEuRHLJcE}Tc#9_WSX;lkzl_v!=XA7!#{@}9C#})jnn062eJdp7LY^-Cka*>$C@#Zak;o`y{g{8#|bp^J)&qfZr%8DG~C7Tf9?g39tOgL^(KIV@+ij7o$1{WLl+b?-9KRcnf^+pHEA+XPY_n>xZIvfIE2iyYRmO>tP~(Bv`|DztkN)W<fk$lSBe$8(Oew21^p9HiDW8VI4M1s&|&H>Mw~n3r2q;L&XymiIU5Mk2=HGDNltK@obRRCRL`g0_3CES<Jmc=oOn)5Thr898qkAu*vu40_}f)0H7=X4wyjh08bCk~qJIIdT$EnXr;f1#a)!Kno5g}JkJ3f*2tBWdgJac)rb$U@bmFA9wP;mQX3hM7aP<nj(}Ov3za`vQYv+zwcK~k}N9y2i6dY)Ou+J>of`D)`h`V6AzIDS#KJTXHHz9=<ThADwqV(ln_ov9#^vo+-ZX!oZh6rWTjc&4s8;+>c^2+G6Xf;?HjoRDt7xlDc+Fe472ODdnu(P1>e3ueAZ&2*yu-sWPDxJ{)NNHh+#=;yKkqEYdh?+>NgDavW<3b$nQ#)A%y~c=<ri-DP$O6I@b-2FJMd0K__|!FnNUFz?+=!t(5XgpH)fZziJZU7UtF?GUcy746X3;0r%Yxn%6=eKVkD3kVljhBs!^7K%fjD(jQ1GzSllfg`&a7e<$b3IJ7@-@Q&i8>!9{|iqaUU<}DrfWI+I%H=q&p@w7d}@2OkAtu+G7K{tUpPV`Jum)z7m1v$lLz2PZ;bxz#@-4gLoc@%Es2+<kO%(!<7iO`3T9uY>}L#CC^AqP}QpAVa)#~${jRr^sZn+?vYGafeXRkRpZ_V!~R>;Y;zSlM!XW76y=<;4cxUk#}+W=t5PBcdk`#L0;yb}+0otxM)w9=O{ElhFkUc(Mf+y5tZisbdQmm-AjcJv^he>dvmk@n@4@l*H_iuQ@x_!6d?~tlx;T)RqU>}R33j-huxTj;io^E0)H&DLduZeH3Kk_9yOOBn<M6XwP;~nwaPhG>rkAk7<<4_Yx>Z7V$sQ($PdNW!tOU5uq8c^z!J*YP)Ga--)Z$1<Xs{Ml?A3bR9+EVC27+(s6ckoox7)demQYo{7xE2lm6*3`q2Gu*UY9Nyq`^1XeMW%5OH_<l_*<+Bz49x_E%)NNDVkTgDq;vB2ry2^XccfEWZW`BkE%H@F(;e&NCqte<v%7vMgFK@q=Mbc6P)-3MG-D3_0J3HRh(P*7lcY+Xn*IHijnj?zY?ya>5Qa{JQ&mG&PE(oscK<JNCM47R%4W3(Q)c5atW|;<)vY=5U>~gIh@$V_^|PDA)f~QHcUTN5G6WP2ONmj^&dq6M0B8o{!BTa?jeR^!6NE0gC6CzVl3(~52317<UMQfi=?@R{ZaTHvX)+EsuuW8@`=`(wf$H^yVbmZmzzapK@k4&$zg6q+;2qu+Jj^!&8}YqlT$e~0C1vx7=-TEX>^a&GC-FZQHwsVc&9#6{%Fk1MRF_3A7bu%l1c&D@&rQV3cilEeM>;o%<L*QkSTpyDInDJIUoFNU~6vi=9*VmJF<53(BP|&?MGog-$#EB)FlP1NKn1+->V8bgscMXJK&-sGhAA<8+}|gWQj>OFAM918-1Sa-!8<PCsBbO2)GaMQBqJG79d}8$Rfe_TQz9HWCqBh1Ul)}#4-s{%OoFsg4%T-QdX|#PNI$OO@i)?LJc}eAy9TzA3`q29K0K%*O?^V3IHJGn9?Exi2HNagdEIW@o^`nPIN?zzxuWy@A*sRg)O@_A95HXQ43Np2Y)+23mW8-a-2URd`qO*Myb0UIil(K>u>Bk3RqDPOSJ|_4W?Pf^T36|<eF?=j8h{y43Rt@w<6cUDR6=pKX&Ob9VMn)!qBH`p&EaEZP8|7*vu9qK)ybixgmS&n@!i4^Qf&V%zUiEmA~`^Xp`gkLB*>dAUVf@fodBt8adw2VzB;i99U!Nn}K({kHwEIk)0q8`i{=P?a`L51Sk>JDLv@k)QF<UWy6woX?ZOKk<VZ?aqYisd`AUm1naznl?&&vt-w1A4Rt+wemul<l=M=MKZas2X?j@K(wC*NC8edj(+sDfe_=tS3)ugyf)<+bN@jJv$R%BP6~9zm5tu519EDK*T`55s>i{LVH&bL77PeJRYq-^po?Hk%XV-tqF5#2?r5yLbt!oPPP9K0fP&fU9z3zEMm0hfL!hJ4_v{Qe1YysgXIFgyYH2eBXi5=>(H+Uj3G%=G*eR-Sp_L;HoX`L2?$JblImp_Tc*ip$_etp$20O|_2dC7DS3n)+e-7t6U7e(Y1{wo&@jXwI(DUv+-oDcvrMXeMhK@{Nh=}HFg5tsj=pder#sBh_MtQpEdzZqocyb>9j0jy3P#4M=q{eZL(a~PJN!T37P6%@p_|3@L48x1$7j0Zt)Z#ZpixO)``6D8<COS63i6;ih8Akoln`L!>;@Kjr2yD<ug4b>S}#N_Acn;}K~2!a9e&`p37x29DfSg|h5UpeNKW;`*N8Blr*@~)q;Gx6)UB>xP5Iz*-49y0Nj*#1|#_%t8?_Y1@Eiu?9=&YLyrYqi|iIt1CPiL33=2_%1~BMw1n>!tUy&@oD*GuXOqnp`HmsWiq%({w_t6}mHnRLgxT0UV;Fav3Yq2!)m#*F%(!^sew7o=z!u*INMUu+6?+oS(FDIjh?bt^mEyS1<7@a#XZqPg%6nlFGvEX2@38NBgF3Ivt0IUK1PMqZ;Jp69?O_ew2C59=VS@fa;#epQ3V_j$;LiyHU*iar@DcTdsW5e<jGQ0yR-6{OM@dpxxMUQ7^N2s8(;RB*Ax|OH)|^W7_ywVUE`^wLzbLBh>AWj52!)G9%&%A1Dap`4~b!kpIhU0pMVl`&<svv=UvZqy4A1HazM^)LyI5ZyYj{^W<5J;A1VxpgcWQBJqR|rEPqZUKL`Pf+cF4p)k$!fJ^Be>5HM*4UUXk9p;e|z*vRP>l<>tt#wQ7CWK5aMYwD{1sVbvt!r9RVo{M;(Vhvd<TD2M0P%hJ5r*1I!3&jaco3<WAm6MTV|g`g<n!K8b&Gh~Eu={b_CRHCyQ<skw==0NEIaQ@Y+sg6I(9Lf7&K!lJzNWxta}D(>2$-(GB~pTj4{g8booegIY01(gGgU6ghX8eDTB6<FNPDj6fv=dpJ>oemgY#1LjT15W=}9O;9RJ;%gY1xrH`g&GK)4=W?^7U{LeN1rRlSuaz(K{F=`>tCaK;?1YrqL0hZ-GGReC?5Ai!#Jnc$@lz|LB`bw7le*VHQZb%HWo40{A`P2`wnoaOk{-8_P3OPi^iT$PxprUZwOPzj_VGCakUr5g@RHOIwZ!>EcgH<$SFNCxzl&yU7!Y*ELo7pA4P)^TRI<v$r<-t{^8zO}<!4z;%lxV(p$xt%p`}9ZpBU>*B<-K#}XjZIQ$J)D?m7KqE`k9vBTCw3~6Lafe{)r)WVYJT2zNWV)HcUTC1>loTu976UZN-O&`hU=OIiF#eSzlI8(3!T9h*3JlZ!?A8i9q&Hv)*KTutGW6UYLOsIB<CuM>zQWTAhb|LcufOAXARibh=q*+p9nIb<hwlYj`sH#MgL{vW@1Xy{=hFn|Zs4v<=MGMk@&+FJ*#IavsdFNad=$mOQQms#iu5d)uc<BeqZa2@-%{Q&BfJTN4P2h4-Hgc2Vym?EU_Vy#x*{&g7*Dr)yHCU@!u=NixTCA?6MhsWf4xgp#=pX5+t_I*l4hb>jBjehkqb)$1|}J;X|Euoo6T=d**mHa91yX5QQ+V4#7+p$6_G(oki%PFgO#Q-r0WW=WKVgo13dbA$mo7FS{z!k9i1K?g!gfbiU8`yjEhgP%cqps4iC08!5M%?fJSSg=H*4)k1sDS8-RJ!Z1}D%6~$B2=K>YOOohw;Rd=<~esL-0fpyWW|Y1UkRGJ(unDt?+2F-S_^E?f-(aD`>TeL(MDvaQ4eT8k^a5F(i?+EoK=yT7sSlVXq%+VTGV%&b^d*ASAP1{?faO+x-4RwRp)A%MtoQLd#f=$%k)6;6Qw$;dcPO`GaA>5Aaw;Mk>BPIaJ$mD&;(oJ-*#ATZli2^_10WTu{7BQjTEcna-bY-pvH5a$ZNjmrxM(ba~200asm?R);Zxoq(V-!8ahBnd{IUls3s*2K$e}Hn{kuvlf|KWq7?$SXhpr7r5Rp@4hSF#FsR`Y;?oNYpqb#~OsPvGR7Ebc<J=uud2ojo1YV^T!=?bD1SnuGuaUcwo!FB-h#LRci`@8Wa3Xs@){Do|Ov7cY5g!KEougQhkfMaI)hGh%Hs^_?zyQ#g!f)MzT&}6MrMT|?t{AU`BvarpBVmeX(jtcfYHP=TLRUyEZK8IJD?X^>-u;58qMjC<8yo5+EHhL;dyt-b^GY4LV5?7mA)_$}^`bA2MJUGnrh1;oWak~7$4AuZ#LXFo_tMQ&D@d`WP?=ciSTlM5AEH^1o9byHts1+7e39-q88WU=@zvA-TAYC_djZK%y3TX{qUzgMCTNoA>^Ir<t1cVWAqN3veV*=$o{pa)D1i=G&e>6$g=#S@N$-Bdy~@q68%+;EpCUI3=G)4^F524GS-OFy?;KnLi~b7~-5>vZC=XH_n@FBYMDnlk<4)U7(F~#@QU6`A!~_x}_TwD`qLQO4bju0#C?_H^_&9B^o(r1#RHAyXFm@&~_Yl$xe8%$=c?}RKtUO%p%?EkRg*q|Ln!Ag@K4j%D<AD*Z{h}W@HbV%9S_&e~r#c31oe6u49@jclOY|$U)$oRpvIC7e|HR;|I#PjH3m=F;REn}&2;Wqg+58oDt;!*NO-?CpI)}jt0TynZN(CUGyE*0nO{S02$~Dfy#>~<q)#p0i_elFSXddNUmZ0h34UV*ij=SItkf47^Y79uyZv)4q8THFdVhAl^R^%ZwTxR<4Og+|W)x~K$fB|SWzHix9Q-K2lCFxb)Fb<E%v}w-Ago&E;)#fZs+7jazP1^P{3jQhs?nub~+M<dRYzuR69$~mOGJOYI;9pF#2f1H8iFlVEdg0i`tys@KgDEY_FGXX|!jq(-4RjY(!&BtTs04>jC}CB&lYCjHhb?Ho8TwXb#%i{ptVM=56itAtHKCJ0HfknIFBq6Xl6EH!0$?8K@fc%ZQHuw(j5I6yVMNjht&-Lp+0@u+iEFM8suN4(y!OHWUEE3^I;KZg8ZLo1Q9DOxRq1Rb$h=7_-B|D26&CImXXgIGGEt?+iCvc4G<VF*^9a!jIFS!@r!H&9mX4QgFSydRwDKUCqk91st<O+{7&k+!TnRw$NYl@HVmgqfRddXALDFJ2&8I9!-hy$^{n@~uayBo({qca1!I33^@s(93vJ8e(WMYgBUs_tnCb~Dw)^=(`MHt`mDyfI)F@PV&7(6qi3ghz+R$JL#KZtm0mw82w){}x@ALH!`S@|576|^!A5NePsLnQ`0rI*8Op352aOhPP1X|)mknm=#<oQFKkm;J&=p|UKQLan`+KPe!~4^K6&X5&1TNJ`aP+2A3>i8K^l6yH!WE?q3!&(J*R*g8W&B12$^!(W<V7s}Dnfr%YOH`T$aU4U$34!h1Cx-lxzDj&<jR!-xPy27LH4hsKd1y{NW7+`LvwPlGjiMLzb27tdDSwkEH<PnIE#9X1q2G7uO5)c4OI^G4_@&yvx!qnx5vm_VyKT591BW1PL;4wI}P>=4HFAp+p!&8sO0XVX?sH9vWwO&68ew{{Oot>)?hD?0p*qx<1|F4uCByA6k;gO#P`W$WYyS)f#TVxr+AdZNbt5Hd~OqrpfR^b3*pLjD08AtzPhCvcbjMI`c%F>ybOe0!{o>3GlIA8aI92i6ZYj!L~v`vLgEE6;J`T$~Q&i2);ijoAc$g3eAERoP0gq4%{1AdzdVex`k?w=?}+(i(B>YI)d<h;nUr^T9xny@$p!xG#IsG69M<opvd++N-VaK_!_5?Kf$hZIm0(FYlB%J%iN!6I(ikWQHwSc5&Aw=dNKX|-4<SB+QUGzC729zzEvt3g%|AH+AF*Y!-LwFSJD<wknhc}lala=00tzbpphh|4pE3MROE6Pk|vY=2?+Ow)sh8q0r^59`N_%|52jD1ofYRDvlcG-PNWl2XVI=|)BFDO^Qh?(RvHLKdw|1}Pp;bwd1VzfDXp6W@^uC5w~SyhyhVYC@JrCg;<^&v2p>WXsB*gJ`l6Zb*Y>>~O`RNm*&lR;rTY#NFR!QtoMaYH1|&^FVPF#87N?e!>a?%|Oo47wg3m!F2@GJSmxI*0o|glh`pG9FP^t_}g&y<4H_(2~T`9&~s|%gE;d^|0I!srN&W3wezTA!=8Gi_xDNm#4lEHz>P%ykojcE@qdFxXXIGi$@T8e`TO%oIuljL5ElyENZ2+*OEnyDtl+HCTb8@o)FOYKJq6PR-5c{3^MKObVh7Cv3~Q7kP})an*HcvAr$VTLMRgOV9EE-9JbvuJU+au0`M7K=fh>{vS)U{3W!gch(&%mzn4@R6r*eoY7rj&DFw3`Jxv{92z_!c(%|Kp*b20qOQngi!Nhh11W0D4FbnY<r$%Vu=*@P}$D>k-I`D2mQLS*gke#KKdi3Y*DTt_1MvRxJ=$WxZni&x-5@8(&RNFZoMrXR*y-dq8~Vv)~WmRNb!kk=#21|5;_MbdaAyxn)^8kE2{1Wc*(53n6)*XT~U%j?{l+iB8rGqAa#+M0vNXKdJ@St2gvH4o$XJtcy?@2>ny_nA`PhwkGXibwr-_93P22T+Gacdk9DdX<d-+>GdHL9!?)#B_l&uIyMYMy_hY)h^VdPd%Xl3M!F_`H#Y~iqH_%2-Lx@udRdS;Lxlq8Z#@9qA}4Hbr_SagZ=tLoMPZvNKD)~bc!8bMua9(5Z;{9LW~a<%@ElRHvZ`wqg<&wqIsew_p4}Kj?_Z{C2kKQ8G(Pvex)$Gw8<}XiGTwlh_%iB=uRVo$##&T2ZL;)<2Ho*^T8=9f4p5Kxj>0)Gcm5rl%~GSmFSOuLgMyGdJ@9cD}a^GdZu~D9N0+e3qEsCK;PQG4>HHN0hbDxj}#S9n`EYVhoHJlYW1pc0ANK}JiC?J%95@-DzVHcI_u0M97eLvC-WR&Gp^+pkkwg{mD?jH57cbL!($>MTxk6z{J!xlIgBJ$5eF|1gsV~i6hXO2$tq~*aBE|vTfKfA5~S|ULQg}&iSgOr8rX7yz<h;s<3-@y<9@cLzC|7j#w?@E`$BQ)Xe>hLV(-%eTec7aYrz%U?|YfwFmw?!wDc9KNRPcP5s60+MvHegUv8RkUvrV=NVv5CCh*oc059PM6&i=sm)|~ADx6K(@#7{C-p!s_2c1^S`wY!r%*_tj3)D0-x>*H^s6a#EPoN4Xz|^?Y6W17q>iYlWf(7_YAoMkl{rpbeF^9N1GZ{H?77Is&I5m%KnDH=o-XhusJY1kTBn%TRsC&sdp=90>50UC$G4G<<)af~?$9@&M!t#BAw=J1s9Ug!gNePX)84V;8XMaW9)`OdH$X!u<fs9mR9EkU5##7XdnCc;fi?#OjhL!{ZW&BsWFwa_wOcE>S3=krT9E{Sh_xn95NE6b!EI|c}6&+~@9Iowui{u3H(rsfeHs_Kw21%3wR~rQ2#l-k)af;gK8k^`&HP8HAcjihZnYfu@k9vs;VYn(9C$1d8ED!7UV?WlO`7+NqE(KeiR}P*E7#I;J%8N{v#fjYU;+nzw-Sc_lLI&Rfz;ZY0+@(5wLovn0E@-5zV7z^G+OaSU?sK&i`wgFCPfVEb#COIPlvVr68}YJ_mq>gNAUhvULYjB}5;u)T1xgAb-9*}SxeAzXkTat-p$QZVg;(WaSc0Illli1zL-D!B3pJsa2o8A`-Mj>B-2ho9FR({1j>vrdWjIr`p&&DMzu;afeN1|#^+sx#|LIcVQ<GONCkvn2mRy0dN&w642n=5)jT5{hQHjXc0}7`biURFTx}Ux<@{h#KX)yRm)#F}3J@;c6{bpc#AV|yb8WY}{?NAmk=20o?1}2gF8}KvA9o#nM27GMJAgW%5&nFXo&Jb%{KR*2&a;8}K+q-z)`MegK-)`W2q>@O^@a?ON4Uofsb!sOjl-4jLxlF3m8c~Wy?f=u|B!knYxG>L{Nr0@-kx!8nF+kP4I;RuDgD;R|M2pf=MO{5~e<?F%Iemmz8`=)`8=@Jqly6N6PN6g$!wY4~VS!cvW?fEGBe-Wdje{jd)+`{~Wr~%y?8Ox(nF?QeKcd_c0nD0ph`S$exx;wHm>Ue$?e}o&NmkpPp{kT{DnO-?CMwmKW*55jTQhWiTlJ61Di<v9X0sRrQDo<?@IWv@3wAzEQ~St0eol*C$X1c>_qFsAK&lsS0CatNOMeDb@DVB}Fg4c_U5XSnFgNuiNc4lsl|T}6wK}2^sPt8&_l{7?H7T{18LgALlu4;IPQQng3%%GldasUC?yt5l{l@LS>rR;bK7=P1Dn+qkM#MaR`v!e$3#le)<ZxFKiErtv<3*~>SnKUfN(?u6aeIo%nHrO3y)kxO=3q+spMsh0nd7~y1Sk$}pAu!3zeTprknd2f>JL7`W!{~hF0bwbTGEv^?Eo(DqVAY4cGWMmY-T#fR|7B-kM3p4@JawP9V_R*Y6S|Mlcg!<sT9Y_@BrpK`TN#3sml4%*6H_Go&zH^z7v{umDd+}Yt4qiWylMR#&CfO4l3#>Cu)BR|2p1A=%IbNlgl;9AweUU3tUs=vJ$nPuv<1WI*u=6GrCfE7?NhU7y-)3eH_EENz<jBz|IAqJ`N*<#pmgHX6OY?GRiNCD*wJ?YdRh!%xP)Izz%%XN|*M8Qj&mi7@{PW=^PDr>Ewmz%c8vzJunI0<V%}AMnoQsU4((b9Y<X>g@F0eA1;TLBf9>y$$K*ahdT*J@cvdVo1KZMDtb#qNq`xHCL7xAeQ#Swr4l?#jK2{P`QPtLz6qDETKHnMh>#H041}<|%p<Q&b?qcM!Uu-M7706f<%>44rA%dqtUrOvOnuzg3xpw7_%Spu%gf$8tvK=lw%(wy$!AS`XC8?i#Az@+6cW}hmkNu|qdWCm3%cF&uU7;H3(&Zd{XG0Yp$XUGtci?p?E;xK>5Q_Z`~?VCAxoha!9UGo8LQ0GXUgQ_9`POe)r&|$Y-geyp#G32ue1p!{bHpa$PlOo2*;~QRU$p2FJC}D$r$|EFTC{+&mY|=s(oXP46H@o_rpL|kDhn-_&{D91f95nbh3Eeg(;SqvuZCL#U>$afRZ{^bSXqqt8+3)xUdk4$b&?}LHUpi$TST;nLz`GwD!XBYzXgj`Z<H^IHYf$)|8~o*?#W=aOTo&7)Nt1IVW;2S|dQGn_g^i;A5(F2}T2mnt4`9czVD&qxbf2I3}CN<x)erIie*^1Gs$uqvZsK*s@$++EsS%_cB!XH#x0|nOf=?ZU?}GP&tK8fcx^~g1rrBNg5!hy`T-(qgt)ktbVy#smj8*HiwWLP6>$<u-X!<=&H!y{8XCiOwAU%*hR45>Zmd}i}?uAWdA?{{IS#Vyxvyk3(`~IOMaD&3Ffom-CJN*FgGVXCmLTUAC3h4tOHux1Sw76kT`8H%pryuW|#r}AngQypr!UXD7n^XT@iP?xZ6-bzY(_jTZ9=*4ULNH_m69V#^W9Vv{1B)%I@yonbKP(B9adVC4w==M3{L2Tmqv4aRQzDrpWnSw}_jIxO+ot@!ym|p?K|-D()x6^6R@NPLE3~RZ;_Bsf4-0TV=ISf+&^Mb_a;lm(ZV5YAxifxGG&=?3i|b!rXCn`mFNZVRa!&6LRmjr9J1Q4rn2orsbvH_%+sAxBqk0Qq~J4y2iIUZA`1C;*Q$T&O7}rzTVjDJDseo4p+G18$aIfI4wFKH}*TDb6m7eUrr@eB|9kAU@CFShDAvUNRw4f8g;rI@a**(MJlIj)Z3jV8GAMel25jOf$E08oD!GnlhB$9KoLof9ryG-eY|1fLJY0D)4h5>m0j&9B?O9?P(8VfQTP~)p#zyC9=H*lTzu<J{WAGm^zKl%%ek6bd(}14dH1QC?XIa%ZjJ|<s5-@o%H-|zoc$4Y`O}Awj=3T1kPBr~8)-5JoMdlPOG$S&y`?9`C`nnVlQ9g%Y&g|p)#b_6PdnRweWa{WpyYl1VcPcEdfh!+!7)~MszM)r7D*t4hz|yk(1dV&z$ualWwH&DY-5AIrm-{Uow=u2>_?5{l&M+lx$H0)YDJS1<vgN#zxw4lth1d0`HByz!_YLf7XPDpIAdA&8+CU`#ZQM)TG+bWa#y}jd8d?X(!u?1n_}2fO6O-De(ig)$+hP>?C`o2R@SX1N;lXsjKUfJA8s<0E1K34sO4)aGn$O}9PxAv!`Mj9+0+b7*{I4DM~+!3=8aG8^0#PRk$c6pV#JNa%4*46TCVLotwXs9g<9-vNWQ1z$KKv1S_m>kz=6~;qD5JXMAZ{z>TT{nUzLiH_yX@QM(3z}Oq5q<qW#CiLHKDkU`#Pn@}u$?^B}MVN;VM0`kfD*em|up54J<B%~dff{D8J@kc9a{KJYGF&>D0~zHE=jQ?G1CTXQp3*iZT;J6Mt@j|Llo5J!=qPWl9-yULumd2-4~PEK044QRMZgKbBhn%OuwZo>ky_L5BwlmhB>NZBCZN+45r=k7dp?go(;=myCJkft_at)<j9+K5TFoPk`*lTA$^!v?Avv204Xk*AX3r#zR@s8nL<=1xrW<GxCI>C|GL-mcOboy8^u*M}eke82xR-Oi5g@A`42{^?_i;+X!a+W&ISj+{0p>K@PJ$#GI0B|x0F0R15~XeGB8pal~`F4ssumunMo=34o`KHUSFBlo&8eek)J6&B=UjNkuJX-6nPUSqnj@1h_Q8ETTJCQe{X`2d}c{d(GNV_!+NIKS0;n_l-%@d^DJ?mwFhSL0PlC6$j!pd6^(I|QJ0U$0nj@$xp7EvjskQyXOq_g*L>CBX|#xe~~S1VnV$>y$_c5h5)B`tKqfJYYkK5FsAQTWZk_((r<Z8mfxaFwk(VJ-FzU60T4VK@X`zT8$TCpe7ReQx4^<J0mLE@zD|Q26x5<5`q+_514j5P{H(oA%hklYKP6BgV^y=X}s{@gbiG%ph1igFd%(=M2`>LqJvr~_`rr~1`9;Eft26%P}-qjI=HN-5-ESRUPOYq?onD8=R~3oB^P&cf^nYCm2H4rTFGU_<(!EX9fM*8hDF4JVg=K(;#O8dC@fb$=IRoP4HGKeBYs-%D=Xz)R|k-Z*c-E6>GY?+-|N@COC{^Eet)K)Nqmqp%^oE*BSJ(xMs$o5WJ-_uF+B#l@=JAHr!-HXP@OW@ee@EkJsHFN@+h60^ohtDiF}kOF@eZHO}TDbs~Iy;=k5$5MM^QXYQVCbTNUGGhfY;XIvXZHT{Tx4#TF7}cZ=E8UJzO~z0^*szj6DBZ>hxhX~#(#5#j)fQMLlo4U#z>YC~mgsNJ{|9T+wggd`?xN;b1ST-l7KjoXYIXY=pAweHqZa!LjsWb_FcuARszN0FE@|0_|8@=3doQ7FS8L4^x{W^kCM-179_7zJhO=U&T@;p~}q;>0x-rE`sGsxOQ)&cO?lC5A!VdsVS$%~e#47Z?mGVa7z7;HPs&`!7FMDr2mh4ShOci9eiopBm`{G3T6deyW_ctE=}P3pbtKhog6_-mjkXtNc5^dN4WX{E|BifanFTrd|$u;dBcrhqbSrbzO)#D30dg6+PK5Wz(#YmZQS@A7_Iwy{=H5eK|h7dtYxF-(wKHkG7O9+frBWe>}%^>T^!|^qr(I*6T+bm(kz5fZVM(sE3pqY&k5)e8<t|YyLkxe>b1JGe~$bujH&?`r*E{*+kCjq4}U!KE96SZRZ`f-8ILY6LzP<7RAv0yRP(eyPm8JtCSGSa>liml091S>-Wf%bqrw?&~->3hyyXss_>%kUr>#&&Y4azd(6=}Q);N@dVF`QkVrHlLvh087kojQ7x;;=#rk<g6(-hu6<4?NH97gR6%35Lk!pqOu&lT?6Dy_IPi%UaM86WvanEt|J4(*vG{T2vy9#xGJsxwo>eDJEj%3t=21TkSZ#rMjE`u4Btf|`S?9y^o|5wF<isC?T&M#7>Hyu4_eV-n#G&i8!5ROPH-71sok|{kOQdgp+t`*C!q|y~)sb1(g`Nd1rB~w&65sDUFp-kvS7A@B(zs=OH1&f+mz0N8hX3vZ!A`>?;Cf77Uk<k<k%Y#>i?IGXCrCC^5J|#AOo|k+W_;mbKBJD=+qryA%JbHl^A<`liizi~KeBcBRfCtn_IV^pTA0|hK$B%>%aezidceF<c5p!c(gk(Mo7ng~BG7I~de3?&+<hBo`=a2*{6v-lRYBP&)Hrm}^p%97ZD~D28DN>{mK~bfuz$8tudMwJ!=O1}rd1zsN$<a|@ZCWeKb}%YNjndp*+lga#-JBB63#f$iqShrjqr4g|%d$vl1I}I7vZM(N#go%9Rqjsi=RCH&PNyAxEZBQ4by`H4nNM_)=u@jz0&Y4hq4?FY&b;5-TPo8fA#@I74`x;=MI*CDu`Uut&mxYikBW18?=PiKQu&wKw(on&S|^2N^@`_=Pw87tlPG|`PJ`LxLMs%txv@iAHhz<=^{Lo-4?gi5i>G`4mCx~bzFRt0T2B3k9*;cXu@u$u>Mz}$nkAFt!4p>ckmCG*iNhO3lY~w*z39Xg(p^ComKGgDEA0RysV$FWw!CR-;Q)h!CqL-%<f-(xr6=QYb#Cw?Td!J@%XQ*RXQZB-l&1GftmPL<YU_<oiFKY!$yiFpTqfOw``>#x^Rnyc>6BbyZ)Qw5631lnOIGp3+8(UnJZ3)rvE~^uTtpf_Gn%@2CUfng>n3Tg-IcM7`)%=}$|oJOb^7!%cS5TZDb1q$p+|BmG!1A}nGNUp8s&ePlkBkOOq7nvS8fx_Cn&^t;bD4oB{~+Jvi~iWSKfPebt40*FQ`QMiX{aU36n4Y92$@a#Nl`_7>uTA8mS+oLC8~zPs9iVmZ(4lR1gd~;s`SalmUVnj5J9A0_FKc+Pl<j3_`q0oLmRP1<%S<ClDY?5msRm#&%QB#27<#ErE^tYzQOH%V={fF$wP{NxTNs>&!NB`cpZVXAPv@-x6XW7=}z`e~pw$F4Zij&pN~m7IbAv>$!Dg7mnlL8Ma|?dYX0t*XbKL4brqbC})A`iPqp?W5lb{6jt4*eN#2VJ2v$-U@TK*x>?&&2t{YSZL$^XK<E;YD_hEVk`F0pez~`|85IGwRbl>DdiiZl1iRzmAv;teYzEKuYIv7_X_B3rnTn`fr$P^p?phG(S?Dn`5>0`IUp4wOZG6*i&YGUsru;P+CQHA3U4_q{@OJWaAxj@DCZ33%_yE2NzZVrS8_3%skf9s>U8JM@?fJeRuYpvTq6_d8M2U>Ru~;po{{nlUi1lT5S){-i#Pxlf1A%h@?um(<@DjHeI^f+wGa{2c_C8`F&BBQlZ6^ge5)?etQ%7MXe~DT12mR+flX9uXf5jhn%3c@<Sau#VYJumWiG7PwKe&r`<p+#nBVMv6a|X&cXCB-RlNEe)=|Lln3<N?ME&#Nz^8I73_x$_w(2`0_xma3ie6AXoX=SI^b`-CSfg$T&&PmD{J<>V}0ltb?JOyYpJuER{^0<Us_4gt>Vn)4R6qRB}AOJL8e*fEcWAm*JW!TK!wH>Z0Vmx3o?8qGT7o=9>{chq@gj9Eq7$M^O<X^)T8HnAdj<CR9Awk<7o92>F7~3;vuI*!Etawc+!&2+{kR1WfXI7W})|jU~2-JvT2qMfO`y$a0LX`?ye}emTsBF&7MWvE|06FYLUF<%nJpjN6XiqUB?AWG60e=M4GGyBzLSlXp1cNn(ILXhYJKkmHP^^vAKP%}^bml&GAk;Cd0&z`@<(LD3kYuPG|A7u8ze3Jj()4gF-}<PO+pGyxUK-1;-00XUW{^CIa4@a1{4lF7{K;)uVHGd!nR{Us%{UNp2yz?GXqe@#Llhx?Y%#(*)UO`MgGdt72i>td{eo)c$J5Z>oLyY+Q(pR^G=5kN0l(Fzcb<VIbLM(KA;i$}0IA3}n92-zISwS^<w<fcHMu!aAp^qPnt*5<bp<}!8B6N~-DU6+x=YM7d?_Hz0Z|`YiorzU@5Rkqd0Eu+p+9Z^ZBPpmeO^cyG05JN!c-KAYXfERE~90PSwQS<FJ7o|aH7)H&&jwE17n-#N}?Rk+WzKxm+6uwl}N`C7LK@eWHQH_ysRmK<am|*m*`SUUJSz{Yo)!kUE3}MSn3TF7@MFuphhl1X>GVv6)#fA5>iUl?vT->9+!No7uG%j3~zq769GnYVPx5XS0%Sja*E6zB6>%=6%aHE%FPy^{5=ehU<78ID(SK794{3lk8LpxiEHvZ`dl<<PWK+p$yG^@t5{0c0a}ZyphmHQ#1FZXs$(a(hkziptDhlmXPxAEQrJp~u|`Ctqu5)MB0)=WmThVq!g+RrDb090a}TONRe`HwUijbvj<^Eqc_5G-buY6jml0H<VXB1FoF}-Zn*yRvC{K2b2ThAXY-4Je{-zzobGJ%`o7xbf_+aX?4Lv7wcaLC2t}XHFuy%<*<a0X=$^LGsl8huX%n9kC5EkS=0L5HlB^Dcdk^ZiORgc>zsUtPuQx4RKi)%z1I9hVo{f~gJ|AN5C+{G=f?cAbEUGS-Yd)Op2m#5Z@9PVIh9PH}<5VkI3wurKKiN!lbC{J6@Q8lM&3nZ+WcoVCI_-KY$6D;Z5QFS0!V}S>}Sz|e@<9~72`U8)EVOk~K4eLI%GD%iX73a>I%w#T<n{NDqq793(tMKn+tb3u=uVyj`5oswZpRXa0G7=2{5p_j^LR#n07{1939&Fy3+%YfgN&rII1>+o0YNW9(EQFo~CwqO0qPHIvBE}d~J?$k^18B_OdsJ`24!$Y?Lx90I@m|NhQILgbvV=b}SR!2GqjPwDT3)`J)Xrxzcq^JdP3^RS2t!Ra&_MQPZk44tR~mxZ-cEml5%Rc$q{z{*sZ*yczZ4y3-5hx(WK295)JJuCW3**0`yfB)MeCq)Vyii-sO1oM{zgcZt)=0MQ4<jf?%n<QM{~t~A)3~p8iix`An|Emon~sm1Q`hJHx)9T6T>WogA{z*h3@nzeJs-4N$@g{xUC72yED%*?#hFV|L}DvR2KAbao!3EH?KTrSlDQku2_&SC?x5LHVGB=*rAs2tVK4`MW#2Xht3H0!}%*P4{F6i9>K3}jYx+#94&}SO@nv@sPSj6WodChm<R28q46`pojHoOgFu6AJSKw>M#)Qq$dD$^aa$B-!GLx@Ly+pWKpj6M03SC2Yjg+~MkzkDaWrv9w8AkJ4Hd#yhnQNdX3giUwS64QE^-6ifXbX&3vRbx{O@Rl11PoCLFio6V$ST>d)&~vRZP@hKMX-E!_E?wST4%uV0H^}Y8K%jNMMN@3fu&d%?JgID>EuP_5n*lAF_7@aY2U^4{KDW{c@(k{qmIdpl}d^lcChAf(;I+sX+hqFe{4_`qBBd4nNNVK)P4zI2^=<@nznsbx%2;G)5qr#Y$-JLai!OHNwIQ!wo(B=BTI+U(<R8VNG){Zpjq#>rM6M7moP2@DZnKU2rE6|2Ce`8@P72mg5_WbWh5gO~t$r=a^DFzs>IUYIc@d-Ux3nLCc!TR-MsTY-qC|g&=5g4}uk3{mH{4wgSl~vS{H=21oRj0cIX6Q*P$t1;K~=(i!+@C@PrAO5eW>Isrv7#851pgI%%hq*Vu{?T<5yxUiir9%1<b=aL|ql$^@a&n~d>u3^Bo6qC00;z1XBrP7z>_}oAx<^{M~rQ_Sl!nfQ9h`Gu4yL0x!zx~r5Rvv45A>d;IhksGkVuim;<DO=Sn2;73T-1w5q>T@^NhG6N%lv4uKWJv_K)Dn{Pn4s4<9}@Slw%3&f_|V2C)5b((0y9LXpg1fupj4uurwtkVQZFhRwLU5ReVw~1idw0@HERrhhJm{X<O9z2l@MWlo#pdxoP=VNyVe2AB?cFGtriu;GbrN5W=^fX9A`7pnuqhkrK9~*tZS1RFlr&hHImUYfot3PG36pX`94)Z%NiwjbVxkFT4Ot-IppTR;@D`f?phxkN>lSacLOgvRqtiUpdtF?jvRJB}Ts3gB;TbGYcOHJ`ZjSsm9MPCxobD-!}*c1$P**+q;KX(O4cB!Pc)t67nb#kZO@bob%hX2nuY`uDYwZTSa4K5l5U#`Ea2=f)YQMYzGu{&_8mehuKx9;QiTvb!pbsLh!#sbrZ%{@Z$Vhs*ksU=v@+5qrg)U2Jpk8#^47-vV|WX1(?zSW(r~=7@MDIN-FP5<|F$1J}t+@3{JB~wzz@L!dW(;-i<8Lti7`^^<lT3V-{Z4TmaL;jBT$ud|0y$^lHLZ33qeYgd$TrWXL}eqg!|az=U8nl207do#HPa*U67qF3KP9IP#v#lQdvms@2|8dcM%%PK$98);2guD72>vgN=|AhY32`L@Thm>%nk+cSb*1K_{ueqN>XZd-U-%G2Squbq{zG0~<VkWOYtfKcE#BtR14)8naO0Jsq|%<G7(zTdPsu0cgzfk<RG@)o|tu)jXWictT1+*^Zjb*jLvAFZN}Kpg9trcww=2m+t=YelrT}GKhar9-mj<HPHXL3B8K&+*u2$xn8q%A~>?96i*M1X(rlKQJMI^rU^ERrnFfD#Jc!wL1N_s5uCyN@D?6n$xrw&hI_>`FDT*E`8U<Q{??i*_K|A3Ir4jisnj;ph?^0a$&$KyWay_=%s0oTSR71&7G&fS{8X<^oZL7uP~SR;+!NXxammigeT7)Rb9p;M<3>^Z#bc_jfE(kPbO=A4MDzj$@kiI6nt|a{^`{>yIl?J9@h)MZ9BJ~YIaVIgU4`a%hVR2|b^AMH&uA*;?17`0p+hvXMjVgG%7KtcL4iQwka~G$Gt}jPSpBr>O}4GOzf~^v>I~|&{g7`?iX$=N#yxN{f5=1Anoa%kMJTTN#@X$D5S8#oQqn$C1E=dvg=ld{(2u=s^hiyOpadtl#%*mkDRV>sr#L=How9tQg)DZkVF}{wgQ^j-<Nnv0n^F<y7{tmA!C+(y4(BX#UzD^o8%5K$GYV!MQX?41La#zz!hz8w4|L;&c9-5wxtG;ycW=*Y8VARmV$_%Mg44ly!P01eT|oX<Ry9{oyztQF7b->oL;O&zEfx&YslOva@_<BcbO!WJQH_a+em86f6Z4QMk%-XnxQJ=QRzgI#*Qy+7=%Ywd2a%VRlET)9ynt)JEu@V#tMT)*fH{9%vhsH;n_o|@Z1fM3)P-b!zm}{^Pp_?al-db!c-{YRn(HrSz+hAKFq%689@nP&@_cDK%T(JR++QRG8Z<>7o4+bz`^Dm_0#(dXV-3KXXWj%N^cglL!GvSpMTEBz>;s|C#!|MYM|1+ptg1FAaYe&0#(888d!8V_gq%&XiLHkCAvHJxW2dFhhZd(?+MyGP>WRWPPU##|V_*NBLiwe8>@y?~t57Elf4r`%>E-H=FSP+goU+L-KRze#j>`_SKzWgbO?&Y8P7;O>H?DuOQ%pO)Tyo&Ag6g)QdzW`>$mJ{r#BS4hoZJ=(07+XYJS1K}sxLfRPErN56nKuL#t;%&GTOlH4cP6_H>?{>Xso{%U0WHvRJ`LdDquCbK=aiL%30^VfSW$p;8d=|Ngt3R8+dH+F8<5F0W;m#;(ojCt4;-Z{)SO!kYL2vUfJm&URbY+?Y7UA;(u7xAC{$iSm$u36FYxxv@%VfguJ_#KaC`}O=^>Rd-~$FpbTh+x^DEQfXBu3pQaGI{s{H%bBXzk$_(HcZ$cTjZZSq;8KMbL_nB*zk_3jX4yvzi+Ro5}e(@!0Z*pQed9^qz^p=!H$}Xa~|I+1xKHqZRXG<f(L$5H0#p=X1@1!$HjtB&GXCN2LXGAf6#mwxp>c{ZqkSe77sDr9TM9b~hvO6*}r3U<HU*~>X2z*%492(lJV^h^ooN?R|;}ReRiy8sEK(7nz4=4LAoh?|SLmo+OAvE}~z_%m$+(pG?0~}nFcfk2?curL?b<Llgzxnq9aAnu09$N476OeL`T%Hl+KxyDk)T6F3U**8xNsAnvZa1!JsV1gUof9()slIn6gqgE%wToLV@<mb$6yl<LI|fL+9z&Fs1G7*D&$};7gPe@v9a$==0JZ-jop+jaxAJ(_rOV0G#s=kdK&i`PALRK>!X9-s&3lmQf$wPiSk7MH>>E-6ufDe^Mq^u1xY%Mx^*&Mk6Ub4Ai2pxY=q;a~!m-cf9WW4ZGQ18|))lZk_=YGW9=#$c=Vd7QpMavrV;mNwiBIiPi3hayYCWjccm-uk82e&u$#D~7nRmE?ZS^pUt=A&d(TOaNNhDsS@&PfM)jly}{-fn|?BE(1&7JaV4Be{*$AmXCDL<M=DdnSh41JD6<EC0m#6BZab6i?8Ole>>x3J~(6;{!j7m=G}puWa1sk60~WcORc3e}Kd%W3rKScNs&bgVdNF<1OriA0HLFzm{600J$G>?11hm87-ocIA^ypn^yIWmM`Uux6sCp~oxvy^coy#pkTYNa>B&K*`y-fwQ^9SZ6&Uhp|Btq!}JC73pbjf4kdtL5A8PLL?OVlmPHBl*;nfl=O#+!&jB%9Y&S}=%bzgO(h?yXWuKkhWr2l!d;PW32u<s0(%ET^Uxm&8UKwTS}%na-Jj-%7M3a)_h2ok2%HcaVMe+!ip#F#2^F{Cs|=#l8SrPcpc)B+6P-bJXG0KA<akGMu1^O*YpbNybp@CpCFKNuQcg<SFrJoKf6?_fh~{9d_T18soIwI^<oXfqILY1=Zye$62E|aJK9Z79_jaETCu4ZDl`uE|f^AuV*bay{u!AIA!VL-$Axnf7<|is24woY4(kKXoWCV$SOy%%$3pKr6^npmfT(k%aXeU5+VR?X`dth-VnOZZ<oo%VJr^Iq>1-_Eok!y2B<0!H1#KQHbD&e`v6;RPEkg>y*90kKx;L<H$GW8EING*SCo4xpE#-a_6wlgeYh8~L;fzB#NM)|HBX-Y=Sb<&7WbEn3om&$GpnHZ5m4`%Pn$h=7WF(O{YB0Nh)b=ToQO%=PaVnvPqoz8%z<5z0MLS0XkD7?=wbmp6M1ovYa(h+mur~Jw9-{+>#&R3`f@^LHWb8ml)AVU?4iVnvu98+UEgfSHI%?gLE<`}Xlo=-w^KsWs1TXtj;0Q{54zJGcB&Og{FQ=-v7&BT7DA!xEd1waew{<>)iQR?x|Cl`$H+dR%O_d<6$nsA!~cRmMe28YUvg=h?8=tKeh5T9qMzmqUGmqq>7pjee?<TPH>=}$@HB@{rg`(SLVNK(gWhy)k}g@GOa&>b9XD0e+Tmkxk>I7bIq!&_{{8~N7%-x11{(z>M-IK|s^pW);STgO;CNOkcyh<HnDtDkX8qV(xTbq<3&<93$_8)sJIti==<@Fo>2J0gB5GYEu-p&J^V=Wdv&)~Yz)+6w3nYM>_INpx8Zmk=oe7Tz{c{*IjAC8}sI(CQRnLhRxrs=Dm`C2lL@6nL>kLGw(zt!IJ{HW2+stUumL^ogj^@RKlCMtF_!_-xLQTV&P#bGl+RFX142fa(YZO^?4q7a(sNO}PDoJb*KYk#%7#zM_t4eGhGw<a<V8anjK+wNM<;8_o?Cm;8DFY(9C;*(!EM!=PV9g7BzHLw9x*;rfW)(w^s*gKIB7^(fqX2|WOVvm$t4UycK77G>7O_286d<<)KxvlNaEqk%dgg^|W2SpBG~lq5|l^h#SDGPdJZn?Id~?$Q`Y@6gOUb%S749bqEr&Q&u1;brEHd&lmsK16&s;|i#o&E`2j5;3!*pSY8DOWr~dHwqJB26aO?BvnW<<)XDZ92i0dWy92nUed-<7j7S}BlkPWz9GTNPv4P@6gZARn6Jjml0TA0lww7~?niMUY}TU~rz&|#Iwdm)eIXg+!{S6Do>Dcv#8K-c?Zpn^1}5?F=sMTMaWyUq;7_D@S%ENTI3bYwWgfCPI%P9RknS2dxx?bhL|R8i<{6k}2>%*RlOo&!^4r`^i=sLT#Pl&K@+adc#Qv9U+-cJi0?t})d02<iX`)eBf@F(!4m1sl*uBDgwBBRVJ1@*Z#?FfDJe-GZ@?6MPurug6vsW>^1~uKgmr)DhTi#ik%kUvSH>~J=dZ(|+sUZv8Swf6k&nSo$l-$ra3t+2cO#2{)?;1f2mT;VUED@(U$x?R!Vub5XAjUZChn#@cA;G}1(;9P;=wF=fR+DT3K&5eE2&#^|hu+WH`fdx{JlHU!9(B|o8879TFDn{^1BOC{0YwQQSztynRnhZe)u}}Ky_)#m6?I+k1v~%$;<V#JGBKpn!6)h!17E1+1&+!+C~Q0$z5SYnm0?@Uq$$U~F^7e|P;(6Qu=`)9k*xv^m0(axFj3n-mA~loA=LndZi;?rjkQ%FE2>i{ho5j57K7(tIyq`OI9jwFFucE|y->XYFgR_3UBgVcVcy23A`?N<M#ppiJ!A2~g+J$+w`|}}00yCuj0*R{2O5>7G@{5Z?8vGjdj^ERCz0#hH><mwrs8AX{Aj=UJkKm(fE5g@x|i_UKd-QGA$Ypey-g<=0fDz#2)C2gw1aSY<#XAjUv?k>+}#M`6=3fKGu!GJ48ff1c}Sln1VzVV*gfCa1^RDii}In5&BvP$^a}R+D!Ndg@oFU-r-Iw&mh!jP{xQQ%xS3O~2Ng}YJ%Wl4VY=%Uy&5f>!D}@T@py;0K0}FU7Jb$bTmw*1cIdq*wpll}P2twJ=rk>e@8!<4mc5rQJ$!waJad-k&*z`#t`S)?m>+XJclBMSjukeo<bU{^4rZVi4E*oqz6Im?Yx=F|Yg(s(-{Di{#}+p9fI_!175d4XKz1F%MKI<@9l@(e3z^(~D|&t@GUBKkVMKow*J?4>p79ocFsO+1XbG60#txn{1DD493F|gVniV@^%{17W0wJ(YFr(c^tj$s!Qs96PFj(pU`86d4?PUB;1ld-&`Zb^$n`p{b4qEmwSifwjL^}d}9Z!*-l?9<3jutd>k@74|E@2Ced~5O*6K|~igm#1WyBuD9LoqStRrbRg3L52@3Oodva`&lhIA?llRa8F(0mgm`T`ji;CZm4CgF0sg@}L9I-$G1A&v07w^o>@D8zyZ8>AEsY#2?{){{fH;3OD~L##%*2up(FEEGn8~Y5!E6D>vgGhNx2q=+ei>1TBqSNi=vHbe2*94OVi+FD@3*jYiyHV2PDZ2bL7XT3&-rl}^idXkhf(X<PnQ-kjL;u_tU4k8%{q^3I{_xlhs^3wh_9WEFD^F1<b|p7#{EJo(vB7(*b?(w?MZh#?b65`uVZWQxRrc;!Z3G+%=|?N$`yb6w?{n3Z3pmp|$-W3UiZQ-4r@5l;L?ws^6oj;W?zvuEEGf$9wisxh5}iW730DQKYEg0luR;D;J3hO6An3-ua+t_n*JVC~Q8^8h{Oi<f!HWWf!u?dMT*(&I&LJ{S+<k5WtPT#ge0kP>7$b0(}O-VUzlukrbV%!His8o9H3kD2N{iz>RL(6fzE_9y23ZPJDNaM;|wfmRDY%WS&fTkV7efQpK%Oo91S%EAomF07^jkBQLEEga;+-;!MT@Lze?5n=ZW$3oeHcXv43>4r==P19llunNsiM$3TQBo|ufDA(=gc2nA|=YYA*Gl&sV)`QW2EMz{A_A+~jjv<|9XlIlWM_sUX5NPJ#rql`kP_<mq4`K0>SpQUmV=H1s;NLROIZ~7h^J}DSk5bHM(pq$*rrlwzROCK!1XA&@a<j73h7QMgNXqVZ1o;o&I*y#U4(n%$|AoKg6@S0Cx+t~kO*sW}wS_)+`VuGx#VYlu99$~B8jrUrEAY_0;RPO=wM^T<k8cTaR>(W1DIk<Si~K8Qzf%prpSv*S{&IO1$(Zc>;P2}12kKNENV4|DeY*0Qnog)S0ypTIbAUi+MTWJL!GH4-d$oS;qa-6A7OCtBEcP3_;c$wM8}_Mt<w1ji_H~@j!(HtDqNC_8#x43&fXrZ&jJxfp)m0zF6f=vY1`d}b-hOqs;!Rw_w04hn-WjWJPMqR5>To7raKtkN6*z=}G{Y;*gQ>u-lur=Rdf9h1-ww^Da-At=uN-MLLm+>*wkQ_X?lly^>faK`nlW#e$k>d)Q??^{O}egvX{y6*PJ_Fn&e_e5>#jp;HiM|QE};#*dm4aure_SRml%}2nVx>AO3g$~ebdKFa;sy7#z3Kig}n;yL-@L5d=7k}D?BH-ypCJaX{R7ct*Bd?#lC?<Kqyez-dSz^=7(tCQs1Q1#A!Z=XGiIfYB7DICVn|lm(UP);3T|OO`pctg^_=!6|?P_ye~Ndc$bI*>v5CQ3>k`mwzyoge@_ePv2LyR?OPDz6r%(TAs&qXf&mOAOj(`ny;GoToR~vc=UN3+t?067s>s1Rc4!*LGog~c!hy1Zon#Ja%oyiG<cp)q9xOlT2}!(WN%Z~6KGy?xx$D$yN4m=cvPq&`Fcp)9-xLn?<2p5<c-BIJ;T=C=A4*wEp?#P`ep<(8pZ?w!=pk+_BF*s3ZQN}Do)5nOl^4h=s`y2brJ(brQ`+uftOqy#17ieK(zm<1=iC$^L3FKoxPgZ|Mmv|kxChP~!!j63Wzd6XT-(#X^|erN<hNLxT*w1j;3908`!)I;<2Z{9ox4e;R+2RtI`*=el}LNnm%kEGVU)s>kmRypMMm0*7XmqG2)oofEO^Q770X%a)jwdiMDwnpow~B7u~NjO$WH`|;Q9|!4t&d<0ILQ#v5d#dy6mXCh~^nB&We3=UjOW2{gbY#r~2_>R<-<icYwv4fm<|{Tzx@?Vziz4lU{82k&Cml7u}!MYeFGYi^~SHKT!<=%<FCg>$el1!Q3o09R(g8cM9%?)9$tuw0mm-!Rq%*|3in9U62Rb#!=0GmPR3EOWvuU{mE0Sw+E--IQy%;5E)56x4h8(GIlj}6F1+JcNXY9*;)AW@IqXmXr{SLl}}|SuiX$}0Oja;k`2rxJChtV7l2Parl-H~`$#m@<m53ePZYMYm)thf^V>N`e4r_UxSZpttUmX0<t-H3RKAtjN~*!Qm?#{&=8(d7E^(WmnHk>ZRnd<9r0w2{U-TO~x_zT8-kY}DRA&xwzklG5D%i2k5)k>q3p=?l_$Fyq>3}|_t!!GkX1uboq`vQ~_Kd-_nO(Y;8&>pw{0Lmm(WDo4#gOm;Fk)Nc--f=p7;|m4)ZP;#%mM2@OD7Irs)I6cgU`kZB`r?_>npWV>FA<~G=eLK5E&CuFx_J!(inUM$2{*wX7)WsjyR1hk**TR(b@fFimZbDAsXbzSUSF-;*17{Y$Q`YIli_9&{OUnw3VS*OFXXy*TA(`w%=P#lhu*<%1D-<*sM<OxgqtnX=MXYnddZ?F<0+Nq>BnDR!QC2Emf+!<(cN}3&HmYA%AT6@UEZTHE87N5Bv5@{Cq`%z=Vmov<o8YV(_nhh0hMT<$`vGV24-2bAtdTfWD;~^{PI@E8On1-e5$KT}$8-wSXZ3%GvOEwlyJ=!>S|hq=CuY!%2}(pqLgB&kzP+pj_Jpji?&~*OV>h9ExoF&|M-{3wjFe|I-th^IcXUk&>6Z{MWMI6`BCT#ehKYwnmV7$!YO7vIng?uki|Lo<)+wbhb-)xS=bHV9P{lqT}9hYY)|$!HFM^Xeh)MhH>%&WrAY3G#JON?X!)8qLBVDy2WVJTte<Cmns=iU1Lo?zzCM5htw1him0zG3Qz*oF)dH5&cAk>iM%_2MUz+fr32BlW8M`9e`#ge!F;w})b2>{bT2mWzo6k@Oi7s8eO4q(aYiRU@tfWMbD6}46|o#7*0tu>=@qrHXv=~$2o>jf-Z8~f43xLj+Mi&^>4Y&7BPBj0{z3S`2<T}SV7XTN);Wt>td^3BN-P}5hfE%(nr`x4Dfei8Tz-%<sh@@9m>Xr>$)>}&nA)UVxp0_0j8m)LMpocth4Doo1VTFa$j~FAWhA?q4CTUeTS{DPlJC8fkz+Jwe65WuGPM3O1Gyo+3<<QDYVy_1Q~=T!x$ILq5lzTD`*)xuv7{v39FmaU^K*2*6e_Z_`no2!IGnl=HAtQWoqDn-!2sCrPM-+fhJ&dC3k=6oyuz$>4UMzph{B7LEFOi?phNF4aY@~>^>bA2T2#^_jx(N3e*Qse6>NY6k*9^6h6_xmkVR+(P9dIMiYoU(EXZsG+MZixREMn!=Xdsj8|{=sl?e3*BZPJ#MINs9o%|c9Q&zXI5IY!{w&sIWN1#PT$K9A=h<!cZ9knD-lN7-_SLM+==0z}x7+06DvoPU8tkPL4&<*_#hyPs;dL=5lO#}3V&H^&=C4(j$s^8acV=%?i4UyyZ`?s~h11X`lI8j|30H6|s<?UprBFsSGl-okN#`L3f0HbC)^iGyWZHA}aNfC2v%#avYZBA+`Yq2bK2i1d&N6yu1abNr6ujOH?JXHY=6zt)%md0{9@%sej_+4sF*LqICT}Ur_%AoXj;o9A~;KQ=3@9~?o2YO-|8WsArH|=2%XeyRcvNQou*^j*dHTcKTf~F$jSV>GzSn;q(euUYEIn_OS(JX+MnX`~E1t3ggF1CqVK<!G^8V|e(21mhDLv|6mYg8-4@9`~uO&^1{f<0Kc8-rao?XB4}IRE@Ey!da8Mw7E<@xIP!mKz~>(eY9x{sI2FAqBKC54d}*gHCf7V7m~KBWkj2#Gt0;Hl%W-oaD0d6j~6pD5d<}0uJg2Ql#Dk=FM4p97^V4){dV^8~pzxZf97DIX`g+`iFeCd9agM^L5$Kj59X)g45)@rR@oH24!ov1)h|#K97glyG>$+m8)efYFy(4K_7$gfjbHLz6BjuNs<_lV+jHvSEM%yQ&d|p1&BWwQUBsS5qlD5Q2VYytsfK2Yu@t(4FyJjdg60f)y9c8Z#M>gyIe*PLRQs)gsxc>&<sw5S$_!^(JpiW(2fXYb=wps6c2js7q-zXCu*;63d^n2e?a|>SnsoRD`T4U&hjqx?u2Z{EgV~DrmHd#=dxtl1d`k~IRZevnS1;oN(BZqUMGd5MAov5d!G3x9Xb+ey`)>sN*`+Bj+L#bb6rdF&*m%%^M=Jm%eXi~rKds54r1V+EPs<Y;*^S>@6|a!X6+B?SPTJ`sTF4Y+@3_*&IH#UEAZPEom7R1e@?f31~|kbxKQusz|-V_J6FyVJX!XNt#CE}$2-A*PS~;}4o@)9A3sv`y(;vGmK?6Xhz;y2Uy!OWB}bAtgU$-;ndrv)=z=ZlaJC#uVXZ4}>k7_cd2u#@22P^GaehKsGXc)eRL#?-{l#b@H^ZqUJW6qiQRXulA?eLfhy>3xZ9K}T-X)enzr5c<&H^}@pfQq_`TfucM;m+P);y{rl$%MNRvjI3g;2QlqhJVJ0>-W2T#<vk@KkEfVrE9NWB~JI8V{8B6q!PHgFo-1<_9^iDRn_=TJ(&d*NlX606!(pB@rQ>HMy(|BO$vR2mtm7@22*=k}g*Qx}+NkAkgmk@h5hruB3ibp~!V@&$}2*Kv@VGWXuh2y#G^!wBO<}O9XSjhaxkpnGJ;FYAKhEs?25?6{P0U_R{(5J@4A-;79BxP{u#E)EdS~zG>h31*Z7U?Lax}^n-@xS6^zi|Iu?lUv2;GmMD!XW-<s8UhiuX6boh&+t!@Bz|ZY-_(pvp9Da^5HGNnthcB!I91fNkUWuJz%^?{?McZ^6V`k2<VfR73f-1)icQ2U*S8x)~KcSuRlJHWYEQ&YD(#;h4>KgU?<abCB8UsjIj{2gqZ&STW_oEbi)1T4lk~7nMR$|Cq_Yl+k6s}_~1cwOlNeuOeLxaPDH?ZL68}aDJpdUOX>dpofwK2)8*k%=vvXyV=9N`cXF%6P$+@AZpsty{z6aVEM8IGrt^qI*mp!9;~9i%QbqJM!j12uZq4o9xd<EFeXFh}4T#KknSa6qjEF$`6yOj--xks+pD{*6P3v~obVpl*>{6*!EY=zte=EplZEv;6z(-q~+?IVlzUG-f0OqsEyg)tnk4;f?-C5<(-)FvZdl9Hv+BmJ-5=L2Oi&ug-ogRix~bfECuL(3p95PrMd<vkD6~#;2@f#Y@@ghpAN3(9g2n_J9^eZ^g<Vq=B_Rg6zJ$?we$ngs@bDim1C-OC2#GwEw^GOO~_#5w>MHm}TtfU?(TIVf+;mWncSlA8%C`h60wskqrZ3Y;G?b16$UYC#>SRf$284+C>#wzou5@EF=GfkgcKcRr{W;<rAygbohOwK$7U&jHzv9qD2-$6u~6N@@ENE7YOPUve1L=D4E7naMe_GZJCW&SCyYZxdpz*v-q~bI`(AE-|SXtk_Joam(Zc1!NKu*RcPf`obj};7g=2;*8?OxxGcL-$QP?hprvYQ{^WDg_R*M(+~fez4m(G;+etyCsn(rC&;drd9;#L)Pingnsi|fv_l}Z;F6qpEe*Rv<DPDpDDg_-y4!pJ#&y_U)nd#~2F+f{MGN&ZP%W(rjWLhI)DJZGtMPY8hy+`Hj!(3Uld)&zfq0bgHh~e`T<xjft_P**6qt{Zfu~UZ%<G0#25Lu9v{#V`gc5v0`I300q%@#BzF4uivh+rhO0Ped4eBR%u^ME`-(+bQ&Igh+BX)KjbuQ32hb=x6AwP{cRnclL0k2ffHEVsG?IFK?bHGu7Xg0{qjc_Dg97_GliS3BXozrcSO-J*wQT0WI{bgwuS0?0JviIP>XtXPApSfv`*9z2<)cx=jEshbqm1CC)ZHnUg6daO=IIQnvdLn+aBKtzRqy}qTu+_*%f1{_2xMnVp0b0bH%X-=Di9C<*F3Se>=lC0?ApVpr$Aec-LF(4uArZ-0(6`ZQMH6)^B7$Bt*iPAeWTCzn~zLTVr^ZhiOce8rG+6<8YYB0=9oCJ0l7wptHJKIWsJY;&CK8tx+?~>gpB&t!5;2wZf{1{k3;-l9?kuebV)stW-TTHJMVg1uEBh4|Fdk1o>Fd7d0v{LFL1Gt5ENf3t4LXA#s;_hHJJkdvgE-2W)h*lrN%VWti#-Out+N?GNi3Vmsb3%e=upZ-YHL=9J11{<-IV9rx49u;*cS|}(YLLl!xOOHj0Jw*h2xT_#m$rP&mqtJ)KpydxnRo~2?o$->Ei!%XJHU)3=w(M@4)zr1!18JLfA-Fn3~d15e8Z<g#I=BeiBuhVQIX$Sy#rTJEYQJI%K_;rAUK(uJI*R7oPj-jghZ*iuElY@{@14JNeCc+p$-o0yhTuDd9D)|wzlWCwf`*U)q%#0Yh8N+*EJH#roGb)2e{fZpDZ@<KsnXw$CoVjpVFGJjM;;uQ#Vxivs90hDpkZ~#&QR8rhnJz0<;fQ6I<uRy9#DhVu;i1u3iPmf{U;_@EGu&TrIX6Z7@s%bVWWJu8^;HbHtxyAJK=5cS@*5_JwO?GH0o#2BTwQamob3fAJH+DH$e{qr5-}0wJZB7jM@<=1ORE-bZ!_^TSPpaGj)Fq3nE>aOWl5Uaz2)VBeK;ToPQ=m@R~+Yzef>2E8Nt#2P@q2Fe`B95JxT3q}*{7H0D0vBo<dk?|^VizUtK>L}jh0gb!7CvJbpO0C?0-~J&0t1ZjX7B`Ty1GSNdbifY!h>L<mB0E71O*|6fHT;6Lu#UuHX|Z8_BADip@LEDc(!1mP#5^T1>bxO9tWVE>Ay`3UAZf0Y*CN1jpo#nA`yf=26=Kvf1+eE2m^m8+6^kfHxK1c)5@VnfAGSRcvkJU8CB<=d+AxR7WS}EM2AY=qcjlsMS{}Nf0D-B69=^V#_Hy$>=v^@34UHe>L$`~Fnj}#AL{j<#%Du+@ty!MlU0k6FD+Hpl5XJa61@fV5sJ2-UcQJ!%t*?p$<a}pYn`7}DvjH8@IzI86S`)s9HO9<G-;)L^>V9327xCo#tQ;9~2hb9RYdVPeF4+9m7A|nRh^an}D-nVAs8MYpo`dSev{{r-Sw0(uPwU_-fn3x8AeGT%l^9A0nb%fJ7_>$V=>XkIV3TuqvTw=tH@ooq62qtdcS`#<d<t=*K~?LT-f5@KpsdiX&gfmM9Q<JY{<fY03%liL?>%m@bv8Zm92-8@QC86R_)7qUkxZx=9DN^U6&C3Ma2K+#0&v;v?{yWt2nm_1vlzB2`7!7HD(HEqb*G`_+aDQJ^b+QUTs!&|005lH%vU*uq)U9SmWm{vl77>g;`o<_gcrYJ`EL*HkHoM#Xq_jJpGid6+X3xr4SrDQi_D?04jgW)d%JR7HL>H@3#Q>vUZbU5io&CTm(!n5j^SIFu5XbwI0>9Q7r>vx(o6+KcMayz+QIcA#Qds~V2*Z;n3w^GLuKH^q!!k}mA+xDySZ9OtOvaW9$qXoAM_tVS(DBHbxy$Jubb}NYFu_Jg9DbTib#ktSVi8H%|G@p7CaEFm-?@%+(eQ8xB<ivlo0;b?IJ&{^NL+~gKbFIvtyCl08EXn#<{B;41c^mEN2vfy+16^>e55Bc|R}k&T3z=a!Ac9rp+g4aNbJP;;-Zx9$yb9n=M|poDOD^sGO%rz2h0j$QXaCb%D<@!Oia@l!DQ}OkpRj-`Y+>x7J-I<)Xla%eHs<vr>tir*HTKXx)^*qSuSL%Ld#V-+Bw?3loR$s*zQC98TBxwq#Jq%g&(+Pp1>^yk+sX`*}eY9iY9fWM<j#btuA?Ca-iBvANTROd;lH7(d^1*CuTZh}Sj~Cx+EOTB0$kwSdKejA$|_alOgF6Vl;b`K*4_tUp*amMrKILBp$z%Nfq?fcqF&l)G-CI+!RGUVZN(USCnT?=mq#o=Aqs_;L@P>mlBz66@&r=fh5-(Pp<}YKR<6mBPEWkwSngVf2Zh%YAo!|11<;QVk10ODkDD6tS2x&<V*i34FlN98Go-MZ5ISmVuA?-$3y|zoP?dfsu#wXR<HqJ@_miC&x--?{4O6ZPIL*z&#0kJl=#$qmG=Z#wOzkY-^0ZVX5daw0wFCd^`VQ)lxiggveN?gdxu&Ix|99GTcMN`IakQFNhuV?P)}OsO(}FWJHeHSbR!IQ-~DsfHxF-@lU5WehGOthh3&2sm(JdXKuYVgCv6*89zkiT<BxB!I2D-LVT<pjV96a@v;)9bT0;T1&70)1J6_$$#dvk$x74cHS<~hnYw`bP5OMhj2Y8PSU!{+ZJEi7KGG$CzZ3+Tc~_t7R}oHr8dqIfZWD<wYlYtC2K8q8jubjw@G^j6rpqpA%<#LwMXVOmo-ewke+!6Kq<7E%0#Nns)wWQaGe)P~_NOv(1y8ariR0`gYdeo0ck+W5%dEP2Eea}LKzAZZ(H}062b(z#(q{FSs^Fv7pCzdMSeL?7YTSV?OeN>%UErZLY~8sE9ycSIkRpJ7t>~_Q<w7FRnpv>7{?r!X1bV6IDv&^3eqbO14Iy1bC-&sRSn)E*g@;<|%JysY8N?NXo`Z2Nr|{pfLulXK4PSp0BDVl#HWPctjCs@xBVyUBd4k++@v%O(kf{ao$F4pT+1#vDEHx;gs9HsZ%h(?aQ)G^?CtsOVJXe~hqgv<dg$Z*`*TUaDNSTRYvIJi5w*dC;CzO;Dla#QT3YamHs!;YoB<%fRc2Uh@EBQmtw93Xr(`0*X@9wR3(&<kimb2Dzod$xZ!T7n($kS9Qt?yMHlArFNEmv_y@uRYeBu)H{n<noqosk=--5;#t&=Ht5alvShL1!q&NYl2bkO?bwFneB6?;dYw@ohYB;+!pUoPf)VNAcK$f+IbJ*r6~Khfu{y=~v^n<D-21{_%+bTf70XLDm9EwszFjIw~VbBS8q82UZccfK})kwEfhI=~=8fQ#mR^8T&+CHkh>4v!?o@PUyi!^m$-Wpl`&%XcmO^Ahm}m#`4l@0`?Wu@8dU{d;#cT2q0ArOiOUNa$K!K-d3p&&Maikc~d}|QkV;{9TrjDi}NP#9nzw?J9FUBe4e-`3<}@C8X{+TF>tZ&+kg(AO`o@$4v255;DynyHZJKR2x+HsPz|$GY!F5ivyUt=#f{`lG~rK7X(3kC&|+4N1t)N-{EHIyfl-_ccHdwg3~&?1MXd1`y9vWngmE#E(Y+zaA|mb2RsCiQ@D)pIc{qV#ESt2+v}^LHJWIx6G(YmbA_H69O??c>>1gz$&*@fe(_C~3CBXCv36iya=Gmm}DOGcMWbp+mz8TYr0~x-18Iz3KJvQ#lk3j>d7vI!^ei$w$<+b&I*^}ofc1*AwWeyG+C&*}Q?VY*!f&xj;J;#0a(w(9HxG>S+kP7;x>AiDRZv|U5Um!es;$}pXCCrQd1+R@B@^#FxZ(PqLP}{Y}li_m$!|BD1w?*$8KJ@e_<SEmKDwMX^F)w=@e({pT?Tis%^N4qoKb5|1q4fh14vB#$crOIt?d_2@qJ2Fkhy3Z@AWM0l=E!4-Ebk8QqI(X3;5eNkSZ4Ic)IT<*9z_+r)s71!g(79h+6OSnPpTL{U=i8O3SU^)N<XQEf^`uM@x*FpeBzouh(R~N(5NW*uZTUBTYT|N5cKdF6nK1}1mj?Aele`gdT^OeV`!>W!|?=aJ{7v()9UTDY4axo3aUgr3mGDC?wER{vPqJ&M;z#)?d?o$_g8iHqc-oelNwoMtZPb$@&kB11O|CXbA+nJN~(lfbb5|o&rTvXG)nM%;w$aN<N78q^fy|@l*8t%<)sNkHOZ)n!ngZlz!j)BI>FJFro=U!2gN@RuO%(5s;-t$Z^m4;-|eYM2xy{HWax78v5VGg^^6Mh3UAw~=ixI|^;kknry!rJKZPdxU|Wn(1tig~S-JDs5p+!W@7s9oeG&%=P>ZaCl;R!<K*r{g*mRZN(IlYf*vKEp`;_?uxBEqP(!j?65AiYaa|-E6i9FtqdT?VfaXOD3d1))GLsRy7fV}QBiN)%kHx}*~twzcN*umOBR?0rXHut=8a>$loU2@44A1XDFs(re1sTSznCYfpkntVY8nPbGFJK{{od@t`0w=*kWuc%fQOTQ2wb<pLhdXEG-SQTCzQNPob9-7(kO=SDj0DA_1R)ypuGQ)sh!(v<8dg48uAm;=VNVGr)<f{-f^oO1j@TgnOsxa{!Y*o^uLt}iRo*w&F;Hnb+^*77Ve;8o|FaTc<4A4|ouXKOs9eBYcDc{3<)0(`T1a5CjmYJHCCY~~Hvy`B6=#`6_H8QlS+54nDc+d(5`QZ8*Qk|TFfu_`v-wWLPu7)znBfEu9+`){=?Z|T7<5G09MzW)7tZp2~i*rdEaeF4Mupnio{a&0mY%YJ`N3^IudT%Rhxt2kg#18d43k7uh+UF_!deb1n<sg!jTApZH_cxj>^(l!>X(C`}pY3f3gBMAmB^|t3s&tuoPqS;^4{5pb5fc1c8|Bs9sbofv+@@U%`pqO$v-DS}LJF(|92};YX_1VkZ}%!mbLuwXUQ;>yl7eZ;2NDDhtv{%VHIjqaU6EQ~Eo_iuaKxDg#aEQDyzEPtAlBo+-m&vG6GC<ypHk1qCithFAjGUV&&49@@&bn%St%Z~LWijRD#ocgPh>lB>6h1ndAO~aV5Q?(6UkEEfL7!G1$M*RISX^(Xi-FLc0?&3R<zM!6d^<h2(nXT)sirjoNO6Xo~6ia6<<53u=|Y4PFE^Kd7`Rr!~=ZuSk%lo#5NA2AfAAHKt^N!7p86jq3@=cI$_1(it2-6%P19JSTMxO6K2yGT8DeT$E&Z?#?e&J*#*&9jBUNv;Qa?1`nK9ALM4_a;{~dHHI5z9|B1Z@*?3faCkK;mQ!VVVcRtd=86*!XbqI7}>-BJQviGKYs<Oe1tGF*?-#2w@OyJG)7;`9N@cH@HJxOXNdlCF4sWJqFovFi27h;Kk9^C-2UF7C9o=c4N#O3R>LC2>L-I6;kWS>~>yglV`k}`;3ujnqdrzc)$?V1m7G?}tNU4IwNrU;CIQcGjmcs@AM)me``_zXYw$gy6@i|#2_99zyTG*azUhv&*Wtrd%$@Sj97?sQxM;=#2Vc%F|5;$m+>99xpRyOZR3+<BG>p8mo+&T42J!=47E1v`oY<0wORPvnAhx9ikp8mr?b&BAtbX^T9!MUqwn|GgV+@o#>;CGsqTsD{$9y3*oBA<HMCj+Mc%fZq};bfMswUzdvi1`ysf!<XxcT;xFGy)Mj+10(VUs?(X4Bc}X_CpGUJIU^}NhL8pl*~vImunk>%qkS2!qCG`d7I$tM7LPcdm92i+3x*I0MlaD>>YAhRz}UhD&hartHfLN3yPN?js>+XY+arJ&gt84^a(Tgpt_23h7PN+Zk)?SK(p+btT4aVm@XZAUI3Yge{0knuP{@JK=!bZcP@bHWrXkR*Zd)84%@28T7MR$xTJefxXP%I4u$a;V*lWcZlQ=o>uG_w;Km$*$SLoigFh1j43g#SMipSb)p2w<#xpJ-}GPA|brY_&_)cxKEhrnW`>DZ~c@<rLC#~wKx@dUmb;ucw33OP8)c0wL`*C*us2sLFtz|pW8b3aZEl&w;U8IdXApzF6Fi@w$@`URJnfet9{-oo6Eah-h;lpadxCAmQ-3?)fE+==;QV9)!Ss%#)^7c^&ZAfpwCMk;Qo@&xe-<*pf)hpKVv1a?6@@Egui1PHf3)+m;WHj>&g)EByotPKXZ;23Bvknm6Td~q+z!12eZ_|>%CypH4)QPmd_=s^J_fE^019-VL(sT~wgq*J7WcAgnT&tsVruW4q2Lh|ffZ4-)H0ou8bE-r<Y^eKpvmiqmDjlDreW^WR$tu>DM(sP*~sC)4TP*{N3@@6$_X+L|P$Dzrjv#F9^zN@P+q)~m$K}z#Dg?gKr5Ag$?VEgDXa4-*d7Z}6;ONz$mD=T46HvlH5XZhNKtU!NK4IW7HsL+&9241~l&-9o=C2ek-0w}7!%`}w5Q_2Q=!{i!5pFX{h%cffT|9g`;Joi6pH^lS|{eZ~94Be$t#Yco!Nl*8CJ-8_{e&{g8L+aJ++pJknis^xZwP=>Mjy$fFEvcPc=*x0Seeby$wSPnhN9oW4SqfwOV-{a|&_yVpf!h%I=N?T0{nf~t)3mUTe3qxWIvtD>#xqntxXyq1G+$=DG^un<f*Z23Zi)gH_G7zmWjY505hxjh__TZ^=oh*io7`Y!yT~VlFc(9eD5L7hk>y25YT{5QEp}-oLT;)F0C1mo_Dvu(?eD&x1vSf|0$8XIFyC+jj2z`bi2HaP^6fpN$=V;Nw#P_TtF>EoN~V(!x^uV>(S8EXN&=fXG>+I*!2}|VAp5U%k!;+Jjbk4xz~g1o%?=6Fv3mDGqphvNHi#U(V^qW{jh-Wj0itp&R?RP_$6rkVB(--5I$HKH1F~StV4rm};p7N%a|x#&vFqmKj8cxTfkKM~)yW1T$UM1(lh(sGlDrkPJQGY~mFc<q(2w1@z5)U`$NN87K3ZbiB|9!{U<T23Ct@aJB4IG0e&fye%@lQ0VsCAIkln_}8EF+ZPKs+!(s^A$jd6&p5b89WI}__qy4&F_R3g!giws)tZW)8w9Ajrz5_m!K<}O}DB>#&=4hq4m*rFtF<yOcU?3Q$VVI1?EQcuA*&0wXK^!sT;M^eA1tvcTyNvu_QZg1We-n+qgkM|$;03|T+<h?ekF+QJ}MTFRl{{~KiGycvQh^TovL2hz26!4FnjQ8@t99h|Io<~Ya4y^&!lYyOtAV|b<Y=S5VD*{&vU(nz7`A%M~;`DBWDi?8S>V4*o2cuk}9FD~OFLg8!!*HyK>Bf{tDK2l^!iZBj6Dnoi-7H7157$gWb;p{-jT7t<@q7Gv7@Zlaowwwkxsh0S!b#T|n#T#;YrC{q9J-<_Ve_)?A|gCkc(q+GnL-WfZRt$@F#|96t45J*;eiwB$BxN33@L#pRP5vsC13SHv>I1U^k*##OPFj=MVR9}uWW=4YcTUvWDMMNlZ{WhCc;lT9bPn-nt2xtn}XRCuk}mHoim3_sg=R%HU_60-mhLuRN4hy!<Ya+7ChcXDw@w9qZk8m=iS%!3^T~?<<m7KD6v3qRZUvGGDY)JI14+}qaiw*-1^4tmkShkyV(;<kLi!;*6`Ggx|^j|eQm1JCkb~`(4XnfVF9uOC8R)Ca5K{({wnAFW^w|G__R}Nxp$g0p0Wjazkg>+xDaT1NU?&j%j(VOi5`07jA45r&_v^vY}Ui$A?IL;3zzpWjCXZB<Z87UBK{4NseGuLf1^j|<cwaH*qpg-mHiOOzrJ?z6Y}qMin<U+ZiM6CfdZ#TGsSFO2u+Usa^32a@h^vhusCdxu9xKh68@cD9yl5|7mhCe4yJZKmGE!*xrw)7thvdI#>3las-dIjj~oj9^JeiZzX%35#WU}mA&wM0@HPh20PDkC7ppuEmE7|)IG`pZZj3}OCBN+t;<ss4%6mPC_M$<xXlL5_B5l&Pu<RbVCNCew?-zNvGAhlc3(Oh^c0<|;{6}a>V}&2z<0Aoa-r&*T*Y2Ks{*sffo#Q_^qdp?B!xa1kK<2gWQ;R@0ZMJ_AHH@{bPGV1-ACQu!vvJg_wk-krgVeZl4x$$qQ2vOcP`wGn1Dh+WZv6a4W+C@5orriTZwQ)g50d}Pjt;DwMvZ_nLdoFA<%nM6ji56dENwB`<G8DjytiOb@?GiBvlt*SB_=@N4?DXNC>Q!i&ZJ2~%rsrc_uKJ8O`AcTwsloleYaxIv#B7(1az;6cv1x?6yk(SVDs<W5>G`+fwI?D8M!5tl?!DSmX)N^JKLbesyzDtxtpvS=p!(BvMe^?$$G{sRhk@5$|{&%=78C^oVXL{gnUs5x`dr{5!VlTSiU+gNFxcDfaUOmNP2?5ca(DfJ&>HZUw(v0!D>_`6_O(~Y(?-NN55D(@Lni7VErwDd!)KlHqs3OJ$}m|RrXvWcy-T|SHVr&2XA393Vk$7&d;|CN93Kq1>2``B@2LmzA;Qfw0hLd$V_NmftSQUq?g^DLx$@e!?|oioZFhnDJi4O5hV&Ynp<)Y5;P4olx}g_#;hhs;OZL5H(BvI_Sk&Zde9MjCtYaMxd&W7L4;gfv9|>Y+4BPJ;CbnhTt=`^#j-f>UX)gHSse$>=T$^}z=w_<hoPhSe8@7BnI$0+HC*pQ1=o`3Ar~?-oh8AIC!yXOc=g1^z`qLc2XUOLp}47tYK2c5jP+|Z^-;HECy?-jdZHbMYI~Bx%ZY#o=N{7TAFHl?G4`okh4mNl0A%FPb`RaeAgW0%BgySyiYSK6aa+=5Qv`^GcmWu$qux@3)(3=k_J#sw>a1|qq;1tzIZ2Dsi)~*5quhf^D<xyk=16leB^?rD(an=K8eC==Ds+Dq+M3r6uWG*m>cxJ3i&oC)D8;RkBaHyAo|j0#EOIcPBG>P7stOBvei#+jHufNE)-AAR4m<n{<p`Z?%j#bsyI*8TBzN)_A0xmoqRXDxR|T>SzAJC__+g+Q%awA%cEmAw4U52IO~E*tB1Dj;w2}$ThPM!v-36i&0B4pGIlJYiUY{-wHks=S4`+DG{l_A8@q|mGrHy#;AR{-IMSN|~ibnozLYr>)Fb8PMgx)u9X0?yOGSbQhDbwJbOlDsLfd^7iwmgM5=Dq{o<>S5G2Z{KODVbdnko-jh08Py6S<Q(3Df+V@Vt{_3A>ZrMzc!zzuoMM|p7+x@wrAe2a7aM}?mfVZvcZA<n-0o<6t>BP=*L=^*azA$Kzc|>z(u7ynq%Z<Qs|h>U!_9}DO3nt87EhhmVxr&(&-s^6+Wj@#O7IO7`VzGjMatQ24Mj!mVqd+>A7C@bHzg08QNilMit9LNHA`&P!t?)`{>D9y5Udktp#tQzt{;YLZ8JM4N22Oh<t2KwQ1=XWwUNiE1eS*(MxNRClS#|fqeQ?ih9<ZH_k^^Z54E%8*{<A+l9~J{VH|mT&ID<z?P7v#4Cnf^a!Qyka=q?#{?rp<m`!Mg#Z*dl1hh(;Y9>p8Ir51{m3Q%)=_~gBt#kW>)YtfzI@&s|Mx<0MAFhpeE+1Sbe0qy=MkdLOmF;_B~llmlZ}YH{nC(eR4<drYNO%!IfpR5g~V8f<YXekg_J%1_Luem!p&n`ItE!V+HCYV)tT&Dh<9<?fZjaK`2J@K`?SZSd-E~4RaAG@X#9&_MErP-N<_?urbA>KQ(xQWk)G>O98^4sYUC89EhkL{W9o#wwrS%%F87z|X>b&{5(fO5ir$&=R=~F67{V;7rx}g+OgCKZ!-EBHQp7ysdn{WzT^IC~YGjt1Ztml0RQV?#xm14A2zrW3|J})=&%n;9#N$y&YbX16CEX@BwU0#vJu$@Y2@gW5zo5DYAn4#9eZq&7c#q3FSMreKSK3o#t5ho0q*tFU{Zmg-4Uqbti5r|Csing^*qKh*2O7jKeDWr;5_p*%Ne1dQ#(mP4(G#7tUv!2C$P*+SMDECOtDDvmK)&e52m)aU31a%dG3OQ`QwW_FcPrvy52XFj65Hce6h>&;R@v~)D?m%yP$GbvPUO~s>N;vPG4jT1$ystT$+G!?w5-4Th1j4#Eo}vaG@GrsaRxnKW(jbQGmC)usVG<0G#wP{A2(Ny;5~QOKco`CMxt-Xk0W@^pbmlK{(oCjpf16=Q~$)<MKbvCaGaJ@S0Mgw`)@W!wq@w|<FU9=g(eaI*^J|tm@Jxx?@q0S`)(fB+H?Y000~I;?vj>BM64F6XcJ9D2eg<a7E?j%@hn~W(_(NvkOMkov@)X|VRIe<wN~Zx28woFq4XM@*l7Og_U0eI(m(r1j0+hA>MR%rc%Vo?XwHHcIm{X9@MFX@dCVT^wA?FV&p<74O^ZJ`6r5LB@+1`Ez3Ppcj6H2tUAUR`HuR{3MOhPea`{gRu8%b|7yq9!N^*7hILN&R>cNsip4e@$3qx+O&TK`$4H3w~o6`*vGAAD>7)FL1--{dGG^wl)_ASIz3c1{0NMS+x3^h_|oBmm8-yfx$`=Ue0g@`XTcm7~;MDm8Mb_wPCiJKRm>1qsURChEAGdV+Gin}PM6n2B){u)ae+@Pl3CJAB6M2ujMTel6z1C@@;d|PvTmK(R#uB@N05YiGbIsMNM6mtEeT0cWeTuk)Qke6g01u&GGB(B;izgb;jydX-Kzb?PttYg0*R_lWb`*F2(`U0ufof-~^FAvY5`H4=RE}H(!H89xxliW3qxX$#};YyGI1&m!g^U2ZSjz}Fl(l|s%oM>3lHo9mLtjOF+;zI(8wR<5lD<!7_St}UH>xZXKrP-n*35s+xG=k5DZ8|w^81QG`qqq`CswQ(-&<t@G`B)i(v!Z_jLZ@{d#q?nHAcNpbah@BRa`q7)Nx?n=V%@O0;dq-wQt$zW6vp7~;}s1d?zplK4EN!VL{O1Qu1nXa>^9F<ahRNV%Vj=ho+_u-T9AH;BOi+5ULa}AGJE=e2Xl|OGZMpuNwN%e+IrVu!vf5fh+kR%4_zLcnZ<0UB{vubK<P##0bp6?*h~YsKK*i%I}?vlu@MJO1*W|E@FB#p3CLR!P*<gzO~)V6rfS^|+9}KoZqDreP6in#FJ2012rnmZ2JV#}y|(I7CuhF#Aae)+Dsos91K3#uPLt9LkG0og&5u+!t`Nf)a30-{5I=b;DYv)v{MrRT+;QB^WVy_6-1BK)4Sh^Hxv(R<<{hS7<1$p4I#Y1_4m2L=9|~thWH1i`!^|?M-3@=+<&qY7V`JFq16SIBz}hb>tni9OZCMg3_-i$wSN?7R$5@xsXjo*|3rqn|b)S{1O^Kur>-klAMk&0+co9$O#azUosZFIM`-9aEi|-HB&tZ(9^}>zZpt$CDCkUCHeASr|ihX%QLq&c4J&<A!)tzMwyu1@reF5$fOYR=z1{ZGXELU0afL072<dwKwPVe7QC>;wVqn^=KQxTRA13~oi{dtvry~mKyAsn-nWOJF#9JI_5=db67!j6-H&RuI`a8VTncR^X98Ae4`YWrm?iZ3P6zs(1{%@4sea&<@=%xrJ>qt9b%ODnjtjkBh-<5ZdTL?p`EO{!VjL=E`?YcZ#D{WBe+V2K4*3V^{k@i)Z+N<uHCYxlK!)v*OmZnY(1NO&&ej2OlV#rpl~*}*ts89We4rKQ`!mnm0;-3y9?XE)S4nrDs*%&{VPANrK|RwrGf<F4bVC<IuNC8WuhVG$lkv$LH=Y?=-6EtIA4ssKcx6<-I(zLr@<s%anAZ!2K?8F5WPk>~f4gSG`A*FE}`*RC9VkvJWPa{&{TuE!T|Im)qT7z$_u5e?8jagnnAfQGOay%gO4;uige3=U`mL|xBKHX;kHg^4LX=4zxc?Y)zsfB+m2aIu+!R@LoD<RRrL{Cv4JX<J)GH)_?G&}tY%hmubv0tq1YC(|uRqYtGI4)RY{i|Dg8Azv7U3#0H=sfMfK6D1|>n@}o1kUzx81QxrzL*<)4$4k00lc~A_QdI$nx`PYV>hs;;jQvlmhej|cz;U8SWM&tVH=QlQmI&+pUlvBP>HrR1vGemj1btudOZ{BzQ^>*K@Ukl4C%_+BETxqIRpaq78GmE9{K#mCxnA)4o%x3S&5#mvo!tx(Thy3|T;)F%0^y0EFS<K+)y@<N$wyRMrV0z=rQjzEp|i+j9+bjICQw67u6jsrg7hW%m%Rl8o>YckinZehG-eV%v9!=B^5C0^qmri$^duE0-jsMs0#8_8h<FNS>q>tGZ0b$nYh_~t*D*Xc3g(O*?1LEywGee1-jbo%3a>%xC)H%VaG<uVce92^IbL^jTU@v6;tN&-y$5t2R%@g9?utdS_-RJbfoTz1%5`NrEo&icUpTJk^f-N`Dl2l7V4iqIzi>`R&KNKi5(Kmd$~myGvG$|CQXyeU|15m<hw$B)WJG}=og{<b_ZXqIi=~WG!VKpT)s`KU{{eG~vg@lH7-v1IYdeAWY*#H_R%(~#)N1HJMoOg{wWOeGn|o8KoS<Gxm28j@+@3#14z2dy#um?T%xV5f|4N!cxQ``y(Qy=mEs#ejTbrWT5k61$?JV-mv@QjYq1*22gijJMTB47mtM>|Nc}gt%uxEbYKCQH^G~?7jp1_svIwuYhMF_B+EqQclJjh7I6RY<b1yN5u%W@G}g`!NC3Y_RNM0jK4s7!pq=nXUcHv#p8*yeURH{>Z!BJmUU?kx|L&=oj7im95Er0i-1TS`|X&~N%9j<rwIzjSfW^P}gN+_IGa-vr-y>4rJ6lS7Y9iv5(&*dU#$b+OdZIyIYljYENoZ&84Z6k#8(QkHc-7vBz_C_e66lXe;d#qeXkzI$UeUy|-h5OlT`M|zKL#B|b(U_*M5qwU>AQSOMyA;%9-cvJ<*^Pd{DGzPcMwcAIYTV&o}D!w9z0Nrmg!NY&bY>Ss3jcP-77*vuG!+=Wy)W?SSDHvPQi!5~@M7!6zAyQZ~>zeidjs~=PgLPlZPabb#E~#`r4_Nw3V2yPiU9Hy0p@XNr$dfXZ06o!bsE4P>_zc68$rE6g^rcC+U(1gXQ4R63*<_uSYx>wDTuG5LfP63B`pa${8)5srslryo5(g$O0FBLb%LdhICyB>?+y=u-H>eWp#+YkRq&&6S*m$|X<9yJpQ}LW+J)3T+F@d>{`04iQ*Fn(xq5ukOZ1-}Y9gdem3)<=dFdx9MQ(NuJ3PJsT*G~dMRn)cT<S7YYzaO{YWD;r5&xOVru*$Ucz*1(#D5;t7(|y-Vwj*0YC)7A`biEo!ZTfAzhgw`D?t{P|%_Xu@D(=G$dIJAWTqP?T<SMF)>Gg31^LHb(R#87Sp^7cXXY*7vHvL0%`gJP%F}JR8kj0uQRK8mgx7HH`vDT38cK@bp#Hj?a4Q0HC<Db+guz+sHOfNp|B2Zm{>3);E3L;*xgd#!jB_|K=A&UbMvmsUN>eXzMp?&icx00a(LK#v*8b+x*Fod&+MOlT>kO9Api{we|D79-c&J-u`imG=vh`3#v6$}|`^fkt0sHdNQ*%<MZYDrLsMhciAv)F2#QxZ-}tc`HAS26a;VDR>zGh!R2E4oi|xxjBG1u6x@8eq%rw4L^A*U<}`Osb6UPjiweQccL$S7Ao`0^Rdku&-oJp#uqDo>P97!-qmDJ$eHk$skLWSN0r%hhSOnm1-d!WPhD<^B!cbt^odb;5>4Yauj08PZ%_;$Hhu_WSsy*0za<O-b%1+0EwvH;R|3f`#+eNMdnM~j8!#Llb?jf@=HcNktnJvz?3{a^kAP0$7ud%BkaVp<=tL~4<8XN1K9KsCk_6tJ22$wg;N8DvGmPf0CF$Gyp@>``xC6#i#MU^<b~)Em;##tB6tJRsIM1w<R1`Z!q`Ap;hCg1APgV}hnFSpLDYwqh679g>J4sW%`+}f0rhYAgI{MC&7lwj0fJ}o{sPNFfsCz=4*&N_zl3CnVM94lT01bV?2PTpv}@6;oKN$-OSqqAOC9XiD2P3Rj!!P3LQspjqE$$q4@64JZ%!A8&p8c8oFF%wgGdrgO)@x<VqtiZYf>SQ$WKcMN^sYV#zyf32r@bsK6KpmfWM(=8Q7jWwHy|hme-LM$q^BvB-dQL#z3G@dz848(1z@aHK|ZhEQoMp9O?P(Ip%-$I3JhIF;K-y1uX+2JIn+%X4TuidChfttc$08%fe$Y2z+C#ZUK}Rub=Rgtd*js$`|8j-U0eH`&UV>?}f)bn(GLiS-sK9)mEoqh}L{`{5Y|^uCJ<!!E4ckbud$ccuPsYBQ0|r*`-S7*t7Lpg!C&_>zlYx#;%Qr^qm+qfkUEtQPHudP7fW}I!^sdFCoP$WV2BMrt?iwR%~k+B$z;={{1bgl>wv9U+H{vd0@+RpR}K4Z{=S3Bwph3J?qQ5L#9u1<GSL3Gs{?9mk4~uw|<zAk*iPocKCB8WTN8^+DHkRN`((+g2<VoWz6{9YhTOI%!JcdnLS{m5cNqAhhiiKq0xs8DUBC33)qPZ+O+>>2~fpD!ZVY5d<olMAHp9gnf`43mFhOgJBS*dQ{i&?gNq?VXuwax$rh|<x^}u=o=CWJWy~aJ0<;q(x;tGG(t|+hU{Pp1pbMT+h{8!)N&)<84&*q$fu32I6u&)r_r?^~%AAc0vw1r4S^VCy@#xOXdU^j{H_QRP)*j<n^x*1f7<~F;_$pUB)0$nFsg#MN^VEI|xs-M{5%8bbC791KPa8DgiGk<aw6%%{`DPouh{YoB_X7Bg;VIwvA#O^t;SO=jo6=R`_n1V|@1a<?@9|m0HNu5SMe6TeQDekQk-~nEulMfAakAUS?;%0P?|Ca#!pJ!6P+S7WH`L5017c)m&zf7{Zg_8-{r`CYSs5tNQuM(U1cjOs56N2zrH;bf=`JK<MEDReoEO<W4}_49NW*PFnD*Via3oI6#nfB)%42=(yUPco!J-e%RNVQ*2O`Q$w(H4sxE(Xo$OcQxw~=n7zMrhz^dg?qRO;8&=(YXtllGzamXY{s{{$hsB?PNd$B(ma<zhYE$g_&G&LAhND_4EUV&!K8M0e0yYR0*p+Nw6cQqZDMR`F{HQxeoFP3*rXy9io@rFNfeQ{^+_3E@nXdX~5SY=W<M13?&yG^yI69SGetDrH2-&BKnI;;oRHjd7%hSYTpw1iwqJ*1+{)08)O2w4fXY;SSchHH=1~QH3-=4O=q984iTq3A~}*`TGn8Wscl#rS<(k2ku>@z_WfQ<JqgBErsjH#)<e6R>x@IjwqZ`&9^*={9K(`p)%ShMThULM29S8l!<ya6oQ1nK-i4$>nsTti=B|UcQ-vp7FEWSS4D^^cA~`XG4&6ik>H;n%d(G7s;2Rs*J(Dvvsn!*YXp&u)zLFCiFagC7pq%n0pMG<4Fqy<Zh|ry#C(F+aoMRQ5UghAa9T#MDzz6E614t#eA<Sc%^oKLcSf($x11dFx?-8flF7`7%IAqd`F`6JkkY>dV0K#X%?jgBfTJ+P9_HNCfqv3#7lt6eobpE4YBg4QM;DJGSW%D=+^s6eGsX#``lT(9LP*xU()Bow5cBRo=xooS6fdwLjf+JfuII+gxlu66MPh(5)Nt$`-X9F@KU(LF1r0(ni8xE85+;dLooNOHuuiqwaeX%kVq#L=(CHWta)8O)`;ke}zCFMUpjD)Az>ai~k=f8g^9j?<_W+8W2UxENoUInAk&iHH>|xuko7>1ufr1?MP+UGT#%Nxdi)8ub^mO7M8^j;5N{nTX<{x(JK9`9S8th)uNuTsigTon_A~8baO-eG5d(FQljm+QF_R+ZdJQ}$~5BDl@gO6YsWB<ITXWj&L43c}aD7QZ&vsBAxE-mJogTV_~Lq#QYM2CQWXf{0H8Vz)6R|pT|qL5zwi2y8diyZ>N6FT!N-8^pInQ-ZbZX3jqAd;+dj6hEC9v&*ewTZz(DotjCE{%$xN(F5OF*B(CM8T9AvO(<f-waol(xbeZ^J^Hr6b<7}igs7DJbuh+j<@_6x}{|a-gaOdLfj@E;^$k&kiW5)<W;#1;68)Ook`CDwqn=}G8+vLaFUa{rTI1N`{z(_4f*J4Z1evW;z}5jY1=yGy8PTIC`b`k!ftsdD|=a!S#NtUz@#;q3uAAwOh3SS&Atja4Gkh3&1~J64#1JrF=X&7Q1Az)E5KVYp3gdkPkCg4Q=v@@lbu2NgUx~N&EN6R%uG;L!;WW>9@#o9MYbb#1s6mFj;}Z?hRjl1eMFtKE9O~+o(hnJ;zFs(+(RGP+J{9k?Ag2RU~eC7A4mGUHdpE!UG0#002+T^%@XXDro$LfrxA;p+zGSV6l*J(zC^jRGn*8e3Wz=t1M$^Cd@^l3kc~ctSSgs?<CEt37z$44dCtMUhr4{{3cJuE1()$C64tNagTV+iwPYj`+rEcDVCCXQ{t;>5{BOuBI^@ep|08wxddjBJ@sd2ALPSgWnSdPCaBx!;@`xW;Av5gOfFQ^LEqy}|&+i5^=*m~Dj2cqaZm)}H{{&g|jiH+cf!LFqnN9|+ks1~ejF)cpjVX@ose2OqfKT;ZJe6b(P1}0Loa6|jp1Ic97ET4`ng0!HuXIV^dMfG<$oDoTFOjIc%-qPK@P?n7D`@yE^?T&-4P>O2(8t)@oNdjVs@DWKP<IhlyVJgMlMu)?xIUdcI%Mqy!HW1jW<O-vml>;AFUJN)dQk?a3!xS#SiSDIPv^R$C}GdY-n=D;J(O&9K3IFJ8Ube<4XrKy#kYVS^k&WhvhB+s36-AY&2-xI5Ks;?W&t!rRZ&LpiSoKmRm;@o&D<b>fEC71T5c{gz;`?-63HC(#VL-4Kot10<-L73*S{i3SpoCmQaFO!k%I^ZPXJGq?S4)$m@2#^3k1awr%TEz68DCP&bNeWZr4&SnBu^Vr%<iovS-igO?SC3I@Z8lx&ED7ix4K~6CI)v^({v?L)A|&GDIf`CAtEXdl;eQDlFTamlC8DAO0k#CdBm0y;+K?v4IoQAS8;Te*#DxO8z?CZ&bIq^mJwi)S)mq1E?bHe3AtKvK_S$LfcCFgTstGh8i>R2OAdG(V_D#O53Qp|L)Wwh`>mTs?z%pvE}gUnw1xH&9<c$5R{XJKrWYdD}lNs)u;(UKjObAgrJ9`(c+w93u1Bva^ovV^=)Qptkr;qge8*qlUzVIdH20`KiIP!N8zW<tan~_Xl;6qV5phF{s=QN*nPv1QjQ1YL<CN3d6CNPn44;xHQ38X2>`U^N-JYeB&}?5^(Pr1p+A$XUHVdo=cJu1zR`_~wiGkuXh|-bpTzmX3bF^^b&8Z%ZckePghi7l@;g6LKE0T0q;pTfnCnBLp(q$~y7H8-k}WD+nCtZH24x}4^>lsYkfgy}SFg~0fjGEZ?#=u$NeMl`Q*^D`IM&}G*KDuvo~wyM?B`7ZOvVM*3o}cxHzCwb4x^FQ4i|abRS}FNVv`+t97ucAtm^+)KfWC;dwF0qkL#=nQcZXXpN&YYj?7Z&Dn=^J=(gb)oBzdvJ`0fcIPbg&abrRntYdetgxDC>v5n!h-jbv;mu)QWF}$(b;>(T&W`3he3{Ffd%Y}^><i8Stl!Ixi><EB~rU`SCL>x@EiChpjwn!XvB|*UwM`N@Y*PNqIqq6lHd~k9%ipZriL&y{5v}T!$r#UL#!deeVjCRa&;6}&^7TXp(hX`ux1e@d`B}w-bl&#(V`8)+)<T6;nu|2grj>ZM-PRn8T?BfhAe=~uM#UKKXDwj>03aIkMjWgP%YPOymalgyzuxSnP_*u}&8|v7RM>Z&nJuL2$3W`y{eVPu?@el@V)bKJFcTeH3M~s^~2=E$0oR)bZZ0&_~`&H3d_HTOh6oS;3K>f3~cJJEe2+F35*Xf|_+bW9C5z5eGb>MJGJBB04W@sfmD0{8#;w2;V6Dmk(1o3AWNLPvS?xoZ$8pN1zuOB3#p3lGiRgZlJM=?g62&xrlOM_eJOEm0|kfY$6vzbdP15yBCXvMb$Dlz3TM(>P_LyTj|;W9EvH$dNDuE(p}h^j^Wa6I}DpJYSzlAu!~;)|+7Rw~=85M(p!X5_&4T@YH#C6CbR8MRmO;`Zx*e@V#aW<`4F&c-Snh0F0bKXyj}16gI9Mn?qAR8Xy$&tJIzd(kf`=rqtu`nBP_erYudQFgZA=LZGMbpGp<mg5=F`0^xUC{|kKxq!`@Ie(<v^aU;$b{M#-DbFKza%uPsr+UcRf3Y-JNzBZDOU0v4P(p<zBiIKS#R6(<7ps~b24J@2gz)h99uuQ)ziCQN?O_vRCeR$KZY9{wo@+82N{juJnQ2H6pm0qOTTlFmB|;JI5&YqwyQ{&5NS^%<QI+(At46hCSw0)8972HE9h}JTnxaX5Ghjc2#P&xE5($M9bnuJA0cR0obCaf0>=g$(6!RQ`f)|+rL>x|LJPIG(@^&fzwEaKx&CdTQ?HUjp<}8pYop2%w_(sk6r`)YH`_r#Si}dR^66liY*yffCHM#rcL-<BU=r1kb_hTj!UZU64PgAS7V$^N~d=*h1Ha~EdQTbq(G5P62e$eh%^NN2dS`7-~%2qaUXcg<r4jgMT8C~A=23}8Be`YvBndiJF{)Xn`W=$w{uDxeU5{x3{k}pIW(?kAP=H<cJ>FJNo^kE4!lFX^YqV#M9^Pcv|$}Qfcnay>t<8(=|oLl6lMylY2BS+Tc6L_7)+sQeB&!bE$@?jIWR$AR}Uff-=mRda(UbdfIT1*-%r=;>F_^OC@qTui2Y#DAPah2bh8d=OBsmnOXu>h7sp#%AJ>^^VY<PIzh3p<OdhMB0THQjHuQ3D`^mJI7DK8kudpU9jv9Z}0?GX;ui%R;m#^A<l_*l*(!j&3xF0Pw~=&!1@h3QDHRB~?X(GSi50H%bU&s(ZM=GLe6Ya5ezr5R88zW7VYKR&V3!VG&cOT%b_e)xh7B&$Z6bWG6NqUOhtitHu4B0NDUi+q6by0LX`{R8e@|8*fwe)efZy((ze23}-cH=u_lbGt?h7{n?~-;72Xl9pY*JhteSRJX_JOBbHhcRnO(a0$)3WE%3|H!PGud<IOr7+Ij0gtYXG@{bZhWnGMs(EBo%wjQtR@7tN*~72h<4_iP90#XRSY{GC;s=s^klg~332AZ+jsu1H9zfS%fRp{D5}4t`AH;CR{?I~)3?%n?Hai14Th33?Myk2%vt$SZ%vWYm(BD{<|g6cdu3_o#LTlVFKQ7UYi<OMG-9JiJM?k3aJ0wTcp|bwRq$RrlS>(X_Paq?cm;6&B1bYk_P`zlTdb4?y3uyPWcHlM1c_s&e=cS_&<r;7koUAnyd#vF9K;T+S<l$A}_dRU#bD^STZ^?&$eXY$z$wRJfsmC-!da=y!;aPL^0VydOt9O5bvR@CY~Dd3FV5C(yIf0o2!g?$b;yq0~!?SXlE$b*0<;MH&Vc$vl8+u_L%sq-d!VCj<^DCJD4Hy7$t^0w5TF;sOqsT1Ua6J&fOToGE}X*V;=8CAfs5M%`kTic0u~{l}mh5gk$~STmsOtLR`~e1c74rCasDAQTBxk8O=CRV@}cRzgnGjT$Q*n6IZK8toAi3z6@f7cn)fzJOX@JedW3TvizLea4p0nMQ<s=u;I9eu&R;5ez^X0+ne9ZcM#HyJ+S0Uy%NO?%{wVWV~<>ZdF%0(OzhB;WCjKtu68|{R?<UU0idDw+GOhoNo%$R&PWE8_D^0p>#s$sj9O#y#lQULPi6h#SFR#=sTbZ?F+kEN?3CF^;_OXzVK)PBA(&r0dH5uy~+K4&*@5r6dCQSu;)I1x#2cvS_+J<GshKDIwwqnos0%MnmYWMbgX3FSJ&)4|8dN^`PtDu5yrRF4<V8^{1*DnTQ8?Rn{c`y_x8QduA@6a<!v3OS=^xklp^wpy7gm%<6h`*znwtgT=jCgbusPnJ4)fC0Xr-tKD)NeaMoF~Us-x}r4Oq5N>e$2{;-qy1c{L1j`pc!#mjy#BtV4Db4_p)Kr4+v<RJPYIn8X8O<8vaEdf<ak2aFJlKw_4I8DGNX3msI8~t%d-Y0t<rX<fN{-1Jdq^d6P%H4z-o+JF<D0gY=h*_p+zs3iE^|`geDH}V^UB!>Z*xBX%aczzlX%i_VatQnF^n#|y+5c=8<Hhf!W*hLXU%-jqfy|eu?SAFSx5y2$Z$o&SS4jA+7@glfqUNde-jFPurrm(Dv;me)e_oDT-3;~#n!anH4_Z?fKf_4?kTr@0L!pa1oc=^0+4nWYK3*RYW-Q>0hSB8OgOdFA#OlYeB^k^#>VL#y!ui<r2BaqsvR3(evbXYC%0bo`<Lk9iDIf_a_F6;UPRyMs2XiU_aL3K$?fXD5!>fkJ4DBjQ=jDOcFM}xmLJl_OIC#2$HL6`rVbN{Q$S=NxQb96a9=AKz`Q(3i61+ZecqhG+3(a?Xu!y7c>>}d5A?qtDtF6mbx3P<gVTmDeZjh;3d9nr6MlzGs_v#Gi1#c%6+5>zaO9=&bIV~!oryNj>!%QO=f{ipb+X@3T*B-Uj9+=7mW(^?fm6;d0iWY|=P8i;{;5d#5%Ek*cRK7~n*GTgdEv!7zfk|OJy<9>MUhu~hs1s-$64mBuO0HTA$mv$9XpZ!xe`&vK*_;lAn2#4(4E}nSj8PZ<@iP3Ru5IQeQeW6b^nx)+ZZUgXz_cGmvZL4y(oVYbV*OD?Ee6BjH?DFNMWFEU&=oQuy9AA{AN-Qo9Czd;;0WPzg%AKZmrS^l4+%Y~)Qhu%!|!<V77&V|*u)?{6{ylE5Ew;VHFWk5t~jH!zx4+tjKE_P(lPHOmYaSo7{DwQM&M#BaK@*2K>!X_0SUqE_EUhA8F*789-ui8k8YrCes)X(hej46R!Uk+;J*=oB-x6F4*)>a<?BB&)@4rQka~s}q2`UE5xGnD3ed@g<>Sg2^LGPdRpvo-X|oRZ!da_WKNQgz(!rWloc$!#0l*ix-<c=lx450rJ_Wc}_XY^Z=e&FOj$^;MgfkJh0Oa{zn!SE$#Ua=^8-@NVUC9%ezO~LsC)E6j2y8(btp#p600pZGedXnUxj(VA)lAO+k>;T=7_yR1{Z^=}W5&FUc%wU^|2aO5KsfDKT?p07<*?|7p|-(O80DnOv7hn*{>-gJKJUQU00DlrM{XdKgtRhc7Q&1C8_orA&e<ZqB7dJ(vw(2t(@aAX4z6Wy${UbrFUGpwDmT3b;4U#@Gs6P7ag;!s3n5?ZjAszLVsqTX@fq2|FHdQKfQCqyPT_A=&`_`K9}xr3EN&~3XxuW%n%P}4hTITfpk(J3MYia0gTM$;99pUNrBq&@Z2-a}gB)Im$joORY^rd33?!{CZD^cial<pn>TX(940+Sj3+R-{VBYWN-G$*Cv8z;UVY|Sy83r9p8qk_gp%-?D7X!5Nak7U}U||f>Bz(ws<O&NXMWk6t6lML?*@0`ikB@ppa)vrIy=pF<pFyiRVYx!s-lqGM2jwE0J#+G_9UA>5^BGun`#wf_bfaoyb$O~0nN3-fUS4EoQ_&iTCB6vi@;X;Y8@e3u??JZeOQTHK!KlT?pEfsf^j7yS7^AiaUG6zQ!YgrCCgS3F$Ym}`u(R8LuT9SfD$qfe<zU*jlnOqa<4u2N6S#+<BOjj4>`n6~r?P%{;%~hMCIOoE))2LxG{7+2|N8D_eeiX5+2ped__vt4A^L2`;6w3_I#~!b2TzZ*!6IAHOu1O@4awW(;qC`XN}Gg`G*-AjY1Kos14Ph2BzUZP@IZ(8sRBMt-a0TDU^C4|x)bhhgc&|EU{XIM(4z^6l54544108yr$4wNmf(Lmy-mxEFTfNB040TpRq(8-pK+wvWj9j4m!>6sFYWg}bO8Jwf(x|(w|4_c1|(x7kK$n00Siac;u@!h5~OT(IaF}agx9AurY4yA`7|a6=V^k5{Dg%&TZ`MJAVBrv0?jWuqe|IO@nR5{OOb1_6Wo*lb~>ahU~f7w48t%0z2hPpkWq2sc_6KC{HtMuRVEf>k}0K>QWCjygCOc?C0GKE0Gt4z0B_m8vbQh<FiPIY!=Q$WMiq=nre#$v&D6r1>)D@06J~;j%6lx*e-9l%A}^B5Y`JwUv-EWB`FqLkZMU_$d`~x-if}H($xt$PtbbD0ZkNs(lkTY8(9>D87#uh|dP=sJ*uD8Wn`U<Fd*~nc^mR*bcHOzI?z1)$NQzG8+~)K1UKIFoi3h2GdG{#H(gx%HFRebY!&PyRGkKt7cQ%&IpoQoaen?E-z50%nYjH<}NzKz~Pbm^r;Y76>ksw(>Gze@Dl%|n1QqwH|Nn2maW9n1En^<v|NlaiUaI6JfXD@LuYxixd>_9Wvdllnl>yM%;OAiBCyBMAHy&LEAFeC_o03|D0k7<|;yX2R4X$(%Bdvd2bA8d2IXdc%{vt*|D@m(LTaX^Luw4qU9oA^n3T5cuRiv~Qd5dbzyZr0;MkV3Q{Yk>Ee?okk=Lp2ac2;G2}v$|XkQ5@Z@$=Xm9Za7PVQ*l&L(uP8{P@JgZpadr)4@{_IQMF`tsn=FU)bGU9@-m-LEG43mHf=bqz@fD=Q$ajfNm51i;?3y$3(X`Eza?`L1Gaw@kMu1bik^V(!(S+hAlJ$Af6O})H@OM?o{#ctGgjkQ%yVWJ{(GTqCw_v)nA+MeD9e=>%g8O|{eR-dOl_R(x-sSyIhFBk7d(O{SeJ2abQiKP8g^CRe%wqK$V9~@Q;>1qE|&}EdL0mQ)M?*YSzvlP_yV?)(Se#mO<%Li#*TfzsrL6X<UFZr|1|kWOCQsl`dO>H<l&3i=?mB^>ob7Smv`A96^u%Timan*qew|>!(b336q6675|Km=QzWOrK8^EI0Jhp;u92qUg&A<dN5EImC--5p9{My`qkJO-hr9c{#vm`EOTRHaSW%m%3Fe9k+s5U+Ik6l1;ozI$s3sx+d$Hv!q!^jOA|zU$7C?zDAeY;Z+R~Yh8ilp(<NB*(lI_fh^Jis{`$7U4UI^@`QgyujP}s^0Y_xWuG=L~m0A*VyK^pv2h;_N>x)RnSpVoPe3SUY-$9m43?I|0a?k$Z#-C-m@3Orr3*nc5Mq7xj^N3;C2!{<IZzd^=^3<XoWyYHc{J6YEgA`#^Zy85>EN|h6pT(s;ynU0ZeqS<8@5<NYB5EUY{Hcu3O81BGRzw@H`nLtT5UJ3*wvvkK_%a{Hi!46(bq8dawq$TIsf>S!0L;Ruwd51tW9E>5)AkI5I&T1%~+91_1Q)yiM-1fuxJDjCAoW*3YW|aVrc^N`<^tRuz=FqL!q<$+L;q1SC*ne$iU<oDK`&C#nCL&aY-PvO$U04mDiwfaRJJbgB5$1i?V*k}{SYlCpD}j5OstC(yE{ts8m{(&T2uZHlP{>&8yWm6&YJBO0$!0hXGg8Z%iPankTRT#p$Gj&Z<`2_{BJt%e7J}`B>%;1q!Rj<D`*;wRK5+f*gCcprKp^y1`~yOJ<V$w{0~9UF@f{(Z`P;7*hq;V^m*CpaCyq=!nXCydQ`EH$9hpd>AQ--~3L|zMu<TG=)Y|^LizxJkn_#t}wtL}fy7jpp-nTFH?m&@4ylw^v;FR+F4T+%#>$O#~o<ra=(3C7H+MisY66;jL7~Z_EWg5BUls*lO@itjAIKNO+P^suTrJ1wmlEr$^#S&8$-Mp}>7i-5-6s*op+qFn|I%GIi_arKj^cHs9kNP6!j$I@ZovEYO9lhq*|CQo1s=(J~VD@n}((;bnc<r^k#REF*Kw!)~i!PIl4&UD(Sc-<~=LQZ5O%>c8k$JL;EJ-j5eQwgH?8!{@*6R7bvZSR18fb_Y1p`NzMQuFr?^3*enAV0T=7F*#P1sWDq;iH>>&!!^Fb^-7uqwJEeEPCAROsvXw#BMYF}ym!X@yyXKd;uZIC6H}t@81rCadY<o0m`v{Xrq<(1@n8?Q<F|fBNnbrPIaGpghmQgKIgupv69jD6Ib_>**K2P_ul%PN-YuN>Je=id$aXPtCa}WXVyIB;dsdHcqG2$S$?>M^3&;f$>lqo8~EuGbRxGkgCj1qtP3wYmoNJE<3BR5DyIK>Rgz^vuCP5@onM)fe&dMg>C%oL&osor*UU`X9FyveIUTNE8+^)XvH)UK=im^06?@YvkHmbB|8|yuGGjRRJe!!$_Nap&Gg?3hG`twdcpK`!Lc(+Y<)>z*Km$?KRnx<>O)md*Lec8b!;POSBk3*t|qa-71a1nnM|_f-pKeP3X%-L*g2HpB)$nU?kP*>1n*33R)a8X`)bDa3VXzUu9)iU)-aaYLK6xUs<uYBsU&wO+Jly2bm(|z!>=Q;55mKRpb@}=E7cW|T?Cuk>SAphxMF5@hX5YoC9+^3BQ`43XuN-bs6M+3<6~Xls6F2~4q_U;ND}x+5~oAHCUXRX`DGuZ6beM{dRy9b6NiKxH9+8U<pxAlKBzY+ev<8dw&ZnO(@JHS7p3%F&QkA(yz<R)x2+P@B{Y8G$k*`~;Yp82l!582KnhZ##u=urS;WN4y9{0$QA0+X-aBh5em|@4mzk{h)`%dd$rKBw?~nPQcY(h@#hQAis{{OE^9Vn6=)k6*E;Bq(ZHUBC?LJV&ZM*0$&{VU<%}-VoV|5Ma)r7?{#>4fS<((i8E71PLS)^+i<l855t83FXNg=BiXbtvMG6iRS7%NlMf_pFTbOaad=&|wr#v2mYmadm8BgV9(AxCxvH7|%u!m{%rccIA*rsaQ;gaJJjEKN4yoWN?B7Q8=_C_HrFQV${1(g&1AL#y!wAPZWq8Bgd%(rQ)C+-%f_A#1Qpx}^r0I23xl4`F4B<EOG~vc0_Da+D#q!^4OL)?haTerIlpBnnc-=--GJpSgvBL=xYsXHI%xcZYear?}UI+7U={bk8adUHL#HA0k;;8hB?scH0JG%p`0we2N7X`eLlY=Qa=T%-%JNhjkWe`~i=!+ndMYW+(oSZ<lu&g~Y&(pT!x%w*__gov?tvmXHY07X|Kw`DZ045mzjwgA`PBSpY?{uhmijgI2sP3!Osi%7PsSZOnpXGNnZ)3|2{2Vm9PAUrk9}6WGzpBanxkHYza$AH<C`0nc633d<e5t_qgzsnjTCxk^uy0nGd0yM^o8kWA`tE=$)28Vc)~qT@Yf;5p#4>D^_62TyV|2LZ+yHoa-12ZS;*EzbMBLm{_d&P|AzS%#B5Y>mqFK?!N%BbAJNvJ=>ip!N%j)XLFhYkKPIJ5U7=&{bew6Ii$Z9Dz!E{&&T!S2Q8)HWX{v)GWTQ_t^KJtGk2^+@uzMgQiB#UKDpgAR=}Il!6iv9WEkd4Dl|tJf0JdC_jLlSWCB7Re+UU>3TTyOvt+&-PG*M5kM9g2Y4@~LO^<XHf^&F_d$o<1}~~Y%L_P4Mhakyq|xP459goe4F<XIAh?i&0sP?V8a%e;i51s?ip8tEADM5h33f<EEaq&8c&vZF$PXY)a~AI`NC}C5lr+vM<et?J&CXGe?OY^9WyIo=QV5^>?Zn&0jcK$25*z7W@ZBa$Z+CP0{DEbZAx#%5<HwrJfyhWFDOe!vzV$9Bj+%{NLPDTinn)yjxTwNovs7-%j%nBn%5u%q540-_?rgCL<f<Hj+Org0OPW*>Vd>AnYhM{xs_qkwa{*pPZM(xnh!ti9uezdu3}`-e47Bv3(i-2W2ecYJZB(ML){to1tFsASFIQy)k6WsDy-lNkB&b>%5kylnQ97y$G47L4lN74ju6R&wv?RO%<kUi+ug`ARm#t;_&JW_pG^i#XHW;VIEuPL(`&q~Wi$Zckpq3^gfg~t$_d6X^NMIF|VaM<@G`8Oidbt1Ux7m;7$vWY8+t`yur@{US`y595q(uj%t431HBNrDi<1q_+GEZ4q%Yc*9v9bGW4F+8YQeld=XXLWQUG{pyg=@P>8H9cv;Tl=HhFio$=bpRrO9Tn@(QjK!z%bHLiM3qtS2+Vov!l)ZF&UeoDR8g!`2;zWm?@MJB715MXu`QbB+*f0Q^D=JKGOi)nrJ<|%Xw>E!jYV^eu3i8ddw_{2v19~G`SLj#VAQDQ(w9kGVrC42Kr&5{eCpJr{vpTf3b(ylPdACqezI5_*l^(_|RdTOJN}7u4YaPRW6u8$ytRH65#`_oFDTNXH9mH=%6=gl=PRd2Zi^L&Z>w^@XkT(Ikbi-KYLKD3=~(Il1d&ru%NhbD0XlEuGrVbu||Vuk&{P_&o3ls<3g`NOqNA84^BuCQTGd<hGri+y|wD7?-gt?^TJX8%zeDI>*9S+N^Z)tH4R!jj3zo9t$+kAx0W)Cttc$0=sYV3du0q}cpC;o?uiODDN>lQ+vuEUdEp7{JC71C1(X46GNL#`{K^JK1<z)3YNcu1JnUP!J(n&RHK$>m;pUE#;luI9-%or*LlP#9l-@>aAO|4);SIf0VV62iJvBFhqxUkZ-i&EQ$pN%BS?2LCLzJ^j&g{H<e^FV!aM5$#1kI)BnFEW$K;&N7IfPxpvhJCp>a{}T$3w_#2@q}|ELor)QZfN$Rn%FFG&stjY5-sX9VdQC_zZ*iS_mixJc5Rgkhl0isrIN{0xD)2Xi}QP?j0Tuu#;ivr5sQlx&sdCW5~pcKu7r{LTW3Len|x5yshM4qogo+^(ntD8TDICTlBbc(RTrzCvxJ^!(`_E!j95`Kw_GPBDE&6h^>AE^9*_yDHw?0Q+T8uKs)Anm~#$k>rI_ty+pSst0gJ9O_3VcU7n~|eD40Kvn5XOB*aEi6IWslIgAJ{(J4p+PITj$)FU&@>onPPLA#**Xaxcu3-$h77XK47VPU~gT?E$&4T*-7my>P0FIkqdOB+CkK9-R+B(&5-8OLWkobS1w<|hJ-N3-(&7&dO0_1kdAjf2+88)--F2(FO{v|wq@z;4~QAD`enf^m0U^=@hWwLPlZJxJV^Rn3AF(K7Dq4xW*iI5UEs0mKK(H0-mE`yQ{2m(3IGM%-qD&|A&BgxJ1VB-$ARtmscoMZ0Gz@|~hJwymyd%K`++o4sT^U4UmcggE=|v$G4=JY2H`^D;%jDoir+q02&p?b#lj*c}fKG3ryBjEiFI*I!uLv)rmSN{tyU8ICM~DZx$~oH$Z!dN)(DwEHR#>!|?JS}B*$D*^!ikQ#+Go5BDAyIJ+s4N{wVsoFO?P_&?jgvxJ#5M3h^**`nN!h%=j83q!i(-PBn>}7jgh|dNYGG9RS@`b>dQ=vz>4<Mbua;xJ9H=XW@c9iR0fPtJhTG&4zWplm;YiBdr1lT8uJr9v;wuu;M6jQ_|#8)ps@P3k9Sv{V%R@2!vhxqSRdqyqF%iojGooWHh>N3Cu4UaL~y9bx`%lG7|f*c^Gv+7b$Ftxsmx<3F^S8x89oRtNL=DYN6`MC&|D_FQ|*O)@1PJlOOLj*oX2ZInXtxAm3CRFu&@~;qdm1&axwBJsHGOJSnNQRqPGYLL}_Ly)HrTvJuZWp=qGCTLhFs%J4+Ztg7*pDqnPr`c7pbn~4NR5uzlRA{Y8QdFGsFd4Odk_`5pl^GV61kE;V|(No=0=cVif)p-uVVVYqaIC6dt3d_Kz1YN;CzgvbZe!=cTV9Tw9di7HsWe!xzT#jAq0s;<FXTp>@_n?b4E+I--tnLALUARrj34OQW#M_(*bFP6}1)?=CN9Sa$ZToG26WY8cbGoB@pwW{Q2hDZo*AMRM?Y(BABr-_O?Hz$h<~NQE335vO1=nJ2Yg3+ocn|mYJ=bFL=m;rRSU74?NdWDKE$TqjgOZ^3xEc2FZql!W{*M(5r?Uj+RtoP1MtiO{&V$vD>H8FnTb>xC(F0RVj$=R_pn5?j6IvTwNc?!@x^>60El0s2TLn#s6vJKRlHWd%@whvx*ps8f_jF<igmFiGvcix^$*B)j&_VE*nJ|6X4#&+YZ@C8+}wfaK@A1%tD$Eo?5(P`LjQN+jQ=&tBN#$@1&&NliAakgt|wk{t`lZk0QI7B#C;BqiB9=Gkw9ew0c$%|0$2WV^jHS7OiY_Zph{0K$EVa!>#7u{K>248&jg{Vwfq}f`pAQ`?la|xl2kQ1bx7k&>M#I3@?8$LZ|H(TqP-o7U~Akr94oO$Uhm~_45{qF$6D_OWaVjodSCBI4C<1jW`_ukqAVUQ$$4oKvFb#53GCJ65MTEwx9s8?Zn%m4ei-`_se<?GRc%uN|9Rb$Y)#$1ONaC6a;nxZ31ut=`OV?mMde{kY<_a(lhL20=ixQ0~{DQP!gMS@51?xMI4lUwT3JCDrXR8)Q0eHV+m2N|0fYc6wCFPKS+If(_53{VPN)9I_6iETx-zO&J2BZvtAmT*RvCntR#wuYJ3pY*mH+=$1WmeIWMeg6AGpGtm7L;x34&Rsxl*%4I5NjGL$)%mW<4)N$pd!K{!%nvi@LA&8N&s*iP?&ilRaA03<ousFOX_AbfNC5ZCmUuQ5e|I|YCa(av^s4Dy?<v1RXiEw3?KES|ZcuH6?8G=SU89yGw|Je-8Z`e>Su<>X}w;NJxOQc!~4P136&++&@~bk&2gcT)XjWf<*Q`NtftlLF<UOVX!18Ccm;k5(QXIxkS795~bkv|OwPoVU4+t1;_jzIgpJd+E;H@Pk8bmipN8FGEHQyZm+G<ycUtKyDfZqm=SYRX0ddJf2b*9~YMfLtQRD7IL^OjEfV&#l^w+K#U7sK%TAsl4%l0>ARC{)X}|0C(li{ZCg5^`FLR*z{UZ^Xx!RS41RN(`5c<OXWGUeaytkb1kBaz1fOp1x#4Aq&Gdb6p!S<{pw??H)rNv`FbhJdMrl(p+IaK8mr{=#9s@HnTr)EG72RQ|ZwI5pLia9X<z+WPqFckqtCJt|n%i}PgnOxSIhS&TJlk8TC+?Y4Yg2j9u)wMhEFSE5EVE!klzrJ^vy-?f7*NtK630m=JKzKd#qr_>9oHu(u~kH}SzuVOK4@sW)vSsA8FFAzEFgcTKGs&(N3}sv^S%0~hSW*#j`FY?2BH$d+2Cznj8ZTuXkk%d#ehMjdN>iSx(JCD8LAsq-$Xntsyc8iGN$P#+YUHg@AuRiJ%N<5*8It(mTc83t5PPZ<MOz^Y__(@O(vQtMGt!U&B*E@>MXQ~&BpLP$GGJ-ez^P{mZu+$B7T<Jyor{TkEBmsJCiZg5Z+b3`umV$mGS4=I^;Cfd^n?-Q&ZzPu-tO=?(Cg>qmMB^>&;Luzh!TmF2CkyBk0`A+T5!?%93icz72k?e9Zfi9ABSz@A$91=5J+BZn-X>=WS>r9-vI0tm~r?ws|7~LRrdQ@hNQ^#D-+Xt)I<iv+9`rIt=IsYk<7h+ub~B*tC0c{K~r7P958ZsS-znCn_%{Yu11%({ck1aKjrz+@>=@587^S=W**K-={qrbu9Iv^PgL4y85IWvx~kp-R@?TjQvtVgh)bSgleWs*NRY?3R^)XkU}3&I1<)55lo_j0umY167WdS1ouqZRHt<PoU)YDyEJj>Vb4u&Qu+f)5<J?Mq-4!ZC(fj<ZloVUx{uS96jEO2=QSB)hMV-tkmMo<xy*Zyy?F=6$tRl&)AUGIXO@mBq)a;?GNK;nR^?}vUj96e;UcqUU0XI>d^T&6rR6bKh~q>OCO{_mgoz2tp=%C@IOI?bRolprNH{n^WN6sH4U9A4Sbzb+aXO%g`t*b}bs|uoaz-S?N^T&Q3*2b9;cP^pG!=`|KoEkX!7SBWG&Gdb2Lm1;o*So;L(w7PPJ|H(R&?$(@+t<*4i1wt7>`{1fx!zw2hs6>B=)XT+q>Fada2FKtwGP;>o-+8XD+upWn9)>{b%ct0LBSHm;R#v)wtu=2@nEOOLR_Ya}T|$Gh9@C>|J%L`d#&A|1uk$G{)VCZ)4fb)=j@`Wu`;b`ituPS+p*j*JY2PV)dBqcRqHTxDh7<0u$L(Jeq39Oaim74J%ikrJz$X`LO8_QN}ItDz6SXX2#%*9oNmz{!Hz%hzq;-4d}`|f_hX2S-U<U%9rxyJ(4CGVH>WXyG&_=^wrg^s<uNIW4@U_KHQ9CGHefVpRQT$42q+fK2Vv&U3pOr4SDHwjtC*pE;|jVfz^|-GVM?jXXwbR%KNR;@qy8J{>xB+NiLO$28mJ^eg2O~eQcj)1Cm+0tx;fRGtXwWt5IY`v~e0nU|T0um;IT&Z<kJ`U1yv#3j-d9Adg)8X=<JB_3loqsm;yZPeRO`{Hyv*CXhqF)3;tX(FuxLdL(z#^rrpgh1}!n-gdGQck4d?pyts3<e^`8mr^V4d#3|5anS2n+@&Cr3l}b2P#iX(3T0A3fkFj^Ml(V}=$<P0bxcIoS`9Q66d+hZfg=HQ29kja)Kn^tsz6*SYI!(#u$U?q79bi|oQjfEEL2nn0|sP(BoxqRyH<DElzr2gkR&7?i?$FKrbr}Gz$fR_{CN8FRK}05r=#(Z>X{Fp`)Z)c^`LR90p}wki6RtQpOo8pXrq&NYv-?XxK(Al$&b_DN26TnG3CGP)hd(d$5sW^R%MIwj6!*q>uM7{xSc=nU6!ItubLWBP&0F$^u*a~m2lP-)G^lJNLV&9j-$*bwN01m61(TKtM9}3ElvD!SKa9&$R`N;p7@{Mr%md%F(W;kd3@SK!h?v|troX;-(fU6Y2pGApalR091e~QD)>ku2*IF$C6PEz1nNTJg8;1@ERKWffr1%S5OE@0EC>!Fh*WR^1x^4R8yYI(P?Q3XMT13A97kCm2AH5SP6Xt_v0R`AiDHzF3<gby0E!6{pw`xzC;$Nh1hANpkPZky*`o3@J@lRHFOsB5#Ls(vw6Qjcs?Lw({^^5ThV8-Zu`yd!RZn)l&tG%N9|x&Z&Zg~Le|z0ovVE8}opF;sY46=gA9bAB45KrZRU?Y-v(bLW%q&IiH6&N3x<Yo%PHs(|qSm(CS+`}AQR8Cp_of<#Y?QDG9*9yI4cxtKGhhaXbzG<bfC3pdRUgt#8I>a)G94TXjss=$ZkBO(YyM8d0{kn9ND$uy`Mt-Sl#{EcyV|09cjaV@MY0)t6Y<O$zGwZd>%Xz^EOF$lVWxP<rRa;B)(lzY!U01>gcK|zOp1u+KA9vJbxYDCJ*zEM8D_XsH@Tz@$~^n+MK8fB0n_xioSoV1+PcL|zaiJ3T;rw7N=f-Ns>fHAwPTywxK`)DU^tCN6BM-!TRzkrZb@npR)2k@CqdChK1B;bPfSNQt)kJUCD5#1tzxM*&C<*SR!iU^;xaLDIaz_N0y6<8)xuy@Q)VZX;&$<foXbG`L=z3gS!&}%PeWFA&(7}5TOTK<=i^r0yJvUZ+Ou(-O=6UVrXM84EZmGs&STtx%~+RXk%?Is42y>Ocp@lT$KHw>DzP%>ys1B+YW}n5oNG;&?%qzBHg2AC=DO?g`^}tNs<*31r-nNA?yT8+ELRhP#s<d}vQjZ1Dw_+2{=_HKyKKtI+_>Uu<BD^&ojbOXof)h&R?Kw85%dBBQ2-PW4~^vUfIuJ;^`z7I0q~f7QwsqRJdr>-WxBa_3hr#vHsPCRFMkvosAQ=FwP;&qMVv6F0CW!Im4GaC4-9Wjm<0bvZ_0a3yg-l}%F}@1tZyLJ0IiNX$X`=jtJ&+Ql%9BzMI(m}zb)YBfEHh%T5JKqO~e(VW-e35vrp)&AWZOqN$PfJAQLq3kqeRuCXsL-W4Clye|^C)=V~4A$GHNm(GTp#R8Bpx6gP9NZ~r|;#a;>6S6eyzoUBH<Be!)w^NgXw@VU5=*I0Jsf|~NU!+#d_knT@cZ=1xJjo@x6br79csJtsVWc6U}{Oy~{()Vm;le-bEqI&kQ!yDTdrW=m9{)n9uEuewCG2GtR>+K6}fr9Z2#0Fv+nYM`+7`;}=-jN?*;F_!=LPd~-9S;4+zs_rCDVs|~4Mt7z_9B}vPWHY^Qq02gKZs#R297{U5)eL61A<G?pf>qnds(T-EWr8moE)f7i@!XbYy1Md4b-d70Aa&e6ShwF+8=?py-MNaO~V>4bP|%cU~LM<^L&qcC`4?)hMr9-%Ck}#pIfPqaI7QX_fRBpM)BkpBsArgYE{|!t4of@lFQD0q=fyG-vZd_Ov^9Eeh<qx%v%Z^KyW_b^a`tocid$V)Nv<IodA%n?mwn)^%5sz0lHxAMau1L1IupZ0YkP`i-z9>ZaPNW#bcZ~9x9<+qgU2#Q|x;jr0^0}k&GsHND||l)xe~te!X<@A>zZ3EiufSQ`K7dik&^diW=cDe1~h%h@1KsY=sJ9asNcMT$7ZbW5Q*Un=e9JKfA{cK+cU9$`Eqyc`4Vs=^ltulL_B&OFyFtWkdlk^7TJ5;yzYw*3e)NXU>;8QP&;XLIf$0P*F$*4|WsIKQ+4nGRfnxjIxxTJIrSRExav4Jd<o9yuDYmg5hX?MYI|YNZbrbaSM<2qZ@!0QCYG9(-SR5d3=|GF`;@`3O>#u`1t0+`?jB9;)ZTyVr3OM;|5(|&Cf&Clb`-R;uOlAiN~+_6L;N+hYh+GHdsZVOfRdCzT?c;@Lz{xq!hGnkuFl4@&*6M;bYiNpl&t_ER~gexCU@jfqlvVe=C;$OV1&rni8~)35oD32@CL3Kq|V;AGTuBM8evOIz_=kwE(!^1k{M|Ae^3fP;l2hoIvbus`wfyoer#uSFnZx(Y(!}-X)=>S-SY%DL4U4vm}=cu#JHZUyE5D=B;Q}*hro2Jq32yklh>*zs3bTz<yD!=9h6$f8b8pW;?FeR9F$a7>r#~si>TeB(lR2usypYUX{5fPo(=Xl=n&O#G>R_w05S10SZ25xsbe42mq+>y5nI-)i8eBs2eSMW7`F+Wne8>nDHz`5Bb+pt^a%N@vf%w#z2(OBaA2l2CYxMYXGy~>bBt;4+*yr(?2aps*YyqqkLJ~J8z%&*u1KbrNs^`hx6;AMK<gMERFq-SY0K(`ukIFrH=ZG`Sx1yMQ|{zsHL2G;IXNHP%_jWat@#>I;|algaW!2=LD)MzHu=|v4yI?=8{po4oiPNTbXBEZc2+!0iUbgYnQoSNd=Ch!JZte<TOa1Ly*dSFLDUJf*gtg*~bHuKgDutWi>0@(pC--KDBm?G|rR^M1Kq$=@*3go1qoepNeMhJUW<DxLYo%w-|Yv7L8gcyJ!UZJ?dbOp74zW7)Cx4Vj>}*A+EY3@y+oA@4Ue~BQhauY{mVIVWr)ERy2-CZvUD)7_(}PgNR36r;!1we>n{HT;B;O32UDPC|a+V#0hk!F89oQjSKgT^J?c5%s+6p_&Q$QcfKH+>dRA-Fw;SAx$kd_{bmvJaVKEe{`G^xw0L%uZfdD44kt^G#rH;#j8XEy0?BcWOU~nTe>{jsH^qpvZ+=J%$h>PxIx$2cgap!PfC?|W--l%H%1@MGrDw0_Ml`@N<^%p@b9uAN9C~%&NLDc2nn^^U^q@8lPTt=3?I?lBVG*Muh!dzZk`Pp#@3wt*;CG4ZS|T{meu3oAq)=n(vwFTvo7hO#-Jh$`h-69#b%7YBk|*%NkRF3Y`9Cf~AV#4&6rs18afAdIPSD-Y&i4Y{b!aw|5sVYQSOX)cQoOn;)`ZL6%x3rOT=9?(4SaU@Yq;Hwdn8<%`C`F!@3ri!*p_=%4MXG@K6jalGTiV$*BtcW0qv!vIXn->VtL~Z*+#~^7p6*B9D}ywGG&@3wT+Rz8V_91%IHNGq&ObXx|aV7GDy6m@jypbgJg>WWt#CoTbT;e?&E=*^a%_}WMy+R5D&8ZO!aX(_RzR-a}`aSulC@Q()3kAvu0){J<x_M?{$PeO6dWVod?-xqY`FEgvLB)D;BYQ*Jz&9HJWm7nW!BL9b6zF+aF+Sl!RQA7k|4-b<Zf7FXl7KJTfC_^GlYCo^Y@BFQCvvfCqFJZG^jdI#057o9ua#v3vV-*tpMs>>i1#PP5D7LW_g0Oi#LZFd|NDQeu^p_t=6~FyA!5$2~X{h{Ec@3KAfsZ2#S^O9tLW8bn%OXP?0CGjyGZz*>mqsMe^3LR9o5WC{<$0~=rwTivuA`Cn&p7YVTiwcLBCFSsG4VpnTyYe(PWgE?OpY=^^d!4l7#;ONqoaGY7ks0pKXVFLxdx*sBb04)nrprG<X{A#7vYS6f>Bbec|^;XVdmgGj0GNK>LW(=Y~HS!RI4sqp&hd*``I@y?>{>{=L7%7y_$qi_s3Ehqw&!oXcah^|M1$2M!y1*-Z#cUT1=6vvzgf!0FVJdo6;*`9DYJ<762fbCwwLm2uZ8o8_fh*A486AKN->Y6Zczzm{0vJqSvx(MC=B_Nm+nh}D6S(tmBCbwud{9mK3NTXOWZy{pRFd)L<i$t<OfyR0MKKy>6VS39UjRWo$u$<D<?}dV1ClWG&yAw({aYroi<I3QL4wms2Z$EGVXA$PwNEA02K}J<&eT4z3l}$SkWz+NTIVKf!Pc02vl#e4L<$>Ns5Xq<9W<S+D6=Q4-n%z_^j!HxT2DFxksoC`gAXI@w`?15?MrVP(6w@J4NLTEN;5|lN+|*O)2Q~pV#|Xm7Eo6zYC~5<Mxy$3*%5Q%Iw#|0qG5N0k0_{hpeTX=B%s%SD+NuuF}^BNh!}5XKvSEm8sOLfOIu71Boy#6d3&6m`)m&>#-w*9^@QhUA177aY%H-Vg<1pev?Nr($tN3;yv+H+57ch=9_a>_#mrdFQ+ekisJc+c-Vt>K{bsRkENXNusl6`Uv1eQUum_{58~n2+6@MdGl!<b_e$iGzBSN$T<E9v6J$(@kxSNUr*$Ov-V5P5{0XT^6Yd>DoilBbumf-^pD5;HbEI&=IM+*Vo;OQ_@a`$&X=4~|m=h;9A1VH?MOMtnX9PTCK5WQEh!$ROgmDMwZ6b;Ppx!1fYw{`nt`uEP%%Gvn)C<ePo9nj=rc27G1uww;cMQt|=+!<Lu4XQAK>trUH?$-mYmLFZ+hQ82PHibMY<xJFsHIk8*Rj#0x)-_+#UsEn2!mRE}>9Idga%~v|wut_H?1sgyAarg4e+0M`G=ino5oj+wZ6KdtVMPQusu2)ITS~3Ti2eQ}FY#RvF@+|+s(!ktaE&TyOF#e%$vR7y<pv8`1bMobiONs1<K2DcQrk&b*utQ)*8^Bg^+YE~Lgbl(r4{Nk#{V0K_E>TeMm`eL)egNNYjWU%$68CzYU^uq@i+0Y2OQCM0551)%d0~xI<Cy!{32t#>tYd?49-Ka0R7x!jS*n%Mj6_zJ?k?tmdn_4r^TsHDW?KLmpErObzns^ZI-WC6wz3qE?WXFwgOuQ?k?#uw>eyvIcRhdelwdvJWx+@5ewUabUze#Y^t4YY9X1()5c1Q%xw7f8xFhK!0CHsr+>VKbZawtJusXe6(z7Aez(~$nyxKYZya}K&u-s6t~m!0fKlj4pt4oWfkjmS1UHsNxIqQ?RVid+He;7DAVq2=CkDVx(qD{CF`qO3%Q)5^MW&M%(316Er#SYHCx&W(9+ueuMj;0-ea;?X>JXx*`~sE#1#`}A#{?_N`718vZoEgG_ET^vIXGRQH{M>uO<l(rf%?VJb^qoD#&m%j6-UI+Aq-Wv{;4yLnUgMXVVIn@g<*2Y$@oe?IcPSN#FNIC9?U$EfuV@J#fXCo)(kLU19ss3<YFAygcvtY!GRk!{>hZEd97)0f(_xx+hsIBtq6`_Z#I^q(~bVTWHMc$4tl*pD?(5MkH5N7%mfb>4Tu&&70ttnW*~>pQ86-hMfY1x1qYlwNzm4`^0dp--$PiYerW3wn}O_YLrRj>Xp<232nx6Fwj1jgjW{HM^|Yj$39_{cB)I*wEIB`u8PX-QW#o*`7AeBh_B%DJoEr+RYcEnKm7G2UIZryD{h+pwF$Gmd2P?F^$T&U{zT{H`rscWJSs=eZ@G+!*4r7NfafjhM<+EZQ<JSMS-+~*@QLgSZ(@&3gFoixsHy^u`u3d~w&h;~~4^f%%0~(dz3n!xw(8i5)J~S&&VEQ0skr6jogwSV1lAswGD=i^4eLnx-x1j(!)_Qy9`lu^^)I!UT+#Gr}RRNh8^+$Ojww5L@M7-bYW|tAc&&?W*4`)sXK^7DoD}wxlSl&YR$Svg`z_+u&5AqxSkY1Dv4S{kp9yT)fX8-2@-TrVU@UZbrF8u`u{E`rt>jLo-Bui3(vMGW1kI%tThZn$-?Pcd*Fjc|V^LL(c66Fq$(p`{WJ_+c{3Ot0%9S1p;sk38w&2Oo*g(1ir5-iZO^EyHvA;emcT~}Bbz=rMC8?{r+KK8M#y;$rz#5`eR`G!1h9>%Z3S2!2CrGQh{oER0R4hu7=IKTVgNW>07@9Ys7ZznrQ(2j6Aqb!ZaM{u9n>zVeop;CZh1Iu*;Zv=#|0*B>3aZ~ox4J0Rx7~)(zszAeNz=|clQ9M9rwX`H~0RG)zL$LEEbAdf~!UVk!fjeqW9u!vafpXVT8mu`ypBpmNdN<s&()6Ne&RP7jhH2fw#M4ZmD!09@wp|^LJ`xxy&Nu6Gu`C4HQdQ7xx?^W$V-pd62Bb$A&-D@2)Lo;9Cg{+Z*0X`5r550iajPPJ)>LZxjUStmU@_@;o7TG{jZXkOY8<=8Tlrg9Z>pAtB3oDqUMQIHa4K<rzlpFc5lZZ!$UpW@m|SEXxA3NrnzWFA>kfWfm7M7qT^_0T=x`()lnZ@v2I53hS!HmjL}S{K=|-?Y9!#+{ak_^~PA&s!*3J|#AC#$G{i_0?%i!W02&Em^tzS8h+55#m>WckhQcj#ooV4S1BBh<nMHf{2G4z!@PbC98pAlOa^VLA=zNNs1NK<{W#k0vvOcefSa_sn_I1HXmOAQytZ#(<#eGcqAs|<O2vuFy7&$cy3uNP1H;Z;^J&KR<_td(36Tp7ot5*WIH8K}^&=?07p7--k=BaYkd^DTJa7b=WpD*weK)Om_R&+OehJ6nnb^}mRoK*fj@=5V%@66rbbj~f0GC}(uJN!Jd2%MtK4&OfRHP9ID?_^y<RyBakcW;bxJ<$K9!q0sioj_eH%<`UFtQm}_<$G}eM0nAe;0fCXEf^qDDTZJLxpB27l1aL41N$qAoovbbzQ>)m&J!+h3A8)d*C?B@%E`bX(Z9?$h#=-C)+BuM*PP+3c4<s3zy@_X}#Ae7ze^m7k#82a{FERe358DF(xnBcnqy@KWo54OpSI0N(U??x3;CbETKICq@I<EyXlYvHq{)yHE{1&OaCafy)60?b1SioK))<j}AN~e(mJfIc`4ME(BXvuQb@m!2i3vLvaWApB)taoG^b$^R_<}ZoB6IDC^vv|H5Xn<@O<k(7Pqx13DDo-kXuX|XMh70-O7#a^&FkNPQ;)Y#p*s!*MakWa#MT)FkdfSZ5WJH~>Y`)Xz>O-2sc%1ylwG@Eco_!X#7#h`W3smjsG>8)gg7Jx>W!2$!mJs~j*{}}(v|3F)H19!s*}soCWStCN#o(5Z)oB<L&sR_OjCqd`_(}*4r5CSe@mRn2d)Wu@e~P`oqPM392wSCIsDhPCnjL!-3O>Crb0gb7+V_r@d-<S&w5g~SuhhlJdtoQcI!3k_755Qt-W;hrg?s^g;0iC0EIje`%ZC)i5>W%3tmbbXhd`?O#Ho{)qXogRV&?(_2P%D+L|m>E9?2<Tg<>ETi$ADeQlak0lScjaM*N>{kukIs1;O?Kfgv--02tuX4M!DYd}VBXi!$~c5Lxo|ci@njMQ!tUY$qbi_)-BDSfHntW~;__^kihWG|>xNoK#KwO8kd%D$aV$wc7B$?-t4a8TJ?4jl|>hVp1<$hckp}a3)7cJ}@AD-<XpVYX0j*=_=ewP(<_z2@+5(Xq;Z842&!=U{Vg!gquYyOdT=JjWtEv@zpa*e$|1*Qt8K8!u$!6e3Q!!0OwI@<7+}30ef!>OAgo&Bk<oE04#XvCR*W462|F|l#V1~TTkVar0U>5F0iz9@(4#F1hx}S5k*NxDP{;c<M_8BGA6#7NeS{M^^cCDo!GNKW#RYtF|(V3o-<{QB!ndS4g4-#qhdn`hbmd5oLIY-4P+YGY;v<Xp$(!Xu@n`Q<d)ZamT!;Y%5y3UK2Mk}<FJrVDk&`oAVPvYbPx{?;@yGf(LW2SS^lVB{RB%%S1+dK9l`m-pz};otmP8&PN+kB>&((4)VslNnJ2+oO{_VPhdAB1DucUOo5gFDh?DPju_p7&p=db79&WL2Fw`T!OTALur`_T7=>^$ddR05UmN`N^z3!6$oPRGlU1q04^8t0=A`qj|28(CI%{N_M!g}L4@QRX8Z4ZE9B&0Q5;7RgIzT72OkN`rK6s(p>UgeQ~)NAdmO(%z-(&K`ee7z`qhCq0{QkeBZ3+(bJ0F=gps*<wDohZ5A8+l{(qRS*w85Tq5j)b}p50x}9R4m3BTLO<5>-4L;Ad7@C(~-b<wzP}u04HTIY!_LXfMA8NTx~y@U$3XLNYQ??dIy9B{YItc^VSfH`U_0DRQOXWBlH4`+3~&$`BI9HJ27@l<zp5pfF-C3DB0YsF-t83a)LFba(y${aQ#!C>P9T@DZ!_cu;?3Mf5EkHIw`!-w+@_$8v<CY59frENS~HLNH|AfX_PMQ;jTzf@k)~Mzb1+0OAIzwxt3XJu*O1J(&hCe?10&6Ng_3i)RT<Vut*yGYvK5l{LuJ+^-UiP_P0${v5kptRNfG=lhG(@--p$hpiRdWdEC*SCdrf5eB#}frw)nc>pAU=@Vi{pbi*FLg6$gXjCL(qj-pC#wed6jDtXUl3l6!KD__wHTz}<m!?JF3jSx@d03onKp{~LgcqhI*z8FUZSln));Mw|a69>A|Rm%C)^%9m*j?!Octpx~g;chuf%t9R=?aYguImN^_`1=;7l^Dov0M(b^sUqBIrSD}Wda-E7I_=P)I=T&KChJkD@ict=MjS2m_qq5MH?18!b8F<+5qzypJ7^mG?h^x7c>Pj5ES(pq6m?lTcIh%qm&Q9C26mE;&g;A0u=%^8lTl3hfL++evn(GO?v#!;l{&q<g0j8>{*mG#F&hemW(We~T?U*5DE5olCvpZCIq({3{xmA0NRh5bT?wg(lujBnB@Ff^cT7%b%RcjmOGVh};EpJyK+qsl{zFgcG(+pmjg^RP5zid}Gp(qQBXpEN1^ZDSdu4yw>_1U4E&n|h2~qmA=!X8^e_Hwifum7%LXcswmA`H;p+HGnhfuU2VVLl3Iv-Iv+0cAs@k`Gi0p>kK6_j=ygzEFBR}|3X*$~=Tm-5Y-NH*6uJMFXr?|~q!sv`WC9{QPm*06=s$RX%l3jYVY%=@M3Eg<uVkMV3+UUwuW17yTp{A^i@!iCATPQl-mDq63zN*kny(gMKrdB*htD5U~&eG5<k#!XJRiC%pq*i9&>pN@-eh;fWL24Pb6QMBErPvZ~mlcVLJ_myUw+AVlUj7>mG<FEnBRWzou3BV=7{taMWPO>t9dsD4hRJKN_og@KEt+E4nn2u4=M$fqqkSc{sZs#^wcTqJG8B~sN85`;cdK8<IsbGOdmA@5Q_~7nC(bc$Y@B4;!VTSSrb!Ay>ACv0sr7Crfc~8VUz3Up+>Rq&U`g6WPWdx%%aba~RIKOhwMh4A1r8x*Z1ow4sZ^+$=7dMC&4Yimckke{64Q>IEe}Jg7V=!P|7h)KtlQEknn_XXoi3Z@9ZlTp+p;0iR6QsOvXXv%WKl}qz^B8ZH&*b8d4e||Qaul1~X7si$Rz+8K#Ew6{6B?qc-82}_9-$cDZgGJE#=i8Mm(Z$1aIDH{sc~#a5*Y5@FKJyzai*Fg8Wd{0r1s!`;PKX6aTL?`$+GV0<@FPyF^UKJW7o#BnRpqO{Tw7lDvugH5W*ErG(<q`-{~c|MirnI1>F>>!*y<+fvMe4WCvhu`a_UGuy39Z^gET^T^K|$orN<>6C7vM5n8kTv#NRNNK34=cxO~@ht(6ENAjF3HAzqyjyS1>=BG&F5fXXC>-vNZ=KA1?!}*}F_A#|u=}ZAIu;QM#%i-#=1@cq3`2lpj62kbbNm}d*S+&%YXy5S3_|rss??Bvxm;292I{B-Z#<jMezwywUy*JJcgBwam5bI!{%_l;XzWEJvVMVOjv9S<JEG(QN6sciK{+Qt*FR?2m24e&QyN)u(ArMT&4fdC`zJIK`0wx#Uq0C7pa|ys21{&?Mw2WP#6L~GO1scm0K`j}xx`raK4!CRp`>>+K&9}J%=6~JHKgdRCLL+j5&Cda%UZ#rVOqn-X4ZjG37YG7b`E%aa3EnFg^^2ju$u|);EfN?SdVqdzkkMb%Zk$$p7g^BvbP<ksFYp|r)O50BS^^(Bs<e_yHXR~$ml(=?{NZChl0Q*r2%oVtSeq4xFh$>VGK>6Z8G#Y&Sw=&IB}~lrtY#@_PQW-5XgiOjeGTLosd>KB6~8cwQQX39b+Gg-A&sHZiSvcp8AWQb|ClSgc1|@j`ZU05Doc#meNLq9dt*vBJbcZG)D0gmYkp%vjw{rB2zOX+oOuDqSMGNn1lFI+Wldl3mV{IIJ`Z^wvl;3V4+nA~qwztf4}_!_V}fAm`HvI<hT@!R%n&2EEM|DYv4(7@EOF2t4sP%=5Xmz0UDeBxWLY)SCa0@P2{;rfu|^WPnpwA0@q%d=n9<-?@}UwmfQ4N#DIKu?{u0U3Cbf5<Zg=#gAG|>B3d%{N_oX7|Qv^pR55L?14y{-xLo_qyJgKKjRpk17U+6oMtOCoJ(+4>!Sym&;Ng9&Rlfn5pY^l~QDAa4FRi1L&f@5Wt%Scp}f*Q*}axb<LBF%e!N{V7w^bs&>idJDiFhHWOokai;@EhlR(dBN$KB>gm`kdL#HHi+8Y28hl*$E+?Lx8G%L5yguI+kavyB^WuhHLi_)663@3p8g<m31@h<;xY8q2S3`Gb=NJy_z{8X~dd2{|{fHHCAF81Y}5w{&`STqr~3L<?|Jo_ccH9yofqe_`sM)-dk1Lhh>iTvzQdD2~UM39KrIJA+b<pB0?w^EpDq;6kqocAyGak4=Dyy4f1P@jL{5c8z;Hkt`U+xzv1*sh!j>Eybh9Y4sXNb8Yv{-*=48@!QR3$pcl%CfqLkyhIJ8Ffh!qz$wICJkk-DW5TNn`ZD0#FOdmqnX#14x9P+}<RKT<C1(JuL{UJoCDr&r~Um%1Mi-D>FYL++ePZ1o4AR<WQVl9+<%m6b*5g`_igaOy!R4=5VCPIyd@rF<a&C?pCLg2WO=^6+`+PbTAEP<aGei;OobL6Y;hlq)^twd_#eg_C^C}ZA85DcA<=(EE%F?9>=t&tL!ME8VDsj`nP47g=I)_!EmNW?R#)qE#=OSm_)Ern>D4PRG58T`&$;yK0PcXUdraxF3pWvw;^LH+-e8un&)A(zW|_`994JV^;Qt=ealjYU$1Z{IJ(*8@Q#MpRi!*|$~)Gax{f`eBSaec|;+!4pIq+$tBb4F~*}%CS?IAPnCsu-a-`E^1l{z^5{|(>rJs>F8?gMyp<9BWA|xuVXCrEY^oqvg0ZyN|8N(a@!!yKLZ|>uFIxu!9s7?(jADfwf|@qng=*Du`0*Hjf@hEi~u=EZl&T|rGC92ugQ)a#jzcI;LwBi786T|4e#joRz9L(ew6bKZ(tVdFgJ&4Z!IIrH|bdwF<lYGgpqLZ?VmL>qa(?GHlrKN77zmsOS5jy5+N(LfM4eNKI*iZM6UsbvKr+a8@+?52wb83wT-rN)Jc(X;cGz!4l2ZrNcEJI$>QRw@NJ$;%}Nhy0Tb~Y0h8KIph!HmAQEQQ?3)=s?|r<}`%-iUN~n&}z>85$EJ4dKAjfG+zZXgi7mXil2%T7o88#4T&3`1BQHWVVzl0H;`kqdwA$7^0-!JYqh<Bz;ox|j{?APq}VOK|ucgHrlO7bIZp~lG`@ygvy)s7OCVUNG-x+zickI_9JY3#~z^$jAid2#>P)3#F`aKo4I?FM`*zQke9*nnMe%D|=JB0<#_B@8!IUoC!D7DgsqjG3yuS@6>7w?&{la3JA3S|Sk=Q%s@|5_GiY8wiOl_CbPjd~N2}U(_v0F)KBUc;yQmXxK+++GC}b%GN`qCrcay4isUgI|#ZKdYW_xT=0Y`WA5f+MGPfkf1e-+V`SsrJOiHp7>CQ;roUpOw`(4V!xGc6dPQoZ#woiBCnlEX<L{N2qTJFBv1pWhgI&TuMCz9X&Ec4+@h9F~9OpkY#1BU_`{CFr5v>qLaSCcuMHsRyX6B>$At`P$aY!=gKt9G*n?xhUpSR$j#Iq@K0#l3B@JK+rnVsxnV;PB4)-E5Rqw?nPk#kq+Mli?+Msr}{l6Q-~>|Mf!FLEHi_${U^D0qMZ5_qxMrJj{>2<o`O{QZbbfXN5Jk3-z<ldO?rLV$9|5wkg@$f;_kVPL4$Xq>fd5IU$;U!pttj?Fc~tI<Q0kBFile1zGQRje(d<8~BPEGmdlS$q0?tyvJ4v>F-XZa#6!M?kGbzQBCz?<Q);-x7xp#usfZTqFNN9{0QQ514aF`q_Fc6t(ke8W2boEmnJj(KDHf5YAPeiwUmNWVBPQdfRAmF0zJ_JlJ<GRBkQaR$MEo#U7A_3LtSAMc#5n%67-QLUFs0mBX5b^mlCB_s-xg#Jp>A(VuA~?-B<J7<eIfUph*E?xvz!KDEK|fc2{~_$~ob?lOSyad0LRcs&XIAX5sisIYuvBvk1yvc%S4>U^66Mrl`WCA%6=fGZs=rYWLC<<Q$Zj_HX#x1scRm`bWnq9^bWep2Y&N?MK1740n(qxVsS@Ubjc&5Y`RHJ~GJT(C!swmVz*`&gbcx1Rsq*sU@M9!=|TAqs+OB7hH%oy07)Bnz-M7A`Hn_G*dx;?_VC!d6#vy6GiXQ!A1uzFtg@CjsYg4`at_waRTl0;~1*>>Dlg65`Jo$~1>tjSyy%&(_SQPQO94Zk$>d*+2K3WYXhZx{++^#WC?kJc%{aJc@=3SE&Q72FA##$pS~}owO1U3_uS|L&oA@jWq6x2~t4Uc{9F7DL_mHZoyxV&cKhoIXoXnyw?*8$h3JT$`G;!i-WU2`dM|!c4vNoW7BAL(+&(W!9Z3yNGq(a9sDvop|jvF2D6DH0zv*bpn|8Z#{D4Ok7jleQ24M#xSp3y21E9;eT^czqWL(<{~sSzR0((nQ172zL3d>&=VB`8@{ntQ9IK$Rfm#1)G74DVm+j1gM(c9@E;`dDIwa`u-gGXN78;<-&Ah82rs}QQA3*}Me?%ieI^<o?e(NYgmZZP1N;!Z>VhKzWit1Sc0sog02Qpp|oYhySMxul^Kcmiw4^RbU&-%m7zCvmngo@|;9ae3JzlSUpf{xsbg;_Y6!jKmdy7INae!XCrxWx#FWIN=F2-`taiA#+xIy}b?xf^)Xn8WB&FUn|U*fWwv)ett;>u57Q?k(k$vS6yeC6e^cXl$ZU7_X__%4e#mVVdvFgMY|UZzQKmi9~j4QuG`{rWAu*<V)zx)wF($6|Y9uyJ7{PE+J%<#v7I&nd0VoG2I^wB{K`Bpg-N9$*qFOl|y9D(KJ#yQ$+n`+~W0xsSNQ$E#B)7%(29-zWXUm0q$(5{`tMb60iw#KkFHmqK#+%>(WfkmCiSg?MPBPiltfJVF=PbC&o>DTpV0tmCMEwmV>V`C`lXH`b3P$qf&X63_TgADCxTOCnaVrjVYt=P4R<+Am|dNM^W8fa@|BLCUEbYx4*D+{hpH91-j9?#QHIO(`HcKn2^3y32mNkRX!~#!(soDxG|U}rkG~R`BLV0{f>|PCcxE<rGUuk$&Br$Y-J7B8S^?qpsUz$YH9v6A<|5MVEGTSzKY+Hi}v;w37k8xjNxm3#j?CiQ2VZDJp-?2HY|8|oVwBMJKqhI`CY{{OK&gw{H!i=c_fpEhWheka&!W&|9A>U@@B6ckREd+_{0R600Pm_D)smH*Lh;aGVDHrJJ@SBJ$DJiL3_7<dm`ZMwU!D-k@HJv0O^4^E%{@B_8}CjNYxo}Pu>&e0Wji5-#Y{+Vsh^qW1qN?aaYS+$Xc=hZ$10#^42vD=8nozxR>1}H2|F)-Vd}qv?G`K*H#!XgInn7cxq3=r9bOiQr{)>go{{@(9WuO#V!VWps;@KX_7D^bQ2O4qBBUL5?gj6<YkrU>%Yn-F6r$fe)`6?`Md(+TUr}Qlm`CsV0|kgSryUb!&H!e(!Xn`ScGl7*={Qb`Ar;8p0)ziU*(#Ouf~#s7h6Xu)9>M<ANwp}*yte$I96caU{@JjneKeh4j=3W`;=W9%qW<T*>*rG1@Gb(m0=cd18NM6Qv9aYohsPRkVE>e5=4B<X0}ABii1&RT2R!cP_Uud$5gtZ+P)-i5OikGfT!xbRK@%Jb05h=ItUtX-z|4)mR=YbKnazV3ngA*M0kpTn#BMoojb5C47J`)CA6+)L`~iOHv6x(36j+*1a<@?it$yN-#Ny%!t;91OZV+)cjXpLHcuj?WUesvkp5))6WHr4B|EzW&64u?LKHE3C1txR#^JK?ucg3>Tg?r_4%{rVM?9q!kqO%8yD4rBQ9>KUv>xZdArDaYB!mo6sLfq8V(39cI*^1%qquE}x#9(BX1R`6+-7#7j^fB6jb|syDXL`-9+zn)!p6GBoj&z5qfL-^ozpqVG6Fw=2JVLmd<#-5ng&2XoaY~tjeMGb5b>EEnfz`|;6#mTZbmx_TDa@moi{!WZHdHvZBa#t$zsx1%7Lngd&7!uaufX%IL7)6rOvz8Hz-IyFD$n}xW>e<Gv9dNxq!3cVt$B!(ewV7s~ARkX4P09ffTaDnyCBVAV?dPC2CI=DfLh5*GCF{JS?2fD@cr@bEAVKx=4JA27ZN$iwhS;n?C))bmNLc6_WLYE-Zux-|%u9o2(3~slh_Y+QSiU?$RqdlMGi<eS!AF>iyCqdm^Q(gNPORwbQBhaoksZCS*Muj;&G3_{i}+g3JrUTp^&5)jT;78k&V-%@xF?fe8}NUW4$lX<YktzB~x_ymwa97qaA@r>aUl;7ta3*}=G$IEokz5VD+hS{e34wHS!)tO7lcbde0IKkcwig+@IRw}L{ceFOGt_`r`1T3Hq2bAju?H%PR1aEE4qZ=C&ad;WX`wX6?LJL2nvOWzE>y_z)7tUj|3t4HG~<P$RF!yRNcaEzH^BTcnxQPTjiZv<$?+`}R1K;zJmr9R=*8AN4o@h|#`Ykw8t8pq@czeu^@xZBhkK{B}X``}AuUI0`RHjnf|IgA#dy|CpB#-9|b4OA=vL;r>VS7=dGcixzi2968SK|>@=%0}!pt8qP!w}Shj7;EoIi`p^)Tp%nb<iXNDW|EO|OFIwkI$jDgWVh(zS^!`~Wuj#9deMN(h_8(Jg>zlWH+}fl&dZL7Y6at+PQ6T)JVysOmj;IWE#fz}Ra`u+LU&q7(%NaNF8C3*$-Lr9W0}EA9ZKJ4GNK~UfFXMXz~6h?s$mP%G5>e_DA=SB)WO==miM{F2bD#<OZb}gqkia;I!{XkrK@ZH`ioxMbI57El)8#+P2*%LjFw|_9Q$){F8#kAK-tjcsZ9|5RsT-UsN#SXnp-#bfD%W6$Tz|1BmXl>n%^#dblU)5kMiS1rd2Ci^RB-XbUY*Gu;!{uGTMw|UEk!&RONTTlYYkCIt}w=4Go~HIB7RP+Cre4sD<??88(2CPDKM+4!;JQ9w0gf%wuG#M|?sjhpP!7?i(fJggD~x9-e{!(TJbNsNLyJl!C=LvS4nLEUxzZ<COK!z7Uu}`S0+6k1!vygcDs4-5?MQ$SzR=BM44@Y(Y?0OmPv-;c`$pU8Lm_Y(e9JWMgo3Yv7`gQb_Uks+?^;1mqjv16EibH7R16FU{ya^5J$W@1cJRJ9411=oQsdY=Kz#ht3BQ4<Hev00ubPe32N<d;~mi-5PR~!7i-7v)&?D&vut6<Zrn=KcpA#XImcad7q0n@mn<pmD;_wiTR=1`}N2qJ$o>qI$eiA>uA9sPtlDD=}Eud?wR?gtLZw~lROva%g{BU3AEB}KJYL#X~`q}GXLkKPvBhr5Ni7uu-4o{tQ{PQ`Iz3%+ucBSA~EdKtgWwURJ5gKz_F)_i))yb85X^7!5o`K_RSl3>)ESZJY6ktnEsR)ns>TvDXOXWMCR!oz<dC-XXXiZA72hw$Td)FspQuR;n67NzkMzUYIPoBwN}B?qZyAFx_y1gBEw(ghYU9l?7l(<WdU>~FG`Pg%@m(Ro1C{^#^PSYUJmKwiCG}ibpWpPWR`}n!1W)r0h08S?5b36-1O8c7=%RjpUn)R=xb6BdqWTO-gH7%Y9cBANmoUQz89{@>w4~nfai$sKj{^8ZCo3AO%I!$5o$d-#DZBMq>?9Ak%+l85snyN$c2M|Jr`G*D3Y|LAXHA&sFk|xLuMQaOp<9_4jY0h;t`%xlh<D1=5X~Hm2JtBriUc)BL*~%d=LhLM1)r3jqHgH99I*hDAL)tw4|-2<l@q(MCtX0fWMhcUvWWgpjqq@7?!|1awiamsx9DzUR_DIO{H3T+dl#Oq<!2fiYX0)b(;qZ765Q6#v*y*4HCRo+(<@Hxzld3kBAvBVq@PFgSDPBe<Ze%+8zfz%i4A}?*jpKAYCO-)jIUf94TOo%@St7*feqsTG`e6-hw>Fcq!28Gz5xwP04^6-pxCu>{$-iSVc7Y$Yv*>Sbw2N9lICjQ`w^yO_(1IR#KhzT$IjH2W24#oTmCsgvU__QoM(BuMee^8x$xhsR7~Up^wUThq9wkVL@)ngAU=NGx*HKq;J}gAiV6>(X88nH$7koLOBU5Ww~HFXP}2_w;dd+A8n;7U;$3wg!HCv@R_L-Aiz_w`nbc|P9=hmMhSyHSGQZtIWI0by6U$LDT-mu{cY?|A!d|Vg@cKj48{3VP}h}M<$EPWp#Bl>7Wh2NVGtLP^~|Nv%UrhcVRg0GDk6F_{`YcWez^q_ZD|8+E4U%!O%o{24rxcNo;)ZcgwHEZ+hI5AATsCsd>YJnixI|daop~CRt{u5FF{1*bPG3PR%${ev<6$eWmXv!HeWqio`-FB4^(ppieA7$nfJDy5uFAvmdnhDHDdL`0>MD^Sl};1%+;+FF|N?lygRX^?#u0Zrcj#eXO0~Vrr10NNC|?>sUGaCPF_D-`M>^o)!yE0Bd6h#@U2>`HWPMRNo-eCNq8@k5H<9&T@{ZSrI)!@ZG%pMK@=Em*(-*E5)Fw+^T5Rh<tVZ|-JVSFJ2YXOvq6^}3hFJ8@PMYB_$A;dns1)n#;iyN!8+Sy(;mjGv7knPR<ACk;d)6>mn+2c^Lt<PQvTfWEVIEd4Jy>X&abslde()&D4kwP9`mrCM?_KrT$4oARy9!;P?R9)m+qA;yJZ7~oip%{5radI=J1mff@HYHH?>}dGL!*Y3V<i3k>=3xIM6c=*J*MRTCn8rjg^*~1Ym2}5(1mH7&=yCBOTv&-BY-O?9c%SBNo{XB!lWA6Al?Xd3eU5L;@aHSh-EcUWr5J#YBxt-`)_5jr89Jf`9;J<5QML!GI6e1nUf5TYWWwlt_@CAtd{z0@_<N_z*BpH_37pD8hDUF=)v;pPq$<obgzXc_evE_@y!y>x!MXIvqx8`2E&&c5sGoV(Cu{WRHG99N;8AdXoZIZUhR!5hOFkn46kYrpsncC=s-)S-Vq#+Idu;%ae9nE1|s+%;g}=d|pk&%X))bZ2B@D?LdII{iC24o1PSoxe3VVbqA9N6t<7qZa)jxn8gv0K@B8KrogJ&K)D}MpCg5MgwzJlSoO{15^->l76J8vlJGx^kuFNFC{&I<TJ?0Z1LWH}CEuP9#ITm|$PPF)yb~r8PT%eNQ#b1jp1B|AXVdQhGXWuRHH5kneK}xY_x6KB8@AW-1&=Rkk_*gFD}rt;=-G2br4xQC)IZx2!<e_L&^%~=cm>r_>Lh1~!t=3m&MJ;ELkAs@vE2z^2T>{mTnE6HlWuYQ+0x)W2wSC7dShpWGf_Dvh#zQjyQ0X8+Jp&=gds{vDBYGy6G@MtRKP!Q@8wbs;>tw;OXKE^1tMfcZgOETLZCR7LMS*(kx7fNJr-dTtUC+Q+iYjCE2*rQc^_t)6g*V~7Wn+&{cyIltaO6Uv>(2;i=*~Kb_4@e2mq#<Q67LD(n^g|k{tY|`^`l@d{{e|=F$Bzq~#+fKo;Vk!yn~M#5`qgZ^<2Mz`z0w0Li7ML@IN?9!85E27>WN=jm2BgjnQwEL@plQkl^|`H>GOot|YjD<%9iS(1PB`wy~;8JmKADQj8N5#LvItL`aPMWoEU{)NKIhTe)eb(Z;1Zm=r0!}+4P21CiZRqmO@3mBFa6sj7ZuSdtRKppeOK(1>7)R=5GKc)B-DoZgEKJK2dN)Z+WMb*3w%b+WyGDnZAA<WEuIfoCRV7Bztp3j5eX+ihyUXRTvz9u^fTzldK@fNy$5{u2L{nt46y8B8{tB5>b#7f`rD{=eI@~Wb2JmW!f?hcVUy~)3a*7k!`<h45B7R_6AB<UNLp4w8}^Y^^s-USBo_Ot*#mN$`aW6fLmXWsoaxpFtS3TO~MR;Y5e_j%yBqbb1&gzU5TbVdOE8o6GV#~Q&&8NKW;>6pmHGN}Ium>K|5>VBAi%ZyaN&!x9I9#HbkoFVeFbI<{WJa5sTk|FwQDxj=)5^O-4Mw#X7yeTsDnC^+L(_E&1E|9b3TBGw*!hS0Dk87jUpv(X>0E1^T!wXP=<c8%$iT)XY5^`{`VBM<`Sv*BkoWBNDJtN1eX5$&netv++sAeS>0w88>crA=o@vUDz8GwJ;BYl=vvTYZbO58#Bg9=m}I9o=S$Uh1G>PsbeL!i8w=H7OoZr>~`@_0QA70%*p&(}Ioq(>!jgmE<|TBhhd&$S4^Ze(R8N&yJ+EykT_Q9mIIh$o@ZSDj1YQB1yIONi?44OQ98tqPO_Y*ALqnF|eTGUVQnQt#IE6jDWUh`NGjuHnXEuZ<D5TDuKWZW}}KEHcOqJ*q<$bv@DlGsA=pFN+6vUZW_^6cjNC3x&D#h&R*LZLjfB#L=V%r#J6Rh^+uRuWC#($(**SdDlk#A$qcCup<3*cXeH8lx7KQM0DpIVf5wXF1v0RaGuK4XD$?hbM@77-y5NJxhgPf^AoUxawnD*3~lBQV~dvGad-g8L#x+im@V!?KQMt>u%Xuw6hF_)3FhX1)o|{Y6*W`#WvX*!p)j|+6x$1qm_bzv#H+D^B&`kXF2UD3hz#t9%+{ypqh-nI++$5~Quhyu{dngQVeu2;+&?ZUYMJQp;fQVwvv4pIa;=;%7Vq=n=YyDtPvn~)*zPP1MveL(;iemKHE&uby+Ex>D)CC=rWMizR>0F!ECUnA9*U_Cte{63#!HqN(7iqTvE_PMIbwH3(yaSb)_@2-qNdhJN4p#L1SnQN>WCh#^Ke%$VmT~o+2jcl{MfR}<T}vDn~g!88Eo^B;irgo+Fz|BhcSr=%ABri;gpND#XAj+!<U;X+peoOp^=zRRHURl;RkA<&gM^z0$FFk?bF4!_KNK`_9!NCNezt7V=2UGutOKuu#QvY*XI@ici}ib%O2qokf0y_D|q5#(JQae`Y0rgtRY`!|8fweN4(hHa&ktHYE&I{yJ#s$@pe8Ww|Ev4uSGu8ZaT5|cFD&<G=RzCCn)7ZS7znoLY33Lf3lEVK6Ko^d|dI|_f=H9fm(z1f;9d_C#-xL)bEjWH?7y?BSOm*XzO_%vnnZYK@aQBe@4%fSKgDK*A)byPO(_BUJv(CZ(5)7Tf=Tv_xsqsvBOL%$!{0Rm6Tv_Uj)=SZ>DTj6v?*ez{ZA44elI8mEWTof89SrEKk8V$t9_~T4pLegQ&ortXRspxd!z*RN*j2D;%F9+!dD`8P^Dc3ry^JlNJu;me98}o_4A3r4Q`Z1c_P&TL{p4=Axq_KKae8l(-qh>-E8^mLh~<+m=Jrh6rATI)V}%TINornc<X*CO&I6F&!_oU{TC^pRSg`V9B|}gaw1({MsE!tTPRqIZt122;1OlU0>IMZuO6~Q#1c6=r1F8UO(M>hoU-uNM*%MHQdU+xQ<nmXS1C4Zt+qPpebq>c532lB-`Y9FA18W^2GN9kTLk^OKEsea?A!*m2dRN%uq+4n?PZx+VAQLvbUM;HGLmnj4^QHJB0Q<k4q1|dVA6o&`$THJCd*v*=h7<3k2sbP>LG#?*`8N{7s&O5(XOm3Xs0tnb&grs}i=7(@>#OOLN8&f8DaHf}uEbj(!sUpo_B{h+dX98`g4#X(G%WfR#=&wgon5!^{bYv?crm4P->QRsL>?T)Jy;Lq)A&4qcm$5a!Y$DO{H*37l4ebK)JvI<c4lO}%mIW1oX=pmWBX?4Qb>#{|nC0>$Ln9<a8G-|aQYf7)ED5>&nU0Q+j695pDb(pj9o|2Zq$x+A(>u5L~<ky>?-k9l{JCY0a?l=JSF&fHr)L)Kn$0%`#5u6y3DtJ4|KFTnr7!RWbiJgs0J^YW&`2;uq-h5)KfM97f<0Df~KaXG9UsNNClTi{^X=h5QgQ0k22CD6>LL`$?B48Y8y%-LD7qnJxw1Ip=9GM+lu>L>90q_y<>wr+cyn?8v_ab82*t!b@aXFM?t&DbCBH9k&?e!7%V@SQ<7#u*i^(P;nHLuj@6jFLy1ks2a2M@EE`9D?l*>=*9})sa+SwDEfDg&4|m^_Yz%o{<}$G102L&x(@k;}n(sI#t?DwWdvylwyOV*cyZ_7?*;+hi?l=8iAN{jPpp{c(wKzA)w|WchUzBQlkW6SnnuGq9Q_1(tC!NHh)&h;)(LI2mMCMKu6L4q9A|NAp(JVXDj1$o}ebmA27>fpe~^7mKO$it<{fkyqFQ7-50un%(D6b8-0^Vm>)`uKal0uakiz8_-P^Pj_5?;NlXrTBOqw;?-SWh{Y2B8y8#&Xm+2mO2>M?Gr*~>x@@eAD;9w%CoOCdE){S**ev?fjoBhCD!J_v;T;avK(iDJ>nX534YdTQYB?Y1&>O6NuJ&<c?ZwKKodnp6qi$xqxt6HB;6eG_N#bRlN7yk_FP~NUoTjy7I5Um}KMuT7E#|EwAev~nlK{WfoB8MY<7#!ZZ!V|8bA>ITMf^pa-8&4$^onKYlk|v_`^n_RzNz*(HIK&{X*!sA*N6)I|W8uPcjgGQKgLOUZ^-}xay0+lAQ97B7`c@mTjNJQ-0kez%NoSw>jv7zNLcT-9RhUw2{>a|02(m)47*`TGUbJsMgqK#)6@xFcM#+FFD?Ri7-#9==q{)JN<Q`nSQg3L8uo00s=yB+BYm~?c?RP)*Y8jR9iWrvjy8b#P7aNq%*ZJj!e1*{RBxa}N2<I}3cJbwMmyG_m>^ng<Eo;tWBe$fc%d=Lh5v}THf&Np43*&QKw-cUclxt;M?eltiQ1w4`sZ{Nx?2I?DMhXDYrS}W>GGh#cvqXt84zD1$^e|UARQg>(KwucB869AG<P?MaeVk-8f0Um>GDA@TXdRj9B%5CCM>hCo)Mni?wXt(lSjejdZ%U@!EkIpm00AS;A_CXJNKIyleOSryDuF6rpa9cGt*=jE#6;X&TPJ6Efu1B#-qw*Ri}--tR+=Dn0<v1N!p0`(%PU5NXK&I-)Z`Ma$)ifKf3}GX$Ujd{la(5}gk~8Vh!LF;-{)?oxYzk%K~Mp#G{Z`!o+l3~anlLc7@FKx5d<d=zn=Rz7NR%yzO~IP)qd3YzrCmhK6Sg;sD%X-0F;6o<+ogeru~UHSUR{D0U<|-65S_mui6eR<P)^ty0T*s=$3pAkrUv+bpwAJ`krhT>+3Qh&8U2-MaDuhAP}`IV23v<3c>UY!Frh?-=etMpV8j@uqF?{Fqsrmw8J2_)Tb5}4pqm@tyHPdvrCVF)a7&Aw?kQMcC4_}#6D<Cd>A)*XaGUh+@!@YPx)n0xUnrsej$6Qkj^~lfSQPXV+uLQcOgQ<=dssW1+J5s`BkuD=mY`0iP6wrrpgT!GkOHCywU~!F;^wPwEHM=?_~8evDW>ZW@>A24H628{i_BT0(s2@QAqKuRYqyTBCH~C{;L%N5%dz?UCdT8;`t00N+hL&rl=Z*5c3azA!boX#51ZH+2Vu38qR6EA4VSaA-)KFHwhR7(6yUo2tdfR^Dv`UXCJISsSwHSTb|fFB9X&fdi|(uiu%V9@N^{V$5<vBb06&U_~1uR(>UErySQw8jW|hpTuiO<BS7)P=x&_w4G2OImeClEDv<M*$pp5bV!?q<WJ7wHlV!IAtUPy%Ilu$z;FTub&?tW;)TRX0O_GxnD%c>J349<sUEoO57eVPOb^HS)V_a~TJAh(ND?}56<v%6o-2y<0cGZ3#vQ<l@Wfe6+f>dz^1I{pmz0*BXrA6gP$L6Os^$oX8+z`x-=EMR<u5a5HEz-UN2}^tU@fxLLZ%K1gagyNfB&d;{)3R>R`UVQ%!emH&g!U@Wzee+~(*Bnwj40Mqi%mbt=Y^(zYTxg`QC0uB5-`galUhYDoJs(UCi_bGfwv6*A0i<FBxpXl1>_F8nChyZj`9V>+%`9Q5f)7+#%~3dnu6mA<8zT#BS93$ftdpxZ43(EmC~?&olYaPILE*!8pD9`Isaue0Rh;<Ol)9jHF+dw!?!csSgR*DQ!{lHGTV{3!_gNtZ|){X_A0eL4l#Q3h`2&AO8|(?dFAQD#i^f{q(uqJOb|hw>fb#u;&BU7122g0UEZnYPNH~GG9xKsmWa%En`2h91)Wugj^<q}d5|4?q1J>ZfNi;QS%R_6wD$}gTY!m7=McWk5g8Zr!mebucbz@h$k@wx?8k=c*z|YwE3*;bj}k>HL80#er~*fTX4r>yNTe$3GN^AUG@0WsnAih*ujurf+;jyjVmzkwsZqMaiTJJLQ)O`$kYVV&6}1i-M0<Yw2S9M7+RESoOeE8^nu=s+J_Vtuek4gfu$(z>ZWW|kJ)fPt!9LG`Kour<-o4@2pQORH;o_lTo0}H(ED&^$sa4!58m}Pa+`5v|e)ap9Rn^a!rqn!%rVtv}DZ`kbqNzbnKM-dn7cm-kV_mIb#pJFM<sdZsbMrmsFzu^5!r_dn)^s7-Ts<MA>3eAyN|1oonkl3>e|%Fqk*+GCUciXV2?Cwn)0R{6^zTvgoJJiYAj(%)jW&T<lfe3=1JskWEcgO<kNQx?u{6@sp;3#Gg$#}esx$&Z(hwvnoBWsqb)@wMQIwWZ^NVETSheKU^Jk)B6|8#55E`TSDAs%yC`D`M$T<fNPr1h$&9r@1WH^VEcjd@pOA#2n?(uk{u$L5oBJ}&2JH4zsMW>I-Lx_<cRs1-M4}+$I9>T2*2|tB|%5(z_{YZX{bNgBMp(uTcRwDoLcvPi^rxJQRuU~2Xhm(fppSsYmC;HR&&X(}PNF%0$&aXg_fl*37sn(i}L>_A@phZzo^sV6qnStXF?)_Afo2L_QTc&8PlwS>$OM@DKAOWmgo!6;D?!4$aO1wv;8`apA*ojJ8GR1v5r!K?#9DbyxYxoMAVYM*M`zoVDNuj25;FUXIz>T<-vMTD5fewk^Nr#zpS3h@(QX&U)9^8Sad_Xbf6xsudx2d2uaY+(IN)NC{uH?t7F(#7VpFZ@(mmad1+W-jJfWo{#RLgZ(#Vwq}>g&!ut=CTHjtln`T(uS!-+%GCB2CGm)!W7rpZ-6aeN+jv$&j6MF6o3E4q11wx1P(3PXGm8LFy+YUdzB#Zw4+<&bYqHnN$l;^BFkp6vq-$s-$gGwkxb}%zQc3*KR+ltGM={6v?CeA4eoGL_l}*Nar&cJkyDPxlJ@*vF(%2;S&BrK~Kd+(tfTbq2Tuj9h0UKsAp+TG`d+g#%Hif=uCY)U*M}R0f~jv2cu;PTrgWpr89%yU-041*$Swzb?bSiN);t>rDr?Mz4WM)rfBTBZAwZ2Lktg*o0$CI2A4Aw3|Jr13q>`bpiyya6Sx-`c3k99?*{_^7^y<WqkKUM19ATdZILGQbiDG1#n-NwKTyx%p{nqELsN?VE*kpvSJI?GDHD@F815IMs4Onj=LIN~F<3K*hii)Tm*JFOq;VoKOC-ijJSWz8NVEiLnNx!!6?S~FB?QWCpD0H(=4inar6!SigeHh45yv>iABxQW%P^4bx)(W;IG}?%D9uPivF7`Wgw4<b1xoLjTQs-nM9*q_t`+rRT+tjwHih-kKSrOsa@<)hF};i~#k+3Yj=5v{NHdY3dd-upSM7euP_$#en1RRgrSUWgiI3I>;Q%^ENC_(B{d3*9c2xemk*p1{_`<4ACk*@G=qtdx0>;sW*3}N&H5i=npXITy&MrMiNR3=Gleh7QWPJx?E=Uz7`-=qIy>S3{8+1X*Jh0pmm}xr9WsT!>o1%usF}PoN_c({i%wO9K=HqW+`Q#`L=ekFBpZt^P6)~VfI~AWk<4T`mJR;*D9CQI}$S--xPK5Zs+RB72tsgxj4SAa%O0`?)Sd9@7i6(E<m#iLqAIflY$X#1-e&gnH@H&fh9P*N^%84G1IJ*W9wSqPKZ)am09En5U`%=|mNjbnm-_Zh4kllW7a}3MSZIyj;o?8pb#3k8{|HjUs)e{v%K14!V;{v_NoWRU*ewLJy2{R}>+|d#zm$9~q>yVf0%vsum(>G%8W4Z;d@3=S*2p++<>0wk0<wVvUYu(em1Cb1~n|W~`wwF(cJQ4liFXZ=OH4Jrl4F2I7xk22RF)A;Eq3b4Qqn?h3yccJb!j}6d;{^rev4fimlPT9Q83G7(SzZ<PtaXq_o5R^P+;<R7_=PN9UBxqQ%gtasW&NHQlFtCCpKA<+$6nfwpq52PCSSiVI7Dkq>K>`lxVWZqH^n!>i;sE)xY0|yo%GTYqb=88j{S8ynTC#_U=THB`A;+^#Z}F-ZA~Av{uNCfZ+PCap7om7EoS@-!~$fxC||%6Y~C#MnpYl+hv7D%Kp$QL|5HkaanR;x2{e90&!2vZ>KV{eD{)eowc*FWnD7h9_yotBq#Hw?9HT@7O8oUB2!+mUROi9r@*s1~R1&$u72q7B(hwA!h;irEIEGdf-A`T>Lv6Ewi^}NfPaZIGD6EY-wllo<l~k58?^tK<kgV3r`q>2SEEpE6g@7GE{A#nE>c6ru&CHF}H(okZ!|{poc7SR&=%-CMhJ(Y{o5j}xp2SJKVAv&sYf0WJVur@~?i(DwagWpUX4TXr<12K=rYYpXi+GdSBryIBav?M-!_IE#@QP&@-xlQm;F%!sV&1P7nP?`1;Uq0wWgVK9mb5x_dQ}q8C!7&8hP?mDOT0C2`XYccT^W4y7GhiPXiR66=c2rm$lb8nZ28Dj!lJ-{P=~=pV*5k9APw}0IXG!@U<fIUdLZQg139kr>wbYcpgiJG0qiD~U=Yw57AfkDl>u!?^;rr{?~vh<UC3U*z|BadMc5I{=Wu8G@#sDDG#w+|EQs<JdHY3EY7XrbpLocxf&fNYs4z}==jxzbHZG3ads7HZ?dQJ%c>%Q0RV9Ggq`^&>J7&BD++6E<CI8zAN%IUhqf!y-N#e6B%!1Q^QU3Q!m^0HYn=o=)G2rZ8pWXHn^RRX!8oYWyafOWE1k1pDMvVODkxf%JzA=Cu4|?FYChMp!aa0BBE@Z;FUy}Bs=e2aiHB`99#s^DusS#Y!#6l=i5o(0>p#~=VQXQm^VFPg%W`6^4G7^bvU(KAz*T?m%2fj)W`y*89AdI$UHV`Ag^(yUAOSshb%QuTW>(no{SI$!Dfx{;ajrh<t4+f(x%>S93*dZA7sdbM2&8HjPH-}1z(Z11H4l>Lm$(!jhO{OTfo2bg3^7r-vgi8S?Z<RDKk#oR+EklH4u0)^8p}4uba5S2=yw?5QyA9sLa2q$oI-AP6k&rEJmF>q&DLE*>iUI?K0EYmG0Qp|fv;p1D<z#@w2*<jOQ?lRr=otP{N^$nb^a~O8Q!>dp>i>|`8x=!wxtQ;Jl7C7{3lZd~Pu9}k-(UKHf`rH8sC+pV><Z3{pY#81Sy%Iz`?K~HIoJl(S#?HwS!)!$1TWdLn8#7^oBsapkCOfA>QVY10%_C<vNNwPX71TIEn`)=H@Jz?zcR)ZmYJj4Oq+oZ0{F##Nv|=YvMi$=$8{^SD>r4QK(5o0MlkWZp3TYr_Iz~IkM4CRhj8ulpVT_JZ5jXxN{dLz%h>*xyZ|+^VRBH`9cVN~+rtaX9ZiPo9K`rfYY;iMg>R=dSB}2V`y{0qb5)c=BR=!5@I`ULY}xQTVK}-=cWaRnJq!;n_F?o>J=N2+r;}s|eV)gCn?`C50E<$@gJ`O3_G2h_XtIQ0p{mVkwFx@Gg4gd!YE?#7ezx`<EwfyX?%vQ&yD9Bz^LItaWUg#&@XeI^Z<_1MS7y_(ZJ~~wWydV<%wRKWku|z5gPSjQVT`Y5&i_<~ONh2|LG_e+mwXN63zlh)eudC5&R77$Tsq=kZv&6S$nJc~u~+Tgi^Eu0S&qR2O?oh68J_%FVVA9@vJl4n+Bz{hd|9|!Y!q!qy+DmIQDs$##tX9nr_*RZ&Bujz02Z=MZIH7aeS=y#;_A-IsWzV5nxY(KV-Mwq^W_<YlWvVw61gSv=&h3Gl%x-i=%{qt<_rLHFaR7hKpc+=<l%5Um_+%SeMI4f4v5l22;=53aUd{-0SU{n3<?=y4Pc-M6wNpolRhs=bmp|@)&t&QW5vr}HzvnTe9yAsXGyt`!>txKG{F@n-U?&qcIBkW+oL>m&kjIL@nUb7kZjJSfhWOTBzS`36wy?egyCE>@EUmFp?+UE0(f+#pvWWo>`UUG5Nxmk^*jY?i)~0`jB)E_t-L*FwNLd{#=C2(Tv(dl7<1!dZMO@RWMK|1t!$xpOSmHq8nI@n<rx@6&l7zQ>^#)^_J%=b(Am3J8b%H!6k&1<XMp$OY6E<^m2=h2kO!y})jHXVH^o=}q28V4PM(GDHAnm9!Lyk0hf>X*G^xJY6#NH0(#m{>2WY{-?7@{b3h^pqHJ2=H-L6C~Q$e-LIyBFp%27bLR`>ZtUG3W$-yv^E2d2j`Rp+E(M=MdIr4%H!2MRop*^tKT_ex{X8f7zNqVwm83(3-A7OKnL7^uxlY<qzQBrRj*aThfvfTlBB*LJ55(nIPZLCm%8ui*#G`}YPg&*)rN&W`~`y6jW^WUxK+2V?-EOuy)-Mn(#oajo7o31n&Xi1n*rFh49Ikys*tGd6dmaG_28vHPRXoY^)(l4bAOgjJUQxV*ict^8F7%lb09s{@{~?GRgpjGCla+UlvcUx6D9e83)t8&+QzXJUtcJI4DR3gi5696o4-5UvH>!V#;G8l4Qugz8A1^D$}^hy<G~uaj<sFbS~k3{3&st`g4nR1Ur&QoPrEK$i!~LqC@kNGJX#M#*RquJRI^JKn^t+teD{H`r8n$cNlSTf_PAAw8&1=AbgAV({3sFsV5PlTn5GjDyJl8f6LVOkt+4!8xzQ0J8tFBNhC=8AD$WfsxjDhng`*O?N#t7RGyf5rfjZB~w>b9$|{T-gL>b6Ex?@T7&HnnLnr6WJA9TI8eY%np8u){HP6~vt`daXMdCHij6b??YI(AYEoeaWt?UlW&fi`2Bp#)TsPV=gHIYo6A*3+UsxTmUs$i`18RNXXAB%=a0TLODf@$8RWM4|beY{PH;z|K|KUnY#7(5d4roGc=A&_|%QD6hqo%yne!a%v_USKs7^NhnyDsFxfAt75za}C7yZH%J)D*;GJW3XK(Gs1IfVaVe0ZnI(0(8wVuNZygUe&;x7lIvQdLVQM8SrL&+DIJ$_CUVk<UVhdbD+Gb{RE67o%uf4Q;N<I-q*kc8(QXrn$sF|=@3019Yfl0@PAv;U`45^&65>FNCF^XY5n+*s#G6~1**#3mo1XMIu9);X&a%v4|!+x3+mKl0M%@F1k>BNJ`_#H^1&IGB3>A3JjT~00meH7Scw4a@T?M+cmmK(Q?3(hCv&J^>YY6?Vwt#HI)+7X4-3fV(&oGkefB+r!6W<c{mzGkFdM9f{r$R4FH(tuceCYuoj3?=96<>*A^G?Nr{Zl27oPNGyEIJYkw0WU)glN*g|NLjL7fl!be1{;nRRG)z;Rr=n?Wl+eLVB*YwW_(KBy2)Qz}ri3&<kIZJO8(?TH$oTII4JR9V&az&t%wydO-pBQC2jWw^$<89Lv4#j56kXS=wGO&wJ1HD*@Dtej?ERh$egOU}pHw$j;u(pmD(oU-exLGWgnh`v*PKvWxrUH9jvZ!kAvOur8{se3uZ=WmA^r(&$^^x$n|HL}%k9Qdk}`7iq-PGw;aRQRN)IZOGoi;K*Tki0uUF%ToW3?;J2TL9QzpGwNVV!v{h@py-mPfTub8V<Oq2&y}qMiB7o(!dWL4|F^FUx0>Z=Gl5=6-dQQlvQ|{ZthF2T$aK#HN_Q^ys6-w`T)foWPxR1L7?!yh71~MBOkkPiaB$N^JDg4C$nqZTKHw6&JA(qG)0!{O|KJ;Oj3XD<9Yd}onw<p>rVP>W7S$m(lsJQ`ID3fkVHBsbh_Obcp%13S-%GTi_LA}#FlNKeCpXC8H9D^Z!{3<#dApSX#KNCLiTk~WEame;4AQPd^wVw;3->?jQ2#~R_B^$x8%>o4p9XQ2oL~5h6(ivTJYgch@Um&NKN#DZ>xe-{q4O1eFwT|$0AD9Wu%Ok)x|PO_heL8@WYhLHdG-ck}m`>0WO%kP%B!?+8UDu(A#9ptpspgdzERR0N<p4J4jn=(b-1oXFpOwUIa+qr;bARADF$3FROM#Q_Cpz%!$9sInHGWga+(G^zaopz76^yG`Y2mYw4EawN@AB8Eb}BV$pg7OB*kHKj^dW@vTSZnJIivo-RmJJ=`6#zUJ4`v<BNRXrXH8fGOdNA73QJYe)+ZHoT-fjVf*%HH1!11}0B;JkHy-a&ejm8j-Kvlb{gPy=x`{UR<XHR1>|B1{*FV^-^S1JI?aV#-Dx`Ao0Cm0=+r~*fXUfK&tn_KIx@Yk};p2+qeFh*}PjKRR6$C*E_a7{Y<2C!Mn4X=xhAmTp`kK|JU0oZ(UJ&xu``PBLb?$LMgyZhKpD^?)Ht=(MY5_V4X|oncIeEW-SVSAd0%j14+Kydov5`d8;{K1bRBKO1LrStAHmQWQ5>S80RhX=9M3)#nsDNg|UJ$2}08iu(lR~TBMlXqx`M0eT$H^Ii+(7{1_b+tNyBy&Z4fe#=5wBg0pZ~5yvYA$upvX!!n`=b|w30Sj02NlMsg9Cio`QVa@pYnV28XG`~g2NK5D*8}^$vrBf!}o5aFaW=?nFur1~h0*a@U0pd5NA&#Aw!vaOw>k?Yb;7{f@S(+40<4KO}<5O(F54e>WOQBs$jQQuq$3ZIDpuu<6njCRMh->Kzh)qjEnlluYBk$Z2=2em_Oh`;bCkx(E4UQQe9oV$-2c+BQGtSEx_q&IhjaaU*|4$7$DGpt|n;=2^RuPCiz|*fS4djM|)-;gdC+vYP^rTleh_WGfu#Jo4X>CRn3MYPR6PCmhiyX!FKb+0kD@rReK6hXzME7wwl=Sj+eLVg!5jp!$E<C6yW^CJ**tU_-7(IQB4%1Gzk8>xh<44cj==fQdVYz$<FX@?aDb4aUOavDPYs#?bDclVTZk)^_rM{UQO;dcDjj@2Y=FxxpDW59-ehM#bdFmG*qf&Bcf=4D#;ddf5tv{uBW5963Af7t~8Ph1IWJP>~^h=YE83NS`vIf}o$^HM)Npy(WxyaC=2iM9c(-aPxYJZ;NeaaU-Z3QSSO^X~^YrHp>wVE#}?;;<`JNGYnKMSYBY$I3G$I#?JC(=qEJyzIG5Mp$oh4}JPU`(Sdz5*z8pE$lmad=EbL@CYul-wV;fljN8Qs^l<U=l5oOd>B44ce1YX*zN+2fVW44C2c><<dg2M^-=;SW8Dw8|vpUv|M~=RtAv`3ohZzd=dEPIqOtKgt#0cJ`*D<5%d&8#Nb-K5K-6fB{`^Yi%Rs9I$Qi{UaJkljZ8zs+wfhT-AMIqmLsD5<3!lAcH$!iu;r&jF~ZmeI*3L`eZiXhP|>DlTJ<VUEYS}SHc#?n)w|pg;!01&h#^?mRk*a!T`*!X=2t#-v5a6wQ`)4YZ*jb@_u<N^grE`fg)-H1B-%H&xhXLtcjWI!KD@CDs>~oxs^(xQ^pR^jSEy7SDfVI`sRfr@Nd;IF(Gc#@lS*DRJ_Z<6`><VeMpS#;qka!yq`6^Ep_yH*+yv^b4|_3quxlTnuH->Ky;40jpl{J9h(GGwe;%We9DWF7(Ymhr1?g>@ocd{JJU>4lx^GYr5uDF8b0iT0{g4Lv7@P=DgyWd?g+dTdv<v4c11q%TRasP(=29NDTY?g2vCR<RW*+@i0|qkC84i0S2~?bpg)wI$k49816`nfZq>;s^iW1n~qx&W?%mW@dLvA%oEIL#xw2TL7AMIF*RMRsr@)ClBwv9IGTQjDKcu8xJZHyJY%xJ*b@W!g4Uu-$F+psV?F~_jl?5Mk6GacXC1J7v*7V*#8m={&>TQu`9>x}q(9j7cO3?ds!n{Z7=G@Lu=9}1Ff8pb6$<DhDkdQ$h?t$KxPQD|0CD`7_bU4_x}5cj+NF=_+h1MTy-la71-eUL@vqo2s?k#t~T#@lp5pxQGMFB71<p0>#$1GWoU2}%hd*`>`EjV8Vu;=jd>2`WSEicBqGGVtx=>8(jm`QUlY6&l7kq#i~Mo;C))!E?`)sp0ywV^8<aCdSl6Vm-8|Q{|~ZPHBQ!Lg<&fz9k@CDJ7V4z=!4_{;A2eIQDE<?V<9~5y2M}iuUv%MEq-rb}3~c3+>&;P&tWRqC$NMCfPV^99SC*&{3~QU4`d6o>!?7K6j>$ex^8Q#>43rRfQO9mJ#W|%?S3VY_pA}6IQXy#+n|6+hI8y2|~+*j9O|H0H`_{BB~{X0PUf4RryNDfKA<S`FRo{GD;nsz!yO{W#VsDa6V@4*yDPreXc@BkZqme!Wl&O5tO@gL*`R>q5)xQT?h1|EcfUX#s>R?)hi(Dhd~n&V(>gt?;9VcyodP_Q?=d<*Kd;)*r_Z;fDFU@b?9FC&onRU5WasFu{Pz5BLGKYe3D#y{<eS6GG(m9$+qAm@r&{Sa?G1k)i4DWGdjO8Qi0~Zm-Qw>)CIghpn~6W2f9}vr3)V#>|8MRPo!?EkS<k-{ZPwX)@9HM(<cILx+;1+30A`{CX<conIm_0>^dl|Z|`NQKoWxrW+D2TDf>o<6Vvq!sZJ|ZrKDWwutdm-ZsMc-bHn&(mD8mRKn@g$Jn2t30h<r6>Id<7+LyO0n<_+F9997!=vV~<Fk5t))rbNX?1v>e3D1T|eQ0cN@Yiv3!?T;VA1|~Cxw*Xx4fmiJh6C#~F!}{HG6_KJ+9D^p3f04HrPKnglTJckBB3g5>|+XOpXKZ@31;Lof9X3_Yzj|#jHD+vvFF0)aG913p;C}hxPL5j6!}X>;A1tY$5=4jM?Q*6me;S8PRbK>930V3EN#JhHnuBCfa*A{j?Pse;12tSMR;uq{>c7SM?SYjpN<XdgqMZgLVa=~keNjVDWT3lxfAz#qgIc<Gge&F8z1-s04G1@{RuQU=ULsmh--kjbgE;DH@V`#4SfgVKYZvbA;?mWu_*H8H;GEYHLuA)@q@X`tv_KkfvDX`Vj9`SvGE{BSjg-sV0VxZ;*@9KM*6r(KpsISG*kV&$i!B-gIjMsUg}$)6Fx4Z+l4sh7}^e^i3s&hUq~?o?_0W>i*Y;h5le1hvO+ooourTm|G0sS>h5t)u_2!>Ltz$=@U|`@cQ$g>DNynm=Z;kR7fGFtzPFEj!LGDQPx@>a+tEYOMk^UW@<?U~9~vrK_66G|nIE@;I!Ma<xxYu9d)7Gpz3j^`9~54pr6|_}n>U}>p^zP_byqq5-}5V6PI9pp#Gwh02SVjDxGDBtp}MbiO6TaoA!1{ZL{f?5KC507##C1Ybn~2c2)!^;1ZolsFHRb^qu)ZLY9+rEDxVhB2g~)_sprfIcM8qnA3VhEH*^5piy^@d$!8(*1OaT|QQ*@y?fkwW2M@5DCc)47Hto<%Mtl?A+D9e3Ss`r|88cRNg<O7D^m{mSIiB9x+s28dw{Wluu|(3uX#FBCcK?jKd`MX->I<*`qk>=_ej&L$_!%U@2GK*ebahT1{Lh@+c>F<m+e5j6LG+H!2==t#a$XJ{X9Qt&xzNl5fN|V4s&PJp+me5gYt+a#=HQ3BIki*|px<~+oEu3?5_n<JV3<sXW^wtyTFdHZQbSlNrxDC^*{V=QuHVI7L?g*czQ2|93H7G?hzH_73jo$U?HDclY93Ry^|El?Lb9oEda>*?ZC6MpD;!E1gPgIe7YP~EQQY*B_D_I;Q_>!mFMXK5Yo2O9!pE`rcEgfZd_y8FO=N!#4W`vEW-hUdX&^HfZL_^lfL(>Z@e%Mq(8DtMmPYoRF5-Qrbq5PkB6%k9N-hn(jZWJKBBh>6DR9Aa^4=<RW$n4eF!w$7WGhw8S2@#+T_gu!HceLkOF&#m#u_&fDY7n7MGqlDBDK%vMn2|y2U1;R2Qg91Pr}O1G4~OYzXlW<@uLPeg_{G$(~?bV&bc_HW!Ybf9_xnZ=4yWvapAqv=XY2xNDi(92K~7h_Cmcub4>tKqBM>0d@wg4%DfC*IAYZ?kf)F<{<(|XN$8vJJ|yjJ19Aor;uB28bW9;t?5cxU@O(F*K=5Nt9=r$*UK4wig$(MkIycj@5~34YI_R;!;j3}>SA!leW`+!r&8H2J+)EJq7t}=E>|=sX?V@7~!UT|=aZ?9mcbIH1ib&%md?EVt+1TFA!-S>21lE>|@?hq0a_3MYc$oqaj7XQ+mRr@0X}yq<hYFX>B<57#aR4+_Ua1lcqCw2;&Urx9%Z|H8Z@*M1vT`viRdBgmaOXgp)+jQ^#q-j{gq<}2**D52yF@4xvuNb>unEX<{U1$Gw+`oGb|jOc2gYOVXnVf{-{9fI)5$cdOoWyHa;DxYkI9;n&&2+Pd8N&VpGY{tebCat0kaThMT@ne+x2N~pmkeh3-FnB)Jb-(CAgA}GI_wM!pF@`8n`WAwx9`$S}tLh71!Z$YVx5h5nkq<!c{vrS#|0@-qts`1aoZSXQ%)Q#3o};)Th08OuNA@4{qO>2j50}#3vr;^skp}Hfr91L@Pwk1pb#+#ov!7c>6D1B4FDGNMUKB{h~iAIN)po7}$W2489JvAx0=2+@mBpRc4wd4gXox%{{rmcp*-LIpx*A8{uB=0qBd_c+7njUsxjzIpunpYnKMB|6e1U`m!x`LjI^J6o&`DA=J#XjA_8#4FL6b$+OY8$ULHxVdav%#qN_l?Na=)dX4${q;8;BKlCtALWzA?nkNs4D_!0mL%{&6=s!sy(+tCp#j5HSzbB|MPDBHiP7dg(FUMf7hGdu;Pkf%(U_@UyqsY@=pBtq83$~!z9~y~V`mSZvJ!x<g4ofU9kp9Y5UOWoJ-9xgzPO30bUwo(z%8Cyj?En(<VeHC^X*&l6<>$t(x)4g)LL;<|bIfztfcG8Kj7I47B8m@((?8%~i&Zm(UQ4OTJlB)aJ_qFKXsbgX9iCE*2+ZFrc1dcj(Ae+4K*{cX`>;K6^<MjP1cQXlF^^~7i(v&@JdQ}HeDjZt)S-zYQMvqRMXvF6m}d?I^gmKaZy|nw0MsmoOU>2erbSyAY5)XF0dOsOu(W@i(_CEd89eo##FMR@lR?Rhd|MUoQ1K1O?`L0?bf<`<l^*Q4$g+W_y`f3s?q&?aSDiW0YdL2K#ur22{b9gxDC(^~OkRjnNRz|{I}gcb+AP!eo*3TA3MccfUiiCOO+FG1CUfC>Ct~JvE6G3|x*zK$p*WrGCDh(?nC4Y~Fo)7h%|}+tJV7fK!5IBf+7%g_<p{&3j$l;R{?g;!d^GL{fl!&rEcAc{u2hYLSqui~@5|p+En<2p>2a415^o8qhMJ(N3+Kk+nrD@oeD)n8e8((Eg<%qpm4?5Z44Wx|V$=4Aht#OG#idcW$%rYvqMxa2!##MxN3${l!K49fEStwtN`N3om_iqWX_So~z&ObL?z?*H<!fge;kA|#Q22M8L8T3w`bQtJ@Q5)x2K|@~uWt>U4w`vbH&BQe5h|RM(|Z5KrNdk7v{F<=h1OW7l<V^vb;?_)Or9)R%fRi>6S%I6A*-(dIkic=vUyOsv7<riq)yuz1HEoA;#Nu2FjSb@Qp`%`Ev#)`k2tRF$)5V2k=*jx#C7ZfbyAb8rx)#An4sjg#~NRP_|zefnh>VkLI*0AX2C=Yl&|c(VJFK8o<d!bwXQ<{6zqW0Qn97Ty7Zqo17+NKI8Gr3Mz>-HDN3af{cm*e9|(N_wi!<zHmPZXTW(;9uDb0(cf>^rTT9Y_FzxC+<n6<(<B<h9`B2C5n>4AAiM#fZNI1vb|4SvsB#vIm)Aq5Ia2tD~%zxfQtRJZk<_Bhk=DM|fJycRt$*!O`pm6El$d{((t;N)O*BklDpCu9M7rp6dq(ejMh%G@h5ts|m7g0?XUb}>LSC)lHR_+2-D8h0UY%uwz7jy&xnwb%$%WvaawZYU3(k3lI0b>J|;<A_6_5?PH<?xLNLAGCyF{m@^0AUyIvHQ%FsS@Q9eof?iWv3<!QERq$j8~}K!)}N?t<*dTfnZYT8vMdm4yj<38bS}xn0e3_IJ37vvbMqwawLs8=7Kj{!Z<7-$$vY1QE_NkTG&@kC93v!O0$-3-HKVyRGZ<i)y|ufvS-z}2C85uwX35O{IVk;i*O%e3TC=M_V75Jk_GP?hY50DI^9RAHQV_Xfb}TEU@Xhp9~7}VLb0X;B$T#IucD+{L`b6~E&yRD7L=DI72*~g7-pD|F?NZSE%u*<pO+vs3F$M2C~PL+3|IT+DGnp``|q3L3)D&*wn!lJ*+J|$2z3VyogAO9)A@TZY)RU;m9R-bQK(OLiR%e+mm!Q>oE)eF?g-N6JEm}kA}YBB&u{&p%eiE$qJ1=44D|{ef+c+0H;m4t^Uu9Ou{4;xIcA&NL-o88qcc1iN<^dz--o0X6_#-5tb-ySzmXXfKXJze)Z(Z~ROWWe_h_@`MxF{BYHWk8U%$XI)bP8y%VMDyZCRH$_L4p81;Nk}zY-YyANh<mgy-4Z3s*3HSGd%u_&b@@)YXvwdn0l^6joNZ^B@moUWBn%Tke{DiQ(*iPWT`q0NGLz(qN(`ME<n|ZU!KnaDT>@f8(W4`lNafH6rOa3Pg3Z0AU<9F=j#dQ%?W8n%!xmt*&j=c>tR+XGZ1KzFnzb#dV~s@in%Yz$b6xMx{OO1r#R4W2q}M<ab^-#7pooKS}xB8pt5<SThYem^43-M<{#<>g@tq*Pa%UQW@S!THnwa{E}&1`6i+ViASClr`5b7^Z&CgmCzf-g+pig@0Vj<tL5LOT#6a3G}ov=L47(hBIIjY<X-ubq_>xoGkL*QU4f>85g<Pum+()IgldORXo3<D5N5igp{oET#+FVP3iM8vh>-?TMbw;j;an>poSOLqHG@R;%D~lNs2V;wATRU`m>VnvIiVe`zpK^iU>#BsEO_CG3Fj$vRKoQ5xb=IV%*^}x<yzu!1{#VFq*JIwFRN34?(qN7Tg9-Ylt4X^jlHPw@{a7`&M|nvCmli+2E0UdH+*xLV06hyuTIZg-zuoEB1qiy!9*vm2w)HmkSzcYGI-mKRFMmjwvyo~!V56c#z{?=0N1MkvAc>uUEoOLvaqnul$v86a{Qrc6eYyt13lt%LG_IQXX_C*7bAk$)UsSJaDXj)t}!+XRJ^Pvu&F8uL#fih39%vgu+}lrt`GBcvlKA-+?41V^6|24j;irrFBMYI|G#RZa&<C#ud@NKS;!nFkiKYj3=<WMxh?M>4|rRhG|)&O-4|1zD}2C6nV6i{*pbAvlbxH>^?bZI1@twiH?x@Fu&QrBpkNRZp#EHsHd+6~JYYmNSeO=g;4O#!nO&sq-(#k|=*fvEnB%h?{Enf6rPZ>lQaoW50rg|;4O(17FxFF?kKGn#Z>7Qwq^zQo9Ym6-W@u&)&5XXtK*Xi;=oN4VzWZ+Kfp{sE<1@`(mQl%~9tDZCwQZ887sU)MtTYefPI_YPBCzm_F@iaf|GKjp3s$CSHSi$H6k1BxE#4$MmNZ)Hx6dYr9Zq|Y2v8OExq5a96U!(&9v?|W(ja6l0AUnLg0&|`M`mc#A4@1pm8Bqb2KoY1MmZ@j093_`%KW@uId;#F7jRV<(<Ivb#0zZdtfM?%Y<j9o!N<V^V9Kg8q+$m=w20vjsRHrtPhOziYYkthC8IYX|Fvgwc@hh@hB!AlyPUDR1f?RVCmFC4zO_o(XpPnUWIdy`-2U`796Xr5@fMtCSG?*@hKtWG8svb?V$v5)o+53sfgrCP^gYd74^eDcXYK+3;@IiT9(7e;t%++^;Dl`l@eEuSsZACds_E$;E_-MrXpaBW=d@G)k6@bRN)fXw_`I+<Low1`m}q^f9OJSYzdQfRIm$dAoZk`4NHcB&DMY#5VA+dc`x7GRWjC=gK@Su-Ta5$hzX6sMpyPB8ZyD|SJLR*6hD86!pW{gQ!L$ID%auJurk2fX590#;OAh?W{{7_2eNe1TDT&WcrJKD<s%^eVY@0Cs!dMbgH#=yI8-D4b`9NgIC=`tDU)d97<QKD7GRY0L%~fLONveVPv(}2nN<>5nw;{i*uqgAw$i-#Nu5tt*D3J>W(*iclUykO2tI_7Hk@k%V`9P6C=m)An+Ywb|<I*~UWnQ}AGIKn^9T|Fp4n&P-=*Zs3DLO~{!C)0j6^F_5g|PKy9G9|o)IX0vJ%#1SXg&vHmetwbT@##*Uz-3y!lS~y=mLQQNJeD8GXfVl@|DJtw=;t-XlZjDXk!uNTOA;N_^Ieal&?B%irJR>v|`dB^DadQCQzI6^W%YirOQEA<AJTp%?VJzL=r9R?fq$eHVnfH8U%x-NF2<LM+FbcTeT*rVph>n)%I>*K?*d?Qo+{|_Cr%p&l!%DQVGkUkUn{(2aihs@X|!#RB`B`dK~%&dqwo#rT?N!7=Yh6bTFZI0#<4}z8CX7<`+XO<U{In*C|u+<_IO!C$UU%SoYxqwP}UilO1dd^o#MIv|6c{3^gKD8KK*gZ8_JAITkYpfBuFL2M{szgGG5_{@@O{1To4p%k-CQK6LG9N}nMy{3RSYpT~w*G62LZ9-H?Q!(LXA>5;K6Dy-K}x!rBijZc&v(gD~*63uv^yIYD@nY^ZE8NHv76A>tKK3Lsvg8lp9-g`5Ie3kE#q^F7=Q}pI}ZYE6D1Hod35W}AP&q<SFkxpH9M#vefmWErBrX72!|BOAma7LpYm?5ApAgHlFuDX=zgv37}ZERss>cr?62#*D#c6YSMMb~E=n@?y{3!`uE9%#NPr%lVEu7sH`RN~Vd33+sA@xyHU+tvn|i9<X5Tei%;?K#Y;LUQ}70G5t^aKbr0@w}?xX=j*Av~Z=X^{L{bidXji-Lq#YRw46+AANy;zLnP8MQ3^EPB(Y&1*Dr&+x4zu;)~7dY!MHOD`Jeb9S*fTf8>JrfC&f|dAeSii6zcr!jMsfaPKZ)8DOe*=3>eH{BUq!-k9kLfhTvvJDxVbi86GIVHf*u=C-xdJ<3u!DhB*ilt<+<Sr;=pQuli(y6mWHnLqP4)h&C`cR3a-@ZUL;SHjw%Xh(p-F9mySdDd+ZU&au5j;|&qe$2H_h-<<eIAQLMll<$VOh2*d7`Yxe(?j*Fz7rEqpuPwoR1DU8$FR)O!Q6Ljd4dG9crbVoqxaUj;X5Qo-v&)Ep6hl+rb!hu3>}?7jz4G@ip4(<;M&1h!oA}h=j}}D-_M9=RA*RS^O~Bm3q#tbPnb?^?P7rOJq131IANarjVN7w>dRAd)v@6L)c7!~J%r4<dwMle$jqd~gkrxWx|361I1g`UVCutPE9ob#V*_aRAMLq@W2-B|8D<c8Sr;vdX4mTt*8ipvZN4yezNqrR43-{<ij;z*Gz)q(O2f}5@hty(!hJnKP{$;3oUBaLsJSh2+h|_*OAj;=y&Il(AO^YDxcT7x_86sp$2Y&z$=Kt-dF$A59@rL_<n75U2jWh#+KzO5^fsPRjGd)SHiVEJo<v3@o{FS~+V|YEdH^7(*17<P*3Nt4Z!cKkbSngJHwS~ypBYdzsDilc5-ZiNbz%#y@N*RCvz{qXQps)xX=cBo>1K-5jAl1N+j`JylpY5=R?<sp<gSk%QxyDiqbibNQ9U`VD6rtc3sq?QSrsvgCcN2!q$3%I@9)PnX!4dUE)_huxcZapf^q9PF>?haN8}R$qPE%!%C#mxI|8m5QI2@$9&Y_5;*REKl_=Fx!+hdqEmY2sy3KK#Ts^!PF`%;_sX?$D4T>~?bE4>+Z-5##W)~`Z`*w`d$sCP2N1*;9XB)JLrCS}=RaeLPFF|!)#KHwq*yj8#>5>m13lGC__Z?UzOw)V2PaqLy?!gqn4|hSQBsV-BZn&#W2(MbKe;1rbV3R*D^fmnA=P=$`jsl=HClX%t<F#!<B05+G^i^qN3Cc|Hd_}N6$Tq)oum=39KMWkWo)ct66<#Bt-~n8cNjSR3D~FAW4GsV_oh~{0XcjzX|Il(Ns^r$jQwrZFAm%ZXoju${=Q<81xDyy_|4BRDY{`irtImvF*XgRSR@Rh)O2vcOtlN(alpG&zr20{hO{-hxvc+?zAAdfudC1-R1%hV!4EZiG^6|_st?jAZHx*jin+=ex1eIpQ;W)G_0MH2Y{Eqsh<A6Sci1Z$V?j=4pNOUQ(g0<M+!~acV{+?nMC8IM?=o-zx8Yitb@yQXJqhlyYkA3HcGYUktU@NVTo`=Cje}mgXNPDblx;kG=VO0<h`t=VB;sRw5tWW@o!rD0koQ4KLVu;XdlowdQ?KIAs(tKrR=lw%n_<w&%Z1(62TD+2~%hHZOTSD)>eMX^tCD=KLju?PHCodakxbIU30w4kBgXbr$+rz_K^={P#k6c#%f97>nDQ}GmTPpT`Ut1V`&h6aqikYO7JT)XPw&JqFK(6xXglQIM%1~_!`=q((3NJZHtD3&<SiJ21;H@Nc^Cj0%HkXhH8Kv<0QLF@n6?x%`FJkPH(KiyH!fyN5#6JzWR<yeD;kJP)LTy%C-5^|0<KzUCRAa_UvX4|U3;1M6;C&c;REh@>6o9;j`)`>ITV1=HYb9GA5zPW&tMNM*hB2Qekw1L{i?!#Cxh$d&I8EtGTjBhlkN3EoPZ3@f7d|iD@Od&sCjt(PcLE!<=a&1b$VK`B5$La@uE?oA_#X+|V<RwkL6SQ&>9oSVl$?$!tlgV_!+U+kj*~fD0j#<*<?w#A=Ts`ZS9BG{&j0uJSt*nd@Aq8$`;JcsW980rs%@pn&hNQ0;w$=9rAMs+1k*veF9T0ez*rY!<1ez^X_pf4>bIN0n7SP~Re9dw$>UVyq6?uT0CSThczOFRuSi8(WqneHA6M4MQC$IKkpNbDsxA<DI?dXD6sY~ETD?jQ$CQf-5ta&1z%eeH3eQj`DP>A&@_TJpsP_T@zzP5yj{uASuK*7y1?^!$fn@c;?$dY5C?Tt^FMHGoyQNh1xe%&+-~PY)`n=5SGs>2+_sxe6RVT-H^;J{J{ouvNG(n<3K}47!-k~$^uIu~H8FzpF_wu^8d+&>ocdCrDpQC*3vpde&G4kwv3?skGxv(YtM{;d_Juz5|wXIB?$VVKXWd107#A8)0VYcl1m{+df_O1GH#)eUSI&VC9Q(QP{sD_YT_^m2gMmgW-+jaK2`s}|5LvVHbBg1zY=X0s;40(F=huTw0jq>9<w@T=w=m)SJBp?t}BOKk%uCagL%9S$4pVIZ`#-8&Z&e%P7J~*X9=(FQP$PM3lGC!%rJ3;ZaPW6uPN&g60`=5mTyvkEoLhoMrN=%xXOx{l}^R~$+UvJ}m;BrmpmTV5#4~@-D>U3g+ldDo$g#_tcSYtsj{x&XW+4~Z+KTdUZT?b3ftz#+|cec7#ua~XZg=1xsi8zcc2g^DUVJ)1C>S}EAQW9J;4pquPWcA{9tU)T3lJZCej7$VlT*~4!FtR-<A-xj^fbOuVP^^xWxh1!eR?uM?rm-O)!ij9EDk*7hf^@pLATfZ<<%b_tN-6s%lpLMoHguLVs?-Spz<V6G6{v<13gWWC@wu9TYu5YdZ6H(7m_kz#G4m+PJ}kC`C)uO@+Zv7BGlrcLwWCAGt)?@h{dk#qlramJom_pR#$vs6xc=PrtjwV@_CzO}5YW>Nra&PAg^DmqG?Yd%Mlv>@ny2tN`_?^oBPb5b5EevN=i7Bpu@#imuQs#R{U8*vh~xaaZWJKnxRUObY!2BzmzIEmuH!C|=kYZX5Cnz1yt6AdLo*_hlq4y%1{qx&U1ec#Zo1sQ)iJO*k1so{)Z5jXM9eb7g@d}ecPGGEsM_HKJ=`4QaJsk~0ns4V9HlrhZ-QuB4rf{jp|tqnT7<I3D-|Xmk_F>GwRB`A5Ebd<wS$FtcM%0ZSzZIlDn2{1FUhd`(iQd+BAngbWCq`q^BY>jLFXnpWyGzrbZiuvc%5K0zdtAi;#3Dn6eVjPk5kpyKi>oma=YDtiC~q*76a2SCdUbtZR=!YIod^HVnHxk6NWA2z)yuhd)m=D-LZKpY+T+r-a{I{+rn6#E;?JE-5HvcT4ZOPQx~NcFIvGQu!MHNBK_iQZ_4mFu7_eF6>3$iQkZ|+EM02gAogmiptaE6rzFr~U2*cr>)0lt^~QkwP>_sf1B8>e>15RVmS+-aFMSK*dCjfs-mT`21NvCGVwl~2<uZ6Zu>DObu0?epK$5r(khi^^8Bh-Dxls0!2o8KU157$Cz;G^!$P-j)fX8gVH!iowfpo)~CL>0kC^S+`?iFf}2rwV%SQuF5iLLjU&mO`&M>kD$^ocZ%OmTT^eQk)~%I!#s))&^{l1Vn4;Tyrm30(BN^W*t5R_le&ksQjKifOo$rB6z`J`in7I}eSr93Vk9WfK${9iN8S;=QO~TsbmwFMm`qfnJfuJyTyl$`|OTrR74+sXx&bB=l1lO3s}OkXI>;DN=`nV|dTa0Qn8j9_Kph<nJIumw_q6&_?Y{Q`}M^axn6NKWs1|kR63?^qr8>WlmtFLN>o(F2|ELyaG1LK?>P%J8F2*1f<H>3sIdfsw6|ICo+E(7rzr79et;mKn9wuAVZH0y{YJ~lV=)tjKSZ;g94h(-RT6t=L<ked2U4Dy1A2EM1|FQ(XNSPs4?ZG1!)?Awu0n^<u!(<B;_h}5b`ykTqGxpj&o1r$1)Wy5QvED+r)+Y^bLUjy63qYp<moXp9l3dQZ@xV1I^UXBUr7qjTdz`q)k%v$S4{Ej0%nLZBEEsF5Jg`X$yEa@rg&z!B>9Br~>RwN^mV%Gw@iMxfvT$@wjjp8sGYUG_+GpU&(PLJ>|5dW_M3*(qv8s)@dL|06GSik>=_LV-7cT(w$kX5t|UPI^N;Aa}k2SbJUBCMai;RSh5gP67UVvMuC8R0uH!Tf@o-Uqi^x>Rcg0gpyUoj20}lv#Q;J0R{GS`3J}Ksh&R3HUml4M>G6#xJY-iZZ?&l^&8G;ZBWEp{Bd*~N3fXioD(ac;IFP84d(0q(9~P`ubdkRi#<EoRI2dOBjU4VlOj32kqjs~b9ApCSw!{n;Wj>&z3pZgPpRfp>3QI4A7+%BH7BiJMMb>C8J}45Q$#lW<<RU?Q$G39<6w1MXqY}uLf-WmA1*a6uF8%jxK)ZH1Q%2I(G+#rw7IPm&oDdnXpp%cRV~FbLT?QFbG4TzEN_vfno2p#38>w|RW~<m;i%!e`apoH`)-c4V{fXCCas(p(I!;+%T~5rJs)S~yv9)^c4GF{erI`+0xBn9%IPf~5>O3*KDQ;rQav+0!I>ZNOz+w&evd$D5_6zV-1g=z5dR4=-YO;m67>?j+KGWnwr1x1d)8sO$A^Hgsac4Z6FD_VQP<qiEf&DB6HHDxo3nx5=Kwz}r6>bIko-5!1N&NwT<b5A!ldr5{oTw404pNr$2WxKMC9dM@BCr4$jt76Y8NEMe6Pq$LSh4~YD?~#-hLBoI>)c#EJmo;4(bFOwH;_HlwI)=M{KnKz7!eBqw?TK9A|?VUdRx*}Ih-Lik=f(U5JeSFwOQc?j<JDQerMG6$5PUx#x9plP>`GqZ~1~!Znc{sQucIMX+?jtHSNOXnMx#{Wfedtv@X1q#QGLjgP_DOWMIB<`uG55Lz9F5Ha|Lu&oQNf@aw3)r0C0qx!Mvt4B&nossVQ}iivp+Lx+>(A;#dBCkoknU?{t4GG;^PA$$E^Pek}&n@Rlt++yTR9Qeku2s2#&0fuxS;4KB`M54<L2{eqB*sJoEHc}|i4zYZW41GK_QGpZM%E6{lK4BzRZa6Z@ZMDo2eZBhBa(OQhm1!(6#|$(>7O$A}xSAMKL`Z(XvErv)K-vI|x*u>X$IARKu{D2{s|EQ5c=iYGz4cLy_7v`Slai#;IE%pFrut$q;obFX0W0tMXPI=mCD%$gY9UeoAp!^$qEkZ?>fwy-KRj!87p`Mnlw*lZi$)M9$|>7QN)Ad`>Re}kp_W8(5assWvv(4LZHD(x0S(6rZ6Quk4t|D(7?{r%2A*&!_eRJv_i^c#q+E~F&KA~mgGgY7feMUEIv;~3*wDygSN{p7VyYTO{elr(4^!;+*4vM3jNk7iLD5j>BN!KS8HtS$WdU9%l*$f<Axn=jL0!QR!ms;MR{K`5CnuRG8I=(&GeHl<^B@7Eq}?+AJD=4$AiAl%l2Y&2s4y&kT9>qUbvO^la_`J!R32-IyQK@kHLOlsC?BgvEqvJ#LvI~3r{|$tDI+{FXSb2vHt^liA28W#CXXQ(N*iN0_S_kp1TTwWo&S{my8nJUXI`{_H9sPoXo`_3AU7ZBR&~6>qroqZ$;JSIKHg=Z9rF?WJBsQXARfpURgs_4UrpzTa0=#S*X;K~pgnX!2NWOcafQ;T0HbT%#P%a^!;u))wmcl!2eDFs$`ND!npqR6iLqq$=3lKiuH)RVZ1f{wQ)Ex@g4v#;(czBb)h(?O&r*~41GRC%lUwScr9)sp;#SyEG;*UBq9RJW$G5xT6{RJYbt*k*q0mj>j>5JwV(*40poM<FFb`Fp;SYga8k%%po+#UBBA&FKvL>#U2Rx=t3%$r07N_-bn2>9)-m_4nlWE5%m}%ptOrdFd_7h_?)_6_Ev{72}?7w}drj1x@+Qfux+Du$3oM!Eh!v2}-WScVJX=Q4D8KWn!AVF;>A8eq-pMVaknbx$f*M|5h<;#@B-CTdv9mvyw#C!WvNk9F@HK}pm6gkTIDHh#8!r2PD*(S=!odI}{_9+!7x=oPk^(9-M*e_pCTCfBOWdni`v@WFC`TFQZy=xo#PRSpd7So5?1iP+Bso!sOx8+T|4lcsY&RTq4rPn|&o%a6Bz;O-0WtXd4Tgz$y*pNQ`eB*SIOu*|gXs^3D-Yufc?}V6-*s2*DtPr%+T5K=o#k)qK-!WDNb*Bg70+P&1;A<u&70P9_?(80_P}_Ln8~==iq$IQxohoUfIf24@i&`69wW;Xo;}dw>Xsax*IxA(VT-TE=^^21IojRU=GKiot(s8XN<!6*)X+SLnq^LWXShpO0YpC^_i(4Y;=vUJRnl974ne8dJsio^rQF<_uPacn^&wF2hLUKyw%#*<fU)!Fy?oFG0?)u`l11`t2-v868g!fVWH||fkCW`6L{v-MW<91;r4dhIB9qj{9j9?#BBXWbQbxe7$8)t{Ir)fQW;=pbcW;%y}az}C>Ly2PCL(8I$^LO^8LWr|-Fzb^sm8V6Cu_B*SC+?ZkoMM=B8N_K(2Uvi0Pu)y<zL?Tq&(yjiBxXvVGp(y0FF|X)t1<0M5Z`bl3@!5|aps;qR($Erx2?+6m{qBm{(783k{R~n$Mlg$NRN$Ia$L`nJ9a;MdZ4ZWA{{hU=Y2bPBA&7gRuOaavM+8#{q<x}25t+va4nj=ObD^r^<80}R(oD5k|(#y)h4lAEGZilJMuXyfE^dLk}ZTsDiMy>QVHi-U1{UuVPwCtLwHi>Mi*nhM}<^HDernwDL=TBTzijnD?d=FSul`_EI8woM*Q%gi>fk+AWncq$y?Wu;AN?BF_x>V%6EtF#cg634LYu1MDma{<3?ktfwOs{9u#cD3!zbH=qB@D39U58<Rv!F%gy&?Di>t>pzl~#(2nBP7G*f#263B{r#Hx&+=$T78}tVdDEUyU5LiG(I6TwL)0B*4*attEi+#jn15-K#!%fZlh(|}SE~>c-`3TxTJd^dTL$a#{>S`h2#~T*``@<Rgr;c``lp;%oD}y}Hro+8o;gk_iZa{^)=`_MKUVb_Wv^3}Y^cvOK5QvADQimX$P<x*F3qX0DqDk*sl56hiH(~jsJAdtEmmnV^4Wy~B%fl+3HyPTYD=x!#0?7@>qPWhNX+N>?F@pgDny_sHg=B~Py`D(S`T)HYcu{P0q?IzG&XFl-(8PL&zEHr^tR6@B1@@(^fD8H~?8IsjA^7I@br|%N#Qn7_4kd=o*~+Qv{bd(;-O2}r#fjxrV@lt0o#XK&&*!Zt+z`MEa@St?_D-Vq^Sf~DBkG6l?)<f+jGkk$%{SMxy%i9M$r--Dz|!{^N}7s>hMvw^d|}Gw6g>M2KzXhHh6p=XVM}9hwWcEO_h<2R7!cyr7p&3G-x!DT%W9zv2nBr4AN41ez~JfpG)!!00J8aID`}oQniPK757Z#jF=Q!OW(CRM2ZKrx5~O8DP`}ceEEPoy)2TA%%e6<jdDa4&zYfP+ug0DxtI(*L7z;f#8B|lt#dOXc8_}X+W9URh(DBkH+ai-|Ebh66j++}tIKO=jRCQ^&iL+fJ5D4zk&wsGyiQXEUl<IF*=fb546IRF~G{l)(7)wnm7`<P6SFtZ51kIEk0GwUTCFZ~zp*E~nifMK#A0C!vjeZTSy6f|rGYzRH8*FtdG%&+$R>yCSD!NCzb=uBzr84xa8JIM%+g6h<v;x&sV;E6d({Dp(pVSBYwM92f$mhF@N--pV-aohQ0D*;KJ;~Xh=fi5{({b^>6`<T%x%+m<vv%ecj?Fqmh=^}Nx-TJk6qtv{b4s44m`tw1UUHX%nb=-FJ1O#2flf#|3n-89eVPOa+5M@?Z*Bn)GI0g>Ns1xx!dzZ)Y;jGBoxFd}aaeXzPd3v6r1^QNWwK5GOEK4h^t&VqT?g;UOMvM6ksV4yyDl7OHkJ%6fMk{<qv#pIK{sr43CT0<M^)6FQBtH_?OeW+u|*=csD&;V^Y{?dA&-OJLtWZI9SV#I{jsA8$}x~<sK-<o4V^Z#H>^=z!1ptnCazK^#(_cjI=L>uUc#i+?6iS%V3dwxoCtYD^wFS{)z=w<&)th}y@vfZA)T{tmHRb;7<#Tp)a8Z>YR~XPAl(d^lDY-x*Pjpsj*(y_<;fCl=UsJ?2N6<e-x$2~19~UzHAuj2h^P%{d*(~y+^ud7UGmFM9!!!4y)W1orESmJ16t_+YA1c30(+5FjjWpU9s#UOB~o_pOfn;XlSD+BL$bf3C<@x90|7h(H3L}#>@3-Nq949#QeC1HWjrj1hy6(WOGFFl7Iac4b;8kjKmi|&l7MNNJTOfoxGZ>V(2$net#m#-DislS;Xo1|JeV#rPlV}Vo;P}%Nnf#xs!-d6f^C=TqOzuRmz`)hjeVQps4G$db5-KzvZ?M!gDr>JzA<Yo`mVB|t27ed(&vQrqF?%imlaXs0)~mIRt^XIEZ6EJ%5pQtkXnIJp>g$#7c5LSk#3=zQr)zR2-k{fY^>|ljtGiE9opESj3|`P(%~EZd{;r?<70Qh*Y7!Y?fywjG}WVWRG&^#)e3|oz5|IYNMr)Q=2GEOFO4}I3zeN6GcQXwU4;di#|5~fk9E=wX*=2s7gL-hHp^TjCZlPZrfI?e!D5<1YKDvLSdcm$jR|k)eNmv>dt!1XC?;R&Y)~dkbVcMqM>v@pi5VvoN_^zD$l&c(0zROjYYWT_JRZBPi0!hOK|p~WCno)XNYi<z`1l@R^f^J}`+wi5027$7m@N1RI2BkJfowVe2w>T8HYo3rKmwQxmG7;G4fut#$5w#HM~C{;fZZD~Cs6Uw<!j?{kiR=NJQ_+dzV7HDxBvy1O*BBJ!U02tiUMRF20}31;a0eq@RsQv;9|ms)bZ&2jJ-hy4dD1#qI^#?mpS2vAcG6?#ph533y`7voUQ;5g%f2{roe>vshiWi5bPw;F`6a}4ah)(z-IKiVVsX6lq@NX{hWJxgwH2^^WS5JG}6fMJH~&8KIO}Q`cpc;$h0TR`0SMX9d^S=VSh(BpZxY1KRO2{Y4<ZzI_W=m37bxS?UPao<9qPE*i6~GWz+cHH|#0Wk25}J$Wrp_e;nE2Y|8B&CC{B6ZT9Do#&4(d-=9YJ#~9GZNFh~11x1Ak^|^z&QRL{K??<H+ZQ7ar^*?6n^lgYf`q9|m(jWHxIGw-gJG;YvZ#d<oawDbe3^DrNoUtWS7$Jn*+?b7}FFv=F9cT2|9N5l|vA-!x%2Y!BC;8iHLw?!VWa`b|P1&XN_Lu*lb0T#b{l6b~^SgJ%cz8?ZciR2tl$16zWp?lBmwbNv{}Fw7RIs1`!A+=+g7z5&Q+oE9zfCX&Uz%LlE|AmSeBPR=qjn!`X1AeDpy3)rZVy6!(Lpzv9gNN&v}Vh7NdJ99`k>36Mq0aO=b@BeL#o;k^4cb{C-#euvg$U-e2`j)k*SJ)7}+i84bBK*tauu4$Hv7u%7{YIc<rFlSQ?EKEf&dnIFHd4JF+qQNUT@Qr=xvq35toim=r%OZ89-=8DT#swTsdF7Fpsaj6JufYn}%A<9=*VN=bXtF1+KF(l_|FHElatOgrLj&p~eaXq4ptzVFwFr%MwwEgKXIM|n0FI3X0;F(28rS9==C{|~mt4j57|@+=PD;GjC9f)1kjVh5C|tlYUj7yMW)$*L@?u1|j~{zyKU>r-)f-BtamFhW=Hr?!NVa6YQ8OsmIMYzs9SK}f0O*zq|&=biFJ>XD;#=D8pF`Oh~Yg_7>{{_g&MOl55DDgS%=&yNy5`XKxXc{D-(2%Glg87uJ}Mt+dC%lP<zPSl;}Wa#mq)DW3WnnW#$b6FzL(>6x6whz=~(h(VqcX3|xMuteWP;Zx4vP>k0LH!VM?R8ny#QwX5)%aq?(D2Z8<ZX)&QcgX%9*NVaD|1;E1>3t?UD#~6y20RsjXpl4`Vnc5=P`R9y^vvI!n_EWG}2E0Nwu8MBV3Srfw1=8da;670~2J+azND&6JT(`#<mKvArY5vTjzC)I$O=HNnMiGkFAZAmDl88X5|+M#pBj8K%)5Jf^fFN_!o!+B6)*AAjv_Xk8mHTvfDj3Zc`8C9pweOUTUwP%$s}P<O@>RO}L`7na+AwJQiSkE7PIkUvYZ$nyH-)C`+xJ4OlM}2A2(uvf%l^XEfPpY&W9P!D<J?G&-<B^?X7;xE%n2Z|B$)?xa{k>v>I&lR1$|(<FsWl6emi84Qel4yV<R3vDuiz*MP8s*|bWscvGyz`{mGP_lsc*VOcq(%?OQExB0oqJ%7wFhA$#rVHAWESWe0gnEZ@1@UlOGZQzlG9io$qa)O|wTu;ILfa9VCLh{_!481>V3va<U8Lx!iz+z_60*rT9k&;0uhh}nl+U}tb~NsUf4dtl3?NGtfha;(4T&mM@{rVsCTsVn`i7sz)fH;*Mf(2vw<`ovL94P@EO95xi{bf#BG?@y5AM(v29wafvP3XeMp+;MQL(C42vb#7C{tl7>=Icb5~y}8p<b@4T_OpW)@*Hqm8QZD+Z~oW#2NzW=N-D-gYH47>edKhYADnJ<gVK}CBaaV2*WlCg#yA<APh@E(x}S<2~|Cod|V((M6n@?1yMvqA<P65Ox8ja+A6Y8BIsuWU2pp=1bu)2fhtui#GX~L_>H&Gy{cwiSmZO|2g3N(V(uf2-0`&2j$rjzP<ccZB;w0H&s0gqf}*kWjmrfD0yWT+kw|SE9QwMdv)HN)k%3^<b;~xMjmIN#vTf8Rl0{fS>RX8b>ITjTqtp$BI_!$@cqqsGVOcd%+k2KtZPVPEZP<lrLR4mD|6N%bWnHbqL3-D2d!6^tc_bL>Re{u@qCmm=pg_SANf!pC;iAy&upPw1%vCiRsXe~7Qvm>(N<zJdl~`6!^GIZK#Aeo3S6c-2K@y27*H%Oojby2?hAnn2_HkiV^|V$&1=aFksX)4_Mp+-$2gQoDvKWyH)|!P39@TswA0H6Q!xg$P>lVjlO_Y&=fk9Oo>gV%mRlPv4t4S<T$WbJmQ8i?$wIt3*#Zjh9NZ(n~|2I3YU7deUtL#-!6K&<HKvoo557nk(HL6yd(R-K?p^7jfR2m{Y*DjY^8|rFQx@e)e_jS#Puow|mLj<YmM*38gZB)!uyp5_b@7vl;-KF$Nj*H#Tee5<E%u=91saU&r`#s^do9l6*lU&Ac&U~;-{ot*lTr4haMT+K~Cc<?%=h=uRw7r^+#+GNHJ}efApJl^e(tAh9RTH{)#1R7bnK#Rt1)^OU>FU_lB$re#&egS8*1*RrugZyRm{P+zV!^Uc$A8{5GViZ^>#(|BI5m5_bbtEqRZJ?3Gzh&d_SsK5TO6yZsk2<tm>pBAg9C@E?d392QQ)_XT@8^c-;+-Axkj?xw>_RYnLL@%ceZzz3I}g0!cO;H)3`n%!T$Z?<muvHSM}Q4`fQD`gZA^K%V^j&nT$C7!6F=g(CPd3Prl-xjN4B+S^VDS5Q<9QRZD6_c`61c;6$2_8rhxD7VG$ka5|X~g;g+W!j7t>>YU9NZML``+dQ^|3w3#P5VGmiP1|fn&9_>xPo%aa;;KuTfK6<B&a~M`BRT<sN2_k5(L5%+q|G!%mO^DMQkG?PEgQ{~Az>@aC~I5BJCZnRNW>#_9^M;Kmc_kz!7k`d9YyeSkKG9ynor9>VK>q;9gsOADD6dy>rfmll>f#g4u)kQ+w8%J4-t+GdzUm3*;O-*M@9w)hE%HukM%%VVByKA%*p+Ly-96Nv$0u3)5yFtH=$OtEX%Ud1q;4vMM#@^ZLTIYgw!ajeJqmt(J)1`p*fB!2C8Z%1q%=)U|_H?q2j`V#W0~FDQS^y-p#i)`Q5EaO%(cV4^~R_yvQ3UltD41$Nk6~>#*6{NEI&aCX%6V4b)lKlp8{im*vQ!N@GQqLZadUgljoCDoG`g@IThb5H@m#XZ>S|+x_%FNs>O54@r`KQlfK^B&mWz><1wR#WvTB2d+X@3L@eyajhF|LTt1rt4CSTYB#U<O`ofgC+E4`c=tooHr)j;Xl~o~vL0ngP!UX{J`n;isgUZ2isr$zOKYL4hAIjoRE01wT8ljEC?p9df)Z@7fqakt;B1zyzoS!DbB292j(*7gkvQXH97eJR(YGOgylUViOM@1<5wc?|dPOxu?~TL6PP?7FiPs%=jy&OwLJ3IYY)+@7Ez#W*Oy_$b9og#FzRk(*GPZ<Myrh%uIH7YgCtS%7R=^k6VaNI2eC?mo$*h=<J3J~VnnF%MzZ%@=c%D!8SQG6Q52ak6QTF_8xeq5QHhKpJIbv~}O~XVSW-mC(h5(kS2iSuLBGE<~jCis}$t3PHL<H$+KSX=6uj%r<8bNEs)!rejja2PX2`-bgt6l9$crgBySH+|UvYxj=<H6S*;k)RVtH=F9NX^tvCQ~^PsWr`q)i!8Q@nL6V7Z-JsL>-a3wvX5#;x_USSR+OdEVfk$Yq7N>(vdYRO9ACoo@+f<^;FGj%@TR2W-e_xnMYQ$(T39^luPwtH*6$Aih%5ATdkR9GvZ7;MOYBEvmFjYL*ua7$Zax>45T6h1qdOdN~Lv(LE9P(iDE`1$~Z!yjMHI59h!4($TE%wMO_LGOBB*<tQ4r!*V!$a0RRB>0n<PL92^qJB=T@H7z&akkK{dMg2~eg&?MA2ArOUth(Z}hn1RNC0vHg$00IC20R<ok{b0$~85t`UGCr*~NK8c}dXU=Qv!o<lrxeuXRr;Ttd8aGUmg#Zdz(0W7AK*8GfALNMzoiTG{Fd{y^ZG~Pu+6(oUt2^JZ^<%Q2Dg6z1Z!xEdI7Gr_~|!+tLp#V**qp_FMnERidK6+-UHMB+0i$@a;2}U@wr+^stPSZ{=G)TtYVo;yME8S4Bt4Tkm&q?Zcuw|Utz7K-q396jFgcMdo=r56;R~0&s!QxvOWIF2b#g}KpPnnbRyh+m{`_Tl&W|cGwh4qhcBcSVD&wuux?-iund#znaMIBjiav=ki7^App{9myURQ76P01PYv5buVbu8$JNUs$o2^gmG?RBvwo3U>4)j&KjnX996jwul8!68Gc{|}#RaIdwA6s9PMi@Gbr-`wS&=t@TLyiEs2y;ti9EjZ7z;Ek*u71*u{k6Z}af_TBF8M-IAoL2RLsh-6k@WBg<vLejq?+oD95ykcdr}0?MjLLL54gwZL5EIwQq#M+B)c_=lx!DE&MfTQaf+#rX_DCT9uv2=4HB2LIHjsV5jq)6f@CeOS?^j+7V5;tw@3<!WbxXqI8-d4?q3S6^%I`8XYU3JwM;;;V>Jig`|<9TLj|f*`WH*Ngm51qAskQ3s5HmDXl<nsYYtN<?-bblt0=q^E+O;Y!@0m=RP`%TucF>x&=sYgl~5{D?_@>J141$<8>l9IAj~wtVy@GDuBX`uL|9gx+}T=Z9fk|c%m#Ui*>)T7R3PWBDmQNDD`zXaQEqXFe{K{Z+cio9xdk*uvCTBt&vt=xw6W1A96Ms9Rm+?<o~>EQlM(KxJ-iOB7}f;l0klL?9>$SAtPtSy`Y@%}BuF`j{)_5H+6qC~DY_wJv}*7bF)S(Wp$rg@=VM8+6S$m$$K}kFb1KMIgd<yAUKHgo#?)qOmar@XNyfM#&HXF%StRSVe5AZ3JQVJ1o(V#7kes$rlj1j-&%?<BQV=KXef1da66=-)xYT3d_eSu^Z^n5(bWxyOFRe%pNjbMNUmKc2_BYsP?tp&wE$xTb<W!qb73YZ%zuI8rrVdG80X|<P^y<5HFM+D6w+<l+#eScSNytQa6V_RB25{Gnw7^(v{rwPN0I7ftzKX@}91Biu!e}o`$p1M8{i<+~FNCALr0#>>Gl0$;_`*G5i5Yax1TDgHTBKz&U$2tc0#kx9NL*ST%;je!E;(g>5MTTt<RuXfjtV7wM$G$VVwCV2JGHVYt8Fk%!d|`{&GrP*a&ohK_MG+^J*;0FPtiU)a`8fM(W%=w?x2*4CDgWWX5+N<<4v#M8=2{pm1>6Zv&l)f`Rw=zN*wx2B7AiAAgSt&INISA|1At(|9<{p3Y5?=2Ue^P?8tI}<o(wNQkiFU9QQWHKnOL0!o3$s>fnifzBo`V3p1^@wbxYgFKC>4pR+o3jIr33b{OtvHG~=9fv;J(JU{L>3$OSOZoFOJBCnEPv(eG3J8e{`JdZCO6u1Hvt-e0D<mmh-=DZ1!esm;#Ac1NZURFx67lgmZ9i_TkY1M%^!J~>rG~-D@UoH6p&I-=%h)Fk1ps>;#6;5FMNZB=N>o5;gn<epD3WyjxYC;&eZJ>6qY7qLluV1dQ8*;#fSFOVPh;n!B@Am1%Kkm$SF4q3nfwAo3R3NO%Yn333C-K>e9VsMwA5a|8e7`$xbqrm~L(*H3l#rBxSWDP*emVELpnhiol;}X=4*x?p+{7gCMNGn~vHmY0AqL07BO)HBILBd=TuPpg0=s%s8J|bb_78wtltosFt#@MzmZjYGNvc>ztitkUche)!`%3Qs%im)MW8GQ1lnWWF@Jh{We6k$~MFD9PRv3Ml1(*w6g+JqUFyW8z<)HJ_P;n`Y96#f-!~4l=p{@?7(G~Pb69oM0UDBHajUSc_o|2^&MH!0mMM_9P<U}L{pVJc^{u*kAQI%e#jP72==KF|JEZkQ<CGJ=ypr<yd5eD2Y9B}o09Ew!UoT$1y6X@o3Ki}wv!`x09`xdsG`S+hh5Ji8Bi3?@~5QYOUyOUE3z&;v^!~+U|6zpo528vvI6dql*)(bn3yop1%D@yVWlKUkB@&-+|-@x)SFhpaZE3eoYj&(33<6UC;AXY%Z?d_Aadl2_Ezc3-3US(`@1J3P-g4bsNymtH?$;UGM0ou!9fJm}XREa_}Y8{*n4H&`lagqV-#A@qLrSkR+s7#<~uEGFqs&R)Btql3r(AhOCH`bH_9SDaMiTm|G%&GD7nb<T?!vCN_PyeY&C}&hU7trNfPNl_1(pi|3{Mr-EV8Jq%nZ)QAe=OSa;px-D9_yr#oQ>8hBrM7#^Wu6QEbDmEl_s=5EKIF)Wai08kH$zNt#6S$&7P-Pml2^l)uSlxa0aIVRO(?E#DefcVQSyZIWBR8G4D{;WEy@?KqR7lBf0)j6qLZseyhC+xBTvN2wly<&`<W?UY!@t%bX-djL%^z_9)ZERBI3w$+c;U>&Tp+;pR3I<9?RbboPH}iq{Dk)fN{J`60ocu7#C1({ouLJ&D7;0$%9&lbKD#wWzl`)Q`sxvfF`}ZxOH>P+<a|E_%vE&iMBkdk!JMHP=F{rO&7X!cH3RccMKC9w!?cJ9|PDYXcO>t$CAxTGud{!<jSW3<|O~wSuJ9kiLCafvGh6ZIVWKR08K;5TtjmU$-+yV8Q&AGvM&Q3b3q&J8m3>bE>R_$1Is3{OIq7jO21s4z52v{{t2#G>|~L?FsDt#kS4$W6`}o8m9(IsnMvHMNj7qR!+2i8tlv`p>tdyI|I5EwwlN>!}FMe>8fvCis!16U8IWF;H3~Z843fgB3#v5`gBojVh-M6F2uKwN|WVf>&UrR2CH>2R5!(k%1ijD8N9Tch(iL~QZg|4_`3gX#;On#WR^Xlk81#L0;wZ}^ZP5v>ZaNwslyv$Eh*C~XbjvxBr#^Z7ScTH{FV{<Ez-6a@}q};FG|8O9r=^NoK5(gv>&~Y{l`UWZHz&h_G5YIpU&8;yoZu4*y<Q&kz~T6;g%)y_HO8xifI&Nc9aSidD5g<l1LLz|E9DmmDi}kO@q#N9+<_{xj@ok`4EEoGaQ_I4d$MLWg&#3Q!mSGjbp=G9(|@+EITces}|nDI7@;<MrnW+k~dt%<KKS|D(T*b9d&rFYq)s0);w*d4MgX0@?L7m_yb}v+F_T&aJ~`njA<3#oJW&6XT14?2AU(Ac67_!?2IBv?*KM7&&FDbXcH0`>pI<P<qC2yHrYLewVY*`Y^8zI-`ztTvlKb~OvFE|5A?y4^#Rhcl-Xz*bk%jBw)&&aW#jl-dNEt<#DwtE6rg&0S<^eB_n{;lq@pDQv>!DGv7=*qDg)#A%nNJqtr$0mq_C;V(8?2G;7T?a(-q}j*+XS!f{mn%v8FS6Gr=pH^5$E&g6j=fgKC>f4G-Dx6q2sl2>=&-ZNJXkMajp=5HkpPzEzp6O@$~#y+<<7e=F+^U2raL1T2)SEwW-_??SMp)58ELSrwz$pMvSu|Mpu&=FHUO>#d95GQ^dvQY^kEmaWrRw7p5?rZ*fmw~>7x({3d>0XC3b9?-b27&K{OkDL(7I`@4w0#74aoOUh(6K2XiUdhARLN|tfWE(EpFwje-PFd2#QtQ$as}W$Oh3j`tnk>#Jt7_>q$XXC3dnvU?kkTBdxkQFkeE|6rLlog+4|`e-t$;8LGmvZOr|J<GR~R)qB3P}x+jjMQd?Cgu%o9%IK}1F(&oBtK3p@>LAP|!?LYTe*Qi-{MX&utnDvb=XJ75a=u?#8HC7i#N{F~-#$4B%=)pN$S5f^SxPKk*}FO|ybHg$$Yj4USWj%R)=+2>-%e$WSa4^NqDvzvf#_T<*AP_hzP?1WM8AcK#rVFMYO7hj+vHkYW80uv9D6cCJv#cEUZnn;B3>UK5Iz_iDiJ1q&TFzLCu1LSJ38W2c10qLIFPVbZpFjgcG^WeqMc8m`CG8;%PfT)K#bPHJBSr>!DUC;(Z{cwP6S9i<DGfvZ|$HrsOQptE>>lE4anLg2=p@s9PrDktc4c&-5>A#ITMI=x}^MiUHSwsJYx*^Xy;sg?GjNA&RkJr^-MZKPJ_QexDjGqWIt$6C2D16~b8I?`$lnWf?ILpH)Kmret!nmwRMDuZW+XlP}48?7_v?DXX*uyKSNaxjjck`QgjYpQwv$6U42Xc+lHYdN}hlNR$`;e$$g#Dw4{a_UE0W#d0{<LJJ_RDa6MtsU0mQkd-m6U2oEy@$4SWo4#pzdm;gP=eTfr$)CKTRF}gHv6Uo|W~Sv&$d#D(DN@zGHu_fayacR?^c7{I%mYH-ZK1Y)%H;y^T{wC7e`p>W2O+9A{#@*-<7|!NL@;=e8RVpEw}mzrp|7D`0KF{Dq5n{d}L@q_Ht<OwRXT)JpQWZY3od?lfnyyYzrFG8<>1`PnlgWg{KdwdF_OiaStO4{vvtr^VyYMyG5NkwyLh*J(!_6LibSwl4Z^&7Iugv2*zpfN>8NBxMnE2vo{Yc`-6tDG#LVy^I6}gSYnv6JD(NLKxfjAgRkzbPysj{=sFxN%$Vn00dVEat$8a6)rHFWeKjtFx9~g{g<=W_CsW5nU|Vj{z>&F<X&Gg-D~a2;HD)=t?okXzE0?Mtt2yCDqtA^XT70`v*yaaDb&9Rn8Kd^rgZxwGxE$rU<xxx@MH!;50|~pazYyV7v9lf^<J;LoF<GI#To?qC1n*Jmff8H0wbt7MHLm^5Q7|`LO=!>gi+{c6CtV$Nfxq7_d*J_N?9Q4cBu<!7e>lv1$)!W(}fzk-0HA_rqtpdr1KCU*)esh81VTf=&A+tkZl|NTRMtmU|UUVn!B=8O?Nz3@4}s_++PHA{9o!qAhSu9H+=T~`eT|jTC<8*jZCEGp8rWKpWt~96b_l|SPo1iQ`~n>czX{;A+fVXc;kZb3;NaAC}aZ8$&-(2x8<XUkGXzy8^cJbIojIaz1hS?EgmMFlZja-HGm=f1hMZ<nFB!azJ8bvU>k5MCLKAzAzbq)jEfpFk%Ky`FYALdd~>5i4_K(L69zwul9E`KfnrJsH8Xklo+JEKIQH(zm#T*kJ4tU^0r0TEG%$sa@@A?3cM!4|`QVbEWpbjgMRt5B(oYMcg4KDM0^y&;g7LLIhyy;lYMQL^8E9Vz2@}cdZn8G1*U+6&Spvz|Us#h>=GMJr_dSVVU`X@s;NKKDb0e8aQ{f$oXU$Ok7d?VPCMlr5D`EI2fCpsW?=v=i<w)gro&^WQDPvlvGn7dMa;&YfWTrrDO6&V1TR9gNUgWokqH0L=rWO*ANR-97CL4>a?mpdS2d$pEWXZzmNa^MWhH4;j`~p<e3LZgff5`W>7%QUzDfS#IJ{n}s`kMQtTK?(~6-{p>Rq`D<oId0^3Q~a_sB?acI9KVUnag?KKj;}W*)!6Uk6I*VLHTGbqadauOjI4=3bKO|f+MOg5=TgG^nSieeK<ztbSq8hE?K!NqTcl1v+0A7DKn#4-DB}(;Vri+qP>^vL1U0maSIJ(+G&Y9dskKv7qB#eN}K;w_<4#m>XMF~__tw-5X~^>ax)x=pouWfb1u3$J_JhJ@#-N%^p+6yzUrl@<dcLCr)mjG7o%iKU_Ma?(*rpR!8h8;pt`|M#MR63ZpeoQO^n1DXtt#e<??>xYe2^|?7bJKwS_>E{vk0f)G~ULr*;rM{xo^PCjW^Ol8a>Ix0o8nUYCH=a(ZFLUVo}R6AQaV@T(_vn3W{A9b(*gq6mLu3s5?U7!T;HWD{RM>+H0A=w@6ahXcDO5>mc)TGkMg=oUJ62k&eFUCrTh2cA@@E=3I|LkYmuhJd*O{=H`aMIcxBB*D%46XQb5v}MzjllYLvYrvLK;tPdR;9w|j7~mm`R_3SzW&xssXc6e)g)HlOKlK&dx@hP7AS}^00Lj67i8(4_?QG-F%NDpK=defPY^|cGCy%!1z)PX8vl&D^My{e#!AF~r%mg@HPn1k$6=%C`%})G7@D_6prmtESP``*&d<`#%Rh@^@P4Sf^aLW^J+Z~$qxSahLa+Xl5%wdF>hdjBKcurWoo5QjG8dy_!>#T}Q!M9!L6~V+m(?jImZ-?KVpiD0SH8n?h_C=SKOb=^JBXg7!ss%nK>zn^o?HqF!BEukVVW=L$O(G2Y@VI14`r{3Airn*JkO2$_Xm~u!t{Kb&7OBUXa$n?$d?TttSqw)Rl|nPHiD#>t@G0Fsh}4waf8nBtuZ)tvF987=L$gjSq}VJQ;2K`z$zX6LmIm}x8miO0Q_CZ264m=&)&z~Y@n#0{KXhL8*thW@B|OaZ9h5xjOmV^`Jv?=v*`|Uw?Batmw#hn-GHlb%Ft$JRH%fLi$Or38i8vD=Vmac;m0`U=hskd?=;eKeBaAUdZv%@8DtbQ0HK$LGn#{OY+Y_sr>qT-?N--uD-fPIg#w~9RQ^k|+=Woo1(nGVSXPP=4oX)dtI`m4Dk_R<qytC!k{jEcxaqF?syTCHo4QpUPUoI5~ID*@#qGJVUKf-Wu8?myfhi>LjmDi)PN%f3C9cgcFw|jMW>X!|5;yK2Gpn$A?%;848srK5ZfsQ~Fx1LsnwjmnB?*()Z11p(0=^)HCLFJk%IO7^6QA7IgAZoOIAvPHsSPIg1`u<F`gzwDcigBWuF&jnB7~S>spxu99gJ1-zIF#J{(#45x1L|ZyD(>wsBLeDV<(lfR7BynW-ExZ>Epo=k?eDg^kpEwe`y;61FpQLYibZXOjn@ic<`0ymtY%114^0|i{B0vbPHddOpmg!Ue+@L#@M=0>dzbd$r7jcyw<WmGYSW7e7?&rpvam4zp8&xPDrF?*rlO9oA-n)#Xk{l|Xm4lLQnn+F&?MZ95MxDex_0kjmBwM9W6-^qb$sdTr5n6|^QO?ywAehCWDh2nB_p)7o1tC+7g`GYej~1fdCUeeLi}o4vYTf36OH-SK+?|ThflU|@1_3Z0#X(v><hk60mw-C{FwJ%99<sAx-lG9<MKx#1OW_&)IT{28~n3<zLJa!&HU~^i(Y4^x~vunC|nG5WO4-X0*c`ztb$QiAeo2wk(4bT8LY|@nDsq^aTgB`WD{6Z`fooBo&ZEsFv=Ca-ajRDT^lsdcH#3n7X;LH=|QO^-jMC0FS1>X`KfQ%J)3QGwo9}o^#N#?l5iCX2!a1=UAvr(Rg#PnJ^{MJ>Tdp7S8C1fJXimYU|1gSv8)4RHM;MPK%2dy-Z#j`CN=avJCY<fIYasLB4kDPCW|5(FyH~%2tDkt1%}UFiTy6t1;Q5X<pLt!x+939f->ZIdF)i(ONfnT3aCZ;(%cBS<#aWUSlA^Tyd(z88+j1RYP^Uog;|-0n{$TrU*#CgDC8d<y@%m50qRCkzm2&q_J_?=^Bvywt*wYO2QCuuurb?bAucg*1qF)61W%%rbwnnT*I|D76OGAG+P<HqjlGkV77m$+IW>G{$;iwtV=d#fK<pqCZ$Uv()HBjJ39a^Md<7%OiI#Wye)sFiz|<6lN>^>xmxF|VzKpeJ64YC&V7!b#%0A)U+{<S=+{;Fe(f!UJ$4!u}FsGEUIn<V~cbFjCpj}3IIIOfpB_1fBA9$coI3*!B4}}`Eqs=#L-w9GG=70QMO(U7#7=T_Eom<6gS<29b6V%6^r#qw|x9%RHV+u8@qu`7e2j%`NXW6{V%pBgUJasgM1N7z@;yCmYi>_0Lx;L?H#hnL5lVZU5f}T&TrO`~JW9W|JDEDzpbwpENi8ntmQLqP`JMc>nHDOvB5iC@Cz1MG9kN$m}tCf-_cWNA+Mn}NrkZ@xJvUQGV@SKG-uQJtLupr2>z3aBoOz^oNVjSbJ-#|)&yynxR{DibYZnCX@A^=#f1(jqQNlx`QhwRz&(&{@={bU&gN+kdSx%d>J1j?T~E0eGI{by-a9mbCRr{vi0c?nt<L6d{n&7wMoNX=qTB5wNS&7$06a1a;Kc}peHPNlF>qzTBA`W(Q9NMUy<`zo9bm7Ie|l9a-2oc%SuEZrn!P^P-2=9=EHwW4jm!B*O&uIkNJd!&$CmOA)EDN}~e4gVIDNKZ5)@p*pf^1~+)_Na~4tcmkLO<6_XBjGGYJmx>?aU_XdZ|Nj=$;Q+BrLyNJ%dO?PkpxjN%=U;hsO|)A&jncjP{F1#7KRHOPy4X%FMNp6gBz?zI2>GAp{XSq{)ih|ukV#XQ~ulFvtJ%aZ+9J<ZjDo-bHED%rZJHFUmlemAvB?a9+@zSOy`@C$rN{IlQj{K)M`UJGuEXF1Z+WDAsgo;h;P7+Q`p0nvSMW!b7;t?6qnSR&KNNoWJ-JNs}GbNXno1l;SW*^K}vwb&MRS{f}akv@IV!r3XP8((^A>t=t$E45C~%9F#RgO<v{zPmz^%4QW&;uJIh^&jZ+Q#Y0$wLv_a3Vd6Ebll;-^ePF(Z#{C1h|4n)Kp`;HfEy4)w(%;ZUe?!R8!zkI=bA<+j}F%oqqsJ4%vy^#MJ+v~>gTyH_swt)lfh>fgQPb|$4)@)^ZZEK|7FqWQ2%hnPTY)WRgx#aS_s0B^Y_y-~Dv^4^4^_RBM!&Idz+IX0G$<J_dsLF8{jCZo-#XI(c?BN7Ld2o9-D_B)~001OWSn$7L3EHQ}=2)5WCD`udt2_+X>Bp;y@%tlW^hE2Kn3Szu$X_#O=?_eY;B{J`Xnb{c@}%dQQtkY|By;MmYj~j73qiv(jf#D2+<&ZFXp-}>*{H~TY~p<2MGww?3)yh$FV{;ywzjmq^eDJj^-PqpG3EGEN^yAK>lW`<_T9zrzQvj4N;?3p{7&SR%I)D!1s2#zO_i}zaZq=XEKqSk>4CROz*hG3sawenRuKE2f(rxcs+Pd%1;VNsdZ;l5kS$j4`efq4r7D(P|1YJiu_eaG8`_-xcxc0_>$Y7I(}&YP<rLICAIl_~qCJ+WOxVfP>=sr2#CiwS6|R3zKI9zKhlJO_CbNmzjT5X_Ie1_i;&DY*-EwR{J-{8PE4QAipW2ZBs_88rP+^GpggLHfXx7vYiXu=eJpv;z>IJhNLF6?LjsZM_{AQccrVK|}ya6b=$B3%b<0rgqn^+tlBSB4wkogL}rwte|)&$YgpyOHA_H~M4VNM?rYamctU$-ctmuuV_bsA7Ln2hf5$r{bE31{uM9zb)NaF#gdI(CivJEFRkIp6Uqs#N}O51aPFYgAh?LIn|XRn9s&GH6dGbhF5kMfhrNsrmi)2*H~j3p6&_o{SZc4|xIXMasr)%@~O@*IQ&r8nYJah!i~5&1@M7C8`aNE!?S1i=KCHOt=y5UMAAAOp3o2)i>FWtq;fK>mviBjiiN;B*EOw0XZAi2HIz$pdVg{)Q!c)IS{<VhT|-J{xJkHHCJC4=ZjYZJK4MPDTkiXJT6v)G87KL4J7N*vD#XI7b86W9S$_N@;#FTyD6erxdN%Ak!j<=)VaD`r}13hD*fWZ6k1$?)FCVVD4PDv;`;}%VOTf0K}%LDPPpqrJ%H1O7qa2Wa4jZRtrbgCH`0y7X5!A!D3yxW(tVW&8mvQ~9jPm7R0!*2n_*9}Bp{3CLDqsDm%YVf;o^Y+R|JQ?7KBQP=zIGZFt64}0_R()Pdz<rvb<d(Oq@urDF4vW)<IIs_-w>&E3jzykg22zj}rQjJbRK%4A4KZ+`;9F4s8EE1SJ<a^wdAh8V7FK1*Z2)3fAyi%L@tRJTQW!raP4)5b%5MMqCVllu^17umW@?c^v<9dXG_{btd4uhzvp9FO}O^{~`NrYH-68nmZ5@$4lPN-%-G;zyS4$ZOL;1S6<vQ%XButoYsH5o!FwR?(F(4Z3Wg_2cb*VJ=2yDCZO)%Q5a`Y2OdeQ2iL~BUg8RZZFG(mO`MYR-IjoJ+c1O)jo2eD+g|by_j`$EVVzki_d*Ng7+S2zM%Lyx%lq-|A0;+dX9dJOM!>%lfa}d!fMlvu#gIRKsR^TIF!C|mc|K#W_v8&s2csoU;;5_l=ikdA<y#=}WKk^s3F0eCeNNa$n_JuB=rk8MGUwD&N4C!G!~R6UH}^)(w5)?~!6aWnC2H~Zwha8sxPednfu|Tq9Hs&2pwLGRuPn$T^POjaFzgE~r1$_3aQ}nKw>|{RFR(T$_7)UaIG}OJdmn76JAAesEaOoFosiH(_aM+PkaEZe4j9qA9Ef5|HHO?9`Lkdcl=;=YF9H=-zb51QXJRc>Y)UYy#?|yw3Lyc{Zy75>;n9n|g5ai`n0K}XKHdrpxJbk&jumjdavC(g=-k4Iz5O>0F>hrRniDD49n`_@6>bZM4h*m)QUk242F(P(&Los-T%Stv2H4S?2iWKb0gJn$9kd}}cP#Dv77tpVkkJ1>(#>F3fN>`H2FcmzbvdFaXxSmM-6bRfozQqmW$`lrQiMfENu0R8tj11<6xiZ-+?wbv^$m~Ct1b`Xm>AlSiGYGKWbYV|iSkkSut4d<>Q<l%1<dt+ZRj`9B$>6`-H)d)e;EE@G@)$nlSKHYphz;gAcB|9(fDX$o6eRMf@7;U7f}L`WR~0`v^J?<eX5F>P}n7!;?t$FBI9_sGYd=vMP6ZSyFsrf%!K?FhQORyu`R^75dGu9BL`N_RY{x!+rI@fL?g6S)apZF2`4uURvkJ@84edGIN8oNMHarIBCBT!3%2gWIn(0Ge9d@G!T=!F%0f*`tpt3`9RqtUzSq||zP^gNaX(?(p)S>xfWWFGS$tpuQS?GOjGzrWXXAtfPDDad+9~5E*HLUQmV9q#L*KE_<9l0zzUr6IT(6VU|B98g$@MDy*ssC;)3+nSP%P<oP}~x;Mc?=bB&reY_j$0<J8({V^9!|aPP8PdVutu!xxm0-hk`TYV}g`JmpN4DrjFV;6*md8Rr9&EH!et@_bHOxr^1wM_yJFA(^uL4GFtg_-S0T0L=slo<cHbwm5}cpY;sy9g=1lq%0ftRQoYe&9WdN>QJ$}~R*>eu!*64fX;4<KtQhE3<4W*<U`!ZX!@ch;3RO@e8u?QIyA20DNzT;B(j~5VupW)n?Tjri&U~PQqD#xPVxHv1FbtuNOJQp~OS2~aso)QvLp~!``Kpg{bzm|Ml_ECEL3*pPP6eNu{H_1}9#00o)^sMw#%A9;xX^5zi;ZU^4tkH|<L(n`uzw-A8Jo@!dgCUqzi;1h6L}OuOYN92uw;HjV4Pa$*&V_b!$htdI*J!&Kx82jtn1Bm#8KIm>(^x|kQ~|RRd5^2>=Jz82q2Ps7p~V;O=d(cDK6Kg3TM9hn6HKHAWJ{@Z32L9JeQZ6pRrf{u%~JG3T}h5jHv;`PAFKX-3!(GGc(M$uuob^Sf_^yRPS(H4T`Lj*e}*+Lwfd*wZ9h;RV@`&)pQcXDY$*4HmbAgk5f5M$T&I7_$mI(inydw!G8`rxR^ZG+sKc2%`S3~KO|(OmW#%i7Q9%6)l?bu5B2r(rv<1TXrI1kmc!(d(oPOWqLogTBY$MdfWXqo!+3eKog@=rxJOAx#w!|+V40!&;XZrqryuv>kaFyb`3<xs)^&a36qfD9idU??FB_&6V4?ed2qz1zGPpIU2*J>@QzMX15OzaYl_7^vn*~%p3^>#dbhIn;HprwqR2=W0=(oF>-Eq=^-kq_TPZ5@n*#6tO@`rpiKrz3b2&Q81weDMvPo?(95jLbiU2=mi_lh(Disx367dDZ|12^Y$C_bkASdw&jL}F8E=^n7Y_Kz~2=|trfke&UXf`vMTr+cl&A23<mAC|}f(2(*vq>}JUaS8tb-}bmXi|jpLw1;Xn`-c~rPvEs&!!q;>s`kFAu*Boo1fn5n7!Xw(kElwir1Fl`X5j^aRZpV(r+v$un85$GZ@W5}hE^}M+GdLBuh|!Azdird2tGT+$#Pp-Q;Vm0_WexNXprn}#qSg<3`t1ia(@sNuxxnfMW~$GuV0PlX_3CFb~V`(4`2TkpLg|_Xg2+c7;)soLo*1s^bjN76#wa*^qe@5NDDFY*GG=0$W&CIN8t~r3>PxhR;rc22K&RBYiiB;{#-#sX@uTjbHW*TIgF&ogoMMzfbH&iG-!Cv4c`t+;;j2)H@*KXlD?@z^+raRP<WN3oDTQ_7nBfYo(oi*w4P8~P8VQzg9lkG=3}XeAO+&rj5)zDW_H!`WKa}fz8&m*gf*;>6L)xf1;NTPeZ!2Q9iUSYsL@grisv$Cbg`+Kia0zh4)uNKIL7^^U{{iYYf_n1{$RUz{a&*AhqXUcB@Us80?IZVy}>dA>?TLAz0-H}!sb;!IG9AJN<zZ3j0-V=uHopXVA*m!1|5#CN_K*PL^-6sKiDv4NsJsYCqX9wd1_moZKQ;BKNDhqLS<37{HK)|lqL|&+z>EVL;p0OsXQs%u2jklJ@GUYj$kb~w5Hv-2J@}oRZ22Rk!og__`E7Su9GPsPaC=(5-LgtM~-!q@0YO#W>ODHalm%Z5&K&A5*DK8;Y<tjsjLAkLcsXKLE)6V^u;UcI+r9yo0OaR{+$0;qP<#C4b9^y?kXlF^(1afrzin)$&i+T&NnpQh*_;bVkr2|iUH0-^~=OBmsYroKsy#H<p{dtFQd9bZp^XEf^XEoyqIGbWuk(1l*$cS8jcaO-3PTrz!3}P4<9HV6F_5dck1rkpuN{#lnmV~(m>*BEAqVxD-Nd)&%L}roL0}cyfZ3zM@ejCdxYQVA%FS0mj9R-V9K(ZwEka2hEvEFB^`D4drlup)(|VPI_V`z+v#n{T6MpRGD%p&=zUhjJveo2g3GfC9tx}C8ct8DZ+|0DRh2BIXy-aDvEP{`VBC!%T%Y<EpKTilQW-;0%G{o_juJSc|6Uczcd+#a?0fl|1c6!tBagqc)U^|s2ZFS)Zx4$~S2mPhjdzNKaU=#0dvz<Uv38P+`sqk$nUmWcs)0reJfAUe5@@ROeZo>lE)ZEwa_eYN5*;rsyI<JU6H<5N+(wdSNqQEJYyE$2ICIpKjv!yG<f(8hDg=dG#r=X}Cm$LHdze64)nx@=2L)qu)jKpA*gG2dDkZs?Ny4`>iiqbYX`^keOhS2-J{Aw<3P)8qHT>wXaT5gM5$djid%%E=Fl+1E$Lxql(69Ap$AG}b%@mN{&=MNKLn#d?l+oh4sTzDn6gVF3DAYMdzwwr4GEr(ifoU%=-Oge@U8_qv&X*4;_TDC0dlnhMe2jL}K_9Y$;nIiSb|{_7xF~-W5{J^nhLg=OC2i-d3H_DyeMo_(;<^iB^go3n;KwYa1w`@JZzpCeYj|&cHF!?vG5x>EnNAEA<($bQ@k8~P`sKHpVNF|H%pXbu_Ii=-CO2(K;M_Q!t)GIdk*HwR8<1+Mi}KOZ1fnn{@>}dovU|$NXqLw=8|P85C~BM`LGaV3<iP3{jiND3%*i_3{dPPFc5{L!$G6T*ZBU>FKJ#dJMH~7C5kW}#K71839s4#x+c9!YEyZgasthz=P(v~Uvzq9zupCMsM@x0eCM`ivcg*JB4vejVpTU1wRj>L7OsWEqJZ;!nRJZ_*Vn6&PgYlPXx*+qt38a20&VhBY{vEOdo9!8m?j2prd7)_g&oljyMZTrSWUH3b^W`>v6sa2AQ>y_D0xdkc??~n7etb~4<8!C9iynse4U{Bk5Nl>0<ceVBv3PP4*T#nrNjWZn1ER>box?*P5v<>^b+v?G?xgGS5(c6%`<ZDQ@a?kz8;Y?}1M;Ym{?eGMkqOZb#K4_amu<XIr<G-c-p}$PU|_~we1UkG=QzTtq7|I!`^*~F(d-AhmcUbPmq;bh!drU9atAb}d>mcIqLDw^4ysCT<Sjx(C^Ui@o3NKec#*-U68jhyA*vs`pnw5I#Zn6kgoClvy3f(d)VFiW5iUc}Vrr+K0za}S)_BcIz{loDP0zv2#w##=A_%J>9nJ<~*`Nzrujn599wLa*R6ji(I~{AGl|g*>q+sAg^W=x)zX<y{=(#QBpmQ;cR!q&#&c3$1VL*rMTA|kil1tP0^b*KObme<r`5r+eWf&5V9w&wXY<|ie5bkQJ6*}#bpsv<9u^mbQfvp9JWgrXo{QrE`5;mU<;>QGg>Xc_KuVN3wB*0`A_K%4t61&c%Yo4%z2>FXXS^6lx??)6JEF;!Mtzw%A2+CM$fb*YKJ;4gg8FM-MIXR@w`hCZ5bN+-|B=Q=T4&;4DF^jd=XPv`v`4oUnWdxf!O-eZTX{@gVB779=M=96AXx@Rd8$^g*k&Cq5ylg#dY}PIw9+IZrdN7?>2aD473dn#g@n08%Cmkjl@$07;NbmKy{Z#oBr(lC1A;=z2<~?(%V`rdwXklUMzS))8#eX3hjiC5sukq6WN&PY$85=p>JaXvBw!dtMf<5CG*5)|k-@)8B9KIT<OUvB^IP<b3l$CW-5IvuZhJi%!b$0+w(TXJ%3b`D_&2*Rd7h^o8Ma~Q}lz*ab{k@iDPGcYnAI{qdUCB(QiF)ExCTs+u37+Xk`_@2-1<D)Hpf*m{*5GQ&fQvm@sc)%dcYM_-V+xxT+Pr>G+p(lVke;Ic<CS^K&9nK?P?qIK$0g04z_5ILwE&U3#<=WM)CEvfQR7(E$ZgOGCo;6OL7px|O6`9qBQMz1rz+F`5~>8_L{4uTw<DKQ0DxoI(=LTAuw)!)_{?%hgzQ2j5^6I63jvBWvlpf#?Lw>r1`|a<eJBAMcq$hm(X4<<MByV+Sw?$RbiqagDCrms6MYJy^Pqvk{;CfSSndM34N3t$sRUDe>sj251x>sNJs=Y|8N%AOt}GfFAkrlcg|)IISRyn$%Hk;<lNv8<ii!9A@N=i9mw3IqU{A-7ZM+a}hF&n}K{2>K9v0I}9q<RRFfHN?V+t!|OhB(Fn`(EXG1%Uv^oo%>5_;7v+2<v`DnQe#sdyOm7HWb*qnog@*nG`kOI3F9yOFm3LFQa%wgN)seW}O7PxMkM6`dpoM#rqXc-v>ZXm1v5r!sllWBR!U2FgTkqtyS0KfLOGHnB$Ib626TMGH?#pH~-sul*y)b^A(KD1reGSXiXtefR>GzbciuM#c<4MG^)lAqwem0iA;3Q?fr0;UzdHP7R;c|78RvaV9B%vw(uuVPHlq?TU0JHBq(i^MpDc_^2>V^}lA3_6w63nA-^&PJ<=;yY0Ehv#3*Haj(bH4D;xH8{4`1O2IJU7~o0<y4H%!Z2gDWw97b~$54+djRew;m&nh^ur{%F;ah&50FRPNAvUGKuDu2E-}BiT=vjHeLw47b9V*@}g3wQGAzgh-Ci;4J+G_SK^flzwwMa;{yk?hVJ~WeE{Qbe>1`cWj26MJI+TLumh?R<8R1+X;`#`sY?FGM@*_~wwv{)n=A!d8|klYiIjAGT=uX$gNWOs;;JD}v9j$d_nVQGuXtm_&^*?-xp>W40m+gr-0853bal<ClEj%<xjeT`Wf9<YhiQ6Jn$*(%~7dj$Y`TAE~<In?&#^<ZnlHEA4=Wc#V@_Rt%<AGXs22s<dTbCY$^ThN>fRd$fro#kLVlH@Rgv{;uunqDH8j6xc1+;4Z%m=?MhcV3-0aH%2u_po>)Lhv!~?M@`JQC5_ihNX4G*U$_-up))n^9T%L>9r>7GWS!purqxnQfassqip$to}aub_C6DQ;j9k}08I+Y3g<3g?cRRU--Rjdd)+sBfygR~TLL1Yu<LyWaFBrgVe+6nB;wn(4FFU4yV8AM<xuw}<(ur&0$<8AOfEX+pe6CIcyXZOYbQc!ft9tOvH<53cwK@s+jh^aagGUR&}PF&fJS9d2QMA6N=E;b07?|xa><CE!U{JzguR@ZiGWWm6A*gpyG`JWl2`vfNacceWZ`Q1DyU_G@R61%7>G^5AG;l|e>n*sg4U!*GC{D2pdo*9(m`h0%$I9}B4&oo2O|?LY&V#VhRw*Y^HJ!E;wn(_5}|pA+QpJruFN5&`Jj2sVVlYMQu7tVW$*+TT8@qLC7zd<JSD^ixt@n+KnREmsJ`Bf{rrb!%RGsNfSQ5FPSbF!B*v|{s+%OTJlIHOp2%AdPG%x>y8~tn%UNIj+{pf!LJQs!fbtgwo^(N*nOHDZ0JzfC5bROX4<CL==aPE|NozPOvUL=HK}dXak7j=(1B(2dvo%KYGL!cGTkcTHtu>5+R)|f0L6ZWkU`&6Eo?ZZ+L;N(`J-!<Tk<o}}#JPhB2~ON%XddL#=ITL|rZepSS2%#jEXiv^X#PpE0=j9*>40W3W{k<Z7}{itUI++7BSF_EwI^{wUOnW@i|3MM^=H_>*BF==^l5ImuXdLHMl7JY(7k%8UkP|6BBM^O<v6g7lXiBw#>6%n1<lhBstbV$H~<{C&GPV%LdTMZBbF~pXJnWv>4+ZC9j%&xZC7#9*asf&LB^q3;*WjID_r`v45sP_E(lRAa?yWu^8I-D87W)OJB0u#`{>9<699o!%Gaa~tcsNaVVS-A)pzE%D0+JIQ%R#s_bUkt_LKD^(^W!plbbKl(Qzg#9^u<{+B_LzAM|0^zfruPAgr%&`udySxGZPdF^GPo?dA85)&N&*!;L`+T6Sc$ti$*ohXF0nYJkpr3qf3Y>*oUbVsnzV++#?9F$3m6h+O*5@>V3s6QbU4$Vwv1$c3WY+E|;YKVhu2tuLuwt6pcr^IZ)NR%@YwG1ImiXD+g|e%IFdUeE_A)5aY}h#)hX6lX#=HDbmZi5etf^yq-6GAP7=XMOVmsjV$LByw+&BjZZ=NlII#z?ew+Ft~6*2=7hYAfP7GkhQS+`THp2#SXcw$q_==xk3#eQznX@rd)M@1x`Ot{6sH99=-2%Ne2P+WTcgYtVdhs7xGy|mSjq9j#<cVIjs1Wdt|w#=t69Y2%WkfAoL?nDS!J7@ot@4cChM|Yfr$~@ydlf$)Gt{U#_!g12?o?$#fBna?9J&dFscV2SFJKqG!E`B!))H3lV1w51a%5RK#nvP}oa8#@2L_Bftb3aD?uV%F$;Eu_*^*+gN37+;D0O%NG?ue4gWSp7$II@)0s4*6>_l`d~#nIE^E@D{Hm<GLT@$Qd;m!k*8LIQ4u9U>wdBr(@k|Pw%zA*F%;rse;>kZ+Z!41P$31+2MkS7MVD^Tz=4!yy!18Yt*+;qcHzdB3I*F_2>Bto6o4n2g=_Be(#2Zf1H|T|o}>JN=9E`upX1hCl{65il{3~+U?M@Ji3VZPhj0eUk{rVrkyeSq-8v^)Nrq+NvSUht5?7DNP775Ex8$U|UWDc)hC6Hm?Gvs@FDy^RTe)W)84&Gpjd)w#7vjm*pzRAm`Bw2#bh66FW;kn?ZL0_k{G(sf0%2nA>?;7s0ayN$f+R{1f*g?p`$_>ZHmoOz=kYCm4g(D%@Y3y*ONmZdPwY<#B!g#KeaB{8(&?c>mZTM13pYo@&2meJrzKCNeCPYtEw%+IVV}TMqVe+oqfi?M{{eWCiPt!My&bQFhw2tMlWfFN!~g%Mhzj^L)w1P`q9>r46r{Ev?RMV1N9<cCGJbhMgECHp!<w50GA8J=IgbQ?H-A}e+7Exz%Qejf-60LF!@*LR2tY^DRlGxlz(X}6B8Z(W+IKDJPBzB6p`)<)4)`_k<14ERG#&$fuIT-;XfWNR0(U^TOLfK9*;+b^kH65CR)<K>GDdvI%SL@QuM!ZMq=21-PW$R1tr^+oftGXRHm5$)XRy?2<*j!RoR)pNd#;m7C{qvwIZ_)z!V|+E#QJcH?kT-w1Qds_8uFlDhAbb_uOCih9Uj&30;syv4Yin2X$bvFmWY<!>Bl+*Nfn)oZr<k|e#3&U){_k8jYw54#PH%smbx&+?JMBbQy8R9GhzHV;(7v`HY@r|sauCr__|ociyS7BHmEh>U#oBR%z4Z(3FK@SoGzh>n|10Vn2ia-@RgzdZvqW>Z#C)@MU`exR__(a41H&g#rTU#Y)q{32G`x9TmkdL$bxdR%l9n%8@KF-e@1sM0fj^uOx&1HA0B}{jJK)|50lD;T=wz5Eeeqf3kO5w7cO(=?D8{u%hB=f{$$6jOz%G=JDu_0UNkWX;W@BS=3rwu*0;WNuvthkGZNX*r<<>Rb4>2FD^_e;o8P_-%Wz{wu7ySvfv%D~#&oSo$={9ly)n$vE|@TYe(@%UK_5X~2U1NjcvAoBA_9bf7(ojje@6+AiD~jxRnMm<9tQQxkr;^IY3G_)#<Ij1qbwKv_dC_KfYX})nk1AoZ&9|m)*Qmm^q(@ZKjKr9F11x;|K~P&oC*4^_ezumHa61oq@z07Dxw`eU|)UR!D<UysuS8$L{^2S+Nt_6Yc#~~JZM(eW41#k;Nb9m;!fK@*nyd5E7#hkWw%2FcEn$Y4NB-16B<~XddLGDI`fLo66L65AY%Cxw2&mH>7>%@d)G;xHtt?`?2Q5k7YgZTmtfZ&&^s(gABs%!{N`cAp0NXf6UP~`1oYQ^IZ-f6Vg78Uw%R;Xb48k}2}ztZJ+t4$?d?4<pP9q2cri@IbrSg|S}LdRheNf}u;K94Lw8$V3G_B$-QzwBvqf*J21FmA-8~Qe6&*<bL?&-quG>0)HT-CUA_VC|!oaA>V3fKT4zZUTAv`9JG6!nZV@BhV74j(<f&NFYZiK+ZqXcuU4z~~zjA^L3_Nh$$iB5ztC8sytR0E1gO$^Q=O&H=oKn0o{WgV9Ub^Ew@<XYiJTy<~Fme>Sg7y9T?nMwH^87$brtUi#bp0bR_aoqAfni+=@*Bcae{kJw6Doe}YDUZJ!xTr4{2P5g&qmQ*mPiMn83Xw)gT(ZkKHSDFzyN3jQ>#4b*>%VaI>a3{^Fw13+o>ZMn3pN3)X0H<$au|L$WN}qVr&(4708N`q>FXH1F$C@nx*zUnr%VrE6^yOp*QE<$xa|Tw#jSvj4doG=6vZ;t-N>>S)3d_@hA6-ia(OzR;5dT}lm^_dyQ)t(>coi2r@kcoTLne)ksO*tIo6srph*C=+%&mjh%3SZmvO#g0c8Hjp}A*3>iE#*{$On&@6LJC;;^<NSNw;dD+DtB8t8$;o}Pifg47B4|9-EYLJ~C&SP&p<kpY0RF#=wIH#Y|x74-$#djblN3$6FG8U3d0ukc*p^&0B8wb$D&vishJ_clGX`HDa1zT?m}?3)bUbbz6F*aY>Oa3M8<8xc%bakW;yxXtaQ4ANd*>a)G5vIPCIS949Oy;udINtDA*dqw8`<dNnvEzjO|!&iHSf#^kD#vQ+&!e>mv3-8JyP0ijjzB60Ip^nG5SEEKSTl&B5ewby~zI^?V(BkUx>iNV0hPulvv41}#cAepqekqbVT|>lxZ-pU8Hqqt~NaYyw-u3^ZQPxMyU)5sl{<Tb(EnYEtdaOOUw<DH9h(r`C<8aSWE?+tKB-iuJP+9t!;VOqejA_^aZpQP~)0<*x=ZkjXV4QY)d}M^2*`Lj|1Rxiu`q~iaaoG^%L2BFSsQt1&avpSu2^8j8uuI5n3Q6MUjdLAqDvd^;&<bp1Y!2eKj0bE)6{_*7s(z>AL^Hk#m#KYd%B2rP49TR3pSy;PO_tTX2SHFIa#kUU$KeHM4V8py!H+-cKrM+1U}&hiSoXBi(^=eXgJPpku;;)yWa#?U=SKU^b2d*;Pw<0rDdTLHc_9H#cb#E3|C%fk@TrGnmZw~{bnvH8rM|)V)WC;lpV;qfh8g4LZ~@K=%q2cibBSmMZsOSM7{q16@?j?JB&HIOnhLl=cOQtJXMpgsz=T%0>(;T-6f@Zr5XZCh`4Z>;lnQkI&1;~BtdOF21}(zi41}MK-f98j@W>Pl66P6~0I_C`>+KN^@G8D<t7`2}Vv!)C{hBQ+`0u~_PGYtcE5jh|jrI_#)|ne2bVJ90#AP99H=ft%Qku!Gmnz(+eX<+oKn{MbsstOHNIo0p(-@?ki9zQno{-YD!$`YixfxH<*=0XRp=?o^?@8=2SQ1ETPWteA1iqZNbVj4e_C>wn8#vZ#rjExxfcPMgzY>N%xamh2OsjAGh$XQU7Um=r$+KjouMdClFJ!T06@~#&&wkl0<}kz(V$`qu1i<_OqcnUiu3?LSq=tv&#WE0c?IjE?qNBk$E;V%C?%xvvw$DrE$es~N*k6O?Krkk@FEeB{)kZV53U<8e4=c@U9JKyo*9;~Zz*1Zf8Fh39FId2rt9g%ra8)(}o>YQ6nMS#hi!S+zkkEpJAv+Z-4GBOoLA9#HkO}yOU5v1SQ#2tUp+kO;WJLNh1;sl~Y*+=o!xFIW-+7P{pfA*la%dwE2dDZ+z7#Iy)FXxcy3<o!mS;XnTt?11J<3@r74SE`U6%<A_k;B&)%q2v`d*$(92!jTm{Kv49ex-X==(3}6howas>^?S_@u#^*ztU&N(stI8IJA&3y|Pdp(E@b**0j_A%o!Il?PkAt9i(CaP6zZ#S0#nMZYCvyPCWGd68kFc_Bcb<{BA9{m%2KqAFR8BPOtR>e<H|6fY4g-IhF@*!Ocew&f>T%I(LEULlVxUPL9~I}<IaY7nJ>*8S(W02GpW11V`6T^<&30fXs*miR~GRi=3tB4LI9_n6ixkp-i18`aI!Sx3%MULzCS3zf>$EAE#I$}1R+HkbrPgEuX~x%YXXDYgnOp=%y|Z$u+X*Jx}tOp?rO{V1JX#NtF(#1oF%bZ?<_{jvD;m$4h~@}H#)N{!(;^&kNmxbX^oIs~>NKzsRwO?8FOoPl0wYA3j1C^?ToVWn|E!w5<nM3qtU+iDa4rk%ivTw8IeP;kZ)RDl?d%ST)o=Jll6`xe#VQ0D??LZ}>*_)}5@LbBPy0_NgzwQppq?Ue*@R$l<vXmx>dMH7_sD|wBAc2Dehd?t!lg5wc_N;V5#$6K3hHh9Vx?)kxO@Z=Vl8$9L>Nt#j|Jjj+isx+Du;gJuES!AXCF3)T^0)zi-piDhN@lHL{gWiad8;N3J1a-5dDLF|Um2!-2*kmk4_gX`S2?@W{l>q2PsN|$s*(HSZK~)8)ABW2)+qZW7(f?(Cn_bD^B|pb1x4&2g^6j_SGFgEAx9P+zQCk8YGPq}_zA%cA9jjsrYcHN+<%7*OgSsJVH4k*Xx3=Esw`~Kf{Y2f~2N=7wI6bI=aU{_+0x7mo&4E&4%4UL<LMJ$!>F?=1H#gyZ`%NA7n7N%~tOX$@=~*6$L|EcMrF%2w1R`SX_KFZME2)yPoKcFDj+iRnYJ~U9C%@L+J9GA^cq@uqn1<8YhIIE7mt<M9#HlDf7|Gf5v*r1N$;ATwFxr=s&6kD++8q%rCnwO2h{~*r*Y8Pi{-N^e>&NC%zPO(%ym>TB?Gg$D)2=>m2X?|CJs0ZGS{T95`P~PgV30qT1T~H01s|xt<hBd0E!97qON~c0uNVH^o=g>rCc4gJRck1*W(zPyrlPsonMH;{-_QE*XoWjviZB>r!e#;+cDdVln?E1I87kdJ$Rq`>Qp|OV*9Y3%BNE9MlhXz^NCwzz(U^zZ+r*U*jYM_i0E}XzM1#L|+@CI_t4h~dw86+Y9yI{h@iI>ba3Z2S`g>tjfCaK=D$mIFch!uAF#6nC9bt46WaQwQAC2lKk+Ki6e;N_XuK{cC$`qCX#3?9X{U43TAXYCRIR`$T_CKfGAmzvVl!x{ZYr=enlph<oLYsP=q{%X<17W0_4v`2tla7b*zIM1x{b&`K-lWuc++(a(I&@631(>m<Q*|$`q(RfdCY<C*SwZI7+@p_8WW97PmiaZK%`@kue+AI^f3HOsh%D6(TsgzmDap5*Ir12T`EuFDpha4R&ygb+@Qp4LkP_tuw9B#5(@s)&;*u_HKNpZ<;h&RL8ic(@-tW+61~5UAaB1@w!{F=zw{v(GBh=@pRXFs^<zLkJ%kB&>xpOcDUSw2y!->OHOhAM3xHxm>hlK#)J6Ua70zNt^Ev3kcYF4h*M+NrGl;!bprE3N1&HqvxGmOSx?Ij=hJ4F_%Y6vl!{j`^|kJMhdS`+R^A5v!nf>5&$9~>d-fT}+PvcEdi*n<|TyQ0(*9|+I`;+DQ}yA2VDk%~NXsE3ZW`G8X7TNXJ0`%4NlwS+-r<?@p}BYy_*|EfnF9@`Z%tV7LkL?r|F+@<nzIC3e9ugl+|PfqS^=Syt>14?_Lx1KZo)nIIw{n*zQ`x!Xy46IQPo>Cs=@lFrB9hg2<Bt{6aes!=&PzvS$5P!+qkEu9MVaZ=WZQ+c)Gw@(I%-gG*6J&bbjg(J)9MHj&73QdlbvrQRz~3HG&>416vzJaFe@A{Y?;!6@r6Qnm<LzRJfTS-_J>w+X6;$pFnZH|!x}CtDz24@@70ve}_>u4ET)3U&3@M`k41{NP{mUhW8ZezxR5KO=$o#T?9PbtAn&9Q~yOJ+nLr+?->Krl<aC``}m>Q``WooTEIOp@@`n%k%j0{_}Q|2+veVRdM=F8R-6>Qtc^)e59skO1y?bB$E$>%^ZHg>uu-Cswv0wq4|cInEZd5?%d7btjsZ4fFEQGu`llWit%SJ=O#<I!L$y~%~i2*s=2zp6X>edv^@CVc+I?7q0tG#MVMnEI+2rjI`9)E5&%dP~N>7J-sg$*Ji{(Dy)}_$kd47M&5I(WI6Q;&~h*sP`x8xn|u85E^gtH{2=A7^7sA$v<5>-~I&dn(R?K`V&JFH(ACI2Yy0<B^cP51j6+kKzxEy=my98Ks!Q%dEIL0Y>koD@3*pl%u=wt=Gr5;Ij==$nrOmf%<_iT>Co&8b>dr;=XmgYz`*2XhY@=D*#u;5MRt>Z3S=-+!@N(|ad<Ef5}oH{9!AUk-L1DsJN<npxiw>cHE6_(#8#PYTOhF~J9PzUSuGKO$fyZsK`7k9M@(I9yMC%qan!cKqF#S@%f$mB_s&i(j|Zkq55u@J2=|(@Sgx-K_{^ea!oM=1_c|_D1#ZM_1a{^by1LV8_}BHmL-#<G9j+o@_|Rc`xX#!RO$!+#k~l>kB5Q15Xu1<dXsj1ER#VH72#7S{F93iGN|vdiT*voW3Qc-aL5xaFaFU&E&@j~hzqK$2LL|sy=xqW5?&KjM#2<E8IuC{gDer#*%s^JtrF6$wf*>2*&0P-md$&-ZLIPoLM4o0+Z27M}?~ueV??B<mcLT(Oa&yT<8aRa5;+kh81g+C*wW&IUX_G1)XD@dN<~9;W&SXMXVc=V^nUE{OV&ORYc#vN~H1l(~8W<DZd;cBhQXc``3^RL%aPcP!V-}($OC*4fc4rb1*X$4$NJV6<e?V+AHYsertEVGjpGsoUqRQ4DX>ktAXVrvI_?{K`<$a~dUFD0cmRx{h91-3*pdb4`Q>*YLpxnYGGIIio0@tJjcle_^e9c7BNREPZ%+J1;%u;<3*LoF)bFC7`XZvIxT@+E!C^{5W#4W<pd=oEvw`P8hL(!K#LWv@4=YRCbnc|9)`c2;Jtgba8Z&6>(u=AVtcOp>9p86iq>o`on{lPJ1Sz*2yE3o+8w_U6%zJKv&A|y(Ct4eyM3&bg;Na&PiV=fw{df=jwx(*RJ(RSMQokRvMKF(Cytp9SL@i#;mi8G|m9uqy@npHG1@!5sSa{stx-O)Q}D7cnql#$|kfrq9&4k9fsO*8gbK@Bg{#`so*bWQFQqY3g*M4jVdf-t}Qriv(4(UXF>tR}`}X$^?m>E0}Qt#Ct*h#nw1fn31PQJ~Uy$!I>%vfsoXdZ)_ssvbqQ{U!e@h4h^y>u|!+EBH|^>~GI$e=OGALefa7(>|0Hg7YDXk52otIa%xRUuu*e1t}WclWagd7<!-q6<2ERnLM8BF}GS<(07o8{aWxkJcuE>92A#HM8aqCbhnEy&egiZ6cSKFwZ4Wm)w`a_B%rUBjr>RYA2i)cx5gdVO!F>mPP+>Dv!=wd=?x!}+GcL`0Qx4oU{TuNrDC3dVxUq+wVD9!EGZKgV$G7n6}@DHBxKIMKavj|@{51)sm3!$YR)0FG~M_5v9o&`XMKrRAmSoOT8*KeZibLqOH#8C8Su3-h;P(naE5}h9}9C1FHJZ$LP%!MQcSeOQMK&UN8!z~HJ8YQaf>t=xo4=)OYz~xVW%~F|KtbCaL%Kmuy~tO19~6dsb0BQf~`+-em$0ReW@LH19G~}*HB|p#KbqCJXjs|Cn~-Q+1rDymdB+q`E=%}&}lBG9;zvI(^5Z~lES#VTfnc?@&(q72p?EPw#E7aWh2mQ(?yk~7Y5&9ci-Iit$_ULPZO1jvcz#iMIEH8`LdoO(+<P`6dP;9YIWV%94|3McePa=C(2d#*wRa+#JGm{wKPFGF}Gt$u;324Y~g^ErMQxP=NDOHTxsYdi0OJlQqWuyi049z;%YSDjZT)-_Y1BsXZ6gA-^MB~l34}y+faqIC;QA3Crd!Y^xHU*7sfWQ0wHna4&^uhAyxyY6q->bs!S#T2SYQp3+oDyP!|m1x`k2sT_C-#pqf?}|M7Y-J=;$OYPHG+;&4&=WWlMG@KoqcJwcG*EAd`V@WjICo}f`OC{R1usH=}4*^Yq&cLpC$Rf2Q{T-WO641GRM&NRd57+YzF9U?x4M|<z-Y+{9&fC-_^LUo&tQ8q)(b4?c;H+*l~njej6MmB@sINn`orS|p8no<+a7~dxxbCRFH<s=?c3TuL426<;Qw&*MoMXhR)z22{Bu*%-Z7MF%m0-eP(QhAOb$?Oq}`z2|K2eK9GwI>;9NOQs0#>l-EhST~3`6by?s)n@!?z((!>_{2_3hW4kOx5hMrc>!V$1&zXmSb%_<v-J@bj7y7G@#}Htw*p1B@=d_u*%9e;|ARi#Il4=umyb+W#w|YWvQXu7akIHxr;8d!`N95#f2fLUaKr>X(Rwl{RBC=aFnVNF%ofjjZZuSv2&<gPHO7@^)hmFAi@nX9}CpdfpD#KAVPznJ`n5TedXZ;UM;wToI(O#vBOvJxjs^$4kVjlx1c2GlH*3a-AOP7rXRBdN$3X$A$unwB8&KYDNfRQ2>CAKQo6xp#ZTzyraZXpk(_5c`6DrE94K^6e$J55=c}W07Whjg(_K#p%UFF-lU*=cLA10{MF!)+P{ehB3xpMn_C$R;!ibQmB@7|}m5nfMO{x@%`X{wbp05njVxmm-W-d?)F^y<~33D8B1i!sWevBM<Bq%f_zBoD{G@G&^kt0L<Li=DrMHHCA;rR+->#Bay=M_S~Ehf#Q{s(7^HOQjufNCB(E6Uxopld~AA#i%qnZHE12Kz*1x(d@oPP{}%POvVu60b6?nLKRYj@uP>HSh1GTANFX;ElVsK^|q&f?!EwvNGE6h-c8T(71{R`^tuc3{;nBIzpUHn9y^#P$IVEkBnc(K5`}JXA)s@WbiCJEpDXE2c(>bP&rh5RaBylqsb4^Fa%T@hB-Y0G#Xowqax&bdPN^3VbXnf-p&RJ)424SVW?P+OQC4D$^|E~EgWkMP0&)*wfv`<VJ2bsfzRP#(>|e$wkeW$a}Jn>_hBQuSjjp-ZtSwbmTt^#Ii@j#a^qzjU-M!;f3<*zD&A336MQ>Wo$J4?jVgo9duVug#-K-eD*Y6-5w6TtcB#Cdy_jlK%-_kOlyDQS1@?+}jEUAzB*_&59y|T#FnAGP?)c4pHxmWgXG?t91$|TX+|iisc;Q<#Pgph?pd#dg4btePxU4T>xldO3+(CfrQOl7Iiai^gvgw|rth#5JURrq<rSr8=mliaWtY8j=;ZjybsM_iA>_${e;3iubp5s%Yly2sqj@YOShKmJhWv{zJ%SWpc#M#2w-p|@~4mOO`qZcwjYj_!1UZiJf0?7Na|B|?_t3S8{AZym;_Cp^h@(tbe6S$3lv<>yxQNr67IS~0$tA$ALKj*c0nOWVj%CJ;4yl1^i)+Px~eMkCxutkvVIHVP|4ObdULE>$gfkcNNOXDtgGI=1nuSjYq6tO(KF3VWUmOXDaBs$cPTi7Y!1)M&tcbMUwA2HS9*yu3e|NRNo`zQa*%@<)?Cw@z-9oB7m2xIbu8kE~p!2rZRVxq$W9m#i2&&dd39?oY0o<WC3_Zw|QGB9$sP0tI0-AuvjGM9~Fg;U40DFy(?@&qrsyoRi9xUcgiA}YwCbWq(CSCs(K^oEj+sjoY4tKuOyP<n_i^pxn)h~+{^p$SH?bg{fE>tGh|lV|D8M81G{Q#S>WDCM)Sf*=5}0Iy#<DOj#68U@l(0z?k|m9trcnpy&la72?>+`4M1b0=u0fP!Y8!1AKTofkI9FX6Q_OUwj-p??WaKVI}|0m*?+nYBLZG6wnnewb4aMYSiDQ;`Uq5cX*w0-K{Z7M(QE2>zGa&?WJ;;(SS=2PR|;WmsBbpyy3jffBcB2}vrU5Hs4YKMyhnZm=h$oz<n1z!jFAVaiyTDUb??zf=W{%}rHe){3drQ?rFT+K8=iU#<!0An|M(Zz<LS+teOsD4lXPSvWe@L8;)gg7#-*E;RzQ0Cuq~_tJ^~7)wcRhVwBZW)R<m3=s2t+at&H^<ofZg%S0|Pk!*YWP8I)pZa6?HXx!FNFp*;FY~l)Rx+>2Y=P>7ogA%j{z10f23|oLv1l9-E0~1}3BmQR!9Ck1N-J4HFOL|=U<$jgnw>&m1Wmq6!BIBbewq(o=#J-nXms4#xa!qEQlOZSDb`y+LH>?}3jcPC#sO+irit1M5T?#V;mvyH?Mhln_Od@k9-}D=qTQ*M1kA>^OWU850%i(lwH-3whySMgnK`%3Tk|9p$P1#bNKmum(!NRc6S^ptnZx%$^qXjA{vvOYc^BZLfkSPelJ5LL&V!v$oMhuUbn%%X#D)l{Kq7wbt$j6v7j7--wf^InCX1NlUxwk0FVWg)b3>TO$Pg``vCL7x7G%-@AM`mDjA4Ml1ZlZ5UzC7GlRp$_4Cah2BYf>jdgy8k;Lw4)+FZ%F!vQHQdbTohiL`=reu`B0EK)Sc)U#n)+WJq<R71+D;mNiUMr)Du?<=TV+pAM`#PdI~47hO*|9C!W;L2$3e+^&>l!&6&R4ul58GUHZ>oMwPNF{H8Ufb_Uh&6_`*6Jr{1qJEbAs+sWVnb<)dZ!!$oT*5GY1wvb9E1!7uM>_^I_4`l1#>GwK$Al}C(~1J%nlt(-#lpxjbYHlk~c{YW7A5br>d8##R~JM$sSf)1#_yyQ;?>$?t>GuURenDLkJbJ#46*FR<+b%`dhy`Uc4L(PX2;Iz?IDjq<s!>SYSFaIqEz;x#^}^92CT?B^l@O#=206EE<}?NKqL8BZ9G^%0JrlvD#;FNvoiVsDM+n+zvxGgLsi$I(J8K7a~)p>K8$pHZ}hlSAuY|adWRj-y)P^aVBR%jbS4pf_iibT7({a5g1?P+)sT9!6kpTAq2EK@Ck-=^fliT@_^h@4hl@^6E#$EdxqEJ3f8g5DstI)?DWl&%2ESBxG6t09Tyy?SsjaS##5nCicS19tK{Z6&ZRB9qJ1UaFeo*{DGq;dr63K5(WD>2NOpkf;Uz%p#R(zfgm#7bN1stCN;=v{byC|IaNLZ5;Ao;m?Y5WU*wQ5xa2XSseByDJ&Se22qOpCX%z!5HAWUy2wm7S(@+3Si`=(<3>6Lq!)XyDB=Ukr+D63&q&`yeAE1fXpc4EggDMug(e1hxQCmax{^dazoo~HOQ73WxY>L~*vm@3>SWX7mqr-(f#^n3w)9t^im*hwVS+N1QKeM{~~6}eUU&`1l>eF=VNU}3U*WE)SsF;ViITe^KEu<z`H8(LEWm6W1IFmTU#7zAL80Vm%0Iz#b1A$2f<A^oL;`1(kf;I*MwHe%4k8{2K*TQSJWme(auMDbyeu6kN{JBQkvn0NQ$-I+<h%H6&)kyGBwHN0zfYM23GWzpK05)mpDJ-PMOz!D@=!F};i?xtgvtnHJ-KS(qi>M1jAI;IJKZb~r_1ccNA$)&x1#lmR!IO1}ufzGJUU_YKb3G^XN-4*ybv5!ro6~FG7fBM|SN?7T1*u{lKz$diV0DytIbql3zPwZGc2c&seM6Xt1u5$bLEbF;_#~wbXtyY9M?s3g|fOQE%AZ5}3s+b@K6ofhl0>#z2Q=m8&5nwksPTE}Bx?KnOZ^eP<EPcR|mI4`woF%p}Jx8XaMH12TmcGcLx4J}55Mu%GTko+7{lePv?1-5zwB(Gv)P1w1+r&{KPcRCRfk1rox7eEvgJopku304tO3iSjK74SGz55wo{}%>(sTV25bsvjz!#%!+s%z{+%=NgeA#va5RV&Rb8$WaiTgAby)bNQ@9=7sPQ=o~%GJUPLwVvhV9Ouaqro0w7o~F<Wpx;azG{1uZm#GZnm~bXF;3{X(DKLWSv$dm7bgEEbfNn6od~1YM=;_WCIL2RiZL`of(LA%|e%$#kVJ^K8RyjTw4JyPVslH+7caccv_^vfO%(#9_&<m=7o!e2@7(BGQ%Hn+4fPao)aN(U0bku8Doo<x&e)4nX;#*1H^+Se0)@^vG4mK4MmvhrjC@fBIq8H<d8tw(&ix&nTkv4G;22~!kX(FNX0vK#%sLNYfsn;VAl=2>s;~8Wgtq<50+N2UEA;N0IAqx5{tl4&SE_|aKfg9`w6}5tpASXnZrxUl6W=@IzIC=}*<e}7pf?o#%UC;F=K$7S-;hm%_iDEj|EeH#DEl$U|14=`^wvz3zV6U&}4Dv&$$fT~4h3Bn!kQMMp3ZjGi#~9mz<l}&=a?l-9<6uyrd=UM+rVvP(lW$|%)M6@zxmTnSp(39C%)JrA(~H>>SRiDEDXgX3snYpc3y;^Ll-_KtMXU6t5D+F{cLFG691-LhnfTmO-!;n@046}v(r+Pm0->|EIGDUIXTD`7p&?K_J74tj<JrlqEb~VriYeW*ezSV|A{0JJFXObJDve581AIq%ZDQg6@&N1zK?JZvKxVJ42npJ3Lj4_`yzWxill<s)T_?NUU|u$e9`|%m42%YNpTVW`1$IB%-O`6}gLyB|?#$?zc$OVL4XaIQ?14t^N<CC=VP^?$l<y6Uk!-kV?Ek(I=>}f@0}&wHk6{H2-dg#H$vPjI^NOfQfXy*XLSC9r3g^(-rCbVim&;dDTOpv56&GIp08BbLhBP5N)E2F9&<YrFw*cY^mQx103>_`>T~cjwqCbEQ8L^DBj5Zu#=r49mUxby`wBc@%SVt!x7tx$SKlFXJp1^P8KgYo6ZgT|a6A!_VBx&>DZ_NntFmd9ivKEqnjv)F$lfpW8vxnCrFO5olk^D$WhWGx;<tP}utch0`%Bv8RVKWpGcGQF#<xDVud#!#g8=W8<#wum8$&UTvj>k>YN!l2I5~tW8PB!>bPnXp;8d@TCLX^Emw+ZE)haNF32Ru3_G|7x|x`wND!jT%*aCmolSanG2=tT~X9UUml2w{6tR-9H3zZuXj!v$9Vo>SL^_@=zIr5-MEWNb8p7!S%m%r*&CC5j?kWLShH{EXpakB9Ioitm54W4H&0!gYT9JE2LdL*I)|Wb@||YlzLOy5HTh&kbrVc26}{HX!oGHvkqO%jM4CfXPevZ=EDdpF>6+^qH7U2BYiUCGRt-5Vd9vWPAT>tMHf&)SHxM9eMN(x}&QJ7<Kbr8{>P`Obv#JNR<E>8_(MPHUirki{Yg#It*Lk-7yovGmFTXYCBE-S=QNDz}=0Gc%nRl9(|i-<!sSQ$}#wF^o*xm5aiJsSp5+7Fd#^w8H8Ka#gB!NJ43Qr17KxH)1r7__=B;8JTUpFk(E*#+g2egQ1_m9ezmg|ZjD?~Q!FDw##$Hv9<ClJc5wPPzC`oyun;7xSzNZ0@vqB<NBbkQ%NejR@{nI0yI*~d4PW&>s==q6C~q3ekQjq0BH-2UMgdLPQ`N}gGV*L&2iCJ@HrtuA1l*yNraw5nR$_8dhta1yF4V?Cglp@%`<t1l+i3a7=G?NktAtRUTExjDV}Q2c<Dh$SWZvbt0UrUK3n+;8s`MHQMBqi-!_~3{WX>2*#UX1Kd%CUnFqc@E)27547ede89vw@v(L}F5|DI8=Yv;>BjpSHx5PV2$g5D!c%f<jHL3HHoM;<oeFWTJ7^Z~PMB_&daV!D<VLMZWXGIPOz%9l6+tfAR%3c6$U*arO(3V_l1<uD`(6Tzt9t)v7D&Z8{Uuz-Cbum4=U?msrh_n4VOB?>o;a{r8c7`=;S`fjMFV_e!2k08gk!O3z==UU&J;R;RH3RIkvne}PCy^2niMM+Jf=(#;bbJ}{b0J+RqrYfX)VrI1F;hV>r74*5y%viFIt|xxPZMXE$&uT~01j+m;m@9>#g;mQ0XaznVNl1y>Fs?t&;*A2<D|!;CjV2hKRbKxhKBlh?&&z&X5SOw62@CKY0QgTd6B`+jcymJF%56aNA4$Xt!G?PWOii8mzc#t}j}DKm7C8|mU~v56G%3{o29YEuSkBgNT-*$>NH8^CRWhg{FvsKsD;T^;X6N)J<@}a5D}Ni7`=<T-DRBcYh;9wuWj8=w2*-A;FIc=X0*Uf+oDZy=Cr+})X=qs?4>-{Q@8$pbG7VYqwFpaM+@+{RK3E#Z#Lbz~Saum4%LbDoS&O>skq713DQJ*<wa^%KF@w)cko&<Vm_pJ6VrQ;?bWE=bRm&@qR+d%*so>B?IhH#Q!V!cHN~n88m_+Wv^Fq_Mv}EJismMXe68@89M_jNaTAj*TD4id^X+>8?W~SYQG|KEEO_Xt`rNCQvrqq<|XSxxSeyBQR>6%6M*df0zR+(;zH|a(o2NLX6g2p|m%gvfw*%EHyENwCH{>+GP#jNp@FtDVcxxS(!W=yNrJB1KuLl01B^kt%nbUd3$`VY@R&P4|!`;Z55mB_{rZ-8_};8(A%GtojG+O-zpX&Z8dEB&Pouu@*A6XyevC3~adZS(9+i+V2?@0>gwTnLUa6tGUR5dtLC$JoR%&31~MAlz-U|2xYDlKz;3y9ZB#9OJaE9hA9XG+>QOw&yau1`0Th>S}YOmR;IGu#XeA7sn5RVBv%h=8BrwIoE1W;?Yw_JJpVvsUV*FX~U3IUv|vE);MR0RC`mQARw=-nT@!rzUlnu0J3*(P$&XN;Vw4|+89!o-oS~zcI2=e@1%jx0rkn1c6zCSy<g9!jolIDZKQ!X=&4z}JAupOL22#Hab|h5+MBCE5i9<F?;jP;uX54|FD%I?kyqspl`JxIDu(w2bzDtOdlmo{nR)(KE9kW7LZeMv6a)!sc5SLBJyV0aR^?d{5ju^l{6xwPEEnO<W!u=UvBi`w?gyTYT5#<V*tDi+$yiw?N`E{Dj2dW~!&&Wv2)uLSTj1KFri-F!<?xinX$d!c%EfEb#$0cY;tLees<zwkr@dE+lV}3NX*%{VTC0xwe0;gINty2fNT_I(`ZQ=n`No4Nn^*)lFK1V<OOtb*p2iwKm%D)0+`nZck;}+xUbEcrv@N=Em8`$gJ^Ki_x*&2$3v>twy`fZTkeU{{)uQN$XQA!5i(DK5Vss1mDrlkW0%$G?&ZgpFh-E=`7=LNXNoJwblNa#PP&5;O?lS5ljMEjWnXBp}2KJve!ZHH-?0s-OjB;XNh&CMhnk-@w1@&OxA@mimv8i<s?+_uI!F+bYYcClS_UxB|{vrCwhUy~ec4H2pv8of0Z9(xea}zy;zJqqK_v(Sz-NrxxU!2MPuj>Qdb((N8teP2A3NyNo6mMu9^s5kn^zZ((-7G?;v~3e4gY&i_aEb~yiV1%TUQJYnf9??}w@A783^i0QC=GE_Q}9779mq|A8Y)}VS?#6q(ZBK-JVMNaR&*RiY`=kkB&fx0^{asWh?xTqMeAylSPRp8@1TXlIFV>}J=@I`?$;|hNkn@Z8}d$#^8M@n<LlWxHgF?0s(km+Jr9#qH_^BBru*1XjC1`t=b1&6j4A|#ldMczH#UffIbVTA;i*}wD4Hp5Uu~$Jn#DS?wV($f6Ei0AFUDzTd&O7>x45IqnK-95S}{%zCI9Qh<R;RQS9<;AKNH-7f4qahmzh4x4!+=49o}Qy<D?d2@9q!4mI)}I%mi%>zpv6aE#2F2;ltlMhBpXn4btR>9M&*J4}`i*`318!q7K(JMkoWi2si_vf=ctyUXvhg*ihM;++hsotBw#0x{5<4IXMsESL#stIbRxyOF;1;XSm@3r9{w4$tDre-YYb6?swDB->y7Py<EDbX$e8{OC1}(9l@wt^yY|8S{2x(HA>GBwwIBzq8ZVyA2eMg59E~s_TNBq75l@8l}fQM4a&r~vkFKGXT8=uL5sCV_(Dd~Y-wc(;zFEh7_Mp^i|t75Fwj;2O_F^;U9K)HYMO6el`7exvn33MI`BS~*ZA5QG2qE2`Nm<@6PK>rV3$=j=zWFVUVk~IAdzK_a1`W~LMWGDM3dln*J);7wwoX65FvI!4x*BvICZxJNP#7g;fgX)&_zaDE%fwI1f&4rM5;pY=5rYgGXQc8^j$T8XjyA1g*&)l1Oj)%4*6VF!ZHS~h=F$eYjG`@YOjt1e6syk_b0;CjJZ^HarQ?Di;Bg~j7q{NK)vYcq~^jDre^WwYAdxLt;DR%L5;R}t;m4>$1Cr(oyZnbd)TwsAcUYWwhj|zMG#gXGKGhnXASV|FCnHr(42jO6%f@JG1Ejfdd36_;USMFU!__<l5(k~`d^g?V^Xq>(Ro(cC^<z=A!I)!poOqm;aZONIY@0=vCKqOkfaC4B5Z*n$@?^bOqj68*DvfoZJ<EO;O<kO@Qw6LK48m7B@)0#-Z!ClTMx*hVUzUG!u<zCaQ>{165E;d<(cNBXk25{$M09GC&^5i6&`8!9?+WZL%wM4CZ>23J^gKXELtcI=se<R?tGXd=gXb>zDs=94OEBk){)t(l1F;p(^{M(V6HM9h0af}emw@f^1RQo<A%jeX)#OFMNg&_2$vbvDwJnNXeX`^gvNUQ+E>)npqDAt#i(!8UhNq2+APd+F}CozWkbZNjVadKJLwfjHnD%Cfa=}Hz`W4xi=0bQY`PdXT!uH+LI@9P(sN%amF<B{Tx`Q^ydP6M+B_7P`De7^-#3lIW;i7AVMT&~=Y|=?Gsgph&uA%XgM?~~hbg&#o0Gqcx?_sG#P9rJkQ0nxA;>;Mqy|P*F}Dre8&pc#Fzt}WC{eHkhEHSIIJE-Rc4nnW!1>sFYl|7@acMPu9^AY;st_<8DHP4PV2Q%zu$)TxG~Edi{Xx!E45E;bSCSw!Ms<~=Ma83KTUTBI+jKybEDL0tlzjxqg;9~8W|(lUL>fz%rO}=x6Z^XR%Cu_N-+KzkLO^>8)wbC76P@y9n|uZZdZbo#n8ju_^o8GzW<845VFs(<8h3lSfn)y#-&<XoR+C_6HF&|Ll`>EtSBRk@a_x|y2KEy(lsME#sH0`LKYVY}1ksc((tb*gLMqkC>l$>V!@dxvPC5!9(QR9BfKxx5#r#B&ev*^m{(?_#S)i5^r5Ye-R!=$C$kW5Myz1U{G{yio4Xo{(0@DhDO#(;gW@Cyx^Y@Zlo@8DjScgJ~9xH)R4;?Z$`t=1!j|jQ4B}&sby^KqQn^+52A!8j(?(YTe-yRfUT2Ce^t1^4jN#%2OsW7;fb{g-$7(&8q!U=|<Ahg|Gj!e>@fKd|&!i8upPC1wl#6PxuqK-Hwlz-*tsVZ!p<nrG4Gp5saRJOE0H)uXmdvqNc9*`-i8JYQ*@lZv$^uT>MG0z3<1ZJH!Hif)9j|YNC0pOUUY0`??fQ-Pb0Z1_Lel_CJYEl01r8ZqoYSu~pvFIl=du~4mYz&<c@)hVU0%vkoIY41)!r*d2<RESKSb&7>hJc$S9!Vcpn-B|}R_d!r<y^d8ymL?$3S9<b5tLXun<wMt)NSi2SP;0RMQyYN(2%1(<pJm~_tobNi1D0u9<OhLx9pRkawIO2RtZs@ZA-4N`$)q-@4L8dhRS0nH~-%aZcy2OKJtcV%`=)@*@TQGHtFCWU4Us`-6F@EUj4Uy75yOnVjAR9($5KO!W4il1Zz<B-N8p1{yTdE+HUDV3KxXE(CWs>gKM2sy5~b_(=J>~e#z{6i%AV3b~m4sFP{me8tDT-ndkZQ_)Ga1?{e`<V3?>~690C2K6eH4{@C;MsYy{ln=$Y|r%wvb{Kz$dJazqN*Ez5+G~gW}xX9=J0Q85&9UNSK^PZ`q(<-vvGTApy#7L!BsxrLlpDIdv*0lVqN%Q!t1;GOsUj20bLz&y3DoCtb>FwcX$a>Hc0Lv{lQIV8;u9bOBK+%<dW${6~EG18WleW&EJb0{QtXa#Ty_?B%5CH60SBcb-^8lRsLz53n*xPV`E3p2fJyRo#a$5!H?zHGFUM$|?z8Fc$RV#?=aPtPT4k=q4OQrm#=`&;dqL>5uYNU*>(X#Nldm>wf3;!wpF-UMy`7=x)2!hv>ff)@f+)pwen)Q;zD+NR3uI`-p1B4E1gG7rdwp%)!6;72qDva~Y^@sS_Gn<>vMhKTT)o5gKund%rg*e(0Se+D)zEuqIPQXj9+b==BWyUq=CyMc!7>ay+tIOo6iY5{5XbKWYOg>q{Tl~Zxjlr{IWj)U{YLV9SKi-V#)sN97m<M@XgMFfsfSN)Nc)uS90zU6gBLqyMyNcP^W<H{}27In7gkGxH6NGz4fz`p;eK6st6He?}np*M$e^Lv;aL7Xe?gRv6x1<uvrjCHs4qkR0I@Rm7mQ00vb6@<D=!INMW;A=4+=mXmXil!~TkN7I_R@6eWr#1C{GIwy`Yia^;ubS>-!CrNFvNp8+)x8?{eZ5@kU>qJU}3@h*d%#h#E}jj$kV0MTJ_PhAnx^5!P+zBfbQ@hy(O)Zj0dTS|IxCb+Mnazdsz+v3{TLzLnXFy*5Zqm<Opg+C*wVK=C}l?-JX6<@VSmD(nJ)UH3(npoU=HJDH`qHq~Pf!L_R7JK=OoD0oiu9w|~Zz*&pIZ{@ROnIAQ3mhQ+y=J~Gln*)>pXObP0MQAWcFUqLqT%F<%Bk+P)^zLA_Q>9Dh>R<hrO6;`b@X}Xm8Gyn4bW&i}{siUT|NFw4;g^OpY2A4%p?=5hK_cwBT9eiqx9+WiB5eXN8nMbh`uBnFMx5QNkijUmN46$Q612mi?kgJOMPC^giod2u(<a4Zgh<{}BOO4|hcqYB_fb>~LK&d8DK`b^IO)n=DoOlW09QRN~K}0t7ASfhBWqr#JVovH|i@gNPkj8m=)J5Tkh)5<vB9{EQ3L?>ljD|Mm;ovk-QunDNqEfqfnO)}AvLWGJjUOZqfYycJ`*UyUXvqj#d5`CEibx0a=z*wAu>ztI@EjuGKCWrqBo?vpB$xv?_%pffB;ldhXTHC!4-Gt$&momi=`ua~dk#GSB!6Wo1o~kIx&T_SKG_K=XM(lu9!-Mef~x}pjuy1;rb1~;y2KIkC^TDD+H+S%NFGWoWCh^6kWsn$oK@<D-e5BjX;on~X?;d%h(}C~UOmiV6CVlkq8LvxxxoS|^{;iBH&`II=_t=f7peA_JFUvUT0Db$7_gZgo}o`4XyRsU0my%Uf-_-mr<ZC^PB3EPlSS-DVlG}j3``-Db5BFX>4Ms4>vXr;fRQelBFIPZ1CUL=vS~duRcTA7$+6NFF^~~R(M}>TE550VgjnP1?<nI~tJ`B<!%LU=PkogeV^gIRFK4U=y{p5x?rU4h4XG^b2^=f|8vjqMWG5oE!GP6_=ZJq<`}o=Hv-osJS>!vM`0!~=`P<JVB~N(rwSi!~00j${6z*Dgy9)`GSa}XeeSlS6FKSgL739Fa&=mIHk}ngu&_Nb5$s({qj^;li%Vh3Q3m0Dz1SiJyKcFmlqWmQ7aT2?+@3wDrib>9<{IY}a4w~ouvPTIVnNNJC9;nb=&2=n(JIw4K<vtRkq?UuDg}Iy)Hb1(q`TfTDH^N`dMTzKy9leGy(v+bNr}F|1xcK7OPG+&U8LdV`ap$`TzLQ5JBOV@Q9R-&^Jinf-sb898M^LDV4+k6oF;L+xQ%Ia2-$|M40=={l4w3oZ5TMs?+Yl14Nl;F5Yaf;?B}454i1mC-XN9K4@HYLkS1fMeIBJunoz4tGB?g2czJSX;L=nA4xo7BTS})P)1}6@kT^2(KNP^>5>80q-IB9KT6JB_OAr->_xu(v~T(*-aSk+;7;!8o03lA|M(MdcR%VI=9Z6a3JuBD7&0g(p;2xj9>E(lGqG*~QhTgmh1?%7>7I1a7x9Oy|ul5m(>aAc0Wow7`;Y0z7lBY|qjy^+9$&XJnhJ&+ZXETtG@ofbGDwBfe8G&x2MK%?|s-PynpRD>dSg_2{9&o<L>&#e>7klM0s7I?wTS<o1kPC1m~&6>#B!PH95#%xdS6qPluFO|sv+#|v=&@h7txJRy0r0<z&UOoa_>AMw2dB}J=?LA=Z>YW;ls4m)L<nuDG*}vm2HiWkc(w;M56{V3>7gPD101aW<238;-IeR`N(nwiP>weZh5qKgivmc1d^Qr(}BMp})Ha<Qvwg1czfd`48fuT0LE5#9jXh=k%Z_DnaEU&D{!nTIRHhc0Hl_{$<H@FcyF4lz66R(g5D9?d|sAndGAh=)*`=Ttn7X1R^@|DG|c#red6{O!@Qv<cT^!^=M*-7fqF>Iz^?$AJ;b(n%C@C83rfX%GpbTQ9SJqM5w2j6l`szQ;JAmf~Qeasrs?d?F_v34P{lx_8|vnu{fHNQKU014nWFNw>KZN(W@AplyU?VWddwI3(RI~GT+5Xjv;(o{eEsxzvKw;dzO--W(Vk;iGsUL)79+p3_z!(n?<zNHK-1eri>Omtojo45aT{;daAE@xCWU|<kw0RcQu^40>F_9;fNg+hDw;A7p$?2G*TOI-#G2lWI0N{QILh+bNt?U0LdzLiHK;BmG*fA?NzRwV5QYIP7rh!*tUpbE60RWhttVPUqA@M`NFQqCdIp`}S)P1aWwb>2Aq1o-*CR;<c-KDPl<(VxTeRRdF)oz1s%gRRPx@+W=TQG&vF2!EjfAUXs2RtlDPguEf@f`x+-gXbdi9^0)96IvW*?0K3=9s1UFdWbp!GNe^H)ZLPpG_z(R$td6vK|Q8w9J4iE$46!$y9AsZ-;s#ck@LC`O(ZaslwRj_Owk3(T+RsoSb)b{FBq(_zd5h1L1h+uu`06do6Ks<2et58+1ifX7e$gt#-~`mQM|7V#D_Cmm6spc=usf}gRP{E%e?n)6S!^zfT_XRDw5qcEX604*3|6$<5H0Rxph6Xa)5odtSR$oP<L^n!fU<y=AYRnde8C3hWo8qgr=ty4~F<I?V`9WPmtxcbDpyea)W`RdT+gHtV*OGcEd$@3dV*nes)ze7Io6|KL22`pZwk$Zedo2xY=(e4JyaUOVZw%nIN5Nl7xO8!+&=aW=v@P@h?0K3z8%Od>sTD`A98B@J@!*0q}~i@x*GrmJqU2RJq>6w=FO>?5r>&#vsEGvp{_`7!4a^4V^~u8P0;_=D_ihQpzM{O0s)r+soyC;;{J6Fwn{Z!ve7aIwzkW-lW+oruq6IV@Doyv5#pv89tTmY)3VK_M;SwW&zKKQ0U{~R$xH|oge+-siuVriZ;-zn$w)voKzK?JZ4or_*^8gSdNd1IXjo?a=BdQ)NCXu7di-lfg$-+G*C)oiJzX9$KD&BEgALK4H_bu{mjwyz&ew@;|o$rT2(9_b6TJ(GB~i0N`(m^R2M)KWV(QOJk$W%<EemQ7Aoch5FYHLQb9t&XJf2Y7mnTim~$@|l0u*+g~^-_9CNyGU<b;`V^Soq!Iwz40spo*2<MZQ%>dgn3WS(Yz<1>R{UmJr<|@#!UBE+NfCnhxyE7*z3&5Cw4E*6z5~lWV0m}dlw6_dA@B%o%=c4l7As9gh8P^KnfNLYBiHHV2VTuR10JBfjR+z%%6WO^$*?|Z^P~?ih{Zf0WKu+I86LiEOInV$JcPj!2aTf#vm@vRFnK-Z%B~f$NU1%Mr`rQJcVuOZ-cwO<#RVtH5`P~X&rBx(vLXkL0g%Tx1bTL8&6Aga?0WoouHp%`;9AeZmDc2>;AYlp2M$Z2^7@y>K%q{udwI?y?-_yYa37~h<-?Qx4pVp3{>we6wwFaF9q=B&`_)SX4z1}{0{Pu6o7cerSgv{`ryIsF18^3p!uSu5;A<P_5p56O@-u+zb$nP<nEw*#eH90-PkIw%lZ0Y1Xj{M$VYds&jYsXJ^oX)-0oNEon?gk-CZXI3n^Na7yEp}Vl(&V>mfA6J7?)JQ0bmy?S-DBqW5QF>2D8G5b2;;YXQO5Vr8Aix)W07xxkt4!x$S(h5`zYPZb{AjD=(wMqKT7u^x0Fj++Upk|j2Dt@6%)}iQ~@v;Y(O&>7n^~<)TnHqWWOp%Y|?=rwiwgWcB#{=($PBR^8?FBlWM!jcs}*5X^P-*I9gTHLBgbqAEt>d?v2K3HJ_mnM><}2{T};IN@SCrco0Fd5FAWU5TQX9F?x+5k6dHu8ozTMUrX3DBl!3ml>P0!=wOra;djdj{dq$O`=4V(g#YLgz6iOa%l;Ri%g7#EgV5c7d;Xriz1UthhwT1e%jRA}=TW-52w(DZ&QU@KCG_T=W7+OK*xveKl&)jL2D(g_&E|(%0A1{aNw`<poIs$CVi{*@Sg61{GXv{j63>i{r8tP#i3-F6NrIAwloFE=njaDqgfbRMZ1{s{5bhn^I3@7xT(pJ@4Nyk;U>1;#=&->Hf`mf6Tr~<;=9|B#m0z?9zqr^DZ0(RgzFcpwUAp!hv9_>Z!#paL^%b-fR#nrVkxD0IZZt5v8z&JCvIz+bfr1G;!Go-VH}}o`b#t@6-`pKY@R%UM#AtUZilUbCn3&{~rLax1sXDt;XGkqLAG2FCX-5PWE-*hRX(V?_bI#oh+Rh!rv;t+il!U%pGedFF{R4Mfkb`5H+auBhb-wX|M(2M`KDrCdrqx8!gd*<K*nZRaUaB|OA~v*gjR8eDm)EL=RZ~X)<j!+?_#qq1+B~zl-iTIj!`CgBpnF?0hS?%ad}oQKkR=L1jYuTYmDv4MsJlcqH;2GRN}oHoJ}uu9ueph8LIP@~=~d8yLEXf*QkV_I!oot*bU?RG5&hb@);My5k!9wGV7p3DA3%VFBy&%ZvPr%|dHEX5Dv}9>At=%*-kNK74oY4I*-2dH-DEpUOc>oX7dAA>o3xA~v#+$@HhJw@ZRavUDMUoE8bFbiu8vj{j%1AItTu==Y^bWK9@Aq+M3|TuS*Y-sqs73ePz?X9O4FR94-bqAwWzSjkifvG8q5jUhvbp@D8@?%5(g3vC}0v*m8y&#c}OoEDiFWzNE2|>1X85VDurRYnq6r}pbz&RI_8D41m4zua}Lf9v*JJI5z)Ug@iR&4o@Kc18FrqHXr;WdK{7i*nvrPZ-Ri|?rJc>HWjUMq_R>vIH9y)WeP=DiEKAhMU~TKw*xbqB>ehmKCEezELrLglSZP&5``UewuxM6y-91);lmboKKopp@u~quk%<TKfu_d<BN3R5D!^%DrlW>gM<(RKYSjJ(2cmNSG*E4ZM8#8m6WR_l_`QS1x6NxCM0|pv>j5g!K53QwI?Upg_vA>XS=wos>J$3WA7Z=n|yzF)%k$Hh426^r90P&BguCLYcEX|LE6q?v#3%x2!KSrcOxGC7ek}RND3pP-QG#-U6vq4cF(CW4e4GQ&DwHVS+1*j5T9=SAN7hD$?m^m>SIJ}eOYoo43pG$LfXfjjRU6ZpUNuRU$wWyKY&kpD>RkZ4T$-bU9kCwM=ejR&$EIuQb;kLdt2bnVBH$~2AaP3bizjRaVXS18l$7jwBo5`UnvObXN((DIvb!0Rjhb_MMpjp*GWm7h(tTCnp#G}6$7!XDb84(l|k5!N+AX+(sKlc=UADvnK($}n5Ilr)M?s{OE#Bf4elmDFKQu%)E89N7~qQ0#kS2%<2%W$Fl)^|~Q*ZkWB@hk>&>!jmwFqr4|h8_P+&tf<*&Mi-vsK53T=Z|w@Jd<(gVz-yxHomsp=<%I|z3gUhUmMBLc4d{@D!-pG3GT&(><i}>`dY3~Y@b>~(ueu8c@D=R`hRJbewz@j)uqh9sIOyKaIGOaP8j-wSUbLep&E@wGi6olPh8jJ=ksBPSo5KqGoj%^_oF{AE|peWLEghK<?v39$(f$-L(GCyDF<iLXkMl{m&|7-zg(h5H$yvd?2Tc>oric363rt2g^_%eubT5IRWww*b@GQoMaTtUjsjXySOgwaH>lm^Znezo0;5%G*M=TK4x!MhE^o(@$?)IlV66_aVR1ySjfV_xm;=NDFjc}dCrSG%z=NBUT2QssiejC9*}k|pO^d<fW%<}m&-5%6qYPat0103qf?*t!f$ockovtqrrhgT)6or``3~VO@MlBGQ@!Ja!J{gZoW2`Q1A-b2#6_O;L+RBYEM!Daj+xX_hCY7MEOF7laK<!c={b3G)Oli7cx&XT{uX)*dfrkfYj#i_(VB`_&1}Y==Qc|}S3{PUx1Oi#rO$FhX%|VGb6}xVF1B9`Kyn44wW2~~tVywF4pjX7TR84bNEl>?uk^nI$7`4fG?E(hNVi<_$CgXLqP3v-TR2Y`PRFUdxi0C4*?m(>5F-NmQJr`__Y+5=LY_Og^X{aR%71|`3Tn}0@RhaO=Dac5$3AFOjllV}Eo19AXj)@5>ES)H?xj#JjD22iZBsvF6KVlvZr@}a%3DUW2jI^@MDQQ&IW<zPFgNTA-!?`BsQ}GdB4H;c^ur~9$Ry0k;D7J!vuxtX$FzmwFm>Upa(@G=6+(zn*+1GAjJ|0-4SwSijD2n1>CClX!m`dg4P)SJrt<BxL377~oQg(}jaaFA&9`uh~?B4SZh(f24k)<9;Uk@aZ^y#~5`5|O`if_4mPv!Bv{BPwJA47dDA;K(lz#^dxjX}>k_Slz0{$pd+i^L3h@T+VuOLs%uSbucy8`iS-FAx{42m-RIsbMufLeX`^Arcmzp>4-h7!8cZ3}IHUtxQ6%62x8VL2Q3kYjP}plpK@1(r7pIJ1vzCDMuEeX;8|~wI4jTJ0!FFc7)#IKYZOJ>ohsk(mnz;#t%x8w=K>~$2jcTRdo)tr*1cF06@itk;jIXW#pfqwD#xBP<PV>N7g`^89!)5%c(xEDz|vfX=98#`mSE61bJ$u5dZ)H0E0jP7#t)U3B=K8FcxNUBq$#g0*I2y4Fw9rg{UxuRS?W@3?tGY;s6j3V4z6=D<E|x#b+}a=!z6xN#Ri4GC;iyfD%2o_)n}g;vUwtSae@ukam0m+5_VuAg*i`BDmz&z74<>VeNIH(sZt?2bWm!yjPUJkD(%b)+^x?TyL`ji;p+dgucdU9CD(52Pz_lJWjYj<Uxq1Lc~j@tPYP7N^s%p-0ZS(Ig9JgWQD#LEEYmQ#Yu-$p@PXE58=U5u~Y<E-nN!{uhJ0}U{OTXC8*t2^<rj%(Q*BQZ<`=H>?jcsI9ele3e3@%4zL8!Cy+bBY;baq-<7;vEW;z%=$@I3baZhkPcXYpg}*m<K!aH}0)am73t(bI*fO?Q60|u70k?J@2y1J`ogAQ9yoUHx;B`I^=(ip%7P8}qpGrX{s&L$H(ZVPYYrnhfaCwAghIye3`L9=1Hs$6$mr_;``bx$I?RSY`N|pbCe2HDiR+*|-4?>tXGiTIzCaZS*^z*S}*V{sJP6$T8eL_Evlr#1JT!^Da5547?&gK_j`zYl>1z`SeMMK!Y(6D9g2NdS7{_7RwLOSbuZ3rs$H|-F30fyU^jh5k%gVsj{Pjd)3DTs7WbVPhn!RWAbPXuKT5eO%nZ@O#57v2CM1&Ey%5b*LZmWSN^2&VTwp1l=*8vAoJKzI^x_`9I4IJ$k2cn`9#i+xnXP-++=E<y9=w3y|(D%8v)VfQ^<;-wmIMe0l^NU{KcJBQQ~SH0Ip&Q{=B?>N2V+5($Rc$;VJ0s#o?EDiU~KW?nv)`4o<CxR02JQXNO!kk|yPRx4%#7Rw-)*#<H(16nDR*{!MXa_k7AJTgoCaf8jzby6-nLyzfYcwZ&(oj2{V7Wk42^VuCf}OPHa~#uS-O-sFs2tu>#Ql=a%Pb4cGkED|E3K0N9}aV{QYzi93Z(ZJ^PU9OM<;M_4KM?-fIVRq+oO20bq)JQM+X**xBLP#>YcL4&RjQDbk$~MscdnCxH->kLg&3#nCASa3HPn<BYbmz<2B8@906$Yxyrl~t|s(+rC5q13F4!Gzwq`ju+8T;3<^c(bq@H?n-sMW%(GOM@sfj#mc$BO1Z64@^MRTa9I2LnsZw@MKuW(0J;KCBTPH7|l$8R_CUz7ZQhNuhom28f=zK0nUX4(GDP)M^=tQNKMQQVMJWyVEfDtUZVc%TXHSWdmT3&$h+HZp53|sJj*~cuiKDt#Cy>kq7!ZU&s)J5F>)io(hwS1Bp<Oku+`X+ZLvHPH{7<rvOa&$(Z84D*ExYg0^7&Q8m%~oku$J0<dUv!kim!N26&)|w6Z`6E*4jw#P0MtuqA~WsMsFu3BpM4ZTU6Sirm>sLyU<M|VTf#iX&C0wCjrt)W9Ki~Zk*h?WW$=R6dJ6vT$pkCoQP4WEE-jEg@h?<mTBGCc<lYZad74sS5m!yXMW$AM>f?Bw>scExZSHV9UB!y6X%hGX{@y(#Cf3_DuS=72B^1zc!JplkLe1zm1q1RKN)1pD<TI*rqNuSz>V)jFk3VKtXk$fy6qzx$Idzdk`4{k}2~zL=YbbAmPWF(ZF|_L{+7;9jn>jKogb1iet70Fm-h#T`<!!n8Qp6JC2xw3JUx@*GQ7J#{3PJn2^0zpsQgg9s$r1bs@vdvp>%r~E4_)aQJHJITP@c!L!kDh>Q2>+28hYWedKc7O1`oD?fpFn1(CQxxA-j;8yYxQNO9@s)nG+}<!Az=AAWbiy$`PvT{B@Qmw^Z7f1A%BAQ3^*1s(PsCtwQwTNH|ec0e3tMRNA@9uV<JNfP&vNMXj+^u%=sT^l!q*F1%>ZwWDg!FCzuKuJHQxT-C3-4K&=~a|Ur!?W`5L?aoL(0(RK?E}TcjE4RA61tx_38Vi7x<eduD*sE|K(^3PeZLpq`b5eu3-RR5tcsACt<g~uUMQUy9uLbp0g}+=_oPB%rW&JFX4n%2P6{odGA1ydvBP^0dfN_M+!)6cFs))A)!j9Ras&}n0gjtQTaPBA{z1@^Qi|q_p>Fx{8NGG|z4-02$T!d*e!-f-&p$(BMj!d`{K|9;m=i%tUPf|^tdaDeQk|I&96#5Mr)MyM3CwM_b*uYlYK!h~Ri8EftHyfDT#^vRRNunA6%w<uzn!Ps|>%)bNr&PX%Q{V}l?)Wfuvd%k)-I!Zx>ZeUzF)V0dm1tz)ckb3@v)UDHiG<aF1znV4$hoXmy)(-w)*Pc4MgE)N7x^*_${Ro^AQZ!b=TCDJa(MyN&BeDubQmL>OGIVe29&JE%@?q{-uEHp3=+&XYpW*N&eVXY*B#4t<IBb54(B>Fe>Ggs(Q={z`ULGV-Brtn=ORK31DpEe6+eQ^E)HA;|F6U{<K>}-k#dcjJj!G!R-lj=YXhC6*gzNMhzlvph?lxY;$@(t{Xb06E(Av8=Y}P4qusamXUCT*Lx~zI)PEgrsH+XHD1MP$Idz0+XlhKUyx7Cjd480jaaXJRG@_YK1FlrHm5$Xb1zjj2kJm@tsep?9=K^Q#xWf|aXo8o^tl=1;O)#Uy;DZRBfa>9A^UzuP4q!raeC#Wfq7#^oN76RJ&vPka`m1tJE?yR%Vu1grFGB*<>bPRr51>|AfN~2L<7v524q~B@C|h}R)8^BkVg$?hsA4ToHJXZ)|I45&aR@vw1N82BBN=4O#LT~$a4}hxBV$U+`RGVzz(wW$1x(g;5++;px*ErW)<&wge~Cs1Pg`vll{^|l!Xy#RJZ6elr=<vW^7&Zx1wVfZI%kqH5^I|@&m2XkBE|(}VI4)X<V;ia&?&Lhc9-m*|AKn~mQ@u<tiUcwX7lYH5|~rTprogV%u(7Y0!ce%yExzvQPWurXEQw1wL6W~A^?ab?TzEOSj;M?cCBY^;1<MF=K`aj;;4aU^Cl&Aj`FkXAsYN5ImR^UOgAE=ydZgyMo)DGl%1gw5$1|iiTMio@(@0TY~*Hb$$nCZpLc*P65TC}uz+noR^A^QOhD=X-R}N_H!@Y@I6%$GC(Vq^IGN)T7^FC40oR7Y3;vWhgf#BS<v9*&wjpijlZbZcm8S8xQpR(Q#;1`y$2b=-Nh0~@?(<?C!NOB2gtj-gnzf*fO*w(gT1dV4M%3~j6PJhCB)Q;Q%8_!y?*nh<rqn4<5AM>MP+Od>74&g?74)4GSejKfWCYvih!S9ik@gXJ+C4&P`P;q`+N`u1dhWQ=MjK)+Yz^h>sPKEK6TO{8XDEQr@QHosByBpLnd}>Qo4K|-Na`=&X4}2Yb8kPuhW+x5_My-yJrJ(eP%%OWaI}w35)Gtd^+x+Fiv4|K0BIlNV>nWX!8HaD3V4?)2fFEI)<a8k{e(oXk*JG{om6_tT+V6$^s|y;(!|HP23V4`8%2%;fgU+nU7@8ahfT!drFAg}&8?uyVYI08cTEI0QIC42EWgti@$_4!H4Ugh4x>s)(fowTtSH1vyJ<x%vZ8j&Yq;R6+s=-0*eR`p9bu{kkD8_4S_LOljFZ^SOLBE?i&&Wp4Ag(GP#E|T<l_e@I^S?hNR%#5tL$t#d#VJ|h}K9HkJtF9jg@41QL4Z2KrZ`xiBNUf;4)r<xs&7&sr`TkIXo;t7YG=nK3qrNt_>h4*rT9`R#gA3tA}dVoO+GW<H&7Irl;`4p7V)8=GV&!Kw@PsPYc(u(wjw(`YxwJt8>QKZmx$PnD}-k7b8_QxyA9;>cIyIr-SE{+dkbeP{GLVkOIJnY-ZM#<lK&K)UtvAIK$<i;bH~BUdF({ASo42vjiB>Q+cY8q(4(ru`=`bv-pcKqe3}4(#UYBvElB0pWnDQn-6yR@ZF}+cSFkBW5?G3hIe3IXson$H+LPPB1qaI83htq*+)^My@oT`T#S+Z^Opx~D<<i4b%_*!P0}Y}6g006KV5#)dUa$I1!uqTXiKo&KPWGumw~owg!mac{w9p~aPAr=ht1ZCS-*B&2oobpmOzEugld(o^2C1CJ?D0Wo^g759t#qZoFc;#Pu`-8rHPqhxiK6}c4Cdkx<H!e!WIt7`8+;~tsfKl*3!!?Pvofg$wcesSsBXT7Z`U%{+RCt*8*-XJ^O0|j7A?}(;UirKBOVAr;HWJl|7sd#Y=$>+`ru^$BO`G9kkop3+YFZC+`u(w_JvD<Hzsvqi$w$YvT9+F0T~eh;EAK<vodtT6T0$3tLN{mD+#lG-~TX!H(T9StDi??Z(~RKIQs^ty;koEU#Q>hDeDTbsLB{1?hDg9F3kCCdV--Y2JKIc+pff8vYrMy$RC0+&)|PK`|@l)wL=HK8#gbo%56~d#A7w)~N#*y8_l0m<F^yk(K3;Hn^bHZu?5vQEFM;P~9Znv<^ND%@~x5xsJi|tKU(Z_ne!J5NZBKQe_wlD?g?mm%)77f4F{=1(+d{el2|tXpIyP&A2-v%-eGN(1r`Wcgs8cXg~mvvfl<4_~13EDbo^K@V1=eCtPlQYghP<LR=xEK)7%sU<c`@B1-JS0z6EAI^C4*sywZzodPN~>Trwz#{vig;vzX3+6jP1et23fm(f<u@QO&Hp9T;VN~V})MTmpzwmyVV!9l%5eY)q9vlW2}hhw=*y(kLh|J_Ujo+orXAcKo@Y@;uA=A!xP4$RCU+~fmIN$YeH3mc7yM!qns?0>Jl@v{MxR>qJ=6lQ_QqJ05eF!WOepQ3+YTD)m*GC{|V=qNhKoN&MgyS@xyI*w;6_pk=Po>C_A6<mQ`D7t3{;4_Wy+DaCl8v)(K0gM?DF|#a_c}noIC+eijk3(<<KWPaa92uTsw*m2%5ft$JBt(3rFk>yo>8v5HrXN19qcK-lZ3nM<?wWb%dEI-+0bu7Ca<b!ASdoU*C6y)IqS&Lsep)4>VP{yGt`AzE3uqm?m(iyrmGyCQ7>7JSb~I3ck}N17tZDE+BxuiK;w-ts4}xBquAUnA(&p+04^&tPKouCaEAO7mG)cg`*oGgO!PYvr3(7mc1%glqYn6jmf%NrCR|Y#MRRaSoOn??LAG_}`uUMi~10X5K*<ukWGM}@KaFU7jnY#m^gdhjm(aj#}^ajG6*>IohAR-^X^^?o6)%(_sa++X(S&1Ip^vioNh{CQkU*CZ{acvz<;7ZEHB;k0vo_u_AB$k<EK|;#qZAde(#N(NJoZRXIh#ZO5pTWur_6!`rfY9$0m~(`!?C-+yNhC)g%4dOD%fx>f-ddTbmJ$%~Js{05o&Z9~F*UAGd4dbSgwuTIAC&$Lq;NrKR4Id*t2=in+=M`!uI9kdWqM+(tA(Q#^~R9~-!7Y6ZV5G{Bg?BFH8$mJ-6G&AoadL<ov|CM)%EizwM*rL=(^6;Wp=|~C+z!oWD%<5R&9ec^f?_Z{7!#7FkA^MgrM&a>B$6WzC;06H4$^zx?`le@-VsS*??<z6D?GEIt``Eh(?Zc<xC}Jd1%^HOe`W;#?YkSZnZ^B6Y@U+5-5}>Tmus&!rz9R?<zcZ3mG^%C97&5BZ;(Xk7I?gV`kNSNnRFoR^~Yrqm#RuttThahl}vGPGr!L_nX>Kbm+WRqh>aacr|=lX{Ro-dGUs0*x?#$^9kD?29of4ami~?_p-@S>=)Wu?d`i2adzAuB4Rp6v0`=*S<^6A+2MYW*E)6HsOKbHBT{Mgw98N?46xONeCel$W4od(<541wn9iX$(p-w9sL3v_@ob=1Sz#VZIZV1p|3zyTNyP(6e@m6|Fh0T@`v@7}J=*^z0LefH5TJ-72ZzjxjMBGD%dxbihM?P~<JoQ}8UI|i%pd&?&igSJknb)=Gg16YB<RPEL6o}d4$lVk7<{8)e)S*mI@scu|KOtp-CAN2hc8l}Y*<tOa>lZs!=FA|7OrY*$kX2;<j2gM$?`=|V<GOlE0rL(ieyzVz@{^-V#jGib+9(hLq?hnul8~6F>5Et(O3%vcFPS*zcW4=`fUXc_u&VksgGt<UK#Xh2N8si(Cmbu_~7vix<h5qDUH;;#Xul#+r5Hmbv#V}7*NGmAr=4fepwv!QbDJv*gHkO;Q}v@PR{l|#)KXw2Ia=ws&6#_v=)CRUmx%VoGr=yv}gBLme@+dO}<c%D}Y{KnFWYt3Ws*oBvQ**yW4Oee9ud>t=Lo}SKq}4ECIv#yx9Mj^&nxjW~M^-%wsfyl8IP_n{ZZ5dL$rcedyRIbwR?Q86aI^pb(%G|1>5&Zq<_kO_^bI1&*79Up~jSQ(eSUqO*s<w!&a<57P>K41H*L^=|HFpCYaHfN{rNH~ocKcnL^HqcJJ7mpPyCV(nokbz*=^y`^=$L!c1FeJgUSf46Kp#qh^vUTE0c%KbreP7IJ%JjWKg&4p-JuH$6Om}NlGz`nEpus0mJP2760+_h@zEyU`;#O0AJS4(E5L?eVV%OCIFk}Qa8#+6cGZ?nu_dW4gL{eE($_$F+f6Q8SuAyopz0#?OVIc&AqqOw)+WZ#pUcMy|^;qfE*=ZOt@C{yaj@LA}nw`MHA|5tqqZUaDZ5xqZ+Sl+o~XVigljQs3Xns6dV^1}(UzC{t=F1%l9()<D646cGjlx?sQoB`vjJ>4Ms6LN!fJ!lbW_Ocm^yiW!+&tGf3ud@7>UqFfOgY4uN0NA%S$fik7CJ(r#k*=|mO4-y2UhXIt?xw9}9ONgeDLpcb-`;DcZQQ@V%G+(_*&~*}id4#t=E?x0P*usK%010AG|H_~l`}CPu=p?Yguvpc$M&t<9I=d|k>p5pit?|z(3kL_i`)mU#`l%6VT58ONH+oJoV~o1!#u{Vd%z^Jum5h-W3t9DxDJ##)i^qdTL65315OCX@{W(D!dEJhoJ)v#7!FH46!*{dH_ytV7`qFV$IH8|ynCAiEDI^#yb&LYJc?Amz`|hzWec`FvRvzv5k>2!^Vs_^;v{2~#I(y7QfHUGCNC&4pw&(qpSK$l%dI@oBK6qd9#R8l5~66BTlYVMT8QPUk3tauF^4r2*&9O<dk@cxAQK~4!G(iF^_KUh!d8tW6p%vI>&5{QsyoE66ru&3V(VHSezAf|P<SsC(y7Pbmpc7C<5(Y9{MH%3PvwbxS<wgf5Sc|$&pFclBp^5?ru6^?G7>GnMmT37KtLX8V+g1!eVBGuNJCFLx@?71p(|GzrT+ckWrV#H4qv$ui?DVb#4gOV81EXHC%%#}@=Ae)S4;YuW*54vl{-WUew!SLwo2aZ3d;E}o*JP{f2hIKRntpd%UW5PC)87c^aqtMD!vQ#Len9QYfJ1zeLUEkH|X@zS@}CEz&jFfu5<#9JRFp<_%X|(lOi$Ze~415e2AbEgwm_zLS@3Nz(!&pE>#!O>gT_wNCD|Z=%wx?JQ@eYFfH>%iv(cMYqId}n4Cr6)D&iRqnIJgU>)nKktCcIZb+MpvBV+=7!JGaNq)(jAtz*%L>@@ALfq)+$z)GCQmTQVDJ~Q7>&+#jWzfI^9LiOh--jI7fFO@MvP2`iF+`*kqkkVZP0Xwcs3L5~y2TMIjx@d9oQD#IGdKQG8eCc>_NcZ5Q4>ova#?Ux@YaB_e`5JRXd$Oes5Jr*SCsf%q=>xkdJQ}G{YEOAu8Qhn)MenIlI=ldYCp;55K}JeT=x^!Wa6;n7lY=aKyEp}yG?jb!w4rzoL^YN3bl;-U`Q!yRN^VOXzup43p<MxR{{wdU93JD8PU&~z>%j5tr?J3)DrwX!D&TGdaadMM54a8;F?;LZ8E;ayM!~YOSuo++eb~9#`^(^6JM*Msm-QYWnckKV8v{LJ;v)Tj#d^)qIp3+Rk-HO58kIn{L#3N%)Qr^MiaDtiVWvfeWE<MQUF{f6<3DME09Mr()9RTIe@s%BEw_jM=$R)VnFSQz&G}>*ghBBYZ8IAKJK4h{<q9|QI3<>roKCJd(<a)Smo545o*Zucp*{3KN0txEG$GKI+IHtNrjr}vFP@fE|A}v=OtLB3nrUgU>Kyjq)d48klf(zWCHK~aN3z(X3qH*NM+3%K>D+%-dtk3{*)X#vs+M%pfLUV|L@h3Gb@>T?Db?b2cNCQhzpW`+^TwW<0H2e^Cm_+YNTQuK9^tcm=zBFN;`RH6XPVfXuts6@wxBHVQbD*nO#X-7`hlz5jIY*{$_Pl_9Wk|6>V$DjCDsue2(O0aaAfbEwF#vh_rj9wDH*Kg2!sf*c0;~Fc0bxcMta}F;a9?#F^d@Z9~ClmUilR2`fu{g4{$%2qnOmk?eYs&3L3=zcg)7sxJbt=#+&9mkJPztU`)?a=b8#AoM=m;MP3dG56)%yPQO*U@j3TON*^)jw$esEQ>H$g#QDUvBL-LPWX2cQv?QRs8hP~$=c$+9i|Fyimr^2PFqM_u|XV8zZ&gJf0Jmo(4$cMQ5PWjQ%%Cm?5sVwbch1mSy@#JMSD~4W(4sljaigyW}g9Fjzxpv;Cc82P*EfvaDr|{{Wwg+3}Fd4qzup*$=&?mGSRfH-xgk&J_HVL>KjwQp%T+Op$RL^(-X(_luL4Wc!{4g^%BG{6_*<NH9`*1rqjsGLIrocY^K{AGIOcXn<jDkufWPP!fpyP$f<kPwMeC(JIstW>_lt^pMKB{R#8IC?6f@)4zqd})oJnAiV<!AQkElXa@Kd6Os2j*r764;5Kb+^y;1}$@|_Q31Gsn^x;&p^H6JZb4iF34%{Yqa>BiuRUJaSD&cyZ*D*SWrg@P`^q+M>6!9t_yJrk4o90g)m+J8|$b!<)bXo{dl7V_z8qd{Q$>um@f(4aj@A;s)fvOGA)z~0kXe6OHTNy6O$sRkb&#D;zQ@B8|%JvHK`Gj8E>OG9z^jNX}*`z%)kJ3Ch4B9*l?qwxu2H*8vh??GOI+ZFHWzuZQEL~syRXl0uht8xnPG&kl6hl`z%6!l)I5tHbVN#GU)mS$pIEb?UeF}foSn4hUt^hdx{jvW>Ki<ee4C`gjcK>P13-Q%e0D(<r*O>9wbL4~WSe7HN0h>z^6hNG0inDBv>XTV=QB5lP!ntYH^$FL3&3FBZW-Af*t+{VDe>o>RI+omL{VE)L&C^9eZy1mzCoKgUkw69<`Z$u)9EO3YP>|XGE0}!@NK62+r1cHzHBgy;a@zFaKl*#V$xdB^zvs>S1kjq5sJ#1~=TEplmN+T+N`ayW#<HJhJo+8)fjTt<<cGE?Z7q7!As^>{l0346L%eR4n`Bg7;=>g?w^mKl$wrl#`2yyLs3Vz}CAyi$}S;$1aM*%&%E)%|jtZOnTv}LgI$vU8JSV3kk&;hW5R(!H1PHh0k+0SwVYWeKde6>dG&>FJ@2{-g$0w;T9v-`R$xG|GXRDlvO1C=*Wttl$#731M3;=@U>mvxoYfl#_{YvRKjA+Haj2mx$PF<|$0WR-6uRf)40&?_l*i~5>2k=z@G2q)Rk$3E$?^V$)H2&uzpR1rQoTEmJWpNv8ac<r@YOKlGV@HUTD+<BZo+&p6g{ei)66lS(uH&H`HRv*qE1Nw@(3<JH23Mpm%TSfz<8D3h+Lac%;xKz`W{FQt0fTL=P*_6gT0w^Lv2-;Kw537}H3`LNhRqSDk>tQolI;{>nXjnOdZIY^o9bW0i4_9<{tL1bitKQ+fC^mv$O>vW<aI4W}GeTiVRw>73NHBkT?3v||-d44$TUOv?qv&l2JiBnp^I^F`PcNzj;9tA#7&K1xUm}&V8oF`81&cLgbz3+*$^ViZs#CS@5<jU^YaO{@+s;(3=4d~U2mNaH+}Mf==seN8_8(e`bU67>p#CNr?#7FvMtlzmarJSvU?L_#x$iW6${WAc?*>x|M^Ik+>MID%4NMykP&+xWteSTSB}XDFuj~cl$U_>QIXq^hV5E^8zOGTsbQt-7B}`Z9N9x92tMyd$2pU8dd5f;|XLxpw10{0+g3Q*ZiD7>PMj2TacFqRD{X_as_AW5xN=U@e=aU$I)J6p-1Smv1NeMRi0KLKo+NPlvP;lcxbumo=47%I?*<dk<fEFZT9P{@^Ppx_bm2p{){<Nq#)bC&Xmq-HoSXc%L#`@LWtq(lE*37=9lXTU+?L<{?q!Zoa$qi?hUJ8<KE5T}^@6;+(T5waXEfl_fM{x<-z=rCnlQ2(*a1cQ<JgW%s8&eR2a8FxTBV0v5p*(*FTEq-IP)4ju!Hx2D2xJ1Sh2arglis7It7_ERMigj%)jQFw27LUa{k*0S6Hn5}=~1(4GM6xG-5LUf()fN*fRFcZ`}1x`$W4c4M3TKI*|aDP^|PTRDlAha=y^VLtAw>t=UA1c103*~`*~KWWj7+AS$lv`A3MNdv?pOJGda5X!8O!;A(!m}&=Y>GBvH|wU9+eYHzOZR$W53wnJ3}S{EZX@V@T_?X0)`h1x5(?5mP1JBel)&!HL1owAyg)TF_lCJlc4~Ie8X~An7vRU_$W(`Ng(kb8hg41+>1QoPn_~(`v;=J$$S2O~Hrha-4-_`3NboSkJ30%5>Ai5Cjm=(DgY+xb#&Mjh_(BQI}BA+!P$10quq4lotF|F*|}Iz+jM;!Vx<*ElqeZ8#5`&$AmGc>vhHd(j+yJyl#l4@$K!(4+Mg}L4a|$)d;ZU$g#L7;~J=*3q;*Mhc1gVKi@bM)cw#^Aa__lMENZenLIU>Jg@G1Z%K{#pO{Bd5DI!-yPKAh?4OD2QqapHBtrMxMJ8stY}kr4ZO9XFX%bUxLsN@-9W~MpW!n_m+X70Q9w6wM!OoWrE|gO+aJ5W$@=g-0I8P&7a3-$dBxtQ57mqTH)-et${=eC2%AD5+f0VO3_=cLaGs8%%WCm@;6|nGis25&63BxmkUx0wEe^zCsV{0U<0vh%+CJKwE1bIGL2Y;>`Q|PkIoVun$Y?m_6XI0<*ZrIBy!Ct=EAfaat5mHs_d`;K4vS&caI{2ZC!%FZ=@l6_pprtV+;YR#{-wrMogGRz$j0W5T9Az-%W+oZDuI#3eac-R%>|Ssa_|>kXjS4gdQ`QvxX=wS2S{d0IKH7gnMqn5m)_xk4LxB%yQX+V-DvprcB{BqmIa9lcBC-Rnkx`dT5(j93kmffp=o~C*V3qHF!pzJ&U-~+$a-Alc2u<&<RCRF6L7LNp_}`0(s?9J<seR+|7uxw!P?o=&hUwOx+U$t-1FRFhp>WtivfOvzB;l%*vx{q~P|}9s-ng;eEJI@xk^T&O4#W&m{R!yX)7cPVS|VTLB|Ii-GdE7;-dxB_?lobqJ9S<4>SPvooT>i>m|0IKR`hE*%Jryd{#qSKFMpRQb76mdGT4wmHFi%5+sLGHFJ~vOpQ#*?+d($2-z@Kue2Jumv#D2(60kos6fsbBMQQ4q-n*=fC1RPtnVHIY&2YXtx$~TzB<^FJ9ihpAbW`J5czeSdo&ONYFbb(6*)^;;$F%5Z<Z@0mW6hkZ9}$Yo6%<c5!!5)RdU6=9?Toc*DT?!TcVhZ5*OQ8W$Py|>I-LdQ7<y<Y?Vjl^#~Rv!E4vSQFGZXS`BF|(^qe7h8E4Q`4xwsiXI}Ww^3Fuem}b9Vz9(E63pW2M5v(z|PJ+nEnERLLUmODaBLAoo*hGXPw%2SZB&D7i{Kf4|tE(KGnZ1$M3I+rZKXrp6FpQb7PJ<oo`ZVPLQ6`z2-xpnTWX>5s1vfQfg5?ev7*l^v(7KhgMIrJ#5PUMKx)6JnOi!6h(iuRN)0X}fG!Y-D6&fftBe>-xQ%Y`pi%5WQa3;~X>QH#!h8c)1Z9M*gFJs$mAJH=3$H3fb!ZTxn(IY^k`9Ajjw}qNt^!oL;4eG^7vs4R^#_g_JC6cB267GnlF@YU~EZky)G*)cHMfe){9_hq7lE(@PWC>#ax0YTD`ruN*Exi5!5lB8}*(yGgaN@o@_`>*mgl(E0J+gYfiQ%tgO&?5PIK-J&=4204osiQ4t01|=s__w0pK}dKD&lo{N}al~^N<9rm=&AH^bYEv)^4HhG#90WAx?omDT@fPPJ^n|+=x|L0&#4t!{1r_(;sYB*?KwNR-f!q?dvC?*ue6n#$j$ec4lDpH_*89Dd5K-#Q%yosnM1SiOJH}x{<3g;3`T9KNYl(_cFo|DUYzyq`KZ*;9pk->OB=LaJ*9t6KeC2oAdpCY75}S%by2~tvz>YFq-n-2KRZjqKl5puZ)w%QjyHuA~AOk1IJ*Wvf^r0SjXpf@Kd#ME~(7MLTHpAB-M!t^uvr4NuBn^btre41OSAy#Lbj)ye^K|>jia@f4&cg-%+kD***E93l0#Dv2lv=+~^{{if*EKIPqVSm$Cp_7kViCDdKXmwh&pqrbSD~fJ3&9n3ykX!nk%1OLhy9LYtEuxI|2Ns)!Smk+7~Z|A7N7MBu?KDl0p_W8-v1#^EVO(coSGxFJXjMV9SK#}0+EH74S|uT8*2Z@CZCB2wa`vjN6D%XKxh7(flDa)RBeQ?ktuQmTY}2g`g&h&pJKEon{iV%AeUO8mn*1meX(sBTT<s@p&~EyoHpo6m)-&$VUn(b^&uh;)drVKrrhRf4E@AeQX5fJ)mgKu-m9CYlhZ#)KQ63W7NtU3rE^CZy}o$@kC{v%()iI=v3C#ti;*j4-J{g^i|fY6`%ed{35rS?%A5DVwF|?An#-D_Yq0jn}wjMK<oKf5k96AeZdUwk%K7)Lt`XNohJ-gO~aAgGkF4rhYl7r%Uv;i~}>NG%tUlrn2*_h;yj_>tw8fP0_ZsT@wW{nAhM=ph4;=(4%TB{cnS;yGL9if1dEsAr=rgMzskhN=N8{2KwT~kT^c)M2Ov>LLja&&ZnY`Z}l6!a&Jz^mp|4VU8=Y&Zy1sG1Z47I)u_5ZxsZnp>jL1xWh(<_O6TTA5G#UXw&*xll6|A>SwKo;=Ggk?OEHRJ+!$lwHPfU$`?alkj(tEH$=8@#vMuqzw%!&Qk8&`3X(q>WRU+yBVW01Al`!N5($AJ;47iL4Cg*UX?MJpH521zkXI_!8FSSy4A*ZOQX?Nqy`g|dLH1dE^1rc6MzcLZM_R*1}zLjq~VM;9VX11JGB#6~Qa8vVeT&Ub<s1z_G?z>S{^V=)th*$dLZ10tlv;7(?o(lb|I=FyoO*{HSw2c_4G77%w;*N(3<W;1az8o;V3DHhqJY{YEJgOqGSXqjX^=g>W2Gnn&P*(D}47LwS%%-F_!A`%%q2iyT)RQ#NSwwJavgK;tQ^ICBDSRWL7iN(sKxy&W;}b89fo{~N>_bNhS5|&+1rSQSndBEnv<*NvIeyxfRfF!*DHjoPls%_Ghy8l%F6Pgmho_3=A{MW#H~Gj=9FUZ(q#GBUxP1Z(nik{IpgUv`q+%2dhMIbS>LQDim=dSy7asm62XLt2bFPj5)r&4fC(kaxurYkL)o2UcXp;a8jbTXuh&7s=#m~5$H>vHK4qh*Eh!QfR%S=)HnGvr5VfXacN#aj&BORU%#Xo4k=gD7y8C&-)Abx-W@g;=-r#pl{zvlPi=@aI(=H9Wetp>%Pm#$`imrUjYv?13)0Eqt;QkMiMJ0x?r-|8V3g>Qo!B_IVczxk}2N_))TZ42>Oy`4Y!XWGHUqdhAczI0lLC1N~nmKT7c1P7<1m?tk|#|)VIAU6(R{_>*D_#UfKKi}{!)ae9ok+e}-p|6%}2iHXXhm%W2OZj=;Hw-ha5I?w+F~a?4;n}tUw}~l%4qKBihU4V6|Jk>;@>f;e>2(e(Pg^>$-DvNuhu@0+kH%$aDXLV{T8|zz`>&>V91$weRtJWKK{8ohFij5giGx&jtA-x951@^uszD5ujb-trCn3%RVHXNPYPj-o%&)W;k&ffQasujytDwYnm?^CO7K8eIF`0Tf{Drf11{CTG&0f?m+#0S)Kh>LzQCd5;r!X<ef04Jj?bAFE$RvnSQ9?bnglYr^9br3}B#5UCnuiPWP$Fs?n&Bx5!IH&!(kfn^2bR-7jQT(i^~e(D@HGsLoU$%h{kX)<*h1q^i#v?7)bnR!9mX|*76C|5bPVit?XNL$e}0+BDOFC7&nFzIkouC@{mBwZF|eRE#vkj2lt!-B$`Eq)?e`*<t{%7~@)dG(5Z1_zg7YPYW^yu;<wl|`y4PNWP*5z!gVTCvCVU);RySN~(f3jWmra}>)rqYjZl$A>XzWV`GviX<u7m#ai6keKw1{@<jK#7$_)d!DD<70&s5`ngr|}*pcpV-PE8(UEpbIs_T?C6m=B_mhkb^tx(qVy^UCtFE8&-VlbE)N3sWJ@)-hWPwIcY)EfEZgK${J!9bk@f5X%Fy@NfZytcbH}`3b$>QiCNGIrB8X=#jVRTdWEwAmysY-KeE{QB=2b)r?;a8(8lYh8x2g4Ok=v4=tOZO85jp)Rv@)4`iwwbO*Nq3!;Hzdm@4#kFczRna=yF<hx#<`prH4d_9^$z#R0&7937yS&%FwZuw+pLSi|mO^!Z)pp7YDF_t-iQ$?`HJk8R*$G7KBN>cYq+2KhlZ--ooz7>9bI*^jK=&d20Ui?#GPE}i+w*A;%GZ>lp$lq*;9%KlBL@};u{p1y0@yf(OFc5;OR^AL#dH#0>}-y#L8?;v9lGB6n^p*_c|a+j$`0D$tVe82A-zvx?OhMN%{$-8WyoDqCYLfFo}C6$8+HD+_d40%+?soVjy$2xB7QG27_f*!6@H^~Hq{Y(>C8A}`wN{Gb}X}0ed39TKlXY)Z^*=G#824rEwBWj)%y<=5Gae4YHQM+Xb&Vr~2Lz%&|gMEm}*PgS57kGF>yrf~QwG!8Nf%S=P=&Oan@;;9w8YFfcSvBkm!EZoC_6NU#dt|q0pnl{m@A1tiC(8cofznL7L?$%$d+zX}-FwUuM)1A=7-qUgNsQno?<lTkz%odh_94NhbrHkS3Gr<6)zj(AG&4Iz=wHQ&(<#>yJ0{GyXp<YLM|Wxlrd^K2xRNF#?NCZnbLo~?Gjnj74+xpjE~Y{YR<c5>h>{=uDvs+A*zFE<l3p0fybW<jsPxC;12xkbPIqUq?v=3|--w})LhlShTz~HYI#UWbCIg`3lJ=<7?(T*2#I|a@<Ye<z*zup;elw-+wULjeIf@m$IiBpT6Qymvyjp)#Ll)0P^e^am6no8OhyRsLe86==MeQ~c4MtJ;n|mCVcZDJTxFT9xJm3PZaA@EhEe<=TA{=muI>>CUA%OhwQG1YlGRwE14VRjS5+&e+JWjt&{z!#MQj2h7ijr7hKdf$^!QVE|^=B33x^@0TY^K(<u+buTpTx5>>(+F*PqKA>24!<y7TkD(`Wj6LF@6-oZhrm8zdyj8nlewF+@*R_O?9KRo)j-pR0Y_tayd&L_fbv5B$8OP+KGyHJ^@VG>U-5&XN|i|Z!B9S&3J_kf#30C?h=hn<_BCLYM3$VsBj0`fo+Gq;?^Bu8(honf-R%c8sHoF?%B)7s~tfLA%cpnpSElONA<kFING`2ReIjrP@nrzQ~rEEiW3Hdrx?w0!OSsM1fJ=}SyDXq`^DqL1K<1I8UT+zcMa9uiCT6}xXCtF@=8z9rc|ITz||Raj^)%6qm*ci>CG_2-*qN)={r&AV9=wATBDv6h(;(f3#Ml;4@E+#sFq`Pf^(R_t~cdkM2w#C6-DiObY6ZU5RNBI8|E#9zFw_o=_?M4Jh|SW+^=(XhL@1lC#GDBskOuEkDMeCub}Wqmq$78-chU5!DKzPxh3vS=Ym;6065he2TVGK3oA8q%2@YD;8_7!G;b_cZ=Y%q>Mg_bNAeQ-Kn-yr59e}XV4q7Ibm@Pw1HquFKX0enc+)K?^<!O73|3+cjuIbd1&!Bx;5?*t9e7jfM@fv#G3Z}_kMdfw`$)h?Q|V6UJ6ge7*ZVFIg6Q;LcoGA1oT>_80~psahQZY%`VXcEoMUSVpIUU)6pa14D?%z(gX!Xo6ZLFSi0T+W{$@Wm8+d4d4Oyi6RQ!qii(Gp|_ooiY;W22GMJ8&TE61ZqjM_ZLdFBpd6o>%@I>`Rw`qV*|E5+phK_~bQG4z!5cW*-}rXo{EydgTISLM!*YAy5?8dr$C#_<*Be`)1|cH*L)Xd>j7&|-p`jR?oED#`m&2&V_}Ke^vFFZE8#`_LlwcoZ{3Kq81>5pmF>*sdjT$JnYdhh~e_q=0p5%~F_gPK|<CpPO<TFQp&_Rcsjk*O2YVQprrr`jS;)0<)5;UQENi(C2t??y*kE<j3rUPOIU^0ajW002|8s7i9rsQ1W+|fU-_LO+4UMlK6{3F4vZHEvX?IK@estU8rNoCjc&n|BYcwFgfC+#q16lildj8*;3t2$C89>lH3oP-ohS6b08>m;j_wUA%c#f-v*`;w|qq<vJB`58KTo>FZA{XlQ+vjaDu6O!p%I;!hiuKHexfc0#a!Kf71*$sQ@0|Y}J0AVh`xLGY@Aogk%Wk&C(cT+;Mx<SryU~M7VvIJM@GTG*C3lxqk)-Ipb!4+RoREuN>B(b(R3pOvW)D!O<5-<KznNjJnggPXmac6xWJ5JE>$xs9wW1YcQ@rSnn8QPvI6eg!s(o3<S%_ZWX2`0YPId-^$5sKwRyrJFI7iy(O%+5rNcnJ%0a1C6#(Ie}GBwVKO#0p(XvI(XnzkMfqW9YXS^51h6o~H)cK%zzESf#^U|pUJwrgTMRIcKykQOefk0QQo=6xNazeg3j;D4oGs-ew%!+&n4n(<3Y`rvmtczTDQnKhXgC`~XDOGU;^gg91jSV%<$Y0NYM#Kq%8*F*g12SJebyPEzbV--u-$0$r|UB(5?WsshS)6+2k5?tcZ$uv3W1dS4fTsYK4)o`s!#|+6N;AOogResnFfrERdmdXfQGsxH7&>MAv7b4A@o9=MgyHgp>Zxl5ZN&dm%T;prf2~>4YR!dqWmep)f3T%FZiXt%-_Z&&bhfbsD10#zoi=-j<K6ouc(Dlvb!FMEYgq=^?~>U>$%rl1g<HM#-fr_+RA|8mRL%KD}=33d@tn&B2FescK<7KIZ2QR<G{$NKc)1^j?NI79Qg>bCsA?l_&t$GSEgf<!o%l`2lQ;5yuJA}q5(pWJ8~!h6elGEv0QC^z0kyNpV8KieRT}Tv(8_bK}>u5H=jxVi~8ZQM9rAam1kM=Jd_<?g37{6Id62oa3#v00loin)!ok=lelRMFw$cO|8XH+BZNFjOV$=M%@Z$FJVhU*olz=iZwu1?Bv<k8Z|>7<G-STopZ|RiN-#@J&*^oL+GwvuM%z1rHhBt=tdYJA15#ovvQAn^JN8N^paLKWqzmkfec@559z_m@McN~ul}{f6;Q#PE!Mg-&$jS<~e2VP>|9hQN3$M=G6C5Rsn+l3Y`t4KPw_F{G-R{!gc-q(c*MIE`p)%hwdirVVDiyyJm<W`+1_lQ*g)d^7S;lapS{^>OMi2Z5Q(#OtUdGUZJ0H+%CHJf)${BvOi4w|P^vu=6xn-))a~SKi{aRvEaB%5c#8QZIr3CpqY^Rl)!8F!r_F@t<hemIIQRQQM>N?AV)W`>@%P1M(6UOC;30tD_5WEMI1}i}mDzL{T36D1ms_<1k5p%V)TS`!qb~&2Os7Hz)Fjwh)U`m0VOswBsMv4KhR1ezxd3nH<9{qL8Hpm8^BT2EhTo8X`)<?SVg}u@xA&C^#z8W%!7Zj}VAoS8wmTS~Nw{H62sDa2sB&*G%<=`Wh<D_cH3K!x1L&Cl_!pR$w#_C?LvcmW9Q;^moWP)W?pVu27hDIZqkxQ20)jYhI7n`h@v=}C0nZt?pTgl=7X10#kMvWLSiB_~}aT};hI-Bs`<Ptg#Y-ga-UeE{{o0e_y@j;o1`{u7564rvT%kn8NdoB60QF5>}X~mj#gj04C<|N)_7~Bo%J%;#>NWMQUd?)n>c+3l-!mwCJyOA4=|M2EQ(TA5}hsbX?#Y7;aB7tmp9i+=E^E`8D5oHE)me?|$bH1s6$2^V{cl6C?CoL?D2QUtNc`pON9jPo1N}m5y-P>`v5O;v!oy$)L_l>X&!)*5tSk!?RPH`A=A^5&v1<O;fuAo@jDNRJ-SSHZ)lP8WOB(f<+pnb_OD?(uiY+otmuuWM^my(SHm+m6tl0**o+w$d*opnAw6sMle(fU0=RZ*Wcv>^jbIjGnYFuB=cJgH+~Yz}j*H|9=|!tyg{2q)38#9C$h{>!X4x5GzL;;>h|jM^E3t}E^evm{gI+;|!*PlHb0kL7Cv^&NN}Ere(RwcOG1&~o2&=;0!ej1iI?50QPmEeTEm;<n;2RABSkyucdng5q*1`}i9}Buy1^Er#l#HG-cBJ!a9;Of6?c@;RM>4RW*#c|Z)&u$EpOA|UGoI!IqKd0@;*z)*GL{@z9*5YR756(nI<K?4NJcOgI$zk7lHJ|aPBl>(rko*I|*U+pA-=mO(nA)nnA?2`rH7>s2Kuo3W)W0nC5IG?h6S5CPhvJk^72);Ac?jiWN4=+<kV%WrQgH)OfA0y<F%yN;^*5?}43d0<M>)?l&)F&o7uPW9hzbOxwoCpqbPyHP3vMxe1oGuw^G_;P!v-;SyvN7d;6vL8j1hsr)>Uvth*+lX>=+KwTp)KrQxlJjs9q<Mc;<7#5IpqZkjZmVXm%oSw%bKK;Gzo?G_P}y&R{D+IV(>ZSl1WR+8Y)zfA_k<vm@d&5mf4J)GlWc0fNxZu7xkBDh4D{)*#hl~#yT=-XwrjDLE+-Hxh2IAVew$#uJQ#A^?shIRsf0e$}W;WW)1)Q0c(Ni-bFhY>x2CkY^Vok#j`NT%c20V>wW)ew-i*9&W!rQ-!_c^5lS*z*M4-M-erLYL;(LxID<0R@ZUZd(g&pR0D5{+$1)drU}PWz46dVW;-!j`XOU}a2jMZ5+0U9OwbqP$3smza-*Omv;6z?Fl9ig0B}&z}DI_88D>H5aX~_&pDw(xkOnxINTAJMuu}?wajWSO7Sc)r|N|Fa4uM0djZ4_+9rM|%>KnK!ku6+Z&A+C0GnzdLfUuvvC-=4&}_;jyQKok^@U`9timw}W~sOS5g4<Ebu2R4FOHvOvj0B=^6!a~k<cdnN?b{r-SQ=mWyoMFmh8q5${7gzT{Jp_(AqePuD@1)a^@Hx>w<JSyAPDz@9AIX_X?{FwU{G@9et&ph%1*{I<!J&78{SgLe#ZTuF8fZb67Z+gi*UUq7nFMw&tyt{rccRwEyhv!lCQY{!x~-#q1c`RkPZx8B*+qBHVSZ#y1anjwE2BxE05+=>v6r9)D(zgN8FZ9X7KAq>M&Y-}$N^v=jk}3lm1gy|CA`BB^fnu)0xT<yh2A*It!+8%5kmNGk)EKQ!HKqg1<|H@^jI|NA_HUnKf>q0FjIgwp<MJp_|$D3k9r%6#kFDQa13HAMj0b?TU-Z%O)v&&-eXw6rDI>w&e??cpY!0vv{%6waiv~&0<E<mu})TWcOIm@u8d;Z(k<vHz95`_1uDolQ?6lmRRY6)!jPc#YfCgPJ`$rtF1@$UIq6J8Y=ou}<Slf0Bf9pAeCR4rE4UD`tPVgn1&h=9IMPq%s(tliGBs6ea!Y8Rq<C<x(GHBT0T>P=3AWfa!s}m9#N^UZ|COC}R{6*P(a2TC_vD0@=>21i#7HPFkqKgc^C#AfIC-)Y9evBpC1)prsL(3Vsd&f+P&+DNxQ}~oOPndox>DJPAgZ4h!N4)p7uv*850z>#B0ETQ4LnF4uM0sQhO2DU3L2rf*>55SJc!bZI?rZ03oJsc1|zP8lV6*i;9OpcXE8dn?T53x*z8)C&Yc>~zksOFYmHWZ7G3&ZcQZ?jJ&jt+{zejtWR39cs_JfU@w2xQxRgNQ1C0Y6N-V?FG72g>jDlI9ft*NoMkUz|5QwA|nIQcQg(FZHRzVAaR<@g_*HY%ApXlEGICpWYQiN^C;!8E9ml3br)buO(!$~A8zi$|Nm+G=EvE0H_y+G{0eM!rG6*(<|kdP#mg1Xm+x@|pANK~QJoDlod{(0njEKlTQX2pOqNl$9d2#?jS<*>9ZLIHYY1+t-M4`c1ZyoEOm#lnK;MnZXWckww8y5X=NTY;ik8z!<Gt{10d$uo8kGK+vnAVVNI{HRNtKP|P1>M`3b%7O@BTZE7h30jX#A?LYM(J!dgAxuLwFoYf1K8<goKT;}rM7s@cBQlsebMCKeQ97F_4tn(RmF!7f{YSJ_?X?1D8L}nQzjrwPfRGiSURXKT+``cx|EYn4H?bwTHF8M=d5q(ulg#rQUddgL`_wxkGI*H^54Dfe8`w@N++q5zvBujg3}kGI2twsP3_y+CAkk7kfX$$@l^qpS!W;kP#F=jtg~uP_dO~xpKbNIhT{PcDj6e+7h@#0-_p{sMc%e<6gb^#{hsaDNE+I0;q&B84EWUa($i;j$u3nfD^=6)1_7URZ=)_5*!T(w%1iSMD`}3b_4c_`P=;+7@%Uuhx*{s}=$mqED4y;n2^d<Z-$q)+4@jzA!Gl&%&W+rl#$jYLk5kXj)vGO+qSE%KGNZ|$fi#D#bwBU-ziXpAnK=B%~;W0+4+zbar2I$|>gYdX*T?X4}H&xj^%KQ*z=+J`&pDYYDlG_GGumeVcu!t*__$NYWFyq4!+111EEGgZ=kn1;(mQU8Dl_TadO+Rr(uSQ4XaYFj_7({8v9PY3Pt9*E5EG=TG$NzXl8fi}o!{~KG8CLQ;6ZBxus7h(R6VvnWA9w73nLgpHz6VanLHTR+0im8180B0P3pZQ{a-sNEP!Mq<i=@>>tm(5HF4hFw^URf}KJ~$K`Y77z3ZVt$e)d|H(uKY2wv7{eZ4irEzQ#^~%MVzA@i+-)H1z5HPQ8*e?bG?Y29yAQU%%P#3g^s{3OA!v*Mo7=24KUUMsW-c!KvPdwwR4|z*~cp*FY_*I`9n^jfxnxeixII@SM3?zbPCouVYZlPKK(ew1eiO;)FOk5ryd%X)!fjW~L=ZPk{yqG)r#bgP1aXw1N13A0e7K#tgneE@~b78y7VLvIf?*T(t0h9*338xLr>JJmak+wdO|3Us3e>JB#C3xSM|Uyb`hz;5>4(vh3@$Rm4031(Mp22_1Cd6x|%&t^fz{ZLnm9oY)|aypVmck&nFNYUZr)ZtFWgZ6@HL<vtn#hxqG-ri4pQ1;PouS!(u)$BeIgh8ZuMlC*biDPQi6vE4a+zU`>&2j0zc(Nc~uT$a$P@-ful>Tv5)ELWIulzN<R1(43)AA!@aFke^n-tPXE*}ii-<A`+BB{ac2`XVvM#3^Q?Vu5EmzB^<n3+7<97fz}qg61zRoX+OKA?x64xr7UVVK=R0Qe=~<<%>LfiO#^0?o=*z+zWk-<!X5zL*<4z3RVBETj}`DPF@&s5Ws@i2+XJGhC}d{ZbX(Q8uuyb)6K4w(mod5xI$qZ$a$C%bxnt2WLEq8T{4bt`TN%=oA~r~uF3V{I>*C!(iD*>T1xWX`F7&~Hw+V032VT2gA07&Xp|FyWdl{s+pOEwKOp%4)rr$W1N_T}qPNg^9K__7Sm$40Sc9v0RCBau_q%<K>NfyL>P&2MoGkaog!BEXz@qeH0r^9+pNLA$6FbZ@s^jnG%s+K2BNP%e%y(fF)4!^ToQ7RKw0jII5#J93jZdYed+y<We5JX(LYglqLIhdv`soQL7t>`XW=#-LY45tfg<i%#fqjJg<OYy&?Qu!0)F9+jXTZEN0e*E6Q{DY10koYQA1Sn<c2D}o`*ndh^XLPgJTNV9wL1=)_XD7ONK$H1SIO^uuiOnES<Dor-o%C?32duZ+Zq=LP2`1#+@}*2?Du!QioV!ymy)j^u$=p%Kh#}zZP8gT30QGuLCS3G{gnnPuUjYbHDO8x8ZMT#jAfH1RFZ&hvpL3j_MdkIM$NVHbqLE}9!FT3gB{JaP|g5*oeug1$WrMNNx}ZSrh7qk1H@(@rr`4ea(hf%Nx}<c0Mg!~GC&*VltJ`Am4QZCazJ5(o35fVA<H-`db+7S4wYbi`D}AkQB#nCwj%h+k^w|%0#Rv7fY`!maAf8$CMm#gf0b7>(nk`(Dyp6FA06qsqX24AAHSF#;yd86vgsS?SxdAttuzpIxevS=9TC+{{lnWXk)Cbi>P1$Yj9L_1zqHGuq0NYfvS8UXzv2CVr}vk1Aiv|x)9Mn4E@wJ1r2oihGS@))R{x|o14&b>)Nt{{fC!VE?fD!)3uLEWy`06gt^AU*It|V<9q-?1CAy$cMvXg<>r5g2x_C`hXWZsDg-ibaBc>v`%vW6_*N#?6PGWF$v-%kH?Z;5piPlR7`Yu|jq}4ru=cgf?-8`F#bDB;g*yxa6Xo{#h-EGCQMXW2PP1AvJkYuv@B^GXnEWrE^BQ>~FUo41+JZU#?3i|`owhJ)Fw=iQvj+ydj?Or`&ptsABn+{MOW4x_lzKQYX$;=_m<hw4cM9q5_ja9pUCHGYY>Kj*4ht<+8O-Ub}r>ywe%9Ja_XB50@+DJ{We5wjD7F0SlQHfX)Pw*Mpak;%pkc+=MhNTaSfEDXZ=qgMIMq9I}pB=iNa}|AE(4B|6s&7z`dwE2KPT7`|+BMr9xhdAUkwQali!kE99OLc*00~j=?ohzV!fHcP#dtdI*l*VFbZXpQMOX=8|3IDuS}S0q<5qkLXQ+Z)3o)q{EeIi*#UKr!Wx7~@^P#b5jaM>vrk}yHwFOq@P6A~=UX$V5O<^O9RCtW>DVN0eBlF8UOka2u_nDY|S5qKJs^#~H{#`I*=1`l)8_V2dL0?tWA@(QFoMEd17ZP3BE`(Zbs4m+u{@OK;j+FMwBjCr~SQnqM;80+ZD)y41wf%x{p*~~ojJ*J;6x39HMU3kc3WA925VtuCZActDSGgy9gz24-6}egA@*!r1B28B6^sHSLH+ZF_7Lk%<TP)Zfz&j+j>V?9g=Z7B7>_~kqjp4pwVaG>LPyzKqxnDb0J`(__C4AUAh!oz5<Nj$4LX6A+M6H60|AJs_4ZW_KK-dEbdBB{fF7f8^fMQ_4p=5}8q2)Meeyz+wf|<Nv{LGRrPrw$soq69SJlLk?i^6dsr!hchK%ZLwr{viGsNK^fEBF3+Uc_HKx|?j`(kBu&$PUxr?_}1Qczq~}`R`g87kO57Cw_~i$cum-uOuV`_b~AynFsiq&kw0=dKo5%=v{KiSSX6#$*QURfN+U*|DcJ|D{GfJ^Y~rTb5KmHujd0Z5g52x?#}~~m&8J}%L%Z=q5_J5=O~8sd`KrDMC)_EO9npJ0LQ?ryfyk-bcoa@si$rVmyn2Qf<pa=9ABJ4n}um+%);!SV7^dNS_QDxVxxG%*|0!IVhdw^Fb4pO-;Lt|??$8t?cq?>0CRDjhp3E-@JV~0$-tO;v|;N3;X85rBQCR>_Mkv?Vd(jzPFmJmB`H6hB)*5q|4B*mi{KxV)jfjXU$d_OSHVw?Lq$?*<KU{-C&51~QlXCRp`kY9T|L6*A_A1?;Ih`*&X<&6bk&<~bA$9w<5*cJm_P{@maX|mqk0}GjwfxMLF;yzTIY^Z{dvKKq>}o)*?)~@6^Kmey5wdfb#03zPnU?%=91kslMdQf&oK`4#lw8-f%Fp=q7u1)u&3fE&c3nH;kkQm=5L>F17j;xjP+KYiLuc$gQD_8ln6u8Y2EKeM2prJS6!Sw`i8d4#XZ6PY3?6gfd=FmA`Ek_3xkXZjux$iufS%(K<wu_VE%ns2>S+o1kwdxzCORjDNx`7jm^M=-r!9KYkutAt)L+*pL@t=8Uw6egn%ipR?*a){W}|xOTPT7Q>h(wo&PT3ZFqMYs2z(^0%tp{8P(XLJ80zK7?A6zAOf}cdRf5=ega^Uo|r2A1Kwh1%7`?O0?}k9LntT?glYl8zT_@T=IEN-=%(f@<(klHIHf@DIT;HLwuSvGytL=%m5@Rkn>{~-CCnMl17JaVJ#!`fNIchtWCjlb_*y*hSpV}Zss>=nT6>pPAW@a<L8Rm@a})u-ZnC3?d>R69SnqNhmo}E4Pc_lG7PBaL0oZ9}NmxOeEV3ylXFnRN&1;Fti`-hBxbdWlz|Cm;?9L{oSZ;TGc~5g{raA2=;MNvC-{{t&m)ertCV~ckG^}O0_REEI0}w%$H66_*PRX?7TXQrG2p~T+MQW;yjvr5ixsR8)(y@1$Zy-(b=9kauNg#Hfp8GyFia5Jf&`=f2Z!-bQOOPvnr8fp<1bBF5WWIw!ilyWfnytM6*lCCiRN^Jmz4n$}im1~!a6-UVD@r(U?+?+;oeTM7RQ27c;YsI-dyQ+4M{(8H>2LE(%Gh15t41s+|Em#B64i&udk@}p<K{FwqrZiKjV^37SFTa!G7!jqxB(0&{On^(flN!J{LK(h<RS51hQ^R(KI4^xlzUlxqWUY4%|&Z*Nhfe2$j0GK(pSfu^Fj8>42wQ4qCgs;^dao1=*15*!;1;=yjySMPR-r{_LwSy4Xu-znOCEy7}FUm=?|DE)d;5(78Wp|^G#J8an!Mt<&4<_kjT?8e<pe&>h0j9H5zRb^vWw(#*lEGhxB3~k4W%kzeD;70;vxd--Ejjt$XxASLQ{B#3WLASBBGQ=e^ri3%f5;jt>2TY_x+o34;cdPL0tl2XU<|mO>I&3={tGL`QEH#n(UMK5dI}6+{(DKjY;;!hUYcll>o+7XXbG`jI^{0gO4!iFsWSAe0uMfSAX;Y>9O2QO{Z8#A^{BLY2CNCr%{s^u8ekg%lw?-8+$X3nCEEGrqC1dexJE)<WWq8bF&SU;Ux8DGoy^8&ojBPOEmfy(;nQam!a8FosqB6`U^=Hwh~)h8Ni7COE}lQ$r63$f<0dx&ox_WduI0(HWZTB}JcDaTL&uP2{RLTB|gKun8)Qzzg%@v8QLoEDS?+J-W4F%Nc_F)8?JDzf#n`Rd|pYgxIsnIyxA@YBC!ry#*%sUNvMS%FZ8SX8|#StdgbVt1v;nf5k6v#hByW*QLziV`^%}C5<&mxo5}mv$|-?TL#$Xg-m#cV;og%#I5pvVsaFPV#Y+%qq2Nfo!3yH4}0||T6OOnMRiB(qo}<ISy9(2)xF7>hIxhPEjOK_SDKB^5p@*iN?%mb<{GH3?$k7}5wCIGQ#EiV9+!~-E(nW<SiilWov>|I^+qZ}r{&aQkZEwuhAl+F050SwCObIFb(!Ff<i=xw4oW!k-;!6N>{+CfIFQSWEo*EU&eD2Z=hV9rg!tqB>{`ZFf7W>IX8l*QD@wm1GDAanl~t<`_mCVbx<-Z_T=85v;t(e{dOv2Oelbt34T|wF^tcVEPO=awlP$|yl4xp%ki^6SlQG;}CWHu>W$82F2CO3vu-9U+Sn&Wd>9^+>=rcnhN-LU%*i6<oiBn^Un0pyhKN^<2Z?2jf1ZY<D0XsiVKMFv_f%>lDYwP46d^K0GbL(|(geF$(AUZpb%|TwF5OY_?ahv4rfpO5j+TjG~3^ns;;}Zr7Y_WxQA`*uiI7OjB!<gy65Mju_Vw7JBc<EWZW%B=WEPB=!zdx#6#JZ(MRQMpfsz`BrYtDEhLQ+82e|u)?UzD;8ner;dfcj|Kt-^5*C-$d2*FwilB%oSc^Uu21ZZ}|EtFdK)lmNXoj3kklqwwDHl@fL3-KKLSg>cmezcZgT^(Ffdr>DvUiPLR&{K;B3<|J>?R|9grhGSK9*a{k#{a+XM1XV0p|7=KTk4t_K{c3EFu`WKYM-pk1-S!A3Knrjikl@zX19)5@Yt}93uZEh4Nh*loZpgR78Kbl&If)Az0Wq|2<VLpgA}LEpk`T@F50zhiMjUk}v7bHe;_xZD+H}9i`adPZEPMU&%%w8mzDF7i7VhwHHw=h>$daruyn?SG&*v{Z^5%QBC9m?LUJdG5#=xY4gtmM}+AT}d%l+BogyUWC-8)>Y3lwu^ZvyT6_8IX@`UQ!jHBrFwAbrU_Ip#JE4p!9>WnJ6`ZQxjZLQ|i~e05yde;I4F@V4r-3F`6H?aBK%>_qrJ91Sk{lD*Ow){X-;T0T<{jQbVCtFD2`-poSB*(lFIIGu|$<2f%1gm>DGg^6=CxMc;YgFs942}ycY**$GHDdznZ9#-C%8wo0?jl?i42~?E`%O6}X>VAv?A&PQg+)Bb_BU2&KWC%_9eWmtKlb}7T;V9)-$S6_$Y3}%O9f_KEQ{Zj`m#nLSH+pI?rmWh8(60UH(iU8-6B%SuCb9Kaoo$9XPqQ=n3L4b{C4mLQ$EvHC;uF=%M<GujzQhQcK+2V<N!Qg<`m&>>{+t<EI^f><07d51@gIm;tvjhJYEU_i^ebwFH0}$7nCQYOKeLo{<5CqvxDy;voItBiGU{i<GU}wZF4~C?LPvG~T}|^Kj(e3kp}Oq6XNWfToY}RHg2LsxM52t0;ch>9KkCjd#2{m7-&JYrl|U$?7H$n@>@z8Qv%dt>O_|(xvoMY^{F+5s7vCETpzZHoj&J0%Z3I$H`HHYLXZX*9b#T9p7h?5rrOb`3tFNiSpVTvGR0m{2jNYX#erwlA*@v_lsq~TU#n@&_MWOA#h8}LP@dcmw)>PSXBZ#esQ`=Up4B=tmQspHTR-YFEuFt+DDVwSApD56t_Wr4LJ)IZ@%xmD#X}KD9y3=9|RD#-W;B5dVjjT&lXPe_*Hlm;9DtL>5uKRbKr1I0z#T0s^*>O^+{6cdQUC<+vPGgLRse_EyqtmqA36cmE#w%Ey)6{UhfMZUsGtxg$VF47~Q(vMJ04b(`V{1{$STAQpnsu7pU;4dutu+}z+wfW!`BQBY*c@9qBNveHgRnl=x@1g!z?+n~4gw-YvDHsvX9V3CTsUBhj%PMG$#Ev3*ts_L@ifj<OCcNVJfnMzhw`+_x?+?olOY)A!e%lTlt1>$L+Vgp*qkhB?9@?Tz*rZ)CX0B@bL_wBlxJB$c)E>qZ}(!wD=&^RkQ9zIRySdQ6qLIqD9HHTz$D-Z7g~9WkLX~cDLs)x5j$5nlcLTsQDb%HIuBI8`%X6{7MlBm%_}-ak$B4Z!H)M-XY}D^ntwV)A2J^(JJIFdli51sJP|xx8B4|GV&3C_J*_i|pwS>Bpyy6*EDDt?45It>GU-t3sU%CW@ZevRFsbmXnS$4{hb_qYy6-ee36z}Bp5^HL1RVKpWJMYT%uUR&Jnsmjk#XJorRG4lTbRK+?IqEBNcA8hwi_eMT`11zXB{c*dq$aD&hc*d@Jnp^5Ym$#cnQ^^aUz+N*lh2Ni#0BS8_9nsMtF6wl%wHwp?S;@|0dYqOWo3&Yw+;IM#iuTv$@1>Bkrjc?m7+F0p&iG{@&=GQ`6>CYL#pytseIz$fcF<T+kenHc#j#&a|~eXT}v0Q5GSmMeZr?kTvCmdYFjG*HKKMfe<Or^6aAe%EZW#@?i^gbjD^+1{kA@4yF?n>B&l)@Nv4vkCnen9|=1Q;}+>q3~n#56HwsuW7X?9vL+uXG$V7VGTCKO{yPYQtEZ8OtcU0zjLs(D6Lf9isRq9C_uH8U@KniQWN8dzWr-<Y@|vmab&`jtXs2^o?^};D8T|t)m*G4xSEHxgC9)Ac^)i-yktee8mQjMc=#Od062~O~Fn&WX!6{AAKA%upl?P}_)aSE|`<vid@l}74K^aLLzch>Vy_|v`Nu!<bCrJ3y7w!bb->>Y)BzB;Iwk&+Egs>aSeEDP6zR?qXGkhP8UMTsZ+KWO^>QgAf$k1!=T*N2r`an>@+dKTHkTVaG;bp!WF=t8O4`ga93x)ptN*9Cf$R2IscJ%xxqB8)6EXJDDo48(^X<W8CELj{);*eRH6{5}nqKTq2>2rrutyffQ-=m#-ncAKY-KJKkCjntg6p|IvzHWsEoA!|b>sGo^(u1*rkxb!l$(7|ld`lqrhysDcKres~ie!zZj`~h5^ZS7w*3@XqX7fk1f|^EyXa^zoYUxvl7$+O8SlSi2-MPu_F&>?pEdK~ihgJ1wH1{fZ(*8nq^@6^bpma1_pO^st8Sf-SNEh9N!$?f!8mJwjU(|(sZICmRR4P#gwT|3N@Te74hHnYRKo5TTxk)Z7oZ1+I4}!Z}snzm>r2Ib$VzsdayxHdH(!p{OshX(Qf*t2?3R5)T*0R(!UkTo1Ux~X9PZRKIEuhQ2=nhnxmfIK>!!t2!g0vH#VPCJr!i;pxmpI&P!5(!b9nc*|GJ$e0zsjc8^x9S;g0u4dUKG>A60C1!j!1Fl>$VJC|4^u9DUQi3H<I@u;!ZJK1PK{#lI3jIxf@|z_vh2mEJz|kUsqk1wU~Y_siFmurVe`*nE#{QYYr>PW3`!|NreLRSqm*O$!EXzKh4UgYtA1Smcxb(h9IEZAA3(l1ZoE*F{MJZ(pe1-R?0@3qhN=@aIva}V<8A~ooet&=h=KN;)5s3>3f-|IcVLN2QyFsdcAq2NuV>M49VnNPKTjTKoHKxMC#ai6*Y4UwvWDIB<J=FwuEmRF5`ne-Xewdr~o&)27|?PjLzA|DYtLN>(EdaEu>~Q>|6PS2DjPEi-_&fJq|EzeUW};Dg>49tWMKtbBoOJI&x1*E@Z3Z?kb}DOBIBu^lX_U$c+J&$G94R8qiD?sBl`31isz3mPWM-*2m)jVKH#|lj^Kr)H4=T0+HdWU_@F>h++|=IMD#0Y6)1fT=3y9EU$af34r#ENly>o%Z%_tm=UBf(ZL%zj1$G)$-=7&&b%KRo@pr@nQ+B&aU9e)AqBZk5sZnBovOY7Vr7eQ13CMGxSPmOmBzs6)F7zqn5cVwKJ_1bsA|3yq8xQ0O4XUqWF<I7(Wc#gx_`AdaQOm=cnLNck-4-55a8om%Bh_W3U5+wE3z}GM*&lv`pSs9p>gB#Sfx(upDv#Fw8Hk(+c<o+qM(@F!cIEMuC*}gX;}Ql7p5zFDUCB_*`r3*cCdO?Ckj0Ej;PG-hz15c6D0JUw>(60E$b7zy^N%e&@T$<sRdlCgvJV<o|>UfMyiMT*%9|AR_K{y-ght34v2CC*roG`Oz5%1W_rGsK_RXGX?EqT3hy#b)>-aX0ZllNp}_DQJ-u>jV+EtAZq*{ivSA8ru|PdXeYl*$)(^Wega0Dl!Oc(%Qy`U0ZTH>$oZzt}4zg{n(QovJ<|RO5n@)Kl4`Lk*_n-yVr_Zh^#`b|qK4?0!ldxX=zVyqpB&)X!_zMGX6Pi=p)*kBetI=AO1lz6wSwcLHki(F6&_fB9>#6*Qgd)flKU6!YjTv92CYNH});~o=iiCjZJA<IjH=vOrfymd#sX&|?PD!O<Y<T6z)wnFkqc9YkA%W;&N3z3#^o;oD2nyv?xXYLin#`?L|H)WCp%3K>>q!t@J`bFJBYgEgZq(K!7}JhJ8B?T+t=`1R3aJ<Xn8w$adb98ut|r};G||n+l{nS*k_BJ14v&ERBxGXT#|i)Z^3bF`#xcZ@eu67mG7_rvse=WG@YLtvnt#!#ZvGk4Y+YkmH>r}#f)}MCCNrE7O*wc1Sn!|>IoT-k;SzGJHT*5K7L4;B5dqJaQOqKI7|bVXnf%mU-2CZ5mx&H?JM)_RpWRypR@$CcXB0xqfyppz%)rVMWet9YKOtbGQGEo19`o(uD`>Lb*mPFH%{qk07ke?_8~ZydQ=O3h_d!|OdIyY{4ydJWH4KJPdVQWZZ@AZ~%51<ccpft@7C5lSzi}*m=n^x^nehIA?C=2irEb_)$KXKH<hYWW#YN_uz{EaYHja^T|1%zfDV?>d+Go}Hr3SB|3A%$Yb04_kvH>}?;jp^ABR4FWz#>wN5-dDaL9YJ6V#s&DyhuU_URL;Kkrp`5X#lFETkS~y$U@^sCqF6ykDqkpn$akD6N1V2>I&g9BAeyL!c4$8{q?AWt183nGpx|Ff*Mr5i(823e?=uJ0v{EW8R0Q|t|M|41k6mfBn__s?3Py`<Zgsf5A~AJk@xF%^K9vNWj&z@9_yY<jgjDmiMbK~CFCRu@ia;SQ^{I7$MK8!lOTJxKMNxtq_TYdlbSS~c!w3@WrUXGWxQREbdJwIoIpy1ce}z)$y@R30O7gf5~Cq7Lql#lw*W&Q>LqqYZ4kl^3|5+Q3!-0il@<N=$=^T}TiEdI0^XbiJqg;1U*|%DYdyc})_UZP+2}mFp1&y#mj+rW7jft-C=8hCbd?3iwP^cu*^UDvT|L3pHsgGPn&Y_$9r>5TY9_KdVg-;$nsfk2(sa%$9aD`XXUVIh4;0@ycb)wd?O7##LDZ)?D3#DDfnQWiP_@&B#c85UvT?7~`1fgWO-o#Ls{DmR*3)^+PQ~|wdv^(xH@kr*YMa5c=KSdy7+sL`S5rBsP0Q+A(#qr!HcXnlFekskAQtio@H$J-iU*;q_KXErRm}*B{wt1JgiCqS&>2OJTKM4O#z7Yyevp-fu-D00Br+p(yjDh{=)0W7(4+hov0D~Dl97wtT4mep;#2H=N)o!(`FGIk;}v#PD&Hg9Fq?rr|11%nNEIQ+Ar6=WEg>4V%-A*u=e3szIs9R=u*ld-gxJpq9}WskQL-FGpqQ-`tI*#qNECcwg9@y3prrDv<9ae)#47JhK;E6gwIPTb8=iR*C@#u>PAi*e3_v6jLb6E?tCG&(ER~I`2!y0#f7%d7a(i0ri)D~6L$okhaw9OY?%4cw-Z*Pe5_;Tl&eFa?{pSl~aFJ~>B$KJl5OdBDzHWxJ{sL!+(CZ*$;7dFKSaBpCH$z<L0#12=XRu8r$O$**&Jf+<naVtUKqC7Ya+eDt>raGKtWPkRkZ`24L8*O<liZdh$A2hN5e4(l2QfP~m?Rs)b0W|>O8ohV?KTb89J?fY7dX*qM^X)`H@pnFE;I*{b8Q*)tIr_>f^zM|8UjkMVnRz+2abCoFS;8=0vp0hM?-skzuGk<M*g8N9diw7%L~yzNW~)85T0swYK6o|(b6WN`jOHW(FC$WvJSBqG%qop4(kw2p6v$-SC;Oz{(p<c0X&+ShfU;fnp`^qwvHL1rhN<P9JQElA%yj-Gej}&MM30;WA&51*0ajd5DxJHA11lhd5_cU;-;x}Y4{%vm6m~I7#++#w5~Zv6&W2{Tpo#453iGn+Cpe-xCZtbkNS(u^!QtW4T5DyM+#u;d!{Y<Ihm6zw0IL1N-(uOP|3&QO}~bGry+r9@+(?ZXg$@EmFTMBc$l<k>3O(8LKwsf(va#7wyK-FPRh3RZhHiSK+}1<2Trw&XOZiY1P(T;8?~pf7|i>Qn-HaP$gTd@ZOu^K@D&zEIc6y1{oyAeQszoSscehba?F>!bU>;kz0#_dfnq}+>_&sFTKgTYAbRrzyG+Np&Jxfh`ng68eDk$+i3*?tWYyve>mg*Nqn>yz8H3h`c9&Obi1$0!$4*V;5XB#-cwWtsng;aj;O^UC`*L~<o*C>p&;`*<BLg=tdZffEtImVf(@eF59}(BjnCIE0;Zb0kU2>WZ3pQpJ_7_QY%tXQ%qC&+%)qGSL>QkUR==i@PwsW?=wuo4J-K{OzVFs@ZcLt?dBoexN)>9`F$RJw(#2JGzPB&(&j>;S24POgBS10;mm#|I&v_YrxfZ9XyR|VsR7MGnN^{f;Y?3i9jPCnpL0-l~jsGwg7zmBA^i*$eA?$f#uL_-wao2Ixtg9_=(gJaFs<4@HRXV7S%j~4$hkNq5J5Qll+^*;T7pl#V1(t^kFNpocP5Y)|-#PeY?iQGg+y90<h{Gy}&mZn7~8ynJ<cg)a!-0gJC>0{suGH5%33T^g$Ll3iF_}4=$J|BT*)e}6nK^%LBMEY#N1@#GItZoe9d+Ne{rVFoZw$zPdD|QRp#T$A!4GXeITCQ6y!+GegN$@Y_(p{%W^m<;PV)X=tVFu2P)?BQ*(uoGcFRLm}1sOv~V}J{$B^lY0aK6uD+_v9B#92|aKBch`6<<zRKBnjaCC2=VFqf?4>Xp_!h~@St1@bx83h&HVS4_`A{?G*-Ve#a)GC@W7FbObLhMl1YEM$zE2<FC!2+IW|+5!Jarks(BM?SD@s3fJ$95_b@UhAG(($#3-AOjs{f^L-uLJq`2(!@8m_zVdmaJe4*aImmxAWzb7>kD@m5tIw|HHN^ZLy@u&ddl!|2Nn9u7Vx1EB7A0eD_n$9IH@T<F^mep-d+{paa-f?YOs=!Xm?EGGcOrXJ<M-e?yhmvpEzTfUlet}NeK+**Wl*AgO4@Ve3K=ir@ha*{%%&;z&1WKe4B`^d>K~2F&He8K4HY1_Ac1!SpU+MhxIt<phf@qe}VR*I47b6t)QkQ!pK8(m9~e@X@ye*JM)A{xZ8N64QxDU)Zr*asd|E-_XJ6}aKc#4Q;%jk4@RmS6l9USJ_W?qOx?I6@i&6+^Xo<@uouvM%`pXF*A2s1(v}>N=`6F~c;Ssj)cvyi>I6gvf2OB5w57OC*fDZzeQG(v%ryu{^8$iBric)0PJviurWAnhXlvM(zm8s^f*`I__&@Uj+Tu1<6W((%E@C>^o!`zwFbyh-7SXVJ4_`xKX#1y};=hIEQ<9SloR%g6Oej<vKG@RgP6<iV3XQ{;g6{ym=Za~IB#_*%%)Y@lWLCg!N5e>z_|W3?9R}+j<<-wgl6jkHO>{aS_0WtPwc?!^zBa;Vy25alIbQQaG!*%krx%39USrlqrZlea^>QGtawel>g0dyTY1?jct!nD6Wa42X{-<V%0q)D~`9BkBP}oUASTyH-8!*xsjF!aKoj!&XW66WM*E6nA2{WMotg8ylbBtP9H1DxqIa;N#K#xcsDTBLyrldjAVkHQ6MI>d89ud25DbyC-ud}!xkO0~nE&IS9to*M4bOY6Xd(W^hgygObcye7M(W|r1L%>HtB_7#GkK)hAiJX+nN=9xfgYf&NSjB*cHxNiLSoA^(D(4qv?9Mg6xu~fDHDMHYN=>_<ClyjeLW-bJ1qI+Ed+Vf{e{oDF0(KPeYQPkm(Eo2{IMl)FVQ8oqovT4*M#t>M15t93Kk(I_V#Y1Yzk_A)@lkUug$8&o6bYi-nzwM5TYd$UP}sGw`W0^ZjIjsW6X9f!+g%w#71Q{z+?vLG%SJoO{qNcJj#D;YImMwJ3W4v3N|+cfno#1j3?0THLa+A;li@Zem1r;F#CyRN?czfQGFU*J2_KClWEJy|?=}%CvO6A5c6Uw~gk<bC4!gfGqf>5<j)0JdNbtXs3HOlp9%yZuhdhC9vBtDz4PD$CBw30Twn%0(kDgu~<6>R~D%1V3aS>YagdW<Uw~`wQWy42KR}<}5_t>+RWdIh)+oUuBv#~c`)Y@tYO7kR-bo>-c;+y;|oCfs`qQ$+Sk8td75C%rO36%twT0JUtKlN=vUYs>u{(@GAY*UR`N%42#4CZk<%(T(Dc9A%tlmxZHby-}(%|gB;^gShp$E=fZQKF*>=_#ugk}M#7oM+h0=M}*-54apAF2ItF5=DklT`$OW-r!K*fA*4I&|kcBD6@>Iz9)VHcbMyuIwh-i6bL>!5&HRjVQ&MNj5PUx@d$s~kI8!8gN`R+_|NDeBxbJ2swk7q#*6(5KZKIAwB*GK0?Ky|tNQwl*ymGs!dNxes|4*GT>(N|CR440<spxEat2cy-(3X9KZ+vij(Rz<U(+YFjF00mIe(l#!~NhnoL_!pQ@;@}u^uZT!{0vA7Wl>uS)#0(Mz%mE?oyOP7CQh=*pC2w!W?^@EOg<)U<&EhSiyrcNOePcl-qQ@m$KEg<M%2P^uj6tj&|v1FL3P9g4b0++sBUITdF39f=uhkD=;`{h8M75@}R07M>ALNm|dmLA;A0A{+*{Kh<TDDYD0iN^q~mLDnb%)n(14{L#QKtOJV4sZ%Up6gNZ@Cj1FQ-i17eN|K-RODJt~RN2xX|@13q9`Ho2K0hmm{l2Xcrw!voPCf-4M2pBHY)di69<q(Y|)MMVeO;;Gd7=TWAqhZHllpa|uYVN}+T(A&<D*aY1t(lna2@MFCw-lZ9l;E7gLX!lJ{x<~XZneVGzO4f1TRp?Ln0*WEpY}UU&Lk1hX7rYi25<|HY^X+Gz5{UDQaoHT!*jWxzkC2U8QCgz;ux5!5|SkuI;;W>&mB(}EGrXC&iz^4%44hInEVLIc(ucEkLWhQ1s+cPg%7OFzX>8DU3E@2RZuUQv-AJXdLj<_dmJ$v+Q|HSNgxHLF|p@ebKxU9Dy>Po-eTl45)R*&ywK5z9~~PsRtRsY-v$a~x|X16YID5j#M!S~v)f$LI^A^v+&=+=(C7BN@W3}vgMlIruU_YZCrfU$g1w?YBw4q=5h{V;D;Nx36p-8vdv9=((Nx<OH4jD|OBOl;^6qgcI|oW<^pv9RJ6>d#Pg~Uzq(kp+=cUM`w71!{!f^ZGbG6&E%<K(s+&HHNQx?Z-agz;Ia1pkH?+uKdqe+V)4y=w9Mx2(JlNFPJ&y<m|pUDVd9Ue-U_pzkHOE(#YSH-&KT7U;KwLyj?1p}$o{a$em8cYUlAcI<{N<|Pw0azG^HCP%6=6On>If0Ny-kn;h&<k|l&>(<SIBR+ijw|7~uyABK68f>sgUs_2L!KLfDUOF2ZA;!3O28Q=TZuDiy>{x=v?+PYOdH#$9+Q*jR2B<y4<tCT9G;!pI7}3?dYbEj<Tn~PT{#+pj=ohOyy7a&rptU-tVFh@u~DY&pI{yAoafCY%HDv8Q)j-Oo)~$ki`@85A&0{0KX?mfggFfU7c9K(a6Nb3`Yng*U_%94P4frMD94_d<A{uFMlS7ne0wGw`ksgck*M>pe>{F7R%hc`cG8zYm}Rzu95$K8-(Y=Ed~frndTw2$u$oX4pQzVrCozAlB0aR6Dr$!qUC18>3!X#hDjkGPk#fjQ!r-`R<#HCG)!_7)S4rEl0;kJTn64BvXj=)W{RVf`(S(xw8&fdzX<W8bhZ1cqo)ia3s6Z~?EuNR|XewQI&fE+W{si+XMV*!Z7JH4FL^VioAxR7uvE`GJbEd)2(XLwrF57M!sm8cVsPD~$qyIc~fQd$q1mdr*_x@LPPn$G^Qj?6~MCXcLs0UFJ<<5DvqSz^B>P2NtR37a18WC1pNxHB^M|n4HUD|+&44#G4ZCj??6Qm68jZUx5>S#9DB;i6+wLJ|^#lSGa_^72z%feym&J$$t@~`PFD|OInFI=b{(wd}`I-b=S9ypDnfY#P``w~R}w0uCbHGi%S{Oi7_AK;~IF6ypuo*n3^QUV!spcK>@E!#l{z@EbgaiCa_;ZU~?#Wobv3ts}w##FgLZsoHuz@XW<xon(VDu4$7HY+mdvXdUJG3?cmqfen4tAWlNFJ7Pg7yCr1Qg1rcO~)*44)=((ku;)p6MWsW!u^rFK%P)wpK`L3&rP+!_9fL8utLkO4EeSfP=-$Aa=}N!eDzb*+akq_;noJ)U|%8wi72xwa7U6;+&`k2Vn9*El08{z7~E(y@%f0$Bm(%1Ovg`*hG*Z26pxW_x{GM|<vo<>9N&bw&qR3!O33?^KyoznW}rczAow8hfW#Mk$O6sTy5Cc8cVlvlTsP3&7eQ?KbeGuKjU<waENT=h;yQ(#<(g+mIMzFaSo!?0P1V`1>6!;Ge9LN$cx-8Tlc@bk0d+qMdbgxm$shozN74!`B#Q@t%O+mW8Z9zf1A>dSz=_jRC?~kfq&EUT7B=mSd<y)o=e>YEsQ@kp=3F7HW`~4eCJ<?;TIhTH5{sdqlg5m&@n_cRN@44vITSz}S3gxWe9S`+3v)k8J~X!f-ttweY4hwo>I%I!n?tcK68s0p!y@JPacH*0D{L>{ZxezCGFkns@zf@auB5PEB{j(aa3ZQY-5KzJm@^uNq01+bapY-X_-#Eli7&TUUr4sr=n*PeQO)Z%ON8Z~X<8GVk%(44o_q+|5=;$q`k-u|E6rg@&V;>;=HF#r8fi>aR}79hNbKg8!rw!MgW%%qM-Tr<E|ouHLBU-GUH7LLj|DGDc}JwEQ+fc_JuipjqY7<kz(IjglG{P!l_CP0;HB6kc*WjZA{fc<%9V^jnB<_sp;<bO-0}(Bh=&s>CG3XTn>M9|y0)y!_>reIHy{UW*3cXk4ae}*Ci?!LyI|Jza=X+#><CR8r@+>VubbW7jCHI7CCgPSAB3g1eql4?=^HSK&SM_^x->L0BvcjyHE6Av(ihXZVZ|gFl9Laoc@JKm<s-lU$2fU0e&od{Q&34x$q8;hH{i(4aN@qRw9YLtzCoGw0S;z_PymQd2N_C=e5inCl_YkQ0P%sJ2Rdrf!k&f%amlD(?YQW%OGucHjAL}!BwV{!RN#~ZB2o}?N?HyJqVM%|?tyx<45Og>)b^r`#)|F5^5z<ISM7J_P#rBvuGek5(xM*-@PX;!@1~(O&jx-s8f6fAsW%nqQK}H?x7DGUo^0<FaWf(+(u~Cu1CDM4>3VB=LJQ0NJG8-uXhN;Tf%BD~qtlbs4_7xRo?5kYi!wZ*g0IJ}0UZ?&Dm-M}rSF}P&sQ%_PKX|2sY!&p{e8kVu_08r<_l<%J7ly9%yv~blXX9olpaS0;U%%(JESSB?|q@lo!7F&=T;#W&<5fH9;3%smy@u)2@aCPd-s8gk<m8%;fl6Y!TCHm^43=qyaH-Gn4>m*;X1H(ta6grpymnwQHJh-67eZLT;3b^{rT1ndFzaYOCPf_>9^Ay^%ZQVi)V<XCA%2ri<iQ{>Smp`!JSYGLT0*KlvTK4n2^#7Ubv9Wyve{@dKwK%$FVZW#JbHw`r8A#V~$)}Kpo=-2J9|&gK&Qq%!WEV6}M0L*n`v7y!=z_ZP4jH5%ouT*3E_~I7>AKoWf=dJd_G#u}x>!B{#nV9<0ye!e^Xi_7L%{Snn`N9y8^lrToX(rK21Hkeqr(6@5Yzw(mqs%80Z$puB^JO2HlT`=Nd-%jW8<i!2uvYI*S-DXF3eTb{g9j!?}W<VeLeq=nx8MSA7|mTz!b50SD)c2W(Vpn1l+Bqf{oa1&)t<lwBd$n#;9|KwXRL3~Br>L2l~U;hN9S2J@!PU1R}5C|BNQ3g&v{IJhuggzjTM$mEH6~eMV#jJcH+KX{>0JL_T$D1;2h*cEeb&Xb8I-8RU1;=cBEgBH6M0oZCvC7&QCw6~waB-M);n8Tu9#$$q>KGzpxD@GO@v%UbdxVGMXsbc&3{O0cjZNqNFqHeMED|1%&=p1B0Unv4Kp9VaGFrv>vgWzZFV@U`M$zu}k!qd9_(f<H+mqz)g6k8m8aI0I_8LHFx~mpAA6hcH`i`ji%;VuqN$M%Cm;nIJe2sRQZ$MwghMt+10Fzn_vOMlC4O|Jj5-tU(7+67u7LHd|e2D4_pAZvWO`Y^gExN~;kEr#C5K*~;=<^*Do*Gfa0K$6a3UpDp0#kLcV{9?ye$T8{Ml<FcD3i(!8@FhJy`EK!(iS0KIJpYx(L$4H7a83a<icBd{3jsy^eZn~)V^1;t|bI(;NAu*+WXQYOb<&a^eXreLqa9+^qRJGQdOe4nVTB8&|QTNwbW4dWWcJGPe0$*Vh}`!4b5lzZwzy>3AvE6iH__qFl6o~;-WF(0E?(=XPYS3*O>H!`Ub5DIMnCm+r?xKZDDoFEX!t<3QlIonF;_tnV7>`U5KgBC|$26m8^k#nm+Yc@uQa_eHfX)Qbvk*Kp{$Kt3%1!B6s#C51HrSx}XIS*9lN1Q|*_dJ*CayY_mt_2cIOnqsM8z5YD>e07yk_Y+$tj6>mwWb^t_+(3e~c6MieIaxErUSasYk!01F-Y7w2DfnqXvGxmc4&WvZnfrx8d;miyM6C#B&v^m<v>s<C;3n~JG+xQR*Vt@zu&#Ji3{vOxfSRlvKNIez@I=K<hCyX_4J+x0qE|^E|E`CZn^+*4Cap`6l??~oP<PfrA*YX}ZZ5(MW&F1X-^R=~b4`EPm=k?Mda$>#T94PVxVD4WJS3k!NMdmbnE8`w|<N};5%q4VU+DD^U)DMw`Rk23@t@=p7+QAkEWnlGZq1U3Ei`l7ni=gnBW8f@EjKZ6J7@3eMF)Ag33z@4>7XBBOMDbx8{LfsyI9aK;pG5<Aa>gS4)8P0Vq8B&u%Tn%OHwh4v(CErkA}*!9eZjT(=?ZOVP42s(fFJnPt<VS~cD82xQ|}gV?41o(J>!!|2cVygk3MK?owA$}`ve$=F6LtZ&emmdtIf`cFt8m#rt=Os!?1e6dK!MnZP7I@wueMX@f79iMLpEoWhpm&0Le7Wfh9!W)ckQHlb2KZn7IP{#(>AKMQCB!ZND=rbgLdXVhv{2hU|aEsxC=t4zO+}19IJH*aTd2y-#rlemq>c<POH<m@wn!d1O-2y<Uh+&)PX#%QMo1j~tst5`<U*;CLUFI?OJLa(B~xDX{Kebc2>R087#c#c9kk2vrY+)KCD)L}w4jk`VvMF)GoiOG-g&*~YG@9{4uqYt)t{;o1{rwe7U|ZPNyE5NvfCEAcB{EIc+cE3*ZxpTT3{18W6*;h1Zm74`S|aRJHh6A$|k850=NNT#y=&T&4xUW}nBUn+o#Q<nAM!5zjOB$6;PlxRJtP0<8{Ol@GhuCjapMA{IdIpkFUlV1s)TWmC9;~9TYbJanOX^Bn9)aJ#gK}nGhYRbKsMrz5Hoc-RQ3|vZ6nLPT9tQAP+={6BBu_$TWFnwuS9cxY!`i*sSzATzz=)o64kEVjCTYcerir?@joSgoDfW*yW$jo67E^l#)jIYD`l(Xvc_nJ16HxNvDgK!bx!G{Rd5^fqt0})2?#ca#;b!3-8+?pbwkO}>La&1b@pfpbiJTK|yn$2-I2J^e62~ACk^UY5x>dJ(CTFeH*igtMEMhCs;YT-kgtib=8o#OiNJVmZ6ktHZS1UjdHOLZq+Uie0$tBev6=KPbyL5B3cW7-Q_wa{R}OXuXu0+J8nQwTReQOi}jFxn^6`1L)7X26-h@5VwDL_nTT<E`5W*SwQ9Oq?$B8F)sZAUJCg7FJXAtE7%0(Q*prM1UVFT4-WMp>WJjnFMswAY~$qRF1;5fcobgQh-i7bfU!93nyPQR{?QT5)d+xhpgk^h)3pOrCm1F_^Y|g215*vwduB158jyW6t!Fxzpl5el~&PbX&<=K&=Fw6LvNL#dG=2m(>TMwnW$VyeWw<%j@H>lfV0vNZW#6Z?z&mr-OFwzM6UxSi>eI=NNaA*h)n(Jxbl;o1hI3`!wFrRkx)a)qS1%d%E_x><TWoQj2swxFJ%B|&zKh4ioTi2q$3BxCC3Nx+_yD5>^}irgbHJCKpGVs`u6{18|+S1LE+P_!4~ufAQCVeGIzC;#Q$*=gyF76w&VH_A2(3Mu_(UMrJ2~c#f0M;U*v3>c4meC9PK(uBRD@Dz=6ccO!>B8CBL@jnjdxk(&Lx9S$@SPfPN@AO@Ap1i1qZ}I;f=LvF1{wcr6T2czw%|JUgNhZBW4MhI6?p4>84GW~fqsi5Pl=@B;V0=RLUiKrm*^im>Jdr8ElO{2G5{L@gPdA1A1=wPYn7=`gKcE0#N1d*~Dau$m*}iX)Ajd}!t&c75G6aMC=zoa|r!Ao80_K$)L>hpOB0_}s6zp_{uF;&qNP%+L}O6k*{DKofWlNEc#Px0e?tSMJZLsNUY58IPW&M{)AaPF`_6QAC)Qmh}UPMMn0yW#=#DHz3aSNrmu0$T)Q9xz=wLIG+Ml2_3;(#?<+b^@>?uOjN={PkJ#4s5Hx-jH%l)&h{<*IyH(#jMKOP)y4e4jtrNoTA-4UZVM{D@2*2z+li`Rw7)o-R)oVtLbgep(VkWxULqPiXy^`;PQFs30H<YS@udt0Us&bjsp!Tq7Yr2sI2Cap_+P&S+Z2a2sRFYp#x3wpp7xEFh1->2^$)f18KUU=lN5DLVv1<vBocYFfik9zBKAhH(rTHU6TS+j@0BV@j0p5w0}A^PEJE;1hNulJl0^eajyt}ly72pSN8FD1N9?W82lRlQA7X4&;FuAZo2g?>XJ7k?62k7CGRc%w*_#Mh-4BMv;lZLpsRFhF)&iC29I<Cn9NnbYa&XnxbG(vr*m$)VH6rMdSCzko*{t;@wIFhq#nvP-wwB72nj@GKMP#z5s<uD3B0CE^mh{2p3j!c%q-$}}Kg`CmaV2;Pr)NV!nlut<G}DaqUvd;83P>ZIMK@5D%{eD%Tu>Icx7jqfaKI>lbAVx>kyI+PqIm(pRtf}=yxCK6QG}7e!G#5jgfd}kV=*}uR<)R+I!eO6&`}GVhG7_m!9?z|*j5=xhQVYIt@DLsrU+JDF56~w)sxlsV}`QlW;E1ieIzVYP|VPi?f(zL$g8jX`e45oBZdXW`c%sI@7;H|()`M?5_R3Tee&YdjuM`*lM~reDY2DTJu*xFN+eFYq7_MO`TX4;Rep0+mOha&Mk<t7*T^I)q(qw1?jCedGI^{Lc1L2=mX%$HjZi01Wdt_#XUNgLQl9g3Nkmp6lZO+Egv>I&?yGaJO!~dc$iI@mDe-k*Mba|jAYWf0@3%*O&AKe%NR*UG#DOWTm56$?gdAB`+`%dGx%lsQ^{J|3cNZg*kHm>qTt3AaDts*|Fv5tlyZb)7r$k~TIw)(i!YBVHE}2Lf*@fz@l1QXPW!W(D(YYy4-S+d??V5!mQzORheflCSqR&kv7Z%vWU&M80E<_@ew#x(a0W2iV$6EZ*wh~9cmNUkp^?;F7VpHl^(G^O%)|%$UT>YX(8kx#ARja{i`c-O8%07dIA~4i_+le_dbg#986PqMssFrhPvWc-^Ku8R-V36M|9K>Qeu=f0ka0hWg(O`l!Q?5D9YTMK%MOzUVRJ)0ZiY`G&n@CqRF|^f~CTL7Y00BgcX>&MKwRq<QSr$_Z;blvELWOqeIibS(iWykz)L2x+sd0__cvu)_VyuF#3d|*1wajA7cFE`F1QIHJo_OO{8y#*R|3QDr{r_6@&8x5%FN{Oq)|gTGdIQt2F*ELgMG@XK^-}@NgN5J|Baq=96iB$V_4!Pn47T{PdbxbO7bmeM29kxv#=DdP2<mQKKzpBC9hvf8TAlq<>6yR%v3GpClppgKgrQiwWje0TP^cy-x`v5?ok})gnmVi1J#1iIU^bhLMpNOk*>p!HpGDsas$5~4*Y^T1Qh2*%=$;jBXz}|C5@4YT=xayDd@%i9KQ@dpSZ|`FQy_so3hU9s@_>uMh>=(~T{X>a<|#1+YerFhq@tpNYR`E{*HXZ?HB87-um}px!5mcsM3V6P7>Un$JWhdx^+eBF5!O`+Tg>lyJRa#X$ykq?9gF%f$}y|DYFDZ0VH~Y08YP{pz;GdV9maO5h~A6Lif(4{FBlaax~V-o_6igl(xswQ-FFObn*_UX65bpiHcv~tAyYBAay!&&6sVu5wI*j9Pqf&oB8pS3X`@lARiNL1@I<wxKJ2<$nyOkIojYFGZcP)cs7xnX6vd6*d%se$yFh6w1W;2IdFypsJ%0v;jMAW-X0<h|w$Y+Zlg(f6-=qc#BimwFX=p57#X!EO|9wrjwW^Ac)^n|=`jmwPX{+1%wy=P##Zj&0ET;CE8qel|#){ZtOJjnKCbfPYgfpWBn%IYRNQ*l#s%iplHm<=#L<9;84ipv~951i8<7W%#(Cxn4mB74?0mT5DrB7`HtJ49e>ocPe5D&qvZx8WCmSXfM;?>&|r7J#e$C-|=2-$!CbA-gi8=Z`y=H_Kl^0H9RYiiQRUHMSRM6C%E(t{<`=+9Z7Yh3W)e`cl(pwn3}cXsf*-?t{0zD`;#S<sB9BrUemilj)AJf0}iF*_!Z(3z$*B@0-k5(<HNhE}1URAEI2fsiu7h0epfww|_-i|9gA@!;*&b%A?usL)ZZZ6ch6q0wlh#z;(8yTjb+bT|};BQ3WwrVZ)7YPd{+MnW{F*|FY3!zDClMw=cu3<D$d(0~KjqXP?I4+b>Afde2gnI!U<kqD0&fjw}l1^{GCI5Q)(`|Nx1PK@#6TJf^_ck{~j@nA|&-+{pi>%BmM3@q(-2t>R@@ij>30%OK4G6EP@<BF|{R<R73P0)Rj&kf&#tJ!5Yj#xo>P<_^6)L*e#XT^%Wgv3`!CLXn6;7&?r*S|t9Mv6jO%h8xYW^g%^@wB@6h$b4V&{T~vRk5+*q>RX_?QF(=SS10HXcH0)#G0*DRohs<X=4Bh4%Spe^=$(IaY#f+fFx`cAtAxI8CJJWhsmy5)eN(#ZOx$32WYUU=MJuv8X~v3UdgXXJhYWzVFPg_bq$UN=UZguhtyc5yBgoM0xY1vFI{VZ4!-NGxD|2RJ-HezXP2HT$S?L!P83r%>Ew!8lH2f*k3#JXyI3H`JPO)vL|vlzn!{!&)bkSAcRHPSPamZ7{By<ajg84UCGsyT%_t8d63iJzRl`~d*rH%7`a|j`H5!d)X-m+0rVAl6?B?j~yX)GnSF<SjeOE^J2cJKO-|sz-ke%Vm)wn3m#2_)jXtx==D$}IvOo-IRtUilbGjAV1pSU99ju7F!Rkq6!T8n#M_hG+e@BQL>=m#Vagx~?IC!&axm;{qnv=(e0bRvytvSup+5O_QQFu@W{cs!;EXg!vNjAeFon75QDj;K|2Sg47a)N0j(J=P0Zs@dR);I1{y4$GP*(n|mX663%H7<+h-a3D<&6}IZDF^dEp>!{UY6gkV}*=%?=GqSM7(k!bVh$%OB3^p-ZHC+c*5fSrpk)}?^v=uNco(_e1R)vYlnV}1FUbGA|w9YW5+F~63`Xw(^*zaAwx7_XWL5>o7eC*t@*Cp)!$gFSw@yh6t)gN!m-PiXT?(6ruzHi~j=g&PVjH+Rwv+eEduKoHRt}p-YyZpD#E!m&^{oj`#yW?}%?yt`;TduA%el+CA8WiGsd@#n3&ij_X`z2eC{1Ga@{8fJ6``wYfB}@Gno8yD<9lBih)wh!QNx7`P`gp*8_a5@aeb1Sj{aG^mKj;#|e+?znUybZAN^R&-uD^}D?=8c13%#Fw{-BJn>QY%Y!;MnLZPt$oEFXOM%N`T`QMSK~?79=`_&zcSpIrU^C}l%;@Syx}3H9}*!)-0q;bWlBH$K=gvW2|6%jEZNt2&*TjrgFC{D00G9lUjUvCz#<o6=CelSBfEFli4SG;kbn96%Trgh^vCvAHhX2JQrry$v7;`A|f?vB5Gz9GnIWMgT+h9gsnI6i9F$%+x>urY#ywbVqt!RBJwIVq(3>V)Ty?iHTaDHXk+@u;O5FUFTUVno;|#OQRy%YU(1%xvj`z8*HPxOqVvXGNd&@a1an0uzu{j*kd^H$1?bSAung&x*Ok>L$96pg$P#`=H0d@Qf3r}ksj}qum_CeAV&7&j4)vkCXp?Nh{{McfW@;j0E*Z1?`Q9RTX~(}E7s4DiFuVK0T7deX#y$;hR-BPU*G7?ED|>=d@=rOJIL1)$Pzi}Sm}4+s=`?BKjM?8?_Y<so>$dkio@d<yQ9Zi<yZ>Q7NRYL>EptX#`)S@&P#Z@aK;ofwv=I7TVA)RxS4bHuaclPt)2SySkrMxS55F~oex86pNuJj3e+Y@;$Q_}{1B<v|IBT|Gdrsj^GKs;vtgFaCZ&m}^fy_yk^lst0OMc)93YYjq~T~V63MbKPSialf=E<~&c$f4I!G2HDu{&`aljb^7!Uyh7@1822Y=8$d^2i4TV+Xnf5y5Ng*eqSGS*B4!P0Oa?8c_oXjMRHgs&D>og$H4ccg$Ia_Amu3s4N>J8*4h=<-sx5VL057Ga9DG0Oy%6}>DF0vJwn1u3!gom?gb;VWB0{yKoou^Jo`6Rc{LdXGqa_q6Y)ykW#+A1z9|x(AF@>IH9h#BwXU`!Db!X-8$S@P=1Rwsp-eE48v`^OIP*nOzOVUmPtYHNm{0jgm+W1eC^_^aqo3^ih|k3C)xc>a1U$GzcrJNp(~BakJ-Y$%3bK<_3lZ;`J%5kUDn(W2&A2@U4CJ&;XqBk3+jL)p{yNqvReYulvCzCD8u4J*`>+l+?RNFsNSqMK6zvX8<@q&bs84)~|AS?sooYzu2+E6|lW<Uc0rf6GSPv>J@}DviZ`=|9-bnbhKA{G7zXF147p{FlZwpF>g)<i78@4TSG2$5?u4cN?Qw4!=*9-cpyV<<<Kd?W^JeDl!#~Brll7r+~u^jG;Jj`M60a(XvW4NV~wHvlY0mB(MT{^MLNm$l$;@GtZBcd)%$a&TZR}TeQvx!!}_^jEU`uxR#Kz2zu)38iMJkEjm)3>`LPYtEn>PVPcGm_^g8D(2-@-fj$HPqNHI$%f`2w=3!b;2OkbT{I4y}4FF%)_VId~vZ^6zvR?*kp4)DeM9bV$5keRRs$_Of0;QdiC83n`e_eB4PB?Wo+0zLyG?7~2zGCMoE*N>=f8v?Rh1s|G=Q~i)I4;HGntqM;CVeDG%P^-;+{GzwTmp|PNi52^#9e+MjlEu;zQ29Wo2-s5(UF^|!K$-kUGAOE~z}*a28%m`X{n6V6^G0>1pKqVcRl5X5VsO_)rIw+6+^OoUDX8*is4g6J#d0;^2FaY?lBD@Rws2@vV)@DAIPiKuyK878mA^Rkkm1UUqPzMy$j^;L!+X>^Z$bn`@F_w>xxzGq!pSYaRgah0z+CDY{^I!e#e#+GT2;^avwl&6CkM7rFa+6V>5cS7{TlyIoZpfX2K{PR5Dst8B$oM9zkr;;mX1EPEvVHx`e5ma+3mmj2)<PL5aFL}#3-SNHXbni`e^vT016#|Rj7)5AI8b4Iznn2H{}0uYRPV&`FsrGfu%-+xyd>(!zu*)$5l9^eYK@UMOEIO)d$#ycv<U>p)80;5Gk^L^{UiyZYdd7wG#1Zk^IdqJ=q1=@7vJzc!Tb#XsVzC#A^tLLEA1GRF4Bv5=c#1V&;luXDDaEu-c;6As#WGEHR$zq9CZJ-J$*JO;`PWK!0Jf`mImj;7boQrOb<7)G<<*F%2wJ7+L$md}GF-L36D^{8~fqljoR2aFUuv8SdFgH5AttHl9+}O3Bo?;zty*;t=;A0A8@N5u8@<D@6h01xBDv$cT*fwWAb$$$r-bC#d1T$pog>kz^eHP3%UWQo_u^Mj@coe&R7pL#~t+jxFUOmQ!;K%X1_;hR|hi**0Dmb!-wKSh2@{S?hN5JQDJ5GNTh7e>z+J^sx(X#=V>iPzP>AvHr-HEfuuF88R1u$;{L;u4Q9WquVr3uAy&Tvj~A2S6FA0>B0v-fa3Q4(IP3dAbNkMezA><oAvu7h9iM$d9*9f?lS>W6P-R6z?Qv6Mt9~3qED7Zz;|6-UYv}ZW<Jl?dqO^*`vw*Fu3F5W<OWY>TSeJDgSH??8%GyqLHHr3iBA(DFL%|4$a-P))=Kw`QW5zg4qiVj-y3J$yc9bG(2$ficWpAtbU8`7Oj&3sO$g8!eUoubAhj~aw#uzz@w+ob>&H|O={h_4tlZ*)w-n@6>>6odkl62WjGv{?`WI!Jh<1TTKt4&hqb2t|CFJ6nN$K>@fawno7!588(+{38#_O6d{`34RYd#0D&B#p?zFA`!*|3_;Q6#O>`rOU`#D}yz2EfBqnVTwY1bcn;j(G>FRI5cnI{sWGL4*4D>Rm_>!|V%#zZ)f-OS>?KyhVm6|EDh?0h;LLM<7QiKZDZi&@Ra4@dhwXCn~n0+tnB*^y0>c3a%Uy>!BY5s28#_cJ6xZhyJMa6){PXUwhm2_9hp{A^i^wDPwRn{vBmK?m7kDM|;3Q6&!FPI`p)35-*aEZMamLj7Rm5<+xa#!Gl-17Hk2D69rdZSd}O_oZ^F!Lsc<S5EH@E^;REaVNX+1q2UL|5fA6?OlVnu=O|Md?iV%Y7bC8`$$21j{!SCq-Jbw4IkZc20!?Kn!P6Zy`EDz#dQq)I*n>1Y4A`u$^s^&F%eeXzc%#bc&!Wa0(0&Ca`ehfuGo*2hlVbI=Rv*U&0X=RsoyW=;;JeOFKC+i;mu36Q5d#J|0akXuVpa|r|4?7y{<PFPB2EC+TgVi)R%pTkjh=Ifo*#Fccns&~05!m^mFd&Bd<~|clppkmk(G8H!bfom79?$Icb_A%LgC#RXz>l?x2P(s`4ZOqJc7-3@b(T^DzwA<6SW7Nph-k}9b0rp+smZYkzMLr;U$rt?svGqN-h$EPDojGV-`>p2ko`pVc%9*Q|i=Xb^6--dv!72j|4}$x604;y(33T$U##%BAo%7#Bf$=A@ILpYqvCE>p?`fPoiqo0!|r7uGE$dD{ADi^Q8rw8EM&n+hhJxC_>#bNF0TYE?a3+uC97AW+7M!JLCV2Iiq)?5)LU=sw8LMEO%M@3OP%E7`mWTynUz2{0@JW3qupkWI}&8vVTS9%ot7&_FIMF7q~%sApj>$KfW&j<s~k=Gpnrg2_z?Cn!7fGx{WVFrZSa{1LmnV^n>?pqU037CZb9^JtHRgE!K+$U<%tB-If<T$V4jvV+0gE_uW+r)$LVN(2WRM%EQi5i$Z+|U(=N~wc<{21*I-ms0c+#*TLv66qyh0AbM_tQv3-vJ!n2}kAno~TntD{_ScYNABIEr)!WQ|jSWsIB0#1NV_kGxAtDaYk`B(k0q_7+Yq3Yx-|Ef0x<!Sp{)VrC>}y}@!i0oKhm{w&;uXV9IMexHSVaN15YQ0CUC)3dSh=UKjiuDGED;!U${Z;KO9}&WZ+FrwD5WEx66n-q^^v$psi_QW=zMG1dr*wGN>pl%>t-+`{^vI5Kf>ZA`zi^^0EZ3?LqJnJGbX2%d={zQm}C)lPG=1?J@SB)JcaS8bTM$W)o55h$d$t87Hv@rpiCO^zX>;RL>$Q4Yf8%q2UYqW8pE^rtQp6gM~_FszFCkP9Ny1KuW`=etwyK;2<m;7<g5P@1x0SL&b9=Q^pVHJ4bkGo=pfj6p-@q;kQAb2*o+>1xbWk_sZ<g_I|q9>C(L5p^k@&8X6cTb?N=GO+x&_BmR}oPO&lw(qIMqfSfu;LUb4o7&H-L~#9!gEY2+p_FX0u!uwG>9EZ0soY6E&EL%|5Ef^<B8ziR@7N}Kgz2a0PML$OX#yZfI(Z3gT`hGOnF3~E|I94&6^m8G(sMzFG3yZ9D*2}#}?Y4s*S1{k&sXV@<dA<U_576ilRkWCluamF<@voY*nfef2?5e1OgV8#X!2|*5bDg6s9wDf`{+`&md`|`FDEltHY&6DIy3e|TQ#hz(_!*dU6T!KGPMasHD-G30kA%gD=q0X@-fR^SjVhL>m(4nN+@Igk`u#e*POqvzO&G22QYZ%o{wNq;a;J*jck9kk!8dQLu^hX<IE4}vW(O+j&1r?S4bO6NW9{#U<hb~%Kt;&(gST`D#NxEq&W-=U_8u{v5yIrA6ZX65w2`38(%BNG~AqyiUEI+Wwp;Sg;?$GyO;1H7ds|VbdI^g?G$-Uxb)cKHRN<$hNIx5CCo!dS4PSv)6=O`J2=ki-ED-)@+ZbCDmGcqLK$zPutDB}ueh=-$jj2Y6C28YVwfR2_~Z`|!I8G`zPERuApC#9;hsezp2rCAw6B#)pARLB}1yXt=!9^(xB4M6i7aaMDpyCLE<b>nwMa(Bw&^T{o``5n-wsmGLj>0cNXr`cS?@6d6d;6oL9aYUT`2Z=ZlFw-q5)5Ey5q>{#CmAK>b75?p)!82gBr>7{Ni8TA}b3=dTL7zEFShuh19S85>W?#?i_R)KsTDNc5zS}3n;O&b({GZi#s&^33l-BvQH%2|7NEN7WIA;9V>!$lCmm>~K1m&#`y8R8ud~kJZT*HQ_id|Nt5<#JB9ZK+$Li$85yW)IOyVR|?(;V;oh$;m~?!oDtwF{O9Q`L*~t&u#43{jDCYh}fAHpkQ!*Cc!S9-Pbe`gkGeHlrTthTFzO#0alYhf<>hoyPQKPg2bex@^FjiVBCJoqQSj+$bk7R$&8=yvDD`m=x?|>}1f*heC|pt(oKROR4n*MgAu~Nwr~-3O5<3tE7$iju9e**9RvW#o8vRhz|64+<;~QI!qvwaE%%&GM@Rk^%N53L-_=1!;sm5Ev)TVQc4Ss6)dBPxKN*pMgW1WS^^y!(A0Db0>UO|jnDDX)&@c5?SRQwRw!%`@TyXe8aw)@(UWN8bdNNoIZAQwm(FFz=8iS{iePn;7mOAmaz5~RRq{tv?g}~A<^phrY|>}=p)WT;BFj(uS*5*lkghjtTE5|j+lRn%0&$$YM=eQeuz}aRwmR>zUsxkJ(UA?AG~~g1N9SRlCP3(Bqol!co<^()E(2?TQE4<W>fsFWF&(E*felD5KGZP~W0O#jBbJ6EWsO$RMJJ*27XDG9H-yotxDnFLUW=%k|Isw&b*z<7@aWV5nmk|uj=Jz$LTRL1`FI9`LNZY(N11$c)(Qb;jVrn_s{J+~Q~+I2?r<v<jaNsd8rsAGDpk5*UXnRfA!y4Y_`-*Yndq3K4j!gC-k{~_mkV;~0l7-oIsUxP#?vywb9~0~t&zygk>{0uh}}7m5EywIA?;$qkwbxiBp}eE>}(kHA?bCO<0bUF-U2avGsuYOU~w?|1JoRH{&VoPnXjOgG90st@F!pdp%zA2n^1p&ubB;<a*zRqZ6tc-s!{b%WFoA#$sroRJ*;Ia455;dQC&<!GI(A|c_(VoF!jGTCu3S6(PY{s3k9)sneQ5Ijj?0f`x3z`9on#8>BU|!HWAjfor2haZ!1~)ec>NWbRSK1KYS2vrYHHHEuNEZ64Z2RGDgF-ra_Q*z{Ecm7X)9#x5=GYSFT(=a<!`aLAagxi3Q;laZ+WMfYDzC24+{Y@QvA440OOYMsat4K?T(fqmc<{Q~+KDH_<}|yAzot7SKcJ9<%;U+|9Wnc@N7ZN16TfqaXtuk~FTGqQNKo1Too*XT5NgqI3R_u^w;YMs%zc5H*&G$(Ezsi<pUG`uE41j!Z_3c3$^^&$$4AOaNwA6{QIZNu0=&%Fx4<AvZVh5R>`F80H5qynr8UzBGiov~H8Efe!Jmj2A85RZ$6cA+0OAsEY=44NRLe%p?W#Dq2I`ikQ2S$saTC3=eT0o1ED25;S1NKGNoJ*%VNgAOthW42Wa_GHjrPf%lZVex@Zuf(s9=_Me*5<`F$83fD_c{5}xKHPB|T<fj&DQ>mEE^q@O*4DX?6ymK&Mq4J-#sUY9euc?1oP3BB-Wg)kUP=<oYK3GJ22vyAC=x#PVb(GLy$gnO<OQ9`{qBVybehf+(y1|UO04E5@QdHaU0w)WcUMt5B2iz?Zn4iKUm5J2{oR7@jFmD7qiJA_vW0-6VCY_nKh$_%2*RV~>V$+bK+LF{C7n$%_?f$*0;UDUD#kMU!ZnOx<&2~91Z5Q{k?uTf<6zz5q9%(#tZv&563tvUvZs#D9Z{!%@1q;Hp#6xh{!gj~dVODF+c3&s}$P=VAG&#Q;SSnaaMZ%RD9p<QA(?w#OWv9O}JwbH!vUM|WE+?{)Jm8ym8{*g5E({(Mv%V?WEqgc|k+Hp%!x-_S>Z3}uYjIh+%&5HdvqVo&pxF4?ruCu@Hh^w0MN~1UusS|vr-t#`+qtKn=WniGIi?z&jThgu_!A0b6V~xe{`3opXg(7KEJ>GVXT6$O(ycU=c%#t4_*M869rd+j=eo<43Oz8#KvXl*Lu>$KDrn}n!&d!BK~?(I8g(EcQ1tXAdUF<I|2OsJsEojV!QVjv@7GxHdd5}>(c4l_^~9BXYn2D1=|NOaW*xz{b$wxIy&$xrz-BO;w_OPXh3#oru~^s9mLC14i!5`P2%9fgQ26kUHrWwnFJfh+GByUZym6cQ9~4|AO4{k>h=Jr?D~ipNL3z(?xeg*&Ziap-fbFLI1%;S+fouisiRF-*|EUXkh;tk$eRE#a@7Qmgg;cjGYdn*LE}TUy$gKW8;H`q!U;}7|A#xiIoYa+kDU*ES(#|9qYd|Frw*!o1_S!vVkr33l&?<aoBWeHcw0>FEE_%}n<2?<Df~1o^7`P&l=zwd>2VMXJTRr$Epapv{bG#Hz8%`s9^M6;<WVyUk)r#k5_pHfCTjN{-pJl&STlmTZB(67_U<XkO4;ZoMRM62azFI>Xcm_3nzcmGEYRy1vP`GWn(JW_d3#-zhL2T`ww2w2pTd(~Oq@E*`pI`)PlH9a3lsubJj=^W08h|SipLEL9&{%_yQFEMwon`K4c(^HdwJu)>@atW`OIPZ{{SPJ35jboX>zAm;xXIkx=_}v4y&qMlk?x(=NT&bRivqOBz*PX6?VMByF6lGZi-VvOCg-w%&Chv332u~4E>l#<W41GVQyN9Mdg-vgt}>gj0-P3lDLYQsSZYoSWtOMtXhxzJIZ0wZV9H!1<T?8Ye@g@+`g>MY)7_MBs|?)Ckv;C@_j$)L-JG0%pSNtkR<N}embR+rid9oAw7aah!ZLAM00E?@vqM!7VD|ra71d#7eaX@M=1ti}18~nA2GuYPPbz!{(iP}_2ub%x5G$9E5OjW7%Spv>^WR>Cl(LXt#VN6NHI%>IIyTXN^ZcX$!E$<ttYMsZQK-aE+9L9U%#kE-M@94jFcoR(-><O(F*w%lb_bxRR@U8sF}pGofGD}hOo0A$#*fLpLB8xamW^!vtuwrTyvbxB1PE#%LSaR}u9@BS$d?6R3~m;sUP29+WXf<ZWe`&I{|DER5YHptcn)Zz*i_tG7jf!|Xo)o1`XfnSK?Y-HOniEr<iBI3YSoR{bpS~R5*c>JkMu4qfWtuo6(&!1G7T=UkC3&qzbbNIq(DLHbX`~v7Z%4);i0SM8-wL79%l(iV>$*$g=mD5)>J^s_}jE+!|H`ii)npR*=16?W5EH;DB7n+urHgv*x~c2(?XbF;&sKc>zka5jc3uG8e5)A=564Cx=pd)QTJ7qZn%_PsCM4=?@R=knTB6=qm}6x^@6IsS(Lji`=yosgayUyqXl>gc?^!fB&^%8er)UW-~w`XRxdQUOua~k1YLYs_zT?bof4+pg@6qF_%^be{vCe*&u9?@lkBkmX#LuqOj$_o<%F>;?3;(4m<SdDWhj?lO0!PP_9?zjezTbp*a)*0gE)_d=1#>S!sMT}s)q!^imwIGiMmF1YeXs9O~&AvVFHw`e}(vM1uC{)dDLNyF46~RDbE1@z){o`tAh5$Q1W2yEM|b=aMkF-oQHx3fmEXXkzs;N`o6ar2LZ*U<C9<y(s1u4@4$mb_8%gBIH=<3q&9E4Dw^7Iu<sf}p9r{)P+X=yTru~*2WC=|nOX6vUCR@w_Lb14CE4IDhh2W#7+uF7rt#tt(l+rV9Gx!vV+Vp@oWtro=4h$u>i&zhqbf;zkO9Ow%~Q~&>oJx$_>Q??&R1zLyy2CsKER5Z5m`oa1g|pJ9t`HmqAEOO222VIx6MOE#>O$5z-yFy$Tf-7=$bCc;TapfkI3qMB<onij4$;hzjt?~#wBz)0z=RJ2dmwx*kC0FABi)qDJIgtH7uZ!&?mjiE8Ct?4{qJ%zI_Ww0wHNZ9{-pTmuW!+CsZsi@hjb~sVqzP<!8HUf6bEA6W6TZ-_NP|*Gj3tb%)UadGy_I;YnYF2KMy!JDxsrL?EPe5;Vxv7~6BI-Tb^cP&7nMn8_fd1cn}=0Mm5U7DFpa#mHNvPb?uapr#S1Jgc(eshy`$+U&!V>$E=N&XNj7bn0OSH<=?00qm+qTNH_?p4BPa2%ve;Kx3zUZ-WziCdLUzdnw70JG<gE(rBWS_JQLZiIp#EfnM!L;cf}bKwVg4nM-+zcsAl#;&Cvn3+vkD3<Lc_U8|P0=&^DQOI5LNFm2${dmD>UbB6W7q0NH%@Dbj<>}mTvYKyMo{-%>%-ZRC1TVqrwkL-ztR5envv9~HvY>LFHI9!++CO{u+o*Uj_b*U^<N|bP3NJEboF#$<6zz!%=DsE14J(@x)%`zi_I{00}F2WQZiY-?zxA1pbB3_tR-bXI)1R?IIB>emC0(vRVGDF2VxK)aiaRh!%NdLIu&~T<PCKG@Q&a7sNf7T&1gFAf}hjJpw@f|6qcsx-4kAxyp%top^f%;^Y!!nuK9Q$CLmnG272})qPUp`8RJsfFz?Eq-Igr{^?jXMZX!kW$nDFPr3l>lkLNTv8KZC>A@HjmXH@@OeNY==W;Wzl=cjz*GdNLxD*(V;%EC5ST^mImCRq5f3TthCs!CtE=rt6f9L^Lis?2!k!@y%SI3z%Of0TmJ~7l4Ow>^ncu5sieq7z-Tk5aBg2`c?VpK{$&X@2a{UZ%*kd+GQPPb^4Ky3Ee1jt^4&;kncGV~J1ViAQ4{`{6Me!Tks++Nyrm^T$fG~6ABzVVFvs4Ys14kL+1>u#;fpSqTGlO4aZfmnlf<v<op&PIpNtW0>9JUllI&PGaN(ly0A@m=cUsa7*>)G%TnFRFf+ORp-9D6P<FW|y-f5fLPcjJEM@$(hMfb_(Ab8+32v7+*O3AnfKILW63%v*9fAuca5=(Mk8=am?D<`0X|6bpl>;sN-v%3DU9Jn+aC+4UPa8X%ldw5{K5Zk9-z6lGnvjSKY*06RMM|X@mlpO?Jr+Y9Eg}D<d_^5txA-b<9;w_pyA4Ho~g<EyZ1j9^jncA&ir%unYuilf8Dp_;@WuAGmVY-84_{Egu_tGE}#efp172xjO*06=a8X~SUdeIR@<ER1?Zx<}?L&)gteJJ_Dt<f1&UGwT^0)lC(<n_VNI_o|cQO^pXX7vYc#Nc_)1$Ufyj~%5UcMqNnmrLV70y;I6*F0#(8vE-$>1j#YKP>}`NtO((ZH56(gh7a+>RtRJnTtuHVXT=TwsLZ@RhJ8uJmG+3v$G{CdXJvSr7sselP*!@<<#<xJvxoH5!~<P)cUOgX5*?nxgp#;d=-;2f1s?)F^La2ml4J}js0ir4YDGC$=Yl6B)C;3<~&+1zIj5BpBD|uV?77-JY8HEVN3b!&D>ojJB6A2c&UBeamq20E#@tF^@br8*hr`@(b@%A7>ySU6AB~FGPJg!0*;O-Z$(+mi^L|%>N3cO>80QLtzhy<NFM-0OJ@UoGLGK!1GpFzL(}YwOQ>3uhtF7#nFddKWql7Ddec(n7MXtuL`(rkw^XyAKFD$)UJ2LINb7MhPxr&>JXcTcrY#0uW*DMs$Jpu%6>i>1$jV$wRK;T6pgA%v7z!JWwl;k?6kaPc#JW16I%g<1e2yO=+v3m>4h0?%6zGqV>y6{~E2XXn6?Kd5E9);<h9G<jZX&ldntWKYnp6~vS735Bjxq4F!o-46e8zTsg{H(y4&W9m>|U}=ZE%m3WknUoJqj`13o}5S;%gm&1L2$0sB3e?Fzk3dwYNpKju=uq`84`{T3P&s$$#9f1Oty#VT$B-EDFEcpr<RH?aiiMS<!ycY2=_v?|3KdWtGWGf*bk`L{m=bh<v%J%q0|BNTyjiGco;bf~-=2VH28JBWMIT|KIR{Ayf-E)akTOIfAJOL|)15B!F8XkDFhE9lNf_U~-PhP9|J(E+L{9_Bbelju#cA-NTg&Er3uVA{rz!b*?eyCPT*-w~P1Enqqr64BBYJB_ox9M9>^j!O|OlC#IkMosd^Bqx?i<F_tnca3!?aF}Mt=RZfii9x$g6JLFAFW4U-3v!wU1LcrFCUu?YtnA7_%C`SdNl<2a(%?K$Yv#NCcLJ0~2IuKj#D=q@E9P@7RW&@x_djeZ%JrxnkhgOOb)=Eo@+=SiF^yUZRaEl!DoONdcx#6#U5N>{y9EVX6OkxwX>PR_RoeZ5`4iCg4^|u!Ev=il^Un`PLg28JqGAspUuX1`KCsySDy4!=?J*xz;$W{TJLb(fAyN-w--y$e}9;FOnyu=>K4Yf3zU)m6U$lZ@{<qj}vfZV1`&0_*kdB@TgY$vS=2wb9m%#p;Q?;KP{!rO!utg=E0$N{CV!6JeFkx4RHnu*mb1s@*p3P|Y{n4p{DF)U7iJ-|LrV+}dPLngw-{omrpW;0fn1%?86loV}*2xd_g#Mx+ZET1>_6uce#5gM87gMAJTL`7%kM>9#c4MLq6p9iRePk`~e`h}&)Na>Nc4-+{n=Z?&D?naA3zDGra9m4pv;#hFY8QQ5Nw<JZsi1AKM66Y!Q(CePGC%j>G)qwo$vtzgQ-N4xXs#+-&rw&>2<Xof`v}P<?)c$L5nuDb!d1ej=TYLo~pEg07=O9vh&<b1h(-E}=^;{{^wCn8W;t1ME*@<Xn9HL&f=|eX{k2ZQoqND(VioM%a^RA8}za6=GkhpsP@dGxm&Y(e_M=lqi*Y^eXU)Zx5Gqt_z8~df~^GjabcZ$G6I?FeFEXaW#Ln%99L_?$-X&ZY^Jp<MiTtE^(TRE!bfKz8lC=B{lr&`EDQrF&U;h$|4D&w|MkjyJMpE98=#a?&73;K#Bh)dp~qllXSSf*BZ8dQxFuVzH&+pp2vE2PP*6=Y6)>gsbq>wfA83Nw*}fvJ5|HtT^pqfoH_IIfMcOCXHISkN5?(b@2{1H_Su2J{Q1r~)I|VipJZKwzbYVZv7L49<w>X9Gk}Xb{MG%v^sLp|H_*(U!mN3+^fE&S0X+)`B3hYe7x`h}pP`SES!W&Yzn(!hs`!K-KnHiumrea<AMqiP!YX9?rV#Y2=1%-e;ZIg4QD3Q9ldBNMDHzh2NYZo@TNVmPp!1cIFuxbm42sE94VKMdB%_*iHE>uaA_~c}`AGgaFW1$0sFya9S1?p6Ah3!ye8L4KxgpR`Ew0E{lI`MjFoUp-pWfadyq#GaW58%wvgXZ{WJ)u!Huh>==@si0lmmY$9RPq3!;*uW~WGUXL-GE~cf7x~XV_=Azl;Fq)bNJ$XdU<PAYz=uN2)eyYqrZx~T+$TdML;)MzHS=LMq5sP;y6#C9N0-P>J5^d|?vz;S1z5j{#k`oG84MaTmVe8e(T?zVmBfJZSjc9lR(Jb4%xRaZ4=H1+-LnaY9dNt*k?3yR_K~T*zJBEe|zm3b={Lr6@hyEinDQ3iHuPO5Gslq!Xq_&hhfgWZBpyaDiXE3-Z=)v1xa-$m_q9yT@;i8V<e@NupudxQ_b!rJc6J>hwvWM6bOXy>O?IZ&*Yc1Pdi@HLZCLs{mDz&<)T2G=RyCUG^NUQstc@UE9b;^4T{UHmn$n5x&M!S#q=H);pP&RqM>x!MfWdKNOvO+P%uCqfY&oVrv5=AFLEi4}04fTmUFO3X~hjkZT5hVj!)9ZVR87@}$0X_flY75{4<=1K8K-l6jeCc(@y#0B~a$Zbp*@JfZ25*trZcsH4FYEPkf$t82af_orbtK!}|HIj&|J<`Q`^+~GZQPrz!=DsQF7M?&-k1>2D5S{oA%#3hDa9w-d1pn3vaLd!QYiW%i4(G}fH~>FMy~nPlu9mjNg*WAG#lXg=H<>l0Daq}SZWSOp4H-ZeQtK5=b>&*;q~mE+j!t`o#jD{IrX{e520Q@NJ6a^hJw!tGESP)08#}zNSFkj2rJizEEtRAY}yG2mIw}FU1i_=3ky+4So^^gCe<iTKx<Kxi9U7-%WY3nWT8cMyCETjHXlIR3pAu$b6nPQN8!pF+lniJ;gks`-?#~#P$nrKuF}-BEncUI&*@xp0E%Va#{%MzH}pR%+9(Ce?jCwuv%SHphA+@_MZ(5$$|XDzsG|G?W6d1oCR+vV66E$ki93A<LO~n9g`oYe9?8gd!p@L;)4CdNaE?j7ELC49G=9Hsr8oO=^#HO#c%hiP)-IoM=88U@vEJ$euu4`)LC-)t;}fF?u<<lMg$ez?9Rw4CtF-(PO|HZ1<9y7N0s2x-neNuUqmcyvAZk7mqXH_UVib47SNSWWefX}M@?il8WZ@U=MsvlG$f>q0yjjJA5)I3^1Uif<=h|TCbE)k0=}&OOH8f~JDr2PDpI{D%#`ysPU9YZ2CQeJpujqS=Ima)Fj0Ad6;mJbky&P3^j=RQz*$3w6-F81=S3b*}{G{}#rmhpR+nq&3+=#kSM-%V57G{GBsN--@0$|t$SzQBW<=2IG+`z%(mV^b0R-NZlSRk{u=<N*qR^{fWijQ~2+@;UQ(=x;?p9}$$DE?uf^cUvo_^C0b{q~UYs~gE&YS>3?0#ok2!&&5SgSO`VTU$V`fW^C;53-P85d;x16XrTJB04!0YQPJp{{J>J<KRRZ)EA6b>Wgqb<uy@v45=+fZt{eGg}|rumN1vn4{Vn8IWHi-E&5+2^M`3(6T)=K&l<oY^!iy$hnT9cB(tp3?KTy5S(B}JElQ1}Cf*JCerOKuY$yqLO)Zut{A&6S1(7Tf<q)HK*u^r}+lD*!Df}m)pd!1$C5I@;EJuof0q<U@4o{7xI2dc*?S30HUCiA~2b6?uw+7Frtf3U_LO{=ma;Lb;k~IrD7M|b!;E=`_MLEVvY8e2AgX(PIg{{vYCg_wfGg}RI)0F}<rMAVQ&2Y*<8}{4YBEm;`j4P~1EBhnXI&al@xB?fV*u(B2!^J-Q{OfF!2P^f&!JRYA5HX@CnlG*f4k;5lYT#gEg+pgC>-0?LB08H-NQywVIK^#Hcq*VZ;Lz1!3b1B2j0-x+JC&6?Ouu8wx4|+v??aLxZkTR3i15kuGmFs0xGk)n_rWi!GRX{LPeD<PkWbVKz#PHNky(KuDU#~V+f4x&7*&Z%WF<@s9D~tFYR9-hx8RT<{7qhE7hIk~JqvUfWXu(Y2*l=&+Gtd?jmSTO7+rmK5}b_{3aV}e++A&)@kE%veIq~%w9Dr2D&>3%AO6%&5rMPtTcH<EjC9jOb!7!1S^;K<5cy-13qr)0R)bwk+69`Dbk^h(Ol^BD=+s?JTG$07wScM8g<yi)zf4<HM7@itpdpQB)C#q(P}o>f;L1o8J8XnkeEdEn6J|_nH2nun=>4G=0wIY)a;J48#KjKfOugoomzJYWo=KcpUZ;=|>Ax|O1W_hL%CWIh*43UTJ1(LEhmy-PydK|uVlAV`srF`+@m29<hcD&dMS~kaf2_&11{|7>!1a$auM)bc3V0P2X9yxAc8{v+Y`E2@sc@->`Lk!yi2^0(6>l;)m|YWO5*+`tX>pR=OVK|hC8vK52J^$IP+(2UXMpqU|CoFWgyICMhT86^7(=Ez$Z<i$Iz`3$Q3FOOG6O$+F^Na~_hLPq{}1bWWKS-J9ZVFkbc*5*di}O>7Bb{&7rAWz;9k(5yF*+Yj1xyjvn^~?_W@65QHv)|tC_mA>tkccB&iDK44>r?(HVGdyWmu8L9to95GVi(#rA0qSO&O09~m4UM{>;(W=_6BHv&?<*dc-0Mw~<-(J!`1Fl!j+rkNM=ffqc8cqF4oTbxTtY*?u>jDfwp=3U87IUg=9g$$R$v-dGmtx<OkF<c6@#cl3+r#XDQ%Tgn-w@(50wqp`5^8heZ=3^^l5Kup@XR3!bIB^;k(G<(>75N*&_ClR)I%D|>cnP4TCTldB-A6eEC(meak^kl;#?Q)t(VPDb`;`_M)gPqlYihuHJR`bzy;_M^;WR_^s*x4+OxVB)V{3?(Y6P(K`H8nHe6s5mAlVcq-EYfoKTNl4ttrK2dZ(kj%jX11{Yu&NsA*Wo%vh`P`(oT0dvZ-rD4c@Zz=}6ElW_t5#U`j0xw{aztHcEmR@Y9bw@&vev<OzI_1O}AX(?At#MJtn>JiIEplYs3*S00jY`$z}sx(RbUi0tX3Y`mf2-Q{qL|5uzVwu{M<S0(UWU!cNk?2IvHY4iBtL=I{@UX~E#PDNqh2bmT5hE}y_(xU>t^~*JsR65<<QSE}Pg;Sdf_0HGqaW4Hu@{09g#_O1P;JEyaRcf{LH>G>UI|>@(b#Qqb@Nfrz{zJF5{Pxx4OrR(zQ6DYISyTBIUw`bqNwOD>4=37b~@%3=a(5_gjTxN<z*|k%@D^2SH`R!Eq_vN(XmqEo@SgU)*8-&8M!;=z^(F6WTD6*K)u${I!C3u>VJfTxawqqZl??PIbc<_b4i=WWp~)p=EavlYTz<b1%wUFK?U1ywVM5d(;Mynl-#hpXnl0>)X!ILa1V*2j(-zL^j(RQi{K&N+zAr78y{=}@h8>t2DT8yp*=4+{<F4H(n&;AyvT}%3jOLS(7EQBBIQ~R(`YF_ff7KN?;;PpN>QGLf9fvU^JV(80w}D3yWp2OORwaiQJ##|$>bV|fk+wnbm0#HDRXn@i@VG=&L+v!mA^7<Svs+Is<$(6)Xc1{8M+eXDH*tMKVOfCVIU%HdD>OCSm&s*9PzZvP<tsnU+V8~?&q`Oh#KpB=fV=j5SU8UeN)w{+4HF;`q*`&P3*U~co7@`^9^u@&YS?=4RET01e&jEATqL$H{A?ns~+EXnQT>01Mn<|g-5%yj3ZtjyYmhXXywwm_iBoW!vVQ<+fx{Pb_=(~tj5^q!Lb2N{B8;RE*wJp<ga8ky;1;+2)R!l<3vk3V71f@Nj<wK23VBIJ7&-0^!l8pq*TthTSMI%7By0W`NGTB+5^!Yme7=USh2Zv#~vdt6r8e=&-1cAZ7n!zntP(#bm-MqrQ+;6BsyExl7;cF*<PPi$`q!ZiwlwA&1(%FT_7ifAYK*oGU7ajTuI`;>ZFr--d^}Ji85krSz_s>=NFTqCKD^=rWv3G7zV9R8|JA;LEy-MV)jbkO92>=Ax7URU@l4;i(c<Tt%ecdMDsDt!84mos;IQdp|Bpu_->E#QNird@ctC;N2-YM&24e$sI8+a(qn!KL$}3s2Ha)Gx0twjVPC6$RLoUZOMS@ub_^r#5VDFo;}WdeQoo6$IpIMl=n5u!l;it;gTk|fv_mW3^4-vR*>ma;<>KzUXSt;@fg<R&PM}QaWdv)IA`(9`6-`FVl$*u~OYY9lK$=_T<Mc+qTu1mkJ>bF-m#rx~oa;xv%kuTPQZ7>nl2cIFCCTUC!Isj8XBbD2H<_%0miU9wlk@noHUN|>aa$+*447jUueAXP5|Us*=OT}d$_K$2nQL-qlg^pHk&DM<;Ez()NZ*@^Sl_BDjm!!}PL}0<S?Hz{b9UeDJZ!qc!|mnqs97gln@w<p@ujHMo<}DkEZr8{_(+nRJsfH0lls|>YjX-Su7iXTEYw}-T;J(n#yWw>DC1azJ*BZC(W+zLB{nEA4wri)@MR;FfK^cR>(qw=i+e7gKZ(t~ug_nlH6LGp3QJ!N3Hb*E`^pYBhLixxv9bkL-i@;l@K|JCWY$jzVvYHqAY>_^G}%(efx>^6?&i6mop4x(UoayEU)IJmHPC%mYDeM2vO{kY`>bAk3oE+RwD9ysd`*vEi45mc6qXH{A>gaFB*sL1Ze>Gr&eNQ3kT3uHFvbSTr&mYnDEIRPkq=CGTxl;hSCdE4PWN~b<v%wpy=;+$O`m=6NlV9D9=HQqSKJt`xigQ4Druor<Gr{|YY8M(K0Ze6tPrhp9<a5pmb&I60lgvVL@h4%pw|ea2B^*{V^wFdoK(#LkC+us?|G#^4Z6E%Tk=GIaJ~kXuqc|y*dje_+Bf>gryhmt|6kV>G58l}lkElMm!u~VXfM^4{)(u?FwBY1D^S-8WA`AT2LyW@6Q!lj2QD)*<m4ACLI9F``P<MKDMP;66Uv|*g&>j6&h(SGEBW*{btQfvAh;<9COqSRfT=@mKA21|#!d!;iB59_*wAgb2=m~=o%wh1`3!l=8n-dL(u|?(#239WKq?yOs*cbo*42v9s5L|i3&<*%Hqt|ig3yM)hQ&;L?1e8VN)^jMo7s}No$nlfOVlS?Zi*OEbmbYnx5gpL=%kUKL;^7-5W|&JT|3N`y3q8|B^VkISfmbVMx+D1lYP}y!tcnGwKLvMc_RunzZ5A|S8<<;nPpA^3F$KSWUbAOA4Cu~*COIvCZvk0*!lJ%Q4-d$LP!D0V&N*TsEup8gHXAsb#her8rjhC0Hr<AsBeXO?}^$Lo5?qF6iHmm(L=axL27SyD)#0O<}*y>E*i_C`|v7}&7slCgan0#7>YX7)=lmv^b0C<WqdKl!$X$orZ&%HOmgQEIKf6!^V(PNR$6FGQH6q<w5G|t0*&4R@}Z@Q%+;}Jjn$|GT!ZjMG+K3VrX&aux+J<S88XC(7-81|_g=`XZmIbDv5@E<{J_kt!i4EKWRB>ma98eLrTyW6TCKH$2y3w4MGfaQBFekDRW;xpc0;{<#Kgq#Tcm*^RQ~0{;Q{YQy&yHsXfhDQsir0LV*-mHb$W?ukjz6P8UGsVl6Gud=7w<iq8n~^lcU4TqJhubaUhZ`<m`~NYXoqVcUhTtNLt0cRjo}M&|O^IP>8T>8`g#TlA*C7VkcE2_9+|c8nObzmP%6n{Dpn1Lujj1b*fbuBp&(WKE5ZrsT9AX|Ax9-1<0M!$40gjpcdS^LbSEV-_d0$KqWtLEM~U&h=e(aaf;NSyb}kMOg95z47?JcT*Kp1Fm%A!Vo{=5T?yq3ytC1T4>k4|-xFo`EQe4R!qy|jhRR*!Jrjg(`JU|AdIZ4N_VI)rqU6wCPKj0Fj#R?#L)R~?PE#>_@u+Ig39ZK)ZV?6E;LGw?_*w*B$H~B4pN0tur6Atx<a~wD(GJZ!|Bcq?z!2me4+f9ZpzN`MynWRsVUc#Al~<j0mgG11ICbo;v;cE1oc`Eg??Dg{8H(%&IIh7odxyU;?ZCV0G_BgUAPkE=0p{R0`G?zYwdl>j7AjF_za~RnfJGBPO>Na0{|h=UY2gruj)1xJX$557$Ipg7(AC^f%HZMZyGFLB7zCn9--g5=+N?{=Ag>%2(>{Heh;U!`E05ndH)yd*>W_XK^MH8|z>7e#w|g3QweW;11tN(=jphPi6G}3f$=3%%NQj0*4q9pJ^5$VvApBxUIBF%N2oa+9xKh%*vf#kFl-GIOe~z5|_(g!T5&W@A6K#dYM_O@RfybU-0m;EQ<yx|4m0SZ|XD@022*>GNu+v%ol4&cqtJnl=BPF~IEg}c-_uc@jzAkMSmF8oEa^a|LGnzA_5Sk`cs8=fn4+ULCX+<CIdAe+?BDU@XzS)9G_C#0AwAykqV3{D_asa6i2oh7%WgO`FWcT^jh(SF=;4U1{2xhDbnwkShB?!_xQk$q`kpvW_kd)(=*x_V{a)eA@FJK^tGZ7cTzo-ochSA8$OPg%+WpN=Jn_^_{P}X8DLdI7!(jNeADJHtf(<`b-c3jqpDg8f3VbhdXNoj<z3dvE?wZl188vG!b^+5YOR+;O*Mx8VMM`DXtx4?ID2vkR*c9#d@ea&0z`~93L4`*Ylszgn3Er+7la)t|8ks7p)x8f-!H%9*bz~8r8H==bB8c?X!0ZDdhBiK#x4qB48R{LJaN{r4#3{N5TIvJCp@!2lLDA8#|TY^?qa#sJ4ogi=(nw*;%gt6#<UYxMW^wB+gL%n~_c%H%YC)WRe$Wc?9Li<?Bdld|mc(2ta?+tQoD_fQr(SuoSgozWqa*J;MU3IgPPmj<TXmMQ{qS>H{FNO52_Fd4;-~#dVJ|r-6l`6s$0t5x7Cge>6sxPbl?ymzC;>_T6ZD^z~d7CBRpi1xe$!)7o{YjJrCd|@-hv7xYiYisSPX>M3J#fImD<t@5&X~{m!8vE17hv;=Kwtc)TiwMR1lJ>fJE3OAr{Mob=D`VMZ+jqRiwi@&*@J&;W0JJr>Mjgr9u~tB{kzALxy*L>n4@o(_H@46z(fmtfAN+~qO*H4amP^ASL`Xgq<ux~cnca`gfNbCJ+uF{&9K(@Cvs*KN~g~`qHXd{_KEU%aZ0`@earti4)v98j=p?!90PgYKegWEbo4<;Jmiu1+SrVRE6m4s{C4pZtr-LG2PsP?MPD9l6+~at1M2A=KMJZx?^KwN@yHGQj)Rl<8%lHgAN6aKD46F74{WfhRxW{*FFvL(WD$P|9QwTV8EG1-pShBAv4P_oDj{}k2v%X~I=l$|bT6xUjLh>?oE45|a|}-NG)}*2*IV}K!Vu~*ijw3q1<}HHkP8Hoh0S@^)$_c`*L7nsDqC^H?3wj6m?g>lk-PO-#sj!Q48OEVDG=KL8<G})x)bc(I(hyO?TiNA2ajhO5VqqUdc+}`x~yWAeqiuuiY(J->wWsMIr0I;WL%+|Eo34=+!}SJDEIsoiBpA;=T|3^I4I<L)Q9_ehqF0YSe;e!l_Sm&4cXUZ?E{AKNRDTO!(XhMCV<gV>D{}OeLn@4G{|Xt!Xp3vWXEo{Ee^+kSK~#_+T?szTRJ}^Ct%KNFtsLh4%zWluqyd=dfA?}!zF{c67XHirr`|Ok%d$<B!t?!&991RZha!Y%0gV;SCOx@VzTvdhLZJf=Z|Uz%G3Od@CF%<B>;es^U1i*T!n%-yCzF7Qlu)vjGftmcm<t9C=#OL`A$)jU#_BLzqcpV866zxmN90~g}?8^kN$z~6`W?7HhAL0`|i@{VpTgz;LEKq5q*&D0f_P%VviY@nr}|@Va~pVy(h;G(pCM=)mb4Kqx-(Mbaez#Uu9Y_DI57=?opnc)^yB~H#PBfzXBD7uz25~*<j@I22?FhPGHZZ$prZuzz9hdfqK;k%}*TN2988EFfL0!ZXs}4u7cF)RMt4J%ROup=4oALoj}e8l46ETbrpYH2bUg1;kb>T)|swn#})s6H5E|pgxV1p_(05e4PP4Vok8nD5g^k2M=e<hTl0PtUI^$8lnhf!g{~Eu>Ihcj{flPMTty)Ar&}ih#5xW55%4y<s6;OUmV|pfA=C4*I{Ka@bO<LG6&jEPF6>GwH}+W0c-Yq(;_BF<Tl+(64n|-y#@VBLr9~bCKNg)Iqp(B0bg)yLD&^JIU`h=N47<*FsGMe&x~+5|bBbK~6tE*%aCdSslb(L=gp(>UH+Su*lVF3Y>H^ojf`&oF0%RTTZd1P<l4C?F^wN~1+_j-f*P2zsQT0qwx*rT}BOJC7o?&An0oadx!C3*+KAfla|2*k@<jk$!9n(NT4R5B-S1hCcyRvf>>fh238;Ap`w>0>9wGCE*0~2Px(wtUqMkKADeHZ0H`vQ&MDcJ#S0m>1F1@!%8QQBWM^8RO4_FT6Hg)kvi{K!ii6?MAysR{96BmmHhOdn*$j}*N9O}ta)P0^>CP@&$EQW`?0yN(f8&uQo{DeyzaGoRM36wcSlExV#usG(~6yg?dLB9WZmRHL&+P6?nsm=CpL>`YaBC~3ufgoYAa{y@kX_9sgX^91rCzfyt}a9l$-J(Ob)dbC4{`B;R(ENZ0ukjskZz`=z<zJud+ew8!9p{{3N0d9Lk62TeJKnB-O!~cw;CI@kjBal7W{rYnPI6gGkvv(Is1g8S40gpQl9rRL=RMN{n1N^S2Z|+9E8M62V?67eaR6aA4^i1!)K*T^5l8|-E(Mm&z&_^3!A@HWd6MIb@z*Ib_sQdAmQWjXztH@(SO|^i#knb-+CMO(Q!taV0%Hds_)@59mg-GS=3Ky+m%p}weF2lW{A?9VRT8xC2u0h+9s|6rr%o5V}x~LWNi0T02Au%Gf>fq9gcr2hAUlL&F*Ar-X_;!(Wv$d~Oh1v_ffX#>a=N6q{5)n@$(63!><j7q|af)O(Mo&UiUT<bY9GZHjgM~t~9|d?#hgVmo(v%f?;>@VO=!-TNV)I?_6`C&6Lvm$uNDGKUigTfkKmi#qxYlT@Pb$#=f6iiC2j>)b;}aEkF$Fj#hcx?^bO53YfdY$vr~_)E%p^u?MRV@!!ATR6A)f?ik*yZi?RJ<D)H54XAxOUKS<CawRL>l8`>UEB;_Y8+RZY@H)1@WK8`}+>YEMKfP1JcDlG`t-Voh{)Rp6uH^x-ye%o9FWQ!1Vij0{4*6VHsuu}JC~%{$I{-$bU@62oCBGKQ2GCi#2fq-c?;bn`t+^@_fc&p71<mymt5mt^VB6<YPAIT0VLpuKKgTya^xRGl-&nlW87qer;(wUlI#X4qYCFvA5t*71Pc&L-)HW2c6ik#$M6fz2uX&w&dUWS4Y5&-llu4lP-<<Ph-IxNKcDh)J<>9*T)&e%pm1m72z;^rLv^(AX8ihZ7z&NSBO7EKY#MZx<|4KyJtn7eaZG{x2ahTbuGX1{m}>%(2*hb%ln#t{Z%se+7){I~V5ysTSe<kB~2s*+z}k$n@l-%Dmd3Z`w(uiN0b`VMkwqMcEvWq4j>=J4Eg9AYR{Ug@JuEzoO5)03XHqF;lrlcVSEV{m{f=y^jdXM<iLSMQ5=C7xzv+{5MO8ZFIUQ)K@;yONf7Mkl;fPKi5+>xL$o6V}c)Y5P>0bI2y{y2>{Ad#A;)+@Wr>Tr=VS+G$d2?V~!7At%!<$mXE{(Nob=p`w)XHmtmBCZjjrOEF#??>U^{D=*$u7a7YdzfL7*F#7CGlSV}Xr;vg@3$sRpE^2%#6Q`iMMn;eHhR(u!U??*qL002%=MJoqN7dQQ!ywvU2HGR<?sMB;8$Zorp<`tsD7-S2Vb>)xF5r^rgT<{fcrZX#!a<9OjgXtrOd9~uC*M~ow7s13aJuGm8_VSKC!LrH;R%N~OF8Cxbi&;vd+${d;`eBjIH4mT|zmYYlNzWPq0?<aEQ7e~7Y<;*qFf5o4fHS<2G++>|PnO!|H#h4O34zM$nM@ml8X~hK0ZYwO0h4uS_nzbuKfh9ii5lxUa7E&Pr*`!yATZJA^b$oSdfuc%+%PZS<&W+-S9&B&COJETewvZ-C(AM%m`Ca7N)ocT8_MvDJgy`!yL7a8Z|l0rzi^zXZ5(RloQrzG<;S@F62bhqGSnO5)L#GF9E(OKx*j8x^veD3IV<4}U@6A>fb#fuCU7`iTEkkWpBX_t&Vjm428H^!78z#x&G!AZsaz6qnSm|wbv9D66_NZuD3+P@_hHUqxI+^|St&h>Z#C0>GGyly{Q8qRuEJq}L_`f@@=CEqLS~vK%>L`XQD16eahbi%oJ6Y`|GOBI40nM+!VJek5Nf7w(Gd;Yt<D`xss+jQA?_Rt${E<O^wFK@>SpLcr=5INaLHgG+r7DPDO(z*x*?|;&;gXXLC$9ZbcFkZeo^E`ZyG>$4zF#W>$~<m+&ZkjVBGQAV8YgPr|SVoh)Db_6{khIvs(0GD(~}C8X^rR>Fk>h5&e@`VQf5zoJ?v7wBy6*^nxxmDhg9TrKe1-hIG!SZ@z{cCw^kDrrW~2`JEClZ))$8D2aRd`N93knD7TK226^O(8#RnNHsXD=e?p&h}LRfMC_Inmj)rUT_PsB%|>Ntoy3HYVosgmFN;P&k4}G3{8bQJCn5gsik#|T)}%@D&75sR$3Y&d8GXuZP~G{}M}j5Q+vEkqxk0NGi<n)2)cC|KF_yuQ5k6zl9PY{|i;jUa+__}`T(hLtVg3Qy)8Wv#Q$z!$DQ2aGRCB6JOOBE)U^^I=Bj6g2icVwD)IiJWFD9*&gXAf}b547#1)2*K+ussy{kgMG+2(Hc?trconNlh!%f)u3Rn~5)Ybf5?C{<l7@7ifsvHbK!DOWiPQS=7ap559Hb&QI`Wd9C@Hg-Q8X5TK^Abavtr0*=;)^1TLz)SZ-L)P6od$VOlc9_&eJj<0KW}m|T)U^Ud*RL0annM)I@Vi_|27T{#*|q7Y$k+c!x#}VlTHmpGP=T-Hd0lCm?1?n%!P;(UP6R5S_hKhyx<*D%+$UjY@qQwWGxFa)u+R2~yJ_hH<e54OFMzD0zqkG!sDe*6%<cfS;SGt@`rnSu+lqJD@_3C^;GZLqbWzbi(RjBQZn1j>pJ6TCW3*JrEGj;7i;RW~=dLWYj>FwP1lf!y8|hW!=wydOVQ{dI!q;c}2tt-yNECyB&sD-3)F(!`fCA2d`dB92h-3vd-VKt-gP>PNgYLS4Mj=#t0AOaRB#18N*?6H-LvyR{;JpMcr?^~(hU}R4U1h?@gPAw;y{8!WZm+<L4K#l=-YvNHd>)`H{!9i7imD&j7&(E#5;_G0K8Wocy+v?v#JPasaULiT?65-izE2U{2w#Ktp8hAryP=uSo0hJShfaGeyeL1-%<vd5=QN%qxTRj-*vFfO#24a;#ylD*7wJGjWyaNBO~-8w4XshP^pT-Uab?ZN=1@lzK!hs-#XJ6FI_W@Gfj{P^^k%ZEu!(O2p*}YUGC-DGUr4^&%XPnJA71;MSxNTSL@ZB-RozW>VMQQ?k*Hx6`vxz*n0m%*+c;LuKH!FNJ34(HRwSa*I5TVI6N!=-N61z7gl#!Bl*PELPmkGtkd@4hGV+ybk0pj`7VPqL^F?$#9@;5C6J{6ZI&M)Gf9JN0d~KamT2pP7fd;vC*d%j!psmLPjnYXn&a_N5mzWWTJu;50#5qafE`&tmtVbss=XB%AP*$m7pwK7x2rLec1o52Z_?zrrTz+1hA+KnQvEhl^`jTWih{kd4^6IM}bYisL$#pduiq=@HUP@D<LOsKyd4Zu^7f26Vp@YdnViK*(=MTuBG-QxrpeFE;eFy({rMeSzmCS|#AyqcDh{416K-%Sp+2Vz&4e}UwMBHN?(iD`G(+?ov<}+MQW}qnmmpw8~v5rg7_kS9hQrX<?UJwU3x;H*XGxRcQ5f>Po)mI6WQ6Pp!F4JvI-2IgMcDKl=){GF$%xZg-IO2^|Fke$tMk_FK^2NNptx84t^%eVz28xSa6w78m(+=r)!lc1=MSL~7R}rXUxOBLTF5V9fpOV>6tbPsRmd4^o^frd>6K`sfhYmW0n`KBg2v3W`(UxXjBX(S6OR!i43sNN*4c2vQ-G0EHu73m%cL=Z0xFjI0LwMz22yp01CwN$Bj*Er1nYd6GK-El&@u3)ZyJ*J=VD)j*&_PaSikzUrh*Qd_OqPuv%VBFL!kr6XiNZqSTPWjuQ^;J=d>>s^Lmo?7avNE)Hlu-6P8ZiA@^dIk@i^qfsK`?b5BKFl<wzrubH2>|ifUlbefP~wlP3C=e4=|LYR)UfN;Xc<3Ui){!Oup`9cXBzH@>u?)68WxGd@Z^8WP<GOIK>f%2GSe-Sua$`G&s4o(JQ71<P9eE~3kgfYw_qPKyx~6|{I=Oua27l4c7%G{1&EyuCyBlf^4R7@TK^%4k1WB5n|e<co?J24<O80&GC0qCIQcn^ESz1RY7W7@5PL-91+tOax6O?T(lS{D^S8YBTd%vD0D4KjS>HQ9iwdGL>se&}TM2RgGxVjXHM;N8?_=wbd;h9%3W`31kj65l4UuZC_;4%ZMNJD*)c(rAPRLG#u0@Uq#2T1gXrSVO#j_%;}@}pd4`HpSn=Ou|g#u;5`yU_@zr9Y+6MJ-}g5Vm2w%J)_fO8qYxFG)10Tg2@*scHX-1mz-Ik|rI9_`Q&~~hmMv#oa~#9+KgqPF6Wa|FF(BKSH%xm=Mtmxw4<d(}VpY?FczE|7LkLv3MBE0d#|3DvVX*0ZqrHz~7cB6hR2Tb^ZTdwgRztYm?EaB5NN`URoRsg0BM)oAI7s`#%z|*|<9Y1V14<NyAPD2&MN2{}l~FoUfB_mrMvd$CAA_9Bs8;{69<U0~P3Zy?2Z4`eH*M{$;}?)MW)`3gp4-@mj%+M7ZER}ePQAw0dM!@%Xyzn{e2>JR^N)_9Ogzc$SZ2IgFB<%#l54m!rEa}ioBA3uqj204c}B#J%<#^xfMUXihBBRpB4&DW_?pHvancKXz)1s@7;k+a7X2H3meGX0?^Y1gie_^;98Rotq}XP!I|Ch4YsagD_E`rWspKu`eH~PKtoE?0CK3PY4glC4GJ6aswe(cGgu~kGOw8={9*4crE0NvVDBAms-U*6`(Nl>i#7wPTRJS~NOG!5LjPW+4!kT+c09|a93u9sIJ$^*;+1IxJtr-c6*8o~Az>Ij4?SrrL&eeoPYGLfE!0#anQ71gQ&w-@Cb-;-lVmPe#GLzm+$idJ(PYpe`nlG+IB{_iXuE9Tta->`+$W!!A3P|ZP8j%Rlo}lkjaFf4=?Q@YNCkbXEtpU0__DpF4jITTa0ROnO10Cv3HiIqV`n-(jiU5Hb7v_K`x0P4Z5HKcBqush{tcMPR@9Iw2CA+mR27)!tW%FkB0=_0LlQ7P{TdDUw*;q}olm{={nsX<H<!9O@fEgZ|iw!&OY0{p4IOckt2%r>KVaR_q;5fAF%_`26IvQK#!60{-N#O3uGT7=pec}-!PuAv&=}LHwLCX<hbA?74*uMY82e&z$JIK^9Ell!tqm*b^{h>)&Xi+0CO4Z$pdGo2y4JPGJTBMlX5FL5!;WmZ;`XA1T+dPvHJhUtXd1CY8l{9oGFJ?f4O~XYiyM-U3oKG-iI}2UnQ$>k0es%}$jvTpQu}+NLricUojKX(CHD&Vey7VN6ix|{J!N5%Xfe?4@UX$p|f4CetPY5fW0zBKZJ>~zcB!f9Rj3mkC>H<%8Vk|o+jb4^-nwx+%*+E`xWGbqhp``di1@0(dTEg<9XxC-+w@iy=6BiMr)aa~sjOK{~XQNOoN^B7EDHw7D#OK26&q@TbiEyYBfv{d-6~VZ5mf$j*{Y3;U@wT)?U@o?(Fal2;HF?+#+R0SDZiJMqws|A(<OoU~(&Uh4k5TSOrYd_gA`hsTe)z-7Ch~jVA{j+H4niyD6SjJdPumM=`32KV{?yI0V@s;10`z^CK<(z^HnD3jLL@p6>z?P8RSOeQ=U91nHY77$=;<0yQJV4cW1jU9#5)<q`WG2$_P>qAQ<Tghc32ajMj4l|o>D-$J~eUFc8;ZE15xx1^)5YofbmlN<~68L_nBvk;(G2C-RgqF$Q21?#@z;PC==VC5hz0(R|%nKZ5r;Zym}A!VV<(`0MTFp{T%x9{4T#x6^HmPW77(B!!nPg3}OLzvcNAE^py}<g)&I0Mw?-YcP@X{vOyMM*a4|9ELLz<G9KWvDTZ>SK}MTpbirhz)tz{J6!XfzOS57lUPNk%raY8(d&d#Hq=(n;Jqv6*qgAcB$ss&*NycExvuW+6wV`wR>9>u>aY!g(ZM**Q<vGLv|LHIBIx?yOOFD+NV-zS3fRPP%(2J2-$o8aY{P`!gl_R50uR)VEnAk0k=ZC5Oxk=F7OceVV{W2c-=fKUUfu_l}R21Opd_+XRrnNJq4_xRvIx0TNzqltWy-hzJebT7HMl=wP@px9~AGuqd?IVxf55h@h8kxvnTchcvrTI~-hmOB>y>ic8m;SS)BnwbQI}@q>eM_sd2k0E#ukAB7AVK$|C8ufIzaC44K|lprEA&?1a@+EJ{D>HQK4a7l#9qJ6t7bqM)gShmvi=~=FUznyNb43T4wwGtu?Y;Rh^9xA+l|(Hp<cfO5r#PC<y}gA3mh$D)eLs$wS<BfGn(4~T4bN*+xf44z^DZ<ahWe|fyiyRjpdMGzL3iyHW;a;1@V8KVqQeewo9#&Bi0<o_a+9{ll-%v=O}~-9KNB<xg5=e20eq1uB@3HGI_!0l&0?)wTzY;^(w{{N^6Vlrw7NVtDf4;M}>zgDbH{GLLJXDkTGfA_SS=Fc;dKANT2R1q!=U`GvQ&L5XOM;iL#fR{hk%D=EmKacGJhn%)G})QSR|W#CiVyw0$E`Cx1mffvjqM&G4*?VbS<F|57rsa(|DO&RG`JY^T7%YgXltF3A-No7{C%BDt9xT`MtAz^BQC`I4vkKNA`j&A0}hK`FQ|DG}kuLnRs5pF<T!Clb0C9@3%%ORvw_n7|EOs$!s7d#50h&nP2OT{&^YaI^3K5%1LErxeHsC*VP&_6Wuy9NgpzHy7GcAFMZ$Co8Y2_yN3%;Do4@joN*H5E@?%JxU@Gg|}ya$R40>z(pA%SK3L1I!1TGL7Gp{U`KV6g5KK5al}vlh(J-{<+6a~f-92++{+D!^c7NYzgm9k=B0X_j~i+X_fBVpiKLzVHv@%7+w*9XHqpw#^X^@1=H54?t2;P<%8UFaZ1(uU5+!H{X5_)7-XlQEljXpNwbOehwqcIzTt=!56?m(lF<X8Z@o&R6bfz33f9g%S8W^@!z(&@I+k|8*4-4>Z%XYo$@89ZaE@$Oei9D~LWY9<!b0@2HrI160{QKLwvRa^qR~u!V?Mmlq&65;}7HU&-A+jtR`Y8qZo#1-@gon6KHroqd4ONz}q>oG=VeW`RsV3VhiJK#X!NECtV}1OUS2%^RK|yPkKhABFJmH7GxIJ_*t`x<z&fT8)cD}dbcD11Fqhjhrg^`OK@KN2K4_>l^w$)>Wkw_>Y^xyvfRyMl-xpTD|9zof2hk&cs=UHu$reO(t3Qqr}IV8Jo!#ypk(eo&e?3?iaC=8m@$g{dYv)Kxo$em#wF||iJ-(Fk6Xm|o7fAUT2dC;&qn~~0mtCPNwgL==O<5$hAKny5xg)K|);}oCu%>>!vqho;6Tlxsc3aZR)DvMfE&_WyNz@2wWps2Qk<p4u!G|2T=j^Uet;gG}@(XiyF@SdRIz1P92pwKcWRQ<2lNtCeyV@?lm^hlRKQn1RL6pC3I@H!jMe-D#WK9zS?V1zs;Z~?73?T0xZ%hmStD$okq<$0|hO*)1lKf^<G)8~-5=)IT3pN~=ID*Q;p5XjUu=@b|8)$z(wa!vQNZ%+c3*qm2UW^B%_w8EP;1XBw=u-<Y`XQ;Y{s#aOTaF5tvrp%pWg(MUfkj~On=W+bJlnhJ`3*9{8DpYh3CIi+W!Xe{nmgrP5Bh(eMSqc=_2Bf4yI$e7xel0YRui`d^=Qf9O4ql}DwT>~2@kj;%u10<slxlsvSae2T-3yE+MCfW%E^&fMkzj?_RrSO}v6x9BCfowzYkE`{MFeW#x_D{mv1LqGT5u%Dml)q2ZVC+!m}6x$io-GwSo$GdaP}SC(`6*yx~}B4Yx06Kpp(+N>jKv6)5g6D*TqaZ!h0geMKHmoCPC2L(3WEWRoxqdA%ZaebwT>BLw63tvXxzUT7&dBsfzp<8pVJurGU{hOP62Em~Q!Fz5*n7*i-+<o|ugEA@f)<iaNyr+HoqVm!O3O0VM#7x_Lv#2NNSlG81{VzksJo{fvSK+9CWQXtznz<kXsz`<iQ0FG(9>1akvKc^jc182X;}IDI!$umSVGS$o{inZlUH+NS!-sdgvsu~}}A#)!3&1du=pCSb|4%;z*J>4x2lZ-?rkdK&)F^i`3PHXSgC!0xze5KxPOK-eeJaFox`XLoY^Cw}8y=rQ-MGS^^Z{}D#XH3P{lv`nIn%DpNEY<}d<@@kZb1>h`YU^nC}px+K%9(k>HxgySW(lr75NFng-I^X7iaDIUj-fEQyD;U5h2?_0uC7)pDWA@Bh?Tz!n)4Qj$R#}JhnLE_bg7&FqZO}nMlNVE9=<|KvA5gBEwqy?@J{j}X9xOhY*L6$)_?inx2$VlK;o0;}stRCYI?$BJ=b4TfR^Z%IJ#lJ?P5Vs6)xOJM6gTx*MQPi8uWV;rVIquc!hi+_OW%u~1bqR2ZoB*kBzuMWlI7H42~Y+KT7bUkJ}sQnf%eq=QZz?0fA{rUG_ol{(SEwf>C3PM2BLhNH(odJp;Zsy{^o4}nD-TW6nD0Wq#rAuZS(?b6B9Oh{H#}X4M>9NQ?Te5RPT6f7yu^ZYrS3_0$5LA&{W+CiSgB0<b|$z>gDVs3A*EGM9yXYJNu8*ee?tJGSoCRKk_yPn$C0^nlBr5bv{i99<SvI3nYNa1&z2xvx}wm-UjbsJk`uyS*xfuYt1@?cL+WXlT1j5NB?YyPp9D0E!~D06lp3>qo5BQjYQfP4zn^Nr-g|n5Vt#UvBawRHUYi)u^>rZ>U}M+SEf7(8RXRjF^ZOp0?<r3VO}l<f`)drR)}BF*l>miqmXthb&rHiDgz2HIaRky$rGbm(DvV^L3qm9U8&<os<NsEbUzhq45hTD$xHz_EQ=*iFb+Tu7kIvBI+OgF#kO-<#F{hnM5_zey7i$0St$lv6!wmVTWVg3F{uJS6QtBG1VqiN^BfV5?=C<igavG<xqlLWHlg{b3C{Eo1hj5@PKGBxD+`crd;-S<wHKWP44tZIu=1-OVrFlJI7-oCQ=H7q7viCSc~bUTF!ip8F@yBQ1Foj1sS>*AqmzsB0|o#&TiRolyF`kdRV~8|-Lu+zWOlZ9YWS1u0$Ra1B`J)5Du<dS37E&cbMk!WsNq8Or|FS4@EYbJp~S5x-GJ@?c%s2pHOblie6Sk5CMx65m~6*KzsVQn-Ql%z(!zvC>8AmF!=!bV$_+N~PR_75X8vf?Vn)=0<Nu6`B``aexsR&qHpwS5q<rg9VSXGQ_Q4AXq7TPQ3Iq^^xd6208SEgXw_sFR%IuOk<iI%~u$>@}q6gJ-zkMeSssBGSOV0RvV-9jTz(jG!te~z7YPI1&(x>u*F!w!RQuv`LfNjb;J!Z+^8;8t0u_zQe<CO*Y!@?l&gQ21FWPx{ANSayg9c(v7bjL6Hw~QjZG#Rxw<4)k=r9EWQ9e9tm)qNPa{`45}SF(VNbLfCiP3RENzXCQkPF=k_fKK{)Y~UdG5p|5ZZr5EQg}C{O2PXx@^i_M^wP6&E3g2qG|L82V{+2E9Hw1a4n}2R0(`x$&HMoVNEnt1`)VbNWq;si%it^e)hgyPmr5Bs%>XJB&>6eKT_=^X>7(a~n7ABNu-!p>JAf-LK$(W~7#E$eDRrq9@j#wN$d>RJDyMwbTJuit@PhoFYfT285SBJ)}nLfo{0&(n&GY2QwT8+@?Q0xceUCIwTSP?U<{flh+dFw6_-sG_GRu4=nzENh_tj$m>tWD-a&U<MJyATGN^l)_rrqoU7`CzXVcG+USXJN`ELKWreEA!C+B72?|sT0A((%cLkF9)-P%r&{yh{%wGUnwad38;%{Wt*h;Psk-u%e$N}J#To9(+81F>v1?WPD!vu1&7GCv^M7;^DtZ)ao0Sc9UtG5{s;j9%-tcu8xaHLdS*<`McQQ>K@kht+0s-FR-@Z4uiC~Ko%#p^jbdALv5;2$G0dwR{g3Zu!>Pk7c9xTNKn0tXI7v4<d~hoDM(r2j6~8awC>-$d#?fP2SAIv?lzjFlf0LB<<VrJcK%DQ3Y<Vp=(*1qQ28POtlR}xAlTTSj`RFU4@_{PS?F#BuQXTX$SBm3RNq;_zi<+WWIeaK`F!DTpd&;K<TV6_2AGpkV)(V1gUF--fkUdg977Fk#4eK>TUFIIeD2Z@!jsthu7Ak&69!hP{nz<t%B=muZJy*M9Gh(~D<Em<;;h#TB8^j2yc9_~tGSU07vWB?Em2d>gO{{gdOs5Q9QuYMVza%Ba2kX(?nj0z`_fHRiYT(y4Wag3pwWbf`d@!$7AheiuFa|fEg0Im+wptYKbSMK7T!N`sgB|-5RjJKZYGq{kuq#berOy#3`SN^HCU;5)(lNt;$`YM_H1%k^J@nnHMQUY%OBA5VI?--^0V=)j6~5|)X}*gdSLo0HR3pu`TY4?Gl)pWgw(QC?ou!2F$>9NS5k7T>Z=w}Kt!xTGimrli^E*m7B9<JfObsDE!T0HaQ>-<g-k7<xW2inl+s5+_yeisuds*0lt_cE2RkPMj!~&6B;1>ihO=zj1-Q9j?t>{{yu?ypJ0UweC6v7<+E&g>JKPY)BZa$OsL}5yJG#ij}+7lVNXAVc=xWuhjv6&<P9UO_Hy9!2@Z0$tbhz31*qaZre_9#<oq|@$(!sBagpctM&DG9m*%XRU9>hDqXav>Fo&*J#K$O)hSus=-vH%;`qc{-@K1oeLO={4<Cbc}Fg0bAS_H6^LK1iR*(qfHc9^C-4mndETeVe=>BqR=We5{@R(k!R8QUODe|PAFd_IN@IQ_6RrlTzmS#xRVV{iCpfc-Lsk~px_M51p;N%dCry|Fo=1hO=7#xeWDt6?bX|jUMQydi-|e$Z0<fv#tfGLq32i03s2U?l$bvQ|Jj<;i?k28-eC|KkUpn;bRdwu-G6a)05RtCHiek_EcY1u4Y(M4MMw>3T+DFQ4xMIQ^P|~XeCQ){nd<dO+2*4V!aN550n4LH%;&sScGMm*D6HY$jvEB4k2fG0X4)1R0{12|&sKziH&R~?8fLh`L_;X!DV<{8lr42l^hPyqz%-V09j#-l&mh++RbJQ@9UZW2lljz~w?qnWWYA-%N0aKmp&^%gOS*}!ntWOhUV1~!3vpU_$ZH5!kFHGvfJH0!;XeqOjCjbZy8YuIN|XEI%LbeP7*+S3_*Xk7R_>uGZTZEfb_^A#CeEjThL{K#2*LB0HVzV2dMeu#0>_ndX??$`xlu)=8yi<F0!P<=iKAGq6~B!F>kE0};tt-tYXRsXsN>5+mEv&jEze3?ha?0E%{A&Mi_$FovGN6=Q%jfq?r0=K5^w6Urh|Bwwzue|GRW}ZkhjA&>`x$a3nS9vA7#_2P2^*<n~Gr=m?Z$}t3fzbW^+JV+jNW=k*=*=#o*YxX=<wI_I(O{5ZT4Dv6I|pfzdZLNM^EWsRnUZl{{=^+0%EvV|rYM0)s!w?NWLDJ^Kn4f}iG86kXN@=XK!;au~iqt8>Nb)TJ6-QgniXk)46hMQybeU>rf*_N4%+g*&^hr~J2Y$pW}e`D2ZUebeuBSvJMB$Q6K{o5q-jK0F^-;eTZV_^;jr6jC~IVTcB#5`R9!n94CgD8ROg+ohaLqvazJ{a~|-QhmMUY7ogI|0<#Z#mAPsVRjABE$<1Jb2mL&dv8>$F+V=ik-h?tk@VD1IKmy_U(Ryl#BQ#W?%Xu~b%&dv;abaz;a^45azT-3*OjJrH7;in4gKG|-THNSW0WIjoUHDb@yVg|!rP=HXPSEiUlwD4HTzb=W8hU6!Ac=SJ+20P2{ZO3{L)PxmzMxyT7|h)RXr<H6IZ83tbJlHiG)!U+`n+?nV@iI8G!;LwK%)ONK#&}3BhEljTn<b|AxRF*dT*sWd&9PE1u$D)K;A{Z8SBd=FBP>dJ-GJcSrX$`3^!fW(89TEx6hbgq~=y5hB|m(nPAsV8KGUQvb~ja3YBvb?2Ys-yVR5jzIXO!s2+b(B!{O1;HZ=d!6SWe=^Q{tX-n#PQe~Xp-Wlc%IT^u&DRlH7yKwc)Xqs1hYNXYIks;B8KjDd7=`=p$)X6#@a0)c0#2QsypO!1#Nz}BQ$4dj9FZe_VdgV_2gwUF_U<wYb>X_w2nE}@!3d~r0Y?e#W$Xiq!_lghs@+E<RydhiktDQhnR9OS+RX<oTwihpER{mztI{%&0Tt3;Z`DqVt68fpF?zJ6QKGUO!g5qDF8P_5Gyp+<vNEqP?kdS`WXG=ky+7if5wLB=ya6ndwDX3UV`exsXr5d4G-{m%piL5$M6X(FSEnwElZ<fefNE=Kc&XCr$LCrpC;fzo<;V76I7=<=BSJ?KOz{?(+Rq@TBoKGfM&`~O22BgXPDJdPvZ*S>vG?(_mWj}81(h&#EZG)qrSB*J^ZF}r-?#5t9}6cOz0H?0!AEZ(0oJk1o&?m?t?k6#n2TXLAwJW@*gx5>X}U**uZd4~+wuDMrs!aQ1^lnfkl#M*e9SnWQqwM>&W&NPo^V1tV$ZX<=-37uyGT3)Lr>$mEO+P(8Rb>Nl+gu9d}rs;i;tO7eD=X8_qX$z<UXQ0ry2n~mjH@~bPpMTsi2Sp7<-YiXLv73sP?Xih(r;ALI!pf_yFwy@Bs2nM*^k6tH<ePbZNrSys&tUXV3#uk0Gp<D8eJ^2AZ&8G}cTP$e7b%styr+i@P8I0nL6GS3dh2>kgdI7^_}Tv=0j-k&L9FeFs<(htEi7PHh`l44Vlbm{fp(P(%b<1rH+jATl0bWJRSIsCuC2`GlF^hux4x8)V{@jl&p1K?7E+)xCG9*XS0R>NADdg^#5Pk494QK?VW=1{m}EEVz@Y8N9yeKa@!=B6Twf;iGyDmKae<IMmBc0t6sXTm%g~*o^@uJ08V%2(OaLEX@pk;o=w`wsnz5IuV6<;0PMjwa{Sik5DEYVff$D2z~Kp!X-AxoF3MQA$Ne&T8z0IotYZ8CKN*Q9rT$%9(dOgdY0zdsa{Cxh;b|;9HAQ~6URWP&`+3K0N@ljBmd$_5KXV&;!DbTkj~X)5f3>>tzC>Yal+|mu_LDLkPVHfd^|XyQn>x1M|}LzSUO5WUCav{z>mC6_Nua|7!qqQazmhq=~=i7*|Ji`s<rp_VhkJ<5~J9}1x$j-VWGsK^FtR&^<_)N#60BE`nA(EDJ?xUJO>iof*SS(b|83IK}W=@d2l91e_OEKU3cQY^%;r7^ob_~gBTpVV1LI4N7$29mP;>T7#+$Cj<DtrF}$`zB6>kECP9h54s)rLc>-03usWk$x_E@<lvTvSz(u%YVP@XXMPV9^KvJs{dx-9ixEzVUV*8emh_Sc@Lxi(DcM0?Nijp9hr!tNOzald2=pnMk4;>WQ4EwN#imda*$ged6!xMB4T_sbu#f4U|c<zUV!2!xBwnQ4kEeBsA*j;795VTgGnK!%C5*`sGoj2|<as!#x6F7~-4@}$ybwcG6Td)#gj4wnmFqk!={LZro3(c2X{F!=C9wz@~`+%B?BNL=WRFS=bbHvAY0v#fS3g!u;#v&~YqqE>c>Ue&><4G$H+O$LsNU)(CcVZ5!@9po{7ZTg$rYQ5jn<M?q)AzRq7lI-ME+fKW<kIkW7O!TkJ9bdL7Hk83*(RR;Grs3@$j3wk09PN0T>$umCliSqRCsTt2DLZi4xb=h$c=hV`G8UmLuRn6kI@T5)yARsSxLGWgK?s~@QH{dg(!h25xTW_(srhQSasxyDf1~_WUEBQnT-T@lmw)Fb~{d3HT{=@d@SP>5qm2N_B?4wkD&zAMJc-bG-kRpCU*P}q9n*dDiak|)`(aU7<SKcW={gjA~<_QP$n)o+J&!D#jNe;BID<&H?AXxHK@}@qs6QPgVYHiP!uQ!W7AYqJQ0~alkkBO+8`hZBOu7Y2y(;_W*iYI5fPC<(vao>5V6g^lE_}J-jOb#iKJ!upB!gpi#o*3h?6c`mEXT?(ePN&aJa`Y0VD+;t>CBEH6j{D)S`*&MyO+^<MG~g@F;mBy&AFIYPZuj1T^iR6E_<*f@pJdm9MyN(koI8`(y^^7tKla4oUgD0QwUP^cZbyBfD@tWee+m>4rG>JIEXYe<FoH?LdEH-$n%xI|wU!=(AE*_0IP=h=&*h(m6tyKS?Ia8BK`^+zXITjTSu<xS-x>8V?qO#yVsOE+lawYHa#yo9!N{I2tI`e5RnQ%>c+}E3jqNGFFFwI`F}fVi}8Rpxc$StzGxe-{Dd`27pW@i+y2@n11(Q;V%qe7YPoe<DnrTxVm3p{@}@ALd5^)yf&4Zo=goaCFbu<3K(&8lOr{8;J{C<fJ71L{hM;ebr5}2OALdyvi^=D@I2wM9aLmXV1m}JA&r7(z$(fAyF`ELs8cet{WynF+!4CJeXUmuH`f>D*Y^5*?L2s9gzQ=+Q(-i)A*pfK{kJs#3%mIYotMqLv^K8EwTeIvr7fmZ2RRE-OxSP7s3du(q}$YpJHA`pL?RJmMo&9MjWw~@B=?p^-fY$E5*^jm68V(rnnGiDj1P~IpcxV4^kd9L0t<CCMUwd9<mM+3h$^-U-5eC-6A1Rz2^oJKnQwK>bD9oO9nes26^qfg4ndrpgznga(`HnK5hqr9DBXJ75ScAh={7`9Tz*ud?dK@1K+JYU4M+KR{HN$bm2jGmM?+eaJlt1e=b$Eie@YWD{&Ef2mma$Nlza}x`w+}DQOk4D_3!bA$m#OL82bPP)R&Qg=+~?dWE}|U^+LL>0}w_BLo0O_Gi7&yp)rz!7*1#>WOA1(G4EUF$>)m}6`X;USQ>u7fCJIh1Y4Iq9l;H4?xIHfcR|36m(Et9qIUnTaBHL!xda-oB;OJJu?q!63$rE-i5_RLKx3H4@;cOXGLUYjsRR!bDcygJ4sQkf*8h{Q7>IswBF@C@^P&iCxDt^tTGRNXqBtMV5=c8u4BZ6MY$NINhl#=vh*k7*x`dw~t|N@~-|=9TIb>9yBR{k8l?%}`a=Ed`q%(jZ0884xVw)#Y``?>4fHm}FOTumVQgI!V9Cl20ygLL~hU}&{u)fYz0pEcou+2dxma(;Z;<bdDQfK>U`~R3CABSkS1k^ULAOcW_3)6af?>-+L4zK7hnCW0|)yQw}M#7QatNH-3oLP;#EIItsxk@X40-Ntplz&^9p@)>#5W<KjDt`9&n%Cav{aHK7js_u0Bf~fCH^>s6H79HjRiCx@dQ0^0Mwq~k0M*FgD6b{JhJ~dYz~5dJ1^f!3?}9IZ9D^#C3q=640~dX4lIQ<+*-ddA0C<TqnYNBmQy%&BKI7>Zb*EJw4Ra=T9w1U>q8ELzYSEtAplvSsmNyr1&B-)4i82N>%Y+B|m?bn*^<uV^JJoe#T;fhCwJeoGYSGsnMh+K8f6C;UuL(vhqJ3Cak9LUL>V^+c4@K~V3(W_L4X*KP2Xbi~aL21y5X~U|M|^;f;>vuoahopbGEL=;Jq0j3TQn%JBi895xw1%0J}onnn<PKLMU<3Jc`0!PmBv0T(I#pPwTlBP>ZQ6wfYIuG^On<VQXlV^7L?%_G=gc=mG@D@P2oDe13mU30$+t`Se@6kfk1auH@;k82Sg6Z53}zdld{g+@b{^+lm`QHGlAkj=*b90+F_qc%a4z=acJo?1#$X2{4DhS+ugULz66rd3W)%WLu>yETO>sr<(KmV#Q5EoaN~IvbBo8n0jWY0%z$rXfZk(48~3f3IT-&8qKA9eqHn-)3Ck<UlRt`mfE23o|L*5MgD)>2NAMptp5Xd;Kso@+^cDa>alQeRQcBd@CE_noZ^=|0bd3P$2HA;%dpfI+IH1?ELH&uc9}|5#0KU=BtVJ{Uazz46>ChpAPbJxIr6^1y%xt*lDLhuP8K3bl-s%rBOT$eGS+kp*VY!vuo+$>r2)>L(X;|d9oxXR}T{TjGqln-||73zl7<<GhGJx-MCXnn%`T<x4bpEx|GC^na0cQ=wJu-|ws|-gRoAgDDC1xyJPFZbq_Z$KU`OxYUz6noR$p>yX;162s0C!=8NeUJV;2bA!HNEDwlC%KQq|FY(c>aANDM4E4zz5;7NbW~E-oxL^WE!xRLNeJf4>HUqRI)PUp&zxmLWV{+yk4GViFufLW91FMr&ycl(Zg}(9=%(0$@`+SN&OSjwTe8R4CTV{)_nEH!j$De^b{u32z|<Pw!~Uc9pMW6$EgGXhVUe0M6jtp0Y@420$HgdFcl12@!=*y-JI*rvme4abh>B23B3!_r%C#D@87rfQ3oD0wm>Nvm=SU;C@eT-n0tdliDA;qe!zC08`~h>9HU6;A$^PD5S#DTJAO|t&^cv<C&~JbNwY@`^v9&WJ|?4V8r~CVrfR@a<~0LV>RACrBlC7^Yx;Pz5uox4#GOMbF55QDTcU{WJP8v@9LQ+bo>lQHj0fKwON1sPexHq&hn0L<Z}d@2Mtfb4PtqBoN`Sq<8Kx!k<O{E@y3$6F4}3jz3n4*|f&yzFb!}C5Bg~kjWQ)00-nVg77nT7y^p|yu+&o@>zzN2Ia?d`skR~4lZW6~34MfY+yBD5^M$jtgqTnlI%e=}yrzWN|=+p<kBR6$_5>kpvW?a>Z7e(sD=+Ao5^jrO*PE6UnckH}ch6dxErN~z2n*d+`9sYQ{)=DLKg|>fPZ)10`FQ5&Y0A!Z|yzNALNjcoOXO`9}TFGATWJWsX<RV%7$xgD%=bQMU41u#@VpfS<y)ep#Mjx}tSe8pg!^+|du4cR0foW|i%#!_e1&&G^2aV3CTU+JaQiL1rLL0{#%AQtXKzK=R`n~F;wM+pW6_w@zI)It}h_^G9G)JCZab1;8?ZZh*<e79?4i%84H@8!WlNbBllWjrGP;+s7$vGdX9mbjS0n$^W`b29asNI(>g8@m|Eh{=uPE3hd3FXzkcmj7jrfgW<7C1QTGEVozpMfK_AU%o)6w?|O8Yx_Qj&c0A4Fwjlu&|wFLaDY|q_G^qnrC6hGGW3Po6_$;9<XyO52;I?g>v{&_tV^WNleM!in#{I`Z=c(M%7=sBxujT{z>-Q_En(mrg&5?wp&AfBVTs(q(AbAYAEy|l{>sTJvPbVV{G>8=k!WA)!hX#NKv0mb?i+omhG(V+w~WCoFYiSwH<{+Bx*<TsX1~gD8+%%ld?YBa<53>EY}_LeF0l%=ML{@8{v+#JeL%(B91wBH*o|oQu46#@ie-pOW`Im|Ce;+6Tmu}G|L{(^S{U?FNdFu@A^mOrl{0WuP19&{3QvGCE{?inwJPk(yx&4pEM+9#4`QJi7Oq`T&L2+->+0fnu}J`Sy})_bV4nvOrB~9e2K(eCj!tXO^3{)lP3?dWmGKFr0F%{8q7YYSjLAfR|6Bn$9wDGKH^Hnx<9J*oiz9r+Mh3OIefBIo)s{G2igy=`e$QsHoIC7?pCOQnBY{NNb|)+2<F+J)ECisyQ|iAKZtB7s?4wd2agLUF3p0$XNhq>gr#9!O|qZ_s?Wtsj2}Egb1t#?HPQ=Hea0Z4ydY|+hq<wuV+LZ3g6<yi&Z_V`(%c9R>rd9y>unr)RLs45;`dg;(la+6GmXGMw7%ca$R-$w8+5EkMou~8z0Zrc9L|J&iq1APadGKjvTEd+;~NZ$V`VOxI<OTyj*2|s5W`U_u?a6v88A3&=Ez3qqVeiIEAcBa=WHvaa{`ARqukiqBDmH8PaMmaUYwbL{tNvgNL^H>QN)E(>9va_uy1S<T?oB6Ph^m(Z0eUjPHK$2PeApMJso<Ru1A-ylNo)0QI`V1DhO4I^i$y9zu41h>Q%iKTLaHBD!2aHLF1dGV60dFq$Q-je9n#stm0m!n#GrJBY9fcEgkiNsu^J8M^bMQ<zkWoR{=!y5RO(XrW)SMeRjfE!cc9{QJTVKg%VSQfUqI`w0+P1m{`;0n`gwJq?!s{`-J*pRU8hw4!w*d!23r^-=Jcpu`(nU$KcmQ`0EC@4M`r?Rem``{ks4Is<flHV@GvPwH$tmeS%mPDtn-!(2p{h>5XNvpq7Vi8=cYV-A)pz+wY#c5)=yD*38g%YmqZ!BYuih9m?%&N;G=an=p&mwi>!!70Gy5ilRQx6{~aELoTJUAi<+@Rr%c{xw3M`F}b+yvs1~1Wh7%6gMP71SOs!RvWFisg6hOt+2ew6<82zbGJ^bi0HRoXkK%EwCV3B98UIX>J3ZshM}mdiy8U^oGtjz&EvGX?pu2t*2dMJi-07Ra@Q({r84o6|hm>O?vImS}3xw}s67peP21tVGQ8)GlQp7cO3Zy_8yAFxFDqwyHPB$?zO&0ydT60s;qDn4LUX@YP)jt`<yfw35dVMLuisk?UItcEM7--vQUrgAZF-@k5;i~{5)dSXIrYAnufG5138E*x-Gtq&SBTx3hVEX{k3rUvc&R0@-iRecM*OH`a1FQ1I{+LOK<!;$xAU%^LQgImQzmaLUrK_szlnTVj*2HSoSgk_tOC&3VLES`H=>o%E@Q~*#w4!Z8itnwkNLqb&(rP=;-G=>|4ll9)SOvaO&@S86i{5*Ui5Yyi?X@P)tXiGQ7qTO!Y>M^If1^h{tiQv_(QpDJx2QkIq&t$4lst?mQXQfE>0z+X0?{&gI2__xPMt!@CshP(zEDF8w|?~-pT)Jq&IlA}p<&F1g^4HvEu-YoWt9B<waT;^x3}sC!vJJbTUXnvfh73VCPl7Q#H_V`dr^3N+~9C31raNk%^dKw7@9S1L;9_0A3ln>zKY9k8zsHz5(bGY;`FBs7peOPMC$+@3XL4&iedx9FYFc~V@H^-(jXIDV6Wjam+KK&4z9vCfzIv2xKL5430%kkik}!1B`}SX<&cWs-JU0A&AA_s_kAc!!UQQ(N=eGd?O0@Vun-Pvq^KML837mpq><4?jn4?9$d%W46FssnacQdeDyyS;QH5U<rA<Dvk7f?C!_r#C)SPn<CnxHL^=<Bq*z+h^ZJSGIt`YN)m&Bok&Z_0b>vHFAU7=5i6(vMcvJ{bQxFSv!3C$F7)rvMYHRG25qVhMQ($cm@tKiVTDVYqpWHJFNh32Be=>1f$ETT%Qiywq&+h4MdTA`6uCPNbwQu8{<qzV!xi$rF>_tT3xazaZ-<RYHDrxc_^El*o1rX-ScyNHJ53Q=?vlVzJK@$|)6bSAXIh}i&X=I48rl@U6Pn576BAwSFI^v9L$2^w;_+M>=ErrDf#hjPM(ws7<16HEWgYDwBMl~jpV>}i&H@iaB>B_wt}2N~Wne_#nw>!>2bYB>q2>gMj|Bb|%XXCuV>M46Im&LX+fbVhMTRoNGQVa-g!i-V6Mt*86sE9BFj<GRN&@jvZ_jXP*G8P_rXoNQ#M5~r0(7Oy<PmMyRHshHE55K(c{f2!IMSBhPHPP(znRIi%aeo7`{kkL!_mNOzhEw!x`UMMW{iX*L-2SuS_d3;8QTsL=N9j*^aYgHpN?!}Qp6)$HIUCPUDrDWJ=R=r^?IfhY<n&~XF@}wY999NTwgIKG~=_iqy85gY_e<Soaq7WD4HJ^mYnayOp)1~;TPWq0t`o~E&G|AC7Jf2-J5x;CM38EQ#ULB!XO!Dm05}B!z7@>0?P0^~-R+75d*LX9ENh)#kk~|?=1ziNH`tM>LBP!bLY88ny9TQbzmX0S9FHL1J`6xlDVf_>2rYe6;SiG{>>^Tj4#-nn5Aw5ctV=Fo`{woWdf6vP`Q&bvzsyL?cDlTKp6phuWy*?$JaMfW78|nyIHwo3YDKiSvDpO5lUyIkIo#t|vFGIAV2^l|AbqwyW`!#Gy^%EBpg{BwnNU*0$ylg6x;+80PL}k{?m#7ySns8Nkm57KirlfzOr6ZBPSaf+@HchdUlT0)=O(S|+`nn*^xMxX%lSP3oO<JXmYo*gGM6ajfi?uBCw34gnpO=C&n^&VPQki1vLoO2*u0>(VacqVrTCh}VaHrIq<i4zbsGg#TPidCoWbyt*sz@}ch)5zt4FND13=9N-AqS2moYv9eduKydOl%wxj{^k&6g-s#YM>$}LFCYYCaf5?fB_O5V6eae6Bxi?K>`I0C>R3?5pa+|0V$z@1R??f#34b-JUAdBB#0ay5DA?L@F39{ES0dv9L7Kdg9P0Ub3h6(U@%N$f(8i_1|~R&(7*)|7#tu(aIgjtG_Zic96$sJ5NO~a>cF6MfDnNhDi9nXv=k#%gKMD0qoDwX3LL1Qf(jnYFhhg{2QdH!4;WlvSRhORDBu8{n<Nh;V1WX~t8OUF*z=**h#oLJz@P#TB#58^3_t(@SPxDTR0MB;8Bho+5EDeGgJBbpLcuT=P=E#U<6waW4+;x#z;L!Y<%Zl*Q&AC0?O#|IQ;Mz`88nqqP=)asRb4e%yOl*#y(=gzeVo@^f!?TSza_V_V#URpxYo8zD<>}L-xsNNS1Fw{k!R9+iOj>oixga{+04R2Gsyf|XAr%S#44h897aQ-hMw{3N%fZ?(~2WL9j)+7b7v<MBypyXnM{bjs02>#%Et+M0FyKU3={~-0WnD!MtagQbq_Sb2b7(c2n)vs(SQ&v#bGG~A}O9hzycxw01yCD&<r2*ld~mIF|JwwOn{&-Sq(pbHFqV0#2bHd_;$$i{}5_E<w}S~>Rb7OC=+azzlm2AI2GQugI?n!M}^&6bgv7Ud6DN8jHowxX!MNST~BH=OBS$DttZNtSYx3fgVkDPL{;7E!<DP%Oh~+y@4d%9h*SAZ0Pb&nwnFG#_tbiG*Ug8dD?~{d!P;8+Y{YlKb^T>u#hZgrh}+Y6?Bz1Ori;#w1Wcj<=5n`AicV<0YoDx{8ODJES~4tiLwVhU*mY^=09Z7aAjcdQwsp~aV9_IpcL`1(ghg_h7>e+H!+}(E3kqZ?9u$ZmaWs~m6wD=av^SZ17)pHwAur)!N-Q`_+)f`WCqB!f3~&O5xF`sDH#8bWDjbHx&00YRl-CgnPifuxfn=ZwWEDPja^w!QilKYfyQx+FcWp|YQju<bq=WM<p`%V<6XAl3x_1E)3>*6@d&hVB1UDix=_86N6VXN8*@gCYStU5>yw}m5cVZ|t7{UxuBuSS?SJOdK+6Kisrc6x6z*r7Spyz<?reM%XEgWk7>SVZj!i3#$4awAv&jjWUd8J{{W}3L1=~&3bZwOu!TR<7BlnY=DR_*>7-l?(Vp|m@m7*iV($CCXf^moWNye4C7o|jfXL8*na>bY{a%SU=cHgJ{K5o|Laj6cX}ig00N9TU#l0E{^S;Wzj}o`KQgZ?QabNt0ygzdUY=8Ii^G<<y@}$VQ3HSgRO<h4iav__Z|-g$K2#ZV{L)^Oa{vmoQc7qsYD<T=gR3t?eu{MITU&ImiBtCqG`Sy-F9b24@p1?%{U8<bs)M0TX4WQgz0t=oz_nyc7;LQlXS9ia-I`Ld$3vH_Vd#TtO(}q4Hmsh<mF)lk^`zGCq3-q=ukz)-SK`fYR*JMwTkR5*T0_$XMTylgS-o$49eZO0?ji3Y#UY9Cs{frNQkms}Y-Jby8zCR<|@9VtvHdylaO5WMP;>65y_6ZXny7*(BCr3!8x(oHIwHON>>${w)81IyRmgedIkik5<EHg0OBT%WHGWR{D&PmAH}Jxm}{#L?aTraXSDk+6?zZoFX-?IEfCUaCOAGa^J1lIZZW6@WPjFd)KO0Wx^3es@XVk)W-HqE`w+QkrWdHWT!{YhRaxIKcH3%BiBr~Ne!xYeA#UBn(Z((o+a~wfc^3MW6k;<66a<Bim}?xQw9_`Cv}m^piwGyz^K_R#bSebUOZ%B7e6l1{Bn-p_Phw-qe|1-WA>4#cG0y7c79B_qaOKU5+N&RYXLQPo6dztQta<N`L!=@w~VX2DaDlw3*jL{;{?M4P^s^8uw>mNO0HJcMVk|Zg(Af6v;oC5fXvV|I(nV5gvH)8zt84%p#QM)hI%Pe4jiI(X`!K9xylm5X$G-sY_x{s49d53H<GT*0vm?_Tf&zDW!rRjQo&dvHP*|v8v{Cw|IlmZC>B?jjc>NQlalz7Y3lJd?V_Huvz7hKY;?>ogND?Gx;*@DP}+=+B+i?M4Ksm5l2YmZ&+S&J(5;YSTl*UP8(xr0*=x<>o~*%>o<f<>lO<#y|EIY0Pa^WNv*Or++_6d4W!>h+IUo_@C%#b7Pj#%snk!pl&uPXuvcaeZ*-&-7oWEMFpvE&anbjdNvaJFH+y#z0fV0S5w^VPCr6@w;1kf(~Y{4hVC|@N-EJ|2;Z|vlVCr>b~!iT?Gd_pFi%1PKyL#VVo?Vhx5eV9222k6cZG<Y?Wk~f`UX7(ydIP9_;(02&OvK>>bOSqs`Gi#b-w7yt19yd&(4P|AUzfH%};n1fIpnte6M({bKM1(M5<@lEfZ0#CNF5)(lnueoiBN_pB^6Tg7^X_NdYrKVB4Ltyed<$-4Li~&4bN22#xG8@Fg^{L6n|!%)f%*CJ@zrp;hr9|aa!F#Wt#l>nJ<+n~vy4cEJ)@Kn|G;T84zR$IS>k^7SX<b{UKNaVxh@r!0-vghQWB2bj#IRDo_m{PJYI4rOrZ>mtGS}FFmF<sIpzr>QpYv8&&RYFuWC|KqsoUh*qPO+hC9karbL&UAR<N(yx}0@WR)%3phdq9^j}|)x?++6HY+X=^s&ne2vuU!p7>l@jB)+v#j*bUe8R2rs^^pUSjo-^=HuGV0=kgQwiyU3bQej#WgaNpC$?6{Scc%e+agr{c7W_y+8n*3z|ZX3!Rx6VPPu6S)2_&SBEt9-6=mor#H3nsZKffd;ESZQ4D0cdrYvA7r?;@N1M^gX$teqkYD+ce=8aIzlo=mIBvRqcLk?0c<nk{nsW<^X4gr-r!O%VtJ5cLy(QA+%-FXYL-{;w`eHOo9<X(E%cy9fBg2pUI8Q06=Zf|v==QnN%vI-z}?4#qd$S9kc%WQzK@Jk$=xaC3~ZYP6Kz$+mI!ss2^E9~4<sLbl{w??u|Y((A>y2e*9(irM>2pS%;RfMSRODe05Xm&=FpzxHL5phI|rYfmOm->Gd`WuwQWM%Qhm@1wGjTxCO03(4jnczHB8R&$G=ANzdayW1(|Ga`fXE;QMRhC`)54c_1#$zGUY`}S@bkXyT<xmaY<W<)6f^>Ak$vT?Vvx`#t)=meBPSKrcwH9Pw76YmJ-W~ZlTIvKrY0CEkFJ~GBCfPBe*1Raq2G_U026H{Vz}VV!)Gy5qebL87tEGdHTzQcNMw!N~gMyf$!ljk~jNlEOdLQA$8}IVeB`{5U0)`3E?WsKet_d8hz@<7o6mye_wKP%Wv2|=fR`ne<io$tQOfx1wLE(RcAra>61hP&CX9Pv5v0^47TQyT2WNwktukZ;L2NQm;94v&%kUzHm&aMKzH@Eb%Cu>168>N2!epI8#EdGSmJOq)|D3&jEfkb&U=4Yg}T_Ssr64B~UPhyYMKCHE-FnCloA~JG1aM&Z70wVpHezsIcZyDtQv8?cWx0YMNS?1Sap6NJxhSB#uM&nU{m}po3-F$P1m*RfYi&oWJU<R9!6-ikHv$73TBSuc7o24-M#BE`h103u*{-zgURMUZAw|xpYjqL61oxoj#a7A@!$w;BsDO;fd+W7DFJDe;}Rxs>S2bb!<oprCqdC2lXVFjPrQLz_N|Et<S+!2Nv5`70GYAoHSPbA3RpOxqNeP$+Uhd%!pMI~!A&_je$F8L8dp+U<yi$PfNY89bkzLB`&Shsgx6ul7VP&ELxqYI?cEcvRTLgL+qDqq3Hd1n2k7Eq|8+%!e{JXeZ?JVzEW)b^zrWyzH=x%3;n6ZM>6H3E*5#1`M<QbD-eqU(;Ov{iy2l+u+|QLaXI_oLxPR%JH12}Dw6`dOS=Y20wW*HK#?dRlXl6@amz6G!)r`^D@62gfm0kpC}$0GAHBv=mmN)orifMbGJc;$w?_lpH*>4t~b@TMveH1wb%Nl0``F65{?0;S9w_u|21tr79GS&7Z3q<OaKE9}PmBQ&bZr%)Y}q%}vo~7#&1Bs5Lep$@xTx_2bn!ekk@Zest=D47d_W)<7*lEAQ~!=SjJqJ}FkBO(fgU;*tRdIIYQnbVp#+iO-s%05Vyx;RTq@M)Lh4S|!H-s$>X_Yku|<wLSB6*0t`5M&)aC1qohH6G;sO%6cYg;CCXAMMsogT0sAJ*ruj@Rm+>dq`soPtoGbtaPJxZi>3VJ`XtI?w%-CoIJUDiFpvWOrHAGvX|a?<LVR2+Igv>rgOyY(NaWM)j`@(A3<NYt-U{(zr(-m}<DA=0>M3Kp2RTyUzG4zVxBY{%U^mfwP=FN=1A3j13|AZWeV1Jc3QIY7@Cgg4P!;81vBhh>jdLvD-2E8<o4q>n1*0_xmDsDdYWL2oJaClg71_LpiooiHq@?2YZ~HQMoK|9>=%Gjf1Px^9Vj`wN2SG9TLFcbX2sx3i6&i?&M(p&%)hPzxAQlZmsEd7XeS!BkiVMT(<`9dSAOOar1HY}Jp9rn}g$4*345$B88@TPBn5_5Tw7T7v;%j)k60Sqcu0S?RK8zh)+w(#a{8hR{HB=0Vb)igmYS?P%!7b$c8Do%Uh^(6jFH~)gjirq^<fh}A*Uub%*0u|YAYWMh%MSUIqz;0dhvE{%z6~G=E6A>YplForp`LNGdX$dsQ>zSvVHmgMB~Y(3C0vncT|w$B(nLZG42)DJ<!f7@Kp0JWFW%tyQpm(8tPqT69Du?pG>HcqLMIcn^nE`oNZYC;QX3pt$YJbR-2GJ%3Fe`wGrBiUHZ{)|J_3HFuxqKtTFs|%3fH<{;_4wYtzWc3hO{iT_RIcZaLIPs9HdywJL+z}kFabJp5HV^)v>%tz@ReML;w_!2xC!7x5_5@tPfMtD6p#n5{znGkuw?uTB*E{z|J!Ad7|h$V~3^!QTbwo2I{V351J|Ml+4N+?61;`5%u@!5Diq?(}94H&OF%1)fZC}9*}wL-V-+v1#GTR+ZqIMxhNg`;HeEiO|RCVBCTGKW{0iM9gzegDg}b1ZB}5ITR7c5>?HN3M_{FktKecYE&$C@gBSZ+VtF^mKhB^*x_@_FKflms!9>$Eqrb?u1KT-D=?8X~HzD;N??9Qjage|(_}f6fT*~RsnAFQQjtXT^O?nThG`@N$c<_cwj&TGe$5yG@Ls4;?IK2VVz>=!wKu?9ciOdW%0T4T649BYe@M}i5jTYWh?LuA^Q-z};Fyd%*&DO2vqY(Y;&H?F_>E?AtXpl}CM@CX#DBD5Wq<^$AZSt)H4!`)G-@EFY6p}|5LK5!<J#-(`1c}JLlV>jrOR}z~3>*S8z@G#pk7@0jz0A0o`WCLxSq5+^nEDqO6|}z-0nfzL3`ihb;Ek58>1$H5DY&EeC0%&|eEGE8@Y0EKS;O4!57bp_c5j-6@+i6!0BDnS;6r)vD$;oFezR)SmJSL!Xc^ZPs1O1s7l7zCX5WKTmLKajMcjiLl`lgImB&*=$D+@2Z@(MORbC=!t+{_u02&G0jmqyxGQrl5y!=Y+IYyk3Jc`H+gyhkvfJ^o|8fh8>Me4nyfgBSH`6OB8K`7`c!*R%+dA#KxA5U$@l}*FZI#%iuMtGP04&%+>D)Cw`Do8757Wd`11xvJhh{_+J8glNk-`_RYU^LCCca0Yw3LeqkE_$j;&8Umznxi_4@(kU{Gak3gSTTR3x+cJ+%(l@GNIO43fV#lR#Y6|}$7|Mn;<=i$NG}}#!T1*rR{zH7^OUU^AJwd%^0vC6Cm*%nhX<L{nDr#gN>!hVaKFzF>{PX@36b8IJ^-9O1DMI&c}Du|#X#l5VBrHyE>WLuux@fKi>1kIR+xUB3qPvaW7hvqn~QvdsWV)T@Z38FoIol;Gf?>*rO*3Y9?yAQdNY0D&c_A(8s3=krqaa`vjBjhGczSEc(tGP-Ck*=m;QECcx@rWK_1mOo#K$oNznIgPJt(=LSKZE{>&z%W>zbXaCtUhz=u`PfFoBiBjT?Sj&6}oUqATXXn$cbY2|#@-UdC9#V?zwQC`%_tJWrB8E95myVr4zGqocQg7oxW?cek@ZdJdGqY5b#1YJT(nD!EQhS9IpF5G}JQBz>s5}LDWq#1~E4c&{LKzC?<8~D8gFyfn5BqdM<7$<TinykJ}$iMT|L-Vdki>dt+rlegmket8?fA9%j+)-Qsb|0a{07(=G@29G~I48BSvc@jG_srp-{(c})h4P$mAX6WJ_f{axd?gol1hH}KA}yH3?#<AwAx%8jC;0{PF=H;hNs(oLK~12TcxxoPJdx<MNr1fY#=ktBk|A+%j+Q_k+=zb{ny?|o*Gdrmw3q%gY{mx|*CR2S<c@y9=NMVobS?*e@;iP#fmT4qYM~UyCXYdDM7n^nxg+^?`Cow(nT6~1;jq9K48Wq2wbLg?{d>unQ8>CfeB}gtuVg-S_>a10VS*T4Xu`uF)$u*hynze4KkN$BUZ`lP!E>m={8RRvR%z9EeEdecs%5V}zPcCbJ|Ide<SsKe0IP%XqPTj5uQ!hKk2ZVxH1L;?u}YY%e!=z(dNz?>X;N*qzzRr7xZ6FDksu7uBM8u#P!>dm`T7j?76Mo{vav?~n3Ner1qrZkM@(yMAF@vuTn6@HNvswwUYj0t^H>ESY8IDTGc|z-j-IL<thQWmNLat;nfMx;&DtQWT+#oXVyP<;3+QMolyHG=M$_?B5>4KtJubu49JPU`4kTHDzpn!bLa~jB*kbqWy8CQU*BTz+6S=BlfBPnbw`-939KcM<zS7ebsWi0soRR44R!Em@GGSk$@IKlTiT%}7x-SLmPVA(_+@!w%72ecMyOH+#)eiaS%2f{!c2Qttub2v!-X$fdL?e~|^19?}c3@X0I$H|nz0eDVl*((c;suB&J0;gPLpLFhMVS6-EKscWEe`Dx9k<vsYYn}x%0Ja5EeD&)8;R3HBL!mu@Jhi3C~NUK;Xeg@m_}ex(BDm6xz4*59{?mGF$YT$xL0R>EuU(n7;^|%%mIc?2$cDcK(KU$F56*<5r}{k9wFR|4q#OY!2+PBP2>;rI~2d1(vX7mWKAusb5EAMd(Vn{*w3S>#)?PqyNQmGY~g%o$$ylIsBWzy^n3v+bcAKtnrEDxSOdELm@P&CPvdm_uj_c<cLkv8+CQWY^&0`wM8kd~Zrk>Uwi5QSKV86&HRdAv3lPONGsJO5gVrsjlu4$fFJ;<$)j-On|I6z`2$llj0>J{VCkq-T1kk+<9X@v_-Q@idcm23M=i5(4jTWRE6};%rkews<zHc|RbBx{)CQQ$zJGYbUQ|t$)X6Ghm86)fm<pihq^1mancgMTkJs8^rVRRGR&Za*)=O*V8Fo;Cn^C+2F@|&Q1h(K8he;K=VD$T;%`^VV&przNPmW9!n$K;BxwsC2<rrJisYcblefbZYZy~c&l&@b=Zk8IF98W}ZvI?nO)T^JWm%kD73cc;p@FY4Mru1!;pu5F-K*hf?~piuqFY4}$<eP}S%fIi;c;{{2*CxEu2J9OSwLt{0O1*WZ8c9A8vDx|8~?auD6p+D)Go#4|*d@-IZCqIp#_j`tFi6lR7e~<s&!Pm@KO0MD3J#-G8M?64Ch>YbrC&y!V)5q?go(kOQ?Y}=}jxNrOikvupY=r$7_`OT$KK?%#U0YwCp!@FY*hxOuE;{VMOmI&ZSPl>tI6y$ipfUj=A@UQN%;_ZfZ33PeWNcIUAAE>h@aBf4t`XIZwlX<)=2dt7zG3$TAEy_Y-vl9a#}fXN5AywAWNa=}`6Ee2C|ictSbXp$ze|VCt`8xM%|Xj!jb1kM-VMnA9hpD6OMfRha_o-m_@YPdo*FiM3mHCVUsmYc>AUUhug59zpsK2>dea3ZHvS#s4UUD-A}tsT96aLCNJlCx&rxWcLc=Cp5KWGSGz!zx1e@e1W&HSHGh~<Yc~1OEmXF7pzjT8lDP@188S8=Veros({UaGmK1Ueeon5nqE`s8A&P^?Z(z%ST5iquc?PinE&?eD<LgLY9?{@Ye!}wZ0WJ~idGJr^jdF*3}qa%HJ&I#We7NQo9_cps9b3q#3My-mP8D^!^Y*jTYj;^Xaw&UMD4h<+AuBL6lVV5Z>f&~;N@NR^)ptBtel6Mnt4dYyB*mVI_6-!<zLD0mqI2FA}nacZlQLS(&6u%g!a#bS6S$4T*Td^5hB55)%s%ooQWin5NQjt{Xv?>#e3kc_eF?Wfrb!J`YYA9&xPXJ91=~5(79Ty!PYw3`5>{cL@mNDm)7ZGCju^F9JjYK<GN2Y@{(&TWol5JTPtzj0%!Ub!tG%>+ABohrVY%`opOiWxL7F%1{N!e}5ThcC?YB7?<;jERZq)M||Nh&tcWF#3@VHr-VS}T*;2JP4@!y3%l5~V^VvlNM19M*DBbXtPElW=r+x5F5u&R$SF9cpI-iskk*Vww^TB;<oI?Sxrg)P&lo*nlnKunW2bgK;!oH=Y^Va}Dx)ARjnn2mJ8t7rn3so=`14kO(G&gM$MCfGYHOZX{w=U;#2sXwv(uuQlf4^XNenKK9JpZzz?JQgZ7YKa61zv1AQlAeop9iUiGBLD5m^q3=Z?Y~&$=0cE)^%CZ|BGd2dj7Om?-JXlf<6uHFoHOaTtK-#J~H*BF*th46Wxw)X;GLULfSWi+AKnnmt3;;0z%fViNp#jEotCHt~bwHsgg$&wtT^HoKo*Chw5T?RyDq||uC<^Gw$k5PORn@oFrCl0jl|s#m&H+|qA2?ov93Chj1R%lzW2voRY94z?fN<~*5fjDy-XIV%0Cd7o77b*f&hZbwR7xO{#{>s(pnx(EZap(-yN&4XX1Rkgmttnx*Il>wE%HDi_@0a0lk?Ws`(DR)*H8w8L6MQs9@%3AU671}%*}cz44w`A;(T0_;~&~Ecv~x6qvot&&H%VgqbMTi{1?Ba)T!S^#dv$m|A+7GBv<~Mc%S=9$k9RP`rU&Ox_j9z<@3qkB-<x;Q*7wcrx)FW4sv9F`6Pr7x!GjO^q%{|ch0UK-{Z??cMod5`vn}%hCRyGn%4zsx=St>BF=^An$a^rc3JuaPLwm5<l30JPZW7e{?M#2VkD>eXlOhdQ)PpGgJLX{Q<<3gE0D5}4fIL{qLn!%Q)3`V(kL5#7P_k(nYwNI-bo;6^3y~i)(kQ|Ndtq;J{>alJz3c{atpF(G`j1iomzrlfi069dP_kN=4q9kU$AIAszJ4e!Av+&>cN(*i6yb71+!FailXv0wicDFeO31<`?&g~42crw5Kj0R6iLrZ^dIt5Cs0rPo>3Y0B+6uyuXVqLE^*OHZ>}RZBcU>o_HPq&?5B<-eGW;~`enBqU$1l$ZmAh1A!O{|%(8$IyXjx2W+>swV*imp%oB6!mNDqEr7~;*DSPwev6zJnvoaPi7xXRcWxXw1idMp9&QiHcd7G6(Qq^xc$}FL@PlvP2F|yDgd31O*JFJ~VuCZxB_EWN$-(EP&Ne$MUR!7IAE|;01LIrjWnpU7jxj-2SCLy64+dC)gUS20P$D<dAV@u$KbGdwTa6pW+v0&^v_@`D+hneGK^3-z~Vwjta#oT;A?fu1eX81budM0LJEDj*0!WNMT(1UYhv6xfYx{Fc?Ppy&+6HSI@HLA?M91hd4OWeMi!8mJ4*W_IG@?Y3EA`a!477+!9ley7hS+(%wX_^=W&}>{>KscAqT;<5lB=IpxA17(veRGm;@CKPu5_Zf@Bo)&%jMM;a8irvid~?SnlD=bA)L@Y+X}ahPrTeX3#(Z2X_3-ReRW&J!s+9dfkcgs8sjc=<-gkC7)@(T0Ia3I-NkJKyjGdAsK_F%^3~gQvYbA)Y6&8tUSx8!4XREr}aM22-veG4&Xbz_}5?`%yRV1ESX+!2B(VWSdldqi^B&Y-lyDCYSz$`2#v5LY$A;vhBilo!QLV?1B2@xb(Y48Ch;6MqUUkJ7V9uPr;ECnEt{lL5;9$h}DfDFO&ILd$UCI}hvAh>|X1N}`74;d8c+QGvE=-wSZ;ys8N_^4=D7!V%+J>UrV;LyQDSs<K?5K0IKP5~CM09!)1!wzh8R3N?`Ji<-!0ZNA{!YcrGnkEMsA3V%cX*A3t;XT=bV+hFqfSm$3Lb_xJW(Yv(;9<~!2Npm9%m_#j;Rrz9_D2WVKx8M6v~K`{fsNl1knaH<@pFm!ZRTPaYECkjq?>I((Tftl=J!M>PrH=G?6(<N9-CG{s>;%BfGCf4i=0bjcY`uJZwy9SIE@X7Q?r;vQ)*AP$1J38%z`y2v@c>BtVYppOIdHsY7uL-2<v^D&nh*EXPc%%wZTR>Oh4DyPpzA!kq8E<Nl37Tp_q<<jl^7p5l-&`@3Q^f7di)Y9sq#}v}blIl}f8vyTQ2Z?uQ3wM$jm&?ng^?s0%bRK%2?T%R_luWT8wDuHB0=ATqJeMc6SGgNJW=&hPtK$-8smKJ3JEef)>~j-k3SiLFUB%KFEBY&hgm?qGo2VzkitgdjXb=F3S26P^p-45@?qCzr3){Y~HyRZw6KC@3HR1qGl0q8o`o(``22oX2Jk-?>%!9VNLlGf(C{VuAWSxA5ID`;(}b7<wuwD$XD``H=Q>-esGn24nm4zx(&zlQ;Qlw}zZ#qPa=0-zAm(aYD5Ue96_B6Czm~bCm2`xba;-*L1q)aW@4okj5K0?76#5VM2zV2`ww63{gDD)KC;!WO#bM`Fw(Au>mFE9jkPfU!+VGD#QkDio_jCWu?ilx%OcD4=bLkX;Q&f!PgopM|O~$IQ5{*<x)-e46>FC777lFeyy2>rbsMMdf7>iEn^Av4pPp?vz1EaeNLD%$GNd&ItxwxeL9@^u^*Q?tL@3<a-n2E7&H;FiBb)Wb9pv4pOG=SUR(}#ZgM~k192V!rF5vY_n9&iPz2*Z03aTai30+8I2=tv9L?i>#G%KOjg7?#B$b#v1w<6hAfkvP1{eT<fk40j0M23%R~v)S-8r5Wp0V}*d7pY1=10dIfmQdUt#j)$xXN)Oo_}p8smQX<BCJcXmI-N@3<P|-e41u7(PkLiP)ga3NV4m81dNDs-xqXeZ1N(G?C<j-u2gxkL~CU5m?k<U>TmruP;(=lr0_It4KU05z&VM<D_wd5b~%gf^a%TtlL9&(osZaHa|zTO6QL?*+rN&9W03RDeXvFoMGY32xHOU6>S8l#jQcbCgbDlLl9eQK|64M(4DG9BD&6IU-4lhtFhQA%-KNY90_FtCsf{4{zGL9`yJ^>(8J|hmqVnQ_$xVTA&QlPZifBbRm^r_Qbf9|KgG)&7{bTh<>M_7DNlfXqj%mBHGHOcS4P{<;`WAnz|B00}wSak9KO&^UeECp9>xD4V)T^t`y`d)Y?4H5VE4p6Yv2&3qATjOt2MqugIOlk8%mEYdoSt@&U&I{k_qc7Q9DtT*)2bNS#bgL5&N8Hk*`wW!hFoZ90Je}t$Eb-Uaz8S?Jgvm>i+LP!Fzr?oosn|XTvwd3UPRaA(p_?ca}Nm}23GPH<8(@v;Im4b%a2d1ioJo%+;zJ`@M$tn?7M8%9Wkq-w$r}P2hG+sBkO`L=pf(r%s<0I=?44CvG#GBOyd=Db153a^@blBlf!NSv+jq2FpgUpW9K)_9b}TZ?+Q4L*R7CPC|mIkOAJPu@;=vjp@1mG*qVm92;ADd8XZhA+95*_jHf3K>w-gRYg)fMdVRKHk@L!?3@}&d>G?n*!R05aRODR~P!rt<XJG2UhGMssqi~q4xeU%TYTHxPfpZ)~!?-OHIjMmR3DJ1#GCo$Rfxi%;L)A$Vd+bnB6~qOAfB3gc$T<jt2NV*lAi~cvc9n8#xc1n2+WZO(OXN?ziC+<i*ca?tVzWGLWP0;__3rL(7T62Tj#vlrnfeO*NJuAdJ?k}gZldJi{GEMv^Mb`|IKbsC)At+gUQIR6C;QR6!J^}5h>5WGD7+HusF$@=T%Rsw*m@hyeTU=-_^hI&i}oU{2F!<P-;L8@X7${hyF~tm7f(b|;A8f`gmuZ`7%jp(C;o?5khdVQ>yxU@k<;?k^R|Xgp6(eITj1s6*b-Ajet|sLomitS(1{AY341Z@BxBvq0VU$x9_ql>3&XsRua*mFLI!tKj_-#;3+jN0eej+^9xeR0igO&`vjn;<4t2|N0B)dg>L^)iBIz%z4|2?zJYNC!U<brIq9ScNP3ZIaoLjaiFi*3{QJWGF5Keu*Nh2AaVwk^$cj3SLa~0|l9RLLw?;MIsjn;}9;z8sYpd1>Ubui^H;EOv~Xsv`ft05~Pk5QFS{tGs7WjUxs=i2dCyxm5G&sWA5s(jNIBQ|O@T;KCbYTLkpILJ9H^l1^@Q=dwvNQ1}!kNK4*GW6%al?wo}s2`(HBxSgUN-lR*VuKwPfzrXq_C}^x2i3{)Lh)XQKPiZbqS~H1Q0)+xW5kmW>0)1IVn#C8XkiFcJIvBQ>B|rOH||392YXR{cS;qdnZmn1VwQ%b%XI<xZ3roCwC+*^zcdNC?DL;~-hJ9sOJ=Dc2NY0N&*ClskeIYJK%p@2lK86y0;<Kk-Vn<sKXg_gcJM-?(-s!@c|xgU9?Wzi89;WcneLLWiAIpLz5bX&1B8eLX-c4^c)W_{Hw=nP2m=i;<D@?*9HMUY5MMjUiaZh)w>Kd)w2mr_;91vmH;|o=CR!{)YUXV=131$Dd-VfUbtp^W)5zg&05wZ>gU6cDMt`lTtYOfpAag{%aGm75nSMYk98Zli4>;5kj7Fk^$byB6%Cc&5_bz&c?@Bc`lraRWc^`_!FN$Z7i3Z``@m9_&nq8yNGWdh+u?D{n{|&Mtt`2D+w<J&X=%u?71o~1fDZg387D3I!i`{uM71fGMgk%zmPKOxzRX-^CtgHW$boJGgH-$|{ARR8PAo+@@ig@~Dla_$~k0nIxc5I4k0H_hw-KhC^Y|O(u$w_QmOrv?YG@#w`?#`8UJnvq%orG=|?}UZT?7-(dxO*&8GhL6j;w8Z<q@zA3)h~GeIX&NTF(DQpyxLDi%mD-SF_$SShl<LageF{&E~xXI6_Y~*(q|_#BdUg9Mu;wh<b`0Q7C`=V+zu-m{$O#5Fq*ItIKcG0r%KejUh7eUlz*KxkAg1RE@611g~LuHyBcCT870rFaEV-)nd8t6iYPnM49Eu?x{2XqIHW}Ekx>;%Of#Z&fT$J2d%V>SEwNmnujCx@EFs4WDsra_G*MMYmqV|;*hV#7m|2!YUg@FpF=&Ujl|F1|m#o|3n7!%zF1iOmN(O4->_XX8Hj<xW9$pED{=i8cfm|uDO6<Tp;<RZgIL|MngY4mc0o5#kW47r+fd<vUrr#=-ob{D$jk1vq0xEp;H%3wNn|HK^k2tSy=WxL0`mBfB6^dD@+l&=2(8h>e9o+oO;XodkYX-)Kc-I;h{xII&ICLSs^&!%L0*(6m`R+`Sg7uoe-+$#iUAIypY_@ArFukmxW<nByPNcUJ=Qs|Rc7)KU{ZOVzc+$vCH*QLH3FJIDptkh$dLxvWluh2l_4T2nCMfv8lY~~u=4;o^IJGX4)ZY;x+%P;~Txa?osG`d68(wRvA8`RB;+eaH+kC4gA}!WWrk#a7V$LioZc&ClcJoJKBV0fB0Z?j02o3=XQNe}&seI@CX${L+M2a2Zj<srTAxuFlP1igW2}yR*?+txzPQ=v1i%NCu(w7@%-V~V!l^Ed;<6yUS*LQlEi~Lh2IVRZ1jW+Vep977cHjPDd`&qJ;gdlj?{0LWN)<(VMHo(a6@{|{hQ!$Ht|6v{->>Eyj*ha%&uk46sIQf<nv;&aF$#b|mcSLgld5H7=$6mq|NC|(cL1&N`0%@CO%Ge{WAVwq@|LkXYcW8%IUT$gVAz@25HN@%KvSB-Py6f|q759<jBwnfb?bW18mxt{#TA4pF{YEx3cf+2EBRO@&ij*f5%{@F%sqnCzxW+TsnvyCeL(b_XdEN5AkLgG%1an?1&MhvaE(5tzh?%-v3jM2|`n?omzJ3XZD>`4#C>Y$DjHDt`-|G$_FFNdquLNDK)_rNW%b}|kK#>%(XLTJJ-Tk|V^Q%^*jtZ&sJ!n7-a%|6MHmF;^J1^qcu6c5HD}UhDdM;J^`8lZ1ZstXLjM8mHa5D@kLhL}~5|9hN+uMbznvW$Mgb!Pd%%DvSfROWf%F;Q#<2foHdG&X-bWlB^b+`$TNaa}N8Z(0v*g`XwmCFTiNnVG@L9{aaHM$U?H9?U<3&0!O$H)vt^hr)T;86Z)K;<(W5kO)IkSUVbV|l5mMA}RG$}B?fQr4Ws-^yQak57-^Bc3YY$vA)3DCQN^`dMhdcFre_>!1!>!jh$`lR}(9j;7CA#byf#7jdD}i-MH(y4Ms(zGuWI`&F448YDCAX&sZ97-@E{9trh_;#IhHmo1C2Rj2ce_tt^HV=pLew_zIzy1DRjgs$XyLv$N^GSgLYxW`dn%1bL$c^IoWZ4KZEWcnGitYPJkswMlBW8T7ukSwSO(>d?EK1F1o(agUoiM%rLFM>`@6sr1!X-CpPad+Q^^kvkz55hw2j0Y}qQ@Ot;+!rD60LwC7t0)&IO5yJnCgT-hfWgG^5e2yj*Or~^`LX;5&UjrIc1N^xmBn+GK=!p?1sT$fwByitHcBdYsCobgWkKApY<Py6TVG?Qb|0CdrUK$gA4c87L=(7kF9!<n5|A*(LS3780Gj!DbN^nPj>)h*-*l{Tba`P*<L{WPk&Macyv3P^IwpDqewTFOYl56b2n*Z7;Kgi{wwbW``Ye=8t+c1kUQ<ha2d5?I656B;T0)PH;vv-rjf(V4o;{HhX)B12!sqELRm_VZSjFr%U<!0jO$AAjqWHpQ5U#zYe+1>1S(Hh*Q|#urqCB83UcTwW+&%SF=BB1?(CN;-I791xf*K1eEl2)*;XX-#-)Y<}vlm7|TcacVtuV>Cw?el=G#C_eNG+mO)xERi$Js6Do$l1H(Ha_C@#$wCeW~9FM=CzHH6AKHRQUk{@jMogXEC7m54TU-6jC&7oB6u{Kl*OVNm{>$N27hQyoWOg$Ww`<Sq`ySKYQ!-x)f*4;23MZQ+$a2xm^Z#SOf8#8eqnFU~@4@qb5Ko7f6A)u`jLp2MKE;ZPv^Sf`TJq$qzcUDF8oJ7@aaOD~Chd7i%d78E(;tVy2>ljvxrypW&1**hTL+m))~3M^%D_)#Uv1w%XbLhzW#@OUr!mR=yzVpuN}v(XqLH`o7jK$P8*=)>m2XC<iM|_qtyL;EZFup#-T(3d~!R2)nu7padE=d<6Yo0MG8&#jngTs|e(lrU+_Qt4%17%B=_ErY~7S?jx&fv_PwYdLI!@CwT(#qO;rJ8FhOJM;d)p^L0LJs|=-(o>KI%3?R5yHGs8=Xy9jX>F198cMi$<NnGT&zzEk%*p)@eAasM_u#XxEEEBPzOM-6sL(72%64f01929tlljU>1ZUWfZUP|Vp=r`?>Sd~_2>D1?&NHt7WPo7SYoqm$8-Z*Zz#C9PVR5W!**CB#k&9m{_HQm>}?4DZYI%)QYO57eIo`d<{pFVA7O>zaR;P7BXh!p`H$c6gl^U?InhOOJ?qv6vMxY!O73DfT7XJaaMq5J}6<5g?FNh_=e?R>G}*+C@Gk!k|M6<cF=$szFJexIL`2?IwE&^WyP?8z68{|e;!VKKDGL7JZomAA-%cJGJ1V3hZZZRw8*!qI2Q4Gu9vssihaPyQ%x1}dhQ-%rucZ-{V<aR{s)&8tbCr}weSJ!A!Ay8B|j(rC&mDmm>$)O9SjZfVR`i~7=BK{q8-Fn#`CC7>~;6-xzT=L-b-ZC9{8R7~AsBfcQkPzpm-&CZl<$I8&hRlb^!hHx)fd7_bG-;4S=stPkd$<nogt1jvCc%)P59O4c(InzbDU4iYq>S~Lh_8mZSTC*yQ0AOx^XI^h$0%z7txCF{j;L#Rts!3st7UuP;E<i*Ekpt;nh8k4oDV)TO2+Y-oDH5#(&RD&KcWlA%gMS_k?E_T}I)`_h-z95aE&`)qOAq{;9l?G)*h&U`8<UJbbv$ePKowF9K<4Ol`B({#7?)s*u5YL$@~H(=J3&b~>D%#Fq_CPEy)j37n8UO?w<4h}LEB_y)#@0$)ud3@pa%ER@(A}g_*S&2j1_mqqNcy3jsgYB5ga0}FEoyqrS0YR`$MghxIN2tuY++n;eMSq4+gXt9+w;K>URY8h;%u1y$Yi8BFP^bkLyC6>`K7}GRlgw<Y9jAg110~MOW!Ba4n$~+k$@NJ#>3>jh{)Tax9t0sTC+|0196bGNN?b#}v80!ABG-;NB)@aN7MUV+f&?AzG{VT7>WfY*BKIN$Aw2H+C|%fj<yj!Gc8JdO64mIvZo*&vvfvD@O$QVy)|9*e`oPO_)dzXm?4SoZsCPm?G8tdiFe>_%(VDtu!9jQN#)Py1u(19PjDC9}HaVzDO?K$|vamS=E>Tk7;Goy3})a(E?W8zr{MBd{mq|bO$zZcN57zokz#fy8vZ^KJ4l_S#y73x&@1eqZC!V>G3V!s8iLk<<k~&v9~F8lRYHY_Q|eX=7VsqUj%6YL+zbj&PC@&Eo_riXK!osN_Kf|BDpd~PQva=Vt4WU0-5QwTs7m01vsE#QN@Bni{Vb=k{Ot9MtpcP)|6F?r++l~#lDNBzB2f1vjkV6AdrMo%%xT}d0#PoW@)HV06{(|(AsK_3wP&i$7IrwWu9<k&Q)~9UGSH8LwLtc4=;o!gxioD`S$S&OPIaIH6O7s<@~_=tB%|OrbK~q^Rio2C9%nBH!dPFSgkLp1=(9jegXtZUM%xa_K%OW@gI%NzfcjJC+q9=GRskh8Q>t!MFc2v5X$US>qq}!P|?d17tSYJeYpcDru7;M1;gZc+vaC7k`pu%p8esi^)WoEI0V%Or1{~HyR6ngK^w7Z@@(7GZ5*dfq_)KFAy6!ht*#~n;F|(Lw@&awwYlEw0y;(@JiTG<p61cc?m?okAE{T*f|ghdUPd1~v$$-T;+=O9n_BRp;f~%qnd&r*5uG_^ahrC#y;TcbEKA~XbLYsh3v#Xjqova3>Rd`|5{piUi$gc9+^pi`aQ<1>S`uY&9hFS9Y|206{G3nLsW*NzxhstLn2w;XU32WXf)$j)_I1l9QfzxN69Q&wS2tpW>-~$Y@mqZu%jDvSf-p@adpil4XtPw3ypO)RnJKH93q#{T2b)@J99slL`ZuK6VZPNhV3uaGRzXpOxK3KN4H&qUUpGs(u;q~~?DtK0Cavu)IvE*i=ltaA$4BF)p~I3@Nw{U$)oUbC&c5z?_`!ET#Y&&>Q{2hn=p1+OK$sK*L1Ig^JSL3Nle_Z#kl1U|z}oC;-%|=<Lo<a`FTk(N(!^@m5w%i4uUt#-j5`D_z{;<HUj#|boTOoM7ODl6K8h7*UcUDrn)GV|WsKkq&2f1l>TM-=B+io$g@_kZbarU+=-Si`M)gYatsOnkYo?-lHao^|y!<&w8nD?8X<E3C2Ryl0x*Qg<tz3DnU;`Z+hR6vgbR7-{lnT&+(E%NSuSrj3EnQ;Roq{AZZTX#$SczY{gL}d3;1=gNN(ZsR$$)avxq?JH7bc6fECnd2P9=gLVGZf9QX*LDG?(l=NAk6sn%`Gd@hjHRE$J;su_Um%)TGO`Vy1C)^Old1crg<3A&<^29+Rt%iGvIy3~k3XUPZdGNfYg)^G(Rd?EZHIZDRZDHV#$@Xfksb*ysop*bOz=<r+=U^ad!=W^i6;iSo8l|2>w#0w#exDuOg_yJ>Vu%cB^w_n<6qT{tTf@V&UG5VX&u^|_}Kaa_?@JD4?xf3v^oD=UA2^X>Gd&Q*8o61LtV0cdI&me2rddO6D~`awZ!fV46233-3b1w#elIbY(wI2V2BGeBjD^$82MJMBg8kh0rz*u+t`cQf`{M4Td&s%VC6>%R$C4>r=RRiasK&oG?KxDYXG7GbS3FEjoO=3dgWf_bfFdyK$vlm6(6rXvWg&jwjPEGMCJ>#xt0560s{D;oQ2^L|+PIpYpp*`zbKYH>A#o7bsPOq}XTE(_)2Mgv@O*@#JsZCa0jV4zj=jpmxeTO-ekf6P!W8-FOL$09kumdFf865WMwBU=aH-deDzdQ`RWokU?RC~0Y5g_T3F6QEyj`wdqsVl5m58A|kx=JZ;kgtQ&>`&rsE$bO}Ix*?it;v(;IS1TV1h_%)|V{h=IJ<*^s4?lNOus!-4R@gPqHk-{7!P0Qy0s8)r91GGm&HJ)GIzl@eVSC&Jk4)}kvp(91D~nWr5XoXs@A(u{ETrjc79srzwgsk#Ip&{vnsnY1D-1)gC_J$5@PV;SzQEOoFk6DRj8{gDabYb5xiteycgpp9KUI^phSV%d+J8A8v|3kO+;RYomg%e}SoRjHZ!G5pAp*F4Y(BIMqZ~5OieHUS+>^e2hoJF2T;s<|&*;E}Qly+-b`Ewn1;G!u07C^Xotg`UPVpMa(EA|hh5b|vx`xWbuzzHq($QKCK=ur8MR;1xM^B`YqWrnSAh$o|o_^FutBjRr6x%{G8@#BbdRJ0|KNMDUOyp2r7!t=?7*ma)Fhd+&u`UwLHfNbNu}l1I)==y|j-qNL)Z0&1+r=8%_PxF&U`?EcHi@%RF_*m)6iQU&H$>NW@#`aa8S1(%7`$$U#JIk|iCqu_jWy{>n9J8csTKl?VmehEj@nw9zfBoI7qs=GMlMxXFv+ey9OQV}TS9D*RIP>wvePorR&m}GJ@#<uugw$o+8kA!U)l>P!SlwZ%m?FPv3}-k6m1JaE{&UyYoN-72+@aHZabMwNBsKZfe5a(c)${=6?yoKInWN4ga=2|Ry8=i7N32DkiTH^n3YEj6(+VLyu&3@%X7P1QDbWe6T>oz)e9dXGtVp~pK+XMb_)7YQC_lg`>pwOjgYJ&*vydBo!7B^9Dz@4l?1ohrV8PhG!MSaCv){Vo2qZWHa>)+H>OQwZC>7(AU47u7ihs7lg&lOc<Y!-x>%CcIwmTFi0Q2u^ad0ghj!u6_O8-!?m>sK*)h?0dTqv2<`^n|Na9f(c8oa|S^<A1h0A<YRmYB&n{AB>8Utbf3o2Ewycq3><WvIiR8^yhVD<CfwASeB!o(}jI1n?m>s{U^bmnCMVw{N*+oM#(1rBGtFOl7~;Dj23N;v|FW`Gr>k}MNl84iiyt2zB9hR<9)ufT?SJv3GIZU9YiK|1xBee<sgyBt8pjCKrqU`4u?@J`o&`Jn*_9FOYAWqSJI7_SBSdP03JlY#{uezUY(B*gkzSNE5JYY(>X{xWA$&Kxz4^=8fq&h@?t6J|*Q#9JaGJz<uK1bIPk`+mk+9qK4UteLr6O^~dNOpaPgYK)PjE@rMi8u0U4bz8XRB#wX+1T^c`;^c@GlT9&+7ZBCRrU8H=j3a|rl@dYthPi86b-fLyhW19J`E6y=e+xC{R`t6o%dIkaC#;C5&L-BJtFzf_tU`gV_p|Z#q5)l-@FcmBq>OkVcwJj%9pe!02}NdhL|R$1r=AMgHrLql(eK`#F;u$Li2b&zDP1eAT9H1FY%sYf&(BVr0(yx8E(IdGx1+d+@u>Y~V3g^I1bb}i#~Uq9{&<%rRYQ%ceOGSWHL+e<RI9;a-C{w;ar&q*$3Ta*Eqv5c)*ra9jC^Px8?WYU!n15vd9>p_8~X=4!1<;nJbq+hO*4$pBs=xmSn>0FspoOUa??|&a=ia!-1ZZh<&z3fjWIApl<F3YedJ^Dkp^dl+FT(Qo+d-a6!AJCH^6rp<AM7PH+uBhnr0A=`fMzWmsBcFQJ&$0BIHJ2h$`O^37!^yH%7=Q(R>RgKijw|R#hlSa}rx0UEOxvQSlim*WDc>gUn|wTtA$pDCJ=;JC0y0BktVE*BNBlU7}1c<bf#{N?)rPg>g{mhW0^pv~OYJ%+-q{s+Z?}f|ZHc>uR(QV}lNs4le8xm^TS``|q4W1;-CmbrtJ}lWr^*Y>$`|T#E74d!g81OfWV}Ks0>>L}H-W8!JXXzi!KHo*q`q_ONv$0)MGq<+IZc#hF(yb0`>ha|54nO$UxK(4z*Q%?3ZuDo@+Mlt8RJhuR@LRCa<vO~_kQ^<r2C7EH3D<0rVts8b7;WepHmdNWVr0vSThwOwr9VH6;4?pfOO%a9l$=2hKjm_MZ;5?$L@T5Z+VahW+0W`+xZsHplI1ZoCykCRqrz9xVUj6|a&UNCh$p=snYeXHH&4Qn2Juqnt6!8|UNnR2NKb6Cm+^?xF!a0JxG6(Fnn2L<V$3~OYW5P+9f9YiN1s;<NWBdXi?7B8ZzSx0;;pVVmJ+Dt+g6Nub5fQ5sohLr`7s1gFvBdSs2P-SZm)#X9&5_~L@5!KipQ3WvrQ)HW>W_k;$5o`ANcV|X*%n}1fwVt|qVN^-}6xA4iQAK5Wv^J~Y^3_zFixEKHadb}OQu<rPQ|ej_^z<Foq-qTqGxC0~yCD1^Oi=79iNsgLJt{F_*qdsShmSra&LB3FfctM4K9ZSMQ*QUj1BqFg@p`(6)`zr=$%?f09#)YGlo{J!N>vX9DAK^})YFWLlBf)qS-JrRbOaoD&t&~1$s}@4h}|ljW+L;YK_<8mSsoC|X^no`2?~w(J%9W4cKcYNp$&U0BIE8fQlzWwW1>uXOT7>nlE5`%T1{%ZjnC=Ys@&AC@yvoaB?-aU*iL8E8$VoMUI3JAGNaKg19V0*SdEF*xb6C!69eG~pI^M((?#maR@I&Wa4>c!u#WfzhCslE-|iBgR`P-2^2~=PJ2yj~?!w2AXcn{aRJDwZNTmN2d?e}l+}<Pg2I(h=r2T^8Ne%tH!oqD(`^Uc(DUN!()fK^5s!6H87(_u4n2TAx&-Qge{;+*$+@5IeN(M_L_Pyz2&~uB!z_c2D#R7fYIB^}Y7F}&X&Cq{@H29GcqbjLgJwmBo|5)UtbTy{x)^)0i=7QrV_Psv9meqRp(eQtPf!+@2?|f%qexQE}I<XYT2_P@aB>#rlr8=LP9-fL$N8aer+^AJsdwKd6-1tbeCCS7(2v)E#ZvRX6h41NsW?%t1wRdo##spy1+^4v5%cnp5E;&h^@1yzXV(ck^v`_8Q$;%NQsU;@FkTmVs*(IqV%e#V|HbKmMvoM}jw|kk-NlnE+7wXYr2lO`shQ(vbxjmy3k<{GJg%E9XGtvNxZI25o0a;P8g|Y~}6_k=Kq|{8LQ6gT#(Wzh@gA{N8Ch(141cT;<=pLWt{h5Y3&%el~6D;;Bd@SByPk?DXlO5(wK>1&x+B9LRyCx-3Y5K8YM6^f?>}4Y%!o>bOu|X=M=zVvy_0_wtV)_@sV3g(Rqh|&0i)otuhl$Y*WGBL*)~e_hc^=CWytmT8Z%Qsvsf=TGz657U2efm^s^Z%g^N-|YOD8sPw|}&=>_CC6@$3tQKz3#oVJ?d{30{<9lHvi6jQaxEvh2yn#i$I#{Y;kjQYvtsO$WuNG&lsAg(lN3#)6c@7V5<UhQ#QJ<u1RFRxOicI4|iuVo@OK?(#a$x;qWm5xaGfK2I1yV=;4&ydfd>D?Ud=xzgI2_{SPggbYlWHnu#lG6ymag!~}Hd=UVf7W+7Fc>KuPJX{N)D1b7YLcs|;q*F+R57^cXccLyWdQ*kHWyMl-AH8Vz3v_1zHmjc7uK%$UlN|{g^zEwZ7!ugq&Bf(7|JQBSe(t?r$&jlV$n%6`tVy;Is3x_Xkb`bB&e`iC{@3!qaaR-A>G4C#=(ueNQD5@Fl&G`aQIcBds8FcwOtMd|?9+mINGj?JGU|Hi<4KfQokWDy#_%si-ue(Q0SXK#`Socv08%E9ee@lwm!HJAE!2AYOIrVf&WD6@cQf2??bJgDH4LLGZg@y@%CW3SQD1`o+r|Pqkzi|je!SIy2^ps6D8aWI0?YD5kfY9vn+W5XK{b`eG|bn1c?t%_ifSjdJB%p)xL#t7h+Veb7`qM=r-UF#Ex6lhXLnuVkJyM({;ejtB6H>YisuTS%&ziLcYY*eojC;qv{ZbzOUa~KnbDkJI%*5}nQ6(7(uFW$_v6E|w0CH7(g3NcV(Xy}o%Auw@9&PH(c4@P(!cU+7mZXv(m=c`qvC7VmWYEh8$%2V_U!8O>yPd1ts}4%ef=(^n-#b!2z+K8I*M#JTl`GmcMm$yFQ8EkkmO%JQ#!SWSF3D**+#+vJ_I}vb-TKZYzi_x@mE!_Y0XE?!vr_|sehngoU3j4W-yq*McAWPOM@TZ^uZB2p!>bv6U97!lMX-m@?{BRHDUrOAEmK`zwhs$FPwDs=^2lpG>Jqe(96DQN4x6XvbSHj0n<sGCO4V3kUi@$)Cce&6a^)a@YY3oQY-gWnH=gmG!JS%0;v(+TD&{zpZ^{!lFHgH<BFVe)S4lC0M90*psO$nQq<UEeV6Nd^MMT_6`SmJCMd{~1ufglbR(vH!|HAh1gZTP9?d9lWYB^Po&^skNOa}$;_x0C8^`(azoJouuDTSW1Dots^XUhLOSr6)>#~+(fm7HBL3JHhILSB9Yj7DET--#>(Qs>9=<2geNmjpEYj0t5&G%3s6?-wzuImEon0Ofjr&V=D1lEaTU{Pxcr!b_mU}DST19jaM8rB*GegG<`uUW~Pzl<k!p&*jT7Bb)xTW1z)3VJ|IR(K={Ol+V}9kSNLTH%B7(b<s|4S3qqx%Dh1c*w2JH|U^+TDlcA*9vq2{N}vwacod6P@OL|qp^hV+T(!S!)n_YCjoZ^ujm;Gwo-Mcmdoy})*vak^j;C5Vqzx-zX#?x0LC(<<0!n21#Nr^wrv${Mal?a3ibIBmY-xIYL|%T9oQGp13gRD0ITBREUO-dT>trG!|KRBd=kkG8Vv@b{Ty|#@--HvZ>Af)*|LvpfSf|;<N=8)d6_?Ub?=r-K&YKYCYKPbWHI)9p}2?b(aOkS$*=awo^0JFb7LS`=WB>Ca<8G|9_2?~^c+VJ_n;(fZIZSjyo#0`%kpCHG>GWP0E2;jukk`QMR;>tXho#RS1(|(w+_Gavyf&z=$h!u?S~IY6bl<MUk^+?o>mG6FUKw$MNxf}FAttpz?VPZ-8TAWo#oUeQRJ;nIy^$tWy@3b9RF7NNFqa5yB4$PUQK;5NF>hg+D2WjK{~+wQm!p0?!a58Uc{gih|KH4N0@A$B2Nv4E{-BtM@}yaVk}mr<HINbM$Ev{6u|1%S`@Oy%}B`wz@F;jv(4LAP_u3dyL&#mtZ3vFx#$0sZv^pDrnYzU0fUqgCdq4hrL;!k=l+T0HRyL#7A+4IuJ<Kitv^`cA!z>6ir581xCb8|Uy3p}*l2?mHf$fs{fUJJQehb@_N0ldjoXIRn&hq{+D$2ur64n5{2f~O^3x;n&jfIM9XK+~+K_Y&ZQp=_uHlemJ*5tLc$15CQ(}?lGB5=NHKDMMoLiPffhV8}P*KZZ)gyCR$LUC111k+Mo=QNm0oA>?shG#R0d8zeB@Sq;dtMuXuO7--Q%$Jx)jiWtW6o7g39RebuVkxf|JXG%<)I6Mble&18L4xxfKS3co<@_!%c5z3I%ribDro*bUj!7c%hW0Pna*nAOARH>C9(HAvY~-VTd=+Ijzm=Xc(#;t?uc*S&(lr#wIF!NU<f7Ka(&sFgs29fbCt-iDNZDh*Qn9JCQ*nR^J-_}y;w$%bB9QUQ2umTZrN$Pbb$_y-eW;}SKY(op?3DC93}MRq#vUf^(wz5Gud&K#jRf+0`yTWn9Y?nNq2acl08&lFP^;FoXpfCz5POOI$ZfB-vTsyb^GmDZuplJ-hD8;GHZU3KSn0moQ0({3+kZ+{QTL+g?h(}-!jj-6h-ZdhGm4e#`eO@%?dR1OOtZ<)dt4ogM}I{vssT5X{=hh6#>4Gsp5t&jt(Q>Mdy%^Q{+QOA>TQNc!wb7(UCWU_Q{Teno?1DgcPaCdkVIDv_cH~N6MYA24CA=N1SjI)|=quC&IDun$}mKC7GroqCmzcoXjrM3k~A%=U4#xwh=g~nP1BUrNN(?0B01+M&_iR)x^Nl7AG!#c>e=3I1|P~0z2hA_-bqnYPzc!U=>pr&XzejO>NH{1*VZRW;5CwN=)X^0H0_ssrRLS&Lg?<BtI{4ihM81&q$={{F-L>4F|oE0>I?-FEkX!BWP4Bhn>JZY>Yo+BsY##UM-a<|2)PPXkYI(TPR9NRv{_lbH|Rxg1qtdFSPho5sZ*56`pqJpCnM^YI+B|4V*5v$x0_%q)ko3uUL|>eL_oQMH9?G6CG0?t!V~T8k@0-n)YJXMGk9t5rBnv2Ya&ZI$1%;0xHH+;~n`oqUm*rE$v4@U~c~U?iRePBsi7@<Q_ckj|8#Wte$dE2kYTs#=SXi6bZYoatLHR7OBL>q|ip8$eodv=O?_xK0Zr>5W>WAKH!or<K%Mj{pEhxC5w0(OKFfrtgDFl8~IFQPbU#JZ=63#a4bTPy8jF)j~w^-P8MPcx?R9uc0){oYm!-$!?r}SR+Ky{9WU@bTNyeEVF{0KPHHq+>yUQ9-`hA%GE*X1b7p+PwIGCjZ8B(0L`aXcOMLJ`iV8yVF+5Eg@GR0b9MmD9Q)X75KY^<7n-~^Wo6oqzrF)EdkSY3Cj)EBD#A1pc3!k74AMf99Z_Hum@$RJbC#KJLqCbkXUEVz)4M{a^3(6am65w1*L#Ch2<G@&_TP03jZ}d}eq>6u?ECNmIfLsBZnD0@t!cy}j#_{d@?ku{PAo55-G~MgwwJ!*flR}!n&8!Cw<&vX3$*;KlarO7T9Tc8m2YV#2gCQvD9@*CC@uw4?hz{=hk(Ra}e+Zh2H(~*CO4ud8k$P#3BF_MS0RZFG6GQET9}2^VJJN?uVA%{phS`tUsnbGOupQ_a&P1TlnTQ4bLnGGAWttO~GT&HCO@08uFA{}kqn!?lJ9kBh&4-^l8oh@(InSXzGc0)bqR2xIu@V^ek^a#H6y-iu!uK&orQFs~-Z1v0{A(h?e2J62ef0F4)*vvh<nx<q9^;Yb!*+sPl|r1PB*k<#yPb@>I2kf0a9!E9;c<wu$8<baRmC&;HF)R*6dkcR(e7@P6Lhj{YM^6pzz{+vV5mjQ=NzvXT-8!|j)@w*kH+>;+XILuM_IQQw3N-gI#V$X@M~w@gI#~j?iWuYN$cfW8NSVTb*r`(XfWh79l)l!np>6QwB=mBa6hf>RkD4;I(d&_lwC2&{8!`LC-cEJu#{tqBL5dw4bPajsKD7De#dk9C-1ysZSl{G^|E(+kVj0Ho36)N^FH#|&~AZ4wxor`fdN9G2j+@Y_o1j~frlvS>p)fO=OQNfuoxDw9t*<@TXc($!~JJ?)PtK_LbBn(e*5<mnijSBLsm)R+n4eigW!ZUM15yu88vL)N|R*XTV{m73ea4<CCBbY2?6ZQzU7UjM);$LdlmIv^UEiVC6-V<?=Eg+=Oj6BX{5?H37RM<JV5h;l397&v1bK^)EZyU<%1$0@QGhAYk9=Bzb>99C8|WaL43$;Xnm?c6E+7A$9$R(5#SDv4#X+nS{xLg1DU#zh=FM|V+QaR@wZ^If<!|Vp1nlsXwiBa0r48yevAe!PkVOx;w;AP?rS4@B|vA4$Zt=Nij*A)$-|iIZoKx;4iq@r0xRb0@<vjo=IyaeFA*q7*e?yk>k-Ms(}mLj%f%yPcxcO~J7(hqHLg~dAbA-{SYSO@g5gl5#&f+dI{6U=D^JQ7cMeO&%~hMtsPI^9FEXby{<w;(DEHSSpwF3KkST^7U26b}xvQ$x+1<hMS(%S-tFWdJVtw4ffN(a!UU*hx%#OaddOjDAL*WX%JkxuQy;a#7TmL7%hnTet=&MD4e;Sy+huSiq&-EXJ-tSOyjCModK}5B+cY!?*nG4Y<W{3uwd3tx>)QpA?W;ipghDjgCx)7P_D9QSHee;W`b0jlYCEk(ZIO;;jT$a{BN_pHTmp=Rw;*(_P&caytyN(zP93SdJ92R6&4I;VX(Bm#?QFNWD8v4Yj?)cLiU>ypim|x^pu0kihkb@ko&>S?oVEW!uHXh@w*3ET8J8@x+ygoAiJm*Q!ATgyKx_zKX<@rn-7T?+A7XQ^6$z%Z9ZMO(C@0<+*VT{7GtHhGb2WMYzX~5<{C0K9N!wcv#5|3SrE3Q=alz!Qvb7dAjK#mp4W<(eBWD9^~Z7nD$;~Ghzv7={(cC8`5qo;YVwc;dsgoSdH#-374%(zk=m6nclRZY%zNV|_<crdJ%RlEAeh0GR12C?3Fk>*JQZvz_+)2d-p5U@0y4-~Cs<T5=RzK<Q=&WuZhB&0w|szJ}~764AU1qqw0G|cZX%Xy)rp<(_BLX7?aZJo)`vk7~-v1oui^!iB@YXO?=NT9x4=3Eq+ZN9S>ht&U{ou{%zw^V>KJ82pz^WRb3%p{+v9m^SXob`NkfDrejoR;ne{_=)>koL?iOf=S3AGI+wUIKkUC<*70z3ZN)s15yoA<jRP=9wO?#h7b!n{GL-6N@Tp0fM}buczw7EBb1|k`)9Phx(c)SyONtomB2I4A{Z<6-;p+NE*cwvGdTt%{a1{EA0+L4;a@j&@6fgziT-ep_#pT>|<YdpE?v+n{&P?j)$z9dF)i|mfuC1+VnYZgvw$T_Mm?Q-;><zU4p0s!5>Ekq|Fzo_75RoP6EGpwmm`KC4|PC1Wgy2P-dWB=-;mR&QLczWrtR68$f3*T{ZT2`9I<&OVNlzKUjC%v|F|AHLyJoiF;u~rrBG5LG=1+sCHla#BLuH0O?ePS{EUP{oKyfgErH)5C5(@>s%g+of@*{3c~Dq3=e&=)MSlqO6N@nsZ2&D-!GM7l>v&Sjl+x%jYpmY*k|PX_`0f*Yyv;c%i#PN`Hxh^eyTo=uv{&P;CO(bRiJxzp{}#zrzYgYh0C0>b4u)^-T2-XNX;Cl89jz=bzAxmBU=2%VK(dk537p5e{|0}wF(rtSeYl%m!~AoN=M;9hE;Di+_H;@m!?&rOGXC89UVN~vHK04Wna48mAT}`^}SJc3=%YpRbDHr=MH-L?&O3TfXe`6vXJWDdLNdwxF3NKG05!>nmK2|{7}<h>K^0TtX(As(4ih#(Y=pz@J$Pgh_n(_tySce(>aSA4hk*t+p@qmJ<j1TQZb%;BJs^FK03AT{b)OKadwb?7a`C>C^E%q+RFW<EgmQ;GGk$p2sKG3fBHiW_ov0smo0D$l}`L=cLlm&Xi7{*a<gdI-%f2~zajD0`RK1WQa%TmjOKp;#R}rDzfl5bGvD-%9!!x^8FI=(NWk*h5zhLKuSHpM<Y%hk6ORgbNDMM7Y{O-<2?xN6Rs<Zd$fcMA_J_;LM6D-E6(G+mi$hIer{ouzAT1RP@bZd!U@2vmzQ<q`@Jo<@5Gr<mtl?T<R2@f`ep|o%EFoGOw5njyt*JX2k#BceI3tT^5wLR#TflXF$`UxOuf>T8q#HR?VA*Nk(>{mOa+8K-C$EM3CF7>a!}?z{Q4p+!y7xB+-xAtO){thIWDJe@KK!@mii@%<?h#M>aPTf}6k*(sG5n2J4WLzp<>&>LL11C3D5VfG+b9E{k5XVs#^%cItLb5c?qU(Nv<-BWmPT}{ubJ!brbZcq*T(YFLoi`su{U@*yQ1X@%b~UqndOtVRdLiFoO7U<#lpl`DU2_5%KD{iK}CyvS&7$~pg1YZAPu90{w5g{&n_o{bGk(g5}i43o)!+hbre9AxRV{+UvDKPx0O8%|3t@((}<Pw1k;HQN;-`8A2wjThe+YbO$hZWRE1n0RAha)!&Iy>`xiMT3{~(4Hik^=4-e)1QC$M%pm#eZ9v?aBYt8*)Ovm1TwFyWSMVNe!@#|1kiN%iC@t=??K(8x#0(VS&SL{9)36OpAN0Jzb_E{Eq6zzO#?C7Y|41mT`!;xjH){swsIlUF;cHLN~*miRSRE4k_n#k!r8Gpu{BLhh$TY4o#N|oF&Gg*p^^?65|A<^APzhoiV4O_zAUsnQkCEQ~Qr+JhNJ)T2JlThJRbhaB5)RXN~1fi^dM1KQ5&VyIOA%-B~yz{7G#Qok`zQZ86#!P~b>x$vhY2whYd{L`p<N!ApHFjcqaj=1gky6Jk01;>9)>4RARP-=3syKHX>d0(0362#zXA)*Z!{w99+j`q0duu(9`SrUWX!1aaYD?VSj`m3C$aO{GJ+7`J1k%rd9h;m6udKqNn9fR|Dup*s9%PX<lCIDA;1!;+{9TYg+&47QK+de8Z2Qq*Z!N`{(j<4ojnb+J;`e@>1CDHJ177}^5_0*<QL%x_a7M!3xP3)0X2P&<Ns!1c+XHrLh4vJ|V+gSCMS~kmTL?V)N+k3&0*d<eN=Lm<Nc}c}JrJJb$XhBhyY8eeH-Fz^A&Sj)SV@4uL=boM$Ix`ml&y|Y8qT%4S%Kq&QJQHgJbPgPcC4eb-KFXwnn}6ORozsY{uRYC(7Lun6Ak-LhAwOgI({i^YWq`rRc#KQ%bEt`l`p?>D3Mm8%WA|TcFc?Tp-cT~hjXXKIJK}k{84@Lv8xr65f`ao55q4|iKcYs$hwtm!njZr7lH>2#^=943D0o|i#N9J6S`JxHzKVVdJmEU_`}-$WNcUXAa241=8aYHpm=r3!IPCrS>&GMS{grW9txH^UU7MK(^BA9UR~4^co2t#YEYHyf0F}mg42HX3_X*2*5!w}(iQAUPGJBqoE;`tDdsgY7?1lDZOdgY@UJ`iXn;)tF5G>ko2)KBc*ySnQA|geA7lDJ>h7->zVU#OH)jRTj1AJ^JgJ#H20Z4zCihdU;|qM`@LAMAs|Kr+1P=p67p_RQb*T-y{_5L-WiTa2J0`XnM>I+^3E-ZnB_^V6gR)VU)i?~NKfwQKc0r0Um_e?)3B8w2_qGnITD$dy$5uz7&<A0PQi&Z2G%>DKSs%z$^voDnMVB60-7>Si9KdxSt3zC!FK_yl&(SbLZ8F*@fxHDO?|ZT~0CX<-Etg-OG6e?c`EE`%=Pw?Pif+6u`|>CW>Z5rG$bHuf8a^tzkhb4v4}n-vN%WPehF2jG0=2LltGNuriBIG5PcRV((lvivlBttni#>=ju}o9Pyuc(gS!P6p#MW$da6oSaJa-UrYJ<Lm7uU*wZpToR?}MK(=#$nt0qhtX61UJvfv{+TBS3l4-jzP-D?o3?EvRPwV_?Emy84@YD_Kk|I>t0Uiq~cr6qZT$_atEp#}>-`cflc9N4V%$AUPgQv4^A=Q1|E5)IOnKtlY(q6#!^nDHSo_mhR|t@RS!z7n<Qfgx)TOcqSgQ3P}ZmfCibE?j%A_|8y^)O&-U36^|Wt)BYrD$LyT>W9Pxrl4k8VAAiS}=wS)bZvM2-;8q{QcD&RK^G}OKKtyIYeWG7{!SyB-+r#%5`3Og_`yJMCjh}g+VQsn7gb2xAz_}6z9D})n&AEIS$&D@Wm9#>t(;Cu~9Lq%M=z5ebzy!v8KvZ!Wf@*NhE?j~bokdD{$Wx++X^1~k%+jo7K<v5x>op7vULe3)t#xa_&gsD!SIMUc&@tte9nKa`PDx|_QzmfmHrS*0pK6bI*ntP?f2t9uSZ-?$PvjT3O|1;zj-Vr7effu?dqXPba*^1lRn5~;0hRVQ(@gC-^~E^(XEmnsiw%uF;g8ldm6n-zcz!Y#T)HEM(N;wkw6%3h)MKg2d3@)^R_vcTFwp`n#sLeR8H{TV!7t7ri!k;PDjm{O-6Wb+u<a03lg8P_At6B>6+_@Ia^L5tJXQ#{YDKY_s@(BJFccr_|2n_*&8|-F<~SG`G@av}CMK?H8m))@X*5QD{LL-PrtVv6{1mvRIzK(pt6KUOU;5r4VNtydi|UA4MsAxt6R6rT-VEv*k2wXb;%4XwA!s|J*d$^!gl+k}(z%;({Q5C1poyj+xXF$YV-&z%lAxPl>Hej--)eTW;;!*2ZKd4{QW38(ZKzAn_u{=<nT{teoGBiw1$e6I3z1WS6Y*W3=EMN!mN!lIoX@A>(M9a4FaqRf5)fiTo(NgrAwloJR*t4mN_?fpP+<x>SgrSGFQeEaGSX|yz`%^n$Jr1@YhgQ))R6J$IEvrqc%nyO=VB?G=L5fW4s2wZJh?z3hW<rD*b0131M`i`0F4H|2WJ5X9_>^6|I?HL!QqL*s#h;Au5($8>X%+?TR>T}Yd?z>^MT*V6{tQF?wQ<)kq9aGIkr}r@`yBpE;liYZD+LyZA*<I#e$1W-@F7%1NC_BB_>T_9dx<5wq}~_5q(}zorCPtZS7XVdHlAyCLom<pRjT>$D0+-4wDcMP|6s$N)?CFB!1vawSIw~oecTwIR@Uv?2y3F)(>N|rghdK?{fR-#$(Zds+bc3D>X*#O$ce=N=g;lRw;m|lQ2LKxC`#vlx=sx+N!E$De!Y8eNZMPp%;{~XS6SbITv1fKGII;O+Tg;v4*ddr@uL4C~pJzSd3D^T6ML7F;J+QnH`kFy2M_Wb0s~HmIQ%o*l<CgcU$BRPI07d2Ijs+O1?@z06uW-=wxJ)3#zG)tF#3D%u~C`Bu6SW6>sj{yh<aV0N59r3tPJm4n$AS&nAEGE2X4MZcJMdFa3Jf9@|nL^vHe+mY`EtyrxjXWT=8GXRsvKowPJ^l)au_N2MtfCT*0Gd*yMJubQp$HvA1w-@d8y!RG!4LIn6VzXrehuw&4nI6g{w;ISwtzn{~fGehPAqlaQ}EkD6uiVc_y8*P9k=eF1+(f1tg>M<e{)ZR#Ab0{$x&sfoO^oXxjHvXfXCtrnLIBBrkEJsI*-yHK2zIYloO`6&ND<hclbbO;yM&M8^(>jo?Hi)zh1ujdyn3=^r?aGG5YHOVXgy2Zo(*ZyiNTGRCmf#A4dR<|`!(ICava_HzM}o-}Za9V%^5y*~>?$Yvk&w(IjD;kQB(FV4nvHqBYl_weX<P}+Qv$t!AgUdfK~E{HW@U9{ERz<NteL(_d;b#7k2y~Vz)wU+fEJ6@PSRX%zom!^FnRYNbMS=gNmfDbdlmHk9(k*0^d+_uQtJn)BJ^1}Cp?$npcyQ<I_fb>_kW@xL*>o0tetcIyCR>u2*D}W1XgtE9gHW$uSqK*n%&#E=Ndzo{xqY5e@W;kHA&Z|fXpb10u&rzXk2$FqG@992pfoT?q)wr$Gh9LGCqi^+MGoFQ8RLLvW*ZIDJ@+6IcBEPBCH&*K1h5upc$HrhFI#O;~MiJBBQgf!@5)sIkG(%Gp>R`{H&CjA%%Mucv6*Mks%A=RKiF)U~d1=4u~s2iARNxZ{#C%l}_4En-3LtN5M7hI2WUTKRU?&ye~z*HKorgaQrU|CWAoC?Cgtcnju%4W?6nmfe;LaofMi!-ikwqu4G>NY>QHl+9K2_Hj0Rp;k=NftOy^wqCb{hevSg{1xDp&bQXMsa-<p()E(Gd^jg7QsO@wx>_8kV308edLT2{RH}QEz*ZaPBfwlO;d=Y4LD^y6lUL~Foh}RP09}3bj2&_Zv>sZRZ-`Cl4SD~VbXnLbcK1IO!`%@&c7)tBk<K9OJ4o{m)1jjR-Xr^|ji7XX@y7Mp2k1_-~061O5kx$Un)e1AB_Mg@tHYn&Ka-Th1vwDJNT$yUUTt!=!zQ=S~ObtHHYGl^W+eCwoDU)W9k#`&(889B`8r06o5Pp5D4z!J(CPm{)5hyL~yBsueRyzJkGMZ}dm`%ZksQ9M>mz(?kuH@39=7`A^qlFH5$rq}rOVH&jzA?FHCJSPy?qxU|dddm18V<gIaHoq58)*!V0q4^w0xC4LxZ216OR%4Ar(83HssjL%oT6DB&RGt&)XEyVPlN1ajG%??O{JiMY79O*i4Zx-J};jEIux)~S+c>v%CEtcz+owFklUmS8>#<|!-iYrk^Gd@o*XL<K5CFe8&vDFBz>leMMxwo0G(S<{xi8LGjjP|I<C{mqa}T~!ms*CH@x|V8b**P56SMloBExfSUaPLoQ)boG5aDGiwMMg9CDDvmos>gYN{@+RM23-?3^y4L4#bUA-?6-o@UKT>=O{#Iqo4>Kw$R(sR)QoxY~i2_bQthdUDRoC!5fk!!cE|35S7mF6Yik7!p*+sSf+IT{;=yzL-Qsc^)s@Mfgg_nZn40S=BnCHPLXJf-Sjc)VF3QAK!U;d=NY|5X9co+{c?x%Wddt9F~{bP`cGzpwsrOpHD)m@h_Bj^oG(7wod)9pah>UMG;q+c7@>Eom+sYsX;|W&g^)?W{ZHd<s<&AYWh|2=s&O^T!40zCPH-yO9k2PcN7`@S?nr?xZ5<l;~lAt|H&KBl4dxC^@~B42Re;)@kv-djbs6aHCtM-NXVdCi76YzUDj&r;f>qFdQ;|Ql)+=0wtjwWDroY;#?84(;5wtlp_SXEwipaB<Fox(!=FpaE^DB$*-x>TZi(@_)sJWa*)9#UD`ujQ@RtMhHJl{7KM_R3$cmX%hv@M57kU0VLPnmA&m1$wk_T4qUABG_q845w@gpRNOf~YBf8~(*yD+&ZPe8^giT}7-(_SVWh`5QJ60LgX3QET8qOE5$ng>Qk$)+y7)l$;~Qu|T|!Rk96=|}hpM+IC`laXp(M5*`vf)B`Qo+~J8zCgMT?UXu{=JPC=j(czP;Pq+5qyIYXI4p|H5!!qaxCF<_<`pwAWi7vLFPN%rGX;v#dM#Ur(uTE_+_g(7%P&@>DPQa>5~1_sX803mVb6wG{dlw@<Fp?dKkDjhUD@#MB<4)JoESh~SL3G2mJWNREw#*rbM3LD#cO|cpqKMdb{f`*ZMl^gihrzU?EZBVS;LyilVDP1I6o;T>8thHZlLyoy1hGQ<fB?}1}r(kR*R#u#{tZU+uf0920(U}TK`Fu3N*zxk$7H{hz3Rcx%xOE;mLBe%MB>z1UVxP4kJ?qlvUUn&+MO!;mlYVS0-mvN;EtJjMZIc%tP`)0_2F`;GXAl8=3xPxAJI<Y0gnOM*Pqat-y*VpYlnJrb+;>igAUNm3imNvXx`w*c6$m7xr*@hvbk^#n@IKftIK@^T<VdX#`sW!u-}o-cOI_iS$HoYxJ1XY{jKjVU7ne$p2#9vZJaKM_7kyWo-(%98pMvE~RGk5&|uG^j~?)5=BvR*jMHk@DJa>X6>9#Jh#WQi2l^55GS5Q8x))a&OmU)mL);DUvT9N1TYA#;bQafRx^Rig<x7047l9{HnbeVh2#_nk>ZgXB6y5z)@c<BBR&&(N5rglX9Z$P-c#LHMC$7)s=8N13itDrp4wb^YdOX+6=f)8AZQl(dEQ93DF{vx0jtgM=Y_GK&AIx~ewX`%->~9&t)pE=)bM@g8m6;N3cg0Wzkjh=^}S(T)&y<Bk{`=`X|X>P#qsw8ar*~?(@j7-xmh;<_9#{zb?MM#UNoUmoOdoY6Zz0RUm~WM`c*k-ixr+uKe>5GN<Sn}Mh>Ar)7T$Cw|gvYtij%6u%wyE!nWdtD7;LU`$qL^ebYGE^)P%ep{w$8Q+=2W)GNyM7;Ai?N?_tLS(}jc8fV)&J$A;}r9?scm5vgk`u(|?!;?L1ZK_vB#$>{Nmq$lKNOLh!JtRY+-GhXTI2=LzxI|kNkCY)44@EFmKRoC1)EW-Bi%IZ_aH&-&r)tFAMJG~CV1aBjgfnQ)St6M%Zj4!>3>y^@XD>Zw1mshITZ%aRmR~Z*%$Vs8%5n5QAo$Qd2}dp$(>)|V;IA4<BO%r9Sp<XAqsqNBL)4EdEMTj*XJII4K1^7gx8Nh(o$8M8p*#CTsT*2L-c1gE$i58}Ilj+hu;$-};=!EL;37m6p|*Rp?UsJkOVK8cihuqX3^=VVjZc25JH<nKvG<W+Fp6>=ELom0I7VDFI2&u%yzHB2)q}E4^NfG2UjhE&0)Vp_fVu~6%A-)Lut7q~E-syMgq9_)+V%DO0k*w6`WdxAq}SDqNzBWYX^8*=k;jq7a?m!TN=(ND2CQ=D`#t<uNpIz<HxV#xV}h{gxZkdzQ(s&TBoD%5U5j!gG0xZX4oeizAUjE=re%5o_7Vv9Nx!Q3=fJ&mFffuNM*YUp9;fyE=9Q`swzRL!f7u=*asI`V2DJ-c3!;YIWs0~(Zog*DGXwDAuHgt%p~J}wMMV43R~Le|NVzSl!Q}uH!60HJG_;T~=EMR_hb3WkQnI_~3M6qM$bNb15}^hZ=~3B^iF17vrSC*ddWa2{)^aTOINMkTn_q;6khT@(27<aZ*>Z7pnvHT0hMQm>MJ+>|Mey>Kks5`)^sh(QD`81Q2??Nhi*=)Wyegz>29~n}Xx`SkBbQF|%{;OK#B@b(hL;*Dlrw3N7we72h0u8%5o%y8SA333y;a4#DcKPmJxyz+cazdazk+o?@8DYGJI}7(%u<Vg8zF1AmU++@JF_sXJmOx($bfIRsnxL9veO8A4T)^!TNux1Lt)|QSVh1TZeZ{5sQYmv99RVyIkUSVgH1$KsPjiW5sdDImG0yEx|CszSWa073QiP(vJNx+IE`G1TQyLJZI7Zi{hbi`t@2+KDGWe-CFk7K@sv}26nAfbH+6<y9kk8^ItIauctquRpf%J<$Cir^^-+?gP>vKZF13^~UWc+HcH`ZIQq2#I#G453PqCC$179S<V^j^ee-A9K=kCeA^LD1&FqEqU9MpX^RY&1Is?~p$RZ1A>?N_q+=>hvwrEz&9j)UdA6+4W&$RSM?jN_yd98%15e)sOO0yz@?XlMBM;W+lxFlv?&%fdF6sCMX>J!FF7`ydE15)#SA!*OIILgifAU*?Q<3Jh~GS9FfoaUC6dDX#%{(+Yf_BAg|dbJpao<u)+mfZ1Q|dOXpPz;1HVTtBV;$hb)+ct`!3;T`>Hq1bpeDT~|NM<LzfGYjIKO+qzXKL073*1hcP;F2s^APif}s>Dy!h6zAI*|0Josw1Y===4C!9j4Lk_tpusFo!us)k9-8ha9biOFX7*;SUDP4o%gp<*bb*sA=+S)bDi&EO}d<8QQp8!yK3fmFGM~lNba!>w?HU!<PjwGVwdAsL9M3u2~G)h0xm)WVFfx=GHNxZ#d>y<Mj%29ppv;B2fl^J9eUVGo@Ny5wK{^7seyBj2ZYjk-QQ|XbK%kv2ulNVGus}y%0`%CoI{i!2l3t_?0P;;F7xm`Hs?FIe(8{{dzxfE2CIENtjuw*EMmfX_F3b@a10YmlK15{5n1Y_Dex4y+(nb=3A8#)#(#<vl&?bG4{yx$uR684<=;j<Agux)PH(tl3iTXKpBKH#$kg-o&7kRj>zP&*JN<0h4z8zok)|ZL9@MEIAUInRFX`uAN7yzCyWkX>gY2qo6ls%9~@+7(8@>4jXPnbjg2uQg8?|x5|Sl&-S{=x_Qz}dF??rJsz=<SJz4BV>*7ITgJEk*k>!uRAK?gbH3_~<o&@taw_}NXKmO=>|L70b_yr(W{{TGNac>L*0t5%XIjEdqu}Jv7?;;t`{=Ibz?%nlVDAAYu!xWhptG}enQ!TSLtVWn|tOdSSj@k&(s5(ABmcHEqac-!yoX$yI*l=u+6fXTrb|!135eYCtEW~unYyY#jV=MgU3U5}amG;We*64^JZFA*!ZZf|-BGVs&>t9tGNbjfS6ZoKi0)6XnCFgV(x<S^MlNWGw(|DAG)SZk9FcTRVHTr%W##0eX8mOlLPJtc`a?>|?bWi((V{mT`h`)DJq{oifRPbtF=Qr<|ww)fMt!pQx5pxgseT0|SBSQeL0o|?r`!*6Xn=mFl=Oqnp8I#U$(!#4o$csVGY7iPp8lIZd;?@DOBsUuX35nd-MoxTEMG_!696)lI_d1=i;nJ!rQr{e6Tak)M3;8Dxjqsig51ht!;Y&iyBrCD{Zk+9x4V<3a$aNC}MEuE^+>)XH!iA&cxi*Iud*51!u?;>UES1dCESgo7RQ@7uWlF6O(C*MSbxBT~EPzBC3t@5&aW^_|Mls<qV05sXA)uLHH>(yqVfWABB@J@(xq3F{T4>F$oLs4D44Zwo4eHUte<+v2H3`sgccIF%1cW1gmigKyx_PF1?y|-baBWaf`Ni2k5??T<b?a5aVtx0olweIU1BL&g(;*x~&%=esjTKkNeo|c=rssK^0G5DfA8di&U6dkW@u|Mi?r?bm)SdqnTYkA)GW}dwNzzhXNO)l&&O^V>QBNR}<ev0n740_zE^5@!2L-q&s7Om6`hf?2a2fk57C`B%p9D^0&s8jhis<L|>Sa82U>SHN(t{flKDT-a3Z!muiYX?o2w8;2;9k!EifQb<&ZXGV&+I<H#<)Ubgh_uEHa@XPc5$-gF&278%<;!ovb?)I%P0GLJ3;s2ne`HMT;D^ga;US02-06JShwO8ZP_b+6xmTyj&OKy0E8b@1zF72SABR#&6+5=6kA9)`!h0~&5MuEhBS0e3o4-VP7LH(c_a;N2PGLhmYSx86~b(Znr*0*Lj+PQ!!L+!%Vuszg>#Rp;0~x}Hy8|edZVC&n#E{EQqvPyy|JQ<mo6WznJ`R;X|k|E2faJXCB%eApp$2o5b8*lR6{P}OB4!9B0tAH@~qK4^qmfmz;ghMIKGF!O{rc;oZ43P7sXQcty{M<1ZKDRfh2ERSGY^Se)q0H!~(mRmMc@qAdkAY#ze0)V=vXQ6>n4yH%|>a5u~v<aYr~9L&m9Ps5Z}?j!H68rXY*}yYdgP)D>wj1~d9T<oq%hAlkU4byz6JbOSGqyQ;WQ%a;AhPC%%Z2U!l&d!b`z%I2#c=FL1=QPEuI+WqN56~r8XoihDr@F2XorD@FFW{rTz#pXFkCtHOtLRcMrd|4o!!j?^RDy}6jc`xbLK+(9LlSyanNXiB{g9oW^`D<(~5bj;~{KCJijlr2O2o@67f|MB%Z_&??#R<W?Jz+5!YfTGJN^K_R434_{!$8HZw{s3Q<;0{($^(i+=1T?Yn<`d=NXs<?6=_~7mGrR{68sHua#W~A4=ui@52m&RFx7lB3x^H$1Xc)>>}-78n`E=X%?V}<Vo>cx1c?+;kpv}pA|nJ?aRJ+<1w3hxaI;M62|Ze|1-F|FzGKP=e{cY^x>!(Zf7{3kBb7Qi<-MW6p&7^R)(m41@JNH!VF$UDt+}<H@8>XrhZN>o*X@JwL9&)d2;UH@5t0i)FQ}F$#Xwr(rxfu*>Q!in41U)vF1wbI^7=rjv`qGJX@(We>}H+GuL>uybc&L*oXd^7W`7>U-tGYka1tXjkkxhaTuRsP_m>kh?uu+Or;;MsyZYBJCQjHP-es#@#{j(I{t?P+;DPc4&Q(K~SrgM+exx<_9Yb^$$&Kd%W>EE>wXqJCcWCYbND;<WHm}5l;nxR(1Of^$BbT3=Mw;yt)OJiM2FxfA8If!Tb*>}iJlb(v!oQ#zMWmcKU>;qdJX!yef>feM2ux@_g;2GGJ(b+S+s)>)qf$$!CV)%hMyGGW;G(?GhGo#L)}_X*9J)XbAI<Fk`bZ?}RcA2Dm}x+Hnn(o=^U6)cUDCx36GXgT?;9&zZI@Q69z^}_EI(9LaNz`@lZsb@)?U5;QBztkw~``qjz28tU2l<{LG@ZG9F6~3oSMvOi&B>hgs@~5Hef{p;_Zh-af7UQ{rxu?L(jsn#=BS7F_X9^Y+c(&r=9Z$(+ajDdW~F0nPus&2DQfPXHWG69nx`yfHD=OLn>MPXgFz#5m^+oRXKnbLS5Z44u;Klni*rBgJU!TvP4uumLCUjjGg2~V<ISxbmo~#K&3)G;R#{G=+S+8Nz+{)22IMgQF}5V^_;q*!13T@J73Y{YI#^M4X9TsFw%WbhK^7*(81lpaDkn80<Gl<a2djc$ZixBK?t;%mj`3-f#WLa{@WrNhcOyYIFDP5i^*BZb|~IvArsApr>WNpD6kX2Y>Z%81J@!TiB(NCE(;gY$PANqR!LNb5!1ScDS>AbYGjkxL9D`r0c~cv*b9>^`Dgq%S|x#0Oe3Y9QG#;LCdTb=jPcct2~TkPifb1OI0BQEv``SLn&HQC212Z!8!RyV;1ekNjvE^SXQmQ@KdRCl*mb6Hb1l;=ixS-Qvf#@OPjp$x{Cc`mJ{Y_vgq<{lf@Fh_kPuLiLdJ$yp6d7J?XF@cOV^Exj3P4|83e|nBU<_CA=md?x24ybZGs$MX3K@*wU8uDHhAi^<fcKvImPhc1Y3r&wjhaththE3_mddEuJUnY8r%>L1kC3+yf*m={ksZqTG*4LsMDeZtXyx)BYN05|A#ARS!Smj<RyhFOF&#DOsr(YMpzhCO+!>n44+}9TL(>K1nsh$E-t&z1XR(O(}z34Y<0Gmc(B<k+t>Qvp{ijz9{2`6D&SFW+<yw92Hc95Dz8WGgIG?&gDUrlV7fkHPnDf*PfUsfyGuc~4Xi9b!V#x^@dc<y>I6~j4;|%Ub-0o?E22!1GV=PZ`r}mPFR^lQ{qIkz!?emmr3c}t>Q(^9mTrZK&NKiDwzGcb#eD_66pb-66Q0Q!n1tASMDe-6wbqvg{VPJ0-`C_%<LuBTP(3x~)40jFpqVdG=K#SLIB>ah1BoITT$s~Dp752>;>%7FXt2}71Ap$pUyhBnTkSaAL_BnaaZQO{$T^~dIC6m2IB>~i8RGLx;ey;Ks`qO7#>p60g?Z^MH#-Jt?;FciwcI3JYW9VzoJYE5wFLm6XqgKYgpiSjkG9l1|6XrH#px_-tzJWaP>tMmx&wEA7|?+rUVPNf{IEkG_~Q~G<mh^3*7|N(wq*{5?1j9we6C1LOuNk(#<evBR?#!*Un@L)>AEq=1uTXAJ#@uQ$@a)YQ~~%B>E$I7XS_x+76q&|h=HpWWwrvB?Zo5LNqSp8L?PcIu4%;}o4VwK9(2^5pcbWTXrRp%C;EdTl*-jke{DIfA9`K@3SE%z@u_OhJp&VZIoQ$z@|le#0a^F5TeJr-`)&BwZ80Z7FDIs0<k>VZCl*9fH@oL7{S7_^7|Ll*Buy^C#s;yoWnEVg49q62cRAq+=hhqe07Rz=FM#}z=|~R8wR6{zI(^~C{N4Bb&ihbeVpof}?WBvDgPt0>+fRh-5)cQ%(k@bV$%ogUiP9j?VmYP`q*aOL1E1856j%W*$dC;pQtJuMwSMh?Zv_OT&H}b^cCY2C0B%N#N46plz}M0KFa^>4mqBXRb8B?CpbuJTZf9C-UtnR{@H)MY)1}4{cOQ3qqRs2Ub>mII;ONn#tO-Mg8vM|b$Ja6VSditxf8Qlcv}E^=fhgJtZzRkXMvJM}?=PYu>0IcH6OmI{=H0*4i9aT%C9}C;<e|_(c_&Ci;q=sfI^RtwfHr1r`77$%%m4$LUr}Y8HYmPMVZ6O-NlVS6^I{EaVLH-0Gb^gsUE+;tV)=xYABha()P85kQj0b7pG_;YV^H1<VVR(wg5fzRTd-`~63JPBe_)_a2{*P5*RQkJ+O|56U%pjKhb2qR7P5VY6k%D_H0HL3YX8@z(k|}WM2Ko<@b~*Lb_673%CLY<KDF>B0n6y-zf9@@;(SKEOCFn-p1^#JF`)H(5~88eh<MXfpusz1@iB(DS5~dKPUH-qoQ#@)vgT%du_R{zS6n-9;h#K(Ft9NuhtD*_-pq<^+=H;8THjobAAinU&`Rg#)(LvVF1$0wy|ju1P0>a0nD8}KJAL+>wRU|bv8W<TCWq}JHm3cJhj2QS{dQm4s(Q3{oN(Z?FeQUFk{yIGvJ6L{aL8g+*A7WfnawRa``p@QY$))rQrFPLCG8fh9A<Ile%<K!kHaA7sZY#^?3OJ+6>aCGkZ60S5<hMJ2nZM`=7lh5hc<vOgdnmGoPd+teB!g@{rI$V1i4DE?EulzZ3~plsNMc%u@iL-$C<+6ZjFKS%ts5}?jUM2{*z`!`1paY8BmkxfTqYHVNng3GMGV3^)oxQdX_q1wyhvux4<Xc;*{JSk_a~fZX|OcMn5CB<~dVPyfxJ54X@h;Mg<3OJuQ1{i}iF@!{fNCigcG1TofK%Q7t^ZOzdWuf1J=(%*{V{$6<|WYpe3*rdEapbg!5iPcjJ|q_}>a6NRKYV~A9TPs8(r|L}M6auiZkwU7@2UMNjSH_Peu9q!UViZptgis(7VkSq?*RTrryR6N2$m|9LAcasFA0jp%R8gzewMKur~cl4B}`})I`Iiyij0cHYCYWRZaVuE`HHP`2F81y|(oh!yC)A74}uWr{4BYD#LV<VRK#s0|d=QFJtFb1$K&=O*F|NVm43AfWvC}h1Du7LuM+R0bn#K%X68rh!+ny+Ww*m>OQvg0YQcFS-LOFuT-pIN5ljomV`1mJHFOkqyEA~lOrXMh~R>cULYKt}4`)30n!^CvwM44N9JcVMOvVYDN`aUJhV3o{ricwd;$I6qwW`LT5+hQG$zHqeoS6tA$Eu(RhYPnx+4ITxgK?1Ij_Y3N8Of5^UaYf)v}5i0>D{$B`vFl8sanFdGtqa`dA24?o_nu<IUl99lh2J{~FR)V_`It8}N2IZ^yr!Duz-=-RLJcH{1MOhn%Z4j%MD^{0DsHGih#`&Jdz^*WqYGP#sH#HGD%Ja!;gLw@ZVQS~lYz6~aPaHTTM51n*8Q_`pxtz0^0PX#Qc4k<W-s_RFUaYYEnnY$CB;Gz^Ldv$4&FQp>7Zpd=cs8Y1YuI4HT}But>tTWrB1gsFf@<37%qmnO-Il(R-A|$Xf^s=mdh()BBQ8dAg^(wbSGw<D_ZAQF9M4hV{|s+OV2g(F+Hl7@p|*I$|9XKBh4LS203RKL#586W0moah<Au%)Lmgm4qYYxB4%8lg9-vqU6nczDG2~~{cOWe=$ye5fpzA4Nj4l~eb0?bg>N5|?WuD8#u;ce*f5Uw`YFe|_>Yi}P7zqGzUxe@#@)E@F0T~nz3OTHZ1y`|M1Zs9shO^j5(6kipSaRl!pSXfoI?Ly+t}qTzkU~0DOx6mUs}l`-HjG!4wIBj9yd#@-V9RY)db{|Y;e+?6Ov@5ql7Ypv6&U94xB$6eQ6d0b-n6V`5=!~!M7V>}GI?_AU&An?ILc(?7|XPZBsD|CZVdbZ8~S||v=sj67E=SY*Rf9t37|C*!&zSEH5~@6Trt*q7J`&>4Uq6CwV~_*!E~xXvpcpdqbttY;&x+vQ<_@xRjhT&h@PDvb8p>gtir8V@DN%Yp@^R+1i@h9X{gDEKM!S)lmtc(?=SEhsRe012QWyRit9?EAH;;6g0n<q9au6o;9$ixS(RcD^<Pm2l`~J<5Cc&)aF`51La2fuPv$#kGHLPx>`NgB&^Gw6QOg(N9O;<DmTh$n(pPMO;aQ9U|3B|ZCSx6@Af2B)shk}++=r?!+j=%mM^u|<UzE{cp6Xyr3#wYGY4AeR{m&c<ZCAem{TD6Z#%72d+6~k)W{jMdiP%J<Cxok%o^kJf{T8yN#51m(V!CnJ`>|uvMJ`4nS%x<}W_JZ*FEo$;Lnp?=^5}5;8q$03GdC?K;mywqg0uX&5}n}mw@}oL`~DfgGje3?djzNnX(g<3vcezz&cvHY5?WM_fJJ*AhbqIz#g|m)i7i|jw<~JVKYHR-X1-f|szth+F`d{(usLYD%b+C(r;H>_*-*F`ZhVM-nl5K4qXa!c#UECZA|afiptg+88S1zJM-N@R10%7X(9Z?o&ShN4<GIIU`51QWGmNf|#2m{M4cdESz7bP#y@=H#OPhA+8S<FLQbaVhRLk81_jdv2s3t;$(qB2#>O^|?_~hZy6mZRn!8_$i7I}CNeY+nJzQOwF_Vp$~Gkt#ygw>Eo7ccfus)t#J{<0)aX02DPsum9R-*b;%D6B{!7d;1J^VX2(;Gk8@$?xl_xK;>`fXOaYWnxNV4DK`vXX%yYMZ7k3Z2*_B&TZPU>Lw~Jk+M>_4`qWHwq^(CnI&RU+ImxPxW2CU=U!q*P)dd1@0LDDZCm6P3uc?--{!X?DVYY7bLf$w|Dv4O;$jJ>O$&B97j2=7d5y#(UR9ST6mdJU9FB*gCuO;;&!kal1@3}ve3Lyd-4uC@lUc7xvFdgZf-)+z4+;*a-4=<x4>M@_3>mCLMI1~hYU>lWiCZ2)kkD5<2$EELF)b8u%Kc2JEW^gss%QijH4vQ4;i-d2{*ea*@_pGBfJnSNtN(Iz14pYJLBEMV;p3_x*C042)E_!xJ-B+O1)E?}E=(W856IGFU1p|jWQJ3OYQcSC^Mm@J5OJD*tAdkR*NAmn%~=%K;O_qom!pC`U?Avet*X2m>@l6Pi=|<+Xeh0#m|w3Eg9ciRiyYzsU@|D{{8Q7BQmy^gwmkeFBjnlMpTK950fVcTzz5E)M1u@?Y2H$z-UFblp1Az&TkZ#EkV13@SH^Dg$<9sy_hHJYH~3G%g$EA$QD^^)g|W#!ATvuz1n;tzli36u252o{8_;2g*ip*jus1Q)7X7a``xY!+1AdNhGk%Dr#=<FXVk68Zf)Br&dl@qx_2iyViWFY6*+<xKSY7tbIB1RxkjeRgI4NP#8~0m(%g-p{;~U3VyA>?#1Gj^2yzGISc(BKQb1p^_iPDe-7G%KS7a^YzJH<OoNV>?c0W3cOmhP7{5P3QPKpSg2#cq(Z*TrDlV?#p}o8D-7V*xs3jt`?6#6h?AmQqS7Q|b4y^CP&bYDEADjR21Tg#a)$M=Q<sAhd9OS1O_t+6rSdhFY`sd`6qvcTmhTlK$9bwk!X9f71VHu{~POoK#+0i+o@=cg_brS+8VhDAtpyj7p+J*tsz|_N+AnKV-{vN+mnC?r;lfEK8#GUgho`)si!DEE6xOsAb;2Phn4=Ot5xw^2Mgx2W2T#@$&SETXH?S7Ry|{qEiAnqnu_I*Sl@D+7`i(EhoNREZ6QRXe8_GylvONA~1l62od-ORPuX>)CW$azMuF|-l@5sSI7}@HIJ)twS>NlvKg12Ng8F!gQ;m<_G_kdo@-`JI<JxQWUpSKNm$K<>XTHpXDbg;v$|ojhCr`ME%oRS;$)_s?vB;w*DH#ziVT(!!U$tRaDDCXoB{vUe|xd?g!S{K?XNR>r#qdEeO=9Uu9M2tf^6+RK*o#lblUMj^Gm(_cPx@)#dpi-*ch4hSx7V!*U$iY_EP*Yn60)<ubs6sSI4;U$wK1iufeI&du3jQJv@Ys(bDp9op~m+zSlFitu+kUP<m`}Y3Gh(l<{}p(~gsBYu!D2SNj7VABxh8qNo%H1s^Iv0OA8x--yC=TPfHp`7YX=RjgBt<>{S-=UpR%!9gR#xBLH<`|R7wJJYYTIX)0<4+%Shy_53}Ja7OQHet31*Z?4>r4bDabW*T3C%&0}1>)Y{TR2ZUKgn``Q6e32arVx5;+s8-X%#1JiPgjF+266fTMdsCsHA&tHG%?j000aO2gQVvxm-fo0t9j32h^YmmY5_7&LLM!%V@+<AR<rzFaUrAAOLP)X!^8sZwZghea@&O4-pX|O+O=%f<1HOxg#oaTz-Hx4eQI`Eo#O>+P~QQrT{iQ@SGXjqC0jga)-WE?BM<05uTvjR_*6HdT6i*Y!4~?%s^|<K1Bo<^H4NfvAO+l{DwuYt5>u$4$V=Ybla`WL-@n4{iw`!Ah*G&kqUNK9j|BYlV6-iFelT}&paP`z?16OtJn?BI?u0UHn|kbpauve!<y$mnSh&=WVL}&Ht+NjrIfRdM%(__*uybwO>sB9UlB}#^!%-9z2429svi`0Qz>Z@rUm#E-I@YReGB$X)ZIbAAR%u8uaMRQtgx4#{s4Bj##aPgebobTaK|u6>!i;2SjWlTK!(ng=AkLKh!{Z^<OVjpN$1u{5sITAm(SF1rpG>c$8%D!vm?FvmDHHx(jT{}>4+79!Zi}e)!mz}5rsCs)LE<mqJvuFZqAVF(yy||4-4fZNA?@`3t_uqyJ6_y-xaTo!DR`4)~AwXhC7Tp;;#D5<cm9~<IZG$M}m@tgJXsp!)(MH*1IZ3CrBwru6mA={Bpa@j73!%g<3XelhaG5>W&}AgB*#tL~M!|Pl=P=6$$ULzQtBFR5XlG6EP_2uQWS62t{fG7X`3bfRZWTV8&<_!ZnNK&1A{1FI-}*U$z7V*)i8O(O_Yv^0}GIm1>niDp${kTg7O`K^)@^T%Q_fBbY`|Yd0ENG#P~h()QO#sl`0ZR!zX{GAoc4LbVg}x!X$#Woc0&Q-MXoMy(Q+XnOLHjaXEa(u5c{7YFiW4l=VDfM+M>PLgYw1YEj`KZWik3tlDL6M>fY8cu1bc#(#5X2~NB6t6+H*(o)L`ks@+n3?4e1^#lFh*s*_T=|@vqm3A?K&PCdhXrhZg`x3g%wd6%bk?8xuBnye?zzII-^UfSnSh=`&)|d4Iw@svHbt$k8oaeuriE2uW$TrB0zg+cB{@pC+`^rPtw4l?L_}U0%2ka?T6r<a15{S32jHk5z=y&h{e`=aj%j?9Nan0UFp{QhdH^;xePYr1p}PdM=5HJFb%Z4vIUd(21lgDD^jsD}fc;E*{xRC%6_?_zmtXNW+9hw`G(Y=nm})IjbLMX*V|<#@HwHw-*suiqfE23^qA1pdwje1IylFUY915PLa*J@XL79DRoQnt=@kq|oL>$xpf9V&OG1{48tBP|=ixEghH6!W~Fu)@_a}#w?;{aFF8pqc5rU|mn0OuJ<x%QIRbT9viWj!tl*+^(#3*&BVtFu^cU@Sw*>4`uoH_7z~Iev#_9<uhGyitT!z+wUCtkii-wr%(Yr*y2%H#*K4I*$GRl#q^848XF;#$UU347&45M#QdMjq^^}IvtGX^b`&e@PkWUi}s=qFTSsz&Gtb~pTF&Jg|KFbZJ9fo`Ucg<l3~jRZYFpWq;zmO$ycc59*j<TET0L+Sh23y#S8DLjsyRh*gCbs$2*IG7?~gPMHz?)$XD1~h^yw9)8mL_{}DqYqFeIc)Zu9Mev((na}cJp^B1J6MgO7Fb-*n_3X!k)&yHsqbjU8$pb~0|tlJc(DtKI_JD;=Qd2%k~^&Tc<kN+;45KQc7)mGaehc8<DLuun8J#<FK&m00Pnxdg(!7PT!=L1vg1+6!C{}wa!1%2ZesdJfd4v7S_WPh)HVut56%K>iIR6>3Jo|S2NaSyXk14TOv5n$Lo1QKX##T(2OW@~5n<0&MHFTg3(Houh&b?lK*T7FWV)t`E@pWxJviDIwS<oG;%WB5E0M!mKfljl&}dhVu#6$6_me!d_$GzU)C7Q1#+X5U9kmcCskT87zT#*P3YoHVE5jPJ6xYo@PA9|)7CheC6l_`Y_JiRr5P#?S{SB8o;+?cI^*9Rh$|j;=^6S(crOYI%7j*?7MT{Nc_^l_=ywVCS*%)f`GG?3MTnOeF-DI(d&DAqgg~x!KLHa*gPi8=823wNW!)S<}zXCFqDe!Y-`LybKdBY6v;uWF{{k#r;7(hPKoNPkNW|hYWnRvr3#%7_O`*j}9!cb?p>`%p1#-WN~VEWZHRH!&rOsf~(}3IY!;7N}wUn7F;b@Fu?X2NH6K=KYpH})j_$|p*^FC2w%e1239|s&sWgYTf_QViH$XY01XCuP+D60^o};fHqhDgAOY<_x>HNf+6-TxylmiT|MGS{aB+gFQ`QH_4xKvLp$YkLY7ls8W>tKxvRAV#Yp)D9aW_V<NJRMssi$^OK;Pc5c>f<gO{l$E$Zxb{z;P%AUtKM-Rh=V}Ye?=fH(}(zV~rx#;v$!rCT-SMEbydbtUf}5Hm?GCm+efm`Vhh=&~9cfH`U^2Ggro-)61c0eZXUDqX?)LUJ$;-FS&pb)jK)R|9)7OorjrNd<wAml;kcq;S!hTV>CsBUuVpCghHN0niQV<Zo__!no9Sx!bDvsuv@s&f&e^46U5v>0JofboT~W1ArodjL_+Ht%+r~q?^kAcLus|N!7l?{bZ_oL7g0vD{=sDA`H~7buOxdok98obX9Z&*Mx)dfXds&~#dp>JFN#VIG$-VY!U)!hk2et44H@ZA0^T=yJg_Ny<z0WJi|M;Dd_ECQ1lj$Jqo^y(ont|l`3j$lK+%%C`%yP7s@~++p9)*`p-Ojrb=){{2zPwe1#%7Di=_$EM&#1vD%@UGLPP0c6(FkxHA(6OKCSSdbz8=-C`=#quGj1VXie}tm{HXMt-Z3*JK&{~q8}U?!%pGJfcfh`Xr=x4_Ze-`FKUI*!e_;G_a@|BVzPF7G)hp7*T78Dc}gw<*v#I5(8R^Eq}MUKyWMy^q^_OcXuhj#YA}@dR$!C~elXRNdfb$!i2EYba0zXmM`D8VO7J7#`KvLmbpccO*;d?HEFJa`Kc#duFBO0rMcs=NFL9rYQD8?An^Kw#hhNVTX8t-EkdUDB>T~2t2je<S4pq!<m7~;gcbNvfRdxgnOZ2rmH|Ay$Ml-nr77#cps7fQ?F+I@;6XXE75hf5Jtmh*wM#$Wvu4Xp|uF2p)_zW-2)Y1=~nZd5RQGAPG#~Z?h+cE;#u%4469y9+1Uygb8YqkP1R){UsMlq!a)&jnBd@0=Nt8D;#U_Z&1&lB68FW}5{?A<An2zvi6*;+84WnSmkx4iq*-YoZ<xfv4bPuEQpi6y92-F_i`(z|)D(<S{R4XHsBJuO5scxILr<zXEp9hO_Fq9$Qs+yBWDX*Vq$Z+}W8X%=_EM@zL@^6Bf4#V~5g0SeNa2p~`eS8jO1`A)08|Ep8TqlNuo{ZdNt2iZ$0CilY&l)55*hPX<9Vp%+nfZi-KC+APLc@<W4>o27Uj|=Jh5$ak&<mk+>5BVe=I60#RQ7;)WTdZfVX5Tm|rRTY|OQk_FIEwOZ%0*}!vDRt~+jjx%nRhx3H#iTTW+&duc-^!Kd<O0k3NYyGL{$k^PVzYGKQ8ae@&U~+RWb%5qZjhLt2I2is0#EOvzIj~FL@Waea|;MhDj!V9pY*vKuz^^KR<dzA<=!kMp|4eQ1B(<>3cUJ5h3Tow2&y?i^SPS!jM^H1i~~M0OC;z+5IO;ViRHI3P$a4ZL{(`l~4((0Sl~#8ctH*TPEdR=vp>IAU0VPW`1mFOc<<SgcXon1NIaS)&Qg50$3(6q34TpN!hh)T)k<Fh#NdiOf+h+Odxlxi}OW?y_V-~G$Kam;IUD$%!=^!T=|f>cE2qaY4Y|Vq)X<<{gFIl2CN2DQSeGV;m3PB2gS$#Zb$g)5qEoCeqe=GY^D!ZyVR3X${{WOjY>s%H<uNfs6OZUrnz9xNV>50Z>PY^ej`h_?o@SQK+i;wbn}*~AQbAlemJ?-QDA9gzbOD40nVvgBv3lP1-W6@eQW>f3!@=0Z7^HUxzWz;f-|p{mzqvAfu5%p=?M$g><lExD&Y7TZ_b~Q$8RdYI7TTMR)v1Mx!`w;L$<h<4eUTyIgptIw2hZHK*i-|q{MWe7y&EVSTE3*F;?Y)dV_%J0KXQrVeF1wJbzXqE`U~z9Q<;+tBZLeu4F0vQUG{8QMnJ=d}i#L3!TR~S_#w?nzg82j5@qVh&&o?6Q^~-=Z=AFNmmQ)Ho$x|Ld$9VMQ4yfGMfA`uUglJLRr#}hX}DE(uM5n+;aYpqLrL&qHx#e7H@>8!yQ*7&n-zh_s<S5uP;obBorSB%*QcY{u0+QZUX3c?wiZeA>&;FyE{|JFd>JlD~@iE7WIv@4d5YX5iyZ@Q9S`K7pRFfmaMESD%ipRr85Y0#Cjxo4GF;pkJ6%yIzXO|8V8S+ORwpaRn^@bFyOTq4KommVu@4#I4*_Q;NoIHT8TKZtJxBLJ%u~GcF@Kk6x;&-XUDO5dT8GLKQ!wIi0KXGg@=qK8+%OcQ;^AQffxO1yVx`+-NuGVp2OsX6A1+~RE#)#Egco5eM$4hby>E6sTiO|?TKBqfM#Ia5efj-p<xok)l1KrOB4%rf#cJg6J;`rnVe+I9|@Fl!pphn2}@awsg6sfj*3~^2*J(W3il)VmD2U*yM!5wn!B??;9#<guU9cFqZ-)Ef<CVN^B1pkGhTmCR#xcojJOR$F%JbiO%!0TTGUQZim&#(8aUuGy70i~1Lv7eh@wWUX)==tNA8L;^b#Jf{f<4&6hZ>ZB^&!6c2wJcY^&Z5+_nozJY?G~5!&mT*QyyDzTmfK&MiD}1LxOMa~;Wkk+Zb6psOSlezfh{k5=TTSkOUasJ+*OZ1`|o>jt0CJ@#wh(gi|LLIlfT+8+5VGLVZE)wVx4;Y*ikw_P%KzbVF%UMH0>iYjM}cdIFH;Q{h-xB!ARWv%0tGNN22*8vhnf~wV1o%>1}OF!Z_(*^f&s8~BmDQ~A%GQH4Y>u8URJ!%1V<z7wa#SZNSYwf_qN4^lpZo2u$;wnjlFRPDcQp(&vs{JVG??u}QC1t(&4;#Z#pkh;AtuPO$`6RGGbm?B?O>OwmC=5+biRKN-g%(H?0svKt>Vpz!7>P-2qR$5lz#7TBorrGx?3<yQo}yf03_eE%PN%{>IcAJ@KpoG8zCGSZQ@Wg}>M=Y!=LtnsU^Wy89+9bR`Y|vk(-tkK@k6p;1T4c5OH(mDjybG~3b^b{>|3Q&iVo~(8rWi)U@OJUR~$ZYPmeece5-QmTlxV0wukg9C)ZhdvX)mnl%M+9k-KzRc|mfdrF#BM)#8d)(E>SLY>#SZT%<ClT&T3U)pjw!f)w;jI6LK9H_ISRDN?S|C2ZPhH@g*8B}o@r0GGb;3`bxT)6`66D~JK*8(~65^T5h>-}0+LL#T|s==So)uG66^=XB}0+s;zk0Ak*Gg?w4z0PDod{jOI~3`e};LqlRChBRpbmPiLA5ig7X4Q=Z#GVI;-37RS>{N%35ap^Yg*9>!)(YxlaIB6l*ux>pdWjNN}$E52ikYgoJxnG#Gmv3)Hf_E*I3!XLO<&Uo)8Ic8Rb9J`?$^j47l6b9E16HRJ9iVZVuAz>41^hQ_WrU~04)%*;EjO-qU7k@hD-@)(wR}G?!I=x1Gh!i=Eb7}6w%^PFKu8k!q;Sig&&^ioO+WiE+W#TE3(2w%s3;y-IqB)48wTiJRe|G4f$5&E;Q~EPUM_L<EtLdr`FVyUX6a?}bb?hXh&^u&ehNVU`9-BF1V|xe75fXs6_6*Vv(r<y%WxH4-?wB7*cAt*?@B=8&^IZbbu@K7T8jsLya&cyFe=;RSYx6}IgP`d3o^C<Q+uTkK3Odhf)&Sp31@gw+~2eQm{gk?c%~I&TIFLx($J@6<|wCQxY<){k+2JNnjCCnAM|Dv6B=H8#2(3#7RgneK|-vs8kPGw1F!*|_6TAdSCi^elc=DfiTiN_;TiXx2yyc)3g)XZoB5pKW4j1FmTnIFmy1;b9u?e3@MK{cN&!p{#&e|QwV2ItjKF9+5jluV4N63xloEupDf_#uJqs4y0JRL>5^>kOU7(}N>u&19I;D)CHo-8Si*Z>kyl*f+CHdQP`(5G9U|7%*=IY;kSHOT3g+C%VPNa1Wj7rRJS|Uk8;Ha%0;w}3E59^GrJN(|mX_(vvYjOO&i(n+Ad4Gfx-8sZ425!a^A!ngbxUy@YVTr^`ywB}&2J!oCWu%txcSkG^Z{bws<3vp3zch-9KCRXw#;+~>Ds2+YR0dC)Ib`|N)j0cvxADD}_$nMD+IS6yasX7_bbipJ>ak=lmoEV1ih*`xW^^F=6%^^PQ9}F_ZwZ;WsY%xP)%AWlqu*o1DTX4Q1?S>i5FCF1Bsjh;7mAc60ASX*wVUt#P4w9ml<-KDYHzvMM?B0a1&y{fr;KuHSEp7hZ(CWBn^Y2~%%C>K1f?-q>15N)t2dL`bnW|D*f1xAR>?zg8#3zLUqY+FSApZ%5Cu+bsEMphvS?o~#H>U%Rh$$c)mT_MkGNo<$mswF86YUZ>W!}%f^QHmn2>Z4@%7u<zLd12kYbsECf(*MLY7vD{+!%FtI%m)Y`0D*kzOL&(fK~Pb$1qUd0z%C(2(0ryy~d07$?xo-BCs0`L~dneE?~Kbmrg`VH_od7S-^n`?<S3H4Pw82Qw0%(IAP%2>FTUXe(6R@B6ld$<l&0uJ-430+)l%RR-v?!|pD5TF^I@)uenaAN2Hy--{5QU_+mzOaM8<I6{~(|J}8O9(jv-(cZyPPE~nA=iLi0J!EtnF=C=wbg65R$!Ix(tpz>`7r(9AZmU@njoRR*ghJpzU)Piqwtg4_?rMn=sVu_41*<MJNQj;yGk0i63+Pt@`*3F>SX_$=<A-#aLZRd<*aSchB%{|X;Hs@AIf?w?{b}QlXAH@SUDrLF89IELZeZ=g=4hh2=mh@3UgZ5^Re&ne^g@W%Bi#!KZ4k}>%GrJ2RPhw*^(p7HXXZW?zUw~hF5%;JDN&G5N3Y6YX5k**9gapEE~dP$xc@hrn#Di83PswJ6ud5Cl&Ja|z^?z?k+EiRKBwyNr%E;H(cTi$>52IXqUZ>!z}fHI_70{q?Fp2(Ss1;O^m4w5HtO;UjSr4U|AVa?w+Jx{Mu1nAZ-J;t53!GJ4>)k*dvCdio8n=sEq^VT9n$9tf}n~_4yeDRFBKroTJ1j6ZJA@nEg_Mxmy5}PMOh}h<ZIwAJzfZJTp@}eyBvi)Zm7uUj<N{u!kS(wywocuFmOPnwApAd1o4xF(;3#-xI@J+P+z(p%MNsRZ-pVz@s!Z4&wKw2Bvs8{j~6HHS#`E=Mj<|Q0VnGHYy{&Pk9Lr!Q+_Ap3;wxZGJcSE`f%zpY)!_@ktq>Zb<6>u3^Szwh=9|cz}Bx${+P16ilZuZJ+v1Renyq1=T>wgVCK|#_+iMgD!+M1DQpuH<6;2x7Xnc5Ih&zgbFJSeY0J<eu&JcTyc(*x2bzs7)Bx#a*YSFvz@L2;qoW@IzP%&kP}*i+n<RU^P?!k%xD1Rm%`&piuMW875U6F#>kubVUDq$<OrSmm(rV@WC^}%?Ydy~v;OxW}K!=ItWb7ciajY#!C5})hv>1slEmGo%J?<oY&vPO@wC&C_<B?$PaJS)g=NmftUz~&+dBj66x2oYLLBQKZ_<9VY{E*Qk*~nrqStn449R8Rf7{J3Nqy;)Q&%hQTP?$FbSx(69`EUzQ`6E@4{cJy*Rm}nav?lVaT(OOSs3&n@c)GXJ>G?=TJwJhVIe~kcituz4ppOp1xAM2cZ)OeWc}W(J1@nGn*9EVy1#mD?7M4*Hj%4&?ky+=4rAR3kJH-X5gIt3|G9PnHJ>d|!@}oA-uGt+~F74IC5zYVH5FnRHb!ZkAxEbH-Sn$|vR>g*pOtQBW9YgTpH%%5@1;d-%+JyQOL38wuRULVrfp^K=u$DtIJDrHY0_I%@aEC&?4?bL?Ai{11ja#{S2SJdZ%FEXDu3lNh-KE_GeOgXVWHD@f+^Njw{Xys@Px^f%9ZpR{fz60R(R49iwWazskJmRXi_6RD<Abli6T|`oQ(1!Kck_)GTjv*pf)yKEGgWa*QbJb;OdL)=o#Kab{`mo#GU<lEh&GBd4v#;4JC;<1FpG9r5f&9>02F2$u;q?^H4nu$uCg94n|?6qRkq)Pnu1#15a_ATYizA$bKZmqzye^_t+u^!90OV%=di5+2;e6ZPe%I@(59G8ofLK*c0el>1s$Y!=VhlOj%FC&_Gt&Qa>Aq0^O{X11{a06qzUTdS@>ZJ%PLm#>g`3_TB<JyK-iv|^rbVG<uJsR`N-Q8UlVYN8<d%2Nk&!KVm+7AdAX_{Ds>yKi6-&yFm=5B9i^xliA&f_+|8>J3{VMi4IowKCHiBkHAa1f1&kB12fxa|79-X2Mh6LNDb~bQa~f}ape&_$mEGN3UYedK012~(Z#h#{LyJ>Wf;c5;z_S&xt?iuyL!iR^3rt5C#=Udfu`%~fkSI&(X-~oo=AM{}3T2nbyHx#A50@yjoLQ1-gFbVIlBU;usBqD1;4ygXYj+5-Fl1-+NA(P7hYnPUtS<_4$}i);6;~}=F>=wA9Ci3BE*wO9*O(%zDTAs$Y_R5skffb5D<{oF0=)PTI22~D#<cXT6~`#VT>L=|ivq=_xT2<yoK_OdzJE%+^P>pTr7fWE25f=Qkyk3nRj(D+({9CI%C3?Gv{3<92*pfQCfX$Vixq2^vtoYGFZRv-(|>OCBocWzHOkZgl6~Bu1C&PMM7PL_84h$GW+IqHxphKEyYgPqFOV_`NMsC82yU7ngCzE4cPu{s^UPz~EKorGOQ!8EorM|rYGCIZ_tcN1|4lZAh@5(BD<|D_{ob@(*srA+7&(e%S+MYOT}mDesFjIUH7FZ-kyx^nK_nck?or8r;1weta5Qq>Z~VS)J6FgB;I_tCTAPt}iIV2&xxV2q_we{JWFyZ^_H@e}Fa#F#K`$}QOsT3)NH6!5QgGFh1m;J|?+D}&@a9qCYVb8iq_``VE$A}aE2zE;6P<4J7D=3Ob1QLzJNlHc2Ztv_;_Pr+wGTFI2*BaPylQ{bhH2YKNLBc(sHa@Fnoqhiw&rcDic|CawQ`!>W3iUu=BsDv7qzRkIptXpto_#XdJHFL@7%jBg>o|MD_Y2{`1SC7%7bFQej$o(Eq7`Hd1%vyqoq_x?$gL3Ko$Yd_IXYYN|@klIY9V2sj68m*sUSCWe5J1Qp~d1lWT1iWaOVXH_|wf3V>(OI12@r&bgaD)P?NkA~fk$Td9xs5!desxUS6KU2+&TKmzF|1t1d4%JnUvHZtkn%M70>-)Ta$ILd$_fFLd;g*XR79P<_r;LY4cjkp?7ES36kx9{Q===u286)XH|a5OZ<SZWK>@m_baZ$daX62ql>^1Msa+iEHru+e?E^MVJpY4JCU0?+BphKU4i`S}H6Xhrho%0iij9iFopexyGHvKa`HfpHfTAAhfrq!B*uJVj0;tdHto^mak3p}1^lRU4>Xx{wYju0sj%PU|_6xb5&3b|CISk>Q5xYDqG%dCCaWJ&XLx@>XzK#$s+v2xT=JR`$H8S#&BNQXAQW$Ix^~x$gip9pf)tNA(7f_IwqH^)eY_pg9B~Q>!fGk$$lHQ$N1J4mRZVC%`vnSysC^-XAn04z?HCV*6l67hw-7HUrYDe$WjC3A?is*4kxwwfKG(<82@w$*;c+|H7_s&#h$7IPDSV1s4WM<k=Vaf?GvP=ZG?Lh0$&xq}SPie;<vBD(>+cyWwGRZbZ?OPq0cVVP-U(#6PG3=zN%p#M}bNn!S&By4$q%Ij!`BTkY#m+A&LE1m0-7HkiDu;VtIN;Dzvqg#p&(V`HOG1hB^YQ>T^;C3ukai_JqUZFHBZNIZx&`yK(s`2?5yEvH8K-k-D4qAL))*gcE1;9|!c>*hltHg4^eVqLk%O8CIk+V&Dw<1Qr_n3rUbbI~s}2imU(158k>Z!fs|n|M+013nOapj9}#cu*MKD1igTTjE|y&%D2X@lW%yWWhTH1BTG3M4h0)Lm)z9l{;ajh6yAF8Qgzsy=gtSZRVS?_vR!&Bie3o6VfnC<o*Wf3AKD_k(=p5?L6g{?p*i+;6nnOPLQD{v0f}eOL5-OI?}y&D3vwea_UUJnFIyr=pm!|q}*2O3<6r*fqxtm2%I*T**351<5>kmmT*PmJ~ORF1Xn*GW+?-RJrwn%B0I#4H5{>Y=ITm_^%FOa0{oUd!8)AOqgLEwU@lb<w&O71AQ_M<R8f|AxTmzs8;_Jt5YTHlBqD_D)7zD;y{!c0RJzA`#_C(D!?-uu8AqxPhGcJUM2_A-SdsF_NIaz-&k2dI$FZJ3-)~mbt0>b>jI3MiNA#rIH;P(Aq9==5P3!&tkq~}xM^eA?FTlGGUq8v|2z6muGlbtotWVaedCIT%-E*dy0quY2OE}@h1tNfLmj;^Ni7KrbVtN>+aCLkLS(|`t<-q*?o(2l_7|CG8BMt-FeB)NFy{aWMg4Evg>gFKE9|fNx&Ro9I{G|n{KZf5aqikbuP+<7z!Jp2n3^I4rIgJ(Jul2&Z7080kEba~xilRKxrceTocs5@dNY#0Sq_;hSfBjmbR|E3Ll2LTzsj6$iLyna+C|j!f9Sm`$blH98qK?kZJ<F~}ICy;}J%4u*);7Xqm<1DAh^;7%!=ro!X1TFT3#Bd+?&Qh3;8GhVC1tpUaD6ZJ+L}~*`GMB60%^EQ5iQkMt->n(hOTAYV1vT%*&SShTd^^^=zGg|!%vd8(e+4LL{d%ORbil_pv@`vak5M(Kp_V2>j>4EV*&Tws|3`RoccHHvJMS2!<t~h&oR)55?s`W88x#uF}bZZ<;=8LE6WH;p6ki1Sj*T2=>uSCQwZ}|XaWX6Y^!$!c28DzrSe4Pvj{})Cky^A6oGVSFqPLmqzHIz%8-`1_xM|8!{>ziSN`WIcEMnoeon}iornX8@K^xm3Ux|M4+{6uPRS+$hVYk9BG?&DFG2(6<K=22cv@+(!8~hwkvxxQ@^j|E3`+B)5&$#V)vQ`{AHlYfnMt}ew3M@&JdT!F{wo6><~Qvomqn6is<5I2cjc{Q!To@Z@*oj1x}zzC+ui(ZXbCLjMUj1^ce-}nj_Y>s2yZU65$L$67=Tq%!3yx8mzvll0E-!Hps0uFs`e4;rd&!lcy7pP-pTC8m8^Pp4YEl45fdXxfxn?57U-O_RXNbBrFU0lAcXlQa_myFZ^4r?*+zH-?deHfMj#`DVnzLjC-$zFLjW@o<)GgM+UXF%<OZW*_e8YDHG?zJ><CFy<wYkk5|-0yMb<!rs)-iC3s3hYs7e0lb!Xj9qx2^?^A{|=UdlEAqF&iv-G2RQwCj!x9`K@?ba3xD@;$u6eL4%24a-XZGY(tjW@>=T^B`hbVZ>j!`IH*p57Fhugt~%jZAB(|2R%&6bcdWMo7bbgnCrZP%L>X?9Xu-2^eC;CrHwuljNp(d<%ic}zH2`!`nHuDOA6}+=??;&v+Px}{d8wbzM*74>{eWo_QpeGmT~mvnv)r!OJc>)&c=C)(YJi$m)ZDh<aK->D~}L1H;(TqRUzMJMkB%9)O35_;*a8dZKDPwMu4x8IvS8C;`<<(I=SM}g!bfX$g^G2GCfsv15w)W3k~k@6tMy)|M!(L$9fqxyE>!F=BZ`_=K6|6^O`NNt#glg4(qK+K6sDpywGG>D%TEU$n7jUz6AdwiMV$teJS4xuy*FkMBLlzVwIvYgM?teOcDn>76vem`p!nqkS|5FE$%C;UDz$sZEA2UB=GRAEeugMuri{?787Mm$JTbwa)Nf1;6&9JFk7;_AuO(wprY9!onV$}AOiC6qFH)me(Z*{fh-`{h_Va7;>7yQeuXZoV^yz!z_2`<hhYsRh~$&;m%ZE&TQy^n;$yX}OA>{&VIxS_^Z_vBc`uv4DDn^qr26@8d{lFy&D#mL6x8E>pRC%HtZ;<$)IY#p#VdR$c%n-2iqM2~W4*P<rvTI_^3NA4%lp#-rvxFSX2S;@rwfnH%e!2pUkh>F)7c6zB%;fg9BnM0Y=w=FQWc4s4e4PaLiKqA?Xo%L@vRP<Z=%Cz8q$3I*(#YV^gtjyeV^xAWifZ5umH^<DBV;#u5^0|(p*VYG4iH6mDDiE{Z5&S)zW*eH)c!rSs(9NryA#}x(}MHZBbgRGVN!>Nw~%k)l#~{d|!t~EhI|Y>wAR$MbpJ~5%JMqgphId{l%I$CCpTC;r_3jI-I=LJTebB!Yt?M7gP9NpTyKMc7$bd|BZ!gO^<A5*--b=*#RjnDL}*`hoKaQ8OA@3MhmJwSFq{I-$;?MF7cVN$962cN~il4J)d6}OEkt{T`!qwdF+8FdUG|2;Mn(|v6CpaT?jc@BHqNEK-36N16>r%>0h+b`&#+E4?ph;+E}vq4OIOCN|AUPMG$Y>8~^|S0IZBQ)>L3V@IdI)iyxh?76J9)(zmst`UnHH)oT9r#w%)f4{K%uEjpHKnA}n(nNoUFl1>mVPXGWF063!onE`<T{G_HWheH2S_Lqzj`NmVB_Aw>;MS;I~)gNMUAj1I-jcOl+qFTc7l+|aSeIzRkT85I*B%tpxbjd6z7Q<fphnBOw$D^FB&?xA4cR5_2cVXDqsxHP11~Zvp#fn(Xue)I;G#a-Zj9uNw)O$~Q4$M!Qiw62r%3qN<PePK*SDeRTNk;O1C|ikn-Sw~0cd>|KZc_~VnDpAJ!j07h2<s~wO&PGK4Bj+b=a#=RL0e>jwDKxgrG1`4DHp!7=qZ(rmHql59hYt?qjDh}#zq{DN7WOeJYjx4m~}sCT2&c_^O)75==UiZnqt^h(I~-uys*WVHy&)dHlB?~1?X`6n;W5VL~b=2P31xL5hnBa>{X@A?!QMz)IP9Rf^5$t<!TkXLTJyH_L_#FMITLr;(7i(o{MJ_!r$ZmjeP;)J)d!QzZds8KN%YYKNU&WPUtaEMX{yrqe+O@{O@kQA0_$_5g1%D<scHF1Pvk(9HgEFsVo+3Evu9eBBsaKc!W}g!;}w+J~of2<3lnHQ$WOJqk#f}j{>yJa_|@J+*Sv)q4Q%qfKLh=L16?}MM9WhKV*kRNC)?=gtnYyhL7D+={uPN%!qvwxAEZcEnE3T$y_<1(>ZlIlXI(C>(TWV%RY(fO2-?UOd>`>d7M5f*cDuGp<+RR*LZT0PWRN2>0?`6mBF;Oc>*Jpv#H5?hK^~;e9CqXxi`?XgH0VQBhg7&G;iroEgdPVa2iNt*X6ORgL9vK&^RJV`*rR?7W3HEut1dBc4_CsMiB(ktA=1!+Vw=+wr$(CAGmFA%iDV<O9;KUr(`OzGY`64ecaZY^8q<og;3HW&w}j|-H#C!j8XacPA0iNwOpMOs^cLdE!mrAi(1p>si8s5sW&F=w59d6G)?G1GtQ7Z{?tB6Dt$=iDJ7HmA08qvY7&6*?E>q~ZACekHzH!B*tgYZ^TuTlGP=)Z7`L}ba(G}QuC+Gr`7(bkdrob}Y=<?yqekLHjvx$S)c7EGT)C@`C2e#xuI)@FT7{vV)ei1RUPm1WG6}~pOhb}5te45CMpd&Q8#Emr(v{H1vwBuElHy>%ot*XfB#4YSROi-VQspn)N3V7A?DmeTEr<dOPH68(!m1$S%5~k_JSh;7O9-RMPeu+ov%5Ra_~eX{+0dhjQ6dg!p|m1^IygYOmQ?$?Ln4|DU;A?K7`8LiPfF>wqueQFguA=y&^NiS&^uS7P;H+)M&xrD=Yu`H-bvh!U|P#O0)!syapcX-tl{(jy9@HvMwFkA^cUGDbk97pT}8!<!)OBuUTCP$`?XL(hK%vGwse29q1R&fgORbU0G@x*v^P}cW5}0E@<CL^Nlj}#PVZbq8E!YcsN9W9jLyEF56A7r*_PcL&Q#xZtI;PFtl(BV2DvdwJKen_WQjTSo@P&4M_Ls0Tgwvg0{5QBxhX`zd-M66PzXI)l~Y4TICYY??2B3IDW6-?CrUVP-so2AWZ9f8Zm-t<T-$xmy{bf273vcQAfZI(@+3f1N!!$e5_SO8Pc7Lvd3%s|zV1}KvbHMgP&nz8)W-*_H?%EX2MV<y6&0`T?nc^IXvIf~6hRNg&LR`%dHE~TWbASGDt1v4M45V;JQHj{F_ct!%#)LcRLUqDuIn|WQ{gn@w3ync_J^E0AIbcYeSYu&ZOFfeGvSi1NP{Y3Kv%}~xnS2%VCdV0kYd<J(#DgSz{o@)S2aNNLNYK6`#cmu5f)XuRjk_}uX9l3p2hMa`c&K&)HJU@11t>FX9jMH0+dA7oq?fnpKebvlBx8c)e_|by^B97D+~4p;sC%s2S*1Ky(2eqQo$KFn<@kDezvQUP%OVfc`ilC?|EdM6ypdE`e^%Lg1Rh;L|Q^C8rj6gw9(?<0RhX0AJR{TH&r`&WnjF1QRifJ;=viZ%lMen9F0<XC9UUhS{=@QJ|X*d?0u{~C8`&b*!Q&I;=@J5$p-29^Nam(0rH?^Zhlfu4Dy7nCtam?LyYqIiZ|>z;b)yi1F<;i{{Q)CQ*W+%Gv%ZQ<Lft(D9t*=gc*LNW|YOmTeOT=OfYLyy_QJns?=A!E#ib>F@i&NS*x9F<yfr~-WQ?5s5E+qa|8r)FaQ)5A`pn<;dnS6&axO$`vLR-#}Sj9h?vFAA@e9O#qo@T7_h(q128Zk7-$Fpcpref(PS-i^NhC=f1WXSR_FF?qfZ&g6xFP-6S$-rRM6!;P3GbfeU^}}w^6zasxCHopm^ewR2L&6Ku=|Hk`&|<d(cUFwv7R8VKuldoRlOE>Z_92)`7~*j=tmQNJ(Qvm$c!TDq4RHP>Nm&nx-*EA0Squr>ZIM_es?4V8nH^&SLNElgUd1k?H4oL!LFHf*pkuQfWI%C5x`Atr0iwsx?(}kBi%mZS=x7y8GZNNC_u8d;nTPE)t&VlgM0&S-8s^>GqRq+!t8fSFaY^4;>JQ_QU{w=hm(?BmgJpf@pzfv^%D5w))R&*lHaf<&zTYe9;Sy6;c)?%NLj2ezwGe^+YmJMzG4wi)GjGGnvc-GdR*jxn^8vI7A=EFtt+Uvvpt=>qy+zSVbbBW=1vK&Y~qll0;=(SIh6&TEzL0MJF0;H!grKCZR@9HADz`YbO!Wocm^oLMcvED5A50>_khwdSUwD^(MPQv%P-_Z7iK6<i4SiX&d{0->@--2`c$80qQ!B99#F?6zM%025Q3QgF0t;#`jhd3cMOVI$rS#(>6BtS1y+16;>PTK|<OG#P=WlD-DKL^kcBW$)puSbmG3Llbk}h>nDjel;`LV29ly?fR*$PAAd+Xp>d{kx|+-dlZfEVd6<Q6rqjL?^!ZOdXL{~j9pK+2zka3xZxw4{8A{Gk;$DQy*!Ca;2*g$VFVOHK$vbo<P|ZRfaT?42)d?o@`2qXSO;)3NEhlIJp-$lr(Czlo>V5?+Ef>sY0MZrOI)$$^)NxtfT{X)7FD2_PBLL3X!_t%VAF<qkI&(KzMR_oI8NYPYQ{NT1Uw(YcDt>q4WqWMHVzuQ;Pnsw7ZaT_|7i37|%hC$Cmw!@7YyZQIf_K@-HThI+>MlTPrqH#~Lj)m66G>NFF8K2qMSC$^-yYmgYH*P|oACwbmN*``>5xHmZUR3xZNVR66R{%!SBb*aSP0Wqr;c7>Je0}ocAKO`BXB8WVpJ-&#-TFc+u|&FZ-^l`Ppy&uatzdgoSKaRP_hdk<|y!|#)jP_g{lVll0+jV6xmuzR*W#*@WX!8nmq3U-|X8HWa~^OG|{JzQ)Svi)l&@cTo7vmsz6|6DgS0-!HWStbehGbnOrAPM7D~rEQC@oRrj@jpES=X#$!iLTJw;o0mNesLxlqibUuFd&@(Nq2Y@^w3lX`9t=0NoDbvo>rf8Z4LMG{rwDh(L!$DLyC!Q4yxyCaKfx)}Vuj?80t)MPyii_fsok)^ypmx)Qu{Z>NZN`_tx4I(|a2`bM4z#+7XJ5Z=u<Y&9%OD<h4w?Ky>>>@lY)#iJ_b~~#hzO`6i`6rU&PDiaYI-3rfUhWNolj!(6Ox8L9+0?^N<D-`7ilPpd={6o$67Y^VJebnEHq`n(A4<XGmQ^FWHPg@Zu&tj@w-1FX!qSJ#+3Q|Fx7Xlg|ei;Y6e+RA(NJT$Kj!pk)S7QL{y3>JCRpSsHlcigeFnS)V8W|=D6P&_AIlp1casv#lmMtd4~%u3|`l$v$3Zcnq&r@4p_z2>g1vr!6MYf?dH^dY%Nit@OG_MPze_0e99@uD4frw+qG!4Cra<pFzVqpsQ25c{<a$8MZme|!VHuUYzhzghlo}&5elx*AC0wlX1&H_8H}o;Etqc9IC?xjw6HG3E~(GWy)>Gu4fnXiI!V7DF**4$RT!sj*Me~Iv?Yd(t+5HQ^&FX?4|h7M)x)KMONp7YHqAHeQH|trQE*yS>?~vv9w{Zg<7X*`7rvJ`Am)Asa(Y3EwekSTs}((#Qdm}Yu005mpELH|DSTtoMA58-^o!E&bH23WxWBS#n@9Vm0APxkF<9zJ9tv1zGT>)lu=$}oN8?wgY~*%!P*Tcd>#kPxg7444P8^*_?{Or&OCDO=QVsbwF8nAH1CRf&*e*HF!mBVZ%=e(Nj>fiR3gsgdv0pOb;STtZ^~RUig(E#Q2F^Z{@qmCvsU^dzp!eFDuW9Wcon)^v|9J=~cRL91d||F*LqlFP=))93CX`aG&3tO#Jl_$j<v>O|cY_I}E-eA^d34GWE|{(Y&WT`kl*9XbMlQOSVkGR2X*`+LWTF%~teA#Z&;R(cA|)xQudod}PIA%8zNOd*1=ua%lY7S7qIh}7I<uP2^$w6(x?1@0U6!1nn-wsT#}^tP@>+2~)G7P{K>e))?LAfIdR#m0`dD<@{}T2FES_AtC_9-WVh1-`lDB&s7cPZohC<6QV%Bb-c4bKCWN5`tQvx?jQ>y9Au3;SPT+=hUwihH<6+c%<5Gu15@GtOASh(l8P=2}x0_6UIBi!Rg6WTOdcsYRKn9HLJ%GpVwRo{j^A(__tEsJD|04DqPCa|&y=eLOL2{2|G($CgiIO|U{Tg9Hy9@meR`A@TyD`K?{Rj#M>blh*fT2@sM0pE!Bfa+nRp4r=c?B|YjDeb?pBuaO49#%wE%5Dj6^HMID7vQFyv2-u44wv+8|3)qMMuq94JevqII|t8#M43tv*#>WnD-k<Z5sS=xUSCwy)8J|L;A@Y!?L=uQmtyR1eR~jv8CWiZB&XZ*`yechn7YZb^JQo;oL`Zgpec-&by6}N6E)mp2meq3&ImWoM(Rk3YygZ*-Lggc)G3Wck#XUT;G3B&@{fZ0f}@<l)afQcyl9*$*%6lHq1shl1rQv0_{MnUFUb^h33Wd+TJe6a8TK~Q{&xov>oB~-4X-QnI5Z61G9jKQ1Mpviyi}#Dra44Q*H0USrT5x-eA%eryu<_+&nrj)VM?Ys*aL;^R?HOS1K;NqHaVT4ezx&L^-kz_sa3sm+tF^51G36+fBkD_cFVQTc}3LBv|E#Td}To|%u6>>z1`tsjp^s<1RzWPU7<6%II(Dw)=jH81RC;RP3pDOqhn}nw5E}BvLZ^rP2eNfEe<lAgh!-l<}Z)onP0GSW+Bgks*sDL1<pa1r1zTi9o3t5pKYlOu?sUtG#XOypJWbk()~%F=<S$qW5y{RTBpdrkKVkn3^P#8YxvqCV3Az55lVCcohoxy&Leha7j69<im)AgiHAGKR{hMJR0MxbEXaE4l%M#-a0jB$9)ijYL1#=#$rM(0A7fKcf+_8xaJ)eSE2n(3r?GgbvHnq(K}U%{)TlFxlb&}8I#dk@NHIgb8IY#S0kHa#&guM|SJh`x629s3EMH4vHJ}AWo7xvRpat8Nmh7Vem?!u%bp>&KZ>-=yYYMGtOEKNu;U)MhNkz=C6TIZuAZz6ZCN1kOoemNbI&+0T#-7fEuJaGQs&i+>x6%ZYlVS;-g+Ka+AmvjA^2gPSA`z<#DAQQ@nX$>$*&fV|tLxI$5&%(O%>`Et%%()t$fK@5AH+hR#f;7S@@VC$?X*SkoTB;=(C!54<ap00lHb9c7(DRNFiZ8#kCZ6a`@^5Wds~>bbyld3<{LQQKuq(`#K_paRFwv#Q#E%9lky^T6-ieERC6`j2PCt?>AA)sj=!bqCg;k!B!{RuQhfcG+o`$Q=7R}z2=-+ND3{z8^#{%QrsfuwYcQ#l7?#S^fS;s}7Q~tzd9-N^mNKZKiegPMGjKz;Os2A6Ln4oA?|+>k4T90^O^HVSh5A2?`&Z2d0^|c;1$#G7NcdD4#kI)5Pg2*->bMGqzX-Q>vWrNwa_*zi*x_i<_G6tyoaw0U!_~Tn$#XVfcc}NtcP9WXdw}cG$UCSl`Yc$3#cn?yd4<czA~QR-saa;E+b@SKR&K6H5yO2JjDXN9WeC{Fg=u3F;W<&n(iMe?C$;>`N-b!UQ4+<xmLCjXxI731_gfBsotU^d#_Dl*2(QKhV8}VK!k7V>YQT#qG3zfialr|D`-}*{+SB^09M0jjKc{sBgq{-OEYz=Zex2+Nnb#@gZISgkK_t;QnSb5GcUk&Di%hG(vfcjQ<>tFcawMc8d$aTrgc>vyR~Tpp+?c*^@&RuFyr_4@DI*XoORJ}}X_ky96+5%MaQ-i)Zl5CnXj`~B^Vgh3w48e$GAM(O7J4?Y@&(V)&}*b!gVd=U7YWwAI{dW@WC#O2=s)^$)?BfOG|Zzz3Ojtdtjt<EIgnvT0nu7X@iM-F#9~sGe3AZixZ1asl)`^obe~mxu|I@B%tPBv{apz1k{R!`CvxX<Ie~zzn|Z8r2?(jXpdmIaN+ZG#%Gt#$Am2Zv8Med+b<R;MO^`tquhb<p8tIiPWF^wv!VI8Y`&o@QC8;L5Hbat=){{#GaRPx=ish`RRF@VI?UjECkAp=whL5EiDww2Pid?UtvupVZcK8ytlWuliK5oVu>Q>R(Xj$}E=1eC8n<vbm&^@aa0N(z-M5dEYc9>Ctl=X4@18o7)6O0d<<H5`%*uMtEUJum3kA@_`En|b~uop-~90X~fnPAhEo~o8)Xg{ihO;UiHe^%R!*sEvK2|=*jnfvwVyqNhsPlIPn{l7KIR@6JlX7f~SaEsaSHiE|Zj&|KK%7b0K_+<V<vs%oEkBYDpj5gje5(Y8U=ju30=-~(?>ytr1GJ7P6e`OMA?!2B+MZ|Y3P}V_Kj)lFG42d$mh!ruhc=-`HZYc;90-)*}-Ix7rm1%T=xYKdaJ&Iji1Xb;VyteY_3)r@pJ7#eLy+$VO-@$%qT4jnxF!63(cS57EN0`vR$qego#;3omBm!^<#B0&t8r>dB#>62vI;O9~l-s4?wR%ZKUcBKlg#Ekw+Fa!8%&)ScROvvQKRJ$AMUEVx*aUet4R2^2?<vvzLkZ(rae&;I1j`AY7U<0va-x$e8m<7JZ@|rG5`UovcHT+)KkY{`Fls+#a9Q*t0CF>|oDSt!kKb)JLE0y+qyu13<db&j63hcyyK0aAg0`Tya8fhkP4QGYU@z7k=3>Sxr^AVhG_6(aTrVNSO+tUIi1uK%ARC+Q=1<H%C-HiNj7x!DGq@NC#6e((Q(GQEh4>C||5n{t(<6s;1+{cpeBvSd=;NcZ(FWSMmuDCN)P=9kpdIi;;yXRFB1|;7lAXncNnaOLBsVKoE;w-oV_KlxWE+U^bw32{F<2x-UW!tql&EMtuQbA^f!c}MJ-0vX`<%H3<MUUD_Cj3S0eY~dm|rn~`n4t5?}y~g7?R7@o}n;`5@OdZNlF>bCjYRbx6E#11?Z(9KbN!0r)lJK87RK%jsJJG{|Q0}%C9}=O9dS@ntXqEJ&W2?FGY~l!+@&LF%Am}XXz3?lQ@K6=14d#yYFy0w@SGYw`^OC3I&#fOo@eHB#oTCHaB430F2g@gEK5TE?_tP$FI1_&|DG|BLUz;vb<g>-ihNv?AIva1cyZjB)zaodRM@hhli3DIK2~*jql0$unDkvckedP?jMMteaR%da2oEsUcNR7=13w4m^9B*tJF}wud?j+=)++}!bj0e1MKXn)`eh60fWhHCbWji4NZ3rRw>VOi`R)?F5_#B7g8WoVm$d(3hlt(Qj<|rp5HQ-bB0LAMTFn7P1V!_wQod;<0vC^0%|Ib5+^VyLxk^tA-Hr>R<>|`pjeo#sPNfh+b*a;H*P+Ig*egj?G`xxFZ`_%VbEIB*C#zb7M=GO)Y%p~u<+^qAT@UlL8^2JMvl`ws*i3L?kk{n2?2}1WJ4IrC^;1*=hmi23aveBE7O@0mI9||o9M|9iC`0tWQxP`t>L~GYwiFFj`52`9unXJ-{4^y5@oaFI3ZNis$X6{iB766KRHV;Gs`cFW9gx0x){l;1WQLN5K&jjE*P}@l8+yX%e-Q08+B*n){av$;;yZge8L71wDaQW(4;^2V^N$%67&L165<-H+;go`YEN!sWf)xWw}DMJhnacCRN{Ty!ZO^M;usCid1s%<^Kpwp<`Jk`AKAz&zXKdI@I=@F!w319q$)2nIF&j9m&Q?^sex^A)eIa0$ZH<(HMmMNo>U0@jS3R*>sk<vYL5vAg6t45AS%)#(Xp7hTF?ZI10kQ`0w)e)uW%kXurIWX+&>wCe-QiKsiCX{h`g$+^^7Xc4=E8j3B%jah<aJLEs51gAd`{_3|d^CPOe4nODSyNhBa&!T699=^%PU{Y{eIc(7Jmj5biO)CNDPc)u^Wt1aWn^Q{P@k3;#^OwxYU0u!M+Bz03Y{LG+^>jSrh#=Ns@{+0omT8G2$x=ow(w8{Do{^Do~8$a+*}_;S`ahrF(+3Uh>80<-sNuTYvfYAljdF*zKsHvz(-!;&B&f8@6t7SXK=3-Uq@y-Gi$MB}Wz-p~MRT;M2fTwQj-a05^_@8RvL1EGT4ly7?tuh`bOgH{0dE`R_8*4RDkJ!+%PxAOY2hHjGe5BC9sGB->=#~K8M!(K8zCWM@1cD1{TkVLW#wErHyEIb6-;g2&*mNqwK0R|E$>EP&MMu5f5m>V+G$rr7|Ucwd;NocbSDZt-yK26T%5xqUY)Mm#|2bJ2;2rjViF>!+MWm7nKSPXgtZPcLwdS&#Nm<Y}U6gv1B<KBx;#nTj}<KO+?D)KA=n2Ba<#(j~}J1lvA4q}L&URpXb{V7Hm_mRr+9hPt9iPnioqF;~z!b;@iiDTk~Y;@WVO^#_O9b_~foZd0$9~MM__>r6%E%NGc9>6Tv?O@-3w;mXnF73%~D`IWO*Vo(+Xn-eoFo<q9%0p3*{%K|_egMnMvMoTRk%@&1NgA%cq(s2xDk~xp{#LQtb@BodL=_B9Z*-~4WOxfz_WrRr=Y;8717Ux5B6tZ3M>x+&)UW=qeU-cBp&W*c6jwc5ZImX8rPm`I&MSgttX{_AQwlA&MWuJ#*8e9-V>1T|C)2O+9AmC}=?ri8*M+kSP3AGJI+SBP=vy9%Cz{r!(yLAru2WKbF1hj}r~)ddx(4$LMs!eC8MY>2PsXUapd9}wJOF6pUv<We^u8%OI)pPs2%8wqV5mmjhFI!MdbgRHAK3FeMMdRXnY=W_;kg<7F{MX^wHjzUlp41PPm<vo+el7i7OJsRlSP)#ltl}ZQ(?7yl694N_gM20dlBvff@m($8F}i)-!b4YSgC2yG9?x^mNuJ-G@w5xH0Bx#XU7^9$;X`x-)x(D<7$RSFXkE0YTAB%=7*q=VX+I*)g9dYWEEaeat+0Z@xB}4<0DGLSHrxS-CEJiK4)a&a3JkxH#FB%XhwDfWn6R~C=Vnt-+GVTFHLdE_Q0t+<>#@M>T<rj{91S=ef!1&q*gGm5qQUh6T;aWwpLRsWy&Uz3xB}c5vcz_EMAzmj^CPRC7{yp0v@(As^!ImCzDCP)HCv2U4SDRM@=8_Nfwvv&Pbr&B1AGZBB{>F4YI_fRd&;Y7P(}4cP7(Y0mO8?(K#^h8%InQN;qf+qj&}bcN2JDRdef(1paLy5J<gt+%)2(@}h*ntT0LZG&1VsC3gK#cAtc|Rg(=%4mNfkroNLyO;~MQgh_y3VwSfBx)UN+p{}^LH<QB86IM@DOl|tvma=LxY=sEr``M1|23cJ=64B+$!A1+6jDv)T@>_V2)@wO}>IhAiCbqWLGW(-1@_jT<$@<Bu9bNZuO$=VUL5pM{hArm(LbUTVUEFeNpjNB7j<N~db>XLe4sC?mleUs@=Y6c%*saL`Olq=B=bC2>zFR<2qr3ew4vg+VYl}x${@qC82R0d{%gFg1t%s)&j+ivtK!ooqP1KytxS&w1O%-k*M3pY{*l{dhR%X8iheqslzM_Mk3hzUG*dtuff0;PU=iW|gM-Cjp6AWiT7WABwV0&z119zKo{n(IrsXCW%=gQLig5{>E99UPx(~w9CSLOWMX=~1nxcLuf$)?2OKN(^relP(Neg20jF|3$Uk*-pwUi11wtRFZb>C}gRA9@K8<&Ze!clUsk1JMF=YkO2-dGfj@Hoj_U07yo4JvGvorFa>n7!8&b31#mSCh0O(4b4NOY{C<Vrb+HA7x~Js?le8;lc&|^L@nyN)Dd-piPbb!RFynH+>>F`cK;@@pL51_rzIXwm_R+p(+0`V<scw$A6y6#7mhIRjHBuN%<ToN?hHVCzV_#uFddtwz;3U55TvB%Izd4#+4AO49>uK9YYR8ZYx>zhM}&4tJnex2^ws;BR?lu7^?Kb0^Mat3>2eu`B8NU`@^W8XHVWK2ElApds=jHLxT^%`Jq#U}?_UTt89H?VM;04V%cL(UC!8Pb@;lAcelI#~^#PwhT3A-h?67w@zBg0v%*PzW@e8Lz)N?x_E8=;H%A^@dMSr!xMsyGs9#E9^AQcYcJO#p>)Cpfyi6YHKcsL(N?^M*A7#hH694TiL-?k8VvN{!g<OB^8vL%tQW4(3;@i@c6V8@mP!#S=4kn5`7N|dL?YkiaRLWSN#X~B<mhF4J^y0^Jm_Q!Ctbd5oga6DEFe_ckCkX(x9lMn+E09brW$4=9hXudi+)B&|HunZ<cU@HqZ)euKp#h_cBHDCn_rdjWgGb_Ub@7Wl$9p5FP>zP{4{l})_e{Aw#Vboi(&Q)Qcom@G8$!R4zw~mn9+`kR)wqL`y>5+Q`NQGsX;4IsgUp6fRbh7xnc@Z!;-|i9{3hbA)<k|=S#4hD=!^UmoFH+b!Kt096XwUaJs&yH0l)^V;H#7VVpO(6@YmVKL@COtzKP+W~>rHa}i3pw}d|6DjRfI-&(>ueSKzhV;t{G$+4{R9mwR_4-J~~gQqxMt`|LgGEq_8yn&2!YS3G#*+-)h5TijgpIx7hz%CY|S?T=?;0?5Z52yOk|WET;jC_m1DT#E)}n-!QkgfTfTzl(AH#W&1$72}@e<f1riy&b-&G#6(&V4T-b&umA0!O*W*RN#LJHz3L8sGyE)<f0aRM+6pGw2Zf=CJOwCD+i>&P-qY3yk1$%{3S1ekd!lHl1^V=Luo2c<m&2H((avoudq+uw$_}ISNV2lb>+)Wa_N2_B4K--E-92cRKOCKr%$J$Ci1s?~Ozrq71uk?&=_<o@NhzivaM(lX?7<)J0vWXZ7e9nqmLeO62&ec@!4KwYEqHZ^Z`I&FYmqcUXZhS9tUJuA?n2-^Wwd0Mp%mOr2O}$^<wgAf6VS%B#g6tznanuv^5ZtZToPIR?aXD=0f#3gFESffsAU-OD>^xGiqFN8d`2a&il`JNYsisPid9%|IOIAciUEF};2x!pguCox@|?kBm1MML=z|EhGCNLJ6brV^)e4yqom!YA*=NhmkiN>%R+sPopAa^D=Eoi{iAbFf0{JY!kO@fLtQF-EldTb$iwkHw)_U*gq?*+6eXlIRNk>jMa;QNeo@Ut+$$QMo(svY|bkex#5)+T0Id#PmDsr*WKGn7Ju|fS<Al@=-Rp4>jmjKo2eVT$G0vx7jS+hulcA*e0wBu|(OXJw<&^ctAxzH3?v58$wY%P8GEHY}%L=+WU>6CRd!hR&O&6INkMFAE!z72>MW`LGNhT&Hdju{Ou7F|PgKXE@Gr=zVYC%T_wrbV_i*{wCaEk5U^nbT47hyjR7!@(zeV&5h?nKhOlh!a18AS7?8dG<&Tn+I++c|vF##9QMgg3QP<!8_KNx`TSNAE(5mm*Ps0QX>qrQ7U=3ufhq!aUx{~oM0ACoh6GYsM#C);uO*KHOC!A?m`=c>z!DY8VDy515W&d7@_ou6r6RD`XYK?I#EJ`;Ng#Qmt%2>7tWa+bXyNE0M$czWfrd>R6At68itd;T8PI?={KoT8;3*5OFtxVbR^x>W#9!zE{=!;gBnJF*6*u)a|b=5-*)q+hjvdrPxgNLEU~SGKh|%M&g;KI7vNT`J?jVIHE%MFD+2#*<KG^usG}xf4{y+dkM}3|dH2ntcdAAWGC)f9Q$&{Y#l+NvGqMWa!=pTUhU{JGK&^kFDrFHfwM=IS4nO#8IT1wi1Q#sO>R`*#t_5Ji^}S?D>c~ls%>wliMpBo77=sJkz+*fg;FkT>-)6<}G;x}3(W9^}A-6-ksy(VBjM$KsnO%8i#%xDTfv|3THsaOe;nzx9WK-e6B_PCOS{bRgF*`M0G|xPQ2;w0K1Cm*Swf2`9zHpdrJdJ|U+EM>j2tu5CbfNjyc!$Q-yOQ(tk*X<OFsoBCDx=Sm@<{!Jm=e>{{OWnhG9#K6;ebN*cxS5F=EQUlmwsjm0X<0717me{RyyQ5MFwIhu8fp~{N8m-f}Y8MzhHxEmjmV6Vc^L;ypP1Ph5{Q3PJF>~O*Rta=ficxFw6l0I(WhOP+m~%Cz^9x==%rD9p4OAUGbvv9Q@j1Nl){e&0#)gyz5c%yks$l#6K=rg2qvBSzDlUs6bk1-4!-#P~35jGbZe~kxFVuj70o&X6YBXvd`)$b!-u{K9=TU<5=0%mK}u{2C86<v|$5x{9qD3K@Nd|36bLfRQmc^e|W1V0lFd3uXR2I``mil)DB%;a~tSqo^`(<wNj<2?^!`Y42B<y?>&0&&icR;(*oclf%ndt?{}n*0vd_h<Rn%ux~1MHe#iAEpB&f-6n8nxmYjeW#~T0|Mp6y%$dh=x*f}^gymU_-<qxWDH)t!RasD^!Q_+E(K9o_y^1o1<1cq1Png)*^Mc`Ck{lRdNS@LJJQ#!}ic_5seNRzz{XMa|T9)B+zCukq?${vK=dm((<)e!O&gX6P^0zMR4*?7=e*H-AD7p4|NM>`4oWaW+5D_d0yRMtXGYNtkRir#gbVQ70?kf$RD<D~34<B-w4JTH)!&c$Z|K~**4F~@J~C$&}PRz4u=+0vnRsj>j#ytQ^Hh4_~@^-BtICw9cj-(`g!E4Grr-v2UPtifUGphrb2hBeKAj5;^l;_5kLeT7!H>Y`IYxSX>6?bB{pFUcuW&fL;-GAgxw+Gh{sq(x~GL0z`Hob5%7qNrDmSw!98?<~J0JSvsNy{2H~>b%?hUQXL<cW8%ar?hJ8?$a+4=cYo>Or~QD$K?v>ty-LY<v1}w7J5kM3)C%UjfBp$X?5iyv>1{3#^B0Uo)!!9;W7NmYxnQ`;xH7qtN1{KIWC98>QR>{2F)-763FXlpCIX#Nd{ZkIt55VqY^_5Oot7K>+I5x`gmSs$D4!QV&GZv$^D6SJ}b4Ply)6PA~1?Yyt{5)o9*GDdtjI9b?;+Kjc@}(`;$ysW_CZ%0y*KGBECGDlvjUl>52m)gu;<nh6=C-#xXLHL1@}J#zW>#_$-ke-#&MIw8WJuxasQrgFV?z4>FKw2_;6vPXTkuV_ai<=_@ypkVLpjamEyp2oK-zpWUq`VYQ%`0NblOp4x_v&ci0vT&_t@lm*)2WmMOCzXK2*Mv={mVeAL_LTS=StVgw<C_mKZid8EyZ7VN0`_qb`oL`6`n2jNQ@@EvqzN+p?L))o03s7^WmO#u_xxm;sg&7l$ZqYpelR)uF6X>nubB$_{!NfVJQCl&O4+ugI`*xM82aj9P8Jb6s1ellbvmz(3fm)b>=2@F6V)uNpMlV6~Hc5`saN@ea;c+{o`4b<b<0CvMkweqA@{v&sac>l0bw!=vpc~N{1;}gb_)_+&Hhc-F3IHe5t2m@I9XMFkw8w19`~sf3OkFpIFWyr3fYPf7bHSl=H!(E`tRa{q1Q53Sbh87rkwZ^GN@GoD;<hB1h!Odi9M6iAUybl3yW+qFsKoezC=)P=7F;_-Q=UNo8*`N@^5Q_~pfTi_aJu*}MewA$mnV&;k6GL}1(QM9lAvQ}{}h2o$rxUY?%^hO-Gu$j<80`;J3`#AagxQFT&|=hlrfTx76RFvbv1bsvU4N@&XM*Hb@xbNp4p1X3s=AyUSKa1FviM<&c*OWy=z5(F5H3!DaScL!d4FZb^rT^$r#(DfabXr;iioh+MpoZ>_{N%+hza(eHwRH45-^^w?YH{M3g$e$O^rf!ptY}9dA8Gu@HjYQzN%^+$549JjEsqthZ_-whaxl&kI%ghx7^Qfn()p!OTZL*6*9!E?9`FiUB=X_^Ufq-Tp@<kYaINhKKad+nZ2_#N@ezeMB*4Lo(=>L>XUowt-Qax6y9gQrrB7Z}V%zivNkL14nr&sdjxCe>U4+6A(6YiIJ|1Z7tiX8hWE22q0$)NyGQ6VvRa^cOd{SG2Kn~_9Po-%cQO6Ok}<LWIT;NecRtfrj9oNDmSsn0@e?55O9FN*q`)zck6Ek4!sahLsxbyrD-x8Pg6q%(!0aAXyB$1|H<&ItY_3b5S41<XeAS2VigHs;1U%N9St$wI9~uT@Urtvu(1;!T-^%#oGJoryrP-LoHMPROo>~adjU;KpOeHds5~9z!N41bw3Z9LNg8glb8B}2L*W9$7yKbkjR8EVvtx1v)CH$^#nbIC6{{f1F>T~K%}d_(NC)I+8pg1;|7<b_Lf)k}Mwrzjp};kz`Kn>bF7W|e;Y#>`K^s-9tw%g(zq1f1?&`;njPYiv4{GKwUCn^{@2z@Q;PVMTlpM`=-y)PKfEyt>*tNu>|7Y|bxinu%>uPAI|NaXXi(;r(#O6a)B%PJ_)c;&i<wfXk+ZyB!W&eL>e|`R!R|U~SgLTBt)*y1Y^UJJaTUL&!UwBR}Tk?4OQ>MII!vfLx&3&d>=AB~<XmpwW>0VIKeeli4Cc{g;=%U9mTDtbgXoOp0jvwwLT(bJV+-N<-swC7Tmqa33H_#9OLNLeV%~N$fc>2~};>F9Snr$?HYv>F)5+yTzKqA+#6{cA)hRi}T`Hys4j(-rFy^L7uk{0Q+h89d~KZ*USZw5~5hgflDG9}&s8**qJ{{G=nf&1TK=1>?*lX9w}YuXW6a?L}%U4*2}@I}@pUK}ZP!~&1EI(1DN&%zwACE~_)iAW1k#t@<Q*guIt^0nMnpJyRGE2Jt&aAKOvPMA^R4epvlF<l3Q|4xJRommD<Je+WEOnZjUwB5L(NnRKe<`%S5$pdNSFV~Ln6kiiNMDhv<;p2IXSB$b|OzqI<mJ#XbPtZcuPb?g5andWt?uk1?>0&~KhP+|acRP@GYu{IF^Q=1t1<UA><gyUkN-<<~8x*OQA=_wkE|1xoTQA<67ph?8R_sG;uK(UemoMmnrNj-JZrWg|!P@U4w9z)Re82~}|3q&C_?<5h=%7lP6;4?mPSv|z<&GpDmjz-}#&<$G1cheqNhqJqP|4(07Hr%a?qkm>bHpU!nH9!pXfXC+u0h(NLbXve1zfyi^*%2{RuEdt4ail}D6+oiypH7~U~b|CkU)^~Qd5{ZL>*O!75X6ON*N_#GNoJo?bpDUJ^C^=wzOm?xt?hrosn?{ywu!br3@DH72C*|xJ<+of{DGVRtYl*77JvbZqN#>D7wt38!&<I{j3>3MpkA7Q%GcH9VOqRher9T?}+|@9-5P+>LFMO77^Ln<D(@{rCA(|?*EVlJt3utT5F#C{GemURv1Xy)`sK3F30cu+X45Vf?v2&su}ZdK-fb~d!v7v8hJ$ehp~TGkj1|&qAn28(0da}VsJvroKbP0=eaV6{DGk2=9=RKSs7ePK|cA2r7o&>#*@qBvA6kjHv%5A5AO6p2)1@(YuLlq(N_kE8S%u{VE_6Oe1&|605ztd_RSeC)B&<k%q2n%(UBea1yEKEzNR>DxU@SBP__%VZ}4eRfWJ{p7y`sW6nW8z6vtF=(b|(NL0<?VVM+?13}kRl5?=R+%0|Dh-~gUyZ!+CHO$XK(ED36PG^O6!`!5NCD~tiprTj@1+674f&vIesh}Y1A)WC(NJFWtujQkU_^xqy&7n-Z3YqPyTKJ3#&+3kDmt|^-KjQd4#@n!kY%Dlx_3onb$<vf5t;Mk0sZ~LCUo6)Mf0F|zP?Hj@maoEjpxoJ4%CH(S`l5o5Z$t~2Y<#t0YM@!1G-w$snzjfPih{~;`W4Bt?inM~qIXtvT@c04`Yp)Hp9P2DZ|0ZUP%rvT^L1Ld!y{?AW<%#Ih85P<*1d=yuJa)#uy&AGIIc;Fr#+CmhCo!hn?nGIj=`iYF1$%p3H3n~uN2N$|!A&s}f{<xys3&)>;Zk8Prr8-$7T1*zSofH5XAb&7(yN6!POtw#tiWFyd!c0ptjT69*X{>wEDB~w;cXQ~@zH!sidWf-is~bxf+FWz^zmO61}dGqFtlYP1PdIjQVQHEFP#Jz6S?5V;zyO+NIf9<RM2$A*G9f0Dh($>qN_!>#vugsb;iDc1b80*<(U>@s8bhiB9&zY$*zbN3899gXWzI7wY6<ytWF7Q8qcCp(E?0xsN~OSVl9<QSEa(bk`&3(6qF<ojX@5ry9{^-e0ThtTo)N04hz`xdx6;M6Ba5@;P_evUS@s`5843Q1he8VBi>E|h*`!wh25nQuF|h0NVbGHZ2*q*5$o}3Momv?1pHzzozPJY+nRAg1pTD7zzOZVkV8GnVQ4AmvP{i~kw$gdjM0)lVC-8b5mg=1(I;JPBnrcwe2?Hu7I*RXb<?xDKzs1P;I5EmQ1om7atwfS#6r&r<8g9E-W<Vpjg*jMsDXk;OL%Hzy&}ysu9h*TSDhV3gq<Xi6U&5p>}y6TZD_9PcG#HS6!`z>-YV=oNAl3oGZ56tV!0+U<b-Sc!2%R9yr<GO=r-iap`sW@c?pPYG}|JCNkc}NSfSJ@nS~lD{!X>PhG?kLxAy9peoUN&Q1N+x$s|g7Bd-obLTzMTGDPBD*Y<>jz+L{Ij>DL4U@iyb)A43Rs-siJOU=tI<mE4}*}wzg!0tkB)aOK3t@JU;-6YRV)9v_?+^!>C-7_UGUHG&?Mf7Eq=0uffyPwblMPwLtcf%~pxSyM3#L{#25riz$n}w{B=khSsC=lcJ;RSp=o~@pXn{i&dD)vxV>iokqD4Pg_1Kq0{gRf*mwTg-_1SAnP1fg}5>=1`qbmb~WGg@eAM4O!aJb5B0>pc~NlzQ(h7SW7g5@;Dm6PODA+tPu>NP~0@vLzC|B~^9CxJU^klhCfiu@%YT1Y>#RtGA=;_Kn><s8fjTbNQUVw*J#D24{XrB_SmR#3+|haa^)V`nbanB(^T*=^t{^4F>y#Rg+qh0%xWy7nS2%WA@lzEOiH!;vx5f<bj~i(Z*u2R{H`WW!<KWdjnWBs*e22yS>GZ)uYUnj8r+b_CB#TyJUHzs$>BK3F0X?Ig>08EHX~I8i;h1ROn=!owLlgSA63=mY(9^%tJyFhH)06I?h-|5#i)0b|E+qB+5F$=Kv?@>=u?`Pve!i>+Ma&Y#o#d3c0+|xmR<SXX$F!Z2F-D1R&T`@avTtJ|i%NQEux6)R8bQ+7`U*NH(%n%pzY<HzOSsCp!iY;I+-9gACNp<2}t%CC1^2J8jpRl=}Ft6k-Zc2}^UC_f_%=T@bLOH&(O;FW02xzd%CjSYcpZc(#VE0@WC)hpI7E8_4}SP2QDjnEI~Em>euT`H<51Vu|8bcUUMGb^^!T081tcs8(lb;>7?v4J4v?SN?HE$~@XHr=3tZ4$HR=(SX3b``Vh*0z-f*YodKf%{-@X8%)m!L1^Y^@2DJli?DT#ebznOj8=Py0YGnqZn4sNVc82WC~insY;Qh*VI=jSK?;<Z|6Ej9=H4*~=5Sq9xnf_h(#GVE3Rb7F9hDe3|KJwGVpqrjYKKjx`(N#@u}GDBNR%;}A$W*l-l-^SjeGQ<t{f_nJ``+^I)cvAPA0nu$+p=e^955v58ZCf=aZ=3Ef*)K=4ID9UJ|yU!WB%SeN87>SRdC4QsF9jLzdyI_DLK*K@gvClIUkvfl@?On*!Z23YI<w<FHGw$GsUiTtsC%ZwK;M$2S9<9*4-}pz*m-ShBO2(K_GL->40#EU)>w^=xOpwBOhS*6k>iY;(g{VBxiDZqosX>~@iax&M4{f_6hE*Sn9z9$8@=vlyDbMjrTtA}!!pkoXU+qNL~A4kS$H<b2u^49tI59a8bd2r9D*->Xr=7+XQ6_4+;xd+e(FEKoec^syKEFij2=d79dcUzhqPcxC9GC*~dIcIEO!NrTwGf^nc~f0ib=zL*Tz^7jG&0urY1iW|YB)0qcAjX2B(0|8}tQzk<pwazBet=@*(HAKMWpV(vB9okr_f*az=VcVcJw?KU<jN%slcAn!wxm1`WgFahNhp#W{d3=_gtq~0$ML3gpKe4ZeDNfWta^yZKA19PD$0PxOJbl5nZnVsVn+1%V9SS*xhu>{B)Y?;8hTxnItK0$Kl`Q(&L1?ToURKK4rTP=VnB1S*M?!aP#}tr>NEm%l)q<N2qe$uG1;M!t=~6;C41~u&*6OW>OpC`}QTq!tB}LCjgb+oviK>O0+cjrNh!--dwH4d+NyIp5g49;o=?(0yfD2NEk}@S=KY?X|@|KgipS}`TA&e6O4Kh@z3U(p)i0x@0FD4>tXbu_1HR~5jRY2Oe>1X<OJXY{iW6(0X#A43cbR}&(UbafDEc`Vm50B|aPyz*voF02nmYHR2cixHaFt6T6Iz3}RcL6wkiJ)97c^zmFmoX&ULjVQ;b~{953}o<`6+#XE8WSP}ZJ0QnWf_Rg@WDf_lhL1ys5gv$ccDDiwU;rW<F5nuO#T=9c;D&CUt1)kbwMG1MV+~oeps+EUQt|AOMp`?y@yczZZ>ZZq3$i@)0~mD?1DtD!~q)V2y9HnCC>=Hy_HALV7VQNWFa8PMhKXKmAV!7hQLzt6DIHDTjsGxsVgoLxh}CgBNyX>r5d?#e^yg*U4Ea~5T%wRt*A|9arI#ls`9DB;hStQnM?u4iBDekOTZ*X5ZrbZj4Q~L04EcS1|}8<gx_NVgGdA}4LRfOC`x52j$)$k@MQZyqjib(<q?^+$BJiwYC!bZRKq{35Cy{TF>*C(osG7}@HO~>>+M!qp~jx0(HuXjN>8+F@uZqz=-M+ba}wc`Ot}1dJou{3gaH%=s0nt$$A*VsFrJ@+zq!lHl!UW-)JfqP-ON4SO`jQv)9r=^XK2Q<lWhN;V3>}xm5oyFgGIErW8VSM-W(EB5Lmj~XIrO%IN7V=S|Zw#<#!bmVA5mc_i1z5<);8TpLz!iDPRatg<nE4Pr^1Yg6$ro)(VfPU_m>a#El}*QvcIj9~fMo)2tgF*(cm`)3K-FmSf|b&T<rI^-xpV=+H-ROF_htwk2*ZZg**9_O_((>-o0CS?{(vmio{J3Us%{<v7l#G?D0~mw0b|QLyS<&!`fY1A{evN;vjGzH#76Z`~_!t>&*>BV5dzF1!p6F|z*81$3nLpON?H7hQfULEgmBS#bwYjK<bf9_p`Q(M{jQ-iT;z5q+0B<k%mgKwXB~6-JG9996;UhVlJO7y)P{Z?k4mbEotIKTh6e3Q?;QYGiom_9K(3HczY}?%0-YKP5-X=S=1f9S&B;Ho5+{x4{3l2Hfd$Y8I{-H;e46jVOB+cNLqeUJb^#i5izQasXW+qu_|kfU5PIyb|6cUIjtAVG*yag;I!l&mNw^lUdifvXyS44dbFsPx_)()b>Eccn%AlZs%0Q>`7WgFJlHaqcaD%L<X%@(L6w&hiI|{wM50Osb{74vxzsKF%<)LdQW_gOwmmJsH@K8V{|M@?n3$R(lKV+?WN07rV8;*_R!fCp*CdMDQ$*+%|yxmKxnmLgGrG#G<k^_AZZsE$WOnQSfre>az>}+0fNR=BlX|zdmL6xHj4z9<pVBoR-;mpVppD8)>yDVei7TF@Mnif(aES-)$*le_#Ot`PqJ3C1@Kc@a#AcII?GtFA>gb_1%WzzNy<?wS}$0(Qmf}IEI*Z&UzF+;EW=^dvpth5dldSlMt6gn?wNarOD)ELs{cAx->_Sy5XM|-C3n@O8j<Bqc}#g{Av4E22lI$1>(Xj?i4{M*Ojp7STfu9L%t)viq@(F#)V4{O{M!Xj2Jv1`Wz}0cih9mvv>q|J8ajCl3F#L0Y-1IN+Q~-><{XG^zLg;vlBzZk>EFxd`9)Q<w=3dAspX?*vwn;V&;|FB$U0A9xj68R>w++@NF6M$h33o#64&_tMO@=BTq(FxufR1X1YCU&5u}1;A(z>DWg?d;e8e?##c5prj+<fizdZk9pbqww?q_wG5-9A;e%kTKzogbO*;00bQ$#hV`ZdKp1}C&&iolGq06-NDn2Cq&k~Op6Qkcg0$NyUvoCaY@MhdG)ml3xX9rtEp3G5Ys03VZFwx3p-NH6(7djIr<KVUk6Kxl6)!=>y4RlcGZjunbKd+%W3JCW6jr#>hsZt?}DBH(Oq6hE1;?@AWmf@Z?jzw@Cn?^Y%l#fzAF5F3M_c835g`#ZUXnEY(-BSPhS#=_z~4UmYRmyUt#n42R(Yhvm*!f!A6M0yVToI_ztu=q-v#!vePPzV@M{7>~kr#+4lc)vli;x+&~?#p2#h7STrIEfQMkPmj#{#`_@iqKY@hHd(9m?B8@gx0)3M*cNl3ke;)PTVtOoSArANL(QD1Om}4jCKFs^*a-#i?2P_b0~h4m>9V)sb(;=pJW*=ZRpMrTQ!x8n*R86dq+auZ9y9{!0@2e)GbS+$k?kh1sc#MF1|F|rZ!#9w>r;p%H;7Yc@8;!`-(c06mb5V_L-Gx0m!QzJ`}$j*ik#V8!5O}X`2Bwec1|cHKCEf>=SkO$}==-0+uWn0kOC-M_dxBgFgw(zvz(p(81=iVM=p+FA1F-;C=2Wv2)^h@(Rs_TM|uN!^&60Iv$p5@(YFGK?&ZF9>CFQp@6Q7{6;LXkK4-HN7tAb(OGZ^9GWkm0Gy$(!a2QUC2Po{Em!ky40@C-G8V&G`2-gf3`{y2^^nC#1<gfZCQNW`^DJ&r!6U@$b-JjALM1zJYc4s=#l}^UZxp`28NmjoyClRE1WEfuxd6Ny`@w5qf{)jWkY1|8glk7dyKA|wLm(_+A<#&O6Kil<GnWljTdQ|MZGY}tr!2~1fk`tHWg+9~qggpqU8{$I<~XuX6^U*<^GM0fs>Pwx(5;{(5al~)NE$>;0zu%HczP5h5fG!kRb3&HkuoEHK-(WaE*8<qZ2_qgzTY=)ScrlBwme8v4}1sQ?BS}YraM@%4mae>jHz#>2#GQ^OjRbee(WKa{KDwh0g4U3;Et9&FY3PNf&s`qTYvq1O1j2mf`*uh37*Kmi}qd!0e|0b2T{_&my#g*=?G(gVq1<E)QO|9xZd{B9NeHdZNtQ2_!k8MUtxs^uZ~B==6@{ls_Bb*7Egg^FD}W_>gw+0&k;(J*foct@nOovz}W$cks!L(f{XY2hn3xa%TQsyjaQEADP(U5tx5QclOu~sc))*vIJ@yloJe@#HqkzJTlq%VGlkr(iJw{wT&Tw$arA7yyySITUNk51m3M`z7>H63qE0@>TDV9M%WL|$ys=*D(ET~Ztt(cDE-FTRP@Dp#J`3evAUWR|=XC5i*}Q`^YDK`HXVGJZA3s|pwmWQ67(mWk&G(UDsPBQrQNLp<M<F?*i@hZS*gJIz6)kiz*1LFUduEEuBSLXih=%PhOMd`PX)-No=7Ww#@a{pCx4k~RE~^Kw*bVi=42ZZJ&Hp@-$8rrIUiO7P#SFBdg7h6qMijqG_fEm2O)~8vVJ%bL%lwcHNB2nq?)}9lZSt8@abE`8+?Jww2K|`z;0n!RAmC05+0(O1_C4mr!G4}O{Nug5Y3HsrT}3m6cU!&!F|unLZ%RrnbQKPw-QmSK@w>w!!-igQ?F$SOIh$(hs=8u&jcWbP+}$(;CwwwL(WB2td9?wy06lwz`-7WX#?u;G=9<6~0C4}F1`dV$(e2?Ldm&?D$)0_@kc;e1N{{et27k@c(I{wRMXXucrF?2d(0>HzaMO?n(RNs)r}*A_r_cloJZBO6atKB|s;9|tZQ&Wfgb<;d!_)Wv+Qror(=tRboLu_)BUT9I%)Ly_l@h%fBvDrhQXX4cuxJc;fDhNxF`NorIf^(v3>bwy1|0xFnirIoCdejBc6GqZdE4X@_V}~{I1lIo9#izWCvfbMoxQdDMtl-P?oH+CegqJZzw6jsZZ}<2$$X{*j1U?*Ftp9d^<xgLY|T9i{bksKKgy_vQb~B{BcVP(3}m&nQFqkeGhQIRp?RrZyjP5~iB_V_P~eh|jp;ti1MP>7ZX%(iz8Z71P8-7q%HCHofHH#jwRanVrjX2W*{s%<TeD^-cP<whpI>@{D#q;+ZK(#<Df647u)Bxo*d~o${Yv7Q$3x24L;M%7q8_{sm&?8I(*x!p1a39B_Behlra$PkdYKa-0nZQyJ0X%b&<75($d_-JAUJk|R1pTh#<CH9%&P#lnIIz*@d$1|A(2cTb3pFv+mgt?q2zzpUxG<gekGGA{W6JSwHUymwbo#)G8xexrZQsnY8;b@`IP<*X-xDzpWm?oAl?4;rD<om&t;MkoH9Va2KMu%dHObz!W%nn`!KW4DuKN;V<K7}%=H4eM90S$5m}cWn2Z<;y-SmE9>Xj<ef8+@n>;gXquK;mjI^y~6zg3szSmmD=H@Vhas)>FC9I05(t!<IseXxQBVxlX2u`hDir2&#Me`-m@)7G??reVWea;`_vs<!YV{ul#Ii_u+Bh;H2G0|g8n#OWQ#6sm^=xAqF(-P#fo=?H|WJKG@@tTap)1z_FvkJc7_vYbtGKskDv{|LR+O}AH-}<SWa4Jvx*gIlt^6W$Ih}Njs8!H3iTq$&APeSw13_~c1iMGB8LfSMvMSbX*H|+@rEXKdo-?qKSnrVeqK*{|zn*cC}s@>D(?v5kz%&DM*Sl}iA^T@490~)J*K?4-3pqcz_D^oa-9NzS1Y#4ZmF|?5_^LN$d-A-T!Kkld90w4<RCCk)*)~IXx>Gy5H!-e@3b5ZCe*gRP@S_%+6u0}kL<|YhMeu{NCjcP0G8=+Q@qv`~K6%lnDH>Je7CidKx#p<CV47xcrLH;awQ=x8BT7XKwKz4E4dyyLH#-kymQ;I4KW8oV7V|1g>spu-DSL+9>1O5%vMr_I&9JSG)4YJ9?$G2-ZlYne$ZW5c~(G8BRA`v8;^}fGrS(nPuz9GKGr1E#IsSdDeBx@#jH;aiyOjd!EG9^$4raw{+kwILPD?J|9R+<H`wx8pfT#o5@mszs~SOwozD-t@&q<$&!1eFU`gx=&rOjMk4qcX&Vx55#}74XVQ8=vVcfUhV>yool#$=w^z%2v)c12+$`c;ka0v`zr@T(fx!ZP_=?5~ZSpa`AgIyqsr3sZY0|vC;QA8mM9bk2!*h9jO{pA81HR8zxHm-mHS^ocnS;Qn@OaNMIfY2><%76W`bl*h|#Yt~L3E^pV(y&`AsWatos1D#bPwj8(*%e*t>~L%xdVByRl$G-&bQYf)Me0+cvgz|9g*_O1+b3~#np#zu2?i2;{~4<C0r>Ugb31kXa&CEOiS?i7#wcX;DQD=&@*7oqEmUBOFYi|8x2yD;^R6F6iQi5RwDMeUdDb>gT%8J0sm?E@0k*~wfdhQt;9p!lQ%7h_-EK%g8cy^G-%VbycM!8zd7)(Fb_$=U&{5{ia;hAcOcGyXTHQKuS)KsUtB7v2y><h(V)V*?b|t?sTsSv0c@5qSGA-*`o=3PJ#djPi*l$cRVwZD(s)Tpi(Hj2Lm|FP9G(uCES-(kp|3sthQ3CCInp(b#mD+_S(loHQvG+Mk=(P?VOH<{%>vUQzn@(MDq8L`FZNPPx5UxkEP7pq{VCBs$#;8z}Rw7#%1v8$5_A1G^p++lY*R@6U!vWxg<Xy)(RvD(hZsL>WpHy_K5OfWuyvPSKfMQZOl!Poa>(Tj`YzL=H`JU(c5RTaocI*XSYx_pw%5&Xx(2pXGB#RH%rs+hAEXrZdZ?NgYu$-pR`V<BN0_Wi^7%!VSN))?3n_)9{y;#<e<ab%HM(1hgc>l1Zg-;Ap?(ki<dEKyOO@2u`f2w{9<?5b!}rF>ah?a38<2R#7OjBmfN79{#*I#=v2?P{ilOIy2)M8K%LUhXS$mOEOH}PNZ}B_(FHk=G-Ea+&t4TAIvAbp>dT?bqim9+lb{uPaMXnk(>V>yGnzV7zj*c6JR9SPBN5v`a*P|<nu(RidDY;F3R@2P;2=~gM2jv!q^u$^Ra&rx5N>ym~XqO@y{1rD7MM#g)4p1w5yrXvbpnZ?;lWTj~K=@^pVO+*z*CicKzNk)h^a|DtV}T!4|6U?doV$!#QUdQc!n%Sp&y0=u80!Z!`&A2{oOc0rT1=b5fmm6BTyH$`?W~?0iMESqnNj@b+T-s|@0l5&~fxm?W0g62@U>PHqU<0zQkKgc7`uLqv$gz4!H%);n%==?&e-l6jm+SO{hs`o^w)J`>l#7xB#+YIlg4OA%5kzq_2{<yzIc-VpiA*SF3%7CuI3Y+&F&zf~WLJh1In<-5{Ik|wZc_TL#6KA#7UF%hMN-1SIZ3Kb9+06%-s5b2gT?lVv(bJP7oU=YI*N485d=i5--k=$R|NXm_6mP@NnQB2^x<^p;}U5%*%qg;K?Udi3oxk1u(Jv72QNzW)@q(v8x?G`}^Q0Iw9KDPBqjT9OgoPLMq?3M?XT@bQck}lq60g8tHG7mH>9K!vdsk3B?gHS19J(#Excsfm(+gn@6<K8>J+D1`uy*za*xqFed3;_jOC~>WAA01ven5|0Zp10?paa_rP$+>8d_)2-WbZ)Ra$S94CCKy!s!9>a^sVorY@38rs!`04U(aQg+1(#Tng%0-l7;Y0p4?s;0S+K=8f)C4Hys`$Kle?<XI%KBB=Pg))neS3hA@=~|cq9%&0g@xaXUo~1$g%fEHQ5)NWttsXI{~=}G1=oaWKtCz3VKZIG@CE-r3t5+hQijqB9jXQ8$nwSN-Vko_41J_gj{bNCLOz>m^nul=`QY<6g+@bM9iaeW4(ruG3`-0yxTg*a~g^W+kWKh$c?C;G4jF~|463t0tfVIGqPjwT4U08*8Mj@GR?$2AmN6Q!B>ceKXY?YD5NNAj+zXWgVG=TcwU_sg|WneN~atRQ0JLnSr{DQ*KEGctqMzF@oO1{`ih5Ci{eX6dSz8)reBhT=x&xG+P7POF^@!Z+rY%jen&sLr$OT-)t9-z_Je-mkPE!~-@q*?Gt=H#S4?r90W$O$uW$Ch(h#l!$V69C#R{O~tD(1VKm#eTGM{gE21qn(CtJk?-Utk}5P{CLw?ovXATqlno)rLltpU7{F(%<(=l7flAI?Df^H$4FaGUqul-e=n+_`!!33-lt%%U)D?iyubd}#S9R}d9a)5t*pWXf6lxDbN!%Ih<{jB9X~e+LeD{-5njxnyxCFUIEdPxvj$S#76Qvjn0!X>C?#WwqYP`l+p}VtsxK%|Z<KpByKGdVv<XIQ_M)QOf_ANC=)S5aS`_`#|V&luUI>MK$$3VMxq1`R6it9MjY<ZDORy5!$HaJ;P=g;LZU8=~=<k%#Tt%%iEgBhHk7zGGL!hw~OIpJl1}ljU~EooqB{ygeE<)wlLZkLye8<_4^tbhbWjy%`}Tn1@9>V<SnI)EQo0|CFyp?C52#YLIR4ilYi)dj_<Ld;>~t6QLHfb(#mLF@u6tBr-njd|5ottLmX~Z#j|1WrAleH1T8o3CFHhV;~R$UK~i(-5Ie<ic0(=|o&SS8=GQcL`lmb?rkNkrI60{Yf<~H!6qP6^bi`{~lPv$&=C&^^nf4+1tz<6PMSM$((%9*ej1O$N$q+XP2|^nLU<6D}4mB*4NUtmYU&>i^XMq{)6T;kc4WrN$mxPudH|br{i3!6eim=({*9Da+JxbqB{Pj&*HYy+rHToJ!!t2n{pMl-?VZlkPmiW;E=Va11QjU143zoHR&&16Y;dyjOye`;XKh^YZj$@-3-t&meXszfIT#*>=Q~AE{4W%fv%(Wv*c74Di0zVt-$fS(*)ee(-S?HybeFWPwnA1zJxrqVSMq<ZH?L!^A|44P?5wKUxa`KW5`r^=vzBoQdf3@$~<b)nQ3##??v#>MJHiDh6EiENz?}D{Nw025<>FMX>Ds0>%^A^+<>op^Kk`p&~j}!X_o`6ho$8@Wp55x-psncrqCH=xV;D+R~flrT|78B0kAd`*p^b?)|axH7vBkvU{v-Vs>GMDyBV+`H|FV2o#IR}pWQW;Cjg5j!SA8b5DDF7lc1QI!X*n#VR`bDLgs;gn_m2QZ?(}2eyj0Q-;pL?*t)e}|A1GT4Z(*0<u+zN#n?dz-U@ygiR{|H~d%Y(Nbj4z)qjpi|?kss0h%Pc_D$M&L*m>!gjAz;VJBahcT%|x<OB}&TnqY)8qzd>v!8Ip*jq3md5T6%nA63fQ&<6xSc$|iF>g|Z3khA)m&P8E5se4cJ-^yJgRqK+Wx+?yL%giUIl-*N7EZzRA|gJhCEL94WB*H_ZJYCP~)T?W)pbV3P$l!cdhyzQ#RYFJvHrm_fgB03M2c_q4B5Ok=`*eUnoC^Y9u^b4rRD-x(WM4r&rI7cQ8e<2=zwFwZf%d6V~YRtHX)mKqrM5tV3>Y(K)bvY5MibFZ^=YMclQf^V;LGUi6+%g0?;GO8~q6?Xpr&;>?%BCh+M~rgKJcFU3O9P7<9qp{=;5~qL;UhH=pL;!-G!BDa@y#o}xO;h|yT?4ZB75+>zCb<lbm^BiEgGYXefv^h8jOg~!k1>lHwoHj>`D)Q7beN{T@6sng5|$n`(!)XIU~P~{U0x)$m6oiYR4n|6a@bUpmP_OKsY=o6^jo9i~<G2TBNz2x_Sg^t3jVq$;EhUzdw+Hbd6;jn6-{JhUF-XGGGR8_yD9Bm((^teDxG*4GfuYKuSQy1~V8futSd;71rt|j0NxJs`s+=Rx)hlH%Nk+CH)l#s@Tqf8;<H6&;nGxry{Fkp>>nzZLQiyAV2K!M#w!+Np2y=Acs6bwD2=~X%fFus)vHDo?@yF`ifJyaD187V;q;nKepDRXRBGc;)+#E*4q|fYJ?(*7-(*zC&FI70Y*eeCD0ezY!Hpj3f)@8=ZNT+{wn70iYdJcAvk1ybDUFHl}F=q=4^An3{n=Ig)YKkYUW}MvAOdmzl3miJz$z-50>vBt}2eJqxg_+OfaZ997nvKG(K*Ye{2-NBO-Xv^;is@&kg=12Ds}E*J^mLp$h~%DMahJ8$mN#856YEh~EN*=$v2}vuCf|5-~BiRV5{grUoG+EdzW(m%0T2vEwVUII(FG$X0&Rc2L*$u>lz{%xVC0Ke2S#)53hA2E5A(%=oV<m(@q2ycG`Ad%iyrg%z}Eqo|v~Vulf%853y#-gyB;B5ZY^aoGjE+KMw#6D5=)-Ks7EPC3H;0#DKCf;wV$iKddkfc)2gtpfpBM!?URP#BJFWuzZkmBEAz#Y<P97ufkpo8|N^$&@k0ifm@Q@BJU<qdq8mwXCj1!TT?%lU#N4o()^C3FqLJST4^8nKmec&yYRd3l8TbnUA4%H5r+DgpSxt`Ak;gx3Wd>|Ck5^$!YAKf7Tkgtkz(Uha9d_V{)m7beI}KI*xB9$y+bRTTBTBI_;Lh70~X376RB&=i?`FSF*?-ZL<v#q&C4NpiI?eA<;21*;~}YL>@>4>xn(_%QFqc@9OgbxaADA8XOh_Okxu87g;rJ%G3O|P$U!sEktRXd5|n84bOC|cIqNW>_0`-_J8_?hY9PKc4$R$sYJ_|J466I4@OdYYJx7wN;R4y8YB$(b|lKBrQt|6g&(>#L&%T0g9U&rE<$jRQi8ujL76VXl}+k%QADq6$oQ+tD!M}gDC{-?I5PGqWQi}HP>3gclg_}K-0W@HKkWR5{A7GxC@uf2JQ*<DKPbO94ecIR+*ILh6BLRSCO;7;cKhhe)o}lHTnfkl**rZQ;KT?STh!WVzLKvHO}}!Xz%IrFm3fSpB&?|L7!D0I8@paE+qS!3n-r_j0KZ>*<Q<Hc<&0o@Um$4pc&s+>O@Z?AyIJB3PRZzsfx6D$8$~{xUTD9%)_{S`LVmhyuk5PxbX?m@xQz<%!IU8j8R(TIs-@}wEq>~a*oDQ@8UvD7mABplbCZViEmib|1zyTa1Msq?4@>bWIwL$7Al^DCdh27gwBfLkZVpCk*kGGTGC?Ds$QiR3j7X;lhUtr){-4of{UPHlJ?BTaSS=Uc{NuO`B{}YJ9hWf{BB~TOnp%BZD?mn+Q6d?>1sB}a;Mgw^#CQ_VM<?Dn$DO_EYtWbz!|@tWS?8sEng+A2i9rrZfC;wZ`ilV=GP3mq$-bU-T+&cP@B!~dK_#D-2^W(>3#&T=iyI<=ku@%4SfY5X$hq2wn_%_rQ__N_P_GimJUorL^jey0j*UY^sz%B12a37NSeKkjk{P`gVZaSnE3_sMMJ)VAL>fmDM>|)Ui?DN8w}E%OLm2Gz>SQN4!OXz%Jnb3VIq`XpE9LsjsMwm4I8X=PpyVoI>a@~rs5mg9#~A6wc=X*ogRP@>*>*^mah93(Q>3qvC&Tj~+YNj&M<NUW=MwFSo25G;*G>O^#Ov?a0fl31BdF66uhw0k^f{kT48utWl~E({DFYsJzubYRgrCOmTOns%YuHt^_f83)sJ?RR($P+6Dd&uRJ6uSM)|!n~vI-RaEx=Ka&F48}4P%{(6JA%NL1lOAC92>-E6_8Xq1IlHnbWY&G}1FrI^N1mp<AMZjYrIQ51_Rx2Y?WKbv={}jZ0FKO3b++f41)j5|NGMAjIopM0@@?0*sH)25daYoD2dJOQIM}mU$9R=>$}Uq|I*T<FA@x_T{xf7u}wBJ((J(m@FU&)`)%r0opL8Mw)Mu#l@bF-bY9>?cooh3RZXfU)TfA1aTjSEL6v8TC|?8Ya3(ZVql#V!(@}vBqPuTGqfR~QU1LrtpXfj2lxsLaNKiY{26Ie<DFZPIRA|&j7|o1Pg(`exWqeRR3K|RY9}6w9{?5hMom~jNGGH)&I7hdD%rR9wl<GuRow%>D|^+&cO0KD`ZAm(W4iVw$}?x7KA4zUw@e{0@ak|h{k=dU1R7fS(MI}o{U|Tj@YbfYPtQWG$xhaAYIPZv{;M>?t4ApEi}8pGYZgm}eJhOHu@`6au2kfGO5ARiQ4s~X6>>=mt7@{lM^Q?EwtoLCcODVcJl_~QZ<ZRjdn7G;6QZ_UEwrP(CLrs<f<Y^CaKGK`gM1Um)vc;Cz|eN}?%A;G1PqH{g9Aq5vc48T<#QSgJV*jXC1ZtgE-7G3dAgLY5OBfnEGSxdeiGLdjUmBdx?Vif%B{VWP*Syxr5<y?_~6-;X*2!bKv?Sh=3`W7!JDK7wzf<}u5?tnDpL6>fLg*mmBOn&pj)LqDAx$9Y1$ja!^Qm2AT?EK`G|ebT&=885Nw+20&h%%u9pe~YkD#gIxPeNXfV+p9^CC{RkIEyc$!x!N=-ZbhUTYh%utJUu2T766mdv14kfaCZe^Aqp1nG^GFfVlaYid7&{@XP0?6G;Sn1UA*WF6srwM_Jwu2`-ZL6hd1Deydh(^fRpAu&hT+I#Ol9Bi$u&aW?hD-<${<3W;nNX4bVcsR-YTWWO`htQfvXbvno*$)%!H5UCdg1$S^py%17WLs3R=#qnx$Y3PK*Mya0--U{6X4Qd-<GwgSK$hTERCy6NXdN}xxcHRceOJFKj|ATjk?rFrs$+r7gDrLU3H;2nfLUfpCG2uK#hqoQc>Fm`+tX7cG}qW!BRd|xt7>eNS$r0snYZ~ff+;}7vprfIox>R!b)9Ic;Hq{tIuR@v(HHrHP=|B3T3jhA<CD2GAi9n1pZ}FSg;*f`wU_81P+DOJLLP_JQ+DTg<hHUY8OZUj_w(o1b#u9e|;ZIEWECXLAm9O2p{s!h(WqS0h(`!FgqG(nLULocohc9&&qumJ+NU$#f|xU1QblHs4vMONu{|tQ~^4T>2Jt)d-|-Fk@|Rf1BxQboy~>8QiF}9Qd^4{%^yDm?;!r4xEEAGTA8Ez<zB$ke-l0Pd0X7PL7%j+^W07aXw@?$qa@8R61zj=yk_iGXZYUmH%8ZvwKTU?!D{K6j@pYRn7qHO$i1X_a7oCzl!p^9${m^-8B}*4WpB=Q*<8`8Db4eH@gDh$BMdFAb53*x!1sZT!Hn3uL+-Ntjx)6a;-rxf6SPrx%oB+$GG^{WkhNpjKMni7=n>>%?13PR&WX5esq_PzL}8AHC0+rBVVI(~t?4M!rBHrVfspf%<b&2A=j9MVXw6vim-;pIjRUGi<6|97UVY5k_1LOvrGEWb%;)xF^<9GzW2c$uR`Ia#A`5V-fb&i#<)V3jOj#f`8WDlFpoRx=PV#6lEsY$RqJ;WuNt0b2(DxCkFHZ8VNXrMCVZ4!KIa_aw!9tj0&_Bip#?6ShFHNRIW7h-*G#7BLLHxu@GSeU@vK>F*_kyAwv;x;yN^cnDa*_AQLe2&LGXK|?m&6KU=llD?8M!vf28aI57E?~6+y*wuVmyE7K-Ek^Yj{cnJ=$r{9LsViS;oM@djx5GVy2FzxlS`P5p|g>@Gnnyi&lUmd@E)L?NK9I=%bQOT?1u8E?35FBgb2su91z&m0N^rq!&Jet@Ri9XSwTBns!JbiOB1Z<bTFnifDgU9mUrE%3cNH0t7*Ah?eZwv>RwmfDB`@O$QzQ80o-Pat;-Ic{rJ=RW&zb+|q=Lz(ekZS%h3V6j5r)9-xmoag*KWf~<lfl06ukBy#rbE9Nzjon9`~zt^XlA8wsU>^GusPsEUd9_#bK09$3$SAdw(blLjApEW&B#Eib%J3U3d)v3-a06WkkBnunXa#TVxNl%=<etIxAqL&6_$3l<jOJS6sMyvo?5N|fOliZBlcrC+<>@_0vqTI;+uaazBi4E0x#hT=PCM8q}Qx@g=bQBTR*+WL|EliWxDk6KdE9*&5I3;^&46G!z3*|!q5eF4l#hX}TTz$XX-K|5bT03`7?SSLxo6FUbDK)VrQwRG&_Su_ix051ApCnhkS7oCMJC-$-d<WBxSv0a(ABRji5hssfDGeY-u|8moFpv!BOpt^{@+!kJS}VXe`eTC+OIIwoAQ~4i7Z7il{&sQCM1y4s<)z3K?vI1|kh#QaU&KKn;i84y6n+OtXth>4#W$<VI&Ail6=GoHKP`VGtV6;>725zUksCH>N%R_PJ%d%0|H$D|k^_^Dm&pYz909y$_9@a*0S^SZ5GHsinJJy@dW`0dQU^}E5+>@sKM>`+xC1v)tUR*1E02k4>FWWd5#~ugkCsW{M@Mxd6n;uo@cj#gWNfRk;3{X|Zly8EG)Ffbxp)#a`ZEy@0h2`^vl5uX)0)j~zvvUryhiSZO0BN;kfWfpyKDYCgIjzX96N)l^&R`&E;9JPN_>y}gityUPyQUtHyFr#)5i}`5N8@Nk>ty|5eYyA-%hgTLpBbs@GVVO+Q!%yA}X-G%O<(geZ069yb6bFM5MfT8s?&xE&?SCNh1&>YJME3<Y2!@6*^F|XciPKY>yd)KjNqF{S9<Hkffl#B&Lc|j-h5EYMCTy9?*y_!Vc{IG&5c>y7a7MZMiiNW>k;{GaJ(Fk;d`-WH?-d0qRLm4m$9VxDA*Cj>~2_jQrY^lc}3+9|3LUA~uBZLyUji<%2c=(iJ|K@WJVoy=iAeH}Yxl=wMhJUTCEP)Bx82*#IA{q|TPdXuEo7L18`3EVZ<=YP0H8%C}QS8>wC3v7+oOlcB+}DbO*2=@k+I>w$pie@y~30o(=wgVRtPpy_b{DlEEPm6OWmZpb5aP1F1}P1D}mo*o+nOGZXUDgvcaS0cG45f0F6()gVJP3dGSTgHd7ugW96Fct{|>%2vG!it5`dtGdsa~8ZM5Kcg-DQT+8W5TEjar33LlX9%^g7{Ljb~D|iWy9Q3?R_NzORZ`erd{m<gk}|sMCtwBhP|x#TWBTQHd57D?&;Gd(H0;2jv<#LkC7-7Md{(8xAZN4f6F+1`p89Jf08Uoj_Bxn_9!$%qKuBHRegkLN~hCJfEjI24>I$JJDCmccsLtL=af^Px^7Ak2ZPQ(%PZa8xw}abQg|=KZDCRAPA+H5(S`a8LHTeWPIox?a5U_spZ$Sg9FdI^p*Y}X6uzAKv9H_6+3BnISLxiR%jqN=P(eG;78*d<NHJIw=6i-ZO(Z1bywEE)cm)x8gozN7PFo|*=Hv+<LNuk&TSCPZXo~1fFIf2-tYyx5f-iV@udqv4@Rb+ob0dC0eW>Tvl&@;bjUrU{O56egskCY&g%UBDDht2L1e%y!SIWulFdLl>hIB8*uM2Gy-+Qk!rr}?GMt=;(^(@3r_*s5H<D~x2MwbUXk4BD93P*)p4#5GQ9t;%0z|hdZIH1SlE_cC?4-ZKGo%6Ke$hds$XU}G=9-ngQ!*R3uJsAk5Q%T?Qv(@-hwv~46S2C+KVJ57`SRKxKNB&_RA(imLQgU6CVDu~Gc*5pRcRSB72-X)dB;|9u76_C<c{-Yn0geJt1I(pGqEL-*LjjddW41O;S5Qt+I!-<(8PX=R0WT&aj_o5}cnR<<1K`DPrvqYpGYK+03@#iBGBNh$Tre}Uak?VjyDX%hC^YK$Qe5JSRNAOVBHjD=b|RH+<7>lSqONB_I6!i2xBoOvnijlgLPBD~Rfu<GnnNf2vaZJ*cPZ-1*>TEl>a(eA&g!Xl%gNF*Pmlin(u3(b=F1N6`qaIApZrg&Jat{Cc_h7mI-6=Y^|u^1Z|Ux$tUXrSEvl3wvL{nZ<n*KYat=iCWs&;d5OrVj4Us9VM7l>!0tg5Ivp@h87Lo`h!gw?kiIOl(bAE4P-?vi0^3R7%Y+3D<AY|W81BWxJLtfs>R+81sbSITq<BB)e22M-*-<)|r!D+la1b7S2Urf~qt}uTYk;!p`mrf*kRsJK|=Sw&!fFO*S{5$wK8G6zTq6GDWj?!nV&m?=GtRiK|lHP9Z392{8$1k`#O))SF6OCy^n=P4epq)~GA>NcACcti!0fjlfKEJYO0QSdfmaxvpAe5!W%Yea-XFM;O(+Kx=Raiz9SXc`twGf1$x3Sa|9g#`h-X3Wt!~N(gglvkTPVCJbm?r?8xE;{3Go?p=@(5#vbg|r80SaydnQTJP@rq>i{FQ(tv)<{+{X5H8=Ygo^&F`$I;fiFXDs{ZWW<gwS9T+?)axP9Y#oh<17Qy9XT-;AzzEMP!xzL*?_c<ALGfTY!@8H?5H=js6U>w_FCvpekSTTNfV$>0dskAHiZ&^Rx?m`NP3o@}8QGu(a7OHx6mK7aoMR}OJeD^;ATN&)nRO3FSkk%Cd^L*lDJjI$8Inh*1Cnv5K)Th){V<ErP1J3zKc-Y-{jJZ!PDq>f*xiETL;=zUrNvFG%(|J|+KbuyC<n59qo3lI4hmsqRFsJTSKTryse#GcgMt}yRQ;R;za(H1%u{MBnLWk?`9Me{qxYW{D;X#v)L579d*dpM0@!*H-KkGrCXxtWG1RwtUSl&V_V6`rU1?In}#cuDG!OkarPH&B>S$-k=HQFYT23)$<x1H@dg>xa{R>g@@)Q7u<@|R~GDekkdc-DI(rs<DeDAvz`#{K(<Utu(VO@VDmC2_UT_MA}gk%ir|nbM4Id_pXRMDx)2AJWX|l^M3cvz{sy@4hRcG?v!)ltKkjPEya907BXWRB30PYWyochN8srSLHqeRAW6!{vYD#vXAl6D&X)I(gI*TKbT6Jc}(LMeEN>^5Ac$?+CZ7fsvG{y2h&~8NySIEwq%`hoJdfPhk`DxXvgn5TE<44q`BY#)r3sm#@J4VSk02l7hlS2Z|N&s$<?AcC)eUJS#Q$9!;fUd7(>PRlgERET48%k2bNo8LD3q;9QQzWhV}-^Oh+GBYXdKcJNxV+Jq<S4#6;b5q|`(nWr&11|CQhA?*ssFp-urk-yWEs{8q|QeW8MRLf8~tPCP_rYNEC3D_2y7V~_r85n_;uM|pD%wnh<^HcW18!cnUe<fvVT3Kev_fmT;*B;cT26D-ErVb2`BgpN2R*#>Eqh~)|v`EmI}0@*PZ<m5!`I=1H!4X>lhqWyJ^O<oD4(MKSH1j0L*%}N$Si5I3o$f&M=CV$H%C8W1P0o$Z;--3tE@_8ASX}@girLA-Hc}-64>B6Ce9os9&3KvFEfi|5*lSNrk{W0w#vIyZ69fjJ;I+g)^x&M16mexN6N(nAlkRlrSL@+iCz@n&@eoOko(4K=yZB8hlGry`10`A5x<Wc}167}B*;JOh1;F#!dOv@imN@>PY4g&=)O@_@0_5A*9AsHYmA2yB#T%HFaB*_CYlXV3FzJlo5*t+e@=>2VLS3{VqeGZaRlRK%jzC!y}`-Nu^MOPBs9f28FjI^-X8mi}f@xi{B^`3ONDj@my{WmMJPMC$D7zdA^JW$K$&=foVA-cDFwd9;t0RbAXkkJf1ro^J>UgSWY?C3|fHBys-@6xkUqILi+?s_CIlKpOtD!qVQx(!3WMlnUxh7UnZX7=SMuZICX{{h7gV;L+Q;5<~2n=lEt2f09&r>OJ<t}_UtmWD4Tg|FzAe9@zPht??ogL+y3qaa->*1RgS?k;i)i5M7A{b8u(@J!`wa(*D+%2*9>$XfxAg&7PnYEtxq2m?*cT&}f2W~f;6ktyw8MaHibo5{V1t4v}D!U%0187SCEkgBI9DoaQzpFhs=s2?k2*THxhj`<DlGTD;Qg3zYytak2xfbq&PmmE++IHwVo%)gz-fm3sn!5`*A<8)54<f~WK0@Zdqx7&HXK^?(11xD_tR`y^}0+wU&4(0Fwl1qIK_$zvCuI7JP{bT;)-<PMB%r@Sdp6AXXh8+w%^?U)uChnbXUqcy8E!Snzz0y$cHAo+nr}~>L5+MQ|LCt{ME|@2YK}Kb6SkKaxsJwVk*$-2k2Yp^BrwKL>b18vQgp2*mgE8_0XyXJV)DFXIW%mi@APX8XFSxDqm?3le#hn0i2zKd%DVIFE0P0to#U2L~E&B%HsNb+7lH-9kbI9+6lL5T8Oy74M_qHo#NzZtl+(Jzsfxm8X)+Wzz)xoxKMY^h!Nb^0&A5@KQNYV48Fl{be2%hlI>ZNEV(CL0E;VSs|#%V$LlN88jq*rNwDe05RVMtQLV(A25HUI@<2o+-y+2hKN*PCGAC7%#URs{IbKCZMlr^8^G*d`Ir`fC1M>&R^Z_EE%*oj-JWDk2_+&m#ui4K%GNpX5l!;lcp~kqRrA0${*1;Fb8z`wd}bhruW?N_~6$-X`z_7ZY(>I{Yb_6&78W^3<no(vKEOi3}*`tmqe)dW$)ZON!xY_@WGI`9(CrcLGTkq*+{O(;0xl!bXP#&N!Bufdf$^P)IzZN)on2GO72W&@#9gDJnW_CMx=qS_ZjmZuE5gY!a&m-4On6eAMVkrgLLTnM|Vl+__V#*nK;5cw~3JeGFrc`HG2O2+^_O-8N9A=kVJ~Uc{`~mWW4%UpSlGI?VY18*Vw70Hq~qRP4*@%vON_Gc%}wO~>a!5Z#JMRLFRi0#b3(l#F6PV5+q|-f)D6`%$b(0Zgz)DshF!Wva5XR_hxh6B5WR9gm6tYjpyTSiYfbD-7d7P#*<O2<eMG&r=y~rJf*FZEVS2$7|Pnq{%vXW?4eu#oS^VRedKY{|TeNnf<EpVA{76`4<7Hq9snO8ssSI*@12^O6LGyt;t{u=Qz&7RxDPvb_}Fi3Hj=4vj)Xx&*^-CgY~B(RSPYIsSbOuddK^MVXc-ADks+yiw<Nz+5`+Fl;G1SjgGPpLs3TX%89g9MLSpYHRHvuGjNLbl{A46LAq^U2K<RMfJGrYf;$)qUokMS0|7`NjkT2-aKN*S?6Ip<g1#MKYY+$@kkC(*3WZ|zC&~6`8TAdPd`N|R!ajx)>E1@m77uoIP6K(zl5b8bipY}RnpixouaE67R}!$`*59`$VSJMa91U;jwzeI+W)I>q?{7y=f&J-sZLD9|y{SbI*MgCjiBEGvc{J>4Nd0p(RqEvd4=i)tn$u6ATZJNvkmeJ(hi(uCLKnf&{jG-l<WGb{J^x+_|19KR3G|#~3+hT*J;SFI)g3L?6>TSQEupBcv_iDa6Q8Kl^Owun;u&e7`2Ek^!jc*aaiRn3S&Umw!iL3TV(F!Ig`J4X8>r8tKr*xJ`B(73_#i4JzHh>Y`5oG=Aa>Ko^o(szRAV9mH~q_L@u5E2S}j+8lQGGMa$*7`tlGq=wa-xE8~qts4KFSQnp-Ihy8hfY@*gTB^X%2<>$k4}m^vDDQn~$?>H(4;tP{qdec{sQ)YoY$blpE}cY#~B*p9yMd6dm^p#p<P>&SfX;%8cZjEv>?3EoOBIbKuNO}g5*46w?0G><<#cEBWy|CZx<py^{u@Fi(wAvy8N+tejA#d$0&RIWq}W0}EE6!(s@XS;2sqM%YUp%!z4Kx76~gXqbTXMdmkJzpv278<1!Qi9M4F&{<nu^^I4XTk)5AYjSxmmxy$+{EXL0Kx)Lxp~oT)ODWOUNNtcmT=(evctz$nO<^CC0Bc!v{*#H*w2+iSI+H%voO0${%an4gIL!5!9|I%W!XkQ`@0;G*)V}No6#*?f&3up1_Az?GabXMhkMAdFvu!(wvX_dV~4Z*Lf`?9WMg$-7p)TTR=fwxd3x&Z@R=go2d1}Da;7*VYyh9)7+<0UkV#!`@*zNg2o^lWu-GPGLC6sC(fUervO{o_5~Z1Fi$PFSHg0{X&c&q^62JrVBYIHAdZIu~WLvc@OxIEA*uEXC?@G1F{%=c8pD&|4`T@E`ND$w>2@bExA+>_Qt#NZ)Qt}A=>FrZbahzLpBB)^3kCh>ehjBUjywEG+3%Rn2&X%3Na~KEEBE~;Z8j6TyUvNJ}y3W^eTXwJ=UnI?MlR_OGE2|0cHwQCAc#e}jqPEnLI_@Q9?eX}#*=)7^ZR<IWWe2GWuK|yAdE3G+$oYX|4`nE9BtVA!&E!b|g02QhnhiF<Rqr_COih6}8YkQ;QVO>nn~a`6qCRx6^dGSPdjKC*k@bw;s91L=e+T3oSRL<dT0jK|f?dKJpanhqi9@G?;JiO9N*Ltf1tcx5HqVq{!Zxp<9^<xo(!$H@<J0*HTeitfwK_4mcmCIUr-T7YGJUq#Qr`P$4|raX^XnfYrk|}^XYcV4UEN(z7e4z*msgYGBHung4ndT{B^i#qf<M;@=kbFlpt{j>9@aZ)u!g51krx&XUU{;}b#Bdp$hz~x1a`Cg4!;~vVo^f>Vp@_2&dv!|sQ~!~7RuPN=;yd01DDL5bjg(P{kg&VVdl|`HtDGBo5c#&iUmh^;|Tkqo76D_tfv{j0%uQEA(X}d-I=BYhxPhrKR7@XQMs^d;GRs67D$8dx;|E;7qQ%dmXL_Rh6G8wpzMUIB8iM7J1wt~PN3V>WhQ{`w+L^d<!O-)(fH(rEl8!TphMitIgAgplFuKMgh{T>#M_eJRvWOJ{BLB0<OIfX%zl69?D9T>YG_KHU?^kv?(@S(n6Qd;(G9pir=yZP1+2%O;4{sD;D|ZcXe)9B(r@0v7=7VVJshk`Lzr9z<{S}Fald~jOs_3O1Bz#KOa60XHsgl6^+v>^cT6;ddvprMOPaK!{l9CF0$S3g6s{dWZHP@BNS!URTJDEyVL6s^avtFUtXOI+M91w7A|4bM9Xi!b3yC6eEdUC>uRln{oUHb&Pw7u?20!`sO!?6a+LKjX7i;(Bc1}duzF^ro>;l=kuWNnflxRE&mrsZC_|)PLN{nR1r?+5A@C@bXq$324>sK?UZVYCtHHmMa9smim^?swT9pxRyzRoMBwkdaNZ#ke64<2KKH57&j0|q8pDKeFW$)H%ejIm^W(=2+0b7WiJ`-kx9pOVte7l%tL!Njg=CG{VRvHxO!$3$#o_S%<3EIgHK2qBoCosdP;Own=xCYzH`FjZe(40|&nBr;gcV=Lhcq@RLh2AeUBM$2!hNsgNE9~L`Z5Y4>8USm^Rd37SEleU8Cp^b5h0$y+iQ0IQ}oxGZ=XO+vY7}g9iOz?JQl7#JUcM#-i3uW%$^n`DH9FDw|B0^n!@HhYJ;hP+mq?zP#(Gs7RbFi+&<gCic#-4V<I*b8Px_Nc2?Q5|^m(z&L{Hq{?;#4S1S592pb4~a0s1;z#@RCmH%A3}Ha9g7FxHg^@C6vY)a-5adqn@6En1<#fy3YfC1`Y4!Qp<$o@hf8(BsF}XOa9pf{0T!$P6(?SFnbROJ|3tp8c;_s^jEy@5Z+BmZ~D@(TfO*mO1PQkje%n3G9`cXt9W<|2dO(`S|EC08pf(i>q>sYSdc?Vedel16nM^lEOss^u-L)b?l8pN-Bhiq(=#&7abI2H-x`^Ciu#IMt0+Vyp^j(q>`_)915&mo88xPQN?w1d&dqD>?gQZ#2<_q7{bk!IWbJU-$;xM9)$qL>))U3S2G1H271TlVMd`VaFJm%L){e?p2ZF~gIt3L_PJ;GgqW$WH$Oe#vRR35v^eds8ff+m(bdS`yz@qs0^~@+V2kn?58rXpVOdPt9MeYLuQe$+M_?DFA)#|5^IkF(=W`@u+*k}SpzIATpn*RcL>%%;`YHd0F&%UQK)R1ng?H$c2h=!;5P42$!Mp*>rG8@jtIYo2o@e|V0n_6Ga&6{I47BjSW_q|dnwgbv%nkH+z_vsbrS^dP9m;s(C#rm}|d{{|9vQu5^fN^Uo=kbviJ>~3sllC(?j*zq+=WdBtj21;J+i$)Tt|DAcF`xKk!HYIPjgH$ErMn!k=-T_l2v8?=jtw%?5?X6r<%J<jnL(05bxAOtC^JMmf|X(~)Tk1H_$$*_A2U3`KatHHp1kzwovsn$xsR*|WH>N!2ov(_F9pk876DH<M)rHpnNC|D4MGx99w^zZSW^2jdDWY%f!aqD<4xoNb53vMat~;f?J7<BKpx>;fk4je1#q~GOiEadgI5nCg)8_RjrxuLxiE++y0ItSpgqgX7J@Y}4x>i^vF45k#;OZi(n?i88#E!dS=Pr(T~Sj;?5R77(KYUZYZsaQU`yq7SG;b++-Bn$G#fExT3vW#h?2%ttif=o%x(*Z!<R8~@()yFeR%c3vU=RUE3opLXL$Ff?z$^Gr$e-L>}jJyyFlH*O(#pT1?7Wep#TRb5!m$4^$%M%<&+Uy+$RZi_Ryjff+rdP8IG4xN|-9i(3yXoDjzV^>412gn`6x$2~#?prkVX+telMr_EP`AO#MyiugISeNQ{b;<$WC6%ubyFsuH9!Zel3AZ7SeQat(Vo^bnrHY+W8uWd|U=8*;};C?&Ou$ryVA`&q%UZ2LX|xvS$B=i^`#PjJ_6uX|dS9_{TAy9?l7V6SW|ZG&2ZR=Vv!A{zQrr9`rX+y=1z9is64xQ(9Bk1gO+W>(;G4oz{~nPcw`7wXnpfl{cqtRm;}v#K${964R6Xeb&MLl9^bQHerA2(c$xqddp*q_Pm?5GZFpbf3Hx+4R|Wx2j(J&z;}r1ZhE3N_9G%%kMTJy|kqB-FYi>Hs6=-fc%T=tf*M@;O@u{iM<^;vZvLk6J|g+!XRP@@rkDNz6Xw}Dm;I0SSRm@Y(A;~jUVkE{0L{c-3y4f@?bp)1g!mFabVow&)>_-2;!-#XjQ)<{?3SSC&+LRFTmg(D~q=gX(rC33HFmIm!jQ@y-#d_ilhl$!BzuKN|OM?5yh~go{fK7)rF0eo_Ipm|1KNt#zB7NB$!pANh*V^2noEPVScUCEF?_prjmqTm}eIM7)(`<q{)rctf9N9g6+notDE<=;KBVY-GIGHwkfG)0U2iCSp%b8#&G<rxJUY)=7u=31z$Vn)Xgy$yX^;I%6p96_7D7sEI6fY$@BkSFOVMQaMAEytQ*_polC4%i5=?(F|tMdYiMyX0?CQ~$T~&`gD5-aX#_J8X0YF@;CLeXh59zQmt*pe@dX%rJM7vO+UCwplm_IG({kRAb|=hL^+GaP+m8*;+neRC?#|q{|AMh~*ECnx*=Iq3xhE!VMA7}x{VL+60qOAy3R;~B=o!x~B7qad`Ow(>hWE6)-l|v)SrD|CIMa9KPf%(N5B#gm^Rl)9q?+?0`Eyg7TTUC5BmB2~T7o3m-a@hbYRH4yDBXJ{ThiVRGjdbhW~ZfDW+}@annE&|#jO4dqDQx|oLqLobGM+53BSjeR;yJH93IGF%eA0aow6Vl<5^$0=k)ETE~{8^OS&s3RoOjtWPjEdpB~G?9BvU0L4<xp5YpC@BIV<g6mn3?O76VaxKM7Lfq<0!G4TAev%8c+BNdnPr5r%F9f~_4_Qvo5R!gA?`4VuTikf1MuMePwuG5L}?@2P9%6uVbBCWBKdbvvPUvSZcfkfru%cA9C-;Ry5GJ&l|BKUE|OS5i_F_=KqT$1rSW5NiAY{8ig>#bcbcYvUtC){ihGA7;4t4IRd243;r--a#LDT0V_wW7y%AGb%yDbZyAHECilWXIyDaieDhMkaYUgyrH)ZTm)1HEs{<jdadhm@i809t@(TzOVvoMYux~1D<tkzV40_!WBdk9(=%UR9q4vvi&2$xcx)r85SR~FW~ywhY+!&0V^a-h9L~+Gvk9Fk6V9=FrF9F-6JSCw<4u{u&Y0KQ=4p(F~4UlBDM|fR;<R`I=L(CpBs`1S3^#K_2PD}p<E8I0fCZuE-<w~_12`(yespG9Z2n6VP%y2u(i|e*Dc{~CaZH1pN(zX4D&aW-=gm@w1-zQfe9N%<O0)ZD8_CHrY7P0CFQ=k=E2}#8BXv;YqjZql_X(eOaBitJBIgt5Rvtzs?k4}%3)>EeXBmNs1bq<6@*fw5=56_GA6sxLlocv&rl{QHH$DW%j&=!_VSvFZ#%L7P3}y+ThLL~+7XSp1Q|gXkNak<oHq`s(Jz)Tp*p$64|8NYq%HWDWi0*;B6Y(poCMzDuG&jXEpCtt0P=lzwH}Lu^rl)7=ZI_GG(yODBwT0FzjYXVrEJ=x#RS)^bG5}@i*|NDFZ~Yekpz<t^u=O1J~eV=skMbAXVtk}+|r=QTY;9N8o_SjuvK8)axM|S!_8qug3_%PT@<a3CWz??s`~aQWP$TFijZ}_rt5$SgoykUfQ_=gu{5M9(OS_QEn`-bVNMG!T`825gVd_C<uco2HCFis8WL^!>Komy)!-2mQM5;x`%lt7Qdc&=MYkdZ+N79OMb=uAP6g*v-aE^)>$tz~-%NN0>;2=Q(6=~$g=0)eEXJR7enlXD7=#A~WqK-bsW!zcDVpPtGS3rv6n)DV<9;5v0OT)+`x7=KJhm|5P#>JT^RRs-Y6ZBWCBl>jvN+QPA8AuHv#f}mcMd&W*NWYtFR~s1P<eJ?O;v7xftNsqleFKZkZe?b+JCx;SBRNBmH7(aCflw3C-V!wFx%{{&6tFg^Vq|;HbY*aY2hoR5AsW%o&yW5?c}5>_`2s_NY!@adRjD42d6LFaAG5cqjZ1nL76z{D{}+>+X<>}L9{M95$U3|Qqu$4>9M7?&F2?0%zJ$VG(F~yfsS&SG@6_75y|GW90ai8Y!R3keQ!MN5a&gBBD7E|p_el>{E9zGcsr4B194%1N9PfyzkZs;jVKFUK6?6C^Lj-M{BimQLv|*uuvH0Mq<PP$G@L=C3r%e&ZGwQV?IM?gXON@vo^)$d6@f3B1o)IQdd@`So%I#sA(F9&e~u#Tqvjf()!8uD$|LZu!>71js>Ukl&VLQ1AZtk~CtqyLUn2@I&hjw=wG-(JeW)>?{e`xk3F6YkeV9=7D}FJ&53@_tO7vF{6UC&VA9}r1YYj(jjc!mf%U8}{<oi!KK4?k^M|Zc4iO|624NMa}YXn5KbZZMK*U+4j&Ohr9vDFsEhhs~>G&0-%aq10Us+cWUu)K_@E{rA!Wc0ec5-=r@czF>g*is+(U&9d*-nm+_ZS9jN)jYAKB6|%<(kusNjb!t+V7m;%<7f~=1$vrZ-r1Ist(;Xr`^61_sh30`GHe8p^KOlODk9#@xfh85VEy7~3+~5X39@bK(E(%&Z%mc~7%_zV)p(PPrYB&wq}VbHaC<hP*tQ^7C16pD*@>{j=5C#1{FBGcPZhbl-wZJLlq$+kU>+jOEp%H2+KU6KM|glCOJ&gKv#Cp<OVJyW3|pZ62!y7PBV1yZw}tXqGAGf8)qSi&7-r^qsRulAC+QjvH1MM6wC@0?2(V}$knRd?;}=-LU}4n$Q}I=^rxfv7=rFiEe&p02;jR@Fs-VWdMxuVJFrCJBKRWm*84AxYj0ps}22Mn`v7N>`B&sNE(0g*&;AG8X&3|btLOpk!m|`fg2rbZLsvD<|EcifgcW^@>mzcK>)Z;x1!H?%%^8XLxecmV>J@nTJ4&SpyY8`586%#J?C=`kdx>OEiy$RR?vB7<LZ#e#8&@%U-T5$zV83Z6<N^iZq)q0q9`Jp5_xIo{kPq6dTAT4{$;727Qk<O5FrM?PFA9D<Q`{mzRUMU>(1(XlhIbNv_*;Y+8N*;b>QBdpwjJlz!vo#vR0YuAc>~u;0o+eMaR0I_}kO%T$jwItZGG7?X_8GmkX*3)&VweT3qFFDR3o>)B2F0uL{o98MM?sp#=+)qC{yeM6o58J>(_V&Xt24B)?y#<xD>3od7*LgCMIct~L#;N~II#(c)7IDgwmW*PppWr(Jv!HO53J&8XYJlwT880r@Ap<7fNud(0V6(TvFLPE52xgqZSs{FWeECN&p_46pcT%sA)&8BW5J*~0NUaZNPnF9Kt4MMJW4fivpwQoeTIU+OI6{SI!_Da5z2_~<=3N0+AP?w)BQh)L1Zo3ChTL#P+~o+GOi%7tg)<~;|A9^Kop%yETiGXv=x{5>Q+?IkOnu+v=pte&SOC|W?jXuKz3H)RM}BG;j-<r5xG~iJ4LGFW%TU{xz)IyW_q<B&(dO7TfCVZ-28{jq5YMTw=_Hxl$fZ=3H%*8d9k<)CgxULj#%m$yMab;T``|Uc#TzMGuv$q1Wbxcv^b?kF87Edwnk0>%u9l*gl?bM7w_KuH=pmpNQ(v^jNKWWR~chzHGP=tR#MHLG2Jdu#d=DmM4kBBo$x-gj9inM@%Y=okE7Q?YnztUd7OJJ*{}<l=19d$phxx=sNk$t_|HShAw7LhlCac*(2KZ|RA$EO2JwR9wtAiL*vvacxYc9vsp#M68ZISa#pqkH<))L?6UFTCdFy6Km})aul?Yu-Hxy34P?=$ISg~8zX3)kW-^dx%=Y+}s7!%<$hqmx-h}}00yjE@iIg=lHSCqkbti3U$SOdFU;N5biP?eL9>ktc{N{;aI(ntV1;I;T+>1|#ZL&W?$Liv<_s`B8~ZN{Kk`N?KhPpw=d;jmir!)9N})a3rgBbsP0i}$&oq`+obFn(Of4arBQyMjAARnA@kKV9|eT*Rr(oSGr7lU$6mz^eyDCe<DUE1c8-NREr;{Nv5OP9rKa?&D27t0{E6Hdbj`wbT?Z3OE7Y<|j+xo+Pf~>t2(HqP$@IfX622JP)y9l*XIjs_Rg?h4<JIHbPy))5tW%{VFw2>M5X6;Ge?kz?!`pw6VFm*1@S;!pbOFo`TB(B5cWlTp3zJzfJm0yl=8i`{~hdUh_zt3Nu6gSAap~Gm8^Pn@qggWQ*ag9d0GvUHEL6Nc0O<i-JzQK@tkcP$%hqkCpf|>IfDdXyAbQLSY3v5jA-G|FlCf2hA1B(=g8T()2GRv@r+D=ram&SZU{OuOeQYkR7ZhH>nYh$KIzwJH|VVk^^K#1zF#?I+S@&X;SR2#q-UxGyNq(G`$r5@o@UK*}*K%G7o?tD7Cr27XrFo^ZCb*m}FoPI9IoKqoosmdg?77;3XE`J@v&<2P&sr5bhIM8k%VL1NEC9^n8IR%glTO5fCrLCyqir2czun9nv*RXnfj~IS!S+6y8?(lR6NHPG1Bdc-CMO^lh$;CifwOcMd#+#dn6cTCCLod@O|&en2BZ7%qySS)?}@lnPW<N)xI1;81y^i~>NM<-D`%9!C~l|HlJ}kO>fG%7P0o{WILrOAxou8XG6QUEOO*7@&5=7sK5mK!-RUDXckJ{e4PndIPHxpjJn$&OEQ!Wc|o59v<+LD&P&Kmki}h1agmM5xn?q?Yv1#RBKQ?U@mdWLuECX9}$OaJN?RCrT;xEZ%D!ZzAN16puaJIRLw$t$5nmc5-FCsHA;^sHj4n65*Mj}m)QzW*;Z)2J6EL(Z~$QWU<%N;(N|Zp@Eh1YQ%X6&DS3K(!!yb!5XQFe>oaz!2Ft<jK0ClD1&`NTUZTuO%pVIoQ~L}-c4IYmM<-g7_#Pk`Yc~m=dL|0*tf_SVfH{v2D8RAf!@r}NZ2;lH^Bc>z`(j{7*TtdWe<={=`=Trg+Pt9|-EJs{?+-z1;_OJKA7m94E>$kJWEm+C8TW+B|BMEXjv9cNtFt<o;OV_6r+zVUxXE&*S^z62Jgt|9_n&yBo(X89<W0r%;sT9-4wB`qMGLT3WjW`6l9J&61E1vAk&gU_mf|1=IdQ|QD-51L*li~og7A;&H#tW7!fSK{P_kdQKaz6~=FlDFJ6Swn7*d%|Z~8i1Wa|0`$;A$_(EgvwXG2%^AZ}uiA5bj#>+bu9uDIlQMsU8dDw{44YI_8CB;0wf8|DqqZf%*7=sJ_39AZw6li3JPFFGEOw%j~sLbM?6OV|=9vjH~EAS1tk43wBl_qU2{*T#$TFMYqo!Cq|y)s;e83K#m>#+|BGXO}+@x}+06p%z)@eyd3OH5~+VvEpi<ZDb-$eWjEh<v&ca{EY$q-s;~no1fMka#Xp>GRnw3RyudN8hX#y>YcII1_&u29r!E)=Q0}U`YIS;YP5HFU8FeG>+CG9QLP;W#eY$9O;J3c8?s)F8HkDgJb0jalTwhQ4!5-=xWAJ637u4LyM|THAaFN}*SOu|(jQ5L3+lE5J@u(0PeX^I5}@NPsKBLbY=er5BD@iJU=@{k5Tw3zGI%>oqInD|*z#J$0oLlhunkt0#!sygg3h3cn@D(>b%}n3#@88dbMve>MJXtaD7UuQuzSUe1;J3zU`ge)E-n_P_Z`jR4-ubz>uc}`MTaSFN|72DmGa|~l0pl+uaSxZ<AkZD;`2Pn_S5P7n*7u2Ndeoyd5*T6{eJq)`9QB-PP0!h&b1ZgiHt#i;Gpd+(gvzSl1Te*YrkJt;sDY}y$Lr2MO5R1`v|Pt8Gq*fM;^814KoJSF(}QOt>y=;pqvea8v2bgGqDrVXjLVng3dA^Ek%l}7b^W1sip!_#BqMf9Z^%PANQ445i8oHegWO+nmVF3Bl-8aO#(+chkkkfZ^Mkxl%n7>kR?DVh-y>~alkiw2&f6;$I@eJEV|ON-yUZAH(35q42;O)=9sYg=poQr<lTcOC@<-4{C0lKd^ISW@bQkg_T9KWE0B#rNUHH!!?Ka>dM4Sn=YzgRdVt^LF#<|nq@(7Er5gX+>X;cWoTBxB#V1hHAtCsLtcRhu^=7ligH<Y$1YInSb|Ujz^-uKAVU1-;bZyj#if3dlIGqm#fl7t4;j$@up;iAJ-Ww_vaZgMs5>~n*afIk2xWeuMV&b_B<+Mb1?_UPOF5mkChMCmXl?v7OIzq!E(-F`P32GG>0IWinNr-=1a+CRX*+UB}SQ&r+(10pm_16o90B)byQNJX(;%Gt}=?`$<Ijt$i0rO5XRPoUrWX^<n-h)ZJrj&(zVbbUe74+E(M)a&+YMQj$j0*=tHy{yla9;;utQ<V!`EA~+Xgsr74Stt%x&=YhT0Tjt=@2fOc6WwsZrpU|&GPwXBO9*V&CZf<f3eUx(o}=9YPBtsB1(oqZpG@5+dj~qoOsdZt!sb^sS%6+IhcVEOjJxT?=}x9sMEz0kybL{rj%mBf8Jvj-e8(P)SUoUf7VdtAv{-_r={K2^wz{w*S6g6yiNY^>3cYu(y{OY5k;}nG*ba>N^oy_&$O6Fuob=l|0=9HXQqCts~%|)yMLg3hKD09rGLUCH<CV>X#^_BEc>)Ye7TPSn!AY{0F0#_RxW_`6Db2B4zpKftYWxoGbM+9W+k(6E*X%cv8Lv7L@!Cpa9HaStz~uhM7k}m56ADnr<a!AR&Si$q{%%sEk*_8S8gB4dTf$)ejUxqWH5VETSVPE<N-`%0$wTFs?{tIFb~qLfChFX;@y%udgVI&v0p;Tr-0Wqs&m_Q4Us*>aVA_tYC^!HOZoF!!@aM?F2)5Xgh3FR>C(OSSk53z-?KnXe4Y5ygMd1FFfEw(pvHh8Ojf)OcBW8QJMRe}zZ3SvYX1;GN7osNET(?d)e(>z7LvRwh+wp-8zNv3JWE8toNI5}&(2@q<Qm`UAa4YsydVqOaYSd>FrX?w&3r@GClA%6GfRHjoOK02>-Ur-XEQIZZjmb9xhW|~PeShbzJCX3{-{9Gn(ia?!{o{l5BFX5!tADuP@fnG+Ir|CH!PESun;F+U}8);yi;93!ZVRUyQ?4{;3Pyewub7a>!&dr)?gLXCTx;H;Q`!AYLvl)i53Gao$IlR>LUed+iusJ)Ek)^fP8Cj8#vO4=~m4aMu#=)^-O))p;u1_seEF+V(`av>c>ea{xUslv&=|xr*0R$cpW0a9ur9JIg+3>;II2)>C01!X(zI9t_Nc3U7MpdQW``P9EZ(oqMl!C8U?3=P5c8)w5$Q)ehm;}7jU1KLvHMFts(h|eTDU!fd%1P=~X|`VsQJ33#39oqGh-F`iZAh&3|I`J_MkM^z{nGvO|&*7xDGodZGvpy!O)-knRn|i4la{9b1|m!%|(xJ~82;1ywt_!$|uJzwR(n3~&zI9LAoix7~6W^9JfLwwv}KB$&yHhHwTY?!g0K&~h$T)Weus?Z<~EDvKEkGfWn%)X7hWg)x@2!Wb6@NI>Wxp+Qkmt97d|#>o6oR3<|hWBUhV-1CZItV}`~#@U-cl)|>&t|x`8ub70LuoD%j)P8EnhOt4NLYkZxI)O=-+86ero<gKZr0g60&A2PoW{>7!?0w5&#C}^0@QEJi^^CRaqr{jXT;}xj%`D6*J)8!i<A<k+v3S82i54*~8eF#F-0v?n8S6U&as3NJ%yggS(TH;Vze3>jJNDHHrETT;>OUYui>0n6&B+#3&_<fauflA?ToeR^eoCsh6mL{%fq3VlrTS&7kw*ui`vlNLjFW|DPDWwqa%OVRK4EW!e=&4~DYji^qG;M}DSQ>pD-OsVa!{q*%4$ifDV>t}69Si(T_lMb@IEG%tyi%JKjXMQ6=7LSPnVz;lNgE@G*=e4ZfE$n2wZzs+>H?(VdO4ll^BE>3R!n*h5M1z#EcPHbMI88g(~@qw)C^ahE6vK;(HgHWowNsj0-cv80&6YtmcUd!}Dit?#<zJd+s0%Uyy^FKKg#h;a*=;`>l76sqEwSjE3*BU5KYyB<bppJmZU0?(Gs7^Cd0?m`zhmgIxGeUdqx@%jJ_|zl^R4iA+>{LsM5Kk9#JMQ{iArt}oOm0e6ZDmZKJdxG>k^ivi+TTAM+(AI6TW<CE3p+0vmG>V)V7yx2rPK<FImgi8q4t!b;NIWKULpYuzXk4&62c#KuK(v#j1#9RQ<N+ld%+W|28vc)K$1n$`NW+=jVPuezZ@n_mPT7o4QS7}?(yGrpLaFF3&7>bcnQ9(6~f=vHQXOxI11o6)PFWK*WKmU_`iUcvB2fcHt2zCllgq9cpCn!Ef!TvhvTmJof_nBUSA?Rm|9ld)%2l$nJ?r+gT%^v{%{*|?GXMYOz2!&|3l?DooXNzPPh-m2F<2e3=O1v|EZ8hPe2VZ!V?gl{=Q&kFIb=)qQi5Pv&hSPH}eo;B3%hLTGB<h&a9@s}tYPMJ6mkCGgUhX)X5$sN&hZuX@Eex8-*(CA=uO<}N-?jiB!3Z6*K3`!`Z)dW_+L%^GcMFC_7GWZ8=*lExudG)(J<l^RvD|E2b9aA}muNZRDQDDRy>|yO8!ogu5-*u$o|41ku8vSV)5-hvX15>)5yhL;LKCt{XaULpyV+t?`iX6(C}P^0q=^r2fBz4GG>G@x#P%XH9t~j>!y*bMeGjfjW~pOHz7#c59?=^O^ryEjg&3Dzcu7a>rO#*q(Y>W%;MtHCs!y+FJ3-&houkldI-0hesW)X_Px+Sx3!#K@b_?-MF9L^z(YU{pWapyjM*HZk+OuW?KIIkHh<Z&BK|y{yF|+<J6lb7-8x4A@pOxsUXnj1^TPQd1^xT{rtEBEuRB>%GvYjGLgVud04I1135tG8`nMq-HlN}NCH5@`CrVZun=39xWK<$@7toka2wxC;V4tmcX^eR5oNqKK|PB^M*N?})3Tkms3j|9BMULQF^i}i3^`nBTj9EbY4O~V;ZA+!++$srR~+GFb6@YOONa!@JkfP1#NGeVQS;#RmW*u9TE?<sBe{cSF-cLPY7(uPu*SzZ>Dm#ZetUb+vXT$spUq37aP3iGD;oYMPPrycje6i31O-07}_c4#PLq0#Nhj-ThUo6`3R8y}ew>rkVAnh#XJ$I&rcvH`X@0cnNxbVE@|rpR!SaD$ia?c;(KlmlmaxnG8;r#T*0Ub<P!Y2j|}(k({ckk)E)a7_=rKs*hUYOx<%GTH?qIQZR*`nYl7wlYxV#v^BXUyOo1eIO&@A5l7Ec5g?+avhuZ2_GncP(jh<<bt%#zlFkXeiyKrP$+Q+R6{_!i95IzdJ(LffI+*8(d|qP1(cWs-p$5JbNa|a*)w9gX(XSU$t88@E;#tfDfMG150iBD=xlVGUQ9L*?D<-FgqfJ#+L@%$hJ#HAhD@&8?yDvkT`e{QP5CO;^fD9VPi_5JNQ+h2&*dE)y0kP=A}=)9wr;0R0m!)nF!3yO8SEKW#J6PUKV+y|Egh3=m9iE!hl4g`yk>SNIm<>OIX~hL-2)L4xr__{6hJ?R?|VMa-yPqJQ*=$>dfit=4l7{-R45@!nb-+`CU%H;xFeM#7Q8ZbZf#Uw0-zQb<1eS9N7^hz^saFYD?e-vym}r;EVgPcs<&IM-FAuiQBNG5VSSm2-;`s+;ENWZZM28rA?@Wy3@E+`tv0N!IQiz;P^dt(;~c=ePK9*_+JS)87_%4z#RLj)vEsA8x09f2aPIsC1lcyR<xL<JBJ?!qDz}3g$llOAPpd8tEPh|Q!zWF0+YuQkt8rY8@UHK&ZIgZdjLSiT9rXS}dFug5fL>j+>lYLVHnon&CaF(KO&`l5`p}DdiA?g}nMNDBNKqc8X9p?hRdjDllK^jBdyTM-(bQEqa}n_!h`Azz-68!dIg>}~xpu}QVdP>p^LONq{zDdD7u$;145me?R!W-GN`rz)45gTMJu+Zgp-ZzsA5NJUmQR-6#>NMNw3a!I6k0IR13i|G)r_0@gt(@Pre6ETQ;duLUddJ|D;6ZOab8q;l!6#IUN&+jQF)ltF?99F6z}g^w8bvZMS}MbcnYmQg0DU3@Q1Qw7)@+#=Bzz@D1i<L<EYhV6`XGQxo#JQ9<+;KAJ5>vR;zd7WfBSC!Q?REPGI~CuMI{q$E4ToVLGuL?iL;{h{T*&q3tgYVPB0(5z(QR+T7e$qPmA2Lt!VKjc@Wh*mCc1g)Qdq%$7_DYzmOh(>vrbie>B!xBP<b0Dm*YBsv)`bRE2*p<kL9q&BvvLBjCxT(n&?WdVG3xm9$)o)B-#i4I9kSu7xzwor|3114#h4z|>&9|~7!Nqn+z#hPM)lYcr^;CANt`Z@C14{5pyl+{Ledw4p-|9NxR)W0nhNO{;`E;izFK`RX-w9|Fsc-_SZ;tOIX?Ts}C?{2wm%EWv^qP)=I_(-rGJeJ|SLVpiNTHc%C%GB9h?y)VMWi`?EzL|+n9b_E)oW%eSpTa<q`dFOwCFeW<j<)RHNY)Plp4C3R<C+M%E{%#E))fy5|KS%3U?1>%aiM^|#9nvQicN2K)=VqR9ZFpQ`KjR>0(v-LdpK*{g&0AyY_iGrT-(<?f1X<>Yd(ap>ocR(n4@?<X{Fp>^eCADZ9l3NZ~}Z6dUJ}sesBug1BtcVd}*1eqGUCv>aG^$fLMv|s5>nYb)-R(KU@Ds@8U?|X-z17(p&9M>L4O24;R!CC>{Q>>qVoWMg(?^kwBEkUlDm%K96F?$~5(y7p~nNU<x&<ol$C!HD}m@HS+Zp2KtD2&i3yK<LCeLFvxzX=_EIM?)w7smpJbCvI4`s@l%FKw)bNNr3y52)piWQ4L4!FAUU&SBLKJhxoWxxl$z)oA@C3xwsv?qf$#*t6HK(ErDfM5>%TecbQKLC3sO~{VOtfq^B&4S8u`TG&>~W0P{EW%NkOb1s|o2^6#a)WD3OB@gk^-`l0<XMwlwo62|b2zQ-gl70+Sv9HAI6}irMRYX&P5!TYkqb?Z<m!=wn^2A`H_Z9^U-}LlnpTOY<tfuXUfjsP^GX+~TSm5HNXrP&oO+b1>Am5GUb`SpbPBwVlK?=h+|1d&=WFLk9Xyccs;g5IIb4m5#g`g8}KmRU5-*xq+p<Ylwy;TQM0|JR!A-DQ%Zuhxg!mcxAg6JZsF6VV^OEq2SvGZFQKF!ANwRQTWN5HB4enJ3X#i_|d@6(<YIBIa=yG6KP|>)=)W0mBA%BsZZ*s(}B(<irYxK4^uK{`RxUN=){uvZtWiVdRwsBqeV~E3=V-mr5xR^xS5;GrcgN>KciBhx6IEqUakxRV>lKv`f|`l>lh*w>^gl>=(L5f;aS2K!8OKft9PLW6h{3P7<&XM*5}B)4}r5CT-^${4EO<e3)~P@+?Fg5E{F5$OHBw%M|f#jOYMi$3%c1D%y#l=9}T_-#t^*I{+rvv;2a&s3biKxig0X@+4n;fS)8J0lBja%;Fa%WNGS{~87y3`h5Jl7SD?VAswG&I7TSF0Wd{}_-r~g~*x=CS$B7J(Y9ukN9WnB*MKuThR}UZ{L(PR<nJ5PEfeoqwkWP(_U|3+`0Ai6QXpN7Sr;bop0uNAM!UUQ(Ak1hQ)#P{&a7GpP4tYvxWThC22;R7>$|@?tOvlOy*&<e1;%~}-!yF=!xt7<8<#{)dMN7)3J~?PWsBVm!U+EDxB5;o;@V<BeYX)aRpf4+3*4tS99?W_YOI(*`fz9*KTHa2)9_oCnpDd)97;lX140ZxgF;-h$m3kN!igLSqwjTwKu8nJrrLPGk5V_t#$`*$?F(P-M;+fbMMnn~VAXfS?^jWAa=RoGSHg9^;1mI6|Y%0P2;F|4brY_u-{~HNd(3sV&el!AY*LdME_wEZj2p+y`_!kNoN{oh(v3Uxsw@u)h$Pr4DMZj|%b&Q4h&C9XQyx5X@8m+XHHrGQ>+$fRCQzbCWW(6-@O^a_s<9m;6g;8dKv2UqJ#z9~_6!6$z8Ce<*xg+dvtC0z^RHZqhpgLm)*2Me}LuiRV;1Icx&#57iS0)0)E&yT(8X2(bEI3#4I_a`QST(_xwoEA{%?dN9;z*2ra1%?o^DFv&YPMU=b@krof2-;gS`y4kq7o$m#G&ESG$zY1C?>}WuuJ)FW#@1As{NREHP^knA8h>5jQx(w>Dn?Qjo<lq-4h@Pqk<*8(q=X7XCb%!Px#V$M8M8eFWIAQF1)5v-Ou~==cnqAd-lzx&Zylmh$G9QvaQ&Ap5K~UrW#^L_nNQFgeZqx0Tt!lKE2Jirt=nq#fkiZ(@0e2{k$AYv^y&*3N!kMoDttMza>?XfWLR@619!}6AVo~z*vo{7`$on$e$9G%MQ5jG+_^V@A3H7J!TX2dW40338brdYisTjn}rN+KOLvAg)spB%be?|C99Wpz~@%ecp&t_V8nI%jH7mf1UL4fs-jn^Fjbdgr*}4hBLZSYOmcBT#&7fI^UU!De;0v6qriN5)u45KG^Q=}SZ&7{ipQx!ZUkTRA5UofqATl(xu94m&HwuqlqhTdg?D8D0FhAqK~XB|;%yS5A!n{~9nB&;3p9nM63%SZ`Xf<C)Dnv^a=nVyJsr$rWTkS#cC>HiWp8tn<`@Wh!fvi)?fHjVJhE!SS>WxJJA}Ry>d0jU<jeHE#!h_N>YtE#+#L6XHRg9rpnB15^37XM@fe--pHf5h$cT80UO-jJ_{H$o9Uo3EuoN9O)Xc9UAj}{OfnhgUdou`u=DT)Zci9kL#m;zmA<X>I0imgl5#A5VacP0v!p$Lw9P_XPd)+ur>b!dQPr;*%L6C%$%f>{xqh>{qT3J<`T1YRKYqhuXC1`hw*l|@q1Gdz##LCspd92{-$=4n;hWI^G=85w3@M#MA`z$DqFN@G1_4ALd-062Up6U}cE~}dxO>o4iLolbS>qABMX9h4Wy1RY<oo5iii+$rzD1X6yt{>*fJDIH3G6zv@1+0r$AsRxfykCv7MHTIA9>Y?$KC?UpX9ROTt@;Z1@r1%TjxBFR{X}A=yhJaCrF9MBGt-^o4yYE3B|la#E=({sfv|uSfeGy6oKJfqBfnP7H}zFtiRE14HeV#R4bAFnS{jB}zw&Ud4RVvMWf+9o=3cTU08z}KYJF%{9$p3dbCc(7wGt{`mxBNrepCC%xr1ryHw@DsQEY5D+l}&Q4@n|xbhnpuG8E@|CLs%%NhW&o%EE@xu<nnCS-&y1|4NPBH|1teszjx7w%&E#h75{@8qJ9X`~s_PvYPRTl1Uz0gwI8>amI(@7;0v&nr=6h*>MehjnHqw-d@G1=udanueNBMl<wcshI6JZWiPpZ1a{MTL~d*9vW6ii&DS5tH)<<mMzmWR5dUU`&IV$)*1VhQ<Qh#y7ndb=!BLUPD!6IW0lmm1`;obHX(uTk%Ht`n+JuLY^WGD=n=QeUM@mxHEJAZlAl7gqp|TK}&=;eYsuR)hr>l>QxPaqbmRamfs{4|Y0_Ps4E4SuK|1hQ^aZvQI_3>G@VZ+z6#^qN&A_|jnDx&tj(n)`>68=g7=t2?5-tA5*x;i2=XK}ZJz4I%P)Jr$MefK6w7+XQ!x!s~D=HThmb+E^|KGG{&v--AKUy#g4up3N^IEqV&frRaqmlpy7?6$!~*ou7p3{FmUG4-<l4;C)(SIkjqNXET0PUV=w9(!FNd>LAYZAY|z2Wf({yRXx6wsG+EXRDE&Z|^Hc!A^_;i?9#^K-cq*5hLb-=}R?UP{ctO1-N3odRX-DBYUx|#jdg#2#X3y0(P9L#gkLgYnsb~)*{}khS|PskPVM+nu4kub{{*5IWRB7YQx$A<p8Ksx@&a%q80lB<JSrG<cRF$Ubj3j!x~JywQC-9J)B^b7EcdE3WeG5eKiyUY~;zkd?L?NQx|+Dl?d<}LDW;(S}11PL)vbjQA^e>O!6r`%blSmJA0m(NuaHMENf6>E!fHx<kp~ybOV%xA_oL802bFY6QHTs?avAjGIsY)DU$?*TNR7}F90wAEdWH;DF%W=0tEn#V0hj6v#+|kwk6LwM?GK=mSt`jKdtDs$Q6sjp`yt1)+wgO?u4+z$cV&&2Q$xkEuzP6j)a7>TxnB#Ws<p7jejAXjzOCh(lNr-YzI4#fhrv_3UV8M=+hA5*$vLv#mKd0J|4@$Q6D*;$qv6rK38AD&bN*_de>%>rbRJ`Z3soRhy_`}8ya-EbV-{P`BZa<G{J-`u^Zvfgo%l)Fwb#9(7{k>kt=n&%VH6NCa5yy&?cqj;y?spaF%3|Rx%<Ya(ZHzNKR860tJK+MF<iSA}|6%6cGtVL_~}=2iXxQDub}j%D}_30wiqU>tZq$?zRwbO)psZ6t;);*~hT`qO`OtWN_0(NZF@Q+bt6MEr?+TgoQi%_iE#lE>FFduELC<8d<NpsaYxTNi`X4nH{U%Rz!wSjAAvoNT_54vt2{mx2x#){KPlsY=)z1*X#%g0nx7_J;RkMsG%Fq4||iZNg(BTQtiwY3i*SChN`_y-JEuUoDn5MB=}E-`<QQ=O8WL3y~<2Y(^@~2zTQzw+3Fe>6pM2xPxz5tEdYG60}@;ZbMc1znPj_TU`UsdcL<a%SVBbOdoD%Aji|%HW>V1;?qroT$wX!?>#~Ork|}ncC2ho6T?6XVH+|QKQea**n{Ix53O`Kr&7Wndqefx&rOb1^?}a#UKY!d8oq~I!1E*lcCaHAARcn!kCc*kw$xjrSzKtlAC%}D=<kP{39|lfM{rm<`W_qfPK10A$2@RVfF2KoeJ{0B3yOtc;2@FwM&&>$4BX}CFt4Xe!hl|IO#3Q+8s(Gxy6er!gZ4fF45o~&8S)iYS`Bi%U3P#YNU1OWQS!KM$EDL?q?Cbg@bwt!1CGy{w7QKodRtDZI9p}Zj=2So6939*72oyv@!?ixRXIG3~8&!dl;0tkt8v3K}7)eS&fiRfa5f}_OUsAW1{j{U!3B{y2flIbXNM*&9QKQ^A(l%Ocl_MX?_>f0k06~P5F{lK?%HbthN4RT}ke%^KXEBxkfAng$&O4lgCGVsQEKDf4TY%txNPQ8rp&*xXAueUzeX#>XIGlavwYii2n+Sy>s-_z2=8$PUZ#l(sISw}V;;&3NaoHlUo@xlIM08PEJbV#x!HWh&Q0W{H!5y4Xq5VN~<>b0l4bjDxbFKKqU<2N4x<U#HLdHQ5sWcx$ETnDnu*rM&4H#p}igdv@EQG#%Ng76uKSU&^qPI8Xoiw7!z<HNI;1(vueCkcHADrlENxc|$&>|XBd1D{#E&>jJxq*A^xy~|ZjIrF3gUdyx9O?D2jHCn;Q`7%uE1u9CTXS;j4LLwjCC?;h%_kr%j~HQf&l-KIC!Fr(h6%dINqX`>f^UJoI2kgo)r{ze{)T|jW27&%;GJr`IKmvxt2m)*WpeD9Cqj;STcuxsfLkHs_8f7SYfMC4kF5<l62eQG#A8@_=XN?T6%DNxH@CPyUZ!Y{D4w^4^c)T=&dw|hCY=VW2=DRpFbZaeN!^C#fPN5eK2Zwr?BWfr<syo1*lq0Xhg_WqN!`7R`|TW$&1W-|QKF%*UGk~(i&3nh3Jf1ueQ;>^!ssN<ZJFrJ6cUoF%FsEUoXIU_m+BA*<W@wu))$MJ?MEIZ0Ua5avhx{)Y++_m5B!trohNefYDC#E;*hJBHRCMdTx!131D}x_gTRd5`<Y0#?GWs~wtpV8=D=B=h#KvNMJH1_#D`Eu4RF(SAW_YLBEx=BuqxL)e~<nVlnX16>5^ONGng2bGTAe*iDYPy8?HyxjKU-3G-f8YA-IWuge?RSYFBA;$^I!&G#op1(Cg)GS79FI7!8AmD2EasFmRKx8DfG6Nlc1b$Wx_6;+C{^Ue(>GDv-gtVtYne#dE>%kVAl6&!ylT<PgPN;&%N3H!>I%x8>ziPk)WRz#gzR?ktk{FmPyCB>*&FOjF267upCH168sBwmpR%P)(9HPzj(j|9_W2MyDZKmt47NX9-$YV#O?5YkUB60C52P@mA#NED%7m6joKgV7`F?Ljz^RG^(pymHA!KjJqUkV&)W7DQ<;ZurT|);$rI*{|hU+>G~7P#Bfo?v<j1H?DzV}m10G2K*X4#4p%rV_{Qqs@r=z;?R4+V8I4?<9W1(ae!n7;sc8|!5tX+k#g+PcZXGn&8xs+>X~iD-ZXKd$D#ji$K8_utp_j|v;N013X!bXLQLejn6bD@keU41eOi(D>6nnnmLm8}gIQ;NSPd;^77Bn|9)Em|?l6-CT2F;=!9fK~sB1^~aOtd1;bT~5nE4(S;kf$vxz1vjUR8n}ivclx){WhntP8VujL@{$}_c2p3Q=D$!jESc^+V$)*o;vFJnf6>hi{rJd>$kg%lE@6%t5|!BB%@>_@AWrhMK(*a^}J42<mrfT>R#c=SbthM<qWA3#$(+u{YO-WI1THK67fYce@3p>nHBRQMDZN0Iw=Pc94JU&a3}-}P~hRwVj;qVg@phDKn8@7fPg%Bu;6Y*9t;cw7#47Vf`tMG5EwX6$h7DjP7uUQ)zNAGV-;}>7>uF8qsMYt{E|>#HHvm|-&d8exaox`LV<c2`c%(RHF!0h$P^~Mi(Muy!l}_@iasnzgBbn9MM+;(tQtaklb>ZZ?N}*QT4d;M<S`3~m8f)9E>i)41OQXQ01OJB3Zt>0U|6&UnbQN*;0G3t76cE2O5uShU<iYSfFK|M5C9k+A~A#oAVgxIyF&mzm-qi!q*?o?t=Ns8kX8W)ns(dbWsocQ=t26rl*JJ0NJ?-d_1{et$L$zyU%h)N3$*1ux*W@MU7h};v&Zi(C5USH=bdTOQA)>)%oD)!WusTrP|L>7c~}m~75d|X$i3O@(3nHw89ayb5WD?5&eOVX|Go^lz}r7~2<bwYeTr!+99m(+{vJ7sCY`p*^AziDr+)ebI|<PK@oR-d*6J-*jPYk8D-JV4nNSG_ZC$7W1G)xjEWHD$X>I*2|31WxozC8JibP(Oe}Wb(AiFKCp$@gn)V5U8s~&G^*tFFG&pV{O5L8O_<mp6c#R+cr`izAX1iouF85#Ykmv<94n(fS#bc=;vik0ir==^&|yA|e4<oTP1i;VBR32GrfF!%HNsHpf?WwYbVe+txv|ERcrT4ccrhuIt5DBO?jGW9zj^WBY|fTirgOIA{!LkoCE!;~tQtlWqfQ)C{`lSB<8N@g#<Y^BVC=1%SbZrRbMW3F*HCmc#z4$SHn0z@*Pr&MP7cmGzRLC@j<N<$yNIfJo?a<=FSpJ27Hf`+|(|A3zOBTHPb>##FG(uDI$np>uJAAY6u5m1T{xU$PLfr07A|23>#zNIB+|MB;hx|Toli-AxC6OI7|tI&r*j#38Qw3O5G=s8U5KR6%|Y0Hzh_C;hYk}5hAo}=xBHKbun$ooTEy+1kgq~ySE(I@vxT}OU~tBW-o(NKeHuDXg)CwB(rLh<lIe@5XQ^lPWd!{qc}vjK|*+b@Ty^0)i_R&#oS`u>tsu|xfCsZ_!d%qi(%H~Z&dxshlqSLYen2&K3*_~nOEOoa!f#-8oxvQLvE=99h_?dP2dle3vfe!>Xi9>#lL(uID@5ilk}!U*Qozdn#<ePF`IAt&|u1;>Iww7O3AWSb6``ii-^Gq~w2^uxV-Uh(KxN*Twb!4?suH>;}PtE(v3SU*jX0e_e%K@LTr=11x5mqSNYLe@%jJKl7|lIerESvlesACOSLKb?h{X47`zQw^BC+up1i>4GV0Ioe5DM7_#+)}6qX>(ZN+mi;suxSy{MV<Ard_bvR}31jGm;vGX&4{B8=WlKWDkQz!!cO`--xJ*~%3EODLgAs(=G#1N#Jh%l6_Ue@ws=XDIZqALzh;wAN30g7vg+I?X3eKLoWnepHN=`4usIp9&p`-GWVL#~3bZW*Dm{{`(`olkZGI;6T=%y)&a8>B+Tov|}bOeH)ap;Gv!w6wvI7KlyrZ_q1n1&YuU(6#LE;l}Rkutagl<9F}WO(t05@6YWW2hjIl3G23dv~@=N@K+Mia`uQ1fl^cUyi5=<A#)qBRR1G8$E7X_2n8aSoxKYv)cP9FGVA}@6*4>c<;(C^oF|a$Inu5w@4O7b`KR6UpcZXW3AH2&fG;BS3#wQG+(_t$v{&L$!Pa_(^UnQbqf+nW9Z)P=a}BFIN!-H^p&Om0#yhSC^Z}~7WkE={1+ka9>&$Q+J@x-yzgbaVm2Qpy>%PRlf?WY%gb?##649OMajb!Ab0{$TA?NQ(ME$o5t5`t3N*MtNc5Y}C|O_>Ng@uB(p^Ij|EWn>hB;?Ja0vVODw(I(HM;H90B{!m7yf^M2vCO@QozF$6k#tS2)7sJ>?oV-`A>e@&Wu5totXb5jObb6_CFbR)T;Vm=4w?OwS36`2&1Tx2D+yFHIA3rJfas_oY(+SAUDr7Y7)J#jqUE6DUStBz)_!Wsl+o5@_ji<^xqY)$ES^^Oo0&;(bBJY#^nt>pDv_ce>IBQX%4B;KoujT<N;&~Tumg3PEnK)A4_%IWT52+81pXt#d_s|<by1G7;#QqfmlG)!>>T~dP2wR{p6l@*Q;<DDKL5;Am`_EaTL`J82zh&OyMiqqAYgr*nSj-I=)m@)1e_yrgea^@D)azj}G~6odV^9EIm}nrUC^F#VclD8q71}*=b&y&$->l_LkyYAINU+4+_)F`K~gV3HGgXkT2n71b6|fiAts*Nf992XFok<i5U6+q{%ukGb&v?#Mx%G%J^=M9qY>_#1M8h*s8Ecs{JeXoEzB7ScTb^YJuVud#TlG9J~Z%kti{5NKfW$Cl@)7|EBGcBhJEmh>7Vzwei3`Egdg^sm4?vHw03V2@)*G0pk^EIp<~sPoG{SY<4d?*=HY^780YLanl&d>ES?_Fx(QFgGRs6T+@bA8>0^=YnuGJ@qz@^;s)Z&2g%Wgmd@zDN-ZltM7BsIY;1-{LCJB&UjpviNZ?EOt`Igx2`<XLJ)ohrx&^}YO;V5E5;a;>eu^rZNw}Ih59?fyGVsJdYKHNg#HQ-i)x2i%IU+iR_(ajMYW_G<Ili-yGm=NYq|T)Qnd|i@(ReN{iqNS9YIZ?OU-zRyGoVoqL&KjnMH*PntOkI~ryL@$WDB9@r`BYeARf*A%h{-IZtL1PlxS^zfUVWV^oU}h#+LO3W=!tzErC_{Lb)w3@5cPk?IUxP7=v*DWgnU9v=8e6bl#H_siFQ0panQ6x9tqPMM1Ai%|@ii0%_6aaC<XJ+a{)r*b|BNJkUm#8g}yGS<Qbi50YUbna@}Z5B`k9pi_G&Id1AUCz?QIea(WqUKdNp;#_4OAz{JWsR`9=t_vjie`0A7yPW-u$q%4l8URY$H?1AkLLz%>q06ARpB}*8Jc9BF9b2G_F4<;`=-X~!*x{D%S1ab&=W__RT_gwj3@oN}on2!)p;k`tDVDR^E5;tKD{B!Ju9o`Ax{{i(f*M=vevRN}pBeeLC*d?Y=;UvGKy?y6R1hc_Rv;+75&REIB|ymp&Jj_J$(MCsQNeyXmI*lwrezi*Xp8Md9t=$KD_%p7((4Zp8@=|nJEG?ILWm|6@|Y?l<Kdm8SvkDhU9)L6x}cdy4-662>8_GU)Q>KjI#eh+Csjo{Rbofk%Lq;-LrYLa(%`f?zhxw)TBYu*HW>p>za1PYg&dTI@^l|4T8#A1J4K+Y(b}#5VrNfRmif-~_}cS{&_Q|u4WK<++KgX&vu|f11STrZIq7~53SM0RPN;G@Odz4I&Evy2#vxdgCw)7pgJsw6Y?NFir*+0Lb>v#W-9b}tzF*8)Xg9;&f`kwa8+Afhs*+V6!6I1`|7NkOj+N$?4zip+#HW*@8!IU*oyMgj&p61`p1VokQD`INhHf)O9hUH)ftmh$SRFn<4R3$EH<}>o5uRy)Of}1fmqlaojG}ZcK%-^Y-O)%3ff=cDSr?!HF@~oqaEWbA{N!}Do8|G~Y@*0u*!EyYX$61h<}&Z>FxR^neKjHd`Oy7;3E7mU2KBBU7WI0E45Tz$c4TS-+I1jY3;yn(qm!%1#+%@yQyh{-!_`s4c+r*@<ECjmNq-1%6E);oRi@}DkhBeTYISq2klW&Fb<0u+q8zmYtb^9eO)7t-1<iANtu1_qEo31<OFiXzU1jmV)?vgPG+O-Bj(SDJV^@ID(4}o28~uq2=QhP7e_Tp+ivtWN*t8((3&+>TiJ3cO*K}S;w#zefHo~>!u<N*Pd0zrtgC;N+laogR*gbLK9(En4c&Ch)!Jr(v6S!a9b=?5A6;lg|_uT%#Cl11?mcR7*=BT4BbcUk-*EyGPY%Ju~_o10K4dP^$Uj|brjs3G_n8QcN=Pm4xJc0LR8}_ZOmv{$?O<GRk3~r^NCF{h6h7LQq$hfFV3(k~{sk;CUzbD}8a@U&8;^&e~=iZuUBKhW6k<q*F=JIYh^UTpRlBJ_kiR}o;p+nX;(3huXXZmox6>luI9O7iL1Cno$y44QV_w8o&(<vXlb|dgB>d!CUA8aE7hJ{MVz+@)){`tV(B-Y|vhpU{+9n)E-3+2(%1|K^GaTFzW*;liK?~NttD>05Bsa6S|!-8DC!=BPILg&ZPVhk-aMh-ihL?ke4a$0(pTXM>Lbyb}&#g(A%H76~tKziA4_-YvCc;dl3%tXN1sh}0@s%YG5ZR8Z>O2?$@;r?FjPm|{=;*l|lxO>k-Ku>W?2qMJNpdDhI(&DH>{<b!OPxS_n1)gqGrNP<978v~k#(kRZ9BR)Vf2DP_T7^F8@w&@ogv7PS$ZjmsZ#!$ldNgnwE5lDgF5j@9rIM(_t<w=oY=oTOogR(1B<d`PqBcJ2LA*5!pW2v+dCaJY10MtAI3DD?CsYRs+_I+FO$}xRwpxYpH!8Kk&8X|trjR7D$A?rKbS|XzV2JW%Jf#$N337PsYuQUab5DEV;fhF!f`2$(b$cgmD;TlE*u}+9S)k3fC<S|5_NInZ%G=f9>;u~C76y}m#yq*~GizDrf2a1EUfN{4aEitHljHxv$B%DWQ9K7-yzR|#Ve+g7vSR^e09R=-2DNo-%543n2F)^)Su;T2X~c)SqaER$Y`I|8!a-lwC@47gN4;D&zo7LK;sd#{5u#<6d}|m11^>jQK$E<iFur#oigg4-!R6T^cQcX<?QqEOjzr_{>Zd=b%v5d7!CCNX2dLqjPa>Ro-WoCol$$G?w{?(UhjN>pEA3hi94IxlZ&r`bHBi`(8L_eZys^XAc{MI9s6AC)wst~SD+{%Mk6~QT-2(rNhi!HcU2ku0&gr7RS}#x7Dltd}hWQxvg-Xmb8s$`p2mN)I<9*G&LCVqY4a;Ky2**H922o=f47rYRnA+i?rK-3}6ga73lks8848?VJ^hj~?If+GFT#+`+BgeL5HD7t4_m3w}xN@*?zqnexh|1TAHB$mwZ7l?xydDl$*hiK~sB7iYnTz#E0uy}3sF0Hq^fi46QwpZ`5#WlSzc1!V3*3yUYt(T+f{Afi{5uY{2o0UF_7a>s7dYzzm;N&8cq=f=Iobj4y?VjH@7Z(aWSBir%exAPD0MXlzQ1Y6ItV$?R7abyoQ-viz!X>4_Xzk^r-5XPHVRqZe%xK=LoSk-Ja3Q%5Xtv6HZtJGKDITaxm5H6=dRHdXcQZ%^uS3u>l_2!$C+$k%5&+8u+{{-r_$t%TQeu2$DE7dJ2wS+?wdBq<VlZ*OmyA4Y0b+-Wh{Yw`&#YdK48*O(QgbVuV$Rl`6@N3U!ck<n{h6IrCDb*1<Wfn(giwLa=(ck>T(c)WusOk%SB#+RRR%MEoQ~w=9Mj?<w~#@izQ6EHe%TkH-9fln<O@?8pDQVRgLX0N*dW^mnM;|aKw_Wfol3-SU|<f{)Q11O4KA_h2$I(*5C@i==258$(DCYx26Q`ebHBVXb!=e1?aeNDPtnyF(=&UrA#C>^DRDfUEr-}<af({#ei6yJkVE$7<)h?ejg?_0ZPMom3<eFd*vLEMLJ6@lRw-N47A@aUlwY-Oae8oGs0>hnRg_RlK(@EhVBRPUNDp1MP>wA)wLBFinH+(BqE+Ja`G@sDQ*^zXgGm0hcp+Mt<@$<E65TYL6B1KZ0JG-Z5frYeYwu;`2!}na^rxf>PgSp@o*@(n@9tG=Yr>npKB}V4bgjy?`>u84Z)|+m*?rs+{Pl7Z4iAW1AeLG6WpH+J->R)NiEzhLk&pSD1_}4G7h}h*Ah&!$%&AI(B%<n<&fFK_^I+T7l$G`s3}K-))->){!Gv__T+F#?+mwr4lCe08jNBm>;Nri`ILuh=VtEa`Nx({pBn)8o`Q;3*qA?86nA7y7|F(PKpXycy$kVd$(7UsrVe6<9-sbq_Vv{$Tu|dfwJS-iQd0_U;%?jetoz;gVDqZ$pT4np?CDWQ&0hB-Zne&+WQU`&f%&d2wzp=K#sfe&#31oCc9zD<?KU7Na}Ax=G)@G7{SIEu<I_=&EE(^2T-uiW4cyA<7mnYK#d#qGbGR0tAMSp4^rKs4`k9d7BE+)z@K)|IN<?X#e{5Wru;qo7TciY2tp%(6LHA?xb6%Zb%L7_QiR%8%wp)X%G7K87NB82e<Y?I#TdZSTAB`ufRM8iF%iqA}a9Q(p@E4cqgE5#oEID-^TC21(3>mD<0oe`o-tppEPj*UH5T1C=3B<RiWgu_WL)z`_3SGNSu|mY5FF1)ctmwE~ae=I^<P0uq^e1PhB8#!s4-=L9kSH*-)~+dkWdjX;9mVPN&?Y!FKC1moL{PSMW!A*yd}0R}cr%rt%G|}5xLF9PJJ7Iea1*mgRx2w+D}%6sQix>_QtM!wgvxyv^@Jj+)|yksn1g(_0)O4t!|QOE%3=C_{+pv0(=de3nH-r!g`(n!Kd#Zhp=}ft4YvLI^4QxZANL-H81hmyD~2Gc5|UMr{R3-z{?v>IK0y;Y8IAwTTbf-20id#uGb9bGCw+XjkSbqhHbnM6#NPJY>*gz@BfnI}W}gZ}@nR1Uu<?@89wXV1+3DA_ubWp;WR9iiF4QdxCx;Or27NoyqhOSJ3oB$THa)^Kqi>4qs^f~*g<yhs+PmI+^i`VJ<TC(wr9omd{DR~BoZ<zotA<8K5T;S)UQVMTwoWVRApq*^)5;9beh#N4TVosDC&B7$?AayabTzH|8t;mL*YzZLbj1^P&&R4YA2oD)j#20v#ph|rAOQS(MHOg~jh|>d0vJU>`^Py*QG1O;ky3)<<XBoK8L|+Lm?-Y$xal3MB*RF?RmEzFq}<=4ypbRD@%e-5RgUdyqW^VHhp7fa1kfng&8&wSU8R$)K!>KNo2m9*V<i9p",563554),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",90051},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("drivers",function()
local F=module("Traffic")
local calm,fast,careful,cab=F.driver(2,0),F.driver(4,0),F.driver(1,0),F.driver(3,2)
assert(calm.name=="calm"and fast.name=="hurry"and careful.name=="careful"and cab.name=="taxi","missing driver profiles")
assert(fast.speed>calm.speed and calm.speed>careful.speed and careful.gap>calm.gap and fast.passGap>careful.passGap and fast.patience<careful.patience,"driver profiles not distinct")
local n={}
for _,a in ipairs(flow.cars)do n[a.driver.name]=(n[a.driver.name]or 0)+1 assert(a.driver==F.driver(a.id,a.style),"driver identity changed")end
for _,name in ipairs({"calm","hurry","careful","taxi"})do assert((n[name]or 0)>0,"no "..name.." drivers")report("driver profile",name,n[name])end
local oldQuality=G.quality G.quality=1 flow.quality=1 G.automatic=false
local a
local locations={{-640+13,1300},{810+13,1590},{-1380+22,2000},{170+13,2750},{1840+13,2000}}
for _,loc in ipairs(locations)do
place({x=R.origin+loc[1],y=0,z=loc[2],yaw=0})flow.protect=flow.time+10
frames(120)
for _,b in ipairs(flow.cars)do
if b.obj and b.e and not b.road.closed and b.e.len>380 and b.extra==0 and(b.obj:GetAttribute("TrafficStyle")==2 or b.obj:GetAttribute("TrafficStyle")==15)and not b.wreck and not b.free then a=b break end
end
if a then break end
end
assert(a,"no visible cab on a long straight street (fixture not exercised)")
local ticket,walker
for _,m in ipairs(ny:GetDescendants())do
if m:IsA("Model")and m:GetAttribute("Pedestrian")and m.PrimaryPart and m:GetAttribute("Lift")and(m:GetPivot().Position-Vector3.new(v.x,3,v.z)).Magnitude<120 then
local p=m:GetPivot().Position-Vector3.new(0,m:GetAttribute("Lift"),0)
ticket=G.taxiReserve(p,p+Vector3.new(0,0,1))
if ticket then walker=ticket.track.model break end
end
end
assert(ticket and walker,"no existing sidewalk walker for passenger fixture")
G.taxiBoard(ticket,ticket.door)
for _=1,130 do crowds(v,1/30,false)end
assert(ticket.done and not ticket.track.model,"passenger did not board and return to existing pool")
G.taxiCancel(ticket)
report("existing R15 passenger boarded",ticket.done)
local saved={cars=flow.cars,things=flow.things,sirens=flow.sirens,people=G.people,reserve=G.taxiReserve,board=G.taxiBoard,cancel=G.taxiCancel,honk=G.honk,fillAt=flow.fillAt}
if flow.activeTaxi and flow.activeTaxi.taxi then G.taxiCancel(flow.activeTaxi.taxi.ticket)flow.activeTaxi.taxi=nil flow.activeTaxi=nil end
flow.cars={a}flow.things={}flow.sirens={}G.people={}flow.fillAt=1e9
local e=a.e local half=e.road.seg[1].half
if a.pass then a.pass.n.inside[a]=nil a.pass=nil end
local function stage(profile)
a.driver=profile a.curve=nil a.u=nil a.round=nil a.wreck=nil a.free=nil a.hidden=nil a.taxi=nil a.panicUntil=nil a.freezeUntil=nil a.sirenNear=nil
a.s=e.s0+e.len*.5 a.lane=a.lanes[2]a.desired=a.lane a.velocity=24 a.goal=24 a.cool=0 a.nextShift=0 a.blink=0 a.taxiAt=0
local x,z,dx,dz=chase.net.at(e.road,a.s)
a.x=x-dz*a.sign*a.lane a.z=z+dx*a.sign*a.lane a.y=0 a.yaw=math.atan2(dx*a.sign,-dz*a.sign)
v.x,v.z,v.yaw,v.speed=x+dz*65,z-dx*65,a.yaw,0
flow.protect=flow.time+100 flow.planAt=0
flow.activeTaxi=nil
end
local function step(dt)flow:update(v,dt,false,D,index,palette[paint])end
local boarded,stopped,dwell,nearNode,wrongEdge local reserves=0
G.taxiReserve=function(curb,door)reserves+=1 return{valid=true,curb=curb,door=door}end
G.taxiBoard=function(t,door)boarded=flow.time t.done=true end
G.taxiCancel=function(t)if t then t.valid=false end end
stage(cab)
for _=1,450 do
step(1/30)
if _%30==0 then report(string.format("taxi trace t %.0f v %.1f goal %.1f lane %.1f want %.1f left %.1f reserved %d state %s remaining %.2f",_/30,a.velocity,a.goal,a.lane,a.desired,a.sign>0 and a.e.s0+a.e.len-a.s or a.s-a.e.s0,reserves,a.taxi and(a.taxi.untilTime and "STOP"or "APPROACH")or "-",a.taxi and(a.taxi.s-a.s)*a.sign or -1))end
if a.taxi and a.taxi.untilTime and not stopped then
stopped=flow.time
nearNode=math.min(a.s-e.s0,e.s0+e.len-a.s)
dwell=a.taxi.untilTime-a.taxi.stoppedAt
assert(math.abs(a.lane-(math.max(a.lanes[2],half-3.85)))<.9,"taxi did not reach kerb")
assert(a.velocity<1.6,"taxi still moving while passenger boards")
end
if a.e~=e then wrongEdge=true end
if stopped and not a.taxi then break end
end
assert(boarded and stopped and dwell>=4 and dwell<=8 and nearNode>=60 and not wrongEdge,"taxi did not complete a safe 4-8 second stop; reserves "..reserves)
report(string.format("taxi: dwell %.1f s, nearest junction %.1f studs, edge unchanged %s",dwell,nearNode,tostring(not wrongEdge)))
G.taxiReserve=function()return nil end
local horns=0 G.honk=function()horns+=1 end
for _,profile in ipairs({fast,careful,calm})do
flow.time+=16 stage(profile)
G.trafficAlert(Vector3.new(a.x,0,a.z))step(1/30)
local panic=a.panicUntil-flow.time
assert(panic>=9.9 and panic<=15.1,"panic duration not 10-15s")
if profile==fast then assert(a.goal>a.cruise,"hurried driver did not accelerate on a free street")
elseif profile==careful then assert(a.goal==0,"careful driver did not stop on a free street")
else assert(horns>0,"calm driver did not signal")end
local deadline=a.panicUntil
step(1/30)assert(a.panicUntil==deadline,"one event renewed the panic")
flow.time+=16 flow.planAt=0 step(1/30)
assert(flow.time>=a.panicUntil,"panic failed to expire")
report("panic",profile.name,panic,"expired",flow.time>=a.panicUntil)
end
flow.time+=16 stage(careful)
flow.sirens={{v={x=a.x-math.sin(a.yaw)*30,z=a.z+math.cos(a.yaw)*30,yaw=a.yaw,speed=65}}}
step(1/30)
assert(a.panicUntil and a.panicUntil>flow.time and a.goal<=11,"chase reaction interfered with police yielding")
report("siren: yielding goal",a.goal,"panic active",a.panicUntil>flow.time)
flow.cars=saved.cars flow.things=saved.things flow.sirens=saved.sirens G.people=saved.people
G.taxiReserve=saved.reserve G.taxiBoard=saved.board G.taxiCancel=saved.cancel G.honk=saved.honk flow.fillAt=saved.fillAt
a.driver=F.driver(a.id,a.style)
G.quality=oldQuality flow.quality=oldQuality
report("DRIVERS PASS (LOW; actual passenger plus isolated road fixture)")
end)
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
