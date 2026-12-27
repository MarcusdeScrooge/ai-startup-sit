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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bps&s!0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eJ;j0qW2QCOZIYh}#$dSg>I255Qs%8ySIb9T<+Ln+5Q{O*)%kk-4tTw3waqya1W9msWOfZc36XSKA$>{~!H_5_JMY0y_eb1SU9zs>-ZGOg(0Z9N{LVnTn?^ljXXL=VHs2r>a_<4LFF(8pJ4EtEz`{OZkY!O<x(@c;=XhHKsvSkmy*LR>5E}7))z4M&ikNV*xYR8xa{rXErfo6i;7y(-Hj-tLH9AJ(nXYIK94+^yVR_3}RS@i5Mor@qlx8{$rvtlTP=TC;QHkl9Xt4`~(X3t*R4){K-wvQ_h^6AtHK0Wej5q4}}7eYy$@o2@;7&0Z3N@+4U#fZ3hPt<TkM2ItB;VN)8+#k(UlE8v;jX&;($xF;VH%m{Ceon$e|@;T<%RIn$O*=R%R0KnQyho8#ySClFR3<UmX^iJi!an4~Aqgg8}1<`n=WoCRntj5T5`*`pevllDq1UHRDBf5!s~7!2v^v=Sf@%F~UBX(2uoWOUR2N~N{npJ5uD_vyVKTRucsAmVr`{l#-aPyhnN0oYn#sD3Ga1RxF#jsc?CFQrtmOSUB|uY&|fqnB5jHu5>E1PKosT>r0<QW!_AG^v#JN<1ABA`3j2&^hUx(td>KN^&}Y@K7ZT8qsXY0KtIB0`J(!KdYy^J2~f^v%Htn!E~o5RqHfFvo&r<_)f6(C#Zw8687k;{09jR5{CLXsxtbA8+k&q_H(%_6+Ow;#(@eA!^DmYeB!?w%mxav6C%kv)CRV}RKS3UgM<bSQ9~j~g-j?Q0RtF-NYz?Ap}~QGtZ_c3*kTAsguYg`gDKU>0S*4U;Yv~T5>$XpcucR<(u`Ev@Zhk30|!L^#8Tgj>(e+Xl~$4>fPil#F^!-)86GG=NTBbm$P;$L3nUyl=Z641O?&7Bw)$&%Jp+S_WVAPa-#S$ytX+X}I<!~9iD{%1SMQ9=n^AtzgB2MwXSA)gLqTcQ;Wh0;j{fzj@>DW)%){Ymqm4@iM{2AM4b7xw?u+uCFJvmr)3USfRA8#dJ$+r@y-Ou29e(8Ysq_rpr7NFw!&OZ03t&+dRm=8@EXf|}bmpUCn5++YJ^Bo^j<u|PgilylpMA6>@*?^;3*<5l`Zq<#n>6SGwYT|rf$rObUQG_Vw7lt<@ku*iCgTvLZ@P#^IX5WdWpJoUTWNZ8_*EVzS%0{S#1DObD3!*t!>i^d^pQWQ!OZK2Zp(PjeK=R^6wxv!G^48*5u-6I9y&W!w4^e+KB>L!G8)gri)n55()8J$t;ln-csy~vkhb+kRnG5B=*<^>X^NzZ6Bg|fi>|m>5(xv@BhTU@5-8+K-%a{z`#4c2sHE+TJ?V?K(&t)(4oBUEyveRJ@`^pyhvntY{C`)cik&IF$CxMhbY|>4V8xoVB|DZD`{n!`bp12=<cP6x4BhTk>hNCw_i&9MsW5)k>CH-#KVZ9#9V_^*&3sf;rWoVIjAKc1#(@vx!2CGKT^m7J<P^fNcC$jM=j{s>({0S4C3*M)B&k1_aX1-v0iSai7=7EpTy;jt4~!BsN@Et&7Ws;9MJK_5W+RCn9aqls<zJWkWm%eXT`(CoW!KBD=Q<VC(<NG;E|Z5<RaJGzrr@SUjU~ab+JhH+tK_iLlG7NcElE$nz&Hh$p)elQr8z<rIX+LlkGgriHE1QL&((Qxk;``-yQS*!EljLbEDtt_Vb9lAvQ~RfDq#P!s~>r{hvoZwT;B)2mv3_+J9?W!=o<9gxwA&go7lMWEdHKW`p9~F?(l>fls=RB_c$v3@v=#dZa&vHdKN1?+-HuqYY`9?HVzmC2yjkXkU8?7s!z`GV6i_q9O{#X=8JuDAGLIyS#Rt+B2xECeRB6>Ys;{avBVc$tUo~*T{95LjyjDP2LK7zU?PuNUg%raL`;v*L0EXQ2($bECY_rQRdg=PpmSAU9=XUIte<YqN)B0I#l?YrQdHRLc2d{*-na8~mS|m$iVcj5h$>?_!}`gxa+vD6vL{b4*K7)$J~f?X?9ym)dPH(;R{MlZg~ny^sbp$p_381!$<Xq!OF25r^?E^N>SE$lE^IVYvhuHq>uYksSVTXONLZo;T3S^n{n|fuXDA#|%@G_m%8zAq4Dv<#kbH;D)jEb#Mx`2aL_}g5Ow^3Qh#Foj(U$@n^{Mm|F!VoWsGv6{opW9?H?e&CIukc+0_(HxV#em{WDkFnoMatN?B2W6A;r*U{~8N>6wgb>db~JmZ-QPXS91HTd}N%8U8?9Wobw}}@kI~z`rv%7(pKfH(9VA<%{*DDF?JhCS~68<uYb$g;W<A~@To&wi52OcLgA99^*qs_#3a)4(pJNUdpdU|=Pa>5U9u0|+INec6j7I|Pa0H`FPi><VdM`>{wnQ>Yu$vz6<@P9_(NB{Zzjt`uTIFl`J8*~EhCvQFdF1?Rk;RfWXRJdN6XG$3FgUq1J5<Qv$LGDb23afms8ZGjOv_Ra}nF*1`A4Bg1NHn>r(>ZPQF~x9IreS<!q(?<^k>Xg+^6$)c_kB8XkvLI9VlPm6*G;3bb%-@vK)_R@`hh8>=ZRBcsy1N&_n>&7(98(8CK3fxbNlzh#Sx%GI3Eba?Xv17a8v!(f(C5Li9V<qbJ&hz^Mj4QW+Jw8lXX4<HOkP7l}h%q#;ZgqY;vB+-J8jEtGZjE-mrGOz+hw`0nWO=~_rIho}9Nt6@F$w_?eCsM|rWSRfEuIsv}cA0~BnmiG)LY!DeJ&TfD7p`Z`tS8n@Q5UXms;|z|Wa6?5#4eAks;ZJi>q0?iQ7_v-3H2}zgiU$^Ws_Ldib|;1*0iXcZ5rE5E-`Bv6{(0-6;-uWwS;PmQdJZRQmE$Sr=n0*%fM8g1ZG`vF;^sQ&4=8>gZU^tXf4kJs%T-Qbwo{?n#7#ZZ5yPTit@vQrtpBerI~@p18%Zx!+BPGP?mW>*>fLjh1h9(ly#}diJRVVI8@u|(sUERQEGt{%+Jq?W6PBPo030wZ<|tu(0-HCrIe^Yr2kWTYY3r?H+rtI6lF;8U&Q#i=&HT9<tVl$i;Xg69w{qyVYz_%{niWk9yW3G|3%b79rg2~d+k{=d}(K;Pb+-XB^W()mpU2Eht0jzUes#MlQgqLBjNb@J)NE;qZKt<-=fjS$4?LM1ciiU0q_Wvv8Y6qYo*C1fC9rn04yRBOGPsAKu?pBV-K{$OO;DdB&BSWgek|2A`A=wNFV?J01yZO1NHItCs2G)I*HKe2pCMo-h!7z-umO85n&ZFh}L7mUxCFtvOUBVZS-K8gn{DbOF|mLL&GqPjT=Uf?VZV>L?f&qn$BfnUjBhe&!aBs*=o`wm`F4MuzCG-B7`r8TeDODYg5X$?;<Ff_dP#=>Q4u-?+rX?oNoe`bH-XVfwX?Ywneo`@4fcX7_rQB@Z+iNQM$NJLSqkXlB-mHd!=x|vsx1;vaXrG+)KDz)A9VZlzl7Y9VnbD0~zl#YR;Z(0)h@S(A}NRu@-NmbLbpYa*(bIwqVJaA7(Y%mHbD(A9ssuC=v!e&!9_(B*{&MjJO!93Le_@$IErDV5qj=sbh1$7JJ=O0SG?|qEHoR(SnECxIHeR1yXDh*=urOPrF>YO%y2O0d2R$%apbVnrZ=BCAZ6<Kb!-IfzBku*@V^rU}{%pDi^5SvYqM<j6h{wz?^azQ%&Q{#+K+bW*<?;2e#F|*bog;G5O3hw5ex^`*W<IeY5URl-LTpZ>z9PSRUhPJli{^ijf$1lbaRx$^CBoiA9i-O7V^LE-DrjA^2?gWbLzevW5@-<_W)BWo-HaKNq$-9=i<F@cC!#fF*QiYHP6Ddv1=+%&Kk<qQlV?=9y&&V$(Gw=7XEdBcSG%(xAP#65)0N@$8h4B27^2$laURVC?9Oj$lAc7&q&g0?G0<5t<gq6p~tj!YpE9!4p6SqVC<W{{Z@<YD{#}<3PkF3)B9<bMVLul%S7T_JK*%ihS6frmJd*g>kYxa*P_T+R%t#!4PR4JUzjP;Ks_=lVMmoss3K1_X%1>6%T+NTjdiSu<LIVtT+pF@*DIC!t+v|&e?Yj@F}deIU1mh3>Eb56Gq%N1rV1Wg6&K=c#BDKlS3y?K?WqM{lE&M4K{E(L6V%E<m_+*r+Pg-URPI5A!m%Pq)J8=CAvj#7Tlyy8-^fFI5|LG!uu2~x|lsr_c?h2K!=UDj4AA}rThb!fw@Q7cEZ&$pOdw8Lqz_KqKq0nFZufND9@7OS9u02qT{*5@)Lb5%BIW+Vi|Bjx@e5+JP?<&K;{@$XR7BTwF;m^6AnytY{S?yPOUh$LV9^fOiSjQP9DnkOco`J#ol8!SeXEyaVR>&O_OT)WM-J!r2ql|1odk_RnXpJrOlA7)-zJ<6H)_D8;9irwu29ctkPt6vPG<SDtR7k>TEV0P7utH9WWaOc#UonfeUTuuBPnQtS}%ToVfY9X&OP~3B$ScII2ajPD)DmBgB#UPN3RxM3(Tuv)+MBKV7K?K2(9VRFayA>OzG|1Bv&TCyB+H2-G-zXyTV2Hs1}<QjOVH9zYR5p_pj&1^08cp5&74^jl-#?i*LPa--(-g#~w1RQxJb=IZO%$i-?OtFiQ)alq)_JGu$VrSl9Jg6Sul&pkx2A7YTub$i8mFSGwttRVtDpY?y&CCv2^OMRT{PYMdRj4X2EBxEWw&@{w+TcH&l{yggGZ1>J1MGdN1yw4W{TsvY4GtySF6E`z+J7%wzw04(p89q${cxx@&4-6r7Q+>0Cc=ZZ$O9tNFs9@L0%%nuq>{slt^aslHBc0Co^!h0k90&YJCPh*+2}E`-mPF|s(c3JxUm(o+Qr4NdWtOqZd1D9)UT3$l&Q*Ch_Te8L-4<U87dvabKLmMp{kF`o9Ie(5Z`SroR)aRD%Xk}-?JE6n4}y1;2v10d@5kd&yjJm-0Es8+IjywKi;m$8E<DE%EAu^k4XG3L6LlTA7bsv2gv-q4V9O1}>XNNkE9@&`Z*2EL(I_5j4^0_ee{X^HMMH*$PC7TG+R0f=m_Nucf*cJC5||a#)MbA8C4p4%FeLF)sOpCVc9t8!dQun1%N!D-f?|0pMN&em?sW}rU85M@T?=|eRFL%CY*)w+oC9Nyi}?XTcqnsz7?S)+LiUMBHedDeNPntaB}p|^UJ5z)UhiRXqma)^2zb0oyx=o3`clN7+lkfVD7|-s&=?2dq3fo!+ueXT`AI<+g7{$%rsYjb;u{%gyJ(BJgtYqJdsQ+V7M>SRkAYHO9AZi-QSORz5R0%exIZKCZw>K~?bsmK)CiWtL+m@jprKZdW%Rj;34ZaLmprpuqq}I$sg<0e?m0tdu;N55|30^_wNBk>oF(gNl+LO@?qE#@X^9dRl8F^C#JKdQ*^(z1?#dqps&J12wrTQvRmq(FU<B#W^!ii_D)fh(?O&(xESh$&p4|S(o<qc&^eI-8&OgI$WM}{@E$#C|>ktcAP|;A4^_A}hNAD-(fiHAZ$3g@uRtgkJWRlX_;L5_qvH<j?wO$rl9bN4cNwfY*vwF<ZTeW}c9i2q16z|N-o2v&aVsO8P%Cg~RNW88E0TbmAZNhqS3;1+QHhY9TQ`g4GmM?0hcugz88s{)j_U;leZ^kh1$@x6Ah=2Ii**()F?WHdfZ3-l4S$41(Z)YXM2Mar}^(EVE_#C}k$2zxH2!2e0A0pbQm6x#UGF(&%ET&g1UnzRM!)(Za1uca!lCd^J?_AY#;!dv_u-0}Pti;`K+nB)fRCOi;4*{}284#MeLh&DH_f|H8uB4nxu$6MYoikZqqv#q<9^d+FZbDHc$VminopI=p*WhjbY7}t5<8}h_6srH5WJI5RHpwt1@d6s4SjUat<aB-{tPrP)ltuU%UL<}nY+uY0vC=jzsoTVZx&cHAUtqi;?zJ65q8?x5r~<*zBDc$J;f1FSX`m-_TYAu(wHXjK`jCM6+2`TDaytg%FEX|f>h`dT+xvvhkm&bCdMM@Ye#Y>O9w_HzCZx6$2ei{YIiRdW!^+HWz$eTvX8_RXbHQ;)Uz!DZaL!RXxJWb?iw*--6tudVYzpe+soy6`ZqnE??<t$tDj$rt`b%Y<6{OK?SQ4itTscyzjcjPgB-gJG9ShOs!9Nz>Y^YO20D!BVrj}bs9ifpr1r5b600;VX+Y`7c_A817MV*REP3oFRLUw@gr$Gm;9>IJ-wY0c*O3o=CW7$uD*yIXs1gPjDGnQ+v-Vq5S<SPuK+!+bUlP29Aq`f6`rAG_G@#Y++p=i~1E{XRSLlH|}c1G0)`=L2g3+HYnnp?;4(A9DQH_1yr5xK5{74Nk;lk^~uT=Ki&mo(i`*USMDIX@Z1uFxJ=F|hfB^-T&KsG;vBUIVe=LLs$b*4|G6{h`9xE@w;Xhh!M7=o_|x+tryLA1q-cM$}G;jUklV6?2t0@zSH)W8XVFePn@=Gz6Xa@ndYG)!_p);Zj9i`8kIJ52@#-t^gBJjW-PONMel6(R#;#Km15|?nc>Ao9R^9++-~F>h%lQaLms<Njxh7YM>;@OP2m3E?MV@rEQAN&0Ng5t`h(I#gup01sJ$_u#pY^pb6FmzLSJ3$BVuaLgpM6LgRfxk{3OV44Ju9Dc-2f440Tj>_34k6$-glu|^saUd=4;SM|kgEU>5D$bz?sy~k{kG#W(qy&ed!p0P8cLo-nzY2C^c8fR}bElkfB;fvB34{3V$Kr2I!R>g{Q7*qM!I+W5Z+5{8m#Ki-wX$dg;ARosPrY45*yJ~|be%2mCRZ&F!r(nThb+nifKrmbL&Y&%bl*$#5yArG>4h!o@vrZ?LBS?yOa4Afpbpk?>aShjD-$=63;u3^`BZOk(neoW=v@yOwPZz6Q6I`^dOU3H8XL5vv4e@TaOJ8ta-X@QacM%2BFxtmD_pXQVroCpG<H&~Suw0Ce7%V{bviG1!f=501<n@<tF&&cyBOrnTz&r}0PA6^EfCzLQO6q=VB6wD3alfJ=!k)bJcZ1OR`75f-okl|o!rtz~y&)4Yp)Ro}(lPD$i^wjFt&s51wM=DS{=EC$W`pjpA_ohJJ|sY6Q1>H6Evy9=gNml=dT0~ke2osRQxeQ|466DG1A{P-g7pzFObJx=GmOX)NIAT-<;0U8uj`AU=X`{bfAM}EtVIy<Dr~itvtwYdTma!1NI51{4p?o7eur=ukBEjWr`K>ZXmJ{_0+sOfm-OB|_=3OLyvHA+Ja3>P9AcZOIW{v)i;K7lLXK<tYmw&UBaC6~7QBB)$wXQn!0B!*XS{y0b)4Tnf<Px|MsV%ZG>)M0=jaR16TyPiU?gGsF~STWm<)LPc*{P#6}=J-4WCY3*Lc+|L>ppg2!gBoLn}6!3miv;4h7W!ojpdyU{);(8AEG$j_goe5-*K@sw}#dU~rr!aZknZ3;2p|Gy`_!b`}}y@>B*XsEJn7mJVSg$Gm@PV;rsiODI^8PIUhl<Mr8Rlt3J=q2r)vbU<>_!56U~)_8@e1h&F~jgf@zbV9LN)(n85X{Le*z9)5N$V1Yr-7__s?J_08n(+YGBphqj+{YD{zr_?L^(!zQ-6U&X1O&_|y~p&H@(=NVw%my9F(LjvX4NjNB7eLEzg}%tTZ;tTtqDULM$ZEBnBEg{-2pHP092CLD0Eyb=&}eJ!1XQ1<6xAz*igV~T(_x;AbtgP3P+fQ#v~=N<E3WuMP5p!r1Y(F%6w`y!)yX{+m)I7Ejf=A9okOZh#ssj)=lF~N(f)@<R-Z_wX9L@S02d~=QbD%H^|Q@1|1St|AXEVD%tY*SPV>hG@Ml;A0<#^`82y>vhsqozT~tzcI;V*EN=xU@<Pz)w%H=N5-=)lp=VenCB$wl`H)nuwjxzVbbwzxVGE&iY?+*Ehl?lJ{0tZByluNs<(Yx9Jy;33Er-&p_u`<VF0RqBHX1FC8g*#hl$29$z55ZTvJ~!Gex`80PA9AGM~iV6gw@>wEH*ptr!{UZXZ-Qt&D*Lkm1g=r^oocu^iHbFBTa=m9W0S2e>eK?PR~ftJm3npJEDN11{1Ppu+LBNf@xnV0Uo!H1T<w`xBUfIM-`>{?x=<R?UqLGg}>HDpFtS9ad}s}hU#qf2ViIb9XiWDwiSa0GzOA43(<;*WASk$bb@R&irb^Zx}Kafe{Zq8bO~P|!IU8PkS!YU*<o}KH&l%tJP6ti2JPXch$g#cSCXPqG6uxS&n=>s?QqE-aanA!p|y85siRgbQcn>oQCYIkT!!7Zr$E#v-qNgfDJKxDx+44K33eJ^e6WgfH4dL@sKmsfJd6v7^NFZQ@`Kqu=9t5~QoFe^uI^HIx3-$#0_(!C%n)$zXbN$-uO2*tMGo<IC%_)&TL1RCHKtOh%VD4uzMQySofeVsu+s7m4*qvB(4!aVv1miLnL&WHGJ<3WCs|-BIUE{<<l<FpC{5)9k~Iq${#0cUK#NeJmkM>T><VT;`?`xi@0dCgj&Lv+Lxo>l>qe~=xB7N1!-<&phCrLKwHW-G<G|52PC|l4xX2Jq%Was9g85WU&t%7YE1EX5B9_E$R#J8ir8VZ94&?a<ovP10AVUiX5#}h9HtH#j*2S46koGhpWiF3f-Ko!XCJ!W%Yf5n_%C>yTmsAJOCY0zY7ST*Vsepov!p6~4D~J_A%Ta>R>A$Ao2kB5yRUmH?x9#a#&+HI~4<-Bbj8R%d>O&OCEXrQ10=TedaU*j2o3MbaafY>@F;*s0zjhjG0*4iRw+gi`yocq2>cK$e(+fLiP&Kf9d&yNvYO1Rijft<CcClpHPDlA=T!X4)q+;D|@*^$8gu3^-(_)cGK)wl$0i2UU&TR@HBiSMK)!a;0yl5ewq2fGtP)|giVyUJ;f@7+cj(=nY4@Mxr>7NvYk4)ZlPe}JK3h~KtG|rMW_{<6u62ELjEpcZVcRJy$r<HQOaU8P{2)ho26nJ@82ddqAGYch9j@%gm@?y=0FL^LvSGc^O>l85{2t>Bx)7BL}O2PL2Tgjts@v6UzwaERke20c@VSS(-MkY_9aYaa9@!DogNOxBw8sW``_r=LE7R`*)+Ur9&+<kPH9RPl?q;$e-ShC8jep2?si3N_ucAQb)8oL3dpdD4;L&yY@Iz?@Hog>{N8iWU*a>W%rwqn`=N!{b;(z534p*jF5#gQ=;yQDG9YCU0CVCmJ5*+py5@cs+ZJ!i-!p+&2k`iYXtYoYa4H8==lTek~kdg7fQ?H20e_dP#(n9~Mbph^*|Xess@+4a0~ck&m8T4{zXD71jDTP1$a<=ls1%A-Rp(Oun@%5yhRV3$?xPFDe64xvRocFH&Bn*(LKSs!RyDTtY&VF;2E;@WGKyKd|waHcOigcGy$3AOv#D|ARJpJpeP^c37ap%4sG0b5&>%sl9QvCY&9A|WQ%OzWx)D1hl(y&HQ%&sL7nkKGuN<<&41pDHjJJm4}LCsZeZ@>97FTzT%W2nF?-VnM;bh2BTa87^Nv$TdD&6G(wvY90HnW5tpySD=zrb>ToHos&bIqm&wc7lzSx$q7Ij%|DF^6Hl?`jkj9}6Etc0+et!TQeL`&nWaWTd_Rn2;*Mko&3Uko|A54%%<+0^ZrTBrMzsCnafb2wvW;}vlCPFz-LxaIkWnZTH-H+VR7Jos7qk?hbkkVoEkFk@pC2eq5+WTjfMif!Z@vX(+}i+wWO7n-ipKCM2A2JG4H%cDL<G`8*q8-`CKp6C9Q=+-cue|>@PFI2=5$42`|j>q@*eULr^o`EZ>kK54^)ouQ>W`6ZW7cfLyO6o?CVep*z)Piy}<3UtUcP@@}CG$xj+#VO~C^$9YonR%mrmY`=4Qn!L+(~OW(R!6s3K-F>i@9*vCT?CatGga|UHftEZ!P8~kTsY>qU@QX!@xm7#|)sOAp*YD9|;*nNa~?l}3Q6~uLfwpDc10J=JZ>i8++DLPv8gy;m)HkJ#y#m=4pQSq^B*)yOXZJSP^s$#T7W7#SPnRfn`yC_V50jzz=-Eif2ZLyTJTzR179wxs`a|BAU0V66WSVtfjSPAvVbJtjA*b;(C)Put+G=U47r^)MSe3pt((k*ZUNxvenLHgtl-{;6OuhNIe$_-6E!ns>kk|;K7=e3i!Fo{q&jH^wqYca=U&WW);_6-3ZPfeip!-mNo6}RiTQ!S@H!Pi!lotYn$w<K=8UZz6WPD+S`hy@R~i7Xy$Az56Q51Pq7X~l!2Fct_l)`-hFOYr_;=uc3K+RKk`LsK|IpBr~VGb8Rf%R4@0EZ_b^Dzqz&Q{hp?G8F5%n{k|>SX3DsCQlB~Q@|Mv{;jD%t=P7J27L^-$B+I?Nr!Pxpy^BgfkhZthge6~pKVgWuY(kfNZKQb{KU~GS+}=>@n*kdoGXe0bT0unj(HomLX>^HB((=}$IxX50K9b+WcZedfih3FV!f_xIw}mD1-N$L0;a+7mu{-p8Lmv*IzW{k{zx5+kxMO3;9cmm5J1f{PdSX%I0e!!U{q3;_Mxn>4mEmELZhaFHhDBejl%#_*?CNyhsW>U<cgk#O*zhummwbRH4%7ssjuq+yVxa8p4Cs246+)wP0Ky)3^#162nmrv_SYYbI^5{T^LgcT5qBktLeMTU@?S)Pn>a1iZKA6m1y1Ar=*A~F{Fy{;`YAaKAY5zqbS3yk!gf?v^?&o6eTLs&0K<q>Rkc)~2Z)kj%5hadxtBSXC%zYeAu8(i!}5^}G^PfS*lNxWU1?3^scZUf$23iB%}94IIvH<@Jc+@1Sx?A+k!Jt1LYV;9DB_zSv@_k38m4kQbx6)R!egHnM;nfSdcZ~ro<;y3g}@=!>3ZbHFq{x7@D_@tazWXbpx3A3uy-5HM}(08D|RY7Y>q$1n9Ewk>m2|MYwY^`*=~t5?3+4b2}j{nxo2jzelQ5U2{H^(KI$`HQ$cLoa7ww#LWz}$f(K>y8zC+<h1)9wEP7Xy`fkry14Wi5X7})JE{M|iePfBvb8X%VIa`3yn2P-Om6o-=d%K7jO(0Jnur-6?EEnAZk<^UIl9&B#!vw<36&Q-b#um-PSJs+=2Y$N%NoiP{FCvolJNy8-$Ae(Qz2B2icFb3zP}LdD;P)FOmDj2PR9Yu{EX87E1Kg8)RpH$a*bniwg=VBLL<+PCE`VZ&IrkDF*EyrMSnU&%rr%xTIC$X04FoyA`7(X=B<%))h??0_w2^Pzk-0TSyB6<s`AU!e-D%NO5H!J~umCj3W1tN<4vyky^8P?b**WABW5J7nlwe)G|HV|lo!AKua9m+Sgtr;;LSYygZm#K>JGMk2%NQVL{?9^)=g7hga=(=DHY@$9&x>NAxn1}3V5OZA3(cgBf>Mi8HX6*n$$Z)T@~S4`H1lJQ7R2B_dj(BEEo4qXm$A)`*E0P@YtbqPXHn@24E0pN!xX#jNLKiLmNTf@?tp%2Wpyo_FYiCF1xi1|L#iRY&$w)8nV<smkYN0_N1L1lO(G$@I{-83N;r%Kxa=;WOl_#SJ$Cv`7t*5FxXB0$Dkf@4sL`LMdCc+tj|#iF&PG%6{B=yVE3(8C;Vczfp|j!}mm5unp?@q>v}P=_$PUv5<RxhAc2F}GPwyXXQAk@{{3#KwEO$%gXwV0|e+H^J>cBOBuY0ze5bE;>Fnk`pw%jZYj_;e0%*@&xkbbUHEs6!b&0Nb7e<>NuUc5VHg<fG0EQPZ+SuJkq%iU*(vi5EJ^S>uZZ^GL5^qEJ+FWz!)>p`3#PmKg93ehY0#I_~>aAG^ts}c)!gXFxU@nM$gP(D2CJ=Ojftv_;u-4WFldMt&;-UMgL6n~0T;Y?M;B1`0tr4dde&MH3`g;iw_PxKx?uSc>>q9go_GQndk3sG4KI(X)UlNVHRiI^r7ucKL}4u|t{ny>WL<v!#m8rvz<D%_%t2tk6%u`<!7N98Qp1_0?uR-S5|6E4Frh=oKO6NQZGB@kE1&R?bj^e;K#d-aH+(e&&p^9<SR(QSJqVtc{xovD&^ixo>*d506UjU_kMDbrDb^mx2QYu=QP8KogtNl$v0@e?h+AA8*Xdi+DaFA}jU7|+q6l;4HX1FaRkVXB?;tkrKWjKWEoAb)*_Lq|%V3IvgXMc7mUhb(6^x%2`;p19yaWSL9o5NPnoMmHaagWN-|5hL5akwXdKqJh?MR`6oTRPrT<qDtI%A`VzY?Qnc-ogNyCU%!koW>jRePCB$7*ff`S&h~KAg|Z5JYPN}b=5yF3d-zRlPy2;Wn7cc2?p+1&9mzPCo%^`(xE$Dox+J6?PNlFx_CO}41r%XbgR1~EtV~cUc?We;=X7|325^v9BsLV!0*{K~o}GYDa=isWeBqh<5zahZ0aO=)Olv8LAmo7KZnkO~Rdo<28DR-UF&ym(2~Plju1R)0iSu)NO5++31F3kHQ4&O~y>uiW%K)e02W1qpRNT)}MuU^6gd#kf^QvTp4vCjX0)l`<WqSquzia;_O44X2gOO(nG#qNB2RY2p=l886=2sP@Q7>9G3l?79WiG8)`!<|tV@}f`_r(;R2FHlHx?NSQ!y|ngxhzAZUX3)TipdcaB3PlLoXC`}j|)%Q4q3DHHo!wVJpA+ZXMlxhFF4DlTCO*pDNhUaLUqB`ZgBP67!FJxrCr#PY*CvS-3Jq|NLrGvX1`xVJ%o)QN!FcK46us;WM~`7Pj&5=CI*d_QINO!$eu?rIyNaDlYfy36qEZIM2V^Et!x`!v#=(Y1{ETPYB%Lr5&8Io%8AFx^(BLZR*WJ^A!Xx6cdg|8XMOC4Q&b=MtnKZiFc@16U=B0wT+oeFMLY=<Oc({_44bX1+g&K(&;>oRSj&}Z!);|NI>lxt0bt<6zV5tB>h;Z&V?O6~bE2iOTLO<KRxI9$$u?Gx*X7qX*{l>QlbdFtj{Uwr!^)9o=d&g?vub)5l<45l%9#P<8WQD+w%!ZoMrj>*X&|pFNDxg7j#B7Kc}Aj;5?OtRHHqEgZQ7nGaycv*MIivGfceR-US?0(kH;debV+>8bH&NPm;p&gtp&KO#F_)vq;|cF4Z848MCS=~+ykY>$Tz^|tYTpzO6M#ZEgTeY)#f-V(9lcK5ly7c==w%cwE+ioFD-o`=UP->*}31<zROIVuERE<l2$Nzz&lP_J#(=mY5OXOk)+Oms8oe#(YrB{JkJ4n>w!!&riH6?4ZF&joK=+gIqXF6XVd{@ZPDq**0HI<JrdIkDdlpal_S>)r$K%oFks%PC^19oIlIQ>yltel&?F-vKx!RrvnyUjJ<b6$A?|0{vmbT05PW*nC*D}F`lT`!;M$oXz#+9Dz70ub!jWI_(@`A~+f^*7GmsF_HVs7zI;s}rVQ`!!+be;8xy~%)sR?jx!TL{lK}7?BD?9_oKFeq)-3>Fd1XUn#yQ8a_L<}i|8D6S{Flg%3Xr4@|5W>;<$LVf${U8kOn2Lvu7Hi2+9^W`Bo38lIN277wWS;hV;>MO80J$Wxy4nZY#u=#F&`$j44Alk?(n}+$|EM_i8bc#1JrrQ@e@-s<FuY#ad}HFL$S{i73_G5hgBYt{s*@5R3sPcu@l@8EJl96FZH+7634)7YnfNJG2<)~Wc&i`RfdHE|5sJGG`6x=0J5RQYG{;}2Ks;ybNOPg_kBuFQFOe{%h6yhiw)c6w!%`2pkn9b%sX1Vz4)EROy<NOvAV`SaU&lj+&D1LFDxfG30R#CoT%h19hDF(IjO)T9oR|xaz7oF!`eA0zR;p!F0?0-0O!3&Ha7n%Zc$94qDJTFNq)5*nDWbzfWS($UU!W@)`3z|fo=x4&pCAdir&Vv@pO2dp8md`r@7dT($j*)3xLNMN()=5fO64!Dmjm6q(B3@#a!kaXxZLrsC^`#C#nVkOPIat)@7hbiiOGYM50qG;#Vj$=FsWDvwKPyXvAyKUyux+Gb6}<Ew0#Du()$5gROl4{?pX7yLm#kI{zTiNq0=;Ou!zMC=HniAMDlwYs1&O`OJ1aBu6C)9<WwGlHQnisVYo?{&yX53#V~+{dUcT#WFWDmFu^1vqKb$YpsI7^`e+s1Oq2kTQwh^$jxN0TO6c0y`d6$QB{^bLN6}+OkKkB0i{Bn<c~NyQQtJ44ypxk>h5kPF7KB66kp*6&n7i?0jhEvIDDwD3c>7h><ayIF4!R@BY9KzL*nr>nJ~<IU<BO^#&Jn*q4u=J>yk;2D$q$i|T~FeVC)i=gAaYEIp0ctBW=z~3-S{a}C`?%gp<MyGZrBLXNDI6n3~9dK?k?)A5fH`PKw}>-8*^ur*3t^~(8UpAXR6RLbSyim=XhqpS{S(}xF}@9lxHs8Ijg0TaiQtdYsaU2J*&ueJA-A~Nj`+fQ3jwRM*PX0z4wKeNlP{<KngMlLBilnFa`=c{g`>V3+cT~9SvgtORf+83*F0uj<9ECKN8gdXvcJKw2S^9^oE`Y%L$1Y#bS-AK?92sOMT66*PT1FWFXU6F=6>dQ)ixvqYbTbipdvMG^21hVh$`^!$q<#jw1mq|06*`Ji$?fNa+g-RO7B3#X^Hrr0OZ2rM8kfvcL$N3Mp%YYblA)8`(gg)G+WYos7KBAVR4H47_6hYCaA7^-A<PM#QGX*}h$wwr}Ed7H)H=fIKu&QmIv^H7S?IDl^OF-`WH>PcU_{wytfxtF*TM(8`F6#`Rg<rm_HrUyP|82HiR3UkmOTra^o+m@O^F66x)%OAh=t{ZED+ccg!MKF*~Z49kU|Fyo4FMoY#J!xjav=(|6|M~^9rQIOlHd<Nr7j-Lj`;TrUnD)7o#8A*aX2~7vWA705854Li>tUgV^c`cx1`eq@yaNLENux+LEUGr5BJGKK^vuyF^NMB|_z`DOua%Vz(YCY`NInBTNJWDLbUTG@4{1i-*cBQw*um<C;U#pD(pEwBZq7L81GBTe7vZ8m28eL-g)!4GsViEs-Z^Mnm*$&Q^Rv+_s+0h{V4XYR+G#y0O!lJZ;+`Jh~X>cx#dGCQ>!z44)zGs5a&2?juU<$&d46BbAJG#F4xSc{&$$UXRU@)(gxqOt}#l-3zYxD+4^8tMJRY~(JU`IE@g)@e;LVtye;^W;luE1f=AS2y6%fSSC-CbQhG9Q5TEazmvscO?ouq?31@2p|F0<6(XE<@D-E*aNZ*%99hL!V0`DSIZsCH*tn0}d!pPoBC5Ds4o{8iyFMr8KlU$Z6jr<ume<NKC5#t|y3jaIf}idL7w7z`+uKhumJ9FfqVnYLu<i>E@Ya>LBJQo7NK;J~UsU6^$<hLDp>D>>)+oePKyp%kw}8HVV2-1xrowR<YHoFk>5c-0dKejGzSdy5<XTeZhHzb$)P+TJ8Q7zmaYejN+{x(m5JYc{^cf{T_f&@C<$&q-*)SY2c7kGyw?lt{<&Z3Jov43Aa}v1mOD^qyFwtblJIZBt%|DOw337jX^xWj1|K%b8D!gPI0^E&9ZCgL7ce72)2NkHJ`;P!sxVha)U*=^t(r!JFQ`2RNvC0--r)v$J~vQL9YTCQY}t5)yj2z+vx<PVQCm1l&@6ka!~0f7*fW9T%W)8IZ%RT+m<S-pX8A1L+N2n#cNLvRuWtOm*pP>q*w?IQs530pL>-`Rc?iU`DQNL!$tbq1@g{pTOD!57sxv|wOM>Y<tGa{J#L`5&_<=uc3gA48T$gTyF#Hl7`>&&$O2RFvR3}ul#FBpT_Vd?;$6cr>?A?rRsoC;=??p;0;e`$lj8X|nF^5;2yP{P3zf);t<Y2C*1N2(mxhSk^NJ(nsT|U;+uFI8a`<G*Y$sSR*UyI4w`ECC+N?HsG#JrArQE82M;&P@o5=6rCD@DWYsNq(iFdPwveIwFsGwVEL1VoH%^21b5&S%QE2Rw?H9Mry*J0^~or>%g&X19Y&L{_=eH*pH|G^s#0|6x~ig@jC(A$E5+&#L16W~B#IzjPAvRUj6=6*LitE0o|i2VhbYsw6kA!H)LO0h%cEBhHG5e!F3Q6u5900ij!UG)!)=*<cNiB*ZgO=a^I5*bz^)JIA7&)KR!Zu7RtB78}btAo$0bR`sw;VrBOuqm$Oy&iF#LKk?!jh9kKbb8?utm+rJSilusViEtd&h7FMD3D76fChl=6M%O3SB~HTx`mtWWa)zJr&oo3{Oiw>-&;H$IAO-6K2+Fbkg93|2M5&fVa}v^$dB<d)1$WRhNPBh*yk1nEyn{$<*DhN@RNF%UB=6KG_5x-EeLW^ogFouKFe$-Z7bwx5J`p~Hi_pbPt7q5yCl7n@xmAs9x)FjXo*%_0LPK_^fv_4HCNJJPBe)hImokAhfu|~Y63-Y)IOOT;(_uz%s&9C5A<M0-pM~0oj1~Jj&|6gnLW9_0AI%;k}=&zmm{f1Rq|{lv1ksdgc$E^07yy?>nj)0iyJW5*^xmZ$Yy8)#UHGR$2Xl$s2!$Y!cv|{f=?7MF^8Iw`TiMMjN=KSJ_kE?^Nt<1!OsJ*Ze=K70~XyVvY(6#yF@Eih7o0rhItw>^TUk(2;(-5xEc09Wk{bgVkGnY5R8Jk3t0GFsFZhG8Iw`S7n8W?hqXkxIAipT2AOO)V1p-S#j=IQSi!=M+!x4CotPD5Vx2}%0VDjM$A{|^j0kHDv^-b+zYj1|{%hHB`_!d20&W@PJr(LkEg7iKv|EIAn<gDyY1dL|@^6TtygeO9Cmb9E2*!@(E(H)B)>?N!l4|m@b|Y}W8!~DcH)$o7_zOyjCPNWva4QW8vroV*&}ufY2b8u}LoQd~sv=HnW<mqMq|n-wFwRW$#I^VilPsi5^Px{bnP8Z*#KuJ;@g${&;p_sfG<Wdz9do^|Dp+KVK^+F2bll2-@OJ$_W!H$G`WnN1I#wJ4gOcWYq+msd!0zEkAq7<&u&I<bBZ%rfvdD>{0FkT$=;RR$PicI%XdkP?e=}32HY`bj;D1S@t#Q`E=C6;$bNED^lIublq}?7nqTf4Djh-9GLeg}rRAd>AHxG2ich0q*TrGM2Ec$zGO+i1*!t?~w&P7*Qdt0JV0mrh*Oz3*`#K_LB2_+DAgeLPXtchk2p>&m!aEjb2b6(sDbrZ}-DwM&4PyE`y{RBJqAV3BjnwgBMthX{Zvj`-`**SIzjXIqM5q}dg&S58{_>jX9aPbX5n`Y%%7-~>T@2e>YnYw5;f=t`u7yBjlQ8Y?i!Hy>WS&+HFM0!&gB2ubR)4C}bL(M-lV>r*9%ZCjg$P#ngw`;jq5Q06e5mE=oO+X3iM~KvrG*aYNjYD79wIB2RVbN5O9Z4}>X*@S^qe&ZaxPWX^Zp=q@l=8ZFflni98vZ<WFWf3b2Vdpb^DZh-cVzMp>NNV4fsx*MP}faobKPuat#$KcdS4*Rm5`7Sa#-4K5b_aeCi_zp$T#g<=|DIbqYjEUX-TU+Ct2X+!CnqFs1MNXL|5Y;DnmUz9Nj;hS!EG89qP_r1+lK*vj+GAY)RU_)a%l}Gl4TJ7C08+&pqtrS4jD!*WTa5E5nvg9w<MWOhO@6PN?a|Zoejp+ysc_h|yF4scTo}Hy<s@UW;wKT`j5lwbQjXd)cZ@+S^#(9VsB)%u(^Qwt9?zKbURz8c;cwUOPcvI|3AdZt*+3Z*x1}td49plaG^NKmP{Y7VM^*><Q6Zf~%|+%I;CoVq|-<=0CzWNwU#-*C}(e?;>=~Q}z;v-F&b%wRMGMYjktvm{2)O3prO+oi<*6+U$(4u_4lq_cx>mW38kCo>vd85QSC<0C-l;$p4luTDHdCN^YA>5F88KhP`97@7xc+{^T2rSn!MNoSajKRA_E@a=u_j^NVns71iiDHJN6qRGhu5&fpTld|2ElG-TtDZE7&kx5T((Ab-rKQL_uIIF#jppU+8ns1F_!nd35wcOa``8inU-hE>@L#I%x!ke)nF=Z?W=6$P)FaaBzKe$tCzcC|-a-Zt@8Zo~y4Anui~Y=pRjA2qAao#5Y_0<t}#xaj(^)Zs@qC`X8&(StD8!RXE!3h1I8<fq^r=>9k(ATD)$9ffv2Ibf>gzetpuv`l{~76~|BpYCSn?uI3fNTqC}7XgOuLo!7!D3i`SP8xO-X_9s4^={GDa8*!zO{8cdEQgIcW{OY6g*KVS5N>%2knRgCFac_MX|n;+?1y2s&z$OLRmAKWa|<{g5rgk<{d%{%=6QU{V+M{VDb>S@h7O#-^qjr*F28{EZ@So}CE(ExDO)`l##kd2hdFT3zQ`dos~kQP6?XVOe3WcAei`(*_~E|8u<M8{J-ff}S&#`=3;m>g<t7X?>~;}YXYwpEPhrB&fnH5HPcg5#n2vBA7%yNmQjU20WUmZ@t>?JqOPe-H(J&7cbYU*ud-@N9tzcr42su6RNjf?aa`<y|pdShE83&QeJv`Jhc4z*gs-lD^Tug#||L8Q<X<9GAel_;yB}ayf97GQ%w5Xy04XZ~w8tm0@NU&zmQkeZlG%^M*BnzOmoK*YW=s=dDN@+w?o*yCBK@dF7hnnOTn20y6jG3JPH6LQ2V7VB*M0PSJjo^`|aJYH4!4xzr(w^!@6yoiK_juzEfQT9ct7C&iC`w#0qh)Yqy#4SWFQkL}EC4FjIm|qI>1aDg7bU0FhC!SeA=~x1z>Ud~L!7OdR!gUeLzNv>q)2a)>&r;iq~95wwJjI$?LXwklnFmV5J3WmgShwtM++bN+2a?6Wa}L<b5@!u5dA}_QQIdM(J7);q8(_x7qAI2rZBgjcz@K+X1D0xGGLYk6&Da*JBaY1DvN3Eg8{}d_NVPQR~VaSm<T2(+kr3#Hw|Khq`}x)Em`K4!W;)mbSxZTOgI1G2-YTKjMU8#6hx7OYA;&Ii_8FBpV4<Sn8~Xo7!cms>}e~BJ_GX5D^Xo_a6*lhE3ZE>b~UF1H1;_mVOlRskVsf6c(G9`fO!%yjbKhN%=(}q7zX)!!Dcz<#&6v27T$2LoJ-x&PD^M^r9mAe(Y*>oGHiHjpBk0s2h^!GP-Xo`snhpBxpf5p?+h$|8p_n1)XeI^PH}3i^PpPpPESr81a_j}J5<L6jI*Li5q}v5i1b7d+^i&0hLdIH1YF3!VO)rU#m!rREKqU-T+9LLvG5-(zzR(pz~RqR_q%KVG{PYB+ILNQX`dkBw-GHZNlIjk)KNo&Cf8LIFcbwK{Q=ei{{fOK69smrVrIq(0B52YJ;0@o5i4`pq*xiN1b`-JAzMHdg~=AO-X)zmL$RAREvg+DrX4v!0C1>=ahui6vay6RqB;O9<}jYq!2s;pGGeYKQ-`T@0n(BiIWP)AkaXPpM{D@_n4RWa)TQ9yX-z0}I!y`&%)-N|<BR+nF3Trh<aN97{k`i4A9S&w%l+Mj-3<Rd`1)a6kGt<iPVRlfZFjgETgqiAp+EPej0`Q^%5NH-j1cn-F8(U`!+tV4cDxTt`5zy<kI%Jy7-NF>%QSQnKKKdFMRzZy`+{>1+bh8Mq`Q+I-$e)I`-kCic|ImahbM<^V5m|gjq0i{+|ntPEf4__p$JisPO~*Zv@0P4patgXv?ej(NH#1)6cuAD>9hdAaoZZK;|F4(Od$)A2Xs{`S2LzeK`uC$DMeA&mc5w9<ZEhpK=9}_*~LDd5B*$veLD1FUGiWlDcbZ@J|itr69lVFxn<1K%wUy>qEu8(0Gv5DGNx}Awzy4-z3(bS^g%_S+@cgUDb1-N!J%rIDh(QxCdTZ{57qeq_>edf2iBAOl#3~`I37s(Y_U*4O9QJlP!2xq)v9KM_!^YAP0NKXw@X_pkN^QwO{Mh^4ijXG#peYisZ4W5aFFVQhy)~$$yD-2jVg?h*`T1jB8+)Xx_rI~2p$sLghONlypCCp2^$6mM`_mi7vh3uC_u%=us2X7pXi)SXlR>2OqznJf_Vg}^u$aYl+$MOz_4MM8P!G*9WjsqRfWbJRVNu8_Pe*T-$f^%-HQ)Ge*FCWHH=Y4DBbPzyMz5uzF)~MVf=^7FG_wWpS#!G`<+7X=9u@n+5dg?fBblT+izH~$L9S0F7ChQ=T9;}-q(*^VT2Bygzp`Gx8;84V2iT(pOXwDd@Xu|?p%cIvA?ZDsSWqLH?I3G$H>n!B6owz8yT*$d)tai_;LApd+k9HJ@xxGL*hD<!=}MOb3w8wmNzf+;*spORb4h>H>~CZMlsXvlCq_oi;j-a2LO&mHtV;|ex^hU=jX-kC|W++!aOA6!H}RV)Y9Rwr4e9K?73=Os*1+O&bA(<l2Qk{U2cCr=>EA!W&;rw2M{bAXsGBH<MZ?Q-oGX6eh#I2KNnZ_Lv``Bbo^d~k->sIFg`x&U{eQHS4`Ctz+eF8C{If1UD0TZ=`I72EN=`OQ})eF+Se~|(3c1N;HkHB73LSkcWOi*&DZ}+KT<{%ZmLY*dyXlC`ySmfJDd^4V$^x>2X8(*N%!76f6)JZbnuZFC5?h1(@2y?GMOMw521?hL1B}iCyj&xfsx6OAR(%{aRda^gG6H^lR<eRE;J5|>13CBm(9Y%!_m>AH*iR3BsSw>W57AbD05w`FCWXoa;+8<ZC)&)SY@DuAQWGLdkjxZzzwZ)%>UpX2(&NcLeBkpe~iuR5VD)yFNEK$`FH=CVRHt;=O2(qvg1&6>+#)P@_O#Qp)X{-nfYD2%*4d|ht=@Lc89@$u1jA0BEI;;pndz%vHN9y8Sm}58X~gmSMVfDQ1p#2{{g<tJUnD5dY;Mj!{?g$EqvTL!)BkrOx}t_EnTmBXN~*6{yBCT>72>9-j0fnA<3SGqJM8E|1<AHuI0mjfc+LQaWff^yS$mBZ}f?YiG_)U-EMz~kT~~`p7n&}+t&*b9X19-Z8jUtM#97U4-`evVPwaTAv1$~dwDAiXdW0CNS;qbNZ1v)O+&C;O@!pFLxkkr!e$~g8VLmg8wiL8O$I{akl84J&}1GENY+7OL4k%52;YdHad_Jwj}hd#ACHZMy2UOH9_646WU9$zZnr53g*c#{3iPLg?v$8NjlO}ISy&(tF|ojyIVe;-G%R>i!K6wc)6^0IiVzGD&%A(8=oIl_h%O0^9AUqID4i3?NJQ*=%h2sx85>Tx*KPlE4#JO^icMz1vRAqou2oi~v2{16d;_OXz3FvXte1jIU3Ox0II;0{UDs>+mxI-%!|}c<zf`W)NTl~{W1tVEK@=Q2;D7@wGl|3sJDF5BEkp@HT#P=Y>6s8PdALJp7i@yzAu*jYLL(U=1(SgrPu0&H`EW%f1O(I@pn!;oiiCt{2uK6@Oi1qc!umEP+xy!r_WSE`8&yZfS~se$eEguIRNC7`#43fLmE^rqC%34{0u|y(nAh%HRSmIHL;`4|BV(eht?J+LHmU}UI4$#lmQETD3M(zYVoNtlg}rK)M$>iUu<lsRi<50$Dr&ZAime;VP=!PG9hb@UV$OS|I`I6!yk`fSJukQYv4q_1FFi_*9E`&wK|?ht6>bY@S{%-%Rnn3&Zm^?j)JSuFkUAU@g8oo1@=~oQ<q^F$=Eg>3(Q;&rL5O<inFpj2FY0qQcK)WUJMz?>auMn-HR<rDj78=OTNcx2b$GgUY-UcIm)pf;Ze1!A7SAhRR9#c7uR@sn>$+B3K&4p&c~KI|R@Ze&7;{ReRT*<#Q3U9>3B=_cpL-f%I$;wDk5Pu1sFO0)0;XhA9c^~f7C>n;h3SViA&kt8mA|e_G|>@C!+~;*XNkfn5^0q*E9$sXF_|WW3y|B{0g9NaA`KLkMp8=BOv=<0!5X-fv8Z$wJ4zw~0tF-kVi+VI5r{+*fiMiCEUbRiqRUZ8kK>d8DU^!AB*ZbAVa5Og1OqZ60|^2G^U8n`jMGb9W^_uInN@6vHMQ;65+E!aU&7ymGoS)HjK<7a^0Z;O5kIpGc&>1*COr?b!&V9dHjc8Hp3a!{V$fqSoeX{mLST7HMIv7Ck_F)tlB<@xSXw^+kG6PTBZbIP3#Et?Xo&eVz@gpL{9!7aJk~YGgwe>wj^f-RhILZ$uUqCI*=qfNdybICil)I5z$L$i0yDbg`w2<YP$1XY-`I5?%iU{>pRgH1-MGKrdN3cnKp-$h0+R!2TbO=SZ8R<CPX@g#Q#cO73?y}-yY8siD-1RDWy=~08|x<y!jBBWaEVMyakuKNd1TcDEr{U%cA2HGx^D9x`2Za%30dOn4EyaB8sBVD&969mS(sWl{Hv;OlYv1rDmvH~+gY`%O8$wWh$Qb#Hs!@#KM>_qMmciK?p+qeSrYTgI4bvRYTUzkFBRbVshXcwDL5P7(sL&s$@;B`2<zYiR2>4QrnR_CV@l#s8SvCkdSqxFS*2Cc8ID2JPsw@HWKyzt-NAxQ)5Rd!kaBiYl6HYE7FnJ0*}0<>+OkCz2J4mSi`N3qD%$=P>J$a*?;0Zqy%r&@?oiiu<i<ec_RMH@)X*}|;wVxo>eRko=IItEtb7g13%;E)1R4)v;~$e>ys7xP1HYmIaYJN|)Is0S|79bMK!_9pz_P_hY`gFjC43d_MCK%5Gxz<%x?##K(SODm=pPfbq|zR`g{V81_9vX+_NP*9ASkGPiks&8!7Ta~kh36UPEgW;U`i+<wMkL(L}8i|Qt`7s9l#*mX9>jUYx-$1HCfJR30a(*tKhHl;3)hosyC|&@ZNZrB#k7|5kNiVIi9V7%r3!^hQi-Q>K7owR^A~LE)2NRguLJpR8}zi!1dz<p^??}{eydJrQ@@nI$sOdu#>>tQ80u>C+*-zC5$AR&Xi5CA+fM7&%6MXJvvaz^ydJy4IEUW)6RmqNzjPZ-0}x<>X_xgI&SIoVIk1K#mN76wx)70$`DJW`2UfvvJWPW%rqq34zhP`0Z4}@sNT;9LXeF0+>CPX%@!BP*^={LhS_tl4K8PyqQo>dXk@(c02(wZF_039Ce>W&qIlCdrgTZAsK70);8vF-iLgx0S`Jg9gNm}v6d3nB51wFgJ<i!Gu^g)TDQlRGrPhtyc~thpa_;YFD&AW13Zed^{7$%>h<fDm0+1SO@I`gzQKVbpr1%o<>_lz)i2kooupCJJe{~phltqL*L<=FWs_ayw{hS8z?eGuqb&1(FK3VJXb9A9*y@XArHMj~dA?$MMDyetUSc#J^Vf=d>+#_ZFxkP=!28hfuHUdwyVeGk72@$!Ax7E4WkGLyJi85oynH3(k7J8iqZ#`^C2S!DcXdu(Il?Mfk$o$XKG?LGwZcmOu&~d}6z-rH5b`js8I9-3xCDyiQEgeq{Tw^+IWwOH_uQB7Yrf^<Uimra7LcuRH4S(*-NzR<wk+G#?9(i-b0i%Q`B$KEa_&y$Kyh;r)O!^+{?^GYmoZ(S@Y*lq92s4ub_IcPEzv(_-0nr~!)((>QYbJTrMMZX}qoYAnr;s$EAX(dlOp}On9<Vcz_D3Nf9w>fRYLfT`paO_TVy!Wkog<SnW)#EPHQxoJgX?|UN${K~&=tA8s;8$qt`1GKdn_cR{kX)tH1@bw>B%`ca<l_@Dqc%EJ|?cKJr74RmRHG|^EJ{%%sl!CTHyd|;O<T^%`Jq{h0>g0zu+E$7uz}ms>~g7D(1CRNnQuTVlqDIsE_H75D~tWg1h0Jgh1SdX(ws8mhMh5*$X%Vk2zyng#|7J9Q~X4IE&(cE2%NIs#(yb%s#D|aCY_KUP^)VyIin6jH5zAG731+S{nK(OPtO++Oy%ULz!WcwrQ&tHiIhiK2!*grc}y$Yq2!joFCNLLDP-rNNU5b3XL)<X%b3{Et8jb0og2=2dt=ZY)9+dJdGa$YP)pVHLLBcDydLhv%!PP78`|=)m&vEj*e#PvCBZ|UnOqMEA|&zbH|0iv%ri`fkja>b>fBTpdrlOq!)cCioLEpm98;ZT?=%l$^y4PNdi~2tDJVfjA!xH#W9{ufP(8AyNPCZ+@#moM0MIkwBc+eKBAe|bOP&(wfh-^#h<GLP-9!Z2c$*`GtB{|W|FnQPsLDe3JE2G2oSsVs_E#2GDFI4Q;c&ecn;HpTmD0#cVefor*q&p6qCXbfI+M2h24^hv<?k!n`^OsIRi=F#H{ekf`tR&twWX;Z0M8*zJvCr%DF_eUii{lehdC)n0~(#3}gx5<|SIU%O&~V$LVb1SkY+EuH-{HhsRDywavp%BKZmT)KbXQe$MqYST-?@e_f_o#M%Axr+Tm3kBd=4*$#keJ_H!}!ehF>q~ItW%4aVRu+j}30Aal>69`ie%8sj$pZs7<m_ESTd{_cYm9IwONg{AY31t$vR=5)Yqsa$Jwq+gIN~|6lzx+Xo0Ej679VU+u^5ODWmo=`Opw%0qJ{Xf?D^P$o`3ykp`?Fa<+r7fov}_o;a!GX!whhlh<}J`;JsND{A1Bx|lfIVWTe<P2v$y$lrr6!4qq%TPBX`d$W5IbkTN@UQh@^cau6a@k`41JS-vrsBphbxiHM@(rF)rZw&5&v3AwKSpG%7~ipcjK=60(w2N$Y8}-X;>xVr@pRj<0vYLhBUg@~-I=5EY-o%2D7)w&n<-n<(RGh33+Ln*T9K1a473-porA5et4vH6N?$3dKbR@TIhB@=a|WEBmNyn4Phgren0~a#(_1u4{f7`y_?_XufntQ&RJ(<k+hI@#AUiU~ef)yD~#EN%onpsJ%Gc+yHz*_{f4km!t{f8M#;RXuz0-kG$$+?lL5a0^@B%s!ax#jR?RAC+M0lj^l<oY&<A4kq_Yn26YDFXhF6E1yBtQG4*^B2Ci}RG<{nVFa+J+LOe()oh$je6Gql)#T>2vDBrTYm42!nm6R{<_L&_72vgj^QU9#VMX72NsW>unh>Ji9!4NP0A+nXj4QrvcdkieAtf#k|l3xFvQ7b!Ok|?9s+_v4UcPW>Sm`afIZ8&%v;lLcMU6uUL?<3)FuBB6U3x`~4>gElT=MLtQ+%E;5Dh6*9F%RnWAto?BbUfKOfEL)!XdE1z<_atYbW{_#)ibX>Jjiozs^$X2pf>VAM}@?j<$1AXuu?WT*t7pWGrd3ktXSX^?@%+l6p>9yYbGe*bca=CGAr4Ij9yp7w=^po%P^6g@>C`CtMUDop8Ch4;!iot)DQg-tTgwn%oKIVLkgW#swNSTW%Tem9b#bh8rqmwVgT^P4A)lAJ#1CypG5m=x85relE*IZ0LXDN(gwW_%RV<E!v|(dRqdtM`RjHD9aeH)aC|?ml)evTSn??a#QIGd29|M#V$Ug6okH$jO^(P#G&PfN3K!lv(tpOxbJPGV#>3VHQXwq502CH@u$FowVI|^4j;L2VwrPMu855^kBS^-~?c>MxRm*fu{kc8D7Tz9XH4*NBQqznX4uznR(~ysr5aNjaJF=J!D9UaA2Id_Dq6v*t>LCaQRR9i9=A?J=q6#`{xC#uJF@ZAJdgyWa0I(<o{`Ew9pPB%ruH64m$fzDWv;ZW4`9HMsWMNk{XnR$-6I*jK&;{^B2g7+waHa(;;St|*m`yZ;d1}(*$!hOFbcyrJNI?!buM6q1$ae4?O$hqBv?@QJdXU7mPD}JE5zMMJA|O>$V*=DIb?{d}r4*BD<{m%ySa=%dtlmLy*d5`J(32FIBb=vhyBTht`s*j0Zqbk3TOpWiOPkO=QxQCUX)I)zx|<;_xNSUy<$*2F6BXy^Pad@K@yPhXky{E9-%kz&#UvQBN{E&|cNlEhJh&k?(uzD8!@RsjxK~hbKkicsaN#b;$^d=JwYWE?8rmvSMkyXALZ14y<Iw%5m!&N{OIw9&^2V;i!pMNC@Y9`r&B5Mf{YvT#q%uRRwyDe8N5=ltDtpS{1$=7C@Jr*m%==!tF8@%6%r6uHS+A5pmM??xwMXbbsDqXwM7<=j<howny}Y?2^Xe%uJP#*6<H&3<&=*5C_f{$-n5phm=RsUpa#Mld752hPdW4Uqtx)&OMn%o=fOk{zfxPmFl}x_It;tG`R*H_ZSazD^|7K33(v6#BhN@f+GBU3PhD+f>(8yfLV~oo>F6Kj5WY%8E*3Hz?#L$)!!6E#~S?z82qNo4>jG@i`Sn(-%bBiQ8XUCJT(vYOJFsoDrN1UezEGZ=-a{r&ehMS}e6aT?E!buL~JHe~aI6+@6Mlu)M8J00}ST&WOa*w+PVw(QK{KVlQ+PBd1*LY$&=lV#|o{%UB94pYRA{D~?#bkYY<l`1F435#@twe%K=5;2c;#L?j-x*vvMb-FKHaSr0Nvpq$rbhT0)VMjMh2lG6CEOfiW$Cl^NpsSko4~Fu=46I(%P9<8*Rs#E+--oeb)%4T@lW?L3^Ot-RP(SBmcmt`U}^G6T(3xRK>YIBW*mbf*VC@SxXK%GUtQe|b4QI}0F)mpfCY61^w2e!iz&@wyRo|#%GFgU8^V+(2C)ZW62ko)wVlH4;L5PKv<N1d>IEl^gYg-unp=?mc;#U&&{OxUbj-i4bVX6`o8*(}I1-@bv*yasc$@GfP`B-=8G-Wuz0<plByu;cSp|3Vfl${o!h$9SkJtVsJlKN!Tt!$swhU5ylwcCXS4CcVFydxJ#60ttiEPf%adpOK^AdcXw~YD-#tT9vOKy64gtdm*V?rK0zHtgiIr8q>wF8C48xBY5DlTSkRHNoI(qqJgvH!~J>Ue-yE7C}m{dm3I5lYfJgfpf!1K?a-RO^kW_a13s=vbJhYcBQBE<M=I-OgL6**G?6SW8R?FOcYkQ83loO38#vLu)omUCas*WeE%FmqDJTqj^>9H1VD>#h20;j;CJ~DI4&}skx*e2EMI}D*#j#;_b8D%1!14=YC=K`KTK0e$;(g05TOYnd8d7iVN;hqWZs@(`B_TlSj`GaN(RvK+|@TIfK?+gmT{sMlLf{nL@8m;e}?OK+^!zSJ(5rtFGub6J_eW(oqBE=w}ZSe?yH$EA9{2OGn#2KAQsn8B&|i=4fofEETSi5{glxf-Fchcvc|rOE_~bPt=>2^qQ*T9m>&()SlN|ek@ioXT9>nKJ*nJm@_@|LQ}3&D8OXgTbdWxruGPMPYt&x?H7Pynpj;)oc)9u+e%gDCDC8u>=HC}f75H|HYSl$LR<_3FPT#R9C>LKZFnQrtrGE06uVXW;TA6D&Gek}+@CGNNtg~Pzg4jB1A>bX0`e(w#Jb*l^m}j-@l;*N+L2F%{d}I{g8MPpF5PrkZLk*Hdyda@rvB*w$uQa1tb!%83wDMNv?}R|Nj3BdxD7V=>3W@``dW6s@OxNH8>zuG#y4+|7kp5=#e8hW09>;kOPbiL+d)lrxw6T?<SWzAm#cZ8sT>ZM0Jo%1qmI*-16FR>tsKretO~!%%MD}$0xK7cCjXamM%0{J$I%1&M3-MUBtfWogMOEglAq-j32uftPAjE^Z3*Svq>Fi!tM*-86&tXuof;85yJ3?+%5q-$b@b5FH{HME<h9dx5?^ckPsZF9g-0mP^PUK8EgFl-4;O_F{Uj4ofT!LTcN`M(XyI?cii)5PW?3g}$_ldPiABOvf2>_7c76q>prq7CT~AEjwV<6cEw0o1^STU?DFekr*qTX_VCF!f+%X!v{1}e})WEMcA}{@BX&0IS>MzrcLpI4U&S@Drhj9MyQ$IYMg*+l#VhR~~{Tz!yrMacfQLgtT!^tltn58x{1tLw--z`~+N-eRhF*-=-<du8Z6b=3J+Z_1&-oE=az@~=MyDi0`$H9D5Hjbf_dO@;gZ8BEnrK1iL6~p{RfAX45G@0tXbn}hG8G=0fbf|(O)^vK+8`+ZTQ)FgOtW!ehzM89>0<tHuwU>bf$9==SrKEh?it`l{2ShUk#_&bM>DJ*#J!@v)(f6a+lYs+L<beGGgXEW*G!+9}bOMEj(Ar>SEZi;xm$oK%M5ba=jw8RR6U-NCyp7>GMlnR6Se0=;sbch$VfRGVkUF9Z=s(moIt(}hb*_ahb_2di?E8Z+u!re=Yj?Ev3y2Y?(*6jenem7=?XFOrM--lzACyIiZ>#~fT+q`a9TP>HT%sEVr^Q~UTn>vS=+`lb*tApg?ldK0ZuqHdzcvD<R<K50CbQKhzG=(sap1Q~@;<oGzI2!SOjI$Bq~4I#tkOt;GN|_#r?J$Bf~qY5-E!{~Z|S8|mA(;=7m%YOHYZW6h_Q$)3@<{TR7#)=n&gCqNhG>dt>d%Wc&Br#xf<4nq%#;WqoDps?WkagQ32Out~iZpk@|_6Rnn_|US<`fJbi2FTQD+vwak3IU$R9Avk~os#*BDp4u_TBG6=?QS$M)v-w8^<a02z8pX>VGSmP~b;1M-Zk(6yJcx2B03%eW)zR7W26x;}$mf6|GD)03~$u7@=fUlg{+E<P+T}O_c-kr_C)UaDs-3pU{SR0YA(tD^N>CNYwgYWHo3@k<6;V-v77I~iQHdEeWCria3z@;f|?agq49u@_3WZJi6Ov0Tmr;I2*#i6jjx6X=n<I=a{{Zq7);@MBqIv^v0Mz}lXoycU$x_+=Oaq*4Mn^NGN9*ZBX3%{x4OI_FNbmmCJ5p<rwued~}BgwDC^~wLkdy8S5`qQ?N*U=Oc))_K!?>R04#qsEQKs=8Kfw<`}076Hs-1gkHe@Wgj+~7JH%w^6Y1Ddu)^B{FA{{KSrlpx%bp|>P_tq@}n`zCFSQh#ZXi*no(42<`*FOf8u2esniJF!8BZMe0W8j!i+R@%hQ4*#ha)<M;;>NhBXwThf{G>Oa3BgS~K{%VD4h;Mk!P2uPcB%G6P-w??g_3^$jHZWqN53u@B#)Z0(QNhx}W=xW&=sJn^wt4{B@8wxe>IjkipmH2+osKuc37>SKD`@vxD(x?iC0HBADEzxd2=vN>&csvZq}n=_o>rESiw|xXjgH^(d23A<4T4cPh~@#A1Rbm{ADy0#{^khIU<!gclR@mU?e%ztcid5T7mK4Y(>A8mBn?wqoeBz|MSxloHL@V!bj)mOb1|<?qI%)$5U=3UJQ!)L(EjICab5#es2*InH&B|w`$&PZUFiYYf!XIb_)<a=zm#{~Sa4su*%0RYdd<P`K5cWAg#IGZ3X+dvVPzv|ZmyR8{yZUNmSA+PF(Gitn`a*u4EjP#k}!)O9$%Aofl<2i45^_F>tZqT6v`$wi{>GkgIrwCfC*BEm?Fv`yyXj4^XPv-3Xc-t4^6xP)0!0rxuOT_l9FE9z~#H=uurv`ejzM}J!CU)jCsr`kyBgh=*!D@vC6-0Wt$b#d2=td8+Og8T~$mXa?ijQQ}4$7l*)h2k+9M3_jup8{hrrxcD=4``?@_x)9UtynKhvHqU;a2t{1#31D^OjjqJSR6QE+wru#ST5;>`a`GlNQZRH5#3Q)??DdmhcbAcw8K7HfUz!F{oX<v&v5>W-H<RFCz7Kvi$tazrFL9gR+Qd#O*wnxgm^JyDAFxl`oTU$8=6bKxWGmtz&Tea}W57U4V|1uybPlJGNVfahfQeg%fCYX*j?3nDQd+!Mz%si(SFg|F(aE6%3-CvF1$V6;a>ziHXZ4OH(k<1iLQb8__#Ad5xxOk%oBpyjvJh!D_VZ5;ySK${Bbcdv51&Zk{o-mRPCc)JbPd}4%ViLak*m8+lghv5_D8Cy7?$HmLz*RvPZ4;gar6X*D1It*W&7Y^=u@J{DBr=q98u2FjJrM`I`oqc=w6V6+CT?}^h}KtWjq>^8d-3kwiFKYFf)vf-p#!P1D~H}e2Vj$*hsNnQw{Y7z#kZbSTEZKJS1iT*x+--XxMOoD62bMOxZXTdE-<SBCcpny0cF~$+d``*JQ@c!NXCf0AJs6K9-=a|t_>z{n^i)TbGz1hk^=}%PFqh&FrPDcnue|j4i{dcg23{({@$)?d}je(nt75d-p0@jeFe8}VZ2}XP4zNzAX?Ef>68ljp(`C5hGKibrrWDg%~kwCDhlKy=Lw5BVG@mI?gfrS^m>#G-2ruxktX-BfF153ATr93Cep_Nc`26!BQymjU1;5(@S{|cA)*l~25hS43yQUk^_-xkMbrohi?kN@kU}Cclaw%-Kd1-AfFP&m(a2m`UzxR7``Z=6b;~YuUPN2u3$%Dijmv}aDE^lMqFuC5v(Sk_t`my>!95(5xRNwJ6_%fSW<h2htO%C8nGTQN4n6j^GMmCRSTpC`yweFM%QblLFGq^^iya+g-ubQBIz!hl8pQc7WpLp7&{?%&d*b<f3m#06C8jLk#1rep>Htm#d^zY-4?qm4659%)2QecclHtEW>WE7aWcXHMzD8&b7&xR>dK$*U8F6Jg>c#QN(-yy;PH#FFlwAV8np4~kt8$Kxr&XbQm`aVQ7*LXwiaht(h`bPUzE1#5ke@-ur2jaM3qwSgxDM852vB;C7gUMI0Wq0Ke5kzJk}7`X7?PnmS$>vDtcP2J!%sokYy+O_t7%e-A!cNnOp|Fc&B=tc^l+Ir%W@54HSr^e4U=&u2*u&dlc8lt9K2)AH%reb_T~O}<vve@D=;nMsDFP@^mV<xao%hii{`;DHz{l(exyd=PkiS5A=jzDL1m;^kj(xdv%2k*+#(C;&uyYV3FSxhJC&|u?vb^rA{!4-kba-jl8kY4j_5!Ac;!ekadkFbLb+7!Rt4w+?g+FBZSWD4a(=hZlc^@&&tY6^@QZ<m`AX0YTjh))_4&)36#iqeNxt7>N9ZXiyK;X4_FQB3bwOJ6ky*0MsSx{%o+ewPzdP($G3Q7Sea+#Ka5U61U@?6Gw~z(yP=$&~0P4E%uKx61Jl)|!9GSV0z>yjrZWKB8=th-bv4l8~5+NV7=EyUs$y?V0pzV7Gz0_niwCPhD!X^DvEfl>t2BNT7zksP6YW>qGkA7p2VI0(Lq3J%x!MN$xW{$cJttAg{ewU}y_lj{Us_%^D>^TD~jC56{1Q?oK8SexmOs-74&lC~et_4UYgKX$B6$6fj!{!m)Vrd`3Z{^7!U|G}wWuU3jFAtT0*RYK5OpL;Xqw^eRHuxJVQqB<w=@Y9tj4J!RO;i}9O#{Y!_wjTCO6JJT&oBw!z~Z)SnA2@;Kcze}y=9uO##u%@Q(%rbSaS~sv8K{gF36Q0<I-&ZuX%D*G};S+7>giNWvZ(OFBZp_<58Z}o~?pnGEpg14mbgf^{>d84qyny2lfPr_%M7qd#y7<Br#8N0G%a3NG4JgO^nLP$iz`-v|TefGYiA6VHf@o3=+VF73b1=cOq%=NhhQ(0ia!WJBZMPXIt*D&S;W>OECc*gu6syN`_~Q0!F%wVn~2-3gdAMf`YAsY>`Y2_mifSC%7VOLLWt}@#h-1iN@`PC9CG*4P3_+<DkyZL=GPB>%zuGnRkU#Z5gP|{sHH8#P08nehWVR*Uq#*$!_MQ8+rU<eCMTJV$W1Xeb0||9yoxgrgqAg@Fr%ZK7~QTMXTo~P6>5j2%gJ(5S>L-7CLnN%zZCm?)#W`Yb?H;hKQkHo<PT_?A$W0ff-J4TA+$(h;KM|EfdDLx1zc&o6iZ5pHD6qz&r67i%cy4PcY2IZdUiIaPZm|>VfbMIJURZ#SRd=D*>tUv-kNzH-SZhU!<xGnJ6dG1H6Zq>e~f4L(7&hA;y_0`i~VH{qXF0X*ku`=1-UXYSm8EV%mh0>XzDK3os$%pvf<NayyPTRS^Dq_Lg;uHDx+*;-D4&L0>=JSnL2akmBUnLl2$Yf2M*3+}HEhGKN`bq(+;EoIXz6x<dqUNrF&g2+<;bw{}^*_1Klo4v);az4p`7h`Sg!Q?jHsDs86MvzJ;tJZ&rwu-PfR>TH<eZp{T4aw(cdE~fM<18F}nc$s&~^*Zcob%V?6O}FOiP>E{I?!6m&#v$Pt?M%o|fumy{^k4LAw_01w1m%qL6b}%BZdnd$TmXd}aO3KS0yb#h0Q?iPn5q;&!@+I-fuFxM%zbn8Fm1jcro3p(+AtOtT692=AR!+D?YAAbt)Mm2Wglo?pS&N)<*CI-xlG1jJ)W9>aSe*(B8FFr{P#D=-iUsH{#i8J!|11SDU6W}Zvw}1FBwig@2DfR9D&K??5^AToH{_E?b<&M$d@oakYT}l2Pq?QJS_6zeKA#eM6><z^=`(88vKvnb-56jKCL+~d*hCQ-?HuP9=u&^6TVRzGZ&9dtcvR~d&iw_a=qMJ*agiU4wkXZB|64DYe&;Mb*#2?H?gJkW+TQpGf#>)O+;|#-0)&Ra`Y@)S9@5~)QiTeOB01l{)FT7apmbRZ%*Y?+!`5okM=fov13~5=hRpdAQ?AtgNYlD*{s9{MaF6r2@~o3Qug%73e_hS2}7&`baJpBfi-BYIA$0{;~^&zfVav{&%Sm=l&@B2N{5ewA2rtzh|96EyN%yE&N&ti6q!o-f{s!ABKBiI!@DFvrk$IQoO-$3KUAtN(NWV?qlE{lZ><0nr}UfyGEPtzk>^^t9eLm;p2?SjiY6)m99&#RLkTa|BK*X~N_=Vb`VOSnNTGw9WZH=3z0kcOwJ<SUzr;nI&19ZWo`PED4Y$a`<rs;r%q3MX{MT4`h{bqMo#qP1>&Ee0F%2W#jbtjRO!c&-b~?)Ph0YZE3#1-}N}jq>az2$d<iDy33CjgBfQjHAMUE*A6}WR`3fW=41CIz~z?TV9qB388v|V~&2QkUc)o`pP^x%#MLXbXN=dz|}1!9QcW$7K~>?Zz}@?w3y#Jmo$lL;><B<@$j@$+XUc`Saty#L=CFr*@X?S}=4_L|qGn9JxTpkfuP3ccR=c+hV*3fXl`iE_VeJ|toc*jWy0o-IR<#-Apt;vXdgxt0Ye0C=2Bn=u|`67z)G=D{;Z*N^Z8pmKQ#rWhoC1cFC{Q9@p*4eJ6$iXlGAyuaI`O$Xq!0qaIz^mto+KC{G>rMhu|1@N#zFK|>#{TEb4uqUE)?$c1`{tM5Xr!Y-}z$k!53#QXpjRHbc5mk=AsA|ay0Aau##atN=pYDX+jQ&)Zv#LvGc$i|OH6vwJS?tN6j}ggqKTo_i0xn51^xvPCrqC9$67Us0VF3KHkNjnt?0}3iWR|5=`EFL*03cNy!Ec)r96WBgwsCOc<o2TJycKFN-B$CC)h;qIaHTFGs;CU*>ArVt2KpXU?_zLxkMn9p@zDX~^C0`8QQXdP3q|cGzC)=<aX3`8zv|5v%n_wkZDX#4axAXle9N^K4sI>Kh8!9S`W5{%8j$}&yeBspo!r1wN8&O)cl8sdl*ptMN3e)6ED~J8lK9pC7zJ{SU}yrbu<QF0(>4Ki42YfoWNMkU_L+%E|2o~c;8TYc5pft0Yh#w%HTJ966zyuxg~!<N(X~k2lCJ<SA?<>bbwv{K(*(0Tj6jpbK%ax`Os8SRq64q5KoeaZ6<F8F!E;zB#KOB2+I+8&tGatdJa`1tj(S@qW}(bAm@Y}6WVmk4V@nj$oov$L$JUIqa2F|I$!j{S*%0sLKQbv_;f){qLuM7LAD@`~NS2{K5zm!M8QX>gx<I%PGWsyzg*FHr3tt`UEzv6xSyI5qy73-EY~(KW*jH8Zhii<*KEQIy>e!ZS098}^oC9g0GgkbQ$?)c1fggCQxhr$>*_33fsWq>UWj^HSKjHG*So3aVjRsGYZ1Rn3iBP4<KEu&5<dUXZRGa?h=T+k`Wcpt~=3tDXfO1k4+z1_yRz7DCw&&9zsO!cY;}#D)^@^Gr4q)GdMI!G8tSfAg3kRpZNllU5AaP^^=;W2Ja}Ay80Vpz`P2HP-gW$Wkec>W>Y1x~LG#WuOJs~M7DVQ(f@6C>fh<(EeJ8a^SiRl*@D7t@ufH%!lWJvj5sMzEM{fb8;o&ebmDm@Ps-z@%%2zpF>MDj7e69|k-$b7a>J$S%n_}QNee%dKkIf?0r^w#hlb+n%DNV}<WeT6r3$>eerRWF-YC#W=p^3P!v^q=&yF+t67O&ySO3*`%lkpQY08$Yo10F#h#$Ff+xqZWBSu(7fg!4x<-2v*3{QgA_(=A=u$DM$QuE$d!SXp__x2NI3k)ELX<shqF2HnCY|SQ4MALt1k{=okw=Fmh~DV1R13`y?!@{N75NwfArplPgKjiwUCA24Vx4Q9;|gGfPU$;dnCPFQDO=BM$TBA_swjc!IHe^dgl_4H1J*xrtr;xe%emelvFgU^gHipR+w<QT0x!kY2bv6v1P^zO#L7;}LnZ2yFUSK~m3dAt#Dyw2Q6(C%zm-@l3R0^!7Zc<UnYgRCT5p6<QmQI1FY+#w*1$&u5vo3)3H9ryi)+79Ux#y^T#5B@yN)4sO&9)MZeHqFz?MiP?BcwqnL1+}+tf#6RpL-_eDzXDr5XAQl}|%4m<;$ZpITM~Px|dI!D6P);N}jMOdpT)ql~?VLKF5=Q~`hYeD}PDW%AI5S3U7=yOEjpk{k4g$1Vnt#K)TR?@3_`7N1S_q0@<^v&QmaYJ;I0~-yIx{#{v78Pb?WFfmv3dHpaC`KwEV<%yq3E}u1%g%~G=fqmQ|GqA!i2Hbw5*3skN7lV)6-P7IG%=GH9=alX3b0MC^nR2Oav8h!v2s=qVBwR;NyxWbkHg%Stsi-Mp&B%7}&lVExdwpWhfEoaXBN<mosbh?)+mP3UG?>BB`)94+Ivd`dPU=rXEl>i%y1lLat*Vh&?rEbkDrc4A{y-<@yX;FcuFA$DzBAGK@<z=+d)aOklHarD=l`L{klwh7$D-fx@U01Fh9QP*yZyUGnq^k~b^IUaHD1q<tP$AkvT1W-m1o>-mb0(iIHoO}Yq{*=ppS*%E5<$!M)R*j~Hb#?62WK+{<O{-i+!^&aiR>g+*w7gBiOd9}t@J>YlM2OyyyLSWr`Ggrr<6@NJ|u)p#@=^l*H+>z%a40utn1Gb3I7m41jU{D9KH3c|?Ac9;D#D$J`GKLvNYBb1_+=`_-P&AW@6T(S5cD;7}k(D`a9g)h1q38v>&Z7^lJfl`93O=%orfoa)QN6SyB((4P;e9JPC}RpE_<&dyK+`<{wq_C&dbb*{stbYX*Vd~t<VWF5Ay=AMalh>fjb?A`b)Zq^W}jn?`%xS@a0(Okb*>J8Rr9wU0m}trhfH+z@@+#!3AbpG3f0)VDe7-i_3spS?FCe>vz;#^<^aG`mAIz3C+V9lxZv)Sndl-^M@#PTTI3ip#)nH6SJi_Q;=x2M(ueaTSE{L8!E<%~znF>iXG$1XR29->1))7=PA=;MmOMc&45CsmctaMbxmR}ZXGss;yk}`dw8u$9GznLK2w2}T;It`ml%UKjDk1@Nb@@t}rJXF)euS9|l5mpomKj3qM~CUuc1w|eO?VACF^`m7rQBN^x~lav)&`dX8QcW1E*WETK`UrhezVv&Sm~)$_e0F9-9pdun3u8Yazc;%=IF@Ck|oIkSk_YJ0lyi%?u>nV^~m|Teatz(64*woHa?wr260*(hY|jxeW30iQt6gVFQv9p&KqPHNM|4r&?U0E1~pg8<Nde9nvtq)S5o;-sW9IvYpMt2X1nx<?)Z$YM?1CbMJn7G*9`*w>D~(sGzLgd_DkJiGPIG|R$+99sAM2EKq*T+SCCfNH1GyR4)mX2l3HvIl{XTX@^T+UPYdaesg1MZoZVH^7GyAZFRlp6jnR0l1Dpn1T9Kyx)b{jA5nsfD5Z|wS))hHX57He_UcMs<lG-E^lXe0`pD2zNUIA81j58=s{}m~SsLerhEied_y&@kV&L8c7XWJ$Yggrx(Om@AuW~wywT9(FKLE!<$KfC>Auh}2(MQ!}Ag5aY55YeI8d^Coyz{EfO{3ECxU0Va-?A)7kyxl07A3-;-`jtM)d1W6+TjT7cr=o?geitQzN+Zxx0XHp*A!(N6*(bav@v6l9x7ElW)p)LLd!|_^+2)B(^I9fHy)n;AUFa0k!L%=GgUYKjT!YSyRDC?zFyo48iQCusm7JncpY8-USB1F=F84^f3{)VB94;4*jNhE#`-)nOLUS&teC9mO2@;~>XTaqs&3bL9)%5?t9F=>?jRUs~1kPI;P>UT?OeF{d(<>Mr``jfSb7Of(wJ!BR<|6{W!er@k-#xNQbfmn8+W{U=L%Zim-W>d3yQdU!bYbuZZ?}aq=F&k=+!ofN3-Z&k+5D#2gUL#@2e*@nw`|qUMW*ojyCyl!ZB;OYGM{CGSmFeotw_aFR1~tP=Ye!Ebg~)kp<n}b``B^T7j)65gB#Wf6pLcJ(4iN_b(v_1_QHbH4(TMgz}X=-&PO2}8#EESJolG)D06eJ(P-t4)Pe!~R8yV*+D^`a{eH-F1J%qeAdQp-owHQ2tn7t`IptvRB&5^n*TdNTi?e{U)tLc|Ij@D(3=?c92)D>=2j_uhw|7W@iFH&_t-6m~8|%U~uMPv;U^6q7*as8cbvG-ZMkQhd1Qq$C0b<NVbr8{5W^msPg0q`j4N~bh+01}5W;o*4?j<R;{e~Am+uI^@TM|pl166K88g4I@I_4m>AP~Z_IA|NjBximZo>{CxSASM0W=HWyACo)(?uh*(8bVzF<~@sgQIq}P9X@ZdowLJ8I)iYXhDUBcej#$o0A*!3ly-uH_!Zb`l2DmpHK1<U`u!d2E)Aqfv5$6aie{$8oG=4ko(3kf59Sn8`2Ay$bqtpv9{Od`{^l9(Sb<J%lqFms&J^9lfLg|SBykL0eN?jQHxn=#LR`0BH>nF3+Ybtg-ycp)B)~=NBa-K4RV)ijUxeH$IuQItIdct_kX=LFN46v#r!Ar`=e$D-oy9LlyC4sgz(j6&wpi!qlgLBi2bm%G`2*@YIrv@|Om(vzG73|s<YjVo@u5=G&o0wxq*sQ2!vzoKn`g$4z^Qj;M#G4JCf<Vb!NU0SbmRmV_7v^xGiht7jr&JXQAxq3M$_{MYj<9EG!aB&4Bi~7>c&UhEm=wVJ0A$XNm67WyE~Cgqz8D^c0S=&N;8)ZbSZb3lpF=y*b9OK1HD!(z;2U^kC&7Y@GZ$S+0%K(xdewE^~6yNXB6Ixn$r3(hBYc(=FU%5X~+xmXNcm?^Os};r?42a8>yo)7x`4w+g2&yo2*1}7A~5*ivn6EsVXQFV#Q!&o@*PzQkO#tt5<3TVTDx-y~vvTrsg(z!5nipO;%&_83)J0O1)osG)8CU8NQANRp0#jcWN;^&^7x!yunGdy7_x>YD5q5N`S3Uf``aOJ(dXlkJ63%j-{5Kf)!+03prKckRVLYRJ)vpk!b{cDY#8ee<lIc!!l*m2+IZx3a{jyq=L(CDEd~Un#G$Oo1;?Y<;J)cT3P)w!V}NcOpOc^<^w$Z6x<2R6r1`P@Cz3@4i6Pw3p=_lD3h)svFkG+h5v?3ga3{<nZ6PbwFpOD@3O@pJZ=}hh~B~JyvjR0sa936x06HMMES1y)Rz{ET2!+B*+h*+k;8jxXtwma#Yvk3kN2r1?3t&^HzAYP4#f_pvCA14(A$QqI{~#LJBRYh4px7vu}3>?kCR21zge)EXqQch4?sY@<1{h?jW6p<!Tcd2Qi@5f5bIxLa=Wr*>ZXX%WSjADBu}VsNnqI4h(-oF5v+^Q`DzfMhBpnKk2HWU52<$q3M4o^_7r6Kk;yKZcJSutVI_DO^rOH$b&koHenKc7-GzRsTh5-zBdpd{Ft{Km&5=g6`DTn<MIRjdG0@!KS)ouU&r7s<5^fZ)Y2)}p)OifzxM~x+M|&xX#7GP2K+u4Q6BwP3H)(*tkQ#6P0Qz0>W5y2)DG1=F1G&H&hN7EeRNMPTcJXVuY~7ms>oIau@n68^Ol~7Ni_UX(Ppmd-{}%p66;`Blv#f)vP5JT*Z+P@}t#l+no6dSf_5P;P$faMdL?^eLQ;1Sgm@hjBNcHmaYgqsIq?C+iNFN&azFVT^ztkl<!<gp8tNZdaLya{PC}y8`yxKgHW>7CW<%rXgMvU*DwD)d0Am<Mw-ApOss7BJQWHsF7rz67cUNT#rCYGuYK9R6c$s`Sw28y73#bGBEOU@nh-((<xOhpr5Kz%sm@`RyQ4MB9$%|ORUE%ST|WHX+qdw!IYndJywgF0Z1(M|Es*8wz1v?r7;&zr;?sMCwQ@dZf`rH?SDLKfZkqjj+8L?54Tetg(R-(5dvM;q92Pfv4F!u{g(tfFl|*>l!~h9-6>i{zlr9+Yw?VKjhN*@(8{3>OLkK*E;I7?_I~6G+?mQ?JZv^P?PM*2dIe{}wd+>o5HkX+UDtQf{^jKY413#$go=5W<kPXaS6j0JeUyD$tTl4y<Zbf(Fld(uLha(&yDix^5LrkxiMKl1g3GC@)9`qts*IY6Ake0Kx!{02~gaAUFn0kdWb{C^XkJ6xRd*z-VApH!`k!rufybCM)!4DQ$||hikQ(hm7X0Qg8X^lX<+Vma+QNWQt|9i<*G;|A7gp6Z62|XPHf)_Ot=P%1!MF&4vjmqkSYki95}Nk?tfcDq4#mnW41fs0-+Vqc{*+r(JX;#E8dDAP$G)kR%!oNL8>%78Vs1_dsDdeKcqafVq$q1mH*(2bR{cs9I>12{KJn+e{dg=X2M2bW@NZiKtfhtNVKP$|~<4mnVk_>!5QA9MPnqRMfd9U8B;tAy=I)Nr#;yz@T#;iGU;`T@*cVNE?V(^1P*KU}Tu2M$0gV)FPmV$AQtPQ0jSj6oT+fjSgb4K{Q%~32IYj!ygE05i$ZmrgM=n*II_sFg6s=MAG1b3>2r?NH{pHU7$;6LjwqilcWn6jLofqNP(-2uuv8gNl`c)7)X_|BzthE%6U|!A_0H^5rIe`l8Yh|$VHL}B%`4yBvB-~h{Fl4sh5hSEsGJs1aD#U{#vWJ*0X2T<UYo_`*rc^a_d^m%A1_LFxQ<~>#o)B&DEvMyPErPIri%+)6d6MXLjD^UjFNinaVDd#QcgR^UG;L%TGv*TT36Vs$nm0IkIe=9MN%?LdNobZ>GU_{i`bb?_OtQ_L5Y@mLHC3=Z8!8NCvM(_hhMXKi#vpSr-~AU_7Uv$<B?ceR=n@Yu)wujf;8eLdRdkWS_X4uQeqJjxmw315OH9kX>7s-<RR`@-OV=MdrMmjGM7FnJ)ilvtHko&3yIh_ub`eY;T6VzSl1I^^NJzY%?{HF~(T-Gv=7gwj1A(p*yQ*rmOr!Wr@wy{WW&GGTwa(g;6e-b<qnqrNSP45{3A@<GPybw$K{Agn3@A=jztQE1JL9WJR>3u6rrBsJT8*1~5aufF;C4#6t1DY<WmCV_fDUP1HLQe9@lLx3Q%2=kd{At+m)WP|JsH=}2hMwB&^E^#8WS2W|8U8Dz;lfWZ^-XG126fg-F+%<xQUkke9&rrAHC3NQ*oAavz0jpQ*An@3$~^ipb3%F<*_&=urECo(L(72qm$1yIm3VcqF3T+!7$2-%spM8;@cMzD|g7p1Fdwlx8)rAkD&fKUU=XW|AKjSRmAu;um&G39n^g+HrA1}^;|^Q|B<xIz0vxm7JsSszu!vrn5HY(Zt_b!d&^;L~pKfU4o})Yx;!z1R~L8Rly&sds|A!zRGRb{a6jFfl^KkG5x#zBjN;_zZpJ+4E1-Zv|=)vi0UJ4qL{lgSM<3+%r6HO9U6v9Z=Otqa-5v4myQ}#k+@hOR-8BwpQoPGZ=Vaz~*L&Jz_!!X|aEA$#A2>Z9Np7s66-0d*5)R=c*OB_eg5T<}>M{10M|qeFC<35{x7%=^rw*6w^q5<Ln;Uq%8&1)jW0$ctHYp+QA`)f($#xSH+nBZ@cA4;u90S0zYj5TGt*Z8X&R++ClsLKDkp;P<CE5b^=dX3Na!Qx%&~sjJV1w-V_W7z<V+OE`9QxafKCraBBmyfAC^FL~_yy3h4xJ5b5<OeFb}zf1ksmG=TCDUlt+P&viLvQc61thiTi}(BhGLN(#Ndew!0yiio&bI0_Lk{zN7KW^9G{Q52p)<aHOFg(8iP1dEQgC!)o{le>@^e5h+Uh9XZ*H&}2$h>4h~j{w934>AmL#on#El&EY%ceIA;fWRc&`+h~~f*0XeN{z~4goRg}Dqd7C-AX)~NOp)0D{tzoBYcRU?LS^#H=?%87)dy^+@!M1d2~B>T;3*`P!?D5rum^DDyVQN@)m(5I)=wPsRP^UQHi^UxT56{=WoAsvQ#*v+kg*?7*on<vmmlAnhIhu%DpZ@R_w^il!nej+mWX?R2~KC39zwQHAu5U5y7P%zVz`_TsV%wj%;rYGzLa%low4tXUuA;4{a?MWvjOEQ&LkdlstCslwlmpD9exn*9>I@iZ|L}au<U)CzJa4{zq~B$KKfusYBKwl`|OJ{iHOmY>sOzE2^pfY&dCt6BdqM?3G1lN)BH%K~UbNI;vZ#l135ex`IjRh9O!0MKo|vB@~tH2qB3$pIWzfMC(G%Ey+;21U+!0dYOfZq%bi$S)i)}nJ>qv6-i$y7P13ly)R@@#F9vy@POfWXsSqk&cT2dnCFb%i|V`fB54Xmaat^!J}3-Loa>Cnze)3@DZ>hilXmdQ5>(QmEoh1l>0caGP3FPK`iKFkO@(U|WTOv7lQnWV;jQ2!jlY#*QYCf%u9nXx63}Ay49gYENhVF>iglBMcc*BX$H=pVbJ`juSh?midDTdj=V#NdUSopTN4U)22~L0>SiF-SUYcYqtGwDsM@mP8!)isg4Wtr7HaZ9>cMNMo2IlnCjGB8J$VHi8oK*h?HMr`6ca~L|(R$TTn1QaGn;`*&0`k&oi`EbV(EO3pN@ikBp)O3E=WM1QKB|mOgLr-xY&G(QOyl<a?T#A(fo0Wvj9F6jvMBTv`RVWm@PfP<>3RKjjx&zMsn{^x?hmxBOF(qWAF6C6Ruz!<46LWDaY|A+Xo=F_f*s-Z{Uf?L?-Be@c&elyzf!fDGb|iGmJm$*RR|rOS6o1sT9GgwQ|pAj><<52Jf5?6fxP@QUI@kYHsPWHEkK6^s=FCk^{O9?*?Cc<8;GXJ#l%N+9g&(XBW#Rpx2eeSMpJ2o3>VgPi;!=~_i|gx%!A_N&S<<Q*u<JI2SN}4wo*$grE{deBC44UP}1}pVAZAy;}>qO4+Js@cco_GlyU0hEnkE4wCCvF$dK2fbVw^V1#KLZFp0!8`C7|2-Gp3t)H~mgv)FLD;1X_ZBwR3x*;54`I4^3W15zaujsj7+u^}CR?uT;030=M7YOQX|k8$nuYmuxr5*rfNY%^J3yk@GRDfpFrb6pQCRf)6>NC<;=cA9p1;1OEehaNkq^46ucy*>O%i@x`{l>NCH!>1UtK&;ehC0u<B=Y2Fp9j(UIhj4%x{&y!&;ayCq*s-LLdwAQtB7!!!&^lYNE?`imQ<+Hg6C~zz5y2#o42D6#&G=Oemn;H`IFT9HAu!hnV<lpT%5;BXsb4zaf0qKu2AxXP`z0VNK!m`3vOtca#z3=cO1)TWFPPZ&x0^bFF`V4rKdSX8ZhwnkqgVxzoY(K+vy3amcBM0@Fc9r!mU1q5pZRTRmZ|P|VPcd|h6*;BU*Rkug6Bh$eU9zfwAS4IaJi8xKAJ0lQ~RkSIrGhfOlKI8A(|aMCy1{%D8N$Wyo*u_^vmYm&>Ip?Hau5GM13l<#(XrY5@}j3tj+f-jF=bVy<c9qd%%CwAIiXbM3<vNsMfl7l|9;#I}aZ6|F()Jp(%fdMCz|(IK0-`#4eOg_g;0?|I6KnUwxuPeMStA030Hg?3b$Dz;M7s_bgfF3f`6_G>w0V=*|HYXV2Zdu75K!brKj|Mb26puC|a2nTVFk2(20J`K-jstWLIi@l<5)7)jTLG8L_>dn8<R(h>Qbs3#n~N>Sqjs45U?Q0cf8kE-Hxp_I!F;~K?}W(?jhpUzGj71D|A*;){45F+pl?kggDggYtmqt((dmF*%3N|;+NpUw$M)FCTvY2)V#g$7pAHhL~&&?WQ4{67XfV$AeyJ!{;x9!ae_miz8lG7k-awNfENEXHXgL0z6)LkWnp1c7xoQg%nL2-wlDe2b6L6#&-(Ei|#(VBQg%12vG?-k;!4i^v=N>~j(hewFa|`5-q?IAj-sM_8mOceN4OFBt~0OAg$!K2QJ#Pt`<D#=AvlIF2cMZN<46a9aQir&!t~TGtPQ$&q%ADz@N@EK{SOP#+#oV$s54r3L^!W8G?VP;HHr@}O!5WNHU#S(WubV)Y^hY!y}H=}$SiUFa&?9Z{j+$<_D2-KwiF!-mG5#)Z`UqAI(izfqKgE~S);d4V4xV(Hme6bt<?b$XGh^r=@6W{uF@i#=N!aFrgv^L5u>3M&<*-Sv^ZViFWcHKr6`kqDSq|F2raBPYPBuH7(68-f_wxpG}y*vfcKONNcz*?L@&riWvUqv9$Yl`zgIou-vIlT%YF?R_Lb%YYtSXnS?x;w5^`D-VJz7051d4e&4&)O;A~Ka(y@32LO(U{k|$<D5NXsOynvIJb|%K_BOh>e;oI+~Pf%M+{m(grxVrXHB-etcX^!R6C~<DxT6_8~9S54mFhts1#q42Nc-@PgD{OZ#`1C2sPlzSz&X!4GW|kX=dfCnM)0X4FNdx#c~l7HTot)3D`ThqrP8IPpV?wo#U#mb?)B9kNe`#>$?x&j#eqcJ^7|DsPop=Q}s=bz~35Rd5FQU_B*ju9BW^(g(s;`t>~fl2DiT?V5#5Wf2Ru(8fK$X%(#p9?ZN?>{4Be^0{|dh>@KW!ZI?9$(!ml(0-dTfTQ=Zi+A&}{W_2Irggd9ESLBI&r4ss*Pmc+&ZDjyMJeiL>v7Jks3MI40JPG^f@18>|YPdmTq92ksiSo6jP;Gy15_Fq`QM$$iY6VKyMg%R7;k(@_KG_*x(f){0i9^85DiKs2+%~|D4N#Rd6JB2X1%WLtD^}Y`6Ph#pU1^!rccsNX+(d|SDyuQivcr@<Oq^G@A^%2Y+?JUSLd2+Gfet(xa!`zbtX}oxsz>isGlalzEMv0DZbVi)Lu1Cjn(*P~X?r0h?Tdkhdd2)V)+0*xi8+aX!sl;}hmPL9*ZEhb2Y+)ssT1JHjWB+4YQX;Qm88JBMD6%*zYX^LOMoDj2L@mHKn!O&BheOb1fJk$Q%<5F_9uVFeE;VI!0X7nzeQ^(w!(sH5HRm9D!0?58dW(a=-?~g`k8^gk=}~P3G$-aj!6_<C-0QIvXsQ_D_OZDRD?aKQ;E3jy^l;1>dezDLTDUq5=C|+r;ay{9N!}Z+$<{`CNx38mW9J-EMW<lt3GC6aDmLpI=j<{J!9J2P7{4fehrEO>CfhXqN*uMfyOH$aKEd{Z)dU6jAGMt01C7?Dx(9TNDvMI^8g9KukT7HD~ev_m~gU8YQ@}Js@S~Ubp_AHN0I~&fpZwVR=g~Sx!HkR<$3volvVV*D`>?|Zhpo{?3qsD{0%)`{UT)eC%=q&v^;)$P%$|it*A?!guFY@Gr328lUdu-1^}iOII?yM(|29Yy6TdIhR;`odI5bxbdYG-$6jV&<2^`p%}5z@`tyROB}wT;0#zz*O{8hqxP($pUMCi?xkaN5gAp%s0L|HroU*~LF4NSB(!o35)c?gnUvKlYKfpbTB6wj=A2CRZC=K`?;*({NlVpAx&_!S#pW*M@uMp^&YgRyb#YMYru^jE1NMP1KXOa(0qBrpZE5DxKVeL_(YpC!_Br;ue*tCkeZzS)2fyw$zDxjvI4M>iLUlCn{xB^Q1;h-|No{)_wGqTZb->77@GXiJ>2LhS3d@tB0itZ>911)EF!QP~ZGqLfnhA3u_sWC0PqU(mQ#1YT#kZwt5mTEM$E?{`*^hTv;^pl>+VPqNCNok0oEtxGM%rA5jG+#~s%wfe~#ynf0!kbD_6o%_>EkYs=Z~@V1HScSdtxb4GOM(7{$5#rvVKe=dWzo0ks2``YSc`~WAcgSH8IU~8Jg+Fo<PaRG5s1@MSZZ%YIa~@WObD&&c-AFkCnpLJ=FLxk^&m8{UJ`^)ZhR(w#yxRY<yapln>w&p%z2QPmm;K)-mUFQ;9WWc164@Yy5`;MPKnS%%%8W2w{tT%Ezo>aaP&SEF_qIbRNUd*7o=J+3FrET_Ct)ErrIW8cpDv=8xOq501DE)7a4#{G8`yAysgHu(omT?Qp%K4N~9o#$cTb^0dE0w0TNZda&P>$=w?GFiqNB^LM{V0pV*eu%vH1*yG5C5kQD)J03a~nQc_?fKoRr+WkQSzvY4V%;^iafLq3tYs;|rT^iwt&2)Dn&p1qUlc=ZV?`k2UDg+5HgRHM3hm`;Z{#H6OziHb^;=v(2U%J-b?k)PvW;SZ9KlA&QDN@$^P_NkRibni*sue!o^^_Lvv3+dITQ5b0`BQcbZAC!fow0_1!o6UT$@<ykD+D)__30HBJ*zjK%RQ$wbM(wFOW5$$p9#Utzq!@1XDc3HZ#S4vaN8EB;-UKb_)csM)Hn@=(DGkEd#5`dc8!Z()$h5X7e%4Dx&+5rIh0roV;)_X&(tWyF%h6X&i%M}96gI;jILKP+YD2<$PEN>o@<>v5VfuK8N~U5Yb_M5r1V4L)l^LyQL_;aX@vVm8jLDsA#hBSaWKc*W*fM_-Rghy*tPauQCXK9_Wa;-u_LbvFW%6`}d=r0EaSrOH%p=ASDbN@twL0Y|cG%L05{Zazx2T9>+)L5l365G+VquG$>@=5;#`<cWI~=ubI2q9+I&V>o9jUrRR`(Y*6TUMQvqr9$POMm6?KbO=*>+et%`(!_5i}M{S=Lq=f;uIiMV*3CmryJvGE_nFkc^#gh8(lzj8r>`p|BW>v1XT_{I#Ez)TKm-!U@IDG(_rU7zzc2QU626#Hy2!9TIN)xrZQY(g{g}Q`#n4?>AWBdW%SN@DdfXaTZQ%f15h)P)vETM(Qk#N*Eh<Q=T27n0y7IiMI8Zf0TJjo0<yJ=w*o|5oO`-Zr*V)#v{RgxP)=6QB#KDF<17blSvCtU9^6BY@BC+&Yh$S+3721iEUjZp@uZh5JpXuqUfWPo9iMiESoY#DQ!pcETS(`%%y}vvvciB(PjSd%a1&wmy)G*<4)ts{OLrI-jX?KESu^dL)22uRm~^e5;iN{YCe3~k9ii7f#azRMakNbLL23m#<TY+dJyF^isd!&I99GmL?a%-nUTfWqWzDF;uhg3<uSCp=&{0sg|l&pt%_qV;(La*l9btfF11Dy^8a!{O2o|lj3`W{vMNTR4XJ_<c}fZtR7Eq9QN^>7OxYf1Dke%cuXz%gP{eF3H8ip!R-R7UNayKSjF)js_%4x;n-TsLQd>G3uK2p^<&dt57B|Wmoh1BfgsV?xGRLU#=23YN(c}pAGBV+^9+{cOy?#7p<rJl*qRNsH+H6S0$DA@Iu^opY4U4~-mo8DqbahA%*>L<#L85BohPX2%sbSHpPAuPL$qcE^3;)i>Z0Qw+p{NTzCs(|g6V3Ez$&8t4Oy*Hu+N+8uAz^#CO^Nsv@|%kes}#!5zIb=FNySs0sbTAyOvQ9<l673wxr#oEnulbKkg1iXrI0wK8yQw#QEsSpQ`EIzN~YE+p&?P(Qqe;r_4=?u=p=h|7!5PSNXdy3S;f20v=B=^0epy@K7}gkiNXI9ljz=vXrP&tr~9O{wS}qGm49kSQ5A}av~76lj7&WCpou$=shMVlkQy2ht)zHs$do7R%499;Fh;5N#%ekR@#8{gOi7z+f`prjkzHnKOu1?$F)7x($0Eb18Ch`jOl*Spgt(J8x9}lG^cy0TC``?)Jifv`=yjrbl2H5>-w0E2iQ;(<dAX?sdc3Qs@z3hCX0_EwO=Klg;(D{(bVacXekYnvy@cZnk&HB6kl=?h4YKw!&&phJV@hU=su~@NVaVvKx@WA^#I!@!Uf+MdEg_nS8o8T`6O0+lg7*5We#K6DBuomKlSZmdZ@0~MEQYiMpT_4*$1J9vIqpO<>0kcL!mKT|p6s9!Tf^exB{3g1df%jt7(JDov8pPKOBR_sn%Uo8<YApSWLb3D{+G<G6^1?=dwlU*%xA_Thgw?!f((%#MC!}7aKdVEA|z#${*uXyE-KDu9x2B|QT#j@ic6@3YwoVzBvY0NFi0SX;&C8qYGgY^gU%6(3dQ4a6bwf(T}L8l0Du7i!ORTN5C{kYV1rK$X<=U8rAGJiO29@Tvr+~z30FW~_g=Y5P27V@LB#1VvKZFgC;pnv6Ktf=DS6DLE3^`Yo}MKEEpfJGtvPiLl3s)y<>XTUHMT8B#sSd5z#ys>n<?fSWHR?R>e;YPU)D*<1Z5Rui+56_WdkX-@aHHf=p!mxj=I@Y;=Lg2mV#Vf>lT039S+wOJPsfv_PIxTDeM7K9!B3?wI%vv`B)l@kwkX6Y)}aE3OYhi@4#^=^F`-^Mjl&Q1xOy3T;!_mz@ia>h@>;kHJTx=f@f0OA-yZbPWnF1$ULU?8H#mt0pN}`fT%drWA+~lMC*i}DUQbisi~a@WK<34DhAGj^pLxBcS>y}`yy8N1n=Nrq^-Nei>)@hGtfViTCa@5i$Ii$vl-C^dY;@WR6C=$bZutR$pp_}+&#S9+-u0Ex3R!V&UDS5go-}5YOx@UjTgcKVrL0lsZktv06JV7ca)yBi~{__U&C0Ad6zpn-RMJW30d>ee1#7WKv9s*<>aGKwY$<|s%A8%reb_!nS(3lf`ubs_Wih>IgLEG0uDW{;xJkauyV6C$UIDALQ-s+v(!XN#m!vj4rZ#H_8~Z3j<MJNuNnhG(X(e_p$V94KF5;Iwx|1-R&6VusX+(%7Z@Q|$1Y$c-74=|7QJRmKlkue*9_)(vP3$p6I$f3J`w>{@S2NL16GmZO6JO)W^69!N7eiont1LHdS?CGoCF68*dJ>iNx$XC63M)hSe5IL2Q#mlm2IM!i?Z_*x>ob(xr|bZf(PZIqsq~*fK)#ERj!mC?PS(l7-B61%cp;GH_cR+{w2i!BkGJ+kK8v{q8UGW>18)H*suvLzZ|Mv6s!D2?5OgxyX`8VTUjPd@Np;q<obM8Z|a7wULQRX$hug6v#f()*EY4AF-gr9Y}st8tNgU)!ZSOw&UGnw1`RJDu{x5X+P*kyC37vOsp7Y`55$>VejxI9>SUcGnNFKH9R?uvAXZfF6FwdB-f2sriKBM6K>&B@NwsadWA-8naZHPX(m_NehPup#4F;7Qk`%0BN2xOYHer2S#{mG83|XCn6#&xzu0!+a$uXd@nvt_xE-QelgzaSX2h99+-RRZSVy~gm&1__L2Gg*WkhwR^vc-EUcQkQS9n-999NAfBUaK`P?kVuw>E&`y6)PAsS?ser4Be<&-GKJhp`qlOXZSD2F?OtwO4#1iH9_o#tQDHf{?p(ETw>C4IYkwm*_SkN^RO=iV|7{MDtP-t2e;U3!WaK6dnGSt>br^7?fYl!)h$~I0*Y>&7hJYWX;nT(JB|J?`1o{owxXAlUk3w_J~+T_ty_o@09hVFIpNlHBlN5AJLO8ER01|LTSR-bGY*{rQyTs1(OzQc_G`;|&k<olStr<}QQf#B#>#wG-mCci@{Zst!ID&V>L3m|WrZ&BfsU9qKIN>AZKyigJCn6ZfRpDAu<RrX{cXvGi_+YPcu2+GQDvauk7wh48C9MJ7Pu5K4szZ4@W|Z@BCxlo3=k4_1b6@}8dKI<H5EtQ3l!+S7(y{2000HMoEJPShsXC${qQQQz<Vc2y~W{($9x#I@c1cd_aYfc_uP*D$F9fDlT+NMAQS;DKiy@15MxHZ-PS4Oc$P`qtjSQ^g#6Y@0Bi;&IUj{gU6#^pHo7e^Q1YTj5TyN2+xQUf7h;YHXxWGC=bdI~4^8jD>j}7mJcH|*Mkvce&9%i9e<#nobS0fuAC2t;e?Yz6UEkk`6i4lexzgeAvZjzXo`1_Bwe&XiB+nYTxW|S<+0&rAd#v6}CAHi=@jcs;QSXRE5$~I5cQZz*KaY!-8F%cq@f0cj;jkx!FEa%o0Pi&0_r2gl7w^AhzSY%M++6n%gIf6>@p3R0S_Ki{_<SxKUs*Ujg5mq1;-=@C#0224kBGRA(?i-P&JPb-*42wsf{>ap{x;Z)X#Y;BiGK=M_qHA+?6)|VvV<QI>yBd``o)DH15>XtfM@c#Pp|TRg3?{BWFQlDPOYC3wLq;Yec9a6D1W27F3mpghZYm{?-KcFdN*u*I{S0C`LD(wjRA27!YjE(>qGZM$S_1ZT4FJqtrfqyn~GU`ZGU)h^o9GU1&2RYKw{ibnI*vhMaM0z7tbyDyBcFV+kd?Z4KjzdmNKt`;)ej#MivBE1o8T4c1=vzU=%3W)gJ}>$2|jgXEo#Jucn{d^(K04>>;Dp$KY~>|98Op&S_oX1H9uuVn9EX3Ivu~-~;%K(C>#mUkIr@`kz(zIp}jd%rVQ#+ks_`zkrSS^soNPtlUPb@;J|@O~T^Cl|b#7<@+Qq+Br4bOcp8P;#IeH-jlXZN{QDs>ljk3Rz*Lz^bbU+G19XeFxqK|Y*`?{=>#}Q4xSBJyrkdl8KSblAU~v3l7^vVn0#*&S9JS75yMq&^C`gN-%3RXOdyb;5Ezex^^b8+%6cpA=QRbR#z^0?i5AF`MXjAi5ox3Z9>w?^H81OUl_AXl{(0+6@NX*k%CQ}`f2zyh+FB+ua6cFBx=H}z5xl7Jjk=$6;JgTBn7dbQKdyWF8SPKeSxc71FFI1eRB6pQ9woY>bX_=vh-rY;fm!Rv6+l#G9GE`;7QJ>u=0`q=KR>OGqcjpQ^Hp5pYTA#P9^g2&iER+b;tX~*l=5$Y;_d-T<W1UqKEVETOT%qQd!e#8_AL#m179eV^&fG9&+RatusWJN28C5CAc-?>S@dfX<&+)y*0W{$ZXTlG(I4U)CVxOT0Y^BQ6K|eA=xZ@l`*UnfSlnJ9L@*zP)h%tfT2Ik$*bInsv0N)TB;3KCYg2p_H}8|CUA_zfc&ug^$bo`WWUOi|fFB&I;_PW*A|+}p1qwRt6p%7qxSFSDMaMW8!q)={%VCcV`RjyUmh`nomuj-n-^1qUuB53sFP0inMt>_XrF8m=Uq5MCfK4sYs(S&5xqTAdT!&Q-A+0)}zB+xr@><^lO!bqqY2^fAGT^3;B&r?Uup<R2P;Old`@ke?^`R36$sFLys|uSpHaC4O!Q6Xn;%_gb2LZxfA;xv?eIE?v!B(Db3&oI&=Q7lrt-^6GNf!_6UsDPyfqaJWc<B!5Y-Z;4Edq+JdG%r}N0jLhIF%AnTjd!XvxV64tEYqjxafTgot`+A>lu6C<YxnDuM8Zpms2#~Gn(=qYjFXPg|4%5nvm(HI08)+z57SQ<i_$~Ndmw)L<|2CaF^EQoWjIm^wJb#{9G<!b7eVSlWo6B5E2VJxUx(LMLSd!EYBVvh{FqbqRP+iWqlq^H+g@e*q?BNf-WA>@H^G=Q3~<Ye%hXfj;dEp-zvuDoMZrIlq4@>B=RUuw|xqtiIu0gTRC!UQLi9nsv6<X+~(op5rO9?SJoZAPBm}UDYv{5JhIMwkzpf1nGdL4@>_GBNQ)1p(2OYN2+pWy3k9Tjl0ZNQfl<Iy8@u@LzBc%>Fe83OZ%G>sy+T(&JtZD<#z2hSynmGpb2XjZd6!o3+tl35qJJ?YGr3Qf22RfkREV+{Q!@p`J3p?;m_Nemq8X_+ICCUFw+Ig(+lJNg|7*kP(4X%j?E>?bP6srA{(D@*;jr5@87NDD5WG{%=ALb|5i@o!WaTHx`@;BePq847V~k=2MjgYg=VGiW_nGDP^}IX}y!46LE@A(j^aER^?^}mIS=uNF&GcEII4Jh>+~whxyYybBd~(A<3;dc^`Rd&NJ>`N8Ttc41#?5xHD80YK!yrQtGXpo&q?{OpjTL0NU$E08I@nhLr>s#5GIL+gJgOxlubq<uUT`|<P>*70QVNbskRhzyx}jTwXauk4aaqYIeA(3Qx$@sBIoRx;7!8|S1zLAL1dqAh``c@PIQDyQ*`Gw`6JPn+bbRb=$8PMB@UXnU9+<y*%1tw|V#&pzxOmvmg06zEd?&A-On`ye>QN=EWgucisC&xyJg6Pz+EeKNb!ls7&UHlZ=W+nxzPZP9S`QkohLm%1L=l+~%BJrP$#(E&T649Po_5A^>nuyMHafq@^e3x%rtKK9DsFSU1@8Q76iJbbR8=FTon);zF9i>UOU~?Ls;futRgs9#@?(V%_*i*QxL}GE)GPGeV4F85S(_O3f7s(0ql7FzYB2RoTTgLGH7)L1h{b!;Vx-;OARutFs|k*%5;e_VE#j63J;PT2O*u7Ox<N;EM;U5u;M;4IVw&;~Wf3?Z#NLb(3bOb%zwTv0r0AlmDZNxH&)dR1oxBua0?WW8d1yz2+Igk~pZh^tu|}M?EgG{HYh(Xm;b2fmJ;8u<2~$7LG3nN9W{@tplv&ykX-cdWkD7ZM8MR0zR`W-i(qABpHT!6C-1tSS+)~zQotm<!mH<EtP^H}T=o!V(Kzk&*i{6&F3uw_H0l2~m20_djP<Kr*;m6e6Ab2tb5@9C}O`(_D?5AORZ2PU_3+{p!f96trw2Wmxlvcron5`psHPH}4Fr2!O!*$$JW%Q?BhP&hetHF8JJKx9~g7L<hwgJ2fgc{64?XF9b3nX;?&bZt;fTgU*_aGr{H&DdH-a;U1ifnGo;^-O0({_@^Cy7)2j&ce}p2R7CgvxGm-~%S6{+FK~C?(j?IBw|`M)eJG9Ol2&q7h|!1dvGVScrKHZ<LNI>1l1cQW|{H*{&mIh2~~OsyL51n(k%Z5AMaBV_ir?v7TqXT}L)OS=-^zM_QauayYuNM5$|{6>=q(^<V8+@h4SmaK|P>I$QY7*W5z8X*9kfQnBE8XP(%JOk`ManPq}mux?EHqB1e`Y*UM=eexxKUCBGW?7*iQgV?&olu_1?7eKiqls5!jgJOe3^eELW9S>I4K$osuqA8lsC#kw&9ky@5X7tM(KP%L&?bTNAW4*CQMDRWYMAnZ$&`%g(P}R<SaD{$A8eoNlF|zd){LHa3fm|QSK(Ce@+4XH0*$n54(JSm*1K_+g+(;h46b}2OxGPA5sJfS2I8}oK2*QgVPPok84s9`%%=Z0>D0hSbF*PmA?2x|CPw|zf#DUeJdQ}0MaSEnZYAG4yx#~I-2L$-e-BR}Nro#;eCcH9D3;ZQyE(LXZT?3(zu=j%FCj)*XH1WbaD}yR!tkfOOjMH5n{^y^@WSjF~dvY+vj8xOb1_)`Qiq_+LfZec}uxI{r6a!vI99yqhvV1X9F*D}VZ-1D$5Wqv&5u&}qyuZ853nfAVQ5&PY8{1N0ei?s_uxPUXk`~`Rc?$@=zW`gG14jHkN)%Jgff+Bd?n?X5W(Qu<<zL1e`i^*8my%Jdh42Yw1mw5Q<1$76^Y$}%i@&g)oMAsvfOpK)%P&lA%e;<RQ0Ur018i!am_O8*S<2xQhc|xu7Buqpe+yVq*O-l4tZ_MVmNK6X9Y4|GrU9eD!k?;Zhr)0}2si@9Dq;9)#7h7ewlgsFCyO70Py~1PgR^w#-UTmOi4mDe@V<KR2^F8RE0Tp%AKNOp!u3@}L-*@KO;EgLrSQ~GBhvbdN{Q^Nn)HQJn*8pRa`pKmU2UFJ(X7?`gA(8cIQ(2z6r*z~hy%|G9T3|L(T6F-AKq0{V1F&){-}7*_<v#}J@x2St+`C`2LM$8HO<}yzbg@US*BfXrXnH3W31h^idp-0fGRctILsOlz@)`mallaa<~X1>-Df^7gg{j!qhG@dAmil=44vdhfq__HXb2?1s9%oWai4M%)T!b2XKa(3K9ms=5vZbSXksI4mg~u>HDF4_=*^7Ls@Y_~fVsryL~&npiaE1)IZ1_B--ZhHvj+U+2CcUsW`6KA&{afJbTsr?7_Kn>1UU&%CII#dq$0Qg81r&WF-ThzMT+-7dPnq-aHGzGU--nJY#eF=X1=u&DhOa5!A?G%E*K`@Uy{O<k8yHaAx=6(HmksCZlt`M6*9*ifU#vDsIpBWLYJ&#f$3-w2|&9Iihva+%0&@enJ^5ndEHwL0Dv&%_vxP)Q>dsDHR3w{@nA<M7lfY^RpkBuy3#FXHeMIgsIOlCfKbs%RFn%r`JG1Yz0bPk=xD<t$QIo(-aq2Zaw|K9a+0z~Oz}tG?7@y*I_7OX6l;Jd{-?B~tTSwrfRZ7x6sSM40g_OY#gO}d`G<Llbm?zYLnT@Z8r7rF|80hw$-TMEL?c588voq+FWs*x14O<yhZ$NUF!es<i8Ox{4@yHb=1)Zk4_%re#IV^4ad`gINvoBXM4_8DN`GWZ{G~6y`3LBpfqBz?ELl))(|?F_wc>nUBfm3IuJtGtox2B5E<c)OZ^)sI4}{k~9kqBS3b`i_sj2UM)1+8(sk&eBe)xkeJTm}?H)Ub~VgO?RR8IF2Vz4E}o7_c>Ng+DBsc}1!DYiJ}6>cg^CHh~N_(_FC7=C<J)7ex(>}o~-sbd}UC{IjU{k>E^2Aq)?oube)w3HM)C;6kp(IIjYD!3ep-msKr#FbhmK37X}u}EY`*fa1{NKK)sn4pA*f`qC}hp@J|rUorBCz6Tr=AvwjDan8GreVKPjHH)R$RpnN8uY8gt}L2WNur2`k1r{A$V)o3kyF&w2Zuv1A?c>c)@-5-HkTSpM88qtjjP@nLjI6cQuWayWQs6LuAqfOxkMQ=;mt(94R$pda7OO9d8PJf3w4&}_FJD+PmI&dHH0;$QWUYCU;#x2u~}AIS1M*i=^`#_mCUT8yhv1z7p7_v!$Xq0v?&jTC{`I>Dn@FY4m}lK)PYM}p1Lp?s>+9^Q7+YJ%t9xvDv{@3D~^vyNfDv!3K(=kCYu<VUnJ7~v@?;YYJqNwjXy<CdA4F@e#a_<M_i9;rPNq5W=;Q3!munxg^ocH(da5jc_EY43{(4k>QsV~sDc_lKcZ^_f*@inQc6-Q2g1Nm%3_p3gdn1rQDj5{5eY?tBqaq&I!2hBek=jlz`@$HSiHwtRILdXq!Lln;FUR}`EM{Y{`iU5rjy!;>=i*Fe?UfgHns~QVjqOo*z79R79oY1k72zUrdvN~Y$(lxF|dC}c7TtFwa2rGd2B}yPJ7==P5+<s^S~nT^&;eK5Z5`WrrnL<u5rt@oC}t*|HoO34h=m>5^T~AW-E}UkOpQn9MX&3y5Hnep3xNieEsLw*e?+2f!1nrItjZG>8=EX)T<{)4(&T~P=bx*8rMR78lg-dPDD}YfFANEQ^O>)Ds&}dz)^S)P)$Uy^Z{2uu#Z_P5=y6Q6><wf#HQK!sr>vumboDJF0nS&C&b{E0FIqHLa!uF({Ir62LDy__L;t1l5p-+(`UZ9WwJ4M@JYe)sI0E*!SNn&Z$z>euvjyY$BnP}_0PW$*Rrab>d^3*R76nXEA;DgNY-w%(j_})k?TbfZSt4gzx~-an+45I%&p1Q@QKbtO0R}?@@mv0+u%v&K9JDV^$wYf|5agP)TTmXJo&p#6ygm|?Y9Yk@#3(M&F8#4S}_Cs_cGP8{e0GUhIR{&Er77qu(gT^Zv+wplaZ0d-;HN1`Lm&b{ap?aH1$+m;G+Kgv;Q^I6#4Cv6ASnOeD(ch>C$jq`HN|ibww>N-%#KxWXYJCI|BAaH?=x0c~Ps&v|1iA+7wI(pYwnv4xCNTZuxvvSR!{e2Q2_<-#=th%jy~KFWfoq3P@u_W@b>+=>U@Dnm(jMi#NegB%(1Xx3ti2|Fjf+HX~i)Gp`fu2#`^oTZEbCo0AQzY_WdJ@~sS9=ef}os%wf<B)X}&FB3ePRXBX_@iSnIk?U%~&JLO1#`gg{&3uu!-G1?1#wq$?OHNm*z^kSM29THxF%E!ak#QsbS`w9484axfP_MQnaHGu?y;_qTp0fY+rm%>7`1F5Bl?E|eoE)D_2oIu@UPG=z!hcTz<ZQIF6sV8nhdjGGz@&F7M(Z83p5!SYKW>V+G6H(TvC^4t^Gv*YpA6fdOYlBsSkDc5`H>+Bj52&z*dq^O?h_dml?)PkD4Su&Xn-LE7F57#91vm9EJQJN(G;eP;t*fFgKzll3ig9$Rx*QM&`foPoVb>^dqTz5HRjFw&-&T#)Bs!glHZ9~@2CSk=`BX`*?35;9;v*p!RTu8Y+ZNpWdPcYY8%CYYyeCro-C;<#4X8lA~FPAl;AU`T+y1L>Wg^*r`$~-!*px+mKg!(bb^y_{A!V@6A9t3e%|Nr{ObDKedXOu0j@!4gYc(mFVji^G6WpO;DuN<tRwMA4<&G&>&p-JutFeW4wfiSITAWI5m567altYKsbh_Q8ey6PGAT?2_dy91FgbI&?%+@}jQ_xL9S>O!=mA(+*HEXaMO_+reobV})B-dJ9|s`4-@5~RXg!Q_(#bC%a9%$lmdZwj2$Le+F=4m!?jG~jjpCWmLGW4FveT5ELvHy(hs3!vq9>!MjLxSk1HLhm7CPr6iED|^aFFPUL?Kl7o_v!-_|L}#W)=D@5(I!w2TzmAA+g0eh2132Gl%^;T>)G@0Os9R9RQsi%{-ITM`qegXOeZWbEjPq67n7){r_M6zY;?LPXJf|+t59(eE5)Iw{+><>K|p49^rh4QchKW{r{Zpu;Dr@>^^qC(%)yR+=U$-_H6j^S@OT^?kOM6*puD6*>_*EN1rkudfB3FhN35WUX<i=k>77yrmT<%yR;<Gf`!T`Bn=Q_@lKD^gRePCkKSVozko``b;-q{&8V{#cJ961FWO|eaWb>ZU7kK;>p!=Q-5QYhm!)LL>rqrFFSXI0>axArb)xVb11C}NZV#OT3$ejgfKA6BK-4B(DHYfl;1~}>Lz!NBY{7Q1Xc?FZz~{>-`FE;HU65nK07)<(l}S27fEW@CZ4?`Uuo1Wy46zL^5<)-|;Q)`zJdOut8X=UV&-FUiAzITKcTU;LazD;+ea4qQ8Gbxdb>m$1`0pCsT{X_{=+g7~SE;Jc+ReJ2PwWkXlc*BS)=5$-3<qK%gdtIq133&c#%OX6f@n0!QXqsv3=+kRAw@()L;{gOBuJ7Zg$^rF+-M?qGIDgccw8n|PMqz{0lUUaKmgN`SR62|gfS$FYBRVqz%wsWM<b#DKX`zeCYL1ALb96;yn;_;OB;#Jz+<Yx<tZwc3BT0Em7N@_9MUt8w&Ks|#)_Di+p}-n&T;%ws}M_dO)KORA)K4aiQ3<Znz!VXM26}gdHby>IdLe74#>l1yIy`a34#>(+U;L(GJEV%7-<n!bo)x(?aF<tR3k|xbdz`Eg%g7cgd!q&ByD7byplm`9>X1{*;s5Ad?FEu=`e$#U=7pp7q^n*7N}_7y$4H{L}=d8n(?=SgPqa~AoWFqHgr5dd1;wo&0!+fk^)BMx{6zd<&1vB0fgq6JzJ;yhR|gH68&s&ow;5i^FQK{q&Rs3U)dq25gZ(1_LYG2>-$)e%a<9B{8g0pP~hx@3crPQb>2H|DhJ6}gatxr@8sxIL3^h_dq*JJJ9p!`C6KZI@e<k^C%P)19Wb#++5Ah=<b{s|qm5!7HH+{OHx}g~n?pW~CO%Pez)uvvp5KgzUIHd3Zvb}=m846SVJkm*thh}`$|haFRLTbQ&%^fl1tMU8@Ss@)$=b`#5$(*nlP%|sYitu^4Q-xUtmjGIJ%)e7GMIUILf<^3Yw{_(@UkA(BH4zW*fN>KJSY$MP)G-m3qnnOu7XsePX)kqDb@#3B=30udPsr&!^)}VV)_Gwyo8;#_T@n)Y<k=xqIA0PI-FEp*h7h0B>X&5NBm(&s?8GBtt^pb0Z_b_0b@Qj;|(iZ-BV;F4#p=0uZV?c+6Bz%n|E$iFc*t?uSb&fzIcX$pep!j17=cVhjR-D1)x_zFpSY`%iBP7m>P^olk%zvF5isBUN5I5-KfqsIMn15uW3AfBJ+jeVZl$hq9-$nb(U}A*Eu9v%}wZ*hMF6Kke#m4<ELwm4x8b+%o(=A6A8A%t5;#VDd)NyhU>lsz%n?Yqrx0K#lOr;E>bm`IlYyCPGBds`I$JQ^6aBZ18>qjJ`_g6<(33M_s|!>q>$)mfJtY`^JHYO3IlzrHXKZ(+zk5862x^j!1MDDuwd9D)u~V+p~OAn>{OO8FAKvK81J%B>5TRZ0I}P$n#7m}ALXj=s9H@J;qJi=vH2_d#q_A*z5&U~+VqF@pTqtahr`ghVZ{qVy)tTaZemQKFuWFSuJ)b?*aH2^bdbbd_sm||LvU-Ix%WU|GD+#MM@`gZ=meeDO|f4i>f1Z=S2<MAvRrHo!~LAho@JFAs=?Whzn?Ci*i03k{D;N`n*6>dJ^owCS^8Ms+e9FHu_#a$-8quNQ1MPSr-!A4SeBV&<(cfNO3}AZ@JLiZMmi3W?$qX{Fl9(|hCg>^%aidn^nN4e5Mq*x7X~lueqtrSRY?pWvY!6!;Y;-*-ZbA!=8K@JtzuyT0;GrVk<%}fovHEyQJO?Non@P0BxBck83G%VVJt$h3<xW<aQf8K$hp-h(~VOVLSX=6RsaV#l0jshIjA@;?$<tO<nr|)$_dzUlZB?sZSn+G7Z0EBD@czUvQAx^H+B{YmR33%(3*B&usaa*R|G^DToB_!E20!~BZZs+#|q|C=H0@-y?JI=OAPdk26UfE*<ZM3QVCD}|BGogCUY7NPoxR107fU22Lzm9>a4;qg?_~qAR}!R5dDX<n9N`a#AN?!D`+P7pw*K1a~bA>QdZtwTKiHLp&WRFNP?^Yuw9oc3;lTJ2j-{|jG@;?o*IHi**@9=(s-*l?#ham5ge#ji({6Fq$3vs_`_9f$(R?gjPrXOlYas8O-=lxJ<9kwY&4yk_7K64OIj3w75@ykX68g^BMe65Ty{X40ee*JR7D>xM((F}9?EmjfP_!tg()B~KR`z4eHClS$)mg;M|?d4WC%dGdP8hsm@nO`MNj_Rl>B%SC$LF+TwoQC1#MS!b>8AeH{+sR11TjC)DzOx`YGam=%^2lz(yalN+(!xe>bS!e1rN%Y}9xpPWl+g&-45OL-VT@@u>bN#@)zPi;8G+z!GkrnGAP_<|=6!2WG+=6n6l&Xn-id(98p}&rI*0mqJx1-8b-W*P?!XD7Nw&OCk}n*>PzeilQhQ!F4lu0C@m#09_V>o`oR@e!56=Ff6<-(52>t&H<hC=^UB#Xr%b59p|GFhTD{yZ@qUk*gC|p>(UX8gdsgoJ2e}UzH#Rq^w%WKA*1g{z<zL-0D$|_W@}L7LWvFmVO7+mH%?~+36Y?y;C9LQ(jokuHS$c9acIaIw2r>azq8^PCh1FK*P?T+e`b*^mN+dH%exFCDpH&^1Z~6tewamc6a8sCo~_f-VuWm((acSj*``F6(PlR{q}jCa^UVc%Ttaswf9X9IK5<P8Jfi4G4CLFGh=IQE`!vP_K8VB;_a8q9`h_6fvdKij?IY~K?$d2jX2SJa%TCzB)cptepYoloiu(MPfL|!G;upyFt*yT1XONz&kMV-1>e9+aRa?iHdY?SoD8iJ&cKT{ytEcwq!9=d0R;!7suHzd?Yps8TG{qYzkX)#D;5lZoaJlrbt9yu2<RY|RetCrlMQ`!7StZt;|2{z^3Wie*$dN_bvS`OaTuzl=6sGfHnk!i|mE{GVswIh%oH6vSA7Q;gC+m6MWUv4Jy?0b4uH4=Y?QJChC{xPQu(;3A8lAMH%8?ECY_6w0<XT&~%FoF@Twh%5O|9Gc$^Q9Q)q5$5ewYe{Ca6Ozdp1d-Mr#u>5FjFxhl3JvC>lgyYS9NnQSy;!6cS@PjzuU+6oF(!q(lM{QII4_h65PM@=_II7}mNkN$=et9uehnj9DLRNqI~@7xB;1&MXuu4c05xPTE-;_2G#^Qth<+pP%0K@}G<Tnp>g?L$L`p&?0xQ_mY73Ajdy#S$=}xV<Kju>QH!_Ab~$fK2IYSY9{7GG&4qUOhiWi>RWou3%chlp{=IxnJ5uueaX9_R48hoa91gA_VzXo-A<JC*`Dz+O&aaxo*B=MJ4;)wT$2;zPIb_+Iw;!jW2cve!|&#KT?keC*#|ayj!SNt_|sanfVx^1ph=Y=$&&1lJS2-q(}OY<u4#o3kvo4>(4n7&Z{|gtO$ap@cju<b?8*_DoAxM;uQ3il$KTlD&<p7pEXOt1<mz>7Cnkh2ped1p7*vs$v0%S*4ygLY_sDawmv4(Q^Q7i1{wL32O@MX8XyHElg6{|_%~Xxh5(o)fxPBOWM6(z}GZnKLD@}8PbCr-&3=zKg(Lbjs8Pj6EVdm4EWl7?)B8H6EbV?wyo$=miXklswZFen9)h7;IeyrvQ^cc~%j{RBkJpd+j_ycwyB~kYUHW&FylF2oS_UJJ|4*K6Zv>AZ`NPVE#bd3Bm(2{*0fG>!q$kTX;>d|d`k&)zI)0UGv4Gk+h9Q=*tlk+e$-K+t-su6TK)G&CBPi;HCWZH`nilAd?Bcvi$1D_!Odq7*55cgAVh+3Qb8Ax?ME1LJC<gLe_=U;8$)7AQ^yI!oHlr&Q7_zl(W!~~(JCIXP&PW?0upe|cPXC)<B6M-jD*a<E|cuw(ZEr>=>rryF3CA9Xm=#+47bgP@5KpFH7#_GBM=M^JcPQh|z<kPbOC5#!5@_g}7!#zl6%`Zq^KV(Vc9;4N$^THn(-dth02JcMOcZP(_Tq~&&BXeS2xUh`C75)&Jx)mEBlt(vplOCf_p2et|gyvqF9XVSJ!324fD&|z6G7H>OGY&1p%VK*VQ6WnM)#UcvarxRTQ-TJ=YV^wVb)p^wqMUIu5E9!_3tGfvV5@jssZyUhLS?hGax1eY`cT($NsmlQte*n(dhxv2WLgJxJ19r3V|>mD0qXrh2Xz#CH&b&7an~c#xvSBr{Sm^5k=$p>SMgDdINIFbMVm3k0?|xplDn>iKO*`otvdp*81cFoIhJD9nOISVG|lxj+6?kL7c4k&ue{pP9I;>~hM?Kiu1P&$SXGg^l7TbRqn|xh%aN>5T7$(oDseRTMwK~uM~A7)1~Z$)=w+M^crWp0W}r~SYvGO0iuB?6z*$B<4ZHuO(Ww<x=wR6vk5b9mEp850;)^gb0{beMhzL`&l0Cs*Unj#ah=Nnp8q+MQN{@D4LDNbwV2Q0KGW4>cpldvt3sF$(5c3c8>vVAbPR>1~D6`kdG!^*ILbi}*ksZz2(rCs`L|BuufKwxzKBj+(bZJQ>P$8)VJ4Iqhi4)x;TY(;%)EM51Ca_xGB9g}7@C?nPP0uT$d8k2BZ8~!8b`}p-Mw{Fuy~dqs?aQVa<6!0%3G#LJ5`LrMVG8I)Aw`9wn9QYg;!Etq#O9}Auuw{sD;C(v#s4X`obe#UH~Lf@X2qU*kKcr#J>ixB$^n_>IPO*|2ePdaYWa}^x8N91X9In@I^W39SX1bBES&DEuMfh1#_e>B-4KRwvwd7rzQ`M!AeA{lRKNk*bxty<WA2|ULddw#izbX<12*cMqQp0<KIT;EE)fJKv9l$VwP#`)H2O22wbmlq0oT>{!R#`A9gzEr&*6EaQJ!6Y#@;bg?c9yAKO;XRgl61^@3oAsx?zn|a@jvU*(kLO80_vt<9+BD9ax%EzWdzP@R36(#O;G(Nn@l=NlI6y|BlJ$n8gsrE>kYxQ-}CBu{A8*ZQSin3U$%ms9$Guma4bl6>JhiO8ewwhOqU2@qq|a>{Hw9Md6Qr=Lz3KIZr~n#T7AEUAoCKrodmsy?ZRK*`Im;gChGJSRc;Bc4aU7&aIQSq!_NM0(C<gg?`9io&goAN1?Cl;Zlxibu7EX>daC2f-S_6>+=i9g?h8uxHZp*E-FICi;;)#AY;qkz<c})jifAv7Er11<|0502%}`Mz$=|0O<W+%+%Jk8QQODC_InsOJYm=Uq`H{q``o}K8*(zaazYc{F(Wx@B>5Q_1yK)WqLhi?ymhcYGW@!flAGq@)d;5TLsST=@5+)BO!xyXKMm|lFwE6icP`wOIw|t<Zp2=~lujJ9+`dz*R|pSfx&BsGL1_&Ix{D6fac}>05r%59a#J~QXs6#InOuiryc(>ic!<(;eX(yYymlt|VB|wNhM@Ra6HJ(j=j)8AfkNRH*(hzL?Qwu)^G?n5rx1>fib-XN(#5H^wrC$^bTM&unpg?Py*%E&q#;5td#qioEI8xNCIg2ZEx0^X60w=*2q|=<BC%%b;KQyp6i6^dtjHRFY-t_?i+`n(!F3Esb~5^I<p+Q5&+%~`a>KX67zjx!+cnq^AlirU9-rcQw5&Fo7Jwf~HW-~GDbH7*+Yd96)EPn?<y-hKv_2*tItGl;B2~81hRoLfE<IqZ14ukX4m92CDy(-*XIBJCTI!sPVq`2Q>%TZ?)%ob?WXbAWko3J|kR~Y_65~z7z_Epk_z4CZeH1fm=HAiP*9+4689KYsyWQ-@xuo1z^k~C7N`VQkl+F?^h*<h3vm$JQ$*TGQ7;Wlcnx6(&c<;`&LFY9v$n%*^-R?A#o)d9DQ;^H@56g*Ti3h((XfpN|<!ZFBP9_q$L>8evz2*nx4W{^n)tQN!*HcZ^P|;&Ab#sl_;UL16sw_E$Rt>2gPBV1RJ0T;C@8M~&$+P)l>lJDQ?pyror033y&QCcbYi)Ex+}(prjwhEjFC--EObtxF{M|sN?}0CO)cjY==Ghl7DVnjtmTh7h3j$>-#<CLBR+^{fmCQMr4;HZ?#VM4Z#R30Gb#vR?YfcBp4e5^Us{SiZ3jpl&<b!K~Bn?QulXmT)%`_?)>|Ch-jY6U)20iytZcS{9R~)~O9Cc2O4*H9x2rH^R4^SIoB(CEU0fI0bF(#1Li~5Ism4=1uMHB&QPJ(ZV12u-^P+=@}*KlVM8J^D-caZ-13dse}8{2i-!>L$4EZV+RZADU?=a}Eea0!k?@AUHNXNUxjvt`iY`UZ{xD<3uttuDU;Wv;UT?FD3z2f)fLX0<O7HMdCdS+W1qWAV}7{R$57hS*Hs0=41`M8K@<#-U02TW$HhRY9lMk3>f-L@ytWK(3{v5tez}Le_cmGgyHgLdwZ^a_VxIW&(44Ys|uPE<1$_i6|kOs6t1=q28Mh6V!8FAxw)2NJ<O~qnI4TvT}*VZ+T8cF3g)4A;*JR#jA?faudu=_$*YI#I_5B1(raI`k>u%!H$EW2I`p%)0NKp0)~@QMiX#%>$T?K+{PXXo^aGaa&-P|m?9Z-e^M3x!KS2;YcZdYl9j>bBBfYV<NH~0R0?6b0Px3r?w2Ib9Dm3?*6soP-An&jO12xmpgS8e50{rauLA<dZ3qdX>x}-Z$40X>&$_1xucX3SW;#Xjj*iLm2s@~iz<UXfMvQ+Lf1$Y~XzyIO#OWgQA<pZ`oGkyoYw*gH`Bh>~DeUj|F3PCxdv6{ZH4mAuq{(oD7+{3ceSyvIAZu5hUz0`q{6(1&rD+3C-CkH7bc$d@QELf_dty<%Num2`dOjJaB#*~fhx-43B<%L|7LI5@if3QwW}hm?Fwd)AyU1^aSv<~GKL~!`B1@idGPLWuoI`K%Dwah@x~FMg4c%!^8!ng-Ugh<`^iJ~?OP@MwRl$o!v=pRKwi_-J))ArmB++unqv7DdVH)HJJ%B{Jt!}IIkPm{&2~IR|t<>iI@=pHjIjzO^v_R+F&XN1?pqF)+tj0~@;>x=LQ`q$|1?*ezHpg0}VVtzU6xIEo5v-}p#H(9}!oWol7|YjBdM|<Ifm{uSM|gDr?++lM{^xFb&b4sxpS?ubmlI73SG_WSxA30MLSKWiDQ~?&msCE^!Z@ZL*!yz4I?A%)z)SFmL>ijOwC`9cXFcVP__GN{?KE0>l68v<wG8p{p5=`><>i>HtZ5+EnZ2ICYoQ!`q7A)@Xl8en6vA%oPG2W4pRM~h;P!65qT+cg6bmtN8c370p-XXGC|6b_TUcT{bD$a12CcbGntcG>#h?l(_*Sc=K$}+C-7U{~{Xk62t3cc^2VYk8j+ET($q-R?H}H6#FO{o`UL?{1YPirIF3^f{asx$tCOY2dz(R-IFvFyCW|*dJ&S$=gY)VQ>a_c3MkhL14$khz0iw7VI0>%NZ0SgVvu=xxN3wS+i#>frcuo@;7SOMcn)TTZj7vQDM)a0Fu7z};ct2^}fejm$VyXflLsHqLf{ypP5IoY9wY(7Pb3p+2=M@&p?rHXE)CvQZeQGBjeA8plfVZnog12!r$XTJ@q+WCNN(P6QR28jg8QBtZfXuDKuR0yS77`Dl7Ru2!2=AmI>aT>?KxhAb^jV1Y^ZmS!aNM90HxFU3*l9ESEBZ0E9agw0j$8FS9n{y3(kxtIlHy|dLFqQ`g4=5B8yqG#h*2+RdArV1Hj!5Dfj!UMX5(S~0<5UY8RBa33EQ%I^KIvHqY4he4W?nW8-lx)E<=nW8u8biRISMKfO>-tj7N`;+9RyBFzZjc>kdW4-kdP;&g@7oe2^AtAP1_Zz3+KZUokP>wB_op}5De5TtAGcp!da2iP_~r<R;X5S83;lH4Ol=D7Li0di)*k<T63X5P#Hy}2trw?hSE{#ND$%fq8PMOKtcrQ!a*5;VV7#7oZQJ;O~kERO&=Vb1584Q2Oc<B=`554`azxM0Br?1x6*%e)9*w*VUC%YG)#MtniP={5Dy|CLNXPUAW3Cjf2v4=rh<4nnv=6M75v3g6WOaKB86hfr8E@?5R2x6!K%6hr3C(@iz%*qT;1;L)v1P=Xbjce1||aKG>Z^CCOFMNqi0eC8SFM|rEV{3pC@GO@tqkqzxpD3YW7lIt?C@HPNwiTkvSV-e%M}reCA9O6|-Hjr*iDZ%R`4{Yo$U|ry`68`%?+xZgP!qbv;{6x~p{>gr?m_lyfd24<=H#88w|mXR^?jv@RutFr53=Ema)6BX>5cb~9ygSWv2>nTxHTt2<epttKbNdsL-NvG2r2RX_cG)MvY^dtrK4#;c71X8Io8jjpUv)%D{iYbyM6C*j|#9I#g9*6OliYghQ0^!fjf*;=<6htNnm`$?86C7-VRZeFW0H~pCvP+m%c6)yBK%B;BVukJF=$!I3aSZtSj0OR>@1+n*-NV^Wq5_j3s-h|JJ%bwjRxeXG03~11yyYZ=Qqn|0J)Lq94Jz6T4ElLiTuFB1}NGwWLX{vI=P3(%J-iMr&jQeg;HsZySV~Z6oGBH+%h?!RVH8m<oGd-)wX-+!Yom@sn2Lus1mH;K!ajCUbNgyANI*y|fL}(!Q(GsK#Tc=uc(pplxdeWK=%aLf@1O$h<1`7v`3mew@`@&FN4@T03iZd^q1<Gdn=1*sy3YRq|HY_kC%w+q^brtnlQe0y0&#L2LrC4xKhpy=<JNXz>h8E2TV!@m#TWWP;K_%!)Wlsi7#D{Li__33!`c~1QYBT(2Zr@DC@V1eACDZ;?UhmJ&UT)^h6f2RE^Y}~L+TiPUpS6AW{ogZNk+JK_PkqI2PQ3Czj+4{3Dei2SJ0^8h7~!AgTjIjYkL}Amo8<O=kpu(Tv({(a&alhbu0&k!m8sV=?y}~esgX>bKvXfEDMRQ2u~v^l$5f`6)5U=pV%G?n%<bi+r!QFG(CoXKr8X+BF3slEu%>3U5$3-ZbEXTIf-n*nOX|yfUT&uE-K|XV*(Tf7PIq_IZnjXlUzsvzshJGpQAT{W_{b}5v-L$^-sjBJ?95wN*#S|o&Bwz-d;6U!Q{BFD6L(c|@+w?7knVa~S0XMd^!4qfBY&dWwm>7(YycT6cVvYFOt@dBU0hhNUGEoVT&Wn-l~tsj%2@|Op2QXMxWa{>|3?T2CK=T(UAc;Z`k9FTn2238jk^>V7ZooxJZMsd&s2*lRY9Ix$t-v%tItN`9X%ppV!Jcd<!ua%Znnu*5tA)k?&HP0(7ol|dC944H5mg}!AzJifYRPum8vqW%1_kBjpkBi!#N2Vb%v1%90c?NHo?I4!-c~w;9etJt*7~jII>I{rUFrE*2$SP=^Tay0?5<lOpZN-lI1R*J?BF<)I-A33KtiR<e0rSIua8g&WEM*98A23F>;V(RPU!C0MKq?K2YZaIij+M#1+vOfCXSA0Z1fJS_=k*CZ{SkTXPyP6A?}&!f6<)07c+LD1xd;P|=!`j~2lof?<IMBo+q{2bw6Mlse}_;`ww%59UcdOcO;3N(ChtjJ86Ci@_ws>o#exs#P^egmNM-A|jGfH-zY3q=}LeQ6ddO>01F)3KZa@bCL`r79)CPgSeI1ZZ!vJZjkmhOngjuZ;hih4%AJTk+`Td_GuusKdT2ykK;Toq{G3J?txY%MMou=^{60O94NA6W+<GNf#8nP8cL&NGzt1kQ6?lYYQzBaq+N|<W20f#9fEQo%C?E;k_u3&XjFw$aiM@kgNLI*(kFV(u~4vGP5fL4rOPEjFF(?gk@GMsI;$xGA<6}iNf~S$2sDmLo&toZacQ_alT(^BawaA;7}B$IH8)#D9MA*=Npv)e#c^<CLN+ucE~0A%QCiAeqNHPRs+QCu$mFIjTZL9vgo&MrD=D(h=LPLz>W%sQe*UVjc2}1#&HTl8f3|=Au5>X2l$NOUmAc;B06OD902~|=N(2&tL?Wm`I_Cp)VoOqrjpW1tDH>GKGy@Gah9E#NFaiP*FdzUC{?}dAUT4^v6C97O`gl}}-YIN0F-WZz9#=Mkf#XM!E06DTM1+qvC4Yey%Z8rPQSrmgn5=-Fa_FN5Rq(v4(^`J6HPx-Pme^vgA!%JC=2vPTbA1WA5b&+H*0nYm<-908w-dk=<n>00-UHBTjaez+cEn*6CGsd~Ud}PZY-jkD!(zOM3iyGrcCbT`WQa)D(+dVM=sM`(1s(upa)wF}^MejNj-h)Fnl2wZ1=HyPpdjhlQ>46(lc)`rxFzA=Bv@h|4UvE)!VXUNuY?mo0!{HzKka}k#PzK&KWjst8cKD&fkz}=dWU!uhp-lLPd5{Cr2*A37#@};q#EWz`!Hao-y1DG$60Nc1iQu3`<6CKMobhn^5zK8xq^#|y@;6ImUt?HzLwSu58f#;+7nyF`s`^l?yBJk$48jjhTkHW18?{z6>_c_C4N@AZ5<Zk5hEy4d10&8VO1*VPNidZ*^}Dh_E$?8O@!^NGIoPB7n>VTj@fh?1{H)ia6wpFA=ARYbl$W==3*sjj3I~;xuy9Amq`v;TU_8iDq-$Tg&a#j9ZE>p#QSkd@V_QRL~IkV#V&CN>9(C4GrLvIjp#s<N>$;HZ(a7&qezy0Ls=0fvf4vhKLPbxjV8a9+ebnPqQz#iL4B_*Nm115YKn%B!nH?UC)=Wxz&PP0`c>S8cOTB{)*J*W%v=U>$fke7ZiKqaoiOY)!C&0D-peU=<CB(KB(r->KE>g*d{9}K<^ZVpOVDt?Fao{xG;l)X-J;0uaq0*D*mXYz(_x+snV}H5YL_fWpM+vd(2lPmLVg}MyK!$zxdKPo3lsMq?chq^fC&XH+P(*dJz2OzY~QI+@`KFNbF!tnY>Be(7AnAvps?c#!7~2cbd$VJ_GG~5>9}Gr{2G7MCX<4miuL0-EfP=#-OT4eYJSMT6moggw!VWJQd+1L2CJ5p*p%5d4Sdw$@7LOeKD;=g(#tPpkMY_88gy-Ji5ZaCGMmQQj^s|>qUAYwm(ZW<N~RR<orijm4@TD~y$k{?m{VA9q@GV&#)`EufnqoD!AjNX?_IAvRc!3N78~SXoPGfHzmd&1;p3MTSRAO*!i1`5u>PC5aJ8OM2l?OSTuZYyD8ry#=uG;<RJM{^Tm4K-KmeiVqJ^mPD69#wF%nW@DFuBiVNS<ZI(c(UTjYR|>#I`HzO{p<A#*C6!)eHc%Dgja>y$@4$wUF<mL!hlim7Y7N6{jq5d}Vku8WH$0V=StHId~N^{+Juil&3NCK>vz2ZHr#2tb(ijW(y?|Dz$N)4TA}fqqtNhvVj>CCMoA-F>aeW6Sk}ooSDSN#su~|Ne;0@jeOAB&+v?bK89wr@{`vsu4Xvp8qClQWV{9*s|kocer6_t7A>sOOn7|2Wa(xuv_x7>zBeR_pV$-ir`5a=;XfxTySjFZm5-1;pcht0rY{?h2AlDwt0>Qw*dM5)PyK_np4eZOM_05ZjrSg$R}SvC6XTPJVXpO!~5P5>b1hWSJQH38FsWsmTnFG1)mhaf*!+{p|T$GrM6k((Z3CGAKK?hvFh;^6|z_z+6?#@H2$C6kZUeN`8LKWpMENZaIxSD$~xkBi@f}h7U#HVPQ|8d`W98|vs8Gi3=G5B{JZ7!WlF?n=Vo1mum?jgc}||PFx0qFb`jSJ<X8p%NEpSckuU^isdY>1?hO<{gOD3&j8B28piETd%wz`PKhap&;Am>arN0Hl%=A26=ew9;0$(av3zDM?;K_)g{j~;gqq;kXK#z`@b;}Wa<>4;$4JByQ$%vA2V*3@~9(|AV?EIElIM`7tl87%}iRUJq91K)%zvV$REmB}Q*Mb)@si1OG@j|&Fh$*9yOlmZ2Zz5tc7kFV=uj7U6Sb5b~O;rB{^A$@6iIHQKt^II_gSrq%LI_DIUftZ@27Qy@)qsGOa*k{0wzq7zts}KkliQX%2dr?)ecW*!M^94mICVZrG2%uDUH5-T@SsHzUu}Ph11Y-!bjWXdh_%K0ki?$UI;GXMm$8+KHs!vk0f@VYT0<;qaGB|0@un!GJ(8<&kOV<6QG9uzE299c>|no3vkComsjst>jt`%EqBxL=$|*{l3tXe%X58Sv(5=$8KbWEdu}fPlzB~Yr;ZU+jaEzrhZp^zmf^;gaaaOC$?o)#@OHXP~bTV;}1{06?7slf_KZh2Gj^L{tsCJ62tzo06dtJ(ptS>ivAqw2=+&|FbJRs1vqV3awBhM1$&RfKmFnanXJ_kpsjbpns@j(cy(LVFD0E@Kgjw{aYW<a*N2Ym|J5{SIQ$mW8230%tfL=oSBIz;7S5s`FbOM=%G!X<VIZVRCg>NbIY2Mz+-{x}&{7!olN6Ho`oj<xCv*f=kwnQdDWpn%DEAyY=uco!TT16KE>aZsj!%&l&`s4HA;%%KMWyqOTMyK4)Ayo#pqn}!ros1SV^L0IGp@Fi|}^vZrgqh+R_n(6T#83|S>#5+}MCnhZ3BC(3FR=VcH(rX%e5(nOUDD)`+M8?Dnb6fnMqHnGbz_+Kla78SNv<kYa(!eSfwj4NWQ=NWHV)I8~WjwE#&<bM1^@+vpeWl4nv4SIO;(-oFp5;glPaBaOfkf)^lAkVBI1GgpW-65M4w0;|f92>*)?jSUq*xAZ=PU2RAohE#MahH18y41;KxA|Q{<rUlzU=)|qNGB5*=X@0oeN(-<Z0hv@;kh9C4GWT#E@ZZWW#3eu<kTSy=!IUh0wal0bAG<2AX`Q@eds$-8+<Gq+z*qSAH%fBkY$hB2+EG+k%pbw^2^^usDqG43xbHSy<LAfbVCxAAHF+Vkr;CK|BO^2jWe%J#m%7xwdjxnm{1KwOFaVFxbEkFJvew`mKE+U@#d3s!;yY^7DB~JSgl|wk#Fq8)h=CSh#um%t66K(^j3Fcp|>PhB1f;t?kV3t;|;?7j(Ip$ZL3V0f*n>V5?!48249>D3{}0=uhQFJtHw#SFISkOVcR$sy&mzs#zGR6EKU}&Na5Rgh1&p4SU=8)9<}ZkFwdz7M(v0Z=Jc5rDV`4v<;l}Xfhd(WGzJF@E#w8_N8umb&K!ReJ&Hkf`W-QjPA<-#i(*k9$ao_2+ErNCVmKG+13w&(%Jc;`fhL9&_9)PyEz2sCfx-~o>#xOG7RcGo^iU6FWe0Ff#FmEGTdrjY6foUd92-cMb-1QAE=eGc(YLMgdVB>o*9MMjsvnXk5B{$Md<)_kZYd=e}H`6GPx@x?fnVAy&{u(H--8fSPwRIxD+kM9rhDbp!JWY2qugO9F6Zv)ulcHkNBr@Lnrr#Rj7a54y3n<qa}DU0H6x}OW4mp?Ug{Rx=(;Dl-Pj4M&RpT*dIxjFf4E<VBUk;+$vAN5Q`RYT|E+99*Ock*_N{A4c0f4VvBD9m)hl}vXtSLhKfHRs>2L)?pU@{@uaPhXM1WGC9k{<2*YHR`WG0xi9zHE5H>hy)oc>&dA9zk9gkT+kEQjeX*<OqAr;*2N94Y2=T85}<}X5{J1p5Vq)mFXH#_(UsD2Vcyq;;CFfca1V1X|}!_B<#Gh_rVm_o)%SsR^$pwQ@s0!@1S`qWQ{uQ29N4-yI0Qw8$*842OjwJ2Lat$QE3;OjP4>|*gws6nVgVGbw3yk>|Fmpq42DNkDCTPwJE0P>ca6j%obe`E}^yKZJ`2=}^I%_)iVeT``_k4>eZdA~|r$V|-i4O4w#uR_LE7T<vxBmfTUZfyXlvqDQ#D~SW^i{2GS$)k*(PicY?R!9P379f=3ptq;8h|+}2u5%?QA<nih);qc$%986KdkQZ2ZZ`9mV!x#a%k~e5XQE&|_7#M*nIq^-+0pg}0}osLJ}pNc&80mbkS{dkxVY6!$XMbDDsp*!NWI50v6u{?-NS2+O3ssgg$D4)tMA|lUKEx_jjgkYw$uS%wXTQG%S1@UMFvp-pi5&?P$ErH7Husn8V0H&p&p6PRQV9$F^tUQKL7O#XO|d#7^B*blt%cBwjq!)27V(EGBt0vOl?NL+Bh-fWM1S>X(n=#w^Uxn#?jN#pR3*N;<W}FXB)2x+VT`bt*>A1iU)vO`m^{{Dxp-{sIn66tgmAA%bg1d)MMNLBmqItxlh!lJF=pNWg_$oFeDZhdjMBhVX2eit}yDQuphc3<>**WH=3hWkA4)^?a+nnC@rl&!BC#RtY7ZV2P>SZ(r9=bHabUwx5hJ?8HYH!B5KXDDqGKJJGV$f8hLeCD+m-pfqF5ClOh79j9myvFG;CD9_6R9Q~1AIp&x`L)tdTRCg|6&<iA#kXIK2a2AQ#vtJs47%<=$UMm;Pk*!xb`?OsT1V2J<8Eu?7otDD0pUR9c8#>2Ao1*-5n<K75j1$X~gUtcwbr*+Z3n=*>ipmec-v*zon<OFr$yRh(r%#Oi2ELJ4MBHD*QB3A&<68Svv^QvLLPnKUQDe4H_m|tM|3tMHMVXC-v1Y6W?HN|+UexjWhBGV35hK4{`@q47-sv9f(_jt03OYDfOq@Tda`bAU=Ezo+u5k1k`Nd=%@K>{Qsz?9eT+A+G7_A&!hJf~F%Hl9eUZ<iVAZ<JB?_Z4-wnEn*{%?6R8UX)~eDTF^H;^KR1QAM|fJ4H+qoTLg(d8Hlgyg;8pInlkehD%0Dr-<7>KBPc}?WZxy@hr4OX%*q_+MNf{dHOJio7(azN=>f-w4cg3wd$2F<Vmd{0wKX?PFx%`E}IJEB0v|48-|o|ka<GeAwE4Ex8YoutU8Y4jO~;X;zyjp!VxL3Rh^A`8HDaU+)wOH2N**zOj;nI!!ep4S!v$NP2Ci;7<u{>rftq5lA(f=27Jl7`BI7CDw5&DjIOkWB+hv$Ai{$Uu7MAOA3-o|>2U@UQR*TT*2|=s<jQj~UMRT~z>}r<!3qz-^>m8b(R=8(a8pB2g+O0c6PvlIY@?l_&|S5Z=ia!$P|Y@#0FU0M85pElFjEu@DonyKBlz3UXagofD^}WVVEMp6EU@>!RVQFF6HTLm^OANdb;5uIA?^zubH*I=T++B^m7TX8DpyxlC}kZ6-_6qtsh~SabOg^I@|>zi*4G!7r3*n5&ni-t3*D_}rdtaUTh;&&pktAPR8ihk4U?ZYHY<~p9je2Q?QkBF6;!$|42VL%4zoqUFdtDiW)lOtD2nPSSrx^h*6tR1X=GDcb_q^%RMce=q7gRicjp-J?ga{@5z)8#;{NsOpijFpSW21pb~UMkCY^uo%V=NICCcE$pa?O8Ze~$a81_%_mM;#H$3XYF&JCT~oA{N}EXcMoHG$Yg2|d>9fwZmdJeA(mnUCMlrV6vT2f_BucEA==>jpdLqxo%Ae3*s^1WxZ~(oNyE|HE<H^F7<nTlNA^|C!yqP1Ad03)N+7(mD;3ZH$0~qWXmU{Wq`Xl*Mb0dPssi+|oC6sHvB%gYlZfnd&IDiA$TzYs}6zFW4{(GbNhJa8f~vh#)*Jlq7!y#bfOdV1cBcZkbUwkQ>SpPG&?}ca;Axc3Qz$i=xu@1TtN)$miEAG5|gpo((QJyRKukVnZc;nl~4q9JTVu$)XM%UA?&hUd+RVBr#$6GeB@4-K0G1FMyV?jHYROmsrVW(H6HvfyT1I5%9fG<9?|ze|LFu4Z<~tZEzhk?&N8;P#5-)cY*hq!Da3yCibuz12Qur`WK~8QmkOq*zG%91YrLu)!(fZfg8-dm#pGkjyGPwrm^hbb8k8ZXZ<X!$k3N)p;urhh@-2=+g}-CFr#;6?G{cv_}nIEZB53B>K(~10;WwDGBg<lS>~_ep3eOkzRpo$Yq3Z1cUK;}B&z8owv60{nBE~I#lVPv#kcE@bpcO(@2LXcWjj=*P@ljD+V*DXLO%-LjGOefu43c*b_@tV>?QKbVDvGu3Zr7DHLg7&7shZLe{1%+xY<*ml$Ff~I6Dh3Ldubg9jl)wWs{&{rTCilS6}pUI!U5+N=8ENsP<&(aNCj-k2LLg%HFf|L#+W?fQ$iwR82$(Ttypzgkw<v_aF;EkZ-Y<j1+kAMfxd{O>qvi#+UIPRVq160sW~JVBN8_bQz>BP&=zxLF?;$i*au2w_0h8OxcQcF1X~FST01w^=O;;!sfNv5A9yRHy<#R0qO(W&?j4=t#H~YmgFlJax0s5{gP1-9g&hf*7)VI25_vQ##%ww4wbATwiPRfyZ5Vt&q)FR5H>4W>8K${+^hbhwAwQXY*nTqRjD#%lueH0JGGJ!63nK#gct7P+#jkyYFGlM8$9sE8QuY6uemNbvY{r1-PpTGM!qg^gT_KucE1*sILhjpRl)8(u_S{fRN6EA=8cJCz5Mk9kwh>27ql&tKW1I>c2t*=PL8C|9{ExWNZ%Ajl-29)RF##b*d2P)GVmJDj}kT=sPFM<yY!ydM6=6n9{_Mv%%0A~q_+YTWC$!vNbFRQxjZB56e!J5VH|Qd(FJ<bi;0Xt`6!unhQh5jdw)fC5OFSLNl@my?VjFgVH1l%=kxIYJnT5nQ;6r<BFTLPydq<g1F_fFUzANL%)l?8u!gluR_eFrpDqLb!nJKS+5oF<^(Qe7`tE3(6xN}6Sot_i=J<RbBX-Z}Wl&X{Vns21tqD2(qw`d9jL4zCk&HD3>`46D=LL<_-*Z${*L0H|0YgnH(_?1*iiiBL@e`ADlTeLX@`g@dL~&3D!`$Cqo*A_a7K}uD{bP4dI6?mUhyey{Qh^CF%S99K`q}B}Zu0sUYq_aBkjv28rW5Ra<e^}Pj6N`7{{LaoKxB9oKN|?{qb4PaSdt%w7!Gf4?x(<YcY1gw(8bnQ88^cSZHJx!0EAEMbP0Z4{^UJWBpOTM!Ml76P+&<FAPy#I_)^?{dy2;I_(C97ks#%u&$INYRlWgv)s^AG(~AD_G8IU;7#5C_^@o1!m?n7i1r1$r5WO@PmwYGtwT-3#|KX?muRTd<DgWY+9rr&p4D!pI+VrC(rUfg%O;);Kpy|H0K|sA~SC%P`;wy+HI6EpspPlqr{VE4fYmnZ_8jBU;&9{%yzGb=4S)YNga}oVh`*?V!)(e*3Z4iSY_?$M?<(-5u3zW1?qXSg?y{Ahr*tkoPl@2d3v&i?^bq}|U0f-~5biuP^rsZrhsW)&5Fy7Ew+K&3&n8z~FC4tZqR|=Ks2;UyPaJLZAlPR)0EYu2z3ro6X@U@T{Tb?T+)5VfZstAIpwbK)JrSaQ2G@U)#J55U3^O_E&U=yog?G}T6iv)Q=)&Bq1=^i}aaCGnb_^I<%*z}a7X_4%xJACPc%A(uJ8QV+x8qZ8$7bsQe$yi18F(`nJr*<)lmJTnIuPTl&HSa7Hr{f`BUPqJgmMKu+Rf0Z$BTX4K)@@eIuU=V=3cKctERy66X>+k|(e;YVDh9#)3*)Fy&=f|QT_ut3V5U>z2|b8<qb!_^)8kzS*%V6A**b1Qa;pF0g0#Ey6@c=__wCt8zIMBIF-q800c_jF*92xaD58>Z{%B9CH$oUk9TywYbr-{PSWh2uBzQr38cVYW>w_9T=Un8vu+TcerZBKtk+(F{bl;#6LfbQhqgfPyrW<2d%CSl4txEG={DwHCHv$Z4cA)tAsh=QjZNyzXA$tQWq?X`l3Ni-TQ5s*nyKMzFp$Sh;TGmOmzDEf7xpGwt4kznV9r{(5_Rxy&Ju+p;lk&e-U#!{n#G6F%uBSVj=9bbjLUd-AVB<bX=zmZEC4OZx4qrTi=m1bPbo^Q=JG3HK?T?s*C=cywUS|*Qg*(W=D;GnAx5MyCgzS?R1b2KB`YY}K<J4{6FMxqz=1b4-iwpvMgdC8b)v3raB5Bo;^qYRU!cIZ8FN)aAAQ0o&|AZxSgF2hY_3~&PbXcD_M;wUxWn@S2Ed&KOj*6XUZD<=Hhu=G@i*k5@v8yzX5z%r`L$NVh=vW$EjqGFzo(7ShT(fF9wi%V}3s#^Cr=@YoOZv;kDP~L6h}MeHWo>$y^E$7YCJC=iBRihDc*ZVfqhH-hNpf7u4~FFGHA>DA4I%3yr-1Z59syhlHw|iJEk5+qm7>7P%RFAuqF+&izBThH(^VCIq3O9^9Msj(nV2ZPlc(*)h5DCH_*2jXVNtG}BWaWw+0Jo0y1{|Yj)&wSKyhOuT%Lk9!p=ZpBxWXShCdHrdec(xS8qg0L=tKlV#ZjCx{H^-Sq^LP`n6uEMxkm?K>x)!=EGpELP)ue*}UYEPF@2PdP95ibxnk%AHR_1W=DV|5+*Vt<s5ZJb|d5!Dsqb&tWn_C&2*kd(_gun!WqO=Ne4x8I+7EWmcg3Z;&J<0-Uc|Cn<+@I!m#^kBTe1$yvr%1hyI0_BWDt~X(*)d5Z+E8_<!jTx?|svQ{+m<8KN%*h(WZ?KKxeuuNGUFt%H6|ILJ~l9!FCbH>A8vYw4KUwD3k`oY*EaA~Fv&Ap0k0cZd;4fw7eduhlDsb`97tgPzH1w+;mZc91FwA1Hpla{2;C#PAa$_9T^UY@=`f1@FPFqji9ezaLTq>jnyOK_m4&JKkyyu|^vsPvn{e$|Eye_>kq1(*FdOK2V1VQri5RW&+3=7n2g{=su%VnY~xFMAiP^fs<aBV_?_^k5eM+rZ;p-S9FP;dL5PSQ<_ii3)d@Zrz28em_tF7kxSiJ69&Hf2*?1WCM`$-(U`_$cqz6Zv&>!mm$V}Zx#MD*tITr_G86iYxdpGJ<d=E74_;hdLNipC<CH<P!((6*8bUAC*#yn+?z<9yDZQfDV_}Yq8#&G}xVc56FyU*w{eato+iUA$nioCLAwZBm#SH2;+b|>*)Q|BGiKW~@SeceyC9@M=Y5Up)RU(21GKVZ{mkW;JwaplW?KX;oqrE#kjS(BWc_SL?<{jR(7_7jsRLNP<3r69ny%GrvU<D-|vp|$z#&8lupe~TTco*jU1AfKSy+ng5t<u+KDHLenNXGC;;Q&yzDc)UHwQ+C;QggN!<UR%<c5XKD;l`=rwE|gDL?w+Ex>#Yg0v&2x;~PCM2SbpaioBx$MlhIXR8eELVXNLZ<;Asbn5QO+I>Gub+d4A9<A`+<2o5!Xm@zR%m&C=<afHE%`}?x0_egJXHZ7?9T9%5$;LIR{`>Rbo;)sJig;kf0vpgPhj=N~aIR4`RX})0=0x>C>RKXfhEc_z6t-jO39!gnz87Dcq5-cDu2Sfb~Oo~|{qQKfLa{JYC(h^mlFA6QM8uwxCohz%wYN!i=rq)BM9nZai+FqUI4*T>%X;R&FAb~i|<8t%FjyP0qZPOw?2!fwor$GW-?rAcNE6mxl+Wpy(BktJ$DGWq_0Im*P(LcnlDRTjCU-N%zWY5-E0HYZCw^c2;LbJ9iu?TeGMyEx>#F98AnU>0wShj0npy;Bk{9Qv!{HygJ6*%cxbs(s@h^o4#$u|(OX9rYXjnXZxSx&*ee0GZVm5@n29V)jz4fxYxPk%QJim@}J!}vjjs_JvT5f{IrmPR!bWq})=NeGJEseSU4`9aD8deChv8jm?e_T~_FwsU7GKUYKyTOlcN?|HE}gH9_w7@ZqTx7?tebr?mT%q|^GsQ&ncZ-xWD5z3}mok$F+Tn1mQL@Fx^cr|{i8DvOa75Lwyu=ljUfSsFqaB)Nee5vutc-TL5yLlB`X^Z1i(;YlETFITtmW^tqfZKR@c~8}QJ#sL&>3P}CVK)50rTQ)ZE((;yDb9|^bvzXj!3?RMImSt1$?7S>B$b8nGg?A!{Iz-Or=zMOr{-k61e?rfzNQ)>wggsM8O^Jq@6PFV$d3$%ZKUmG5j6<MirqxCwG@zi`W|6jS^8;)n7ELmvk0`(2|gjciJ9|mj@DZ^J%+egnyHwl%ed*MizlhhmR^VlFI`x|77&tOL?t~Pw1XunvTRfQr<dt20{GM?$IF2^TLTK>=pN1CiVtk!scIN={$tf_1=emXeN%_3BH8T`!L&{lS$k~vO<v|HMyA!iO~;hy&<{b6S8e77xxuiKkSEZ(J)X_T209$M-oIp@Pd5*KlmyUU;Cc`c*YZdo4tVL6=vEV&N1@TS(g7n+{M9|jIkYsj5Ih2bx-R{B-vqBDZo@&D+HZobh)FxS;j`@~brW<vRyv8Ok#Sy_#u8az9q7Nzsn}JsXi5YW!6Gb*R$VE2$2x4E5(JG#*V{y^XLOE)lEFhT4E=!X0RD8C9!Ro%RyGi6uJ(9cY_xMH(4G(uoZNTYo(X3gXTY=zo9ASH(}%UkxQ~IFJlvAFN)&@P2!h#QgngYemAy3P*&qO+Cd9(wNTT9dcd4s%^i8ghhvU1-t{rJWyVSNG!OAPbaB4taC+RC8e~a&f#MLELX2!}y&~?h@1w$2R-CB)C8VtyY-{_NuWj%(!L^~h-jvy&4{;gn5c@{M&Spo4dOtAOs6poQ*n5GM9#vxq5E8aWBN{5L1+3KZavv4X4F<}AKKaqXpt4UHw!BBE>;BWBkZ}p($ok)8!p8WfSIBqyc`*4g}86)KuL2L(sSM##FsKN<I`oPm`JAP8Xv=4S&cfQao%&5GxQAK(x>yjc9lT^Q=y?MOc+5)O?l^{`&?=D%3V|OXr_$aj8p3b1ll_u^^*ZU_~ZYqBkxXo1q%m`#!=vL)H#D7{pV!%l8Bug~ELFSbHzfZw;gZy=B)(@QuMD@h-V|;oyR^1YB2rHci+b1T}o`HO$eh(K1E0aBVF>EY~8FC|7bPdLSzFGl==<7G}Rz7Q|@44$E#}o+XcK6uVtJEa5_`LHjWk}<YP$Co@=5!zR9yfR=tROQS8ZDA3eZ`^NY$){D3MqXSdeM%%ov<H#=RF7vBwZEu6rGUw)SE~A_(PQm02Lx`IA^lap&IYJwgt70XrzfKs_!Iew7{~D_<E+0IsrHIwN2uxYcVO>#QlLv8&!T|fO5{$zDAP98B<Ov3nf{>V_u}0H(f;<VUb+8M#HBP6Qf%ml+HWKxlS7(cv75_zWeXhQ=)t*bv#I*AL3SUS#k-HMT<<NLbJh9AO5M~?g`)>sCX$@3bK$u7g|aZK}{b>98FD!cf@Pvcs<jLDe;g8%KMpKi|*DSASx-AEeEJ@+b`A!cfVRqBr19W%?*I3t|zVTu=QjLM;7vFkCv$%p@<CK%Jm?K#p^vsN_D)wvNzEYTo*4=FPhX`LRscv%`jRACs9O<*5*A$n{hmGl;=>A^Y(H^uCUL%$C$wY{#RhKBD61eK2tKFt*}qbTxVYfnS|-a?OQ%#S(wV0fh85LvF@G}MOAJo?9^WO8-&1Z|7PmU;ONY@696Z7y>xOsB?&c$KqayyKFw0Rb3e_?U;`?yLmrc}9rD%GU)J!6nm1|g6slivWaGV_BSx%k1=6o;?9VrPD?~>eLLhLv{<1IM=(e2Ti5mU*hAt*{55dWkVDz+m!kh*ZG>I<mbM(eEfQ`{u&Z?<v*RZq*2yT4<<IPu;#W8S2h_E6h{M+k!MiF3VG+scvMy6nXl$)W{ehjY;KySKB2#NRBh2!}j#jO#yE|v3Uv4w+|Dn`)Dc}6jM49H%K`cr!EL6k_4jz1t(uvFrY`nKAYEJR7+3Y_vKoFy3B*>Nv!9>2hyJ^OVDsw5>UkZDacJ<XCz0}rtYPx<%~G4qhE=B0vC&J(;%@)8mI5M*K{Vv)&llVbS~NHTB>jtT$!l({d00Ih##0f^@DKk{!J=!#w%B7X0Gzz3-TzzonM2LPV}BzqfA0DAE()Uk%FwZYbSSrUN|NZKgAGEl4{tmVc62yS)3HziHOVM>b<u(HC`n-;RR>ws4oB}IdwU?^zATSO2^1@<+(AvGn!%0lH8tN08h)<wSFDGJL?L^Y1ZQ~W<cqm7DE0qNx#!fgo=n|863s8l4{w)Ud+{A@@d(JjTnaT48x1{ngduG<Fgqg}2>#7K1Wy_9fR0nym+q*57G#}5;E-7w*LCk!MI$b}7`y$fTMdPqYQvmAJwxH`a58Q>PET%m7O1)4Z*oyu5E>oeE(9Sp{6hOxfHWQiJF4|-}*{M+Vlz)U3$3=*Zw3qR}ReUuSXnhArpZKf}P=y+o$LsNRK{Dw$W9nyaG8fr%Br$vh#Rgia)CJx0#)EAU?<zOc2+v(mde)dfp-J6Ae#~U?LNb%;A&MQ=VQ)>yf>Q!;J9fXAww_T<!LzUaUjgyU=Bqx_pxY|!@kYS><Jz3S_U!y4QUNuZ|f^KtS1v#Qnr)_JMP{4-L6%yFA2Vm?bqve)|=y8Pmlu!uN<WB)2cAQ>CPCX3Qj>=Iuf?B^y5La2_2{E-s3HNT3twFtbb&-1Nqm?W`$h|JGYNC&l^sep66U%SV0xBX7au&BG7B982RK+g};-)=QUnW?NoiOi)rS$u1I(v2lT5raI00IaZFSPVLRUH^zhMW^SVT;0~G|}R!p;`A)StE~x6c~nif@Z*p;*wwFSGF#8QPcXAmG3{hJ#{>~<kFwmJGDiC_NagM{2^!jybNZ}J`@L%x+~X+w0CTfCWt*%kJ+5+ky33p%8{N3OBNjTB_H_eOB<v!A`iO#sa<90p5v5X40Q-*ONNBMexf%W$TNQ(UHzbXQwyW!v~_$dZ^H&;4Bwv5=Z?Zxt>^aoRDv@1DkHW%*Z&eiwJ%APna3ga?R64#OckA`N%I|*eC2R=6?)1Hnn}VuJppChs;37P>*5g9=~1maHW(H<Jyzrwra$?D#QpHWDI*cadlVTGKsN_P_9&*2LWdy1JSVDv6ZxNoj-IYpq^@)J75K~w9<YE{I7|Qw?5Xm~$F2cs#|EtjY6e&!;}y&ePt-+H>w|Sf3lpn^=fe9Bp=Qo3!)InJSh|5xu#uSTsh|q{Z&6mTdnYT1XjFM~ewyw>U|tTm%LAE2Q9gl^#*XnJ5BW<F2Ih}b6LHY02aQh^+-z`IcbVkD>JplfI|{-E-;<^`gg&PeM1srY00vh)Y_ih!r^IW|nEpBeKk80r1yP|c_ocJBxkJNijG~6Xy*VhTSGGzX23qPG=jsP@z&=K<N-7lhf2c#!=SB!E<$0bc)WfBGL1GW_ET@Nt2=XjE@j?=bd_!Iq^VT;z5;bJ{-Sc=bWFWSsc>+b-8k)e`-wzH7yayMpu;1kc(H1ePp}IAEd#5z_oN?|tEIV!STQi@loRqCGv+~j?j=L69MJbn;vL`FGG8{0~uEep+R90+(4yD*XRO;ogTFA8ux<jwB5t*lQ9r2G2hA&kgq{OFFXv#8W+L#u~hlq2{wa3i|JhTcl2W`jD!;2M**OYnJ{36N_CPwI%%oTW^Rlv3ZdrQWhii>Ui1Go&M)Gr=TNb#K83T$5tWg*c7)uxE5EtmQC`q-AJ8`c=f%^?RpI^P@{&<n4)D*+>)vra#~yw|PWxoDsAVjbnW28|)sOwdpjItRezVoYMLMm$;pDOln^BGc}vDIju-#KjtnF5Js*r?r_R(UcJNt$rwYALfGkon3iQ<{gE<67L_S%mJ1^y@``Z`p410jj7829~zb@qn3grJ#NIu&Xd?6x^l>oPb*zXb{^3b;8x;<GG8!N0Ry|RPT@3RpbW5+7v53_^qx<9vf>HS$sI@2vTlN0p6)F5*<V7VN^eB;({(pwSs|d3LO{)5S`!+Sm&%k2bz{wULW;BbpP|i|JwlEbc*0aPgb9L3dDaO5PMUNY=fZU@D@pkBYEI~A|HfHL(y1~YJdC9I7jz_?hI-?CwRz|0p^aj&j6iCz`(G6!{h~*-A#C&(EMDI%qN4I%xXX#3Mg$N!AO-Ne5ohUMZ3pHjic&7*;E4Nzm1`QtuNUwQ|6)b0nZD-ilu6>>1JrB3s365BVIbiHHOToV6le<NxeUft{TI|y{n9pr0;cI>s6mOChRb-ybzP?&<P26b0|{1G;^-531z8+UIedz@m{F<HioA7J{HGh+xi(9O{RM9TvXjKS5wH}GVTs3`*|<Queg)wzl#!GWfzkz|1O?KlJ7~JaPgr5eAUhFmGSDKB^HFd>o)Brff1{)yZNa}8A{k}^5YV8Af9{=auFOe{i9?TID5(1Sd}%IP8m!w)bJ1Bj(OOqqPEd4qfir+&7mZ{1Afmfq{E_{BHDCpsi@3Jd5z3;Q85)8PDura13T()*7zRIpGU$Fy)|K(mAKZ{U>MGc-8H2<Bi8|L!QR=L>KJBXh<RW{b(ij*{(sJvej~%_!IAWWJ&gfWiuE<8p1O!R3{qi0W@a-`cOZ2i<Q{x7n1p`Ra%e81e!UBV4HC<jyYb_LkhrI`P5(DiI>mZ$dy?vf|A*II2`-^i&DsF~{{@ul9tKonF`mwwRgHgUIN<(+;>l0E=-b-6*E`@*J9LE5)XGyKN7v9idV<Ot{Tv?b2f`zV5sp8j)B74jw*gvZy_MN^+^Q51jr1sRZTfijAZZ#+)%w=*%*dv<Z?&ET@!4o)|YhLo(Mjg7DW}m)>$t^L#RX7Q=wn*0ykSm8!xyq57oKXB)5&xj|zQ3y_)g())@wC-7pT|}!=-}x0<<2i>_RH~YiLdUqtX9iYE7Wko?h%PSSo)Pbnj%x+*eVN)<a%?JkllnJ)T1&$*=iN16$uk+w`Dpy8<o9k5S|L~<oZR%kb?y7*e1vU74>iZ&`~ykDd1AD!o<fv%oR3|8lbz|X#FooRGp^*)_X`^V_u`h5*3!M5k1lxPR6W!ri<ntjX(3|M*DYFgDsYci}b@F>iIyV|IHFBT#;O-8iwFEGKG1)D~Wk&&>Eg$9S8q#=IFTSHHeM6kW!H$K;M~VYT0gcL8sHYuYU;0E}&s&{o0k8K$J<q&sA(jE-Z04`Nlq?-%1*(xxjp<bUCwoik(W`G;fzrTCogg)5tia({eq&($dB-a?juo58B@kFHJp<;5{i;OSuYw7+y)O##D5xSnAu7K?BsHr$SLG3r>E`q9z4W*D$pW6{we<{jx#}+#PnW;LAPLXyTA7yPk<Gwnc9Dz+0QW;VJ1rF;R$=IzbJbVKRgisRoE-kvg@oSr_G`3I)U2&XSxcO<8>K{<gZjh0Y0S<q=uwHd_^n+6?J2v6-6*HA($|Z>bv3=^CHBPedM9jwUo>u)<vPIJ0148CD$p_n2j>x=#8<;NVt~y%(QRASR5Q6Oi~%#~7!{4(WYA=@Iaf)u+i=utV`vxW$+B48Pws{8omn%n82x!rCS&XEj5-`1ad^wE6^Z+JW(wX;y3iEwb6&d9!^gdm1?HX{bx^GE+DL)_|$&jxJD7vFeghsIn*S@Xp)g)sa<?kn-Gm2N56{Qitew#92%YT)~AG0AKr?aW|+a2roi&kkBUcJ-`Ht(2KM=MDZp|6rltYZ#YXK6QYr%1%TiF!}OWB1JHHp?O|oa)m(NbpeQB@YB|14aM<sAHsO(7Aney+eoy&vinobx_-)$7IAi-a3evL@+}dh9DDvfBO0qfvY5NtnMDS3SR$5CyLpG)GKqYjU0~*72gkT$+oPf!jvS|WLD#_vT1&5+)lZR?KB@AE*V5^wHJA7H#J@{;n`={?BjCNajAI$%ATV=qO-f9AetSn*L>;;z`g84Lm+aOV_NdWZ7m7craDNvr{H<-c7R<yl~-V(7FNo@1%n!`muXf9tfiTeG%1xKJ1*Wa$9nK%QjoSe)O0gt`X?q2Y606}<j7^EY+(;URiv2=AFJ|##7(H3?D6xY<u3j?yu8C$xXF6MG_SsqRUHuNF1$LNj7p%kaKahIxyfHojofUO;tB{;S$nGwq34ho5nm(%Ml8P=pJ3O|y|KT4`3u)t*u$NyJNqUi1t_>cT`inqEcI783NO`)9(Q)GYh6U$Pj9}WwiV?EK#Gd5agCl>QBNZT`9z$$h*dUf>4fcRrY0&Ze}M`wZ3K)a5x1l#E3bwV0<ah_1q2TU_7)WHaPEjV%YLq~(kQvX0Fd<n}gY|Okj!dcf%_=xB{rVFnH4`#jn`3f{*cflStBdc|ii%R_Lg>={3;F@&*_OvJvj>uxEwSE1M4N9-`O`NE(T(LgJ;61=Cw?AR-H5Km>_Nn3<C_Ruw4FRFWr}W&vJ_C;3pAG;NDyVN8`)bsIyq1-ELP%H#xK~PsSl(led+qiHJybYe3iYAMw-keby8Il{uT2*qwl;n03qfj_K|pFr?~F9;HBd22RVc}w6~s)8)}4_Oxifz<(4aLs5P2+2G5;*xbj9*6!Mh@4bd%4R>Enr>Xf1?A;b_}67d#jT1P4%#hnx#Y4FU2#4^#8PW#tN)7r0xnCREPufJEL^zf`?xp#4!kUhK&5+{^tR=8_M%YUcrd57lU3#85vZ_RY8;MgW|9NrVAHdM2QUco7c3;K4sk9}LT8?DiUj@LF_{VVFHq?S2v17A;1U{d@JJPK$^&(V1f1UX^a}?(oNg=cKz@V9}GvQQai$ClL^0Q-k(=A;|@X7B55*-PD2<o_G;y!9?PZZH+M4m^2K)`%zQ3v5TotW9Z9;;azQ^AxWY&Pi}ozE>#$3bUMbEV<7DZOp#-7D}s_DIpLS)V%8;KLt9`)#xd=X-TH9JR@Vx<H+|m(V)+O960Wp;a?%MvRYAn;c3U7kIzgnjK%IV(Lfp_|TyIgCb#<s>44<k>BBH0CRdsq%8fEY2s6dnl7PG2K26QrU0u?0;ym*>^S3*d{^gpDN$7gw?96$}@q;%QGk{PNOND<JQ*{U}K4T`@V5*HU`R~Z$(TCxN23KnBrKyDdd7nqm_M8*Ot;YcV!Flk0@z`(#jwGSi6g4oo-7H;9M4ehDbii-FSEdHl!J0ix1XL>l!Jubxen@#VC?C#zf`J0lY@Y=8t21-CF0fGX40%rn0Kf3&f;La;`4!RMg7#|D`ANBh4$-na}rJ$ZL!<raaaO-U3bQ@`-b3G0flJur0v7M53ta4N(ob<)${azuQ)xw5PRw%#1>oUwEf79dt>~0N@t94p8;ln?K62=D`7D(I<$2E1PPNy>`3ykkQJK=Qn1FX`)A(Z^&-#SOMA8D-7(NCwfl-Z9yU^t{laMW5SbR@t}N+9JaCLCD65bKoKN>eP(L}S>JurRm5LEsLCj0;Ob$W>q@TnV5|wE*MVWK?93R7`9zG7}n%gMjNA)j6@VQi^m*nMewZ9w$#$Nnxx=>hhzk6G|i!N;|+PZLPCXE7eXU=uP5@OKOU4@FrQ;VheMjfWX9~i$=2xb7_mU*=#5vknzdzSgh(qH23Srj>*wY(V7J=5Xhz3x{@z|;ld`vjt3_8*4&cQG(^~?c(6&*^b_i79;(&YI6?~@-B?^kIL4QgT8Gdzwljt_^&N!aS02V%Ek<+ftM5(5kVW}J6s!5HZHwXU^0SCVB7#YhG}4Hf#&w?2Fne#7%kG7y5^bEuX{^Tl)Gk+y*=tpnixf>?iEivjmGmG4!tz`&Z&;8<2eHZ}Xf_xHyg#<@T4-u|!bjax)H)fXj1?&Jkiziz24c!CK$iF|L{Zq5W%DgV)zBq>Y!O51CJg<f+JGLSV1!hL7_GCYI4SEwB035koX^4<GxmzB#e*min=^DP3>WN5WMqV_w?okye(zVIs?Zsqj7x^yj7)`Toe%sOGwnV2(Ry`Mgz$b6X49Ukt|e-%y^xC{M3QHK$RJrQL%$5pBcah~*hgBObobEB>8^fDX=S9eMg}yWi)m8}0}#sUGPbwA_dY03_0d$#^AL$3*vQrA<3c`jQqr-<@gH8rU(jsiGu>7ppX$>%I!o$Py-0;x^H1H+cM*!+I;!HOLnv7})p35{gR2Mo!37+tP1|&?{^=Oid~%)&jOT)7SKd2gU0}g%wBe>t=K`~tq?|Z@0fRpMYJ!apGOkY_NrGp12InI+hr{7Kw?L!dc*syp_C~IYPg|I1X4Zz;M;fD01cVEPCXA5A#MWlgVE8pVU$+^!E;mB^Dn{xk30bQe)Az2&g1~>5^*-wxuwrf6@Qtw5m;W1!Fz{Ae6X!mDC!@1qi{=f45gE+$>1G!t-Mf#}Ww;sqg{syb#5HlBI){9&J6+O9#_HZ>OYogHzdOGU4IHr3NM8+$HAqa?>-V-jJG!^5JwjmPZfx|Wm^mD;f#2r0;@BwFrr!u(c8f_DI`@HsCFxw&Vip6wKpG_OG@;Y2(N9iE!o>i7EzF&`y8`82{kp1})Liz1v}=F9X6CNuoAhhdYPDFssi?5<v9O`I7hNU5nuFu;MfF9!mGeThb&iPBMQH!0Xr)^9yt}p6RCPa?O?#?p?Nw*0pTO>4XGSqgTO7_wa4x7FXJU#yuMYAe)}1bGT}p4*(y=`1Nf*SH*KwT7u{dMg-QDX}Bky)d(x^MqdlTqR7H<ZPJmRq|EIOFykPD`*`>giMMY2%9)!^cnXI;Pa>+4oOYvhi>w0o!TlXw!>r}tnqy}RKm7>9Zo$B{T}BsqH24hNKp%K*%}pNUbAuEy0|#=w#`uCwGz>DH_CD&0#=VuANr*Rc;LBVi!F;=AFjdo2<d<jY81^?ZKx4t!GGZRNAem2OTLBc%RMEyY5oQo3|9QunHq4I%XCY@IJ@!}^u1bUJtW|7{;WC+Sl;VK@Aij$+3H2M7l|CfGJciAQH+({}IB;rxD4@}yDD*k9j&x@T*hxaZY<1@idd8XM>$VU>}vUHHQEg_Y@7r}+>M>Z5xmb4p^xVQmM>qp-LrM0jJe`y5dpPs@z8=a^xx(C=M@P104aPuoJ4l){xNem4@qDAeaw=ege&VUQTB7@e&$>|^ui*}F>j$jIp|Q(taI;j&ynS(DNoVjpt|q%UQ;>=nEEZoG)3-#01Z!FQtFPfzzBXU#970JBI(RMK?$>yPK6Z%;SE91&4f53X20`hFl4C^BL3Nc5#aLeh^=PU<L#dj&e&8E{g5p{x9&9=6nY@9x!oziqk)i$oG<!1`S&W>w?)v}%#K3oNe1QQff%D_vCB_WMHeXh#e*GHYTKK>!IRh@dBM0MGzT0$5w|#4Ip#)mmc~`&~Zn#k!Qre?$Vop<9}e|2wgkVNry85$WEeh>(WIqTDN8D7UZ1eQY|?dreg3@w^*h0(3VZNPMiiLIzAmdIq$_eE~J+W8Ke%b1$cbL?Nyd6F8UVSe=m?BrZqdZhGSyBrfwe#wL4rGvnV3KlsImNEczyXXUA?dk^c}_#)>G!WC{6Vvy^);>T~73iOu0*6WN`K7{Wdqt6H9h0fgx(LZa7n+2oH#tZ`QQ@??5d(TEhZUCOPvUsELW3BM*H|f#6zMHYCR8ICAa=#lP`67fZpL}m)oix6~`2IdVyjR5ThUi&$h-gxGrvYA74fi%&9Ct2#^-~ZcXRS|ujnZGFmjl9s$KtxM(Ku`-14!3SEG1SvT3GLunn4j4AWSYsiO*5ZaR#$A@4PYzxDnM&zYrK30|=1N;6a0mgd%xx5Dz2?b&A7-gOtz8OJhJhU^p?X@68B=y9?Y1KZI?%O7VNO!j;$!;Bo}e?D*&PP1vtKp8$c36vSFhk#`{xFT1O&(eTyqJrM{MdzbNsF?jgh=R%J!7s<H@(|t`bQIRge$`^MCe@Z<6l0JQ_yJwD6dy6%xI)vX`z~E9`(M^3-&Q#U?@eavQuRPqIYq3$^W~#FLt_JPNya?-*a?}mhrITDGl}w>f0^hCc#EC;iHoJcc9h}ipZkO%xg|3GreD3I@a6a{a@$0Q19lEDtwH6HnK76pjiQ#TOI4gbm&RPlSQwgoJe~lko&Pb_HDF2fq`#&n#&rYhW6&hugyktVFoR&KI&p)YEPKWWOiNql~cNi-_-`(-=Km!%bC#f9ZK+<4xJfvX5%B^jWuujLJY@0ATNu4Q`Q0RoZo0>z_7(IGpJRsz7Sd-FDpg(=lIt#zQt90t1yGtbXN!`2ikM1{3!uswYtzIXfe$XcNBf7~R{}%**zKied+ezhHzI1Sy?UbR548O^*Qex?bN%XAfxS<>_;0<H3x{H*`yX&X*O@GeauJ*q9ozsV%5tPhY<)lcQMmmX6KD_wmv=d6KRg#kj>l4WYR*jLZOp2|QiN?h|YyFn*;&e39j_#_JNbICy>#R&jVU*KmE(;SDuHICNTc0Lr9UWm)IQ={JC!c<()E61PngJ024TCTM92_VUi6jDnI8C!C()aX1iIYlCWYkDG9#zpW<P0Uq7(hf|1Yl%<0RjMFsvk8QtK})cJ#}z)4}`;4C6SaGp*Z}zcqn1Z;-Ea&3Ey09RCV#Oz+-f=`R6JLt5A2A`GHLHa5Ep#<tcJBYxa#Rnkt5cHb$*a78Zgwx`AC=z|%xqU@9svj&kg^V+NtgAdYp02cf3}Jn~}KJ8Mspcb<GSG_)xIZdXKV9#KT3t7prZalX?!U&-qr$yS}L@D?IahNVhY#nppYp|LOb)PTiq6}x~1h(Q17non~9L$M@`_;tXyN+$~Z!~pYq0W%`~cjtSKu||9NcTj`ZeRbCV{b=Dgt&jr1)<W>XYG>Y|&$Kem;?rk(Hl9y#q|4P}U7&h?XE@vm3%F?O4}};^I)x(At&88bbj4sG9r`fXfW-?TgN4oOg*o#1tfB?lOQUIbqp^@=wlOy=82i?G=zM%m%=-;RKmDsrKS7ya%Zz2}8wAj4VLJH2>2eA|Mr@3B>Fkp<jVSF3yvuXK4743?o;u728@y^7E0vzh8w<cXW8Tqn+s-f>w)vzohfjTLQG}9HkW?_U(%6GeK`8@;jUcpO<Ze>AUJ52dn@N9{Ocp&0$T581(^7-=nHxt>$oWUAgm%QFzhdWvdo*D7O{FgfEw(V1-(!cP_$b_wIj+P?J`D9Bv^MTr^Shv!kGc6hAH<%Cx*^kl#oh1YNyADNx35HnWtw9=0tjzQcGoi8V9r9Jz=IAh04_fgNT0M4KGI!}JS4Uj$zW#Kj?wn(_|8<HRAAgUQglAu=o`-;#k)TSqVR%3f(>h70aoX5pgE+CIzvfCzqb=DaSo*;%py(naP``tA5+y>7@-B?EtW`T&H@g#*k8KPpwU)$kugu{l$w!=Vm9tbUKmkX4yeF;yA@EO2AUc8NZxK#7_S!&gSykw1JtAUT}dHssuUAs#PLUtI%?K~ZeTrD+ZTZf{uKj`;x?O?hqc@RK5Cd>KEN{vfS`WznHJ6jzT%jl!i>x(YX4w_2Qh&b<t!HQieDpZ9Vt$OB|qL%uI+Up3gSMGe3qU};tq#=uQ<_}pooX0o{<iC@0~dp7TP&%sPVr2q`-?pQI6xRpwML_>_P)c3a5KPB6$rY8AuQTd@TgRpz%7F)TXj-w&@yng-Nq(9}+hWf@n2PFA|sHseXy!BWv*j3WEVW64JR4Co-mYgG|708df@f-9!3u6(&24#~4*n>8B_N+UIW+<j{44Yn2UVt-hXPkxKtl2%x_LkLvlWM{rvH_NYg@))eu<onYMo>~&fK9jOj>!56>SZsZ~#J59cN-!!My@7N})V>l4SNQDp^H?Z(&(9}LR6dV@)_D25wZSdKR&a9HoT}hNRAh(x>Bv6Ls3mUu;vUQt(w!E8=>Ly?|EYJ%mEhf>IJTH^2q)<>0^MG;=e0Z_8j9UfKrKJ!G1N039k4)a4dvZAMJ@RW2?mG1Gui~n4DOI)o`-(4SMLTi=f%;P#$GJa=D{jS*g1DjQZ9CPm1&S=42p&~Q^0cO+*qbgORP5>A*Im3jPmzbi1WD3AfF|76&-d;N90X9_?hTN_F}WpRy>~`u(Zp#~R+q;{yR&9+I>}Y>1mbjL8zhDJs&I=zzIf)0fSUGZK<)D0Kyk)s0q{5+0$8TBa^Nk9j0B*?sapVc;^Yeoz>Nb$1#)SOCQ}FtO<cB#6Y_Z62a|q%NKb#&IJUXD@?$v;WSZw*{B&PA$dUX^?`gmck@*FnXP6PSQoOv6lM;M}P|zRrS3x7Ot=*Jq;Z&<ssBFsM4C=*CUH?)DB`}u&I-Xri1hb^dmIA?7X0{NZX;e9#(+$DLj7kW)cYU0hQ}R@=n;D(^-x?LOZhc`nbr|RVr?Jm~?AP_?QEl^Zk=3cvDxhlJr+MSA3wNtsv1dFb!D_ra7A8gO_yPme{68Rf{UJf1Hung4)oLy8tcQ5X-I5lZ2`<|pgKWHv66IEd5OgDyuOf(F(7s7XD*iMJv@1FXBvD;3r2$)X3oEs|%7M`7+gW8vjg5l=(&K35a36vho|^@H7rdpNZ_;AE<FGC<YPRIdw$&}GCdYXOgD8rT`zRmfk!2$(HbjK&s8Ht?q(JyAda{Ju;C_0CzXqNJUZaKRl1u+VXbpXjMDh-12!~Tu5{StP3f6@JpgM@GA8PeM<<A2(s}^2a-RO?MnCMinY9Nzq4T3kKNKbT`NG-K>>1KkkOYZv9v)aUHA1O6#IM5SiwIP1x;x5nY%)wnbiheg{&H?B)qvtJIQ{&RPY8UfwXny!ZbhFhhcmZ{fhP77+Z%!<OOm#x&v|Ep?Wr8V5`2BTbY-K!x2PwYKu&v|>PhiPg&yt!4PsgPlLC{#|QycnNA`=j!AG=NQE@ciwp5?o+FSEn&c~k*!ud^U~ILpq$g1X+IjDXuHQJ-K+OHESYtb|l!!@?iH@UT7)Z39EekMhmYX-MKZ&YSAl0SkXU_qt)AYKTf~_rii5L+cS?qS))FFB&xXLb#T63slvfg%8wJDUPoXn#%uU9ykQRT4}WgA?O8%!$$MZvtb?SWI{a4c_`Z|QFm$izdHlC0(osdy9G10DWGe3q(a}yG63nVweJNueNiz!k^JIw^TY0r3u?TU*;G?Ng(KRNXI)<B_lL)%t5k1FR-_`y?W;9b7ZLX1d4RgP+Va1%%49eS@kTs6A3!I7^xhtzi$dR=!2aC>jN2m?T08-9sGB~8Nh@WK)3zYqasx><w-;UDs=-eRX7q9Jv#G0188);`NYV-r;GcUre$hH~cWeXhP9Itu<*1y>&OClp;Y@hymKGsPJy*JAx%E3eIWRGJ7Vbn{_gbI5o6ytmbh7y6QVphID?(IkhqFrlZja}tw~geM#nkVC^ATlG1>5OwKXROr6>l<LoLOlF=)!l|t&EUD9%$5Ph`G*)0B_0ztR~he8nryVltbOkL$e1}o|jq}q!m)cHnN#KGkLZrzZXsmDZukuv$vAO1$N<z;WSjzFUFhT&=m0}W-G}_g_p~;>h}c$a(pXU*{BfBNffJ2^&g_=^(AVWV_VvD?M<~;z+K7IM()j}Z68+{sKBQ5{5Z9AMxmOMhYLiJ9JxyPeWagS*p1|z2Xwi&JK80e=XSY`vlt&9z4WzR*8;Xq)$p*C28Q4oyQWWl;|i#J+)Eo39Cz&^<%czyY%AQ6tzraN2_4J%8UrS>JB>*^4Xx~<uyLQFrUNwK_&lL^GPq(EpoLN)$gBfis-?L>0XwRpYR>KX>~nH4Ilm?>U|+QlWjr$d0+?_XX7>~7jh7%BkcH%^&YlaR6|@IQva6POf5eOb{!#7M;WNqLP|UY}_5}DC!HVhgM{S<*4MY}f)uE_TZrKElgk7Pmgv8w^!Iu5!jmb_)SUpg!Epfp{wu1Hl_~a^8fHBNY-ptrU;Fi^Q##qH++_GWQh<esKNK+xvRpCIT|2DWiWL9SM_ap{z*n}~EYmMYp*(o^=4Q-&ZwtqxCe&EpvLMq2fa`MKd7%0~>F>fdQ40~P3lI|7~BS&xMZ44?f%@?5El05!00W{+YCQ1kqgrdx}2QVP~r@q93eoH`L+BOp}P59Fh>}Q=Y4Z=NOaHOmLh$$!nc_pdJ9!6oH?RiutQ00M+Q=s!Dub2ac&5PZ#kS!6k<yDpOPy&#Ji{$b6t+%$!Dm~+d&zwYjBlY@*6}|e5^hGQkBMe1W^FN;`wg=p2*k>(axYWW$BTwYEWV6)z<$piPVj2WLQ)rry)LioCi%b%U1_WqCqFCGo+B8P3*c<gF6t!lU@VnO}{%IAo6f}g(&74(bKZBE-APS(j1oujiVfQqh=?0!U-qF`j{!x!4nAaN_$(K)r{mO&Vgls)lsO@<i!`4>a{tVqybqN4VpGC&<))-zrptluqkN3-p6Ot}DhmZ~JwkvT5T*~aMW&(#_878^cr1&Z=%V;`JwxXgF=JM}v^S-FKsp40M<~M1NdmO6wno{Sr6N=nBWKUF~tKuUK#j=Ww1FMvGw9fDUIMsnvitx|IH4&sK#yi+kcoppoZ_T%wu9w@Y9xcKPxlb~B%^+9DO)Nh^K*O^>A6f`FEdvy`CpAM%?_a}3^wB_3vtQx2p*FVX74HvJdB)CmxM2)rHtNb>sCGFlt2rTHj6$E#RRdiAtO=(o?X!0>^$mTX|4U2A24DjiA4I&h=OXR?p1C8diS8<YICLz#gnf|shKVTh43&9QJSI!xBFTtn&e<ZOD`eO@1F1v<w21j{Y4`%46M#^byu6ZFv?pQ_ai*5iSI{obep9QM4}xnWT`f5Ml2gE-m_L2+Kek`1ikbwPsv5hkWh*|>^YL7R3KwNav72mADLxZ`YKO|!E=`y1jk5~qH#qOYF+<lfdx|EHSGs(Mliv+a5?dyJP|rwApH>lzT)ekjrMOsw3ZbPL(-6v!8o@Kvf@XCX4(@^ihUx4cie9VuP^v$4u69GaAXeV~#kpj^_{(8The@pJL|(ZD@d!38TLHJ4Toj2HIaSYeLV-P;>fK!Pd(|}~7~0=m$@h{r{WkzKhydssj7J?-rh~5=@2CT<mWCu06{(|^IMg<!f})&<#AP8!7@Z1DU27O{N+M)0+pLCxUn60kt(m{ES45X@HWi_uSAAOA&S>>Rv<kWT+tP@CIH46=XcRnhS-Su}R6sn;J392vm7b*`3G8>V=RNf>39H_<SubBbaGc)JO+ahYsvydNYx1#)bqm(Xy-44^e$wv~iXrOqj|H{Ar8X!Z0oF2AYCbkhL62RRs|>hStlBx(FnptrJpndSn@1D*&t%bXXr~q@f&HnD+AwP!CVQ$I6~uAwWi2|pmD%8v0(-t&QKxNpk=5N2Rt1Xh*%SB}+j@;JLHDhLD@ZF@iEt%5E#?fzOHIEt1qg7?^-p$wp<zNuPNMHh0??whV^dtjwriIjs(b@*izK&acO+O&4tCN=!Bz0iCl?44oRCeuO%^yvB!H9ks${H9g`n38Lz|NoA9?$&OQQirpe9?{VbpEIYKjIqWKhEsT2tZ>wIX1&c_ANv-<}Tw+90DCTMS$Z7?&UznOcGn)6|U?gxHEl93EbT&Kn64KTa+6X9#K$Zv)dQ{+Dw@`_D|s4glb|1tbAOwovxfAb}B$FS}@wSI}se6^!{2a01diSO<#sOl+4m@UY+SMfwMOt)9$6Lz2ievn+KAvnKOO7Y*zfl+7lm=v#%&a;GYsioUvhcOjsG!aUs!6fPW%CEHc2(sa#)`0JKA<^;+uj@zcWCAtE5sFL4^2f{urAY64%lN$kk{RDM#1jD?zD58tWA9l_SK0UFA06_>%-QR9`n0}YTWEX4rzdRVrn%%N{9*EV@gh)3nY&wLX)i5QF-ha1g(#hN5HGu5+98>oYyl0QDGqM1UxlHP+2#3s!BfHgD$ai3=<}H?;UkmiU=UGQU`n|ufXdrO{P_lh_DUdS!Vf?f%XDuW2vERIPbaHDL>(KMDF+C=(b0_8pjA=^A?==x5i3rRY46H5Y(oj|R_T;>3jnlLAbKw8d;KvzDo*N%j@uR|lm&p^~l3oM0M}|A6YOT3zU=&oGRUSilk^SnQ-Lh#T1p!lWbn-F75BjOgFbF4&1B%C473wrU46&BykjmWoH$d?p;4RP>FCjqUGaNpBb?QZzWWoD*JXt?>aBTGRnWSiKMs%aMWyDZTJgf6SaEaGAk&)SI5P2#1ocnM#aZCRgx**;B;U#2nuEw6(xwtB@{!~aMG-XxpYzFrc4gY}su5E2@L}ITRXIn>BkC_-f_BnZ#N{kRvh874A8*m&`l3)1#8htsieeHHsL^x^a1+)#Zhif&Vn4_yat~&CU2PiJ-pW#Tby44LJ6b+V9zQ*VViJuIOd#)pAf!-As3!o>ysURYE@&wUQo<wV>))bOe83uBF&HQt2JB;Pfj*mPbNSVL8Fsr^KOwb8Gaw=Xr{UAS)NpaG4WYUJhKM`c8S7&;W;$4k|$p-3Zac5G<#A8HI2y>5}Q4KKOY&ae#Y*pj!x2ueF6O{XTaQ-BT(;uF5c7v-K0v@SCaS{%VNZ(A;g=P+g)DD+yP_&>|=jUpgPDgZaR`Qi0$a~e@uBO1=p<-X-gV^5K(a$zwIXfV;ws_PYZ=>A#B14H&`FysozWUF9lTTH8^(3ZqSDndQ22g8d3>46CktU^_0a*I^cu*~@II~UCH42|-V7a1t^VIBXgU{IH`&#j|nm-K_P$=ChmK0Mz(qbw3S35^LACqFLx6}pWUNc}oR438un7R_D3b=39u|YVPQ1MXZ?4iR_Vc-9G8$7!CyG>89S@XOvvn_ij3?OApky;PRtr(C&lZ{}{o}@xVYeP9{c20{Z`=NH9^@+r43>9>-Gd*UHI7@VPY-m!E+}Rwuu<{Ar+%s>rcxf04;Y|ZkV!$wjMgo6>5|<LLV0s>o!3ya<nhGB`h*M?7+TkX{=M%bFJ?n;o(ZH8#@L=R{$kJ7leHVxzwzca&FrG=5s*9k*g(T)CTskyh5b!Cu6zQRqtSsEt=dajzf5kGbp{cWe(F1@sgZa!OU{H>#FH&9j85on*d=gnAasyYXVoTWXoqO6wnP_?<LnLG}#A~H|=(7tu)9O#c%WdyNw_lSeRfb@b*|@)Cd9}Lb^BV5vRlaTa$D0Uqp$Ws|!Ke@7fMKY=9n7XBjX>vI#Cjm0gM<0Z|HX7=u9&I4inT8aTq@b<tN6#oya6@>J9Aku&mOD8o>nzTj3;$AiZ5JL%~|cfMOPsGuCUq5FDC<$AqxMo{R<s$N8)hhA&>CGwW1H1)e(>aee1`@*Rsrd1I_o`nJ#Z%Oi)USrY2-65r{tmC9UyrSj7@c;*|)#J~j9@tP<j5JG80fVb<V00>&}F;meP{ua&E|uC1Y*jHVM}9v*KlOG?W<ToM2;#S&yumxSuFnDh`Qymgz~0#U>prN)6y8CX#kq;o{vuq*&lB2ZXta2wFQAh`i{g5Hr^`t)LovXc>DNSSfKEhZU|N`;ibr<qum@BEOZMXbBHl=%~gq4<+b1#Gymrh{Y95&ZA;reTi^I9uco6|0-b4!t1RffTOgs8TA{otVGK9p!1&OR|`XL%GBPUqPhqy@R575KW}WSk3tib2H``*K|Y192)7)chu@Cg%IZKO1LaXLw-1MIW|}Pco`z!Qs4RqRT4sD#UeIJqw%t#-}gt!6?tP7FXopz<s#87k3AH#JA2dtf=-tbbpKSFPH=sPx2hR?g{%p`kALL?`Z^xdE`kSHebHiYWcq{x75EtER>mwV7DMx+FfM?|l}BiH*3qjbGDCdLyo{GLZn<z?D^ZtN!4AgAUV0+x_1F%n;tdD{KhQCbrFd(H-1Ln>laz_O^}c4ODT)6_$wQ|yU?c*l+pr=3*&|9#YFNmSXG+LmXWSoP&X!-bzfWbI_U6^ml}l-0Ooh|}aZTQ7QaIQ)Zfdq}334q=MSOTk`X|Ev;DJ6cK0TDBZiHPv!lQ&SiE$(Jm2^mv2lZ>u(JRv{K1z)3Jc|rBeWa-0*zhge9O=E<nE51f896LOY$RNHYg}<atrlcNzbEwrkh16F+)XgizBTSWaA30P1xBrz&&xeqkkLIzF|sn3dUVV_3#sl(M$EPY0WDHbSY3OZwG$E4f|tO8e?@`tbBuUbzCMad9{lw&*d910fl=D}oJn?f2A6w__J${aP($;7imDkYx{#Cb%tBl<y+b5n-)>?5<;!#k$llj=RUKIu%O<;p0Jw6hCIPY?F5!UHI^sF%y;6y)ihNKtc2xW$y4=tcW*R5tTn<Y-d+O2%fjPnJ)68i~Mlw6j65y~3%H2h>)Vh_H>Cd1~Zl6P;C7g7px55x7av$%R=&@oj6T73Z+Y>Gck*>k<cR>)n8;W8X?TTHjPG%5Ov$t0u7*sED2!8+Es9iWkqyPi@o~q4BGB{~3x22r7?XkK5Awfi;DZu_ksw)F#i=(4wlnXn07m8N`01Gxj|3$l|Z@OS-m2|EZj@-jYtdj|<d16B~4`kMsD0;&mxc}*>$8)5tR_6s94tXfX+XswAwHBni;YSYP$O|p72$2^}yx@>1?ak>S)}3hXOVb$UX5H#us_)3*xdtMP4OgDWnCUyN>xa3*$j2aclsVVU*-jIpnMt}DGRVd0tGDS%rzw<`6FwB`FqHi)xha@*J*ahr@B_kRISA(D>SDE3IZ6jyW*rVYBw-|YVIb-f+og!fwP;ji9k!!FMWsY%HNEG5Xc1>&cnYE%z`XVX&B(SH;das4NkE;=oCm+(y;KTvt7XA(reihFdk{TpHo8xxUz;~M4?`&mnChFUsWbGH<NSg?26-w0?+TLZ7BeI`1QUw%&2uPj50EJ5;B8snh(aDRBj*Kt2=I^NdK>rrW`D4od1B;2k!_c8QY<C{#){pMY>9em*a-R%Zvd2VMLuvU?)^xnm^7W^-YP9O{J0k6_JVi-;?C4-GxeM(L^IYepc841Gp{@pN1}dJl>o3$6uLgtIf4g_WtEgUYpzj~>2*0K=TD-x!7_BZ|Mv&jws#Yn&J<<U9!1=HdI{>n;gf1@`>s}K*+DMV|1hDLSr>Fu<|Kwn;%rB;p%|0K#oP9dI;Lmn)%Gk^@ZOJtA+VtfeRSXrFM!V6QzFIEv|4(ZNf50KK~R#AxK8L*T!4Mg%MGX)yaKpZ(60x@=w6!X;+Op*$~aki^wUV>Nlp61lm&@>doXUsHXOzu(Z}d<QNQE16n_R9uk~6VRryL%HH8odH^eqaplz{kk$?+*&xPvD1F`vnKS%&z5q;enk8%&SR@izn@tVpF;9Og0FJaQ&3Co$e^PHT41hjA$gC91)Y%+I6?uYxD8PQ%rQ_^CJdQoZ6zxBG+>Sq}UyQ*nIpj4F}CL|FWg>TdwQXfT#ipqI@kdO#h>G6U_zn~@-o8oC1TImGbWm=icG;V4UcT;WAw1&PZfS;6UB$Tf#i=+XZohV%!ybQZ}eu4g!`LlRu(pFR9O4g4YaQrZML(R%lXsL!{P^SJHPJd#{D3oZ9!<H=NV#Tv#XYOF6E4Z7om6g~QFE4fcAA!|NK6Szmmmp#CENhU#-*nSFo9ZT!#Mc6&z+dD5>zS#_;#qIP*s43?&)O6)$k~*dxONO|VhoWxvW1>Rhe3p>jrxarDNwihqmw4~Vf6h0F+()x`(t#$!5Py6b=5fs+W=akC-VJt>LwPohltC1q%xYPGi#_j2QWuVyQ8s)4CzGBJ`vsWL}vv9E|U?+L4A3`W}6xH_$ZLi2|SKPh<TX$oO6<9yjYM>6{<urLMNQ2?emvNf%Ds@TSYu4kDz&3;6@N<v6`eJ>ylZYtg+Oa#JxK+?SGO<G{ig*bl~45yJ2>UF=rR^n+P#jH~W))74I!)!^}lj)uDvfwDD$bxN&2hC-*{F#-DkAat0=1)@2#i>iJ2+3D6Clr4Q48L|C4YLi}H!3@L(J{uM3qQ;Y#&Kk3OZB%D)Yw?ojcfuW_N86>IoT?gn$g~1r55~0!UWfw|wlj+&71RDrdICtig>&!mV_ugEY!(P}>bUC?V(Y%vv*%^8~*k(seKvC^8A;%o-O+^qFS?1_X&tx9V^yUtCXET%J@6K3Kx^$0Y3pJ{anLMjv8qHumFfqL|enXH49DpC~$_%sc^Z3UG1JI}L>^zI00#NcA>knZ5u@S66Y=ADOHAJ0lpqF<lw08#JD=-3#3eL(v;4u~hN_C^qYq<n$Ns6UU_n;)_mc`dlSZB!O>3;eMpJrxJgGE$3mEe*uT^EPP8@iuOrh8l9F|Gt=mr|=eBN~<!&n^eBLH%xW=@<j}##qi<iOjmu=1*nyj~2)C1M_IF!Y&(#0wisVI)ZxrC`gFfsBd*TQU6NyQPHBx!193rngXZB^+CA2vBv#Bb#C)3Ah1}OPjjTk&ZhXPbWZicaii~WNK{x<dop=BO3>YArbv#k23tOo=?kIhW+}gS<0QmWNpEZ>iLqEpN?=gluvNrJfmsf8DElOcT0?JP@mBHJBUtu5ZjlWkUnpD4S%6YT9Fq%0e(<K`Kgn-3_3ajj8}3Ut!Z`rP!tw}V)S<7wlSR8_3@f6ZP_lc-N+vndZmm7KU<)L>hcJ&a{WO#cdrS~C%X1{y#=<$VYX&45u7$uvloD=+cn=#dvx=>~Gy)#H!q;h#C<M=kBK8U={9Caeo~U1(s(FI6Q!+=-{P!=O4aA9`^;hcd>3I$ELj2+>BRwE`uTP5xmq0=Q#dzS>H4>V>x}xFN-Ai0und=$+26DX_k^H?dsI7_1+l&V$tj!(9iDrXL*3G65Kj6;!Ax+Bsk|7vYT5T78V?gWnAZ+PT=Ppa9=&Zaf4mL`-WyaX{>2N(nJuU*v=x7}w5^|DP9}KJG4MNNS0<vmlE;SJxQGyBsPNe(~ij;ULhoVR}I$)jZCUGOlj>o#b2b350sJ(&>Bs`If8E5>DrQW40T*IXIQ>hK;u&FJ-1GC^X7$s9bO^32M@b|Uy%iYy{Dt5;bRQ~`-utfe?65Rr@p%UQAmmRuTFG~}$;Qt%^A)XW#T__3Z1d!_a{I~m(@o*qaQj7!4I|L=f?hhpd7ZLD}Vf)rnPkxi!GP=i%Rn@UneCcP;`|-?|HiQ<v$PF0oz&jI?#7iU$YtRY50%ozhp~$UFus<+RkZt6n7G)ojcc-1_D6l)Np~F=40(VJAeIG#AUkK`G22uN+(lW~KQ61%ek+oJF@N;M$^$5n=ABN$DdPm7`=g|l=n5sxhK|yYDM5sXUAcl8%zz!aO2Duj&K5~le3*5PR6<#_Q5RN$!Bd`?H!?$THVyQue7uI^<wFKL=0A&hbM26T5i+45M<)W;^q{a`99BS8%F~UE-ISDTFgjf$jlT(v8en}N5lQZxD#RSLBk~7JTrMaYWLa@6jH3_$9=W!rm@|gT-vtH@W#DiNw+EvY}K-|L|Y3NIEzB@xgRP8#<(3ZqDhlO6@9r%HWpKq`aN@RUvBDu=K9j&2YviZKVmADWx+lXv7zCu@cSoyy4ag+{lQ^x1<PCKqB<znF&xm+uZeVnI(8#|1W-3D7N5ExrXRp|Pkyy1ydM%tu}X>C3_g5RBI__}@=&M^KGo(GD|ABa%6$likAYm#T^JsH1Ou62XVNT?PVd&*3>uh9k)Qsq$NP~nnqrX7eRbv6KSP1_40GM8`;w$qQDtw&b(2%N`XpXztPHYV!I;m{l{9h$l-@w7gK7~|Ylp?k;`tzm*V|KSO&4TH;H(2!VW8-`FHG@s?atyaOKQZsD@lIK-CZQryzdQ>}@N^NQ&c61E@InA(POO|qy1y2jcK?qUFHhM<(f_zG5FVT-|wqx0A&Fm{Ttqh|ERU}sc)GxXyhsR|<=5CQ%?4*Na_vPduKA0@H;KsiUJk<Wta|>0%{Vv+Q%szyTC{b+}IXusefxW{TYBt$$K>0hh8o@FrJ_l!08wwp<NDCz^0vRYA-~`=7%tK7v9kSmBQ6-|zVjWoOaUm6y+4&bOR7*s|$Oy@%sMOG*4W&Cujp(Pg<~KrWVEP^GJ)hbPy3%hv_kuVkEYe{fYcU*cfZH+A^Q&c>)I{3DCj-}8!rsv?QD{c3!wYvoh3!QUvdKbYg}K6ng{ovu5UF~4_64!dD$=ZV1{558{D<u^UA+5dNSKO<87MA~haGkk3WARbMDr#PdVU~8AqYs&m$ySTD1S@clA@m3tn}WbE(p_44y9cL(nz;BLJ`Ev0kELb>ifqOXp72<NpuJg;cSAbG1#GIlLf>N3c??hxG4A7c0siOHB4tJX*oG+z(e!wS(QM+;euD{Hk5G>Bjy)cZc?JKDOs9kG`{m@`%QaA&K(ZCAZ!hPgHnYS!UK<i8xN-+?T1yaNGUgqcdDA6Dim*SGer6w3{;M(q6%-fkRw9q9D2LyABSSf4#J!8{h?du7}XwURMW}+9+_5xBrsbrB1EU80-)D5h$U;LhhfqSHu6fIYya|mPMBb5fnL;|YsqOZ4Ky4%Hob!lVPK-+@;(B19iO4Lse|+`2|=Xr6PFOE1n*L`(5AEHAu$gW0colDFigq0fKJ*(ZeYY;1#;mYM9fZ@vfy>tVX#oI8NWg_y>%J%4V0K^W6&}7>k~XX*J0kFGazit5iyYupaqnJptr0C=@b`5Pk2TvtMkQLCx)Z#AsxL8GtyHm8+KMdr92FYS)z*M7R@4oJ^*UHam8uu?&E01X)Ri*%lI#x!#^8FKAwkx)Di*C8DW<dA9@0smoOqv<c#6Mp{f4HqOV+1be;PhsB_0>&UnN$FWrf%QkVbKjZuF3GpJ@TsU{XyPjM3Yv?7-F`sogDAO6>OIP!(m0P8ZiTY?m3qcpY(xAgU~Wz-Hpr)*b$O**c#!KzA|J3RS3AiSDrAUg-QT;o3xJ`ul50b#HZzGD%5l)eltl||;cboov${W;L3ApxjTN!k{nEMD!ba;5PbMT=yb1>7Kn<Xtg18rjI5mJ_HXxIpRD`c;{dmK8W!5C9w!bNyLhpiSDVN(uj$q%+nc4~XaF5<+3Kgv1FLud*h>s0(hc9X%6^-C^CGA)^0Quw@nT4{k>Sud28vniHblwk7An%`LReqky%1yaGO+8NX4ZP2Lo1XeT%9z@dWeF$nV4$w;^dtPIWtM!$Eu6cMi8=*-1)8O?~iFg%Byu-t)_`1|icIzn_jG?8y@7l@Dv6fE(7lLx6fL8Ig8S#fuD@)*zaBjyQY;`Zh{2^;kyFX?f8jCtTMKGt|DtcA^X1NM_E*`I~Su1fc}H+}@0waB1iA48{`xR<<0PhCb(u97QivUSm<ESEtn(?SaLE!c5K*-Qrdg}bK4G@eHS-2WmBdodBuy(>dv>@SL`<v2%AZ|cGCrd`;Qgb4$7v8k#iSr5%ZiXWp$x&D8#MO;YQVGNETRyP~tt<4Wme@~%UoKzr_NOVo&1uQ8m$f-Gv2}$G`U%BBxeSHI{74xr2MxyW-M#d-wQN6tZq}96F4y+rsF9#kcSx=irFyfiAutF?Z@^4=!+SP{hnGeHChkKA1N{Rz$so4n^x!@e7=z5~=XvR5OL*^TP>R0i033tGN_26SLowftC&+9#KEOQB;!07&oKI38A#k^{jO`?v1<>baG^zLLyRy#1^z898A&!<z3xpto_yw|C>iNI~av}%t{_!TRB&Pp#ka2}*1Y)C;)m&^Utwjum%mbKiKP{oOd^UbWY_Xmj&N<a3A*)Y{H+@)G}N!hR>Vz~Fq3UMpaiy%?0`v;mU?N%GvBVqPhaTe4>8t@DA&SYX=bB!3kW-en(YYyWwh?LZwAdW((^=ZtprX%3HP;1+PKkyg<Z_e_+1l|GbRgz+An2k^_0`OVM5CQIH*~QrrKm8!NC|<uNIisOIC9=xO(S?Yq&bOseG7%rZq`qnPF!D#Az>HJ{92G>9@!Nw2<F-{ssCoM)J~be<0Kg;U^UBG%AAo%b4+3sa5r%5B)znRBUZ{4&iBcW%PnEK?vP~Jb=4@jW2B8Dl&>q@;cn+!oR9rkDaoAy7A%y`9dM>4hHd}`=EMej4HCvsi$YL$cB$g~RJn;mO*Pf7ta(d<<RrQ#5r`Zj^*kL>YzYY<tfgJFdq$IrbN^@Q&5ZGQg69JOs#n(R^k+N20KQH$o1YOwBWs9F00QABzL|k-~enm$J<)<X|3PD+w+G=wQWe9cATWX3e4&qWT`T5C*GyL;SeW&V*(fdHU(OQZ5rvtx>yFP)fof`v+S%pa8B+m#Ro4BkA6!E%Aae^=e1G7UmQ|becmO*ky#mU#){>32V#|Nih!#&PK&Q82*esBTH27b(&FwSm7nipUpzg53ejMFcJ*gGFvi9O2#VA4W;ZsYO5^}^os<d|WYbobM(%IXK>C{5y7iPY$z4y@if9E^~P3QIw^I@<V~SumF!JU6&P3PMw-Kl$X61a_&V<?(txM7phsC_&{}SCY1$iC7%Afw(q&;7%_g7XG$BVH)G05*!ZBVFh1Za|=L!nd^Qpbd${xX~;HC6t0ZYm6l+a@>!%FFZMFs^zwo%hFwYj^-oR)rkXJq@I?b657-zB{-c-xC&={VF|Z{E9;u(b2hUC?+%ZAZoVM4g!qOYp1iAkzFPKvFV~v?-xOb7OxSAnEH`2+g*av%qsAmdkWdFzokEzFE_;Kq*wlK1sw^6$XE@XxXYf~{05lRoHCsXe27Tb|XH&>3$&P4+@1TpC<55m1Wc*PU<Tu{;Cb2Bz956RGGyvy}$3$eAb?nWcwmzkZ5wuB1;&k?;`qbZEr8$?S#TGwVNGv)h5DAUpBH09mtJpGGf9sPDj3~nAiCLm+XR7h%~l@x-&cOmztGfkVIg(f8s5G$YfOF042;IiDGu);|6!Kfcg(hK7*Mkx$wo<PAD6?0KlMX@*gSi&Fz!0uGQW_EuXGp(%5#L5mAny~2w@5^PT@B>!(<xASeBAM{Gut8K0c7TJfCxNB(Y`H8wy0yEh*@YbG5H46?d}@Z<Fc(%2P8wGFz&|RTWCKd%a4>4Ajz&Oa9`<7VCy0Wyhy%XEc4~@ToEx&rEI`jR?bR<5OR9O9$d$*Nzvx<d$p2(Bfdgh6sf<xmEe&wMDSQM;g<KlndKN8N=zD9PpT#qjRqNjn!xn48$khM$SyAfW=xjP9v$CzApkSKp3%P{nQ74SIv=!PSfrfzN=rQWe<-r5;-wIh?Tmnrfrke{I7OW7PG`!X{$7YF%_G4=tNzWVLkbMB$#UK{^<7t;%<rb!0Nd!9{yCWPJFZ5e^g+@(bfaJ=&H?2V@x^TfcK|P~&Gf{BQ30h3XtsG3{7|!dMLzg+!FkvThE>DOR5)4Q;#44krO9%y|oCR#o1kReRU#Pq8Gl5eknLZ8=_=rChU%8$I4#_&N*Nwv;1$&+B29k-1kuXdP@LAobFLpP4OH^sq<H5-p%hl6@<5sjX@C=>$w1)S$!ooZ~?Z$gJyYF$65ZlPU5S*n9GE5_8k$}R28Erk&W-Sk#e?1bozz2kZY}Py5I$(&}vYx;@{@UfY#4}TnNl>sbE%GAJ7s*t73~lJERM^H^)kTrpx=kTX(`KnC*XilkGPebL_4q7HZ3=seMN2@(cp9^*Sngo1jYDX<NxS-|D2xl_MUliE_*}<|_k6}eU&%1H)}m8N)yGoZ#N2l+U1?A+zFhc?7nVYICfT}faOZ|I4Qt+dYpYr7i4_P<Ni79uSZW4$ava+Sa|uw`jh<uN{_ulaf5MP5n8pQ<%3lu8y`EmOWh-6{6$tH;ZBV8|r28<tc3y1FHM*#Im(<{d7eB&KzsV}7C_Ku&C!g!ASnEH|zCBY1eH@992MB3nO_*|&G>o)N?bz|n<?9fIylVkIUH>NQJ)5UBT+?;Ibm?NiB91peM7Yr)8P9DPgB8Fo88Wv4#(%>%#-g5S;u%#Tt@jRwzmYbYCRT`^z!GfAZch`S!-WsjqMCG(c~ksGbgOCNskH%y*i`yc98)8`>NGZyFT63w<noZrh!s!-#Ne1^VFZd_8h$sec^kzV3FWONL0b1p>9Gvz5gxj@!1pE=y^>k8n)1;kJc*d~{Zf=deYQ%X5ardvzn6fa6x00h%%InlE$hXs%UI&mbQaMMlkosUK`}k)PN=X`P96yrUZ~M&r2D|YTBM-`rB3~{78-Rf#Yd26G_JV++cTbreY1u(-vmT@9v9Lp&hxka0|i{uQuu#$9BvMnjmyCK)Orc5pME8grSfo8f{3?J_5~K=yIMx25KO^Bp0CiuY?-_V32^E$7im~8FpVu5FExHjph-R))O4IEi*1#uI7zJ3{rml<hqUzDN-*{Zvz3?%iX-I*7on?ghL9mQYP9X^$FX7!hL@S@$iZQ#FLAnfNHS;zfc-`JUz+)ASAWzz05QxYheQ(g2lJ-KYRi7Lo1uBYa^V;UMiVf_dFNC#hhU49GeOiYYO@eLfKW7FZJo>*Xev0|ugj!UpLiJ5^VZJ#le+?cMY&0g$R=h=I~3UAR7kvF@~X&gG)Pr2)K3@hFOEO(%P}aa*)7uiIH!Mib=db6il6Jg+L!5K@G-BDdrm}f6B|;TKSyoJzzklu<A`5ARy7*35)FMp+)gAOM@^lMcGqK%zE$PZd<SB;vM3G!UgL4&tvUIkkAms^_&TStkUe{fEn3xdn;_P=&>+-PyfZD)IxKb)e~ZAVVZBpHP0GZABmb!CS-%%}&znhJg49)M=(gYI_1co@7^|fCb=)n->W!atd_?JPz)r<kvB9E*GOb$QDhGJ5T_>vY(5y65umcdi4Q`A4VKo*D$NeCKj<5SeoLktewx8im!5(6jqU`fOo3oOI8^m2Xvz!8gUMC8z)Wh80oX)^vDkl>==Dmyk;yd(Qx+kAHyJtq@>U6O-Duu7nBX?)@6HAdwWJ$#{r1iTY*`moG<Q5!S)nQt+u6CWnYw2&6M)IOud}o_+3swTPWMM&YX0JU6uR<3N^m{3?Fs<7rf1p8uB>9kjrj@oiU;G$mi3}&tp^xeGww4gM_X!>pA4n!I*ZrR$v@D(0uTl6R>NfuC7j)avWWIKqHjsO&(m-?NCX-~;{T@B$;40F#9*HznCDD_Iur@M~Kb?Ag8z=4lGK4vv>>)01gM3u>`jUss?5Y)q_Npv2-BDHBNSuA-XPG{)K4utwCX53-G)^yRy-rhKI)(jQ*pyJ<WF_PezR9j98{kbA2)i@^`E&B*k#4@Q-%FrSe1qWG+$(3fVnjF2bN5&Dw4DYPauO*umjFHjH;7)p`#QEqIVN6xqeO7>dE=(I4Vh!5yk>FZ%=t4n%zAb#kILyWKPb1O+?U#Y0Q_n&YsO;jZPnYR91;|t=A2~#Q!E+X#fa{1`+?x>fPZ5E4Wjx<K{-XrH+LLx*B#8KT$mr&w^TbT6{{1TJ(0h_4lv+eV1CtxDYRe-LARi`H3P<*(w+!5{|s3H`MZ{Ti)8?W!&u<T{wwkQQJ=l$)YICdQ=y@Od9$HsZ9{N?*aQ5?Kc{vOVI2I^@pMg}eDr>8pn5lIC3FNP3A4Sho)_s=q@!cMb%F-FcYPh1W{R>X0&SkRA{x^%ppWgtp-Cmp^-;Hr^l!FQV#7zj;B;NwN}VOF?9_YAit6Q^fK?8-RfT470gD4eMDcjlXI`b1ObS_Z@5Mpy0}iQnpj1q9Xbx+>Au~vhfpWGEz>d^?51?<3&hpJsABPsZ5NKYC*d(o}vdo5;;IkJ3DZvac=8?Uki0k3{UG%pkjYHZXm<Qoa$Zc4t&sCLMOiIw--#n}W`pU2>7dkZWmB0HbZ*Ek!ELs8DF1G*cEmBY+y_H(1HV_$g#Zdg2+y?!Z7$2{_fMBSgdRdS){~=jZ6?y+X2`cyq?iPwGVo&ztCT7nFfVcDfYNJKVtC<0UL|mb|k}VkzS=kk2ex}^^E;k|Rnm)N}!GYU`&D3wa;y+ZM?pS)wg9$SIe3+_DtRa!T5uQFtXZVEe9nP=GQeU7^#KZTL`9`v?P_(xKK|LJTB|kZ6F+Cn%E4!q^URw;_0L9_B3H^Q!kFUC1S8e#9$v{y;&T>O+HVs^w#EpVr&iKJuyJV4FO@h-DHODkkIBZ_*8gM$==;x#w1(Yk~enLbb%}oaEjYJQWz06cb5xR&iR2%K}-L0}^6XqXU_Eu&4Y*(_!%|43`(h@rZj?x03Z9&v4>*05dG+VA;vl<IhpOFEO%`EeXGIh*muc40*x}|m)eycAp&$!JJ3CrqnsKs^M77+>V2%qKXZM=>@eHD;G&vscK#`YRDn8jT3qG(ISJfN@#U6}AShsGxJLm1m$6&h6+fd~jLj5+c!h6;cn3*Xg+uIhE?3>(A$1iE_1p}^@RY7*1D#)3FT%G*T@hs<0i@K!MT0E90jz1)^R3bq-bi%C)n8+F*EMY-<$k_IVE@fm0N=nVEhJI&UD^hLzOGWIXV1tb@YKN_*m^D@VB3OWU)moK{H{AI$F3qg((j4S~}1qV7-R}lcPIDA@oiIxZvrxopFXN%g^fC9M3Ij6nhIY9AkT8%1JnfhXQ3%2-r?8!we{KFjF5IB_ghgIGYjcCgJV_FyteRDx!kViUy=fx9)a!p`;kQ=X?If>H0y;<@~)w|EB9kqt|5hRrQkpUKVrqeDcSLlhlM1wgke3?KBblt?fZ^dZoF?Xbz*LGDyHJN+kbJjtaU^$c@oT<c@)#=U_@w~>jQ(6jCz-_GBy%l`Pu%FJQ38_1j@3QpX7wr*t3FMcb^YF{}f*aIJX7S5-2H20^o(&x#-VDvT{%F`Zg|5Fxw#$grr`pR8zJN?41Cel72{`Plq!>`p%UZQ`MW%z64c?QTS&;#xf2S<S!Au%fF<`tm5S4vccWTQBd-7(^$`;^OY#3?CuJTLxl^gnjb~6LRWaHqvxMR_Tqovm0M07CAd%BVbLWJC#4y_;}2|X=cy~_lIhe#E?@>=$P*}RtKTfBM*Hz_&Tj>+i;SxV%{=};oA{z4=Cr3};M>{>o1$8l3=2Oa<K#4V~r<BSCmB(2^pf?zQWp);W#u6!~SZF={Nk7ERMvKt-y2!H>RQ>4-3134w^LFlSSIB%rwo6*!3Vh2^JWnD+HLM_X2n;LjWyJ?d<9(d<jldkOMVtR$IcjCq5>4DI^FU^s1z#cj`ai+Oro2($0=<WswB2WAiDzin|6VGv$a(w3`%#V^RS4I_O14c<Zs3Gx^csnbBl@hrT|1KRK+bbe-CPaeCZq6r%#|q7w?UYJ}3v%JMsTH3bOzleCep2yofdCycJ+#qYyfK-}?8%Ew28L@&to3S@2TWsd_G@rpqM!fnz<nX4d4Gb>g|EX;P6f6Xz}-0ZQl24%#L8rVsGmg!QdoaT6|emxAo$C??97j?3QhBAulyi`5pL}~D`vKHgUsn*WksDc3o(QJ%2k<DUJ%EQf&Fm}*E>wyX1qKwL(MRA80DqVQYj8N)?9i7B9*vZMIMVbvPY^YrCF#^Kn^AVa0}Z-Bh1)hGAD|#nc-bLN7z`%WXLdt;WBn`h^PZ}p>Ugf;Rx0k9#}$fQv!?dRDPwjSMsJqV}G|XQ5*0!yW}vZtIrF^QWD>?FLC$&?o#hziQK|9!xY<8b5Opl<j%!hH+5-3t&b``LE<r!f^ME#ZNjc^UrcV!t#lv(#OoEPMUG007sI{64EGA$wI3xFH_LshqDZJgJO}~~nua4xPIhkK{BXOH(SMVeNlR@FK8P?ZREh9l(d@R%<@hD$J-IYLQ$C-bCG9b9D(ikaH~Bs5>VsK4p^Jx|Cb_C#Okv?O7uX<0Z{g#WU<4r*tS%;O831vT6IQY2&8%e@Tm)HqrN6IZBdZGyyO9@k$dD9Z^$|S54%fp6)QODzks=a^cC|g5QBZJ)_o(3Tw`K1JZ1*v_1Wh@T60x=fzI_as>~7sxgz}_Pz3)6fJZiFipv_2*f3>8cfmA9DTeOcOv;VrkJV0aw<(S>zp<%7j#;+B2y|yP+cJqr7Ns=Trb69B8O-(=TK@)X{wO^rF5)p|a8;{MBt<32M27jk)$IC#4g@`2qps;w~a4+xZ{R7^HmF5fvy6Eq?kds*d|G{N7A=0`5K*EbNLC!uM@(B{d)I)q1F=Pcy9h5t|wl)gxK9bnhlkYygPVISndBr!a9Y*`-#*uj4!T(K=b|=+TT@WuIUAwB@$MI124M!6`bevjDFv}0>u7D0vS_*3JCb`31C2x<%$RytKcfU1S6si*DeSSe_zTw%x%CBtY*xaYe8WdUT&C9Q~f~bZLt#KYI+?27<nup4WrAQOutZ3!+X;Q0fR!(Z8S%vYi)uFzADHLmTB`P-1QX|P~1yzY}LrV3$W}U+A6keJXiwh?U56gl!ui^C`cs!a$<uQW73+39U8RdxNMI(1g69&2AV$4~1H;TV93-8YF^gmQHUfMes7IX+fL#Sl<mQ9E}p|mPXOO}$<iX#jM<(>V9CL12U_|&V7ONbRH?#P7w$8OQ>%1W#dnwe?oFIn_fkhqHXMyGo`)R0#2!*=J4(SHl=JQ^${KD8Bn*%!J5*~hKl-kvmfUjW7)O*5xC`+@~Yc^1!5Ak6O8-yJmgznjb_rwSQI8Tf6RN~Vnuz9jw5XC{SWqX|w{r$~+Kg~)c7rhnJ9BOhu2=2c?$9u^R^iA;5An?1O6(xJE_QffDSpX}7sYple}lk#_0IF5~8@RmM&2e(9h*@LEBhsr{Zo*CEA#nJgjh`sHuED9!b-v+hxdkOGTTdjIT>Vdo?y&LdjT+GUrCtj-Wg>vn@pt@6wx|;GI3xQ*O&Ert+rr|z8Uhn=xe#Cs{>qTZH7v=5P2%w_sf^pVLmHx-{%>xA{Hx31E;gNSq9wKeI-}))%<yzWx6A9dQ6fqfyC2W629<1S6v2j^@T_ixb-$ZQ88V21Hi!hr-50C{l?l_TYgdy(%7CHVpcg56Jm4Z|)js~E>!O&?Y6+VGK(O^h@D0np|V-XeY@T5$Jp+lcGG=9^0GG+)09>%V`P~v}3Zdw6{^{s05i6JjKNKxzsA<2ZWj)F)mv(AV<7HM5e-?_2rTbXbYo9$y|8ldy{nfkPPB2&tb8WOOB73)z+5$p~z1WLKr$Y2gT8rXU<dRxjlukW&&wA7JSMAi*9R7b&Se30!dro}eGF+WiirLcXg#GrmUk;ER;kwP+sHFC0)0gvVcV;ygG-xP0N9dgiqQmEZZBspzU-FH-~83=6>QoFE55U`ybiLAZ}bU2d@f`5w%31LUTqM3Urc+)+?+9gyAwJGxW?1XEa?$D$k;BVdV<9!D93@&{#CV1&|8*;oAJi$Tqw?UN>p~-D;ZFxy2m}&s)r_~Y4Q#qZ29F~-}gOh@$7)&WnzYJ9OD&@f(+~FwA2|a+l%UI9y;nr;++}=Qvemv!DEw>({$^w*%c`T$!Rc#nllP^T8!tIxAZz8R4ZyVIDyUq^St%a-N8A#M+hgJC<na>_7n;*~x(x>r3$mK#wsffzl+RSEp+mPEtJbOo~9;>8~&MbjB4jTJwg}SKkvmKGvK}XvjJlX&37lGuzem`N-5}*-CPV!Qp3ipyYdF@+FaYk!hVjs#%;ZjF$y5F<GW%p^WQy(hG^+qtwlEVdHw{iFCmI)bt=>5nz%3&6Fw&P(lWO9jQ3qtWIk_1hqkAv87aA?=d5-68;IWEbPJK$1N{lOEf2`pV*9FEz#P^^lZZK)gZXJTBeX?S{~mx{Q|_nGDvC(EMiL`B?+W^<!~7w!qV1r-xgyvDH}t|UrHO3em<lnmr-tW%`toI4On(xV~iWHw2Z-}CZOO?QDiQY-7`)g+jGbGdlbA0|eNpIql@^$$K*UqNrDsv5krCK6VJfk=NYd(P5PXS(lh0f+lGoogbzjscL=32kv>R#9lwmdAD*mD2W_mNuD}rj!gAyTVROM8k41*lJqEix1cwgL>ZZy^rIP#nto@BZ%0b&85}fP*l+RcZ{8OJe~I5F8QTa#AIn=6Z$GPk?^M(NlK7UjPvwz7rbYLr^F#SW)X4d=O&?pHZ+LyI{<)%>^{KQ-9iQm9f2an6B`^S-Z3Q5wWq3_TC*5n4)o=97QhBZM5RJB-%75Wj{TcnAu;m$dx>y-+||&?k-aAe^mua6hhe$=+c#~pn4~xN3%<Oj@Xf(eRgC=NR@%`;M1c0eAj!33A2c~w_))9QvWn9?hW5&)G}jd-2$%82+f4(0AT(yTk+4CoXbvTjb&<$*7a9b=oclKq(uG5?Gtf_<ROPkW*z2hS7{;JZaO_ekO^UJ3EVCr2V(zu$hb@w$VRbeNF3vEo-ElUBt>3n&BPi&iF<g1?B^sDgi7_^}13~0}_ip%cXayr1^cI5x)}lLL>~pjYg)*?SHe0p=fodejX8Pjxp${k_!j}bZ7#A#6O0?w3z)e&p{#VGlcg@%;Fq_1`EKp&^jKsA!AZh$Go*VYowpddURK<E!=%YIsD&Gcp0hm$D@Mz>Q9Uftl)|^oHO-)~s)<W?|8KZffAvbsDJi8BgUSy6Nd30=UJNb8qLqN#hw%c6F!%7squv<;#iFHcyv=B#xc*~(y5QGebPUO!&AoTlTmd70DfVfy0>OQ=xR`P>HEqFUB$zItcL$3yoULDK88iIb@ixi8<F0)=xO@ii$U`NIpYMEyvb_FQqHvc;sN+btbo46v6d$bo7>x+J}^S4+V$%@s#X<f<@<7gS=d`p;>WBG#k4OYWV9cCeob)^j6Jf6Yvdm+uMA~bbQ*Hi<-%U_dL21$tDt3(Lw*N9HbE@4X$qO>k!?Lgzx7a9_W$Wtyo+UP54PKkH1tZJ$~a;e>S;>@?D(-=z-A-=pKAX2&<;i_c)PK7a}sBpS*935YJ`%c_$HAps&lQ#8&vl&;x^8&lL^w$G^CLef8qGdP7tf1IvYsB9x=t{#8DinS-vzLk_a_>kOT)iyNTfA8I$(H6?!5*b3(X0v}?-Y{Que2K-3DQR6QI>cGfOGd;It3gG<^3-&B=A*Sr4Wh8ps2d7Re<gG^AN<-t|Ja8#Qw#ICwc%MiB%f6Rx=#DJy(=<5R{Z#dz@B1IHilsW>28CLnF1{8$llG$eAdqA-={FmjPQJBPzfI4lUP14x%Y5H3lSN@m1sQ-tBY9(&-!w&Ic;AYLTT=Qke)-aXWreL$oMO>DT}l*YMfQ?qtZT$PWsN3MsW=>E=SBBM5MkYijWCQTxkJBYAZLFYAz@F%s7$nYWV&XKs(&_-iGU#ELkKpH>H#Cc*hfXE7V)+GMsfdMtKCGht-MW>+<BnS`a1#hE_ZJ5TP400Ia)Rmp1Hc51E}vR80oF2I-PAR3x4V-@v=dhmFn_OiX1pf4`9?@=+fE|>-bB3?LvNw@;tCt_Cvmfgf{s(*w7cC7j5n-GVV3}umFQNg7cD1-*b4?z9t3(8~b<U+|1XX&>nz7K7LDgV;Jl{5X8=HTivhm8CmXuA$>jX9}V7SFA4z=*2AZ|~-76j=4oV=`$m6!GxnXbmHfD#(Z^f`%+@G-6eurfM(C-ehBnAt1ik*Mu5+*8*C#6=M>_9@@z}ect%YH&~g)kn90``@8Lt_(Ceuk@WxqD8}S*6HR^3_Zh|GGu}}yW<+kxaUTaP$tc+D9&*QE3L-v{4d5NYjW{O45ne>KQqtx6EfXtd7s>si1%)sZBXpbF7elrgnUb#%kHUXbWEv=Xh3D>%TLx&wtd~v07?}qQ;YL7dCF(fK41MMxX6vg{&q~3}ja`_<IwuLsU7*4zGqMzGuZaSW<n^ZlguKy>ui?G6UX)PXkQHIDTNb-*{`pGjTZ9|3J1aYJeG7t$#7MDiv()^xvFv@W&3z4j@1Ax^EWFXN7RE3<fTi=b<RW<To)R3`^%O2a>W9{%rIPlYxFuQcgJDg5`it^^1McM4w|w-chKBKcYEj4jlwTStxgGBXprb(FIc?&0b7rr2Y^sIy9K{jbI`DR=2eF4=zCV4w^8!>z#Y;Uxk8>{jNj(qBSsyNVb}PgF`g@#SkoZVgOo7DRp~BQ1(D&lcfn14}eCy)LmvqG;VMHqZBO8l}Hm__eV}_<`Vaf##O&UEJ=aM&!)z;!au;h`hHt`_><r81Qg}6b{dC&*o9yrDoR1su{amPNZ5^rqv0slX`OL2%;dLQRxf-8hb`YJ=epcJlLf34%1rxd8_-urq2W5WF8yhqf$)n};uQW|==P<)jw6u-&#@o||A6bS1ia$}0lgyL?OkO`%~z7VG2Vxxe}_|1DTGqd8NvMA4xSq@OKh9d*|_9O)X5La3_hDFT2ca~@5kKTn6U0>yOACzs?L^T=}m=!1QzHH;jLXLf`4&S+(F)&2`h3tiw3!i`a23NrC5Qa()<1mQ<{Y*X6(=+e{on4$n5)b~MQuEe3F|r(CHf;+-SzPFaZkq<A!~es(<3U!Wv0ABBvx_!-c0WMKuHiv1tRQW#R7BZ<w8a4OF4_+|>HEh3#sEVg!*{O8)Yzc?M4@*E#!i%;A$oAJY-eLgcMF%Cx#{_!9pt1XISmYObNP4p<Ww?$ED7`rqKHC)7d2a|HPp%HOa;?}I(!b)>WBKV95tdszNf%4twf9ptW<=x+L}co#giw2L82&HEr>SQNKDi+l*Y2AFcKAUsZ1Lgw7aBtafWlVU!`=|y=-BA#*fGfAoLq#LJ}4DPFPh6XtXz+O&W5Gybu!B*7<$YvI35t3o@4CqL`~B+BW)=5oJCNh~JKa_>(SR`I_Sa=nB!I=v1ha98mQvjh|#4M7){2SUcdyi<e?hP#$*Y$okm@N*n=FP9&5N>($wCaJfAeDWZjWp+;57T*)*+%3PjDju<{3Soq+pu-Ayqb;#4w3xF1iq)BFGS;;i5)I<M;EL5+w*M5{I9Rt0_U7FVzVVp&v=7Cin8{^o10OdK}gwyd3T*(@*k~3hhB3r_PQ5G+}VR7^5Nj@xxTMzL?a*NWyYwZWHs%pHY1=KjcFu*OQom`w@zml?;5f>xr#i+3{N9r~fNpqa1i=rCb^?^qW+%DEqJsT(>{v2h~eKpHZ3v|yaZyF<Px#E(;E~c|U6BS0Vg1f{9FE{1$h+x$Pgg@!ORvTVD)AwLKm;ABmw?OX4)gR;I<#QIvKZd0vFzFvux=n9Sn6<)65zega8#0$J9rfsD2`-JTyvay5L14cK_yK^Js>U%4f7YzogM?*oMn@f_PON@S87r8FqTyC}sj0-N0$5?8*}|dO!3=%aeNV?z^@~_ZxUw3w%-m^;ht#25x>$A|4@@y-f@ez8XZ`IB#AVT${a@`?<nV9Nho@!J1iCQ)BN!=EO~d|$?bcZy@imHhXVAuTmf-0&1k4gc%IHz1!VmW>rUBi`<K&P8R=`LI?MUkYZS{c(0KtpdVnMy)(B*>1@zxlCo;iRVl*JIY^+Ige!)xJ!rc9-=7I9!-;&K#O!@|)9!I4n0KVt~TC`^OmMmB0yU4Y?IHES~Wjs${oe>X@Ok&lEvH<dR8N7EFT@3VRX4IaYc8rq|jHPJ8-#Nlydn(D;7yyJD<0k=}f<%2tl4lTvu`?ORJ88vW4Y&*vf3dp9!P=%RG7LH!=j9#K0GPSnO_nPh@B=ZEpYH}vfNRW)5!4nk00FZvtRmJ{h2mOs<tdf;4Z)$(-%&vD(8(?n_kRH$y!9G*>xWJw`UFZzFi)XO~0@88FGSZVB&y+-taKmv<0CJU`a9BWbHv^4KH=-mUBZs}I9}my~0pJv5aduB~+9xO`N=#~NS;q2HO-1J2cxN105<bcXx9o|a0gv;}WoSvd)LWdeuia`i#vl31`~?kR5NlFrxtRty)lkT>-M)DUlRhwqiiKUB>ZOV*DY}Glp@MP8VjLK_Q{N@L5O@G&D`A-fvAMDu>qDE47<ZTr97;>Q<HOzfYQ#}9sH)S?S3UDYTQFEPi<T-4MP}w`Zvn{3H<jm(W1H0=+?P^)pr?C#sWR>O2eaJhSVKt9R@7K}-w7!s=B`*1NUjVE`3_B%s|Jl2h<Pp~dKRkiEv&+^L^;0MuMPWKfA_U_pj)qDvWT+NZC_*{V@lG1>&sa02khV@wZ8Q(#mZmX`QX%CY>^Gn`A2rakSqw3WJYhn!0N-XKkT1DNwG`zx@-RX$d#}lA{z2-Z6-IlVZt4kgUHeM2^>yeA=Mkfo9#9yLO8+)Z!+^XCJI=$>U=7bH;2V>pjK!igc>(7%ac{q7-yR8_V!Jf2M;ic??l)Oi&@d-(sH*p5P3zT<BcrAvKoDhx#ra$X}T!W8B6i|l?E4Ow@qo=jc&@i%O*fU$l2S0=(|jpsN|Y4_^TpE0D+}<{<{P9b0Cii)=Bq~3~@(t7hr7yH7nS?mtQ_Ll&*042r}ixrY_Xu!(=Y&Tr+%guzVaN$bhDfnbH{;9Q1q>`)G!56LHwE;5NjWNvLWg^`8c=%~qC-WdOopL-xCQ>I05>e&F5TS${M{fU_CDEe<rk1lFA1xN&7Ow*A0@<ea}%=8Tz6HF^2oSUwKzu>M~n(;02nY^x-v;o8-f+TvNmpVCKZ_jL#(x|UL#4xTGygp-r5T#y5l-vPShKqWaai6}XcBn%7;48VY>7q(ek%}Mpa9@O4__C^=g7tLw0f3VhC1Hb^u%*@P`{g+5WcJQDZ4DwPrK>|nuRRR+r8X~TjYbS2Ix`IdxE{yKsvCQRbqI)dWWJEOa(GI&X@X8A*u%T^QjkH#AwqalMhIfk=^J`RL(zT^(ajb1aCRC~-n#qQ2zMfoLDO9&EPo1hq^}#HnMB~}4;)NC!SY6YRi%g;_+ZsO<ZSPD!a~%}213Mz96ci9sb{KZpb(jSV3=9l~Pz+A4uJY|vCjGVQWH_2kRNhR7#{VcFU=L_;WCIv1JP(Bh5Elx-f(RHK@DNEULt+E7HX%$#m4QQs50PFojh@8i!!;M^!IBpS0yArz^?~YGEI5(-a8gEdACdKuEJPY7W1*8lq0Phx#N{Jlc%F`q0-gx$;zNcd0v1?6eDIJwGLV-yOo+hXQ2>Jm=Brd5JfNWtU;w#X681ic0SFf6Xjx!F1LOIS@od;&X(=~iHVf}ozQZA69Xe<{8XPj37ovI%J|fV_Sp0BMDROD>f%AF~ebG<bUH$a(7x5OV`?BX-iObhN&mD2C!~W~VrGI>ye!Kpwb<O#3)1Tc}DrVxPdh^m|{5$+k_l5bm?0IXK|6+eWcgD4An2VjN%kS#g`Ahp(Cu(A^L*?hywz`<<j@O^={_B{{&DWl~SbwQ&^J$_Z=i%yKyvvC1i<yXjd6$>2?aZkw)zc3d@z52S71uWB@vi;NmHeJ7+ZTGG?_TQnKdWPQGA8%wCF{SkCpNMt-rXT)_NyZ@CZn(A-dvyD6);3_K?4K?q3D{t`VPWUM6R~#t#0IdAUs@AIy=8}r<zVk7ki^beUWc58_)8()3b2P8*lZR1=I?=Dbx`qdcBCxHNE5a)2v>M2jN&U?d5=uODVuCM&`siK!dpkV#bc~VswR<mxXM5r`ncMuIeTtd-7}?`}}o=V^cy09}5-_B&9N$B)m&{6CN+PHaV5D?YC-`san}%s%77fTgh%tgeVc}b*c*vwTp|z2ks5Y<HPPQ&x8G{fT4g|cAK9aZ&I0{WL+nD-T>l20}yHHU7jQ6yk<Xz*l3W??f}?m4lUuebH9=FRa0?1qoJy0Sl67BxD<`Q^49CALy|}(*xXVgo#^Cv`7qg1<4B*x2J4SjiVwBeE-UB3u6V^s=CaYLF6kKc<yH|-wU&3k?<)EBxc9Fqkse00BrHJ=4pd9W!J$uii$h7h#MbqVZEGbDmfn5*PoH)+>ytB0`pVCVwel!57+lya*2m*L?`?HV)hB+L2pyYqFpJS}9t#|;x|_z&#P|KzdPiSq-;~p$#N^AvUY;5dGb=CtV>BREAug)pZk`To8!Vj<y8uZTX2ECT`QU+fd7VdO#Ck4DL7)NRv9O>>w(&R=7w2qjG|$Gw1Yh9AW0#8pSm6Ui5pj7sb<fhhM1U-agsO26xH~6efwdqzv3O~bVHWXyx{KMj{XA#@F)#_0l<V@C&9LP7V+Pk~zCpZbi;NU-sX3ui4G%mEJeS?a>suOSl<V`-F58VZx1`RiF*;6hyOx;MErdwS+jy2V2M)}`<C%~&F!~ta;qe5GQA7K@AcdTwl-*xou{tM~qQk-o2t@n0KR+pQNsrM4O20n}<PzJ3rsm(|DkjgS?ZU9SRi)?5#la1nuw1o=DiaZH)pqq#WOycoBoOf_k?>C<KX#efI63~~uWnRHH{Vi)U|VWBVk%W%U7wb1Fq(!-<^4q~J(F+3$@l<&ZeL_-w2P`3<!Y2DMI{=k@wBjH7)>dnOfuMHB$811;uLCvpu~XWRkA(|q(TWHC82#)tEks704aB&#6+W^e5X#b&0w&!tym=_b%0izA=b!WvJ<B)loNhvBMB5y7PCKo<y+DV`Y0g@Qy^yOQ!BkH`>xTyHv~l-=_(z~CZmbiuUvLaZ@q>$?GrWQ`&(DdH8uJ!HW{pa?&LH6IgaVBjNI!PX0fHW=lrMQD@1m6jR(u{r!2isKI-g<I&iRPq(oasAHC<&6BdeZCOKy$r9SAsuJX5cFQPgFiGzv?C4!`)K}7_JLV*wg0t89~NreOm5EvA|Kq5f}0ze=TWkLl52?S_>2M;0#5fuy~7!Uz6fP)GMR51a9z=R435Fi935Q73B96*s&Kobcz0R;{s96)&RAR<5lX+TjAB#;0iAV@_72n3->&|jt9%D>%_S<RxRs!%Dju{c@r+b&nQ^*Q$$jXSr?c0F^xb=_u_NQ*i3I(pZj1KCD?IOv1!tiD@Iyzch&*O;3R{REMnv*aXs*EOD}y_l(d(Zl1h<&xhs59@p2f}UKJcSnw^zn3xIA@h#n^PzOLyI}|zNJ@G^@uM|zV)une7DxsS3>sEGs;^ty!?cJ>HR*9u#906*9EuJW`;ge+j|K@zSLJR_Q0RrLA6?g#-{N*-;h<zpbjMn`l{&jV`eNcv<{Oy3WL!*)^elYI5wBLW#k9%yUHNc!ulb0yqiP-VE9UEQ*gfN^Y>tSXHEW;!7a=BI$eeZ({X{9saT(gxJ^fx0W(BiRJ*s-$#?(yRSJp&lEE_w?)Ww8&>W1^{G;Pl{IR;}IKB%|*ye;9%hM`;UI#+tvYn`;g^zkJJqxaa{8;1=J+uW>Lxxc2=R_9=D`_#Ep*DgpWy`8S>cv{H1%iHczq!aGf@Y6_pt-rY6hijVApJyA5jlDc_emB>Sa9pDzV$w(jZFPth{7lpB;}gLr^nMES?j+vO56vo=UTZGvX)o@sc4~td7Q$lw9zo*sQy11*Q$yy|rHkr5IWW~?4+me`_NBVeoT5AGg1Ugrg619wAP$AoKm!Y|UwvKb<%ZJrcB042YfoxD)th)MkOzb5fDu_eOXXN7Fu!gBCDO9HW)E$TotNc~GcnlLbu-U0sb8jMSy;Yzkz9QpnFSUHKpsFO5I})UBt%&AJ{PKI;USXLRPlXqR7AzfX+lZC3MOM8=B6`3s0snaE3TB}w8qBq^dc7M0HxdAvvkZ;q%t^X9$^=8nvBSU2_-DH9>aYs1LDpC@4^Cr0-goWLt)8FoY@yr^$IWVUhGjtB2j2X4t-M`q5F##XC*0&3<Z==s6=%tm9Z-jBtZxBKmZsTl*!})c`zIh12v8x1R_cmi;pA3U?tBrGz>B1h%p2M0ssII01yBoYyeju^<g7Ln>x8JQM6b5>2gHy=>t>9DvPXKIW0CaKB>EMA2ssa7+2@vMtgOp)HjKlulz3zZEiDZ8efkU;z`VNCBWYtf&t9J^<;I73ovMkfc^<$b^_l+bm#Da%H|uLctKo4&rPf{(F7B(ee}$;o~ZD~lNobrbtKMn#yz`vKYb`}y0v_|Ld@G-WcfZN-J~Mu?fm^Aa%PCTz~|p?|ALetyGcMvS`7ic->dXnJ&F~*0Ho-{0yi>Hr`M)xiJ1$7gT_>HBn-VUF+W-+?6Qxfke6<y#xx^+I)#bXq)gU$&dsJCzJ?x+cM4PMSdhB`7rpN1mE;^{EbjxP@EW3B$t;4!UxP^osHyX&cC<_wHhhoID3r_rg-p)P_PiX1NFAFFbU0sO<r8|fRHmk_LW1*Djp9W$`dR`lYF@8WWk`X@UA?I@$SlI5znTyx1)Q=prC><k)p12CuHCzoz(wSTsMMWN<(>+S@uZg{r%K%a(GDz1k<D&?{|{G$v>c8vbqMmO`dVWyo_RTFqi*5y&|SPHvJ#z^Nj<5fW`NBE=97OJp_y!o%B57nv7WMvbHWJxirjA>rY_O3pJ_)KYp4I906nl8w+?t?kKg4}l&}sYsRC3IfxrkToMN{*0JKZAfo@bLJwkR$4<2nTe83Y_*novddBuJDXEpJ@Bx-9Ta5pDS?{RTzL#Pb!n1w8z9`w}7-l%~+D(GLnbJfrYq{$2^!3((v@6UUz_cYSVWcBs7J~DqocNcpHYPU-Wr=aJlvz?$UzrQ|3cFI;^iY4+Du(X?6vT(TcQKgM-RDUlin@oWZ5f*lAPX6_U{ZAO_nmQm&i^1a!PdMa<RRsXtz_&+nRrjz&+hskJ?l)dMb@NDRX$VJUiRckE_T;i6!pa@J@&ETzir$Hsxl{gVI5<wbWl3e^26dooZYSC8TqhV(17VAM&HEB3V3daipnbU5rDW)}-#33FcY7FOC~A#yOFuILMC(iJUm~PLVmC2Y1_HDh74|o5=9B!IAxkk5vm1)TP@kUiLP5||$(3Sg!5K8kkPpzSnjHQ&Sfgsk3E;-fT~Gm4nJvoy7X#ClD>*08pQDL^tVGrLL~X1>EabR5DnOknMU6QM_;6>rlGwBp53I?&(6_<PNA!Jj)T@#9d%+h1?z#BUcOKYaL3k*RoDB^6rW#u3+E&BI9)6qhqV=5y66(?nV*L$m0jZiLh-ZFjDisb#PNoo@DWz?jj9{czfP@#MV2{N(_i-yz_;m8gm{QK53TGJ8S-{}w#MF@hCPjdw_t+-MgtB#DcJGwtdkz>T?p&~{HB(8LQF`Bn&UnDKIpmXq;g&tsCg&4GJCwr<vLi6K+80+7-T*c4SN%q9BNJO&8%-hJL%IiUsl1NujE<D%!Gpwb|Joa~_@AV(b_-kJCo7n7S=ytGsdxChCOr4mi;Y}#9t$|BYu%gd;j9lSMvC$tXt+1YKrK1b7KSZnIN1H@$8ubJk9p|$iAh}F?~RmD9MG5!N<~Ck5;S7>++rdjTd{k|m^*TgESmEGT8D1q^D2baE}`C0Hc65`;}KYpr&B3Nz^eBf((wyhay*@m<?AOMT!qrVngt;9c^L5k=#FZsMDBqKb-}W^<`@}T5lKL(3$|5u+rJ(N1iLjU7Yu#93XS$3$aUHo4q~?21j3p7lk5POky(%t1&l;UMOou42a?nGvX^n(QENX}UuOIz;NC^gz_KFw_!f~XJgtR<J&bnbSV4PJ66TCVsNvtXhoAPnWfDd<jXImT`B!>Cdlu8_jGyesxS+^{Xx%G|Hj);Q5816S`V@A8{uPx9k_SZ4K7ia}d*k;332}62$N1?i;q3?6xi^T3y&bZ2hSbO>S!xxPjWM~Cojb3UQPF_p!r#2?)#(d~w8|sGj|$i@^QL45ZlZ|bsaC*NpdrCS!H_88Q5JKnLWRoNP3Pk8>ttgeDy5e<q#*8{=1Dh<vd6z!jRO7nt-&5^hT9%BzD;-achlO(=P4m=JaMQJv^hqWMlOgdcT-73ZNM|1pO>!=RtFv=w$iQF%dKL7gT}CkWlz0|jvp-Ab(2ASIK8+J4L+oXX_625wB<4vR>u066=?TM<@(Yoftg%A$9c}ucvowRG}R*XjE%41%*%+7_9MiQ;9%G6_fo2hu65NFKkF}}KDL}N@s=&3PS5v}F=b{1VFY@$4FqHEOipI@1lH6H+6$ApAmN;lCE>sW(iSQv4Q|J}l4T?4Q7+r$p*-n3-T*fZu>(6pcucCDlXz<hu?B>~?)C}oM=F~0ONVG0LIqFmU+x}2u}fzasU$jOhGa@d1+d0c$f_MyV9U+dKBB`X@}5__@A$_fUh<;?_xbiT8BiRV^`4L4c=HalWP7Bn$k@ugi^$I2+HuU}MN#{b<B?_^)meJT9QyS7!yBM@P0-U#1WUeIK>$)m?GJs+%88$Cxh7f=vgv`drtva(I$aIY#Au*N`ez>b0$yK>$tHNSWHlF>hq_;~(^qW8oVLDL8gTz30~Qiq3}tm?*?el1(Sl!9^vm0c=x{^<vjr(&w@7oC%EniejqLfmWp?wp(!I2)7U#Hh*c|^F*O8nqR0Wb>{s<rVD1e%horJi&hMOfHtyQT>&O&eMqs_M%IuAsE#V)k7-a$@XwA|gO+eEyysaxA-V8rzNqgdy9>HG`@9j#9J@T<MWv4`<MFayk?@4L1`t|tx<2Vg@nSNRV&sgIsNyjn*^`ysTCLazhcKus_hye(wWYNdUujg~mE*mZ_23Ip!k7zUcukp%{^6r|_{``jpWpin|5TIri|9x+k0X2~{P*x9)X$Dav?UbQ%lerjS2IZKHw9eV%zhqL0lNEDq*|HWY`QE-c(=X-X-G=KPTsf^pau^JL=UZv~P;i7RAf;>WjIZ1`vrkAkk>XaN5qKT@RN8idCWREe((VGD~;WB+NS@BDKm{jHXkP1m=nb5>S>SIm2L_TLk_Jm_>dxIqLk)|^!Vh|VBvjq0#o20di-?4^O^(n((Eh9BZgQNg!-%A9Wi@lV2CCv_qhk!az2T6(X5dnY`D%0Gfb}zFmZv_xljkqU6MZ8xM?&y)rv?>(A&{UJUAc%3mC6H2k?IkD>Bs^~=oWI)L?1sJFoj;li(i4B7PH;1*I$ywkIS<;8ka-3xP4BasXqteK5!>pb0iz3fqxQ+3n!yVg6cxi#Bgjor5hzxy@+^$9iM@Z_EFjcDV8CFVRfX{{y;L<K-P<f*Yy(?u8z;v&8Uwqt@RT#Gnbs85VaSC%FI398V-}i^m&CL9`v`d}zkGCl4;1;DP&K@3_utpQ&>Qo*NDl~D61k^p0B}=K<WcOuCqXM|?U2+Ws~A52R$g)}YNT*n`&)Qwggw}cE!><B0?kN`5BY-2V?o#3QYsAf30U{A#ARoKvXU4&_m9&z+(5Sk$OJC~^^Bl^OthYoNHltT`kCbj7JwS4=`mT@k+aec$&nnx2+`?i<4n5+ZiTDSd}|F2v+q&b2rkK_;qwOrn(AB;G4GbJQ=}b+K7qjZnMzKReXn%Iig!#UL(G;PO;PO}JMleL@kL$LP{~wQdbzF8=}*qgeR6EDd?oHc*qkhjG%k=dW^f7)`w>GwN6M)bk{3o|4duI{x}|OA&@#L~2GC&r6lu1yDCBfK={Cy3hsf?8GL)igf^a-}gPX1=QXYn45-vA)N8YxH;l0wL7baVm5bN3{L_mhgG`0p<-EMGfE;l{SZ(KwEDADOeJK*&DvRS->vXkW^A!MyGlVT$bgvZAM6%lrSS71(AEbwyx+Y1E$sDZH5pSJ#!Jb-HpgI1oy-{6H4jJ<?hnRdxaa(#;z3Ck*o`PXA`Jx>r<1K>IC**4iNE6TbxV4Y$)#5EPLhB;YaBd?*6GKWcNUIg_R2+x=`n>1+U11B#;ydSO_bF|An89v6W>I+LVwuhqgkn;>4K0K%sD1me|2SjO-!e|k|%!a&?=HRLo@hPA%+@V{@y=JPB0Y>Mtqx9ig+t>qUv#(W~y{udaf=;C(K+y45)h`X(X7|O}sCQ&ezMFe*{=Yg*-rS+jX&a2Rp#1&8ul#iVs8&$RZPylTm&h2a=G~G@k1HM@0*95Emx?21z%TKZtDkvnawUweK|}+G)@Gh^ZDQ&lv8(q8CS3(cDTaHcf{KW)ZH>t~YVlJUtuvnvn^l_pRH^61SA9A!cO%sA$~q(YVh`D5_vn9>J4RfpGuwa(rYiI=AN|wqSe)xuekD)mAOjs?COu>PHlgVKS#o>__yP}(zbChNT7BbI-kEco?YA6i%BvW_J-paQg^p`-{U(?%WJ<?L1To$0J?zgG`TvqmxH)is+X}dc-{>&Fqq12^I}Y_lPi5oKGta_*=5a-s>JAw$ibmEDs^{pJ1%bu%x0v!1sK<h~E4BnJxDHA>fOlwUm*{l*DTCcWspjCgFA86d5gM8=<l39y?TTH_@AFksa#qfz_ciO1G&}d-NaqT{Qo<d#h7d_ep^_RMmCdPk51TE!S@zz+Va95+hT=|*v0G#YZXIIbi7ZW2J%A^754aDE)0iibb)?xAx}8CI);1jGr7@^D=!32*`u3_G%<3?2{vtxQVrFNx6)^z?rpyIX|9Mx{Qi>NW1mlX)xBmzW<Y>92tamH~JixM07rD1kF&kRGhYCTfz|#xU>3Zh<tfKhVfCL}?)i3?v1Lf-a;U*gg77jg#73#$?DSu|nI2p?-;zYbyY%D@<CC_0-+%VGioMIFTi^uD+0CMyKCxI0w%(2NAsztRVskvw`=>tph$B|G6f)N3MkFiF$CPHGhu{BQe-2cnwyHXD5ZPYTtG7i!-I<dDIAzx`AtVcJNs%exL78ER`0YbU4a{!Qyi=NTcq$t!(fsIB^sJ+<M4sqRy(-pGEQIauyi!1IMtoH1I`*O^gwazR|15M+L)}DnDHJJNrb{yI{el$9UAD;X^cy}}Rm=n}MO3r0dkave1`^Ytpm$iDJ0)uf9$vwN~b#S=@k8v^yaASC6t?lc@R{?BTT=gn^|3F~%+mOsfS6GG++X#;U+5$hb+X3&PZ(*r-Gndz}lyJS5(o3na@xBpz!kzKgGQeSp5fHAu29r+WuiO-oWuU76!{xhEXxEf!I=x$v7FTx!r1ZnHaR<$Fh>?mT5)x?5usj)XA(7Z2nHSaH&F&bDPi~Y&xv|_wtcP}iGJRyoJ?QWiy1zVQHNUH~F+Sv30i%6GL>Ce~8N$O=tb(Akq><Cu$Nk2@0QrW|i9$=1q+)Ls*Na&|{>C|BKH7GEw1SX$zd*I&u)r6zgXt*&o28fXok+u`qgc&nzGFhjJU(4>4h0$F_)f$KR@dFls6$AHh+m}c+XiTfM4wGvCnvg^;suAuk2k2-kwX+t_Y#X3V1o@yQgrl~sGIvBnGP93LDZM3zuGGgPyGn9m6U)B5mhBQg)Vyu1TbAxPPd#5I>!y-?(TNEHnxckO30cgb{U}R_*(X6N4wDxFsu0tqYdaSovbJIOFRzQ6{r!ebxqEjGbKSw6QXpo)nz2!fDXHGBVq#rRM>JawUaMnrDeu`j!pq7%?K+diikg5za72`aez0x;SkE0gg%zRy&(yI2kHyjw3^Tg5=l2N95|fP{))EbO=>`r>9br{U9Ds5>o4~J<yOldAGPh~fLXLB^i!BYp$&iRiEk{izw@59PlH<!`YY*I0&kMrVAP4k`W4`4>)TxoKv|Z9gk(p}hBr^i8?lP^G_{66&*!4<Cl{(r2=n*eRhuUNE@kUI3QfGMO*j*=<<9khwI<yo!Jv}>v0v<R`cvP}ly<<NnS%5-7!AmA2iA9W@LfGQ5BLQKFoL#evF^t1>Op3<hc#2^^~<6c$^(o=Is3o=NUHiUnd3fe{Au4w4w=9m@H%ccCujyAUa*wcJYhXBu{#mtkwUcfWWeV`9;6o1jNqTbrL?&<pmL=R0YGC`)clw-$@90c)AP~7Xc*nzDHC{&%tz9ieNL)%=QJECGGsAMM2_k^so12>Dh{D~F=Hzf*vGU{gytYyt@s7?aW8qz9~DKrRYf9ON5{}A)397C*rz-9Z{z;9NiCj!RT5Gc)GKvlZsNAvEkn<#CkS+JF^Sv}32D(X&;01$ksWi}2|J9i^M*ZO@<SBUO%RHLO)k9*Cw`%WJWjDGn}JD;f}{x{EYAk*5JPFF@a$08$s;`Z0sgh3<`X>XDnZixUsu0!^9Kn)#v^jAFBrsYa9OIo>R-KS%n3=<G8Q;*545c*VJ;AGZf=L2=|p}e$D=Sxvz$0Z&2a=&ujE5iEOb2y;K+XzQ61-+2civma3CBIPQ+*+HqSBYP{#tNS3VoDGLE^%>bTFOs>vS?MCPD`=K|c3v^H#_Fl^v;3ldJt_TdE3v3N;Ydd`-Z=RW*@MVd-M%;_=tKgbmhAmZJYlvGa_DZ{4uvNqOU$EdZZG`oMl?{CdS_-q3%Ih&VngK1o`?mFuC9{ym)%Ego#L&@%W=T=3muk`gE*G@a!wJ66bN-<+&1H~BBrSb5xpJ$VV6I@)sbRbD|Fy^*M&PDC_&xPSgmV~nBH9=;QzE>$1QOSKtm16df1$(_l+X29;TDO)zd7HH;c11;)h{X2P%mIh^GQEX@#Si*?{{lqyUeMWb8PAB37@C&{CY3TxCuSu>e<Q(1K+`(KcP+<6b7cv-KX2hw!a7Ei_ztixz+)(Aja=Crz+0iU5#eyKNSR=%J*!w%NzRzQ5j8Y7+GU#%eQqkDP{&4PfKE8#Y123oCRg1w7wqnImb*|gWzStX91{Gya3h?v4w6!$Vfo<rl)`xm=b8K~WJtafB(VF^gLmO>aOBU#2XD?y=^k#h<)}k=z|SoeqW4_t(P+fs3pym!@x|%xyvjy6Re~SgF)HwZPW&h*De`xvw6+WX6+`MRZ1}PsV^ct#G)(3aMXQ!2t4*_2S6mESxD~bT_Ef9e2X@QI3w;f=ysTf~bf(-4T#rSz%_!HBJgW3f)8X;VfqDizP#mUAT>*}ys<m;fH{dM%!r$w=gf~@2R@SukP%YYNyHU}?vZXa?`!(!|M)Ry~@K%Nqy(5cbV~LC_@vFAZ8OMr#1wRI^9`b3;6eNGa5OtCjVY$gATQLR1DQ_+R-iWMqE1VGTRRLr|D*$m-s6+q>Iidm(ryzaQEfNzAE^>ZKD<!;l$I=TKXA1QJJn0`m6n_BhV=y_IW$g#RxPl{H25}a;umK7q0#gaw*HbxfNzD`3Ku4eLdZ7wT);H4Dy}D|fe<jfi;U~bNoV1_h47(Gi5?gmUkMI^yCG_3lwwCDL^E`=hTVjDRj7$8Cd|QMA0P>MvK?-P{GCvC7AdpfL6`{5v?akiymr#wWV^k|coqzKpOiwB9mM2kn73f#GkwXg^!+gXrNf|z44fQIcx)%!J&8dRJ<o<Xy4m*<N28=-HTrOtK>0AK088+mq;=|H}Mw4bV4VQB9#&Zhlv(;4!bF#v9(!hnrR3ztIpL0fSpOVvY)rc7PB@DV;oGvb_px*3eSI)S$EOap`+_4F->c(#EdYO*Dfjo2pRz*QAevijO^jNBr%6T*5tU=*WXdMNuqnbLiGTqdVUCB<2=RX`xS&+2Q*G=;;^=mEp+3ngSreb6bmm@4irKu)5SsrUTAyD{kU~iy!fe8^a41Rj|CCxyXv*;T{C_hAW3xVDx7&(o$J2f2LtTBD_Tw6gVex6sOOIonG#Njqe8OTmAfYwQk;f&C#621+xR_Hm)FUk4Q$o+(Yqunx41hCb~tnu!`a)-8EberyGl;F{NzEzH6|2kwiIgU5LT&1WF4F+zx2q%v-mj{D@MX`B>(iBaju5fGA$ZJ>WqGh2;;)AYeZS9d_`Gd?U0whfk3}>X2v<=1mh%uc&weOb!XmKin=qDb#a#vJ%8Ii(jc<J><q}6sKk}J!^X-2H7eRKURZ0-L3t{Gp@m~SAu{lhn;P<pX>K<vXSt4N>MW*@o?E0lRC2>M(f56oH@vl>64$mcWpiw-Rjw-HlX4<|AS&wY#Fn>q0e)@C?>`)o;N1?qv$NJM9%=}45!UM{+u6EQL+t&r~cRiLL)%r(9Bnscdo=^g_-QB*wa1y{?&Y6?rJ!q-N<0%u)^Y79Ar93dNeD*`m^66+=b>es_;FNI@WVsA3<^?_nvi{Fej8zi(S!2%w(^jQTR%1;<639`_$v+(#~PJp7(U&{}r4mD^zCj*X!`#Z@n^j-G^(mfBKg8T3sJ`%4(NIXxogZvAz->OozZEN|#x`aIqV6g*{5wavE!YNOhov>P+#?Qsr3}=99mh%aRyx9Of)u@f6PAGHMfsEjvw6V7Q`?>L&XEQG`h4JW;Ze)0Kh{zp{^*E<{TLqfzg}}fgfpr*DaM|09dU6h6!YZl#J;Ul%3C-R>Tsth5DfPj<P(F3N<G{Uu8;6nh`y)0E(fboy<Q&Fzes|f}WRSp}%sm4_X)cIDjy14=BJL&yrlz};FtosWvqCDAbb_KZ73g3z)uOq;1cDOb2ZAMa_1fUc4)H+T@`c$8Ty-Y-P}%ElJ~vl%WW#lZM)oamRvQ7lZKkA8(-^~5CaD+hXIy9o@#m_-02$Bgn7FU{_7&f9d$q;S^MSwuC}3&pZLAH5Y7a?b9>l<gei2h5IOdVPGwv?`Cs838EL>!}o9bSOUHcw=nW!2eldDz>>U8kkz!j<!-YLLOhJ1!FGC{^rDvySCGjj`;X*Spo0`w$`?q+_?RgBz8@Q@imy1~O2LrR*;M2EyLm2Dr}Oj{9AW*g0ZyE5Lv5d(*#4sSszf8P>U9Vw3C&#`(~D$p3HXTmdR6cTAjc<w-iaW%Ld;u<-@#I$^lqwERVA=Q>s(_r>EpLV{YVF|-I3Xh-CdUaO|SbTs5^*|iujS_~QhKKGZl6E?%Rc*QUs<<GJv>g(|I9h3{Xoxr_J61`cuyZhA`Ni*?@FQ-eDkOvMQDKyoL~xx&Y9z$!#hOcXxsGdrFQS6zj1#Z+|70RPzJ0Wc6Nk&yJt0KRip2+KY_ax9Q_?IZ_socTx%5aF>cNT%0top6VCV2J@6)*{+`&f~L7b37uUg_}oWsJqGr0Y@lBFm)tD?Q%rpu)HRaCi|+9@bVfQjHYk%IJ`ra~3>A9pYJ>rY#2e<gc<;CTAK+iyZ>%YGn_%Ph&K0`wTcm-0Zpkhgbho%loagn+!hw6O5yRl5AV^=+aM8Wz6=Q9_yMYF{KHv2f1uxie4|fV@-HE~LDPA=SKZhSeU<97`;20Z{c4NtOi+31xdx^Rw)Z2J&tUlZ@cU84lx0IKTzo=L^RKA_B*66W`=p#hX&D-0-}vgE~x);yY|H$Cl)TW85fO^DN!<ICsBZgF_aYc+UxZpI<z=CLj5)TEDi3%>*(7c}N~6yO<zkwx(W<3`tuZv%w}^vynrzi7;WcgUE%?R)a~xD3LL33`S;t*6q_=_mZ*ES^o`fOkVWZmy7r?vvvZO6quhSsNEU%lb+)^=|k*hB=z_0YV8Xa4ee#Ovecyl@;jjHVC|Y=%Wo82EL#H_LFQ5Sj(e0-BEZ23JyI>EzX03&20H|7-8ak0EP3)}VWEOsqQQ$0o!Ko`dQIb`aZqnANpZ2q#x@emb}E9lqXZ?&#G^!JP*?Gr$p0_T@K@M>ge8dTv$vE;D}#IGMr^pU_$4Yi!P8rZ(yMQZ)tw(%_KhrtR%@ep*ExBscTLq7NN^a_TJ6<mw%3Dtb9Q)8#KTLS&M6a0z!=Ne4A0>x4B{-W-;#Jw4Qh$VBi2sSM2||UKlU$nb;+_$SHqE)J^Qr1vMmUUR0+ZcClXZ-=uXVnr9wAFa9;jY5eTwdzzKr>rS>zje@eSIxElt$jvI@^{Z#GvI)aR<-k0F)=%?!viEK0vvv@DIb*6aMDpA@j=1oRGH5*>TT@uT3emlH3_QSS!ADKp0llL^|On2uwT)ss}x3E>5nB9?wvyn(3TRl#7YW1_Y%vT~CrL4#m|Bif)7Oe)w>Z5**qMbvO<SgZum3O)*_$nFLI+#e-^gjfQdt$Zs-ELiJFA?6IWB~32OYA_{M>SSnS6uDi<P9tC-Y$M>^A!wtKR<FKBj~Cg;_|Y7Qm<s!Kopm97fs?y$3t)@4um}qI(`Jw@Gy0R1wqn5)#-rf<OC$jv##Nqkk=7^Uvqqgp?KChfThUs(03RE3_)B0Oy}S@eQE$ns40(vR;F|(+o|#7ko4JGd4h9JM0G63HGfk50ZOR%2r)ohPWm8_r-<`&82c`NsHi@Gu=LMp;;!9q68Hco1|at#2h_m-pFPO~Ajx73Jg4uCaWsJ7D|+2<Ca~Vr^#4~`Lth7ra8j1C#Z#@QpUzxAgwUZP?z;nWOje(==`l2o51V#X^mkDX&RMtW<&+@4IJ<)G$FtWf1|_RWCidY-_2+j4R)Wqyvexq1rho(Venf>ReS7HKf9(~*zIypPy?gBiiE!6M0`Wtc>vbE!jV*v#-;>_*pts+^h>d$UHzY;Up>q<nHVSba1sX->ALqHv#4^?i>Qparb8}vE-dMA*r4`{AFxOE$VOoZ#9pE{Jn{iu7H4V@xyj;@`^`)wHV+t?L;F?*Pn%ofQmUqDfvHe{6`6D>0$tHz?jIIT5k*%f_@GAEH>E;SkgKV^i%wu3h-2}Bc!fvJ3(j6GG3h^S{7QBt`6N}_pIH2~KoS`Qa;)<xe2A3WNG@ZTyvCk;HPWDYZKl)TFKAlu6q|m^!aKP<N@FK)D{WG0|*}Kj2BXZ_zDYW~J42&WIET)NYxNX@djY!Do-zmK6j+8X42W8lLA=jH<0qBD21S&g&6u??kQ6S7vxQK_8>AhnHra8nAfxe=Tq4$Zj1CkFY%Th7-`64L_P_VZ{8CKh`pg9+a+mbQbP<nc{Ma)l^o^fM|1=iYcPMy&<d1H*BGkZ~$#Aww?EL(5%lC`nN1EEohI{3~p^ek8vz4W;~5OUIuoX;^2!@4QExu<YzbiEFOEk@)|@7|mlrywneD?e0E9T_$4dQEgm9|Wsu?pt{}I1|a~J(M7vJ2V7|jfCQ)|LZggwJMW2W>pRZoW96sh0LCF!6ZQB`c=@0&=XxqnQLP5pZ{Ps>)G^n<R{#9Hb$JMdm{TP%tY#b2ge9V!Xl0hD5TK9+nZtx-(uL$DfhPceu8K9{M5?tr$*JhO(n}Fj__Ef+a*d}_4z<xxC1fZmSY0qqgzLD?B)bKIV|7*GL+m-qhed01_PfFmZQ5Ya1OXRbbkuQ?l4%xO@WmDyv-un)~wKAu}<3#p!b8ueuRi*lTxX(p=aIuqKZ~SUV_Rr`z@-ti%4*o;!*r6X+T5Ez>^d#teFIVQt#Zpe6t5O6N#wo{=_pmh}xuOK}&hXg5c^DP2@~ZzI%%%Tw3TG?$XL3QZr%=>)t|;me&6C8G&+S>=BNk9Ki`yG3mDSf)SBw#N&1FdNykZ0qW%C{C?*Y{sP%HrHd6)NGA*2yx{g6anNM`?|?~B@zX?|&+%8)z_9+e?MhK5iGaA$m%Qm@4Jj0G)~IRe;N3=?1cfcn@miz*rH#(67sp*f%Zp@+MDbzd>j2<A+zi0Snj3J1$`wkY=%-s@jxmb9<{E%}YF+wL5RaPP@z$fFPN1-7LCj$jr%3IyYbk`4<bNL(Rbe6M%B<Z4La_B*sr!nZ7<?7NbARYNEzpBZzR`_$rpvr&FFJ00$dDJLBFy#KQ6W<wk)Ho-?<~&;dQw7rCJay0uLBrqwo!OzUVkruf3cZBH%{)br9*T|&3A8Q94V$9lx<@;F8Z{>n?^A32-&60UvzdFi}tR(@mn?68$`J*+x}%GJnNdy$O9@>_6xMJ9|KvRSpXmplMkmu7e6>v^my4Xo>B+x6RI4xG^Zo)Ox(L+2BK9pRRX}P@-Z7MW5i0vv;7W7h5kGn*WEo(^0p2eeyZKs(j}&w*Q_hOllH~2VwWh>O+g4KwXIWy8%MjytV?@faB18-9i{mI;Xl#+Ge-c;Fdu_=W?iEezX9^Y^u_w*?l+YFiN9f@no7@))X5e)t^AK%C9;95@*Oe%aH#raz19uY3Fd}orNPi*QznOuFWE^9m1fBr0nZzNWXC`WxB_h4uuTo5UL%`t9O5^uwvBwfqd=zqX*BtmwciDGjD2?SQn^lk1~+%B1({0U{uDKpSXq{lfqij@Oo;a(meZ%6FRlWAJ*0=maKSyFK!x+O-7rfpSdHiS&wQpA`0&zzF91%Zkx7CrMc>HCCq2BZG0SWK(C7GuxEb0`F#k9Er6o7TbD{*+PO=I)7HJh;piBAMj$B#lHP<K`#k=aZG;%FYj`#pUXOLhJ0rp_pDVN>%*qO0yJy%Y#-Gn2f?d2F;58)eYPR8QwHYKud3TGlhAd=}&s2$SCN0&Oh{k@5lKhUTA&@!hT_2dZ8@$pBRCs;)H>pq@)`LD)Wy=141Erc*Z^GuFvI%y`0<0A;>j;eLRj4Ja1QuV9unY9=ZC~eo5n>esQ06vqELXU-8{oZ;MVrP9=@z%HuOWWB97G$*ZEOQ;y)I+*k6c$hwdX;PM=8gs<x<&mzMPR94eA2B4lqD1C9N=)&@3k*z<h3Iz90TbXO!#4=q&O#LBcmkq@HLcAkDk;OV7`oS#>tvl3R0)iP@ZyTgvmP~$;uRo<Ot!FIKqQkOfdt!a_wEQhv)F00_~kx@e!x;evAeSoQ3pDfe4UHPz1^kFCwmU2Ft6B+_X9;S-%fC@Lm2&Yv_l@!eqg(f_!8L>Q(8WR|^bKZ{S1x4=;uF=H{00ziGf2+_bPSYP{6!<`am45^2km-Go%%8-}B5p|gg(9+Q|ISc^t>{fWPZ4&(#I;6K5%#&@l!ACzOey|uVN%G1L|^%~wiA5v>*%t`T6;aQ-G1^7I{SFZ4x-S_Ec6M&T;*+_Q!v4slEvd-H0r#C_=NX_KA;V@r*AgRf}T<AzRhH*KjJWe2&yo0r8Z7&OX4RX<<`&bbbFZZhxnUo|&n5ihNrn)ec+Qu58bU8=bBn9K>E2(UrkGG=#<cnxz0j>ZM*WPVFv*qh4Ni%L9n8g+_y#$zLsm~dbRARP?@GB3MFvbw7C9-%!q_4-~C&FX`Wg=Y%qsyD?Gn_nc))*;BV<FZ7lbWNKrj$)y^Ab7AoY68W6JAc;E3mU8#VY5&Y%MmmyqAS%E~4#&L`8ni(vQKa7DL;D0#v8d9fQ*lV=omR>#q>-t_oOCyEK#xKVo$$*=C;p)BU5lHYw-KxmLS#`7|tMnWhmfHAUcDiyCRG;yMukq9}I=U>Zk8=4>csI89Z7Pis9nQ%=Y;rxJVf@Va<b2u49q&=Y#@D_iYRP>+=Y*G3xaQ&oTRk2O%+@fGq{f~jPnpy2kWS1h2exLqXnhZw0hz8q%re8^HQ2ZetkKOC8OD!Scjd_l<_(4qwA<a2o)7j)0D7^kKDH<tFRGsOQjG_BjNx*qZl)$*81Lano55knx)j%ZqGZGaJtBH|`<V~P^Gp_t=#&OIFq*sIP(0e@p9qJ;8jN2ZUuX)d_1@PG>uLL1wq0o4n+R6CAbF84-Y5pe`!n<L<UWk`So6&cv&sgU%-WvaerH7NRDjs$7lG2yJma!dy;!Srq_Qn9<$P=IKG`+FciS<yK-#H-OH04r5B!()jEkeN;rOVOx-bj{|($w;FOkf0*x@bFQxZMa5Rqys9P4=N451hTx&Twi@H6En70NYB4^C=OzFbN}FLSlyI<y0L7U8g&PR7=6-X`b)7KaLV*0bpnHh8vhQ5RO4k@R&OI4MbDtHT|R4A-pkZpU553=q>G?n=xO`zUwB>-A2E^n5xJpsU$%>tUQ-$FXD`MlfbV-X|9lr}v!v*>Lhtw*JTNB{8zNsU*|S8*e3->TGRBGgG~=GlXoRM;ptC8pY%yL>iWu~tIzpPYYSY$RWZ!{Ci6pPt!bgCnf@p;q)Eir{*%5Y4x<1^yrSb2jeIn&2(q&U{?(|;HL^fO6XHCj?%BJ6}s!IDD#c(HrUconFGDSPX6I6<NSvt;R)lbYpu-<0Cadmf(`O$=$(LgvWW7>=|-&SiZ?W)7+5CAKobY`1!(FOpumP{Mp1UM=ifaq)yY0*`Fyvh!Edah3DvHvL!e2vxe5X!!#*)|~=u*QwB@T=V-M5%W~d6Ug`y|WGtwOKmy1<>HmWss27C+y3}-f9r*x|S&Ij}YvVKB1!ysYP+TW}$MK+_CFxn&7U(#PN)vO+yH@P>aso%FV*eFui<kV0AT<LFr!HXb)Mja;{Ic?M+J5e-~Mv(Hp)(IVQCPArNo&3yDrOw)TbWL34(u#-<t4EH>!HH}#H13k5C16}=+9k!iO4?x|c3<`lD1li;EYuKAbDC~EaG6Cr07XTPTU0<yt^duRzSoXD)`Y${!+yu`4F(x`}y2V_Ht4n7BL{EnBPQB43!q8pj(CEy)e0|tGm((Vpi&Y^EWUW&lms_ySn)klA^U#p8@6Nw@ufsJ;A{tvRug|;x?h*hQrfHfdmpty!YOiL+%0oeZSz)cgj?GTWJDwU$NLJL@;Wta-j8+Ux~KNa<XpewW|29pqi#ME$cC2XV|mWTNZO*{L^VezeVuDHZ^%APvN?M{s_X>Q^t;_d=GPR-@TZ#xA5NruY`s$I2NVE#<^I0bGOG}P^YVuj~-ZbTO}Q5Vkx$YD&e4uNF4T6KzfuQ#S!6UATWy9+QMmXM)9TRn~k0*=92&OoiEMoL1r@a0g>NB~j1<blj8Z=L})1h7(Ac<v&$)HthV)ZPW9fUT+_<HXbYa=`=FG&4D~088$gL=cbQSR5g+YM>qnU1T*ROhl&%x#S6;=+VDo3k@jGAEU(o9*gW`N2oGo$H2U(6s~e0D*heqgy9n`2wjT}LYF8nD>|{EjB0bSSS3scOiPWjc(px3u@q>_Z$~#hYFtog>RSWbo^(E`cWa{zqcVsQhgmH=TZRzN{3|dH?|!7+1{sZ~0W4*7?z;0vbhat;m=-)gGhXngfTav8$_C;^F{#JM#C1A3V-&rUkc^7VumgTMDH2)a4G3~KX4G)%iApCVF)9e1e1e_LqETp>RF%eEY7rx#0S65)u&wGj7YYNq5s{+3s#z!U&jhSgPKONQ?s1?p_6WdOR=!{QsiA)oZc|VY^CVBYHl-a9O$Dlg@=fO(cQ?s|%2vXQkA}JOFZC@h0pNz=OKmc!gRapD<Ywn#ewhf#4ILkQ3?3GqDdF8VpE&iD?GD+b<WDidNv7tIj2LlAvtVZ+nAGY!(202A_)bvt+i&r%cTO1_Ec=vFbx5_ji&(57HHZwNGJY;~A!9~R_x?fv{3z`h1Nbls5#JS{x8q~)-`kZBf&goQcjAAE6{a^@==jzMVD*bkA+(%bLWq?V1n5Kl&cR0uc+M!Q=f%~8pIV}ki;dhT#(?s2Ccsd&bS4)R%yx&pCmZ@@*J=Y|@u;PZ;p>@+TV{Q5S%|S8&%z0wmtL;B_1r&cM80q)GJsO!F~!OtM9&={0^%5^+}swgIq*LUSsGAVbpzsh2!WS7O}GOY^wI8nZh)Vw=`7+At(j#&1}cDhtB(kz30{-}PZKP_Fv6j4q!TtsHI`rI90ker0zs#6515M)Q%j+R2na+2=olg<FhWOn;0s0L3Q^!3X7*9ioH=~^l6=q^mF5XyC!dBQmqL;Re0!jL55TSpGcm)R3&O7^8w>qL^1j8kDd2072Rq3>Ix|pMKbGiS^*}*8{0QO^{k>V7eQ4DDytl90h1v{pp<K0v6NmwH2Q>NAz5-h`k0Ag~8kP1LmC`_gmqyaAhh4LSzp%vfzM})_Uq%dtxk}E2>CSD`)S;{9Np!3JFbI~8;6G}CVhwWA3#dJT!I>AtoEf2%!hn|5And)?P-F}qE2XLopcCTo;4@FkNRqkDmiu8LbaBJlVaBaFTE_9D)jrk?5V}g>xP<-K8|_`@?@P)>ebI--HnPetCx38aBRiAP8xof1!57yfScJ0_=YTl_AtDHOM2(ZL-kjZiyXaG^1RyrL-5$pXl3G95fYD0B_iypA`1Dx>r7s6_h)#v}#uPN^v&jSL@gXoVLaWa>tU*H|xrv)c-S~eG6vFuYnP%HU;A%6Bm{I}5z*p_HE#R}EY?yJ(b;@wL1GUl}D`E^cISk@H^V&6=g7I)PV8=U!zP)8aVx>k(o9G#<j>$#0UyAz&eAc!(2t$fw(S|PIJ{yxEU<ScL*n4m>2rgqba*U0R{0O+xU1Eae7{tql*5&c+tj1o(2sI0t1{L)NVM6%>lL4heIMkajv=nw5+EXYABNC604EwdTN-j0<=~VBBy%7q(w{Sw=U9OGla7>&huB9GNpAg9)u(``+xPwzo&rWQJnHHvd`x-j}eFO46=LmG1j=$hQVfAlmSrY}L1a<Q|^7uc&h}&g9j8XqUn{a|40=Ka0u0<3Kao*XpX$ma9E=V@UDGKP9nb4m{N8DMWbWp}Pyga-BdazhOd>A7P$Kn@%N|w<gj58Q0_XlcV9w3!ZZPSn>448JSpweV&NZ}*{bdX(7PD4ArAQ1hoI)gXun=<+rGwvjsKVauU&%#=}s2%jIwI6X`1(?j{J}=6-_}ISpaCP-EA*lHUK2e@;yli{Sa8cJ5FnR7IRPZjs2;M$0HMo47&7VLb_$^10c4nI#HcoB0zmb0TOLY3#9Kz>!<Oy!vJ!pZ&T3G(N(YNeN<eCJkz)4Fx@Mwmr4a~sH;u$zH`F!mxIzD4%Kh7yz1R*;(9l%}u0=00*iZ|XsMDCPQ%1CcXO9o;(BC?5qCNu<S1fm3i1aB#1ccqWHnKr9tu4_yDVA^)y{J;Hr6UIGjP59J*^Qqg$b}c`%<H)v5D!Y~G5@tFdWT%_u$DF2aZl*+$nYfV^WHKcZ>`Z&mt*VZ?^#6iR*SSAUt?o4le?1;USre-R#ZH^qQ$MBOC%slp_&T3^e#ek?pLGlw_H$~766KD70XcxWOt2vm2tB`-Qy2x+MZ0Bz1R{A&Upw7){_PSkBHu1{A~v2d{jNS<*G^a0S38~O(})>Fua&nlSPUW&o=jAep>yi`8}@t05F*n5gsc$k+s@8iEdSi5pUZU)0wXJd;K=sAesk%X{_`>mI6!6r44DNykXe8LG7Ff970tj-n|)jJ|8?@}Vkv^)WqVOlj{JFDXjs5$LITTjug#NX&2??^DtU&<gYYBJ8M^&h*|lqLJ=uQ=FcGhc>#<)dEvL#YR&9_7#IbzM?Ek%8efrvv(s8GHCw?%Yt<T`@TOl_@1QjB^s!Z+s&63~h`f~2OIDzj^M661C;YY2xleXU<ixa+)8e*4)3jXv94e#5?Rae_w!TmzFZXdt5*6QGcBoqQHumFQmfCUyv-~b8{1SlY3Fb3cN0wxD=0MY=10g-5XNVjSC0m{T}{!{Ns7eD|6U`*UfAOrNJtKK#4WfI79$-MdB>ow<}?k>7q;9JN(xBK?nMf{@O>l7+??(KW<BhC{?Pnmb?CiVI%erN3gtv;aKsf+bjx^J4ltS<t5raYgkru*#de#;KH0^K7NU6!p3_I{5clnBIsHCG}F<9)+UFc*^wQk;Vhk|}+a!b&AKQLoxW=^IeldQj9#H{Y0e_dq*_?eJw&O<iLz!^VKwSoQfS5SBd2H}r?RTvg8hr|)<rk6&j;9A_t|(}&Ei?mY)-O$|axOZ2w^1_Br$3<4-5Ooi`O`=!o%SupkUc8S#0+t&}OuJ3~oW&YeU$UP3lf2P-5ez(3mbJo0(h2N0%_YcvwjU{{;17Xy+gtCp7oAWwDh>S(P-}m(Xx#!|h5F&&Z(aHM-QXmi+Nwj8&WHNc@l7_T|pW!ovz|?>55EQhIVLJqc@Vz%-x$g{**FW9JOO_wwZ7gR>SBBfM+g()#{l2YZ>L8PdViqNZoXo;dsEKSzPZ)0Ua!&DMEeTG^DIf}p#3bktg_`<7547Uv+|zG$%aGghE_M&%lx7FI9AJJWlE^b$rOzKm6YD+3^X=DUwfVMIo0nqfl9V@9+eq2^@iuEC@qjk%5~=Zi;z9y0<ey?+gZWr{gmKr8IHs+W(?-6=y6w3;YQe)g{r!);2s`NBoScBGz6m;f3iYUJ+}nB|vNH37aOv{yl-#e5t2#KWuFom_)~~IuWo^5U{}r>krZ>mz`H(HQ1TN&8IpL=6E1cj}D!Hnzd&wP|%zXJ{aFPFaIEi4?K~RvCoBbU^XjPbOZ*>#nR6^x<-&RPa*6heBRc||@NPjRN>qK*qmoEQZb?ebsvC+|S3bWr+4j;OEnj_tJkDEaaOMJWw4~amACsEc2uY+bTx4kgd5(Nef3Kxldo+m*T3-9x=KtcpWlCU5`#s%>;O_|J^h#Ejj^GFRKEAvDYBxVF6A=F$1kP>2><jsqN1MlXch^<j9)hvqCq)Ap%M#u?_iVhE!iDhv>55(tLh(MvSpxGq=Pm&NL0#LI<>Tak+3?x)ao6TmU76(u^XrK%h6d5#92a;HeLpGv~EG!np<PDNtT8V-|kx*9>5nUZrC>6}&;1E;mbbu}@91)pXi%>|ZjL-9U9uD3Z9S_GV#Cm++-K~2T8lDvyh#*SssUyZmq-d|dfdu1&p7_R!1tka>wj~kXh+(kmU<!f_{_11J$HLR8#JHI(mQ0M4DLzn)%JKA(EHr9C1t4R}CoK|kp&_QUFk*uz*+G$-yb`O+#i1&l$^@lSN{}RDX<#fgL=7qrM@JtHhPDVA1j$K-ERoa6)ac}MX<&hfc;7f7PGA)blA-~P0|ux_4SjvmZGCy$D&$kxUL>-=x<A=xUv3G%cA7rIEN_CXy{&*u^!c-I>I>nrvs35%9)m1*bH7fx`D541`ogLZ3iEsJw~km)QJ7|S6Sr?+(*zymy_G1D$kPYe{W^aCQZv&i&AMk$l`9Z&b{{@#>)*<pu0Gu?@kFkK+jC^Cb&-Fi6iDxx8s=LmUvf*yS%X@_sc8bB$X|g~AR|NqGCnT;L7wEj^KL>=qz7H!eFp}k9|Cd6WVIUtC;r+a|LpsvuH}z=LcIy)y%5UE@$)~VS)E5P@Z2|u)QrN-#n;`3`BFdCWu}n`JBdPPwv7boF5QQF?iWPvt|j4ky7eLP&DL{K5FiK+{vb}Dp*o4<$FBdp?Q?H?-&0q&t-9@eoxbWeT?L%`|GLk9ue{x@&hF~}@+I!<bZO1|k(3v>FXQ3cy$*HNPDSvVRR9qwjst#h*(N*(gJFWa++?)%7jcq^q+gpE2Eu4mnCOTR>9&!<Bv#5}NPi88KjxcGowa|=+nc-l+g6Psd;EBO*<;!y7UV`#_vmg@M2uKyU?Og1j;!O?Rd(yEt1BfA-JQGjg9~Z)4A@Xvb%d2QHx@(^Z^1q|ZTm<>Dco$OUw=(?Eys8PS5t*ql(LPyy@g;O4t23voKD2)R9J6hbtp<$Dk&3jR0o2B5J6CorCp?dn>>l*cf6ANGv!jBZZov*Te#oa6MpZ_fUk0^=4xB#i9-b#^)L{RFgyrskco7!Ve5jB>~nkl*glE6g`6z$x)8VSu7H4CeQ#HX`*agF>)od5OyPCU{<Yim2I=<83g1eO;{<il+%FQ78|D_uWRgPBs(K8aa<g~3Bo1-*r;r_X_qJRGU%u)TWiqp31ml=#I+2+SOrl6&M;8cN6oEWSPh?WYs|qeZ*P9U1`t1P2IU@lI-gtZSH|a8leUHLyAt$KCPQ%l?ke+)E=JLzuzt3@cOAb)>_QE=_q+eA1)Y<mEe*5ZLTZ2p+!|_n{cL_!s<n?^LzD1q<gUSCpaSRYXe6|X~h5J0tol<rgwuRZN+1HYHGlotdiinjh1%0kwxz7BbA3nAUVK<HHv+80v@H%W#W~(xxOnvvWZ_B$1SFQ-Dm3iA=ce@1pQa*s}&itJ@*VucAOKTfZ0YCs@V1*JGvV6w|5PWgM6C(l&kQ4wydA9vb5h%a{ZxSJ{Q`V=>ot&S&3W#w2UHII?r~O%YFDg_U6cnOEYhdVzQkb$(;voF(xLY#u2?M09Gwi31Tl;I@^ic@NAxlM4aj`7h?xznMW5~_-J*Mxju_q-iuMtp%iNd}reC`+WzorT?0S3%sQJ?VqZOi#@Uo&fNCpV~zALcV2e{)v`0ou}U--dty7$yt_7LYgqD!W&8aNTnTzsLLZm$yUbtuA4RH0NddEZeO^k?wo%SW;)NO(^{|o%Tv^_h$wv=+LE<AjUoayYsI@oZI=!gxO|qteL4j_g;Tkxs(G34Z?f}sc~zgBF5x^vnSk7&=Y3ATy{z~=kI@)*LzjI-fZ5Cxj%FURbVi(^CbnOlEcOx-yReR_Z=jmNa&0!mgiK9gUsak0Tg{}a5oq_ihf%-kvK_Y--!8FheTfXE47~*vqnfYYc<h@dduRb)hN|iDseTbnx?uAXWh+6nzdNcz5j*HjWe|_=N-u0Ki*T-ka<D(9BL-lrYmuB5Nf`9RC&1Voq{6TR&UdDny%Um6bQL}`58i%fxkILa)udUFsk`QAcdj{7ka|StD*9XCZK+jW-OLU^qMNz6gF;^dN=u1iy3w4KS7T;$jlhi+MGV5yw}uQufnv~(Pf(|Q^?JlW~)jpH!u+gQGU9vNdjacl(+~-6p~(3k@_Xk?zzY9zTCa;ak6X6+RQ<wzF8?+fht}J|NKSXc{c-W*iXV_q7>(U5lCZzNEn`T_^!PVpCRqCUvm-^Rvl1iV1bA?hWcv{TiJ7=yL`~8Hm|nJedfpOvA_4u$)8Ji?5RC4&{Na)9$|PLCUWBVUETLXe^u@^&8^2(Fb<+!&Lxvpvw2}I(Q||W1IWvIU2+GV{WlYaTlq2F-OZ0E7Hpf4H7g?JtjGub5QWVw7a7-&B_Sh3%t>-8EEsI8sHkij9CF3;IA3oP$UtcnN>kv%f3P_s!&;QOTdoMUlLAumXRG~En@xXu4dl3J9*Sw=GJm8?(e8sMy~<1OwfCH+Y)si_)jQ$Px2pI6vDS8(X;U{bphT%3N|3oo<NK5RSkoh9l+^pzPfE;8LA;cqH~2`k21+58Ju37u5jn+Bq%3}VtPl@`a0m#9NyWO){pRd^6%`c<5$%OA;+8>Ml<eE}b&%!Fm-tg6*@-h<{t<<oq^Bw&K9G=<KtM?o6BE#57Y1{Q5gy{IrmLp+&E!8cOX}l5@u1IRONWUDoSW*<9wk&FRPuYhZF?+w$Y4}GseiEJ;_0hzViFWHS+S5B$plgYx(TdQ8F``zn1g5;x@c4q$VjZjRi>`Y(pH;YW3^Nqz5#-0DiBh7kp0C!_#kzmPg{!(XwWKQud%WN@e{~0;dv5-GU}(x+E7qI#y`!x`vF%~CTq#^7^`ReuXEWsl0QdUju)gH5?EGx%(W@BAY#;jhy6IAGGRY@c!<w4U40~m;)5U-EpWA}cMf*;pl0RBr1Y*baY6Dr5~IVIcoNh|4pzj&9u{hLWtFJ0^}&c>L?{J9CL0u^_k&7Btv)JH%c!P#FdlG&PO75;Bw=9Lm)Ja&hy>9#kX+Y;2T|O7kMwA+N>$W&MA6z)M@4G(NcoRu7M3g)1x0bAI+nL`Svn7v3QI}~QqQU)qlbr;6|v*_@Msbqum?>gQ=^Fwk4B@>tn5H=Af81@f`!w8m{1r6m8BWSg@$J9o|ajx)=``kp_MW$#*PEE;NnS{(t>q?qL+}6Xi-@}nJkvZN2Aebo{P-Y-G_q$QGsXAEdF3bY&$lOouo+xqVh<13SzTimfi`b)L2#|f9HT$safMyy>8^=lx!K!c(6))s=!iu9W_=7X}lfj8T5z~n1!L5|5?{#&2ie{bebIynbtbS*?d$UT5GL&WY5vDu-G`FOheETl|j8Ys;yhmg+)4Ws$^Lii^j6vvS1cVgyvza!e<bQjy)1nEG`3<IY$TcfM5*9BQb%&Xvo&B9qEvisRWxU*M;Jf6@>ukQXOSFpyzp-Icvutr1Y7C&eoTGwnM|iz!RT1!L0>{7$O~c2!squ(dU=~mnB2vQWYae2qaEhrUVnxw=X)J2TbFmS3wOVg@>`ZI6OFe?XW<F9(p{8fGeA84La5#Ei`nxf>jn%rj$(~M6Q;IAo1cuRlR8Wc4|Pd4Ct*qrcs2((~%GzuhCg?!NcK1NC`*v(r-*enI`hWjZU`JsN*<~#9SXdh$cW1B3L+xND9$`CpWoSsiO8;b%G#3$hbFN2cMhR*+kb#4wN81Yxmm+haxGmbvh9TQk-lghJ}MYEHKo<A|Ea>DzMm86gVt2TomMVP?@edrwlbVb$3MRIZ`kpFp52)K7<T}OiTM*7+7o|MoQWkwAzEMhq%;3Mm(%dd{`tX!zOT8;7+I0N#;asQOk+eqLdS<C2E#uJ8L_gv??iQ?JCX&Y$8qzw&YrtK5b0I20U#L6te_}nV~4bo6UwHBzKadYO6tTKq_TgnZ`u4AmcYwF6F=`Sdb92LM^y#lEbD5iV{Z;*`sEM9v6|~V-X{w#^qoU(V%4m#so`&s;Gb*HZzrUM9zhTi_8WQWZG!Ikwe2WWty1juH|^_!AKkhtys}u#W=wO1uAT<N=HFOGE#EwdpDv2YQBfY1o_~s38IGy7@fosYoL}zTP`%jSc%B63~MpQ=2{mj+)O5~OU($$3{|ONGAa~eTxhr?1q+DA<DyATO7gj^OsQhAR8}2&lf!x3J;g7fcV$Wz$-xO?rkbZ=Ax=n5J{CO|I3Vbuj<lj;G=IQQdNhL^kg<AE>2zLW5G)!M=4qVtKy6!H98@&Wg@Lp{nF%Zwi?atLeOx$CX53B$yUK|%b~>HZ##+uLHGMQkoX~j@`nW(E!KOmc;)MVSv{y+o5OI)c?TKI!>av0`$l}Vet$d8`?wDgaEHq>T0I<V@O+y0|5{eB7L<yuKBGV~&kD@6kG@6RWB3Dzwf32H0x!*B$xtUNkwPNs2wEL;Hg-lu@x}D|rg)ngQI(s_@qu8lP$m&9%YO>0xq}C}?R0IGh0<$mx92}Aj<l%TU98dH-@jkS{NR$f@1;kJ(8W_T11~S$dqd>_32nZkm0082cBg^&LY`xJ6@te81`aBS$<84D>0wgvtiVG_&>EVZhfY}TB{+EakS7-+HBWSg>M3NBgBUfyGtW)ATTKy(Lj_K;8pNpgcS|`;aer??EBgIC?ulU8VJkc3N3dI$TniG%Cj}_%h{(I@JLt(cf^q-;&EFz}+A!)EvYWYr1Rm_k<Yda5RHI=;6b1rLo7gvp;^)8Fq&Ba7#!82YJ@ySY2d#-re1Ih-@yAZT^_1^Sq7rzZ9@<nJ^{9iMaaso-37(;7V7He_L-OgIvv{WyVP27~=4#0{dD?v^*Q75=8eJEY3O%3Zn_+6YU&BYxJchf`gi=1ju{WvjD0HVVnG|=<EhhE5C?o!i`vjCzc+Kb^9sKdHjF+teZ5i?y?!!X3?nvC_NjCG0gaqjO)>m8J?s;#A76r6EeLbbHE7On2|>^;{E2y33Y0iv(>R^R8Y@hvb=*YkbW5!&GUIbl9zD{Q^Q7A0c;XQ1ZfLtQdUDUOCPSMC|u(@%lsHmJC#@Jt|X$WQ%l{zyq;bz*^q3d1b9As1&+fo2<CO0$8ggtMNfp}_Y*`EC~eu76;249|kacSM%MgoDyIRk>?vYbl+?u>OmpvMV3>wyh%%?6Fr?c&Y_4BibO+JR10=mTzDk1~{1uaSXwDt~2a;uE73<t*JvwX<3Q{<O9>kK^BaQd-9R1{^RvoJ+GAv%YOA`P06A_l+Tvth|9#X{*@GM3$>k6k;=plmO}UOmqu~Z99O5-IEWeg9aXlPEAEHa4%r~d&_t;zQcInd8${e&L(0M#_#)hy8!s2OG4j@eilgCA!lm@Iv_64T;`U<(E?h(*!<SRn*T||!v||*W3}rPHhE6H|xKF*d5Q#?ChQn<*A!`8E^<~8m<mod8(~K^YkN%tP(2RM#yJCBW{lzN;UsM710K0EVLW+$Vt!~&D@Pq^aZk%GGsuwgkg!&MWzGtd=oS@$9^0=vpl-iYoc;=6=DVBr}Iq5RRY+Bg#J^XA_AK+My<x_hAcd7O-4U;6eLpwSF{MJo|nRxIq_vtyw;_7iV^L?x<Mk|-3m5y=9c6sq?+ug8FPJaAeHel-GOv`H*v+IfBQ5xiD68OZUlzG``N4l(@@O=2CQA)IVOqWr*la1I7!pX3b_5`$_V{v1Lsi)u(qrYKIIIe9WZQsP4n82LU^5vlzB!3~CDXoWB7L``(LF|ZY-;cjV9Xsj?cm;M#Lfa6!RVe5Mg$8CpGq9|(ou)yI<=8Jr=m!*5iYmCrt{@T#)e={oKpA+)?B3ovyPMRi>1b1=N@Pxez9I6a7HsyPx#|Bst>!Tk!4X%EA^72HlMGu~E+~p=;yUtj*RUOc_idIO+p*ZB533Q*ry>bli4fnK(3>VP{Mi%D#h>d++A7;rEYfYfo?SEt7^%z;R-HdQyXM6>IE2GO{qh7vX8bWYy#%--sQF10HY=u$gea>DS*z<1N+(BXt2%F!yqvl`h^V>N>7&VJG3~jWsGR;DEF2x_sTCQPn#ccWu^El>gl|_}9uxfe8r6-mT1MRw{C!1#Bi5-a5r6GQBLi}U<C;1HTP0Qz$fXSHRwwAfYYN$BOh_!KLoEu+&-(cB-z372ctkr_ni6ZmJxLC@;u<d!xQ;u=O(PgiBLf-cp)sd>G*JhCq3;Ke(ebeBbxXn9P&s<JoHTjs=)(H?d7{70-zwaM$$$HSW=(@cfYgDCzCwY1{lfgb$3u|C@EJXxhJJ07vuhcoBpX^C#8HP?o-%fxq?Fuzt>JhHx9~tuM48!YWy6g-QRFtmdD@{TP~nAG1r9~lIvPFK*`}d~yd1DYq-}hTflck;6qEn-d@poyRTq{KPjejJhOjg)ec@gX1H^I(G)Z=R3H~uXzz#sS{U?3UBsl0G5KaRb84;PoqhNGt-D+$6LC+^)Dg+)QNhMvA3&d(Ax6t)Kw;v_4$ZS@7(fz=eL9z7nfAPgiD1W*hvfQ<FMr716D`<gxDZx6+7vF9z+IS>#-6@Ouw{Lp`e}x7>2B{#?h;^kx%e52ljh4<QDeMkzY*Um2ubI)$?uu;7K{F{ZOPEv=MEgnq8=*I<y7e6+pd)ZWNl}t5M*wXZ$>n)pUjng@*H}KDd+%NC3k+J?&)xB8!F|!l@Ifk(WdSNe7*RAzd3dq5eWaZ5>v=ZK4=!W8ZGB`oy=NL?nGkA-Mcsc)ocXkn^j1;jd`+tZp4omcnx9>R1T}!Gs4i3eMe5SdjdLVWuXRYG;3S72(?^<rR+g!s69y`KrI-wQGM1CYg*?<NJ>2Q`NoRrl*a^hS-=Rc)8uM98H<4b`S^~FTO=cvEJ>3(ZA34P&hx|i6&xC_5Kwg(JCT^ms$=@hcl=#+GWeNasF+0*|YcTB%Dn2qcOP$<KO>u8BXh;`gC?}{&b_1r<*@XsmfaL#pecwz=v%85QghITfoNY@vc+)Jg1K?Ia>}<)gzFICtK082dTt?cDT~P9+%8Bl#XxrvD^__^Lhh&{00d|JCTAH;)uFnJA7y@qg``9Pu9W9^Fk`~==4>Bi2r?6z_t2+OXo?>|hS1V-;Lz<UiyPZnD!{_Lr(uphc*ftyRZDmBbaphSz3K?%A`P?x-kwtNfg0jLz9G2(|67E0QL0%fT$RD%d&V>r?0VjUYVKGuIwWQ1-*<VWG*Od?5WWf<$>z+Abhjqg;+j-35bn+dm0v2Gq?^g**ca_-EL##j^wdg?8+j@Q&DLhw9a=<jE3P-7Ce6PkSLCURwj(ZwMu0gWW=?q_$tWs0&!m^iII04Q(HB!H`CHtXQ8?MBX*e2OZ&%d}Jrl%H;aW4+R)vI%>H5%loX7UxmXI}N?v$p!WJ{kKp*OG?)fq9!*+^^P`5RaLr?%GJ?)Fz1EI+H6W>SJi?d%oyOq!m43SGPM$4Z~&_cg5sl!0*Qh^~f9Mc>I_QcMvjzQ_X(m6Q(5-_SCek7{_3V-+vVlOHcMJZ_)?zfuFr<3&0Hpi0pEGciZrXOm&7w3RxdAU$-#dgpbR{J?~|%X$<vMH?03r5Tw-=cBuN=-YenaHcSy5Xx~EG?rq5xGXOO8z6Q5nPZD@#MDY*i^za8@R;6U^1u5jRlX*DFY69Hd_P~NUBjDC^DMi@I1u;t-G|!7`5)w-ZG|WGT?{YG%V&ClwQvn@1$Np~nLFiHo9|6Hk^I@(VD!Bb}4Vjcoc)%5io;+3`WZD#-nN_h0QJh2kTq{I`HM@w#96!mw!HPUcBA(tcKEE!@u$gC;_`4NUI=xRld`)0gnQdS@3$tObUAu}f%<2*V>4BOVwqRcS<~I3HOp%w!%I=ubslT&aD_YPyaP=v=a&JFm?2C$Fcmo_3LH#uoF(vySW3@zwF|?L9{B9II9Qwi&BsxT$c%T7(NkALXSyY`6U6x#ydnh_ve+hmG(}_KFHNG!8*P4zKaBSv1{maOf<jRJT=Z~`n!OnjRl;Hx0QLPnqlRJ&w80X7(U6sSd!duj(yj}$P2(5gcF8YC*eeDl(NN8ezU|s<k?)=CFa8C`N`iZ$}BCD17L?PcMa=$<kToV+Xx8we`MgYm%PwrleOe58Ga-w#O&@;y{<*-~nll8BB4egvQpL4k_EDU%vQ%I1Y%Pf>cs0NM*r6?n`l8NSAmIyYvePvLZiKu<?WO^W%EbBF{K@ZbV_o19uBryt#66Cuj_1!ONvd1ZZI#xm4oFJ*e%X@nfQw-$?*KhFrN}3?e=%<cB)TIw<_<hspJQo@qXt2*f3wq+W#sx#DjmaSe3qmwiJ^OF}AWjBO<w>Dp2m~$rorysRZ8}g82BDS6$I4nx|2qT+{RlGmrQITEcXP4NYtd=lg}sIU#74<VrYJ;L@vDmKbUTBBY>W~`S8ruK96snj&K76G9bu>7!RJqp3`>dYCY+l;!IIk9pX&s}Iqse}#DrISB3^S6s(EIn9wq>Q13}p0liGR=Bk(bD-pg!!KD<Bl(UH$kA>YUY^kpbX-;W1`mdmf-+MhJ_d2T6b*^Hy8n<mtaEcC6&5vy#gjQoZMfg~FB+u89;WsjcGFwsXWlbo5CQ_2bQbJPkOnzmBc%N>YAHSAnTH;e!NkXJUlnMgHT=nXU@E^@?lo#(!wT&U~mT0;rHh{-o%S*9%l<j{~pw~Z6Y(8_fy5j6l>i{A+e{&f&bG9kHtn-@^fT7dm13ibeK^v(OUlE?i5Pts=2i~BVO8|=4eR+^>9Zhs;KvlU_C6l;vIHPm<pf^M{1q9CP+6%sA_jzNhOqzQh0)cOlk>~aw!dcAo$$qpm_O|raPvyp#sa>Kf?WI6eiV<%X_#b0IM+&G&`@@bipvnVzy^Uf^|a;aMKZ(oYVF9|$2Qv%-(*hB!mVn9u0cG_E4hi^#~x}-|{W#S`Fn`<$jrOmaXSz?+JoXS>>@v`o74=O6a{<HAn=JbX(c`B5%BZ>QPO}?+~lLBr_xi429^5qWCCU58#aP|G8bK}+ze)+E@8?h<ILHokF?v**8)qmpu?&v<)8Eq({7Z%@4Z=nr*1JNhq8<42<gs@lkuO%WyN@zlm-`%-)S1yZuK=gu;4f#O{!Qt^Y;OoLm`VK#&vC!f%fqSw9Tgc`E3_*WPT$VZCV<F)TS+5QJifgF`bmI|5^N~8luz_LB;8A)5K>ln0S^xVy0>Ff;O@tKpN0r8j;R)+vl>pFREdb_#SKj(dH5GCp8@94tFUIIQwK5;kZz^@>&1^E#x%gkhD#c*3n5GM31kfkoMHU}_`aKUL9J27;gS5ZXa59@FDEZ!5k7Cp8irYD9Pcq4|irguBDv<9JddnJwH8%Q%v@#J#CzcbpAHEQ%ULxR^T4F7Mo+1GvvD$+y&VAVXT>fR#Q_(h~l{bv1WSav*jXCXgICo~>S;30|?ZE7fy%V(@3YEF9M=R*xt*e^!Wgw%D&5JH!IxZxgWzN5Mzo_K3Qg0_oE9dpIl6rY~DoBPec?~>3JOu(SAzRTE`y6ZB8UKPC<C<nz=>aBPv*pZ`j_|S5J|W5{=%6F6`G>+%gp9Xt8wn~MneX7{)gUW)ot1C0;l<hXDO6wLw>N1Ul5k!{@6g`~Pr~9AY639DQMWeFe4io%7yqVHd@BJwfciWjETyMaed>dEj>x4j7$HPPio135gw<ItParW$WF7KsK5zj#XtqFLOy}Bt?c}owTUd6TI-=XJiwsad_P>9Di1{;SXfkb#()qO;JjX5=uAOpaT|ewYoZu|3SE)&w6)d}D-H>``a05(dPUAH;lduBV@BtH|FfaxdZg1F{gY-%od@RJGUOE`)Xe}BhY+KqQ7XxFR)_gFD=r%@*tC}YE$gsHzqDDhi`2UkQNUJ`tJ}gwE%HI>yyi*8}`2c+V%j{H|h%#n0nV%-sfX4Ignb>`54T8<YV+rkozFcR<^Jg+rX#-n?@aY6mg<&N<1_{I?UtJtjcUQPqpE}WGg~jdaG5l=<b%r>8A?Yo-hvdIEoHY?!<M>&SkO)|D9^kM6)xURGxdDU&|F52<rnu7vg>KcyHB+@ZW&|Uex#2TuGDQERkBv8yTmJPy5VMy;laI7!QhsMAF6Bt?)Xt;xnp2MQh^HV`cy#2h{b3Q|(R&(XTtJR9K}6(X6%jv`5kP<^Vh(NX0ica=*qwZ9I{kn8%0^Ef%?9DKGFQpMU}LeAWy{?C{DpGDvLsL^q@CK0l$0O_ST?#b@2?(cDcx_Zk|?+5`D?r&=lZ%JO2Nw$sj>4f%!?836?k0><auF1^1pwhS`)T%hctjbep-~$@-(v$UrT1%229Vpu*HRdUq#r<mCd(f;{!@?Lzz!biUN#|mU1s&&{L%OHZo6qS4(+@>QRRncuf=o`IVuuU-Es(0KJ!r+lMp)(A!ioWV$eLmsr?`WSLRtcKxbBr?lWh+1WN`FHLnY{3k93;p68TbZ^$=#t4>3WQMc{7;H_|<6BlRQdB=(Kpx;^jsoP#N)HQ+)Spm#TvOMvFBwx<!9hEGC-x;b3rKJ7FhCWeJUU^0GONL-=k_zmv%>D$;F;s*fK`lgz+3Zi%$<4Aq%koTK2gaSH^M7|TCsQ%q7qz;*#{Ie5mR|7M6j!ei6|?j&w_%{FK)7Lsc59+0cF6ysE`3Q5VrK_V3BgbEkK2slD_jT7=sILLwqb8CoHgqcUZRSQ)}ki<6cr)u)yYK?8}l$dgnYgK5k8kd$Y9(SV*E?+V@+y8DCc*kO%?Lv9LiJAf^$Q8i?Ktz*8B0Nzy_7NLXK_lYQB>A7H=4#MLTSE0#>rg)SDmo;v^yVXTj2V%NbXX#WCUw#c6-p@$b{{>K=CToU~o99nZ~CLgc{x`XYK!Bu1(bHj85mh@I&IAC4WYL<n>9sZ9U0|AL9f|UhXMlc{qDbK06A#a-2h4%Oh4+4-JJ4SSrx$n7I9jn$+=Gwnf8bXJ%(Uj%1FJ==SSx^g2I;x$zJi6Zwn8Vmn?gHgd8r;1(1fl&8DTh?9t(?QfYnRAUqK19Xz$m<B?eUEE0wIKcDpZiYO+TZi*dpuB_um&$mz~x@K54J!k?=n)t_nkAMV&sHNpJwvrq5MimqNnE4Vv>M4Eo@Y1R(Fc&~vAU`L~OnhQ*Du<+oLwid(7TD`CK=IQgb0#Ls&z{ue2Q<PsG1z+K`A!l53gA0-a<+q>qLB^S=8v{!H}J-(s$wrovFB02w@7Oz<BYpG^>w?G09q;$tWVGLW1X+WZ!+d>z$nkeCBDJDQ!(K&*6b+c<E%P!iyE~0I&tOG*`RgJ2sXVW!Q^dRMgg97Z!s3b2L!sLlAIVJ<bAE<@F0>Sc*4u^`D4MA%&f0~9X+c7H<?Rn|?+YYn5*7g(h94^=KTMH|W_8)TEny`Tz>zh1;*6;Hz*a|#fd+lQV!PORm$8Y$SlQwovO;tBsqyM1EMgJ6WGMYw^xeaNuk%q<$UrSOeIEZimi%`TGGtN9I(%FDvq^blv9TMbw2rYE#QeAN?=*%Kr0f{1E4V>Fe+FD$RCoPKCkg|LNObNr7HNkWW%AZ9N5cbazHuXlS4goZDKGxcR@J!p?$bkyZbf3CEk})%gPibRD+gcS(@|jYf#WUG`-IphTX(!T~8SvRJK&h|ZUJs61foFotLF@kLZrb&3vun*~NTlDS<k1oOXX!XV7oK|9`YCCizu-d>1GB3%_%6{OU8HA$ILks!A&F%AAg+DWnGF~|$_YY8Lt0dw?5{%{l9l_@h3h6gHhv)GoC-o>PX{*VNy;iHDZN~Ku%Uj5Q}sgrjxhgCOhMaK)9eck=okU>XXyhw)K3dN-4^e;7dW_^bD5f7IV4z{y0DE_V+v29!2w(VUW_{|br*r^8PwL_B~SYc=14=e{Qp`mUW{{CJ7ae(iU}OZd<JZ@+U+GvWrHz^tuI}MSnA}Tq0ri-TT~kg)>JUq!6Ea>pFXH3CVGVWZLGOfacx(?UN2)g(UNDYlPx6dQG#ZO%V{UuvG!8xkPGr>z|y_~oRaqS=)C*q@zZ<_9^OXurY>Zi1CYx;<WI;_52nSmBIcD(Mg(;(ySjije!@`%ZD|tPk+-MnF)slI*0ew%sp;Ek5Sw7cGVdO@dbHQm-VbmNph$xGKwpR8f!g7CTqmfP6kOA)z_rm!gwD?U0i=y<o{97fjIqr@i$&5K#GQp6U9|WG_)g4uSt{KH@p|m7`lN>9@5$M`1slO+cK;@bgVSXJx+96TDAVp}dsZ-zpjZVB9L;$xZ_-wR2U`UD=HwtR#%Um%(j3yvQJOkK>^JqHPsm_$k%4dr>$Js<(b7JWi7Ll)L3;@C86buixtGC*8JbvG$w_$a<i8{Sj3)Lr!>jQ8om8n<<%v)*tFCTnk_)vew}hI$3|5$wLLiTjE`4XE%C4J^TNtykjWOGO1yWnD`X*n@B=dNW4Rjl$c0vnC^|R9QPzxHNqusxZr14JDAVll$RgQjfPr-g>WjqDQl3&Lnn)_U)eUBCbmzDf%*2fP9uC5b0@Qmb_nNZ||sC~g~%z2%H@NIV_D}nr%bm6fguurCv1;QImM@VUwxluThPLovDT5wLBWnja#wM3QEv69tq5+`QJz7prFh@_~~b{gLYa<=aJm{Qb0<Ncv^Wl^AsVjq)TX7p=aK7uoi+-vUL{5+QJ>r(2P-A#0OKK7K*$=5Ew#v+EjM|c_!hp$;C9%4sEDUU8}fkgwBt0jI}q3NyAD){=S7WVqxU%UiW=Y(xpnXZRXN0<e|LM^x*0b|6nUD~@)5mpl8Euc~Z|7*a&3q=!1_B%k*yd@|{WHSX|hC=igOyjf3L$C*@ZfMs;VVPYzc;B35f*)d&yM(EM+=Vigwz53!;{N(u(1$i~3w+?WeOq$OQvphcW1_-othUDLCiX33%T&cu{zOElQ|3dEauqHXZ}yUKJw?YYhK`;s3i+J{TC<zVjQQIOnC5<LPs?Z=$lF_ofC>TEP^BIMLo*7!pRFTPRaWj*&lUt|`^;o+)g4yX8mF$mDqo?$4Lz1y<>YYi!HgX?2sD2kV>*#E4OOu~T%`Y%-!FEUskP==d!(m9O&I#zA`i;2$*cmOb~2$GITPjKTeoJQzWag@kaA%lTUHDPjRC3%_M3+X1g%vLE~qHe*}21PzKmw>w&Zv=09=c)v4}ByShg7ga$${ZtxAZ7Q}=aNiO@-dQxuRHh`WATk$dnU7)b+BLQMeU&VODZ*ul@c58D~O*^q<u+qjDFkgHYEaUM*#j1rQeOaN7MS?UT%(nVbuDtJg$c@%!GuB}sKv~*MmFJ@g?aAUJcGEK~PO)Q!aDdbdMmLh>}%q@taOa^ZOY0@`^w4pkF^lrz5+C@Ry>Ueq!BmpGR^$!I-C6OWyJ9NS)Gzo_r?=d?v$F32wjs)b>CkZ@r4JItT7!bQbSBgK)`_fn_boSFiBBF}f<&mHc7g}<_0<ae<>eEf_LcOvbL1b;0#9pvW6l(*)g&Q|EYn3JV#EYh(J8eLVuk;mlu4hI)Vci!YuM~Lr!6<}yP#$baUNAms8L@Cdpd_P-g5)tAeX!%ACdnL3vHHX#wrX;7It&sze>x2cG+&f23?d&QJ*_y_{mR%_Y3JIQ!n9o<m<dJX5i^t*#Ilk7fU4|9)`}y-HI&-anpkhvI;4L8mJ<Brgl}U0bI{#;Ghg^ddKR_B67u+@Vf82-@dUP~UI52k5wKq?sSL|%_fJ9cM8f5;?$pTXh~b^(k5VOuH{+2sht5J=5+i-<w2@75y9bK1Zhf~p&#x`GRgn+b(;h0muST&*i$-IjyArK}@mqYcyZgY&0Fi;|N~Qi2gw6?ZIZ0WC=%j{H2O1^x{`9USQ;3QU5S$^Aa*TGpBn^|pJ`w`&MMbI}#is?rjMny749?qtyN{ln1$mI*JGp#pni$7b*QB@48XA+?p@Gz=?$m@<4V$@2a<o|0zH;B{$00bvxGM6Dvd>yac8gc5inSt#y-8IgPtYipIJ{otHzgij|Bc_31^NIJ{1KLLJJOnIdMf1~*HhKP1)-AbH^fF9%OGxeKXqohRtGPwU>DRaKw%@LlACTZ2Sy!XkBV<-r?M-!hq2|6Z^cN<2&dK>)OD5AKV79sgK1wIFuI+5_nh(u2lm(N8#Yx$dZ0_Ufx}tNbE@iuf;>nPosyx&QqV@<G6?$F*&bX}J(A&mEvZ@U^DxR$)vk3y&ek86Yh~^k3wX5tqvKH`9E9N=#MAW7_dYE@$D9S7c!evc8Uo5X(G;Lf&nvFdar;WDe=Im#@Q(>D2=?S+OWvGA@if*#%aT`od7JhV6(WuF;Wv9bn`9T>aCTA-*ox?Tt@sT*U5;lO9*lk<f%}l$C_3ENU`i-2q9p-e>?9&|iLHqgf{%Hn?8$^?@5%4$hKU`k-J8sS_%w@$zProP{cq!#yV6q}s|gG8$O-XSv5P+9YmLL0!X5+KW!#q}`a0K?ISyOQB^^$h$ff_-gw^J1$F`M0D}c?;0_6By2(p=Ffqt(#hep@UyoZKUc+G|C`YK4cw+Lft_`#Y4e-px1&rYcHoGJY#Q1(xbc9Pb4xhWUXUKuNp++(G}MTd9|E<5Q0KE}-pNm=;g@J2X44Q{2HXTTEB8&MCv6=J%$Op_Oaurc0~8&vMeuk(HbWp3}vDD&f_N<^PDt9XRc!Fb+bt~P)!(9ax1aa)JFbU#KRBXOp~&ElE%9Y6AQcfB?aF~I>#Md7YuGOUGv?atrwV#xKFf_m1cQlqR%6Rum2PzEBAK7a}ck9Y2|nkTzfQ8%MKOt`Uq8WAC^g8=_vtO~wC_`TNu?=sJ2EI_gN6cMpV0>#i5+qao$fbgKp=jsJZM!7l{<6nR%Fj~+gPdAL({=hWaA=+8DtSxUo7$;2$10$EJ!?WwEwT79*C(T)Z6U4TA7{f5f(-!v)p-F28z@g_#%fAhJ+a3@7cjUSA)PU}uL@}}j9S-Xvzy$e7FChfjJy0$_6vB@g%R5oUf<J_OSd^=pij0)JhjD=RjJh}!)Ow;N82uOBiQYG)$N}HpHcOfS$*;x4d-O!5$cSB{$qMsL7yk}b+b#vXEuw?hNPdkXy&AN0*Zb{FDH_s;F<8Oh<34`3vqAeOFmc2ii~I9QlUNdz3B4qifYf_Xjm`+4hM-wdF#KGi2B_FD{NT@&U;4h$uy+iy+pm%uzs4ebv_=OpG7T(l=_w_F!JN#{)3~$oa)pQ1YY|0Cq}YiHaqEgqJyzEaRd2p7W|p43SjOvv@V(c`Z>69f9I@zm5VMq$65$|wC-e1P*IHTQb|!sL<|TswoE?fm_a#x4W8%GhrdQMu+CF?|r4f={sv+c?+>JI}x?v%){Lka_T=6LOa1rv~WdIfmfL2aM<pw1f2<tu(Fb$3hUQdZ4Lf*p)VIH$A*?8pm9cVWKi5n)1v<#|}8Pz`4lIo>_iVKI;e+85Srmz<_;7Y{Cq5Rh>2SooP^c^T5OL`K&DxQ`0TUB>)F0RA!X-Tzk-2ryOs0fFt-IR;`6L_^pe4Dm?s`_VSj#Gsv=O}=#N6lS&%r)N5P>Y__e@T?|>-0CpBLH(KQ?eK2cI51;G(<W+G(jYHeFC{h?tnGK&&qNUW!&<!Q2MW*5}!o#`9`Dfxl3GvXX5K_@{Dd8q|Om|FvSy%V8p{v0u4MDOvn~p;YV{4rrjrH+jPo#H{m}Z%?RPpaSt^g)iDb;ZJ3kA72(7(mJ)2jw4Ky%J<;buG5CZ}t%4`I=Rw&5P~in?b|8QbH3BN*e`wtk&})OBeqOv35Fx92z?aAtY5EN)+y-j0g@H3M`I?oT4t=);TZ$O$s{s1QlnB1#{7u+II4c(y0%t*s;B_FdAM<FFTl?4CIDXqi!)*TOOgozhK`veq$5B38fk{KjniE$-G6W)maEq#~Mea?3`;I5^=NkJo;dW^z(RSv{beP(cKNn_m!!$F|5ywIV93?a$%l)qr1>eV8EGGd$GJEet;7OwBxVL{E;x<_cxnK0yoIA8p#Y1q~G+}ZU*MggXXB)3YG!@$(q|EPT`4^M-Ue~18ljl!A!i*Rdo)A6*6werbfdLDeADC|Su0qTCrxc&X2O(Gq-nEk?d!wbnKau2DOJnyduM0`lkB50%Xk1}hpT|%Jw(5D-;w`5P*Xi+qS9rV0hWq%Vj!1T@YB8z+YNkQmg-R|9!G9uJ#O}F*0sywR0L&IiuF!i5z1oW%Fc=>kGkms+U4c5}SfdRYMTv%(aNGyPM~Ea~p=p%z%&OYMdt_%eRST2rkc{Q|frKChVeJ;3<5qJI9<njHe$K?#ajltYGTKhBv~6^i^7}tGkomOLwtU-XA%0CFl~n-b4&5(TK)-G;KQxY?^yBNrC+EpBz=HzJ*-;C_uP!FjoFf$-f{K(=ganq>Vm7{hoVqATc=f_;UMl`LiUa(G{`tqfZb%e$tXu!)ngY?$HZT8|>O?q{BHQOBRTQ7&o>$GgkqK)JGi3=yB8Mzetccp1R@hDzo)ptJx_tLUvL5!+z4^S1Y}UqhB=Y}B3=qm6_Z_C49#w~$d=E&EGA{b?-ut;&G{{=nz%)=U{h^bI@KQ$=?+7Y3Q#C-~DYj(*WTD~{Tj(6Z(ru5*+Zt(U*Sd|a8%%+r=~yw#$O?me6V10>I@v0Xoo&!l&MnyIC~G=mz38H>uUEuMTuU^PGViOTbDT_46@DwhQW8q_>i&Gd4Mu`ssEG<UpghS{QN4G)w+E*zaE>ZxUWlBc7z%=er{V@vx6M)wnOQAS0xDaFW~t2%;HX7GjsC&o$Jrh}CM%%@h(N0Z5xzP+u5S`74Kb8S5J%cD3?nHxxe?TRZ8+*_00Re1wkBLd^@8m0L&Y~sFBl%Chg5qMa)e_Hq&5$nv^KS9hrjxW$+o1mZKEg_wVrk?H`CNTjgbd?^g+caCI)3*2|fReU*LB#S=SXz9Ka(dgNwK*2tgi@*gpY(JPrbKOJYo0rp^Gq=8{%@G%5<F?<<NvHl^KSf+)nQP#J~TFKh7N%_pH$H5O}u3sbOx#|JT&FqJr1x7f4I`C^@DjQhE?VHXK#k<j`nrkWk;F<O^D=n99?43H;vbG9zEahW|3qFb+hrhX9Pj)|B`H^y}|7GjOEX=_#4c$9A>OZ6dJ2|=rLesb1{88$Oc7LvAHWJ0?LZW97hR3QA>v&y34!;Z0g7%0Q!gSV+CUwu!U5r4)6&ZRVvC(VK~J?&tOBI~Fvhf>*yu=yl1!On_0v7?iy+edm=;+G{8ZH_dx==<kln%rJJ`1P7kNd)!P0wXdGS-q;xO~|F7o0{T$J-{^RU>RB82p{hHa|{72^?QqKbe+8VDC)OsDBW%30-#SLy(#U5-N8o+c|P}qV?NfOlKA+=@b~exMVZk6>@Bz<1-s~C=zSg-79&hsX4^HHExucu<O=S**ucL>0W;XfyFiu11^|KbaCQd<witeqHHYGeH^Feal2p&_q-y%Wj&{d1p>w4?#cF1wsm;a#)%UO=-9+-8{Rh7p2;sG+y_>MtZ0~V5_9u9ql03>Kr&a(i46M7j;)eZKX;k?~SZAX|={zMg`o$jB+HokY<;F^S<fi`-B(SV<0xi41(iJ`jm)?1^681E=;uz$ep?gpb>nrSPZ0djrAyRitnR{J~l!IHr-;XolTRu>K^xik%eX1_emQB%7<eSMhK8qK^es=<f*_5Bf)SygG;0Jh}bp%XM_U>FzFzrJ{w@aW7JRoqGJ3V*1_TwF<YKc}&U!nO<qBk=Yhp?=1(MY|=HhsB9VB>+1HDKcCO}l(ygm~i9-hy8vw?B7Ccpy*bG5moRMN`E-w^3Yn;ohEt{C?l4`>}RA{Lj!a?9Qd2B-3m!P#UKCUCsg5lGHF8)z$o|NWmzJbzZkM#jeG7VVLJT^ztzFXIWS48ul-Uz^*&NJ8;by+n$er&^M>eOAx-nc$>>w58N0cudZEMn%ggsyn02v&ss7k`Q2?)2eZTkXq-ag1JQ{YQg(Fe3qtjCuk6A~X9eN{HrL>{+e#MFnaYv`zIG#%jC^mN-*S!H{2uC>m1I17ZU57@+(}AO%RM6}ZpG$cee0SdbwRgvX!3tf7eE>TvmUfVhQqL|SsylBT_0oarGHdo7{@=J;WZ`7NoEC|Z9~DDE)gj8<pXYvrmEJ?r)9J^r8KFU!cO#d`RE$Wc0{OO%%835!$l${tN}(V;DP}(XaTr^j8Rm7YuP_{qHJtX2z#v`RTnUA#ORYFOu;~@6$eJ6rAS=+lg-AU8Be9F2JDNXbNm1Om|qVu=RKC8f-j37kQO*g@+d+Z(Q(ENSC|ASUjH^PHpO_eu0xPm>G|xCJ@iWgP^jXm-Vs0~A(9(2Um(PDhZ#kR-LFor{g3jfz-=vzixaayK754W3cY(-_DhYBXvK_zkaGOT?JAOxFW$_g-H=Y`PyQ^e$SO|femaUtsk}DmAkgT-j}K-fvo7-+Q(g3PgD5{-xPi1oNm;;d=_vvrJ41&AT?lY+Vgtml)IiMWy8lf7fZ>4*lUCiM;ZIX7Q+LQlyk+_OTH^FN$8d>VJGm?Ybxd!Jk3}OeHpgpH{iYtb`|vXK!&?G(o*5@ongUQyHQXcF6+~ME96|`ig>I=Nu$!rE39=nXY%4(lV$nooFPIVF+o0F2SHRv$z<O*3Di}txIU8*+@8S(TjL4+|yc>L7eFESo=$WCOVj@WI-n9ga-1vcD3O0{hJ74rXm36ii;!k%d{hn|hMm?GJG_FVaE>F;#X{uAy3U}CEKw5Bfd;xVd>n^&8<b`ZK9LvgTO!0!jO&@8UoDbpP2J2|ea2F<8asZxkCxiSqF#?zu7+JCvfv%~ySICt`P&ccBA~BwYd1Z#Fcj;=AOfEBVY<#c+b_cNDAasJ0yWU68Za-KH&jm|eGpsdFE*h4eWk9SDX%*c&Ey2$W3Nog1{eW))VPt-6eA$T@*UytDLr#9T-!hjA{LT8EDX7foQ%r=glwyv6`W)V|e2^|l$<1`>FzOaO53TGHX$@)-VZdIizTwI(B5HOWMOs9@F#bzAu%vm*E&)JL`W7@ny(6k*<Ni+FTX;Qy3opKi-u(jR94_Vw0*aVKY(7ld;}AG3|CN$L*4@IIxRmLD*ko6q>5L4$?3f6dQ@C=lQ#%H6icZ)Y(FFbl%V|KXaXnkWdx{7f1q;H$Yqrj`G8HpzkD+v?+35uYRH%@j&kYn^B$Z@=>!JM0L}Y-c>QS)uJhBUE2jHMs_NG!5Y@$7(RL!(%yh(RfZu1sw>EyEZNfh>i6e{he&i6tBLN5390(3wJG4$QNTReq*XzTC`BYQj=Z1%Ew;#$+`{5Kpnyol73s0R6&D!qVJ#(Ner_wR*Qc(GC>wUni%9(l6c<=btix1@F+o^ui^!J-)CvTz-Bvh4C~x|gPD)k$xg2x&<sBx%xM>}w!G^Rl8@^t5X@Lt!RHQY>&X=iC;<_T^3o$BlR_Z6&?PUubWSLE*z9@NKKx4Lbmw-iS#B$_~mmFN^}}8KbKch-Bzlmq`Pn1>U+xP{^#<>S{xNolgg_G0gthbbpPXRr!FNnfC%qe?*75&*WU;5HtGQmbZ4vTS!clAvcl|*a|JY6>R^{ZC@tkRw?Xg5+?EqV_ci`qhx}bl#+(U4UT1KbShxuWLW6k`Hg><IhB#oR$9(2KQT3~W1JWlJn%b?#7tOz>aYqafnPhca9*>yRwGL?`<0sc`#^4-zefw0Z21i!#scXw&d}2sl&E4jI>IJExB_h73bW!-i(J*;{m1|-*yPuPGTN^-E>I@y;n%m>S8w*vz`@WY7W4rIMJ2Xg^hR*>zbS&Og}ipoF%ZxCbpAiu<!i)4W{b+kK%YXcPgi4t7;fpxm+yT3j!+{3`ZGsq;}3NxhO+P%gx--us6GiSf=8fu_>h||Ljv;&Ea3JdlOW=yKHZ|Bcbti;^i|+-W(b~dHite=ll8uk#jqo!>N8VE+tY~2Wbiq`g%>$9sb-i_yT1%rV?_dO<?;33{z*;ru3=BWTRNBW19H`)a0Uoo+XV<zuwM#))0L!6RzvHn2|beF0p6D7G9zgWya4iP(YE+tWDvQJbbS+e-TuZ(*u*32c-E>JC+UhP4srl39HbqQYqe3nRp`B7Y>4!m{u8bPQmJn{n1Bi`i_TQ{{+A9!twCg9&Nn$j2;rZmf4?&4$t5GpoMj|6R<LDy$87f_R8BCjMg->#`ZBR*_pHA_!c+1}aH!AIcs<Yk8=L%0WGDd=VVX>)N+Svtsc5DUfCnt32wb^xWyB57%u8TpPT;`RWH+>-8kv77rE>=<s6nqq-A+_7AO^*IHk6hw@1W*f;<9o4=z&#+nie6a8HiN21{|X%m%CsQj*SMZO%VquN%u|42F{b|Eb3wN`>I}GY2=AX)QxMG`=l6qgC)SLZf<Fh?M<i_TXOsv2RCy`d|CyJZwiPMtXaCQv-IX6t}6~kq<Y%E!n||~44g5&h}c9Xl1*uZ>6}Q(*kr&xS+_hkFQcK8%l7Zh=$PhjFxhE)8~tgt@oZ0G-gYh$mIM+Rx_q(%x{0okQo@8_7et?^jUS>q0Md*>ogMvyd$A6co6=3QgU7{d?8C+bEpj}*f(ru(8nm8w({_#QYZ5~>%^9~G2g{VSY*ne#y0=ljz?J};T%ci5q|i0PqOfg$sMFX{v~~%VAR8CDV3sn~6LTnQId$SF?v`G+4QL0}O<M=fL`yA%v<PX|Vu}}fi29QEUf&4wdHH391D)znK}FrmQ>jZbn-}pw(fwaU^|dmX6xIn|!8C})K%)FvG2elkeH??E^xacmwq}){5Fhu$=d&rzP8mjJ9<{crpxpMTd?r4OKBa2$$qs&WvJivcoBph)9LM7f)rrPz5C6=wEsnh^+#L1LtE3WUwf21Ea02b4E1^(=6oDA2tYoXh+IPP=Qzo-}7t^epGw`)yT1m%hH=HM8B3tNy+xKt(5V%|wm7|6NS|#{lY81yYOFA*KK$bf^eDF1a)5&`RUZn>J{(lQ@t-uEDEen(gjLuqo-s`TR7xrH0H7Y~y6~%_6r1i}4WRCHyw}UsLks_)dBNKDjxBSqY25B=P2&$4;xI7m!ePT^m#zcyXreL5&>{cEz^)vE<)p<-foU|pr5&=s5tWFc_t;C{oDm2|CZKyBdy=2mw0Ex&ovC`xutWQoFmTNgJPyCmQ=qpn6)XUZ!O1}y|H0}(jI@%<}(=g9eVUWe?1R)z^@zyfgfD-gk##T$R6H{-EdI0L9tD<`I&-m7)5E!7}wuK{YZVYW@%#nwxIHypUEN(RO1thVqcoEbc=w*%T)Ot2zV^F5{{V(ZBFC6I>uog9vBw3gH_z8}KYV`HF9ryRV*a4;&43@M{5yd`1bGz-Th`XekMT13`c)!z%6!X%tc(JE<>p(`uA7BmI=hT2AniPv#b;51uV56lYJ;|p`O;OseCn$(YFf6as8pbkCVR4ln<`YNKc0I6zU@-~Ahm5m0YF}m;$NCBVhH<j>#k=fDfKV<VGI^ED<1$bu<_d7KpomcMaou0;njE*cnr|ZD(Mc4CLKpMq#@Y1`;-kV)49kE4ue+%LTXVW4z}KmliXiC$9(@a%!vSMZLZ&W-T$HH1p5Xi7c`|B03{@)Apc@X#mWMkbGRh;0EqCfX8V?#(S2)+g!p?uuD9_--hSHDrBepUK%2sBQhZdd1MaAnNoQTk|FE>!C9fS{bIN}!`Qx+E3&2;Y>2Lv=i5IG^ropuR0Lq`fg8$jLMmWQ$B(ssc_y-C?CeBe)IpKiA_L7M0hSYU?sXGNXc&Cfqe&jt5nbJUdQYlApfcGH@OEM?;749@UJqjGM0+bL3nOfEu2Qg?4oie9zoOKNQ4xVAK6F7zyhx}62I`_Lk&PNN(T#)UbY+}4K2iIJ|iT~!sjX9K2Os}5KXr3X23X%B|Fz>n-98^eC$PP;f3oo|fU1ndH%&QcleWeP9EB2h$yl99)?K*v3^$y62um@v{O6IZ&wN<&tiHVBJnvPCbctN$L*Zr)WeP^aOIj=6wZpHniFdX9ecN~h(wVNEhraA_I9_EGCa%x6{n8bl#P&NLbny`%FWq5eI&mX!w(R2W2v^aXj1Z<Hg;NK(FVmD)6DWWr%U#hz>HSUTWJV$;vic(maz?$kcXb^h(So68g1%XB=L$m{cPat^F=@pKLfl<#tqS=CdPfy-5STy!5A1T=wF%e&r~Bi|8Bxpq7{j<R+x&u%_(>@9@rwy0!Ech4Pf@R{6(bwPP%^-BV|<WZM*hWtZ}RP)wWvRaXp#Le%R3TQ&Zv*0KyqomUCzE<nW(>d!EkB^O#>rLJL9IpldYPsSXb8)T31|G8!GIYbAT*MnubLX#OeyS3Q_;E>ZNIilRp#e+|@o@3PdsLMQYbJQA9t8hj2ob9*yJ|*`fdTdG#;%V0HM8|ZJpoe~5XI#SIPCsedTN#y>9>MOL&eaMOvfw;6cug4OzB%<zr{3xjAR_S3&e?$gMJN4PKDWJ(h&vi3x<fvu<YDxLWpkeUc|Ws&;uae08!9|1373ggxJ_GuNB*DwulgStZe}xxP))gtRrG=UzV`(ZgQ}Nwh4CupbDW0&Fk&y+?Q&}U^&#}R6@)EjNYO&Qk*lNIBpGHfFoaJBbH2=%wnw<=Yrfc)o@!cUdw`l^uE+3hZj2ucwr&wvp^|=TLq+i`1M7uG8h%`kJ?307*AD1vv~v5%CUP@Q;H>~VHs%t)1IDSnmV1K6$6wc=WvWrQ@bFN8SkhbV-2nJ5y+bRB0Cn8Z1WKOZ*y=7DTLh(iKRbiLdDWxLO`WcG57@w&HdX%;m}@_XQ2Cc-u_c7(YmNKX5sB`gCNPP=H1O(r)iy~ITVS{+a0VGH^@S7gkaPYryl&1h?@mg-W4%njKS-wzYIBI(O{@4jz*#6*27%{VIQ!6++3pzxLgtjjx*Dw&qIHc1aks`YDqUh!LS9*B6?Ov$N!bxzUl548dsu96T@0$(jh~gsFv=6LYI>|0hsZ~O{Yep&Mt|E)CXmbIon3YL>V^lJJd8wRw%ogOL6NB!++=#Ee}C48YdtEcg2*5M0Y-;Ms;@1P6S#<>ABoKq@vSILUcu$>$Xd`|Kxu7L!+`vWt<`9CrcKtXNwCX`zdiF?;{N?Sb@&-@IYwv18YkvRurfz7eZ`YX1&A%V7$8)EM`$QFw)5P6}HrDwX?=@>-Uf!w%J7|gNu!S1ssX&KQyPTEIP?-foEm|HbCLVHAx=3W(&&w4*K(bj6^ci!`$Gd&|D^(DOOZxygVe8!+sTX4~LU};jt>a>g_VX@={Nw?)yimkQe-Sus9gLNXq*HYOYSO##N!bO9XKJyt1%(kA*9_+5>8J{I3w;@R@pPPmqvb&;{JAjOY2rc7+UR0}^WKLvt#S-Oq;vPEGWz;|yVH$vc5;_PO|#p>U-E<A$62^8Uq}{rNfqkf?TJAUm9!JW=Od)u)->F`QFXrdlyN&}S}XGW<Z)2nhOx(@zt^eTEt!YB@k9kxFX!jbhLTzxT;yW2=pe*2V41f2>Bq<iJ6>Du=R-NHYC^IS?;%jdI2RvTK2U;f|kec%71{59bOLA$D$-v4Vxh-^bOL;~cnkp|u)lt(Y|(M*6VtC*rC$E;;~`;INzy%CA_Y_8@UbR>I*BDdvc|5W|Sk_+Q1Pb3POn!{v)g)3fah=t);^AeFr^d`7Mp0|E_Z*t48nuJHwAh|7e5qEs<@_+k(RKURriz@3QHdHx}G|1xe7-+|47XrT9*hCAHhX@mGZ41bQ!Kh1P&ESl@}VpHzXQKIDZ{%jZ?fy$(5YiXttpcdq!s8T_NsU%WOF+vgb^1kAv(Tj)@P-{9M&1L_UK;r#gmppoiq&EqY%H|^r=dyGT@l1K_>A@_WsKGef2pol8f1!4(vVT20X4?KR!Id|Jcf`CPnDSmI2^x{gMbJUmf+p~cTdAbhOOlnTG@1I2MXdm@b3KJFJgNjPX1;iWwX<1uwS3PYpf*5UJ-u}GhVJTYm`S}I$<X*t``j6w-Zj@><ay-hnmU~Fr8a4Ce=xhYhMv>4z}1w4K{0hAmq%tNrEsP}ZqAXh+|h7rq+XNoQ%$T83L}>NDtgUq%3!BP!)S~5x3iWGpYHD90H0O=$*iW8XBGeQ1e#o4q`2?7f3T$dL#%>uHOL{Ok1!MjCXv=QRQKP?b*DNuSJQwh68j8K*)<Mxc9FF;7n_Y9PPj_Z!NRCxOXW}1EsYco%a?<i{M^>f^DS-JzA#8<>l4|8tL2C5HZJZvUms5j81hk7j=7Rs3_i1SdAP($Hu%U~5L!T2rbQv%wgB2ig-j<``8aR!Ng7iE&f&jqbJd`>_5AyGn7hemz2i`&bs3cO2;~b>pb6fpt3OXw>2XVpJmQ|(DK&O+Y`{nAs{Ad@!8+M{08D|R!)L`Bt;Xy9p1d;AIn~>5SH1sHIz^4u><M6bdjc*;8$d`5Slk6O3gP&8kxYg&4dZ`FW^&ZCS0aOzV#GECq=J9viy$y*`4$x<0k~r_^n&X|ge!2xfR4*1x{_`*z=|n7);>f$5N5DPW$DYz;L5d*zk>`S@`3B>q~&NJ-QDmoIL$dUcQB0GN))5kpVKQZ{Le{n6VFjRdtp;rooj}G`0bt>)T@Y++5_Fx8_}B6m!!zKk2EuQUY*CiMuB3_EBD>rYQM!3)sq4)>py`w(+)U(gu*4n#3uZhrnovTbLM7kwLExnOiaH&6OV1-ZqI7No`K3rCjndgz#~5yQn8dTaxD<p3|+RCZf6)#;n71XKYxnJpwhN#m?3X;wptCFt(ADcAs`m}ts1T83$rN#GDLLLW;7tu=fH*#^2lj5Qm>GbO<LC?T~3_ldm#M%5q5n(J~oAg!A&XP)&pS+&prd8tM5iKW9)PMs8%M7@7Xf$CgA8!pqFcLEMbXixGa>-Tz>xL@Q8^1j%OHlDOcZ3*PY;!{SAo}0I7k+iFfh*4rhi*01CTNn)UMz>E<o_FDBZSFy*dpl0r$J<o4YHNhJJU-0M&$;AlfQ@U9iax{68U&}^51G#{AbBRHz};yxbi){`aQkml}-nbn<Y`U<W_5c!UqKYZjKgu#e*fyjeFB#Hvg{aHkYziN>^{&BMg4~lyl7Q9t`(w$+Z|FbjGSbQ`;-MtkB8|8en1l`I2x5*oxhrHA(<t+zNIsBZdu15KQy{gJh0Y|!5USPc>m=i%R*3~`0-K7GnqqrOKw$@grS$7?CgmeX3e*!xb3Mcq(Uk#dZo1EsQ>nZB4<kT_!JS&WzTi`ZBaW%IiF@F+cOu(Vq#n7E1$&2l2AR+(dl9)dR*Rq4GoZ#xJg?{`*NNos4eJJz@-?AxISE-jPqM4kigq3UMHoaN7MDBMWBvZbu;gq}zzbw`jmXA&-il*1hGW96%=#)#k&M+48km22vN%qgr45|zxB+0_j!ciNT_EK={MLK6|ln^T(ecEeBT#$^)Cq@kV{EbT?OurBFu|78_dV#6WfcShit*GSmS!iK0M7zLtpb5v(xt?_tLFF;SP8yg0Xf$)-E#RnV7pk+T4#tH;gAy%*pde9+cRm+Pl+rsCIjY5Xb41qKP;AzckaDV4>CT62WZ^<)y)I;^oPy-(5RTvGIJ|^3g;Y@NSVcMM+6nJim(tv{T`*_U(&?j#GQ-})vK_o2IADfr?6PHc7&rTD81!0ac5%g6%WcB*C5+EZDhe3ass6T3bH>Da!~vGMnYcd2zrss2ci)Y<HUiDu^f1itK$Bn3<~EXuI&dbDM9?LS^vL+_nc|0g<U!}}EYZ<=5dB;18k?F2zxU~w`o&(`im66rk*8Q~SaG&JXJy4>T<CdhEmxC6dUQ@T;M1Hu(hfV8p|%etqg8z2#keDUa-Wku6_lW@nuqxQjfd;XS$0Y6o;x_vi}z>!O+C&4Aqb4ATgkrS$`1~!IiqqUhtZ+v)PC3CE`@lsHZGfXBooF^o0J&h=mG-eZv(3+!LbQRarfwGE&a+tsCsYIhQeP*>&Se#oO!Y4+pv_l{Bu6;5joG#?bmQ}nw)hGm!zg@9QA8P0Y@(*BukBb;Oq*}9lx@Qz|C?(ZAyp5Agniy{dpc@r*n*OD%sI}um`1~MbUO3iP1X0B{*`JoScZ>p~^Ave=gSJ`Tf!CL=Fvdi^&pmBYau9q?{-^WN^%;$Xn!<Sg$x3pp(kX{Q49$v(9ZKC_g30%}=6UdRZDZA41+ScTT+!Rb({rD;1<gSh!N+6-fCyOZ{JU<Icj-DOfFU^-H-5CD?KQmCn5ttX5g-mJNek%~#8Y(k=lAUap97Giw4Wn1!QYH_l!p7=Q(~9LZsK;<ooTK(rDf6{8<a$5Pl;WgnNi2_obe%|=#+!ptf^A`zj-rFrx$se|v87x)oPRsU+ek4$+IaH|uAtWwU!c5UNxHg+ehzbEzX9J)hbqCgsVk62K);200d+R#DyPhM?O-ZR>7wmtxgSb>1W<dpgHHg)0{I)#gZtl?^GOLN2h$m#hC$l5lF0@7RkxKB6u1-Mb!w0#b5Ou;AFy1(ETV}BYU<P6#NaitPw817Ek$T0CLCcgat5~e4i=LOg==C92Po4SKb{qN)Sc}173whoVLZ-59?@hrC)J$~AiAfDWqhRWpJ9v^d;vs06<XKBuNV+`gm`Hs2ZLEt5ay(z_sed3rXvYY7gsF3?$HWZSZz3&CNUrx_|Ch(ej+r$2@=^#RyG)v1tqG+lz)YlojyvuE!L2{=XAY(cacKK=+^vhBT7$cK#h?ljT*#<)>J-Z#>$y($J1Lep_c&^rpOE;wB#T}s5OGS6`w!bkxm*L}UKk`-LWKa9cY(~3Fa<QUNIxcemL|WT@t;IjkiF(6a0M;)2`doTv%qw+B7(Sc#9*;K}^juq(5FE)BlYzl_;BanSb~G|J*y!P(@f>I@usn>5Lzxay;MxJ~W}S6e^YIAOhpBkJ;mM#gt&c&^^#M*Jc6<1))g_Et95oHj-jHpHJQXuhFp4zXA8-NeP+8dxc|$zl-FMfkVzz$OvEBTzDQ}mces;kab2d7qf@-l4JORs`GeU^f>FhpOjS<cD{=%TjFyznTj1=#iO|YHa%wb;I82!V7{2kGoZdU~?!{4ojbau0>nlp|iYPbmZ*_jK$PIT2XTCw5&)MN9?GM<SMqrGsx2<_`iALR)a+fws4(c%){3Cxuqo{jJ;gUSH=hxykf*|7Gfr4$X#X<+7D*mUz_)A5`@xoZNij9ec{Wb1b~X&=JvnKm7Y+==d1tneAEot7BKU;N-4imzxUVMS*bEbOWuKo+!IbMll$rHJlU+}7u^xQ)TX5ji<9ix>F%_(q}<?zAQ#9`s}UjD}a9T9@nI$&04Xcr-ee(U5>t)gE9!*eL=$Itq~zlqC15y}6IS$>VHzJ-s?&&~#zn<)X<BmYGb?aJsB=j_*!QW|1ZpEthI6;Z}S}(KYv|m|!pnN^YF<H4ksN!}i3Qw7sQf89^G;5Qhgg!JPF7`RaJ~0iyZ0NjkX1T$v#-8r1D0dP}$EYBAduYc_#a=Tx*y)rgqDz*E~Ui6JBqM@0Ea=mLIGvM_m2W}w=k#5mMB1k+@?EanDA)LVS;{^*NO=fJ_F#HzIcGo{4szYtdwli5w&T+8<@ChdezFU3fvl@8a*A7rpLaV8i3+bOPlYNja=`+hxzkIX6xf@=h`z!%4-{r?>qfEQ0idG2oJnIT(}(SPM3A7*A*P**@Pxat!umazKZqmL^_qzjNiFagfsTlqi)^Hlwc!&Z~G@L~V%XgP<2=qScoy^sNu@mZ{o7pV`Xz`=)h(1KFN-mTOD<NAKUsbPI9Mz`=7JISJKi-Yf~H<^A{l;fCyeu=VixCg8oZUjzs;fKfs&y`I|8PU7WBu$RCJQR?->nZ!XK4s73A>zx@b~~7yg43^%F@MCQmcbB}A;hP@eV-48=9&ys)_-%&GFYCCwF)dLfyK8iZf{*Qu~jV?_TqcP9|s9v+W`AG9D-E=h6#p1L)qi##gtnXg{f$#!5?!HP9XDOAQ7)5FGyNIJ3QMer*rk%Rd7SOibGL8A_<&W!GxM_loOEE2y<Wfp-j$k4z4u0_}(P}4eVTp{iC(R`-XB6ZwTLyv8T{2ngN3P5o7s3x+|i^cn{}s=AD>}VDd1&rq#X6I<SNhJ2xEvcSmdmO*zBO`e=8p@Q(Xy)J@@u-RQ#Smks6tQ2&2gITcC!dHmqZP!O`a_7LlT3b!4r>FbrTbAQ{H*CO85oPtsT?m$VA_||2{lf4gEte~dfYPHugZ0If5;aORa3Z|mIah<2m&sFCY;yKuvgyaGu8-v}0XLLkAJ|u+V$y!43c~RR#0@f-=Lsim6Fg{V~!He(=_-=Y;655E$VNO)q=iz!izwbV|m~svi#y7E1$)IPHR9)o&wReY4pgJq1G*sG4omX~a#x3Y>mK*iqJ00#eh51tkF5WD`RA4YD&zq!j5ybCkRKn-Gd8})0)DAF5h*8;<e`17+*?9@;0eX{qXGGlG2Iye=6B|VbHMt>9sk5ejt~K~q2T?2ZS}v78OXGUq1RG(jn#lgI11=c)Q=im$w};bXeB*<HD!?rmT7esIScOvNKnzX+7i2Xg+Dj|L(XNd!^?V5ZGz4zHWl3j$Vi=K`Vraxw>pz^}yboSLf%sCJ+n$!}`_+N>A+pJ%8ysSD;UKC~%6#XXi&IlJaza9`J)aB{>PI2Md~jr<@r1~F75|(daR(CStiy*7u!29ic&E=4*3(HlfBB!Bw_SK-O6@)eyry{&(A=CDxWc0uRm6r;SmdEmAE7|eM(-3nzXdU%Ck_e)9azg+(DTu^okI3BxkO69CbCawqW`jj2OUF4xJ6f$lbMIUgqS&NO!N1)$4_cqk77G7w`LNE_D+3Amro`y7+*1NP9;-i%VPFjFrB>u{di+UBnv=7=Hg;k47TctcU;ay7`a=dFT`Wh0o2{WZ6vjfHN|?h$BU{B#R~@k>Ydq*COCxO&&=NNsY}+n3CZh&FuOxQq7Q5~Rrkuo05~iA<WSVTiHd22^<CF_i!@)9x5y=<Ii_*|g)}XsJfJU_NSZ~aHXAZpg#K33hLtkI4!SxAP4--|cz1zJ1U01;Ch)$Yk;#Q-3V&-RrM=Zusa%K=Bh<TY#N97zo^ZBBKmqtqxH*T)J9m=On^VL}_d3ar^*0~ngyEU{;MYW+KT;Eq9yI9tyKBygQK!Qj&=`TghiiKt7!*6#W3c*U`RydeAE2N#%AY?^RTqd0pRvMI%?Jbm?NbsHyOzDb&-6O>=n*TSfI?5c$(Jcwc5&5XW@&Q5c{LpBWlDg~CoZ!$D4sQ63TQk4k8{0^lZ0o{1y$6+8Oe4hqyA$uDy}l>=O)E+G&05x)qI(gO0kEkM5yWv6N;_$-QlF5C?<p&qisEr`1wR{>WJPvBuZ-?LZ!|vFjqO}6~*x9{k#T-jn=2>$|j`AdOt!?`7m}>_JX=UEvTeDGbe|P^?~sX?e66Baga^kGOz+(*5dAZ@VgmK+~r*Gfvs-3<5T8dE4Z=|ouZwXk-s4a3awtuN;|6*cAcgJoJ(IJgR1yDukwSQm2C9lLp^V<tc@SGU=jvTv8kv_+*4rb=UWXMZ?J)g5DU_L`K}IMf@`VbQi{5Mx>=qVQ2@VGSWsR@^en|m*K+u9VRT;uM#7d&8jLN0BZXf8Ey}^Dpi__zR#RG0!T*{{e9X8F+X-vo9^QZ~XzQE=lT&+1)^|OXB5fm$Q=m7l8KI=oDiHkQcgk1k`bZNHR0T6QDs-TdP`W@7$`y*STM16*WrY{a<$a3VmeSM2TioQ@eLya<i`n!;_^uuS(Y12?+AD5-Wl4LfTpDWREH;LnU^pJzxLz;8xhwz`VW7s^K4#8$L2torZnR|r&g_e172-`enRek2OkM9$R5(Y9vr*HXBekQDmlU&vbE)70EI+uw%&=?3u~FryD!ha?%7o)rJK<uRXT|a;YbW$XAKXXlj^d@{rc~ImmqJ#2sg(Ama_^T4C@B5LZ~!tW1-$kjdj^2Tr}<JH;a_NIKR|MB!tL@x;ohK?3tc}WDIe$cBH#WuDszwHFxgo9zf`0U>#+<Y6k-eppY(cT&ciphS+lqMlPWI^<wcYa4N%>rky#fR9aQ<OpznD4Vwe+zYBk9%Ju7GN$m<xwGoK9?u$L^}eL|BOh93&oKn&<GV3M7jQj)j6Vs=~A>4BP{lkd2iHDpqz$Vg|obp6Rkq?k`)l*30(M9&URwRuj>lyCGNj~yK>d<i`we|OU<m_4!BlQp-~(s1MtIeU(D#w=g3l{a0x;U!rEZZnONyjC-B$n@M$I`hjoQ-(X_<I`od+iw#{v5D=LNhs;`19yorKT;qlI))tTFqi-c!i=mQ-7p(t1ZQX=u_cl$Yv16y&$kojWxqJkSU@-_EmN{4w%;wCLVTWPEcv3gvym82J!r^@fCa74O99Dqov$Q07j90U({k#f{=S`r!yuNi@++l^471I<7@=jl0!l5wM+?TO$Y60UeetKnYM+~c$HXC4e{1}-NV>t0RgPEd<5F!+!r6Cc!bpixh&r61CQ)zZ7Va^8^Rx>9jpgXEhq>p^46cx6!-~zRH=BHI+nqHZt0gkZThiKUzt}z4I>4Can`+3CuEV0mlt6;&``3oiJ7SsJ;x@NcOW1HhanKaE@9#|<_1y_NHjX6_)hmDv$7ID)ECiv1LW63|Cn>rz2r}WB2;TJcCew!~XUb<WJqJsaD5Z}eFoIMAY}@eE$hD+7Xj_p$8*nN2NJy<fiFgJX6{p?SaBhOg><@W+1-oH$L!l#qV3N8}kswcCMEI(_h4&ttZYQ8kewNOrkbTt?wf-XS{{Mo&;l`+5W4`aD(Fs@+b~`J&T2_nq=fdj<SYqnW<)H*@!f=*d9R)DbeYK5{a8>bMQ=y(I$=<L9(h+t>Ez?Hf10zYL>CvGBrmRwi#H^KOkKOB8@5z=s$kJp!{t^TdGBgs{pGv0Tl}?age^uyX2}#o??nY7<KE^J9^XXf9G%!cE>z`4b@1D(jbslo9=ZwCtZFf35csW83-5v)v2*;oqWe*!MI1A)y5S)@Iyf|zyv!p<{8wH8se4{ua0aoN{n1a2a5(~PBQ_z0Ki!G}(gYe&UVjE7?_~Wa+LXbDjpynBr-Jp5j4QYEIDOcRQn<F!7vmV_vV3EzTPQiew8{WE3&_-Ot`>1i}tF2)O)w)%zAq-FCCK%I<>Ct{5LsLT`@lEVgP;^OHD@CkymA3EUSO%-D(8RRhX}q6q^Rt!cQF5huC9;fn12Shac(>8@jZ32Uzs>9rd&rColo~IQ{)pJ|W5vg>7cZHwtfEwv@eLEnqEzAvmgy_&o&DMNVAS-8!X`#@_j)iE(|w!V)b-p2h)AKL8J6)YJtSE35RYxS`WeR@4@q6!krs`7^qq26Q&H6+!qShTukP|d%dDGq#2CHjuntZlV?6TD4Ay73%!_X&+jq-V5q4r+7D;NlYdx3IAE&v6eW2LG8+nv~P^V(fU6w=6QkSQvZCb)ua>plR$52q|4anq!(AG#6!}~m}K-VE=^5hq!zzQD_<z)g0b_(*aOopJ?b+Cl#S0I1Nh?{_pu(bBrpc|Yt3@kDFoN<LZ{ts9=(jPQcWk7H3(<m_g^T77=oCScC)h4~{912bLQ5e<u$8tTH%i{ospb`N$m~;VFsiX!;_IA#A1-3o7+#8bT7kTl_PxOhMnB5#t&+J}~tLE6(=_acSDG9h(+^2n9+f_qD_8);#)BWMx6cq+eziw^q%RI#Q&J)LHus~0a0HW45niPrAXq-7)oQ$Ws?*3qIG0(hr%Da*pUhlPip}&F$aio{>&5D6iQdh1e4=Yv-J}L8-oMTaGXvK{7L^`VH-m>!GTt_Zb=BtRK5O07CvFFF1nVj9Yk^#JIyR2~(MC`B#TSnDJJ%yKP5Un3J(2l^Cf+#9Y6@QbdOU-*|zY~pw;FCZZXyVKkiZ2$|ZF#RkjbI%?yaM#kLchVXMM;NQVJbi2=I=3}sF6kuG{gV{zy6gHLb?|h$#%AE>NGBm&$yW`uuL6N;4^m*!7k#O)!}SB1$2I?fsG3&l_Ib}+bpWP)b*u9ODnTM{=}cF7w9g{;h{z(a&Y&G4GYYN1@uIXkW@{ja?1XCyWl-x&OpZkka<+T^rL%)?TaH^J%_sh@I(~Il{yHkt4^$woqm$agopy=JU%C+OWn|3xVv_on4=+u`>XT(e82@=lrx>6k$kGr-0d{1-8NSX^fp@>P|;N~y&U#YJ$b(JNL7UEa`&IpEB`VH!|MX@lJ<)@g^hwG9(ov+c>)b^Ox^^uMB)L?{0@p)fNaAEhAuk}Z%~r2iB_!@zf4Xw2#F9A)s>;Pus%PT=%*VPZeId`S_0&-N=#jJG6}4i1J-K0GrRgyV#y%zUJeVDixqf^^wL3+8|(0>MS1Ypz+Hvo`H~_k)6KP;SQ9{s^MT1+HW{(80ojF@;JqmTZVIrh%d|NMQYagST-J6nn4E~&wH5}h9IfDAjs(@lnBb<e$XeFZA0X+V)M?4f0g}S@Eq^4b!~T8%4&KoWG9|}A3_WemZm!~Fme1`jy^XViKpW2T9Q=KkBH5BBl1iUNE@}oyu|K*byTQyrz=qV!Luq8cvgR{*SIuYbha&^UjTOu+xCPLbW%PLzCzw$Vccpsq%(O*o1f6Ks8JGYzyACfjx`aa7h|dbI2Y~+_dDaHn3?r2Y<J~G!3?GV4In?Hj<*lP&BiNg-1T}g!u!K<0XR3bwKncTYO*Y+){6p_NHmY?FmkD^}Wg4rKW4XP)jTofi=B>$t_5D{A`bBfsBngqzTqj04#p!?h^hOUe87ka?+U@9KSI!I55tb)YT1XkUSn<e>d*Svks4&m#X4fr6TX#%kzfOfijt_T_pP9A9YAZQ<*bO@AU1)|pghoT}#$fDq1F2!r27nUEi4>>Fl^(i81Ti_*JCcV(A#Bn>iXaIb%33-<UOi@WI}Mn(fsPhbFro;-2!_NZ%U7kZs=7vwy^+f#IEZT@-|#){TeHTnRyo7^%((p_LLEA*0@yd~3pr$EWj)K`Y@&K%r4dP3a2>?OZ7HQ-a+nY5bL44i)%Lg9ZL7*M*L@WPI(N!79-3xDH4fsqK8C=OG0N0WsgamA(nE_w=KdB~bxuITmE*)#2{E%4q!{{$@O`skam*L_<*nEI-3pFJ3WP21d(ykZd@@KAK$J-Mo2+Fxkz^r{79h=`1u-R#<yFU3g3RLrX2y?f%Akal&m~beNf?~bGW2h7R}2QLj6ewmfOyz*V8@YHRDvIPacgK{9Mq7_rO=bd`~#T`0G4OR`68X127FhWfu<Hh_HxH#$(c;#_=}Ti_|*4sFVj`^LH(^9k&RQ>xSjBB4_A<gqOyk^16#Nn)AZ32MYd9~rm;$bI=0H{ERc`9{0`{k(&i$vWL)Pd_LgIwgx$jk%i$XmvhR!)zsrRpEsTD4O7~3QFNQQ|$IQJYV(<cbn8%Z#fo&sI8x&ExoFF~I>1SbO8yYpc>}?nK4LRv#hT_Xj{{tL10KS&N6#w7g2%w->RtV5#%vedPj&2;`{e?xC6u7|od*oK<A<CssZ)EpeMqzfstLeK#n!q;5^cw9u952glRv9rr>WVv;qA{8?PL&QXETmzp`beShS0+bU_D)$k@9k#)_R&+1h=y}MN)g00ErPgX8;cs<d#O$2Q64Sa!jRlDXOJ#K12;JAHIRH7O~s0mG{|&JBZa!ij6R`4{x2Z`Hn+|+5YBU%cwDDcX?+y#^AABWU)tWF6FM1&rk|=>2gb_@^yzZg3x-E0kbdqvzaaCZj(YF5cm)Mk%VTV4Keo6)_tZu=>Pl$+kPrjZ86+%&N<fSLa(I5ctKo(yEntaSIcs{m+s>}Vh%D0#Szvc&l_Nb|6BI4U`>LsSeL0wj-@=6L+#EF?L${!)HGT|Am(-3h?8|=OYDxY_XOl7*SHy>M*?RTOPR*-mYo>+Y4(J82xf^F1w%~bp=#)VVyN#%s{#f2+-xAR8(Xus^OI7_S=*j`2Z&?gHjJ=-PR<SQp7<OHh$!n^B?h`qo1!B9OT$&7jLOL9;`dqSh3fk$THN0$0PD6nt3DcNn5DWE?`ak6I!AY+Oc6-qRboL%GMbu5;smB~s#{bVLwM41g5b`uQ%Z!HAAih#dZu<=Ig%R9;*K8@%okB=^d&!eR3I=f_Py0xips4R(Q$p~W@R3SXe#>9iL<1YeIFRB3#<-n=dhV3OLaDt4r?Pv17s?dVIFT+8l@$ASLg;l|H|P~KQQWYk`)WGpu#`Y4Ct5wbzKcre5KZ?SP&MrZ!AWqu$XD{lBb5T>9miA8(uYPLaLkx=m`ipgvGai@HQ+;@P!Bv0`Ca)wFdCk-#B*^PGd&md)1qLLd~gGWpzteO<`L*IUFMK}bnmPDELs3mqYh`O;mZZZhQTV7@Ol!ui_j$y!xk%Jy-h_BS5bl8T6IBB4vf-fSRkM0AWZz<N8|x5^y>prfG6Uhf&c>vBNN{nM(YFIlYsa4T$WTC6emwD+QMDT!491~<y)PZ2>bq>MvwQ>(PPp2Rd}5AwzS$k)hfv?SK(Fx{M*0t+^I|q-dF}QQ8@|^kS~HVRCa#X0ttpV&{>|XO#N^vVLH?#!+}KdcAV(tCa&^C>z2YJpjn#u>4shgSL6fDG0JK|l!tRc^4FFuo&nL`sNA6Z=TJj*gVFyyXH=^)FtWsprrSZhf3?40w-aQL-i_G_i@Ua)O!7$q#B){?5hf?#XCnPag;-+0j=2EoO@+o_&vtkqV3;&^uHi(;GKg13X5Mn*=Em58XCCOUhXlkO9!R{!S@wJ%KuIgH-w=v<EJAGSly@jVW3Kj9F`rurzqMHU^*B(jyxOSEC&XIyr-4nP1$rW~Hypr6Z`@i5)2C~R4EJFNsaHrpS+La6`(LVVds_I3^vR>6o0Oy08`{Hr2gSXHe)669-%H8^4e*?au<t3}K?^W9j&;25(<eUJWDVTNdG9i7om6jmP2Lu}(K_Aey7@yI_t|%_S}$>H_nS%j*pk60d2Y0e#+P(9y>FyAl&53i{}zBcLfrxp^j)k-PSLQmaG@c{?1j=eLM-EDRv_sVqAM4cmH@(m+4+`J0%8o@8f+Y-x$?{D6wp7n=xKk8j1{#xdi$KQs#)d@q8(%%PHi%d-Qwl=#?PXSFzC@qwbRfw*{JakJ~`me{A^(pJt_q_k>f5um!LAM`W4D}^~A>BB`WMcQ@>Q8r(M$G1p0Ts6*BHI9UUgV|JTUzni|#ZAidQP`1_m7+^d;t>1|b3g^~{24bk(3Wf0P~nAMV+z4LQK^ZpX&_n_$;sDBP1Q_ur*Mt4l3-A`d!duhz(6kjDKW!exrJq+8~sr_KM%fW9OD9XzLov@_B92>#MRU5NK9S+K^qFB2;7dkyhGqX#;vBN&b=WB}9yJJXEI}GBy1)b5J&&bXnOt&HCSQFhYz(gPFl?|3SjixPowoHNLyzYY+CW)hF(QV1V3`?8Q(rC7$t<UdyeGmNUS^x3|`!UKy`Ck;dhcSnCim1_n&FBS^DK@!48tD0FL0h75>OGc%hCPZIWASIcL&Bf6F8|B{Xly@1P8NBQ(Q#%djJ%)~W-OXBgEWeRdc({Nk*;ax)pw)J)JuZy46_eiSn>GXR>VnesJ#K55<8Q5Z00dEhUB`_`9vWvXeb{Rp!w-Q`xNot_KTo?RuG?$FIN8n4IV_@dtP=v!h_y=(TOZBe<<|cjb4PJbisxg26p@sy=noSUATG^n5`P2&F92UK;cp>IqYfW({`r$A6PC7t8K}pDYHIH(`5kGlHU?5<yKit>^89+80cnxts0aw(e~3xl*HTq9viKa5)4Jgqr}0J8(!*R4a2Wonivd4LNIg)ZZ!PNO31m*qExc$k|yMkJ$5t#ZpZQ$Uh7tWIgIL3Et$uJY`+64k@vohhYEtw(c1O?Iwrcxftt9!Zl3E<4{|KFT{Krr#635JEV3#mkq!lED8oK#7SrPHfMuWy$pJ^WAeo)HuyBuChPvPsoQrih;dN0^PKgik2CZ#lcn$`ujmN2hO}T7OkcNf)p*0HkEXs06%X7E!`{6ghqYtd8bEeTkNn!o?9OtM7a21<DNu2Y-my_el2Zyo67?}`7Bj%`}D4iq3{xV}B!k3)C-VqMl%Lh_P^|ebAg)K!32QtZ0$RCV39=}Wu--eMYTZ%N$YqVG!=y7ji3-wcd8rJ7?7B=qpsrgc|>;a@dqU<6X=^I97!gp{nayYEy5tA?y%mx|TB?^7R>;Q>dAH(5z%ElXEn*x3;CRlH+SKLlErHxS8rbdBUc!O}93o`-+<Zg5UB7QeqcQ3j!B&l+=Pr9_$(2rJ3tBF1;Ftz2Ok=gyEj~--D7sRnX>D5mgd(DeHee`pF<xTNVy(Fi``AZsh8h>^VPX*%ahRL-uZjVSFAER_xH1JVzHU_~QD{;W<kWpa5WjbQu5+HXN1Iu!SL43i&3V%aSLo)$PEIzaRX!0Wotzdc}TI2;=^21lcp$N6;y=H9sD$l6y>e0O5ixoGkeOwhB;qr6s;vyo);>jX%p>|0~Yx80-OX`*VQgwZoBVhu|YIm~F{vG-#$AvqT3heDkqpO0p2)j`LkKEZ4Sin~3AANnr4|$V7FZ%S-8PB1o5p{x*m1^L{SJF<fbUDo@{W-us3CyWlkuOB$rD?~a%;+ZIjLO#FW(||&hkenZkJXkzgYCgS7Sw%!#<U3q@{s1i#)ob2F#>;WPhZKAFU!A5*``LFH+)CU;x+<5L8~ZfOZ)f*yY-_xPKNd6#j4SX*Kh0$O&Ai^%sq=`13)+aw9o*ieq;$Tn{HK{T>m{ZUuyVxHC-*X?OT#4SxEgAD>ELr(Tk$QB>}(-c8Ah3&I;+LUX;k&i!C$cz-2gr>Xgu7ylr@ua7M2WXS?ku)QL8r#r0juwIVfj%&7D>Z-yAjy-Sc_h1aReES}c4$uzivJ2p1Jvv{6Ide)Rk(gi!wh=Lw?4PtO6&sfy_HphVgF(wautYLKZ`HtoX*Y1lmjwnCDwGnK=d{{2&NdBN7W_?)WdZuf8t{iJI2tS?hoSzy-qT9eq%l$(-<G>rRh(;<9Ks9nOa@9NB5(JwvG(pl$EW-aIN5a|CY?7IiX8NwavH1#n<wG}t*wB(3Q{jRR11FcRa~o;twpeu<qZ%%pl4Y11Ft+)tN&AodMRYy(b_<$64dtub`ThnT3^9iBI6S9monox{3u1^O>LQVt&8Y+lyR7<?oW@nR%pgnBH?o<OpuAOQ#PLOaT}+03inszHtRb34#fL^&_Y{?=Lo7uJH`c0!LLh<?<+1Fa2vHuTf*44M3}4UAX#<9+Y_2;Rsy-x$dRjp_{l=}V>f>bV6xht2Mnhw+(NfwWb|kIsZFa_emTZzM<%ucXihT)<MuWW=%Mx~Z8w)V^#7)Db!|S7%FH(%W#i#k;5^D6RjiDDv9Fe||G`C~yOc*SRF0{U=2mPSsKcp3FW(o?rhZJhYr#PQ3QjU{}NkOjG*2fM*+a{dnh=i5WD~;qS2+s-!0>cya9jS|})5)%kaV2<48ij2wi_9ybEd@OCYQH9`k@;$va&t;+(7gPnWa*vvMnYzyt*<m0f88fobzZ|i8jPk(8cjHNUfXzMOF?0HSr*k35jG-|OKG3S9E4?7TZ`kiL->?~`GnZ-*`end)}5>qX7lA7DHPT$ohc%xH8JHE%faXp39E)wi`R=<Ej#v2_>}sL0>GY9f}hFRIv+laQL^Q)`qcEomC%l`xklEuD?zvHJt;?}#L?S89pJe4wOBwi5Cn6Uy5y}#Wd_lk^%(<~IdlV9s_PVN)0Q2f;o}K|55@TtZLR$hH_N8GoYcE+a}reYOn=2j1Qe*%0_FXJI1MKs7DVSxo|c#fgEURZNqTO*Apj3nMe42@_lu<l8c|qjlQIbfOs5_l!0uZ7g+qmWn>}*}$j~=;(@6OxYCR@%$iZmjj5w@9ncZDo^G$$A{%?WWoC{p6DN9_nW)GkTduK?%hB9LTR0;`G2vhChAg(9^36*Algu@w{AK`4Ft8~pWv&Sh>(9RkS3U2--Q*$uq#m*`O%SGHMjnq~1Q8@=f4yMf9Te+Uzv^tgZH*2P%L94+gYfxqo>khr2Ek>Ab(?KV@wj#d2sfMV`oqd@TGOiW(-*I4){+s4yI%*-!Cx<{u^?Y2}bJh%Y&p~M1buiGH_DG);zkdVyD9$r<i~^XNJ^jv8ti*)L1gm|vAb;@6A-mw};KXL<;ns=&jZHT=9+YA^sek2)uuwN<IELrAiHNyb;|@+Yt$!u5H`AbYGOexCbqdE&z=G@=@5fB=1F|FOgVmr*s~)1LGkL^VZW}Sn)AooQZ<7FWN5CuDc8U*l33WDLfXarnBcS%ZHt5#|<g@Z(z5&0{Vajzob8GL3+w!VRR(fMB`>1u_RwkD#MnE`G#AHRUt}YsXfOt8VQwH5=T-@8BbWKhE7sCve1l$R`I)jj>F)!W<e_PPD@KR^y@~J#yaY#Y(1d5vInaCn{DK1PDbx7W~^hUicFNfyh38hZ@x|@kH?e#3s;3fc|jw2PeU;OSRHmsL<?=Y9yE=hD;mMsHaD}e0&Ih*qd8lcMo%N_~7u<7M!!EASO4Y-fRoIN%4d}jgYl#SHqhE|aou)}VN)vTi{Qo=|U)7}!$ZZ5@y|2Hlb+4McCVI5Rel`6^M&Jivqq#)rEWM|`K3Og!)8kLTdfI73v;mxdQ)xk81X8Q`p8xjmMr}o^=HyzwPZ3mg456(oKs@)Whca)tU>7!$;5|aVwgZ%nAp8d+GgvXtQ0*Gc{LYSDwK9)%oshbjehpZ&Z*aOqn;?z^`8M4jK4jNx+F_vkOIK4(&9Q?%Qe?F;w-CuR$+M5)ha|i<Dd96EIQnCtl03buKHMg>)9%$y3*2dm(B)pO%KN{gwAqlumFlhxc3}l<f!kWBw2G(?A>gQ9da()DQq&bzbXK<N9PqqV`C*!rNn@)F<s|q!14#NQ;4ZMXcliKo`Ht&!*F@gZaUL+Cl|19xsxbH&a-IyDUfRMMX+$d_9VntvZ+WU$`{xPi{cLB}^LK#k+T#4oJy%ozX$2KY5w9aYBS9J4IP8Utw0KxH9E)WVj(-e10vtj~8vaAi8_ue*+zeknE=XV%TNssCD9OHcw22IL>b<f?1liDI)wWkPiPaWR{5}#_3+A4XZX{LNuni^+k%~5zm!mZU~ElpFOW&=%iJU=Cqd}#F0r5vFewk|oN*3CK57TQra9@E0%<P6EskH`Kwbl|t55})yso~-c=uuVk@-#$LMU>F!r<<LpVQk<E3Fr=NL7w8A%&sG40e6#NFt<R)8`gRYkFwqJBS{Dbp0gCwmB>7^2vrdD}>hsLl1rytG&J(4C<kafBa;!VqMTDH}=M=XD_Q?Sj00dJ~r=`-)N1&kM7}Dg$6bjR=L8I!Y-bIq3ZgvAmksnhZ0`K0v0K1wvKk5uXg6#2cp^GX%sn~32;3+@o0!QS_W1?MHpnb_Kvwb&Kd_)0QUafMu!$-89aTeiQzMTi_#$7RlvBE=g9}neUCYs5b@OV7I{qrDCo2!gA>R1~6{lC8vI=Svw5`sGJb!ZE#<~;|XJ_LngJ<cG3tr@W<R~MYARG4+frMopNjoVz0S47w(xS3LM%`+H-=^GB5-D$$qe-aij$f|?-lqiw-`ohzl0%||aCSpjatm%CBfOV%>SX04MK3FQvy?t9W0wGw;!uZncz(>lgUpNB>OIuSJ)Tue-@pJ}1+MpoUPI7smfgw!U<6JeVPSL6|sYo+&JlX2rK>b!uGriaeR}`cQChdzN^Y#Hqki;MIeu0}sVN%SikSQ#aY7mK=!(UPt`3*hbC$XONci#l>epIBDc#~hfJ-ZPgfj`N@#3RFvO=c50`XiHrg2b#ZVIOG$6tc&qy2pjcQoP#Huxim`u?;f+ORAN3Xl5U#BC;b67(32fO}AD<wlh#XDi(;NtFGZF=2w4Q+d;LWVyT-oIqPmox{ottbvxw{H$IoL<o+moqs0m<sIXcc*Hs3jj&gu>B(5~@@Jnm#yIp*OL40-l_F+24EkT?qTfC5{)M9R$!uzzkvnyyI0!F`_{B4^j?Kr;!PPwF6oymq#q~I#(CPvm5x0g`0hy^>(>Uu>F0rdocF`d2iC@w~^9in%Nyxk%Jn>kUa@YRZxHJ)47HuKc2PB?*CuhC4jP3o5E$VSpap*K+lw6?=m3y44j{Z)O@NPg(X=inwj8br#u(gRJbX$c#!qXaZ~?4-eU4}v!Z{o>0Fimb&IOjc)G=`(bZyj3UJHtfld80L{WtaK{vs{-+sM$5CZ8<d=PW4oYJ?&C-w<_%|=#N+gi_64S}oa$^uHqHdEM^RqAMn@ZRwvxp9VDP<nGo!lu7ea@#_A!Ww-26yk4iJn32=h6WSd$`ti}h(~lv!=CrZ`FqM{jde(~MKo?@-p_nQY`z!Vg@Ndfr1k0i0|ewbrSyy3ETVbRJk@F?Z)krHfa+8Ih&!J}}eCnS>9}Qbcyx=~aVbo5aCffe&FfHMfofIs1p7XnqSA?wAb(hoG=T^X<7K=LbARAp4I^9^Ey|&TDcMB~FCj7snYJpH+i|t^PboK7sxE$?Gm0Eg{9zglIQKN&YSW$^J`yv5zt{B#=hxG%AF~%K!|SpwzPB150_lAwvz$Wl-7I!11@KeBuLXB8tIC6MJwKDn3nKoEDvyGKks*CMv2YnHJC{IAJJWr+XEE>?Deuj|3SNyp-muTyYTy-~P^P`<kEm!=Mk+Rb7)79?XA~cxvzh9{5X)HIJZhL&iR|x;NqKx~)&5qwqiy>lW~Y?diFy{e!$!gQAimHAc>n1y*=afqH^u1DtiMfXOCubyTkR^>vrIG$rCnVLul=*$KGo1&UNmuj0rt*$pCUYha~ku(9k9EiXQIO8-991P-xHd-*dU{GrxJcU<qFu-}v#Y7YU3J_+d3e#OLGHS=oz#!tEM;HW{Ap%8{o!O|yg5xiplpXPJXtZ9DHgUw;)UA<TG331#wSoe*%O{i4oga8-@D<`$BI@|@QSh5BCYMg0en7x{G_(1kQUQWIP>bo@rr;-puCIDq_$-+$bvOwAeL7Jzm*lf!TK5EpcrQruoJnU`pOuB?LP(>9F&*a858l+pcCI+}}EMrPJ+n`!_WONqR9bvqImSE2gRu?J%rK&ek@6)a|D>PCyW7)ca0L@M8u!(RLP8*$=l$C*D(1q)}LTRgrk4M>;AcEiy0I`f$ppI!*NKY7W{h}_<L}Y|vab~EQNfo|5OQo25-Nn;Y8;ECSMNk913(b>H8Z!VixG}ubgMoq7$5Q04LqYDPtBAG_j>{x5`n`Jj)|!8T42``orvf$Gb0ZaY5Tqgskt4;3w3sxPIAECmM*nEQ4;xJ~@CGAGN<9q~+yjZ=-EA16yF%b7p?wnCzUq_n3@m}1%+S;to7NRM4TX_4^AA&ZX#i8EKt5^M9Gud2)yCb;Sx-mQ1B$&>sxfT<sM&qhDsJXGC{YW6xd0d2QH3*i<czLzi;eo7*A2|UPC3j5q#w|8N$_0PPF?VwwNn;;&sA9lwze2zG>p^@{TP6F={jviuzIZoy1|QVt<0#El-cf{_|+!27&Oqh9EGNh|LBl<bUJwfZX#Ge?Ay13g>)7j4QGZr!&^#;Pa(aIgm5c!Kv#Kf#pYrKNMfH=$M#fIaQ<kCwI&T1;QWjHFQ7b!DL`Dk)OT??@eT!wMs?VzoslyWX1Ol5KS312kF`UIXYn2{B!?g8M9PAiU%w_gxUm&C>n0~TFns2xX>9iHVE+9mqc0g*NV}}oeeag>i*a-%$-<?I#aX~jgR7mFU-!Xg>_>suYQ-9O^^qx{>ERyWB=pe1z=(|@2zT}(r;6r#oJ>1JHf)V`7iLGO2`V<ELS+W~sPMGXlUca;c`7XIf{0qKu`PP2X~!$poilsWj-f4ry<4_!|JkhWxw<nDB;9nytKE@PLF{I|XgIRgZlcf{rpv3SgeAk-!(W{@ZJ)p3ipIM@`}~IeLycztMSP>O@qZdBhWlNIG1dg$^nL%JH&CO<aE4nNzJQblQtAeB#qL2kkz%F^^eYpxt*7m(bUIYoGzN?zDtZ(vNmz;3fg>Z=kcg|Bki$qOqeREdm!SE)GE(BRp_a(!iHtHvYm;|?2lQDpVbkS$mL4BJy|(DZqv4*t5w2j(KD9vNgK4@5S;@Oq+Mq_+y|8^#BQl@)BoO%vKv1wXsR%f>2d}T!-YabsaY)Z=vpyjl3nn$=_YZkJ23g_-5}6krw)2aY()5xiiGiHAZPEj@dh^6BLXtQfc@M4<WU#zW2hXLzjtJw{q*uK`S>kTDhMx`U?>hr-n_QkB_k>UBM{{B?zi5NNK{M?CyTeQI=Nd}1JmCYFTn6|rh?|^v6S$=WO9`vLLMi`R#TAwe@iWF;#M10tkgp>N{^3-EVGE)m+s7MbRF8dug<5;UUbxb{9#kp@%-Y7IW%fL%aEPa261vcAT#})n0wsC2VW8F^Rj@L15eTXH2yvPSh>UC0>(0iCSzDK%#)2;~s7}5&4ImETxm+Dz)=RI1{r|PDjF9qJSpzmgm|M<x4!iiDJbqjt6#Wh|F6FmMlXAqps}!BJJK*G7Vpxwtg1<l5%IZO9)EeGZdiUmmv+Ju;>j8NWq6_)ss$A(-_?G$z*}ycpK4s_at}eu>&wc?i0*N!f@H6mQ+5_Nr707U&<O^&i`z>>J+FJ5+6A0+)*;=I(FQ+B0wIBp!==1eoM-aGst)@C!bMiM@ts9`tJKPj|w+kK0r`wg=#38~@_XJMFw@<2h1#EaQ8;+pN9Ch(()-T6>AIxW2Q@SpS|5^pa*3oE(62nsPXZwlGft$2sSc(mvm%YVHX>3i>8^FL62FcSZ{n2?1ieg$54f{w8-E;-Ol56r=?@C>QThydFz&^NDqvZI{D$hv|(7N)Zg9X>JN;ALQQn&bE`kg+>IhpYd0lsk~oem2vtv#^iI6bSybA(D-W-+ws*@?VnzfUCk){#LMgirzgIuO|(fw5s`{ZHX|-VDsXF0&f^B2eCzcQcOb5sT(kQkK^M8%T*^Q;;C$V~0%H=OX{p&cwZqRU3SVhL1f6%FVd(Kh&DnVV&96!$PcaN$1^8GyN#sx$|)7ES-FdXSq%Y#^$pm=oCek;om|wSg2p36tE9Ofq_lrw@I@#cpMJ9JrIBC2NG{%-9kKQQX8h(0KZ{OhR*w)Tmr!QcP_o9$2cBxzH8n=q!vtZe)(QnC>5}fu!$**6%y#;mFTx@r8;3O);0O%3paT}@PdNq17J8@XDNycex%<b8ZBc&QjU{U3MbU{c<-B4S4T;hrJ8MI;$aPF)-^lD$y!IF;{5&_o6zHE*k@Q$GdP>pfZ58o_uMK+9=v!InIzcuqDXld;8`f?@l*D8uWUW%l>xy<szk1;jGZ2+>(Ld0nWSkc22_Q5xv<ayOjfxBBb`XrNQYDITpOgWVnxdWvXI0Eg071TXgzg42G+>*48>J)Plioy8pML$qULE9!LcRA04j#eV#|uMR>T}IfD%k)k|k)rP%xVoUyPY2I-5oZZ~uu%4j86C*yNjAzR6NdD}*7jy)A5g^E2oSSEF%67lyR5RhZ_!0gX+#;*bHV){(FUJ+cigy4n$-+!F5ILgfmWf4tyVRUek6A)bI;{?vZC*(}u;b)9qDHYs(r@;B;@A&Or_{HxX)l0%4=4nf>6n>iI=d;4S}y?W#p`N-->T2l|&Id>c$M-F%OcC=U#Ds11%!FVbV;E7H&V_H{!hUvE!^nrcw59`QRj_-)mxU@|D*0M<lo)p{l74aODZh3ccyd}t3klDxtTz8_2uQCX1?)x5m1xZ}ir7*|0o8b#Cx*n>*W(3s_axfBRuzy9uG3EmL^1t6iA(79yA(M$=S;UX$)zQg^tijoPuhdB#`1q__*9`p16k$iMjM73`IFJFu4f1z0K}g6Kqflb#kXBdE!2O_2G5M@_g!++#Dn?IICMoL2*9a(`M2EmgP4xj|%buyroSj!n^6vEZd9i(U^G9=0^OOuIgK`#J9H`PlKt@%$3;aYemfMY_#MbauQGk&0wnvcfc8%^$)6~0G-zZxHonQ>c@I%_ywmn948BPKPrzW-_uXqjr&ZTTPRy3=eG}7NrIma9eJCDCR3V@S~jH?`mF&-jCKzkyEkRi~EsXnhkC>7C>7(}i1HhpDNuk|%w9RzLP6UeEV9>W`M?ojwob6#eJ6`Zy(TAyybCeS$R9$$O;i(60PfCZ$2)>glGkrMkU1XR!o6#~BSjI3X2`hlC@yN2Z*4{3a`a^uc|)pd58rt9J1wpUvM(6W{yJn(O@+OiQP`&fj=J<P8xd9DK-Y0&|KWa#Bk0P{Wb*fG?{UPJ<2%#qHvxyce5W|!6niL2tzsHkTq+(0q4vl+xnIv&o+%u_(Z5jhR}jj{Q?t9s5{(#lFxLE|0FbObHBA77f=U9pC1hMBZ76XKdMJ5S<`c0}N*E8kV;^GlMaqnnr$_GG+v$@r{~Duj4bAEEcf%59&@Pq0jiZsb2r$6E=-iH0m}tqdjE=OojzCdN08D3s1!Ttqhk;7YlZr45Obtn$T3IFr57@of#vP&qK6Xip1t9U|k536Txt^a2SE!n~v$+_4b|Ka^QE9V$`J1&mEORlrcJiMb}~NjN2o`B>Gy6VMo>ex|;~?ABysL4dqsteBxqrEZ8=a(T2BjZd3S3$NH|H+!eGMSb9)ErWvE!~~f5X4OYx)LPKZ<ZMhLex{iLR%RD>q6aTyx{b7{#gVYcv0{-jn(MLEQ?+8tP42FRp}xRyfK;!cj#A`Ej^nOk&Bu8H+u!7o7z(J>+qw|8havA?N}5|5rk4$W3AFk6#%t_Db<iY3$o&jXLrSKU>zRR<=a;nlkiB4$h4P-rCUopn7m}cj2k7S%{Vd<oTxJ(0YTJGb_I>X3WkALIBM0C!K_gjcxgUS5lVqu(rmf;^-*nT4vno~GMiV8VsSPoooJ9lUH%EjxBcW+)LPjU36`NRKy%t}qi1iSIyw;{R8y6wi+o>d);Y(Vpn&U2GCUAk&qCd1filDXZB-MSIFFyWJBynP7DBjh%jl2O4!pR?}9`8kWqTgk>q#`}P6nlQ7`{k>n18EgxR?2pjY3Jf6z%{F$Gv7TSntIV(t9^QAI#Rg{V7Qc9@S{?2X3d~vTah<Fa56kUeHwWjJ7}t*6haB3NUjw}8IAeP+sDlOIGSqWW(}g;Hz)x8@eqrnvA%ya!3I7?OnxW+CMY)s?@LDNo`nM=OfaK1=Up^0p6JYN3V{xJPB_0v+>G9+?ENnv(cVxV<jNGLrKvR2Bzt=I2-Zsb!twKx_Q8~q(bwCoa+n<2Z%AFG5VU2=3(Og-kNZ_|xpXk)(rPJjKQgY)$<{_q)iS!$yD~X6Tmh0hsim(|#k-h&ZOA^WgF%$4kakDz^dT?R2#i0*TD|}i=u!g6mfV_7P`tG0CK2TW;O_NUcz|bZ&D5wDoOnvu0Lo8V^&F!Ouq)Z>SR6|U=-3e^buckT&^5K!n~=SR48;Bf-I@^E2NyN}RSRYAM88e1&aaitilyey&4GB4I8OEc0X2zw$wMddfNm_#zVFG95}b@;KXw0DYkLm(kp(6F-bo=NYi@A$%8OgwNROgu6J>)d!hYiz`%y-Ib%DX|&^ZH+FNqDCvWs;tx3px-AjkB3f^GYJXh&Uo(fIG47YU8Wq_<*z{zGnnAHIJ0A+uf=g{k#@5}eeqf&79`SPnLG`%f3A7bJ!Hve*f?NWtJjK!B5o)QFCCyH*_pQyK(yFn5n4mTF>1ikP!pAwuy-%uL}rqa3*rdkY5NWp}cilINne1ars@OLk~+@Huvd*^K(A+D%$xq;gf|oG&bn6<^p%X^e3L^Yh7q6K;v{#ku}vUBQ32dmxi9mT!prA&k>)w1q%bYp@F9a1xT!3tu><*q6r}{ahH+C8tq-@1G|9Cpp}?8ufueje^b8>)QjxstMq;u=5|YWt~RfmGeZjBwGcdVk#H}R5|kad?L1zn1K9z7P6f}kh8w|SlALIhQn`Xy37Bg1{lG&nQ|>6qCPk&O?dh?EvDWuM(tRz`ho=$d-aBkd@gcHqryrcEfv1iJLFx~sQ;Y5h4Vt@9SchBx9hJX9O@UvgY0_64<><=CQyfCSpX78fDwl=o;??lKvhVrC+A9}GTA{rOl*EJ2{r(u)revK^HtDiORQ#ryNt<|nn3d3jP*0L7N~Nq5{3DmN<K=tWdC#lmTKxFo?b!tOO)Jj?UTYov99)1BUHqM12&@)gNX^#ty#LZEX(!+)iAu<39>D>;QfF;iBh7GfBqYf=VZ<GS^#pNWK5DZv54pjJTVfERevmAM=wL`UmVH>IxL3bDSO$)iSzY%$Blk3q5>9|?9_E2Bn$vJ=a=m6jdRI30uE(V{fLk#gEaspc}Vkh-;&k%>xXWv{SZ5Vy9j1m7!ZgV>uRNd@3s)jAD&rpVn^DtjUJS|N;f!<gV<^R#Vkb|t}e|vj2|m7wZ?boaG9L)#SKy~P6UFrZl%!3Uz1MSQ)ofB{{S>RO5CISwG_e5=Z|^6H>;jGKZJmu@uOM6;{{<s)1=BYCfq^7<4p51jWnFQ$Ph!!PhM#C)(L=GD4v*J=_^QH%55o<9zdW|hnHv2P&@w(XgZTLF#m4QDkG!}N2ss01Z&%q*Nu;OW;-cOu!Oh3k594B`L~II7F^D`HHDg4ElDuDa=}0+xsp)}V{iU<NTQ`p)Fvkep2A<M-AZ?~XE9)&G{!wHNf89mK;)=BF#?G@J@i~NErjf^Z{O!%Q}v|q|2vLt{gI4t<icuhmFntGgmc{o6l^Y_lgGYEXluK=Dq5Risl-dM<uJ7L{|$Zf``IpFAT?vH)vF`yl2N|aIF6>?$)$6TDG*&$a0H58X+B2KOp2%t0PxY(a5OQ5VhC<<%0@zCVBfGW{@YJ}0R0=pD@tZ05c{`{@o!`N+qMYqx`XfT-n3IvOOl8PpIWLJ<my-I&9(!z10w|Sr~iD8Jtt+BE}bRySTs_)cZATve~~GaFm_~?(Ep##_;Dwl6uuW*KEHqa`Xft!_LURLcmEk>J3np7)Su_;3Y~D9Hf=W_eG|5e?vML>`=yj~Tgt~F`%q5#UcU&XPYoxe`uunIFGhcTNyqITG_1on6g^B3^5=2>>*pS%K3&(YACbfaeGZ+z`Tppmk&F_?f6w{NmepgiYTa5%8&N?(9BCtMBW)uNq=9H`d@}XoytY0<BYF{0k}#fd+Geeb`f7;Dx%vUp0ezlh9OY!XUS5#Jr^Cb*_O?vsYSw3iVq<q12*~FH0#U8<G`Oe=Le(hYd~QjaJC{BB^41!{r4RO+)EbmbB#ilk(@i8W$=iW03IqaORP*?x{w>vLzB+Z))$Urdsp^?-g081`-rT28RZp^N4OW&+wA!|^qk|H+%x0>M_Ia;MwM`!9jImm(P0ZTI6f5cVV^U2(9+hV@r5h4|?8&uPyfP}|%0M7qhEaE;pTvUCNi3s&1_M?juGkRs2m%BMtJC~9dKL<)Al9lNm?^(kZ6`X(TFf3S>zn0vGBRLCSl^NkYwfzpNsDeGG3F9(NK}*RQkvd&R%^FbG@rE;pYNLT9RlrFjj}6I(cai#kb9k)lV3;tyTn)3dRv$?LhqBu#s=s^at~0%L3x&Asz6+A{}VeETXJ2Rj5blz#4}xE9jaxOMYXI&-16Iy1q=O0Y_rAUW62VPZkt85s2|&HNz4_*)#K5uMzu<Ps!xoWOlD4*j8oTCv79QYQd_aHwe4k>a=Gw^E^9^XD&FjK-mW)w(wIplqG2o?6HJHX>gC#-<&C2jBxFM!AXNy363VDLSQe;SPZgyG-J?j=-K0dHv?~6@f}*+F)ge*MCGGR+xP)9THN+)!i7uB5b4l_Mx^_WV*VZa05z?BwYH-@uE2mJK`#?nP;s{9|sFl@5&Zsoib-CWm)v1g<7B!EEkfxVaqgn@7uVw+lpmXU%0&byS5Kl;J+rdR{qk<{}*$T3(fj}El^?ZDAmO0~=Li1}~))=i>%CNa92A9y~!Z;FHX_9J7x^1ckpR2ZY;J~r##lf0yv~eM7?e(+S&n@u@<H=-W?kAyf0+J-%&Pl3jJ?-fe_jlEVRr9fbCne1zOT4RH_vxJK1|glq$|OuECp6;MEIe-eeRS=Wggs)lvE;{+sa4V>d&Z9Z;KX5UH}Q<k=v-EMB~8&$aY|szs<j4}+ciq6KC?Rk-0iy&K9%0`J3id_{QbvfVxwKaPJaKD^b<J%OP9b}M&#|kt^G8D|0lYd&~j)$`$2&4_5OGDVQ{vPguV@5|GQjD<$AU7{Vm7Jp(2tX!Vq1EIz&-aL1g>wM_=e2nvE0{sU{;_y7T3`X7*Y#%*t-fAkD|7HN$LnF_;VqgSl8^%$SA6uo2vZ4GlOpXzt_L4ON4M3lJtA%7+gsC@Ll<AV};7iq}uV<$N7$!Uhk7Rg)M~e=T92-V=>`uxC5T-Nx3Y#gIM4Nunf}`y70(5(wQy(zdbrQM!ZF-9NgCdJXG4kC4t~I0o$MNmRs!J1WK*DTu@-q=;5+ND*a`Z1iNqVKBI;lMN`<jfUZsMOqC}LxiZ6L{&zc{OLJ4T@6tyFs6`*(3O%p6%#rb@}kzBc%n@1BqmK(H9^U~Ctpf?S6e8=ajg{V0|PQm7u!`*qA+4t7_j+7)v0B0!*o=a(}a%FIMt?3)!0p?f=$ivcC{~0gUe7rb}oa-pj2X{<+t{8y6sHw9c4xJ<ALK4)y#*BTwKVIk&(eHQ%BHcSYl+`!=uBV9pAO5Z>QUT>>d8#&))bTbp~An`t%(2A0&(7eEb}3Jz54<NZs@vb<{s}WTQrGD#icO#5o2RAUcxTsU9}87%sKR4n6wVrmRpX`jc;8N=M&(ESpBA&pmbT7aLMHC5$dU=lwWBM<>5;k5ImQK!55SM-Ah%yCIHP6Fp~dmdx`R!gm_w%k6(T>Fl1q6jI6WKP~t_-6`XfF?Lf53mZZb`cnwK=SC_!Muw21^xr38<mZ1<0t1DEj0|_-0blG9g7FwuP`Vm@93^6LF2cCjboJo_W`9-@_b<}a<81erG&0Tb)jA6xY(zsSWGPkB*;eT=xahdxAR}WJLxtfI3KTRGCN>-vs<ncs)T&{r5CH_lgG>eV0Hj8=hzwgxr7V)Jbu&_f?9_aTSxyY+Y9LVXfI10HF=)U5qfO~F7hO#_x1CDrF@iidQH{~PpI<7^pZ9}sa>!qGKOKboUeEcq@{ZtMeukY2<u_%gAwS2DmX7d!L+>%_5r!VV>L-NoJ?h-`s~AeC<8&K|MBc(CTzD|f7@wW_MefM;_6*6V&tq)}-TUe7@4Q0|;XXNMlnv>}mhI2sl-ti~GkhLS$E0$h)A<}1zR0otqep+I+z)4rwBL)(aZ2w_Q|J9Rd2T;`ejHiGC?TExAK`m{M~gdrmk+n8I}Gk!h1?Nr^lITO??QHxP6SZ|4pBu0i3%nn3nC2@vo@W1!(F3*MvOc>VDjD?2(*dV=0X#}rao2))2YEpp<xrrFwxu*m^8`+#aGZNQPDi%FX6Ak=Sw&7Ocf?z%|c5)JnmQxwAkvpFdB5SM%P)isV(xTNSBM?JS^So|CX=X>c?U@7+ip06m^cTicYl-%kclB##2TTPlwSQ&_N=45IulBU;q(t0t(p32D~pQ2}C|t1LlUa!AFm-S!%Ul*wnK-ojFAo!id$t1|kgr?-{hlb81zKl@w7mXu#YW6hi>39}U~B5H${)zUYX~_}s?i%v$0$Sj*5V9=lf4n7|bmC}5cQ5P+sZN5hZ7F(_=Pu%SXk#6~hq0HJnMRYUS%Bs3SyI+du;CHZ_P&*i!5#M9v;Q5zf^5ucSLq=()h?DtsGX8-x3hVPx(TiZw9O0OV2YLvDIx1m?k2Fg#L1lsQ0;!_%1le1&>EKL=#bm?)@W?FHRP)cxqY*|~@;*+tPW5x&&NnLl2S~);!WvnAbqP)tfHi1a9F}T>>*RvZ(+lcs&GHT4nqR=K<qyPqJ8`}L~nOHyo8b`3~<pU+!jE1U$M}_0+z-&iFL$n<ll?bAW$ATgdf{#oFLcoEOv2Zj?kIcsdvLatFAeP1@b4{2q!Ga3sL*=7#Sr|Sv#|4;7r9*;?b%B$qKmi3EBs9z3u(3WJi+aCi<0**nsX#&m5IQa%91ai0vNWF$jE0W}0$3^<2`q51T$r~m84N|EVIf1K!J+XwI1yZD&W;KPa(py8lx{HKv3N2RKD+%Vc$f=A0lo(g7#?IKEKtVsXa|Ugli5_R%EC-g=wL1ur^1Ab^U-)8J~9;-iw7pNu`r=Rx|O*qV7LGwqNwmt;Q+<QP1(}HWKcdG9FTRn;L-uI$xu41%%x(%x;U3*!Aw0cm&}F+=fh#4P}x{6h%&Rm5OP=^l?&#BW7$}ARDduU9vBJ)(8jgPigGLtcmd_T=aveHb4BH{i9{{}fd|$>2bh8)Y8@sb3JNJ=_Z|@o=`bsfo%<N*e$5^&Ao{n<Qsl2<jJN|=_rn1Q&s`4rj)42zesQ@mhVdA`Z{$C2d@Xyv2=51EcY|<p^iFZAnT04J*T)?tgFy{uIXhGFw-4@|^11i7e7($XC0uVB`)&Mof053La_s$&|0EWQZlt=Srrmi)--xfA6qq0J7~@W7P2%<ZN}CZDx-OkkJ{}5TomjRh^(=Lo?^OLz(P)v$j{RPo&ShvYqR*FJ*3Z^lAhG}h-ixfu_u1YLJ~;m^lyEW_W0boUE!(O4cSt}sj7(sjQ9gf}jfQ&fMZTY!Pre)=Pj-Jp;7!_;zu|;VMNtEuH*1mD4dtsU5WTQl)s?!aoD41mKUM`BfkcQ$QEMPjozU3rqT5W^q-v;Dt2DdeXfhlrlX;9q%ex*OS9=ThxhJbQHQs*~SjfFL5+8eosGDqqPHvMn(ju*;2#CS0h9xA!qWN%4Fimj48b5`?D3oq*2I+GjAAJ4oN$UO|%eX5?<U!xRo;$x`SR}&j?3#MjiPXA=s38`!a(d^IC$@W%`gs?<r3zvbpDcQ_)<o@#(5Kkc`g0OcYidR}`LwP;9?3~u6}tfljk`B#p{pLu8%E1#8BCKdYHe|Q_XFdvqV_A+;%o^vYm?Mkgo>%rbtUcAs=asHK}yD{nnmSRTgTx<kCIk>7+h2qpwD_7PtK*Y6}wa0cFr&RebT=^Hu>64X4eH>bO)pR$=j~oZ2OURi*VoEC_P%Up$g~YC*^ErDCNTV-f>vlc5xy$-QjGCWRTgX#)Iv@j4jd!Ou-W@tIB$i-0slHe%<}py&pj6u)*bUmQ#VYdbr?%2(yVSX461?Xi{wVXsgjQha1~vQBdlmY-1Nur*_mjE4$Na&^v7FZmkl<KDtsaj8~|&g;3*9%2&ZQNhu#Pk!=_x3Kms{q1Igtd!cC@PH0)AHmkC_&|8xxo64)Pv0TDKZ|9^^+a6A>eQQ#yELek-nj9!<X?sYyYt*`RfUzwmejMM_q|MTqu}IWP;#l|`lc)umaHOr3WTL7ClqWFCjYejw)siw31W6n;Fct-NSGB61I`J&axG=s3C(Xjc55tivL)mRokw~7+Tuar-a<)pMlqSkrtD5dP4kr?Ej-!b_adqM-4u|8~<)lffCSN5I?}L-&8_8_<q^Vg|4NKBUl1;4iM+M2W&{K(G(!@AKREvcYhe?MJiC1FEU^w=Yrs@jWt9>XDs|qcHl)JhZ$Bb%MYD3IzewCz+G&Q7&xWp<FgOo3l$J5A=nIwuqiONVvah;@&fE`<7sxoz1)7Y&S3u_#A*$&nglfht~-*mo~&rf0GIjOh&NGXK$eg15^9%hu$yB)qb=YvgYZ1&ha5jnzt3FnQ4qk;S$QA|WAA2h}LeiHwFzJ?RePXQy055h}4{Y2naR!aD|U1lqd%u>>Y+f=vNObun4RWBFLePk{q_A*8(T{fNGA(e#;zySxaI{ioCPuFrz4H6Y(h<@XIQ^to;a$w)n=+fV08J)}S_o&C{j61eV7#%;a8aC(qjn+X&oJZJ(LRbsEW|!?x|GDd63%BWW4tXv=mLC#o_P(G4vK^=d*!VS*0RR91lRy9%ASM(E<nd@coMus&=>zmZ$P)`th3LUjI4Yu9hC-4kK!9LC1_lr$0RXE7WWW4Lw2mxh@@+$=kq`KAjr!}dn!cCZl9Qb&hA!2}h}H5dlm;2X2nB<~mbqb{=?7Y6%bx%-ByM)}Ym9M@gK`&JnYlFlRqudQ&f`&x-$7AE0kOLT{n$W>|MN~-atxK*dsUes5RowvTgemGsUVWH{h%}=6<G8wFs6(L46q}|9AZrk1Zs(rI+Dxji~QIHrX&YF_b54-Pd<~Z$4UP&cvnv7B3a?q2g77;djxY8e;B=T|JV0PfEJ=Aq5pN^MaW*5ev$@fDCky~r=1PiFI~Q?z03<-fnXSwwgWq=Z^a=~l4kN~R+?#{PwBT<zn5SPCZhW%vbLFRJdUas?A-K_%M%I|7{TtnXJMiL$Z=^Md2D!A`a-duy+Rj3Z}E^xM_h9#2k+V>h4V>#Y4jB<a3N*`*Dg&zS`gF&!4tZgx7wN>B6bQ*jmM7@Un;-k{%h;MMPIb&3#898FA!G)i{$-T=R`kM92ioSdq8^V*De+dgrel7$!*j*DPZDE@>_3^Z4JLar>Vz_@ftyGJkcdCe3h|YtM9!IAb&=K-@|bsV}Lq1`Lpbngx2%XCi86W7$Sv<O0LEVLb|Mdgs+9qTIU)4^aZW<6_TJpc)E<5lBnBI{M%83cAx-I{H4H`V6mJ$4_pdk0w6&YzF2&^_Bft6Hmi}HcKf$Bl5+>TGIq!3V74r`zxM^p3^QSe6EVcDOq;5etNy2tj#BR1`=q%UJ4l*)NT1foppp$^aeJ}*onRncn^!L_vFK~=<%G>G&(5q65<&{!xgG65`!7>DVqAxG2{wMlaykDO^)H`07H*u=nj69EevtP?a{)$#xtNHXH&Px3#bAFPP&&1%gN?>$A1%4Ow5QoTp2<JO8T~J(?_8&#ti#ja1LM@nLp4CIZlCLi`#gFZoGZ8cXwQV*BQ;<-o#0~Qp&SD{OZsct#zwkbsa1blQ<{SK1%n1o5w}iE)U~Dc#Brx*Fw$$=WK*Q0?=Bt)`96jU6pWEd33kul_3SO<#1@~<Cw-oRCQdj5rn3D=ja;sInv|Yqb)rM7tB6hAfE%Ed+JKDWN3rq9>H<cNi{F*iVPS;B6KhzCWd_@84H3xn^Uy7@PCRB}i1&f)X2RtKt1H<-LS9PA+AGk8W(Bt#068Mu&2~Dd^HNu4oUABa<hRg8d1?%Xwb<UYP59H-0?5hB0k}H|3TVTHnvhIfMI2g4QdBLpfRF4U3KrT`GHNvQu#3!Iz9RRzSyiuKPF~&jX}oJsDlbsIGAc<ju_gza&qtKl?%Z!ngSBoke8R@!TCh{G#^qr_je-YvZAmTQwI#GG1{2N8dIoXJ=bK(UWVPhu&Zgz^RX$}RRB_7~yOd&7(xvC%`G0Iq_DwwSkR=pSYtO#D3YQqA9i!%_jwzl-4cx6!fbn<uu019n=n17;V{H@z76E{9J-2a2pE=M4e=Rbb4owhnpjTx6Wfuf~=~MR!@lV{@%#U{k(Er&@PlEYgP2_!!wVt|cAVb<fX-+pAqH;sg5{IPU&FmwfdJtLwf7#)eJagos>%ajPn$cmW$*@I9b+!RLKr-7Dic}?N_P}Vf;6h6-E%qmh+8IRLMPUGFoi(!4pL$0U$Z78Iaw)1o>!y6fs4Sf`LlU#wyXw0lT9Y&H`>(`bMKJL7eXC}hf_LVOKAg=NKjX$crnC`Vl*Y>l@|~tu^!0g)ryw!2tO$hJ+$*+O*nk0z6#Gbo;J%e8&VmP^ABs4?&Gz=QgnoGx+ou*uY0XBV6+>sSs%x(~{O12x`?tl{c*J0nj4n5JC2Rch+d@)I_ieuWZ7kvSC8HTBtiAoQ)l1N*VU!VLojbJ~b@yP#8)dcE#S5!9D)N+XRE}BB5O*(UthysOYGy#;{hS{2=5@xn*hQ^>gSb)UvBNViXESCfa@1}nM{z{9bGT^9!#dDE)pGiXY5U!yuWUk)bEw?rX&1uX=G1CN7{0x(VPjc@o?u?5p9-Wvafi6{3K?1=Rd8J*f(vbB&d&PKADTW}36g@`R!R3coDtc|H6ST?wjf!W2Cb2{65Rv-=n@u$YxE4@c%*Rfc&thj&rh~C?{n&ilM;@8jm0SucRP2O{QO455Ap6$U^Rz7?V^dmUoulp#lOhMyaq<44q<d22M<4iAHgf`5FkE^9`Nak;s+8Z6<!4C?SLHbU)P8neA-LTW2cyK*{(HrB|s%aX_&NWesFO$Db4o(#jjg6zy={@J8j=L0<a*SvKFp0k}4%mg`(RHXp#z-L0ij)!SLY)CH3@*MqRofm>Iq&c(iCJ+Sf~!D+`EjB#t$NP!eS4ggPki{x6CaxD|H~J5sdKc(?9?zzHDpcX;m1UnL$7LOdNmO(Y?I++H~|AwKw*@Lrs;ByjGgHWQCa%*_A*>ahtbk|TN=#N6nJLVw|wn%Ev=*k9YSq@yy$(q}BR9G}rsy{&Nbf3UUk8PM!cnf;0Ub-S{9QjAfk|03Hueiup^GuW{XNZby|I!hn+dX}3j*hqRURP;7In1{A7#V6I-;lbxWcCLf|hTNkMNZsxWF_GkMk|P0Fw=#(N=ohk&wr20ZX5v7|NWg5i6M=kghc}<Re;Nz%Y%A*BB*^EB;LA5XbZN_up^8hUlsGK?43GsP;f2_j8Q$(aoPDY*OHr@DI$Y2#)tdj~wO`Q;hgBg(MJ84oLn8glhMsEDFS>dG$d(V%V9CA#t5jN3<O<nlo_cT998?EcJ$cX5;CO*gfD7VxQs&fx=}pjJQ{+u1NB<i~l=e2u9m@q4KA7D$wlp(67rp89z!H)0cU9kXo%(LM3Z4EqMTxFrc(XHs$JqWCklZ;CZ!1<jrRzyM-TRu5Ie_r7?}g8&x{k%jFT;O^DItpU{{=^|=h>LMK`ThCn;jG^)<0Dqt=YH<&_zH#u_B6fg^dc;_SpxdnM9b_%pDNQM|_j;caaRCQCO8{NL|jqtPqq6a5VQ=qqTJ>c4X%LkET@$O$vEV`YN(LY=we&-TtxLvWNpP5DCiUQG0fstV)Db$O=tD?o|=2*6N5LdC8xnPI6<(jDlV0F^Hkp%Tz<u4Yo8jWdD*5a*-OMcK0d!WjhBcs9GVGtB4ikgNnQJI}Bu6&fus$e_^#}1s|_@j~;IWoP9UKN9u~AOChoSqUiY{h-dPteFx$<b?~)i!!{Y8NlWp3p?cT<yfX#X7nCtmM<MdFbtqeGCp|X#ght2osbcMEOyM*AMRc!H$eN9tuFT5eO+~n>38P(gNvLeYqHC~;z?Ptxdg(Xw$po;urRVKIX5p2mE|I-YDd{E>ag8;5>~vkGmhjmP&Nf-aNfdO@dVR&ru^IM<1~`A7ZpbBDJt2oZ9}qhRu)BiU*ru%~_&vd%VhCm#Ao<ctaL%r1xlwlLUOuQIm6XuR?W{NdMMUE$8Q*O*nibr)R|H7%(0bOLIS-IEyyw+gp0cb8+frHbH09Ip81yk#TN})8!S@qLljnPWWk?&7umXHipcuSqC|d9$`NuS=eOoK6WFhaZ91_l~;5sXM7fZP~v*pM>^gf(j0ka$xJq1;M^p+XH5<X+YqK%%vLMh!2tcepcK)itD4n^QCPvs=lfHJcsD?<(eT56q&aLp(7vo{D;<fX18kC{c0lx@|pB}&Z@;wAE8`5PfMZYK&$oyb=O_)5+rC8geoT^rE5>o6~Pq+^hU?78jWm;l(WEs-tqP60!TcOeV4C)4|a?&@4!JVQqQ8mxY7ZIc-2J@5xPK=Bq@tYsaAXE2e=%uiAx_6Rf6VbqN=xpe2PIs)VVUgnESye%mXG33f`l|v)#OF)mY5#Qv(9`e+t!jWG*DJ-!X%{(V~Ec$tnl);XIR4aYH*)<1*ZJ5~}P)M`4cEya5|FOWTNG-VnFwT@h6FEWUiRIJ9e0(Zzf@g<@PfxkaJg<vI$Mk~m`cDfweLa$tg6B+ciOToM_~ym?e1Ob){Y7}_NGqfs#C^&so%uu!%)m}maztRI0;!3(sB6Ii{Y39?nU|E8#1v1@LhL$0Im!;gW6FJ&0qi6*na{3lV0y`={>Uc>T?cXO<_t{NPhQL$3;C<zHBH5VAboqW0~S43abis47Cz>`|B5Ew!n4s;2cRy6pQ(J~b3D#$#9zL+^HoB`Uw!~uM7!P8FMcP~yNhTfCST`&-fugsS>iJ5T)6t;r_NT)N@Hbobw4l}iMNTb)tGPu2t?oX`kwr|V1C)wk;SLY2hs@8&PhWk*zeMwfmJAl7Ix*Y*j-3G^D@7xY>>ddQalV<my}}=(2F%8*%9wfeF6)*w>uDq*UtM2<_RpJ3~1}F)0Q%thRM-1oOIbM*#TJNn4(`&ku=kYe|^dYlZ9!s4Rbh?!|cqNAZCDt!4dRzyhGJ3IJVY{|LGH8QSrYRR7!-p!Sfj|T5Xm2`mtkuNeW|va?L<475*asMgMS6Um5RTf>Gvi0s!Qxwm*y-!Jvu%u4eN+Op3Gal`tslmr_GkxP{9t-Imz4g6304T47fa9dnfjq`gmZEPJcN-Y5>Td~wkt-Wm*1ehqne4c7NSvGv9V<HXsK)N~vQ`u$HYbd+3qk9Z0T3B;4~B$i_`bMq?~y%{3e^eQEW&@p@;Gy}3kT24-(?jw{wp)*%EL}qr7Pydhzgkk>Fe%^r<CFB`eqYRM5!+U9#)m!T>+;hx@?Cv@woQ0JTR=q;wUTf8Xa%RT&`LvIBPaDXEVN$X2qFZW_<t$IJ(r=2{E=x*-d8GDxT{or#&<}$psyzR37PPNg{fd|9$19gTUitIORRLaz6_jSU>9rJ8YGR}Se^B4<k24+IBP;GeB#Sc5gk-;nL-}N&*6bl;^VgO(TT_jX_r@}=T{fF``pB5iF+Oc3^jEJoDuKU(N5GFg9(p%&)^KkQCI&Dq*wS*GKW^GfMflN{ymNk_DjM?@Tx}{q%elE&K)3#hDT?*PV9kZ>0doky^_ydHOIg0|3;CanE3M<6llI9>+_8gv#fN0U8CaV~rL~K#0750?VVASzywF-(Aebu_K;ERhm^xrJWkPbbAO!z?tSpNQRpm>1cSoV@U1nNr<q_B{fuj>03GALycx+Zc=7ZK3H12{l)C5((FvfF`PsH0Y$c1?jamJtU1IZT!xq%Vg+jdm=*g^T9-9Y0#q@T+#dBC+@<7_nE6Om6CO}_2!N0BoDjAB}@yBR=}gQI~SYz}GB)C(5*G?*5lwY;PAID!eS3Bp#hmILWh$vA^wa!6Xx3u}4KqqRKx=hl!Y6}%VfTnhZ0ue*_sVG*zBCgMX%Dt9Td6vb)hm1VhR(z7}d_kicN8k-<;FPMWf44yCqNw47Rret8eYwn{Wo_L$wPk}A?wVwuEwh&wzP=oh5H^tRNBFZ!r9M0Q*y{sc(!QYGh`d#QdjnAt2Bjyu*XO+=+)h<>V0mV;3i;|haj9H4k*7OT|(QMrS|2(_Bx^PRHOC_?ky>V#CoQOpb-;&)7py|QIzHF_&{B1v|L*yHRFs+8Dxg__n<B70Qirsfzb69(9{4BOtBy6Kxn&Yf8&6)+eoFSK>T3}KY9*}CBS4_Pyq*-RBCEdzyz@^l&tATu(G0B@t$a*3aj1FXjHqlL$r<aE+m2T4EnRZL?gIB$0uVsGlr$&}B)N8%f6!d~y==BqFOFk4!9L`B6s&%8Js?%Rq&jSS>qm8#7<(|<$NH^HC7L3*~hG0`h*d%10{-Wig=(Z*up%k2>J&UpjeRWf<eQ0B6z#gcVU8~9$#+xV>2M!w<WeOQ>bG_p{kl!~Z`P+0%TYgM~t#2^rOtvonu9m@*Tx|QAsBg##6o7D*Q|X^lq*QChFv)s}>{Ce$&O$-I#fkEEp)}D48Je^#E&2+Ry7@npReQpzGs~uJ^Oq;e1m$+<*C75Ku2f;nyCFu;$=@37#zj%d;=UYCp|xAlY)a_~@V)(p&@e(pWMNcpJQX8Kfd1(tKkYdK3WmIG52QF*{)=~@bG*s~P4Z?sA8Vknh@^M!r52O-rEDmjGEAo^*6+B4=AmD`9{F8xj5PKg#`9(cNtCX*F_+~~5E_UVuF~fq|LE;|Eg!)&F`7%oyMeG@@dEhXv^f-vf-|EPB*GBx*XWlDjD-&~L2=9OAj}ZxF<RjoLkIW$;X_`qpnq?PWo0wj4!3FQV-;m$7q#alrfMZANvo*X<`6XRIQC`OeYRP_;a^vRo?A(`uGT5|zG6E4-YvaLu%heM)*G^-A>=J6q>RvO<Lx7HvB4)Wpg-D2_IWBO0oE9z7xpHEUW7REOUYn%^uF=hrq9lM6F+{S(B{MGQNGE!mKV~`#K|vUr7vHSR>nq9qD8k*ufFgwFVvqBLgU`@rEQc#x3kk1hOpj)Ue$4h7LwK=MaF(Y6^stpfmrw>q?G;rHY|_@nhy;8uZ1o#=;#na)c3(a#{#R*6Hrt!X_aOK05-@*R@o(wd0VMeb-i5kByG6m8^b)AqrBpvJKp8sepl@o{6#w#46wSwOpSJqy>*cWo2^41zdwqay^l;8TxcB)19?WX(<=Hwp=P-?DX9l!fbK0-ZI-2ra_}-?K!p&{%)Kfl=<0B6x3`peRX(yJYmTS1MBXu<b5O?vfnTc5u8BSw8KXj&vk!4zqNnM`w?HAVXe4r__p6BL$ut2LWXibx*v_BIzOT4;3l?{BK#+MBRyU!H1#r$0+($&`iUZerPH9rhvayb8{t!5F*N$ATxO`0xI8+kErywVfxke)rW1s*LmC4)S#$Zm4GA$=eyhUJKjaI5qCgZAl$WBWi4jH)r_;5!)jp%-It<VhfZt9O(xR#g{#jUP5VE~8AlAE)XHw!d!O@uO~qpmTv!ItLZk_VmBE9tX$!ZNNpK%mRq#Z`ir5+m4l;Ks<LA%1nIKVbHj(?W9nGVq)P>l@-2xHxkPfMrCA{MB0uRv_`C2iU=+Q6wRQ1Hf0HTC4`r!LS@S`fBcmpfb?b+E|gN%>4$?;cq&?Z#t;<PeAD1!p|9TaN5}H2E7_UY_YVIvToFwIq$7_{$s&-AS`+U-(Q30h$5)RAPNfrtj+pihWG76(Yq=gV#eSAWRgN5i}Pp#<LjAdNW#?+;3G)bg%XUdFaRlDs;ysL{>|&@$E^R;!(7Y=Etwp665`sIAHpEx*`yN3(R-Gp0nx~l!OH_VJ6RIh_hre>WT`XK@rJt5bNFenPhNH)IN1<v&oL<uyq$!T{);e5@~L(DF)TT+wF0wo;p(mb-$$tGsLkkV{LM5(=*<QOQWg>Y(nHSxbQlOm(^8P8Kd7F{O$w}+JMI~gNJLY9jilOi)nke}G+I`IF{t`hSo;0o=Y%eBAo2~nk~Ebb+i*}Qw-6kQk5<J;v+AiEiteiX=c!K~kl7b5&-ykj#$2s$uJ6!Xv3m@lz!8ScnMBo}=Z2_=8xVOC!<U7xTjq^10kiywC^MqpFv$O{rrpEs1M1I)F~qYwpcmetHeJFE<C-FN#0`356<&gr#ygW<4;L}Td}Or+!S_HvQY6b5M9owIsUbP{j+H=tNy#)*NJ)LgdXw<vwbgwbLdluvR){$J>xFG=!!F1qBm+$>{AWzI%4rp=%1jc8@baGW%kHmXfmpYr6<G`XL*L{8Zw?G_+&avh1WRMljGQSUSJ60P3_oMawsp?=4aWt{ZI#%!1LYw$mx7<p-zI}`Nz!}Ra!nYSiVwf~9~V^g=bTm*X}a5l_E##hB{DsT*^KA6;@xHAQxRKDTuBZM{Tjl#_Ah1`*qD3ers|s4aU|{mCbqLj7Us^owtV+ivIoHbs`OJ(%G$Xl8?kdc|M+yYCdD?vZ2iL|9NKE0;+V<JWR?dckhbmlVLUVYJ*IX@jv_6@>bxtIDcfcBD95ZNT<Rzy{(B;7Yf4Y7GTo*p<X0-SutTYsYQI8Gf|^+byM8j-ZRn$&ysfS3k)hGnVS=>&VA2UFs5|1~6;Ew9q=}Jv=i1)Qm=(M@;B#;ZKCsSxrUF>!9>Z;^d_(zXXf4EEXGZ8^?lvlN1+7oLcQd0s`+x=@$}iK!#6SuW8UsNPMaPd?En9J6KHLQ=B4%=!=~oD$3V|){VJ3wky>cj**D~XS<41uZjd;obTpWasb8(BP08ax`kBD29kC%_{*f0<K603sR`-M&w>-MEUCSoD)wtb6#_HIWk{k>F7tP;dLCE@u%z<&eD`C`gtdu>m%%C*9Q0LEaAfK4$}bnewpZBHwB=Kq1(A;H;qn9}T&5j70pkvR47Wyrgvr|16m#59unGGWUEoSa^#)Btl(!D*8U&ZZJiv6TR0Ux~a6e#$<5j9w-+bp51(5vgYFCypS%%ak7+C|h|4QqlKey!cc^{MRIDYGI_QOiF%Ad%vA_=|wuZC7f0T<!%NMVDqs@v?fVvaSy|TqVQL&dgT|e@GVnrQ@WsTOoYQsnW}?ZK7krlMI?ZM?r?oBDT|gjvVvAhu06Y4`MFdZMHgi6oEaqQvhKHd;sOmKgQinigq&pvc1a;0&4*%W&k*i<b!W)L+<KJRJS=E+?CVz(rjH%&D8i*G9f%}f!e$Ib+7^G7{PB8_UD8NT^_X;F8=6!l;L}hG(=9J>=wV=!ON8a_0<MtV6!fG@BdGR_vJnlJ((!Nv-lPO(5v{uX8(O6i2OjE*N4G#-{+2oX5e=2|P+B8CFT^q5?%*H-TWNeAqX@PMAB<!gU6i0_ug>|RYhK1(EA+i5*qi6i=(HX=v_OJimRHAo@PsSLOIeJlMn<9>;*s=oi}V0dI|~;|u*aqbjtou%<8GjNJI4TfBx{-_lX9~4$Rkt<f9*RSStS%QYzgyK9z{`c_YQr25(OFbHfka?XpIv^O4n6oo{xjje`A@Dp>N*mP%lHzi+n3{RuDk(NyJHb0@fW@Tm)sJ3%?4{fsRJ^G3<Y=YI=6;Ok5{Y?OCS}u~8ZMuBMf91}WSjUB=qommM1(r+sAzdHMyubpE{;0j4n{!LR9Nh-oUSD21?&o4@NeU$Dv(=R+9ktq<yjQjc~WM2)bCYQ;ZPQmm>6lbV!AbI;e1Az6-%26aZlkvw=(d5r5bso>hs+Bpm^k2^?e(k*@WPzQx)%tZy+azG0&W*NIw=ODE-$p<vzdWDvc6x|Autj_GR8&!&@#*Vw@9c^^t`wICD?dnV%wFStG6|^1Pu|h9RREGK|5RYIA_nT!G%$*T8;(F%bP>{J#q=EK9c8*Ec>A5cX+f7$XP@hU9`3KtNfb45Otxob#4XS(z+X_#{5T|$|v?hHxuVBYUhH7jq`?{@m#Se`c*Kx|i%?Elo{VLzyIGhsJw|J$61Ze035j*Lm9>aOIN?nsC0(YdnNo4cwHKv<T7}FE|@+_`;;j%($1~fa+#w=Mxu++{;Z5(z?n#079BSN@<peYp1DtMBe(mEInzvIrY2`RuPD0852HqA=XjFh#FvbG{8W;DHXA@WEq-DB-_1?Hn{taD`TuUpa6$_eKasY$UvA83SSaAJxbsLvJeE9-*Mc=5T*N}j1YG_DNPtdUJ#bJZ-5T+EnYmhg}V4fynI32)Wb@2T74P(HeL(ptx>kig`}?GYTvGT8z^vkFSSXlyg9vG^Rm`Q6S?05Xl}h<W!RW>J_#IIHba1XWk)qDdLR_n=EyN+?<ZKPWYE1AUGVxe|-YV8@-!u-cJII2(1{AMZ3U1o-|wPH*7RZZIYJux-IvC$w*d_ir^&kJ=L+RvszJ`F2K^QaTxoc<5YlC#MRX&)L@8P3h)7h`CYt<aWXz5iMv`RlzkwXv^JW&y<^-wWYZV6am)E7#Vfx;2^B-e>Z@Tsuo5@70xn4LAh{UENtEps-pP`z^c*Vs<#63i50B7i#{xL1<{8VanX=r-^YOfrbUR{9mBU;1QWG`8c`bPS4rKIvonb8JJzmLeYHY3LS|JVaYmf|`a^_oY=VbB5Q04%+7=i(k}-~a{ob>gfM{oEpwbGf99;TRk3T`6_?TTB{K6(q)+YKra4tA!h5)C_Y#gNk%MdA9C~ETHAkVl!J&);JSnhfh2K@b^&2A(DY!`9RNy}B=!1@M^ESXDNPbO_zKDPDdwS%jR>Wq$9G4+)1MU%!!K}jW|Lz|?F-{o!)ap@ag<@V#~2qex4?i8FXGXeZ8gI^<GYCoU@jqilzZwCOZ&!|eTu8mYk9`BQgO{PAaV($56rvZ_$vP6<x3c^ynjHCKswsTin7j*VP{&uqDn852HghLIfvqE`Nr8#NWbi9TjBg0dYSL{ML1gqV%p2{c33t}xm5eHSWH;W9dt=EOUqg1vA2;aw!_4_E<)i;pIGXJI~?jbgazbXNc<2`TR$PMyToprFDM>(A_2Gu~3Y~rzTNfq5%&cfg6(*MOv;!2Z7HlL}~<o=f}Fh%(h3~^*6fJpUA6(;r*5?~s3p10B&aE_fk{?Cw_URyc9$PA1XCG<4A;b)~gHVGlj(9M~<&2}G|hhf|~8aXPMr^*oH1_7?@k&t`rLmJDsFd0h`l5L|ZU**q57QQb&PHRG{>PRe?^V<@Ir~=>p%?}_+-fwtrx&T^*UyG%n8|&yJ4gv!zcj=dRYc;St6Bc}hU6tHvMWW;;<P`Z6QTlA5wH6;V+CG+)gH@ha)O}X+0@dQDu1q(84VeBq<8uIOp3kP_+b&b=O~+DXc~FU=iFnanrksZ&w-$7sHd})~Ap@@Xbei86bqZS;V9a;aj7$T#C*}aa<6!A@%;4uv?{W>oFtR~-<bj(Qdl^{_9o=ayJJg*05#?OZhw?<AiP)Eathlha1~6NZtzNKz)CjF(D?R@{q@uHKih@TCQen{<D}>_Jl1AcC!F@_vAXUjqI!l`y<bQ*X6x_?&#>H&Sxvk{>%E%Flo&&3foZWcY9zaBeOcs}M{AAqFlD!AXvbMo$pImo!u>7MI&yJ$u9HR2t@sY@T!tEzZtzq+_ds~8=<BFmJ^46MZ=sp==UC#BaPJ7eSC(DK2kbPw%HuD_r^FpHqrIl;R@}IPF%WnFPd`ct4B-Wjrg<oa6j6QHzvvM><V*a00r8x@C^Fumq%wB=|6{K5v5I>{!^|`D;6zzkaPn?&NPh)%aYL3)mmqW^H_2dAKgOCkEOy`fX7(dMv0XJZos|%WyP;EsC<dqf5DziR+wsMA&7&BOrv8)!Q_Jvl>x*Dz6{TirFE&zP}?(Vt@K}egXk$gp{SVkjJrpaol#28mRS`bl=wB6@aDX}|_0_LPqW)9%bL8<F5WG>8Qx<5##dPy0rEm$shi7lEDIhuiB>->pTDw%~LRUzs~#DmWN!JPg@h}b(aqNy-hPkGknESMc<7<3IOa#n&rsu|BOVj@IOfN9_)1{7WMMH;ja+8grt&jxGI&e$+jU!+yd!7)K%TIe@#!g2I}m{omQx)pp>i6ha9DpKs72W$K-g8+gnoIToeicuDm#TwhBIU+hJ0qGo{V<YXNZCf`Uz0bZpFP6&Oiz}GQFj?FuP7I=j{_lT$SEEf&-+-!1yc|FpuwBV({_AK`d(o#p=C=a~2NH`RGQP;z^3m|-QKBX=n|Ut>=67VBO1c|hJU~IbqE8+8{I9m~6c<vJOI)s4FV3y4>&E}8v5Z#J_Q0y{)0Oc+XKL3PO?$$=Y`_&gM+H_zEx8Vke4y?ysg4EPWOa`eDt9Fb!ITccYw(UjwFNjnjdaCwwLZouV`s~xu)dH6ljtZ@Hf>e~sws2Rp^5ku`_qKuA)D~7XdAbs?JJ>29(z`O0ML?^wMRUFZ6y(Q@cpP0*<PR&^a|Jda7w@7Pw-jCR4Xn7M?yzAOjz1Ku4C*~P(#g}+f2Cd2y{>JsmwKj{2K9)Z>SCLl+Be58%0q@vSZr4GIRC5^>hRX50Z5-xkx?}-WWv&xt7KU82R85f;f+5>T)OMw3>w8K{q!y1egkzRUxy7bEB_88okN&ChJXa!cqfaaJ6&WkscQm*W3)3EG|sE0%Qvwb}_~)dB=3G@$U{W!Ev&-=S&2jlz+%)ju56m92AxX9iKSOsg8QU$;7&vFW|xK!nY98C{vlTXcp>8R;ccjc5Pt41uJxGJmf0P>xv7_)la){lxKzO3o;)zulr#8>+5g~OV4vsjU^WDCf)&Dfx5cLxSItaL}GZiO1q-<^f#Z0McW#3M02t^l<$7WGpJFAD^!}QNgCx2ld;98$c?#JrxRc`aK{$Jw2N<N9Ha!r0J_E39MU>ILj@*!`nInQi|Ga8gKo4*ln>c?OeAxx%nsY2|0(rO$X*l_lr>iow|NPtBP<l?@yEYhc>qzsRx|_Jiy{Qb8_sjXfadd>=E8}Tk0v9B5UOcOmrewwlKJ7siKXV&iubA^66C$tV%L?)y^cVv-+%9nO;CKvDf;2&9MGxx@~qTjF><<rAVh(iO)uwOLM6?62vM}=1$a!h1Ja0<i%I)?Qo$P~9f?vtM2FU}qz^K!W$fzbf$&|_ki7*iz!3k&OqWLTzHAEvy1}3F$+ZL|jE%jQHo`LqY%DKXCj{#pY0EmB-DH-ilRzH~W$DYw9CnpVQR9*1Uk$D}qt%&bM3MGT+o2l=-N+b-(I5P2wgjDWN$12$Kw1{6X0(3Fex)S<aWz$rd1N{V<#-rnC5W`#Atphrg453<;a_fj1e{DL?hQzpQb1C`a5SzeF|Tb{Z%XCV6q}s#gCkg8Nb4ee&4d*X*lDeB@ew$XrK$`DrTab!sxAowqQ9F^)%YOB97!J}^v0#9hBMZ=mF_TG_`qK3ycrwxTTryeUm=q*(RG$4&E%H|dj@l1cjm)ZA&DR+nxHu*5^kL?a;jNrNkj9-H$$W7`QH}3bZEYG%Z=4@E^tSoWxJI9Z`YC#u?mD_NG2$!d!WpYBu)ZS)<VQbq&|V*h$njrx(AB$=qd~GIFLai!>FWQJfP8R#pLSz#p^jac0hO`lEZIf(L7}?IDi$ZR%*>!T#`hmI6<sP1&rM_#ibj5D`VeoF&nxx09a*WFkDBS&n)9RN>l=<>VJ4BNkz+TK=rPA#`3Ds*S&v-88>x~>+N`vvXI&mZaaIIEr^q`u$>bXJP22Z@o;(J5OQ#xqH!R*pT4OwW0$kL<CaSQ;&_&FL9E<%W!#>I*o%OJb0fz0550dQNsP(LBdCg7SRz)1ylQX!|2Y6;e%)BvB1~WaF)vTz?Y2DACU9=PVA5-b9&O^-GZhp%S*VklS`s`-XNL5)4XwdVLVvX=j-b3wJNncf@Xq*}sH9C=6#<dU(q^SX_PFPlMH|#o=V9{2CJL_Jg-LRs1q!LvZp4!$6MFxu9}?ZCEdz2JkRf|r%qajjeMun{c!U$;;drBfi({WA%x<=!&+m6(PW?$`0(*l3Yu3i02#hFG^i&~Aki-UJV8+||F9j5Y%9rpHBDg;0XX2&S+G)*mA-8Dgmv3*D?sn46g%Nol&GiB-%|mP!%>!LzTmeZR>`I?vX3$JRm_V`<&jm=TU2DFha5dB57ws9*+}{EiniYM+D4a;4`Pj5B3n@-pHuoPo1FHQt4901NeLilLzI&OQPa3oaO7n*L+b6{8LIWO<)xe}+4)>hDPf3z7rPVQ#Vf)I)6#=aCC<u1*e(8|Vu%MP_Hv_yp&<^t2Hs^h8dpKx}S539)QCW$OZC~Ib70qT4>Tr14%v!WzA91XiG8MxzQMcT*3MGNM3NzW??APW%bHeV>$}KzkIBEUBWG6eOoi0GWID{d>K*Vl+2<1m(H4LnE+|oL!v&JkqUt?351@B85M}nIX02EZL)aa?12+(T7Jg&a_i)1F5_*#GU7o}vF-nebxZs3KLG@<W2%i#K8hmI^;B=U7!`n0J6MwCfHv&jkj6>1*(`LGsOAa{|6G4f2j?z!&bp;=jV)DSwZvCWDK?QW*$+1IpeJEN*ldBuK<!KpL_b44LA0bF^CD7m<lPJAx8!L2t#(dH$8i2()nSb{UU`JkGY3*9{GGhPl)-qR@jy;t3vqZGDlRjWaZ{IIBEK59aE$Fr_`AdP1s=%AlXvn^?cYLFekg^C5Of_C+Mx1@3$ND)l4VK)&v7TiZ>ELqy=J`tv(%(`r#EU37Oe8Re$-jy7dn{husLbMD`iua#{toLzt0iH#4#|93|_XO?#gSG+z@d}!>8`?>{E%&AEP!<qY#6e9cFC%7rD+Zt8*P@B?eE#F0sOaif$<D9Y1U54Rgn*Pw+!G$?PI-G3c%m=!Wt4KE&A?XECW^@vlDcxeIO9&dw$wuu<sPD@@zGc=IxXF0rx+3d27e0o_m8lA8Z5k*BL}{k@g!#!e5=}7I>>%@)}D-<x^vIX9LY1mW`+0E<=E-D<pKv$>B`p0ove~91EShatnktU^qE(c<RO080W_^LNksKcZ~Ltg<nZ%7-6^IlpBdSWf}%u<Lr(mDwVANH;OAm5O_V_-$}>N>87FsF;Mf&w{@*a^r}9S;)HxNJKiB6?>DlI}AVlG+scFD4p&+5jNJBqy!CQFe%sh+sdvY6VYxa`3A!WGg7fybPMGk{T-JC6>exB{Ddv^TYG<lG)*|*my7Kin&h%s_Q)l+<q>{>gPMhxWa71xSGD430`7X;-Bcw=aj0>N(PP0WA`m>%9n$;}p|32!{freFN~zN#RIpg9^QkYZxU>8z2#wHa~-)=@6pT0E!DH>B_RJOll38!V**v-k`Vd{JxP3dT(UkO{kt0Z}etZ90EPzY?@cnlO1F2wHVOvh1q9UFG^}iRh8M&SjAm3Ww*cs6x5&#rAc&311A^Y;k!nWUZj}kqlVooPDgw;j4PT;NcER6Q7SXrasLvq|E%Kt$LWCJlvRDH2pqf0EWh$6RT4<`;|zX2Jz1ox+DFDfaSlKzvh7pUtx=+LxrAGgPcB|fkLt*Wn*y`8_Tx_z4Pqvh#_F9yx~uih@Ig^ueEbWg>TJcv`_NC_cVD6c?;kJt`(9`sL(T#Pw|Ig8mnODsno>kYZ@ubJ9N$Z0U*K^<4?tK=5&Kl@?qgH;%)0+H=$lM@h@O-8-O5?dgX(=4ATzUnmv(cz;y5^yQfA4O8`R_VRveNCO-FhIV(pSlEB3Gt}O@|t2$3RjU|x$OE^30(Qv;esTy2Jo!dT<GVM~`f}b>mqLk09G2r>ap+%XBj2OevZ}P--9-=ReokyozT%h6EsA>!Z*3CGUJehNU76XD4nSlXK0s9U#zTMc!uvT;<!buddQ&QBY&LHzRrPy={sR9d&j@giyE`wjP9RsQmO&P&GyH2|V;6V#IqlfN#O@nw~Oca&lRb~u^{Gvn0WH1d*mB^;BV{5QMZmlhji~xLZB%km(b%-dt93}SMirlP_hL9_obp(bgo<*x!B7;~Q2zdZodfxkkbu)FfFnZbi#9>ji_HtCp=AVmB(%CIA{MctfApur|BYPjm=Ml5Tfl<JBktQJXLT1OlsD2S!d^qe=j!u7fMInJR_76V{VI__h?FOHoouBfFug)m-cP^}r_W?z%f_>%^4B6tPP`u*$s$Jp+95sr*@QTWuGuL;K=l+`rH)oM>ntybLgV<_6f&|_Pt(<-xH)l%LM&$e2qj52NQx-RF0bgs>897>h0H$IpFlj9F4r2Ie_PZS=r`T-2WOf3_psU3g#T1sI08x)Y$1b}cj1IFn(ib@thVHM-aGS<`eh8Eh2CgJQkzkMn#OfmYg<SO~l^NSpZ<g*wU}@3%PYW&(-sGw(1c{Zlnkh6}tV8E2{z}hRb3VRQ{+P>pVxhNiGKrB*X>?#;Q*5JyU@lMPOOa5A=VPa!-<~Wu(0=jjFV4D!>i{aowFs>l=e-3azl^TD7vM^@V2=@*i=7{!!=e<v02~8<=n;4j%l?1mpj|^nA0Xte>r;5`Nr?bfpzy1xLy47vYK_SKrS0f)#P^88wM;`$;oW)dU=h?e0??*cOjbK#RI^9zom2g9SpJl5ajusDrx-r;#4O;0QpJw__;MywDOimImOw)^GNLON1jODhXz?;2_!)?XnLxx?ww5ENXxA#DTS}MMt&9hUe?OJmWwB4_(7dJS+jSuhkEF}R-X3lI_Cql@La#%pdnf<xABTPUcWs|p0%V6vA7bn($gbNoC`IsQG0!oGI%CG}z_cozwhu-CoNWJV(5_m;F<4#xn8EX-A)XO!I{vjlVKGjYmGLgo_h%G(4o1*}%`ZANrX0N#)9twjSdI||VZH)pHYmz$aYjO?l_4-;&5ui!uc#)jK>+1F)iit@M!<wPm0{_t+M-zV0s!Ha&Ag$m#2OsziJ4AuiQk9sp@g67DpmtXHW5&%Pc|NfP}p5J9F$26pqYk7)U{yV!U838FUz&0mud?MO{*sLB5Al)<E(BJ#PlGMzYS}LnTAiz3#O6!7Ei|Ur@?(WnwR<cnIY3lAUujn5j3)UTqpg)Z7d1P`+MfcHBmS*Lvw~h<2;}{Y;*TTOuyC{`Tggjiq-T2V3yOuM+@t+r$x>nGfi+nj@lvndqH~KS-EKGus^u$X+*|c?6V6oj-K#5`F#QkM7Fh>e@D*h(!e2yN}l$BaAq?21C}y)JQ!}T3rqHn&^QPU3yDhO4)Aw_0E3xR*LpPDOtHi#(e1OY<w1ZE#TDECT<E1?GyOTV(WO@L(uBpzKq;Y8Zoqc0*cB6)cN}LRivz5O#2_HEkr^Jr;BQU?P?3gg%xlCu)l~*1xjwUf)ze@pkriA&fi{<C<mkM01eca#yfd3M$_f{Du)v$lbM7Oie%=i44?J(y5c61w;Q$kYid@U{L{y7@P!m-7rkYwrs`EH6T<8^or(KZBJ4oZP3yaroE|!m?jBJmIK)~78RSRH*ls1q~zU6lN2^Ud#R)gR*;)&s3DPqRnOBudn=fDa2PSYmw>AXLg3}G{pmIolkE>WA4Nv~{?1=Lre>u)h|%sPFjec&Ajpr<bZt35Sb7=@#wh_Jk!=Gl8S3fl3&WbDav^m+?Ou?lJ7Oe=OOiV|_^Qvur>VpgQCqET3wjPcUNalfErRRyeaAl-r#@C)fIRK6m!0{u8Ukud}VZLO%lT%jguxez2^Z_9pBoq84li)3-OkY9eUHzSOpK(DM-DSxP%luhbkfx_jILIV|A2sG+zW$GAEhRNsUrEt3>B$7A12iN+zC3Q@Y4D{n)`*d-hP#CqO%&^>{1$p2DObcQsd$Fi`eG{l$=xmYye_h+;CYow^UzhS8F;8h&+*vp;g`keC&{I;aO=6e<WcNI}UCgYDtlW;jZhk=80=ba^4wyUw$%3w*TZl0xCEQAoA&{yy;&Ki`zbC@Lr0fPtqf9sjkzRltc@*t)8?qT<SyeFjm;1Hs-$TQDybD<af|9<SskRNt(n(K5bHzDI-Hy2`;(xZ_Bq}_ncU{o&ARB)9i^=in@>5X_(hO(fgDRyE`b}p}d0V^NCg0Yx$flb$QK|fn`)YstzqPM626T0~lw%l1{lLaGq^*l!xV%tNANDq3|BRL)W~-QIelLO$G|KaN>WyQ7%*bXToKh?8d82EOJn@@8sb=BO=$>1AA(Jp*AWO7FAvT30c|wJ5*>?U=<`HMgb`SeLaScG0OFhCGeP-o39HPJTF!7D;L)Us4#k>;=CPGhX>gzOY!d1}51LK3x!s)g>a2yzO;Zn4Q@HgMuV?<YIfLX2gczuJwDrcB~#%L8<uLc&M3ylY=+(@1FWQ#taiv+cHLDcX_P~1yF*h)oYV}8-w^r;@9%%k(jSxAU8C}?S<`tu7p!`xhkBoIf`1tG=6IFQ0rWz)Jt63K4sJ#RxpPmUOI!K#qRa|uu92jk`A-1tEfuB0ao#k!+wm;y=GD%Gaf?`j?$I?NbKdiCdYFnfih{c|iWv?g*rd&eq3^FmyS2~ABSMn(d@GVl_U2Bh1}HGAhvFu3TgsyVq$IkiVB=2j2DefK<R*mNR&<Wd|m5PixxA{1ym6#ZdL6IVWrX$1^btNvwz!?yHOgw#8CP#E(GT4{5?&IITR@LCmqM5{v_>3*(e${YU3V0%ue)T$vsvq8iwhlm)Z5}Ok|gDv~S*+cafq!3b{<mnbXf1mWMf2uxYjtg=A9BDt7jC|Mwx%-znYK{Tm04TkqyuV(sDF*T=SA1?F{c6bW_(D`Z_KdRu*rPt#mZ6Gv4AOpb0XqPS@Qf9p=L0#N7R#l%`)g3BW>iA|K~8C{TxYE~(-p4MY|owRcXF9^DSEx*h5iJ37rv=<So?*?1Sb^hxtMt~sU))|sSUMbiN>G-?Cf7<QF@vuFn*I+7FLhp_OdWi+r&*5t5!)M%@L_MBnf@y*sX4~Nir(V89QCy5ot9cJ9%iE=mFTNMTTD%N$@eXfA+ycP#7Nb?QB^ENIMV<kI$kLnl$EqHDpR=9y755d}u<{Hk$@?6fP`OBSLQ30a4lH8DdG@gi7)S!(lRCza-NuOmFI_vrFM34V+s(`1RRQu9tCG=i`&xa&d=WmLue+!jxB$G<2lo%Slh@7@(w(_4f5+;cYOC@LEBsr<MK2A20avxfPDTFlYow(qk$mnF}XqP5nG|qAd5k2yK9~!6rjE%Z|YHBlY8o$1d39oWtMzDURrgsKR>BVR3<HNMzb@FGHWaA~w``*Oa=SOv|Z|C||F<E=L|xr8>9<5{h3%gUJO^<f(w77W|S1A@(e{G~|+@A7c(gJI?2u8=&a=qoX~d-lyL7Xj^xPe69q5Qvo$-zyQEgdtv}RD%<nEVgExvle&PQ>H}={cPv~rlhiL@N+D3^<51V9w%-Ks|7_DZfzB4~0xKk!iXQ8D1{wa+FcBDrFKL@P2FXJ29oHvkrHvAPZ$(>faRP5Rfa`#+)3-_)XfUqmHITyQjx6;|W+M=min{w}%?)O8qtUisXzNOu!Wix^@F4&&K&k^=Ppn`iT`4Y797HyuT|p6?rDDm8hakDJbS{PEfO4ySEw*!Qf+X$NPKzr8R+4T%tH%&JvuO-l5J1~txsOYvujre-_W1%*%I{C#l{?pu5C7rEQDX<BwF7^{VjB>w-)woW=fF!xFe}*sR!{@SW<Fr*E4iQ-bGg<F_2TK)S`sB_UjM~zTbR-J68L}^f==VGM(2-X@m~U0TAB+$piI*rBHC;u>>)&j=1c%wWk%FV?^JtmVtGx_TZ`R$>&|^iqd`KJ`qrQ)qH6w1!}<kwn`AO`0|#!A{Q#JrvqsL|e;ohU?fySkVaNrM;}5Qrn*yX!RF(4CWZg1$!uYRn+74*q$ByZJ0eAVmkOIj4PRtNI169k}`eRhP72Besyv6)!NB+E<CtcWcjO<@2nu|bZU*ItqW;ZLa5L1afi~VJbvRr=}lS!<`p;H+(KSO{T$n}YY88;tLLfCF@#?f7FQiZM4wU$Py1x|$|H$vkoc=MoDGkYfTGMy{px6Gf4jKJGBwXQuFef+>fBrTy@%sYN=*NnPVXbDn?8rIY+nCDu>G&<1fnL#jP*_t})+9=usGvy`9IV4`nlg}te!d^?5<7<fH#p%mWWm?aoC6=PG)_T)wQQS(F#5mQ>V2?=YEUF>{jFQ@IdGU)P_?Bc7v|F#jDJDi4hSO3P!8)^m9Um(*87q~D46B*}g8a5^jr<<zgCnw3uDq9DJ)lAFju$o!F^}4VQ6Q~kyM;oeRVj@L`GBbM#5U19jZ1>)HpFT!Z;RtyX*IbNDdE(H2K7Wv$d>fcT^WsvZsqRimwOgS)*a<dCu8Yc5q6hU=!|X?H5@S|1SuojvX(i57d*%w3`b-jQ)l)_OeG<I2hEDL-lmoeWz1lBq{&fORCe5xK5Lb7G);L?>kV43$_^A=|0*I#f!<~`Yaw0t<&%TUS$D#@_Lg{#n<bo;#?4a?5DJ!rU$r{79tqmtN!Wxcpzw~nV^TeQg3OJpOc}8ds+u^2DNG`QcAl~ov0m0M#|SN>I|G@@d@qmRJj!kzP$f_jaM~r`%o-VSqu4&khOlFUyH3ZpsO^IoIb9cba&l9XYB)+;s1^WBu*TC}s{j)wVsKbNJm|@9%J1-ECq8%bL@^*G;pN!R)+}zP7@&JRw$k*c28V2_%dx!Rts7u_9eMghWl4Z@Td~o({Z>eK0sZU*B(jPn8ekOyVa|fP-Mdv99;tBj-5a#HHQWwlPUA59N83Cqm(+s$Cat^#u?^*bCO8w$y+39-jmlEMI<N+q6>w;%%QawvI<NA$^Hz5vmoBbBw@mx<KC_vS#ZN@@#1+5nPZQ;};xul?#xfau^QHsv_`0A*Yd%*<=q8QT8j92h8tZgibLbW5n)X%|x2x2eSPz4QZM$qh1oZ^GQbRPFlgeYCfu)zK&G}e|*DDm7Vj<!}a9=HN&<dSC%d6kEdYmO*dM+F64$5E(71U-{LjV2Mfdu1I4txFvK#&OXd8FSLfaRG5)%-6bbG(;a{dMCN{ChqvUH^&!@NPMvJ9{4V;h$|?`BUY%dDP{Ipl%S@7MbPhcJS3CnWc24G9ZGAb>5pU^PY+P7vTW|^~mm+*XNhtMV@XL5D$F+XbAo&<Ww0(yWx6VziztJCtFF0*VD#{q<w><W5vYpZ-aCTi*d+Jz4)?Y${>uz!f*TWt-E1|^usL&aXhY#I&0bB-Dh<Rfn;hY!8Y{k15dzVvTnd83tu&rFq`Cgj#jrClWu)WJS;XJdt#5D<dbR*K5<2@bI0V~#M}N9Dyjy`W?$a<2)ktHfNu8hI+Koug=R`%m0i)ZK;VQrevt|)QNi(?)9L6MAY`}^lI^^TLu(ut<Xns6!h3Dd$~a((r3;G<5r{xBc#8qyGZtRkIATHR3KB*b9XJozwO0iI&po`IOkmvj4Z5C*9l@loK2b09ENc-swg={gaCzuCJ)^=jiw7T6-U&gD6PhIWJi1`F&ga4y!$wZ^cVvmTEpMp}x#o!oa8y&Oa5<hk9$RSbkITotN+sgcHE)7+1scs2TV{BseX=jY)C8MY$^3jtLrcn+!ifOVxT(DOiAa+QQFW)|!pmNR&0pV}u+{fRdWscnUeID@9Gx+jm))_kl+LS{rYc*Fx(W9R7Pt^rAciPd{X}-8Rf=BOhF2}K1AVEb`B1YkrF&R2vLv^@yD|;>ucIJA<))l3%b)qyTE9CULr^go)6QDxyz^(f9JZ;&uA*D@6oiEqKXez<<BUH<`K5yN#MD8cX0b|8{kt&MXBQ$X-&_8ux6!}X2_^~+uJ;#X$-ozda|l}A+W&;l{!xrKn6N!*VdeNLK+b`dvjcW^<C|$UrKYJZ35{=`ecn$YRa<_j;AP4i#9<nlzY>BBX#2TxY;_c{N;ULeIZaHGjxsBIrU_PF9O2|zS*}inCr|Cc6R<)1<m-I>xcU@KXEGDH(Qa+M$;QBGCk^NiK7jwPJ$Rct_uL%hhli%BV~Xd(+zp2oS0g32^GTeLh~PaDU<YI%N-!f3pP!0djOS=51}YS@7pD}as_1>J$W#f8=o0v2wqD@;^}%=`YK5_Z)+g&LHye`dc8#k?q%O~u#T87x;fbvJUXTkwLdx+>HV?Sas2L6CiKvLsvH9j`h#)gUvU_hqs%Bw>!jQdVs+5oiMlmwgW=|*S;<G{7)yUACMZ|0J%XRG=%jGCs^53n)z=wtutp=p{0&*dMd2y20Ek6)B_nY@n&VcHgbfo<^&<Kh^gWwDMrtr%Zm1J5ftS5)fq>e8?kZ2-GE0w>gJXI%Z47mqpr{1acIPX{$RX$LD>=CEwBv3#tV7DjB*B9Z^3W(EC!xZ5>nBPGvA4spIvcB(Qq&3KJ!JHiWqbK&RpS$nPegG|#%fBqYbhdeTCDV%cHdc`;Q}$0@E{`a=VJ6wf1<K$~AVu4)S+toTnyKd6IMnJuqAm@=XH&jLX9^Xij`wJ_;xdtH(t^Q6YB;BZe#ySTH)EL=1(ovnj<D;J{gFZ}#0T$i=>xdrn)Oa%SxG=#u1G%i_23_)kon1Y2#MHjrx?MR2<k|{F4voA=;IL}QavP5K!Yb)yR?+=6g2fTRTG>k{1q}4ALkOV&Y_)1kV!Wc>y9do3g5SIY}tVBgY;#|Sm4mM4yr}9oK{+ew-Q(OC7w^eTwm;y?JyWiJ~#v~0y7jSa)Aj7im(J{vlGObQmCF))oJJ#Nw@p}p`=~9X-o!5eRd#cLq5j>t?*bIx|0s`Yk@cB!0cFnH?yf@-N-egM$IQbp?pNkTM2M&5c_Z{niwU6nZPK@x=ZfcW7}*1;m1PM8DKTE`Z=XtW~~OASnbaUr$grOEx}FQ_O$I7BX=?oB7N)tW5>fix`2bQ0h`murV$>LAj}1QV}iA48FFn-UdJ92YhMhjChpPl0S9ah-cgacb?=d2Ynn){2LC6{ZW<F!P!*Zc05zu(RD@58L%X=foz|+Rve|j+<|L;V7*-48D)Rk#bAvPZQsw9^*9qWvK^}C!qvWcj|3am*^&Qtdh6aJosCvyTDX^-WfOVpf0tunyZRLTj6+u`=6~LK1gi1)2Bb~$X0vt}9BqcG<$Vrp{RyD6h;ax0|boXm&W?SSL384R%W)1CHxZaY(@h&F9wt0Ig9B*gv1K(o3oIN(b*Mn1lokYmlS1xiMSbodrTwFU)Zoy8D$7^B$X=`k>6~Z#*eAug5C!WYWu_9c+ct_pTS7}6={gL1WtptVmcO_-ghcgxFFSYVM)S5B<;ZSO{=Fzvg#&54}hl`Q#r#^i)A`tA$Ir%H@e<4*>;Z1xpiAT#|3JZDNG+pN;4RjnVOOoV<UGPzl6lDp9w>Gf9$Sw;Q8K(qB1vT)L(^|)J9X(2hy%a_ozcNdvtmd8PUoP6e?1a!uLj-SS4QiC;CJUo{0Jy+=H`7$@t*!oLLBd?Nh8RUB<kYA@Tcvi0PEXzCt$$+L>=r(fn92LE(ErRW{oWFrFFJPOxh)E??!9WMLRVIQHypP9nC8f@c_pa49=RDMg?#i<IWFW}6u^tlr;h*xIuY(CJ9?ELmSF&%L*0e6YHRYWK{GHd&b<2$C`~t@Nwkr&u0AqYOg2|o#tA$u4agOt_?CkSmVk+My@{fl_h{EH<v+f21TJ}nIX4H<;3#;-URWM#Ceo9KKbn}PlCl#gjCW>-h*(CYkcWya=ph)_<e3Xs9g^e~ghf40v(aJ*NEI<6ED2C%m;45dY_m)erNllA`97u^`gGEbm;RA3;J-RiM<itP%N7#lD#ukBB2fShY(VUkrmk36zb(}LP0hO^M!TW<<xU(UhN~MMTwA3dmoj))XBTOA3||<<rXPFwpt|17340(>ykYpk8|VxaW0;uY?h<cUUob(uA;s!}Tm;JBf%Oi%u_7_qFW8mzZUPvVNMII$@C#9?c11a$$%ii328)HNsvm#8C_G#Ygj~HGdDIZyNHIMEIhpE?n%{(4+|1es=K%kB>5YN?Y>Irw%WCBAIK{LRW_-sFVJ7b5t;}zEEW|PfIOJz4In!+`5_a1)JhvSLk!#FQNc95c+i%26zgmQttA@s-l#XGSMs%NDE$DF+*TnqjO3DL%HlZ$Cqw>vnG92u>E5mDd8+-P7s&N^|Fpbs<n_x|}9Mkk*b3gLyCB;;Ym-f~hVBB?@AT@8f1TJ`w?hYDW<Q71N2?sy>I8FL^-Ym8Agq6(}<Qw~Mu@n8Z=|n5ZVcY&@w6gjA{M-wq?}MZ%^bE`UE0|?AkU2t=0yCBz-ti60ACe%2Ob+jOk1HEHncK5iI}C)5E6*YEe<+`T$Dxq&w5kojxugR9oJ%Ly7UnGxThaF@ffl$l-)l0+H|?HlBT@vfI2lB(PgdD~hPkpqOVLwW84r?d<n^BA;Wg^~KBeMYQrSpwm7d7BE!xMfqzH3pB^OSq8jyooI+S1jj1C5T9uX6Cl1^{Y`Oz^uoS#%nD{affpwhUN$c@oNmDRVIcah#&Fawl!=25Q!#n1+SWl;D*gRM>T_?@zRyyYRqNN;Hz+buFpRE57X;pMM`uF+I8P4t#5L}r6C-HwG!9RGx8Cc2sG4|2C+*g#{!vyVn;$^`^Pd<aeXc*BQ?q0xNczdg0rBv6x=AKJTUSD}gMz%8gX8418|ikGk<`y;v-33r}2Z$wU&;CZtof!@I#qB+_=$IZTP$UmN!X7FJX#J=|C6001ewsL1F5KaPCFV(RICG7~ZaRo+Y;LrfD!!9zhojei}l<)m<m%qjb2ud0lFS%sm!NbT}61P)K%;q;lc6KGKW1dgI@J>j91W7D<w&BbEWzkDDiQ<l+Chrn#h0@a#qSmB5!34bpPaecxrQcZ0cR+3wSg3#|3Wk%zg!}n`iz06PExvvX@hMOEn}4S6M+&8LU^%1x7}IY*J;*)e@Yt@c1hMMs2ErTcz_P#|isyfrVdKAa4@bBpN_(D2BgY2&2tz6z(6a@-Eu@^)3jhV}wJXXLtV4!aP*<sRBgY;HsoaV_1cZQU4JJD2siI{NZg$S4QZl;KZ=lz<0mLns)Nl3uuB`ntOMdIZ7SACGNj}^0`E`}bYjlEBf%XSfa8_rp&}>{8SHD`nuCJr4>v@(Bb)LS2+<`zNGE6J6xb^)r$qiw5;DG9)Vj?4m_#+^WBB<6L4Rcv&*+<6+U{6!T)y2ZS<(M<2A#l-TJsEy_PVF0>fiFKpd@|Cv%yXdcAFy^cf)czOD3fi|4ARR7gAPURq@*+O-Nt$Vr{6dQ!WX~z=MQ(+cW)~G0T9$?EsTVCJcGPN@ZPOIJVfxzy*r2C`-`9>+PzO?rRy98F&U)#^_BV_hUkeL`GV2I%8Jk?3GZyjGQoi)%;9DGT(Tn_wM6^8JIH=5Y=dB$9$F07<3g*$@D5dsmEirQesi*e*j)5XBzO{Sp7Ut!5%tsTR#)-~>fT2nb@)Dk)FHBxYfhN*WBj4qgIDjQ>ai6)Y}dWjgvlS(fn<EtPuKvA@HV{EjetB%;XHbFiNxKjxhh(icD)LRDl5FIQNav2Y6UG@oS)S;IuN=H1?J&rf^g#9t8vR2OL=oM)_QyXXqaJcT$)-r)-rYO<e1ZX%Bf&XKFjN<_6x@H5FWH1!M{;Y4r&*VnR|dnVsxMGSk7UC4c<g~kcH@5ev0-1ls<%5>;ILD9&N^t(G5wAAY<`R#79qym&p4*vz3=rq|8>ba#9h<Zd3D}JS&qP3f4=1(hADb%%4Z!ca%GQLB(>k1-0acfX9x>a)N!?^j=Ba%zyoh12}(X%*fKb)?Kd_)CQUPG_5fp49e}o2s`y^@B&ya{X9SS$WUk}G3t~R?plmKJj}-`xR`P6;Pr-165rW@W0gwmyfz}vwDheBV77bpiq~<owz;2OE@hiI@vl)bJ4ByL_CjQpoRIl(akGccXva46NmiOIfk>GhyEXI*CobR{f$soJZ#-U#qr)l%fJO^SC^x<C3V+kQue`%kh{qZ1pkJmmIxRW>$!!HqL7?}>sBJW1`38$e88ok@bvHU%TQDWLaaJFoFmMu>i3IFY|KvWo#Bfr~L`0uF3S13;nOMUYiG3;o*_rS<b3~roZXt+LZd;V9Z33nYbe(e#$geUz>M3j*9E?>9*AfcZl-i9q1zd=_md}WR8=)=G+p4_;?k3&gk{M6#A4AS3qU=D>b*35TfHfP>Vx2CoBu;Bd_0<gv#Zeo#%*rr;2m|b29Rn<XVQnjbNS{Lw%6K&Zs7}L(&Vq@xBHzO42{nKLGz8{s1!S;TF9{eLRs&jham`UMXJka%zpLJ<eQ^%|XM(6jx8l^jrtZ=}B~}1Lh3SrU)~#M(|GNpvk=VQ1`O-r~crXyoVUHo_R?V<t4=1jxPVL+-GhxvN-G_z1k!2~inR(9jC)YK})dhR1^CjrOY`4-vgFE{eCuM^ufn2*v8u!JzBNzA7dM`8_vnr*ItOM0x%+tmF%lu3=G8JtvQVo=Vf@kp?dAoHy?O&qqWtIKsI<ypA=9UGYF<DHHDTge+B8J;c>scdhO@%fkI8VeUN3q-e-L3M{79EAK!maoHq=h0VJOVJ@OFPrB285DSvKkb|m^~tnc9R1)L=X{?VO6zLNU!{6VULC2Ghe@KxovqUMBj2S%WQBh!_;^olX#GJc$|o|5EyTwlsi#6I)iKUkH7<+8)1Qi6pI)glVN8>wR;Wko-wa;A=vu{v}S9+yL9Lzv<n$~t#kbL+V2{9$$1V#n{~^UyKBK&bi*ynov5)43s+HMUT^&SCERJXk2K`Pf2CuS`a&Km`3hEp8ik#U7=)VS^X<3(zeKBwTA<?F?&``i>SlCCKcg-eLBNbkR~Apn&cx1&ddte2?}7)&AJKJ?=ETgQ-Wp4RI^zIzaxkW$44z9Ywj9(siEgLW?JO@+TcHNr*cx=})3s#|uWU}V+9yO@hG0}VzK2Uh3*~yj^MeRPmA^toH^#T8Wslk@&EHa|XnY<&8Jqx6)i7a9KlG2$U1LuaCX-LcY_fpClhjdBBqXlWm{iS$5a!?jK&u41$`usLLK9GIkCi$o%r!jp9tBt8C5HKuTWq_@AFpfilzR3-iOi+gf^hF)_Ze^%R#<$w$vs%4fCx=92_W8AJS3FT(y)Uhh|MMN8f9YkY<n{H!c(pEjtUO;IJ~=rJv?ir4?831w}_00s;T%k7N`_bTS1dP1)^sakwqsJDb2yevz@DMj((A8ImP(_KA!__jO7tSwzRaRgtw3cD=oc;8lzSELC7Sr-X$x~BSVewzo0`YlBv&a^fn-44vjjYCw)D$0QiI)fWnL--D58LI_1n<{Z&$_E1oMv$0pNKjNjU&#U2Mn?5JKolo^K-Xtw~BBso~$^5p^k0U>$KFl<ZvL}dKB*@8BReUiWsC0#^<U-b=Qd66}R-olK8`QftonIS8+1jBOMQmI#rKN8(k*Qn>4#AEsksBlFVxdn%|6h0lIQvog#BMf_DCAmRxJeZW9OG_{i@rE_?nWj$y>kAcmXSr_r`;bH)Ib4GdNPBS!tQt1n7T0-2D25oLoWOQuFtnu6(KvNI?3yVJI@od`?0L^eOpH^t{u!uBSCw|O``>z!;P^NhVGGImMb>FSn~ble8xQ)d)!|^wM8XpxqC)y0@XR0L{Fo6Ty9kJH-XRzU(+TV}T)PEU51^Cx42yM<(|S>vJ_r{E!BKL1cy_p=XCQ0s?R>D;cxNNaHtb5YP^)W$(_fnTBAR4J%Y3i^B}2xo{)#b$3womcc=Js8YT?k(vIsWqRAiZ_Qc9xKE|NqKfD)wn>HIXA6-HHn_#o&Z86Gef!FrI?8hMO7;>=U-g>~JtqXs?-4?%=E{DMQ+I7*o$9y5CtnMGBb-_kil9fdN1U}kb#*!`gHS!Xw+a_E_KFl_w@ROpQTz=<h5&;A)Zm4sK}9WVF>&U!F#K(_YM8;8Q4YZ(Xj72OBOTlNQxjCskd)=#X#!PC?>7Afx=o{Re`5$^^qdr+i+^Bl$g{ToBliC@lMAw3*-DOWKI1g{A&Xgkkweu{gv&LIL=<Q1Cl{rjdZDONKuXWymn?eSHH7d^c~(4aOMFFw?SRHjk6Epln7MZlNC_;A%jh6G}CNczpz{V)z(=XA9d8(0|!&8yc#oR3WFUHKVlBU?^6B#z(0h;1711;}j^bzJ!$@YH53zx{f{MNIN16Mx4@JBurUt7xX>fksomY;*9pMyVGSP@OCsr@W~aeB#x-_$R}-+wr9*1ezn)mj**~hS*3oxccBmkot#2(`z@=s94sqQ}Lvmgky>#hwp(3#(TAGFLqZ@s48JLHWRF4L#CB}OCCvFEt!#YmnFAtVPMI2=-O8Dr(2K-(28YcrL>;9iXpRiglu+2$$U~B(+cq0ds7iH*p4uMe9zvzqqGziAeGHhl<(#jf$UoC-w-p@DtRRaOgf;E&?!9^&=aF;5(j0Slz(IcG~KR3j{JP4>q4MU6wfmyGqJYeYC*NGQNMBNe_10l9%#Wy1iPFD>q{QBkEp`pSBlR1TWBh^kpvR7OhLFc1AsN2h1`~hJ!>BN|6%#uJd&6*)9eD7F~E-4l0C)17-1FN!nDoo?<`ah=Ynk_S3$@7HpPhx0!H4kM1-*7+W26Cjr(Tk7ZJbT(^#k(eK`>0`X!9K`@9Q@F#1!BD-kZ6QYHJcOCoLkKWMTEmZ^M0T0*VuqZO0-icf@tE9Why8}tf+LJI32;~RC-;>9558i@SfH4~fBIxQzzAbV6cUpp|s58*;jMy_V<qus$>fE17dsBLf|g~VH*oHL+tHEg=&(An&&G3nDC1vq@eY#mO{mdAK%VLQA2;QFRmgp5G8UV#3wFwX#y;hap?*S9yTheyLXYd1W_e*tCJv%I50yXy&_bO&H$UQDO?X(;d2`k6HLLub=g*w^bVH0TED<nB0=$VfAxB6T?ty~<pP$QVE1_^zfjN=4v0&1xYpoNfyY5BRnZ%O&L^-E|4fY=K=rPG%UE`FX5hXYDks;oagbM;*z~F$gs@nYB8cshZKfa*W$2SiEoXpE0iifDW&#DH3gP%M_JRQLMJ<G6$8mZ7N1?wng@4<Rjg&Y?~4>t6O$*>TGgggMJr-7A$j9zq@&1XgVCG+Mba-&i5Tt5N<}Gr(DBxmT{dDg7@T<9S&62rH30%#+yOJ*Es#KNB*;F(INpuGR6-ZL>sH{YXw*{X3X?Pj>iCO8D$a(z0WizsD7B#r=2YUbQqKj1F&p8?-ylNa?pPvYNz00*rZRYfR57s{QaOn71Ht?-eEt{65OlBH%|6P!)QCwEbD=4YmB&oxrl({ZNt7mFYh|V$qU7`tYrwNz-y!do0-lqUIED#7l^--s_#yQK7J&V?_s#v)Nwv#6u}5gd~e+!`^=__>!waHF3u&vIvp-`&bT?JZib4}hLqHUJB+#{vWXNY*7Atn+o7b^W8WUisG|*5wkFjUHgO6@8o5dc<hKEF4zqyP{2h^g(x0c!wriPiTx_I@7W=6Fgk8kfk5u0pqt3P$wle%fq@eg_iGG{<@v*2HmyW#3*A3kMsXzsI1X|T{-g#IR?O+_SIO6+swgsS}1_^3ae0$vUalEvfVU)fVDDYKW##Dq4B!x3MA5C=Huj@3r5X&&_+>onM$)<-u*GJ+=z%^@*PiuMovcI`;iHbilOn^kVWL(basoZxkI?cC+UNF2yDG&Cnr9AF6wyb^Bt7=wU0*emqWoo+vM|CM^G)a@o{rg^-z}%Yi1pu1!W=B7~FAN#hCP;S=qZ>z&nTiEdLbgU=F4dcsfAWp(gh7eV)GHm<GtqY0fgXeLp_Sa!3Q=>Is^Xuv{qV4T4?{O%Z9X3Cap_I2>`lC-)xJX~MuSAQHZt96mB|38XA;L<CAvZN&znlfI}o@v-I}g3^~N&dj9A6WF`ur=D;amO<;NtYi=z54VEeU$E8^+Qjx;rxq_t*7gtcSuW1B3Jky~+=42cSbM;jENmLPSb1<Y6@30F!$$)<a_aw2|C11q-ogWeKv2(oWMT(ii;`}lX9<!e^Jpgzt$39y>tylMNw@V*<#__1nmA}S7f)xEwu&c4CKE?OR6x)wpuP#mf4dZ0LV;&b<H5seYc!Q|v~!YA!NuO0C}eV>NiQ18V{#I`UoPmYs;$V0;7B~w@^>OIJBjWq9HQyJj0nQ=FyS+8>%p5fS>FnFG8B@@|d8t9(nFNhT*xXrsOQGeg_Q$%a3ycNt+{DUnCjz#r~yq2#-;{w^#E%7uv40~o>Bgl!U|4A&I@(6jWl7(>S!NWC7@PHlp4qL$P;RI8LS}BRrvGCmh$=4XgWp?f}ByD%dcDwT1e&3R?1P&idO(Lk86)O{|8kYJ3^b;PKcPCpGD6O92Fk+v|c8SdA+Gxr`D<A_9=pRBA%p>OBqQn-Cf`?#1DYgg!7Qe0m)N1SQn%&N`fa<3%{kI%Aqg~Wgc9;>lW=%K;*!d5{?t}?~8z}CWbYvd_=_g3?^-`XQ6}6&g>`CVi<QvhoPG&gmdk^~WR+1Obl3acRVM3cJ8efMVJ-K;LSiTro2*|!?5}IiY^g~!a$#jq_XdVp<uWFHw_JQaChAWYrv)`T{v%#iW)CuhAr?KS7MM!!bgiE>suyHv8y*E7{cCg_@C^I;GAM(A(q*Ublr*Kk2A~gp)qw?vbJcK%oBhE_adKS;HnCou1@b^dFXhmgkWfp!#ols<PxM#wneen#7`a<k=JCxZFMpH!yFTvIar#Mdrg{uX<2wtk*D*290c9mJSf6Id^J=f1mX0!(f<mJ$Y!7o&wY$#b)v_bCVVh%mg;6rRkc32X$#Wbj6*=Uo{PDYS>xPF)6e>}#A2C4VW357%U)PS(<1~Eblr&0^WLYVDHMd32Fn_gMk@q*3lm^GK_uP@4VLOvd?Q9<KCmW0)efI_QGeIiw37}$CUHu7A7$a9_@%A<i7H7nne!~2k22XJ1WPF&;Xv|%Bx5P5FAH|wXA`uI4iNE1Z6>Np}9yag2oMd?_s#wkt43os_s^`k^qq5u)!@bX{hiChtl*T5;+>%mjay3c`#oSia}S%zxy`bMy%+c&jQj-@w&7;9-VjRQc<SWE!6lMT^s`#$l&$wAYsv@#nNzfwn4^?Uqfj&6l{RvG*rf>d1DpL9LJ5uchdj25?>aU0I75M|V+O8c1Cm6d>uVJw=S9U62H-s4vEVS)#qf*rih?O-P+g0o0saK~(u*T9QZ)wEhFRmJ}daajJuahMm(Cn$i#4}nu6xT$d{u3pRxv}liEEksph)2<J>&B~qpgygvca_t~!?<29|7OELY?6R>!&_cO6-*Y}bS6H<;mhgS34{Yi#N`N)D{A*SLW+k?xIQn?TTchp7-<m2DRZbkQ#d&!vi8C-{6)f_Z#N~n&Z)gI!)LFedUyPB|<#C*$g~P4XOE{8GMNyOJhznFXzHJG0*a1-0nMR!xR;+i5@G}b*rL#mQAI<1Z#jyb)03|Am{P{MwO%=blecl<H7uuAikO=HVsQM%@Ndoqit*{T&zn%BoE?q&k_*Ou@UEZu90FtkM*2&idw94|S!&D_?8N?|rwUZhI??=yHI>f`_+Wc7#1MDF8Fi9DgxE+Wuy9oCO1fz(gzk^xfR?v(8?N<f@l2Y)Nu+IGWdb%c@=xJbZN-9b45cins;-Mr`KsSY9vk;MZpf->A2UuJ#a4E_f+@gRA_pE}0gQLVx3W9<B__1XOBj}g=pk4;2Uq&CAdYI!EhV#?vzTxG{*3j$vtU7~PG9pNT#70zvBYMpc^ea#9&bBb23Ejnuk&})AQyw&>n4R54IcF`MaWZxj_*UVW8dz~D%Y{X)>OcaK{Mv;9N`~u(Re`z*hW|a>|03nZ;$y@!I@sNK>e<x|`2SkBP=cJG26Vyngqn0DdGwo<?9>p{)ZbbUISn;OO)5XY0l)@OahJE=Wfz%~p<bVYRra-Hn-%5qMEOUh)${sS5%sFkr9=3Nbg5NI>u+4ftI*`Bv%snCT@Sf(Xp6+elX)nE7cL9r8o5E~LV@%dCbs$-&cclA$gV!NWNrHomfNjrT`uyw?XMV(=cbFh>l96f4oSUi0L=+FI;bspTs-oxmSMQiPbE=Y+%^F|=cHScXoBLQ9T-G-n?vJKcX{{$kut!k1}Eeq6#sabLyShdSw<DnvM~dF1ZTg2q?)<I{GRaQC$5NO3l16sWz=L&BiV@-ma^P#rCF=?*rT9J#r(6!(zp&pijc=ZgUMC8%|%3_k;H$PtBE}hL<t=rPel6Lwx<{tGDS;1aFFoEJb80ycGbfVWKJ&YAr${Ts4a=@pep2%Hlc3}w2(M@2=t)QB|VjwC`docU!<bS`d+L-OR~K(2evaPD~oGfP&g&8WM{sbivlS^u|Qy4dgr4zwu$XEydoyy+2qM+5g0oguyAiTYcPFR9jdQ>yu55Q1z>TdHh`TM742Z(<_F|jgTGZY@7tPBI3){!TUV$fUy~tFjzJNWdu1ma5Y<_yVTZsB?R$s7jKUwxWW^WY--l$wa_G^AmKqZqFqyON=6F0&(nr2FBao?}Lp6AS<|G-~$;lbDKp-mR1E(yw*R|tU6$|P~f#l7gM;TM@D^+Oqjh7Uyh5GplmJGot(qw`RJm(U^)dN3X445DZcb;fkA)3K2)1ivyjH$-T>X0E(QFQ>mvlXxpBStucFgXAZsAd|7OTKMJ;zL<JufE@sfT61CMBg_xQ-n(rjh*tCgJ-u(gS3w4AsJ|z%i4j*`CUDkb#XSG$2gjt3#G8r$m+9vA-L;Q^Y;_y{Vu^%uL%q&<+1wzooU3yh7`2*s84<UV-Ja1*V5z$@KP3a{D{2^ae_>i+Uj#vSHkK=TIc&DOi~0KIfGvtI4vl4CPp?1()&+Ai99NikV1MP;A3)QhK(NnpqPXwY?WUX01ZY&9Prc+sVrcc5?;JHxaX(%>(vK_<Eat=>~|I7{aUZ7MibbJ<O~eO!-8J%#mGUAxNsx+s0RLck5Ej2PZx<-gz1wHfIT7O-Z16utD`iXJeL{U-QX1KvqS@C8Xav?U@an5=B?q%Enl^c`RUD$l-QDK)|y3lEU5vSID-;Lx7@6Kgr6BwEQs6rZ=QF)tIvfzYF;s6-tsrJ5I$q-BudSD-BSO!CIheNbrVf2S-kEULr2J-rlCYRBUN`!u(e{^Xv!YhPf6F3=_HdT#vIndj9vvPbh!Y@c~8Zz==;usQAwvpMUoe?j5WxSaYx$I90ap)eOWq^Id)y>9bFO|33j73ge{J0X48g?*71FcrMnS`@Xc%n%ta(00_-5NArR97-WTtcZW63gug&76V6Je3#u80>lm!B*mpk68Jp(=w|A;pOC?Cd*0K|!VXaw?4J<q!eD6?8EP{#et;|SL)Oh4Uk-dFH6Mc;1_RgIdDmf)-0<2uVOGv{*w!+f@Kt39UDWw~S>S&i6pQj&3-`P~Z6X4Yf$cB6Lu9khKASvFYrBcFiuiGVaI&1ZcCZk6;Yu|z3TiB-#phcf@8Eq4@g)llUV`cN|WO4bNoiw=8VbDnR@=2TOm0_IAfQIw#JZ7bIvz$4fMUzKPv_(2i61QmVPW9>M2Rmc6bHk49?YP?tni~SF-RNBzS^rAYk^Uzwa<|u&ezq2?n`%!VcU<&D5ifDg$p<4RMin_S(r%{&ONhJ}u9cLDmIdOPjr|pJn^&XC6Is8S5%)KQl&vE$A$P+_y5jext|JdKFVF~5A6PTW$c-{R{VeXn6!dR&$yMhsA;!)PRi#)dgvkXNZY2IWOeb1{^k&Tx$99-ot1EJ?uF1qZG(?FRz^SpbE4`QkBJrjOoWLCg$ld%bK@cOMXms^Zj&i6INtnwqPTDPh>TP&(v%^HcF0Z7?da1_W_T6{6dY)k_$A19mmRt8#x1bIvk72{FCO$8K}CklcFDhi^+)W6=EstptFwUv^rp?%?&N+Q8H3)c;&tMW)JqL{B9yc@9%rTT`U7R#9Ts>Un7DMTe%<lMoAvrD6EAsk+CFrTuy`(fka!cPy<HViyfKqW9%mns5U<L?7=Lw~4DFBuYl?jdl1xo=@=h92EU6r4?%hfuCx@{+Ug8Bkie^V$8TU@bBkFw?-h6p7Xxiq^PAyK7j5H<(2cBM6lG<QZ<ov(kt(y$8&|X4Ja|Y@>1l8Z)_)Vc@wjYAZgWWpJw*k$P!d_s)K#d}%6ks7Ski4?J^Uo1_$|R-TUSzT%^CaF0J;s_VUn1DdE@D}@!BF2?7O4SbrT#9V_dwKKLGv4*(%q&#YuRQPCcfL@}bb+^;2`6X6xD`Y!eNB%q&iQy7L`|<1gdZfF|b6GYmm|*qET=_!&J<$W9Eg*9M165XwLsi@)>MTb3xLm_KOjhs!NJO-{nK9>cbj?RYS5!{-0oFPv*yDGv-4x`AQLxwHC>+^U(U7<tL*T_AIvgA^pa6qh^w7NwQ0Jd90&>W9o5ve5i9)9p|7_YqzWIwY6Sk0yd^nUt(#ND;4)zW--3xN9JkAvn^d*AS#*+#au_&Y{!YLP3<ZTJKNbM(<+D6P==HVGCscWL(Wtkcz&@$%oau<1rr=T0WPO*`|RC4>?61?2(*7QH=>*O{Y!knpR0$g%Vi3;#rPj4E_96vrT(W&qf|Ne_tFt8klJ7#k=2P~u#fK)c-G)Q_sq;^9Wl>ib;S0<@Lee8Xv{O#%_NSpx#xi-+c60t;-@$sN>QzJge#fBx<5`k(lj(kDa#JObIDK`-A7c6n%E`B+9o1{C-vzvNTQtpt7D0ry{!%T?1Boue8uz#*-OY#w!<hhB-yzrZ-Ydz;$vud32mf5NUg?kC{O1~7nh<)Tf&O+!StSz7nd_X9;86g~o2-_;HHSB8Vvl>i*vnbK1+wjSxuUuUF(E-66rw{iIrcL|-^ila+TRTym=5dW(#?&7=A_2(~9Q3TGtbYA{Vw-yG2pQ3EO<aAYdD%)?on>tBw2lR7$Ih1g1tAGB`f3R+D1AE2qr2<h{CE1p1omgU=QP1aMfCExbIWO=J}i1n%j8LkZ*Jf)At+6P=*m6mIstm3#;zhbARrw$5Z|+<S#%cRA9($|9uOLV?Z<M&AC2yQSkp?{VF*2UoIAF&3#JgU57?|2n#Y`<wuuvHEw-_N{#7slC6pLT>wWyqDXBY1c(wTkpIct6gsl+!F$7}+AI4SOY<V}Dp$mQ@#Q<qJRr8Kk6C^Mo-xy+n9CIez*)iQTJ*@|MozJ-Z_^m7%UnPwWBGYddnfOHR;cstz%Fh2ShIx7IJ6ac6k?ToWEj?`NLbl7!+0MaalIPRW4v}PQ&wEgT%>a!KU^}#FNtu*68!_Y)(luqR+<_WLC)9ruK-@%1dJ2)tDAe3QAEGvL<qB^V_Ec&FyXC3F<}PvZekF?LI%<4OINtRKGl`S@M`1z)B&VmPo`sXBAk)^z;Dkz>G*c0s09ZJG_0P)#LZBS~1oO5(a>sHpeBp6@kdd7wHK0$}k1+G6_<7`|$#=k>(O?2J*0{WE_uOY}dhJn>>F_LERQnNY)}X+WBw7=I@r#wLu=YCrY}}{cD{TEaqYRIiB%M2D3kt=EgH_ZIuz$%}0Ql<?{c>nXJJE$cO6^xG<4Jdz>~-`ejun%&C*w8(-q-50@=|Mne3_i0y!{e?RmourON@6G-ZbEVi|ReCq(F`$;qhMLFpqoz<2XKL-B2;?SHrRkE96Bc-(~9=Xy}>0zQRa}O@)*~=x6!}SPbX^BK2@KbG97=-i@U8pmQ;dPYc(;{h>Yn-PKl67*Wk0Nrw#fNyy&ssN0QiCDJOi?AVvszbu_}jPl;ZZkDO^+4ELA>Y?A#2@Efd;G9)W!OkhJMY!fNaXjY@wsGxz{?sB;hJOkDcg}MuBI_-@@SrVSnlCvulN0xWJz-_QW(oWsQkP4!5}+j(XrW7pwP!fLM_+l7d@8Fo{4*A#d=za))I$<MuJ9$^jFo>cd56;3{0`XDZr71z(7@WdWY6DEkod*cR!w$;1J;Oz0jHtoJ3+7VH673nlS9Q0)Z;V%JmDgjD)oWEmQ$s98J}0BQynHl=Bgt5<--u>V9ETTu=dFvNOpq#h?wIaxdnXFrAptn45>`m7)N?(Eg1*xso#AfqZ0Vt+BoFm+IoWIcGu00#@ET5vfss6Wc|BXU&!(c6CG}rGKT{5LPMv8&^i_S5|sC6AH6K~;wGI?Cz9B46_@+zTXogtD<y`_X}JY7j*%(_Z0IR|t0@dC`qlBzxL)RC#ZY@&xAt17<L(&>qSR<Bb9%`Kg~0%WOZijN)2%vNul^LQgF`r3L&L_pT2v|b_JeaPbqToYW}VQGmK#HDv@($T3{I3j;=y$dxxT7<kE5wDbHzzwZ~Ihfg!`l?o^}V@6yk(tYX!ow%-Q^grlSWI2AoC26>~u%4h$)a*kNkqU?2jwm6@~aa4h#JQWa;$l2Trqg&O~N)agF()yejD`|F5eR4<WGXb>o|EyhG#)ruWc=idyT>aBnCrGZ9qn=)ufWT<M$#qD^xy14g&`rOCq8S$fv)J=8EcX$vZ5n6PD2%Zb6|J8Gw--n_#QC?rtBdWR$+yl?yJ}aQ>#)7yKb-3e|X|c=b=VR8#ucelgR7VA-srI^a;isVt5T0{K^wT~zMn*%d*h-?VYvD1y>3-7bU?xI)c<Rq&+*j?RMH|n}<nF(I;sU);)f<dPyqEO&%UmXHM4zO4UDTs~bcFkQFB|=8E{K+y9WJry*SR5C8s9bk-oOCW=Jgi*RB>mjs^7Hi84<9esR9FlHC%%YuupTGW`Z-pH#>Yp%to1XRj+g<D|P|}ExXHqd0kFpU`Ec@<u&Jgo&-1d`HDe^lu#nwI+t7^GPr4GfDVl##*(oO^rJEj;1o`tPjC~wzH!bNDb7K-)(n+zTagf>{(+p6u7vuOAU=I5xfu%n%VCpzPF3wPo6g-q&XW~a1;?w{Ff7B?V}@jsw;DNs>@j=N6j1|(y%3k52B$Ggsa{e+GcsHjjR;||aXN~A3282TXGF2I?u;kq8~)`^NsNmUz~y1JtBbbo&o#Z0wKC<*x&Tw$lZ>41Jo-Cca&$$mrHyOHwBmz?%M2{=7A5<FkFn6&W|_g(YY9?NE5EiQq}KK68Zyd2p~`9r*?Gq(HUc{eIo4Gs6!I$7N8EtM@JPOsYSk!QCo0Qc6PYKk|06hXWH)n~QcEJ<k#Xt%L3?9Bs$?}Op-?iA!kIQ%r0Z5H7uBGr>jYg8oheOr?>BDRJ~-emc}b_A>221hSc<^xSht*IvnVo#W#Mk#-KyW*S)<2a-!tGqL8Wa8*rB$#b#&H1#M`}-K-K>OQSZk)4}~`nk0FwUOPma}_~ED&!$*d3_^DwQh%kY=p)eNYEKo`6733z4dOCzBnG)vqG3SEYKITD?YgD|Z<lBeU4l){3$@+n3LiTXg-YwYL;nX|gUhXsrg+n5Dc~xe4+OOj~*Jd1W6sxQgW@^uq*SPRuP@l11k3{cA22F7ZQJ&A}!FCVspwkjAb@Lz(G(@q>LJSRHW(#m(SK*M3%iT7zyObPeH-de*^-n5v7k6<u7<zmkXZX^ce-Sg|K*G;7y#1f`2Q7EKT==2smK#!^hGHfF87rgjpll2yP?3g?OEZLLGa(O+lUWzTy1UE)@O)e!s))s@m{r=HZ@$;uR(Z|f`Jm}lyJ4h6WSr2?!31f?bdr6~F)bEYhGTlg3(CAgdE5vHsI|qFCb-HR$d52(&1T=xCj6JD-$L%-C#84cNiW-WiEd8WyGzsBeJPQ5^EzQd)Q3J=)#w%ZCz3CY+pDbx#XedNImHUwofd@@SFxH4ChN@Mos7yuRqvTZg^e0<2{lcI?n|GD!!&3EoxT)|fzIeC&s<uGvie@S6$#VM1F<i%%4gJ`L3KOuoku;`KfP+xwFCXOP21;T@3oWdtggsLOr}22rcvz?sUpRjaeaF&oB`ML2V%#$FyM{^RE{_L1iyM;oxUqfjML?0ivfRDoc>3L@_R3<qJkz=_rh^`{%KMPFFF2cs9JEI`_r?h*mNLi@u=xTKXq=8IOP5i`cGRu2*J(1awyo~AHcAfEdwgwA~0e-#u}TJDwGMuXqZ(z49CWEZq0ovEFl?P4ssCBOu%=1C<n`}EVd6qY<SGdqN{mHXXTsmw}tHdu*(ozJOi{eNKc`%0f^Sqqs-k%XDomrhQ6fQDt=9>S9soop626v>?gQ#mQdEruFdBdvh!nKnQ{s_c_^&tHK~IK;l^q9w<r>!NIqRW9E_2D&<vhJ5Tmlq$w8iGWC}@WDQse@Leg-cjV*95AZK)K6;?K9wEB~>Y@B0uNS)x}<qm89gw7qgqBtov4G~1ZoXN;;1(%fKa;yh&RQ5we3?SxwHa3+*M+iU=kaVbmf=j8tf(yAWzknZFbn`;AB8L=7t+B^Yk%c*aztg(jZP*4Hay1|v*%YOOq>5UpU!IpvBaqmctKg0-@^S0}Wx)Td-%fzm(uwg(p9XrVYE<4{)My(r0%2IikeJ=5)K2U_G|*uoH$Kfxrh-7C7l(;pDYJOv5(vr?Dh4K=TF1Uo#6k#K_chQMB!G6Fm?~mng_Vtq6?eh^V>72pWD!JWLQv!tEGe9LWIAC5&inzWu_IySK&(lhsCUGas*%IZ>=u+L3XLsevk-u=xr1SSu3?(kscA@(FpD;f(K9bQYL$|?OfcktB2lu2kwdnRPd8ZSWebhvxAdL6hiOkUkt;n7>Lm5?O8vRa>o-2QV^Zim73V=z<azJuTIyRsjIu2CFWZZyZ5~0JJHUz;8RuG_sEERYt3DA`<b&;fhKD2#IFqs3n^?wI=8@Dl3%UwoyH-a+9Y7m~c5iL^x~ge3c5CG-;h(o3S5+wL&_qURVPEGGSmu_?C?-BNzn-i$km(Xv8_WvPicCDFA3h&MM~z`2aR!DJGM{N~xjg3T<jNHi%Le2(UdmO@<{&q~@>*!59`nE`3QnL<IDf4b3S}Tzxfc1)b-*ppX2~cwG#kR59g>)n4jeS8U_{>R&b&z|nh9TU5NIlW3_TotrRc3g02;M%A>#9(6k!i~();I0e#I}ph%(Ix>hSnvS^T#&_~se=jfr|9V2U_-#Aa8mWABSJ=?fcq0zn`?i9z@Qrj~eWYDAa6T2Boww|o5Hj28gNn=yUl_VS0v<CpePCRr3GzNk2=V5e>-fqPd&od?e;@Ygzn>z${#NfqPBRDGG4=MSx4Q8ecE3XB@5J6t(v^6!+9r!jBaZ^KyRPk3tKKc#`J=8^{g)NHUp#01V}-eW=nXwlqza%cU-)_X$NYOriVpTefdVj*IgjkoqRzj3*MB5tBfIt$99$CY#gRjJ)>gK38)plU_qAFjj7AZywpt75K(Sm}I3*tE$8?UHX&)_c^m-5(|&^zrAQp)BYhBqKGj=jLil2e?Jr!Qn_IgEmB|h2$$|l8^{SavUOTP2&YUg($#MF8t~8k@{G`<x`+g2LE^VAZfWcP_Kb@E^1P(nyr2g#NS$MLvsW)`+(*Y?zk`3NF2gx;PX*W9YT|kD>XdpM{Zh1P^f5x>VVc`h*5QHhXyQ&UJ#&PjYBFFFiNgN^2Mss!Z_@Q2)OZ|6uZ@oP^7;bjyZ#cAVUmYI5{a%=g0Jl`wF5Fl_n~7Uj@?TY&ry*aN9p5qxH+=D?PEx)yzU$k%prKQ_K7tQ4b<a-409ifZrxu_ko;0a5@(GliE-o(voU>idW^y@!m&95Kj{$=-dXTC(5!b8Cb(v^Qr8R7@G-&A7U<C>09LYgACA+U|s>`BF+M;Rdo+3sHyhlvYr$UzAOze%96BxrKI7GmYaDm&YmsEn_Tv+HZxv346tncfIU;H<@Sr@p_L7<+p9pFeyyYpzcn_LDN7<~xZaR#@8$|N6#@&J3?mIacP*WC)oZ^Xja1$&Wcf%wv77x(k7Wi3BvEiGUf_-%=dkq@*X0>8uAaoahuW1ctIdQAyLsK#;)QRR^>o)azUi*AN2hM4%7X+70q*sT%se77jzj0Q73LC7$;b#t&Qt;H9Ghj|Z^#NSTTyjLuKZlPO|emHhsZ(zCfwcWbG)@s-`8)_{pUQCY2f)Wh0X|ZiwXw{egaJ<0Yo)@$|17|sN(%67OX;N8YztP_{ZnOow+0Qij$EOxZ2&sa|?Q!hWK}8(px#ZSH(RTKe*pE89@u2=GvA(xLP`_O1y}5gbHUeqP!|s+?487Otcb?b>NGV2mc$*q3As6aRyxcwnT1%5($R&1q#gO;h>Ko^EPd5_*9oFDa*^FWt1ckCP$thL3t9oT;hYAt~eUE<!quR6l13W6__sTvJ4e0tmudiaDY+;<}9O%mo7CHQ0o>+Vvy$0=vtJsUd|0ec&9h{YgSIw>8vJTkXu@oNia8)ao#L<&lN=ClqB^lGs_m8^G)AxR1exSwonk!Ps<hg`?rk+S0p@d*%!#UB(5!4zY8Dyq_6zA?khOfi68)+-V+CvcloBp{8mClhnAa=a7(AFu?kj>v#@(NQg4}6$1^?AN5Z!~D46g@fZTl`b7y*;|Dv-P0iY!aN#$}-L&jxBs9YIs2(6&FU9t)r11*v-ci$&DQ(FB`StUHPesDn7w#`rA9Rn<O^7ci|`iV&^ONW!*1U23iyAJMEvpfP>TJ>zc@7$CcrL?yi{$B~T&As%w%K)TUK>&UU6;AY`<cVx{;3L2xiXz&zZ$Ca^d>_dM`&Q13H$|oZFCW7|n;K~FrfP3Nfd5Gnos>6cA8jAj4LXtJ8kjTg4ctC)735gf5+(3V&IqD8?|fGbekdGQoRZtO`G6pU9-s40UbyyeKm}G3BVYUWowdM6@?V`)$}>te46F8Qa@A>+qM1<tahGH(%~G^@GH&y5);HRx+KyNXYo*qaV_}xfi*$K`0@gg%Qwu-N4CIo&b6pJ$i#qD(GmOBWiXCS_(8prxE6I4xC;(G;NmC=Z=aR-WON?q}3fj*U3~pIzB#sVZ>ZBeMZ~g#Zx4FZp$En<*Nge|ahF1FU5Qmbt0a$k^(JKI8XQZ>}xcAWWc5i(@kl)5)H2vXn8{!;r3=I#72P<}MCKzN9kDsGFhRT+cEl|fQrfgV)^In$f^#wr7r+52Z#|rL!<!p`SLenLh0-$sAE_LGmyMF<bSl%X`Ur4*JQoT2aQf`t``^>o6mp$E8?{QW?q{8$fDj09@IK}R@P1NtN&Pv;a>2E}M`b1@pD&~dEHMh}`Zx2oC0gY(y4NLq=zMAT!)`hiMXTmVJd5fVeR>V}G&}<_v>yMq&|MZW<xqHUa-lGAk2)8ptxhm7}gBiC9l~?`QDY(q8%fQB-f50Q@wn{tQCASj#%!ys{L%V0&!ssCYgYtc|JRKfyVD7Pk`B;2ufpgf}Fi$0Mak2+6$NF!9waKf@k7>={Pxnw5VJIiKZ&%JrFts*o(W2~&TaBTX3J@FWtW8woUGgTq4e0xQxyR+I!((<PJlEJkre*up8e@Oa%(yJL3?%5vpnedtTkv7N5R!7}=8%N$eNQ<TaDQC-LUfylESX_&nDtP7<XYwXj;-vlmoNoGJM06=H65vS?~=ME<0Olcf=!2n-4!4&E?pLj-sl1Ap$@;ascb}y!q`1DFtACLhbeTC?^EF3Sy`*;TWzeGNqX+AN5L$%Lf$;%DYd0rPUR~zw9VA+R9%B>js7;!Ey}(vBoe;gOMVl6OtpY(HIW!**0K}ArVJ5ZPIVIB>VXuD6D?9BdEJgSv;~BUhinUWmgxGF*y~F`h>{gpQg+L|sm3_q1{-cLr^(lks#7l#Geu1>2?}M-mKTK;^T?fwtp#rG_NfkmX$YFH#3X)jP*TEa*tUa4xYDXpiK;xYD*4Oz4v?@>PhoTzsGL@2)r*>Fk&bvJ^lDqAi0RDC1`_|oNnDM*Npw+T4;0B@1cXX8VHdNF*cL9JUu6uA>{r}}1<a4YFRI1iBZGL6e)wV7P=)8kKHioW%|IuHkWSRg@1n=xb5_<%L*+F4`)@#JiU~rbr`Szwb^}JJh_sm*3Y8DBnMl{*A~Q&ENNX<??}kE*o{-N@8J?Vf(`qH@Im?r}0Nl8AD?+MuOPs#l3)`a%lc5h4IWP!qU8|x2#m%2ZB}SXTStU06eTpKR`NUFdc}Ak$r^S%-z17MIdu+yZFTDz@=k)+r?;CurVV}A}4|fV?tdx8}2_|#=$EB~eYDtkgqFvO6+ffazUwvAE+m!NGc9>f@^tVY$5S%=yHgVEa1^nMnr8u4KY{A7EgBz*t&*0LXkB%m*0s>1`M#oR~wvI0mog(NnR3Q+1IU6e061@oZ#H8=QbA{?)U-tEww*5~-jX<PyBhD&9A<U*D+prTb23RuL5cI`US&k@oF^Mx-2s@y?6c3Vs{<v^1(t>wOC*no*RPdF{ye(A*P+68j^#4arc4dL@XCy+52oT7DAVLDZV*iGac>pHtpq3$|d|NPQayHBQ#SOoF5P%+3|0{-HpVk;QU871%WlmwqVfv3C%bF?fpT(30OsfO>+(ao&(6Bgd0AHEl3NN_A56t!z;u+9$Al85X7eRTj+jz610RE+~(X2;n^f!(K<`HtyBYN3A0w^Y%rDS(^?@Z|}6A{S@K?I}JLrvii1YrWC0&@bU2EbAYbA`9cYM~5KDy!`d5T_FQQ%bFcofTK5>x&&z&rf*Yv&Yrxv&wgewX03Yz2BDhoU;PaLbOfGOTF=LthH|cXQ`#ESW0w_Z*|(3)=kA7vNp8yPJfH9H}?8YDJ!eP7OwclkM}#yi_XW5{m$qe7p>EmlqEYT-e4-Rh|{8^B(%w_HgzxH*(+9xR8H5Zw@Xnn_UsQNpllxt)eV0+B|g<B;WbM@5=o98_w+q|yn*6E46VD<y?Q^DU2RDe0!2=$rd-xg_!x|#1DPWmxDupX{OeNvGPy<X9(B8%EvmI=VI!V*-_3S6%H8=u6jrM+u}<Dn&)F|wkD3wrq7}-+N5|X{_Q;Jgs<g=#aMLN;+tgCiolWoQO)*MScJgEmhGIA!>opek$<|Lh+kSnfyeV<=zWy+6du_e$o~_^*t2<Sp4?l|_5JH3p14wK_I6fd1NsKbt21&NDL0{9@ne)z`YGS`?B#WqKHP2;-!B9)094Y4!?j7rw=djLpB{CKtQimgoYArr!^KjPvO5HtL@zbG{7rrpR+?DTBUP^RNJh<O&Qw_G1()pQ(U;ADS<@)m+c8FaHt?OD8r5x-U4TZDB75^V{GL<Zv)>EkEYbrCIjQAY!bd3gUMsm)mHbG@2D_a~nW~Z1rPC3l~qLoE%78r{WHxjL@C39)Hw(qnKC1*66@ViA1hva)Ye(ddyqIm#=0~<^oBSbVQOA^U?q)ffd{b$TtF%sX1=W-^fdBF>_{F{}XMx9ZW)@Uh~QO0X$yi`(o<-f&|y5BYlPwA<H<q&IgmW&EHpsgFEF=0psegz6zgI>v({rP<AmF;M2&dq3HN9mXBU`eJt8tel?Tt%WnX%vudD|a5}Nh%{jL22DEAi-H1Y&+`Q%-gVlti5EE3yDG=4kFG0?gT=0cka$q=k5<Vfo_mofQf39rnQ{fMsp)4-EtOkq9-AAqOKsAK|^JgSU4x#$WzJiMbD*FI-OX$ITLDv+*e62rCQ9>+f`blx8Q`}`VfSG@As#s+u70mT|chXKYd(P9MpeR`(Mu4vC}3+{qvzdInJu%1c>t%ph2b%tz;Jis35|~1smz-f^j0wU@QOEr+-3o<YHK+4?efDl7jqyJRRfre^lC1ijcoBU)YDy5Q!W$$x{?4F{WgIPREWtZMU(ntXiDkYQ0Ub`==O%{tNCu+YI-@tCC78AJeE@sNFjRpmkrjQh4$5HkK}`Y?V_Rr3&|Aog!8bu+S9?9oz}T0|FvC?Da|{gb0xq0R4B73>cu{M2HX%<vqFR24!HO!wi;X>J~_FtvkGEQ3%*5kKo7DA?*bgT&O4#`BWa|tUV(v+VRm5F9x>;1+oDXC=Zx+Fd)J7Xu$#(9%_fRK!e!vQAvQY!3Y?<IN<^rAXH%b_=p}K*o6kQM!*3LR16b*P=hHy?4`6z!EkU{QzujYdOe8*bKRr7FwT)k98N9{1qI_i9xU4kxwMlD3(UEbD>^0x3k(a1CB+J+WyP(mj8a&zehk*96dNd1x<~xH-dmUGVHk%Hir5>oUg`9wzu)WEy-z3Wv3`H1pGka}GR+<*HX}krJVtbk6J$z{`9ZxVgyk0tyH07QLZeD$uKVaGQ+wyWD)PH-5jPicH^<cCKPrbt@mi_keo`#IzJKEUxU^FZSH-x=!DH1D&jyN6Tg{zHv0F%#-7aQVdpl^^^in&k{>JSizNHf1ryZwhM92auO4$lXH%RVyICKVwT8=aEw7{t#BoTpA!kO(?I3<eXI3?HN{JU?hyERc3wZ=h*8ErDdHIuAz6^R=2-y$_BqqO@djdBbcCtw&<V*^FymZ|^7DJfJx_Zo%_XU{Yf6xUUh&NZenj5E$b43nh>gSdCgYSEgrDj6^|F{p%@6M2H4&Kd2${8*`sv2r-{DTO5lbsVTh`aaAVC#cF<ySjS+wQ$qveK>kY>mBPkzskS!>j#r_&M(<x;zK8JH}!JR3#VI1Ijnu{F6=_gQFS&CFX_p4DVyevv>X-I|2R8@DTa;e?91Wd-TQje_#TJuqb;S&w$#=8AJ1`}`ka$KeJ3f575fs$Wqg;AyA}uakaB}9hvk^>INJQpzlZ1V=99Mu4H)yv&I+a;?pvEr<g6Z>j}Cg}<Lg-7cHUvzU31JiVS6lmQ4HO`>q<YjYl^~pWmu(znk;8rYohG&ieJA+sI21%r-ZIU`a&IuaaV;HeXiZZs7~&_##rY}shB<H=$$DybaOqvyVi(A8j+<iarp(`(B=h#B5b*SVsXXE^<Kr*uZ&SnzKn&5kvC$oa2^&G*Jfg+RP$3qy)Hqb---T?qu)_>D5nuVEZbG6`|I(T!&#tKDRCqv7bH|Bi}I%P<?J$;QOO&tug)$lnDu{E7O<)f^yd5`RhrY$gVy)y;ZBni$_-)3q|&WIxh|pJUyROC`IsoN3`Kj8hl3E*UWh@(TuG41W6XchBv8VEAlC1E==3|8%;?1yEm$c(4%Mzj6F0SbomD=}pBYa`CvIX+uz8XqqaqB;gII;_As@)4Sy)&=B{qVdmw-%wI)W^bcBKbe;XQgDoj{8aX_2eN6S-7Ckb)o}h#Dz}rSH+h<mmADkq{z4Y(#WNdxQ`%IkrVe=C^QhnebcK*T|OvwMcIJP<jqQphA%>0;x8$NN1znJvJJVc*gQb#ic@p3K3OxswJk0g4S!I%zXZl_mzhh=9e5j1=gn3x~vDYqSPtP-L;)KX4l;*>AZwWI!|g{l5@(d@w%>ygeu@1cCSmK(4=^BI>yTF$^D$imgn)bqmM=No==`8nPvtQokRlFdYynA&&nu%bxmj9@9i%Y3X>2zhcypo*GaUIS*KVhk)mf($JJNGNxk=%(kH3>OKsctJ!P%4!m@hBbH=9>#HL9UK%b|<jB=xus^Z+}p)DIfs@AWf=RerwITla%{wu%p`FyunX*=~Fem>IVW2?&J)nB@MHA`magD0%?Vdwu#99|EJlF*T;Cz((or)~?fu(aqHTB!yalG^e}X3L|fmJKmBeDZ^zPo_?PTYfShSEmRA82NhDnq00EXFMYn1?4ooUus%@p{BOp=#(1IbE2#fWsS?Eqj3LwFK1qM9X~C~mgdb23P<9Y{PKylH$cI8%z&K7nrp~-K_k-mnG)5_Gns1_T{lT{?XaxLxL+4Atc=nzTc=MSb0@q!k<v`MKYAv2Lc4$jE3@G|W2O8rgOa^Hgf(ZPbWFx_o0^PLf(#fPrbl<ebI~dL-&T3$y=PZBGHa-aV;(0IltvMGC6SL4)Q2q8mFuR}nlTG??#>}oq!d#v1+L3^sRXDLxr!wTfFKByFaR7HkO;)#crX}^rfC|fACy7J6UtA-2m_{oSc)Yf7NQ6vj4&`G12Y(Ck^s=;!&vy93Bl}O-i|E}-Sywazc+i&Nl3d$Royzek}hQ}$Or)Js^I7sJ`XkPT#D7d0;~NJ@8k}|o&z*b?0Dcy9AW4J=nkqeP4+3-2x2Y^KUOrE6y#1&7_pz43M*L^%gAW(d(M%RYcL`$!c%Ovc&fp+c#=^LJQqzoT9mxNd3skqHi|jNzpj}xIM>PZ<aTM(^x{hoG<?KB7fP%41bx5z!5psT@AXOhW@XB0(Nbe~m9$Jp)YWz*O8K4;*>>(HgUn#t=onrNEQaE#oe}c*b%|9TmtR|d`?C-dRqqF-gysE!*w3Yv`1WWvT=gZxjvaXH+MBP>!66ev&qsVQuo@TZ&C5Ix`F6yfwYw+%Yv-1tcAxrE0{i4rd7DU&mp#SU??iLEE4#enGu;+O+5d6bH+bDMh3q$(dH#dA`xH@-&T!c}iA>t4SR>poxUWNHJ6w7oMZe6DALYR1z?0`{O;UiW7Qp+z?QKaPDxmCx+XoTS#DWA2W=+INp!eH@!7vAEZ8YVq^k$+{B8vkO*<^LgKV{6bgb9TB_w4wEV25mJX=cW!hlBApM!4TTvOvr|FN4Cyln^q5m?W<Ljf%q>SADy(-xdj!=iF{{P^=~x2da<CZ&TWm`Pe#y7~<#CMp#OI^+r61sy(gBGg82Bo4hbQ5*?>m$(2>*NY{Yo#qS{Lx7rpT5|C@oOz$UzkUE~jD;Wo-ssV39=Qy5Y1VNqV8v86vg)kQt5M7y6L6FujV4Wb!M{5Ik=;eGL(k?l85np>W;x+WY-+x<9X3TtuHQfH(1Dp7mGz60DhU_CL4A|&?ZO{|Ei>A`prd)^niwiYEIZ;zJrAltpVr<);dM=I_?2EY`lwH#M{G;sNh0iD*c?0D|RAzde9M72vEODs?ForQJu#CKPIBz>(*y9Fjx=oN*szxqfzb0I$ic3#lsZvU6EXi6^Cpey{7bckr=B55_A^^h$9(nD++}>Cx$0f76Bi7OW0t8`2;?3re{goRY!U)WUwxl;fJ7OwG!rNl15?ASW^f}O=NyB@{69|(Yr(&tDBeWJ>mxRIsi5+scu=6-@FK&YPSEumYjyg%_Ng<RHx@rhZk7D^HMHH6eEZelw5JGyDr<|q5Ee{1gn*dmibm7=zvF!vrzdB-wbHBMNmlssAVNnUEohJZymVn4)OKB`4^lT5tXJg7M|KJ_mZr2!yn{FXodoZcWhTbsTMJ6J9hi&RQy`8Wh@-yAGWCdqW3O_`C%Lx{t5Uvd;4_Q933>L>_k=|P)p`^l3A|f@Iw+=ME7*|J2I6A)Tu8L+k0ati9ciro-O}9{rE|RZA9(sv~%d?b`BYD3SZ>sa}AehRqBBH3efZ0x+^OW)&Nyi;-Vu#g|%pxKnALxm-!m58e{>S0fD00^3*0_RoY!t_?-y-}jxSypPv@S7yAtC4~i1)qWNT%&1(`yw()MI((s(B~5yB7+ja8}mfAD2c^Of<+JgV``7q8gQgq)3k7lbhp?2gjI`+xx<9SOJN-pyLk|7wIL#+SzkSvPXF;^q`{p#q>Y5Q+z>cxa0A6jNc{T;VTBvU@+K`cODdp^73@%sQJ^u9?CT=I%VV2VT;OyLp~9Tx2@?fYNxyebZR064S4quh}l-U(saJ_EetzUO6$@jgB{69MVrN9PEo02CH5;V#>K}V(QedTs$16R=rPC_&8{kEOkK;)DnQ^oE@Du=01bn+z=ObXPxnVW&Q<#f(L6M&P8>1j#9}+-saXp~!axYWsg`-pZ$UzkZQr4G35KVp7Dz^QeXk&iOH58)lzGmoFdj<$FS34OUuB3VOs<gJ=E<{keMThHl~C`J!z8WICS6fq8>*HmTa`z;V7h|p(5dhEO%mefpk^}UQT*$ciEN&}34>_SRE$S9<b4Q%E`7=y_Mjk?GZmH|sGN2&5V)`njeS5w5;{mA4z7X!xb2x)FpvYw5Td%(p^i@;fTx=@YY=i6iWVQW@ycCCe&HCm4R;hzXNy|ROwVT&Yx|^@U1S8^FrJ@cLhj0Ocv#I4XSlT0fzZFW#q2Y%i>RTFSbTFDKdFFN!bb9yR4#(n4R(v{*en7JNMOk{6!=#ds}Kq#0b*q8Sg9IC1^4X8uNsFW-q)x``{jOvljSM>L19CLGoaKI2OB=1&H}~yFrAB&`%2f4PX49^py`TKXgCoU;>*5OjV>9!Y)p(Qn**f1>rz#gkcoxGd)j(<)RANxemC_B*Rtlm%E@$%*PD;$7ro#?x)6bEU7#fnEp7~`>tDOiY^)8OgC;SXdrx|cPO;M4Qp+lOHM4}uKs~xVLEoA>tvc6N($MC76w1;98E7i8{v_<zHe`Dzk7x;_xW+?B0XVc5v*K6rr9<*v)0F%kC`u%gwb{QcG}qQxD3I$lOWs{7RqGnQ(%)yGa^X*b6~XcYHjzM-l%UWO){e{Z*Y$vHNf5Fe=|T5;rIIhp_}sus<OKt>N|U;ij<@^=fOAvsyCaI~e&kPkSaYlyUqH>|P%FmpiWTga#x*S;LhV)5p{N%{5^a23lStOdTIQj}e9&@Rm#3s!Fh)5-9^F)UxjHKOT`)N7@cWvR4qXQ>7zH^j{z35kG?ronoJxLW*=kgwKrgio&joO&3!cdio--ANK++b?v;j{Xp4x@*?rl($iX>i(>F`Hb-Eq-O&ZtqdVs?{T$XURxK+%==gOLhaQUh<BH>v^6ppc8Ah^tuT@BTA%$Z4g-daeZL3W#BfFd1IpR`)d#6f2vlLz;(k<nUB<I9M8HXqF4=+E>Y1P5b&X7{o|i>_Ol(`lSNI3ZHe`!lZFx7YIRAwC@85hJrbK*sa||t!P*tM6fwl@)+{y_@fd8iayP75`zMmyQ_|8f~y=9v)K`er+CoMm7o~<OE*FZ3iMB=*1+t_344F!7_1x-W)Z>P^<=V}R0N%07u7)k9#&S8ixP9EXajz>XK3*A3~b?t1qHC!z|Qe7V#MYro7WT@ED{Mlem}91`Ua=K`z~@ipb+WLQ15Uh`Z5IyAAWd;%zi@V>TOw}u+iIV{ts(r27Q0nD(P;uHla_{JQwmO8tj&bAYcsU-@%hd@Xk)d=PB|dZh+DUti}H+a}ormmXcaNh1(aN0Yfor;rIrRgrwQY&Y&`Kd?*!4BWwkzyFM7M?`PyEE9|5UtW^bBU@tiyqs9lLeBA?XV#tFh94hLJ>rXla*qRIbxHc_AqbSD?#zHdGWJ@Sj^hrmvLZmN^KE*CCp>Pkqw{T9SQV3G#+WVDa#`S)IBdF#jAzqlg&Kgmf>HS!Ftz+QXpgcfW9whCO+Jvr3@Z3`iVOIUF^+fQpMk$^i7L%N4D57%W=a}Xw$xSh5X%p-4vjveW6o^L%<{3KS8I}ALi?OCF9yjXPsqeq3ZuA4<l+j0?>CMyc5tG`snOEEl-%gf}A}~Xx2V+YNIn8n~1+>tMVBe>DZQ|s{iG}(afo-7BZp2P@=;w{ZdhFmk5gJK~nlB!u>iXUo)uBTabn17;6OLcd7f=+<K#jXx#HlG=a%4(!!U#n|Ia1_PN3Zmyn+2NR1mFMsM|OJ1-sW@4yaQS+g@OfBU7Xj*Xn_?;j$WV$m|{}18Mjn|*ra@wXSVQ|9?zHhdVT*@og0n-lOjp<=fZlOO3wLEwzH|-<`Q~;d3&6}AF4`Nl9aGMQ-AJylY1@h(ElLV%{<mp8<gNWuBoj>oiaz{atcP~)Vk%9`re{@8xEb&9f3Adk#8)SmgoHoP)>waABX~s7OKrzKwOjyY4(4sZReFQ98_9l)I#$^UR2|hi4Jz-n0cpOnZ<XWeR@wAcshJXvGUZX@j^A=YWdN{0J~s*RSPy_uXw?&$}dQ|0Sqd3vK`)V(R_&_Z0P}s(bu``-5E(l5iK=r>r=m>O*Isu<G6?kT%t}yw>M}!&>u$;(AOdc>LmqmhrAdBf4fSXz~A#vqXL=dx`a)HTnhwknWNukN#i2>^#gI86qBv-S*RTbheKbY1YONBYZaRgumatBQn{Zr?K46<{a5wh08v;~pronbv3UR^w!<t)Rp`b%>#PA-XUuaZLN~+4a4_NKcTwYQq~t&_v+<Yqv@M;`7gf@nwkv8CV@%T5*SUlOBjjK;mFXIm92&<FU|QfxUj&eI?n7OcN*@T{B&~C#j1~FMtN1IXa(J=cHHB-#c;ND1XD^p*YAPxqqWjH|IdvROhlribD}0fr<m><=cjS)`dtU!(x|?pLk|fz(?IL=Cj3VCyl?BZyXS=(5oW5Hme3-V#V=7)Es=Gc~Y*IB|3fMwY6Nsdo4VXih4V2sG4W$iuG!{9Fidq@g6bIwJD&rbm#u3#E#`DNta3x7Knw!@lZw=TZWHvU)DZ!Y90hsQ4+kHA*Rg43tRfiF{O)w9(<97N0F9P50Pq)^gJ`v5<52<ud<ImxwgqIR6bJN*@+}*_IEXg$|^^4x7d+}#d20TyKEuty#=Cc0hCd7JnggAHU_5Aw!7~rZm+uomx2s>LQxd?z7{nhe>C+4o&t*?6D=5z|3@g<1fcf?|P^?}{<EHpvoF<0Do)a4?dZ;8RP<&5we;hFP5b-bP)(3#{c%s`zz$kk^VQSiKClqXumW_>B7QlB6F#$Jlha{F3#-*dn<fN%Dd=r@YM$F`d9Oq((^)$@ug4vJ+QO{A2gM)(KBYr@{{0l(4N8Z^2mn$*@ogR=y_|H<bvEUp^SZ5!VMfj03%uM)s>dwl$d&tf8<68)Z`^%P$oQZ~aSo*<{2yY4D{)J^oE4=+0b7ogMNCN^Em$icyR+hQSg@&FDpJGN|h@$Dl2XKHmrjHQ&q&=#_jKQ?w%J4*X`M~9gcPFL7uN@WF*{$B+9u1<IPL!QO?&y2#2p<Dq}x;!^Q2tS1Er_gV%08;(!&ZWk3MFfE#teEAFdpn?ma{ZZ$97bT@=k1^FuChe@Kf^*#<e?UxdnV5Vh5)C*YxTssODs>fKzZw((xj5Q48>W3pmjgSgoBspQ*)KQ6v6L{<XGcg!CIxmj`_BvCwJI9i0eXI$)kAi&xqtYkq0nM$$Hk6lbb!mCpKUIve!B`Q>~&oYrmopLbV{6aK}uRNApo?h8BqNp5v6?WTiyd%lNP9rZw>W4`eRjYlK(?RJ2AUa=0C&R|6v|)x#lK>~<JKmCo?^H0nC$VJ~btn*~%#PrhOzWJI(iaPw}A+m<~02o+$HwDO)CxzTbg)V1O-_G2tNsF?xiJb0yhKiddeabDJAW_8@<7m7EWa5i%c*;!S|`7{WNJS_!YMf#6c|9M|~l~i%GWC&45@>!6;E0p$fMpO5PN>HyV<@Yr#BZxP!|Fum%9L$a^yR!2GPl7w5Zb{kT_Jw{2BlF-Ntr;!&5UK}-6CIi6x15cFCEdeXP$`^{)!7}1$tYey-ZGS3I^<?VwKBZttDx3vf)m4N*_4MMqm1KqW3DR|K<k;LT~h__BE{5YkyTdEZMaFlt;f##gB)|v8GEkpvCbe?d>H-rZo_IngaI8P=Mai#q4Y0*@c4qx2P8{)v|BJY7dg*a0A@R&JFo*oxCA6<qoH|(!B8T4Jr1Ls=+Z6X{O0S10CJ2Nw-S8os>rB$gY(zCfOZ083rm85yVqfD67iY=R2VHiL!p?}QkrVov=h=KCGRMqZwJHmBhlt5o-3f!6p*otDOpm__WsgQyks&M5~S8G`0<YP#or<u-MKRk!HhkNu7HA7jwjbw9n~0&m|W9XK7>w<2`{<S8v6Sr22Vygm{iP991-_&q$>qc+30ZhX2>p&Vnx{szG}eO6xdS5%2u_gKzJHFl>VDkHz;JVw<ey-Pyflce;=T^9juHzWaC!K=idGpA%iQTEjr#?xTnU+y)iUq%>cgs<|s)NJ8~N{PluP_TNz|>1pHFOqkpyi%zZHT*rL%l&1C(gXJ~v;1$rx#{B>FpTHx_&PG%XICwY88?)}}t)b!*Ti1{3R8AK}o5t2LnHz$hm!`c<E`qqRw+$@?8X~oAyn^^UlPIpQ=FEN^6ACf`sPHB%17$Qg##uj$`4R?UI1-Yw67oTG4+e`$o5>;#+Hc}0;KP|+W(&D7doT4(_&A`dR(rIiUNDpdjkPlHWa013H1hQv!CAbgVC-zWD$T)wE^TkqNY@5_W*@^K>NQ1aO49C0C8Tt)xS}Qz#E8ReHw=xy4pG3$)U*IA|9{mglt+dH+x?}<k18`gkX<`@2qLwP~zv7QF)`NMrD3A`#Z3QLxfCEtw-8$s0L?035S~YoCWMpK_7}1^#xykF<A5W)KvtV$t3n+!Bpwavl?*lKkp~eRfauPH(yu-n<cp*7<?>nj0HD5DIXi3wDiI2iU-h>aR7~~h-#PVeIC|0dA8VmcCEQqI7nsO()2>&BGEayCTMvZ$uv#oLGRcI6#jEmq|dr+JOTa;ZFqX$lzn^%=4W(mY=7#`?Y7e=y@vHF2$rKH9d(JRS2lw{RP+q^mrnuW)2$wQ}i`kvXU_+e_)yHjO8&dOYZdpGVr$U>Yw;}WR9&FVNu67j*%gZPnlUET^5S1&BWt`jdDjIIO*=-RZpV=!cgvUAjk?%oEH3(Gs`Bbz(PenW!GPv0XMT;Lml3_YBeB|VZtlwykn=|^!PY_><yPF3e68-mP!{GvgOkHd)+Oi2hltfTr!YJ(kmu9axQ<3++3_uIIAz)Yk#VFdzdI6vSSz`WGr(926m8hAc%77L3o6Ie&KXYMb{Av|kfnt&hxP#n2CBlfQ-5Epz>-q;{g`^9HF8`RN}(0!OWiD6*D&Ipa#5|u69azix8!S2=L6Y?G*#aSveEsj>iS*ts~$@52E!A_&MpL=!T8md#^Nn9<|*m!4|OosJ4-moJ5>212k)EyZx;VvvjFeCb`fa0cX#vB_EW6A~feU}Yln8n%cg+ym_5?I{_h{5VkY-sLq400N7heV2H=QajPqI-Qhy(Ym40FUOuPN+L>m%YDh>$EMP^DJXVWizN(yG13GeOYb@7i1N+1QfgAq`-`lq>6;aTB!!ok7)QhL{umN6nqUNE6yI*lZg$TR*qt?I5&cpNAmUPLnkSj8}d5_RtBnp?WVYWr#S?FA;dQ5?Y{m}MVboySJF`_>1(w)L3~4;3Zns*1~!_Y^|-BCtO%n}&ijOGesrBv=S&EL6w^NvHXfd%0veTxwGEsmFvyP)+TEzg%wk$YJVTvSmYptg*gVtL2GNx**o4<mK{0r<QD#Xa!q~-#tg^<>zL0c$xorD3=IrS%K2FJqE*@9qnOO$-$mjEWD`n-6#}=*;kJiVxB?BoSa6Sugb_z`^buMqrh@0t`9U=j=89^G+6luW#TNMUFGUpTzZD&bA(NO`rM-00F*zNQ>lPFSh^yb5>sKai}E?PWZ0cR*`!9{VaVZ+)#1JPz~PLwOHv<Y|rLB-+l+PXy~jFy4NYn`s{T`;bXyPQ93&Ke>XF?#JgXn8r_tTVSw(GiXGv@J-ta$8Dc&k0xHzgACsa>>&+|4(W^bg5>9Kc1ef{Vqh~3!5(Te;8T>^T`XA^!M_?g3Q|*HzE332?O8}CiC%;oDFpg5Nb??Hp%RX&TS+>FougdYOhEN47W#Cbbi@1q6N-i_xoFfnCJZ%78Y!Qh+b$3wxYHf&tZy7L;Zwx$CPn3>scEcL|-JpuM^DFp5xYrQmmvPaR^~1c!2UXB^7Zpq40p<N>y()=)S18*0vWdpA42;Hq@^jfv8H)am7lGP!1j}KGI3i7AA*bgT}u#(G^oct^5S1LG>F$S%tGGuCnb{uIVHQ!;MM{23{AL68w}q9BDj-NK{J&0fYS1ww9k`86#N6gXXg8@bF&H-$bR1247lq`ZZiBVn95CB(OF+h(A*O{sWW@C2l@bzqN`~FrW~}Dk^XEQm0e305{{?hUjevI9!h}tK%D6OZ3M!xGrk}%~o>NFRm=ow|87YV2O#J4w4kaitrl9=u)ls&}8(t&AtAoIGwr92T>R^9yUva<@a{!K|e{b-{c*B*%$NdxWgg^J)cyNes8i7Ft#nDrI|^^B?Or`z8vulktt0$;xIrw%0~zfwnwbe&vje0ZkGAVA%;_LjTH+qP6;dZ*AMUlDU5%Ub$WmGn!WK|Bv5?-x$n?XgE;9(Go=B_S7~bz27Ve7Vz}akdHY_|+EtMs`iK8f(mdiA`|h=Aax}Oh*?t~-IzaZ!%?Hq7JTbMzgK|`wbx~xNGns|P#M^F+UV=*Bof*L?FWkGa@4oX~!cv9S8scF9uwQ82H$mjQ&m_$29%y>0XS2}-d15CFk5mL+Wipsg1ra+~U12rz@|c`f?%^C^^p@+wNBzpX%qN?Ta2&xFwBnrEj2rU$^cstWb1OAF8NdUwmRyLkUsJamD_QAj9TMYto<T;)bP7X1u#ho>qztnMG=?01h8CQResw|ogM*o=$Wm;$-D<i0Ll8xZvAkCef^S3Gfe#irXJDZ+M$(`z7DeDwO53LS87zli6Urf3W2E|W=$>S$r7Vuo=NomE3xxFWcR03$AV$+SyeB>`1O2gI`3~ROb140iyB1BkbDThQD3;cr3dtp`YrL<t_{@XuCPMR|spV_~c8in*V?!S4Sb&;@e(LWq`;s+$(D}LocaY2TK;~-SZ@;VZm9aXBZA#w#Yfe{0_}DrBy73L&Y^EXTPmuvX+jzKnYpJ<k{AhdRd$-VD+Y{g)8xBy>F=s;(x*n7<q-5mAMjzv4s(&=+A_qM007wMJ<Z(CkHn4IMQ@~oZ;j*zB@haEh@NMF1(b_3(KwZ89IB~xGL5DN6A_VaaZG9i-)&320i=D8m?-S&Cy)3IWhzGrS`5PdUVxP1cJmlZM`<;lLzJ}3;_HV(i8SmaD5;Y?jkbx0mll~nr4fbI;r{VUfN$r&5Iu?+c;vfoGx6lUTJq_qPvn~czFY%+DSgSr%8~9P>A+1kIayPNEJf;4@aa%o!!$;kpJ?Cqoxt<ezamqF5G%29#t>~88;(FI%6bewO-l?|!CKYH8l|&|O@-!C&J4d64%!OKLlcQ8om&gb^U}9-Y*h_ETmGSV?JhM%i6qI}d_?3w0b&=&-gXesp+T65xa8D7D%x<k@NL-9@HKJsM5MRU#RQ@eooJ^kMzf;g`;LJm~<66b2RtLj1p~%5|r8U8OhLFj=LN7nyO~!>D@9ic(e%qwN9yAN+3Dx?ONqNV}LWTqPx$Ea|XU(}mhJo>C&`WHE!E}07<Wy>~;MPJ3;2le_4@}mQ_&(1e-_}uNpB`@)^jJBTwPrXCm((@@{0_fc$_suKGko?UpXZzbbXPR%Fb;zg{sBh{>h#;y+Vd$2ARs!@JXF_kM{i!{FC{(l26=`mr84hIjWPDJZ++|(F!96G<{5c_HgKRd{(cP&$C%0@zff=@RV%$ncEDbAH3iB%>x;)kkTgmel0<T$HNU9ZTFb^cbc0<G9o9Ap!^QflM5=Inh|s)(Fi_W;Y0L&<y5?uLAh_gX3OEq+%_-E&6)&UlvWOjZprCC=i?e9o2t}B-zy5M<P^#Y*nBkS7cL&4sW-x`O9;i<V;<|AwKk4#@p+Y)K!i9V6dhNx0>IG~_^E1>Sp!~X%a{!O)TQPf)C#-<D=1zOI;n;Jp0(B47fJo1q*?*_uLRS8Ou5pOX(&}2(?B919wZC6#GVKA@rD!wO_+^y*asOPvxQx-*W;#Fx{+$H|Pri8wdVL{BP;~WNCd>=7Td+SGFj8{#{*aB>k`gg!_tPGci|MH~{G=p2ZJ&IPRw{67Q6*sw>>)cMh)*DSDq-ljm*MAXt-P7(cIM;BY@Mo=i`Eqm$2ryT1y9@tW@gI*hL!CX`cw3qxu_KfWrx%#D}2*dG}Y-B?#Ir7rScTkDLYeN>0xK|7u;lkXg$z}X+x8S)!7@FRNC(_G(Rijb0)KH{KJZXbU!kd*){J9Q(;J;0XMPD@3%opa?K`N{Q|U#32}kV&(bT0&(l#3+<+D1<Rs02fzK3H5qmJ)6xKW|^or(<qJ)p*EHwHe%b4dm@H6I*z4@t;CcL)<Qn28!21uP1fV6@n8I&&gb{t{A^wi<L7)KUt*FJ^rLHk`a=|ZrPqEjHam_U;%xu7kckJNdhQbpbqBkOD9mkoe?nA5y5m+mAK7Dgy@NpBrp?opY?(~242@Y^#B`Sa;xNk7xupn0c1BHQBPvkGzo6On7w;t*YnL6Y`MJ_zJuV84?kj=nN58)!_R`?dqxSBZvKVZpQY&nQ3!wsiriQyLPWo(+R%C3qpqMIH4{T42omT#9@e#N-e$gfM^y<*Y%_h++&x)3=y&Pq;11cZpE6fJSJ4|4w8I=(0MA6kYQ2OP2kr&=3%o3;+bPwXw`Qr=_~cI*08f$18{~7g-2H+b(_Jt*k7<EfcGW4oBnmGaYCqB&9y0p%A+r#>eZGi8kSA!5p`?7d6g{Lc)jhE%va^nZH}vP{}~m1#9vFMsQeqr=|o`#6d`rZcA3ZYk2~}{5Q9mA@7#RA9jUbIuK1e=3SY2nc9{e1I*Tg=#B!M?jewYVQ3Dfmb86#Z+Nl}%;-KKU!?p0TPC%z*k>Zd8WDaq-s(;k&7_7lO<;IFyKi??hO(AgJC6*L$S{WZkYr*ZY*12o2|X<bST1Uxe9pQS*TTX==g(seVLy;-aPpm{aMFCA{NT@0Z>fI6R?Fak&AH6Q`Y(xPdCcy^rB>cXWN=c$@sUJ$`quCdLuVMvNUE3&9E4-skKn_ExwpEJwcePMT^pmw5Pxkp<c0!o33Oq4^VOS41GE=;*@wl*LLX1}JCM$aQi*QPl2ES?Af;z!ciE1<u4i{AoN|kb<CB-Cp3s)qfNj}n147klFnr$wgKibCFsrel(KR{Z^5Pc6qlg=HIvqwLsbd%YoY%XSDm_AdM%~E|Feo_%8=NKb)Gq9B0_aqyNK#Q#;@MTJ2DZ?G^lYZRUz?BW;9B9d&OU@JpH`~kLj73)xdupq+|_oL8<ahz?-tf#hk7;F7U!7~bg$?DgK{|izV3EMm1L-4$GH@%`xD@NuE3b%YNB!$qFrc=YiqG|!{QnF-*IuT1hSt~n#DLLj7&_;$Q1VW_p>`3Bw*<tLU|4RWvXCt%C9X>sxFQK@Q`4+F&Q=p9}0xfZ3W*8;#xg0C}+x*PRB+W2iorBI&-TIH;na~b#Qv_#N3I4p}ZMA;A-)XzSi^C(lA9WRR{(O26|iP#B|UJJOSmvO)5svdPBfoNU2k$T>86p?e6{tqGeZ8Oq|sNJ#iTtZCtiEjV2LjGb|;kcYt`<4}1Y~svf5pnu`3fl1QDfO9Ppn)@EA{!#l1>vzRY5X9HnM9+<{0w#l2o7ARHB9$67gx`NAbi$#cYQV$t^&$qZWT^e)>wrAn)AMCP}w`R}aTr%+Y#GeEqdcSLys^w0z*d&FIj+bKVpNp^C7tqG^fb(J<bTW4d#=SGM<iKT|HZ*m2Mk+x{fLklTp+&ugAmw{0aI8L|f)%Gb2h!5-oha{Q?QJIQ_WUe@one!h^Itm9=cn&B)J~S{ZwJ!{G}Dm{t_2&=%D1Jvr(j?Kx4?^Cv*+;^<9w6QSUEm(i;6c+tn6bTByewn@8_W7JuZpiA4~iba%H<o5k=j>bS?h;f%<oQF4&W}LCL2LApO{9etFMFXqy`Oe-odDt7S9(P`f4Q+T|)hNZ(aM8@k3%z^sS}vz|*_q$tn@g*&2VOMkzZ&<iNCKiEb?PV`W}DPFa1`G9^M!pYBeSF-8mdt(8s*J9ZfERMaf>Dq(`XD$nEVlwaTxd1@zGxq!ei3$wfyiS5hiI%)z%$}1cZGVC|;!<O=DSg&58!KC)?yHvMC7VMn%#Rfp@$;UM=AK4qcF^+SvKJ?D1>ZT}xQ47QMAh>O3IZyqCd>G_7m2im*~9oz^KTp4tOHE^LvA}q;E?a&g6z+?KVSg1P|o)7WJ4`RaKQbaD{KbzVapPe#Acwm{YX*iRZ)#wdQ1J)6R?l?!jgt5Bue6}b1JEzprjk%SXi+R=i5*U{JP@MsNhVv7iU;#;L#k8GenfV7~l+{Y9{ibzEOK|2d9z|trV$7*{8`A*ZOgT*)15oF=#<`iN-P%{mU&7V=5=08sqO}e*Xnvwy~F>m{ry4<!YH~#YqQkp#fTXP;C`)J@5CpoK!EAp;Sl~e-L^uVlsp>wF?E36`5_j!R6x7Z~IQyeS*MSD6qKLme+=qasZx^z>0_ro_wiXR+W&>4g>&uM0ZnrK1nAlsa?_=VUW<SfBdPs(ygTasU~urwwt?{3Ahm<o-y-cH|_tooE9G2%ygLh)|A7BO%Q-^td^3xkkCB6RzXBBZC^59Rz_`mR-Z~Y8IOOeqkF$}oV=agj~GhDxCiB=)9(P9f5NEMKA`8mgxY>UEzxwh%$%W|yq;bYPmZ7MU9+j_0$**-;lFgA;P8hB_2~l>IehN1V^Od~i;5?HY`TPjq;1m;7+Y~VZNUeH6;avVc6!xDumxBb0jC7cc*7a2`YeitL~*Z*d>;+<`%<2yyhg??EuYF=Ip=~Nkjkd)-t-qLT_(&lB4xsf(>)M0U*~%73qcnLxS1yj{dxgnDX>Hk`HdBO#l)~EC2nVPi`wL6)@-xbR|)QK-|TRRYCjCggxlZx3o@FDbJq1j9GO_B0{YCz6>xYdc?Y8|HRCTZCqvpjYpNo`opY1j7fcdR2k~DTnV16C{tQE(R7S4_^~hLLPb8orC|Vn!dx_*o`v@EcO>_W2*Q;N7|5+aJbq^*`UZ#+Wsu@!n!JOqx7t@>{=I3TTlJ(UHJ5TWeL6*8YW~hXwVL*?ndT+MYxD|o989awIZ8WAV_;7y2*Q`P=Df!5auh3K)({isQqef=-L66v?D5r^hx`U<$k1FriVn36LkV2P=vxqYnhV0S`Asb2zA6kyTAIX2#$Sh9$2YWcFFZTyP*hSG#^5x%G7?N0yHgdRtu@T~OJlB#eU&|E_XVZCZ{a#eL{56QWwD0;!Rk<c#L@gW57CjMa;)D5!0jZ^L7t`6zM2lI-P(&s<-k+sZy+D{!SVIq*M+q2DQdQIY8Wc7vp7~}DUIh3rpY_|&>Y_U!|Gveh6{X!IB82`9?c<KO)$CUKFqntjy@(d{w<<$22bbeUp^b`$0t!{9^_xEQ+6Qbh@=b?AHSIhboTo~C&Lca=4F^c&djDG$KX>iMy&lC>X1|ieN9&CCn)zqmk9b{Mo^<#=IVgZC?q!noXAEAZ<Y2avBwvYSI%gFKG-r*dom)~T?!vhMl{M97baL2(=*OEJ#F}kidxmINq@O&B+k?D0nCUHj&Q3iyjQ=!gfoX%J$lo-Vk%N=4$SsI#%}0=ReO-ruA+joY3t-&^_j!7s&Vy&=g;?=fPot7l7&A1=XCV)8h@-78q1tH>&zU0I7n>fOib&hY0h~h_H8ePhu7|b<iXE^-<gwPR60OlNu&bKChHhJ0AkB;RJ(})_iX6z)=82-;FqW~=sz_FiiK3gJ@otO+#?+Ng^iJPwkjqR4u^{``NI0}&;H*lSw=pvIF+ISn|EyTT5eA}J?s(+!^${mv)>P>FL3eq8D+U-GhGtd-_)pRp)COD}plF+r$c3AbM|r3BthQ-?ey;jJCvy+wWF)lbc1^x{q&DW)x<gM0>s`AU2u2RVHJ$*R=_D<PymVgQs=|86fRxj$zzn@>q=zBYiGFi^ER9M%@H}FVQ0yThquBVK%urVFUMb4@hr*1;%D|Q*xa>_7XR2vTo<>kg7+yIkl=p>Uq7KKMhCCc(A1tj~P%I*fd9-=KQd6Fc&Ug=60uVP1h+A{&2JB#6{1EGFiDQRVR5o(x&h^>ATkSccbUmrznGuKJS+=725C<E|==PT`)tK)^Kqg!s@s+tA1aw!n6!a}Feg8X#8QYo4Jiu;jCC(4a(C%N^J7+Mo8G!o@?=TFH2g)5%9pE0Uz{kV6t@qS_e;k)H(^J%;F*onH`KypV_V5USQY)sG{vsp54Y(D={H-+!^a?z1UU@D+91DaGc5Cyqf5Ktc#yN>pLd%~MPT$_CS_b^SL!az-9zh5Jhz~~34B!|sg)J3wM`tOgx&$0N7%LZr?To)d!})!TBaZrgOLjdvBkw9QBhw)c5{tc09`?4t?*Sr#<6P5*j4gy|u0iJtuc;2fQvf4|v-cGrctWPcdZ_ojm>~0p0E4i~*Nc^9|Bf#|5uB1Qn;qo}1oaWS!5c15!7)FfQA858Lv<AwVK(dk<*UV+t5={dDSK23t@O^Z{20Vwt^;F4=$S2j=Qn7K=r7KM|JsVbfaV*2jl%>@f?Ig)3=h4t?;z=`v`{R4+tuwLen&y$nxy#srL?wI19j6g+L!a<kJjN`IUMu?JaQ><s76RpP&u+w+0b;@qpa~Sa0=^GEqjXP1pz|R&<I=!saTU9msrd*DXD%x0Vdq3{*xtYjH9IPHLnqZ$Rj2Yz(5J1E?RR&85O_^rozlUDJWY-!GAFTQLsLvkYKS2P6k!5i#Hkv()~npn6(B2nKv-HB+F<nv=$=K)lN{q+R1_T9pRR%g~vo?3<<=1M7oF%2LdLVW-4)6wyx27JI2#j*S$1hIYBxL!TIT>*d=rYscn6P3TIH=^;OXTxymeBW{4z@S&W*XPE;&Z3&qE!#=N5XEo&{svsf26Bi?hLHUIrS0yM&K83$3I1)FbeF%51zFV#nV*AeuO8u-Dm(;~g3JR=w|TUDd@NhdxD3Zu^e5*iJ0358n7R0j=00>Z=)4(Nb|p?mHK`_?Odv%Ait7@D2MBjr2QBPWXHx~kdqEQV_aYX!J#MvSfU3>;SYz4ho{kXu%s<iq1%v-yeV%mA(<MRf9EF98-K8Kr4(^gYT7rkZzvy8yikfagZN$5rs5b#IQ(J#2YEZ%+KHr<cjE9X?)PLS*jIXO0~(mgIkK0dOj^ulN=+mpo*Fi5!R<-C%Bt$u3=Gk0h+`7hm}AqseukIt-v4Czi1BJdLX!oS?7?nS&-Bh%zD9v6*-U&xJOPy7F@^?J6idUZuHZ*K)nTg?fEMf990d$>Rc8wX9}zPy+pCzNj4&F1F`aBMIhYuK{3&vN-GpE`q9O4Q`Tik<aF8iH|++C9t6<qAjFh5;}Gs3}^uxg)Wd{gxwnY0n5VbjxaD-t2oJWMfR@%9*C8=_WQux1Zsc30dx^mBb=>UBR?JIm0kFTZ9n$xVp$6=%#9>#=~cpTe%v0m9EF3u4=9-x>7i}2KQHoKYhUp>kj*PDNfcCd-Y;tLQF0$1r@<yB7cYv&=OvP;jHYef$*jaoFn@Dm#>dL-wjB+6hwl&27*nfP&C}%FPFG?QBckfcVov()d5_E=MBD^u-DFjK=46A)e1Ho7FGNhCoQP8oXo&QFD4Foz%333py+aj0^8k1zmPG*opC?=DLwjYH*-%P$`j;@(U8`9PlulzZjoAOgd*be{C)&EGYcnI97=_TQr2W~}^i%>NsmW!#OXVE*P4|fsWaOhJO9qQuWI-1ZEU&U(&bZh?-G@VG+_k;KAYZAF%I<}+r8EjRfs6@NMS^QqF4N(;VDS)dR!zs#qByY*ZE=FBVV#Giw7a4A6)uAWuRc**bdUh&FKN*tm8<}iqm!tI;vZ8+CLt~Bffq6mcWiz5nk^f(Mf%&9Brr5E<G{n(PUIJ$IZ2Fq<L7LK!@DZ951V1R1~IiVb_~uu8XmyXNTQrs#FlXcwtPmPT`GDNT)sRCe4l-+e8ETDeq<~erTMHr9blm>_wK9la7j!&3%`yv`c*!kiMv>5qzj*S34BUfDIPEtpnwonETnH^e!0(Z?U!lq)QM`yRjfz$O-UJ9$qyo<7)DIZ;HZW?93R7hM!e%c0({-%+P}acgT%oe%`+J@$wRrl%`>V{nX0+|n`D6cCY9MPo)uF~_<XC4wpe7F{-P3qFA4%Yjhh}=zl~wj1gGWN4Eizy^vK_!H3Q;T`0gAp%M3GpYrHWFVwV?U4k0ys5zG_Z;%|jqiu!YKfMTx(8O6CduDk8?2=^&?Ub^HEXG&Mw$>+EeTD({;4V-dO=;8(Vx_(rFmJ<t>nPbgus-j(`bo6>yf&$#S6sA(64)VfKKTm#vgVxaAovUozjC@&G)X#StkmAIDz7YeOXbX1N-^@~V0P&ez-B!wF*O48_xsXe6ewbX)C}M_O_ySli&Avv&M{H=&XE4bPbO2I11Sy5O5BZPT|8_%}t<j;Fc^maIg^+0xPf!DwKQe}lF}1*d?CKbYnoQ|DC88;Xs`#^T{;#n&M&<||>zf3OIHqT&Eo+Fbb7sz2fd0!9DFcUmZ$Q)gEqLzKi3zP@Wf68xLDVL_>aKdlggsuEZLl*->F+aVT2)L$(@%SCjp0`FH~Ui-jkng3$&leWXz&*``ZQJA`g_$Accsq>bG7;?R9#k~mmi-2zsdV=_r>PjKM$)Q<iKW)elYsFa_74-0}|w?)x&Cnn87R8v&7rSbz$j35p3%gCm`gdRE+VU|42_cI}rTi5PUm1{c8MoO_U!$KLQbui#JX-xLPR5)*Usq_G<)b6A{Avz%F7exe8tvZBK<)LmTK08HYZ=hH0p$21{N2Y*e++4q|rUd#Yp!P`44-=LK0jh~n;$vDWmOj(y$q`-EqcwXHtPEs*MsY02o(IE<^1R8{l?Ve6Xz`6-ZgSD5QthecVl#+fDiE@9C$<Lj@{d=3K-9(mMXhm$jgNGjHv+Q5X*R^u`zZsO2TbII=2hMWWiSKz4vs<vMMZQ{d3F5?%NLeD*Z4dIAyvt*;HttzYb)*)^E1E!abz5pT#>)HSs@^cdkCDs&+Ee&lcBCnX`(On7u(iZKXg!)Yp_$nWBd5nRfB%2P&v_taPG82!5h@WBSM((tZRDFgdr&siFm2+wB5xMBcB_Q*c4UnHdox-FoGpjj!WcvkZz8R<P0#0OsSpY`uG8-j%#oPe0#r|vgI;e$0c`bST@nnq`JAGKL$qfh35h!)Gc4J)yM1j3CsK|Y0(p{lG9{SJMh|2l6?Crlxw?K$BQ2-)z{A)_Z{!7!_h1nau#e2*E)3`cFpw8=vE_mp4h0_Dv(~7M(Tq+??fIB&#vf8YvV_Np){33j**cn4W<`L*7pD5RDL~GUZ0{jMENv;XN^ZJog{=P@%_lzeDA$NIo&GBConcJN?mOhbz;1*Dkjx)0M^%p2qkLdEoUW-zs&yq5C?Xwigk68>Iut>;kgfDDdMUhBe!TN~WF+j94eRRPJ#Nclbl`Yf?6o)Tg+?T2e>NxZa1V6WeF%G<&czmVTV#;**yswoi7*E*kQ$3d|jrkLthB_H8z^Fy%kO2iwkECq{kR+*pipL6U&p)++b=4sb%DhiUYGlb+@03ty2LL<?O!!!15$aafCJFV@=~)APX)+dRl*BU#Uu&U|3mQ4y-wZLP9GkP2FHPXoB%~%AzRi!JSfHNDK8v<EB`(ytP6UeXTGD1!)mlRTW^9WcYfsgVOmnuMhJC!((rJBT&uH80sx676sRgAv!xE}ae1ERMN}lNRZZWo5X|8tt<|WPwDrMIHR%4U*2^e%B!Bl5Q>GVjzi_O2orfYgfKLMR~CI@NzlinY=?H9nw7JQ8G5WmDv?jV|!*gcDst2de}=VR>1N?Ugw8XaaDBw{Di*HI@Jdf}YW*iwv{9qbHJ)a*k`(r2ByK5kDDnLDodFsH$NMfL8HT0l{m$!4E2<=-mL9K9^M9I!BUn7lv8o!PQpHLgU1BJarHL6@iMbrR&@1YV4taYJBwXkx=RkuBx`(02cP3#owkhXKgeiOZYBN$t=HauZDO*8+tzV#Uj$Px{PhQzK~_!-UYCXiVn~jdv6EUYQuM*h=fGi*xK?#ElWa1$=ctil*{UKmRT$;AN1yeh(8g?WAN9J^hR0%+($?Q7`kMN(pyIH#uUhk;%TDttM<u22&hl?Q*ck>ZGMpfoh5TL)pDg&w`T!+arBY93Yz9=5D9UYo)6j$)HpX=f=Salb6;JHz?VuA(ArfSBdl9arx*{r7e!WOG^1>DGaV8Ih5;sBaqbBZlN&#rt>5*FW;~f%B?9ea)ENxQ*sLhSHnI$+fyNmE)dhARF>sb7&G&p&8`}$(|YG4{op?<%C~rtX&&X?Q`=(zJk5R0xU5i%6gXPBAk>ehtBelareGx%sn^22!*BpW9jRRhBp^JrI#Cn)?FB!bODe!xkRZor^~MTLuc$qF*#M$bsmEiov|}|BV(m5txSsEw`;R7J1;0C==%>`RnI?5gQar$b4ng}>d?pM$k*&nBUtS1CbhLg42Ncg@q&BZQPHX=!>=?So<II7slqhh?f#AU^XHqh95(@)_v)Ng_X-Rv|P6nW6NoUdEs~A*@oxZZ8n+hFRQI#9?fWCz+dNP6B#vy1Bk3AoX@#}sRQa=(>a4Y6Yv0`5dE1`IMOHl$V1~KS_AvH$7!|iDN)%mmxH6iSDZ8R)n%IgU@0L8&C5RFYzNz5djY1xt0vE%wbt!t2T8U631Womfphz<4*gA^Fs?Spn*gDbiwAO=o$V!E}VEST@oeq;Unc)SHU@TT|})6RIXVSMT_A`Qk~1WA;XB-vmkH)3YYu|&p3Yk*gWaG4o*jTt{d<~kvw<K71Z$xw?+Kb9NVo;jR388+Ai-F@vnh!@74;=@~ps^+2UAK|l|Vit~{&CCSPZYRp^EI3}JhN1c~*mQEFd#op+mcP9p>EX2KxgwAjK&nl{Phvbf9r0>+U{ehro-ViW*#Q?`U*b8;Ng_ugJ<Ie4z;GC6^em3X5%g%74lz|Y(NGXiq?2`G*9<rx%3<Od;oS$Tg@ae4Q&9s;1c{z^`%7<0Im_6cffIYV!ZlmK_7i!RJ}@ibBgzU_kO;Y-wd@y9diTxn4fRBBph4r3(q+O?Uh<W!*_l#(wt^EI<%c!7TCwoNNJ9`3kK^#{<{VmSzZ&<mr-+gbb#5}TP28!Kq5iTBLpNFTUh6DYzep4AsAdC~Dhq`zms~Z{oS`FB47GSGNC06(D?qvYLXL~w_GZNk`XZOeQj>$kqh*{p5&#hV<^l#zluxn|2^UZ(<UnWk!zjrdPnIBN2<EH%B@R;}wLF;tQ`_v^BfMlKPmI5nnDPM5T9G<Sh|=8NZQq)PdY!R^Xp;rSuCqhacTSUoe!h6|4W#+@RLoWWYlmr3Qa0U|muK1UJ$VonE4BN7P4JP*rt#S8l;dK-ZJ}bpv0fw(g2ajBHd>=dzOuPy2tjbmRV{DHLT2AeA|VKgUqf%@!*|pl=TX0LnFqs5adCO6Ju+bR@lfrd2VGJQIuTf`@I4M<PlYY?tRVr&VaY*rQVKGCsMe_bK2`N_c|w`Z+wvWKrxnv^kn=*s!|7t-@nem*R?*T*fsFbfa}n3X%M;uS$^!}g?xb(2xfL9=k=wu8F@S42CpcBDiQ^x%ORnnBN}1OLYLMFAOGOa$0hP}&?djz^b7GKoM^MNopPv^8a%odOKlI|y!<7!SS?T=mXRl#T*u40F&$YLsbH4OT^I>$S`~ZRpFq3LpO=#M`)h7>V%5*l})=T^98^(O95A#WBK2D)7`151`KquIKJx&e=((Z_HDL~R_%)WXh=~M~AByrYmdyvKFDysKWdcHeN5CxE*D)S5_DRH6AJzoG_OR95bH{7#qa9+r{nO5on_i@Kmd;PzYvBNX)QQJcdl+lqy{*cjM3{;$Ia}{m6-w5PR;LN1U@eiq}Wp8~eK1<RAr;*pp-%5nIOSbgo4Q4QBD0Qv?PWy5r%u7v=FlsrS?T^3s5?3+myF4wDh(dex=JZ#8bWZ5PI`*+VrQvk2QTm*rd~k~Ze;xc~ra5AzzxBZlt(OdD3W+GZNi{7`HKGcRL1#`sw&=564$W@xXS>9M0UC`VO3bY4c7Sf|B6GP79T?ZQk{dVGHvnAYJNr~*ulp%quMM@%P~BIk4>o_x{$Y<QBP7c*M)M^+qXogot(FcWZTsL2dg^f}pN&TJJ}iF%R$z`di)>UFq;rG}a!m0-yg1!BCZwZ)71`H|*nJQQ_*i{_gQiVYVViZ1k<X}T`$oAEM2o^P-1I0}6KJOPs=>}_Kn#W~;KN|w?8<O!1T762PD1R8FKLuC2dt%_#y9I~H$r5xOi~6_w6iK-HnjW@NM)5_TYY?w)m~qrt37A@pWDBCW82+fDV>!yX!*n=lX8(zmCk-+^CNtUs$ANzwr0r9#-yVZ=+Y*^wHM53ub{LzcE|H*znnWbgJ?Px!`UDrnGA~z>~9kpgT*_>u0Rp+yA@8Udl&@qiyfWX12T3-)7Z-W^qtvVrB;Qt%yXBXLY9De1+97Azf`gGm!5o8hy2J&S1EIQr=sv)c^dCQ{i_F40c**7(|_3cd|ry^?@IqweEKW>D>7gvGsFZ1$b}S;X8$tYv%g$fVa+@bR4GncXV#5SQ6iP85=T!6)FZXFEup7!f9&(u?6nrr2Ma$Tavb41vV&cgoR&F!y)5AF(V&2>kLpqkCKV=x-~2Himgmd>%G`D}omw^B91GpXKoR>w&~NTH1=3(7g?IBDg}WfN#KH^bTxaM!ioh+~rIn)S{;o9RWf6@cA_VwVxxHi`<x&TtGg;i1Z$Mjt6lEx{nA<=0`Ns(y41|%;ZdR1cF>29#Nkz!-UbbnNtntO>l05eZr2I7e@Ni|MHk}SOAw7@yhu$<b>SP7n!%9w%*c8ou-L?JMakD{XV|9?g3BuEb^^AJpg6=$w2gB-(t?{loChZlgA=L5iWzW11I(yr6^#dh#Y(uGU=-pDc(pqAmd+#A*Ky&FjKBwGxk=bqz{s38snSl`ZyKTJp+wj}*R6<%3Z;SayuAD7cb{K|~RF!7NxBBm5if*P6s187Oj22N>P2=&(g#7*8nc5zNHii_FjGi(S{XU~xN#PrIFEq>O#FxzqJ02EJ4&Qb;MYr*C!W5Z6ZN4VJLex}B85m&cX;OJ3FN^SPfnL>qwiRHqoxD{A*c$yV!;!+X6kuVX5O1k4TOMA<5tm?h`b7a&qUKDdF=Xv^CVokPp;wJa%Z*B;Z^FTp`A$m$to-aeZWPNPGSM858&=eSC;1~cXax;kvFJCP!Obq2cO+~iiWyXc5>$VGV~&eeQh-YS=@)EO9b7F|@7UIZ?t`oWyQ<~Q9(Sx!qKal`s_RIyw7n*~+2-rz)!}zyJ)D!3W_^MAJLKI+Ee!tCq}~`}K73|KK=uu;AG<|&&%FyrrM}N`rnsl`3q#8bss>gy!L3L7Ad_%~e+d2Dz-^Ai-t2jh?916${1mv&9Q0YJac=`^7dP$x#!;HQ2~7i=umx|}_?>5i_ne&w|ATL5OoRt<=fFp;HJyHrfKx)rRx0Mgro=`h<pV}&abDEikdKtIplxow64ApmK;p$AKnf3QXd`MDog=^gBsq~acg6Q%3!k>31<v%lmai_0nCR52AQ_}}ul{>d;rC*3Vj+q%Qy_^3DU`lYXS-BE5`pnT(Rm1!tB}NUwWk`svw(<`)sZp{WFA>YO-fmRQz$4~m`B0GrWbnu<Xww9;f0Xz40JPkl9a@CxegAXy>(hI4hzs6K9E4qprMMQw128d&Zif%5UHeg!=%D<gm$b5e(q?ADF@ywiau4`nsJYP6=b!trO>0=7(~jRO(gN&Gcr-LsZx_IdK`tv%|IK*#}h|X*T#^`WaP^_=`lW?EFoOw?<U8}P(n&g=0k*H+m3j*>$CJ<t{{#L$VfDi5~2~M2{)K6HxH624PJLQ@wAO6lRI-Y8_9wq@JY0tan?rB;d(ym(1y8`)QuhW7+A57&3cTIXKc^RHi*n1O<|HUoFp)c5!_laQo}dD_Ph7P#UF=d+VIU~xh%3}H7OW&?uqPdInqN)WWPV)Qwee2xYQGVP*^7-P2^N-7-dFLpkQ0asP0+~JlYuS;}SAkPY`~rCLSqdJaK(6$3qrvWA)l9e(BbgO%<bM+KdUZ-ou<29%;H_B)<fjdd2W!9G-M^iVU#?FMz~#gn*mSbhFU(zagN^N)^t)Xf#i4XV9XtVk?_~1yezp;k6hqX<yzeVaPfyB6=5~!H5X1Rr)`|2=kgRS4}XXwQJ2|(Ty>W!smu^gb2FTBUlOaMaCbqXdhk5t0E)xA55s*lZ`CB>lW~tk&jtJPDGoowSrZatqw9wk`<E5$2jE#(Z5glssfs{@3U$>W?>-7az;5}HN^2I#;@T80AcG*1;Sp_5iSHRh%+?E3V*y)!aqxiv~CGgUj!J*P44=dhjU+Y|3xcxKH+GAsT;ibk&&CrX6rV{MI*m9Az9ej`U7-jLeGnvnApd#jL=JioM{L`p4m&VzynZ}$AZEqbH@Sivv>zwK{CW+T(2ks%hIEPi6(0NtOjL&B1>gZGN2bUWWwbV?KWlcymSBxJTIlu)^l;l@V+25_oTs#O2L6&aDq7f0Jq5s=*L3a?SslN40`nO#kH$DT5jY9cj)|dWko}aD?AL`DJQ~7Yw%R!qNxDzGB`=5h;>o$AGrME$hs`z#-%Q+D}fw~0eHRqN65N-=<TqGmmtd)NHF#aQ6dgEW_!mnMMlq5M)Gd1ADg8YB4Ah-DY&5{5&35YsA=gj=4IU;D!mW{(U&$$ZX=?VgXr{!HR{QmH?ERl+o*+Cw@C}ewga4lJ|F4GbDd`3(t1KVUc30d=-JzK2idJ77o(C8Q5Y$ft^qi7ByR*0<*^RhH6~Zn`;kokt%m}4DG+7t>+H~&eSf_<=9ko9&(WnI{{9O~OH(hp_(#Y@#<~NSt(-)m;x;1r`=wjPO}#8Q+g8Q#p8kX*pcChqB`1vtU(y|N$iK7?ARG_l641zk5gusBWoI(*K)nAo2lV1;p6_p`KoLKp@y*8z+ak+Zvyw19epBS8UWc0AEzb3}5M8>>qtNYRQqXJ?O`I&!0;yD}r0K%xwos2i<Z*oZ6S~7mKq2fcx>Aipn^=qbAoEK<n`?MG;M_VCkuYqgB{p5_$K28c|3b^8@664s3`IUm9eQ$>4S8<cmPfU{!plu`W`QSl;ypIB<Mc!krJ|(r0aAr-CyLuW(Lo4g4erXc1;^lD<XAoU<=hg@k7IhIGO&bFsi*n^Z255_l~sVedmsh6gnhp`Wg9T(l>0z}Sa<j1l#nm42J>XVSYx<P${EI(qa$U`h%r)vneE9TUumswN1~D^k{-fkIU#(3Ot@g&NXQ6nk)7^zQ?YWiA13~x*CJo_ti6Rm#EB1(L3=#Jn;|L+aG;84LHZ@tadq-o4!9ZGR#RObFRUR7C_hVE(@GkRG43h>^l+Ji?&r)W2!0^SlGR?h3j?J3mBo049|Lss4=^+T+t6{Yua(wx;30|OUa6%^Yi%z;b?u!7pD^xNC98vzwAu!^EO)SFh@tn0zi~)U6s|GHwM&!}&9ry8*21bIA6acWB@3+t-o4JG-Kh4fXDaNOPlOYyVgJf^iS(3o!T+EVI8-tN!5Pi}%Ht1|k0WwcBUYHAwJXuWCY3c$fOf-BfM`%4JJOBw+YMw?Fb8-TkzgE?b$NbR-biO^i~%t|TXopwPQ+f<E{X-0|4^3Kyw;!RCyPhba(y*k1jH&KfGmmdMkND^SZl}Ke?oAT_Hm?f!iiR*l|mvy#eASH7N_Ki(m`Dqq6WI$`ujx^sTJNRZHVro{DBFK&6Px>40dxuWni)IF(wI&<VYZy0rAREGoZGOw6)3rntYcRw1Qlg@rAW(oT1|@B-!>?()^~JL{-eTdx3g%kWwqhnX0RZ6Xi5nAryefF@gO~1=UgW-F%sdaj3X2*Es_A?wA0|YmqFv&AS_U_J<ZPO*(x}pI8I4TnVN22RY)rlw|X95y=EFhDuEm-EFpS?o$}M5;+RCTfu8e0Ju89Rf9Z!T#7yY59)Q<jRf(v;&aUWL=UdX%rV~qI)e2Sv;rgU^1tJ73j~vb+G*Qi@>IA*B*u<44z02$Dy&Q!gA4>-tQb~tq5%clT^yM?yHWuWk&mRh#8sa(q3Aq;fV+IQ9ChfX6H<nOif1B9eXvW=WR9TV6Hg?6l@VZ8^gm??v@W2S9?ZmK5Pm7nb3<Dqq2d<3@smW98dfg6Z<9$%dce>!72^DuqiN&E1)K%X59#bYX>_KuDSo;xceV<%sl|27&!>N&LT{~+hOoHlq728ZmlgxV>R)su0To|i1Ib}YSFH*!Mp`U{bp%9lqU=Apz{i%@o{e|Ojf=tQrqR3@ES@>`-C(PyUrxejy<?PY#G$NbrnMdRX2r3i2$x9JD`m}g_77jPS>pt)A2t<aPV;;7Muz6eZm2ZZOTV|Vdu6j;a}9sa!?r~t+XB3mV%WFw%2^r|mft;&chcfW>Qp<9ar-wB5AMh6dl-?FGxjuoMFL=jdffKp*)rg0`DlNY`gkUCokzy-9Z9Cfp{QEqq~VnvQmosrMM)#>W)E_~$Z6lsUw^yvtQL6dVYtu+S6V<|?VT02c*UaDz{3=Nu^P~6!ehWO)YUagu;(6v3o2FBFyxBa9r6r^-ZZ|N6rN%?1k$uZE-`5GQ>`TZL7xtRzYoQXG%iW|5`l}Pc=74xpN#5w>U<I2eCO*(HOoj25`vP7y3jp0esR0Jfa4L5Kn~gsm+bzRoAx`P+9wD8s<Tql`%&a2Bg+z#W;mrLu7Z!Z`5ClZag{yOLnWbe-p4iA3^<QXs0`MUV8vpH9aK~5E^I>zv<kG8AaiJ?J3Fgr2WH!ef0Nm~?E$>+?Xei?H9QM`NNV?c^U-lj>#XGFN^{)3Qh7o}SQ+LmLI-a7CiFw6Y}VOEwN6gf1qrjc)C8QI-^xNU>Nd(lHyAr5y`{9!wFY7&_+0|*Gt?%HJ*exM&t_LJur0t!PAe|=sl5to?WY90H(;CEX1)u{F(DWp`sO&WPT<zbewR;V<dDexQtoA_4@Ru&0?s;xs)p(l&eFjLfImLQ*A@!cOja5+jevE#0os1Kz*0~|s`wIyRyvSt(TA1Sw><vqI5mf}p(z#BS9~EklGrmPioAe`meV4lk<#@->e-7s1^1wJ6hW;A(rg1CJac@w#d5L5!9-0=wGj;b<8M#{n6v~>wo#L|DrOSskn-n8y%d_F#!tK2Pz_#Cb;B&tlaCiQ;amO|J_>@xN|{g-`7G>Wk!(FpE5=NhU4MO+)l^`Kso;DojEe1L;s9}?^<VE-E$9DtNmslVOO3r;s&i5IPhlfI)J#7eEj5)j2=GFkoSP9DidFR%sJJkyP4q+;imlZ?nL}6LFTJPGEk&y-&CouLBNvQ!KM4HS`eWQ}{y(50Vm>C@B<;9F6h$<*^1Oa0+_1lyrM_Cao1tWjYCOSe{8xrR_$LTO|ICUtghoQfBLH|wl`G>V-3engS!^=bN+Ey==1`NnJuElTvXX>n^SzO0<cuz*?RWt_G6}dWJqcU#6)@ou7MlYtl8T9MxSMXmW0t2~JP2dFO1lE)dJ|n*y0DGw9FHV|5o0s<!2?1G?%1wtp-!>#lOT8}Fj=oOFgEL5t5ISckJMaZJZ*JRls=~JfiDj+Nu!{41qx(w1*9v2QW<N}OJq8g)Iw|tXRMghpo)SDX-1^Zy#gQm!igV~F$C7=2&f*&=U~!<#Torsg=Ff+vf$Mp^1o5Z7zKiIk_A7;V?k@Psx!I-XBdtq`^-UE4wzWP3JKv5pMFoht_<X3yU&ug(ycTrz=?Ks*i}v|ib9gMxx7myfVx(y6taY{BK?tmXmQGI3(=~tNHd@G$I?`BqbG532Wc?~j65zltMiL1tNCxg$FILpbSa?IgCvjI^ysF{3iso}xL<MJvxq-iah3`06$l_DdN0uM+FVJ@IY9$aEP)}nl1U55fhZ#W_6u}Z5Qk^6Sh2%up!Vq;Zq`wTST{EGaLUI(ZvcD#CPpX3x#X-laZlwk<L&;oCwoj8uGEu3W;ODqj7$Y!>8Qx3U(ctAjg}@L(#1Dt9?uC1XBqnED|~ZPh@GaR4%e&#`)NdD=W%}TZoi{NbhbQet^nHFqRAXlxW8Q$q~aOJd<po(_i<lK+9?Y4hmbFNbBfhwJKbx5px9PBHA?zn=CTF^8{&!_v4a<l|6N2bI3jq$rz#NMe-1&r2EO&8-5+`2BmMqbeMO7G(bCL}jmIg(EnX%xP7GnkDU!_?h7=MKFlh2qx+b3<K`N_wH@=qo!ZM(=2hGy|$p>w&!QQCVk84Uar(f09b630GU6H{&N)oM0LkGLQNNjN^MSEg6G&@hx{mI2Nk|zQ#(UfL=em%Sw_o-~r=8pd>Q-18RsibiF7<p-|o|oOVHG`S(rnolGCH&7vMH+i(%YLNQP7;s(J_f_Y0Zz^Bjq$fnM_`T`OYtHF$O#3bQ@3%rbvA{oF@Yn7_$ltKUztLFSB!}@mg;h#0FH%13(9%`^N2dOQ$=keB}qNJ>;Fqa2kMI8%q`hspKeD1zex-|jH{v<kO|Z5nWT$}@oy``OU>dd<0B^wT@;9f<9aotwdpsQiOM3_ycHzmXpRE%ml%mj)9aRpXEkZfLM!Pjx(7n5u)k{uXo}a<v|4-tK7&#rv#Dt_>Vl*Vt{a65?#Qq_>XYw4#HXE!&8xLe(f9CoHNsvW_^FJqdgTZ8t|*|(A=C3RbV+g@oa^7HGXqgAELpW6p*WfMAZmq$+Oen=m-T^cA<#aD^IUngVloI)4wI{*>dCOeh-<8(ftmruABmXBdtHtzTV(;q<|U!mprPg92NE1Tc`!ml`HB6@#)za;OHLgcbGXO(C*yz*=!9sv#Ws@OtF(O-KX|8PKm=Oe6>SOmGsy2iN<qqU4a&<Vy>TQ(*Jctnf2s^RnrQ+kkLHH&|7M2wdELfZ9H=zsjl&N4$b^2n;Hw`&3Vj4T5-c40R;--^FY}B3C>1Fk_OG3i)II8|Q<3?X5FP>2jTDBEDLC`h2mX;exK02fDMBl4Z>3mvfJ9#JaL=yV{ja%Wk@F>PhN~K0lOK=9^-E^<S|@5X!1N@i^|b2&M|j@m9(Mh6;vHCr624zEhP-qdhZ%l;pf86RfiRd)uy@*67^+;u!x`A8?1?tri@!zCLkPB+bhyoQq8MloaJ?v~3Bdp+ZZu7m`Xn#|s0aZ%K<(8I<bQZzNU2)X*??NU#k_^8Xn#Ybce8fIh6-|AELhUSEg&P*&5HH5d+ffL{Et@gTdPiVN>RM^m=*hYd#|Rd@}ZmeBCcj?#i-Z{6>&#F0Fxy0RA7Ng%@p{Cf8Z>wuGTHBr!6QE!?<aCz5T$QA8RJ4gfr~$n*Pxu{ByMd69<bir!nV&@z})GI`%dvfZ1#Ter|r9sE)p*wZWPtzan~fzZDg)r4A^pEGbuwc&FW$F{uCw3t~P<czU_{981siP#k~YG*Bo|3Zs;sc9{uk%$BzukB7@MvMyfs?H3+%5cV5Gy8Z2TJk1IZWIU*L`?J(9hFo|@Giq6-CP*k5zV~S4I&^C2jk-6uTAK{Bq;$t`R$>IZsH#XfDO$m5<>VD7zyWxS_?*_kpE9;*RtRcNkEe$^4hzLkR}s#a({N27Jgb){CXT^L&;d)A;(q}mAHPKgBqeB6p_3fPw*1TmbI?UX;3iod7!6C7PT8>m8n4q=`<b7W@Zl#(6BoJJZ0HU>KD36p%LUGF=PZu6cpt$tK6JVwN3lNX+Mz(L$Q6ydTq-NFfC_rJ2xiW#Eo0z!FOyn^W)qIS^y~qPLQO6~WErCc2!B{7(uj#_<~{5SbQ%B$1yCP~gnyq~6cSdA4<S30;`wZKr1E5t$GMu`gIxY{k&6k9&^=#mO;!+O`n4%uo|LVBHO^$Z1?*@fVxO+h^tw@CEeadj1No9sz~RzTN`ak$PJA@Kv9?**M(n*Q_jC&DhRNfXy?M&%S)2yrammi~Jc<|mZZI7Dusy^v=+D(_NjT}pfGu}U#xT1S31&=~?pFJ)V7bjvoP*Z`mZ1J3^H#?PZvotK(>h`s5^=78V-|gn;`8+xTT|d8bzG7JWvAorH&$jW@!djq;+q45#Mjx5Yi!A-il^e6r9Y8>?1L+&$nfRe*#t*0@in|(;xi^y!uB{ED%_tWh$yFw0)x8S&ZZFI@I5$S{(<8ehcF0AQgGmU2xSC`XX8x^r4GZa2Nmv1M3B)Io(gvnm@cR)(kR^tmqu^<I1*CLGu7KX%A-Mx_i2OCR7e2Lm~Y*PPYz}3w=08mD;zsxBZElOxRJ6;efliRB&j^79sSqU?6uJHv+hF|3KpK#t^^?z9?e#zhAdeDcwmLR(JLxhPawC_)l(nB*UE1J(Y4cBJ`822;8f#M$!-*?ykE`1YuL9^lUU%yzEdLtoyPAqxB01J9IPSGNXsuvV=}0#K+u?qv}7XE?p5iO1!d4kx5G~PUafX9dePF1STORz$OOl&Jm7{0>FK<)wBY!GbQN%(1I7T%ma;UEx;6L1BL^`R3r^YH>Erw!ABV-*rjhvHBp-;h;0`7(TkcV!U9cQTN%H?pbTP}|YR>>tcw0)O{OJCXq4N6hO^5ncVu&m;%1}2OgoCtbAi&2bc9vwn#qMWRyPJ-Z2~l2RTjjtMwy4Cg75uIUSNG37%LXAkN^MNVBQ%A;Q?S1(6tcr*Rp6;?jyj@I0IN`F!ATNrp9G0;PJ=R$FE4`1amm!uXcA<mJbBuisuW-iQoH^iliDL2g7r)UMT{*<zcV?;c@;MGxtJLX)g~N1?XKGd-`KxnfKFJ?MpZ)sfS#zqtke$G0r_N^&7m#sJ>~tk)$&!Dks_}^SaFe995B`Qxpab_N#Az4_edsshxUj@h%4^T(b<4PDekl(F%`=)Uk?~i-U#YRB2hp$(QtNNWDlr~46WzQgXZd&#6C;6wLA%HovCmLuuiqxaqDhyF*Rwoq5l{eaumzl_=)+V{dRyERaUNV*D2|QI@M4@^9f8h9|MXE4?sW>s#?*vNrua)D#$2XoC8&#LL-tghXTW8jLyF@VUn6lqtP)xHvT-IM7-W=nl@B6OZNy$(AWhGMm`HW_a97hsPCEMz%TDcE}aFLCV6ppcAg<uBAVot9zd?>2Y!IV!+J)k*Bor>X+8J&vCxu9E>~%vx!9_k<%1Wp2^D7tLYIdAY;JgsHR6Wt?zFh^b0O~asQ^HDi<Ju$y<m1N)pXpfnNaD5iZ_UgAkwUKjEGKfG<*OFu1y3B0(~-MbZI<4buDORVHrd96$_?x<OG7F*k(9nDHY|^oN<QHOVKdyJZLA8!Bf+ml=YUELU$@lC}_uVLkQhOu~vQ5h|Z53nVeN_bGy$dzjIQ77aNH+^N&XJRh%QDPG@c>e{U87Tqhr$jb;8fLae4+a;dHNT$i641qCePaO@U&vLeeinT4fyA0~!`jT{SsE$8Qp*DN+AX(SN=l$UE8(>)!@wILON0)^H_UCXcI@t~|zkW(e!m<mM}MjY@c_(R74?`G#X)XW=DR<z?0n3`-7mi}nybr%&xK(w_8Ky>DKTbqxHbnE}Ke>&Ai!e~LwXKte(S^k43G;HI$CD>a*+P<fKJ|kDk6J7iemjSr{D4dD@F)grB#NqfW0eQ0qWK)(em~uqfvx7AW?B@qL5leB$g9K<=J&=un6*6@&f5hh_ykQVefbj|ka}RfI<_d9RAT=zbR3vb(P=ot7ZW=cGqX+xG9|1Nfjv4%CsFGX=g>*=;kzz(-+IsK*B5$Pxb&713U^ZcLR6F65DE%XjVb^Bhw}$9`gMjouYP{eZpr<QeZDnLgu6FUNp5053g@O;|7f54oZsv9}w2sth#9+Lj)g7i7!Li-M!~;ImckmpTH8f%CsXUS67+vPIa=H)|*k?uor~T%G<aieTf3DzK=|HORckn9TjGMt5Et%^Le7292<X&4^gthogl<$^+FLT<g$xN$!z$#Ofuy#;j1F)n)+||jrAqAN_tikVj_3vaTGfxHk<?7&w3>oHJAv89W_CWnQ>D<Wf5%5&poBQQ?Lupc-SWRJ-J0%&9$FL2*7#6?`{dI<eto$AApCoZ_b4;6p92Cfn>C$mf{>4aC27jG1KQt|UGdBo8WrcCwq8m|D18<N(G?6^=;%r9)APREXl5j|!@B378@PIjR366la$w98c9Ka`qk*@wkn;)<w7F@)^F{bQcU4EO$`?q7=^|iFX1AQCKDq~{e%=^1aP<L+xIMyEE+%w7jCe}>o5}nH<e<h7%hdQ4|WVl-4BsUW9Nt&d|V3@N}@8#v8$%F}UcpHq7M6Fqe!(tHCio-Zz7`!xj>rl)HS#edOTbvGoC>VxIQDnfIJ08PA!mKK-4~}7k`GMm&c(C2Y13FZ>Yw28Y-rb#82%;CXs5-snAzDwPu4(lKYc^kMhfO)FVADlBT?rcAPcfSXs>{cUS`g&o7{Ba<u)ttOEN*auvG4fNS+Z0MUsx&AU)n|CkT;&c<cGDkZ^?aHWRoYV9g2+%1cP1^?2nj{x9Ar!PU|SgJMqKB%M$9bj?qboRzF@o<^WJ!@o-rrI$So-z|PM!+b)mf$~OH=ow-R`0t5&BxWt}~z=`I0ySWDeFB9r{j`&HGWnmjT7)I1ubP8N>_~OT~dh+`A$?Hs4qJkM}2kGRK6f081<TV&68A`n5_17KyP)wG*PWjxuHI^2E^zHg*k`h0FQ+o5w@!0S~(yZIa-caEQe;JYrPDnb3ml{jKJYp2#CSxeAooL(Jv41cU(~})(I*>e6bMt>)etev|{PsX;p3#{LrJCR+J{z%E4RWQjQ#^W=3GqfXfc}gB`7FH6!&Be_unnQ_QO8DL<zQpTP&js|^#&#tsVv!IMW&7yFdiE$5XK8o0ARESEyQdZTK?y1RvgaPN>Tv4od)VBA>vQ6&6^74iiLg*l^6<^fRE9|xMq&fd5S6Yep8$qC8@1r$?Z9lt2E2f1<VHVmhW{_VpKL%hN45hTnn*K&KWTI@YbrHiv-(eU^Z^*pP#^BEH{V?i$zyQckE%j`=m%hPIwN|8kIE&ShLITCgigI&U><j;#eO$H6}O4amroR<oc~Ahdy;Xsm6(=;h+KbdWLwK)QXI}L2r$Kj)z#Vt|neNxO=&O<ty8wL7@LEq^4g9U9}|~<~S9y7k`1d^9B@s9M^{_2=7d4jubXsBBc(>%T_7Xj!=RYtBHrpzhfs!Gy@}rhY&j3+$|Z1KcRtzrl5cZ1iE@b-c1i^#dyX<di^yF^?LeSy{hapaCBp&O`2P`zcg_ArbL4jk}Q%JU^aN^+GhpmMp48)=ymB;k$UHyOgkJ_2bU2+nyTmqy?Y!gQ}lQq5U!EjA!@Oq$&$chBcemDLtIw6>j_ddi+$v1{9S0~=2D2z+8Sj%UReB74RYjZb+f7-dcCpk;8f%o&DXu-K7%=aruLird@KPg`{yqi_j{EtDMDq$Li)uL1OIY86yo;0;NTkyxasg$vX<i}p#Ji*F=5iLQgs1anGpX-vuOn`2H9c%C`C6k?0aeW2&d+dMS4M<y(G*GmRpMjPO_wh>PPS~GKvmr&M(#lJ4{Zt=vjEsgvLbcBQ#l)S^Fu(JAn>x)y+9O@VO>uLuu+yDUK5ff)uXp0Re@xED?WjVQ?OfKD-*7L@L?;6IJmmd~Z|(mF3f+sucldcfd*gE)h-6H{-A$<y^Tbc}c_FI#9=fEoV`}xzSfC6DSnQ8}nTPB@?+8m^!XuPYqW&PVG`=Z3=98L76)(;Wq<f%{d2TUMGC=140=yZc^@EnjPTRqec4lI|y{rbgbpJ^E7$zBB!dxb0|T}t@Sez33aR@>5WqzT=e}kYH3v(9*%#0R-Sx-5liRih`jNXvh1pRDS{c)@M1+aUDYc5ImUI1WO8(YQ|`P2E_h?$t}??ePB7O^W|(ye)q9DY{gVWXWJ$*<2nP>(V;b>(^9ovj_)H(-Jc(J-sibG@Ftcf(vE1Trni+pL+2VtQ!ntK{YKTDyoVxTbj|E?f;%(2c;Ls>O3f#Yfqoj6|(*-Rdi>f8j@KXHQC1z=qpMDl!s;biHCJ2`TXLE2Xyj7vh)T_*lRb2)}It?HOg<<$~PJLecY&4j}3Og26fn#W>HTc;IqY^C$P15VcC5qBJAJd%Q5bKsN%V5>BkcC0q^WcBBJ8xr79esX_0H(%?O8RIb)JXc2%XvjRW+pv`8o^9yGlZ-Lx46vt%Tg-`APd1>m&eGN^vvol$tEl%>hSOyrRD}^P4T-X5n9Bg_S|Z@iofEb;4X%Jf!f9iDi=V!C8P|h?agDBq5)D+kpPm)RfOTT0&T?yuPQ^8EmGa~zJX74VHzQ}?*Dw_t)FV8|N6K-l!RU`S1C-mCrE)`wjYD;BOPz%rGcF{Gf#(~2o+f$Dwn00MkLvX=*(b*5Qb<*>M8%`AaJsY;2V~j*Leu--lPDI;x8vN=`nPJM{tGdL`9&R+kWaxKBDl`OB6oV#$c(TGi3rZw8RMSgwV%tT9iEJyl7tGx|nvgyqGJF@Mmq<(!(*TU}QpFamfWR6zqyioyZ1n4)#%Oq4_+c1g;KF*YMC?S-6@2@J*?x{a=ZLd6q3u71KrFlKRo=dk&vdb~TB?b!I9D-;oue)ep|(AxFtOTODr>@&T7CGFX42h-W22zQxk5GvjVs$-~rykyHH|QjD=qMk>Ecq;x{TO72C$zk~c1^W%@uFU7+Jx;lZLl@3s!@;RR7w}hphQv_vQGwS&&>Te%Cux#dmsQr%MDMb@YU30=dgvF&m+o(HR8X*8Q__Hi<4bum$=URs`6OTZ_zLm7R%U&iYM2N3$;g6^n-uABaM>7PdN})7ka(#ggKmyo6C5H3W&>Dn#V``(V!AAOBQG;jaG`ORNLkHwdh1Au)tJVu?%D9M0Qq^Z>d1=O35d5rgweRySpP(AC0ipjZ4)`J1n<7}o$`CxIA@s4g9jZvns(&&X@S$l<@VoGfdkw9M$%)3M<D`QrnNi;&FI1A?A|kxSQ@jO0RpqbfKwu@qhS$y-feOzPYFV|Ly}5p9uMslD@W3*#Q_=556T($2Whrjul3U+0b?@+N1c*jMvIk_Rier%XUOuOj45@$GYq958SEUwi&I}c(t}_(G@pDdc3>F6(#9R0I^YyXnv#ihTy>U2ZVB=@=r3v6~DdtP0bMzLQTDqR<ovrG_Oitpxz}803Lxlng*Y1(SF`rUK)`T>meNkzE=TXBs-K*2(A=+cFQ!-N!Hm-nw=HKdukL7gzs#GtVK9*`MqU9jT!%*b{Rl)-tz$nMsxr}_(U=8V<6x*3YZZ(2KC(IYSG_#I^kWH8x32bpK+Ijfa^fzz8DThsXa>ny9^+g<cn(Toqkd~f!Ugf@pV!l8VcT>_ZjPrl>+>I&HhwLo#wR8hk?pu?uY~1$Tb@te4^TW`Gs_FPklPDzezXW*Y7juK0xn(<K+`naSYapn8U19&ONMDj~_r#N9AdhCNjo8~@;pX4G(KPso!c7hAbwS}Y(b0@buvqqe^|G1jz1=53_Qf_nNDnX0)=2=HC5+|jLl;AZ^MQZkZ}L-oq(1x_mL7}-oaDOWN<L$6=Ku4W7)08zYQ(QGS}aHfq%j{{gDU%<<;$5ZvB~16?E9jIKoV{Lam~4%#B!pv5mj*HPU+;^1A=72tG1^P+f`=f<#H!GLkRvst~MsZc|LzJ6kicx$!*2RXM4%+N@}_MqdWcj<ac-wsw)^?L%S1?H3+w)69;E@Z}i^W=qsbuc7Rs*kw!&-5hk^0yR2G5G8ZHyZLEBG3B&m=&yY^+QTK?;CRIbZBdRNW8mRMO4%#J$0X3s-MF)avk2;YRe81mv70~aMc?ow#+dy$6By*p&?AnRS;|19su}1h7<Gjc7bw%8UAZ$(PkI>@;|BZpgK*Q48HcwG<MIu1HZnwmSHzi$_r0evDbSOI+*~ntB&=biRY<iJ%fvMEBWUjs8r4gbV#<1GOVCe$JCw<7u3mk<4$(>L2M?JOb4zq8t%2ZT=3bv$EA|T%b{9UJuBe6g3%?scN&*cko1MppPZzX{p8d#}U%L*VrJh@GXIL>7y1#yZ%kdP_x{1QOutSt2PkB*=_A4!J_{%etr_PZJ{ry~Y{SrJ187gJycpN@h5KU5VV5ll<S%1}1IKdSLSngh-3X4>XwV-kQdV<BjzgtP?yo&ZR~7iw?-0Cq2bgu25lX4wvTfX4_TZxT%tMP}d0d#++6u1qn12M$%4VsewVeYqEufWR)Ghx}<y)qLgbXKES)_uPJGip<T$?Tq^;;|_2LfS+XTJ>9z<`z;gBSlwcefp_No#i!MaFh|*t`m3NNX=M6#+WID{`C(?yVo<b!;4&r;<Xr}qcl*WgiTh0-JbxlI4{|XSNVfXI@T(oy^8)lk?u6LSv8e{+wButTg#9lEGzc2Pw4;(yeq4^nl(*-9ZpH3PQPBoB)zBVs4j}HLy$L9zTO62)SR@BKdGTTMBl<$1Aa^OPH8k;XEr;vVz$6eJc6_Ul<Td0^Y*D#mg&YH+f;1OTzKZr}NCU;@$cp2mw}oq-k_CbWBAqCG--@7}VcYLx1CN$u>+`heQc2D1&Ei2f1o+@i-7>c*dIl31qdX3=3S9-NH`O<Q1(5+g*FkU5GTSnE9)W?_tS)^t?$g{@GOglwGI*GTS9NMG!`|ZO@A^s3zH?A)p(&AUGaVDi09mWbVnEnwZ5eBgtYnWZkwOdtiMmDbybvl*iXLY@SjrNt+lTLTvN?PB#f--gfc0OEXtY);!`a<q8!%v(2mghq9mr{+F=Xdcqt94(`{YJf1y>kOnJ8n>_cH~W^m3&9nJhMDC#gorlvizqjG@c1eh*@kT^i+J2VE`Z{D~fl!>G}B!5F0;G*ix))?R;rGYhOoo-P3ChDBqt_@sLAp@K)>Ec|M2H@@-Fgw!NvHjTIxO8VhpPV`!8dZ_rLIE8EIU<9C@NX>rhsi;Pb;SY{=mLI<g{7fvX0KXQK#w*eCwv_0JsME+b=j68bHA-5C<Hh!DNFvkywhbh0nk$6lxA4g{tH_$65y3;0aA@_E2Mp#XT7b`Gdl6-zh7C3%opA9ZB)X6hNPUn%w@pB74UURuNLi1c+QIy`1br9v4Yg+c533)q=x7m}X$<24pyLQk-WF}PG;Q>)nm-`H|55o6OsGY(O&CZPkp&~U1_#>-?0T|{izt;vP{%sr+$2sD_MUipn$RD?6aC!~&uoJDj4a$NTHLw<6xOOQXdGD%)us(K7bgOmDw7?auF|u?JYoFMCI1?9Oy(!C*POA*c$HLUI+A$jli4e^cB5gz>TOSLt*4Ne=)X}^zxPOe`fScKgWj_x*=xF8l{c^30Q)*7<?EuP-Gu#~03N=EP}r9OQqzpH&oKUAj5M!h@5D@C)e1D%cDsD9$#uzSYtUc;Mh}?uPW%GGlNEFrJSQ9(dfcEU*hljp3lL&ipx8ogV<X6O(Z<xidv3l^bs!5`U=5TLk==QM$ZH!<`82;4eGhUe*t(+uoR<Jbd7&y$k2)|jGcy&H9ScZ7LD7D|^(vSifG{)m{klvtrIb>nl{?$KUs3f0VT}Nq0G9x{p8Z)QVIE+pyvHK__mBYu@*ug)mRng{%Pc)zd;VUsd)sZTF5lBlrXZXPaWa(59qXTzwcDk0#-uwcH}qW2aKVAIqn~7ZiQSv8GqYRYL;tv^uUmSv>&|s`pS2MsDLR>Ro6pbt;}Q)r0rT#?J}rXoZ_!0QP=}&K9o0xtgE(-4IVg(*1392h5|VeXz9Z#Y+yP-y^K{zNi9}U6QLRQGNEQ$c0^7r+HAoFoYgqo0w!V|c)F*;BvEnY1nBXL6ECpO=FKIAq_id}pKrh&PmGiRoM^Tlfhk2|?-@9!-4<mvA2r#mu^_YgquuFbvm&TyPxhHq3v%xmkOT*&|X_m|sKfdeVvVCQ5aVQuiZ{%SRLq($sN0Mn-RZBCq@CMqCHNgAybdO>n9V#Uu^e^D$tS*;B)J8Q+vNRNhn$42fR2)^5q@hqP)F!Gnm=Omi)Ul{qGP~4kD<kT6VrqGrODL8SQAnFKn{NaTt(BST;lWChDykQ6M&BcTOXj2nZ2u-6>03M$J&NwbUnq(oSIP2!%r_D>sbQ8h825i^^@&-8tJ>g3@-WHnY%H5W3(+g=2+T5aJ9+<!8#A?Wvg^i}Q{+^}w@vT{dSG3~wb9+j!Zfg}`u5{yx;!Q-E*XN1^LDvhIM>^NkfTof&dLJQ)4><8m5UD46l(gKT{d>?`%SgKpCRW-Rr{yOJ6h_P-qg=p-6alR%uY|hURfUjPG8<-dsH|T*EryU0%c%S*d|_*o|aq5^&$a}YXpF8lA86n4y2EUx2)qzn@34&vtSS;784M~0+B?_VkD-(KICdL5khLmBca(p?LFtu^{<>kq@lp*?zDP%6ns`Qz16aU8dt6@4^xTvtS<Vx&)Hd{o7iG#)N?5|<i3B_Ld)}X;D?VtB3hm=dM^_M=%!U5;G6e&+irZB#F6<>!E}8liX(`ePbhe_qv7(GV7_Z)(eM>^de(9-+#^@R%+Ow4)@UmA;wPdXcE#cBXT#YO2D?y%bIi+L%uTQ3Gv1)N#oErd!U6bC!%v`ID;)8Tly+PaBx9bls_;5$(4<tM!B4?Yw9yUOfVHip&-(x0oEwz2i-*OyC&(0`7|qQ%8@TM%xCdFuHG>pntnlMF<$xM2I^)<M9s;^l^JXNP`CtnQNj+fR`x5h6lrj;0xhp~nH=)u$3$v!$8yI-JVgKMKFB2w0M+p$sNILr9WY4Kd?aN)FgB&y7*jY+cy5SZtDf48w=H@KRcF0g+LNATZwvhIS9b)=IwpC&4K>?asyTz`o{&o?Kz7!J-nbegpTup30Wov)mq~~fBd0yCNAOQ>tes3Z%Xko44Bi0~oTgr08ibDIy?IGhPWp86UwR4$9204{hJK={XYv9>06f!6v=}sxXjA6W3@N|X8lz%rbyz1$XvLdc*r`z%|;&zU7R^)yh^C4NB-Npk|HoLit%S2yv@xzGRIp=>hAsSDlqlwf2TA#ytYi=}0z24aYmHa>+;XDgnliV=4-`y=mpz7x~hh3N<+(GPPGNahYAas8ArEliRT$8@;SA9;>k_TT(oQvO!;{xX-p6d4zue_(VzI{SfEd?`_Go5QU<F$0on^1PZbIO_u;Kn{(Yz<pL0=(9GDJU6UUE`?5EJ7-*KC%_cX~$MtywfvmX7h-(sX2dz2OS!rG1+H04KzXDTSLTbn1u?@bI8F39bH49a*1fz{~f>c2Lsm>YNq4xRH&M*@F#4TQ|PB)><L+Nlxqohfq{)$!v3&r@ANOq_q!6jE5)YOl5zF~&OVbWvy<HD4d~LOva<_W6*l^V(_9CIS#j2x>Q{V2Um$Qnnhvpzy?)3GKD4zKO)qc2Y|S3!1@79rg4NSkO>Ca-N(``2+cK$;r@sRSqj{xtL5kWq^x`}@NiCcIj)rs{uUIclPvtn~+;wf>(pMDc74Ju^%}&E#(skWIKwAxN1c61*+7W3Hmbhvc-`z`pTcI2ouc1=N5X`<uTrshC<BX~l+Ut0&)Mj1KZQFnFZP%hBdZ$%ts`I+Jq|8cTxzLW*po5h@4%Mz@(sXC3cbfRKC}!_(H3(${*6_hDv34(Pw5t2GZO@8>*$oE>$BSccfh*YPnMS8Q7ov3Sf*PL_`$ie>$mJtOaMMs5lHnw;?*sE+n!K5VNDhTU*U%O<-QgkTMpazIy!bPT){e0af|z8bKA-ZXZqlVB%!^WeCudLnI<KN<%<0=o8ZBph>yr;(XIX^B1|6ZQ*lCXx@REaLPTgj-GGTU;a|wV3lQuy?)rzA2cs)@wk1CPA$Z4#K_2`@YDo9i$=1;Yv+O+&EliS?RPea|~=%;QN9?TmeuXnrKspwBGDiLTHwRr851&p!MFnT+YagMPyNL?uy<mC*IUK5L000#L?LT>Hav@=pLuEjZn4Hqgc)JcUo8eMSj@EiF<n#w&lzcTj5ma5jvKguXGU$(x%!J!roaWR|yJ7hH?2PE+@S%smL5pG6c(3RO_Gl59Lv}U^Grr}G?mEx34YZBuZ@qdjc^mP*1%y_HyPS>EE1vmq8III#<(v4BD3!b5Sdjvzi96#6Y_3ZcjnnfD06B)*wVg{{Y^SgbEm0}@}EBi*)@tIGbAtHH^PU$QK)^zaFrxb>ysGR~Qhly;+q2Ej+wQ;1~r7`LJsNMP?6iYIRv(J_a(Ml0F{LBmS=I>my+goRM_@Uqhf_tBaBdk{PJ-7S>bUvQvm$zKHZ29uvF&E<32?=YuD2?o!KPyj(CH30Ll91>^GP~rfR=ZDmX1skDIvwgt@EsSW&4QB)r6G|G(!{MqXz-iEP8nJg$GFlWq-j*ULyRQ=@{?Y`bBbCOxr65VaZ0J5v)tmvb}FF~mjCSXGrVm<UYmeP^UP&^+K52Od8QG69~AIh`P}2XZ1BMg8jZ~W_X?X7+DHMRq+Z`mVBhBC*8aJ(5yNjoxDUmN@-twL=5Q2}Q=9B`t`WNZw<2lzn^@iXdIu*z!GnBJF)uA_?SJ~9Q$GL4nMauJ$h%ST8CICZN$*$rKH_S#a4<Jt;kwgAi?J8j4mg8|kL#nv0HQF9NE}1?LoEYU!jVxQz)1|GTQjI#p(<S-h8_p`%Tbh?9XtYPff0bW(DMnRl*`Q`YXcqW;0Q@Xl^^4Vqsqhrws;-=JJoYzX+AQ@2+YBQH@K>7R-A?FlWXjbtL1pPds~KOYeF)~rHP$4L_F7bS>$7JrumaQ3;c)wKfpCA>6y-oZu#WE_D`;BqJj+ZofMki_jdNTcEK2JB%Q0dq1tK5+}mlLAV|1rbET<#FZdUeH6Y8WlN6Z)kKaNF|6;MLFFlAiHWDEp87`!FOg_a|CSwNndSzGs)P3Q~Tyv%*0xb-VK=8H{p%GQ8h#(tda5Pt@^<4V{cIJU!p|;CaA^u#d;vZos!@~<tosnO9(O48Mn&v!$o)u*$u4~BEtP}gex6eU0$q15K{obbW90|fmBVO6m%!4|_IAU(AqgED*q+MnZ*vJvyMDNrRv;)Y3`!7ky<M$NAVW6Yh5ZEM~8i{y1E!z)Ri^2<;87<9Rh}5p2fV(e&F@2{{Kn(R;odHwFWje&wO7`aBSj}Npq`mDf=Q)arO*r!~Hy|ypDpzeJtuu0g18W3y*h6_P$y&Qai%tf+f91fub)b;|X+oEaBJ8rY$nH!V`x`7YMG1FO+J4@m?K_}Jds^~H_qT1^EdmCRtV-OagTGh|&^J2@tB*-;5>0_9OP?FIE}??rm(wwB&F$ut7l<N?y3RXpmi6fw;|_Dgp|c!1)g^AXm-SPCPp!yhtRg%|iVaJcl!!B=Gnt&Fi$sGtm^aXMm?WO5DVLP|;dQ+@7`E^@L6#7SvNu8Y*_93zFQ+{Ww8<4M*@k=yil8a1;t8d3S}SK~ULv)Y90UXJ4I7c(H|#+~dPpA7gQUD$iC7(!AezB3C@u$z$ePk858a@kxOFI&x9`FBAzou#$7n`*uyk_P_>zQV*tmx^xXrSm$;*V=D(c=(hEPg6M6S|R-ya!BnnO5Lq4_|?yz1V@x93K>f2B*l!w8Ny&<e=@atl!4SP@#A3O!Uo;8ON~&l`PU78F%<OF@(K?nq}X3&@nfzHyW&>3<msrXR&h;vY5WI5;-*r&cE8#<BI3+gWtMn%OK_7ve_gerZkb>U`o*HAHmMF!VM6f*nd~1ifpWC1k4Ooo>209liIn>XnqRs0(OxA9+A8KX5+FISVF8`;{*8g<qj7LXZvxrR7*W1KfCFp3ChL4RzO)UC$2D7apRkRb1$SF3FPWx_bont1>e!hvEDO^#R}ls7ZV*7Yz*YwfLoYzzCY>v}_%62iy1WQoG3^Op`PmcBtWL15J!fUP>F+5a58IkHbV<0vhtmDpUIl^vm#%^H2f*1d?KjS3vohkQta_?O+Akja_RUr1;IB4ijVhNIJ@Q0x32(6v?v8M6B(hoCGoyIba<`O_7-PKyBG)3pW=eE`>VPHc;*W2bW;aHF-5InR()}*s?RGVwMYmSH%{izON+hHfBeJwIjF&7t!Z)Ob@PMq%O1R0u5o9(2EhGE!6oL5W=2V!sP{<J`gx65DpnK^g6bG|17@AY1IIp_t9xtLwT&G`Y=BKLk61qMnC<)ZZNL*^03k0te=0NZ3p^u{$z`2XIkAsFobo#xAyCDKIR{CDhjJLt9a!SRy&Vs7jWy_lvPQzu5Jx@H^mthlS8eMY_<51W>#O9y6+WjXfh(fREfhhxD6}dj>Pr_w1f-e6o^!)eMXI#k|?3*ciWa|vPUtN2a6RQn6BjK8?vFk{}kzh2OT0&o_V)Kmr+OBm#0H12J2TI6zy(}_op#ZTLiR<bB_}qDlgQorTx<|0Gf?9We~KAeMs^OfQlkZsiyL<MhY03i}Kp+BA|c{>10~6)CS1rUR8(DTHj)qu6_fjofUfs;XFusbckxg{@)@{7J(@*9Uw+JZJ67}O4VVKJ<wolGXxmWFQk|`Iz;R)0&lV2EwrC+y6Y(IXphi>3px7ty<X|hCiWWQ9bw!iz0WlE*dhgWn-0(@ntR#tzJGwn`Ll8*_!w->O9wS_2ym~CBef_4{D3yysR`g>lLBgK+E;KdIUrk?*&7Lxb5@xe(WMx`B>!C`k?pTm`tV~3wV@ES_ut<|g^Sv`IdTV9<2ZzNzWLTbWc`>l26`w0n>a|DiQ-xGS1NLq?I!ip!Yj>a*0<1;^fSwqF?hDSGsAUyyTP>KUG&~dkG{m(!4q}fbA-@3b=fU?25#8gbq5Kd0`yRmfupt09=ioXI(VhBsiW`(9rR5%@hbm^&9M_<94!c=w{hq$yuyDt>TwLYOW=LRU+A1+<RkJduBUX#Q<4QxI~RvvC99R^W~<BIdL<f+3x5dmHA93k!HH$R)g2G!uIhW(6>SJ8^TL|p`;U4nVyI1Q0RXH1^Ugua4XoW>faEl`ZUa0XO78Ec+oia@LPc^C+XOmRg0tTVJT*tiQtt|Yv6;m>&_xWl7uk{Dv9>#0GcPy9@O8jDzggU}C7G?O@*|a+0Jh;ETn_qsgR*xJ2w|ieoE!&vh!r3~0-9_t1E90-rQ0+xTs$Lhs!K(1&YkF~)cFcstE3LD>W3~$#}YV6-DC{Z$;D~s#4nfKD&n$}+mR~fDQf@71D<QM6HH@}<mj3+fn7s0<wWwO!q$KmJU6XQBE9;U?0|(A#k~rNJRmitjvXZcrfGxJTbb2&z`;45`*3FYFF*Qts{X%1IBusEnpCfK)k=9Eu)VQ@S84LHKHgNfKn6Ljv+XYzRcs95-@<>O3FOYhPi}&1Tw)52DH(U6myxVN(q>p_+bmjol0pqBc60wZEJL0gcnyNbX<G$Xy(nCZW@c{*3FzM*E~78}%px)9+^8ynSO`Kp`7H0dRC8sJxGPb)(9$hGRy<TDz-bY5JqlB}aM1>`97?R_L4`0xIMK^i*B~$f77|EMw5|8U_9<jl!Csz`OZ_ahi4}lhSSf37tWSbeG#{9Ch%;DGB|=Ye8@4C$tUZx77^ig!tKdR?v}uQeZ?l{;rmE8#{BMl-E6r{dX__$gTi5>2FAtYQ@3HRqn<`;8L(!%r>I7|<?Wydewn~1EAow!y=*?)Rl&zdq0TWk#qb35*_~Ba&VIyq182f-hmb+;>d1Nz#7^$bfuZdk66^Sooy+NcN0`h-V!yjs6i{ysI^e}D^*KJHr{Sxdd=X-K(tI>r_reQJvn8gG$GzpxZ0($hoC_5mHC>;P$0-XvE4Im682vXkQKl%#j5Gs2%RnF?I)zjDAfA-$n+~^jWWJ)QeNG*5ddz%CU1Yj*T0ek{-0)GPUSj0iuS8KSEuX4sPqc+38jU}U8|4$-j6wCFPKS+If)0wu(<gMB9Ffe;49rLS7t~F?CXNJDISu2gr>)FX9D~ST48Xuz?d*%=Ak6lE{a$Z=~C=^QQ{hob%>*)3x&Yr4eof+}iutBxQhBC*}V<U5FQv1|wOh>9r)*-B^`INZ`+vy!pRWt}5V3MPaI@xok+JkRypK(oZ`5IFdxRU_rjCQu8W6W>5#+JS7^>~fh!^1N<)U_MqfeN_I?6IcI98}<RAa3Gfg)~jba<VcB@Na^CDJVhjCh64>?y=5gx{AG%>MtwHXitrQ+~GPYP%gS8eY%r@l`U0}Rv;ZZF;Jo$I@AU9z*rTWx7oNFvrguV*FUqD?#vB8IMimTk1hW)WVEo$Ulm@?g#-)arco?PDbG}OV>FWj@|4O5!KgGDs)7-+kV9o<RGbJfDo#cSW>gRZ@@(}Lzch)X^xere>gZmhljo+}wk;jde7r0UVB>&hG;Zyv1;07Xd=5?CGi~D!xg7)z0_N&<(#<_LybQ6Kz7GMY{pJEt>sv0>hGKCn3qq+zX;UoPc;mpAQjZ%x12;BYH#Ybc-DRk6C*#9H`{>?fti0?bCb~6zygK<Uuen_lmBfU5sd71&a)dnFTd61RnN(|IfmI!NfUpCy%mbTI_GOFBPU5CuKuN1e94DRZfD|1R$BP^E^~p(W7LjZh85gYDZZ&ISe})`b6bs0osgJeQ^-*mQ)O@f0sUdaJyQ4g;W`WRv;BfFZuSF@C6uh|5V8wtzrFuvat-|2<e34gsK{bAro-?c9zZLf3pESnQ)?Oi^Tv-LK_q%%nDPye({p3<hwrZ7CDUW+xS2kN)<R%l%l%fZ{{AOhJj5-S~VzVv0&mH5I+xX$~e|S9oXcY0Y+~!U6Soui$)U`7iL(Q=A)!&EQv%2_mZJ)>?r>W+{8_k@W6rKaiEl2Op-pM!m81u8<4CV4$_O|KrYkoF@&b_S7y*|p4YO}r#hOB(d`;i=9pLg&0uf67PWlwIoE}!RZXd)h<OrNalqYt)u6M>;DWzSD(+aNY1Gj9ECHk(z)?AK{PLs$dzUT=5vsA1FY$?+@eW;=Ck8>UJe4W6jHn5@|Yrc28WG(Zk!+@>=@587^S=W**K-={qrbu9Iv^PgL4y85IWvx~kp-R@?TjQuhKgeXE{gleWs*NRY=2|Gb2utFVFI1$!4P6V5nu)xH|v;{m8B;lS(o9dLVpVL&9a(b60E<NnI$xTXsASr@J`;wHbnd!ur)YXmjBS`mgx{^Z5>-;?9g&V#yB)P~z?(*JaZ{ERi^2w&c6eL-lSvsbWGW~$a2zIOTGmT#UJdWWavu0g;Y{2+z)+9@h$6Oib;di145{!gPP)I0;t~(sY8HXLJp=ul(5=jRKhz$)K$YF6P91AiYIL-$YQJ<bnQzruTDQ84NtmKCAz(9_M91aHrN@KAo4TBIJjb*8(LV<!(`f$Jl#B<{`aw<AR+=(z!!HUkEMqb5$*}-Ab#R8IxLo#?7bPyd7Cb4&&+TPXX(o1b-ZVh_&Ucaf*Idi$)DdV#4>OWhD1u#wqUHXguSL2RfB_5=^)UH^rj9D|yGSQ`H*vSQSyZ#3{FmRwGHs@Z2GwfY;s`_2^mj5yvoixVXh;L)r&DKr7Y-OfH)#}hMs`F>jx@=x~*<+~qHM9NB$B7$pG9*BejRr_l?U+qi_O)SUjb|z7luJHrIz*IlPdtrRha59waK?`7=4XGVc3DJ)-TMY~We!0-Dr45J5Jve@-n>WBL?LX$6Lgm;ZIHgYx>eP7hOy<F>EpxANG8MfjQe!WYG+U#&D4RqB<{+JW~I|RB4nUlb{bFvt0!Y+`k^Gw(2-e{_gm*9B%|^Cx3K_2C6QD#A{r!0RrL8kVxI>Gb6LBsRbXZ_&t|r(Rcu7GaT-QoTPIbQ{h7UQmySlezBp$W2Rsfz9=Z0@)H>bk-JMobo143zgqS(`SM`}pAcuaZZ@q4!6BM=dNbaWTP5a9WxyRML?PMkH)_wj#&7uFvL%;4$8&giH75BZ<0h+je9P~aGcPU14;lhOriUS9vL77-ckYFL9(S(o>x+e>M9~6<bR)xkw0)rM3IuK9*y@6~%18Ouh9HjwK(NGH{fQO4o<H7<&V+}_`Ni-~IsE-B?$N)(ypwD)#?y@QSrb8i3OgtBDAuddjNW_3o&Z+tF^yjIJA74+0!b7TOK78)0LX*ou<5mSHBqE6-5?Y^>+kj}JlXq+9uXi}7LzV3&KTdxijdG>Ol>f3<tNqxTpxUZzQJzsK&vIRDA_%v02)@cvbm>)7BMNF}&Xb-vd#w}BdV)H}8k`9aj*H_cvq^2!rMkrK`RwZZFn&uDf814f`Uvs~g1%o_`JdjWP3pGsB0YTh4o`zbcn}f0)#CQ<yNqThO<dx|hU!MuHxUnussT6`8`JcY?Ep9f4M1Q4A4vom3=CKjiQ`0|6g~{l%E7~NP(4sEg9;)J1dR0{fCwTLTtI;%zy}8fb#W+afyYCGhoU%+@^~OXLS3AQ2?oRQz(5TW#V8*a44O^>6%rCqYwJ)LkU#+gTu@9%2ne8Tm7nRM?_7V8BuyfI-t(i4wMkTUekAu#ADn_<gD`t+%vM#^HQD*T*Ie?)LF$yVX*<{7UU!ykA7)Kw+@w$1dpFWY9cOk%XDX{k6y0Z|{fwDeirVYO<myyc?3$h2nmR?TZMU;-%O<17#o+HvH4ND(VG}%zQWp)}y=*gJ28VrIm;k^688%g)>86azkq(y*js?eovUxYSjJsR&cN!SrUzJ28h;M@Y-eXS6$<@<cZBf0ua<auD*^Ir3c;*b>v;Nlg-&lB-IC9o7S3Ee#rRa;B)(n|Og#(6&2rF1dm=zJteKJWd>XsyFAL&_bsmgG}ow~^-ZP4Y}Z!h`@RtcD<zvb-AX4lp&X8H}e{^S}jT~<oUr%^q=s;nK`)W)@Xhb6;lG@_uWW!Une=5R|=;|Qz2KGKt*Xd|DZWzf^|(M_{xv}p=7t5>sFs!g*rQ-ReKc!;=6Ok7S{V6(tfz)7_%7S)v5Nu{_|KqBWZ5I+$`LvfbcIMLIPmEE(mJM-4Z$?5sHRrl`MUAOjZ9A}djWufT@2`vlv;*#?ie_%7#<y>T1Rwd)2Swfx&iq^5WA_bLLnRDLMA5b;_*>lddrb~Bkr%W3+&pC751^NAE&Mnp3Riu-GI`;0Y*?TNk^8tkojw!QJTVqr<l??rfPo{U-l#{t}#nr|Y=W085Y$H-jbWUk=5521D3!NCO<dv*^MiTS_6Hx#Z5D!h{@qj=e67{6h_yMm?FoV%yYyy7$tsq>^15xf=dtK#b#zdF+FMiAy%Wkk>0S4^`o>@PTxTmF|ApzP(@OWw+$O23Ccj+J5Ef_XW_HDS%J=@-7n3h$fo_*l(*7gJ<e@6f;ViiHlXdpj=Z?CpyU_nDs67>w;KrE}Kjr#>&xfQbR$PXB}CRY)=BFI@MhtBY?bF;IQ;1cm1M$LG8k(w_~eqT*iW?}qq#ITNmv%oh3Bn-Vr@X0kOTfPr38&_mTcmAwXuocOo4mamGUDR)bTC6jjvB7l0pp$+3)8T}yQt+J~Sw&x!g2~0MEyZ|7wBsHG5pURVw~<CkE0s~JA4myKq4-?Kk-%doagO5G79{A;jm2v7)21%PP8O1#f=GVw4|xl?rjs&1fBTgwuVxOM*1)S?fB>s%9p2f@AYhL>#C-y2<C8xqv+Z4AMHz4vVuz;JXcMucD-Wl$DJ&YjC+Lo2bXh#Ml!FjX<vL5*a+>1ljZTb8_>5sR`5>Mc#jF66>RIb`iVwjKL#o6uHJr+4k%Jj+6)WmbW2QWu>L_j>?O^Lv;1u^y$>Nx`1QX^vl1#o>K2_SxcND&QT=_%DU(HJ)3V(OYlotnUg9rV6CKRa~xWE_w$bkD;+x@xUdYC=0)IsG5RSR*Ijf76!NO;^$<o-ba5g;Bp@~apEPPy{@^DN>^P8TrAVqEk)wXEQZ_E($WSsIDUV;8r)c7Jp_0V5hGXFPrD3!cXZqF{7^9-b;1XRefdcY42VwxhVY8<}WXMQ+`oi&^t?sCx3Dk|J?~a%W=WSLErs@x;P2wZ;tMQD9iluQGtA%(h3oL(38itsA6!E|kd4|5Q;5g9+4`jiOe{;=G&yEgsm444iKz8-MsY1n^V2+Yp)vTJ&Jix4-27Zu8VvyqidP{X$8_EDjV<I>mq*>!t&jA3q50s)(}~xJwoCMjC3zq>8^7bAjk=<&*d7buBANd`k&V!&AQgkZEsY)Z5p>(1&@E%?j(UM|s^r8iTc)pZ(Wl0F2dtRnz!`?(5&(DYI?0%SI0?0wcrv*1#>5zNaMIa4ctMcWADgYx16Tp%f)15ZkvXSxpv$xnh9Si+vYjlpi4!3WW~p%sjkdHt&Xu{<L=i^^6@14CciQ>2lt+6g3QAYs{;Ve%i`p%?~3giDmZ5>+6K=r@5`TCPTt)5bMtmlB%z<$T44*rq0{9eGG}!$9}Qrl;FI5X^{nB1D0n0BcfwT-~RpttJE>2H{Z-cMhy<i5w$1J0`^r^SU|=iSk8eNMd!KlwN{|lVlmKPaTZ5Z6dO?W<+@~(*J}}OLKvrUF1I=spC~>r+`A@o?2rnmOLCs%o^Q)UpF=3keSSZbS3wSm0U3&i$v;GzngFI1q|#Ob2-94Aj1*@|2}CH473mkm{LOHR>Ys`x_s#>CbNrEcpSK_>O$$9a$}R#2?HvbVk1F@&0Om$MGMGp-ONfBo^?GxxD0AKrJtK@DZ1Ca+#IRP2qE#o3$Xx!-9RT`b#u&G{za|3&|8*EtUEdqzk2MMlEi{nOO%!xXU3$!X&x`$x-_Fh*m`n0G^K}AzCHS&qszpzEU#8E$CEMS*`~7vuCZTZ{7EGP7lO18iQsEbel}L}`TM#4zD0$$FPP#@xPA*M=T1*?dDIOe~%}?498Dmp207DQ$ut_lvP?pg6ef)d9W}uOkx_f&aO;XZWb%P}r?aeH6Sk{%&9m1#;d~$dtmRkFqc>T9;IS71#HHpd-oPZQb58>2&_pWCLhF)JcOM*aq09AH63Nu!pLT3)zB$9Mp@M#($lL3a%Rfu8wnZP#<EivTEznUV17Yg;K++JlHM?fG>f}VwT{xi<5gH$td!T#{5k4WxniZ^QPPH5^)!tDM!6%Q}vz}v<?6mHZ7RDupO3(<x5fTmtWS>1y+3|*H<hJ&ZVZj^rDDqKeWK=+c@96ko)vAl&T>?2d}g;@!MW1!u*Oo^C@TE_6u_XC|;$#&IM8Q~9{T}#FU8D32Hen5}az^X-2IOYAoRhcKdhWr6tT4@hSSavfQM;SEw*-Dml!O%?Ndfh&?tiG-#nb23i&6+kdY2Y!k(AN=~D5W=`$Q<{cjS4Y49vahg4fvb>U87uC*C<ziOH%Au-X#Tri2lHiq9n3IdGTmhDff(WA6h=6?AU$;#T@0jr$#vcsEA-!@dMqdg#;a2%j^zYCi?<q%-#MdH}3N~9!8>yEYIb!(&E5CrYGYajF=0XT(C;Zd+ehX?6>atC^-=dB5`E^O^~3DW%YOFT1t2U(jeA)?fnEs*HC6-1hz#SkkpN57gjZz#AU;SWJA3Wo7~cJzrPO9-BrZ)@}#7<UVMkd#|}Q*);7PzpT+1ifp$1YTcKDmw?<~i3O6#%Kuy5w!ZJ1J)gFkL18C+TRjxp9!K;<JQG*Mzjx>dKm#&;66-kXvibX%X#Agsm4EaOQ6ynMlJdEfj=44YnO)5(R6;kM6Og-R`CKNd}9>xY2sCd3s7f{o^)%L^i6&WoWB;-Lg37IK#H`l|iL_uAeYISo{lGLlbR99sw-fX21+E<{CGd7Bg-?_YU;Qn-#F*2Ai9^}@9%w_3}w>drXQ%mu1T;QLy@}NZd`(32il7W(jsU+jh$hRQ{!myygof0SADWJ-xe*vTX<T@-w8s>2v546IN2b@7|_D`8I!)P|Y2+~8lIzZ(A0jAm`)<`P6%>ampJK4ekV>FSqYp^mDt##R13!+@f`=P=AVXV+@p@=Z<J9u@q49>2vr{3BOrzbk%Q5z{Uh<uSLJ%|}$)%<zDg_{IDpzC@m5oUO?DVrP>n-d81k4D7*6$@;lSiYJ<wB|Rgz>doIvg7%Q>o1I#zv0LU9}8RSzy{9z&4-x(h!pTNl=)zr!tz|n273LnhX6s3Sza-jZc)JA<li%THa+$<V$8ZT6ioPlz#ZQV%f^~j-PIp>k&A}{jy+kQWM<CSJk;%WHvrC8z-GqQ9`!pHw0w(d?b1;V>Ni7f7*g5mNk8k<j(X7Y2REqPy1|(&sW=PKFQ=5m^^;rsg=5nWB%9)#B>-wVK-E;-dR7?J5hd-p8SI1T_0bOkwz&b0WnhCAT_#dkq8?*cpalhI@XcXW5BK*!{cUvU=lLLnS|I-aPJr3q3->bhh@ML@$OYg7RMXRCibnVMZ0I)y7v1!o{(Y>qa@=@dmEjf{2Atgf@A&~%@mK*0HOVHPJ5#;CK^11>I@v^u2@-toC%y_RUTEAjoeSs3t<<lnWQ4v-9H@;Bx|jK{8I%wq^IrGmftZK&wi3ZF`&=Iyu(;g_?Z10`K&}`XDKYJN9i8+SY!u;GX(0}j1HvV+sGz*W-+%KGCkkSR=J3ANPk;*9O_fy<5M)R6pQT~Bo5ED(?R=R?_~Lf_yw6x&I0;)@7*Y0GfS9Sx=|rj!Xr{2ULb8l;Q6{53mgj}>7>THA2bq(t4sc;`vKGT?tJ-|Wm$`NbG-;a<J+vartC3c8C^L7iiwp>^izr-j!^2qtfWOB|N<fN@a?wuYV_^UWF2hvtqGvqhg9=~{cRB9V5EaeGS;ep@{$kIY76e?%%X$sm2}zHM$>Fk(LZb`vo7>s<uyBe?K4QP=tR?P9q3!>vMNAPRHda_L6S;46aP&eG%(z#)`ztEM1wF}Y%)`Q>qDEh!(1gRBb)J}a<4m)PzkP>5?K%tvqtF=#m91h9ETj9s>v$}}rH`Ypiiw!nEVztiUJxt!JCJ`>{KjmSxzhM|<U;in*K}l{SFFEDMPmOk!sQ`%SNx+DRP54Iw1`6vDm?|ls{B8mJ8t_YSW%t7;wV?fdt6Vrf-6Vy8UwxmC>}TJx^gzuzeBJ42RHC)4BV(V0)7tBP^I-xJL8yV8UqIolY=b`Ne&s0uJolr6URiEGzMb`AT-|_y7HD74f<O%Bf=EeRoH1wF5RQxcy2r%ldw?vT0(b*4FRSm1~Nc>IGA9C#R{TZ6#bbbGaYqUuVrVTpsj(I?~WAHfT%@t*7zkun_H1S-{I3JM#cy`|B_L`5Kdl3w>6^m^zzH>A$O#H=y{3FkL>N0LXj3=lQ`=U{C<L+2g5JgDUu-XX-PX1#PbRy$bGadoPH+x(k1z0-i)3c?AX(`*&NoA8!G5(FZfN0Eq%sZPD;Ff(EG<2>?*_Fm3*!-j_C`(+f#((iCt!2pz|I0m{&hHV~1RGhvYjovtk0{*6p_6TpQ0(Zq~u1D<7{JP!NJjfx44wTzp*~RvO|Fq7v!@GAzGGv{@o>iu2F;5TFP4^x?}QYTRI5LZ5F5x@IJ7X$eo#=Zg~j+yc-MhB`401%3HTEi8Uy*io+e98ScD5lVKlHDuyK#8tm;f))`D-YlH(;mPS>={JMhMu3}8&f6^t>{<RB?$ot@x!>@LZn3P;49aP-=v1dq`=9=w&L1uThoEZG=~pm7FTw1%FA!%#j-*{En+U{T_#E7D_y!EtUgr7*y5IQPgU&NHQSO+H+(q`wLQ;LS0*~Ty*FjGC>+IME`CH*^VF>c}ggkrK6^sxAAv`09y6YhZHp8~O8|4=h1bs|pFEhIin}?N}f5U`jM(NjKDr6P93m_Y6`mG8Ehcy{g%r1S<R-^-Q;XI2hu#+W8y~917A(uwQt+-F@^?df>Qz@*xf&Du|PNbQy_#-sCxQQh;JacKp^5@zI3N*2W6~n(hkpRtVX+}#3{3Du8eCG|-0(0mr2t9=a?z0$qIF;~$n6Y0OtZ{LE*W{@6?%lJ-^tx!y`TP<LY2EFKr`@3{7ox2;T^+6;379L+jq7s}7Xw*QRZxDqX=i(Cqa(u%79b1^m-_b9qdN`=0FWlw8NoT_auCO=RS_>6LN$GFgqk3Y0;ztA)_ao1RRHVtIJUss+dEiq>I0_8{;ULVcV;{?D<z*TA}n!)vLGm08+!v*Co+>;{H7R9N_bHF3xBJE#Hcemv^?=VASafUi+XWzeWF<scF<mlM)r}PMOIHrOflzirfajDm=?<{`jkB%z#O_dR|O1ZaQz+#r4iVzUpbH2yU#yriv40z&XG!-wBxoQ@|{~<22_hO^e#MKB@;oP5u_NS<y7#y1z~;NRCi(V>gOdMib^v%r1)Xf2hY+=4FSP#=KUsp4)2oHHF+DJ(hFOQsXJ6d=nwkgEgKkb4B=YVI&is*jH}dinp7|FN@-p+sc>+if;wK}IOrb5f%bh}L0P8pKTN`&A{6=xUt+UUp-8eAP4tshjJA*iXW5j{nDc(qFqc3f<I+vKR_K>Tz)?2;(F`~(!_*M&N}IT=QL}G$zwqY1mz!oEZMy7ey0OAsH=fJ_d&ueM*clbTWbcG*HIg(Z?lZVG7he9XWNSvf26L_V(>%Ll|IjgJMT*mDbGQ3CQ~!z*27&Gpm;=@(TlQ^I3=goK0~4I2JHzF9kg=<pcr_(917`E*d-_2AG}zuH#)j}=KLnh5QgF>;>kcyx&tzIVy<tnaBLi*E>q+jzpXt7v<|C0LHyTu)5KO>#yz=V3s%*~8CMx<fc9>yJl<7u18nu*XibiNaz^y=z%yK!NpBTm9_M>ua)Q^g{BVX3{x3DwgBrS+a1pok?JfBEwfLa^mw@a>3^s(70r<cBu`PeiK7s&dBf(LJFx^#Hr9(A$dn>MbUePy!iEU#Q`oBJR#w9R+ftg`}On5K~GUH(VcQZU?p_gT0OG@5M-SpCqaLHrH`<B_7}^WnBFAp~k>!{h!*R!u!?-t&G*ejlO9I=8Q4)|L?CG%UR5t6_V_v`3)75`u%$ODbA?EJ0SjoCWaHvEH*%(bGpcTcs{kft5@CXFbLV9)rtV#qS^Hy_?Cs9B821RcfVd>SF9e*a?G<kxh)oeS{k~N86nuz5rfug_lWImiYSdLyGqjQ9B3N{5|xGk%k_9D%<3+L@}&bd@yjJ2;h>K`=!w%xf86AG>EhK8xJOOfUp$*HD>P}{7j9E%}P;>ZSNOY9meQjfY;v8s2F)FWAj^tW6ynM$@LNi?$2!N*`%GFI9bN`3aG#W6Ka{;D7KsG2#*D#mq~FsY1)S7Rf*Fn>v5IO!sEVMBzuhBU$Ywt!s&}uz3>WV2y;QT86h#ifVXF3dQJgJyBCqGFeCvI(T7QpLb*C#dYAq&N`(RRI7s`;7x6}V7eJS?xoF3%o&)$D3nb<z1kDoCM?mC*j`smj6-(QHQrH->U(z0OGR_!*W~CtFO4#<fq$COdIGdD@7U`*HkV&C+uzx%)EkkmGBawBs^LrAZgrgKSgq&&q+Yp%*U)7|<c$319&eGoQ*^_VKH~W}rnS#Wb{zeikNp1tbixsHY8HGcoLZqBnyPYO=+G1>S_T1PEq9vykm9OQN*Bi^Xndyosl|7#)OoVZ`<dZVWmI8<Yz@8F_2aIUzpn1d2f-aZ$%c~8%0=Klo9U#UEzdJBLa}e{0#45r#p~$r^4if5K;JM60cg<%30rGUG+Z%|#v?cZ?c&+r|M7v#1<`;b)<&>aM--5o?VAxKDOTAj$_p1Zxr<ZbY>4oj|I&m)W>6HV7e*a#@J3~1=EDx;v7J#_&=-25QZe(+LdDmOqu}~CmYKsaC!(40YvLnf>^jJbpTu}<y&198?z0#vLpr~(W{ppZa<*RE9fyI#*HXN;m4Z^G+TF{rr0ibjig6;M_j#LTq-Vhk87u_L|@>`6-9SMgJ4~H}`C>CQGTOy7a>-4LCQAR?!kCFTcy0pv1YfmZ`*e;ebYQqYtwUa2BAE>9(Y0*|$q{FH;!`Y_hhom8!^$T=!?)vjwp6mtcXU7&6(oA`~jUsEz(qjfxFhNjw(7zd_G0Vva<gPcR4su&#Ir~$atLxdhCX-JOyXci+zckeXI9Y0=?>xX34+a>yKAKJdk=(SzAR(p{_!(ZgE$%8rqbqpEZ(${tOfb6%%eDB5`Wy=ZCwKXiC0vOKy;vd}e~k8Hk!1L5MYb&Y#qenUn=ly6ce{&X{q=5rz467D!T{X9;cLwNjm38qLD4Th$s;V^;-;0C3yJ3S{=y&ymjh6zuu+Q`t|5^er3K7UM98f){t&|FDLgY-Q00Pa`3jSwxq(sSfM+u`#GgH|1T-?#74Z@7M3SS5<0uk~s~o@=qh8j;Iaa#z?R?%X#Lg%I^jE;O&EZPi$xRVv`Hx4%IfpZkO|qeUrIMCug#=uHb~^W}ROIQj0_bH0_gJ(coOVE{cF>0U#xAKR@nk=4`p#X-`fzc%H|_E~vwY<58dbGLD-<+%X?G2bkb6&Puyh3lQUYb^sHSk3E;-!kaKcGCVYTmU<MMZ7P6z_Z2bz60PFOx--zm-4RBHC_N|W`K{YTCZiLp>1Ttg7REPvoESXJ=k{<zk7<N#8noy6##8X(7zx_r`%Q<|L`%Ji(BBqKTXy?Cw%S2AJefjc5B0zrdJu@Um1)7VyLf}=!OAs#J2nX~~RM`dXOmG4h|td#v(v;S;?wES@|QlcDbQ47j{|4IA>pWIw^lAvs#SN=B`u`?wf521pFgyn_*?|8a{lR@(V%P&2DM=<Xps-S$pAaopmIza)-JR4fanw4+Hc9Lj=+WC(v@Gc9&_7&kr^w6hS8JO8|>B$E=7tH_mZta(HcMIrA@v%#d<#j7?GJr2J#oL#qJ6z&lYZrg_Q<?ReS9(`H4kAEA-^jSW5Tz7Au0sh5fcWI>IMG{>1V7BF^=EO>GK?pfW70h@KAJnw`c3^%6G5%O`A=z>sol~IiM<5$X$KFWd_!YNnt&}4wmpCma*`oq(VJdmL<P0w+EEDv6H<1LM}jdGEm}z+K;l$zaC2j$Qwtj-k*N9=F28|)puR|&;RGNw`~As6gfH$s^wq&-O5ZozurqdFSbv*^kC@?bFUXYY)O+%b(_7LqTH}krLmw6uD2;$aw=V4u9^rTEf@Y!`LK-B2z~H{l<P9a2c=4-a(e#%u0(q^5pusKu@(*n4o()#aE36ns!OEDO%Vx(IVWI{6Phn^^QfL&N5CcAMuo-Gw;v}<z315u2%5HLTF}e5#F*&kLZrejzH>;xWRba;--wEN<Rc{)MV~_9{-*|C>CS%|9TLq}WA#kipYxQw#D9QOL%0Eq9N2#7^B32G<z9cqqwChM|F7OnycfPC>aUJ`KUqsu1{-f8d*i3qiyHg%8Mk;SR`W^a|6<a?*%)isabB#)gSQKPa<cI6*JOf#~HIdDVvB?{POq6}|e~9l?d~{*L!F10%qdnt*N-@_$+t)_@r6V@6`oz1$<#ye=V0n1Y(VU4S(R;+%?WwL6$rvHDN7B|OxRG2RIdNhi#nxI)#Z~Yr;2zf4V{oZm(Kf7q3TS=^UZ00BaMpLL&_dQ5`XP2}Ffdm8`Fh>J--Gx3b3#%La}#OR_JiDb^kzNI=Jvr2q9?*S*vjS;0j2NyhPj|3*6i3=h7yYtrwEJmi1>f}@c@_DITC}Z0t9wOg~t$hCK3iS9q9bOOI-nj3$L$aNER1~dpr#6@<q6uy1*J~X1N6x%M}1E*)kP}p;#1{KhGhnun-%ssc_;72y@+pU&$6vLPK&|(a!<0UZ(2xOc4T~x;_#H#RY-6`4fQG!|y@4=BuGU=&L*6IB*ON8o-~uQR+`kH!H?>C|3qwAK|+11+G~6;3P|AOJJj;O7zIerU<D!=%K%jKYL8y`zz87;Zym{YqJ6yrl^=sm69K=DQIE+5;SvIx-NX4wdPkdg2s$Mn(!#z*UZ64#r^Iz{45^!<0`e)8PaQx5F?FFd>3jr4=!RABy_gfhiJ;6q5*BIEFa7+kg3_#HgdXwe9Z-~Zp2>JJa&Q{TBvyv?vQMpB>{&}?(IAXus@fxn!Xq<36j!2Kf0GK7z$${4hF%8MwL!~O_CnHpvuyZKWY>NYI7%MHjIF!nCAsSG}P^=Bz--c;^19gzh!~%B*S;V<<Og_Jg+LH`cWkNH4^fwJG-Tj7YwXmMj@u;LqeeeDfUN6?}+_(Mj?|ncW>g&;Grcy;1Y5tP$rEIHx+qW3XZ<i5;L6zM~0Yzne(Zq>a57MAbz3s2pk1=ob!3>sYF<fD5`1bDY}45g-NOLw}_|LTB#@H(%M3nMO7ZLH3jwQ<K&#xN_aKzqAMxd!!SnB#1yUa9fyGB9z9WIDPVohcKt}>Z$izGP$whQY-E+=0~GfzIJ|d61U1T6wUd?+E#NK*SajFx@<kB&9wH<?LbgDwtf^4Bd<|Z6;TZG`HB2*PtYE=3+dKeanos}mUAVDQ;wXk3yWpP(MUDLH-MD<df(%_V3eSs~Glik|ZStN~rPM-m(3!;~`#E?-Sh57YzYHQpnHK>>DcEBFwiNm`^^gdML7Ao)uxXHQgUJBB#}7NnlpJ%We;$SkfDf&$Huw=F-x3!M9{{9~{K?BuO_Bu*%@SNF50>Yl=WkF&oCIcP++_i|o-Snn<uiaP3W!`<urAtrywUbCnN!GnAgRMrwu&gnpjpTGqbf=ttUnY8IzmEKjjK7q@F!z}LWmY5;J68udLq1Ljw0eY9NCGy!6}I0VQZxt?f3FY5^52WoC^7I)u!t-5HT*J<lF-@;(U8bA(u`dOMtmVX<LBxt9_rcDKv^r3T9e3A3bPSZ(?dBy{!>Iz&}q-MX3T<oVoVTW*PN9lTI4mnxF|f^Jn9|jnl%{nJ9y$@^(6>xcD6nDOFC04AZRDVL(t{e^Nud;V$GQ84sUIG1ew2A!hlkV3CwsQ2g=CSAn?1KGpM3Hid)(^bnvl_%KB~O~HD<l@=TsZdJAMhQkxQ#nIj69Pezcu;ps07c#Aw;!~OX=^a#ybk^r})T+7I&@bcl*FrBjDuIW<Tj@#_#bQu`a^4^+@&ewK-pgjJE1);N?G8k0?N4bI!UJ4{SCtFrMurjsMt}s#@l-rksnTb`HQ6Uep=?JhCG?=Z#f%eT_Z<ztRas{k80GwiH@+Ton2tGW&yf+9n)INzM_o-{2cu}Ntr@k`<6X(W4CD1HE3k|zE{ST!J(3j_!7pe26bk4jJJ*nQG7aRp8v|ts6}>{gKSq8!>Tu5_z}GSX&KN|9mFmft$;zm@;Kt<=VI^XPZz9nUzf5<-iV}}Rxxt1t>op_Od!Lu}ULZPy2C6A#;6>LYmJ|+Qz<d-XWeEXQL-&g{WO=NFSnmp?P$0>3QIvhwkAx9DrKh86NR8*uHx~D)WnE@UXEkY#>@4==VONxz{9fx0C9WWC3BXAV@v^(whH)H<=sxsJTjWq=+sFMJi6E6j^bN(t<{8V<paPwIgBzknA2;CBEB_5&CIGu$b@_(CH4Igc8ynjMe98U0eHgGXN>)`x!a^_|sOPr!4GjwA0OlNy&|)4Kj-ahx6@?>+58;Tpl|30ie^s|6+005bIYmZdlaqT)5YjbWDzP5oKhNgKFcCR9;JFr}dXt03@PxwS@#gaH2PM)fG{_T^Lb^9S1RpQ8bBl%jKUU4#vOExn62mz2if^NikZlU*M(d~Z-+N3E-_j0fEtOn@T|ylqbtVcL;TQzSC*Cf(Bp~Wp{6>V1-&k29+8ph|DYXA80t(AwrQh)nNt2$!3E!Xtmd~1+rHa;{xAVWMWm7~4%)_YR>C#iPdM~|(M2Dt`MK_P$r<-D1a^KXAn8D}^n#y8Fx|2%2_xufCJCJ<wJF9F`(A~}=3?D?7!7Id>t7D$=M<EheNIs>-H<%4RZxZ<o0W#eKZOefv=4*2rGA6AUan58zqO4Y3k>26EeXjAhM-Pd7Q<r{VD*RXWvo?+nc_vcfRjxus;gQMhuuv;0ApdxK(Dj$6ZD$r_f$>zu%h&F1OB^Jm%h4=ygE8gZ+pGQ$Fh1Dm{q3=kwO`eA9gu3OScQU7Ju-E!6II4d7F@}b(VAM-cB2JcWQ9udfbU#TxixrO!L6iDdq5T{fZb&jHOmz-+Z~_J#jQbB4(%D@w6Ag3JA=0n#jeRkf2NVVOB^T?;Dylb0)u+D6XtH&(-I=|i?5VHCvJ~mm%($7^Dvo5>&fE>e^M|@g=J?Yp}NwKC3X;?j-@FhKCp6!+KqYQP-$hM>>|o1hyHf+%|q;&2Q7PtEJ)SK`xqWVCxsq?r`6|V(BASG6dxpn^p-)4fx*eJT7$DO;q0bXsAcPW9}8v3t^I$u_f-Z5?`jEjCySs35x^xaCdVm9@&l~J5tmkiy&Cf^b8E&7v|U$|ZY3pGt1gmf-MwFt2lH@oXOhQi%gPM^4^~UwQ=hc@QsK`Sp0o>YwQx*BpDoNyMGqe|HQZg7DWdmDWYX=r^f_7e3kmT>4kgy9IhF=@SA_zN0c^*agT+}Y541Apn63&$Lo38B8Yy)v77n6|zh=~1r9f7@ZX4w!-Gm>u=Rj;ne7-8y;<kC#F@$o1U7s^IE39<M_Izug+O)E{Y3l|8U|^jbeU)9;Mt&Jnp|eRBQ?rQ@fv`Re0P`HJ)GZr&(Pn0OQTU)j&YYLD2}5u^eT@&gV)&a9?mu!{QH}EqpNh@m9NUVOa}gbEs`efrjcO^`08sMGM2y$dwH-Z|YF)a&3xV3i4GAtNk}giARo^t_4BO3fwe@t`mxh657eyma^aou}Cat4HDoJLHDKWt#jq75@1LFr^Zv`n~%eX}Fsh}_w66Kfec~)k6fD$2l)?X_26;|6IQ#`-#uwy&)csa=qJB((m0<FjtUA1UYKwpdX>*Wk{_IQ9qwnN{ps~v?hT51HM!zp$Mb_1`BIh;}Ig$T{8JtLv0vcS=L9T?No-cp{FVNCVEB1wEkV@eu@_3P!We5ynZ)AGH!_~%*bR&uHok+{@EDS5_Xt3I(%$Ym^5o2&WjiuhmQhcS}*uTCJ7Y#eeWBX<Fu3*`M^v@kQ374AVC%-@cYNx_cn6dLboXS)n9gHPOXafu-YRf|vY1NAMj-S=`1DS$EKk>6w|wxDrwxeRr0rThb#e=w1`;ivNry&XyEN98ojYcK>1=)|fml_8$-U@+Q9+m-h<l7^&hw!U{GQLA*HC6h?9J368cd&W-8aK@D5_iFherowY3(*pqe|2aoQJ0Gj(|5<=IQ@^8R!b3M2QDXfY>a<ynAxxAn)g7A$hRUa<5W_(PY}{sSiK(D7Wf)!hCeGtGz6mAGfG*hOoVU@|l&u8ZIwRN4F?3aUb6A=^bDW#wvsH=)*?`4wjnm%txtFuND?>od?;lH;HN(DZ*E6s6Od|!)$*G_CeP?x9dw$0>%?Z|PQ)JfjE^iIzSq#6tOdSo38$X^NqyA=nI=lhi7kuscOixoAz)NL1|8kaCvHakb;2!Im&F<zx;eeHV-t8_k`)l_H^X&YX4NxPqrzNGBB|3z+inL_gp=kIY)(gV%U%t0C)e+O51diasQ2x?+w(8rD738l=Z3OaQzF;N+kL)gE25jW;kf7zU&A5%<yTX7obfI&{6Il{2{j6_A^<7L6M<qYnSSntt#h?x-l%M-Cdr1*D-iETTGcHt#xKatDb(QF)zsh2k^kCB$eZwyltbl|nK8<7%VPNv=eXGIAD&iQdq~JfZ0JlIrHoWmh-Bu2;nDle!F$U=5a?R$h#)R+)hM*Ax9pa-O`z&eL=pl$dR^Z-X=NMd>?tIt|OWE!El&iL%cQ$Y4#sF({-&rd9WtOc5-53B$^P4hvO=v$y4&u8acNQtD*)r7w4iDKUO;MAhfb_FpRLNz}`gy6r=*(aN*4il=jo!ZPK7u;JpfPcN;TqT3Twq|eN+`2jDC857@H7r;76#IF?tlUw>Tf%hYhA5(EOj@!*(0`z`mN6S+m)v%=4@&H3{z}sJO&IZ-*ZNyQRbEVU^dSSN{(N#<Kd|VHxG1hsO%gF>{d?WOIggzWomy_hJlmGKTLrwx0)3UJ3Coq5Am>8L_pi;JM(gDhy|u%7!OEXoXN3ZT1JLAgdQvN&s}_C=#>}guoQigvU|bj%4vj5p^gT)bBd%!z@xc@-U<{`q+<h`F4M8XW?o4+o&2Zv4{`dlX6FQe5pW(fPzNTMSrCzE7Y2gh92Ey^n9&5`S7lDye6h7tXOl=OGZ!e($DKayT;*O^OQiPOg`!J57nAN%4&p`J6O-uTyVF0<bJ}OfI`8tUC=luZftEGb*d2A=Z#*|3prts1H)vn<d;V)VaiTH;F*c__wk+{ORO6Hu<T8~_v}X?Kjp2aAhmSsm-%Jq-I!MvUH5bV%65~Y!O5s99%|(PwiT^;`IOI@?iILFp6)C_sk#B<lE93CQu+*k;=-rxF(5rotOHkDpf_PYQaiHH5aaBbZv0_RdI`yWTfb}yW3B5xW!U>GS*+ax*<2L3h1Px8i6M$fxSqL&(K}0(AAo1)q2sNwkYG7x~gFxrKu$n#~EBAhaRT=|tH^|pHjEjV$iqSAYmc?mh7|!%!pm%2#*7K-|Y9RV)_i3+a90-aPVodGHw8w-GYu|#(IUA38q<??Y@;t;Z!qYtK8^`_nc$yzUxa$L<PX9XTa5Tebuig<7o*@j|hjFaq6VkKAoqIR1sZL`9Oe55Sz<|FvYUqmXWH>3phMFM}KH-iX#MeH;FOrOF>ME*^<6mXJ6S?4Ug4#--4D{PlmiZg0DcC%&M3sI}U_N2X5Z(S{{5Me11&rv81g?A^a_vkp<pz!#qJx%5SdER?H>+_wj>Cheq8MSXPb0r&#&IilzOBF-)Mv^@xka!KJx{!XOrX6~aDnT<IL&8rk^1_UJLEH6{4%)a%GWe}>*ZzV4YczJPN!-n3kWs`B$sxEJ9^kRvsqp|a7uT=IMC+AXeIbjIb6DelvbWW>l;enXA+{K_yI$@mcZZh6Rna9Tsnd9``E6r3F}Ct^~{H$K@iWP>qv6Q5Uf9wBxR<F*P^RcY5L2Z268V*>znGfWozV-`8OJ~eLAMd!KL>94FEku7q1FLWK<hD{X)fYQ{vSsfv1-^XsRFz4!aMaQPTXm@T1w%=z4++FCYyXqKxPIE7p#O5EEA8a51ON2G(^eoh}vmLFo~5np<b#_^dqvG$DZ2L}bG5gXPnQ^`#6OPNQ>01LYj<1+mva^aV^cTc}F53np`^2^jC|C&dW~@8QWj1IVNE4;vf0ONi*Lg={vkohI3W4gsRhs?81}q>|R&0R<m19zO}ERu3Jx5DZA2qckE2UVg722!wrcVX$xcsGJTWc1KoI@xbz4IOiLHE~S)Gyfwa>tsla!&Ef|vSspd>y3Sk3c!k#iGnL5ZUu&EoppocZI5pPwrvykxjfz*1_)!4hBHApP7(nw8yl!=J>KLsINT1AlC0O@%pe*LMT)=y!7x424kG`otUv6TzY78pIdu<uhL$~AW(amSJfq;c{y@*>!yMx?iH@>4#{eHV=VQF1We6obQTd-1wf)7nVqHYI)*RBXa9wBqXJ`3_hvhNQu*+0>=J}Bb-;84zopFczH^12hHBcHYgMK%9DMEOgCo+@^t#rZ!hz1OmGSSSKh-T<Yq3<ZCz^_DO_;#WFv@UoStrrr~or+0W+eo{SxC#W}k3BV%HK&!3dgCD{JwA9+{6Oo|Sbs<)z6%#!g_J~aEE14`Zh{AHnq<UZy7Bc+{c9Q5K@o2xcQ%cUo*6YzMZm728kp4_$0$HO1aQ&HFS$GBf{lN;5beULG<z>W0QY&sxNF+Z8&0h4sHutb$^uFp1CeEfZlKP)?g{tVM4FJ3td3TR`ju3w*{Xur;`rb!980d^>(v!nx$OXb?@;68#dQTHp<atk991u7YQWc1(Np~$==M)<&QM<iu1|I{Hibj{khK5S~lINPdwogY6QE#rYjC|V9)s8=N0oWqn!T=1$L930(&VN(-LWdN&JMTb_X~P3wTn3p%osy8kH!F$)x8E}oPI&=L2^dG>3r>S>ADd7zSKo@PG?RAyliA1wGPSbCpoW3{5yAo_*iQRcYEP&*1RuW}X%#BV+uH1xG2^mtG|yvD*YlMhaf-a~(Q(Rbsm|tXc%dk`Yw=)NHScUJ#fkwEI)2BdmEEATyDr@;3hf@>3tAlm(THg&<P(PX+@utT&1yyribgj)JAV@EU!v5pt;IQrz2|6JeA|Iw>b@sH(+M3E)5%#Cs>>XB6lfr^_K+U>;4Vdnf_^65a3O%3(OdA8kA({J*{=0)q6<CYpSeu*cs6H*m-Tcy2vRVm7!tv_sKQ>-9Nb1M>(P1F2p8%{C#ecJfmt@YIO)9R48#TmNUCgKb6DG=B%utlV$id?-OikAaal+Iep~N<7)Jk%d9#a(ur4K5{J=z1M&bSx#B~MGT)z$rtb9b?0veuWFT|y3;><<R%UojDNIRL>UPSbQpZ#*-z1#^Bt+WA_D!9Gk@d-Jd^<76L@9w9nOf)NwTe>#NAS&ngR2pV@$Ckow5xDLvb{lw*t0A`c!WRDsP-;3zXkfM+mndZr2UfLldBF(X&8f%%DEcP{1tH9aJ~|D$(VJ`%Nf8NzVFtV5k%7OE&4gPu$8ex$@TO%jWs{p%FRIOiDRYb>n9}MIUM1*0Om!}2p`Qaym;ZzOg!cPQ4077xu2-zbv|d@^8rv3!dUDq@`Sq8V;;IO!Q993qu5E}EHbi0CmhJelDY;&RnOEgli%0R+!-isxz*7^(JvO+>VZYv<!?{IrG8fQMWQz5C9dD7$k#*Ldte!cuMlMY?VqYf)!u7%wm&=xCdH=sJr+hW>EPK;Y4Jup9lg}ipdff|wcr~@aWvsq_cf&{oT+Szj9crQp_?6-4qwbT_nq>(J7n#_J6+XBg{rHI#G6Qf8tEpfGYDb3clujq|BG`n=FE=kJ?jmXR(Za07Y;2j-<N#a4X$UO)YUqdsB#nIBbt5w!WP$>a@hq|zgrMmna}F6Xxp2meD2REyA0RUJ7dmt<9BLHo=0ILZ(tkTI{Q=I8PZ<&gKR;L#tTT9T^;H>CBA`Krkp7zr<ZAWsA;Pb2X1S6tigvlN+mb3iMhnx>&#|x6Ncw~FOHCH(6`!+gYVV6CeD8P%mTyAiC;rHetIwPDW;-&F!fufdLXLxIOrZjkbj-%KtjS6%t`4ggk57A!>T@3rznvy@KY~G-E8XY0MFm)IXey@p;$aR1O4vX9+Ji}T%4my&j@%)^JmC7O%%=3yagFdo1sPnINy-Ga&1UL;Xe0LMu*XiV1VB~alZX??gIDCJPnC@SEP;va1=wvAD$seYmfiSTzOC*frd%2^Y^LzYg>~P!R7~D;xUKaFIN@_hciqFKZCM5)0&)@?0!)dLv0xDP_Oqc4z-zgO$Cr1Kg^Q3@%G6jRv;P7~CxEC>bKMe7er1OUM%5m5Mc}B9ZppAzTViFpl{Jac9o&%xyA#kBoYZUZ7XU*+x@G^^N3kA+9cCN<#&w-DQEL-qkK6^h=CU6z!tY1IT~$gL*_N6wNm-;+fQECATO1Y9&BX#sqenmm9P(ANJ0Fx%vl!wy$T1Y@N#sI+ty*al6wV5@UZZ0<{;N1Z?2Fyb1Y-^Y{x5msebH>UtkDVXuD2+#?hsOkj|i4s@tczRDG`BLq*)A$kYtLR4wyUda1b|av|Rhci{GAt0Ob*A53ee3QW`1KXG^|N76ZoDU`&>pD$xt~wlGDqVCafJyqvDWA<!bn=Izezkji=c$^AcEbXpN;TE*dqmG=8V(SHoMn2~1iYg~&gj`(iuyjpa<R76Ck(7zzBj_D1%(=eGR$`wF+d%$0m)2<%bqe_xV#1XtKf<omHC3a=;^-gQw7?@gA8BGFQ@Kapljk1@KxPIG7qGzyaPo?(T$4Fh#BI83`J=&LYYv)KpDEN~gzK?kjdRoxi-J63S#SikKkJUI)Up%1BHVMw=;Eca?0L4@3B2N}!r)PYqT~P9Tb%8b>de9(ur<P;AS@FfYp^J*OR_8#X=~LZE`kJi>TgvrBHLtjL8iBm^fCe8?o2a)}^BAsaEPx$v$_=h*ii)o{R5J#C?s41^N^ruCDGPi$wtaq&eP5Ty+Tf&&ssWf}OkAuF)I9<Y7=V<zLlfZQj8q@w(p!`sP@)J=RVLcGOZ}r!i|?lDm#Kil-buicXd0!|_eL<v=#lQ}UZ+1!<63~;DTIydO9}g<*f}<Fzn_?X<^SxNRYnDNz#(9HVx-v&z!*3Vm~W88hzak|6dyW4{hyID3r2jtu^%50S=>zJLcPU88D3Ym%1E@Y1O}#k+5SDKSG=tYOd{N&>7lYK4oEhpB@Zu#2b+{q+Yo@;O#ioiP`8F{h&*<M1BK%>v(8r*6h#e^IQd+A66=$-In`_F!ERJ<B`OdEvEQdpC>DLlaK)1(=c{h2C>2vvU`wFs?`^8Tag#j00GeHt{LGUx5{GoybsKd(NTzPm4>?wF(n{=$mGRiXR%4kKYTH=3XE8f2{jZKH%Kt=G4iP4NM6#B+<c*>nC@5P`0Tg%|h&5}j&wb;g-5inXOgpnPfiME-$Z8DlW;~VXrq@07LkMKibVa&<1JND9k)5U7SPRc{j_J$iLB1wEu+EUFPg^LW_{tjm;18j;zZzMUO<+~WbMKcG*fy{pGTf2A(s}?uybaid7O47CJ!n=12m);Pgk1A-Zcy`ocVYYPM$Js8_tjh3JxtjzL;iYw%tw_1w=_;INz1*mOL)CwEo+PKat(cav=!>w9WM5h%Knh(kB1o%7(X%f1LU&CmKoLKj%aHR3kNfy-{pK@@!o@de#AtaMZS5)c4ysS)X4t`({ytenf_;3*MMzSl~D-;wt|{?3)p(7<gYkpCQ9{TRzM%Ket4Myx!duIt!_dTN6)XE)a34G7!c6})YQs4H17rS_k>_tAff3lJlqwZSPK`mrqx-3X4_vQ?FC5Hg2&us1`DfX_=$Xp`zs$L!BilEPKX3HAF>i{_##FVNq&=xs_W91=p*I}JSiwoxOcT$82KV06P#JZeO0mK^p88aJ?Rv<BmuI?u@vGoNT7>zSkG}n_mi3cvv3QaWly>;NKh0%3hM6I<&|l*KGKm!9+5Bmayf{Y%q~W6IYA=HHL5PrU1X%>r8`q1lLd_322>y2F`YP=;p*d_%)ex@q)zMOV#f8+#XiQ7Kl9FgeO$!BKDvKyWhyFCL#?5U+|7TkD^~0kB&{S}o7QW`520opv_&wFS&S2JL4<whK2-F{EAR5}s|&(Tzp!3PjX?K>Z_t4GpuMXRg`Xp8Ra_<&>Dz_oN=mSEFadR*H&eD2MUpIjj6HB^h}(~%;`eCTnP1K@^l9}bxiEFtA~V&`;3#k>L-rUqjv|qri-?ZVXree{cZ*Z5jLS9nXvKO1H-oR@R`gO?vRx2+!GI1mK{BkO5h6;S`QA}_pA5{b3~tEc^_Z|~sS(24w%sA>NCc6gjzNisw&zZ3W?4$bzyp~&ChPYVEP68Pe^~h#Oy!)Iu+SqoU%TTP>x_gm{So60DPiT>zC3ksjQ3S^qvo*$`ZN}lXGFKY$F7c$rLtO6jo->{Ty@p_+3cr1C0@z^&{SguKzaOnL}^mqenMTKoOp`>9R>`26c8THoQoiMNwxNv$=31NW>@r4du&}1Qk#8v<NL#lkpm|KHio_p@ES&M|DI?9>FTb!_ZAk!b`ZZ=1ZLb1MPWhn-4IzHy~$B1M}kbN0;LZ)?XesiRivTv41y$e_dK%%m(G0AV2H_Ff}i9u2<a?<aKokX3fl^0+L+lP@s861wg4LKq&dTr_TZnuof%oR%FwrDl`c6rxS&=T9J<;^$PwvOShzAs5<siMoUV=HE4E~9Q(!!uv3~@9=*@|@(NBei$EN1rR4L@i6R;iy;WjhLZ)2{tU0}U)fZc1K{8clna&VjulZn+2-7$nThi4{oBB?vbIQDK5CjP?Nk$?6J^0_}bqrSbKGk?srd;3{jy~v4Zf0h3!2V3CUEv-#>EPf5cXu9ix4+3ycM7ak60AkIZ;<Cwd?7V|gcgKNo=XakARp}%WmcS{WpCnN{7??H7?ZM7SM`0>s1fJ%P;(Y>I(Lb^OlPT#vY;FD<etJ2U!FefhtEOFpoza^#Z^mxC7eGF;W9#}x+3!xe31k>&jgkEWPEl(XXKW1A%vK>{P7o-aWC=_;P;b3+sOHQEqlVWfFZ5OFR<Xh@L5SR4jJb8?4OEngJ|3>@gsD<#s{L!Ks}%o9ieW<d%(z_izXSt~<f@3N?}UYf;T2yJ{~%L}{BJvWk{Tu1!Fp#aIRue9N%6sB8gE%87ca`D9&{-xgAI!QV#NUw0VxPH`j!-Db>^EWM}I8eg&N_r8?G2gTZSZ>cqy~{Tt{FA63QwP?B1I=VfrZ*!9X_K<*B82v|^!Hjwp!3b5#y8CE#YU`zI=$+9#$tRs(+6m(Iz-2e^9;jND28BdGp2aDttoa_0yVcGjIm%<*)gU<1`4_U2+;X$k<x%v2b|H32N^k_~B)boxA^K+YApmr}ZxYcB)Y%OZ+PtI|UgS;zxI!LziV*O`WO6c=6E4fD$yh^Au4zvg@KW1`k!ew1Nd9-8#|%;C_VgTpd-@0KoTo;T-0^p<tWW>X2lyIKuf(s-x<da}(P(mKx$5A|YVY-thq=+m}*L|k~J(NWH5aIc3=U+Vm=<DzsMp0nqu^Qr+O%U#7N#4_tjI^5Jd>VlN;%Xf;H!8Bk4|Mu2I*cHPJxFUw}8h!Jiz4QlNVe!Ex3-+`ep8ftG5g@42h~XZ>4=1nmVjH4dL^KY1{$B1SO2ni6n3x)rj2cRZg?4&fY8c1|8>T0)v2%4_2GBB#8FWA5_@AZK(HOr=iT*9eoghu`=jQo+E(y}*q3&wbuKImL|NG&>0y3_<!(SQ6>9h6idA(IsE}uLq*>UzY<B?gTWk9&s`-N;Nb_|3kQDP8>S5V2Mhh#>$;)Eb+oD3bXx4pwbaxXcF-~2y+zGQ~n07P}9m6Htmq8Zsx&JLN?Bsa(MQRN{I6bvR=E$1I9E~5i5B8k+tz9uyhBNl>7j?n~qC^Zz9tY9tqm{Ok$adLh}P(qH&D?2jlBtF~(b0%jeAYm;l`0W?_GW>|#?oF~sjos0j@L4Iw2A9ZCe$((Y=Q5+CXck$57<?JYeO{AdV$Ba6gbZLz9F|7)k$cd^xfQY?Gv#2(WSv;4;M^UsHnMTSqwTX)dq~Zrvx-`5sfdeBc^3K%P_)G<|9p3wQek9^bSSe3!kitoxS2RuY8+bPo;-Y;6dmKx3FPBSjspj}6Z~+|_dYJ>t7U{#r3k5(CKl3(0Idar9g3)k2oqxnN=+%gP4CM6msMI8f&2ryft5l^Ia;wc{X}TOr+UuZN|g$%^Brrj`MGUn?;<uEiaP1u(K8c#xa0D0FhN$bq!{^}@=j3%Vf(0gVW21q$P{uwM_}Kbga+h0)1hG_?5V3l*~!M85Ui4QY63>a@M-UQl`)V9eKbFY+D!GBP$gQLd6pS_5*2hB(f!?K>IiCW3n!jERRc83-OS_=G<Y^HqkdVqS1LQ8D~do4`VO;O466z8d`1XDX~1C+RP7+d`-kr^Sr}G?Fs_W42ufKYT+ePOP(*z=pIraf0k4>GZEYEv66{TT$WW^j6YdB{hy;C0A=u0%a!^XIaSNGZ@;Ev*9U)8I1GpykK?pqFM38Tat9un9jyJwF&JmAm09EEX;BgpHpS9h9*oH>5#%O>dMYK$;wgM^w7+oeC>C1R5n~K8a!LyhG9AX{VYf}9gxk*CeO3+ItiSUdFY+*BhA1GQEqtZks2>hh3{{UZ%3+(B7p_q=Yr8zKRIWr6Z+1GXzOqJWyE^UGYQZWPu0L);!(>YS5y)Zw==BG7=4cI2r)aR<k#06|p-}JA3(7ppcP0RW5$*L=ENi(D7CBf;`s=+v}XL~~HiwVFi$*%fH)>T}Q2aQ|R{;yuRL0m(5LY?UT6M*_D#C-gR#lZf!Ox7?Pf@-sH{s4GM_En|SV7%iWM8Xb8Fi>?1x*KC+Dn$KsWG^7*wmJQauxL6p{wlE56bw&T{s6Sv2_iOT&YaO`b71(c7!B*!=}bb47^<ph-UiHx{-|gI_OXYN;DV*4<dHBNK5vI(c~5SmX8I~5w<CLpW00M@IhdX+x71V|Vi}tvq9BS%M<5pG>!s|9nLdw1i$N!sh=ADOe*?huaZ08JJUG55`A!vd%J70l=cFF8K+JbH#~e}|UAYgP_zt5)c@fu+ZcuBsGXP(?jx3!(Hr;>*A`@V2(GiU=Bb-d=yb!wBt$NNNHgbJngvlGDq7C#9x{@}8_-RE^Ay8-uP^mB|pjrIG3W)?~U7kyx3Qc7r1qR@ONh{j=C7W(17O9WOeJYsFR$WXh$*7#41p&Zmv15!b8KmMQ^-qmp?`+xDgFqyKv?7%x#e86)RDIN3JsO@3`P{0oZa}v-`DDNPfWX5XJhHnp_HU1Njj(w1vlXGmR}0p9k4sDI6j2n+X6{8wsa<t+%(_$>Opux@j;17yYca$am__r4+6Qr{_OOUIWOc<6(MoOv)Pm3_=Vrj@&J<8bT#9E@R}xXP+&irpuVd0M7)b(-G}EPVej%WA#ILG^%K#&Ukr;HaO<RoMY2Bmt1{l?dfDm0>P1ppMO#*|x2~bkfV)F%V0JT!a2Wg?DgG4Q^>;)X~uhPE5914<Bbv_((oET{(AxfgfYfhq89Mg@w3i1qVtiq%3<F>>og2kFH&q%A<85J{uuv4<J#$^DV2@I>{@>XxSr$rA2+xv(}6pKd+%xJp8%_q;GGcFGV<Dm*fjk3ho;xppvpp$Ux-y}^T>F(X2O+Ugy#;N#O`H4yu#Tl3X&R(FZ?Ws^c2Gk*J{pXW7%|C0<KSp#V^2R6uc}NXxgm7O|uoSbE@KY_ak4~{@?!iA%0sm=$7oOReLzKc(0mo0Ea1OAd<w`l$5MQX*cR>O#GZpMk+43$6@V13aRJx@ahZKvipeR$hptHevHy{3|YWOK%ArK^dHs5n<>nQ<h1;@s^X9moHTPa&beU8$PI8Jt$ox6H@rwAB1nCrSOZ_o<_@e_dy&fKPKv`HjMa8lyaZ0)h`mN`X!!}Ng-dg*}$z0WgbV=6OmQChBmDsBiLp15=FC3x-hXf2mY$#`p_75cl^m2XOpUETgE@qvGR*oRM;CDZtvFQpUmIAq;og*_KNpI{6u0og;CZLK;cu=%v$2V#)=#Mg^>dee+=Q;Q{FP&L~Y+YWB!Do2|tr`S&{RV*T-afI|R$B_XH^&jfI@A*hZ{vhIQZZk5Rctot{BniJ?*jJ&>+s_y+6u`)w18J$*-z)iIn6B+d{Dy4;NGjU%35LJSEH;i38|_a3gIQZDz8U=fx(|0?E8wcA+r!iXR`F6Q-`vieSdaE;D$kz5rbGuY%JA?{6O#+vpeTld3hTqYP?RzXG!NGnlA!_<#Ki`x`{VGB9VujA$QKu3;MI?SRisWi1swhur|qhE8~dC*sC0iL+msCf*m<;mLYn8GOvHQ(1~wu(lZEK>>==zPwl+g~xF$#aW$f~c@pT^ti3B<m_sN=ui57?HcxsoQSGO<rk2G?7)0AU%CR0)3W3FR^(0HhU>o>mYhj_5{RV8Hk6-@4F9dKR;k{%flt4n`nM>CW}nWPVL<4Qnul|*mvtd-tjw%lBlY)X=Mf-D(S`Qxl?UWV;OI3)Do+p%*@bH@<Ls#iSCde!dN<VE}A7X$EEW;C9LA@RN0ARGvWAE~=HJaDe7uN@xVH_&SX79X&xpY!T{s5T0qq#`*q(L&k*RFH%N_@C8a2Ovu1NK)g-OF3fxFsgz9HWy4lvOhnwU6Br89Rr(D3x_>*1O}Q8b6kU+Zd0CU96R?5PhOXmm`T?*TaW)OR_8ey#knkz-ABO0yzUIB*p3XRUrXuFjYs5mgoDn2y$MWS--!_ASF2tXrRAe%?DcVTp;QYC9WiDEq^ikFjgVCv{zGfyCV9ga;3&np2rkWP+E0FkwR2)>5qGY^L#<#1AE85p^~QGJ_h4lmM^X%wa3)zK4YEIa+kKgbZu_=RW@I}C>6N6o;os1+ZhfM7|A`1ld0c>8nbW*7^q-{$T!K{!4=x1NePa|&wmp>CIxSmZ!u=Yd<YT#^(Dw(<19?Xv_4J2pTe&`V$1tv-yY8^{SBfh)0pCL;4Ej;JfW8l?!`9&egALa;aN_oWQ8~U1ooNLg?Z=+v9dTj`Tid@IFG#1@)(01CCb_1`5J4!<@|3U#?BI#ooM_kizQ^ALT}b`CS())rIyz&-BIdayc?I3@Sq>ELB+~y0R9PHkMD;_)K^<dU_mG~(5WkK)Qj#HfJphm36M9Ft@x64=$ocxQV;LAG{YDoG#6)3Q{vSqj3ATAA_0$cgfBO}YHzkj)XMGRrZWUs<0Ttyx@t(;W<X&@1Hj!Z7rq;2-ci@*OCC}OmW38B09y|O`odbSWd#qBg7v>&r4UBE{Li&Z^+?51pSRTWjh;Gmu__D-4?<gU}hAYv9#Rgdy79`shPEgV@s+6GEzkJ%(FiKicY(IIG7%GzmOeiBwfAYnMbdqi4Y-iQpH@6bZw1)Ma0LgZ}gIot(Cou)ti;oUqzuIh0^$=N@GIKTRt6uIa!*vdL@j^ao{}U9B8o|Ni&E?n5f;x$R3cL9HD*sy*iJ{qPi2AL<zQ>g+qiV!G{6_t?X}0xhL5#+1ZY*<xY+r<GwciXKb;K&iw}s+ABq`{;2vDm9p&GEoz>^k$vb0T07FUPlg^=X(J!ZtskYheM_*+w=RtVtVu2`aY%Naz%TcH!#b785I6vm2d`%Gx!VVQs{6qR5iOZx*MkT$7^$>d%R$w&#G4ygyfU6#Q_N?+C^)j|7@2+4!p4h6%Fox$d)=XV3-Zt!suLfoN+XSwjb5zx&zLY3pu=5t_^D{^O!IZdsR#XUdi6Zv}4ge6B{Z=Y?Qt!e~DDWK35Ud`*Ekjxq`i=QbZP}}$4%6Z`*IA8?8J=5T37X=n}0`4&_URm<(gQR(eTTw8CbP0>>8fLo?#%M<SAIzC3tWX%yq^GXuKA#=&5>teEqcM0DP(MR9Ut{BqIXsc&$Rp&YtaW1<J3c(rwnl?eT{bBLLL_94bLh<S)#o+km}xMNt}JVo_+2AJdlQG~Lq$LczlJ(;@d7(YHvtBs&0+j!;8!GmC17f^BS+WQuRC5rA-31B)<Fhri>?wzu<Lu(TP@)dZI^2XdD5w0e6QSv@-tvhS{m`7YZ?rgwlMN|bAllOm0S4PbCRDFy3Yyq9E~=W*cVI%(UTL>Lm!q{%E8R|1}wqzw6C(Ea3z=XT?qru%K8fkedZnk>Y*h9>E%;hK;u5=HU7Pb+j^7k!3t&5I4~EEv>N&Lz=>Vk4^JusX9Q6S&<l^g-W9{sSfo(v-pVPlB66Lewp#pYPe&m;@ZFnXO1959Aq|i!B%b@#1WLbH4^O4(__m>7feE`Q<Z5X+nkm$}kl~IdoC(%}xvs86+{jN2uXu$6k<T5UGuWOqh0|(jge)EQ{81!!k(9TiluH5D?U6Jvk#oR+EklH4u0)^8p}4uba5S2!+b%t=Y0~!OutqJITwgP5D|?GuW&1IslzlKDhk^lt0E7UA0G*7G2;tb)DcSFQbPWF}r8s-S^a>DmqGXa2qyIxvZ`2G0=4QU{N&cynlpt+G3^{7TvzGq;{?ZK+B0e8S<qLKN>%90o|KFB%H=nsbYu{0W?K-R0NH1#*f|npBTNb0@H~szHA0@l1N9lhDB#cIooq2UJ^UubmE}#cNlrEHhg=OZbIMZg}gBQQpFX=T#RF-A5<G5~RcIBq*6v%a2(g!A9H=C3F?fK}aAKmLt{@~igf1cDjxoz5o1f@l!l(GFUIRQ#y!{njNK%*(z9$r}XXt>V7i~qC+kz-r<dU|tZf1meBN;Br_D1}0N=3n89>V(;{;dj0lG;u=La|7-cloCA*4KUVW^iw_6)3m3P6c<FF=W*ZG92Zat!a+1uHv3VOd$NRJqN>elwF&xwg4gd!YE?#7ezx`=&2l-qJ3~9|rnIZg-}OMFxw6H<H&g1rZLTX{8cxTyi8^wYJ1gK|^vJ@vu7aB{c43U~XU_jrhRcVxGC}o}`dC%&3~mY!8pb#P%V0d>U+;pC%*gh9%CT4N-HXFmSXrLI0!{jbjAeN8YlUI9n#x2N^K0w8=<sFXYOztY8TAS^#zvJ@F&Zz-0-R2x{Wc#K-d#YlO<j<)9esmZIpXTh+Nn66+nS;rWn&NJhV$i`gOl!!Rl;`U*2tr`N}5xWJ`6{98IJR;l)H8Xb1(oLG(Z}V3FPr;JeXwhntitSavWfgQ#*TvEDa5X5+Y-Aj1VUEMfZ$-p;ykoYdSwb8da@rR(vAn<sU-2vjdAme4z81e#tz`BY$Wh{wPT651T^C#v`D-F+2bZwljMG-R;;V_rY*3**e{>R6$ljwaQFr9%wRZK-d#Ua$mpN=c!;rF{EeI_%Lp7xnV~HAbZy9f?9=oz3SOZ#K(K3H>h9PjC;}fNfiU-w{r^BW;cegdDYZjlL5(mTN%G`san-^j*>YN3Jd8W6+Vdh>b^97nDYKf(0oR>cM<(q<w&|_)o)B}r~3iZLmAVLNXsav04lEaWSS(QL>b-s1sG^KY*3Nd6TqpOdtBi<NPPnLN6)#oZGx|s{fiY2U$SsHr=4Z^p$}H=GEOOKpRqTPy$F`-B){6~dFxlOs)0P!9&X=A`7ag|JIrg0t9U4UW{o(^FOCpg3%H8;p0I0KG9(YGBh}8F=mYa3J;<J(bh~0LU|lmB00h=bIQZw9;F~u`mGK{tUS8$1Cnp8cE`P&^s8udPyaY=fZ>;M!p%(A2c&ZD`hb*GZaB}%jSoO&<^-!S~o{Sb&`^I2ZRp`n%$QVGosq~tO%_PSnPHlZZ8bmfC3jdg?_t_K}ImU2^fmvumb$wn~m+i$7DY36DwHxwiD--<YA`6Cyy0}#g`p~|tnyP}0eO*8rjsoRd4ZU$HY$(aL&)+#;0nJLWxnY4F7sFCBFC-Vn*_EU4_Aws@CB<!!n~sHgj~gWsu!A=*o_zqjR2@qM5cW-8lDQ*G7a-9Rh#>zMfl*qj+wX1}#a=PZI9xH~O+;G0KogvDJ{rKfEX_W`JLTp6C8h^Aa?ogJGL*#Zu4`xfq!QG_4=5O%?j#wbnrkeE)>*WU7P<+6o);bryOcEwe7&&Jl|G{G(hQm#(%?K`Js`cKc6h^|Z=@msd?2nEbDsz09Do<Mp9pcJ^`#GrDb+NDz*;L|6cFcwpwpoA(jh)yBm(U0Hwpz()LU_x%RJrj(<9tXSS}r3zUsyO1He@4bU>tk&w~moZ37xg8Sl~e3;NV#aK=#G@wVQkr2!h_%f|}ZzC}Yy#)D9oM0C7k7b{VS9Uhjjgi!#xO3L*I?POBHu6pxNl30SfT-t^%xW7eky44;XnLfMzLGj4u_hzSkB+Rr`j9uq-n+hr?3ieq`&|<_n0j*gA6hZR351c>;@MO~d%g)j;^he(Ij8bb7G8F>%=EQkS^vSGnhE3{fC%|!dyUC!fI9nYx8f<TmVftQ<rlD)4%*2uHCAU!9CE49+bk(LZ5X4tSp9gx!#rHw8c0|6jl;au)$J6=LQY>>0e1s}ZB6U#BiEmlmvU298tBQPpC4N5M^;U%aXY4f!m{W3HH2~a<8R#3{=ZI<pwd-)M`UcZuI?6uv%JiiPJ~cZxj>D|5lM8QSeB_|vUh~~ZR%vV%p|`LH#(dHnIH~%Ni)+gqAvtz{;^>j=Q+H&sX#rq!{VOj1tM)5rjOQJV|3qAa2YbLd8B<N&G`4^dUp=RuPoTTgf6tnsnKKNKERBkIqpT{*04GLFxm*hvYCbec!dAii_0bx`p8=GyH9+ot7&6G-26r8CR5(Mg(?`O4oUB#LxL{_Yz74V2)9k|QEu|9;cQW-D#A7*Zhk3~ayJt8A&a{w8&LdLndQzMLuqx+?Z?_wo1FyDIkXwUnV5hlwXv_A>r+YO>u5Mjfj|M8ec+TYG1b_0JkWmbZ7*D9OB8&Gf-vW`$r2Zp~;XOfXDz60-l3WWrB3@$wQFRCpCS*vEhfk6apCh0*gWZd3tAdMqiF*$n3SD%6(L2Op^nX$n33zE_8F3B#FuH6*xZ{wj7QobdA@Bvh(AvkwDOmtzo79;~AobQ>wG0%bEoqIzxYk;PY$J)NAA*P%pOeX{E7r~hvm3*g=L*|DOLGHdC)dhZ<-!UG4eUeRS_^#MhJTP<L0b4)0=Rh1(&9YOGPBA>t+zJP#ybH$dW$f9r-yl_n>m#8FwMLVcN$q2yK5<5gH3MGa$x9SQ21iO2S)KyrG<w?UQ#-vil=OaXp)mraMK;Rd%N6PobqQH5gSet6t-i1&FwF9(UB5RA$su+8xD?o>GRM!MtNra-Om_u)Qe-Fht#g#b`-Hw?HNqc3;W<hLwaW3w!YNtR|aDK@k;s~=^o8YjCAD4jVAOu5p8}D>$mS<%t@^XRJJba<}uz->FX&9lV`LUuY_ddpjEld*KL|cCG>>V#O6<14hL7M74Se3qT{`pg7y4-%nX4}ZVDv@q4yHz?PBCXdnt@yEOX5jG1P*<<FN`O7RE3_BS?^KjS97RSCXLoQ`f$c$%HvYHz$0|>WbAXYFK9xEwimI&VgXJgInQFJwXqSXqqh}#$cDJ*`SDMX|D=lE|;4DTb)rGKR2Z#y_xOy#b%^^#-V1v*Z0?y<-O{!&&ud@M*`cTJ_M<N_3Q|~F`)$~^X6_E%U<}p7L)6fPFfaCMbq6WI{SQ3?EM_@3|5??ua?aD=L^I^T5PDucleEJxFLnLfD72BrJFVbmFK*7K8<+`xss$$v%$$ShiY)R;Zdng6N5myRdL3dIL7$&5ZH*dGy8dJsgn(+tECfM+P5Y_R06#4+AAP8h-*!23jDM;&;|K=)!cxML7!TqA=%w-Lvz`QbF~RBVPfIQV(T94=9H0NB|pqNa2=wLx?5d+`lLQa%Z?~Z_MfagsF`MLn+e-C#@!g5@fv;Yt&qq?C%-SRo;g4r?Z;T?G(|7zf)Vk^d48w17GfM8W8qM^a{)JKW|0*nIoS`Ohx*AAZd=z-D*7o31=ag0S!s(xzo;Bh<WO3FWTK1T$tTZJ9Z%R$;$<>8vQB@-q|GT=6uv?1vOl~TdYTHd7PRY=`u_tZ(IM^JOX$$=4E!hK6b>uYfOYrI>^q)F8<f(U7V$2#)V<q1?_Jt>=JtEvOaZ=^baD{FMr+8#G2!tiXF?x6WY~^hb$4*(=F1-+OrxLHXHXtKacB_5aV^u;rFi$0#B0L={dK%c>AW{MGTI=SM1mt4g#T<R_sGF!CAx|;NR@YDloq1V$^yT@;5~Y72|9<N7s#}KWsq45;Zx4cmK6Viv+z+JWWF7uT4Mwtf(N?}QC3{6LtN}K@P(6`Hb6gtw$rrcCDNc@&Scckp~=*-9_79bsEHV^NJMx#H__Jw=yIotkots!U_>!wVxWIOR11PbYmFmK-0gRXK_~RE!d+GaaiSk7ViAjK6}m0cAy7o3=2xxI<u^irXevxfk<G_%djDGa9E703eU&5CLnvA=wz+39BSi9>qm2u`OKs*7$56AYr}yx|orrtk9kohHN|GX8uGGMDi=oTd11eQXGzSB@szzixzH`)&xySw;;7mC_b835b33qd%yJFZw;N@$_qppP2{ZA`}(SWAqBM8E%vx~Wb^H%&Sl5^_>=NF;(Tyn=wJKz1xedr$A%0<v+p?M&&Le+u*w$mI@C}4BUfkGjWrxAto=z~=`fK-}R<yo#qiX>@?mv1wuxglCV)yzO$KO?{%J&lTsu%KloVxy4=JKLU)N&2w(=urak9vuUVAp(QO32>8HZtYMBFl{_Y$%w~N0N~~P>jxX$-}b|-2{M@G=cTm<*<kGUGP5Sm7YkW6UW++I`wf>-j)B5uvteBih;&%r9$2Kk7V*O=s6wp}yJ&jw+t0br9p_+&S0d<id4eh#6n7>dQz%GIofv%X%tqDV{gXOzw@N**qT#Qi4yzQg>vWgCx`@={C(Z~Y4-VwoHOE^WJtnG=ej@!N={Uj+?IIhB-JYo<d0DQ1+A%=f4kNV>O7$i3tY*vK{)~{qZ*f53=fs)#>@ZB$Ha{NNbjb3dbHRa^k-a*UczyLXc!0cngGYubK$Bl$$5PNyZPrs0(f1q?Sm3il?>q*dx&bh{22G$7Qd$k=01h2cgn^Tb;Mnt7<)P*1Me-L!MSFT6B6}L5)RbGua(itIRZmT@Q&=v+_>Hrsq_xwtIeInFRmHU9IcL@c!ksD6eTDO7Je=6Fl<N?%j3@vsDMvQ2&897#5Mh_1H9a1;>SD<%1XZg@>Sodiz?)>(F{PvkoDSu{$|pvKyr~<4pC`Fo#(?Jp2oqFaCiqAdt3!XMy`SUS%vIn}vyBWFwt@bslDiufGEKs>2SibO9ity$xd)}Nk=P%Fzam!tFj_=}fS*S;{Q7ZI9$+5Cbggp+@Y`e&fUlfP014yzIutIM|M)NF5TyIFD7GmR9JwEf8T{nh<7)edKJ%&6JE>+%(tlAt`i@yjiXNtbWJbsRtQJ_iZ_0Y65VHc_Uq*wA<qp!n0{1R_MAw<!_%pGqtU?@Bi~YRFjjYS)LKr{<dUFebNJ%7S*!3~lO3(ChXL}uBePVr{0Hg|EFhF}2BBPm{dL>Q(UlT|r0#y}+mqOGcLaQedAIbeH<0E%wEeim7?~U-uf5J(-%_m(y2vVYbKlEQy#jNXuRmcRltKbRD2v+18WMFJPwP@yn*^m<Fw!Jz-5t&=U-(>B0qD_csZE*MDp614IRQa@~{(46^3aGz|$;n?pT_)yI%AR#FC3JoyjD-#PodOmza~2pBGxCkUv`TqQu_@P&G_y^RxDYSgn$U*eBUDLo`B<1J!WEsC$I@31UP0BU`fxQ^UJHhF@}401;OKT@85OMOV(V1`?0^&W(YdSyykxiWB0RW)|2m`$M+Ub==h_XyfY;p4yuJq_yqPfz`J@g*dB(jaA68GG@U56=6fKk*0K#|h{)C+Uyj-9XK?)FOraJbo>sNF~EAeoVppUx>f_#c&>}+b@_zD$t@S4=4_;Cn+_U*1F+yROFPOV)8#)Gzo1!s=}?hg|3rts{RkxEwy$oSt0nNz=jOgt&>AYcgCfls{)Ul^w6<nR(N#sqDLf{9ogRnMPd*gt2QgNsqzNV8aS$Tus@8MyaD{rShe%-GgFE-p6ku4TZ_;$ggTMdUCeZBM}^KRM7X)Ju@m85%g`W4mH2<vf*&U#ND3SuSc-3qsqW8GbH8@nqVtU83qUiqfc`RL}i4)#Lw~-``6(_zj1;TCgcfZh^g{5A`%;hkm)U3>AQ@ua`LCx3!=|Pk^yUbos2s{2y4Np07n*gVKvnA~w)Sgw059w8BAQ@9Nq#-MpNgrWb}jf+AwUjgzd}F|d%LwL(J_YMvG*2TKKtR?jit-$iWh#-R}0ey|5B9w#``-}(B}97up&FpBWdOuNE2WIO`wT`BuHA6h$xOh%&!vGz|Q&#*#*il-Z^zY49tsOUGSTn_xa3%x}XpJIq&g<X-zgtdO*id`$?xQHaK6!nGfKd4Ns*)N34Ek#2u*epF`OQ+|g#s7@gjmI67yFHZa1w?P@jO0%XPR{Sp@x-dz<xUxUOoHRIQQi5>X$A6UT*F1SHHXLAIHxAn8uU*-4#y?6KLW;Bv@=XLx07+XT&?x<GjS&Ls8bl`0Z12Ad#S|TQQsDlFG*7#bS>$Vei!!j8^?d{Qn%Uk7}n2i&Q!J4wXn6MXj4Dy#d@Z^`{^`xZ)|#m=DbY9Bgi^Ny%JS#&mBbK^!7yg(%p2@&2}wH@Q%et4wP!e7a}&(K-T0iC|YfG=@PV<q`P#{ZnhT+uvB<9KF6ejpvW>Jdq&2bF8V%Gi=&26V(Cd_q=bfEsAlVcLP~v-qT(jc$$?clD(<a#3$gsvlUr%feAS+1wTnauq(c*&D={D<t5c2p<Hpzs@#;ZH{WZAfkcWKLT>`lfTL)F_<+s<Z^Wc3A$=_Wlbci7fQned6%u7o){Bn+>1`SA@hN6uwe%?{~n+V<7t7LwMm{8S0MPO{t#d;U2RU~Wz$R9;?g!~2e1`wZ{hzm!wj&;mabH#t|pzh@QX2-6S*3aOY(FXAZH%wS*6pK+iycax+IYkIa7bkVTjmD>mfxtqB+@mJvX(190Ayhi3x4x^X<?PIl04`>-AVfBs5g_2780=3~@pQ3oI%v@@3R)1W0LB@2%7DCumG+`I8!{ihP*gq}*ls?Xj`fU#y$YV(DIN58KuQVT4uC!*$1>Y*t6i3?LfL_(+DK-8PB|Qhv_4Ol*7Ax5;fn45fRb2tbdTODiEm_u5%^#MWlqAK^E9m~D02|zrF9G`1nn_zl+C+Dh~cv+<@68^$T{J|h`<RQkOc+I1D6l}j-{h55VQ~nKPOKo6R9#0Ro>+cLxqotmEz3A@W4DF&-Z5}9Ke@krqng+uD^;YBZs1p8C_v+pubb_3gFyQ>m<_}tLc{xZ&WI)!p6;2YiM(Uvju%o?^%G%y+uqsPMLg=v(cA%hCmt4O+^)O9}m@&mtYL8KMlh$PQ<3^ows>kJRP0EE)O?+W1g#>wk=WgK)><2o0cCn&r^ab!YBs+3#lLAPZhlV7f4_|+s8>EZlnE}ydif$ofE*|1KaL@G$aa1w0B?}B{@_X5ur(g4xrtFP+jAsa}rxqCjI*f_d2m`p2)^i%Bw_S{VC)W^zut^9kBktBby4cz3zzlQS(L96W<bQc3QLRfV(yTRNN(xLD3+AuSu?#T#~07eUhiQ#b3Oy(LO)=2K4b0Bitp#$`MkWJU+NGD&ZFf2eu^rEF}N5TJpoP3Y^8uMbwxI(HI)`0~T~4W$0E7NdpN}aX*L+UUQwYmlOWjT;KLD^a8aXK;xH7-)R{PPnr|qE-@BSOMjFq-;9Fz-h=u2dK>{$$liyNp{yj}-K;jT=Z;;hWSZ4M;hQI9lG73zbz_XKYJ|mez<vrLqtHRow~i>biqk)+VT<(HiQc2q45Z7!eV>TNcck7CH68vcMv~0dD_qGJw?e<q|8fePN8rPb#+tY&EU^bfnqxYiUaG+2v}le5sJt38SUe;pD&)ZBXC*`$p@xZZ5ul&+yVZrofPSOCSbv)9gPV3)VW=|^EN6@>e1nDf<3h_t@18-q-ecF;-tRjlbMp<X5QvI9fP7O!VoBT-X<f-UI~KG|cnUIfpxhn(24Nu1oak9jA%ZcN;ewTi0az$1x58ucW<G`37qNxTL#UZ9%LeeCIJ0CICxfe=>0L>%Akm$v`GR{!UUS)%eD;j)ul^{ZYC5NtP*Zqa%#<rNb6k4C`6z15lfsHgFm-<vqay!Vj?}Qlp@`~Abm>uVKDNk@Ertp)L$QYiafLrJy%<bJNtwT(Vkpz6NskHHL82ZFHqZqsVsK^+Cy7;J{c~?ZM2|7+lYv2_r=Y<%nS{zH$qD9tN<1ag+KV)MHv^bdt>}C2Le+z}KbqA_Ab>REc;4wz2NLkl5vrjp!aS3sC$bjg!p(Q*>jkzmRmyA6G$7q~EU|kVudhhOPYDTrb`0k+$x5~c?t{x*)(w_OOoWGX;=3$$QRMIzf<Wmkq7KGbr-m`;l{)3gP?`L&BtIy<BS7F-7bjL10c39zZ)GD}<zgC5=}wA{oiX6kjR&~ZD%dp?Oid<c-S{oEYF?k1*7k&6-!HD~=~V@BWxFfO1tsnx7wv9fg2HX@6}m*CN*yv0*utQ+lT*m@WLH!I<?C16uxYMar=u$}jH^)oR)RpM^hYUD9{Nu<10k+0#vzH-(`qq;AgR=&`$kBS0qGE=n(@v9R*GEVmc&@1+b*H$jt8I|*pl=zOb@!9ym>O~NU<Q#0O}a7QcdbIC$D{QPI8FOA5l_l;^-A+aUZ+DZM+$!F6T`O{V0jWeZoMB>pE5TNJ;T|rv>esam)RUd=gn~Ezj1wC&*V0OQM`#^v*4j;0+Q+d<0<=Wlm3Dj5ND%?Q(thah7sf`*@%V$5`&P8hpOxC5j+HGgG1z=QgfO)0<`h`qGjFj4fIzPP9VFp72Jk=kP5<_~Ng}WW|{=7h$W37~k8;R*jWQ?$t@m5^+xN{#_w^BL>EGseHO8PR%1T1e2Vu@m(<FnhN%UW$W=>Grx*N`)n(GTU)^nIZ~UQxv<_AK@JNG<dM#KVI8_^8HSxxi46NcqFGL0-F=+S4{Qd#HJ35mWfdK$8+0v<RJ9poqymJ{X~IpS62I?4+p};{B@5>pnkEo@>4c0;E5**o0-FXC8~Q`eKPVn{gkt9cq;R%P*B&KV5h1F?D@12VJ}B=XQi?!3K+Z7nF26)#?^#TLmN+=!G;!!NMpR%xa0aTOc@&3PPhRkg;>*-Z8`gwC=9Tew--MMZjP5y~rKIx<Dr{cZx8mKT)RC=z;swkT<ROcYus9J=$IlVu24Ad&Bdthg6g+>eEN`8A;+nL_j*Nj<pojcqX=8=powT&w8!(oJo|{A6)I1DKuQ3*e-B3A1R`@tlt*Eeqsk7pXAN;CnP@E+mmy(L3OAww5VBh0eRT_a`;NW2ZY(2#Q78EUtzCm4<4*Tqyj5*z2s#!1OaV^oS$Kb!nhoT|0XLDV+!avBuxkmF3pQWaLL;LU3+xSqXtZru@4`#gxzZY9xnuf%3c3&Mnh%Ep?QUqz9FdFn0Mgb%UC{93>)6U=TQb=~vs)w2x={QZI{aOH02NuTs9X^s%;jU&Z8nD%?Z8tpNLt_-dKW6srn7zK-kxuAqs78c0ASDP@M;jP?v0($t;ueu{WQd!8O7M~MNjZCsjuUu<fgW>(jd~!j06vi1+r^}=)n}Ka#vdnnf<tGFG^TZ~oA5WtHF>B`Ym%uCUu=U12_5ZMCDY@7K{=+yKK|Pxmx<Br#Wk1|w7!mv;Jy`4?v*cz1ARGeCXZ}Y`Y|ck0CEVH68`IvVC{ZFOi+Toz)WYPy2>Qc+p<Jepk)q2OoEVpL`}R4A6ec@)aGfRrk$uhR=_j>xo(*pju%R3E)LvGPl%iJPq8v@)**Pqhzn0Bq6G#~i5DO8?Dn3qay}7|YZ-tuPy^pdrvM3F7S{oC&Hs<yDu%C039JvYQM#B6)$5hGbCxOUlTFBGK$^(yrY6%9kS-a0&*|CPy9zR@mcF(RemZFl4~A)g_{%@YYy>2dXxrknA^`sayZ}aUfSc<C5xWWyvWIC3465`H3p>)8Qgh5phCg7?jQph!+qQkpQ$9EW2gMQUjlnK9{To~_LIPW2U1JSac6nJpf^FfFJ*6rGrx8bRgR~?jS`G|IJ(PmLWj$p@4Y}D_W<rSkZ!48d(1N+@kU4~r(Q{xM5OfPE=mggnF>(y_p^v#<-g!LWuj-`S8VTf^i{ZP<Zc48vQqB|XNP_HS|K@b0k7=GlDw686EGD|#^bP12tWN?oA{a@}TK}XEc!dpqZVP--TQ1x)?@QY?V`dO&-;@Ahh|99$^*TBXo19tg(G%Vg@OP{cfTq?EAbX0~$Bx0sic(=!%Cf?n9mX^dnyKo+&+G^}9<oPMy5yYU^PwBqKuC6v^0Tu{Frvk)A4MW}+d8>Lv1W)Yt@BcM0*L{xfu$$LNEj3Odm9xift8+C1Hpx%5R`P?wI=x}Nu%kn`v^I-b6hQtKu4(03M`Rf)Qr*wZ6(n`8pKQsz#)Z_0PTs<Co?n}!xGrCSqkx<k^a(PL$xpgptbZ-IhofBWe@yzf%m(Z9c!WQy70ozV&ysYr^^K(95Q$yrN))n6qA5A6Y+eIDnHTx_5$Z#tN4mfGJ44Pe?4D<CRV^R#O)JamPorBRBAu<&;~&Ze^uEznr=me;?SrU*iN_7!2{EWU%|Qj=CR$ATzn{?5gFK{<N!vQnWgdb6v&GoG(5~@0{>dpt1c*;VeRyij{4A-Wr7$h0L!++hJ$8=bdv>|ijDn;V-K}e&2fJEoP5gv5EQdq8?gZ|e;6!A*p2WC3#|_o{YdurcV`Qa7**#nQ*Kci>CvW;LX4*kHL3c#;(zeD;i{k~fe<M0wLb&KQ|?t0;7B+<_GPpKzq&<eLvoVm&ruTpGLfO=`ezr+)G{GbVT_>9?uS3#o1ZF<2l}mm%4KcG?q;njYMXC}jpU`@jFf=XJ=hqN;Fr3b1|*3@0YiK|Yneg$%!|P-rpyesIV#@sVAVjOtZYGAWA>yROXj~ga#MK0&czkrc5(s?`c#!Jr-eD4x7cq9SEKB#ks@b_7eUdX|Kn%ST$`<;xipGkxtuPz(;TPY9z#hG1X0f!8rds3MdoNf8>|9`mofRi?6$s-<5I*9{qu;drx4tJe`n0FWxd%eLc!^@FccspGgM#eUm);O5d0IxB=ExNzcv=3otbz+=;!x97mL8H)B)m0kjH$81z9Jhn6;D)75EU&yT2Tmr8dW3<PWS#ms8O91Dlkaqp{#AlIXCN@5|r6Ce9-lT)^@dw@Z*miU%dAF9}qgQjylwrf;%93iQp=w(59An0e8|c7c_Wie(TXwMP98l9+#ZUlL;dcBndf9KH?qIP~7Vedr}T=Fblu*jeq+t$Mji$Xq?<?MDP^G!=FqYEi_KAhb|Fh{Y5K>kl8yrWLMFKiDj&l~1_;>Su!svENl0Al*dU@~MyJSa=LRhZ_|25OHX&F3NMG#~r?`W0dPl$(OhudUiBXpCK3gB{+|y|ACYP&jWrg`zPi0vZ|S`jCGi>K%Y|jZVPUlT6ReXP!Gxcqd=EiE?Z@UrnUFzjYl|b3M?P2>~DgN`@=m{7((io@1WsRL60e}jekB0OxAr}PlmS)4{pR&A&n)NigtSAK9*$~&hc0s_P9<zcDA(8R&{K8s2!mKvXfabDR#<40m6f<xS-UQqhlM)dZEnjXoN31b_m&Oc&q8-svO5}?vM1OD{6w+bP-5=3d>JQNqaIP)XBEC&c`IJJ+rl)X}0G#MkZvouO+Zl_CF_F&54y&H^|}P5_{qBo{|V?$yBe(IpB;vOSbxMzQ9U9#lp89&0S)alL4`urmZ8|EVW$kx<PzXTAfAj;cFu1vmQI47Vec?L@(eNsojcB1ZQG@8Cim3^dj7tE3gb#ReE%h$uaqGBzLYpQ&Tv1+!{|kZOVyS@3_@jY^gUFxjBuC@)eIV0_QABUvVZ=3^ICz?hh8dSXr=4ev`8YFa6MW7jAaoDUmZ)Nm}2b-8Bq!)c&!Z$+98*G6v*1ZZ((q&+dj0bA(>!gpAjY<Oxph@LA(~x!&aD-s;)>8zr8g{w07s4Rzl+hDB~2%vFRfb4qXsIJ6fXe{a%3`|cW=wG2(fi$Hd}vTZUG14B<wAY4DF6^f955CUg&7KF6Nfd_9eQa9&}E~Al$4VhOQS#i<QrsWA!wC!7fGJfK~2P7nD`hR<z4!|e#OkeSChXQCPVG8ddoaVcy*CU-jGb#G;2~To6med!1)!Rs>J!>{4{d{?B6p;NV4c8>k)fI~~WgtL57lk7C3|{qE|Gy$DzIb(h2fj5@+DwaFi34gzy$ThPCb2Br=;^%mJfn`KrSGJ1QI_Vk$W7xKPrqWIi57$5X|+4hvc`>7^0)T^^?ynJj*^oH$obaMa2~)de$3C4*$x6yu_BCgocJ~#lq_cZlAR*#Q!FAi5`=}<P}QHaT|F8RoVWVm`0mUezuU4EJ|Ls5n|wC#@iwD?T2bI}*d+?Lq3?pN{HOUw)_xds0;@{EGXVX5#ecvg!UU&o=SlOJMQ!B4<FVp*(ufy?JgCtF%Z=J3pG7rPWF_>1r}$N&i8D;nCmPU>2a<v`PCnLmFlbs7BQCX<a9zrkLx6GHNzBBkH@Fw^nP9lKTDZ&gFFzH5IHTr$-qMe7U$X6J<f=TSS_GI+?5~9h85l?gn(kK*Pelv}{gFEJWH}Rxw764Jw3NO9sG9vQG}zmJI7*avG=B5A9$j+ZLE~7u0kLB1>cqbULxzVPw}@gmN4(TcK6ox14X5Bckj@a)H+P!>G-ljap28DpO{cUAKOQ#R)jNb&+={^K9j~!5<X7x9%;Fcoc&qdU&}ohrb$P>hIxy7J!Dm4GSE?dGJmTmprt3qq`AGqMmLy$=O#xT@1bCxrR{)UjwJxQy5#1oFl14=^r-G)UCFZiqR>o+Pc1aPb-jY%;h3TE}0b0$@KEur2>)@FtpTOAsSJUZXCMP9W4alClA6I>gX005|Dhj*=cPEnPlH<i0<A2mQn6}#%&++2SB~KsNZ*Xn31Gt$DhMG&;d|F0I)=fV8eGR$p&7LVMLGX+ir%-ie02+<YCs&_hT+nAQLEdB1MI==JB3VL&0cqX;14Px&vg?WDC>!gI!uitwi8=q<0Jt1+9ds6?%|q<mFjPQPYu-xBRj?ix&1&z`A_Lo2dzf*$dc~zCQ6|pT>mQuv73I}f1$-F6+NlAkd9)x$BHlF016tedG!CaQyt1LOV<d+DDT^kt+@l}Ra{0DhD2LrznjG=^QibyE*f}^DUI2fkRE#sY@3RD)lkoUKpM-h~4bNNqZh;j=Zc%=-O}lEtTa6rcYW$u=TVV8AO>w{1SyR?3wnG-TwaeO(W8VvJAF~INDf42R*C(Zh0(iqBEu1&8qfk5k;47B7S=3i}u1F}Jj1vCvQOtFLILNuG;~4vv=$lOxh#kfG2GX-!G4JPbdfV6(p?1;e%^;WX$Z$dob#z|Y#>^#Uk(vydIEe?pCdFMN7l3{<Y=9vf6kWTGYo(eG49x;T8!7M{4`V(;G7ogp46UJW%;QfVaGEm3g@sf9d~EUY0TEtk^bmdOAfj)Ghb3@4-l=HNUZ&jFC@!_aD1j?F>Z6=$$^1u>wn;1OPQ%ahlTK@qmtr|FCFFYpF}%0`0(sBjN^k2bkUPA$_Qpkp_ouhB?1uf`GM333|NVZJ{e6o%fw6UGIiIZ*_xXL3BN2;|K<QD-2`?Q=rW&EXFtv5{2Y>PBPUolkt3}xiLDwxo-Ij*|B!!%cI{G8D2RH6zg+{lR;&G{Hi`yq<knoT;MU$6lNd+E(WM`+0U`3$;LVUJaEQ1)&T0RvT9LV}2wQ#S}0~2lwE_DYg5|GoqH^Vk900;kn$k81zUO?I#(lub1-q-2RpfS-w?w`^_4Z9;3KjV4JG<49}lLzky6ncSLa0>`3BFz!?^pcJ@pNLiwoG`=0McV;e1UK;6fMnhz61ifmB;CBBFCONcuVx^4uEZK`YFCaq{lldd^}@@gpuCR&W_qbD5P3Sy+J6Ah{?MvDsi`tIyjc2JaSD!c*;IIjGRY)UO4F0IU7_9!000#LDvbb+0ImQXTO)M%Hd9--J^e95nAuU^OX!~aU-R=<cekTMhR*8ZzkZo<{X1I|b?QEV@j*?PC{z#;D2VUZyQ<px{V}@g$A8w<ZtiAv{#Ii`kNoS<aYts4k=-}4x_!RiFzRFY-kCZ%U5^arA}WEPwo#MT9o&6~OyZ#|hL4r$wz^%G>y`AH;E^0=8`w4q>iYQLQNEDUR1G4k?>Q4LbQr&*Q|;}j`P;7uLr+urecw0q=o%*XzK!kuFF8V(4&Swx6TUWiA3S!DfIwi8a4`3FI=?!F3ZeT)*!fYNWBh;7nWIMcBFy(Xvj2O_?|b9!n@+nE<c>3Dvp)y>{cZ9)`1V(GV=8>jtk9j-6t$TLm4f!Lpilzxu^p{tRFjee_EU3%vr45FA=Ru^Rv}?>7sgmnOgnYmEOUR_ZMU(mR;%?+y=h}B*K!7OX<jY^*%uCwlWeqMD{>HtP)3-`_L8aEo;a0+myCn8G8h4It{rNyTB)o&Rsp0Ffz_sgktvFa$)PmBYljjmMbt87ErKPIR?xySOk+b}WE&|Z%fy7Y2~+Cg!o&~~b^q~O_V<JkLjL&Rdao<LUKly^Jvu+nj=kD3t%=+Rmj*HgZQT-N6xzyYcS%|HVNptOa6P!6MI=&pwvTf>+55dsH65B{x4OHeY+JT0)!FJ=i|AoL?cXjZ%KB*(xtJTFl!Sm>mSPGNB2=mfltjacB!eWQ#AD;~x!x|deo0gtmLV*Ru2yTS<q~5_S-mFjYRvAv(T=vQuL~yuvTZYIIg^q@rtZZhV4&67t`XP%=>!DL4(hHls^ea6<9px=g{-{8D>6efB9fFODYOQsq7$fHT-W^Yo{D|0eH<!7D%*WGf}Ae8c@MGPns_O)GtGn-ju$V;0$tEgJJ6OsSGGrM_#E${=1A09#i}yOUyhy0ba4N+uN6=g+DS+PZSRT`J6?A`3GIFv#UH6s#~VOXT20hZXGv9)i@m1?#Ppg^*Zr>Mo*epOxne524b>Su6;1m?qqr936rk7D8t@LcJ@&Cv)_83V#u;!dweaA_ToQdEsImZ$q<n8gx5t5Z*ZbHak^!sYkYds))E*Duz(~hP5IzNQE-at@gqgT*8r;z=(m3Y09Av|7h>)c#k|IY6>j-BNTgTzyHQc{OdOrJjw1;Z_?Q<~VF;p=J7i{`K+x4~8mc83#6nTIoXUfJ<8Xb0xvBG;%v2jUYblwtsH-WYy-Ft?y7@831pSnw4^NickwMytp7)lPF5RexY#<WP0gTwHiTMV#9-WF%gt>h6<;YICq%+RCS8B{!~5byk$*dj)n5J`;!Ao_CAQVUFKpz;B~%9i8E7v3E<5*g~kaV^x~$^_!b*PDsXx^T(B>4}UbHOcQpucL1{O_rgDKFi?9hTda#7a&s!OJnIbu{l7T-JNa%q+bBG@NSbNE;I$Wm(;wi7vDBvhLb5ZEr_&=+5nOlCf*p4BncHdoANcdTqLuLE=o`1Oqs#~1W+Q1CD8@(^kFambwtn<Zto2bx_?qOHRK4L+|Z+4r|P~J%Wa}f<|q0nmrs}qx|rV_-2__P^9&aTmT%}2t)Js536@d$?0w|(T~a*oD4SW24HogZVev85`ip94H>QX2q9x9=QG#lBw{6z)I|FNX<k|oohsa2Sz(*(N6Iv;d1=C_fSFGYYJclmejgXG*G1STQB8x2hF;RdOXfsOdUkm73z7n4y!$QBoCRalPeF25fASHxYVs#0FmRsd&A_)*qv<#YlvoDV*%z6Abb{<Nrl}$EPJLgkGapV*$a}GfCV3SRvi;Cpv&OV6>-eYE_@UdVu(760}e~g8z$6z4fH|gA8<w=<mkGEyH9Ap{y_GE^3i$s8)g&Rzfb0R{q!q!WXg%^?a$IQr^+F>lj2WMo0OD>9*Ty%)<S#&ahLLnCJjgk^u3aUh03Qo-IOHH}lGv0PB4W^7FD;~ZEF$?e>)Jk{**wTDKRxm{MbeDC;)V=uFM5VF@_@*kTcB5XMG1<!AwUSW&kLbxyhGWsV1*UkN$`J_i*X?Czb){I=Q6(w6#@6Y%IwVYrUut(~X*mQ4TLyV1RDFoqZS*E4QV9m3)RmW-0~*sXKsr;*{cFHk5z3{W^vW+UtI93J4RZv)<(VcoWZ`GUOp|AHyS1XQggcDve-UL&nbN2w1ev$?-4yCv7W(rTN`ld%u5g3xyCJ}(A@yf|*}kQclTQzsbmBsk4H66IZ_F6(5_O5Mn<>UH_yz|h!Sq$mCXJV9khB6M*6pkxQXn-7tuu0Y9~O?n+NVu)+&uPBiA@Y3u^Z=4yik8mdIJ%-DJH5W_s;67tTDr4k;)SQ5zZA)zD0?HGi>OEAvA9KgO`M>v1_;qK$6q!EkjU3_jYKA=bs(c0N3Bvrd=`nOoz-^8U=JtixDr$XZjw$21$-rl7ZFX^o=HL0}bPnO~2QzuXd>r{bi!QyzI*ztG4tFN!gb}GvI@!nAC9uI~*_@at1$@DC8Mip=?xh(hQyBjN*HVUGoPgm?YunMv<$;F0RCS@ptwaVW<WHGf{vwF@?Y-Xz2E@UF3~;%U0ktSMU)Z?wbeod*-Cj3S?uHPZ-Jl3~MI2NE=jA?v=(Cy5_}5hRi}3)6%40L^0_HDL08uBl^${il2Nzh5;C?ACN9SaQ^Aanpy>KN%{q*{}1?6)Q61rBJsQFiG-ZtCD4<A{ll5Cl=`)4%mw;InRF78YgHZ<k#Q_S0Ud+`?pu>`_<0)^5$EXzqQ8!!F9AA6BZ?#nf!j(70!kyLTh}wI#a{$9xh2O5QgQ%5I0gy}h7B_ph!wGo#b=>^_?Qb`Pq;S%F~IZtGP)&#>t!b90?9atJys~Qz=$wh8R)@=d}osIKW8eBt6{<~jo_-IVwXY2ujeV7F`H~iLzs_XFX-}~8o{^)a3U*B77U0i^^A$M1Vf}=_gxY6QN`X&GAdG%AzG$G51$_;VI=garMK^Ve(Tb?DgPwl*)LFGTC7`_Byd$Xj~3+kX6dNh)e_gsyBFH9bkfyTYzDRPc|!~}yjxB$bGJH&U}2t}1`FH3w_g50u-Ae;M!m*vEZq`gFXrV5BPL-1DEntW^_??QY5!8@Cp#h6wl6?EAE`QZyjw}fFOG@qfk2#iG|*$d;eSU%$Pa`I@&r|6r-X={BV$g%T$av$k%9IU7qoDkqen00PXT7vZHhBS-Wrfdp>2-n?73m3{m$_)e+|S$-bp7c-&k2I`*M-`m3=>gR7yVU7R+i?oF8nFR|N!CywW=SJ8$0w3NKg>t$Z6fy{+&;8Kk?gTAL`XgCux&rzov|R@;JFi&|O2cN9)6W4qxoj<x9Tg-xi+T>cQjjfQ3J%Qeb&iV?3XF|LWEmKgxkrVYKwZ!JzcKEQ;$^+Bt}(Lb41+=7|*jxqW`di;KsA>W$vWlU?ORPp<}|J1a1qctreAe+|3k`(4z`*V0!^ETNg&=IQ?x6+S6?9H5@cFDgT82A$z!!}53TGX>4He%&Vio^{<e{|oFry++&^TJg{{l*ll!DEhb$TMIT{rQ899=q8<lx~|{@XG#|+88ZWQMBGBh4*Q{ZS`5`MUfB~5DfGvkwzxsBfeVKuJMrp{?JyKJPbeBRjk4K>FwQ~od_Kv!qv`NeO}&ca9>D!7Bk*lJBiuVD_SFD7%*yxK;vO$I~fpg^XRbG$RTxqDO;vOrz3Q0eg``aalcmEx>E7BQ89Ilm8b4>4siifHVJq&^SBDNFj~jWJ@iD|7~xU;8ELsB<ULJTaz=B~fmTb)jIO$==xO^2Tx<v{3t2~UGHTexw7mevS^XJ@sU8?~)+W*&)_$=zO6%B9OF=5?4qPBQM;SrXI?OdLkp#71>cdT!``RpXN^NSX3{w;i#Nbn-qiO#-*SV0K{#=P<@WG4N^HlMs?KAhWcnc8gcviSsR*#<=m38BPq=PuG{`NbfFSoeuTctsq(ypVH04ERki=~g;$lW^DnmXhZM|o4uJn%2Do9!~4sN?Gx^D)$3td$lmoN*pxUjh{3paXcFn|VF0D>oVPIib8?J<W;80*ol91zLaw+dDPT)5Au9dchfYSA2^B>KU0?fD>3y?cNno`*y@XgQUSaykw6-vu`ssJ>+bwx)x?tlK{whJdtEV`|)k*BQvJQzpmr~Wy!X7hdw=Xjst{JAYh&M?EpE^2V-<Z%+5=@xS1}olYKXE^?u<ZIQjb!V#2NO3hAWlc_;W$u3WD6)a7hRNkgHu%~4V8xG1e{A*!_!QK^^9<2*Z*wqM+58Ne|jJW=PiC>X$#R-dXZ?|SEyAGj*Hjez<uo^@ar%qPf#Z3PfiYH6eoPxzvyK|tW7Qk1l14a1pPD)x_MkE@pK@I`5x2%|A7SFqU}4$U}x1{$Vq0XBnzc`xi2g}U05__aDr^GaUA<6Jl2e^Y6YsR{HQhZVG6ak)g9X}KugJb7AYx)w}<7<!35ra%x4sim2PhgIJZ-#Jop%CL7knb}8wXKw6Z2!_o%6a5{&ul|Ni6<B&aLAFWO$59aoH#n(<85zG&|LqUQ=0Bb%pQ7HbiU<sHgZ)DHuLdsu4iBK>w(0bSWMx_DB;<9@pHwuevyqUK7o$Vim|){4`%9s`ZqFoet(2vl^jo!bHQOKOT1<;HjP6zruUh{HJQW$r-W4n1JM~H%mqjr~FLP#M<5ys11f1~a4R?~AlY2e=ChG&fMuC^ACW*GljH>pLp~2qj9RkA?Pm_Hd;aA?l;{q<|_x}m2DMA42_PrYPrdsONJ%=*D-gD(t+!5~>uoZv~zEyb2;vQ4h$W=MwNsP@~UEC0)BYeeu_ICRM{%)>AHVO6PQ&N8dC<Ab?#`Aym>~;kQVgj+k&$&r!(a_L)UyCX-<)O%}7KI2qvchI!aBY$zX#-C2^gIxP?JL3POE<>*`!W$q<)Kjb1gghciGe5Qr(tl01}N%kwk*?$@Z?iU{T&UNjv?U2GXFD3K07KBkgO;(oPGuCTF65!&#6Ytm#~j=oh&Vzzs^Ipug0FH%FrlJj74cpPSfPIn4fbe87&&tf=+G(-E>;M?YCUhU(dB<Z`!Eh%84_;)d6u6m3G8IoYae(|C!`j+ZuaGWo5wVGP7*V6ObZT(D)XNrE(Pv-{;;r_GM}iu(2bE@*0*ghnf-UY!X&XGq&>43@ugYLDEu#&3pBMRaptx;wwzf41uhg;hYcMgx$w&=UJN!J)aDWAJ}c2qzkx#YV|S8?$$bPt!Q_4*}WXmttoPk?xKdX&R=aRuFr%LQTFJFc8B?}m-+Mx?^{^@JhOJ+UhXi@l^?P!GR&~i7J2v*f=vMx0P#-AG{s~b)%0a+*^~+V@~Kq8H5Klh(%zsF!dKYj;dcDto^qA~uu*^&+@=&mH4JlEbcD$@-Ra0b-f{T<No6+EgrpB_6lSugpAm?(11YK=h5io(gpmOv%};iVXYC3yM6=OZX8_4i8yQ7pArA7Et#<aA1EU)H&IpL=nL3vrW^9p=LDWJwwQutw>oBq%y^kj@x4vy-ZhA$HDiNamnI?{@v})+ICLoucX+Z3s(KL}t9Ti*<#jlfla}Xkv`q^m(?152=nsK84h@p?hQy^bw3O->kz5xyUxlJ)_4h^^R*VNJ|vL0!Q@gk@-<nkww+GI+(7W41N^beTEHIbBID$ty=Yts-vBBY$yoYNlBlY58tMG{^&V7EPBILqb`faO!?Q!TDRaD^P+3a2n_MZDzgtsc6e0SI<zvA1C{n?ow#$p#n6zTh}^I9@oXIM<xsmOVfvjJ~o1J!F%bkVpUjog_LTV{mS)Ggs7O0aqwu^ksaxwYP_(_EF=~{-v8L94yTYzSQ_wTa*P#@|mJbD?{kr67GmjU$0p*I0K$V&vYxfbgHoa^pjwG_5*q(g*8a9ZiuQ4Z2DwF?b#16J{<CKMoC_=^_XMb@yZpIMXTcbWm}9&)=eFXXp`#9d%>2luFFki_okhZ-ZBwUDF+GkAM{_)AM64>11$ql1D8oj84v8?LCT0(LBGOI?&MB991bKPgi#PcQ4|L#Dg>^=MuW!06?5g&v8hx@*u@h`c<_L_$UqS&h=E`UayH3}xr)MM0&W-U!n!Jb7oKQ54ThZYDhHu}y*qV#8FjhD!I;BsvUPJVE1z}6XK^B=)2}t&3zzgKNJ=pyEL@PV?)7-E5cj=rs;*b({J0bt6dKOqv{0eG34I)2oo=UHK>A)xL&J|0Nh2R=G?bE!R5twxOR~yGVIe2%=OT0nUq62mMoc(&b2skS7qPD8u`%WIfUpOI0zl_N;c_pnJ)R1;zh8HA(^nsb1=+?z<dU4XTK;HUVhk75q#`)WTp}hVilQirx&Wbq`nVV__)}r}d^9B9<GYi9`@2N-NK8y*<)fk0j&O>p0iSVFIT3YEYK)Mxy#mAg<A~@0kIyMkGuXg>OfmhbcYA;meM(f@0TSmUe?m^_A<nN7c0wuTGev+1NK{Z2J_Mc#aC|^k9{>ZebUYdggd%_d=3*&?>>&ex@%_^iu<7{NhZ^)h18M{+Aj|DKpch*@hi2n(niIOu|3C#Mz;tE-G8GONC{Pd}11<1@`X8CX#RO@gpaCu>Tuh(MN7m^ZWWa!pkY!RRZRS#I<PT(Efx;<!M4>|L_+RTM07UUj>b4~?X_ofY`rrqcir^?w)CC4)Fk#RsLH9T->=|iO8>ho>uRkOFYGIWSc1Jty>?nOsDLa0pl1gc1rQdM2_1bjGe%mfTy2ojwOP{eqD*fk_^EWVR-DS76)k^qJqubihzgkP<gfK!ly=}ic^$DT$=+v}w)(O93Q`*pHf2?lX-zV+L6tvzCKiVn%ZI$w+o&T^mSc#cFt^|q+3KOpE((L&m>CjS2>iBm*bP2odTc{y*IJDEH)0fe!ob_9}mEZr-<$J8OTFTSf{*IW1u-56cZJaU2_I8YhEu6BQQlEAH^bL%w&*{=_Q`?rtmXNmew;o$kthRk`>2CWeeSb+MjPIHD?R+U6wtLHepP0=%?UrxdVXf3!@3!6lUf)sKkfjWfIyMw4EFioI_f613B?*}C?F<woOekDT8C2kHJBS>cL{IdkQI72rJq=d)&D*|;8Ak7Z8kz(euXXGOV{ABIe6{<<`5wlrI^~a6Lg~@M_%dlB&7b!JS<6{NkCmn21Gdg=&~!LobzOFk3S-3|XHOI^<LtlUw^(P4vjS?(9Gc5}loExa0o{Scxj39@S}fDsyiLhXhlC>dFDJy&Wb=p#iOSeCJ1lJ?F_Cmehi_^ZB`DkM2wCIw%3faswb*j9oGnsHtxuW-`I_k@TZG))Hl`{lE;Tp!qPKLkYI-T3<-1bXpQ@-@G?a>0fjSpF9~S<Yj?A%ZkV9Ka7+Y%x9UX+gYvVN=l}oJnAiP~Wux+XJ-yU)?ba^DRvdnTJ4_zIKgfK2-d7A%O9=fqZ*C$NG(_#5-Yr(#zTdGniMr&zLpRy<X=1SqTKYP;et}JK6mlf7%Bem{r>GbwWrS$r;%1I-%Fh*Hpm#ElsMz>zO&dQV@XTxay>4Yt1rR;y#+VQ7^Gy`NZX_LJskF!7`sA)>~whz^0;*t!8^FVJ62FSHkkhyuXOs2QtevmkJ?y4kM%D=EX;k+0bWPA>RZNgZ61tWtdPpj;68FyV(Z1P>pLPzs%XF~`pb#zR(1L7OFsm{<^z#uU>0L7WOzO0qg3V%lSxK4yMC@(m#s4+mrzAgvV{UE`H3pCs=1b;}}bK`IR%YI+&uUffCbJ!P83R71-m}<TApn(2bz*M!2?BU@Xr*tBZ$Mh}|iKZ8c<cthO6=wI!lih-<_eq_|$;tnUviEj|wOyq2n>59TGar7hfGWf$ugsKg)}Mbf_p?D|x!0qK_fl=RXlPXhPzOS#iN-NzN#%px4~A)MV1o+^eRQ-p00ZgY({1HiwS?x?)t|LJ5Q@{NjV+Rq9wZqI43-{GyB!wVWP$;8D{8tEssg%iV%boEA*C2mfPCl`C26Grgbh97Iszw+9f@?qZ}_MS8l)YeTH;a3hxPT?JieL9n_QU@hQr_(HEvAGjF@9YO+GYgg8(W`2*Vtv=`zh%UEJwah@g$u`nthsohOdgDuwSY`m>WKE!o{8$Nr}ME#WdkYGMVX5r;*VOA<|t+#QiBciKd*q|xghvZTjQYs-xqgwsL^Up6=Lu;OJ|ESAX=ZoVMfMN;$*)22JPg~22=X;~ncE2}Jsh^lGbYlN|^Ym~7t7UoD6h=j^tOSl(jHAj+gY2FvNXmM`rz}|to!@MI8hwmfzV0;fomb=CXb4Q~NqJQ4(R}oA#kuGqfP$(jdCAz>CkybeiB9#R@(&0oEX@W-+ESi9jMi>bsm~aJY#Fu2DNNlJRpK}Xw6n%gYiEb4!cwKDD*4!*Rt6dI*glY`MI3>nd>0eV!aVcJq1r~^OMWoN%NTy<<^?S|bA`*$32vP{-wha#M+<jMH*C8?w>^^T<2h;(9CXaKgI*@F}>v17RD!3XvC5&=A6#FC~Q1#eDEVCqTlb>Z%>v%hd8|E-hBaN!;%A|Db%Bst?4~Gdl<_14d#s`XAxQ>FUgJofHby!$jq{(4a8JvapM}H79X58guCdVHN0LWO8N_yaFL@%g;BGg;L*~RzWCaFG5BvQq3g;e2877J?_V~(*7hglcY8U+;G%Y%i2$yu$sI<5}NHE)G6AQh~&3K%w4g&i0kmj^d;82-!ivPR0tz`&@i3^x=CHS0PL%(X}b7ish;k<PdoG8SKxr=#*H^=Y*7n_4Mh{lMlv627%EctwrG6=!)cX~Z6^PUULVwK^pzV@8Ba!iZpHhyY)^xW77;YnHxgsoEL(&4|Dl5jaDH$!*7?aI0p<YHpQ<fzmI|TxM$_-EjS6W!SHS!SDncl#BV3kEPejKc}ZtdWW#f{qW7ATq-VpO$tXoj^uH?2Vw|k#LgU!))r`~IxLo{p+$pqlYF1CFK6VqwDA#Hc5{|B3q*67$#HOtxanTr<qGx)o2k1Vh=xivz9AMY3;C4r-Og^7Od<bsj+FQN(|>6tgcOq-AuY!DtG_y=-&aq|a{I22wC>mT;^4pmvl?G65*8)Omcg6>aw&upeUXqW(SLRjs7`86>U^&4T`C;jD@ea(`P@!^iHLr$Pdc2nD+O;#=M`Ac->(o~NIPh<O8PPy<|dPp$3xh|_*Oo<oJa}@>13DIlTGRD{ZZLTy5+PgRiKMSi6~Jih-J475YHzws;~-HP2kd{)veY0qSZEe!|kVoOXYq#_~?9Yr*%4|_Ixc^=z2urE>k9865Qm*Lv=b+$xeW<Y4>$B+NMS~btnqL78SNkJhLpjY|%7OMx?JSt1fO?b7|VRACRB%d4Sbnsk$r=&dUY<xg|-%-|z$tC)6-lFr;nxc+@JPz-f7(ii3qBrDKx^!x}|hAma>1$p^?rrh&<yIFiiWjI+tez`&U9^-x(*0m`cEQT~9z$!(3J;Y`vrviIywxRor+vaDp`itt{NsdHV&waFo-R$VP*iQEvUDI5*nvve<1ms2e&K#+iOp~3`;3k&$d#FA*FLAbrQ=hmonZ*6L%k>my=Wr8H>n`o3_G3Za0vo-wD`|3<Lvh_xyBiWkh!_jSfj6W~jvq=``g78EH#RCYAH#V$@6`@hed1pi5*%;s@VNdN(R#2R#DOBm0rb$-Hd=AqzQCLieF=9-x_sw|lD%GtZAn#M(t7#QN1E~e8D_;JpgVHU0cQ%E=gu!>^mcXr<Ke%o6xp;wh<HqiS)fG`eFs%wj2*8A5x*sSS2-7aDjocks6~xFIVPG^Tf%r{K5f20-*kA)He?E-Wn@XQwUF|!%Ya1?Ozl6*>CFWshYcQWZcIdALZ?d##p*&;1zUEt%cYN<W%>4M{36y~T>F?PR-)xMCcGmW`QtJ`!F449^=;5<3hfTIx`=3sa_z6kvgndqIozxncHjESzPX6e#LRevw(%MO-sIWOU6cau{CE~jlH6IZC+Mr9qzd}Yz`Rk-!*(u8?LBaDmu-FjG>vS3h@-S@SQ8X2BR}ZiU4@e}2v<LxZjlvDfrv5lYgh^VL5DiXulmo#lu~*`ne29x7R)bc;%OcG+*PsL#r>xXnY=RyPf*LengzhuSH(&P!{ag6Bnfu9Pt_L!;#_714290XU=o#6?#ib^aLngmXN;HtVmHwl}D=9&!;C3N!1z!$`&(^T;1Qck29E02iS?y}=BK_!Q8hf&vZL*t{I-UlhT&xeQfgzF!;=v(q_hy_<$wM(ExghR`IWRIb4xE)<C)3D0C@@$+_$XB>%||Wb*5ZgXGbB>BF&br_4m|4M9;YG8JQ@?1CpNCEFsS6$*)19Y004Rb!$1HS91_SR@^Ca3N|Gc`BtK*#%96?u<<mGNjYBX7v5X|jFrvT!01RLN0RRBpFehy&O|2n*LbGCxM3JugHT#Ucoq%j#bP1AV7oObno(3-ie$Gi?fY7DkV>vRiR#9Z++!xy#zRPL>D&!%B>4B-!GRy-Flh%MVuD(*x_98S)E7MS67R5M~s0QS&zPDlqBc{*FL8+B`8J}3#Ox`EiD%YeOcv9`bN@FWizz6|WBsjb0?d)Gww*w`vd3_N)VOB7H2V-4zh(I?nIfBbY%<YzO;HR~Lzd-rX{irspYyZ!I4Lb_?=$liB<0`J{s+?ORd3gTGmRte*noNQs)x_w%+en{6H>_wryT>4dZjpfdo!3y5ENRqp0#U50u>x~%THJbUmzcplB{<I7khnkuJXNg*L7r75yg#vUd%h1>7$mSqN1|HPkNvjdV5>`AS**d-8}?$z-i;rWH7<Zn1v>caq^AJSDKsiE|1>teg>dgCA)Ld`s1(QDZM6lkRSg44-ZQBFuNCG9F6AKg0d0X(RF)NAucDGq)fF|EmEc>%tS*Y=2ShUVHPATvFp*ioB6ElOxjM9gh-gNwHL*<3y5AI-SsU`q-F91<S|CTkDo<`nD&<-1QOY~klJ%%t03OALoI5lX-DbLqemnd|w{e(H;%UUl!j?HvXKP~e!~%DKJxq??>oo!1045+0591Jrf5GIUgLkX&_B@oJ$N#8qG+7zMVs<xFM`NOIrW&R=b;p2sFdwVK`0H{mcwElrol`<@MR+7~dE-%jEvB}JRl<NW?9AK^t6ZBh%8|I&@{#y9^-w5eajS5omIUw3CUx8_J~t;1LL*MV;p$1ZOOsm`VjPYwzc-$be`Dp7=rTcBU-u$etvR=Uju~{SP&hOugag{lx8omP_ioYzs*GEz8)0-q9U@TxRJ^J(XmvYYl4;eT9YVC#b@}mJpF4{`tnTCt+%CqBd;!S%rxC#WQUOQyFBbb4i^KrHm|aWAb~^?GRAD2N1d)-a9sxPP2Axm%!ZpGSVdz{0pkm=}@v=FkH)Oa4+EQ;&1zNspFwf3a60wR9*tbF8l0=BT-bhG|bC0;hJAvoGU<L8^W6;We=v6uGBnl+^<fdlOIpNQUXJyfN3T#~G;w5lfPE7=#2W={iP*RAPsiehiA$nJ@7z<P0RWr?xfhX<YvqJ?a$<rSf<f8?H<bR>#xZhV^ciZ>|?IX4+kl8T%Q3=zW<KY1d@5Nt@B1gi;L~mnxL*UIL+*kzT2P^5v?!XXPSP!<Xy{D4Tpy9Fm)M=$-ti=emgBBEABb|XB3W&nD`m=>7?7!E$@%H-``Ir3K?XbEcw$Y;NJnpg9?G-e1SE6)jKedVJmAN4eB$M=kCUjo-p&wXW*!{6|6nVE|oeson-YW~ijwi`{waiWI1Ckp|mX>#f_lBr&BHcsE_S&|NW5C!riI-78#QaecGskV?w(Cw~(T@}Saz)<|WG*~z6`m!^O_{%2I~R9iG3<n<kbmy%&6ZU`6;a;M9AP}ov!QpSApVu6-S~d!U3hytbgc|oeMM4cas*5-VZi)yxYq^yoyBOOgOytKL$L$SlCi-o8KV06zf6bNsOlimB4OhQi%lXW`8-zLl~T{=JbY|R0o=MSvR1ct4~5|@R<BR;gJtAX*e`ZRJQCU0vK?S*J$Ay?ov}-~kg*D`)Fb1QP&if;z+Pd6Lxovb@<Lb4&-lqqc*%V~be<qBe#<V$A6b5Qe_CLu4?!ckf<TZ30eQVn?#%(442c0rGHQWNK5_Su1YU@oBt!6Ly#;n($jxA)(tDOc*c%(5M51r(0_dvbp9KY$Yl9-gL<)QW0?)^x2$gJzYMRHeZa$6RO@>gw?WDbrtaWQM-!Fow;kTI9V`7>x)XHq1EOkJDm?=rw#mfOGPx>+V(j)fhs<FecPx9Y5bm6G<Z&u$g$9t|ZiN4wHX8;g2cURu&jwtKkb{Q2I%b%}+C8xB%q}{FE*E3auX!tN=?@lwf?+RY~0S3V1S0o=h<A;$5hwg2^LP$vzr9kO``%tAKmXC4+*gIBRfJ*i68L~Nn<}HN*YyEiwB`PQ6TmJ-OSgo;q1;H~P(n;LyKf<QQwllxeKUMu0u=Apr$O8<{D0&X8%XgUS)1f9&SQq}<IMA^W9P=~TuJ-<L+w$${({jey<nH|&i7O-w6~)5UVIKVJ_}x_uXn(dwt%0=Qbu!7vh#<(Xt~_nfr&{ZXP^jt=BkofXPNPcdVcY^qJwpp>AFy+I;t13CC+W$Q@Ge2exm`!f_{S2Iz>b}s_Qs3+u49Pb?!ZtR_TOHeg?X8C^iXL(G!>WZn_|g+6BU8lG}UDYiO<$>o7uRZOj}_rKqQ*!M5@}%J4F7Bv#0Q4#?AEXhL4`?Vy_T*I{rMXLgHF9f((Vypa$6?Am&2}hzC?~su&j0yvSMfJHTH0wfaI?>RBH+qrd|@X{NiA^(=TqwZXk;C<vi8VDhgtp9Iuw4HE;-^qi`pU~uaSLbYD{?7IsL)U0z!F7a3wxT)m~@N_@<&N6|KW3QZ%a(`!lg%&ot6etWRDkQA2L>|Jp@@|O0FDGhn=4tgmpyP%(30Q1jR`FLwTVX%eviqYsHBchBZVWM<op*;Ei|jPrXFdf9bs!?Rx+B|~5#tQ*2)?H?+q%%kRYSVST3#bvA?^SuTwO&FtL_`+LWPMVyh9sexLfg#T>1Sv8|IY-Y8?&o#`0iB?eZEyNV|zS{BBzcSRo%r_sxx_-ZQb91{4u=kMOo%b(Zi7e+A2LN<UJ5cuB0mE?I5wfjjP5V|3I)8D`;c89TrA<T*ng$R78i@V(NJ37L|#3B{KO60Nemx=1aQ;nRR000+I~478r~xPS$#hxLne5*&xKWcast4|!<~qft=BG@HLz|CAq(?uD@`t7}xD^B~!a5zJz6xUeki`mi+hXUv_i4alyzmLXRPtQTwBg2RHBcl4QNEIYHz`R@%I0|N=73@}Y*NE>g+Be`!Mxb)t+wrf24-5PmpuNe<|8$#jcWOk_~lLy40Xs0d*#@Q*n64NTGERW{!TtS%+K<Fj*+c92Dvn541Uj*3Jp2W4fAK_qF>-4LY6jTN`S#gE&PF^;duL2h_Kty_A<;7f@@;^je2gP&w0cogI(10?)iW<#Z<qB=tF!5+>8Srvq;_Ea;%e~32U7EG}aUdLIN=wF^9X02kqj%FW3~Kp|Eg4RvcO;aDuuzrZ&?mxPdV_KAa`FH;^(z}td79inQbzFW#52?MZlt_{->vXiwrdo-jdjCA$3KO%ww+|ag&(&EA+w|OWMmWy6g}VC%+_W{h1BkmRC&pAjfX_eI5!CviWn7HLF!#7U+ENkfK*zUC|6HW>DHl;TSZunWs>gA{dXDTN@g@utBIw_r7Zg1q-rx0j>6kWz{eCYC553($c!Ek2v?ehG_e*ZBt07GZXd8tBWPSO&p7~d#XUpG#cZxOCNc0I6b;Eh`AR*aq=_c|tH)JGfN$hYczQHmpT$*sH$g}=aJ#k!wMQWNB4=ZYP^lt<{JDk5-C~d7Z8d}fVHhb#u5lUFqa>~{Qht6*T&uS=)$;*Lj7gX$oX3NRibQT<A#4}649i1kOl*Wy`v&YI=Hk(ON)xLz-eh<9D&(g>QK-vv|33LQRI(i()te}<RG#}>RDJ9w)jet`mB}ph3~CIRc&~l1`MP2=q#fpiKKLFa7phGSo~jun<+QrUDrMpIJ8=dEA7}y_NcueU`(13F^hSzfkSiYl8bagM9CvX-4{fRs{hhHmfoH6><k6d?M|vlaJA&1KB;^E7cfeQ-hRy*gW{CverGvJk?0|9E@s}`&`gOE!&8qp&F_aWsHm8_PI6$VQGx~6*%RW-rct)+0jCU!WMGj@zhd-)cJ{}aECs#-`8R3=wn{gL~6Day#_X84b=)Wx*%JUA2!0#K5112JJt-7ilt7n9%V%LKyS!dpgryGbkwtqzgvB`ySfV+?DC=?b*$O5+*OBop@KMwk~fwjO?x-pk_1OylWylxihJZ`=_{RY^0Qq*}Co1f1>cTq~skqUkxccS#inh@+~P?1P+Y7ks$Hn*memN?ab8m^s<JGnz{M7Xz-ih!uKeqyWT-$@;VUA^dtb9D%mzR#&(sY7t@G)w7OA)d2-!IQHpL9L{Apsy7mT_|i}djEmHj@=fbddAMe+Kjs=n)+S>NdZos=5KItXgiw?Wnz;lfb)6=K?Ctu4Me;&N?CgaAPsnU;Sz&BUqd%(*%BM4`cG-vTpri<%Aij=X-e!a2XJOb<It~vzFJZy(qa9!WO7|`80zX#;m&eRk({RJIJpjafFF4}%|O=swvONSMc;KflRFIl2?+!^&OCyoh_5XImC{o#q>Pr;1Iga!AYo-Nmc88sh^w*?AGS<L__fR_2#Fd4I5P5LtX-yM0|^9)3}U}}Ei~sU$!-J_s)IKkpR?AXA*akTp=IFwNwpIyQJ(-I8|BKNsHIb_j6!%#ClWWUAW&juVC(>RgaMq+%8>otP@j0>gkxi-;vrQt0{sa&1v8@H2?oL~bGgoDLeTb$-}z?sUJk!-Km?w9gH!N@EGzs3yJ_eJ#uR*L7|MJDm=wH1z;7^1qj1h93RMO|mcdB(vR}(D7ygv48NS-@1xT5BA#I%Uz;%hHuR}I!3aCDW^dAC5J7iYHfRArNS1kw)S*V%hprcs^PqnpV!kt*P-0`}C3NuROW?7;m_>u>L!e&h#_Ey3ej&P<KHmj(G$p3Cc`RQbhY52!o`BblublQwefoMD7@yqFgw1t-BjmbD*P>3;;07DUzB|56z$VX2-?)qr*4TDf~Y|yp_W)qHU@t}83Ma=STU>Zvla=tsU4tUu1?qt%K%nVpWWAbW@;P8Af4UyuMoF}Z{g%9R)3OgctK-ap5fcueDN|VW{C@UezEXSKl`e3X>@VmzzRlTa%Nq^G{sH=k4AcE1ydqn-!AZoGum!%gl!w-F3*zp0M-W!bK`^1X`gr|kY2nF}t()dJIYpX_sffFu>s~KdxvxrHpLU+E*2_&|E@|&Q{t@n~pE)q%DJI1?H-H7nOkUkUTg!l31o}v2jD}q+n{h}u%VVb|VCpKH}Gyc931|>TX%=w`{Ankb@%AEEak6|p`6o~DnRq2wg#tg*k`7O(>8pgdzR{}QJW$^~c#s>GXZ@t;U!>2Bt6mdF&2l0zWHDEk`4G*=lPmlxY@R4hbmDUM~?T8i0i8Ciljqp;{5_2#cs-KV=J`%Y>AM(fDRM8OVoZsVjmxW)Mv>f*TJ|vo)j_S#&StRC8K5CJXe1#E(J&ceB*%7w6i0ps6h|n7u`0r93yixgTrOB!bE_b}un?7?k{U5uh%tlssFOIK#8Pqv)`Tod*a!o=Vpf`}|)^OykDhDAr#?r*sGXF{J^He6-B^@Ym-D(=)QbX#(IUKv7iEQghU2Z-;zHZxb+>jwkl#uRb_rhF~C!vW>H(}ewD$yR8OjN*hSk5x_jjpnqaj-p4buzpuYSTkg0C5JEEmVhyZ1ea6&=IORI~E5Hi1!A7kVW(QqQ0?Li;8YA&1bO5j^I>$51GKN%tnLb);kF=T+o`=zu3>j;%*Vdj1%AAO|r1?IB3dszhIU5f`CCfKcL$sXYqASXRS-2p%fc=Ef_!|qVtyWaZPz#aj_5}cxO>i<2Zc8;c4e*P}J%&NC1vD?3?Q@$vyH>+_|bI2`<mShzqS>J7uAe#D^RL1Gbn(9FkQ9IfmjS6Scn4%vMvVBU3c)L;?-I0A^h|rmDiJgxdMahNXW1Ai=&asYZpXnA<q0*<ef3ZF_W!t(Aj%+GI;De2Z3go<;O#q$VnLtal07S%4ta$-@NfE4CKb>?AM*pGg!~*npE$NiWhBT|Ij!aa62PnQuMExlD&<O_O_lp;!;Z_c@9Y^N8ohrS%iG>E_VVU*o_Oo?t$f1>Uv-y`ls0_jf40_ov`@1yubDFsCpnPeP*0x?zb9ZLAa81Ab@Lw;HP2l@dBci6CyB-4MYf5k|6Ue97MPV_N32xQAqrfp%$V_%q9{7{~`$Q%@D;zPL;&hg1czu>Ue@2=d0pZf&*jQz~@o+?3*f;SLd{&yK$@%D_7&V3A%(!dbQsEn$PY!BnX!&Gl4@yVEgK)1$*As^Gn>G&IJ$n;C>NbWHWQu<;-i6vy<!D7mp?$_ZyYc%L-#rUgIlMUPm#iAOH|@FoMpUjBe{l&pIoA2u_EPbMQm7ea2#FrvT)Y2R#6&NK|ehImG&fqh6SdMC$;-Us(e+qhTr5bNRfV!$a4q$YNC3Fknm-d>}uB6{{yGwrPLWBxl&<<&<xo%!4($#o)y174E5)t0pT`)Qof&0})!Fv>u^*5(5lpkuU>f3{HpA0&Y74Z*=Jy2ed?bTd(v)Jeuoc^hpyiM{l1_p0ovUy{_7=h_R@4#@gqaIp=ii`N(i3;`<Ndg36oidZ0jFQ9u2)nr;gXF2zl^=MP^$h5$r8p=Nns?qhB+hj7ZBapJ$%3IPB-k#A^jDe=YYzAZo+}G1E+WsRqC=jTUprphv-JggEvO1Zgntp*x`hdEtT(<rDsK(3DwgRc9temy!_Ww61c<_H<e`dTAsNvxKbWz(hTv$aO|A9hMRzD@zLn#eVlxyU0kDU%Bltz8<pYzSMRdfu9nbIS_)D0UEyJ+^T1}QN$?dz#f7A}kbXF~8_rl;#~ie4va{atAoS}n>4wDqj-knQfQH7RIDDBc-PyWPNW(_{wQ81(S6jy$b(xnK&vc?xJ~5pSN$v4V+Zs}aG+o?$N?JE6ipWr&7(p7P^>DSic0*-a1;NW*7qAnduk_9wf(dnv<l0bv9QH#)edH8N6SXw2Iet1hUqEO+;)jm%pMc@yT3)ITRFY|d+7zNy4r&7kw&zYF52u2Dw<S|N$HvNl{@g+jGK7q;Li<M>QStd<_-cLYB{3FdmqQu~^KBfbeN=1S<#iBAEpoyM-R+52a}uWK_R7GA`-k}10jFXD`pT*6U!xg>=bc8CFvv}g0UVd2Ha<gW>MSud_420~!HA;Jp@G9@%AVGk5)D0lM@&YIC2m*;Bc5pQ@3pS5;?okREa$rG>}o*kF7*_x8Q?9`jG3@0wncdl8{5sIht96)$LJ`WyR(gNeNTWUnb+RdiLN1FlB_N*9`rm1qeczLN5?q#~IiWE2=ztdO<$>nrm3jDl_F^q^9{A?p3Mbvl+tT0)LhZ}LO_Fuv=m?`8R4QkKNr<uUbn|_-bEi(S#R#P3k{_U%XEXO>O>9#SlXU{mr+lxSp`~>f#l=W05?yq5fSrZj5CxN@4BF27&#Vb~txS3i}-<5Hidt;5uG#hq$953%YR2_~q-UY3Oop6Ht^H9sfe!}}I8R&!*RnS%I^<^g^*Ovj-Q<)7H>o8u<k+OU97wyiO4%THOM|Yt`ZMq2=ICBRuHdnYMaGO%s1}Dx4uYm5Az_0`1<cC4%69wtcZK9B4G@?^BT(snp0ONZ6w3&s>Zzw>oLLGL6p)BQ!#Q>CI=iD8K@D<)2?T`vNs$3w1w+l-4Jpu4Mg_-&EVxBru!nt%AhFYDu#IozCLmekrwkGF65um(arJ(1pzo=0Va-4K#If~h+a$Q!`9r2A1xGM;Qmagp51Nty6r$|c!Jx(!N-lJO-wJQse#%XHow&pBYa<tnl03;pWG1h0Hm*bj#7i)y##_xA*z!FTsg%IC!$TuEy9^O}+QK7dy$RZg`A4dS#wT7y`ji@bI=SB6X*|`O<h<{*$c}7YM3C-xC=XuJVIeAHXy!o?1RUM0CCIh(?dwK%2%lza8Y#F<rb4c^oV}uL6JkgYUfYo$M1aFBuw;7;pLf0$u?r>(BBT`uVVPCZ-kxEV|W61PQynTPlH1p<2dz4PuQge-N5UXe*zrof(Qdf{B(;t}#xRNyXDbkhU6OTWF^6eSgkbOpCwEpfS=GoAwf9o(0)C1eV_hUOhWtab3GmeCG;uh{S*wl!z-#iNz$`tg*8!-|E8@q+*U`dx?=yCz#XWp$ilyPl@-IAzA{KFqoMUw_?!~>4XLG&%sz=?8G(CafYXc`fKd*si<=Iu^G(XBz;ItSVPU>cfmHRVywGeOnD^2qcjk;$bQnObpo<XCF)ZCk^sGh-7~Am=S)z`5b22~!8yoWk;DDeDyrQ6K@y`c2;FoEnx!Ok>E^9{Z&OWp7wtayYdIc_Bz?z6JVA3{*%{!7SiVMJ|Zuk6@NLGB`V`<NtA^Y@CWd$!|HNe&}W9)>8^VTDBK*L`cW^VGkDQ;Mo4qWLK~yWYZ>Or9k-CeC6C$=F1e^dyf72JT^tpFZ(n3NP_-fufe~(z<eRk2R0f>a!Qcf$5Ss9j7{vlF$}FB(Kv132nn%<%*!K|Fp4$Xp{H#P31-q#5aN<+w+U9yEIy7_ZWVn*vxAbHkT`9P&1_{Qj7Y~+Wx8h`jEo~RLLaIoSv>bU$Bp|PrXyuA5W@07(~&F09(uU@*il^cPs5U!r=`wenPHZ|*vU8b0JYPPoM{y4kI2-Et!I)PTe~Ozn$V;_zB}NdtiF_yXF2gn#A`~(^ZyvZsi#q$hf6O6v`;|Sf3qQ(Uv2~;`eqX~LiuKM^2I<Oa6O>25%FIZIsWV25|e?B&c^UF7ef`4<Lk=B;cKs3d>s?Ii^t#==aeh)2$Wr#z)qKf*Odc1NpF(SD*AONVHs2ug+t%91?>CJKJ}IymDT1yRd7*&D##MlLts%*hMs3?6Wl`dkI+ndAc%_P>J7Y9`nEWH5L}zCzqmF+b$!~&>-!M%3;qRJPsW*;S(F%OvL1GtV|L4#Je0h{2Ao&sCJnI*%HhOofB>@zcEbsXqZ~A+hq(H!jvM~~ogzRU>W%9V)lXsM{~M*W2UJ55pVs3yh89jB0TQvWJ|oful2jP=NKm=bkQ2c3@K@G6(lk8^A2-kvVw|noI(`D4^+$klItk>2D3NjS2I|*<X3eUtgLKYh*4|R~7WVp$SW}1P^%X@S+Z)EMao4a_3(4TZD6Y|uA!BpD_0%>(!(fS=TzS=0{v4%KXwG4e9+b+&tFdQZw3ETrW@tQO$V%f*j(`Bo#4!cIWG-LLFtzLdy%*k~!*B!s?a5UI+L9cAy&tl1n^Z}6hP_1w=3eWFjz~~q-5M`hP@?*JY?(N<dF+e##*CVt+{<q*OH=%{Yk%W)Oa5>yxQz^GZzO9jL^2jYj^Ny|MkR`gBGT|e6*peGlB1;Fg1B_ypDYk=!(6>`Jl6R#jK|*fEOm4(6LGN$l%a6ca3H+y@@h*6z!@0x@8H+mO759NSQR^BJP5>78sZxV;?Je!GK~T7tw1UYo2*3v2o71vy~AMnQp`JOGz=e;S+wLc1Mt~RgX5<*JpE>>j6*Tm$6C>4btAn5(Iv(W8YPH$E#j*@B@-R~*z&p}Flk<gu_eS5s}5w5kqj4vxU672*3xSJFDdQxtr03xkp9}o1$i}P5*mi3eqs;Z&G4PDPvY~E3FSB5PYaV;Y0gGOv;sT58%ZUH@Q9v=<kn9T_5&ewraD-A2Loq6G+D^J9BlO48+n0=c4_JUmU4xeR=$L2r79&roat`62rPdWZjc3r<TB!JhAIHeL|&f%CA|kzsXA==b#6IO^p}b$*8Pxi6*V&9npPhm#p_Dy|KCyNRW=`W8@3c{^9o*KF^efS^4uRP-SXI=EbVObt85L>TZgBo+DK(PgUO3KCRG@8QFn%K))H%<RWIpVxOTse6(*l#_gzgub_phYCiL@;DBQU89gYnX-7q?%Qil5MZtSyYk=FRb4?pH3-j7m@RwV?i`H+CIF96p^lWB?iVTxek_`L~l%^LCnPCj0ivv(V84ed`GIf)H*_FH`~j~1?A;mIR0`X_K%5&s+=vN1Q&;usbku6oWXbB=7p#1Auk9N83&VQ;M3-hw$_L8H{-112dDLDm92`7`DTEX}7u!sLwC3}ILxUh^GgfQi2Z!UFj~KP>16&>tFta)GDTZ0v%U_BaswP&gmp*By(nJ3!_|9ZraQ?)O>J8K^iM0S8bKN)FodQr$TFo7pT%x=UY<9c92{tLOQVzRK1ds&^&mOyfBEkwSFT^BdWUPz32EpcbHxO?c@wN$&2a(2>`Pm+b`z+*2CVebK+daldF<8Gdht!5$_S)xD^H-zy$~gKUjo+xX+xbsB!X`%1(r+AKewCh{xk?c`VGSboiS!dAcKR|c1cMSz1F`9p}v-!lZ(5defqVvBPJdR;#*3Yyjt*?mcP_I%QKPuKOA0jc`J+U75jy!=cj<)_tpgQc0EF0wX{4n>!PjFed5mJ+=y7+PCgr9^L|5U`-_VWsSh3JxYs;calBG2zKt0o{*tJbyg?Ny9=p`;%(?@gow;9U!`Ne_GL(aF0>SVggsJxrqJ?N#+|oLjUvl+DcV8q5v$>6l#}R5hgivYX(mu9ts@BiXHvbi%SR?U6}8LBij;jfvA`#)%jOyuCf^Y>y{SGz$3j@NGpa~BfM)v9OzIuUpZo){A9cBK38~>BGx}$4D8H_i<3rI%vBYu2=h^_DMvLeyb@@GI_6ake5-_URB{#Txpl&r5MG<Bq5u}&vp8mgN$8a&f<mie&MpT>oS1}kX#mEJUsKp#_<k?+if+e-;CsycU}7)HUA$6E|7%9-%*89S6Ln2=X}yJ9Ix)5zu{uiJ6jBu)IP^R)*{2z!cjO86HZByOInk7;tQF$(=mMG=8zQIF=N?iHfy}{A)TC>RD6TeStG3`N;kdFs??EMby@u(xRRe%ud$F=L(`b}G74#1EB~ql)9)8p~UwKmR(3q3|CR|D%sa!z9;niD(bpkeD7l`>5--@tI=dd|UUM7K*;nmENXaraE&l(d>PDw#~MItqBL_<0Xa75vtOb8De$&bR_0oJ35&7jfi37ijfQUi%Ptk~=UumnRWB~q9#o~07F|EZ?Kw=$oxRUwCvoLZTTGh9QBaqv?8sr$;Owv;>n=Ab;3r3^FMU#Ss$;thT@n=VF;)rJOF*t58jWdD&<5VV;|0}1rw#ztS|?|8U*po^r^obXpRzhU5xKM#Ah)fq!Zt{X0v3?m+5;JRLuC62PPvV2`;6v<)#5Cz0qnZ4E&js&6HyO>^AbqQ0)K(PS~)gx1@kNIS44BA|}Z&D83XdJ%OddA-EBYASZce<%#OQ!f}Q$j~|(vLRpugSRH3Y4@`(oY@&klW#WH%Qrs!xCDb8k+K<Uw`}NQa!0l6{&sd)wwFV;!{C8Dh_w;DP!{Rn5Wo+6-513!HV2Zz&P_<8Qf~bCgaIj`I~hjl~mBiwCrFNY&po-FjUcSKN(OvP<(pQz1)*am1ZyYMGJfR)qbuhqXO2HYUAbEILQWx=N?6e?x#OK5(|;k!{dGJn#bkgQ*zS2?pwB{59@rN6odAe&70P)AbX*el`raB%UV{i!q<AFfIRTuX&uN1Ly#Zz#o_Q!o8A;279A@79_?b-MwaUiImDyn_U&}CJ7ILHdkr@Cy$I`Sjeo(bT#&CeTug;0gJol@zxL$7r>Ol<1PxMHmujiYy&nw*`gJRnb6Zek(Z%~53jbL>mavt@BXL+-@&+!2_Q$+Hx+Mw`AR=^6lQ{K+vArhd53KjdUrl6y$&hle`iXE|+;fq)7bHHM#m@cdZimEL_O~p}@32@_;V<+)eS6<5GOVNL5BV)=n1RCAB-Gm!uj+$HkYHnMuHK_53{>9g0TXnC<!x`B>-OcPs%>BW{T}fm9lqxW8Np{moXkes41qB*&kjD*xYm#bjPW~-#5TRnh=2^DAJ>dLbP-hMhLW%3c}Jw9Dtzth$zl}$s^<N?8qJP!x+0FOeP}X&gPwEPkavI9T!5HfBuR^j&sSCKPW1aKkVg2!uHiyURZr3+u<q^j)>0NZ-%XW?@EsvPSh8Rbf_{;Wg^-`L0b#a#Ee#qO&ckTJk_0RM*i9-w%ZYEQ1hbLR^bV!K;MoB$*ih9^8Jq4ZHmxPph|?JChVdY)hIw%{$w-kuH!&}9;F&+&LxyDy%J<vOE3hWXII%F^ULLhF+j5xYsWj+S$9x@^aDng4c@!*~>H0v|;toqN!a+C&X?ytHWclWX<)(P|4m=E8|KCF+s`74mP&%^=N3UyU`nV~V@q3dUy%&2`8{;RDStX7rEaNhEpeTgBQZTN5v^>YhSB2j}Alrsh1CNR@&Or=$#>HkQs(osU%{BpsP;+>)aPmY^`271zv^FTfpE)lu1BRe!K#M$CxLvN)82XUlES$j_bZFgm&jw5a*OhxRN&D5zMm&a9modt*EKkp+NES+*rV36>GxE!b9yqB-f#R8VEFg}r?l==t;bB$_8Bz%Xqa)zeLbk#!w)EW~>ifs7dyxdfjQnl+Up}f@X&NtQd|VVJa`l9MYc7=%^UScW*Un%x@rqf%fre4=9S1JwMRg#=zbt`ptAQ2^l{%ig;})zwgsA73uxnq^z&!b}J7fZb<|`F1=&T%*p!xf)K>@87AqyV}I9jWTXgAaE+(^0Cu9y_MG?G(FHCZ{ps~aa52+v-6K&MMjJifEEo=pkSvOUqn^${D&x-$QmXu%4yf+g*rMn-|57wH|9O)gFZM%FYbu_EP?B+%(?DcRk>i$6)g(dhkb#XX{MY@!`w6=?*@NVAn*saBSHKtqpMe52Jha>RZQN<?A;V}E_tUyk)|PDq&tMJbOwCgLT`LjQHVWiMn$8SLK6H#0S<Bt;>AdtB?KzzjG9PG6{cVWK>aQ#FS#lKx2eAN1<hA)V;t9rYQJ*~^?nJ75?za`eP&#<@|us{H+>`hpt*BWc~yU^bo34rus{sKF$>MedJeZb_XSj&uFz+zV1c4;aC+H4mxqTT~c??2P;FgV3@XCAwZ<qf%utTVJTzpz0k@I?FrC|FV-S4nHC3H?UlPkVfxgE$xT$g+J;aRtkq4BWi`{gmDWk@nYRwqxNB*A_9Nwy^7g0h^)94$1VxMx^D&`y>Sn)1P=|iQB*|S^`&a&Jfc8;Pbj<)?ES_lkjY%BdDGKAU?P~6Yq~&?bj-L9H0?d?dF@%O0dM=*8G;gJ1#L=y`DU)^RNPGdQ3wP|6PiwJkQ8V;3r%R`0=I8%sT9lMCdO$#Co0loNh-jBe``At^F_mf>T9;;bcyNTuupSR%qi!ld@b6k!lH5fm@%vw*B$+}NYP%e*WGcY{k-&uqp0<ZvxB4?Ru0vxHqhEX@|*C#oOJY8OPK7Q8t0lf6O&`<iU^Iu!5!*-I;#rI+=M}6Jbht~YF%nXH!Wf1Iq{Q&*O^(U6{xi{cPU<L1YKMQq*@M!Z(?Ralqc988F`SUc+jGjnzTj{jC|Q_6&<;4k>O{er7YQ&OQEMbH~zZ=b$lR-@I$%kdHzI`dI9oJ+nNs+F2H5j)E~vd^2I*QDt#}Al(!UqU^`d0L*u~CJ(JnJqg!%NSF>aDl^-%07kW^W(2|y4uI*_eRa4>A>ag~p_v{Bxv(epygBUqJCr`UbiD9CF66q2m3e1Bj5t2L>Qcmak&G7jJ#tFFP)Ni&k%jqM^PaV8hOB7~PI@eyp5RKhBL@Em<0bPKIA~kBd9ed^EH0FeIfVi+2IA_-7w4pw%M~llGLubb-^+E8|71%R)ZO>v9nW7a8)A#WjhO^CY;HrV7x!psRK(D*=wG<w-mhw@%1lwI$v}RS6Ud0(9Kqxc>8k;aLNfv&AMkaR17(ym~pn`%9&9bFt3Iu9LYBnm;PV1a!tQRg<JwVxxGVlIliJ<A`6qaQ3NKIdGvsE%!bt->w0Lty8<ZMcF3{BED#p3aHD53`<^Yhtn(|KoQ8CrKwdD}}oMSeJzYY4{-J$gqobS{Wy4XD}rSt`J6=<kq?kk^evB5KIRSwg{0uMnzH+7ne$W_aSU?ZkXxn3%-F8HkpZ$LRAD)R_)YPu+eIXjzcp=Rezn|E{h1i(%iVGUsg1)zj7sRO~)XFL<g@pd~zdcLz(OJR%8>%3tyK=GUCO{+Q?>S_4^R5nCG|C{0OC=la*GC#)bw#ylgHPJXyqzs>PmGhfaYiQHZH4*92}7#H;mu<Azvg9|pZH%gctNm%iOomx}4k5V3kS-k_RFo=3~Ru_xi6XkjyY)@P~B$8godQ+{e4z{N4bs$YGaflN`RWM8<_T?|UaFwseP23|YY#@1YUx;oz0jcJvw`y1ODWJmOzS-f~6DJ%r5`&^+AI`S{q56q=ByUvbP03&)TX}g91=_~1P07Wfzp}Y+XqAJch8D*OOxB;3&|KC@c=UWS8jmH49t#4^MRVEqT!?Y(9$~xmAI$QIP7<@#l>Lcf_4~KV+$i%C0XT2-&ypEZ67_BPS9ltN7tAYJ_2EH@Hp?4Gb!_;3cfg4v1L}Lel~htScl^~LLk2d9+I(^kTd$)KP~3u?r1YI`q40m6m~a4K`Aa%>(#*o~)k2R3ijkY9A{)OVZw1C`M{dKKa4OT%hU*C+Qfm1-net+oMzCCk2B;2<h~$*k*gSH{J0Js~J?#>jfh8uPVPlpApUBW7kx<`6p<Lsk0f=#qXBU#1GFm7C{GmJ0jGnJZMxh$Y2Hl?kV;S9L!2}Z!Ri#fb(lp5jkN0p3!>RgAupB{7IJgz`v^Yo6R?kN_7CDVUm_^2WGCS5z?*dJ0XXZ=}^|)sx+#~dp<BErm*fj9GDQ@rkg(xo62YtQY%24-?RcS<{q1UNdXs3>y-^T-Zrk7Cai|NEGNEfD&78w)bE83yjeK5;wEmD(Wq-O~RYJN9}5LpV);4O1^Ao~^zfvb@$JX-X-W`I)fyC~5`D}V3^H-IhatNe26F(Gtao=Zz72}9H|ma1&4f)^badCfp`+4kWS7l(kN$ZcGT{z)2pwx1|#-2UADE!eKYyXZ*K#ig9sh*CIS2@XYY7kssjG;UimU{<Y4HLUS71O6@I;3OhJse(p_a`^E0Pe*u1^n~N-vp%F0(NCOE3gFN|K@&5jh(Nd^Iix0X?K?K1lD$_dd{_O?Akx-1i6OWVjD}aT)Segz_GB4#{T%n;EX}lo4v{gGRq?3_(JXhIq}AgNk(sIT0XTc^(|HU<T4}_&c6xCk4D&tIaZ1L>&Zfdsh%@lFZqtJJiz!A8(5$>VjJqp+f+=7tH*|rpMd&Celll7lI30GW_VxGGwZ>#wtg}n_9a6w9TK>Fn1D!QE5FzOT5j4x~#-t1eS_zODdnVn%LBU&^ggFZxT0A8gVW7S2klgW+O#8vw$iU5!9XmuJ3n)o^<kx)=Sl&eCy9a`a_n&iBea7YOm#y-|jfs#w<vw?sQ(MEYUPC1g4>Z83_UG<xYjvt=y>nEdKAO63H>Bz0_2zQI;2K9Q688X>gP}KS+%_%*bURpo=O!7^Z_r2ISLRFX1?8Y}zvN&+Hfb09k`9rsFGAvPthBq)<M-TPVqRu9wx%J-^$<rR1>j>w>mDGo@mlwhhFakUNeg`HKs^VEGgblu)*mSUGe`PmxUarx-!m+bqipT)nIDr%@;)H=;;2swplk~2o5)?-?Z*Ek`t3pOOV&3Uhsf&CSi+E$-SrFua6BoRcrrQ<32TgQvjKa4#Ol5b%w6|QjG>&tfiJRyCkG32<&vUTpdwL0-Lyn=fnYocHh}$KUze!OC~?hUT=2v&=w$LKJBAirglE`S<%oYucqIxj0~bW0pqrZ=!XVFFBH-kfJrSDx-3!1^pcmD@A9JA`YT<^y3fAtRaHb^=_IKmvW5|vdb#mwt)Q_Du@{+p=7Lgc36WkrpOk+aw`BjO%!9;^Gqs0Il)EUGxDC>McbWseMRJ^!(-eKcdh@omXe0V-6$Zkl^bH0ImFSr0X0dvcxb-pePEaoiqY>>+H%t7mYJg9Pw3M^U;7^KQ7j3wJbztN(*NSc9c<q?ty@nECqD<W#sQp-fi4K<ii2xonb-6Uf&)(h855Y%53JkkYbGI?aInBXv11G6LFj~l*=u8|d|*Vb^eX`;6K0M_ww9oqdBt3L7|XZ4RH$xNEwF9=Y}$JRUt+WJHJ&0$1Xdy<|8dR79G0fDDa_${m~50iQ(Biau$B&0V;gBN|@HOrTxgPx}Umkt5$izKHhZ21Sv4&WwjrxOlj(lmPDq7BIuYUU9`MN&FdY99s#c|lM#GM+z{k`MF!cT-_!(WhZ?!P+428(aY9LMp_i4oJ9p99dIxt$n~-FS5ht8bjV_RC}JHP+eGO?{p0KH;35&A6k)g6k5KCIwMP~<UZm-w~A>(oRo^`EFJ{U11^E~rB3W)-8<7N8<hGgIBB(A6t5<!r*~9Rn1RW87A`bN*$J?ktN<eerB@Sb;VSQb39sbcKHrVsl4Q~2o(hdFosT0d=1yc!hTsa(OYRAPO2-MVqX>c5X{tGf#dp+(y{ZJ`kiVCa8m_pv6u?@}BsdQBk*1N~`v(H9E(|w5>igE&*RsCG4GSx&kZFKC_hy9E@}|b6{)lb@`xD5v0AsXs5Vp^>67sEfVJsq=Zpio|3(18FZ)+nljUi#I)G|5}zE;_Aw2e{+9BpeMAZ>F%=$Ip9X@`@DXBu!3QYIsH<huDXX(`TtH5%%NmEF#d-dNZH4@s!8o_zCy)NU;b5)EI}TObX8(&a)a@X)1vARo9ONa$IhdpJF1hz?_U6X5E|MJD74mm~BqmqKbED>*<9O8MI{1>&B^<-nH#@AM0~(m^<TplW5r)}xm~7a1H$L^7qzF$=X@4jJEaHwRtmk|0U5)KeEaoPNYV|EGq;sNvtuj!3<1?Qz(9yse=m88m?|fC~qW0RX)#8D9inZe&}!o(Q@BAUOkqxJNLNK4qg!?ulJPJnoDDlNpQcx%ahqk29TwCU-Ir0D&V8A?P0wVhVR9#;W36cg)<_|L*~a8Roe3dC%QI93pezJD4-m50;MtC#sot6RqCw4idB0k4C;$@$`)F3%8`EE}9}9opo1i1qc29u^W8d%R}JZ_J$k}eWT#TjG-xn>e4qI1yCphl#Z#q74=*@D%|*eIkAm}I3JSu1Mp-Lb{S6%y;!07wAh@U_mzKO8T6{{=cr|TeFeH$x$dzYrj(4V1X4@~2)~uX<j0Q@1C?}p#IwtV$wxh0Hqz}U(e;RIv`~e(CAXyN5f+Gqox{cuY+*9?!XYZ2zVn}uaoWZuX)ONO!kOQy7h5=<Z&f@+rwm@$(z)<&Tisb;V)UyiH!Oz6zJewPto^@!B&;h4kl+*cZS}<7VXQ#hiFKhr%mmYb#sdKtk0@omU4KfLWk^%wJHH~PpVk!_-&S@sZw`(d=l~EyOQW><Ch)DhN(&Ou_Cf1I;}QKwHPRah72uVagx*kZbi5J}RUC8Ah;U9X<B<R1QBa0ITrHEzD9RCphQGe|-T98mdlI_QIGC6fGblqY%c%)?AVU&87w3_9gS=n-aP&j#^lnmfM0bc#>u|Ufo&nGacH```!tCK3;Tyyn>*{L>ie|Iebm+Ar>ca`ye#h$bw~gy6n|ny%S$s@)RzNN%`Xc1;)#{v%ZutukZ`7H4x$G;=_<p0lSX2Val+59i&<?^Ok~<??YqXqcyJ-qXK7&>JOup4Y{9W?f?Ok?oP#z!{&lz9@shk*pfN6BwdQIu&5mY;T9V9G-4PhS>5<ku(>lD@D2|y4^ce9v<d<+U9Ng~>Z<;QsF3cr}EGH`%(e#25!t&}9EH)0BsEDj|O*^~jpSYLr#UBE%gn)$_#_`nA&s#y`(KU-Z&rPIZ#J^)SF*q{vw%~qz>>)>E3I3U+juR5@nde(Z2Xh!S<Em|Bs-U1DC-v00xMP|02vvOMnXIPT6oAWO!b7NvaKv$PSN@vXfA#VsCTprZfCt_ng0!QaPT0x_ylz>_!jFz~up?3}1-dTsM4*R`c3JphgeM1f-cmD)KJQc3Z8I4M3iUCUB`2DWr<>*WnKO_qW^M_nCNsulkV43`}i9Xgb@;3-9q!{O%&au+*)V?wAxaM6IldWuTZ->>-SY2vBYjvRWN*;FFZ^ePZ!O-5=So&8cY%q9u$YJ@9w0446S4^JNdAgJUNPK_+g9mo21$z_Od2ZA9B-alCeOkmP;_tC@?O2vpXvRE{%l~D|>Kf{3s(+<FN}35O4QOi?#4qko8NZPcag*$NK{8luP3Do2ee3B=6poDzP4GmePVftozz0kdwj*HW3at$i+7iU9Dq_-k$hgHyh$TMPIIqVvlnHqG@O|vfXaKJRk$+Zw7t>{-!^L-4t}6z^=vL}Aq&s)WLmYJRs$wDP+1-d}eF!bOB&VWX>6M4C)jbpU8o>AsW)12T2B*Ye^9|^YLXQ5yC;7kTVVs_^Bj$vITQ-+|>FzPnaVeL7HU(R4Vo<X$nU2L*Jk6f@!OZsBJ2=daoL3|c#A?-%e3Ra)2XZC{Ce*MPUFwLMEer|twqT1apIoyA%s~SYALzF&um64yk?A9Yn;&OOo!kwqY=a{EWJYYksD;9us{)7X=s)oxupcT1aMsDE@#t0aDQL%%p+D9Ljntz^z2czHkUPx#n7;NwQb%DEg<Q(aHr;#!%A8_P&gv8R!G8j3nSzrY*9S)>V$AVcxu3Xd?3$0*1c|Qf=;E768#$T?*g@+)khVN!=|MT}a|fA?q44Rw19md_gNAHN>+nEqinj)0FWGC6FW95Q05wF+uEQalga{cWyLPz3mQ}VFa@en$!{r*W3vsW`JZbw2E=cJ~+q<+t7QnijJ#iU{{y#*bwko5W|FuXGj}6Z?HH`jF2wY5b0KRRf%nx8yt{3G8rE7k;?KPh6SwJmN@dQl@A(`ryW?2BEoXY|;RcHA)csg`&ocj!ttm#*e;wL-`PlW8LFBSY-rK0)v%)N?oqdyIfW%nxL5wFy78C-zkIA0{F%?jku^h6BP38NvqJ#p$LZGYZmfni&bdaOy%m7_BL3bBC$CPM>%ajx?q|NWL5ha~oQSpauHB=Z1e+ZwEa(=`X%`1J*h_vAnx7dGzcGy47EuW-7+>o?SIZ;w`vWcONx_b&Rh`9^vD;NjLaT%XKi{()I|*iiMFIFMxn8WEg2akb)K`kUJu2$1%IKWBT3WNGcoUPqQxdz%HxA(8ev?S16?;gaU*Ql7n{e_!pzg6O?h#tVNvy#PU&#&_lCy_$7+Uzl2Qq3Fk#^msd%6@6c~My1KgzL;A`WpOp=_k7AQtUy&RDHT|xO-|^+cqwv(t`XTMFpu#go6r{pQrSl4z3BhZv(~%IUow$2$h63uEgp?MJ@mRC-~=mI5WrAV8M=6mnIWV(j9t$}hRQM`1b55TLp@LoB#?N%e0tN>cD{m50LJN9$43_W%+}wWsBBy>y8jq~i~okA5u}zzimHqCkw&CL^h!ajab0kZCL<R8B(~yUrqY%3_%9V#i_zJ&t#bfO6bc!ZU+V{8khsyC93!<=Etf{~;YJG<@t>BE;j(a=Hw6{?D-W_x%o-nk#-kcU16;+`j?$7$1`N@ui)w~n^kf#dBhk&~glA<54h&rn?i0N443Hh;iMHO-{9~NGYd(;GQ?QlTjbcj{G5FNunm{UD*oFrT?pNO6X1JW*SDgIB(ZLlrE|_$Di00TG8@K|n2RMklcg)vJuun`KGBp+17Tuj4JwO@4YlsO=2G_AzX{xTWDe^983HuU|t56Q!#=l%*3Sy;3?-6teLwr4c2>q-sVsj%i>LJYYX)fZmHqL|@IsOX9T~yV`-@zimT>5nvxjqn&?wl60QEYU$XzDGzaGFYk4x!wh1#;C8LA>$&>{e+e)m|D@pKdg}IW^x<Y1FRSSXuI!^n5O0p&W>PYjK;y9vEqJRc=N?boQ;-6X08vLP&}I0=6zmt(r$(k3f*~mco{rOundh33$VxW{P`bXR|vXg1_hB9k%nMf<Xz9z7k0+mn&TfRqt8yn$N%=h!?Us>-a&d-F_pp?{C=<#cpb``$S1+qfqKw>(8-85S_Wh^VM+>Q|%pw7Tn*M1uiqxy6sQo1gNjg;Ye;=*czj2@EQ?}#q-KcqGHR@48McosQSsJc|F6ezbq<)F$1ui_#vYt&)^RVc-_+NaSip9wat^(!LZaw=^f}CJrQME%4^6{#cFT&$23x{fEq@Fzd(yoHS84UKtS>#pKi(U!{vZQeS2))f)>R}^6u>+AUFW8lNIHmk??Ez&Xq4!NjY`N%6{6@&nFA=ETSxxr<)#PpWd_7k_(DuCjjegBGP}N>Ti55!3|+bioJ>%MtyV)pf9x1xhS3ORPF!vgu4dsE;sX)>L%!1uo{2`mFTa~F?5fx3pVS}L$ETF2h+W)ILUKp<169C3;UN9Ny~P7le@h`QD&kQA^4u=3TyQAXy>7(9=n|ZHW{b$R=%jHW{I?M8F!+HJ=glnPhQIHFK4p?KrCJ~0*S02w@_IxD6i}vK$HSd!1LB*Wi;yh5W@w*pa)w1{NuHl))b0i{QuuX#c7uo%*i(LIP+OY@1RacYSoccZVak;yj*Y;CTMnWT?v|qY6*6{mtncsD%84%dCpCI#Y{?!##T@y*?7T@)*GUZPIkq_o2cL##-#2!!G~+{-1Q;<0v?#OZF|#wUYkLqSj-nwuobx5%O_ZplX&hK$b%-@gxe!IkFjq^k};mGauFKH$}1W2ytPfp9bujmOS4jL1O-2q4i#t+E=}fw*1%8b8DtGQOrSMNP>8i-lIQt$KrA#{nPRT)ecCs|rJ(+RfBO=UUb`0TtZ0szd4-+t9{Wi@9^XXc70!^6pwgR#fqJWL8556t;l6)UCLYR3X5!JcAp?@w#3O2RXR8=VyRLk$nkA;RKlF?!N5CnZZ9k<44R6(F8c3;(D#}(Ic!4)M*U90isHz-}Ae#W!yL+v+VG@8}(jWk|Bvi7|tc4_ue&W{v8rea}Cktph3d$D*f9p!gh<Sdvl`BuN;_~e_$0j5GP0$?+NsEA|4%}0nxUe>a9jiiIVy{n`@gZ+x3EWU4^#|%%x3<^lw~Yg<ef}E)0*vIe@I07wy*JdP?8aJdo&yy%%jQv);t1f1>Ff2L`61vP8AUdFe0Dp@vPOiI=4E*_9AU=?m6(^Q6v!KsjVHt^`moCCayVVHFg_JHx)Ds7Gx@yk-hAEj=4p&uc$~4bL^=4-CaE~n5<@6^Xyj_o!<W<#CLaNMi)bfLx`h=sNbn*oM9ySaFkV<MGQuAXxuNMd_=o0LeeK>#cxh?Y*Cl}rOfP-j@VFDBEH1Z$^8`W3x%Q8I!KnOP@-?l77Y-1j<U$CpQ>cGPeL#L~Uc2JEvzV5UCTX3y4T(@i%L-P>pG9-InPpZ3)X$Ve(ONiVdNr7#32A|ayyn|sb)}E$94ZYWbCQy$QjR*+>jRzak!j>>WZH%-Cb8KI$CzBUN{6e`JYp4hL2gCMM3evFxHB$lt7_Y6X~QfWX&PD!1~rs}*!Ran#V{*~aV@4yeJX?hwVG!l4C!_1g`9RlS2?ocM|=4zQX$jrFJYvOSitPvDV1k1aSFE9|3&068TF4c&0$aY{yRE1t#0vph29?G$;`(Z<R?h3*w;@dbh8Yyb%PYuF(yD~YV0AE)DCv3f3X6sB1kohb&J)$q9bdz0DqREtL}AP0(SiGrKBVa4CUsFJ|H6N#cl!V*FHASA}9S()6su*+g-G=3ZHG|41W<OSJqp7LJH=C3_wAPv<inqR4xEUjZeT0{uq!)JWB1IH0g;?`riCpe`AH|O;$sofwu8}hmw;r695mFwZEnf&dIn)hx9T+iVmulq|ajh(~d9fPU4ktH>rTIj7n)#e7G9iYEX(VVS;{Ga1phqu<b5bqBE#SJ5Cg8<+|BG@C5KUkLHxhjPnWfUxTqa(ZFsmD&_AKQ|Pv#^wjXDy+ANhyUx{`6+ilcI+-}U6Ucp7gQ5mhS_su%>QI9eAE@rORm&k7fNVNjU*UEkh&~o7?)uUmC))5OD8+Hv+kpd@6dkBs36TTKH{|yD4+#6KmhkYd79hj=Jj2m38J%;eYL&Arm$FW6d<p22L2e|xRGL6j0zdT1+4Wz+j!@a^_?o8Qz{j0wTJYc<NRLw9=~3UO&}Za!2zRYNA1Jw@5Pl!xxvKrNRUG#U1S}x@DEpz$95|5f4kN@#Ua#A|(UTrWJ9tvGIpkthiw$@9WkzToK0BrC)hdwxEQ}02_4YBTYf!mysMzcE=Hu6cm@w=Lb$^CT9(O}&MXz26QIK-<^Zh_&Bx9XRmUF2eEOR5=^T1#K&IwQrm^g+SA7cS-_|Om6dqs3jIfwdPsh-6~H0se_febXqhbAqCotog8+Mt6obKVDg$D=hm!xk#(KkD75nL>Yj27IDY#_pMGn}Ta<Z6v>aik@S95Gdu1#O-y!>{zDoiUZv)eZJ@-h9U|DJE*UDs!(JVkThi5rt(BF<b$PFIvyDysFxQe7gM~H=~dl1F9oMO4Z-J!ME9)_!+qc(!qk_|h&_5Gr@r{*&jT>_)v|&tP*9>*8u}g(JOXJFRkWEEji$5MAPeJ!K?qC{f|~X0T%qy!-`r0j`!O&|vHjxG`EVx~YO)K<qiUtiiIbw$Z{#u*xMILrOR(^m0MsXlg=9J2_u7%6nAiQFgPDo6e!2erBZZHpM72qv+q`)?)Bc1<XUSW(*`WU*>=NJDpCrJ$#Q+yCi=*k~XFAAu6@^UrM4iL<jhTM9qha9yl0DC*JOGvxd$)e$fx5??=xZv*X{bKUU{k9{GJ-S@?A#Y{CD^$Ci;wUyH^qAxj(^jN-W7jvPLBE(u+Zycx77Sqa_{WP96Ye-^e}R%iD15|8UhuHFkwz{K>m~oJ5`8tRnTILNIWx7)-_&A2=nSvweKE?nh#6_3hzI>3HKNq(O@BEM9Qx~M`UsBi>ABvj}+Vf$7)o=j-VJL^k)Dp__y2>C2o8org)_%t>cLA1PhtU22E3q{bLuZGe<%(M(-vdg`SM=sQ-hEPxG+1k_-8lgXz*?x)dlIP6#HMyE(?e{&AM5P)MVDBPcgBzb)yG;lY)0^3V&1NjE^YX`D-Dh`^fMB+l>&Mc`#>xD!-IsgqbG``MdVf;pCik&z-zP=V4(uqAv%p;$OHT5<40aBY5${{&LM_nvacIiW|uRm057He5Uj<7K|VjT8BuBs)nj!=+4Hi$}xF!XLm4^ZzGE1n39%V=pV+BB#ohFVf<NDa@*gP*{V$?aTX0nN#J<aP44#V$LombwGdP15uCRETG)RDl+&5W!Om44lw+I`RFvUOf!wjb)40vk<2>wBK`){3D-#lDw*|@k1l#znG`}iD&q6t=>!um@{4I+KtoZxy^V>Yc4vF^ur=a}Zhw=1A5zz$leg%qW_a~Yo3|CH<dyn{XzX0AN&ng8sO)3Z7%OJ-?i(alec8Xzn0Pe7o}m%}K7e%n5(!<UAk0OBQ$1MGrLKcVPQD9_`%dz~MHmlC4@=1wP#VK0EDm#2mc~RBhiDabPkg*YW$ApJUAO2Rlm}kMQ%0nCi~6DY&E*x0OGphgE2#ed@)*R5kg(E+i%~)z3f{qJ=n>|(+k6A1D#Wp<7GC9Hl@>HW-tIPwXkWOYK_L&2*gy(+{J`lUUO1Z1IM^@aMZMbcysZexG(XrsDeJx==u)^}EC^oKh27fIB^GPk8<6rTb!s(WwZU*Cu@|GfR3>V@tSp1_LtMgBQ%QjKU6J12K!htbY&hON^=Fqlaz3u|gjK!fg>#^QUk;0F>mXrx3botWrLbuc!4xWhLluR?ngRxuDHaQ{maqj^r+>b&=U%tcTXY9*ta;bNX*16Mp#@?nLw#?)wi&A@f9f(lSc8R<WZ!+|*7YtG_XHH{lrjd^1fYLOX_^p+mmCZbmR2N9=Ik%-@xW18{8KO`GIM0#A~BYt`{Fx>cTc5qQh0bH2t*0hVCm_`eVMh+X%-R#9I6a5Dr+*#As^-`qWfV^6OK_1$@sJsJC_Im*2?-oeRFNiB{DB=NhewN499tK12!mj+N=Ag_(Af`c_e@=W)9TA-UnW)SUy?)0Sd)mkNI3*b`zjLsBZN&dztiQ3kswStJD3t3B2OYdoV=(y*11g&)xBLI_31PHRU3yqPlf8Otyauh+#EGfSVDK02c8?2`wm21jKE+Y-3Bq;J?`2d-%O7>_73T3C*G`9dAyVgT&iB8G+=AFxfu>W8JLQWp8YlCRYD$XsaVrQUjmX(+L+0(cy`(Cg@WP(S`|X@9;^*G!RpY`?Bw{Hk^2)MgxOH)-zZIRbtCODr9`3$~FKPIawRI77V{+$(dD-#!7&bS@-F;;efTb`VfhhI3uF@YX-`@VjIA5NF3G=<?%G2R)ckfel#U&)k@331W)ajzUC!Vkb$^+YSkkb&E2(=rsdv0b~j8<;8ggkmN8Hs$2Un9q^A{6L`~HbKOk5t-b+F};n3{~)Fp!~g+m*~cm$kv3<8&85av{!<X514EsC6B_R-L%84{1N+&k=S#A7J!(4NA{E7TrL7;FZp+kA{N8`QKb_-))^e+jJlv6x;{Gl<NOcgJ0sN(rfkD8l*meL~gT@CjVb<1y*2ZJ4siJDa;jXNoAwi-y`eU(A9El#xYRnu-!W7U!3WI7nLOM^xGu7~@osqL}YRy}-Mg4gY3Fk{U2F5EdlnLC<34Av<fYbKr=0(!gL~N9|;)*^f0*y1644<1|t}Vi<w`L1(+`xdmqQnxW8orn)AX7=gB2R{lKx5U?QqOQ@pF>QT@YE(flT!p{wV4#5Ey=^>OhF?(uU9AVwHN&p5J0wC!plap$xhssG{6c@;tTuczVLmlfJKJQ=eMlA)2X$XBR*<K35L6?FE&~&aK)_>`D(H#N2#>wfVkeHe0pyYY4kMEd*<kiEKD~Zs|+~}TnvP1*ZN}hsP>uJ%OosVFd1^F_IlfDI#oNI}MZFUj(6?L?dM>_jD_z9EENQ|SQ5t?Y7!v)qnvYTJOYAK6f)TxY#j*w(DqhrLBHfn7Dc(97#53it7!6ZtIPB_fcnc9XR0)lM>qOH*xp}6{_#?te(8F9~)In3q);Xuri2G3!RgGcZWnB))Y<CGNIH@Yw96bQ}cZy2RiD}NzBnpF{%p>SWmB5#tg9^CQ@akDLUU8+y2vjyL>C>^1SNAeU+_wUVGv0dn$9(CsLQ||e7qB3KJ%_9dkA)XUV<(b40|7z#ou?NK3a$VT_dq>mAr9g}{rcH`RH)&O{q#;=uVt7P2{#a;m%s>2ifF~i+CDMt2W)tRmE-#db*Zh$cwbyg6WRF`S1da?I$xm8jrhEfg@FA=Y6?dz|4P@aTjhUN?QH+`xEBB0Lw3LFJCn5Lh6%^i(i6y!nc7IS9;L<w|Lqxo2N^85BDp+Q0!B=BsftIqa?Y_>;FbNq4K0ojD_6ZbV5|WrVF958)4;bu{kFJB-$1Zzs^CsUCyfk7C)(lzaYc;OXUlrkQ#qp75f}gDd=z4wYmNE!WLqmyT42qPJ<x+t*LYcWNm-h5iyQy%5`CA-HacDIzWLR<AnBW>ZSx_%P7dC)ef#<@-9sjuXX4ZlBs^(#?p>KlC9R=i$SLM3$l<*;QaBaBa!S-H?kSQi?>dF2+cLG4r)pGoxcwoaqPrm27Rd<`y!%W_%>GlhA35XVztKEfAsK6?L0-hd|Hnw(YWm<~ibw1&$;*S1l=8ay#aDi6>_u5-%S(GjUNG*&C_p=7i!Dl1YePIH$=An^W#kpC|0{J34g&NnQPL(?dvZi0IWl7?$9*o<aoHpgGZN!hw9^O6zfk=nij|uSN!?++XlihH%Gj7E*J5VoX-z4eN@zG)nQG~ahLmFp+iL-`MFy5~oOHtE1Y23A=ITC~v6-h}#5!;K`mFu-E9?zRm+;ckD9XXSohJ6o4hZ%eEBeoYDz;xF5hk5kBzur%A^W|7|!cf7v!*u%@VXTr+rqX~4W(NHuR(04>C;ZMy02%qhgS`3CGqh=hBcn}C79po2=~3bSZGkw0Sp|bZ=|NB$n=v?lneZ8*k70og>YRLux{7Kj0V+$1s}djzy>-dPpVQ2Bs_X(c&<N2ucuM1F#A_iQw2~2fT`Z}~+QY^1iAG@q!(bpuE4&9J9{TJhBd8NBK*5*t6f*0YjF{@C0FnK$BG_6`O%?)lj<hBg&sHsIq7&&9u(jzUP_N%O!3(?j87J*bskwY$ur4XN(i5F49GTnWEUu4w*I=C=3UlhArnWS2iY0~<!q?dYB|EFfqE&+u!OJBcy0*AhteIT(6b_Ez4ok}yL~~(PLK3tVt{VvTc!uta{U88fBzu8qF&W<p(28XfrVPiK!h-=pN%gL=VXLxNWlJT-b1jXd+=PXz<(gmzg=fpalVWk$F85eq>69-d!#(i`N(HJtCajTAsjH#|fF8@*5A(Q*$1TZm*xWF(TM%{Q28h-Cwya}H6-o#}!U%cdXGVBjSYt!sSN~(qx7DjtNq>5*Bk5^#P-5HUlt4>^dwFbw0b&ED&8`Ay#LqaQILuZI31O*&k;~xCl2)?e!e|m?d5Vm`z@ws{2%2!EFz1bue!h|}bU5d{8QmIf7$zJb`Js^0l=K#GJARQ)h10veHG$e2(~WxpWLEf57;HTgP)Vy;_G+g9Yez^S!aI$(l-y_nw}ZJQctt_5jUml^?ccOoX3io1)*PV%8Ge<7X<>HYv7AJ48%K&m<$NTFj!e%Cpvc=w-lh0B;!s0W18#qi^B^blC)qd-*>MI|ry)CP9E8<&bFK#dg|yZFTKPMseIq6h!7#VR$5<Qi+%V?$G6+$<mob{K1x;#j?h<DOGYk;O&MkM+3m?#hdng5-!L_kvHLP9a54CF<5;_Q1g_9}!hb)C&i7F#n*drl>kpQ0}n0^+)p2;LOOorQfVa{CqX4SUOwwuu^=JAgk=vMUAIXmLyKUW6aDi2M(y*qHC^#9)%@RMi+|7*d=<|f{KSmgBp@3Tt9H2{<CM;BtZLtCnP5@^NGgLo(kf5w8Lo1%`P7y+(lr@*OfI}Zn;?!h4vC@E3+hCfB(m7qP!;nm4@4sQ%+HcLNGN~p%L!(vH~q=%_#U8FPB+0|ml@TbW!tE+;N>TqXB^RB~#6T+s<h5IrH<sxArJwMA{YDlHlFJLWRF~g>QK~-{P6A~;a2RU3|zO1o2Pb|6VE3wcD3T{cCsCjM9t3*x;2{4RYhLRCC*aY;Cihn@!8E$D6I?>&53aFd%&@Bxw5+s~^B;3u)l$7chMNON~acWBT-SN0N8P^-Iq@=<)b*OP~B!N&5y{$!11(O0-t(-N~v=m(Xml?u^RtJJ$c}HLDIw2p(EkAy;DHo!K$K0L?dR&=2_RLQ%>yVx9F{!v~0G@W_p{Wp)FhrYUsm-1hnx#04e_I6x&v8}Sf)Uz9K9WIaMgn@`2U7~~;ipadBp7oC82UK<EWR)nGGf!NAV7p?dqvd{`bf{l&VaSf2$*dS<-=|Z7<MULY6Yq?UCBP)aCt#C_7ROBMjkS5f&)rr!=S|}E-Fut<Kk_?=AT~T!{mpdl3dI6?Erxq#^<r6)Ti~t3O7U)CZK#vA>^~*jzVxi7E2XD=75@dm}yoPtU8=RD}rsqeS$K^lXt42IU&%C-{&2__ryiw(FY&g4O+kC{y(#<QirBmICxF)boL@lZPB+W;%$!*&bb|OZUT4DDNNpK`)s8U6roys&XGZIf;~8>#Mg-s&-1Q>sfKjG4l2=4K!kfR)Mq31o*ZSn4Zf)=Sy{SP{RwLy2+~!i#kWhSy}$DA&OFmhaCEs#S1xj@x?H3Bnzbe~;HxZ}JX7MP!lIXAzZ&mjnouTF>lQKju#&YoIlM)hWM2;_)8c?wSbNh6070-zO-i=L->)<|?f!?$fCM^&YX;jaZc7kQX_~IU=ZK|l+*Y>FkNMNswyXrEoDTcH6jcPpCSd>~PI7lSC<Y3rrG7x5heh$!D(op2(XwR^ssQ)6=d@=>ApD+-H3(~(unV-z65s~w_<-W&*%2s0rhf$rnIf9*mLSWvtgQonfFG0m<2m&QEQ#A~2EDV?6Q*!vI+jR3dRk;h9C{;~$i<>Hple%u0#m;*9nX#%+=UjN%Q|(}1Hio%bN+;g6=z_TZ$3PsuCW^D4EnV?XQ9wA+KAOf=h*qr_{x7_hDg0O7<|VY4W;iXG~2qyrD9~Z#~KpYd%Ie@@FHFm?8hp&!AK>8CG=RFk7@!<wv_3Xr>v1&PBwm?9M<Qx;Krr`iU4)Wv|jVuE9WwG7LJ{n5C>QBC_mYVOwSm1>_n%}M1rAL&61xUA@wD7(1Ln6FkbJfTun3_Hr<cszRSsFH!Rk*=U)SYcvRW9HvGUbdTw<9bB7&B&ClV5`ml4jD6$NKo4eYNFYW#R5e$C3^8}gg8dl4V(%w(=oVgVkNvM9vv5MoyJ*vZjgv7qwv=R!7<xTXUc%uBhz>5Oo!AD@5xJ!<qM;E@55K<WitC&fvTq~t|1j18>2gvb^{pBzS%)ZE^6wA;ydmBCl^a^V&7@g~{u{_|0hDb%_T2P7y64{o-6-qO=g%ph5hqv=%ZQ)1xjzQn&`bMC-^ys2a87PSy9s9;0i;EWL=iC9AQLlz%^MbI~SIHoO5h^C>uw>DBEB<5!9AiOr@ctQ7yQ%s(;;KWsBj7n0aw#7mioGf1^m6h$nYUW(JYn&Q^#3%0)1Ls$PB_5gp@gr(m?BCODR(M#zE*}OEn=u^kF;p*ywQcO3%E2ud4>*xlqS>pJvCm(`2vFp5PSLzv?G9+HMRqkU~(QSGqV$cp0#Umuc2)_8gn@BG&0JoJ?n2y8ZT1dlYB8w>yd)1BDHqUpf_rk!Cs_*9eW7Qb_no7)?$-b{hDsS@y^SF^f<}?t*+}}$ujJPhUk$z!H0pFKfxFbF~2~((Y#|r7;Me@0!@ufCra_!xu;=;E6o~+T36~K$(8??C`NMJ0EdnZnFh=68}n|e<%hW#1iLY;z~HSFkC+tmv9GWQwE@ro!!(bf*=TSMrCdrEM0YuPCAbAb%Wv`Y+63_G<OtK!?9dKsg*q!>k^>2-vsg~$tTS}AVBj*bNv<9(Au=jpoORl8kf^`t&uI}+t*=A&A~El#d~_%|1HI|{;J6*r2Iiaxqs+`%=o2K(5LMFO<AYfc3k58RpWj(rf;aH{DeZ{0>xOo&iPkj^_Za(;QW)=@ke2}%yk-+}QJ>==0DM1V8MA~rcS40apcsI$ZLZ{MPAXuYNt3n7h6%9<Kbf$}bgO;(NHIqzgZm=mm(_3$ZAj|e-d=cbbNQXI9r03*9G#XB$&6@SL-=*V797@CM|b(=B&5akMh+f(bhw%k-uX>gafBWo6oe1ClWhHir>-^P0g$*2WG->M+BN|h59WTDB}5h$(kfc{44bxyIVbwq182O7wEK^C47cD2Fa<pRjnbqwru)&wVE)Qs?Hlu|rLf!Qxxu7WB~pu)4H&UE+omlBTM^=6D|`IbiC5|S%Orxn7fiaX=wfEa+jvwcMQ{U@eXkX`c<RPc080Ny9`pt$>}nB5oeFBiP+T=N1Bzk_B?F`DvnIZc*tN#iYY=;F!^XW@%tWNjB8;b6NMm1?>6c64?i@xuVQjM=H#@S5Y~%}*miMcB@ANMSGKU$S{-M!)EQp;A!olfA8HZuJA%E@^Sb3<i729AAf_}7ZFnp+y$#RSZT%k2k_osG#HFXuv2~IguEEgbskE9rnMF)!daLO~7I$u1v1ioeVjO}EaP1*2QN9J-Sjb0;z_z(U&(dXFkL+7I!*(oQanFK5qQ<)+vseY&H(inTH?pquq&vp@-`kTz=mN`rKa0=h_hcb~XCR!wj#=hf1^ew#wtv=Dnn2CBdoWFO@t>JbR+Yf^g6lOgJ0t-GK);v_qt`P@(6w<ko9yIEu*MuTMBXN(%+XJQLHFzr4T+6BPuYHG^g!N3kCDuS79qa8;uq3M{dj0bgjavJ5zI<$?u7dC4kMd=`$IM?ghM}hE$ay$&0u`T-=2l=3@JUxv@;DT0rnHclga#@zSIoG*_6IN{&31sGJ3ucp=+E6CSC(H=AxYel){C+wCBASsyVSD<r55s*4Bn;r(G9=H&^d%nm|)!hXKZjRx<RIMqh{J?iJNg5ax4t)muJ`0>~DtA(RAGs=3a*OXw^?tbdp?@q$D<<+Y`ec?6CzT@r-4Ramy!7mc%@K>poc!iQ5d$CHue|@$(;2zK3u2eN7X%?@MNWMg%R;v`k1T@NtVbl(>L#4Hhl$x^uwNUAoDauy$6-_7{;(zBVLYHVp4+Qw5b6AYcK`1^{l|%a9|3(lbx=xN_rZ{_lxcx&GJgC7=Z-+EYtT@(soJYYI=a1q|j~oOT%fZ&Yu1BIeoJ<BOZkDiRFDt5zH_0udsfu+Gg3L++edkDM>vj^(dSV{6)Z`Vu#03j)yK>2EXu5bQB>MGQ!<oIs+$9p}T!x%Np`!5UgrkWeQ&{-N~$3Ry#zqBFv@828?42^o%!WBBIg4m!Jxbs=*Ol2D>9H{{`X90Lu@t^o9uy4V-z0^}Zq4E{*lfY{@eCLPoKLfz@^NGpviK@K={PF%#D6UK3c4z=Ql5+<-Lh`dmhaaporcDig(!iE3zwka3Pqt(%`h3t6AHv@1Al$km(VIyUBkS4;o%S_;{Q>L1d0c5&kOh2SOWXaq{b#+*-E;cvak}&E1l7md_RXXIJ>&ne`RoT+p>f=T+aQ;m2w_^11ryQ(Q0r`4nM~s?ZS~wJ9ao{#^(Xh)*polKRRa8El138E~n1XB@)GLu46mQ7W5#?U>?*ByOJhW6T!udSpJlDT2bwELRR!7MvP?mg6qSFTd%}4cKK;C&XFwjt)nNwhdrbgKyp<c|1W9%&id983oL(vfHgZ};)PH`Vkg5r)9=yn|QqHT@FYwfwz48j!H3f0x1$P>1*%+5YSw-+xo31Hz2GR%87v4hfTPx#}V_F@}{&rC%;ySt!3V!iD6JR2O76E*DlMK?euon^kbs$r%hjAzN-350S6<ORIl6mDZMLwcJOs@kDwIc82n4~O(80pRH+1A}}8jW+f>A#bZCadb#07LEcNPjkrH8-|(XNVPX)0i}fa+v-0miKE`(5nj?=&_w1c?*to6nTia?WXn;9%C=Z|{Zb~*U)h_d@QZ~u%~LrNE!njhPkQF$>LTMAMP+pwBbG5r8eBiZUHLWH1ZF!FopAxrb}1gTBW8Nl)2FP=CZ|0vbI%ND`cxR&nPzzZlQ+RxKy3*{)06jv7N#ZK;3>D)rVWi{aug5bIo)czZQld_I2Z=$mS0Ur@Ipb=Q60vY;~K;H3jp2`&8oM7W-Bl7K$h$ZqxPzAfGmMr$n@yb^1s|gmu>M|hIzRRlj${|5NHO*#`FC23jUl`<La8pA(bK~kXboW&r(aD&wU~aUY=oX$MncWZ-|LsfK+*f{D(wyqUANkhiWYBvTOK%lSDHMnV!4=mWCpj0CXs7A8~tEn|`k3KkC}i1Rd4{&}W$gfMJwl0wcd+q%Za&I9pK<vz-#>c$Gz6r+T4u`#;jBE3cl6#MR{;l8jwN@Y=GWxg_0I%mD=HVZvEjP#tD&-<{Cc8$5P`@*_62Ybo;=XE^(Ze(-zkAu0{Svaw2`36|H!6QzTMy#eUz`+uC9E|B?9+bqe<yloo7sN$Mp!dTZ%Gl6BptVE-dQQmU~hQbO;&sb^VIvC;v1PTR)z6)tqd$fHPU(pMQkVI1z>)H-WUJ(2UPuvr~K43pkb9_<z9oi%<Vd1zO*z-_HB$}t2b~B~BOe81z(aOU*`L@N9g5}NHUm%4IT$8hg-YIo)&LkD4hL+yOHMT5GUT?#Bri@m)Lf}`U-rnjs4P~_s0GNeO&9oKGnqvE_E#9e_Zi(&n^&lZ)#<>3CS}mdqSuD*X?pS3uoKuTdj3bAV_;qq~H|fZ;Uf=l-uUj%67mU_>E}VtCHY)n6qsJ6;!iqI@_y1?h1dT5<0i)IU$f<7<UXkHloWIvZZxCV{q%#Y0*ccWHIdy6I3pQXxo>*7C@Pf@Ezyshe-^~+yJ3`uUvH&J>a~U$MI^qE97Ke^LfiN^7sYBZ5xHMAR1M)%6a03aHgP=d<`P`w59o5KrCBs7TyYgn}<x-ZWwVF<u!qxqD4a0lW%voDnEz+sv&?w4r?>fo~bz*1yw=`OI?<U2kFAB+h9tn$-8;X6IS0);rRh%uH)fqtwNY-+RXEKt4sL`~A$6*993#xTUn*Q2h+E+l9as~nBCw6&gnlJuHUsBN75}|TB<b5ja@wFc@;O&t5w&3CE)LqD6!RsH<1%_Rd{*_vhP->l#C{Ra2u$Ex1Jptz;X$Jod7Ghiw;VcF@Rwa=+MQaD-l}J#-6{}E?7nyG@<h-Q_z5%F2fq@6ir68C=K>b?nJ3@>lWUciSj^aX&1n#ySk~ltyWiVV38RPgd;##Gp05B2oiPLPm>x2_CCR5ohr9XmGRJfWMiiDBZH}o|Y_gYytmqq3hzSKBd5(AnT9jzExk*Qk8kLp!EkxjJrIJSUAE+rOg0OYa<A+$h@H{a^}8D{oxTRZ{K+z>&@V4)&0D@hG{1_!+1VPel^kgBR%an+W#zbgNWNjVt}lZ84oH1SP{kmY38qHNo6E$(|Gwqn~FOf?mzsR^h@h!uu0keO;7$3loNDX=?yco!wX-Ou7NH=WshBoQCi%!S{iDg*|3_C5volE6KxX|&MgfQX<!Yh+@(8-0B=Ck>2iuK)NQ-Sd;Q&#XXW%_e~2*L@I<M&!iQ38P1HTaJ}Nap;*xPD{>`bA+dov+=v^{knmE|6M7>?4^%Iq4tzO*u^knb{_31`D-`_Ery@ur_e=_b!1vH5Z9q+ET8u>=4(~snJ(IiK$|~LeMaqKRRhqIL-qgfo7b<Fhm6vIWceSUBH8j2aXyVH_cjH4MMO>P$tWQ74$Gi0G-*W6ofB6s#v6pe8Y48mkyskpuW-orAQQKR9~%d?B+fVH0^$4_B>Z!g#x@BDAik#n5vaTvgLr)NfaV!ZqITLbh4Fw&{<i_a#Cj;0D1;k2+#YhqF)?V_&CvGX_$t=w;qeAdlN`+v@pUC4YeD!Kb8OtW;HjMt7ISc(^ooqbEPpWC4b}%X^ByGxTh|t1vn?bd?z$?c@+)n2{#}tLY$^t)5yzEr6ix5C>QYegnA_I1p@2g+Alqeu^fa<6K~};z;fFBn@**)?(>2>jW69uq-OV!^!S&~qg6)u!pIX$m-+rQBzFL#*pg^0HgMMkbUkz>HcB2`iqCuF&>hbekuH3?L;sPYBtcbEnaCUw3;-JI~l-(=f&=5y}sUX2DQ<o?uHMXmx<-Cu5Z}O!gwq2yElpJ~d-q7Q#bR>+cP$eCf6hhN&Sa1O1DVr(%MC>QY_jG^3;d?C*%861EAZJ$B90Zl8%POpj<vMy$fLaZ#dCa>MR>5mQH?7f4#RdlZa#5ZHQM{JDq@?#qx7#Cu%tOC^nblE^Zd?CoT&0)sCgCO+0q(K5!;T<=Ax_;5<#Ou@V9Kk^9#GQjT>TM^t`!&H-Et#Im@AxMh!iMvw41>sIuoj82Ek%&PYZ62-MRdaZJwkfz7O(S{yA4A#Ok>yIwWIkzg^ue)#!-mL)@k^lHqeQB@@n_kKgAjgi8u=t0j23pao#obc{{abmt2~5EB3nNHiT-AqmeBu3HNUIqz4<Jla3X2Uu!v$%TxV)PY5x9r(HHIRZe?3CCYSX(iCuW_SXWyygh3T)Yk_8;CXiupJ}hF9}8><1!Amg>)sMDpKKb9u;qvYghs~bGis{7notl-~>wB8Y(Q)ToPKFiBi{4OrN$w{MYB|)6L6xPIeyGKS3AvIa0a#6)EXjl!moDu6NC^;h*|lJT*g~<107kQc-YFrT?tv4U<~YXa>`QGM1Q0cXl)%Ol#&=KVIq8{rxrQ4U89<MGm?iH?Wnr0Jso;8|oehU8XmIvNtex0uK&wA-)H&uA3ZP8$c!D<W?Hig<B6eS$&UU0v>_^=A-cCRHayw4s$5uc_umX3Le9PFRYR)2DU4rUt*p^Lcydr9z7AD<S97q7?{uLEeY~Jf~zH;T+g!W6yC=QTq2Y${<#5w<Y5&@kIQ@B?^VOKHJMr_r{Z+p=@eU4EHCa8w?o$&oF!{*dpyMguz|_0-pcy`%I%di2;){ddHAQ23R(n;e2Zf$Vp`8>Ft6PyI^|zk5488BGtz%%+WGE>eCy~o3uDljas~(0?Za+z75_Sli2|qQNbTWF5la%_@2vlTJJhtI@Kyo32U_&T?@ze&E_Ru6H804L*;xZwSruN6#aG@y^qGC-E+%i-YRrgP(HiGry~bLFmmn4Ym>b|!K^XEwh*ead3G)Z6837qcn)Nf!Ju6AXR=1o$oLUD;gB*)JTUPtO8&1(3MHrXNL5A?#TR1l}BWFKvD#0Xou&k2Kd>3E|d?wF%y(LYuQ{-Ki^mp$4%dTBNQSjC<QRI_Ug_Bb%%8;}JmW3iQbXmf&<M$nnQ_tzkqQ3K}MZ})}o5s>{KSL>zuJ*ca=t)NcYWW_${uO;6^}LrMJh1TCRXoMCIezU>{2Xlve5t}qaPDWFZihnq4#!Ui3$bg3o|3&{p`w802ZqQpClaEck_{r8k^xpz?lRX2*BziW#Z=jwBjT5c6@s*6pz^x*eLCo)d;*B#VyI%QpRac+!vM+TgYAzJM1hmrw>Si@{<LDBp(fPfEDgl|3Upb9445MYYYXPwCMj4(+zj?W%$L5>s_UG^LagNn+y21=_rrtWrrP4!8l?9B1IsD~m<~d(zZ`!Ui&c1UB|^$0#xW|Vq|xA<j5qSk4+%_TLk*kWnHb|j6BQ--AP}ttXX?d>QW3s|<Y@#%KK~I4WQ^4^d2zQl^~Z>^KY5M(6-Cu>V&41rgzq-J0nun=ciFL+`s#o|M*9m-LC)t*(c-pku4NJYjvVpnfU+k}vI{3nXtnZb+$g7E=KX$Tzy;{3gT}K!AwpAyiDc>5TSjQ^Mc@n%x5xITeF~i(8fmH{fi42?W55%xu7;IoiC8C#uN=`Bf@DerG`uG;HCcIfG7sT={{#EP=&|b1e?;SFk;4b{yUt)hx)dWI)Q8I;EI*P@EGJZ(d3|t*`>3KYkv%;K1W2hU3GxS-ld{+X7oakfImRh@k@*#|klB;)kUwvNNZ26z*v5>Sy@5FDDe{4^+;U!K1FE%D49#ksjH3rYeld1$+j}0ZcR`k4a*nUa;J_<-aLQ>Za2NsEBZAb&Eh`7dBEoHAY=Dw}gx8)VI~4oW_c!Z-WjeVm01|;Lk4`@awGYtouPB8MpX<u(J>ztAJB@O9u(l%|F$k-me{jHIQR{9GluA#RINA!uig_e_y99#UqP&Gvfg2a#O1)2hrC!$!rDP&AmANMAgwcHB;ZURZ6SMK+m%%zIjwtRnh(j6vf<|zIuW_3u^oWuo%D*hKRcdv_wP@gPnbEOii1h;(xf%Q2rR$#{Oz_)ro%x9-7)yd?srPfu8Ho>xuaJ4UH&6k;@ay}v=Ua9lrb`SP_0f$7l#^cpbC0rW19VU}7B3tZs0NxztOzQ_H-Sik!M6SBlnWqsrO5So>4^VRYjUM5dnqBy0_*VyL7uz(RvEaPl^uElt|f5ce+atr#44Z};LY$L5g6S*8GFQxPIu%t@=Q*A1dSK`sSH}l6U{s`)9W$tyLe0rH`?9qX+kGf+X1r=y6VV_T6`pJ&cgrta6eJWK$8V%d_^;%(pV38FMyI|VZK8hQW!*q42|)BsapC(ev`BT61!{OZ7+AGmXJyL<uwcrG-y;f%uxdjo`f`&vO@Qpd#eYRjun9T{FIK8+7qYb*$_>5`VoIZLpk67$bN+%h3kZUDRN-wDQ6wJK?WSf<h7TbDsFERb#;j14s}ZK9a2d~ay&|$3hu4p`2mKh7BtB&y2OS94hW`aAjVs!PBb0g$<G)A=$=v>Zsvv|fVSOsL=x~%Wu2UUAO2iQSvdNq_i0LJfToaFX`W{}Yu|u6w3DSr&5Vft88F?F0V+0#@p=tD&;FvaUcy^xClEZVEP`ByWU;N%oT9sZ(%SbXWeb6Mi8%vb^P<19G)NT2tHZvnT!RRNZz>=GOjHWXl1y=J=jX3oewow)B6S#KZTln_)Yo%t;4N}H$+XYi#$B9P1X}YN=t*QG&oL$Bj~sb(p_#_%8E<7&2h~V=<HUuoE;TjVKvGO;l;YPsEo4II&QW!0a+VM%LpfvmvZ)BN#t}3Tij1K;8x@C}Y27Uo+BSz)#Y;EmQ^hbo<qZ~ZdKyoUua(&pyLvjNu%@_1uiOJjkIKM6XAMH$O}JM4J6opt@DX+o@e&;U7vn&>ufdtCcP=WTc4@bn<G=XN{xyH_A#@txr(fd9uqdQKo(rmcQi6s^*@g-aJ2`wlm{y*=zzU+_{g<E6K+*ES`-;m1Re`!j8srBQZ>m_?7gI=#2MKtAp>3Uu;s}ao2(-Yp#U)2_zEqzjD+va<0fh~A`-OVS+J+mXh~+J=iRheGTu;i&eh`5d4L!tncf+zHE1~6*fNXk|BQAUAJa)y~r_hu~++FdXhF<sJb$r2_RY)?Zq8^c?fD-ec-zq>;mfmzR>Zs@pSdW5N9fnkJE+rH{BeR}h<$!y0t0r5sKiSc);n#u0`y}ZuOpHGRh$Cdv<!f634fEvTEn)P=U0&oJK5RJVqkfWOm-ism`H1N};F`5VUGsVxU#@7l83NM!_1$e{QXs}KqnxuTj|){LK!O9h55g9ZE*<FCH<bl2N+68up`D!o8?lkbLZbTw5PYFHb%66pPN(`hxc)ybui<q)vU4ItKr9lXT0Cu!F~+hrQ1zGUTARLOT|TV9)DQUTDvAn?d7r0>KA=C!v#G*bwGiLy@d~71Lx$~5I9_I0wNVUt<LJHHCvmNNm6kVdvOq*$m<6H-f{mCxvv7AZkQE*5KGz)xdTUemPZ)rqGf<y`VNe*M(@_^Kz@3=&97;vAo0U03i!;Qw(1fbjFI}g<(B(9<Zv&||Y$m8PIIG=lmJu;D^r#Fm(L3wzWD;hVAkFbLF;`tU-u<Gi12d8;Jd{qlOJL09YQTrW`Mc$Vfo|LFrCOq>(VByeo^39HEbOvS3;&0{@~C4|uuCc}1;96(m&sH<G|_^$e6BH?1A;%5WvYp0P(3$C-0eF!DsGa=^cLz3OwxuVw#V;wYAPK!-9$wOGN-r%G$#jjuSyxbmYJt3!$2c^jyHxRznDQydP+ORes?R^$7M;?BX9E}oeebs1`bxQAs1pzK^FZH9^oY_i*WTLU;nTuNzbqR3+s6@P$C@p*mL68-%Je193?MDbG<aV2-ScQHhRGQ_{d>}&<Dn+$m|7QM$f)tbOl4}!KStLEhh(-+pV*kp_;FTCt}((Tv%2&@?Bq?#fTl6q{i*FwTVWu)_O4=#0qgk0X&*3Z=sB76(^JqKa`Kq(D2HJDHrJ&<3Epm)FhDFq!Zs5Da1jFDCCyq?~Q};jwAb!-@TXZVK0T_?6gg0yflT;hQjKgC!d_MuG}oBHcALQ@xzxh9wr9j2?r=2N>()<bXMs9xhGOcI@^r}1S?Z);i>8u^Wuc+x~)@WiTon5Dnqt!D)Z;9Il@?Y4a6J-3iuE$MbJ#9ItLJ@g$zX0ge}8bb3trSF%pmIN}V`%Y)8Bwq-h$<%td)$`P5c9xPASf;T+&dDP@u}MS4>b>etrwFiQOt{y@kAz5=cSm#tI{@i)~+LDkp|8C(LXtc6hQ=?GQ$!=L>SacC(PF9KH^Mx&6IOd)~_TSGboWYr1^$}-r@s#L97rFK`NK&oXugfI;(m?MOu)(^(QU@*0EIu^=>#{e)eBq0h0TX8Nk)b$db_l0*C&HC?!kBEjtwNyd0548_nwwE=nRk?uFT2WDCaA+Zw3J)My7b5DSHWvs~37|os3Yu0yQ6E5f;7O%|WI~;Q_;cE`FdWPrQY&LN(?Y1~gh{Oo9F^KII0i}yq*5gD$(K-w0sp>02k4Wgj{y8OigcJrz`5l89V7VtgA?faD)0^vpaBT@?hR6k0&*U}0)NR>1ob{9fE93o_Gf_x{(%C7HkJ3bKm*?d49FOQl7M&#)GR;+&N)?a#Z91mLO+;EAK*Ztd;xr}7(;<l|40(HbO8s=zyd4|`2q-&nF9|{6j+#08Q`j#s>%#6-p8wc$N-?Y@WBqTE55->WfCdROhHy&MG_|z36xYQlR8W|BT$fN`4b0+38cKq_ObLfO4+IGkT{9lB9t>y_t3ef?j62JHR<2gfrJRrL+bGz?b)H%&`H=GoqO*+2`?fI3@*ukluFm^@2Agi|L5)kBV$tOt{Zlo^tt%%XnfRZODQ)8ly@-xNAHgC^>i^hS>J33C498{lt0~ltg<Pj58ZTe()eE2mkt}oM|)NX<9iUkCujGQ(oy$%I(6^je0T26?n__%(Qnuu<5QomU-X94q04p+qjN64wBY`8(tqA^%K4Auq%(eWC#Q6?bD@8clVi$m>74%0_mje>?QlM&@7(>QFizK$a&>vJ<BW1{BpYuA;%TZ0G8AB7H5MDTz<+wx#*sSDtZP2X;G)JD72B6B+|1e%yXG}S(@fOv+hjzq`xr$*cs!o9tjaKHQ|1~d%3+l2&Q6Ot9d%+}##rbGApDV9wh2o-M36892NDoOV6Z`y;&alK;Byi__YnGwP37a1WRz~Yf0FjU7$=mE&X?a!r}XG8rR;w<AtL-wr!r3IdOGcoGdi8l=X+8*{D0BoJAZM$r_ZH>|FP+V?~}U2DWAFs-AyW?q|zUZ(9wo5%J$bUCxty*J`sk(@K!^%LeybOv$$JZr9`67YMZBOR8VN2nxTEP$<>SvrZ|9LiHgI+G|5SWQmRFaYKY~*XmcdXhDV3z03S-8HNw@;rav|sqKy*LEUt~ou;EyAjYbyc*jaBvrupYFuH~CY;hPPY<ZGAi=Tr6<+bMkSW+`g^Say6GNX5e5lGsYidiynEZM|woBg4#d0^wkjh+qg1NZ<z#8--XoR(^)H!_NQQ9YlagXdqEy=BlbHu0X0b`GhC%lXR>PbKN>x3r|Sx=7doDxuBwg8d6Oq%5|#D7uy_N)7BDg%avu{v8tiK3BSR0W0He|ookOw5*9kohn>(rn_T>KII3^0$;25&V5l|zw=+InfAB$UtOc8bs)9~4UQDy7jDE`9)e3TdZLr%1st-0t)`}a>j(LM_e(fyOCS~SBj6{tv(nxYhB+{~lIYhDU658&$19(;&9YXec`Id+eN>~yNDxRoF!NbBr3GS^joy)?)V&Zs6$UZSW>%jNibWcXuIro>wyj8UU16U**d<vyc@)gR{_~cfROeoHQLY?C8!FC9xByQ3{3EaFNZFd$5qaWwu!jr_w+bDGV%6op3*uEBjFcQ^XbAmra5uUQodStDMhdRyGYF!|GT(GRVAQhxSM39guRZxJ`5@TRc6pP^@-ifNU6aumq6c!m43=E4wm7s-8Aezu(Jar&(U~w=(lkDzfWpD{(ddgslT;$Ib0a#5WW%}?|n#Rmwp133mfw94(Vyf#Pc9PvS4uUwc);gZ=(lCT7;*>}m?^ttYt^IWPvfG6{toip8R*O|b`>1`0@sk>ckv<(5zvi9oJ{`W0E7q-bOkw9;r;7M=@WiXJoiR69F22kTEzwpYYM*FA!+1VxAFCRUKizDq@f6Z*@oZpQsA?A1DrSxv-=u9E7l#K2h{_<!L)xes%w)q>R2!fMZY0t~Wza;WkP>HLT*GU+SVMLh7@fzFZ|rN7J5BZT$(!ma#||=Ik(!C7cEx6Bxcno#?2LK5n`+21jVOmXi_I)-e@3WZt|y!YHbpSO5nPxcaX=fIjj95Pc==tlXw;eY=4eM0B8!xHB>T`L$Tpiyt(gvwV~V=0v#?2_jFWkAG<6wf6vU=!Bg9;MlQY4u9@3vKiPt-$okf2>F>l%~_Usz62$i75HTLg8=_n-^D+$66*dDiXO!owbI^5}mglfIesT{i`EOc2JheKE9q2YvFz8PZ!hxen}sI698V^qrp+Gh+5DW`=Dh=~fWCtj;CNjUVn2p*y1r)>P`&aGz~A2u!MnYLAC5N(^Bl-T#^N9Vv)zGM65+=EeB=hx9y+$P=GJ$5Kr!tZ@Jr-#q~WfzDu8e~YJ$CJstYj4@}V+C=BBLg8j36u5se&X(Dtr^#7T*BG!sXv~-O?mo!NM*BwwYf9i_H|3Smu|k_X_Ms5hV}+Rmd=-KG~21((G+qn)OnA`ul>h7Z2wh<*XxvKWY*a+D&T8}o)afMN{vEyfw3G8heK`F>(FHQXebnN?!szAw@2b*vmDy58;rFUTUU&lwv*$^Q9T+eI=|E^CTlr76o(Tv?ZIeXLpcUBcfva233T2TO78Ox(Lu7?bbnEzk@D7qUZ=`O#e1uBa+*Lff&r+d(a1xgV~70#3!7c{UTU_%=$&51qlOW~XvDkh_;b;8{C_^$wSh%8+i1w}r!hz^0Cgj%N=@6@1P!oK8^Q8gmD}nVZVZeR#S}!xjz$M7sDikf***Y)3PiMwXDraYY2XSw17-SoGh9^_;7><pF_E^p$QKYo8jx(~v@nmaWeg@8O_QS@Q=W28%Ks+h86|4fsEyEIuDtqmR9yY^sCfhg*HtG<0!jkyqGlDtRRR!*r<Pd5lAz>MYX(cF_H<gv6$_DS)8yKV*Sg%(2j%3^v7B$GFI-OJ>(~2bJEz5%ZNeD5K4lTulSNhLt*98dDZ-&nw5pR4--R_z<Z34)e)d%ilTjR2##u5}#LD_2VW`$0seL?Zsd_9ZlNwvSd?4s(U7OlbPZKIUN;1hFT0&Kj@Zb<=B-(?uyc8`z%7E2VdF~<cfC5{J5}$iRbkI($j9e2kVEa=8c{~<~x;~hV(pr~VCk@N$bSh3|AWd*|JX!UGC_du+p;=xAtW&d$NmN~Jf-9^@+a$D2(=eWmx*^|M8YAakY29TQ)=bF5WvbRykw9_4(<O6D##)*&SeB_v-}@d)&`6omI_AO1tk)1x`bRPcV|0&eCEQ2}ThP_nLxXAKKD5}qytt|Pn9~PYAkfqQUiW5na${Ra8I}xMWYp1`1Tl0zJM-&*KDUdRoV%iYYvT-C=8<cyf5KS*X-%6Sb2*7gmk6`!2Wy0kChUk`mW!(+ZqHa5jf_SeWq32LOh&&ACUf;L+utolxi)`Ju2IKRiFw5JQt8ohY!RMDwJ!Qrylwz-lG}qir%mqMQ~I0#GWMfxsmigJc9Dy6qK+H$JoOCJGUi?Aa*GT3!UX_OTquF?h#igmyGSwqS~H+SYQwSB%{6FD4DLp^EXQ1}6wf)i^xhahWN-&HY=Zo2Ad&q{GeguAu2iV>cxt5)00000gFpZn93-0v#L;Ll7G`lIC?5nu$WaN;1PKF{fJ_MJAetc=MjUZ~5DXMxph*BG$dVk60s^6HCQgCV8q;G8A@~VwjTkd&xX0loUznF+5n6K31dc<xc&H%oo$JD1jr*bJxj_VifA5QOVnpNFdDkk)m^cD%)sG`<s|{VS0+kpT<y5)a`7qIMp$Z$alLmgOS|$oxw_A_19|%PaeA#)ZjApWUp)c_JtCly-;XT*Xq1pJB9~Ip9f?>)s*FohHTO(JQsi7WBlsA)N)VNR<di<2TW6-j;Mdm;m%sO|5eg;*}*#3DT_KlvqH8P#m6zK0L7C{B@oAe6Duz|B-?^+;GX}$V47-kCTgzMfAhSc-z5GVvFZg)ou;gAO{Mu|@o1f1Ov>CEVe08IrGtaPsw%%1rm9FE=Ut`R|a1K$)N)-535<zFlbx%--4?+tPGR#RI1=XQXwB-r8aNL^TTvm$X;<gi|$u11^n*$|_ILz~TtAMHwpGtaBtmpmn2=I~Y|ICR31*#RJN3Qf1_qc#S!BGdZub06;uY#zZMyRl2nAgrV`+&BAp4=q~;$F|SuCg8CxP>=-mx=<=JuMLS4CRkeE-a628N|js1IR@bz+9Z6V_q3U?rc-+9**}EO?=d(sO&(D2+i{OxOkG+?h|;4Sh@h0#Jh)=olXq0%j4Kg1MLa7R)SO}gn!#niP^EPhhT*U!E49__vS4qYGVf_`AL;};X96=I5ZKdeYaC6%71ydaN-MC~Tnl7IqTWr34DFSS9@l+VTFUyXhf4;8OklqE3Te(SnlPF5S>c_)i@?*CZ6m={&Na_F;gzB1tEQzmvLJd2cpz>M1Ajh$(V$TByw0)zm`I5d`aVlTWEgXjWErdwMbJ&<u^Uj65@^(N94Ljt37YAbLa#M3?!(CoDP_Nak!g6RhY-AjmD1_zB6KmAXRhXx-!*cPHM(!9daC|>6duT0J-}d#;`TQe(2aWmdM#YRc+HrUIb$T~dj}b(*S)r?N$)lTouEr_2D<56y}BkHsMdDMfB+EQfHlcCOmGGLiqtunDj-@Egw~Y`29EA10)wdjgm0_V6!F9>_%F)%^R**dz!O}<<P>TzLTCriDghi-8VyX-zow^-){iPhkdjOyEew`bM>Fb)<nH#zx3lVJLvxi#s5n?C@*G!*6dSxiWj%#J9%MoW_Yi2ENP9U@UicSOJYIwP?qn(sjX%Ot_6Vsa`EnP_giCKQohwS?nVRo#G}*$6O?(n~0T1sUQZwtun%9o0U6BZAUEpzd=4K7_8{kd;nXIPFm49Za{6-B&r%tf0Y+>8wRj*j9ka9T2>?Q#D0{`-S^F!*bW3Bv{$jZ)Aj1TQ%M!O>N6g<a#eANNv(o)q&>$>pi9eZ1Dt;w<6903)${;y(yGPJ%jc~wowtMwKxbU~L6ExFJ?A(FaKyPm!6{WzCSw9^0*1)3BpD`dJ9MZv2)7RDFE44liFsD<(Z5`bHoMq74RV6UER$z?~8MkPok*-otY2sEiYfXBK#I!9oxPuW=>*fM8d4hlr8VyXe0Ba}!*1QnvFu)`5KBRI3eK;_Q1t~|q<fN1!QQq&tuMP<6>uD=P4FomG?T(ehu4xSk5$cmF+&wYKb+rYsMAZLi1vd&t;+v1GGLcr{=>%#eHC`XlWe>zmbz<0C}0AOW!r)nAddEH0f)IjnCYmCV`*Dz!^I$~y18@r}Ss$z@tZf(1-1;vFJy$rHA&Jf`x<t&l?LTOnAr<G1WEhOJ2Eb?1`adgeYmK>@%5fhY`RI^8uzS~TX!5Tm1+}C{lbW_eV_B~*wo{t(MoxKeki`(-VB1|7!CXOhEwy>@kGttfijcwmOFVHkUqBYslTYiuf7w2oG$T4J4*IqpA;01x|1lxTB5n?bW!gv`UJi){^E_X{z5>Q>c%K&jT3u&O$K-V4*pUWDqg6C_x<DH3vbxIsKwTmmS{spg#aYVON;>Mi!WtrVr6<?uCM27|}JVepHoXhlHJ?llWMmfbO{@x7d=ZkPqULZoTL>3l2_ZTCP%MQqHF0S^(wz06ea#U85M#+5KeADjwqaIRTlO(oT+hT%trUpcP+^MW3UqVc6ajrwgTEnJ+ETtP@Ej2F3UA6q;xrhsdz#taSb=zWk>VTvG_d8^ME(0;l(3`n6qrHb>)m^-+4Ri>_2D+akE+CuiT$*n?m-m78pEsGb05HLy>R#iPW#2f@j%V~f9Am5q`|Hd>T?~0e;S<@Fc1K8wrUp8S#wt9WF-HB23$wZp9F6HTpaoSn;y8O%q7@>nczwJz6;O*mc;KvgcV(lFCgyUPZynFt95XHqK6tlZs8qh|JaiK70M-T<#J<8#rmDd7?!ZO(Ssq19KB}6@#aqF28RFm8i*|~(I$p7So@guKY1?9o@wB~AUSKb*_N{6$PoGUWD=3Q5fyZC7<~*#>wBjWGGN1+3tMW3q@SYRML&j{xyqXCIlT$e|T7u3;2Rj2UGwvVwWL-RAvY^*PeLUbbQZ@RQC^kRAm3C3d!Z9QWIM<BTAXbQ<KR@GEp9~V<=QE*mh@y-w+8*bbE61rQzoG~mDDEW7F@FY?M9oRL%>Vfxbw^24RZ;&};!<VeLzgEZiz*qhp@4|9($1hJ?Nn!r11=E}X0a!=YM!l%x40HDU<uORpN@;gFeQ7xf!3nibEn)c7=4su0_%+<8A4!GL7P~x@gKJv)9}&rh!&@QB#4ck<O->sq0wLDimW!~D_o8U`H&dYF0&o^Kp_Qu1G1>;xGlmB_6n@L2JCYIrI%m3`wZU5&JZ`9Gfj3hTVzHkU)SH4;xH6=8w&flaNe-f6|aCPa*D7Gp^Hhv*f}ZP!QZMho&y-4Jo23Jh{LRl<p0i}m+J^tMyW6+aoRep2-+Bl$jI=z)QeC=E!RGAftO99WFV#vRnF9X;4j@2m2x}hE<O{gjN7%3K5nRjnsWjRaF>m0CH$09!l+>bKWGG;kI-@60yjdZvQ<M{kC)nL7p+sQp;;Ie@-FZB8574D_VpRgVISIkn~tw0`xar%EZrT1^{j8Ra4hra+Yd0V50MM}xNDSt2v-Y;Wl&x(@Y6-2&gucbF7Q)Q?xD@VPvqx2k`aTiOn$e!oGS?`wEY-IM$9Fwqd<kHYCIEuQnSI$PHX6ANyMZP80T82Bne{_xoBKJasaJZR+WQQ#AMRC=x=jFt8%DeQFFMa^V_7BdX7f^>5G`}##3DyF(8LW%PNKQ9Ay~LVx`4fp%hu+xn<V4;4g0HZk!63*1?M~js^ZROP#ukBT)>)+0E<Z{%^a|9bc}kK<$M}gdYK&;DA<qC3N?qczJrWvx(SK<&Z|Sj70Hd!N=NI>DP;L{`lX3Qs0X>FQ<{0TqT$bshX6PCz;8u-U8S|K>m$xHTi8Z4WKxoi9q_Kz8Pv+QMxgrh0|$k@;Acqd(PSnYCJuMRcWk|d>pR9GH;e6>boNgt=o)IE4UsrFfrAcu+3D}O!bwm(t{8BN@vScY!&N<uCgJ!27ZJO+{{QlfqC(63}gi?us|?B&%_E*d)W-*i=^y2&0=dn4|Y_AzWq#R*k!{Gh3bxr-O$6hBaH|*R2%NwH<OFL<$bVwA>VCYcS}~*hP;STFq{JO=C7O8t)q3wZ3}2SWEAMb%05Hccy-EP(+@`Wd9XZSzTiD&?xk%AFo~ap(bT*;oiF)JMOW7k3QkAq5wqy^Q&`)C0G4W<5Ah@F_{bRFVZCdZ^qN|a`tI|gC<g=CTLOM=la`NKdtdRjubf+Fc*f5*aI8BeIT{)9NcL7ZNK=+~a)59!HX$J%3ITs6*XBzrN9Xamy1qB^vIQ4rS(a1xC+DY|X2l8q?lEqKEM^d@StIo3`u?vy=Nbuu?IAw#oQj6Uo{CnHMD}pliZ2mzAoX^qaxYpqOUG^PBq0?%2I~#M?dd<c!}z`YQ311RO$z_=QXmWP&dtWWy(j!oYc3shLp-Un^7xOcqA885VAnDH?1&?&lvC~Jn}~YXf3|J~Pd0hwluW-C*-TX>;x*EX#&C3XGhA>fp}KxIV!|De1~lfKVd|C9K-yGauRt+NaCHOJGaqKF&zzg3%MMVOv18YPBfEk-3w#e+pVpPZkTwiSt#$iF?dUmJ;ZPzIyU{~;xb@yBm2zFA@>||fQR_L|jfiR5O=o4`g!@0{dP%`U>@ab9AqyOs0ewQ+1X?c;LuQaVik$><`!K%qzIRC+eiTLkgR<WR7Pz3-qzP)dU!a7{9Rb`;b=9tHvpw7<{|S^L%^=5?PT2#*F63|A=Lk1&V=6?mDPX5Y-KquPI0C|Wc#`9youE(k!=bfJ8STUjT|(T0Cq#b&&2%oGhK^mgnsW)T4ss^l(@Afh(Z<5gDaucFmr@i3|0%9iE3&=b@%CI6&T%fy?ab}yS6iDoAxWCc(j~3d2^dSXj5ON8>|Ouc#f?7+P-e&&Lc|Xg<PiM@BqD=WRWKR)?@Cvi_Ei(8@5q_rB+StVd`j!fozsiNtTKFS$o14Sk!{=+c!8pu?sh&f@m)i%@C^0nCUjO|1PwGxmdrVVR6DQJNxm&aaQ36#faH-CEA|^~So)yX=O^gnYZgYOeW!j6O<211c^zB#kUw~+tmdvUhMw=bhZqQj!jN;Gp+d}QsIOkcKLxKA8f>G@N)$bVD7w{91!YC+sQcAEB`IYeFWfjR0hyy=0Yu5@!Y_^9|BznCB2#b46#@|Sigfi<+)tZUr9V)@1gK(LLt;f&g_|tXL<r2wG}d&3ttz*Rtncg>u0Rx2S`H-wDF-3BPVE764GhdN*tU?b{&?5AVi8RVfZH5r#fv~+b7|cwCuv5!Tz3clfx^oO-R!5+ArLMe4ELb{JpJ}tr@A*=jk9j*r>QZ;A$ky}U$TzWl66d5_fb^<S0K~`q@>&i!11MtppQqI#G*7UNJy98m|!k3c|25)(_MXt$dUMcLfB{9<PA0;gg@@O9}$=Ry`!{<{18a(Sx9d(@wb4Fm0_xj0fJNy@bJshfHLHm+!fBN;F6IbKfUugNq<vS;ZkpeC|@k8V*~0iAyB@nIlOn7%wnth!a+pq<w$Xu%96caLUHNHGVDi<ML9bN1UyW~^ySf!n2vDN^%wltr4|O!MVqTj8p2;!?fWN5_0-c{wlE(0ikKF?(jV^yv&M=X(06NkGASBcQGiuW#Ehlx7#->x-{187flYf}d#TX<U+MDrMwW5qP!fhbbl_AFE+Ud+=$5wQM)J`_>7UpSij*f@l!?MabyLH4)y<9Eq%<8Qt27?HBK<wYu`<=M@om09DvL3cd4|L2)Sb<iu`4vgML1i-GU%lEO$jJEEPJcL4dcDwi2v3~yVA(!rSyb##2F&6xKru*xNGs{US5ZKvdI?xFZ83gx5-w-DY`vWsOcOD7PD7nP3x!1=KIUM){b{m#z`axk*f8ykx@`Ez@`fM-s2ttY(-hfqj+${^sj8BP0X!Odt4k^Y@laZVcvAW#=l5Uh{avxhzIJth*a5od_HLGBPaGAE4&15W}pLTDB_X3EwkcaS?v_(6fI>#(BJe=H0+d&pOh{02PX&Tlo%8c{}(Yc`2H(B=>NnZpu6i1%m#XVz9SgFI;QeExZ)Ro@V9g?E%EHbg;5`ztf`&zaoPUi{thlDd{tF;t=~NI*ZMg~@|{@CM3L0rEIBudWo^>Hq8UbGPhkV|P~V(mTAC>@;&|=N*IdZaSPN8I%Z)(&FMJwWaVrw;;IGDt@e(6fIcRd%6NG!GPlfa_g2(UMhc3Z-8mZP|pgumP^op%%e(3&Vz-M1E=Z(x$PVv@D)eBKc?G#hP1zH{gmrXlkOjSlPsD(zbzHb1uwj^zQ{m3ui(8BlAZoPT3=$FL!d?h-rKvurO5g_;}K-#r~NCn2)!$uL|ySZBOAfoEIVJ$w;1X#x3Xs4g72aK*JGZoKg9{36hos&jxD5NXt?175wxudDn1xdnXuyjeGg^Q#>yHVxlR+tQE`Wr_3u>M4y<?|Rj)pzV_bO>m}R+yT&ntJ7<s?m~H)w!E}iYT=Qj2)hC`V;fWOBfw}jX<2WiA9musvh!Eal^WF+ge90q?4%Kk|a0&ci*Nfgg+Q&i3ZwMzG%?Q!vK=wIkv5{SxNg*94DIzv#fzei8%WYfnMmhnXLhkyEa2_6f5E+E(yr8Spt1ZEZ<Nw|3TU{rUjcOP^3NfHYlFcBUUNG_w&(2u2rC&tiMY7RDGd=u@bRLsMDfDC9LCVeNQ61HzZNP<D27$5L>vRq7gToccG*IHDi(cU$Uft_5ZOVlAhnNyiLc>MIOdMeRrvJ$%!0v!HIc&4-;>3aKBI@@CNJ*uJV8@+m1+ZLIhuQx-iK}$Zh=Eq;*Fx!Dfu%(jL$dULDiE%1A-JG~$dO_m{?4p|k3(#YWR42@e8FropXGNu@~04~yc@g?!s?Rrh9|-bs)64D#;X(AMhTuk|f*dESD>YDJWC<G3=AQRtF{Q{^5xO?Tv0gL5Xq4p;`4`Agt?)Z_YYG{==B0n-wRr(p7{9-0Lnx{>?k8hDQb8>HK$gm90?Ie$hkrL2Rmb$^*e67@eYtdlVe{p#4w>HSd*V*!8`IQm04Gdu6-4Zczp8O4Ncyg2yjq0oP>&ho6}ia%b6e_hD3l@G)mdjxUV%o~xWNN%Lc5LoyqP##~kN4C8_=~lG9WIm2gLd>F!G?<3<rRD6>GgA%93bfic;{ymVqH~!OK2ot8l0)jiB+(QN8@m5lloQlC^-(AR5Gt@{iCjpOyz}t<2m<kf<y<&uR&RMR6}ERI5snn%T{lLDP)!lhOW7>oEJj$%A73QA1qGE*A;tF?oOWH&W5xA>!*3l3ctW0wV`cillE|P0?m7QsUm0Me#N-{IXo1A_evLr95CEJ<Zej>nNFN4<A!q1a$B?bo-sz&1*)nj4dsSg?g9jEg;Tt|)2LU9o7EN96BN^@&MqZ;s?#fpurrFsr)ylCbf%;&Pbh(nJyn>P|7Eh%r(|aHFbs-LYUCvhi@e=AEK>85na}s$AXQAmx2Hp~H$v#N-X2RHcy;%8w1>lPWoOhjo4sIEoQ~adEqAQV@(SL|KRU&!N39L6Wa+fl!41S~g9xm+)smBvD_muZYLg?jpY%+uly_GC!MdE`??lpP-c}#9^`E?5O)m4~9GT2?C-og}QD%+(^a<Rmp0VZ`Ydw}%brip_Yr6UK@Bx^TBnPg&1j!xA;s*1}v`P$D_qGf<$0S*gNna775n1LXoJ+j0+aTZG6I_Fk_t0uOo3TPJF5l4$78TS{x-PVSZ51Sh&QXP|436oY^GKz^MV&Mfi{Cpq5PM{+2A2gd&#%e((=nAC=79A$9rJ6Sme&-|WOjn`2nC}JAP-*I*BDkL<B*cD{b>jaCsL~+p(8iz{grK#YO}I^^s$m2tN*p4<V8vIuS>>dNH<aQjgfwXTTER_)6qj?*=nUm>^s<cTK-+Na6m)CBZ4{XVuOv7ZBPBf%CFe-g!CQc;)ykTTaPclfiGWh>@_X{p45sOFfG)#FR?#%rjHC=Kz7tq4n;>nxzTDAD%1D7F=<F4)#pWOH(?WlY-$$msDMq8aTR+W>bGcqifKNVvVu+k8<2<eU5h`eUK392XVyBeh0qCP=Rpw!{@@(3N?^tZG3{Xx4)>;%C_x_FgcgT6sj}LFseRq;&tp>-s_*pC?q}cPQf<d=GBln$WU?ER*rs494-ITz`;%I-Vd9P~}7hG1ldUAH@Y|z&w<?Bs0si(V(1$?)sV{iJTIagD_rL|1}8D{S!bBWh_s^rk7Z7DT^jeU~;52>xrddSqk*OLXWCr=*3E=UTv3+K&^_uR_P#ToLEk%}?&d?&`kO*lj-1^Svzte4izfB}0$Zrfy#e5=#{y0hyPGg%iy0TRnqV6?doZBO#<S_^DFnz`?YnC~IIY^qCz;^66THZ*pxF_Sl@bO>EdGFW0hRA%Bl_U<vW|BToj9Sgs=T$@>Npps7=cO7NzRz;jJp8!AbWhHT6wHY7L*P5=43-v{v=C88Q5JUm0&4x(+CfgQl0U-ec+Kx_lG`}14E_Gt#nM(km^n3Xn$18Z;Y(*#+`}qOI*g@8I&-kel6a?sKf>Ze6z1g}~zcwa{qD5E6liXWK6{tbH^<HhL$NPj<NtoF1bALPo(hk*D&AiUq{L2ba06QtmXQ6U$s@)6?&xV}oxOn^2>w@q~7?*3)+n{7F5d%J*7Tw2TN+X0Np_rZWF%mWO!;@)&ZHP8}Vb&oyJgK`C0IQUk-q%`K>9#o=`%O8;iomSJn{AdLps5_x7|#*<25mx)48v5A!SP{Qx*;By8W@<AzkdTO%t(PrR0dC-sIEnf?u}t)`><03_xo-{30_-CcQFim(wxfbTa=~&1FVckK}=c4sMT5L#EVQ#ed?wMBOrVWgttnBSnC@UrWN2)H>`MC$!a=Ucpb<VP&b3{P#qBiBlMr7l8T5*<5jxO2^ZRee`(IRAz=-g#BU2s;>!RK8``pq57e<KmnTxx(n7&lSKkJKhm37=cYufXq^2aYS25h+9HsA}`z?wH>TP=Q4n-G?@emPi7)Rf-|B$GW#6A-Tm)m(r%~$l4S-Hb^MHaA69$ds&OMDxjG;@bd4;ThZ3bI^TPQA$OFvu_tG778o!pqffsHV9w-RE#Ik)+tzN)6kID9oJ9f&gPoki{Zfk#kPV)7Dr9wK{+IOl8%*(ZK<BNrQqdTP;BTt|ah`R$YdDc7)^>EiR~VWGdfx7ZvfLeAReLDb>n{&^t@i^M|Dt?1kn4GMa~t66sb6X4k#MaFbaYcyj(``Fq<0V`I!8Nf;sWMY-Es-HZ<Pgzl+Z%-&5UqR1BRK+nDxg2<4Ety|W1xQQ&NP=Av=zB~@S^Mms2E;Kh_A9Y>tP8{U2z24)eYFlf3oFX$2=1=Dc**!a0Z`o6JmkXG|!^dv=ND_v1;3)LMFc-km(RcC<j51L5hHC=QokmZguT{UM-*vRBg}&e?+`f3#4aaB>M2^yK?oh+NnyhPJDiANPjme@ziLte&b?I2!ZYw@s6Vo;Tw(QfTG-?j^M^&{(QqZS9CV|?BP0*1gQi~(*_D;&WrdJ3A%&7URDOJlA_V5Whii6`MO#XG1b^$^6t(y4oF2n0<`z4Oe^$qO3>R5$&NiVVhjoFoy^hJHgOk~g-D+C(s=k7kEI&AF-b%cO_H1;u{oYJtCkWXII0)lw0*0R={y>9a`>N^kRlp|;Cs;4seb<NDybZNM=Naf+CFrYD0m!aENQFo<W+cG%t-%L%5xQSIXm6&SOlV87A`tMhhi;cG2BkUo<hM?D`c~`Bbk5H`izF`mZyB=ojJ^0mOs)k!u?J&D~7*R@5fB02rw@yH(zv|<#M9D+&ztn(Q32Qe*YXk~Iyh>Nv3?a6sKayEm=}qwP!@-KR=!u0U%`?@ZLQ^j{cQR6?0=Bl>g;2^=|CCbczG06GuA5l1ZnyQ|_y3n@Q=Rg-OGHVXqH^RC^>(In%~}14s_j>UWTvh4mDiF+wIS0|G}OpJ!R)uqNE<KQHDY2&h}g%y1q(L`f^*cgQ@$xMKjWr(9D%-+sx^`!H?VJ1pc>@B&NcdBmK<rTgl6Z6BUhAa=8!~2!N@}X@F7Ogq9Zx~ko>&*90@z7zt&dKBd8)-ur7LU5<t#5#8k_{T*&Mujk&TCB*k!DC_fuip&7oPX{cH$qDu;f=1*eiLB%RKp-mAjN=mRB4G>HCz<e71fP$}vRCjX<psl-2l1;%NLS;cB`pkD5Jx@|^9gAks8>W>6^?n@Svmyx`#KHniFjiRI-P`f}h0W}bpQOw9w&RR>BOU4<PqfD_xfqaiiIOkCdiW_7O0IB|S1nX(xua@=T98)t)WXfvfgE&`3?Iq@@W#}}Alzu{YGGFjs93?@fdVtv50p_zDMZVBO^0;XT7Y9#ZsI*^Vlj<cMd%sLbGQ?o&V*?-snBbxWCuy=Iz5tBO$HcdO><9xP!!(}D)4yU>dWtTD7opF7?HLYwM~oCaz7jVoE|b&*eA|2zDi&kmBy;V9N@Snb8oe(jc_A;8rK7y_ObI0NP1Qw+LI%Sw;6jh7AR#q33|eVHSZ7I>Fbj^)MnJgl-`7!&FmzQ^uH02%ovh7?TpwJwt!*c`Hz@r>YN9I?SomSmBk@w5%O|Xw2&h%_bgVN*BgYx%Eyy-7kibBDI6Tk(fV$41{S&&)G8zOSgG;)f{&fQZx+_%1m3Z5&#N3-B!1-`#IR$kcJ)Z<C7c$#%_$m{P(a)ixX(dE4Y8CKHuos|o7>x9U?<fwb~sp0JYg=!1eA2bn0D)R+V|2T^@F_AJC>$Z+r<q8ntCfJ<80LkFayciHPg6%r+f#Z)ILWhG%qjJIMmzykWC<WW<T5!E(&>DoJu}W_XWPBhUU8CX=IN=zian!QmXrBvauBEun3IKfnD#!%uP1^DluU<G$2eN4NWWeb##&8&=s3P`4)hHGl0-m28moY675dG@TYOYGVdf^#d%ucmNW6cXG1f58+npx#<p^``V0MkQ?`D6xFVTVg>PUI#rZb@ATy*1XT!pqp&of<G~J#ZeYpcBQ(Bd=&W^cE1Hf)0m}ne4g*h_y#p)Bp=T299=F~G4z`Aq;o>e{fyKOS37%2JHLqf;iy1Xh;`7)|+WY4g(b*Psz`bAdK0wzH?Je8Tom4rLS1OGcN7W<gFzVYj!6jjz>4W?5-GI*D=cSFY2Iuu~{f}4(1yKbqdFkweUN+qAJ<uA@krPc6N-L5ZE!{7k>wNTy({7R&Biey#WxDhWjBlurG;HB2S2PVeGy2MMMfEH{uzlq0Tglz{_!SoX^W(NJzH^xv@m(hweJqYElZ&J=$IXTAvh)h($5wkkdH@Ur#6PJQ4SkP%?Z0$j^Q*tx-hUgFRhn*qI{eevqRsqT`D3oeUHw+(75Y}x$c%-63XBf@lzah3vK!82nFp&~V>@;rkn+UV*b7F$#LdprbB+PrJP8DKTjfCCsFaH7<EV+yoWm}H;MH>xeS)ospUvUZ+?GHBJQ{;~f6;2BK`#`zp<G|Mc2svVtgRH9GY{Z-TGOm8vq*Sg5*i&w3Dp0lLX>NhDx8k`aeCC=nW69Ue4iuiO<eVKOZaL2Gag)Pc?crGn9zSa?{VS4S6!J#0Yf{&_LQ%PqD>?OyHGAqTgs3xDP(9rYw-DOM>=0esYird$6i3j>gj`{+BNhKP5Gwvi1q<f5KD1Lo&+C?BJ?_9c+=pD2A|4BQDJS*xd@SfbXFn=dp(-^q4~vke&lqM5w_gy)6ONb#8y9sw*7&HCF!$uo{Yv!j4}k@dILaw)m_i{1X!Zh0DaM9YxE+Oc1B1P@H(px7O7Q#>6gpy8Fyjr-AYxsg5C%|^$>83Pi>`TQ&Y7u#>Dqx{84-q2s6YRA-Ae1DkoPSBpKR6##K;fQW5^|m44}&0;eQ2Q2`aS*21;EtxFWX<u}q1^5`b`>$ueB^fxJhu8Ss@hqyOM8%Wbv?u*|_QFlPnf88n5_6ToPkAA8=neasS7?e#AU^<o?Y@;oLj%LQvcp~V=l(br95VoR|sDA@WnmS4mL$o0#3OT|`59ugE@30C57t%u+IK%jyv>OIUVHn=TcYSR@T89Ph9v-Tbnd-U5hYd^Aze)C;kIjR52V3deUS(#G|P<4E7?`qh-e-+mVsq1nlO`Xu|a!#EpvAdE4?5-8t+4N4($@Xrkahl6j2~$>qKf4OfXs7m`Y2I;_7KZrP7}B-bDCCa^RtohJ-f=z2qxRksaB*NyP&e2Y_BsQl`b%hB*#l0sviJ=qE+ODjA@t(=TG`0`FkYol!Vf&!2WB$DVh)e6Q&L^QT=ToD^7NkhEx5}mn9Lb@%EkGTex(ao(&f(^2T9&E1&k)Sfhy|!K+#2S=HHHE%~F|T?kzDFhJk9>CrFAvp}&yv+$Kb-27`;7DrAU93Bu?)F;Y6ON4^@-dERpWX9z$7OXP(ojQ3%Bdy%B{`1bp7zO!=ew%wDebzubIm~l=qVn$c;Rdj|Nas{V>JdOfjVyLf&W)bqmT5-sXpB5`0pNA|bq|2tPMa#9qkh&YTOy8V<+a&;Xk^ny_BVk?6{s%6#kUa;tin8oz#pb6X#qbmz$n;%5xFL92N0uE&_m0BqG$xw1@3<XTxa@~%0U+@a+W;J%<r*C=2A_sgn+#|nDcRbLD{bM_17}tjqGD;o4Aq)c0`nB#>HlRNlFH&BRBlaJ6>K1%l;Z@N{mzAl&$wm6_-<noh~*HUfdR^~Rf2fkAtYIB0Tr!X0F4T8L^dJLje*-k1sglWy21sm;H2v`@!@0=X2k;ni}bpH#!TxYGQvhc-3?1_$_jW5e9y>sQ~mZ4q0PE;M(zG|6^WJ4f!A@#fn3-VU&Rb|2`=AV8zP<HS6gDr5H;1&id?wTb|S5^Fm2bts4mfugAUAO(!7KV5m?W&aGm?1U?=GxHbvyta!u6RU|zX9!T3=}9X`k{H*bS{?I2ubf1c*it1iHQj9UIol!obnX8vOBv~Dzl35ofl-XNthN~fxf75lVaX>U%Xc8=EEu14HxZP=;S0?6E64XYlWs7OJE-C*!A+RE55#cM%F3M)p?bPtCl-!MI6qBP-*t=4B6qdN?aF%$mHrquREvvt8y8kh!r{jfy0l_Hqj+v516oMR_sBHUaRGF5+I&I@F<1o8rOXZsuj_#=bKAx^aLw`loTXb1Sy(nx4XekyOsIaAa)YMgloSqOg&@_>%6hgV#ePeikNgb~}|qO+YiPb}q_EiXZy+;8EesWCV%K6f@$1F(quUzMAFd$}F)*7Z8u$I_^5KX52gwYsXCNinT4HYFh1%0xPyg8y-ma;U)Kid4;14eU2DY7`hdS+hOKsyP&^yn;G(hmqK{`Auadc%IHd6o)q26$-z5tZ_(Ebd-$@;yD9I39YgCwf9s!TTU3-NLaQx%m);oQPW0Y49rlU>i0Gz)LHpG%RnfqW|9LK(Ix=h<oIb@-w(RWPhv#)DC7A8`ug<_brI2Tp7$n8jCiQBmeEIpRX|d*BHh?k;`Yq!pk+5<JZr2BE7WOZhA-<u-mxhBOXtkwcRc==FL0v4*V7u=OBW(UC;bf$!zSn1@<v+-Y?DA7V29-anAT{vdVk|`aiq3aIyjEVq3^R&7eVC&C!M?{MBypDl0*&_?sP~R1^=KI&U;;ed9;p?fLN3P@%R)%gNO-P@ip17)2Av*4e_02Gf@1q>r(c2vBX?xS}`3&OXB|((-1JWLlWlpGo8c~@NGa^9IGH^8T+uQlsfdCXz+za2mc3A%p**5v}dD%OXujYKI2Qay!;r7Ah<k=c~Ujzb=1^{<mLq?HZP8i?^R^r=UZ|IN+&p5q>bhZVPgF{I4cZ)IQgHn<nNh%wapZ8{9s@PYMiCzl-ux2OKbx=WTqfF9cS?VhrhLDx2pQ%bq=N9Ik3a|jl8Emd{6m*Xz6EYhO{5hqjCS$jU7kY3$%(xV#%0H_7(yr!5nrFo!#mi2VMebR();Ih{`4+zVpN~&cxS+_#w5D_&A&^jVTG^Cc<)mW!RNO;ySBRs5vPEExuAV^|JNCvFQw4*B64W2rJyeTxle#x0<8sI_8(c1UvsiZ*w!Lc`*JY2&$sUduo}-2wYTQJNYUIsT((k3(80%of<OeDHghPVxD9#LdpXTX`qB1=-~xq3551*$V^UY7JmG=#pY6>@}~vKK(t){XJd(V4REz+2sSzhcDk0XF>yb?T<4OqrpLz#N2;mc$;|a+iLe+gsEzq!K|{)}q;(L2(|zx~h`Xy4&NT8GtvLc}WU=7MON@H5GrEIDNi42uFTL<ycqZ1<`f2kzjx>`Sj(yQ*v<RF`oZHZeeL&n9&`I#>OGO5Rr9Pc=&|jJ)2M%e`_(;j(*&W8N#qzwM95GqdMnSjrn%UtmtdiHf5>}%CkTNyHX@6rD(fwqAMeeL64hy8ZoOmLIt+>;=pr+IwVcJ0Wsk0Ds))}IB#281GHAIcj*%Qle4sc>pSe9?LQ^8cGb$i?DmY8Kear$%tz}$>HV?=mBI871`^<y>1PA(pS)_Dn9@YJw=dha?tGHuh1ikw7zjK~`=w_>ffh#5gSnyCS@XE!Dv!aUX6p<KW-a@*@QAjGE}gMzl;%b)x{7aRbp7utZTe6F6bh#`yq0lRaT;?M7rdyY#!yT_vQ5S3RC^4JCtOcr3HC&CvCMIt}==X=TMQXEiE?)tH>H}HJ$M)_e6)TOge`K~D+jg2vbL}K|C4|j1w9$KASv@(X4nrnkkMv?ms%!8i*$Ujrf_i?Eel@c=P@XyIitlM);mAFi81OQ9F%HjJyBa6PIW;j3XB6;WZ?3o#@B89CdTGDzVRMMDprjSG>6hONy_VC4XpJZ=YEvS_1R2NJu*-yr(EI5hdKM7?8VQ2du6N$A0w(!irvG;ZW{R1M{Fi6egP?4;PqAt(PF(=b9gudVm4FQ0{IFfcVDZJ-Y<AqM%u*Yd|>n>$Wo%v<At;A~?rTp}ff<VBHBYTNu5qu1&1%Gf!a9`9dM(#&n%X4S{gtF}PKbo6q<S7znzh^yfzI#vLVFXKAg2Q$z0I9NEGIB?HUI{)b?e36Z=`P$mIvY9L26sB0@5#ug4EqOk@;l}J9E^o!8f};W>Z!42V9@1Y4+YX^XcH6WWG?QKYBH1692_C@=weD<F!UIy;$r#HGh(_!knk=+%lx__HQx|7p#<VpV(3$yq4aka&#uhZ_Km6>g>V?8di~8D5H?En7<2%iCQgUH{$94^lensJEoZ^4!modJ$WEQQ*Zg2K-9l9G?<$sW^^~vr<yHGn549jJ(4RraW9%cQ9sU4Tk^w?2Dss1xAQ(l$zwNc?=_^d&k1M*lcsv$xg{y(TuKD%sk8l8t0t~qxZc709@lkuCopa0AGoX~BhZ3bWgFM2&O&~~xE2%|VV2W&6;P<TV*s4S}75lde?I?CEA_u3|v`A>jMN#6})psL%P?Rp8J%HI<7d<t6KwaOO8yFvqL1=#c%ikZbPECfUPK|j(iKIA!$Dw4ED3$~E0JV&XJnB(RgAGSnY<l7<4t`!t0njJZJ6VlNnO-7WosY>C)`;Ip#w;r6M95z)0rz3X5GwW^X#KXG_4<xGt{d>y?P4mU3J~zkeE00bkFh*K=3#=u1%X@Cz^!^7zBpR;cW*qZhF=5!s5SqmAH{Zq;lUWq=3?gDD1s++)hsFA?*0FX%|rD2brOJ7eC|%`embumjo)OR$Z(~<7bz7g3li(_oufXrgb7`@6?-$R<1bz&x1>@OdUvL%A+0eN#eosJ&4LBj%R|5v3L50J7O=TAFrK1(#f5jZhlNqQ068yfaRO&b(=2|ozpoeee29g>AP?&|D39sb4_XpB{KVQ|F*@5R{fVR`?hVR&(oIqhXE<s$a=2ZmHhG-B<DbEvLjcff*#{;ag2GC`bstOpIBHfb*3H{*)nPCj1j%Xf{4u=51W?0($iumu8`vL-r!JK*c0BNH`RA>wnu~M`LY-L`6up%g)uQdknMWgh51bHfUFX%5@DYuX6$i@@;DZVL?5Gj&F;t?y^HElS)?K>_gn)bcADF}->QmJgHeh)jlNnrjZFh~9B4m_kmThY8si{KjC$J(8q#DeXGfvlM%UP-ec`^52*|@`@`#2<u>ayW2?hkOS54yiMNZ!k!r1@itfzTW*N<C^b8aJHA419rq-01H1rPsR+rOXy8|NWfc3u?$*(vQ3i<$zRP9EL-hh+2U>V^wm{mo`Qq^3LWf&a~2M4BGn??F@=CpI3`h)@(#$hTkLaOGKR>RQ%)~Z(#V?Q{Ep$>WM_m27qr6VN<&xPp-$7_l`kE-yFM(l@iA5pl_DgCi27-3V3b`JYHfIDfqBqqpu;MM3(+%lIly=(*&7IWb3sdP@xa%;s0Y1$>f*qgdnSN<^Vlj`D7Tp(T+j~{7}PtM?hJMF`IbeR&x1^FV}gmXe}Zk>Ohcrs*GC4kShRUL$&f?NiZ7WT;b<zWL9|)@BgK`^<YV=D^KpHtR6-mMzg;tbb({f(L(T!Aw`!>yPEk5ugLZ22xXg2<X$N28w`6jLqK&<2QP{_g~cKUREak+R}2oAB?Y?&jI5*qg8xzE^n$^l>CQZw%@CR)+$~E#5Z1=+V>Ah*r|@w5Qzz3CuHZmvlylD-NOJbp05zuqW_<ExunaqALr*r2kreylD4ra~HH=4yQ6pW9aGzFuPwGHgic(^mtDM6&Z5UU!t#=H;Q@9QTVKnnO9D=2@TZN)YFtr$qsc|yX5m&3;OkmkhZwZUjxIuyRb{+gs38kK_JwPUSm9}Qh5R#q*G_u5;qIDSBazQg20(h9f8}k$d@I#u6amr=07xIIk!vV&KJBN!yT|WSi5&&`!J7wUtFd(n-S5ZD3R*RVfEBP{zGfH@`4A7|KSaTGL*eN4)mgWj7uA1TwJVYh()2{<9|75pShFD}T%#R_*I-Y_49L;``b_0Pwtw3_3inUf@2xxgkRQI`@Q#`p;2sFLlYd?A5bN(`?g_j$euyi>j^dJD9336m~qho3WL-C~^Y58nVd`1>jkbrU;m0PoDqWCP<2)6Jb;!90)(N1C-W|@wnd|xuE45Dol@UuuU|DZ`~=d$S_c)_lVqi%3M#%@fvq8h2>cU@yL27?iT2=V>b6GwAJxSAY|<r+?@QW-F!*HZdjA>x(jT@@XZ*qNZQJMXZU7*tk^KqLF}lu|GA3G2t?;A`VCLQRC@zeJ+4On;UD4<j0n2eNT``>tsuD?|Sxa@YX$mPrkmxf*yALlf&gQ>-1)>S2&^#j*N5G2>QbKD+!??gwu~&0w7?D_iqC06V-t6<ty$U<VswB{83A2ET8Y+D|bik!Ytd2*<kr<NQ%IXn2yo43K6J&Q*|jmcZ~jgQTE6`beHhE~>oOj-N{-DHGLa9Q=GhR<q>vo?drqm3I4Nw1uN+ljlStix6j+vJx{VEBc!0n1(t5k%179GH^5wgk?E-06EqxicDOVU-}*ay+bJr-qmVD1}oUI9BmIL-lLrQSaeQ8;CT4R6kI%6@518F)#_$!c8C7J*}mDo{$sz;1?D%R7fe$(Lh(yqBEaPKDhGlGAB!oojDbXH`4rjuAHX3@!r0xwFoq9zKAcxS?pcwjH~!5NH8If<H`j#KD^vZ>YOK@e*4h$h$EEIwrF3M1Qt)>e)s}Du(}bgG8A(Ku8msCxjgPZX*GWH9|6c+Xsbqj4yp<y-Jc!Ce_8v?Wtl~_d(;=5K9GJ<Rdym&dgfIEhQi4L-B{rK^Jrel<*+kz1Q>tPzx##V6q-3~KA8GTy!V{2s^j|C+-G6sNt4`puJpPElM|I%^_Da8pByy^K?#Lh_DOhJ9lpiHrt_cCTyXm{Af!d*|tY(i*gO6X1Q@%r1{|WEUEQ{9&e{Yf-tHTSyN{vJ8mA95A6M<D&oG+p<G_lPL5OZifA|hj@u*rJFV%Uh~nJ$V%kK6u>(>k79HDWk9w4y2EHVA1zHZgG1Ug$#H&H%Xf;voQ&RTfl_k2}Nh&Hqdh)>6I8l07d=QsQIK<X{QaYG@-at&9}R#tbX%6svpR65>1WeA!3%j&&9AcpXA>Bfsv&BsUh{&&`DZ5A9`#WZ!O%48f6B0$K7p$ctCz3wCL7$Rgz|;mCNds;2&n@`h5}Nq2snv_BXR03G$6U3`E$8Cx8wJpV_!x8qHSJ0{_sgGL9hA)QPI_T!K9sN)-_SQ>I6)INp_%cEC6Q!L6UO;9+NG2{1>yn5st*_1lav}Bk?p>rwLcU|cRK-TM0vYMi!WyrY9kwA}b8abaLGJl6I)Jf-M{Wzdktj9XqkP)67ZrBply4kXu;jsv8uKGq=b0>&kIUZVnL+towZP>p5O+GTWql)z3vsdt=cIH7BeGGCL<dk=Ayap>tjFU0Oa_s<J2YW}?Ao{;rF4CT~x^KEW@UtZ<GC_`qUmvIChn8&rhMx@-n0cGbX&LtgvD^e3r<Yb2?JZ7qBsc=)lQL?fJDNOaMY5TJZCN>*gGWBbD!odx4lc;rf+6X9zGN`wL}Kv3abS;{P(tLB5)X>Hte`&w<#j<MY2Cd5bN{g2B;n*iL8RtbECusKQ#?20v#@i!t?rNopd0693S!ds+&s&GQwWi=e^*YYx}K22)dTi2R?b2-2){<AkHj$J$Le?)K4f7&nWZ8ntEX;MD+V!wt8+y#sZ8u>UbWOEzcn5%IX4`no%$8rnZLj;I4sEB(G(~&1?j`$<1xMUXq#(CBdGGELf5Z`vxt=IpcU(#g9@;_v26T60^*$_^p@@7ol{~I9Iixx)8i1K%bKi`G?jq8<$)D;R$AuZVgxwkk^`0!>k(4vA_k1jEZvlckl8HFF^5b!h;KADFY0M%CF7sE!CLE}UF4Lsp~(g5KEjo4bL$+lTeX7$e8?9v^k{jOT2G|TYeyu%ur<o>SKeaM!61(?XAcKou#z6!CEsRHjKwV=-H&~Mof9NRS{qG=r*9eoB}zE-hW+U1T{Z#_s2V?1Ig0YxW6B>|>(|$Kz(~GWV>u2PKjM)o2L90u@zOf)xrhd8TVDvyRL*S?wLp)2!&F!%->TDb;3U6dB>RXtqu5!FDfCXXRt8#fQOQx1HktEAGQJ}zI)+`<uuqBMh%!ztS={AGMbcZF8yPG%HVU@FQr+P4rw&ri*0RCAh%<C1&05aO7c^+PZ$DgIG`d$sAj*qJAfsD4mx0t#sLlJG4<Ebu2R(vVTm!540H#)TqeIT@?pz-;?3hSoLCAs3C1c7n4ayKA7Z>c&Kg6R#YofH#X)OAj$v@*)4IWOC&B`&!i&Ag6C?GEdw6(5~d4hsY2Y6k+aT5J^2B^osb1ez<pvyoNVEZlRA-aSLyZTTha5W}SV_6_0<_()P!b!+>DMth0cGUMD%%>)ka8L2+%yI;y)?-%wle_?~YEqyhxd>Fc>hctbyCGN*gGkJVKY@`0OCVuJo?M_?eI<#2V7T)(E3M)dM~{UPj&k6%RDNtijHZkYAY_T8icyM+NImqJH2R~md;IsotvMJ8K%1aE<3RXWwT=g?jm6^HvvW9Xu{J`Z5lSttf5BEBgS2A>FK}4LzDwtHApY-4ON((<!WWaw9yY=5w_sT(Pd9iTp1V%JS96Jegi$xtlKnMQkfmh5bb1v*fKQ&1pvBr|>Y<+iO7mQ*x6k?IyoK2QGW%#DbS);g?X`H{RbYN15@D$W2u=Nr)43k0Ix~S?@Z$(L{WLvGXf7!pyrR(rBW##HhY_JI&I#cuoQh()^mD<IW1aPw3|ShL%lJ*E+!7ainMiaYdOkA4m2Psyn$d=j@Wf4QuW)~N6%bX`GWy{f*#O*({v=LBo7*A|r7=+oidv9trzIFThW3Rvk<>$_0!CyP5?y1#QPAi@(7~`O3AKV`eBA4sh=Bq$>z!UPGF5)ZL#yeChVb#O1?M}Lhvy(fXA-`PEDxD!E=y;38fhpXLg}?eD?f{B{)PLPB?eBTkYs;@rH3p`7)Ui_*L(D{#~2Yy<oJ*=phG*BVQiV1iZX>D7A$cknmd(JufdLL*y@xf@z$JnW;HN|RbNTYm5rtcG|TzucDi?-=SjG&fo$d2`79Ly>4jxfP1~Y(IEF;=_idpUS6!+yk+x(MND%wDFR^G}>E{JNNQ_CPDDv8bx2=b@L=|wF6Rp2eKM$J6@<7{NT3O*Z>B)67^84CVQAT2m&`$4wvTP*n^;moVEeXP~h!(pc0!IhE&;`Qi=it~1Ke@D5qsu{i5yC8W#2Rj9kxU7m1CqD<5VHCQUmJZ2)7|=35SQ741@)Am_3$iYJr_Ls1u{ROZBL;6g6N=VJDjFR$;vD`+u$yc!Pl81e-(j3<%t?!k6xgAp6jMxNgKOfD`5U11v32|3Rjs4Spn|Vm2=K5w)(c7N*L4@Tk6PoViC5Z=8ud$&+q;2bv4-c>+>;_Wz~FG9;aD|EGd=)`Ca37d#~V=vH2vZh&vqEYbb+W!sh!V2BMAKs6Z{>_@qzHq@xhgPmQ>ym&^aq*MZd{BaKoAF%2ThZRWb4=^aB0E%S0Baj7yyG<A`FkTIpUF$rKI)SKZh<`1|EV#L;)L2LO&h&`iQXGI2q7M(EZE>rN4|9CK%ohw8~M>6hrxWj5~q0=M-<lg&4C1#xM55QEyI@IEUOd=Bz7aYQvrFNZFiJ}orSeak>6b7ys@;~JG1bI-dR8m`*ie+UG>MKR@iXy{f@~_<NJS8n^`{;}CaJDW(@3fn??6hM)L^8cyVo@ar)sN)XzzB%^z$TVO$tOKU2oYv{C?dO3E6XMQa4>}W&Ap|}s?+6&nWf2zG7P_>ZO~6hX*9zq4fb`>Sgg_?9@%7zh{(e^N<q5Oo)i&!4PXo_Su7I>x)-ZTX^s=$@b4dw`hS@?;jEaWPccBy+vsaTXH;Mmc2O*8=$U$j6JOCF7&m)J@zA}dPgQuE2~6TyXrB6+-^6rgQ>J%9*71F{4PQz(xDn7c8WwVJ7l(X}9R@l-1P2dG3>K|j(+%BaWv;}gL++Y|4fehs(T10td!9EO8>RX&X!;KTJk}D$RF!6@(jU&w6sZFnEt#ka0Z`S)b+CA<h=JwzmYjrPOwz!`G_CxduUaK8RWi~}kB<sI#FmM2#-<#_+Tc<PEmJ)OYd{2Aau6T;l=9Jr#rK1R*cyCX(C9)@>)&r&@(;-Pux>3ziz-7KvU2uz)d}Dg+#0FKT-g2<6`_w=5XZu$L$h;l#4!PvL&z6Polamz40Bc>>GCnbPZy3!P2TN__W|EVN@fU@@pj1zc@H)+2OU>$clj<Az4NzX@mokn+wifRzv@3F+;i#}oXnGD4WIZ$eBFF7;}J{Xrxfi9*r?v*U8yg=9n}_qyD1jUxOi5X;$KxJg@#}Alw-=)70k}0^Z8bBq$B8$K;SD3%qcvkyZ>djQQY>8NY}r<C79E>Nc1HHGLYARXCmQjWV{7)YU~9yRk~K@FJZf8^PpQDulE{ZQox`>D@-Y(Y-$`v9z_f_=%F{1YkzQ!K1RqGuH4X0qa}q3dIwVJC~#+5?8iaCnM4ZA2e8mynBwZ_X#e8bE$IXF0`$tk7Cl(8$8zH`f7E(yQmQw7{r&ciO<Vpx_4y_mew|BUX93o@0eI4oEeh$9yvP6c!U6ml2P*tEfOdmD31@WfMBtlQR}D{Kb}2m|Sq;_xlYIgF*M^*1&~h9J<CfUqEinASl?(cGw1#%3qlmgE#YjRbHu)0Ey?TZ70}5f6+OYtMLrP7YPxIs##?fTs3*F~S&Ps|-134=<7$5W_(!}wy%SSig0ZYV>2?Gs1PNB;xqCf4SslP(5eKW%4L+$eQ={`GjX;c3kXsfjM?C;Pj-j5n4fU8_vG9m=JB%ZX1$)_H>s%12Obz&+E{hI_3M|mG9Q~{!&G`;uhB5=>63rZfCI^OCF@`?8pq@R}LaN#G36CG;YtRGoSE3B%CjT8=CR<E`oPC=R41<!GxP87P|-+vV~v)hOxzO7hJ0njvIAnb<JSr;0B9gIhnl^B^T2P&Vtnxr*1N^=@6@-vKVQ#w?cfIj6MLleS)cLZQ0fAFOM%Re3@EFuRx*R@dVZN0V$`UO?f|0O0B`(bGJg4wZyij?=l=LK*VIb8n23jhGp(xNh8wD^=k^*@z?kFew#Fsh%f;te77I4ka}sl7o;41BG#IeM6Plwq?X%*oOag>M1{Z%XKH;RIx4W*SXWz+r#YWVHfHkQ3b7Y3jfacNE;D%I5^L!^*DmSV`*JQxOOJ;TKKwVciEEqoW{olXMpJrC0@J+_XSc&8S6n`=uSb`|O+maw^%T`L8g4h{)ed2Q)j<J<UL3>T)I$vqLNyHRc*5-s(;DW+2vDr8H$v49H>bu(i*@;|=WU)z!&KyEP?IwGY7_qxSxeRvXv)Db;A%ah-|QFJfL(6^7eXpiqY2W5hs7F1c0LEZowRR*)DRne1x@eETVzb-s0zfxe4YD#7g@Jnu<E(x$0J4v=u9TY7;Vq5>b=PXBk<DNLJ~h#*>$Nk~gn!@aU-)<4VC;O<FoLDX$aJGLo&p;y~3h#cPnj16<lj3tZi>RBGWT{3SvK#3SLsD^na#+x9sjWi?M>0z~Oj+aP>TBWPnuVPh)LW)U=Mc>k-_jx~M_0m=*b0I#S;0#F{$?25`RRm)}s7y7)>OC*$Gr>pR;q<*KGmGDK3`-Lhf)#U2=;mVxMoVT<yB)eHa}`y%pgTHsRga(`cle0P>8NeiYTL5gV^dW7AO%O)jL^e>tj3xLfEuM<4x<3jg>{amQ}uL!u>-9iZq-7fil!C9{vbXKZYx+L!ma%BtQ7`T6=HymSCAl^#h4L5V>+zOr(46(Mz0aQgDaa=YYSv;N&#i*K8)deN1?Wi@#u?DwFv{vkokQYrVkT}vnFQG$te(oYx!Mse_1f7bA+Pf4bj|V&t4Jk(AKMDjuaY;3uV<aFEU$gsvz5N|Jp5&j?4+pBl<_)SQnVF=ulvjD&mr2ReNf2q1N+I#$J(>349N~BCrKvbc4uXh})P&Y)ITYY1)%*)by5bMQ$uyJ|Vuql7v_4@Yjxk8+uA{tYDJlDY3wGz&lJg)e9pRJ-2!|b3uLYHHLbBMju-|*>zB_1^Cmka*zPPYv_$FEFIr9J?=B8al`0IldGlm;+Z`dyZ7r74uKX8;Q|8s)P>NfYI&F<90(t=m-OSH{?*EQ5=_zy#xi=w@&~rCZnyf5@xiuGBnpQeF$d#52K4RvFeS#mNA0X9S-JVobEo~%a;C^`_kALgAX}+vzWWx=M94x>dtPP7xQIjsG=qN=MP4NAc%`0<al*ulbUwgWWk~1D(5o;xgzl0<SdF5Hdu%w>=De54fDW4IdQt5XmKwiHzK#!S)%AQ}Ca!@SF#9|pew#N0YB~YBEGkP8Fcrm+$PVeZAzB0WqhYjy{+I;J+F7H&B8O-&Nnz@ubt!yNNKmNMki)=p0cKeI?K15633dR^(vkpM(YLuLd=8{_lzd^j2Xg?n@ZC5jrEkQ1&=wBW{4s@_d5Eg0z>KtahYXCFOdIxR7~hGzI^r^AX%EUoABG-K>Lh8oRT7rdNm6T=yfG;Wwg~>HS-ms}{?Yc;-zxaGI8;WZHdn8@OA`FsMJndl9unth*~Q`yENZkw7tfB?<A6z#L{Yx!LN`dSF~Q10q_CO5zidsIJl+?9c6ktvQ8Xzob9L?-R&Xx36kAds#QX2htm+blu6u3=FW2W9<~f@&8eFn0i`jMh3OwV0ueccO&5=9NN%*P@SoTIeLNquCIz0Eu%>=j7^~Km~io4#*GbI*1Q({Duh|(EIx_SE{iD)DH;_8dbBt+2YT->+WCC&Y3%I1J<A)PeW0%MS&$I-%B@fDMA1koU_kIBDB2y|<Zh>*PCYrE&S<^}y(prHo-@Lk<Xaq}bl&IAql`4)#@qA?)T>iJ!(kaS?i`U1$YX!!c5NDp<LxjMo(yz8-q4xLg0=KVw&MctxvfoO2#EOqj)ZJJVVZm{CSr=7%E1GCoBu!KW2B2BG=nq&kI6jZwWv|X4Y*^?!oToW(4sr#2qgx;`DDMa=lj>g9FcmMNVlJWD{N}-L*o*&Q>!i<t}UXT`)FeUwDx9dX6^A8F5T3pDiqxKl8RLEhig_JkYdX)dkQZn{2iV#;f+2SCd)(0%qyR5Zpj`hl?!a*)<euM9UO6^uERggxaPs_*Ak0xfbSYlF;+f--Gcv52ECmQi}XM<lWA01y{_?Mb*P8$Gtv(=w(g16{pp9E<Wk*z<PNg2BR-XPsrir%VAM`IJk_g5;BIU1RJC_}x_q@Gep7cqUjfIWG<XVL>{Koo6xc28-v^RV1&$3|bXy0S2Zot(_gufqv)BChnFVn!4mUJ1VMpuWg885+&j9AAb5u_*<-o$0RJ$}bD=^nIOPS)+?`oa6V0_V&)jIN4P7ZnAmO)#zTpwMS5#Y|#32l(mZ}mz<*!%h3O-`9(yr<#xx!n-1Two2!RhA-hHwljdq)Yg^_7Y_BxB!wEg!Yk?rs!jQiu28wu!!OKt%S%!69IdxGl4WFp13S>{W7FSmS7ojXLd>{5&F}o5lnM+}E$3?u*tXLnyp&$?9qr>nTUONZBQE#WVd@xE)AB^P0%Dm3ot2&@Xk`iF{<heX`0ab+6v&epGl}8<XEG0Q(_5&-@6wjBz-ivzp{Aq20b_0Fnb(S#%UFW}A8^|LUbh6(O{almv1KYQYyN>+M*+JLsqCht3puFqngw}Zv@T$S?i?ky_zaUZ?A)fP~L7S$=49!7&j7LjSi7O|BfA9y;o2BmckKd>5Q?G(JOVW>V`47a;?dN6x$NmB!c%h#+EMtH%L~~;JDFRfd1;}}iu@{sg9ZT5Le>m|cUUZO{Rp&_$lK8N44&pX;IZqvZSlNOAO~{X5y{sOM(Lc-(yG0G0WOB83QdJ6vxn<)%q3;w?J6zaF{3mXiqz4Q@m6Qw4e~H_V#TLH%#^ouTV%QVV1_oqTwia_7p-UP0osMo;tX@T;$E>IpXkJa^dK_4*bcD<Vm5#y7@Jh_RXAUjqP+hRPwJGKdgMN4NPAaof<l9a@$jn0eT4f$(39y>J8xmp#CiAWuav{o2WMy#yd6ln{ner8wgwtPveQyP)=-n66=I|qZZRLB7HN3ez$MH>l4lO7HN#@1CV&cR~v^P4{X=N-~kYb+8=zO}0pD8C&*y_W)`g3c#M~R|3u=P}^y@-ye3za(GWUTJI!iW|uJ=iPF#OJ6niU)<h@X@{!sJ3$I%WcGqKJKYlor%Y2B#<`3;xV@0;HT+q8@hTUhS29Zwb&yKE+(g?@r;%W3BzPD_kEpYK9W%In8=9YUgHBIKN^&_6FKBUf_$jyg(KGO)^V}*-R1t2KXYVE%%3H7x>?N~+?UgDXosPpf0Y%~r&N_3E4oI84t+Q09dU@GFnV8zQQyat=mypGuteO3Y)--z&9QFETC!PchBPtp0|O`AI3<K8G0T!O;RZuT90M805L)yAGB25%h&#%L;!0cc8{#p6Hu+pD5b=ANh9CX$9&iqt8`Lyg^v#_IuO9(H^RD`iCJZ}qDZVdOj{4;wA;K|hIzgYE2eLsKp%7GeYU4KT_lD*$@8stuP=GWf{=-4VFoD1p2-=Af9J=5X(St`Z8GaDKO0UP-WGSG^=aVgy%gR0LS*z{+ac~j4oO-S*hU_Co3UXkc5grk82EFd>F-X5>lV#}jp&w?>N7K(LoJBaXbMjm`x(tNs(&C$c*4<^h5$sx;FblMLMO#}ZiF};4eM_E{kSmazfRPkzt`C%5Y}UM&fJL1=U4}-S-g1ARtOVnP;w^eKAfeTeU6pojL_^a&tqX=sily!!6|&ZGnI1&q#`YEJ!s2@LByH-pN4o?n1snkhsH>yb%GUL>f1FV?)F%L6K_Tvjp|qXpp*5ySTrH5nz>ZUi)Mj`jejiB<HR8XJg@XpIdM0Viet2;>5}k0O-eUuv(xoi#B!7mYg5d=13o;chF5DajMBcO{aSg9LtZV1<!aOSHd+DXDGR&_A-l8!8wIIfuCZjKw5cJaX8JfV(oNT+xT&yqb<e5gt0EG6h@=F2(K%_OX>cX<VfVLc3Hd}|T>L<$jW7`FBtVw)s&_sSJU0i<LZlLhCvf2dSan^0hZ8$nbFh5ic?)~t2r6$%!0F|^HQ~-?6^uv>@QDbigrQ-|~&#Dmsi*zh=UT6Z<woAg;I~qh(K{g^#75x&DAXIkm+C_{J`5FOM-h;FMv}w~|@NxZ=Bf=UPml1X6(?Fj}yzrbxa^@q>A&+DTs{D?e(5GS28m(cb<=6ixQT#M#{8-&YrMn5JZWT*)tAQO|X)s4tZ%M4Ig$lq$LHmjfGAEPMc&olIlOU(riGGF3YUu-D5#D3f!I_eY3h6nMXBEE08?ce0rfIx%Q&T#z<4@<n8Kq(e+y`i<Zn_6zKkKf5qZ$-W6)8tGB$|Ms5EH#r9-(n2^;}AqA(Vlm8=-)!PE`#|H5+xR_c$(zNukc&-&+j?#KCZXow!_fq#dF;p0m_hj-ZHbohD%hV@R;S^?qo~Hi=<LX>XNn*J}+4oP5R(W;T|TiSl3KeN9<yI4z_D0ZyicK9T~jitjD+8~JgAxV%8VR^HMB|4ncpxZm?qgL?RlVYGF{5;gcvl~axCgPFCX=3W;s?)oYZkUb@p>e60dHn3D~+x`yddB@J`e!{q>Vze6}ay@*&wra&MJoqm_Ud}_(n<#*@>>Dd(D-r(o0;TcZZ&cU8h*8Gz8W5e3T@BHWx;}x`UTxog8(rp+bu)Ih(d;E3`&r5qJSouOE=wmCd2bXC8wM^bomk4-3Oi{TNJDAV5HZkw9vdkdHF{kZ?m*S^;*KzC79C&xUMKZN@&qcZKQ&JiF);&x0;V+Bd6W`v<e9M9P-gdc{bpUOOGZ!=_^ONiRLQIGoD0s#r4l}vus*L{CZ>uyPRhRyz>s3k)lYhPgxoP)TF6HSGB&mEcP5qCz-?rj`OYv)kQ<0NlPmFtz%&faWppbOIJkvM&fE&he{7{i)}k3~uKa22ntU?g5#f8iMZD%Y%D?K!GZ7%X+=j`wdt&327k(MK^p-T(y+%O_0@@Pvw&R1w#O`nijWC7CyJK<yp2#PPof~n)+5a)7#6826WsvWEr<+_C&ELW286Tragfbet6Rq1bm*NG$BTv!S-#*Ar5OPK}d(RaA1^-sY(y+L=@c3Vu_e{RVF)<j>Q;HjOg1Qxk!+)I>v|W56m4%Ke`0xIhRQMUE;C0%=3i5ef1DcY*YZE%pa`b)zj@yltA`M#R7LFmvu7DjmtHT+)G3nL>hH>Y(C3;_1A3`YY&Z}gk-I*2Z%*(!Kt4YK;Ug#b+5wnlPJ?Xirv^umuBy&3@2ekdVh6A{<xRr^~JIqTJP3SK)4=rH631s`qSb8fRG&`}KJ$xtDFDbX1_efYRM1$Xe3^A3wH#(<N(_tyLa<^un$GsDHN*CS<$;^;8zr%HBLS3pEgO$8Bi(pbU`s9$?ozjVVSYYJq=x3mTmo%7o_NL1hVv~{5R1Z8V#Ac%gIMGG@rxRrHWCe=wRvnfeOIW5~Mmr3E73uIX?hx6jBJi2L9*YTChR3Pi!CX@0?~*P5O$3aqhqIKdN9%qV)l=BuD`kbZSx3(M?VJ`o$D9c=F@zvw`IRqqt;}{hIm0uQ)5)#(ElH-1R_|HNkPlYX=sncyY>=7BjN@(ch-42l=w~kYWO^y7yu=d5ulXf7_!R9gUz|10QBBET2AC;$6RZ^f?}sYrCW-G0*rIsvE9g<fXxsjTUVr+Pofxr8l>K(;3}_(03p^{M9QZPX`hc}>3Ps;|zK;!Es(d!u;}SaUr)q?eLE}Dys447PMNq-ucR<|1Ga<6`%X~#Kr%j0D$kbLA(*60B0u$uOuGhl-r}Lv}WB{7}#+pR;ptly<aoL6?vPhgjB8o68ARjW&L=l+uxx=B?D`B+npPqY6&6*DxP%99Tf3`$HKm}AeUC9CLKIpinEBV!@Y^*RQfXiM&$MQec5@@_cf#k<Pf9+Gt;-pEVzH`R>-mHVmO`1%!8D6ybtx40qQ=j}k_Q`jPPON~}x{FyU#fjJ}ut#xH{7W<)?y+Rj$gA8PF9)hiJ@CZ@prc(>VuELBq>~Vl;}s`tMq(w`K&@$Cqps{<gC5#bsgWVnnsYA!d@HK@ZwbbM9xg}4iNGtI7<j=40d>2=aR~(F{38m%qJkcKlbhnA;>ks`a;{Ih9Ouhls%Y~qSZLQg8YHo5iS{3!eDi62N8<gff~P<yw`W+4I`L_OY$x7a1+~P3igbi8aM9U<ibP8m(H)00Sngh4j7=S8X`@Dj`w~fORNdnXSYI#4q{Nwj*)o*qq0m4~1Uj=E1!{-cX~uA2RA9YHzOZHV*hp5rX_BH@eY`H;2zAkGvGO{&qSd@pC;KYc{d3_pBq_=J)65UPLIF@13oY@}XX*Q&P|7D>&L1MnA)##>LBRFLMxxvT^%f=3d?6~~S&bi7ntZq@cy$e34^<7zLJ)K})!<3zS$iN-#S`UQsvJsT0L7OFffLMnNpToSpe3RJ$mDdD+E6G^h6iUN-FN05HPamSK)+%n%k{5PDz*)OX{ylM!jjUc092w@f`Rb>x#`D*+aj}cX!t8Fq)czv&H4!qgW1a-5j){L4p!JYF)#d71S;R(PvZ{I7Ma%%(O#=AWLc3dVT9e6Dv+J^8KWY|u>qCayqbo^n@kmua9Xnoe5JOQcp*2K3y%Z-@*_x4jAQ*Gg0XTCh&1<(QEPE0T161?f(F!*6F8GfL6-k$dFfCmK$UMyE%)#p%?NMKd_W3)54gyvka%xDA-rl?&inKMno{GK5K$}wjzgR4q>yzYU4^K}RMnTx8n>{5hErG&caIEJd<^VE4T7Z(n7SuVXYdAJ70rj*lw(nd@-{y@prWVfPGGm6{$I@^Ts;8Ay#ku#%B>X47<Ij2gwS*y6n0P8RL)MIdIv~%<|e~ZLxY}+pH=FG{;s+iaTKPc(&O;Gpn~Ehpm(}#lwFm=;t{^Um)VPbUZJ5~83_yrt7vti0<7N=rO=M37=ULgRWnEYa3s1C3vH{{ZsnK-A^Zzlz^PJsUcvK!=+wKUe;8mpVn<?yh&Tbhdn?%ys}F$oJ6CNk8e4D8?Td|tv_k4~*D5IC6$M$3xa<nT7>Nj8hvz8kl{5JC7KL;xEb^%kQ^pnps^<uX>@RG+kQp<f^1*w%8LEz?Qti}s6`N56uUjcW>KXs|u|Cg^4D{RfDX+fj>-})|DX?lYv&)@DpJKsx3nSMP)@kkwu{^_W^+bTb;Ne|ULC<ZaKwT0^TE71vQP*7}h}IEiNd*@)>|wt!@Or45y&TW$x<ij?u?ke?QLORWDv^mobq`svk2pLC${z9IvK-~{q0&s3)YW67;ytb;XF;}xfAmHYh8}hlc{m(1Kt9i-P<n?W=&PVGxs@qX+uOhNp_PJ?30+sw;jV9l`ShC~H9qOS(l!%kY90c)<D`J7$N{GDvdgnsS;MbRcUkgcb3+m*iZyJ(Q>2GSJbx1MG75FlGrx5-y^rG!F-$zcU1zTJluCQT0@Q2Hxj@ao(IlRK4m5kz7+>J0G~0q_tB47ivtXmGw1A7rTL$0z=eS-%?x8lrLJS21%|}F$`5V=?2p^C02?L`W^(2Q#k4x3#2C*|!cmFeNEBcj2iO@NUetGlcRkIYBdZL(g{&OY`7>}yAvPv;(U6h0VB+HpD5^e`Z7{0|`20niNj?SwL+CNPwL%06;#O9qE(xSF=8>NR&dGl&`y%d?vb{&ti;vPV9ar_(2GeBM9=+;EhQUHKeK*OQC{_3<iWhSqEIVSGHd}Eoga5;R8iTlv;D9kRrt2{ovb;M~h8Z_V>g!=BI7MI<YrdA+prYEwZk^`pV!U$hrp>oryDF+1U>xM4p<!nN5ox(Lm`flEvLQ$0uL`RZGIuu`N@-rKl>!~A;9Nokl55{`0Sjd-=_blHL=EC88=>i=mRT<dH!)o=c;Hk>ja|<2(SJ#pvPOpN<s|qt3bA+^l;_-WyA&tw*QC`7*H^TU#pd^9O`yphwV<}x_CDzJ_c+dOBsP+P(xe+%A`8>LCy2r#RGu7r0K0*C@w1++Tt9wI|$*VT0aS+GrEg@bL&}?}b6y+Ju@#zObQv7%~`s^(^KEDpaJZ!jKbPdeVgw51iqCzkA65Ww)2(bswR*bn<qMt}7mwp@3-@pNFLwF(_HYbL*fwl_Jx#0G-{wV6!obm41YB*Iqf7EC-8a@0O5x1`!7(5=fisNE#VL^grJeNc|^-HWdkAnuu2SOw0@^2%PHj(YR6#&&E(mOzspmP^=OxJ~+rTH_xqWBKrI%FrecLlx#c|Of-RHAfm^H7_qYDW>9rUYd`;l6z14^!@1Nqy_!&HBc%r^A~~9HH*vW1j|ZvH>mFYl5f1oQ6AB+p<)(rnpa=!xapXR_aI0n8;-AoFoQkr-V(A4p@Rye5x0<fh{=EYDVGoUjbkdu-21?NGEcblaFsv8epXHgHkHQd=atuhZ)C*Tp7=)@3Ka6i&|R5!?5^^oLp>ZcH4$6KIP%3G%{<Q{SJyOUa7lM!O6(Rd^7mxXF-G^ClnGn#G`N^jDfZ?V`YNostHgC#SfEJMO6GJq$mUVtf7FD!gBP8Vzzl$W!1eP5%Pr%2C&W@-oUR$_vG-%DesIF#)FFE!)#=%S>{R8Toj-IRt}&+3=y&kDU+Q4BtvUe>UCU23Q2*_X<3TowrvpuTl^D;&^&lSMkHh1(fW1X@mo+bd)#marhS9+&lkYJBPDK#W`f8e<~aj^jU3YYcalSd)<KO9Uq1f8iW`MR4&l><J;nnnbI6t;$GPz<hg=_kD*ow%>o{{rrCbo@e<H>UgMt|@4@VRmNUa54k_pLy_z!c42yOoP6tiZ7X=EdS6TMc##Gen?ZWCb5F-=nLI%kA-wy4=MaEU|C1kHi8SX%=9>T?JYLAg7v)B&YSG5tEL16O)g7~Kt->JH&uN1?qw>w!BY8vjsuo7*9c@<P-+sp7ir5Pr3mwZdR3(9#yZjwoQ2uguS-Hz3lNRlXtmkp@I;h|!PHaxJw&{r?V)1A8*mhk=Q9g&yhu5N(x=t8vbd%cw8r3}I;>l|uw`xWbd48q<$dz-lEz^d4dboK14Al|6o>oSVkq_U3<eAuUuX86nFhX+K${2{H<4ad9N#-OrW^%)2g`<Qn@MJ0us|>5Oj$ZUxH@0u=1l_c&|Gy5u@pxWk)JD#7F%fm0ugR{b9Gon``_=2vX3&=x~WR=|VqR9Z^W?s;&IMDCXjLO`lJf2x~U%oMz3Y-s{}q{(?#P0e7Yw6=Hg2zG1q4MC=`x|<J<pg~kq$gP$aNi(Q41`l@wHj|ts`#~-tFU~iiwr-s%aI6G*_dqyFI8&?I0>y?$*b5AjZS7aIKIpV3*jX~U(`jOwdi}w_0sMTmjDQ2^0J4zxg>Q&zrNc`oEvbdxjIj%IY7E%#jm9P*a;W|3R6OYBNUi|7Iq3T(iG4Z5g5}kWble3G)1w2r7xBew%0}aU)FV)HhabVGp8@7^rC~r|8uRi*w+fce$n{sC4kFxQ!#6_3ajg_phJ>~4JgAGmA|`p}Ut9jHaoyGy+wj51fjgV0Srjl1KDuTqV^B0v@Li7$Fiyv5gBAA;OJQG&(N}%?!^&8v?yeC?os8P?`K#dJh4wMzf%Poo^J)ir#hjD?pad_AlaP78vU%@IVW)Y2?*wsl4MYG?bg@-j$PQJ4Hx2d&TQ{C+v@>WhLLcqOVRro7wL$vwzIT?{>4moC{0If5#;1CbPY{%wX_WZGWdFH|)OE)c<}i$O{bNl;Pd4D>L*9<v`S{l9$WbNc3i5942tuRT^Zgsl`tVy1ar5&LNC!N@6B_{8`;UZYSuP|?7-LNj2-dqU+%a8v&}Iv>rCd4f;a%L&!)#b_$J6rOY8lJ}r6w_XDOUiU68OuyamDHd2SW`!iq_n&x-yA|mM=njSw#kdP-MPfT7nORqL!njM*!OdX_@dw>H3rgVpIrRNcqSDx|3A1Bj#Q*jU%oUl#!K_J?Z@C@M{fcmTtv(739M%=z|t9wOT|P!UvWBYh~C8dO(Lyy2)T}98uskK-N|d#9Eg#L-Di^EIleYiEqf~EW!K7QZHW(n+$GX**x2=(yrvEQz&w+W17y89aU?S2|uqXTzYzwGTT~%-PH@qvnupLi0Pj<DtsO#fVhJS{jvpWD1-~28Dt3;p%hMPik}#c0<d?eXLuaJIP4m;BqY|I4ExMW22jNFIgq=D1@$Mwg6A`+?zj2I?tI4F+;{L%+nVn|N$9NmtS3Ae%ES`sLqoNRw9l6>1sojOBIzcIF&8*_t@Wobjd)nkM+YtW2lJw!SBG8<)gZlTjdPd0Me1hjGADe`LoFmvhzQ*l7#(6eQ>z^gSd{7sV#*UXbilFRnx~$-(!rQrIfxa@^!l-oz-DUYZqTC%$S>CP9HPB|boJ5{fMK_8W81ZqMOG$Xd<zOHu0cJT-G>lM1T76cT0_<nS5lqV_Dr5yIEu>F8w4pDt2afpvHll`y=O{CydSM$1Mo|Kg|vp)M#1ix189r1>YMPMrr}HJCGPyt-@{r^Az~3tK706bDFWL+??e8Z>rXvME}--@;XM&Y-SNQy4pEi-rt}ksFDT#n`1KUieyP?ESDEPs-w3k;7aR~qwBiL8r^aD0dOojyW+F11!%iI2;j9<c-RNc9jl<W9`^--;$ug<x?wG2S-!RLC!@AduHGnCNqrF}Z#BR>aOHNRxggW)Mo2_*V-i}T%sKrOvEHS<#+?4-kj>A8l!~;|2=|=`e?gH4-(#rJLOmZZ7Y4?1LimGDz^gr1Lfqg`>MMd)|?v?ph3Vv6v-%&SsYFR2xms&tUbXUZR=4dX#<rW-UIKQ!q`%D(Fy~tVxeq-f71ptNr?VBohdLaa`UhSFdFp3_^?hS*#g8hF?BbOA<k`rE1ax2-vIU2h6O}i9>I1nH(?UCqZ5$>Mf8VMlLynsbbNht17911m+i!iAtwF^?v1tOpiK$`4rgR0NrXjdZeQILj!1YN?=E-4&t2CHk)kbiXWn5`KxvzODN<Q#wCyFDR|hsM7H7ihv$bK?ySge;WKqTE8c&?&dPHz*<dn@9Co+)AI79yBMyGaRQ@8OKuqd8pjl&3wxe9pw(#lUs>UhQ7|up#=)P-y+rV1(rvW^Ber)#|VwRPY8^+Pb#53j?3-^SG9!?8TnuVb%uO2!%kI59^WmZQ)G8KoDArkuoIG>Y#ere!;4PI93A2y4^8ktmnrUP-Frf|%!l=azr~s{%NldNVUT5cJ8Yrm%{<C^gCB{31yn}rr;3Zvk|(09NAbFLC=>}BXSz7iHl6&QWsz}5fjkwZ1Iz~8=*^b$X$Z?Fd5J@&xD(}R&*21ePKZcPXnpQTCj@_OdB1%bSZv(duTs~HZwvgz&~!&GXyx&?YgF3BF;xFX57Rf35`DLe1P`Tvs1=Mai!#n8AWFK^Z;7GL)(Lh>bO|r%v*s(I1L?jm8oO0{CnV=V$ect~SR$m9kQdd12f1t=9O6n|FP02?SBepJ{V>({#1D%7vY(_*kqbp2o+CT2pN}XkIIt2(GXV@1;ZJX|jptI(@dOR^jA{tQnkz~b1<h<+n_rPfC>@xVj08bI$9uDi#x!IfWGdOA>0GZ;X?b)YM21Y~%MQXrGu}xXS~W~`(Zdl{<ky_)B_Ml(KJiXmi9-^-@U#Uhg6AmTyvksHb6sMUQ$%Ble3&cnVlK55U3H#pAzxh8tV4EN0G!7kJ#={-dy`Y>!Wqg7$-74@g|E80Eqd>_=}xb*)pT%sH6Qe<`BXkz^w--rUQ%*3My0h-KXzA|4j_a{ZR8XDO`0_Uu$}u;GjKH4O&q$r$88Oq@3nttX@i(2Z-i|K(GPtf!txhSJgzW(1Anx5)?g{;9ax)^qh@e7sC#vkJ#m-``1D`SNms?eUY984v4W@5<-E&L%^sk81{5m=U1$kx#t88)@)7EAnKCb^{l7yzlBmbD?pl6f{7VJ84M*b$E2;FTYH?^UqHsY#1P1Q6_>E@bwI_l^z&tNH06X!fGAtW2=6%7TMeM5cPh=gvn_=|~$7wdow|~lam^{Oyxy>jz9}Vah7P29yzI-S^7Fc*GGDDX2UVr)iVKOpd>cj)UOC=;rGI8{#)SY{tE_js*RtAN&I?Y3?{+N6U$$YiLwMVqB>dS&n%!Jq8ra!V1kymw2dc%~Lzq6yu&U_*c_Vy5Cezy7fLrEYlrg^YmynDjI2P!S3?a)cee}oHOLGl9NH}L}QAeCahB}GG|P}G$OYNm>#cuxF&y^T$CP0{I1dE@?>3kW_r@R~||14$StO7rTaE#M@!VGKGIhat%%3ocZWA76#}2qO{YZoK`yliX8n+g1h_!E7f70({9sqwFjwoq<|Pr+2*eTgKRf5g@(#XTx!dq)pS!lnTQ+3vySl17%pUC5s#9ISk=<W?Y(vD(8glhV#~gRjCOe5eIo%2uongtlf$)!e<C*>?e8zyAF?bk$1WC&WrFe6s({ud(FYv3jzm<-U{q<jYNFK*TCSE)G8U2K~*fmC=P&SatOfENM4?&yv_LlX{5W<x_B}`2ZjduQJD(V^Fy311YfC;<tk0brb;!>UrC-{7AC<4@)Y2BoJs)U?7E(7(mD#))j@FMon^wZE}|umo|8%}`G`r##f*G*)a#fi3^ZU)0VCyT7#m7x(mKjtfe4C!G@ID>{KZNnjK<({$o{o<5E?vh22_>?M3Ooi>Zu`qN4?06MGiUCPPD?Koe`!tSc|yu7NcvQ8}83LRGf`6vDK<^(2NF--5mWh@!w!6sN>s);qw)R2q6;TesVwKD#q$8U5oIhWjnJ>ATZh{(@ldVCyH-$9;WA32N+iEYvOY|tv(Z^#fr;aR8vI-iV;2e!wqMOi2HmFu<254-IPTfw>({9S>YP=YG9WnCoAAISqiU};(@k>W3F=Gh&tL>a=$UPH9HCCgwzMo*2RP9kRc0n^4&g>>5d)}@&3%saOG7nt5OtqE2ZF{qNjZrmN&DDrTJsdIRZULr`HnhGJf08)$Y4q&utop@Q>0po@f{%SAW&%&_D8H$4SGQdi@M1%2eEf8bmcO!`M~qV(T%JTzd0Fg}2-LLvXT^Utx(lvgzdQhC?T&J5?uqwoKVAC^Gdo%Ip)X$ZW8k3Kt?tn;h&c21X0x<4~90hQpoCQ}R9O&!4xfynlo}nh-dw+C)p5c%I20I020U{HYK5?cV@!{eX6C{&XEYB4|#h<FywZYLVf*e9$9T0(o<A3R)N~Gr}irF93-+XkUdmRNjUHuEq2Uege%;UtLhFd{*2sXuiNDn>yF4zzu-SO<0#~zlR~gFLrn+sZq6Rz4K<*Yf3Mr?gdrrO^3YGF|(l~C?+zJk;qajeU&l3KOz*!BVQaP$2cEZuM30^qIiKRv@+s_Uc<m`=)}YgJ|gC;Tv4x`I6w?{x8VllB%peS)<AniEOC$f$HWw;q=_Ke)3=6EgGLLV=5v`Kl+MU>d}1_2_nnCGX!&Nl(2C!Shbx?`O<0Uc`!nPre^Hjnz39y%3@VV|eZ^xMrSsuqXr9gec<3!ZlcyZJp?6;bu_dy*1X2Hl^on9tf2{C2<=En3o<Rs<c(AGSo5Qk0XLMsrPJ}R&)mp=`r60yu<CR*|{S5RDN3%RZ01VGVEBH=UI)IQ3uRUuxShVnjS=M4Iow8~)`L1GbWP&W@tls$$cvlT74RR%BB<^#26rg6kis1C0a@7K{4*IHyp)aJypmBIJlj@3K`=Z$kfVRj+sCqlVLs=J$KJ*W{gMP#EnX6u??NjU8zjlm6u`o$XZv%7LV_D@uXpmRgzNhd_M+6yg{&?}!0*vZNi(mC3$<V|^f{N`K@KgOVWDY|MEy%>zbTrIL3mdjCcTC@3wgBi6f?4F^?dl)`GtM-v>CQ+bQC@}27P6gR5ObNJ>{BVNZz$XZcNr<)<;fq?P^vD}wTTe4g<PtAohol~95<11_+WCWgb)h^?ih5v9L3hyR;iHhBdgB3(}%j}U~qhh(uSTGRQG~N`y$?iA!i5{76Sr1?0IF^7z%K_auDzn6DnM>C8?2HXn~&ba5q!7@6uh<U|O|n^R3L5JUw^AG{9zu=BRKxmY*6yum5v5wVGZcOU*4u)3iZ$tX2TK;@!;%M<~#<Y^m}|*m>(2R)VRX0TZ-5X3eilKOsXRXE6wYmOv@no^%X{O!8<s4Tw75{qpQShWb~4lhN^WFAQayO4?FRSoWgfMXn7ei=88MYKZaop05XR;7$meK)M}d7bj{_1q53X)=|902S^_10FxF>8hRv`=6;3W#o68^VeT-FX=TIBwL6pIr-X<`MTj$L8TI&xSFLki=8ZWl3f1Ssi?SpuHvP(j*O*bTvz%)>TJ>@W7utIZTOig9Oc&fukFI(C@O9BBOVLXWR)OwUh0Xn$Jqzuxoy1Y$rhPLa-qMWe5Cgy+Tj}0w%LI?@`yCp1LmfiR;NToeE)M%->BD_xAWxy%xyf@L(BSKjSGZcpgBB0z?$Tf;bfWg+j1qsE9>TLGSMCP&(`#buQDK!yqD78*(8`}}tH#}y?BI{|z&qfV^!Vr@P3?T2f)aOLuj%v+M=VflAS8GUKE67D1neekND|w+)D`nUTkB6Q+EQD)_R!B;Pg?MJK6*GtZC-@yZ|#`FNq|7j7v!T11p)>CnVaEaxG*dF1P<{cCW}TNqlQVpsP5|5Otvn;AzDj<pxYNO*nygxbq)e|f>02$dAIym?#4SI7B9qnVVk_k8(GpcHi!;FG9id{K_UIpGjN~BlCwYoMiLAOX0QVVUOvA-V7tac;sAt?SK-7UpMJ{48iWHQ;^F}VYs9cpXVZQINZ5=eLv;XI%-vZ4$qvQKgI@7+u^4owJ;aeNN)M$ZICJB|@_f(OhEWv(Oiw*ODt$uv+dt6&Kso?UByY%rg)oe%{ixsGvbpx^QdU7_QC`DX%7rMxQcjI5<Fic;Ia2=`(%NtTB0MvIW$?QUHH<<N?(`B*Y@V@>l9J;*lmnlGJMd6ivwbvzV+A^hujQ>SE54QD^Re+F*$gBRt|JeFEF*H-z{w1H_MG<7_wWd*j`h7J;rpjp#@DXBm?j56gyVeklwpTiK>^xrft9OjXrv5t%mYhY1H+ZPPp_$0VF2UA0+fRje~4XdI$i8x-^!3~hR8XND?QxNpUFat@Q^f`G>F0HiPf;N;kQ5h4|o+4;jvJ3MUgz{BM%hl<7ZDsnHXP1KDYVB7NyT9%5F2HVka@m2rXB;1o*pz`h;)6ji%XNiwR91YN7i>%igZiQFP4t<U6CK6T}t!0ZPutP~tqM`zlr}$N7u47CuYBk<#T;lHMgj`~Vdv4=&Nd*~Ep=o=)?G7zCfw;ndIaySaIw+K7mZe-<D<U#;*|)KCl{Mh>(<mv<Iet9(1gq$z9n%myWjG2fdqsZ>L6(<E5+tfDhL5ef(=mwP>0JTmQuMz__iDl0On0@0U#6-JAiSmoDRLU-Hi4Z+jBFC+s5_DGN(g!3^ZNCYC+^h8I?N;EAMY6A-$j37}-jme%2N;T5y;M;n3gDBW=`AqqZWG*%%7veJ+kuPQ4$bGp+niP(4$duZG5oYx@8XcIvRcjOyHGKKD7cu|^R4wexvWileTnaH;0Pv4re^`eLXDT#Yt`Vv8+rW{iH~%VH^wPqIm-#DMrDO+vHyfSXPS#(^+FY;Eo9uL%gDX!9g1{4?%2TzsmcEfTgNMx?@I`mR>yGvx+?(T-bxkb}5_1uZ2ox4Li`MlV0iXt<`7(}ylkc<JT<i=GR;9d4Iy%un?NrjWbxbV088qwwD8?kvfuw6(`N<4Q6(S8g+8i+kdTo2J2NgllZG7+rv2+7mXIU+CpSWsoDv<MO?rfF=ZQO{`zsst!daDa12hK-%hd5<N>JRF9kL!A~rIGU=n2elZxAFe6Y*cB@*5+IR^|b>rpfDgugm^peK4xJYi~Z){Bu~)i8uW0Lbhuk&Y@S?g_s|0=;AD;~%@b1%8pRy^#5b&p1Nv|HN8Zo|Z~a~IS$`6HEvDO4PmNm*fyYJzu#~aQZZ^}%gb!KKG!Y(YZIRUBFZ2=t`rYf5%i2HZDoyuuX;5-a3IN0MCq94beKLc{#lbEW@X>OvtF`O6s2%c^%;L%aQ=>Jz@md1j09V(s_Z#YbVetgLdyE!$Dkunz?;;(1{`#W%@Vm9haz@<~V28S4j{(@*Pq3^qD<i_hb_BJ~^xzD^>&5A5I7Dv6V03}z<XY`h3>QxkzFh(&6}v?1h94lAra7>T=v!Vu?g;hr_K%rC@NW!I{9czC*4_5IIHz0n$cec#vqnFiYf^R3$L27L=5rtyjn)?C`b~Z!&%n!5kxO>XE<vn%-0+M{tXA%e9`{*0;Z=C<pR~yF6(sQ!6adcs1ChggQxVE;x+Vn{pcmbwRS74P>_hRDW)ab~$HDCtL+?t*76(u~ew5*}(#dgqLH=1buc$xx5npT6PA0wgL{V#ZZGM1hgAfF}I_*pQ*CWfeMpVme!}arh41Qp(g)bbQ?Xygu3qLNY>^|&aKO$!WLK?|jwuW+|hc~ujG=djJp<<t<B0M+|`v_qaMn;w6&@mC3V1iSuc-K`rXE7pHD8n4KDS$J4NGB#Xn!bUkAJnYZLCr`^@LRU&!rVx!$j5BgE`E_(swQV*H>mrFdsFuv{a)7!6!>(Tj+c;78n>6ed#R4~N7)z@Z!QqqO|d-q3TeD4J=8$Fc%6zXE;}cu{|}I9vl!wy3;_6BoIYdp`0sA6vP!gu)t?Pb2HMaT1^Ce@LIsMO-fm!b?(U+@GOaE}$$)H47E?%5>L<ThDLzm-RtPB(Yv$T*h<FVjT_(avGcNgNzACCi+CObg1Hp-AbEQT9x#w%~B<-%iEt;!i!tgv*&)Ja-C_Mx^-+{w;=Y?5_U!rq}8WCo_B$-2oe7;j!V0dbww1St`$)4p%K6s=M-h!gCv~*#VPo{@!i9&C+P=|To3!NGPsThqn@gw*1cD3OkdP&c~GZw{zi9}0SO$^+NI)+M112D%A`~vDg6Mf~3WA;VI(3J+67hz-%5Qf93LZ|B&`u@;CBD9~yd<D4~>>qQQU{{J+N5m5<GRI5X+<M@zI;ai&ZxC#go7+8jTM59Z<I4GUh+(Z<g+6gR!z-?o12zEgb|2bp|M)OvZFo$L%0B9J`GR%0m0bj+wUgzBQMz~69&iV^>{j>@HmEIXJ~=>JlXxRC@z~)wf-QBFKUV>qQ0<I_vrEQ}Hdd=7uL6*ly_jzFR>*6~<3FA;jY`fTVy5^b2Z2bk1Tl-=mFBUX0ZM-=Ft`C}Rd6WY|0ij%dt3^d1-AzK(;t9Hpkc_mV|)_-pQE4&=NZ}lxj=jjK@kV3@uaWYpYh2Pa6W%QJ!!p~6;3(4itz$*e%AmOHBOk#H!hd_s}h@knEd^SOzM{VI$MhS@#FOW+C)HXWP$6`Ql03$YDx7h%24?FRxf$pqOomIjM@9;ayJjL9DJEYCGVv!GzQ@X-uJJ2aIq7?4>T*Tb_Yt(FuXZ5Zcq|jIy?7}pjp+DnRKGSv<j^h?tq*FF{N8nZ>@$$4jGzJ%C28F4UL3OFSq)mKaBYuE1=8-zVp@XmHXWD*wBGpuj%XLGYp{;6Ar@C7F!?K(nuG}s;kKCP7aMNu2*klPd!hT<ymp^*bY=|e3D0$1|)0$iAChtA4--lRiaNE$IA-gLBYs$&~xf<ot5hjRf!$JnPTeG!dfzxhc1fDQ>5`GppudarBJ8a*cWekG~y^0zn#W?R4C@>n`F4M)dGVE>10sxf%Q62+fFp##x;wheZWO{?#b%6$wgw-rOc;+_m^&1V)E6~4nWi+i#n8H*M-fPJQdrAxmd5n#;LgH1H1BbYnz<0rj{_9jJSN>$vb+#VCZ(eG|^bAup$bI5h#^$O+}G_auV2&rjw6pqln#Twc21N=fYRP-Ydyt{<cUe4u*4`^}1rAd}+1KV)A0>LF#x<ev@?NKTsD(<oNmhJN+B&T|n+jdRZRNvP!u(>JR%_z+dkIhQDT>c1-*;*z@Myer?fAA#`s^=y3M~AY={M3m2fj;wNlEva0_NSeGW~oj)D<c2@B~-cqKPW=Dj5C8obsV{k86stRl&bIUwpmf`$q-ghbwvCwDK5k0SN`=2ZYG+YD9_JAuw@JxoN4J?vH14)k8M~TL|;9eG)nfgUt?SWU|g*Kf=+*o6s5ty5)V@+pY`-u|5?oFF^N~-KlNKV}khQ;B*qC%tsrvkzP?NO>@o78HM_o-{ml6sJ}vKTcY_@Y-;&naf3>L#@yY8G8ONo%pCG9~W_=0p*hEc+Vou0Pi_cC&PAX&uzJAOO-v%a#_s!)z=ZSpv6kdNvfKNh5(qGtFrKrA8s5fHtC8b^~|UoO6Q41!X~Vn@xiY2aEzV2N(t#Nu@F?nil}{r9c4bd3!1?iZBv5xUgW6P$o+^7L!v!D{V^Bulm+3%%U)us9kh%m4Rd!Oa>9R$B@hvv8v03*^I4nvSN4LQ2OMIhWhA7!a@bb3_0m<fBV-#cP>T@3#-?yl<wWX$IKP)-;OfIN_1a#k*7o=J9*d+9v>w-*G*2O%cVr$=6$^{D=$7Mab8)U^rJ{zN+>Y$9VJEb-ZAdSpUCwJr9ILxzQ}71HYl06-hOt;N;qk_4&47AU%!VP+b_kv=8ckwtVAXc`#(aF%fIct%EaA28T*&vJ0-rWNZuzNk?b#Qe&6?EJMV5uN1~)mA`VUQ-%8|pJD0r3L{^@|qe$1{yJueaeEq$Sk;zBmWGnBzr@R<tbTP6rzJC1Oo)U?X=&-$Qy%(-?@_+Iq6Y2jei9||#&n1=kVg$<fUb~C#%~vQgHDb*4y2+cYh-+<4BK>w|E<_>|#_ECjfEAMFL$x2vSn3FtzO`1Q4;X2sHKh)XZ=tlRI?aoz?&3xp*Ge{3%HT9TFQwD2&sd>|ZO?dGuNyYUyuoQraxsAPb!M)Kv0y+*4YFX6&nz0mVmd7L{fT%D;)0^V1Zk$!In9dM#3lvP2n@>G#6-m>K}efuwVD_hYfKX~W+Q+AB3<ho4pnLMoFI!f#gOKu>k}%li_Zxa^eao$49j<FEGpvEyp8;LSQchlt72)z<?+zz(Ify-y?Cq@)kde;$9EFGmr?t_W6^u_LRZX#k9}iirSlC;!^X_ChZRL|)7*~*Fpm|2PmDlDdr%<Z!u0c*J{e2<qOMQ6=1Y^%iGgHUku@`=0K&ee>+G6(T-$u{ee2yy-~IkvKaY-e`!SzE7^>G<#-n<MLN!6LHB1cMR;~%0Y3itNd)R<pV5H4vqtR5jY&Pz3$zSnth25^e-uxH?EK)pg+^~Hw<dC+TzzR`de?2zlgK_8lv000Ox`~oafrRBK@QWUn2h;^4MuOXH)im9^r_>b77e)1vii!$~x%NV<s$el|m=LB|5fq%GIjRPTBx(0C5?%9nngR*zi5}HRFRx^2w{sqkN4iWh)KRlTsn4QX_in40my$e-vsDG7WNQ@|E%aJvEuJbO=OVMhy;uB;Ma2i(#J*d<3KSb!rlS1D(3nZAize~B<3sOB*Bdg`k}SDHDWgFBM5#`1Z9I`Kts;t3>9oNpWfkZ*AU#oxsZTerR8v*zvAxy|z3DW;ipq2%rKo1zoO_nC+XYHfA%L2y=rQNUm3z;ya8Vjm(<swfF^(2&nrpuPdnPqd7|FDuRvH=$S1r&}>Yp83W~{0rg!xo;Y@f1_AWWU<yM+Zrm7`K^78CnSjc4;fL!+fjH74L_Qu^E=oEa%-TAw9pcVJZ21lnv`gNKL+6c!vPEI730=I5=yE#QNV`5Uu@Zf*=H2H5C6#Sv(y1KqaUo0)}xcnD43AGeMz#rUGA)!8R%HM;iJna<M)*T4UFgv8Vwn~WiL?9D4m=+r`eE0aDl%f~_{N+(Q6kCt%bbFbIEjSC+A-`$h}bUF*>&W?U|`qO*dAQ?$rvcOkQNs^vd7fTvRktBIMQKn;dOdz2%O=(INtV*R4Uq=B8+QWkj8^u^elQ1-nk=F8hr@PbXa3~H((xw^HhHPIs<fT9(A)3?dQ1{Sq3C)?orU%Z#zz97w;DGh$zyj8T0S$2A00_(_i9BW`!ed5Q51gt202vd`%m^`mKfZKcC&u_uHD1)8H@}M?4`7@U+;>=TvYaneAOpJY4+0S{QFIIvy0CgRi;VyVWnC?;U=`f3*97ht`R&jtRPQI9al{J3gX+T%#(j<MtD~`6FCp<2k_ks`7`!HBck|bfi;<#`lsQ;0*b8!JG9KSHAJGI`6`G2zrYbfznv@Y&#U0Mz&#ELq5^O?ZftD}Ts$#a>O&bG9a4e@Hs%IMrh(jVm0wjT}2nmVR&Y;dZoh7|ul`~AIlsSWjAE1F!?ls6RC5K36%~`f%5|8y|V8}omX`cp1gY!)8_CsQ;TIP-4Tmcu@=a-E&zy`l{G;(BbPHF>v>*7-dd0p@1M6F%Z&aS#8$qf(rEL_j53k9v^QQ(au>JmlgoHauspO?74)9HM3>mZ%)pBmXWHm3F{k@rP;5RqWcD5@Hin*>WKmd5vx+)0f_<I!~q(qGFEc0>1$uOBnN_2%j;%KpbJ<9iOe=N^1_&b<ixb!3*jQ7O*EAThy+*;ltJ!({7Bh}6ccKHAIIV;?`CsByJRju62)-o?xjQf=p7e(3Km>SG^1Ab}tR4^W?oB28KnOVUUeY#wwXjmVcq00NH(047)_JRVa7qz|=_vCNLndM+iZBTB0d3k7OoCZ();tcSXgrJ4<%2(PgQX?9q2nn*tZX>kApYdt(jIFP1?%Hn;>mPLXNZj`bZMa?pKHXEMJj4W-jFpIhat!?%m#+n$cnyu3wU=<NDFPDyqD_~eW9m?`(g^9_TEp%bd3zlgH=Bt~^tfrW*-il><^<tH-%?Tt_`#m*B4$JnrW|z#r&N*b~?w21sh9BK?@5P02H7s=4pTB-@{ntI@$NkLz<U4-tvY(UB|NQc!dvp)_d%xc=UGnl<{czZ>H7G=W(ZLu$zGlb$?u%dSk8u0t^R|2EcaQyCw%m`=J30ve!6&&NuVdNmq~zYm>mCp2-`qpG$j-fP@Aoac-#hpugzp?mxX&B=!6?_^i;|z?$m|?9<i_y1lkPbv<L^GXExjQ}DI@#x$Ap#+K73w}3I8bly^P(w6Y}UjE(o3Eeg7z>!{@+3`R@|$@5=|7x!eaGgLRLigC65z*v!mJzBBu7+nL#j5BkV|_x$xn2acb-Sa9#QPHCvelSBfEFkufKG;kbn96%Tp!h|uH*3^r(fk@{D5QKavBH!3p86gf%14bjD;rb4^AUp~rG!JHKpaA0*4JO<pt{0U~CrwPKiz~+W5h5{B`eE~7a{((3hPT{2s?m(tM=y+uV9K^d(rcy>T^nnox=a@~p&61+5E=x82FqPP*5w*b-h&r(&#?8a_hpX%wnNU_^9zx#DCQfxC)!?=g^^tIl&lAf;~>W6<cu&`5GHY{Lu6&78i4lf41j8N@BRC^JFfgr@YV8f$i%oxlK_axu{Hq}1jA>N<m1Qjy<U;XaiNRxf89YkpTL&LiN}h&OIH<!y8p<VxOMM3Bz3Q<v?&g*U38Bg%FCe(!5D%ugy|#0(8lT5WX?-^x_GOpUQ2gj7~|%)soK};>Rly4ZJ0mm^`WzI$W~48VVw^HW1o!4Q-Rn7NgS&Hs~;le{J)z`cxH!pS})ot+H96(v)L>J<{4N8cTxq74FVx$gbSUAZ;U;RAs5kwrsCmw<HrG|l&lmuX||F8f}jB7Pyietk_n{oXfP7VvNR9GJ?XUn0xTSM6a_YAee-0&LD^+XuB^VeBz!z(P2>8hE^Q<=!Mp)x#Y)XlT(B`|UK6|MBgye>1D@Q}SuHGRa4idvb}1-@*@kLBRizCK4s2)SRR*z;l8XViE~!vzwhr^RVGxx+2yIqW9oso7V!R-ET?L1shZaHgro9s&T<pFA!g_Hqz1&)42iW_c=n{9@QdN)LNu~(1Yu3uE!1l6vZPvO>5bfbA?~KKWx=lNGA-3kD>3dUkl0XF*5NM})L934hYsx5TozUdk9&%ZeXwH{v+D4gmot9aWgH>zme?5t4YgJ}F2`ApxN*W8{j?<P?kW#{i_FY{MGbZ~>lm<c1<AvJ?hKnU-gYPvcg&FEGOov*Xm(Odr-n>^vPVNyeegyyLD3VYIJYcVK)vw?SX3zVX1c#0nj`tV??G`^Rn78^XBV2${7M$$3ZXYcB8;F>eOU9U!^LOXbSEd-9t#^8jDk43ty^au`@}YI-GK;~li=*JLw;f)I+aa^(v=rvY=O_D<Z1Sj`9c}MK3=`-m>|y$=83uHl2l9xx&ehu*KODa;Ot(xG^l7H2vOnSu_McjBD!f6f@7h9`{AS+sVs?wkczPrit318CK6v<~6b1Rh`QA>$xu@_l-gU_BW7sxTqN1wk?lO4miIrNUXSBct8r6sX+xi`~=T5>&4G8~KDiF`xoqB3*uT|<7<te6aJL#Z905${y$l#x537bTHh@aeRf|pPPbtP!@EEBCSB}+kYpk0pB8KpvELfE6|Tf!of*AkIYKDoS~IM&O5e?Lo1FfWaYzdZhTTzx|LZ&h2Hs)s4@iIy{z4MA>+d!tlUze4j9v9@`HL1MLNc!u@Yj__=Dz7|f8fe_7T17)R=R<-+7*rl%25IIzC6~SwpfLlUoCa>02>vuYw16;-c_EHtR`ruEFb!1aDsY<4g9=B^toNJDoUJv3kRGnEG(o%BY^`{E9X)AKNXt6|1v@!(}AR|kBvz2Q^qZyZ3l3pq3m0MZ@lelH_{1SmIFHQLQMw<K9nFI$3Fj%RmEY!yC4W+<glx6r6Xf9weSH;Yq{Ej!{f<0Ls4+dwf`l&>i!i(am6LtNtiEpK6=ff<rpH+Cue1qxQ&8)x(Sa4|vA+{}VrQlj#@J5Ijm;%-YL{RDDkI)}utx!^tQ^O4wm<I8>g+sBFC105;Vf;W65*!dG1Q0J3GNQzIk2GpP6oC<z(Jex|e(gU;U%Lal6cw5~7%;&Uhl?1SdJ`Pfr;syqyiw?gem@PJWo1|93N@7ynq?)Bx$-@T&Mov!OxtFhRUKn8M7Q{OE(2?H#lKg1_Z90J!{3*!B6@oaS+zZ?v#x^(u2?Mu%x1c@!VsA+V7Zwocj#r~xT6bbWB{SZTpPCJ8qHdprs;MsK45alJL#jO5Q6mlOr=EeRoq1FlVpRO(dFS;yWpn>VBy#Lv;Y<zDiW?@uKO!xIRx4Vc;rRN*lFh1D;U)LPRM8Jd{mz93O-mwZXh|QrbuH??`Oc!#=%872tUv?k>*4=^R8NftWQQ?AnE=|D(;2Ep~Q^k!=bYVRdyi(S~t~Zx$S|PF8YzKF_vGYiHIbl=@=K{RVzQ(rd--Dem_Hm8chYPt~2#x%Pkamd&gt~dwKK>mX|*6aoSX~W*`SA-B#d-#*=Dy#A1Z!h^R0z2^0b}IQ_v6qhVNK9*Z|@bzSq(Kc9bX?c70ZiMSi%-fN69n>L#jnWl=Yfv#Ord>9910EAAJhgd>J9(}v-W??=`R{1GNXA34LXv+Sy`|g*LFOvf#ajk^s(=MTp?boot|4|`}fhMpABt%;RXHYC^lUB$^9t8M#C(3|)TcpuW^g`5!8C(uM?x8bCsTXjv>>O9y4=Et%m*P{A$D<c}3(gnEH~kM$-dMtY|BkXhbe%%pfJfj82UormomARnvMgVxH{6Sjj0fi0a{4RS;2o_Te{lg7i2}<ntR<cttO6m_K@J&FiX*S+Y7-wbs;8CbL&Fi1BLdF5nF&qZpCe3VIC9i@a*S}Wlr#G~{T(GXvOlV0l312l4m3Awg|}>J5@M4?3?q+D(I7H>Wp`Rx?Q2&OE#vV|;FT(;Jry--$&M2c)Spq^&XC?QuEpEW6a+bd3FzVE=^HC!P<Ne;wqK9g_2~H*ofueF`*-txC3_q8{b}uq{)zi`M9hxXTfr1|S7;3g8atB%d|v)K@#fAw4b*r5j^IkKOB?L?C=<V>7>QI<MIT*K5T3L*yVDHL#fI-a&~j-5-_r3}jY_EPy9her;GLnsy?UsfM%~`OgXSALJGKf_bB|J1M{mjfhgVx3b??Q0#fK$^U1Q3sTNHs#bkGg}9>R2le?{+wsue%pvr<REeuT_OcR@r~T_-uJK-%fb(LD@UK7$rYKv4gCpr)M~h6N&ke^RinTD_wVNndTb2csr0JEh5B$5HqDx6_(lVh92*N#`h<>8wyZ#kJNG+zTm5B^d&5>1n-_XH}=jLWVi_(YVV3CR1lA|Evod;@)?=%-`@=xlA{hLQVg>x;ecxXVY-1#7z}zT{$82LIaF8{W!k>I4551j^?t?hbD=Q>DJmX&~1efGTDr4{IGwup`XBX6KSXDn>b;pdU5Q*a4~A?8WWe#=C-sjS|-{Ez45QW=YBNV$LXGcf<ne}QX1J)wup<R^_6xh@++>({-G4(3Z+tX?Zyn<Wp3uf(-J*{LE`-JJs531Gsh~T=@>I2LPwO^=;Hv=zQmG6F0n}{Ll5-t{5BGAi%3>ROJ@9B4Uh&<`GwzEe^D98TNZB8N^K(t;Xb@2ElfafI!yKgVZ>(W17}hb23{1%3c+!>+e-|-1DD+Ni;|TnQ-uik?3R;;oJ_sRtynziP?X;YwFx?1u=?P=m<Ya%Nw9%k?fsCHnsX{OprbQm!usii^J0NE1d3I=gr|oNDIu{GZ^4l>hx`tyX`9LrqtmeiO|X_hNuKiWQwj?>Pt|Blf2B%Cb4$UZ=A?|V_J32EeIw4(x?Q^22o5X%9wXqkc=a<5st<})wtY*L8yW}D39WJF47WyD0uaj*EJ<g7^a!HNV$EDpAb~)h5g^fC6{DXp7lA_ktgs6cEy!#1agF3x1gBTYuy@XI;hbG%To!20$Ia5Zo2F!CtZ()b`^C!3=u&p9d_c>2_sBrXH+I5kRO$pUB3%S4g2g3uCwiGjVKD1<r?B95n()-<Q4k6mQw70!{_Y%ZCKQ+J!%|RYyurb~S)GA-e!A}BVvrLDj*vQ#9GDhk^zu>}O*veWQI~hC><dX!6<)TJLg@tdUJdL(hS1=2G^>qajo;vnd$bNqb&d<{+P%Pz+`q^qCK*uSM1s*_;i&!*CM`wOk~KML6~0zhf`g{wHhE%*k|N0WMX)$6ny4@v>B|cVzoHirp(Lje0CLT{^Q?2fi%W~CZTRaoW$lnI*+}|)YfwiqT_(*T_h#f4%x;aU=bA!S-cW+!Qt7cW@tP`59{Sp5{L)@+@#rYis)EW&Upw$bN)Jy~`NJ0pX28k0S*$i1`h-ud)K#(`Dk*){AeCKQ%d8y>Mn=gX2r{J=$wPS}ghL+N!tqpw`i9ZhfIv)^_oMalmnjI&gqOTFc|K?RAXkl<CGN-u`#ZNs5n$tJww<~Tz@4uD6lybB+UsU;6#D;!1v)M2bJsrHZ4dEhG}oOWFKDnHLKEn71SN^few{+_y&;R2b$MPmqc)iEL%WofEf8z+=JM@}#&oVaJ0_3GLVE+D{rZ}REY01Za-(tMU?r|QW%K!Dvb;Gw+NXuXl;iwg7$c|IT;s|`e&6at-99@a;F^L&;v^8<;VIMKzBF}ZWe|nkao-iT_6w{GnDUbzRE%_}iSUclpMTQluUnG6&&t0F-mB)m7H01w^L8kE-%Q)yCp&NNi$3{3)GO6;puCw@`?WWRW}#@5s;|e%{EU(c{0fw54~rh<wK``KoV)oDh1WPWn4~J$Cuhp|LRUv<11E+254r3r_{PQ*qMN6Y8TKP!3eK<3v2)_q91rZOd<knqH~Sd^pR2)@Uzj#`s>{|%GWtHa<LzZ|0qQn?QSOF0f=cApXrV?^j6?GurS}$0H8kiJ6>FqbxKZ0B`tr@D0D=iM%cJa>pP(aKaI3LHrrkWUVq|n>=>PJiimq~H{ai>2rHiDL%c5o{2l9SKi)?Zq$D(THGQfd}p!eg@6A2(;2QqE0A>%~xfN!@x67+oB9jJ;!W*RrFSN1_l!xW3=M-#SCPCpt+hg($w__d&^<QGuE($LAL&7%bX>+`Vyhc*%@m=-9<*`qvk;L%1Vg~+~-{$hk5XYUK0#FWiRma>aXI7=W#I~j7`cAIJp$JM0^iJ=7-a8_>82f{-WK|s1>%Luem?eQRoH!oM;ke#6l!CEv1!?}9YN~Z?t@_G)ibL0C-ZPFASddTcUp3v7l4_0gfTyJhmS~4Gz#7gH5v%b|Tt@lN}R5>4G<FX#uux7>wj)4e1i4b!8YdG07`6@EeN!U(F0I8gB2wg(l2(|ZUi`b1%X&Q0rSR)X4bkqT=7XSgr+3*KZ8Y!-PyedJVpQw*Vk$7{a4gn%1e!3yMCF%{8@1B7>tQCqLyrXsvDdHq8RjgoI$TU=;vt=E4nU9He*D*(YJPaIffaU4U1zF$$`5^^5-t1_jBQrwiNMkk801p^2^Q4l9k(^98l0r8E?Zvb*hgyKJLLenFHkjy)?qxsd(lk<DfrG#qNm+D|9vGaNYz`C?bijl)U$jbjJ7&fHm&<5TbC6lfjs7}D6C9s%o&%8BNXx-h>hGUmMOfGc0U9)6YguQIP#L6P7h6IG?_AREWJ_O6W$ll|tgn!^Ok1vnhHp7@j*DCMfNU@LBB-VV01qs#*ozMnfpEf55SeeS67DZ#9t@51qcOXmTB6?RGK`svcA0quHIa#o;kTs;5v0g5aT*I0Q5sbUbI04^70o+x;Jpxz*hXN3FdU{-nI*vEo&qzos~PwKZYw=bU_UBpzyCrn)!9*M1!TYg@7|ub69Z}|GD(oYY|uT{15Uv$nIb^|%j8JSF2>^l12L3@{{YdOGcQ2~FKbq#FvX7ZcEQcT{_@6<VkxM)`G@r~@nlZx8QQ;Q^E%g2Mr>wY_n99vrvMpwcnM+@5<-#LF({RWn<+!y+~gq^`;9fp4_xp9X3)~opoG)9C0PTx<Xy*HRC$+PWmi^O|LZ~vwc0h%glA}759X`12D*V+cV!2a#!4I>Ha#}Q(BZ{P1I_zzHW$E6fqw`IcAgn~$O2v10A35;hXnVtnuY|1coOUnY|fDfH$zc7T^jcLNDA=4`D)3(S*)8BXt8Gr-90<~o|VRTqzx9DgSDGx^PYB1Jzy<cXJ%IxQC7qt6ao7voW%z$VCr1$iq*g)k)C&kwS$&R%%BzRT-?|<XvGj#G)7=J!9j+iTHmOd1iHIcvVS1WE{0*gK1Hc~Qhf;0X7-4BQ{Gi~I*^Z&+nBXPGhI~#Q22SqW=w3;O-Hq2V}lp7d?)M@SJew$l-*Zt%cMI5fIyAi7SOTVBwBY&Q9m{+yP1wW`tjQ+5^F7Roz5=dFeKmAuiq03@~YzDd3$TS+m{<`U%1_i4<Zta1_(V4k_~KEX44tC@=r&eo3C|oG47__-;|kfefTndSuT_lJ&_0SUv9%S)UX$c$3%}mmh5&ZY>s#;--;^ke)jE=fr@q}TuBIKR5jX`I(`dqAD6a8(5S0Kq5DF}^C+m`2pHv&VeARrIW?i@xUb(~4H`k?1v>QnDH5_9x`(xrKaqe$`Y(2m)Oc3XJte?im8w@*npwP2Tw?rcOL$Lx6=8?aiKWs5<``HtGvC<;fCz<VTt~LLffO|8=+St}iE<c1eM9fqVnDZ4-@nfY)G+>@Vn~@rc<vbu^KEa7z1I`?@U2G_Mgc$NKbedU+x2^nq4feGih|DuQ+V4;7$Dix;A1h6ye)nCO@l0>Fp+yyYN2SE9<7*1%D$N^qsw?Ppz_8O`ad{d1(LMymfHi8daEe-pbWS?tIZ|EmJ}YYmH`{d_ZPZ5@#Nj=F(;OL>ittY<N+rGp!99tuBkQ;d|r@lsjiX##kl|$(!lild(Gb9yaui1GmLQta9Gm(^5uZ@sj;2fu&fb=czO{qq$bYJ1&U~*;6p3*l^V(R@2>W(jO{X>c2n@lgl;1phXWT-5=lvLIHusGU@)t-e+{ic8Z(hYx3D3ehre%nwN#72qAF$upU=i7OSE+23QU&Guh!va5};C>FyRAHeLNu5&Z_OBD|BUsT+IwhUI3Re(iAa*)|A~g(9x`9Y?W2(fF-uh$F&bX-L3upPtxZU!OvE&HHlVk8p6-cs6B_zU>~4*5fn3OY72IS^`S-TRA+JQc|Y7budOSg0j_`*cx^0op#KR8JQs&?s1YVMFsd>)bZC%Y2H*dw>!m94HA?6;lJx|3WY8qw#dfU~wwW|?!Z<_#i7OH4Q9|H+qk`+P)i+ag@IbeRucJoM5@<T0)~hr`SHM~eaLf)$R8fs-#aub7(9C`4qc9@g2WUd)gj)Th@O8O?h{FBzPpa-*x8}pm>_Q`+m_Bv7(=C$t?-xjxONdTdI5A-LRZD^zy!<aL%sHoJ1q`tA&wNG-0cyVht|AbM>8c!M@0FC8(Ew_S!Jsq^21vz6T^^P0uVAeL60j2rSu~<w7*j(xCcpSG!W1uL;i^z9TMb&cw=QpNW<CI=08CEHC;+ZEuMuteu`6yry#J02?kF)q07^%W8vo_5KnIQ$p&c9GDOtQL9_3IoK^{dxnh77N&iFC8H)u-xy|R%>zy*c(ST>n8On`a}XDAG{RNTx_J>ts30E1TBQipkBOiBuz>taBP>VoPzI{JCU7CdLBanGa|uB#w@q9c%|^8ZM^uc}cnzlN)x3GzSISG5Z*cHufcz(h`n`y;^)3*e8}1S;<)M1wi%m9XcY*eY^hu0TCHc3s<w3*(0i;geU#_XR;(sG}PsJ?<DsyJ%#?s)vK5@8Gm!hV^AlOKU}wvdMrcUvLd`NAA-D+zZ-XYQUn@X=_X{*)<Ka>svXP?fQZMKyE&lzi`6}f|Fv!qwYOb^eIyJq3$5+#4|q0%%P5}o0}mrx`o=-ug%>V_RBnP0W3ZBNekeR3o$sVF41gvJRIxi^#ibbuU;PUWeSqC2BhWi{ZF`^bnHygX#%qS3*5L`_wN=Y&}bY4M{;QY#C`3)*s~BfC5ADp**5|>2`!h>_fQIhDfM?_wg&i`@6%#R_$<sS6tN!-iw9kfD*{HXs6Y*bxd|8G9CfXL(nBHqoD7-6V2CtZi_pqj_&&BqdelOZE>H+i!|eeC&ZH<HR|R#1q21Efs2GS=eU%VP=fl{8U}VC5CyVfJOKwi6fP%3yAee*U?q&ELP9P2d;&~?+s#uAs4TZ0YJ-HmkH}ue_3SAW|mkAG77W*PzoD{-nR#wz5i_;1YOVC?RHkUGC;rMebUcEo;Xlivx*7r#WIbFKd4g`@qH}O2S)>8ZChD<U@-6MVQG>Bz1Z$V5~ZY=NM9T&iuw9@`(+$*)3gN5w;<BYcm9%c4>fy~oaRUFTJUlo?AmX|UaYuaq4$6M~<)>y=XK6GV|#Mq!dA{)R)yD5i}FZG^&FL>pv67)T&m!230PQX=ET{s3moT9GDAu{c4SlUr4w&<7t<(_#HyzX|Lnhtmeh-sl(S<C?^03qTMDrVXKO17G6mGi!Oc(0mi+9XAM#IfK<=TwqHMXLy3hn;wMbWAY8lfEX6AoQw!JZS{<*Q5~kiVdcb)icruf4;F0y(B_df7qnhSC2p(v$OaXU1Xw?%4>0-2om|xuo1wMRmEZPoVrn(?;Dm1T66Jkxt#$zWiugdu19wd?4zS?1u0bDq%PZxK`qd60Ht+og9CeJ3{Z|1DapebzT$ACk;Imyy;|Y7TK1`FqP5Snc}r6SkpkByT}pvyvG2(eii7oE*sIaR5P2^gr)v3G9WU3gR22#i=DxV}P(@<i#84buo3ZJ7K5jZGy@pQ%ZIL}hsWmCVLQ|C57I4?(%AUfIl5!<$n*Ra?tVrC4+pQUfY$;~abKi9oIF+!e7@3k+Ks)4*fLn#e1E$+(sjERRtEEcY*htubbhi-~eaG%$y;m-``8z5+Ui2;RBQ)<Qu|-qXIl4=>V~U}%sQ6J{EyX6BV88b7GvBb+aI&#2)9OAjRwE8U>q{-xu71WL5F&ScUq4f93&3e+ylT#v9Y;Lj4>!vl883^T+hF2$BVa!hJTgURAN4L)E#k`UfVN!@8f&%yt|6e<DvS$fQa~C@2c*BHN&%wK@)j&wURWarxCQ1(JIFz1j9w*C-3Yfvc?2e<A2vF+)api&DKO)PI)n$(N(q2_@)*vsh8lEFJqA&389-_8)PfT4{vKp)5#$v;EgOj^|INRc%5fLL7deBQ{q24hd_aQ6IZJRg%Batc(cVI-C3dcCexwbcUqk4Te7U6Va(f18N0Y!a5{F-_iO|Czu@F{U&=?e;s8pa=%;tdwEU!2AYJyW>rdD4PtfEq@mVYcD@DnWKL)foJiFbZHQAS8@;c@B8n5<T~cVU_i1a^?22U_A|*_IIdW(Nn1jid8C*b+QxV_PK5@6<k}C?NrPOV$|{Wgao+G<)VTG^vV?k)+@2M`<tWLxwkev*M-nXE~Ekk*9}Kkn=*|o2cI)?}K6H-V6V*=1Q7X?ehPQs~B2EF@uZzeZrVR<q7Lsw1Pd92*Dk;tecD;N=2yFV|XRlzwd-7A5Wis*jYf7A%14%$Bhk$FqmFP8JjOH=t=jxuJeAhn()aGW#y}#RDe%rPd6w3jhA+)yAjPq)uFa)Jut;c>!U(Z4Qkh+Xy}nuW7a~*xQiFpkSuHV4^grbt`Q~J^rq@JQ-Znq<Q3sp^@T$hq0b$_vNku`_{ZoS4(^|LKSfGE=o_9w!!4;_2UI~Q9y|k#H8%A=;ph<BpV798x0Vj9G=&|*gEYuNbzppOHy7bV(H)P1IE&?CG%hP}IMz}kAJ3iy?rrcSl#^UU%+v(*a!yJ0=+kM@O#^>3m)HFj?f{6&^&sKK`m1oH#1iB(wn>zXbF;!YJp}+Qp7#{vJ*|DOPr<!^F>xnz5y2<L9FJ&dQ{~yshjDC#=Tnjw-w@ti)oGl`Q8~3!9>>@T5?;=RvNx2Z0;`1U62V>Ys-uCf9bqKeR6~0k+~(+F@>T@}nd)_MiY~YyflIo|ZzVC5gg^o0zH~O`EaNdfKOzf83PiwOwJg6y+X9VS6gD{LJ6DyNv6Q?j!I8-qKJ^pheoLLd4^);fk(zLkkF;S&>YimqoliBfIBiw{%?yoHb_B3KCzIxnhJ4|rq<b;u)+i-QA)+v$zO~^Uny@>sK-QHE0&|AmL^@`OV2gv&a&?SAAWMJb_ix;Hu$0#`RJ1p`I+#De0tBh2WVlsYQ%Ed*jVcO$J}|{G?wk18&#XjNBH!&eg=SSHYR6|$=u>6ceCFm>mi^U>d$j286*)jofoz@4hVaMes2c%)8<v}(T5Tc&B}1^2&$j$Nbc=xE)sMTeN!8F@AF=RQNR?|tRkT1wXOm(18T*B~&_MxV@u}KNlS#A=H#+wSO;P3%5q$H_B~&dWiCeijas6dQRuo>}1Ye*LT7nQ`nE$9DAWZP66QuVw3g!?9T*K1g1GhYneP@L`V(yBOtQ;6orXx8lpobUcFereIH-e<w!{<wqFQ*u04O02Kt15FNXvhBD#qTnc;*T*k*bK|X24I1NYL0YgMHhgl1Em3;=vRQHC`8|9tRrAHO9+VZ;S8w|pBVXj#GHs;$lHt5V)wcmBfa|t8&0k<vDc<2r}ttgD+)eR(qMZJOo-gfnxmHsy}BKw<{!D6xCnw{=DqLD=DHi}$$Me_w2DxAw1N``F_!kD3A;J!jeAeTX^7}K?#@JTi^TR{^Z!wm<3=HDioIjifemF<0#iLCo|}urZ{5|?SdoKTtw@*<3@-N~?fOtoN2({3ST_G3B0vb}StSXJj0j-h;rW1T7lr%d$Aiz$p9F@`VzS3aNG;*aOIttH9rz<wmlZ};AuF<Ko^JuQv@%*)cJi6P!XBwrOKHXqJ)I+gB#cw8peKXHfgJ5=LKt_^zhg_L{AN~s1s_DDuRzCNfqh<`xCx8dWQDuW6|89t@%q|u(ZX+mV$%?Avw#8t)+I9=y};zDf;bwHh9UCCn-T?NAA95Yhp@QlfmE7Iikk87wwFaP<5sS9FcKimSMOU2PAQf0aG1FMb8aK4_2OtG82D2$Oe56%DE3Nkxt#q&a(fW@i;3@TQ=EA*APDbC0Xz>Y0K(~KI?Kdc{|D><uxd)7lM9hGC12^S&_81XQKznn5FHE`<yj9LY4KG=ezOTep9Fy@gl5=-uimMxjPsD<O}iL?E{>o>LVgm>A`(?AP#?QTP6O%jO_Wp_REFIOZQeCUexc<bgH%8O2uB*<lZ^(4h+Qs3=e}>B`cyty*3=wY(eYnO51HiD?^Nz2az4FDOW{^}j85(>VjChyQrm1`^%Tjj?*elC%;X3y2RwL8LfGk_BdW!+l)4td7OvTPpt4j!g0TPb^f9buX>f4|{2W;<wN|olI@T#sBFj2~3yrGL{AL&tvHbN#Gksr@Sm6ze&yPa~EV@r&f<7lnNHGr|GHyMv)e98dH;!LwY#b2gGKP7^gBWgVstYKMqCw1+CfX*FENIRyAG*NQ&=s=k{^5)W{kQR778*oQAv0^giy+)++wbeI=|zWuyR%!+JjX#y?>I>5>+mcDniip{9mld-Y&c|#*P?0xydB@bJKhsJYULH>SJbmO(*iqPGF^(!Wp*nNj`&Xn5|j>YM4>iuh!?G_L^csEsh!zw^V}HB@dSyr8zsgORE@g*pli|?b#FVT$5jQi<NHbBvz!(`5YIPsl}!cu96}q05Lo=tzR5;0myr$y_z+=`KXi7=&onFq^$%~D^|#L+BJPfN_VTN=gGqXNus0dl<d&TdnfEsXNsIHx9-n}^@Q^aHPeoG;7tI$i8i9v!<*An@Z)EI+-f)oc_s{+FrjE{lL>;tZWG0ZuT5;-4Hr^2$?K{sF;DsGYTv^YLJ0FGV{7<k;4yM3*H~97t>XjH?DK&ee@D>aQ2zi3pFFDY-a|@0$obaVXL!ja)2j(}~V<$0!ARILNG#cb5o-IeGU`ZAHVIZq{%m`xbRE)Si!aGoj9$vY#Q{<O2G!6CW%S90f&3<N`l<}lq0)CP(YI%QJMZWhMJEC4kzR(j&CNpSu=&e|heGKPLqF^nqY42K;5mMCPkwEWgJRH=%5JkvU$;o?KX>vwQNMa!>57YIB{LUg);V&QU9`DWK11Tc42}o#H!2I?A)~InFk12!lmUK?bCNq`zbYj~v<neW|jy)`O9U1c2uEIZCGI%Os-@BOMh8s(c?_VP10^l3}I@lRHA`jhhuk#VzAF3?Z#WX;E&_)3D7F)nUw}1&*adIy3VMH({I<ZKNv-wUFJ@>@IFrGx7F%6`I^GsCmevv?n*<5!uG_hHQ6gobIpM&N}G3<8sS!$tDyVy`J6rJG22{rm&k~u6hZa#gbN=bQBkP0+|4X~}E(987v`g@@QHQidC#aC_JVF9Es642Dl>jegvV?g#f-2xkPcIc*Q1ZEjIWp$t!_`QAtG)dTqpwe|is02NVmH+l}Fbn5wScb2{4@c0x%9ic*6?9fy9g4CmsNpUsS{K1gfU~Xw+}6w{Jr_lc5(!jodk2<YNJN+iZK=qK)hlOi!+th~+a!h&<fauoGa-&7m8>1VytwD2vr}9E%$8%T4TyfN0iCQ~^Iy=EyGwV?tpJOQN`QI?&NXhFFX4b3l;BU=xB5YI^A%jKpp^$S7xmc=GlBe0SMB##OGcn%>}>s;2GsDOnwS*I@>~i9pYNA8_a@R@q$lO2%pJIwkMHP;>RjO7cNMJi3kL5QnB_fp^qN3Vi&%J*|Ak%PrgN1-Qlj~l@+vhJJ!MQUX{gM~X@kcky@jx*1MH~ikg-a!yTNZrEF+ESbwPPp{JbpOc*fBLG179XtW<7Rw=N4B&6aytpDY==8P5zVbE(GJuqV>g_!$V0YJ3-EPo##Hc77ybg|BWD=($n@gGKtr9OC~VD1itsJdIKE%PFwV(ZM(vPJ}sSBF~>dH$G-gbkg=#Q}Ocbn9sG@Ze-plNP%}<^x3H0FsZ1uC3bmG*Xe{=3HpxnOvK|O;a{s&P52a)+^n&yJOfG1%=vla2XQfX#VdIl3{lG`cAy=_w|*tPL-TBUYKH~C`vCpwK{AyzC<u%rrK}x}I)B&K2Ht<EEp!Fw^4&C-LJAh7h-_AvdzTU7B#yuc@0%k2*%`nD+t={5V5iEx2!$!Hq%6qj*x<s=ZG689?4=$F()08~*8)Fx?%X%Z{<viJ5EW}ek1ms}a##nwB|X!wuS6}mQc!-oJ&2cOmlXnw+R(TexaGbd%P=|bN<u;#-lZuYo&Lgyk%wUzVtN_7=;nI#NH;#k;Y7Jq$Tq<5Pyx>ZqpBLfaER(zQilKz=EwVF(FSI#s@q^dHW-E0NEk;+YPBdG0m+oYDR*uaP$FQs$KLbXFAgEecp_THS0UUT;r-6Wq_FeJ!&n_l2r1ZLE4?5veGjtOzPDHz(0el5;frtt5@X>BX&L{>Le9h5hZFKY3VTFZExeJ0pQ<iVc@Qq1SaK)M40lHCqWLgNOo0^pq(%lN7CCf=u*RV7Tr|D;@TLefy;Cd@g&zcTeAQiX_W<ia!#H;*>Rnms0@I@@XB#XbBoC2=a6`l4Aiqr@Z+Wh`3GKFSWAKB4Re?@s{9-{d!jVtliXS;zc_y<UhNLEuHxsK7pkk{M6p)oT88}4P0InUwUIW1)q2X`E2~@E96yteNCLrtU8lo7RTcS}9p>0_I{KlB|nJ(aUFcdt-D?oM2I0HChrTYe3NNB?9;uX*R6>?al;vf<e#P7)^Jr$&^XO=4;gop|_J0#?fO)gMnV_H}3qG+GHN)}l(PMGrFE@;-knvCJ7om7dZ)f6@aHz`lsbrPK^u7N{TZEbF~qNA{DQo4AmD682Bg#GxzCF9Mft#kS>no#&dVFF1K1j$6}M$C*IOQc?T3zwExC;t+s@#~baMf%*>w}PmJ;5jx%s<uk^B#nzs;Lr^{lL)f9GlI)Fa28w|b-XI0iui>3`)asB%a09kYjAv~qoMzD99A5*E3&XE#-V}8unu1pRt@JdLKQi6B9|DoXjP%t0L!~R98^XIX@u+l(2F_k+)Eib#FEp)4$l0vRWRBnw_!kzPypQw268zWbfHdnEOW>hK;{P`&KR|rC2Bw!W%)Q4gQzxTc`Vududo-5Y;G}pg?R*)wk_`IuOG3qkOpGyT9j=m+^Z(KJBYchC9!<MZK1ZiGmSdauMK!wjn$=znT<0Qq{Vorz%hqm=kB?lg45Rp^%e7C`MeM8Tl85;j@J5pWN^PnB4$jOpYj!Z1Pt`zkOZ<Du^<8yzc@{T9K%=!&3w;?RKfG?Bgsx~@saDg#45*Pj6k$B)1G#kN^v<`SV#@t-H%Dynxfa3!Nsa=i*q%dhDvtMh8nTHDWz+-{x;@v3IH^va$BK-0Mltb#Xbg!lS@%q9%M~$Jah=l&WZqZ#>WY`fTu+vYv?$O40Q^|&#na}SDRV@)=H4&oA0T8Ig3m6yGlJ9Iv_7r6J4yA7V$El07S1p>7QOc8}Q<~hOJUK7T1$KvA^Ow2VQo`i%t&8mH<Co$Y*QwibH3QT6zEGT;u;reDo+AScffG%i)|DYZ`IZsplFFN@!rCARE<YfcRnqD)QV>P@KfXp%PXPhqbpOz6zQJt7rXe_AlYyRbz0rK71aDg@+q^k{-@on|aS{!tc1%xk<93&d;}7=-hZBlzo6glu<j0(Ay?)jw%o)x5dnYM0a{*Ga_mP+4ed~h>3nenkj=%diYw)8Nn?bKqw)&S{y@C53Qz{F<ODQRRzk2;3Q-Em*7om3BV>W4!_$0xm~DnW8{w*(iuYRIk+f9V+)_~W+SP<(*Gw-po_H(U^PeZtwt2cdx)7$LCJt%MMZI8*jadZf1GqNC#nmBTF9tgUQSi6kHdUmEM{#6^oQ66neDto)3^+Zg{wwzfPu#bc4HejSpbLxD3B#u=PvB7j+t<P@jDsY?dz{Sd#f6JE&=AaoP-RwdEO=M1TN{nkYmFvQ^Ca4uV!0Wk)y<)Q#b4`)*}Q@zkKBq{E)_JkUWvH^Ocl&GA#5~`XF)C=ZO<!oK&kDL53hsdtRg@4@~2h_$pXr-J&AlDk?DKdZq=w7IDl0_HcnE08tn0SnO|vpXK^2v<RP<>FEXteinECB6t=f>@mVY8Pv%H1j)&!3`bw+hUS!bbD5W`{4fy{YMKoNJZ#o_WEcOpn>d<8{??TJC(1!KAaYk-n}~TsB(ppKSGQZ`*kbYUbeExiDOSGJ0&w2Vwc?~V2J?lDMRCNJGunM2zE!ggR24_E3#RRzyth;k%!BpKcN{vI0KQ{j|C0)IQPp2u{6gNn8A@9{hVG%SRoMsNh!z$QcCP{+5qs=kVI>0NO6>8~@l81qcv1Ih3a?CeyICZAjL8bC5STUMje9HhK&B_(!s;VJ{`Dc`EQ5@@a_Rt!0?{Nj`V}?6GRN;&b{>!LIe~Ge@)K^2yY*}}QpNcq%rmqW)Ez>vlBZE)b3DwRi3@Uc*+OCVas?_QoR;Svf^GWwYpeC1J+KgsUv79|dP=lMB%KNib8W^2G%%Z=4NrH0b%|g|74su;o~&F61Yi}flX<<NATx1EIk8gW*VV}!lY>kqZt5o6R13I{VzM@Fh(*D5^#LjPs(nmhN?Jb5O4)$ip0uM`yC17wJK@9&WS@iPrAz{%KJ;Kh(MRL^Gv$K?vjc<xRPf(a5f$#+n*Em^7rE2hK5PTK5IbwHWc6YuE?qP#mwp<?rK}~*_<b7>BmF5^Rq!|p7UH$v5I1KQ5h^V9l^zT9-b1Anmk|Ae@g=)M&O@b79jKM<N_ut%Kogh)>1%70q2Dn9NP0)gmtIlK@MX%9F=A=n859qnTS;SjrT^w69F*Qtaip^~)iBrnN)%Vlq!pC=g~S0jg&YmGXE0CkJj4=Ak4{$Js`#56<q{ED2Up5vr4==Y2KZwHb!{-FLr?ITT%RMY>J!XH#DUrYr9<Lx*x>Ol@CS!ArTiu<W(2DWS!NY-CkqjC7J|9AITQJIe(A2zIQX(wHS6$gvpuvhz8$~XPb~YwJB@d-e<rcy7Z4dyyXmpsxb50t1;?e(Fya^LQqb7nli1kZA~L)n!(bxS7#xmj;)j8)lDvTXvf~(LLr?_xQu*r{xYXi`Ki&_nO~obeHxJG?IxfUQnuhd71H%1U=WUS^WXbK>LMlPQ*#SI;Gt-!fqb%{t0Ll>A8&orE^EyxpcU9z|3+9Q)bz7<#2{6qX$gY8@qm(>K9O4gYlF$eC5+j7{vNMI1O5&nC%#$)|V^QCr*JkI#+KJjk#N3$;<UUU;-4I{?UStd!)Tdy<9HQ)y3elrhcv;skn5){uWanbW5&3>%OuY<}<iFHD4Kt_HTuyETtp^tr4(guA<F<35RqeePV^Sa_qyzcPPG(`<p$Fs}v6i(aB>_^yqe)BbjbUL^L=6TumC;v^@J@PkxsNd4y_(TnCwX`4vDc3N<9`kIc2;Om>=udTC`$T!O+pHN|3BuZ$Remu8!I7@t)y_`ZC|)8SrviC@PQ)@El{fptQ<l*4hS|vCbBA<$A2^Oh?5^Gq8I}EswmMIafbHlWXeDeN=l9opsD;gQ-<>2^e3``&~f`km=FRqfEW!prNidLK!^~5xogwsSi1}v;qo&T7?g61nu6>q4q1uHDDUyrG#FBGmae)Qoyoe6ZFG(%Ql5aUyagnUp~&lPpJWqr(2ZdG0znco1jUpMb#95y#$S$i;`646h7`$r#`_*{j2WS7<&(?^EP?!RNnJ|?lk^w*-F69%1yqO>v}V+G;J&jj*VRmqOc!}Z>GQZm;nbJI(n9qfry^PAFCft_<LRtLWBJViaV-r|aWau|SLF>6U#yZ)qSZ`_?kyG+5t#~kJvkuYin?@_3LBy)M?B2fJrR0s?FjhfuPtj{S?^Mkuz|n_7`Y&rJc)w0PQt#*#QsGnFS;13R0od^vqFNi5r0sB)|TU5jQ+F&%j4P@1Gkc)E6u#0vHP8)6$*Cjn(|@66j^MHzVd>fw1UYql|~yD@{Up+W!SOy8dGS=Tmx>7XrN{#nrw*3pOd(^%+N3wfj3|WIfWtZTyf{?+Cn;ekhNz!N-ieo$l{Woz#A6$%7qjMJS*agJ1p>b%x<AplK{JH1YFeswD>%E=p(J?0WTv>KhfOG%t?s|zsyfpQ!OkjY+}~*mwpV17|l-qc@7d9kt7ql0Gv8qXMee&8J-h{#%_WpG7~O%(>)IEGsSG<D!p$22S;2cG9MB|-1$mbY6GM7jT<66mVL&$VZP*WY^b@`YE6;KKEH;V!8kyZl&uQ`tz~>bxvEC$G9BcX|0oOc$&^*8zEcNL<!b>VqEf|%juXZk+&GzNo9^Ec#VRmOe$=5{HWEcbvnnZz*jf2+4zTGrgK28^YOcI-@b+MsbZh}sy0N-g)ET5@Q#cP&`M3Ni3c~n<upH9Y2Wn_2Wbk{Alj!$7rbX^?bXA)qi1k287`{|gtj9ZS3*ZOzM_rvHIecM{$~Y7{jN=|7%5;P;V$bjuWnL$+!4N?W1{Vr-^mPg#3(*e{y`;4q>2M$<_#ICm9*b+)Q&;o$dUQ5y>_Br~-7HWNl<ntKU<YY|P+vHHu*ohaGl--YnJ9o;gHC%KuL<pf5p^C5Oo2hfpfU!S$dAGgdD7K%K?B!7i9-EaG1LK;F=P?eb{_Cg5adlu<sLditV@GGAScQEJTz`$b3=Ou|6B2PwN;7`NS*t(O8i73FmY0OEm*|<6Y^w0i#l8ZduOD2#U0c(E8KIVC_exm0@s*IYP$0Z?^h{m|8?5tLa{KEm>Zz94-6pT1cxTHKxXKzWT(Ixl_gamOQ<FQb_V3=Ch?|-g01wth9fIGGRX03XZA+$->Tw#D|{d-rtk`WR$&Tw49YIo1PdsYYf74aPb~<r61@Ps#^o{@Oy!D<?L;q9mS(}i>u5}`8JMYuW{MFa-EPP5zTjucGv-?(v4JL4bgxzl9!+%>u{HXD#?z%6UD19g(#<<nMq319=&I8(15#G=0S5<)KvbFRm%6E*kH1fxOAIV0EO)V@k$}u<j5We8m2$W6pu?#2R_WfA(pF9~(S?&3)R8Lte*u=PFg7ku&XC&h0V0i{{7{%pQX?)gw5fRH$-EW^W@Y@bBaNvumo!W_q2WYvXPID~IJp09=_s4X8J9+usIU?$L2HoHpg{<N$0D?GOs+YuJnB9JB~rImx|K|oLr|TnY_}N|Z(Uwye)-emd3cNI(<Lfswj6lTmQ%L6O4J02yvt3gK^r;f<K}(O+Be!ip+RUB9uVnN8|dBKYtRa2D}nTdM2S#Ngzpp}z5-x4WSM11`I1<UAWM+BRL*)2IVXr#p_G#+kT6#L{c@Q?2$F8TXa4&KN9h)xEP-SKVn!X+6u>X?!Pg_87JQvHcyy5LtsJn#gb-$ABvzbU-z_ftzqFhGKs^w|V3_sNSaTRHtP~P2-S2_~hB*-Hr$_?t7vmzlLV)PS)L_9>uo^t!?=&9RIcG%sgo76L2js>Fx}ti)uX5O^PtOZwgBh@#;IAwK0n|W6J_4uD=rLe8phCkP`B(T19u5Wbwsu0FIr?9J;u0@rxGYaVbbTN=zQg`cFaBg821*4Xd@k(su#pIyoEe0cSEp)I=H(1@^pAj1=EX1KgVerl)v@yh?1>TcU4NLFqRwv3#3e&^iCEvpr2UF;^42$+FkzhM3U6ZAC?vA)pXqqSufA>Vp}O+Q>~Ep*6sUYr3NHY;94LW>j^4_3U<dN!KNa7!VEVu^{FO;uuS;V|g^6R3%bj*kYbWXyLar93_{f3dL-f%43NY&(MD6CuHB+TDQrF<|7C8Ri(ICfn6E-7-ulUr44ZG;d^%FG3%=BMu#4|#O9=CqRHQANYzLKE=;dtQgi2Zd0YlDal=R?yXhE{_%8z`<f-1?hndCt=u{p$a>{8NG<zM_nh(Txf+gYQ``7<L}X^sJ=%d6U-brhinn=NRu95o&Ou7W^aL>-x|Gw9nsu+0sr!yumZ%W6tV6uv^e(+poRIv}br^)C+Yx3K0^AnsG~wt+a`SM^kDu4K`7<UzwW^zSFqcm^AQ2GDID9dr>Y8QxXTGwW=Q?Hi^Sb2&v1y2oIs}V0))kGR{Yw@WJv+;`hO@q9hk~LjE$=u@`6Pk>PG3YTtjsB@Y5DpJ0@KQ%}B|Qi}v}-Rpf7wEl27)oz0{$%(Y{7tCT4$}zH=6KRk5tMWH@HVc;w@-6TUFPpQrt=q9utq#}Q+OA(63~#MYzWRX(xUaIjCSu%z(HRWezjZ%G8F)5x9U_d|@H(jgiM&@vLOK>MEEeN`tJTq7gsFNqFX9y$KUJg>70-9Brftc9lKtK)S7-KctXqaHgRb&@h<+3zbT8L)G<ZY7mfb~`y<j#j%HgYJU!q#IOIXP{hD#iXrWYC#DyHIwClc3ZH^K^7+YX}g{ch{XmDsTWzclD7;!KB?Bkh52G)eisc@hoaY0lWN>7x5@s3?=iSfk2b{Y?%0S`Kn@Jv}6|>&yVdiz<$5T~F?x@Wvb1uh+nK%6^0w0r7H0g`^Wm#@S!GiJL$`>pcDh^kRf6rn*!){^OII>7gnd*PgX5;R1><;+3_jcJC)twZI_$F=vo38S>mk+XW!N!bKnzXCcHU6*9coU@<BQK$Qx73rnjbbTn^ynt@=6kI5g2aT1JD1i&7Er_Q44eh0K9^mRL#zz5r{@2Ljka0(BdVLEUjX%O6C+j4MnBG-6)$G%tu5EnU^jrqp4M^}&Z`0BK*=pXrMhv*|*2Y0ISH2`9|Gei&TWx`jEYL>M3>>&2~RQ1@_-4<AA*4-VQS?&<WEAayFdYC4W4pmBuvNn!JpK*D<+KD?&0(S|gidpDYQW72qj5x1_NrVHNO`&QZFzmPvOCBCsU=9FGANdM41k{Z<Pw~I;(c7}ig<bfeL6kqd2NSNbEc^7zP+%1Cg@)`OI6!-$!OLr*rWSafnHh@D>C>kB$bN>sEC+d~Xk1Md9Q;K~t|S>?<WD)r-!qVxJ*(`S-Ets=Osa61*#%9@%HOOe5W;o<AWE4-(5k<NtVwX3M$Mb3NL7ay>Pbo+b1HWePjdB%L%&A>s)3$iv=-uVzNy@npI$Kw)tt@eH$-w`3x3FrRMy-RK;mLP+`@gDI{A={y=w&0U$Y!W`5FI{M-6ELc|+d61XZ2Bh9*LkuLp0pgZ;N+gtJzSq%dg3O8dZ-#Bk4Gi@J!;nOYKV*>4HG(IK3GGSRG(D;U%%gL>YYJ;xuUJ%thb8wn_Hm8zHXC>Ae{J_8Gna~(!VR<g6CtbfA-Uh|UNa2YWym<(8k_E^y3&P<J$s0WG&W`n;@Ru^Aa8U=*1*|-GwJe{+%SFguYt&fU9jEz)T{GMLLkCC4%)Y@VEUs9PsM_Z~Qi-GoqqpsFzWnDq$%J;r5dbyYps!O{JA49|Fm(_nULt08N+C;8)n-EaGki6GLu9yc@a2PAa2wBnxFIx0^;r;TZV0Ii4K%+3+CC|+czfROCy+{J~wQ!+}aehez@lJu=@9K_9?yAQr`pGtWkof=5R04&IE29qMm5~0ZjY%CUtx1&}LD-JXWIcr@wT=FVZ<%4C6D&PM6D()80@0TXoz+pPBID$6Yn<GwilY88wD|j>ea7ANMC0y#g<~ovhz|u{Kt!`MN(B%NkxlIF#K^8^<yEia{g7@vZi)ii?Tg+YR6T6Sk&v{blfq7y1%5b0`G+w*w7q`~syZAM(kV>JTT>i3cArR?o9Kf$B(h@QQZVM)ufVUQ=@1-PUl#tmiK3hc#wyV-IV)~BR!OSv%0SL>-X@wWE}Q5so5PiuX9AyKQ`;h_jCa*I42!&w59-W~hz4|&f@GaM8CrZYy%V1hjP}mpxDucPQ=evzkkE8csK>_Xt0+~G0b`d9kQPVwSXy?)-NLCK!0yw{{9Z=u;pTAO?zaLQ-X*=CH~0gP2LmnpR?ECOFZ-k#0nt@2c>%Bt({|OSlB4lZ{WR_w%}OC<c*ujgbQ$T!f~0^)jeUpM#vzw+A;ALD90rN^S_7v+gJFg#js-YbZ{PUpb)#I;tw7Hj<Z2B;>Myb{^(&Yh+bpUYBM_5xX0O(tPKzs>Kz<B*?&79kIZtvkqz*TGW5qo@jfdW9l$t&iyP^|oJ2^V|nW^_$yu^NE{jm?Lk)NV#kbJRNakoGR%j;RDBslxBZS1Wn;THPblMriwkld+<s&5J<T$Vm6W@-H2;Ky8H9F^e20|4bjhFx~E5Hno2L6F5z_Umx__2UCpE0@Lpu;k<cWZHOaDPjtePGXoo^=NL9w~>+%_3T@F^pyy8`Ywk8(1H1&;VX_gEa@JuQDbpEb+;aayn-{BGweR$#Ky0XB)$Uc_oEQU19&x~>Y)S1#SKI!lNN>TI#=o5RJ88S!rpc)%&VcpB7v>?rGry*NF3VdyFhdx0MCg#8NLFH{#6$``mYtml|LGjjR@i$e6%%V6K%pN4{CzJ$|V<JefM2p-My?_XzjUad$qh_GvAyMAQ~-@Cn&t5^%@*s8_6y(mutoK)Ld>@jT8WWdt(q_gcs0k0_Tl5$@94cb<-s(9^<RcEC+y`@TvUIIv@Og?V~Rg#KKm3dJt3bV81IE_Nex{^|3HeQR~~D=#rak%m?_(J2rZcBrbEX9XY?75o?{6y|OzG!&_GpeY*fez=}FADccw72wf}dG04eq{8rm2q?&U|)mh6tHdrzdSpEta=n!QJ`;QM<%)%t~7|^5-7l4l*iNOHiG5!ZAkE@d{#7Xs>t6Ta)3btnxbRijtBXMi8Fb{5ejIH&KlZf6-Pd!Eln3}iF`Tr}ii<G>)#u<leMls?w(=$$4^R*-c=p1@I|B+e^?gmI}NE73G#de`t({$MMKkF;~(x*bqv^7)`YMp%6%$Ua6sRjvW97}}Ik##F9Au!th+(An%y3`Lz<Y-XaDi41cI-z%o$p?Dr{*{2MebCr>rLZUa*i02j1T<*gX9mx9PrB$>4}{vv@5bsJ0K|rG6gsC!k{+rW`1|5;^1>ksTYTMh9DuS&Y*Q*()Vt$=^dc?~ej=fqgaHNqR~8~zm1utC{529g6B2@s=Tol-(W!+f0<g|L1-0txd=?RXI^~j>&i%9Q9dpc`Y{dLn-rMFRw*7ff9Vm-oVw@RN7V&FDu7dCyeD4olk3z)QVl84%PztmK1SF~=;^>jBZI+#cHAG_Pookv!p`}OPU-SGGL>oWZo9xoJXn9uF5c3V4wb8LGJV%*sO8HV9&($HRB{fQU0ps1EWr{|77qF$V!Ym%pU>*oJyJ)_8rCf_d2^%iH1pXY1IqRnIkZPfEwC=2R^k|jHYAMv<$kno>C5w>d#bVJq#?gzYF$poyV)~0tTgmVAl*PHod%^<h3W@`D6>iDgSE_7d6?=?ISC&jRRVT~2p;E*Z+1@puiEWf^9nibJU?CP7d_l-nyFzxop=-x(;a45|)KSBBO`%zP#QxZIXgNsI``Oob7FL9}*eKwo0@3-z?v1_Kzdk#>YGR+|rV#T57y#8&1QVCf%a^Z11kaEfzLEkC-@D_r+o`eA|FcrnMJGlt+B_#wU&*Pz($J&r=#Y)IX_lpkO&;vEO(}kjfSZ?3lFj1wY&w%q<r@<}@3!a7NmL}yq*sW@BRiaXI~;;a<m|+>R{9NN5dp3HCgi+X{FS|<*AN9Na|lU?%JdR1UZTaVN4qgJ)D2`t8;YS)RY7jw)UeCs{RIo-sN2U`Hq*{V4AIDN-r<2D4uYTr{n;7h9bII_fnLKGuEd@<mkXf+Re@@>?AHjM3QgWgDv{c?SIU9zdK({wDGLF>nEXjOT~OZc#g>+DuDYXu32X>_uNda>QWd;57LE>j*Uzrc2zXfQ2R0VPd=bH0blYR60EGQl2P_e-PjzFP2Q*0NV-R>R*clgsA)Dq*<`Gj&A^gI6)Z>Un(9blT-q!Uz^WH6I*46}eSzhvtWtBo4q*=@p&pX$Bp5&H%eCfEUG**4&cx5?7q`DLbYAP9HTA22Nw=cFv3DSwAE>V<Ad;nG*fd~y}1nPwOQ+G-SG7Nt+3)Si-I*MMfjQx5DJ4`CFaO~Og|6Z<nUiSI=<V@<czaM9Lou=?y!3*)<m1$lLY!@697Z?LtUK^I<Y9j$YhG*}mx0sO#9ifq2#eR{9h0(6N%86(j_d|)Wmo;8A>!MjHLtHce5$(Oid;x>Vo;Y$ueI9QG^<!M@id<&}63M^0EgU|tvyj+SByXTe1|Bxas{JGDsz6(?RED*hsRA4`xhPY{4VZYNqvyq{3N%~vosDIjeKH~yGz`O|PgV+S0gkbq0OoSS?0Bet-aA89`WDL;6c_tB$!`^niSN>etl!gQw65KCb=yOO%(z~NDY&(siG1D&D>sYM<2Q6mSQ4y6XZczIBdCTOSTYa_I*s3fS=Uqpg}CQq^Xp1=eXVW%@J*1%`60BpLrs=E{=v`r)+uHw$y;jhTO7iD{AkMT1R3Chj=)eLxpe%J>qh!hn|Hfk3x%V+HOWBJUMA*nv9+0UKY`DsL1lB93^+0Q6R_^xvZt;2=rHJc?9C3sOQiyT4Rg8ifq4&%1@&T-fzU%%q!seXt9DTf8?c!QOZ@~PeE}?1)@_9qN9FvwU}mJ^Y|r~lDSgA=Z;qai>HhUi$nYQ6#e%OBp}!EcEU^vY-YA^j?&tArk!!LF7HzP1RmyKLCz=J<9NjbCC0p%|M=mtN0kty}^A5(ISi6#VTMO+7Td1Jh3w@zfO-6%KYQk;qdz|<r$VrVNauRvu#JQ=Qj4d(-+laM%=XWBqEd<6Dj$16CHZCZaOnA)tyI?##Hl`qNR#nzcHyD)gTCqC(e2Ll_aCd^L+Vm)hTV2Q_N+YylUnX*~YVdD<2is1gCQ4sE(WfS=XfDKYZ1~3&=6sF8HjdgMl4t~m{SsN)%n>*97nKS^iReb%S?UyTsR!$q`-jUM)xO0ZcmF<sHDcgJq8p8P;9J~JLxu|VtIAzWwJaS@vo#sb@2<5E{~yL>(lAuc{FOoX;=8z^q{$b2y8T}S=r?aAY;0%IctP6F!srfa=`huaxWPZF&wMrN1DbE`5;3sj|M(dWVy1SntJaPm`uV>s@A-PnS3f24kadZt#uIge8asKRhzjs%wd*@ii~!ZATQK1X05ZQXMsyqJ2Vw<aI2aD8qnd`>4Wmfum`KFuL>lG>S35I#6eMc?kpIM_CF~>g-UaW#48fUQ_&~I%J8*#703jVS*t`lac;n+MSf^N8@~RTl`-&lm$1vgaLY%tnY)fSio!7i5d|kVM^3PZ#JtuzKP7HA1Op={;;*|KTL%)WC9c)!I22^<0z9GblFd}>hRo^}-3SuzQDMT6_M@p=oLq}Z{A$68UXIf&?#o6sp{gU8d87dVSiE|2Z+c@Mq$TSebp-(aKRL?XGK|yZDF-hix7CbX)Ac15#*o>Oqt%di+p;1@<LMX7c+D%yk%dUY(*e$Ku-Qcg9HD9QdI6pVsryZzmY77C@2I9TSdna25J<@C!7b%Ge32U29W}Z0LZDwn{qc<7ctde-R_EHP)&7GPBA0w`EZ+Va=&*1RPd+=w%luns=wIZf<VR)FvD8SOoyKz3<BJN$PQvdXgYl~SD)8Y@Y_V50}QM7_s+-%q#D%#X0IjOZstuv3y;dFGdju<@xqSz^?a};)W9Be+%9^*+#q}2QwS(~;YZG3g0W{_Sx>5twKL-gnkks3RC2sbrmG_?e!oabsIDbeGPcV{Y$xzGvpU^BbG(3Ha`l`oF_pnxH?Lqi#=i0rtS{5!)0FCw%@71Rxg$btGSI)!_dvUx2{4M%o3$TwuJ+%KAgA$uwkJp;YOuEY;@KmuNcBWZHDW+;p={!@yF5gP4>+~uAq>|@NyVUm#+OOg~VGl7R)xT_pZc>rzHJOKo+y|hbs)mv!FM>68U3>^ygLON+c4bRwHUOzy5(mf3Y|0+U3bn4Qp1Gkqv$c4N{GIG#|Z-^HZ-sLhJ<4nJ`Bj!_$+9Zwp^0HQ@J2hG!bh~7e#TyLSP((n@nC1_I!`F`rO4EyS{*_(CGhpwv;*1pd*z6>XbAM<9GGms3h6VmXAuY!sEjF&=gV-QY-G^&}q0%Rz<(`4N9V^w2GE=^ST0$Q8L^O-ZTjxmTS9L*!Z>AG((Q*Ehd-&%tY)zm=?}hN9ONhJ1nf{9vLlv7iN`(@{*knSk*mL9tkCT7ugR_!|te#Zx_AFnrg~XQ2J&~^~9w`><eVJ$n?`f>`Rfy*+&ig&2_=K&1FUGl-{{u7df27~ZOU~vrBQmxsN@;tA3&^>{1g>8kmSfqiP*(00RbQRU3e&>gvQBJ~KE0x{F(;%ODgg+)!7Blkv?ob`tP3}jfZn}y#=#!Bz01LzwTc;f!$?a>`$rwh!L*?W9Bix#MVVz0U%`;W1o35fiMqrTH=){gLL+PbSW$w~XIWb2*3yX6Cbk1Iag+<|su;(jjle+ciS2M*u*<<od>1%^J;(8tA>bo26*BUUzAE``6oR6Pdf{CLEy&;LEuJ9S0r6Qu5s~O?BcZ<lmR)Fma^v;Rj)4iE%Fq+ts%(Rs;mXd5T*xRv(C`T?3x1S{&av{WY=|;jXxy1EQPSzfxc}Qntwu(Ac7h7E3vfB)$(%QYL2CuPQB9>zRoZE)|B2|a&**^_%CrH8)XUvI7<n^)6dUy6eQ89^qCMCe*igcqn=6%T;+-}wswS795l99RcSw+DFB+h&V0I3FM4Gbk{!o4Y{7w7f*<gNzx`#bI#=e474GTWW7%U1Pbs-P%@dgXKR)IvwTsOodN_VvLbvX%(zU%-LIV%=i*2Aq~(G=_aNI*_CQ)+?<NU*y!_%5g5FPB>7Aa*Tj22I2+qweX^oau6}k-{L-Mt<v38y7>^`XNcftR>UxO-4fjl-J)nTLmG^gtSc@xVt{B2B1(T$=p#_Dq8L`j4XprKmtr_c|mF{DllYEt(M7zVLMLBsr1Tgh6f?G%;SRC;6{<efx44jL}vP{dr$%cRz3|qPEb*bVmDYvXFg%tVrJ{O1qPC%q#pOzcF5{|YsFLMo+_w_22~l_&dSS0KG0$NoN(^L!AUtH6>^rXp~=j&<(Jj4?zcKpTvB&f0$X~L@2J<$1noE9hu79)e}pb9dkzREsEMFt2XXzAXZ_a$Ats~381b!0Psvgu;rkOb+_(XU_7S}53}lV^(*?8j2Wjx-914R^%mNMi^8YlO0HPIEdNilI(X<ED>+h7H5YK%jbrNr}M-!=|gX(3ihM2_+S{oiw*+um$nIb)4(gJUY%%!+P#ID;$sE}mW#^uiqdREYS`!AzLUgZp*2d$D5Yi94goqFq{{ylx?P@4gVgs?tcPRxW$MUIcsZ7GM|`;E_8Q?ZQt9ZUI)L#W4=<R>nSQ77}$E_5Y4xS_ntKec7?$bgv~%~P_i6@nLD>KrEOu3ANmXs-z`$bvA1bVroW<nUry5kPJ}jP;sI2{D^Ho{ND!q(#;@^w-+ApgJEYO4f%}f}h2WbrA_Yi$kU)bN}aedf>bZK}|e=lDqbq;B{H3g12PTTOY~ObI7$E<G1!SPHVn4%^?%sl;?P>{JofcTNotT$ag3rgKFnsa$w>)7so(qzf_9Q&b|q}$dW6O=5i_p@rOLQiR;3dV`Z1!-p3QUj54LHKKKsbnoA=TL2%5o=D4krrHqrF1e)YEs$%`?D$ojX?icy80b&_^P{+}5KoqA({;+C*nw^#~h`6^?1nC$A5n`lf@(Me7mlS}mCE~yy`9s1yh3`wlD_a?vNx$BlH^gE7MB&x;2WmC|i2BS*!f=8jL!C%=Cf5us-;mXy7buAq>daN@)D`vqJXU9QF3MdLJ7GaR54`3;_JScBrghH;=Pj0FJg}$KvsM{aI_LLEZTMEV1faNOWD0#NYeQPiGUOD!?-GMRSq0}PDRFOL+455aK9p?-t6sZX1J!cXU6rT~?UVC}B+%UGbsMNBe<6=Pcd9JDpW%^9(IPvRd0yf{2+@=3kX$sO%52A=fVlvdA}x5>@p&%2U}{;Fi;;9A;Zs0_)D{IJTgA-eh#;JQ2Q~EvfvlCO5SA&<j`U;vCM2uxVT@ad4vjNIaj*N#?%EFI8v#QtF#D*OjfgALBHtXUyYga-@TRR3tx#JN)Hsz`{eN!-?uYL*5R}YcUOCvJ)9d7HmPlt=2}DI!_gdSLb!yPL?$pJhnaInVa5oSJq)D{Baf)VI6f}w>!m%)ueso$HTV2?&1$fxvJIC`<yGW9;kr|+qX9K(b<#*!}%~OCG&EX0jlE5)i`{tVg*}}`407s-mo=_OH3U?IkYH95C*-rNDrJBf#Ajz#JZxf>R->Aa4-Q;>dZbT6^3oZrhaRzKW239AAECZlA@U>OYOfGz85$J{#QTRz<RkC1EVChX~&pGkm(5Qe9ZW8JWZk{P;6olm|eFX%Xupb<^SPsIA7d@b3_s*5lXxDHv@-dV%H!Y;$AnS&S<^D$1sNihZg`A$P34pj*jgCj|x<09=>B>n!gZ;evalpav>JvhnA-F{BLbDdZDMPq5CR)mp!YjmqMapa)DkNHtpvSBSna8BWn=H_!PguN!d!>NRM+SP1wnK)e8bq&RZe}aS=R(-6%F2W4e{@qq%r(D2HpchnI~EewQSb_~)9Su9aI!ZJ(4NNZE-K=49MKJY(FPdV&!A}$b3!0GpTMeGr-}_;*|bciKQRh~${AAHDAAt*LGRMCikX3wvalOJZXA5EmdU3V;1>(p9?rx3VQF(b-jo5h=X;5GEj4e|?&9Ok4I`yzj4K?^rwaluI7*Q+wADmvk2?e>5(HysLgSs^Q}y2{hM33kcLt=72yHz&=2cN%$F{7%q@wC4x6uSk;U0)yv(>pvig!2L><jB8hkx~W><NustTNQ)aG(zUJv+3-`Vyb;U`7OAP-hb4coS9Qs9eiY9Tpej2CMP(JCWYchF2ifRJTED70Id|y*OZBvTDXsvi83dp@R?NqL!460P8BxYnPY$s!PfZ5Iohe0^<&h+QQUxHs@1)i!s-Pmfwr-8rA%O9paI#5G`OAG*^i?Sf6fsN0~4&O-GC)<<{kJz=uC+$29BkN(AN-bsQZEcJH9iR6jwwl$Qu>u!~8hsA%5A4uEmsN#08-1_o{l?cRvV0K}(RyItQH><s{tV;zPTV$;8o*={T^U-1Zh{Nse<Y|#C`^fCsCqNjCVhXtFzXT*y~aNl^s?jY`^*@zHt8xe><OvSavsBK(Q@f~`)*egZ1N@_-Nz$+IoJ)KGNr)AQ|C;kL~pVyASf%Imc9e1#P=IvjVd`_Q#|4Vd5Tk!aV!h8gy)wUk{g`kBhN}vCN)Cbb)FAA)QK!^I>WjN(nVXxOUUC-90N8*b(VR#@uF)Rn^HNM)D909j5T3f>X7YWcR%)NMOKj<R2F%RGR4Q)pc|JMKri?HqE^YL9{c1(I}F@($XtcP{4%(RZZiP-{x_Ah023^b&^I08fA=NYc=EcjPq7y4%7m!yjg-a)&6CK^C@f?2kQ65*2<G#nhQp)k2)wrpb2Uhf;a)j9_hd|#Hy$&G%P<fi;)yo^^!-F%un1C3;K8!#sur9@Bj?igK^GLKbTawX`s&~uP+X|%lI-NPto{0bgr#6NhgSs8GTA^3RsJL9DAWMt1|5_$0gaKrZCginy#p1;03Wg-ng%nG=0bC9n-h~y(38RJiIF;8(y9rdbu$ub1jn&cGbdev;d*<kDrgffa?Eea6JPYLrc8AwIwYOU`66=p*+9H0XDRtk%VDk}pRo-9=tS;<4BTD-~Mrkpd6+Hp+BQmRU-R`bRx)<{EXO{tjzL|7J0o?x{=4=?b1yXle~zhV!#bZE^+@sz|xY#l(;DJx~!Vv1waye)pOZy2(`&u&s`?FU3nIC~EFA$P7&^Mqj5scC-_Z<;{J)O2Th%mawGJ!Qg^Uo{E{p`{2Z47^@`5=f0y#a_0*c8EO=Db$}l6^P_y25li8G|iXUYsXRVIv8J2Up&-%ikbtVtDT&=8a`mSm(OoIw%iG%$gAoz{r;X=-qYUMX5Q3Jt_yI*;%rhFf0#QpIua0xd4KQu{$0bJ_|vQ;ZFoJ}U|@;cxO5<?e-I)I2Wk?v@%bR$R-3MkLj!yc0o*KKlwutZmXl;AA%&C%J_LjRXJ_3UjrV+pjcp`I>lX8(7C8Si%G{D+Vdp-orQRgjD4z0-1CWHru`2|Uf*>9~UK&6E@tzBiIM1*OsnMdT6tB!K_)rX9TwZPA0v<i^BKM@mG?BRLnK^RqFX(fSg8`<E9kUvBU9D9K4u`%gA_&fV=$S&AqTs7i))*)y!*d++%87+n2&F3v<jM;Jxqh{y?31<fE)FriR_FkGOVyqIk>@g6$4JQN^o;8YG;8@#tnREnzEhXCz%tOISG-aV8P(7M<4x!g(0>J31?NQG9RwzQrE1_n`v~Dj-HGeIL|)t=MF1lJ0Q6OR-L;R3M#f*QEW;ueV$CwX{+4kbk@nH-*0ckCgiv>P+TyqOPTgkTlFp_56sdOyU2q9%D%};L%SwV6reDt{@V6bTGX1dTwJ<~=`<@rt3)0BV{lH|T#g3vzMn5T`qpFSq{Mv(}#sRIBo<d^FPT?h2U`!r{W1(?zrw_8106jM3%pV9g(j%;Bya3|%F6E;dwoMM(|D5OG-X`}5Z@yVLL;*}{?Nw&@)@G0$)({&*&SNYTb^#KA$cF<GnDVxV-X43cT+0@sDlk*Agw|-QFO?u0>+5-MQYRP_OXnG2E2n&k?lq{SiKv!?-)t$WCSaCnC4`jBpNN$OODBWxJa2h!)(4YK@3Dddo=n~%fQwaYiDZ6K7GUI)KX&H4c6>)q#c^2|GbdIF1XLW#=Q%bxCsO=vL`7K0nwfGOtp4hbUQ5q}JN4#fmDrwKBCAy_hLyjg|C_lLb?PwA&T^a%tzgqDP7`K_Fq~?j;s42b4e1NK6b_PjBOTb*|F6SMb!dM=Xp-thuAIg?2;BQ(nb)$7+O2Qdq9j~lRp?T4QW4828+|>gd|;V$DS-k@s=$BDl^i%-Vwuk(|EA))v?|mxj66~Qlgp<D6kbY=J#ZcOOkW7bzSt2~!1YB*6bht(8)i@#6~?{(aT4Js90!uJEmV9*9;ILdD)P0TC69La2#E>1IA$!nGvlhlfx)^w{>@i}RCE}tkmT_FD1t_ayvmwa)lI2&XSr(%2qdF`m>#o|G92q^zpWZ79rsU`!DYy=ZLr{y0IE_4a*~+WTo78omN3>p1zEuuptUX5N+o)F=9J(TYjCrDRh60=m0Dr)Uyv2pRi)?HOuhtSkjd@45)zj@@Oge`MNJV}UFUQ6t*tdrf=Cp=YhkO8{DQo_?rwb5&TGErm=WoqV^pIK-Yo@E{%3!ih<2To51bwq<0D55ZxQYlG~dim2-VsY;wFv*!WnRs@XE&8Xc;6zd{6Gv+f!`BeA=$Mv^T3hdfCSFWOOImu4!2m0bLVKa6_|>K!m8st_$Z0UYgLThBgFX&-z8zGQlp!<)#%$G$_~{{d@e&A@@k0(#d{G_C%r<-DoysM%^PmbO8kD;^+{hcc__T?j0l%X<vm&m+UWywiE?DxwzmAdhRJxn(DN{fg<=?16I-~fg%^Efi))K0bwUvdi;=<jn5MQ+-w|OUl4zY^iRR)t&%!u)EsRqqAe8t5xz#QSipd=)k{fAy$r8vF17x^azwz^38!+Nd)N?nanY(W8Of(fq`E9ppjXsiN0svB-LT#3Y>zwzAI;AmjLWH^X)}|mX(y`*2NbN10ZpK+K2M&j2b9XZaqMXKg_qNYUF)gsrUS*?`eN>#_}D{>Wusx(z#+a#QrCXF$fcXlfI0Q@<YiU|XU{T80;p`Lgdz~=#Zr0kRR9@e_U&&?`}9i?J1r2<42zwODO}80YC@dmKl3Bp+A!!NUP1izD5pB3;Qu^cei_T7&zP3eQg+k`F{s^euMrHh>by;NhS|I2l)ya`ma?JQz-z64EDd9Bu+tD#JmqdNw`WTlY0^lV44C1Pq(|#QG)3fiWKtEj`P2D&d(FNe@m9a^W=uZudNdgNZ<unZw`nHP)yhwLz)L2?bdsh;JFhrcJwlrX6pNO)!&eYuGNK@>>h@QHD52dKUpC;BXH<oIrn%a2+j2y3vn?;1T7xQxO`Jxd5$YpcA_V_M+SnCVuA=O;1&;Ov&$_3nX+aePVr+E%2^>v+iKAzi7T-o4`a-7daeqCpK!8ff$@nl38*n%ymuExk2o)!Ka*cM%qHcjd?yCUo5Yi?2aO}d6#3}VyM-Z>4eK2}S3|f6i?&-ib>?sgAVMNNfrED4#$obsprXmajqX>WaQHV;dcD`8NZI0nvlopi>0ggRunlc{U3Y|jS{safbk|no^w%ex$9h1$CYH-I@&0s44dYasKY>aCuFtVbOT`Hn<pfBA*aJrld<Ypa-ypBMSU+4>T+Z|RX7}V&@Lnl=k*}ZTslxi!KB8uX+i3_?5N8GwT;HSb779%=kVLMjOO~t7mHpLy$NC4J0)i4j$eLisRf2Gj<*By{yojJ2`p+U7dj@J`Ydm11h+*X8e371Q^Y!#wMX;#rj4{iwvBB|HEiYh>5G5mE9i2=G3@xd#4xJGLkf)HV%k9u{~OW?gr@HG^+<Bp&yXMCO5m+Pb<H-qI|?Ivh*?PWe<SrNNjP$b@UrKw$wi?c{W{~>RoejUIV<*+l()%{MM95P>cOX--P$%uf)7(}pU<K1;khbj^1DgU^~)y$Vr(!K;>ZhAZ~VFIWM(^gfbe4z%`W@fT>%e^F4!!OnTm`cyYgF9;^3arZGY(HzJyiy<pBTySvB!m8}fZ4EJ0O?`{RsvY@hTJ@9D$g*`mG|+?qF~S@HY|5fy)$(oMHILEQ3>g|+BHE>t0WcC<q&C7t4Y3qR_@k+bESodVe8#tbNnL)Y@qXmM^qdguR5AQHL40ZkcCQ_Nf>{UM4;BVL(l!n9sp05mETHJRfqEH$clSZDL)(`ca_84-dYCG;ebq;=0prKLPc)O)#Z6eX`4=-yl-AnisKv!Qx;|+iYgMn<af$`7s-XGxVvV90C8O;LWFkiRR+|&B&Q|zvIhXi;V{%nW$`0wD;y3?kxcAsS$OVp?S|79R{yv{85K0MRB02CfdkTC2d9z5)pFGqHZA+ns4P|v!E;phE{K_!umRFOS<35+VwH3o8O5%hl^=2Y2-tnayaYDBv=gw|c{6S_=rRNMG$@*dmQ4~(qL-~zr3N$g#L65ZAbAb-BNgy#?zvXdq#s?dZn1sP%u)k;MAnc*h`dG0<}?0Nl4f?&dg`RYpfx6}dB$?05UM&dddq&kG7ZfJxDt~E%5TvF{UJ;ze^+#Sbo-R`fs}BBY`&Ta|2L3rH)O}U?<CA{x8`MgV+4umWc*AMXa5LW8|xlPUz0zHw&V5p3ZNt46*PWj#)f_NH+ua@R@3r9W%^-Fo^a3B$j)=M=m^v{4k>jNwoc;&GV5p!WZzXn>P8nqT$Y{303Xjwp}cQU?mso3$<c|;n*%3anrR(fb?{2+n(9geI@tjfM4f~uT63e-!;Tcg_zDAj$0z2kI38=`YFr_QRDO*#1F%=t9$uI?b?=gWi4_<3ijwNzrw!3^k<<Y8w)v06y*Ds`z9wb_d7{3(S46}-PDVZCRS;`J<Svzh91apn9Se`1Su^YObk_0Cx;$R6*a|8yPMA`U%6o%6pAVCY2oa>QwncL0DxLTM9VMz_LHV}oHzt%=BTT}qRwS4JI)-Qu8(>RP$N|F@DU9v}^c?^}_pXSDM9hB~KoArl^#JSu?f@HT!iLdUGu;Gob2?1bA%bsl7X%=n*$?B&XMbbeffE{I)eDODVPPbaku<aq0W0G08R^WaZ3By8GvNc13J?&Ah+wPWLBt+J#^Z~us1yTL4-`G0FcbW+8?tDFOuVvj7(*y%z-qO+_YU<M-6B(crVzXEu{7b)NGd+apdbJN#{51D?qq5PuP^!!Wm1bs-AqFGs9u95MpP0G^>R}H02C-L1rI#fjR7V*9>sSEuae3v%?y3v;us#bb&*Fp5ruf*6f~%7p~2oCp-ec!@V})I`r^%;V)ipdi1Hp%Ydws~{1O(<t5lw7FI%9_4MG#_R4*iT#5fiaj?fL0iDMvC=qJoA2{;AL$iH|JMAPfH_>yuSq;oZic*r?w?P4~rHE}|E+RtJ~Ox+<H8d3RpfIy{i`$doV_@l9Ol!m&P8#sU;d9qiPMa7U<dyyLgMNH4aUC5S|GFGj<w-;mJppY2FCN5wSL=Foj4xJymNUASeDkkP3m)5VHrb%h(so^=0;1<-dFR+7xhZS^0teOXBV)VBK+ue01{#&1sI82{-LNJKI!58fB_}~b8vdVJlB@ClOnZXg(EZ=k_P#U~?oNh*!CJfCBi`RGtMIiMU!fJ^kJfa4%Ff;GxqA-m{QmYgG_7L42aXAuy#r7>B5o2)+h6rbQ?h@wj6(ylyp2|2D{EEo5qld^EKXg!JGwj0}DzeTKBfr)R46k5T31tuZwz$v=7SH{#FhD>V#g<58xaHt01iPzD7=qU7GxKJbTEZiOr1QodMs6U}dIG0$ID(0rpiZcKVhdIxjPZpC2L|(m@;lEWEHqzk@n`Bmd6@i{?E`8mj!cjiQAPF!&JiEq33P}QS};!-H5O@M7@Y+lQpfZ29Zy<u(55A9jyXN75kn3Er?nV!IXW{nY)vSH<U8oI0(szFN9b9a4-5>jfXj$*7`Zh3oyDse>y8~%uLavcU$%*-|BUbX9P%*{N#N=uu}^q1k+?yH_f~39do%9v3DSk!h0iJdC}o1n40iRg7tY3^_gP807=v-5yzq&Lq!3jgN`!7Lp0u6mA66ZCV#<7q7uhONab_dI9i;+NKD!+!teSplW}G5oZ$-hLCk^Q_lz_S@MR%XZOn1h_j{iZF1X)OBqN2(g5i0`2?pe<4serNw&K?nzi3^T);j2_JYx}v#_<8D$>v)LawH*@C7X)Jxl<4a)mr9u@P<05aGs>llM`%u2MJx<lggb{ts1rAn$!!dC#0el+6e<T}<5&_j5gB@u0FnaoAP=$(2O}V36mbL@M@mFQL?lR>X&z3|w99sQ;=V>UeN@b@VMalw3yMcJHTW^4yw{`#rFPhJ-H?cF`(IV;?}J2x;+f>`lzN_bG&d-{OK$u<55i<R<P&Jo94=uw8xaVOMNfbWE@Cu<_7xkdPIsv-j55qL>i!ykb&n`zG;N@1rZm--+VQL8R~oMjZ02KzfY-=QMjCeGR(Q6r7u-}I<v83cSr{Z#s=4*6skV1%a{j9U<dObGjXR`bz-5Y(j|ru}5;~lGdV;AO?cvU#eiHP$NwP<cu5ug}1P-U8wUKi&H8m??!C3l23+rsQSrw~HRLYI5{n}Q-#cunUpyaX2kiA(#85M;XWxjaKHYo0>?Qcu%fmqD7I_7s0`LIUr_cBbo@+SX9jGmT+qyqWIuCqdo3x7T{pE-5e$jLbt4Y^iIb_KM>cj};2A@ra8+tK_<o&xEHM&gcuCzFUag4-zOBSo7_{6ms^P9yzo)sg5h-@21QJB5@=_}CrULqAA3yNGe%7-J%5q2M7+BrrH#{kgtGHN`>?22J#)A`U$o79Z>E7B@C0%YdkQB9x<Cbi@~cj6Jz!$Kb;mw^4N!L9FAUOQ>lh#&1@oT_Lz|={XWj390lj;v5y_VuqJ@>#rn33A@mFRLVuIM{`OP4jQBPr_xaWqbZ%TRGoDn?Q_)J%`8(Vav>F6f*vo-3YP~uqtC<BJ)y{73i$aHF45oGEBD|5ke&jhq3Zy7bOy9iht*a}Gz?v~hy!h*!XSuLsluDrI>A@dx#$&(qXfdkj|Vttu#jMD-!pOF&@5h5!e<zBE-HJ=hE=rEFVYZ1qK}0@Baqqf)USa3o+u~QBy|2eJS1rJ_L!?fDM|*x&B?3r!MNppMvCyBc+@;{@+X;7KZqyF#C-drs4Po~a5q}lc#Wbc1g#RGJ3DjeDv;&?m69Kioo`eu`f|GOpP<HQ2y(rh0y2X!Do`3f{qdDJ>lx&nL@(A1&^%yy?yo^$Ag%pzOC7+7$dMz_S-sSfq2@<`O_Wi{l7Ml$X$Gv<a;o&#o)VSJ$VAlGiaoAYqM$VHbhPk4=Ge0nmmdXHVkU_0q0}YK?73lvY5J2I`+v;h*jr1U+SHqn;Mv;-fcq}3M*fz3xcylr&_4y|J4DLAzswNhk(QdxNLW`i{O=&w{&Lf^s7b8`r9`BMZ`w~xCER9C27lIm_BSY|$?v<lAg~+3$uc-iw0N)qGHC~Jofky}J~3inQKBl`3k4aoBZPgJ#6tcHUC&rJKwu>rGJS}_NH_V6<G>fbsGC%cWSp_kR%Vm>ulys=YPa`1;XLwe{YkROKPIN(CCWCbR}K77rYbQ>)yCO+;Z(pBf+et&`twrPzw!TwnC*`6avQt^@pl=-Qd<m*)6))84D${F)JG9n;KE`Jy!qT{wL?oajyV=qET5nu{<Io_&xIxHWEY!MdNVbAGD4_n_M>AeWOpj31a2^qBR)N3q^TtLRlRB?SXd|Vgi4W)m1r3?HrmAzDq==ti7=xz@aC@YdQc-UGfkL|UOIHAT0><kwAlykb28A!ZIKdHOayd`xe15vUv>MTg9VA?EPjW5U!Bg4y^Z+Na%ec1T5pCU4+Kdpw23<NsYE~i{vfE!JnO{i-{EIN?r#vMosCR@iB=&L!03zpnQhU%X_Sxs4-gP*u7tv#cR5!M{v*p3n)3v{2=jc8eTLpL=nR~sj~Wi{R|;7J_LFcQgFG3P@&>4-)KP{9j%N_j0&?#k52O-Y`y)t)2dQ590f6*3ARbD|x4Fdq1<Eg(_(5hLfPnzfDCSDd`p5(Rs6J&Z?r5{3i2<M?{FxOeBrlh*gegrwq=7^wS2q<k2t<kL;CaGFE4gk$ae}wb2AQ=rrX<XXSI#hNCFKh&2Ji-7Bq$y69O|d28g+P(0@Jc0V(9hR#lCCGw4E_vzFQ<N-;sX~fCWJJ-A>GGAKOo7ZMybI$IiB7BKg?H%xOs~;}7I)&j5B06Tr%cWbkd6@bW7uXO;o}Lxc*sXDIfh7_oq|fRo2&>AcU87EpTH<cxI4zn3Qa@>CA{ATlV@>5-;h@y9et9$0fzGAZo`&8a@Bl0ZyFKbPO=7}PhI#<0v1zcRDAmB;?6kzpPg3{FRTtN_h*%omdpP*6x!t9cw9%JG8-^+6d60-pouq>#c2hJy^CCFbwE5q_GV+Y+-M!nP0~M<!*OC(2-oH%d+Bj9^6Bhs^?Yqs2d&6&6nPr<)r%WN@i`_Fy~rF0pmE^;LQ7a4SpF>U)tvl(V0Vx$q>cKm@#O9NG?jV`G66W4J?|pSEZwviX6$r+@P!FM6ZzU`Pf9XtqI!f8v;}e>TcC%X?N*XAj_~yrxrC6&6rO$+vF#gViAAZ(5Fq-0_J@G+WE$Of1uVuya`AK;y~jc_6-$@k7nwDrkN2sBg3;oXK<SjjFQAXu|6On_eI4FkTDKaBsq_8}nLiuWUql;LD`jU<&kzB3S#L)s|s5#)ZjCww4d-{hh_?9j$;r=vmj)smRC1`e_by&9HG3MHV-Pn{WrB0eAYL+;5D~SgT?dI{3oGL-#j8W?}z!Cf+0s`%^Lss#ZV<l2nk8trr2mSr1KQv`2a;$K@LOCGYG<wu1`;Z25Pj;xXW@1jZ{a{<WhvCLFwgYcv7aqXO8&N%NA_a3$Q2t<!E#R+^nG)kEiv*pN?F+)|9h^$%r$ICmu`-=OZRQML(z%ubOlcP4rb#21#aQnMn{W)@*&;MX&9RN*)vJ)?zQ%h|)#RkVL;45w>o*$XoKRG7X~XX8mzSlO=9BsXhO^(}t;nkCJ)(&KW7v(#QZ$qqr1viJ#=C-kcF6x8@ue|O^+a9GqptuAQ^M<Bd0_1TayHSQ-0^@G}D*|Oz`9=V;q2$VpT)k<!?+HFtZtz)bWo4f__W(}Xar^y-esg^S)?_fyFfUibDD{~C)zhNnuA(prMS*8Y>RVLNt2nBf-x7j8f&Ddyr{}De=?cUF<dLl^o8Q$-RT2iSPbt?$>Gy4rNb9#yY-t=itkR1ovLw!kA5O>+Bd}+4?QcJDdad~c$M^vEjg()ZFB~8B#3Lkf}AI{Qz;?z9yc_9%jJt~#eRs4rRx!^9wz$2+3H_lWPZ@@|_3L=<GL4`vcSX0Vgxs4kYNqV`!m@mfc_UsZ?{EL{L8?{_w#>#6BmOQ5jOgG4L1`QO^{kJVOk@)u?C;j`tmyoeB9!eL<wYD6rfW9kV<={@GiC$r`oyt=rPOwCL>aTf85GDLN0Dt&lsElZmALzQ$N(UZMCXRfi!AV?{024^*V?;jcrpiiGQ|Xsb@8*81&o7`ei)0@yWEKCZX}a&4uGC;LFEf)5WkVekC3gpsgQal^6(4_L)(L9xVmd$8;u@N8Cu_TafdOtm8L?L&g9mrj(nuCtY@ZPAchbri9R-QyFf)Cz?%!R<Zx3B0hqk}`2GQ?Z;C3Jc!6^4+oEc$#Sa&1~7ktjSm}49Z8=5Tw<oB20nA&B`^d-VP_Mvh^*N-X07{z+Z#hbkzIfvz|0PCxxsrt8t^O#OPv&hdu|2#97(CCS7Hd<dhhRAgozfA<zc|r~V^8A3gISxU9r$xUddI5*Q+~i24bLQ)n;y^jR&|qT-HAvXy!^BrTad<C(2yi(^%rPi*Lh<4x@z5z@gfk1p-UKaI_-wJoL@?w52Zfs`eRk#>*gX2hHFF`*S!8cxX~Bym*c^HbOo)$DFBeA9Y|4T@gS{WxCp3LOWV^b}Pm$7jXNEvC7$*Y|2!!H0`XcZ*RJQ1JN|_Ned9Z`Y%dPa-0mZ(a3F}LeD3Vfd`EcJsr?|!bCIF>wB;)K{>yBDs)u3#w5UI%;36DvtS42$oQm0K8>w^n(AAaF$PpAgv!BU`ep$Z>CH*AP-+J2^gtkZO2Go}Y+1hnAz$K!83#r@gk)nzmR5`suENh?-Oszc(T27fK9-!$bG#^qM%`L&z>4+V&VBwbT>I10}#Wcqu0_NOd@NT5u9pA#^5?#rT3vBtG6ca+q#=_FFG-&IfHClI}@e?#1DLC#}H{s~oeK({j~8uZRef?>9h4K-WU%mA=}yC<y`K6lxxUrJb5_$c<PJnt&G{oQd)Hg4tFVRB(Z%9tJNm(YZf2L(uO_EE7WT&z`PT;^`PRUnsN4nGc{hVf!xB(9ny=fWz=e=ix;PLt9oqm}!u|97?J2Z!LrITxtuzHj9K9XvOe`sOj+Z!r$l!PH2T@>@qV&ZzZ391cAppVZ}wjG7*qlCynLB%VKC6!_h)9dXxu*AMaO;+>e(C%~Ba+y>gk<ihW(N}sQOgHgb!Gn;G5qlH2DpAY(gyB!g)?Ls~poQNfFri$1dg|55-z>XOd_;^u&?RsfEuf7QT%?5rvnJ=L23rZm*S>`}r*7GIeJRJ;@3SRpZia-0WK_WKS${7R6PPJ0eJ5ZlSmb+H0D%DdexF~Wa5RAqiv~^nID!qTHiO8j^1$#%sD2C8Um5JeQDkQwL_wIopcRokE<!gt(gur1H;uk^NY*!ra9~PIM;BNbYrZBAPW$mAKM?fwWi|zwLkB(1o(VJ7y2ABsBZ<<O$?vJz>ST?CTlK;s$^3TekHF)@H#IyIE^1L%%1n0FRM?3v~mW9u*wZjR7YiQH<^$UJNph0U?a>a7Y+<cXowh;hVahf4%hGlE`?(88!f!ajGq>2c&_Lvt54~?6wJ6RDixw5^dr+uPq#|<!VnSFfhPWsvii;aZVV+lkPw<7mC4tJl}%tR|Y51iv)$1P%G91p+SB;|gEP|>hAT*mC-ZZC9gZZGCk;m`-XKFEl;;1g;-H)=cZS(=w6j(v*xQk`)Wb2<s&%1GT}Yc<*l2q*B>CNUpKc(o(;LBt_Uq<s&JVZS`rFbCQdXA{V*QU+Pf%4>5%tg@NDhX}}h&P7ol%rfWEO3U`=&j);S{J@JOXGE0}z0RbTKaIS{HbUu)?sjMNd1aA}3C9QtsC0*p<ir44qCgZNKvl9FygjCXnW_N8hB-|DPAO$dNv1OL9_=2cqH735A^{!&9|2Pmri~-qjARe`V?14}kdmp)rQ;BJ(wc3z2!EL<uC^EZ&Ji-fDMo`AEGyR+<JT>7`zFmuttb-FbQTdOT~VcqNFqgDxx$V~iQM&>qWWw^?rFP5tEkY-q&Nz_ID$YfX)kJ6zZvr97Ln=lVj4)YZKgPnY?5%Jkc0$FrW!cb0>f?fCDH5Ic*MhZ?by>o4*79B<pM2acW5((xYSnWFCr=3Bnq!Qotsqg;;G8QGSU`=uK=aJBeN;j6w;9JHARrHot?w!XI=f5AfeaGF0#zxw7)W5gDdfay)f_8hiaM`w``(ar(&6CRS)fysSZi)n_{V!*@F(_dZ(d9qDIRlSxUO|?eF0^H00@)3DG}qDe7st_&(VY#>hkhrIKm2-H=#DF^wwMvoOP!?8FWqov6}0G@o`VIATxbHJ8Wu8L@|T%!5Xw+>dpp<Ag#sgQnF>=U11gUDs!h`HE#EqUyvmQe}@iQ*8L@=*eHFn)1o^NO5F+M*oZ(yCR%f&)R0QLyB`>b*1^7pjdF66Cxyf&AVa!c#RNUs}jn(sS3SN)#0?LcRBUjG#%Dy$;xwBO%G|5qeQ$@Rv#CNQC&~ugIY6Xh!hcd(OmgV*w023`~s);AyO+c8RZ)qR;S9N$3mB9Vu+Kz^zb+?mw6x&Gu&PbB9UIEETo+;T{hw(MXDG=nr_xpxXQGd=vO@@pR9aKrcTDCk3_4Ia6OS@MA#_0IknEIU+Wj|p8QR@<&jKL#RDYfVw{yxmb7Lh+DVx+C2@Xr@~@}j_(eXd`@_<N+jVt?h3m}Rg>FdR%G9Ssq(vrqFIAP3$X793L!@XeM{R1PScz9P$ijpyY-<=NQf-rZV}Y(Z`P6!9F@9-7GMv|kLbM_YuCr5ljc%sqQ&JbpBQZRceZR1UQ4g6h^;5MJb4J}Gs<*}+6M0BNV^<4PMUrekLp?nrJ=N;#^7=`t9;b97`Fk4C*ru5mC6Rk-Vsu<A)TYs8n!IKj8k1;zshGv=);l!Qt7t~X6cw3FIqWLc%abQKlsG$AS-0|-NKdq=$>iv!ESb_hZp{e!QWP=bzNV0Abv{E@m3sL~MN}ebN}fk15mH)q$Dk@t=AMkuGGvWRNSzOr;vr1n0mH>)AOR{u7|4bRG}b%}00bB+ICN0K1qd8EV8~!X1`B{;0}2colo%#_5E2X!4GgTefkMjx1KD6fFjzon1H(I<#W067EPx7!3A{CoLPZGRa1h4@6Br~8WuQ<&01qliXyBj%g-v)sfW-qZ0TnpFU;>4x1_>qz<gkPJKm!Lhg|K|M4?W-YaKJ$W12oV;0}6K7p#lSiAV2~I5<EBn5bppDBw(4BxBvqHEKp3<92P`=86nq*4hu*afr1GnhyVfw3TRO<G(kx)5gY<Pa6yG?I1B_XEF7c*5xPL1Xy~8=3KkqN;4pPr>JHAMq{3wBe}=8$%j!$k28lTeG8-eK@~g(#n_DF1c|}>%tTKML&~H@z$EMp{)qJ(a*KF5m?)ai-JXP}VnWpJZbQxV!q)eP0a^a?ui7YOCgWj3eG^me_7^?{X(XbvCN_vrxKbB`0bXryT>BAKt_ubSZMN1X&gpA@<psJa9)sGPsZGX9{R1wRG%-Cu9$QTERk*K6i?&|9i^Z>&|0SpudiQzy=7)FAUv9bpg;YX5Bj0D94gHUJ+j)TDz5n&L~P(TzA00RgB;@k`$kBUghwUtWse&tUTi9(?a3e1E{6m3}LX$r=iY4ynfa@h900!%L9RZ0Z(LHf`>mibj?p)5FYM)=yiyo>9QBH;@|b))G*RLSeZ4PSpi_<;mp6NtO*)K#E*p!kO}c;HP<{O^{OI($WX@JKgv3qS{U0D}!zXX<KrL~u8$@9B|$M+<NRkx7q6sw`h5b;oglw2L7*bMub1=Ya8?`85433{=>45!GlNSxVH<&@o4dZ5wpy0dVxDgnJu|@u+nkv|qJ3xBHv0Pp;7l;Sgqmr^CCFJi?h)E_FKYH~Tk#u1Th&jN8W@|6J7^4>{junkBfRUF8X-wV_-(*>AId2OG3&CcJ?24D5$|yl{Lx!`AJ7%id7l#oLt`8|eh&5Aioe2rOC0va==t^ZJ1B`#;E2F<_iumi?cENAfq{pKoKBWyP4t!B0En#Ke3oiXS=``=idVR}T&ma<wP;2$H|)l)IVE?BeXBT7S27e#VSPud@OtI)gms0Q0A?2lB$qt8sx&I2&Gx4GjWZA-I1{X?V^Ss^}ZIp3duz*NBXg49YX25VgQgq9GstX0tlyuHfL}IscCl(0&UrAHsi(H9kHxU`v8}ze^^!1!BQ6kBoBh6~BO5l1UjwPHYZ{P1Bf#gueyfCTygzpxbeVD~)m2`)1gDWjd$aSn<*T`}9%Cv;KGJ9SbrDsnvBQnK{`;K}%wLwlHyEt~+xqi0Rw0*DEhWpdiKrChv-84$&(-XDC=_lk&A`u2m=Fe3{v3^h5_)+Z6bU-7K6G^DKkz#WU(dS}RB$rd^?lU0HlL9X(CBjhw}=g$AH))*kM`@UW<w)gmW1cA;Zqa1u}!F_CmOL)EVl9P7j9WL1^IHS1JTQ_~tGHY@KYNQ@f49aJMAL4W-b!+i(CmhN)}wb~j)1M;@5y{KspQ=(|Fr|kC7!taH=xKdUZCm@tF)AenSu>f4IXga3TKC0X<EunqQNp|j>I=(z$k(Cqg4mIbW%7s9k-sD63T88IR@G8UDLk5&cx?cqhiyFoUt%GfaC{eNlCc9{4AcU2YBEvs`y#L!Yv(VVlH_uAA_a@}^Y@|)v94q^%-j3yg)65QoTB0j&I>>MoAQ>FX?QLAv@|Wm<Fyv+7`Q?92wmpHCtrSOVL481Txo2A<BO^eA=zhLZY=}!6-$?wVR60ra((z81V)|rtD-+yebTp`0&}&<+{t8$Zee(a&*zI9M0kEE=gu2gQ`;1mGDkOU!ehpT)F6E_c!e${uY9OrCfj2Wz7NYi!8pu^}5{T9EPz2?%?lJO6+jl<R2MMq5*^4gEZAS>sJL8rO9VL@v;y8#w282DP?22?YW*MwK46XL(u+y{c18&g;vUt*0_Fd6EZ;%O7gh~j|;Cy-nK6UaGD{-@MZp?cVCb4)Dgeet={oRu9FX8B;gnfDNC(KjDNt+%A%@M+0o5cVPD1uE9YtCRP3l}B7bYC>kr@%cw_b!|>TxhQ)9L>o@-&E~g9VTL^PuW)6O~)5M^uYrz`MSlRvDGM@2~AjY*-Qjhphinrk`u;JIC_Ys5zGd*{Y)rX_%m@(-omy~>wq@-f(ru=zlqV)wyGTpWxxS70<B21k@;~!;`Q?}sNtm`7c|@6i7}e%d?iIbXi4Yg1@WciO-?D}z-ir|u0V0W|A53hJ8fbNaZ|c{oFO_RziRfkV3gZokJcP;Z}YgvOByLQWMR3RE23P?br@teGNFy?=ni#)<$*A$CIw<xAz8CV=3t7@jt<CNUjCNR?F%#L;Vd{+Hlu;_aUDp!48imWBumnCu(AW6-zFd++loDz7U^6X{PPk=8Jp7@?tR+1Mcy0rq)feF*xCd}L4L^uLM*-mKffgqus;c^GA5R#h<Gi+bcZc&>u6z)q9|~faqYp;!w&4+WT3Gt*nJ|J`@R=7@Lva9TD~^}Cfp&W0k@1F0o^Feq{`V2Hg1@m`Dh_!O)ihr0^A})a4^v!CJ`xb#(;yo{kVt}tDVBja)<a;kzj^YW*vt4&5jxzj*Q-ff%$pNYs7RG7!A9JB`8R7cR_P0XEQyv-0eYK`}c5r{YU_XUB4{yiZrpAaf^M|Eqvna32rCH!`#Xs8+a3B6pVzjAr%vbQdOwbzEy=~!dFC=&~G7u5qX5w0q3pdt*%hps#J)X%S&%WWrYKdRK(F8+EPjFT`Jc1Eek>^Mr`bF<U(-(Z_IF`1W18xrVx!hJabl<&{}B`UXG6R@y|2(V~#^~&}D&6`~mZ8+jA@gLuN_$%9T|Kz0PVmA&8n+5|ED6s8C0_t~pWaE$?((5k;{>t7bt`mjIj6x9}tV&_Zz0Ndxm<`0I)B7|+MhgZf=`roN2{={SOhW33IY-fE1@MQcUdAtpxhZIMcdvL(+Bbu(mz!&w4^6Bs&K?gA%(2A35o0TS9n1h9#2ck;lsCh0KN3e)j9X5>t)MH9u0QpYCb>9kHGy?{3<WXzmB%dol)gRPD1bZ})7K}Bgyea))W%J}5g1cUU676)U2d^u=|hIsNkBUlv-TjiEY_M}KbW@|t0SQRzW$-*DSm>Mve8jbr>cqBJR3nL}XV3Qp^YER1|J>k$j?SH(ru7*TXBYn0-hlxGxE&xxTrE9`;EX$bh4vX&nc1y2CIJ*3r^TTv=FE7~no)vQxlt8;8xp{erH?q0X3#M(z?a3!DQHx_#07f+q$O&q52_HV8_OFYi1$!k{dW{z*I@~(&Prxq3a>~8Swd?XsR0mTsGWw-xD{L8@_PBmZ@Hj3jV5+H0nCY9n9Y-h+p#T!Ff)*QvB@4;Ql4tl}Ach)iyaNv_mfZ(4WOBGa`)1>Po=eiHcm5GIPBrj}c0t*a<;QTL;S`+1Sa0FgoKRH1GXCROrJJC6SICi9HB^kFD|A|8I>)jfF@1-USixgMY5j@|NT;JdaEg5YpT^01Zf$$$Jkrd8<T5I`9t_}%e1l*$I1koDPh84Osdj$59;y^YkFJqaw{jxqY8-VsH2RrUytib6LMa=5mMk<HmpCzL_|PGAvYoT?l)G(E(E8}!L@JanI8!@$1!??SC?JP|7NQC3rR9~a_^wh|pR5J2kIuoC`GcRz{PwY7RscKiO)J+D<!rcB5UOTsH^|Hd74k692sojgMQ&(4<j~l}IgT|^*6e$QXl@#Q?RX=^6J2}VkwjmxGkH7~Hb3k&mNBO;=w$)TWti3i?D7w9pKC$>5X3dR%3Kk{qoo53z)yh!(S-cHG_IA(bHNOO4f^G97p~@uXmO7LxP<N*8unQeT6;!^tk%2&4ehKE4N&l6Oe7VW@)jS`P!ctAMbp>7&U1de_#8nQLv8YJSgdGw6&D^CT=EY8uTuUPD^<%fySJbN92;4-Gg&N<ItgBq5JMMY@nfnb;!KnoR8mtwnx1ZNln)T?&CNb0UZBng4d>wG7Q1W9Sdbu>95^$WbkMeYR0V!F^e`$CcrSLvQ}}E^xLbD44i<Kx&L@JAyiD5`FJ(o6V+Cflcm^1s5?laAnl8@Ro!@GWyI%zWM9|B0=IuEJ)^e_F#pA!eDDgB~5d)QndWC&4+HJ(d4Ga=uiJ?unzwZ0wgnDc~gYs$gAU|1UV$d;A&@e%@*JbmCuRkNE#lOwr>^b%i=$`QWO%N*rcJmin5p;Wi{L_~JMmll$ia+9lyRGMyI&{7@7mBWMk^wl3-FMFODG|Oty4DX|Kb5EtN4eYTgoXy6L8_f$EjaX&)&EvPTSH@cSMv>-L0rS^F*8BxzYxHXeNzPV^Kr@~f>!0X6I1~YkbH0*y>y@^dYqwNqsnu`JywNO<)*^W?5ZY#dM^onLLzqpslF{u1|Y;BtwN=M+Fo$)Xrg0f4fZ&-B^?D@XW$H{J+KN*x*}juw1L)t??-o>A4eh)1c3#k85<$?XA+h%Z4;F)7#WZa`|{ixjvwqjwM4X9#lCUs$k-1F>Y<3<t_40K-cIoENuiE|?tI?iVKc0#(M*&y*uXN%Nuj5)3GCk{$z_mx<f5wHq8;+lKJ@C9>a23fFlszA%{T*!|97FJo%yZLVnT1mfhJZ|`J$@@%1vVy^pJKi6q>jO#jCKV?Y?u-K?BWrr5~_@GY{Ld_sGeD2NWQK5_|v=f_otp!9ftBR*7RVJoW!`^kNao5bDJueu#hW#zqhkBoS@7S!-l&-*J0zhtn`U?ulD`nt9AX(bHUTj?>qK$vb|xG@~(6WoB>vbRv_2nV2T041jENYiDasKh|A-=2mRH6Cem~l4*E1aT~6ROF#4JhboxY_ZE@1mh~Q7FI~N0V(<nZ7-R(0X@9BSs-r45frJ5KnGaQyz1}#UpzShZA3&9nUpcD@f{htl8J(n4WefR7c2q&r5EtUXg~wfgKGJD^Be&64jdO=1&q3P1aZcxWij}mpgSiU+h)`PIZ?!Xgop@ozRlB`t9KVVr9xQwK1bwv;@y1A!9h`~*`a1;$?3IzXF_1QZR{dRFM&qeWxc-V>0Or%w9jd6%{dXajqy(D*4bmpwkj1fHd1cEXjSg7S#SYGsa4namYdi!aBnk1UyW1J->%B`Gbkz-TeAWSujO<ZT6?tf@CV`3$u=%2lBL7o#05d@}^ck>^(P<nvNlk(IaYpspi*?LXjykTNdiE=ZW+&D8v%tK6B>+2$-E_)Wm93+1juO9a^&F$jNG2k(=|eX&SisFDi@T`CH6ojOP!f*oY<$Ad<6%)~$v74=20W(0kJsEbLtCR^I~|{=gppB~64T;Iauwhj1P>%pqMff;Etuuq^9DY=V@`QpvgWP>Vo+0E`ltEyYCa&^W^Biknr5%%oIYx#0J_!bWH34E5`8g*p;`{W1kJXQQHU1u0O>BmiAzU^j?RHuT?)RJ^DJFDM1$5B$SqcK(g!<R0XyoQpPp(pq*oL*oWBd0nK2C(#^O~!wV*#GAh17E8P6ZRX?6hQqXm#m=E7p=OT>h#ZO`WROG3X#HdvS5S}LWHZsr`1&KHf`*#ijoPcsm?fvMlk5n~-BCqNz1E&@_{O-X+yw|r=M?RR>q-s5bI864cH9&m((2Vj^`GId+LYHWS6r!Ug&4>Vf$;OY-kqQ=-xq4Mr!=L?ck91<AMmsD3j;s_}L)H?UKklanluyzF1?Uy9Q+}^J-N8GY0-$LuNQEwrv(@L%<lM6Nh%RQNy(ci^QMr!SbmH~$ftAQ+7<0^K<0gxWYtGx@h#!FR%;i!Tm$bp2^&FpRItHuM>ZVn(yq8i1vT+f`xS}<_gRdic<bQkjd6-D+=`LSPvw`o?&7&oDCpppg0<dK~>kY`rEFPPeeW>(=D1J#nk?FauzfRrK?mi4H5?9_<LntoPG>T@DBqH6SX_u?H+IQBzhXS<Y>?lAQf)V)Y$CjY)ZJ5y>LLLLXcm_DLkj;)Dn`SbR7ni!~kP{_s*D^k#$(&A&AJoQ~<6P6~|jb3uftY*K(9$Lb7FhSh!lvOv*!Q-o<W>160u=6i(FlqT^xO3yx90}bHogZVv&vIX(sS5Bh5R^9BWD{47i02&kB=UWs=PM5B)>?tk8kS7(&{w4QLw%_HvC65VT}F@Ot_&@%E5ktt!@!@{GY*b1vg2f>AQ9C)_O^<O-C^0*XD?o&)1V<Cz{HdEEXEZzkbRtqx!$Z77~X(Lq6i55O2{GuYw-DMiaOY@!~l7g(Rx*`@(1TwF`TUJw)Qjojia-r-#oPf1<0|4xgHdx2n>fH2*%8j3nJU|`uW2Lf{#Ns=6XGHzXtJr_4OHQSPi!nNz!#Eza9mkXwjcnN{icEd;tj1#5I(XMxd6Uryl&Ot>PQf-)}Wf%<If<><+da;Qv^>sJk5Rb1BJ$yFkPbPUC?Eo2Tw?P=<es8Ze{|bdP+T|H0{?lv;{Tw#s$azE4E0#s%w1EUMTL`(~;xYY_QlmnE%`(g2EdG_>-$d4X>$G)Q*ihk-=A8?E!o{H!o$0fJTUf9+xJzX1T4(R8l3k!0bHlv1tJpNEil;R9sH!&G2`l;j$X23`Ef%aUf<hgKUsD~B}c<v}P`dAuwYzlo8oUpvZ-ajbo;`_`!ue6e!3W~J+a+IqRrYJ77Qr6iXW4mRUI3mk(+3invwHP6=ZYFWR>UjxogO2mPizr$VWlQ&j$Kre?h154O~*KU3~Z)>euHD*lAyn)?glbK%;EMcQui}Mo;5Z@H0E4X2g3{*)u>`>V(M9}fuo12<)#6KFmqL$UUlBK{cUxk{mOH70sMG!&25FPL_3L9;uO^qf3<YslQ`SRb;6)A?rT$bRZS30Q6si&g5{1)jL|7n9PiIHfCVJ;)h7a~smmso}^pB~0r<q}rCa0r!5_xgNtVd#YJ*?~}s9LK?<!F-fdEncT;DA#?P8$QkWXSKi9G>W3;a+Tsu-O8O4Pzn;!zRd{yRs#wH4K73gO=g?}+;re~ja+Du#Q`!YiNIT9xLABD-$J$e5fK~fJBEg1_R%QeqzVie7^P}TXG<w%k}2s+$xW%;ZTSEH{zD0!0_g(F0^3hUjTWRBFZwfN=g7V9+fD5pqxS;|({t(0?IimY`@yN%xrtfE2>U@f!RfvHZwTz&@osky#x_A1-2}I@>5tC2$$10{9*_4tN@kY)CMX>sOg5t0%3sEA9ZH+<_Wm)pK4|H6sby6(rXjhat6^N)t*M3qc`Zg56Y%|8y4Sey8M@`Y`;idMqmfawr{f$y--U7EwCoNee0Qph`=YLm<JvUk=-LK4g>6LD0twZx+=YLo)5ZnU3uxorJzkL1I|67sx<lt}FD_OSSzy|lWfxUqt3s-(-R|uE8v2v2*$F<4#24eqa`Mv%dcS9=l}PgQ_V@VT9emA<rQ{bb-9zWlIfTQ5e6U>S%sh5CeeC|}p}?Kq{`+I*=%SoBZfu0^T0aJU?-II?{|`pj)|V&fzWXwElFzk^4l^zexTguMh6f269v)Ocaqtk~@e`8F=_L3q0-hi;wyFFNIy@$L6T?#1hw4U4nVkD;%&YGDeZ%evK29$(zX?L<jwSpj9pw9`u-H(j@<)=4P__)OvH0LiewPlNT^~Xin}e0d8og}hy%>=HJ2HQCm;O$2<k*oNU-Zb`Q^SUDA;ahF%L<*l-uLv~cJ|lfjA&3*RaL#|f{O9)7-M7>!iub1Bxvv`qmO=2s5~d3aS08RFhMjk>u40!(*&F3C*#Kln;}d2JSG05%En{OTe?A!l(IikjP<~FKQ;Ua{T~=hK1Ueeon5nqj^cLCO)Z4dxs0w5Ft&s3W{bGc7O_Ag;?ZaCcJ?5{_*y<>OY`nwfJcXE>|-g@k-j|Vgzu1bXhq|_&F;Tk4#?Z6RZ%m;taO^Ks%GT?*<A_p?CqUvl>J&Z$Bxgn`=8ix_d9p!ARYjCXaXxiXFC`o?<C$D#-Y%#ivp@Dmb_AeAc<vhC~A=~l=su3O5sc<elZT^qC|{c&H`Hso1r6;#)6`%wwe_N^H3&~2nC%MMKVF*;7~B;F0r-FEDGI;g3?gX)Q<p~8q%dmqB1BlGPaTt$=IbhCe32bDJdevZeuMvtD1;runbHFYoy8HXeHaSG|akKxM0nd95`T^h=T<fwi!wsIB;NbSZpn2=VZ4f??|&~s=Y`ShqD%@k}Az=6{(m+gNa~Rg=ILcYAp<AA)2ulhAo)0rAY+}W+yBoYGtg=NOW3qWIDXtVGL4dDI}f_wR3^Qa{CD}%?Jh&@;#VV!YnUJLSazAfGy&%3wor2T^Fw#&kXIk2KhCR4IDB9c6fG+S{Q^SR7;QJak0o`GEe|ip~rI{4{HDx9Mgm(&C~vBjIA*jpGOax@Uds!enUl(LZFK%n?oa{l-xSU4`UQWELlSoMCQd}B0+Ofkm#t?c#jABaClHaRj!MwEJntRjX|$P>$(mNmQ({pE-`&A@@+Mcwrb7|R~8zDb=EVpb8|txRUp-pu%47SfFj@lCE&pT7K5Dt!-9(ERwd5{%V09m2^F-9ugh^=&xB~u2UFoTWigd%lmzrxSX^AJs_I*-lA+aBZL&I{CWVdy6tfrWka-PiaFBRF0EmW)rFH;Q^H?Lo1A}jXm?-A==75j`pwoq_XrKvoj&Jy-GUAXlB2Yks1cY&L>zP5@?L&7r%bkk35>wmPUAOn`(Lf>io{QX*^VZk<UdMOWkOfpBVbLDhV+36ejDyV0dZ-GX3;g12T$AG)+A4TkDY!<>Ie<9{;5LntfS~hV{FYLuei!xP?JfTwzPFQH`ETNV?kgcj2c7G84@T(jWw(^iCx4S{pV&>Yp-Z1$bPqbnk^SY95I*E)lPA-A?hD^JyMBC+FQ28m2Q}aQTu%}}92B5?89IFKPP)naAMW~bd(Hzaa$!u}CyKl!e`r<}F_KfaXg(Jg&&5;;(TC_|LOGO)nV$kF+t_TNQz#Cl%o&;b0zr{B+3=gtUFFEsZPWKI0zs0WBnq)+j_E}p3^x08$k?}JW!p&If+`w~?z(BGmf%-l%Or>1QjmjrT4m=KDi?Y|wRX8oC{gOcmMn=Cv1aA6RBURZ@-?;<m8^YL_b2<f`lRfL5$6y}_!$&Q&qws%@lz#GPyC)y81^E{WRtITzl9!g(MoTwBNr2)FgV)3P0X>MI+FA`6jAG!-Ew@r(nYwXW|V}Gv41mb0!r+rf1R3PgeQyrNB%HR%&A+(pv#uR@C2mn&63Ar7BI}hSh!r!x3HJ>wrnX{370ub<u2uIRt`y3zvU>igwj48&N9cy0z}ft@MvaOD~ViV(}L`$WHG;`aF&xGYrSb@WK7CpnHefnV7H(t1!@xugo$7g5sI<BbF%K`byBmnndccNb_7Z|mhVgkV$0b~Fm@UIQ>&-L%uzCV>bVRt%*|$EZZ@Fy{$e{be4Tkc6SFQA25>^*i3bGe!MUkS%=u8Z?xHlpQ)?uHL}Q^@jVdp5I84JXar<U^S}@L9(lt4jz5Ew8C=+EgGouL(B@-i~vRZj~@-)qg186WPC>$J1XRdN&XOZ}rq>qy{@4mUnL%czzRD>OKl1Rlg?IKa_0)aN|!Y-6=?pQ?9cdUva6{(UYipEU3-|FSd2E|ej&rVfUlcK0f*&pPHsL7PtYR}|-Cp9}AYc`x5QFhK0f^2G-hJrK~i=C1rIUr`S3T@sBYbA)Y6e<z3vXHd8&Q^65Vo}P3veG4wXbz_}5?_sSQ6ipMRSLmaBAPS%nv<`c7$Rtd2)imtkH97@Cb3GQK_SLC6pEyCHdH1|kRSm<L@5j2Rh7nO{JW=NfkeaAv@JC3G9^KfV1fkRg%Hvqx@>R(`GMzgl;7Y@4-(=%kO7Sc`kNXUSWKkr2GG4XJj81dH?Tpuuqqxr{%gPx(7_>tiK;v}7a^1n3|s>+U;(y#aEBeh$e=uYyD2(A*)T!)1>jE8)F5MncX=v}hE*cGCo^#T0QnoRYXCz?m)yWC0Vo+f3>R>K1uh^6!GkB@c-y~$=o}n)?BtJj4mdQh@tXqjMW7>oE-}BwT<k(k3FeA)GYlwtQR3J99th=Wce0oLHX}=8(<(<*S-KEt@@Tinc|>+Yl-YS-E^@+YY)72hge00$d$K(?A$?;#8APFd@dB~hM8EB1y)g@7tp;JeZ}WLoY7x&i4F%N&3*j#PTw_1AZk9eC7^D^v!PZ4$MqKnVeE}PZxd<biUIgA{`@1i65a>ie0u^Y_>`*9_MzMBNVcFdc4bFt1QCi)Pmg-OzXl8&GgPG6dX;Ed;(}Qc*q7QgDSmz$>6-&XxH$CU~{jB8Oxo{oU!E=55hx~q_x-p5ZNj1v)$8BJ^<5BKlfZSrV(D{TOI6US{Nd*#~3*QW>gZd|zuhsoU&=66Wz!*pf-~a+ZfB+o2j|b%3X7kN8bNJ4!%I_%2or!rc?~e-9@41EVj@h3?eK&?43KA4&kehr*dphs3O;dxh{rTVhdvD2`e6?Fc6Amn|-zAm(k!lq9k*hPOL$WsJxNqUccl}(`>7K{k6tqAZU*NFk?)C%;7=9+StdKG!@f=e#Q8<y|>G|gK2-*Y&#DI5<(pi3SGF7M$A=(p(I}^%ElV5YK!S)|kJXMpVf~|tnYYmknJ4i~LdXU9psiu3Daco5*GtsX#v(S@>g-I_v$+2Y|f!<Y+ayFi&P$=(H!jw5q%BF(pEHw4^>2T)8Zp>M2ODq=4#KOTK2N9Df1z{Y^gRyxF3(583X4tuzf!f8<QMXQm!`ZM$*;@0uAWip(<wC@{5M48R2FET-mq3YfqNQ-Cgg1&d6Ho->KmZ^f5Q-xLc{mzPLL80rebk``lnstWDUwn&F2zz53Q2&7BMQI(06`#V007>ny=)>X&tuf)0M-o6K0|<XMSo&<<ZTk|kwlxKq(SE(=c7JQIXVL>(9{;PUnz(Cy|2xQ2V8YHE$vdfx{N!D(}Bd#l{5j*k&~qwKo){dJUmeY-p_a=Z_JSVc|VE#HQUvYXFM1;*BK|QC&aZy`n0WZT1A~hCzSkARTPh<{;%kBAsyeNJ&$xVua90CJTRHp8ZYPcr_HK*=_)&Y*aP-Wvd~?oPJf?8oBRb7OJ|_BT%`X(y7X8fiA(7aDueVhm{c7NOp}6$>tF23DyY4~R9d!)`$m9+zD|Qcfg<LzVj*WlE$`{(+eAdcVB5ydBZ9I0z0vV2KRB}9-;r@_Tvru7CezkBq(`&O3Z2JkI)aJjr^*UdO^+YZb&B`I1(&!lGaFww9!l*W9UD580%ir7ja^XL8O%Yj6^`3Q*`o*2g?rXpqVw1^E&KsZ5cSV1R<WZ;lpvW~d!?S%`!Y4yIc|mtC;}!rgqaER%5Z~p?YZ)j2^RI1u+F_*QWZxKg6t%#tK9Mpd|N*69m}g0KI6ON!@zu^smgxU!;=y{ahW?GPI3T@={}=*I9fJSfaR9m_q}#Um7kezJ?Wib&hcx<trC2tUWr@%!TXoDD5o;w5Rs<cYL=wJNco_Pwi|W~sM~hm!RaPgfsVp#B9B6hOOU+wG0hL9mvVy`P3)xt{c|VGdpog)X4Ss2(+C!rZS9jl-3?YdvA)l-5~k3D5JJE^0HgLPe}#t%^DgcLSmBO~lH7Az;y@yR!`hGAA0N;+8UImi>4zLr;sE`K#oJxpv+!gYXHtM`nX@o1;MREn&OYMg9bu|Gd8TEb*4XKBeFg2EI_Rj{0S!96n6L0Umv3pRtfrcSNlF2RGow88THKL~^j@!(gp;xBEXYvx5CX^&e5ad`sYTgQ<13K-1Deg^-2Sax;?20vRcy5|Z!%>yvNY-~L~_Mu;+_X<XI)#D6~4|2XF19FLWpy^+IU4pitAfmN%sw05rVvHhIW2S_ugYk+=%cM`(-Z8Y7AzkxiSO*)$LcYQ%PZUR9eSj)oifYMkqNMdAeHbT?3fb!;rRD3s2=^YT}7cMg$q;5;XCAhs;<9O^hZ-fM=M7`j&pBdl=$^6^33ydp7!%lo>_nq<1moENM*7MbP<M1uG3YZBw(nHCb-m=ll$K=iG3lvxJTX%5A7<Q3Ak2P?|6>w=ml;6D%}D46Ap6!MZNre>A|_=mj&l7pm;^WNaroxZz0BqwE%6%1g{?e=uno#ady3be$9_SD;iPzB=-8G-$&Q!yjPPp-U$qB6@U2^LA7e;U+9Y?uaDR@MIXZvxtAupnZ#q=}1D>2FtYr03r);LF}knOiHAu0Y<_BR+jLl*Sc&7Ia?^~VXXT-rnvmnbK-Mz0Kl?aPuVfQFmwhONg;&1bPI14*s7wtaH-PWD?!*?z!D5K0x5R9=s1BO93*uIt8%_5Y7HD^aBYJ98ca1jb9jrm?j&Q$k}vwLPwvhU2uQVp5@8j;$oVcWfX`b%uZFK2lF=1yI>h5wJweH&w*E^Z-q*-u6?PWE25fD`j<0F8%hSKL%SXW<{Fc~FsVOd~Q?uS%qzdy2*2LS9Bj0iHM)T6vfXL+CZBgrZTI01bkA4<OLBmSf0nR2|Wn0WCU5B^+lEKE&;og%1l{XI;-tU$ej0_-Bk9iE|AV>a~)fAPAipoeq6M))0sBtO=6XOJs_ZPEvRE<(b01kzGU1OdUKpW_|@GCNWV|~LIZHWYM%Cw!QXVSaq)=k2}r+4B;0e+h`;oL?G{Cbg)HhJiTBd%AmC2}e^?^Gj{+4`f&fCM&l7t_m-KJlnaMl80NW~Dp&P-#f_8#8%(V(q|MQ6CXjogDY%0M9niH=B;}?x6+(8{OnXc3Bm4r-$t)W^}YJ^<gIgl~tz%`PyEJ?;Zeq8KRA|6Rt}+6rPI0;@a{F1PAImZ6v{ZEi61(r+>I6N-_Exm`?Y@s%F@ZDBl_yUDE^WPqt#h`d-#>%Iabe=;s^1$>H5t;qElN)A({6#LJz|%{AaIU)knW9y^s#pt%UUdTjfz0hL{0`pke0STi-;|KK^n@i~HebwcED!x{CJ<a^*6Mc{f6MTnON$THQGhPz}5RIdgliwYt*M*3v{-7nJaj%=FHvJ_h$V2|u>ji+RxY2U#fH7g$2r>G<$bdn9O-}I}RhD#A75Wtcy->>D2gX<#Kd-Z|rCIB7-%Hk`4^k%=AoL-Ceh&v&HvgCcsU9Lpu)jFastw5j<^G;FaiZZ~cpI;msE%&1mw53L;U<sD32433b72pg?srzT%E9MZ4mNdD=uNN9`a^vAyEMrGqljz_+LZ&ubR@(bRzr112r3fUc@C$cjjJpk?zF);)<XXLCbLl;Hw3s*c9NmJtg&l2dPiAjLo4$Qrn0mAVmasif43V5CSp)lL?XlDm<>YF8Gz_(6M(yM@P1m4WUK^i0vQ)a0nqTE1&i6y-B}^R^O>AedPrJNE+%%5XG4c{hMS>b|c=&aQMpot}oRU3C3Ud>-YS%nH6^9N05Lq*uja<CM|3#5K5nXyqFJ9)zPo=tlWXygA^RphJQ~QX!D}`OtixZWIPRsG?JfqyRRJjx=g`+I5T_65sGd^9gV6^BwjyvvB4p(Ba+$F!@e{oSA{?F~#Kpngi<tf7kGt*{-1KrEB%zzltVIBEm&euxVTNb-Jx>^7fNg;by*N@R9ew#RR(Tw!>#5#4&+<$J8E$zn&)#1Cvk|bLq&*1K#9vlKEQ@_4HGq&Wsd8>}0K^x&B!>A^N6T}w*!o8<^v{Y5{v4gwt!mHVtw8{MuayL&2I>*f7Iny8M3wrg@LsO%*e(RM8;uu^6bDFHMofKhK;)^4>oeq872yJ(1Y)VG!QzC<c3d!!h5gE!4eVyv#^6b-sS}!zW)r##SU9VV}x{z^+&9}*wLX_cbSz#6-E3vC3J*H@n2&3tzEIhO>msdFX2iATEn!_5N9}fdOU`xtoh0s&DKOa-YW{wa#;-Z$7AWW+So93SRM0j{9YBNvo*i5ozAyX?dU07FIX8B=Z@B5qyVMWO7^qdXZJix@+3(&UPySsv{E_{rbpQU#oZk3)48C9k3M5Swad-7bKs%_V<v3Sj&KI<?m(ehuSY#&2RLuy0lF~ELFCu>&~hwY1J=CDa30g?O{O{b>BbbT56nKX32%g}{%HEQzf?n14`2_N}zxu!`@+HCz<f_<0QG9?!sq_Fl1{|yph{ov~3iH1-YSDBpfe)&V_GNx(vco=P~r16;MuYD1!mm!PH5}zL}It1J5fh%UhDDE1{qcjy?vrLg6na8Gv?5qzdRb16ftm+=qBzU*b3yKA(t$A?DJm!@7wK9&UuxycWoDRzTa*N{=l`LYX<SpKk#>YA)M0P(Rortn}e9laO?U4Y+5=q;SuyuX@FqwThf!<z{6}p3i<qe3YGGk5Xc}zYO<cCqgdM2yq!&F*TVWgn`oTbS42!yVf<p#yT&WVey6e6R0*wp~rG`ftSMj3`^;rd~R8d${m?IN}9b4=+|+-lxb-VM6i?2GMN13^?HwMsEabRLf9q~lkulS{vLS<t_n;fF31o_n<rZ%_}WEr-ZMv?K&^OREUGg_u&F@&^$cq^yVOHy81Gb5wU^e1dDdXZxtqegvW_Xp<)hjamxaR<kPvU)c7GZUfvrE-r7=Iun`90nIx+&p{yUX&MJ<`C{=iP_KP`^#mwtY*dHtAbP(IGqhh0tfx!?AJpk@j5TelfXXgG5Cr|c)H>oL=m+~*^K=l@q+lgK=%`J>!en8Sl#`h|92#$I-89(3l4f0*t`c}8MDWlI$NUC}_Ip{~H@ig&GZq1y@}q3!SpV<}NB~F6&-A8cpxi%yG1KW#r#Br$a~GQ|YKqoN*zVX0qf_rsPy>g?L7vWFYM`s^P4@%dkkg2(4vW8o{tn=ZSnQ>DX4uXI<ffnnNv(92-lZxx0Y_6mo{&zy^7^W%)s(xC_&v@%k$6$;h3!WDUV15|K_$P>XH6(WX{4(ZT^9Ze?pF<<Hc|KZl~Vq>8Ur4Cf+aE+zb)i~ZUIwb6vY;u11$E?@BujFwXS8NLw9ItjacK;4t@&?{7VV*ja@f&?Ch}*^x@j?I6bV&ySQ|}6Hd-Pw5r{wL&?G+k&fsQw@YF>%NWR&!@27au&eUy_;@Y-x<|V=jk#_gWyF>{1Q9bd{ukGmOs#>PepU8ej1bixz@W!ax%@Jl?h~=Kw)roBI<-i)fz$xAeThHjf=-lZn?qi0?I-z#_0v`?mYR)00vh2>m|pc~%%dm;jOf?(6YITqWcfDs-F_zB3y%IM@uOG>W8=`tRSa!cCIO-PS9?y%yol|wp$8I^kKM@|VgV=%xG%~3q5TX_i2?tgl9%Jq;11`|PIfr29@u?astR_y62{c`tO81VOcEW)X?@7+bhDq*9GYb2l@<eXl2Ot1fj-;6G5S}GSbq*LX#;Rq%X$Seb)}7bVCA8GA9DGT$!pKZun$*zHSrA^UR1zSBgeidx(ceaHb0{xz6huIR^<&tC+W?GJUI2?78(1qtMRK-9Vg#UMKyh{dI#Z@ss7G_-+%_3)3eDEC_jY<SpZgTHMUuxO?P!V5qhKtsNrI0VRezi73cksxnIM`Q7Um(#x=Zm7ESu#qQ{n|tLmdtcy;{l&Rgap8JMQD=pV2<Ysdo(WEi(GrS7Ya#L^{LMGOOE>8vhgWmIpM6f*Uw4V6NEj>xng)E75>kiQZujA_&{=t!Gand(B+B6KB>NV4v1HUw~Oe0NAOZsC2jJd%749?D<@XT@AFspo^Iqg#P`Y$f9Ng^c56L5n%*HrN{N2!JvUb+Au^!LQTqU_haBbt%fOR*XQ%N0=+^6%}gSBx!czRwUvo+k<<78(5u29!6XH;6WhiWtKRL8pCL)w%Clc1e0ryXtAFOQGjOK@pNVRf5WfjI24(fiz2-@Oe126<*nwdPIF&<GHh{Oh)<QiL{t<VHsY~qBs|p?ekWZvD_MgTlo#zA;DMb$g+Uf_f%-~o!^(m&OS__mU@=2#;t2Ji=M?O8JN(vOj+EgcXhqp(c^$_Ix(dlUmOsgj@b2Kq$UPc?_=2^A9%+y6<$E`4>}r<&k4ds=yL?nTUI7KB!PTgWoijdl5dTGS{MqO}X`#4u>{MgIm3<}7cyk(Ij=}MXD$jtIeUm3VO1=5`huVepxYWM6X$*-%0IEw-0v@ikt{lB<g9XvseG$>|g}~&2`P&lrlBF@7i1_qH%(J`YP+oawJq9wVxzc`SnFY}NydzTyVYy?MC1V>u!$`(xjFjOBf`4Rwu?>syy>i?EbNRhOl_v?WSi;tmvtQl3W+kRl;2a|q*U@f%QQ_x`j|r&ZX1wUgzW3-MU9it~BlI07de|SDY+yqIY~JS;2zB^2H2BC5DOd+MUubgSI~fIvo0grE3WLp<wqFs!!TEWiP9u9x^AmlO9C@aoth^{vqCbwAKmQ^){;IIQU2{3SYwT#(;!y&68FVo_!FR$x_EzlG!G+$*l61%riVr-8!ptze-?k~5jLBb#-}T`Qs$+yy?}GNeymZKZL$8Nq^#wk*k*j8=ZQ-|BJ6*lcrMMpAV^wX<g%KcV3OpUR%_pen>-`lt4gxXI8!qo$hAXcg`igyo;%^p;^&Pm9Z9;R+dOGk75_b1Awfe2$YSB7*l-sZ+I_A`Mn}~G_axL&QLU0D$x#rlog03*2HSf7PP|7liMR&u+;Wtxmu7_gy_I$9tI?7;EZ4+BI;{QOu%qP@&<o7I<g*`sN5qREf&ZlRv^A)zERyZNt+7kvbVCg%!BgVS#FJ?u4)RVYO^eqZnH!@iS;vN1?s-#*zqIGT)p=#+>g+q&+b=`36JciQGBv*$vZ`VL(vW(?&6kW~h{9N0mW0CTUwPcIXCAs9UIDn?3w-?bp*f81o)u0I{jY&fdrLmFd+OVU|Ok!|+-TUF^dO*_EN%)balb2N>3xmO4FXJph!at~7l8nMhP2>DH^fkJP+;p|?L51>2Glf(yz#Y8WL^c={M^GSVuBG#gIs#mPb=kXL(u5{#IbpMWO-tJ_iX_*?eD8Fc)K>y17=bdH6YK?ox6f{s=tPE8WBhe-3&@h8U_)9s>PE=EspvtxX7<+e<^}&c%iobFyaovb%fmoC=wISeUa^Ssa+PX?8|2vjL=Lur`!F74sdz4ojL33)E#we&rmA6O4U(T}>u0i|CH6KfIL*w?S#j>Y>7dV?3{K0=DL}NyELjY~R=~`0ERn^UZg`21ej`$+D5&=w#@B9SzOQ8Ur)^1>eH^~*G7W~Q`P^U7`jT`n4}6mp1`<OvfVA@t%5{CIgUav?S@4aiN8Z#>GkP}gjp~DL{{w)ocl+x#4i*TwGLsP4RFWLn2es$R#UyB4O(@Zkuv2Iz_qJ(%anyZ9ArnA4gtU`(SHPl{C_!Xv;aJ}6+;1h}V>#y$6cUW~p{XWn<7n-62sIdf)6(>n4gVCg>-$pQs{iK+{ogDQnrRJ7lmK=577IJ)q3B^D$z);*8~mGFScRLMhT^*T8u}ooBFg0Qs|EHm?d5k!@$ETy;V9nR3~v_^Z4u2XBu(~v-^7KiA?adOXbHhjN?324I1=l-P(qonFd9$h%BLlm{;e(YSjRwe{pc=6N7AhC1M>4kPQ>PXuji1D_M^2{FznCpf0*9qwB6EY6JbWx;%S>VFI7>C5c6d0>dK9t1Kwz2`;++4v@8&0)vD!}a!r-3$<~UyO<=A?1eCj%kzB_oavn!&+69Hk2Jj@@S_*W1-|Fj}P+}33uxMYuSA<}9pJVUgt+W+=vm*(@I|PmkbQMnt!5l#PS)lZ{{iWKdwKS{UByV93nHvho9jhtN-DusWWkK@|(X&g5UE3R0+BKgo^bjVnGh9xPv+O}`$%vblF!*?bXlEg9kCoyf`aqVz$2Uh>D6=m_WD9dY-+2`G+Jh|`tRLgrQuN?Y@COJ@PwGjBq4X8^L-QT)5}Sh;$bBed!C=~`C=wAH7HI5Nr(C)drhbH`YL<*hHR9Xu)bD{(>-xv-`p`&EWWiU{UJiPWWw|1R67_?WkCh?mxd%<?Y7FO|gxLuaG#=v`y;Fj<4hW4Vh5WK>+1bH^Kg0|elH=0PbD?ADX-tNy2SFvruFlvsv;juXxcaDz*49XyGl-|;+0%Sf0iBc@7c95(A5gCHns8KZ(eln>t!HPWjY>RpC7u9+f+*QS9#E}F66#~-I!a(G<0y%Y$TQQN<%q;palfpFLh`7oACh3+J~q`|0??LqL?wa1bR~4nsw=fWz;%KSG)Crz=t^4re+a(o+ivBn+pQow+82P<HDaKxCOxTj_l-6cRX`O;sru4UOQU6Q%S6%TAL-PDOT`i_WLKY$98Y)4io^iFC;N$Gk|eR_yb1I;#vwy$ppayD6vO<IE~G@7H#P(z4Dx3EY}o`sYmjsrGaN&QDrQMX?X}#_baKo23eRH}*Xs9xZTZ(d{@F7Cd_x^0Le_Q~KfNZs`(z!5!3A+EYa5~uwga2s64&y)?6%(73b@2@LZa)16BCkWHjdA9vT8P78&a)<WaNwXeCS0$ocvlpm;~6hIUh=hgU^sq@NBEMlnE{P%Xm^(pRZ~7_G!xlsz=I{XMhDNQl{1h%=3b~A!QoA$W9VhWr7-VTa_tZx5PmAuf_x4t8!sx5KnMh2o+fOW&<l%nVd9@DC_C*gxU>ccNA)`Qw}Z!@ybZam@m8P?=hI>!E!<S4@mti-%Tv@Mo)~O%2Ri%$|(9n>p84#Rs=Q@!IUURAI#T^7hw>>Vun$Zt$RgCVu4zRk-X4I$~ySV5D&pQ0zi|^3ce(iiB|?lB6LTk*Czb4`VK7oonQ|SRsBY_6HK3-N}=yEYxReNWZTg;v?p${t|{F4^%kBnbUBV19WhJ~P#femdcNeS!!TI}KZ_5M_Ma?R4f^UPNMJR>5Z(XBnfN%6>M#v6kBP@T#cP@!QNY%wNKMa}DHuf_M4o2<t#Ea;naP<#swar23@(l(YU(yYy%}dBdNr{44s^4<W<Cy30|s>7@0(D=3X@Ki1O&F*D38GcB8(t|Rh6MY*oL{gS~aZ=hK6pINXLk!Ny%-;u&%oHUte9->AkUnN}(+b+f-;Hq@jZX9KDYn<7<TII(XyRN|N=&Q`B`mf_3&!bI%Ym<89K4cdPbPRCmva==b{W`43BFY#UwNs=(0oyt5Q3!6)0E%X5BC<p#DEHwuOl5iR{61@Qcjx{ct7nI;L|qd`A{VzKha>8MhlZ`2R$<seBDp(u+b1zZ%{Y}z&!Hx(A^U@@q4knPIVL3org3vEF_WX@c7nB9>p(;c*$eqn3G#mSB@Kp5s`GAhT}>E4VL1b=kukq$|D=M--oPja%bwMAxUQ~9pRl6HtzU58^|flwc#Zdb_0+{mTLys$Bdj9$nRU<$E$3~0l(Z7*$2F@x<(TNmREJvvTeyZ_)SUuXrQT5v>yx`p4T5ptDi<(5K;Z99{zo{BGW5=qjo7BKEWzKrqrvzr-<OvWwTc%0>H$TNpGjuf1VTgcH@4&)nM;-U3<7~>KpKp%yIaZo$B`{?4`hig|o@@1E*a0h=l<B?g8@9r~bgZl6a=ga&0rqpgl)vbVr<KI@D_(SO=$O;D07+!))ul;(n6h7E9#*A~2SLUae8~gbRUC!E<M+H_o%T17@kiX-<y5!St$)Z;1I}{UiQzV~sO-SSzuu;3uR;_;k6{pLvN)WfW4lNoVy5``aCX}Bhc7JxpUoKfaVki_dVy6Wpbj{&bdPA)s3mMYIHD2r^Uly=$?mG=dHjx@ckox0@NuWxF6yZZ(+nV95gUEzYn5z^Zqq6#q7gG&96K9Fdj3a>HQJY4G(1PJD7T3sc`Yavh-P%0<U{m59JfvVMnhd5o<d7j7RDaGe|A?i%s$KuoC8C<?FE<LK(3sahEkqR0s0xIAXH;FbpPW(cpChQ1M`|?6Hv=TM1%hYIVSzEK&X%Dxs`Y^!jVh2BbJ_NyT2;`bC;`jyjB3beR3*kxN^Q_cy|)AvD@{KBgNIbLEYW{Z*F&dKkZQ)Mqxv3!RI#|L)<qS{$eVg{Pl9bs9o1>v$RDo_l!_Yzvc4PIRGk;ZjZ|-S#{@s91)g2`Ogy&jN1!B`x>H>wPm)Da4nnsQ=(zBjElI6yPdA0+swCW=0MV}{fRkU5puNXbq+(@0L#0xCLp_MJIi4OIIHI`Fj4~Ub@&OltgY9RsUlKHVor+`LL#L5&BoZM5T=*;t2pzSCIqk$!?0k2(_<E~_tW;`Oyp^2@rj6*-RmhldP~YMm5(!Cs?RVfwI(z#$qiI#7^=UY@z(`AidvHLg8d*So`%5eU-h-x5i|Bx*BM5Bd#4j#z)$^Ud_@Uw%Z)aJO7P3`HPv9jO*$EIUe$yfl0&R15-6Jd&AXGH>fsvg(Ay1-HxR7!<Z6~!xMw&?cYqUQydlD{x)YKq{3F50?5b&f@KhIM*Gt>(EH%<!mUcCA_g2I2PCousuFc<JSKg-2}eC#ixhdx2;O2#XZ;CoYsm~V?u#<VJWh5tStoLCnt3q7sB%*gscf&~)R?^aTyailb*2U&|q$y=)G5?ob@=HAPb`duIYWmO>v1HxZG&flT_cQP7y6Zg+JP8{Rdh(x_Q$=<^#Q|L3MFi(kS$y>Z19K{~Dm#2R;_>cA^N#7`gzz&N{Ho!OwbAKvY2G~JP%1$LGoZ_lx$DdyA`&5O@<(Aa<yN;t==z9uG4phA|d0B+VTLS-rl4g$0W|MlQ?pM&C`-t6b7Uns0ksqpqYTBD-p*?i427TeYVSOp>oW@B<1TS~q5JTSFFlorgwrALg9c=reqrCUbl~~D7NNRV)o4CRt>BKSChLpqrGueztX}=~&bo1}>{zhY+=WApm6DXh6{R{80PuXcrY8)0~K=N;(8n$riKFuf*e-PU+bz1~kRvnVE;dFk}T0^o&VtvEy@3U!#y5Sc`;FPucQFjb}#q=rr8$|C0q7zNz)&kM=KgDGw_FK#VUL?1xT*l$bM~ns2k?fA7OYsO?7bF5PqU99`g`%)6AsegK-a13^ub=sZkidcgf;B0Iu6R60xqSgPIM4j3>pqA8o?Fx2H3p8eLd5@+G6x*isL8_$vJ@sQLg{T)A_?({onlHPq!mgk&Py4eSdkDEciBxT-K$~pxbiO2gbAajXv|6@?-Kfa1?^EhEww7n|6UPA)Qah9!L1JK<yega_ZWuwSp*ZPAzD(=%_FyYWD-Es24T2kGzn*tPT{)`!ma1*MDtkmBL&}v?j30uIhuR4XO0DmRk3W>Fk_38bCEXa)V=Bm2`ugA;^mnCOt99*QW3v0z^ma;uoEM*NG_nDs%XiQGq5@iIu}N4t_8iZlqN9N1Ibp=LEDg(XXbd3Mcunf4i=yzJ=Ac=F<iOzn9;f-#i1Ewq>7~PQ=%AOC3@aA#%U7h+UFQ1;ATLyuTL@nAiD$-Ti<bi`JtX|p`=%T$@G5EO-Zos7lwnTo!;pn)nT+e3lOPI9lA%-=xy)+Z!Br&2?LGktGAjM%*FIn9DS>Qm05KJ8QX`r=V0n%5R=+?EOYr~p5CPph}%i+!T?36U?!FlvCp=Ib-ly#B)1f)pmzKD{M;qVi7M0P;nO8o&RqGs{z*kpv#iV#xgPsG(F<QUFctU5r3mC&scY_!J}L}~h&B0H&yBE_`;oI$+Iy&CphhRzu@%&rpJ9Pob^mU|Xl66qgAA{%14To9sAh=oYOfHoGdj9#`NrtIf~K?jeACBb_ErsSJ^6m;4Uh_o`p!^iRgYp^VI}`FLDoYj^93BCc@PO0xg-V+;^*cTV0Mmj5V=x;M16{qMmGi7p15fhY`#B84`G6LgK7dR7)O>kJ|7r#|7`Z?r~%<a290oG{U!T6?u~G!NXZ)#z6MJI3YnM$3Z=>|*7cXV==BR*!#!j6<Dtla40_vF>*(KQo>jLCXKwPuKyvxgHUZCO>3}dZf))^oMBG@O6^i8wHQJ%{LNiM9+}lxj*zrQ4$oRjZ2t0d;j8{9Gr&eCl5?D(~5v+|-`=cJ7-99(>st-ztVrsMhjG#tKu634|T8x<Trmwpe$V6LU(9P(sSfQmML{<UVEhx(m#Th(UG>^+~)D~S4BGILC4luCSN#`H5FWcp@9N=2f1wsiTjMh8i@1&^n$U&FD_r*MGB7d$)c&^oODP;9`>!AzYX`+Neek`J)QLhWQWBLPz^xAb@4PYlW1EcN@R$-lC73&qq;rhW9F3TFrh`}(2w^_eMAoI3*x!@)dp)v?3gJIU&2>1GzQb<kv7mT3D9P*gMa&e3i2r#dei6HK2Q4p>5dss{Bo3YdTG;jIn7!%U>%|(@X>`*Os0hgsDu%z7j;b69-N53s6-R{U<=NXW1C02<o?%f&1Kqz$gTnr#uN+*=)0uMF7%`#tVPEQ>|*mx5Z+Y@h!6otGOD)p6@6Eo@eF3aQ{^#%N5o@Lb{1^Y;yr5Y};|6%6F>ihnRg#Curg3F?<;B>EpH6P$Li<{xh+mmdH<VW<12+1uOx<7#S`IgJ@xSbl1HE2On0E0e1oW1zyG~ux18~gMlTfxbVI7nLPIRw?%*O+3D=VNvBs6(!vS5lNlNft6*i^Pzn<9l~5TD051k<{L<^)+N9%y8Ro<ygmWm4Do4iudocR#=ZOU-EV8iH}NFto2BI)02FhsE7%^DIMTQv3SRz9=1^hU-m#N+g#pt9@K5Q$n!9rP<Io{me=Mv=yUvmmDC)w8Z&|(AqT|3ROG))oVt)goZ0;cPD73rpSK7#v8WU4=CQ&Co@`k)pAZzO9K}(`PcI^3+F4J3o0EWhAcEjjRn`5cW3t7XkuuqdJp~Z$;*(p!&9bQM`uJ$Qq9nJ-b3Z9R49IIE?A)aR1`Ii%q*UqtW{w2I{?_E%J;$STu)Iij{c}NXbKo-%RwKnLvN#MGefZG#k}`9MM!#ILLVQH!k2Eup8pv2T6CLAf{)LyV>Fhcp-<%SmRh+BXAEDJ32t6_YN&*jUoFmh$^IO&6`HhoQHS}EAlYm2xg#;suoLB>L`H3b$+9)_9#|_J(O-ZObl|6D;Gsr*|Vmc(#Ku>~<rxHM1fVy`e72|icz%7QFiRg_rsn?p$*NJjAw32EN)X${Xn5k(~n$dLxTCxl^x7)SO^2q**G~|pMcHDW?`X~2ZPwT-NwWzTmA3#%O+?&slFD2erH%eW922!<DqL0$lC2{owT=-tUt^HmuN7Ac2dgjA(_=a!L557%kQ{;HK#}GbCV(_v<M_3o2@G4<nIL-xP+1S<0GEs~l^B~s56VZ&!`0h<yF!bnZZjswC>B?LhnaFZzSBr<^4DVz~@z2wFA&pE}>a{p4=8&CxS($%12r`qpk6-TB1l8gDO4~CA+l=J>XCI~;rgvKCfWv)L_Ki!kOM+}?*p|OiK?ff!R(|m>V#nYwHV<7ZZA_i61nqxD4W-^B1#m^aF2+FbiddPxt${4ut6@Qweu<>>`>KFBvY5UGC)w5UVj2yVZa5O@XR5j3>!YKI@}g59WM*`s^Qqi99K4fV%+pNX*6EXqQw8B7c7Qmd(R(z%d;WqMPLDKlY^_+^8$?`X=G#$l>`(i#w3>ENnkC6l5uymhXO~c1#zr|}qURF+`bGgbxy7$dgJQR*Hm?{6<+IO8I@KKEX}l+1-SCzGGZ+ppf)LlFv)gJIorXHmonZCkGfwGrpEI`SZv|$Bv&dTTfW@Tz5qws;q^UUk&y3`dPx6Y$Q$DLv{!@w6$gc&Xe0I?66o3q;AGo2Q5rT4BUsyi(2ZQ`F0^K+w<<+Xp`R8YB0e^5eYB4HXv%Q&epF1jOtm<7_Kh~naiWS0OIPSHxeCTMA9a227wsmS?YU={o5_)PmenX6gT`g0gE2?gmi0Gi=$VFpR8MA>~)J%=dK*{ch*9I+VfUlpn)tw9iC>UexahyKgk#Jsz+467%aya^<@D_u%@ovZLL)wGay;=~{HbHgs-~p`^$vDCe@}aQER4c{Bt)oYR)Kw9i6caR}c`HKh?7PU)Z=+`(o(~QLVw?c1t-tbj<JJ+UU@Gm0u+()E|0rJ5@)$zI^o>K@(ppcUo7ul_pvI2p{b376g0w5*&+&pxQBIQOons3eU3)|x2pDhKd+86r-eGaY2OBkuyoZoHz;|wwnFRlot=R#5LR#zyTWkW;8nd#Gc!2q=K?=V}{Uk9>*Wj6@*BT&~1n15Ud;S$wacp8_SY=JnL{F<c<`#}WA{|>P$H{PtcbG`HGCmvsa&Mx;286tm%@dQpI|1rK+75Sb*M?O}+=k<g9D-(F(U4h={c$ix#jQ3I%p3hII2Qb?F6-|^{EA|5E~f5}ravUbH)i)uo-pap!#NO63yGgSyv|OK0YK;(_5;Nnhk{dy|G_I+JaYFy`<xWwV+WNCQ{y>=dnR3<)VKLnQgn#$4z;{~LLrD(fDr}6d1G<;t=0c@5Qza-PzZUqo*3#Me9iuzu93cM0&g=cGNpP%OixSWgDt^h9Ee1P{v{^kAL?DR00S<p_hZMjZyW*iR$3}ln)doz#C0puX}&<q)#wwZp7Zo|{IJNomqr$L$o|~f=kdpW*hes`k-mQhD`oNx?WM8r`7iPaK7qLQ_5`PjszU&vlK*N7ag;@y`@seoGZ#$ZkQ8Ov{&vE3j@ihtzIS!kh$k~T@YKOrX%f%TQ{b^W*kFiaO>2DjPmsR~QGmkRg7JV%bzq<6@r_tKuHDiA)`_^@H!@>@&G?U|lJc|QwKRf_K8JO`Gwvq6rTYFb&KVWQRQ5~16z@JC{m>c^P<_Y&82U}K5Kkn@3F1WF*1DS7jcRX}yOV}sgxX)Y{hIejKX_r2bBSk*LGBtB7fw7L(X`?JVk5Hor|qC()&ki#bSV3tVUbD4#2a#&#$Nd@Xv>k1KhtLC0BhfI#vDhw_M(8V!oy0&=pa#R=PCwx95D#kKi0!D0Cvlc)BdL*>xG+Jf&@Oa&-y*4PwUov^K07S+;^Lt0Vd&S?|>I#8ANN}dZaY`w<KdP^jf|pe=3y>UHzuEWd@~&EE@>ORP`nKWhIFiv`~xFFN(n~Alu;5BouN=i&;=ZfavioGcvgG&l+~peYW114<-}hOHGT}d8oBnx?fKyUxm^JEd_buenbVmXcxR5JKUsx2sd_gH%@r~QNR2X)Dw}&3G-qR8SJ7Af(Db-@HHgx>>pC+GTLJnTGliBBDA+Wx7cA3XWrB9A!Z|-`EUE6V2qv_50vL+UVOCbR+0GVJ5X$5UMsh&sT+%N$qVF}UMNtKeF4*XluHn;(>Q-hBR~~xXO4-HZG1zGf9rXZcO3x*ea{uU4zF}P(W9o5e#2n7Nr`X=dP0>Vt=%ANG&Xgq0>abH;!xDsTO}H<<~eAVg^nT%QpmO`s?gc--TEwr*tzvt(*U)u@8Cy(ys{UW{EvykD6YEl!DA(y_Zs;o2yPVmZ#H7<uZT?{9+Ww>*j?}p|J1kFiniz(J@a6WI?7n@+7XDSbG8Jmn&{<kDVklFqTw-5r|X?cJ6pnZp-#hKk{sw<Os>M;SqD1*d{B}Ol59|7Yh)V~7cxPCrXgcy=Y8H&#4175z_xRNfGx6XHv__PVri=Uf)-UzWKJa7;+9qdsGEuh6y4>J*Bni-w1EV2GP$}{7@_OSL93Q$4o1)e)Z>BUEleyeC#C9JSr^nuCh}Z-!nK_kgD%~qA$s9$V2#D=o0`LbZPM`)%fjsiA<ccYfxj4=vrCttFRYKVx3{#eEU1lRl_K{Cl$?~17URy|xZb>9K6lW|#K*HkMtK;ri)@SmXiL}V4$3|v2}M8ltPkcI@j&)mk+~M>phta_S(5Wr7!#RSjfSOFkPcg`vxRH7Xbk(qsB)xLC2*Binv<#D3pdV|T;buc06VUF&2;Kc#>qL=>YA1*n)B^8>Gp{6qwGi)gcJ>O*l?k}j4kkZoTYVn4bkdV5atsboINl6F9GX&!!#PPBNM8j_7OZVQ4a~InXbV4ew{ZM<?A#>68T@rRT<GcRrJgTmw=XOw*TLZ#bea4?+rSrp2rv>q%<j~LEC|cOlVv>F9FN#^jHR+)Jf3z`w}~$mN>tB*I?8_(-VAuT<B0@f5Nra#@sGobjP_*Pt>Lcz|#@Ae!}FE@T*-SdGMl5^|d8hLvBAiNuzTZ%+~pJfkHsO_6H@m1fog}IS5fD`W<+~Hm<mRZhQ-W!g7Vsru|LqmtA+MO9fD#^WGGxiH^<8a4K!ffh<i8&Yc@b<s^$*EC1%~31{|N(&`{9A1edk^4C%yhZq>007g6wIzgrqUIR~p)Qb%8cAz8lOILKymm9LO1F2FOpmr_fih6wb{P8SH(T{3Wk$0Np&`aHsv%R?B{;MJ4*$+QwUr)cW-O~+yH#WKksjweLosfh-L;reim=N3ByRGhEPKySndi%UcUwDne{k~0NvOt?MBkOG|PmHNjOBLx=02XP#*06_^jwoSeo&jL128IgEG@o(<<O=*!BX&dIYJ70E6o8}5p;iY0up4fjJfGSTH?C7=lC?r=|5DX!uQNPNa~W<Qcg3$8(SkP)ezTg7tg7Vxxp)@GpHP~_LSBJBa)vk|MMoBoHhi~>iI*n47EHo}-UK)XxGt(^b>A{{D?D={7#Hy(?a(0ToBhA0r|Hhx<@?GByK*j(k?B%USB)XIa?xr;Az~`qI{+t#n|+~Xx+Fce{-_O;1CoIk`C5CGxiXv9glL@QEzMO)m0$f5*$v7>;<n3&$63y3Ut`7i1!5w@TADhR)cdu+@*;iEye)*JLI(LnxojPXmTk#U2*(CtK)ddwTmDK%$L`k!qAzM9hS(3*sbK{I6BJxb_QMQuSXZYQUcnLg_p$Uh+unRpnA&aK5DEl|tcHiYP7S`7T@;{-7)|7K1tH_r&oXdM{CpM6a>~yG2AlpVydaT1qO^^hO(Gon)wEJ^_{Eu`3y?lN%O)y36M1~>gU%d|6gDL~WeT@c&;i-1>S^y9vx_|;V}bHy2Q*Ug#lnV#TC2xUwY0pw=a&G{tk8HAY;KEss2zK}lZ8{wcwhpi(7qC`wx?MF)RkRm(MCEDVMT#W_oeCWJ}nk$D0Y(j^53i*H4)A~>Sj?d?Q48rclh$?Qr3hp6Ol3`2=?RSRybT8ak%e#e4!WoaO(w@){g4WL#v&~Dn;8#u<2EXHAHa@p{>A-P(NzpOD;B3l00IF#vuoi3)k_AM1v6_6~tpb2vSx4a;C9@^nOf8?)nWF&JJo-0PO$=RA$^nBPtzf4p=zQK2mLFR*@z<_3RMURfse;zR;Fv1rLLHILpcj(a$EP@LBByJ@sqx+qqlk#m>fINk_H3!gb$?jr^@7#&3mysXXO?5fn30SUH@)k4c(oPv26GBSE!P+S(vx1+1_Hy^1zZ=5V$-CcpvZB%`v_!Q*l1%3z|PH}0~dw6x!;{o|KPyVs>ZqJ*rLui8VYCI{1MgZzMh>q-1!FiZ(rg`f*d1i>*}^g;h0Da3AIj3v<_nt1cmVKjQP+HqZ{FfE6%gLQ?gOn}}7KmAtFc4mU2+IzqeO$4zr0+G4w$~Ykq9Pt*R?BgXOud0^AfHMULE2SaUc#T{mRwOHJHwA@ne%1uQCF3@+Oy=3(Ks<O$Dnr-tAaJ_j)zcfF!bO37gb*C~njTPwcl(3q7}H00QRaJC`F;bz6%!Xc9zzt@gNYk{B_~`*ra9musJ+R^3)h<;rl^v)Pejaz_LgD8nC=ksd+9k7XgMFNc`mNoDN2}xZ1Zex=CAiY{jKqK&R2;Gf>e8iv`OprD%<&lN=?}E{o^9t9DDk=*)glR+ntp_6!#t}R2=T;iJvS~jim9_{tm`tEy+u;2l(pMO(4cKwA)a0;0+8oztT20+-I$z!FP|XbHb6Ag`+RGa)VxO_yxR?BA#)z_j@0o7pwg2QxfE3nKg+W4-`CQZwzhjI|^|Z(-wnIMlcdmYLH^1UhOCX6XNd(I91QTI8x)1%;X)GyG}VYJ~!B?nymm3dkG?h0-2J=f-)ClWQBq~#k9cdrMU2Q?L4QrBkZu4v!A6BXT+p#ey#8>HDw0P()2mEkmxz~yDc@WICMZ)7~A&fD@%e&c)^+uKeMlafe}Kj&B#2&vUc3N_(>c8zIJ=3yePc@!vu-VGP27N$#_fNU=12LP)f#hUK%-XNL3t=i$PI8^5A3^A{;2vId*M#%+|8Uf*1c(c^7BB7eQb=aecVx?iK=WZmXv|tK>iOQpv%yE0tofJ>Pl<zt_a^ow^5fxoeY1C{t2eE+vDY4cXaK%~JYOjNUBXe%TCPCT&@Kgt~I8Fx#?OcDx*SSfTWvhZk=Q^(lrV<#O)7;^{#H_Jz_=D{MF8SpG93|4@h?M`=F7tU=D*gI=)Q0|P3~`X56!pab%~GC>SV-hPd2-;?8%`AEQ5$boEytJ@7ejK}sCB0k?K4(RQxpRLuw=>6_xVIenCfchoWd_@&ak+-wZR4IEgFq-*&{;PissS%;+n%qs`TygT*8gW(2@=Noqq69573{wvrekA@zJXsUeFy4$yMSu|coONb+F20pH@0MSVU!wbcHAg9i9uRk<k9;3p-OKR}9>m@BHd+Fxv<AlcY=&!f#xG?YnSi<-kb89F`T#p;a+}vd8liSBaMLfzL&LF9NgkECL6jg7{5<hFt5JrHVQCq-Pi7_v*Ok;w$r6!b?+pqzvCXLC_Meg|tQV0@F>XIO$f2K8rOSdi)9CL4$HgOc=P?dM4}>}}Xpw3gG4vR930U!?fUAZQ2tZY_>=ZvmD>$~bEZ}8<%fKX3vHI(GMqC9<Is~IdBri-CpcPy8Ig>=L)pouNII0h=oq_Nh<m{Q&uSEj0URO{m3Y@%xs0`Y7R|zxQl8aa(w5}!Q@QT%}D;QuwXz(m1Ste&H3kgno05q8<@03bUHtDvQRUWkUY#tr;)4qS!hS~1vWUzy^XLjwl9G?iK%;4=%Utn6Ba;mSL9SiC*3#J7{9V8>Q*=UCU3HcN9?;&CIe?<CeNag{g4aj_O*imi_K!t<_)?BFp#$bkE(<MMe=f=dl#F<;wUmBuJ4)fIMz`@v71O>*<NYuC)gKGA-FWgW#Dv1Pm+UHKjn8*)9EGe3H3lvi??tiwy!2lM5)75&12K_=4j(_E3l7K?fBqzi?Z*$tnoS}k&58+{I2@REg$cHFwfHYKt_>INqfjA@YwQnl*03L$3_yFxR7@aVwILaF0(W|zrMp$aJ**|Tn!qmTR^QXW)6~2IJ#0&q32vsEI-ue88+N!jexK}?5ui*J!E|JBuw{~RXg(m6G6fkQYt;_>E3^f4!gTaE%h#|)KFGX~a=U|hR<jN>RNG4r^%WOgd8@WM}3C^alsYF&mpVi7s46JJPq~KdH1i-is)gPf(uD^jWK{Pvqdpa$qj~0!GidwX_{4mQMDoS1-8ta|NDatJi+_4S7o39fO=o+c$*+|ty&5iL*x=T>_IAunj!Da3Y&cYgsmj~XCz^FiCh{E7Lag^@foO=72YO$&5HrzZABg}mZUgG{u9JKgSZAr^@gb=-DF$87%lD$X=xHhuV+I#7}`b-VN=;<lNfmi($^P)U=l;&`stTQri&M|>dgKP7nEoqe=br{F-qdL{^O8!QqaCjlFFP1CilK^Ka@o7v+ZnV~C_Esl|jEqf%5P&v=b<}JmhHXAhgs|o6EJsO1d7i4J^to+E^VYzOabb@uWX=md>cnp(-mQ}1XCMY}Syap2z3?*N%_4qEM2%WwU~qQ%RORwvusr=cuB)~3q-@q68`_P+B5j^_1$x=6b|?qcieaT8m8}TlHYQCaf?)5pF=%;USh+C>-EU=`o3!3*WoA-p-(4(gs)Lg*^vXArk*w%!8TS=p7FJu@`5cXbeCuST*(aAEFm>#4A*61y?g7Xd;;Jf4C;=V!BED2AsJaJ5dwqQv%QPAE9T4-dcQz5M^<#&*gS+#9-J#+%-+CoA+4j~)VOAGY{n;ypnRN;bNUCyzKdrE3oN~5&XIqLxWXa;$Bw|Gj?hqCoH~XA5I6RALw>;91O$^=rR~F~LVHj(!XH~<DR;7wqZ{XZ4wxZ4&@NtEIugK#}ibhYOck0-vLDIG{au4SuCN&fB9wSqpQ%BT4=ylYn*d!6fyT4i5nLbQggJHHtGnLYtS~<r&DOZ5<7Y?A<vFoO&RV%@Tcmn(-+M2u7txe_uKW?`=Cl8)vV-#%H9hdU;A@`J!f3B8VrsPVKS;kWSZPMhVCb1yF7?qQRNV$CRcfh-t4xavHhd3VAGI=lT1-bnAbSuH`K}WS?eOjRqH#%KCs9}{TJ`5b~#h|%33R0$VBLL%UBvK9?V*?B;_pQstNKAY_x9__hK{N+bMsE=$?yKy9JwGpFop|DurK+=(9TDGY1rfI5IX2B{djC%kGVNoOzNIt(QJj4sLAUNj(v*IokdHIdM6=a85^1cdY906lRzIJ({=1+M>PNQZQaYRNkq8XC&wiR6MQV|<T=}KDLm#)kA|G{$PsMh+6D5TCI|-4jG_{kb`5NyvA<zXIy#!pKkS;4AJ_w@%{#3YGX01Awd|pmwigfY*jK9y{U!>L`FS5u1WaVnikcr7dUc$rN8R(D);RK@TOSSHoSplk@@}kciNI*kOeb00^s>kT{xs@w`23ES=5p)i31KOICP!sbqDDw5cnNuZGd8f7$#So_G@pK@6R~N+_gt<c>x;T>JBd<>TC*fkU73UfQx_uTZ<9EOTm~b{o|AWjs5iX<4Wp3BCm51jEfN<Kp(_!~HP16alHZGV@`ZL9InoI>lEHVCiJN?GO@B$Zmv0BlU`~Fi@#%H(7dJh9PvkiCO7=xk5cj?T&@%jhyxL;VBs0f@U3Cf}i?u*dt#BCt0b};h6e{dqTlT>r~E2gDLxFj{urR7gpB}vT7U!JG6+}abj{t<FYFGQFe)DLL0o)Frsh#RsGgdviKN>hV&I)rXD%iB71spM0e%G|^|43)A}ib*OhqPJQ-KNG-DB*dPVQHf#DPJqyITtgqF0JltgL4ytavigc)h#mak0$cr6XJ6ilS5&LDQ5fBvMo&V_fdV!T{lxi5;Q^5F?Ig@INjjbUnrd?it%#fg(h+&DR@X1li$gqt(r$94SA=RR9heuGzrQRMubVX)j%4s_<`&0^pUOm_n~~0skS!pvPNQy>Cwse!JEHXJr*%m->M{v9>Ij#kUO^|T44%jixzpC?VUIkf(<hf`Wx@(-!h4?=pj8CAm25)@Y$wPZ&$`7r^b&d@vf7yzps_M)T?K5|z};J!foW0po$V{NTsg<7L`(rbEMZp6XHxUVM2j;L|M&GwD)pYzb%FXZyEz>MWC-qk-Ec_ANMyzh(f;VJi&!>x48i~xpRrD~fFGC!<-eeyDCMq*DMA<lY;09giEnHIkp6Zjn>dJueN~J`i|m~g3xg8IRF)><H1R%`k_DPO(ANj^`@t5^h6usZvinf6qX;*6-!;Gn(dDB%6AP?@mpQCzXo|3Z*qfPbO)K?0VmAO?UczclAM?`)#fPaur<jkZPL!4y;wt;#mbbQHoA2|7c9h*E?0$UXkb(i$sY$`^vqda1e+fBpV2P0%aKYP<3bV@_TRGKe_iEQF#x!I|Bc3(~0GB(P9sxMu#n73R>mghBeabxtLAWK>4%DEIYcKZ??hQd|4S6O+o5B03{+Z~gIkWNmnV8IRPRq{(gdtKcN%IQB5;TLW4pZW~3>q*gIEj?<6a}se@&(9s#(s;oiu6h|!JsyMly^^zZ^;4DzZ<svu~IZd5SnZ*uWwHmFVVerAnCQKqN|CTP8_*@H$wUNU-&wkuCZOtPLKcf1cTF1QMIjh=>P?ubArdHM}0+FHg^IBECGS|cz~?h?OMSLAV)5o{~fVLp*~^yo@}d-BDR0_xpn||?s0c8;}h|fc}Fc70(Y$f<5(x^sWC}I2@94anaaMVpDY&DLR70@T0}uQYuh>s?0S@5Z+TM6PKBr?cRibp(cHiVp1EqM9ks<~%`F{!5{_@OK`dD=kDc`HHn7y~bJ*(<`{k8=k|<te4;pk;1V=~^VV{p{P)^yDBDAt2D`(Q<pvC2H@-%Wnkm?(6N7J;#5v;n0rG2WFTBVXiagZ=#S{`!wACk<*2j`1YR8yQ)=}D{&MrNXu6mRmBcx+IY)0`*W1ximi<QOA^WnmY!(`i#f)j-oH;P<s5y*Yk|tQzks2fWNv)am_og6G6))NnjAPk%*<HmnXdPd<y9Bk??X(4H6R@pkowO)ScP7HvvDE|fQ9=W-5Aw^zRbAHr1Tnw28ak1YXnYi7We&>G=W7Kj#sl+x5!7^m~DI{NdxV$WH(^_W-5m~mfNA^mB<uFNKPA_HS;xC`jWS_59QrHC5S<}T&_R{7WsqT=~<*qndJWD@H#St(Tv867h7C<%7RfyR2Sh?_}k(YeCTuL0KsnnFQG#(tNlvX*P$8nFNXtF0U7p2ctku7r`qs0!I_Yyhk;*%2jkQhaJF>tGeJn(d=q@=-Q8YZ_?fjj`0>=9mnuF{^bQ^IwP@=P-pg<{DtWN$~Q_JA%Bvvxi)OM9&dbg=>!!Z3LZMcaiPZ=o~7*&mKlQ8^NX4p0bD7*h<sKDs&Mnm1J=p-`;F;Y>3QzLH1|{<9x`DB4ex8qT!#NHQ)lh^o2CxFj8j&>C=ky;7dg>4SFg)wVrLR=xB$~)PJjPxuB{qM{0)xV$uqaqf}tySqW_V8pSRp=U+>trO{LZSiKB3U_5-4Y3)R0@f68w?|#ftfw6c>G6b8KPhhNGJ5$cH7y%>*m<hqNp80)WX9D{{f-zWd?rR9w$UhAi%2Isoibrf{%O<VKxn$*|rrSsn&k$Z|kCEZ!h5tDx)9M<N(zd5jTRO4OHOx%oNt4;C<E2?7{=8q@9yK^&T31`m$QL3%$)?;_8C({l!C~t%r4A~mrK5QiYgDtdWNQr?()y)&rI?1qlR9V{cKMhdrJen0G*`kOsPrEWzAL<z)?igv+}q<iS}u+r_6G{fk-szDr|5|e`-8|UIoQgHF<fbBZG!uEy!pc&Wt3n2+1_4+bxyC<<^e(+3xgUXEj;+gkR`3@I0&geM@|~8J6ekm4CPg}ZqjcdqjAMh#f^1^JvZ^9EF_0o1H#u`fPD?bv#CW$Jl6S65$z8Mx;c)+o(<6qWh{c&=I7^_gDE`bjPYY2B0tC($Kl$AKks|$z~fkM;9(HP)Hl-E47lNQp)nC3X)Zxu<@A!_-7!)+1at}<ty%`)bhgEn#r-p@zv1&8qC@9nzJPrY)k|&n-_17A%s6LMBvBl?R|OwIdBVBEZgo%m0;a`{n$cHTI}u@Uc~Ee_#!&a?8UzsN{gP${6?8@rIWG9_t^h<+jFFAKT*WuQYO?hUURdZ2tY5|d>Avnh4+W<qrO^&W_(KizxP&c@E6}208t?jyUiF(!R{Ax#RA}(wM(z7(?sW<r9!x==G9=b7GK(7~R}YDs*s9RUO=S#`ERcfsi6x8#Fd=-G)8K~|#{v||IWvBl#3Ltaiq#Xdg>zWM{Alo02qK-lX4uKRM49xj2MEd^Q2>InnL5$B<}hc~*YDr+W@Ww2YwmQRrbP&7v2d>pLzga@f=iB7Nxlx}l*;#Di*l?$L;KaFO`8rA21rsDN+9py@t>Ir78}CITN=NVvX&zryq!mWeZUX?nq|+T+Y$#@A~yravon|#Lh%uXtSc|5$7pL)yb}ntG?nUpVTQlt_pC=5Z3%Cra>E5z6d^}0NX#Zf(k_bygbwDhI#-a$t2T?MH#i7BRbNuXLFo;Kk4eF<&J#RAaI<#vSB!cK?6=ZJU2~p?`<E@0fQ3E&Kx~By^8!KHOHg^g_-Nwd2RntTwC~fPQZAL;PZPb!X}NC`5{5n;f51WRfj5sCuU@jDeXaxmOks5hxr8<31cO{UnO5`bMNXq*|6UALVs;zo)?mt<3-K3r^}<Pp@KktLHd7x1eDB@fhm&l0=6_Rom)p5~I+yAd94AguE~{OInuFHA+4+~j!M%10Lmi15&T3{mWg1Lg8X~jy7LOs>fL^%GR!LzB8`xjy)%Dvb8CVZSR^jf{XeT5R0>L9u^y40>zct*=veA#R*B9zA!-)k8b?|`iiprHOs(~QbBB+n)tpYK=%HK?6%KeZj4bH9hr`$$IHDY@>AZEDvpw&NeF#|7vhj6Y4S`BppZn>r)6aL}S=toXqVl6<TRY#s9{#D*YOc;nB=}r8uL!5jS8U+$Fj8y~YpY|1~7q@2Ln_HvXB*fJP99_PeqgCO4R;ziH??*5!*yr)`gM}%l=Hi-+hzH7nF?O$7k$c1tVDys)THnpAyQ=Oxfo>%IYG=y#@i_M7AZwP<!oq%(7?kJO9A$z<2q8G760)M>F^yy+MgL!VSOSfP6WH`(mV=I`b)~r@6tsr&rnP_H_njp^(?Xr8C0oRd<<k8X=`o7NxZUJhGn-xgSmGw9d^@;b{dSa3>txgANg3MS@`ZG_%yj4P?1ru3l4zjPTrc2RW*=F^Wf*91`yj>&7$zABQHYg?g(Gp4hT;a&T)=+%e*aB+c{#8tI-|zSk-X8`QN%;YCH^qlb|{X^T2W#wSs#-ps(#13ge7$lD#LkkJIstYqjJD=!HH3l!z@UC&(L!IAx-?%!<}d|hSL;Fc2W2C3>ga<fRoag5IuQ2*2G(3sQ9?SNhCy;b!UcXk4~wcR|N0EVYxW*G-K99PSmXwfu^8RqE~LSElrXS4lL$L5rst%(O^$R$?(aPE+S23K+jRcD(9Qgs~f!g+={(e5Edqk{JPfgP}=-hAAD&B4|&sntl$s)3<a*7O!sE^>2p;%E}gz`Z<|5!|4|RUpU9vdIiXlXUk?L9EC2JMq+#*JgVhjP@Q4lG7WpBPJtBp|eq#_tWk(2RLnBQEDKt}R5E%0wP%}9+eq<lwPv{*mF6=W?sn2|3>kGo#LBdDf#~qDITdFa82?78I84`t^>N;Pt{IDba;L>VSsv>SNClTmoOL<pp&}HHQI_ihrDjcC{D8cnpO0WoCc37dWr5`r$`}$#uUx~iHO#riMd4tFREy4E-4ge1=?y#ZzG$iTJUtxa1w^1fXlNjxN$ei;cv0M_9Q~*>Fs}WjXwIHBjqMnkdxDyVKwdL*~&>HG}sdM@l!1)Hrq^`LbESQ=VuYXMji)y!=0)rOgvcl1v;LUnk2ND^aj1D|VL*4xyGR!Zt2=p7U?-xrW-UCEGf!`M>utuHk&Uy8XB9b+49SIx*pgc+%>UL8B9#aN}g*ZP<=cy)1@#?^bEU4vcklpl@bkE6zW5vdj5#MNMbssym<yh99*t0EUnwB0LsLLezB1SnlL#}trpNQaIjjmg13EUXAp)h`*5RnFP8<YK~vc#)^<i*RcHRO#H3}>6RZtHegGBGyb1PAQv9)o#O0T9r493V8zD_mz}Tt#w4-j743d5|%=|J|ISIriBKLukwfzEA)FS@dFgTikwLNdX;tBrqWq-=B2gmfNcmCLaZfYomk3dtmulkWUvujcgV+VpCPJ(H3bJrtpJ6`t7w9f#hbR0*174KNjbZIg5xOAT~bzVlC{(shNrQW?u1#?H+P=Nq24@P|qt=1+D*8PI~ZkbF6AWt*$5e)oh**pABHd`a(LU6A-lcQOveY@$H6YVq{Hc005~?<y*CXxKm+st`QgmEOx(twFC?bLxuhajD{$qo(CMZ?-#CdER;$$%nQ<P0+8;^E^bjR`;-u1(X0Ai<l%-4xWNV$OZ>%H3AP?uNq$Q4B6<hIoA-W|qY6NT<z67j3gfOuxEN1+5B5l}pmFr~U=D8ln?d$<Q?Mi;r4kY-dk%~dDzTsS0$dSPi#=jaq?!YxkPh{7O8c<E0+SE4!q^eoA-0^qK1`eNI*oN5wXt(PHm2{55p0}6VM>Wb&Wi)4!Le}IW{AAV%Gwg<nYC>$Q3dmh%hqS4;~pMr$kDGFBp#SK8MkQFv5YV#^E*n&c@BO%aNs9;4GUH3OCQ(?SQ7)G5LR-5e@516tm316NZY(<>EB8BFzQgkGX5LuaL#}lQj<lTcb;up8wiy`h)UziU{Az0=cK_=K~lkdU<b2H1%`kqZ=2YITBuqPCQ}%!hG4mdiQW#mnJ`zyG^eql2feH^97H=opr-~nh<*4t=`bmxPgG<`Yd@EatZ2dZ3K~ovVLSksaoi$*@vvTeox-YWCo*GpI9oL{1b(#m;YPOYKyJfg|CMZzKF2O{-<498#Uoi?v&$>EvBpid!rCcEn2W~F3~01?+#$&^=yni>q)lDZ#v~(v6uK5*6gj|SU8#Brf9(6i#3!?c+E~pKE3P?K2VPz8s$KAw`S~k5Q$6imSpKQ^+8D=_dm}wO$2^hdqUo}=v(tr15HA3`gaOc8qv4q@4NcQ)Yf3Q}N#7u_Y&RANZ6xU<@dD|~`kA9E{#q6HQzZQql%@NxPQo1-RW`g=#XSn%gU*vi{(;r=|Gs6}1*c*`u$1go>SyF#O<jf*>#DJXge4SM>xQ0`@|nD?JqqZLKYLvhXF2ke2v3HTKRFyaN$Rj`r7}50iFyPa-l|qwhb`hHDD;ZczEG%oc<!FFVk*aJ$XQ?(v3wFG@Zea-WaE{qNtjjXPe^2dfc`Ba9j1uZA}BHT8KF~&3nw8hIHf_YH%m_-^zOhG+!1B)xS@<*rvak7Vga45+tetGoLBG^F9HRo__%9w&4ob>M-sn|p&%b^%`JNQ?pa1~YvJ3_b-5vwXi3MiRW=tfPV6DzVUaC4AA>@Op9WF_zyn-E5cs`kv2-nu%kME#X@S|3)_yCx`pp-UnyrD&(h8x?WS8rGvHU#K-hK=PGj&mE!sK;wS}Gpjzm^kg?uuwGna(ZQd;YT@CQcBey$eaZ(AB+Sqaze+<O|Ak&Q&^<$ssnBdZZcL9b@O6(2a`*L{i<JwXrIe_jvAs;1I@DHjl)_U)YC*1O^XglvYoTRr`Di>MsWN2FyjFjQALX5Wx|OH41XOT3-+*MFf{P1|PnDc@m3$5VG`+P$Z$M6oR`FK*nju(I{tr6t#zzzE44hkc;j)2{V_nyNw1yx2%qHL^;%iT;&>zvFszIOd*|iD7O{^`qqjR;O4J7`QAUb*anGsSKd8TxRkrJg0LV7Zs*|0R~<(u=t#wkwVqA&|Dy)9UT&qPaE|<3j+(~sI(PP3DQJuTS%{iUSQRA<N&~?ZEu<kl0nlWJ+;9`Wz5f1P#w5Q`*97^?d7m|{-Oy^g@wB7t16N#afM27Xnhe{$t36oE^4U{rf)0yVLXldEE+Ty_ep;PMV)Xa*Y*CK+=uq8vzlV6|Ax5Y%kDZYNfl&BC2;wKJH%7iZ_$Ioq0fU~&GpI(Wm!1$@7CnMfGik!)!`?{s6KY8Gru;HS6e}J&Quh@B?kf*Ekn;5^Tt<5FWW;{226CQTh_}`Wqn2CN3@(t&^4g6WR|5gK@OWhEJ+-Vd729jU95JR|<>axIo?>PbkR9FHY8DpRdQFX&jv`}uOeJ=>w3uX0H`RDMTzr!=Y?iK)=B-3bzC%n!pG8!-CQmX21gQlKnW2KoykBn3%#OpVBt(VcNMV~2=!I<hXls=*(|TSw3{FpUZQXw(!&#{d1;KSP0oYW5V7S%6>WQDq20h?$l0e{r)D^{|;@Cmq=GjEovAweBP+KpDP<H6Q%Od8N974*2;i#K1(hMoc-+hE|xO)_iaoBS)j5bSmCZJh*3`R2Q&)g6oU>c3Y%D;z<B;Y!DU0f^|o+4tl-+$N6Ksc~tS9t>_jXutu;UP}2Ei$!*p?XKu)N$=kYJ^;+jS=&;A&M?AcVO^ZY*+e^hv0M>TaFFQL<x_;-o{4YVKe)miJ(Q6RH{Y|b*K^q#PQ(WmkeyIL!&A(yl!H2AZ!bH&>9&bDR+~RCf(=Ds$i!8vD~l?pKW&!&QE_^I}AMZXs9Q>H&dblWXvP`zo65ABn(qklf`|n<ph>cMNA^p?gqBCzFDnF8gUhQDey0X6-kULf7-u?0d*psP+nd{FA}VJRnlxsl<lX?IE+*Wn5r&utZZDzg_Y`3Ry?ot^qMM03t*U~zA$k&Pe1~D>gTvpt+1hJ9vm|P6^DTm5qnIga~Ih4fN3Frl{Wi*wf%IQ9a@jpTc>>*HjGP}ITdvd6lkI1mdiKTC{h51d0!-2y%P6~;3Vbhof0$f5)XdSuCaE~jv_ay9y(4#)6WZmO3EHLP@wg0Bspqk1$ZGl+%`x9UuoJ@h~ui0FDCM)10?NM#<Gl%H+3J)e4!v?PdiYJfCNb!=ThkqdgWkYma06)*8!m>XZfWWE`}cjL54>U5xdXS=b#C+NbTJpw!sHZi!lhg8d;eo<-~g1kTEaQ%iB2fpu`Mrx2B<I?KQ-7(F^vkJhxTpvYsOb42Qj5=yFTRbjx#a0oXFq<s}k*UT-iKo2}&=!(I!EZ1bh<JYSkhj%hw@!oLOn1dFy%bx8(2VxsOBT5xL*KsOMa;1Wzq)o7=qHVNX7J}>8mF3k5hRkfp@K?xlkDEBb;S;rrORCpKf*@KCxJN)Nuv3$@`8>WcyEFL(zpCb8ScUKqJw*X0CsQ#Qxn(V}aJG5t>b=@Es^g{~olB}o14He*nB}tQ|^~XQ6Bdk5{Y-mT3Df=HUt-c@N3=^ev?*a`^TU|g^==qc@iit2Afv6Iemdmo+BK!!0l!omWFP`dvOt3ZYAN*>xgB6+s{>&aF0+a7tyY>I~)?9$=N?-$5@Y<CMnDt2c#a1@yd!0)krY#2l0!UYTj%JAqp4UQiDq~}#1r{NOAL_M?E?~#b_dVapZM>ckH#Gr9Mi1LEXdN=q@Y9#T@{Y{VMpk+M+uthDKD*KnlvXU=O$l>JC7BwD{u1Vq{sbM0h@X}9-<^;;QRp~Zo;TO}s%!t)JF!d@es#M~u_yZk09b4L&+q9ATDKTHAuD=_6BiUbD7?zvfw2&FG-s8w(lSSS#{3makC#Z13Yd4H6^29-GPQ+RZ7I*j`orh+*fA0}YgjT+g_P?#ye)F9vc#1v@Dha8Sp#h9Ix?>fYVDi{J+8eKk!DU7$rgYPkw1iejnkN#hD!49N=2BtYq1b*H@|<Xh_N*AQ!B$}oAeg=rn8N%n{^fUHpQu)vM8lKFUmLhktZN9_mosa$48FRRP)grsE>{D<5%1xTc6k&<~HfUKtX<EdohLsIjop;wD6<6I?U{tBFAUmXm2v&Hinto5Y9K(RscV!U(hO>YkI*MS<t-Tp2*yxk~y+_q76iwHB}crJ9D;nu}L&7s3lBgyY#)O{dGT_HeM#}E_}91Kq3G*a9t?>pm(Z<OE~&32uy|qSnk^0-jo{Evd<9p-wfXk{Dke(#z4{w7w;d;m7~NpHA)=DUQfngakd+8U<7DOqmo32HI<CJ`BwnKKshe;f-AJ8un-DSci;w2P|PQDEbr~Hr8PPPgxH}!kd18*mWv*>zcp4`*EZlR9c~I7IGLEVfOAnw4JtpW!Aw5BN|y&<Ni)q<3=dya>&Z=+q0*$7vj=NSWbh1D(4TjizbtDq?&6=qO~4yxAc)~i@TEJf6nO`X6!c!}LXS~dx3gzz<=Qqr>eZH*zI`SgVpX6GkM_eB4>Z#_8;Ku7C_K4&%zf#we%q~81oNh*!}9XFOdZlZgpN=fehm;EX`MA6tuwzpzQKRM<EA-^nX6jF2N)uhR7+CkkQEQts9|t5dUE*b@x}1i4Nvq*Qf-_NOgu5Q_BiO=4ypqdh-$T<M&^rZ5Fbc-Gp1Dahmwg_qb3LJ|4nLug1Sk9vj+UHj~hDD_X?fcyGrUX2-vUMD1*PwM3KQppy<WUZr%URpfkV#WLrRR#F*Io2Xj*IjZr8~dR4s!6gY|yL0{oVv`&B7)e+E9X<Y;NxRE8gEH7xAaGgqz72BHi0Vii%Mk@gf862iyR0CK#mHF@Tmj=s0PdK{vi;c@UGehYyGdP5C-=QUiD87!&m}{~B2$)f!M?-@0jI;1%J3p=2z~N8M+osTR(Bl=l2zFg1hrw1oAs+?l=DGkS8U#8zcN|_-SzA<*bo6s9#J5&L8KFEG#i_)Rb+zQjhq2uLy35W-;$jNCZh%fiRgoa`p;Pnv`Q^R(@3g^R?24+PhG+bJqZrz6x(!l#T`_T>gkozKG};?D2JwBO6dvmbJ~eqAH7wNB2E-c~sj!`#Hv`J_N?33yQk31?23VVP%bZi!6OH!oR5OgVJ@L3hFY?vA%t<(Yk2l$3GOgl9=2V7p<cIN**O2K2Yi&FRmr-ntq%Z*xKA_?>oNdZ<X2dilU0q38mY*^W3~Dr2V$6#rMsSTly^xoVv~;JlyTAwWjc%jDgBiZ>UO*#v?dN+PNL!r5{~Z$#MPeIjJQE$8N*Svl0?zIV#y%l<hMi|m<xS&n4peeKH&Eb^(msjtF{BUlU6c=PP`*zaD(9zUH{!C5n^^3mm!3&?F7GZ=g&niR{k`nzWAbaNrmhqIHAV<;+<g!RA$kJxc#v4)p<RXrvSSq$g+Kt8R<<RpcPFRDuM$*l{3y8|gIUgU`m%R`LXo5-F+IP|yj)atjbV6^34sV-+a2xN1)bY^<n>$U46yAdm=-uM)&SN-6r8{xvjFOyaLvBA&6b&x{!V$q-L>WG<ki1{U?OoMk<q=GX>CbrhRTix{5p*I`}JwT{b&$O<$13&7zrt$aw5vuN69Pc%Usif=1YDB0o*mvn5c16q6buKs^m9!gnve;JKI9qjhIeMEf5`SwHl$%B{s(qske;%cFO`hIHb4;@AnLX_b_pys5u9{2ga6^u;T^mZ{m$~^0ksn15$tEbrn7kBF#<#cOq5;BAN1#vO-IJyIJV`SGW=WOp`{&K~@bGIs-zGtt3c0=31Uijl5v$%hvkP0zO14+zj!dQA{LnZ&nCBo^35u6vNX0KlmipSBJ3(#V3X1G!A(8{io%ipQPzX+~(1UGCHVFRmT!btd>Fjw9r!jnbC~4zjF5f<tDfpGz2!gc`#FBu}mXAAL(w0Iu`z*J6I~cg`#xR87@xBa$NWg?3nc;)R8SLgAJzXdLOYT!o}}HSm5K&q|#tCwES)SOJ*nD)X&NSnf+1sQo;Irx1E}OFC2hAa;UL;l+cW#6_IiZ#$*4FRW~&&v^bAwcV|6kY8t_FJo2p*@$S+|y6P7VevcH$e7ePJXwmFpOenSq*xWw-G85!5Dx)z|-zl7q8^7OA<H1?as6<b|$cG7}sP`8N(Xg5`Ar$VX(nDBSVI+d554iwa=rV!0dD<%wb%q^qbE5x8qL0Nqg!cQGv$PgGpQZZG(iR&1<~%lcMKZ&dYPmb$<}P3!YfB2*dJ=V7;bub5l00Na0nDBlMnn0EBGI=)gC7Uq%TWK(KFueHo_>Q499QgN<r{X|SMSA&54if0o1t4PNw<URZAiua6`o5YjV=SEOoYhh@CvK7$uN<r>MMv5P&?|W!m*Yhf&;<AS-7%JHKr}9H$Y4*&bI5Z`mK^aW0Fz?1Z5*IjD>LX3s1yR+C~hAOXRKUqlaVI{oT`4fc-9v@u@9}xBi5A>wde8E+4k^9tnqThL$bL7mJbQ%{0y1=#Yz?uC8hPjCgfk@Kog8S{aeCyPl&352a~?B^vw+HoHx&yhOan{hpk44Irv}#2L!#Tf(bwZ0y#hdVhXcW(~+*&ki#;p)l5DY;U);tlppxw(;k!BL}w|z|k|BP%wuL`@S%I7)&4>*)Daod^mOxd+VPVTVR5C{4Bi7v15&SmhXO{-UR2W7eyhsBlK4~#0a<moI0CyY`K^o24SAkl(QU7+mj5(gLH>8wK5C!SD>3~`ViqH;~+;YzM3a1h|jLWH?3SwHek4pr~Od!Zm9C<78I8L*8;D!j%Qx5=1rH-93!H`hl<I}ST}}E=Z$KOEOzD*e+<CZ_9pRuR_Yi1u>{gTxALhn$Z2Gy$h?QVTs;QIxBqG%!0M0~SjvmtSW@6V0p!KIsG*agV0s5a>!X@8jJ3Oo;67%HPvW)9El*}hFbvjPu-^8EQL1-Sjzh>q+$}M_7WPRnKn?6U)yx1N9(^!faRZQG_<>&V@7!;E#`7X>AXOw=n~SrA{hD=I+M9#sCP2o^N5)BkrAggy&?=Wk!64u42US~v&nCF-=!UYBRKNoTZUE<^ha~E{C0LN_7!-zlpsXz3SrL_fZsd;b6##<}@ZqZg_Z?V~pKQiSj4X#EzrAffjgC;GFP1L`W{CM)f>hv2zZzrCNIE<MaZyMOndDpY3SrbGQWd@7<@_3ER<<)#Z$bIuQ!F$b{%BQ#YPi<il`yHW!i|IH&{K7YLyt`W!mf|mL+=Q!_4vX0ymZ9}DQB#W&eQ7&PXK%M_oj;H5DK_b7sX!o<U|*tjz~jgk;CK4SS0<~&g=uqQ^YK6QchC(YFtKMp2(p$ZkxG<y$%KBSQxs6_jaz3+=QXh*F--7Chn9p5P3QPK=*{*&*@-?2yJu{hUpMz<|3*=V*xsLu}M^eKm-?iODUz4Nt*KL_zhQ8tq1@ChX9WNg#aH;2m^la0Bu5XKAth#)%<+l>F2c9TWrRi#%pU3j!(>We{N$D$zHL<M(jpp5+ZpKRdZw5U+d#CVz<g8US!=}*2PegJUe@pwV$VsvLs7FHlt?w`EBZ6Z7TV+OR`j8x{pSZy4YLx>A0ip?^+yloexb?-Nw4*NC=d%T`~61iNo|>5JIuKHrs0bs{w)qhK+!ffJaRIf-1#1s8a8cI&G$wuZV(m@<)Q31Z4%GKfRW2F$yEeb1Jtk`!7D_=K5@j1{TVV2-YVtn=gW;Q@1I4^k(bLPro9n+b7me2Ue-27#BRURMXu+pntud2YZ+(5kiHm63X@9Uw78a(Mih}Dn<5PdHjgbR<}aY)B1V~xjJP5cWl)%G{TE<`=l2cv3cp1|AsNF_+}Fq6&+r`q{zkbi;K=?FU8NwYKqUQS?jq@i3ps`!+D?oMFynz5^dE-L7{7jl#Y+<w}p89tv$D`wcDsbdJJ)?Hm8kH#;^UWr;Mttopa`?)&87EOs3D`db7+{+Z+<HqvNXq<=PtM0-nv;#7>HFH2wUz`AIQxkU%jpv-|&5eqPPa^sBc;isKri!FJ%O`4v!*01~#qn}b6Dh;AtZf&q2Pf$sQb`c+5%{Mo|Ut-q0#e@`6EaB-fUF_7b%H;ZZYoVL6=yF2sziS5nmf1RJHSSnKT{_%Q${pj^M=@<5Owd{`*sKh&NHG%?j000aO2gQW)xnMHb0>pUW2ee=cR0~!lme3K)H4+&IN&pB15D<_61ON}B<A-A>Sc`vvFkQQ$2ye=92LeJt7UZTgHOanWOYYPsg`RwbI{%ZJ9@ZR~YHFgft^!=s3ON`{qgSFp3}2cTE7#G1*LY{nu-&EKwWo)5@B+s6TkR%-(%8aRI+zaTRdaCBf?tN0vS&DqQA6BSpKQJ)i>j|0;dcUhTqrbV=Ef$8$mPFBZy;)zW{R&K8<IV4?=u#vN~@@4^K9Y-gKBpCZ#=|2h%3RS+VNBf8LsH?9`0MLK|_(p#90kvQT+u#b~vI)8FtYR770)Z1f09qV_^=pSnilCVdKgrmUXF$P@reou3Zg&6RUE<U~b1&5lH1~@^h<n={yw0xY+BnhPgRR6VBQ~&n#MDeS@S0Hs_S{4>KT4V(e@yP~QU5B;}*o%L`>0Q_8BCMM8Y~D9UVFh+{Trs7z6XFb-Ed<O#&c%w7P}PR#jCK2;Dn@>EcX&=`E{*ZG@e00dgvHJp7YTA_wSW^rd4=&!-HX$3`xI*psdsFvq2sr_>Znv&|DeEATHPP-i8^8<(a!=|<^acG(t7gu5Yf(27&X%tIT0x_+vM~mFjW)b-cMUNk#?Z}q6P@ZZfZkC(9G75kTAFg5<N=f!=C0V2X%L?pi%#{f=B#R@KiJugiXp<NdF(|Uqjtby60bs8H#V-^0eoO<S#1hUb^fGBmyae$0@UxzN*11#U`}e7W>}&B_v~zA}DKy`g?DSka0+rzVo&GCihZhUEaxKQvpGXSjf7FDdvtb^ZSj~UW8B#x3l@>gy4##q&=_`9$t$6%mo3sGQBfp%M`^KTfcUCFZZ8li*uZeXr(L_=NJ#89iTK<<V#C1iMrr7rHoSfqrA^@5ZuR>vk<<6oTb?`WlcV6J?wMA(Hb9cCXhAP*@<~^Nm|86VDb!R=&B@)9Ljg1J*EUVc_LN`9ylVDWI0zy)En3jhJ|4xP|f+b)t5Zxqo0@gMy7zU|yq#3seClWgJDTX!AkU}0GRTzmmV%Hv@JGy0iyI?g=3!zHtU=h@F8bs)ile{|GTgb||{0*B$3L^TvY&R){Ach!b?#mP><BxMmST{hM>P^t6gAA=NNY)-aGV)k_wx=uMb<-{i@qp{N_@5=M^CBFBvltx%DOX?AK;^3Xn&}oIMV@my@ta(a%sC>t<?>Ahk1+4kc7~J&Av-&-gVU@*8RD#i2MQHkeLa6Ry$C`}cC81MG~F_9Q<ch)#wG2XXF*-{&oy`fF#$b(!q$ZVZirUz+WZZD!P{R~8^`1!AUZyoL9Er24b{QOVuB+NNTXiRWA090jK~)Z8ow`Z`E%zw49-&Qz2(Hr&wG&rT&<~uYVkW*9_+;t%`OiVGc3e|VFL)Ht(~tvcoLNB`u8JRIEycHicC{yZvMLXF)1xLl#lvL@b8B!HDhAhy&5P!A8-1*9!F6xPsZdr6!1N_i(wIg&5Peykiwd?vT7f@mQ$whqrR3}Y-agt+O}eAfVlUYYjCD?*~c|wbfgaeCRln9E%-j@uZc^mI+W1|G{oPHrrLWN*Sj<TO*sr8Rc6^rYNO>)DoMz@SD=DBxm7tKXNIka4c?ivrNCDWxWbgc_tcTRez+1?$Xd^C3d+@{V^q+zZjg@V<@cJFb}m~-=|>>K`^+n4@gfMJ0S%hfWTapd=p$)6cR$y=34hQ5$~&pVvCME;J(JFYg}1WPdC2k`H{-ymeIheh3lF1`)axik*C-hMP%S}Oo~^N3NMdGeHdtRK&VY<O6|1ds?S%G26R?+XX9MyddE_e*)LTRSti;_lf<PmIJ}8$KdwNBZp&L-@dcc5oN*1b)XYIoWF1~c&xWABH^E~o68tm%jWJgDRb)3{ed>Z6BHL+H4qHNSWhIy~do`@RLD-ve;vDA}s5EtO`VHf(3Sa(KWUCb|9>go`b%HOIMVO2-7<eDT+nj4Xe^H@gtu()bc(<nD9Di-SJMJql6QI=JKDZ%!+*nMQ_6KFu@gZp7|shK8Y5Yo%(Qy`GHwUr2H5C#yw%tbH&Kov}M=+_?}NDeXlFMfY{`Xpc%rJ?&vyYM7M;MWN=9z$UWB8@IQr!QxJQY}rlhcIo_>3|jr{xN_jpb3`l+7mIic^np>UC0EehYF$f4zqnG$tLbH<e_w20{3Q6j^3M_MiEgaS>ItY@%|DDxm1$NoQL@^oQQ)l5X)HV1ZZ2fR*Jd`<`41t2mU4mM<EC6yzwlGYX}+olgI+Nqlt80j@~tQX~VSF7-X3UcLW)7#$!=e&K<BI#C+Eem4Mgi-W{v^5LJiCk51vQI-^QslGUw9aXGj8tO2qN-Nw?wX?x+)@z;Y^RU%WWas|l1K?q5>%%}DKJG5p*MH})u#Cz=raMA?k^%+Atm$g?KJtQ`jE&92UZ|oSK%$~oNgORkqa-T8vNhn$2ys*-|?l1}67lEu%4<Zw!d+j)r9#0t%0ndaOkWXAHmh3raH`xs>4|&>o@Z5J#89c+ay&y(<D<LFX=&Y!mg}N{1hRb5}0E>wbFZ4SCRiBN)sS79yzifq>#X8?Z`)RnNNvVc!M5|t%czOC{<O1i%#*}g~EO~u~FuT_&K#c^JSId!y_E*>Wv8!Sts+_itzrfVQn;sF6S^_ZNna-PsFzV!rF(Akcs+!tjV(LL77i8aAAxr}iuE!~@L8xyLtL6a=9Ae;0_|{FDou&Jgoq^JJQ+yM{)LZ}8Wy=i`#43A^+{gS2?u_ZxFWEZ8T5)=zy2TVdfC_lo0Z=&H*R#O_fIl-{en-rl@4(UM(6&=A5wQM^wS|Crrn8-2VtE&(J-poia&vFtpLx3|n5De13Qn|51vlsG<j6jyLz$ontqdj^v6%r0iruuBKCHv0q_$u|y8i*oZ1*i)Vc(FF<P%rSr%H7wY3M6Fiy>-1A63AcHV_zriyOed`!0?=rvFrWw6>p6$2TSQs1HWPZa?S%rF#(%0yqCFEQ<w4AfF}R<i!a%ul1E${3R015kaPNgo<bqnVA`E13cYUD#zDw@KPfTU{&me^2Pw5Q|%2^1So14i(@F?7P!c;5s<bTUG^^4o_D9?Y=-m2d3GuV%}cvYILnu%m;?jQPL>i_xy+-<IJvbeX9E_$@XDBij6T@&M{By|vKHuSOz3G6q;W5D_l>?`Fw7@$XNY?vpEaqT;Z5`CC&K%bjdX}+pr#mK&q2Z(Qm%|HsfAp<XD-ex61<tkk3c|X(;pypg602}B!CNBykOZ5`7tX7<Am`@4WqyS=vb1P-ZFXWMpt|i0%Jp?74zVR62d$Mb*vb7O|U;YSoe=U=)h9J^qLRJC9|&Gbyd>V0=I`@B5kz7FrhhS*TtI-?634HU>{@e;F!o*)I=BojLSzH1Akk(q{)^K@e$fp*|kBUu?4JtsY>uNJt4x|IERl9weHCA+YvkZy5zy?Q{U|TyLMENa>t>x#v5)0_ikKP7g4Q>=TsAJ&;GeE?7!2$%Pu3kq~58$(CVJaNILy3=|&0iI^CkVlu@{;<hWUYO$bix+cB`6U+z}y(7u3wJ1J|3?q!xOWVh1}9l;qW%M3NWXo7Y*8rc^X<aV}>ASU3hF&;ISkcVtjY4awfgsiIlw9mx`x3F~QT6DKVs%X7>1jGtpR?!!8QYkUNPYi?=dr>Zz;a&0Wjc)^{0>2QnUu+1w`uubvo&W`naP{ZZO<jCqvyz4QH3Pst(P<x$d<L-VCOZ$xY9&(>G*PDd4|SN05Ox|@$WdFq>yC|VNmrHHrNE3DiRHY0v1TwMu_ym9Pr9zhD&gnIgA7p-c^|T$Ti$al(jxaYvD&3>iU*Lc!^+jmGbjX|o7wGU0ShxJ+4Pak06vDbU-BI-6NG+Y-_V2Zj#n*{^(++21P5GIa8y9**SGR*0D$aja3Ve(?%BC~peD(+<W?C?fdB(jXa5fp_ejDGGz2(2Hbfcj0Bm|J4hdFnzvjv+tGkq8z+){O=5Aq%mb2pdUkVkAtBnCqiFCvUv&H#(Aot|j!NovyumikiZ(^hM6zuXpXx3;zbQ{fIxX;+y{HoahwSi`i`&wAl#U@Bey&Wcn9Bw6@I4QV8IpUss%%~{pOX4rSWz_<1i^0WA6lu}|!N71n$bYP}tjmn6mR2m82pj4t$G0?x5mJhaoKwvGs<F%N14X1o7GMUZc8*RRgLV56g3aB??pN_Ex0~wg3F8+Py7PuWfa{9|+%Tw76WFZspIv$KFFNN2!2ZBPx$8Y)xQ)M<p@cmB3gEXoV{6bsJbWGr9Q3wWdf@JZbf(ijRYL;PdXqv&E{pQ`tT?VUj><L<!8Bo#P0>d?szCqPuil|BwrfqSq_<lcI_R49RjVA{^_xM?3Ou}lJ7!Wl92YEDXZu{It1T@3DBaZ-tq4z5uS1YQ;yv!s;R$iA0`hO}oNIt$EfBwckt_pGJR<wRfMu-}4FHVe&2%K%Bha~<m0}zi`eYZTul9;DN;L%*CLmvx3jkOb)+)GC#;z}N9o>K=xLPIEm9G@G^fQX3yT@LK`n3DTCwJJ%rgIHkNAbvbV+r6?PHKuT_QYNc$s6Vd@~z2|({z#<S4et(SudJTDdGO8VVtO+N7~*f3HIipLN#0j<)9Gjr+K29&&MX}((EF)(}Ev8Fl;$B%^O@U<dN<Q2vv$b3VNnt5KW?t?hY0)YguDEMCkU-K7eXEzUB&IkUlCfm?1omWA^<KYHBVjHhBS>nefD_9&y=?rxdCxc%fiTRHp0rN6{RvEwY-(50k|LWHEH4vw72lIftL9FlEtVe@NQvDT%$hKenX_P33h73j_I(eHwji6&*U4n*4$roh~s~I~hFv;MY$6sZu*Cm$oZ!EuOTo=ac#~uDDeuAeR;U>gSLPn%Op2Uu0bs5(O+N1(4ZJZm!xU8Kf&Qo2$D7s+~w?*Qq+BbfIyh=^N^BJVt6wK{8oE8WeQx6OzqCMG$^QuZBXP&hjF)m(O#b4koy#bL_b8+_JSE>U}Nb&1wW#ixaHBtxAgFnyXmRkT9}N!<fv(@qiR!u~6O+sP1wFz)hE$y#<R*??M}yE_~9P9S#(Fa$Xy!7;;gq+Z{-Ojx{%<(#;eY^+C`23t8D~ZqF~HUEAb>bea*%pTB;LBMWLXX1@V*Lmp6L*jXzxEUS7nLL>ZqL-X_s{x=jQXt%>>Y(g<1H|AY0nGpze1><ca-v`X(%r)waWMo3D9(lq>G!qYmQZt|A>Rt0OSzvloUMEHzS;E@34f{V8{eG8oj3zo|fXY;r)s6}T@40Z-)RPdbiM8*lBvi}e7L@o*FDFz5=~S@!dD8(DDEQAWOjStw6tUHD!HH8qUSm2ZFj($OfU+-N(#hnG1J_qIAcE+d$csrfl{a1s3j@BbMP10UJ~=>RBBY!~#2g4RvH<h0bv#_zTkwOucnuSX0<_A%1ZRHIuVmr*J^;4H$DpL4f6EFfM`LKSk5?IS7e+LBYYcw4Q=lX_yzDL>K$`S`t?O+5pu^s4^)DLOt@d<9fYQ8LI=7l_@)XVZa2q<$*e*96PLaz%ea-Ha(b=uHi|G!gXW;(|*&^YwkD<uko=jV`{nD+7j&%4fA{LJkCgRS-03!2%GObUY4B=qvegm{|fkx**Ew@_o-6d)l*QnyUL!e<@qui|RHguAUp{$k^HW*y8{E%ln+ZER6*mDis{3d{eb#{OV6eotd28ojAHzO)ZMm}m@j}GQOP{X>yu7|(2!bvB0gQXmQS4%wZX5VMwQt;fxXa+a`iO{pqU#PSTX?Q2G6IbV!%A)xBx3aL7_jXBay6kY#@_`V8|AQLWqKj4q5xv*MI+JQ5o(l0q&cWoP!&<aYP!Hd8Cxqi_q6=OFKn?;!%;)o&8VoSm$YlhuV8t_TENl;yy)tq7Itmv*(OV)S9JREWh4p(sC;~pf;vAva56ZY`7WBj*KnH)?;bKi#0sst+L%UZV;DV-`LK2TvsbnQLOT@#RR?z#l4rM~8&N_qIMca~#{Dl(5OAWP2CKy7(Qia}NqHE^9>Adw@_{^McRLMed8`AFFleE?9tL@{oA=XZ8*F@4L!L)N1nke}ejgyX%f;_|{%v+#Pq}zZ(av^Bn>QC3~*f$_uFd-L+`19lcV#+acNFy`!NxgiHko6Y@P=q^l6cpw`;+8{+a1)O%ls4>3t#h+Tl=o!N78-ir9IC<kI>!l2b4#g+mXs}|X&*XGSkBx}(Jx0zXq6(qy<c#bk4&SkfN>z<2$x}yWMl-M;y7&#)#-nq)-Y?((8k^V=<vg3>0HYIdv?v;5l>5CQ@NTHXAeS4J;L!Kj2}0&ixg2V=K@E9Y54C*mRyj}n3wwwQaQz!XEg6$cze*%O&TMdX7Q%(S*AqG?XWfHQTu9c@pl`WA=W4rZe}SU4(MY|jbY;iN5H7&SBlRfzeYjR7Z)T1rg&Z<TBl|F%CbHjnus;mK!uSZNujP#`U)0j`adMYm`iZmP*a}-EnEL4+-Ea>avG!W-d+NS8}U7ma$#y{zAtD3M?xD}88QN(iuAq6M8`yZIqMtZ>EArNwwnfAg`mFqoMwF)!@}3rhloUcI4w;P%;?rvHO&pUwD*yt9VCc}*X2qBXH#>|&sKqTT}h2x7e*~MUjy=8KqvdxRGm+u5+7hx)3)2Ogmf{LexfK^V!z;!JLi#uG*Xrev}}gbyI(@~``3n39^dfkMkM*clZ}f7m>MHs8Vh8BZ=?gY&uwNn;PWk4!3S=^=Bm)Ywr9KOqXQK|RU=ocKf#w0A#JOZPIp@{Y8(?J5q3gMVpv>eB1-aX?~>t#2K5M$E6DmVt;YxzESf9Z&COUdBwtqQF%vWnt&=yC8~lRUz{Pb!G%ojOX*SSAmX8_-^0++02-NY6G)sQggl;Z9gRh6nX6@BF%d-d}EV}F_YHqd*as5Mk)YFA{r!fW(cRJ<|<h!e!ni%HF*ghhYh^D=1@FFjnQVb&D)ZoCD>$v{N*{I@nrLPAgO9{hq)Rb(e&P$lt8(;SDJO1#T_bq+5iORTC0R4jf5&oIXlxw*4@g%A{v$$@$iY%!HC--aywPg<wr0klW?Gyb8uwr!SM@$dz90zi@8OJWkV*Of};hbEdBdV#0tWFgI5jjF@ng4aTciOINgGv%%!a$x{T|SB`AHMnL=>qjm%o23uVj3emX%x%ah}paxl_E&Av|x!}?B87St)O8KTxS6@?+K<JZWUhqd<fJ3VJ8uhhZ6|q5H;*a6fnGKizUIeWNp?oIUCEcH?R}TMGjYN0~8?ErNIJ7%`>xgHz?$%kn99^dp@>!C|^TWbUzPg6B11JpWx&Jm0`0H8{aRewWz)|$T%Nh)T0T+m-BE>R}r2{{Bd|t!qkA%{YKUB%nO8gT=Kkk?K<#^RsshQ<>4|~@R3+g{`-~kVCl1~u{|!2bCQdZkoma6)PNHv7bPGyWY;V}m<x6_u@J-m*MP|7pgLF!E4kUz8x|mJR;;c<PUp-wLXNGB{5PtsxT?+@zgATJqoDbD7pem>59i%DH*?ErnVm~S<N}7S<J{>WNCiUNDhU3Kqw&q&yosQ@r*fe6y6}r7f$uV#phGK<6G?_yzI-Zf{eA#@VQu}C$cLNU@P-XJ%u5;5L}Mzl?(uz7K`p)79})OUbz&@Rn9&m4dN)V#;<$J*u2^x}8lftlaV)e9x{2k<+bQZOai1TDl&qUN>|Cq3Ja`P@%}Pl(2vf9@6(P8SC<Rq*1Gn5rujX4NgE~yyHe!+{s>+o%)N-HLTV<|#5RIKhiB5wMWvc*^yLH-2xjCRF$Q`Qti9a-nQF{dN6*H9M+g%?z;0uK_64J5ryU-FhG^|krH4n1#;PLi6<x>fZiwwCSf}-*4?Kp)oN1UhX74smr%5SBCw>??(<(SJeIO42)uh-!#3z$w@l&y4OVO81IOG+sQTvbb@8^1NDME){N8*ZPW)YJ^rB|NO~=Ai^%OGX?BurKqF{tjl1ajjqj#xB<8S7YYl9>w1JK>}Gyowz(s0~qg;r65)5aX*(?r$-n-$6P~cy*V@y(LUBoP(la1+q&GE-Z}9F73_QgdBm=9>u#%QY~KkXWx0IqO_<T#Lq|~ucKvggupgIj$teQOG`0<o>U)<o;}S)MWS#?ke!HH&Lum^m{)}4HWHL*1NF}n~6x1pClK)gxHATe$Mc?7@#$UDZG}4VmB_g40t3GkCc86$t+NoHPX(ADz+J{`EuyHjCq^DP0MB%qsn=~v=#q8pgrvGv%5{9=U2YdIT<ReUD=H*S@qSyzoM94c{D=8$r^}Q5QDS@%h{1f013Sm_y+V1ffQ(%k8ih0r>-*@>>_WAfEy7B~SB&&gB_RW(Dm`;h~ZgneIjdWv<nVR|J8lg+Oy0NBTEoFH?G8q0L_~itRlDL=sp?K&|F^_+<=>GLrmRonV9Bbegf1Z!V)5!u2aQqmh`l-1sDyh8d{Y<lmC9O|jaZ#LNfr1zBQe^a+R;IeD0ojPR3(HCd@!=-w9uM&d5*YCY$6qG<X84ORzDgWe+Yn<?OJisUAZ;FyD;R#GhpZm~8v($WPB)l?2KyC1^y;)XC}rUZNphdh8LJ_X0Dq)l8NnW#H)u+LF?g>L@#&29nbu763NGK}leAm2)g9J2{)3$Qjshh-!wm^>oc(I&_Mw=?1i(IcU+u-T!P~YR(t{!_I_K^t_T^K?yLlI@g{nRmL^;EE0a<_M=G(J06}A3am-1Z^y#4a@iWqKSPqKFkh5qHpS7*sB+w~Ir%BzUEeWAPBTFO+*_|b+$jy0tixtEp&>}Z4#+oy8UaQFn@$^p3BX>RP(-c0~-iw}I6Qt7gRCg<6@kP#X>a183ip+7wH@$wYh8|U;sOe@*XMX1>eR;_RS;q-$F3Rmg37CEpQFdYfWbP&;ga&?-hp-wu1>kM1U7nqgSj553g;E3x`h{eB%ySx<uND7Bh<xvY1gL#0galpq66o346rLcY)96OWDEN1{o?)CMYLJ_0(7sHFXh`e9shZYq|-UfcndG&I&5sPz(^1<kt)r1UfeLm!IX!r7)vV56_0MDlxIF=U#`UlEo6x>~i_f;>EoD0t{tGG@h;8ANBT_~tUC`mrF*@m8O9`Yc?{X+vhdp#KmT5$yTLJ;)D&#>b9q9n=K++&6L3ibT35?7d7ES!Dgg=k0~tCT370Xii!e6TId&Y|s&mhX%-dh?{Y4(er1TJTl8Jg3DN0?idoPK~obL^>W;8++4*U*B-oAA9?As_@$ddw+x%ah5E#b<m86E=KprZz;(5NUqxvC2X>@CVQ7$wLt7y`rAJFh@bQC{!v{|pV5-dZ`;exqbW>Zk*QzcR?#kUBu0v1bkyM3d=UU;)|fHXy+vae9-il>>P&eLR>>pGOT%OQoi)@>glQ6Uec)KHf7}`DCRLx2l0LcZtBwkYvk*qukCsA3^Nx6Lxh_N9cC0K6ur7caH`XEW`PRP$wK%82M>0fhO2x*ayTP^aWUqGV45)TraIxR=YlL=xpkZ2cVMKN8W+07ldgUeW7RGDMZMsroYxhVAUr8<D{=o|E>Ibv<w-b^({bDk}{h`D_fvWL-!7aau6*bd>4~HHt-mK%nZgj&2j(m@b*D0Zd{hf-OCU3DP-X09ux`7h)0pgKD1jVYs35Y%|kQT&nul9Nz^4-SFD`4-8lZY^ETRx3Q`QIV;9Hd03-D*8I`-fWa!dupJH3)&<1T1kyr-^pGkey13ZpTVUC+}cU_Ib;rrt((_f}Ep~jHe#D;Z$eHX`2I$<H(O3ZW3%uyylGuz!-r<DH`$&X7(Vs;sNcY*g#-ERS)K-!+orAM2h4vFhe|@_~<C!x4r~B(Oi67!G1(8ZAI8_z?=iafT%(jrQ7M=PJP};BW>b<%EOz838YGIS+-PdC6wNDhw?hMv=j;>TCz{aoR18lUTZ`luT`%Y^T$X|#fT?BLQKYj$3$PPCH``h$+#&iEQS%W<oHdP*5v8QvR7NZ(|js~RNP6>uXHX3?ZgL>#5saahzm^NZxN+eRyoi5n@u-$n#P9SKB$sgI9xyhplFx$Z0~863&ZkW8UAp!Xirv@s`ne1M3bK83H31N;OCITe`ImAN^cL>QX7F#@0gz)C<8`uO_4emiPQe}L7F}Wn@OWIVDC_1urSYG$gCV>4Cr(2-18^y%K93}W}Ef6g9M5~h2Lf^p(0+xH?mUKJi<qsDZie^>njKO-9;43a+K9<AR&QoA#^Pje}}QS_>S8?5wq$HwV`ZgM2gptB==VrVf#N!&dV^hLV|?6NW9%wR?E{}`cSGJ;~s#F1&rEA)*wR@lxy4PK<TPIJ&@d4q27S0s7jeqtYAj})pfyE*sJg#=7JM(OKpsZmTM1QyK;t`jvGOnNDh<ZlqEG3N<55hoqQ9LDUk4Xic)Pk#%JgK#zAe9GxCZZlc9m}urOF_=U7ox31=!sh@5Fa*T1dD@n+_&Rc3@jk?V}vtR-tjn#8;8$fJ3EX~O;VwlR0acahaHxjdV3WCYyyLBRzHB|~gB%+%{vDc-p_MM;Z|9qBbQU1Z9=FaKf+Uoa)6vqaev74eSvR!@LJXtea1Q|^0LeUq}K0fzkIjtEYM7%$qwti>bS7*4wYZ1C>d4w2~bpZwpeFl(9%P6&|Y;8_xA{_*fynbFd((8A7sQ-Nq=)sx2Hp^?VjO3Xvjr)p3%cPlMQ4(=McQ6}UCvpY*6vE7j$S6juxUKH7b_-<+!Y-BeuXLx(5k%5jyMFOn64c3nL#M0K%0El!-L1mVA_5bqNjTuSZPHtGzJ_+r+SK99I+LR9dBox!|1)cyztkap8t#zPVEANiW094_T$hk`?cLg^JxeXum{OO=tL2)Q;_6|ku+H!2MmpXqlIW4YV`}A}W!Ty59P~VB=sclJqX`TofRChF&h;Z$+o-*rPVb!iecqC<k*(1qi^g>s-b14VONB+?y*aK<=km*g+ubbDe=KAhTcfn)SbOg_WBA+lkJolLCmRn}AUmUTDZcZCueg@QKmJRVvF`?2`6hs%JG6|aC<y(=DJdfTa70#j^rP%AF6XTpWQCZJmhXaFRn^sGb<Y`;uX(SD@P5IM$oc)?bg~q;i<D9hqfIm7QpJiK+ZO$WYsBh@(tEk0sq>Vh}Smx8;eGhLe1Tt0`kv6HProNUM!_4?l{UIDNS>=ae;}zd!J^T3Z7msv^krvnY#vg)nNUa)ztQ)@b)G0<@#>Wi_=|r4Y3702K44_3wdx3FL;_YhFy)e5gA7b;3{-3Y5S$>HtyTpZ+*-fFXnd=VXVTQJDZPhyGd8^(@`Kr9KN2ck&)Od7^<Jnr4`x5z!ZE?aN^$or@Ku9oH#)9HX9H~Xw2RDMVGMNq<>omZvP11IoVdjk5xciQn9b$Tm`!*dpExbI&YvFz@TacV6tCobBRK?dO+0~$`O6aKSS<eQ#r(+Aqq}?|glpL5D4@49X0%?lJ$q%Rs8?pkiK3LY5NKTE<QfZ_|El~IB1NQmMco^bW1w@~MU+Mbh-c=cMjZYxkx)(IkG#h=owuTBp1bj9BSdlMFl;8Ke&_l|JW#0~LHK`}<g|gU=Spk~r*?-vVX`fVE?N5w)(S*WwWBs*;NdS`zWWyWkuKP1=j)KA_v<VORW}?SBWiNG6>V>uEqK-Q<Iz8#p*`j9C5hLYu%C!>4-heAe)lG%k@rj7x8y!Z!2`H#&SUUu0#htPe2w|m8E!VY`rEyWA0{X(BP*c^-bpNEMX}+k&<qhl<P!mXco+=MkNDmf;pDonq*$!G+bvozjuwpe@qs&_c?dPf|ca7n0rBn-wA9`y4o~SMl^r#|DlN6vw)Ifg`h2rl0w>0aNf>d;&;9pKqxD;3>8Fv~@OV{<^HGHv;oZ7yPv5bl1sGP0E$nJA3b;mkOA?075{`@)4VXBzrc-A1lK-_}`pDx4=3>oqzY_?$84pwJrz;~(VGXQ6zG6tQR$@FBhdmH3?kx>MSp7M<%gs~w($qBUn&BFvNjgVRBbYD-;mz`M8m3UJ5DFV3(Kxc^`wl+bx<28imcXw<L(c$NqB{{NV%W<fDYU$|m8A3UJbp2P1lP2=-B?;T9X#*glnahDbHG7*LOiYVovsKz`1ti<T9m?25EPlhv$#zZ$BxAxBQQ`r{gY1#f`{G1QiTF!36Hs*j_#}fa*t}nt=W=@zikAsZ0T$npttv?SkEHM#ksd~7Ynb4_UqUj~Y!1_3!l}rvXX~6OGtkI{I%CPWtu{w4?>}CwOH_vFcu8D*oJ+4V!%nq2r8DaCJzPiHB}zH1Hq4w7@(EsBTWu$PoYedYK?u&v`qYLMmNy4RmV%cfP*ss8q9PohIblS4re35kPpEMJ5XB>vO(tfLDVcS&B%>AI)ON|2Ni^5)@!R_!|4EYq&0EEf08tq`OaKFFk)#?$Aa9!v08Aku601Qtk&HfwgrruK|5#J(UI(=M-9*M~Kd<fgsl`4#7_m`|a)X9(O=2pMTgoI;CbD;Ka>Z#`0fAF>nXCbt0fGS`mj*Bz&}bpmP7sRf3D+`KQ!_QQ#VP}~p=>w@D04>{jm2Kql;(`qlT8pvJ?p_?RFpAy_X8%xm<-FV>LA>3a7?CGu_BiD)Xg|3I2^Yh%dRdr#mv&|;FuF9!+Ad`?OBmL93x3)Rvz}WWFx)LNVC%1bg#qAsS^C%E25Xnv}M?NNvrx6Ru?0jH7naDjOP<ZXR2A}wr6FEvUZ8I!j&sDD?UoeG)B`VrLwWnr_PWnBjYY%R4&6=ws|}tRZxib#4#7dv2IS7R+Xm1GdUJ(ZSJICV0vAcibBby91~)$y|z1`Yr=Fu9gqg#;d*9{1lG~qayT4~%2RbvbwXz2(3qH-sVYgE-8oHoKrHlpBS_}Kzr0PmTD>qC*lY`%7-qp*2-B!wPzKb=c;@!G&@V<z38gzTT>j<=eMC>HNtl%pD^Nj~ve_mXlQZXTXELSDkP9*z?QGCOAR&YHfr}KhAl2n^?PZmc!N4>vorh1VG$o^bWG0%&4AEd00t{q294ZX>(130B!*gbt@5Pz%8Ip))QeeQaU?7$c4cu@;&D(_%>__yl2m$e*k>Hk#-H-b%jlc4FbC8g@j)@P`qiZvi$c^$jmDA@lIk%X#-!SuXVTtm}=lz;YU<LJX`k-J{XrYB_g#aejlaqYhCyz`Y>xzN2)_d~ci_)n{w82AOG%urn+BLvF*YvqI5|z{idymh0`A8ZMjzb9zCNnP#2<N6o1lG|cY_4+?WG@rD91?&L%P{&8v8_EIP1O(%X&2P8EX%SDy=*<(&L&89eD6J*luZTthTq3kZns!U2jXP)Jqe4j_53BeA0#}qr4ss`OmTnmC@0h>L?l|#Gf>uCy`_c*B`4pQ^y3#-c4?9iR#OPwe7|-$C;v%O=_7W_D4D?d5hB8nbHIzd3G92j1*6>VFaROdzpgL67jB1$@LzgMxSqAxVd5%*Su1;&ta<k6QmVHl-yuixz=k0G9#qJ$KTq4Mk0ot<G%)*_Ot8wLpH&a6KN9x#iC&lZ>$)@~sl(#UMmegS1?j*6F(cg=eOQm5gsf<D#IWtqXiA!y(NNlVKox4aDeyB0%*<Cl15ce>cS)6b;bvo3+0y+hx1tFuFu~t>giRsBjSG9dB{iabe6Pvo*#3E>yE~MSql6LZ@0+|R&9g6B5JVgl5S>e^W&f0D(jWWp2HelTBj*^STZeIFjFI-rL;0tF6;>`*q3S<9j70tjB|o3ocLLWTkk)pK@SX!*-0i)+n?q>Mxw{~f+JG?>iqEiLzJCoUx~nLd`PVdv;01sB-kAjoFd~HP>hYhYM-yACp*ug=mqtU&nZeXIR3rE6OeOK4RZvpWn$AVE-@3ny#@)z3`28CSdE8<=9^E}2slV$M{)7S*-tx~7HzsN2|2upguYd28^a=Y!i;8CE@x-&hF+Y@<MguTQekmgme6kv42nnZ7Qjd=5mRv@DD?Y^u_udQNa;UPSd*J$F{`}Z>EVG-c5><K7pBh7a5|!Ii0IibNDSq)e25L^->ym}CGk(32{ZskM$|{YAzKL(7K0aFCqxI-ORH*eR|8~nG`dG&hLSZ8(h~TP-2_OVe(xMqb*F+}I?44v^-0rIvhLR%6<kJM2-U7-&NtMaLaWW&7G?We)3_GP#-z1^5n(C<fN1Q%AVZRg+BHEBSO}G*;5~gJUEfEF-6UtneNnugmeUV;G>VP&BmQ4%6R01>(!MLs~G@}-^t5utMSeLzC=c4A=>UhyYRlD^#-up~|l|jDT&|aZIOK99NEc%wYBib?7Cm7jOI@xlGl8HF;9AjlYk2(Nwv!f$||M_&_q<Ru|Iu*v-4P}^0LUo)K3cmznGk;{A1fd8nnl1BSdb%x%G(Dje4GqP{w3nYC47h}PYG?yX)sHre0vHx{hAJnklMvqzdj2Ei_P9r3j9*1-dOWWGr1Q(yzYcx5)ulxFUh$efb+{05;cwDG;^)6u5f=`GU+i{_$FZZlUQgQM_!{5+qJ(DU{kfDcwC;j|TwMI0p^!Soa`n9_C-H;qJdr5Xc!qo%=0?>}78KLMW5j}@TU*60iSbpbS$VgBlf{C>hbps{yXfk%TqnI8DUao?^z1{9ATja*q3WnadWUZW1cNXD6c&*O#PM)E91mw%49NZTK*x_s(L)PE2l3z(&|xgYG73<j01ONe3<jG70IrN_JKRUg{<w+zk{$Qw*<?FH2lS?0DxTlL-d&%s;N(y;Akda}$Ecg_6V)2WT5Cu7)WkYV^g@LdQbLDycs{!}o~@g~N~PWTo`%=lydWND0KPiEoRubuFXM`XyZ!JGQ=2OJECZNe9Z9z}t>P5aT%lUnP7lbCgi{&7tCj6+EuRj@vW*#Rb6j9uU8&-z`rZ&(jWQAVxcB)7LpdTP<fF6U*@?bV^}@7yO>J(8ra1%&O;<b#+I<5h(-!sre!sDtN~Gku2q>fAIAG6n*hcU%(<CNX9~AT98IFmq4YL}i<a&iDkMP)7h97Z~w<0?I4heeSxV-;3tmrjV#E;>ECzEz8Q9p;FDCgv9CSOU;p@fY7<{@dEp;K~c_<Tbm7-!_DxDaS-hAfQ6!87k+e9|pCX`Y6D%*l;R73ErIlbht?FYy|#*d07W#bi0VHzK$&?g0-F2wTxugc{PpIL-*rbxZ278u$K-DJDqqP=4cjQKd?Wuk(QHr{DwXmj5Jh!J<OTb=w#Kw?cEG@byI<<H@@Yt+JKM$%4oUu)ZEF*NFeqlyg$}?x&roB8--?NJvczx&k9Uko#Ii>o0uCw_mW7Z{ZrDW>>wbrg!xPX*7+mR%hoap9s?`_rtZoyBNq_cq+2=7f?1s-?fbbP>P*q*J`FNlJmAjSU6m_uGv)(chQv5IC+E1)Uvg~9gAp20-sFzf{>vTWrF*5i36M&xv8sjNqdEED6!kuog|6|!lmq17WHokhngd=iz{*8h>7@lN{aS}VW56<tSAhCfL#Dlj$-K5h;8Om;A%j%5seH^k%=fdd4xYlp#&s0$&m{DGTc2kTXUJvg+5K4D#?SYGa6vU4{Y<HK>T6}>dhnw$kKQ^J=5CEcqXh>wrVO1LHJ8`L)tG{nl}>T(Y#UXgpjDt<FR=l!%+>LZ&X2aV5ZiqAuk~dfkddS8fw3kWuzN(G*QH@NkiivJxqns#0s1Pj1}w&na`XC1}6!>E_)ETST*VjS^vy2f08f)wT}?SvJ&`ZGrkyi=NoZ@^IF(7)Amx&)@j~IW7DNKXn2bca+<<@7Y)5e?6G-7$hLJF!t#;D+&GDnq|@gN;P5_LRMC*mt}|V3o+8la<6$3_l(1t+yvIX<%V}I!f$L={VZ$Qh!$kA@iDuTnK3{y8J(J$;xcM1$6~8M-XMW#((BU%74_kc~CzK_pEg60yih7GN9@B?Nrh;?q5xGz@Cq*b3QGu{BA(~fGCe&w(qsRSBB50Y-Ru2_W)-EqQN*KbdGN`|%5-a-)n}iXxd%$W^RV$ar2mtFbx8<kq4@(oBg1CF7ib{$od#0RTN8zZ!Zf`}Su}^z9ur!C;4gG$5L^6bm7tKvR-)93tu;(P?Uy06RBB(7SJ%&}>1$j-5Wl*b1x?p-v>u5JVwB5Q;zNG#a<1`vIcHEy3*0Jb*6l(IbJ@|qEDn{YrQ%el(T6ZVJ%$)jyZo1R`SFP^+G39H`iZJ1DP&G2fMYw2n-dRXoLZsCG<IAF09N|sH$}#uXU#Ev7S#t<$*JJ5Erls7gOAfUlM2Y<Ot?v>?r(_X{46Tat_(?%|M{fU3(-@CpO&e*6a4~S~$qNb+a~U*JUI6jqmZJfCQyOzS106AC-nzpmXl(nZJx<IYTJO=!I8Yuc*YXarqFrF<M2z44Uxi(AkP5GSEX=V(V|R_LWU9~BDPpZ;!lM@BAIs3ZF3Y{ZNDq<187(0Xvb2#jWypnuo-p&((*0vX_WE?6JOY(%2mYR}$#taCfQkl7Od+t{rWA&3pN5;xJNyt4$h#x2m~iS+$1k6oL0NhQ(^3b}5cEbl0=;Jt(TPBGgfg~`$5~CQC?5bT>ETuLpCqefNALIwC)q*VfL)0O6dRiWJ10Ix@_(C^myfKAQqz%tfD+Kv(slPT?Fs6yh9i&JG(fIv#rsK(@Yf3UPcyrBT$$zLGHDI4l#v0Lj1E}9aQS4ylQmtXF}fkI?>cTN<x+7MVueu}-9G<13!T$bDt@d}Xk&w7v3byvaRJ^Tt)ikWL#$Wv(<BnafxRI3uHK1FJ#U4xSN9o6|Hn9ldqy-wn?^2`0}KPY0BnUEqtqazIE)JkqShaXNP!Yy+U;d?E6Zhmk;Mj$o4;K@Gjt5bewyA@bnK{EKGx))*`=Iet4UNjky4KL`_}uu%8dx9N6d4m9$S=>y^mvw^O4TG|Avt<y4&)X5lNx!X4vLM@W;IL%6G;xdbm1I=^K_LYUwxH<}Y|~(-$@eAAm&hmty<i4Rb4z1%4zJc{pl*5mJ@G(*WRW3257K=!#r?wZ8?$gJ{FVa+dTy-7f17DUBFJmr2hT`o(ZRVmW0`VV2f01s#(qJf{x-p$^W-Zk&zPk#>9liluIAixd<Hjb$L?D_g;LH(8MVC}_DJIRkqWPDXH?I1{QT?BYR*t1<#;i@bOZoW?JlORfYJUo*6Pi*tr2Hq*Fw2a@TqUT|Z-aZoCS8812lqNK_IzqNfzVa>kFp+v%dH>0qUuib|)jS5b87r{!eg5<%JoX5eEC}gWXQjoiQphIGE3PSxn*N3W%(Bq_5f9JNY-M%QYs>l%mTxNFLS?DxJ)T(K%$(*nJ>M+!$o2VQv@n44OVbTc@W&eIpn*24hD6y@ZoH+zO<vyDnHvKba@-=~YlVi)miI_!LBiDHjfRsEB?~})0zJ_Q1wUv#r?ue?*j-$1ugY3a)O#;S&GnTL}-Gx|(8Q2(2^$nCZVNNEUylBpa@Y|SiMu%1@GTcWyb5Mq9lJ502ZC%YsL^MMQm#n197y{0tQL}5hetscL7+-M1o!|IH6N!q@Fq0Kz{cq$aq!jKDW3>mDJ3@dIl@goYm+jZs6g<JS|4-<kVdN^;zDawmdPrzKQWBt}TpvoeGn$v4_XRq%4hP6FL%A7{#Fqn*3X_-Dc~<M{ZFiJ!XEw`8q_LX%T~Q1F0w=CuTGEnxG~lfyf5NUHYl@8(4PR4HiKHCUZXhqgyP6{3FuK8Cz1Sd__<`dMyWg9Wgvkxg@XRaf<lsJ^BCk@{;ks6)LDrKV`dR%)-`<D$41qkbI};r-p6+xS!_A^fur3-YKQ80eu7Uuo)Yq(0UoTq_Qj-k~`=JpddsZnn55=WbmEWiD1f~vETFHc`rLJ0*Mhkog+u*h?WCnSKc&X(F<@z%KikQcRv{@}2(_y@#2?rh4{J#z%dw{Z18l@@{w=msb-1RW2&41P8=p^0fs+<;OAY!ITSiNztoF#&Y5{{U!H+i;dl1(&=McD?MsvJr&FQET$NM6<4)^ZI#l?uZ$GBuzl>1aXZ>VP5bEMh5xFsdfJDX$gV;K*f~)e0pRf%g7~9nu8(o9!dfh*H@9C9aqhZD7=acsJ+$Jw1T0Ax&PZs5>Piv7DBxM|ej#$%?yNS`lY(G}IlA+(;u!4%T`;fw8+Bq10N6UxYp@cc#!n9z<MXc1IhFKGij%v(%5fya}+#+RTo8@@8g_HedpV<j#eZfpmZoXoEYM6F+e=R-=>oo3P*Nc2l(z>k+ZydOjI;k3TQuH^ZAkCInRaz|2pbcwRhbn>LiPbbbN}%{f(O%z%hL;6?P%RbWPN!Dsz_CIw)EY1K>;C%Lshq;&-Jo)RKfw_nZtI__SX*C9PFvS2~IM>H_=FUaBho_;tX)Y^X8j{Q^d^QB9UB%tVoOnnR>2X*chT$BfN{otp0!2J6*Dwv2Zh^WiX>M5-;OUAy#ojP7PZ=6-3JV=ltt>Hq=(HdUga_;evRT;!;p`ivA>GUB$9R0XxU^<oG#K}6(Yru8``D38x&M17jUbR?6*Lf+e#OcG+Wx?QYBZoRN#JX~qke3l_XfVvO9T(~F;j-9PaxV_#qI<078+;+C>LTk6Iy!X0VU%<<D5gla18wOKnmvQZMw8$q%)W+O%DO(Np$Dj|c*S%#5P=LE<4@Z;Dw*zN_((GqAC1!1OvU&h=|!O_v_4;}7*lepiOkw8bK-_kA&?;w*iT!|UTf?U2+=P1hp3jV4s4le4;7N2T$Y4aFo3I2BfDkkcEi-28LFpAgpE~H5-*F^(sHK5FM2u<7&<e(09P>Z-#!WHWG5(<%d+;ja?TfU@Z>3>EneY~M3ef5xa@)Y{CFWXIB6*U9d@)tgjvYsH?y0r<eAlyx$UQSu$gzRNzCw?5!h;<PIxIh=iG0l=f!#>@+5Xf27X-Y>qWf@eyOK^Yqa>K4iMDdgSG3_m}qP3;Yew{(G<nJ``G_9g8z8O8DS8!dZ3acoF0uqk~SGcB%??2x+`me7UvZhRaAUOgR%~?ys@x#l7~3di-@B1nwR(h+7*NNB1lKyXb-TU9W#kb(w%1~>2s_hV)krZB3h@4zJhIuxfCU*8`jLE{W~l?^D1v3@+Y>b?H)FUb%v?xqfA~LJ9?HDmMjB4YgS9Ex7Gg8H%y?pbgRA&Rs1f$m)*-u+;|~%DE4D6Y?I1YnO|jwQk4U3esUaf6**vlVz1<x7U1wHFPuh~kKom{lL0bg0?Q#iZS2j+<U}P^4Hp1wZ@^m<^t@1C8JZCPf8)nyU~h+Wa2)zk4{|WCrJLn=kKb*ZVBD0}DosvT1c8O<BIW_bKx<$BhFfvA?xYCBYw=VGU@xYe=DrzpPR1uL(N<U7#Ct;IO|pEh*mg1-5F?u_<`2j{r)DIDY)#=pp1Q6HFr#uDP757DqfiID@K(D>)1x}OURxF~{*)m5Hnyb#rVaFPlV@Il-i2dkP}H{~2{A!)3QWq_%bnW7UeV=MW0+N9YM<BxW0)Y^t`P)7zTu(v>k(`MF|AUg4yPM?UWWKImhG?Yo?*{*pIK?9A35Y8LpIgb8`9C1{rp>n$mf=id_V9vQ%2Uc2GHmzN@4}KB+SBWHsgmKl?S}(G(mqUc)HwEKdls}%Z1|0GXA5~9zVediqg?K8$RjOr1^dU@?huPsLK5$;KKm9(9s(f!eHTY&r}rqFd#@c73m<l+{($hNpz=M-X9#5gJy+?z);%eoJKcZuK^efikdUrUR+o$_>Z6D=5BKk7A676HOaEQgoFd*!eU*cxCsvU9Ti?UchbA|CIC8RMc}j}UmIK{<b&fn^HMWD(D3P6g5r`%GU3aX++Koy5{xxM2r^}&=bqG1*0E?g>`|YC76>0KcpETx%Zv+gC3O-^znIW6G~du*2dh(FnoM{_{BoB((7@vRm>%ODl1ve`%v_p`TK<r^EOO3qI(|$smvBNQB~*KBN}L=SVJN|-;vhJguPsEl{tJ;x7g^c(tPn(oJ1O3`*o^`e_TlHVS*a2&-)e*40HfI|5d^Ju37XRGv8YOa0dIYw6va=G1ZlLpA4zponchFfKJSLvS>WhG2o~IvZ9BBE<b+7SZ*i7%m5I})x6T~*hB%Mg{Z2|El8ty2Q;fpfGMg?|6+tXGUo8_kMj!+r!9zJ%l?`p9mJr*jO}sx9om5?Z>MXsYS-uX54@|iud3IrGp#~ycO75bl!CZ1VLvj0!dP3Fl$hY;kC7Yqz<lz$#KCc}eUX3PVIf_L=i=?MVNd6$#AjI9eN<|v%wv@tPwF4W_WP6ybU`##d!{3&nCRE4BGv|%pBYkDXs0~Kk)B505jq^KT_=fsm2cCP7-@?$p%wSmR6jvU{-KGYrMJnsxG?3SUhcD(1qk&WiU^FUh1%P`&)vBF295}wi?g7z~76BXL%(?}Q4+}(TNfVSmxSb9so~!tB!`KZ=NPq!im+v78Rh6yRtzu8eYvGYLNxC(>C>oKGg|C>X4#+Mo+1K>qMy<)!WjRXWJl*XsGSRx?Ij`X{b$zIRaUd;#cLENN6>9QoykJE;JwFteA3OE!1zGqvE^I5xHV8I^+_WAQfPRQBx;#bN)EmNqGL;<_-efRNth~>LOTVF@)oQL1UXCoVVu#n;^(`mI3btpCBuLPDpMn+OIY)IMIyIW}IhYdz6}lw}C&+)$c!M+Es=Ps7#Lz3SD^7HK=lRAxWR0s05%lVh`<L8+H~0@rs(unGR8y?lYp>bd%FUWq02o;sK&sud*`o%qdHi0VN9cx}4q{Ef(8vul$+19!0@+JaW~d1ymAe{TMM$FEkoG@ze%e3W+QA-Y_JlS!YZ*6TAuyqo6QF%r&ut0vr1;itmpJ7lk_O}175`@br|F$}=rsfremZn=P_c%H;dcJsf)fOCHrjPzHPQ2H11(0-tVLIFvcXJH)&ZDt^niUTW;P)mKkGxPuwV-yhG>R2?#+qs7?t<c(S#J)ttD1uV1)_ehNon{b5kpSqqPcAv?K|jrBhCBJT^|q026myEM<YgLB<4O^E=}Iu#idCAL-RhkeT#K;#sw70aj!eLgi}gH|LWrUU!o@zFy=0)H3|s@l@Myq!&d&`jeTP2m%D%mIVMhBli_A#35XFO$mqNDrH0>Y{yvbnx{pf?}4B>JKB{@M(~BpDkF<$9aep-UmS5#MC`%B^Jlud_Unpy-yHWmxWbUJyj>5eMzx8$c|G#rOGR)JtJhP23IVw-$au)j{}|3{?DRlQ4E>6CJvgVCZlgBLDxO^@#FANXV>x7lKE05*7u~w^yXte{iczUAp=%F8H&D6PHQ0T@h!T`l&bUeVX>m{&#OWX9`U9=@RTspZ?VQpxk8l8)U=t%TSlOs=h=rVycboNVf{Q&*fnL5f#Y-zML^p7KOyMW7K7O}zrg5{<liNLGc`Z{WRXcY6WdV0kWh7y4M_8qzWM?SHJvKi=Dnc6&<IUxbQB_+QDo1~ZLHQU$Z|7TRzEo}|5`jQAxp8AC6d*au&Bx<Xuhov}jk^txoA8V#>WKYZ!VjsHVFeZXf~;`n$trU}$ru!)=YzIYi5~}sZ@hU^M=laZdu`++!GZb@KQwg;4W|7*A=l;u)l!n`w;BNROZ_)x_jIaw_zA5;x_AFBK@+?=-@UN_s};;^gq~o+adP&{?XKBNnNl6Ozzt|SGVvkk#S8gp^$QcTPEg5KzyR%xzr5A;49g^FbVZI$7vO}(!KM$WkSvzZ<s;BPengTCkrZ-rMvPgWmAZ4m6hbnEi^+_jKnis{GMxPPjddoSW*%M!XCBUh-v~T4Ro&~ZA%1!xkWjq_ZW@&;c`?CZHvc4E8rgmF@>xHW-BQ3y=VZ~4N}G0<sl?=17_e3fVe;VD;qxu`Dut+5s4EBU&7{DQ0;|VIP>W&PrCgc}>oQ|~KfB;xX`@R4`gi$WFauyGxszZkzmfUU8gxWa1*36k0>;*w#rEh6qK{@avVP2>ql-GcGlprma}oc<sEc`|6IuSe7q@mU&x$(Nxi&#eooy*mAb<hT@NQ-AyclmbbZZ&_CIyyhs^%Hj-z}5WXte#Z2S#zAb@2#<e>YG3z=>>|t8ad{-{M7mjxj~sFNDv3n#4BCzF-k+D-~`MqKb0!pg5M2yv&P&Ya`ajd~J+I3T#jxsuIr8e|;Rb*l#DZn*&dE3Lz~x13h<1un9f%-f!E78?*ycRZRgm8(4ZfU^#?Tu6%_FG$aVbtJ340*Uobz1pY((_>_eCABKRKUrb<vUX$aL_9&;cP6MeE5pRW|)dwz0I@O{PBU%Iy4ImJ5iuHQInaBupR->w%cH}h?uD-<6fUZXMI5i?NOTiqZy%rV{5~6OXHtA)ont_M%%vS^ltB~AWZYjNA?lf)ACr_&nAGN5JQb(}oC|1|1qEg}mVm}!+Vf~vE`#CMII|1-`P7c)5em)?hIEO>|C({rj@Sjz~aU_UfA-7kKx;_9=@byD!!=yG%Bi)`GDRAIfJ2ikBu;ral9>r|T^A<MB{`7NK2LRWVsKy@#G~$74$|~IYpX80_*<gm2k><i14GsN>l&8M3i=$zi5RlXXn`Eb5b*_>Mv`}<5=ih1(DLQfgNA6@q-A~_8yl|%c?AIDoyT717tH1i$XdUvYW(TB<^WB=zC%w#BhhKP?QO{7~T@2?XN0TNc6(#EhhM$En=YT?uN4jtU%~Nc{N$vS^Mig6KjR*DPY&sQaLE|E9H&W)TDb1@+xSXskB}`6`3CTB!OgObd&LA?HVXfIwYysyS0s&lgHM~+t)8Zz*iJYKF@1flIv6RBAbcQr+ab>d^Zd|$^D&`J!#ki*HV-hl^T5S?bpdEllR63UHwCULIYA$t{I}P@N$sKHGaI+3^7gfBwo%<AQmtdO0{>;_N5b~Y_G20nk7~SwF=Cu3RwERcZ;}+7s6+1B%Mh!<-mR#~>qJf2ksOR3=DBOni%r@Y1n}SrVhTS2sZNFtR8K5O>$|uMHgR*p&{7`VeY|?8@K{obuj4*6`3;rU(&haTKI#7Gge6w2fi0gnanBC0yU#Kmi&90Sn3w|0<0uOV__2!$f_a}fnH~+FwvQ-9181p;po=7?3$*<WujfX#syx2Xp4TH`z!K21ijOcayZ4zxVeE2yUwzRxRI=7BDsahy(>lWL1%e=!tFnst$8Tl#)@!frk@0LRa7Vr*tV#$jWy>C2bb$}&SVk=`QXzStw0ZLdR=YL3q>*JYNWToY#1<`Pty@&qCt3CeP@b%A(UImjU&vK@@?9cW1Xoee1+J?d)h1Lr@bK9`xLF3cRDCZ$c$LTFI$aYQ9Vk*(6AHhcRZe34<d!uDFb7M_OBb6Oi^e`B+Og8B~nf3rHNn1P6+%h|9?+~PuUd>0%+>cf|Z!X*MHHscWPw60v>(cO_f?{P4#i5Vnc;X>&JEYNv=`M{m?%W55#KLc`cNUOz3ch91eTS7zh4S+GMR*%#&hCQaylGl8AW<rpn*k#_1NEZufD9n-zQyeJrisjm_xxxIFujOu|8@k8I%L0>(!R6tuUeW7e(fgwQgAnxq)JpWo_GzT<dcGGifB}ip~J=riDFW^Demz>9pj$8rl`=}h-^a?4WhGI7t8fQT$v!)fU8w9VLIhANeZ7QH^b>!4yjbW`)5Mf;F(YFe96$1KKA9aRE3lvbxbSjVoZ-3fnE2Z<+j#=t4?*<jw`>ipH4cm+qTsZYU8z)BP3riYdwAEPtr;Dtt2rSAI;HL9P!u1Mn+ZF2#gJW7$V{ZW-SIl4zUE#oj#@M0NjB)D4I6KL})Y$0(O2J%(EyQ#~nH>)|tgE3AQ1*3t_fMe>}SfwWhv{dR00KyP1oA+-@_(+&oT!?IOPI-wQK-m}GqESBZ}qH5ZGnp?N>iq04!$IVES^Pt3GXDou204XboaXUmM&ltg17h`I#mvyoU{o19UNbq^xka|B9TxjZ%7i-)v_a5YcDCOgD9!9rI{$syq#X-q4?y_t;D{iI7#B~Ym?6tYpOJ=|qDgWWoDTn-$vN~iLh=|3p@M*CGoRlX+Yjv~9#2JiJ=Rjq}>F~fl)=!=*{%0CVce+#0J-d8G0T@c*!u|YXJEwRlxHu~Up9~D6LP`onBR*;Jwa=b|46bKgLmk#oqs8h!=p?0SbEsBn$&Vw0HL5_^WaS|VgDbc!;+Bfk+57qs(d0(OJujg^&ckU8nm59Kq8KtB2ijP#c0?xC1daqH-HE;!OzZri(wuM>*2@T9a27ID^vhD1?TlCIV+@KjGQcp#CAZ(EY8-|hP*&c-dC^KZ>ln$)|Mp!8e&D7+bg?2d1XA6KJ1X7+NL7kQ@Kg$;533;B-wCRl}ODzfNE{vodCSuwia0fw~$7Ec(y}vmWD1YKsjkJ#x+CuKDe-)yLo<WHztId4CGwRH)Hic2$NTs2-$wVs6SSkUenN62~h9`_+q+_RdYN%))2O~s?hah%oV6CpD4t|biizhiYjvf5p3V4W9FD`W78sBOhy(^WcCkZZThf1XqaWkYKnMVGS8dGFi+Fw11FtaGr%QB$g5bl|QZ0s=|`lY{ifFS@<S)%)Bb><v$<wa&~F`iaLK=KXNn-%;31nrAGuXah2*dB(h%mXaDET^Zi$-zyIYu5}!;xLB0uH%(CGi8HUl#k;F1#=?O+d{!d*s<}SDWDbK8-J`>Sj+N6xakn;bCJ2e6|a${IbQzpfF;x#pG&lm1c$^CL;E?+SrWzA&N0R$&WG8OyodwD?>_6yA{Xbhj!otq4S%t#3wdK@Pc1vyei-PlZqhv*6ypb=zyUdA1`-5~1L*0i!1}jZr2^_^s9%YEh^%u<1E)51btP;dMdnG`SW+u^Q_p0@gcy1Ku)6nP)uFYnV5V#1Bl*ZXC(C}PZ|O!o(#K1T(jk{6OVoPv&-m!B6G-qyc|AGPFOE(Clva{LKs*fcHtZ-)RlSrvB<0W7#XRkmNpb+U<fqWFD=(C+gcyIJ<P<<>mE;V3vsZ8tyn27>BBSJQZpV&ecOJ+k=cUOW3<E0pc?Nac7)xP5uKpR2yC%ev026{!F%lj~DnMe|m0+(AyLkZ}xUaP^9i)>W-g4d|uk4aypfD0@rgiEbO>s{H3=`d`1qHO^teoT_ZyYx7q~--!*ts+-AVyWl3e0gMV^dd{S1h|kIa}fyovP@7Ofufit-|x=9p|t@XGxAQ;CG3Skc{0B*mf?RU=1CgIz~g8ifyJDuu0WzD||h<SbxxZsmkee$JSHge0!f8fME2L!~D3^iIht2KI5~8gtUNSmr0jCUd}usW<%7^t%y+>Z+Mn02^#fzaqq|O$U57eUAol0+Z-D8W=pHAy8CX0;!G>_CNkYV!_i#<;0xii4;v={mIXaM-;Mxkwu>-Gn-FMVRFctq_O4NGoo1<+4>s?qJWq#1H%?sfpsFQ8I>*_9Up;%tFti6|DVEn=4<H$0CV^{VMF@~Ujk*Xin*1TO>wBjU92t6N#+$!xapPIPU+#%qKAl=P)OH0T;|pVz$laW}_SW#wBd{y)G2O?cdboi?yHjGeG`jz00YbvNW0^+__3HFdxk3XzLE=~jLkk$Q@Ql=+6Pk67@pk5pcuP{=m+Jl=+zwnyBf9#ZU{Ac;gRov&Xz2;{(*i4b={=6TjKWc5=|r_k91}z&{lk~}XG&^GkSyp4fZd{wC!V3Bht{Tgb1ltDtROQ6x>UA~+kC|K6iKvVE#e_}Qknx|=TY@f)c$Hr#Xcr6S(VpjuF{H7o*~5CcVpON0F++OFJ$+8Aujdo0~a$GjmI;R3j`Z}VaDS~itfcv2^O9-QNB(1990c4ATtLcO1Zq@1JTH#dt)V4f|sf!0?iOfLgXdbQ|6>ZpcY#|v*)JEzx!OQp-Pa|?R&E{7+V;a9}i^Ia-NLQeMIh>a-7RH87XAp;HX9cgJL*bFbz&E@1WzqYp?2g3AoAwzN8l)NGUj2uB-V~iAtf1Zwf?RH-;~?B_pQVs|awx(aqhQdMA(}m{A50QkPQBhLq1+HU*Vq3y0#gNzf4^YB2q=k`uBuf@TbhfCYHNcyX*ufHP*e+!0OrBl^G1R7;U}0jh!q;4vZCNWbL6BhS4Q>xe#{sCf!K8<b@f9dUZ7*fdIxJ8^W)$+YVt?8hGGt=GHM>3#txIcstmMryK*spPcq$>wBBMJEyESwf0Of<41`(E#(sRs<WD8qV---Av+)^$I%I&llCzicBu_FdC%Bb08C}yHw5wvR_P6aFgP9B2%t3ZRpVkKf=vg1g-kEw-1o#ah!aTmO9!@XgE)soQ-V1Wk`DDJV{OQ9j!k`Z4gx*RMBfwADp-n#6}E{0TaV)A1J^p`#e6Se;`lDf*h(r4aUsT?)|=W%#wxh>hbJkp_lAYt@1w>KsZIAGMLlyzCAaZP0TPC_8yCNHl&q)W4ZXX3LC&0wGI2_=Gx;oykB38R=jGiE<frilLOt`_!G82O+fg}<!ZqaxwWJp&ZzgoKo4<JFE@Pm1=hrq_mzOV5YwG@?<3oA)D+vg)P(5WM_6jm)3<FFnFzWAP=bkt2v}Q=L4*Rz#2%s7MYsMLIO)YJHKMayKuRR{>SQ%!BfdLA7ENs$!L|&S%X$LM4=C0*zM!CJ!B!F8ft#!N!sv$a+BpgE0a`mv6>L1hI9I>8mniCB<1x*2;yF{<$#mT6)(_|?3Z3ixf;i`t#|GX%q*Yz;?b2{>b#8hWFbGpHe6<<kUe5q%dOHqYz`wyk(tJAI3w9M61W>Cej@Od-dhCh(kmEw2JWsoc#X_d>K87}{Kc_&R(gbhA(x3PsuW+?|!15ZsRo5diXEA3QP|fR+9I02EwK=MJV7g)-^@q0VorKRFeyGv8?TyM%<^VS#dDge&w;|6+j~vEgsm7HG4f+1H7mISJCt_2gsv@0TJoSH5ud-KYyKjv_W7)Nz&4NBZ!BzG4AYIPb6=)E(x-VXOBdl~pka^Cj-;x)-bjtke)=-iNXmjtQTjmO?`7qCAE?!^k*Bl7nE^JbFt0ymdJfNj%e~L$#FwB9&eZ?h>|Cb-F2V9ke64@oYMe8p#lz@=Qm}%Hl-5Z`j*B!Wb`AxG`ly<|;9!NsBuMgmJ{cPeiQ(_>DkW7cMZt3O-iuILIR$Zpi50{GtF#ut)B0R=`KK~G8<xCjBn@BoEtKu&jf(vZBI$W<NW64rZ)m+nlBFol1)Y?TJX@+@Zt>Q(DQiojN@m|;5lMeOd14colx4suiCdxcWwI1q|2oSzVZmT)6kV4g{7?HH_wo6Z#QGy1S^3Zf$7lf~)!Hb((raz`<z%~ZW@Sn&_hiD{7Ad|@pzEH`9w7R%!>$+l56HA5Y)r#;rJH{0mTQde>SQ|T|Lermk3RTK5aissGS8?SNku0UNfC@+Q27i3Fwcbs2UoR@p+!zOzg(IJo6<nHX$wJtmRU|_WqQ}7V5JLl3lDqSL6)cq%YZ3eUAF$}df*yq(al^VNZOCjq^xe*Egu*Oy`2p`wbWH+&lLW%WlS%c-DVuPqdf8Qmc(NE>fZ5V%Gty(F&;*4S<u0a5__}&!aBGRzOQ#Z1lbmL@DoTTmS%eXRwPP36Gtm@|1sg*!6lpuCSgq*Bm9#hOXcefC%j0!0;|@?qkosIrN4g<O@<=S_gC8-Ki-;*ngLt^_PR>a5H9_MLEi7J|dVW052B~&gq-GB*Wn{uDHc`g*a3WrTD)yxGN?;Q#iW19hBP_7O$VEn7y$OBy69V}dn$!qWA)(W{>b)Q@je@hjYw|}jMouE4htgzN5PWOTJX0Q163So{`_~ZkH4_ts-nE<cTgHy3!$2IY&Budwm)^;`6x`s1zW`aO3^xDTDdYCo8x?8l$s^bgX8yfI3a78AA0T3IlTjpq!AT->Mv((O$(6z44}|9Cq8ccu%ivNB^1(+e>7%kSo`YqNwZRs51JXk>;m#t2bZfEH8e_1|eC0^Y+)XS3sz67bBgVHII4%Zt+}u`=Iw*xABLQBBYVb5uhjOR!HAVjdrdcl~xWXM$@J+s$|2DQ00@PU)rR9i<S2XU?N{}rf4}_3=defnl#codmdyg>1ps!^pV;tb@Q>I({d&JtHC4o>5rvzJjS5Ja~mN8&hl%G~5F*p{$tnS-s<~3w%YPi%4n^&L(BT+4;eyFiHXL^+rG~2_$Faq2ECd=+3XbhjCZc$uyz9L%TEe2e8`5C6U1UUT2CTJPAC^X(kO5Fvbbp6Y|A$*9_J4G&A4HsC#6CWw+fZL(u!m3&hai}#=lj{1t`i8)^PCOhMxs}L`RtRe&K=Ig)Z+IpiIeJRtH5co|0&#0q@?Lz?IB^aM^pcwHy0^|}iteouECeEfym6ti=_~PSU6m=$1_nH?oFF+BV~Pbt%5pN#aCmvB+asy*u{oZfBB=v7y)JjcWSb$(+_C6VA-|GIFj(-YE4$voWHx3FRN4Zo<YUwWR#~KQzYu$wXNImZ&R7cugdG;e?o0NzilY2zrX|I<CPYR35>dqv^i6myP6`2)%p(_u3w{~wxMaF@7dma+6w<Igi4V84X?uwIK%i+?Uz^eq#TrhOqm>sO!6T%A>rD3s(g;7g#4|Y!UuR2;A^;^e$p&8U5w;E7Gc9CGYBk%@BRiL^37tjtqII}?aGamZ#M+liU)qK)(i91fDj1Kzqo*U<WMsU?|FQgtI4=UCNDC17l?`v*2}_VRZ+?vd+#Fwof-1m(jahV;5ql&Ua$&|oI>yon+@~*nkX3|ui#3jIG0-Dk$KS*>f?kJcohDSnx!#<driGHPz`yqLtfDIEI4R}1UP<bs0UIv~RbjFlm<o;;A_^g$zoL&u1IRfiCsWL1e;0#XH$Bz`dIT2+O%;L^LeG|vWAsNy{(X*kS<Q)dbtI^3B#TL14Ma2=<Ea<jB0r6*cjI4kcmgwZ89^pS1bGE-;o}+2c%{wdHGRp931<SI6^&N~G3QGjnoJo8_OjSdlW;j<96VT%j~egHw2g}mH(6AO#ZgKC@k&cr1g;U0MIdgZL?=soJN|ci7G@!hSNc4!-okU@*4Znj)!4X1q&s;5K>w?an2;i3`gOfU$U^Qi^K^zLrgKX!N9(4-jOdTi-LNZ<LNXm3oB4Jj>?~zS1@*D$s=_`}>?hf>X?Z<#lBjh=Wj#COrCZO5(5o`cNTRevJ4;dz=&)f<-Az$p#<Tn+<+YdFMvP3ES}l~C<hRa{R)G(0_g%qPsf_h**p4%ORUL-HobnIUfjVVEHeg%zk=#o<rdbqyDIgh?DG24G<P<m6GRIXtWV9(IBJFze%PdE@taokhgL=ubBt#1%AkgB1Dv<fXZA<DUBQfc^W()PXOSbE_aVHW;bA<AQV#}DrslPnmD!8+uTOGTFqE|@lbDsCF0qSW}1}AArAeYhy;=z}(m0Xf)Gr6}fB=}tHIf(e)O$}?P<77;dm}VwblLn9xE_Cc73G=~j@eaE|GC&X)yOFV28|hO`mDr}sy#W>?6;02XcOS8+4y4AV=X5&i7(ShT$z=adsU-XfQahYC3n4oX9DEozXnK@DbeiRyEzI^>e4idm70gA*h8{{p4Ea}#DuS`hvEIq{?ZO$5X&1;8o3uQfHaWSF^@19@L^HQ16|-|sC@Aal-M|gZUDi{!-)tYa3B*CLr{Sf**&7g;s#0#n72lD-6}A?<`XS!P9-3vlpe{ywLY#cYJP7``NenPii--4QL9-b2uyz_kYtrn;cMymvl!?FQvgWU31UfdjNN?D*hB4P9I>*3FE~hX+EqoW_Rx64DEjih^UH|3&>6opN7MaqN=+uA#Pi>@}gIPK`(;X2M+&VE}OrV*;lg3qL4YGwKHTV?~TxS1hch4TL$mu5(Mz8XvLl7{q;snL!!T=4VN=2g|(u$??sEtgmPEV+ry7Fi?^s1PJjZubNT8+ZI#E|ZC1F=}8yx`_XwE(qetXMFO@r6V5gQ=;uu>T=V;TpbEkIcbbo^nmU-c_2DA5^|h+y+yE;eK!h3{$U=<x>xHefPk%yBs1#){v;tXc)mm^d+8#%Lnwt0bxTH6>=EVw+GJ^=rt$PNJFv_?2)$Fl%PdVZ>c_eVzv~6Cn%of<*Q8k%-q3nt&u41w@O0R$Lk;!!6k1y_xnm|iQ{t+6egT7@9<TChp3uUAQh+JaE2<5KXZGmlEKZ*lr(sDL|+Y;9w2n^h#UeM*9M1WD8q`_*(obWZQ8xO=7eLG$$qJ`vGGW^sZg>hO=G2n*POY56A<iUDoM!x^Lq(ecPAI~K5~0x<!R8OQu^j1@QISN;J=_Ql3Mvl&j&Ptn8=d*)Ssd-CxSSo0%9T5&i=l;se~F^QBAH3{D?Hbs|K)*;)2YnDaa2mauDZfY%?LC+&@bYMDIM=_vg22E*C@`qz;sfJ6{WaXkPb4wvcUqFXCT7mJ?u6AeeD_?EuIEhxy$=fCq2tTr8xLT#G!^`%1q?4O~76_L#*(n*&wIN>ny&tJ_g6lnoV3Y9ahx9n<&)kR-=#IV|5j{a#<x^Y{!qTXPK`El86PKf0a|+YT*(EbWAH)om!#jadQ!J$->|-DsN$Ckr^99SU;F!pCiP)W|8TLt##5QcS?_o)&!_AZ*eaPh^sIW%&tUOin=Uxfb#|f;5mb6gYh`)nb|s<4Bm|20>uqUbn}q?Jyk!M1cKLWwtoytGkWgDXktQ5zQ!~Yit&pT?8IXw&-Uhj=k7aXAxiOds5ZI;WtLKJ}$+)Mru%i`?V_!tZg~Q{fy(k%2%WiQX-}5Bie=NYs9Ajd9gN814LvP(^<bdsseD|X8w)hQLKVr83ygQSPT=#<CO%BVq^dFde>=Qa})5W4;Hk@xseR53H4U!j0_GuA3*Ju-N<>*=!d(YSX?3y^h#c|nZ(^5jwC3cZk+87yPQu34^<_!{sIXR=<^O4ARl%Lq%#oo;Y&iU)Z#zuK<@<oHiau$Us}lI&Hn>TAdcbevwOlP=o*Po4h#y>n0oG38f=jb3J!B!z8%gf2|hC5czgSLNJot!XI~x3z%qz<CC<>u(Z|M)$V8jq+n*Y94c^pzkw@qw*{M5IKqy=xXh>bU3c^(T`1D<S=yatdF49wU=RJRDh-pa+_h*G;uA=EfW$;c)P87947FQD%q1M856#UlcYbJxhm~hIAdKZ|Y378A3gmH>246kLL(131nKNvp7VQ`7SLm_8$Ta~cPhNDNY$ynL#sK>gL!^MrXbkyQy;5znt_|@sB3gWUQe7g2j?Rw*^B-}Rq(ACzatRS*^H9DMUI%m%a=lG;f7$UV@Toe))CL3e<_0Siq^bR{OLr?>Dz0U?*sNhae!MZuhDJ>btdQ_$`4a^x-yc;<)x3}9C4GyD^g&g7jB?)9Y=9LY#xvvsY$dP?}LVN9$m}tR_{XR9D2O`90O*?(jh%Dc*yaAKrGQV2QX>pVSOjgzo(4?R_feL8S%GB$lzX;WN1kDxj-+~2}8^xvH)=+=avmb|C%!$MskM=K0(L=w<bW6{$o-8@H=z2!dNp#$uxn=a^jJV}-?zTH`U2ATE;jEln+I{vGR;;_w20g^(mZf9NVQ0cjw_dck_ho)rCplx|E|Lu?=2U`#A9DJFD~_o~7uTIZxwu2hpDtLj6%k!I(A9ZT3C@WAujIOPf#703nYZG?<{q%?AfCo!F?{Cl%4;hkB{Tfp?T%#+wU=~RjXR8R)5Az&oFhi3A3<KXl_i)qTX*S7q0TDvZDt{AWkOksY28lrZdHdfHUt{nir`Pj-S{|3JZvMrFJl8L&-Ui@zt=!eMo?|{iV=7*yH|)ZQ*pg-Q=2M<A#~E<T8+|QS9qm&M0A9OJ_D~rCy2jPka^fjElZeuF=?}hukOi4)LnUgr`3iRN#m1L6nE+#T4MZX#H43CEn)Ul@Zp!M)6lp+A#ROK!J28l6^bW1NnN#03ufigYSy(UUM%KRF9<&BO2_4nX7-7^dQ1`#vS@e@g?QJEkx%`XG(euJ$~SqK1#wa!Wq8V0hVrbiB+5XF*?<O<>N7Nf6V-s$E*1}<qAjs8b4CZnr-=fT1$S>MME&=y?Syoe9jN9LhtOH!q9oNiuG%^lv@!l=TA=aw0GA>#sF<JfCFM6ChP9!DPqU4`Q(1?^SR$2|!DB-)*T7?<gLt8qHWmF)w5)Bbr{!c`ZczxSsOrL)n^rAZzH?<u(!10GoKX0jAD>lDjd3CMKc(s$_U%&OE?7EoSiMpulF}49jeizJ<~W+c`A}sQmW~%>?#Ih@$#_{vAT|nTM5q~r(R2-ZTTl?->4FCZsYtuZ_FFnJdX6V*7cpE7P9Aqcx(a&^uHw)-`8dEF`emD0Wk^JER0k^mUY4I<WJRZ3`f*xcJ~kWWVjRpiOHs|fHJC45)N|t+0~uHMK8q`1oEc)`db6z%*DnT71=nSPEAr?&fU83hK@wONuFTd45W3s}U9N&CP*m`E-1yah^1O+HLbIoQKa<O}K;d3?%#z3aAuTFgFEtUIwkbLptXkZ8a6+I`1dK)qqf|7|Wgc2dt<8Sh!%NBk0H|3I^2rijlJdx#5d%KD=g~w5*xQ7HKT@QuHc$Byz3>3()x#Tp#p$FF0aG+X|M(BoZi}`b<BKPE@xTguwkm)pAtfltbPWb4fOc1k2lvfyq)JdcJK^cy0?;U08U&Q$j+j~{8@Qm+LvSMho2i93=;0plg3O1<Qsk>00AxQ8<$`S7T9$+p!Pal(&b?v^>DlP#99b`+$5-Q-KP?}i05HJUKNW0GJ9!c?3PMa5AD}C_MZ?BwF0;>Y_9nw1Pw%F!wdlF0tgR}BmEgaLMPPbD0jo$xNiE-D5IfR4xAu@xaN`{z&a2T9XdAWg)}2b%?-ytn@%GZnqj)%CcccYejWvX^Vayomo;yPmP}7{IcFo$y`U^>?w-U=MV<Z&_V47g<Dth$#Pa!;7w+k%IfT@j>^NG%L!#4RwV8(HyA5&3K+X9ETDOP4>aR8cjybqY+rZe<T$i@V&CATSqE`pZ=X-#PVw|xdqgZ&gqOcRr2Xn~IFn?H$5x2nk}f#e@3Y`&f0AW@mNIv#|?AP1G-9ZmI{5Q~5XE8(=OU#@r(7I7R8zqI*@!SFH<Z&)7S(dnUZ*RX*nChh0iYsWjXL`>66AHrScwVVKrPgpUT{bnWm5V5Tz;(d&Gv`BI$j#v7WI}~S3G&(|<h0cGPOJF8A#oOwR<c`2T7wU)viE7}$gX&@!8ynXk&e8k%<}aIE-SXoU{3IQS6o0&9_n&Leg!al^g{)L95=tEf^1gvBL?{EsBB2o&gw=?oK$p`h`dMF_+CJ=Br^cORF-i^2&7zOf`H?wGm907r<Z&zr$H+Y9nP($%$gB>@1>IU61Ytieii9}GWbPAwn4n1^2L)L5J<Xb<oup+5Ac%&R53Kbxa$)qigu(B-X8^`<zb!jr#RJW<Xq&JCqu`zB*n=DP<;C!^%7aB22;MC-T7UNtLEc~Wqf5DtUwB9V%#6Y=x?l#P!PcCfn$oT@K0$-D&_r-VFJpTojJ)A@T9+tEFtFjLe%yjJpV)wUHg~FNc|5dz1O7LlPs=%RMuoUWXefjsjH@Hb+W8*{xYdxNwM0~yg^J~N38-S_@`ns1&Fl_@p(ajcQNe43VrpP6YeB&MZ44z;_GYkQwU{k0)&S_<N?K){-IMVEN<_kcM;qSo#}P?{vR2WVn^nINreZ`^DIgSE+$<Ty9-VYbzTi2@?U6LE;>(M_<`}io7oz6;_O;MMear9lC3)s<bv*W<BHWUd8y62o;xnhp=YBu?x3wXA1|%i>>TBQOl(l!Tj~OXU_6KF##ML`ub9PW?uHW|&FtG2$qG`XN%CXuzc5$%-0e+zlz|WE<hBI)8=2Aj;DGrI;z!dCj`S^z&J}C3Da;(W#eF!UUaMSIxg1dRpmYo=Shz-%QvHk-Vk9qeq@rf2Glz89@wWjH?GNK?{4m;|Q4#*6Jg=LjmEcA2HjPE0BxUsgG*9jlP#gRF~?zTF}bM43K!Obj-;o_EB(Y?lnGEV>}nzwL9_21j=%@lyFxmh%4pF;EN$B`AV(G0L^fvIrJ?FwFui{E=<xK{|S$x_UHL2Dvw`{BA=SESb{@R_qy`w9XxcV#H*JNOJ%S%ED;`c{-{-|AM6X}w2X6F4jY6#w$`L!*53>EVXGkPWe7&(@}qi$0f97??IUa?$cwB(wyu6)o{nq{5OQWE|*6&yvRv5v_(y@dbC|p$V4oghjl_A+2IWkCNir0__7{#cO^Ji>UZ(3tQ8v)*8V;a2aZl@E|1^d^LmHNswu9r|wnA5@>0GvyuGgKU{}kMuk;9sPeoGxPm{%UBW<Q9V!ba@FkD_=#Xvx+UyZN`1G(i58C@76VZH5aPJB`JGOgk7$q$3jnyf06dJ~V>KH(_n^atp@3$EXk0z(0Xfw&AF=sGnp&f?ip4NjGVOGQ42@%#Ltzdx2VwG+qsrbJ)ULg2}=7%qN+n9!MyVA!fy(f(u)72+O+KU?A9H3RsH}fi--h%hB@0ln-+=J_&e;b_UkQ_soMak2|=7_;_w(C&))00&(p1`!lE3_`%JICX25%K;+4TE$np_~^$YF-gBQhbOyP2gfqH^Wa3n9~dFngr<Z{Aew3nQMhM_v{y*=GSlwCY6{U9I&Sn(^o(^<Q8RwD`n!@AU*bnfXqy?hpGC|?fZ}2?m7k02*931zuwh<O+N)F@%fEV;%Eycs)$?!$J#oEi7Xv4Yc6#}(9<+1ar6ld9Aq)wcQz`s+vo$WhpFjY!B2n)3GxO*zh-NNsY&~(BnWqQ;P)Y0XF<Dusk!{qabdET|0O2=yNXC!Uk4h)SRh}TBT=-rT=i*ZhqTG(tu1&Wfz>=~bw=0BbP*-1Gm15c;UO}x-8W(4_|Qf+^sV46VuLn^Nme;*?J`~qGitY=#8yXaHMukR;O{v%hlAcq1tbfp0cTKZ3m*ARc0}U_3pK~`hTJiF{z}Ib6E)4Na`os71~ns_og8{dNn9T)gM6zn{ocbw+*x!HadCF52$$>?jF)pi$%(9`%5r|^t11s{$ORD@6&Elw=+0e%uCgSw7TR_Q1sf9Wn-h*r!%Wy`C)(-yIY2QsodS30-E5}us{^XC)tV%LdDgt1z%&F$LeJ@kh68~ENqa<4mj?6_<qIVgenyMrw|PS0Bbo80(~%$eepc;9o7BB^mzf<G7Qfg|e-`NrHj(uLKZ{t`&-&?D0N%zNP<i&~I|`Vr5iKPq9>)=nb6+tAvAv2zG?6ORoRsjG&rw>EKu8Fb(M|b}Bhp^#J*_VLhk+*NUXV}iVQth3m9W(FXpmkUl~<@nt@Qc}X(iRo=U>=?ei^|m@)y#zGhOr-(hfbjlb#w1p*Om2gKQopqG!;zglh9R$ZS#<edt+dA`(@*-mu@DRi&J+AL3?kDu%8l)s|I>0YzNf&SDxNCQ=X*O!?Gp<B#J)Du_F9C3$t;3dzFjG&WS4=bGxr%ACz>mCCQTB0*1?>}a%4NE@(nZYLMm1(C)YD;Flz4@cP?T)aG+#$xAQ>=)ISH@QMMX}D2V8N@FzFoA(ctLa-?v{k_Qxt{Qp$&bUE#g)ow<r0fzxZs)#WtSeQL89+_ArP(^g*iezI}$z8;8~yrI)H@vOR#c#u1z@!S-I*-G+<-K!oNP!>8-ITnILNA*BavGa3nTwp+goM<(A&yUcoqIg;hFCz^wBK#&NyTNw7K{(V*(!L#^aR=$-gJ;6M>i&s|~Wm|O;+{EaB=!UnE5ANlV(>WKA`T>WJMw}cl*X?IE^e{4r?!&T^b#P44J_3v-O!+5_!-v#t`UV%fcNKDiIM%2P`9x*yDoGM(1i68Q%(2j5FM3Gq250q2$k1+y*H}DITB6l(D5cVYpv{dG=q6?v<pP&yO@50j1@(|l5o@UARG$++?Zn~j<=J19ZB4LIRzBi!al<)2fD5hrQ5ZQSDH5xBb3P1?-A!Gcd1S!uW`>-=s78gf2Y>bSk_J5ZPNY__Iq2!f)pd<x{(7eE{I7)1CpSW1ym#1tBP4A!0YY0m7N^>|P4PMSX{FnhVsa*CwK#p>Etk^<!5CF|Dm!&%0cm{CP1b}kjPBrKoO#pa(OP3L4FEM`<!aw~2ffdi>sbQJvY9k_4FPu}#!3_jxSq7r>ZDHOR9IwJ2qmoGPOqE=l+QNH|{Xc-DJ@e&J8T{VaX<4mATi#9VOwge+$8PHivuVLF8^yVz=H5xI4Hy;a6J@mnokdjqTCGQ<e<8(RsWh_cw0ju75J5n18J4Wn4Gt{r%Lqvwm<*Jr#71zhGWJ&XPC}Fq$I#&7tits8b*zda76J<xOm_N1Ghz(4!Fa3B7wa4=ozv4`s0Rxo`{^|dxSjq@<{QoXpo?=Sk9_lN^*o?B;k>6*I^kOw{9qeVvc<VbHDgNv9|0k?!)Q4v6u?h{F$s_@_2TRMl8-l$Z!Rwc-D2y$cy?LS09}m}l-kF`yuBacQ&KHghHf_s{>u<t6x(=vv2LccNpvql8R^cr#|VfhkHj&}O&D7V|9`;lu3tKn0+aRirWxv9(gii&UOC!3oJ)e859&IXHL{LDJQaXkjY<$FZBv685cSV8`{TgdKIk0?zTivi^FYmLjp9rw6l0k+7I7C7O~QsSk|MDs`yyu6(h$=7fA*0;CYX-{ixAy@?_rnLci?mtjbI*&BTgiTfonW{V@p4u{cEH}++h#($LMFJe4^^_IOn*jUNtX#JU;*Rk0lPu$F_$s{_tmRt<G8wtQwH{YiUGB7g%D4<P6KmM;6E9=?0M@>$poO0Ez)ndrt*KZqJ+k3~1Nf#D5WTit&XX-G$|R2fI6Z>RYz#dSgYzr!`*`i+Nsi`3+GQVXC<Hr_sq0EwX^jPr6)xO4u3s8OIlDiIeB<LQtYS4b0->&>q@I85EKyv7*k~$?KP0e9#@~0(^OiqUkur15Fo)jeq8WPgXns;94bYClgh8PN&V>47N~5tL*Yz+i(KdD@?gErZ0-hk)Y^|5<}TG%Hj2cg{mCxejoW6FirWHqD8|itK`9@^I&%xMrjsJkm4^GOg)SeAwpq3h|O;}Tzv(L^86p%M9~m=^k6~5@IKK=5Nf%Yu<_s&e~*oRgAFeyimJ;y%1q`j3RvNf@0>h^$pa=Ljyy;&s2UN1T7KD7j#@LU`CcHGi7Lp32};+C=@l=3ecytfppBWQ%@wRKpKyv64ja9_HR-f05Ly?{Vz~o&hmUNKh`#YF7PC-@9gdW-cX4ImTL6HVn33*`g?%BxVxx3g+3O0yY2*Z84U#&JT$2`!n+!huqnFO>5YUchRJ-W41`@w(_MiS~n)&<xgqueOn?m${<_32OMmkuN$*el448tGWQRyXVEKh<;Wq1OfKJ!x&hJidOn+i#$W=1gj6+;2B;t|#&%p#N0EX>^2Uy`%EJEw?nklOE>ho1Z>;E;5`9iH9e&w05t6l&n*(Q9Ek4Yd1T=vJ1QaNZdaOP=R?S^9n7H}YRe{AL03)s=KPev@=Oexn#L5i2wK)McZQTK?25hS-(B<qsk1OeZ;{VE@mB+F|T;V3n8ePGk;C_<i|3GveuXAky4wo)R2kzPB;$h<ffkbTLUYN0bGlF`K(a9vL4p^(rewF{x=V5CB`wSxY(wf*;ANL|*1>aBk!!xJdsc+L!*x%7GVS2{cfsdLnprM(WObBbU*NT%Ck#xt9rCTVzG5LKTmN=-=aMoDE4fE+OJ<YMVNt{@Yv#pZAsHiI6e?q2-jscKU@Hg+6>z`kIgDVkC|kGcTdR$dDs6v*c-DGjhS5)&we01<w(FPAX#FUI88G78nWj_e;NJ8!y~r?GTJCalLhJ6jVZ<f?@?2Z8R7jtLF9XGBb`-Fgq15i!2JZrvy*Hq<k)j>D!c)))`9*8pb9Ff-Mg8-&klXdu&S_(vHmPBV$w82J_C5+LTRds3GhFD?j-W&stSOHgs{R;;dgn2%(D!fYvj3#qbrRa-BML%`u#8bfTj}JeZaInp3xbdc@#C^Si~#J$)H$q&Fm4bUeWnFXNgX{$K5M``VJho|5B<%t1r#TOuv3ri<+SZktTsH4zx++t8-~!Ra=r2(<C_y3+jRhZSrKY@$yy=EQ24i%#)2<on#zdP(R~UY;m|-z&#%uY}N|Id{&lr{-wQJEDq;w2@3+hgAA6kaced9Q#Vbkmh^b(!OQz)Ki^;taWSNJ+2U*$Dj06K)dM9HKlHNJQTzHyf`TBw7-G_P7JpE;NPXG6tFB~n|{fw&s#*;aYT(KMbW-P5xJKx7L{m7u&qbjUM8nK4Y)WGOI~Un>sTO<RHq$*P{lQ;v;HM8CdUbkIkRS1;XQjN^dqxKUjKd8bp~jbm%O(%SAxVY{*;L}ndleSJe|meO(-yMv5&|s93d#7Zgm$#@Edmms^i}4ww(SLD}>3@)b^E<!SiDcfoEB$9qBDe-1s1IV2lO_D22RXaeEJ2W=nG^mA{mh#>n=*WpQGgadTjbOYNH$+d@`V=-};XxY1)^9zz7j!5UorrVEj#wywssS875+rvZ||BpOf)!aZ2lq$ygR^VF`iNxh)0b90wV%&)bp$(hR5T0nT;UUt0EV=?;l2kJpG&BcgLeKG-so|Ot`g#DoK7>5R49&qOEY1kCIP-~`i2#qi%>o=u#k`WUEXt0xZ#(wd+Ze<_;aJ(kZRGYcQB0Mf@Qdh@GP}IF7+o;1GJ=M_`NWGwE){B3Xh%jkC{cnRDqqi7V0M5isIFmLi`U2^)n#ev@OF>N#o;(Pa%tA?ZzD>t!HJX-oQ(4e;B7_Hv1658<5M`*R_$g7}EOgkj#_$H}F~I5~e4%Y~QkOP-d3^Y36JVYRSVaejA!8pVUxva6s|=Q@o0g;gaw60y5#_)?KLyZ9#f@y-msj6XfX|+h?<7LkOVBh3&F^ceOd`=b&y;KWj0+`Q4lLM&y|a3U_c&GN?*g@z9F^;t>*Lgs7eiR-H{FvI+Is~77Kec6(FW?lVqOmor-(7Vg5N4UCTBzw6+VM(kkX(Pfj`nO?=Cph`@4v3;#B@6>y>S>4xF4eg?+3cLXOQcyNpNNQxN<%ptE%*K}I+w7mEz!Ho{nqwQK`FWAq3Rti~jzPQ(mIf4?^Zi5r)(;DIXJ%($ZvYyd4E@j=!w1Q$2sRXy5jFB|$T&|qPb4F*JO2MVP5N^5m>O$6cQkb1j1);KnJHq>AyHit#$)P2+B%>{l9hz^u!k2Sl<LJKP2WwDx*;yys*E|YsgJIIAl8rlI9e#M{FrFot(Q$6>!`X){t9!^R@f$<Tn9;Iv!o6K7C%+`|vjVpSSuD4IX)L?-aLPx;bM?b=zcLTVHZYZc3#95RZ`yGj;mCy0e5B@5|))fzWmDzJhuQ{%0V70Z|B9ZqBgS(+a(M2ds&9zuVRP4NuVFJdk2b;#z2g`R5Hx<YIC;(_TWvpZp2dpkA^^Hg6A3Gydh^U_P9vVVI<-@nYfDYXmU(Nh8shVJCg;qQzBPcTBJQVtB>tCRdOEV0YHRx*@1iFv7>Q9MqQKQgH%LH%eKyHC(Z}>tNH)fgyu$7;)-QH0@Zlx30sK$TpAC)gFv?dkQ;JS_yGx^ErxTk$tXMw5rdw<{;+tJxAqCyC0Gn{&7Jl~$JsRg=3_~<@6P!}L&EiQl}mQWt+hIgjQ=;-y!agGKHYD?19E19H0Vrc-R8wmXA1o`xagt57;M%AWOx6Z$zXyhpN!Z=^B37o#!^)h-4#%hLoy8-kz8s4^_w+^-mZ12sSD5fOddc(Gf;2eA-%WC-`>H%daH6)DpI?bHq_!uG(B_nMYrK1Jp%v~TjuH2)C?=oQ;oW}YK*|i)jtR?%2L)?(sLymjMIHXm`i15WFN$Y{Sg;1eD<~z;w1a$gfm3-x_lM-pTOIPI=Hr<B^$v43)#8Z_C;rxI#f!Ej~oV-YmYtnZ6wLQ4-_fqZCxLF;<0ItXYqsSySEK+Fd@^pFILWB$tSiI7v9whWhp$}PiP9-r%v|Oa8eX;fekcq{m;h3VpoX`^d9TI?o2P0`QHDQ-jN(xQ58RYE;cPB}vU312pf)3qkC3MDIokA`10x38=q;z{SFrlw-Pm%U{8y(g)s$9c$#b_Y`TGgExjEtET!i`^Ei2q3xoXy~s-Yix5-?aR>JYl>Uq?Y?xIo>ebJ*eKBmUfTbZL0XKDTY9WNSipI?6PzhrLpAu^(g=XHQp~Ax5Ehm3sf1W7DZqE*?#MCF<2K9ta)%)l6F!2Kb*5qZ4|F$Hc@rJw&JlzXMDg$#`|ZdWdz{yopW&fc(!J*M}kiBOTI4)u5)xtpi`Z>8<jDf(qdV5t&4#eJ%C!<D-+FqI)?WWQL_R{Fh$5hPHd$M6(?nSi=28LyY_f$BgNx|m)46gHzhegKULq2z^iv{fSzpEfq90d&9VAEoSliaZ#CUe&<OVhq-AZ6xRso9ttc*576<!|g8?ud?oP7KsIpET<!qcI%`vvxh1Y%Fx-2X?4wdV&^9vCv3XCom-&SeBlFWjMjNX+OTv~waOU9EsiGoX#@08O^u&y*P&5d$Y0*ct#U8<wQtRJ@@2{n2twjupR`btJUJsYjDr?{3Kq!4_fd(qgEkBJF#5{-qG&LD#%AyKmy={S%|z*fRm`?fMx@vlE^9xC-Q6X!!a%q=gWOX|qlM03aS8YYv%-bMHponuI5dhND)*alI}v%TJkUgK1hyOY%;2@6v5ZCK_IR7;M6mbHTOGY`ij8?Et`ARZ&RI;m$%#eyY^Lo|#YEL}w(&TU01AdLJ7VkmhdV!Y(tk*923Ntacad74wC=bI<Pe~@i>d@}!+44i0<_Thriot&ypUtj9=w*YLyG4lw==pV1@B+P?O#UaNS(5N!KBJs}wcJ7vR;i<2u;d?CvP1hRr6|LMVVUX#sfV4?qmsxgk#+W$VNLSCoMJpjPxD}ZIc5jji=$abZ9oQ3?TaDHz8(?VEgKSqwQG|qw`j9hQyFL?0<v!~uO8x?f#04ARF=G@7ZFdWVAN=a5a54f;C|xQk=NS33?UWT(Ay?_=B0_tvdW6+RBBQH54LON`i6T+9z+#@@QgQ(W6&PkWneDYXIg^~;;4-%7@1|2TDXt5Ng7x&DECK)J)MCb~WaeV=K%1hOY@hIg@eC5w|AlNb%&^alt31{x;)xdE>za!(aj{t^C90|kXGD-dMpf#s83$h`k_bnp5xx#ZI0C;gmPgJZF<yDLjn#=xF_fz`3Y@_buMK0+XnPwwLn&eaRM;CkVP?2O$TU%La4BiZKCZU~il-GPj$Fqq#TO5zt*^*3B#_Wg?bGENZ{ZG1%~{t?^KkqvT)_R^C!K^lt*P-wa9u+5wN<?D(AB5ILXKo7Bcxh#GhJbnnD7cO+Wrz7Q=$2`mbqCELvZXZ*S)jC5kDlin`IQ@1dfHglEOMv=(bUmWX2C9PVaXD5rp`@aU*w@TibVJAtV=qmPlD?XQFl?>sf~kEsFqu*C`myCyqr~R=>)xZNUj=W2+PTEkZsI7$46{FOf-bG$>eA1d1*rJ8{Ys;7mYWP5=a)`a2QSKrBZI993fwIE+yiXRdc8SRq%fHmfXJ@|WE^oFboeM15e<lzy0bD&F)avk>hq>mV0lzpjvC;VMv%G(K-xop-QXbBD^be%-Xqg5pu4evo~Pm3B#xeQn{a2q+&mP4+ReA#_Wp1+rG-;$USKen_tnge#_ymf*nMKmC?<FvU~)D`9HQia8X;sx#wg=<~OhUm(;WLNl0%tb;2nJn_)cC=pvrt+@?p(*wCzG%Wx)T+xzHZAA`OXrG3&_h>JOWH(tZg$LLirPUfsqq!|DOoD64-c1=rKSID&P);a0f$)c*D<@+qf;{i+Ei?_y8HPffXE5a<=p1EfStn9FiHGMG8!tz7L*-$MD5t~v?A27R_W@g=3C*&=1Tbw0%$e*<xGm}cf&-$JBGgrNa9~#M*;UxPx-)#Abl{kV=4m9OzF@0+BrSYi^`@VkJRO*y57g+b#`GU?)E0vQ-{F#-5V${RZl9`IO-v!;v*%&1G;5py0nvZOs9Y`@u3WiLtZqMCaw|yvpt4Yf&#{Rb{Tob;vhqbGYC}UAU%E;22DABDS`LhPhM#zB5BYnCNz&cS6oPV?j<EDzZjN5N_J`fyINEMquztc4kM3*QSB5uJfRFBH3?^OCBfd98rk-m0iTx2uUI_zW`u}~R!roA$a)Z1*00$HM1SV6F#Cy`5?g0PA^~cF~)qS?WJ~CdZkfO48&F=E>!@)pFtj&=al|Mh~%%M>cuWSfSkuiho_bh=R|EuU3Jsaa5Mtz>V&=bfPpl_eyLr*lzpD+Xs;x&D%DDlo?-MF$HeA2#l-c;|GS85cRu<?{wG3I{f@l!r)TnSUWC=)2zGN@S_DHWXUUvt}5O@H1P7d+w@j35WD4lNOOpt=UC2UCLQ4%y54cih9HZi76M#0?O1>MA$zo-z0jG+Dc^{lnjP;shZJ0Z|CTFek!sxlsu1&q=^IY;vjBe;B(ad>b>3EM>~Asj>)RG@1{a_?$f*5o&6da9j!oOy0;^)o83cqW@}O>|KFZC8P1zMHX}2{#Tzh_-bo4W3KXd$2M7ps|TEXbbPcZA7m{H+(aZo{4Qy1TlJ(lI&*0xzf-lL4uJ1um*9S1k^0BUbVZ`}!EPAO$FiWRxP3?kwP$6YhXBTYUb@GV>0}}b#|6AE1+QiL#TuXKSZE^P*u500T~?vaT*~mL^D>++l9BF<cA1nuj`i?@hWLJBa3<`GU52)QllUngEr#c+WY2j{VuhNefE5a{r?+-ZBG0m2iI(lX06r-5Nz6o}JlDg_F+_cQh14PHjL|i)*%8USfIXz#g$pV%Rx@xR<}w!sHqzcrXdA)7xvD>`Mlk|t!bI-^vspKzk){<==+JL^IQl;>ZAIWuDMjJ4z!J6sUhsfm7LuMgR+1~|5HM$C)~I7JUq<*=h@2V)Jnl+1d4+=k3`TU}uuYg7)#S8?j+m6SWZhxtO>imfCrVaX5yKgDGT!6Z_Puv?vc)f-)SVhh+lL>=Ff@+++fz4cUk~?rH-fDc5+zuVL|u%1O7o15F@;Q@^8`P2Xm<)RNdQ<NB4mSNRdZY;S)2sKEh7L6(MaA$$d(8`LWTlIzEiCDR}eVX+}3b3l1@ECe#djf>}kMpY44IGUHJ%c@rEtcejMd2?0Xpwxam?Mts^WM9a|`y_-!BW(H!d+mqw+E@)(p5TMG-ep*EZi4k_DM8F2-Nl6NqL=6;s$oogOPmL6T^OTNSs8*BZf-ynP4sT^A=5cwr}3%x#WbV1BKOv^_%TBvVFis+M=6E`LjcmFy50>^|&!WfAi8&I!+5>lFVhCR@WfUab$2VY3{DJUx%W`M=E)EVgn%X`L5mXS_kiX(05&fEu&o9f#|miYqQ2oIdf=LCsI_Dbr(XoXUL%0H4H4mRbH5=d5@5&}|4`PUMz?825%Z>hm#SW<By*%mFi-Qj#0O&C-xz$Ft4k=sN(c;teG+@qu^9<-A&rYcAt7}_Xea%3hQYAaz6%m-2J5t+_B7L=xoC8v#qPip#T`3*PSoSP_kF4czbM-<Z7R$#)l!NT1!Yml38+qCCGKB~k2j_yPzKYwc_#0jD{b}oI=*YC<ULT&gAg!KwJ1OxMZ=G-s15ayO+Kkz~4u}n9cfB-}|_NYA2P5<C2_uu^WBAEco^8*8NMwLu$__CnH7Vs$4$?`yDi$E6Q(uSc_Xmla+0^8MWGEH|sUC%;>Q*k#$B73KCE_9&|qAVC~gj5KGu?pJBQ<Vy+71T#O3nDDXa?oJy>rQ>Ns-$tCJ7Im6%N0?)6g6+OadOkF-aR(N4s0rEChZ{l$gFg2$!Q=A8zC?ASR>pkV4Sak$I#oSCwr?*;N07(bL6;C5vJ<*@JQ>=JeWJ;Yy<Q7iW(Ldnm5!m6|x*e@2c|*4e-p4ZGa!MRpj=@Dm<J1caSJ(GwS`sM)wcC#%9#)H^Tv-E5Wvc9?HnZZ{8s!zX4$HV2Jiq&Cx%b=yvOmOa9mw%5Dc-gV7rYyLX`Z%)RZ>jaJOGZ2t4X10_{=TEz)3z2_B_PcAnYo&bV=7)bs@6;LiEDYY;%nRjc6vd>w%jW&BBzeV-oB(XI=e|W#UV5*Ux1Wl{g?`MynA8dPTDG4M@AMh=?k|{vyTO;s9MK}oFNT|KQJDd4{KI}EqS6RE;?_)t%yY=upxIAHe)JbhUhV;Z6V7{~n6o>)pNk|Sl0I{e89JEy|Wq(x^wfHAsEXJt)ZVn4X85`3!quG9{iE;e@{VtINky6T(Qe;S`8DO^xRaH=^2m#ap)d1Q6Z2i-qu)N$*NhNP4-OQHmPoqN$B~<`ofzF$b#>R(7fo%!I&XfpP90-8@6(s-@pk)v+G*89hp_~RFvvrGedX&yuy&As8FsvWLFzhMi*pNjJ<>cgqz-Ti)sHX@WvZ6d4<3CFompVKA=X|jmN?x{<Ffd#5sK%GkNcmWExyZ8CEU%(KIPspx<gqM~_@L*~;=9u*7tU8jTPr!4S7xrsFl|wZxz9vc$0mkhu!>!f$c?oo(3_phFz=aujm&JatW;AWHjO%Jw!53v4%blwS360BG}?@yi}dwWKHcYMhp}Umdi3*SiI$usNzai<SG-0WNs<<8q{L%Nr78jvN9Eq`k`~nASP;m^!)1&fJ+*C7^sxZ+zh1q&dzrZe9|h;GWetnWmTHgeB#vxXq7u?V9}Z~{`e2w8{%wc(m}J^WrNQ#5Z2iQC+!XF6^|Se>_j0O!HeUlOWCy7M1ch=!{LU~V>H!Il7<k2oo*>|kFcBikNGFt=3OnIL2$u3SOR(00OaYrE2I{|oYGRBhdNFwTo{vjh=!ev0ucaZR0qdX&Rj#e*&SFi4Ce`Lp+CoBNVb)1#r7}TTnswIcolcj_N=mIOTLuTnBcoO&>$WSaw$@sEF&q7}Bka$>xH$SSDeI^M38U<H6t;JOI0-*O*@{+`RPDe<lV^f~v9W>qcp^@#+I4v&BOoIG8e_`iLxb~>e_L)MoDE;DDWsWJlMkYCAhvY*bbqO*UoM@JCp(ll9fd(*CWNzJob}`#rs0$RE;J~Y3lxm}`LvCX7qnH7YZ44!K(8e$p;WbqL>d(c$m3z)lR(5EgTtfIHR03iuV)x*$vm7<Nl^(&33W;xj>kEXKC%&5A18p*40xQbAdqNj?I6$qS-|;7(1DQahm#RI9H}b8xeI-j8(rJhYE5gEOj+ehrRuhBCYdbTce;3No2rYmy!Qt9LT-m)j#A*<>A{23S|Qw}!+V|Ri{;{0(`r>!j|`(T%Z>_Iy6<MDCbP$Ny6!31&+l7Ed=Kf3Q``G@+<!SewQV3?k~e>BIu|vWWj|e*HG6lDHr#MhZZX|Yoa0K%sO1Q6)f$Z42Fm_=RrP&kbx^)W3XxE(RJtcm0tg5Iqc8vz7!n8t!gw?k2_;#WCi?*igHT~IycgtZ={YeJN>D{~;PhPGBPQm|`cLml_$apfSN)nQU&u8Zi-Gf)=s>izGo*zZX$q2R@z!NAp&MitP&iD0=5C$=%1@A43YH(kP?p<k1~hh%hl}1^o|r3Lt?Mz6p;|y21lBwur8H3^cSPh@_vU<4WeG@Mp<`3Xv{Vn`n;!pkh!so4oe7D)tA}6_EoX{-Vi)l0_S&Qs{Ei8v$d9jfNQ&yEoS-hXyigy&$y|*Q?tplcTB*8#H@+H-%cIq6LOFmCbRio4l(JB`M(^wU>G;28Z!$~XwET~lQO|RQhwwYRvFmvfLs1(SJZc}_)@umH50sgD0#Q)y+TyXARkvNaCh=pYI78{a8k<5zug-WktyWlvd3J^WzOunEhM)?tPuZt63Sc+3xI2&4NkYhA>PI<?=YiKJn%|gnT;K)aG~7JIlX<))Q_j0>*9$V3^pN-nJLW~FE-9OM$+18`6O<%vgpyv4JPuTXR*?Hx&#`~iDPvs6=+um0dFev%jAbFdup(wS5afi8e|~PIECwiR_JzgH$^TG2Y1Xs|=xr|YBl~CFV+pQD=8JZWFKaxvP)}IxRKo7@U!@|vH+rylF*fHuM)f>_@dN&Elh6qce+{_C_MDx-5GusQ?NKxXUE}#n5-h1HXO{ra>apGh@xjn;pU5;u-R*vuD3dfA+tNz1wM8R)qQE14+GRCL32gim`h-HGr|}DECJ}RHhyrC}RcXD0!e*TX80QQw_hb~um>`LoKYFpgglBUc3al87Lx~+zKw1KyEjo#nR~yH;-GfKl$6-?-5rFX=$CPGyOm{9p`OZd8fhQB#0QlspGX7`|W+kd)z|#%Ey-w~pMS3F-g3i=g6z<Myc_yDwg?R!V3E99A$0iH`u#!tQZbc5?ZtL#J)v~F)YYkzt?4)J9AK{KMVX9ZqB+o0v%l1%D;OHVEMG#ONN*u@t<9Z;dpX!5Qt=O9&&tBb*PovKVGJQN;l!l#B)Y@U@Ci6F(cX9%#ekYus@BKSdp46aJ?@&RBeQbd~=7H?qzavHsLsvrKK|`WZ+l5ALA@4u0XKM;ki^DC(rV2WA!c#Uj)A9<|Hkf;MZDTknq%JHHPt0f0Eg=<-M|y)7m9}#QQzvraHC*%94;1i;sCCKb5GP+3l||*1jv=iq9`?a$It6w+z|aZ{Lv9rQ{M9Hne*iz#fx1cK4$-$^Gl2^jTD4yqT6WaQP2q;HquJLibPqiDN+?6&5kB7^D*9MUXWUdSE4jfu&G}2;r{5IX`Rd38z_<P16S%bMHKF9^g5Z{-!QKd2kOzxqwR~f;FP8W@m_+D4FyQQPwTb}B4Gj4yfOQzD-=LE(EPl9~Kp<B12S!_(zA5LF0=lMM72;UgWM^Q0K2#l=v?v_7C`nE+EAVv^_*T(1ywO|D|91`4uJACY(jZ8oNv;&``iMun8Zos&MpQ}rmjaDlv8aW$Yj~LRwhwAzK7EoiaRI3I?{^=UwL6*w4QTM86FRJZK84%au}|N0@3`&RiEN<RIvFd!Gd(5xhs9U&q^=*Itzp#+?OwVq1&NHHX{_J!9QA|mQNI`XP9YZR?-5c_m-b;|ikqEqDSK?iD?ZRfWsH!y12kL(-2{0zdA6HHLKgL`)fs%En8PlU#8(8G{M*02KXnS6`8q9NDE|o-n~-U<))P=gLJVl!`ojZu)<L0?InTv4GFA&9#ITr#UjiFEU_eat@WOyoGv(N-o*7X39PT{$U%{9$Im~2R6xA_d182`otY3xun3VFUDLNFQlF!5CxXQ|$lzT8xh9hyV_DhEDxiFjSoHdc72x?ue=N<%9DV)U!@w4{Mt{~q8*70p{y5cl#t+menC2-YR@p+ehzLmm{ZF-E@FBbJ+zyKjKWFHXoK+pvHpzMw=wPG_iUoB%!<{zE+IcjTG1JQ$@i-x5ictni=6C{YsZVa;;u3`Lz>wcxFKi9(92WHi#Or$abe^lgv*YX#AQiLvMj{5o~QlgsT;YSXmJNH^)$j~e{CDUjErSOg&kq4g7&#=a+o4@c4@0GQ$ql4WbV8dW6)W;C!d@fFvqeB_FA2=-p+HRmeLO4cOs8EqOyjy?$IFsu7YV(2YPfiA!v9<md7X_YIiI!$Rc4>!evhctacgD2l^1-9CQH*v~c#_VUupa~)3n5D@l-@R7G!bj#tK*l^ObTptD%L8p?;Cx6B_a^W2%TOv3Fd57MnRl}U@=QlzC0UR@qLt!atz_^b@!Dw3=Sr_zj52T{8gGRGkC3N@R0^52l}<YicWUq@~{4=ZqiN|E-)2{ub2O21>FpVR?|<?nhaOL97xQ~YEm%@_sM(JVJLqAkJ*thV`o!8*|cw!Q-h0n%9fdmiqavQvr8H2V;%sk4|RS6$#i?Gjk~u+V8`ka=n84B+_`ujJHc84F(^n?&LVj~0UUz^Cjn<rOPzt!(H%cznFJ`cC}9TR<6VDgZWfwC)i0AH6zWh%wwQYK9af`^6`N=v{>JC1*GYr9(WXqAG0VD(NaO(j{$c#s?R?A}G{<I&DFZg~1Kr-DkxDaE_hsTC-srYF9tHpGOxrrs>4U9>oQ%h+RVP~f5bA7Nfr^<eEeKnzKAp_DQ6&5^;-nB??4o)13P36zXuecnm_v-HoPqsidVdv1`QyDN+U4q1OOLX4OYtKo1f|||3P;jt-(C#U0<52y-3jUWYj0DT|4Iqxj+z6~h-$6<^=ENe%7O!!w`kix^6a5IG28LAs}G<!JiyWL984x~=V;>S!BHDkK6`lks`OCchs6)JberH8uQ6s-e8)IfdF-!=2KDF|a!!Ygdl1`Eq$}=1q6*cw?sQRR3~~)=eTsuhIL(0NCww36dc1__dXn3&Tl0rja3L>H47avO>TusQya?+LPBB#4rC8yX4%}Hu{zUw?TEI@wQFOvk48-g=aueu-O4jUmaJc$>+?c8~(*xg_2qcUzTrb3);V1kFFG<?D5oZaQNYDsj4*;{hx7s%vk3KsIp;&(tnUe%N;3V@F2nS<v9Q#W)379zh>-M!XUld-)-h6uNva`dmia7TDjbI=y=`irxfD<>C>?6>$=xb}@3vxk0q>yP%eSfr6Ld=I&ci97dZrh#ug<JSa0Nf*qgiX;!9cXfstbY5GIj+a{Lc!x0d1E_zW=<u%a=Nu)OmcUppYbX>gK#q-;+4f@zPZ1Nx_WH6;AlJvtvCOzNMGowDiEpm;8`0h#fjlL9!o@GO3w@wZhF)0xf_zw%Q1YHels81Nup1?*nG~oT~9ea{j6t@z?~aU<`JN@)KNvP5DUcA@^gJAp92miYhWz}N%f{eK5aF!`ZY!G6y7)S7mIyxAeA48E3-!zfnT^A^cS0<>L7Bfb?vDKgs{)lAegV|`lZ;RGJ&1lqIYE*pV(HY_2)w^&82|J#n#1RzeS6u^M`M^{OHbGe<qK|Kq?cx_HHpOe;1oC?Me3im%+_A^S~^1tw4NB%5<n{y!__t<x*wzn8DUIKpEzagG-bkCm6KHwsix%QlyKB%r$@m3`C$xFE>4FCjZx30y3YYVNZPte*tDbiEz~SCB=SjLM(gxd(nn5Rm7#cvvIQkr2%Q^th&ox(4(M*OlBlM4$yDF@k=nLFM&vu1N}W+iDh4`E8kGHH`9Aw$?i*qJg+Qtu|{|?YJWaEIPT@`>vi=F0G9KGy2TsF(w_Jr)qjd6(X;hEbr72$0a8z}3Lhc5aJu<UL4;QeeK6^wf@FI&eSp1MH=9e|Q=+jjD3cP7i_=RI$hVX+zI6i{*CnqV0cb>wX|Ig2NChr_8MPXkGjPtA9h(qP+D0=I`$jF`>=UH9GbMZw3;-SRfOgc|a%F<o+U%mZ-q6xUqi2<>GzqK!f6f|unLTI-_-H=~LRa|yp(fs|O?Pj-PR-ENbg+B(1*jmMQMn~}68eQ6UDH@$Y0j!HbQt)BQxZnUKw9fQ5&&|FsY}a+svyyU=T9VE_v^Qp6_3OYy5a>$v5v;cdtmsfgP%d3;|WoPTjcnj0;9Xh<Ne&sZPnkoB~NZ;x~XHYZK`xcuq6<doAdc!)Cjz2bcU3k<sq*9%|im5tr4Jb3At8gxJ}&X0(Q0v8aFlHnI5LCZU+qYF^B~`mU~qRGBn|6i$%Htzp8*>O7pU@8x_w`{%+m~vh#ETrg{w`@hV~ww?V4jBgwGoc?Om{^*oo#Ue@y{1#RBPr*q^ZZ82<XnP775gJ$bSh2<)Fm)q(Of1^}Nc)e!ow=CmR=eB4{s$(%^hf;o0npAD=!!BcuM6v%5!Kvu-8oa!B7v4!NObD^Ab7T7yn_j@T1`UGG%TEkXP_poMg$=1B`}*GrTKT((d*D1x(bIls`bQ!XTa|OA$EY1_Clk%WRq65?%u+4X^>+6ySBBk{IS;JmM5MahFU6`A2jSe!SqOm63TgukPpP^Ca|*U@qtpPiGi?f|)&!I=xF$kTpJ;3yPyTBYXj;=<>9FOcyMk~~{EHy3O!C6YouI=n9Z`}yIj(CesGDo9*%Mr<d#b3`b)@@37-d@<MnJ2ieXbm*jLS00IwSOq30;n@H}kY1wXkb-O`{3H>W&l4DsIws@*eAjXb5>C4Q2zg&ty7bxL0IK<8kkwnv=vs>=ylmP>=)3N2q6z?a75Deq$BJHa$~IHkc|=!juSPzUJ#oy?<tBy-vv+sQz1AgdWElgWK~aHbO<KGU3SlAU}+<wX~GIz=o^{#5v2w5ec<U?sdrZdPZxv#@9MjS_aEGhDUW8s>_i8R|B><P$ubgD04a>YHRWW`dxl`_9J$X8MGZm)+81jGt*}n51wf557#9SNPcabX8^>nhl+aGgyuix%sz2SHd6?X-jcF5Wyq6N%)in-rojl|9c-%8V+g0OUkE$3_0x9P<j}9W@BnJNeVVcDHK~mG&s)&8J-u46IG~iYoUsB8p0I?G$GIO<sFl8?p}4MT#>7!hd3r5AiZIH@4Z&EUu0yvRB1+bU$yL>?WAY*C2{y)L_!IHhY{4&zW_WLFcqB7hlnjVCOH1%J?3EuiGwC3QvBAuw>c_#7>#cHTPCAZbX4W&-ODg@!_T<?K^B1!tG<GHx8U`JBD>xH#+Dk4Nv}DGUkx{9sZMTt3H>A*1T+onq>9AmkJx=bB1WedyYKN?16ISNMEf$saF*fq{ilCqPm$=ztJ(s{(_|36B4oKw97A&~hzzz~VgY#%6%)wYE0bHNgQlEv@ds3EPE^-hef2cq$Hq6{^&nl(5N5!>A!zgrGkNma9In`1$#%uLky-vxFfhVU<#!~+#tf--4)W|1qLgRsp(USf0;&F=c4oIr}s0)Pq1ZD4x*q<j3KOk)HJeE8NK1GB_>G;o-1rf6CCY=Lj!{xS)Cxad?2W?=7c$E<O-&jw`E2JPP_^0jGF{vRd##B(h2yi+pqA$ty6Y*n36NMyjM_k5U>efAw`!27wcuKjgH&1YN#D6!EP)TYvoRx$SbvS)|h!Vcqtj_*SzTB*ySpejNm5aJvtS@eB2OnZDV}=V(X3IOfarux<4e`qXnkX)8@c754hz<D9Ne^kSG!_Y^Nh}(p?=<@&JfD~14+?_%cSV_qKmhkiea}+;e>KF9iad%`ca0iyEDPXwdYZ!RfB;kA15%JMoTGDEbst_Kc>8nt(IgljtNsy@kd%h5(-6eNlnIV<3>RN6R4&j!gqYM-4xDI`lhy(8ib!p#y{2-I^I%e@>B&SsEJSl0gJ)KqfA9tTFyu(6I1{V16E*z(SQABF^t*rMqav-M`AI|OcI2NLc%Y>j1mpeU#LDcqaH%qB7?Jww^f(MGQ^A#WV$LbJ&iBO61l!q(Z>-QMu7eh0vNq7?yXY!H;fwJTOBSc-t}6cF%pw5D0T^9k*%`5864=MyL0ZC@wbXENL@a*PD^ybM^tZwx+*q(8rN-n{Sl@p^_^OmcPjU#%#uTq--?Ufd2()=FYiwz_UgGE^;KN^7%XP3uZw6c5=$@0En(GMPjS7@p=q-tTO!jzF-Jpvj>gzi5TOg-|gpTi+l$ETg=#-2w7C?Ls6act`j8r9j-wa;@QQ;M=60Ma;1f!xA)6d`Ej|D5lnN0*+86Ev*7qL{3nPprzFG);fPBv6b3{DoK^>v@725Yr$Y9!vc(ycYkEWtLo-L_vEVH&fI=bGL3>UfJ7Fl3U3pcmo!b?Lmld^jKshErdGi0(7rhfapb)jRmAo_SVlHl>V<nZJFXtyg^)6+4jY!o2qf1V~W!n*?hLI6+`ym~LZO{#U1WEVn+%L1#zhN?Ukh0F0w^nF8&m+6p=Yr|!+!8Y<U;H+2^W)R3r%8gAqao12&eqL1B5HsOq3UIN&kKiTnT?UOJ4WNz94b!t#yU(k$cTvo6dfLfq6yKa9%oz3hlCMb0S>xvs(VI=0jS{A^(Q^t;`3h`qSj|5#;#YMk6xCWndd$&5QjY<TO{XTjiw|)UZwOG4EX_*Ylt#e;A^-t-#WeK$@#&*gLg>ECRDY<?p0>S#efkWvsrF%q*ec|rxt<u=bsSm8$zW8&6mx9?%yKpEY8ugd)9hzM0<3tI9U${h>Oc1qIHA%aUiL+yKkbl>)O<irb7CW6cU-|VYn8g7oRjufp=PXF+fz;bK;HzjhxZmml`HR*$sBh3yu%A1jmNrl%m@cCs#?hluhlm9E^ZcoM&pBHx{On$o(c8(`dK3EFo%KE80rW*XFpO9Ov66rRkPlP`oEwO>z7}S#KDESKc?(Ftx2|W>MO#hQWjy}M!*)bm6VT5aduE`eVsC7``Q|>=Z!K5-9H7A4XfUkEpEaA|!2zqg&~@n9zRA|#v%GG4a0(9V=}NRpGXfWbfM;mX1-poac<#D)wy`xX$v<5pjP0tH1Uhrnnx1rx)ROJMXQo?7*+S~cEfIidOm#A~k);_j&&zVuyH11m!XgAkl4hEc#}<0g9Z9z`!@70p#I$~5-InV7kmPpCIdhu-a$o@KL(&z5fdNB=xteY?UKOsx#iBblqG$3OB{)G*MH>}Ew?Gqeg8Y(8`h>${e1-pra@M?yq?^g0R7DRsMOPM_x_>E^PVIeM9Npy#u)9ZA+MP&j8;@%$jaC&gFy6mzC&a6wL##O6H_Z|hXHYh*T@Ux4C)L%p1F<ptbHV}W9`7Ns+LXF{inwloKOWMckD7o+cm^g0W>KvH|3p7pNww=ujJ?Dzf{GzBBbolqQtO=HF!?+;u@#@ylo#nDH{rSUv{4b^zs;vL$ZUIi3#MO+JOCL*hLmJ8x1Ym`+!W*Pw0xG8%ixTrpZwcmO8*7vp!?i1FBdOupB{x{j4v(wTn|oMoB-b%T~-ew^uh?Pr=#ci_LF{A@fLN~6@67Bni_lQ?9-<C<YCe+;)xMKn_&pWYD%%=Oe3{+l-grCUesS#PQ+xiI7VV9^l68CEknZ?Qqq^^%G}zKAVl;HAp}G%g=XPRpdwWiPCY&`fDZGW=3jn8lj(}<dpO}~Y(U6fPOj#+Eobz?9mjVr%ZDU~jq!~D&>YHORMs+GxUpdH6r$!~$JZIt6B%;nqeE=DxSnCv<qBUg2!SKt4PC?l+(z~uz6}O(m?;V)!l^wEmHS5&me4Dr$zwB_+1WV9jFaxhMzkGiaw&*(<BV!>M}Z#09oH-FoJUYbO8q^UMB(RQ!7U>=pC$$;t17}S!r!tCNC}p9#O=b>j}Wr)khW0|Q4&mxZ+{-ppzK53+Q=#k!TjRE9QMta`v7_FPtm^TZP9oHuWccuFaUb>&aAZ=z0mmdGiDIQM0#7uTW(L@nbgr$!GuvD&vR0^)yiM45NxKSB)ouas^ZJo6mXeWEE8pqBD$u_XpYYILAP5r*|M8F2LwKOE^eRb?j~2-V_}fJt*B=c7e+L|)(xu+wq{;Sa`j(CpQ`V`aLWw)7o%OI>K*}z@L^29nVTJJ;`?AD<|SI_|41dYj-h)-Dy6y)q6^J{QjRiISq7!5tVZ9W^bVlJe6-Z(1A38KJN|$O*VHoh6Bh;GzSFxMtytYIBJL7FB#vAooTrNS#^xe@pM+_>lN-?jBw1c<!J{l=SG<RG81AA+cqNv4FEQWStRhe?3UA#z)`q60muHK*+R<~8rlt;HJHs%%VFZ-2DPD_TUbEum7Ash_(=zfBc3^}W)agKcP9QnUHFBP*>cW~@^#fc$^>Zh81(Y7uton&VRDu1Kx!7HYTcC=B{abAbQS=N=>*fl|?D0`V1J9=wA>(&ZR~Zxh5SJ-{G|G<I(l`#%0)DrNqagHC#PU-r9hIVDpDlh(@<GB%*?>2p4fM9rBx|X9#MUUh2ops~T255soL#h0UV*d}vsq-R71F78?vU5-fL0(kxi#R#{9s3awkQNCrmsc}n<UEkvl?Gjh_izZfZ~~+f0yD?<l?;{5Gc+(vIhV)j_C7`0oFit<QAX8Ho~<MCcX9H3)6>z>*`j(O0?{x(vZf6y5=LT$rsE%m-CLuY1cz32Ko|^PXHCyuFzAZ+uw+5pb<vx6H_CbDX{hqQrH#JjG142y#-|Rza8cN3JX&n*cw^LPg%5bd?A3{6@V6|Aic|eiPiHVo7&D#nwO7y?r~0=TCOiggKlup*aoeQIvpiltsX>xgYM76;oq7tSQTWOi<k%|>R>fY%MOt|Z5f}2@i5QrBhcs>F&NMX&IALl8SLOJLi-TF0cY<7Sj6uc(^fE?f~B%N)C%Y^ANq8Kjbsm@NZ;mMAlD2zg4gFy^SBXHVWE%qKHtPyQLkN!Zh~Q0CJQj5q((G-Z`w3RBZ7r{wrdGNuxdjfw~yyfqr6YfwK*O!6m5Odv|aVq39aqS)W_paK0Y2g3XkT$weVJ@_N}SM<6UGt*?0jO3m)C^HHsi25?oFVHTGUx7ZM8diU50y>8&8bF`xYbzMj<r%hNsB5cfJhSDFd)Q(DilS4)(1!b-o4;d9pdM(qeUNHe1p(tnBi8xY^1LTHf&vmIF&4D&W-R>;~J`Cobs;Jmd^&dBoHFez-A1)Tq}r{dwt7Au@sh8wBMrYiTCMwA<)nZ$BmU6Kagl1WT2oeY=^ipbX}#vC$PplGbAlXiwjY^m4%KyozFVXDS8^ZRQtLUTMr5Vv^kpVtQB<JibED$4w#rxWx`yj`$eq}*I<o0ByngvacKT^HNO5T?HpS@MjnRo7n`8?lC+?_ZPzjH~ITm!@=~VcxJM@^^dRHEgYboC;tU#SAEcur0QWV~ic*_M(bR*lz?GYtJe)Pw=lw0~cvHRP@CG<rN;*LEth@xlHPYDAj%ALO+nSx0?7Ahb>J6KDJPvN$2ePF1^tw1afBPZuJcGc;dd#LBlMzt@bC7NCeB(3A|oG0KNuW0<zB9A8t>3_G`iL-yOy>){pG+5rFL{hAFmC#Oo#6SOIHl9e#826l4wSUt$O;6aS-#JA9q!6&BV08>xDthN-fJSQEZ97J;56oFp*|Evy!ZaLRexM_hb$&utJ;AQ$tK9$3OMgYR3<u<@*q<(tPSB7N*HX?U>bGjbgwSGr5N^cI|p3yP{75PB2H17d><f^L}jp`}9ij9Pesr)<hHVhVV@Ol<+1-lC&Sv{l%(?I9W2tHD$Cn8uMZVyevx=Snv(wtu`}*?V7#vpP}2&U^k3L2{y`K2fZibkrd%XA20<0~i@Y&NE>&R)?~d@5xTP$Tl)hu9K(*C4!jm%!7OK8mHWR!@%Ds-L1pXaPko&2HKK#I3^dQ0zeI+7a^kGXB3VCI<@IZ#Kt_iRLN*X?i{MU%-WJF@t??Du9xww$qd+>%03z)=4TGAK)#=tz^Bth*IW}F9kFf|qk}y*r0bpvVQL$S-M3^+!==ght!4dvD^7%ra3PBd(Gdyf!Q!@|tIh~R;E)jvu#ffA!iO5<$8<<62z~B`wm$^vZ!O>3Uuu9;sRl9I^YukT3pifS3ZGIFwOAkhjIhVChhNB>&9YLrf6zX#Rw7ejpP9@cYsr?OXG&+C#VQdyI1~c}gH&SRF(U?|xP*F+MdyVym}aMyW=%F8duCDVNS8jcHVf0nj>6KI?UIkU;mS&IN@dikj}V@(M(lh)w|0vGE_Q&$o2LEE;Mf@;pC-9V1295~EH$vWze5y3Sfo+mT!_gI-Pq{6DJZV1WwZ!ZXH`M_x<P}0v2-adVx$er12KMU#0X$7$s20X5&iq}-zR?aJ-ryoF!-k8`M-K~8cR!WqB)h4$L#6F^#Z6^Pp?!1{@32g#E&EtZDydH5aj%R8az;B)ADiwbdiG&H%w`>GYz{zV_LUBwZUrTpgiP<J=6C-2<`WUF1{12GBaQQ#}`zy>Guy0#3Uptzj|-872(FG^Pu!q8_kk2cYL6XMrNkR!`uw9>a{r@L@;8yp<06KG!4Csj5WA76Eb%9O3wE%qz&rFw+%uww1qWDQ)>&UX)9FwJQEq3LY%>Wqg`WIL4hef*tD@yvdYQJ>kw0}x_e*?tv0{$6nybtP^P>zhJo>SEcuj<pYnJ|ZC0CIIg-sxrB@EYa55)()Mj57H93Cb5pT4Y_ZN?!q=2z3V0d0=1_^bh@4%fURi4SUpAYfuJjUgjIZZ<-mR$L2!B5Xd3sooMSvY_Jg*m(BcrXNez%VbGj3yAz?xncNfvU#O(5hXec&I-Li1r`%6z=r6Rx7*~i=upF`~@CL&@=CF!zhgx?2*@za0?HyP8d9S?T?X`ss2)46XPhMWPH;%;;?V@=j$CB8&PW=PIpThjK=enwH^Q#Te8QMLs|NNX}_`eEwQOCZ8o!OhKMC;Zb<zL@aEmk(xix!TCd08F~q#X-lSh9eD-T3+JMz!(y14fgu+W`AH{EWC2owR$&Lp)Wk8)=7`feQM&3L>?R3o*F!$*+Q)hZ+)d?Ef_XB0m(@2a|Z71BTo|mYQ9YEVJg46LR`m|uje1=2vWLZ&kv~NT|)Uv14tlgdAg=N|qeTm?!m*PwcJYC1+F(a_eBN{}hj`H_Xi}ux=`}m<G@mburzlrx{!o3)8y&nfskqZ=6fRCEQa>~APpHR^7S-bz&FLKcH3q)CF3JpXc4}>tsT^MpOnC_aP=fgtNGhO+cboz3<`{FP7fzUb?A^gL$c9@{!u8eNFPXu`z!Oly*UtYF?t$yGEDV6{PJg>+QY7si3kg=R(psM>FkaDFv{5M_{00`Hkm!y4stMGb>5dp?z0vO6OnEo>D40mOzX#*{C#H9PxJr#xF#IDxi?=B2<)H|dcCVeVcdMWKb!2be!8Pg+r5Xl%A<&ob8OyE^jz!^j@1<F}Fr;lqA==o?GdMiutI)U-%Fyv$e6%fMwNI^HZg{3CV{$*3%@Xl|3t8S<h>&5_xYI^k@*V%#>q$6`{8C{OxEdDSh4AKp}Bo&^ut+@8^94=in0dVlbL_+^TVg1=cYhm~LDdlCS)adQC&Zyne8>^9DpZ}p6Y8Bz#?NI$Bk0WkLgft7~*)7~i?IT;*OK03&nDIv4g8+ujyCw0knBd?;Po-0W=4>FSfXH0|2A)%v2f{;aZY*!u@01~XT^w%yrI>EMPx5O}ora!xyI}&pAAst6yQ3<lBBNNiYCbN@$B2W-WFS=P$cS^aYxseyvwHQx)6YsyU52S~lZ}v4{;bT!bTbb>_+*vR&45A6o2g>kAszHNe5E&@7NDalSl)kgC1HUNd~ay3bbb%~ief0_&xZY+VJP(A`d87TARryxO_tO@(CT<9kvjjv{P7-%wMO9XhzFcOtkHQ&Uw<evWxoC5WCtO5|1AZy!z_E$n;6X9C>FlH+x<iTtvRM4m}jo)a1{J?BSL)=0gl`a!@RY-g?%KtiZNyne@%|(tR1@`I$n=mq>Y)77a?vm*b*SK;cm?ilV2PFI-g6CTTmCaO+@*<sxQDtuQp0`5j<Qf4EjleD^gueFJBjQ=_7o+ZK0A8t0Kmn26w$!fZFGAG7%1{QmWPI4;C`t_HQ~Q@^Fd6Q>*WRR5`gq%Jw`K?v}2r-t#VLo@rDSLJI8<d_w}~HH~y19}KX<aBl><$YRJ>*eq@a)pkN0|8(M;!og0ru)D$xo<e{g^3gmwDuA7on<E1WR^qo;XMyb3C}##aQ*=B$SRX-NNg~@$Um>VhpO$VKYLak(2DPD5lGN@Zw0-XF4O3RGsP#d4`x12FZ7B)lv8iCm+z|)j73_5}ZrnJ&utxgm47%N9VVA61$t`s3%Gze^nM8{6Pb0_U+oHza;Keq<@SOo#L0iAk8D@<A$0Ub{%f9vJ;1MCH6;mZr!%F=8rc(-01F>UPqVDj*e6kYYJcy6868klV(_f@mvlXC@_U~Umb<FX2m~Bq;PjAk(6_$w%{U2Y@EiCi~s#B6spuQFH|2%U5OA|O-hahKa{HoJ@T?}J1)&KudqHh=wQ5`=L;QV2NKoH8AQi$vA=)b<5{zR+VEi7orY=$XroL&$xxQO;NkbD)}NbayT#RghnSroC#v($S)3tfTNuTARwLtrI<K!43IPvTLM5soN|j@ag?2Ji)uO<5pL#H&ZaZ!vN#-K0kCREn+Jqd-gW`*dEEP~gav#E;%Gs;OTbc%tT9@{OeKkG*MuLf2}%+x~huuGR^eLJ%lva%PAw$=;j;;!@y)q{0ZmOlA>*?wr+8T5_g}r{BuQ8N4_(BEI8Oo#`-%@PwNUL(Vc+w3+}KC6>fjA|BoZr|9Ru;GaW-L?{|!{6k-!0;mA(d^n3fRh3#Ui(_83`cHRpXxODap-y3}G>Yt~<l~aKyVGgQQ}gWfB4Xq}O@dwq_e2a6tK}<=wi9-f>X1p^4-ai7r2y(yaivL!7jd=Aj8BuL#T=|$xuP_n@2&ewQN<A3CpPW)3RXIr$X^r)(mAN*pw+7EsfJU1v?RcDDPx>Vk<F7uE3y+)&J!i^Pci*n!OQrFX=Tzbtrre}@+vmP5xd5V5&DqQQ+)H{MVHQIvEaLW`i2Mziha^iSs^b?Tkp^);8@zNiskXmFdL3^npL@pLBd1tp-l<UI@Y$_kGdHK(U+TMbz63CS}LQ~n(q5aq)zPq=fDLzF@Z3dbh{Zbg-_c}L@edGn|<)6fcj$=4qH&okUPO&e;TvO%atqbhi>1ldMoo(m#}Sk8j=6C_#TU<%p}0TxWam^%2l92IngcHGdt(e@e3c;f1p)Y@2|90o+XXC`_Cz#)^T)90;p-^R%e2l_gBHU>;vc07sQvK@iplDgE5!GiU8mJ4Aj4fv*|yKt%a+kxZ=>VyyQhqCMRlkSv)r~{1Wv$<&T%GEO_ZGJi2(TV7vdwUE1_sz43a9lTXpK3Q2olLH~&1@lzfM_F=WjKH>9oQD*lL2QVN%yg=uxc2|*rb4b@JIM|Zxbxc~^%5~IIZwa0B2ags=>y}W9h_(*NX?hjldhk#q!60oDSt%F6uvR!BH4^y1OZAqsq(i1**8&j%c6L5JeB$guMtxo}8iN*du+kgonQj~g&l5lYSsn=1HdVEbqR&X!)c<wF1RylnZ6sC`d!x-=h@eIAFeCrMfxoP$9sQ@1(Rrz(nOo>(MOkb@33O~fn^g7*C|0`0|L`UOt?Xyud{h9`r$<{SyP<J8n61d$$udG}5^&F_#7EeC6k&l4H_#*hOsM0Cb#<_P(*-C7mk72x_TL!>Lmf#73r13U!W!Q3K6KJ_Vsv|SK>>u06!F>))NRqBGaK=PRRz(_NekhBj+ex8{<w)7m|H5@W7YPNI<##u)*IK`NDVW-HD7JOj+Nwmq#n;%tR*j#PNYKvL={r!#JX&7={fakA{65@Ce}EjN|L5-`(C{7Vk3_QPVN;NMQJszdy&7*lg7|b6!%?^TIzieM@zRfh$cLT8F}K+ujML=ua+mC08JDCBf?r5jKQvMpBG9u$d^A+E{c7_dd>HP@SS@7qBv+(7)9a85O!!;m<Wublq923483zTimEr36c;%q=^o^M-zg=F;PJJuUjePuRQ!gpm;JHNZVboaKDGeD6B$4<FdQTAfBX%{NC{w?>~4%x)yY2H7<Xge824)ILA-=?H40&-)40I^0E6E;icgMFcRt($$Sdmzg;$u1=j-G*NlV6_j+TtHha+_PM+h%ESl6JTC8H^R2o1nv$*7)KGR6nZ81<g^jB(fe=~L+L2j@v)DqjqQBX-_wl!rgjtuc0}Q|u$>$0$PQBE8~w)MUi2Q_8-%FQc}l3QhqzM(?K^qjx>Yi%-la&nwoVus_BF!X<#7GBPpW<>53u9t;#rfRwwcCtHtE{NRU!Pd-I{W=!b_bo&=J%*-zWQY7W)zXHN_?bKEt(g5c<jvheJkL98gm@6TI5sL)Kpf+uE0z#8ND=OI(-c$;q6<E^x`m;6R(P`DuEwq`*$=4svcocfcfaHm`+>L)~MkgX-+u~q~D!Rd-SJ5;rj-0k+DoImTw>(Z6>BrC(7Aw3+1U+C>oWa_!B2Rv1on9)~ve3gSq1u>)ffp;T6#si?fVW6o`IX%Ll^iW}_k>D}pDcw?JGHq13Cgv}xI&x^s*)87UsYR(tT6d28(jHa#=6X6<HlBDnai>6A&q4RLxv&pU0VcmIIc2#Pz~OY8<;=pDjy(aaEjP5HMgGl#j^3#H(GiY?%I1gkfh%~ip5`&r-vgjsyDvhw@rydhaA*DS(G`8x|dJ>xr}CzHZoE94f|f1tnV{fv3ja0DSn|;t-f<wq8qh{iAz%zzL+D&?zK8dAOqPYxjtE)vzNlBVx5GWPdA&~5q(Evo!A5ab5<Y*Ew-}2D1XjsU2<dNr0OwxF8)3sZHAMPMo}6Si;~jlE2~4wHmgq=eXlhe0ZClCZCg;>t|oqtOSTjOmEK0ZiBuWc;2q_O7g1hZLB92C5qK%cY)FGn{t^ZZ*c<{3?&eudyP%m<k^t+;$79s$(oW$ewTUjFuv1ma{~9(Z+LK-d-`MnkXQ`gNsl1O&QFk;Wgqk&Rd*}X4UK_TVzUpsClZNbJN71Y*`6-pma#gSy)W;oba&Y(PzQsB(xw)CS4_J?suse&-NK4CUl&9b%e+N15U=+OohUjrAU{^Z8;z}cfn1VLQiv4M_H)FwWr3|!sk+Cw#lu}C4?=?b$+$}gOIe7qP09^pTkfkTa#lkM`eGd@Zd$+8PA|z0V6&v`L!iAd+yijBoocFx94A`SEDwn9C(^=7FX)KRIl;<fDRH)P|G0||K=WRF^1X|yF63%m$0t2Q4)s%2yfzSskFmQmp4Lo?1rXpQLD0h`73)DpM1|kde@P&lnfJO!ej!ktFv*kClTZR<sUXR!x6PanEb~fwpyJoW7Fua8!86dBM&sqV_qR2Q9DJe@u9vTsKGE#Zw+}>yQne4l&iORma-L`kUi@%pHGDmj{oc-Qcb%4!gU8scz1PurFUdCmqClk(^iAkq_&Q`b0mGfOXXNqym+$uBfy2j43zwK)`vdv9M`5)QlW86Of^pi`zY}vc}Z(;;Q#9l_}W2A1bwOhAa^X7JUowGHg)=y&Em}Nsyw|?_pX3RBhnwkL$DK}o_RptNY+`iA7s*GWbYwTSz?beBB?Ed(iQM<+`DYMOaS!-`zZHlZvwNtqjVy@qiX0kJ;vP{&PId$wGaW`k3ZrM$|_BL(NHZMP`dTvuDF=oj%AAN|Zs6_e)b08@QlTZK@7MII}BAGA^avaN%#1Hf!$BzqA1j}J|SWF1VK{Ubw7$6B4K?niBhynyxHV7o-NW|b*Rj_#fjz}jLr3*x_c6SacXhkxfjlF9DZK>9cEwiyIc}48d8vt#C_Y1X=!_VG_hP7+_Xka~)H^O?7zyh)Ab>wTf9S%u~B(KzPgQ%M3hjrNeK!FtWpPYW?H30dm6&jpt7CUsEVBKL!J`(hPg+piQq~X$+a7P<uW9ewG-=_aGkppRq-*GKM%yIh^{03ba0H6gQl8}m!SR&p%qwnr!rn<bn&x>SRT6oY7a7huxPDLF+*sLx(bJ4(Pqz_EO<7xVFkGvwYdK4%12?uhGW{rJQSGy?%Y75%X#UI-^`z`v%PmR>gjWy+$;5>(kcinbCpFdp}ZI__9u_@RPph|dht!bsuvTS@6;UbDoeHrPFQ<E!7zjRy0kD>&duy})P4nFnDIuU}5N+4;9CV(41&99+Ab8Q*KPCOfHZMlqSyb(|Iy5Edzn*|ofNzy21N!3W<4NR>T16SEnBzT}A8Kzp9%%L2?N>qQ@G{B~$aTIV<lr~CsdRGqho69?!$dN)n*AIKoPTGhz9wmqSGG>3!D;?ldkw)W-gUs=IAfV_3XxwO~G16DKfcQNfu@yg~GJ&M{c^hFze-b>_@02F}D+Wt~LosmBB)?5HxwX$=v85-lXFFk&>`X|3XReHNnv0{njZItR<V#yVSXY-eh=9(7T5ecCe+jN5Wz9`wn*F4=VzK|_VQWg#J8BtKS3J~>NSMIjrUnADL(>v?HWW{nnl`SIemBGmB?7q&tYpO8`I?Fd#%}6pD)z4A3{2o|Il3HizKw1Dr3u|#dIQsSWnvY&*{E=O_%I^l7HN|ptsD&~O>iO*8fZd?bHZY&I>BPgxqkjcrea|9jhUAqK{E22Nb~Vy<U{h5$8X<TYzG4$%_1zIFhkVIFS^2v@plSLOsgE^h9^3Slxo27-b!Es#>9C(O~;siB7L03>V=4N@DR}e*s<AkHxexVI)iujeDD_(f(5pvD{;eP3i4maa7N1g1SRS0n-_DT1-52@h{K#vRPy+92C@Xe8$04~qh|(wK=m5Z`QFB#wCW^q<ZR*%U!Vsp*^9V@jJQypZEgwmkc3}Gg3oHga9|EM3phbnMY7ljY~^ww+Ja366xqrP?leeuDq~94HEWI7NY5NV>2TPS>Q4Iwfd;SXW+1o~X?Et<{7O8cMY~fD`(mGD38VUuRrWOeJjJckhe2+`6#qw70u-zOegiOc#;16_L2j}4*{`b!kodV3#^kBUE%%#ZejYXK=~aR%Xn7eA1;vKZ_Gv?xhs2#x=XZO|ZO%<d7b|1rIER^>9hrLcRUns$fDiU!cV+?xdGXs#vP)oRmMr8=Iv4%URx0N5@M~+0qO)Uh(qfludI#ckbc2On=8PzJ70kg)WuTOx;0xAZn@rWLNQd)JpkFl6cA6~WFlAGUUvsnH{ac%#&&-daY^y%z_`3hgL*2Qu0bVw@xwAi9FU6r|tP|m-wb?$IMl%F|U(RkObQ?m&uR^vtfS9^JJzi>=$3*p7)6u0vx6#ymbTs#93<C~4s9*wiW`kzd5S##`cJg||gxx~4&0i7RQq{?W7n%3WW8}$d2;}<@!?Qv%M?E~4TT6aDfjQcQ&F^6TIWjEg6S<xZT!Cqy{Uptgc@!Dw2B?KlrZQ6QHPjNy-SQJt0y*};ng}NMXkA4*SK6$HzXtpR{g7@SLz;~NM+qJCdT;1T*vac_J|{MG8Z97LVn&TzO$<~yOFwbS=M@o4gWYQJB-N2M>kZ$Iq}moJ>f7uRDQ9>E%|x?RJOzKjZV0tvWhgLT(>Su=5yxPB&|?f*Du;EzAl2yYp@XtK2IG$n!hWeR#2FDOO}sV53F?;h@W+3ar-<4Zl-;+|P}S=0C6(!J8wd|{cD^z$r;m;)1d>3EwW>wFO6SQ)#Q=?Lcp!4trgP<LMYi4&XeaaJi}RueVHb}-3agRoWHe4KmRNU-n?>kpP;T@V`R7Owd6F*l6GTF>2#f#itxPwolf!)17l1EW_@R-?C(Jhq(U3T1bM_n|?JRYdG{G9>3T2O^7*Sm;1}FY1f>t`rhR8}-!fLb$<t@EUGnykLM1~J8U)tf%Q#_p36l-y`S9}m&s;FOYE`T9TyK#1+QOAG4=c#7d3u}JXlc1)cyZrsF0zAr<-l}Alwhctyq6ID~8Alja?s%<|3+9dvedq(&=xoqoOq3#TGO(Qxh|LvtUoJ%>ytthg@j{d{hXbO(QjK^&lt$2kv%RH5gx=GK2uZ#)?s^?p|DiWH=S&C%Af>V~MYmG(KP)wS4V})&dat<BsC-&zLPedNUzxg%C#2KLwcsA-QS3#uHyjQze9q*F3zeEN1u5e!=u~B~GFT4(EZ`oM+t`v%aIUqR3T@nolZ0?c`=dm?iRuQ(D7uS%<)0_a?-$p?!Lr<jJK-Oz?#?{TvSsPkwg?j^adl#(RfbpJZA7A7v){Iq*YFRZLJmsgQ_t57e$Y^8;U>nd0F^{?$%|*PACcE$nfd7yV~nb8vB@*9NMS-{7la%VASS4@lb-fgMrSPqy49b#Q0#pk7ktkiZUCq+`~b0<F_yn<=AfMPT10VFTfUeT398>X*xf3c?83H){q--Zx18XL;Q1h0Bb2E^a_&D(;f4eBhswJRXFC`@^@ikH$1ios9Yc{zo)TdGnFP~|sVw$*^mQjW*t#cU+fZt_zA;;_rM&5=%57!bTcmF>q+yrX>o0MY#76cbQF<e?MSd<O8)rzP*h4p(E6LlIvQu2ssu930)aq5?hW_>NTq=exo}AKh>Et<!a#>|=!vb3pJo;=+W!7*xV)>rp5TmAQG%5C_#YDvnCnOYWA0FpbmB$G^we??1iUm5H$MTzOTV-eo=IIlXWtnywRz=G{`Llyt20{0p!tHK_c|Foi<z9pwArf)Z`JT!+GMz8|%lQ*guhjiVMknAlEXzSwB-LzjCYd`y9CBXMKn!9_MaH0CU@PX+i-s*-h&CR-dWv?K>Zz{S@XG`McnsjbT>x}Q1haeH$(O|rgY~mS$il8^m-yDLq`q~$i4tR*l5Z-}A^|gedTn$EaxZG}N_*DwZOxZf|Cn)JXvxJ*%NV+^HOsd`8lb2#OsQ5h;`g6y>P7nE{wG+_>equ&)es6^G_7KJ*v8%*Na?}}oI2)oKKu!CHf6VSIdKr*=Lj%+B`;Qn?;_&B_E<=|ud6Pd#OOZ2^Rkp{i`UOp4wjAk8=JoznHTJ|-c^QROUFrGU^Mj(GY9GAIBDVWvg@auX}@eYP5IuNhQ~Op|JPFH5CR$M?XA_NQ~=nO2AOUa06k!6XmW`QAaM`)Ys_|qSSo;UVG9WjsJq~^+|%A;74oow|Mo*btfaKxY3_LrMp3>;y0j(dd6k}GZx`02ouQ3MWnuDEVKTq!VLBd6cJ#ioNwT1RJW>hAg0S(yidhxu7(h?>sMHs{ChNvP$^9W_Uw3Xd%R-&~nt;=r8-5vZ2%xd<(2#|W*>U`TndF|$6U`=g8VB=*jU$2jO6O@n9y98N@^F*<nQ*I;Li|4#;2RZz`L>;Mi_SYk3d>{qjEFNgv>&|S9uX}sm%Vb{g{M3{gW&*Ymsr33FnPDF6OD<+HH+WNAt1p-tq$UH&1zHR)w}B&FWwDlz97yDn~?$TZDV2<u1$}1o^QRsXH><Bl~auR<;p=5$8IP8g?8+@24Z4{$P76{#`~}q$E3*zB?ftFH6(2XgufouLD&A$8&3fR*A7fBN?hHZLCkvh)aN`KWaVtg>s+SF1FnFlRRNh}^U-1Tixhh5ep#>*Y-^ky8Gr49EZU9Mdq=5tW*R<PWsz+c*l0d!%-1M|CU~I<*4=%M|IZbrC>SGF-ufwoYMNWk$GEMMX*|F`PvV+Yhq-fcl0Rk3c>;wNH2{T{`_nUpaD%20LBSnV`kMDbyOnkwrRPENRf(SAU^Eq{ARTm5gGcX9J$m$eY7SIq{Vt4zx+%;)6xW5pZX-2&Y?SsGY3&FccZ+dTxvE-yXw#5kQ~-w-h1gjEjJHSheYp%XUaGAWW}7}^y~EIm&19?ck@r3xb*t&J;+=DF@4i*kw53!wo=OWgPOKkhFDZ{cU6{Qv0!_wUr!WZwD=O78K8<1zbfO9la0*^`awu~xH1;|P<~zGAQ5wvi#K)CL4eEpchk@kxD9Nl?X6k%`QY~JugL<E|A|+0WyR>W#AE(Vs`NP~xIC)gh>yYg5rGQn3CcO2Q1~D)UEml*XUDMqQT+%>j4fJD4X7+Ns2=8Z6X&aZA-i&l>TsqU*!Vc_Jf$s^Wh(a5)!bS;8ej|lnU7!^rk(F*`Il9%hx9^~_Ne1Lo_*?G6Zg|6XxziD&7nO_?8e~^M)K62x=Ore+H+jaYrH}D6PIm2HnSAw5)F?Mybm1pY>R$?ni6q9^8M&I;s!<Qh{aPY|$YR!DXA2YX6m|_5BFeXYt@_SfB`O4V`sz`N%w)-!+WJBvfn>ufEsx6T^4<jg=Apg5br;AKsPrA!#xwuQK*q2sO-!EpLs~1XwI7*RDP^<Gp`neV*Ao{ncSTIZ=SP?M_<)gw)42GU2KvW*-$I_bJ0}~L_?i%|nZkNFXo3m9K+y*`$PRl4*}de6g;t(M%O)o0_HpmJ9n>|T`3vocrA-S1-ZiIjQs27GKaf6BVk<yE^*%t}ZIX!jd}8PX^|c{-d?VWxUnhWKqvL-+L|81wfR{T>%Yh}VlW{$VhD$^ODgsQDspwI;?yzJAWO9JOkOHr8(f9{op-B*GI42MRl#N8O`HgmU6#C33%au$Gg+Xr~TvnIk$saVkHULVCj(eaG8;4QBFmB5Fn#}r$m4jU*v^w(2o7<CMUxT!`7f>MOU>&6<-Rw3sUAC*}$`#hTPV$URL=0UDF@@4^bSl8A{I)4cAh>Q`BGqQW!&p%`5b*X8<v<WOc$gWQaBof3c0DW-zRRG=>&RH-FWF|D)z<xHC>HfKDrutr4F$g#^DOSJQ3nGMPP2)=Gi6>N2(rXRrmqTO-_o=#)gnW$_1HUB30(I<;t1u(dJPg!S#9!O*{xFPfs}m2IUBQ4#KZe|$AE4U;h_-}MK_5|zJAeevsmL5NnSkEoiL-2Kx;z%1%U<`HYZ5jl+{iRjM9S0zNmHDDs;BF<7y6yH|QY#K9s>d7;D-o%(Rrl!x9V=paVu$SfaDUxFo#@ncj(j-MWx+L3la9LK|M3^_%%U7m)>V)QWe!L?n+euHkD`6@3%`p{l)G3YMEkMR<vEVw02kryM??in&USo54b>=Gqww22&0f{1thNTsG~T8LjP1K;WtPx=UK8axas?oWp)<f#R7o*+c46Ex^g8MyQ3`*hliL1Cn5>%OPjVQt1!Eg%5iKr)%GF&22Sj{71~R5NX?|v7`{ZH9noZw%+i7;vaPd)cy!8gwVx7`X<0=?s&T&&s+SV_)fzBKH;`Y8J8PP*?FHBFo|>oR4dpI_PKPPMqhTPv=VQwkwLVf-n}L2Jg`iAvzre%OP6u&XLaB<oP!Yq@S`B0mvHj1ueNeegtb3jg4Ke&vnB+uF3fXBa<z_P{euN|BWbsKrO;>n#KqbcC!*LA*3c7k&lU_EQNr|n2R-<_J=6#+BSuCpD{bwb^7ex#m+GxE$3C9x3YuYR=P2Y0z|xDK@zFPgw2K&6gzxA3hH|IfBE^zLAJEq_=3?tTY?N3>RbGuzYRNjWD|M%`tuDG#a*6z}!(H~3KP?YTKa#EbgLPNiDk2hA*DrnktD{ENXH29{l#wl>-Gmj^v0S5t8XIit<XO3DdH~$0NkRHjF=aX;$gvDxx5hyF5zode{Kxp|qe_gd#hO4HXX$;P^$8Q%{f6T(;2Zx*pOUTnksV%@+i`0rLvVnbm@HH?3pdhpz*uC}deAKzok{`+j^PpC%R&h+6g*Q}EUmO%g^VwRtWecJAn{WLo%u7N^?ZP`IIV8tJ4jgiGayyUQy4yDWc^^qqWq_fQAKA6_AhN#T_ub=(FT$~e3cBSCV%t~d(-m|nC6JJN)4$$r8!s?%<D3&LAD4yNRE_hk}$v(Dg5=Pn+WNvmg?0?-}O&m)aW2@V~>muV(+*6hO=k*sGuIJIt?mJdmU<{L1Rv!>?j{8oa&SqwKv?WaXTjd8F@11XuHuF;B#>OR>N#cSRA`tPC9zA`xQvX+A@gQ$X&Dcz;Fm*3khyDOUdw_p~HsB^aIv9R>%M?^oA)s?PfnF5nP`ptVFeG8P3+GAb(IT8IL<@J3wXVlr&3iX+e&h2z0vjltqz^MA<W)?$o`YAe7=;vXh#-=HBB87V)&{87}+~&&RTBw;i{96N>OAhsS3$uiN{Q6&uZs2Cbw_YvmuyF?g+`In<@=`b3|$?S(;Qk}Z{#!z(GJME$)R)t)r%g^&`SPx4*?_H__?0o>^0LzG0gsIYNcvOG^f+;Nka)m!-Bnab<yA7n4%`$j<$k(+095a>MymQz_auMdM*=+G!^HPIFJF^AdU``#=v>*YyQbO*}|eGSSS+ZilpSWMSKizh(WsQ`iWIarp+hx7Y$Cb0N<(c6$HfFI8DgvbDL0mgWe7lUO#f<UmoHU^<~Xf9&~2!lzsIe6`8>2#olfqUi$V3i@kZ~XUpIDG9&<AwDL7_)f>m`Dp&YtuMD+g!qf9-oE*Ii2|uG5FT1bfVPE>8uQ7i^!c&-?Dsv0TEc5d712G{tZhHw$z+T!lQ+M>#j5KVej{U!tKEXbTb6te{T{Z@ABeuSH{|BFb^aqm&%%LFptQ7Sbn^gx#mzq3t-&neb!E$IstaY%Bt(JhiO+Tr`+=$W5L&JYWy#Dngoj|dR<U7rp%!T;=#9P^06>S!1=LQEkC0Fh2k=D$VRjettZe6&MA}){oT)$61(~8q&ww*Qy>TVtzO$(I8bzr{EPYOm$(os*w>f83hodyjt~gqS*g2C&b7(0L&1xc`6y^D+HRcX$MviuOYH+ajVis>Gf%mZk&3Mn4(4IyCRpp$>J&hM92>m?3*><rdO`AtPOu89_Dnn+DTf2yee7=y$b<^2jT}Z$QA&@s$bZfY&EywSSr!^o9Fpj%*^5?Wpl<(RSzD&IN?eh0_lox!?9e`J)=G^v1Kgn!GhETnPH_5o|K{NS38Mbxc>sH-{#7lMAYEt7uz4TzcnK(x)c{XNA1;C62k1?-00w`E9Z*e@Hc%&kHsgPnKt`t_T9;h8X=e#qS7OC1TWfy+cK~w$6joKwV7>u^h6a=o(>Tbeu5wkzcUMGLQ6*s$GpC?RaVy+{h1us77h9+JUs%yicR#UA3>Q^Qt1y|yey@*QDOPj`M2s8i@Pz||Z>$a;&)6K*PWR57(a5#g!J=C~Lcd=T$<(w(5JyzrmK0a&>$!E%TyIRou(9f>j~)XRV~-dg#|~-e<+3+8clH{Z{f%Fg>uw#zLCe@K^f@v;Q(>VzQ|$SM4{fm8;qb#RJ^9pSS<u|bP;XenNb<F474Zhmq8%NBF1#X3$L>tDBF}U<GUZ?4O$moQZCUBvrqZS<DZE=*Ve<5T%O7t=p3VXRG#jmpC}vLWK4vOriqq|zG4XUq`_$A?&(E~y@>v{NOZ{$@Q4*OUdlgH2izK5|!baZfZ^nvjmM2@!>tscqjtJ{s;mKHkS~=wmsS?%}Jk|{pkEjfBx=|v&Nc<VOT4z?wixB)dT6I#kO)K`uck2*66A&akSQrx~FgO$f1}O0GXu%)>0s}(;0YE`Ugpq)NK!C8|Zbcp?(6E356fhJpfWW|kLZ(IMaDpIas*X<cn^nXyXt0I`S1yZRqP}Vr?c%<#Dq(Tc3sJ-Z^)jF8IjRP)rW2XMq<68)q(wM2noQ9L25BHhKXFk~Qx&U*ked7~t7*qdsnQ}tcO#G4DXi0l0*I-oL^f{I0SN>EW6}T&3Lgriv7lfWv<8{e1Js~M6Gu$K#(_!!kts9^1BBoJ7yu*yK^zKF3=BYs#6Wk402!E<|IC-x0v5`i3yBJTlz=x}o`l50w^oqKp=C_qj#&vx!~VOhPksCH+v)E9wPD&-#>dLsQ(2DyA>Bj%R*AbB>A8v!)oDIH_=GwE(agSA)C}In9wnmmm}{|r|B!yqv)ikrM0#p7{f0>Ql{h!Pqx;IT#f|B{U_;9w*=)TnRM88joaZCIp60`RiX01gfBF!1p4<Ml*9uM6>fKgM_%jVFw&7Zt5EmY89Tgq}`WzQa|1PDqwziyqXX2(#w^D9yB&?N|2C_)--MLivP?+n(?Uhy5Ly;Qqg{FmoCm<(5i!6b%38bvh?)JT;w~!p{kxc^NouAH(w8p*Mb|x>$;j2u^M=UiRU)GWAg+0a=Z%<oCM%K9n&9xsm;q#<>0|nM{?Bq~GrCb!x)9rc}S>}&4dtsS{`@t^Lx#2b6-86x)lzrD^C15?Yz@K)Q(qu;*%O_(pU@+fz7`y3;aaYlDmZJ0f0Xj0Ttw&j!;*i}#X~m%MY!V<E1FBM)<u~|mhz33P96)0t^7}IwCYQ4*bm6ld7*^TY%U_Il+t*p{t1b*N+fEw)uNd^!)UFs<$`c7nF@Y=Y@=O?B{dm>S=$CJ5$nbysJ;C<!H*+;WDi!%1Rsp;|_yD_?b?t7*g{ktiF)S2&9E4v6mu<C-`elrkiq6DUvh7Wyq@l<#GNLV_+j1tMdY?I?KX;O9uz_Y46EZb`Ruot3SVfRlL4$Ld6K|vM@a~;5MyM&qh<9nCK)08b^)IU;)U|(KQusui_syzm$L8H4AmM0iFBI@WHa%wDNOCKq&-$=YqS-Y7;Rg$bU7kf_KlrVzhU5TO+g)4yr}~6%vjvv?>@es%jPuQaE6i<4WXlQUM?kKA{s0WCGbU`vIrwKcI0VFxD@(E`$<$nGfy{cxafk=#2b(_od9+kYnbk`Ui+D#qi<UvC?6-2PIZf+;E8er9Y2~PSmrkej%3DwZd`eO!-ipPNTz7YKCkj}vq2UqfEGds6r6@7M2hco{?>1&uAWfqmaE{g#jNDW%r-w<lj6JtE65JG{fB4{c7=PtgwQq^Cv0)dzl(lnQrgLmn&PA3ufJqJ5q>~(gC|IK%Y^{9T-0H#Ly$yUzw<8~J86WJWxj@0N6>uxh%?BOl$YK+GF_(HfPl^DXA9t34CuM5b4_WU;X*Ppb<;Avs=+2xpqZcrl;9Mx<f5@QD(rb!MsSKW472=kwPG4CTftWPT(~#BK5SHvy^c0SUlXpyMWQhQO^GMqtj-wuT8Mpw1dfbgn!kkYDnA`4(s@+axH@%aryK^YYeu=F?5;0s6h?!tpj@AeRLn_SqaAGw!I%BNbu?-i8{8ANX7U)x6h{hf7(|?Z<vX-6r4OML+KT5%YBU!iX>|0ptJF;=c3TvQ0b4C(XHIOl{zN&U0LDMM7mh9|KtvY1Z4M{*jk~efeExo<t@ySEh?Tqy0S0M((QiF=I#;@!UKa04c;CD`&O4!)r-Jo3e>YyW};oNRNF>sb-1sb;mxhH{|C}FJtks5%a2~(iXRm{z+ko+pb#)zJ>(Qh^*<AV`i5>Z1+8bi(hgqg6+bIva~yg2^KS-#YNITmmLd=`d;|2!1|x*>*?E=<A1*g^;kePNCq+13pF<j2a)sG|}F^U1=9CxdQ(WW$bQybq>SJ)g&v55gaLi;8)CFt}2%Aza4jQ^ucuoC&bG-Dg}QA$y(Mc)Ep|@?bPcMGbee2A+|vcgqDfACX->ENV2!5*P;%Eh@!lC{OpG(1l6#2SgD*JZz9!6RO)o>PX3yMxm4_4mqL(;u^4Vqw19#0p=a+FXEM#8Y!~9h{d|NI|2yN0e;!y^_oY01Bo720KW?JNO;rcP;;(wvbG#FSkbEp$RHRX7XD(Vf^7g{a0)l7rUhKF$}}G|ps(O-^8s)57ClgQ(Qx4p*+gIf&@cA|(-3iHMzrRoiJUuq%>T>3_J)0KIA+2$F1~}9Y&`oKI>@f#Wp?KR%wSRGgr!hJIQUNAY$Dd(wQ;E;P%>1SyowWN6%xFA?gy<eZHPIrtKn6JaGKp;d1J0)*Ru-sp%f0qG50g8MSn0KARv;^zagat&)OJ${`0qNPabixh6-~|hr`CJ@k(~Q)KX1WUwR27MhTL;AR)#Tq=m=5BOE{dUs%4*;bez@`xlZ?zj2d3lCv0rsHD#l{RhxKletEBUoC>JN6u^V!o&+0REyZ-3lPbZ$FP)<_3d%Cze;B-Kap9TsM=WW-o~Wmd^~sK{x*=cmdK?B)V$x-#AW^-ooY>qNtk()z*27?46{lquA(}_7qVyh&fTl6B!q~XZO`3kDl4uM&mNyEQ3m2wL}zQAM@OH-KL<%l1Ur^gW@|tudi^9C$cr0FfS+KRT``U8j^5-9n(92!nhqF-H1-K17+lX5>25^6#}=R(TRPqIgZO3cSF;gjbJJ^=P#SA%7q(rKu?`pOek^;>%ZyXKq$N0bH;S$0M_v9hdQ2SUQSrI0cQQP1@lHEr54H2wIguRkZqecj%IWP4V^MI@hh(ENvbbo`X599fXetlp7{uPZZ>DWu8N1bZO!NH==D*qnrcxHe9oREs1KFQaVr=CQgAh2A_0qsZz50!gg>WT0R$;#1sa`1DT<bUF7h#1F3!Hu0lOI!HdLHto5x99Qq`vnNIvV=*e+;lgK#+FSF;4W=U)!XQf7=BFtFMUrWyBoj?K#ZC+sdzKE9dF#6r+ZUJHeMP7iy0f8@^rH0%379Qh#oo0ann8R&!MeF1DF*{q3-)wSyu2Eea@ugu5MB{tYA$qzMrAZ@v=vHG$P23nskHf)7^YAE=fkIi8qd%0lTc)kR*)CHa}JdK?kJ0}hQ=)pnb!L3#~089mA4R)xIHmQQuFw*G`(A81`I=xaw0Hbm{|F5p1a&*_@_E_AbV7=h&~5qyqi1YRXGFxMib=Cmy?2}$LxQvIsqik*LN#z(3%=RKf1*d{Q_Nblac6WS7M^XM;ze!4Qrw|I{)k4saQB+0*m*5*lXZ^b4B!od~R99EC-L1C-_Qk_a#o50w$HYXo`KE9a~oOJFpBa;&5y*hPrgmQeP<YjsS;aV8;wPem8-OPwvyoBi4Q76JBjalXqB9S$qFAr9=cWKF3=#<0KTRACOnv$YNCn+7ZlxJRZx8l}dymNgUl__-pjXL7OUj!=q53Mb50BLggL%r`n6GnI@!1`#`O<pF&;xP8rl?4rNvA?^@Ed)Wo0rkMT2nzWzTw(>%R!f{Vr!Ts-JRX|Q3L6aCRyoRZ@V7FT3Cu-Y()BFT7<8?M-v9M)Q;HjO$2yDj<uN#rN^I%LlnE&5Krk=3v6neAui`LX_`WQPBOr=b9qo!2P<d(EkmJG5hxpgDgLqA4c6=a`218vSw3u}^NUjhqw$zd;DO_OPEEGTFPVdzE^Zi$XjN5|DLVA|6XPy@+Yx3Hz(>OG8*B>5lMGRtxfTHK++C2XHhn4JGh{vmFkYCFRToXLApv#31>BEefHik-sUufwVju{*QE&1Se{4eid0S@!wMssolBrtPNWuk}kdx)4R4`LlSLkk||t1(?~!3HvDA!<nS{$L?2;?yvI8CU|T?G{RRQG@->-h$bPxy$A$MY{$GJj*W}u9Ld{vzZkSA6z~Iu<K}W-c>sfUQk55<8zZl%mTU_lhD*I>u8oF3cFjWS5)B$PQM(@U2rdMX28AX&YDe@XAVunZq2{`|K>nt^xXG$c>^GM2JNkyU{T4!2B>lfA?qbA%Of+J^tk@=jSI~o&NX&G`wfuUM3MQvRo41%<5_E{0jQvk%IEvTEoZ<<P>G|Mpd$D%e4wM1lQFF`NzUVrn5{==;3meo<m^h~MwXNutfqG#F_x&6Y&yX*t==_<C2YP-I;Eb3wjD=z8QRq72FOgJk3fNNYiU_-h*R*Dt7^Oy7ir%k_-EQIdaXCwYJ+knF>%++gzedhODmePqQ$7Xg;S1<i%EUM-M`u!oBS%#ETzE;^UE!aTwr;KJC^o#h~<=aq6+;NZmE3g!7WQBvYN^WP9xTx(Sl&ir-|wiK=yc*R!<uhe5c3bC6f^{rS{nG2IK!nr8b^N&qQkF21<}dY0X<wN-)kkLqW+`!29mlqmd;Mih?iz&!k?75034rdLojT;XoW%V#v`x$YV_?1PNedW9c9nn^mG(Y37Pe^b{S#*7!{!nZ#}%Qg`MY$?Rar=F51X6zoWOc=T(lmoRhJ;=tpUA&G+b<krphP71OxqVlneil5PfggV2e_3+n+IizB4izsFvWTCs6O#&b07Bv5?Y@J`7+J${2LK-Khm8iEJzvR3UzV8*4Jm@cN4I}P){@S3@SXc=LC@m(y+Uh@L17Fub4Kpb}gy`KFakB1+knkv5@R+qw5O#?L1(yC8m#f%wVEu&pKn^xiM%pDS8%Dy)qvCR<C%I)IUe0^g(FO$pNF+a*(UCUg(C3}07uz+4eEv@s?ugEd*>E`IlRQU0@4IR~lv__UZ>vLsJC;et$+SW?P(rB%zTg^7u2K4a1dfiq${Uei+v&IvkE$)@rMLU#v&{dyR}JI!EG<~Tcu1Qap`quE!yR>9Sas(K(NBz2ff-dmOrdhG!$vo|63hKHOrgD|Z+mhVBE?c+KsHT~<p^?U1s;OVa7`<|AwN~25M>RH!-vOTG@C;&YM>((Z;MH!!8I8vbUy*Yjz+#0tN%}0`3qo@@qSTz-9(gJSK63*pf$44Dj%!%a9V%*7CEg|)F(8pAplKCGj>;0O1!kp8BsQ-W^{@w7F{{lW454U%$?Zc&YCU;T0E#Ybsz(!+ggfqfCX?do@!DvaTcv01k}(CX#1)O4wPellOaPRBQHA~vbds_l;O19Jt%eHQ5_Aen<4Aat+A~#-y_E=_>yFcltnGn9^2(~k;_-D=MJ*mCNZB>{k2Pl$aF^rpdb}EV~titqi#qXbxz7Nr}@nvM~nBAcckl6t)cE_UDgF}O-ll!L@%~z&i3X}MYK-s65c!%aQ#m=LUwIbh|tJC*GAMF0#kea`*Ju5%<B10f~CgK0=2*NjJXKxn%yZWmRaGDE?eLsftoE)7j-u*=WXy<eEABjAP@oF5*i`a?|v~pI>8<-mh__Bh<-=l3}#8Yk{BIlOw`7+3T!1wijAIqH~W$!fudkO3)qS!Y7JvNBx)#Oh2#7TMsT%$d-_n#V@!EECLKHBd4lhY%XQ#|ELD$-ks6WAkAK1qC1oLdHQ(Rkp~es?j&^-+_B97|)k)Ob%g{27(YT@d#7v@O46hROa&)ic1d0M@$;iYFTY?2zZI{m%Ie0)obmm`drpY|RrXa16-uPhNc>1K*$c%v2YO(_Fv@9`#D2z{^cowG8aynxonl|B#q~-u-Bl@3BcBlkU5!CkAEnSeOZJKh}M~pCg5a1G5QXb&(o*bDwUMz`r6Ftc99(o?NbCm(TJH1W*-nZ=y1APCz^d`v+FJodCPN8qb@XJdMPJg<R^J8gT#=?&l7J$UH5F}CfF|eflgov0;gb0@f3mzqrLl}mER@P-L8X75H(+UmhG{o)tGfcD1)6T=aGuMVBR%zivVAsuIZ>gL?P)>=Rw=Bh;i@TXV(GG6Hg1%qjp+BQ3^JHpJ%EpHQ5dX(@Z;0zgE^rno>Yz>NaX$>aPk}DsLMp!mM@e$l!C?ZC-IiZ<ceVJq&NI2+`-Z-*r<FQJ_nP{<)p<q+f}`0Dz;-QfPdiZBTmXU+wQ;Gj@Mx^Ht7utpa;TU}+u;C|cR<xVjYi~%M{)nk@wQyR0JS`D;m>x$oU<U9qHD+egqMZK$vw2p-Gn9=$vB{hAM3{m5M_9(v3V*K#uk?BNNp!^jm*smEg0LOv%XjcHk5f+l(ygaaZV^KTdCoWbdLecTFawKWJQ7NFL<_zw)@3GP`!0!w>8}Y{vw#(Jqf10RYaW*i;;GL{DV#DfJg&<Vmy570YS+az>}gmVf8KlIrcVlC}{LuEx2ow-Chdoi>9&$J#yZSxWHW~b?|<gNRX4XNCK^OgNdf+B|1frYxClt-av`I>TRm>&?f|s4{X5`VTEn8n6+3sU!AmLc{3HLn!3uQzI8<w0J;1^=p>%iRc=L$^^QlOM6zswkR1|}5Q%BMp5_^=g>uSv@*1zFz@LCv;Q=-*!@<65{yfl&W(px;nZ!wg7ljOqziVpXWNlRF1~mSV8hhL1N8Z{av|a(Dk)ac+u&~NcIl)o>|FrKjouFY$MwC95)wzo(AhWD(h6a<>YF<5CiI#6G8?vMyg0AhGo3z@MT~VTR;pZCoq7M~pY*-!08hU3I|JT#(%`0l4#u7eQz?Ow~g%NB9K~^lI?<uu9duRL5W`yfK`euZ%PfTlTV*-=f8|dvZR5F(dBmg?4k;#bDi6e8|KL;5ttYb!eris#}Oe0jbr?sP@`V`UW05edtoJddh#df()qN}snYgt6tX&Usk-xV2Nw@vW$vCp-ht5OYSO%s=MVg;>(-#m9c2vT@2h6O@g@{|9O2BQpO0!|(kRn)k>%`1rKjir^;kR=zv7;s68d+!+D9H#3VD~iEGO8J(rqKHAq*S}S-BHG0iz34evUlfSufMO<cMwb;(r4d`fI$2SqxF$L8nJFj-br9qN7GPg?YzTBQ@`~*imQPc-`#Q3%RUJfs*y1S7Hx;tAIVn^2oKR2ZfDQlv",563886),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153225},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
