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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpmM|?0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X}*a3^4R2|>};sL+`9vcJ#p{S+zG3*mjpUI2FvD&7MO;2ujzN`_IP@>m&Ue3)Lj)(U6Ycv1gNOI7M-M;j?`4ZdA^}yFT&FjC9?a!xIlpITOcdO{x=F4G)7gp#Jy_IP&IZ-o|D9<!;R$u*ppY%_rXxF7ap(6GX`h+PdFu7+X0R{2X*?W?lh+-#&7;0@yZa)D>+4;OyALuuT@Irf7Pt#HQ6>|x=5l)E4fDmmxj@|(T7$hYlC_Zq#*kYPHT)XVlgSw0##upxdlo)V=Qtg31DyZQ!JQ$(I3pxCt^YyGMfQ_sGNx@<9qBI<xejXA_3RQ|bJG5lCyUDwiRxWr@V&&mhp1ty5*W*YbbEdq__NjL2eg1Csy||Q*z0wcgcRN#Dp8egELQ#?;vU06l9!mKzyjP!h3-jnpu%RopdjnxQcP^$VnJ-8BimgfWd|#$K+4=nNhqu<xe2%fxZ(<G9@DeopMN;gP-ukONY8<7d#<k;-B~u4`m$=W_<tB1S@si3{UQXNU!+q;E1*@9`x5`Nnlp^2bzItb5;%)uN4HDW`_x>E*;D!lkZ!MgSMqi0%t}6^3e8~1KDKiBJHjn_qe|@ErtyU{zN}!p-Z{<?V6wznOw#byx1`eDMd4`<n0@7p#NzewI9_|}G1&Wc)<}NDJ;{i!A(=0DZMK&Bx3X-kjCfm0EY8;-m17q8T3rko6g(RABn3Sbu@c>I%EOtOf0rE<>o|CHp3J)w@ZkOHV++vF5h*mGOl_I*>9iR>JY`g%FX`+c^)IfTdQ2QH1gJlz5@?k&$(^69Hl1hc#F0e=GT<U2h-jXM`sa4X>X{RftQd5yu+D6S416(V?HWH;>l9|iZIl%I>ZZ75N<MB*S1fCzotfczPO(Jvmc_u@G68WkX1Rw>pU>E_}xZz&s1d?&%f{hrhFQm+#<3KVC<?1`JCy6F%3`60rhSNwV<xqQB_f|Z+74yspiV*}hS+>I~`luZIiRljnMW3Bv+0tvjf=)6v0l`jp*Q<BgX$r{036if4HbGfuf<U3{>1-?h>|N{EqxD*Rb@fW=t=OagS7YkcjA?a^Z+Gvl*w&S;F@OXC6P%9`&WRHSY-X5}0RV#Fq}%<ZwwH^QFsXSm*TepH+N0GwSpXw8$PT{xhsX8sGPmOVwQ34>D6YGcv((&gEA6tODIhtyX8i6M%b5eg?>c{{t*!nZnO3U<2Y*B6PQTua*)2<~K=%(sc;Fc9fX&^RsEwK*iehnJP%^Z3ICt6eylb)N_2%2rinVvIhcWi9*HMgZw)OAzF2<E&dM(xWYqq-P>QVf*-cM<oZ_eGd`r@2*b&Ws2*4TCJ9$)*J{@02%?(kPzyZ=kQ>)n5Bv-Vf@x(-jTj`i&*ogp@BDJ;YU4?f^JkhNM697#KcvEQLhj;*9!THj(aiH&I?p%vOg*mIblm=dP5a!e2eMIw<1qn)je;v|<V+6x#77zO~gH%wlxmTZZ8i(-kD8B<@~6CBA{sGb|W<cjBCjIsOfi5*FtpIH@Zs!&7}*<Dos+Expm6%`VRLZTE^32Qh+K7PN~u|`1&J@RUOt@UJ<`yCVu#d=|hX7uK2u;vn^4|)N2;)@);&gRy3_I6d@`uDTN_aa*KUy@r)F}8DiPo8uV<XW%prWCZGN4oSJKlYmqEg_kyQe{-TBc3ewNf*+^l9@nPZJ0PL3<&Wo=S4FbXAbAuw;IoGM*h-2KkBV07BS@Y!Wxdo-VduU&U74a+G=UWvzyB4YIS|zqk86YGTLv|a5|3VWO}Wp@A3b3a~;p@IQw;6{guI2V>8)1ufMV_y8Bx97^W1Ul|U|cJHWPT^7VA)NyrvIH9Yfe!L|6%Y&2SXo$uy<hws~|u_uG)d0vgK_b26SyjpwlY#r}sH?{X&H|eb~>U>UO7>C(_Z46j}d1N`i=S_P%mmP~|jow&XD~9J!E&lx9xb<><i@QjP%b$|enk6Omx19fC_%r>j*3DYB+u4k_{Po&;slBt4^*L?v{MK2X-Hk=9M{BkIS-Xf@(|WPZ9Nz4<X`H*}$g$;~V>L${YmT<3ncD1i*R_@Uo-D1}T~GY;YMODi_!+<)m#^EM*|NTHiqt!)#+u70P<Xul?$y)BSa+|8Mf2KXk)2K7&7SoNk;PY1;xoaE)GBpO+gpgXx4Uo^@A!)pQt?*D&Ub9zOgXAuE^?DDXH5_0bm@3<of<}NYHi2Kgk3sgw?eYOT!nUMqmk%ivHV}JBpQav5k-4QDNNa+V~Z$q>S&amN}tEk&BIj6XS7Ido0z|J;MAD$?V|INF6Cvrcm+A7mre(zqSpgE?AjvhydLy#XuagkHk&0gGgZtzc2?rb-i%~WcyM=mn<K)4#XW(-fD<PWC_#~c0V(L?*I2#dw0;aL`vd|7Ov`JUh$z`B!^GTurhlu>8T%`gF|3r=$uT1W002n=lRy9%77z%;;b1@>5h&C21G13{0|#9E#hSlH0mU;_fJFWz+6HzuvRt8)8sIsz(5VQ1y?0k)sW-&dyDbz<cK`vTqQ1i&{SlX^99aU>ru;Mcd{Y#+&Dl=X3byzUbY*7ef@7#ofUm9|bve}oD?{O7tpMJ@dcM@~=Qv)d_MiZ521&6grG$Epkb>v9aq>HD-(|_Zhg*4J^p%`|AyAg9&)5q(?3_DE8$_CmPn=D{2QqkyN!xiOE+zPT0jJnYHw0DM6+{Z+AyzX-XQ-7JQ0m|m<=2YB2@o2(j)XiT1TUWgZR772hqlU}3oXj$M6(zcr_N1Vku1BbDG4szfMF4Wn9VFy`^VXUYVWb-8s+}-Cs@3wiDUilc%FNN;h33GsHxN?%kfkv=(Y7{E@3L8#-hYhq^fQ1?usYi#H|UhmPSYnP-h4a80W*LGUY5kUvf**P5&ybftuX$o2wc@-lvmR%eTwWE<B<#kmcNko}GZ;I)D9=x~tsfXx3V^x03a|26@mz2oM*ze|yy>HVUnT?DM!28%ULuC?4z}qZb%$OIk*~`;C>uApbaZ77|5PxO>uM7NO)r_H97;SZ50}*grF0<}SR@udgc0rJs&<rq7<+<1q|DN+Q#yry=K(&#%YMr1vaN?0=$qC2-7e7rxBBM~8n0rNa=SxYA(j+>yRxE}OMr*~473uZn^%Eg4GrOawPhea!_j0}s;e*oThw3>ffQKb-GIjp3XtA&0uH;vW^_HY^B@Hc3NTC<Drd#1#^ee*pyWKbWMYQ?qYz1~=)ZP*u+8sej^fruS3@X+mAP-PvjlV;)99tf-zl$Ty$u_mN>mH!Gwwoyc7d&utRAPCxl(I>fk7%`-a~w(A?`i72#LnLbQ%2HsX3@uGBrSCqQ>_wn|Q&c+Hod8VLAb^@hmeeqfdX~#j*D6e<!e=)MjlTTRgU*HIF%sCK{30OjOF4^n_5hV9W{5Y<aL#4gZAka8Gju?9!wE_!;;Dc!cw+U|+c#1rDI!Uh`Bo&!X3fKMYH<uLl%#uCdzQP9+O8M^{8@Kw9W`bBL(2ympGKjSIutWj(?EvD@OILv5tyXYBPu-``0PQnlR&f~p&l3sofhQDuE;AB&U!Tf#(0MQo^43B$7teZm>*_^6qOZqjBFA*W1iXkaT9L(HASUSZSr6f%92$zmgOJ;CjZlm%qH{c-7I&y;R8GJq1?b<`Y12%vvRuT`5rZvb6?_K&ymyELdo<BIWM1v*Ee%nxt6U#iBIZ*n48+n$Car;lby|GAAbolOM!yqj>-`9FwGr#h>v2n0s^5AOohysHdzl7_GBfUi<=^D?*kmk1R5g^h3DwYgN5f-8QZ!WBI!1)0O5dI4JBDOINH7}E;EyoJ%f{9EGS~J1NY7l^>t6NDy$NQN7AKj{7aRzWv(2tPRqLK0UUz`(`uWl6qXu%?eJv;oNauKw`;%>O?0zTPGEwi?h{WK71)kK@F3w@ry<Vysfy29ZBJ|sNO6p3K;5y*n1~1G)pusepq97o=vj=Z*_n@4tJf(4T9Weef=f5qz6x)MZ8w+*jeIKQY_4Y?Qo#Bm_FcSOIpnGD!SMoG91-d!=CF1xt2=DpIyLF+mxpFTasRgF7s7hX=HOTsno(QIa-D+mVo(Qpp2SLlU4hPH$C>(5bQP|N((A!e8e9qmG528!&{iYdpX^s#2vr`Vx0~2b(0wCh+-%ns0-64h!pfflnyt^CG23|fg@K%5GxE-whG0HV8Cv-3;jUEbipIE=DcR`w?S;TKV;#OH=bYp}F18i*Et3qR0Ep-~3_M8vQqIM0YuV^eHpUu~On_nVWgi0mIqeR$eNPp!>0foH~k|FUicm4Xn+rx}NH>$Y|%T`UZv|_Wbsgx<!8>@Chow3g=8EF#kUFZ;s_tCzm2xIJp=JiO9WW`O4wY+rw@haX6$Qbpz=&La7eyG8&Q=Xm!=yAqzg0z>M@ouPv+(*eIPqYqfh<w)=_uKFD*~~{()IlVrs)HCEG_F!$?<%zA16FoC?&`j_pu_j&!V?5Fn>(G#1mv{GdFFh*Z-EisG0xXNl?z%5@y}m8GB%77x>yKX@+FMVDLzzMZ%+R#q%RqPLO@f@WG-TkHKGX*=gPr0bUU(cKnfkM=qjL)v}G(gMu@NxGbB9E#*P2)DY4Ge&aR~S6vQ5;@Cj`fb4sB1Irz9dyX(l)s$m8N{dsAM{SR9Nv{)~K<GtN!_v0ppg~xFP?bBzdQ)z^8n(R+w`7dhJg(q0Y!nC1^N|6jig%7gCzIiy0;dT$~ai|Z41mm(O)TC6gHH!a}5v6HmwqL-kVoJg)-NuKE!gMp_bL*fYTHg8i*2)E;oZCRU2+wzE9$t=XU?2nT{lJ^{@K~_cn`>f!HpAy*$w{a)l(2P^Q<mKA09TI`SwoLpRPto?F;IYNf292$RCi7}q#s#opcd$8omKS7;b>JL=`x~8p)Z=uI~LhCf0{btZdx&mEQY|&bchUbxh_jISEm2%ki}+b_#fPddY9|;o1ieK*3-WFjPmnLLLFrLh31-yoR5UO&pf|SM}LRP*4P{N*p+nE42;{r;pc2xV~A`$FmTvM6%*P%r8VeIfwDW}KYAh=$#%_uV(7fjVz?BMqvlK#DIRTcGx|)Yztz|QXyUPEbti^DR!=k|ls;h8Or~cthB#Q>wAZLvLS&&^++Yo<{=-Cg1PnDK^%j<MX05Dbn;fp=)0vc7_#FMFXhBSKS@rM75<A1U*<E&<B*a1&+~kF<>`&<}vovOcuy;DeYLp!thc+|&lO35CJrVEPjR;J)thh<9JA=y`4Q1g^Nu+EE_#RhYl=8TTFa8-Ud&(Mj)H9WSg0(PV^X~{C7{V0~pOokw2t~BR6=M~wOSNqef!{L#Ia&mD$xa_6$;m7vGHybb?e?~m$e|nYK9m}0K5Pa{qD#ggIx>|)KhjVRP{nT7L><v7v675FXozZA{{Bl<5gFAs37*HtPRK!Hxi(;rnKTw`qRQlx^?K$Wn&~wD^?b&Dc^h?XnM(AI+atbV!DJS$UU>>`u+SAS_W{d|dhY<!B-B_Gr9t5#PPe|368@4=rH7SNd0kVrgJUp&kd)RF)#@T1O&<FMaL1lG`X{4VeqRLLUo~1%E==e%04R`y5>D)mCqM)Ae^6nu(9-dJ3~2)>PB?WgOz_~mqW4397^13@iSjz5YXxafO%-<b=-2Rlr;V;<u;bpl_g_?S)J~7>3;T({?t~-_lQmPH*A1n2`YF5D38)4A*Mu85RiZFvTPmxDG*alYxsGE?fHdd?)y){wE(iY2AxmtSnW_WCKgb!Smkn@|p5B*sl%ZR5psthIdkgOkf-?p7LB#ezKcu^06(4J2nQ3)>Bjz5S!To*5bK}#6QYdR~Fb|`l1TkDY1z8M)uR6ToFoeaBBHWU$7+n;G9@^hF5q0w39V1%X`6GdKb{q)@M-lp)6*R`vtHg#I8MxrSlZ5si_B^30=p9@oFu$}nk4b|71n|>D9uRJCHY%>99rq9B>TVqb=Zhw%E-Q80tqezG%<_p{|I7pyKMibtJJ>H=2<25_?w-%E$~zmr{zoXOv)az2|7HVcGJ<q2nvEqXP{x66nI;h9<&z+kr1S>TSLx1sp`jzpqRb&35CTl$qK6tQHRxZ;=Tsk?EbT=HY*MDi9&X4QuPN?Gar_l8pDe>k3kLd#{lGw<QnYw#e|nZ;SofA9kdi5o_mpmG-KsIGXLDHo#U7!I+QN@HKk(XpD$w+9w|k^q)SVF%)KmpBvU8GGN7appY5BM~EiV*2eom2m<sFqKKLrMMY-;o$2f&aA&yipzSy`}QLo;Hz&z=p4{IEeK{E!(&1Hqjij=jjq<XQ)`qr>rS08n`}0x157z1ckYK)}=lY4|<78u2#(8@Xzuh0YC7Qk@L4SU|7YDp99r0*WIE+EQwg0XS)Azf3$vf~qFO;DI1OC}b1BV*#5DBR=}vdRXxFS`NT(&lZa301r#yC*|G;=+ggx0jk9&!RGwQ-osD&bWAAP6vSD*N4nF90Cy(VK^9YPR6F*E(t{{OhjKM93Nyl|O@be0I^h7!%N2k0D2LZ*U1Nllz410AD*$)C*N`PEkXa3jjdQ!|5G_h?^e@YpTW;8&9q#7Xs2KSFH9UbJw@XtIWC1q}<y#fsR$NP;;pzHs(7%dKtW+cv&x*zz#0{SM#5u3z#1LG{!_B{rq~<Q;qE;-sltNO(yBdjTlYDysrGFO#mQXd8KYV~<Cic6|aQGlePVb&HFR3@lOP{Z|UK#h7WX_cZ#%fs42ep4_q~qG0l|~M+tTMn<($s4~AipbW9lilX{)HU5?9-16&a2znDOV}`N{9Uy6YQiJHdst5gKOkM5SQrs@NvhFnOOO!c>t?+-f|K}Rvu?kp4>MC>|^i4<614>&>8divFuU5&rnP~GT<TMf&7Am1{SAOigFf!BH-7GE#lQoT=ntNsR)P7_v38mXKPJq&FVCAKt!g4aPG^<?4odrGxx$|kcbR@Q>;Tow-!)d7u>Tcq|cRCx~?l^uzeQ(Q=f~Kt4l^C`k_E}e50zJJak3Y*}wVYTY`ZT{fY`jkP(ohZjq1zKZNwiu_y($-ll+T5UuofHy1eGN3ChI<-XYIZ1iWgpXzM(e?$>(vglK{iO#BM6P0Xy6HO;G-3KI8tA0C=x>&Xe{P{DVJe%s55F^RJ*%|?lkG&y*%M()e0o~?kAlId~brkTtQdBUUHj20`;0FtrRELcqL*&9I5*kr@7}&%Smnb{g8bX|6_oow@%m<o@5K{s^bkQ+2*i6(P+BDQSCMp#oJbVooHhH6I^@2BEJ7@~XPyu33dyAQ#+X<;A0c~Ih+u!!y*o`Lx+g~j5kNzUqx)AjpR#i!HP8Bd<TH+Kk><xQ8j@&k->Po^tm+wLbyq!ov@b~Eq=Qe}Q->?-!pee+cqm?DjbXOq1T`K{v&hk7aASiB@%VnRadS%wMEV>e12drF(;@1GX_f{Z$ZjTJ;fG#W-^d%P=sfjBKyG<nbakR<`wShKWcoe-!;>X`Qz?{Nr-AWUt`|aGV4FT1^{4@Z>REXcmtW20&3IM6GavkQCB>e<3QwIgJ0@{2C^dE4ONpY?~_Z$6m2@|<?hjlC$et4I{$XXHOM=~)yjp@+jKLEv$+QtaQKP&Gw&y|?+D~$(oM}&O`A2CzO(Icwcf>BW%VpVTMh=y6Rp{0es`yz$E#=~497AD3`0E7yoG&iQ~_#b0LJ{A7NUO%j^Z_ffH!e5s1R`|u$DIz(m{MAybc~&V!wT;_G#Dq^u_?l^KB!YlxfTA+?(^l7*urCyTZ5A5yCxwdz<r1ps+cS$qMNSR=yYZ5xq-wA1HMT;^nInR1NNp4_&Q0<Mq14yDM`n#x7=xiNUSoJMDSyj~c<9M2cHA?llHoFI_`=e`TVot?GU7Rk=OSVq`q54>lz>oetbdRg%S0q44;Ym6!~d2<01&BS?!;!XpM{rEaAXCftHr%v8N&cXiR6>&Z1w5UI|fvS4SKCxcW@Sz{t6{Z-sV=Z_t^nv)y44xLmP!&vBY9>SVUP#uZNoXz=dKKX8y|*;S(<^qO>|QHcq_wtt&<Vg-$~g#nN?!00dY<V+SNt`v|8v{rgF#mY0-G3Xz^r0*xO<S2@c-f4{}i44Q{aDJEx={I196&JCt*)>#IbnJ<h$R3eHe>Q)cFn&3sGN3#xt^_=Fz&veU=9%1gD*dQ~0y@f(wOhCXYHjXjk=9LfjZT&C4`SPp=m;jokT>lr(oT}gKOOemy2BNd*F~PfH5NcWZsK8cSk>tjfg)lq3`<|r1V2pG9EHbqOujnGP_p}v-dFt5#Y1MG|iukhJf%_Jj?=2SQh1#FYWV&2ALekRX!U4Kxf;hn>l}Z*Gb3O0p27p>3P597eI-4BuKKn>wwbhv~b$MmEsSHV$F0oW-*(O^*jaNiBSJ3MVZZs-mh12tuF=N(4+gzEN!M0-j6)zAgk^~k69MnkK02ex})k?b$-fa}{3kW>FM~&m}r6GOg6U5k5zHo&$4T*6cT<XW%P}a$IOWsp|RKz9!hkDnI84%f(H0!^g6mt@oB7Ghsg?G0*HsKzu;EB-SI5-5iPe%+DDU>F<MK~{A-w_>3B_q8toFFc+XPP?0SpyJ=AG-{9?m++7_bJsibPtLmL#$U5bUANcQ-L@K1|VU1Q>6Od{Jx@5ia25IQyKvDPL3xC!0DO#i3I8nU3LM})f&ULz>-Qo4wq;bdKu?J77+_&g#t3R&a(9s@2vcl1H6mwCnw^zmgkjw$hU&61|=^&P!56<&-k>&b<@F-HL~5J|B_wiPr(M6EE6NoNa!QXbT0=PPViTp$x9UcFU(5%>4?$c7AER=eUgF=agC~ySWQk;;8qBMazp-y6%ytfgzA?a9xTJf#Q_K(yntlVLl^PH;TwrAT{CK;3V*PLFAq?sy7sLPSRBw~eat?eTXzRazo`T<JJI%IEMBB7pllt<=Jx>Qyz8na@7XEw2eb#m+#LjEnzaV}DV&JwUg3W0zz8*bv?-|hj0#_*Vpe<|&Zs=%a!9shD@r$<EttRrv>a*tDIhG@bka867#+~t6{j_4@3xyPLwCv@k8YR|AXR0;g@|kgDg?*9)v|%uAj|tcuc|;BU_O+}s(<C`fNYNzFVuNyeKA6QruOtN{etH~^icUf-8U+^v+SA6cC)5j=o_e+V~C9=Q6x8mtvDv?#MnUw`%>SRTw%Jqn0V=ifE4$5)nOUjzjUPu6Zm~${?y8d!bH9;2Cvnv`54cyrc8~i0MaM!rCdO_Qi5vg05Tv8*${poiT=wDgUy-EmR8}!(5aAV%WXp9W`~((&xkkM`U*4~+;;j7zI$jx>m((ZZF8*r4wbT^ibzclNxo|!A07SvL3{r{@VR0Z?D#34ksPTpO}m>T*~PA3%Ax|>Dt>1If#AZ@w^GpqVVO<r%64iD;?R|P#wzJ{p{S~nauU58uL*h@hE|-Hsks@rq*kmV$M70@LtmpgCni<9^Z0B63gaK|6g||ElNoc1s+Ir_X63rd>9F7(ZX1HEs<ti1XmWrmhTNKSY$TMWp}emaL}IzPld%;BTTLg$t>rpaLMj?%?2crN4Oz)D@Nx#wkCH-Asm{P71V?9wy9j~4Mud%&uZ(o!CJT$Y2RAdv_R6;(|6jkFHPvEX1%D7Ar^fVRdDW5&aDO3uU}23KL`o02yKoId5~byxW{GdT{@eloFbo8RnuQR~VWyhrqJ41QfU*?PvetD(a{XoA^m@c45D4okSZMpfCJ1X3EV|d}3BTdZn;X?<=QcvA%ucRVP8RIzl#WA-VOmzXGWE0mv`9SwG!Y<89a?_~5hJ`3CO1mAZwZ_Rmv{22j8;B^baezCZZKRNjtvmY<=^)dlsRL5=64&-!8fUQ1n8+<^>#vr8L}uY#!NK6wI87w9~X&b8?G+Xi+fU25H@&lAY>S`txp)k83wMakL0phm!1}fg1{Cw-R&~O*Q&{)Kdu0Lq|B8h{jlplw2K87Jh4G62Lm6-@&q`b+9YSkb;mVC0STgA;Zt!hyz_<cQT+40aAHydcaX<&tj-B1`mUEmmH@6K$%tWRG~|OY>H9@DWU!7oaUpw4F0!n_2j8Ur{Y_TBm~`&3$=Xf~%?(B#D1u;rWc+E{bu94{FaMAiF43Q@Odk(wL^g6^L*x_0V<S&)c6qP85h+m@WGM*g9~8s*Z9tqc89zP&FVj74xL8mG?wm(lsxqrtcCr3$Gx8JQ!kkdj=;b&GA4;Vo|MF&Wbjmq)zkMZ^LoLoAH4e^R9JrTu+|A*Nit<R)sS<|*h-;7###Nh22@k7A%_M<#$qA^eV^fHR&S8_+C4qBWwWU>k0le3_G5=f+HQE1Ch9CocX->djHmdX0{2(x>(Db6g5HB?zvH@tcnV^S69Ukzr4rVczfecjS2*lT78B1~^3;^%DF*P|Qx?5Od5!EXU83T9qsysymiO-wBY9R$^9qLJ1t8v#WX1D8=AqKN)wuG>Pd1$kQlc2WbaN57@`BQ7>`}ud7L<uG{4T~8GDugw4p+@+l*;b>l5=w${gpxY(S|K@1{_vi*5poR$>kZ|lRXb8))<Y-0M7Vmuni2{0lxD)woLZ4T4<cz;2HZa?yd4$jjby55qZ?&y93deZ?-8O97;%R&Qw0P>A*WxFmZbEcD9^t?n)<_3Syt&tl3vlR^ekPP6}PU~@2W8#9hl4&!MaiF1XevTso{Q_i2BJBOwe^=9SE|=y5R@!NIG%p)1TFW!mb$tNZLhe6Tf^%;C|NEhjbG@hZVZsno3?^+;NK^e8OY<p24@KH69>GDsKs#t0)DH7^&%*IOQT@1grADhaXq2;$dyQQku96|FN#m*4;71#`N~DhqRa2|LUoH>{;&KhK*DjFN*FUY)RV#(YV?L6>rZ-2Do@)gLnI~(lp$s#KI2!G}`?5UdP@{#MXNIt)#@o`c2h8IP;ZZ_3y!EvyLE)XI$KZIbUEx1KePs=vzeO2vLq^0>I<sUvV@D0J|n|ZTjqp2$z5&2wcVbtpQKq{ISMno0gXKEX7L+bY>=Bl(z?t%=iKbpDlwmft06PJE*JXd*L6rpCw7w;kq_+$jtQED<o!n<Le8lkn~a5({=E*3jTQMXYs%gYDq!*3Stx7XQ70KWtUxi))K`vg~Q9UnONE1{25OljFp^vTP2?7?hDN2pLh@UsO8ewIO2o|t4G$(Tve#j#tm3?aN-w3G>#FS!j^uj$)rZ`q5)Nq+q>i#El4%6>vCw$m>XHG?G$<NX>Jrb@-t|<7aotg&7#bYkCjnp?L(ucIqlyn>w%{8f8J=MnmD+uXdy!55%ZDbyP{bowSTrshJSFCjNKOCa)gB?jVge01YB3bWf)vp;=7d1JNOd(7q}Iv=r+zmaqD2+RV@(%@bbK_&X=!4CW-9Bet<}hK%SHV@SU(6Z#HX%u`_#GvMpSk4bRl?y=w{t?^p0%vfZmL#0$Q%xY^7wP-iA!AwjIkU&WDC7jYo@sN$G=>^Ik}ayc<@mC6;XHQ(?;23_r+HB_g!Tfutfqee_^eF&Wxw$3sx@jkL|SlNI=t3&EozhaKd@ktsT*Ru3=GQeJKWJ^{Q944WYYXebEzNL=FV;CqjTgdM7e=P|Q5Tlvoc%a3mAT&?QOkIi94KJuOJ8M94DStsCRD#STdUbxG6mJQDac;j!HE92+7D>PDIYaih%@OdoC+2>qGQ2<M|F6@wJsJcv(>bC*cKqX=6f0B7B=dY*{0X9(Ju5;HiD<Sa>2-dHRVig477s3N#S&0*5Lc6)JO?ziJ5oTRcXLZcLP?~S^+Qd=+!tvbKG1$Z4)BC1prGOoD$<P^h)=Vr!Bx5y9b11&@EW6@!57Wd2@$EZH_YgaY)9huGDG|XsCDfeg>^+iV<CI}&Vk4PguN?^6~EEzz{TcNzI>SGTua;_*i7M5wtCV#=t|B+5r~sz)+Jm~p$D8&@%I<|+5#46qjrcPdxwj4{wa>ekFkr8LRGI2sm;EmU-zQ+DWn2=dCIrSRo!5qe@I%tX-KUue<AM4whZ@(x407XC#>9B9KrGN5e$<5=}~iLBs+>EZL#&AA6pVT=z(lY$lmH4@HD#O!_t3v37Pc_dWOt4(o~gGF*64MAv$*%#A)CFkQ=<@lzp?#bBX_ZFQk83@W5eX5R_G5<2zzFE}wdB48qk*geNby*Ar(W(yd-n63vH~bs)CiSsyzg)F1XINq+df+U+LP+5PQs9zLqF%LSKBYW6+Qj=L?mmahx?O+&WCyFYM3V_qVYmGKJE*a!Hds!a#;2UhTnoQq9|aHX>PQpOXA8f6#MD<^*zRS{+l3dhA&=4E>K>HyK1Lr;_`bp;_9Q3QrPmnk~a3`fnI@)7RQ`&0Rzj}^sKK7VcHX5~*`C-ojm@mtVvWuR}t#R_~l9&AT5r8YET&i2IXJfEk@ot^8(TZpGl0^}nA^M?e_n%YFpDp2@IUT@>uc)&v)qG>M$sXz{^(J4fuQ>-_+#%Sd9G`E*!Cs64M*U1PBbqsTdNl!>f0rGpuK^ij!c9!@?jj}6*zV1C~*has2(^*7E9hm~yz-ba))1oh7fF9!#!pwCF87SznqNf8t30O@(foRtgeOp=wgBiS&b*FIe3PheoRQp#o*=1jo(Z6Pb{@`wc<Y4~JkZ7N(GY2i}wP*u$(q6k_2;s39qHNQNa0lh}g@o1rmErzabpO?W`VkWlz4c5(!l-9#DvC6xh-~E^vZ-SSk_FYz@p0_{lXiv$`(>E-&u6a#u)thBI$h~>B=wt6XPTuG?wmS-Hg?lwvP7r*CJ=+Vif?~149(Jd18OwG%?XGzY%?w584>X2U;<lsO7;E7cDEs$d&QAFVkuv!qeh~(B1yxL6mT``#<Hl;%(#+{X5zFgoJx!}sAMa3cGVlLbceZ_8iNO5V;T^|E+L0fMRD%GD?drn#t^VCc~zf{-~Hf)ZpM;rv+jcb<u=lH%eOq2LbEA}Vwc*UY#C>LxM}FcAE=)udN0*?xn>=k%+xK&kQGHdW-!UvSWmHDor@d}s;uA0CA51LR_N76euy>Ne38gNwNUU4WdxPtZ8^-#zUpL)y&~u)jLy=Hs>tB!(n7bcnP6<V``eXgW@XUO6S4FI*y_!1pKy@h6psNDzp@2n8%Z%70O?NIoHMcs{69R`+Ey%|az9t;U<-@F#&@-R+SS4}#m!Dn12&h&JOP70OKGGh3$si8216FX4q?YpTa!V&+U*0|s)<ttoh66%`9M#68X1o0l<}6O(|DFRr9!Tq<t`VZ%b(o_W7-W`Wf)Fd8;mcV8zdAF>{Cud7CF1X?LL@pixlf`5Pn1uR?YK7lr!6LwOZ6xn~5eqr5QACBPH&lQ-Tq|uA!5ZA<l%pX`+Y;<@q~>b4>4?(Uc4^Dqr8_FR9dB8O()-;+x=GYXR5R^f@mqI+ZWfF&9uMOk0HJy9CsyJYiz@4qeh@aWk6cay%McD^g-c`}izQ>2xisP>!b;bR$gW@M>yg-ZK+#Lumkbzz)C|($de6;wsuH27=iN!<&|4Xj*xh%T|eG?EVwNO0MvY(|JEWn~d%g{%$32UBypQ{1l6&)wNM?PFT>)__pm>6utZjQ*-kfhWH5NnZxVm&d=Jz>T(bEjMjyVgT8dUWT2wI8_Vqc0xH%$XVXd^Y1LKj-hjDSz-S!_H&7Uu!EE`^p*|)x4=h7XZMvuI10y<y9Vf4NcDzGRZp7R^wlhxufn<xvBhTrTY+Br}iyh64;iA<g$KhIvQ2Wn48d3038|`@vOoMWd23OJp8h5YHU?O_fO;%ObC?7F<hDT<84PHB}y9-#OAA6y2fmxTdqrH9UZ{5n+aweT%iWr<!4s6ef^}q&{Y6Xko9MFTTIYc|)=B90?cc+@insiz^T6^}|=%?XUxu*(rUH&U_O6O9&h%6O4-Umb1+cD`4&%d!i?fAmHS&Nu9Mm`=0*Fq_QD87SGIHw3mGSsHo%VTJqd8{_P_tG%a)o{mzZ~+o718HG}*@K4jE_aQ9>8^Q2oBaCO&Xxr)86SB;?h?bXl4dP)rteuBASPBja+B$RC_urN9L7(H+AdA3rHkMGsocd(5vLJ>_W3K1{mPii*imt)C1klW8uhUZ?1NZ2u@>MmA+PN`zR`nB1R~EM@7`12Gd8XroLg;*dd>nh%SJmdt~o|5bfGDr|Ln!6H0M$IKDpBylJycXd*KM}CA=AIpNsZFS1z6_;Dzi(|J!>Da%8>urm88*d!2R*?=sfw^IpI?BX8)vN=xS<UG<ostC@Tue2S{|w1qi&IqP(nT~@TfstGOSfd7IMa-x4e>NkNB-^3?CgPog2((4N)E6B*K)bP&9f#ARd0bBo*#K?P7phqQF5rD|8z7+v1XcWkGGQ*T8<zs6n6Y>$}%G=z2t|VGesLd5$kncni{4%wr5kJ-R<rT9_DhHDj;pcJ=>D^9@V+6n(S}k?;6(o%kt^|%DZaUi<(Du1{&M%O0)ser{kU6dp=Bc?N136fS_x@W*G(*@LvQKMCxP>NhKNqc<aT_Vv__*);J@!yNWd{I$gp=>0P8g*?%)I5vsLd#|Dt~JujK(H)pbF`jyj;Gnm%!7<Eyou>6jZZ+fxN3tamXvegpe#6Qh&F$3ckx0<0PE&#IN@rR>Zj;_|E0K9j8$8My8OM7RXDIG3H<Q1zq5IsJu2C>I1PW&|F+MNRi0_b(tj$@ZoNZ*zNMG6)7GDB|G78KjY#lp8H4TTK0|;54_@csY2G}fAyig7$lNfa@cv2_Kd58_xou<i}+G%Swu}~cP-GXuD~@*6rCeacxT*Qt^%RKFFUSxfI>h$lk30I_OKB<7`A>St+w<8o+q)AYTM{|)x|Vp8Xl0hrJgMEMnNeOgo}_!+cJM|32Bz5?!ttdqtF*}@G|_clXY=?WJv$QCn(v$Cgup<A_r}TqdC;Uu-Ohw;~q{2Y@~!U&{FVz@CU?i_0>cNCav~Uw2M(S3f|T=%g_x>avZ`hSkE6o6*6*TFEn3A=Tz4)XL!wuIpcG<Haz}B!$G5G<{`{N9p{Hemp4!kWFWcI(+iv@Bxmyv_Xp#Q=Ri-`!nAURJrF3rL=@&F+v|aH11Jbp%}M2yHIlNF+FCI=7YAaN?zOH8qs)<r{tcbVkYisV0IZ5~kBtVSWme<lz&eMw2^c)Ur^<ySsgd1lD^Uj2L$fX)3pN=x^mpRV_cL|wK)!uW4*pOG-o`GWfC}D}*5C2}mc5s@j;oP;46O<aa`YgfkbB_PXiMn$qEj)dz3Ftiglc7mQH4+7quruzLk`SujA^9Go`skAbw(_iTxibnRGalV7VZF9Ay;pOc#<?1%;acp_$|!MQjb8U!Ae72{bH=#W#VI>tO}(U$i<rq&szf)419{dE<tQImg?K8HCmc6cNo#MY2JgrFz~dHgEXZGqVP!68a4te^%S8)XzLFp>$dNqQBKV!pUD&o`hs$XytxVgSLkYc6hr;{hiZdvg@?2s;V%#iQ0tj`smH;u#|k-C={Vj;isB_O^?!X}2-w{_U_GcVuya4?`Ia!STtA){Z0Iv<utX)LeUZcEe?g@Xk*t|*_RWd1re~^5@sZ_Vu>!y;R~i`my16xLHul*`OYRT&9#jiuQY|gLqi)pNAY)IfwTkak98#thm(C6NHll}w>)261SF*-U`FQm97LAC}lV&3U5y6?agpq*>dfvLhE3G?N_7s53Oufm2EG+v!lxB-|{;#;8tIyjD3K8q`-CDQ7(5fXelF_YWOlfudxZ0&K(7xwa{b*5Ix*H2Jr5iE7`?){buCw6jVtVrEsRVLzT5Pghx}XtdK<|~0lr3YU5xMIaVSK!l&tMK!<7C(R;6&s+#{~|jP7IB#_5O$9=dQiITWwtCrqAMTQCztN_$(e-YnE{BZSSZf$2P9GM59ss+7E2!4{coy2>`02on7-u+)_OV>vxkYjCB#BmdQXcel2Qs_SfX(L3R-w%^tT7sl!48SXpDRkcr2Uk{S8UFAl+A4K^c=_-k_^12PVQ!x)GC&4s&bvJ_5j(Fo?>xdl7uKKMK=r>5Q0@jUdeeqD~zwxs@>Yo%_i7!}7bMgi<ri5(r+E4*i=oeLLzLk#@7^q6lNq((iAUZ=^Q$zYY7bQM0f!=_u%T~ly+=R{8CUNoES6j@jiBWK-ZfS<b}{#%I1b%+3o{b*@G0d>PlS&Ohka{Evq6>^<M<&5*EZIjCCE8hTo#j*GmH)H6tM*TL?qROoo;3U@qHI2+76cD^NNfd9@nZOqKC7g!SQVH@Bpp6_@699aY3vamchXm=kW@GQ2Req2~;U8kd#FOQ8I-i07k!P~TFI#)c%o|xH3M~O+U5UzDG1$1rY(jjLqv;KhvwmPt>6C!`PvcRV1wq~x*axpm$e8prgH5@^LzOd^!xH1xOJ$QtMg4LD3)jn#ulv@4WA-P|;<2TTG%(DtmwC7ZXV7-GM+lW5;JJ(KE?hu^uM9m9-Uh1ikduaRt|6l9M%?>unaWicj|)`x>fixVH>B#lDPeo{=BCG*xD47#?`ys{wB`^V!~=>Pj*m1-`b<@%Ye0o+WjlbwVcr@+8fUgKt)wPfqe+&cgBzM3rWmY={X9~2m!93S;hvYRliYu>a0F;HT$!b<O2N<aV-p9fnD`k5Q8*OhJE|y@I!Q|o)*F!$y^L7??;D66^W5#io-cg9+=`c%uwZxFMFcJ84|R~D6hBUefpl=PRT3`YK4)=Mwlqb{G%Ib-P*X8OiO8wT;YH@4{n+~RR|`WT$*7QejPo(~s!?A_N*p{^Szq$LaYf9E2y++Es``$y?qpi!;BDvH?)ow*?o0liKL&W4Kh3Lf&2ji4ipnWAWD0oF|1yIX5&)2SS9i0VC}#Pfe|X&@^C#BB6Q{lVKHUV$O`T9^KL<{vRVyvG2T2#BpOg-`QWGL65!83F|5@-DAGcRdf1_=iG*Q@%Xp7t>epN{)-pIUg<FLCFvxJ!0On5I)DR-2+R;h^7#5R%d<=^=`@l%F`%0%=VOk#{|vB(Qb1*Sd;EF>u+mTrivR6|Cz|8=OKG8xu7R1IH=P|63*RIC!l?`26Kt{Qg-H7YCase#E2!JKm11#<EFS`cy<&}&kPA0|m@3q=APZrg=C5uJcQa2Ro|Cc(LO1=<4AT`+}*zh>`j=>0deLAS@{ed7=b=xx8XoUBsx@#WPoe9Mqw)Wwq25JSL`cS+AQwzZ;RU5nTV3T?(5X#PZmCy&1Dnp;Kg&6-(0t7{EM!7H0~-2P%-HnV^o5N=kG>z`C*`p%FJd%Sc-w6EjkWrBl&5Y;Ad4KM%!u<oqRGN7zhKTi7)-iPvmlkKRm-HB$5O7y)f>dTHUhWzuEOS+y0LDtBW?o#_sFP^e`TX7hETA_r*M1TcPeagWb4+tR2^gVb(ChI5-)0cdah`UPhQB9#q!PCg{k4|g^tqM9S6tcepMJACo4%Sv4Xb=!1KRCmCB5VkAAd$DnMOLd%tuiTbz~*yjZtJZpQ-=cd<dZ!0<o*$hFRzupLY*zc%i_~r?A6cOA4+>?*}4rOcmC*i;nKhAUJtvHdZqvncXhFQ+NeyWk>cKoyCl#l4BUf)Co<5z$N+0JI%JC(+js}#J@C`vAy8j>3=WTv^HSf^FaLtmBzJdM31hg{pHHFSHO6LOsVFD7d=zFeTJJ}Mg*vHHBf3RPZI+#dyDuT-S3@+;uF=7G_L>hE)|}3Vto*0!PWJaVxm={N%&91V85@ZJg4Us3P~^x6%hj^L0SrQy?PESv_!M*Zbe`N0_1;a`xLuFF96I}gpJD!bNT4nN{-o5s&Fe`A5j~BdLwOkbx5=l7MFThsP*01-O=3O;hoICBf4e;PO|-G+rGL_2DFZ^y(N(=i!UPOw<s*^VK$8I#)CR2iLd!Mr3h4+c3^FD*eZCiIh_U<I|Jczrueo3URR((%<b&9Bjt4*BJH@1d8{gM!p*>U5<ZxCL9D#1t$gg9;;?jRSEP9UIR%GbmbYlwH(hmrEYYXmKW!cdj9|?|Y$Kjew(!;FXFwsgnI|98wON_?$@_Qs<wQNwN!}6gwfQ(*!7&483Imv7bx7)Atnfh@VpGzdf#*%>i0KK<b8N%1~SB=<H8K2dUArv-n9CbjkmK+-gLV|+P!=V)$&SG8Or%FssHjLYqj&rLo2V53Whi2ArZV)cr*@35CPHYW}{=XV@;%z{BzN!$FLGceQ?iLYIp*-8KgQaUCP)7ZPdXffmgtP|Bv&5a2>sMSWVUHaW(j`4GIgSE-$Jwh-<0}SoO^BW*JHXqH1#Q7uBr)lAyBgpBqpd<9*{Yg?ih?0#UKNy1nS1>n9g2xKO)bz!?as5wQ0M?SNDs~1Ui}O?GaIOde)j$%-8ygXPFqy2umc^&l*`*Mu6ClB)L4^)0rGha*lZx`v%eK~i6JI|>=AQM;_MXb%~M|dN0#{CMSswx&z%*M7?|29rCHE*=ktpvU`1S97)6dl*cw!vKK2v`riGaEUFuJUu`^Q+#R=MVbRpwx3t-1Zz&TAOzqB@K24slJtU`-o0_6yyeJ!ENqN+1HK$a?bl4i2WFrw{aZ!|B17H6uN11=&dl9`ipO;7LkfYDJyWU8?+-4!nPnLC2{Xlxe^?}bgF!T8f<SNz1wz!$QJd(F4NxEa~<;tB=6U{Uy%Hi;R*t6^S7Wp6^nCjl*?5{*|z#i?=@*7W2Xb|XM6UGjk*BMKl_d)zg>n729br$Z9hxF6~|$p@h{a}4XnGLPEwFGk4kar-bFf+p8SXS4QBP9m@^HIn`m^i7`^8S8`sqpvumN^ZGBv5g$|q*GK_LU5r`t1)k~c2-6zbQ`y%{fcOdW}x?xL;<!93Ja=aLZ`(`2}f9i<C+r;*G_#K<c9~Q#7ofVXD%j!q~A(CW$@5m6y&9bxrsCeJ4p4KN*#u)x==#>u1f+Zhf#+fB3vdqGWnl`0>qX@8$}NN2+D+U+0Q6iBq^##318`M!6L8W?92gzreP>F6F2;}glUCLair8cy797gd0Qo4-)>b%@Nu}goy&5LtE@d4$-y)vC2fSVg8CE~D0eM9kcj>FKUgUl6id>#M->rG`iH~&a!f~A0^bLTum<!Z^(wle<8rGHBSBK7Deps=SjYWBV|<M#lD0leiZ4Qx+yDT;t&v+T&ieK>Zx||E&O8y9Yzd$e4YQG|e-qu-O2Lr&90@np$t-rc&*F;OFUVQa%h!rP{nKF!KW+vj(=TNM8s}1R_x1OPE)1()D*VBcK)F4X#v_e5&F83z?R))@?NXqmWCylf!0W`y{Wk06;ziYMA$cd1hi}6Yfh~kD7v?<`7$ebujnOnfb|UtYpB&HA1GHWo*I5G`5STMUCD0#gE8!sNvjsYPLIf!hH4AC-nNuMknJr|A5LvzqXC`0P<tCC68bMIq@#B=G3oX*lt3r<eoI`<gH`a`Oz~-j1b-YGNTA-4A7D!1FQ<jl`<XBMaQ<B21#W_alkR*z7AxmEr;u%F%j?!{31l=RePsgr(1=L&tT7P5~IUsY>0RW6X{D7;F7#tJG7AW-n20E6qy6j)K5i^|Kil{ajB~SNODP>A2rA$_CHsTpgEg;k?Gyy>YMFDC7xZb}~?wstDEn6Gy&vw4}F>jUHYwZ5lwo}d<pU8j4rLxC%cz3jpM=>@Gl&;PNgEwznyO*<>wriotJ`t@%7IQSO;cQ|~87v?c3hTp-{pQo{R#o-}IBC!C)cG!lgS@)ii*vcRPLX<i>w2Ag=Xo>_UXshFzREb$9OdnO-Om(y6{VJ0wywgZb3HMi>C%~)!~Bl39WKLh5AAi`Z*g6|vsYC|_G+yC8FOYgyT7T7t63f3+ih5|bSzNKaX60gJ=UWmEg*(CT+i|TN7SyZXH&*-aXRIy+ilnPUa8e^sd{X-JJ&jrXCu2Ya#@x*e6!8+mUVLuYyRCm?SRZSaw|z%b?zK{#Wh>aRQ1HYlb4b6s(w0M?majETKf3?W8<3BG-m5**j=ynx&flk`)NPhhHcX~8x4EvpcO`rVME5&>Dd$tsrLm$DgjyBOf3`$TT59w3<TsOeVBm{<(9TmG}G&!tTv#Ch{y*31|p0lg9V#rkTh&K#~ia>y4JI8Y(uWfXDwtP3<QMH<TsZgh=PeErR0Hp+<=c`gXCRtvSLUg??ClZ=$E$t7KJ$~f7ADD?#_ML<+^Xvm*4oFK5yol<9g{>H|l-NTB&{ogtELTJ7!+LxXK)6_l`~tZxp$8J5g!x&RCOm)dV}1_V>H&Or0;L8F$WEaY)uSslUcl#jY+=-obgz`g_Ob`rN3#X{<RO8ppj7D@D?{mxpZE>KX$!GgFW6vFX@6JIyby_RFuDuQ&UgHRm4b@zrtw50B9UO0T#MomL(mGRQW6li;=|weRb<UF=x5<eYKqwoR#|I)1tu_V4hDW-9o<>e?!=Mj1*58@J2Nl;6f$mzFiVGv}-ywOwyepotyZ=ibG$0mAiMn=^m+i>E!SpPKrTi@`Z{`R)3@S96OkuNKfHEg)(eFPIj3h%jl%@L`_~1{;>$P<0q=bUdI107S4D0V4%J_q(TdQ!!lh3ukV>QJDJ-1`Hh0xSZNlwtM^C-vVDyA!^7lA<;<jZ~s>GTvzvjAt1zx=iuSMfuyAMy_e3iTk{|8b5;t5V@<PhHa86<E=ouPTFf8;LsOW_Uwp24obk46n_$cQeOW8n0zRMTqcgrr%F6a_t8F!z0}7;l_SJ$0Q^>LuPo3#N=86Ep#L^+cg0LzGm+h)MIH<7Hu^Tsh&N<BTj$;-oEtp7Z-q>TfCKMEuP!*x%@;FX*aV!**2Z~~XC(RgV9G&P>Io3o$x60*?!aR=XBt%6LE618F8#bVjm{J@lq5eh*Q754_Wmc9@g;FAg@T7{eDF!7UV@@jVqTxaY&FxwHZ?peYZj6~Z?nq}9NYp13u%9iaro8hDt0CJ(=#uFN8&~Mi8F)D0F!=b8y1=WHVNgI*sUjdqKp?Y#!R8|aNUKXS&q`g)1gtP5l7tdgl~wsfDIY4Silp?URO(?;REb0~WNNoGyZkd;lr~r(B|snvFt8v21j)e$K~zxzKtctg0eFa_6%svQ`K+BassBTE$zCf4Mp|g;Gk>fzGnxHX>zG?y-&BrZ@_KJ-?1G_@(1_zmXO00)mrKbrMiUbd2r-ge^QVus%(Z7`1VI^hzB=^*b~ItgS|DnQ_LGy;VGfD|2j&5VkP5HE{_+!rJ)xky#yBv@DlBuSlL?5#sfs>pV$%97Bw3zmW!6ZC%0w4m=DinIRUuQ9=n)Aqi98}83IanA6oSly%p;YEtQCb!LRE<5qyO!zCu*fDZI}HU+pTE2;Y+I;NJ=<zY`w=#-xTM#?9<HO`LwCWG>>wuv{oBFD?*U~<3Io)8j^@3B8f<#hH)VK0S+pY3g`ytp6n-qVKb`qGD)Y2iG`ddT4{N}g#dTM?cZu2gZh4NibqY{Sm=A1fCvHzhzy&u%1J67`RK3qA!5q0Ax|9~kvm~=Bl$Vq4_~IEd7rC!(L7KgwZp8fx}*)CnUv}rIk!RJBqs_d9XpqlFmQ+7Mpa0p*CTG+_^Ho<ohMFBweas+f$nxib43+A0Jp*j_~c+AfSW;iEV$Z{*Ho9z;5eobBjP1uZu|q^pIMOg)OSf*4DoWkZ5#%y$dRYG#v{_jf^^w@i<6#F^7PD{`s;XeM<;UlB*5@1@f&D;H*h2T9rtaJ_91eRBlRCe5*<JZoZ^ml*l%2wW5?OkPs(}x2_@CJFGd4Edj&;XmhJ^7itLE%P{Xfhbsd$>B)8B{vcMK4EtA1ik!zZtHZX^{!lJ3?lKq-2EOA2_g(M;uFmSF-okvxX{=C_wJlQK-KO@u-d3w#i`K@3$rl6b7iL}9VSBN#>PzhIhS4cIQ9vRzHp#XU=Xc1lFa$M8TL@Cv7ZRzMi@j>>^S&_+<@z(hA#<LWTbn}HNBSaRUhTiNHukrO+)`CV%OeIYQIf-Ioya2C|#1=C5vCu_jeRkHrxz-uXQm(zo$GcL%-ulI^_I?#yPm?`nfypop(ZYo|2vHjzZj5?{%qLq1GR=^znt(M2jNA&mw|@EK|E`s`DVmbR-GMosEwq$9&U95r=9HDWB2;Ps)AC+`V;_IG$)gdF(*Oo=!xtz8!YlJ<tb7zAFnR*ONG$+AXLa7hsS!)AD6I{fGQ@0(#y#4U@XSMcp!^r5dW8FuiCv_!Svjn8Cwf=WUsE#|MLbN7<h@tx&)KcHA#oCjLp)<CZG>tvL7k3c5vq<JP<nktqn_;HFy&iLI+nGe8}5@w#Ng;mEgeF>6=$u6qnI^i*)iUr5}7dgAq?Ab@sIi(-EUEn|LX%?xCY`7e2Kh~1$^mYhd2^?7jSm$1;MZ2H1}EJkzukDOG4FSqWM|lx;IA-`EFV)+ufv)J+Qwt_VaVL^m{9}?7{&4$k3@;JB3D;AVjIGzlYtPw{F?#gd*~v&r$sk6=BXNsAB`yq;wj7W7G)7{wSi%;@^&58e<G+)k9!yhAPiAs8^@<Bpxud?+{bwr=HV9yFC0>3&?6UpS~Uy>Zl^0{Vx|2mpw&g%{{S&EA7xMNMIy(Otu$+X|@8e&M7e*%I(&VPWIwSI?VsLA!_TR2b?ZWWD7cSgtRISFim^u_eRVX-G0a1v-3`;mXi3HuN+c7ZavW6JrruF<iB5Px{q_+6E1W|@h=7`ndKiY{IMY)Q7b5=rSwvK+wX)N!XO0{QSFZx7?j!3dtSQ0xle`l8DwjJW>MG;u;n5|#kA+&AP>5stZDv*w@1N$mG^_}xz&?a4jCk`geap&c?Iygcd5BCS4f&ayIYSX<TSM6K?M+t$liW7yd)qCxGPak-$emI4tQgc^h_Qg?#W4&*?{e*`BG7{JpXpvb`b>ghE{Cqy$0ug`2l3vCqLCX>ctt~(UV)G=QlV(=F@3<R)@e*4Hrolma3#Q&ytqu`R^WuB){=b3?IAW9kYp2_3CBP5yN-IkD^<XZ^^TU=-2gVfcHIb-!tD3Y14sT?7B~~)7u}0)3D+xDZEH7KakdeuHwV`PT#slyhdH9XC0QDPe!Wk4y_*scZD+sB~aP=GU!bKInNg(2>RVR;~x7f^PsjM^s8=I-{QoS1ck1Nu8_^(U3`lLXxG*0K_UKCn9<T&+~5dX;1&V2R6O)SSDHqlppFzO$fhWkm%NrIm<%#nIbM7DLOi<Gn%(pkWvwROV@8R8t2xn)JW)x;#PD9)6RuQFB`?mk^o(1!y@RV1A)R1w!OEEzu$SGCuC;_DY#Y(VGdBL%-1lT?0b^bK)Kv+wid1owpb{%yCwzLbeZ%OF$`BZ|hamSYOU1GV=XrU5OjiaC<z!_>H+Co`risOY5?AU`{)zR}$uH<FMRl_23&E>hc$0mr(?PAOP~!KoFF_6wkn6tZ7A0U_5Pm_UhI~DRlsZIU;-*$(0B&{4^vbt_{-?)(_bu=Ogn<W!SRv}|(kF_yXYe1;v8vOA#TZk5j5DK_)H|TUba1;6NXH%Q&d`@Rrh%)o58|O*yuim3(Rie6nKI4b&vgxxu1i18VM|IJxWdT9R*z;s%e+^Cm%kLurET-wV5+G{9`~t(G@(>po6gA2+MUmuhCu{lX1kNUv$_Qd{?ROMDQ3*`yH&hS7<}C8m9KtYIaHEi)1U<d4b(jHXb)XpTipIXLJT>gl^$8ml74eU_+>FH`hw$oo-{?-?n1F|2OgAs#Y8V`3N4F9AHJq7M%-tL`fZ;066Gow27X~5R&t81I>VBg%w||PoyaVSxMY~)vHx>`ep&A#dKj&e%L^GPcu`cmRV0)5`v!0uBn;$Xc&6sY$V!tUzDsbNbyxz&?Qlf|JG$b=gO_s<@#U1E*ALaV>t(lCvv|(+RmyHFB`*75pe}>TKur|>BZL*q=DzcBhtF0~+lDZ*geOAI2uWr1K5dH|r{1wC5;%Ym#z_tRD-^Zjv!EjfLWDcVB+{+01tPF4Q}Xfj4NX#jE(snl^%kC{#Nt)Oi0S(#u7iv2&+Ko?uzDinDrW~09`w2kMG234XyxYDfm6SjxUs(KRSeBs(YXVSu>D^6OR@WB!zv@JxInZ~I8~lB_3{eX;#d|n>j0>x&~xOess{-^Do9qL7?=ARM>COCWms%mIK}~g=h-je0T*!eNW&f2u)c6;)p?Wg9=9b8z8Xx}`|YBYLY;s%4gz?w8US=$$vD#2u=fFfE;IUZ8fb5-sjy3ZxXGgbHsMN)^yXr`-3a8)8cC4s<=NbJGeT%Z8E;6huQ_aoHgr%Y{(cYvG~se`<4_@2Yx`z{@jAD+n8NlJv84y`QOWo2=72DXhnYV$`$L2a{hFSQY090jTb0OP<%swD6%mX?T<HixAw;CVXv+E)F0bcaEjw4K@?3bi2Y{YcLt@koF*Jr*Ss83-rtrHfol?zu>If9nK*VH_SSq9!l}yVLC-vjvrv*qx;PQ-8DlAq6_c4u_s}g4hR3fbphGh9StZGTZ>12UhZaX56qgDVF>kxK|={S`%NM&CHD@f%S-V>y9t9Xk*DiFR50jVN1QswrNDs38ZORAALn4_d35=*KrWt&<d{Rst}4n%v?RATB}&V(OggC3pl#!70Lo8Wd-kz932=^;FEV@qSeGLnrQh8I@lZ(QW(`wfcrMYjDOY4)G;8CKqu1da_+25qYw2i2%A5g81rz7&*GSow|$ps3TH?`iD`w42nPk!7ecgj7xi@qsZ&USV;8j$hlN;UCgHF_$FwgW#RH;X)whO3)+uYhSFc30=eB42_m@aD^%$SrM9&mK@`C-zLB*wXXBnUKd{?C$hSfpEb3WZ@Aix-G2boUb%Dd>vHz+DGU=z92(lq;@Y<*a>1-}*&yJbnenCr^h}e78#%P8f5D8Qgg)bm9cX8D7C^|onOo0kFD7zrK;TyNEzvWa^nWXX6i6THq>)3C3>fu|3dD_h|KRj(zc(R~{!lt-NA@FAl6*mH&WMq&wIzr@&}Q(z?7K#52j<dv<xP)~x}W<63k9vg*jD8Wa6Y52O1g@4ya1(1Xo_497?l4aWvf=^VGFT|s5e6{gk{82qdl#LmykwRBglMnU3XV5$)y)duAwGo83qz`UFM+}8wCK|bD&lM!8Rl#19x4Za4n)04nK`Yx<ID8r&X--#X56Yt~r(zEeEbtPe(*Fw&w$6#)yQ}tsR8>)a0)bY3<Nb09vK(crga9U{Tu<E1?1A1;~m{^nfgbjy70*7HEMW`4iy)cxuwuog?3eI!5I})cs8GROwaHkX1S+KU}=i|EsW?Qi)Eo&q^+4nn3a3QkE>lbWrl9a6>{HHj*KHJuW|$R~0VtdZaG*2y&l0m&a{by;ql6&Qd#z^`RVu2;$f>z}ZBkPas%nn>Ze1=H$VP1(lu*M&eV-f9wW?+hyetVt6AZfu(pWy{{P~$XR7W_<y?pdvhgRo<2X?5&Ct8UVzM-{2JUi!@voOg4NDRvuDS$?h_{sw)4~g6}ix;QXQcPtB#IvjH+Z_hf$<0mX@BgHrNM>*jFBrHyROsTk#vx5cl0ld1Y!RSO;hicOCqo2QL)0xT`Gr5^vvHvsB~uS^Q%66w=Rs+j+eQR;?5^;mxF@C@uI2Q#hO!kInQ;JLi!kQuju@1I#J1Tr#mAHaMY5m5#Sid2-AdVHN={1M$d8?D$M52y+O?$io?70JB!H)rx(D-iO|r9TwDsdiX)P*)tPXgR6LC+3*$ucR(W;Co}uC-uqk0+YdugZ4D@jOpH=NYZJe)gJcSyNV+=T9yY6`Qc*R4$J@~a^rAREzt!U_XWs(+1L37Tt38teIlmEoHnnajit+LfqWEq5wF6;8DsJE>1HBLayT?<}NS?<~(~I##GLS%ge>FoBh_AzB-H$oYs&}z!Uu-Khks|jJE;o>@fo62x^S|+@ngkpjqni;Pege2jjpgjwU@AZEe(R7!%D>BBg&z>-0Kci{NOVoEo9>>mNO(%E@KU^bf%TdAIGDi7Lrbs3aXOtuW4EEE?6!F7lY3{g5w}|Do*!c8L~r7?m3?itA~bO$_Icrc#LcLgAp8ISm!AgsXrmHED<DIXPX1n7@_|*j#9UJbpr|k0x+tBH%kc+|8&UEcpCD(XqS+mFh6GpyFy<ZM*rPKhfT$ZK!O_;XMx!VK%?_z|MRF{pPe+hJuaqiKX6)fo8MfuAewA1S&_y?sGQfakWVJXeDJ<uoZS*1k*TCV~gv`MvLiPZq=48#6pSTRU=q|`x0m{k%cLOQtKk?HPMhMpR#;W0{YK#bs^n8(Yx&Z8U9NQ?HsEQ93N*#SD<)FGpW)EvIs3+Y8E7_|PG8~-LUPX~Jw|Xoe&ltyuu0&G}5R#*KE>Qq?v{A1Gv?3T0>aM|%tev%Nz)U1oHzko{oA=rY^EL)m^9J1P21wjAZ3eGBO`)NzRh!l@=g({;{H32%R24RMGXOUP6EXVNvg`*ii%6%<Y1G%&=%RwwqJ}!NY{48au<R=F<s<`%ni6Q8LO7n-BgGY}5Lu?G^eBeHL1-IBo51@p>2znH)7mV=fa;}FMH;!;eSdkt1H!y8ArgUE`~3<a6_h5~(NW{gU72H#^O8Ve<|VL{i6bN7(ZD#pLKgjGODbZ!^aWWmMwsDe;Z2p9qf(<l0sB6hmm0$QcskeF978cc*4j4mA`L`E=(5KC0=_H~4ax;HX-Z6)3ZM`}tk_7U6u|F49T762BHzil4{9V>pN$8C32pd+ruwxZqF_a<q;IKnQH=lMpyW1@=17^V7)>`xbSEnGgpWVji=26s_0>+Pfe;jPRT*ztq^cNB{d=X52}D}f5a|@cA$}kRG%)5?5J>an12=IlN=a0D2*=Uj1tMw_X>ic#*n<kQ)~bUS2O0w#_M1W;Y}63+j0lkCnknVozKn(t0B~<LQ=qRB^XhVT-l}$Zfj>P*qeb?YSt8;g9q1zD%m79MkOIk;C4Z%^3b>pYYhI3|6`>PVMZ$C{!p!n3ZG4b~U<d7=911S-(}pCp3A}P}k&O*-e-5WX7y$I&ErKg%gcQQtPaby~r<BlN(-#FODQZ3-2Yk2ra@~UTojRpv^)3maAIi8q035c_Xk0#*21J>Fn0?Ty0W8U=NclAHFQsZI2q$(=o#I;XCR$?{UjlIoL6#?hk&d)bQ0|;kPBOYeX&Q4_$Q}OLavl;(cB5@*@YXtzyN_{fkB`2P3&rQ`4YhLk8F?IZe|5)mrPc|3ej0~C5Z1CnB3U)NmfAn0y9s3FAZr<r1Ej2ZW4`dE%+1*+C5DvpfUKB@1aTz>!9za&i^hP!0elgmNAE<ykDcm=erxxp%?oL~eQX=<s{X!K$U(1P%v;%ksgMH6_#hwX)NMs@z_;Tyaf%IuNpF}u1M%j}JbX?}Y9jmTGX!$bP(i}4a0?6wJM-m`)imI}QwJ<eYeVBsJx=wyxO-BmucsSfVljCfpyW|;z;1J7tWrwPtKWefrz2kGEPV=15;y`G?j>N>EAa?;d}B+YX4n$XSYf+@TYsg^nV4gzZBb1wi^V5bRB%1?6jU5*0;7tm2*3tYVFgfNm{3TGMEC`Yz|^uZAZ~+!vO9dfTXqXr-{t{gjZ24Ukb4R+LFVOMyzyOpd>x|7gpyPQc|FtS`j|&3P?e;L)LVCowfMIhYR}OHs!xb%J6b!G*Q4tpWX4lPGt^tN3kLQs2P#*`PXIz-;ulhnLa7xi5~w5_0Ze-|nP0fsNQ6)_jG6?UNG63NimR|QJ&(LEuph{;64dHL8K94l466%fs9r(f4Kr4~8{LxGX?}3r7LwPg!B_q3pWZevkqT)6xyIGr*~W^~#x!6f+GTs>I%GJ<d>vSvOW`_EK){9?X4+Bl3vrMEnllsw%s(JAsX98aiV4aF%ucDY6c!ke+sp7416CB$t>TO_%j}3dR~I_w$Z4*CmR$p+0bkpeqM&p;Sy=9E<d4sM%km1f6>Rd{A)K?ui;De@Yuywr)HzRFFhW#7@$Bl!yUrA7Y!>;}TI95xDO(6nws0EC(`2A+gs;WIfmF2RM)loY2iI4^tM0MEURTc$aLNo&OpYK+xjw>cX@Sa~ZxDNN4{$_aA^cPOgx`WQAX?3lgq(>4U>Hr++r!(H4~`18hE0jjW}5oPHK^bSe~4p*!naNr8JQd2uxU-|>YXh9W$Vy^|5(}vp-uqp0$)L*WQ>4^CiU!Zj4JSHX#&u9u=|`PpT6*#64@CSesf)DnO=Ym6q96%WOV{exB@*!|6a7bIw1d$_w<7m9zD#y%t77yy?VOGiP!ATo9?wtwF1gWLHk(W-9e|hhvgZ=dplI9^xMnj!6WgpIcV@BY%`Ci9*DDHOi{2TDvMQ?eqB^wC8Y#=&Wu%lrtHC>b@S7PWyO74y~E0=qXi;%V)8R?Rf3P#rSV~4sc5yz`OeT7gNshnxx<gQO4w5sWkkGh+U#5TLD+A$^O`~3>_hAzEWVXUzpzM)YRxjU@l5aqfyg_hOiiiQ<=E*K#rFrDl=`4U=}9A=i+ht#{-FE8#-+vjv?TsQFd*u(m#Buyc&U*`ZNr-r+&|r$9z+Cw_V5j-GpWE`y>D-?Cl~bQ1(IfgDptndW$z02-|hM0_$KY@D330k@r}e61qTveIpeI{pyFH|`0z=udl5lCp(m0A@w&uz0@-^A8IxpcTs(w2iVqz~%$-2_?|53F!T3{2^?KPeYYP)%_J4_F6$HRd+z4wV+7&FHlaXgVHExTm*2m7OMrqV)bw<u67z^!omamzO64Stn3ph2Np<y3Q@tQb?SR5OV^^-h~wuocs6Ef#ajtS^lCDTMEo;gtAh!|7Bc1F{mD~>Xc>H#Qta0jGmLey750&YhO*BZR&qG_F`#RcV%6=p=smXNDRxy+d>fGMG^2b>h;Cv0d3unO~Jj7h@~vZ^JFVq*1`%RyWhY*5T%dzVPn07i53$rb5c9~?8Nq;C#9ykcPF3gecHOGVfZXd{#61e9KrU+sMi2Dv)Q1Ew`Fs4J-G)YWtE>@KAH!8(EaTSvQr(UQH>e?-FlpbL-D(>bhzvfm9Y^|yMqnO@PJe(ByXbA@~{OU{Wb$UDW3t~HM2KPpO?;K-l{RQI7W5ZaXXwhijv&EUNeSd3=$8Hmf&X@M8dRX8_khg!f=g$xEfu|>-DuT-^}VfpbVJrlpL8IuQ=Tx7qf9=X4oFrO?l@%!B-5uDo|UbrD5#8-0<b!OJ{1E{8CmaSF^4)Q~=i;^78dQcDBgez$tT2o`C-bJi71e1bvvfw5*FQk_bnw#)HgKan47)EUf*2(Tca{+{;s=&xMem(TiNc$v75(&#Vaq>Ux0<~{kXRttiONJ5_AAGzb$j#9u?j_Zr>@LV;NG|i3n7phXCA6`>8EjAln4)*@>s?w`<1<a+NkRVg^WGGshRY{_;$}YLad>{N4s*@fM|JdIthDv7rq2n=J~xBNu4V6T-FJRtzpI}OK^FTtRnyNY2m66U4_uQ9^jExf;d+iZ5JWal$PN2FO%OQB$>Dunb9OLgnLEm9>Lf9|GHrmnX`adf52!&ke85fUK(k+k3NVV@8$6M&qu`Ssc;d82MO&on<Edj(6So^viFuLUk(2{BB^AKi70-W^)i#J}D4I8SsDX_6yXl(7>A#vn;6p!5vg2v<slv}kT>c_L+#3Gg`m269gTc7BZpTdTG%QXmlZ)_Y0dCJYOo>@%hN7f9(n^?Fb7lMda$x`?_E6x1p-$XEDWqQ~v1Sev_{;N@u}87*BZi|>=?O8HtSgjrpqv(aYUuY354QD&j0=&xeptbZ3}@DtcH>4i^cqA+XSi;^9Ja2Mk)yUESPtP_dU3@EP<#ldl}(3TmSlzbRU80@eAFApv3D5kg~v;^I?i31Z+Aun0&Cj9*+^3eNfW(`t1J1eSwRIg%CDV`lj(i1M2G(VFBRNe{8(^QQk<T8@vF}&HiNfT9#>PV(*hTTkKc8`Rn7ulGpT1OUHVOY_aqK#nhg96`@Zz?Yqg)TE{C{=<=WsR7UDa=@mt#l>7u2I_PDLRhU+03AWPu~d>*FF55$qn6&F)R!^q+d>0QVXrKSqDm-`K&b@E{Z8Z8Va%JPnKqf^&rvfTuD{Q{ahDKX;@)#v7!Z>N@~lCvXC$)p7}i87w%3&%{`o?C_Y+9U@ov9OXX`!F-b(o|kN*gl~-G^5t)R&C+>7)ahAGMHKvq9yC?*Ep{H{ugJo@3XR8@mFsxC8%(50l;F;ric8)PP670N~zkJ&Lxh$Z;XzAhm92z66LEMTpd@udvY|yE-oT(Hla)Q>+bg_VmhQxL_&+Vu!H$$61)}+L+|`TS1re8@LK$oLw6jr&7mGP@q&vROvm~#>@$lm=%~%bWY-5gnBZPa3fh_<kn<iMkyg9Loc@s~FK3Q9-A5tI#DK+*IXxj0@@OdrzdTJNW`A<38`LnUNnlGOdq!$fFfM9sHxR**m-c!;n(rINb;5{0d8<~<^$F{{DAqGWp^;;fx?NwnP{GHM93nmhMj%ArX*shLp9W4SVth=Web)3)FUG!adi~15(K#j)J{Mg?gK-t{RiM~|OAe2)pRYL2w~)(f6(i+H-x%VQ>1tEG;sW0`MU7I-&hmBD{icNsol0`BI?zQdOJ>l<Mah6aNhy1K*CNDIZmtmWZnGvpF9Gs1p&H^_<;I2N6r&VG-JCC<XQo6MgqM;bMV}985q=>Bjqt>Q@=xKkbTyXag&arwSotRh!%a8WN5$F&m;}mkOoz=gpsg74B;{SR7K^$C$P1c|fyspS>Z?`u?Cb*S?AA<`336lSYp~l4JcvQJz&2wJ%7NdX<v{i7CivJ0{$!gAa;?B%6osL|JoQ_{_HRp_)Gcn09Je7wM6IwwZuU1%&P^z5oXYXxPI_s1h_)ADAF1WK7-FL-@N4N7{?kjyYMKc+3!0iFIcH+i`OhfoT0Oyh=d^x1i;jMc3^e3kb`mZq0@2h%h!TB#!NDWvgSa7DxR-jIsMK$9x4}o?gN1o+3Dp+L`5l}lcc0#1>3gkJHOsfNMs`-a#E(O`QSAodQmIFhmEbtP&nB>vMiDl)IbyG$vMm}02eExN%b8X?s;x{Si<HE@YdUzL5>4KcW6t$BX)nF(M8$pmG~oat`3M30f-16oCG-Wlvgo)r3$@HNBWq-XL)3mF)nYgnk$d3__cGBbQgUPgG_c30p5V_Qh8CG2>z;KJMxlx~{=)7n$~qLM2ZJ}k(-aeH!Wt#^)uMFKV(UjFD%gr{M;%DC9_Ap$0LSjjd>_Isa6C|nD6wS-8zhnI5@C<k;eO%_CC?Xv=bASe0j$uM&RbxeOFJFk2t~Npo6H$a_GY=imBb+S>uo9D3sm4A2d9F;k$5|hoz`Hvk%z7KmF5l3=K^5B)6!atYYvHb4B7yR%26_vRp&;sq`Y5Kqk3`~Ey(NX`Od-rR)fzceec!>IvwZI%jv<Rg(tlai4b0~AH&9H+JM+cdexDyJ*sK5hHyuX7aT)jkId#SmASaM_p+0U@ms}IUqY>bw4Vh6XNF%AHFFd~S*<+Dbn;=)A%jWF<0f|vi(h?uBJ>3YEPI6p(b|ajFqW7oS>f284p`eO5n7k!E)%tpKbf@1TYr_0>>2?hyIu_;TD%)pL)nZ@1Z0$9WjOU*`6>b*c#6H?@sVyq16c9Vk_aR$;{d;6dED<Y23fBjb#qz$BHDXm5W`aTGIuv;{H3&?EX>B`{+R2VG77x}Q*KzQbZ1@y(5eJyW2EbSuh;_S4Xhq5SWad_ES#?36**7t6sGPRud`r=bFo<6lvWW5t4lDzC1}W}LAr1;fQVN;FdG3#Mg8rAS@|*nwyb2oR9YsLFhJmZB?HT|J!g9{>I<Y^tB=N^bpn!-abY^skHb0<pb;%bW0lM7CH=$A9gFHAk30a_Ik2KE6}u+}r5~wR4O_BynVV+#lGVj!`k}c75d*Fr`Fixpl(f5+Xa(e5#XWb##EJrE#J`AK!=dI&p0zsIBl;gO#GoPdO%-8rr?cz%Q!X?x3TOAa^|-lT-!>J2_~)R^ns$ebI}}dD>gtp|R~1Cngqpkb$lRDKnbVzQ20qecJIw}~nxfJHfKy4g5Im-yHU;~`+-rA?Bxg;p6HDTM#o5<90fl<f8eP*!DhP{R>tSaljdG^C^mWmMRl}{^1K$1qjZV)IAB)XJ2rp_pzn2fzrMX0*vYjx96|~a;#Bhlc*sG3JT$=YaU;j-|(cXk&ZoqR?1&3)|`9?bEvXoiOk-*TUwO-y(XhXH&rymRtsOFFxvr_Dn=tNW6md{IxRi%dph2f}2dz4r6xbZPH)yv;J_P2Te3X+vJ&8(ke1YUw0^HcYHiYd~*7L|8p#|`sQovmSk?&hG95oyA%Zf;XlDT6d9k=xRmNG<rO7si!4Y^IA_dj&UA19-}teC2oVv<wJ`d|=B3e9GNGqLecP>kd~$X2Y%4;pDdmEcl!~-5U%1HR|Wdsl<a;wv7o@m?Wh=7xxxTxsn%}TFBxa9+5a+#X2@u(@>0f8}!&DaR<>V7R+t2SafYSv=j53vWJ6Div9l~+Oj2tHD8KG5374Y#X=o(kg_IOGl<e5n@a&Di-0JJ4EPbTsptpqpC}LY$FZ)<U4hAjAEt(N6J>5rbgzrYavr$YbI97dn+w)o_`4AkFc%Pn_1<#QXzvdmcHu<c)N<IH2&$KGPh-WP3rymL$${SCr~EV+Te$k!DlJ+V#qy3IX*jd3w}?-7MC*hH41MHvxS_ES=TrP0w%1KtdkxL5w-=Qe_6(AFEu?l9`5)D8aLP;iLn4bEq|TWpsw3+ww6!5Iz0kb&@A8B(G#@^Ovj|iL(9R;e`JIMu5Gdf!D;hD6WZQ97d+m7(@l(fo(lh3VaNPLb?t8$*VXBDgpLRaPL<)9S>9W~Er)as6V_bZmy{iv96bUj-V$JmBmGxL#2B}=I%Xz11w#LqbR!Q(Sa4``BXY1uEFzntI+$vk@|K`C7`)tLY)ou&a#7egW+~C;+RFL+e&K9Py)~g(@y>G6n^|;Ch{q!&sdAEToDzEWL&l@tsW`e#QZlyVZakxG_0@EC&UdoAAPFb<2)j4%uqs=IAq#&6?2k3A7XLR_Jb8WFkLqsyXu-daXOTh15Se&s7n#vY?QDlpLSAs5Xh>EAha%bte2F7z!GU}%;N<B*ROhrlRD?#e{h(ss5KZ-qg;a_JN<~2Z|&hqtLXAH$a0w6XR73;<P3Ok_RMSU0fH?nKFB8Hy_MnwUtUnyH8;Q@*SPAUNebKZ%P!DfL3GSaSKw-$$%k>+dyfqmScW7WLb`j%HVFa&ndR+%1GGMQXr0<utjxu451hhj<=wYSvc;^x6dt1p@k$Y~j*gjj^#O#NB)VLH30W~BCF0f^9dJ&iJo+b$7MS-vOB-Q_*&@tjeX@>v}OX^?PPLL&5Hku2O_Zj$aWda=+zel)c52Aro27@ty!`;b{PBMArmM3E^-!t09U(4?Y>vEEp}Gs>4d9`G?D>sEfA$YMF;Ef3ts<zg&|>AEn)*`x2aY_T`T#!X5dG5iM}%AgZQ03>LeX#f^SNCHq^Huf99#ucRukoW=S>4=B|s_OX)Z*YgYUg8P3JQgB+iFVpgYaMag(z;zc;ge*{k8}XDZklQU-ORSdU2jdIpWqxKGuOi#2S6Zuj2-Ce{7e;F&iBa4RR6#$dH0~KFE4lAY0Pv$0k`$58M9JOjq#K+gb~z;q_!IE6QED<$wKiwP?t?ddA3)fM~`8*mJ0%DpqqE!08c=!<h!CWgw;4uPr{-b&NHUc2xRD-Jz5JTAhtjjHI=}xU?87ZF5sj*6m_@SO97QJHl!^)BB_2u=a~7s;YDa}t~^J8nxiP#?i)7qT0j3FTjr7lcu8W1p#%ZZ^Wl5^1>TvOz>FV^Z{Di}6K4$KV=MjQDd+V%KMl@$5RFsSLs59(r6M$00SeTFBtIZ)YB~TW0ALC5AW6m%WRb{*)<XLCdCRt&s`_EqhwA!&>&@w@Lk8-lX59G#nNmtAr6k@In*2wr5QxeW0Sy8&0!9MvNrA*>f&ko%<{hz<_ZQWfelN53>*BYDvg}gF1NvBGP*j-2svS<-{;A)#cdv8*n_Yckl`uTlVxBd-|5+O%e>VDNdXRX0XfosJT-V0IWzuThzN*apx6kfAQ-5<eWHbsX>26YGfjE_i00KOq#<a|H`@ZXT@7|g>rDj6Pd^Vs@m8-$cbbDqpb!4c>+OuST-t0{06ZT9<%<Gw`s4y?drz}0YF;B65K4a&`gbmSlb=)4PF4bz~&F}2q`0MStI<>xf=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gUnP*|qPjK}79LDmR`bK-*4iuE?&jlcsUadyyr?EV5@++lWOy=`&*r))BsSJ%U3fl~N=jxjn8!40P1Cto^O^DQZ3BBKRKZ)NEh%7u#jzxqvd%<xN|;AVL&{+*qJD2OCaPjH^?q#sRCmPB+}6+jlfQFo%S``g$Lq{nlM!MQH6|mu=W<y{t&vV8P(|kQP_(_=S3muG@4i27{)(O5n#b+Fwaz^LZ(CWNVdw0otD4>CQ>!wcZY4eDlT&9~XfmD*1d0q!x72Rjnf=YU>%Q39ezvwpe%5Zp??;Pf9<TqVHcr-ky;$h{?u<2kpF)U*4dnytBlYzc(oGAJ=y<N`qPl=Km&-$mh$wEviB~l_8|UXuy7<}H{T<J{?I&Jq>d*Qun*7p2*o=(l0^+~4c8uGPxhX-L8F;JJ>`N3Li3$Uwe-H0V4sc+Z6<T~RRo29{sWc$YE}mCdn9BlDY&f0^R8_pTU(9cl5C@P2#)4pNI+cWnd2iDe>Z<u=r<5`>pbW<|0l{<0b)J}EGdl1jaq+MCt-Wz^_z5Knt7E}&$S7-$y%L7!!dyTm(fuaHZW~hUS|WuM0v`?(t58aXkmyoKp-i0=rI=D8O!b&e#-@A75Hb_kiTID(Sf6Brc~kL`E_s&g!|Tj%jhVHbbIJq@A)%5I(E%nbg@ObBi|c;F(+3E3M{7$+=8zo8u^bZcIGW1?hYDWb)|B)Am^W4Ca&U+wXdg1R<iTJtF^AjQtoYr_xcu8MVsev8RYujZt_q7(Oa_}DcY1I3BmM_dII#9Q`&+|pDeT+pWw$CP>V}0)HSzvc%j{(7^}O5mJ5EsrK}(nQm1dg7lf}2~ukUf*y80gTJIV%##F3CPoC+hO>NLw{Hf+4^OWeK`Ic#8aRT!?C1~XeTRoUMvw*N$bZ5KQ!Y+#yVqp2?Iy|rIId%w9th@>@$!jiBqctO2j>Sp6>V&}3~nd|C3w>c}@?bhGkFhA1A;_`GV4trf}w~Z6^nm20xVaWj-Qce+EFkLoFdJxCDxU7o%+h)`5-cHrc4k<wdeJ(7C%LAgQE<SU4&35v!ck}W6bpHJLyMP4}MRjeeDpUXBr_Ec_n>Ec`?W^EnVH6ifx-?TS)j)JYa)D~7sL;4L5j-XjNJ1hy0x${S6G4JW02K|+6+z?DM0mg`fZ}l2AQjO-fguCYh)@9$HKc%CBo|nP!-K?P`fxmWkccW9A{!Nys-1FM^WA=L%<ga1RW+8{xwpENbm)NeECn_1mK|>HtLJLAZN!jndW*`sR4OADpT76n)Hz{mj?XFAod`6vHl1dA;)KUfY-P+t_zg)(QkhGGUP$i^9vRsYZ?>}az4O|xU$S&zorYit?WKFM{kDJi#Lbce>m%g-hp79#6K>+JYA7r;&;R?n>CKk4=J!e(jl~kvn7@iyr?Ty3-Fm4Kr{nk1Ft^<QzsxeX^)#hUrvj;%r<BfbjH^@br(*hHVPjk6DaF5O94Z`eJSb8b85sc?8JR|=k=NwQW{5QS6;@fFyRl~F%l2oA!GqI5;RN*IKnPhN&?I3&I4~eGpxT5QuF)FLr*Rw_d$`Mbs;#fs(2(6PQtaB1V(j>lLW)rgfd>uc;Gh5@vfph02M4#tPj4HJr=l@3V=v)&j021$aWwN3lV4pH=byc|oE$)If@5*%Bx)m8*;3VVI~hAcL|n2u71hKl^Y74wiY??^4%G(ak+3MZ(|L7EJTUEIReF|-zt-AxnI4!t<;ypx+Hf}Hd)BZ9mwnqk8;S)H%_dD$To#?w%cd;y2=VyJt%ktacsQF+W^HfwAJ7MMt(d<d8@YM;E^#~+xASZ5JhGRSDl94-EFMsJ+CRX!AIsMK6EJ!K`mC#~nSY46s*IW0$e+FWp6b8r?f1=h`n}EBax+!2bMsgAF&)!clk;`IpB1OX-PYQPsfnk**W22!|ED9T?{e#H)NA>i?OwC>{(HC4Q4_ykAMwsNaTC{@r+m(Cnm>8odt$b`@4HPtJ<aarO>c>x``&n;k0(e<eNYV;j6B>sgN_HrZW&2e%SZ&DvXM%Mh2;suhzS_b>#cZJP%Df~<+&~vI6|N7`PZPTqGPRImBoY4hARRzo~5YFwV43zUv4s02Ook1JES}}gGnU=GjYIhwU8!GKT^eo`OLtW_(-6Sg`wHt0QyL|pv<Pz8R^Ps5T#8;;kl$rny#po{P^IYc$qWfMo2~mWt50UP$(C4^_>%W9kFd6Z`1Q^c(;q(iQk%XL*@2{MEr)@scB(V)J*?x+R*NY%$S*t&Acdg+bmQH#VYJ1Vl;wa5TgzYM8s%RGNDo;K*d5)3`CQMg$NG|3@k8;5;0MPhe*YOXlZ?*s1ZA%@L*w-XhIoL)XCJ~P(~h<qOeMi9w<;J70UyJc0eoyTOe}7QUbwKga8IyCdI%bbAp9Rj9?YCP#uheNhz8p7%T~4VgbNIsSi;{g|QBhQ3%8+B;q6l;$(z@l~_zFAq-Op!elgsEGHqx5RNXelMBp%QN+mxtDHQ90EjSMA5?}43d)EYbua-=sFRKm#3<qf;$$?MCWtDGBJLUmII*w^Bq5>+6-9y(9l`)iD%aq;9!L(@xR3yQ5V5#KBE*IpAEJ~L2_A@`0!s-3)K#GxaITMXsKk-Zm#H%W00Psp03;+0Nn=upBuF8p@&PoYOOl9?MHb;CMKX{XWfTw@7!UxA5C8xKf$P47Z2_KR;Py{^_onZ9X}DdYRq*vr0v>SN!EBuz75WmP<+)DxN812!e%ghjQr`tUa4ZSJm+#RfYXOCS1A?Pw4)EDkW|`)u<5hKSvY~C6RRrW-;h(iBL0|SdMt}u+{~KWj;4*5^hRU5CR~%r7e$~1gsg~=`zTYug&WCH$a1N!g+J?12T{D{rz;_p!nP>uZumq2yPd)0!L6x@s;Ug&p#lRK6L7IA-5Vr!uXGSRoXr#YYrM_o^_k-CrkimPU9}Us0nmd|S^8@Z|HF`;3099(voT~deCM}s8{zO%DXN}yo@PHsDvwvAZqT!XhpA-<Hkb6^C7yYu)0(0GjG-Lo&nAz-UPkF>j*?>Y`)T`n_aBjgHVJ@lXl8TPkHR5m&eBgS8#1DWPt8icmICn>ejumhew{})NCf*tUWHOr|9c6fZG{G{=xbD4&TyW~4?H>qk(7bV~8%_Km5>yhotO!&EZb?XG5T@BzK6G|E`%o3FAs##ez+#r%P1FJjIM|`)1r~7g@vdW2cNuozSY}O@I2MW$Zx{_>Twskp&Rbl&_u7-Wkj>t*{6}74G=RY~yY|=wfar~9jBm-pV<uyTSwa~XYxL$`Vilh`GU4rFtb)p8l9<hK8N<sZBhKa&%ExZs&jR2X4l#Jiq>cUE2yHT9I8$z$CJxxOO2bG3Zx=Q*WwKUgiTjiC<iMohT4FuEK(<W}b{mebkj=EMeq#WaAl+-oQ~(0o`{3&@-EM<z$Hw~v=UFwzoHssTeEHf(XGTO+KPKqd)-Z|hj>Pm4z>n8pe2v7>w-37$VY{l5BmsBPy>KTws`n9t`VK_?Zh3(2!~z)9%`FbgK%Iv7w#81nV7png7UDGMJCs0F{C+zfx_NwN{?D7PYIpf#NU5M4Co)!Vydc-953XRdL<={GydMrfEWK$ApV&xB;9+tFNwv0pn5Wl;EVMPHJt|o;5lf@5tjBf9RR9MPfGWNBFbUoqOP;+=dJ!zZNNVf%gbsQZA_e#7fS1se03kHo7buc2qOsCY#wBCuylgIkv^l{et=F_v#pskayVwi@f8btS*-33&2@DqjOl5L&yt_~rPR{<u(dvR+=M>k+4?gLM;)Go^CL~<)A}zZJALt2h3l$Qntb;6&Ign-OBOcKTa-JZe69bwuhi&m0EW(=BQB!8lr?tNGqE7lqdMQYtwak$3`2nykFvO_b^&v%oX$>eQ2YiiBl{Di0^c7ERCmgd>(Pfw5#x7l>r7O%l`NaScH6UL7K&Ll8+gM)Vuq+_^6a*<mh7%qL`mRUjr2~=_BT_>c>J^i~S*-U<2`)K?>;ObK{Ks?H5F%zHwt9K+0{MlzA(DV^>iGG4*;$nax5yYOFWqO*enP$x14Q0GFO;e(N24>vvD=^(85}5DU!$!`=)d{k?YCyqRECrf0Q?oXrwYVo!fgWE<7w&_ZLccPt`%;kLwM97GO4VK9o6Dx-AGXd3FjMlbb@q8=6w;6+o5T`{YfBwDx=g&I<E*H?l#>-`bmMif4@WN9$tuf3g66bhaTF(Zm+VoPg)8T;tm8|l-@fV;Xq@c`$WSRu-J_%L&#F#lj~?l{cI@`mYrfRJ0A18*@g_}Ep=MVzrST)TZ~U2f<RD3Gg%^YrHxqwf*YXMf~C(cEG40MT4CT7cNh=^mNhxEOmhpwDL4H*?Axgj78LL9tYa0EWO%i!A<M0jrLNx*m^VQ8fPRObwspS1<iH*2qcB3eAXa_UvH=hi^7pSm0|*JkT}Y8VVv9x|xSQYCX#%KR1O!`Px1v6*2-og#zAUm4T<_3P#p2@!O7o|-hH)-#V+0YfmYrbH%^Uv3@9_(PKy$^}cqv70h`<g;Z8E+s$fe!4&@cm}sXn>p3{(eJ@51i#8jvo>%)C5gpj??FQh8$~+tpAV`122FIPUTCLFb#2q=DuF13DmAn$K7KiihA*ev=E?X27t*gU`t4DWLD9di<vUlLkFduj^`h%m(!<6jZ>m|9BD#?DF*y5cO<d(uCPey!IHYnfNj+o1qNC5y4}uBb{z%qPtj!b;sgFvc?k{`+gvPJC`#%s@dG<43njhi4HXOSJp*iW=z(o=5kjF7KcbX=n<y=t|yW}f$(cQz)u3KSw5!%VaWKYnS9<Sqi7oXfR15GQ4MMln3iU(>uVy{)ZN0>P_@<)-95h_Yq19q{i_sQR^WZcGa3I_A59>_tP`S=QUm$kR@7p;+1F34K(BNLpIf$-1u0DdwR%a;+%gqel}|Ri7U*%^f7*i{=hgidW?*vR()*zR`rT{<!*d|eV{}ExP0EXr+ufaRDt(8<$F3c10OX{E(Mg8%{~F-0W}R(nMOQ&E1s1_oepU)RIG<{qIysstYd2?HOSDv@<7Zz4FRo(LDT?nv5Zxr+#DO_4?JHoq%>G@y9gFbYFtj#ZJ0y(!_HkUUzyL1<F<x+joLB|Q`)`QE{Qo*?K~!|i>VDg5C)EKS(B@Q(2rDv-B%$`0`)5#uU7%2<ibZSeeE?aBW4i_4$As%BMdbko6nr^-ngHhJKy8pN9i7P%`e}E!ZENjBYPml;0iBp^m6Sh-AI;aAsFWGUZ_K3L^AUzF&;pKDpl?UnVwf+QqE_e##%rR4M(jEUhP)-8i@AX~VBA5VziorT@;-KIG%68D^JJoVD|DXA-?C^*&;g@A7@qJVknsEgaPo8QBv3l?mBA6?B&U04)AJM5QM*Qn{tbG%)(BXcSURGq$0+`DGc>`}Ao?rY>W08}MD{sAjZvB9*dQV=*pnRiyR@lQ)U^1SOI3QcE>y3}RDw~1&{5DVTv??NQF~gnpqSi;>&Q`n@MVWI2nTuuG}LM%Z;bw4xyV3eB~TBlG$Lo4k!bY9k*j7=I+4&XjqJUuOqeeE$cu7A^|kV%+XY1-oUmI~ahD5j{5xr=IOsAUkk4?#w-#maGgQL&tc($?w4$hct5|E(%)DZjHmqH<2f>AM-oPRg2+d!5<tH@L#{dbX$#D+EYw@ypW%os4A7_;D*MUY8+h#I90@r!ETfoYh>NGi3*<U(dn6wV)R+#}&wFOX3&iNx#i|I*k8DL|AWI4R0878MfKrvg{YNK0xY%42(S@$Y0vf7}^JcIC+E(8xHDcVjuZ{eJZTN2n2@pp=*%}Kn0OD2WUAMZL&UMq)>uS!y=U-QdH(*wx|FN-C-EQ(if?EQC^v%t9y!Ya;KVy+wJW2qM@sb!m><t9{=uyQfO1A-%jZ?#wWZr6Ktge<+rae!VFRk8}667>XITG#?}#Y)Mur!=+QLpif93kwirrY&(fP6)?pjcF@$(vma}{Y)q+3)XXTOSG5JMAAQ@Ugmtr7(eIR?=|h5m^=UkL|wHjBI<<PD_B9~XwX|{lB0%4)}UE5M7lg+)rjc}EZ$(fT!0edUrQ$`2iqHB=1o>{EMn(Dto`{OAvZWmOD>_8%hE*n^LPZ6F~43x^A=a1%!)FMM|8t9ImB->Zb0|i6aaTwrf(gm7K_W<{Kk`C9H#T555@f%5%^PLm*GX-vocL9lz(>{Q|f_PT%>SnY2CNy7X5N{Qu*kTHd?j{Ln_m3s>A<)CY{W3G2O<ta?EpzQcRx1GV=@Ng_-R<G(fHjJF>M{PCbQ~$I-@$sbmi)J~RtWTqp_?7!o8$3m*3i-XGB@o5Hm+5o5r9c1XsI9&Hyu3IM3HLuC$m<t(9YiI#p)9Y^?(C+deDKGS}ZXsy4(K@Z6RNS*8R7&N*mHa;0A)5a@kE>*F$So35VZY8uCNrt&(S<qWe%)9Y=7TBOOG>eg%qa7T;Q#5$wz;Fu~1}Yae=Ki$ck>tAP4>pxR!HeKer6-6NRTZm5#oAQ*tf4bIFaI+40rNwDq~H4T$6QNjlq9r)F>>I{aZRE#nFzboDg`bRpfsT-eDt0+Zp++wKDu8{GK*F(kG#4l^t^MD@xkTS=~#<}@TD^*uwrs%8E8Q0-@0!h!EGcj3W)K7Q;oQ#;xGLQ+ZOk&#-?y+FDR_2eMal<WQh5UJ|6kng;!K|!@oi+Kfttuf*Rb#GKYubgvX_RkVWhLha4W)5t)ToRQxtDIv)USO3->jQgK0)8g;xQT`U01kwMIjXiC-rsPQ~J;9vj;XWEFX$X;HhP<Gp=uq4gxZ7T_Q9BVQ%R6`){e-a9+5xh)*ukQz{Jf9ccsw_WdS}R}7dw4-9fiM`Ddc2O?ecfiG@R@R?$Y0&1Zzl`*R|UFp@{`Mfn*AGnXr~}ykodKP&h_NYiCdH)eLzE=p~6~0sn*_FOOYq=8CMi@Yv&fX?9<>^9qyL!U#B1kdZKCQYYNxkIYcAhR$X6qDgS?-E+>P~MC`4+bPm_WlNwg3S)=A5reII;)@bo4z(udH8oP$(Bj?YOvb+*=*RcxKdc>Rq)>kdg##S0hB*8*fp$aOG4l36;v~o;wtgkdC#E=&zs-)|DT3Tu6MASKd^BMpQCtsTzJJj<!jK;&)(8M}2!M^_jmNt1MpSyNNvAx_4UP&}AO2Q5}{w<3@e^aeMRY^-zfGpJ|bmPntww)vmj-ko;*q_#xlMIlPo^^MFH^BcHv_?N}YcDKS#uvRmq;_I8%1I&aY+wwHNJ2D^r!-+{Ziutdqiqpt82ieQZ^8z}^=mo1p+vs3%*wY?d8@pFJ+m}Q7fhsPUFk@zHB+gZM#J}0n`>dyvrPwJ*-@t|e^^g}HY6_S*H)7uV}>P-mvq*GIzmWX`Bmh<3PaL$B0AFXlWm<0msuk#cS~cuWZS!#ULvAagsQwCc9L*$#Gqx4aF>_O4MF|<-4l6f9#W%jiG7T)%lJKBoBSW*Gv%;Z&1x-(r%T~jfxuh}>}SDLkcbg7I)=$vP`S%*GQ9_91Yy#kOyLD+yyG!}?K710b*XqXz_K*!FTBy4f33Q?d4?<;!5f?uYOZ%9X93?0Zu}e#)@Xw_@L0BLo~&W_!A-1&dF$%;(X5uOdpo7)V6OeDY{GYMIJ4DzX^71lbZjNPBQxBRuFyj#et&6u#y!HP`kS#<jYoV-K--QKFoZ%{-{9sjqOM{K5e}`sjHk|G-w&8x1g-kMS-UkMh329U!I1BQd&_PWcZe^i{ysJ$Tqrq>hVSG5O~o>13y7{3d-F3K<hvK}iyKFr3gUy1H@b0xUnldNIAK!CvSwM^EA%>`AJy_&zVYyW3hFA+k*6Czuz5*<p{dw`HjrRY*0nh#syBEW#J6c2GksDuk}!M+Ws&xI*-#MEV|Rs=*hb(r&)Sq9A|8AW16qJ`!>LV5w|W`4+i<DnF%JH4L6lX~deCNk2EL=um(;SvP9!MpHFqL%bd3c+AB7?#xoOFzhGb6Os}9<mSbeLZt)lkM!|}nRQsY)>2F91mZmbf?8J?te5Gl7_myS@OG|iOqs$N91sYdav5R8lr>6(N7c>F-tK7fFQ-tht;H*etSvo&=5XIST(Df~3UADP#vK_*!Gb7s%s>Ig}mpapFFveZ5R3KC>E;K*xf*FUkY&v26#17>+3_-P~?;*MpD2~(QXn{IFU`uE56u&lFr6|Y6Ud?G)8{M`-OU}XmBGCHfbIMS~OE-ZEnl1oLr0>21699t0FII(uyA|zOtHMSX%EH!8=2?Y4M=9YS7?-ARV#-nf;yaF=PoUg{)I4T$Hb&cowKynvuj~K?1%j$JHyht1i(su`op=`oz?UHsYR$&X^BGL~;lCQM$RD%%kul*$I4^dXV`LG+4&fvV#3-e93C5oA`)$%9jq`18#=jd?VudV%KbSUnstw&QBHWk)48f?_F^xp&N-ThC~W5L{u#S2S^#Z_u}2No?ef)n|<8Y$r~zU{#H1(|$Fdb0bussLG&S>yv{2*dj@So=R?LNhqq%WxpPGauH(II}o#2uGG%tcqUQ>UgCL-uh^?3$&qV$qM9CG2Fj<<3Qn~6LMk~Hh}?QQZ!f$0Eu(DhOFH3uX1P$w4nQ5^lpwzfaIdEJoMiOfi%eA7$ew8c#aaQl=Ny9SiRmZf$OxTDARL}i^b!h#v-`lLXg~qUo%HLQFv`iyBeA&VgB@#yZSfwr)J3icG%Fuo6rn1lm=s|iOM`;a$0z)`Sv8Hu6b)yQG{H;oqDmUZ^XgmuKx3Svfu_4&36+s+-14IQE-IujEQJEFe;U%hcoGO`(g}dF){&n0ayInts>CW%x|@{1e3q!gtkKw$9kq-`#h=(y_KrxO_AlbM!n3z)s6=G5>5cqQ{S2_k^|^NMfJ$3&g&Dr-xj0CEvg&9Ad|>?rq~7J)SZW=@VDRt5zl)r0Q2OrMI0hr*Fg*ti`)|<I*EK5f?^6G+lJ`uA2y4`w-m88qJCu|u>FQzTq7H~m~Hw=1k)TR-Qr-las;_5Q_KK!4s>FYw<I8W93^OfD*ix$KUK!jx1ylTO}dYYmTe)Igc~O{t>Dpg`y?eBeAI{gP#LWUsCroP*K-`oZPkpe6g+=4@N^ktMj>n(c_?sCqcf>tDtkpBbcVW%Aq%Ds9xN}Y&kWM1_$}GO<_V{TWz7zS>+b0zq}8SFUN%-_ILwGU`w_YD$4vYD{iSazGtcla?pbTat9BvSr~;TDSZ2Ey^ZKrUp3`-t*ofx*G;o|xw6WqupmrZ?R~8nPBW9Get@8j0Qok&>C{pjo2+}csbXnrRscrgtz?wmCHFfXj9(dL7R7~d*XBqlygCXQM$HM|3a2XG;JG$w%vAl+!BF?#phF8G(X8W_6EMknphdWKARVZO<<BihV^-%6_4D3<lD$EZ^pWYYH$?z(uuC1k)w-T?|4cg{SwoA;RiimC){-<?ySfisw!vU<H3sK0_>p9>psp$1IMM^$)ze)tXJ!TiDypoKu9?&RC%|kN-Gm9ANbusnI8a)@=lDb0uv&u8i^x1=nSRnbpyJiO1Tor9=sw!6>bHupsQWv1UttDQ^rAu~&Fqf_+U104);1KH*;qD~&<hhuUhfHzgxVf;#Wqf&o#nu(FTe&!5?>=UPTSDiIZz05~%0DnLvFl)O;$v3sTW`?Rierl{QBG^a{>;r+^f&pyUakzM9P73UKdX~(BNx-{X6DjTRFmDnlOz)qe$Vbdzd^Z*xuD7MEYa7OKK^(ZgQAQ&dPF9JIa^|%|7Gq^n-i|9EA_u1;$&(u36ei^0yI@IF%9J;VOF|nIECrZPrFzwIg3GaTTnD#aVb0EoSKj?E#q_H{0r}~VjBh#TqezFO~vC9PU<5ubB5P-4AF`qJ=t9#;B*H*5rb@zHBJn_N&+EG$Q8cXzJei|VyM<(*efzAL&I{w(zKOp7b@2Y;Loa6NIh+V>$z>s_a?AOm_%b@@QFG>$EOUx)F&RThcij5f+Sh<ZI+SwvEeQDc+g1WfSD(tLZ8F<&jJlJX&tqK?{M$Yb$C_z_ccJy&RTOo9+}-pvi9%Xbo=sB@JN<J`)j2m{`dVy6FF?R*NrLJc&EL+0H)7<<S-<!8P=PMe1DEcMsT1+sWZF?{)hM;mTW18mvvS#h5uTU@(7-^UTmBJK}du(qmd@vViV(lb0b75MWh;tOl#3xYx1?6;2&aIIg1>Jg4g~?^|os8HM`iw4jYOu<lqLJVH*5x)23&eIcx~zhKu;bw+-<n0660rg_-7eDk+8&?dCy;GcxgB132&y+JcblEW|_3MH8l5i7Nzul9v^!;Ld$qtS(WAkMLJLW(?0wevejEg%D-;*qsu+bYO}^JN1W4#vr9Zk!+q<N?hqWBumBn^I!`A_xFS-q+mVR5OjL9n<b~^zHNtbgq%nImy7n?w<1Ll5I=#kah2R`KlVIN|1%f14<2*=fvHLr765%=;>8Q5Q;^?l_=@je`~%92D5Ye;_!fQfe6A|#f;$c9zA-v!;Z#eSo{m!KxPRuSpd;Z;L6*Cj<~>s_!vr#lH)Z39+dLU%c_)%qCYol|&e>s)@Hq;yN^cny0K8rHa=;#FzOBnZb<<#<rvaDMmnb8tkNOZzq&;GZ)o1dj_EN1B2CM1fPM-*LGn|NNeHM0Lu&wRhlWo!^Hd~EI_;IM86#vr!?4QfTq%DYX5!efBq4U%{0D2loTb36gkz5kH<R(eRW*S^}3kx(M(ej!d8_n4!gnuz)A##=`j&m(T54Qcwm+7!o><xMfkBOuCsY&gQ!Z0cmw;c0s20@5iUgwQRx}h`#BL6AwC8%!cp3~tRllTX)C;bliJj5R@ES(3}t_1f&#EP_KYTPiU#?kvF=rrb<DMLpOes^d+(01K-#P9@OiXb0D+Hd1<Rlhrx0nB~}`l0c`Bjpz;4S{&S30vCn7p{l_x0Sa`iN_WH+Sh=nqZwD|`=bd!h$o;7BNKOgRHknOy1%x0`c5fYZ>9BxTXjaw9lH|U%Do$ZT_1ws-Fs1qJTxeV9;T*A{+MI0O)5%*mv$LEdlkN6S%YI>@>7t%!PC56S<9-dmNT>})yv%wYXw@H%@EY~YV2hA{%m~dGS3Iobnz-~Y&s_RARrP(<^BhRfHlMS<Bc#110sgz;oIh@$u9!D5E|$myng9{UlHfiNV`hRUp#W5l4P^3{_v=-6EV-koDcGg0!OdsPBkvWC{8BOPa4?7?5o)|UQ8B$J7Cd*g|UnKSJwlw&+R(ra7LTPsg<ho<k|w+R4VBU+d$5#hEPnuby%v%3fIAz1&?63jcZ=6bGf5qY2;;4Q%!G0`)nWp_YbUBJox{|yo7*KpU99{JUs<nU@qZ}1r8Cqd!>xK<P00;weX)h2Xt~>$kh$jZ|iJ?T3^Gh`$vC(a|OB;f7|eiH@wb6?xLy&@ZoHTVLDcO+Ts3we3K-e4>R?0n_th^uT2^FI()JH59sc1-G&jh6^%mJ27v@UwzFxF`_NTX#m?R>j-QwYn8KXb3o@Z4T7m;x+!cwOi84c0s;m!n@?{pRaQ~$gnb)2&SOVu+(E#Br@qP)~1{qf}%vVaQ@yqsP^XGb=rE{_05Vsy_DOO)M1%htWtfiUSQk)?_Tee{{Cf6JEQqL7Obgl%r)`nP^93x&Y)quH&zx3pVyP9)Eywr90yP`4epGNhk>8fZ^O;9Ui^g)*0{)273D8MBDN)h1fM=%#AnZ6y7^mI>AX_-m0=Etjqw<fE!KureHX#ZEHP1;J>aF9)~{><TmWwgH*9=lAd5!iU0zBZF!9W|MYtw$ssu!TW>lx2D}8?fvL9ni_>I~m2C(;IQPc7{@Y6|&=>eJ=IcJlN$P0S=Ekm9m(1bPilq7dOa!s4Nn9REk2No>~n?dLyr|iZXWr!q-^ZF9l>dxWZ_sL4wk%L0elrCRoLiZ7cKRksxkK*@+ViK_3)B8iHhV!lliOrDEAXUwS;3#rhVWQ{bcxEaerIS#@#$c?e*~LgWX1(b5<RrMF!vgvCSz%$RuK1onZ0ydNgELYA9|Yy+VYV(W~R0I?}M<z#!XQlfu$?*TJ*b*%$bXLZxC0I1gg(W|9Ry>#zb*>8>)@IdRb^>f9l%U<ZgoOewl$F<(EdKHzel3P&-s`}s-2U$PzlYDv+qbn+gtAT(10(lYP0lde>?H1`u_+n)<?}Z`?_XQptB7}fTTLJC82v`HKTNXK>`zTZ-oSbFxei5cj(TUcP<~<j9=!8{ZxdZb66*=6NYqCDU<e+R9gC=K=aRlO56grQm60g;~<8;CBxTUPS{!UN%*#0ioR_IlY$9K{)>1DK&R9)EjG3@xv6$$@q@`<8dNdh7A3x^h4oS!-zIa?`zdFhX<9!QhtKtzCN2D$N&NQ_p2XP4GokVY(h2(U3jM@Dl!5axVdSFdkC$11(F^SWwd?Kogtkn@diDtIunP)m@Oh1dM>Mf|Mm2X=s!LinL0Chr#$B{DcH+lX1y6dUtLU0upf;N@hB01H6cvjZF>2WDi4?1FW(WB7XA|Fudx3<PqkG<{kH7XLyS3;2}J6bumTRO=8sFk96^zo^Vo+e`rY_2wWo(5p|tRh7OkTsAJclc0r&Rv4F?W>a~^BQmfJ9S5FqTxAJjUaRF+)n-$1^9k4B<nwE)QgLjImH3MOy;s-%(U2oe+y3mZI40?PweK;GSrn!(hOHA`xn9ak<)XnC$BD6;hkd2i1$gc0`Tp>kkB_j}>M<->_kIeKlAx-<sh_DFuwqlfDw-zEv3ZyV<5?TzsHvBm)`l8xhj7*hoXq@?aJsAh%*aMHXNQ)hCC@K6IYafN_VIVk(4=KH?z|Z;A67FJnXq^WV#BNL2)gRkuET3AK2NcskCLV+lRC6f0}G5YH3l`7RnRj5$9Ao=i0mfCw)rml7dw~<NBIcCWgpU3AI}}T#uf-4^Rn{<onBDSsR(<(48TQ<o8G;rTpm2%Qld}KO}}Rh!XtX}z(C9wMYvHi1-LumOB96g6t`_&yS)sBANx`q-l%^8Ti#jt-6euIC1;P&!mEP|PR6#aS&WG+cctS%MLrq>)~8W!uG7MZ0bd?W374zv`Zw31!dKsPFG>g~Nmi`9DXB71M@17J8|0&>HAcJ>(mLmXLg4<F08cGMS#@G^=oNPn!n0BP*Sqm{L@!JM!<-R%Y_3ePHMFAT4kqy(moz+0ThQG~wU>4dRMD#r`OKac5t-i3F!0AV;`FVVlDwNoaoyu9k{~>r$P)^~9WurK+<<0c@zL_Gf_G!K0aw9_db|GX?z*6=IEk08X$HDu<?z-5@=3bO;$UusbzYX*=B=xUgFbYc(VOa*J21~&^IX&#TtHmV@fk9@z+32bD?Z%;z)k&im~Dh_98lK-r^0xIv%^&re|P?y<&8Pv6kLzSH%Y+?6X}#cb142h9FJ!UnAr9VH6hnrA&R!Jn6n{0HOl*C_}e29&QL2?kPXC1Zyjk6(zAg@Yz#MX0TGcAa5O4?Pe)p;xD<&?<n#zcbB?w`TL&A?E{Q}f82|{m8a`|;Z(M*-v7tY8c}R-B;+R5C6$E<=7T)Jz!9=^{A{)oN&1a)2mZ*uVH9-t`CaW!Q?<9fnLay@N(77ZLcrxKe)jrY^#gI@JlLm2#T>PWgbh5_CnR%anD*$9ww!%$xBW=T2bE~}pMvXv49@6$ZBB9KHC_5dm*8o3{M&&uE>OiYx9V`WLozk>5zN|R(WHpjc;a4b|S+>@Xe1SwaqHCK#5%*!+RYBgf2zsEcQDA(PQ;P^rtC6LoPh^fG7YarT)fOxD#WmP;`FwGxfO2TKBHAoTP)1PVOivx5#Lg>7fX4xhf&eO2bO{WgCFyBP!j*s>05~U)0F3~a0HNV~G)@_<Vf&fJVhDYp+|||L_DSmo?aMUuRq0EVQSuF*%;`7vZbjY^BEOJaVsI@%>1FDQ#cg|qa8S66_hIOD7``i+4w8>URkW;b$dp$O^9v{Qi(W*XsfMs~V%=xWym0GO&dikLU%1ByHq6k*(e#8-PYp5FO~CkLq7x`>BW}xpN?Scb<DxhM!^=NO;e#Gr2mcZ*Qr@nF;bj#HYNK(JjGHel+Y7wZI(*hci&zTIy{MuT<enB+Br5mrg+bnTRFD=~<gZXFRi$D0N?ltdb}1o-i7AP`4Jm1p4+c@>#}VC8)37BA1}*F!H~G$6yJ2*FP1^_0zpvsY8D1w<@%sH2{BeK*ajI$3!}#&<<5hh93988;X~QBce~ds%w^v?`r_JfcfT2OcZm88bSq*_Y77oQGI5q!_L#ep4&4fg`!-NEG|3w{8LeWoVB8%YTArL<P5a?lb(BW(*HXDl9g4m;0L%oS0B7!hu2rdq02lnS3`Cz6F5ivk~grB$<2WqP;_fl--C~&9i3M1<B3L%ZJ81HzeT`ar>!!*Jz@0EF?L*sC!8^{Bfis1RNSwj$e&@xJ$dzc1BAn{qn546{a5Ts_6ifT6TEHkpngnJ1hWF)edU7|r;&3>R|UGSOGWROcy>a8V&@QyD8HURxOPxv<pBFcDSaEG+AJiYLccwdPK94ZZVy%Hdchr$6ZEBPpt$pjaSXfauf=PwUIY!N<)kXRicVh|)7DCkp1AfDj^nO(MWBxV7JwWu?iTAv4#(g;wHVKkH!NvfKp1H%AgYWR?`yfP&+B62}e7{;rh&s;wkJo7&j83{q+Fx3?EV5(noR`SVHxi64$O!VQE*KDoLrdQeG_zH+q<9~*{9cQr+SYjkJ7r<z<<zw|XonifUSED%o^}UHIf)dw|FEniHr{C*+?m=}0Fh3b@tTs58y3P4Z1LPcVfr6=QC$d);H+~4fkv~;ECE(@$BXdlZ8EUwLCfyZ~n6fj-?E;2#PZHWuo5fLd8HB+j*}lQ(`p04_;C05sbG^Cxlhy|W?gG%t1i2+{Un3-=mWb3gGE7~Wxkd}%QYy=^r4cfJ0*>J55N6>F87ZVOl@I4x!3^s<?^mFHg?U+jNuM>*=!Ob&AEe$5Qi_#h17trr8|5v}1;jODtdkKWo*!YG4+O}Nj-oIug&n?b+JE)5?hu{7w4V#{2>Hnqtm<{jl|mbtANA3!JhT0LMivFzYnX>3;_J1)r;o<d1w}R9iqWS%4(-P-nWPebB@KfFfJ&g;IqEGrk>~f%+uY|PLocZYr<}qCPAsJ@Kh~qf?L=zHdIGcmLBWpHu6h>6l_z~n4WChIGW&Y>SYNm4I~Kqjd5P_L>QsT^y9%3cP{+^gEc}MqBs?8IvmcglqFE0!GHw|~x-O`&JDyZz*HLiR$Rh{%lu!AR8}|mMc`6WW#-Qre^BPMbGo+b;yLOcrRh1T<*+pB+$X9b^%;Z4_)q*X*F7F99V;K)M{3DWiG~6X(4_p5abO<bc2DesDSmloYPsP~SLpR1oz}+d8U}LlSaD1eGDsE;ESoow~rd}|xuO8BwZkT0C84(l}(Fa1=>G5xNooW#{>T^#BvO-8i(y$8UK8kWEk9owzAb~9#M8E?I8++F!p6AN{AuuW<9rGL>JrpG*N(tvWnxagNs({1vjz`igwE`n^ML5B<JCFxF9KrZl9M2j$JRAy!e)yQ43;?KLd5FN5Umlnxtr)Hi5O5G)G`Hn0fmln%Lml>NVnFk)_iyI`QJ8K-nf;5dDIJs;U%W{lBu9z8$7yU@A{5%?=0jkk4D=YCKssp;D9an(bnlbchvX*Dj~rSNW&aoJ)3o*t=14PcxR9#K(-GUH0;yR4XJev52C9KT1EJ=_=TQ)wrGD$aF#HbDKe-yri~IdB70yj0$z}h0tPcliAVAsf+nU;hKU7lBfZ_Oj{!Z8I0X$ho?#$3+5Uo-@F_0CD5E61P5)@sjp^m%r6F97!_G9F3sFo>XQ0vwcsQO!!ok~7L`J4p&?(A)Z{W7&|*6$f0rQ=frbn3j(rZTtTS|Hx}VsKFQX1waQS;Kb7=onH0`^Gmh5~eHxlMTZebk&~8Xl7+Qe(bZ793u8Ar9L6$o{Smhse_Re=#YrSp~3U9c>2|v79JvP{uCr_ACpUo9{HV)H!%ni^<Mj55&{)Q10k3wXU)_)qNcR|(-$FO`Ox{Ise|)8g<1zcxVq~YK4bMIqUjL|p-_N?Mlm;rt@!sQ00%8Sr;6S2I1DGN!D-J|W0xNboSt?gLz@kUeSHjh7_91_{c&R!&l4B4g_@x)2veB$3gsh8<0P_ssO2g<;P68S!~#)PCWMyov7A6ODeJ6>;8CDZa}2pNT=}$E=tRQt#^7LcmZfYupvP_xGBm;p$ee@QRck85Zr}MZD1K*$wYt`ZSyW?v$=HPuX3`@&aOihp@GJ}w0vfw?#0=hcM_9Y?lTf$sQ*sf3cvTU5Wr_IqA4G)acj6G6d`Iuv`{ymgfB!Q5mwclBXS$~TPe}?-pj-z6$WT;qA~>Vq&`@MN--DOSozZyT$I5F8EeaGbkA)$g-aik8??JCE7kWomqKC=zDwK?CTpFUMq6UKdcT3L@{YGa8zp1F5ebd^kzFGg$`DTbhmWVM!|1ZLfgK%o+4bC2IHs}ebwKNtgYp^$L9qZ-pt#|*$uD6~Jzn-O=mAts`U3~iz<W%jmrT|QK-O|HW6d{FV<b7k0|1ZrNfWq5-Wij3=5hQb}6F#}tn`%$%me6+A`7Be`N|q}Y1`pdb-|l8MQ_I4QMOr~yky1g-R+%|-k;j&9ZWyGCOBdvaWh@1VJAI822Sd5j!HPE?15@`ppp~(X{tYSc5kiafbTJ>KkNvtqf=iqn4uXl>;LrFSsw=3iFetmkp)+%rBXREtTTFo|eOwBU9Cf%?FZ<tktxXnoln`V!m&uk%wBk-9%2x>bMp*m9?6!7=g5;i~?!`NH|I%=dm1B7O1}rpA@?4#keLA-OsWTAJnGgAd#u8O#u=u?A&)|MbaFr&Q`G3w2ieQ;&e?QUi?hZX=A?3o`RML*ei~{2Gj^8@qP!bK_KzO+8cIuW^;eR%CFKbGgY+7W1<Px6_AHS_Y#Isk3nv$^_2a3<ng3@p=<`v<<$0#QYeJmhMW&T3EZ7Xe6S?6ljqR34M_!2u?Q+z9%GdToFBqOMI8d_EqqfU0=02-&HT#?|Q#wJ@39aZi|3Bvn7=!H))H;(Q`(}GX)Q6RM`(@#Xu*xYyeqMMf213}%~+*+Av!k3(8mp-BFY9Ct-)nr8{5aid@r^dt!{lK1f)gkg{g>aOGEDT`g5%Q6#m-pco%MGQvPYduSXVyNF+9&EMr!rk9ITQ20qQ;ftnPgKB#zQ|C7-cautDRY|c~I3GBE4$Bp3-*{$aPWAa6)s7=o{7dR$_kR)s3%JND=%GcSC!K1;if0&l&U|?3coUR*Mob0+O2)a@NH|8^RXzniBvPztJcA4nUGUGDha%;aDjN6=;1*D3~1o)ojdK45Rst?+U@4{?0C<q`3U6D^WxS_ATSOI0y3a-nVITZ3a;MG(TTxXu;+UcXw*{@!`dubNwoD9s+_(gbxk?4B(t5)JQSn$!sJAm-b_*yKMR4HAG2b8c-U;Z`9&{uUY@!JHCM?%-1~e#9^va)&*lpCDVXlWdw4(gI(M;XH4u62&2S#;*1-A2?%C%Z#z8HinV&f=07r?G~&3sQZ~^%2Zd$QzM3G1Xh#o)unO~bSw*Uo@ye&&>Wd&}{<uWgVFOJdUcsW!4ahyG5ksB8Ov@}D|83Zn;092{95*Y;^?A7%uMBFiY3h&GALF>nE&YUQVMu=XkOS{XyScHQvWg%tx^3UGr~iC9QNeMH{KHaM+BbleTOJimQ_gj{C$DWog2p}FaaVp^U*~hd$kOb*GT)C&gS`Jaw_`V$av337Qyb|VpcV@ls1{?h_<JXgRoW-+$jMrffj3w2L&0Q($z<DUwB8NWPKM;p>Tuf;z24G<zE<982`F|mHDkbrOtqOjt#dyd>ABc>mBXG#bQq@6Oeonu1TTDWF<y~7ui^p==rfV6>q1r?UTv$hIB6B*ii0rDmwKTM_Ut(iUAizczPqD1;pggkB6)wqT}z6Z3A9G*;J@w*2XSpp$P#Y$9c}Pu30DzF_N+%P`l+1p@xb6z>iKU}Z%XW+5sT)xGdUiwN!Gty5T{3LX_e1m$f=ZH$Ehj3w@BU<IQtfpFA8US16+=u>B4?Z{@=xZWjrIDg5E`foc4?esOBIHOI*OHxjOFARjJ)Px`?BV33BPb`Ou5=D%l)Jnzbc>(S%g-Cj{h}@e8ew_ZXVYJW;njkP@##KQ$Pd{WJqbzvh)V33aS=2txHUA24?CXhs`GGcM&vI(M!A&Otf8An3bmQaT2d|2Ssbrf95U^sgHVr;uJMXA|7gL7*v3JChf-?U?8rcNrMHMni+GU<$>Q)EzT~TFYav?}Yc7udZ|qm<~Xah0LnFGZf$V12E-aB8x=i9MwI|P{PLN0kppCeKC)+(aGAs+stC><Do)xup)t8Re}Gcpk*dTtZ=K_1kPCW&Is$-SC@vQiJP<iWHM%qDmlaGk-JD!PAjktY!>#_rJ*s4SdJnjtJkz=11^Rc=OJo{I(b4DToaWHkp7JIzuUz_=yprw7`)l5oO^vpb^`S%&p5iu{pMb=Y!Pb=UhqH`X$eZ@nhtd@p8?0FAQf6dOVH!rw3aOIou5vKI8Y_a4Ju!)DX0#ik8lNYoI!4$0>kS@@)}*%rb<|&w2)tn8bH0G$8fi2{wvMJCL*Sks}*#{zc0=x75Jo83Ch=A-aA>s+voR_(ihLxXR}eFK;rHE@{nR_ul2$S54Dl&B_sAFsOHAkcq78RvOxlo=QIg0*udSq!W+Dd6%vUiLWhFV!@i$@lVNtWfU@m*8lv;bX@f#T9<M$~_J}M8eQagYqJNWdscGr6P0Ca?#oLvd`X0f#WCXu!6UTYPmgOqgx!OLkJv1zWtmC<mRq&a~(EK}?)9byy7LN00RoGc!NuEv{pmAI|w;7s+#tLp4ynd|qY;A{W4BY=pX7v15!=&=UX66eLR7bIfLg66Er?*mhipsfVBDvB2t-LPd$h}NQe|z9H3yJWzSmq2vuFlT5?g?>o{cs?tjfG%t)byzoxj*)~z?0g5%ue?8Q1|RiNWNFr$caI0L<mE==CcoLi>88sN-a11G##uf=ZkO%U3pVuY~N^;xgNK-;nMo%)Y_ILB$(i`0^4$(TuXMO2WlJ5*Q1G=H&8{+?Ho};N7Di+DlnwD)q>iN!QW*9VWyY8i2!_gnMgXqW=@289J-U#^ol^#O8}R(U||4Z09^n<wowF|(P6?#>9wCtgm_}YSD!M1uVqZYUU*eZT+}z#_6=_YLjYL%0~hXw&PGL;zd=G9rEsBso-xP<Q2L7)5tUrfFvCFdp|#g8_5qY4>tgKCH8?DcX3ONWFo_5OqcD!xJ%35bZ8D@~feS%MnB13XXkgG`!WI+pECieAh9aE!bQSRkqYQyKG&Zi1P=Txvf|TgN8VO4AiH1-H2jYl8jk<VKS#X0466k&{GGPfZ5nJ0D2vt$|2r15TFcJ*{5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1Q%l+&KWkL%0n;+KMvn3xVtOgvJmPxB+W1%{!lq?pSfqC8WGq&Fe(|A3GZD5Dq<2}SVbp8>~|o?eyVd{*7p&t#zWF5Yj8+{ir^&j5Po8YLoW}0G<a^-V3J;39{c=pD+GfB<J_DRg)_$l=|)q5l5x9fIDNoe*=#QwJh6chf9B)D?7;9a1Wo-;xF%5MiVq?Ww!{R3+NdH7D{m4Z0))j#l7^C=QfpGMWRQ%sab`@cB<YNP=l`IX^F<mfR}c7P)rhk=IGYK#bbx3Zq!HOH2<SYY2RiA~TVWcYUO!5UTuiPxv@*JGL=uk!S~`cVqHacmgePIk7$h?V@iq;8$(<08fL&}!jm5J|1|gJwoK0FZ!BKd$oUgihQDYm#fx|{0eejdAq<yOKQ?*J40RbzQ<9T|1V5AXCRGJdI(XwBF#q?^k`x2H*shs|Lisb7V1N&)<t<|hXJ?YebvOC~8r}b=2Q}^mZ+f`gu6G+FbEeJx?F@n{|&4?2(S@|v8$66@mDhO+Ff9c)eL`LQ|xog1fMS7}I;y+Py>Ggd8#T4r$h@(jAIm|N?4`ke~;kn1L%z@?-U0db5LS_Ht$E@7iSPx5NNI{LSOyV2_PtN5DwPhzZvFjG_l!w2Pm#Dur@aDTg0Yadk_7LlT<as@r?tz#em=ieW!P3%B0QDPYRk=eYDP3|BqvAt<FizL(LV6GE4fA%!(bcFByT!6oP(D(#$!&3ac<Q<jNa=5Ev>lBVi7Tr&2Mk(f7&58vLvU=YBr}CPWvgk5L&3=SSexh3f)zIwPfyhXRLaK}qa@GwcpvIF7kX&~>Wlw`s#LD;%w$Rv;B+(}DZ*5uS-fa`_kA2hJN^bveRt-ncqN3|gU*f^eo5A=T)5fhfE(>n_*C$iQ==5Hhjmlixv*$7g;OnpXh5w*$cjA!f1M(*N_r=W+Ya3ta?QtHS4LQ;v^A!kG6$P44`8Eg3u5LZA*C0*;isS~@#vY;WpzI|am1+|{S?9z3AI4ri|o^T%EHZt5e(l8(V>&U!wT>GMs4$=9+1RMDOd((kG+>MME-NMNP8xUEW47C36o)~`@46PKvu|m36lI#X1fuKmfkFohO)A}5*AV*4V(~o6{S$AxQ>9IQ6#*<?a_7MZMeN+&Q~I>={}!NRiyI&{=;M!yDsxLobj^TK^}d<Yw&wLpU@$aKEokbl{eE9#&M(I2|#1O(r38YOXJh@sqz}r(}P&R78c80N-=5~+?0FCNyW7=7jbhmac#?%ZQ)QsL=~MtAdH)=x)?^7P&ysHA#G$}qJ4)+gtjP<u@?{mq2BCO6D7A5T}Z)N=Fl@)sIjE%5c=o9f%{BQgy%OXB55D?P^?uj@6x`DqUs7<NcHCnwgiI1EA8h<9me$;rD83y53^e@-4cs;qR42;k;=G>#8lVuG>d0CY-~#q6NCHJ>H*DSvh1O=#+6C$B%vG=i&fLZ5hS0#In|ypGQ$b+mzxS;7sIFl>^aa{5WJy`J+5E)HW|nGoErQ^R-D@y=(3v#)%<S^geYhx{5k<dr_#BO{ljtx7|u!Dg;XV69Qv(8+KnD-AFA%jPSfl8UKNhcjl(pIf|2)D0^Vt!|JC8DBv6#SfUVix?FsUEi_q8;4|Z$J;YJGy*qqz#_)j+{FWx^LFOkWUSW6rtI<=6?_zqc6OYtg6ORIEP%}xkrM<Nv^KrrCAm_OMJD?1tfIiTt$E6$#Kugnd>E@<4qo#GitOtZZxXI0Uh%1Ev_?3rVYOI9@G3v<HoHVra+r7$*OA1=suFCki;1y@Re!&y)>VNq=U^!7sMc%xXG#ZSzq#(40zN~ak6cDL(ff}zaTbiEM(=OKW>V}4GRDWK}}|C7WedvwsfiZZ5R>i%W>hf2K9?ZY;zCZOUy*xqV_<$&`2e49wpdnm~dg6}wOR4Muj6)Sj^e@Bit(t#@|3l58WM&mST(!gKEfRC^eeob-aRl<}b0GQ{U-ZO|>!x3x>Ic%~@HFsH>oUNRTNO@WRK@OGm6Hmk;%G!kZFxFZ^dIuYVdLZaMK^B*@K}&pfLv5;BGT8sDhRnz8=)f>YP-RK4$g0g0FA6fwU+x?<J*qv1ke_d;VNqOp6ZrB;cI|WVw|xz_t_TCft-KIU5*ghs>0~IY2Q;d{C+Sv3cv2IFoqK}+&uJ2c3N)PP30$JSFO~W24`|U85h}$9y$ir$oYi0I4BLbkATS+S0WBzQilJV+JPyOX4FFObp>J70eWETV;Lz0;+e{RbncrD`>|VH`arEi{{PCP47IBGX3|rTBC~S_^@(?gPkcQC0y=Hy^dhG$2%LWS~j}sd{bmg?>eDGBYch&%=ccZi$mC`6q&iNf!!;1c&^p;_eTk-)SUS|70EWnAUz^$=p&v6BvKlTbZ=+SE;fw<hZ5bg`o<}`q!N5<DfDz53oNp;-1tBhQXnB(X~V5rUfLWW`{NvM(8<G=f%R=V82u!nQ!=mS-rq6110vPH0rp`XcR6C3C~oIVwRMUP@_gL{%l+K#O8xf$dGyw*SDo9tN07W;A8q8-|QNe50~BfLPJ@&`BswlyVIy{m*#gE0iL@$E*_ao9N9>FA3{b;aw6Ki7=zWXV$-;W{QpB=<YlDNsGU#^_hS;|TVK;1QKxy7EQWZAou?bHu!d0$o*h@eTyzwJz~C_pUVSyXC@h3K!>zl0z~U;lPmMbEx2~$)g0w?qAH!YKtk|QAu)>1s!GM{<T~ql|Zlr4dac<hVGoGxZj>mzt(BeoT-r;SBT)|hMr37dh}Yxe$@Ky{mD|H(jr6=r#6~7g9)ezH1Vwia&@&belcZOoqpf}1S<e$<W3%dO_l>2LII3y3;-&R8^8`Ukd!jXl#&ctE`!eP0Yd;n06zfzaAuyR$oSxWKm*T`hFNE?$EZPw^y0dytS${Rvxm2&V$b)$ahyDhE6sl{BQ)1Y$s>RGozP)*Xyuz(2usrvLiOjX=<?Wo#y1(1@K_y^ONThVec*;x2U-sC3Zrpxj1Hx4J?T<vm`t%=NP5q*ht|VI08sGaHH%<b)6-^@>3A(aQKijEz6N;TgsO%zK7>{lbKFTeSeE2SHM?K3Msf@~CndRNSn`Xh6ME70aYuyGZK#6yD3QH+5m}B!$Mu#690YivU_pWg2Mizxk^wMeh;V>G0d9hT2m%!@Sb$I<07(eqII@;fK}Sy}DSW#cB;RLDqTxG>4++&eE+%Y0Q_=1vf@o%y6eNvTCsD+U7=i7mu{E|ci~-?{fH;F3gNkUAHbFS+tT7Q0Ns=V(8CFmfNpbrPHtiIg{)0)@$gEN5wIn_Opjdr<1{!wA*l#{P16m6H{^KEK$94<F+o%i@Byy?t<v@Qzu*vs_0En8N9_oKB)FF+hW)^bAd2szC`4m+zpi&{?6Ga%Ir|i>Iimq?TOk=?xJD~;Ve4dW(h(>Orgi>RUY1-lc1WEXA_{1qKz9l;1c}{h^+T`cS#Z&Qw`YIGTp9+uIsu7}+9*mUdXB})%gW(s2Xw`I2_5S2-`TvFOuMexH;Pi*q^*N2-7py6L!>YTbe42z!)SefxpdqI6UPW`Uzkg(6$zgf-Yy0xxt(ooC@!kV@c7{gg{4th0#~%fn@D;JZz?)N|V==sM8Oa>&L;lU*_bg}~dYBExMiQ+lm0ekfPO=o5(Cw%H!Z;?O;a7rt&aMbPOJPvc1TA0t024_%_#)Z1V&yh}y2NKs@wUoMix~-mv)T*`2`YBv5#wbb*oDb-gd-B7-8^lY56ot}jymElM%=3LMn57>8|vvdcn_9SYW`Kx<!;ly&v+iw!gR19i94){_tBt-6F&B{lEV^X4LTsXN|&JGHIv#8@VKN{J+SlPxE2r<Ase2vFEfM9qaRjf>}3;8h#Oi5B!UVU>%Z<MoHW@)sJeGX>ms~s<B2w6Y-l$AiE)gs=9Z?7)58F~(1C*dSLwgPYGT`uC-(=dAxDPveCA{PN26wnxdJuV+{Y(zSg@oF0HO@ci$ZJx12ilz8<JZzN@CtQ4+s7os%}s*i`WGQ!Q7g4^}*p${oJ&riZiH8tC>f+{q8iWp+&q1n=51K)xC<Cn;RtNITP1WJ45_7gb5J3_R&Fzat|=@b@D<FFGs|CVXqx;h$#`l<)`+9iz(0exT^aYTC<0Cqw)<SH0l?-IFN6sZjQTFm?_oCAf!o&!$AF#`_Wz>W*4|J^du0{7LLb6{T50=cd>Z1<c*I>wlK%*1x3dJ3^4#3+<TonKgvlJ79h2J=>f+9D(-3Tbd`fxF~#|rZo<0<uV5vw<-G}6f;tTj!X$Z8(-w?qGy1mgtYiob-=UjRQ8t?9*+egoZ7XwSAjI;bdrIQYG`xDQJr3$`2k~xh53~{o7#;uVuK86%6wzJRoQ63WVdA`t46ro<T@iA^D}EusaK~F5QMd%cN;AWRm0QlCOhAAkZvl+AwOug&IA{{6EF{YV>WT~mrtD73;nxs+bPk?0-pU`6^bFD>EFTg>4^C4>N^<&CfYvYW6zE=r+x+#J7JwY;c&yDR+kc;atltOB5a9vYmn_uLWVjW92rhd=6ErqLhCl^+HkgXX&;uNfYXx*`5qKJ)B<{7@TWo!5-PPAPL|h2mF93FuK`1b_4#I=$T6#$lW~88`F3IQDtf_?U$_9+PNs>|$GE&(%;#dk1;0ZGTHvl&P7`>pHaY*WSeX;8wt=Effr>mV=HR%JJc5I46&;KV~aT}_ap1<AMU}=(aCJ8R_F|Gw7(?)%%z;YW<#nPWKCcUCSWD;|bj5oxtt%r~Zh2p6Ab)EOOQJ$9oWK!_7UBJ->B<!i`(Qofrwkbr?zt_od_e{1@m}{|*#L~9Oc2@2aHRaIQ>}^2~M}UEJ9tJ}%;iZ6z`nH?jUwfHrAtBDbct<P_vU3kh1Y+OKU26Acnr-hLdVvlVJXBr9|KDe|N&TqmL|m7IFvZpwpKF~CA9E3b?x?Xgo7OQ10m4w6Q%E5~<e(nX&}hj-5-~$0GE!JnC=7EM%=#)R5{O4M1K&zoG9U!KTCT1vF~Pyw2d|eJ<23644fhF_kXllb(-JZ_SZo9U=uc{y=5bC3ntAZ4V?p+2Y?jfW{bEqH)Ztzz|JX^NDA35(H|4E_cohyQbmOdjCN4P;w4Ww;<;(}%;d*qDjF{Xg0+UR$>#Aw2D=1d=X}`|Bw8Et)|HJ)ylkXPP(UNgyCq?9CfJWG-9LcNm1H(yZ9T^zO_hC?o0_ElcaS2fmECtuyldhy!Zcl?j30PcKc&_Umiv$iiKp%F=lW&9Eq4XW`_K!z7ET%r-aRLrgT*e&xhW?^J3_9A&-MU``;p%%oS@uxLmUcCWn@*q)472pf>+BHT7hni|9nMr66r@rAOObY7VH-4AyrXoq#2k&7g#!nwB~6J*LwOF|cU<8z(%B1y(6OtPy8wl<XJ>StLJ-H{<KhSq^ekGgPYUNrh~7miyQe~4A&C@X=>%b5zyqizXCaICn9<tC9|#hIUrI<9IF&|ybD%Mc2sEa|0mqRcwv`N!(jdY63oI8(e4=Qjd%q#kxlw&t7>As5F0D(<ST@mtn8cZM`D3|Cf6-_b^~VG28o69$$L6xsm?^D$ayc*Mx1I7H({%5PU`j3C#K~5Ycv&4PJMN&+h(^Aq)gx>xOpt2o;1(OQ(x6uzvUoBQSRCfXAe&`lF``9vj8xJ76lEPX>v4$Wf!9DX(6aNNKW^)bIm}0rIW6xn5upetd~R`L;|<%+q$8SSVFr1mq%@88HM<4aJ*gRn3*{Ls+2C?hJ4EF3ol}Nbe-I#o49nDd)auJ1Va*#zhp|DCAr$LT$jrYZL+&Uilr4ojB`mE6#Awd(rBi+Lc&i0LHUnRpl=&nwGX)G1-0%ZJ#)Wv!AQBQ{bpuJFysV58S(qrATXr}xe?A)<W#&d<RiF|8#OV<}=+-ptkxDn$VqvXRq+mOnBRzTgRD~O*N}28}JTUmEtVB+p2Cg^{;{FAfk5wgoRd*AVh@mUF^7s9a8h``OQtkZnr>zJ14JaRAZMY_U_%7TZ8s_g2XJaNh2N<Oudp;x}ieK_SF5vx>V~z4`<HTCAa=;swpt(<0bv+!Sw7NirO-zX1TTKz26Ux3x+zmdUe-l;EBC_A40=J~UhN}{FX69!D4M2532sv{@I?iD#s^1iI(NaiFPIm9V`%DV#DIQAy!BVkd8M{wA&h`jW*&!iYMXB3c<z_#?v3NLh5PmQ-YSzdV(}p_z-}3-ON}K`*uK~bCcyCCnJaA&OT*Es2eUn@vri|wxqaXZ$B7s;U+!(`Hn)OWL;65Og4!J*cpf{Xy2>{F_#DEAc|56z1hv^&(P(*Unen5v;VL`3Gm;J28?A?c~lT;nAOScso72|9i#~F=PrgNtij!p${f}>wnR8hgB!L12kAcxTW1(-mZ;!YcrhX+L7Hf%}GoyrjZGBuVX#G@|Uy9gAtQ%{5y#B~{hk4<<SAln=>5VJ&c<Yy-Q*B|$)J9C<hV_Zd)pDU+7>FIc$R!~||J~^sDUqX645Tcd`>sElTgHjLa&a>3<w`$ACYeiwR(eetlbyg>}2(6xkS2d?z6i=nRQ#QL2fosG00_4d7I?t#jJP>PW+js^*!Gh600}72oGJ1L|f<4j{VfxsnwNZwWfWo`oKR%x@#*R9xmsWOfE^WyzXWwJ4syYRL3T^^D0yqNkZCq*`(|B7Fr+{IJ75Xw^Jf=&t1V{oDVg-uIY<!qTm?3gRPf9Npj#DJc?F-kiWr{;l4bBGonX>jUif$D3=x8S%Vld-Z_A)Vx7Kpi}L0Gu3u`F$3u~;k?*Ki5T1t;f>#mk;=L}V0x$-s<JIDX}fNBIAvTwiZ;og*wndSgc7nTM3JhhdooVwMQU1KoH2Lz*s=&KO~q>_?4^WJICkDNyt`s!9#=rJgZMIcsu;i12F47{(Qxi3vz#8#stWkVqs7Ai5GruP@Qp9~?lC+rWa`4Gyl296UfG@6v&#L*VcX+zG%yqSC1`p^RoUp-W%GJ18Xc#VMCfh2m1Z_q>9xark`Idz1Gx50g}I12qtnc;(DTLq%k90>FjF@T`5XLJK8F2)~y0N*rDJ*xG-`g9;W5*>&0pkjTW-4T*^XIuvBM)Bj4P#SlNUv^Ve5dmp-lAYp-s<7xC4&ly312oMKgi=m;$OYtKBd2nzH08M`>ql#l>J+ksXOlS(dywS8!oU=}t@Swqs|5eh-($q$iN?EVO(=j2kz=Mj;N#~UIB|tZl(?J9XRnnjVO_vQ342Uf7j*a}2a@>8BbIv)-do>%2Z@i+~#sQkHaUH^!f~_w>AEb?Ngucp$FyTScP#;58LjP|g&qr2woqbZ_Rkkt?RA3q=c3co8{=LC;pb$#|itIyeU>i&Y42V2TXz&0z1cFoug#r>VfB{HUt;G}^90<q?=VOX3hJZ-$Yo$AwQH>nX;NKl?1VJx>1qg-5^hO@dNTm)C9u{!mfbgF<@_TW83MZw~Mo|P2a1ii=qQg;imAb^WEpg$3&erH$Uf<Brkc9Ta_gke2eAOpU&iL$=Z(<55#Wi|H#Z4$X$i0e;nKS0s4aG#W@m<sY)AVnYCe9?&Xn8b-7TTy(Xe7qk(7;qKvtJV*bA}6Laa?-ln+gl%^i${c+g%z-8Q(+EK9w=Qt~eDZ-RO$xeF3bgf^zAxB1>|NY&P>zF-+FSyAk@!vk_}q`-muEUv>83l8A$-)0C$#?Rh6bhpXCCd78^Sti1l_UZkXcDlKOmUSj2rce%ueQa2l-P|oeia2c9u;x?MGHFgt+MK(TqBJn?;or#HK*%7JM^LZ$`sJ)Bxe{Rcg&V6*(Dn+!6`ApdL0%ACZ#lN;vg-a@-8z;5b`=a6eyO>t*k7k_B*@`?Ri^nc;y%4wcLRHS+RP^QxulR(7nj|bdN-VshV!1@ZK#mbd>Bxi%xzg`RU2P8~ssxp|ojs|8wo=!vJx9~Nu}QBJiWNs#9~752^WR+?3T|ff5yC7zXEWjE0SnfgExDmI=q_j1&yAl+Cqs-(H@LT}G`@S|JBO<T31x{_ow3;{ijU{*&>{8Qm6;D}$`oT7m}x9Y&NR<qnwOn^`daA8-v7Zc?^$2u^LmDg87<77C2=^zBWZM<X*3yj@mx0shF|ZODbFVI1Dk-^gk#p?7WsnFf<3_jCL@6nI<B1M%fGG|FN@+6SH+THQg*rQa=oD*mnzUksZu$NqA1E8`t&jlVk`-U)!eJtTcgm!$4mdN1jPl*0^mWBq2tu+XwMs4dp3&Hb)A)lqWpH~9@PlnvcSoN;$D0B`E+h0Yc=Pj0`@<5eJFZ!SblU)`*ogs=`tB|)9duTZZBrfo;6y|K*tkj@%yyVLpC-S8_%b`=r5OdPE#2lE~_%^>Dn*kC{}j#XHC6Z1cZgmgGB)Xx+Mmgq4-j52Ly}bL!+Tl!q9wil=>l;?U{{^y+=SAW2I5*`>?rf*tk%jgAMCT@4<EkBDra#5Yqr~A!000gk0X|TgF7p2wg*9a5DI^`~W7qCj<q%v+Q+Ke#OW|)?n^<Ya7Lf@+vA0947_U*mCd4>-^}~^K1&VE=R=%#zh2`v7BM<WJ$G!x~|O0mF1c~@n)PD&oXvtG$=hH88*u!g-ZpdGw4h*wX((;;X{)j#o-ub*pwUV#gwNDNi)fi!OY0YzpD1Ds#q+buOt^Jkn$*vs*`^8m)tKD4ya}cjtb?+5_W@hkp3gzVRN++KPjV8g*hT3Ee#}UwqQX1F23NG0vq*d^b<7rKW?bNHzu8PR<fR0zIB_48&<vQY;2gZ={A|e-=dCed=s~Gcg9EYv)Mn!!W_l3a<LI!oHZvwE7gsnbyhwyO~on{^!LsAP@K>~4vy8m>AKQZ<*d)ne;Um!*~l@D7LvF`s%>xlmUH7dKTGdve0TyU(Z`7jl{{_C675~6A}%X#Ic&7!*(W(?iTxQP`!8Di(c+FE8lxH|4H`)Y%^3bN>!!0h#D86*-%ECZT%Aw5>AD}sc9BRJ813myQQaPm3~`#|Xu0i;UY2ZZz_q_SJ<B;qO@?XaiW7}eLUl^r8e*C3U_FUTELWC(<CH+emM&MgCQh7bYFlY^^MK|&Lz^m`a(E674o+heO*Vnp1ZMYa@+{gdoaHFXf|*PvWBFudWKbAKVP3_AaTCVj`IjL=o^P(-w`@U8nVR#N@!kBuco+u6u$N^M<WWv@MTeX@zzBg34r!D}IHn&64<3w1O4oHcGrPR`9wvFT1X}Nrkufuv;Suh@<ypXRcS!k>am+&}D@nSqpsb#j6?E+@DdAUH=D)7%x~|DP>vyHfiGUX1#Ing*ljO>9IcsJ<G52Z8aJf%@d6ufGv&zFNPE!;`NuX7kUR#sPGEXu&O!HusS5H<!s!~)kLARzg<t*b^rmDcKWfPnrMo|;x7Uh!3tqF>nnBK(Xn(R;$6V);-6DN6@Pa5Wl#I5;HLwGP<g$J$Wc>o3Nn>2@}%BKqE40qe!<P(%3Jn#w+XtXpl@OZpTmSr@~g4jiRvdiPiTtBS!;YgdCtUEys%y>qlnOwRs-UMh$DQ|k&`B^b+d5Z656kXrjW>nv^-{g!^Ml}AT|5L{1?>+erUdXlM2+D}wJBYDs*wx<KG6Wry!8RdX94YH_LAiMR<E<CZIjm~>?;vU)hum?nU2~NDUfNmd)A}5Z(S!c=r7fZPuk}aGL9Ny-MKen<5r&`LQ^`dVT2Qm~EgF=Js6@4ErCAd|0mDE5EFzK$MKbX~kCP<V9@ImN6^oDrm24DcDani?3=9Ye000001OfolgC?~HE<R=#3*iaE&$>`vu@32w9u&nvjXUXUfXK29TCsk&gvDh6$><mWir7rjR_8mF@!I?jAQsZN0PLTIW*?iS&+Zyf!?z?iXMl&F_T4zLqQwxJ4Aj8et%ce_+9mqlkryyEe+xenLhH{fqgGTP5dUNJ{{f5d$T5p+ChWmz1{aE(KPqV$;t#`NHtvuf>v$>ya*eR+RXG=mc^v_hCg(0`a%$2PFnTnBJ@fiwnh*{PBxbRGs}0+2e}AMfWj#Mz?oU%;Z$x-f96ADr%~?Rp1jqk`#fxZ3fB)L=7_mpy!Sft@4v|=#jMg3qCSl1vvP$xRhr1@$w!kv~bMFkfmdW#HDLc)O&!I5J1~N>~2%h~;83;enN;ZAEiCWVwzR(3^i6Eg|7=l-0L@=u<m;4_JdEBV3Ws-dMd_rCNl>C$mx!GbID;TwD(y{5N!l9<VPi@cqHQL3d0)%}JL};f#5DI?LW>L9>6G$2o?!L*fk9=%!+g6}(la$+zH-)y?HgyBsL=MWt5}bpGpw%SDYKm+CFl%@C6eO<P!Xecpj9AP5z=%7HF+}4aVoPAP%bu+GVru?gkRie~Klw~HG|@H)hss#dcC)u!l$=3!--l2|QXb>U@z%R=d67P*B|j_3cJlks=~R%;nc~a5E(2y|LP&o2sqxl|WKkD<?-Q=5%2@OT{wLb%WOEtC^LfDt0Z%B)Sl4d17v~O|0jqY$qQj#pZa&K>+NSeE%%_{MBj|BUtkJ&ppmF|#Tjb;=MYd7wBHWw6F{bp4U^B3^!@uc^frR*)4yzS!-8Zd)FsCM|<p~fJQ8hH|zPr3{H4>fH`W3O7gej0n96VYDN^wgp3!=?5XFlak(;XGD!Gkj#A?1c;Y&b+<^2F~Br=FlfaHHq-G{TpZ^w*pCy+sR7)g}$$R(V~QEcyeK{z5UJhG5@_aK+TEFZkWdeU8;@D#eYVL)X3C!l<-H0K}}vayw(SxL_8&h|`I4hmnZ4-;x3>BVL@&@y1~sEf#KcC%ztgV(P_H|5>stCMTl=cMjhhRC<wZLrjovA9l6};V*kdr(@sIt-VhG<6ME35%DV2;`!!fV9x8?PHcMj&wIAs5QKkAn^9xpmL_-VWx^yQaIa#O>-Z!wG!Y4Fm0O7b9%IWODUA`zn~BR>Kt_hU*oyhNhXB;tL<|!zn=34IQWJ#@M=$3a>Y_-q;o-w)YElURWA*+`TPBzVzvP{J&!qByEDfeADNC>h(R{>D>a_o^q<zRf?-`wY2v+||i2F*<)*U{E%F^UK*;H#zjnD@tb(EwdA^pnz0T^u2gIaFJ#$`8DN>hk6ZyYcXBgy;RG>stpgaMH~o;RZxXeIDFHDZl?$FWA)kS9KXEJe(dB-fL{o$^mxjf9D)zy6`^@Z%Ztg1lIBgmNtlIx+IYQM%2&R5LlI3fO8N)ExC#a1X2qCb^_L-HtKXHL!>Kxv5zCsGl2)FbE_qZ)X8E^2fE`Vf>z_IS?Q3n%soN<$Y2N_w*BjF9k%fI$)6Ll}-hCFZM4k78e1iU%G#BjKifAv-+U#&lrVYjf6PaLr5JN=1~Q3i$W=m|61ya<Go8GeG1iZOoyjHNRF=Bj8Rvni9xf19Wy1YEXb?449`pgkg}Eq4~Ar)qE6UDD0)S2OJ-QyNZYP9r?kX@_G{;`?gh$Bluifnt$xB2IF$djB?Vi&1l(2vOI)n==uJl7ZxW{WR;)w2M<`?G@W$8zYi0si2b=Pk8^Zq`0T$oVEOw`K|3~t+`c-Dw9#F04e%4GC)yHg57jKIs##Q)XCIr_QNgmJ+-v4*Qy{sZHVarUyGuhvo?j1v|Qb>KTRqn%kl3ph&COj~P5-c=Rz_gh?$KKimXr&ciE2=62+DHvS(VKXX5>4rf{oW;GNJD0rP8ueqHj}gTnf)L$J95Gb(tSh!8P+QG#srD&;YWJi=fQ`BafUwpdhil8wmCD1mc(+v3bvwEtu=qhUO5<CSqmYG_>Sl)EYFZnIHzk)kNGPucl0B;Ft_}va_o~_Hfi<o_5P%-kR&&i7lqXOruPtKqrhn;kaoOJys!!~++xHpwiB!CD7AOPLL3Jnyi1X^H`#zV$Vs>^1Yy9|N5hRo!td}|u4{{ygpT^`qfRmi_L>*Zjw?@J94;g$QRqs@;K!mOxQ9m=Zj$rU#=9XJAQ7t~Ww<)QV4<y!Q^lyMjk&ZN6kotv)vXxqsnr}q9k4}aGVCds4*%BzEY5zXyG{RTT+VMlzQZ-M?!sFRtBEaOkh`>=!R$3K+$8=e8_kSy=l812d=|p5>79xGc@=E?hcw>5THE23_C|c%&XJxI2rpTySnXXo!`|v3)h%CIyAP%P3Hk||p^xKZ-V2W2Pe=*AP(_`dNLQ>n<RJBWB>T^m4HC<S=;`FXEQCF}LMf64@skEhyApYkG89rIvb$R4oxyv9ez0mW{MVoc8L|yY=~{F---J*o*3K=6PIt|F!fIvq(-=i5r5>o)h7z^$6yqrG1_Vpg*z&H*=M#Y;&jLRCI~urN^e)n;=aLpN4i@q|D}a0;v9ETFv)TEXBjdWfb2Ec(#-t-hM0)d93HvXB#Up`kwqilgUDpGJ3<+7tSh$gl-)2uI6RnFYc9n*;(r$wW?tY++8dXnw&ZMabP4>rv&|uUkP`A3VYBK0^%GoxCSI!OKoTaP^SyRDdZ|wt!T8Yp`pxzlL0&xR8U#qA9C4P=mVTUNq*Ow6n+UHxYF^LdxO9f*v^v0s|m=Orxt;AS_RsJG{2gCj1k0L8=6Z*Y8@jx(oQvAj08$mC_7%}Jg!d4aV3jK2%W(%G0{!iDT?Y78+ruCVD+!Fu^n3#PYmvh^7ko6*g8>31Dg|_PlC>au5U*ZWVD);k*6w!)uK70aRN^wmix|M_qm1S0DAOlu~`sL&SYQGHjg>=2aARo>|wceYi(}LD<lg@(H!^md!9i-GJiGZ6FwDEgX^ZLyPF{l1lS$l6_R55HUvVlX2QjLiXMPf4Yn~&y&=tS@b0MFFbDHs4ubH!4QtZFIWNGUWzF##X~eWq!WZHj3+Vok177hOdyCK8byJm5G;!Kf#h&t@%+?j@2F+ecXTY7m?-g4<gvir7p+ytOM5Fhcc)L1af_LUOnygM;ii$z0;m!f?8n(|r`}fQ)P6{f}^SEM=FdqKsct4zR;!x6$WjnWuCW#^8bSa<)WXsz7U53s59|<tde@ZTM-2J1ReN$co-S1W_bf$CXwhpGkd_Zml#9-DK4k*qB#{W7y5PQ((PN@njdXCA~Qr#vQ%F76IhyV2^Q@dU8)SJWpb(%TYwT+MYbg?d{vgoE;vrt{4e|PJG-jCg0-r{Tg41yhqtMkpt7zZ9`TR5dIn(4Ae_vB*M|BjsYh8lJFRf#Gz*Ot896*yY>q9{xJR+mU)JsmDFo$3AfiG{Y6vypb={&MOT}Zm^of0pZ3MLca8<j8_{3^9t=U#5y3s7IVk%J2xUX&%Iq#gK7k6?dg|PViL9>P0L=yA2tCUhhT*G<afeTg$S1sWT`sEUVnP*YnqZM7p~ZIh*ve^yLU6s#9Sc1vXT(8&QF4M2%G3~NlWy9X(=VutvbSVuYO6e-sYeUPDr1=L>ezBx(d^m86Y9Xlfvh12Ao`$@$12lXhB5E7RVDu0UgN6z!ia~&I%7q!_#i+qTkD;rEv+dPB9Ni7D+A6u>wssS4v-_Lk0)~}*fqKWA|Trnu7TCyu+r%zh)*PhEM}wenDo?Y{3<8N?lKd|XycE{XKn6s6lNXb!E8>y_q;qz9_#Ny0i<c#=RLQn4<V=FvoXi9F44iU7#$^8fL^M1ti%J4diKfd%C`|Z#sotqBL^@qg|YBX46D5eIX;wz_RfoMR_4JCM6-wadBy7n5&U^~R#CW%eHMhH-G_Ta8em3ULW{{}c<>jgT^JL<zGLAS*1r6G^8?HV)vsg>1c|Im0Air-$BN-u3wj3?LDl{6CItMt4wMrF7?Yb@^$QQ&N04&tBdAUZMDu5u#1SZR-f7FX=UU#<5nJQ@t|On+V{vdt5a=qgYAapGz`0zo;6Rmf`&15?+7MyKU>9u=r7Xvk(Pj*68WaaA&Gq;69&0#?zj>Evub{kFU?fh@O;k&t8QRNGT!nXz&*JM!JLM5LuuK%ZbRoy=HV<g)QLGo7eo}Ru{XGIbCulnG=+jIb3GnBZ7kUvvH`F{L@po>7Pav=#!=>>qeRvOgA{y?VPHonB72!o2f@=H(=XIJ^M=}>Bj;tLDvjI1IEQ!&o+B_M9)bPa6p`awjjTVV4N^ZdfoF=ROSm0Oh6+O@l2$iv1YFy0o3wlv=SST!=03SGJ|EZSIYV{vNkc#xtja+QOXE87waoC;AgCL_n$&m!UOg<3DYZfK2zXz6ugyPf5U^BdC!1PR$7X+C+Z8NKlMX%n@)DtGl6e1_*0T5QWj9GK$E1r0ZH%u~EC_KAy*E0kJY+8!PR7>vD`+&NGMV16T#=XlbQe1+1ybXOlEI-eJa@;X!Lwk~Ev2$$738F5rLaV2Tvf38fBo-uL(FdfFbR%+jHZPW(8uqOE3Yf|T)$hPg?eb=*BPpI8k9{T|*9D)7b|aDdn$KS|20{SOt{8IZ<UE&X4#i=Mz@7EhSTyRXhj4-?H_vTT`xUDJ)*}UBJXeEr14f3jCjoJFa8MW_8;AvuM}c@-!&yZnLIO3G*k(6ODi3+XmxQRJ3}_X6^j5DgF8~R;?Moyvf{daddd4g%!K;1%4v9wbDq>|u0{mhKY$0e4%j|NUqj)+_dvgJ`w=E9^n{`n3m?N8QnNNB{rxA2@acvOmWTSOR<#+3bGgQjb#~;40vvzl1-U+2)I-2SlT1>UzSluK*vYF<dQuk~5%^yAQY)@xdY37sxU33RSyHMRZ!&JsI#^RWdPonGYu`E~3YxjA(%@v3>XfpP{_9GQ<o%Ua8bmLw~SX|lT7UE#cRE2E5lS!~g-SYXpz}0^BGnfezN6Qsxdd=47$PNtz0|x!`K`}T*V;XofQffUMAqanDOx(6`tQ{Rb^W=5rKaJ&Y?~DbYObOi{xy7<R0z;@Up#W&B4g%$1pwdT*&|t;vvaIkVW0N0{+?LfhC%l}3%Q7o=sl7Fa5+j2J`qZwH$0RUqVo+{OYN7lDTB>y}>BQMpPBV7t!q(@D*Jv2n#$l*Rk(hWykFbDrZXd-*vNI%p6chZP)Q(Y%!Maqo$Ez9}uZjRJ7y`}!4L*+ht1)4&;6wc334+7Z*1r)<BM)#waTqX#ubtbi-NG#%8d^@|!GmA~9CQUerrdn4Vi1c~cAtN6(hN43!yy*<Q`Bqqrm4d~SGmT^pTh=0XA$7_l2M(WT_NEBUw0$!ZMybg2^{94p>Wc5C)B#}w$DCcAtNe{p=8w|Dbiod2^`4AoAg#BC{<BQZUbmeyQez#068+T;$Y?`R!H0qFJ-(<w#KH@0f2vYSN+EWrdYuL%NI(I)bkG3g@q;fcaTvv7YD7*ua`a(e}YK8g*ZH7S{`IlN{*)zO57-x$4|hzfL!`q6Z%stWyML=$b!&e+|h8l6mnHmisuKnDLSmzdMI%Ik@|X;Q(7YQAxaV!XReh4;8{br5efYjQ6SzZ)!N?}Web8|Hw`s`!wSB@eQG40>M}u9JWw0yg-Mv8s@Oj4?kcl~>BPK^=_BP`3|O`UQnni>NH`g|S$9SHIT*S{-8U?1D@bIUDL`Y5s7ICdh9a1A#+Z7Vn|%Z?ath^8OvMhGjJBp&z!s0*F*(y=7=g;CG$d~OCj}uO$r~O1-Tp5edh!H~*H(?Xy~PCicWO{;+*u}^PEY$QrKHc$!gTn;_M@-_-pciFwOb%Tq14KmbjFXoPV)Fo4q8k>J}comMIa~u<*cZ0GYlV-YkjOMscm0h#mS;^<W&6b0A!)9kFCR)%ai+D(TFRqwHX2E?(v9Xct7WT@qCPh8s0>$ejAS89>r+~fIlo(4kH>$zM1upB<yfNfo?I2Yu9&i-{%HsCKYc8frO+2@SdjOrh6|2F}*yvJVlJHICg;a#Z$T5t+{xJjb};_F^0v~1P)VN4*?4cd}V;_fZnrB&p^75Gzd-{WpyLR29Rv^q(3X9jS6JBTS8<Sx$_h0KIpr8IdihhY5iTGUWC-qZ|$|PiF+kD@oxoOl1X+Y)Fh4D71#UaRJ6lXq9N9kU#(Q6xSMHs%SuOv6NoQ{t|OJY=$liT+cHP3>9MI4#Cm8Ldy*1J@814eTlUdEi@<Gfn?p!3tsT^g7P1Pps&gwng>6sR2g93yE!{~o9ArYQ99}^j?d0<0`i~3>c6uf6t{S1<8Zy#ikBp>yHPCp+MezqMxJ-@{`U#`dRBkQ_&s}nY<^pcCZ^t9h`w4o6voE7_h04YR!pxPj#eSn*aaQFDtYlTYI1sz$kh6NoNj2Z4lQ*p7r0R`&PglcSRxDI8W($Y8NOJV1e@Mo|i$CCPsey`b4VP5hY3X1((&xAJlGu+q9uv(ia-gV-&JR9@WxQrLn>vu>1180ncAghTrO$*da8K09BF`8RS~}XXnIQAl6o6CAZ%>oNkdBylGU%m>FG?HtBy}8Bo$wsMF?^1J^_N`(uClbLkF)|Cw1BwT2%>lga|aV1?EV5gzKvLOSS^%ucQ2KTvs&O0S>W?6kRh4C!Nq%OZbjiH;gtTjSjl964|Rtve7M|yMQZH+NBiFXV}imvemEf)RN-C%<C|dmPzG-JK9`J`4vV+R?Z%>*&^^1*mJ1(DIGN25^|bY%dP?={jwq-D@nww7-V8!2lu4yBq6o1()j51Mlm~*Dk1)&`k9IsmTuGp9r>+{HuQLoC5oJ7O&J{gjnQ+?14i2`8?+F+vK2cuw9B)XrBq`iX_UvhsN@XUq=6>Z~h3N;NDPIw`o*aqxHIjvu^^n73TbC(?fHrn#L{;JzVFVLYwf?|g1ZGCm38s?KK=KLgaH-&3nFwdi_N@XPpz~nbuSlLh@7|?bhAgue9Z6Zap5%it-{?vboR;cbO!5|rzY51Z+T>3yE--$a7{Oy-RDcJofwWfHFg9ZkyD0aQeX2KnZTr~~`GI&#x0Zoq63uoxhWvv#@bEN|ZD6ao;*xlNO%6#b{3dl;fqY|xxO`25?)QYg12ykneO>gl`x{HS@eP`3cgKX@(KutV@qd6&)89D5X((=?D3iNI$9Ws0$|NvZ=hix9@`H7;H9KmmZ7Xij!4&}f@U#>!wC@RRd}+BD3S;0fQFs0JO)T;EU>#D--6xTy9P%VBdD~{se@KaQO*=qOCP2oqXk&W_weOasrh@Mty7C)F+jtcX+KDJp&cUoq>(Qn;!mwJF6$3875F9Vy-u1e1WhdEDtI`o4<_TkdNjSh=n;sn9sHyR<!k7xDpy6Ib#j=MwJU-MRdXKY!+*Iagp@#TyXvCCN9TD&072W+1pf|wgjI+O&qXPGdi2825>s)}P{!*Wp)i^3+jv50Sc0KJBH``T`3HLGW>3MK9+?Ii$xd?QT{go8-&@Oi5KO&WzI40G<pi4MvQ!Dh579?!@J65*)*bk#T26puHDR?DeLm;Sn_U2uG%CY^*PD9REwE)hGQ%Pvc0V+U=oa)FUes6$LAr+Ft%K9Z!rUw1k<j!7QHK527Z909&I3`}3G<R?58Bawvj6v#U1(0V}8~E{pGXd}@SetlRJRP4}qC%M3pvMMVvk#Ob3ygbv*iK2IM(AF{z;V{;Qi-U*jBp8gOAMtFA;%Y^m!`a~s~i2J29gM?_n<m2M@DlQ(%M|$EdUK??2Y*)VS!=TgL>o)2jNtw%TQZC;1ReTWJpnPR3S(cg&5qh3a0{vDwqJmj+tE!bw_C7BdaW1W><qPsh_<D)hQC*_mkWy2($DNWAT`)-5e14UbupBB=U+@RBJ`)%@ifuSDuP6T2{eXUcC?^fb80~mpyUI62k!na6g5(TTcw%e{7~7thSD%(&(bqLp$wvXauByM|s0~zZn5+g0Co`*)zDo?`B9Uud5NLvQPE~io*ybTmkQu+;ujPM#UeNc%;b?onEtX(TW+++;a&p&P0{smoE@azxa$p;0+%X3h=q$%c#}UM3)NG)G$l(jU0DJz%V@2wQncLXL{xj^NTQoKL#FUi@&iP18UsyW)%0H_W(lr&M6=51>c0HjN<C)Z(;gm;?U4Jp%dN{GT127zrGOb=9=c*!ORp=$RIKEIF6Bc#VlEn>mc3dy%8Ex-(<z26}p1(Fe9oFFPhi&0woq~Y&1Q;fccX7vP5l$Yx-kGTWBbCjtH!hwHcklD`U>^*NT3))_fItWKsD|40$Th#uR&9EpoR$)N>_ocY}Uuv}%_Bm(L&LE>Ay!A$^hFBBpLQk)S;CAh3J+0-Hk1Nutl=9e^0RD&Ecl95L#k3vFE7Zp=SXxUj@%_+>nTmJ@v?)EK8~o_xHwU|-ufX5(LrzT&gq6@jCYl%-@An^}p&<x?lan{nlsGa2$M@`4%xc`!6q8q_St`T9p2E9iDD{(lRNC8bgk9Q2v?p8=HDwCR<)+ur_W`}g^SOj<`Gq&E15^?QtvK(jUnQ=e;8iz0!VGgltPUPi|9@5u7NnCF>@mcn8u19)1RZ1-fR3@o-%bMIBu964=0C1+Cc5I3G5As`cgs8MT*!uSd>Vq41}V86XOR2g#J1aaPxe3<1rR3BzoZ(RTe>__mh>_oAJ9<QPy6D2YZg+EPHIAc3wk!kecHNtxlXJ-Yh!m2UA6TOe0vtkL8=o<b~vvL^A3#jx#2Nx=FQnVK>QLt?aIU`#x2g{jIT7CNJbRQcNP0Uzo8bG684q-uyurexuMeUhvM8xRG+jwYW2m=-gP?r(7Q;m%4#fhtR=P%Cy#Yl22H+4@#b8~jaJb$6_sI<lKP^)Q(o<n)G#b8L8)q?tNV|~JDg6RxEfgR<dHJj;U=Gt!6*^^$`azwfCtNpUS3j8RZ`9vrm#?$Inzjb{mJr+rC%5UdvCW+3)Sukh}0b=XOz9U7ZVkQ1V5p7t2^UHzFlfMS!BiBUNE}I3X2>gyT&^5DP&^sg$Vn*62a;OA2fS?+V7F^zkYDp1LRE*0ziGwCl4;+rI@k1l44=Q6!jl$YIBZX2co5J#@wY#Wx$)_S;nXFr{`23tw5<gwr)7h#IM|Z!?y_mq(jyDdM^K`Dmfk51$=9@f+S{7@HFqp@Tpe`&F@F(D#mDLM!-WQnkYY$hW0qpiliVra@Q1FK5XRibLXm0^>kA7xoaWa=EfSQBg6C<TBgb?7d98^^lL`~bt04(9A7@pjFlrw<kZ}LCV<NTC56>-grfiyo02nj6KepBRpalq8@uNM_gEAAaoM&u;1k7BhwXHk+S4vE8-0s>K@Hai0TXTAL-Qlwead`O{qHyl!>2RU!h=Lgoo`BhEn&KCtgiyK~TxfW%taWLFpHb2uKx5E@RXb)nH-!38s;gRx<T*@;BS~#1dR^(g@@n^_UNJR2K)B>L4hUIQW22dey40wV3k;7`*X`B^OiO7;pObdn9Ax^N$Hx~M33P+h7A6$|oTRPhl_i4c^5R`;gv#%F&8G2LT!^ln-1M@_u7~1~CLf!b4Cm&<6D7f3b7~fHk9&vZZmc76R%H)2=QDfYDE1$xhZ9<c;K!y4t%UyG<=y_r#ILbKLS~6(u{VZQnXfrO+0hhedM<4rj`q+_Ao;`Zh<H6Pd2e2o!``uAhXeHsG3Dcl%VYB_$F$)Je5!0)2)|?D$+^lR@Td^rX0T^J&pOBDCz4~~PG`)D;3z#4_mH5E3Dqrs;xh=8ByNex9Zf7xN#HRgnk3afvvC2?+7p}?mzM7^5B|5mZ@@~L1jWKwlt#jh0P<jKn8e-}S62`3gq9k3b@;xOMB>4_&lIVaN@%Ykg`D;+wLI9dF`jwY>OrDY-k40R`lK8RaictfT#E}lUmL{=`jclVC>-BC4M0cOanIYS_cO;3$+5k!N#exEY^J_rpxC^|Em~m8iBO24udKika?2Qt$0eo?4DZbWDi>hTh_vyFq?&xqTY@?Nsj659DEf3A>^AtH`U)V9sU<`*wRWFNL8?)ef?v%#K;WQ(u01d8T=Xfe+hH5W|{c`;oDd1WdI(>{bdU$L@(!7v@5+@39;yPh2U{SaMWIYu<F;q>x?w&xmuZHF|NhR%@8gASEipQjn<C;on=YjX2qkIqoo7Vh^mlo2u)EfoH?J?9kq!xWYpBQTug1*O2=XHqMFHAYZJcIzXX^=i`>*NC;UX$ZHshh0U$sxE=BPLt5KCEK!f^0hoMfkpO?0gQNKHMmoC8z>nv^t<o5@H@3{P4=9AA=^c2I$l<^)%cukDRXI(P)Hf=gz>ed1rYHY4MGBvZWi}i8mVcn@oSN`*=pO!!4JB)V}AJ^*G_W4aA9`iJ&_2Jjoy;wXH@btugv;=pRRJ_Sc+e55v+I2DhR5DQb*4n?Zx8)f1`xC+cbf6eSB7CAdxNDVa+hZM(t9_kyq@OcFm|6Pn$W!Mu?#=m5jkO@77ohg2O!$<BlAG0prhGdrGBJ`%eo)?t39qL*7tslbGJ!bW-?bQsLDU39C!hHLZ;I>+Shk^?SgG!QWXC~IR|uy~IMNeDz0XpDi>ItNtyhM-k82IHc81PbON_g7+GfaC+w>pK%zR{*)j=6as}DjbJh2MWdA{R|2mgO04nQwl)FbQyYFF&EI4sq#KL2D7v3+>fKg>S)em^3T+rrRp^3hc_}_5wiBiuWlAXLuBJwlKS&U*8RZAU05}LeYqcT$0d_VE9$^kDM-3uFhV+1zKenhlrbzp${NzKush2bf0%35L0=juNEBW2z@*^39-OP$W!lPEy|l~*7A2kHNB4iG&T#;YA-~%)Y0y6P*E}NJ!ExWuMI3EE1eGzhm4T0A&9yuAk)72+tx95;u^6|OAsRAbrg#U~tT!q0Lx$rK6lMV~A`^&s2C6bgN*|5Y%|sRuKb2@Y(BXw5_A|O1wn~n*PMJaUcLeN#!uL(arKQ*V`W=e%MQWWo9<O$CR#2;3wgO~;I8NcPl$LH`)+kQz0Y{#-?XC~~nyPCpApvXB*BZs)lnG#VmM3?=Y3K@KDG!q2xrD>UmBWKQq~>F$WapgttH*knQHTr^g6EFyfwpf?Mq61@2`ea56JQlOE+-ot8fljE2&m`F@9uJw)eceI4K%*b^P?R`R9mSK5M3!DUQ^vtP{&E<O^)m@uEjQ9{8k1TnsUpfdk$JE4-%U4uj$Z0#LEm3r6am4&Cwq+lal(^pb_10hi@?Aan+Ky6u6QMaA0w}7hHkF4ku=Hr%@JO_Mkyj{txQY{XgzyIW*TpNhgwoc3Bl&8M&eV#qgR>gqvJo6!BQ&YoM@V%F<rr(e?Ju<QUKcMNCv*+tit-qAHd~oFbTtDzYdR8vzB0t}%lYDGvSs;Fw<mJ%*_Q0-y{{1(;DMj<qmrg3`N`WyxA@9H}AHlt2`vgSAXd^hSlPJZVro%VI`qL(rOPIcKl92Q^oQeei1YIe)P!ImF){8+>mPb1ApuDcn3XQ&Op&t~Dto#|AT-@o%LF9q%f&T8&!UN=|9*|E!M@=^OtQD3_vvu;<g#O$?)RN^WoLAWJ3jK{8vS1xmKcS-08xZFeZnPG-be^k|*anq=j)A0Xola7IhZ5Hk|&uL!k2pO4i*ie*5ak&F!XmK+BIW`iNvmk7mc2R|b9XcAfsgnW8si{flCdo_I?z+qm1xv6B)xzN!CFp1bwUsVf6J_Otj<Y(F68;VlQf&p&3I?^2<@#PAzrgORRasrp&ShqsAZ0u(yDUy|ZP1PFGTTfl>7kvI8)T%nX>13vyhGe@O5^9u)u~%bDUkiEc=J$*)5==Yng0OjP-eq=!FiBS30Fmk-ZYd+_3My|hu%Z84kj=Ia$POm`9DTwR1R$FlZ;lk^aT!cMV%SIh$6!mhU5=rIsh~hnOPNcfW=t%txLc3FlMj?<U%5BG3Mz2JbT~EG6MI)uMqr4l<`cx{3^vHE&ODf+XWSXD$2tJcoaOKaoD6HJP?k0a`pz>HT7WBkSt5|N{UzQ<D(&NYCGZ_jB)De`C<sg9JitZ>sliFh7MBDaecg~E9gJqHaX{_Ir2HT+;}fgI@6-pr5BH?1ZmwehgdL0SzvM<YniK;<rh~G7IBnXC%m9k$w)r}NVNmmxj*NI~5WLA2Rvz;G1qjnRHpvZ$w~>zoDw}P}`9&?ygxQg}19PZD%Lt0p^EG1C#TTm2NaqLDsMTKD_~m+gLDAo8kW-<ZmA4?ksQUsynhx?rRAbFI34;xDeJ6k?e(5v)laSzbpCJ1xyaC7@qn61GH7!epOBd6nPCI<(-=xyZ^qzZ)nM*kpWE8J8ZC1iS4;o2BM*ys;jOr{-fIv!HlMO6TyUe7~q|=&?QGGiM>5XOZ%H?j174Q|Gf9fBf>Y~?i&Q9S?2D`)X@iC$LmxG!=w)-hY?K;+L??8#|ENvA~9m$7W1x5o4^h^>3Q)GG<P3a08VkLA*flE*{?{y1Rxl{i-nCWQ`-1IrLyKTRLbxa3eU}>D=X5v$pKP`;R+(4lu7gdEO&su%m>-&HUb9`C?`4%!pT1>&*TKUJO5+xg0itMfu?23b7Ck!$&4OzTP_vB9w_^<(Em!tp5Oo*I7a3<+nu|!UE#fl=g?izJHKu6@vV{Q;U<i~#94y2cou^yG|IKh@_Uudguwx3Y7S^e=`mVCpBxmAoVI*(Mg7udn;GjDe@;enMT9_u*Fg#Y`aVz-i4$9gY>J*<Z#gnRT57iluYSBNe>&8r(;F0v<yA0s>+m|QyjZIlJ6r)(gk-$_3#BDc43Xbl0`cKt?7$O94U1h+m|W+87Z^|_-FXbhJ~Y$j+fDTBHEof3(W3JF<9ut(5DJUIeIvWX@JF2Ln4=sKYD_XCHI9!kV+R2x>4Jh2f(X(hRL$)-2*<F!Rvz?US#8f@Ovr9#nBFQxS<O>yeD>FJ#W6?hifJaFm&xfgDP>cx?Z;)tx9iePMHPSJcn7;XvxbATMA09r=6^7JI&7cT71>&Ee3iES@~zY_-cN2PQ?fEmZ@Pyx+gRL=A>u!*Y<gWJeM@y5&ZjtOVoN-eX`J|`(?8B`XJl}+!^gw(rN!5+@jsovJ6{Ey1l>vG%~UuNzQrm3SrNYZ`S0H;3b1jl$RoOGIuBV&&62=?IqN8;lCYYeTPzbRr}|B~i|qM`ga@D!y2L=aY~9Vm^Xf`4uR1{B(1J_Hmg?Ss)cZGA98%}A#?`C*41V#zgk<vGfcJx&?*jo=Nbl2%9w(HyeIU}$FjpBp`_LkOU8+<?($$1e(@X`qQ0f3PM3-+MYw?GOMH#^PyYWgI7RsAp{5_du3yJTlcMO^$t{)TuCtd5G2BK%v-x%_WKqkQKr%YsG7@ZrRoBkwzYWxT`<>cZAV3J2{{_(zhe_ZJtqpad++n3$qHX_(v-PF`9^nB>I0@>yZmIOvmWRga);5o3&ygLSvC&ILII;;GDRaW6fCwK#&GwpFi7uJB$(>1(_8&os0Fqd!H%cwal`s>iPl!R~^nh4P;Y+42(?BEoF6QkdB6Eu2DJqw~B!qVosrx?b(AMV@K=00*D{h>^hKNn#8U(9a8HJX(a=j)e`If1+HWnLopwkNdk@MV?PV*o3-izy|zxsmJ8czR-7!JECZWYXh{@1=f!HswMdlP%l!@J8ZAx+<VU#&;~F9PCM1SWSOBdg?cnhpQ@AdIV681K^#GmCxLqxGasE|gmx|x!YfhwLtAYXiCQV-^iKGTH?%^q|M5+*EkW%stb*lGlvAFyJ4U7nA3*Q$<rMc3wc;pTLF-0+LSkeHQ?2!ji<2)yu5Eu|u_@p~v+=bGUjy(RavS<x;BAkcaqv>{!$dZe}_$bS#GuI})TCe;O^_Q{_11(saw06_si7uzsU@3$GCQ{fZM3fByowOap2t{LVg#6qs%o)u%qC_Y~eF{le-cZvM;U<z{C;|fyn%t*<yA$@OAnu!WSWJdhaka7=W`n`S!#S3Z8WkRmkok`S=bB8A@oB;ls>C<do92<HHq=tN-W^lenHpg>>`X70_23^nL^NQp;K;M`1(>)Xz|2%k5tOXan{?CZLgT;KF@(vTfQ8L>$ZF{1x9fMW3c&^!32Fy`v^Z&qB}i}X9iTW9znQM1q8^d{utqD$3*Z<p2UC}*)g%jX-~(<GXwjg0Q+e@2aPLTI=6|AM)=|k~f)7OK`FyC*HDs^{ZysHeQIbAAsOx5Dqc)pP>!+zVy#tUnM@Sh6@AcbEaeLTcPQBr{?M?OpI}nZ;19HV1S<q_cNtR{uzb<DC$^djLvck7sMYHD^PBjPPSGfVVM_FM9!8tYO*%@DWVE}Po8nEdv1Gx!r<i>Oy<h6T<>quYu2kl9Z%TV$$WaX!^jddV~b8u2)O5PEHTs8D6#b|&4c6;CRVUJdRUvC>*U&WpK#dj^4y{urZplLjHj|S|u%w8m{)nVs9H)acdEm(<9uLY3T!j}ec1N@HVzugdTR!N!7^0g!c@4o4`#i6rSdPejh;3}y?tUW6CF!Elk*~AGuBQz$1b(M@gy9kW=8eiw&Hs{Tz_JJ_o%AmOtj{s+FA*U53mTjz=+XTxqMn>xK{=Us%Zfj;J6y!r|f<kLBK$Z(LqN;WyWt`CxBmpNH1QQ3gq3$r*ckLfpr`nCB4EQB?j_1^sPG~+mIZJp(Bbd@6A2Xsj$)wqSX~*7$o&j~VZo=YK2;{d&Cu;c8cRAcK`A?jdk;cd@DRkeFoz_WshX=1BnPWS|+mRceGG=*XVpQ2m$+U7nDB3(uh5X8o6u7P$)2fyo{wRrH7HC6TswMGSH{zDKKjjK?={mS`A2rocH>uw31Sq&JoIupCxX!N!7pIrvXx5o`!EDW)3*dDOq@VyDsC(c>5H9Lr9g60B1h7`CzetlZp&5}WY!WA5LEp{1?ph_>l{)NHUj(qaG@=U7Q_jyTKOSB#pCn)IRc`0Px@|z58*8A|7`LU~!_=KR3vD?KljQgy4cvB6rM=S>Y49M`Y(!wSkDpOsRW$Dz6Zkd|BL?y}eZAv!&3pW+V-|V1QmVbjhHf~4$vpeBU2d2({=eAPB;nByDO&*qd(ksh$}Cy5&+ib*Ne<5yl?V8~b(Glsei7st_#xhH*>wV0jk~|WS!4@W^ZcaAa+B-(G-AQS4R_|Br_g+-wO8|z=Qq`iPDhv-jN^wsQha&wWEGdeMsnQJrR^J}P}oDIC}FPMN3DnS7Lu`T0G=L6CK;U&srA7numGaAi2*8dW)HRBJ3W8V<z++(m#BhMJk&B4JFTv^Uk&^EzQ)kZ<j~8BZ)ND}hJ~Xd2OA?L0*o2NqL6=?M#I2`enGU3mugryZe$&(Qj~}?#YYqs?!$%iSx6dd69J%giqV}v%!Tw8ELWnJ$d8OnBRB*ql{e2;Fa^bmw1?V_g)uwvG9)*@pH}n2DwH5PiV_6O=ohZ+I|5h4i{qdRd_Ookr!Ze%E^XyV?I%`w7R1RK*d;v<-54%|#0WKbwQZW{siLk5h3QRlav4ca`iH@x#_ASE_CwknnQTWacpDHnh>tHoZ{ZU<dt_nSY&~i-6y;q4kA65d3j2g25f@OE=uOA)Qg0lL`L(TQnIGT5>~^{;nV)6B-UUS14k9^JWed%TVum=N{6sp+_hH@{B*BYq>nhASw0qEzR5!N$CCk<v6Iwv2jwyPJ;muv6c{Nshkz_MVLEPJ*Mnwzj2rt;4$d=^+Y{>yCvIHP3uqsU(uuH{tT|3sXX`B_ax3ALE*)_Z(NV~f$A__LDqp&OYl>U^?{gmJW_5s=f1OlCDzzv>yJ9lAjS$yXxI>&tdxAdch!@^CK>3fVRgZm;KGC3I=92U-dCp38TSxLJ0-uZ+6@1uiHWRXl=7RZ^Jz;iisU6=IMA=jnQ61P>|ESrU6;&1>|oZ(;q_Ke|RB|Qn5oX)T&YvG~On|aZYzyML|_#(fC%ks$=dEG92?+2gmbI`?pF86mAb~F6<;OmENJ?_3cDY^Fzx831xY$=zeg#O%<GB&hyE5B)UGQxy!aPfD+ANG^cvEzME%K!M-eSEIv!x$C3pQfRc@WEGbF1mXu-5H#F*nR=VC*7U&_%1pq-#-r#t1~h^I6O1hhllDU8c`P2;gwFQEP)A$$wi5haGI-0qJ05Hd>B}V(^^F(gYvNvnx+^VN#_QD47Uwq9luY*bb&TPosV_7Sk0I+CFuZRrjtcoW7cA$$<`c+IOwP~nZ-Pv5%pMVc|z1;O%h=#FWT%}JRC}zDh5`Wa$_(_lL4bb)1)D40?3&2Lvwx0aK&v-?0wIY(8%;)a*R$>g*4}=0z|dCE*Kc3=`lIeGjTisJfaNBg6heAOUI;CAPuB^#$YZW2BT^Y9n-YH!(J<DK8VjjdE3Nf*mBD>hWa2NOub0!B_J1M3&v;WL!quYANWVL0mT7P=ekJVCJxHuWI8Ma6X|nJB^kIV@i6Jk49SH~la5Eos^G{G_WOs@`2bA?#lE);-M*EvVTF6$_CMz!{FtCIp{cO!l`cBz^7$$lfKYH250N8yJz+U2Of)pOX|vAH5EFC*fhl$ZyTc^%icSC(i;=d9M5QfU8cZYrr6qQOSV|KU5DgOzlL57nL^&8q07`=@$>^}(y_NkgI{EBgd=T>E=jX3sj50#$ZlB*B?1%FGN_Gk3KU{uM@<aLDz2@HU6nZzuywA=4@1y_Y$LrhvV}m_5=l6GU|2;o{lKJtze(VY(bm$~}@9?`V_d5q$l+FK~WEkOV(HnH<B4m&KZ5>K&xZk~T-FG=ge$F6rH>kXk;VQegy{LpAm!G%S9yHNXzi+c7uDc#4941A@!^VLt3+Bzt%ycNbT~V2j*bS-KfKAMFyBjkmDOWl(IzmD~BN*AL-!}W%5-k}&Gj1a#Vn!On9Awh*sF*es!(7YYY7}5j?75CI)MfOsv#kh;M53kw-7dGkA9VlRBXb0WMgap11spW`#rXU@zV~klyPrd;-p|FA{ZL(eEgioXVN|dm5swiEn=YvO0-_!Qg8`VcJSnC3Wz-eZUG@=G-WWEfjAP@QUE0<sSP;z?rX$sKa56Vu-m<JvMNg*D!{i!Il7&qo(W+=()bZtVUDH9w$L$RHP)t=5hl@)S=|pLlGQB902nEA%?V>@`M3yGHE{W1RpyGpAC~Ybh2As?Wg@m0#4c+*GfeC^#`p__#IusonN^g5$Oe?$7yKEaG9gvU~-2tRxQ?U#>CL)}JaA+)xb;eU|RIYWyqD_k_6Qd$X2I3=dpTH8)!U8U6onw9o_dcI}AO~{p&--I+UYC&F?0zBq=FPwR*9@CA5I*;OI+7iOqFaye&XU%1?+u+n<IT+P+G#8--b3t$H@3TkgpXxOi$BB`d!E~mj@>Ww(|B)))e@0iKY}M&exh&mmk$A7Y9Jmm3_aIq`r&iU{1`m$oME$DBvjspLM>gdd*_Y&xBfYH8tJUjxZV(rjv&dMhM|9NC;v6?L9XS)hk*SU65?t!A7^<pN8jic78VQ^47=S9K|yiuA3NIt$+xdpB0B7ZglS@8Vlz?E;r;iCA?Pr&<HwMhKfb-Z8W9_a1_hMo78DeA1a6`wSnk^g3d%c%)lh6U6$=9<BqSg<8i~z=W&(l4Mgw7hvJVvr2soTb_{W3I!`t?Va6q2x5t*n^uUN*Rqo655LscqsyG;rRlmXg_Kz}~y&I$|N=toQq1H%9c3kJsQVL=1J;gjG^1Tz+Pp)6DTfEWhG#f4flkv77dMglrGScHHE%<2Hm3)H<aJ)?%vXp%;vHd0c(5Z;>>o18b-E*sL=x|>@b!|79RYFQQQo#0NHogSQw*x0fx>otALK`O(^@U|$=T&&haBKMtb?BlWY=K^E}6nJ1|mr1;^(xp1lKo*e1RN4*>4{3HP11=GF2d#ruJVYp0i2>+@0SLit;KozcGfzBxF)1PW^adbcVxlG`C0at#NIVq^k^AkazD>&Z{<ez!{&w8QQXLs<-Ke_qHJ~h)_Ld1TN*yRgd2dt6tEs{;m2?!QwL4c;L5xJ9@c9T~P*K)a^$&R;l!Hf{m{~wOq>{o*%cmGq(QcLtd(<RxOxG=gbw_GuoNO~gO|#7_wr(sz8V=cqWF}LKIq#MFz;h&_TkCsvu(|WH{jr4H?Jqq_jvx#~L}8>O%Y_>wniYt%S&@{aj4_sj;%K5dM?{>Akb(A0FY->UCFK*fKIX><C30vvvW|ihb<VTSM=M^`=Wgu$O<DKksr%$2)ZM8vh4@p(BJ+i-is`FDI^BAT&CF@@a_gAPtIXvB)3LmAM%A^Yda8uEkCtVvHo~PDhO{P%Whu+DD2%x(W3DL+f_|$=SeA2qZs}xVrWIDH5aH0UYbq&EjW8*5;%KvyHo~L<l#HlE7E8_|0s;jj17a8;9ubH{B6&2;qAZPm<RXg^h>(Mn2q_j(Atl2xnqdTi0s{j;A|nX`0`)$5L1{3T_^44{@np!G?o-VUF$UrDB20^=^imfc75lD8J=oxbB2K>KfOgk_7v;zgSy&~*SOj^k!E9lisIt=NhqS2foI8SVv)Vtw9ij;JFun1$J5CgenJ@8Vx!;5_EDjbCn3Nv(o94F!+s#!j07anUqQ5JrcTF{z*~yvJAvg~vUSRuk({w<4mZ#}yZ0I9S;`#NoN<8x6&aJ?_^&yuXgQx~PfxOa^)<A!;rJZpU=&DLpY}h~8(1q1lvl=%7Jfr!4XDv?@wrQd@ietdpxh|+ND&m}&{HqbgtYnH#lPM^LggNCs;#oQ5kr><rW@hV#569g6AoL6&F&YUz=(o3X0SSmGvsc9T+hzmvZT(MH1~rRf+X^GzUMk8Bmrhv`32|@_NTgR|o1bblh8o)SE-yO%oFITU)1%}|9YVkKqf+Lah@%$B`2J7hllEb(6>O!}<MH$XqBX-<#corMx-dTxLP0v-{!UVvT@!(t-@WySmr^fJ!e2E$UiyqHQQ~rpv6Fk9V<_e(dBc+fQb^&XZ_@`Fnt?zuGAo7#x06ljjUZ;#Te{o%k4Xz+7Zq%KJ=INv>8f*HnCi<W7UW~Oetf@{XxDl6CV~TxKp!xGbJB^+BtkjBO=Sr&jcQ}J1o(^{rQehK)Jj2eT2`59p3Dn+qi4ns9y#0uk>$j8z@|tn&CyiP*@F#6d_2aBlM09A;sZ%Tq<2y;Ld3ZZiBPghH_4{`QKP!3>R%@4pd32^K)9Ml6Ym<e|ATcC#&oB{3(Z{MQJhbTIVBa(bW2jCTdfb@<Opi4yfnBYTyp-9Yig8m?C0Lt$}SBKy{)O3QD>^A`b$6R+xt*fM)JW91_BhMu^d!-s(cPqITLH%_r|qhf8!vBOJt8rQN=32!cZocXkUEE6@NC$o!hWQmzuPsxYf{^N4Ph^A5l!coxsaaKWyG6AE3FCh$QxBxY1rYOJ)l}K8!~ST9&IpuG;bT`JzW7q<D=$o)=uT(oe+y<uTV<S00ONdQm1N`y+vJoaJ<9NsCvy4Bt;!;|{_5szBhUh{FyV4Vg6Qxrj$wt4e0Wx?!)K3YX4&*VDe0e5mo|oWM@)5ZaMTY*lE(Az*$Fm%N$wd!QqXFo9`CVUPqQFngYhU5LUW*eU5dH_ZZ9rlAabII<4lwI>QaUuuOTqwu`#3jmGPEu@u%)z`t0EAz^>gq-^Pl!bK?#5hFxwe)8_Ic!38r|Dm#7F7WG(X)*5V%1B?i=PghCbSZ_gvbT#Lwn$THfcn2k$(XAES3ni?VRGi4+ECOkGIPNed}6}o&Ftkg&2dvM-(lM+Y_<~?oNmOyG-!psq8lp5L8akqffeS#xmL$Dn!f)7dwDsO8$@nDoO-x3~dQ1Ta=FvFo?^PL3Q*=zd@MdfiOC7DOb`b@m6_0E*^`zniV;C-RLAq6Owj7t)9Y9ODBPh7tE1H=!ZrEMa7y@SbdZn8C*$+V0Z*FR#3x(>u7>f5uyzL!?~F=m`SI#UXN?NlR&denFxzO?F6V2hB6wFlyzhaVPPdW^BgLBWI#Evp97+rG&q6oWZ_1W;3%Tgk_)EEyjVhq11|&(ZVLH-cIIh0Mj6sX4*x&uDsw?e0XacJaNc??(f(|B+S2>)g7YZ1o<n)$JZEuHID7f#QUu#J*%e-sXiAJe`2_aeiH)G25`zR32GXDl&5;+G;CXi(i9%Z76%73L5zGrnke0ipTj(^~C;&TTB0)tK`IMCX5lfw#54H{OSW0mPyP=pr2<RL~MQ(J8Q2~$s;-vbCIC3MGRRGIQ3WNl<8cXWwkit@t&8mM#pI@Dd=Fmb(>r|^din1jGLz;cdqbjmoj}FoxBp-f_UKhC2!ljI;W{<AYWoDSGD7LG|4A34|tCE-{6ggmk8H~{sFmHs@_hqn8>Ex19LtH@CSd~x#$iOSNowm9K`^9tx!9Prk;|v&hrOUoQ(WTD>(qUIzY8YHjsN^J~NHn&Qv?RY~SI3ZMAetCWoieoMFTDtW-dV1qzz$v8t`Z|pBF;7)y)q%-9_312ayF<ij(G?UqK)vsVQid$FtRHz;d#(<XUwiVO~60618Yc>bz2WbI><f&b$K+#`a9~QHd#DMR9B_(7-2GUG@m3gulvG$?TZm_So%jo+zJU5q*OyXhGZaf)A|Z_$lCBvmu1d*ZJhzDQug-Lr}$x+Ns{qSsvlV>978tu4n5s5^D@k>#x;x<Gb-zEm?$6yU9-A!Y7o`o*U%)?#}c2hre%ujbf#s6{^R89q8i{Sz0eTr7%{N+d?6Agc@-?3k64#mPta3DD-2@;_l0<9e!)GL=9>xn#i9}DHmM&l$9KqUF+oQqaUF%Ta`6X~uBXW_j6D|{?j{Nev2+()Cke#0;cMm%#Ssx$yJ>w`h9BS9U*cm~IQchAv0<xg0DaW=XN{^es1MdFtApn*gzOpXRDt+7;{>d!#dlb=b%UyAv;oz`Q_U6BMk1R5R%9D$0KXqpDW%r(F19)E)S3IH`;ABjhm#T-)f?v;6OO@}hxZfP>}?OA(!V=?mYp>sx&v^#-(@?B$5%bc;kkRLl3vg06p+<U;<b5;T=n?MU`JhQN6qBT5h-%V3xNlNLXH8ef=BAW5!2a0SXJyr<cD!dYV;|DPVJGr=zNvmyvj+US<z19u>0Y7j^0{yV*m6nn6HhR=xkY~;~@@8rW<7J*0sUMhoPH-h`yM*n=#k;w3VP5w*C7fHF`DE1W-I?D;AJZh4xMHphU2KvE5#^-&R6_P1)5KSEn4Gy=!R2`G}pJpD!TnyfAWKL=8bV7-M?Dv>c*`Lsg%5Eg4+S3@I_uCH&&U#y;*z!_p#xSW81qdAaA{TyV_~e2vuK@_aK2-)F%X&yum?B}nhBRu-HN-<iU(%4yIAl@BSzU7aV@|AQaz{)w<stDJ%O9M%M3*<M@Pb?UN6vpXD4w62z3i>1U2`h4oy5a`xR1G|rddJ__!9YG%8U^f&1Wc8vtmP(5#lV3W1uY(c4KB%er-~toC*KpzOK_R1rc_%lPgMU75(17~Ar3Cm(tRecp=!z09<`6ueC5jC4;c-NiU9Viw$`H{CY-5oim_ZvXh7%X_jDAt&o-j2}jqv>Y6+WBaL_z6cpvM;)RAW9)u{RnKTKGd*P;xxK*U>pFrdU;k$rNxMk-Od-l7g!eSNm33MA`c|*8m6;@*fq9e&w(nRbmX7`Ue;BGGM^+&roUOVW<Ply8(JLeX)~}Z>TBxF1yy>rqS7qW)$p7d$$m6@nQ(ao0;*s!!ff+3P;)^8RvBqeF&|9Ceokt%LN883jQ+g<|PS%0>56h$Es<C_>dvKG0K^0QagdlyoLIpX6dy`mqW!=E-{qrkzXc02ScCOSDccUG-5t6wp@Q`KPr9<X~0ps(Hxm%?3lK<*DQu?0JM>R!H-9s{0XnjpAno0aNwbd2Wy$ejBZh+*xcaT_Fb!094x~LB;cDxqhO8%U&V~mK{(Aaok2_)#y)R$h~VCI`a22xssE%+zlZQL+wFbC%Y}q;wJ@>)xUehQFVfrcH3Ovcpn3(6a-ZE|(?P`i#tkpjS8KABDpWA1EXEvhg|E;W{?#NzMV_wUKhZWBz$uPd+UrwN^ar?FeE<`Gi5|$dEkiWQJ?K>uf^4SY0Jphb=3wDf?|)_AME+LBK4lTHZ$+`(Jb*mUKK+;m=Wn`VU_~+dpp+kCe+c9A<1Aq%>a8)WP?4|>Tt@|n3^nUh%rrDFYD(5B1`|5-Hfl(GvF61xK`KV8v3h#%GwJ<w;t}*T@iwDSYai)NRjom>q(oDk*pT^YQEHi1RY#Xd0jDbIgtjx~^3@Re?TP-OZr3Bxvadt;yeUmrD|7f9^2kqzw^eln#NkA2kwNKxVlQ;eD>1kcBA*)d(;T3>)XCs{5kmt?Ttt-1<6X;SgvV;chGA;zuY@-W$*^_|CibFL5Ertk3y$iFbh4ExZ#r&B0imUVjlvRdJgI+?s8o`>N0GBZMyBcH8$+_U<KUffK8Fi{X#h)oCVg<0<wh+SAYrInB*YTcm>Ru;hnl7IpKEAVO1nLgr;YOMr<##yb#eO!TM+i>u!#%-C4B>MI8=3cnnOOqTl_NiyYH-sqUciLH}LKl2uQ?eNiq8VSG@*cGADz_oBN1s^{aRix_p*_IRdxc0D#j3D}NyBedq+PP2tM?gzv#C9mS>!kwEVg2?$1STN;@c$D4!5(tf!+sLnrvgi^dKk4Tk62T?yv)l+XfR6Yc*CJtvtxN;z1{b7Yf8<lTqLc5id)ZrKP@QE)?ll3YQ{;CCCUu_IYJ=4qTptu0IQhe0R!&t;U@D#Ft)4|06bA%1_g(PNAA(mQJOMO`CQ9n&uoqoNyZUZ_A&ZPGZ7D;78Q6oC$07GuWZH8yE54HkPRB+ShJ;>qX|M5ke3lQLczb6!|snwE%(oweVu0JEw+rdXpE8;)_d1(i5AD9{Lsp1ouI9!O;c9)c`9o~Ry+Er-Bm{9&BcWGkppbOH=!c=%_TUFHLjSGi|Nzk<5r%U@%I*cpd&_gK0By2hG&X%`Nh$*I10*gRj4^Y(o3qd&s^34WM{%NG&*aZoQy-WgCz6_q%Zm9p9mKTZ`HCkel_xfh{c;=3rtqY&<_?j4rBeO3+NbLyjUu^j&cipMrgAk6#mL|U|;P-qq4L@zL@OzjC^T3qYXiLqlir)BqOn#KPfj)|`0;jFm9b@8OSTK|74GRK>%FD(LGX7$1i{lcEtmt^+B^zC=Rj$ahnaDYqspZ62vJnA8K&`Xdi$8m!e4W?OhMchiL}YOzB}N#(!K=WH@?<Ql#C9uirH4(znj=F0<2`ek12g<|!1ddK3@#7+ieP+yt(``)W5fmrwRG4b$xlEZcbU-H**V-M>NDxSQU2HHWjg0!WU4()l%P5`w_63Qz>133FF4U27WY7gnw)&ZN5RTE6Gd|S5ApB*x15047&A!_aif?O{i3On8SOlZ4zi>86|vyAf@7igxr@<Ukj^RaO~zOfQ`ypX^=(;q(|P2zz#Y{n%DMjI*%%lj0~o4(1GCdv=Sf_965T6h9Dt*|$V{h^z;(B4aAm<(xRO@rt9IN7#sa0g0?@9i88W)|&0<+vY_HK>xk>Mk{}d^e07LIVhDZSK&Z>!^#5&ybTXF)^J=S})cR|hwk-3{`mUkH9nLkj;l>64tlnaO2h_%PsiI6NMb3VraSv=-R_uaPMW(45>{7&~WWAYWHUX{9>3rd~425nyVTdnp5``Q+0APJlB@D`ADJ%2%ow-xe|$dt?o1mnt&1~U`Cj>sQ0r<Mp?&OX(rSxOE?qrdWm8ypH|zup0^IL9mJz2&)UQyuUx9uzyWR;woszF=zLdQD30Ary(@mn5ch1InSuJfg$H=}IC{)h#%LHxZp04RhE(YwP3+=D)r`Iq9b!uhQd6E(-g+;|_{$1FXbg*ycJ`v<s7{MrO3+6B_73B3BZ+k6^2x4>Ql|Z~oQXv;mvp_mc(;2i7lr$`W<ts4gi^6-ehA1ptzT_z7$mSU;QCwvdu#-MU7iKe{kcpH4+3gIJYU!QgvP5&I7t4w)I3$vGebHC#(&(A+!8(4gUYLhP{>^gOdtW(vtqA&X}ELDL;0yJq=(C#<=tG0Kin-Vtx+Xl@VUf5U-AQ}0i`mrg%_PK5#iGD?w8><DS{EtQ)hJ%uFE-z>B>5i11!g^=Ud9vWy@=gl|aBAvICqS=0kJW{N>vYyrf)5soDnX|tc$q+soD7NUCn_nfb0>Tk%o|jon)js9Jbd>dxBKtBY9g?cd?@hc+-=*f%!=ne#g)EpOJ$SJQUV3D7xT&T0Z2+Sva3!{%xEDP-ZY>y=&Gbn0>`58FF?0yGVd%H`fvT8dgM33c(YxN6=x1s<aQ^ot(#y-EXg|iT-#qNc#x^WS3%dH%bn3P*r0LP`v@NFB;lvV?d%5ug%Sp_yKeRr$s`gUu=uG*7mP{tSxbgIk10(Pp?$F=xF5w_`i<#Gq0lA7Y7QM08_eo6^d4;6>NY0TSCN6DJm02l`|IyG#r|~oP_bD~_tmvP$Z2;e^TTjTQi$!Q-#hVMSq0rAA@mPT|B9<4vCb^4?t-mg0{7-%qqvgyPrxK+lkAO1QZ^e4dVt02<6&qaMo`UeqZm=gos$8f16#eV;weE2db&XsCY0^scgziU+BlW`EGX_&OuB~c6o;4c}<Z=%wHzzNPz#KN2X5qeos>)KAZJiKe#Vi^AL`kxA4uchipI=8*P>jlLoj9THfgqo<9Iom6$!i4NE92u3L_LBZ+2|gEg6BZH{879FJixHpBjDkp{D5u(>aX5?vivx%YiZZ6#R})gQ#*We`?^tEe~M64>bW#|Nn1<V(HiVa*q~L(^o7GQd3=3T-|eXsVp!koX?&#5IvP1Q6X|{I3k%5lfI-$9#ty-ApYh5UkHap0ZX9N8cE>Z5v1F_YV0t&@KZ%f#>FWa9snyU+RP!y{S#La^=sW@`tXc2PX%r_dLy^U-y<TaklPdRma>z2ZOugzZIHx6=En~$w+KDI8z8=A(cvup%k;mN&?tVw(nOA3EW&muGdjY=sNe!&Bg4s)a*+Hb)@Ypb>E(BLXlgl9Z_j?18e;4*+l99y#PXx83UvHw!o`aPYkMs1NfJIv!;W+EB>JS{p9)TjiLvT1p-*^+}4J*9B3b(ODTJb$1zX`%#<&O4sL?g3}aG6J3OtlY6Es}BC04@4|fR<GvFl+uaaCwzLr9?9g&m8u`PAE`x)}304p|QiAFW*-9Sa*u@FxoFncf74AwsMjxDUV8G=xAHmdbe@2kYwU<=b|?_dluzeRK%c`{W1*Rnja}P3h4g)4OKWDbONWl@MMg9B*J%|juq+)pW-~_X~7`_$)NF=^Oz{XLk3;&QJ{B%vmdBMZZL3$l^F@pkAWSv4Kcakh%(n_VOod!31uotKtD5?HBz0vmDXs7kabsPzTPj{A;M0G#-J%CJAp%CWLvI!trCmE;3juI3<AXdJig;9i`ZfVj;Ih3dCdkNBdhE^@DSy&13Nydg3$$U+7rfv$}v4r6nLjt_o-xC5A-AKa-^bj1J1T)YN0S_x5^7!H3`7yTpB8oxhZoW&Um!-`IV{eEUK+viT2M!c|&sIO_r$7v(awhah%~KJq%4Kn3AuUQvCdiQH?F0?4d8*InMNS?ZvOeM^^N-ipNh<DuA{GX>)f37Lnl;>j*hn2F0g7m#dWN&sv|iF8+qems-%v*|;N#BHKLgtMiL0S~3s==@Wj3<t?^p>i1zIWJObguQM#u%_>~4jBk!S9~`cgK3L-~D+N`!+l^sCI+9gG12hvNn9DJ@394*<qg+aC^>;qMB|AdpqHIZsTBXJy_D$Xxlsb&>&Q)<Q3_9<K{_!<fG7!o+kO<0$6`a~6k=a*pD$T@y1`|?p?i!m{2_GnliTPnbY7(wEkC)NnN>+<_p?o8))Wm@9z<E}@y*J65W8%G<u@T0fpszBbjLTX{MupBfFQ_{M#`N}F&{A)=4<JNXo<UGYeaSyjj;HpT$x@uK1{WJ{^WUk`(B&!DrV!%ZyXGEv<%Z70Aahb<cIqGuWq^mzF+0ZcWpuW+%oUM>)n4!W^}w$VxoSKrR_DY~1nOYQ5~hQPhty(!LeA^Eqo5Isk250`Q#4Kkh*t-MLcd)fWMU-xGd>C%B{iU!FB&2@h&@D9VJR?1BrCk2=RNW7Kw*gwuIddGVP^dRR<`~gFfcZIn+;A&a!1U(i;LA#jn7(UUN5dG4B68Lu2i}rM1n?&MQru#qUN59M%OPB37`r__8OB-B&8wy_=1lYN+4k?r1@O4cWGNgUy;;6Jc-7z@@T^L%VIAV%@J0aXHEbSuVX020KD~ql?{!4D1-nB*p7y=03pswrMaSjZL;RRFmUQ^0<uq`Fu%c?qj#_gTWuaaw&b-fm-^P`IbHdQx3cA87H#jBYQDWSsy!5=``o|vB<iK5pQ`rnMhTOmO-C!ry4aPgj=n8wRi`TNi&eKCypI9df4g7Sb*A85nR~(SZzSNIgMdMIwxQqVipY9`vrks0YCJ%MD;6^cs;0Bl<U$-=G^x5}01NUA7?drVU?3HkCuadfEFemairndG2F;9Fim~)X+3qsp_pfbp-Lj#%Y$w#|W!}D!mM_?gJyq+T$uZ4X`Bwo!yc#@q`}ba|LPa4od@!AI$1y-J?mb%^OleLLBL!%Rbrx9Xt|poGghWjRAjFgU_WW87GZQ^5*Kb;lSjFyK;7*GRxyJ5++>h$=4ABJ_-e_X0pke`ThD5vy2*6ulHPUw`E-AvGPh2_C>zQ26Tp|jDTL3o^_6-k*^aUprsc1&~5MN~J3^;+oGH0N6t?752=U7Dc4P|{tJPLhRgv2C0R@tM})>cJ|Taqj2`tH;yfh)dI)O~G=@#KggK`H*wAXRoD+^_1`LpDn0zomq-jRd~4uBJ0)6ar#*_jMh>?i9z~p?nC}4sn4ord(mGW-%xHcPch>i?0=}O7SKgXqv1N_RdlRd-|-(@JA~RTAfA-g~fd{?|crdI$5^Vk_+}?kUb6H5Omw|L@9yF588bKOZQ*F{AYDsm$~n)3@86?z0Ek0AwCtr$OLvrYb#Ua&_fG{Q~=;v!JxGTqJkQI3+ZeF-;+lPHiqFNn&#gM5{2yfJ?}77#YR%+qYo>84@+f~I1EA`gIh{D31}|`>AH-r?ECZmnXZZA2pG_;3MC#I9m6|;gC=nh(k&KyY!(bXiA;{ctp0L)`w9o?p8KNb8S>4H<==O&0HYg!ck@=+iX70bn{zb}u_Kdg3N77<ioXS8ny)yuXmq*<0h>R`$3(&EDxNiDRtpQK<?N{x@cZwNwXLj#5DeDFJ3Z1AgA)Y}CV-Zv&-rCFGk_NZII!jd?D#g~09Y(ob{3_8XE9vvysO0&CgBo?B5;5vPTbf5)C`y+YeWwo43`ogRf7i=BaD+lx^aBO5eU78A^`v)L<x@Zeyeh}+V&Z;GGmJM37I%|cTN=8o$G;}mCDory>C@n#>OMnWjxfaMsjq9B;tzueWFKJz)anTOC~}y0ydO74)L+j34GjX?K{6>{^WV?$BmwuB$AHu?Y07kzA_HEBe_JMd>8Bf?U&(LKsO@;_jPER4Niq~U`P~!<a5c0JZuW%Nj{A8U>p+nU|prsEGtE+x$Ft~?=l*4cd{4P3wHAz|BbjMpuv?Ah9YxQBzs^y&SHzCB-+975PD*Ikg?lpXMC7Buk(hZZ(}kuJ}W>sQS78mhbNTsq@8!x0xHX`1x$E#tE#CoKE>S`=Sq-{2WTD7E$m6xxWr5ZXt^6_)OB19k1j4;GSQOOyY%Zw4@1Xq#14pDk@`f&9NiNcKkvp36T?76Si%AytVx;oGDO0x^gjshXAC2lvsm}|Z$3PWK)$Yg6isASZ)+72*|>x4lu4i)l2%0I!8cILJ<_Eb@vKDDO1<Q%(Z(U6(th1M?LmxgjB_@x9|tEsmkmdrkD7-TjZJZs50sVxhbnQyH*BD_>zQTimH^Z*cRgt^Q<nhT06@@|AEkn(j-x<yi_xFJsV^(sPXF>D0XW9d?$)$b08CB`Hy`TZ3Uuvx{BqM^F1hRkrTs2nTxCz2QQN{-0jzI1q*YcMMPRDSd{_7R3iB6$4DuG5B4j1v2o*MhNFz%|QFSXE{=q~!_v6t-hvZJb3`2!#E1O4AWQ`*Xn+g?-%n>Qc0G#wes-Z$aCFZ6kgV?9qzm%P4dkZx4fSb>tEE{R{&d4~J7ThvRDY16R_gBN$8Sx6`opCa*2HZ-QCaxeC^jKM!`{)MFnK8`f93)s+Oj0LZp_EiUzyyitq@d*iSGCLZ6=Dj|0M2z&#GH;J$beVg?7#DM9E%rMnyvYQ0zr33(LXk6Px&=*iIR(n`_ad>G(?aLB)C-E@3|Oc(I%+OPaFTg(SLu7r@QoDO_MT+*Aa}iJ3d6x`&>Ts-;7VwBdGj5ub}8!SVr*sxirVI!K6W<#XedzBZk?eIIs-0n^qrDjH=<&x2)ggsje9yNL|wFr3_J&abmel;yqfJF%mPYxNZwJ+Q7k8`;6870qVWqG5FdJ<!M`KZqv;EkB4_7Yv}b&2F$BK<w$`%WIka5WEwEjx!GG1q(kQVHVY+aVPxi8mJu>Jpn!FI_{H1alA+thw}WbB@q%QG4^z)l++t_t^Fc<{%+Okc*$r`DZ`<QooCfL1;_dUvhSYt+N&BdY|56Q<ytrE^D(<q1+Crm{EKeZ(*{`w4c`P<A%<TeZWnN6$E{O@WCp<3;%AhxN$PDB>4CpA0UVWNIGW|pxauH-$ZD<)!*yF(|k%v9PECE#;BBSJJ=vHD?ljt~V)sd`W#+O9yzHM&c!0c=+q;OJ}k>GIKRp3WsJOy~MU1)U5{h9;)PJGrA*H;W*)L&S}SrW4~z6q%O$nh@@a^y~;C7V}x%YvJVMU|RDmo+-|lI(nMB2V29vB$}hNp&d}Ck3D7)y|%%G%wpSP-ZEZ>DyHcze`oP(Y(3RQ%hZ{>Jc(&#K1_cHCL=7w$0+!TD}gY7{Y1Yo21B4HHM0v{QD{RuiOXTm78hFsHI2@v2(tEK-ySjAQ%)04pP4sO+Q4lW!dU%JIS01RsbMpXrl;zp@bySn~9Q~d{vV1sFEywr)y|*_>ta0xk1^r6W9106|T#!%TB-dEeqD+Jmt8aY-lSq)&JT63UFs^&Bk%EPLOw_MXvC(*}aEZJPw^AV`6MU9XejWLMQ)~FFh3&EudhqK7->1G;YUy=x6)+z^Dm@ho&rE=m_T|$%dtP08XxzYtRs^C8f?Brbg;GZCwHaho^M~VwtlOQ#z>x<%y*Rv4oPD#kon#hLOTODaNwE#$Nwow3S0cM)5Lpy0~3he9kSMK_XV!cZ0eVKeBC%PRd@t@nB}d=LTv*mqUSpO^nAijkR?8U1X6;GJrhCk+Fr&dc!Es63!^L+i8XoryU)_VNQg!XU`Uqv>2>$nvHuKM9``h((47b<F+S*v~;wm`BP*kP~FaYzWSwgZd!*GO+s#o9G0woo$9oR?k&h>jEwAIe;3(=K|%Tj9)HY}Xnv!>5L%m(1~Fr6BU)tuc{WKE0Tez}bJ8NYv#wn8r0z0VF&`gJKZgvl4o1QuX3n}yv|@+i6B*qbhLU^;am}FPa$OYOu>EN@kyYFdBuR4mg?>ReiHzWz6V40>s?M%H&eREZN4cCqWJ-tjF4T;8*a=vPA%J*hW%3raz2C`&Z0DG7vYa$2)d+pVL*z6IOQpWbz3R&_5_JJUO6CI5hXNzdMv*&{2b(yXCj<#z!Mq<VoJY}wrGfHFA~*}lWW-+z4;{d|x=HpJYyRyn3b7*u9858IGvu>a$0`{rm0g|;qz`>EC*U8{3#!Z3@%wW5EL?qG=P9*O$Q1(j72vG>#)dq(svBlr5A!RW!i6!z@kL9l&83PG=nN;TlJq-YLHzh$who0#DxyRVCTX1W|K*KYd<==6ouJAL#7yOm!bj5iT>JkT2d&NZ$x+^UqP79pGl%PW%LU1iILHs%;Se$Cj(t=gYQg9_CP?AKCz&-)ch!KmuV;KDZ~i@GFkF%p=qlD-_NK1n<ylI{EYdj?Yl)?IgE~T<f5u?8)7S`<5Gw~fYAGA#7v)D6WjRM`bPeAZ0J@w5858fl$<aCf!CaDhm=$cjVJZ6og<M&m16GyBCNsM8Dt04Rgb_kV|1k}LND{@tq=b_lXjyK^*VD$PZHh7$0x(;4k2Wb4#wE9Wgxt3IbMTtLSL1prth@#6dDp4_B2U>yQn_npWfj1LN>L`L07kg)8|VPki^h1?J^y56KcS<-NA~z4XPkeQdr*@RKY>)#mjl}3Us3^Smr{(}Wb{Z$QH-tzV{53EpP$rf324*hSDO_w75L0ik~T?w=v*qzCx}Ek@oFk`m-F-}Ibbx3R^w*7Fl;O0a~2%ZkAMWygC;L3{QuhL?5L~3Lu$6Gwc$i*^*Qah7@)_Y`rUdXj$_G0dov0j(4+<ecg2U#e9P9+n=Q7)2aVcS#|MXuSv3n}lzj80VtmVIV!HYeL(qHH=ty%Bf?7-zJq9jD^Q?8>-nu%kspA#g{31=u(IfD`eF-tH`Yjp7(~cAy8Z4>b8pc)dO1<ySu3s&JD7wvyTwU7wqazQ&0f~LUe<#{MW}9EMiqo}jrBA1Uw2&AJeDw$>KB7*%J3i8Wq$#S13Z9?RXQ>D85)&JD$-TX*L35^L-R%iJBJ8?tr;BB}-IP$t3|z1d%Nes^@E>0HeT&ZZ8c29pM+8A+Nm!a=7kd0pT={KuFa`n&V%L))7RUW%o$}s1%~!V3X-TXblDs&bpMl9Z@RzB&FI64Nsh0=_Q&MKy&hRk+R$bB<P$9<v#O(ww=<)UePP%{lVcxwz>k@4khFi<NF-OBiihb=?ekiX?-8bq0Bft`9vx~Wkf(SvI*B1)4T}GZcrXdQh?}gY77@@l8e9z$7{_TzvZDNW@CNeG<hsw3mLyyxG2cU<>?{;U4;49O5dx8wRwTGo8HqT?^9zZ@YVs`JswKPJU!hWf{>#=M=F%iMOcWMV-FC`Sp_n$m2)U#=%rn^rZ-$$n8%+m#rFNvjyR&txt=>$ZoZ}%*tvzQ`soq@*fO52&i>S0WJAA|6G&U|hj&or}#MJiv4ggZ4P;kDTl&L-6qB1qCC=`)~oD{?)x?5)E~LK5NR#F60Ca!MYoq{XbY8VX(vh&QW2U6{}r4+==u8A~viBC!Yd*H#tWtDUL!%p*;@o}<uPpk7+#tK!k)?%qcjifq6Gfgypi+CRsoI7&+&>k4(mA=7>_suL)JST3fq$tAuduE-GcgsnDIRpIGTHyw|NiTp=x%f@kazu=eiFM1!#03bTLlE^LKt*h=${=s2R67ttBaX+>O^`y|ZdT$F3M=czeb4}BQ;$}+99gA)sGIn25NvU(<j=|hD?J&Vjr67_Bg<D-Bsj5B)838&Lyzev16m>8l|JJeShdmsr2`%-2z3n?r);((IQXRwo@OZ{BG2BEDWU`8&PCyseWdljg(;|OFA{2HSD+_Nz+w31_s0F@x!ELgblCd3YHQ;^Y$C;)zjVQlgE8{p5t>Q!nUS!<m{Dsw#wxi$dv|Oma#1Yu*GxazKA8^g1NHWEG`w1)eht(|f{A>teYP(U#a(bKZ3==Cd;EKt-;1r$eYq?<8e;h5H?f6;_2XHG@0W`(?N$m`|b*FwgttCQrG%W`Q8k3(@HB5RH)%HoG{A8cBHT)rY-7(}qvsPco!#boc)wwvXA&}fAsSzM^i8de5*V%7*5W8u?^0mNn_KJXRmW<I#YL)<|g9;kb<9m1Wk*_WJ25#(hSu=UH4rKDJl}ElCrNjcYtsg@`fHM~2VuM^Ac!xT@bJU0+2A$+8!S~vp>yx=f%(8UKATWUU2#m>@tl*-u6U88dm0nWaLq-QMt1Uu@nRvmvfF4;eLo?381^EOygH`5X2#~vpfwR73@2tNP=9~%DYE^O#pHAF#@mo&ZAh%;ppjert(x8lJHGH+-)yS$yF9E^PCBA%VK3Agk{)_#sNd>+uoj*@01*BCLRL{`Og6U!<{~TKn>}Q>fIBwUjhyoHBaxYjn7PAuRMBP*g(ne+ghuIyXlTj>%l8W);z=g2cR}YGuW09{(YSCEkI_s^J<vz6167n5W$z;Vj>*F?PkC^b987J^0cJNRG;2&&H<(B5B?Y}4Jyyyi&n_r=+D~v`x!goMPd`Hq`v`HR&?JnSc%IsC(6WB%=4^xc!R}>CWn;FfXnnBQV=Y8OotJ{HLD*_zwUrtFRalQ8oh*a~-mL@p1@Ib=vwf!dekiY(-7WZ%5&7ler(T#2Nq{>%^iGK;XOHe!4t-T<?To2(Sp*xw=A#Pp(R|c2!sttb@;A})sg#zCH+Ac2N!S^Kq530x`=|jn$Pq>r|8!6}C_Aa)mWxKYJ8J*D}kl2OeweC1_V4fgDp;MxRX{@M@d#|S98v5!@t<j0ZT!IHnYsA{OMSB)LQBPnSI((j9<B{wEKOre%%4}>T!B*I<EAnF$<ffk%;CTw4Ag2|7y0k{G^;#lV)B9{|RM#%KZT~2s;k=7LEfA<;%0YlWH=FMC2D9Xt8)I=QAW0kA9<lhr#%`CpLy%RGBjG)R-Sl`1?Y=a*&AJ7fJT*qv#gq%4cJxWx#iJUrU9h0N>GQ;9Gl?1tE-O72?3+wlWxaMTD2WT%Da&b+Rf!>NT6P-5QYSEIg?5frQOH}}zaj<8WLs$uMGUmj$Bwf!p!ZKH*lT^DV6G<$9m1hp{(zRyMh!~s(6R*M&kps1eUyc=o<Uow6I7zZhMW4O#wu5&7UY334H5jac5=1a-#uYAw_xzfKx8b)99qSZvsW1A6itICX{XP=UbVX*uDEAWXO<9?To&jvoNB`fZc#crx&z~ORUuSo)}`WKb%S6w_6yg9*aZj%S7s`(4<^oZ$5#N63d#tG1@m482yJ-kRz$0e;D$CRVYeOSq0%@lm=<Tiq1&$wFDYg8jm2{8%SGneB$j>;bGh*}^?a%Lnw`CYbcB2%vdygtoGoTpRIFKxGg63?ofhA`GIt)<3HwLrgpvc_T{rcjNc+n>xOodyoL5G|5B{GpbcbyKg}d_rkd@dg!G*`{_kPl(Uj^oB;GB2s_q|1SFGw?-1--B-gP9g{@Emwu5SR@4I%5oR_fKhAhqeUig)3k6n<uT~Qwr*%-0@;MridX%Q<?6;fbr|q7lRdtO~8BzdE9VsQj08hXYlCe{&33t{u#Kh37$(iZ>&sx&v2_~cJP<|HZ4^DDhYLuY-u}A|4IxecSk9#7Qgh`FF#N?z?X79g1v82B9CIzUp^V91GEVGRBpO+)D7Nh6jMrx)=;a>gPTaNNKR*bSs6l>%N)!e@0Fi@^_dyYhSLL0B?aXb^0Cup&k1Js7T;;WWUFU8I**ubM8P>))bl8*Wove-<V%YiyxF#D%tv2Zo|FFXVHAABqOy>2c|;SD%J>uyal+RrrGXUA6+KxgImE2GmkI~kZR|yVwNpYK|8w47Ef&+XWak-*<p#ZT$3l&l(Qb9K6tRYfGND=xcdpw?!+eoHJBd3BZG0pFt>PCdB*tSdI8H^#RHSO(WTVGP@pJAjDA1yWs-V;mI>*D%Tw(Q*at|qTsZ%S}t2W5pD2iE;nl-WU$z|ecViglQ9K<fHgguV;H{#5sm&uvl++$9^E*8LnF4X6F8z<2hiC>zdA$kY`1UQ6#@*<b!s6o9SUN`PE-Ym}rE1R;mIR%BigP3NfdK~zL^$0Yj;MAP{sn(WzHn|uOmTe*^d=Wg!mX_TF=v#Mc7UiKWcjZdKjngiNC1N2sBObb$4H*gM6VkmLa2u9&0OXUP1TA_THj1u)e{?-}N!Q`o^|)<9973ig^WRlPUo8Xlh4E%uO7R>X=QUrXVOMnX$~z9JHOEHc2~FKZ4X>Z-i_QS8@C^G@LXAbPl{uYnw!{Ip>4ZDNBl9HeQJ^|-B7=ncIrUhyOAvJMT?eZ><?{<Whm7hE)(XO7kNRy7gp5<a!n2u(l})-2KtQE?wYvi;mExPp{Ldi?ipd@jBmY5it%Xy{nPl9u*^C2$7~>uDdjQQe)F4>5N;`%ofC_G!AuG|YFAv7nk=u}z^h_XV{6}M58moi3L_3)v$ACqFzNm91V$=u~dgRIc#J|XOKJXagg*~|JAq*qwxB2!)uJa!L{TPnF4_Lve;K)ln_GEE1aA_BPQQY4W<l;;dl=pw}>eP4vX?f91juW+<vI)`vlcAnBXM=~v<lW487Lo`+ZYbjPb-hO;lPI<Dx$81~P#K$5rY~?LgW|gY!r9wKG^^aRc+aG5{(nFD=H9Kysk5l-p`CpB$aewTs&>^>p-tm>Cwk}V=*$vWt_l++oKx#k_sEw81EgYkSs<)mcv6&>&77Ls0G<vJ@R#q(pYKg`@6~d7y0^x@1r#%hccFTZ6f;T_Wpku8xgh=b-`bO(j)3#Sh`-D+)hUNgDIqi5<-id=>t6aRgLy&)5D&oULqZasQUisd0phUYEtY{C^Ytc4Cd{Ty00@1U#%lYZS{j0wO*fmG6|_tw&_{C>fUYIvCd<o_<-v5Y8mdq6j}`l8lCTt$Ek6~BIjB=8tmmSKi9zSUsUQ*EHyw1a@T5LIVt)L2qVMz#^hg`n`&T^!)OG+i_n9N$SmluRs0u&2ik)HzzoEGCKES5TO-a*D!vu#i%rFyT_ywQ<rT}~Z$tW1bxsl><rT`282Zjto<}3~whO=ZG7*sB5B4e?HLZOhPFfaxi8X+rc0(1>DajhU=<l>>ak#XHK#jk!fS)p5&(x$kjT&vYkRGPm^z2&Jgk5|<)R)3mIF_m_fKG6POK#)2y7oHgcYJ-$CtlZQ_0F@v}Ds5%r8@K~acLNs|tyviIvuPJn9a2X~g)o|^b%>@3QGnnyQYaJ($x`8dx@T`QRIB^deLZ_+mG_U!(_~{QME8KPXf8@wMAxRfa2mJds?(?GP;>_oq8m*I8HedCmI}-yBJob1w?LPX5RmE8J`6K80f}IQ8M#;}9TALF0vLf@MCgGH;L<Wcq>l)%NK(s4fq;+5GkIKVpG_MP*^D$32qI+SKq3Q}P-`B^BPx*q0Jv%T@E8%fRj@p`N`VV?p_$YKhC(6LrxUo=vuD-hKE}HHb@A$Q>srjpo1DBb*PU7GuGQ~V-Obgd%)6TVaXI$u;#y_;`MB!L&fDC}f4wnNnP-!j&&hm#IXl?-jU2hPl)zO<_VSh^%SI4Kbll}oS>Er>NPO47s<Qv?bw*~NNkwd#a!fl@F5MkeSo!5zbPvav$asR9gbuQ6>+<_D++O~Ly}Zbrmy>ZbwkFf%|7_OlyRw<DUj4qioQ>_xkk|Lx<-Wc#{h4j1CNjnt%YMcjli7CTJ2G@<^~`jYpNjv9$`YHY`)llWWxV^F4cmA;%cCCd4Tn9t#x>Q$>2zl?HfZn`Ht(;s8ie<}!@80y$Iu#SbOLBmDlL&F5(?6ZJ0F%B>Q$An2T-n=aO%;&p^!ow2$nMo^SNAFM_`Ot68EdAc{L6YK~1DqK&Yh3Cutm{iae_fz=x#%{CvCi&;Kro+(mMHyCWafc!T}WuuIE$*9Uq59!{qn3PVAbI?T9mkYzWVbXB9_iKp}Tcc-HzGR)UrqBpp^jZg2zO&!c;ocI&P|CG<x-&Y$>Ju~`>>iNasSf?4(z13)!N|13Drp1w0TP~c}kKZRK%kj*ae0fe8U-6USWm2|4(A(AN-V9PaSYC5tI-Q2l-79YRw=`mXrFDejBT46d4qVZWAX<e>XK_ba@Q5}YsO$95-k(r{kTj7bEB!;2nmi9_Y{=eYp0=fcx#EGH2*0gxFFHJs;KDk`yb!h$Fd;1)Q+?%$=l@eJKr6wgRI`Xhjt`pW_p6<f%*(mYxD(h(3Y&uJ`0m+0Goq`3xB@s;<nQGEo%tmRV-+F<Rq5cYXiR2u)5=<Asp}8?75htnN12K@!4l`0RUzxybrxl=G5-@s<n2K(%F%sF%EjcqoO?TjYPjWa<Opg#o7@FvG!Je;2qCEuIG2<5LF|o*rhyO-qQ{^Ky7zhbP&cw6fy*j#cXU83M@%zM0OSOH&zoaRoUI@-sD47}Q3mZ0cPHE%mZBty7lBnumB?WhhF9(?T~vpUHVO@sEnWhZ2iVFz6`|<uKOWbuX8b~Eg>`7DURjN~#U}IxZtq4Wm?k(c^Aq={85I<PLcu8-8pb=R65GJ21k*!UnIO>4NgRpkh6D24P#%^JQ_AXVL3}T-6(ks(n@xg{Yyppw1)67wg^O=6FM#M@V51uwh?0dOlS{q(QeRTv%r$l2GIQ%PpAr;jCsWTWRinxuDF{{w8chnWgp$GZPAN4kV;kcl)MF@Pz^ypX$z4?1mCW~J`X8nHj~(Y`rZ$*B;mu%t_KRrDmpS@lC83(oXIdifUum;>@OLR75aY128HHq<YDFDNm2^CyQ<Y4%4eP%A^Lt=)r7Nl{$Ph|$bz0@Z5ru>_nlVFR2^hqU5Scw5$xItVazj@~60-hf<d}V>t;!Df8W%XCJSNF`1h|n0(dZqSo(M*|<<A*lE>w3NK;n)&+UQOk``{Q_G1pmq^(Iv}TZXOSq$`lm_g_i<w;mxrlyL`Y!sG-aK0^3WhXtn<;)y;nyfy0mj)dBq8m3E^QV$~X`_`5wQln!3L7pp|5{5J>ib>D~@8lD-8^N<VF>NahD+c)td^OkQjM_BsYuZF)h-ve8K@%Vg%+^WISDO5iRayI|qZcE>#kL}Y1=5I}8Xb7V9Y58OVL3f$hF@=kod$^Sfx^5w4fVR9dCO|31#{J)%s9BcwS}M)b-T0%pf$7^)@B5cO5j-AVhR(1KNabRvy`#IAR?Uwmy~=FSVn)?h5a5*QCTSs)?QY4Sw`O&`5o{ElnZ%9;dz;C4E1b9X0hQQ#&@-e9f0T#f4J>R1gRpA2Uu@k<HTCwC?-nC1zV}i?=N(ubL{R<0Aq8va!J*~+pr)&ETLWhRa`g<7I8sP8$G%erj{34Y(M;~cswNDg)sS9Zz15`+nkFAF<v3escvK>0D^b}vNJ^KG0@on7waDfb?|7m5~&!e?mZ>pTTYS)94V~ueFWd|+6$1BDG!QdF{Ad?W)m5{yaVzBa!W0IAkP8*MO2$MKw0nH0Gk_z7@u`>eJUVPGb_!*QN~@jJ#U%lS2=ohZ~QE~z&Y7!C@{G^z@14zcgv*xXA^tjaklgQT06z(Qg)*}#pse1%q}S#0l}ie4oI7vaAl3kpX6dK(I#NTFQf+y*5xBlCU|R~>kX0621o3l7Bv%ZA%9anrr-nU8$x<Wt*WYR4I${TvtgP)pHZ(`4th&Mg<8&y>D}Q^dHP<|YReB{4BthK@>8WwvV?8Q&UoDrzqD$cj~c;dq}iP+1+bWq&_TFD-B5|zwNSd@YY`dkav`HIf6j#dkC4nASpuJc#4uO{fAN_Z2muNH=qe`V&SK^f#y(TZDpT%>`F;s1|9b%<0Q3@6_m={h0$Bie%VK*J!SKy=sRX%-Bs97z9(U`~3^48)xtq3VJoU%j&RZ_VBgQt&lIsj{B-qY-76=>IzHYAa0Z$#iEdynM9lz2^GVIKRCiV*lyDfOiB>>N{qc;sesB5;?q}n&l5^<`cttXy!^PHraA(I)93Z5rGl^gs)u1nR!qk`!(h!mp{Nhp+VtqZvt%A^_{IHVf+>P}QO-`kH^{d2Tr=`Y3z@}?9;d9~lt436TOR!z6%Xjksc?M8qx^xjM3{jN{CUfJd`)dnDP4Fs3;uMkE4^3CBdx+tMCM$AWm$l)UEP1Tw(=Qy5wmz-V&@5&IGwjEyHxp2iPy&HYP*)*n99>%XCuoewNn<Qg8gqsSDH7`BeMo=xO6D(?-Ntk=N(urIfod<Ql-Y)7mqIGBSgbTYqX?!ed0ix6jO$kC#RqPi^dE&im5yhezhW+AItk2{@I_Y_~41gL%#4CeCUqXyvw-kJo&+ntMAmc!XbIaA!a+VZ2GAixd2}z$Zfo0m*nafyo=_WBhj|cA<b8fpa7j<CG4{O_&w$Cz|M~rVyc`_yz;%Ji?)0~ioiXuS<9-^a!qAP0zH0xLHh|kg$($~>KG<|F^hmFngy-heRkl0f*kpq6VUJ*_mzkKmL95x0IiZ2Ae2AEA_Rf;Sg87#zxyw|ze|M~u?yi_Oy#G)G<ziYST*SYz!Eda_K*J2W_>kom;k@f!Lsttmx@~GN89kmHp51dsmdq9qI<TLSQg+>R6%e3QHi#eWGrNaf+;a~fTMo>xSFIwCVx{Abz@DH<*&u3!sM-qtG5SXVHkXliyX$t*qXVYh0=v2%@{K4PKpZ$PXq}`3Cip)MyNkw8FLHC5H+|taHSn&y5cS%;L9+q}GG2|=ycRG4Cvj7e9{AKfKMNB-F0)&UyX_B<>Acy<ct?GiljHXt~khb&6y%cwVlh&w17YI=a{ER~&Dgl_BJg!iqN5ZZ};NGn5mBhvCdbWspFt4f)T*+bcb9;Cg3e+4<_OnSBrUdo3wYRDDapRnwG1T=)bj}*I-l7}wMn%~@Np88Otmh0G)S12nzULHfdGjLf)TlCNDyTTGEM+_c8d&Ki^`wDb0v-VD%-deQS03fCPE4smCws>HbmuI5a!|`kif1me2^;F)Lp7GmQ6A8A$)$(e-btgkQJQjjr5hVh>Zr5JUCPH4{k?j60B5v{mwB@`eMX&Rwr)~_?+8Sx0VE9RceTqV_I;gmSy%R?u%pHbie+zqOZ$et?EQDT?AsvB+q|rPS3f(PfXTBWEATOT@VKjfHKOfe2N3oyFaisyTFv$bI-(uYsje*Wv8*~F?esEF<U=aGXl-dX;iIUE9>2ruVQ0T{NlBr^QopCBw8@i(Zwk8(wCY|Zgj}OI6$JEYo`6Ew<|!nv&sbE;_WFqkIWXiCBmFU3h|My9O;G~;EL1i9sqZ)L$!<S|McU7h5!UZ{w4f{%jf=Kw^<7^b=inmA6f`afZ^tRO#<VF86ZoLvyrCV^AEV<ogZZxdL4OH!_-TZKV#1<&TSTL>y(7-#;yrVeQd2TPWPv#vGqTmRG3#gIg(J1Up#fEN-`$-?B>jom>Hj6DwrX!9iQweZtB`+9Zja#+m;T@FZiFF9?rx`dqd*Aj;sw0B=|j%$&e{E#JTQdAN7&UW)D&%z1$f%>X`;>)^r@BuzNK?G47>{7>{~P!@uLPrg#kb6q7FOdR?Fm-)GvPZt*IPuW79ejC1U#TG#TL|b#kZl>T4u6xRNeQq`Gy3g&>fVg4%IEyfwp><g}F#xQ<A9kzJk>tCi7K8RTf|g8d*d*B{hsKd^w6CT&_3eE0}1@Ht6ASJ>-Dcx<(ji7eFGgWN!Pv#D291c*{Et%~UO?;_y0;~>*fJaGt#fHX(-Pg~Qt1OXr%M)3UgJ<6ZNxT$i1Tr2BVOouwH&4t|!#IyUhFGR7x0R*olUY2ui2B+<N-nCT9>h$iuT~UXR&RE!crV=?mxs8(YnldnDzw`leoYy^2k{mj?BTIwhn@H(EFBFX>@W1gZ8a2WsHPaFNn?lO2i>Rv_U#4TLMac4=H|$~nie3Z@7ob~)1DGv43+-nne3w!tnNpJ6_W!~JssO40r~nf()?w2i!p22L^+SIZe#>tsjZ>_$37ULDtIqtGLzjeKH7;@|W>APU<U)nfCbKxSTITJ<&Xce-i$mxmLsXjz(nKmc?<4x*y?R4p5s9XACvmcb>5Pz=Qmn>MB&ZFFIifD<U!n?<U{uRP#JH5$7NxD}m(O^*>`Nu>>5ZKee^hk<)TNt8u(1uqnzVWR7(OyTm2g%l=pi+u!~`{BMGF}V=L`%8BW<vfe}%~K=EfteQ_)9=g!JeFH=!ccC&G9<R3SJEy-rkQ>cY2IMwMLVBr^Lu5*_}a#cD&sMARyybNDHim@2+-b$NNUSsz~#36j%VVSO9}OViC_x{thLhy+bR%V&g$!<q9{LXvqBXu|d^q^gt!h5u_%^%LBX>{EG08dEc6N~Tm?iYZy2lHw=B_}~cfOk5J*y}&h3UCz$6qnyRebYTrnPy+NaN?(2NHPyCMY2=vWjrFVvQxu(@ONymR3>l|{!kul-P`qE2;;VI)nqrX^ee;Lh{p=C`+?r^f<!Qv@C#rPU=B1Hw%6|-zO_s8X^3r7?QqN?~r!SEQg)*AZk@1G2Mmsjxi*oN>*pm!%ICSbpk6Oh(p`3FfveQtih%+LtZpzVm1nLN2pukr<FcV+}PSA1Gm>`)@nEHM8K6Y-DD&JBfGJZvRLXfBSVbm!amRcvP(K;C#>p5pyOJ`O#7t^&G47P^fPjcEH*6OQ`x^fg#p`nsLVLFPgQU7Bj)T+}+Bo<=(a}lB~&K%9raYclPzT5!=sk^8|iGJZp9q(|W{fm%CJe_o})~rso2B+q@9-`pRfht6#zn`OwiL;s_-8HoqQL^%4&OH*1ky+HA^1+k@9hPnyGE%y}=_IYJCo^0>J;+jsAcXj+gND25H3x&02|!3B3I|FxS+FGK1JhAsnp_kIK?cGYOd>>zNFX92frv<xf<lHdz@5j+-8gSw+Agmb?o3r)dzi`0!x0l%UC)(d;Fg=Mx+>jC^yI4*=j0^bM(UT3pWN%rM`&G?VG&*lF{#2#n=?(7lrf|rmOx^M<bjC*6fVxBZ^2mpCtxMUdUlyKG`a%&EFC!fctVW<CvOH?C2U1v<+XXIVu-TN=$pl6IBRAro36oLUc;OCWsjm}2qNAiizbwi7Z_ahe^T1bthze7^Po|~k{tfO*_^(uOkU&*FfZ71K%JxiUDr4V^rj#aV$kw7y1wuDv!iXKwKIlS-kc5I$LIaTR`QVz#2P*7Ff94ZwVEo<j5%Hpk@J9TftU>!_S@<Cz#tiuuESYo+$b!@^m-vCF!JV^z#JCt$>8ZOEA070eDsHBIddYX7O(*xkS9fMjXGE^&@hi22W`w84gzY*x?_}X24qUlPSYeY*c`w!UZYH4Hm}zZ!{w2;;{Z6dcRFUMYpxO*lgE)WWWS?kQACigm-XyfzKx>6=4?zgW2drz1qS%{q^z)cg|}K}cEKYuS>Hp79TQ<>&`8fe8M5SIp{JGY*J<Vct0Kc<X#VXmH+!;}W*@Oq;<C<ostz4%D&Gs=v5dX9{nHl{TSr!0#Fnvi5Rikfd{G;uSGnL2+9X|CZ*;0Q(HiM;eB6^{h&emnZ6gKZY!XEgQD;mmmGPw&#?6!pKr7Gc+;vQ}EYaPNRh;liC>(YqD}pL6lHOW#{^6rY+b_~aXrz6UEH%!bK}>|pO7<n!9aDT2Hi*Cfv5gQANa>VtVG*mVX6OSzn>Se{CWfy6i+F}YG{;Adi+HB()p5zrUL11%uSsgL<YVZ-!wg!l{?o2uUZ6JzUBsv_=!dJhYJb3N=mwd7Elb~u0AJrrDITlBGbqV}CzHC5k+LYvr@+g2Dmp_}N0`RSaE}<&>GsAZu#8=ju?a#LC(p;#<uaC*d7`tLMei8q6{f#t(0&hG0x|W?jkdr#M@ff!m{C^~?`>g2tU+0;e3%Ctm9xlM`eu7@M11oFjy}2|k5`)D(Ym)(i+Tqr3)mBPY2WTlH1@>gpqF4?&brDjAP!yh4Nn5+T~OG~nRD7TGLYR{bKjU^N<zYx@S9U8H~vpl34MEBiJ<ufqxd}Oh>UzKGp#g)F~n>Txr>5^_}6fHv={Dai>0oVb{YO94`{;T8E(G!>>0*WA!@(F4HoqdiQ2pUCRZrr{N}hiaooE0E}04;ZDh=1o|TzE7W8s9rm~ao#LITl?i0yWS&ee4;Td`oj4rw%6moNcgDnF6$(&x35*!j{ETxfAi(;RL+LsL8Ql`6DM3wl#l|6<+l)gWy-zKkAyX17*c7)Mtk}J~d%wu)ao$>zqUJ^`ogtS?Sr}rCWSt&1TI{<s6Ve*Ncqcfy?QWLdGK+JWy+Wq$nRIF6TLgbz85amiBP#dw7d4VDFX0S64aw6jz3+6Fm#w~c5QSzv)qdm#e;?bXc@vmcdQE>x&4P%%qMn=rrK^idsLisk7sWWuRVcW=j_|^ShGgJN)mAzhKhni%;mTV;Jh`Lo%MpHTdpwMFN)mq)>pbjO?u0!B72te)q5hOnbh-tO+Vo{+lga%+WVX(3NNk3Croj^yx#J~{P6;`%r3Tu>FHZLrOTLa`Sy#`>r@)D)cB_t)TfGHvXcpfRL+87~NC;ATIa+V#qV30Cf;S*m?6pW~U$uZ*aee%wN9JgygO{m~j&}2-Z;*}Z$gADx0IpP3eeMwvE^=>LxM$I}V)?sTC5msnHU05$GDWv(m47LLgKey^A?6N|s(k3msXlglKB=cX?3{9~)Kw?jVs(8w4+V}vMB$j9!tS8hBl?ijg4aG7bAmX)p%>d=wR9!gVAM5+$yg~r{u;ZzKR_*<7$|$)w37EEzjLCte8b<6K?U~@ALFcKM-TpnX%dYF&6*BqfJTGeqdjAOY06YQp%h<w?#XCewkA+J5VJ4KhNOjI*NE2Y!7Qie1sy$)d{l*~g_$82^N^K5a$IFFv?WDoPw(q7aHOjGaak}#cKbUIiPd%`DNh`|ZuUI+i02N-<W(GR=F~3a@Z7795Ue|yM<AjjP2*E1D_-4hcCgyj_DLg8F{3t`QuW7$?>BIOg=)g)$3sBwnFVu~K_~frhyrud(R{;mtvMOTTpFe7No{GH&SKrw3=+l+*@3)xLm6KomEl#<0{-ld-E?2a&ll^Z64ka8Cb48&kmkn_ceCB}2GKt})kal=JErA<|7Pr3Q?&41a=XhsyCDz@6`Rk@pK<|Zo9^F;oVJvf&JMB}1=j2581b`>$$^fN40vKq0U8mtims2KXo1n$q$`SH?X#(L4M!!!Bu;!%=7=z@mXW-n?n-O>%>em_`gZ-?912bLw1+&Q&3j-4HTQw}gIyLJuNg^09AA!7~Wz@+1$s4HkXG;Z#tEG<2z9&gAdp?H)^;84>IH3ri@G!qKjdHeSM%N8DL54@hzm~xWToS-y1tthSf<Y}uJy1n!GSjO6zqgSE7tY~#a&aBez!>HUu=>^-wMhWS2OGP`!rq~P29p#ipkrxmGAu3sc_}mE=GZC6F4Xj%{lc17t8WUNfg&zh7J+)5d@_I(D=Pwa`N;?<|M=zr0~n-xYmxy_klcJM|6h6rI@uqf>K{(&E#3OGrGpsne{@EPnA|=V^<{n*{eYVF8Nw)+{9r!){k>m6%ZJer5oDq7C*9sSvs}zlP^D1N0u}G|pC)$66}~Bc?obCD|6kO;wzGjOfqIZwFxm?%0XC}z<&rV~s)x!qXrW|O*e6=2>d_(fpVvN4a=6_lc`__h@n2bggZd$5mJCfTFDRMM^Ib7`kt!a7N0x>Rj#$}-H(6?xjNxQ18L$7iX+?iA!Stq{roUhX%cYl={;6~(K}foZB^c$L`BR^(apH6S!FRTC9e`5f9BC7?EHDecK~@{OxYv0);CL8<oF_e_<op{^@+>*II|0LY>!F*sy&m_Ecg_;gT!>qdAgLL6$*wTFT9S3Io3A$sO(M?BzV0&8K9Bbo6`~em@+#VZzAckre^MMxKD)rKMJ-2L1oDHXX%bpr&R550wO%>cs?uh_IEj$6i-`u$9@dp<*xojHwnP?9EG#w!gFy}g*N%+wCAY+FNVIto8~n=vdcb5CARt+$1EZ=UhngONqiCKU+B>0?Ql^wrdE4y-07D2A0Z;){0aXDJbcLkEnfbA>8sdh0ad~aRa%L5wnE!b=WmQUEQjeKc{qAssq_hfaR+ex)y=>H+BjHI9_3ex-n@!yHXEWoF(=s2|6AJgMD7Q8v4yRO=80qGv+Uzvu_%56g_a^eZFHcEgoX&;wu&CnPv3sVp)i_WIwJvvSGo_NsD&pb1HVH+^`VqQ!&Ir+rMQVCuW*i*PPTZg6or}f)DLJ)WC?@hUJS}&fNG(;lS>(J=d8VfJiyQB~e;PfnGG9e9jN*qzM{J6wu_+ePnX_qGDqIe^<P?5UWJM3rl*qNI`k`4#i31%*LZgHoNDec%6Sc8IOyT=cYcejmJg#tm{Bwk<L`3qtsEA^2S&@h*N^-^QtE=QFG~rvq;zu5jB01$qBoQ8QQLvtsUmHs<j2f=u8SgE&w9FH%mRXd)zRYWT>Iw0inSBJ!_qlE>9Y#_@eWf%Ck?-;j#=EII&&R~&R0|{_W<||Ks#U`xYgXJ?o7#QyllK)>Gb$9K@s!j$ml18|kcUNOx^c8csaNXp-W{tky+d_}hhiEd39ID8dNncjv_&bQh*azv(L@yKCSRRs%zO-@lt}qfL1{mWmtrF&mi&|0B>6uWQ(_AjnoIdUhA}>0mO?bnB6S%C^<PoY@*q=P)2f8jVr1&DTwWrn7OM5qsxr+@-*}UTzmQV&X$f^&w@8Q-ks9CP!;lQ;XQe7+jLfjr4%z<@U4qC`|5vW%C^woLCXpH^)fZKV!_VCLY$RTnY0jS{L7fb{Pm23ISoanYotZJDE~1FUM3szqxRaQEQaxL7hmY$}UEX74yL_g5P2o*0mPQwecEekSL~$~?RWa+rjuCw-sEURg$@`GBssHRu#YBxGeuXxUB8KzT5Zel}y~tIYp)cK~Y9hPSm=n3k)i}{ioceS`L2oLHV99NKR?CJ@#r%$DqKgj&jjG<q>VNmi(Jw}bHZdn(9oZPuM5L9|)Iw5_W|=!Wsq&wWUdmL{EgF_-QA7^HirdL!Qu7dJLgAMsIvtW)OY*)A`NVC`#|@6GCh8?<exD_G{Q5|Zx*EM1HE%~GHK*n_X;XD|>U@xsYa$X6-&EnqfwsmagjHkyR6#Y1MIu6G{TPWl_YzCQGEcanQ))P-y3h1onZ!a92~XL_CNz4u%Myv>GtKOtzX{>Xrb%s;O-PC?)ToGXFOi%iA_p3-PT@SH{V+w}6B++eR1ZZ|A~}_LW)l*WAof#KmIIN9=#q|2ougTA{m~9=m>e9+D7=iMqW!5RXysJQDC6gtdKGKIRsG86+causjIy5zPE^iODRlCF5QiZ3;@I4pVVxBR4+!*v##c2B&NvWyQm2ukIoO~g_FBk^BrYNmFY0AB;D9J5B8bs4wgCt4%+WYQa~miyfdmdE0Fc4KgbDy~sD~y{0A-Ls0rIc|G$;TC1OQm!ga9zmz<>b|cp-v^5D+LqfL#CrFgRpzfdmm~<SDo+(1T&f5J3P^G#}C`VqzK^hya5I2r|%vAcO`C5M*%S1L}aL9;~zn4jvFkLIo8J)nR2J7!TYHVIXK&00j~(Pyhl3G+<c3VFU+8aIixOkf08vfDQr_V1fw*Gz1kgaG@U6@PkO#Zg9athLqV@Qg0Bk^EOt?HzREbeLiv*i6`PjR8?_3A&-z$V>b8VR!t`kiKcB0x!$5kOW9~Bmzs{JpNccefY)B1l5H3&Plm=(Hx+5#2Xo~Rt}@X_>^)>Qw_Clz6XQ5B#FyGz#vX1_C8ywAruwN5S@lNbLC@i{`=p|~Vr%pIBqBm<d<@cqxuJ-Ntuw~4#$k#g7xL8TGA-4rg#AXRh}ZP!*Xd;8#!Q?%^<vlbhR#XVnH%wn5|)}qesKv`7HSCbrDLr*nWCsAA*j&JVSnAS?|E;8DT(l?G)%8;ZURXV07GU03=)aLa1`c&qIA~-^kNOt2}*^tkQ@>Z0s|ooSwsLa1_Ur8Gb0293>&ON76U9_5aPHaQbEf3o(g1XIk6fLMVd1YKndNm|1gzPQpK`&0wK@pI%_J+<D7WZxfqd0=!S@{CiT7ch@}?6K95*;8UJ0){wzVMKg$Zqg6Pvpzsz?hofV3x+9Y9w&|?>@gQ*u5qFG+R9G`jTIUURf3Rw1fY?gt(cqRr2%JWYV_BPbf;oO|yF9N-`j+Mk{Di$F7=oiuO=(7)cu5c(*uV3u{1+e7if=>mZHO`3Fs`E^;;0uG@$4qiNGA#PD>H^;iZ@h!{u$r@~*;zx)u@I8uU?PWZ>YB4WOT6fsocBtQB2};*xF`um!IU?zgTV;msNdF@16}nJ26ivM9k%4c>xO17|0Msk8at?OJ`=4}hnE(ekG+l_dmjq38ZHN2vES<D1$<N3^S$)av+<Ly$envg(4pU`4HpKHa&`rMr}9Evi2yv$!aqQphP_be2#UoDCC+M`or(q1px{~s9=@QUn-r+$6@XN2l6M=g>9@la(1OowcVZz(23+I|hC=@kZU`=at3WcsBZr^&{&VE{mvLG3*9)E@>sX#RdZSr~;GL@}cvbCi2t|hdU_uU(IIB^#veu*3two1=GZM$84%J~3Hj<qTovet|_OV}c;2Rwg;B!-ljO1&7>_O*vCFZ5Mp;X8J2h!tgYsDIsk-1?9p7wY;KHE3sQ7(D(u0A6hPmJGk)1Aq4!Q@2Rn5olbBCaS)(O7v}ZEWR2-<0ro!ZU)5wmn2TpKUq{-!dfS8UEOnEw0P>8utB0oJxyHZVm=-3Zi8AiM9UdiAw|Yl;WOHyE#JUAggUJz~!s3ZMRv1hYlY7sK@rV%~W}T;A&E+z$V=gM#}q!0#%9CgWa<T5g!j&j*QdCvcYtY6a#<@_xxXckSu_8+(;*pb?yfh=e%Fr{5nvgu3?nZp1L5*)>pi+c>*~s=Jc&sti<MqJS%aKT;D1&f1>w95(DAbqA=0(!`@We5Mj6;5;Q~8gbG&faKQ+Hr>$VxBO{T8KTI~ytQ?CRpl9zE?=I#0LM?u!@7_A!?3n66!kpg!GhM+IafpHyriYHhh~k4nhEI7e7V4wC09}b+e<_!B0K>D)EJ)Cdk6UQ9a{IZ+C$pH8^1JJR(QS1RTEmhMNs0>qwvWl(tKuPOPdCcH{IxAw0?I3tMhlMpR%wRQxHsR<>PJr=rI1<n4@b`TSzLt{0?bPj_#GV@1$_4}mq<YInuDLQ4;)5ULa=FJ2UgT@H^@y3YU+M85O@faROcq%tqa-Z(+>eUS~UFItMMBJ?O^y+uPIQ8?`kx|OXte<3^`deN2&psUMyUh%*LMiB8i9Z&lSb-G<QRxP?sMXW%5H?V7ZXG8Z?*F4(6672jQDgJ55W?=%?5LJ91q_e4Q#?Vnqn4*I^Eh4k0ID$&CE0Es@Ykw63HKl5sbDL{tEP?u&n|QyH$)GdG&{xk0yXhTxBv7TK7?TJg%_&1%tSCTNaIB!y+3%n_DviFpb8^D>)Swd3-NAdWx$p#&Y<W`o$5wEE6$s@gKlnA!Q)E9Tz%Wne#v8ICLbh2<PHXj*&hKQIp}ZW^T8oBHYbT=uFSRiO}aBa7=2)W&vWcb*cywwzoB$m0<AapFgmAUU~c4KM9p)*z5po&YlidG+#X$3u|hojG3?d=&eSu52nG-3MB+lam{EapSJc4arhZ1-JH{M<|i`<hII1Zy`MNmO43#=t~D6o-eD(9IQHUCFS72&;u@b@joA63lKE@OOc>7tX5%N-b8FpH(p|X{dzMOq<fdiwbg`ogC!7er(dC0Z0JxG?|4&o)*Q{vP~jK(+>x-|Ji7`Gp8TvX5-hXI>ISqNKYHAoCH75=6&-n$@K-MXN2(KN#H!K~V4%d61>$}jc0*mqKL^#eGb^{@7^!g5Bia@#w>jn%B%4LjTAJ*WtChpeL&5JF)5+tn9>>80?tMUM>R!iv?N5`X7Pl2h{TQbvp(e_kqf<LT{aymGxFv&1=jGNbW|06CvfrTn_FjuzBRYfF&jX+@3cZ#rkT4Rdns|%fN+SkZ_Xzegn@9f!f755>0tM~QP5<Y3XAE!x3M^24(Feo7fV+mP!q>5mWPOK2`R4H23R$AK9M>d~A5$yqFQQf!YBe^ATo0`vf}A&*$$@h<*&URZ$cEf`sx5$Uzx$R+1FEO7uYJ@+2n$G_5joYs(#bKuRC}%=bwOPXLr9H=aXe|E7<ihF$8EKi_{Z1@PF+d-Bks{PtFCa2w&oi5G?`<)P=7->J-9r}l@;GXx-Z+;`8=Ans2Oi8vr9*wtfLq1-xOx=ks&SxZrIhz_F6F+hpa?0%~daJ@cJ+OQrN=#Q0+nuz!7`g1pWqT%WGb08UpGp6Io?V^P>SBp#dtF^Xa_?e#v^$TCz9l(&XGBM9aHyoOJFuwduSRD<~E~c0@b>b9{<^h<ta4Z~B**@4i>6U*;U~M~@L#dV?@r4ozfj9!8z2PiA(XOXkNMYYrMQ{^BB)QHH@QEI@%y3`0gUNhuY>R-a%*pp;+_3RW&eQwPSNnuA}%LRWM$%Kg;3emt@7bd18FxwJA9BsbMhwL9HU&j9#a6Q3@C;l3oLt8FV{{s{rAw^$&b9mE!qjdO2ECqj==AY?#Zsa#o1o10yl{~E!ZwRS)X0NTlt`szZQ6H0o~8eouGJnZ|K6OXuNSO;QmkP1522{&HdfnRL_XZkh-EuW$s;6x&YI`I9bcNS7l{J!v~O@P%bwDJ5YBfU(!BjIQluIS)}|A)m#;#n3-o{F!_RdD?T<f2kT%%3Wa%?|*mtul*g8M5P7$A3y;0uVhZM2q7DB@;1u&3(Ndd1Y9eIGCKQROrwv6DU{19T^rJ`GIEviR=SviKT_p05H?<oPhU2eWY^BUJ+om(UPmolNwBTl_MB7&eJ>pDBeRh6SgcL#sSP&zB*Z^)x_(`u1}+j;L5p;>y#EU<oCtBWb+3hW<hm)f;WJO$=MzS920a$Mb9Gtb-3C92``7;Kh`mC>fM=x>_wCXiT>2<b+uvVTaqW}wBj-k(C1*YQbZUCSA4v(wsOTFMzu-{#L4+%F|ZZnxH?#X5S$lAGJqgmAxIQ&^jssfyzpblhA)BaAaR+H0Vm@ZP@}I6$V&m;76!czp_#DPARmZtRKJF8Z@KT}J<4k2H(psTEz5sZj3l6-)sN_4kHj;1!F#`mKM9OW8``U4-2vbZ#NdF8u01yiF9rM#%$Vq2u|iHC&Br2H3<a`Nt4kq_PS7Kec>>GH7hzz4qSLx1kOe<U-VJ}lkjT~2#fsMYfqIK}s?g>J(1P%sNO-^>HI0?$%s%26<`HP0mRM62U}>!RNy*d%Q|n{FO@IHhtMphZNX{LjsT%dMrj8k!ny$>0YLT-~9dYOtar|AjdyVhgCCD#U?z=PZUDHZX1BZ!eU7KseMwgqLd@D#;Ga?E|b3vW__HJ(Xz_M>E`p#C(Ln?X2noTAjbi}BZ;i<2&6)Yfh3*;(b!Eur6aLN7=Mb=78=ROPz#**n>>ejDfasIEFAcON2pKSmyL9UaNBd?sh>ef^x(U`SLmhsYlc3VKoBVfoqbUAYpwJre-n}3(9ecK5JlyI~1U-M8v!3|xSqwF!IqM)*Ki`@z3_7MzSSJ-QSM!N=<(g`VDrU?+fpV8CVK4Sm!h0lsTHPVpG1@cx5npa=}PnCBaAewVcdG4K2SGh;vne`>3NiFs_wKxoAFg~`zsX-K%@WOKCUOK@oFg3*!khY4<5B?~;PzVYUT)bueJYu`C0Q#DE)m>9!wmhs$!|ajrwoOf0ysT98JW#kCkM6BjnLf(5YLNp{>D7Hlvt8E1tV8jJ;e2_sJceT7rXjfWX-nxJC1&dD!OlKQbl2}xKJKPCYXmbmtpu5ZOc7=lcGN%C-FDj0I<w5w+isMHCs)sBeiL=r?=@7PKsHEZYW9B+KlP^ecp<5Z7DE2p6WD-UQ{|Y;zvr5j)qCN*fHm&Ol=HF=)k=m`g1)A=w#=Xf=YDnMu5~ibNnSA#H;zfedW01fRSA<U&x>HYMmIvs-5=9`(o+|=N%l5i6o#0VC#HkRNknP+X>}tic@ZgqU}pk2kSh$!H+=m*Ks}UI6E6s~@b9>3Ry(=Sv9Y?5Gwbnp3;+om3u*<-R_Id5A|hG4^>)K|iUTop%TG+mtZN580!Fh@pB;+p*hLN4Sq?U2%_$*aWkZIzoc0tenhRO8ul^cj=m1Iq+0-M~)BxAY^k4E|TUZ&FW13U<q_8^{2TVlA_uz$3G083=fs3A54tnvN39Q2txaGpauQ_TQZp(2G^IBQvksK$}t1DWI5I<w_xy%k1f1nnL3od9Vt$LY}#QAkLUiC#fPpp@oA&df$Q!8oyt#eNjfJBZ^{wtPG?XQNrlZ4;BR1zT*otb?k?M>Z{^KJX5W~gD>j~1FWwFT7WGCLCsW!GG#Wy{m7z#NkIxcq*-AJHm-Q#^9&TN30%f{(=CL}GD1<(HmX8Hx5zCJ+#ys0UC&s3f(MV9SjNz0N&7U>t9gumaqzO?g!FIoR2|>~N=HQ6hKlAO#%@1`OZ0yBht;_H+j!`bPjfz*<uU8cj{h5J_P(?0)%*yFSB}yFLTp!%l7=czBq`*U<Xm)S-g+zoa&+5fhIYPvqJnih<&}k&k#jME~g5V`0SG=PaX8fydV=)+rNX3Vl1{v&ivGWZR4>xMM;J)`IaKa>@lV=%bU?rMAWy!ror_yi|V#;nm+f)&{fOZym>k8QF&-=LM|7lF^pmlmomd$SMetKXqOUWiQm&2^S_A@>IN?xBu$1!=n4^*c)5d2X!MoS9_N5>=H=U)S>!E5Kvsf28R^X+a%%5f=ArLj79c*S=Of9tX{N|(h8Nz9^di}@5rPnUOLe3bc#}+B(^HcR@f8?w%I>1|1R+L`T~H!Q?3Hpl)UfIFLbdp#1m+%EhoRxFdQ#jK9Mw}2T(Hc=BV)bB+e<5*<Q(e*w28Qp6m(}n3g`u<M%0mw3@H8h=*l*cNXs>H8c53vRA<UGp8>9Z)4q<^*XX&J+k~v_~E+lxN|{gmKECW>cv#)5|mp77w&$|(lHXBCFmJEwPhpRK<#e$vUl2}TpQWd^ZpGE+y!tkLlxB>z@i49tZo25zh(Hk#4e)`xXi+3%ho*~55!qVm;Hj~?20cDE{aKE-k(Nsl=k5llo&oXgrra)d!=qVDLTKj`^xk-yBd8;AOCn28XD|s?Y&-c83sp)8`(5qO>_0J<R+i4RtOZQ>d#g6&vR4n&bZ@8sit|vvL-G+?9n|bAIehO|4V>XSEucRPj@?>AT9my8XIy|3IC2?2q_YGv1y>k@cjSzJ`R44tB(S*vS;t_;U9h@X!;L>omb9sZ!v3!bd%uLnn%ZKE%JT27i~(_ZH6imaemccoj2`ZPs+m6x9e0>tmZ|3%js`HC@WwZV!&~Are6haeNgg#N)sTBEqFGK82h;000Szc0*OOPMdCdrThW<_8yCy}!xpY+F-(Dod@H253k28-3TF)Ju>NwKzwE7?tk<M>BjB6qV9Yns0%_sOqh+ILYNQ5_Fz|sjkN>=?&#3_%3`}kF?{e{#bM&VEc#D6AwUEQW!FWJN^%_9yfw1w|O8uO8Zhuh5rS!^Y<2pb*r~30{1KzSsrbV7i)mY9go9F<l>+Ju+p#n4j%s_vfCPaPeY{uuGnkL@>@FQs`wM?svEUkMmV-S~^tPd+U9pEOlh1+07(G1o#4AN+T{67a66(rQ0b%4XYrL0y+>ltJ*k&F(cinvhZ>c1ZZI%#1o`|1ebSb{LMkF#^eXQDn|qUvqOedUryZjl%#g#JJPnfze}0_wrZd?52A+1CW%3_mCLgn{ndF9TsAATLWBPN%3BCMN?dt!4@<vC~B}=W1zT?98j!Ogo2!fU2>I5d<-i+TV|y@fw84gHtDWdx8au<c+`$1vmHoaEmSgo~H~)C$@(0rohX0*dbu^l6aTpT-2!Un%wf&i00g3s<VP3IxA-MMfDbmrtdN7ry>flvw>xaw-eY>E|LD1O{vLx2$y2{l;P4q7Pxjufc-i-Qv~g>Fl?IC`HN~zM$(ZV7I?9a5c{-A!t$)+guon-i?7T!FAkf&Cq{H{M2Nq8nV$kwVTG2@a_^{ABM+7HK3m8N+q^oD1K2Z(a}kkv@b8;gC|`pZ!Z}J8tF>l!6mAi$bPaef4XV)(^o!g;qqbm^)v<+idDP!a07~gS?q@x*Ix=HYXp5~%K$T=p1h||?z9*lOx1&@Rh<fVcDkmJ7yzM{U{OR2TI82>nA7H-#syPLjxdy?bbxl9OSE|h|3cF3uCG)8)E9YeQRY~bN!@fmXj#99LIgh0hp&#NH4bNcqv(`Bn<i$#!v|8pVV^EO7Bd>X9e=H&tPcb!(M@tViPGZrDsghQ*VNQ;4hk=R6QaIfOGC_;nYXTbF3??wJh_JK)<ABI_j<7sb-}e<7s5Ii&2s_!#`N@0Uv?L@cE!>vWgprNg5Bd+be{e310#pJK0vAa|V~Vn<h?dbJiO0kvp`v<e38pfzsIW_i01fWCr({G&oQssAPTlN;3W5opsMba-V8FyuizI<Z&{A|je`At5hSAv>>PW+?QYj)btGQq;3R5B$P$E3cjd5o+Zj?oHi<ms35w%2<jZSj&%Gk}j5{ZRf5=|mB5edATF2)uwu6DB5X<YXYp^Hu1tTIz>Q{|{4w2jEO;sb*84u0WgMc9z)ve~ZwL`7)(h!QGO%9fe5DWEsj-d<ep!M8m8om`L>-utNBN_<9W&z(-^xpk|ps!HOPN9C@fs$yyqy#_lYGP5Gn(ta+)cOZg-bjPw&GrNq$vS$N2Jv^$$6AO9z(NA>U5Vns)*DU#6I_%xa?!SH+;l7m&N{Lv`m*Md;$8~QREPZh$iQ*r-MV7e9>JC?5A4??Op!2UIAo8{c&w(s1K8&s2lEuurQq+)Ofzmn#bhKiV0EMm!3QEdkOr=l?h0uv4%idg(U=mtUK~0KT(Hl>*Zbbp5K!L;*NGMocp$rL1VlD*Y0|}rFRWdXX^Me5axp+JlNt&u=fnggJiwo1JSXdw;%*7J==mrG{L^Y;|(xnz;qYyeJ9iG)-`ZSOlM4!*+GaIPFXIf5WR{FG02-GeW2#5vB20|K;CPZ^t%Oa$ygg{yeg+QPXjf7KC5u%^~>Ewiz15!?iCZV!GFq9PHG@Ou;Q0T&zMWa<!Nd#0>P*BVR80ur`W6UsBv~)u?qad|VmV~910fovyhN3X(r8X){bbt~eO(+J2jPU0rGb;`gl7q&9E|ljK%>m1plc<HnVgUsz3e5Sb=qFk$T2jX|BLFB7Yr=p4NutsMrKo5wFtc*14H8X1ZsgZdAq2hXdVq5ib>9AZ=fk#<SH~A))F+*cDkkXpCzjk6KgaR^Id+EcF=)(F&~&W&y<Ug9v8isTv}tC!LCuRUpfSbxjmh|tS?&){^14gc?`z}hbvd~%j*xN~AmP!@5xFPFN7=i$-RWx!Dc9IvMo8DSH+G&5lo9goH`mvL?NRTMN$b5j^?ap!3L0MWHQilaAA5cCimy@9h{x0s-Pi!}a0f!_p>wXu>Tsl%B&j7-I5S~wq|-K|kvUhV`5KuKhebgTDs{-1_;u^x97gCgy4|F)+HHHx5?}FOWGErGb@|Kdz|gRkS$cG^U0p}X7rG>b@imX>^##L2KQK6SgL7<PfOsyxeES@rgLBBNr=T(M_H3NE5Ub0Xd%<U44Y|-|Z20i;J-*5f>AtXG|2DS+%NXH?K0khtG4Ma_y|_I1+;-gMB^@_P-I`cK=0#-pjWfOBGC&}Bc-Y@w31xJL?tVtF()Yp1%L5Pwq>{BJAC?5uU0c6x8MmduBmRH=@i9LhWMt?AO(1EsoJupYEU4T5O+zva9R%AtY9$s5#jPR>2?xhW!c>krHM^(e;IVnzj)<<xf?#5S<N^a-^MoP7P!-%kVKnMcmW_p4M3eL}ghMy~12aNTYjVpvf>CVCtQ<XV9lgQ#>u+I8xr~w)CX{GOnGlF>2NXnF?(JOgc&5iQd8VhMupnT3IPR#XkvJAgA2OV1&dbJTQJsoSiz{G3!;mN`lK3};#h4hnVHFe<Bbvc585Cw_=!b+8nNbgN!}2bIe<@$wU)?Q!qjbApZjA3ebY}Vc-m&bD+|S`hetv&1;gjvPPe?zauJ`Q#ow~=@58We-5%TxS2itMvj=k~UdX6JUA3uiv5(uR`sH@?&r8cT1KIZcL#eL`!@<-?k(pVYgca-m8gF7hQ@vgsjyxzsP?lKDD^{dmp3}wq@7bX`jw`}jNi^Lv#uq&I5y0S84`0x+9d&&LV&)fAs7rkDQn;{ZL=OkR$ScSP*7RSdgJHr2O*&C&^bnj;fA>96#Zu@;~*%C@_W~njt+ugX&Er03IS9*NR-2BYy9_&IoPahxs{t^B|$Ik2Txq?Pw?QZ&Zyz8s*`s&JXU*v5*8@z0$*w<Eo41~Iwnu~nruHQOtZyEM$R6jS#74S^F&ND#;O%yqvPW5k_yLRlYu^pLrW2`8tiGJPn`ug_jazN0l6(V!<ZQPB)$%f&BBV0&X%li<@Zh!t78voL_dzYnKf3MG%HSOx)KPx|O>CJDQ<Mv<uYo&|}pWJ`3q3?s-{H~w-Zultq(OHJPhrr)q+$f=J-d?!>tE~Ir(m8J0D2<7Ilx^J?Y-+t-lrCbpq*<ZT#j_y8?f<sd2&Eznm*sS=Wg3#k`EyMsBHZ`<+x;)Q;enyGNi%;(cK`euN^gGaZKGPs_`JW}(c^ZM?(X01im>JLo(`Vu`0@V>`?c+JgP|9TSDgb&K|COrN}3=Qg<%^{^LxddYj(M@O-`}upf18_7*Eu+gcxHkWJ499Xh9U9$ihJCK&?}`xVVtmVQg<3cl(d5@5$#7M)$bza28y!J=gkOy>T~Q-guiM(lz0b)MC@HAp}Cl01qKE4)hUd9+Y8Sf2I4@=D52dPGnY-$c?B-w4{ax0kF0|<__0o%c7deRf-;t{=isXL8F-<eKPj1gz;P?j)kMrN-Xj!^_GGie%tV)WDPKPUY^+V#Nckr2{eT;*gJvPLO0+BLfF6pvE?5O4YnfMFr4R<9I6aOnoy*v(F&~ccv+=kBw);FWKt4P8X8D|EDxQD=2eT0)+(*3#KFX;?Wn1mxV4HXYB632RaJjmxn8YZ{TG?B+jpDnBl*D3XRZGVO5-P@R{OM1v~0y+kZoaM<4Pkem*Pu#$1_45^HgsZ;NN8Zsty?rgb3&Cn6qQsmu~R-wg)~@tcUTniLFVJrs?sRn3hh=8_%a)+=XS47-eDJTu5vqnHvyQ$&4g(BU&u#qBfrOwkZc}TJ9!@gJV_>VMUXe#Ajx@RII=jM$|AQ3=M+}iK#<k^+Zi7SuUhIZ)CS@DLac+o|uxR_j)C7wpb?705)qgI}n(#DzM!L4yr1mtyfc0Ci9?yAwPSw^Eax4Wf;SFOiPA#bZk5v4=@@^zcI;N8(os63AEd?W`wq3XP4g0+fmE=%<ERKe2&jCce3HX#@Oxcpljyn8zGF+qrwPV`!Z~Xi=UrL*>W@fZ6`yQ{C1sTXp45-0h^bol$Kgb8v!5z<3Io$9+L?q5_vozM@dBY4rJm9(+LhFWkF&zB!WT+gRDUS0R{vHU|=v1AOJb*L2SmPheGbQ>uZNF!M?+_6Jf`udTG2$R5=#6x>$RHwSj>`#P_%tP`6Bsi`AjPHCJ+Cy=X%bQw}o1Os`23^OwV74aaRJB+|*}S8d(FmWEh0i~1@JKXb>LHx|91BVAaQI?QcEIbhn9>W(*<w<jZ{;n(=(#yMyM{YZjlL+)t{(xHNzwdi@oaJFxlJ|RV*k$afu4~Zs(Duwn{+D(;1G^5-Y(%`jUs|3sUsw0blbz1o~8>p=$y|}J~W&5x(TqT)p!%|eha`2y7&6QXZ9i1=VZa)VH+5Q{>D9WpN$Ib@7jw0cx<IXObqY51P_XaXsmy?^!6mXrAgNW$6TsXW{;h}Ycx6(~dgm{Hi-t=Y;7%||pRp+Wqw>cKa+qRZw+h#9`gFacW#;Ry$rP;piJiy5x_#KY1!s)9Qy!_tOMk}w#1B1yQZ;Gay#Q^SUTualT9Wtl{v@I?6{+JdvxX6+%6EXV(p|iHpp6im9L<MMug7gk^0xK*7@rOHbo&&5cTAwxS8(W)iTn|{ON6j~Eq|2Y5C`z}4i(pUh*Tn_zVoT<BoNI`0ik1(hGbPB>(TdX95qH;E%9UoYU~wIrMzSHwOn$32i~RGwHZ6gqh?3>HVRQ96N|F$FHoxXe+_TPTaGq=^Z;Q6%TRzuJxVV8j8C#M7NZ#R7mE@-Bag)DFj;+HX4IB8E;5eL{g``R<EnFMG)O>dhw<ru@w{MIQnJH~&w_2v5*#!T+p{@vzA9vL;8DR@K7>{&SZb7wZ2&F(wjOc11oXTc4I9>y{GC*982IkSm-dCXgur6T`kmo)!F-=zPEMts4dO=myR`mf!&#|m>jJ0+=_9W`m2q^*2>5*Hf;0nRHjd1Gf^*cDrrTNSRi3R!mrbJf&=1yZE8F2S?;erzRb}3nmt<dhy03tD@;)Oa$=zm4*3PG&la@szx|9`>tfQ<Hc^r7JLl|ZrPoPKGY(*&<vzik9Q#sgVh(z72pITj~aHi=MA_~BHL$RvUR8jzMmKplKTNrbIF1ZwC|QJMi4ob?rp7PU++joV%S?h#e5$RSDyjVV12PtSz%7o_SC$HJTlSz-=&9|$aXSdvxeIIEav>KxR0&ZKK|Rrx^0j}(E&Tya>1fVe&PGK3+R^cl9fD|l>(+8+1W2xsj2m^+qb_%*@=8I+fI_VLqya)y{zBB2Jh_Ebdw2WlKhg>LY!stZcR=M+;I$}F+%NAj78Xd-&fDxXI->M*}SGaEA3xWAyy06<~69xRaUrJB=<2qu-ptc9WL7S>`n017p1qqgA9?LkL974kPpjC#OS5eGGUAR3VmDYlJxl@`Uo#*@4xg`t8B5jZfTl8x*qU6;M7;goqkpo<7Sv)YfGpN#c7fOdE*`$uhBw+cB~-+!-ckR*Jot6w|ekD@)>T9O!?t<>~-{$hC^gG<C54w6Y<195$m_hEMi?k5Zw8ZhB45Mrxa9=l;*Ez?S79xiEdLjdK&v>2KLO~s#&Xao{@MkpdB#_jzVay?uH)0n@0%ed5BTn_`Ipr@}jXkfl>pcI8I$9UL^^v_ehN8L#6oQxZyp|C_7(ZCoa)$Y*kyAyN#FnnQl+h6~NC^Zlw@Yz@tR#6F-A-hRm&g;y<!AtY`6oquhc#(=^@*(YTBWIQxAx@C52n3|(w_EH-^mo7Yk?KG^*QTJgIaw)}E!kX<l^#B#c0!1RVmX`+<)yS308388ybX*XL-MVqNnhJ*>x3v;*b}>iwj2$~3vllm=La7-!k?69*m^<TtKFdYd^;IyuZ@ev9_DX3RYtt)b!8XK$vq|3;lL;jNa^rOor&NTmg0gB0OkS$^+6DjH!tBTYeviH);d$kCBvY8e(j?}^h&9$Om4yCbI^gcg<ig0)Kj-6IEHm%_Vn!5kTMx``Bhu+G#MG2!#!ip5QE}YYe8Ne8CCh=6wr0dJYv=cmPa6G3<0E@=p*=&YM{1osH)NW1MY<P)xgjJ6}4DgWSL(*g9d)xrqi|t5rVD91LbNJ5SsO2nn@St?~%@?_kpf|=&4+{>|9XICMvw$Nv}x)7OR3y*2)VLdLQrb_xGEk4*ai@)vbl|l70A5T?5dUh#rg|*{$BJ?aJ<=Wyh!PXu!~^LQO}&e?4GWX{wF@-2u-V1>eM09(-DG(GI2yJSek~Q-x!jS}zPm)I5ql5O$%S5i?8!Yct3!*z+oc)8{NnK6{TVj@%xcJvbft;VHSOXa^`_FvGBf7qwm$=7ljW^T=37m$9@eLKXS;gc8TGZ!)CRgHuX#mgu}aLo7nO$7P<na5WCeOkd5JABE%A);TKJO)DQ|YotGqOA!wQ+srbKII0GJ;eW$6T~y@bXqvtgipdKiTqR?0&1zGpdj4`i@j1D9B|^5qKyx_f0m0&Cv?-f_>KJ^i8vT*JsA>Avompl+VZCgdgR}(cf^Oo2P%<bZWfF6$&n&{HQ9rQ!k*#=20SktinR||%aItNgf6uS+;WkYq8z}<t0vA69W!D)&Haawm$s>H12fk1wltiS%LX_i)IT2pl;d}72^G6khc^#z!!ttfnwQG7Ja9yRS{mX;GlSp{!{FzOJ>~rKM;=gha5R0dgy0s;2_Dof39$1*N-gsSMhEJ=CMWyYLK4k$b@6kWJ%Hd9T!o#@`kWB24zE}03-W2;S!IKH#F8_{~(A)0MHf_^t)hTKV9vm<ngQnj!K7d$K@!<P6Nl1h-2~G8BknEwFBE)Y+5C=4NpXtzTF^E8e`~(qu?BbN>7sNz<Dt06{wI&mX)L|WjsM=+8iB30_Z#Jp?)E@OS!Q^A9^7MWH*s$*X9L;w37ZcejGuYU2<`Kn3(ypK|-CQ=NB4qFl{-f?+vu7#xIXHI;v|jBCpdZpcgPWX~bhnKYoUJSM(?-qeo=Jb|_2!a;<(x<+?9w3Pfox%Hj?ooRwWAXTZ>cKX5F)Ult9#$0N31UewGXlBawi9pWSR)XRvNjqAW<l2@+A+jaYsLwiT~XmlyMjsOE?Nq)XXs78_<dzyW_#{xw-q&Tuy(VY+@pPVMM8*wak+w^9~Ygh&m#@U>2>Jprzs2L*bfnLWR|xRm(DAm0t}4rTlTWqyY3RK_Y5F9NTWq9N^{rPBRtSn%}UBjZYcFk_zP07!&NdmmlZeH{%1KinKSv)iGG2e&c3*n{Kl&dihCO$TyAI4xT>yZ{gd!5!T2s_z*4|g`g}mt<Ri{`$k6FSH>(>Wy`bV*(?I1XiwQo9Gc%w3;6dW9PE^XXPwG~TT~WQTl_<YYff^&H=^B74{t<3_2H^MLY)i47B><=r3XMD^ANX7H1dAuCcTA+8MW>HN=x9Nf+TD4um+GG79<l-t?oniZ>h}3qoW55lOXK^@f0EKj;!p?jTVjoV)0B*qp#+?^2QZ1$6BloSiA;L1EE>~-xdf=SKR)z9jUNbsAhcj%<bt%a*{omI@{g9Nq@*@BV=yCN*nhOMxC~)x4xJhA)Fp?P#3s@fvdjb_s0Ms(H+wmX-zKd9WYyvs`LvF5eU~bX#pXe*OnmiXtp(Pf{@RItP<8Vp8Kb{x2a-NpK}Lw&JL2@!EkfVe!zrZFxC!+-8A7C^MwU^F!ls~{*Xar;1~6Q0zo|xI<fryl>3WGqGMsVttH9mo3ezYV(#YYv<J;iG~eoMz(3(xzl|0~+-qk5Z_j*H4TnqlL}kOn3lRK{1}co@#1g+=7v*Z!gp$v=*N_*=Y1JI4y2ygkwysn#Tr~86#*A{4+pyMCEiudB)e53o6x`m|^oXZf$a478+P?W3nY;3ux-$H>9u0AIHoU2epj`rK-0P-1W$<IZk8(jQ^H20==?MVPw+gN4)hnS4K~1tBK@L@vZ(>{~oi%qTnypC#{bzN)ZcdB7QKo+R<+m;r26xV*8KDcXd=^80Fo6^Vd|LY(#n2=?dscldnRxc}!?VthDmKV()8*=uG!n$_FyQLukutHOC<>tVWiiu}GXNiNBQgBJVSnhKT>C+<fB>5VjR%CF$)P!R!;rCMw$40)fSiDUcH^5>h0w?6*!X-l9(zA|y?h|DbxHrnIS4zi054qQs~6kvTp>7H-)x}J999%yTcXGJOyQ9=Vewl9WbGIBT%A!ch|w2ZhwBGFK&$AHo&>WN6Ok6+m=>@F$*6OfbaV{zHbANa%Q{Sb#?Gl7(1+F(&&Y`3dR{Dgj@FN4^<N3O_5!Fj0P^7$>j*q(pk#fo2Rs9Rd3!MkD1XdG!b_K3Luvka$7iMvF7=Pm0K8SzZc6hC9*g@3<b3jiu%5-uFtE@}U^L&<vMu29wqZ!Meqc_a{ERNT2W04!w~`b6KJ(2#SK1iVjr_8#P|<tNSyT9&^TDp8E$<Dt*O?6ot2wxv)PShLi|!c$+I>**k_|DEASX@st%cY;#v!D<1vcamQW#Iz_slG*0DGgUCXmG0ZjG^n$G}ZN+W!|<A;a{(f!h~z{g}9F_Z_GMjlkL9ZiN79p-GNZFHv5<6R8!BG9a=&M5Yy!OQ8-trWsI|)22aKmypOVB0I~JZ!OSZJA&FBkB8aFI)ogG%LNwu{XA*6L|_@2Bh=qiuzsC_IN5FyA4@rLdxrvlO#VDA(+})&JfAJUmVa$WtCNl&c@q_#v6rFNXW`yECeX3KwKa<JP`)w+_<ONs?|CnpmWDUhnS`x%Kr*T8Ehm|1li-quAv3plG&&U{trg|5YpjG~psErxIC{P(Ss@IC88iL(f4@XKc_GlK;^U$!rG!531{ktSfWSy(zvj<v2sU#pJEtx=8UK`1I1=^bT!od<a9>(X^lDkAvX(`KYzd{aErqnXWw_-B*ci7peLYyAQIl*&X*Nci*tKc>S676p^+;=^jQ|UkCQ*k&tiWTG6NcYA;?&prnU%hl(+I^~$&7Kn)?|*9Q^;~^)f^f6$}(SVoei!Y^+#(ibU4>9dDaZt(T)jKnpl%U&FRQ@lUAl5+Yj$+H^WM+`pQOYb|VSW?rXcX!d$Wcqj!|>wG<#1RfRr@j2;BSO^%wK!sAqmTfbtozfjkIlwBdyylZaZ8Nbd|JTo>K6<divvpE1S4WxYu-F@$MD_-~)Eoe$G>!VBUs*r@yQaz4hhGshS<yZK5#%V;L0%dww4N_5tr#hp(wL*r|{NiEp+}X=mi7V=Y@==8GmTd(EDQub{MX3{x+*D*Th5>5V`HQe0It^bdDVYe6NiRtLa$4EDp%#*ktL>+ix^Db;Jh8D$BHA||`d<;H1&!{vY7O?D$Az8T#J>uj`$6}jpP<svGS)Y}*ORXehXBg60RS<9Nc4P29m6rC7m`1*>Q*9Cvyk4g{ePsYPbTPp8Fer0+NtEtrYS`e0>$!@e?GJ*JC0~j1RRwEz1JXc(!Gf?*euxp=XgSe!1jEJmU>jY^|BA}kRJcoMPtNdP^}fy@xp!7oex>(nXwwK8`YD7D0&H)cq)HUszqI>6m|dbKRU0NunIDMFcpIiTr6Ijp;GbC`j0V;sy|0R2kW$i#qlRRXu1$*bLO;%N8Ro!Y}B(Ok}Ci63G`BpLlEpeEe2>d80|vVdb>)gj>oKO-fRky&RJ<{i1Z{u?Xu1SsRR=$nB$wTuBH+@&i^Z*!~+FfFQf#>yU8bPoxW<>br3~2JF{6{9FTzpl4qh=%Eb71PZrS!3v~!fZ&n;1_bBXw)ElBI1m3eMy_tLLHV8A6*p=#f7+VdDuD4Bgz=P@2Lk68gX3AoNYCu@w2woeC-5`n3p_NSy^LyYi3k3Gwstb5cfS}1~dC3`(nl(VE5U*3mdMw9C3TZI5%EK2@D(xzhp0eN!-p$|3fd6(`jYtuXbVrJCeG^z#VzmN`T~z$j_(C_unPJR9pvoQqC?%U|5U0s)UsK{YgIzrHv(q^2P#ge5Bm^1PMFmlqaKdaTFp&Hx8>G^4FUsTJNMc3VQ^j%%=T~VGD7)<=cvLE7k<5s8?02ac(CzgOq#V)GdU2ukqL)27mX;ECdmEypPm{eg_5m1t%}<n3fMFhTfNuJtSTUL&yRGzoB9CU-2O&2GZSPGh2M`d`#y9}6fPw2V4(_9rw!?}d6SG)zC36FTDzKod2AFS{0cT6?SDc%l>9_IxVX{F};G&UC`U3aDe=yp@zh{G9<6cmPpW}wpY5K2h(G3h5SErU_n+lP-s)xBhhWRGgvN|&~A3`7x_xBB<)alLY;M2t52<j+*GV1;C`q-V#B-m33<Wf7-aIR~8fPjSxmmoixVqMITLqTI|Yi6Q{Aa`da95H|#-AT}`SB(muEZR%k7t8d>BK2Fd5oGyb1AePptdfq;5*s<`3)o~3<$NuVVivf-VAq=-UW$1r;Uqv^Rs!5gq?HBV2a6&Sw$?Pd-k~cMTy)tj3Hq@bDFnJ(Xv<&LJYQKBTv`R%uo=MIj5|Dy1kwd%@&(4bD{#335tGzf4Q5Qe5s?=qg(xULD)#pGDWbtU1$RGh<<Sk<?nR~Xx_B|JV)F!Mf55#{F+h(~WJ6YtWEXnPI>Gn4cD}u}Z-e0XvQl9=;9t)B<qSM+wJ1IyxrG}mbzP38zL3SUD*n?s7U9gZMA(X5#NQoBnE94?#8^hc4I@{Goj3$a0UWunnCqC)B>>b1ohtadtc0p8sORy)Dtqy`@P>kK>Q0*NYq3#eI{?BL^AZ{AV04(+4`U`yUtUv?3rv1Ye--q(RI{H}lp^-}N27(KJ1UL~WBLovRwmJ4?eewqtOoTmKvJPiG?HhNGG%|*C_RO1R|N4-){czqNy+%sevbMBKM)QVL<E6N^c6^WJqr9DwA>IR?R%}4f=oWHej=pKIkbC>Ilc^L13sf9=L*QGR&XmF`zXtp%>{~CZ5?z|=kFV5|NVA=CXtz@5YKgh8uNjL0KAUkXfMNY+4f`B>X(`iH`I6Xtt4}`6$(d&b&B+SB>`{chg~fy^FuD6WJ$h%c`Q+mom*pZbeT=%a>TBN#gJN=x%uk5=DlJvgjHPzcT{!s=+&c<THUIouxfO~O{zZ`Ey*#Hotgt6Xw0VijhDo;xeHXO+i+n_=icB;U>FjhkLDuT$j-7<ub4EBWOS*^Zs}O4E<Du&DvnA#v&+od!-HfvZAL?%UutXQyxnO1DbUjk*BNcYk3VExvL`i5Ip_aS;0^g@y!k?eqMfxSdQfLpR`-g1twWa0*0}$2VW)!n)lNG`z<x=dv)h6LFooop?u*W~Vz;*_=<}#0{+*9}k<(|So*<_TRgs4*?uhfcS<0+k;5$YLYGIC7Xq;a)9ZVVaW-OTdyP*y5?#Ky?0_U@ke^&H3$0@vWZKdSq3cSFvPy;lSube2m{&10>vclHd64xSb?GBv;N0$a;xoHc%+WMbFcC71TB?sX%x+8WUKi&zNgC)OAD#GM4P6ba%Qp|?dmX*d(5iYr*M4@NLScnjNXWM+e&Vr}Z1#y(X7l+Aig`u(vt1%OL#b18c_~A@CfT*T$GCWK~h+^Fb8~JxbqDV=6OCrG-XCB|NcGfoF(}LK=fCUJcU1l{u@q9l!M|Y_le{4TDl_zuw+Ft3zq>nJd<KXOrF^k=w8Vwl7Yc6LO<3829Kq2IZxKV>vhO6d6&=gSbPE_AIbXA8c>kA`P<Dd|F0Xhx=6q{Ir1D8LLhYqR6!YkNE?m_ccQV6aFc4GKSLH$G&jlSbELST^&<ri!esjaQW2=j)OiG>H8zT#~xkbN;M2POFrUD`<i|IxQ9bbD|;YPDF}ohc2>5gaE){G?HlCGeQ#*g|bB9_CmwLqmG$GW$DGa>TNF?_qTpS2<`x)=Co)T`f>%dZKLvCHTvRE8?_IzLtN&DAypH$kk{9V^k>k)}Hb$mg3?Arul8BiU6OQ#;0v+9MI-&dmt>!kAWGoywjIwen~acO^Ir2PbDj!5Tn-*Q-^p#iV>Y>oy}#nJz(OR3QL~#j}5ckQF>Y=NOePvLFioqj-F!-!M$c7S!0~X7%lYMwi0gSCz1-#e}{4eSdI(br!T2C^)4t+Qpl!f;l~@=ykPCTy1GKq+x0u%j>hARa9UntL#hA7>bmyDK_?i3l&ISA&^iK2Xg!X~N^w0F`PyvuC4nwtE)F`jZCYfJ>dG07w)9n6)7ODmMM~3i7)4tlP){9Y?Jkil5xdNp>S`FN+2y&Kgogy@IA+|^Dn(E<1q>nR9#%{u7iO1h+6vNMuS`md;>@A;WvU>}TuiRKts)Cb-WP3RK6(+fS}kO%Hc}Cb>EJyP48+B_hTE@`jII;e#9pz`It7H(O1Bl~dv`LH03>?fU&}6DzazA(i<z=aYS4CmjZ$=j6O~EE4|XzoBZ3@7b0LL(Mlq~EERAx`ihYBFIMyj1Eap2_Mdv~>OF^yQR*RlVMW9KeP1g^aBpf{B<_j+Zm#$!&p`7uAp2{@egYQF8dJ6yrnoE^Jef#Mqj@p8XhteK`6*UuAG)1$4c9<rwrkPGzu_z&Il$P<NN<JY9|2)bX5K)q0!H4b=AU&eu8(5i|@=W{Rc9-rW<vLHPDlzO@W{cCxR^Y{8oZS|D^(T$I2gatDsgU6~fkx<C84B;mnUEPk=cQ}E0g%Y!;Y9s*aO@2UbTB<dY)JfOmApb`JmGWRE;J2)r6pfA1<d!wZ(y!?iTlfDkVKN?QHFg_N<7t$L6}3GAAbaIE_4Fr0CV^w`h#9@BvleTMy|X(O`p9uw6177CU8bv&vbh99?vZ@+}a~9P>S<lty1yg4K3v*$<tCB4t~hhvBy5KMyZw84J~L(BalY^wnT%2xN9t{X`N+78~7DL8e_t89x^-qrO4D|3*ALhMZ~fuUJiV1&r7|9cchV%Cm>F97u(S@mK2k`Jg~y;U__~2@bd~21jrUK7G%NUk-00iPeZMXig;IZ>Sdd_Q;fw+THO_Or0+pG^}SZYPg6bji(wx^R42aXcar25bHV<l>1_x?FD%Sef+reHj4X1PnN44y>tmLF0iK9#6oiMPjlXADBM{RH^H^>GMp;^ViwIjaB9i&O%x4RvQnTG^A~jPDr$e0|y~L=v!*NJ;EReujf$?IsR#OO9I=1&+QuX9Jf(o=P0w5(V={MYMSnN#jql63zNc3S2rmzvbg{sw}(xy@U>NYSB;FGQghVZOwJ}CzgatekM#h2kn&D`Mf?rGDXjIqxT`-O%3<s!wpIe4`xPgbiE(eROXv~Abh2^!&fzTG)5PK$Hw4!1$BAe?pknd|-|B8I2G)i`05N;-Aktm%Yg<w1{VYAEJT!)fIzQ(rcuA|emF%_!@#fhxh?IkU}*@n|91%7EZjnc?kfEEnUxhtpuA{ub>Zapnt*|FTv&JA#8xgVjI#sVS?j4UPHFwg-b4{SLHiezFFh<q4Do^_BO;wHgG*IEL$kz@vX%Kpkm?ecvmOvEn~;X`|Ltq$@{%;!^AcNDagTiHwnJMk!H7w<->*9({+(L|OoY;q5({M4Cr$cy~9^DRhd>sa#JvpT8D#sA%jb2z)#l%1TCPqqins*Y27g1<3Ct$o6BjMih7|_mP>!IzpGMgEWnfl}J^fb3`B`bX6zcn$#@zei`}s0F&vOY0m6|m^x28WI^`QsWp{4%#=70A$lg!)}==Yd&JgZk4@#7cfnK{Dn9%-ZyI2{;NtUvqV8n}o(W)&Pbm%x)Xojt3hJSlSSmmF6j+(1KgjGe@2vk!sYD}FjBJ3KX5H%Yt-D_H44@rnafZmb(m%h%*ho)BWZW(8(f}(+Z(Vtl<IxX};mY2n_zEk9^GsParNHs3_@P1fXD@Y#ZvGm-m(-mKgZfw5yhlI!YffMzL&c<U0O05x(;e=yxj%za+w7_5Y@oIB0q?RgA0pmp(<+FNc&uvm7yM!kvVyVH6vvapVFokl;iCajiKr$K`z8@p$oQi@se_v*#Z4PFQx~8nvEDP=`WaB(h)o6r5H*AmEEzEhlbNT@9YIN4_UJ{?<65d^f!=Sk)EW%12A!bx9QuRgC(bto1zqZYc?NS-b+O1ekq0)Z?i*A1$#n$LqBcI_burN_`ob3$JAWowp9HF#dVRh7i=k$n^I~B{)=E>H*q5{+EiY?5PqcDX7!N!7lv=OqFIajF&<ROmc<un|_UeN>7)+&=Ow~08vWOEYE^tm<4u?IhX|+Ir;P|=pSxLyl9Sa8CGQ2!H(%%f>@1DRP%?KnAYUsw25C`2gO>2(A@^QE=4ddC$pjo&>4??PiR|w}8sTKi0yU8aa;aVt8PEbufC4A_be5l`zsbFuiB~s3!kg7HM<_ri`xhUhhqUMW;BH2;NJ$!OYOT6buz63Z$n@Z-!IUR?lK7P5huE(jlElkMS@n>8RRrP4jV#I6Qn6M#I;;^vsnUQ%QTPP)YBR%Y}4DB>2#S!LF>B<afcIlkoh|iybkfGwFbs2-z#F)t880nd2?(M0iP&-Lst}&S}c662W*Y}1Q9K61jy-t__5z0VjyXsR>s2MaWZ`yEYh^8?~(S4(+_Arf=u=3O`PIxsKTbfgo$-r-ab34^49&3HrQg06CVp@S|TmhwS=PG5ny%cXjP@f|MuJ!bs*HRmM2fn!!c#c2*LKN}d*&&4OzMYpE6%Co3d9g_<+|R#E8)=!!GW_5vkfZu$yzq>Mbk-t=HBMh3c8q!W3z>K=_54Z6S8B>VV)W6&j<Cblis{KJH3$cZy$=#;DaATk=%cG<OW$!3h?wYPS)@nQiN!8gUZPF*^+pa`FgAq(gN==<&lOPC&lO1!vwaVQMmyJ?5SMqr+fMI1eQ;-Q1oHs+wo1%S#};5#$sZRU+GuSfwAd!X;e8&gsYkWLta0uN+iLTw!S79`&_oMt&r+#%s)WaDI8gM&lo;CLTWl7e&xg(hEwHYcn~w$JA|cm+Hq=4g4EeHcsf(2h?FibBg`N2PJvTaosS!XU`14#X1t%JXM=^<z3e>hjZt&fR|9F?%8v^{-K+xdGuA6^;Gyx!~zmZWEAdkc;(%jB&SOM<HNP5_g{vYM+Q`{BCz3wU$|M9IG6}YSw&18H6p&ca@vV?Mein1;(J18=0+m>VHl@nAbK|IIBD>&>A%$&$+Ym%HQZh;Qgs`W3ly?PUUrsCgZf#3ubI!cSe-!23o8#eUo6%^x$^(kw)lI$^_2)M}@%#9+!*LkHjph?f3zUH(#7R@pvs#Yy7y_c}B#|`wivK1M(M+0z`TGj`v4nhDY%LjlbxR&Q{f$TsOs@6NsAUWl=Ol(PVVf3oQEN`T?`WN#FKJ<{7#jq987NY-JkwVv@(~IbwjT%iBbGL=1Bt3I1V!mQhRQf~fNqz<b593AIn*)SHAlqAQq2%^v$4NI~z3LB>O~9vFq7atGT4med=g{BpL1{X1r9~accg5ql5yg4(9_^Xc))WzD6Q4Kj5xP)A6B7E8CQ^G{PR+fK5W4m{e<yl7cqhe*dgU{rEgm>>w5^jeQ`_g}rAk{2`U(o@0jc8NoHVjbB}Gp{?bs2<#<|iW?Q~`RmU4CStC?Gc0svL3%N6&0KiT@Fz!wX^i>q_7GdI>8(|zvj@Dm~7N-sCCO(IdrV*eRBz0&%FgoSxVb-=cx6932uy#NpVstwezE%?|j7AyMv1c*)7EU_QIrGLg7#Y*&*DyjSna~-NJm9)iu+}J&U+r&_N7DYa1K*<3oIu*jxLJnyu+OP6e&iHK*ZO>HqgTdIegTB>ysg#9rx#(s&bw58&0&ofB->UXBx1jWt9S@s$N{R`X78!5rUXr*&j2n2Z2cr>5A&Fc>=s<wYjH5(Yaiu_>cQpLU{efcBs@brK$C!@Rr=*SHG&f2+b$nXL7#2z*?08@}W>2%ptYxvG8d01O(|8Ml<qS&9q-xG)DHACWMKny|ur&1pxDfgr_X`wuubVGo*wR-K9dt(`<uw0`dg4DD8o%Y)VarQ2`v&v!x90l_DbW-o@!*FYdR`xwc;itQEc$)^J0s5LY$Q2ZuSsl0VwUc|i~_l&ueAME8}ZG+Q-2m<e{4Jzd)kaAA{?UAlN(wVt!)Hxpc9P8bu-c-5Q$bNtoOTd0ywqe-O}QgW@X3994dxSJLod+Ar7D&(=Kz9Lt8inu>)*{g$rf3usT%n2jIjCbR)uC)n?(ifM->dg!O_r_%n}6=w@wx6);}aA%=kPS=OqkpN_x+J=^xe3V~1F&a}C~c`|!9Y$vy?@|ir1k_l#jw?xtjBT1B{elO*L2@*^T`EX=6$@hhQtcWJAxG4ieNW*#}bbFqDQW$JS!w)EOS8H_k5sp@cm0zQWAU&<o+Y8t!4(w=+3+8eg;_y${e8%|s*?@1F0KKJe+{Ju;#>Ci@i79edTH2{FcixZDs%lMr(0Ovehl<)Hyy~@dk_)f_8j7Lsqed`i<OG(|RT-RVKrflgScnIG11~H+RBIzgxPs(lIrTyMX;BMu=tztDDUnylB=T2s1K>dYr~#IXZX_n9#U{ds!WXGSfu%YG!Q)~)>~j`>u`LWok~TKLRD6jrSJ9Hor<|l7;|?RNA=mE+6P@f0Jt_(1#2};|E;jL=RF5iuSD#!bDMv3LYQ*gw6T#+Ey2j)DL2pO>UpUxj>NNo4iJB+K>s9@yg!mH;LN&!drJ&2^1&+T$Bm;DrK(4jDQxvj96S;jdzA*yq4ZaHKl7G?hK$4Wy?1Cw61W;*5QuicdMc{u>N|L^Wq4x_Iu~{JR$Z6GOz3Gt=QOgpg4GYK&CD}!O?*=Y4i2zqfoX&p^@`*A{OduBeLZ^EoD-sGUzmiBqI%|UqIR7B}AsR`oRg0+OmOf64#btE{eI%2Eqm+o`-uw_{t0(z7n{;y}<*q;?DBc-N!m;2Cq6QxWKF-2%7Z+&=gyd+AqdpmaO+|VCC=h5{XqgjC8J|bYrM(nu??<u*_yxXHz2oH?n}v*jCEn@s_qB`~_Jh6p)dNk+q*<H+Q9uF$n<WAt?00-OL)k>OR`U%ZoS4yea14zjgRN)D)S}#7Ku1GhiOO8c(hK&ry`AngwGZfRqg~HJvv8$-5>m5S1UH4T+Vntz3lC4MGY4-ziBbn@tDIb0E<=f_Mn#DdigfN0izh@Arl*No>w`_6OFYtpGeL{BMbH%srkM6e$;M-NyC!}{k8d%{EE$$OB)17TKe<3amiq|{(ki<mTyk9M*~nyQ1AV^HfnG00auC88ez@3IG6wa+Criw$$0JmMAzV}P1ko&bpt{*EIVw1Mm3tB5rd8NnL%fltvN0^=&!*({H5pK0?Q~O#N}|U$W9L~4K(y)N{ru1LEV}gkMjNXybE>=!XFsIy@y9C7T&dnOoFVHm3dFjcHZg2RBH=z{AzFWVh`K7m%Do18JuYr8vl8jsovI#QJ?Xl70wmcfEp4WunxqAig{ieF$hy=L5D+HOL(&mF`@eECP~^y1iE{s5+lMQ@w!wG8aFEUasv;}gH_`GtkiJj}RzmlAsM%=B7|!t-y8R&Wwhy31+vyad8^FfHyaAe9T3|>&^*RKftinQlZeH4+whB!$^w*W7*~(Q1dnif{T!*UbGgVt7w0JkseG0Z^Aj@Qxo1MLqU3#-ag>zwL)9k3W9Un<TXT;?4k2BDCsTCf~I%L>uaDy+80YZh8u)&xTksAa(%!7dWmuCO6FyS3}B8aOjen8gbgY*NUOqzRspgdE4+1P<UEnyH8HjWFD(HRq#tRXwi4>Y8E0Nb-FdDPgcjK&^y&CK}3d;qxy=4vRWNbvwwd~;fRU}dX4kRtPQ1Z8>H<TPy%0mC}$E{|`TqJxY+F^$P0ukvgOsnye>LTetpda3)dQ{1c>6>CCr$V=^rU~~_KwJ8QpQ$&r;+6sE_GI;=l4qke)CjC=}gS(c!CE+aTE_4M2zAnVe7zJW+CgL?B3>3JuGsAi{tMJ8eF?!Vr{b1~}|A`=@qI-zcGzVin%*JyNl6mJ4<)RZ%N<pB93_XbsON0R!IXEHt7V_6#*0s);os2N#{6$!Qz+Zx;MdS%fyCL2HrqE(36?nfMU*V2+6kZ6pj3A<o0lt}p8G>%ram<?m@q3xiReFR8m|01fo{UMQY%fGek>SR4va<Vy17`6`*0@Y%MHWvIKKw%^FJu)=u6bvCY0M2A&n+D7g5m%0<>`}OT0DgUHqK>(&_e$aao}?8PV)g?s{mF(`%pbRVZ{@}m(@BE-HSnqAzq|Y{0Z{_*tV8s$n8@-+}7%VtT58^#bfdn53f{#9i5?!V>;B@EKzQ<P<*dPX3#Xx8uM{;C<%}7%W?w><1!CQK#y~3^i#^4e%_sP>0k$4{F770=u%uWk)c=UoPf(ox?c9s5uF3xSYjHH+32Ycf??w^u@`t3TKR4%XtTdGc%obRj{G=ypRB_Aovk$=h8sn!6#7S*tbyg3w25hA<;UU9N^-+bWZ0A!l%1dv;NIibLd)zF8%(hE0Q|JFTrD#aO&R0<B%1lQEIfj(f-jCJ!9X#wYcJHRgbdV7Q|gKeq!T$D)#U>Oac^$B`s6`iKvAW)WbrezTd52SpwdBbY%lQ=f|T$>Z;R<{EE;E_I7~nAW(<6f6xeE<F#LuPPo7hr+aTDJd`=??T$g8(R4%Vbgbe++nMKQjlVp&3q?YVK3xGPL0fDWJHOmieT>!gx?}E&K`;2t`AAuxcQ}u$Sy*G=EkZmv2Ir$-~0V1Z!0-$lwS#z&|19JanX1FY1!amr=HO<>Y!LWvZ0ZJ`rU!`WJ^cZPkH_8rX^$rwa0ouvgCe&#PrMs-g)%-80&i_I*V}Yj0E7Tw?q=n1eM+jY)KLmr-xFI+zEI54%y)qMrBMp3NK+LF6lZ>=8D~h8VN4Y(tuI30`0Dp&S@AhL+{&6D2JLy$Xs($5%CzL6<k*1{&Vo8HL>h66S0w`1sl0k7I2+XJvTjnb*AkPCCy}t($j<z`ch{dE_8WC`r1pi!X_Ny{*SWAE&?`MD7@%iXnh|^%5=cGkQ`$TKOw4CMW42;bHt`bu-lV9ID6J$8@g5L-H*JcH`##DGFR(7T(I9EYByVP5w{>8A^#Hc{&46`ZALx1-}X4F+TyLJ_)co}t^Qq1Z6Zhf}zA0ME@JyALX)h20yJJVuENgKy3^HVcAR?%1FoB{$9Qb6U8d+`kd|A&zo*u6nfKCHzRd>3CU?le}$+EMK;gZFBMGBBs9;7<C{4jk;mXD=FfG9UuG+n?AS>3Q%M9(N-&TYLfpAH9l2K+<Er@D$2+Z4DDrL%l}~*8~i-ASreQ)S!}DQ^sqCW(n|DN?AwBpW*@yf%0!f#X9E5;Gdf##!i28^P~o!B;%=JR=|{ExB8b6c`^xlh$Na;dcfsG0Uzy@-@N*_jgq^Ww4P>%2>~(DN5~fD41r<bh)|kP`7&sgUQrwbMSRiv7QZ$-W92dZecI}U&u^;_7;z2v<(yw7`_-s#2@Tx>Zr*L7V$~3Z-NPMwQSjR~v?BAtu~iWV$+fn5lHCXu>ixgBY_)=3I4>COdUic#(Xv-Lic>j5w*BI`<f-7ix9J*CDf7_3GAa)+C6_TTyngn>+-7Uk4jrqFmjC+!wVgJ?te5q=ay<)66tIx4^5h6ktxSHV6W+s4b|(C`=-*vcEp{6heFTN5r$3RlY8JY1RlZJTGeI;m1@LMdiSE*%H=fTrxbN98(h|&TfP?O&R5S>ilVswxRNQQd>5l1Z76Y>j5ZH<MspldPHx;CF**B9bEUiwyk+aBbCA4YHS>LH$XD;K#PJuqnW639dFL|zMB#uzL02L7@X?bAY%kGCq_V=utp*|42C)`S|)B*s&E2+zv${Q9-Jzp}6fxd*;xxSC&>+)-sw-gO^P182?%9Zfu%Ze+o<`}=i9QR&E6JxnRz%yxM`^Xa>vud-Jo)Y^|%qNio>N@~SOqM3O*8mAwr2Z;wz>J&{qtvWZv?S+W8<rZpwlY_|phKv3-60DdnRyCDNkV!|WMvdUnxw<PqoSIdFpW>t6On(EBW@Z&qQZn{uv#!D4<A_@NyoU}ak_|DZZos@ri@x<!hlBsiT^sL@^a|#^7m8g?OJTPA$bP9D}J(1=8&F2)N{f2l@W$8LUWnFHp|;rh0JC%p9j*W1m3jq#`aJ{%0uat%|3}Y1F^EF(X^-GHGYdpp~og;y{@Yvpq>uZr88Y+Pw()~FGr=LLqkZF%_@LMDalU9mUl!H4h8&rR{DTI)djZVfOZj@68LE>aAgoEg%YWV5QVdqC}lj*o^ZZGCICm0Pr$wX*Fw)k4uIyQw-PJkp)TxBYeCe1rxny?64<ZI*+el-drq$*{5$3UId7A1_-$f4<BVmi69{}hu(Z{(0tc><{)plM=_x8~3ENPX4qFRGBUj2`*c`g?0z8IX#H%*;o`9K2K_kGdNzU9VkXuwPdGIbT!bB&K!N5D_lOhZI23MQf|LQK{fwP$VgRxL<Qw6rHtj1o*%2I7)PlfL);DhFK2CV3s#IBEAsrTzmKzZ)I!Gz3T;l0T>Affys382TW`O%#g%Kn<EwSO`#I3k_m8e$cxf&_rW$%)Rs<6!8O<A5Tr_lPY+JYa;UIrK5dny&M(m*w~4CfLy}u8Eo#17w*Kv~@WH=W?cL6oLY5ctwbh(K{O&BShO4Zlr!k=b1(D=e(T~oUzp-#1-6OtU75~Y;Oq+M4k})k=Xetsp^LX3YH=K+iW^UKa}JSjn_g#kt4!~-U~N{>bpjW{GJla>Ulp5J3NOmQTb<d30e~u&A)HE%Wy#~mZkREq?@CZe{Tr?$ibb?0^PXSIy!}ZcJsvGMwaa|bxLCfqB9GugE6|+v#$BLLsk8%f1Db=gkvK%X0RQTHs}aGB5NMghb@CISf%=W<<`Vo?v0v_&5W!|(4S{Q?)6@}ro=x2Ef)VGB%(7$60XAr>ibC-ZVs$NvCg+Q?BlzTq_kKRQH)Q&6eklVH~b!E)w=Y6^X!NP|IYcI%3s(4s890VWcJmP1@h*ccPL3%!)aIljSs%Zn)TXk3VJXEZ>X85)-qJ&OfY)}(yx^O5L>A<bi$At2@vTC#%D{zJ_A%VsY=aqXWuY+w(cw_ky8O<AB#Sh(GnvU){YYPkhsdaI`gh5S9H@s<4w=-)&tr;T@-bXSz!mS<baSR<tW~{h&~W7_opT`FH0&@l6e7Y>P_rByNwdq8r|YhW&!&j<fC&UgJWJ!b@<;tu(vox^?NO%%9kP8iin#LRSXh#?vB{b^W|*74Dpf;J<5YGPMR8)ZRPf9h44bL$Pk|CRE>TSx6=Y4&iTC>qcbRCC3M!X+bcNc*@@y%G94OF2Ckn19?(rJJ~{y*Ry2Cgm)I^W5ny>6(ajh|(uDHlT$t{v=UZw9<0FmAV>~L<ZJ;t$76wHw41j72olBAe^yJq1%Egay#*Ll}n8I?+g2g!oZ6YR9#2T7uE?r#$Hl_krYaHkl*{wH+dUaqS(1CxJS}5-99kc*?I#SZ8DwKvjA89#X(lfo~hY4%Tpo5lfy(NdND=ifdf2zXt_>r1b#qSyzRl479f$$GJys8QdbjLB=iu??`98bTi3M69n59!LrXX#uHpn9BCE%w`FhNsz_7_eqm<2Cn|_nAZdaXrkHThaDP%raWAn6HaW%kU))BjsF}BLACKcO@y<5koT)83%6G2i%^GP@90XU}-lE^3-4~j<ti{S&R1Jr69}ev<v!vdWW9>99XaRlCv-rop1%s>F!nKF`!lD_{)|xkRT{M5wlfwIK55g0DmlDo@RuAmFf>|oiT!3(qZORC6YFIK@2%dQ<wvS?%;!xd&z}{WGK?4WE1dimbQ&Ux6?I!_EUW9nwH*X32f>Vkuq%x%r*HU3#bk@s{=K?T+Dt+iQh5G>tgH1%{kcSImX>GG0@#I)z%zs3s9;ADInRQ=aB5P>5*V6bgLDTcgKehYu)97v+>QmXs}HPOpLpKRlU3<`Cz&|LVg{00B&%fgO6UQr$HF$xR0xh`?cQ`)BsJHJ4?bAS&Sw2ol^i+e&`=11v?*MOU;CgI{qhs&YA%0=xXbHwvz`XYt1M$LW?SJDl~l9&JoQ8Lwm$*$CV}+!Sfc}>_Oy2s@(sXC|N}@+%P-ym1W6~7U1IXLUKwWvd-AhXxN>aA%0(PxN6#f^nlI8gXoxe$^bs=ya$MIy1j`^HfV$Vvur8yC2J<k6kR2c1v$+B&!LSf#&h8I#7qSve|)r*ocH1W1u7trjVe9LiWeDtr_03DVUL2wv~7U$uzWCh7_XyiFwP>#zZ@Eed5w?le|*8UpCG5Cl5AtBNHhZ<jDG;Y6?Q4^=NqEYoBOF{)cq9yyq{YBdHgy41`K>YwSN59B-W1wji&Xwp}jw@LMY;g<QwGEU>WQk%0Z&DBAgVCz!ODJ^zOUyoMMa+kShS5%9@E1p7*pIS#n~it#0}WlvN3Wv1<Pha|-OYoQU9x;l48?RBOhg@x=!j?kPSCf2&?}Ge2nDW4kWl9QXsh3{e=~=p9#mXW>9~tvn@0@|+|N!8iggP$53tN(l(#(bR6Aj}5oZBCjU7yQ_vBxp-8;5chv4rl~+37Ro&}6YHG3gC#<B(U#_Zlhe6J`5JH1g9cx1)ACY1@4@4cGY*gQSvR#{j7XNlC)ol|j&dkey2?gwg_emv0!KrZWKzP&1vj`}hT@A&1naWe;g4G5>73I9waTLiEGkl(sewu+B$P;)yBcQ+j!z@T{<)GKh+l3IN1F?F(W>TW4~UbN5@I&E7*acx)|<$wR$dH@98Un`tQ2L?q+hB-1?B554s1@%0cq_hCr?1RcQ;)!RPM@&1hXX}SJ-hsJ=$Nj)s5p6N@pK@(<hEbVrG($cNAnQ&5+FIOnMmr(N-UFGt<9N097O2phh;v^DSi<YV?5pCxNH7P6{0lS?(8=vS_(Aa|?Gqn3$Y_=vR&ib9dJ%ziE9P1AM{!B9}X@*@2WEC3^*_^GA@)DTmb1k%xlnJh5zug63H6HP6Zp0qyUEZV&0i>~b<qfa$Q2B&2!$9ZlP!(ezD39Q|I~UL!jXgHe~H{gNI*nNuluir9n_hVDn=6Fo6$7`&D1z_6khQB4UZY^XFEK`IfQLRGQVrkBnBDdQQ~yq25tuW<lc`)vAJJMOqu02v{?9K2+{G=)r2c|;W#6W%G0`jUA@k+t6zgtc<=RUBFA>py9GGlq7YH9lF0YfjRD@TUlP6S;XqCmNY0vKY!e1L52fX7wYdUOWxrW&;npS~9YBY(Hc)79{xU4}*T6PB@*-8!A<}*$%m+FfLk~JB7LJRFvSvbu}4`)b4-YhY;3FPd%Xq=F`0Cv^oAd`k<=CC0)n)VP`cdNz62KpV$g~h0uxR&ADE=7kZbKb>OvMVBvYc>nC{<yczfLP%U*grpWYvAn2M1Hl(lg<f<B@lJ(2n)03JKh(KxYpfm@L0G;N6rI_-8<|l^VA3~9x-^&+fIJJ|Pr7PkW!5s53>M(E1Q_|y89g$vQYfD(zSlhk$=rg-fqd3wmR&RNgr6dueh3jOPw=GI6!6!3+q-yQq#UDGJCz%&<p6K<9-s}vT<s=51diFdAv<Fi-Es&SYwJ&rG{0b1TeU+Lvo|vLxb5Fl;-FOk)Q<a2X+sx0Os;8r%=z5TXVuyNUyTfYCQR{;3J|frBPElj(&Gw)dDIG4p2st=L=4}TVNoFVBW00Yds#0i5R4RHdf;S*iCxe$=AqPB&3s5sp(e?vcHN5!WSXwWANBYU^fI5qF1ACotvzwWDLLkeGBwi!=H!u$52Icyc>8SG7L1K}5rjZip#0mPp>8DXk2%Ner$8TR40OWic*jHB=GC`v~+-qyF12d_-Xn8}7SaMXig-)%2kYrJ}yW7Ts@)eS}3x$GZGk$WPhE%bIrgBKsDZd%1OowQy!9w6uN`S3HnvRV*=7rZ;1S^b`m){)}4I81Hsc6)h<mw*yUOXsUcH3jy(~du`aQ~Tb?BZ$%hNvr`s;>i4R5lY6-VhScI!20iM+gf(h-Z(f7c1KrUF4#HLum@F2g*1wSA+V<T;!ypZ8L(66~3t5@#ZL_y{He3ne~f(awrMRSwD@Ff8$nm^=mU6A1$35ryb#}Py_2|FghA*8yW9WHlFNJvlI86KLMEl>W~+BeoOx5wCPx9FF1)^%2SrvScs=9B88e%59KLj?ygnFr?D20ZigHWH2bRE-t}fbz+mJ%-nBEM{D1QK^y?)i9B2puaI|(&jDcpGzaK5>qb2y0wd!c_(NjmxPf8`1R^!1x<tquf`7QE^F?5i5K362)7wgdmB}#z_eoaRbE*#mtoiS%vfL#RQ5Vu<D03tsPOL$T}S6AmP$<OxLrWPfR9i9`;e1bsY?=Oz{Dk18zc#x_BO@>N{xo@{H$0wqXL>4smoW&2J22+Ly#33$fCLPr@xL4%a`|-Jq>`;Y>SgI1+X+jnMXN;FgJokZ&AWC4P$&!=#jKU?U5wP~ZD^{3ZuIPZuw_`UfNW*$A$oo~8;O2$+oy%5%ahLBHHTu*s_swg*j`%10^DjoTd$1)-Z@^lhG%I5{1|fmtHF+abob6hQSWxQ_6_3RMj4;TdRT^*C`~xBy(#_SbYFLrv&exiegClz<y2`YM?0U3Kk1Hx-FI0Vf`shv!^zSolm10|#JANZ{)V&}#xi4PPS_<Z*a&06=YS<DKf>U@O6NtsX{=o(dg~9did48Fd;QMBvb89*5Qa9Uy@9Z!`_FU0cA7Q>?Om%u=5IU3Lh?n<@%-=dCGobN-C!fZ!H;y{qoztbCaRx_eMPD*-eZ7wH%10}PA2A{m;{Twh?5T_y-veOe797v7TQyM;1)tyklk6a{Z~AowJd12%pD4HDV<IB29OQ^teLP)}-@t-Skw=dI`eS}PnU=IrQa&y7?fK?l_j6yl->@is-tUx-_$L$Cg4-MkuWIqyC`ZXHqKQx9H%>gX5_5RYV;ZJS5F};bMdC`%W9iBg3txCnCS8~V7$N?lO~rfNYXv`PB&<kbSlaLNQ0@C7u(F=AfwIVD!od1^Z=aMgnsg3{&HKh5O}j-e63qQ=VSOmU6C3eCCY#d?b2_`+pN@%t;PNS0E+!~AuQCcfBu6ZIjw7=;ir05b0kFlO?q{Ps^GL{X*X{wB9hpw-{njUaK^?9C{TFJMapE87w;>qBof&;y^C?@adDinAI4tGJGE<fR>!{aThY^B+E`j9ID|#0G;qFD+W&GOVk#*6c<O2eRA#-B<H{>iBQBhVNYnGh93tM)gS_OFX(Ds^#Ooh-q-yp6+!YLZCwHRd4*9kG<+UGu&d83*(qNv%2#6brau@l<XUEBkU^6759xijmBJALu6z&Zq|g~r0S7wJN`pfSt$RXgKU<J~OX+@iOgb@8J1o*>+A5k^KZDYF|ZI)i7Ch$W~E<!S1!hWpwx2QK&muk!K0gsT~7OJR?i(!`@81R-cNv7@wusdJ+95m<8NBV)svV~Ur%_8O<Pn@^i}l(1B}E9v1Lt^uFDaoNesdrsi9NvPob<T*0IJLuF7ON4Rrs2uZdz!Q!+q{;Z^0~29g)AI9fFvWHLZy{g3UsuKLP?)hO+)?TJ$>=4%JZutQkP)wT_Wc3a+5bGf=VTxq{<Al_;bo)g*Q$5#cLCAU2I<?s^~9yKeM!{;wy>C~C;wr_8=b6NYqJP)kO*uur1s4wWpeD~jw!GSj&?2za@N{nLoM}kD9_TYdHGIHR@XF8OgB9vT#Z6GAhkAB5&dWPBVEESGCW?a*UZ*k3x0d~{Qad^Tfjo@{4~%mbwi~%F4C?9|FvDjc3m+&<~S98n<QtRIm8eifOm_XbTI2%ypy*VbJPOxvap~I8P37!8;HG-@`;D{C<2FYyp%7MML@|}ECJUxa>Nx+o6VI2baV2zuOS59AswkjM%c<MQy{8|pum7(UZgA$8RS&wu{TW%?g%02FD1S36S<@fWG4BvYRGc}&t;;MT6ye5sd6AYkU}~=@o+1$mm6bzGoQop*{cvm>Y8?WohO{@bD}nOqDHkml(<^`W9)t_YIbobjWi(VhwXajvw0OHAfI^uL`l}M$Jto*u*BQ7cLr8IUa1;Ln{?=RU*W=viWLx%WF<{ELPnSY3{HfOijAeL1z(PovvgQGxV47q{JlYy+!qz-JM6&%um+EO1oPsdJvf*v&w|vIhf7pwn!T8rV3fhIRzSO>axFMdvN{{P6wp`mEM!b{U%i`@Z-70=uCs=Ria7(~kT_0)!d@2R+=8-06nrJZdz~0dO7t>Al4KRN7MactDtTF0qwGC^sp66x1y10S>txwr1?`~&+6xoWUX~kAn83{cp%B_0BnslQI!)~Tq`4&<W#HpL*|3yFfzJ$5U@<Vrg6duP<|eBjl#>4I5SxkG(q`mjheEztC0(v$FucUAO2a~0G&vXUtFQ-t9>&PUh(Lkx0I~?mpuHs^+QpgSmpN}-q=>?e9c^AXxOp0(?Nat(5i>8~p>LknEy$EzudF=&j+59Ei>^#!UI`z2DCCOx7|f*vilo&?MKDR@bilwsJ166ayL^Fc^oX$l=7E3U6CF4ailq+(y~4x)nir*X>U433694U*nYM;ZGNqJK<d-|`Ez81`APiJMDFMI)Z3I08szEW<%CqSk(l6C`Tu}&k(#KQjbXZxVjO3vd`d)W6)g80tw`)Ds2O$+@JeQ}UkZvj}V$3;&ECRTr$f&LI|1zghCuhDcXX#tJ%J-4kjCZkFGj;slK9)6^@_Qi<bD5P8Z<*P4`%?rn!uMVSv>|a^NYO?^NQeW+>eCxug~J`{rC1wMVpR}12ad^$zQQ4KM2b^2#33<;KJY@dEp<qxTM&kJR-l#=LUxXAP!d~Yt3YuF)z<?>IcWtL6&nz^=k<HeuOQ>euqGTD6)HA8;UokXnl_apIBuZh<%B~5A+v+SAwdp@!(mGS98n@P6ejLDbSiLIs0XuADn~>{J|rfrkB`ZP50Qz&Y$g{KDpluU1ephsO3b}dq#9!zn98c=Kjt#SN>4P|sOO+C_>^k&IOqn3^H}rBP#LH;yAmDG1_wS+FI~!QWfZXq7EjyC3dfstBqPngG#e$WD^Y2#d=Ly8Q29hKPlAa_hoL4qbmUCzZ!mIz3@<|le2{u56owQHgD9V*IBHPj`5e?!iFqUtXuJpsm`S7KFb{?Sm8m3{c#{Ykh$6_^B@ikQARneeAtK=NI+7GgvXNDy=hPW0rBHI_O<#)sDKNOfz_7q!VMF0nK<R-ef><2Yfv^LqYkw2arIKJ@4=`1s_E03TM2sRxdK?v-NFgc0lu#pSgy-o?^*|2=Qc%{K;5-jpoQZ-SmcJ^@0rMsq#5~+kFo;Q>hoWE_i}N@XsVXvaz0Q*mDH6#DYA`nOcoT|5<>BErFc}#d7Az~73dB5y!OUbN77EZ|kjV_gyv!iOml$N2k<5w;%+$cgCfLNw32QJiVK2kNcsLNNSR4uG8Ie$M1SuDb3;`a@<FFXPktgyl-opS!lHs*>r_1k@JQKw}hI#AZ;AkcWS|#-|EX;cp6A-kvC2?vjlc+0at2)S)-`3hS(%J<M47jZ2tFzYU`mK4OZwF?=K!%DmHtlO8$)NEzATT5nHenLwyc_cO$oG0<%!!)6>+gPBf1gq#$vj!r5m99QyIZ~ys=K|+Hh}_(qEI>$4Gj&SP%JaXoUc<bV!th_Zc*4NH-4s|Hh1pg$Xdh&O6LR0|NBxNP^_oDC<TiKEMVYwykIyMSfMZz6)(YZpfoUaRKP&^SQr%$o`*(KaG|s5zyO&rEH)Q33p$;VcZ>6Hm(IRe`m&sCVg22fAG&2L_xn!MbU}#acK`nH5AQ6J%}AmwIufLS2{Mvk9!6DUBphI(MlvG!bSg4Pf!S;%9H4`v<B>EZP$5&42?db?UML__0jXr3Bo%-Gf{jK|9H25nM9I2H;P5;OY$J(eqL#K1Z9q|^Zdcn-WIHHkZEr4jSEQWt$HnWasMQBu{&yERj{SwG`2z!GLkLUGoI`gZqxU#aOh8~Fxp-2e9?gj2JrCCf1}k(DJtaMldzcQHs1yRRhD4IEtxUiul>xJj)8mm6!o}u70hH4fefR~or4Vzo<e|}pFf?f7q1scygMu~sfZ8I4Vxu4uZnjd!5VdXjerSV~Ve<o8UI>KQEeymCVJb}UYP%>Nm6G}l56I(j|9BFH3XjEvrX~6V?ps&Y<z{Z~b9?t?w*334uA2I+?yRhvZ+f$4>+Y9rdqris`rWzgnsd&t+tzixCFeRj$NsBL{Z}(H^^;%KbzPsew_fJfTg8P86*wf5g!OrywM+>r$~HIVWUZ;^lZd1wC3r7EW+{yfc2J?MwEwf#=T640QviyCh>eU61e*&C7l@6801{_$7k)@~`|n9mc}PIuz|wgx%oY@_jt6t$3!cO;&o|-1#sCW-FlfNwVY*BaYeECb)baum0nyD|XK+G;iP~q(p8}qP(v5sQq!{}rd7c0|6ak>3D9dNQ$ev|{2Q*WFUz#|uSCP<0l-|XKTHSDPAU*6oYNIf0DE8R;U@9Y7>%p5mh7>FwIwkumlew!dQLY^c2fojxN--2E=7~Nlin#&?9)%9C33gs-q|a>7tY}(F8@TZ>&j>zL&_9^RIt*|_!+77jF@eiot-f2UOWSERA7%^0L!;7N>+G81G$yl;mmj?>S7U8mTPkDyhk(v^8PSE+WgD$u$mMMPo3<|JRJGToN_|$wcD_7ZE~>6rr8Y>7%vrwwp>hADlcjyTYpYe2TK?N}*)l=o@`Ji&QdAqTfD1UA9vo<3VlbiTLW?V<bC|sEivzjHmsht`txcC^$u&U^^vubL7aDdsoG0pbmQ8Jp-Eym__}$iK=F}~{EmdB+iF#k#=UY5Bj15nN>hoB2U98KgvpguaHUxxYHnoe@YSj8Yxy>_yj)A;^auuk}^YG{5%Y)`ZZO=SeDvUZ&)72Q+$^Y9gQ#NiE=8j;@+@0mZ|B|*uxU@``eUTCO;1~A~7LktnS8QGEt8qil^=_J+<-xr___pPCr|DR*u+YKHU()4d(vE`M)>Dy@1JSiUnb*sgd0VPBcX6AoJ9{;^#l9PNH+eaImHL~n%vM!&x~!YF_C;L9UXY?RfN<czqGO(tmt$<$G&k238MpGr?Tq@G>WjI5%VPOUC6D9=^&EL*dL>P7lu;dw2H8(sCp19HxnXgi_#yWZ;=(9obR;;a4E{V-63>)V&l9O)jZz3erq86;tJj8ZRW}JwA}RJ9BpwORBn_4hPlZ`xUQW_H$`FTyibGZ6_iE6zFNz61g^z@%T0wiF?#zl~PgW}UAd06_dOG+rFoy}5MiPkz^(>;tfxeU@A5_dC0qSu;2}v^Pq{NV8qXIshJO`yDBqXUpNe?#Q<ETg;4i*#}6PQUb(aPK27NiN#P}s2!<@;Syb|77B5vG|bJ<S*SYEU5|64kM<_>g-3VuK@kiixKn<551><KZL~e$gpbm{>!mG|Gdq7<n*&2uuJ15&!@KU@`#bBsF;~D5az*QV*kMH@pnyT^>{&CI^TTuc%I*NTWg|7IWxK9Fh1Cxjaec@=)Y8Y>+3Aw6Ve70}GFr!NG*Gga`ns&`1n`5``HL<ZxgfM}`x9gnYb31WpDy7}Q7-OgzrS+u&v;n0QKQ^gRBsw{g~|3C!G@ArA9(*zFPC*!i}DHkpsP?K$y1`?;HQgJSNgwZxf`N|SEt?}MMd#9C(KYPQy1x!hhixd&C3QnL^1%`*B;ZmqlPTRS=)vcI@a?7)^99ewq@zBS7$YpyYL%~Z%WY#xdAfh=xrE%FGUiBeo)xl?TF6)gMy?xc*`PR#t9Uie!*8N_+*ER!?YH%-<WFO(zvr)F`E)8hH8+^cIZV$C%r5-Q}@ABurGvs+;gY@m!Lh|G06OdUIuxuH_q%&Y3J98g?hB%xc^4`sAc`n-#Yg@|~_RGbo=c9iw{E^e!>-PLp#L)TtAVq5do3BsbBZ5KrbBSmLo#G8le0O3uMugG9n)7{+pYd%Cg=%t?@Hot)h1QsNUadw<r+&7zlvLqF7qSS0sI*ww;$QjNvENrlhQd(_?rj9NDbg}S7qihHZKk!3(d#XbAv~2Le2GZC8gf-ahOM2QOK0;ck!)d!ZDk1*%ww~YBxS6g!JH55b24UgMSeRyHD5J`Z40aGsBS9>$HfFA=62bk}(%oyxZ6oH?L(x84w-v@V9X60MjhM63^v-YHSVHE1_}tYg9X|tN&_;R}8I8Gn(ci<jd&ii2{hrz(`=VuaJvX(n-_7Li?95$48%Zx!Z_x{J^uU!su);)TP@}K%Mnt^ZSw3Yctg}`G9FjLN;h>Q7BnOI=IGpHlDisRsV6<Xn!m7$%C3gqHgh`aHNSctD62*eC*4zmUM2c(4-MTHiJqH??7GQ*kWw{A81}f=)6S+v0qD^ea;~-UY=Fk{<7O&IoG+Q#ZtYw+oRLyDlsMtxLs63fUlzTT#&0>QF*wOJMC=Q6<0XjOKgb4>F8+&f6-JX9*RDzD{cXTwA>v;7$*orV7UVV%KI}{u{QweO<8^s!GMh-Qzm6s}RWXu`~8+xqL#p~f+M|J#u_1xCdl`NN+(***x>S~C7qh8K*q5^$ogkc+6WoC|z{u~;*hnj;DgT!J`43C7WS`4TdFfrg}GMS8oFG$<m>$@#O%4J(^p^Ru(*Ec96dY2LtP-87zxOh(@fg}Nh3lNArN?|m3K&*GtbzK`D8zUCZ21T3=oso<vR7A5KC;~)`BnF}^X)dHEK_rC{CCI}-)Ws7?7)&J$2aYNrk`Bm)_b^~^@G>C92!=91f(glpi0Z&lZ-=npVJ>jEXGDYp8k_aNf=Q>NwDnUI9!%h?#-g&xypiYOfr_zi#5D8c!H|&6+kB`t?*>3JY%rL=kENbY10%lKxKqFNliNRka;|IDWXk^xohMsm-|sg6RkOKlt&ClI@_u%|V~rc%d*As#Th?98<!{coxjOf4|Cz4S_TOa9-Z6Kc|E{bXbz9pqx4Y-pwvKUgtgZ4YJ8Qb@n)`SCy3Lzs`(@_r7(X{pUVZgVWz8|~cGVeaHc!Krm9e_p+})I#S*hky$j4^qw{*_<nWm(hO!e12+Ra9HOP4QBC+A&sim9G1V>OCYXQsAST}kYRaBogF5Ctli*@19I9AvMl$Y~L}T<=!SCsI(0GJ0hw0_=DAn;EQ4j}6^BVzy5Cu~Sv6t`(^#sYkNVisTTYL68QIe;g4M_uB5QNHnIbIeqS5pRL`Zp4N5sC2Z_%@%yvWZ&ltDz6aF0YT?v)u3MZn##Ytq?b}5qf`CZf8G$@aa%YZp9cKonbIr9a<H5wJ(QR{SQB}^=UG;;-Jut+2ZJ)ZilU-vL-3Z;L%PB9%-E?`E+p+WNLmEy$>~iZ)ewiaVmdxriu8Yd~x}A5scm$_e{^HEWT2dUSrRO@0(%}c^qnkHhZT&k|%Z)z+%5KT;ZJ9Nj_@Q;%=aybEb?)|V{}u~BcypW2jp}UdTHCc;jOI3x)3j-0?(n%i8QGLoRq<27ZKZ0(C$h?R`ZBnk+~?BG%m%mrsfZQG*?8MIxwUpTx8+DLv_ymNK7;c7Y%Qt#GUL{jZZmXQgD=B#v0Lt{5T(AfDy#|$C5ZA#k_8J1vN?X1s<pRipR*r0y}j|N#>t$Or+FDDB=cw_Ajh(z4T@oA)T!9%?@W{FyP3@QbMGdu;?GqPyI|i*p`O2Ap#&2TOdOa*FaX5lAp!-P_oHCW36V!J^74FTRo!VJG(y+4rEc%LPRbks#78_stS>f=UXznz5i+Ul?(~rGm1S*6iBG|NqzL1As<c6a?4kBU3`yohQcNgt@DjWS;TQMsiTNX(eQV6$5^=fk#4JC#2Jt$jOAGUjSoNt*?VL>v!4Tap!31ktX@?M|m5HRiYw!H2r=y%&9;W?tIsFBjDKfr`w%Pqg%~x{1a<qcmt5esms$w%XYwdvXt8|h8irWUIE*loa(Uo)RSZm6c);t;WL>um_?qY6cPBG*_yr^t#y0ozUUC#$!R}FXDjbfKA-O8+%Wlb4^FPq;9TnKs?T1caP9;NIQxs=s3DGC?2)_Hl_Ng;M>$E#U6BUhldnKo3S4SVLwOE+jqzILKQrsn38v*q2TA0DEoeQ-Cm1%kQ1Qy1adrLoCbcDgvk<UYB}aztYh?Vc^peVZmr#{OD~H^PV>bZpyS_c<f)MYqZruDQm|_^g_Kw?-Jw`O-R9m(uJ0v#Ym$4Adaw?3A2KRsWTd2yVDssN6rewiqlSADWF?#g_PSzD}!X99)CcJBC_ogxhhmyY{WMD*u8@0|pTg5H1WFU;tr)fOr7m!2<{g7X}d?JXqjh!G!@9Ai!iYK}cY*;PPN9fCCO#8c-N4fN%f^lL9ngFqs%gm`som;lVWFGA(fM-~osWgXtjxQlJ72C=DJs;DE&dmq`N<%Yn-z0F-IM0K#ONKty2Ii(UIy_q1E6Bv&cIqXB>b05kxjFaQ`F6p17Pfjk@z(=ZVJ1Y(I*3Xr43I5{4PkPu=<0)z|@2nc|P00<BOcj@#kZ<kX`ZZB|aGPF>TCL5SOH<JM27EV-1NRDL+J8WIQ{`4y6zesZbwPHLJ`Tt}rtVP*;yhdUiJgS~eQrr;REQNfGvUSPsASUk;u`NXK{>nbd4$eP+S$G7xWiQK``dR?uKFdrJuE8QQz#FBp%*$}B?9=;jDnp}mQEPDM&;%7vR)iQ&JO#$h4Q+~uX3HUO1?E9WI{<+5zZdSx%BAE8c+;cmenJ`=Pyl+=>7CDMOIA=_9~j0eT5L9V9GxxAfVvAgS26{hu*JOpPy)0f{G<oA(W%2#3|H|uZQuB>sT5^!b?napNUT6aXuauBJo)X5LY-cm|42yL%6^f5PCCJ+&>i8n1!$Bn0hrC#Qg(2LqvHMuQQoB>?cOZRgf8+SH2I8>vxtKiRttzp6*Hb_6A33Vjmx;DaIVc_uu!lT#~!|7>HMYEeoo9(deF%WyY-Z$hkJDF@N!f%)c=2jvM#y?w!CIqr9Ub85dvBbz=!FHx}`=ugCGSWSdwkvCxGI9>d{1|2`<KQ9E41)53?~fLczjiqL)#{M#B8tki@+0rHxGt3<U?TRFy!q2MIrYm(VjAdz`u;>!L9_s6FBZ5`A^($>qKfI)T2W=P#@3d4(1Fh$NI_4B_D6Rq|94xP=qWe}{h9{F{>}dsCzscXdeY&EWn7tJ36fFRA|5`{vfNU2q`l##+#eC2X3(d#za<ncT@U>1(fz1`#ABufA!5M*3UK<lc*-^M1NjJ66>+H*g|rOp<hE7}+qCZ@No))Rt>iq3Xai+9YR+U6Y{sN`4{LG&j3weA@QV3qOxJ0uAY~4nP#x$vQDaAPK)n`8S6-2$UbToReZJTLPzH7-13;i`eU=aEA5&w^^WiA_3c<cg=~9ahR3V)a=Cl@~XJWT4osKuDngO1?O{znBIb3JG?(LoEac4@JqJa$2I9?cM>T{qMLyB|0>N^k9t?H+<5fiMH(4|>9tmW`O1Y2M^jTt#0))#EPGCmb&+x#gS_}vYA6}0?<tI#CjGX?V;4YSg3MooXnmEW^&x!GfGec#*Br@7>DXfe6!5a@UCD6;^k$Va0cs&;Qv)pk7*=K9w!qw`;xRC0=ca95q*=GcyaP?wt?>LwMz>Uc(-w8X>8wWSUX6JzND=MdN2RRLgdz{QsdLS&NsIpP5S9{f0&7MAB7J6PMN)C!4KD!&$d9Rm&LE{sMU3$b%wkX_mgvRa4JB@~9Y3>=hzN;19PJdR#4LJ1N90;L7msZ?=%;SM<ItTM6WM=!mbji+su`d(fpwBQM0#O1J#z(9u*g$3x;aq*ej$UppQsBT-EVKFIo5dppuKOewzttE-bRkQWQtyUARJZ75;6#kPQpdFO$0!LRR6kB`RWlK6%+qxoAJT$;b70gEX2%E+&4R`koR4zt$l;L03*9cpwxy#AcN3K9~_~zWaPp*u!oHp*6>ed;<8b}7IG=upYT}0GzJrn_zn|_qSnXh&%bd!*09=b0l=vU+|XGa#H@mhy|Pm*AjPyq{{nWnza>k)$AsN=2%FB|8`7q;!0!o_ENp(1^yc{|JbTt!kf!N_#~7aOq)S#+Q{TV^;V^LT;eYln8CzVd_&yJsg=s};993(gC$=%E%j$uZ^7JD7->d1FBjU`RGC;G(aax}x;ifjI<GR|uI1o+>!4Mk=R^f%-muv)x7Ix|NA-2c9JZC=&e<P>cC+bO2JK_%g%qI}#U#fpel@f`Wm{l8?v;8v1_h9j!kcbR9jYTrLL2<a!r>A<M9`Xs|3I<f`tfvH%YwH!54$B)fR9*24+|Y6t)<RWYi{ki2;c3fC&YAPSf{d|Iq9VqLI+FYe#ECm<rJJRqI&%R$v$EtX+Be(-F<=Lyk2{LT;(b08w2=noVh{p8SaJ1t9=$1rAQd@so-y1&^{UPVNezF^@S{mXvF|yM_AUJ;)-Rc)pX0NH!kJ&Ltb+Q;O%!rHr8sPp>5LSZAmOVJ`&eqHO1FAXr%XP1uaw4AVO=8zC1A`&K_k;6*aI+DfSP`~O%m0*&VdPo3mZQ8fMKJZ3s|)#;0!aR`yO3K0-y4kEcx`oaQXffV6z5M9_4odK!g+c_E)8e<%b-udUrKM7LQHX=qzz_{sE_4ZIVL*s>h6Wnw!V#B=Y?i9XX5tSqhtPVXge`1v4T?dx){S6T9R4k}jB5U%zb0W&KzHu&&GAWNFVj!!T07h-q+ak{oZzt<5;L>@fo|XfKwdagP~X`yJCNZ_pd$LP@MK3oeC3T9RSJ7Tw}eLZ)EX>X<tzISy!Q_-57IcITaiz)&u)Bb($vJ5v|P*8|@v2*j&*HImcCO*uYGiREjLqo)q<U#$T!(md$Ft<W8(S#_I>g3^Uq%XPlPkYIrnMQx3?%DnwoAONv^wQ>OtC03#7`3Hkel?xOWtN?-d;{HTCzTjhe8;3Hlq%$6@h4TZ6EK}9*ILH*TpQbPKjH=)sc|EIQMFQNnq%YL;>bdrCza!@}pl%8^nUTmDR-^5qPy5E0Ob?r1oiS?tq8=j8rgl2(PxdMrUdjNqyf-bbVWbCXFYqC^52Jgqrq^EpRDg6q4DAE+_1cKPy`&aL19OZeXNhY+2%z2=6M*og$$_LMieB=WgAhd(JcfLNAkf}iqxu9Ng|GEutdk}&{3>sfAC+EVCOReey$LUZ?^uDmLK_J#9-~n)hE~jNWh>lc2Ry`In3JtbsPwGN8U^thG|w=@DAMm+tWk`Q91iwy&(Kw)M)oI^9kgjl;&@t<Hg2}4Qt%uj1W#ZV_3o}EqO=>&^gj>3T7?e0qqs&lhOPyH%@3?$@wIzuRCnLXuXl_!@nq@6d<gcCVo;L|&8G><TrOtqQ>pN}|0~z!rsSjKa;mJsSqxUynmsy$yR60N*GSUKI7;;9yO7{u*Yx&Mn#)0`)HOfTFGD=NJWaeDi=9KyH_VtiU_qEIN4YyMXLo{ZX7vG#aSZYd8ZOAFlu(gypapk_3XqU<aa?n=DQ+kWK6!4R=0Dz$p@t+8B}4m6Dw;{7By{7+c0!0D@1E~tD#Q7mZJ0fR>`yMly{&CK4W%M&EjnS;(F|1&KNNh7sl`|AlXECHi|LUDKC$+ocIc14hFH%Zm6sm1C%NJ5h*<Bj{kJf0kV&>r%8ZOHGom<jW~?1r7MCb0GPzi3R!N<ODEk9caDR9MM9e|nl|-;_&8h*AGH74MmaHZ7vkf%S0wJ3!oKH<45Bh0g5DLPB-rb+E$VdIMN9_6gjU`K!B>ai|$*dpU%AU5Gaw(F10|rb{c=2O((HZl!s-Xp2Pz|(X;eTTx3OKQQfw@I$!P+(*DAfqvwp#{7!0P?5?6MYBxOCu(e}B}Gz85MLk|=+KKg3@EU77m=8DZUgA%3z|=^*(-4*+ZP*wWt<ohNyK^&}Wsv!SJKpVpiuq5%Ibz2Mb8B~Y23kuB(4*E;`JfR3W%GyJ}@I9wPHb~DWF^u0|xL_hH~aSId!<AQ#;oc<`C_9_9W=sASEs_VMx4oeos&U9B6!RhR#nrJ&G7FQjFLSbB-8?%8X{aRpP?v+IJramnS9dJwNW9xsy#S4gv%2{&J^Rc>y!jZolA&3^ozn_|csn60vOV7x^zHwIStb)4cQrlfrN;KTJvi4Y`ekQ0<t+)=fn|4DY-s4lBKBn3nB^5^~1j?jRWz&zu7dT}AfoUq5>(TE92AOCSa@=yjrW8sC0vY{mPgZn~ULTSex}y^R_@R&Cw08LjAf_jHa7&6CQ6v@TiLx|gplW2k=M##nguP=M_Uc0t20x3`Kq4u?QCLgH_aOecMzn&S6#XjA4wQ%Bm~$LjiQz#30K#h)r=SE^(4f4<Z0?N5zJ`j3EqvzZ0Wo3=MPxSR_w?)-IDHaGn!N%SR2>OsBAhe=sn@;@BhsBuPo>$T;)V9XutRmWfRV&Jf{y^_1M9H&w>0}N0pPF&-Z}?ED|tKj$&8w@GGS0ahNYJCK)H6H_*vy~(@V*)d>xWNU_vCo|D9FK@}Id>RU*~CS+m#%NNsz1j)OOH{@T?;+*4DyFYb2KkydkbM+P+?)e(;??<3(&{PJ0t9`JdmLbXTNZmO-1k~ijBj1LGmiQN6v0I;c`3{mVyCox{q{3P#_6^764DnBC@68pq;_7*-2Vb8?HmT>1Ah=kPP1F_Y2a)i9GK!lZi_^o>=M!HS1y5M83+hfxwZXkVDN^<ibJ=A9@N$-}Mk>lFad$qib15g_`eHeO*D3o>}BvL+%Se{8V4x(Eyu5jh#A+51^_C1gcT1+x+=={}yww+r8Caon;Dbkk>oZ6{)R>(=Q?}e^-n8B#h#~WDIsNLg0yx~n7il^`~s2H`E=Gsao{OJ+H*9S3J{Sr<fT$Id2G%he2D*?4UUm)g@en#Rj!sQEzm62Ao;(Dv0f3%sVWdMH+5P|g{r15ueP~^(aKqm^jxn-Wrt>C8zm5-?y-1JvKIbsS~FE<%E@_rX{Y9(_~m{wiVX8}M(1U8sV)zkq0?2N~@!}LJ??ho8Y384L-0}l3=4R0%`b67?a!lo$;DW=Upc<&hR5#j2q2gZxV0x?I3cnsiQ6u^|)+4BDs1dgdNNH*{Hzp`-NDpSxU#Jyyntnar8OROKPlX48w<f)6R3H2PW@-27EN-}y4*mPkMLQV?U`yO4fk@sn6o5RFf0pTeIa&F9$i5iljjR^)q(@%>Hb98dg;g1;*>I>_PZBbF7Bj<S=A5J$X5FT_i^@!47!e9}c%r>l1v!IBv{sN+qchxO)cQn;{0L8g%e*G9|W<Y@%_*Ewdk<O6IQmIrJ0$s?p{Q|aaUR>Z>dWXmLyU8~w{)^MZT+E!5wQ;5e>wkBD<;A-iHN&o4;oE{CMaH;n-hFA%wr=pTGgh8nY928U?!a4B`pommLIOzpAjgPbo9X2Q)1iNaz<SR;=`z(rof(O85=L}xaHQ5TkH5=Uo%uUlqzd7rQtNpw)&+)*y7}oVTb&WNaSsV*_jtZBCm=56ao$D@jw$pp9FNllsyKfad!<QoR|fhulM=@G?OybrPjZY7@Eh-W_MIG#haT%j#y#q1E{}9C*Hu%2-E8y|j(ZJC$Hl?DCFcv|>NxpCr~7i}6v|O)BoG%#WCT=CV&JURQ`QH(dcV>Cz(W>hC9sAmaZd&2&=APNr{-}#G1UMv+}z|<2UOYURTablVRcJ8L7;w?K#(v(BiN!_(m|4;QIhBw3?-BS2Ph>sIKV_<!!c5{`9gqs6Wh3A_xStxo0Q-Ma_P;@x^#G*n|h=L2+1TN1Lsr`sgRCHP@3r~%qa^VHi>k9?o@*VaI4)6r4Kd6V38y3>Yxq}SXyX3a3D(ua2psrK9zfbDEGl931@om{oGAzJFGGXInsJuWC6P>++J0&Z`?LnFXqicM3~~1>6W1)6c>RBreNBqUM*E_#qx#V=EY3de|;ewZn-(avXxz&vn<pm4_m;QHI^Vpg;%SF>D_4K=4SX=L-FxIA{*E3m$vZXR&|qclN|H|4KBMC;Ns|H(wG{Y3|KmW197`1#gLcFT9^_3Mrtjmw1n>BK|K~TIVj<z<Kl#@Y*>KmX6=eKSJF?dY)S5&HtG;E(7;aLt3}p?0HpTW8fQegf1`XCzX2T@HA}IKyh+0yyE-ETPXqAe<HmAj-g@B+28#m#p+3+!P;29|P&`cbHQ@^N31|dZ%ItL`cJ3J>yX;ljqam43zQtkpM*qkj$dXe`slN(n?7V@t{>x@xA!iksY-(^RY3KZIbYvHJ()V$}&4yxJRihAduBn3BZb`A+vNjs5sz-_YMO7ro>>B%lR~;ja+DZ3~kz~nN4O(Cv46q@0l|%Wpfk@#vLyQZGunZ>K2wwweF=2GK11+0wVF2gmG_R*a9eSV8OZnLNe<O4PEB@fMX4Y0kgykOBVE!$>%uSIw2~ziekf=Ky>}oR&D|rQ#;%Y|xqFs2<J3uIh98{o5f)Z2a6;*>-mXXpS<`?mkGq*kC6Th;q?)>r*{095LPdqS}Y3y*{_8fWPX?~fq@qDne1uOT4g0b7~lX-fW7V2j{_&1Tb&3`Oz5G>cru1@4vVyqPlR@`4<0l}4=5N(+-)xigHPy)QgsIVM%hya~lZxGVO18nv$Eba^ki<E{nzyFT)h0L?#nqw+tu#F8NM)+L!7#|MR9bi);Ngr+CEV}b->IQPRt1Dh`rhMO^xR0D(z`kB$-vKttqNp+)<;2Lc4wBX(Lpelkr`uP$@&K$C+OHZw{PmR@V`MaQ0J<Ovgxp_QJR1@TbF>YT#=G0ox!5UW&{J!kqs;)_jIYRxxXld|0iDG&8uvHb(n(;4e+dthU6BC74~fZ{^bDJ65;t3%VYL`ZWPqMJr_nGVa4TDeQmdu^6=hu50MJ`N$^&4Pq6qBIw#VOU&jDUr)tT5@T>OGb-dMz(2}x+KuP-DWkwgqgB#e0x7s%xFE9R0%Km$@JH>=!xRc`biBLkQ<*0%L6=F~nHFzYw${g}fbyhcv!RyUS!0*zivIA>XS5ne|657!@`_+O_3b#;th1p*;<^H}Y(ENRv|!pN`~-a<>>dVlm}-NHam@kEK4Tx{8dFuhmL+cek+k$V!Oa<R*^h2lqSG4meK;-&YHBw-S{xF_)t%|G<Pc`3Vw;>mA+o7{oA{mOc$4ydqPj<R~ewikikI;}BgpL$ri%|f)w2)`#OfV&p~a8fS&+lRsSG`XbSMcFu>y`cw!Ou_M8M|^X&Verxd19^>B>-QPcEn;jcq+pheY<x(Z)XHUq>r<EnZBz|qSlXxyNGC-bAK*!1^j14*A5E=>;qIOCf!8wr$oU0z%r#kZEM@Y08KdMvfN0P6IPq_i=qfInda?Q{)Wt)zQDf&IGq3p7@o@*bG9Icy(^owrJA%%7z0;IjE5Ou|`nUY~w|Py#ELQ#+RZ{i9Zs2Hu%Wn6go1$|Bnvs~K>Jd4RsR{7k!GZgYStFAjMmzk{9?<avbfy~?iULtC0SG5f&_Q*a(&?FGjo34z3DGIfmg*3ow6pw-qgF!_Y3c{~!R|qyV4+v(ljb*6{f0Y*BKLC8$+bD3V2#0bPd~edu%?k5l30mYK;9l;E)A8rplsr5`xvq%llz4a%gkgsNiS*&6L46`nKK)-coJ}q|3pw7F*Xm54SDM_Hh{PAyMY+bF>0cY1z}wIIPu6g+9hd^Jd;5pzTo_p4NNObfJ-O!flZVQ8+OD63HN6^OoC%)X>v@;WD_7?gu?uSCM6qUF7`?30Wmn(2*fw`BtPwWTwkgb)GNtz2%6Z`Vc_@M|E<mld_aG)G4LV<Ex=)`M?n34IE;re4P>O5xny_Vk2?+P>3H9*dW_ptrd`VduM!#oH#XFLfx8<gDf=lmk5H@MkdvU%XXavM1vB;&fqyOlP05mW6dtjbrFlk@21Y23P%717_z_kAC{IfO-04(nL=Lx&iUx%HL#3@Q`^BX{+B%tH9ALplpGm)fq23F@G+f3RF#<vJLe^x0GY=;wkRjMe@Dcpj<S<Q!1+B-}+FXgy9i~=90kdS)Mx^GQVSwe-VVKw-HfyQPCAN|#jR+F@L(0**vRTEYO0H5oCr$5a<+Lm&n-E&vRGcP-MnM8%yW$y6<0u+mbrY3fH*;Cenvy_!IKUxh;9vNSRLF|5D<v)404Gmz)Kk_u{JttfBm_ZvyX`-CH+O@2e@&F~=5ETn;f6Cud%|^eVo-=?<5K^_L0qD+jZjAbP8Z+>k|-@4{1B@~1yW6k3&Bas%<zfT7R-N%lD#F1?+$PE6xclt6BU%v43uRx(DGDQ-UKeFMy<o8RNou+D<JS9xDK>0tcwE{Q5psQfgKQ4FK$tJR5BGjUq5pYvU*J3);pDkx*`clWyUwyHuzeF<$b7k2{<1X&AuA7%YS7>bpYaCL_}+X%hym7H_o#VBi0HdT7)c4tW_7TFjxJ|84t%8T=8Sz{ZOCwoPw4<8~A!zEvcK&$W~B5+{Rn_z8BzHt0)sLS`}b$Xa%HQRZE&)LawVQ;tr$_Y5J5Q|JF61(E<t0+p%OK_>4^Y0Gam>P>(+VNV1D^&2IVuMqVMGE<=zP7d3za)W8&k?)5azTY=^&X5i5;_0piqZPrzj?A}*l&0l8R3wsp4!W`014q~CBTZvG2If>pDyCtY`d<`_9%k6p6=eC>$HZU%cj{Nc70boazUljysUHyI(lte&d04O?ayzEVO`@hf&tD`@&l{Au`@^i~DC&^Wi0zV+TEog@MSk5FC_>5oaHS5{l7eaVX#huALFr)<|zia?lf@<Yby!MGj3~~!>?5S(RlETLBMkEWT;DY9P?9R{Wu|jh)IovcNLcyxSp#a<TK-=dS2W}qG@qHnJo?<4fMGK@iZZ-<}G>FMDWROX+aqM{@+M2B`?dcc?$m1j6HwtQT9*-r<#csRqmis&vXRT=T)Ekaw6VMEpb;(o5P{}s5{vdfjqbV_*u6&(IUibJaXFr>@H@65i=J2+MHLvYHh$NPuxQq}4e0Px>$fdvpJDC_gy$2-C(0?Y^gqQw|;o+uz2$Uv)MrgFL^2X_#0n?J_s!x*n%JZbbC2cmB!*I(sLS*!`BwsiBk4rcs`Kq$ro~<v7oaKS!JkiLxdA#*0_lIh1MVd8vps=D_+gIEs%4Rgwzj>sF7-vQqCrpllFMe)U;j}eipyd(agjV(PM`%f?2=BH8(KJdHEFCe4mVz#N7@B~1!WG-r9{yOdDCy0Jk)z;v5{g8xpcNl6HwL%%U1WL{+`ph_iATiV6|Jz0z++XX<Ub=)PZtSTa-}}QfIdvQs{Y6IBiiQt_YdCqqLfY`F6$qUkdo=e*udsP9BTnRw#}w>nV`^;)E~=pnK|$vRSY70BIsym%m)Tqa@2-Z<%M5k1|Ix+;OtrcGuUU~0E}nLfC@BdbRG+wF?(L<GVJB(ZVm@y4M>Ha%C8OmhS8<z)aw{j5i0|fV^0^n1gf0$0{#AB!G%QvIW`a_3Sk96&5LR?Iz{e7HW{inDDd5Mlg&u;d9;^iSY48A^5#i_UEZnRyo8PPTM}arQYzm^1^w|;R!ai&(X$sGKM3~#1@%?S51ofe3bg-#03`4q^bGdCpC_^m=SeRphX<QScb(tj*@YeCDg<F6lIXS7=ZEGJN;IWn2N2AUM7*u^mz?R0<tWl2D-bZBMfHpx8wSAfYQiHI<&)=^Kt}nyQWjg;`y+S__I{L@(jh@<cWjtNrjU*XrH`$DsZ$-3O$TmyWa0^f4zAtZV3l*8xgx3K?>Q+ck_Pt%n(eSJS^*z07|O@Ud;)p|ToLBjzaOz7hu$9+QO@04Hw%}Im<$?ajN3HlH%doBRIsqd(F5R|%rK>@os-emVvflgr6B{Q!=c+uIrR3dS~V`h0_%kEAF$@G!foK7LwJZ=@@DW-u6ir^xI$c4pPL)|NOE0TBl~)_sEw$5El!Y6WBa~!M!hKgo1ZvC#iqe%O671!a9qc5<LPYl@s&M-MH58ca32jae1fG<-VL#9QSG)QW}XHbV7~|faAJLkNqoC_GD+>6J_Ri)$jz}AD#N^Y*5CBLka?`ZgF2mm8E}Qrg{3H6A_|8g_9jT*EtNY%XIS$JBr24s4=O!*J$KWxrmKtVh9GOkLApUXiXl6oOL9a)m^#>&rK7F<Eyak2zM~A=VF=T<hr`g2QeM=2{SJ`u;g4ta$hJTO><M!;y`n&|A%VKXHsfmgb_niz!H$)Xn!3RXSI`bE@JE?lX3rH#@uCk)C|;1$Whm^I&FS_@!nkk*^_raBMhU*B9izJ;TRVMwRlD}B)GqTD)ffjI96fq`V+i+{tfffehMm6v%jA8;jEtz1;gAds|A56`NtaS<kAW>#kMCSk<~q{ky~GqW87HLbf0D`4__h(^NhnvO_k{SG^VSH?v#r!8MN2PC&d-QqYMqhF>)GO&3kYKZo^WWEhuQ2dTtG(|W}dKRrOMNc)3%V{4E8%*Ns4IAsL`Xp;IeJ}Dl*sXZWI)-!bI?rxCQCCNJ4{ZhjW|zv8GGzl1uol^g;ardHaLoxWa#jHPJ82-cBADTL7m5P%46F4}^LT-{ftj$&0ai!W`D0DJ<HF$hG<-#D&D#?sg!*EtW7Ns_bifNbLFI@Q3DyhD+jHUf4*8$3_v}H!HTN<`PTHS2R(2i4fAL*r-Hxq)}gX0Wajxg@G18A*^{EXLw4xak%KY4=_#$ge*L56Q7j-VkHWha@X^EP-@g~3FxrJCtC}JW9#OvmS(!@ak+kd7LAK&x{D>yTYh1BO%|2^2K}fWwgLHrFQ{5k8Y5w7Wy>0oUP}hPce1S2Se~^tW>ca{Fg~8hMPZ}F`=Lwln7xAQ&8-+9X*7PxIMJPcgA0*oIoM$l9Y#b>;Vk=-W&8Rp7M{m)q%t-{AQ!9eZdZ9<uxM{FxhYGWI<6-$$_NXdl(l_R^zsVr<0mp-(mVJlhe?2cW?<B6%zq)~_YD#R?9p$Q7g+KMw*@>EXcCQ6f-=m$SLvXQsmGbSxqQaOWE<NUwQL6nsz>gT&bt>a%~1Hno+tkoJQcrFx)2f&m5{ytA`m>d_Y=|QdYF}{xdd6fb*M@92AsMxj>Uz^4zOCA0Z%uu%OIq5xIoI@ausd|BMVa>y*Fpb!%=LmYBH!YAs~#0jLpuDoid0uc|A#DSxOWoB23mMcLpUWwf>-7h^o{wI?*P_)G0<;5kY4w!$TN4r6FwC&~YU>w=<GTDl`Z|q_w4rszR{^BoHVs^@>^lsqfx^|HE+|=3GjhAhm?+$j_*v#JU-Pe%eZ;Y0>=aVkv0rJT^c(MwvX;gb~0vv&hYcTT_+DbwDde>=<AWTeYB-=`ykWr@%9v@g9aHtqs40-O$7gcl&v*Lju`8*QjJel*L`X=$E=!MJ|)?6mqoJ?JwMh*Q*)re8Y)lTwl=mN{9kJFI}hBlq3)7zb?S>1X8q@+Xi_nB5r5zPGT33n;^o@KKm$`$}5Jeoh5noV)xsXk8N_X&+ZF5w%iC*)k8jBVT;nF)b(-DQHDi3xzdL&P=|vUod>Nww$*SabcDT(EWvruG0}-{q{35MgCI>QMJN55Uu7&5&+VlY0mp-O-7-M5#Ff!>Zhzc!1MwM@(kx0~O1E*HZG%IfZJpK=$y<?WW4WN5^mJPeF>sH<5s#(Oy^%ZxoIri-yF}`cTS3-RFrtaMnQg;`?`>kBlAhp{Cfxp$Mpyxo{E~r(V}$Xc*a^O*+YM*Fz3x=YlDHXK9XrBZTgsyC14VD>%nU?Ud=>GL??B&VrH6ePL&M>4ye@ObT9kul7E|;>{H<P`p@IDQwhLy4Tw0O_>gS_ZzBtzXfzE@;WWy4Bej9kgAoxsSZ*M>AFTD`7Tkmm*cOSg~!ebvpz+9jQp=m0DgN1zWyr8HhK~lZV*2&ve&Az=Uai}-i?!k)fBwQc#H^kK6{LtKTi*?C3Lr=76lGna|tl6@(KyggRbrMdP<U_qj$ByAJ3M*MtC6Yi_2u-!oWm>eTK-UF3GqDXJA;dZHT>x84KeI=C1YasLsXPc^MR)+&Y8e5WVoRPbv3(ngqn*t>cq{6Sv36GOmSio_K||9pE629_ZCaYxB-g+I?PKA0o*?{{BenV~9Xn3>Y6EnifB1Aln(-R=c~^)8ri4+UfrD|e+q<KLH`g@0bkld2QV<PpMg=Y%n|%zTxXdi3)#z#$!GT3BQ8pB$t`A3c8`i$$vR(*C#II0#r8?m~!y$!<(Y7eq7@l0rqqX$jl7ShHd5A!x=!@R_1kgU@18}l5KgU!gr4OiD`KaTVY$nim1>&qppe?bt&c9H5zQ}W|OK1|JU!f~=Hf?JWCN`XzMR$u#tLXFJqS@<dyF3PkMmg#P3|sJ1u;PAt+_l}oq&+$7V-w@C(Jv^Upl);(8tN@ZW~O(bI<uW1trM=WQgrSbMeU7Gbc%RTs&QR`vXyuq$x%NPAw+hl4%t>h5jGdq+{-oQWT0FMCs+(F>@!PdNWw)DL2%Bf28qNv9wdX!7l*d*;#}9W+fm@B8uc-ZxRj?M3s^ctj@%AZQ0lQF=nZyd6}`QwbIz0_oS0cYr*_+vmlr$~<)=j4PhB6lq%)h!z$T8?P|@vnr&9R&Ky7#pk>Hqf3d9FPM~&>JTE+PX;<J+B|J!MNwnbSO+~<Vl^n~E%w4jakr(l&N?oPPSERceL+blJ4;}sk%6a=?L=(jg#iMS(NrBo0$oVSX;GNRR(m!J>LE(jHe)&$oZJQg>UhHSJ97^xPfWa9Hlo$tox;d@Ia0HV&~^UA~~YMd5@@RV17g}f}yM0I-fm#LXxZBevEFRgA7=9Y0@_ue*U>E%y;5n3Zqk6=V<M6yW3q_5M<SS03%N5dG7Oo~>LcF_7y+Y8s9O4o=J3#CX~u{<WHz8w?>=Y)YKIDQ9AxPXsKy8EObnayFzZhIj|nFIxX#Za0l+B>mOK)|9#!oQ1=pdm`;X~C<x9%~B=X(OIcww4#ziSDO|!KdKAcDWO-!`cQA3%5O#L?ll)H}#{4-sl>@_o;Q^OF`<eydNE!z+9qs`U-+pd&!+R1+EocOPQpS?C(-hU3GD`XT=~8GX6`Yr?XgM5WV=ye-xu>0n{-01TGZ+EL5qzf^q9}L(Y|o(5TNwOjGiR^7GGj3aq{9L&%~W6KuEvm~sy}Y%6<b+KQ?$@#3F3n>bFgPls@jngL*qactVfsR8PLWj!vMI6@Uoo_-^|ByF}F%it?Yb~r3<=d3F9`eoS*5|!N1HLH;$s3N%;{?0B2lfJP4AO=T1oZ>F*;#AV(b^juzj=AOsWriekI`OY?hlw%}UHXLJN5}Y5#W0s9vN^Jc3jRDED=Kri+1B^}9ETq-RBO$K(#;#pmHtbU??T0c4bx4%2q-Cn6WP&DhKh@fFnwu`N}kesAo`z3|9Bz~%>WdG8))55i(dsv+N^%K@6~QN{<PijMQNo+3C_s2mV*3`U;x(;OqoW^DmheFqi8un8o_+&C^Q%sGi35Zb;y=wi2je12t;pyjw%K;kZicL!9A(hJtII`ICwTHXBzRbMd29P(N6L)jeI3(E3Vk=QVEm1TYNWbEzifjhJDA}RAVWVx%%S6oEz_3mD7#)#oaW0pT8#SnHZjNhksH+_G}l&66jGwwEsh&sW5(KWWbm7^T`P&7aNfT%!|Ik2=F{iqih8820$TC5F_3d1FaLR`=LKba!Y-5N}$@guaLvyj=6fE_bPqu8mUU`HSZ~h9xA$#8WBOsRk}au8dfui%Z)>GblGg5H5pr_hj@^*GIc<-^)ikX3Vow*GB^lmQ#wFUO79S+Nk)baJAR*!K6lLfdr>j%&`ohe%Ve>oi4xE2;cu8fvxx3=AHO%cm!F8e+@*YS7%CnVk25qh43A}F41y^}jJm+1O5A{)c-_1^i}FdO-R^QvgcJk_LITiO40}_<TVFyO35VCWhLvIV8I53qG|ss)f<!G+NJZPSwW`*~yY_MHl3H{jN&iQdsq~NWo%8-!2r0k?Lni$i`-1piJHmxymO^8~9^1$oKCvyT<g#<ltUULAm|x+)t113U2s?X9Jy8uMDbDPn#9<^^Sv#RDAu@|AoKuStXV4I9XC8aF<j7Fy-tQJ4YgXQJIJdw?NF4=otujH3yG+LRj^56#yh6@4jdK!?53u6i*;l5Aewh__%<)vPHgsTkO2<l4UjQ2L1_?jptLi0V&f5QD6U%hdKy@+JQu+daR}5&<7JGKnx4t(Mi%dI<Wm{P}toHIfri-TO`h9=J97w&4!E%Cs)goG6`Hw@ot->z`Dr#6M7kg@zN1HSsI(Eo{Nc~&kXRpNB@NwX41aZK%Bk`Ke16CTn5#Q-iLkdv%`X5OmSOdvDHBiAPCeXv$l6Q;kHMzk4WHXDwo|(eOspkT>6T71=-pF<bl=!$E95L(#aCIu}ktFz;_!`fY21D{~{O&jxbM#3r#fQq6I@a^C>|sy7Ek?Eo=>Bll7ZxX5zB`;G#_b_pYy+m3yk-~r%8>GnNXu3J<dG4j7+P9FEpLcKII;Luj7p$A(gHBxx^jJNk0*GI*+55Z@S2gWU3Ax!;u8?KAejQPNKXorh7NP`<O;SO15`Pqlx5aM6Zb0qJRYI_FIR|EXK9eLkxXJ*kcQei%|Dnh?DqPA$0`+wY*esPq$dg0=RS}PC0fjbe_9VT*8$~RBiE|*&f6vm5u)iuLu3f7FsPB+s=8G8K$M9Ug0gYscuwWg>`qJS#Jsyp%IS8T05ZFUR*aNm>&dD_3O&5XBD;(sk|mg2&tbeO*dzEJs~RrLHrDyE0v};$5jn=1%tJ7X$`kNLfBH@V_21hWalH}a3>Hf(n^%scg=tUl6YyhVj%VSmi;b_uxi4^u8`r=sBXN=OtQX@pOH{zpJavXJd<~-o`4HBf`^OPqI9}wGZbKwgXjsR`5X<STe*;vbNF<rNZ8`R8sPwLW=~!$p1>>$7{B1Z@5{jEfyuZH*wi8s4g9Y^iTC@YAVE)%o9T&N1wS|BcF9Zk}Ltx-0A`lG~*@6xvG@3>++{Lkr6xXQ{e|$6M&n4@cF{t-abKR^JsqVhjxq@f{{VEeJSl1jJy7_2wl$B@%;IX7EAmby6#VzU6oP^@s;iE+~NWjTCw)&_Jv#wF8DecnIgBrD!@L^tO%vYzD=`JpjdfzN56I#CV8X|$Mb*I~KBd^hnx~l~-049jYFWDHpDdgqN;;#iYK5>qqn6bV#Csq-GjXP&uuw9nbFz02eYF>t+#H7fKVCehxAul9>!VjX9xgc`w?5@IA_+E?p+S%g30zgTmn&SB$V{MbBl^Q$1GzTYkU^C`xq@S3xtsaUIi#ZF)B$uzUynWU-2dZg7ky5B6!}RCw7}V<10gb$FW-9e#5(9aQgyd)K3;>-4Juva7UF={v5v!ZTkle*e<L}daLdwq`1rS(k=xeULY@)RO8j!EbZQpLH{Q6wcsD{X3Pp=98WQW5O{D65eJJHFiZ`~&8-DVNh74Vy|L}NAMg~V26X)|)Zfuyl?sE(Z(0C_^0hHVM}CICU2h_*l{z|~6t)@ch{zf?`N$v)U}uAg{l|C_9e=H@+5N=cXg+O%MJMQnt9uWk(>0;(gHZ01}Snw7gj4fS{=WZ*&b*AmzI6<EyUjTT}Zs?Jt0ktjXy2<76?dWw-~YN-^n8@mp2gg7p26E2u!C7)?})zA!vj82#t`j^k?P<y6F0Mv@hFm_h7oXbwF6O-}!?M9Yodev48y-CX;7;!cO@pes)OYlwVK@Sx=W6~MY5gWq=je3zcf4a5d3QVThgs+m{$4Mf?0S++#N&IfMz{X$HjH2`!F%dgwLH;$BARyZpS=)TDWFo_%&gPa{;mE@t14gZEJU<(Pc+m9cZgjl#M>QPu*)U>RFJX2lCkXVVWE+R@Yd%>3<fXWkQu+8UG5GUa_G=kNn~&u}x2~ZR@^6%7i47=wRjCXa&}cvyhP3AI80*CO0igIr6U`J_%U1|U26$z0E7}Xm^W;MX?9JKA`R|VEL#gcciaO{Zyh#mz0bK+AZan^93iI_xPAlJ$j8{uyP8qmk-M5YbN;)P!rMN4+ZRKr0ez%tXpFdo}Fml{C3kV~ar(fW<MZ*9(6D!ZJ7_)<{$Px?nwa#>HanyCF`>xaTOfgqA?R+B<=xeFFka&hAgcN86UU(dqqkUoq=jUlyCUn8Chl(PZF|P#=9#VM=6;RVaje=#*ZL+0^Up3KNEiM6U&f^qEJH5ySvAm{R<&f;FM581Ef23kpK%PoF398dls399?g9ef!C-|aArcGUFD2#so@&2PPvfCY@X?=DK_ZO9fRnDQ}a?nm#a)QOJH*Fd?y|IPV@iJDdHm?+`g!+JKu2D`|+Zxr9a<IH|bVH@agtAuO4NB@0bx*yY3b-##K{3{s)!x`L)*IrV=?mV+N7{$Tn4WHTlo9=k6%VLg!Z+m{)8rm$47BYMz~cz;?poxLMl%1)@UtCTM+nafkICrWPGV?(u^#xvI3kf_^&j2?#z4ZMU7}KqN92@)4hB-X)lK<F>ms*QeTqyJ7JZ=sT5>JDt+1IDaj>*TDMh=iW>GkXd8srp#uRAga3JW|BX`JG3lZCsivG#Dz9*5nF$1CA6vt8-JA^aJSDD_p%OunHt%MaHZQse;&$f6JfK9`(Yzu1nu2~bHX6Ms<8S&kXjI5qlwDZ(!KB)OwsXjM!)=c{RNd?Eey5VH3i-R>gyEp(Yt^R_B(hED`1g2)27q9E(C}VxH{11K(8N305o2-EX+yuEGej@V03?O*Sf0+Q}nRX0`%`i$x`!t|8!;e+WJ+ve<b3g#TPS!6l!xUEw{<+lv!2QY#f&MH#A<m^_pf~yR$P%r<>q@B^@+?M>Au>E4kr}H<p2{qs%DDvE)dEa>DCMo4<-N6N*St0bjEc}(>IG2G&fKzt$7(|C?d2{krZda&bT?%Cr`Y$Pzm16mFwS@q%<Wl0nN8$#97|WO!^OAH%9jE%1dQbB1mY4D^p`J_a1!F|^N03K10${$GY}ug%p!<c!5&p?y@^`H^EUx3$etjgy+Ua7Ejb25QppdCF#<`l6=2w@h5<}#1d>Zrfi^_mKqEuc4_DAVjzOVYyq;JghemqiG;R)kKIv3gX9S8TWjQ$j6cgMe>4&%9>esRjP)+AH82Ex{<=q(TpIhEitd#=y7fCy+-k)ZFDN*Lx#9fs@tsUUf^n3o+3Jxu4?D9NkALxR-O}KC^Yk>)EYr0*XoW#9kwjYQQ2K=KMRMd2$DTRSSAsa@ZYi4u}oovRE8Tbd<Cr5wi&qn;bdECxC$Ct~r=~&kvsc3pbh($zz4MiM6UUF;A;<ZJ(#|xeDY9WYy8{s8|fqPc&QQ`9oB^P*%j#E?to)9}ao=WE;=?6d3I($4rQKPe5&n|0Zcp?sNdL6TI5YQ(4;L`7Lw!YOOGoP0Wop>ICZLfc6VfY_nCycD2k60{aFIz-0U`c1Um;)Ol2T>`d5AryK*T%3D@orY5)fuP({mm>ew2LA=3<E+d1m6?RgZ9|76V(OVr7oNX7J+GO0=5Y(-02duW`sG-jpdAY9dfFhmU<h1Z7Ad-@WF1Y2*Jr87#>Akhc%$4>)BwrU9({v?L+5*-vpqQgRx#>t&_nJ*E#4qWFT%jJl$gVky~VnB`TRxH@!CS3Zt%*d%^)IW<U1n0nG(91T7ZOu;tVvS3h}zx?`LZ!mESJP8?mK5%|+6AQgiH&SfJffb(-?awfY?6}BRGs8MV*k2!7<g%$ZGiGa;R=;*y_P$ljge3yRjvK_9aGdvQh8NEFA<CXQE?^kW8I+S~~-7~#X+r|~SF|?>G@`<K%=b@qDb$q=|1x70y0w<tU%Pq9^gQ7l=AM;c=<(h7G|DpqhWnyxLJzJNBk*lkPB>C?VRBIzJ#!^e0|Am12+``XYL#1Fxs<WgvfeK6ZBWrs6g{YL7$jqa2a%UksAYm9-9#T7c5LXZNFh*6REc&Y@%lL*$Gf=3E57dwvAe9WZX{3(9OKYnj0WvinbCMwdWT43>DV-w1p@CIs@Y8->Mr^?+7(~Ox>AXpj)gqMIA<r%NV)ucC$q4V~QAUZ^?ZbpCIWHJcGo<;Ho;3Ti9WX<FUGKm)-bwW7U5r5RuEe5&|HqkA2>zLEIRc!KExge;_1O9wrG;Oj%4c%`*AXL6rQ>S7o=UEn<F=YLB=~pNE!FY}Ae}lWoP@Dq#)pVP?NJ=LT|6)$fqhn=>x3|u>#DkVEVv}PNJe9oU#sxy?7)Etlck1fM5$@@Xs~_@*Q1*0LR)V_pL}0n^W*xWpMWRnmB1m;`%Oc))({4fcs;!E3<E+>GkN5Zu6I^Pl1B<Zw<~Q5CRb8$nk`gHkkwl%W1O$HX1UdMkRYpORCrS$(Ec$cN_O>7rEq4K`%u7Aw~7oSPwV*TxaKnk5ZyE6uY+uToe-lZ2Jr6%HWFzR)?T3WXeh&fu^Od9RyqA+!WGT5!d3uQT4iLK4W<VL*%a9q|7j+U<vw9j#;(SH%EgZgL*q^mm3OrsK!_pKxF&;Gy1-0JSJ}GcxaodPVlSkfMMp}k2XW+kt=`JW*Qjla(b(~1`ja&K8R1sKaJw9%7^K?7X!;-SWO6^h{)uH08N_8{sdedKCD;gpM`S^}$&ZOBZ9v*3yhAv(8E9HJHG9?>s(F0}8)|U4mjE$aN7Z&nYqc}XByYAWub#S~xQtl(Jv3DF0l5tCK!Q$~U&k9Z9&%v3t4Y~;=^U9olPX<|F6bpdt+u|Q4#esL^a`Ft>yMP;I^spYVke$ED)sNh(3cY%u}{ahD}NDv6i(V47rm0lV%y-Zjf*0`YbzXB4C4|Qe@0=Z8)s>!(DeDx0t~5=B4yOidjsMe?*Rd6se7M<8xvWWV!ZtG4#1t11j3V6N~`igQsz$h5O@6}2Gd{zyXhC!cP@TXpi%LAP?q_aZagWJg3573p_^{*os=W2a<u^t1OaKYLMX8nyLC+9xvY?MK(n}|9%ft{@?)y*2xEwXBm|Z8%vtbcZRM8)Iyc%1FP7#h8I-m+shAB0$s0kGsBjE;+@2Ce)EqPe7s&}4Rq#5?!wT+%@F0KmSt=<In;K<v5LxXABh3lzh!8wGZcx*Jt1y*`906I)5883=z*rsz;CK6(10tv>=)($cfzNbY6g@;Jf~@DCxyO@09Xb6H!NhMO>yhM5_mU?bWDM--5Qm$6$@z3?No;n9Vb3@*oB(X0P_G*f)Owf9;S23HyKB5|e^L;w&@bbrEXX#oQPqMONlcj3KHYlN4;c_Y0>~Buj#cAHwpW|~x|vPi9*Vb~U9(Eu1QDVY&9)S|JUsM~xUZJQH}G%r|4+!}U`{0V%@s27c4atz^6g;Hr(Yn`wVuW=MYEr#Ah=81HKF~q{iwz~kZi@sCq+W~D*}N26mY4|4{}6?({4#Juv2>;p4AD)4?y5J5xGcFwCBIJI^~8CY4O8kfZ}7kTw2Ax5BuVVD5kqR)F?uDr{jRyXPsMcxm|A2-R{iwwo^oeq;zG4tbv#P^c#VoD9%5iEaViNeLnMUj?{UBnRq~3D<|+y-;8-?tYo#Iklldc98~9Je;IlgM7@^I(gV<A@PC-l@?3?L`Q@=*i}yXC`F|K!#Y^>7ThlLSF<R}!5-=`Sg>ZJAkXX9A8xA~gBX8}4XY}vNf*}lKw&k!7uBiycO=)fwJ7dpu7a?e*`o`f9mYhF;2>A6gX*U7~jVy0RmP_q-VJWiS+n}@lV-}T4W<;a?Q?oy?aaB@*#3?C_3x%Z0-2#9w9!rK--N4LWMR{*k^2g2rtcF8~Hk4Ley~Ry&^^YMke11DQ`M3i5q4&$kq;&c&6IKY#nr#Yzyd117bH6{}%Y;<Pw)?sAVjV{?Jzg3dVPA*jXst}=)^H*W`DN2Hv`V!s{_?t$O8R^z=ueB{0Xnht?Wl6~sD(tSaunkXnngbqx^qBI!Cdy~V0X<cM*&lgsR53Vq8+zjFNNwv@7@_?JUY+S0WFx?RkM1IGLsl{1LeYK^9-#{9p=yfLgN>3MpWMIcr!UXY&B7V3h=z$dB)D23fHAwQBF)t)FfVUuKA#2`2qpb>`x+h^>o@F#wiGt>Ts>lUJr#a%9PG%CfK5a3~_N74W+1WGPgqcpq!8Vdpu2)T#8SZ*+b!qz9xxSCR-bjnr5ih-IW{&THj76ORANH!H3p>gcG?4sLGw#?*iMD;F|=@e?Q8_1X3w&d_{4?)nsIz0Rg=5-5;e}c@kzMYzz@Y=n;0ghZMw57ru?SD%{_`5Wesyu9{%sO7ZB^XxgDZjPC0=791i{TiYzJz&&<Q7-;@}bewlPeAaoOhQ6>W6PVfstADe%BF(kh*=~p@D7gvT%@SX3D!E<fsZ^O5bcP%ZF^`mz1qa%qtaU$Yoc;9HU8!AaeC%g}3>)mXF~D_$pwUq12u2EGXSn^z5Oh$ecFKVI0^wBs)GpV^z{n}MPrQjmf+hX~X*<<%-Pz)N1aDD%L9jg-s~w|px3?xWpa2^!?Qep{n&;a7T8MN)T&(Qf{!-cohP=t=P_E3;;OF)5SFueo_2|)U3Nm#)kTUA2QG$VjbP_O0Y&lM_)!0O0$YXG<I0wyvAzc91Mm<f{0UR5r`VGLwzrH!$;wXbU%7VMd!f+V1QW)RZb*JCuU$B}{)+h@gm!A3u3?C-Mu3$|?+94i@!=Bn_wHijyKMn`D`6m-$UEj$Up|L3>+cnTGWvSoI(>H%KY>KZ1<F<@IS5L)+qNgt4v0JkDaxq!LeDvJ4qsQ3~xZ^9Bc`edZ3#E!MqKrG2?wns4FQ%&$)s(ED5}DhMHI}CcD}OyRmQ<~^zccXZ7m<Do!D^qu3rzIytqE!q^lbrlFA&@@bA+$m5McUH(JD<EK=-%~3W8k@lvLwp(d@0}{G?ze5(gWXy3UlihV~j^Ucuu0vu4wdtm&!7z~Sydp-tu_rCsd&@mW&4ap{Ich>_<?ze?`wr>6`|tZ{JljO*T#?h#F@Sa0&QwBu5HWw2$#e7fO|lJ~a}<|gPyvc6&};(`AiELbA#w7ef-`+%jIm%O;cwB~fNx9k=~NVkd&|1Ef|GalI|ofl*Xs~1!)Pan&myQy!Cg}a=zP^g>&X(k%_W;uzRJ@87e5CduO9UYIgw5<Q0Q(t@F99=3eUM9FpRMZnAN%CJ2|FS<!WFZ3Cxss1Ia#`l&Wvg_>414pC63uXIv*Wo1Q)v~BFhV0Acc8UxJagY~aEZ@9PII%+zN5n7wozO~TowLC|L4(!&+%f0$N>&^&%admoIJNtVdGjNb9|Y!>mLEYsf_oq6obuhfesN*eGs^y;<|cl3gN6~7hdty=y0u&CtIBnP8mA(+c7sz@$P`STCg;whZ6Wt3X~2l8Y44j+DW1xQ|K#-O{fs#xjL7afdYWiV%01+`B}D-3*X-(V7+~X!OoFD`qD7r%97m`s>hbmHtWf)qsl!wL_=$dmo!f;0{u~q|BaNPUxzc<{^qo-r(!!h`&;{%afQkJ6gMM*8w@6Fr63q7<#7Iqbfqv-LgLw%!!r8QqvYfyYCBNG4fr(^Lc!+$_^c_dRY`awuS?wo<Nft_4!z=rw%m#2gcdPk*&t>{p}WS;a!@-$l1k<?H}}v6xoqNDvs#Pus-jbJ<_#_3X4@!4Ab#MK0%0j)=5nOQrQRsl6Ti1p7ZaBYNl1AJaa>1lLIVa-Ofz?Aw^WY<$^S@y0!$Oa386bPAt(&xe^mUC48IZZhPLg;uM)<q1@%D<?kTv3Ee^6e9;l5LhSmUM*#is)+9h|m11CAqb_!HkVu;CKmYs}205fE;c&`Q+fbwh_TQtT4dA+rNR@09we?A<Y8?BLP5YS7fNUdba1j77a@%GcJ*sd(&gjB5M!xb|wf9DA@FxgzQUI4UDvbRA1Y>JpBe6f}Y5sQsNB7{KENX!<qH7>7Qe%`dqgn%`T39G$E{->{SA2ndwQn17HVzN6craa&d`#OU95)_7eT8JCi?e-yXh_UV*9Q7Cq<}s0x*pPs*%RLBO$j4*vvfY}5+S-EOpP?I7mpIv3Si^$R$`wUN3>+c&7^SReLXvgPm~u~>R3)|n6PL?uBrvHf-;;Z7ydhFB8LIQV6*Vn+FIn(5a2L4*D}3yzdIKGaA15{ak=gk<>LAJ-=Ko0ODs=>Du}=!afl-J%#PhZ=hIF`^2rb;gfr%_|D&5IW;dit%VXORVx;Hml_h>~fWU<NiwU}Hr4XC_9kjb;G8d@zoEkqUGj58!A$UU+}=+O{SL%*=wEHUo#y3rrpct!^84m!pqH|lu-P<tAdRi4lS_qHd3s$KSfrG&A__Shx7ea{-`+{F^IftCn^$%zZ3c6?{S_RO(Il+31bC_-1WOJ~{+GnnWvPoV;$KGR`I8q4L-3t~=OSfPwm0FV)lJmZevC2iB-;{wiPsp{}iE9S)F0S3r@-cq@gt`T9&wdyQGZf(}9CA43HGz*07XLb5Z^lRPbjEttWXzqvhR+e}fPtQ5`i>=Nf4P~;OM8Of%o`74MEbIBN-p__O{!axIEI79~W(;c6^;1LRb+YWBxZeV2fThd_QM261p0*$!=(~&HN{x{*D!a)R3qMq07y%AyVTo!F9NdBe$jj`4bk!<#C^b2B?tjCr(4;)r#mRlYcoIOb4zE%CIT2<2#Dm%t6$N59`9~zr<m8$uiGuY|%Dc-(t5w^KJZd*#C+VqeYGB;gAQHqiSVc*utQKEy-+?Tx$_z;!6)BCDP12Um1;v3JzGWeRG4?L#o5Q6stLW9Cm))shuu@~C&)N-C>=pF$$Ekv+QHUKawlf8kp=1NNsk954EC<VCnudXcJH^(7V+hEGIih3ETnKSAo(FY0=-Hu)0ZY`IkyYbe2M+r?anof@S@c5|D@?v9vBiT?x*_*^Y(P4?6oa_kumpZE@IO!&0MfR(BNT+0BF~q#AF$dL#4f?)iZzLIZPwKCqfLNEh{n-~{!??8Wi@VM7=+o?tPQiaZ9V67R8T5yFWuzeD@eON%kKO!jyjs&nJVQaSqq%ivzX^&+}HbC;`XBI(yq)}QC)&6nUa(<kC(###vwpPVqD9u^J@sxa&nl&tNH+o)?Nt3bxb+AnxOh>fSxAlKI<_Ny4kR!C542-Kc7{hktl>r=&epDfWJSJb(U0C8!G6vTG6KF7hh8S*48$E6P%GhW(p;=r<$UK9F=#Agw`7zp;q)9ZKmYo-nW5Z?dRhK3%-D8fr;NkRFj<cQF`jl_$aLS*5QFcNWHocBeBXce=JNxXp$GY@$>;2N`L;a<ty`xdq7^L-a?uD46=b}f7zwpj37qmW%b2F_njZwg7s9i2XDK?$ise^%Mugxa&?k*Uy><O^FaqG?>f%gua3X0F({y=yQumVfcs6;IF)@R!4TnI1JC({7%(jy#U*>Iq@>|VgfQ<mLWq;mw?wy1CzI%YU7@Nc@GXYZwIFNa9s+c|%x5~mD%p-JE>2Kji%&P5b8=6c?U^I+btCj!bv)uEOD`I+hAqE*Z)Rn(pL+;1@d!=hbRy%%F&(VJ6l`SkyPT6$ez~pzz>YbP-A}-&9Ykk-0Zb<LRA);#H|D)^&#>t00G>*+Xmb7-P-u^lf`3%={z{>NH=bWL_XY7mobGS&)6R;se9ou)rqhv6WnC;Y&Cl`YnA<uCF+)IyB?Z10T+pKv3zTuf3bFPNIhL~r_!VNC&cR&+E6Ujqi&`+K=*UBT567rQ1+2I13FJ~pLuOXOQnPWbd1x;el@Cisg!_?3#m#QdvXQBPr6Mf(tpN!AV`VIWU&iUfgUSi(G>tYqfHdrg6a#+2m-UCe1p;8I0@OY+HM(b1Uc&O4brHjp6~~q%AhEr&l*ndab4;}i0ej1Hlm~k*@pvYnHoOMWypw0ejNNg5z$?pZQy{PWVWvn8xOzZlxGpnb^(%zXnGjSuCLPy<h7T+-uA9)P07_QRjIHyC4kj3UWll6oC6K!mC*$u=0**1I8ehey;zI|v*p?Vo1$_^;0c|MuuoUqS`&fI&<q`X21>pkhqdqsP$K30nXnGU%*Ub*Z@ni^S*n^x^%{|yh^U~_Q9$lT#jD}>%h>n`RtaPfYJLvZ{vk$rL=$4@rEb&YzWer(JZ|^_D1l}hQMwbG9<adrmWY><&#|_@3$xu)71Vm;UtBBZYASBzK&K74<g2ZDUP{qwXsPQJSpmE_Uw|Mlw_NO{jq^h9ZXA^_QqwxLk*Rwe8+p2hA4#klbL_(Y<#FoY!N<cdtbve-j*PWkB@LbY?UR;tdoLcl2o34}&E<2(!#s~Jg+m_GR%yV|6^xDen;=Mg{hYwS-T-|@x)cWF1{^NdX>T6vvjkJng1~!0TE93fD4i{Ze@;G1_$=}D!!bhjnREJTRR+*I&PntK*yAE7|Rkha&K0xzjGyx#GpI`|?$1wxT8efxh=kpgRzIwd{{S7SxhN1c}t<Kh!#EpSVk%}$D!6cf8HfRqcOGQk7;r8tD#f+b{6Sze*1M0u#KNDIYwNd1RmwRh$$UtNfU{6-30(aErC}~MHYoP2Fb@uDe7Hck0P-xUruM&u}ST^NDQxgfF4MSmeZ%-4dfHRM_fWxN~T1_9K#0o<I4bAu)Oste&UyN61T&a+>%$#Uqf`})pSgM&54oBGF(~}!Ajr6~~Ef4mzQ>=;V(s$vmeGOO%2jhgKowyh?Zck#aV2+L_rW&7upSV2~hLxe3)Q%-~AWPh&y*RbDA8v4Kf%2A_I&?TA`(nlA76K!?7f<FTB7(qGPt1z_i@6`rCyThWVhb7>R#etMQ=Ol%Q(J95cIm<U5Z-4pOn?4o@_YApi``a^($~qws>tWy{;Yp4e>TB*oKfln8ZZ(YZ%5q3yb)-^wV%&2u+BSItNK5t+sYMz;8nwXG2wK`(O>`9v=|g%u3*QRWt`q4W~kAV2AR)E0Y#??7X@;L)VGK=7o9S9{bo3PnI0S)VvWbfSLo#GNbC{-lae2v?>?+q9kqGbx3V_=Cd=;o?ug``&UN+(f>Lx*Jt1QU$<2~STF4R4D@O4q-rZocsBLFh#atX)w`Fp|!*Sx6)57nRsnog`T-UxESPbn6NgomqE=y769;gWsU5ZB1C6^Ye3!n6mB)qx?vPE9SAE3qnox)kIE+~Krn`v2CQMz4W32ALo>ZNl|Tqi6MuElk$Pw99vVht&=1G;0A`ngg0CGZplmUo?uWtkCE6z3fJ1cc}ZOQxF`X4iCJ0NRXiAH7{v9h#!N{ikE;pKU`lw{5tEYilZ{8@f~OFEXJ_ShX20rX*+rEYK_n=Up|B4IVBcoj(iBC(WDpCk89spqRs;+IdZC7nVXe1h`;cmUG!UTwEs8Dy+WD-ftn?7J=#!f~aCeHi}iFT0;t5Ms^pOs>)zCN1b@F)eVC^MBuxTO5Hdo00|!dR7nSLUBO~iGf-_BbL)>kF9JGyJWO2#l8nA!Jvcyqk&H81dqY!ZXe1Vs?L}cOfRIz3%-fq2i<qbw0(s`_cu3=tgrQuCc;N)>d@FnLC8C1Bwu36?NFd6A4&p3D%y#&vZ{9TDMBH8Q9bTFe_J5R+5|jlaNrCHz<*`wZd}{*3VnY~Ha)xDamk8#JrYiIKKz9I`<Blr0w0ncpU3=LI*IjXd!NTKT)25a{){;WPmzC&zBGC^p=!5IAL_OX_NaaEDK^Sv_GBSQs4x#g0zP@w1`g4_xl8w%Dx1qM|1KmsO9z%&DE2-@yK3SA5iwYkS35TqgE6%<(f*7ISKTzjm<D>z*38LFq;T{tlXsw2TQQJ)K<y~74bdMnz?b#*YI;79St8T9m6&U|7mQ4w#y2mLyiJ;!|wpoBy)CNEGiJxVQjc!CrzxoF+2OR50lxFB>a$R=@(0$~41Bbszp>@B0)$kVm!AU$q9j?#6vp#*#b@lx$%QWEf(Vr<z-8Wn;qxnz)&dRAV!Dffq!9CHsjrZ?8ZHd~7tW!635XVQV$0?sNg*icBeOMy;$tQUS(FHF;XHN5k9y7=+LDH+h&RuXx%{;;`g-v~4{&U<~2dDe=mMgJ$_EET^_fO;h+g;z?PI_TQx~h)U0)p(<PaF`zuE=6FJYP4F!sH3d1U1$0J`p!6HJpMW&ww7cYJ+nKP8P{+4fFPq0u?|d>`uHkz}6_$0K5d^%<eNY!Vuo2cq@_L1v@1FP`iY0I%QWB=~x<$#fP!2%LA5W2FS7;Wvu0+#LK^8f89~b<Om6s<i%vD(HIz46)<$w8j$Y&vk0Rm5e6*8P#7Ai!J%u~pXi}nJ0f;h+Q!BG+=gBRb&$hT0V0?UYRh6g`klt=Hykg@$5^G~d6$wiJWc2UliXvF;e$+{)_BbaL1pwPp|p^JTiItxRw2Ny$3xEwKd>hDg<#a~YF3NqXr_SASJts(3W|c;2V&{I<`gkYq`3gr+wBsll$4NO)0z0gTyeJFDnHJG_Uq}Ox!XM(btqPMtkju^!>{WXGLs)Guq?>Fa;)E~2GK=LyZbcz?dEOgsVzmFsiHCw<P2GG1Hbr{L7F5tIxup7(I8DSoF^2tJ4RNec$@(eIdU*Iay7b*F`2>2fKL}(a9qU3?VgYy%yU^!vKHC&l|YKEq2gMxA4!(TrjIghf0!&NA@QO7D^8a-7}G6q&pXE)l@2!`yB1{S1>ppU;vuiC$a76P%~)hjj!$x&c;y*(1mvq?CSQF>G%4xhC^}%&De@SsBYBuDuh@V&f3%neOT^Q?OEyAaG6%sq?9J2c5u&W`b9^jLlaG$R@2Z539mr9AFcYdZ>w~UhPR=AefsS^DT+A95Im!&x&z?zN+pj9idp8Mo78}m~LW~<e3Oa$OAQ?-RYDq93HL`Y>phg+K>!H9}|4Z<^yiJkt3QAkSdOhf)Zm|?DB0jNDdb0ekpY~67Xv&U-MQ>QFnHOfYD2!kKlM=VZ<{jt4ke0;A#cREK>Q&hb0<SBe58I@mwgtFF@*^ytiyHn5K+6m5BLV+K)a)i2s*7z})YcQwYpMd-V`~MxvD6dgD=%~1eKOb3&j?&tW={Z;O0_d`7u;{~l=gB@>ApTq7)k@Yd*)UnJTZ^s3j7H*Y6YyB5D_+Fo&nAfH7I0MoKHZ)8Z>w(j|v(Eg4zc;N}k{+rYBhJQk2X{xkRr;99ngiY5g$ezp-Q*G4s{dBGsh;A@;isoEX{#PvU<N{zcO7Mq5_lP1d*YU3=C~Kf{VPRHwqWHg^4^JikU?5O|^nf3};H!e%GeAtF@tZ%!ull?2c(El)E3FSym)eL6u%mFB1583oX%OSm3xqg#WCnP(r0*@XW?nqp39)H{a_BwOVM=aZP{24SBR5V|qq7h`;OBrxd9D-?K%!b<y7gD%`SKRQJ0Z*n&)#EccrXSmf0V$OJtW~&SwJJHO<^o((*6BDnpo*nK6kydDX>8j>(GyHNaISqwJRAccV28i;@6a7(m9qsnO8z(Um(WS|fCy%ZXNRaO50nG<9*F4^n^_W5;Q#A5r4_4r`Lr<FS65QV<SZd*EInGODhaGq^#uthcw*j$@RzFC}E{5Q_%V7QADFBAx2Sy!0N6Bs>HNlCwA|~%1rlMj4!%jtwYW~8kFt5M@tA;xDMpU!2RB@h}4l>X$uQZl*9+Hvjp}L6nM0C8Dfx3c2n)?nkWuy+u=sA!)pv(D!vx4(cVD{HmGK`mVCv$vAA&<QH*=8mf1(+n8xxgo1=29uq=nS<Nd<mcQG)RKHg(@_+maFP)$kOZITrmxrpK<$grlrxmV%cK3di>l%NKEjf`tziPIh^JrU;(k*qs=-~3YZad3~BFe0jFecXDum>GsS^~4=T@0Fe^6&=Bg<$T-ts7#>qPXpnba>7-sgP?~f+~?WZ0)4_tTyC}7IZr(mtOQRab3d@i;%gjQsbmZw}>9~9uFF)uKtpNWB|V#pe(wv&c@mq)WfSqy#(jk@28ETTcdoS|tW`~4<-H?oPQF5-b#!pHc+fjB%e1CMM_<7SV&;g&#;rOdHMi*}sj$!DW%e0w)xobba19~ssZnl$NX)BGVv{kw5IrojBq)z4)NQN>VuSdF0Ob<_}oZPc#9AyFHp$`okDKSdlQfX=x|;##!w%+d(BOr(C1CjRG(z5aY7MepqTuhNSlFNBQv4unC4PgQ#;k^96&ZDzf5L|0*pOZJHz+I5!4P1!gmYJ@`Y=Op_Si!=!oF!db2Q*O<dmT$_i_N5S&M{iKDr6P4Nvg{DtKs82uL4TpjA~0#=xO?f~_cA5xtNga4K3oF+;bt8KE^?f>%Tt<0Y5x(QOvLtBSkik^mF+=R6_OlnrEL!dTg~iYCp+4t)F2xmB6<oc<WUj=;4n6rKf^9f?gCXJ#}jMYHSKzz0f-rWc?5`FDUt!GI8x8|BDM=_cw4DDj3CKPvC)EPDfnY|ezzB$4d8G-wR?A$*7Hi>LNetk6WV-e4xjM^m$O3j?`wd%8!*S-wMH}i7W)#aE0@necOZ9cM*QhFfSxt+{u?iVxwyI9*#B&H?!{oZr~jq<ZH^y?OX<3|5xvD%ZEZZ9KGoi_Eq%O~x?(P^rs~RRMmJnD<6UZOxE#J6RgtfZ_aoGboV3JG4(hlAA!cd;8DH?1da->dgg<~YQXu9xI6E|;P?8Oe>P|fn2_q5b$GYN?^b6Riu4n+_Pbj{N8~9@h>RJ`9B=P+K)XwR!<dpx#3DFts=R#lh4%M7kZ7u8N?k}HK+_8k}&jI8QkrS4*xZpliKwY&d{}!JT<+&`l^Q~}*2gYc=r+?B4kUd}fsVX2Hq!F1YOcD(q;wA9=Ln4CnWcY_Rouou7ze#Qx_G1RGE>JSwgZbr!c{ZgD$wZ%XRoPM2%Y=lqMDAn_?$oa^7Q3?)qm@bPua}0gd$oo|-$6p_6yX|G=%;#Um~uf^F6*er17P(R<~lGT>TOY4$r8?mp%yRl(G|yHhgO~9t=4P*8Q84jP2rsV_4nl~qGD+}ew>aIM+m?IfrFeK>2WzU2zn9jDpDl8V4q7YKc=$-alYGZMBoe#ytT!mR)cqbk%0%|B{rKjAXy5G^oaRl{Z{6?FkKuPZM<>iO57XqRyju8OHEFL%gOlns^U!Lxrakl1sZ+~9B|_XU}~y2^apaqWef?C>E<Qx*u^^E_y^O*1XqQ2o2m+r-3sz9F*{>%Zv~`5KyX&TA4Kmz^l?Hp2?D??2Et7g3*dZL=?yBT>JZ~{?KVysDuPoRy?LvG5`VVgu$k@Y+{}IEGwR2NbiAE1C&iPZ<9aA(yNqGPb%99^ISs^O>Ugu~XO9DcOy)=h9P5$uJY&iZn_k$swxlKa-t+!-*QasR;-As*pD4VEvW6DN4E#GLR&?F!*aO5`BoL_7VIgb)m3gG+ye8gNUKmd)3t7lC=2ocI!3IZZJE>H%K<D88eiqmYBU4Y<j5zjGH7(fJM14+N);OO5sH-#{iw6})C=M!752>nYlG@`P9M84+V;FrhEX$0?u$E9pMM=33RNGZFr=~#iuC33Ocsq<#P5N90Q#2R~thk{uC8za7wWp+<h%n2JbGQu3QBA?_yttpjxv$-gJ<y@;S~K)9hE@hrw9LebZ_6v@#lzxb9|N5l7IF0niTB!j92$b*z{NiNqn)7sf0VZnhYrS7>LqN1HO2>Q%B6*P_>3Ea6o=K-Y%b=2Lh-D+-7?=Qjm}LQz6T6<ZYOu-`)`77rmkYS5Q^{(;io&VE^R3lH31f!z~X@{BwP7RUBKc}ce5BgN!QEuIFm5i@Y8UdDZOdXEI-2;EqM-}n_B*U!e`rgZm(lXsHwxuucX>+M(jM%TdXEvoXKYo4UnC^YUwdAO>73K!40R@ek%|ST#uCLG=#rH$y5`Y3{`p(kbErKD$;sw0wSDW{D(I&-GY4<1d)p6;Kt>OpN^p>6hP6UL#zro*nZ&Xrw#yq9{1T$K=UoNHbstSv+li;T>vHk9V&BSESy_Vs;G^ML)(J7YeQkwbBl&sa%X^!{A~HDU$D|<e+;-lE9kXg5H2GBE2nK5Ygb}5z04@2OdVC3!A{(mNN_e+al<MnlA$VmJ)ICABB8I6O(GFG`{kTjU{VzM>^XQrl56Y+Q4pFK55zD|9}ZZQj6rP4TW(h6*x95ap*Tv*kZRBo9Ol?SRM2rxBtkd?Rh57LroTN3E<5yQw)#Uw&rz#O=kuqF>AP{d3Ib!<9I&u3B`M&jYXEGv_ApF{mhxw+{rMim{-;@&P&1w4y+u3MAE%{7Tj()1jf;)$AkC~L^J1pqb<#Gl?Sl09gcM3)BA4)>t!m*^=spG+B<ZSFfCyfEU`+D-UPhXTI9&{05OOgC$K%{B%@Q_KJ>M)Lpl1Aks^M1DvKR#K(%eNS*fpgWS(7@vug-w@b8YKCz%T=%LAwN_13L2sbs=U&E(=3nS}CKw_Ry-{m>FrvdUAdLg#rwNmsx1Vtp#L}09hGY6kb6cWOjvH>2dU|>XP=$?!YA*=4THwIBE{?xao$72!__{(4A01w-70}V1xu5>NA}bZHr$*Nw{6+*HwGoC=c})WCDq*u*<L0Jt!ibb%<#@<q``C&&b_<juD-(*lFiCNq@7K=DwwwRnf9*$A=X5p)^jhZty4P%}45ky5m`RA2J=+*?fpfpF4Da{ygvW9!X6UcM@>RVfquD5b?P-AiNO5a{}>((yG2uIkh*-lc8nl#W@Q_Y%c5LMmrE?s8=|R(2U<G+dyb0h#oge(u|!E-riQkT%?j<4a&UM@6?n{R>uegL|}y=PM>}`GEveH%38kKox&AsR9wK8kT`lJQ77p<+nTCvD=<}y$eC5d64n6?k%#JmVpef`a4>FnRpiUo94D&8STZRD!NRsYB3QHUE5YDd`OQqU*@)SUZQ{lmIGiwU%7J`!;s~VxT4HnFXl9(QGeR&Q#k(j31A~w+bj=47OM9>?dY>G$hLEqHCHAkM`wxDOf>2!i^0e9`XoWuoDRxmO(X8;CXR`@!VpvVmnZ!2gxghEB0b?FHi}8KD$gH7Ff&z|`Sk2#fK5laN!uO9mwFI4^h`&YOFtR_rtKK*mSFXCE=&-lM<T@^!R>m5UNVIO_GOMWo4S~DH#t<zx0si$OJiJ&hKI{aL$iH{lsbZY9znM#LchfGsDPdOvJ=oAt!>UK80J&*MIqjPeFG|^REJa>0CdW{%ZHb|j^8<k2#g??8(0}UaA!!+~vaHHcni>;g$TME*<^VOaMQ*CPzh;9ryA|qAzyb10-8N2-Agf*eAGJ&YUX!q=@y7F&i9I#{2kUGTN{;R01cePpYvjMbeHc1u1CK0Frb?3%7A_Ij-Uvq5TN)!V4$+zwU-D|d3alWH2KG{~7S`zW2;l$m-lfCJ%YJ5{OOTKf-c}E9-5gyICAs)Uo5xV{lX-E^z~r}97y|}+I;F_f@hOLqCPXXqb-5Uef8JNAyf3llJSgY!rXFD?6vb*g%%5z#^zXf_+1YpEX9=9oQ;yRQBt9<yEndK3D(7$)JlrLtVMXw8ugU3fs7bF&qFS8QY%L^PNuc*Um_1mW?H`TCou0Z@?6t3XRBYBLW4F3tJ<>aol9D<^sIE}KeR$xMiX`|Bi_*4(F%k2{5wd*0(8gIhey%SHtRM`80L<DOM8IlJ$qLrxr@tdA`m(DD!LrmRX05Vxbn8c|b7N^_fruMnpl-l4_eg3FV1}~+H%h6=z-rLwNyZ<^Ak++e6W<oFRLJ0Q_DP;wE*~fQ5P}0hIYmIA%|@wUerVzBNI6QmZ%<*d<Z78RJeeJ7o6RHxg!Arsd(s$`4^+(YfKX?jv_kv<6#6s8Ol_1VF)TzORh6_EQJTP5o4F}jlsNI|pDtF6?@YzKNg_7P59j}eKQPLjq2I#-YrP)uxJVyDv3CKg$>j(H7fuX<)Mf7JA4jBX-K)J4`v3w(*g&*YW0jG-Fv7T9bUJ^9r4Z_%>gsJv0V;oJbApE<?9i*<6f_(RO1=4mwIsne*qkbiVM+H<-lG!JoRo?d`w#{aW{jW)PvPtx4@R32{2_B$bV%2A^LZ9x2ykb7%;nSvcT_=@E-{lYdj16nq^^B%Obyn!Ju2gS*U-XklrnIn5%9v<<<h*{*5VuDJ3To~%EewOY^}B)G61ITp5z!_p^h%)KTpnx!YX%vyH%M=u%ZJw6d{sD0rmXetHWs3h^nw#bUREN&rHrPS-d)YTs*<?dZ_%^_`8zi0ur<3%_AB@XqLF@ytDOaB@OInuM@jAkX55cL1?!?(7)>nc4mB`B=2iEZ0UM5x9o#oj&a|UUfmNZ4b`Va(IbJzmI&5xJ~Qb-_+A!|UMiC9v@6k${>jNu)CXqIzi2e`z=GM0{~U>%gwvjo19hCd+54GN@tig9E)v|#Ira3fuzW8~a&T=jKCgxHCd|C5+{M2#MF;_;(ide0s#pb<9^wTGSrdPC1Zt|s^StZnM7pSCIkS<wHv=+*!zM4$h|GyIq@NV-@`@op8ygK=V43gz`us1w)RKi(7-ubnxHlTf?&Jv@mPrR144c@dmTbXpg1&YAPR_f_azV5Z1g_|aVxC58kK5HoOJGE#Sqdx^pFACd=~(sc&%4tL_OH@&^lUO>AbI~=K*lW7d8uh`pb%vJg{3!%X}VoqV`NG~EZ)ao_6bM;xBC7A7e?G4jQL^uUJQ0I_+!?2Q4e1fhHH$9n!X9MP*Mee(3uG~`}|bEI&5V&Dln<gbkj4bFCja!54^$?UsCiUItdT{pyN88e_#j>Wc~G~q;5+mdKA^}zNQyB@=f?{vVY>JdBAOe0SjH{8PmkQAHSA>1ZC!!;;|@?MnHQh_KcTP?1C)fxP&e%j+qwv8;p+$(8z3{`cdfyU1}tD*Rt--H@Fr73SDekatyH@)WvA>N^KapX*4*uISbHr@z7ebaP$s4c9v8qQ{dh(#MEjCzp3e4XQ}9Wqs!`6?0a=Vfvv%0UnNgH0i8U&b!*VqW*Y*)N8hTf%f0iiZ7MrCBj__eon028F^58dsnWG(kn~E0-VzhBk2I3~E#e2jk^^E+e<bjdbxnl{ZzQ5055tIX%o-A;C`V&UVNaMc9T(P=5{2!28Ht|mTJ=4A1!^mjacSOE1vPtD<e~5R0GMEB>6Ryc<q8JyG{mk^QIUcIel-iQ%Y?0ZX)J_A>l?mv$;lqJcotygg`Or+HM4U_wNY464*hL~)sY*H`yB=w+=X-B>J&b5MZwA<^jh`nG;gf2t)4VTs@k1_x^?O{#}&U#2<GP^-6S8v{YDCW2xTw5wjFSIC`X%ZbVHm9g9K<GGjLP#Nb<iZfuBe~7-DAqc|`+;9;0Bz`~R<j<4MG3iZuzcgsDs-D|*q*#Z{q*@T%c$6txr(-L7p5P3%Ca!^wu8jynTIJgvAQndGgo=hg3*{W?~9olS*6Uw?WIguwQ<>t%{!>@2^gB>sX=0xRe9c?-=ygxQzEC?X2g=}w1<a^DMD-hxhgsqh=mO$r^^+qz10=Y}&46=c2roH!o(eVv%?UI*z;co$sJFT&vZ55<;oF2P;~*oTMPr&X)dU+|&~gt_1mu64svuf@S%VWgI!)`Zq!8&G-whT4ajAm)WR*NE@2E@^{1T}%wa)jQRRGKO0=f8D4XhQ%$-kSok5%?li5sRzh;WA;tvD5MzSkV=s4Pnkl<G<r`1oNMh&I(RmD>x>uFh0_xU0UZO|pc-L=>NzbNjuR;WGk6*F0d_9gGeVLcfpoFVLkjE3g};=znM)wOUkdhosoSDUJIWv5ByE>)8S;X-zZrNbaMaph*}gRMDPFHe&fesgY+~mmN8tj2%-0Gl<Cv;LB`e98rTQTBgJ{ibQDl=)ZY}L&im{?*&6pY1v0hB>2~He)aoJ*V|0qWTLuK?`08z@i8%g6J3f8*hUveY$O#{PogdSVW*M+kr15bR_XPJIr)dm;<in^qSQ(;)OcwRGP@U9b&FM)w~orWJuoc(Dg{JFD-51`r8xM=<jJ7Wo{eM&%l6F8sn)F@nWfd5(^#}XQ25`L!NdYtH(9|wp{9g~3jIaLx2>T92p2*D2J=iu_cj>T8X6$%q%Hxx{rO%)YT52v0>CJp8VtYbUiUW~s4I*|__6(~-DV4Y=3pTw5$x*pbai<eTj5@da_suF9UI9~kBMCc$!3{~Yueri|uV+XMY-peC(yblNy>NqYQkQvGX29||5UmEy5Qok?OpJBqZ3n9@wJ;yYhsM@8_ocD5Po0ckzj(qO<S5i?Q!A4fz2T|Rn&640*+Yr<BKMMPgsc1Opt|yj8<YTL+T|28gb5(8$u}Kt>l~ec~3IL;T5`QqsqUkgm^j0v}hKtgJbceI<H*k$175Vr$D}MK>i0}LMELL0XtLX^wG1ruPKq4fQyi}k*$CZ+!3>Z1Y19Le{OlU9F3<FDEJ9%=PggQMr7ox@aH5EDXT|I6sq8$L9hG)fF$K;{|2Bw?t>%@zJe56qH*G#9<1QBctDffg@^R&bgLQ0ePa$r$zttLk`iR%UDyrXJx{$HS;Wl^9Bl2RpI%V&Ri4;r!p6Idj^t{|Z{ZTh5#j~o^as1tn_YXFqpqzLyrg#-`Gt3@>)T9q{^vKHpKa2xnPpt0}pw|flHzit~?-9nn$HeucrY}==Xx6etkxmoJA3KnT)(FO=&oGAIDh8g!RdOHtNQ4^L?*Dg*Mn)c12oP0pUn)zLa(R0zB8NT8f!Cm!@ZiZBBb%nx^tiL{?il&-LU2tfn!&uQ~wM2I@iref)Vys*oGu!YM4hF0#0tHD7dkY>jiXFHVT~UwrB((59#z6t&^5NlRCvauFn6`cu3n$csKCjp89>J3H*}D-RNFq<M_Kz3P(7j?P!Q<iQt=qh=OYJP63E$dO*u<TxO+ehE%QB8>@@j{V9y`8LwvAWPy1J4u<RPI^4cMJ7G}~6z(iTMIn&V{(ap|SE$1DjUe3E4M*EDGFw?fZts<Dp5P$NGX`kWckeTi6jRF8*DvXVwRi~Q-->!*ZGC-+MxO6bOyOr0jWUb0zOr3vV{$E%NY--S)oqek&@z@vZH4ol8RsdAdT^n^$12z}>MFXc~pBo((s^z>hLj9Qdy_A0LQ%Cu)dH)Uve1FMW{P7TwXt8rtZXW8Wu&K?_rGQY`v{mBo&SnOryG?rY8OxxrjLFFu7>}WE@3!r;%(TQ(A6K+)T+xqKwDw~uWP8J1oqd!3JXL?w!)PMNf|IYeE%}K{s@~3(n7(=d_NYaXw+gL(-pP=@h0qaI-OayF5h76JXF}b^iO_1a;>R8!-!}xw_@@tdk^>Q>Q*I@w4YG`g{2ps_M0RN+ZP>V_o3@q9@v!}-gy*~p`{a8|I7hp+~=`O6dCv_Mj=yY$`pds`wz9WOpqO1r&gPlW&#-TXwWBtRKr4q~Q+pLR}Ak#0gePF*&s4X6*?ja6$%01S+p{r@YVgYa~WHY!Ni*vgjERxm-u}YwsRBO%Z#zCC}4w>2psrcm37uGbwWhaiYa<)4F;nn>epkp{Xa-pLw4vf3b)0z^UBpahj%Ep{b%=<c{#o2H%>wD;qgM{n6aM|8p0f~diF2d{~yJ6veu1vQWW`TZ-=V9gJD`61v^RSy%`MquVk&l|mdMkiL3$mP_;xZ-`)Z3_~OG}Z-P0Yie&aKj3iN>M-1<aT0)ajmh_8;ywammuylf(z)qBa~cz8AeJRWbI93C$sg<Dawl%o#5x*~FE~kXN(ggB4;Sb7au8XLggfn)Q?0qV@0QaY*vLQT&Fg5FarY_A<dFT@Opz6f<|>GXnJIZ1#nati!K0NV+yOGkkJ+j5Bd&Re5Xvw!M*~zSNX+1fs|2YaFlCFyqC5NJ!;8?nJ9Rw}%&Ju8S?!)?|5<5X#(o8e9VxHF52rd+~k7tYw}WSKHw<U7tW2lGzjA@fw=WuC<w`b^%2_xe@>of#ym9izA-rY)1@TBAuRWd#Q~U@b0M0+co?ToocI@eUg<-V*oxderSvx9!Er%m=OWy)$TBa-<b}VP}>X(vc}*lyS9xTOgC*MoO}4=BYpwr45<~wZ#x{wQVA34alCPze7NXNOVns`R5spL_jqrpuElo64S)^}#1Tb!DPGj7bCs6o$srIEn&!}iGPejH*xLfm$s#5LQjGyT6h-U|h+!G@2BND%Yn-b==RZLU>NqFXsqKp5*DSHCUO>&-;BhVJgrc}Oc(-uvKnouvR<<Em3dS2>F3hBME$Ki&iwfSEfx$8$Ynh4svJV+h(^Ot7`<K>)3g%v5jv|+iKb(?0FJz9*m1qje>Bt$&$?=DY3c*w;STi|@3RiR%t)c*rxJ6JH+m;L?;7i)c-z|n!!yn)ziWhB$zXLvd)61k{)yj*ZTp;ypZr&G4pdTiEQN7?pd_wZhiRe?pJq8V1*Y_hRH1de@A6}@*a!}UQ8-4;ZG82>jubMSbDv$egp;6O`FUO+Pu~-U}COFK3o`in(RcN?F`<GMuCdXCG=B=2|9_QSnF&{|vj%E3-_GBTvJqWVYORc@sbA#qAmILv)jh`tkc~s*znl-#D_<*cMoJ#}g*;2mIdT%D%!=ehvpg*Ug1lSAQ&|V@2AJ-WWJ+%8b`QTo`&>TyTrYcjYvG?S5S=MYSAo(5?aK(;5O6)4tFYRR~1{KIMv@Lm+*@4N%o&*(DH<Vx8-OGU}?7ZO?!<+X4q3Tm^$6W}pCjb|z$lhEPfRR;p>c6tT4lVk@)QqwoSWCF~?%2|B^s#lCh#`!7pKb}V7?$jfoR$|S)4h(akzN7TJEI~VaqWGMSX@I}7hLIRUT_*bTnodExxk-@9b1s$_Nzu7OolBh>sqc*jvv$i20H%ViE66L^Qr|@NLs-yV#d;WLVj>4%QIiEGgA#8cr+mR$p#0=A@sQ%#Z7?bJTQyJ>X?w)IefRREu9g;e%F~=YLAXs98E0?!lvF%CcAv|T@kyAtVxA(^INcbsWtXuS@bYr&ZRYwa(ExAJn+tV*_SIwB`Ss3VC5Mt3AJH$;}gF(O9`}cik(Nv7B7(zeKn&bA3P&og4il6gQ`KUi>D%8DjP_tzJ!d)=&ZP^i2DI#GzS%<DqQHp?M1CZ7#PVobNg5yd564GI3zV=>?~st4X-D&O%i-WE&AAMm0wJUbN1ihcSSG!K9~D-i2Hs3*9kp#N0W-$UJQ3bw1m8k5KN88V4^l`3?!TWtShczk843%i)UvzdRq9xOq=V69mIK$=LwGZ=h}78!KFr>-7L0%Ari3yzq|;>=mP7@#iIfETE=*;z>H-;WjR`pB7;ge{IKTM5qebuNflXHG=@D=?^32hO91L+0<K+q7Y1x*PE#ZSD4J~OLfG~hC&nQ|Yz)`1v<FY6UKiNA`-=mP##v}Bg1hrmMD4kX{=HJ14o9i84YOrD+cq7B8CreTnM!^B6?KU_^xSQdgY~>s$=vqh4h>C7S<BrTxem5W6SaF{I8_@F`bZHOO0Cvz*Y^}Ax5rinnP|%U4j2nVWn_x=UE#!gG59{?MQSrkCNMb3?8Sey0*+_{Bl2;#HmZHpt$?X}B_?1??XT;Dlg*`2MX*R^2lJ}@;`kxC+<mLAr@jaKcxJ~Tkxn!(9?(ul?#;5_<(;PQ2v6);>)-`0r&6`*@kf0>{>oQa=^7c>7}vq5R`aE7FGzep9`m9XFXi!4X-(S*H9GKu1{n7QX5g|_>76PGf?O-J_qku7pUpV$IL#XncF0Y%d;cu^Mm*sFcUYo4bAgRLOqH?=^%Zg@S}EGUof;ltm5&-Ta`10f3Y#A(C93l3G*<Q?-3<qbJi5Bu9z^i#rz33qg3er()g<;selZ3~a++rDfOeAE?x%%Vg1UQiE2!%#G(c2w%UP1ZoW3@Fy;<Eh8FP_BU3>r=#`KM)_zwI(3pDzgv$N}RpV`5^r1zHw7l{dWb<bM~W6gw1_LxvgB*${DaMkETdD5YrEa!D=<H_m+hi$WaAFbDXG1i`L@#Qdv`~D#~z1Ka&fBVty1QSFD_iK}n4$)85c6hyd%`9IonOdM{mO-_#q7NCgxbosRL4^B(t+<_*NqNoR<60xTU|eh6{D?VIo^TF?BzqoKb3I*Io)t@}6Ymq3b>U~YHEux#Ml}d6jYk)$5)l!G1Fif!wIPw8Nw90?twM8^I%d`fh2pmxiE;yd&PZq0lUnF(065QEUMFxn!&#BJad{Kj<=BYkRlOb(kEPizqZ%GN;auC7yDgEFwCiRmW^e*7d|G7JQB+n%cHSpKPeBd)C2rVP7$Dp-1bfQfRO7>w5Ucc3YRr|+dF^n(yc6|MHpH<9KWR3WD-8S-;Kor2ViUJPx2u&{0uwWnSB?bnb{=61?{-ex_fSe&5#Z=j7^CXyR(ZhoCvH_My8V=LJj~<P*xuWl?cac6v}4#s)fne&2iso1?3rQaTdohnJ6QR9rjTPy3Gj`|;2Qyw0$P>AkIJ3T`qaS}6PQY!ijC9@(PipPA8ffD`K;kEm&CdE3?S$MNxu&>M*zj6gY8nb)Hg%e*wkXjUxAJ$3GSMoICOZKTazQ5QXw_TpWJzOmxZ_15!RVyh5JU$epjwwYcfV4p!D<i%;%+|1%y#$-|ZBMXhg;snU%So5VFqe*xEUp>b8$iX-0m&1h0C-JFnbTyIFw3??e8mv29*2^?9JEC=S`aryDZ16m@WLKwKenO(z~GI~h5Mf-X}4_S_)SmV5P;Zm^WK9WT+5n^ciijx6(TULx<S8Zv4wbkC(DvvCnbO|%S32(GlnM(iAB(WMNB1dZ^SJpc{B=dr8QwN>0ARqxH;ljW^5kv@PY?RfySst;jr-lSfv!l8|nEO~jENJEx}woZVJ0D(nVg%??D4$9J2P`)0mX6pucDGw>%zaT`IP|)qNq_%AR(#rBkH|upbV`?cUL~OEmTI~Wb$9m)+rk)G=@X5RflCa`{B^>>n(t`%UZ;gZ^(Bbf;W16;sne$p}eL)LyD`KW@{AhLbm+!G}XOAIP2FI#LRfEEoStWw_G!p)JB}2vzDP-{;%Sk<Q_jhyo&3q$quu``XC61<c-Ew8NN_AU7AyOWcO-L1l3P1Snq*`RHCO)@|8KTY`C7Fzij*n*gq+qD-;nju^D-8Lr!x7bOfS|e(x<RXRsZUfg@n+z-<jn4+_sI~`RykeXc>Ol(?T@*+4OdFuwh5;ii?VOUwB?;nSD1Wgl;*<SK${uvQ{2B)7W*m*g*j%SQkqIUc<+Vr$N9K*->BOe_TBkdNDNQ599!;ZDj9#PfLIich)Sza?W|RWKW?5{*q7gL;>B*S7^vxSjUBXDXKSw)AYm&zk@9h@I6r+<ra7QoZ$2mDJq|%mQqlAEY9AhUiy;RAbM}t8UK($W!dC(#4tnLC>2x38pLIyrfe*8!f8hTwGXg|-We_B6Q-Yv{<ivikrC?l=AMap`yU%F<N*sXle_Xnbc`j76qRYM({AiT5K;NX(H9_0D1oRu(y+XMobRJ8;$Xw)A1a{@;u-V693HJpRBr_3!MoC<Q$f>;0HdQ6`RGLP#l;yk;sS&=duhqD1jlvp%vvE-@kDhIE8?b{dFaGcuePXF)0?OraNgzJqMscz*x++@4?M5Uv6!qZ5&@Ba-V1a0jY;aXEU!iC!-p9Bc%%fC_wuo^AMUwWCJ0kQ<68z`96IAoBc}~GLJG?e2P+Hs=JpT58*~8P;>s`l(m#e>^C8?^<d!_Nm(LR9wvpSYHpT}7RAzEW{->S1duF6qSz4Y^ww2^nw3s}lRnvKr>W@R-D#iga6l_do(XNzbCnFecHsMlg{mVxP?#kRc{X309$C`Awi<{&te!(KEh*z|MHD(Ig7_x>+EI#5tqn!AO@6`M(j+>E%V!vf<az0?Ap0a+}tkldgscj$+O&S?#ONcpz`_vaQC&;n3lm8PCg+FFhn-FQ9VNq@n^jBhuKU>J%%w9dNK)(}V9A+uwBL`he8j2$;UkH=z>_psmw?s<Q})xIYqtz>Y$8!~D+0y}VpT9P=OYs@nML8!h)V<KUL$8v#-4S*W9cH}hoo{nOk*0|JA&hmUpJ7VNX$hdRA(0fa1cjp!dUO*&f-<Yr&rllN8pL-%v=PtApZW8Ywrq&AfL3`kjz^m}JTAk}wPbrMSf4tUJDJ?d}PWP_><-VL}|Aoykm%@@>kDHW1c)PFd1zNkWr!`Z^vqpby%SjY61r%cu+^*Zp|8DE|VoVCY+4I~4#mJ%y&*M+D^@!4MXFWYC1;A;fFop1eq?u3SB7%bjrj6@&CN)0pWVlJxMXK_v;JV@F(N$nG33y3V^$8}3Pquty$CEoZXrF6QeA-FprZ2&r{xhfqX-E!$88ZWQi3eMBw4RI_Tmjn!u9@>nO<HBFHxI^yJHq+yLfu>r9P~qR5F#B7cXmJzAp;^1dvK3f6PSTZYpPw%QUam0IjP60j{kz1C=cSypYKztXhQM;2$n-|ry!TRl5yt4hiWxHv8a{!qgL<w0y*{8h3$F7LQ5asnEGfIWE#x08r7TzPvl)gES7>aTX7XosoVU&Zuv%o$&#QUkCBoFHQ|fp8DCm`8qtbX|6yH%5@TK$R5&SU=D_5{@!Njgnfj7KL#u-_7{o!Q4buzWUjO>Xp%x+<055-HqYyXp`aToEov#sjE>p&Z0PCAv<(h`}PhUDG9J)w3;n7CAq5vh@iDjj!lFB6wr@;9vFzy7ggt)@x4RhV%YzTQkR>D+B7)63~6UWT?QsH+BcdNC!#4%)3D{zL+1mqYe3+gTwSTJdbr>|JnFEPu&+;1KKAqp%fI1-AoUybLbGWE2NCCuC&WAvgZmSN%<6ROrmX_IJ+0th^WwDGIdwta#ixSkP!WCDQil~KB34vF&q0jndBDQHq~Y?DEK-Ih#%1@-gz!K<#r15k+ng%3|OQ-?%mjXR1R4x$m2l{IZBhhXh-ubMM14$iTQpe%nzr+D5}a(<mNx1=^DTGzOzLV3*7g#>J9R=^Gv+F2dYfF^cco!ilQeIA&)l))AG;6pTRUOKHPO<^$G4$iX>Mq^W2FY37Q8s(IL-T^NmURAiLFs`*rCmo2yAjX|Yd9(kH?);%7(v6!i*-H)`BEK$a$97^J=C;9)UV5P_0B_@~pVj0<kMT(`NER~+)8=M7KRq7D!RVq+Hi}xVtr3>g)tjNwy7Oc}1hAOs)IF^s^=WRJVPDq}bNzmKa40H#nW(5<sK;g#rIzh=51h%-lE1}cGq#E}x=ii7z@59=GTjf283dMvh-(`6NP*a~H)?DdIdqSZIGV|Y>tf(*nKreBDs^8lu|3I!_=fnYcSG^*vq9khZsVuzGwQ#&r){VhWWnmV5K!AM=5);r48d#T+Cd5(!D}&wo>lc<Cai#=>Ia;B)G!%oyo~5K=&z-X!ka2vRP8}_k_s^n|2dqJ>qVf3f)%;x*h)y?u9-A)B$PLJ@eR@AFc9gHi9Pc6@LLeArz60C5~M77B#CPwoaYe5<DOy=8~Y}=5_TUqShn71+B(dUdxAtyux`U0mW_~4L};@TuPG%eD0W|G<Jbk2Uk--?+XMp*HQM6gR*W3~D@NDmzeE&~3iJx3wHh}gbgeccDU;lbGzb`07=cn2J>9t33gmv6%^05^o60koxbOkYIR9BL7ZrGCWvf_vC2Bm9lg$8#9aw9{2=5*1jVIcM!)Jf{0LV4_pMNdB`4{$Egy0LOsvsyLh)HWbYay?;fKN-cix08qjd=Sgg})YR$xOTlVA-uUQ+Ob+34^2aEQJwxY-kNdDjCvvH42MnG_3t}`Xbv0kUJFbExLbd^p@aL)3~v}!FERK0`2|<`UrUGs4AWiwhhiWBmrI(%d|{}1h<v1O<n`G$;%JD&x2lw7LsA3$LRCLWnDpE*sS`)mY!{xia7k1LIcW=1pVL`P(d%k?0_mP{wBl9{p7n5??9>3+KBu~X%yK(WbgADUKw*<{rn}3HMbm~7c-X<ajv#_|AFNLn9An|V<;b5!QE>Ju5=z;18`4{ah_C!y<yz-S#|32@A??*M_ClNi>1psR~Kl-L}{O8XhZox3~Fk2oQ0Kw*WUr3rx6o=B{>~v%}f0Z@o-ARrV9n5vfbuy^1vJ&)2;#^b&lJ*9%nMT+eOHPQYu_*PH?pcATR%Z50D`>+`p{#3|Zd+$Wn0FK?{6qfdW*Q-iqN#`d*y#?vG^_=R(GW<J(0a=2mMWJsKaF^(L*pY~rXON9Hloa!2%TeZlr$XfC`EqRD&oCjrQ83wm`9!zJkD@-z@yzBtcweK5&x|M$U6J?GU*OfSzeTi!BOP#5|aw;BP-@8~(<cq>fvp?m4Lc@S=R&i$b6a_gF{#_IwHRB}p1l~W)sm<)Fn9M|l;e{?YhB?Mx#bDgJ12JNHp?sLPcuSpF!U+Ql?mUV2L@@|pi%yu+is0KOgBuCwFWqN!!p)`f8kEP-Efk3fP;Gvl0YRz@>rBH#rwk3T2rI%&@W7&m>%4JU(HcbOtQ>akmRH9Za61mPiv!ga6zBL!hhUdjhmSMg988UcXyi4WNsIFrrg^3BC8}@1!$L=Wt^IX0O*00cqMkbS}hwqbBnSeG7Yuc$wilAZfPOuceE0XhF&dk(&Nswy+#FAtb@7Glpf<CyTSem=xKMp~{rQxxF<Up{dgc9MVDby8jyN#CmBjJEqW_>BvLNchuODPM=|GTqKKjWWx1D}+8MQ7r)bjvh|X_F$4dXGFNx$0{+azrOtLB%8A3@nN(#Q7@78i8>I!JyZL9t%-ul9pNZGi_n-Wlw_e-&c?M9In=%d=gio@!V)ti-wHb@aG+5X0S10>_=Zu(>0fkmB6ysG=-Yc_<d-J>D6?+kfLvE3OvES!r6)nBf8H58+fJtTzgeyZ{L8LsxN%A#d1C_W#gX6Ebxd`_}(!JF#hGB{pp@;`2?n@u6KPcM_)UdwM^ON38lW7a`d-mttIIkv(lSJ4r<q5JM5|_YPmsRO%#S&Z5yu{lAD^~hLEoXgn;xFtu|86gnQUGJ3jJ>5<`CHx=v`~W%7&o9`AJY?DRutsA=kHP_30xZZWG*PO;Laqq2lnxTOh^>2$w@qHKWRq!lo+7#3z&GJjmw*a5KUZ$<%KArUJ|p!BbY2S9e~N+~zultgq{77H-w$4N=XnTxp<`j|?1jFm1dE62<c#G~a;@r*n3OKi(p!nzSt>G({U{;Vv$m2t)9%m2%pRS@|5`{lTDG(s2T?>I)tv8Dm=BGNhw9jwJ`@07GrnlFD&4V7i7FXiT_tpCHkNoZ)i@{l?t-3{moL95kifWba{g1hWRh%KnGxS)(&I^MejS~I-QAzBPw!489s1l$lVwUk~OAtToJ(I-d3HM9_I^f~qw%V(Q#93_6N>M?>&t5QL?t4cP=+;j^BQul2ju%D0mxBe=N4@c{l8=w5-hVW3e3O)#~6icFU3v}G$kO$OBY&mSWYFWlooXur$lwta`;Tub-oK9=NYHSz5o(IczwGBbv6$wYDc&dzO$C_HZ`K8VN5DI*PXQet5kF!V;&eg(1ARY)Ntr%TL(UOS`8H@QRr@87DU9aEPN9?fNVS_GvfH^}f{?(%CUONO5r%^V+M0pkhK|sHUgrp~2Z=RQ^4c<wd^Cqrx_8yi`?q;Hqfq4@kvdyvYv)e(FKmZfg56>`qeEWn|-S`^V+Jv#hjH!5Wd;c^ei#~iP4JcAK&LBi*V>0|M>5fSzP?x~$73Ge^3UP7<4G2K|nUpD{Jj9d)s-gi$Ht=ky+RVV?;;^jBdi@%<#<%DUQ^W?AkvGG`!-IpvJ;TmFfb5-8N*QUJl8}KY!yFc;(1eC71ZxC21QKU|3fW<I?}9IXwURcunW6;axM^CEnGTJzP#}a&nn<3dD^e-r)diQIQ-zY&Zw4IB9S|&d<KFyLx~yT}voNcu#g7Bj%b=cn4(9U9=fBT!dQ%TkZ!_!zQ~E{KSDkI&>$k72wKZ)HNJP~iP8#I(d_8@OTKNZ)|F_~AAbj|2HG&KG`I{87`_jkUOq*3R*R?5rP;I+!{@;GRO5>ijCVc9@`PA+5GdrGa+oZCaGF`$=v(wJ<V@^{yH<h}`P28xF6dSj?J}cAz6Lh-H{i$kouR-`z<T;d8u|`<zw3$8iU9^yTt(x$4KKJ~NA?rfx7&7c<)eb4j{lFn<KwCnA(DQq8OS9n8Xva)YB$Vgc`L|5en0&kVk?43r^}G6bT{~Uf=Dg}WpF)scFK>k~L6}UqQc+EY&Z+Bf*zX;~2uc4nf_>ZBxeVr?>-2LHI9W;rPqz2<n@iX9p|_c!fz1RBn+YD+OhCY9f{KXI4eYep_g^QkPD+a4WqXoRmK=IzaF}3KVF6}xug#U^T-PeEl?UNZpf_~;v$AW~-nz2?7HA~i6(==0U2bC4CYeYav;X&Y_35jFO2?h*tyn^ZeuKMjh1?Mm)Cl#uQnl~D)%D$X@dDqkkXV=Y!k1d}M{U197AyQib;L3Z82suP9NzbltG-t4g8PMT-9CPAt<}L7Q7jIN0SF-Aa2$XD0s}O#Fmb>E#o;J`0S77#Fd$igq79<CRl5&ZDsJ<idRO`Y0t|3e+(Msp*Sp3P$#coP`QOuP&OhCql*z!il6`LX?YEnFM!VN3T<+Z4_ux;QD`noT9o6f*_?@*#gt<fyD0k|_>b`0IQh?8v=X2F`pPk)rIRamx`^2KF4)%VJC6<ZAe`>x+7{~jDtzfPu7qm!HrP4^gOX1~`9jSM9B=rxdY<iK@OFRFlc=tei!*-aL)zmfiGHec3eSV9CDUb3E{Ut9~|LHqk%H!AB6UUiOA2PeT_nf3vH3%t9(cc9e4m3y{1}r2@h3}^JlR9r^f~udljHJHazJC06ACxHb=axn8c`p7_J(u6D@6MWcvhZ87{{AJ}wlRe-Ya-41rdYP|a&um17_rI7_xrBiKL=?*>rJ%so{30_;<aW8rBZq4l$P`}e1;PJ_da1o>ln6AfbhLnVY%-OkEegSlcy{{#`~C@EuA*pj@|BRzxHh%QzxlR7BfjH^lT>0#j41rbcNw2PtGll_%u<lQhpI#T%<-pmnc-#FM6OCKj)r)t6PT5?n&Iz96_fDn%`%*OP@cKDyH`w&mon(I^U+%=4o-1QOldIeW-k$sY4NoI_(td@xDTX;{Re_gZWsyq;c1uOs$pEN500o?YTc|0s>m6zyIu@dwa41Zd(N%{>6d<y!jM=QYc$-rj!3<AuH;sZo~&tl9UK6s-mJIitMD(WFiHKxT@)@>U}r)5Dk+GJzPNO^VssC!h&;CAKK%_g~BDj*V{ITjYieg`Upcbp1%5~N25{PBnCt3BnMCf=ngRD$_XSrU=gI{NaJxCASdw>)s<n|YO`ysn9IXEL=w(rf_jaA@I^~QpSBh&u;`U=f;3`mgnXRB?Dv+#hwh+eN%!509+>!e8D26;in304A2f5hZBrH?G%RE&5`rKVVKBT9#KeX~gxZ*(kZ~furfRd9DkO_&aU#k>GHsyAlEj=uB!rv{0V*TbN#1<m?Lg2)Z0%xF&UBF+Rmn?I$O_Gh4-lA&&4htO4@3xJc(Cx8=$HurQX4S}5H&xjZifp5iltPi)9ENCLX;L33So*OgopY>6pMMthqO{g#za(Zk?ho@E*uvLbtw|jHNwS$!7vXGQMJy8NCN{Rk*YNbjn>KtK@lhd;f)azfxJdc7~gky>mUXPXo?9ukW_mLi7^tPi}v~#P|%}<uJ}fbDN+zNY*Qw@Q3GKW!d3(u{MAT|FhHM6jGGFBN##(fA{52AAWtJPgR>Y`02x(6iP=a7ho}<ch!#*zidQBBS(neH!dgnHh%y0#ad1c$mk8ve5r{+EgBC%0QX@?Cd{R9=31uuW5fbkkE5r&60|F*mfWv?S7^<OfTVLL`3;7hbH<|3O?pOBNmz%<`ovP(ku(h`>sp#`(-_#evWoM_(D<sR^+^<t^{@C@h&akS)!u+25ttBQdOViA*;`S|Us-UyHHz~_x^7KJ=zmDHO)ttpy_YCTC2a;#^;j=d7dMk6f3N=$)kxSwBJej6-lmE3GsP|M2^GzyWa%)jjST%(plKdU4gNzXnWQ=J1lRV0M=iQ9BP!JRA4-QAaMB<XlYPSSd{IyU1+4oDGCV$)&>s2g|P+pFoS)EHH@Z7fu)y%@p#n;`3`BXpEWu}t}JBmVQ7U@pUJ@-?@L;-;)A{5_jf--ADG~vOY#OX6sM{)ev^`EzW?rraT>gu*tx1F!kSKX%Tz%|IY|9|#-<?U{Dc31zGPjP3fOh=URg!?)ozTFE^U+va|=WK%rX?Y?rgv(apK^zQ~<mINLt-pz*OeosSG?7N*ijXLgZXX+sVpS4<%r{;0_U7*XwpU}w9!DTw_Lw$`3G$<<dvv!-B1$kkG!nNmPuB74D!cX7r8snV?$!^kq}e-QL*>;IZhlNi6mMc9YTHjHYT;&+`t`RQqXt}67lv8NR`T{Xf{j3yMrZPTB+uu<dLyexkpgp38_Bai6V?Q2!iq3WBmG<DQ5-){O8wb#sZX~XTK6s7Z|w@d_fEi9xm9zut#id;1I^M%eA4hFut_S?y@st*1ZAJw>&Ny{)Gg#>ir1C6b@v4aa`nAk9q!Xj*sOP(rn80jwcGS2>GtqV%5ki)G@83cYO=%JMw^Y&^%y#JI#E24Or#GsHG&p11`N<%DVe||!lpGyf<>syOTr?IFUR)sF}g>P>4Cu^EdbyL2_1(D7BY$s0z`@gLn6~Pc<-VwE;yVECnHx?!hfxsSKVepRn^PEThZ>P+E!9&mFRw!+gH-S>+J0ul;Q^?C95les?MESb{V#X*~?LwZpP3lbRn^_X+@uJ>M8f1A3nAUVK<KIv+Cq{;C)!7%%)3)vi051zAf)6oN}U|TA8=~b+=ovPo)IN@65Tz-bZ8_0TDo|Ng7z;21l6hXu%PDu>usM01{9RkXW9r00$uODiq>6Wqs=0nV-E9NI37p=N>}s55ud0q3W=(5FeUDLr>JgmW322;cv&?l!{jxByF8xKXu&NU;CzzMnoQAE)<LmX4!T>eb^X7Zocm^eRqvPNs)OifG$)P_Eq6?zmWemU5Eofz^GSv{<h`(x38Hsx04&xi67=W9)ELJhXHNUZ{H>W0Sy(00|Y1-KxOx;4z7Fd;P-f+{^ae@d8<<zCe3-7KFfCNk)-?HJEqjxYZXgB?J2$8pINk^L#LF28u$F~&c7~kZs#wRW}CgSW~%nwdmUoRX+?<8Ak2@T8n-?$VpI$`d%}GMJz@6CWw&&5{{DA)y?5pFX8zC{biv`s&X*U_QVtu7e2ZKp+;<V>BB3+BV4hPk5i*tIZx8MVLub)%3o8^yiR>FS|LT&-%l@_YRb$o|DQ8-aq_N(zxN12|IhadaPAaFVF2q@PI}~Rzm~`)dVRPeDt&{T)WbPyH>1xP4LH8VLD%YlyV&x#ze0AyaaNGOEg|xlis^>IawHquDa{KZ&@Hf9u&M+m7W;MSFv{*FZLQnX3YN-6Ail`x_8w}<my`~E`g^hcu-cA0cPW>zB69<_YYg(JrhnDx6r}ZvPdo5+QsWOF{txB={&`g{}`RTf<4aq`CaTA`XM7_48HBq#C-0sWW>mDb&wyez@Wb2#tq8sSq-FTCC-rWEj_S>jb)Z+YaB54g0O2cyw-?jJQv!q@2Yi?s<m4Sr?5SVy#sK55Gl|2`_%Lkom^J=@?XMQ|A_V?ad`E%)xUA2e?x@y|qB@ORGMOGZYtNVWFugg8Bxe0O?O$2Gzli8@%Y@Re3>3ISH0_0`wlso9`zo|5n@?*NYn=f5Vux&!t#E_H|BPH}p6gI<XY+OgCjf@d7D;OCNHez60It~sQ1A?5dHwtX9G>fGzaN$4LEU{s&<@8`%Nf14tls}u=Ppi}ESI>zc8BSy|PK=~e(yjzZy~|VXwfCH=Y;4)*)m!1wx2^~gvDS8(YExH1ut=&uQjj@G<2#i6D5Rv;`_~X#5l_m{EnZs9Vrj&(2!=)~B)2${l*Lz%H3EVW9uW~y!B~g!x!;_Pfq{XsFwtHJCvF?mwMf~w>+2*N?jq39SUvEtRPJZG6T|^U)m-BSk<=7PPT%V{ZXQ{GWs!wQ2niMGc8a8D>mS6`O-d=xrcAA9>i3Y;l%I&NM3@Q?q+pa%KV8<xf(tqxYUbS$xVkb~Q<x_;<A0sY4x;=))Z}=I7Q_O~q#ko^8ch*VssLg?R=8BymmnY_^h{SHilg|Vh(!#XTGu-WJ9|;{f^3v}Uz<3QybuWG_&6#c6+KjhNdkh{sM(cWqQ=&UL&71UmI<3|QH<UaE|;|$xkPQV8Yfag!XbezKB*9khynq#Ptk!c6APqWK)Fs5BuH`dMO37@E?tr1(nV`eAsDJzMCC`CVVJ^TRwTvF`e5Fa6XpYf!N8<aD_YMBBP9rkDKX;56C%<!BrpihC6mL65D<sM;Y|67@I*Y5)CR`$iKtkb1sA3nM+S#x>#mk%OzpEgDn^squoyoP)`SM6QmKh46G=}&LDAyMh*D)t8X*pc!+|t1S05Zi2hW~iJmQephIArZQI$)?1=@HkqSIlP-U=$!SYjxD2Z@+ev&ZXt{m92E**e@2VVCxFfhqM`YP>Syctg~)C=x3q#<80JS*OR^<MiYCG(#d%P3xFvvq7}hTJy*r<dc!nfk>N<pt7hZ&uZ%?Nh2d4IG4gq8w>|CJq$*I136aVGZ;n3B5JX?%t1byNCa~@Ac_hOheNh*4ao<kY$@1uxo#ApyetHu(`qRb5<w8u?HG&}J6m7&*$)m-0#JnF1r^-H;8DY*Coh4pK`r_mTi~*EXq<G#2N?myY0I>rLi)DG$0LDhjP$N(0kr@*I++Iu;p{a812y_6B0&O9*<5Q7vJZ;EA$EF$RTfn$l}%wpPEA39;>C#SdeY?E>Jh<G(0h4IB?=Gdvk@Wh@tNWT<nd5Qif8qt|ENe+kr{q`vaL!V=ZUE3DnWu&A=;pj5kW#NL<XSjWM|4Hwb!dvG-2c3cq4pv;-?ecCq2-D_^jP;Bc6-A$oBb2o@jaUp&S_y2EpLajEscH#MmICb7}Cv;E-96^I>JW=A1Ir*wh^&spoj%kkBmlg!&UU6E;mPl!1`Zi5yC4G_?quAmX$jQUYS?#7KsUHtd22hR^4d?2#C=)*~%usYg<b)G(0R&$OS9+NIPp?Jmv=Iud6FV{$Q*K7CZg3ZAwJi<!d1%u%G^PN%~Yl0V6DwW&>jL`$WbHjfHvBI7?+PV0ePz_1Y$V@+f_yGoKCvP;b#K~6$NC?iTljnhMhghfjW#|2Y^g@F-0Y;G=jfgsVNv7wP^Awi~(2Zv?KR58<?CdgwEhw`jwiWnACj2B37aAE2)O_xstjC3gF+V`#m2Go2Ij|(#5nJ$nZE^vGlOUz<T7;VYm5aUHcV#8XDaiQ)elh>stg=B{=)i50x3o$Y{WYj`N#3Pd7Bqu2eWu{c>g27x?A9~Z{f!w{tztKCTQW*-uDq^M_$blhNNKQT`MJ6Co6j6wp;&L>Xz>$hHiy+Xks&V;zCSWu!4b(geirV(#WFlNRQ6_=JM4JmR7)%BV%6Op6xSt2R>WMLaKA+Ubw4RJ=8flPN;qxRkvj3>`))~qp0ss^Nvp@hG9Fh#=;dnS4PXsyfKE%OD6-$sLv_LT$R52YR8EcR+pum6ti~s;20N{g|$+x)09xzBF0SNVKQX)kbQU5L=PGt;!_Aka^!Q`VX7S;85$!M@hSA7_u)RFUU9~b3?z0gUfq?3H?T@=R5oQ?I;JUk8I`RD0o;$?_z(`l1}+<@6AB8Z*s|MDSN33(0RnL!nYy!PS{ZD=!kI(pX2ArLp42U(Ik4=}U~P#l;3!>C%f^U3YKkQfaq;dqe7&VMpmt?M}&0KJCuA%DRYoVlV6KkUS_xydaxyE`J<XIhKS_l8_ffMe6~e(CaAyXQhbjmgAnZHd$ubGS%=9Xc|?UjeIZc5Tp7w^R!(Xzyx+rK6eFuZp}lt=h^!4wFNB>rph#$w9rG)1)e75<h`3o%!3cHx>>yxjGz!i##7aO~wgG4L>m*k-fK%`l9A3wlirJq{QDmdyp2sC}c&GUJTELy}=&c*Nd_JO<#>*ZfwA_45QEz)4^!$gu|q_d>gjBT~r1Z<x@;D6R|-BnqkG85FkIoWm+`W9x+7RcApYVfTb_CUY{xaQmE+v2($Z@0QobDgb^V!<mgLCAgTy&9Ax6ap&bM><g;%Z=IoxcEWx<>%O6DG57pR8-`Do8EF08OOVwqk(BrV>U63WE;@VxDTgxAjv0aRS;7pY3A3}_QHzNsCJ7S~RA$+U}bY-X*%+99!{}UgyMhkX_AWF*-nRK+jSFqkJPO0SxlbfU#(+N}hU1P?eb)F=JfSLV1vTKxg75^0pr<4Sdl3v+YbMMiqup|HSes370(hyCAYJXaDLuC0M(rY`<OEu)|z-;lbH^?Emt(bSx=b}Xk;-VNL9;%oLr?`6-$jho8F;?m*ACsp)pv>vKZ+ySoqnTbK;&)ggV-4`=UqS484o#Q@Sgo;dv5JP=9@bk<6i5K+!c7Y9AdWsV({oCR-oT~LL-A656-;M(?~I)xGA<=NQ$0)`%VZH%(UXlX6CIw=0Eod}f&%_>cbdL9MKoH%pfYWKy~m}BH&nico9WaVW+p}l$|ypzsQXHe^OTYt;GnEPMOv+G!HKG%)Uv}`I7}+Ownlq2^BKVtYheEM_3qbAygthW%5uI2bL24iB&Sdx(y&=C+KXepGcv-D46!a57sUl2v=>5#KJ43|IULmNDI6jYvGr58Sq@T?u{tThLIJ~MjNhWCJD|CSCoEJT>u_%6GTaG0P$Qe^?>Y{?$G}vu0H(+m(0x!+UKMsP+IrN764rQ8<7MR=z75PeS9)v?2~*V|c*8Y%XigCPfaRcAJOJmdg^-6VpJuMLoU7JL*s>_Sl(vE*%YR@^I2ho#IQc%(^M96}RrVc^%j#EW-;}=`h<@hM+^+0RieE{00)wr|iXcub%~IV@b!mJx1L7Lano!KVxucC$lTQ7h?Ry5f@<g3>V5>@KxlOqjCPskVz?W}lV!Tk+M$?<c?zBcc)iEWY2}Qpf!P_qjh<UkUOTL`A7A7km(eBH6GB>M<1M=ZpNA>mE0V^6|W)C;u{nnZN?CbDl@p|_hOkZDy0_AEtb{NrGDT<qbzRxBEU!bz&0UmQn8z?p$@qO6f;HL)wx;j`HsiP4~Xmbd2jpsCVoV4F;$GHhVr7Wc&GqWPFDF*;+Tx*$5867qq4pg_#4sgd~si_)5ZfO6e=xGQ-&^~4kzs)AWOn#uteNa!bdf<(k!57wzqZJULO4qPu$vkhhO+eC@5<gxnB^UK^OyzvVTz!J`&KmhXRaRr86iZN1V7g2sJV`^ksAIT$OubQRsvdDTgsVPC+P2hw+IM43T~E>D-@hR$0bE}G`<{Q#4w%yIW%wB+-4G7R)WfBgN`H}&cEoGn@ZTaf`1Alw0SUyCEd$*`SJz^})2mqBu<YAT)7M(L@Ry_V18VFx74Pk4{z5{u#4V?U-Q58=n(yqoP0D^ca*GtoofEBFg{0G{-u)MD{r{O(w9iCPgmYvFhI_RkdrI~S6rD5iCh{^|zygka-^7z+NsA3EvKrZ02$E=$s7ls^n_h|i&7OZQ{zBK9R@pXbk?!vGG^RO;WCFkI%IfR(H801(Da;9KmM8c#qt7Ml-OPnYtxlq`{g@ghME6z5iXwkdl3ih6RlR%frBZTZqvldi5|fR7v{zQ5@=If|@e!ncE255S{^RJ(Ga4M@*d94}Cb;!AiW2g)zPf+^_YwU@a8d&u_GOJma><n$3)3z77QQBsMIF`!NYJHfN_D%va9u&$TNFUQsrWJ6lZXZJC{M0r6KhI7z4>?;8n3IMNlc9wk0G2k1u|wsW3#*HsAYd4^9Plpb4}DEkaDo4G}3ZeF?rL$yxP4B(e6C|sxlEK&ia9nP4{YmY6BR(LM^@W!c24z4@iLM8KIsAYubpg%NL~R8`>s_Ba~^6R0Kas>@MGcXVlOw9K{nP%$jNe!udN<P!4~*)#!;V;YF=NG$NZC_#Sp{)5L(gFzyhUH3Y{5rS`Co$-H}BDMObz;?o^x+>j}aOI^6ZRRIC20vZB8z65_v53~bdu0LM`x)csN8I)>5>LH?wun>&K+C;6j3CQ#$h(p;i<T%&0S<<I-90F|)w8J4A&j(YrANkK_GHAxR{qroA>+;9yAq!redt@W`S&;<pk%$&3UnID-0?bqF>#i;8;~nZ4_(C=?881*q32Q{vE}2if18V6Iv#UEuvP~Hu8igsb?XDQ28SI;qwS+;Lpe}qB*9iSb)y?xUij72y0!4{>I|5mekwlpH$xk2*c@5jg(-7WESn5EH{nw2Jt>BAUrUIlGTRKC<kr2x<_QOlQwy)1ke?1Uy_ux!6lI?tkqrtR4bk?{(bRGXKaqWkWgi2wk(VKZ4;LRy{(PGvisG;gNV=7^`FJ<mCJ)9%n^rGOB?sEVFnRKMBmC7=}IUb@inG`jwC+p;7T*$+UHzhlnPr6FW9&<sgLJuYMJCzk(PjmewttC43%4S9a_Vg=p=g2uk>dzlC%ndyDBJfKoqlr#TzyFQfqBv-6&!ImQWp=*N*0hrbjrX{WWmu{y?cd8AkkW;4KX<8;JUr4x;9*1k(D1*djz^{)vr)%Tcmdv5j=!bs92g7V0igajQX9+Xu5K5ShMnN_Exo<K7AniBj8NZF!M0hH`jf@c=1gTspne3G#X3MdR#KoF9<cKLEB5hvJIa5uq;)RLg7gQa=xW&sRhK8ykytVDYt_gk8S^r3W2X`fVR3wrGjRbtwY?vFlNu2|bup=nu#AOCzNV(|MHKVe!pa4sOf+YVivGclozuV-o{EJ?TsUd(Hem!0iz^keCEWu0`Q?LOUp}_UnyB!)D{>P22W?B&Tb29j`8pXHEbw9zuGZtD>h;oduD}#lbaWtowM-cKetS&vJvNFWqsS(>SJ#6b{jliV3r!ql9c(J;aZ@GhiRNAO?d3{NfOw~F)NjejKKJ_JD)De^d-@WjUmP9K6Ne1$^_MK7>h!f1m>m5g`TDlZ!ztg~Ry?bfuK#4!ZCEk&vG18Vx!RYw3)4i=M&6_LBJR`hS~*AqLsQ1)ixTmyoG5JX|8}F3H-^zICM^I^f3T=W*I^Fg$H#D-khz%4_Dd-<tuc+;0&T^*3|1ljOh8P_6r1raHMTnNtE;93#-N~!^;G|+Hr&rJW_VX%<-<XA3#*yXjBM=Vy#-F=Jy#7|{}6(ys;&TZ)puX7oTb`0MR1_~2Wk8I3@cs?(1cwMTw2*9o)vxK|60>qABRa2S#=krV4a=p<>W?*0{5>6oTkm3t*5knT{#}|Ev<?$FRn@UA|-g+{9M<?#ju2ZUsa|E9cs?+ok4?*Xe|%1Rg;ldvbNNKILWFxaTsl%)*PNZhJA>vDTJX_<rJcT5AnNJNWE*8hy@(?{bZbqc5u;=zAQc)EOV>bX3F+LE~vI;oFX`~N7dJAu5uq6URRx-N--qX4-oez&ET<m-OQU?4?MA+ods*&y-YN|XCYIdO7DV_bfI4Nro7nidpqGiIILu)ujy|}d_RU~I49aqja(?Wp~|rII7EYUrgGxB#`7gz51hlKI^jI?xbXFhbGGL!`vUWeJ#;*NgD2OP<sxL<#(Tc&nC%{vjgse~XAQtk5WpTo0^f5}t8|mZT6ebQyX^8Q2e<WIw0MPFl=bTkJ<lZi*@9s1zca*OG38-it+QeIWCi9ijp+M{-c$>=fboe}MoHw&fg%tR6rHqc{%uFVOxAC)y$zXkkgfwm>@hMrM||YqRDKlKI^t_kJzLi2vVs$g^ZQaE0UTY@V-jHwJ|gTz)u2`;`nmQv*gPQWf;C~G*~J5MaU46D)KG;Utf8R8Y+f<ODCkMZa|7<D|J5YgPx(Pvh08`!QUfz*?ZuU1035t{@AbIoR;Jp|gbV#NzSy{blh&ClG(Zu#&+v(x_$}J_2$VsvO)m&S*s5Ood4JHi8$PhDR~iCg%6^z)5LQhGUJHW|+w@~OB7XhQfJ5X6GWpofB8b&otok)xv+ji%!hf!XtXfbMQdjW}jwUNBR%hK01XH7^=!>LB=R^F57eKbVB5DdPcxcU$?*wnXN45DQ?o@&OxlAw`UuCi((t+BO@ieD&t(MH>gwucWpa+Ui$ky}hz-Q8WZ}{;gamDDvAvIVbGm;0JJk?3hvjDa(*SvqshkQrSZnaWgJ15kH_6KV#It-K~mXx-P)Ioz-AsWcjtmFT)2e*VU(I)gsjyTJq=o7@q-fAs0DWzVlI*?a2ELcg~cKl8}uYP8;oiSU|53D0bas+eFb5o!itJ}@Bozka>IW}Tg)6VbU2!=u@hmHhs<!WuuG`2Ry@3e1xO^f4B$XI{X5(r%Qe@ssV*$e;wP_(O*FJ8brY3(lJ2w#JZqzX;loy$|VAK3>tL~z_X8Hd@9wWb1P(_T_?{hr7xLKA&=R$>HcQa(S@fC{7Axd^OZ;~_06`VsI=RFbTs>Ay!9&RiG|OK>XG@~gc?ULk#swoOF^S|%;ZiSEz56)W*vs+RoQ=K|fA`VPswoNol;AaK1*pr#Xjpw<=XTe5^M$&y7mblz%{Se$KX112q>;HEfJiNhFP9lZ#s!Urfn3jlu3Yj~BXLYf_gc%kdLebFWdaKFqAzVi9M>hMJ}om7AX4mUdgq<;LDhbr<ByE`Yecg^)K!}(1A$)UQVZO_j5R7AJUNHg6n7zhKhfX7$A(Ru>&U*)egixgG7fk2zPd;hM8g8X<%4rPP)p%5l4$Zzs>iAN$Fe)O@>9WxPVvSg=VI}R|=Q-*kxx!ePUge4@g4MciZPYo!|kp#^TIz+`mSqI=qZ%%;lcMHtO`#iR1f(zP=wBErgZzq})@<hV{pdqz@QzNLnHJA3v#-VQ}x<vh%qt6{^d~z>VkuYy?CnFKH{%(9E#ujigSBV9YnlF}<EEe;NJP$4$a`*1R-rp1OnoZ-BeA^>Ng-x?1D7AlWlbq?u9iSZn$$p_{p%E;5KSW4#CT9LbWli@R7y<=j1R^bi!V<Vdz(9-wZ!m-0M0(#?YHFfMbWF5nHRUvByMj=5X{&>CB=zA2coU(0o4sS5D1O{eJO4_21uc{H)nqxJjy8x<)a%-wHyCnfS@S;=U(_)8sGRpf7v%K>db$og1(R)+whJB<osWQp<(jxRaW22zS?Yxlqhj-l&;xcl?6PB&Ec?(jp8zDM-T54s8bTo}vi4gZEcP4`nSXFIYLM+*c8}kf@WRr8Y2`1GsHbTgFAz|*QMlhSPpZ3U$_El+3Ae~k9f}{rm6=j*u$2Jz;QKrPu+bx_=1<&RugIk>=zfop(%rf_Vf8GR1f*)nN(lqWv%$~>c+jkJK^)-PwHd-^9Ye5OJDiDt{}UMy`LQMX3m{v!7+1_eaRrfUE8iL8KU}qP1-O2&hmeG`h`!Q~)DVn7menaSXTV!b7ZKUoZHC!fRQU%qQs{mR6k=}-2L|JnQjw!@wBAve#vwCWJ*-OlL<R@NI+e{q&CzWizf`^UeJFf#l_@x(dQ9P(P3I&V(gM$jul$s)@)EEyzd7*S4i-hlHl3s-qVAj~wbMke3wWYG6O=`*u~qT&a3Xf`FM~7V-aMC7I=~i4`E;qP&~!-`_Uqy0np^|3yPN8(D{dH&YXxsFAfMUxQv$@-7m_N;n3nwJ%UKioFb<dn89>0Y;fbvStSPpJ&0jbXK$a*3S9qy$blPzf*x5KMRio96V4#`5*G3wMdhTRcEkTmvp1wSm^a?aN%?PFq7-aYmM}nqym>zYUY?Md)2vV(Ml1u-GO&Y1)EYnm$uXf*1sfTq!{Io_e1kl(Vs@kGJ6k(+uZPj%5AEcFDPs)jI-4)EGkafPX7!=5s-2Lmz8e#C8PUGk_YHd<dC<eYWx@o<QJtVKYtDzq#o{{j=yMi#~Iyjm<m*=M;=`VN?1L74QU3;~7lVx&Hf9I`Dwg!iEIDD)u(%e3o<_8poT<#6T=B-+8agJa0=;d9`xBd}jN|Z%6r!zGL_8UXh>0FLdBv~G^j`-FdBYoOYhZyWx0RZV-h87(D`?i03FM(kVsRIn3sRd|sb>a>?TMgGS!_)0vRFcjL!3VmtP0U_d*Kz(&=NJU1pK0jMO%uJ5js1!V+8!`8{Pg5o3PT@}Na(^ZfbTfMLH4R(jTRwWY;r4_xnfUbOx*<syNec)N-Y+E%iJN@Dl~a?GW{{Gx=K&UuSlMZoeRNJK%o1w6lDN!E#iDU^RbDqlUSrgy|FiN_Vw(uSQ{b;;<3yRv}b}XVW9fjs|S-PiPE10<=HRy<mjm&ONn91K>u1m2F$%{Uvv~G<>W2k{3#@!^Bo%FJZ@_kLpY)=;JJ4zS?HkEnA)QjU0h&<AiH>9LL}$rd^&<}O$}6Q88ToY5JuY7TexWySD1GQVYp*qK-%G?foV04UMuLSlvt7!=syznx=7bg!mzLRD=nt7c{-0a8seuAu2_WAOBD$_I^2lAdUhuEc|56NURa0acpW96@xrQpOaie>Hui%<XqwOL_^BC7s*N1XS=Yg1Pse^q59Y(6;-b2<luO+EZ|@k15tk6I9#kOW2l<%tgW}!tjI{2c7k*WXeOT;Am;4yzkzJ)}tNa)d-#wbBI?}ySQqX>QSm?BTE~Ii>SmxquPrDR{!2qfWl%UkOt4{(#!yi%xsiahi5U(DwG$_5!VPLcwS37&6=e`uga4JNOJ;|RauEr+?PXF775f=NnQ+4uQ1tQ^gq#gO@*G88<Is(D9p-qQRE3V^&O&By=zo8vwLCZYvyu9<t!>k&AIm6-xlf~PwoQkwm5lZ5~r@){=Z_UpG@n)|!g5=t^>VePy5|rx~t|Lk`#IYykrX@EX;<Ifa`#i&c@7!`gDieuo&)IoJ?zEOmrniMjC`L*jKDfm&RiXZo&O2+TsK1F0H<N2S<^64Z!+4NgrdjvO<>3z6hQWG%NJBEVjT)%2Fy+qbS%iyThoJHjOo;P)rxY<W4>3?H*5n8CbabMsh>Rd;hbC~QKV=_grK}z<U4LRP3#8iKqUZK<UEW%>db+<F-`@0ocx>M`AuNBNn_x@F`C^O4xesn&Ay~ihZ8=l06M9->_z3+Ecw+cS1hmn#1=-n96CNoD4C+HAwcdl3&-w>n)L7lc%OaBvxI`-GFHax=tcMUmelAslTfq<U=nPPO|JCBW+oaXvMm!5BVhkzx1YqlHi$RbasGzJKNCH}~ITo0VsM-+VgLcAQ8z^9u`-&WR!D$P{I@GqZJ5lIH#z?x7;%1*wC=c;WFT<132>{-SNoGc8Dhie}wD;j<QH%fSmmJ9bPi;|Kmwt9FBsU`Mo9T~MY2YmVgFx}r`+b;}_w)q`*EKMp(h%>_`sgwph25?ZMno<jsjqQep3WM=&{Sv-aT@rd&1iouy^zc<UM?iw!?FJZnat@SBvv}Gbx%@Ou}f*0+=KnQHXm9@-6Kq-#3;_Q9L+hQVVpq@zkp<5&rf9`(rw)y#{!4EIa{aZD?y@as|&Nyi0NQ_H27}|KreA8u2vuD&2pNWFyp1uJsf$dmfzLM1=e~FYiA5f6fwrc%;$gwE3=(sv6Va~x%H*nSZm+>L(V80P0O~S$(l-9SUB{P{4s@k7(<T&G>o0Gz}|Lk^{d!emNZ%$A0RHE2NlT^m+yXl$BY}IL%UAT_zijma7u>jk+|I#@VoeO54_F2lPml*2W*rb{J#%NYo^7rH_B5<VhU>0b!GuA&AefVV`=%?QNE|R*<6B#SkoSX>^O(a@MV%SH?Pk_?uf2OdOz)iK|_K~y1s74IhnuFS;sq<B~T<B0a=3yTb&)}xP#WcbBIBk>n3Y_&Wa>j#2qoz{L#;h-fs|psNY;aWcLWOsz41%A3?73Le*&G?4B_U$C+0O(!&vdqB)A=<*cNHM3-_F+_;gmZlpbhn>(w^;~Gb+VyuJ3lt$bl2S%yWY`@GO4<Q5Z5i<u%Scdy&j9y21OzCn26tn@AWkFZGJiaeJJkiw3N=U+MC;wgi>#4Y^46noUV^VDdBNyVpADp&9LM}X2mU5cD$@xpCNkopYQ9EZQ#O^HJvwK-je=jRm0uP1S-t+b{`**yq1l@krPPjQoJre>6h1o(U1ZNq5CT^NW1Zt8|x&Dj8IMuTn<Ei{h20Ipga${M|_sAL0b<wkqUWy&Ks~?xaEw`O?LiG=#j)K`K0d))e+AEQQgwj~i31W4^a!jRU2s<`1VrACl=;27`O&+8*n*=q5fXxZe+ElM(N>@|+G!>w>`)NKS@I_5AXnb9(*?E^Mq_hJ+?}M#nV}Q2Tf@X)zC?j1m0yHt}b?W8)yxlF7MtU1+80Z9f9?E?4RV9~kLon|~cZ|F6)yzK-0*WCV6LuuGSP}x0XNh@SXriuABYv}}1A7fbbJr#|hITDknbKVMqf*tnmKOYr?qft>yHqLa>w1o}Ccs1ceTTuoyVCs9O&@uqRZGxgWaA<~hC=k06WLj;-)nrP`zODl_*Z`!jA({JyGK_iC#U=~D^TAd+bBKl5r406uLs+Pg$-cmo+^$xyaP|+lvMcNwXG4-^ujKtoWxgtkcJ@alIIN+xC#@+iFrAMq1elEVF$8Bfplld)a;q$<8u2HLrf2wEDG&@dCS2NH6c{Hn@oiIXh!+kuT^2H=E=?UY>xwN-!tM?6RXOt$ZGD_`L%J{Ol8BCnQ)Ao%hEpqg7OKTF<mVyL3DN&q0M_$Y6v;(_p{hnBT{L%ORzk*QU{$k*@!@ni6u->&M<0N(<O#F{~rhhUU}85l2uMQqxBJjj%9UlE<&ZHScGEYF4tb!$v_%=mbYg7zG-81IUc{_x|S`Fi@YLhVIUe9I<>QU4?0;oMT?%%yLjhlpog?@p7bD8^v5r5|Hl*J0{MCRVSB`X0}zm48<+DTe#xpno`(h*J;=4?aI_^9#V!>PtaBPJ24V3dK?@3*P}fEk?I=28jTf_4Zm``vAejPVxaN&Z_`+oxBFmRAIsg_s=m<ksJRpVrQ?xjfH>&hypE4Fj19ybK4VNHF<@#$tk6|g18#)C4KBe2k9eX&8U$iSbtgrxA`d|R&Tm#6M{<l?^`bxj2h%XJ5BHJcyVTc3SK>i2ns4Ys)8$HmRo<5|1nbRKL5jqR46vcyeuvps$s<?4mvmPvAQ@qO>9|QI0%(7dXoogr>PH@%{J_-S=KR+S?M{_w#vPSm#sR7<^0Och23XB}X=|Tk-M1)$f)Jhi*^Hr1Mdmspog{kFwrF*1^K#<)b0<6X1lPj;r+&gbH1k6Ky0GneW`3gPBNJwDjN2bb%xF(J+O;2_}tz|vum_S1P+b6-N3D1eSX@g$h3(v?Kqk<?Ji-KF74XcLeNChpL(gQeJigWv{-m@_#*&IrZC*qL9^;4Utqk-p;P)hL_UX(|m9rg%uS&U?{HAgn>?S7uj0+Oui%=2f0i+fqLr+v*0qZ)US7VUx)olLY0j3Ky%-Po7v0g?~yd6nXxlmbo=$&IJ@0Y&La<Is+wW84iRnd&MwM&%3@Krn#xb{i&VBNBoG#$QtiiqE)zF;eWWur+Tz58k1STjjw#N5;vq>3@uy>XY^zS7ne4Rz^54b?8fIx82NQv*_lkHkbRVeq6f(YbXY0G@+PsKwi8yDzx=;ShQ#w*$Wy^34p9u&87sY1HSQ9S?CII#Q|4dx67Jtb*EnzkeF&9bY&NL{)R{k+6<zbjiZ_5wVGsu1Ti9M0ZK9{wcPafbI|R?dsJFOlP$ZCd$=hNf+R*7C7iO=pblTU{nI5)Fqrm$ThTYl$8*XyIE7QMtFftqWWg&sIS%JUo-+j}^z%VmcGm?*pTdOx&VVvx6F3+Jmf0#0?rxI0s^o)F{7Y!HS2<`Mvm>ihkEj5_>%Wm6Glhc;#z6i~H@K~5M_Y_TLFY%|0uK#=upWA{YlBMt77wdFz*SBQ>lNJR1SSNtxrmjc=Qtzb_50<)D|;`3{ZK=DBgy+FSZ5!Nc^8;nJ+8CveQRHofIcJ<$Kr!!13I{Gk(;SK`npW6<i#k_=8JC`8j&DQBq4m52NI{FPj)%^xQ>y0uo<D*Z}%Rn_&^nR8r}at>+*O{K|^ZdO*@V(9uLc<k2==?2T<5YKv<^al2e*+1+n8+0WhSigc6+SKcV(O6i@&ivb`MZkIh&CNYzIX-sN0HZ%5P_Dy@$hl>jubjmw#kjP<KG>Hng%1CSIXkSMQ><(InMh?h+i^7kBcBCL~dWA1RhBCSACfUgM`DY7m&XwoGMjC~;_2Z@`J*l=_jaV<5^h(f@XiJrL8p0sl&CXEDP=i<chQn!*1=Z(2o-qe+eT*W2IxSU+-X@tmvv97~o4SHV8&(t3gTZh`{Mn;JyAul6Lrohw7G4geMy>^|LpdZUe0aS4=dO!V2XR+*JlIzhyi>XglTSCVqnz9~Qg?x~{4+R9^hny)mC$d&CHlsY4FfdvA4)0tCQT_qd6ifl_5!&YOnU9khgallvJrR>24Btbcx0ygdc-rMNdQtzNV-7m-qoDnn4<?C}lPJg^f&lDg=r}f~t;`!ghXzYvJWbW$>}qeV%TLTnF4i?tecMt9z(59}XmkWOmn6v09^#vfXrK1&PQZAe?_{*`)O^G}5dgA<9ggQBzy#eJmXrgOMJN5e!SF+z_oNJ(%wW;VXYD@B9;?(MTb46#oC_nCF1CYO+z2;DUs-p6_rW4@u(Sumk}9F`*Q&U`_LNk9Vwh;Q()^c*-=Z#S7im@tr@^Z}UwbU8Hrw1K8>Q)OhWL;kSMYXBn7^JfShorKb6{g3{k5j4C!u7PE0`sK=A9EpW5Pxev``c_m`VsjP#QoS{S)T1zfWqJf<#`buhkpsu)rM&qZ>>`zKL5pC|zJME;E!V+*-VQA)pxoACXq6W}+gb*7f8mhl{6OvogzgJuH^`EqMv``2z%qB6})W9yfuKgp%P94W02Zmz7%eg5jm>S5pvxpi=(C3HN1Mb#Icj38ttA2*RNT>dX0A8$vn`btG>kJ5U^#1T3By{&UnkFaCzvUL5`_&L=9t9B9cm_n@ripSn*fruk06d6cLrph{S^&PL198YWJgKI|4CJ;3C9)_y@R8v@Q6PGxAIFT)@DO~UFp6*hzhCs<f~=;T970rB25e`F)1yPjm#i?bMTsk#l2%W_zC+F}c<?f?ZCRh2MXh`3<-1TuRp+@|H6p7%3CbH3-~(D$5El(w50yM~1`|1eC#Dv95ka`?962+^O)XzYd24Q2Dzk?!OKru6R<5IbrG3|tf{K1GDMMQ@=1Dmh5d63yW?8hYnQaN2Hy_qjwfplP_BWAnjWPJn{t=b|KpyT3J%Jw$$I=ftIIC-}30E=Oo$P2UkBUZWFRKRu0N7Oko&%jyyWq7?-n=!7SjRO|{zf&*1h@!s4DBi@*Yj{i^Kbz|BGK=5ju)XD!0be$&2niKteLMKPS74~3Mk*!Vdr%;c#%3MdLV8l2T8RvGCJyuWY$E+AIcp+X8e4*-@z&#sOG+I)TG0k&tf`Qy+K27P0U+h8k9utjZ9OT(Lu_z1i{sQ+cHLg;+hEgJYseBgza=JcCnytm#q9EXoBk*7EGnh_!Y4xLRbjj)P!{d_+iV5`2wwJNNz5(b?K`~^6Rq4^c_4v#3A}E`)%;G>O&X10E(&u65S+$(^i~P-*jKgWT3c}6*!)7DeoC&zHF)xVV)Pj^fUZ2QQQvNAh`=5TL1s|7}K0+jXQ)ZWX%qa1D_)F3g96lI3oI9|V^V}&u5FZ57!gsv;Ch(>&!Jlx+4<=n_NT&WVwa=fn4IFclt#&Sxth4IRt(6C%Y^&3cky-98$Zm1-Q4=QFkHBIC1GSODol7B?`QU#nEi$c8;lj@Kj2@Wh5>!xh+DDDc&K?*~i0Ktog(~V3TBFgfF)9@KnB<oVWJ5S5;M|1Ya%Bm%z1w9&<ETc6i>DZ{`I5w|$PEP({qL{RojL8C8~|tH*>TODWjjh>uewbWOKGRW&3X9L#TtFvWC6cI0>>%<QXTL2TtKGV=|76&S+ei-zGAcL3?4uM4R%!R@RSb|an3PChod6p6s~|>_{*)UA895E3cNZpn<udzjw1?x6np+<jsYn&RII&q<!ZKa>_V^qPj$`@wMoG9G9HRYa8IL<Zei|PkI5;wB2F$9sYyg7xGl6p_$RgQ*_Tg~k*osypxS&sM)qW5I}-B8bOs3JPqmKI&I(0FO}z)?LYWy&ac9C@)MvC!HZUugN?*G%LHN~C>6hUu6pS#Qe-|zP0I^(oi`EAYi0HNl<!yhov}WC=<PBC4T)HkQQDJEyUuovsz9-wJytB2H;oMTMl4D&(R8ngki#_S}glkbmnul*~a`wru_0m@$itDVX8{Iz-xb^btYw=ochJ7*I{i^Gq(*5j|Zq8xkOw7zu4MRaCcslA}LUzs5+5xMTX?g<2yVwPd{l5_qsC7=TLJ-x1$F$oE0*dcd0=@q{$t@|@pmk3V32a|3jADEX&ToPmA>kPv-0q(N7FMpS3%wNa_p;(!JlozQ+#yYhA_ifAVcsS$C*+15{qa{HB>9y@wEY*wlM&NW<YrV|A<uDLkKW+m!o+{3ztFSJ6as#}PeJvt!(n1_GN`C(f{fw;qyGu(<5wX#TtdFgEQC<K)l8e}LO(>+eAkue2&rypB}OyWM-|`RzE=1JYd(Q*Ra38}tT0<vcL>l(!j7ut!^KuNImJ4|7%mZMz|RAqB#F(dn6lfb^Ho}2rl$@zbHQYEBDA!G#$onAONzQ4Or=H)B8D^-%OEVdn2a?JC3KZ#{ZP6{*7S!3+xN`tOysOhGRl0cIeBO~hdXpK+-7*DD24Dx!&->mhjbI9A$s|6Bs^^%b?qu~<owAWY?UdXOf-vu^iY6-d)8+()TKJ~cg>MVm7S$GViR__VHs)6IxfFWbVVm>`7hipF{SY8;p?S8WhtnyYZ#F|-!9vl3qnx^JwC-L<1y190zBG#gFSQ?=a?<9)LUEE@Hu(8R$+C2e&})`mxHoZ=*zU1?B?Gl$jhD6=h<%o3d8@rrnijW6y-SsTu<J$+;v6lKqIJPh>!MWn0eM3^yaoeayD40R-*tu4a_SW=>oYWh6b?2K8>Q-p;}y5{=d=r@Kfw8-&~ugvU@u%^phR%&P<{y33&u+$nahb@c}OP#UK3x@g4eq!7}W@+nV-%U~jvmM``T2;88d4AS2C+{6`GjxX`-|2V14V^B;{xXma@jm%`Q*dr&LKp#XjxE6I&b-$ra;S;Yx-c7ctqyyGnGOJbGO({O^bB=6Wa&T4R!H#N8O30?<Bk;?<;blV6iO@)SUIlPzp%Km78UDA8fA}KAgqN5bHk*fME5`27a0>s&@pT*pulnx>;yzny5X$#%^&rd77xNT&Q1HKNN_dzZUR{B}rQ@zB$BwEf+=in_(byiq(B<~1$&KhTO9k4lxpb;>LX3Dy1qi1;D>BxUy<B*?kPUw(l6Ds?Q-j9h?mDke0celQLs(TYzZ@aK|@BBZNU>KeCLdm`@ycuJ-((kA@te}KjR$^B(az!Getg1L_>jDeRp5}$Tr?iFl+tlE=0>jFFN(451+{>|TD&F=W0UOucSRK*4AU-YcjMGP3c!7SGnN|0nIMYo=XIAaV{<AX-ISX;ke;9>#pwTHj)r_3V!a|eNGiv5{^rQ(3a2C(gzS8pi?uwlr=p&J_E-B4|UWMVsP42_5aWma@v6>Q%vmYpt-<C^F<Z3zTb|PMEZlo1la~WL(UWZ!$2kfR|5l}tSG+@vj3&Z*lZuN$b(NX$o%BUZiF%k#CL>qTjGPCg&Sha`-Q<2`-*Vn34b)LBCsPIXqsX_YWeSjQYlhqrDOH!t@fqLj#WEt>Ynu5qNfFc%05EdK#_P3V*<0Q(uaq(cTcDvO_4407Vzm9$KA*C&8G}=<dwLd~^%#mRkU9~GaD5y5)?}y}C1oIuX2o>yD+<~;rS=A%N+K5@%??`ZHM&rgi7qLYdZ^Df;y^|fG2+45oND9CysA^6Davvh8FrfiLR4vL-jF^3OWNb8)Uj=RyFj5{>a`3b6p;qb`%M`u^1g*$rg`_KoCWfW*Lw+fYOw`9sQk2^}3oEip)t4n5toctm&*$MWdgIfB8F!$|RIW4zIgcP#$t2VT+Nh-D{kDXP3FN#3kU&QO9O^azzSY0CY_pQj8UHW*O9S%ElxQevs&ze8l5AF4X6#tvy|qQOG^`zzEO9<08y{g&U}JFIm0talkK2j8#p=;O0uyWXAY-6NAv+D-<A938t2~C#g<hdcR1)4jZ%YK(15Mg@Re&m}A=$TQD|r0q^;)#fqXn$dn%U-mK@*)u?6s3}(*m>eZ-DQPtgC<lXQ#R7s9$GD%2%goz#wi$-Y*NA7JO_kVdzmv!P0UBQ(Ug=!-$v_C2pPu7IO(bK5SKtT2YfO`KJ%jZSwE1=F4tH(V53ku~BkeLn2+sSi5m@Vsi|TM5<n_x$`2=dJce^i)5646B&ZJiWk*01Lnd;tcoVG2##iQ<`FYm5XU!6jY^wV-Tj&m+2fNX?Y2CW_(1yxIqV_$Eb*bVC@kdEwLq=O?A5SL7yzOtpmj{?WRfn#<jEMU>qp7*M=5DzBm7Q8R=>9i1v$CA9hlWdu%FcL==SGgqhcca&NnThthR8N<%8=1BqXIvRC#ETdFZDvksu!n6HHmPD#y)i1s|(xGt%<l`0*}zj};55x;y|yUs@~;YP(GV4gbqHXW{ufE!=M*x^;WAIS48H0|=b)u*v*jj{vW*1XfDY18xgM+)~N|Vv}8crZO_*vtuF<Lg8*KPMsLU`8r`sMECRWPDz7H1L|y%8B;uMlwD93p1wLqDO1d`>i5(6W+ww^r{o+zuL&@8Q3Au_rZ4|rAi)I!t>2oh7s}qYJ6udq@ZZBqZ<4COrudVms+Zf@Zj&yqEZb{mp~~N}i|9dm=0&tGo+llG<g!d!3t&a(q_5F+zIgI|XxkMQcK210YH(s(bW<ip^v~sj?)sD}(X{OO)m}zb<@XHF)gN2N-7BSzu|$m;H2dWB2Dg5R?h1CIygVh`g+;ZIyWvcYy~4AC>E2E6{~f(I5dzD~KMC>eLPsA6sI`Yi(bEXXOtizrU_l(5!<-0dOP1lI8MG*HhfEZ6McBtVtTE*{B7yVmdEUGhV{t~LR?w%QjCghlD25oSx*kZga$V*@h?W`a+1?;e04s*A@oRrNG>az?!w&jN|4fk&urbb$e&Sv^AU$j%d1F7LsD->`SMcGKd<41sN?<?;IYVJW{-Nf|WNMAw@sMx~oG?+F+_=CF95pjZsfL3sk!NVMY?rYjSbEC#9p3d%ce^g69`6C2S~b#Ru6X`i{)shW7M7lMrg9PNmmXxyt;LtBU6sr_R};|xk%{y7E$ZcXeF4O*4K(@ebP~cURe-mHVKH;1p!kor8a{{|>Ps`!03Rgg*KshhF=b3V(_PqWru|$Mjx@VDI!qG@ygpC?g(R<1_eQ|T_7v1^GQNLaFmzGAru`4z<%4rKc8c0<>zqg=PGi}Cq_y<d7nFH^2vl{U|2?hr{sVRHq3lsWpjnJVs5}WK0wJM%=-UI6hv$E}3+O87BuGHN9a_;W9cTKsZ8c>ei2ga`<}imdp^`4oc+v=II~gl%^)#+D?f4wi$c1cZl;a1ep9i06X&0b#9*^SD{`}tADceU7OJ{cZVWN7(1pA}5?KXlRtEF%{8}#V8D(m`-NJB>qxla_;Y-kTKO1C_51rQD-GB7fcLR-sykH7xVHQQs|hH6z3UtAhRK-yh-18kS%Tx^tg70U009pU>k|EA=iDfKb<!=J=xqU+VJrI}-D(+nHhw;WDYL&ih;|1RJ>x8&1+v)m-J1v{vB40b>AngZt8P+)^WKlSx_@P#T!coME7W8!%Zp7UHzV*@6;;XPT`01{oDOaKKEuMo9t<Pb2qAGF&5R_J3MBqtM>z-P3rj}_@|i1g2xtDmDYf)wOI?nMS9PHB1juE!>z-=eez+zZA`gY&;Nk3|$O?6!4Wmtnay8a2bM)QW4gVwkZGv4fI;-=wdeJVs|R2&Uhc>;)!H9+kvrTu0rf{YV@Bz~7lUk9!b@L`Q7V;^G`(GeOVLwp#1efUI-Q73=Ct@BQP7ILN!GwWaC((ypMI8A~Jab{0Xy6r{-Js^!NfMK90#^<!U0`8jzzKT(a2H9rQIoZd_7PvMM3deS_*<4Av`D{+{oAj_ef*wZO|iX`E{jzmZMKyn!W9nvSfgTFNr84>qn(P@lu&$w^d-}nb3FXy<oDS+d((z*DyJ8zVn`4np|VoUE!Mp7an5V=yxNW8FDU{5YWGo3l8h>@kN-&3d)>`?-^$X3$j{Ikw%WJ(LYhp0v9Hc?{xYpva1@TARg6Uyl05s0&he}GvchaTD{z59_jINo-tSP2z&`jJ(fJ9?>thB4vYO`pB$7nq{2ykoM}bR=K$4xo=7{)R|*#-?emU^RC3;0l=O)LbmYaW)LO6w6z9Pua%dYbr7~Kk9(h-<#uGP<&zlR$DBJ{f|Gdtck9XgwHe3v^L$JAk^WIg=?4dGD-Ug$|;>5gHa=&>gWO>f~TM&BK?|~Y+NhP?_0mfseglXw`S(crg!7YR;#gETqh`kX3H%g>xj1y1%j{X%00ro1{&cRo9J<OhR%m9QU)Eu9gs&SP4}$WH&H!66wg#}wIUHgcU_AirZZ}_Ei`uSU-$)*)$kwsj7T5;lE_AmrwL5ly$<{6OVFWt^qI_aO4Y~mR3k1!Ai9*sfQn4W_Ea)eg^0AmNwqnO%tjHP_KR>|)p*NuI6+HDh5M3tuC5cdrNmnGFPt_@Iw(szP%zmLnP|H+`C!VU9CH&7#4zfqPDI&8{wq?AGz=Sq;!ij})OUtgH*8`YNtjnxqwvPzM1zYl%APYCkc8hP<6b-9oN%v3O29`>sct#Eo=1RZU?SArTEKv^;mgfR?b;m)tdydgW~>2OwnYe_Vy7NDfDLF%tE8xiV}UZ*4IRmt;J-O8kGf``B(ZgAl%EhCl&&wB%MEoW4RK9MZ?F`ZiYVg=(Z6XIL>w)Z{qrdzb@b~DA|tPowk=%rK@2LW*hjD7;6MZ@Q%kWL^Cph%geP+gOQ5eD8W9TOVga>y5)4fw)8ev>p->X1hk6L~l)v6J-&f5f-C@RAJT!m##y$6xy_K5GapCRoBp4<a8R_U)fkzU2m-T9}9*BrA+S%Es0p{Q1MmqXLvg5aCg#4xC4qdF*FZbTyq$BLL1+Q{TL6=rhe}2xIl}h>IaRrwO8p8q8P(mgwg_n~Ena;%f0BSON<o|Tvp`e5gp^!iC#n|cs3dZf|%o>JVRlhW)BC3wS-Ov!hhmF&ZR{HTVR3$-{jE8pBo$(2K4)USH2;FkIVIPTn=%&MM_`(}yp<?!!oQBFE#v=ru6YQ4F4vrJYIspB;$JMqx51T2iWsJU?xN3zDe~SK8U`PejqYHkaHdJ=2ny}HB^jQjC;7c~VO}{>3MV)0qbi_L;u%8qAxle7YbHi<i%pn{`5vmY<6JAnKt36jz!Rv>|rV$dMXU)O2bBgOs2=;l59GCZSBFE|3zGgS)gXzw-JOOy@QwmAFE?`jSlJoxEfD8)q${s9n?I*%Ck7IFHV=}H>mo@6Fj<GK5e<2*iA&4md7R%1#`AH<1f`b6*Bkp9Pm2SOK+NuY`FOlL?act`Uys7Qptn7kl7@qhT177QulBvdXG&kXNT3{MXl0oQ~)(67XgI<X_S=Cd6BA0OXSl`gSI!{K_11Ddx^2mY;^$4LU7}oJEb7TwI<qIT|fd;KJF2ktVNxEb22M#B`a|@kB^zK5q^ogdUr9PCi#M%zXioqdy*TRxK{#0_Ez(E1h%ZUJS9!&KF4qR51-){YaLGTS$p-b$r8I9yen%YI;`!Tg<sp|g39qS?7rbNYXbf386#a!U_#0AQejqh}ZC0<;<PAv~$yBd$Sx}`lM7#wQHK)^}vFUy&6DuC36$=4wCOgCpm>+w>f<n9w-JTK5_Bq_HQGOksGn7s#X1ix-bN)(HX%QBZM0&%K!3F_FxgjwFP6Kw!UhNO9cobpJOfi+u#JU=@91Br-4X`Wgn$M^*5;>KJZ@0!UDB)$BmAS=cF7BFCPvao8F6#!KN6hTGaF;(}hKpzz~g~@wk5r31?tTG;b<Q=FDjqLZD@p1%%Wl|btzHZ${j>E#_aEU-ubBF)O#n`-n;|;WeF5F&2fFVSH)gZKPoBc8xqJGYHHvJg*<~Hjj*4C6I8P97BHUXR90&pJ>n*O-nUPOEfEW->!yGfOuM?Vc%l+@QUU^U6Jj;TwRZKR#DA;4u7_r5;$>O;<yGu73!UVNZHC~3*6t1=6VEqFVH!Do)8$XgZcq>n&{v@)1x@+XBuP#ABuMH72iYOt~EDcy=qU1OQK{xlx%G@q88amp%6^wMoyQ?tC_3XWMLgpW18^f7@oqlKXidVSNT{s%P}1t~;~23Xsl6Nq$S!-R0XrU>hUg%thcMVZjv$dk(b!^Q4a+t#{LVeklSwmZR`i_3<0T<4}Y*s>iG|KJc;t~Z$eVkCUj%b;TX?yhz|mQNqiM$E+5)%apC1Tsh{BE*?O=|m}Z3*-Uh=#s@7m&NG9|6j5Je^4X9?YL`%fztyAm5D(oR*#x7fX*g^_CI6yu&MS7nJZC9YS79v=}1c*bhKU}E?q3N*GuIXPN#E^%c$LSq&v_#hP4$2hE%mjbRaUz;m0K!kJ{1=`sR?7v>UoJiYOoo+$bp_b?aW<MJ;zu*9bRy&r``e03M+=0#>Lp&I>uG50l$`vqpQBsOE&wvIDRVV`we5_EW(2kcpHJU}F>Jo7kES3XH>#tE9W~E$5AERnjPYgV9S`(8n>>uA~vOSIDB8Rh2bOuB>-@*tC^8eHGT>qI9IE&+HW0x0L*>C1hv~(&T|#?+82eI^v6a4*IQeRD)bpYcXI@&iZULOID$uvF{>b3-cp>kL4!`$K!l<X^mMR+@&@Oxr=j-5_l2ca*KnEBbm|HNn>|%8rPISFcco@=X-?3e=MBkY6V!Q7k>K&I8f)Md4i<>qVJ|wJMGI_&y_r|KUmU(hek-~Xp^4>I8V{D4YxtOl6JD&EMD*{gm7s}#}zksQsql<`FX3^9&{vQ&~W%-yarpY($Wa-=gA45;w|J59Jxf82<c$6@dLdaATOThKTW-no_tkd@)+gbluGGC;g|7>tF7bi%yB#2zXPyfc%X0G*P*;dBzAZJPQ*sJMy}&`C)$qsZ$HX5)J!PSTSMjLAayzAMFC#p&EvLA-VDTSzE_>{Qi6zvyr$^05FKhdiif)+v0ZMFT2?0dBof>ME9p4W-1qY@Mhq+&MpWXT7nk02Xwd##>cW`*%}Q`c{5|(n2!&-Z^1WD;E>L=s1+=u<EFdEv^$Qfm$mppSgADxGnf1}_ETre@tfBdrkyL!yHVZ64qt9%JL7vT8@bek&0eD7HmcUr7wAX8>+?#t3*<b57^f1_tnb0Ds^~#fW&*jScvj_$*0-xgQg7)$yJ4hRgnI&|loleT2_zP-qw;s6U4@zVvzK-rT87XhZuk+sXf$+-?p4f>whD{@^0qz=!5Vy$bbI(%Ktt$Zsyjj#yYrS7e_0S_Q`yDqV)*w0PJ2%xnC8J)Fqm$3n)YmD`{EJM9DZH?E5(a?jnGNhMPL-#!?f<Y#Ihe~OtN4aiGksUG_>JD}h~`@_rq9Xf^b2z_GMnWht{KjeUpXa=^+N)?<@H#W4qOSAH~L#A>MAeG0DrUH<9}BAaF|w9>-z@BT9k}73Zo9fy|}ADCg_>P2=`lDUX{8&oV*L>fCQiZYqkfPaH*}!XXmW6t784l`8ScapOsZ}sNn)|WTZn)nPjmhi`<J<c1|}`kH!I1NNh-sl-+oWGk~m(nFpFXNS`WIEGWi6MiptPP&{4J;NlGVWmHR^db(NM;+Di0z1-|Nv6677{KCV~;!2S<?j;ICj*w)fDN{7H*M5!w(l=R#_h(D$1f^vNSHQ;>c)O@tUgKI<61Egb`$=@`{MQ>^wavE9^1dZ=Ui2(Hj;Sjx<0Vu=4G6_Qp-OeEMv*EqZs`X`tfW>Qt}d*N)6km7ea|_th}{r?JPyDQAAzM?%`pa^N%CWJ>adGfZRk5)oZ-%3)4zg+MCv1g8XL77oaYrVDC+gGsn84@hRElYIN0&zNTH03!2sy@1BZX(3jx@hu!%h=iL@)>$zsfizbo*?;Coq<LXtuoU=8p*>OL$U7z+40vNZV2AX7pIHeLoI@X6NaAm>Wp$SxF)nxZ)*3jfQhWCf!RMd)FS{7u4lEl+DWM{CpUPV*6fzwMD5OesFW40Q5z8pDlfP~3)5@%N2vJ)RTjVb>#}Y`k!MN4VOH&W6%Fy<c!nHh2{QJ30?H05P$xDlVU_?xB`}S?dHGOgUnc+`Vd+w%FRUW0s5&kId=heHjqV4Os|4%6GZk1K70AR)}su>^|X{6$M>gi~XJm3l)z$?$Ghsg`v=nb^4$frTo*~5vG*0LCO%K1f#|Yh>3G%DRh5Tii#vEY>Xz(9Yx*uMkiCS|Ncm_-i8k-0rPe63%q+g5JYB`0ohhWiUwobIdiBAiSj+;MidGn-3h}%v?5RVFEcKSYR5K_FA5&vZ@Y?zdGv_nNa?F3IBQ}*0u3Nkz@l&nI*G^Km=LA~<0zN)sa-i=|NO~Bdpa!DZQEy2%t5$EZmo-CypgTQX#_N}yE&9=FR>1&&^YMrf+W^MzIo40(fBta-?TBe65MDm`fz5S@^F0dt9g=4=jO}`wzt7x9AbW;g$rVd8cs4oBcrbO$bR~@um%^6wD||7&l*y`VOHzbA0hkQ@P=+i6+0`k(OJTu%HT<78<Z0MY1OG^gMT^X8AnwYyk}dg8BdHoomc+uW2RoS<3kL`J!W@-0)-<#BHv|e`!-z(9q+lgZvN?S2u6u_)!6LU5*va)Xi^ZU#Cy@w3{&6D!7AGV1O<oNh_Mg{&X)u=d6O>O!AO!^DjiYfh+olsA;y4AUJbSr3;|Lh0l#t(8^!1z$~{W7JQV9K^{K<r(l~lCq}rf}ZYW#=Rvn5d{NH9c_z&y1#JY0w;YQGb^!ksi#rSn}%6sWDVuU=%eI&b3{fN&3msSeWTH{Ikp=PjRnKZUXy55?TiC44u;Y^K^2aA^`43f`NYy?P{c8K9ldTx#A`5irRZNjs0RpLa?{s?mn*M*P$Y&VYQ_UEEGl{yV}#QA+sqY18i0tTWbrn;U&zzXhPN^}|EgBP8+aOtzK3*DPwr~+P%8&TtF&}^kN$RWehm4Df&Ai*fxc6A`;_l~=UhJJfZf?%T{NChuG?(FDES?Of00**SHc0!m_H?MGSqGYU>3)%i*5CF2^TDRht9mF9SQ433%Fw0soe)1?HqlHoAFh#a@X}ViW(^zAJ9$n&0j>lDM5uw!olRIlAxAA?G3mFE<9a#Bx5e|XdXdSp$Nn3F>4?5WW_RRYoDDRADcIoISE{Lk>w3?=7k-q&t#+u?NRAP^#@^UF=iIX_o9waC+2N#;}sTRjRAU%426!0`>)n|uY$xu@O%h9Sic(Kwk=abK14=Ujv7a&|U$Kgr)B#wVgMkUDI+*cxg6x`Tn`BDN$p*fRnB}%0&4>`&ZMnC%KMx-uy@XG|*6yoj~{ShD<LuFdhk=F@G7JQRfuK;XQk-k%+6SQ=o1!3#GQ8W~Ujz>q#p~}^3Y@R6)L>1oHQ;vv#{2UEDlN*ksbCN4SS|Cc>YQ*!Lr07senD;h6Hg_D_n%yufY+O;Q72&g<!R!*6d%CuhY@>co$0z0+t(rdWz%xd_{QzKtGuU#HIpkAK!TYOLqcx``(Wdxl#J5J4xE}zcEM=}ojwX`W*_V+m7K*gBD~-+HCP&P<ML835)#D=AnY`vE?L_6-u2gPZ1S!vU@f?gP3Yu7Y6|jx~O_A`ArFEQ5?=N)XZs}+Sd@rB)@n0nZ*dc!_i8B;%R>Ad^8m6rN2)}0BZd@QlC5MnkXl^5yF})x&@T#Z`fKF_cC&9{pwuLc3Gz%g1;N457$<`y_o0eLyGe|wmMoI-g%qqtb5usO=dGsuiZR`~k_$it*Io15i%ek*_w!HZmhFtI{+Pc|ojLRM$zR_JRw+=+2pmPlzD}2~iF=G>G6NB=?Nv^R^&qjT0h&vOi11SK=Q5A!2i^OrQ3N#8?#aN|HTMd_N2lLw|Q*9U8op<YlK5C#E@b#e53|HN3^P4p9o`DaH{T_t9GbGXnXc?FySa%+YTZpG(_y7I>>@XQWj~)wSpi!%0QiomY;CPJ5D_Y9R)?v6755PuM<$nzVXVO;rb{bS+2$2)igNC>yJGEgw)8ti<VF7a_8Ds;_xchO8a!kzhDPf`@sEOf6r2`Gd+Qo-?<U0rM7pm~j;<d)aJ*?cq9HpeDX5^A0x=K~PJ->l=M!9lxS#Bjpt0<l!T~f^w{VZ**64TmaHVk!^lC!r_YR*%12X<J?Toc<H+3e#EQh7WBbRKa>$$IJKN67P2*sn60Q0Mo0BDnl%Cz~g<YYqASBTDlV%%9@c-miC%0hA@BaN<riL<M?l*G=&p9}icqwP#@F=muFYctTeuXoSUg)01!R=n-J7O;D7(%I2vbW*cl+;62cbgC+iuM#4evW@WHgit$L*hv69Cfc>E2mTA!AxoeJ*xIGx8MG!{SxwL3-(r{FQJGE+})R1T@9)KI{Sgb7H7DLq`!H0+&y?l7m#z!HC?+{C(?CgZGd(H5|3L6f#`Q}CAg!COIe@3_5Y8BB|#uqA8cG&(bVx*YhH~)5)GKa0H3(pS^40jX{-af6CLX;&12`31$b7%ZUVQ>j#{4o~-M{`w4k6cT=Si5G;GLWqBBC!}SrtI#@o8*3HwejpXO^pyQ6@~{l>>B2w3YrPSN6Vl|YVw>%7UVw^ze{R4EJ@65OyjbC<c$YpJ{h@4N)%_7Y5SP8XA6er@&6dD>JlPI4L4DGyy6gDPoVENA*?REO=K~H6^O9M#%WfY9^52Z>|)c~F7>OoU2C2(21$r0m-9W3zt<4_D<zP-b3ej_Mm|WU%5mMXi@hXt5UxjPc95yRuoDl{vTL2&l`({m{=HiV@Zq)InGpWmo{k9+u8^!{TvGQ;_MUepVyjk|xJh4%x#TTc>6wPn6n^i$nRiw^4T&F;&*qGn&kEeJx|}18+)~Mo=#DJp<HMj3!a5Le(>?njB(mF@b?Q1>vKPkMD%23P1W9KVFSi`{HTylswxo~{2$9;qd)qFFAtbN_hcPFi^XZ=?GeJ;IR?b<FsW2c2Uo%v)o6U!yS!m%Y=!*^K0LlpwgI1*U3K1{1z_*e<WGC%&8sl4706LW7ixHj39RJxnRA4<;H0~g0$XeYh)7a>?%zB8AzHtbI*9cYM3r)HEzY&3e7M99WB5jL?9@8A7UFRX>%s5zYF0k;Y>Qbx;!Sa2tk0(Zy1;|!n0`u`rSyBD*RPSP8bAl~1vF*oJ9?L;KifOHyM3%{R#cGU20V5mW=R;x|ePgjgSEk9h91Qqyz|xA%TV%#Wo+W$WM(?hM-0=K><wXgWOdSfU#YQ=H$%f(AG{B)0YfQ%UuA@T}<A+!UaOkzkxEF3RauOQ1SX|wfBsY`jOCD1kZJ}j=;bb`b^r!6Nr_$U$Ig=4K|5(O^*~qCqdXgFVw#e-(pyelE3x>M*xn{<R0lU`zWE_XUL!YqK5XgpN+#fb_AFMEepv&wBFv0<6UKkk1)6cPC%QuH6v{cJnU@c7BAg!)aw9)X0lCN|do-Xlem0gp$^Wg0uCvgtqWYT(i2!D3$OnIu8l~rW}UNFl6-wfEp(7VltSl|d<KZd;sfFxe7^9H#nwl;tlg|1`kY$y$&C=?VvF&1%xC$>?Vx?lxqpFnj@`dZRWF^lc-eyq$AQ5jH+K5bEo1V`_4-w+j8*bUGy{B;Ui+SS^6o$R>Y7WFI0<2C1SYJ@vrQFN(@vNL6G%!=-d(!^RWb>~;~f$Kn6qD3TAk#F4RSI76tR)%(I%&(EltSCVW!BF(9FzVjIA2;FQ$)P^@0ppoR1f(ecpnDRLjeN@WNEmWnf8-w1uUSy#-_Hc?^qK#GUy}B_H7f#>xRppcnVFNyZ(K<Sz3eVUU}ZZg6iT;PY%8Y*eT$=VmSFUem=0*`Agej$I<9hx1{s999!aEt`1h;C<MM7w>b09ppXClJh2~VxF+ysj@uKiaW0N-P2)(%_&?3Yjwu+7^dJwy$uCe4CHNUTA$0?u|bP8#fV)Z^9HqMX<i`if2OCa>u$aCZAtfut;lLM~G{Vny{J`WJ6{*C3E85~|0>I*vDPb-6ANf^<4_6qG(gvgAh9BzMl7~xK7*>p(@GB?3n4|qR8@duB)4=q)+Pp9I;{ga>R4M^F-*jA+oGjPrYVU5gNR8p4I({7s#R%*HPBmbsl0^})VebSs9&f^X$rimmE5?O)ov3T&z^4O;HW7p)IG-^=@%*O2|4%($@BOu-rvAe#F0gaUHQ;)>^l!+jSqD&_#cp4y>2A-@1;W##+ENNe)hi8g&y0#1)z}6|3PEh}?;}@7MX>b)?RVXv@rG({Xwo$8<VMoMh8ONPE4YM8+5Bp9bR<}<kFBqROZcGJMWl3Ys;~qN6RR@8M<Vf}^?@L`4tKV=ukZs7~fXTrSVdoY7UUH1EewsY0eWBJ>by#oK;G%BEy6_S$-uZ4c`$PYI`i~F(y})f^qLgJIk4_PQ@o{HU#+FPTgtO|6<3p`5m6%45^6C2WM^n0Y6sx3ij_Ej&kYX^1chh`JNHb((XXns{@)Hm>(6=>rVyhgWiBB>Mqzg2JLinU1BES_YnOr`n_4_~h-uu2v=9qZ4pqLdU?n7Av64MtEOTdZ3pgHF6-yNh)s=T7Qk(KOBrNP4+=N(8>`U~XARWi%s>4Cz3z6K{Tau&Q<j}bA2vi9K-L-Du7G08{9&n__z*#1PUMCb6Fy~rDR)(}Qu6-f-Q0Ojz+sghMgCcR_dII0mxRtSZY&R@DrQG{g4I81LBuV*!GspQEaiQGv8Flf<^QOTfjfCA2kCQkBfg;7-Da83k4JB+FY$Y>ymQ9U;)AZUC#JCu+#4&<E<QHh^s8zz!jj<bO-5Yc-9-W0p`iGb4(HL@e>Av~0^b@wtl65*{%B`r~JZ}0~&aBt9^Rsh7K#y%KdyuPQ$l)4l<6y}2x#2*kJE5yQthtVGf9IY2VUv2FLRVM@=Mt96v4!OKCW84+FOsF<IoZr(?$(uNJnjr-ZF-BbmJ67ma%x2oDicgn@<vy-FE(1-m*myG!>V>4ECz!H&lWpT`)zV8TUCL&PF40ecrN3xpd~f&!X(6{yWhG`E;@)&puB6;x{dieoKca|SN?24zM*OCkPghw4r!8W$phYX+>Z(N_)*h{-ex`J_xT%wD$9XB{sG`UErPNla4e7*LTy52%4;pm88fI!wlJi-QO{8B`WeNn$HB$&sngf(uIL=fmIUeb>b*gLy$7!rn;-!reyIWZpJC)#3!G_O^!|k8xEy@c`y2WGHo_TQn{-3EH!D00oD%_@jqrIiTD#}qxUD7~7zSuFOmEm`66Y5(69QOkRcAp&UW9O`#L3;}{$et}MsG(k@sVUy1Yud>U33Y|b;>aAao%OPu>!>9NaZEA9fK}NoMAf^MBZ;~=uMDbA)zNLY5#iYQs&Nyq3?yQsOgSOCdOJP}gLRZjI|ISmNvV@8rS8R)y2GZ_g;M6{gxi~er0~N3+Y<l|pIu7z^3<H6;{mqmBX5^a3YQVbTj=^1N%1(Zc6r;kQF(gITf-*Pr&bo#??d@3Q2g7qd#SpOR1fPmt0qE>PayX%Krb(<J%8t4c*$C<<WS*fdT!^b$Z*ae3~P!dXg}a3V2&}R$D9oNB3bm?t3qjp-hzVNl*NG%>X5^n*Mo%2>O9SD5l)t<)jD}%RVyO?%e3QL7GWhmZ6u2363ZN_2yHlRAyZoGh#CBP+mE*+!9y>^Adc^NZF`Mp@3ygS?MN9CQEy!E3LOHeUKj<Nv<lKN7D0JTt0^rj7TPhDZaB#Rp(ru;RQO(6fHq3QL<KN`t85{!9KZuupfH0-MaRdO;$B7oXH+5?TRp<Cu{jsca67PF6soM{L9!v=7U#w4BEN`CfU#`GCs=iE2?<&6nDJ08{e<<vihInzO#}-XK`#ZC=Tf&MVET6>x{8D{4*CCevK$}ic?nM;srbv5Z$5s8;fg55;SY=dranuZvji0SBJ^m~a||B}QS6)fVB+S28SK({wO$_()+D^Wjmb*6Nfe@oJd{QNjWmHha#cH_>^w_8D7)c|$TR&FAmdggCGzh6SchU{-Rho)1ud3V)Rz^#max<Q#c#PAZPL52f0#o2?R;KKIrPqH8nw+Dwa3bd?>7O0NW5o%@64b^hk_<>+yEFxfqdBD{HjeMNNEWjtGS<MHD<7|I5Jb^CL~czFSKy=SGI97z);3RKM;W<G7);(hErqLlD`OQg^a`BYP{x`GoGR0KP4vDHR=30MvAW=Ork5gRn6%IdI8?8(LzUZcYwI?EiIO%cr_hObf%|*ghquN^G?*4_PcZc6Acs_oo0%8%4a6puar*g?Dl)CwtJsjr?6is<UW@H*{@^(J$4WTU;_4kEkfd|8hcIQVWwfbjS`HC7#d3%1qCp;Dn+ZOW-pk6MqwoL?2vuUUTDTow(1-kjQRHi5=h9T5!QV=Fej2ZH>vp1(VY?uq*dJYP7PB4JLKnoP<1q@e7N!am~?JG*7x@CP++}(`u^LF_Uv%hCoez@&LrPWLNoALH5>3ca?0pB?Nm6qs!3-{Lg-?J7{hG?al!{~<!XdFQad#inj+I-%uL_5yElR4l;g|{FUmLZ{k@qygGLL48R%}1LtLBH9=;ei9<2=#ENKl9v<Xa(c|e_N?oY$DbXN;T_=l9J(b2cADkRnVDHhjMr$Q6-Xp3uSL2jGLWdN}*_McqbGGpt}I9;Xm_n4Nk*G4q?SuW{*qFd=%OjJHo>92gj!uz|+5Q5j%V40Eb!uKZ$H3SGRCwh#=mi=-xhR1P&<FY6e%!{Kum7)AJ#b6wjc!Fid%EV6pH<SiSBCThj2_$*j*wbmAW*~Xb)_)nEINf2!Y?sCemi>t?@monF{o;fxm76e%QJ{tmV^zvKQGZuj-e+)SF3^(F_8z*UO%>In)Xu;|>hga*5Em{TTl$r+1yq5Bom=fF_3g=IwB=h=tu_2WBLgrp+X3k<C^-Zw2fZN|Ad1?Qu2q7LFGPBtpmSTuJb=t_iM)yP%&3P8HZw181jE;ZsUglXA#QfEWmP~7fe86mR9{w%r=N#Cd5utO>iiZOj;!?+<H($~MRWtsS7$PyBb9>w?(KsdfLM7z_&j-MLCRi}1|)|+Vm%oQG*fvVpX|Gu0TiGU0aH(j240t~y0+}?yzlCAJ4%V=z~{g8<EuYZ#r5NNl{_J`dqucn(L(R0u`dM%NbO>WakogM8WKSvd#ona2aOc90648|Ey|Y<iO;78#%FbbK#qV$^)?zQ7SU+zq|=%j&$Qi@!M4gg$b=oQ3N@kL>*+#eh1;%PR!W~yfT*PgurgkMt^7aP^Hv#-r{c+aHyUenK)AZu;Ooaz;%l0Z66c$b&-homjBPk<(sw0Cc+g^2+tJ3@K^{dJ#bb2JF4K6eztDp|fiZ<RJ59F;e^i{BK)7}h8v$U~KxfcA$f^+^5NFzQIfSm)8*O-5aAsFG=EcSsjiN}J75&NIYFG~!jczK29~fdsC^@6FxbtAcF$(ILxvxGWF<HP?6iQ%yxl8O?M^>LFa7v8)vJy5V+f!J>a-dlR*iUac4lV7Ba&Hn%URywPHi!CEkV4?A71hcG4{GR$3MnDA?lM!nOXM*b!ds@y+DMJ4s8cnwB~*+>@OuuG0KnhfkA`s&i>@z|CJFrXEo=xN%E_O`txNTzE^1kJsKwAM1K~w<oO*y~L{w27P_*)>{TJ;%V`^_wPwGRJtZQ_2MC&NpsO3C&YoeN+Zz1?U(EEQBfl+r17)+}$EH#aSjR|+{6g$xjvdl7BphV+=MCc2O*+y(L@P&%2#;hRduOMx%&2pI&ss<_O9f}4PwG1?6KIu~p)s%Oc0bTcu6Oo|YxM}32*#f=Jb(ih^r4%ItHMyKBtc!O1M{<#Xq#)DfD21}#f=Jfv{w^?Eo}dgcIKHsza7az<BW*3VylNmp)+<tQL<B^nSw(jJ+B~6?lQL#0b_Q*iv;Xy^fdMZPEJ4jiRMbXDfb_FiZYqUJk9LR>b7W>1zN&eipC)o)hR{wEgwcX<Ve^4$X$>(Es%>JFXTxKyCQI+H(pfy+{a8AbyJU$~#z$~Tr3W1}^dUmM6`=-1G~~qvY9jlB2tK0o?F5U<xEd74uI`M%&HSB=|IcHOs0?txd(|5-;Vh0ON|N%jI^|iLatm;=^Ww4O-;4|4{bOfqWi${W(Ap!Im#s3N>cMeJD(!kfT1h#9z(iIi=@5j0HyJnQ2i@HSn)FZe+O#TehN1GftA_5EH1KGvn!`QE@m}So3R24k6y~7seI^w^zFHSVct~8YlSFdkXa5R&qsjr9aPGT8>V#mY$4l0+&3`E)L^HSZc+kdCac9>|nAS@s<CdW<MJA4}UV`^zhm2!Wb524uKpI=@0#EQRv|AcRqgSV3FxXW9sa&xxfzsoPf|H&~FDQeLm=5=@P9srXSv1~@4g=n@CVYcujJ4cugp%8qBMY)ehC{i*n0e`mniQovjJ&~haT!tea($v3kKWzWm{vR~-ARj6w!$KmpcoM8m<B!|SEsC<XGIfCq)0h5JBbu%-)f;-_7v<44MKYYRADOyJX`CY<*^iWUj|=wc6f~T9oUF6E;c#>5H@TXvi2!*Nnlml=*Ka$e+h&p&Z<d+;0`K@F+di7VR$ro%fVAb^UMD~Yu?RgEhAlr;oM>VzzuLdve+~#eTc|mYWhqx4ZOMYM7L{ULusSCN`8&fIj4P5@~|34RhEcnddeV)Q)aZ6J`mC{wSe~7DU6^2-^doQ{J_eRko7+K8j>*1rN;!N2%Wd<;gk3}*#U7DZ=cfuGhlO4Uxd85uy>WtFo_@fH$2*g`X>x*M{0fJJ}*pI0}6ZCA+lSM*%9ph=TYM(Yg?1$aO9>{mJqC+RccmLmI$_D{*gkBfQk$?O^d0eY3q^t+dY&{H~VNKxIG-sfj5wl-L&X4T_nU^r}$(j+yT91`!^8LT(o5f;SK0@9;ZC|H4PcUHw003a&82n+zO>_0+iN2*v^J8`=migg7q8da~h9}`;LMPFOm<HM?vtL4X{$lFi%w>J+UwQ|6x4Eo35?r06MQCacOr`)&LojDHvW@J39&qe?aK_qxr(KW9|(otKbEL$3L*SNM)*syfBatoyhusA_d^4YC5pSI4=`VZf#?<DLkD(%GG8?-y6CL@C}`XOa$n?oryR;#^d9%g$$Ls@u*oE2*6{nfyhH*zE%`+5T@QVS<pr8k;!v%bBQ<b+R_}-uY8$&MPA7Gy@%}ns9_8C<VBlsag2%Hc<v70zy^dspDu>9V0(XpX_4NX{+CTkN0sgjTUhv7PEL5m<E?tQcUf@<n}J_Sc~Oz>v8fWa@N4aszx5kjdK+$OfF;t;Ie4-2V2~`K+LygQ0Y#^H9O-{JAZ&!)XF%0T;h;*17RE*4p8ZX+>w-GB?@O0c7IZ9}EE9npt0LXGM9Nr>I8tl5typ8`5?Tr_p_1h4K&5_(yU&eb&P7;*z8+$=q;Z}Zi=({iRycC+Yp3xJp33MiD#NR6iz2U4yTp`E70Ov|Q^JSsk+S_I0h)WI?X#K_?sqO<1%_bqj5qimoO5~tiAO75U7Hw&I!aO?77##m>I(ID$f=A;E(7c^5v>IxV}wN15r<eEOw0lQKk;b|CAA@ds@iHE7jp3Jb34=28SM2RaNn;9B0S3&vI&jbF_aV&2n-TqHhLp*!U?|bn-ag*76U3#MHLTZ8omd@T#{I|+d@7l3d0?=ctV73=|r{`z)P8XC>GBCa3HIN&CVQ~Z!=tLd%?$&Tn|C!yo1vGAYo9%v9GO?>)q%T1q6z@05E}LwP=9fMtn>>o!fV`C{lUpdMKbauXZ6s#$asaLSeMaLcN+D6i?hmPJ94mg;U6l@L*DRR_Lq`%?W$z+5^$$rzApR)0kdj)T*Gh26Bdr1FD!w<`x{wD#Yq%)du5uGM0s;61YN8WQm2E&O_!0k2O=ZBKQ9p<mN5-%Z(P}b?%~2Iwy1a02b+laHt@ScQ6kuy_sqKaxvMcybAdYoi?~VQxPk%+g`0(exyRxHGvQKZ#~d4krrmGX3ACa>-j}m(@)jvhb0tPQ@8O=$}x(^^dttz0=PTU1q5V>kmL%SU!px;4-1v>OV6cXE+tH-S28CikzhLxWzgh_;tuRmi&{h46y0$^MVGir*p?^^k#itB#Tk%%|1Xp0wO^tsManU7D1`*Us3C2$_*8kZD8tj9<p3EEX+NKX<S{DxyS%?`<+3@M#=or2uBdz1hQ4s>Ka*inIm#7Y-Gk<c_G7P=6~JylAoH892D33ZTlPpF5aKWz<iMK1lwoK{@OdGS|Mh5{)!73`0@*f=+Esm#V!Ee{ghMonwa*&!!4Laex#?#G$B_lArLEkP4X_#-h{?1-SWXsz!-cm^LqkIJuPji1zSklx30e23mETC)G}6W2`Q0A$uxL~cRhdcm%W4j{FH0*nm=noq?o(lUAI5<ki?EKq<%kxr%^l1AZ7A<HhMWVudTkF?>qAPoJik@dm!ko=0qBK2D2};CVBpNqD#rU`ecWfjlt61m*P7QhHVHXp9Af1$`t=Ejo@cJU7&PXp#)N3d+<ve*7~F+9Yrog%yQ`oK6yW<0QcE!6K&#GpO>aY&-0CtEWKH4=MT!wgQlz>a#f(a~#yOWgqoNsVn}Za>YC9DO>*~ZK^BP}Nt-yQCk>VnUQ`i@Tn$YIm?*HUGFbl;fIBbtr%bll58K#sSw9ecldlFj}^`GfgD$v77XlVjXw`pnDIZXLzx^4bPIF53PcXsIpVvqiNTrp$ANmIjyE+3)bG+wLqWWzG_!_Z2Y{lHH9Vb^f8I7%g$QSO;^4(%zj+-$_f4!I7PPFI68Hn;%SPlPxaejC1jJ+MQ)9WUB%SXlts-ESzT5O4nmKkFlAde*8=EA<LR%m$ntx`kaN%6^mCvgWZX-+<FUZEt%q6R3@vsCz+6v=<Jd+Q-Um=p2H(yQ(#4pIUNVux1OjI>-hkJe=#kE5bDC)6-Wa1fXG2vWYWKZ`fC-l8f$vN<7sAX{rwoThynI#bxafXr?PwNo!;LA6m@J2R6_<m-4wC6H^b?_<UA5Y<uZ=jve86_O?_ceV(US^NJ}R1x_4fqB5dJrLe->L8fsEdC_e!XTs=kY#Ll!6A=923+ao4g#zI57?zM)u}bF+NM>0E&7PLk(B|^ihYltRlzc+@lRxnn0wuTqe#$O#)>E%Ma=ys<2N-xkiT9D_yuSt$-NNJ(KCDD6XEZ_(%(i-sb~uN}rQE#2)?GoLoi2dV;W_WbE}B+RivjOxQM>l0Zywk!)Mg9GtYk9tW}mZWleK0UdIjn<V_pVfn36QqKu-43yr8tE<$Gc%iK_m`=`7~Q3t`qniB-3ogSd_bwi4%kPH`$cA#B`2BIE*Zmb|r%J^3j3l^nNe3kJl$vD1ODV<UxZSd}jvGgMf_I=$>0TI0}NUJrH0lOLg)snsDCAX**+V+E$(P2a%b>8b_$6D=nBT^N2XEM?|0a({4XTgI;@g1o)(D}4pI0qIpBMV+g#EPWw6D?iHFV);sVv4aazkT>kNWntWKeNC9bF(D@?++-Wbl?BW=7eRZd%2K1s^L=r9Oq`}s3|93$TZC5lC^&w`8Os4^1yQ&T<zLoHka6=}<uVZ~6MO}SITeJ9$_V*~ZAL?g$+%Bxgth0Aa~#Xt=<Gw$CB?Bhid(9GN>TJfNvqHw7>Q*AOaor^5}ARTjz6rRZrG*?CAqP=i^}~OFC(fx?v**jxkxaVLKqq7y-my*4mgv;6pTcJI);*i!=*3^5cKfIP&uC32vyiy^o=b5^Q0+>P2Uo$2w*dCk$Q{Sh!_jQBw=za3n^N|C(Yy$iZ(OuBr;Z$v^Jfvmg`X8hde4;UAb_`%*)t~i)4LD#keuq=<UT-%?fTe7CA{6MJ!j9o8Y3g=Q`dNDY~MNWN5hgU$~-=qaeX5!mwG^HoDN(TS`V@9D>_bbT&8IaoE4uzi)~bGA1Q6Y`#Q_Org|tR|rRm&yTq6Z+yMAPbtHB2VEA!a7ws02@}=r{K}aoi=^%W-NA2xSWe{?g3}x2@rLhTE+M9_A7Rqd5Mk^k6g{QJEL&uE74sh~&M?9g^$RLykz)(qMxZc~L2N?;Q?liR^9ruJo3zD*qA2KTd3?+TW?_LiEUTeccnlH8f3kXdhpjN<J(+<qmt?;KL75&oIv-333GQdULiY+;|D%Lv2Z397a0kg~l@!N7M=GOx`v+u&?e+m0)VCCNCB+AV3$w_F;4|yEP?9e8EPv878yA()upM`l5hT89i-U8B_Uu=3Cg0mNFR9s=YIw2kh>0zPQ<2p9=6*#Bd$vKOPk_eUF-vUP(>xqmIv(~&XG5r$csFK`1VdzA5AuTpTAZ5<ORrI-NJs+rAXOGybMZSIf`eGaZL$&{i*OI+6c9|aBN<6S_aepw^LA3rL}a(ZdrV|a)7AaC<M)uJ_7swn2D0Zpa5TX0@BLVaz3sBFgC^YK^Jmb<@Jnqd=vD*c2e0+U&?4BGsA%O(ji19Z1k7NiwAZJ0kiH0!&Go<3pL+n*G=h0CXTw$(DPb$gm_y1DOoDq`C)3i51sz2M%87Y|xSh5p>s3NY59&OM1n?e&-!iaAJbfGviCS9UFHU=)-ax1ljQ*94Wl7v=@>jCFMEll7sQW^H!d&m7igy(t?*^H!375z$uN<k&T@L>w2es-(h?OOkY@$gCtJIZRbry2nsIT;qNt^%lbgGaA!RWh292zl@6e=l^3!)^UwQ5;mJwXYjvH5rK$DKprn@EW4Da;CFbCY^H*QJIKpXP{q12KSp`K`PPqYUd*R^m?8sfQELgY6JRB&~T=c82|zY?3PFm?&L}ePWF&lfxKW5O(1lR4^C9O*@IhYr*dq8P=w0)O=7As`RO*&<mR!p}vr6V8^gl7>}e`uzi7oe&ES}h_s#MrVhFoDZIv~<DV`N94FDFC|@OhlunF(bTua%nI0vHG?F9hI0+mGOhMFlq>ipm`|QfeFF{yRR&8r5WZ)8fKj3Am{bl0Dl$ULC&nf>w3k_zES?RnQiFE^Ree>@4^FP5lcB764w#($Ei;mKK$Fxwq;kC^$_$_Pt#7tG9#Z%f;V-ED2HQ2&;+cQ2*GSfq>7VPsJ);hoIWTJdITMEybCF@BHSg%%oAvzeDB4MGJYNzb#&$08k2`i~tQ2_N>jo^QWjPnE!WBCdHRrNWoy&~8_GR=~i46L(1w>RASA^vABDo{s1?y)ZxXnqJ{&r7YQwLF?aq_^KQ7Eoq-1M(%V2W-<2HbMi(3xhnwO-b6?XqUL3N%wRT(sGNFsGn#078?^#Y*q^tmKXhNpdhgzK6m0Rh5!LlGsvR}(OF-T8>RJN=xBaU%$~6%zz=O{(opPBZRvWW!xvqroN!=~Z|f%aLqqMBZW{@GiF%J^967&?d?1cyD6{F-b!7yIXpcZ}8^{AUkkXawLiT_n!S@Ua2%^k90k1;B2trbO@DK~HKmwV^A7Ljx;zxKV6fM^*1J_d}3T|wDgMwOLGAMJh*)2d-uyPTr)0n+#HkkuOs5wwsua#%en{rn@{+_Jh8nl>fa>~jKUhmlVv!U?KZGUu>*A~3@w~!&~*4YQ`{YA$tyLZqmIZ_8U1VcH`?5qu+sH-)uoQ<%8HgXWGx(+5=)3g33RnBD~rh`{zS>NHQ*~&m8CGRotY82>BqWXKT94XeS?wr`ngQhnze`EJFjt8MwuIpdBA}q*_89Ed>HW4wGwJPc9lH~6|_BJr6!A<MubcJ?dh*^;7aefQ{eh~8xdh*EV-mdy7`U&+R-y$q#$?hE0_kK;HazU<13J*R$oG#Sm0w+}VcN=-`dx@uC>w(l(-oA~OjqYKt+tqDjPhC%{xVJ8eu{elI|F*)tTqOeGfY2{17;|;4<`3Q;ELPb=lXh|Euh`w2d}5gxd=$77b#)#AhQ<@#ibY${IL9Sr=0s6>zT1!j&qEaTCZ7m|+=1&)BqG7QFU&jlCJFhSizog%^62ggV|vuHlmT`8ABV#gs9zlPOKho+_1-ts8V5;Y-(|Vg0yRmH-Bhx<TBiZhC|P?W!7nzw94++aPI3VEmCT`~f+lztaD}olekRi@sslEd8?lPLbVcx|1Tr=@>F>TWOqlYp5*w$!M=7a;qExAXIB6sd7q%2cVuI}KPo^-K<j<GscpZ>9tL!wh>aLEfQ9QOmlfKi&AcL{zmV6W7?hSHqb98V_T_5V$dOWaFwb6!-)0LQhL0<Cf%JKYHMlGQ3EEGUA$CKS?8o!R1a7f*d*aP?_QLZpBZ6}?2u)9FE`SzfkS6bJ}Ez(l}i2lLzuKeFDwfCz|hGuwJY}NtjbReKIuhmDkN>=Szz+?!UaeHaj18ZK%ab3x^?;X{V$dUg>xFaM%xCuTjLWVPKa}ijRzh~f%ZmgL<Wl}E8K~H^CS;xqWHT0BpfK#MiyYcH3rd-u(S#vbJ3DS^R$kM<{K286QpN_HfLlMLzT$069bitX~&<K>qZp{73PKFoQ&9-uZs3jOHLJhQee}?*3sQP>az+Qzimn=|alaTl7vb~|PW0=HxS{?_|Dv{?gr3+`grr-y)1b+k+({Sx&vwC4uvirt*Ved7Le~pwjD?1EiLXXSzoaf>T!&qf?-P<<eQEj1j?P+|tr@nW|#HT@0J6|42=#<AyQ`7k@sd?NbxTR0i5@yt=?LbpipPvE}NJ$S6Jx8ccospc-x+U{YD?aLWr-jV{4W#9i%FqwU{#|s4TT%Fh@p2{BxDK#MNa3`P-v~$pm+<y<QsRJ~sRw54CAx5M!2NL#fSQeb{mba<?#6?;hYu4~6XoMQcK!fE%>e55mjWk%23x-Pow2b|scS(7qvZUlVRhxMYAK5@b+XzhZY5Zu0$2<XPf1N=g=vHr6)NihfsqEGB=zepr+)YrHwjf@6F`#u82b>YdiNsO)$07{X8>|?o&VMWwfRY<g`t&G{yGYf$d^c|>_VINX(F?MC!|^8owoo6Je(3=&qs%!alXR`xpHE>J$}J*JmA4~ACK@~m}bJQ@VK7fJ{*vzG^>m_?kbIs|F;7ds#88!5^^2)?79|KU3eCNb;#3VT^e*}tsaplsTNFUR9F=Gq;sp*S=$6}Rzz4F%y~d?6bKlD;aLt`*=d51cM=Ud$fk=rr`$*u_~4n40^~i-Ll|k%85Pd)K43+OZMy_Kv%~h%oStrr1c6v_nKxogMJKM83<+l*MXuFELY<k1JUh;iQyT>Q+Bqf<q!+?Wo6l9K(J8uRrUB`RhbgnDw$g8fI@2?jaK)Qe!Q@*MjSc<)NhLlzJS&J;Sf3bsl}xai%PKWDiF@-`9Kl#a|J9RIC!MlyvMYq9sTkh0s$PlRXqILVM`hxk;YO1C(J84y87U&Cj*wga?`NSeSdUB9j|(|c%CjT5uA*mV8^rvl4J+@{&OUmI{T%ToyshSHsjf!A&altsM*wMe^1RWlFViAy2d!0)#Yc>ttV_ERNSuMyZ6ODM@sP3ftM)Q3{Z_Do;-*%gr!t_G(F#cC6_rLLe`yya+VCJ4zopxkp{G&YQsUsU#iT@+78lYKVNP8;D}aW`V6o){ZpU2Gwhji}s!N)*?owDl#wUbsB4Y{nMFvaCZLsoes#gRrA}<MyX_nYVVRZ`IA+%HE&@Ixi89+k)uI8ewjyR%hGdH`XgcC&j8qG#`r7oAhY$Q1xdJ|<pZ6DZb4Hk$Xv)vaB`-g5+9Nf^O!MvO+eOSg?gbm1E%O}TpXgLr`17W{Xi0iE2OOHp2C1OlgTDIOdbS=NtlC^5~evcT@NL>v&)yJ!{aY_TPXRATLf1LW+Y%eqAI!emJv~iY!AWrXRU-%Ehk<P}ual!>Xim2vl^xrOLhfl1JWZru>G^)e@Tz5G9kE@tSl$V*y0bp@}`=3(?r-&~?^|Kb>*2*$#mBIyBoE+taqr<eRIqcLRcPJqmjn#dgE(PVl6^G|N<`XXH<_UD23e%;$EI#qH4+y&>4-K&V$eR&R8t$KHt->U{13N@S!Z^L6MQn2m<`rnZbW>BSaR3Ex?F7SHz~v0H0SE$xm0jN+)H?S>DkhRPHZke0xx>6>Kv3db;C<$p)#9uhIB)eOBuO{fuLgO|xuazdJWVF6reGTRmIm4HQMEn^_MXiVcq68%NFkZbgqcUmapfRFvwq0LnweNu*>~^wLDTZYXV66KnK5&Zpm|$-9=uq?1S*RO`~@a1s;`$8VDF+qsa?0S3Iy9pX1EVY8i~9V7Q43+(?Y%N&Z~aSm-UB{>7Z-0CS4xPg_M-l;Dsmn1K>4}xNt+tKD2M<!R_1n|HeimI?9zKvHk+QwLLkjT7D2)HLz4TQd@yze}M&aste!j(SAJbnK1dOTph^ue|_B$E=`TN(zNZPr)B{+(@=_vAuWyyCVO(2+GwR;0pEtk@)+nzd<IrS_W>MYc7uFE8NbbhKaoP=j^lSIY$K%x!b3p*PJ->EteAkS?RuI)^;6yl+`<sq`@+x==-gr!f)}L}(R|uBYrrq5pd={RJ@1tUA<kqDc4i~Cf5^i*Cjgk*%8Adf!lCrBm}GDD4sMDvWIs;I8OSb$%Nw^AHD(O~?$r>!A5*I7+ojs8L31E1m?<oph2o>WN#l#jHT<}V$3rlJ2FETn4Rlw<gEF~O01eWpr-|Xa8_Ry>)m~d)Ix>n0>&`IVoh6882d7J{f2rP^sP~CAa}^qjy8Ue3c}U<UFSJJ-!l$i8{DhT_HE8^LL@{Tp`^VGwC9oo}R^eW7Sb8gP@TV)%BPqD1QTt^aJi=0{GgNI-W!Ii%D9*KU@oab-08wVds{!V$=BW*A$+be0F}w}Iz>3ue6v3=RAZnPXh-?SnCC;NCk>E+!%X={Xg$o!fBd4jF1<^)o*g+VCD8$YCh%^jou71FH{3@MRM6fiPZ1D!D(rrCGPc##Woe*sy(Or!oCec1g^e53L0Sy8Na)nW+)Of1P{PYbYMa`v5y=ef1k|72hU~?Qx+f^ohHy1n|*%FZ8R#}g<L04e+_FM*;?{Y2tql7=^=G~6t7tVYzGm6bEtn7C-ZlHq&lrS5W`h%S&!CeOH|AUq+uPia=zWNdK1GIP_8i0yeeaJw3a#e;RV7+t#UBHXXD>FF*#bg@>zt~B%g9ZXChdR)fHTG4HaVM|6o9IPSdTW3XAhN|o1BapT@D@$#Qy8x!TW$dhNKSsspgC3<OZT%XtUZepTn>$z4wBmgT%iKs1u^3=$sq3MUKI`(?`TcY$cGKzIXN@USgw?1AJ7^28thOaEuQ3sWb@-}kygOtr`JR>Ahtq_fyv1LaL%-pip{<_n12LioR(mFytV|ad!^jkhyKy+mW83_^X7_sF|4*NK^;NNd*NIZuk~6#GP~y}G8LH~1O&i@9y~CR+F+GH(&Y7?OCiBY2A0U?e5|KyHp(<vV?&U%%xD224yep-S_+lu{W^AF=v^SQR?9YsJZrjsHN5i`Z@L|N?^;A_-|at&YBy7R26EDiu5fPm4qwDBUo>u_G#02KvrrHSgRfPT!IFXM@W=GqQJ-)7x$y2F`*d&rP-xkIO}qu6S#TQqFHS^ffF^!#($_!e2x`UoF=wO5o(4(-IlqZiu^V-q7@4WtudY4FdZU0{6-G&wO>qiiT&%~uC5gu4W$Q?C4bkbEHFE5*+Y@KZGze;5Z;)$fX($HyBFHG4Xsre;=m0;~B!@w{xT53Zz+Oka;5S^DxE(8!6G}0i_#jCa*~PoTW(8H+*sAPeQNF1~Wajxq1^K-|P!M%NKh7O_F#39Bz0#y2&dj_f=LzArVBqn6uQ9L3o+Tb3k+bM{I}o(gV3)jb4CHXz1{|PeZ`N-Sl8M8m^x!Ido5AXIkWebE?Ov`;IwdQ(C2p;Y;_Rdt-|5%3k>&PrkAF%xN?rEyUDE{)`fmSUDPD??Yijh%nZdx+GQfXGyyV0i#Vr#owOILjnEcxoS6DH`XN);WOTia{eBDs+&q$4ndjpMjw*;8M!+r;ntbc?g;H?F|ArcHMq~#Cw-|1B00IW$LTFaSMNe0;kUil%yKygi~$SQJC7*d@M(Psf5mTQ`>d)E~}ZB9Rp4qu`R0da3Eff(T|IR{^Mle7cX`&Uz`XDPv!O`;LPMa8TWuk!WeQ*{AS?K_~9yx*)$3L)-c;+EfBj<eMg13i?Q|NUJn@f)2{ukfzNJLkcxt|_SGAsVsmaZC7%Y7s(0rqV~j2F9l2D8$z8A_`Hmxc`<406*augCt%{e1L<5@E6oTQGu=Gd6p?!TPxMM2@v*qwwNfz6Jw8S^$G!5e!hmS{Q~z%(?6X(Cx2_Bb!)V9huc@)ZMRd$-j)=VBYO%Eca(2vc7nc8%Lg8xvPhaCnexkV^I6#`iPA-9<94BqsqrJWED3fXG>0|u<V|dz&P}#6B;&yN!gjnI?61)JvDld0LBf^Nzbe<@YD^2BgYVeTO&<UoT#C)=L#oS*MJ>hx?Blm;3^2^BpK0_&T33#AQgE$FYO<Cao8n_9;eGwiCUTBdLGS^7a9ui)k(TlU?{jV#r(tRaj?lHKS*$L)HIeb;_ZE%jcVsv;CKUd^<iz5S@Fq-2{IgPc-hyRcv01aeY?L!#wFMA9l1o!N71?W+8>kf=G4KTQXNMZ8<6>cHXQumwRTWM3Tm*aY;LJD+<)&q`ZPnJ@g~gZQa^_X6nG!GDQSRZuxHKlhmsJC;;<L9;(9DXgnsN&{V4;#lDW*P60s|J2e*?`1(};4|q3zfs08*&N8g;2O?Zt8#GJc1d*v@;`vjpJqIhP4bb3KwZ-ziT{b>xrwOYzG0UaYA^U@?;l)0mYa(9Mg=Z}}^A(jXSP`8^dzdqR)`P4WT2%AT_n#X8Q&D+vv|OE6J~Cy5d#T5g@QrNt>*k`M!ota!8onspYZIH=aSs5n2qViV_ad=Vbk8UroXz`+#xcF<#$qhCN}YNXF8pGheKC=P*$4JGAil)dPceTs>)1U7k{P8V0V@}NLG?$HqijrO0?0D6>qp}Ej8oUDWdBWaYZbwi}wn>I*4i+C+K;~k3)q&yQ>Efgx%jHr=uAG@IA-VK`oJ%9w|B+WA_5@Sn@GWgh-!j=akt#ChR2!+Sfge$&%6t*0_T8w#;Wsa^NpZbYd4H&8@u+e?Dyg6&8PZ5TMdt115X=acsRH1Q@u`oolRe-GU1~lP>D^UPQX&oMWF)QtY=$%D?mI@am@bFR@7MM|w;#FPGW!(^Obe(@ezx;2OoJw%@{<cvng{Auy<wg+YEModHX@iD(MhjvP_{!!+1?c`h8A-2Rm{mS>Ki<=HLi^l~!|IU34Z0olC_*)C1?2$X3eG=?CeE0J`$4Av{uPI|APx6H4XZ0sjeN(Jamn>ZO?Oh2uXBm#uyqT%i(~pijzN|&6R-w-u74Gp*sSjB+Z8l^RS=CCU$KWTIMMY`_%kD-zR?4=%b>R@5?6QncfkMrO;o0Q&O2lPQ9rWsaC1S{J~S8{yQx!WAI!&57b-ane6cCQSe^(<>727S9F##$%O(gV{D~CzhE4!3WCTP!2pjV>>+Lx^@)=^phZF}zS@|00rBf5z6h+XcxRv1>Tc(zmGma@>cc+@?rDaHo--br5gl<3?%UKFIP_1O;Qi2d`soV)avEUbMMN%Rfc<Ts|SjOcDqNZIV0nV9JuGN&@CZLX52J`tt0&9B~2DZ#YNXs4WEyxmH+Ynj_d7LQ5s|*t7J5z#<fo0j_pa1rf4P-oLd}}bQFA-@2?HLhbD-BPk!gvAUG9X2Eh;rc_6=zc!@HJO)5HNgWQ%?1HtY)}@g66;LJW_;Bh}yzK^(po>btA}ojFynUknYI>_#hQP23&>0Q?{>3Lj^UfDEEbtNQ;`Lr`C|%)m2_B1i}Z7HU<w^05O<0U2Pj;)N0E_OxDt$hy4bbEE`F=KGrZ8`E5EdWx5U>(i{g^O9n;=1wiz)kTt+m3?LFHa?W-h%_eK{nO*WdNQ~EiUV)x%xPjT!&JEov+juyaGf&G2C+3vs7Y*k34XR(PlF~w&>W)%imI*rA`8y%E`<mFT<)<XkHS8y9p&fnVb@HH=)+!TKC-@~Pr=x%v1e<rfegmI{ELI3{hrT|-l0uNRd#c&uvx@Ex|1_c7$~q=mCE1h%6#M6xre$gv-`}dx<h!+nZUTNU<swU)B#vz5N+d)ld-&tkZDOc$W<vN*3*tFM?2H+a4UF`H5FCWNAQ{{ZVGM1QSr*AuqGlH`vei^sqF9-vnk17jb}gnMR{MgXF=+TqeHF9Yhopkud&Q6$xiwr}1XyzNXmbfZ?ap7j`i{};-Jq}ZTR~eD3hs%`W#WUnk7zWE0gz<>rcgE}aepQ<03Sokj^M#5xo+)K3w`BWKCn^|x5zLW_gKPHb=sB-?;dHLp49znXgzh5evYIjccW@PZxdK^CXc&QK*dAV#koB!cl}b*ZjCU#X85Z?h~QN`WZxqWntO^Vz=EFv6Dc_;?>7Uo^H5G}FBw{jg4C6GKsL6Imv<qPRy2Tnr_k>4VVY}@4AnK!PV~M&r;I-d<^7=m<eH$KEY#hP*XqzP)exwy@;7a|kA<_DHu**?9v3NxC7sMn$zL~9x_3s@v}H9C3+xwLUm$>yU#kx5(GK)xQ}c>jA#Chaku>Qg<#El|Bx3^M)zzXoEMfeE4engS8#t#*(~p2ElE8zJU0Y)(;|-t^nrz07c`x1O#_r!Ga`6=UxVbX-OR$b!p;cs<G@B|K%|cIY_YHb3XZNIhG2e1T9iV6YXxaS&nWS7$UzGx9n1dy&5P9=sw_@{Ar;#&bg+_3IBL9S`O#O7<oHxHYa?B(eN3(9wDlvNLg94-q5B?ktP5UD-HsTo}^E<jXgJz6}GZ~C}01Pa7Tt>OhyDnm^w=ySogcanAaIm|pk@BFf=)c5A%0j1*YfxBPrl6$pjp;>FtQFM}&MZmV!dJ#GU+>m0U}4v`(F!Wnkro*pFK*QbdOG&p7XelnOlR3%%Ez=4FA-Ryb1k#n2&Gm%xf@);Dljk$O(*_)n0>*JJ*$JE{HTz|L(XpzFB=dTH@=o<CA;~C3DkGNvZYf^NB1u+dPr3AKMrEeq8$KKuNlSp1xWDt#f|ctQAdtk8$R9lwZ86)O2B8qujL+MkS*b;UYBlm*cb@w6!etDY9C~!!F9DXw@>V|Nw}ev-K-|5S@9ISt6j#3UWq}L+h1~<MDEZnq1o|GFuVcfQ52SLR%_n=7r%QD>F+E6ew;cV96EVLtJ{ZBlxxBm>IKQKb;Fop6k1>4s2xfqfQd`n&2#KZc`jdC^2C#4f>^eu=XgP0siQKuXkhQ29tq81(y}6(zX~_l0Uvkx;aJs#!o2=Ip#r8WhP>z}Wb>P0y-$~>7NmUolG_Qln*2Y4>H{aCqZy2K!>Br#4H`Y_Y3?Ev+GrwA3VbeHsX_6*n7J`@M)?*J8^mRJ*zDeI*>Xz4j@F9OA=egs-QvJW84YGL^doxvaKbIsjVgz(D{c<S!q%rT7#pb7gX<q#Mgk*0nDZ~oaQ+awPoD(8yeHic&D^Q4E!0Yvh1IyjsYz}td?}P-7LRxRb0JHY<VG2~e~Q#k_PT>X=>tcPf-wl!*9<DC35hn-BWB!*bsFBTtcnnWY*j+V7!L>%a%7BJ5r#@42IX9Tvz^=^XO;elvnxo%1`}qQMgNbuFd{h2$O=g8;)08RQD<}0KuQV5NDCH>Ot1j9S1A&a4}C5<I<2H1j6HN9w9N|gM$jl-=UYQ-!So%Yp=q`2dl3$Oiz^IsQQd=yk(2)2;Q-zR#L@i3q4n&%J}9%vzyUa1E0IE7#^w2R^9$=Gb{H+ChPiO70D<O?{Qm$dK#U6~5RbY60Eh_IBVAm^hGA{PaU3NR*qtxy_1c|Ox%|$USO5TuDwqMQ0I~qB0FlFxv*c`B8FDDiViDVGcvyl=TLLX0hDGNJc6sL@*Q|6no--x5&nm>n7LvI)F=%?X$r%P?mla|Yt=HaV{29B|H0wQPGPz(UUHjYW{AcGD{AhmwuI;*9HyZq$_dfYr;6_k{ya-MGu?V-48|$Fig?zf|vwf13>*}QKc4&G~N_&%gj8j52A6_LT<&2PWutILmC`~JAPtqZ?lr_r7H;Nt<eOFKe6PnLy`B0xQ%tErx<4~9y*C{}D5CYk4gExqSy(>qdmik3e<b^!sC+rSUz3$igF%(<vv;SmZhSEx<Qk_agK9~brg6|(Du=tlR=E!w5Zx>fhN7xpIqV(vNr@VrCaBPJ{1XVFHVb1+-;kLwwGYsA)GKdk0Y!awYRT^Xrq%ZPb#u}lLT1Y1aiCAEZO}uC2w3*Drg>hY<acx&~U6+$@nrs-ehGDxf3Sg|a!wv7(k+jxlopw8MDEtWpDUAYRYCj&<>q(u$7^9fvUBA<`X2<YsIW$#Kd`|LH0^ok4X#(Dyq!bFJx~!bsOt)b?g{!A@KN^A{Uuc}T>Tam2=`Ha^B8l8lO`k4qJ^D)2(nvk$q!d}tJ^P*?3ulkjdgQ99P{k2hXY|PQO=FHsxDjRn_;AZ|Q9H}0)`r|MrxchFvUG`V$u^}!VOiSbQD{xXgW(7VX7M*!m3faHpJ^A58_SL5M$9&Iurig$E+DU_!=Zs3^i8g*i?wjI@X%*CG44;Yi<W_6Q;Dk4xmkl`6rBFZc`FqR+bUxXSj_CQER)f+XCWp4dp>)rr&3gB`+Joux1^Gr|1;#9IB4H)G*Odt5{hc13fz+(HSEze4SN<N>qAa|-&E)whYp#!lKgp0jgBK%$|@b`js$n3@5y;UUY4B3==D~(0=Z#GI?IcSy!3d=Wg!5FVEY6cf+Fq++1u6o0_2S#d8gHE$-@tiIhpSv0DYu!meuB}3Ngwg==)5IG@}PI02-yzQ@w7%;aLPC6{4(vvCfpo_L>wJWKj0axb8yXAgx3~d^LxHH-g^#DPH)_CyZ^8_WG_O19*b+z*@v3^59+L4U=qyrRNyoe;VUu9j3nv<Qs|sWRR%tHG5=!lDwV%geGU-<}VY_Qv+^YQAch_^?o806d!S~nmg%`xH=8j2@13w$MfaD`!7djn5TacWJBoC1EZE2rvt9dvu<;|o@m!cF*aw8sknuT*#L1#La_5@Fsia2)D!{&vIM<lS6vzl(36%Q%^o5?M@LsG0qPs(QVbTd^O;)`gFu(Z%nv+#%L}SQ0<RcwA^AG3zp+w1gLk<R0?nKB5B7#FhP9HTH|{T1Nc+w>pM!<TA3RWMa#tkei^nK2l=Z&)_7&R>)%zy;V$=!WYwe}6N}lEpma+U**6|#Y9;7i*WApgNm7h^6&c6Mqpm}S%6T4Md(=TU*yLjltUX;Aw7T)BVK!}vbAHMHQXJ3q0P<Kat?e!D<Q)&fElMNiMSn2UK_7unOGJ2@37q?ltZU~#zc?F5Cgak+KMRv`WsEXa&$OgCO{lh4ctP%;_OHUXarmdY}qw^06Rx*OS{O0b=KoG~k*;xRxz-cm;4d%Sic`9G8Xlon06+`(%hTg9)qpJyk5g-xwpRlYJt`|Q{f$oW&?d+pEf4n~_MxYcIJuB{Mt`C5vkZ$i?koHia#4C?JOyCMQN_~(RRHD#1lIN{O@ycV39@lkMedRg9yd%jiC9>99xcG_;u%y)E1h%5*jP^OfnQ>bXtb@yPemu9{-1%|xef94)4nvF4Gloc%l<)PH%I%tXy@Kr~x>+(F-7`&$kv&&pAo`6|K^^GUy=o&Vd)j_pmm$;OB?l5{LuikVf?}_@<mEhuVi#NrJFcS=HjSOs5>hip!;u+}oY)+MG&h~BA(BQ;SIE2?Ng2+vEeOI^2i4R@|E{P*^_CjCtpVZJZ3c?+ic6GrL0Az;Vo9toK7eadhEkWz;vZqQaI0m3Pa4aDDpX=D_d}0#a)K|-n;A+EC5>doNsb!=Lq@&Ry9y7pc39x%ejz==0#KsgXj3Q`gK`N*0#&@thbj3g^EfKA%anXB3{00++uDOCT~_6Y$j1oCN$rU>lYnjS*-!gYe(7BYkwNwc!)1f(HgXd)&!Z(iX+E76VDUicaON)PV_?ZJ9>Dw$POepPN!>~zbc<xd6c7+RSRH$RSfaO}d0?rK({?4mP?SVtTPq?+Sul`Oh*xbY26|8uU5XJ&7~L>zSL(QdRu)o<M#hVpV6oA`RazSkq!-qioQJ`CHHYY1oyDxP-;m?Qj{!cnMzQB?5=&dH*u`(Z9%UzbQhdYh(sq3^N*sFCf!a_7ya%~I9)Y5S0S=GKT@D`}*ok_d1TK;FYW%*dacOX=li*ySqeScF@{5`}WvtlAuB=B%Kk{ke7LyhoP=-RAM18`Giv4PZly#moJa^^pT<pa?UG&@^PePf3d*1a?_pp>?JY(J%cNg#*W@IRQzhH;PrLqyrV_#FFE5G7;ZZphFg__Fs;A7btV7HwGSYWNR=xA)&n6AAHCS4*&X1^Gx;+Q`u#G^u#3R9LRUZ5(9;#ykk{|k;P3ZL|6rKEMy&e&3sCsSvFZaDm9j^q<KUp?+@MA?*@07KBxFmJ3H>%Q_v&9cb1V1rXjBi2G3FE}a(uTTB3#o(e*gHSh2k5v#R&{fwr6|HffYBNI%C{iC55+C&;D15wd>uI4!coYS*O!E*FX^#9J)+Yl>x$b;J-&bozJ~MtacLCpMjkre{C$#&CZ+FqKs4fHn!YAi(D|8=51l&E)@0a238k7N*V}^_gJ%+)|T}qRBY%PPg%!p5ovCK>RNHL(PB;y6G+yhzVzWT2eC|;i4V1$(ug3><m@iH>$(kH=P=|U;IYkG>WX*Nij7qhu$@YPOjH@aF2^${B-o$Y>9c*wtGnI+rl8UM0cP-Dn8U60{7#eBH*wN3m$ydK#ikuD3u3kVrGS$DY*zfZsd3lPLP5J#Cyaje8m+Q4F!Z}2o!!^9c@fDA;dn~fDbM=d`Zwn#mBA9$_JV2_?&yX~PNqrgXpqfxS}>WF+f!e9X)upJ!5x8Q?Fa46R>fb)N*6UedItsURagaaM$_&?be`pt)vM3}yx;|CTSjuQjy9LGB_B|FHqc$^zVXqAZ8jgS^9J|(1R;-9065Udk`(k6O?+RV(w=fMs%d)IXFlChfFp=B)cgemeQPC+^F8pdJ+)14e~OZYj{t>*6QYipZlA#OgM0DsLXHABzVqnp&3Qv=5(LKI%Y*I&wqg2{2{$BVBlASsoARCUB@5d8g(?B*6K!452~8qyc=xc)KYINM1uF98IZM^U;GmPPav;6YDOBcPFsg(dK^s9Ho!KCf=#6I*to4TM$-mM?S{%dgKq-p*EzL7kO94)qNcTIw;9@z_h^bk~mmK4!Kg29=gLA8ts$@PdxV<ZwQwwN9-YFE)FM25`6`0bWa&CKdU8caJ>?m0-ncC=U*zg3CLWCG5bqz;6wz+MHH{I^Zm>Z|M|fGH8^mNk4jy@N@bw-Lbgw4VWC2CB9g9zB(sxjjd1pg+m{ZO@Nb_^^5qg-y-6vM`jZtlA?(S7k$4L@!!LYC6LyAAWlx$ZeJWYFUGD4*z*6~!^qiN|4o!l2aBLRZ#$`4)_ycCkK0rp4E_1Q;}eo6^}acgKYdSBf=G)qqALJoMUCB{N<hFXZ06?9yJq^XaWgQ5dHp_|15^TXg7b!sePGpw@Gw+#dw6X8nicSWn2!bPGwNdweKjC<ZxA;&TfYixMTvr*(rj<e@J{;ZAmP`V5q$2wD5<x?-WXTK1`v%a2`hOB&Cr-1n!|u{J#F5d(u4<`W;7JKD#xJ4bvw2;iKfLMFZhh}u71(W=8JgBA}as(Dign9)xR&F_KK~M`9HI8MPCWgx@E1Z)v?u5pbc2EolQJQ4yMigOvh*_TU(Fbt;+Tx8vQ)h4E}AZZYGV{h_Q){b~|fDo4Yg`N_~-lIww*v91m%r(Bh`X5RD+cEBx6DP2Ky^%`|n0>Jk^?WlBTNyL69gvfV98miQ!{DC$E%W<PDt*?lAkS@-(5NknbZMnrUltn~U&LA`vJ0_E-}jhFtJjOCc(i|6%$m_18VK;L!GW9Gj+>F7q2M^=u}VLxZ!y}Wq$=jK$?y>p99y<jO&?Ip1afeMynTde~|lSsQl-s>>3ET4X8*qZ5#@;nJCpF5Q)M1>JsZq^SF`jQ#|wC2)Z%Yl|oMK=~&#aBzl^Ky)P-SM*xcSfftZ)5~0*OCC`jkg6kR5(Ss|JJ>#aTuFLOFN4`&C!69=&d4Bpkz0Ayx(*4s1Y!R;6wclHDIdMPIiKYyq%F;Hg^VEC$^}!Vx+*S_|~3k{vZ;L0W(12J(RO88|vU4B!(GOEM`u%aD)7Z=2zG5H^z9P^{Zr~%Ln_^X7BG-x0~OlQc7Az^=0k9$2;kOzc;0tD3!iAZ{>wO=`Ec=@KQIN3Tz6-pE}xDH5dQ!+&x&`rTYBobEHfO2|a60{8EH)3qOaTqgfi54@xW(H?Tbl%>Z5kZ-ms*9tqDlEpeoU7vyTs8h?vs^^*7rygvA6e~e!F+_dKXMG#Kd5<+6-kCVK*+&#Y|d)gxU{4x+K8lGhR_d^(daUL};yYYcFhRkC+<NTufDyz_;+m>>un)!k%+K(<Ac&Xpsaj`{ITFce*x;@p2A7S49>=(F(7{rp*LQ(rq-lo4l7Ucbk<PqS3OO;Nx4Au-=Lv?zIUaSuKf!U2GW5&vEpg81<ZoP9`b<-?IL%fsuN7}`NCFr|YU%32Ei0IvHzng&hXQ0z+S|?NcD%brPuBT1~1e5OEi6nPim3KdZa95pA4Z&>bSSCT^mRC(+pH1;2Q+OVMx4wDy)0sSebUJ9CZm)$MZ=T%|dq-Ps4@PSjwMsYhDwNtw%F-P@&ofzH4?|^*pEd1jB~%FQlbqSG3s3+xeV`m^HOR}2E;J&LP6-+<cxo#l@f6x!;!6u`eIBLkEp2B{{yw2Vl3@8gL#d|OQos^(?44-PukxT1mVV>I6c#NX-a^U%c9<R)3<|*Qd~<d|C9wlVDul2p$*I>SzsA2Pby}gnI@$W&9uN^C)$8FDnw2DW(CNdsD|Q%Dq&0(6$W~etfq_P3>llucNW03^Z2_6(c?IhO<$NDQrQo9?$QdmqpT(uvfe=EIMu2!oT@zC7#eIlc=jO#By>=?)J`W_P>av2S5DPda>af)-o?<8?zK^-7zTV3wse=^gzuN8Y$xqALYdoiA`)MyWhKUnf%1UPG8Wz*jxu42(utcyuA%)2+daL?qqK&)N>+YXEF}z;L>J5-1id}jPbS`5ak(P8rin_r6oN`|eC1}3di)e|17n<05>s%nCz;~0smotp9&%T<UxMWMo`u%#G5t6LP7Z^Z*;hNomRgR52Pw*fd)DC;v&?q~$`jlTuQJxHirl=aQ;7|@Ou$`Po-!;E{SAr9CoyCVl#AhN~J6A6dnVo57hVG0Jf615!a;mTZoTiflG~8sk*l@+hNKte<fIlC#K8R5)1i>c3fOJtpWPguyGfaG|WRu*crgxd#=Wd)$xQnZ<c~$lqs#WW8kxWipBNrn}W>26JHB#6M2>mqNH$qC4lnM&ja1At~#NZj>C}Jn1O8C+j1$W(ZPt+P1OiW4WjpD@RM`~|YtnSaFUWsFw!eHuzDMLet+%lZH9@j8*<y~ph*fFf~L6KlG1i}=pjNn`>r2DW;q?ICp6zx4Pq7Zt(eaiY7EhW@p_h+2QVdOSxTxcxq&y9q}92NJ=Gd!8M=&gt(_1?<rHBoZ%@t@+NI2Qh<ZM&z+$Z<>ESEy24N2RN2BQ&3Z#Fx>Jv3Fg2!J-PzDiic<bT&8HVYqRJeVcQaSWKs{rw6V~0XTsbVcmvnvk<cmON6@<ya9RhMWffvA8CHApz5|0Fk8FZS}SB=^Gl1KK-7DIXZ$1YJ(L%`#jqsf7XKK+`0-q`(_n@;Fw?mf#I*#uAv!SQ(ospWHGHFjdaMNQxGcPH9&>@Hdn+!;wNEeb_~hK^&6u6TV`_po;dE<jZ(-2t71O5iZ|+ot-XXEPJQb_|`|W)iY^;dluvk5%$f=}{s{<i}0fh7)kwmLN?1st6gtlifqs9$>r9%J~O5NiTcuRSNg&>$zo7sN<eDshWNJ0Sjki!Iu01dbDONA)FUHaEM=k4PRtfN`En7KG)Ir-!L`K%GN-09{LnWj@Wa5gk_+!<yp2-lI>7>==cMuSQ-S-@(-5n4C14u{sbOs3%(jJ&CrjMMG{+8rsrpSG>i&)}(0&}$>ZV2;SEILyn5$f#&*!x}2O9p42inson3ag8EsB$R1wk%AN4?m5s$fMt!`@8BQ&FF+JQ?zktt?b6X+cI<#CI<j2;MVIDFA%xV?S}d%4XbYTURgfw2wKyw|YXnFY-5;$?_^`){?b!F~r;s{0t6y4V&CT#;(J@q&J(HN(=yP8>i<RO_v<h+jf-}&&mx5_{Mh8S1(FGdsSE2>ziC&#N$;c`$BV`p-8^O{H<pA&t^^BGsAu=>NEJAyuo#W1`H5+p>ZQ+dGpy!s#BSwi8v1Ne=AfpMy4wb7I?$}CO@XsrlyLaea$DRX@?uo4*{JL+n!Vcx#y*Lqlv{1`1ZZ?$FvSc<GX<xnioG;Rio@S}Dq*X!+d=#_oO^yfeZ{2?ieeDPL?^T*$BMyMgqM1yorNt;DVT@%vE!{zbeuvrhG_-OK__oSQg34Smp2&G6&s>dsc%TQ{y0VK8TC_!!QABJST)NfKF0z;4#uvFPt~EKpyas77R8~PENjr$S+i^-n6GZbURb?T5T`f^7j$u<7MDR`uoMp)rPPR^N!f<we^r&cvI-JYN?<Xu)ZScqpyk{0<QT{@OSh}b&82fY(aW<jXqB*tghE|$^E^KM3{D})hw&9SAEdcNrr(Ij+ZZ=W0f~2yrlA}1}^6)Tshhaa(Y!_GKc`kcANJ}SYqPSbZWWO&*Bp{9$Zyt$7Vy+)!gB&{M3Iyho4%k4_axb2w<xUrE|A+SIu@LR+NHKS7h8SjNA$IrsjmIw=W<mo~4b>x?I#@_*q!sfavpF&X)BIe8>SWD4j?Gy%jz8zJgHYReH1C?22I}N#-rQb0G$q0hVK^d@Om0+ql&b;_L~&TVPxDfEAY|xG;y8d}E#4f0tSnKeyu?iFC>TXx7DwxT1cD2jhPe>S0R??wP4|i6`(A(S%xR18&(Mn~io77EzC=83sIa0Ff3UHkgRo~Hc95SaI(}&Oq{`;i9`q<O29Ly*a7$RP2*b|2v^6n^X?P&H<Q<Hcmpujm9z6YyTfneTb;Zy=2cxoVKg1iX`d$ig<+m(Emq$Y;{iPkcGpdutk5@+KGSAvJ;KiggVXE&zRN{G$>_O6F0g`74sb2OaBesBmY(~IJD;<ZUJpHE#23K96)xag2p&H(jwfV_{1=%E0M1$FuB^#Ybfpb^>NT>|-ZD<(QCUY5rMsD{!u2ar(=k&x0x{ojENX6yq!@etj>pnUrJ~<0bwr76kB48W53CVg3DFOeVucEWVu#m<>!wRX3oLVmKx}uJ_LXNOy&5W1pVQhlr^jV(U8mVI*V2%PP6uR?sQlaP!q*!B-8Ttn3dN$psaz}H+dD%sXq3P&grRhcKCh~(#u98f+i-X|gZ)NBK^o%B1ha};wks@z%!^Xi3ZR*|gBz@u+l)yk*M0;p^vYh^71mAQNzcGhB37A2bM{@>*I`+E&GMC`G?gfvqs(^sm*JvRxO*2RSdO7`;+PAwSC9VP%qs0A>o);S)4?wh!Xk<~!d{HK;!b9C~`Ms-mJOAwzSZJNU>m4Lhqw3pa0=rD4-9M`-n#J6~1g28zMkt4h{+%Wgsh7L$w{$EXCh#iafA--<bJ-vNT->!XVp3q^>6jn`w52@-dNLoe?Jl7Uo$^}0Px+w8&L9fyvA;p9dVC_P?ke3FxTLf2=3iL3H(<qY4K7>kQ2`cK)cnmCE0fCmC^}Wl(Zx#a!?Ug@8{9#@ddbcs>UKApf6!JAmHecoe@u;ZvZnjhmV3BOYlovFnL7v%+Em5WHv@zK{}BQ_>x)j&u#<eTA+E7)_|!fj((sX2D5K@hEF|2o(WldXJKdk~R0S13=tcloC?RG)GuOfo6Vqv4DYZDn#lUBSP8mWtmz#tS7(e)7tHZ^#hCv-r!G;*ajuVg|E9bxW&!x(cQFBU?7$)we$P!hd2Qlc4cPe)OGGZ0`Zs_I{7J{=RG!`;<d3>LZe-Kt$kLX(>#rY~&%L(ft_?FwVkPPLQ2E200E>p8wgbryWH$ZVK^AQFi!ZhtLTn`CtVzdF`<T3b>D1Vy0>3x%2O73gL2yv~00v~=6LwMgFrziP%so%HlY|xZ<=!GS!!tXA(XY?&9a*!#s>X%zUKxDjt+TAOoT|cP{LQ=B}_X^7$qbzR<@Ru~4qYciii_K<;<T7VA&zZTl!w{7p31#!^TyA4a9%ZuuyS*qxkkATo`2FGudH5ur<a(=Udn?<^)MccYWI@u<d$)+Bi}ig6q*>8sp+|-66C3Jpp|Rosf!_g6z>5~>p;DVeMQl8F<Li@<cYs$ZV_t=*Wrx?Z=3eMyACkB>;CEW^Ji6{>s%V=|aB6rOdqvM4@iE@K)0E=R3D-0-N}_=(z$AMq;|eGXuU*I-Vpe{`7^YN9vF;QhKu~V{v^jjX{_?XlS)OIy<^Y^vNiK5>8d|}af|dY0TmT57ns&%6FRFz9WQR3KnTRA~hV+AZ0?OPU^h!4JPqFAmi3|nD`_1Gd%N4X2J60Yy%9suVj~4h$-mIuWKfzJ%uuAv3WP90W)KXrR&i~Q71^QDd#5!KI<Z<-VGL7aFmQ7#pZ;Rk2ARrh5E$|6djw2m{402l7Af)21r1W@Cf2<@B9HW_;VR$@gFlkbjC_sy&aM@E}-!DXlfG5+sYM?^h6`fH42V3609CBK`#Ii9ym9~fj28j>ely+%!F3Tn;n@p)ptamZcNqT|4%`GkX63)%yr#FlDTp1rvNy3bz$X2zNZ+dJ;b%f8jOaW}uS}y2i1v*a>hlPS=>L&*zaZP0XH~HX`zV3P5+w)Xs<mW^WB})BsDXL<AUxv?br$?BV>2zgQ!9`;huHQ%M3Z{PHnFjum@NM@E6E+Yas*fRj1l}lO(OIVeXa<Co3!$WQvnwlfpvJ~y3MhP+tWb*K0J+=!vq2|=Z{yTlidZ@iz%wf!hX@gFo&X9ofRU4@3N>r&n6zRXP6q>&Wsd7PxR-Hx#9CT0*?fZwN*f8<TY8;WYHZWGKIeS^debY?AF;3#D8g_e>K^#+6c5^qQSF;1R|uj<j%(klQhHP53}l!SF+8Sp8k~^rEkyVqBa+-?%(Kx(M(Vbp$VwW7Gj1c?{&cP5SjG}PVCv1m44kp3D9!{5uZ~mF@@*~<1mg`k_c-#6$Qz4?mFSR9fBQz@&!hdXPN<X;ie{Kl>emEm5tPDTsBdXMGJjK=5fm7QEw`&K=u>Klm|;|+cEUbzxZgw$WPY;vJyxq4n9FeKM;n=_ff5{j>T%Dvdc9B6mNsv<Ua?al8F|kWfvL71jTIS9Kl)jg2)?u^=!+?_-Lfi^IMx>ZLOlN8;{m>I^WzVX*13bWZkSFCP0?4b8z!||)q*?e9|ZsvjI@i4cn?kfdh60q{_PQ?2`Cp!z?jN~q0B>)V8t%Z1e55qV+`kx(^Ya7|8=Z>l?^7GOLeK<e*gr2deoUJSMVs66L&QiAzi91s%dV{q-f>U_pd359d2iV7wYIMHqFN;CKoBCGP8|+8JbBQKF-ZU>fH-gMczc>6wqs#K)=7;-}QtE-@oDcN9A6vSiH<7-9|xm`}|UkX$0^tsKh(=RfeS0FIdAl6Ci>c^+h9y`%Uc>&5ZG+-Yx`IhmBZS_Y9=o%>fEIZhwlBHPi5(84VRG&i*VWF5}lnuyLm!s3+Zurk$GPmbC-Yv8#P(l1x(=w*fE_m$J(3;k^ShYAdn-F&q>)r>PI}RHTWMeFt-({XL5|8I|+ZtJ(Wv{t6@T#R(oZ)q=xBwWj;v3i=WiV`!iP6`+oliOeb<Shu$U8GB!D*m5amsL%+}CDm(dSrN5zEbyC|&lw{_J-X8D2VK{#Sb_4>K5H0~ak0;&(Q|?4$Gk^Kw0Rz$83Z2@L(fqw#UDF1L6buXlXLCFTS%@=oPv7DscSUOwkXMMIveXQv+|l3Wl`}*55gYmG1I1rBEnOQU2}nff2#bRsN{Uw5)QAGGiv%A$X+v{%pI5%WPB@yP0-m<S=uryftXpTX-t=Qbf-Q1HfT4>&NC<yM<14~34VLEz_A)z+;P_W7{YEw%-^Sa3buLx6hmc;)NEcSqs?ShQo$jM5{;#?K6>q&Kp>1|1sar{Wp64CCrg3tckpBK4Mo*okXTrN2b+eT$=OP+a4S#s)U35&>(;RL5tvDVmdIwrmj<mQoP??P9KuPMDit-Ar!l}^$ajDbA2k7<(Li;ua+98GqD>pISm@<(k;2_Gq#GFgAu{%yumz-a1Ns<sGDhG|sHOvOvtf$(!Y_9F0hMr2gTt!`1OuB0m&?FnMMOK4@IPB|%Hv8mTaDU?ltC3@NGWAXDMd!P)86j35Ff@E8=fJA(*i34Km*McqdxPZ9gK#~)L4(c&@PI1tz8-o3+7E0I%6JV(+|}ZX@)##8KilIG>!>I1q&J)8c~K?>6=F8O>{x{@o(Jcjk#=%P5p!WJ+8if$<g!WSyJ69=YWy)Vmt3(3c{|RFB{b@n`DliY)pvGtepEqX^jEKhfl=(%nlmT44znY{2ZcNRYIZ14O<<;COfu+E1#3yTrzLJec2-X*IqZ?cJG^vu6_AEbOw2L*_^~OK&l#YlH*9BX2<Jf^nTE}=<eTHKIl-_9Yz^<BddG~owG*@>@GFJ*YLevNkIWa2tK>~=Z*R#-1pqSdyril{&ViUp~MBn<v>HDRe0bw4x}Wb-CGaalt9fg$+RYAV06~v;LxZ?Ytp<YEBVD`b|{~d7TnTi0R){~2$iU1MtqcEJ`6BEDmc*4P`$7+I6{I1j>SaB6NToSA24%XG7}<*e0XqSNFInx2nKOQnweE5V&~LrV(++$J~;;|_i=M62Lb^e$Tn@opaFvn78z_DjJ4uNU6xStlitOSG~Z+1W)Dnr^Y(vqA@14!wR>Z1wRj=is&n@rjC390XWzMd{xbXCSwr2C<o6-}wmklSw`|<Dr^XW67n@Ed6VF5z75ZO%&mB9rQd`{^f-ali-2c`ddD$CpX#cfgj1TThe+!qJKSJGRx$b+!^ARP~XBpi+{eJE(`{T#X(%;AT<aWPxFGAkWN^Ym#(M8>M?%F*E--9nByT5l{-<M&2`MQ$%pGWrS?rn_HImnP5lp`4qgv|T?+j~DJAO73t9DH_n8J|CmGRp6M3*EK1_WE;>-Lb;>(3w3xxa?dmbduf0UW|;dD_3rdEj#|U*KU1v9YPp&A#7Ko{xHJs?e~x)$5S#ndcViL8}7h~K3GGqLj@sje$jio^-GRz=gtsGVnQ}Q%Z|=1TT1Z3f8Ncm<H9+Tsm!U<3SRNJG#1W<f(GZ(ap@0Fg!YN?1LOG)(B&g#hXW&-k&A-kE_(&7*=QuZcgS$@;F742T$z?1A|sxwgV|UW&4dJy%17f-@l3GTctDrt2)QaeG9a3(L&2f~a^>1gxTpX@qNoU|cyz#Yki2#)UFM_Fuz)^1Boz-29v>o|%kojVJTMe08_%Y~!8r+{@whfF9#BU{0;ZGk@Zh!K{yQol7!OT|C)45ZQ9+{70MS?=kaXHIw4|rf@g6MQ%^8dcy9$g)XCgI;1R_ueA#fBF65B8#QBX{hYYrksB^#pEp;4U!yS<Jf;H~PW=iGX4!VcQh5C<ZvuEf^@%u%<WIu=D49XV&6xIcZpaAQxLjsWhmf0dH6g{yT@$WpQaSu~=*#Jw=w+OILfW?o;|yYg-8^JVTQqb1#2b$?O4BQllLSM5H|GQ0R#VZ=c63BUI=a>OKhqhnZv$Vg?#5;P+JCncjRtIkY+5E&{uSCa#CVK0LFw)@4_EU=g4rs8oq8;~>rfo_J*ae4duqqjc%82x(>s#YvqmdyTf0k}W0a4tUB+*gMqc_CA*9U={PeJRjUu5`X1pDRg<K=Vdy@^&A#m4Ud+0JqDk?_EM(===QjHMfU!CRC$yc7+l&QGkOyLBupBt=>A<C4_UQq;f)<fo((h?^XA;K+#7Qg3r3&>&{T6gvyrwn;9yk0Z1281!;pMNg5`)t^Qb_KREiT>QxNBSE<pVw{=l3j5G?Dts~)tbl66kj;cnZF=;fLh(#`nDCmVoXcib6xYvL+(1>D~7bsMKFyRmVA5>6OOiVzKP!5WQu|E|H3?u&*n<6K<H^RBdOX0NsjoT(}`WT}$11|NbsTx4kZtreJd<0V#MSqanOJ?@hsH*p;H-^}z!5P0+PZh)lx9Yw4q{tLaOc2c4n4~Hbv9TL1g8{~*Z2UAgW;9{*f_cFO)0(OoNd}$j24kBS%n6aBkchCenm!d4pA3jG=TeTcP~4_yqAC{kF!JrNTG(WvlIG^LR6;Z&RBZdUS#YW{-dY*Yn5rhlG#t}>OomlPuvKnS(?a~dy-?OQGpZ4rE~=AdBIaox`VleJTp7+qUm1I$JD2}ljFK1nlk#6WM~^GDLwxY@uiWMD7i0fQ`PT8<op|oOy9B#V#>08%EKy9nhYyybeOtoYWA9J6bBcfe8iGr>1WjHs3gNfgcByr_u8UR^M(fPh(QAe-R+%0ct%Y0|Q{?bH2pO)7yd^UVB>)5tezNqI@3Ae6@q&Z~3zF-L9pUqT5CqyTA4Bfw;A;$byCuKJk=wTn|25Y<IZ=%58<o_-P8v@l4V6S47V32jmtA^u`-t>)WjB5o)wP3O5?aSQ)x$P#^W9RQkEaEOj7Od7M|>!dB4m)H3JVe%CL{}_3zUmkWal=xF$`Ru)L{Y?XU0fKI#SfZ;7GrfzZt=tq}WG_3!RCDiFIoM3bRa5c!i7-73(J0CAcd%I&72?YC;7Oqp%Si?LL(A9MsxuWQ>?pj-<|HAed>>A~cZ9?<#w5CYvFu>0p5IA*v+1*Vf~TZBX~_%q8X`lqMHj29v-B3F(0}foK8^fcOZK19b8MUX1Dj6HujrbNjJ@KYop6=FDg!YU6%Bk(%f~gnHlu6BdAW28_8#F^fHGg0LDiaBeSEw18-WIFafEiDl?4#!522ZW|Q4Xd~K2#4Ioj$Yt56R@lYDRaB60F;PKC0XPjl9OoCDApye#3=<$AbYh_b2y?fZmuW;J!ST>2%c%lwB0!*OWHYjvl#vafsoL1+*nj}(Br*9j``>N{<vRA*(tbNT$Bb#qR>%_|OH4}EulsCG7^HLAa+y7s@-YVEKFi%iX>gDszbMy9%Q5(H0(Ko~#57{B;oI$q4?-kjDs#u29U^l^(LT#$Y2}JhB2#1xFjTcSF6&?$5bh63s{vIcun9InKms-}4XJWuCLSOF<|1U&gTo@}b-|hdg6Y_NX!HYfLDG*4h5|_|AWC9^5`<hGC_x6#mFZXqK`zh;N#!{YjY#F<acwLtEG)oyI4~iYP33}PJ3M?~HkgkAcvLEQt_cJnz=jFd!Nt(2fIbxuyw2Hh0z?35n1BKZA0Qx}juB0z!U2V7E`Tl^AcNs#$ZRwL3>vWdN|vju7*YjDU;qG=R9xtX*&jYk)`y4}CB{6fNyEWe94-{IAabfv)wC>4oX|!&(fjA%%XaM|bhjP9zhg5)>3%or>Myf)Rv6P`p@kk)(V!Gal&~Z*MnW<v^6j?QIusUB=7ni7i=!P6=kiR~)lnp=Qw90hu-4a(p!F!`)Y}3MP&XZk5Z#2NvTsn?q!Tt_J3;(K(@UmABf|l8R6toch?w(#OJuR^@<uOP{q^@cYbcpLL?gGeLjsZQy-}kxO*EOfWyhSknUsm`ykK6S8ikZMo<=%ig1kN6X_7<~rZ{XzE0e0U-!t{LQtlQ(Lc+F+uTem3Es~L`MKtSegAW{LW|MxKAQ7{Sg&tiRHet-ko~~+$hTE#tt%$w2({IG6iLnS%GhbV4Qk|A=fH3k{7F$f4$Mg6_Fbl*0!{R^!(vjw($K#_Fsua_0>>RFhl)mxDU^9&_+H4-Tf6b%QZQCMKe{$J-?WhleEJs5h+cku7oqGuNUwiXJOxeaGMUnaAT440fapZtR>JHzN4;+P?aL~eN2k4gh8{FRAcFg<WpP#*YJnFGXbawFILDF<4%06(gi9wihIE-K4rb1zvZBZ6sNT0b9`zYMchdqBHovL$A6xvcD)PI{0WBSkGh8ip!*F@RHL=j0dx|mb-0)xXmo{&b9$tp9N`pnow=}f1WPK6~n)EX(XQsz%F=8R3u;t;WyRm@OTDw)4@J0-Sk!@uP~xpuE9Hg#0SD<d(jsYAb8G*v1>@k~0c2&$SENJsexJC}=^voc-OlS~;dnu_IjJ=V15$fS&@gHQi8dkW()B56F+bPtzNFcH&;UK_0@MLjwr9-OGEq7|!~$1|C<=HWc1v`J}|$Kz>i(<W-NC_W=5r~Oogb#m!$6|H%xOq?mA^DrASMJ^U{IaSd_MHwI_2mL7n<Dircu4Hm5L0y^--At6VDbWoBStb=Lq|r;a)+XxcL}~7<G~^tMKBq|~&J1xTJVlr(dg(kmAQuZ4HC541)fJ}1sO0zfHJbqd005Iv02m-B6iLM4U^Ey7S(@nwB%;U@j1VQ{NG+O(aEyW(XcQnoFaQ7pK!5<VZa-Pn`tT52wrdSNH<_uA8COB;z><fx!SJpr*E)@{mIo_EPkP4Lyj*DaD;%FeUAM12_Qr8aiBC!)`7@cRp-B%rLz!u5O<WQ`O252X7s`pa9Q->z-%q3wDt2DfTJfhbl{kbAy=$M5b%Q43IpD{&{7KB}>f5#@k_6Z?oMx}pKM^Vj;Tj7`g6*cIJxwT@f|yNRzd<QKJl1m!7fsygeNvs=Dh$X2zHz4^+j@dB19SQ~sykKyz1hc1Dpr9vEvAF@n59CKP!v%o%-YGFfb+GhDOG})EjHGM<oHu>2Ovq^cp)Sz5grmjm7p0)BDnX2fvg7dfZY7eO4L@iAd(D#SlHw51RWb2(L#PoY8eTXFaddk6BRN;qI=`C11FRvNC%*9(gWj@ao%`E>k6^U=N1P<KX$Lf&CrTVQ&DS3@aqT-#_S<iq4s8rKai9mXOHA89qcO5&X9dv`BZI!<d%seoUKb3c)E;ff=2;QhIV5-yY0cxdg1oK;=V3EF#04viR5<_>l;d4Bruj#OI~;yl)fY82^c^v@*e;b)INDl+KgF_S6Q^7n|v&Ofz_nig@sl=Z>h}IwpN~Z{u_@{dgHK-&%iwy6gOK$Ha%_m<joBNVCfW-bzMwoYKQ%rJPUp^98O5}WoACcXIK8%gMnSQ&xV<ol~8Z4eKBUQjGF{#3xr%jW(*izoA@)&GYoVXQl}gl`=6br5BW@ND=0iyfKWG60*PvC+Y)<j-jp?vZ4y{N%87)Od9s0wb`|CKeJvO|Se#djGW)$wL_5+>@on=O#rU9tJp@-SyWeifI}!eUFFIDQ(aXdSS{m30GY1%)`Q-*Uqn~KiS;Ha)kofr>z8LE&3(6~I<zQ*hti6MAIh04S@Yaae0x00}qhkamW;~B?2{d#Q-z)h%p&=5C*sz^Y{{m9HR+OU=N?;wgj5Ve7*n=H?Oe$;YAuvkR)EPNkALx=66hS&D+Z!cZd-6Wn-8exXA=Tq7Dt&s_zBWwYw&meXZ4P6_!v8c322g{MAp~C+-pEUY;X;Do%%N_L=dLp^!b`Gug(>sf9h&@5iExtg^~M;SkTjG6#iKD2yLkA9^cxC3*!)?eA~!J;SmWHZv;f);k_Jzp4yo(+dm{^u55dd#=$KMxW*nO6=@cdeAB%a#GvZeKH3;KvRLduEYoq5#k^eC3*kNcoBtg*KH=SJ8v=?p6_Aq704IV$j-lTdnV?<kj4fItZ`mUCF#)tUor?}9ctZ?U~+`#Wul?S#lboMH7A8ksHPHrB~2ZHBw7O&EqOw{YwKveN|yoR|AYg)wpNcGffc_XbW_`zssRXEBt3;-Pxe^x^xp@Z(^bePSp|DbTE!K%SQ1pCZZHAo1M*P3A&Dac1(A%9Ack7LxPi%*+pJ2)ES4krNV%Km#?6wAC~ycshl77;|Dh}CJ<9+4TaOf~DK-EFFkM!93w7dwV?0MT$;y7w_4!$G&hb1lT5Ot4KWGyI^`jkkUIiRm`z2{7FrXg@VFJhDR>ZSNAl!xZyo3sccb3AwtxJ6N~*oEfX(A;i(}wrGbm%Vmc(L8~-fQqUZ%i_-r!eww#kK?!$S=h5!^8}deGE{YL}{Sp=Ajq($NB`G<Nk3`sq6GmfiTb8mnT&1fs1XAup48bzfr>#z{U01BmgPzo?>0tobUd?Czt2uA$%e)MHhBIMlklMB6HgGX;6o=8Bq@jD-u2Q<~(z+>4pLHkJ1rlYWsEjns0CLiG%yHjj{Tj#C%jWl^?`3Wa^1YZsPY(H+f7?Bg*R$dScYPJeXU~WV+8p8RN(8+}M!TBkQBmS&#ED>Nu6csG<2OKOYQsH>2JIt{+!K7~xVT)nZ3zP%W3h%yBxb{^tZgW!`38;xUlZd@H2QZSC?>qNU|1zSNr+=9QM)Cyp?Nn_15B9+&x3=GZyf7>i~|xgm!PG7F-u&6kS1P3w43Rvb(NgNHX!E?N&D<fb0$39l?6i!yHsfiEp_5%m^&T2G{^_7J?ym8OS$A>jtX^d*lMYHzn8z<q(TDQRT`{1#uULp{XE}ddsuFZ`wgxy++vu7jfn(YgAY%qhpQTeRI<~$Jkd^TT1rfqL6rw9s1}1a{W=6duSee##*z?x%9T(xs)FrOzagYc@PgQX%5pL=@ee5gP$HAP^ftx$FibnFngtb8ZU;0-uNXq&Z{!P0OwybuY-~-2QVfPO|M}3l&A5Cf(=9j=A~Odxf~x|=aqcg>SoDYUbPrU2<I!eD-GRV_uVy+L%#TPut_rr~=_3yrlBh{jDzYJrYK0b!L*k&B%?BnPC2QMYIY!^Js{FAIs2)MPo-7{=TU{V$UeL-AW1A=e5PwE;kZE#UL&8#KZ=j`}Tih<AO-B=0qebOqbmSxC#PZ<RnvYwE?np8Mg~8c?1cU-#b-vgrc{B4&Q_54(pn95a54M6#|7NJP5jcZ0ZtP&B)u<6^t>iEM$7scS3Qu|&a50+!rFyeHJe#|=AfOc!j2sEBU?6Zs7=ZOqwDE0zcJnfju~CM5qL`mztaes}2S0`mUGd?T_^%MV;$8)t;2Iod7O)d6naLS-kXl36>V5M7fa~|RW2ABy$74>P*rHBY6p_@t<1i|}jSR%7oExj@q7tP&L@|n^w#@JWyv%q$F=Ny@Smox+arnH^47vwJwSHI;MkN|sGvaCrPHdD>K35ra%**9~(@2H&6tCHGbFax36^~AifPmx>>@{WAm9gdg)tu-wnXbQ4J^^vl*Gp%l3ME`^p7&$WiIzU-qN&xfxw7Ku!~X+5lp1vc-&m#Qb3mDl6(mt7M)rWYG$A|hY{=+_ok!<bR***L14lF}&Ce?-Wq>z!z4FdUZ6^#IT{xCU*DVd{P%!yz;v~d2slZAkWZOm63UbI)o|;p4509I4c^qb<Uz||*33J4+ILpBGDDD7V_lcZ%IGykm+{yG9(4U|Y_tl6VpT~|_2?KY<>`+2vh0@BTt+9g+wu-dOU$4GWp0+g?h)UU=dj!vdAT?cX{q7}kCkTpXv(K(})c*`58!Se(ze}XV9@@2v8DZzST|xk&i8-!UUAD4rgsPycWdJ1)cnoKAyo&<w8KA1TzQDkteagEn7X$(bIbDaxW!yILtYe7B^gYDb^2hH^vQWeak`sQ&@ujexd1_L`W0(Ij*9$$<nj%k{M-Zj=M-=u8C)LD>4S0TTCwv{nQ8*tuEtFdkBlNS@O(|f$%DdyLAID^Zkj|a$<}^0uMg723>o~ihV-#=4av*tkNX4>rw>DL3uE31{oS)dM@lgNRLf?~Ajl=ZL{b2wHp>x{<ACQ#87Zs6|*~te9jJQ=}?8h%=F1F_FQGkha!-<fs{gd^<xurK)^9G(5;?J#O+*E$G7pGS@nGK*($NUnPv?;Og?iqRtgn<|0UuAfK_h{==KP_dz3Ksbp+ETraAFurv&9ILOCfSkL6s3`2NE#eeet+ZS1vOipNUC`KNUMTvv3M)Qrfe#_kU7j81xcVAr!M&7?!ghjh3La9yVOD}A{izIt(1i*)&Q7G*oLcG<>MCTV-Gx#ra&)Fn>%S|5J@kHs&5abKIXYft^PQ}3fD5c$rHLm`1@DP?0k6<#S5FGgEJKF(|BAtLG>}1g>MO6Q$@xzhku1R#3*i4HKjdRQ@<OGmn6|VUPw)UW8%>kKy5Yp5ai5HmRMqwUc!K%!6ct0*aT2HB{j!4n?n$B2fac7KIzV7rOS$=d>Kap_8Cd0Kd_@Y&A*P6Qi!Ag2~v{cb+45kgyp(m2c!H8&@8gTUPok<ICW<TNzVP5n8vFnL9Kn>exzp$4hG2$YcsZ}&#R4neiRo5xf)0!3=&hl9HJQvG9q54EMi>*>HE|Bl^}<8!4Jw>Mco~0T5&&WBZH~BS%TMVv_}HoPh!XV;iEXT%o!#Te(`$$uiqVf;JWK~B3(7uezNoo2YOLF@<KT(c6s#$)(ZPEg^s$z(dzx#>^67;@QFGd^OeNvvN0`WvZLr|qTsQ`-PF{q&zlT_qK33~wNwnUjVY~#GY4CSW5$=n8H1VN&z7jr2USRdJXHsmecCiCk<Rz4!d<5&d}^G>;Sjjt22LeFrK`6q2OP<<F9yK=&tpO!$;!c7i~PV}K>)icjP*6?dIIiw>M@7t$$;fgQbNh(CY8I3;@i~2C@Ia!Z^?st?_cCBT#@I)pJrwS@p{Gd$dY3CTDde=C^<awPA#UhY@h8|Q8kyc;wl)F23x|ra;M;n2(X*y8^1b;)Ca5=eA=VBJabSi@*=rm3ZQ*MB89QI?oAUC?ycYedUcDVa*@Mw2oP=(PG8CJ8&xj~ko+hjGXgMt*lM6_JRL(RisGtw60#kTfAZ*wz!?N(oz^vsnJwQD4k@m{P6aic_;It=&ZfA_G4dRfMTnHG3$QisWhm8r__F)~Ob90}3O4rP4G4Ud^Ds$$ZzLSaX_(VDNuLB`z(@SujyZ?{*uIOqmg-JlhSa`rnADRTlY(4wu7qwuLq0KBwYIfUadPjq_~GEpEeKo7%qq{n$Z&t3HKOXVnmY&h{mk)UyAZV&#=Sd<7kBWsUu*$>+udqK8fhwVu)jvkwu}0ZzA_54e)XhiTxyP|nvmV1)4^m}ju@#4#(W59Yckui(S9tDCOd6Q1Cb#Qzv?<5`8F7<D}@5`Dafxh<wabLkQ0sBfrmQ;`D{+n>!Rbksqpik2c6!NbS%EJLT`y;e$s#IW8e8;f`RuECL|Y^D6vrqa`duxuC%I(b51rCKy)D8=7~ZxxI|7gP>X5)`0C^E<{Fgi6pA=|kS!ozFSoP9ihjJ16n+hDNe!8Kd<1&J*~|xo!#4TYOKNbh=Fv3f!F~ky!bmJ?Tn#vq=EspCR-}T%-+b0BjOe2>ggUU4nVQ|tVd>`Q_IlB+g2~)oV*^PM4RwQC#+ne4YY7rt`IRfszeBYFOj&})x<jqL|FiRL#G|noUE6+t`37Hy!_^X|0tBBoskl7;tqRB57#2Wfvm`VU*~JwQ%JI7_XLu1>q=jwr_jbo59)#SI3giheRB9W5EX*VrBrI2xQRV`1XF%B-x4#bX@LIkf!=!+WPzEhv(Dc9Sq~W%c#vNUD`S|K;+D?&q(1I5sl^-W$p=aTysIYwP8J1DO1cVK+9XLY!dk1LdOEMMq_h-ojcuB-p@s*MrzBm0{bgCh&oNZ-soRDILPfn|-N(!ASe96DV(Yw!suW^`pc!z#GuiOXAI~RcHzeEd84{IrAymLpBndhvqux)X1OLr)?cb~4Q3Zvnv7}qT2iD&OK9BbX`0&m0xeZC-P)%X5ol~SWlz<;eJP>_`3zo0!Zq(ALJ;eRgaUwTKY`Lx!rv?F-xCeSz@v(>)x;F&+vPE3;S2hhX!v9>=}ce&%$Jx>3x31u1AKfF{=eEWt;M%b=Qt*NLr(V#qo&!|I#ct9_atKx+2V)Gnv$QIFn#C;wK=+jG)wHIu4;NK8Ud#d))zNgug3m#`9Zs;u~vozmjSc&yw7DbHm&#2qiTwlG(0W|g|M0d9n&3eiVt*(_J3a1S)iry%nBQjGKFBBhS(b6O<Gs3(Pz2fB)J)3AQ3~R}%eT=MpnU-tPm!D7*8OSwzt}yqK%@%W1GvkhF8EXjZ*>?KQr)G>HECc%6R+|8_y#z;qm0g;w(0Jl5H+>~$loqe_<(hxo<adQ&lj3;81VQ;6is4)AqdChf_0ydpK7kPhJ%Cg94L2YNz;Avq$A0>gP5p(eP6o?5&dtGonZxzE{<5*1BFnnPYIKyJ5^S7+s(KHIi<V_2B%~q}2XPIuqAtbUfsi>SaIU417YSo(ND*ki$)pFnS<9AZ>|#S+vYVZl<Dzdf_rwNnUjuRh6#pXC6v$t3P5PDgQh4!dSko@vHpieNYC;?+{wJs!Fp}R^$l4wgmA^Ux8m=VtgZnZLNPuZT4e>s=_+--2+Wxd;oC#1GHqUi%A$)Q^!AQW65bZ((+=@?@HNt@8c=e0pB;+7L=p!Jx<JY8`TJWbtr3K;tkzc}q<mr5F7-A^zW{S?K{-nH4eRK?ycoR8)mzbndf{2BwIO~v@toaW;zsao!O|-2(6J%L`1xPjT3dKFQ^3EI5_f=cq!CB#vx7iF3c6ldx;LmeqN2qYmdw;VjRPqrUPDA41R@c{?bcEma3D!V4b?*1hFv~Y|kDa^X+qrAhuZm!Yd|LUFv>>&|ns(>Yv!xlbx#3}FrR~jz`?<N?H(T3}!@!V&aQW7)>FsPT^)2cPy*lOB^8-7~!6OLVYKT5}OZ7Um2wxZ4ea7VRXr;$zr#{8FHL4slPBX66%&5y@e2GF}6jKGfr3Tij^rAj98}&$;(aK(cO{%^t7b!GZ@?CDo!qSyw50$~8=@&uMjd7OJZgdb%w;^!tPJPpB#UD7Yk@Ls)OSTmSIXKq~jT1mr9_C00cJ9~BiYa;t6J8ZzAgF9nw#~wIu<?Ti-u1lw%F6Qj1waQ|>JsQDg1$myAI}K8lR3(=FY-V)HI;#fMs5aG%CB&>`hJ;HiIU;Kky+A9;j1)<bj^balg37+N5}2p10tCCW20u3(`63`5KQM%y+5H8L*&_?W%Q(<`;=Zk3eD9@<4M61ho`m}^kYGF3x7iFvTb4zWW;Itv66#rT5tZag{|1BHaem$T`3Rp0!1r~uO~YTE@Odv;X;x{$rl@4$1_l3oxGH#koK*Pa)tMxayNNH@E?&Bk!BQSPI<5;41edxi(ZrgpP_T&By0Y6%i4lCAR(YK9m2b9$p<!2JR%{{2dU_0i%d3#v9xq7x9weT0ZVAFk_GlIrpBUukZcjNz$7YH9i7Y3CO8>L<G^U4{dN@PdXty)nAk7W;mK6}D)@vcFLljLp%d&5T2TS@;DQ<*@xdtCVHmqv%nu?R3frHhwDCQNCM|sAMJGDZrm`$Kqeiuj`xLAMC%&Tg%weEb;wRI}5Su#j%Lf8q*77}MP72T4klZs7+!o&|Ufy?^5u3QBA_*VU+hP@eDRMz70Hw<8aB_q>DkwG-!y0G;>c+tKeTKm_CVlDE7j%2}MyHArSM$gj@A7H}s5jLr_rB~s6c4HspDW4(@tJtl{}sjZt+zDTCk1B6fa&c^dl#7AEtfPx(j4tok#jqrePK9j!^Kr_Gfts2jdes)Nl1FAb=rj0wma&Vynkk$v4$dn4a2U`x>IfRAmn{EpK~iPni>JtmFre1P~KKMxvnaIGR?7-!Iw?TJ(V#&TRJ!BjJb<H94M7p?&Q1G{e!;)9kXCXk1!L_a%OK}Br~Qw=(dliF_<AoCJ)@Gfkv0CODxR__{)O1^_p$!;ht`^HKR7X(?t|Ozze7sxw8u1NqOrmWb76rS1gq)8G@0Am|CKFEW$ZD%7OAeRS8Uht{z#bK(ow;?E=tX=w>Et5TyYDc^B~;i0I|}BVW|Rv*u*SrgB#@TqKp@#qxRM`ApVrw6P#4V&B;h&be&h%Fes_(n=<2FU=@I*;itB3fvZoDF*jZ0fF^C$)U?=v`P%Pi%Br$m=ll7p_WWU;T8R>!&^v;3U9Lf2@9E_=+l;R=#J~u;#-D;6Lt-!F3<O;KDJ3@`3EK2V8jAKZK*gql55SmhnO|{sku`$=^RiBY7j%?0`w#Y(vRmEn&6H{uMe2+?jn-GuLcXO4p#H{>JW?K^u&B8<-D-5UkaWbucDU)dkaZR0ilf0ki7Z}9s;6HdJvA2>`W5UAO5}(DvRY|IvB_$N4JJ=aZv`)mI!-)p`hPzboi?d=&^&s`CQ@7euj+Ai1rl}XE)o`HKmHB+Lv{*lU}{IjpIM`tAnupCa^L!_=-3p9YeEbSzw)6IgCx;9u~brF$88TBi{`v6t{SdbYKvf34s*4dKs{U4ZG=u(Q;lrioI&{Gs`o1ZW@F2v3q#d>!8Jn1FHj|_V)uR#W=cD-hK2k5*I-rcw)NcLBjKuL<#S*9jCw4Dhh%(-CA-y8nl#`TM)GG9c*`-*ACp5ga`h6F>1ZdBK0u_V9?3}vyFnGTl%|?#OtVm(M@<RV2FU(hEbCo{GHG*nxSrCV30~nvdw!?e<}|Za4lzSFIb{%O_?10Y0t(EMzn3?s~mzsQ?00y_W&FVP2B;C_tQ#v&2vl^`a#zsz*v78F?{4(PmG^$JM)3303m=ZzVf%^8>Y>2z4zvk+RT~XV|NN{VZ3CA7X0}>B#StW&oi}0m8p&}AHf9hq+kTD5re`Y)@~@(4+TCzbT-#t$}R(ay*(k*)uk|Q;(R0bFB4;VsVdNTEa`>VB1+7Es*(^aK2U)4WiJL1O0^?(G<UdTJy4p2FwJ;UI$_2tlK9TGVS1b<$(f)*tCOAaOtOi9U92Rz1HnXC2bkQXwyH`s9ZAgax)$Y^-LG(dFrSH)JqdVCzUuuhEewUY7|a3%#bOzXd{XE{J}_Y<KV^C^P|o(9!i9mhqV+wS@?$oCz>gi?CN1M~&^v&+rX!hFj8OH@E_d`l1+CV)TDKwZRI2Y~*IKdM#dDIa>mv54`?p&Aj2wu59mu&7A+iJ5xO*WMNz4zO%9DcU&)J9mlk)~!z`d9Z9N>;tMOQGJ+rI+r5pJ2!eJWjXVz*;%{-P2(Yza>pAbe(APz3aGe&k#@nwecK)&i2AA}ylp-F?qeCWN+8d#)H?a~eSY1rsl58YgbD8^Fl1-^U^BPV!5|dr*=fD$Mq%A3XgadYm;<>rOiIe$28eL9)M|lm!ZiI}+4{Cy5Jdn$>s*Xb+{471RJBIE<3<!R8l(da!wm61Aqb3H&Eon=7(;51oU%R~8Ah)=&7{ps33}nSmJQ%i1WZO(E#UDi9>}@yczEP+ZvecB6_2yc{NlE2OGoXiN0assBEIXDBOcDQJRYFm$0m@v=LWIPn?BU2!NRPg^#Nh)JcMm!9vKpuF|+SOwwxnvM__?ZS(E%8>8cx)op4GNqT+8z-)u5>}p4cJ+bm{00&8MVAZB8XwJ;Hc}4E7()XBvWsE1R#$)9GFJ4A2K#A}1a}@`3fC!TsUgE-?5M<V>cWxH%%R(ZY0!$fWS9va_~Rm_zGl3F3E~B^J=)#4)e%O85;4zTih4R39fulG42VJVj%L~uzlqre7NIosTG`p7PU*v4_~eT|jVCEpVT@9@%4$k4+HUX?GL`om974CE9fr%oHp?TBO&Yb_h5^Y?co#gq>I?bsZKs@4x*#`Z!hvTQzqKv+ft<e_l8wNDaFv#{h?<VF<CIckXDrt_U${oG0pq!4Mrxp}SuMu8kSCJPbPyUL*bRc;g40KSp(x+`g}a`-vkqbgJaTW|(w-cf@z(^?f7kqyL8wZ$MYS$T2!`TiOE}AIuU=1<;B}`OOt`U)mV&`a18R5cP~|t&Zvc^q!*ZAcB9PY<mC4N^NaJjfH~fh*@fiHWBpy?eS19-mZ_*UV&xNQXynseNo|9dNe#<o}u#r|xqOUKbHb`1G6=T3KfDbv|x|j&2j%>46Qz+<FBV)c7I^7d!XokdAQVLM;*U8S{n5~t=ibDz*Q=u`ZC5H|q&E9g+b>cJQo&n#np(&AZrC<CFG}z7<s6h24Sh6USl8zik1;o>=))7}cAs+l-K6r<S_O|ZOGa#s=K`*Oj879`KS<-b?Ppb1Pgd5wQX#uTwgF1F)NPCfCHqH_bYdz_mfv4ewZ!eUfD!L4+0v-56a#zEG@2b8qyG$uJwmC!&<RdmM>)ahSiO;ZyJFIK(XV0+(!GrEphCxr~%Wr_+i#H(ck{m2ia)ub}L^Z(Hm1pw}(`FeXI<dYRMLoM9w4t0UMuRFLFq|6mZ{!c_?o*O_Txg)h8aUF5v3XE{i*PUp4-C%&-y#KET2wpz;Ldah55C;#?@lwQ@QS%K4O&W{c-JDoETzJCl}Gs?{i{E%<qg!ef^EAQaCRBWKf#T0udy75E}y<d&amA;4M!XU4p>2>%LrD0ArQPUG6|$Ek8qu`s><9CdH>rk*Df5`*NGj`w_ncUbRnKIN#1rkYQ^@IL_GhdU5%Jk?4zkuHwl9Rmn`z}UNJNkDFSO_P1-A{%*d#&_)0!*ajy79gv2>Hk`nVFLFY7-=-v%?18CdA(=I{bOnXE$pYSr60IM_yEV1iO9?ftz%}-!@QH5>mOfTL7A}QS3UuHl?x&L4(N|p_*`E#@vL32!lYsG*y9!hN5x9VR7;~wzw2cyF8<OvzUo5%=-98hmfqa{I*@<c^hreb8)m>yNIF7il`hk7l-{4;x74HjK>qdkp}-z-n({PgqPl~ZQuOYxohTw10S!!jC4J}^*n;Z?`7%0%91Oc4%M_3+c8E3=qk8G2A1NzYzrGL810az7O+<&#L-=y+j?%=`dzfkRRz;{i1zJIR<5Y$k2do>RJgcbmvSCJ}w^x<0O0l(GmXYP&l=^+aK)Ne#v?(<QVM>Rk&T6b}ucryvA5!nKN(qsXjP?TjH@jJo8{=NLFLe8&dOD`K(Rnv%%PwnTgr{+VF{x0Lo#RQ!&FZ;IY5x14JuIw_A{q<nEFRE4tB+sc@PbTkikKB`5wT|$pE$%P6l2*yz4a);Qr%1w3cV6U=FfLHG`wqLqa{3?mRBPo#n5k}%UW(A=?*;y`TJa>Fh@p)vm&I`C~sF<-~MdCoiq%4#s9Ir*pGz811c5i^5BE)y!+^w9Ti^@EWs0DhEp6>tDv-b8xwR_dnt59kBSSd-IKWDiPAE7%ok=PjsMvwj3mU?z%#OA$%$84^D+Nl|+9180nm!j2mdJrfuwv2<O*_26^g0F*x+_ueCDY-6Wy68tZ1(qQWWS6R4*b@)G0+p;wN5t~|@w50t#e@Zw2%}%blpV^>zCG!iK0Y!xV?Bw_w7hrMo8Asg4J$*OUIo=txEJ#p-5n*Zs|amZFW$o4zK)ygkI8t8=Fo?mLuBv!{6M$!c`Q#rewiOahYQ>Zc5a6Q4$SaO&rxes43ktR;WVZYpQ7OT9jEyUmdP}dZXJYy=o$z0LExQTkyzCi2U&|kNhna)Bg}uQzy5^ww_4O$-Q>851{qIIr(EHylEX>6Ws^(JJca<g0-=2IBuf%S+W5W39zm(1T7i0RSn8Lrq$6p76wJoE{E4q`m_7dppW!AGD#*Du)&Zoxr(J1KYAM1nUQ!~dnp;l6_8U@uXQxOsZITe?UnQF8|HVg3K_CaS0St*{p?a7R2}%73_=b<qt^5tCuTG4!V;B-$yMOZdd{;$$Jvm#i+1iewLCAhI?aXS~r5E$CV#^~SCysdsHI#dB$Q3`jy9XfB8~7>=NGWL9_FW$(`RB`Gd&EbwP2egbs^#*qjpq&38FyXgO9PT58_q>tP)*U0#VBZu-{=v8!9d=x`SJw~_3Kc01%u(KV7u@Glrp6j#XSHhN4{5&$_Hgz$&z+h2H{E>^dv?IE><~SvJksKJ#`RQu{Cq>YzkLVnXwyU%#$q_64^=|->5wEIh62PyE1rVm0owj_vi`BJWYw|NWOj<&IWUn0>MrSCjjH|OXre8KL0hQ6&wj-ap3ZUXW|PM%w%<OX9T-oK8@YvgI*rlIfjYDG#j5Q2wmAi{$WS2a6kJ1zt_~s+lBIK#@(TyQiDkC)ociVbQK~-SC9%N%@Utvf;*grh6E0yL7t3Ujh|lz#zxjQ^2*o}3eCBx#!Inx0vd;CgM=MNpv=f*c#xHZWPby!Q%0tdq*wM)i*aY1p)>t8=l>(-rNcZULrYjw*GUL}TT4}q3h>r?)L<D|Rb4JMdxZ9pA|n^vyfv(zjl9|%NHbiMqD+%F;d6;;a<9uY8kNcc59lMY$angMT+5)nsLF29z;5RCF{G8VWy(&`SxENF>)$iLDjykdKv&8o56G>L^eSXtj9ga8J1k=4ib4pf%aD`v*bVXm2ys0>A{_bT6_IrhF1HnEY=ma5Bvi#$;C{=whhBx{k}v=oWw44WloFS#di9!NnETLCbx{CB9n0NOm$7gWtO-B8sH)rrAKA#2I*AZVJS#9ge5k>ca8&y&-);Fij+x5L)*$FQ9m#>@66^1|HW%9Y?uw~g#buwU>BX_GDXX2Qh6T@zqo)d9M{pi=^^fJWvp|H^v1d(*$$^Yl{kK4Kq_E5FpvdF;`|!_zNCXp2^aOA7C7(y;*y5sbhE9f#<@OM`&z8w5>xQCMgaWG|yHwg|EZD~WKPszc<a}TINRFd=QB<z5|L&_#stlH&txTcK{v`(OlI*wxlRVJD;R~`_d`d?4L{kB~c#}Vq;jdUSbFQp_kR_`~N$hKa7Gl1mtF&Sdec#6vwqQA2R<KR!-u81}1u@jOJaz!cfq*~j`0oF;V<y-fWtK1eW!53Uyb@W_QxRMYFLXrKu!JK&dmHAwpqmk*_0TaL#I-H<?$@Q#S*39dtW<`s#AP^ZzE(0h5_Zn&t=4{&<^0j8EVYqH5&$7V$YD<nV7r7iU+ML$o&)plK`o(q)WzkIi9Rm6We?TIW*L{i7XZ*!N7@0Vp;Z_hWzb<WVT!TaAhN};)vr8SZMXA%1poj${OaZcCR&-=g}2_ekYgv_zBySM{g`vsR;SJx_UOj?jKpwWIQD3GgNRc0u_Bkjz}G`@Z!@j7FyuaKg^UgZqBg2|Z(uTDJj**p78U<Q!f>h*mC4VowJ#)MamY<0x*}J_Y)lt897Qt=jSQgTfxuu{aajU0-A^*;-~r983a<)RMIa!DGIru5(VKQ}+TPSnHZ_(EhIU+}+99)>W`^4mA~oS`;3C#AZbA~3JH%9rud;0kRf09@I48-Z4wqjh<d-5?cPHz4lZgwrI)_q8(iznx2G4Yt_X0_QGNhHYfvg>}x)7(tP$TQOuFA0%2d7fMJ}7m#MW!e)!Um4DvRCdhd*rx|vk^C&BR_7hyj{)?5sS|iTY$U1Ck|_2vgP0kY=VAcoM_&Dq3AR>&w1FOJC{Kmbx1I!x2$@~*S@$~`gCoil;t~#rGZdwA%pt8;l?39s4nQ38qGPY^IE7BqL{?7TC;&(SRGy?p=mu7L0uw^<JBG3dS6Uc6*<Nj-6yWLijvI>J3Ye!$%rrc8!1m?04`UwWpC7BK*4aB8(LuMtBF)QGv8{fCu}IpJ6%C>pmye~VjPY6XI4&8yqzH4cpWz}nB;X}GW|Y!Fs6j!Eyt^Gjngz-raf6<ov6s^2gDQc>)OK!cxhvr_fWuT1uF6?pe0BN5CjH}@st5zblda2G5uw?!-_pL-eVr?3it7zXwtN0z`s<Ty>zCAWOmpx21Mn*<<qou<|H<BJgsclcy4T2S*VAVzG~|_+XZBYsH}hz>@v*ADWY`6tj56OICe#445GB71Qnu6*vz4MM}|=uR3p##><usk@CDQ$1Qk3BLGxPqWf)ca^jmM0L_3n~a#kLRTIu0gF6NRL_r%GRgSTIPIl^d6!qMBZFQtGEkv3YdM1ZPg**WxW2DF-N!0e+=UOr;|o5q9{<?U=g9LNM`YH4DE;fmN#syiFPy!7X8`4#Vrmm(1h3B6%m)HlpTS(OjAZ|i6+9c4%w2ynDou3mv5`fSP6Z2Vm@nmx}^W;nYLLW0~w;?VD*9;cJvW;BDxG7#UGVKm1o{;Rr6uTi9{(xAG{MSN<PqZ>BgzPSj+c0d5an4qEQW>3!>ho2jaB_i?k5zkrpXH(i0sLpdHMd7=3hD3`IX}!5WqxNj#Ql5+dK2+{GSenqJ%waL|VD23N<5LN>0)8SA_h_7;GQh}%?Hbg~03YJRH)zl?Y{N=N*6%=3tC%wTli?(QUbX^{TBB%#RZk_)shA5FnCbT03DV|~_T8Q<q^KiXf^81orFHLEQq{X9I&j9ks{tI6gHS9QE!n`+o2Gs2CA)F0QoD&Id*gVSd5XEs&zL;;Yj?oYG7tmPAHILLTcY@0iK@bx(+=|?+%*ZFab`y`e;n3991N2e%&VoX;kJ*O5qOzfpzXEPo>Jeqs*<B=vTgINHVY(SWk&b5RoQ`?yl*WugR+V%G*ArCJR=w7kxi^Bsz$EwV?~xWx>Zt^e9&Y%G@7q9QO4+9S{QlqI7m+7XqW_?@V}^vk{Ej$1KzEGR<h4x9IJ0BPD4S(tTqBe#>LsU5Ruc6>hf={{0u~xVt*8z(5z43hSdO+2)D>oepg{g5MmiH;KmC&OF@Q$YBcGm2eel6W6C94>NL~(zGWZuL0>hSb|30i;6@&!5xHPaQ-Ybr`Pme*zL3)=qw-i{8WG!y0Ptd$Ik=%(iJE1^rIt~MqI@IH{adF(bB9$JnM5ZTKHN(gfZkf0=bknqJ@sEXy?DIbFU(ryBwi-+;qR<1(lnvIjT43vp>YAoieoZqr#A;{Pa++gayl;l>-VqWNC0yl(+3-QpQMc-Tb{o2M%`S6VuztAGG8UOsv2~Uf1pYNqq;=*YtP9=8q8)He8PTQmuqQ5194j?Wzv3St~=QbgdX8te`U$v*esjVZGyt>!?u*s=TPS{P$%@#>~xgO;~14tKmKa;0l^;8cwzjZ;}=MiqEmk41vLJ#Ecj)~MWkj80Y13^N~OON2LY}sH{*9#pVX8&h>wB}@_2eF&>MCe#2PTl>K5MF&i~Z9oI_t)CSq$)T(J_UiWsLXg5gO&@JfwGbGWm2^vMwliaH*De|vsMJRz)9ImG=OPpi#W`JunjW8a)u?wbK5)LLABqN`~E{~~f=dH{fV!Y%!*6ePVd5{P$i9@VBQN9IO?qKdz9a+5nkm7{BRQZ$t#2+~xEea}m`q@yG4(4W;EBYq}T!K}!H@?NuohyA=}?QpzvYYMU4Kw%&#W&bHs8s&kjH!M+6mgcI>14U4o{{`tLGQpA+U)t%2KQa=t24RrEfjv)9j_GBRf#qK4=U_lb=Sb;>h2SJU#KPXGK_Caf>41>H{}!ZH+XS!1Cv|fK!)N7tfE~-|!H+FypyVfsDQ@LWPWTFG8t^<1z9uShCCssN4>k!=%fKtR<LK^P2H&FD8jC<A-kD4p%vlR;)o)^sOgX8tqPK$Ic`KJsps=4nVaASDhN8=*dzAtkp=j-=Lyl#HusjAgAFAs>zzPI%mJ<Coo!(RPD;;nG+f>kc{=t>`4@8{LGpfZdzSaRa2k1=>Pb#wVi7abMbfT)Q`iY37gv*vpbbQ`jY~nI)&T@g5y%|I3@l(Lti9uNj)4Q98Vy0Ax%r}1hcpAG*+hRp(C}lM3skLuYINQy`b%NC7A211|V6sE7M=HU2F5`pJ(d|_MQt|OpQ*|#vHOZS!1NxI?sBInUU>0=t>~Ju{>#b-F{nTnKY|km%v@p1C&?d$fSv92G^TG)0k`ISEWqU&6vj5o;AM^#N_<(A>B(K9QQt8N^mx*vFam>h7tIul?9fN9uaMf+yw0XoVM{^n*L6x*1EV&8AUVPARShZifD0AF3Ahp3b!+FLUYBSZrD=GB1ZwViluTh^Nc#K%!>R34N8nI;QHISw-Uv!%kBSX6b1C-2W+VtYCMErR$BISE7&{zd9XROl{yC$C1vc8cpNP30iL^zL2AGGM@{$1yBT1BUBEq<wjMB=k|M2yJ}n-AHz_xf&f1Gj?2o_v6WC19LyiV0u3Kra#0mq>|{n+m;R7$B?}4p7OdKl>Uac2M|#tK7XELxiSV+_tT~1w^oQ?9YTiCxU1b&zzWBVi;Jg1AEsOL2w|-cC!Gl%CLcN3=vhyM%T3`XCQ9%%x+a|CBE43egXZr28<XZD{>ajd``h3VWQS>%Xw;FHHnT;Ko*qPdIH$vD(o|xIc6G$1lnP88RT{+Qa8i9i2Sk2XIq)*9htL-$j!0<k%Y#`0$_JXZpPF~RmnZ%0(-coSC{iXkt=dALcz2X?_hF+vF`1(s(=I}W{EoiJ>mwhTTf$<Q1^t-xuC6I`R2=on#j#(Q_Q2Ya9KKS3kLsanVXifx`=Q;qx+-W^zz7fajB95eXr@kBr9;fo?>X=M4rIPKtM`|e!rbzy3k+LL)#<|fF~=+Cm;(Nr%8Dc2?e?o^8G(LFj_u8r8x-(xJo1Lb~ABxl#;+%H)GF?ah0j?)IoF(zLgH83;kVEj`|x7j65QBfn*l72BBBiKM?k--ei9WLog6QIt1?PbBVn`A^70yZFF;u`DsN`4m(4@HAHWSggbNFr#eAxfG~0_vfN-TU_UaVHcj4&*w*QeVBj%sk%WOg2QfCf4j*4@k(j7?50Tyk_3Ee@uQ!s9ug8LA2EVx%S2z-m<Le>lA+<zakyX%qvLnLpXzmyq{FlPt$i7cVD5f<oJ!>o0vWYBQq#6Lm$QF%Azgus>lfJ4Qz3n3>XS>Z&_wgUm;6VN?f{!RTv3`R?W1%F>RCB!L$(h_(p8>RKDx*?!ni1XEhvYY?G+kolYxFzFDCxl9PmVPSID#(yF*>dwLj$7T$PT+|KghqBZ#W`yU4ci{GSO<<uYXpNwwG1egi_C-8RXDKq(X94>LF%!&!hslSAlJdavUMJAbC8idWs{gw0EYgZm141Ykf<4K&|^|Iphy1(-WsqcT*XR4ETwIHag`Y9aLgzS3bZD)qOU1+GNXPtBdvvp1xz&EifKHj=2_Bm|xsm?E9C&g!hi!2d(6BDf7+qLv(nbfa@K{D23i>wpO<PHw4scsCX+v!tXt$Ol1@g8qf*n6m?J{5-1WrUe9bN4Jdh!fn2-N169?X%MY^K$VR}B9=wzhL5v_i%F?+>zalL?nTqjK0*sdMahG9XFqE0*SojNIGQG}fB*qe?8%>20vx4x$?dFzD285eIL6`}WIm<>lM)>1elyqhYJ$BW2z{=lW<JJ!?emPq(iKx4-YvFObBUo2c9$z(dMWe$y6CUkWzaM(2Z(-LzG$ru$6!h7TZrRo4kta!1gJS<UO0i<-JsOy$()E_d#K`k*vI|sI>s1IxL;4EZs2K7bv!<g>l8GGSq!k%p(!g>CvFES_z0OcBFk*qx7cmWsy8$t4m`<3-kC}ZgDWji}KoDQZNoez-r^-ZCbMPQw7i?;Wz70k|33w{wz^j_LSYHPKlKRPjHJ~(AhHG6jR&|N~!#Ab0XRep71`KW5qHj+S9(+pJMPoP!?+f7D@Wn#5__VDnCByG=3zRH%gSQUtlB9`*LsrLG;3z2HYhM30KplpgJ~b3f$&_P!G8=yYj=0fC<e|>WPkL{#L*a0sb|ldX?VSK)DN&=pF~5Ejg&Z@~o^V{|226!*<uHUfYb+CPS`K$%CPJ8Hoyl{=*I%bA`byRrL2=^_hZJ`g#3WARvXd_6!I7LsoXll(xRCp6Gv`R25xhZgx0c24uNentZU|8;xgO|7Ca=hb5|zZmL&9{lWDkjqF`=<@p;Ds({s9o|U>>B}Dvcu3E>W%e=hY~A&|rMW#q=K++E;~`tOBijua@`$VP!rxn53$prPujAc^#bL`3-M9hJer&G!{nBg`zp<RYgS4VTvH0@>Q7;QB}F3>)milc>itZItm$8cbB5srPXA-pCgTynhsA|=6q-apCg7)Zw2><5|7nf^JolkaA%4Z*GslQd6Vum=Ts^iQ|Ch{^5d-;P$5pJOH$iG9FKl&c-R|afl#P;_8<gEg?;5)2OxBFL-Vd%uKNVI7nib^*sTe$7`DZ=DW*3mqxs0)R)UoawWU6d>sMPstbD3v1135uDyGRWOtuWoy<c<LHB63)Q{S%-%t-z3zDNKBn?~m0J#<D9u6E=+o7cuqI~ov;t@Ip7Z>Bh`Os?>@^_vo=QIs;jKlm5Rq3}{PiGoQL7q~9!7bYuzfAS8bYh8h5A(Vy6CXQCXt$ifXh7?UxC~6f~9?73;M_DvmiBZHrJ=?{2GU^fX2wnipfQh|~jHOYs55<r?03uWX^p_lIPaz#8A{$nLp)yZ&wy;APKw?1}rc*(??zPFH5WdZQe4COjz7vUem3k3YuN6BE1axV`?evNXZ{ypV<ic|oJ^u%}o!>+}HReQ@Y>wFFh9_nwH17)4jU1;_A_FIZhcRSKex&P}L4+5%6`v#j0PO-;5OW+bE5ho9kPgTZMogq-$=8O!?rS7AIu=@569zV78K7Xzn6PzH1lZdHkexk}ABZVc>!1n~8fDr&OWreF$Ub47luP*4#_>jHXChicWK$}4>{b!a7=n|sQ0B0+hv0|)@KX)-fKQ2=Qfd&2Wn!^~R}k9H9X&P|Z27Hl_eEt}6U&A+Ly2mE0(UC@H~&wh`VOev<&KBhF^a2g&~O0v?WK5m-h0?b!Y+;poBAu6C-VzI)aEpa7nR15am+-rkjqlL=&RDjhiKU6Gwo+_5B~R+Ng<F7Fz9Zy!~>fEE_n^Phz!*HaXC?EYJFV(eFTj)S+shTYFuWery&{H4#rd&o3%<586&_>OFRZiQif0AG_XZQ`@3v`kmb_0k;sZG%8LuHhLEzmwF&pFkE&x4Z;|&+=asu*DtS~6Ml3-`Jb`gYQ5A_)G>^sdnKp&!?82%6ouD{e3eYKaDjST;M_?z65y~#eqbVMtTBATq)So|{kaC#nWhDS1i3+?C6R`s^jM%12A3`OQ_ipbzG;VTs#5Yw<jy$g5Qhwm~HBRd9AQ2%w)KIu`bloW+siFdJR`~nPs(WP6Py?5FcA13~YKWgxmC7;^_<0}a35}xYK}>pXn%pxIUaEwbpqlEt4N<Zc`O>AQZdJ-t{5?^7q(ZFp;73f(&pf90(}zpN@d7bM&96>@ng`g(!wgY_JS;jugn{>;2_&=SFC&O}xtC)P#DcBYl%ozX0bPxKn8jSQjul5Nn$;9W3wi%ngcl`knBUKI65)31(ATGgmpA7DWlwW<2H1kIyU^<6WKzQaJ)Jee)kpl{LVB1Zh|47uZ9O26v@&Qd()GI%qUR`iq<L&g>v<Hp4sJquFXTq@LPDPVjQs+z4q1?vvySXWJ$>4hLI6NR6)SXp4|1niR?4;pvOU=0sN8=EPKiP?zH&JggsskOf85qf&gK2;ZM-)X`Xcl`^-X#k_1j+Bh?3Pht1(J>M9vwg>4c<T(Dv5s?Xsvd6alz@+b9dC=UlXG)WN23k7MLG|8GG=Y78k250Rsm&7eq(D#p3a;djO#nOG*I3?(+eDy3V@%Mb}Trb@#;H3$knM&iyeSHZfO#v=I%Ie0w8x~sJqm+w4>6%isPBEPON!60xkQ8h#s!uCYv9Qp%$juP6*I|_#p!RU2PRWrSsrp{KtML2MheyF^&&vCsiVV%Kg+(NA#F8D@}@&}lzf@sWlkVh`P>CAo_PuLs6KNbb)8Q~GAAc?Q9`|<KT1cAbF7ml^#=*@r<nRz@x>D7z$O+>EGt9d(VHo#j9$KDYLKGL{Y@k;+S=X1cWKV923*>>1lEG+U8hIS~M=+EY(U9>8V=NPGD-Lw<R5av@Z*OTU9zEscez$4;SU`)b_qKFC#gH^1@;wMc}Lwy-87~3&=*ER=5AM^DGmG6;~LH{1DeGaqDwQ6o6Rf8J|pap7AS6J1!J*pZy{{!djISiONKnA~iw5J&izBtJWLGky)Cr-`3Qz-3;(e_LyOXR^Wz$1zhJMM&jdSQ9~hjS)c=lH;uqc;TW&}0>k>f^Qo1NY3on;~##*71lKD%UC-LB-&T@n#C$V`PHo!Eitw6}|4!2`8$Fo4&o@oh@5pN>kWtftUz@;Sn9jd&F9=qz2;rb@yHq#1q<PSvpR3@(`#UYw{$K1H4~NZest}W^86Z1TTUr1qQn0i;mBCrZG*moTqHF<+e5lUjfc6qEEQOP}q@pPdwM+2%ioY5{-QbsD09dt#Kx(q2H`t%)v=V03X(Y=~I7_V!mbyhFnA|<~-8N{KfgK+7Kn3u>M3{-#}=V?GaW#ja~wslV?JI32ABB9^lq7O+|_@kVSZB61<w-0jl~L{wKXQ?1d8wG{FE+?2amTM%whOilX3KLzjp15-WNu<yTe@Nd3R357^z|UguQ&2l9V??f*O;3|Er)`rxqGC`B3?RT-;||E*ys7Uc>fn+PKA@i^b*S(iIlDM7gZ#SEj(v00Oi)S?qAvCS9Ci^+t|W8hm^2ZeDfvN52zU~~@Y5}d&>s96~fF?}V~?60+yX2Pc(Lbx*yAYxRWBH_A$+zv!>S@ZtFm3C8ioWOrc#2@Y1EXAajtqp~51pF<km<PaS2I3IR^hpsvr}@+z0p9<CwpYQH^PA(3a{IEhckA80!g5_vRqsO>E7W5i_km$O#^qF*39MfBr}kaL3Fsi=1&MX8Ff#Jtc?kS3%rXsJHC|;l8TnpM^K3C}l!jgHr7Wg2QZj9`*(KNadw9iamP4A!K6dh#G7%A#q`vUUu18!XKp9c_pvJ5Pm#!GANtjfAO0Jcv7K|XT**33okHCa~96cr9bTTh}7=qE&-W@E-@)t@xN+6CV#9c=9ZjEO&B#+WQCcSkLbySEwx;(xB=DMqic2OIr3)Izf)j+mMD(*uBW0Yax#y0dUw*EHqYHKi@QzMG6gP_}M6P{w1LT0H(Dq+Pqf;T)UNG2N2zzEFp7@tb=`_^U(E7qpC43L?@CP-K0Nknx|gW#CR&r7D%+}X+;uk}WJ8`1Bt-eDG~OaHJo*42|&I0g>#ea+3cvx{lUad5*l2|kPwoFFW?)kJxup6AC3{WMSE`0kE6@31$7G9EL9$7@kF`jS#)MDKKYK-Xuz)=N3*T6S<A6t?#LJmT}1Y3tZkM3us6$$V33v}=cg>x4FhV5sf)9oq~IBEd}hm_|uJbT|c@d|3!v0C0n~lWMJ%AeZvMVKrfsLSFxT2c~r5EWOjLp;D4=U-4{Rbvsc?=P^xHn)g0$9;yDz3W;r902|8B(^sys7{yVfmFvsx=O10NwqxfkeJa)sHL6(ha@5$Zu&olEBh^eXx!uK0iUXj2!-N?s+K*A<BpDpop5#S?ZEUAC!BEAyontnVD1w}=W3qGE43mZ$vIY=z@4Ck-{&g7}=b8;#bhLl|A4>#Zd{8PT4iL&-Jy8nZpE2zk<8CN6{eo1+)&M?R(X)Rh4ANDtVcW`4qn;e$TU$}Cqi<X)xrVF`4=``mTIl{zMxNNB^~9nHoeS#&ETW;>DeF4^ULn{N`?dW6=MHd7BpvuVQ+)@$Zf?3X$C0;CP~J3Fo}J(c=j|_+?5o7RU=K@2Q5FRINOylVUiI*k`)wG_L2q>R@5Z0LKWeJ*_$&Cq`#*xm@Z-*lf4+SM!+&w~NJX_b6(R^{oJz9i;Bpl?m6a8zOncMnFRR&s%^{+{2=g28Lx{(m?RQ!Uz`@H6U%tHeU4Y=PLe7-ot{Wa}%B}}t`phbDkieRn25B$&7Cmz~{51$sJsA3~dW(p5^$gacir8*n5V~tAklLM6a8zq|t<6EK#D*U?N>T&4)VamxA=zOyV0tPvAS?>MQ%Io3S02B0ZF8kiFN60VqQ+kAiYIw_TJxAsF}K_ydT-1=+<dCkfHqkd2NxZl95AK=`yJ{`Phn{(5@Tf>ArhcDqmF}CgG00cJt*n$zXl44XoU1;Ufr1)PoAGmC@i*5=;v`UF&Lx*k(m<F&1wnULtG55VjxuvcCS>9Uy$euE+0l?obPH)v;r`iJzPpA{ugWpm0Dr{Hfby$nlIcd4_s`%2is+Hd7PUb{E2;q3E#Wei9QX9dq`Sy;K8mH+d?(M5*(#>WG~+Q-4b_);M|XoQBt_&co|MR%39Mgk8G84#CNrS>*)%A$<;)bVSy&FuSn3kDzWOv@D*qhC*M~SFQw_v)nXA*Cnp5a`<k>Y8{>UU{mYEd`;O2<PtA~@ZXjmzEBNw5?Sth*>A!k06=AE{HwjkY5SK4%UPQ+4oJdbv&C;t|<I_UM^=&JS){VtCyZJE(OY+0}vU%N~f+ELGZulw__M1x;YR<5+d6n!iJ&p>M7yj(k<vK;*Reh@(f{^9J=UHJA%Ds;-zjBbv)M06T$KU47AK#&{T)Pm?&D|+DEieB%m0*16Zvehn-A1|mm}6s^)R-r#Fh|GS4#HL>y(Pyb)j0obW+(5MB5&sSk|}le=ky^rDJpCEVqGqK3x&gN6n-p3wmR*{h+>DMyE5E-p#nr0Mn6_k`hgPAyof2%x|B?w3LM9<rx3sZO_?$C6>$;6kIsK+<wi4EE+^2TkVhKOBaD~)pE?K~b$;2L1c?q$QEwJx3y*6D&HEW$6zSA$!dhg#1g}^DA0X>GL5I+pGpcFv%2!a<HC#+xI5Y87zxc!>BPP&5m*yI??tgQh3?>1hc%F?2ldPk<8JVQZ3(!+%1vB7my<)*k7C&5^he6H_WaNfUTA+W=U4?0s97K^}#x|RiLPVOe61&(YQ@uq3C}8XjRtw@s_Tf;iCOY1ei*Hu1>v8sqkGad77o<D*S*i4EiSbs!z=NO#tr&y&0&v-bilWDh8|V!cil|#r3JTQ=I)eOHkO3uOgRqo+21?;BMzSpV_N>E}QlnuQ;1tnQiOORSo@$I5wcW$6Q%kArINPpp^cNsLrlBcg668ev*w|A^Eg{^tLTPEx04g6IB-Z@OHzen*93=Y?v*I15ErqjwHpTNtZv(pZ2H-QF^Gkr25_RTU45n*+v{ejC#@*zG;t}9#D4%`CnhYQb5owEuxooaM*_HdJ2IwavL9;LOn(nn`Q<1GXk}|Ps4vJW}7QF_jq2rDoV11Rr!73~`BSE=vi9${^m24OyQ8<4vlr?^-zPSII6(e<6YZ@*IBntae$z$~pbaEC238a!Dj5hhCbfjqM=A|2&HUdOU6eK+hz^81NaSC@@6gj5t1U3bt3mKiCIulkv;wGtx_?xbE4wZI<YwcadwYsDprz%+!IAJVqYECToHZV9MF|qF9q{A}nGd?Mo1+UL{hx#JHujS-e@CiQAiQs5<4x&}cvPUHbgybW9mp$0arwhQ0+>=eWkmr)?IhNK6iFMlLVR#`MbW>a~vsAa41a-iyxLs;M-XSM+o#+>rF!(lL+0Ua)qGXT`Bt@BJsrRQfDhRMRrbfvqjzR36TLyGhMl~(gh#M_3yl1XN5<l(G6`aM1$QXm{V~2nHFRW-6f2r_QH)>78JeVM4r!km;D_a<PanAk=9Es%D7^o&g(JBEyHU=z9k^DM!9j^-pqJ|Uuu|LJf41H9^<<y{Hrf~oQAPtYrU#-Aq1<HDmJCZtO0U)t@;bC<hxFX)4G#6Kc%l?PXw>md`y83}u_i~2HGBGJZ?Oe*51Tb1}cD-w1?RP~b^1JV8?L*L`djO9G&;yBKC(vl~B=Zi1w~hnWR2M>su_V3DY=x5m*t}UYQBy#P`xG_m=S`%Jbf8O%W@%_GD{rw|j4pmbenWIA&+8k6fU&XSbFZrD|3NRnNdkGFlXK3=)*r;XrDWqa3Ty<w_!9=c<iCq*#Ud+tZvBgOIEu`<2;hd&9R+>3O5Ag!&w?jWB^1R!RnjAwIDyeY`6#cYrW~X0OCqvy7l+uUS1G-g1JOT@Nd0r!kVNY<IjJumj2^1}wVQEd62kyNU)Xs2lw3PxnrggradiaFF2SIJ6ezKO*AaYHj106DJLqo3k!v87rB!!Xolhbe1S<>%d1cf~Imhc`zeomugsexG<G6NLnirJxubJdSS_);b8+;Qp$sgX@=kE&E&-F6|YdHz023+$g$5`cjlL{XFx5-v)F)-;*25W^mu3H%*MJyG#F~f^({~NmZ#d-(ryVRYvYCWZhIzHs{O`C|f+31HzxSw(kk{f@%cb&N(wvd)|g`2$Y>0{SmfGs1Y(^l1L&03?j;f!ZF;E8^wXPt@N#&S#_WF$ydHNg5-83qQjBuHEwhy>e|!`0q!b()v@v99P7jG)c-V7Z*r(09I}e1$X&7%JkDn?;_~OkzXXm<j(OvtvXY(Je>_Mi%=;iw&;j^i>#7qQJr=^v}euFr+GntO+{=;9o^v1ID-6rwBuWEQ}eoj3$kswJC`=!6-_ro(m#zYi^BVSDfhpD?=6)AQOE#brtJW2taO&b;tNvS(z}nuq+D?qgvr&&vopd$8jcu>B7E#w!!eYme|6zmp`f-&GfQI9v2tN9k3K<Fp`(Uw>Q_~LXtW>iwkFW>Uaex@&<5g*u1~P9DRDM1n>xCUn1QyEJQ4njU%fTKpXHZXrfFkK<xB*k)j|9aNY6u5_m)7=qHUdqvQ1zH#A~MX~jN5j|oA`@uCX@=6@9VeZ^|(Xbr?tLzvo{ABd6c4~iVLWwvND3?K;^5X$hd{jVXm2h3snmLR{6AVP-)db|BHY#WQ>HvkLKMwV}d@s5ikvg%nDMf~FWZImR9vo#^lL8Bn%dui!w*eg9nmMvBrHCFhwRa@6G2x#TR2G$%PrtRe#P|Jl+-eoIZ%31=?aJMV_^u&4zR{Gt!ix6Jok<wN38{mgby8n&5k-lDv)ly-{5BqP0r?;|cHx2P&L;bvE<rUBK(-vlWAKs(zeF!hFV6WfM;t13Z1R`=5$E~XT%L8i}hP^9!AjDW!?q|WCGEg{N`3dg(Kju@%IMI|pR<$xXmugO)7j`VUrM^YDl_8Jh+yYUvZ<@^c<szhZaEi={c?MnfnN$A%O;r=Ox(7;2=Tm1uUTLgyUPHulv8ae#$~O}D)st@obu|Wv%Y$uNk%V75PRFUB4r`FV^e($34_!H&?5B%3_2`8)+#&t)lwQw-R%xs#*I|@Hm22AUHIUu{B?C7*7s+dkV8HHcKq#U@18$pUnobc!uPGq~R<|RLk(N21D5X^y!^>C)rO{j~PV`I`kHpLg{S+BZE;lg$a7QM(Ce;gbp~dhC$1GvrOUaQ7yhZR3Oynb6>>+WCswn@KA4wpAd|u<t-jR0CO++<q+F8@5pzovjDF<1r-Np4E*1{QF<SxHE%Q#8UIzI&9Sg)VdX6H9VB<7{JdxQq)MSCZRb%jwljIabrCz-WtaOz1(LW10)z{n0x9e_#5OWtW0goJ*GD}Scm=jUVTNaMx$C<(o%j_^n#X-c8pW`)SvLWIHF$fr%<q{EM9iUqo7c%pyfM@CJqxO1tqx`bTL^-PCYAjz5bz;X@92IXImZxM?kpdAHDQfv?fPvj8cpK-v7f*Zv=LJxybnpgMDgQk1MYtk7Sn+bct=&NxX<Q}+stWl@r0Dob(fkH)g&=<dkf}B)kjQzE^hhmh3xX&VAq^SW{VVI}G$+n=hg(qiS4WS@AY%QMxcNz=}z9)rXT-gISMlRwwgw#OCgOVcYxnd;{%62ZNQZ>ucGSCw@;P<VN0RQpNu88<!mflv37Kb3|gM5N|!0P(Tu7Mn?5ZZarLZO|_aI<4)-2K}8HAnxRuGg$5YCQo+xC2WgLYro>Sl1KD6o5*7lz`Gm#j=wiikpBcETE?JD4z>pW&aJp13ROlv|hQ^dyqNPc4R54_Tpf`w8Hr|X2569?w^qH?dL@CttV6vYOQXy#>9thbDMzd0tRVQt1?LwY42#k{OyZyI*qS?A&fcP{<XeX@&^v3%}N>xZ{ul{7KthM`Pf6}#Oe>-(cWfHBR)C7Bv*-Cab2f?&yW~@sWN@SP%n|fM6iB_ucGu%0*LKe#yB7enfPHPm+)xO+3$t_tkTbhhBZt%QWj%9T!`qDNT60_<xaBH7JMNf>c)Aji6f#@+Ztuop_Z~Q=7M{Iz3&4iA-vo4bH`fIHHS3gF&(<>u^8{_^@y%J?D}DNQu|l%f#_fq&#(bP;mJy=lL-k6!O0}qEpfCy;>xAV*@hgePnFPdCh}$DsC{Kw&G`eELF%BSC{PVQEP;azdnM&CU`c6?VA$33R2nn(&ehPT!wOB&oqWa#m_{i$%LjOM)cZnVc_fd{N3ea=V?o>JF*7EhWJ5RCeJAH6u~Bg%E%F<k7N0Wt%AJSB|N85}g)TMoW&DYZ2*`jw|6S!<$R)Bh&cr>JT#{RrR7|1(vfkw=tg}|6D?-L4>{($>$>eXqV{~%$t<_&?zgjE?3OG?P89JqJJh!(~)8ZAc00B&B8LP4{9x|>k3%;XAQJD-w5Pmb-tu`y_Y4BoVuKMvhx3mIaC!?sdEHt0?J=e`;6x841{=xAKoiQ7SWzHex-Vp#q+G$C4c)S>&^>Cs40=OA78>2azQSkrhA{_!*mrC(TmD-S*Yq)Wl&U)t<_Jgg&B!PHY9(!uYR~imXjnUr8=!$<uQ3SVN``_866WW?0J$po%Gcb4Z3%@*5cjq@D&Dyene^wi4gMRiAa~gZoNZ-`Q<4l9!+CW0L%VwgaFwW2c4hH80<|(*s@=s*-;f;UT3Qk6ZFpmXL4UJr^A&NvgD*(w$)E)9H9%mCFP${Lwl7gZCQb4z^od*k3Db2?w+!CDc+6nh5vL*hrDzT}x5Ed#Q5ds(Gw(hrdJG*XIJ%LM+(73-Ja)OBdQ3FvhS8<VBJ?rVzRT0E`T2g#<#sYtI)-ACTwHczoXRBkFB_9}crN&Zs$dYncjkc=YFlon^_;&GFs2QGS9pI2A&Tc^N3TumWA-ZZY<t}`4X2H4Hf#ti>l7i94LG(=Ev*`LZy7*KJVNYqi<`8qbgPmjY6d0!0#4~;CCD<=y*ARRNWzi#^zM>o<w;+ZAvmGwX{WZ($0hqErXD}gPux!N=d(P2LatEf#zkf}yy*w5?hN^VcV4_Hd6RsdgIu27MF8WeJkh`^MO>R&)k{zVRl>-35SPhCp-Q*{w$aeR2ky%aBT+9LxGh1K)q5h<F8&qD^)*<D<^)D98ypq>=Tzts#$YH`|GHx}UtwGXJ3e4zzdlcS2>~_nYYr(?BRRwwhX!d-h6bH&{V2e9dGwn*aKqTFk9lDt1u)=XST!3_S2&bB0)P(-?@Ne!Vh_w3Ta|#jhwW09m$y3?9f*CT*VjxV1R<RRsA{Ygs0e!Nk^hq%?(A)7*bRga|O*d#dhjH@RI-Z@jr(w{!^^Rpo-S+srYK`6X(Pu%i$netzmtXb$f*$CF=LFi8V0lM(ceuq#>dMp!BxAG)WD=9*jf7w2Ag!WdhS=`UfGMd4aUrR!U?hQ(@I)OpLP;WSv$|0s(%`EFM{;OCi?RmY48iD+)jcDW%~a~0*$rG&rR?Uc2K%akeB)w(U?Rd<T#oQI)KFK-(#$xClUFs@%T!ikhyRz3ETZcx-Ik?$HOgv$hs|mAJO^T?fA8m2s0EK0WJR&ak-A!%Ayif1oO0?G=kfJ<bsE@B>lD$pP2RV2vYO;ko&X8RD;2jH(;M?K$~E?{Uo!UTm|aS`b^<0UO+p4+82dlC@E~k9s5EG>lc$2!SeT-T|5$nh3T2RowNWr7dC8hD!*A8@@kgjv{7Rl3;4wxNe2dzrovH)TOA-rS4oMwsY90D36dKBf#j#1{8b}aFVT%dwL#fX^J2%F0+u6vYBl2Or;MFd?<0B~PA(wH1SVTOZ683vdq*Fp`y<j~!#XyLOG|}N8DQ6;a7oAIN-n<ANISpg~idX^M5#~q%vowEWF1LU~DovPI)aog(-D4jCy^Vz-xP<0<x0sIvywPVjK{fma4h4cqA#HkK!S)Ft;Lwa1-OIexdM(e~9SxFjE7m2%wk8@KpMBfp7rixXrVhQbfB6j`&_nwvEAp|(NXRYogZkJS)v%8?tjN??Tmw@g#x@)S(dJ@|;#CLj;rC}1QVD&@!3QLTZ01~4ErwHVYg>mk9!s=VrKGN9GMo+}AbX835=G;-RX%#rO&44Y8`^q&B_F>6bg=xK8<!v!`3wW_8PADC2~G_7MD9`*mp{@xQ4kCcWB>u>xPBTAOSIy~RzXOHp!iS7Iwg?4B+-G;br^P-DM%Q^Qwb3~BtTs=QB!})am?$^I^3%=wTSTq2?C2$$=T}CLHUo%88=QZoRv3)p_oJ-VKzc&0zpq-wD2P}gyjoTdE*EB7s^kFK;c^AEIn8!MKKz`A}WiEN>LDTnCaojH+k6MF_=M3oVQ7KyaHefS;oQcyTu{JH!(lfyrxc&ZCTJw{wK95F3c##h+KKR^z}_CQU8RaM%y$DSfw@3oMNQF9(ENZktx7SN|f0|4HIm4;plUp+(>}X41~HdMQCJ7;~|uttQPuybwv5Zku-#PS@u0Du$lCd6nbsCRb)jSnWzgnJ2cAQgv4ZW4&(VQ##7O)AUSyUwCuEW@-^?`u0&xh$umQYSyQf61xLE4fd_nsbD*p3okmAE;%3nToXQ6W=;inXtYZLPHt)A<U}|I_hn326mdRziQ2Xv~EbA`@fODL&`&o^qo=bjiSRs2DRsB<uK>>dRFss#ry*~?oqm2u~W3$;zm;F_y+Dw!rpjEv9+H3duuezwY73zX)mEQUwT{=&j=#{9|QCR^0!oYG(2@?|1bfE6rSMTBQY8^LfYgb(z5p*ZFLgGs@M0}OSjoLZ6yUMUni#W<}I4it_4Go9sTCJ%^_>|qNCKwpSpPKI-E_FA@Evx8~$}8y1A+ogsYFagVsQ0;jWgIz7%EyMsi@!f{F1K4LVK|UQ1zhH7jq^cl%6^+5ydCN3QEPH;)R#i8)0#xCs32@y!e+?V5yZP_Z9#E~oI%$2YwV<W1{<y$EiE}?O0s0G<nWd3VeipO#=%%s$yr?rXPc=KxH|9fwYEkJc3f-dhY=WZI>T$u+dVT8;`u{xTnq^|;8nr&(SBmwlnOe=75sxTYM;JMA<HwXfnL>x)iX=!6#hjg)KrF8{iOW30}!RU(?I$i=Jq~7_7tnGB=c^4!<q7J$6$VI`CMH?Q_DudJtaoYANBV#>mz3Y@_eFGO{Vdbi>v_&Epr>(3I(tilZxB2wXGTnmVa2EV~J?kM>L5+AjYO5vgX<rv=JlMS+BF1u?`&e-~8Hi1Qh_JT2X8{l44&S%|T2Yt`&MqFtbl2`ofLNgi3{tx|geQ(Jq7Kr_CFR@1m`Uu?yS>+psM$$0gRG)nhvp6WB2j6LF0wP4X)a84mY3Z_92#X9KA>tUty<ucd{80lRCI`Mr}Pf+M3)POd@qK-ax?V1O^;b=iwFXKk6?S#v=xAZbwE;6ezAw|+Wzt)XgZn#{4VX;lF2)8!6u_=bl&{E98Fkg17xjQ+s}NU<ykf!tmx*)eOLH_M&**u~e*H!IfIJG1myZ_?BJDU7pxpZd1h1D`b9S;T26O|z2OlaPJ+?RNWm%@y{XtX8&P=60DK{U*}Y(a;u$lYsbm=sw<6W1}=Z9?>`!vN)+R2RUHk-9K(xY6a$+YHkb0`mvZXqic5sd(mmwueZTxGb%nqA7J?eW6V_%rjT|k*;sGYuyP(Gf5s@&1|0>iI%IEff~Z5N)I*}vWw<ERCSKfFU_6d$6eB5r*<K|=S0}^CDFnxXegDn^!@}j~B<$va&~)}pwJk@ooqT&q%F?{Lr!-NGSy~VuWZsjlj{k?QpJ#WTL^pGQFEjmbkNp2pqP1fdI>w(HC?~$%$?{aw!tn16E7k+~nBH;`j{n5Gg5%vMS;dSNI#`rn0G8{oWQraYI7qz^t(72j;-?>iShX*g9uH1X<YHM9@9dmtjls_%luq{MhEWxy4eQBZYs_-vxCn;hvu)Ww8QC{Y*0*@6?Ai$DnBz+Wq7L13mH-9|B@kb^sxLPgH25J@e6LVygRD!+!(tFn{N4m#Gnw^1T(>yE@)0*cz;oT|JLB@2>JSo~daI-s?r?zg5P&jhVw1;F!V1w$jZH6<&mK*wj+%2i*r6$4Y2-#xl)nzdpO6f#xiqgleEvM|+Gb_mxj+(Ov;d+cCtM&tTg1WE&_83ckizf{5rAqwOZxq5NRN(cPCERxe7QII7Xt#qJ1A`}ndetEu+wq?I}i_2jx7)x1(Kld<9p?94afi745RW}Z5E%>GTMtoAWtgu`T;=yzOJ3^>H%Vjvly)`C7T3*uK6&I*zc5b%(0g0=k=SfmP&jD<ON`0lH!FPIrX6(40o%&!i6vil=#7(mdWE)k6hZOdQ~f=JRs{p5)(C-Jt`APhD92b`C|Y33*=pMx&Yps5AFJQ>}w^H&;;Mz!*s4JUdC@>CZyF7h^6wTm7jd)I^o)8m@?8~6-?|elcmQM++`&OwHImvro{NCai0UE>>*i=G!c#?KCW9y1RMBUT10hEP#Tb+)-H!`)hGb~5i#PpD}pmc|GbY3y$k~5qmi>~+*=ilIGk0yCF85B^6Ce^Y-vTl=U$=gD%f7jT}3**SmNf1^H2*%BQ`5yW4+)OJ%rmh_l88R!s80WD2U(*qh2$KA;KqBtn`o;sJqvm)qpp)>%e`xH~I)@aUb_%6kp{#9>g;%KB$i=4-2e<YTlIhVEDcpuKZY09}VS^yy`2Iy8^D@X2*b_mwshc)P6=+i>`jgO_W|l8?y^QwBWRsoW@A|pS6>%Pv56NJLvd#k=S-7X7V_hT<=C`cF9Ehg}Md#EuZH7i&Up}A#dz2#G(JWHQr5aPG&rRKrt8z96jqn@=KYCPu&(`R05pO@o!d*yr`9!rNm<=306hPJHO*sqT~W&)vay`KMWzwy3B6$r?MC<yYl>CNl8jv<q@*!rMgcYJ`P)d_HcuVL#>-cIf(GxbC#D9J%gRw36iB7XSrP)EWZUzh)!oLOYI(1Sz?ihAWZI8V;aq5P0A4{dMm;q(<a-w;LK<F(PVlZ9vc^Eg~FzoN02Ne=}wL&!$**mt4LBnUz6t7e^o<F*?>q3sA#oP$MRo{_HR>J`HYm#uiiP>O>Pl_B}|ANGmZ13{833im4HUC`oJw%R3KwRIu}6N&{^vR4y+n`sQmn*fANGl;Hw@s=_}E59rn`;@cd-X#oj_qHoua8X1PG?!)icA-?`|JXefBusdThA#1GuFL<Bm!lkyuQ?6nO?;NpJ7Oa@g1ew0W81c!zO@uTUzkdwR+4VOb$&f#K`j*6hB0vA8^M*ZE==E!4IJfE6}vO~a#GyA;R{1_B;m50mM)yd0QR92JOy02vt7%q;tn^2Bko{NZl33~euW!uHFuZa1c+3I(1=gGcs{a%2Oqbg`6pV(w5c{1nM@}P?A)VyTTz8Zm)AG!wl8t|YBCHqL5=f)N>=$RcpFhjEcwa{jxOPG-chJ?!zj1IOjVAU?v|Gbe83{p1;3H6N(Yx7=H8^m7tNmWlOu3$_y4{bAZZn9;8^y)Q;gGeqDGF#LiT|Eq#hC&tIm5i(zKQ_yXzDUYMDX$S8Y!tn^MF^K15<mkQs(|#mjPnp(-+8`{&RH|$NJAX14K{AWG&`t__i+{K4HKMpb2+}uHvb9DKw(NrabeDu3o!QT?4ZOVX+Wyqx%?M-;@Bd$HA+SDYu}l_`fMLIVn>YpF5OzZ^?@&m_1>*_qwW18@+_&TFaY8j)e|r?37_o(zY`VQa#WIIm6D}|D;e3Ke($p^XDK9bg?au^uR>%uNfzG|k?sj*q^iw{GfJR9Bv1<~=10qinuOL2FQ^6HWN4Z2##%uM8#<^ob@0lwLylMnFY%$-j=fD@c&~e^ZM8xgoZk(l(4Q=B%n^*?asZ3Jfm0XEBixv*elbj`$P)i7h!vx0*P484p%FaMR^ma@Gzb1FYiviVwvoiH{8n(=kv9*T*N(MXE!{?_(P!@<qo$1VG1?ZVMiC&)6nbr=gXjON8z}5sBb$7oZQuvz+0E@;jER+9q4ti;CD<QKbmK5*{_Z)IB2UZ3vxuV&x2d{*NX!C-8tI5DAu_!=1y!-bGJ}n#pA**kZ$pj@W(B!@qLZv6r8fTeK*JYz0d!TCQ2gR(XMHp8a_(h_F0|^>5ryj<s1n>G$!PbdMSTjC*BZOj&iO(9_*V4%H@CqAreVdq>ilp39Z|UIa9J(n39_WDxk;pf_a{YO=EigK3x4~qP2Aocx+s?(a}lCT^?|hp{}fa9=d&ur3QYBnd}ZKKQVMYso|(ZRXClX=K4#-v(mDc@bB|&70TpE#FhsF@S~wm!Bs?Y~tYesZwDPnjU_NoZO5TBn*b_FOz|j02H&o|?l`*X@!@`k~rKW1ou^vM&q1BKgM=(ezN10vkU!AyiTL>+j)EH$}hu$XyXAwXQjxS(r0=e+eC{!45;6XekPS|0UK7Fm(T1G<vLkjrJz_+6$*M74q{}NO(%NIPZnb1mL1w<1ZQG5{mi~L0)ugEJAY;FSf1nWlnzbTd*@E;gMT&SOLTPlvnqfe2})4+fHA(&#=*dmV}U;b1GG#MB|o1A+29%N3DUbF+h*iXeK0^%x(P5|?mvuWLb-kW;yi-P0Y+cd>drG?FL(|gIA3Jq>82^_@R{d0+9f(sHiYimq!mVrQX{sku)3dAA*v(*nc3oq28LwRia4)y-MRk!VAQ#>B?N{Kg$nl8;;Ra`<n6ZJBBGXbhjU0blWG6IuRh;gJBn`jMT+Y0kJ*TYDfdc(iE_J^$(1ud~!1^5Axu1ZVok8vSL3wX>y6vvvgj8M@_BLQs~PIv=JCbPIk1-`%Eq6obu4`@uu8f1VYy%sIiVws={!Bp+_MU5{d@@KcUVH~(D{*FN-Q%9+o>xfgM3cfK{Gv{%;<%nW@D;)d)<~5%$KvUbpFbu=+I2gy%f%+^@{h{b~F_^gLqvTKyRj$+(*_&Ht61x+b5-3T>jXM{U0G9xc03-K8IPZv6q<&Mfqqq_D_x-Hao(H-ICE1Hv>M*k<;<8_i7>kJ-<7)Jlv39B!Qad!3y(#}>>HkX~@X57KjW?3B{i6C0!c?gJSGK3=pM>uIs{7G|f5Ix`aFiYr2|FPCLMwZk?3B5UE85k8E>v*gmBCweb3aWkn?xoVmw^!G<VrcIl&hruVr5wm)KnM&1J@te%oek|7i!NVK~bjqJIU>=tFd_`7Z8JRKpjq-<fwOSM-M4!1PBZ-zsHuduJ&}OE2A-5`RQX-^4H8U2qSi7nmajx7pOEKpP*=SA(vD#^(kSOqR5(SOZJ&oI%{`dB^JWj{Uq<tZ^T4{1A&4B^-zHD8kDdGt_#L>xj?>L^W{H5mH;w0q&-w}*9izb9ceBuI~?PTKA>Y;XFuDY)U*b1@}siKc4}+0?dkoE#_23%r>)RowJ+VW?J8kwK#=x(Y)~|KOWBV$q(a%);7}LD7;{G7o>2#Wl<xU{YHJa)<OB?lOFiPuOM8^jW>b<Q7#C`szvS=sa#5ds)K%F%oBbnC+6j4h5gh>B+@0Rq=NM#$#dThD&@r{K6fG;>wRY|1ETavlv)@O+?q3TF3gRK+0D>Wu3^E=_gys_`x++jq`~NnMHQPXS4m-oR`Emuh?)ZWBanLeX*aKZ^mt(<7BZ+hQHv075K)FeIvWam3{rK*Db;e0w<V?y8{T^TY|5N%jO5BW&t8M!lm+xxalr3lU?l&2LdXN%e;c0j%j`f|Qls5H?4yeRgo238>gCGDH7$T9!<MD7n98H5Tln->FhmXpUgUN#RfKUv`C>$aYMwoFx88AX5GD6z`00!+c{@v6_rKyd?p;RvIWGhk088T}L!%lXmUpBwEI&}3&uGDq1r5+e{Ckkb54<EC$%BATQfB;pP!f6<hsm1)dH9HZEDxcTL#inZ2Y&dj9Of&C)b;E5e!*ySXaDCEgTCgq8Ab?29?;@lG!dSf8@G;=7T89&rC<1dm!09`uoBNwF67!aBMj2bY49Scz{{#fWgP>Rx1h}ZZ9|_LKw`q(DLUfz6)8_<ay=P9ALLVlmLQQ&l7H(qFk_66<7b!n|BrfOKIRlJllJQ*HbmF*YD&e&32?l&5T@!6R*HnU4S>A-WB+1@Nzk)pVvr)8ivpUy5_-zSu3~%g%3xo>E)_!hftgi}m&~_ssS-%-bCF}jHDFMfmYz95{;<{Ks6Ep8&lLx@8Q8>9`t1Mu=>>yCuJ(i4#r88eGMCy2qb2<Gbz^5*{6NTS9HCJA&`mJOP$TLU-JdgHsJ|kd}j&@xkX_1#KHT8!=yec9R3WVWA2>50mBU-x_Wz?xNY(G-$&x6t+V5$Z~<KD2)txge)1KeY~xRPq+tu*6afZk!0Dn;Lgf<)QegGuF+x(Zd+RD|G&`6Kwy&i!p3QIsP~GkE$P($a<illZhtgBUnN9&udW;e=|$Jh6Z45xkvsDYP}P4OYGT69mihfSNgM4z7!Th(d*%@qs&;dqIhp{TaMFSHk3+xF8B1Aih-6rIIy}0GU~y3HT_8vL!6L4#Fy$GCJ#<1tmi?8XFY>-ZP^&I{t6s(1aj-!kTIH6e$n9*4*}yXJy=#h0wkXGJ%zqRxv445K;H5`+l*<q486?`1Bm;iA|0y0spwbcU4Q6(r^xe$`+P>GB?(x&bqGgb+mS2tF4he=x~edO+pd-p{n5M&ByZ_@QJ?T{sEqyf1rAC+|pIkSS|C^okR#ivTD4N=+i1rw4~ZlGIA7DyU69oBXX-T&=ZBK-jo0P0V^2cwyZY6$h$<U{YCl}mjoc-hUpwMPRUxl%V^X#gn$o{TNnmR5}s-r)Te--dA^X;-eN7i)`5lfp!CR^#s3BMe4@d6O4>&*=qm45^T3}gvJG8*kw-tKReR`gG%r#;3#DjJoD7xWDSkd{FqQHo@+CotVDHxhG&MAiUf9OqG$m;sTdOLmw%&}3#lwHu@@p2Hh&MH6T`kejG)ZY}LoM5n)lSyOUL}KJDNIv{w=o*qXKN}@+ag}L3OVfpbm}q3)Xt_nb4;MRh@bx6`h`8G4<<}lV@WRuDsVhkXu<0aK>mQ2ou1e7SWeUlcK!AyY@)6tPF&Il`}oocY9Uefv|d)30gJy$uZyxFhTf%tEB7v5Y9Hx4bbQuMpmeY1d8YZz`si3PJqaRK?rn1``1D3tFcQpT#zSNkL@UaQD;56ylNCcU;81y!0;@H36|0QTCaEMgq0K@1kCyqxv%VEl!ak@l->4`74kluw)+Z>nUv+AD*n1doWqi+jAJvQJ|6D~(p@z+M?;5_V`uacwQs7^SD}zQ`Ry?xkD(0zU8>e{O``BPZ`}9_2)u~DkUr2Fuv_l<+;khH$SS3`G0YgrR6q2u&0@o+B^-bneQ_pXd%nc5V7B(Lj0!Hmn@=^bkF|;V8BEAk4@>lWV$w)7dxxyR1>PE`#Roy?T58j*93~~75ijX6>bb77mG;HGnsU1=`)c~w)%T08FbLnQWX-Ad8v&u};l1pp&%@E7bKBa4}#fVD8bvUvxLh9bHxP0sdQkMabz_)(J>%~^w*oF5$i@uR+tUBb8I>i=xNM%rQ<6klHK#{a4jHfz6%&T`jBR9?_oFFk!RuXR~u#^f(8GTO8Tt)Q9TgR^Gd%sz(q!>*uJPn|-Wd0>@LY@N5GnOC^M(S@b=Xq>=Cw)@ADRtE1FJxl)pkL-#!xzH#BKa}cOfw1AX_E`4P+1r{%I+C(Vn#B>$t9R5di$6Z*Cv!m4G;#bUKHx^z`Q1q6rgJJB$@+YAKG=W9YY=DK3E%$rve#lSR*@wxdqIQzo*bU4Z9zq1NmwL+)lA9po>rp6st)v*d0p9k9^|7!%Yr>8FI@aD0U#~N;0Zq4|bluNGj8^4Xy<`;*|iJRY>F`x*`^t6il^#R3aUinyWUC>d!;m_{4@%;Q<i;ZA{`~Dx~e2bkan~>(Yr6Yi29s){Il>S07OZm-gx{0l?Xqg&DqiI-@%LowoYBtUnfU!0^_Ic<m3MfOvYhnw@Rkx__VqToy#fDdKr^KgXI`Jt~{fek<VW7KO=y+q&TZH70X!&w#+itgMUE{Vs(k(I|dn)ZTLU3QxZ9gr+#tm_I}KVuXixI6!6jDY0Er*w{w{IiZ86HyRtxdPzuS!GVq+0;^no@m7ccS+qvx$4P@dwYImygq-&LI3+G&mQgv~`Slp;=s566x)L^A&Zd}v&Q-mz&<^aT&<<F8!v94{40rLk;YxZ6Cz5E#HWHWxGqqt@eCwMcFtX<@o%`bjy1Guv_OmxDgk(<=NnDs`C#E}m`XrZ}>j<1VfGlpXc(MG9&$k4RRjp5c?JFSg7$A4ptOs}uO~;2FBAQd(GKBmN^s8m~;)L4MH+yqYNNXjC;W0`E;c0Y$R6#VYT>Y;CKh(c*18P`Ev_5agO~T%VLns2J_ns||siO*czga_kMQK*nb204*&HGDDl?w7q*Gx{7r=}?`cqU(}0B0Z(k90wio&%M1MWI#R6<dr#3U@D63iv&8V2JsZEX)GeKkG5MOj6jm>J(>T^Wf!YL6I}X%R4h%^qBX$A<;X%y~>dY#}zF9+xuf^mRrhPm|cX_B(cy<kNWMS#s*m(y%(z`(7(le<AHh?0k7J$!?IyL3JX&8>^c05kx-a`@2xL|gT1%*=2>_)d)u{i_EMWOdld!WV(GPnx`6gxSrTc%eDIFMjy=0+O|{(3o}j3ky(UhTs1BDy2Zx2C2fe})XyLbX{xj&CpbvP!A2gmc-3#cKvKCzXP~cBIDn3vsT`C-o4TV}obSlllMwTuLfr7x1#<dEyRNg|xk(D(^sJADS2bmLZI=hRO6Mbj~^13BHbd-79E(6oyJyyAqWu>*=NH3&5`k2846rR)lq3de(u50?LeQ3neRkhmPAe@a!NA)R(k99cx3ZEN2UXK-ooQbaJ)`z@SzD^L`JFTT|YIdrm+WVANMWOfn%m({%!isXSd>^+vfC#b>eTOUJCjizUI3b2vJ_^7DV!Z`|@DOR0O+iCE57Sv?Fv%|tJ5Z%sb*^(U6NFgMIxTY2yRER{w#|%m|39>1Z-EpVSR?|OFKMNHXcXX-dIoPDutec^)w`qHdH8x<rgcWc{sv0lPu^xBeh<A1)i{^m<%m#CwEkwXox(W9Lui`!{GN?uj+$-RU-^*{pHRW0e5S+tR>DOVC}rF^oBbfc8whxO6OtwIv)FYx!_iG`$r)EJO{;8};*XPfM(aKx!iN57cNyVHqx_7K`FhO*cup);Z6LjiRsGM@TB0Kcg^cA3Ewik`c1G|F=XfZSDyR^o#|2$2LzS4B_4!j(s?<Fcgg?D{vb3c(nw?Jsw~cP44{dS`eq}SVOXD#t3Xv}LG^cIqeayeYz<P-MKq{J`|3<=%-RV@R1Fbg;FEncL<x$?Pt=6XcJq&mQVa3}-D~wbGo_!}c0Owi(q8tg$mFV?~5cA#N+u5q66ens!QWuM)u4gV;ZE$9V$R9`t^#!Z&;{oUkLqk4%z(erTyt9;aS|H)snGOXm(<wVUy6t8qmZt9;N<6lPd?PcC*ODt*$N>gnNJaXljYub~m<IgDXQXa2017P+Fs}%>R@+rT4lpXyVTk3<-{UEClmrjS9fbn9#TbioWlkm9%e~N9>)5bA;9A&?`-~CpTT5;hN@m(w^%Wn<9Ses5*%{UzjGHJcG@hLiBm%NqFYIFjYXJf>QI88&5CN~#x5F+fN%!HO^vs!i1g!!XAkSA7&&)5W%oGJL%nB9T{h$_KzrZ&<1&z)+QMXBvcv?u{etp6E-y)H~RSV3Tl^%|}b|#&4W8V!Z62uE*8w0HqUgKt#;9~z^fp90|KbP{wPv(LmMU`!+uPT@bX99@cLN_DBQc@^ebNiUjmzsd_1*iv^e8-wO_4Jm%p&OY?DA{hpA%JYEFd06tc=ubDA*24b5j{TR8Yfwz-P*b}6Nk}~xV{jk&S_2ozGp)bPG3H(8cqK7LU2h4`JpZ1UKhfRcbpfYN9+ne*;NaZ%+Aq^Iwc8m=f`eief-PuH6x5jTKkAly@0iNx@||weaL6bK+BGXZqKVW9-BMmSrp{`RDjb0?j1AvV`PAF^TilB^9st=3deKQKGqeM((8|NE%}Eq<3&*~-sKEirA7UAYwTHMof44Hq2LBHS63s0e8@+`626<vy`j+d1J&m%T&Y=f8;0@*z`_+VJL-J2Hj;?i-YbsezKpu21h!zR9tGP@)1=s1A2vn&#-|Npa~dU(jn^9@W-x#8;Z7<TXiXBi@j<N<?tY9bDv}@JE#p)qN3YNY4(7JBiSSWgeMcie@_oj&+!-MSE95yk<a4ATBe{2#!sQ}eiCIozi6#6^j*hBKR4PjIhz0Db8KP?#%5LyXFLZoYYO??o=aW|IhB>vFf8kkJ1X%%M(4L1woZzN?r@?ke>c)JG%UT;{iaRXirmsA3M1=wm8Dou*Y+cnRatTi*ZLJ)JKn2Fb*f;Iu#Cr($|3~SQxXEz-@#!RccRXgijW;aYT#3o2&6h+DD6WXDg0=X&6S1ny>3&TWO*I88un@x8L3ta1w+57RCkY#Zdc?5qeNWB*uhPoSD$C2S!4W8Yk`qKIy?E-yRS_k5ccN~DBKP)Y19|gMYOC|pIa{@Tcntq5Y-lfj0nDMdokWl8A6eIrOAFD{rkjM~gE1}J1C=9;^rgUcfD47`nR|Ikpkr$+uj<=t`G~ta)XkA;!;Ah#??QB&%GSdr=D%_;Qm%k8M-Ut)8%~aRD-w{2V?h$Qh88W9kpw?*gLjj%mmzms0>s;8Rm8PKF6VI81}~{ea1E|j_3N%jn~oKJ5*L!?O3T5Lz=@81q(xpv^P!j1xD0EEn!K@qph$#=3>@Kg2XX`iPSZMMZ9)LA8>x#35so*f2BD$2M-%qfJmjS$7o&V}?a;>#fY4BAv|1<-JX~G~b%l#oswX^{qn**~VoH0k@xd@1da!ItnOzRJJ39!Xg0v_k{pukWXS=Qmc;{=jm(-4Ha+c?8iwtNbMx>uQ--MI$d@1@tK*d2b@+P7LDKV09;~b>*U6KlnMYxn;v7z{>t#m?Od;ZxE)7bu?#?!h&I%9UoGBqU_x{c5N2pIVee0QaYjr(&V-o#YqQa2qVxj9+r!t!|pfDV(m$(ljoCZqWN11N>^R{duSzSNPK6b^B2)W<ag#0*<>vccs?GrRmio(Iqx5ieuy%9Ms!=E})=zb+3S=b81n*H_y!>or7BbcWEu<s<{lvsBDx))G7X>8Y7@oWTi(>e9^mgS+jy`HJcd@3zt;rEx$&D8~ikWwnN#Y>9V0`o0P1>5;-WVOR97i7aJ2swk(o#o?@-XI{0HTriTC$c`2tNPwvMz#o?%I_y(+dKfh1bW>;v4hFB0dSZt{N`Z}5%%03kn#h3YUknCk;cJ{<&K3YRRHTSHmZg<>#;|_Q7^K!iy;K-7qQ#Dz7;il*HkUxJx2h1qTtHZ&Y_v%6|Ls$8Q-hR30Pr}QtWKVY;mtM^>Ol7u6Vs{iMX&~Y^e>Fd&);cIC68`zU~?CXX)AoTAy~;c%`)Zx@?pG1b^VeUt?i}0r7J(Ii!DhWG?0zz)~#MX5s`;FZ3Hi$zm?#7{@0W)2Bosd5!|-i0TbyQtlm%C_^cFR9HqW(%4Jbo^i%~uqpqx|6<tANdGE5?L|6A0j=R3;dQGfV!VF633`amoeWJl}6PFOcYxC=YBhBS&W%r6ciiWk3Q{WmP$i$`+#t2K;zu;6{jr(zlz7A0Ny3MBra_+0y9ARs^K!gs8m#q@79ijY<)se$x@Hjvu!$4}`L3D$5@k>TjOXv<pt74yFMOQw^yFnaT{mn7qa{U8^dXs+}qS*NiG**mg39GHPO9R8POEefn)<h-yWtJC=cmUxc8LkmyY@_TgK^>FcX)#3|PBT20VHaHlxM2i64$&5Rk^BZj)g0ml8@^r=>@*_7NFCyPg}$qxH)m}l#~AMdW>zlq2(6S+LE?q!XE%f+ok?yU_z;3NR&uDS91~gc9sd{<Vb26&y65@TwhDOuy8Pd3$dclMF*xZL9!TlCDxnZx5Ek4RP(Vqy0O)MFd4h>mEv1Yb!?^0%1uSIR{UgK{7P#1Fhdo2hhMr;bmIe=;5kuD83&DV8VP^geBqq#*!y^PSf;*9M4ye&utcS3}?rd4L@Sq*Wg!OCP<VarbH5KOxREJf!BkW$!wbq6*%s(Yz2MM$%Tq8q}6SHNBBgB=9Kb#(5HJB4A*@qG3(hRu6s78|I|3i;@1XwA+Mf?sS8sT^6vuAM5+^qWW!1WzC<6sA85r(<ZsFdic3T?)`vOvj1b^?<Q)UAEs#GBDBb*x*!mH{Pmv6j&DfM7hI1etfjFYLdKJ|jKl-lW+-zMd=^tKUqZ8|m2TThnWDK9><8jSA3mw0!o95(yhsr|P3pS9X~!G@4-b;5?{rYSu<R48*tk;gDb5aI96uyc8*edb@xpn;x|a3%j@|Fqt&hK20}o_UpU;H+ZJ_7n6nLM)_v7rut<c=YtZ(BF|DZUzOZpZLFcEz778KcbW7N5A;LSsl!2fwt|_MX4%Ru^^BP@>R!`ukPdThQIQ&=f}=!^2HC>zkQZ;~Ncc^QvQ&iV;P<+uN;6&iL$DCFpjNy{fL$6Zjd{~{_>yZ?Ku+v$gPg4vx3aFn=}b*6vzF^J0`fe73sP9ar`!2?%y!hj^gQf*RmB>kr`BM2>p!X)5L#$Nr@ScIJD=2?&NJXHpV%Z78j*$IlkvDbTRq*zqmJ$$g#ZVQ+rtuQKF&xK%4MUXaXpif34+L`K#VOW!rd+N_{)fx0nmovv`ZFjlccwLa}Wy4rmpHzKru!Ga8s|YokA;5E_DaBhVU1ZYHtE(C$F{v1Jw>dSnnv~T)U$;MB%yv$~JVBxY{tBG|=s0=K<PK;)WEqjXm)3Eq@}!&i&`m2kX~cd0r1LC?sU!@~c8VM*}+H7k@+aK9YH}ud!qEma;iK6`=z69(EbZG!j(%o}C%ZgcOfvwmkhe*g{G+61ZWJdEeH{9#0xziTn~WjUIG2_*GY;2`W%5*m9`*{9u4r8U}b)8v~s;v^qnJL3jX!Fn8mxWH~vDx0O<2deE|`#_;W56ibnwaH#4@6FG+aE?{-+7+#-99NzTy!4+-!8=?fb4wkN;)_uK%8u#5Mswn&a0fISyERYG)pt$7oNbh^Xz$vGiba36B%Hc^^UTBHInN*|)dGfDLnL}XVax?}TD2iBGiH!bM>G0sVQ#;r&RkG1kc!8L}s<+~M?*v9VX<)7TX0+&-yNw>sM;ChV5Z%B|f3q?UwO~Hu(>E5HBrrwDtpP_(KU(~><ptE+d?zZfBc@Wjr_}9}onH}e0*#o4tu$Q#Sj1l;Pz$E-70k)QSbRqd1-BMjBnzPLOX#(;ZXukg61a6eVYv(et@8wYLo-O!m)$`qfQ?pS)41vZeNYyr2DdewIEyO`50{*VYt&HdK)$q*|F@6y??TQgO2kxFy$e}h23Z!+*o8o5-$%QAdTK<nLyuLF>W6Ufjv#!>5Q$AgbfQ=tDxlS%e;<VJsZF=<n~(hMm8}Yk6YZPkKl+lL@xdY^CCt82`Q3Ud-k?%z%ZZghRRxd-uL-^w3L7LuUzI|8lk3o$CXg}d5Xhjm*?F&;kV0pfrC}eJb$`n<l?A5@5HT}!KcGq#w@JS0^PJ9YNP*X0W6#x@CpDjQ#-_kUof)Xm<eb<Jwg)swZt>gCb;tkOQa#vvnc<i{&CfWxB)q+)2q%#o#9Pd3!1__%*?M7Janbim))-wIszjP_)+QXVQwr24u&uGDO!kxE?rjT)bJxr1ilf-$ps0OQ9kyH;oej6}!>!Unzbq@NM;~qVE#Tzf*u%c@9>hXIIEX5Y6<$7ir9h77ynK<Xg8R=1GmfP%1jo$kT~Pv?0VFb2l4vj8lj(0Z1*dd2@#RcRWy=?F<eS+Ce?X#m;w_f@A;o)vD|Z9huqxaC*0}3N*!*Xk{A&^QSJ}5lcV(mJxvToIiKSNneeN8`Guo$x#H*TnQ@v0k$eEe#_Yd~Qaj7A*`jz`%??{sx=$_G)kkf6_mhH9SRo8nzT3$Y)&((|`JrzzPUByyD!LpN0UjCuxz&>HNZ$tSY^uBn`O9E6YDVC#$E{3h<<8L*+N$Y!feEiK=&KV86$+hb~^35QTzYMG}M57t*Hx5ZiVkN$h?td_?QR?YY`({&ObCsUdBailmBojMdZM~h?Fi{S(RB+*rpUIi(fq=oQq^IB7Rj|y<`7|Db1^z*;8#)nnIzCHwTTKR;n{3G6ehF=o)U`a0JB9k>;PC7~46xfidMCLfy*2}hV?Dc{+`V)5mDXzGfT~*pMFpmmCwbfYrrP%;3sfXgPKrGS!<o-RL)7-JzsK@VS)yzcRphh`y!SAZ+ojhg&DXYK0&Uo%8fF2ep|i{a?A^-zf`g)Mpnws=+<&t73r3cB0q8bXMSMXxKb4`QB6c_&oS+F1dgQ<_kw6nbWAtqvCALJ~!Rdhf!_gA&nURz%F%#*}L5JeVlOl_$NhgvqM9GY^fhwt6%obp_3mHTojDf+6v(^R7d-RYlk!%Qd40JQ=k3}lt8sJ|_HA#UBq)~28^MKqONbI7}6-i*+C})GCmg6t12~1tG#7ZJA_(rAf$SQIk<jDmgx3J0@4B|fmr9hj&%n87uvtGDP8hQ$GJ}V2~H{Ows@AoyemX3Y^W>kgm8w-I@K6PvM-=!*S5KM_S#Gp*UZHVhV&4IA*wz=l#Vba`{F^XKJSz7|$NdRPRo*5DVko4t0&vh8ES?7@Vq$(nUA&DRrW!UEe1Q+VWmHElv6<U?iBUIBS$-Nkd1}q-hJ?C;r&HaY`SQR(lM)W(=kR?Lg&a}Tc+r}OMS{$m~(!JTRUkk!n4O>+0?8dwX8?fuN#v`~Z8zFm@TgkPXz71le8`b<u#<HjvjSt*PVFP~!9P%h%hMp*H(Zl9nYI&F(hNomte-X;iF)}YNALCA_agNGC;7L1H3!w^TIq12naOSC$nez2=@K1Rvf5%qrK7}nCbQ@{XBLS3vE()0@BdvwB9&^1NB+dj+%g=SJJXvi6rtlh?{;1`eXlCHF*bc+qs#(4Ut|uOoM5#j1fGR_poj1O`SY=q1Vl#Wf@zmI2GtXFoV3<hvwbqv>sQIn!mnj3yjEzBhScWBi&CDpdgQ5s<^@?y?DNfWXG+^8g4xP$0>#3(XG=QZdgALYEY*#b$Hg~-81L3PKU2Yr_+^8W}b$MDv^16fR7(2z}mfaNd`f?uUxeFz>09-8D3}1w;e8UP}Oba_6>o%+qvFt$>LB}8h)Y0EgOQF9YfuR!INdt=6#3)SQutps)%pryuW|#r}qhG_yow-o<4~&$)529g;lVH5*6H(*y<BhKxRSrNv<zL;iW5kon@wAyqxuujcMOrD--oSy`XTl6KX9kC(0&W6#0#mws`SdU+S7Yg{uPQ~e{MVBc7Hq?;_qK>9?P=JV^j&s%B|W6u@1ayqx=$=_koE2$WS;RaFlr$u6W5PA{NCuQ0mFh9i=&gb7Z4c*K%UpJd6oZse*c^+4_gOFFSf*>Z-aUD^=8PG$iS~K!F4^y;>Q+=M08#kOK7n^(k(7O(6z4D28>|r0~_g)j&95SIFF0gDP&~i>gxg#*rKr;hf0mC{XU$o7AK2ICZtdY6ORGB>ae=|c3-P+H;Ai1cgOvpVqF~;yi!&dhl@c(`no3)o4EKMn>6--3>q*CD&;A`AnxSkzBh3y6l%3f^~ESGIpU{r)@fbvN^ho<LTBL_Vd=jP0>0nhk}JN+hVIY(mSX?&ErxBZe~k8j{9MwSE)rRy3nj)W(ZSvV^hl*iDA&aRDS%K?X&~)Xng?2phVoxsx`-q}s;1rPo?{f06XO3{Yv13^xS>i&UPHdvoHj`zvD6_yO^m>hk%1}Qy7seugIyzbLHQS@wP)r3X-DSQaDREp;2Ms`8E1Su17lM2`vc(Wu5LNu#mCw<x}fozf%)8EOrch-OCaVz3yrnlAw+UWOszUL5D>xHs$(7@M0i{Q%zyX5fB_mxgb493)|HEvp#={!SS%{-f(XolhZkML<O8jAOHZWIBd!`PyntCD@vU3Brw$!pnH&xdtQS-o6T}8cur}=EFc5+4xKM$M4a(Un$N+LUL|D-vgbQAjU_lHIC{W?xfE^C&A_Gbx*nkEr1_?T-LFGElku;NBI`FBjmCAjZy(#2U-C@iw%qCNZm5N73E-VUZCk`alwNkCnm_?vpN>*G_rc?>aB?X01P)Z~zt^cC+s)U1ylkNjvX6`MSiPN+WBonYXyqqsR*HpjcRJer80ud}24(wM$-FKLg>yKUxjDES=UAbiDj*Jjv#e+jG5z6Lo*hO*gOg-^triW{t)yPPXcsP^?hg%ki6R9!op41}YiPX3Il2qWF7iw7`%h)q|Vc8*Mp`Z{46Qs6Wyh6dgM!?wZLN?th2R%25*^2}IHlwXS8%mV}Mw}=?olrWuJMJfhd8Q1{+&qjT<bnr#F9ZY+$Rn?RC?1sMVGoKwo`3%9>b@?MYjRx`c#zR3WblRJgfaF(L;hP#ZMq}P9H`QTF{1>{j%aMyfP!V+>stS9Nl2`A>>7rXy^gt1jBsNxGWVsi)~v-aKkag3#&+<##lqsc*n-7a$-tQLVML;c{V65f{^LVBBZSoBnLjNX?dbD7qHsD8QcC%uP>yJnv?<g2js;7f)j`X<)>1x=U*%KL<=%T++z<&6tw7b#x|#J!-`;HJZF9|;W;fVJ^RJp*Y>%<$)x>Q>AN_}#Y?7UtR-&@&X5-zvdQa%ylB$~>qsQJR)A}60sXkpwIe$LK`5@IE<?#sJy^6%pvYDM2HFn!<8~MDs<ZJ#noIgt!D~%Z|vBnRIog4MH?TSQ6I~oqotnqDi8!JEOZ0+0|Ddp=cve~qc|GDY>+uT-mAC2*yE{3nm<T}jY({B*#)UaepNY&qTq|du>MxQp_uV7Z|d#44j!wdZ*qh@NV!{=%#nM?<qN>K1^VJk_~;*H=-$zEzug-GTcwbV0??zDmghy$^#;81Es-7t{OnR%J9oc(B5qCfl}p5HKjET8Z>8{1DNf9<@*HlscPaR_Qf1Wd(Zc?VQ>oYH;?oj%7S5Rg7yy&PKaIiuU@?sLAiO;?-U+`gUA>D=b@NPk;#bQTXyf7=$lN=xTz^9JDtbSkBjS5u`awXvznN-L!-uJoVlpk`{2G+EeGqM5W3rsN=t6b*Hq$7)W=Kn<l%C5`{CNJ0^l2+NCzCPhk4)8vwJPou9p(T!A{N~K1i4UU|HMkGcJM;4D}lpCq=F1b!C&>}qABV*w_vXjxXUIDKF3g>2<?{GtIIGqOxA))|{h~|ipo~=DX<g-wz<hv}k&qRkAwa4x4U-UZy0s1_y$FnYZJwE(esTAT@yQLIaiWDhCVAzT#pkh7CXJEwqeUNvQf7`n)E_9Mdds0ibg)S;kO>((&Z_>ic-5=1W1qt+d)77ARNgRb)mSrJx0cNdcSu~L;aZ&okayxX}u?vNor%Pqt?<&+L6^R)^H<?D1W+k2{gi?Y}J<}(@K0C3r_#U&(xOd7{CYpF^lFdyf=-2dN>M$rR=f2MA;{303>&;P0RWKW=Q!6F>Ie*ji$A{@c*E?BULcuUkg`wGzT4z!E7!1A0qIl0{<=6Nhk?1>Ri`$3(KanV+5N#M1a_S%59g`sW5n1`@{P+2PkiQx-S@E&SdJ_t3#H!o!QmG62Wzv~JCWNNA5SijED`f+W4WjFwNOY~$M-fKERGMtKVC80xZYq4Kw3rYG9T{0k?~j@5wwNltc_!r8<Yr86hEI_#+wYva7<aj$s7<aV<0Qrehxi3^Tig>7>OtBXn7|G(BY#LQjTkRxz=;{5tiBv`;%3O*As07mH-mAnE><jeq~YCs{`^aoFAKpr11=OP2ff}9<Z^i8b3*>lO>-KDq*ZQ4G!Us}b$=^=K7GwU+-zK(+N>ON^V<fpXi$}fGFOF+Q%2Q;+E0Y!mz1!x?GH|5kF3<~RXLI{l=VB7$~U4lj-p1^4Jg|mPCB}nzU1e&m|c}tjhyZNP`cbEeD7u3I5&1<Zp4j){%pFTxbyKePAlj84-g6t$A)90ki+3fwkouit_16Jm8jIVL(E7@8hj1DopN(1H%a6Ftg}juO3nYzs?pGsc~3M}GwYjA={3>ViJH2RG~-o<G&yzidCExH24#m7C7^0~3iOycTbD_p@34lKf4DXma8W<)o0zRmeY2qr-}*mTTx(iCNT%{PXVy|8|6z+isZ@VN*dwBnPL;Z!RR1L<;#4B-5pic~*Gd<T7*iIqyOc~t86UM$DLjtFM+9!D#_aBYN@>--s?=l|Io{UMhvnTB`rGb^hSgrweHB&BS<6QoHRm+?7Sn1URpI^dkCgY**=ps?ry996t3+DFB60bgKA*<jRMjUQt5T|}rR&VHgz_%DZc5c4ReTd2R|En<8j`r+$NjkQgK4#3r17%vsb*s}@;k=o0g((a;Se3KiG0)2fBqzr&iEwjaIU`ppQnge^Oa60va%hO#u`(B9oLSemvSIycG}t~bvga11Q8*9&PQ!#F`vu#G;+0ZW=yiQa~WOA(>$_w8Od_L#Q)2Df05C-N?M<@q_p<AueNF+G?a?sa{hxH<#XyAwA5Ocl)@O{{LQWX=<iXaM@_oa{L$^rs(JZyZoUPi+^A%Dx+x_n5~Dx>92yS^1mbu!77S)-7^olAA&HfVk0i8cB_34K6a+JnFoK8!BLhMs7z6<PrHg41!mLB2#vN%mcs)<TX!XfY-rDr$7QmTZX$j{o1eb{7evYL-m#Lk^Its@Y(*zg;SSX|ejT%fOh(90<NLxH&E^3t=JV=*LS6B~Xo?rq?s`RElt`3f3PN6rj%PfN7RA(6TsAshgn6BWnEi~QX4-a)Ahbw`bAw;Cc@hr{(eU))(FLs)^$fhJeK}Y^gqN$tX|Im}6$SQO&N?3))!n;)mWs4{rafdC1S!z-KdzBZGiQVK4VEt+E1&0m3ln8iAnDDCBPah;*XLuI1GiXm5$nGuKoOz2Yv%k-r@!4*}$h;bn0si>xmtLYH$?c!POIvYI-O#H`3oY}zoQM!ei33-rOm$;xcD#A0YK>P?-3b-~x)8F=xqlUTL3lmzSP}N6W_jrn=hp~G6EQ((Q4!h+yrH_Fcws|GA0-8%gZ%wl(Beo8<`p$>k?$<)_ncRVi0xJwr-O{y77{fhc#UFt60oQDz=TVGFURxbSt<HO`O5W_{qF0@p|KG<mBA`#3;z3u6M6*Me>lzWt9p{t{REUBF4`cuu^^H_9w(=V-7IXB5SdYaums-CzDTcxOB$MYDF%cY-mgFC+daCaht3zASUzb%HC>R`SY(UDRbQPuSi)}_5$3XG6OEwv%*1}(AI|0f1~n18qL=4=8H%+fU=aqb8yjDVO(j<gIjc3Aej5d<eZT#1ms&PpE|~!ah1j|4OQ67u`219=JYH!ic*{6x{s@w#W%W#X!FtkT5Wvqdab?5mN-T>!!pEz!a5VDy%yYPG&!EC-MQKFCJM6tj!OSkc%p&R)DW%OQ5Y0+yvzvP|e`zwx9tu3~E^r>$0>~VadLPcX9MS@x!g>qXLO=IMI?Hqu|Aa>8?LT2$`g9PKK6eK{Oz=QHA?KoLCa_I6ae*MfjOK0W<4Zn>^bSHyAiz))5|i_yg0LM;H-Fi&yYMy|E@0b<FX#C^2r98B+DwvuOwWJu6ZAteIGh7EoHv%igbF8%c@e|XeT!kvB*hW4%&l*NZv{>!zf50Rxt2UC1aS7b&P&G1tE$lQFh|lrc!qq1OoR$OL>q8qjODZT|97}yli+awhI<B@2ot3_OlAWzUX6ueXRg@^%~;K+xET#<y6Ai>8k~(rRD5P)H6Mp<tZTV#=KWq`*8C|^S4oC;`=-0Kr{=7&jVcD8M$dhf10Uf9C=neIAS|*o@gZ9}*d)Q1OroGUPO#Ydh(UB|AGKulFt|ql(JjR<!_0(!msQ(KHJE`~MqgShsIU<@03XV3!Pm9_yoghO(`jtB>CqSNTxZXluHMo#SR#rn|7(+*Igjb`JBGxN4XeL0VqH+%^4cO+WweW)pawSY>O6`Qk7XKz$SD-HA2UeSmTi8ahF~H3F{RvjbzUs<%an#U37G8k<^`*|92nMMmN}bk5yUH|Bir@+j*2Etcw$`=hqi$5gG|Ci;mnR&y*-SUYw%b82m=U<w2T&D?glqrn;S?VvYSmn!4E{}*t4)<lC`q>LD5q5)z9@GHYfOZ8R8F;8LblOSnG*U`Y=ysuK;j;m;aHpyaAO`+r^0%2Oh2v@t{AGcr`t(W!VcEuJi!HQ%I-iX0$(?{Az&!%4<eav3$?7%GPk~a_<0;NZ}y7y4~S{S;t0JW7!+hLXEA2c;QMk`+4hyY0Q7510A~A3hcC>2F#-G^+QN&m=ST$bK>B_9-Xwv)rlzKf3Q~b&Esc^9n(QwD_XUr@Q~ffzyB#=_JsF2QoICT6vW0gz!G-o^5FbVVN1Rz;_qGwHq9Ew8L;d#qn5y3W*6D$4WKJ6QPM8BDh!o}1aiF=X631DsvhzA-vnX;(!f63xb8z*=7WmHrs??x)J)k!hT*Q66s#VBX=0oyE`tFYZEK)H67QxR3>#NUqW84(p;uW=k6Lg1z10#F4_q&;o^(0Br`{TL(pOWQ1MUZ{O(>4PY<ArvKwHO+ppL9kV@|GMRad6uyZ-u8i`2;YoE0%c0AU>;cvZcS2{lS0P1+5u&H9p%Hmskt6R#uw=SEZKo!->tphJYkLX)jgMXt0vME}VWsSax1A>uc4F=wz)5Hct5nA^Ezv|C^aPF<aCiz<$#-6Mc8cs&~}C@VH*XmqmQO;lUE$>Z}9zLE6<fBDu3YH~$EBA#I51G4WIsXp~VIfBAXZq`;C-F!pHj2hOSoZG<>bsuvZ95KnAeE`pwzCcU6F)s?o-HRo%ck^a4j)!mc>Rp1$Pe6QqbrCjsa(pt%35*nUvB8P1?npGw_;mwyspy+LZ75??lhwWG9oCss&^53AG{wa#)At0H^eqeYr=e^wm7Dg8nqz+Y-O;_D9$<LzH^jQ}?UqvO7q%#}LZhn|ubT`v#)`Y>T}LZ>jF%Z`<wPJaO(6e_cTpC?Aa@Ycht;Nilft!@4HOK#Bp=F}3X-A7f_psP%m-djrAO_TM&5`m(+T%CWw@9ThQ2|Xg?bEe88CR<kPmv~MqR+a9$`{71j!eg6rO-wn3lC4st3;ExY9#pTH^QmB0=Njur!gWlb)=M*D0H{(%>YR4Wn+us_Kt!Fu*TuK_BlCto0ke*ZOzc%l}~>&BX4NVa6dDSWR5N@3%n71@dHXj0lzWcYLPQ8N??1MM9jzf%O}}$dppUwbf3Ok$Z~5Z*+_}C}nA+hD*a>r_UlRLFiQyhJT)1-p?}>BX|(n@CLhU_61M%O_-q8eeY{~lZi(%NU(cx`5a>#4t(s_dh=0i_h!B?S|G2QNbq7&0y>~S3q74hu{6N414kDWCFIgps}$@Ewp|uF|C1}a`b(=g%MALHUd<;6UTGyV<Tn=-%4<!Kd{#E0mI&=cF+AA6O(ZSwIH1DEcJTa4*=!HKjZ*HZBsq2FQaTW}5Vf}AC)J$G3fh=L9ra94`_?Pq3B~7KcUhT($3B`{0bU$7z1D^tgfjfK323}Ums<?yzC^qN3?bm~t(0v8i|NWo0GY|jPP1y1**jNcE#I=L_fhZf1SEK>UvB253ahgpuRv$$`%_?U3-mm$n&Yk{0S(OJ6`ilXpSfBlTyi$$LcgKuEVLK@9WXE=I%1>rIfyhRqDu_-lv*AD!V%yfU|6oC+kbF&byiBO9a=j`Cr75K-Pj0#6_5tJ#KE?puCJPwPaDLd1L{G%uKMsnH~NeQu*D+L0jW}si{@#9WIOlU4F@+g&FYkFwZ6p)tz@0yRop|FGOa25B;{V{sv#m_Kefm&+tRFoodqsKT|W*Q{pqx4Rp;8tk;8@Dd{p4`TWaxOsXZU^?E|)XFYMPQ73(f{{`D!DaXSzrJW1{d{#a^;{rjEC3J79zlESveZQCOO*H{qsWqXKW)`%1j#w*73;0G!Pu8;Mx*P;cAPs^h#Yh%V@X61xq1cDJ9flgJ5AX45cA~IeW@a~lXT4-NIrKazFYHRV42Y?7u@#Ytb>hQy-uI)=Nyp#Y(J-Qaqvr73C{2DsiE?Cju>8A)^1M!ja*KbqVM}no&2v??NR@QxMFt;a+x==`(?T!YKjsW1zB&XI_eG7GMehFzYZ&(lyuu#>{VdMI#vEtL=(SBqsCcltdY0_qkNJa+~#M?JH=AYmRiXnl-8PybA#@lg;jn~{5YqNk;xN3)(I48tqf-^qM)TG5ArTvYha*<0XfX|e$XVIfp)^fHAI$!MmJ_E)&&^j{EieWC^?NUt{H=VYGDi4%T_*R=wS}h>CMW;HAQ!aQ}k(?*M?H&OG&V}f0o&7c2fSlP;vyaIQVG5KY+fxC}40yVPt<<&4jj?I2-8i{G+*s5DEo}$aZ`@{^e8LHHAcwBHBv9#C?4j>_MOj9A5MK0R{i09)5FaEOndzlVv>|0SE}%b5NR!PhG9}-<&cvR=Xu$f$`$Y0wedG0}92HHy$%}z(;pzeap}qwz=#5o;gswOTR%T~jVzzb+BKhr2W=b***n<-DkPH_=0`%siSU7Y-^#2Wt!YNk%0aMb+L!}oK4IB#K?d25v46ebUlrlqjn4E0bc$q>1*m#N7Fq~xo&G{2#j;MRrut8fP|Iu1x_5G84zx*b$?My3Za5Z|1tGumj7p1+i!w7=^Xa(f7+?wNr{eTHdq4Nr&9|gEi-PXZ%+?7Hp#h~kQlbym@z?H!M59~%<h;k+2E`x7+q8LZ~UJU>Y+7@bR<vDJ(`y=HxHC@nRt{u_Bp8VTJbnBLKo_Mq6=#xf?w-GDgKyY8xz3PupSBF$AaCgvo&r!9Nlm^rrc+;#&-M+1mY_ldOWI9h_t3!S?qB$P~byK7?7>ic|3A_mARNp1(b+weLUKOG-JXEu7cESWsNY<j;3?t~R3WRNNzh#4x17I3ZDDlg)7#OnGLXZNS5j3~P*E)W-v(4txFg-Fa(|sLwoZ;yLXc=L>G$x^;zaUZ{zbM85I^~yDsm*lsOX<dWrJ6tck`l!$pZrE-+COIYo^f<57dB}nqWEXa+u_>Ot#H&f1@hNGD3WwrA-ZA)TvtQHB1d=}!lwApZnAd4bAi(;q(cLB^8K4GnID$WI-of`QOZwTJZ$Z$*P=s!Fk%Z(#4FuZ((N!O2w}@Roo;v$9d*|BxEN+*4SSEECUpGt2ZDGO8h#=GUQf(qE{hoJ2h3ZDuZsb`Mq^3$2c4KaiwDpIAGNZEj6h9`*6~pfoByXr^@#-A3mLn&!^Y6Fehb*zN}y42_coSx;;d-|zF=pLzdi2OcKl4unk_7@S?-mAd%>7Q=J9A0On$Y+tj5t(>B48Z^JVmfx4<F`8<vlXMz!Cj?|WVwJ9(L43F4#;F5UV9$LQ^gn1orz4Imm*H;G1=0^&_k*KJ$AiLJ$a5?Qc;KHU04N8=S5;v!$z9Mgp;8){P#^K?ZVa*mV?Mu+tVsNXr5b9c+U?u^b_6271)eejcqW~kbR)}CoGK+T$MN`PtYZzAC!vw}dD9+1lQ+7)o<Y0A%M4S~9H$aNH6_MHMmmk!nXyq0b$mN>jc1e~ouL@=i$B)X(MVg3gYTNasC-ZnrD?=*C_H#W)i(daV+o)04+?)*YgG3Ubyx+q{s#DSL4&m*1jI6GE1EC5JOG8L~EF4!Qh!P|k&+eG_>kG+gY_HC0m8ile_9vxppz{C3`x$^voZ%t1JO*!P<i*xL`NW};s`DkZW054wxHq%TP0P%QWv#!>T;s8=kTWRQB>Kd4)7Z(A-`E!wW_A!C*d4Yt#7vI&bE-J`IY&&|5S<K}m<{JYd-D76?Y)ljxaY7qPg6D&t@@=lNlQ^HgCet*{x-9r50yTqST>R|(cf-ZEZS?rlV(%ibm!;Nx0V}kh3$0y70jOs0&_j9g8Q(M>gtn&IQ_T&9IBByA2zh0R+D48d7j)=1tXHh;Zn0W+24fx=Os&mG_kq^_WTHnWA-3c58EFG>GMEo+5nAzwtkabv5ReyVZl%@u&rLxtQMp639G9dcs%w=9BLOECb(@1bIN?Ztcin7*UNRg!f4<T2Z$%1f-z+1{x_1TVhvg=EyYFBx(|VnQ;BY99{?2U2$qforz?1AtKx07gQhQx{<%2D0!xwNWyE7&y_oWrhH}cwi`R>2lkoZ1G-Mu!7ds}Aa9SJ{*p-E?}NC?M4q~;){PFO<#vj!kX=Cxs&(TbNznx9AoQNs{cCjmo^S^VyBUkM6dG<qIBuSB}DP+w-?5OdO`gt(_0f`M9d@z_M>ud@5KFOPFurNSIV?d?Z{(@3pnzC@Bk-K&`+s==omlhdhCuYl=8ZkytekoIxappW+krxe=u@SE9m%$WNCJex^xX;fJP|2%(dkDb}c>sb8{Qh$h$C)dR#b3_AOF~M4^v$HONrkG|x`Yco3l=OL7Owl_nO56y#-4bb_$(5}kBD1#ycGa4g5|axS3773lqZ8JnJs?`1NZA$RckTH3xj`QADT7CL+J?pz+DF8q!_!;-2b4lu8>2Bj-XhVOsHlp82=oi0<<rXFrEtI1FggtKJ=hjAR)PUmfMF4eFc@ZXeVu`7awzx{0TpS;UzV4{{g^Nc$q|pRJ)h@h3lYXq#a^D-NgdCHVH_|F)n&7dfFw2*>_^c$BmtI^;-%l*4zU|!tb6WlVa{Bn5rRYX;iq9Bf5+rdFvW5;xX>8kEKScU+@yXYVxQu2{tq-#Z!`C)+Xdl1v)CqKgTYUizfxJMQIdS8poYtpj?IV}j!iBpzqum%5o2h_$@at$G-1sY)Dy_Aj7#&x!pnAI#XfC*NldjZBEHZPVMq}Lcz;#TKX2=Qz|B@K^M>a&Hj|-We!9wXPuKfxbs_r%EZ%IXJiEZT6h4&TFFVTHvCBeN^SkKC$m{v>w=RiXQ$*L>3H*nQU=`~UO8*6BFiV3=)Z$cuWuvz{$bnYR0q2R+5B(*yV(8?%CqoY=Oa2(~US+Yf6*?gW=?iM}%qOtI%Hd*_<r%!5dne@@9OH}lQHZTsMz4g)Vi*pOqhU9Tk`(07cV%`*$sow<Tjz|*B7b?69pkk?FzvzeN*Jm_vH2C6546vl6J>uH=4L7RQXczRYV1}Z%QTu;(e~q!4)&7K`!KnCmUu>o-OOC=2~TM>GUKdEqj_9Ndiskp0MS&vpEPCm-3RjbTtL`r6KSogsWR-q`oK=69V9t88#B**`%87Jalmgr+JWQ`M@%Buz0qHrj@a=2_<s*dmXxP9-KUlm!|47`W@QX^sN(Y(EJQ8p7GYoUp2!HYU#asXfN)tRhLN8{*eDVQ$DtZPD+u4dfXbFpAb}Kr=p0J~0+)LqAy*%>07@;gyHnb(lx<yrdatwzMMx<J2V*dHf|J%Bx0A!aEVZ=}*=HrOB|1;|4X#N6Re=t8(S&nKAoK@m$KUuZB<d(Lw{bn3bhkNLS^F6Sfek>}?HjX6gBiq-IG$-#2uZR^Cqr2q3?PT=V$1un3Va->STokHmukym>yWI7-{NG1)s0urum_R9>2{w;&V9Rw(1ItqpqXXpcB9O$12ipW2O$uv&5KLATyr4u2~qIi5Ak)}&f~FAOxg`Y!4vrJ$i&@antQ(`3{x-%Bp|vbsPK-?MgL7uXd3D@t~8qWtaCdD(yeRM#(P@*VU4z>%bcDMCF1s{N?q+eoZ25-nUH;!6y}ZEV;e}ryG%zbeyuuei@Q)`fD^T?<~+lV5ymz-SJdH1Yx~Ugj+;wTw?FE3PdLq>gDDFy#A7BFA;(u`Uw)QaY-1Qtv}^Unaj5pioi;a6DV_=9i8XTJvTWgqs<_eSE83-G>pB)f^%>*Od7;qZV{Ynq0|#KN@ge&-5LOE6#QkITCZac5iUPAtguss5?85T@1jB=lz=Zrsx^47Evx1;?TlPBf8-BMrxduI1?>YQ^lJr9>-s?IrYf-fXC~T16TJ9`&fWz*oN02BL4S>#DCq+D&lTz@Qh2Z5V;Pa%cXeklPHjWKJ1YuvC=jgSChpnF`09REdJo;cPoB)i^ig-PbL#s-VfyzCplQ8>vf~|B)0Pzz_$y8@Mlf(GKm}=iYxq~$Bj74zMB!ugONdUY~2pVx$o+!HMwZrR%_9{Q*Ir>h?I$kEyokAAP2{S_>-2Bf4p(wGgi{*eKeL>?%0o5lLL~6MH4OE8}SC`yxG<MgW5nT}Z9r7%92O+&yZt=M;kRO9QVA9g%0aQkg?Hv?<l)*o)9h5mMh{C%J=1!;O3FJBQ#R=TcgtZ{dMM`2m^cQQCVSGDg3`*7L;?nkOM1ge_DlQ^_&vGtYK+;88x3{v8Z1fZ`K)7j@OvMV*;8Bocu{d$XQ70**7qVHz%(CdMe4$$Ejk1WrV;B=rJM_HKhXXvx4e{N<PHf2?l)|oQK=!`im;miYstdwG?%5~V>ueqLn4+4&^gOj<T_p7bd+~9LtV$r}R||NezF<t=!Ob1&A?Xa*_|w7O?)nfN8p@~3uPBqrd}0!BoznwSJFO5x*Q5&?O5gqQSRrtwIs4#^)jBMc&I2Rmk2Xm4{9)~+C{~6r!PV1-;$hG&3+ZdRmZkT0+{_nkdX-~WZO48ILwW`m$yu&J!+UD#AWB}Qb}etjdpd_`risb}ILdQ}ml*nqsRf(MKzO~WB6-fH{6Pu|zRRuE*G^X_ki4e%UWE~tChoWy^PDwDyw~u5W_lu)84NRptxzXTmsby4MgzuOMBW8!N%YWW&nQI=O@WXWp@|+CkU%?h{t^6U521Tdf(iMB^SWtKrlD{4AWkst@+dFwK3%v<MTuN?Xh!7B+sI&(o5uqLB5cDJ{SSpivjGt3D?(@74y-H~dv#^JsooE$BTojP$A-qbiJC$>#Y-C<t?MvRIOen=H?q>9QTv`5e;#LTr_!>E5}>OuhN*tWcY1|K$qf4Bxh28~yR}?seRy@pYNeuxZVut52v1B9OCqNTr4|dd*__>i6f}!~0}@#94TZ%-#e#-XkM<XlIr>7P;LSQa5_!gvC$2SGwf$<o0sZn6>_JW7$K6rN3WGf#(4oMb?l2*WO=i%E9c~}T0z!IT@@@zSj`;Fns|IhJ=PdeXD_-#IjYU<--##oX@X*S`8%F@o@K4k$?g40S7a*C&yWS+^{8CEz9tClbt&6<m<lM#}^oeVC)<CgA-iAqp$!>oa=pa>^F;Lk7tY)pK99|ygBIvF8*Q(on3>%tFMj;z5^aD(V(w|iGc8e5tsu(Tl=xLP1B_PWsVs<$aPaG&WMq19V7K$1&S;6<q+~y})g^sLIbCnmCgR_J|#`trz^DSJ6CL#!bz!4HiBPC#13fLKQ{1afdEot}^%R1=Hy;A!_87h2MKN(p@){`ggB+^?R3EA9~$Zq*DTR(Zz9>jhkQC`4gGS1tgeZ>m(m&Q6S583e)NvWuJ(4RIwbSIIxYAv&`Wqxq=R$2e{h3-l@dKsN_HXAn%yWkfC&&ua0H6nHB{$Rlfi_zoLRpzf?={%$qlPuO&BO3&jfngYHZ7W#tOwl*TpU4X7v?wZrF%~>amoBPp;JJ>Z5WdhUM_5gBzmuGi$7V&M^0ovt3IpiQMWzD~;IyO+Z=2v$gPXyH?-UW&!aTiQ-sc$7kBRlA2*O>%hADGccmY@4*IX!81ttohE1YG15HyF2(lCOi<x=_jim-NVKO=*kH$}uAM~d20D#-2cxz|?SG{ZKEWkwtO_y9N50;h)^>YkyB(&Z-vn`p7lAkQs-<cvU>7MUi#pa6=s>M&i|GJPH^Gh$cD>bEcmbd*@i8B%PD{;}6&nO!|u?~i2FTAN=MG5rZ+G8wtD=H?euiSebwSe3g%b#@A|fS*kU4Sv4TQ}|({fZY+^XdU`DvH9@?Yf5mAV?+zSU)UJ6!D;iZ6`9*isMMj;Of3?nO3s85AI3wiWJ2h=5TG?7_S$P!FRb|o^kcA9!n+yXggmJs%I}}(?S_La7yyQ-u#>%ZHvzxL<@_k%M9fDc_3oi~vZcsNpOSxg!xy&lHE~tR`i6*XjOmodlme}ARJPDwwJ@kF4^CIxS@=l{o=77Jl`LOaY7fw>$pMeOk-Sc<ReaV(UYtosqc8E)5N5u5v{;p&9PBWJ!Z1EsF;?#&7oMS+mLi>zw<kfgC6uFwu-&xMW(>_T%R>}vuaK61wU;=8X5JO?!a`?UIyZOsD+QWj0Dn-vW-Cw2?S|UOU8Z>Wt%VqDeHlM#4#b}FdSv1^5@k(MbMdH|!a=~Li&?RbJ>}V=Y3T~oUBO%!L3l(ZKMKMasufR`+K;KEm#Oaeyj~jBM*`sH8`vYS{<fJz+)RN?mZdiphBhE#bm}h+alipIO#tw{PxRj6M2-_}^?j|po6y>rpX`iVTM_GEZHF8BV`_9SQZ!XB_E@L5OLFhD1JVhlU(6_<1e$@@F}65;@=kKZVshd|%7b#Gix&&1#G3mHG~Ze{ck>@JRUx|<A1ikWP?!{&4%dxvv?V(V2q)nXs(DXuNV%qLhVbkUOYo+~VDsOR1H06x*Apewqb*~W>_WmhE4=B+(tQn)H#W6IdJys2`;hJWTvWoFNlC>swIQx|)aHvjPM_*_mKOqlKnYp)I<-x-!OW4Cj{KlIjn;Y|qf|`X&~j=l4QR}FOuoTr)#NTn?;Et1ZxdKs_%vsc>!MuSG}~!y`z%i3;7N763VQRLL+`&DI`GEZz+L(vK<_#?;vOcY^hl0w5vacLLK@&X3dYI+yP*9m9-1XT@xm5Me!+VOFhI<HHU{!U8|mO61evK2{j<WmR)M%eXxOlQT#^k{I;{{r<022g(?}t@`5DYWFXbrmaS&;>q@-Z_ke4#lZ}DgY7VF!SyHIMpE@9>st@1%@@X=37vLML*|GcFx0i>1==4o$<A)vlMH|_zLFN96+k!)NwCb)FBE9^e&?PjXzVYc>5&|PEk*yJG*>z2Q_DnMhV^y&au2|uqBLL0-T1~B2@yGZcch-e`EvvIEOX&5@8Yf`{-MqSal86&qidOan)I3XulHd|@TJ1oZ$2yL@UKGJ|@e?wDJM_(DfskU=CjM4u;=H<(y`}k}qNr6FOJb9O||CbAYO{#n#;&zi;HuxQYbF<=>lk6fTgKG{MYNS6tOuzm(uq0hg7Lu5|XkbzWMU=TyMkey3JaGx~I4`hB)I4o@KQElxs9rr<2uU?~DX0dL3P)UX1|k_gZlK}@ZVWd_(^y+97Hwr1Q3Z{QSYc6g8E;fC7*9O+0!ItQK=7<Xo)BOMOcOkv>a=K<@c<UOugv{SKdGV)zIhr(z#zd+*cP$VFz`aBaz|{hUYGyzz(0)BJr^Q}0GMx0v>{EF1HQY5%u90L{uhmWwBxGzvLx)fTTKBrR|fwmAy&ALFu68=@n@+^01kTt;mx=q$=SuX7Xd_0SxsFoF>-32`l?lZ5)9}mU&{8@63a2J);Bz#Raz(?D&dY`my1RImP4MciwLg@rgHPH4#s@#ok>816{u@LuF<&>1>h^fi_AtG!xuv;q4A@oy|oa1-9FoHeCDtWNXfp({aQHi;ZgH*X>&nM^;B_{!ySxAi4;)O2=4<mldyYTf!`6fJ&oSslbX1v!4!dSSo66X7eNhNT8{UDsV;u!QC%-nI^_N#|COCbM*ZDGYa4zMQXZL0JwaBB?Ce-`)D7S>KlC^;JF3&hYkG?9ud&Z+XE#gDBvK9Er>kXtBTg4LE%I$qdlh1H>k~#%Fg~hdzEvSncAs~5m>4)w!!9coX28z;B9XU4y32y`4AbvrWcU5#98lNtoexI;aAjZ4(B-p`YTI`@`&e#J(EWYGEN{{qHOiHLU0u|%T;F|${Zr!nfQbJJSm=d4io$K3Nq+zc;12M*f2<p3dDbyeK0H>nR7#hjkU{ndD#sW)I5zjxz_QPG*iBm;EAk2=MJ+5jR!cgf3k#{?8n9)36n%am(pM*v8wNX>g!(;3vK0HoGUH#4LdTv~erS&E*AwJdiwGv1&%FFdJxa-W@nu*!R+P=&OT>Rh=$dz0^Ae0eT`*pMiAX?4YaB%G+5oQ_kR;>QZY9%nw-T!34bP`htYZQ^$)=NGK^HRY%T=6#h~7zPJV8KTNoODFf?$$XT2E9yp$cjg;xC&@orKrS40Hx~CBNToB(*rN>oH?JZuyde%po`%IE-}GN8~FTBwbRE0S=YEu`SfQU2xJvn?{IYl~36N4@yZbm74PXP%(H_iM&5*xdeyE``^;Z2hr@`va2mWm|oo3vZ5i?<-iX4&4XwZ7dnVRw0;!6UN+62`8cgt-NR5&0Wskm7ms{p6klH}2U>h+$cKp@GrG+pK~1p+&J=mD!4E-dU5;mSb6w#BwEat3$tgf2Qo3k<VKT34Lq%%Kda$g&cVG_2&z{?Ry%{8ndscsntN*L-a4JX0SwYcCXrw6~6u(91vtS22+OW*c2}D>HIBW;>73?@AT=EavnxQGe;`}cvDu*v6bLl1!XjlXZY^~z};+AMtU2VTKPm}j_3206LL195JwC%-Ao1k4Y?5m0vh3*~(sulLau^qLoijbo`)(-ry-~U%<RIcb!KR~7gQ^K&EYOPC`B_$KyP$#u!<Emv@Zzzq}(94~XGt3~i2mnMz<;Z=vdWHtfh{+I*aVB(XeD>1a){qh&Vt52cUAi`Jc!>CFM6lD0Eh|eO68yS4iVmX6JGX&z{jN|I>q2a37vUi<sLF5RMo5lZt2&HuKXE5tcYVg1cD%t%$Ge*VpV9aO8ChQ!pr|Rng*|F4!ZwCR+w2}~NIBk$;-Ac6-q2Yz-@b=TSm3Xd(EFFw@6iXdK1DS8?wJgnKpG8otAGH77=Imegy?g;l9N><To)c+z`Zr^7BvxMf!-bmbHTUrbwas?C~%?_Jfvzsrqd+M{mG&$<{|EyXz^RGDa@yo^Ahk3n!$6Wg+4@MT@V7dVkE<kZ{iMm`j5L>(G|)j{jT8v)-#Ol@J2fS^0$VprL<Wp{7!K(-79f23=UT;1|*+6H3%laoR>y)EBoo-rqX;c?${exYB5fy#<{N)7%nrZbanvwr794?VSe~-bbfooIa_OYzEu$DJ*YIbnkT8va$2}Zk>qbX10Am8$u5<ouK=*dgPzz$SkZ-ad!1OgjQ3!sEeb<NqirD)e5^o_fTZ4cD@qO#=M*vt?PX+Vkk6Q{47to?)4yJKsirSPv3sZ)o1jtn3LgT~w(*EV9%L#=YB<Dc#Nt_BZ0TF4RuH}o3Imhsg{cC?cinhNMHgsWNl1A$`=M2hGn%q~MF!I5R64TLRD@k23J?N3ca(d5aknS9D}c}>Fc5Iy!TDoc7+;h!E-oOaq&Tk<S<Dg+)G)Q`pgWA@k=yErU!?@^$Dvn>Kg5nzbG7+)8faFM%SVTv->Ee^s+54K&%5Ql`5Y<p5blL?_uL5LAsL6PPASvn+)u<!h`xG=w|n%qB(7C~2t%u9aHv{AD1$57>N;VFXp~JIMl@t?Omv~b`8jgzC(+z6l=}&FBqIe`BM=r>@Un|Xb`&MmA~E{WX$TwZ(X3OjUeel=naaL6$M_KIL@rZWiU4`kW0I_6hd{KF2jQ^|`HK@Y4j>34Qf#vV5jPwTJlZkuTO6IT86*gI6}UZNiDmM&BOikKC3*-)4N?sd00B}&?k0%&BMQWPJt?8DoG3H$J9c;JlM(`#BxgS~NXGfxsA-a63qL2B2IbkklzLd+Q#>7GQ*y<dibPbpLq+l&Lpaze_x8P4$6rISmOJ&*LJf=1SscYM0(U#C@SfgDt^qzv38+PkD%PA4U{=I(-)@GLjS*w=f<51r88J}bDdA5d@^f;p?lp*oznx%v(Xb41yikYKqGhLS96_SH_cUZp`VatEPXODeDQ;c#{;<{&wt&{Nh8dM}qh9k~C~x&;8$-C~hNrrq$cEMwW)#=Wa82<xm80LOk=5N%VkFjrj|`?5#xR{siKo+zY4VB$BWQWNavL6c8-Fkley707fU_vM6tpkDL&z@#7Y4m)?5|LyR)GU0BPnIvKy4qv2Ox8TG@$4Qp}T2qrd4qj{VSAbPB<k?g>%9<t6`2-dSsg!-j$@msqzP4Fl-86!xo$q-X}ms#=z1*h6fa3wc6q0&ga<`ZIGfNDMTo#3LC(~jJhn1z@J^HWyjNW-ce-9`R&_1TcxA&@v>=@2`tYuJ2k+txZ&GNA#*=IRk$>G@_xO|0D1%hzp!BKbadKy+w!*VX?ncu;0f5a5#&5?)dOjM^$$a4okKqa$<i0mv0?0<*4PEYw_~{|p<3t3n-BlWVcny+xM*`)1~bx5a4l~s0fF|9$kiB{Pvy$3O}O}#UT**@4uJ)uTg1g^8RU4a=}Fxs#`X7=j<fq_4gDD4Hf0Xo7jm0*vusnUZ$D?I1%WRYl&0B3w;Ps~&$p-2c}pbzXxxEPYD)0^*E5;#a+WM%(;)xDWGPr&@DhMF7td`bmC72pC;H;>^&eDt?ePJ&hIV<#PnQaKB;0RKK(eG@j7=Tct4JyVZigz``hv#@?PtL=^_L1TEPNyuMXi7cl%*xGM-2+k#Z)eh|AcjXlirn6z;bZlx8^{wPSB3+Rjo~5J~S0K1oCWlfP{jQ!g4Zjh=3Z?ac49D9AB4Mn-*G14gP!CV4)qQg1F9d$PVtHT>LFQ02Uf8Oy1#xCSz-oE2g5M{9vU~=V_o<WtuTv6^vXtK}lA~B#4^J&5F#F?57}wL(WsvMFp%NaQ0I-*K&RQ7%>fa5M<UG59J2>`(k92R!@t*SlpC&N9;zBKv%+%_#?`nr`n5)8wVHnT16%pHu7Q~#UL>$tf`u&oAF(RsJR1B_K$D>WiF14=*G4o!T<?$S;^OaQCsA9hHo8#CE<B`;GQ5T?lp+dK4^W1Hlv?gjO;H*!RdHDhQcWExLT1{el&(2j!51KF7G6l9Wl?t9gyVJsiA@xKa;HnV;k04dYM$Lgvdl@H5#@EnT8@7mcoPw&~jh`c7JN@TsO>;WHGN3RqeFbSX`)Q$`#aKv&Cnj6C<D3>3P*_MbtN&K-B`E=6+70ILWQd6b(pxrq$2@{LY6T!__tOV7>O$uF7ZI-|*-0d7@|brjD5;2XMo0`gv4g+t|LC51qrfBWejH<yhS?QSO#A7sA5CTTX)p_#|J68Nn&f{CibzrcJNsse-W+YQT_YPs_aTm_W5}&Y7_qbN$3KyQK?$#ZD-mR7{V`<d{ztLFlml!fMFpF@dbW!#O|V4dR7Q-jjFtQug-3v4brry&tod+K_3dnJgA=uN2v-5(6%$b0MUCwz}QY;Yn8OkB$NJtjh@L5qxyBg$xm7e9RuU#*oh$+RihMSr?ET5Y6gnBQ1n!RLkRj2%g~uTaIdQ@0uR?H?^=iBNpXk4VoxCqOe;)dKvwL!hTp#XIxm}XY>N`?L4^oqsB3QZkFy)gM5dNiepve!paoGzscY7n!odHUVPdK$3A#*-J;B$A`@tdV$b!bDqJdmjYs7p-09HW4|qCsYq{V6<&Tp6e30ku3IHza?)6Wa{cQ~&A79jZ8{zV-lEJ<2r@yNUi#yKyvyswYtfwnyt#RTE<yM1Er=9~EO_5QaG~8|89SG&$KT3%FH~C(_!*lPd4Trht2-^kY#tt0}mX+eLNTQg;kS$8#Qem7Q0B{B)qH#CZ!c}n<QxslM;IiQ$@BpvFG2X-(ptUP+@!Vb&f8rqcc?f65!SUl6W*v`3h8+u&;Lc$e<0nYldf8-6dJes&at;3F-iWlCAdvqGYwi4X;x+V?zu$6k&G>UI5rY|lABiI{OuAizX+(k9oMykpI@l9EuKPf0um@3_T|yh+dz!@WOm>W^{TOsRnFjr#(tbXLxHLbP<le^`9Ek1@{AT5w!*|_DJ$LRxZ=MrO55Zm0A<(yGt?{;FL71K40$L-q_j|T>gFv*Oott`@vdaiz=O}+N#5~VsA}liJ5=&tRPL650dw>62oUJt_Gu!D2z>-yf4~h6(!sG4|4@pB@tWU>o$?WfmMjonLt2)?L$+%dQ_#nhTexJeq97ZNr;jDKGiV>_Pb7KL<Yt>h^nouGWGY1VgkSVhNgQxWsdJ9Z41rLGh<|aAX-)dqHZdK?BfF4K^q8Bm-xdZnD^g^?j%MqZYX}}Up#I?d}0vwfbeGLkkwV1DX#~#=RsjQ`I&+ZT(*1=_;lvf+{a2iV#GyJyf`8I%I55F6i7s@JToI8<|p>xZL*}PyJ05|<XjRETTw~N^Ga1@Y&=ydn+GYxlMe=C2vGv&?Y8TdN07#m}}>=}ORvr_=$$6OmZ<N*}HrSI43Yv>;%P8M1IT@y>KRCF>H?4@O+a2;J=6ij5VMrndLNG`pm$Co{P<#t1R*yWbP(vmErn0}SFBF;n*n$I^(=+bN&V<cuT{2VxfgV#+TLr>0fgjxfUWkN42W=Fj`T3c*!mgAdr(_~xJpYF_(>Zc24gVHVCf&1PJqSI7e^@CC+_V&$BO4pEoWX)wF@!edn$83zs7&d_YiCz!@dflxN_x|=%W*)NSJ3xuxPA$f8;4(6S!d`@c*t~bI|GC1OI%5NU<KQEg^=*FGLhr<2f1lJi@8R?GV_(#gS{mu$ieGrYjDa&Xl>F_doCR&4T=U{Nd?D(f=;gW0Dc{R3WoI(L;OXd%MK<E7NPMZ?+k3>pOwYpL2a?EXgULc##zD2@RI=aHp19M1_*nA8nHtB<n0zkPmA5->S$>?%)~#E)h@fz|%bf~e+{A52W+tx(Rz<_vgwx&T-c&a9chp81GB<5cs7@r|etZfIs`X)=g3;@h8+HP|;2WAWpaH#@wgzZyn+=zZhUk4WsB;eH&K}Z@ZCK$8<VOTq=4PX?w1xyEh#uRU{5E*RtLb5@Q*#Tk0k+r$S&Gx)t8^uS8^~gu8K)IEu$^*OB970QUQc6%1(ANyR;_M~wMN(W$`^nD%3SdHI7k?IM97oC%<1}20Rd>_$6b&RqjcrA<5YuIP94_7!1t!@wo<MS+9=V)a)NCsxaP%HfxOf<9Z9c@1nm<bRfQg;axa^IHURQ;PAeI6BcDXPs6jPLvPH*ok6Kh79Q*gq-JUn{r<;!g`dLeZhB*C^+vpN+sRr;bv8?;-nuxF%bhVG;>m%1?YfdV0?n<9*;9#QVTZa!_Z)kY+>Nr+xMja(<gH)gP10+CAwgev1)P)Qqb<dr&jF`&^Q{?|6@__Ik!hir&M1z7xr(+PBSBv>qENyIiEfHu7)!ys}dlQ+&T~-~D5|_MOPqMRAm<0%W1`lLt6)-c3(_$(zUKu&N;+5`KMT^21Y?mzXDpwX~3m`U8JWFp&!~>ei1$;%cDF~v6IWVm<L3c=LFc+=uMTkm8W%6Nki@U^fV;h^CgM<udqJ1C1h>)f8s3}_%k)$p%U^vu}El*C*SGuidc@@o~IWGJv7o!RGybFj->F=_`(`-GT+!4j;zOaVog2us_l2B&%A(1TY8Fj1g`x*alV8RKD%S<?|p`TxwyZ&L(9&FI+R%Fjwb8u%brnIZIw|=;r24kV82~v$&237ME=vfZ12-ar&bIP<e3n<&pZ-Zip?tzwho$vDEo#xZ>gThNadh#39txQU6egiHx*0#r@_znZfVoa^EHmU(9M~;sR!b??sR}3BTUPi8p$#5yWSNw?7ruyE;j7k)Zx%ajIB0c0QJCoC@7DAwf8JcfkZU=f?|FTapM^tHau6Cd-osU+!`ATcuZMEp|!z^Lv_jSMht#IlpYCxZadg}QSNjLD5oi-s<FARnad|-IHeub6rYUs(&5$}sr@*X`6gU<Ib5lP)X(9bQuYu%+sW6el5`NIuLg<vD#M4rkK3VUlhr7r5#M9Mt7In*5fT97E}WEZ!Cs1BZ0ILm8$e5#;Ue`laGIVnVNwE^TwhNdq2+$C{=OM*3y76gH|D>~U{!k+DGCEn3Cf|_?>9#nPgK_$OgoF=ZO*Jt6C7yeeQhK_DXcpU!s%Ec>b%!Db5V9og<69Z@bgkSxi?LG&dOS<0#@0q`dHyFOsZHp^v7w>?RNU*G#%zA_u1mNtpIM?rO^&imVW`cg5x<+Znxb9>;b4%=8m=c|_U3wlN=1vVZ+b?d$)k2oOw*A*4$JBhPKmsTrlC92;{fT{d7Ufu9>eXl^CQu+WWe_D<`UAao_eXQ+x9b6A6KVqelZD0zOzoBf&JJ`DOZhr80G-*gUXXf_M*$5@MK)LomM3h;U`{$v*;fC%U237(k(U#*7@zVqrtwVMq)EU-N|i2#uL!2Tf^$?{ac2W6=nPNgTO3Wd29JWKX5kzMyISPEt7p!F!F$;8Fn=0a_?jh+4W?N@!h1&yFID>woUhw`ply@EHpeS;;M~Q;y%1&zf0emWYwG-iRKAs)&sFD!7OR$`l;6Ang?_IJ54`m}9ZS#LP`-k-&zQ8;{*lSW42wz5s~MpGI^S(R?X**T-5@kmWP^v9O&(~jbx}=FWo4bf&pxa0_(QvVlk`}*n4v`>ew>KS$KVvW$12}v>G*M262m-}a3th9c#{o96#x^F_?rdw+vvJyPxOYLfi$@FGtB(vJ>T#KMB+b5d<K-;-Qe%AJJO20OAkUCUp2(lHDm<r$CWT^tHwnxgDx<aBeG;^*48Gp2e$3b+bFveCCfKOEv(1&fbNR)*k`X7Px|(b7nJD~SoT8y#twt&a-4x<7yH^o|L)S90-zR<z3~BH1;&@HleMHoRE;nGJ1?FzeU7l(@?wcAeH`)!E3>3Xgq8$oHfNPE?=mhL$0H;Edz!-RU^cCdtxMv7jmi1Okc_&H{?02F1camp_{I-1B+@_4<J)nPdE0=eN-FV0$88gXL$MiLw1ab|BUAuimGckpr!>W3oaFx_|EGW+*s=!_fC@DFkMzd8stv!DCa%9!3HH`644*J1(vUb`Pco}6R2AEw&5G`DJ|3lj)D^#*f^z|0oWVi^CmO<W{zlo_0nSFMX64@WJqa(awN&DuO0l_7hBlc2&&*a*)5eSj!zxsVM=S$v#NLt#KxA&DG3w&&`@kJaHui9DQ>jubw+2GXD>`Qjd*13E))Lrh@49nnS!MoNYQPI-8WE=h+$K}ZQ9fE^YS#_!ag8=2(_C>$f-rJhC)mOS4(g}sRTf#`lB+<xkP^BS1F@Nhuieq_HED89gu8Z|2LNqXjz67l`byfKa6;D8&bSXY0gEccXf7)^bpH#>o#pMieD&N<pjecinJ)rKwUo}J5vF(*)Zmt29+>T6$48|SZQbOPY9;XFUnS|}_srR&tGo<DK|#CCoOL?kDf4sCT5Sk!?n!*@ho>cyW^q{phCi?8ui?q`vKJ#X-yebh`8Ir>_91Hc=SW=o02~{>JutQqERn6sU;CNj7}jaobPL8xj%@ScgP7t|rdnAq1Oy{<he)27J>#*dylPn#YU$arD)McK$?pN=M&X-=^P$WE;bhvb^D5z?oGDBG!s+69rlAre(_HsZ(mWv7pDqN=2ym|%D&pt`p7XKzz$!Ijs>GB~D5Z_hGA&B&$&A@%VVPpD^Y$5$-e>l$197|9zYH)raULlzL?RP(D!9*l8v-Y9bMIj4Qd9K{SY`Oyvj*vO=;Ce?_yRuxltFw&BfH4D`k!H_l*$COM2=Ky>WyMD^n}DgxA=lW?nQ<P9I#Dv*g)6UxUvRWzVda?0!&_3DHR)yIRL>x?MxSFjt83KCLEH@*$DSc@d82Vx*9yGgv2n2iK<$wP1b5JlJO_N25Z`B9J}l>Id+d)Mf~~i=~Z!|sWbvEv6AHX1+u0+Ziu3KhsVqH8MRjOZ_iOfG4YL@U#bd=xNt!WvW^h?0uK1`%TfO5=Go26>S{4aoD<^~{We5-5q-12=T${Ro~861!+02*_yNXPmbm33Q1LEhx<c*TqDt3a8!E?^&3=0R)w=F!jx%Y=%$<f*7N2k60`zr8O#Uo%mNsb+lic=a-t-m-e<;+_1L0AU!BZ)#DZo05jhyT~vVtc8{1E5zt*vzFN>o4e$!IA(jpT&TilNcN@jIny<vz4`E~6JgdGQt^B=2;&ol&To1|QI->U+Q7lTG_9PDY~SSm;zciG^~Ctg#91&f)0*FS(xKR$Y!qyV0b<Whxt<BoWc;OvI7(v)e0P_F|LBJthZ@M~M4Hvi}(e=v)<$RgxrAhOXndfdKfe5tchzc0M>*EEsm5LZh2M=%IG!U>(Fc8`+bEktxzSdG^{LCqFP@EcKe5I?EQnrDuV^21$v1ZF-7>7bS|@6K@p-!JA38@&ZGY&v=WH-u=L{@_syza(kCq@t2-QPf?g+l**Cv4lpEP+bf}`(;$<KX16iFE?D(kwwVYxm>In?;6k@dTTURWFygYT)=j$9PB4qf(Y~_Ve&~$GM2C2UXM!pMGM(p%cFiMJK#Qpus>XDdo4nRF21XdEqe%2M_a`XK?30*hc773VX{^BAN|akUhH@}{B-v#CEipQQt+68>@k>M8RwX^{$YF3y9`M@&t&73-75n@pG0xcl;sTcE2Vrz=v+=0LiH)pTA|$E*_~8f&W;|$3t<Ze;qzKQC$tG{5)VnY<;0wfoNt6uHwBfiQYpt2rR^i`6rVx!;f85~R-5W<iP4vh0ok(MWz_(OAgi8<c+g*cW5{5$V@k#;fSuD(mD<<}+z+HAkH3XT~gK0#tQkZf{et;-+aTf@e7*64JA5ndMAb}vNeS|oUB?0`5PWC5Rgb)r5o>Jx%x1?ZwYCW|{iGRl<)K_vy+w~d7t$Nr#stc*%&z~XZq*z=ehE*EM2;oZ?+?dZdH72Y~#Q(|U1#}G*C-k=zn%x%wnK8}(EUmx?Ev~}N)9%ac-R%th1F(7{`=i3g1C@o;!SaXw-MgosEtRm{H_GLg^zy|CGik@J@CYlg|BnxpTAH+SLVNv%z=#0*lO}mUvAqMS$a7V2K~Z`L+u)DG5Dr*39C4l!Vh2EIdhDIa<A27T`egsB3M3#jd;m;c`eP;$hBQ$eoe>w&$IgO>T2(FjJ~U`>9N(W4iHSbfOoEPvcU934%n(P_MGtdzqpicOpblVSQQA91bzq^N=P+7p*hEfHzX)RmeH*ekyHo=b>JJwMnaN>)19R*z@xfs1dn4jTbPwk_M+^di2L$KXhVSkfBPTQ(s&(rCzrpp2W363Y#rwC4hRp@p9wVR?!ivh?z6C6IAp3*<jJ9DjgRY3a+qvqO1^WVLQ}WB>@n@C0g#)|qFb?Vtq<WPqi>3JXJe`856FybM5{18XK-P<Z(7mMj@@34TMrViP1IKrV91(|eBo+m^k)2u?nyi8JYWfdK!aCAw`SC{r5Zd&NAYDScR*+*9i+OmNrCTpRoKwI5hH?#~l4Np@*OuTx#e}v6Pb5^dWtmYR1+axym>FCFb$U?{b<I`O(_{=Lc6RBLxeAk*@W6?8xz8MCXcQs)24+jzy3B>vxfr@eInq&kcc8xG3(NCw=MTXQssMa#j#?Knb~K>7=~FCefNqUEZK1V1ow`@-6P5uwu@JikR*Hc`S7vP^A{BWC6}7$!1dvNN3*ua7+L)P)Lesg33Ds)(mZ~wv`@B!wq_jfo0y^=^_E~>)DiNS94BzS?E?cnmSlbi9?Nm~IciHa&9Y>7@M|H-n7w=}5s$<z^lzI+#uLAtY)PLlFrfzzM6=b4%`JnCosFwxkcnD*jyKMTF2*24Wu!|VpB)8+;_XP7~iAGD+-1J1L){LoLiE9qJT2&A2t8`=QjoqDFeod?=#(B-L6HiCBw~qdC))OtE?M5;;XK)OClsCsN4~Dyt;|YMP>+}w};C&9IoFYrul1fQA>{mo13a@=3kiCM)^wS?3DJaB=KPv!$e4M@9DI{bf?A{|%i!eIZ&=je&bUyrY>wAB-Z9h>G<-l~l0U;;bu)8mSD;GRbc%Lu_=Q=POoGt*D^-f}kXYfe-r+lE6b^r>$$(Wq|dtB7FJiop%2iRoi<WYdQr(@=3Q1l!s@1q^4SN`W$76#_vYY^59N*s`ZyGI3^gPRL&QAKk#@J6q43A}>m&qZHNgjP+I0ewD!(M5Oj3oCipt)Vu8KJIlR$QdjRXk?WZ`#~=c#MT4(%Op3)&mYp@UI=L9r*#s@yT*AGUEIYs6nnU_o$}4)Ivk+4KHcWm*uz>N|FI{?;Q1oG5*F+8j?WA2YYB6<d7?VUgdV3Rq86EzmcxtYsp*a4HSyIh_Ysws`>Z=^dzc*XH?Dqr)wy2WTM)zB`&Z>3E0>#`9xD#I2=x@n*(#qD(od=7<FxePS+aGLiWMUu)=)N55BLGdE(2a4JfBGErKh-jfFJrpCq-E*R1wGaf5UcJ1nu}dorMFm=a<avELIm?bJFXJx<%7=njwSPqDo%R;O_cOTPNh&xRHtB+2JXnddTX=9*~SQsjebcGV<@|m=t3cJ!<+MtO`gL)Cra2Ret0Qqjn&D4w#U;rqvd#WGbZVUY#u)P`K;4n1C#joo#P90MAW}hdpMMHZF+1i6qgc07(t&BOfK*ea@0FyGF47#L$xcw-tY^ToftR3P7DXVSFfbBxN8G8kPJDnE~2e>kc5(5>{IlKhEF*a|5;=hNG28#^yRnj#2MzXJEZ}D^I(-nJj8dN((IaL+0V{$uEs0<jf{4LyW+FXY@%JMZbc}uU+87WRJj#DYS@X_%a#G-I}Vd%t17i#qORLhnDm!XQ9!7SwB+QlX4f6GWNK=mgQ4Mm=a8a07C5?#YZY*;Fq?ul;~x;RF!HA^6=LC^)7Pp{`U!?pu()19vpGW=f}tV*T{CM9lh;s>U#y4A8-QfIq^&#kUZnI!(mwcHxr+iia7w7Z!(ANLNb_wck;<+v?WyP>s^!pQmr8HO4;;H|E{^=4_xb|<@zD+Wh>EB+<<SwR!c(8WOteKGt+Hsj2T4&$sq;^>FrC|J$oZsE4~v0$pc*d_G$?n&JQEYwf)Q+Ucs~LQinJT@7hkF$DPFE#qxt|f`~#YFW{uXqrW3Z1TD=ROLC_AZ&l^!Rmc)tjCH9<rD{6nMK-d$<^r-=!#Q`Z7vtukB&1B(uUiq~AFB%kQY1?a#XlWOIzZksu4EC%rDS+A{EXuIA3B^|_>267T$u45S36&efEr#i7%%|HK5PD-9I!Bl?p>qDRWvXtv()ww(+G%qVIY=!IZu#<!HzzMUYJ@SKX&E+Qkt>DA|+&pgL(*;(0o_Mazy5|S=h_`0N|q&NRZW2&#ht3iF?-<EmFqoecgbd|66#jkCP{h!=RQW1rQ<RRJwc9CG3e{7O||tU%KCS$EH<KCz>X_*Y+rGwL><4I*}jOI_|t6JpD~uJ&YVol|FK>j)k?-_*c22E{ZuWt4xEw7d@gzEsqb@%Ii;rRc>)avj$8sdQWb%h%q)VxYH`b%74uC_vfvOw|lyy9ZX_(%PLNQ;FVVl_(1@Wo<LSA0OIhQaG><7eUFflAOCpkXu>QWOg0`G43cgB&zh1if(z#u!t<bV^cA-*e2gMY!;>&8G;k0HnP9{=Q9%tBWcsY6T$ToPzsNm!Ss?WF5Ey_3ogCEomxQrK^_nYvZRz(t%qFpBIE<^1Dv4=HHjOwotB^{ofDA8pyR`gNAl)j=#h4Du?pnkpCc}1a(e&)p-_`kygEiO}MSpQ!&KwbGvF2;T0X~}}Uzl8oj(Uwtj;^*yG9lQeP8F&8PZ2dArxN{)nPiH60kQ#v<GaR?u&NgKvTEHQ2vAsGrR?n`F%MXFg9(U;o8XpM8@CuGJd`47#I!(nBUzXBYJZ&6Z-SSvOiRnt1;&#$aYd%h#k0q}Z7hHMgs>7ac6BWETauifqK9TDJ=+YqC_tA0#?Qr!9Q91hq*+9-Ch$oAD@A>?BCZSAL*6onM(q+d-l)V}0St=uT39*Y3TS!F_u%nlgClm1Sk6iT2c04)fo$!TTm^grR}WsxefG}1zkW6J&&WDTZL9Gjj!QQ}ikbxwB|4~QqT2X{ugZmmMsMF6GnX^26%r_hMPo9l<_f^+lhjW|@*9o~flF{V&W|P8tiNMHwtf3zEM)7fRfyz~BPRb3#<r8zK_Ua`2A<Xp0^s4D2qG1IQRZ5fVwj+5dHv@|t%;1y9SwVU(t%(fnj%&+VtCG{U7{Yb)YJA9P^89>vaz%uami1xm^)xmyQz{d>|N!R{8_=;0_C!eYiCBh+#$rUH#81GD4Z0kEPA3>dJ{w*;;nxn-LV;mAu5}^^0m*)bdGv+N=1h!H1?@*3?z+rB27}>PX;H-=0b)NI5C*kc1x0!oeQ@e+Wbsv>yD~}K2q~O56aOWV~(wa+CPBD9xy;7NRLq6td>fsnodtI=<JD0NuxxbLVWGPFWzaaDE{Wsn3&tw8XIX!Ra2W9QuuT~Em;K`nDYi&3Mz3^=PJf0w`)m@RWa03#GA1RH|9JQ4^AfL;ucQiUMHaS?4D7USIOFbS1=6l3SCR6`^5ISvMKpQf3wBNKiIR@wV7+20px*6{-%wq*e6^NXWo=Lnv!@TflzF&VN)Ss)UpKBQgoaPubv0~fOfx4-E`pd1`qK_{44-MNr|;BqXxfW1UD69M_$^ma_IDpiXQR3S%!Uj@c@PUjK-LPRqLRAkf>uH>^VHmvFNd+X);{E7atxOn7hJu5UU0FpbgpoG9VA3dFI(Q(PeKfR=nLy^{l{0u2-s8HA72Spxr<xPh~wqiBP%lYEyXcB0cC~L%+x-v;nZ#`{YD6i3T)C50|9EIY@9{bb^dCn84Noy=bgr{-Mu*VqB-WHLYPn=$r;a=N=k|5%p`>BOr~G>4%t2OKFA|EC4I{f}$Oza=GmOU4OtUl2m062P32;>LlWNw<f0i0cDyg^FK=onnRVG>_H=QF3Lj9dh&uhWspT0uKntylK+dUM1En|y$?e#Nigm4{z-?0OKyC?df|)b=8a^tsxfTi2-(dNhltCU!1H-jG4@OByeV8BPx#H272h3LHddSgV$u?db9M#p__fm%%6-!)eDZ>7kxDjXx;|zjhx;jMB)>k_EoU1RBANw|)JLQ6Ps@_byr|h#1-`Qd`N#tN_l@$xUV-Hi#759UTYF#hoGGUj+MWXC#0okEhe;x%fA<ArWd2%=w^w-1L$v$Zq=AG>ht_@6M1{hFHXBFtU@eBmG2>W$f>l>kS6&w1#^LJms9o#K&4l^a#=zIJrPcc>BxrY+%tv)^I$FkUI=d7zln$OYxq0eWcoI*T$QI%izq|<!qq8~;Rua$ok^8|<CIbBz;thIHE}etYqPTDz0e$;a<qK{xod_Qw774r>nrkU<PBUoLECqIQd{IFa+iNSk!Kn~Y7garD1B6%`i-8QGv~hF<@d(c6*6-0zym}-3BEMox_*D#-tr-;K2&JsT8bk~(VHk|D!QpPUXEk$LPMSb=>Wjvm5vcVP9stH@;BCe>RWf6;%dzahe(c!&pD|vL-;MS;@iZr$+QOc`caheZg?dm}r*?|b0*A<xU6t<8R|=AI8Gifcy#a5H6?pR~#++q@ycRw!u#mJdFM<U~YJ)zogu5`akgzfYgGc*8c&A<|8qbMAJYk<YMd?_?2SwthMT~>xXw<s|2l0$OtcC8X=z+uw<4)(pTTVvlrm`Q`*&MN`ug^M+3Qr|YMCt4XZ|}nn{ah?Oxy8Nq3Q)`cyoPi-ZS!2oN_&D`Q|M3P8=a0#;dU5SGlo}cEj;LG3p*_rzUCy^cECN$a6-QjjT3$oM_u&UXi*O;B@Sn3wI{L~jZ&8sIPcTJh5f;(YSn6CN1`F9f#_q0Cdw9<-qLiI!BqpN61i}MQpoTV!4qR(65y4-3KwTnaUV}z`4{d^pWz!kiQF<kqc);TpJNa5QKQY7-1xiE4m%^|)bVaicqo$wW^$j!A-=OYb<w^97fMf&aYiUN4BB;=#>yypnSKVAoK%nJEG`G4No<^B1BYn}h3FYwaZt_#7?pAOvaJw6q+sx$w+vL=GTX>CnF@MA?#N1+gCyEO6%-O7Aou1f9c+LPIIsUErI2$V&-KGzNd!-RpE3xt*xe)!Ut&SLSOliU89xRSGAB=98AzDI0`6K-PbXe*+>W(xkikSRW360Bh0d-w>(JM%kyExgJmAD*E_4da6`vEr1RyIm#Y3j^dhY!lxD+cT+v!YH%aS`i_7ZQH!f!#)ve*;9#-BjUuJNDPca6_eH<P&PJ4lz6vkgw7%-WT(70E+rTd|yq<<l3-55LT${gY@!5N4lVYx*i^9TCu%><XQbE*SX+2gU_q2Rmz`$hWVwpgCrUOpP*PTsJB;FE9w9lrE%fW++p9_!4ZIdT_(94fy_8<DF78Oa&OAzNNWn>`4%UbHH(dgkeSUzj<H>$3+D6uU1sQ)t8ecRh7iV4;n1+@6ZYW&jfWy?GYJK<a8uY^M@z%WRf{C2*D*NdOOXlP}jFgJk77UxMLWjW17Qg?)PhI@&Fk*r+KSZ#L&Plo!ES0-JyN}%lVgKbF8MJ^fC(!G<`c8Z_vws1rK8*70hm=+>QxU>}Py_KdTA0PHzJTYxpio*xH{}XpFrg!{4+CNs{C&%67;)@|J4u$#rBY)0Kkhr^;yd&MAq_DVRn8U3R9U4Lp3PZ15TIxLPXdb@y>ZsV45fTL*{d;G=ehAa|Z`h^%m)dxoo6lj9nU>HIL&_6`i$x!n1XX@~4BFTE3Rdf?nl%s95D8Lwr_Ab#86@*JfhRBIx|WdtLA=-76ZA!Pe|i(lb}iYP{$rw&bik9G}z^`HbuSy&^Q<)Io*2d|;$H0mGXdo4aCUS?alD1V*}ZYaGZ7*ha%&P^E8DF%mZSPa5u`GJC7*5y#<279)995&dY7z#y$RrQSVd{E>NM}=)-^;RP3P4xi)*Fk5Wmd&8P#MkS3tvOUi3H3duhkk$Vqt=8+Q^tP21<q)K@YAQ^%}8Mz=e|01)5-Ux5xEcBKLI(cZkeTSh71}x0vJ~(kS`*UH$KGH2tO;DdyR{mgaou$z3qc0N+`kh=^Q)9sPJlx;t@n4)1jd0QHCZ+o7y`C_W^Jy9<opXz`l}c;F}1RNd~Tn*mYlWNiWWM#es^WrGqC}#}oTx&Q%w_Uwl)veE5KXRpxW`F*ueieFY)&a$bw_t-!Vu_&uqx+dwA~+Dr>YB7IW+jkAy1DC(hvFKatOl#QuhlBHQs0<Jw1XRV;l?EnoiC}L*r%I-RJ5Cdm9BB`V-WZ<%&WekoSW1$@%HZ1>|-Sat<;J=uw$R3P#5CxxB?p*&@=YNS5N|@(J_Y`&Lu`4Z_aj#-nru}>VRUiKmKCZUr_A*DpdlroMH2kLzdqDtC-uo4(<9xO+VvA}0VSN9l^&@0JdClwzqR6#bz}3An-s`<=WX*$lUUJ16p#`$u*XNQd`6tc`F07zXa<;%Ua{CYG-{)${pq~*kDnc!H_v!^_;&^a#czcZBPi|ZQBkj7S(GwLT6u*+4L}Z#X36vTB@;c|jDRU}BG{z+Mg+S-Xm#UG#0GP7i+)j7<LSjLO$64QE9)du{?ULpg(EOu%h#@#ckcn@Vsh8|TVCwE&CTE=T?fW~T>`CxCQ~G1a^0-e<Ko~mfIEa#Od=E4gsp$EQlqlblJ+i1c%=5EtzNL}PQ<b58(+wCC>1G6!sf-g*an|%^l3%J~rU>i1DcjFIH)kxlsWS<u6`smjq1E&SU7mq?7j|&$r<RyC;EA{gVdUMBdL|My-3#265s}zu8>1#RzfL)&Azopbdfq^Dvkzm8X1NiuVmIsUwlRARKMu}06}p2L-aFtb`4~R;3jVry4mOlsz#t{kRsPn|*OzbVn`sD`#a}x@OT|5+@v>O-<LriLh%;Sz^;~kJ*g6|jpNh;udxQQYocu0o(4(JbogWX~4z>nadPqpT@}EGSQM)mH-@7uEm4Dz@`mTeV;>#k4vX82YAM)>O)aq~Z_m$2Hml2T~)9=ey;3ctC%$7oUaReFb{r>oUz0|XmCHgq>ftwHCSNg?0^!$(yZFmT#?m8X5ukBx}YQtV?ATzB~wFy!~EjxT<S}M<I_VoR^7~H0ud1tJdP~eu-XP?L5?B#}7<+W0BBlm)lk{v_EVvIShu&0FJK~)6r1Z-syrM@fsZOlS)r0v+*onR`x983I`&%>FoG;1p`Rs5Fwdm!*1{*jA~Znb9&3CL=L8Q@(Q^V~aFgB0I6PRh$^C?oR)!Fj+`MA}e1*5kZP=Rc+LeYCw`*xOt6SS*EX?9z@l-$5TEFYYj-fyI^TpWrA9Z^ENrvltIIBfs%8^&XECxgMumAQSyTqFc6+D<P)A5HRg0DS|(_1gf@?a43N3SxkVs-Sd$+Ef~;?YXo}e2MBLT3DE0@P0)zx1=x{?Ym!TxnMB9;e>$Gdu7I-@UFED=pcvw8uORi6axe5cDatNU;Y7D^GrJfh#8N2FxGk+H4HB?r3l%rPg{}<7{&A%05y|}sPF7z?4um~^Mvzvr-kcmL4-1XrsY)*w_UT;{cfxxizYrIj=p=)PYb6|c#Pv2LZ6aDKEh<UiDP|8*IOv}ZlC$Ouu@LE0*GW=!;|O`I2(aNWi7W@7A4Qd!u2{LpM%J<M-{H`sYZ-iHPf$ej+p})2v8jq9Ti`SbT+N<S3m*oK=pm9Pjv>jDm9;N?<3K_b*}_dx8mKK~A}K(mx2fGgg{*NTt=x$?+-s0LxuvxcB~xw~TXGE2BMo#8+@h|HxlOKc^+F_<9PkDd7I@a4qC<EoiqJM@5UD%A^cc8ePdfE@J;~Ubg9{Kj2xba0Ea7r>Q8@9rs%QW{#Hru4KfLoeL?ysShAjCwEAL6fA@E*wN-K8{QIYt5SVIX3dqbt3kU-YYM_@A%q1UjEV4;!XT-0LHwHi43`|NHK=0#5&d90oYDO{X@c(|BhtI1=XoD?TmY&AU0q8i)9n-cecO$_3js2WLes?xY(*cwM5eJ@2|EY=06=Q`S10aRQVG>dQODO0h+S(~=|tb__$wCFZI2~_q7s<HKo+p+WIE2$Rx$>N}X0yG%70Ae2gNW_}gU(%|LI|%%04vBU>aug(nj~hlXte#Ctpcjy3u|%rqqNs{45DPIOw+L(^l(H@0$P7uy39S$r$hiuN9Be*hU?v-h+>Vh4%S59-ak>iTdAy_h>7fM!U&}dh!YC2PkMl=(M^wzLH0_R)Orxw297L25)8zP}j^SCBlCrsFQ;>HnlD6SG1rM*v<bDt&HT#6IY|>@$vPT9vm#f~{ymCgC*o1uIJ)H$~%LGqqAII&(Mp;grLCmzk^?=zH5b!)IT7FV&n|aBArx0K8Nf0dDG2w|7f%+#j0N=y}lGTjtPjW*9HwQ4R40&+nm1mPb?UHuG+4E>LUV3t@4|W!8;2sTlkwrN0|AC;v57Rc8aQav)Px*iigGUbx@3yXJNAH2$N(kMs->R0h5W_5i`)^WB(uOQbI5({U-rp1Q6ft-gDS_MRX|O2mw9T%o3SOX0Z+6#faUobr4u&1RV>+-Rfdtzdfhvr{SVq;@YH#QXhr8~Olv8mdLY&ET5gQshB_gNRg_@RfMm?t6MC~!kAlff9G8#d&M{qIyaa7N$+QzAs%x3S7;YMAMY&-pPgwYn=H_>TgFwiWdUtNiHi(XXEcX)11MPqJ;$kW2a0yqHKkK~asG0483c0+zPr4tE+-x@z~rzn(_zfSmG*w-n|@hAZUhu~GR)%V}Ilz8M&l?m`1q^tW*vRn-fDsJ<V<zM<TFwyG<W;S>n%`g?b^X_n4Kyo-lh~)M#?uZ~Ocp&3augHR_?SpYiXVP{;7}f*>oyOD8m!VS{fI9l=n@>w;BHme(4a@nGlkq29IWM1#27<O!C*9^@!=$4isE0%suo4Y#kj7_L8UuDVf<YAHp(M@{v~c2+#kB&RUgL9w)S~UxvS4$}XS{Ph+ls&lHY*|yi!)irW9gog&$-?3GRMYAGR~!HKKWYK@zIx)hxLKGqlM^gL^#u;a%6?$)Qs{`BnfKW@jaSIMBBZWgUBxlUWKvMQs3WN4lG#Mxu}I>@ynjQ4NR$Uy|-ga21vjkd2iD_D{*5n$8rB<PEj8*iR1KFP0_vUB78#zdK!QGly(nTIlzJCoIV#NnEqs(p!ckpIFNWdO~4Q{X)y?E8T;0YTZ7EmE&cBvaso^6`QiM3wHjk5*6wV(<-XX|9U!DV`owYNBAPf*t?><=3B~v{`9uy;3EOh~l+z3+<Qx>m(pC?vM6!o7B=3DJYjj^Zy;RP_MO8|^BXp8}6uI(J_sf)ilrjGnRlJ!!F7z6^_5K!z%`KAZTtw4;^rLGh#NgwD>x@LYCqcK3r<UVJm0{y5N7jab1|n>-iSsP+?3yC)WKRnX+Z=t`bnGmc2-f%Jl12q`uVSe<<N^^#$>+vbo+YS<HjVJJ?%={G{~>cU)*d)+zd2?#gK8A9AM%b^w5FIhfPUJ4pdY6kkhhS;U9tbcETjVXoM@lgkM;3bn9)e5WQvWc7`v2EIq-$OFYCjQ{C#q1#=Hi=Gs?vSw37`Me>|Qlt*b$3R3f5Wp=sRSC(&HOmdhc|ofN3D`nOIHM+fTg!dRXFU|<VFCaW&HLiE%jUxhcdjoAt$dp-U|K?EQq&u?6&GJf{`z+3{U3i!t)L2MgpFw!=x7|Ag|Z=&vEdC27!zF>CXBi5**>Kb>$!w<fzkreaF`o}iBC`QXT<17;eqMSy!1a;RJpJO6<qsrwC8YdHZ%Mo|Ms75HujrS<7=7IXQ?2|*xJ~OeP={RpHSvBBzg-M%zbP?yTQYs&f&`uOEBs)nA)i!?fQwrk(0pn<NH&jz0=MKoN18T?Pg1zaJQLp<cTo7M1&q2l$)k3~9i9Qa{!y`{X?-g;M_T3E^CY#Jk5$&AGSpXy=A+}`Wlp8hSur=F@SRh<t>Hmc%3rK7)2{H?JsRa&JI=+Yr&so{DND$a<b$Ny@d`KH18N&dZe32?vS#qAt>1{uSTf|3;D&dOsanJc`DoUq^Dv1WlPa8Sm4Q=&w;bjnw4+?c{*z~YQOnfQhfUy}Si1JCG{)ZocAx|nF;i(?dcmcRte5726Y!wEgh9lIBKUy4xX01)@%5awP2ODb=ZHo?=PCNhS!n1cR>oPL)D~!t+g@t6kycKR>`fp8kYyt&iqba!oY0wyGT(x-x1&)0%D)fz)lTcXy7)gvc0&J(Wrbiw<bF8qlwPDz*r`h265W@_l+i0Y)a-er}ejO_^I)?0?r7^wac>CWg&&f6PALmF88wF%vAgsQICp(0k{bA|syU=)CEYvMPRp1D>|70*Uf6VE`tfaiIx$;X|0HM|6J}07O<l)Sx^h)C673I1XnVEO?Y8p4Hs+rlxzjV1V)xQx4NBA5($N<Lf2|H!_d&{3%;QKbyjRIVCr2z|$tkA;!7PaYxQh1WpY`5$#Du-W#(Q?H+Hxy(rMx|Wk#2p<n!!QpU4-qMRQ7VL@=_+RgH07*jnEgRBd64OcSiG8cG`l1r(-cBJp68HF(MnzDLPnlkPNzgy$N@33PVEP0o{hh`$rp?ZQKpWAD7e_$G&y0b0&Y!mz^bO|YkL31E@{7%H^GeLY8b-zSROy$xT#Uue7sx<oqUYnBpdUn?!(Iz((&pC33gB&5AI@{%D7a{dI&0l*0ut#u9%#?U3?A++ID~N`r^mSOXFcU7$dvgFY1Taw6yXbn|B)E4x<7k9r@c=lAF9g+CmBRo+L2OS;6)kGXi1@qgn=jC#@N;)R3mX5JnqVM*~`%8Y%5kU;--kM_GlJc(5{xdKNR2;R~mTSc&Au+hdwlVF>#s!K)1-9?Xp0z#JT+pU_97L3L8WI#-6iiNoE9>@IzK8TJ|kRGsxKij`^50x=;Ck^x|hl=!OrxvPLRUQQWdb=x}I*Ah1jig@N;T4^|*a-CQyc`f5bM}U(Zt`dHyG&+9&k%PycnOVdff@ol~KZ=y-x6N(6h)r;xumT|DZKX$>6aQc?fD0_ATVPDaxK!;7GsWQ!xC6!Q8;?4=(V>~j;G|2B@-N@KqBR56eHv7u+Pgp%Gp0a*UO{Ap|M$t@C<rhlMU>mIbBv0WY#r!ZZCsfGTHbIaI}nRX+5lp0!WB-cD*^zbL9SsHRo*sUxg1y8*PBgiebqOG1|ftrQ73HLDW#MV-Q8VjW!nG%3IqTGL;^wrLjsw0U)tVP=MYS7cFuWk^_wZ3Gnd<+@><qieQSWm$*h+SpI6KuzeYeve@&rW8@Fb<WiE%l@c{h|bZF>M$>korq(2>$T{*WF@=e|t=B3T>uWQMq*Z-7<nbcCj=Fm}J-gK16TeAad;Py^F=7*khqIOi|L2Y8a@OpMK$qA}_q+XCou06AddhD)MS<Vcb+(cRs{O0klqupnCgPJlW77iRzTQpu;G%_Oxxlc{UbY#kG4Z@mm!gjjIN)*n41{i+!>1;4L2=CrAuIUcCmMGRn5|%UC*}h(5{<*fV*8&~0#p0P9>e_wLz=gHV4K}CT9$esjA5X$UfiMQ5VqPK%4<qL*YqGrEq*Xh3uyt<J)em01k?JpN!)VWV$Q_miUT4M0T@FE?9ye%XZA!J%he+qenrMfPlwnye)P)E)dnw1Qv$<mR&kd$KGvkN1v|B1{%fD^$3gMTpF07&jg^I<@RYH<hzG-U5XlCUDri1}<abXzgasi@Nhl|3v#0M@e5d&mlT-Jr-+37DM4&o<$Da+K?gG?jO&2{UN0mv$Z0mgu0ICdR1WW9Tu3EiQ<CR*ljaX$x~1I^PbrQLgGyzF2zeIFX6efJt9^)8hvtAxZ5<sc=Nw3Rt~;3}nG93Eq7Bn=H$4Gn%>{xH&a#PGo2x_28ZFTV(hc5boiWZ2xU5fTq(%H>qam*eT+LQQ#1lv)`ER()Xk;P|o4vYJu$ZM&Ku#2VJbT_!PROp!IwQF*MGEe}z`!twaYbdcM8sSdGwKD+uhyuKldH}0w%{o{D#INuR})7!X6-}V}Tnvq{ke@tlBTB|$l+TQ(#(flCF%VnXFnrZrN5G^#K=qU|2U+;G}#nIMU)A`6Dmu-`>Y9)d^F3s!9=2G`O3Pm%a2Rbmnd2xD19|i}p*&+PE*VyGchHLpfEYHK+ytynY8%UwLc4lLz8BV@R`OWp5MjSr3?nI}W4Qn)WYFdB{sHc2+clJ`ADQwKmdb5+ua2s5w%dojw3HP$P_u42!s%(AP0#UGeH;}K_W<7MU`CHkOUGB@KfgD&qIGIja*G3_%b2fpgC~ePQaqE&Bw|=rsw)*(v0t&(#41~Sy{Bg@^cl7v`b+ezowr-_P;)dtS#<qZH#AOB;EDmPgW{e!@Y&Umo-ag1zJ(<3i`tb6fU23{Ir8V<OUJY|Xgl9r72vw>SL>j5E6;xtT=mUy4VPAx35)~4V(1><`267@^6RA^;@-=+QP)6?%#i52hH`zhyjRQ^aXCH#HHMfz})qV6I=jlS~D6ez#yhhkTuk1kYdCnVw5VAWLiP<E(bbchOtD{Xl9AvjDf6GwbG`qO5eQn`z@!5@KOABnSOpMQj2qwZKCL+2cGQK*JTgh=~OePu|9E&3)PDBbYAjIh5NYbY#<1|7ng~|z$4pcH@EEkKzEsn?$p~5Oug)z%P2MbY&T`X8gNgoP$aPZ8YK9NF1vLqC&>v`<Ot0@v2G!pWWiXpS&TJeJk`r5m<ZV<LyO$Zh^yrzsw#b8ph3x+<$Dbc@l%E`=J*DCYGx!TWPTM6WHy_eLzcV1N$w)fPj>37xhVJ1_^YggjyT6VX6(Qi|k`BrLm=XdGzZ_mDDue=Sml^8a+{Z7caRuVTHFp(_d!=--QBtrI;v2sSUmF1O@go}wtv~f$oj8}IaGi&h1@pbdFe@nX!;==Ep!*XpNA^p<Es8t|La+RFDKM+MDEaM8g+mbp*UtQm-YJ205@1~!U%(mR?uJ`%aYHvs#-Sj~k$+apkdFk{Bu{xf`IJ^8d)&{F*V{Ph@CW~2<H{9p}g26l=Y9!Dmmki0qB&CZ!|3fUaa4;ik*Ex!n+0C=Lt#T9^5@pdXh~+k>>assK`28|w^y`u5&7y$D9mk*NK8jrDgT1@aYHD+Hcash?C;zH86pG`{FC}ulkD`(DG}J);q6kL&%j>+x)!i*+A@0^~9y-pQf66<*?k}O%weX{eLwOGLSe2Mbh71`pqz)WTMuk#AfkFiZmJqt53WgpN5~b7yRzZPT6%;xUSiV3mkm0b5jF>VUTr!gSXz*YWWmsTv;5Z{@q)7&bjF>zYC}4v#p>RI?wfak^?3-}{vT%_^A|c?DGiq);wQ=L?87(}ddL~@ZU0q<Q9<Zk_L=eg3kx*!bP%isWrjcuF=dX9X*rD2Xlbff%jXt>$Y{`Gyr`4{Y+Nw=ezEvvgX>)yWJA*8EQMw#@)l^AxnwvAFDc)eKgtxAsukl6?8k0%H5VZ{&5(JZ=^{_mkB>|)I000TZj*bg5Rx^<-#sUJ=WD?^8=_0L%09rd(VqEE=vM!iF5+htF2n`;POi+OYQGy4Dg)|Z?DS^haVM&!3ljT8xhzP-4M9an6n50(m7}1~^2cU?EaGcvXLBIh61Yj{C0U01c+bTEFJKwnu9|)p6+`#8X9V=U^&JFY)>ciW%`h(jq$4ph#lb<hi=p6FqIr@~-X+PKBUiWO<Fl%~amQHE!-A5aJoY@$isjMo|Pp18inHhQ<Y$jEwdSch?<kr;aac;YvbzQQ2daVY3cgbnUUXvC<!=yB_!QH!IZHUbyLj?d5*s!VkOgrVJED;$Ii5OyZ(s{GBjk}%me;W$$uTCVBwIF3Ngs?p*BTrCQxn1eqm9wcP@owx4!rOx1`digM!|)98<Bc&>JUmFH%M~-%ZCyHOfOr-~%V#A8gmb4v(0jTe2-*f}R$Z#LrQuIs<d8aNgd-=x3PIC!xSXBY{M<gpO}`!2kDg<t%PB$G^h%AdYU|fFmAzK)2*HR<pNUG^wp_mBB14dqu=;BQLCAUb@#tA*d4_m2a}`XPLx8DPu0p9YrZf`)<q&v~yv&tL#jIGaVkH7GlL`q*PMKq-#P0I(yf@--^GvXcw^SCN#w}KU&(7}6TOnujR^Pv8f37{*<7AmIuzrA6h*~@1P=t*=RyS4^EiyyY1;fIHfHaTu>|^h?pb%?&&z<_iQqBJc-+Qh3(!HNLX7G7)-TnCO=Im0vJxSa`oe8Lv7L2mu2zmemQ2-PU501p~fIJ=%^{CVK0p!6*)5%d}q+lf)5%ClRGm>FI0S5*Nh{0%(KmhRWkyb=3kdBzdfAEu&xf$3iG5?hisf?1qK8jf@bVtQjj}c=}MBm_H1C|VVO;igYuKipUN3@NbDMB4+;p0|Y+K6?6l_}o;l#So3%tEe{Ay>6Nuw5yo3vPgBo7k#jY?F8G3U;mJbl!AXfW78-Hz;9D63rdb1@W(X_Qt%F=mWAdS*=c?v3@=_@wU$)+=IxAdEdU6M}JE=K=XJfEQ5BDa$hC7l-+g%`s=8Va;mfTe<Y`kvst#gdF5=R)5`g!oHC}$ySLm7@0EHkZi&NH$k!G8J-i3?$gmaO%gr6GJNkP&T=J^e_xpzS_YczmGyBd`jjiO!^Lyb%7%Q4t>2Zo2c-fUo94GpES=J>5{-T*Xac`o3wI<Dwcim#dB6)z_&c-SBi}?s`!4Ee8fwtRcc&#ehI{%aMNqEx%%gGaKU5LPhWY8%iSWyN5*+1KC=)vZVmfu1{F|u)7EmT*To(W?W7=i#{2}tcbb;xLEA^1N8TJGKA1@hcbh6W6Nd<t=Z&x+7NPD`1g#;hZt=HMAyjn#GjXL|Pl1nL5HPz6Npk<E%~r!hJMpFFL?4MHfG^eT+TE`S1`xsa6RBoa<Bc9CwT)rULdeylaFGIz)tJ#OdXoX#z6aE1flKw69r9|^c4v2t*7vW;>_l)9gJ#!!(>y|^WgO!k2VK>}!3@0shN5Ip_JsU(SQ1dmS<f~;a;`K}<5)de%;7oSu&v}e7U92>QYg@4a8S(;z4uR0PoA_8Kx{RRq&SDRqg^$`e-vhZiT4a5zcPBAVZdRCm@kuPB2&8}j5MKF`N4aeYL^L%H?$R#=-Mu2$x?3gcBd5<9>#vlAqVjz?OSU`~kR0APHaBK}CRz7Dh!WDT-ogde!`HHl-sLXkYE{fZLv(%Xi*w{A()QP9P>~MHjDeQ(%S1nVrF!u`8VqrWt>bS@Lh=p%pwn?L$RVquQ)qGyhIwVDaNA#DP2U~d2FB?ItX=kBbikMhjcFK`z`v>(FV69U`e&zdhT3!+RvZevwEx^au$R6H_%OKPqcV5;2)M&#Wk$2`@`1k|Rh4qJFBeHEQ0xA#0vTH3GekO3jF&a7^v&7+066M0KvR9jO>6O3{C1O%RG>agX7{$y0=87fjY>N*#4I^xcVOE?9!NO{X>`hkGs(zCW|EY!JD-WEP{&{h~f>@kvOR&LwG|A)_?GKY(c8Bw(itlR(S@paWEJwHVLrHz&Zn)9U--N0ueTViyj|6iczs)8pt>ZFkOVw2t=(M<aKqC&3|8LZ8VgDO+9e_{dV6I@8Gjiqkn5e(|P3T~fRZFS64Oqcp?XRi<rf0<SAcv!eM<4o(H4zF7Z;Q@uVc+8eD;yTk6PJkbrkTV;?}J-uY>1V+k)a@~D83uC0Be4Qs^`>)$%q5WITMIqK|ksw5ZfSUjm-cDfoMIOpzU63uJ>9FS4kOY-IGpP&H|zS)%HmkX`r6ULcg-UkOlx<KCpEexN0R3f9yFVkW--BC6b6`^su11Co)>Mc~UE$M<igsm{lki{sluhN<fVYf52758-lyK!KrudunJrwt=&;ou?sd-AX?l^#XIHI&C(^lor3e*L|-DwoZ1*K>b02UVcrsCg~ipk-ZL;_ly-B0|C#{+3HML5n(x-Zz1E$w%Fen-^HvdtG#cBH6{pa~Bz-q>8fJC}<#O<vJXQCeDfwWH@l|wDG8VRhIW<5Cj;9vxDuHkSeMomC>}UiwnoYF9p`RpI0RIdZ1v*m-gmfthTHaQ3?>6=pNGm;5GIxOyU6=;?s5dT_^$y*9UI`)L!}<JE9Z59}UYN+2Rf5jjd%SEv^?_*-aYt~%_OnQf@PDwg|6C29gkpcc6sXiAaFRz8YQ`fDsx{u#SOTmsB`tc4*g~8G07Zx3`td`6YO#Z`vZ5-t2NY{lU7MFo#OrAdHw^_21YB;|7N1-`Gj=akX7wc%AQ})oiTyoi**}M<n)`11VaW<|0|Tl|<mK?h(X@|9tnf<97eMGNZ)1C$DJ&up^~Q+IX<`1xH;c+aMUS0g)AAWkwbJLwO_64x(TcK*sOWR!AolQCKODgPWg?+XB*YSN+#RcLj^7;T4V5!;0byfX+-3|5{b{ps;)oL9Ke=N!tJXNk=-2%b86fMw!+^o{t!FP+k+BG%l_;u@pfl={yP3~k+MIDu?7R|lRmyO_4&paEUvyJpdCGmJqsWO{+}}L<ouyVehZ&`U*D4jJ60)PYdkS80m<qk#s|`Uy{gMYLhP8E#MB>r*^B_CADK5Hf^JCpZMs!nhVPJ%iI|-8kLT63CkAIH__bgrA|6U44`dBSitt`p4dNbo3Qgy3T@h`LnZ;^j8Qwwq?9&r0cWCG~0wWG4Z37=5N4|L3T=`lO-l)vgLBP45IOsoXFFlO~BF>|0zVx{Zio^=E#86ZOU9K)2kN(5Ag=oq}^_e3HD4TV~OGQZr$5fPxOg3ez$pR8@yQQAxlMCo^EPwG1I;;Gn<5?Xr`HoF_1iihuC;GuUf47YNhi*R^W_7mscQ{Pvyl6!uJA<|eRlLV$>n$c^ZvmCzHK;xI*9R30Wvb>%7eIp}xfl{J?(w+8WnHJR&_03RY!v=_2`CI6kRm27~*U}aaGNeK?Y~YyHfY+j!6Bjl>P^PV@U2K4wrY9kZLEaqfC4=yv6$&4HDl~YE*C$iqt5sRTK>7}C)+tGJPRtT8+$(8DB}zdh)O0Q{&qk@vu7n1Hoa+8EaMwujuWK|kZ`ma~)^{BcNZKD5ew0M6mlqJb2DWFEm%sBFsb`)cT!D<ua!)!K{G+IHpREC%OdSGA|IGV|DJFYaGELjQYHZx2+XO};!UfXh;WQNoWu_;BJGS^0+eEOs=RLAyD_A#~_?XKe6f)>uz-*A9p5^K9E@o)&0n#AgdP?>LHj<%Qbp&>S2!_fUaVb0xnA8BngG^IJBDTGv<zBxI^qqfVTV=l66JNT9G{^4P#@6<{#XF~xFF`wesTv`MX{~Wa%E68-bWsxoc3}+(dPNgNZ~!zlNR4NMmnYRqIjcdyTSt<keDzw+U5VsWlXAWv>75uven{~U1Ql^b9uGQnlX<euc$yhY12$5~utXI=Kocq{HGV6D3*&meBrG8Ndy{xj@D<Z78t}`5AQIAf<_@~JbS19K15-Piml0@Jt)lBFU6IW-N_(;bVV%KoaMMjKm4mz1NV(9!gckm-Mr9C7YP`)ikgwE(N6S&lNwk0-%fC#dYmzZ0jc`cDW|3zj1-U7E08gb#dmun<r+oo!e-bz>L=@(6ga_op5c;`Swppn%EpI>Uwg?iEjy^z4|1+f8K&(D$eZIAai#n}WfO&{Wv#nAYT5VmItcCw;;a%7KAA+nTy?})xVVv5*(HOfayI?kY>(fimwSq@$q;nAYUXylEKH_n8R6r+_Kq{camG}^rT&^iij=Hzi10to7SNs)QzE3OwUG~U$@9;^0>QT#%$%*S(#!Fs9pa~xb_v%2ZW&A5z0{=&fAL%1}X-|RnKxYBvn!q-IfK@DBF<C+=;Ht?-kM%4;du16DX=m6@cu{1PZ;s2xjH)0N4!oaIr-1WJW<o+W=kp+|cDr=sv)2?e<7|)BoeK;>pK|;FRPyzkrlcgO+!}+0^{%6Tfcyasq*6DywI&t65IpsFa#6p4R?R>x+JUZ9WMG@*^aR|RiV<#wi-^!BbDQxXhz5iDF|#Q*2wKJ~X)&&;!J$0vu5c}=JqFJSTi^G8@iEm#1Am?YLU0A*`x6A1_^@!j=|!|b1XG6vJ^*DsK1I=}f6tbEQ*O~sd)(h6vQ`eo_n#SE(R`5Qis+sO;8tS=kmjyi+wN>%J{(n;gzE$m5hrl;-Y4d2Ncutp(Uef#K5n7XkV8f^t?~eBdvNwj{u<#45qOX;^*x&Bwbq6}uwP#K_z@QOn$Y58z78NdG?MS715gOhYd}q+v9d=T#|;Rh-b1ax-uV74FOgpm$Br3ZK>f6+P;#miaRGrF1ay`jnhPp8Lf*^E#PDz1@$7vDUdl<_umulgM*zH<dWTNbgpe|YODn`P#>k#qdn^+RV-bl&wZjR?n}2ZOzga8CYU^z>&o>PZ18B5;iNUn?<rSS39aQEXo+87e>%wD~yzsD40G;l!E)$?@qqx{W{2v)OkIT4)JH<q-G*H2pur4=F?NZUm5o>KMih7LgMppqBl_#>m<x6^S9*2u@3yto-N0S1;hLR~R{h?h!-*0h8q_%5Qi)TjKZmem_^fpD^2##wh6R_uAY4n@95Cd!}uMNWMMn%1B@(3FaThkG-j*XFLO?~^S-I_m$H;lr<1S+?SIShK?zlO(P2zP4~UlpnI%;xZAtU}SL<PHFy4)vedBJ(@rf1YdiEY-nAfp%Meib7$30SMYNNgD2d7Ut;EFTjyz4^n!HWK{XzJ%?%wNU*@p|Nbn0yj5jD^wTD|VkMeT;QF}e!%1DoM}YdF-F5%17bl^BmWuV@=kkU?TR+bk=LI4Zpg4?)*urNylsdT52N0xgP7<VXYdx?e;cciSZ()}pt2Oh_g9AG&c9oOM*AyJ{F~Um{9hzQ?@M72yGI${D1JrtnC)lPyf#{K=Kf4sB0@CBv?+nChY2f|4yTs%_+@j&Nw}jBvRus2(_$&lQW{}Q(cY$H6lXu!fkqCIb(B&S+n0{yn&@U&k(JgyRq?Ea_Z4yB|f)4h<ZQ=SwJC`Jwe_9f4f|%d}2{Ilni>04QSh}PTnVQjw!K*!OOe<iuyP=)B_9ACe!O&-9cGB<f2UUHHfv7SbtW5HI<EWqTot+}cj>R$y1mW%jAD{Y8Gj@QTJ6pc92`ipv+zQ?H<8b4N=D@m_G|%Jh+anMZ!E$%fb{9{RdjlX&A}U#YK(O+A+kB4!6pl2`2aj;iO&^#o!odv|X!JQogkeSkKTF7gKA+{_Z&?5xaWd>D>L`^z0R!ugygz6)Jz$?0-9Z^$TbuWCi1;n9o1sP|05?kqK75=GM;k3Lj1hDupm=*yBNvu`Zw)^U{p@de?erp8XcWrnWFGdf!@a`&2lI!&E<m3!>F$>afRs+vy%LCTOKK(|5FikUdwmW=^3VW+Yj5)Z+JF%ERLIUV8$>y&vbYoF_fr2lZUuhga@s-eSnBLNj_MnLGsX}E#1p07uDgwp4I#u+kY!hRY<R=A`x`|U)2I8$c`r709kU-f1pJ2HVF1amgFxIBIzm9lYtCI2whrqts2D2s!JYUmVylxPGVo4jlYs7GIwPqxS}4GM-L8k+M~X_}JPaJ{2m;bp6~)Yh!WeN=d*2N-nMNF9u3b~0!LhL715q&oP^Ok9ofqJrX>15OZ$d0Eb7xiPdrsg6&yfd{8y|>AJ0*iPtIpSpg0)`YJ;+QCdCl3%uh`+%o$Pqp5UR3Iwbg^G!{&~}1BwgQ`W&@UAc9mCoK7dZbC}w6*~}=Zg@N84L6SPaSnGn`#3Y?Pv{z09YM5yk_1W#I>Cg()RG_N~<}J0}&1rlKnBU^qG~WVmJ$h3hD2i-lC3vwj#={x)_~szOvPUSffFkzT8)OfWh2H8k)opUrFl`?EFBKkRLv*5~{xgM9&`~bV#d(s6M*hNpOo@j4BhiZ9o%EPuPvLCIB0bSGQnQ{@mU)0%=(1mx8#e}5%RnedfxYcl2AVyu{a>rtr%lSHQ;B!&I0VAixll!cY8OL~H_yk(=+(~%9LD5VE7i9Yx2W1wm$rD^@RE^Y+nF3v{4mJuS!Pm0$nl%M-=v>|2h1u)-oEiP2ot6u$p;U=Zt=sbJHYrZ!f9EHW7Rlh+^7~RWJ70Op|mzlIJu>hE8g5459Z+NzSAf5oxN^Yw(%iM>ux+8dN1C|Std|Kf8kB^^s1P00SadqlsJ;}meT$Hh|kYia+5Y(`{yHIdN=>W1MWI7EyrC2iK{hgAkB^vZ|r+9YE7X%$d2?|HO%$LNo}x)sqP<oC?No}1SeGDNK$WHL*Q0g$o6Lqs2Rn7Fc-i=Gg_VL3yQHUw%yJ$l#L6RrWNIwPTeIe;mqD2<QrEE?_xU#8z@V6?DF`Lv58H*7A5x3e))=Qe4u`I^k#|as`;=d4KTbwW0S_Y+a(9H2;CXou!GG;fsW_(F!y0Pb_7uyyCc~d4JJcH7x2Ga<yE?>45-W|ly+y`Vyp@NZ!}FKC3(1x2#wjel_rygOviI3MqJ#emU3)M>+nt;Ik4Z~VkFa)6yTrWY5zr@&-@yo=M3_cRMr6agtiJ8eZJp+_`TtRXTK)oftXL1Z%<q<D>mfR2CWRM0=pQZm4j;o(m&>+`B<WL`yX;^Qy2m#|NSckH{I(#i?DyjXWK$thxar{sDWU5QnWHZ+~6h72(WCp$A7_8Q^V)|vajB9kIPC{KX4Td0-w{8S|Zc;N7*x#9!>w15L_tzvZ~g{EA7_XZUA~(_16`to}M^cv9M5ORL%j{>Y4t0f-Q5svw!UO4z1kxf(F6nP>X7*i+zn@hYECzVnQ0B5H{c3*Y50n0rY??ERZCu@b%(DYMCYC0msn%E%5D)=El$?<CvBpva+yZ+aZ|)Wvxph%dbL=<N>fkHIR9VzYCb60|X=R-&1?F>c{xV7*~oyWBa(kj4;M_23X+@O~r^+8F#uxg!EiLSyEfNbj%385U`0?b|SKj7&SqGg<9%rw@qwcXpxZhqnE4V_%!YO;sb_LE$cCFo5GsjEp)@l%Wp7lv<#=X_w?d1AwwvFyJ&<&6azNljo~;cW_e!mSMigSLqso?ppAlQuXHb|VakUAesYii(Jx|70!&73ty$AfSkJQZO9>=un!RTUsaU}6%d1iUod;=~!lw*0JCR<Kb4|erT5b)3#V~w^jtV9TjglW_>Wh%p^T=e9JDA5zmv%))<wykec0ztcc%~>ta3NRq{x-Pqh;RR-l)Op)k9N}A?HNaG;lzE+>!vVs)_Ehzm&6?bzoP+A$r!<*b1D*_T2q<6VcHpOa^ze|1<`W86uoTbmUk`77hz)gk7_pO2?EbJ3-XyXO3na?4`2;8h=-o&T0-+=&w@slclWE^fJ67yYX)G)!2cSopUEJ0wd6lcg3w&+l^GK1Civ3Kv%BU8F%9w%(TxMdFQ>(|&%9P;n3KC*SLVMxk4_~hCgM7O+QBg7uuHunxUbW(!qbbmw)D#8^g_9i@${O5U=e?>;QbCx8|!ch)=MO`*!hYi!p&)1UQ)erIxt1aM{SqDFtTn1xi}_y#l3^c1lJxRTWD5H@bySUj9O4T%huTu>_1+vW^Iv;H+$TzrA}cM7Ol_Ae*vHn3xZH(9_mue_}&GLAuD<(5g@Wi26rUsgm|mc0Dxk-&)Bl@h;^o4?*%%N6oQcKhlr(JFK=G5zSu5n?t0dvU5AccFPYDYrvs#-%^9nM+xmUGq2{x%A-(zqg18&|^FP<<1xm4FI~LMPdB3N`dQ9iXgejP*pde6Fvw<<oS_<TBO{t4{yIIcsslDnt>$($#PycDr|6%`6P%$?N-RQ#}h=_dwc-P0b6B9^TTBu5t2*q;Po@9i(N=xIFHsk-YB$n^8-<;%H2!+*;g~G|=+!8R|YfrsGBHKBPs$h`@_SedOm;Cfeu>8$aFd$}|fW>wqyAycdi625Kc>8v~#*8)%7XoL9Hqs<dCNCRqpuEf^nn#rp1^`{o-a6bG(_(#%9I=zu9gd;}x5Dvb3ZLiW$y#U|7mo53xQdbjBS;{Idr*isG%O28F4Ps#r`?I7j)IS)BrL9BpdLBBZ4<w7=_;-Bsj;MyQ3}vs<=29SlW}*44a~9_9$n`#XD*nuhO%8{1g4b(0C?tf3?foFwbKeYm({6b(MDC;aiSVj8w%h&rrhE={aAgS9Q7i(xT2eOD4sb#@&P+Yt)dNP4ZbBw252FS(^@QDbm%DVSvo8ZhUpIFosK7+B<K|Vv>Rjo?m_}zP(BCQvY~IwC;y$YpiLz)-d)qIF9ZLga!7!N0*M%c?M*2I&LXa0p6Q3EqDKzcOB!DoRVg|nrO{Tx*8Ry2AVUcVcS%K)GpccC#^F*Ib|P>`K_(EiSrp=sBs&fLI<v?n5*qPr1_(<lA95th6R5Tq>SKBAZ=L<O_(;otlp--@VT&fIL;a`wFUTZnReJ;}guU_ydD!eE>1zl*84`wAzNPa-_9h?AM=XBy+^)i0hA3e@4F;hd{F$C2HuG$mJXW)O&y$int%7~&Q-Sk32neYN52c5;&$w&YYH8%V>0EODYrE!OT2dC!1;)n!nyA-3uE~I}=O?bZEG==->{@&Cch3sR>!H%4>;bd@!F|!=`Y9+SBy#;2C_wfmCwoNiP!qhoMa>_@MQdX`Z;na6^?SJdNAvOiLvIOQn&xpzXQy_P7*YrlV4FDUXv=3bHlhgtCqi8Y>?$V_nYO%z+#d>Clhh8LK=(@7X|1y}r*xvtLjcmH0yZ~X8!s;IMN+p)BV5@%`vJ{GF91UjpyB0Ls~;9+_bHtLZmE6WAS;)V`ob}-Entp$-}aJ7EwJ8`-JD)t!)Tu_<|KMnA3!+?JbGaf9|9e}1Q(6tjD@8MBiIM`#YS%`Kof7M7%UoUu|pu|)$SSGVqX4XN!_tQeDhX|Vf0AGtdVSHZ4u^mfW4MNN6kXxEMXz|ypPRLuf*bz11<~WiPfHyOAq+O8xoT(Y;t34XH~l@G721a+~GY^%3Q#vfeU+dj`4Ym3wLCUnjZfU%0BFlRqyRMj?IxYElT?H-8zb+s}Rwqp~g!pz*!DdkOGxe6ceDMvHser@24iAvjg<g6)pLj31Hkubf^_ldD!Tlh_39#?Ey#sPO+?OWXGb!Xh$wK`Et0n&NG;5rz8>)F}A}Y2q5g6^=JG}m6r>1cYI{O8J&hx99_+(-TqDmEgiYUdOqHPm)n!{ILyN^2e1suLDCT?O`*I*Bz_2Wh(~A&AU7L5w{F|xX3b)Xb=8>yDA+I_#${-w+TYPhr1>Fq?H9ttTf41-3R!Pel6Y!JXbjjYc|$<a!CTYkv<0%>P2^kKzqz^V4H;<7@4*dB7ld_`%;vg_(l36)Mp6+==GYj65<3N_h+SIh)ITG5_yz5b#6XS%fsIiv90Fg7$zXVqI{0kb6=1z^ZAy=1OO_0>VIYn!jwRRy0*HW)Ef9i$bU;g1yDf%$cmXm!=kVWfhjD3+<hTO1PG2_%yU<2B!JX#-FF#Wyai-WGrZxr%g9ZnIx%`PU*Q57<iu!Az|LoV^sqqO6jS_&db3w~*8QrWy-z__X`*wuux))qyNO~Zdvn`<;9r-6=ESplM?p6e~NBl8zCc%$Ug9)D@^E8{4`Y^@bbec<k^s=A_>$hkqVCe^(MS+>;Oxj_#ZM+i*!G^}VMpTSc+wX3Jp9_Ztu9CJoBfTD}VTkL*X+rI~z&LPw?Anwa=rS2P8lVo9<+#{gtu9+~*PQMmeC=`66>gWczL6kD7HZ6dJB}MGqJU#6_irBj*q;k-O>g9u6%=ou$97kXj}pL!gJF@O@vYORB<UA3=2&{JkFkK9nlI?Ge<SdYi4vx#h74a+;<Sf@IC$ZwrOe=6C6QH2c~U}<uY0BRk0Rw<Bh9bkv0Dmz!LooEZQvyzszU=9+Vv%+8T)T8ktJ=ydbM4<j=S;)xsbbeXVPe|smQZD!O?e|Eb{{0R@~q?k#m`S>gj?ha=mb0I5aYg0(<8$^7K>{phi@zG(_O(e-~OfDYRP*q1U<;%*t0}`jZt|j^IWL;;Ogf<;qHEXx<S@ijiUP5y<HeW^y^T0>M3g>c}hrv7DwQ>kYnmF#AU&e+RSo8oC7f+`*>6oJS+V_+-^qMn?1ibnWoEx}G+&0VDPh|NkSL3N%$U)v3$t=a&<PAZJ)IFz4cE1qS8@za$1``yam1ZmeF0h>qJh{pZ0XO?;g&l+P4&hwJR%c^Px2s+je4oYktj!}+p#ip7}R42BBJpJeVYla8W>jGUzyVs6tc$L8u0c*Md%Ia@5yHAoQyI{lAW7COl+b*_;3EDR^@9hy{aAT>yiD4Yy$dZ&<lnafb62yP1$K`s=(1oP0z0P92?z<EjFia@TQv1a#D2B6Xe3L`Ao2WDXKXnR+tJmkqw3*$c9G(iud{V|STRg^fGJ^&E22oO~T{Xjsl-v>Vv0!omuk6FSeN@laAi)c8G6t6mP%A@L#FQ-P6z5(=ridhX&VKCgxbgcv;i$wICFyML~-+^c4T9`}xh^8-X<4TdCzM6mmMX{b`DC5t^W!}M_m^vpxYorN>i1&o0RF%dSHrTSPYd?Txq}G`<Z!E4;NYJ*=#+EkDc3<bF44%td;+*2-cc`LN%@P@|vlfDYpyvORO7MbqA!x~X#QVgEI!U>2TBpP)+aF2YL9%ZZ-+x3cSf=)wGTplyG=c!(<FFrwiIg7K`=9l|wQ#G`0c<#(Xb=a2x`46REd+ByO~XS;>kU7Zl{|e>{gA$FbG@wU6q{%>{(f!jQd~vtkX&3_J4Mm!jwd${0)Q>hTUork>P8Rr#$<P((AG{z^BFy?*SAVa65G_2o@Rt|NGKwe-6{gm4Q$OiawJ4{1Tlvmk1vi5Lgc=Kf-ehihLdB0X?VS?Ne*G`L(P&h;EPF1EZxv?V=@>~7o77HBRg7?`~w(U(^A1kG*<Gn>jZhMxD@;n{x?vrHF>Ot!%7+(A+%CQLVS^ez$-k-V`NN69sA4{z7{)hYC#NMsh)vM78lD9TyHKFRyw|rCQ`2O%h+y)9Pz-CE|`8Z0?nx2`@NudchMR4p(-_j7ab(A<moWr(1B`00tE<#zJWD_eyjw;vjc=EKa!~^o^XeM+lYP{PsiGjy3L=XEbgaD!AzV^Ytq2kS#0UUt_Ygk{lfGlK115F$BAgf>#XTNN-&gP`{4|`2SW*05;u2bQ7p&mn}5XSzgvr)$~!#=H&lwWRKRyF<QvJ%1$K2B<y#Hc8&n<8NNo`M3iq8tm~(g%{#B`JVNXZvfG}Ypf&%V{;-yBEcNj;Fa6_y8P$P8t(+FO(vLQsjvu;^Wr;nvQMrN;0kBoAu0g<vQ5)Tm=_-4p-pkUE(fcRS2pBWD3g(nn@c{iIT7t}n8Iv@=e8FhP84TQQ(%`G|WfBtEnzIh-Vme5M%b-3vmu$xlwHF$g$er?56;+8gMQ%j-(>~i`c8hlVtF^-p-Gx7G9>G<(R*Bcmmy^(H-=m2O3r&zNpf^f@XOFya)$<`Kw6MUcpz#vN9pNgVCZ{B}(!={K7*deIl1z&|`3*fkhEQL(DoG_wS%S{aB<Bq)>iQnx70?z^@8Sq%4*SQT}80fqB4O5aY$R;xp6m^*kH^y*?)p2e8Y(&Oa<n!seA$<2q)4pyHpxdd|QjW*F7MZP3=X;-q<BvBKVr11z=wf_V;2M=)^pK68?B@qe!l|-*Yt!i9IT01Hkaz+Iw5A-eFed3Ia&jBLp87IWlLeZ<v)gtLYlCBnGY!3LCkw`bU|{NYq4@)nhcCM9Jr<a4v6_|yQri@(=V0_FQ*&EDHNynKl^_{)s#Redt<FUrt|a^V&LGOI_HCWjO1ky{XQ;qjm(lK)D`{-^ZSIB}gskLPVQ6g*`#`8`R(nVK7Mj|1wDc#S%e$-s!3AC*-4>la-@1TqIny9xrq$s2B{-Gw-Z_tKmqG6ymob@o>&Yw+KT@!P2g`^gp-N@9N$gNm$JE@It5Ufy>_$APRxV`0TSVE4Lto&8O)2&aK|}ADfK<u0kKrM5QW&lXw7bqd+FO#b>OmsxunajX8Ki_2P(}-nLv~VGCo|j1)>?h6L7ZFP`@3aT8SvO$i*$V-g4RL+XHQ&`MS&zBuoj10n)~-^o^>$1+Dmv<U5)v!9&$CXxMd2quK(~#`<HEQd#rY$+%#UW+UTB(&|sH9e8xbh7P{5sF`fHt>1(QlZlF=(%etnov!9VkYwFTH$bB!o#21B0tc~#)HQZf=8|X7ISq>$OTT<E5$_ZhNc?dugiCY^fVO9*sA6>ng!5B&b7_qbUKqT54e%Q=G1U%wTPApwG^NfKZj0R&3XEgnqdL?_6@4%U+rEt?e39y2Jvf)50u)0S1C0d0}3|*Yf=B^0b{AK`UuvvLC9CRJcEP1H#0gPlcFQp|zDrJ3*#=0W;ca!-)(mPaNJcER}%oeV;O3As%3F^q543Mm<k`1)Z=v}>S>D}1Q%)7NN*WQJ;HgT{C?s7+$uhObOfO1CW&67lWzxE~YY}ho>h)?Z_*UzbSRGK9@c_ig)@W{uy{CG%d|7+Ti61Geognjj$Q?XJ0|Ic*U-vcrV*;D*6whsYqgG=#TeYXYM>BJ)>X%y8oBTyVcX5`vNOV{?bdcSU9Fh!FCs$sj$Xi%+jlrT!IDLUR_r(!n{%b0UOrCy_G_S-Y0qs|Cb*K1KQh2GoYNg-gWRw9xD&S-nkD0qdB+*)T^)X=o=jS+u>rL={dsvl`h4O;;KEVk51r$X*_X~|rTco?I-r;rtgBawLd6#z0|<I4Ms7=qdS^6v-Zu9+!Q*pD`xx@jRt#p=;sY0z}f;5{$1HwIpW#So9xV&eUQ{+9Uj0iW$DB+qW_&+cmLGhHn+QTK|JcQXIL(5JD^J3gIHDD4Q2@5PK+#=apk^_+}SF4^XZiot@6){RqN<B}xpWb3mUkc#qgmfRTGz$gpx^e!f5vk6mL-;3ghDN*MynI4+Fi{zRX?e}B#_Rku-fBG6q?ge#|XeAcf;6|I39WamcQeE0Sltq79m<)%E6>*avRLtL+DgVQm@A*>w{Y@a%3{%lZ?i$nDAlZs5t}`ZeB%-T`^25?_XYSjq7pHP~kku!C8`!S5Np+gByfQb|{MsmBc}wm)W%bOlo@Kb;>7Dvg*mq;sPR#G_r`e}^A@>6HzRPRCJjZ-_L$+U2_9*+{DV!2F+XaP+G-JR)t$g4E+F<1BDg3qb#ERc`3<3%)Z8o^u*oA|;0x>MUn3+7Ck@O$ur^P_5O<-E0#_H=sSXYq__~h#=7cys=SP$R3oe(iUA5}1UxG;i^%K6Jq5V6}O`E|Lj0U69r#)U{7yUUdU6*=@5w1Kslt`#q7*!~t4KKpH=8zo$Bu>PF-?iieKLAT{Bnu=FTF_-{_pyoa{Y8K+TTqtBZ<6<fi!NG%&eiFU#ukx@Zy}&4|Z<rS4Eg+9doJR6YgeLy9Z`}r<iX28^6t4G@-%PS99d5iy{Z|ffn@||qvIn5a<(kr~RiEJ<7)Gga#c;eo_L(+p79h|bE1=(CRt>Jq_~d7omFos^%3d4T?8t-ZT!1v|?KF#$F-xfdF$`>+{iakq)wSOxukc-kfq#@~w|ugFV_Rm|QdGK7fa4jjOJu=s1z=MjZH&qw(wPkb=CQ+%!Mb<8`^eb~2J4OTMR$#5GmC-wlu$TbD7`km!-c1uQ1fjN#<_D`d{83WX-MnZnvAJ?ceB4}o7}NF6T*({L@`!M^9vZesqq$IFn`bH4J|iTZslb2$hoBZ3IGqH7Az^-gJWyw(SSYjf-kTlv4x;JtJ)g^&2PTpv6fra2*b`CStKQK{#N9X?Nb)eZjDbW51Dc|^WZ)dBQq32?kd!C7Zow|P$E4#1O}rxv*ui{Dm4b^kj6##O>7G+noHscPa4G*wm`T{2@!TZ%)n`?KcIa)Zqc!yle$I_9;1QSGJ)*{@kEmz2qtd%zJ*3Cnqadbnf06cwx)Dqi>hNr2L-galgZA5I&QYaSif`VA;d8;sV?Q%j1c$K54uX^PR1UQd}gcjDmXt19GRC6H@IA5xa<7ec)m5jkKzeGRDRJ@`7d|#h;rd}G1CI&WQl~R*q{dp)hc_@p0BP*wD0#GJNiD|G3}(FVT!JopU9g?*cT0Bg$uW37o9fs`~$Pbk%!79*o3Z12x{Mo_cpaz8PL}K>KSuGVAkXZy?9M>v97*=`@>2ReS2cV{DbOeigmHVo<%zKWM6r8WJ21SO)QMni$h&Ds^b*Q6&K2FGQ+8Pq7z0u3mt7#kVFF|NG!YtImQBh)9WPjpznFpt)>fPk$bK~l_9{t3^GoGaglMP7%f1^mNi|O%E`VMYR;@mdZsU82M&MQ0e^gkRHC%PzPY^v_S5j8%q*I+oW`fqb-@2!{`S1XkeLg<ap@nUC*KkDKz#t~5??0>LNmX|Pjh_h;DWFqHx48|AveF=5yA$R`4^US3RVl$wyp(5M5kCB=#Mhcqzti&PdIvmNZn`sV%oT#R}qNf*c0Y^AQzmmz^to52JwysoS)23ZCJB;EJc*>Gy#W-Ee}EcNgr*X{1h;5O9?m)Vqt41Wf}u;Eksv(BIzM)2-2(uqQ@N%-x|f59z?pomM!hB*|R+b#>bn<ZRM5_KeSG~_%I-3so**zfRTDVWFnOYJ~#7I^7u^=Ym6VZ;rpMLDQaxP@pYY%Ojc2A&NY`+8D1sq6SUDU@>`-i+r!dzNnU~ZQGScL7MGUIAmxWr?6X5r9ZLbj7zWPY`BbUq1^RtX&ihb9BW~64OA;Z!L5;0l7VVUehI19Y+DoFG78gfXSNZi9Z4KrFPwUj`h{@JS%KR}J$G&n*&cPw~|62fUhc0<%9)eT@IemM@p{$g{8ftSUaYV=H5xjQwhc{{7Wc+Y$WLZyEyvSlmC*i8nTz}Eh@kLz1PI6wxwApRz`s(|U3M^1Y(HuGJ>@R}#7(i|_&q|FX!E9xGsjxl}!zM8DR5U2%@Iyhb1fm6liK#*b%wx19r<wrEeZvY)h{q4_^9=kQMg9$!&7C5m1Y6CNz~VK@oMpWa+EzlgkEkIld4~o*lJ}`p!Mmr2;wl7#RYOeZ22V?4G6)ISIUM%U+kvQDgye1jLvTD$nDrZh8u%ckHwR+56>pQ#S;rwj+Q=QS0OwJoo1nbWjPJV-%Bh6i{0;CF!T3XOj)Y;0_xL`#;4Yj5iH8FC0iq4L#D2y{Ah;FR#z`}cul<qr8o`L#0IpDc%LL{-y+A*?^Jw<_JR-~9YID$_?=^4y9=dw3yPK!GB_Ti|T_<1bILaVw-VG%Hwf?-_v+|>>$w|4=)E03q!&X8QL|3<;z!y)G`5&QZEuWx0QDNeT@ZY}zX{{gex!^$NBXX%7+*x-gFlnF00g7_-owM?%@i0}~SEJ}<SVrHHc#ssC<_$cJFY80AbkA5z7p9}8<jGqM*-Ec5_eA3KZd5)Ts`u~&ONTGDEMgg`r&aDQ58?S+YLR_@$ftDy#OiS6)1yfq(eiyY-Xfz^_z#&p4{WtUrhEadsa%8|?Pu*Ii7E-<dZop!-aQ1QKM|xrrX&Dd+A1rdJE%li>IFbjlmrayWZ-e2skOrq5_#Svvk)s@y*+H0ZdQ5|24+<HNg*a($s;<h((bOk)dc~bBgT5tuM&M+pER)tN;@M`JvktSb|6eaUPVZRs5JSD$kSYl!GH%-tb+d~sk(*8OkE=lwY_g;(hQhbHVPCQszs}Zh35!)O?`A6v3IQU+C0TiQ@|fKAc`YDZBVQp&}st6M%y%ek03?mohOj$XuED+T%v;%eN#xoH$M#cEgNBJl?wv(623%w1tl7`tD7+7l|iRcwx%uqi4X%zF<O~1>B2x**<gV~olg2#c~3-+;2PtN1c%B-Z4didHsc;Pzjzru^}PN^GMLtR&?F?gv$I(nLeyDy`8{H5**goS)G@Uqp;5P~w-Iz|*PVN1ObWxBi&hUJD#}qxo6PV&>M6x$SSTaVMWaI?JE4j7hc9)kTyeU_o=`MUPIs^^b-;7nble?O5IO8no#?o+XJwN>Ai8x(QTn(@*@gmMlAww}W^0u5r;-Iig<%L2J9I}ue+|!E3BBJ<o!@0loeg{hcul<$EIh*CE=L8nHs$d6U_>x-`q5@p0gGV#CPbNZlgLc*0RjFj^A!Ttwss@QUw{|dUESU?Yc5XT5v1Q{T{jGM{$>6!qaR|a66={@qBjGuKXvQ6a<T8OTn20((OH6*XE_SQ#om18!rYX(XyASwfmmEbBom9}<?`cY2&8M%2B21OXU3Z@w48mNj#^^vr~eE9R%EusHf}*C_n3Ja?DE?G#BTA$-O+{(0DNwNh;xLkbHs?$#7bzRw?@nBX29u@>JfQ<uH8L+jJr^DKL>^UsV$#odta$oOvyy|5IYJB77W~DHGkO(2)BX=<BT5a&3+_R)hE}M1ZD!1IYw77rR`y`R`{7xouRY9Has)V|Bw5f4M1-KtI#jhtK1~*!*FR0+d@;J?|Q65@#S&3s(dxd+2-roMvY>IC|s~*&l#X3hl?=$jKf0uD8_#XK<M7xRbh-{gY$Bb>n%|j=>txbDs&X3V{2Q$ceJE+zl%=quB;Oed)3pJHNI$&nCuz~xL!ce7p+s5>&z2C8^7>U{+98qqrqMcDj^}{qtxNNt%X1~YLr+RlUX06ROB4E_*%{yn(zp$$^}$bgVt=!T0yy_%m*XJw5SmAIESC9(2#~}KvP&vsg(>9Rvw#JM>B`y>oadST+pc8Xz{vPHr7hkq*t~EI0&q<!q8DW6hi!H*A0FgWIGmso@bH4LMn<bvfq%AAtTK=nHHJHb1NUo*r$h~^P#Cxff~t(@ss`wXwjcO&iIsZ6x`#3%pq`w@K#TkkZ6-hY)BGdQvvQ)c|Qzl(OoWgLq*vxZP-_~z^A-0tdtzf@Qx&p0l$>m1y%9j5>ra*=FM-F9g8*bO~U{2k<t;103{C2N7+)~SSLj2&Hy|q``9EQYG)~naml)5z<Lkk6Z50`ftZHbhYDGZVCcI5=JN!RRn{AVeQ8!b3kCx9`zN(tWXe%E{zbi!h$PYeIZp=64fBBfT3jdI;y?zrWh~GEOL?Q_ejtu?RFlV0GdHZ&m-0LTAPZ+cj!4KK?8g7Io*?2E;3=X|dy-_W+@@0OZPELhWR4KSD#9a3IQ9MD%T>`<+vhnpgALy20sfNRrvuUiq)cfD4<!nwg%R%d%dMf7n%DA-$2Vn?ACgBayfqe`*}pu}$$u);N!}9nsqA2EinO^>Avg+l^D%JT7+9HZ1z;v`13fZBchYk^3a|X*7XXflbPL3rl<w$3t}QK*8{-kqL~5BJ6_C>4dPw?O7r2jv#TJjCxh>T`NzG9zoFumU^BGf}g#4eSeo<>_M2<;;PwLAX&mct@%D=M)Wm9Ao_m@hGFebLO30|FbC-20tAR|>yjJ6WXatk&H0`8Cbb9U=&TrAWHj!qwsQP<QRhsp(aSN94=Jwgb8A<}r8VkG(Vrq|7dK3o&88jaKbB*5GAAE1t8{_xa~=?Y6tnf5JNg~kkk%|Msb)DL=Z&;E8@nD<FwIK!V(N(bQ(ZX*Zlp2_k^WqJPOejNxpEr(33>+p*<#X2nRKS(TQ>_gNwu4N4)J_MbsT2u-Zk(3eo7aA2MdaKOTZRU=0F9v2m>Wk_Y+C~;pacUB)$S0$rP{ZD_j&h;VsU9~5Gzd<N29#g@l=Ii2gl8oG#&#MzE0_=KsNvsPJy$TWd=*y<PARA395I7}Z6scnng<1^g$CU19Iv8;HbO})a}&|UBkcM}TsEiXAHm!sXRbOOF7j*<IDNan=nhr}P_LQs3I&UE_e<{fCZ7*2+YKsKwCXa5in1~#=|U`l+EQ9i?_9+_rw!yudFLJdo6whpW;aZi$NN^^I~rW&^aNi=s7`i!@!+^4mEZ(msN4InTd=*H&wRAzb@|^6PRc=~`=*V_Ro?@RjzEuSAf@9=;CCb={jIt5Q0D=aBBErcY<6@R?4zCTna1Cr3Mhq~PEhL!s2m$rpj7o&jQi=HVmb|0ddvbY;K*rEKug#ciH*+9yylYyX!-wnRzsqI60k~G9u6Th1E4aF6ZR_qE)s{AVTw-zP@!hz*z!0$gSek7ATrKb(S?Y{>=|AUef7rZE3yXET_&&p;}uTb1ttx5Xz%bXibL|vOewH)!y^ErbaY7Mohk8_3+m2c?IN$@VP^3?=lpzqKoO-biDN}qGy%m)b3~@kJ=U5Z*iF)v>cc^h>Gssbtx7<mEuKtUUv;=*Q88NtTSAP#H~Cz}#fQWK)_Fy#Ztg^zOGuwl)Jm*nsfq|$h^m71F3t8u_7>x9HHwK=ZDYVai<KQ4k4{ukE}p1$u{F;}WOBT9$|wp#L1D!tLt%n^kye7W?KeJ(NPyJ7X+k@bQ5QfrsK)H2Qd0;ra}^#x<Vh?V*+^#$_S{<@&0DyQ!;Ui#MqeiUP3uepIJZoFcA<!h>qaeczX~<-dh=7Zu}2>QXIWNg*(iEIfOh%H$p--O3%7QQ*#aT;gVCyBzP4^oWx%`~V%q$V3sPT9sF~37IekqQgSq*ozAt#k3{@$BU5&&fY5&%`L|N}xD=-Tcu#T3G_OV!PA9Ckp%O6tuV`xXz<3A@Re)LzOGU;!T5q;XQFn%Vo{EQ=(Ch)0`ePW_P<eOKr-C602iuym=O{eDK+eDb`0<}%51XfDCR%a%rz*3Kd>?n>op-~^EJn=F5hb=RpdRr1;t1|@sSc><LcJ6+510qq8np)!jfx8FkJh5zii@0hX1b3AZ>*qx+A=p7sSR3_AVFraiTde%dV7{abKkaVl{tAf^Ofp2!lnhy;PtIz8!rW&|kYiGHbzO@WT!{G$B<0`<pOeOg96xE)lTx&27cEv^562E-PuYMA=)j<kr36l+7P`QOm76uCJ#z`*6@&3v0HxD~1WEfPR0y6eN+NhAAX*<GrI9S;%f2rM5s0b_(k<6xgri2k>9SLlf<<Q6MY0k#u`9jT<Hn{FLF&LBZIk^yk-REm589EjM>oxR?|#WgC40~+D|>VxF?)3NP|-Qm8jDKl{x`j;a%dyCAUWK$#-w$Kvr|+XtMiy$P;@J7K0Eq(P$#eK8s=UDA!1saN#C}nYIplYtB&^#JJBTf&i9tJOe!|-UB#7@x`&kmXcTXz)G3NAQ^e@ifg53b9Yv4dBOq+tF+*b>d6TRId21U6&SwAm86yVnz{*nN#tP`Fvy8AY8eRN#&yGL>W?Z5Ir?skQZYDTb2A=Er0J{{)9}Y;P3G%ZFv=FzS@x7Mns!xVvRxURL;`MA;)t?Aq*|ymb4JU#*p{}6IhvekGXhv{K?H>P{drbXn5-bGC-`igIF_<y)Y{H5VoHXsOH`X}=r~G+&8)Ex$T4?6f4R`l<a#k*(ySShhv^2>ktvbNzYm&-L+$oy2QV_Abs>y5)q*W?jJ`Yf`!G%yg^_rAcMV>yvUx-LNiU2Nygg)QH;}IuVP;%MuaLg9#2yDzUSXAwU?TUcg%))El|6hy+I2p7n`VxwfGkS>h1PcH}SJ_=QVR5^2dvjP$a<4sg0t(y>t^NQe5kk=h)MFJy{lK}za*nD{0LmLkj?^HzwPcn)_2GvBojKe;$u%LuSp#w9OJmU%;%xDVOdDV>2(EG3ge@3ATbFasq}|9T_&Ou}Ryp&QZKN*-4>z@nIAnojgbZe{p5gjR5;|J-%Sq&oHsV^O`O;Dx#n_+NQRfWfP54h`&SQe*pWp*|(hHcFJLiy@WU_6p(Q2K(d4Tn6pZiKPtF}O#4h(~}_qrP!OwMvva3YsF$XI;0Kofd!@gR`UqM`A*t3Lyvy@s2>7_mFSNv`F(0}g)!|L+I)>k`Q=HhApy>JTG6*D*~5;5!k4hAaT#&8dsa^>Q5Xj;22^2NyWMaiM4hs`MJ^Pryx%WtXTE7zmUVik%GcWGUd>;BA1Z@u&=*R@CsHp#G$Y^fz0d<PDu(K1*?4jku{<tUqV0Ea}a-ig$Vf<?)v`cLi#`PteUE<A7`2**_I7ZLB@xVJ38joDc&61VJY$1DhOJnz&CH0;4{HiuL-b3&l(SDw0S`Fd;XoF|l2FABz&Qk3*DQ)l@m3YBQR!D8)HR@z{u&GA?S#pJpH<IU!;S<*Jat_NpA`eGq3w{wg|n;u@vfNxg$734;hQNm)o$TI8*gb%^qe9`s@;!ze`mp@N99fye{x*=Ed5I<QQXC~}r7MtxS;-2e=DS(XK(c!d!91TN|Z!eu=J?7$`&VUCoxe;|hv!nI2O`=EvNj%eb;b3HkvAmGemrzR?NYEq^--3I#D)1HdpW4I3u?Aj@0Jg1~LE<vJDdHDe5Sy!-I7geq)JuA@vF=&XqSl5{XsAE(WMsQ6f$~qVz?VC=YN7R$KM)%S-%5vp05Ed-rd~a2WXrkggFeprxuD@VUunzxp(gU7fH;(AhaCp;Z%ryM4YaO5-#d(Y!%3Z%o>4!smwM@c?cL{$+*r*`7JbQAzWS>;x{coy=$bAF~m!7(Sha|;wyoVI7h#f@SBjcU3TFX1-Lc$syW6{8HJwSOW@86<RkK2%*Zli94A26rfXvXI%^QWW}r9QV7De*?%>3ay~5L>8qFDycda7yS3eT<jq8#(I*Vsy*U$FwZIsVaG<`@ejEx}+VzJ=_lgUJ20~qREKJ0eaHCT$B=NreOa0rbZy62ArwFPrNSB*W(HepHo6w+>&qgXxYasZjX2#S7#Tjnsv#T|F*dEZ!f#qthXymdb+&oQjPAbe$(r}ez>p=<2v2pMI*HC*|a^c=Qyg|Crp*{Cp^x0N7jf75I`HhkSo=Wfp8#7iqh~3Dv%y-g<GZ96+8sKaXRS$22jV#%SFve{pNrDDJC<79AKp*p-i&8t7v4Sdsf7(R97%IM}3XlTX3&r(mO>ce|8gKq&gyU{Q#-Si`W(@IZP)o{`&Celv2ytQ${mIJ6G_@8MUCqx{aUj$o`f1a6^Zg+MR$PmaI^)-sQ^{M_l7ges@pJSzB7RsUj%Gm{^ga>;dyMj)9){ZI)yKF+4LCeg5GT^AJBA1SWtDWmx8`x#)ugmv!*o8<211>vCfJpmYCi4d2GmZMLeV+Jo9bgos*fQ{@+%s+jTAN<hgIQU2w!FP)7Djna{rB0%6H)KU=#CopLhD75rX>b?zc$Kcct@=qnVg9AAr{C?=WfGwV>Y6)qnAgmTd3ps?4p#_aSy{3vFFeyWTY&FL>W?r-}ersj4gat4X$raMk5h^y{6YMU~)q$DYXQ|mw!3!5^ow<#^cOo|Hd@X4~(6byqY`Z*U(I0CaB<B&Q{NE@<*s8U>P>EdY!0^-oO~k$z63XQ}1wlh_QT-HDq3UECJQA$DbczC-#U8ZBR^@@>avj%tQuu;A_EZ6xA|9Q1Ppe8zyWPL5&JoSSs!V7lY@r%>@}@Fh4g!tmx-vrD3$lL3VXUMG+E7tA^fFy#lks0Bq$RM18=`780@^?9LbP~GICP{n2IAJ`c$lJvUVF4I>eKrA<SPOMur<uPmbDD25M#|Vy4C6+hLvY2MDo7nH8u|^a)_5+#>`1!aU3C-j&{GwrQsg-0T+)?T8uCqsC%i3YaZW@0|Jk0=qeW+h(3%snHb!Fz^jKcjZrH_S8f^Entv)9f=ZE%(aV@FyH%Ft5?fpVu22V0X;Lp3okc=fN>JY<MRGI)JCT{a4}{T$^l6F`BnG9{et?vU3!UnYpcq8fXgM(coHYqR{04TFC(4~-oisr<QEC7qLCoae2_C63v-{3H^S36~o^3xh!hEJ#yMR5^H|LtG+Bdn5qe(x0rFM-isS{LQ62LuqG&4sdyWD7fZ2*LtjJ%JuxQZxq(D16`|24v7q730VdI5Nr!1Pn7c!w``<Db+R*|ba-inDNz0r0HsD{u_)zV<IfG69e@DBRYa+xan{s(z|_3TR;4aP39RH1(?6T%xs^rs0V<gLl>`LGwmFGlv>&5CUHnM8o+yoeZG`jR>PCjsY`xf3;|Wo7uxB$Y6<@JcMM!Cb4Ox-II%`S-J{l+tJ_QN}y&pT$4yglg<{0V9aJfa9uH>1&DR<Y7wp?lFwJ5MTeCojzK)sPYj@a+-s=;5`yo?-l_Ud(7XWm|0q=!XY-x9m@l0;H(iI$x2}~(WCw6RQ#cj?k=&guA_OlzCkAi}Fd5f@!!OfP8T-6&LfNe{=df(#1jGpT_I-MOq(8XtVY9*)2}S9ELYRT%!mU74^kMBaB!y{RS{k+r4ZWBE>-50i6)pN$o6Zdud5rr$RY(V^A@-I0-^$vh2XA*trx`>yU;8K4VAO1#;9*82IkloZ2{^u*P=G)5V!fQ49cga$w+uHgnmlU1Ye2xj9sFUxB=!@R#~OC=;I`#Oizf;X4ezn-6e%iDIk&J$Nve8z%-TBu%#t;yLQ~$2D~Q4vhKdeep$_6aB`mrSRo?2V3Hl)SEA%EpH<Ft#__6e`E||(;RF|_nnQ~lhk*dk1VQx+W_GqRTasIodbnL@ZLWh76e~1qqyV4fM^TghxWBrRHMBo))U1!(?s7bJy1_Hz`X&>PW$RLuVES3qWrHN5XKz67cF;{7HSWIstsyc&>IY~wuCLzjdK{t`eS{!>%UVnT>9;;+y^;l(Mlrv&Yz8O+I?SyQ9z{;sV)+{nTXEuXWVtG3?7Q}KA22*%=G*LK03P2VnYRem6(CNw)SnyCVNJ1R4SjDHn{~%Q1mV4TrLLxv;43hYf&lyMPXU#<v6c*J;{yTYFb*QJ(d)%nY)cT*7VCElLrLQ46NqW;bLPwDPm<w^eUT|hclg^-8av3SW&lJFPqrmy2hgU3vfQPulQvru|OVEm)xV6$nwBMIu)jLQ4^qB(LDX;9dOwY8?)k?P;L=Ca;)j2W+8J$@lZ}^yfy|$9@l^Q|Px|_QgEg~5}oi4qn@XvsY?^gJ#=om`UBdiA#HppF-?o?b1IWT)&uO1W>+;NcT1EIW4!L*4hNra_PiazfCmkl8S`Tgw!;pwG!#n^8i$i^4UFO+F{Bda)YKm3Ksxo7LOv)T0iDP<<Dh0)`(vJR_L(s_Y#zr+~-Q(!Ms!muYz^TsQkFvTG&Ud!OQe0)N7AWlhk!s6N^=EkPHV4ua2bs4wycVDJDO;cW%Fct~66_{PQ!H`$p!@v>jXHylSrH+DUlnUag0)|XWVm|5t+0KZDBfjM}{#uDe05o5c@cIH&6>7Hq{82*T9Mzn|o#J4%l84)K5E;hP;3y20`aGWztuOG!*2j9H(*zA+3Zy8Sf&S~C))hZn!A&@wmUHwga!^l++i51RdbCGl%AR3{4kiHLiNk|}P0Ss+5iSfxMP`E?W1)}$3RHUT5eK>g1H?t_*ZmjpkI`Jnc+D3y!$43ULAyv1JWYQ5QGVM6iCg!)d{o<htJxHS#Y7FX{tYyrpe&4e2nGfM(fO9<>sgFvmvOflFNABN@|O{mUq~t4;gU#jJMm1dv6^V*>A<PQU{M`|*g7)oHc-nk)MS{5L`|z>ucJ}Y=}C$E_7CU5`T_`9WvCpFivxbHgT_Zz1MAga7TgR?&{2BmE;xpPZq%Rb{92)Y7)#A{kxhBKv&WGdD*K+5&&!YzkJ16Pyxn5Qq;VG_<7(JXE>?B=^-Iwi{E`kHj~k6=c1Xyujn)IWv>f%bg9pxad1?ojW8-K6!Qxa_**o>zhu@L{MW6kR1DY@GP}%q2H0oyx>|MWOTvKYcUVuEpA8!>nsB;08ob1nHwhNsD*xSG!iu%xgN2qGkVQy<4rrQ7y8asmf#oh}p4AaWm)}qC}^J_InXPhew*`1}TJV@Gq$$+wT-a38DFMZc|L^FhN&<do{Ub2%r5!U^x?GjFUKY9a@t2PLf8epMLWgLO>H>pM-WJe|Sq0RL+eq<{a(9diOE@#mx6(7bbIZ@6d&LwIEvHvX{v9lZg1bxr+6#7V~fevzF;U&mi_O>$El5|^ZpPY*=3~&iaUax<%Ga7rMD0(C6OBWXiy<gq>3>Y}eGAO}-4Ua!Gpj%_~fqFJ{g>{PJ|AdnoLFeNJ)a-l6%5Lr>@agn&Ul6%r<&JqzqWk@@37g_74%^#Rh*Us7iwm*)ay8>RTp-Kv&mRg8gpB&sF?7ddi^7L;<3hNCDXiTuI9^;fmc67Fti4==tsyo<n&rK)N2-H?+MG_;9lq;tf;^=9ednIBOio?KtKQ;yQ1Tfu+f&^U-1()33$xOm#<F|;vTy)3qtQLgrp<$c;(aP_3H}f82%1ALSliP}k47B1J_`%$Ye@~dO5!c5#_~Umd;%XQfAiG(od>ph%mOfPcpkr=RlC+H8a)azA^;KPfAjsq8w<Q9r~yR(eH+6h2_J^<EG7SYEz)7#xp(ZHKXsYtnbc!EG&#6P=|aQUY8MhV1gEv63q#H^iX*zQ%m54q`@E2%7Hl{Yt+0HMq2D@^Ug0zt0HHb&6tE*3No#Cst?0u~$Rmc3VS#1Jw9+4D7;zUr8#dcnu=o8?2ryc#TXm2;_f+|xVEot!*KaxO9mv1hs7?)YS*SJMhUx5H2@1p0OYa^-X7<EqA{-^yV1V)F-s{`29Y~3PmjlRUv{lO(no$Kn-)fdU9=H5cdl!b+rbnA*uGcKYq0FYj25yig0jN~Asi70D*Z_T7p#KqEf%J<@zgoPZ`AST=gPZ|mN&z-6mNY<fbHm8aZtPydlLiThR8;#+RAl*gJ=8?BY^?|T!lBIsYkV77*<0KyEgK7>OjQK1#sq}`hX9EHTn(+zh|l~fd`+A%S2q04_kyGi=yom#REqGc+c+cposWLuAEhkK_K<!d!g@v|IWzh{6g5Z9P+)H6`(EUKI!U>GG>#I;O&-r$`uqD!KTwcJNN`iWU{|oti=XrVT~$}}nftT$4LR5b)k!rby{tD1UV@lhS@EK!Z~FVYze%>I1DAy{z6o>wpEO)Tbd^b;0_rLCk)qrioJ8qUSmq9DGi?Sw2;dj{75&C&%Cd}h9M`qXuH2M;3b{^A8Ue-YdNwEf+w;*)Kf2e64&j>TKTm3%+%^rMMCD~<<jMb$7nmkENDj&lG<u@#p>^dB7J^*oAjW@Mhsd!jd^@eVvcJ#!B&8V#p@(wA*>VgarCU>tLSBVFdaI&2rRc+ObeHb-b1Hcl9)$K`bg_z6oK_Si!^P)$+_!ZHz-JWkP$E$_`|%?8bP>5Osy3(9Cg=nUUcV=)Wg%(#+1hus%H`<p4ehj>(ylgtR|E{Ra<#!XpHS*QH;rXw3)^^X+l5EYa%Tpcj1E;9mSu4B4cS)<gD=N0)?8RM^6pk)dFzWUkEyvT3zMyZjJdGp=vN30V=QoGFrCt0Z-WGxk=^-|W2f4?7Kg7e^b8(o(Sr>6((vS0>cVXGlwIJ<udNfK!&Zf>y~b*R8ebs_s|bzOWdlTUw4VmV!aIPEY*HKKY)9vyR*smuvvR17n?83nOLCNr1CHOUbldg{0CO+^95h544+`YrXgr!E@tl3ga7rAgfvNbEJfWCus?=U&l_e%jmrsPHaa9(pjb?&25WZ~_8+qur#MUeeK<PrP;AUWANT4v6J%<ghsU9}^4L%MYObTW*O`r6~gF>cp`Ur|RbVMSOPb?w;HYx)UrSD`w3&@@lI+^W(bq*lCYeq(_%DPdh=-5xr#}x$|?TlztPue*q|G*Z3O)f1&B&wglP6LDv5K7JG@i67q_y34W@7$>Bhm6fcZZK6XL#Ih%_pBfS+MCg|RFyhJZi*h($yM`$YYB1IGJ3JVD7|Dj(e)(hqp_66*I_CI^PcssVgH`Qgr&8L@R|U|Jl7*rSzkeIG>c6jF(y-Lt=`{>YCjB)79uIrEG61LYdPEw5rR#4v9u@ljqWfzvHk02__l}bSvD7mNj`D>YH@@sxI)=mp^QDP+?>39<DrW?0Kvdf>}`sS%|#*bguIJnR&d-v951^}oNEsLavUHLUSHWj-K3=E<k4+sk?2XtAXr5DWD3bGsz`*@7~Kt@e0x@EpL8xa-jS&=VQG@EE#}MGE*2_@WC|^<oT2xRxkHXRyk_a)96gDisaGP*Y%SJLD=^60ojngq!ziEx!%dC_a!kCq?lxWy%K11A*8_AX)tcIhi-lnR;oO}^+n)YjcTVh=s%Ne62c`XY`j39mw4!i$cx4O>ud@&+vsYkfM@(`b7;?$(>2`7aW(rNKJA>wFld=PZqCZ)lTUYzQH5}iDM9wP)v+ObecBCAdwk(BEAECiAkgaDty;m}VfK)c4S9JaXp{<zjDxuQs#_(-ktlLX!KoVjr^LJ4P12mm^b&Kx==y*uH7{om3z8w58_Wp^`az?j((fwE<C0(=XHxRay{{gc@i|H2wWR$FMe_S&$O_EvKOjrE^75EOLFA@<A;Ix^$sBnp;KI8rI{QTNB0m>46jlyS_$ha76XUI5K2a9(Z6>DK<%o4IGf=mbWVq3i;|0~$jKpJchJKHGt3kGk8d5v*RhXSNrA)wI35rRhnR|$$IthE3c5|`@8iZeT2KK2N`ECfk63>pBi?gJfzQlk<M{<B^9X4r^x;RCwcjy&;YNrCX?Z!|0dui|nq*)QWw40IcJnflqMy7hbrK9MmTq7TucKAA$LON{xBO$$@y7%V^)B4Zp(4WQN3h-S=ZicyFYm82g{Q5t#vzsuPA8VgLK(iqQ#S!ueuo-C~P?M0xJuum;@_jwc?r*zYmRUx1bEanBxQC|*B)nP*(7myxCfcvhY=bVH#l(03{ofCYW&%f9}Fx!r+^VCiY3!QOCJBpt_%7a1qd+X>1fn)dbQAY%zTE|Ot2e|8Pu*ZN_-~XAKW2GqpBwDOj?W_BY(rw-H)!p)wD>RqG6>+R{krq*C0{*v0BcLvebsW)}^3wFR(BKAf5$sErl9=wg^cerEY4P{r!m#IZM8MLZ5sQ%nS#U&)c)~i501pNo&Kd=7PLy<|@WFQB_>3ER;1g&M$iAZnyy2WT(jUlvFs*^yCysI&rgz)#O>v~g=K~L=@;n3yxhY`;Nb^C~)5>A#5H1gy4A^h*i9yk5#oM8IdTi&8NH<}*>iC+f4ksmvmr5$Kk$yLiG=|bP-0V;BEan%<lghkN=5_~fy$zp9pD|88($TIi8hRfOEObdY$~)Msr1aPk@)Gt@1R#bfH~VQPrzX_tA%1wolE-oZHi5y7E|mK@o9&A9+3QXUkMO>`alGKcjC1$3#_Kj_iI^xj`fdJ8<di|<2r;k;Ns>M|935nmN%=1arD57U^8Em%)?a8U7{i;RzsH`lGs783)}^HZ$MNhg2leCh^VFHH@c~QwG7FlvSfb46$ef*9Mq<aPYqWGdOO`-*UDd}F#5WbE2at9IV9`_KYaC*m^YK)yT^=~R*)wU?LEY~FSh2&(Id!hemcSA}AJgDgME$4M8-&a$QLY-?Y{q2h8|rhT+Cbg)bI!8C^g<V5pPB>l(uPmX&W#7*#_Wv3+c=8kXqYGXWs<|$CPnx|*n@69>4Y5j{0qgkL649;J3uqsAiKx`vT$etfWOAPzWk;6%3XtN8GfJeXz;2YaHQQ!t!)}6U?*1%)BfM+Zu6J(R)Lujpd$-G#cohm1<2^=kcnKTgdR2f2}y)1c&&X*#xV1JWlR^)SwBMtg|=}|{F@@q9Fpc^enOC)H0>2aWuguYaekU2v-LKW6OB8mC%5>$ueYyc_9y~*xi>gziL{7G-bSSOU=r8>`wh;-I=35@2M&3sP-cTSzl*sz)3Oc9r-w91PHbIy9t{+E@w~R<NcrKMklmxmJ~(x^OGfw1STrG-Oyy5n;61@bTdi~bNb=kcA#`B@p_UQOOxQ}m2%m+7cp$LT@o$%ItqOeVW$zDq2wha!BE>Ohlzm9mh5V%XGX9$SFu-iXfr252B!H=W!MY2tp|zFG7Fhs!+x(eEAg`&tiZf7nn@Rr;QCn;2u#Ft6A1DPc`blP>j;J3DYHuH3o-bE9ON;H!Cg;j|nhO;OG1$k5E()%`o%|pi8nldBy0dtVAByw1O2Dcpwcc!yHl7`>ny(DotI5nW*^ruK%xLDd;J(g!$gZXEHQ2j@miM6pD&dP~Ut)^ak`_MDY)Ju*DrQ7b2&bHk?wIaK?d{sQIL(qYBDS1JP{^#iHLGfji%v>Fh3LgOY&h`MOP3<nQOh&ynttXj$i1Wjz5ZkBnWqQ{)$?F~ygZs3FVd6qHaVrH-VIXlhYXQ-AbajL(dqn)fJ<n#3fep)X1@K}=Z#u{tt4F31Y@K})%E63P@fWYpAsJ12(7SJmE1jb3!x`B4W)frJq$oR?WG5jDDdyi9IWRD#YhNrCW0rib+nfd|1wezYENN&XPJkuwxAZI9*wFn;$RFA8d02SYaFOW3=<QSKWXh-iolptku%9-P*SXtluGL?!Yc#s;#dXi9U>LmWhAJth-PSIL=v#8AOHCfP3?OSc6)K${-L8z<LA^!0yZ=FeS(a%J9enr?-kcGWqB{!v1R2r-BD+@#UH|PO?2Z3-<XCgae4VQn3lb6T#KpxCo6+2HjAc;AMrYW6kEg&_!-GWv80wb_l0PuWRW<4!D;@48=|@v839*XfN5N)QBFwbJIte#D_R0KKTcNcRD(B$M;O^OTMW`I&oNHi7<<q|F-9yuvLCSJHR-@zbv(hTeQOf57od;V@(bj~Cf2mR;HUjS7hR}Vg-WlndR>}fl25h)(Ml(l*d~v3`{Y<`>WFJjh>5GTs<s0W5dCDk>80;z>LYu&h%ATyB+@~RFk@S~HQR>u#^};(^aI!$Y`ktlzS8x~F~iSx^U4hwdr5a4Aj*lS3CL-2{%iA!hQb{o;Kq?zBw|%bDF&;i$;SbIYl{A$pJJ+sem_MVZPE3M>S&1^lHZO@qsw=K5K{8@6K<B$v@P(jvzjr<<dp0q-yn3!?EVbBZUxy?*!9)%|NWEb(CwUw(4o!lWhaqSI0Dr?G35^9TbF#GC!sejlJ|#l7x5U>5cTEG>eO<7KDgYON8?bL8fq}}Fq!HTGog<jR@hE;C)~h&;LCd&m_{!ccb;7N#GxdL<3gnRMse^d(T#To-8u_Lao26|ELxqJL{gDx@Rzf%LLvuY&h#wKpi|xnJS}t^{|OX<&FAPL(L@}EB5qC1l|d_yfY&)Qyj1;<v*cbkh}m<9H;U0l1dCk`5v@ckhp6v4Nhd1g#X|jTct3~cbxVV0$Q091b%3Y~EMoaKEEZuN1rd+hHc@~CeC1;z1NWRkA);pmvcOqAR0s@6E42$v)cX}-w#gu@E-!(IIFK(Cam50C6_l21*NLdw{F+)_iH*pCCVo<4*@%3gcN5BO7J~NV%W$b4iqYuU=3a>zAtX;eY6Xb7I5Xckmo%qhZI6KMWW93Mk%BA~NiDAYO6n^@3{`fIqEy?W<1h%R`fA(G|4+S^dnCkwVpV_3Dbd+Q#LZdVRbYRC*Ihf_xsulQYcIv524pGAg2+*)^5$_KdE<vimaQ{AzaYA)$>BTgoYha|hi=oE5rnQ0Od1J1noJOUIp(253C!CZQoUq+K>3@e53I0*6<2gsAy#xe3rP&(z}pNbH)s0vsydJ_&-B^TN;<{Su>g>XXf#5?*rTSKk?s~BKuW;y9^H7wNJ6$aM%?f%ojTM35Qql>85fVGD3HG`K9JyU+rA!gzyFdFEX~#+8;q4+X5HZITqUcf{9+Z;R>C)`RzKmQOr>kIj1IrI2MDy-MSNGWEBGk%7mXkY`y`)2$0_LmOw`ssC3q&|Q>OtHQG#R=fdT%`3RKOfpVWo8RU%|mw4W;Kf-n(#W|#8?2>qU($8tc+khYd~K5(xV^!QJO^%Kz(NoN*jVk|b~kM;~s28-oNrVR`v+5%EBpj1hs&Th8cHpB=i{1yin{wHX~Ux#5b!}IYFjH8zifeQ{GBfI+$&g-kJ!2{;48$3cxLE0i9c5D!qu<12Tbi*ZxhOiuk@bnZ|wp@EDScL?yN@*~Z1N$fqVvtNO$783&eGm3SPPi^E2<?dw?!9S9yfm<o@D8vsoZZ9lO{u;FqioF@6l=PfIaC~+>jcJ*fx@hn#GS!U*DL0h@t}4at71esWJF{@PdPFY+iZ8~#1VG+ThmKT+b-q(9$-m!P=_7tpGC<IG3xLR+z%ydl~0X~fvFoECr=_s#`DPu$PzTynb5Ba@CUtd^~xVG&-LChW$iXxS_3hoOZslykO>J-G9b!k>li)J%RTIbQH1@$#w#$<52Hgw$o=!kCC@FA@&pDaCf$56(%&Y{A%rq>0xAr^>rnX4f1JKFhG_TCB6L$4=7{b{Oq3_ro~P{}&e=?B-pMwQByoxI@i%6=QuZ(fj4?VW-j6`j&5`xb32`sHzaR#~mph<{0^MEsAcZr+SS%ulWEJYG>fH}gwlH006JZ_^D6DIMQ6wS3u*+<+g?c8#ovk_m`26+xAV?K%V-Vgf#7i?N>y|iSTYE^Mny4!8`h?gaLc&Igj}YAr#z%EvEqQ>v!Gh)Fe8NdH^SP=Y<W17PPxddVV%OczDigtzt6+*|?HnhKGH?jJS*Q@ZY{&s;ZF`BiTbkR*y$R-V{cb`iwo^P9?#&zwhuhPO_d9FIL;&kbBPT=%3MA1>DOc8kQ$meL5?R>5b0|j0@DYQl)QlATWk^aHQzPX!A}!ejo(sf{s}gJoD$4)F_G38-Me?C@>{y3-JOyNVUk?PU<#qN-C%*|&9UR?GEEB<cE_SHFgPw509-T{6z%%=GEy6=u@So(o7MZy%y5-zZIlN&z@%kDef@by&<e2&zN;>WZ<aqUg|4GGNZ~PTL|4F_%_9ryb@)G_-1U*2UGu83nOjgmM=&{2+ta@B55ac6{v6&Zn<9bifi`OKX;z#S2(66bQa85@g7R7ey84vOb3kYWv5Zp(Il-y^XMz(sEfLL!Qq>cJ9%f!;-4jdr>2R>0=Sb#9JO7L9zu~cX~08C`H68fwaV>~J8%v=mjM<~XU^L$otGBC1+@8cgwUPiKe+;eQmaV-Noizj`zi^!FY9O)FO{40L*J^x2iw`0?Tk8~of)O$wyFyzruK6#~84T#z<X81{iV#x-<b_w8TB&tAuQhx3iMjJnSu6Qr`=jRC$zc?z&*8&TQck4jO4taT3{N&&LOCL_;V=buBoubB3kk3?gciu|n`C7uQ1AQwHv2jfzLn1ky6<`#KRoBII^I+@%y|7LMe8f^UP9kVWvxSIjB@PtobXrgjHkQzu-ppa>{9?}3VH~%g=>dY?6VT{aK4XA~BZ#|?1Rv|uuB982C4e0?)qIYe)y|X2$cIGNUb^xjD<q<*bYtDC5aBb5e#@WBjleq^yJ6zF1{qdikg1qN)-MQSH)7nMU3I0RKEgeK%4Bbv31~8-QLqW~P%T~2<O}~9yc-WbQ22Q$S^z|k(HU8t>O_um=(6r}`xf#?0O4<ZHnOi@iJp)H<jNfKD9l^sso6m(<)Ml4MmX{&jz`SNqN`!w6@kP(Wwln;&jgoHt)fsc535^H7Y8D~g8KF+C?prDj@{5F(Ov78@`nF>VVc>XV*n=29Ik3>z+$~!%%*tOizOP&ZfY_c-mtM{%-M{`5m;i2S`8w(zG@spk?W7<OBeI%%;Fl82#UoA7&L0dhau|HmaOWLT$<1)z@@h2A{F3rZMHuGKb5JCc8duRA6w@A&1jy}g}t9q-w`@Wz{w=qiK?Mjg#VZABBh2(r#SmLd3cp>^m^#?nU@86f|sD1uX>WKrbrY)Kr{hzNdpqClBRKAt{5vN5(@}{e%kew_Q(fuBOo1O;-KAIet!+?Ou7G){2M@_KvXO!-rf9Rd|R>s$nl5?w?hQ@iTu0OnO-|@BABMHy7?V+F24p2fiXQ7125D|#H<N`a+L1~Q8d5}Sei#83rD|B?assIxqr@E+;Qvs!QGX1B7r+&4x#}MF-udNF23L>E_eobydHQgPQpDKZBP>fDGQmMhgq)H$|p)B40n)heGgH4*mI8SxtM7bB4<_(VEX6t*gvE$=%{}%==+>Vm;iVg_q_mFgU{|oL1`ovd?E08HUPW%b&1i-1h>d{QX+Ot-EEcXypRDxMmEZ9N3WSpvX*8FhssZ8jykbA&ie+jlPb?J8U#w`;{jDwcBCwNcXA4mwOHYHg6rOhJC~)jh9q;W=cQ2+=}XyTV3e)2L}>kH(T?e%Oduzd*C;_KbZ9QBJ2FvwpgWo!ZKZ@38<4J2I@xr}<VPhg2f^-iG&KU9nemPZ-7q-Mjc~mWk&{wM$aaY=CQ*kfA?x%Y-9Q^!5Eo!++o_X`eXOfrI*i#co{AecH{Y;nU1SToqa3C&mwRPH^Ed(dfTj8`^Ms%eotxn5<UU^0b1uQGHf0*qAmfNlZ<liLy?AbSf?Zzpeq)|zJ5EL3)uF5Rb$uHfHLrUj6{4RD{|jZD?^6@B{TGY~xb1_Xu#%$vdc4l>fIAbwVgvdyj5?-=nUos@j*`Sw8Sc8I@tU~Y3v#K%kIqTBQ)2q3DBLSo%se6+@BLRj!kRtgDA%ig9Vp=J*BYD9vR&*<|51a>mfU?k)a<}WK>?>R09>p~9<9bff-RHmi(Hbodix}AbSeIZyvE~vmJKw|PbZ8|NcejsPV%I=Qqor!at<6v`*RXm8gTG)vk;ZVk0xr2lV~vOWC5K%I50R|L-OJ!BW{V<p#C8><J`Gl*M(XC0{@`y5_&6_9(v2zdeS&5oI7IiyY&B6xzH#C$33vt*Pm7gcvkw*7$~a)`18yUt61zvY)WT3C_Fn)4Us0HF>9oesm6?W4xtn3#b_(v`Syrn7jpUs@32J@$~$i<aAoCAFkeqEML3S^Ad?O^5=Oqv_UnPFFRW;3<NvJ6)H}+DHNy>YQB`6NB${KQJl8ydt+p5+fuT}#%)ob$NYucI%THaj8~4LB@)tn=rCk*Z5d#QgLovi_t{OLOAi_|u5iGTdYjK06_+yRB#f3csqu!Gp+H!7nN`}h!t;l2*)q_0l(B(<oQ)GDMEj!R^;o&Ll&>?Ym?F<5^j5&d|tOEqAVGbYvhXKr^if<Kt@(N@Mc~@c+nx~}M0+vm~d*bAi-A@Kb{jPT<`QL~pg5}%v0AZF3R@#u&bJ#gQV*lyPT0&0GsWB@6jLQAe3eEo-vfL#r1q3tqN10W8oaIJ_X&qouO%#`&=;q_%erOyj@{IPrDR5<bq(w29XTzo3YLyw&*Gi93yMx3KX=gxSRA}U!I~)?L6vOAyf(ZS`tdfQS$a|+@;+PmlDb4FoeJqx8v$dMi+}+eMvR3pU$yIX?UcoeLLO{^g^Z@z5106^px+4Taw}~lWMo({5kn8$)v8;E{&IFIw@;aa!-!Ui4HM)WuEq#0u$m|%JV@!r@4Kc@(ova(`33CV!=cKcI<057679EF@N<_D{vHqrp^N>2F+De&hSTaOps-q>)s@o;2*8zlT6OpnRu5z@F=ChN!tTV=lb%Q>)3Piub&D8c{RzPl{spj=lcx_MKt?w!8oqSMnU0on}8k|vc(Mk^{C>7i1h)cqkIwa8k0prBe^J9`2_)y2y{9kaxHgnfH5nYkHu0lC;<^sCq=Sz`_yMMA17`SOTE+GP$o`)IqOeGM;-xv-UAa&4VGyZr$QjIm-vXUiQ?EW|1Q6~zwElJ73^m*=a?_*^h&lltbK^?1?sYwM-=(P`ac^snlmr9DwIC=$&+sB4|8~KRR(eox|KisQuA6*>g>OD&R%2GcSQGjb=ZQ0+**CYAX!eG5ignYGONyO?!@3s|5w^7rGaUkv$bF%3Rn&w}nU2^Q)#Bw$()CZ~%gyl9itndIA31J1zbRq{9Z5(QCVwyqpN^2!xY+R){{n|`>${XeC@XZjyVthU3t}{a!gx&XN+6PjmN|H;=6+p~V=ODck>;8HN&MTWKKi#XL<{1nGlOtSXSLo)63RbNl>*1?r9ta2z**oA=Z3TMdNP7p&1@pJ0aac%_L;CTObYQzk*uR-dr1rnzW>Es`*1z>5uo;Z)J|7y$9w47GP$37Y?H&biVn!h_go}j&?{kZ|XU4rs7FgNLYvSNb2X~rUDRe$A*p!7R!m?8O2lW#~C_cY{M8~#?R#9?XMDQp*7c4W(7nC=bf{u3#NHa`G7`-&Rt=6Bt<UA_Gc8B{cU}A#zEpx5O)D(vWK;~UsyqI!L8zuuFb8sk~2w_U{JeTA%AL;x;6*hm>w*uXyi~^z`eWl<D61|XLEp966B<cu~#CNE0Xd^1Pgy-j#1?c9PSe<sqLC0{G$&i^UZL}a%Co2s1=8L7_(alk_j)z2uag50b8+yV;g>(MLiV8@9brwMhgx@t76ob}rMSF2{$%Jqv@;%~KZARz?4k#{xtq)BgwP?Bh+3&Itl+Ui@&rN&jm-Rw;)k>XV1`kO-6Ai&Vn-s#O+lmU28l`$WkecGQ=6`_8dxx{yx~)JSwCzRO{A*F_Td6&>`?>J3LI7~2EM&g~DZ~lb2b>8&e!{5?Y5w+0;l`6}Kh!{`;{b_*X#u=C<S=GB{7O!TcQy0q^;WSP0C+$)#_SMbkL=rj@cLaxI$U2fAlG{}06wUZ@ou5o5HeWCv4xE5+S}Yzf{&Y?l#|w|N+9r<7bX<qK;AGuK<n+|q^^CYQltWwCpiT}X9Pn`>y|fhGssQy(45woL16vCj^GJB?^iv<n18?;S(}adXOhd|(O~ZyMkr{bjtsoMlu+)eUBFU!DLNDXwz@`=QQ!jv%J(Gd>yhMI|3s9a1XExpV{~>sh@@(egn&SM{Q@zF5G|snPZy4CErVcY=s?XFQO#m-G+>9FOiqp$`ZEFz7J^Smq|m?iRU%^@VhZ!V@FXN!pp8m2pD{jQZy%+}Gct264>$vvaSZ7c_7P;|9U$S_|It6ixVw~q`5+sc#iT|(;DkE|SVW(2hgycf5_R1IRxg6xC1b@oJ<s=~VBTu1f8c`)C#@lY4Gj<y@((f?bVLf1Yk&6S>x;$<P%n-)UKK&yR{;X{yu@2UmHN-Z#gi$3V_s7D*M<h%U(&Gc@K>GkaRs=IFoM3vNQO<Tnd?Oqu)Xv(vca;hmsJF|cb2e}>N9Za1A+@g>xpR7A{^;<3ZRCnl#4awU~?G|t@J;URHvYe{HiH)tD4bIOdC+%7SicSyDu<4h7jvx2$ydf4|c6inVFFQ(q9bK)rnVnI`QPJ59{#I&c<v`Am`)tDZrY8-n?Rh%%gn+0)l}|fI87D+IZ@pm;%PJ!9r|-|FLEGbmnepyJyVQm4>QB{iT~MyWW$~fujx9s&7w7jDXo=jRTClh5)Ch3>Z6OJ;5y%dNlwQciDkYC1@sN_M6O3H|daNMnRXw89p7n$p=Egw}GFXU5$Yp6Fu!Da?y^L35#{Zv<H+IyAxQ<^$aY&T#RT+<X>V`3<Fk5v>J#bOoUFO>&|MDok<#9&e-RW!vd$B#s^S?`dnZq0~5t4+rtZzxIKdyv;dq@C<#=Z7{xL}j~6UKEYVWP>=`*P4Q5x16aYG$i^_bsUI}*3A3Shr7t=R&{8S4&@2sypUu;^wZ-0-$gEZx)vZ(kG{D6o%1gRpP{f`$2_gdoXbIItN#=q^ko2jaTzeC&=ows=0eHKbZQcrlmRrm&#T%$Rx2p_|YN)g`aCpj!&`XXI$j+82uTfB>pN_1lbfw*hCSYc&a;QWUC_dz$Fxd!fA%li9^K)B9Mx6)Dfe5FPvY6XgBJ0J}pXIyWxs3~%V{#<*2+G<|;XTYzge1+6C%iVE2@N!Uy#kuIJsgDBB`c#pLWJP~>HdvZPRk?1g+a@DD*~TeE#ou6ip1u|!wC81@V<Un-pum771LEx4D?K1F2zoG((f-wW&SDHPgYo`QswK^22Va+dY(HaVlsm$}K}A;Tez5y}u9*cC=L|{;w)1y$E5mAruavEtO}}a{Luwe(7|G$6sy6q<h;;SC!jn^$QtsNt6cuKog6$QR(s{mWpl3E-+^h-RPLgzEFCK0HR_M7nX5m0dz#4a|NZe_`PT$smyX0!rpEX*9R)PhTT1fr`7-TPpRN5|;5iB>M3z9WQpr>QzlDtCXf98>FKb#sl8cqc(4kYqR(f{VH$-8k`wp;u>V(KZJ<EZQ$mI_d3_9#biGac**kP{86&zctqIw&0f90drxF!UFWC9^XFP(YKHG(g89=+rkr%;ML|?>PGObc#7F2((u4D|sSQ1CObVCwj4g$Vr!G+pvMiEH~Xz&k#ujVS@MJ_phnpDG#E<auo-z#v_LZ)vCiERFx|Ne6<CeWg!JhTcXQ4Q3Yno>M;Ofr3A<Fo{-nhxPzOLfB3;9<Ai9)cJ(-}8|)M4y%&41OPImK9y%~s?b)rr?6^~C++#izA|*SiuRX8J7cWe0q3#pnDGuQeALLCdbbfLWLZE50`WMwr^A&oRP-RiL;cUw}UQ%L1WAH^&R7^rpLw2Yrqn>fw_OoJ)@_qsSi-kkLj;7%=WGsIPLaBdPkId<L;6_aUJh_*3z_e$qGlVtMr*!N#>c$OaoOIfHNH$IsxVhy&RHmk>0x^28(5S_HfDiV1nP6#uxX;22A;-!$VxL;-aT(0t8BW86j>;ra2*a6+WR3E|PNs<6L41gnISohGJ{`rXmxz5`b|iN?VEO-$N!f_yVQr>l_7^+Clh|@Wsc%NdtTNby;_hhmE}CyCvEj6wCWfnWo-)U2@-!oAPr!63AwJDX2&HuvD`wTNTboSF)!F^sxwcxi=hz@5B-~$eSW3{(3FrUBV^s_I;bGoiPw?4D^#5aO@h&UA$308U>ZrcJO+Pdh$AcXHwa@ohAeOx;babJm7V}*T8eiE|XJ0+cQ4wpbpYl+P;zt*bAFwacd5SLHWMZt>RYGL6N4P6RV3~y~pK{^BC3`q(Ik(J&aGf3Zf(M+ozC_78M$0bt<>wkVr;RA@*ijn5^F;}%tYq#aqtkT1_oB;3oh%c?B#^l4KKjmyX)EwjbG}pJYzk<XK@3<r^w_AG%{ae|hx43$WtRAhdn3euLdoI;?i(k0&mvfSX8&=v9vIO_;8~3y22be!AArOlNB2X+;w>G_rN@>aB$$y4kBfMJZ`}`h2O|1x8JgjX&~v*&W)jW+LcJ#t?hk4U#l%0rfg`;M!X4sVh_^GTJ3AAVQN&>p%?m5rx0n{oqmJ4mWOC73XHM_|DVRT#f9FjX(@J^rU9oM60mvs|dhQ`Kh`6WUM4~%0ssHe&MbbSp(H9oj+j^${@jr6<S$1qBoc(7Rt|9W(6@yt~5J28VbO_s;%lxeW#UeI*A?JM8$YX8Bpy&~a9gg^!?N_LXK$6qtSDrzrM-z24i|5G~1)iGKA~%}@p`ZPMChm5Jr>R{Qca3{w)i=1))7)0|6=f0+Vf5C;aUKjUp3e1?SviD{Vr53UIDZ>&>?US~krhKoS2jdOBy!59p{76AT0L43u4#3_5!t^UV_Op|oXZ-g+vS1hJKl^08dpIE>=Lci(CiW$tVq{J!9ELS0+dPyXHaGO6<t3@q;Rym(c{U3Y|7$s{$r`Um_{Ie;?Y2{FE_H21Qyj$#A+l3k1bT8ttS&ZPBdvV29lD?aD2Y6!Jz3-c3kSzaA{N`uL;Ht6vWIrulmM|f{fZ~{g#VHewGEU8KY)(2aiL)jJ2b|P#~q+`!%2VNDG=X=xg*d-LD>A95EpDM=IUHawZgMVdos7lYIkNSa;?^<2dRWC5`B4oPD%^<+$QO`B=I-VvXwR=f8wUI}U%Yn}RdvYe`E!cr6?RhxQ$4;&7uc?JfWuX3AH!_s+d#o%Wt@%xbvvsSuv&3HdfAp2ZFrdEKlr7M~5{4cR>aQ1dO8m)`N(!;l#r<Oj5*Qmq6rHD11As1F^@j}KmFUQ&6O3b@fus5h$nd;btNXL%(H&_ztKX;k2HOwm-fq}WthUku-A4J&ehTOU{{GXI1a(Ddx=vkhms&S<8lBQQ4qy>^<0<m4l(JETtC(pCQ>tlbaLRW#H&xu--*a_o&J)*tmhLUNmBQTQps#B&Gs7fxHoAbzHUA@`C!pQ{_m>V&|2x#8cvS+!;*2rwhY7&=`QK%?(``}M8I#rh1+!FvqXMFR5?5~)QxjFzoDWa_3-zE6`D)$G#z3FCvc7B4|ki^~xMkq-K}Jekf7Pu~#L6I*G=KXlrnsrIgM)Ylla=UYx!?|UiLK;hDh{-IP}Mr?3ZfRF97c6<OA%L62e2sIn!!Rux_O|L1NV`4vzI5)`m-z`arJ&Z!D^eS>$K18!6lw;LrE|i~<&OvOX1NhJMVjTT_AG?T(1l$jvB&>TMs&3Ug0uqXBp{$lM)1}I`8gL}2BzLK1>FBeVxZiWKM)&oJLJqVAXFZQ>*{2`ov&fX;Rh#lpngrR#djY(b0OmipH1Kwl0~F=#Z!#Hp8@XGbE#UiwP7>8YBi4F(UFODUkw1Z6W@ct)Ne~(VCbDGU8OApH0+j%s0LTD~xvuz#j>%w+9lX-sG<jF6^P;7%UUWRex9io+>y<&wODq_4LL>$vAs|RNpz7;=b1#~m9x5AeX1AIC?OHESbw6`+JVeyz&gQ)JzPe_Q>}q<Z$*3MkfkX2E1EDk0Kr`aHig<TwuKv$={_c5rs;Qc{c=6tvKOMPO>SywQGUMkhTt?T;USAlsv~^>J1w~~Fl&3;jpb#C(31*=vfK|@)5mBiykxB(BOJuQdK|l#rGTG<kB&i3O&4dY<1Reg+Hy4wgt-Cw@w~-b3auxg2%=tN&O<xbVhDA0~N5O}?^)zd2?sxrlr>KACsD2<l_UzIb*R}bVwx#0YE32>NcN@3!DW>%*hV{TE$H555#{@&Bq8g{)y1s5^|5o!q&VToP&iwne-?pot>>Cpg9m^&a1wtBhIt?@q6l6>)m{gc-yjZqNQK!nWGU-s32t?!pReDvm%u+&x$IlW`%3Qk_yik-vPz(bQQPfGbP9{!tD+NV>0aZmoB}>_j2@ud+eTbJDeT3Ep*8z}9_IEOIEIC}jh~e365M-ktPZYrcW<i#;>`<ZW_%Mo=XApH!AE>IT%_wzhApv1VB+wbOA`(o&KoTOlP!_CkDixHA1qGF2b`pkIBM_uS7(N~YB_xY4!x`{+MtC%M0(^uJ;0cTqdhjeqW?cO1zwf-YzD0e^+xGaq;w|Ezb}Q=kS}F*Beb!yHL%dZ*-cX|0cdL(R?){H<f2WGBQtzRh5K+?EED)JE)Px{HNdd4HMO}oBf=p)wf+0iyBm*i{7KfY$L?IF`BoIN6NL&!{BZ@dkm=LT+4XK`$j}O%dH)pUV>n?Q?jTV**4-r2iG(klhH9eM0RJ?Uhoq|>+(v=_>TGj<6h6=1xTS7xKB9fFODYOQoP!JRv4aq06U^E^|V;C4@A902iwmOF*()y&cQ4s)C)TNzwtZ5VicJ&Ko%5un4dF_i=jpaNFAa9&?nSJo7<xHiS3b$5^B-yZNu|T~T$3{W8b1NlA-1z?NjtR!rHuxt!fVR#+=?jBl8_`&)?ry<iF}=CoZe@3pnL~>smz||)RDYk8PKQ$GU<S)b&xTzj7H8J%rI-O#MC^Z29b#$Rt6O9|$u99G$KU02>gc__iuwiYBn`noI*JT|a9&O}KC8nIEiM^=+O<ZiB||GNezA_*uoJV-<wq?%<hqO_WI|C%GBp&Z-iCZmp5#MCYgO{t8E}3Ce+cE1SD5!k(4?jtIJg$~(en3(N|`Kqo;q*in?f~y;g&j4NrAO<wHeGNgSv5vJ6_As<9}iJ@_3F%f^7U!Mca5vIODn-Y$EbPIbN2h`0=8A%-OmsVBi!zuXPOz3IT79aGPH9O@u2vtYjHhL()@W{%IsUIq5_Aa9NDum%o{~)|_8n4g?rrVo|DPA+%~#e@_s${UF~QAN__F#4<YT*U?27>XuEv+qd)vFd*GKb~~zn_3;toqv5t*-2mN1;VhKdVTJbFkXV~(B(<gl6hXW?oSG5ORZlG+%(VSOY2Tn8BNPT+(O{z>#WDUXwa=gg0;F_8sb3*Zw1|SOET3)s5SKc#FJ@Q!i{5(41!uS0WLDplQEuqOK~F<+iaQ#y{M;yL@rK=AUic6mh;KVU>y&JaJ>s#l{-#eZkovV7@e!=2Vv85(7pvfel7QKY$U-I}F`$Ct+74zeWvrcwl{)RhyWmmbRK&aI;z$mu(mrooF<n&0Iy{D$P;g|2P~9z77VnG#LQsr$Fjo2uZLhNMnb<=eqOEF`SFx8r3+p4*;J}v~q`)h*Cu$_n2CF#v#_Liiq1_bY_(uz=1r5kZq9^94bC1GA+kwM~Bwc58UFvG?%b{gTuBc_d8x;c;%d{~v;aZoU05uKOppdeu(T_~o>f|(#HymR6Iivno5+Nz5`b19Rd~ami<DhJdVqX!10i%(HV%iyM&lFG`=|~wI6ynk=&S#Y{r`S#Xc68-5jx{bHTD3Mr*k^Z<qE8F!xB?>fa=3C~<C_V3p5gI;snz<0=THaXO2s%XUg`VPt}jR1ZRdkg)&nGcrfd+`=*Vi^CEJTA#+3r2z+Sl}3Hge*>6u)>2u`4%Je3yX=}Cv~n9v!(P+C6@0l9|4SR?!#Z-)0|6Q3urZRn7lED3sj`Je6?`VXDu#pDXf8uLSUjATM;5(OaoKD-p!laEx`gT(RDB!uva*hs8bvrmqw5i}EEAzyF(bW)H=hPR%`@Jo~MPP}pSHI_ISHgE@nrfleiM0cMflj&NF_)UxfEX3U@4`ApEKz?eQPITS+zfD(3Y`qYdSQw5?nOU%72Wgv;ywK^!$VgJILZ?%{hS^2(c+o-YX}ndYje!76)OD^FXigt;_FoqQ&2i6&{vcXlvMI!-&uv4GSrt7-xgctXo9q;jq1YSCDMev!^L&#Pai5gc2?%b$leC@#vZOzwUS)4gBdJ8>fyZg4d)QdS<MxH2-mO=$p?&-GLNk;worL6)-EC|*<Rt?u<&mF&j`f$3X6y%0&JDH88H@SHW?ig!G(5kTZeEe2JJtZ7#<7%VjHv=*A%#)zoehvQ%}L&d&z|cIn_Nx#s0BW6NoWs#hy_Rnx3`L^>45;@+)}UUn6o^xFZFnpPwMcmR<>?aRWMJHwj)PsnRD$62Oc(kBPwd6J8?;r&OK%ng~J!Ds@8;mk&{?fdu$ql{{|24C3R9x#GAa?+6P&U``&hj$Z-r<JHl-RXfGdPd<B)4eGjjH3yrxhZz^GICO-Is_{F%GEXhSee6QkE1qzjK!07)$wiNb&xD<BZ%ns1GXPb5{I{t;7yaap=;})?Vj3tN%?C6anYj}t%b(iCesa^5m5S88<#ha=zuN!6StjU(xu9d_0KZOga7}tgU^2_rYoDt~zU(@Bz>Smc`qmu6I#@5Gk&qx@VU*>UW_4}_vlb~}6RZ+$4l4TPU?m&;U^tH%Mz=9fPtY->$X9Nf+Vz^Wvz4}?TYT|{sbB^FxPNoTx5cazo)3lCin976>?no-yg`O#GN>8~!K$A5<Q@F>nIG)GQb&Y203b$zAd=7Zzr2fZ`(>H4~`S`k7llvmrAUmM^gPHDK!s__CeQk3g{@~GxJ72}wG;D(g|5*XYy<~`gYe+3^tn<1&#6~pX|5G`1+zj?mjYt&;$Ij&^&q#AI)le87!~{wG-E_Jt?-=HQbmXT&{GoVi%=iq%#l}$8%iy6u8c2>bcEy`mB00Bj>54iiEFQzpb&kWsOZ+#gY1e+wRN4@hGeE~_UA&BH^rhG|$a7rA4U7z@uN=!7|BNLh`2Fg>!=<9|*OvO?voEK-YRh)0#xAb(p?6@4Np>zvhr{+7i^0zth0?$&G)*-_SfTTe<$Q0z={nHEBzAvp4NQ~Btb17C^+JCd8QLY_0tGJBMerd6IUWABOL=SOfCzZd@ICNDW_OsqohBueq0J_bVI&tahD>sl_EiGXtIsWM@1-L-!eV~R&2(Gd#iW5#woI#~@&TSJe#!wB24LR(*tNKr`QM?%-->QQ`T}MA!~G}eBaHUO#Jj0V5|4iz@H=<@rJeAO`n4VH%Q@dN>DDFJ1_`go0)Q1jPzdl1F|mb1w{H;6MO?JlRVZ6&&_p92Ni;dPm2?CsSYlbf??)S3oQvH0F{emkLqE7y3ftMr1{OSp!wgUrihBzz5P8Cl@WNU?>o@6^)Vg+g0t>0vAi7wg@&aR*zhDRmHgx)O^8Qk$!dDGyzHJ9rP!zil7{6FgcFD#>Oane2K|#<Z&Kp691su#rsw|90mMD%<y$FUVdfg`><Uz&WN;0~|Q3hODi{6VLBQX}gLQCa;=lj)>qMKWk)Os^t1%1JSE~(X(M|p%ScQc!!f;(DbG$w1I!S}2bRV-Vz@EKSPedZ82y|3L00`W&RyCH1Z!1pbG$kkqZcuZ(@ZfvMwd0MOkh(8R()S&D){H5TWnL+zEc+1!xiI(R8r1?mbs^hgTsQp1K-RT4Jc>IDJ^D+KAT7%SwH>9*xv6vD@rgLZF6i8Wl_RHV1hgQ&O@q!*NB@_f$NcTiM8+l6-iL17S5x_2vmEtQ$4D;8{OthE8b%#y2R`{HI)UT}M5u8!ZGkd`-YjJY;%c~5AcKmVu_h(v^1q-&U9@;Raxbn9G3LT33J3>m7_K#I|`6x>3pH(E>!vft%hzo`3%iM0x(G83GUN|;YzTpoM7}`+jzHp;#FB?&^0x&g4YnfkT+O&0xZ0^Nr{evasyvHppBKBn3a}#FT@$aa=OsV;MEhsfCk})mqU!&&FUZ<v&zSguBJ+f()dQmtB+8^KKm}Qr3`t(ob>4r0mr`PHPwGUrv#N$uM53eb$X(2xhaqKJKLnLln_DAQ8JdN}D_FmHZ>o?LpO%k-?Or9AmdZqo3H|%CFDKhoiz0-9obu4t`ksrOR6woL1E$fNsfk@gL5DlvKk)BEaytCT1ZO0bm4;@E?Fmk}Iczn^fIEdTDsj8(#%wcD3JU8k!`Iq9o%4XnP(`aSafLIi{H4t*htngTInzRVmJYwlJN=4o9l&xIY`v~Y}BG^gDt{ZQ#kBSA2`fo5+ebk+v#RV*%J2q<OZ&c_iqjd=P@ItkXhNqV^QrsmWIM<z|h~~5aB3dv7bd~6#r)*E)KSQvxxcbtKQNON2=C_x;|3C5*`Y1Tp66r;2yvQD<MGwbPe;;)xIwr+YDTP|ua%oHS$1)h``=-lYHCLP#k6N;!DT)!|?$g@Ql!Z3d;2$|`&dX%*@DkngVtvzQI5%DK*g%xyS+C$&6%RG4eB+a(ITbU1(T?cEEpEqK(qxb8t|LJ(iV+-*wh_63(mE!3#KSp8i5!|dK5ws^GGsaxCDu{G$4~<?s?=A+!MTuqsZxm34$3+dgYUGGFud$Jxnl2y=A>s>X})P823YWR*F2Y(G;z<PoiTAGR3Z2L*?b;dl!1PG*9zJv5?>Z1i=OOqK>Exg+BNA}8n&wBC98t%`ISctNhV`I{)dmuIXw=)l8bJZoY?N6Q{BQBAR2=i>fN_<z(gp8vo)gcyucSX*#zlCH4H5LEL_`89y){=f%mTbPUN1~jaSJp%hhIHHYq7xD5yMhREP!_mB}pxq*sX;$5JYsXYo?^3nx?Z?TrYV)VbkGl5Z%%spi|eUJ%L;6icpy7QnFiWSIqjQ;`Md4oagMPLqqu1|fkHm!hQoHJqH+QUNoTOINXVhX=shL@gR*aRqbF^`jYg4|@Z%&SV-C?AZ%TQ3&LltR%~cv|jR(Gd|+x>tJdEq_qM1zQYQdQCv$=rW==#*D-neoUi>t$_zbo9=brY3`vnrg?5DAX(!ky&y`^h*ppca@SS_u%Mc7+H5%YMT5(n3{Zyh{Ab=p5tg)uV7C8v4g|v=Wxa8mu=l54XJC35{F@>`R+0PzBHLnDt_f9CF@}ueWO@p!wbrLk%obOP-sLqx_P@XOw0)(Y(XMe6_Dk`JA4m(A6tzQ*z`YE-vT5CV!D$V~LjE1;{SM+iF&PW;B%N2XUcPe9>Vo|K8mx(lE<F}if0g^hZ0d>hvTU}2fn)LyuuE0yghNtPojDj~&Xt4TshX7pUX(DPz_!a%MNq~-faZcE5L<s)ez6u4s$bWiultbCu)2W=wf|3sf%)j;xo?D%=6O1Wa%C*<?BrMHap|~NCXW01qgl(Gj=BN2Ju|3pJd6e+?u*@fCqVk!2Hb{}XF=JWbcW%;9G@j^zs2!H6%hL5n^Yw3DD5~xS5jLvA9)`hHhD6**nRvRZf)MqMsPu1cjP-@(am(nYz%hfU&!R-g)A7@AilG5tev_prbJCie1Jh?}9CZv4vdh#%_>C|ssF3n%8R>pi9ZNW_wIzjz`SRpZ?j*}(^Oq1}XV-YbG^vP6j@WJg<U$j=F&O7gWVC2F89F%=bWvK>_9@p4qvx7>&urW{F|G{sI!<naVkZnT1s)#sZ$X~<*4T3@ULxf_b23JVy9gN@bPHW#QN<<W*aMDzNftblop%JewiI(98=;m|JSt6W=F8tMEBdIj*l^5SXm}B0fDPcqhH!vq)qLeR=^WfOf}JN@7J6U|3?8sse@U0fQEL7e(1CR{-$U7Yy{qIxbn<)Lr8{}hT2#f2_gP-36+X-SiKXyl-!dN-IG+yXeQO0Q=jHC(Z7#`Ku2n3Hm{V=pq+ullgYHZS9P$JD8WA)|&~ApP4Jb(un=1?J)`kjw>Yxt4ou%D||Hjl>`BtbB|K<P0C9Hv5#ax%8!&AdjK<Be5lHJ|CGxB>ULb~21TyTZg;c5c{Gy@X@J_8_?beLZd57##{ag!?(x@Z?2A#QF_Ce$4vYSMwJ3<OYpTEjG5rs=q{xRa{@L7CR-oZqzHQwMXUFFwO}cJ{<&|37T#(Wys|cnKdhu`ZK}G8`I&Lw_KogqRdGQrO9z+zCg+fdqUo3IZsK;s8a3pjGhD$e6n7u5>;;DislC;Xo1|JfJK*5vYfG-sp8U$&0m$!i0k6i)CS5mAXq$GF(Q##&A`WC}8eR&Mu>Fk2F|oxGdRSb6M%EO9LUF##-UEcuC^~Nhc<Rg$ohZy&Mkqxz|nA<?5Uvcj96qqy3u}DpWV2uA!^b-LQq^_hK0v?K-z3f}+reHZ~|D3#oJ(;Ty>+-9&|)&s~G>-*fNegP3Tp$K|-Ox`=fx5RNGwh}0kw1%S<k!sTArIh+dDqdRwRr>?q*3o;K2ut##<YCD8`)EF$N*%SrQS>^&U8Br8PQPc$p6jaE?V9}ilQ>T*=5g*2H68MiFQ8^J36ItnOP^v@x#MHn~IH?+lIwuuE$mvgkA--z}=zxdrDNr}?c<y>)ex&d20Sf#XQEdlAnvRSTa!L+x#u{PglTyZ}2oQk?3aUa30cQdYACT1ufB{%GoDIr*B7gwqV(EL$Ap_AOdYqpCkB^Rxj{}d90kz_>?QP?6(B*e*cs!iueE&0kpaK+NHnRYkiiQgmCJ2yu7WhDo5jF*j3DQD616WM3m^vOES?71K0RuQbmPwzqnM<v(Kd^xX`lj>{g$mGNjJ3uDcqp7n-?{`Q-qN~S-TOdO5FI0my1;-9CJi>D_YY@%J|T5#;rti<Yn<@KYG0M_xkEecbSQsLDILa2C6&_3N~6E&_N&t=Jz9Sm;Xj-fzWfR6qw?dNaz+k}+JEV8ZME{nNa5S+?_;%=!ucM2Z@ycP|Mcg3^5Ij{%30@&4xLheKRv?w)<6EFUYmOMJ-!I-lpk%CGD<sRe4c@om?`8+n2?|_;Y#mdZZv(ykNjsT6>UEHd->dLv~NT7@z2hePosoi<*d==TNyn@_%c4Mv|8HJT8|Df`(CZ{sarT9g#P}Rjka$}e@cJW83WbHf3v!qvb_b?`}o(VuY|!^n@mQW|6uXKXl3k|6FDIto&6GWvMImcLn=GTx1Ls`%5yOo0V68)v~-sZIl?9U!n7e@Acw=RzGz+5{ouPh4VECou|wwvp}*;%tL_d?7azRp(~i)}Cm-4eT_&x>@7|rq+MD@%SXmk&k2ljj^WSvUb^Af;gH=a3eVTX)r^gFMhIK+XD<1al*tj@H8Br)1?<cS{mqs&9i)C^i&STW(OCN}iSM%v$$qykBQ5%~d7M?^*B%Sb|o7iIXBu|Hs70$2y)v<@6%h_@=q?Fp9um$P7=_DDx=C|Aw1=S;Oei0NcA6!jQ%GfeCuW_oNYT2MrxXQD+zzM1Ni22A`H+~xGQa;G+6F6*7dKX9B;HX|=LHF?9d;;s1TK{SAbA2SUvdn6q|6Klwd@$`}alE6m{&S&!?oXHq=fnEz)_Q);w^XAMgw|4@Kc&wXy(@jw#_5wr_u6v$i?Y57Eu{9}EuHUQsgz%%ta4KL?1NBN=pzccobc^eud^~`gwr3iAL)E9Wu<J4UaP}6<)ay-$%H3+O`K+tpocd`_i~47GI>enqH*5)1_tR`s@Ls3StgUq;C7I-ZtbcfTFQ7~cfNTqGDzrNdORPjV)dYB;&9b6?Yb(+(p}5KX2ac01|Mwn@iE;G={=rD{eIR0hKR`lD9zM0%33|GFHYDXw}CKz@_O@v90QaF(64KP>UNMI0}M8r??Z=3T5Rs<9WNXG;&|1nMfjgzJt<9F<zT868wkY{uLVq%OV}WszHrJ0;($!?K_Ji+L7)e!bpO|${nk^(pR|FRoIYMq7T>>L^#&>KCO*;WOsC^lJQX0zD>G%AHO_c5x6?soxtFs6@1@G%qQO-KPX|7u$;M;dl1c}=9SqCZKnK_J3Hk7EfCloT&$qR!1peA;oYgrJrD19zM>3LwBy(}mlEdNqVSy(T4X9gD)16Qi&vg?^1{GQw!H5E6d|y$LRvf(N?<374Z&K)yi2IBF9EAZt>JiE%0hHu=xSj5}$iNyp8@WxEk%3HLsDKbMs#N$x4r*o?63vWAlyQVY8D~R>Haw?kWEm$z;<g0GB?@U8WVs@cM5x`6sB$Nd$dxd?{~t>}{IFXs#P3b}<cpG92*iSyWwBUhPulx}^ae%nH%uPB;Vld%fu&`UFjrPx5CK)wx>pEeSyw1yVJxhPERuxkolCfvW^ofqxbXYc3@y!t8~Qi2Z<sd(@-Kd<xd+{YkoBJt!rV}311P#@8><MWnnV|xDHI9_V}UMoMTDz%L8P*tM?M;;5=nGOqCpapD1?zff=N?|LVZORio||4(0%i#A*jOx2y`omz3XCAvNzjq7GDjMJ{5i-oDyqn6rEE|^$1?i1(rv2L86$skqm_dyNer_3kU>a(4&%cnL~qyZ|%Cvulo-f2zK3bw()E{o{5t+R~spt@Pgde5eu#cXM|DihGHGoBpy!{vG}meinuIemQB2Qe@!#iFioh+u1vmlW!2TVqhWfjn_uTi=sb}Nw^cB0uqrC9kBW**G_{K=L#ud?@ZE!inRYdqsda|}05Vpjk{o(+dOhrk(055^S6_EoQgxU_qDt$EsG^xH7RFd(t+9`WS=Yl{K?V2XV5wkg7FXBD^+CDjt@MRd!I&#x@UZIpxB$60v{1uzyf`jn5eCM^MP+5UpU;P_+d#0!5eqI+$WbDWaWiDBz9!B`#ZhXc(8}o4O8IK%aqGwzt(CnCVo_I`1=6BWbFem*i>qsGMo&VF2v>9w!O9TfIli=bZK}qWx@oEW`~Ag;&=(OpLxkz=#-cP=Gh=ykWnrHDt24KITKgzRb0=#*cN+|bf(**V-bvT;Ywb9vNT+=NV3*q=vPHR2T>hFAjdU7`>u}D~k|xyOnhti$vs51z%jD0ZA=@P5Pv}<@YCYlzfi2xT%h>Y3Ei<)_=180F#kt!Q{qT9yb~%zpr5VvB3zmI;$`{{G_m)jxM|j;gq~7C48l$xGy@|<%5<?jO@<^j!J}v95yJCdho!hHJg9eNHa*41gP%=h$2I<oGCh8)eHli{1dpvbgeNx$7DjMQfl1JOpy`3E+AUu9tRrf)1QhSnVde`)vgKO29k1KU+aAO@G5~q_1Ragb9CiLji>el*h!IfuwG{-r?rD}0b5VGmq4R1Chj(siI=YB-eZc`>;5zW$rLv1$G$WDOZ!Pjjv*rUQWZ753Wib`9iEX!_NHrRs^@hi)!t2y%?O&m8wiW52xul^fVm&Lt#!QeZ0B=HwLx+iRCK8&HFCC;D&Qmcf*Z(3ZZ(qN%T`Pjt4unT0JJt*lQaby{ojFU!^wVP=?FfcAIrh7SfG>7T}3QtyLj&=v^O)j%$qcaI-WbrdM;a0LN%d(M$3%+|vrp;}e#?wDcTwVOJMD9o96phCF9Ni1m)zpd#5F}h&s4!u|;)1>~u_78_sX0E!W~TC=d16sWHa|$29w~|p3Srm_8fVMt8y(^MwV5t#`z)d%$qec=eCrQkoR{|LB1>~gEdep{077dH4l80sD3o&E=@5E4hIh&5lfRSI1E*>FR6eF@l9e)}hH086D&{{3FC_Z?Vmxq_>Q)a@{K@a#;QFxfsP(D~Uhisq^6hhXI;Fv+LG;=#q1n4TyyfZ|#NeHqyIrrkASwyN)h7UxiRpH*m|zcvFU+BKLss<=vO*UZ{31^~i3!4iU<4g>KxLfq!TL_+&sbd?9e!hum(Zh>W}On_Fw{Aiu^;*;UJl%3VQ8T}p*z23w5oR)f8#K-^R6c^;(f=XPmhRfAq2Fua<rA&hxq>pxAi@cpML#g$+dcnbUs9skkn54=fu`Yt+1&-I04`62!Gc1>SHOboz#i?yu)Kc;$dtIH#(jdt9!19j}#J8+ObahRrb@CFk+%-?7*N)7Pr|jMsgSnj<R7vd-VW&@IWMLiJ|1ln9_`8lXw0h!X)j>2Y&M#)jaP??3FZ@@!@L8;%6neEW(W&KM4;`S!ui2^g!D4G%_B1{}W0#o%{8~Xd&cgZYPtu9BE?Kd|a%NQB4USBeSr$)FgUo`pZ(HA#xtY5QbMWf<V!HAv8tb4(X?7SegRLvplUm?RqS}m@iQb-3&J;^T=*C+HhE+T&xbQ(UN46K>E{sZ>HIdI8+C$1gIpqxhWa}004Rb!$1HW91@5G@^Ca5N|GdxBtKLF%94r@CDb@2j6*mDu?!^4D8h&g2oL}R0RR9xgG+oFYK4C47OD%uTDM|P8(e;fU=5hnUsQpXG=ev6jcZBRl_<@JP0)r~rX-z)Fs<%Uithy3Lpue)@*D&!vX02vqxsp_^|Pj-kW|vk-Tm4hKfeYGC{q*PS?KovdhSPU=v#Li)$6oim@p(J$b^Ncpi*F?M!GPr&PfKm<b>H`Z}moc>U8Zau@)yi?O52oQzpW0Xj#{tScHfDlw9IVu`a~Tx>z7Q_%f;idd2xWyX06pRkR}%2QhU=vHo(FuZtl56lvWFsH}rCPU=`0N6uSmdOeDTRMYq?;l%tL0%W+ZSPQHL(p5mkH~)2by`8AF#$gvnGe%Z;@nrq9>G7Xxm8#5;I3+cF!sIL52=Jmt7Bp9e%L3LI@>C=;%*9NlGfstkAJ~|mb+*aDnkWUcDF)YhCy&hBC5+K7BPOyyg*~ERi6f{~H6<vLmz+fF(T?|+Hd=-YJ=Ma=pj-GVAMcg0F=<;Q4-ZDS&Z3)QA#G{3wZ|lopa<#no~VPQtA0RT^<?rHdv;nAn&IfUSM6mvK3_1bw-SGs&Mz4E`u<xzEok0n-+;~A__f7GMcl-ae&G8Dw96XuG%i42#ZQ2VQL6scr~O*udijIO!CCkBczZG>upQ0CE1SAA!x&3MYgOTBsK4DgVip?vDK;N2PkRu{xFiBILN~i<+c8mV_it;Kb0a0B!@A5qOl&7)?bk2qBbf^C{y*H{UH}k`5pE%bb=X|aUVv0onOXM5_J%J}Ex^HZNTKw=WV#G<5W_?WkfyY+)U~|`4b#db^_fLFRxYZ6+|}i+Phm9TEga<2N+-}KR`bc5PPWQWPYzV8-A-vDeTsG=Kyfk7*u0%@R5c(-?*HqH_!Bk(<D+0~FiZZY50InQoP)X59tVY68(8EGKW4hv-hA!PbMzs{09OB>6mDKMtv8j<HIh1pe?pxr0IGv~6c0^|)=m*IcCLnE^UdzDdFa{+tu^z8T*-DB1*U<-`ZCH)ZXd<+qeBvl-Iq3@Zmf!nCK6KBlnAygD&g@0%cY+gxWb0aw-nNCM5c^nD-MF|(nqXwqOOmB^7d}Fp(!H>dt=JMnGQdIY))CJ^rYO_j1|Hq&xCL`C8N?BcS$NL!(e8(i@c#g?*E{0PH@RfH4jyRjZhI+8NG@|e%x1lQ&xgV5t->Hq9-<z>DEAz>caq&Z%gKmuII|f#v#QfwNuIVI_q9)U}l!cQ+V5LgD`>IM5;Vx(^y4>v5G>?DF{?W75Aj5P2@PBX}--=P9@sAlDLLXKS6WEsEu3ZL_1qEfG762`t~q~_N>$d{01-`>3<l9Xy^u$i>|#lg`d=*42AwlbtA!w0Am8TSw0%?zH#;wg(tK5r*HGIF!paQ2NvUU`oKBuWGh0%3zrW>`64m3Z>bUlmpSH6HZoseO<Ac2M^dmdr8W-*J_`v^BR4sCpERj`+xWzlJn(jLf-|c3YL|U(S;WpZHga!j9^i(byPzuzMR2u;1gqoRo4hu-p|RZXOmYVlAvaP#y!u<C3D+67Xtua<R~;My|Hp5Ya+h>ly7XvO?>vM^*~Ii|zvqsA^s9YxhP^IHc6`C%^@|X|PNV`xFC!M~DHfmfzi@w+kP3ASKvY3j)`%D=00J&3pw;KRstY$0mLWjrH@$Zy{%VxXHhQ-G7FbA5f(X`f$%Ee+i6!$&8C0|y1T9H~^ootd{Uf0YE>S07a1yMD!z>uo4p|#1=W_Z4LgnN(al1J&XOyn`H=aUoMB?Iw-pZ*P(aJ$76-31B2WG2iY1V<Bw^spS3Rl%k<j31dYyIrV1trnxZ^C=@@F4jTh;JO9D=;^4d|$*9mnm@T!{n$ylq^Sj0uAruKXjCNyThWlF>4{RX$W&&B*%j`^rL>D$}G%C+t&V5$p_GY@jln|;xU26{O!;>bke9`LT|BU!dw1wUnWfRzxjB(a*MnqzsC4?uCBLHaX*hQ-88KNA00;TuymM;<@Cz6gz%_M`ap4=3oqz{i3`&oe2$vmt=OJ{c#$?;At>=AnXi_a$zu&ea)Q|vEkk(ROobCl-=u6GY3n!%JcT5lumU2OM@`g^+;+8H=ruU~4EM_=&JAg8;Zs%N9iiNP{M{b3I4*P2&b6BU<G~u+B^79Z@}3%n@hrqz-H}2(cM7;M&WCq!dw%FzKBWJOq=y6nl(_`n{6gF7Qu{kAt)K%-D)pmdqpOn4H&v3k0QkQ&LX4WO8R1uiaQbJPq%1i?%y(s)s&Sq;+dTnpjYTkRdc1s$Y)81RPg24%!a>*>yVD%$w69AYU{HAMyz7SAr3%bgy;mw+;}cmvC<-{MutFS#St!2HwfHlR))JmYUoARMN{cn<#qn*HQ{KZ973y7ZC0)U&0YLyu@1J^e&<r<Xm_UkK(v43@NJs)ak&{da{u~c}>#MmLcU5{DnYF!J6U9bcw_Si0l?=jz05#j7ni+-07oh$BICP?F2oXH-ZpzJ5K)dN4)^R)e_L*bpMbM**AgcWqb0|!QBMgnKu?;2?Q1T812V2E*0QBH|?7#F#9bNT$3wxZr2ZwIy4B1VD`(@5eG$#FT6#p44#3#j-r`d&M9jr)3fMNMvRzT=L_UmZ(UH7%aBthgk$=Jb}#_hAgD<Pn8>i98}j~V&f`{1zQ=U3!X;i4x*I`A@7&%yF>(*TCWYAdr+Md2AFO`r+C!T{p_oQD!s0r{3K*9(7aEL%ZrbcM9UZS#*%sj<z>&$K<M9}DdCNlfH;31{>$hw1W-qB7`*HWSXozBa_oR%oeaOooRiKfJblEBdqyOEej(G$XAF30fr1xmG`4Jav5H$`sn4#8N9vW_V^2qcKX6(Yr8Dqvxp>cSLA&^;i`5R)f<li+b2aF{g7FyV|F6ZbTemt*bg?GWp+d5Ed=Q$SME$vl0k&FW25Yp5NIR0(lx3YD;~zSLg9x=4>=#1P@^GM;s_d!=X^Ct4*U=0c-X=d2Z8)`|Y(CWckxMM5n^4wW&empDBA13x>r^&tv)M2`}~vjHBc4vqU4V#q_q&*vU4?J{K{6a6oCG0&;<^i2RG3aNinsvuCL<)WKx+ooBRm*-6WDCx8PgMOXv<%{0LYwE@S!5)2a1$r>g-aL!a7hQeS<RoK^k^4Yg(V4G%vCs|$(M&PQSM%#|}qjw$%?0mm+My>ky0Tx=g&uO7BNYP7J#jX|z8}xTWB7HfagX7Nj|A1@*8WU_~yVMwejaw3aoB-rUnbmN&;ARM7*E?^$a)^P`XwQ6d_ESLlq~nILDI=1z1;?S7w))Y<hOSE9MZ9<|yb5tdp}^=W!dpG&jmzdHZuAbTA^vhyI$fe(XFt8Na9T&Z+?+j}fc>q>uC$vF2iUfy+<W?{bH8dZZORfFGC5(z?<{X&slEst^;b~pO|&DuhZAA#F~-VU61Z3CCB{Np$Y;>`EsOafAgeUwZ*=8e6doWQnUZNin^1iakBG`nrHj-M27kKraVh9yXX=Z+Cnqgf#_3E1K>}hp=xKO+H}02UX%yTzN@0pTX)2a527Raf&a8@;HLCDr@YG!gvzROwJd2J!h@k$A2WM7eXlExt$mXEbiy$}Q5b-WRpP9!}$<w&*-FRdCOn{tmZw!P`*zh~b`@q9~d>4AMdgt`%euud=+xoeN@voa0FSR7{fVhsPfXhyBUJK0Dv<gYXqX{{;_vJ$s8d}kHTIpvdP=tDKIkt%Bd{%=7B)DPSty**iC8<sJqj0fviJL6qz>)jJko>IGCrqZZ5BOf`?ld1EZI^_2*{xNfj?h*!#4Q^sp4s1q-%d;rKTUy4?|*CZ!c=_Z2nX?L$tc64<_P8Jn%ji|3O;#YMye)D3Un{5S7rG4i7<@g8;rSJR98qqr7qElqzr0xO7L95WuUytrCR~(x25568`Oq}@cI-IS34xYg>Y}zPPIZQl#x*?m^I(p7F(Om7gFCNY2~%$%?~9xdT!CMP-0eOg_PfgU`wa31HiVbO6fdxpj$W0w~FY{mC5y6uD!~FE16LKt|pe?xmxPINs)~a91ypWnjTYON`3_?LEb%}&R^X%X=2Hr5KG;L9Y6L?BS746&KDNb<6eGAh1uU5^EZwHie}6}MWv3Uq)F7A%)^rrV7q9@9a$Qo{$8q1uNw#_NHe;L+9O&t5XUnJvQ&kE{8@!a>ct)>wHo4rFbtz2*I51PkqlQDRy))%t!uiE>-m69j6KW~XX8PZM<Re>Ahrveg#`dNlQSVTc>^|yxxmIc#FAASF|s?T3i-Lo6zVd<-&y`mmE4Zc?v288XpdPf96xrG`;R<IWn7zeh9$O54CF@nGFJ3SR>xq_2Y8P|n`*Ohf;7WG1FPuFv25Tl3T(vS16i<vOq*v8*M-d`+DHL8a^=w(A$70XBVkOeA&UBdr8D53%8Z$oK<r35UQ3U8F1g@jDJNPwzQpKK6O_~mh#2|Y1#L&XLo&7F`>PLic!AtAE2pb4mK~mKU?>X?5RwqK@9_rK_;j%Ga9uJPFYs_g)<ca?G*Y;<y$R$+T9r{UqCNfB;7)}Eis%j4yd#U~zt9`NdIwmb$PJ8BWUleH`mDUwGiG9+#KZX#U=kHiOC6{7Zs|g|$(?egI~cEJ_zXy(0&<LtZ-5Rzj(gicmB5U+nU{8y4=^8I!xZWEp6|=>n-=k+={$RkA5S1QQMSw_3Vt6nf$Ik-5x`mbOcbZy{C3UESo5T1PHGE=YY7Pvxx<GM2wO=tzo->_V%{QA9!u@6LSe#xZwQ=^`!vhc={_VCS?QUh=RCE96ReuFdQUt2wE`J5RJVA&KH#sgZllrmVP`D^-R=j?Z<bi3im7|_LO4*<UUMXw*k*-Ry`D96AfE1mh*Tq6Yp;#jfDJEPKKJ={>n1H@u<=yCz|!i?<Jw5haGnzZVt300&a571Uh(6VB58OIduNmj#>&;8u5W2~7O-Q)VMnLY>JU!+P}FG(NtbO4`NCcF_0lCUp1h~50f1Y24wA}I!vIvuk+KysT7M6uFaAJ6L4z54coUMYyh23SmLTz+r6@s&ZEVQ4z$Zg=rNs=aBS;`v#oo1`C_5!Y8X%|+-gZpR+DZ>dGRr(v7WPl7m5^IqQaIDUD}%b0j%{reQnH;0-L--=3St9m2Ec1H;O(rq+24lx<b+HZ;KfuH_>~EzOz6O2Fa{oApvGd6>i{Iw3`gdjX;SaS@Czp7q$8)=&|b2p!o#wgb6#MCi9?h@BsZAJ-zo$G0<C2f;cTL#%6iBmG3j0g)%nG>pOQJlSL5CjDKiz)#xW0`Bk1gw?yT0zCNYTLA)vm)$0`N}zEQhsX=<=a4HWvEB4I#S<DThV1XZjZkE<NvGE`2MO*%p@`61ox3by6FjQisd%d~&9iqemaLS{vOL)J_D^jsA*6U#V3ts)ol)+Q|Z&N`5|R!d}2AAA>^GbR#X%Pd(zN43fLXx-x_AHAmGD`<{=?d!p8!V@hX638jUEI%9Ax~o^0d}GmoxzIlG-r8vYhZH0+`C}uj`5UZqQvQyE0c%R(qiTG}Mz|iZl*uo=ewk9L;wd2_D8c?M<8_O4a3`UnyO$MJZxq<c-Dw33%mUq@*8s;`RDZi5QnB5+)>@N^LSM)1_`sY#9gITS;AI5iZwrf{Nc%#1_H-$9vPRNCs21c(flA%S#H2<-ch+VCNj|?W?YzwGVCmj05;X=D;N4B$P<D-kj46KM9SF~ep?VWAg0OOeH~%DIrl!#MWCH9n7=0!66?Sqv^Miz5w5c$Zp<_2D%~;Y>AZDv|{E)3c@)A?|w>Y|LFnaeV1k8&fizCU#l4V`rrP;wDPF>PdaC+G`@H0U*z&?K6F=_>mAf*A}LkWzPjY1K-jTKW^WX@jA1*MV<=8zU8|CTz&8aZ=6<P~<8;uZ*beizX$LwYhRb$EZK>oa*|&y%ILNDP2{<XuMA4@PWa7%>U5L)zmaX8h_RlsEd~*`@xtqB5qHrdUo^?p&=m4ex9kV*@RjtgY^zoLy-%sPp3d{jmq-Lqc8KG?3{@Ea7auA0QgU(!_{2|4HogR36zS9awRl^9$jw!oh_-oUWjW7Ni|q?2nIcIUQV1?}ez45YD~pby#X@LY8R6gog`20#!(g5R2&z&Jye!y=dEOuo>Ixxp*UpY(i5AaRyLLLx&uBU-*RROyeBh7iSP)qS}5IeGB~Yxk*(k869OBNU%wh?9}iG+1MTJ#)gAUcb`VM09IaqktY-D-y&#dCzSRP33}mF{!cFbWhKlPg$gRm0gXJ##aCZCJFOBemDR|0!1Rf@&I_(FHR#bn3wN2*J6oL6$?!pjr>PR9s7c9S0VubzYpz-F_Fh6k%9RKsxD$SNTxil-V+`d<AMzpxZ0QIw$qpy59g58kj9f#{u%-yUz-R|k2y|*8nRWe6{m4g^sq;M@mKGU+oIhTgmrA4bws8>5hLt3U>d~II*7E9!n=KDGmQ?B>j3|atMpWu>ZW7YE0%+6;38o+uY`wH*XJrU}W)ZHi@%&Z;CrH-0GU%cFP#p8I-GqtT6AsOKIoJAyN<YA59BUBsfatxFrV}Rb=CIaZqrwz^rW+x9VcQJ7qFeC?G&H663E_7>l;;Kfr_@m%k<n#=Q!R&nsuSV?{)?>dd8*oHEE=NRAa0E;48bN5#@K;%$@cW|KXY|%x-iJhKRst`GRuA%Fb2%22T|m{2qE$<szO1L|7BFh7h02!Gd1*6%4q4)l)k@kbrI8!#NQW%z!{su{wyTXS+;`Zt3mt0R4fxM>QuU_TkxjRqiqt^`@O6Yjrr}(43-&sMfLb^JZKNZXZjmTKHDLD!c7U@fF`G=JB8%}ft0DqOn&rIljy?4{E+=9*^eL}PiKnfh%=;Eq<W8G0r3h`z1fh;G#CaOc}DL88z3sWJ;(9W4~|la<6em*R_yD=JyS{sCKkGzzrhY))o{GNfJkXSS82bfp48Pmp{|d?>5$o`VXlG{hVU|Xd|T4)?*hdc#E;=?=Pv{BSknu%%*E(Sr`tyPInY4xhYbfGmoQBc=w@(K1zLe=s{JU_;nf>LcCWIQ`c0z{JaD@pRUqpF15qk$^1gmEa6Ay_ttYmj%!pmgdjZ|YP)jCKItz1sZ3#nX>5aA0F#q8yjlj2&CbNNILZY0epM5RikC~wuNSY01>-HIVUr%uq>R)I?M4<AAYJgu_f8ymEI?IoWT>DDIfI3yV=JIbWjo?w{ek=`=a;C=Z&%WuQ7=O?B6Qw2q3r>6DLT$DEt72f|50pt+9St`ReHvg1RAbBsY*}ld^y|U@em2tv&=_!lOOVN>ZcJp1MJs1DAd0C#$xfxRaGCs{6T#>v57b$czK$%n?+C}xO4{nr7_+`uwmsg5$+;OJ!45XDcTB^GW;r0ipv#qY%$BdM9l-g`JB5aJd*`_f6pUSgMGz{h4F5vYRuuLTD6(_$)Q&UQ;#W}0ZUTGt8Qxn11)j_6KH2r(OPP%eC>Th%m8_mZlacb-F>k#XyI_iS+02JVn%{m17#ORM{+UqNIJ{N)MkvlOW2XPPRtTNyf_)KCAtb;kYyG<q6h@36Vt`4RXe0RqJMyu7e-N9OfLL$i{jQKWvYWuFbXfSY@d<##$q-Ofw|~Cvb!~l~&Lx*t=7qA(MJ*O3=ofS@7eeR4*8q1T>)AX2PUqq>`An?2tb(fuBq7iOlXEGbq@)NX*a5tURp0!xuF0CsbFQKq;qLb9(HsZZ>d<{%c{%p{qr==a`de&Xc2J<F)bYs=Z}C=i`FqnD0|y?EuF8kZTF~LyYX^v8i{fY*+o?b_o96=;3cl=tm;Xu(dTHGz@&ba@ESeIzx13(gLU*}11ws*nf2a|pN{ttVrJa>Yar5TK`)`iHe1!a?qw@m!NTJ)P=(kbZV$AYun!|%(ylh2Gb8bg6X*Sk>7E+#h1<+Q}fM7UE*%dO;iYw-q5n{R6Bog<tVC-#K&_$VvP^lsBV~q4%R@UjA7RAmH@hE0Pm4BpxPiVE&%u0|n&un?<FMZ!V1GP?3mAYzezNAY)^<}Jjr%~8a1;$GyDT5W>!reL3YW-~FS}xZFZ*7JZu^iCG=2KgwZ>?0d0X7)n2_O|^tUj<P`JoAYa+n^u1QgBzH0n*mA(doRV1nZh&Qy~59RT!#)e=;km8A?_6hRy8?z+1TdDY!A(xE_1oke<ii>Fp!FJjBro0(59)TyJaIaP-vNc`lI<U8$kDDFwK^>7{(bP78r0(xe3eMW8peTi-*j<O#MsDqi}8h`gex&l*>?*uPB`VP|)fy86aQ+T+`d~_^OTeUiAPg7&YH60-_$FYqW@a=@Lad{TTxRR-~(2N-Sb|3LpKGD6l5cEC{4@R=7!MjB;N+_R#6cV`fHwKV8BMA1}8U;4aoNAsT&i&#=@jDD<u_yr`1e)h6Mo}{3CQdTr!9KsK>S`FXu*WITLnDygsVDhlGU?cSqndp@<8%AvS(<W>W^!Ae;Vp$kTUKJjS`U@H*ymHjEDEa|*jJr^Q_10H;MlO0d+5jb$w*|9A7y*D)Lg?D@=-MRH`of5)U~pO$4A{^tP~c-lt;?&q41xB0`3`ZC_dvoivHLMB$mx+Rq0_Ks49!;n_HcG16=xlXB-K(Z(BO9S!q0ezhu@w%D|L9Z<Hho_U;5xF7&d+H)n9Lxd5Y_$5s{vs|3P9DVwkT?T47;NCOgtn{(_3wEto1>u%TK_1PO}I_pb&Smc53?XKB$YZ#b12Ly0o8XI&#<Wcn_VJ|XxWEv-t373pa_qaQJSbL#BTE(d|qZ3si2yH~)t+7oR*9@FEg@p_$t0tpn^_YxEWJ$F<tw`uN%dp25eV|Oc)|W6G@j+4xQmXsN{0RdUw_Gxd0928jBlG8De#DL7PLuf`le;x;r7`5U9Ee}&Wv@9Tg)uGLjyX3PaZj+95Oi>&c0AbSs$s1;6T2ngr8VE$&yx9uyy(xdi?(TvsC`v5CU;2?|Mgn@xmL^<vVBlkkv!*gxqUqK!f4jSUK_&@1lbvX8#o3P*5JR6#4^FJW~4sT7AK0ERoXW4u?Cjl8JWGoG0Nk=u`^j3FbZO(tx?z(rsR(&OjTkT-LXX0I1`tlD%e92w&M*Cw$mN69GVZP4!UepA&Q{~l!JWYqW>9|NIac5&R|(pN+86^H*>&}(~p)3$L){o?bp^bvDK|zK!44w(jQnkK=f6AGt<ei%ZbQqiX8BNf#%fp=GXyEF9ar!#?{WQ>EG*Zby1jIBcei=U1Rl)<2qn`@2(N<FH2|tL~4nQxno%$^%>^zo|fZxDdX^4-z|P?;K?rjX)VrhD?kRI_G&YxOIvl#ft}QbDAp9Gx|3u86$je3cT57f(K$XxEdj)8<9||c0Y=T(5@su~TtJ4N2NGkYh3;ZHOj;lY70c@_e$=6~_<R5no5q(SHbU$AGR!*nAp6DAfpia=n5^^JGckz>J5!w93Q|0E-VqGA_ZT!9B0>9r!)w5}+4yq<0_9!~rlp63Jv<?|8!t|C&=nMd<DlxNVDkSZ(!K{&G9o^Sj4g(Sm&^e`gnIQOAqvd10KZ4jxWZr@fai-}L-UQve-tQh$fe!!ysC5jgfasjlg3>noCpzr-oPy@h64^X-31ETIU_8NPU&6fXl2A20p;sU48=$@7`IkV!%_)4V->zjja58?E$~}U#mEf{OT=}vtETzKsSk)bcRrsfm8H2~zh#jwa8@QEOT@%e5;!?FJ%=gBw6KuHel@pME&qEA@P;4n8Y68_W(o#R-T?N3cH=e{7m}IN78#PPs~L1enjPx~vh+fU0{LRW$Eoexo8KG5Z?1GN2e2$J@z*fRjk(+4!!fmJWYA|LX)+2)QvEn&>xMO&CQKB;!wdPpF)vDv_4gy;<AuAXKqw97>e1sy@~fi@dw1hXqk{~^#pF?ja>7gl)O3-pwqDS{Xw1I@;pWziX9~ax2N5Guz+Y*YZ5&uT&n*{me1dOfxu78s3wjWC$V%}0!}6dY@v+!2Y$UnSlA8dc+8)3i?6u*6d=oNji^;pS;=a_46r?zpXbm(<&BSX(Ugd!r(V=1UbwwQ{T{@Wtqo!Cp$RZMyScuJKbMaUcP4?fFc+7u~PziXt*FL)A)qs(}qbl{ySQnXLZ_hXq8xbJNKXkNJo76Hs8*zCGZ1@%mDrv$4b37y+pCpO~x>K4vm=~r6iv5I~q9z=+=tuQlfthu2dY^&9DMV|zLR3?gprAf<x3dUre%Ch$2tx`of^Ih{Kp;SVc>f^1CqtaNcf?&PHc<PMN^3}efcGgi1Ob}X3W~-3GwN6D==Ca|mwLLk0J&u)FAJF^r;RFu_MqIVUdmVxHosllIlOfcv8jm2*sjCm)*U<+{#cvu%FD_hYtf_^lmo4egJVU1C&l?@BH&PhCvFLCzato(TjCx%w?vbi&ItNFo`r()EL21^dHCCC_xSkt77MF*HDUe`u#*Jfy00WHQQ?oGOO6+4GOL$D-h$A8%YyIS?IyBz(T0;q>dk(;@8yZS6>xa+7F&42+!ddn`w9VbL0KFTkHR&~ImN0Yn*#Y^RWGg^x)F#b){wU_<+Jn#wfF?Q1YU`#KofksiUgMBX#fmz<DWw&7MQ#FA~L|5D*{s(K4=|I|AXPD4MD0lqZS|gOvNM)<~v;42WjXI#%728@cf1o`khz(1sV$k4rPpkksy?Vl)+Ms!{J8JEaqm+mtq4JP_cTSCelApLP5n)f^lo?roXrl+IoK7xgu1aUSMeg_Pt5)UOjSmECU_12yyKa0q&1ZgHjh=ARK}#4~?OZt!PnMVzjQAddIzjiEtc?^i{-I`U;|k<T78weG4?8&nGc`b$agfmHeW<vN@t<K<aCmr3HT1V6Jo!Cc>}f|CJPA!X#v{xjwzFx)TKrwh+0$KsEPGY51ps`agh_U_m9#l{j6F+NVy|)S3-FnFueVD34A@mqurjXem+>-9#^JHdrW$l%s&Pfb3zFV}?o#hBa#09G_vrVeKK^j|)71vi|8=pltdlN%_Z1By<fBQ3Te&i!ZSgkdu{>SCqYo1_Vh40X{;1&Gssis;EQ(PogO-E^QRQ6LE`dMj`}83FcMDdESLfjPqKkb)qfXQc8dLQHHJP*BVzjg!F503ub<swidS4+9MH`c>`s12%c3OATx9_kR7B|_}n6_+ZhQ=>l0VNrdNdZYi0;xODy@JnwHrK<M}y)<ORN+ad3Qh6{9IQVPcrCV3mSk^iXAS(*$7jGG^pHQ+&?;4>g=XLz0^r<0hz4*ItNzFLA++W4GcvpX9}W2N&vHmq`CBmUJ<_>j-mP3w?mzPzjre>?WZ!N>Id;BoFA>9Juze-{_tHO#VC<Dq&7Eb5+C;@j-ZjQj&(4v;5J3l;bFKgi}@nw7nE3EV5OhN^Vf@gU|alNuK?NiC?J!`)ebqY{xa4_fKAZ2Z|(8L21K1CeK$Argu=z5B3rQjzsF%LLz1L9<K%g-Kq=Wd{J9*S702v7L)q!xUzm_@820)MEo0L!W38hL#>Eaz>R2_s{+tA9H8Nna>kV}xXO@vG~(K2Y(2#CVG(Li5_1sAr3L=L5DHQXW0tctCE$Mq_wYI7Gr}s~ej-;qCgb=xNTU`Q2}|mT^QofM!9OvOht{UNOjtx|3>&LK5Y1ja(x^empe`>GS0afx_!p6z5ofr<DsFt~Rp2`oIS+;aso4{ZODQiAWM_eIqvjmMSd;6f+j@m85Rr&h*Yzw2akRY3^6N6gNDg~@D9DG)?6s$Gq@Z%|;_|vGLz&v+iI3K&cA2t1=A&sYsFlopTL5$eZg#0z9sBtY?r8a5=RQFJm`Y@Xgv#r9-wobhj*;KmC}}0XoIL)ZM292XAUgboU1WWnv;q%h{&r1AHMou{hWDxG=8h6~PE~N+xR0AdMkqt}r<gWtsX2WCBzgY8bK|)%_tc0y76s4s3sF4kNP3QGO~oo=Eyys!u#CrkwSn3ZeR_mQIU=`}Hc(hXb9$I}{m7It1e=jf@$#}fNfq#OkK%@QwIbe+MPS3jwdvYzFWn*eaxP5vowKEiO!=-9*6pX%Z>a@aw($nP1oTybSr+WhYE4qi82j%O4CJ%8J`dj9aJ;B3kHrqR4TVpSc6DqcrFDnA@s_7-?S8U5Uv#fKENuQqgq5$kKjyEr%UAO*R>jF+m~ly7d-?GpX#Wuzf)u1B0_k!W)}|6=yG3}(wkR^`GJXz)*nB*eibaZ#2$YtjfyFreMd*wUk~{=p)XURrSemeFua)@&N}BMO6d52mq};=`5C#^vE=9AK7>8#Oe9x2Va11W}rA2c-;FW854?04(-Zux<t`V_IL`fR{pd;u6bxSi5^57{X2qQL^R?ga2xm&Eo1k#<m{j5Wcio8nIwwUC85q^<o?)g0<__iS@8Q)IIQM}}t?Pr>a8)UCKekUNUgXJ>z$AhSlB{vWKK;=LK_j)`phjfK%sYyLC0PfH6yw72x*~QK2g(DLWO%r3#rww+j>#yWTfZZS<ZNc)r(qO5H*inIc1Ap-TT*y)T$*Tlbg1^UGStaK)gP;(d5wZ-161a*+FIMmejhWd@m%o>yLGu?~cxm|1U3re(1oN}F{-!GR8yQXED)kJo-Fn%cs6@fo<5FeQT9EoT4a9D653;<O->BI}3iZE_xfpBA9Mgr!uvIL4Ti7`dYiSrKGUDy+VJq`y!@LF#d?o}lSalTcxX7GEgGDo4ZYWwD#0U&?4F^oX{&G4qNu6hzL)g6^Fj4ED<oys)zV!PP_AJKH>&y(DZpQ5Go^?kr2d|<dh)F~@!x0(FxI_dfd-GO`*%d0WbH4ei@H+^^6aDEo7#xfd6(a}xlh_H6l-d?&8>@uv-hybJIHxGA|0zojc1x;e>~@%`eRmqrAU-YJc2xX^#`i@C2WHJ3S~sOe0~D=vbv~J-RyDKZTCj==rDRFU(^FaGhSXpa8|Tw}{$=D3B&3JC__95c5Nm?&P!r;LxK;_PQke$zB4D0Em%?MS^sR}ymAIEBmxOH{{<!_Ox1$;#8sKR<E>_G(^+ag<(3Dd1&LALT&VDp)6m$Ln;Vbw)kaW!{_3DY27e+XnK-U#2Wv{s7=3Ul<T+OjqEuZqh82)2rWP*cMDb*xs6&#bPIpVFM1ZfxV06u^}DqHjDE?D2WDPph9B%!*NNRN7IqjN>f5zZ<D53d}BKad_Bd}mv>by8+-dxW!-Md!|St^YAG#I$84g~`9P9OqG9NOjaI6izZ`*7#In%{U}U4f$<TvXy=pfh3_gqxWqT_ps{Nr2Eh+tN=jn<GDAaD%9u!scd19K_l18iv6UPkZ{Kg?)v6`t1PIQAO*D&rFHf|Uqqn`{r6YBe3x1=z`K`^=@1x8&f55!Z>$sqrlp^E^lf;!FD1z{s*$`%29BiotgUV>kB3fJsQ(|?E^|WEL7vbkz7rG!hYBWDyB||(0MC&6NuZ7f7o;mXK%WouGz9G}dbUU*OHcseIEH`GU9~Oq8xb_%4J;L_Ma3cXmAL;G6z#3azSj(_O0g`iwFit&Q@sPB#d=5i-!8eth!XBT?2_^qNnI7J1t645=!5W(lyKCKpq2xj23HPJJeb`z_Yd47B23x(CYT+O7hG%oc4H8@bn^zJw~vVyct}}_f@LOJ7pO+ahyqdPj$+(K)i(ecnQVcYA930oO!2ILq{}!-$0GJ2*WM5Aq&<ruU{DgfdeFG6V59V5Z+SPJN(3wa4T3;vVjm6LD|gt=atn?60REPdjAE99!URZb;xS+>eFY@qH`z{bvS>i(`g4SwUVHjaV1u4KBq`@$bL-nw7#leLkqy=a^ag)&Gdi!A^KQ#&w+N}j3EKa_^}y%`YkwxG3+t2}IZgN>IvwNDl4ISI2P1Qzs*f>|vO;{}A`GTZ@7M*tFb>cdVqejMtNC`^UyndKr`qIl>&#BZ3RL%*8;4iQK-UcdveCrhw>1;D;u0JeBag{aJOEIVBCXLgBi}JwMMpkM<nx+oDO1KF-)HKM6aU9R<r(+`d~B(Du76^ret<NmE#wx23*ZH|@)wr?d>u_+8sD2qYAVGZSXt}u7&<_F&*U-Q(Ip+s)hyV&*N1GWi#%$)vn;ij8+r#x)d-kcJ@w?X`I)$5sQ~x!pmU7RLuwb%8ICkiQi>tU&pb#EG09_b%R#Qi44;hVcn{Y@MbdW2bovOd7Xs*N3Hyv#2cnm-7_pn_Naa7PJTDMjQj8kH$4t2{jX8<Q51ADP9yoPbB2<+1Xo<ex&x5gAvjj|jB})dM=m|6WRkVV0`o2;_<`wpH-W9OU?Gd69NORG@T84aXP(C~^4^U`{)}X4=!ze_EBNQ5TV-wCLk!@dqyotOGLx}qSP*6ZX5pAi30^!j<>RzGf5lhNh<$}xMA7FJewYw*`)bKiU)sj53sHr7xwmtb&ea#<vLAjA4IUAjRKc6*Y;dFv~D;?c~{6uZq^p_n{Mugqd3bGQ9mmjXz)yK)7OOILp%>BBu4r$hQrj3>j+;qrB3DgxG$u+GJEGfBqRv3s^?2%hiX0Uh=aAJ;NkO<JhhCR!$QM!2uYE2I@Pk!(QG%QFkP2JIh4}Y)rvf5^l^w-e?Aogm175f%UMHW-IaT0!pcWFm+JplzB=P%~#=I4iupME=Nv7{HF#r6Xblyj*ukpETngcWkkm}jKS$t`WxpFHlI%ui&C1gz~q9;a{=qojS@Xma;VLT<7l*bMej!X6{QDj}r4Psn+cA{wOp9hitg_}K+qH})r*^~_>Rbnzug`k>awbo)AFkhWa_$6kp`pBR99m@N0_a%w;>UyozdHl~~g0}@O@!tpKDm_vCacFg@d3TO7s)@LU@9%y_7g_3<G@C_K~w}9hpqYg7e4jS2lmw_mRFn%Fg`U&}i&3y|K#3Au%X_~+kFy;u|WStaN&nKhtC{c}d8Bkp`Q*^sQu)}tJb|L=ZD35DXFxw2+Ph?i#j#B1;8b2YxdE2utnQ5M=(^uHR8HmbY22Is}1C$ylZ(xUgldyIG&Q}=_?h!D5kV?LTQ};5M*esw8=zBa110V$OMeHAgGH?A6HmHWOm40+7>6Mc+%k8Vh8I>@`L`&r<x{BiWisg^o){<}vq@|7ByCPCj+jj!qi-<jka-@)-3K&i0RHkvF$mLrAm$5x<F<=5qML)y4tQ&8SYtSH}QnRC+5}}Fv$Q)po{i-pVPz3lx3DE9YtZ26*0u_CVG}&Mo4RMhRwiygZk1*vt!h_Od>4QP3ej`|(FjyL(20bs3qoAn=qZ^AHvmcx%b3VC(wd^u}X7w`j0Ec2M<_M?}s-0j(U^rhIu+kJC_x+Yyqv`v--hnJlo5m_WkN`t3s{uS1Vn3cVF})O6UraFfV_ldQXvmmiUs024_XmhwlSqpcBl#rot69BmfB;s2rgl`g<I!8p6LgE=!DDgkHA6Gip^Ih*ElYx8+<msnOyx?c$81;U5}%@-B$A+Ga?M`b9bTkc*R@NdukH6uT>OC>ksDls|MM_3xgX1|ng2P(9M}NDtF4z=7c<w_2r!?!0x%R|(dpGg(nx)*K%-lgDwc-x3@FVmgOfOh;e2OK_V5wZ-vr@prv}H!XFVDzf}A*T6u?1(f@bDO5f8Z{5Is#~?5kx$Wl|+7Y_9qrG}0b#5<_wkgoek!w?3tw^~e!*jT!giWXu40|G`++Dz((ksGb9N-{D<eWM;lUtZxI>;5>#(SZVZmab1WMV?5Nvg37zHB$Wo`O(CWS-+HA?!5;RoLB8)IE3XQ(?rQHZ#jjKU{K6KxTXAHGZ%JS2hF#FV!n?ZGoNS9RyM%{_RP3VJpNBW#u89Z23JDOsW-BR4s(e8U0y4F4MLSp-JWjL8S^S}8@|6)5+G~a6;vY#WZdY3xsyH&CL&S^$C5<nBMalk3MpPbbOqhp%M5wB3U7jL4C;!lxIGs!u6{lI(8u0HmHo@V66HYjLG@@WFDaqA?7(>(8$>6f#c}`xBtxZ@{<JgE?pTS}?^oHskYcwFf15tNwniLHZ+8>27(ZrfB2a#PO_c@53=EyJLiR5Jz(r_b*b{E--=gyh)N_s=v3<08tO*gUtAM<<mHjxdGa_KbiV>cu%KB<Ex;2f5d2#8z<k_?i$wUC6j^+jL+!=X9K)*#FI;VcaIF~OH+eVzcKR6!~ucRgwM^plPkm1y5b-{=lRR)WY90#d=QmoR{n7uNNWTl0{Z(B3TpJmnLA?u(Krx-X}gWFrK=td@^#;FuFGsbtj|P8C(-5Vi}{tb<(uqCf3*$*7qTaWapSCvbxnDxWg30&o=U`*szb@lQ#nM1j1We~2A`xN$?+_Sts?++z8I(Eh%w1iLc3BK6x{Zj#IjnbTLzEeNzsT1CN<HV}18jq&C*P7gt**eNp-S)^bQdV?0xzyawrP9|e*c(@3D4aO>3UfbY&d?}+@=Oca;#VSI@%gOT&{lwCay|Q6Q^T82iLurQd)#o3>CGiBbT26}dbw$cBm-=Lbl%Ll!_=NWr?7iOo4&z6bH#><zKuuf0PSdnQB(Jwx8IUB@J=h9ygb1!_UNcc*`wM0ifU`dDPsq27ox=Ski0Cg$m~??LnLIL93^>r$!0yoL#|W3Ff5}!yXV!2KTF=@2#{qo&hyMOfGl3k<S=C08VJ0p2YZ0jB%QbI-wuDN42geuI$VgX;9=`y6LcqF;7@22fe;Mm!MB_sO$zF}qP<v5!o#l(jr|s(BwI+ZAd(vroIQ$4?AG-<miJU5A&>Q*Z0_bFlE3^=|B0qddYKxe)yr`%bi)RLl=EGQj!<1zQ_G#L<cI}(|zFRov9>#5nd?dW$Kb|bPwmneHi0sC=#w;`%jhiPt)dleraKM`J&D;F1hSnz?!j<p5&d8)H0gF-4rGc7|^rRwT6Ax140k;BZ=>q%cC@Sgv21N=Ec%CUL(n9q#n|IXLWo7z3lK?SNSkK;#I^d11<kURVl8P;O!Q*(hzwh9;JXZ7}r*fl9pW_INEhOtB?u$XPl6%h}r*UG6D8i?8+MG#YpISlTuPVXn&F}T3hLdV7h5nW^R7pdh(um~u4pD$Bvf;*vS;aaUEwk-(55sN|mNdZ9y#XP#yisxa-#MG?7|XE`z!>T|m~|zcg}s&SRCvf~He|j?d*tH6ZSAp7?ME0Z!g{VqU#k+f_3<(Q2fVe=NS{UfZYK;`nrxfm+%LorDN}|TBvN)+O^P#NnwBKPs;=gvX}EX50}ytmLEXGywHfJvGzBVp%b@Zf&_Y%U{5&ZivJNhY=`dHmAiTvGie^~;IUv=3(TbcOIYOhqP}p^jIt1thP!<tP!Pd`1li+3OJM;b5nj_#INLs0b_2^2JKE994BAGPcn5}oq35jnxTpCq6SdgX~+|+#usD8vh@V_B3+VC%7M`*o-_7GSb$3M`L3>t>s;e`N=^#R+J%r1geZoMsCuj`n?AW;HA7&7G$p`rEh)C82n6el_Gjs6_n#P1ycNidzvdG~}x5yAZgbakm>-4w&r39j;w*CW4D|04tt7tC?t@}4t;xP&ePG#Da+9=zKDZq=#m>ROAQ14!&Oj+TGr%F{k!Ea{TII^)s2=(b&ISE%!S>1*)8cZ8s??F~~rw3vd&0z*@9=+e}kasZ|*CoMpEYxKGPoN(jt@?~2)0yHEu0`L^1%$r@uZn2v7*|YiZS33W|3gT6*=Qv=;=Ly8N^38xsmnbm`&v%zlAzV;Dkx?*4TvFOF6=$nFk&SV<Y?#4MBhVwV#X=R~mK-+J%h6zoc!v$X@WCYJg(awX3!ZKu!(|=UpxDC4LRj0L#bY5L->O@RPWV%>B`^ikw%UP#<>^;2<}!?oeZ>elVEq42kenwd&O-0km*xuA!W{%LH%>%};d+Gy+`gZ;C|N1%1^g*hb&E_f-^ooVx;V$j`nS>+<K|YlnJC6^xAbUnZ$aO>z_TC`?pbU(HXh;ssO(vK5&+KxX!8cDcgHJ%QbpCmjB?}D_YCJ_PRPFdjcS=VqbQ4@Z}a`V?`n1qz9-GC-AJ~)jX@cv(?`wC1DRq3zLrNqvp)Mt-Zj5uO)sUIJ9LNiwGM}*5I+DNk@Lx)DgK5dkmVqjf}Ort(Bfvr%G4kft6_-DzqeXB`r=1|%<Yd_EH2ZXCD>dORS_EadNib?_51~G1M1F!RW@(TIMb+a^eO=fCB4u|Xkai5+0V#cO<2xgotZi(pTW9iCU5GH*7EV)>0Oh)ptT@~<?LVt`%mCMMDw;SL#Ooekgp!T&LyNP3t=Ar_dZY(xUsCd;Q)O@I&u~>W~HDpkdE*THhzbP<P+0!R|5yG=Qqqn)k`EIc_Vg~T;d0Dq@{ce(R~Hn>q-t%(Ih#3t7tW#l+B8Iw59646s|57L!o8@femU$XlZ4t9xdmzd;y78<j#S#SEaT)ghX5)cq=#hq6;*vbK%GSC|K-x(v;J)l3_DVZKGdQ+>D8deO6sBlqfKtG)Y!jb9tS!|DP@O1stCD`T2~ZTLOxYFihh{b4@T<dq-DZbr=KLCp2Fx<(rBVxwbSIf?we(X9}`76Bi2|!}q&fm7g-n`yq)+dw=wz6@nOG03*KCn#Hjmnco2IA;kb>jh7@HtoEJQbZdRCm|)F%YcMS8#>UC~S>6L(P4cMIY%D#FGvf2ckELy3!Zb$4BM!@csI?Db*<#X2oz$fsut9<jczGbSBv_irn`d`@D>Kc2*B4~_6L~*6*ZHzv`D+ZL+}K}iQ`Z}ulK*RvMAC#pIR&+5G=5!w%7*0%i#2IQ^FW?Ns%hGps<&Q$M0vHbi7!t$(@C<DDSW_%VM{z#=xBMD(ALdLRoo6AwgxR$LoD$_=NLWaN11?od++nAMT74ShAXpTH}zHK94xTI?m9<!LAP|(K&XHr4_?suS7Izt6R*$^*QaW|COHMaN-ul1x%TL}@2fN2+<y?V(C-cfCVxQh0y+BYcT%!6561S4JyJ9{>A|YYPxs(NDJ@0%XOrJ*Q;;e##k5#n#2n2tt0uYU$pNt0<#<IZVN$Q|l5f&aLlEmW5E2dhKuaAxu=9yPFBND+;j?zO6fJ0o`9S%0^0D9T5L^P;vAJ>XtD~s_Pv}s@msms!My(CAYW8oOnI{j8V)R7k0HF>h8jo5Lp8|De7<!#XD5X70*{f?w2;sxjkA&4eMXI%|D+s;lZqrTCpvI~6=B$0fv;60~CKFfFahssNb&8u^E6s_kc34v$n;>R^j~<Pgl$@h~gB`T#18I;`mez>lBIt>k913Iay<w+Y3uv-hnhg*3wcTwX;7Wgt4um~A1!y6H(JdT33?k?#*>xZk7GLFhLn7X41zeK&x&ZL%?5Iv1-_nqt<ejC3y8zbXyonoh%zj6*qN-%!<g0Rmrv0RJ2aLWW1g-}<51O@8)+Dfcw0YrEr3*UTb`ek6Q$UC3@UWN^t}@kqXIahjf-V0hZhj4%X*wC>IBf=d!}FU_dlTeVCxZM_UjY2ux<B*5PX<HjlBk9#36%1`TvkkR#TIBf&UZARW`8y`<rBjsF2<PMmX*2*l9@N-ljW^Q7~=`LN^2Q^Z)xCAA<@8JwmJm<f4^~`A&KASRH&RN$a+B80ssoYPAdl+V11#^dqNYB3nBNejD9=&E7o7&6&UIlZO<SSvYQ*idoPAIU!D{bcaUoh$B~h-roOlyz9o9C{D?jQxCrLAxLP+~?76+f3u&)L?`$u!ECIjl)g_Z^FJ8ef68FB--u}5C>om`#;@NxueYKYXM6cj79{2ThUI#+2zAGmts@b*SAk%^sT06dD6XAf_`2V`olqOf^VkSeH6<6P?=TlZ-MIcQ{F=!y|c5ojcmm(wY8o#nmfrdL|6R3nhDg!g`h5sL|vY!9^l@;LqqD2YV;;nj5kC@2~D3{cIBv$+K6MK%4B`$L>T~AO9m4Vm)c2DA=7D^0=>v+CY^rn(_zB<-G#_5R1M;7kP*4=!Xm~oUtANT<-FB3#nNDV;{)!5KSGD(MklOjZ>*qXbF#GVg{#hrz?m#K7vIewS8yJD5N+87@g6ZH{`6*9el4IVdt6I`Y?p~|J+h<N645x=?%85!0JdD&5+&u2>qh=KQ=Pbt*zT!72Exih>Ztph`5bz#`xMc>Whh8-ZyoR|s4-$<itLOu%iou;*yJYB`-#zl;?J<RzdIE!UK+?XfCqClT|W^*^EudRYV1zhSI#7+Z+dG<lRZv)yBH-T%Jj9<?5XPQeIFmN%&UY{VUvyo3T@c}VqnbcJB{<%B%=mF7#7Y<D5R@YI;UsK&@Qz&pXORJY(o~|(WNb-M2?!ihKy^c@?jCPazh3Ivz8(tfk?z%8fit2{nwQ;Jm=1i<scciLbyaI~^X4bF6rP%x&9Pm(Bgkmpwq7~h|MKp@z_k;Cs764iT2u6+PLHv_uRrXSN`gFVO=IZ!{Z3FG6MmCbqQ}el6d2-0(TPtf0dt;={QMnnBqq9$}o?vEC>WfJ%E?AF{RBK}JdPIND+jFXA66Zw~5z~#IHPbc59y;9tt^VTUYB<)9yataTeX%960G1Rbl&5DYW={ow4PJ;tZpIIaO#7eD#POS9U*e&-+$U>thy|snSx=NLf)2}e(BG&BvE04p&{Ak9srX;T<sYfV_E#YRuO~M-@=NsC8dGcaQ4vhjt;@{5CRfo+%@_)Z>SvYag-v<?vYZUY5WsT9Lq=_$!4Vel%eAcsHe4thA5SW<|DVxJ)6Ypik#<@@B;<x--754agI6t68ZZdIAd3;w<J6K7@Jf)sOEQjqIZ{#C1GYy&%e6*w_a6ZCOuvuRisI6UsmMr|<Vy{uoQm+W-*xm2lZDT%ihjtCrw4jZZ?RHx&}5k#z6P80?=w*Kv~eyeZZNgQi()P@J;@8`>vMF9I#(@K>wkMvqrudLI?Y!ST|pCjYD5%R)g=%rbPu{m9@Nb`76?9VJb2zXL$y4I`+RM_c;S3m^lkaHE4bUw7BVK<1BB1hT%y4@U1=TzR?y2k!1m*GzLpdfb3u^4MirT;I_KKI_(_v;`+EddSenHP_L4}}-wGwQgpymF_@g2Kh5x)!0_BYMA52_u%skL)-Xi}0G=1Sn7{>pj%9~<qL0-2}y7{+tBpQlwq<C01<&IRqmCDrKz@a>H!HdVAK?MTh&m5#BnBiRo*kY?H>Ko=Tx6FPj=`I>uIY^Q#-Z&~?o{2SyipJ%kx<?%)<)8RHp1E_6wEU?@Pts`ArYQscg4k!2@7%vuu2C<aYCURR4QCVrG)*9G-sDukJ{1PKRLcb(@lMu!p^?MfH-Q$2DkoqKdJ+?g)R^lO2#>gA$%Qm2o#ghJv2=Jtwlff7^Q#e0F#88$w`?VexoDJX-@xrW?+0KKmjIyQS~$O=nYX_y+OSYoCvo@q!Hrj|A_9U+?iSqJTRTLyJB5XNVjgXG#OYMq9m9rTP1@}a!o?j;o<<rJ@~P9Tw$lFBvz;7)COS(qMz8#M_?;;a^eswGAu+UCx4BjC{h}s|au|TvBpRyjwTpzwe13_Z0H9q_iRH7nmU#MaAp;O$2Z2u(Anhn|KcoMx`bj32{2o)T&|-zlw~HQ|Ao-gxT`buH0Z$#cr<}YndkAw@6%k%fm@4PP-zMX~AyOL-bU1l!o!D>F9#;GKH}nKp-?RulI8s|xE7OQswctAkYH*XytSH6Ekp$D&^`5*izr(FPXcQ|oHywTmDLKya$RxtZ4=PQPX*3WgQ%q?D*yk3N^W}hyGi+1wPb*7rgahVTK3{il`0O!x&yQOeL){r>@OrXJM(MG{RxX7Z3D)y=E6@j%P6K^Yv;ilJ_=FAVQxG&KXQAVikF2h}?$=PuP=QzJL*>N1&<_dkDKtB9sfB^*P@gxp>_nu5i^w2If?(>r;iDy(N`Ee)n?CSj38YDKCkEHF>L2KF#NV3NLgU?Rrom40SLf@x8`K)If^?zeqPg+R!oYy|lNUs^(mZ8~8SFHHXn`sBa@*MbmM>cil^-Jw5}%~vKRWL9fm-U3YvgNd&xVB~dD;uan5=_&hTD!gVxXw-ry_~OrGJ@m^DY9a3ecI;M)o+kG1}KIsV9dH$&JU>`BpM9en3pklahWUH8W2bG;{;*FKxneI5OZzME+!?pwsLxcZ4cf!0tOY6~ypx3KFdU>%%embrY$~Wl!w>>2GeyDe+QewmpQ?Wj<ZyCp@kowz(!<%Q8q&{^-Fm>4VN>=b;hP&Mi~_z5-M{9F>wk8>=lqM{l+OW-K{Y-HR?u^!*AA>mCIS-DY)tbddFyWkJQSsW#89C;d&~v_H~<Tj;Y!9(-~J9&;jNa$6k+3g)Z!k|4yi3WO6vE}(^0NRSm^74RhQlX5!=>dA)maDEQEVuj}>D<Jy|+HAk`*PzJ+CgC#dUtfcBb`JTW7#Shx<DpjPVfcT|<9Bt>@d~Up6yTFl$yVkKN90lr$l+0ynGXvPM9jHr^8~}_R4@!e8B$!iw!Z-!AKJvDcjd0L_zeHARm^8JAk=Fn_&Ze&vSuhp8}4Z@u#MC%y;`&CM?av>22n=VMIJ0d-2s&)#B`rK)KCmTRCnmsLR$tP7s!^Ra64JTifI%8X&#SbZ8!x=aai_r;EYR(Zfes&Wc9K=`R)9!Wbjodad=mY$gn<{;pmYJ@@d~I%ALJtc<eQPO8Vq0M`m9t5%DOm4ZZY?>8~E+z3g~=E!c0rac5#JcyJ2rQDX1(gswa3V_F>of9uN(Q}9yw|A%;rYrpgrr*?-w1^f`m>}WCvegv>bH*jj#>-uJS%D~|bo@7;yB36O|<l{Zjh!g)*CzHJv3gox6kU=AF4<a2=BsZcO+eo~8Q}q;+WL-gYXUO2$VW_ax)WZtSN=9eCANNL*rgH)3l+i0Pbzqr2jn_X)f~NtKPN5FPe1Nz=_fNmCGF_RDGrudTF~U?ey^$@DDQxj!Ba6|brUO$O>EO)AOE}*7YDLJf^-rBgs{Cn2avvXZpQsvTMNS(tVB)KdDz{J1IL3wpC2g4v5B*G?;tH-&G`CCL5Vbuk#KOd6^VMkHLwbi=gCN_SPLv64S0YKrLqQID&V|W$#fubQ)t!j-I_2p?`1}Fuehjmr|L!WLzW59iqwjU<YcK6Q0%KolLyu){1@wl{_fR}QM|(I$k5i!0)PxNZz&Jh$&?G9aS+^C0#`FJ%DTN7OaFks8zoqkAPMFnXN72y_>|dYBw6-_E6$&h6VBaJFUr7KW6I7ww9Ph(+gbC(#>(J3g()yjj+@^md6tS?Z_8n}^8@DqhOnBs0-pLyX`f$Pp@wMJTCVnCfZE*QC(p`R<3t4R;vT9Gd0F2Zc)VDk42k1e9^L&KIez`(->pD-SO}R7AZM7?n-sW*^(uSS=2b*W-sG#dmvHnkr6o<J2-UBn@a#z(ZgzIyc>Qb;ruYKK8|KH5LvjOw}z<krgtXFm7CQTvM?knPiIoLAy2ad3>D%Mp&Wie{v%sg3FUN`;6i{#Y&dmu`Oj6^7Kio<cBVmv>B7k(pxa|LZgi)^xLy7PGORr_}-M5+P=>J9jp0H6k#%F!s@@l}+9H$CY~#?mSX$;fQb#t!U%s9+e~BV}-SHUTZtN&P~-KgfKNhrJcd<DbAx;Z4(}e3dwbppe|nV;$@RvqYIf8hdX9xf#ybB4ojis?H)$OgJ^V0lI@+a>+0#@CXvbxq@^L98C?at?IN&=b}<{_R^PNW+Y+6ETpKb;BgWr3CE)`7LEfi#v2MkGe2kgfq>n;*XTIs$`LSZn5nl57bkG!vL{?kMCdlLb7`q?Y{EjLqbyR?C6i^TnBQ^dWAM9Ot{)9ak+aH{A8GN!+OleH6e*%?`*&X{P^x_SsZ9z{$W_Ht4(LAoBkCkvuan#BL`GRbNzof=?iT*2^bJhZWh$e19eLRfB(t(!#50TQ!4Xpd$7KECMHdBa1}K(R6>&0nT7BY$>`BbM&`@+IZafiqb}o({O;TKu>2J~){?p|;<SnAD8B%=H+Ia$%q*h-8t(hM`rhXh+$~ZO@W5uc6eG_BVa{Cv3B>5+<w^ZVN^&iS6BO#S^hq)+qt2Zxz)HO@w=yu#<-{}lotVlU&rV3dA1)-F|AdrnZZcKFdkXBKriI0COONWg!b@}d~e8Cx>K1YhTb2&8exP()2`D4;$1yv#a6cbGmQat@sjFQen!N152jbDC}Hh!U0g&-E?!WTcRrFEOeTViIRjQ=*oQ)&U^HIM)RAFjo<i$(L%1p6g?o>yO<w-fcT|Ks-u?0|2AHVB6yM1oIqVeff*xWwA)`6Ee69b(d}5IQ50_<<NL2SByn{1sIB!Ji`LBgshU8=aRlXy!`I>pn%rP3Z~4X(5;1#S_|f!;jU#e7PK7cg%-`8)@TiKOm6O;>Q%iPKIh%hc#8fk?9*Cu9h|YjZXhuVo%|2rBCM$Jg0e=-)XP8KZEOGfDwIfN^LVno_<~kd$4xf6UpWFmCpQKs?Q0i|0iWU)&$T`Nm)J<CoVZw3Kj}Tt<1S{Ect;$s`$?>nQ`W5O2tbSO82!pt#(gQ6kzb^LDLVasnyrhjp#CK$<!=_12nD-zTRsxzk$K=;q=4sc)~FyLo#wpF|8$PsKu2&?{BubTp}ZjTc+1DKFJd|U`08zoz}Si$s7pMoX32F#X>-h>iyuRV&y>gjyt*cdi=%p<&#eUqFLG3Xl+s#mI^>ttb%N+NB}Cl%!B;}UjxD1+RCZbscBC2P*ZwJJxOeTV0gZ^K+$T)1>21XPF)d`g?2%>Mu2V81(8h-gHL03ucPnkF#l8rO=v_}T0NVB01{90h-x4&MfZQWjHPF_I<&F*k{IN>Vpqp~AzY8SV-;~RIN=p$O)x9AWc(1A-63#l(;snDT;9H0mf%v+8><4MT+gm6sIoo#RAJ#nCA0z3_hgltwLtvxP-j*~F;+Z6X7#Gyh6L80$G5i5w9XLPe?v1~!XfcBA#q+G%KP)+Rs(H^_Ed?=Z`|Qv!c)7wz6ug5&>)5D9%`$Xx6>84rp^6-ykJbvwyD5c%{CB~Uu1$TxO>1m1$Ck)HYeCA-pc_zu|C=pJdz9y)n*$N)e#2YF;x1ALDp2Y-mgIX+C@2o-N!>N%|JQE3i4sc;m2IEhdrJr83^K=FyEe6H}V+eYf!gWfwFPKcGRu;VK7bFW)QT-yKk>zyW&#gZo--MeL_Nx#tB?-?=g{G1x%Kamk@Z1?u;mUgO<OMzWxD%hLIIq8fytai?^h*8IA73Bl>&CmgxkDU+m_hLZE}q9`B5iJ@Xe~O#{TRFi(bJU1aUFxPP>jG@v%HV-%Sx@W+}+2JWcD@QxH7A*;bpkR#|?d4bV3&Gu+LcU?#(hCqipD_<qHe+J0n5?W{Lb>}q1<@7J2QgD-pL!i?IU5ed5fgYm^P@ub3`Quua08IKrauQ^oo$?)f!Id|QDFDLdP&S-MwD;@TNPGaX7y>e)DL;T@d>=q;St<+=-jVr=>RvX}#By|0NCqDW;<07d7d9Y3I#2s>m4vDC?Um1+oO8fbauFabf3mn=*AfUXEz=j7I7u)e#9aMJfj)A;|J{*mc?`0DL{D{?I5GY~Lx^9+IZ|)UbHloME_agbcsyN{G3K#NcKRqo)M=y2f`JG7#O?VM2r3xMgy#>2ISEsX3L=2FjTpBzMlBTGpVVGGUm>7}qD-r6E>K&<oYJrx=D4H?zP(BQ)>6dv&76YdCDBYlGpB4R>4%<Pj1RL_1cE4h^1h<PhNuf}yrSH<h10L;>!)ntIa!n+sM}*1ioE&%pjK>O)=uj?^XCk=aXL{^rGnMSaXX=(6Kq_QMEB%sbZ*?kVrzLXQ2KkOnB#gQcIlx_^Ff#Z5G+xZtN=4S%HeG+q&Da7A3Cs=zT*<*FWj>UfqiNgN_;7Q)Dy4QGgLD4P9jVd2Ctr{j2ro7f2?~5tA~oaRU!#lH;=}24qy~D0*sYC<1kv9Am@sZd-W=))mjp9*KxZfC=5_~h+#|@&5+`b-3|rMdRtJhF_@rz(Y-2^GXpDOtOK8;drSKSW;*u~q)ik6cism)yX5nAP=2w?-tDZd+72j<U_&(13iw*bb@5jfZml>HQkdXpR9LuP)AE4~;*Fu<wv53Q<!&%3bVtZ$PUO<A{Zuy9gK_>ghf>^{dxd;f+!<4-hEf&Y1z0-aPfPF`NV?;nH{DEEXb(qK%M|oY*tw(N-|=e3PTu1LGS`rU>pMu%OYOSm!g4uT>AAxK=3Xr)AQYKw%mS|T40LtFHC<lJt7{#5;VeC&p>i7o2)C?PQIYJ^qtT7_FL6x6U^uN0P86z_S`6S|qi{}Xw%0L2%b#u$2-(7D-_Oc*4t9@}<_jU9HT#V$D&}VS0>~5Dv2|S2raSJy;x(W-xK)o+a*c1l>28}PZL@gHWAOGz2}G``O-U9BAConDb*-Ue$XHaAAV9rUmQE5U=^Q!RDMe(9Hq=+38Z<SO>f<f(jEj`Lh{s*OaE(9(U6EvK6R{w8T~=SqmioMz;hWQzzsL#uG#o$BOPHaKJz`V9G17>_zY(X^`$K*dH(xScr<p4>I~-hE5XJ%sB}&exg1M}G#0G~2_vr7Oa3Lf0JYWq+KEo1?A2r%AWCe2Sl^%(tKd_O*XCE0RisL3}UO0kjmI<UtE*ZMpB0tQRNL1K`(y&TbA}Rrj^<kB4j5x!5u1byEK*b@N&Qs2hMg#~EjZPT#+{Kb|S-V^uO@tP=CRP4eNsZkf5rfaJ3&GQe1z5erRh+c0ZUjT41Bf`mE9X4`DtOKMs1ZG}xZ$d${+*bS0xFCu1&~)5FTJpyAKq(c(9Ku^!>p3*fC|wg0=v&1(sF&g`V1!V<84k2hN+ElXH6WP5L22S?yF;OEQYoCBG_DtM%N>(72A@m_o^!~_F-uOgEC#KB1yz+v19fix6a6UF%AL(3})wv0uv|#0s32ZL&`vyDTEzRhE$^(8y;2Cs0gY2*R17o`Z=e-QLbt0lzCo_b}1HSwv!%zBAwEgM;MK<qf~G<I;UZDE;U|S0K2g)ZHSzHSg`{hhvP`1_6HF#=mnz6w_iA>>A?TtLKyK>{4|EgWmIk$`@BDjG}^xys|2QFRWzP9F(nt9oCNAHfJ);k1V8NiY&a?mBg~8=LV>xVoe)Ho4D>D6tX(A|Jf|T8<)WZEpdV6H7D1D`6gLL8_7h}`g|c<dM5AkrjgZ0cqXh~dKSUJeIxF?$A|a*l;%?9MPitm+{9b@S`11)@tY=<V(yGT^_9^nM+$YGoQ#}{l7<-NFLcR>TDZt}gNJc;To4#b`d~a^e*i|4`qzapoXJ=TJCdakFpWsza83R!~@R@Zh@)q@7&<{c!>SmR+^gnVQgoIL(jmIGirwTzDR7j2aI4QUCtG&N)xTvfJjbpk-#H2Y4({+4WwQ<S~<K_v22x6Fw#S&XUl7r(D;3yb|0Ro=Ea;Lng19s%rO;|9{4qLYI+NJxUY%O0x2Vcd98P1>Iporo~WhDG<q)sp@*;C}XXORagc-V%icdeJ=%vHmz+D5irCR#2IeVnmwMX#=bBQE_NGvInX6yp()0w*Qt|2_a<1SQyB3qH1{EZoB)uLpFWMe4JG_-sEy5Vs!M($$kdD}E_GhZ6WR7CdW;(u|S=z!rGIfo0o4I8Imzu9)yZ3D0-@6lPX}12l(Gr!=s;d7LYjWIieMjbXEiC1sG__@@;{BC8&#7JKVYW2CpXN|vgFPLQT@eGN{?uSyi|*A>#~g0=N`mISF`%v`^8UA$Het^9&EfRzm&R9H?gT41tSGU+_)xM|v0_z7aPB?q(bCcBwLo*#^0Y<HO-Bcj`X;vc>FSoAaY(ki4zRN@r9Zl0l=!CqvKId>o21(GTC>K98*o9z71l_XvJxcLa3H`+)6pP|oCqsvGRL_NS=i*N?U4xF}fwpJfdaGAfBgbrRE)Pjo_eW89ro|9X)tT<A#L=A$hJ@fRqVtnlBNG{VhJAF%1S<wKnHP?rx-0@%xp<{^;%26<t5{SQfmBl#6J!T7O+MVCF1r|0ktKieI6nH}3nDmx0z6`KpFjUmL<P~J})vgd0wX;J+d#L#wn*p2wJDCx%l^F^R-9|CAS-NxrC};YTL7e9TJB;Wf8Uc*J-?l^t%;{!8i^Km_p8m(h)%5H<y`&A3f07`%lk3|7QfnBGvPLO8potAGcn(aS(lo;7Cw(~>;D8z*41`qaH1%$|Sy{x=HpK#hfy{k^uNWkDYJxc-lZ%qiYiOj2Lc+6g9*Ybbx#a$@DXhkZBeXroNZ5BaCQMTxvk}329Wk173t=UK9Zn<++^WA(jB->20DI2YgFwHX-VnyuNfXagrw(!)(uo=@tj`09pf&ul5mQd^vE2|qfH7Iw0!FflXu}WE9aG3R45+<vd3P{8)0rTW<t`N~<WxnuM){iAAu|9&ELtn3L`W5gULt%oUI#=%g>cqQX}a=}HG*>Zn^a~$KV?lDLGEDGrrZDoflW<PRwe{FN+FwQ_pV)jWS}#zGuZ9xHA1#Z(`p62Yb@W^Y;`(x%)gM%V<kLBI&9fhclIXE(fcQ|;oPGcyNN{`a6lT#usy{p1gBiKr~o}RpwhF-Y066wv7Y8W#V1694c=b_KpX?&fFi6RBT%@^?Ftl+A`0b3LYd8{ts8iN|Cki;9O(xv@Uq(lnzOV!OpnNPt{50SN2GxfdOJwu)}sm#yWPI?PG8uCXUFb#p;aA=oVrQH*nV+zYy#c+E^x><|MLE<A!XqO%NkLKPckx=Bk2-)Eb`CzKz?CzlX^Y+>dI3Gdi5+eh`Pq3Vo96E8q&kPQ>_k45pM*R2UW6MkGipR@93D1(gT{*mZ^O_Sfec`!!JBJiSt@OJb}U@0IA6|^XB&(&}9lPjzK;l0IuR1UK|nmp6qoji%!4g$UEO_B|kZY)KAS01$8(lUX$C%CfWu}-w&XD$DPYG<v*>bX9ImahTb<$-ln;0?(e;(!-=G3-||BFw)0a|3K?L5yV?_99_yb*F!=G#2r}IoR@WP)E&u*GGbctQPyLYb8bcdCR0msy#3i|D5ekdao9Oj;qP)Gp>jbufuT`5kkPP?^t_DX4hMWs_n$Z}IRch)HP^M0vpW_*<Ss4y|MSw{LlhHQK`KttdDy*5&Iaj37xxfu}nu=PXFw0pay0eJ`Wo8aaeK~rCH&O%0!cyVX0$!i%TS1JCgb|$(OA@Pe)M={~^es--xdRxcUg^nZWo56QnL%D6lx}iy$t&<y-pC37cR~D~{l=!k`1Lr&Ram;C7C0D4ln)l9(G;TGIQbyVV6AF9VQY$15K52Jp8?;Tu-qcJ#En2PR|@MXcM5dAR)_OiqMNQ6Y0<j5WyMDe7{&o|8E*vnAQLh7)LmWvLaGUnY3LaAQ$WkC%#Oua<V;y+vK$1OVP^&X5?<@<+E01-h!j@)TEAKLeUZQ?ISHH=ip)_39NK-AUWT#gd&vMh3Prki2q5d8EiVFgZl?WSlvgMz&Po1gb=@D!xMdd}M34N0uM7;G*~K8c?FHta$z4rgaFC`Ks7TH^{Qy}<nuc|>w2VM!xKekNH9Jj07s2ZW91S+iFqFS<yt$;8-@85!PR6hT4{xn@#H62(EuRroali@~W<mSR+=6o`a4D-P?Q(NUP;F$@YvSdV88Fq!v8nOdp>xg(p;o}W`q-Z=U^()rVu;j&ii=~Dz@7LiWVFXPYqH_McYkq-#-gLGr498*V&tfN%sA$Z_0;zVah~7C_;UnCf6TG3PgaH@q|>;>EAmcIj0T9`F0r%(T@2z!npl=I_Dq~9YH41o5B*1q>v->-FCD<(6;G&3c8-Gp@O>m@;3Q0c3Dx)nVgNquy3}Sl%Qp-!F}h9G?Sg20iG3#NX!A*x;x0Pb=!@51R%35yd(;^ed$Dgb{C8$_#BmNubne%Z8J=AOwRJ+68P<pzclp^fq$Tx64uO7jtT7`n#!p#s@E*QPs2*S!aQ)LtT`J<~sA5a*T;fP=K2;fyGJF`sM79!QU&Kcl)^*`9H~H8j9lVM__&@C!hTu>#>mL7VUD9gkOVNqc{P|)n1oNtQv|HeFgHwwoQoEH6n0&Pw024_U@Wb#9RK@+R^Uc!dk|=?`8kmFa=qfhHTboo!GADxwZg-*=@3;p@%#)@^9_<Y}*wutb-S#QT-a@&1X$BV}mxl9&gJ-S8Hp2TFbKq>-@rF(CxtNKhGmGA)8ph^Ymd&@Y!rd8;cv49n9u_;sDr&?Rj+6JY^h}d22$JO%{5~n_^ahAC8iZfZfzSlgc|-2p1+em{v9(>l9OvfTdHqr{@uI-kD1{0d0t&9}tH}#aU&l&l#qt~SAxYWn;P*h0#A$=!Vwc(BOkh&8N5M{(5X*+Yb!0BC>4`Qnp#NCe>3)q3KX)9}*qm~T-8olYn7S#Vg6elVl7_IS>b}J=@@%S=spHOUwwSYo2&0rwfAGtUVR9|v=<ho&Wa`p>&FZrKtC^_T+xU@kZacTD`ni7-L2gztzGlG(u=|7b>l$dl2c7pv)<Baly+$7qK#6<k0Phej54xw~>WZMQn6vwMFIc)cT4GHea&T{tAC|=3MDHiRZPYYt=L=1ZbXzzm>rsfM_o!sc#sXB=IdZ}yLjvE|ZEgkk0DEsGrD}&_3n(oVlz^EtbA6DoSMUMj(QNMq-Ra;FgZ@YjtPc9+1d;?#5k}EbQUWrr9*;JpfP5h@vBq6*K6IGxF%bty2^x%#|BQLmOP3LyZmiFeECC&ZA;+r1*ZGP!`tQx~8ckP-aUPOWDOO#5MdyJ<$y=fcxIH=eNj)-vM$TA{Bvo_5&8Feu>zM-z^1IC`k7OUQCw@2)XzqYBi<+hhW%bin{tSW^(OM?R6!_R8$4gwsxW+W|F8hdE=~_B`OW<}^$^DB+2VNTzUbZ{OZ4tmEEP&boAWyeUSI8i~Z6-`tZor%WH6m65=4%&9aouG4{^U6M7CcXMEEA4^!AB9Ng>V0xVbwArOSbk&;bsg)f@9-VUjureSX?Gn5$Y0Xozqe!=Y?8?`8!xonr2_2#EnyeU}*3xn-AFec@a*?0-IM5kSMd`+%)C9eUjCUhSoc2!if%sNdKzf%wX*eB6u6)YNwi!!j^F$FNzt*)yq&^G+g_Lrl>1`Ja)nSL1UY%6K$=FU_Zk^u0SgAx+Dk0eqG(sF?AMd^hYJFqpwsRoI|5AJ$FtSrwlr<klP?k3|&}up{w0mvOMh6Wl(~`e+INm7YtFW=UofSGaujF>KC7x6`VkZGS!eK=eV=N@77L^kdk$3x*ee(*dDS}Y=Jvsh*cK}oNj3_>Hd&|B<)o)a?cgY&9<s+3E%1~vKV;z%!s#Q7WR`o5}2T~-V;X*u_7&0h2Rbr4?JpsEwK?5+f!BC!|OmULkHvIG6cs;WJQQK<atEtiy3hm(M}%P%@&<Tg`9#5EK40Xp&ZnS<MWaw&qmeSVEpD&y_fgze5)J^XyBa^Xsgl)+eoMfaN-!jHbVYg7^2}7%xDjeavCk%cOpTY(-oZ^iutr0J|l<rTv}tE1eb~GYG}lm<=FwTj|kg~*N>iH;fM_eT21VZ(`rxr=nv8u-fNkuxX;V?`A4uTJ62}XrcOkM_ONjpQ2s=j3a;wD=}_<{vUgaaqyjuKi8p`S7_XJyEDAvFXj+b6(~#g$?FpSay;{KOUL!~wJ37kS92=a>)A55MfwAO)v-Soqv&^X48%&^l7Jm=_M+E|Q4Pb=VgGYy`sNy~invw}JgRF5Ji=@m63&xm|sr)C*)^y>bY7@=RXoOF8?bAumgsv{z`k$yAoyJgMMHvLwL%7SE6LxBB#i!#X;MsIu;B+)F)#%+WRvyT%AHm0<Kn0oxSD`H?^LB)IlRDGX#Jp%)we4PU3x*pzReWu_!B})hahyD-LfdWQPwvseVU(*BXgUI3fKNy5+Pz%AF_|v|SgPo~S|9YnvI-9y@LRFG_v8$af62d14@!Hj%U!xN6uxEr$z|L<UNegT{H8Uc+>KX&XF=#zSC1TW76AgU`H=EApjSLcrzp(vEWmc$DHrFFn0(>A3Nqy1I~vD>)>JRVVOh(@kZ(=zs#!4U$$wuO>Td#2V|;uddvNs>=4$gXto?NXU~39}1~4!iM)?)kk{b+tYZf8ys(LK$MD>VQ>%zJk<I7vR_j}y%j>$*>U2wSvyc-0dAseERq#Iv3fQf8NxJm`tVCEKc2z{0cxh`5BVr<(1b$D^6jepb+BCKx&Ps2u9R4Ilcxj%SiI+zq200+J&27TiovIA+`D7lok&G}y`VpU8yeNkz$GBVYIsLd;iJVLsVgrIcg8BJsq$r(T@4_#<{iN|Wsw@>wz8bKZMl2cJP!C_Mhf^`9jyU14u><4WQGb+8mH3?_f1r!JUAHIA<BROz4Q@``A<dhICQ#i)+Hg2_7f^X7yt=Yg0>4fT?Nta_w()Xl3>FxJp^Y*H><IXb?(LgH%VPsH8Qys}53hNj+N9I#APf<rxynD4dIW_xcV%sbadMRdX;4jA0tUIn^SMFCwnE`XoOSGc69BT8|t>&)JBQtuP;y?7<B7W?AS?^Om3thGG=-X@=gbC_66JyNX-G`(t6S$tt1ZE9>FG}CEJZQs}*?!MBZxGfrNV6+)SPs@oK6O#}3m)Hyh+J1#5rg$2zy{zQ5X@D3X+qkJC87gzCmBkwI?^7rEe@G{dMNZBsl%KnzBH0bm|_Mw+kOlvBY|KF19d}{41XhM*!c-%>&iRo<+@p#{wL&CD$4ck6oYjVb5%Vb(yBr>pmA<!@rx>y6~_rJp1EmZ0Wg)+uFnmU%RE69L9r<I1*%LOJF6gbaMrCk5+JfRMZaVuZAvpx3-<uI!5~!YWazlm4wJe9oJ0=?s$<dBe3~zlUB2$8v&9$5Y14gL)$w&CF(5<b?ft@^(@<U8!8R>@MH>=!qx%2KL4vCFf}>!r2*E~z`MQL!`=!<Td~B*XM1(*T<e*A|?bNp&&=4PC30HWbAYx<$wa`gQ5l{m366FanF_(g1mH~`wyzllg#K~HlKYWP`LlwAtMo3?i7|S)dA}rCdoQs=biy?LX<CEf@xrH1jXH1^5TbVzCpQvy)Gb9NkF>YvE74C($tS}4FrGM#twj>5JaXgyqvm%@P9Dk+Pbs}3=?V(^<f&@uaEGGG5@j~Q>80Wr?2RC@^5AqmJKyxjErQp9l#5^Jx^lT6WhliscWGdBZSH&GJZT+hJF(&0?JSH0gq6_pj2ax@hPYa2ynQIltj7)voRxmZHU#E$H4&g0~%CN^`U=RfXzExp&H3Jh$9e1Der8UIa=@F`Y6ja@P?$^m0EulTqW0gD#v=BTXLgCL^E3qA3U(7To_2L?}e*7+Wz)8Z)tYAj7mH@bQpHxOOH!+o!(dXZu$BsjBaOaUKB<I!~HGAZo=DV1>ZlE1}m*mO*|DcGzJsEF54-5s9qfet>B`$X9gLd@U_t>(UkQNh3HRu5g4R;yET0QfOf_B31<Ih;1U%Oaa2s-bmy8QY^U+sd5LxykOvn(8ytZ5mHc;m(-z0JqHB1b27MGDNk%QUzO&2u8>B8W{D<A%Xtj%^GbqB|PISEgipm>)NEi>+%Xi3c`Df$;wfI{r1Ku@S=oitjB{1Wq^IAf^i*Fn-3Ns68C%WL&V&{|!S%usbLwl0uBPgn*ndLxjh~8B#y!dpUN-7}}r!62I{(RI5bA5^WE<!N!Y<m9?|KatzKJ@5UU>^haMi_<Cuw=aGVBbycx$=0ZV)E+=v-L6Z2+Yw9&stYW}lINm<pow?K%iq<I}4QyS=1#GbcqM9s_-IZbxAQMJKxT;}E>Jd{PUG0tbluXp??kl1(U;pALJPUE`X>(1M_7gPngqx2C1!kmk^rc0ZYRd)GjRxh5ap6;|hym;p<W`Q=3-GtPK21!5i8j<Fm>x1vSyx&@Lxk0Nfta}P1fUqy#H)^$@Lv19Nji%TyGVaga{P*Wql;hCk=V<JFgoxQ0wA}^!2#SrHH+#K!G4mrbovW#jjT{8Ct4|h(5yam5R|9OS3vcH>u8k#R0pgXR&?nJ!ASvj`o5Kwo}}@@OP<79!B`5Tb)GB<Wseg1n|`e&o}*9P)49<OrCvr<!cArdfTK(fy<KlXOk?a5>#Zk%6xcF*=Ok-$^@12(TO7-~q!<O^aNz`}DDYR+E;f_ICJYJ|gh^H07P>h?heAKXp1g&_$IB1<d0&+@+qtl8i60YTJF~K6q2swvOM8-w3=uN5|A}Tkl8+t;mw~`do_J<KBgU+6jZN6=&SMmU$N@N-Xu592YZ6AJU<eW?y<c^BG~p<}f2r-0`>b0MF&53eZ0CsQ=&wd6biYD`g+tfo(+*JDnlxBkKsr9#GZs9s-44W561$|t#XO|NQ!AA!Qor3kVZ6~+kOYm)a1k1;2J=J4GK93X30Ne!1Tt-Q3%4O#eM$iEFBhx7o7?e9?X0hx1WW95uJRr%QglC1I%tzz&6}Twe>}RFY=$_8Zf>@vOyQuS|7_z8t6I@$DyTdet8|mzWArObW4`en$M9;3e*IX3^5V$J&(Zq_HZ~l<0x~$YdgJiRbQlYJ`><W~2eDkh_KLCFCs(iCQ!$;&Nn^P1)rTgx?>#0ygw$<52futs6gJW)9MzqtrQ>SBW7y}?T&lyk>4Ny=^ZbkxO#89c)9Mb=DPuq}r#Ap({Rn)AoOoSp*E@e_B484sRIzg70`v#59DA+-=e??efQ4iZGKm1^3N){Hu0ndfK7qhG@mv326XNkV3+f3ta`l>x4~=f`dySY}(QJp`D+ti6u>M<AUJ+XNoHlu-Q_(5%%ECu`XF7!bGclbHe8^izp;_;OHXPeI$WjZtDp%3z=th!GjZM=Ji$%;X0RLe9=Y^!E7=`Bw&^^+kH^REFrG0VBl&gs#>+{+h$l|Y-Io5~rLAqzQ3E?n4XsZDv!bUs2SMMom6+Z4){3CELq>kG=f$&eLUIXR_uvVbQ#5C&%68Fq(h;`jRfjvGPC<fUUGHeM_hV-}?_p|WXGJhMQvZr}&291gy-qdN6_`$L+op~WFOW<?-;CWM-8GOX+leA@BQfswq^q#0rYIITLhoVl%-xUP}w1dnJA+btX!iVxJ9F6KHT+7P#c+{dx&wqc*rfWZUmoNbIx`sAsUIOZqJq-Q)0Iu`AXAcqB9_=csVJmY{?fmdL6cKu<B7pGR4~Zj(lK0(+AIk1m*9xL0*V;uv0CxvjhDV<;Laa-wO*ZuwST#~LsC%LJxz^BB?QTAdUveqPv}ERF*x333pkI>jOtNK7lvod5uTF;Nl8M!cKBxi>SO#n1@+bY_pr}GCP=~K;$T<V3tPEN88VRB<SYJ&tC5yP}=7Cth^sQCbJqtQH1QHB-zYN?D4+5BJl4g34+W!wKW969~>pjA9P-37O+TEAfD>o_Lt0bF-#ym3KR5ME?2v(=*<P^WR7!^$zC=&+(wURk6D7KA-@-2c-;~?_EjNp<3t@g>HyS;@+44VBx_{iT-)QA&_-qi>EE7NZ}%_O@KCdC9)2TX6YnZPdcp}jS&c$;aroWL98_(vy1drBu8n=m)kN|L5Pxd8L8?{5ZvK-)S2KZ_$ordF6CmVP%tgyww)&hYSNV=vUFy3-?(_BwLrBCvNTI^jyyuyvL|MZZ|YT{J^fPJKYbVFW`yow5^GAzaM=YoFvFtM2fRk^Gu-s5Snl2M$OhVFa|)Bpd|PQqu%xg}R7WymIlEDhe#}u2+GiPAV*r`6%VY6r0*bu?z{u=;|(VVn#?Z2_z!&=ZX<Y9%M7ym>Wd8fP?yJD-aW{Xw!ey*0M>p0O8fx#H#>&Tmrf)_j-;Nr@)oBdG4zSb+8#doD2FXxEcW~76j+xF4cn(A%0pSG@vbiJFlH29g2O=_c#AA4FPhMkSB~^{!SmQdkPru|CPcLf8S}@Jeva`JArbHu(pep3rM(N)B(cr=GNWdC|ORISg#0*K0N2E?MeusrL+qdfkG~PD|27jO1;!>*u@ZeR!lYtKSrB~hpa~LYRrj>59S0;flUG1Knw-{S3dg<a-Z9Dn8%Nc-s#J<R=vCtKl@l<5<CtAL!lpt{buaW8zFjvJ7HjlS5PNKFswv}1>r|AGju-0Rw0vQPom=HLf%jL=eF)(OqZn1U5_IK;8Om`pFCXEo6sMEG4xY+U@DO9gdvpry~ziO1(f7>S4Kq9bvwU_moE698pKIt)uj|#CPR+}mg~92Y*&rDrp%-#;8+3&{|9*gP2zf}z~Kx$VSJ(V^{@wK#paHl$dfqnY1GK`x1Lc;o;Yx-14>2#QWt|#xI1^dViKxYP#j45FsX7~)EG$W<oH&?EswlOjx`~N4i3Rc2#*!T8TdoH-0BWBb>$UufoAL<L~hY45=_z-EwLN*Zu_RgjHKk0Uos2hpb?zC<Wh!H=|nfR%?jPIoYPge#Y*?X=EESA)YUi?LqIs;6auB@3~#GaquCWVs<RU|m3zRvr80HlItri|JujAaGQRdUBWfLrJD(%LcTjy~48^0YRd8vA=f^0C`qm^{%~CNsIPf)A1x{?4q{Xp&ClWOjaOC6NXq_{LKo#w_uaJQHX4s@}_TgeF;oI9ETu-8OE}BprR$G2HBv?b$Q8!uIWoEE!s{k=41w>CE!pCdmJ)4urdI>`4G2!4Ovv|=MB&xScFGY9ENo!^{nbrXe#ZCptq(;7QIYgqEs}6gWAqeCo9QOc;cA_s>7IO-^?Xkah?d4w!h&)IjkQ<d;(C;F~Aic;<BkMeOD|ZoN5NHi=KTn8}w8T`F?{?%(<7xV%F1?j43{(@;8x<Eiw$#+E1IaO^P>P?|wBQM$Q*PJA$(0`f6Q#%Lw#^#B<lli<sDI4w*~>AUqIIL0M%x3-p<iA&i|NAPQUaNH+iBNxj9U4MF4*%uML@cBX5}!*^2lNdbj=_g?ul#ex%+0?r%PapYuDEivMvtSeJMD&dWozObxgbW97Kt??w{B<IE2{*oc<CI9lKK+YI5;5A0uf9<853y2|J(ik#;(n7wjuE&Y%2Az9f>Zc)7Uz3KiZp(g661?$?O%{m6t|d5~ZX3{`-uRUCm74A~3Twvy+Slbe<L<7g<hP3!)`Y|4(-4ZX+i7Na_J*jFfF%HiQ4qAVv1ve7HJ9JXba^cO1yvg51xUI5Gamn)1P2u)>Zcadcjh|_(kTa(WmoP0q9>h>lIo(RMER{@l=$ES<27<GjJe?2&AVf@P$P*Mn;ch~z^6K!wUshR7lN_MwP`E_9NzDQ~c6XVMP(EJy3Y0=jI!<gVdOH2D!TwX$r!GDXTQMn<W%B!x`F_3h!a&g)*4LRl^uQ&2P3|Uh2`o*^xD5z{$N<@Mw0}Fj7a4-4Xw8OUYOS)-mbk!GU)OxBjNGp~B7(JcJ!p8T>A&5coggoVwW5x8XA^sm-UWb?Uf8#`n0Q4v|Y0cYRDc1r^eC*CVX+8Q*6IOCQ00j&j1Zwr9EJff<hB^mOSYZ{2a;%_X9J^pkl!ZEd9=`!w^*dtkJ-%l*h3Bz+d1fg~FQ}Gh6yz|vmr}|kWs3BsB-D)UjWNcCFv1JO0=NRB0y|k4Tp~?R8LW_t?3pA0D~X&;9^OjRm^aK5mqH&fHgMESW!XyA4}VjA6jY7ffWakF<qwKGl?xyWd)TubAqMT_P2g&SNc8cNC76K1){p-9ShWJhWEpH`RjO94QoE~Bq-t3Ypi6@a-uR%X)pM~fmrJc1PGw@jF@TGU2#A8gRvXI%b+tt2?eWf%S^xFufMgg{OO>Q~sD0?N%bM1rSV*;2s3<Ttv=0h}2M{ca5Oq<S>+`7u(4P+liuwS;14}3rA`_~F<j-l(x@<7>N3DF(Obel^6C|}VY*b3a;23yPBGpMGKKT&}HQ?VC=m1^P^c8^LHjxgJ3Ap!njNtbVQlRIvfPbI>4oJXvZ;(<IkP`tG_)D%LsP|C;ynqa}KMOeU5EuZYp}e;R8Tbg$fQ%t135b_KO#@hfs+i&?P%fdK%cKx+m{7g|K39B^fKvZP61H@~2HgMyDh~Mq2$R_Z5Kt9ZkWd@os+y|G3@x6=tA5A;pz!Emhu9R~AcZ1{lV_GdQXVA|C6fq@P$rW)OgJM*Akp$A4h|AHd6Mm8>1~v<Q+XlcB65pR&Pd%u=bE~A_#)M$e^&<*B0>+T$9J@6gI+@?VRv-yz4s)vgfcF;B>zz=U9-QRKEK^rTwqKp-F3r`lRg*U9gUAV-5gBb!T2A&JHpq~#pq;xvmuo5(dtwFboa5!rjR~#)5S^SdtF~TY#1NySs{$?LHM4W-A_tK-RtSpy^HhRwWTc$+hcs{)Aftqa5{9^u3>b}#g`V`e@^<(TTVIuah!C<kM87@ZgMR2Epl#5*)5&Z|M`AW__Q6)r}Uk>pA^RFno_PTFLs<!PEBOv#X!7FMF30%8rV#QhAr@)UbS(g&NJ(pk21KZ@kPb<WeYd6w#2S^{m?QKwfi&}(d#}&Q4pO@Cl*T1^A6D=vfFfTQKE73)`MOrN(aSzs{>7-5WxV{l1S8{(6PgQ5`UzXO~Min5h4u1fkXrm7;F%w_?&bl_?(2#J%m1EQ~5R}8EOBEaYFg%eEHpUN{`-@XQWX|+5c`rMEIXhWt`IWblM+hbUK~S_oQ_A|Dwlt{^ER3pGybngYT2N!zrJ-2;EI8p`_9ujL^}BG0OJWFDHdPTfWeRy6{#%wnB)*lvZ)Kwn~LUp4GNa&8R@3c`AnH(I!_hG<f0wf+Z*p57Q*43`(gMA*vsh2cpf5DjFUgo&$U+dDaM5J(}*&WQ4W}NUOLsCWD6K&?ORCm}6(X30dZ!$GDbj9))W(T#~O{x}Q(kUu>uFy_?!&+3{&4iiN!;v6Ytf_AA8NdR0yahMA`X!oemH!4M*lzz-fa31a0~`59IYJO6Wc5J8gAK%&G|RaIP(sy4ZVC-94KEDv+tD%y(9NA2ExQ0uv%f(7bFHI*pWsWMw^b97BxE3_?Fm3_x*W&$Vt2G@<rjSY6L9WqH+=sX{GLjO!+@zbHGzO^LNMg)PN*7)Df_;mfj2cfYR><X$1I?Z@7&7v^+DR)=v$Ni<jZr`Uq*bG@KYB)RQ4Z8WYvrv14nGdlMCBjA`xfzW{%N1r2#kxmmyXOz!S#5L(*{kJSB0eZ#Ni?W<qM`&G78XiyZ-uF-sF*e!60%QB&p7ZsH{FvEcFz5!F>h6M-~g4#27f~7i#%oWG(NdeB9e)7m{6bid$1is8Ht;8FakI4N84S6y6CsD@OY6ZdE10;PkGNz65H2e&qbozYff-S2*Ok5SxeHPPII+d9-|Hq%c@JNqzVy1LZVcGf>cX<aY0e+g@bq}s@Bp6X)7oyFe(=p7K185`<O@>&|W-s5OGj(FhPs#1{sUN-RPF(n5&iIIVYFi8{>bF!5!4F`LB^6`&nj!sA>JfPO^K(!4E^$TF3KU8HP|po6<<*9c#v{wH^*zcC&DYGyk5#TCpl<AGHrLep17*k>>)&uX$%X&jnw|71k{ZIqx`Cgy#ZJycydWb3?_l%no0(LR*EXeW3{r<N2(8tY$d=bhD|((?@fqqk(Ops#RR8m^W&CleTSG93C7XDu1ZXNTX&hk`3D|R2yIhZllpeWza&Uj}l{CT*GU+SVMLg7@bFvYwT;3IZgHR$(rgZ#||=IkeY?MVpF?fGc;WOkX?4hINnVaRGCDS!(7E?7Pdbj)GyZ)t^%7TnBWOKCPo{#5@s~2>J#GSXVIZb)S30BXhjquYm_-8>(D63G#X5;m<t`p6m=PAVUIxBCga#->N3nIh)vT*h`IRYW`bWiq(9veuXjc}i~f9K-n3opT0s?{63n>9{yiw&q~u~9LD&J?<5qs@o?sA%Ih+qrtsb1Zu{***mz8Z8bY&cw4anu2F*a;?JF1P^YPI!6tz4gdzPONbTEKvqc#Xm&;n3?Mc!Z9Bvhk-ox1Mc$*tDQ$+E$rK+BP{UvG383zHy;^$M(&6=Yq1%ucM>5O}ev_EaCS)oYTYiFS|bMFdAe?VW)$^ylZdS^JD!mW&;BuI|-8Y_+H}fXRR2|WL(18@2NkYzfF1id`M-pgSELc-u87%xtD6b-)WO%jfS=cLYB^!Of=i6UeN?{4#fFR$FKdrJZ%3}hsW!bVqn(UFDk&-4m~AKdXyT4&f;P>o6UyWtk<B)@KF#5<lKeThVG6;hh`bHUo{tNEw-*0HEk!yb)$Bu==@TvFj>3Np*EYC>CPqd8Okr0xf50qOQ7=(7L}7>VOGw&*;Q3xjm2z%*8--h)~YlJH0)|r%<Q_?QZvm(@ANVjHHa8QBHm@k9!uuJzsIBX!b<~lkj*q2F#Kr@QVT%c2&z)kc1C~(SgD=Bdc0QUw)%zp0wYCn1<|pi(ZTwuAFgJ$5Jcbt5DnuP40LN6xWdjpn0{UiSJegBa{;qhNZVXw3kaYLsUzDtt;^$U`EtoblcOF}o^npg|0d)aC2G~EjmTiGyz*SAxccc)^N0wpt4<UJ6a|_^&FY0K1s_tUmN>(rpyX3)21}>*bXv$13z2G*<hppR%RPNiP8=M|`EuIhavER1-Y?rZExv3LzTovKgTS6Fs`6H-7`Q3Ip-QxhgAt#FH7(>S2P1m+RqT>c8<wkJEQpo$HM&r(JyP><)KcZxPbM?AYVkzC(YiLZqMjyDcvM7^J#>VkAmPCy$V9XUYk4VFUW5T_hw_|5;sFJ=)FeLlhUlN2SP8i%WWe^P_UUx24|RDi8l|-?wN4g?Q*A24XkvrY$!Z5g@et>Z%<?i|oSJ1kqUvfBOkqRXCZTPbcIjwT4f)o}5IOfs>kh-PVm=-$Q?)LNgsPf2;K`DC1!FDE7_7?FrSE+XA4<?hn9@4OIv1Js8X`)6NakRS&T*}T3n^jyxjK7jFm2q27Q2@hH#Hw~`XB4_dHUb$-i%Ie?8*qklEE*uCO-_F&(8e%pU>@HCg-jw-`Y6CmRaOl>z^?G)0#H_<?<1at`KI`4$k-xP1q2>Di&8o+>Ws@8JLVJ!tiEHk%)d9Oy=rgw!d49a&7*cT%(Ss60_*JS|}~rjV;2<sMbZ_3a=YTPI7Zl=d{V4drE)vU&emaEmb$x(jIbAPSkN@ou`h0TE@H3<rWvRhX(*CJW3=MF@^lQxD?~B6$3h?G#gvpTtlvLs1%uMr4axC004tP02mx37)j*Oa4Z&PaU>`o1OkbWiOvK`1D1eDh^Zi)fe0hcI4}qX3Iu~m03J~xKqSfST6Q(}Uc0&9LXr2bP@|GFMpfE|GC)E4>nYoexOzryk<*qbjaowGK$oNNy9mt0s01wkA<4WZ&KkYj=!{*Hw*83g5ioTtW)W=tX{TMY4>M3T=tmdpY3d};y-m_eqFY$2d@y4q5*%=4fRHuR0#)qS-E*y>Nk3{>PS`$(VyOXoM8Zf&0^TCH`21l?+NYf~vpRna+Af4Gq*&loN|h&d@9yWd+1Kn0l`u1Ms6|KWvtrQmq?PGW?H8|)6~Y0x`SKDK-9TP%_>W!bNg!UghCh2_C=8~<R5DHa{sFtzc29F((;w~ac=q?e=s#XT<Wy$7wa-!<NgPe7X?alh!>}SxIMV8&=eamM{>8>BQZ@m|Y5XJy4;~;xT_r>`x)9<Fcb>}lcvlK`4{5po8=pyq$>z&bCzEI<TDn5yl@yNZ)+*G+KpsVri-(s`My|sGiV@-p1J1`M!X17*XmJHvA$&N$mfHYidDh+y{!G1hjckb(q<ckm`fN8Bv$hf&;CD8wvI>7gi0Et1hW#h%_oO1?$>W68Lmq^9AjGIt3UT-hq3kXE^k$QJ!1Jj#KvpDr!Ga{{dpHS5dQ?~jc^NwdDsqn?YujwO?NvIW0(4+hrGwbpst!z8FbaBoaB>r5#~h{u0!L|rp8`)B(_NMT`UFl#xEoyE<Cl^%{mC#1EZ;N1#5r9&dlFX8cj2$cb*TG11c9K|`(lh3k$oAD1O{SEhk#oFkHp$K=>Gm7Qe-bVwIp>ua_G04K920*%}+5C6ZOaK7KE?>vY_%@b~Ow}Ge^Bp?|k&?woS5m&+ROLIDCtYD&uuym}20`U}lM_m{le?u?Gv}%~FgSbCeYuKSem!u${JJaij*r;vS}-%9k^re?Ukwql<1jO=sr?{5V=+Pyw*6uEG#DP*&K7wgeRVul@~(8HIGp%Wen|)WLTMHUt^B97k&5kPl^pL7o`|JYk4*Ep$Y1QNes(y3cWBPyQgB!RqR+L3nrrq7)#|77+dOFXjWe`_!TLR&n;Gk<0WGHNY8!`0zKUE|%zUBJnITRl75w#-0TzgtLSanrTcobYUhl&xzfa3yGKQd@B+ro$$@90Ad_3ZCdrJ4QgAlZ9U+K7zYG4!{9j8*hTmuto9r3Lq48|D_fIf+dlvn@PsQ+7>Z0>D8MssMi3{KEv;j39k`MDO16q^3_=>TN%(m0=`&%?WAW0@KZFhVVo;NrJZN9namMsTQSDhwED<!*n%@zo@#&5d{AQ&wric$Ef142&r!#oMPhDF3V?G=Pw9+%WT{_J60nB?=+1F0s;#yz^QUZF=k>*C>ZQk1GMl%d7W^8GzGV0w+k@2>A7jb>miloeYcR1mxzl7j>FT2e-M-zrxKNa3-S%^~F**0Fn-W;TOC$JKF?loA7FALL60UyQcVIa)scN`QFp4U14AC#1xp-^Y(6oxZLd&h?rxP;58%w?4=Qj$h3XKtkwJ|UU@73g9UBj6`5Oe*aK?oEyC8CvZQRv@R4i_niQti769et%>UeRS2*>?-;E6+95Jdw>}iE$VMBa2xl6axJ%Dyz-kwa;6j{&xd1{Ss!gx$=*E&I)N*}@jFYm_;pS8P%Yt!0RbYs0dsQvh<p;Xh$9m;JFYN-Q+Ne}f#Wm!!k{sK`fQcnF`oPv;>C%jdT~Wp`y;Nlc0fH&sHMTPV8BUAi?V4&iespQ`*RdUz)Ptx3$tU@w+!7xa=-0k+N_<Cp{E%VY7X`_Qk<(q)&?((x1K`lN0}hVJq)@|ru+m%a2yI%kJoU&JK6oA2A-x=7=cnVUeV(kn)-ODbB$<AOx-&i-@UQogHL8&z`whP%#d}}=Cwi8Ry_jx3|{)35n!bIM)@&zR;$@-#?A<pw^M`A)Cv1owk8U=B9+w=Qcj66{*+9<%D)5O9FTgeU-M~`O|svLv_rd$(XJ4mn&v1*p6?%tmfU@`5)=--2W`vIRR0xAM?eMW|Edm7gX$Oht(K>66>JGx`^I%gOYZU~Bwm+GT`#tQAKOdU*r8`CftCH*3V`n7qR=Ccg$D(Z-*H(ZYN5P<yyMok+0KatPZPYka9MPmP6?z$pp%1+VDZ)N(LR@0a|FkgnROPNEk*9je}QP_rW(L;gc4Llst`r~@f)#%eKQ;eD%jZp;F+!wkcNMaqM5N&gip7G^}mOaT9{DJwWn&&k;YIDwj%cH2`P}eO<uU|(mLYi>a4Y4p_q|m3Rot+zHnY4%2f&XXG#?eJ{j!=0IZUCDx}7qr~4?A8i=2;t~fbI3=Zu^Cmxh#V;xJHHn+Iwt!+JSL7C@>m$DW|lcRRooF&pFl-6P4w7P6co8{yQi|7h4KJh#ZhC{VC;#+y#F?+Prcf;ucLgS^J@j4%>Zp!4tW*4v$z!Ansr~1QR5%&mAglT>00LOu$%@Zo!40@Xc0oz08m0eGtvzm!|M;RocqGqiWZ^s=3Eb~q_c!AR#fZ?w1h47rq886%V0a&Ds%Nryn31=teGQ+u=Wg8@Qr#q2Xn7)Ql@HnPBnlQ~+r;L+P3beZE?`V}+1++;emlOC-pU`c0x0Q8?woCzwQWRXuxy0LwGa)F}0;U)R|C{0Sd_fM%GcOc()Wm}4MdJ~2*#`N|#Whak96OuqKt=pKlMceo*VtWu=pp4b338jYO(t)rR6rEeRmmFktwo?8=NcO*HJxf=DX9Sn4B&FyRm*3di%1{@<}LADDkr9|4oHPOzfz#&G7!TsHFR4sYBLmTK4x;;K!*)B&>bS;0#ZfDr5&J<%Ufvw*^_aLfr<R_$)9cO_Kok^@wDEDxno6)zs@Gq#ltHK2a#P#bc7UWYT%|wtlHBV56acJ39I{%(K<A_<yA!=9IF>dnoz_6ua8Jm0Ts9x51e&z_h!`51dq!c=BQPhG$Y)>2WLbSHRC7cq4VPo;3IO=*;gcFsyglNj^zkH1Eq-hQmvg_92?lwEB>K>X~~Y2o)ycnv17#&u&sQI=k7ugiJj*uvqFs!e7xnXh7==xjn(di;;}~az})^a057O^<Ykb{J@=-#j9G!5H4`o-ML9CI#F&o`cLrRF-9I2?U1-8&MX!hBc))k0YVa>noVS~mZc)jyV@Ocxh#7|xcZsqT3DgT8{`27H!$;>FQbtT|@#dM=-Kpqb+Y**i07^b-5e^H9cJXkz{P`z$rzl%hQU8f=sWE|Zk93qpm5f;KHpD<_XQ(9Y)cM5$e~2uzsI*#@-`1rslU5bLdeYuG)?(48C3}xSYxpfAQ;SNBe#?1**Jgqo`4^QaOf2;H%S@SR`&@)GM?dP%jGpcaFqokchH^zJDfkL07g&3&Y;c!s`+U8S#kYnmvOAVVxQ0y^R-Oy9HlXxA<L*9>H?m8@2gEXyO!|k+*wEZ1DN}Js0f86_kNlH21Zda;S3#VsY(u3@kofLwD1G=_K#k|P$A?Fr%Q_S=)gt*{;`0(dg5^;vv{{+9#3Z1NeKp@0Y?6AxP1JI(6Biz0lbAzKN+{(VybpY&n<`R<lenu3LfFtOKha0`Drgobux4V}yv>}?j#aWjd1~{q?z0}DvHWto5eiCL4OM=O)ka&jep*AD+NkghNd&#0#AgV#&#<|DXk=|Vj+yNH@S3@@JIK;A-ey(5%tJLlz<_-rv-zO5QF;QdR_|d!;b}IX6B4CFGn$#r$0UqHi#DI-4{~%S25)9ZoxAs|1AJ-7v5B_Lg(?!H#!@qmfH<jD-)5&b=x3?Lq>+wuty_`=XB4?eJ|8&%uV`D9!x_Yu%(^H@bBn8T@T#b}ye5-P*;zdYBmeb9RD=RkRT?@Vhj)d!;^{SHyvSmu&029AS!vs{6)yO^X%}o9kdoG6j!?|P&COE(Ug1b4V+!Tw#d*`(h<C?-)mCsCq2Ay}kP_{m7`~bjN+?yHKJ07)^i=ty5iKE6JUZ}^Hdcb~qMSdvHvrXp5zWhK*d?_D^Q?L%Mc4xv=dgDHS|*_Kylo};Hueu-HJ*tSA4%T~VJvGJAOeSjwl#UlLT`J{R|ZSZfG2Yam#MrNuJPiVWgPY0B866fjIpb(7cekk{Y+XFRMp(yd##<o2aQ4(<!QG>b;CzR$j%19#V~7TXppuY*>0e)LS29#exGDxh0|Uh&e%j!K2Ni(8qjN1RH4d#rXbm}v_qlM$AvZY<mX5upG)h8oBp$k8Qw}h*!8LJHV56kDr=7&U;hkn!MyPrX1#*BI&|c~vyT}Cn6a|YB?4X@8Eo2@k$s*i511}=-qmPH8$L~BCt)x(uSQQp{?cgG36_FWi1$cc=$;htE25<0v=)N+xpm|i&3=II8n&XDR&C#XhAQ48BsI%vY}*9ZmR56ydp%Ij?F*jqgaI7$&yrkF1|^z%OFE@_w=TI%I2afnkB5lBLzjEo^pGp__&{6#5!q`Y&nyPz==3Ctbvv$5%inv9`%VCv)iY};Zf@WFwKGg3y<lG?jCY=+fu^StspBPkxQE5_xgE$?yHkl5<<8o-ttB2(0TNFxH9oei^X2-+Z}CSV%$hZO_{%SOE5J3k7w6NSL_)0&I;e$x(qrY!znG6~x}spOWa#4vk5J&Jx(vh+jjoPt-3p#;^2#YQEGe>isY=9aq!%UO=t9kKwe){#_h!I^J0*2!D?Gz=E2Dv)kG`ISVwUFWMymIGn6VW(ca<(Xp)gFxwgX3Y#cVCG0kl55E8{@gFw|P>=L@r=7qX^6^;LCSLF-WVn@}q4+70E`qoeBAa~c{Q(i%;p%8U|HeoTU1f~C!xaN0o@xMc8rTG}489xqPc(Q(9>=-Bp=M;CnW);;`aM1XX$-=Y>6$!k&_(lT7gvTOwO+gHufu676>4lAoAtYW4hc0NokTVfZ$T-(n;7+3=pA{bM^U!y+Hu5#=OVJHZaOVCcV?duaktFDY5Sq4f%sNNG8mSJUjm7gIztlRxbgar=bCAsNbH#b~k!GvkZ^|*^x6ook{PM90nK<{{cHjZ;FpWb%n_T;Pe%`BNn$Pr(X7VESbS!o9vNo2N+|6SdU{{aE;WenSI2#|G^L%)D282V8KAJ9K0tx(e@oS=9|5-8qdZa?6oL0^`gP6SMqFj*s`r_PLUbywgEMK`&R_#ETAV%EYl9Hg7j`GgTP7%WIK%Lo?ljGZ3&r=jY`$BKfwM9xsWY!GXYLF=BM*vCf_My`b%x*AfwbVKqwHtm6-bSPWRu6c%@+kFrD3G9U-=QA~hb!kXlBJyAgW)%%KwmC=CI78pMBai`_L#zBbe4i4Ky003MxY_{oQDA{ja#8_ABhvp6GM;`(yyV&m2zqh4dP0t$GppY{1R*;F@3wMOI9KB9lxdCu=7l`Qm%(;!Zdb=U?1ex=1j1U*P6Fv*TwJxxh-3{6%rJnpkk7g9u353DwE%#l9A`yDpsks2y_J*nyR{tM06l^zWO8n{-RWNl_sfR+tidb3+gs<Jm973=H+a)Do$W&O5YjJq$FU~y(e(P*`+o~lX#(0(-uh3lr8mLHk3nJq;1=Vg0^j5^6Hz>FzsEDKzE<Q&d4B<@^=)zmHy~6o5<iS6DEqsvv52G#MD<x<YB}-0z*&{?>c$4a!UqKU#o-!2qZvtL1z8eYU`WvTcm71v7j{p$bQ|B5$1T*=gvv<>G>U4D7rV>~Y~{0Xv_nrhQUEtg$>%Sj7#&$=`cZRS&W;oT5BnH<dGuoT2wPo$g#Ws<We{Bpb9GHv`0MJvfBK!C`s|P`>_cCn*`i|f$6w$vSYaLXokvf`0<~2XFj5mSJ*zwB9`)^&n?6Ng!JQahD%yQnx_rvW54dt-LN5<}HWjdoi1QdaKey9YDQrUXC$0i2@(I_~M2Yd;Zsohe&H0APbPmg^%11#Wt(xLkVSq93Gha59Mcb5l?#Sr$NVAo^cYxs{h|!E0bUgp2j1(QtL8}2C#!9<}zwt^NL!Zt2v4albC?c>rV9&D!=EX~|y!JG*$*$WkwENoIj}>utx;;c<I!7_YYyh*S-?qw5^4VYO#oKV>B;FxXqj}oaC|3-yr9!@a%17&1QC9I#NFFi0PlRk1t9el8TwGyopr5+JTpd}S>LR@^mtCaG1Alo^s=Pfub!zM*Vt9`mz69Md&?zn`(mGe9SurUk?Lg*MXmdj_t?5(Kh?0yal+EKG83yO6NH-vJFMc!0{!0?{<AH&$+;yj8haM)r*E_%Zc=9^z;le*SRZ=W1aihaIs86M=sj;#&S<vv0J|qvPs(lK(UnTNmz?@C;rC80Ok>o`<+-;}JdQ!lA8Sce2!iK{DSDZ6w+8ADXb#2ks9N}opi~AAFjR5^Fe40|(R)DVH=f;ZB3@KMUXlmCJggdJb3Nb&v$M1xPume&W>A1y!XFL+U>a27ZeEMSm&R1Ox*yJNuy!@q1Evg}%^6PK`(_?zFQFn|nG$#fH-OSck44_a8eT1(!@dbQZ(0<zRN)MODl4OW4rsE1&sjt`pLY$(a-FAzDVytUzlo7rgxY7w>RhT=^;sZrs^!O9(&C7aFb3G<gk#y!UN<pnq54Md?w~`VgWgO2<no3=qQF<mzmt2j#T?)}vJlJiX&ww_mVe}DQPZlkoi?UPw$mY>$K{{Jus`)jkJ0GW`)OPvJ9q1FSs6C+U7<bd_`C_{~bRadBZN_Q$u3f4<CQ6OPe`$@i4r>r6qOX@vF8OyUn+_lTu#5){(p!1mp!t#k;EU(jK)0DT?OJS{Y^k#h9U2<+^dE{IKi0;x_9}Nx&3b=XwV1eUl7)AP>Xg7B7tE~3v`>r*o!hJebL?&Iv!F+)Q(WH9_lYVdMQ^fpl^juZd*#L|YnAp#O9+)uil_B^67hZ%iPw+&#4m+dRfM{UZWup>j;w3Og6Myzpm=Bhi;C#(A!2#+96KKij3dz}SE(f=azGnS#`XObakcFIL6U?KuxoIY_n>S$l;8wUU+w7XQb@?1{547JMjO`6nAJ^wKm!eW%KIwsG5K)UK_3Aw&7eXz%UkP4)55Vd1k|H}*MLc-n#+f!)q)G*+V*AZ4Ii&ckB}RS?@wxb=ik5lt)e`V4a;Q_AGz_hG5{40SkhFv?>iljax0tXOb!REjLUpCurcb<{^prOcbJGWio~;E{#75%77v}s{d$djAC(Ow6e~fw#p0YF#Y?H@p`~@{O(MhkS2fDXuZ9PA%I5U)(MX>E?*Yg6AskY|J5rjj6c`1S&^h%Db9yM(&lTA`E3IOM7m9N)zKGWS+Z;sDNIBz;Xe+8SQZ)<~$`~lSDDIKdu1}&Bty1O3<lhsY6{9oL=Dut@yU<A#K_P)w+hcqfV2bE1=7dLTP($>P%1B8?M8k*ge>Us{wMcywdH{q9tl3VV10}CKJR?de+F$|~4$A6No==6%k0e4Pg*exZu_9E{Ctgyv3vr4(*YYQq2~R;mpF)a=xd+d+gr<H}Rjdz;e(NA$+467^&C>@KKn9_B&-wp*3V;|&%*6qU5fT&mHNwn7;3$ujhau27`Y>nhr=fQa<F<NR%0*J9y=e{diiEu#ZLZ*i<M4SM1d8k|YHU58G`iCmc@5pTE47ZBW@p`1D+fdg6#WnByh@(#3Q8_5o=U1r?+iKTLaLi{`L^;cPN;ta>4V7UMkExzq3PI~OiPSJedgJlJW2BgV&#uMz^D>%;&lQ-99wWu@sol@SBb>x{}3&!vZ|mH+6^Ld_vNfwaw9}PT;328+;g8loZX`;^s?mc0rHP$VJuaJ-6H11YeN0zn4EbzeF`(~4yGz*u+~x~B$>~;i&C58SYq)2!&5DL=F+gu?9Cq~MF$dD2W|93GBqhjAk{#e6_+u6HH)i6%K&Hr92QlX#|=3!13`TcvcyWuEF|kG<W`wLP0T|TFw<;D<}8liT-JKKHw`87F*o{`YSmaJ5?F0%k3cLTtMP9c^o5WV`INqY(EOh=juk3atq=~d=&-z&+Prc2`-*I9x_aHkwCu~FQdomZ!u=$WAx5LD)7?*~N@8J0AA{y)LBn#kcAE-j!w8lraj1ZT6^%%2S&U+)ann;^(L>wUC3cW5j`^U`cCmQFo-(3EF}%UZcdLn>QG^$~9KpdMB|U#i!Xi;2w?MeIKPxjL$h({|W~JO}@1vs}Ota<#R2=_T(WGW0co|rnC$OG2L6Y(MildbjmQIzRV-=oW4KLoO0{#cGkED7Fn?|p+eu@Cjt9n#EUR8hqmZGi<hb03?@}=o<ub@YtP9wvEp^u)k$-{=_q3xd^vDjo7oSX=(l_+=Idl>zHnDb(BkRF(Qcg#_`GGBCA=k*yOTh9XreYk&r?mOgRAq>`;Uh>GKG<Y40um6&&GS;xJr>=C=n%PC%Ad*YUCU1sP`rO?Tz}~&igy{p%x&8uYtyusFZ}w}MOGMSXB8LWQOWp{=$8Y|R&jOpFk*OJ9PriC$IrvzmAj!;;^EWp>bIUO|X4E5+Du$CYmB^0+;h=G@>G7M`K_UYK29S>>{I0yfOD37wMZ(9?#V{5ra1~6)Tqm|Cc{!~-TZ?AgJ0hxnh%YM-Qo&0z`io}z?loTT#uO96tIY;?nV*=sfJeo91q!oB&e25w+|9O~3M8$EQ^ysdtml-SCSD}y4}956-&AeJd+_yA*hY~0BJJH$R%onHfEQ8tBh!<Q2!Ml-kV(CjraKxx`+AoNapTOT15`S^{3Qns{&u!90TRDQwwTz#y4_&B;lvXH;WXbA_>w;0>GuWOMYqwFgCx8bQX5<l@pG?Uc9UPJTd3#}*ZiwCka<+IFcUoM@$MU<FYYYM%|fKNUEho)JjFC?@9ylA#?`tJFsm#x&w%<`qDORjF(RTkOkIYs#G?lF&y7HxeyB95wHw!VcZ{A12Qw9@^<P|R#QQ!9E8PuNW3QCUXd%3!YqP`>gq=#k8uA=rg`iE}k;QNYT|0rP85`<wsgY%qmHQ*G3mG|@m~LfCO?53^I^P>+{)QcVm+#*wHKACQq{P_HXK;WkouxY{3?MhM51eJmqdv|TCoCD1`wX9Ymw<4Q6Razg9UQ+mVQ9c*+OXZz5LDBqrPu+vh-@=>gKCW_n9+YB7q6VC9@j@XC%I4?-j`_RHc}*L*T2(d5?`l4Y);F%n5K?xr9MLO#=yc`U2SU+n6}oYT?b^^lZNG<y^8Dx=aAmJk2UxqXlLYBJ1nO!&BJGy97Ep{|3#rj#B*i_F86m>kGJ(Gv2w516)9k69=Hf#Ef;His$z#t=ipsvLa<)(n9eD;yC5(QJ{7j;h0|5oFi7Gx4I}P~0s2F_QL&X8%M!%^@u39)l$gTBB1<yYqC2JOayqrT_pz8tu$x9#(*TVH1?ONAQ2z}j6HKMLoIQt#%q`k1s4xpE-|40-;^X;M7bvC7>mxw&dUcNyOb2XNV-7M(3yUC%eG<&8d#PEI84Ntx|7NLs+XP!P=8q&8Mf?T0+nb1N2K9%M>1}MjHBQ>m5N>OptrW6|;2&Fgc<tI*Ev!;=k*r=GQoKEbPW=u#H(&_Rx;&i-a+#Rk!`_aqHA+u$6Dsnj&j^#AEUX*YQ&TQWo53@0H{E@bk9Ei|dJUKjz{%)4j}45SQS~y)5CES>5Bjg=zoxIb<EmBea1XanL)BWHg$%phsNyr=S_w;GT|;<rZ0y==vO+W!D?zS!9kJ!K;zKqOv;l<99#Hg5Yhdq-tu>-TKQX=t%&VRR0W6UtdT%#&;GCS5LL^{DO<zTguX)_@C)!aQos+Qf)K&Teq`Gev;={WQudj8N5NxhGK=AUwD&!=63ez^GS5h(;^_`mt!5j66<h`GK`^>f8+7ZqXvcPD(I(%}z6hK5id4v`K#A`fAV~>mZHjh`?c}#Q&HDd`~lEJTJWwv&gBwHf&568uTR&y?cXJ191O8Lf?Wx+viB2C*RR`m{6s+muo;$91Bb{Yz7+Tb4H8WBkZjo;vh)IvDM5n4})Jxu$0*u<60tHTZ(`t^3rlj>oLPzwLy!_IDfjZS>k6;+9vj^KZ&NU%kQY2e*-C=8L2v|uwNq@1oBW-q3<UX>(+RW6+qRU13camONoTW<P!NEKZeZntm2$5Z{sN~NC$d|Yt1u?DGbtHPW9FR@>BD#Tr)D0S-k$c5h9nIdcM`ct&8Uk$0YT3wKlB{tB8tfgpclLrMd-*uz0c*(61jUl1%KB^YX$|N#bkp_YC>lpdb%+$(({tZ@Thj`q;Jh2>#BnM{J#vgpik-~)}`;Is=K?yR4GieG&JkpfMV-&=WU;l%|%k{{Sf>FS=4r4un;F1N=qCXxD$j(J0PmaDqW}j$YI}QOujnjqZvq5df1N)kQo|OuFNX^iJlNeysqX#FHXwiO13FhDcsfG_kqfr%5&@xGNAEyA?yxU~iR2f956C|ReIpIc6WA)ZmhAb+hwa%c?ZwdTeB!LqwEWioIim1E$6P~})%>J^IbgAEV+-7g2L*3(v(%B^!8zfz>?jRw!RHzj_HdDJT6r0^q-vn5YrFuGv=IIt4U6Bk~B?4e$NW>tVudPc^uF|1UU$_HxnrR7?QC%sZY`$Iz>A$rA12oRWJ8Gf_jaoI(d(C^f6Q#?>oSJ0rHRaUzNy0ik+N_!!@yxpBmH?p~zaP}v@m`@b?{-jg)4?<%RTfo_7Nz<<8y<t+WUBByo99xM{5P69R+Vvp<6h?8WL3rEjquRG9`KvTPJKl0p^z9(jtD>6*bQBX%l3@)gzZ+q5Yb&t)6@x_u^6MQO&BzRlW@oUMm%XT#AD4e+)da5O$Z?!Vp8j>^ad9P98Ih9VXcL}<!;a%PaO4G>@$^8&IY%|6Qo^iEZci&Ht?YJk#Pp*ye?HM8udV_#<vE(ASUZ9EISK4z+!z~Wr^Igl^Gz0J-FIPy7V;`jh_(BW0p|Rwkh~LQKkt&BrUMlXm$h#g25mml_hp;TH1JETBhogdBT`s*6SX6X)`57UK0dM1FN<>Di9cX(|Y4(sSyAgm!t8fSou!X1cK2%2c{1#ueEU~*!|E^Aa_o`&Bm=Id4HKo9#Z!OdPxl}T*uSv<b+n&?g6FL`OmC%DR^KJsDS{xo{E{<?4}j)!fv1>m_jNvt=#MAV(QSTO`%x}9K(@@5a0}wT{g0|NWt*^I^nfD$qVB=*$~E=_}+m*BcJy>C^UMua#eMay3?h6_xj*O3A+HkQ%Tixb^=_cf)CD(MWRBXcqK$a&g6a(2~Lz*6`KxbjO+_|#i^QTH9WPmVe0$)6UeWWs{?cDffDLnDotip5A@w0mQzfxeCI+!w`8hus!;k4*0*JzLA!PQgEI6*mN5e+;XAw;NaIMt9jgQX8!i@mG}ZbRepRZ%5oHkF5h59cuI$(&Bel{x>|P`uCfBZ81{HLeLxC-WucYM<w$d?c_`-+ii`dpnJ$@z1hQQY~DP>VwRc%_Mi;D!m9NOn%q-z7*@fI$nCz+syo0{KDSb|`D1FJ&)1fZD;e(9Sn6@xWsMVcO3In+m#vsVs2@gL?Us=UE0Ucfi8zL2w*f^1mCG-Pk>3E6SGV*W<-5Ak4!Da-v0lZ2=4XV(EsHPsEn$DaY~xLlod(d9FQaHif6nG;}1Zs|N<-&^9K!K&ZHM%pDO64_kHNnCNl6l&_Yh3hIR*bTMaF97fwiCEE8%TW&yp(WRfffD)1Q;fR(ji*RL{_Fz5Nnwi*lzV($*7}#o5i>bRx%$n3Klm?sG&S2(<!%AH4~E_XRkfO?+5>wjVpOtevz?iW^l9!;#EA;d*}34D<Lq8<a=0uI&qAn2RdeCrq6kLeOeDLBQXX0p#Wpg<nP;r=Qzar)mAMk)=|;MRP)Bxxc&*J_tA?exip~>&hq-R9@y|x6SfIi!D2~}fJ8AVwZ#n+J4&2gx2(1(`M2IZqbg1Y5g0MdmOhtvN@Ob8@2=Ud7K#WQD3ywVDj<R4AsrInO`gIbjKZo3KiT-6nU@5YXa<t6?6cV#$5JOVZjBp;eqg+>eFlzQj+6smMo;W$t5q<RVi_#mwm|Y)eJxgTrGxrOiYf_bS21o#=)<&=ZMivL^&wKEg-8%|hKN;}J?O1;ZWEj2CT$0xeRJkJduds}WP3?w(Qj3E7;~^oIIYwgw2<K^12v@Dfds#38i>1xmKSX7&&Gx-4bBhP&av?n9EEqioIGVk&hkhHmnMT0B{*OVuxNFFQH_@uRudNW38{@&eX*4E7-NPd4^^C^yMO;9yue9?)jB4^wMgf=LGx^pEG+GaQD!6q1&Ma5Oner#AJ@Zl0W&HgL_XxnFm8L1p$Ys;t9IM&idA<chaNNhr9GQcvBU6s9a@*sp?TV0k8u$NshPy5+>WUk?L`lHXuGomCcUlgicgr=I=6Xt)>lOIZrJxI&sfJCOMW{-PEFT-Y`XHN4{xHHyp<dwj%jd#s-ysAX0rnY{54U5db5zx@o5santUvG*zX)+9qLvC2JLX=OMk0byRG^ed!<~K5kP+6ZJi^qZx|$*Ojjjqidp=n};VD)cTjU{o=j;FA7QnB|pNAcL``nZ;n)t?4hV#Rsi(b!9F^&YJQpr3fF{2J+U}A^piuW|R#h3PssR|~!Oxrm^yp$k}>%>U!`iuBUxBKGYmg|;B0Mfby&7@d74R6}}#f{_l_Ti`pm1`sHo`~y0QiNmhIK_lZbahtIEix6Cu#m?y6~NoPJ}hO4TwJWZK(g|*Fxrtz$kIS`R?k{Ot{uX%-BeO#bE48+GNzNnl%QaQb!qZH@b^L@9NZeSvdb5nbt@tdPZ5b$@A`)gL7G3ZY>$pMiVfMASbD#3a~Ii?AEu=kiI3j~qQorM=x8zcG@ROGOe>^hTQWXU8`vBaa6}=hqD>8+HSrLTr})DDck5X2h=Y{6wS`h_tojk(8)#ON3;Gvl%h03HY9bKAAwFzMN~cwVRPNlD%zXh>C@vsc1<*~I5NGIx8!ZZ=ba=V?g61vKb<+8`Wva6R3xPhpPG4ij^TQuuq(QEY_nSurYz^NVvZGW-B*eYO|D5Nxa>9xZvFBiBTz!$p_LNoeVH=CvdbbHjC&X$yGv#SwI$Bhh!E}X4s}xLoIvB|%`f<mx8BCfdzED-&d6pjMfyviNAA3zHv7J>D6*-u9;7&l5)KS@|0ZT*LAR~K%E2*F7S@f?3Bow3Ggo)DKQlPEB82We{TOii3&ZvHfc}C|%C?kD-USAb9CrXR4HL-gZ*Pb>^tz`f*KdfM=4yF*gCd2+4JaTPi#7!@GmJ!MdaV*heO<*@n9_CmgGsf1x_k~eR#>XfMCT3%5w-IdJa^0k(K)w#uRNEQ`?D4ixf0RSAdosP8tLm1wAO4(nS6d)2u<vYJBmhk^nB3!u)=F`fUWGQVJ{(5E3dyD3jhy*KP2a|ubC8Ab!;lAvRA6|6d+>?q<wt;{!Y!fgM5~GAJG15MQqPDMCQWUE<3i$mK|jDx-1o8S=eJj^BVO4>XZu?c&GxIq7^&i}>W~+vwRs6AL|eT`fE0Y3i+BwcXs<|B8&ZGSCjBmfkwVr8XIhmF#ZoWq;6`D0oBV$xLCME2K6rT;>{p>ocZ3>;5Oa>AEKfXVec46ZFB|lpItR;%{5DdxZ4QsK$mfRIsF`6j)u-yQ4bhoaexcP5O3In!07bM3KsOnG+LjN4?uzRvB2rX6e}~5SdJA1@rZg{D5<W#tS6Of8v%xqZDd|l&cAvQY5gXT{Oc2acG5QW_IFw<Pdd$O7qxwsgD&xlo|6?9N)RcAuP4QI=Jw&HgFNtBpe|F8$7U*G<-~`vhk^|H=no5f5xZDA$EhQb?C32|BO3M|srvI5sF9%Y38YW4^O@NAyV>{~~^f%}27htxn(-#mEU_hLcLdaO>goj_#GX3=Fb5;W>=4oyf|2n!H`n%|v3&9PhgUC$$vk6)%$k`!5+<x%Khfcl?)D$8qh`DN|*;M+Res?G=VUI%mFbzTk<41cq(!x@E9cI6gH&|YfgEAZ3PBG6OjfHJIbtKvFf=QQ`p5S{)Kz{yAx#rRdh8t-kUkWW-nH-!HpB_$*mzI6_ug{FkbT58zoSh$u%3||&f}Rq~fR43^%LtA`a{rTRZ9Py`vrC-=Fn12d@G1h{_YW^X_#dmz&|a#Hhjo%3KKie2b{uI_pjC1IN-UY|bqJ~g=G=qm?N&b>cmqH)2r`2vDw}ZeohP0+6OS*%2dS0i<M3W-Y^D}B1<O4u6Bp*hb#|thbvJ|Jz9?6OEaVI4))~lDUtnwz-Ed>Ng0QRJ0HZYN*nq;s!~Zhg=2owH=;$Pf1w=`DYDv=wlzU-2xo8jy8^DJPngAn)8VcW2bmCH^d6Gqpp9k8~Kw%r8hv$?fkmPH4Ku)13*!yv*P4R_hPRn&oWbv-g#<QJk5>2BJ>1d+Z=`61?$Nc>4PB!(p9_JE{Sl4Eeh4W;Ixp+iSGvJRkx0HXNwKIe+`<A?j(yOGLmAp*7IWlZyLBVB9j9!vs<oCvQ7FBAm8%VdL3^mhwFwHeOQfD`O<f3m&5#CIkKc^FaK-|-!lW4auHB977ecJe-zZ8^Q4r$S11Hp1^ceyPU%e#Ye%(4oEvU%%G;UV;w)$6trRy6=*Q8S!{&Y5Cr7?6P2xU=pJ3)FZy_ke7-A~qjDwW>;$X*uv-GeFF_2Sg2lu_0wOM6=gfD9djJ0JbIx9+b#qqF@=_Ho_!kiA`U93h?B%zMjz`j4>R51VjDE&XLKx1DI%D0xjr(TR(k!PmesN=>}j<o*pAWhc8+os9QXVfN}+EaM+_AlkZNR>+R4l;48VNcnw<l)a0O`n)lO_q31dlfYQYta3`O;7#5Yx;sanwH!S1x`+v{LmgVgg>pX?!1^$n1<A~WFHiF)G@v!>%aW>!cQ<q!=^@P%oUwSJqz#D`E<<VO@qb{HP_~@;HGe|_OoZ{_TCk($O-*S-!waB|Rn63_T9D#WZ%mbt`MY`9Kx>mc8=^Uz=4Dzf!hY7PTQ?>-)o3HXk-#6Z(Z`2GoBSa+c%KkbNjg`Z&O?ylFPlO7xa^4ITs%j}@FKG{{-Ju`$cBut*a-Eu5(}(@U9{@#zINnOA*dU_Wz9%CScEDiH|GK*WAMgl}z=nsZc?NpGs)+9L^!=mDEJN@MgkwGdAUTc%;U;-|4q#qb%^NN?4Lh+*Io6#fl(ZRIt=G#tA4z;rj&Wo$@q7lK1ohS*Y&qQj<`zWt1I+SWcX(1+cFzy5&9n;wp}*e)%CGL;bA&L0gMyVX)%sUv2bFA#NY9aV@1nVSNbp=2E<+(~_bfwyI&CXNPE#5EV>=<8avQxfgPn~wr+|8pt!CiS<){X8($Q!`vr95p?$Q&PKh*3&$ozIOg(6r<AE_de{OGswABVthH%mA8NFjr5h%*6H;3|^nI-R*DcNTNEGP&j(**6MFYLN8$8wQ}TlERo+0KT3SM@j96SgTHKtHx_iT3dy!{@Hyr1?sNNY&1PvR`Bis0B-~+4ZzE*^$%*x;=7Cf1|5&J?-=dy2aBl<+=QnH-A3ZUxC{TdXH%A~6vQ7_P0!*HP{36@4WRg;*C!R>z>ljm-0NBc$iW)5N6(!tU(-xUsg@{F4j$y8`ZftnD&(dXts7G;WP$Opy1X?(*qrOXt6A5*iyLBmwWj5v{iS3Qzn!a_KOvc<>pTk%%yqryNI&XsG(=)NZH&M9^#y-_w0CNnfjY&bg-NEu3Cb{Ol|*3|@Mz02^YaKzHI0VAyTaD!R_yxFF~zJeQm=M31~Wa}Y&BoW6}Aq3haa;}=zADH;{u+<j3K6&I?(!TJBzEUJAOCte%l2zqtYMn4G!+v%h#hBLMtIg1>DuO?0``{@4Gnq?ssuLt~PxC`=~|!H6KMVgJI7wn%QFJ@S_M;bgwKaM(q2`LzV~W`$c>JW`6Dhu3J?h>ri)-y@2ORf8A3mgcgX_i8;qrY6<lBTTAd}nDf7Cs%%-|DD)dKqROq&Mv4I=v=|F6YnO)xODHYNnQg4ORlw(ga*h^p7poQ7?P5DG9O5(_pp*9JEpuP54d}R5_!@bhY*5~!i+EC>aEvF0mBsL8FZaK6lW1H}#-szFoWFF`YUJQ{o!Y?a)DC9|V{-s-Xsr-TI-iA=>WyVshR4*b&`g>)ld3~uZV+74;rV0o5;~xUc#wx@89A^&5^uWwU+mmqciPXBsrKvX7W6v0E(qzB7{j9E$5~M$)E+pYXkF*k)ZoL1k-ZK=6yUS3!0k{7_$*e6-uY51sM8Hp|3UCQ{r{N6kb<d70vqsm9ZMZtRm5_$FGW;#PL^|Ojie?f_EW8>4p$8(@fqjEXA2~%Bkb|KGuVjj(5*6Ll<HIQFYYg7?Gn1bbR_@Cpb^(Izj1UNhk_t#(}^q2yvAC9D8lKG{nWM1p*f)i;$O-q_<ClB4CzDRj0)!tDnQx@NST^gwe08%F{TlDnZ;KeTGN^YZ7W4P%ZujUq{UW#HX<uy$|CRUP@Ent{p3z<Ch)NY-Y-S!*<Q^1gAx#to4TMNCZd*c#||}=oHL7cl5Oc6Y?e0XX5AB3%G{JaUXm3l@UUSyuOX{MmK<ji>Lts_1dvNR+Pz`E&`0r*XJSocGEnV=9;><K04-hl1Q-CBhe8ERP%QoPfa;23nH1tyAo(j>u3g7;Ede0fK(sWKoLa{a8Xz!(cfMdr@CxKyb7ku>tNoYfkW$?Wuq2hpCihdTr!5bov5FMB(B3FoXu4yl#T;oVCtrCN5i~nOG}lS87b5QlW8LKs1d!AqGBBrOv4a6s2ojhph4YN00`?U{wo(D&s}y;?#60M^Gmm96gkT7F$Wj-C_PD)%*@yH*JKR3f&Gv)?I8Yqr+^2_`oJBW44XC&ozd5YI-DQThg??Tt(wHxfH<QcPl<1b>K1~EcsYffOz43^3QoRV<9AI1-cD-Xbp2Br32=&b8sR(AwZgmz-GJ#?&vxSp6gt(d<WZcNUdrMfbKnyC<$8hjd6;SFq;NX?u<8#ewzDv?CMrx`l%7>vXo;0x`fQE70m?wh(UPzBIz9JlZP<RlKFu)ja;BfKt=?Cs90bK534-B9U1Cla6L*>K4svUD+r7r_HAP4U!0UC82YmPz`JLRLZH29$6>J#C><5eQR{px7=Cyk-XFs|$ci5POM$MevCqS>#+Zq)N9q^A?9Sgr{}c$Y^H>As~oMR|b=0f_ru?e{mIb0J?=fH6Z8Vwc0G2SM+dJ|klr9kX80+?VpD<vDf?Wn{UJ0*%vXJ#l#E#LprO*9yPjk<(5PZ9YK5EZA3+;|Ju5LA0d?|Ij}3f1e!T-02Jg^Tu^?=mzK0*o`SGs*y^LukVnVm{dWlBz|T+HJWP#m-f+ETXIU0mI0#}mJ-_vK^Td=x7gyF1IZ9}r;INT1NNE-G_u{FQsOh$ZhK6Od{z-GsB^~s9VIEvbR*U8AX~=6BpcJWuThPtcjyBnhZR8KtG7Vh)rQ|IO$=AesCJAh(?%Xs$Ld+c)Z3@|F!E!!A7KzR4|J|f<C^D^*x_lY9FfY+9fTSy5&I0d`-ZFJezGvhMw^AvIbPNui}UJ1+mW=(JXXeVYK4k7LV~0-BL(eiM^c&ONcw%1`!F_LvQeGJ*RcmjHN{MT^vX(UY4;$buN<2;nK2~B2p5HU6XU6A;BvopT!~IVyh8*CanK*(LZ;&SOmUPb;ASUFZ~Aco$w#9jcvn<IzEQ9xE3Q3wz7IR~&+44e;Aox5lt(<O-lgJh@aneycBlT*nSI?~|7E|B9`jeBw@g!aCGktcA%N>90|#y_-W0)EM!ke<fx{T_9|$2_z*ybDGlmOyKBQMj?wOOQApWWo#SyguE!PiYm8m|@0j$%OwPf0n+S2rirBDQd(ldA1mR52GQ!S&}Zb-!48t?qoo{#RS>wEyIH=l-ftz-aJK+55e7L3Z{@t4L6R-;CUaTrG}OxIK`yodcn9LiUolt3}<xSJiR9u<55L}KWHDF8j0n^(K2q*=I9)2{i);rO5%{R@`8X}&w;Y3H^Ui9Z6y^SQtbdnHOC>CmcuIAjn96s#Q|;twS**MtP&MvS(gh7l#bSdu)-2VdrMoXm!-$ot)2P9a<)hIwY#Slwm=t6mTE%(z;WjA7QQ=)bFBXgZvkQe=v{2N=af#3qZg#iS9-H(lfgJwE%l_H{huU&PQDw4$fQZP41FY+~%DozMZdok5ZILMMFiQ+CRa4|8@3H-7?6Sc}*$OI2PrsD#J5$H7t=YtR6yX|mffXY>-I;cicp=!x%0^2K@KJD4TFLq3E^4Dr_yq5qdWt~D1@AHIJb!h5^vJyj8w1oGN-kV~)3kI$tAC}_@EqMq^GY)Acz^?p*^@!#w@Y0EGkI@$B_yj}ozV6=D}JOAx*Z>Nh8cS^xK=g$t_#GDKfY|9@<QO6ffkv8N)@cxAHm9tmxsUVkA+R|`r83Nr$Xy`~}vMKIBM#(UOAi^6`U-jht<yeKKWby=`?vZgxM^66SE;*~JTRtYrsN<T$`e7j7af~(Akdd@p+^{7wa<c^(u44??eDd9F<xUX6@^FX#rlaG<`saLq?Kog=hfKn?Tdy#p+Symv=?B-c!Ib;gxEd>=bx!7wWwn9b4uFNaKy->)u0G1m^4xUHaJ7ic6sQ~zd3?N!1W`e}{xQ2OFb7*WFUwqWf+A&}Z16*j0!>(ew2<~AOA9Dd?Ldz1n|{uUc+EtnEad1dG;9p<h)RPUGRVphTBI+v{4?exVzA`nz>k^`0_HO%2^zpzL8AlZOCgXXsl5QFefYUalH@=^^qQZbm*ixz2!?Uq(y4cQs$&;`Vw}qqgk!enuvP|~5e{YJT{(fcJfVy(6I^Ais)d>${<lnx#IWJVuXq_gBv<p86-CM`tJ$a&{!|3TV{|ZSC<$a<ZRwK#NIYC-6;5?d{S-L?zUa<4E0EO@lqNLs>8}Ad#Te1!=c^ixlFR#zuCEC97lYS9ulF^FLlc+>*Z@JI#@kA8E!!WRQ+80$h7tt{zCsi&YkEo2gd`572iD50RFrFrAyFWgyj@Bj0h>}3F`$Coy74_MvspC17c#{be51f#)QhB*=6`Cn-QK;n#u;5hlZc>O#ZIHmtrjM0`3D2NCtnz=Zt^f|{gF;z;gS44>*Bw^bPJG<TM)q(eCScZR(5cge8B;TEeHYrzW+75>42W}b+i;-&}IY-Q(CB~^P`J$1o$1Wdwx%GTje9qi+gC-cS`YqHTa^WWeS-pRzoHZqNCj9rQTLf(aF@Fz?>n|pA{}@jUM^7QFTqey>CJaPI$U1+5VU_#m;g(g}OwtGR-AAAo<7;kx>{W^AQQ72iQ#*`;;7hDdWV3HSJ<l!o0Y79iX#mqhM<i<qa-B2$0sk797ZrIE%B{tmVFZl0h^379QospnK*3ar!%g4xPug46sBY#NO|+``8s9#AxWlgjdD~NV2M>6Y?*2=RVl6e<6{j!UQm<^Ae(IBn>&ch?*DkLvR%frBGV(8lDC~pVRm=e$!)dy3_z`K$7`-hl2uAB3PSrg-i_;On0a&$_<d-A7Owpema-XKo7bwDhZethRNf)6!mrirI__{IiF^ktRn3`n>2Bgnl09X1}d^?w!}Po%0=%P%*kvp!SZdcA~LBFfcXXmcnL&-N@<tJ!6=Q~f|yBScYFv&4sZt2?hWL;{MGkKK!o9{w^^yGbEz>FD&Z)1Olu}541&?cN5us<BB3!M2y+6bhk2v9M|J%_70!->5d*Y|<j4rZ$8PI*aBW;Ht`$3nV+3ndmKLGZ;`#?hBQZ!{mV5%19Q!VIP6y)umT4NsK_z}sn)}5PSZYBPbyDuN^HAOEwj&9aijYP9Ev@n&pn^=8$d-t!<t1}ZJPBHG%UwUsZ?M_QrTu-*bB;8`-U|Ff6+%}fB5bcW)UE=Jj?f_&bpWEN%s8E|k)AXE*^M7x@M))MK|*bU;z7z94GY2s3~(3;x5eEN9+Ju{jD1v?SA4CrMv>v9ky;s-&VgEDU5^Bbkx*?uCZoko#H<;W@ykwh?^Yz2$p#2Sy<l&?VhbA}gVBz}$=kUtsHNogOHdUAa(wCm20o0w&_JK=RepjI(Lkab{%;hcE<`lwt#V2$$VJAzB?d82Kuhlfu_Dts=m@x)kcbmram_pzaCuxWQRs~Ks%3c$Ibm5kRcr*XfWo5JTCMynF8U=M#w=0dH1?AH<ERZ8E8&%U{HfmMXAdt3CE@G?<NzHCT!w*WZYwG|!LUFFjVRo4mC_m@oE9rm0+}0gz?s#RFsvd2BCiB2?NtNjqubEEgMTLA#u1{6WAD4A%%vBWQ8i5!!r=iD!{4_yJ+JEW6z8&4h1x*ulYB`w`>K8>0wK9hDh1HjMqF)ukQu6w-kkdVUHo|%FqV%O6=0=<zoaLDk`W2kF03<aTZG(tV#dLCeJ^Y6uy0`&hTv$iZV~%6I3j%@bUSRuRv@=kJC$Az*o%K*p#zq{nME*`P+!%#?FWVVU-#N*IGf$A&Vs0`EtZH?1+52DA*s1X%P*LNiCGT>`u9fvO<N==JxZ-a(boodRYs%EEWy{xFZWIqv3m684D)0T{ZHDEnp%N*SmxyW_Yh7qPq6~p%PQw)Eo%B>JXL8BFSd+cqkTodBk>OdFwbu+hIOgkx9PAPd1X@^RC$~}fr+G4j$-c`C&XSsI%89upa|DvAk^3fS|Z4Alnl@<kz)mg_Cc)^aTXZ$zj%5?R$DINr?VhdO#o@MFNkpwQS<}re!g_fD9FyUSD2(S5EH2|&Vk%+)W)2FIIlOWT+D}i)y|TwH|yMzh7cD=a}KHv8dn10*F{2bng38Z=>My|jt)TZ?RJVGu*gpR477XiE0rV9mmn820%Z_{2eQ*)CSuMZH~+NXRW?N<qG4r6#nKtLkd^;2**E27i&9Cv?W&3GgkWAC#p~h?k3}lwW<9G5T2qfM2@h)PGC5DX`N~My?1LnuBXd{ok`IQFl<F6OR3^5&qM1a9hX|oAWDk$Xu0r>!q#qe}QNLBUuvrGC95K^0c~hq0SF{iM2`Oo27^T4irS*yx`okleY!UH%Ob#gspzcXAg<e|$!%Ak$1P<=ks#2P)#5ex?$H(<wCQdl#vP6RK2X8g{y3n~57^N<XWgEg6Sm9*XbBIa35mIR7)btq(PB4Mtc_zqHzd3c5?wee?ryw%AFSWo+>E`zh+s4LP9nvC!ud%~G=ZEOvQM!OdjWOM<JFKu|$8_vnLsbUf*Jo{bF_a)Wg^y9H`-9ZR15m-HqS!@A$JF7&piJ00AlJc3=tw_RU7H3An2H$aeqYT=D9Pv>Og5dBvKy(9OGi~y+Wq*bSb#V;F~UfTR!mMV1JM%NQ!o~YkR{OZQKxl0+Uxj!*$|+HlLbXridq-_jSKI9%#?LSD_X#7YiL_u-7c&Ep5YcsZ}VN|uN;=W%mz3XwxJ<9hl$?<&Yqcev6MQqKVnjb0!gut32(Y^aMI-7uFxLv?eQ{0^x0QQUMS39BSq@CkZHra@bR4=-B#baGN~tyE%<AtDdA409^u3kmeGCUpW^Gz!i*Q1z|VgyP>?|N0r#wa{_Uvb0P6->v^oT^DiCK?nF^hJPoSZcK362ACGE|(x{!|LAAxFDn0B7<)pvi2*%WaTc0{`DjhA2!=tTn3aN8Ntrh#V$CtHts7R;Tn7bR2yThCvb{F~;%!F57TqX>I|@poDcrRa;P2NHQdaf`u?exh9IFcW=@9TvE9V>cQO3YGSq_@!gP9rv=Ig8)G?b6`GG!ck$W|51wQ7T;LXC*lQ2u~jU3cEt?(j7yIrM{R^+b=K?qT|aKM`~~9yn`r1dm(~ucHREP@(okA7StWUI;O)%;q8bkL3~K`I2IG&%XulJIW7AQM5I5|?I3T&DYR)OB0{mkSeOn-M9FxE;vCJ<pY=di#RC%;!?JNQgl_`fU*-F^tXIbtAg!5Z##d@t{0ltUCoOpT7lQoQJLgV0m$TtTo^&$;Kk=bAt(_euJWyLO^yLsVNA|4C_jp|Z9S5$LZi9^$Rg%m$p2rjzpw({xG+0SJ%o;gsfv`4wWRVQ~p^8kLEV9&*fCd`s}vT4Yt{vj#K2!3_qTNvtZ2_PU6eWWl3vpQ*d@7G0O%%h7hd0@J{)mP!%-S>@P5Q)*^GRga_9&w+3WI>>~%O*CKguuUgwX1PnW`ZnepZj!9{rmlxt7rfl?^*aP6y>Om4mq%|gOkoWYQQ%Myi3M)M6NVY`P?}et+`QJ({P~;V?>{tqE-p$@X9d}rTn}jz<aiU4+>a*3>jfTKG-K*3pK>pYk$!%uvgtHF-+JGf4dh<h#gc|_=kI50QV@vB`LfB1|TggDg)kzPZ?DIQyF;eORg`Yvvd{l2oc9wksq7dqo?HY*Lj<xDW0N?;1vO$EEy3=6VM$~LO=_r#UnFg36cWk{Z)`?q@IunT2UW!*&O_djslrZ`J`ZWY+Emnm9V#{vzBO;@S;(N-#$=2I<l>sydFp`mFt4>op?}fqZUclFa0E$XPLz3UUHk}2V(s*SHE{1$mclqX`O^emotG_;u>W87}r4kR&R$l1JTqfrMY8bKrWNSsyzpfEw`^%59ewv$+SdTJ_UOWX8O`vBwVaTOQSu<bta}?gnUg^7`LfJA!)yhh*6eYHm|OoW0O@?lNcPkS?~+&_7l@JyLBuBtrx9?(&rw?)6<YQp1<f8#8cCcG$KUnie4}k@p^S_vb#7eC8kZlfj}zBJmE{<4;VEyxJy=45Gk+G&Ta}Hxo+D9k;k{7vgw7H+R7^UdrHK%OR}2|&<LZRtzlk>@#fd8Oq!i<NLU#+@>bMVt=+Z!s|=*eUqy3P7q>L|`h1+SI%+FZS%{BYkRKaKnYDAOApcX1F&1Q;+EuJ*k|4wcA2W`f+p9>r_)*8Ovf%<)<<5leU4&qqZx$Q3LwB94Ufl)Vu1;5#2nzCzk2o|fZPH(B@ou3uMMWG^0F;vmvHUk;<Y)nK4fS?#3Meg1l4#nRr(=$t(fW}>%?znr+M((Xz~R)kTD4T&IxNf3I}oix?AeJ09MoEj^8@I*yGO?4X<mB#TGBgK@m_<rz^Q>KP&V%=GJGR1e2+1SG#HDv7qAqWAEjaXn4&m^#q5u00zq#rzsc?Yf;pSxP#15+<sQ5Aifo4lxB_$bsZzbrE-|?vVzpkZY-{(|E;c%TJtdwqfAq#Wc*Yoj0zRteON!g}qQQmMj5{;-0<TI?3i=hXu2)$9A&x^_(j426u-(acPj;&5oe(QBVd1i!@P!!(cBSsQ_RzSYZ3>7KFG=Rb0=oyi!(6Fe7{%zBl!r6t*7v3{)b}TGWZ}uLLA?iRj$`E-1OSGX?6nOPysOZ0-zE$h2Jngzt=^08HegHxud7ASQ#1%^@F-7R(Ke&vVM=fyVKBR-b{y1yD{C*oBwjF<M5>iPv4vILqVK2&+j1qMaM+2R7#lI5kE73&I#xd_Jyw#Hlm9$#|927PKsGbu6HyAXZUOJzAUYEv8;bgP9V+7@B5*7jTqG#+B4NiXHDzoH7B6DG$P>#FFh_p943k6VE;&Se6vZP_cqw6Nti)P(&_wB3wM$)U{4VKr2&2_F^MRRo4cueh=K+aJ)gTs!6TriwQiuSqD28NxNQVv4s<K~^VGCl?eqdJE8vTnkM4d@$sN3HqvPD{gLdZjo01wCm!U#kGVcJiyc)*r+0BrTqZam><_}9_9g_#THpzrQ?BOtJD!{<S8I8?!z2HfW%2B88QX>VsTFlHWYw7R~0Cr;yti{8^7oQYNpJy6t1qEV|P%%_v2<}i74QWD$`{L!*{(GL70?5opH@NaOa%u8)9yXwv%`1eIBCTx31kRM+clMS$_MTsu<23n6GC1saX@}~PckUmS|m4%3K7J(Dlny_EIEfVddARLE@uUsbWxoc7pUvR0Uq(0d9-<Mg{B@nvq?YHu{zD*0yfsfHi$(pi^eb84KHx8hM-oWT8!68~i)$#(7Pu;Q1bYq#ra{$~tc9Kpk##aA$ELNWRdeJj6j6y_|2!f<D-uX;Kd$}(TDh}IzfHvdeUXnS}-233p3P2XnEpx4E1{u&DErk4DaWEPn9{lyE{QJWo{SCkfzYD&kett`HP@e@FYT!TK*F6Dfe$3y=pdlk}!Vu9K1NL44AZiulc+8rP@9}KNUNtJaM_uPHjtmX&UIw<KsFVPHOD>~qx9I*)8KiYeo&Cv~CQq+Du%a4{M#2-Lr3lz9?5rA*_A{$Yc;Y(>B9k_)SXh(1%97cxSs}V9#z;DowTezDuzP?*Ph)Y^{+XAE{k&pQXos@rMYI$*17rvnq-%1pq@QNEF8nC$RR+FBtAur$??zH)xvaIVK>|W0!5>IU-gQP1zSd244&>9pfClz13qgXhzWG#e%gvY}@DHdl+)DQaX&4^-GD!N-Bs5e@OfGXn+IWm7g#Z^oOHg+<mQy9&@r7h%saNK-nE(r4%=#AQ7QKu|s5TKw`=gnsp|)QK(#@JEveM~j)bYE1B?+0Md9Q)X*M6xJVJNUNA~*PWk&5rTvws6=27Y8YOHVkk^FW;Dv5}-1W+ew*TK>D$*P{fvr&oFvFe63}uO!rWP>uLX=8R_Rh%zC7Xu#sT*K|5~f|tv6`lg=-SqO?mj{5sUE_LUkBKfL7Hyre&!@)h^+J~h`_UQSg_%-VsE-OtV7McH5Z$w0ar0b4{HyyN5pP>J%!l_0V4>wnDR_vGvfZyc+#|c0A*g}F#D@6X@F(_h_7cWCHWEmfL<=AO2B0f>M6v!sST3mSuTqws^ct_Zu1xQK2^~Hp>9~Uu0a{_$`Njs|TdmF<G%He!|qts57@sI|Z<fRb@CF3Y>t7?D{c^bgv%kyD`(+UYIks$rLDhW*^E^TtgoR?63Oxh`<o)~q3NYA1M+6q?8Cs@WvxXz!oa3D`s(8qp9{<}i4htjVJcb)KkN`tP}m4*JvRC(*lZ=Ca<^i?FgFKq4;`UP~Ff@mdZ@M7XmAu%8av1W@^a!6bmC;THky1iMR*FU&EZHIpq<OfMVh~+<ler~H=`#<3q0BINcnLauI#$3#afvpJ8FD*bA(=)q>g><YpPc^`akMEy@n24lK?MUKDHFMAlQ#I;ze<IHoMD$=pJpZzK-jjbxLh>Co5E7b<`a|~w9EM*u=wQ`O8|`o#LE<yvmQ6fh1gO%9;QUbBGTAI?-&ihl@DzjX4s!qiaAjM2#*vv;Mu^j&jez51MYNt34+3q*L?V}cYvts`ouG0Jyq|}OHF##vk{_xos9PJ;IYXi!XWmI@tP~Af#s?XgkUy(eqp%IE=3K)FzQE+{sv+i$vXfYB5WIB8RQx0#9FxNTE6Vd$;1s<3BHA4Ov_V!vt+7TlH|IDWsBR`ZXBeq@@t*=XwJ|WGMGZ2nl4DYZu?B%pZ}W+DMu+4+w6j0;sQd9KsxP))w%UtE5Oq#cAx*~i$Sas=`O>(((ky(AD5H1}=?gd7cY$hSPC>>-Jh^pG<$ESxA0r`I35y^4{g!$%&b9~Dn<j+V?5V{pX)v`nEwVI*T*y{TR&|8dv5|;Wh{x<U3ig5zNVsSa_fGVX>+&s&RS$=A0j`s?w(J`Dx%dpn7>|Eeb?IgSt64zOZ>Ru<Cip5dug@nXIrdZ|n^P<QAog&G`vrRc@=>3}ld=zL=CDuPhWAdg7O7!7l(iH?YDPUVO#%Ze+;|D0sh4HRlW>EHBaW55VMr`W0GY4NO~m(|g+hu-(1rF`G@G=a`-iZ58G;`@r1Ea=H8*IqhNw9^Ws-h$ghHqKjvefD&|&-rs`&lOVP=GP>!LxqooC!Zd!Z1A_fy7ghU{H)m~W)mrZ<3PsKJAzVwg){3lZ%^&>RZ=6rqFEV8Y8mq~m|b_j4(r$>-3?<k!e?>sjmY{w#12i<R0}QGu*6BE=f7naM|loCE#v?RlUdr^+&ve%y!Y^3ileg##W=EKzyxhSHsYLAChipLKU>H-fsBS!DqlC&1Pnctjqd9Jn<@N(e^LCbUQjR@4Vt7b$CAND@dIPg~<5PLo_qP1eP5I(Uoz4Uo|_NLQ5|hMl1`PwQe%Zn60HPa0V`F4F{&Tx0w4bXjmcdQ2ONwnvk~oPg0l!g?{(BV{Xi_IJVM8*2I)s30D9BguixT-BQUB(5^_W$46FMYiuaawAN#WL@_ka$q>qUY(kNXV;84d>I`yNqWpip0Xs%K^U8fQdQh4;ey(P>lIFi0wPZ=NnFD#Z|my$ya*oE`CgJJTRGLMp*_VI2)Uqq*J?zVrQUmqe8!6q@T;~H%8K=?otd$iKwFC4D!(KV!Qizf09k&lFU~0k-v)8)DovxTGP3a-js-%$!WrkcwMFNQAcPBVTaPwPe8@Gbx)z6#2$hFYgNt7vuSCGwUqE%21B$e9`Tp?M8X)Y=Oz1e%;299-W0BM}=d~ml)^<D?oTI^QD<~rZEvctOvR!5O1N&+)l&?my@;(*ePmgUx!|A+FheTNKa5Yia5Ddgq(hFNY62Uhj4iQa;P@Uf?vi~$8?SmS5RDKPOl3t(ATsZ2FXt<k(bvw3Lb2U~(X$?x0)z3-OI$vY7pl9D`V5VeJT5Q$hFc&OocIdD8SuF|@SdbsA`iv=8QPDmu@?7If6y%>#ktf~z+*wKkcih@TpYakv!2J&L)Vbq8$ZK7J9G2$9DFP5nle1S|*ttZP*2bBoq$HOn8{$^rs7n;O>TK5=v$|1d-#zYD92iQg`#04b1984>vq`;W2P{G~rswRfMHdwJ*F_@)U<_xrrT3$}S@sysN;_G(yk6T-vB_uqU}la<nE?DHo^Q%34#h%rpum+_=tc%`N%6g<_(pzg8I)L)uQe@g;J;xUj{7}vby5#+Y#6n!SfU2sOr=z#x;(RY)IjaxRlEMmJk%Pb5~FS}-WD;HYi)mvdeA|t$aPY$slfe4h_oI)Fj2K)fJeoHEH5?yRYU{ORQCO(Y}kZ<v_P*}@6WZad&H<2c@1JaXIDd@+khm2EL7Vi-Ui*)$hx6B+l20Adiz=Q3O+B;xeK`_ggigCXM-N1;+hnat$8*H0d&?7(irg+tR1TW2x%Di(L$h9Z08|@H1{3HH?v6=MiL)X*cn}sAWJv{P>Lyf?1Gd+T$!21ykX7mVg1&+R$oSmc=D}_{i&YMQcgz8$jeIjOtAh3Iui3#7ELn04m?N?Th-6kc7)g%iXh}m2Qs_cD`jRIvFkRdGNH_PNJk&YGGiF-h7z<5Yh0u)6DCL-`DOGB${$tbLJCo5Y)%Df?3964!1Ts@yhXfL^Y6cE$%%MCFuTQLZ;<lml_$B3rBqCM$1{0C3KG~7B%7BXTGBYUg?64IjZ7`^WKU!##Lh*L6mMG0S&U|wvP|i7-|6N$p7|UqJPK`+*;Yn}>_TAC%z3=zxHePtIkc<n1hw1%s7N!!BSHI>u}}<LygB|AgfxTbnwB^U=sDufK%mft0sgNgp_cVdEwU701OLs|k`h1f6ud}#0YT5#&8LaGuQoC8EQjMKV70q3d!)hG+-@<I>@a>K&-KPPx2SGqFcx=ILZWw&dM5&Hw<U|YQZi$39W3m7K$({~$8qlAFtPD*s3*OFYOD^KK{BjU@_Abg*2o7pTZfYvrFSl=D-QUA=G6!3o1kW|9ZGN40Adqc%EKE`v=V(<%pQ#Knl=~)WL{Ird!uu5YI;m_t=bk0d)##cm2{iCT}%+t=G9=584G1<hHb@d$09Ij8lE~ck5Xi)hk4|D9q|k_kW6|#o~_ZeKP)g(=ECbnqS)-}fMaygOLT&gJy}f={zYf-vAfIkm12jXX^{@O;b<FnngBkBS1({7d*VC=GFz`T7Q3vG|IR>2^$?e`^`tv~qhD$w_%gHb-Yt#E{dT$uJUd1HSOLS~8I1D1T#J9`5AosI;dDXP`vS`!(ZMf38I%KbHF~|~?;4K;Dbr8h+}Kl|O#O??l}sBY43~(&`0cp_SKUN=1p>1kKb9$1uWB-cZ-Sr2o&Dzo0VOd?Wm{bLSOq<<kM`G}(B)6Rwi7xorLw<~90LtJX(4STPCrZrrM_+L8&%Oa<M)N5t~p;!d(hL1=qXxZWawG<5swSIHWpOi^Br~Fl^K&fdYSKC41wbVqcP%@g<OAr6^0peWUsYwPdq=$feb*Eov|kGeYCCZb6mDAELpiuYDfjl3TH=bXrgjnQtVKk>lGO7`>W?xQ>x}e9n=cj#Evadw~+`8B35z)u@8bJ#7b7`{V`S;2-MUnp=SBtYzZ_WqCkRRpg;5R!5Gl&QQv`Ke*f3mUIEP}*))#UkR_n8-^nZf#`x6btjU_r4wHQA*~utq@_CBA1WlCxm8QdZ1Oqg#RqkedLv`c%znFk^q>D&Qa4gDn5(0mD(4?D@)X6o_Zp(})r?J!6U&>Q>0{<kh+)HrYin`ugf;3Q4U|-P0`4x_sfZ&5FTB^K}&jT+!gQ~FtDBifaCu{+{a&fDM>L9s}^9aRyboq9M)HRO^J}E|twGU6C@@Xy3Q2R|zr{pJh9~MJAt!skpB6usoqJ(Q0=>Qi_quF9vAWFo=9d|H>>Aid`o5+=Do0161f(aK<q=zk7-=ZAaz?lcxGNi{tp|OToI<p)Y=7*7sF<fX8_TMCT--oGd%oQEdA<?XHGAQ3ub)|1{#AT?WH6x}zS1Q>5bKPs$DajY9nIB*a1zaQ+S^}ic&fot)l~3wBe^gkG<8~T?fS*2g16c{wFO<YV3sLiCHS(}hpQ=Q`uQhbosv6jZAk6<%Qz@OtOMvK+C(4|WWhm$=j4u!3{#f^t{!o)Z%SGj#$q8(>qEMiG8=Q%B+u;&w<_QL_c*RI=)&okZ+BW>jvHrD%SJF`dD0!_8F39o1oR9BrQ@q!q!34CBs@br+-V+)!W-q%Vwsd<O(6Y63Fql#GsC*Bc=ExFSWTp`+d)&E@B_j6_5e8nWKv+O$ER7&X22}3eYQh&rGgUysY0W0^m2NGuHX|@!Jq{R)i*G#f#`<L}V;v|E72VRJG{w`{iqOy54M|H%SSCFMF+cS3l0rHG(|luMg2Q)wMtC>IEmBB%_(l*(iDK{A!mG+!-dBvjX*CXfu41`34q{A-5=*C)_CpC>RbTZ9(<1U2oXA#go(2rv!@yM4APC?vu6w7SbTs%@)_kR=94JDRgq*_eay>=;HnaWQf3<mVjRF$))NFFDw^G%>sDmT1E5Xr0VMcm%|GL(iABemorLwvk8o92#u2RYS>*dTMQ20ufi^G?}2?}q#%gI664G~6V3X31`#Xe>)DU)IeJ2l7yJ6H|diBep@Bg(gSL`edkDNAO~QhSex;@E?&US}T1EJ(+5U}08$0HA`TN@YyPA`QYQ*%50bR!G@1@ZE!Lhf^^D%;-EuCtz&9Cv2~ND5MpPHC;<IzOE?9TE*ij<j2ota6CLmX|J5oVzelv+p)+$I+$u(4CtOCIb3{UyMXnW355jji_K7VBu%HKwu{kh5qR901R>a3;<x@V-W#a794Rl#?bjJ_rBq<C{IjdLi9S8~dagwZ3G2e{i}>=)WcBa>f7QU7t3k<aC7>=z$gsTMAl3C;0Ezktj{s8%0yNx&{!e+>L;IZ1bF72cd@-`CL{qGMZCz5x06`B+H1ruf7|Jfy!&P~|)<ezAmDDxIMwvXWWMn~B3cGWrBb+?!ID9zVGXQ@kMxpeFvxXx<gK<m524c;>^FyTq?*ygm%mG_(1oHKpA2mMVn$dO>XZkJzo8x3dREz|sG0f%mOg6(8rMu=Wtyw`5XNy&`;N#iDBa}M{IV#jO(Slzww9m)?h8Pr{;9Lz)ZAyH-WC3cd;9OYqZyXYxe-4`cYz*RuQwFi%ovnx|g>$7HvmQVLZ6Cwv{j)SKA*ZIsXCbU$mimaO|NOY35#d9^e1gX^rhdt`NDnd@aqHfhAKd@!X)6__uWG}IN>R?3EFQ!J20T%`f*&jr2}Uf}!`NdCYZv{YCDQ1o7YK)e5uU%;N&(;8-%*w7{ONyHWr)_F9kH#Wrg3OsghbJHK;FEYUVolh;!gL3mAC?s$;ZFq^1RW7Hu^R>&5Nz@7dUv`d#}!#(@=6Rmehz_DBs8vZyahJV|70$UK|_zQI&<yw<|c!riKgH1tFFD5XEJkGWT|4Z9AVlj>>=}Tp0Bh98_-4n{tyx`ii{|c!^I4PO)$~k^YuyQ?pcQ-sVW_NJrz#PJS2yjz80pN20gzI0TIMt)KfcPBn{w!u<JoKP{l+yDCFn>aZfs3b0i9Lft|`|J9A8h*zs1UR1!0b~p-G0G=IYDTg~&Cg&CW=SEm2WhDs{dOx~kOO|>mt9vb{IMg{(j6^QH%#EnNkcClg(;Enx5({^Z;S2Jo1N$S6tycDtPJWt_8Ur{F#~k9-gYv}7IA4Zzj?X2$BHhQk{b!@gIsEIm>G8zfqAxK+`!|bd0f!#oCANxc5xx#?t(-!aMn9T52L1MMe*@{Y!NfBLGjrm%4YXA_oeQ?C_193h<}5GG#)fCg^Ec2+qj?QjA};!xfq{iTs}N#x7KejY#&QQp7ifI7&T(cSs8LG<di<N+CllH5s{*(!K>9RDl0CPXI;JR*vr$8zKNa6$Tqk$^_4EUmpv}{al}ZRO>k3t=SM9xEU7{#^7WWi2elqW_HJl_JyG`F<dOD)nvk`$FK8=s?rW#O7y(V}H%6YhR#jQ%^Yl_LVIb3Ckv{HYhj>#<Z&dFI&>8A4p>Yyb!#TlxnP0WHfsb-X-|B4V1L2Er}m;;dmJA5dgg=<BGA9TPV+AB5|;h1qe#FWu!`Ys!698uO5u~mz&CCf!Vt+Z`6;!_NLN;0t4`FGH3;uZE)DxXHSfj0vy|4$-3q+mg=M*N)vn^&bOGxjaW2@G68G=4ByR3yu-AjGI@k0uIu6qVaz6J8-kW-PD@5}^QLgJG<5S7z@kmpwUXG?sUkdykjW5CcjW6V5#88!pPOf0b4=4?sjnLAXgy-;x;7lvWs5QBG3ipSDUPxiwpqu#lo<LYy)foRK%R?x_AcZ&zecl6u^51Jb_9{O1E;Fr%JHh*vP1koL|F@Y;l|o5oE@lywkc;Y+g(SaB*(n~;v^q9J(zW=>2>kVE^qaYDF<8kIo$KnhtWL{cuu@t+8ANjjk!YW&97JxS-iD``l{n)nYFi??O|`8wue12wYIStSB3lf<9xu-#(9nv-7eclj8AHht6(S(q{*XF_uzeAkx1tv-ilSmy{h-EBabL`<`u)xnfLe?@!4W|l(Y)>YA7Yf(=MX_tQ}YPh5jdwHR=Cl&oFDa5+kbFEYvXSB3=Rx_m8^2Ybghl&ev)iM4Q`z>)H=0(nrDUFr72L1mIjRPb!GxnIslWB5oge*E{c$`=vq%+F7Duk@GH=K|_xt?Q^AJ*$fyjNHWDd`Gv1D#2(Kja?Vruj`fb&~mC97>DZ&=wWu>{NA()Ii2^wWvET@-D@b3c9;4N4ZA8eIJ$!v~<8*fxQOHjzo%l>wETF0xx+(Ss?Hx3`;OcAK>F-k*vM~`HmvNvF2CQDzw7alI7tic$N%dG;bahK|<3y0wI^`&XejUR%Qy=s<-TdooTwf*$#q}VOi3?6b-HzI|e$ZFiOl!2lPXfM#!xYD<I8KZg>}#qfTZZqx^6zp$+H3LJ8gSS$51Fnc)GaBs^5BT7hE2<=EW@y>IRJTM6{b6YLT(ebLEaIw<`3zk#oOB~^Y0P#0p&<b~RRr?QMpyq45KQ%J5WEHyap2U+6G5jo`hHWrsTAku??b=(^J9${aOoCVc|Upc4+GN$$e?iZ2pl9Zk1bkq~25{4f+tDj-)SxCdxU>aI*x}6k!$iV4ONQJmdv3|!w#i10MsthUA2_Dq4UlFtXE?-+tSzFxJmVIc)-@u)z(kucNcs(Y9kl|G{G1lCSF&U@xwyDmk49}uo3-YUb{jjT8r{7g&q;QSe8u_ab;e{5%CL#7L35)6&y^>tM;3<J;05|BOU)i!pywzJV6)cX7Ko?2;grXb!iYv~clK$_Y<Fa+1Qw2GLRx;(IX&)xZ&(#|AYu>jYV0QA0_ef1}Lws^YpbJ5XO#5peChd=#h`T##Fo!G{pdV>2`D7!w)#EYqi^q#h$2`4Dt{{W9BdE9|d%n@jtULbo5RYGNonZ9|-r1m|y=hZB^Wq}P2xDw+2w}Z-;Rw@(-`H$Pr@u;PUg{DEJ;+8*vUnEtt(H$tX=)O{mU7*%Q>?fWmQ$==ZL#gK*JzFUs#`130QNctk*BCZ2wg`AriGvZp-A6b^6;>&sFLzWD5p(nRE#PGTRR^~{ByF+aH7Ubw*IY^k{ayt8Ye}3u0p|l=5SU_+d<ym1^vz9t=dGKg77^PpizdMpa*o&vo<;A#xVqq0%Xl9&{&;wMi<@ofhB=bkzD;-IaWx)M{3+wV}@N0q%o`AD%;v$AcZ4!F{b$$&QaiU9r*D^;nD(|l&q~i?4Bnm&(k;;f=nMXOX2e=0pboS++_>wp)egjvx>P0<=G)Hx?~Xx&H}K7+|C_-Wr<+zQxekgm4x>Hk^xzLe0Fm8@PPUgUGni6TKC(0z#gAT-P3o_S8L7gbxG)^de(F9@niy?t%p|FM7mQUoEc>5sAfcyO_)>nb<IE17x#Hsw?GG7`=1COnwM!_g*t)Jw40zFzpo6l9dS<EPA%-dCq(kyDn_5M6{qtAcPvV+2kGbuH5zc7V~MAp()2HQt{g<lF82Cf2%MP`aqp<X5u`63^c>P&KnnF|3c#3~jWIhd?I6Qm$Gy>@7l%?ei~FhyC>aBwm&*_dan;i4*IwLHyNME6mW%kZWtB`(0qf5Kv1g`q)c2`1Y*4?Xu8_bW8Wc93X(rlIQI#g|nFeMjJ<Xlp?m-L>m82HY(6)z9D`{!_=dbR+S^N~p&IKJ$69*F!sX{*3f0%?)4Ysz%;e(#<(0-I+dR|5Yuv8x1;QM1%U~zkg5pQIz#gRRXhx#_JTCECMWv>&=ba!g_P&cBCvugNS7oSlD3t47%^*&4z)wh*)VtD`dVGdzR<8*H>2V$Hv{v{fOEzwTHcF!vl*WH-;4l?4OHcNb9@7vz~Gf{(xP6EYVIr<9%Bc$ML*=tMmk*6?EUa&Ji^NO5jcKT1D?SKO#z>1INo%V{2C<Osx%kNMaBsG~$+6yf%LG)6@2y;}DnC+GuTlT*g#Qkwj-(F;;2!FHkmj!^jZ2Be~x4#eqU32t$I&7os$&MM|pJB`oyof5r8F3PVlmaDFv$)~azUf0TECWRZPCKZ2AqLg?jUT)G8<Skrv>7EGg-cUYyeKDJQgR`MULaEX4%oxq7M8zhj=vBAgM#V^7-ADb_6~43LxP(d4K<=WY!u7nF?(@~vZ~n!PTy0i;Vb<+@C{9dX^tPEfw_g68<bli6>R60mw^(3Kd!4@$_*6b(!)|Be8O>ZD&srJh&P&BJAiLlrlZ{9J-Lr@W#cP?IW$8d!0T4M71N?&bCIkUha6$s`?SGO=SgifW4M4`aOJk~Awv%~iI&1gV~kXVEaIC;8bx+Ihm-N0lY~Tat&PLfe>%}2&Cw(_@~8*=Z!zE=<$4d{EpsPN##^lRvaA8F=LJ)i?ZOs!x|zqk_j)2R^+4sMKcaLI!ua1n8_27mheAQ`G1XfUZ5BV>vkfw^7RXyuYJk~@8^380bATE>$s;>n#UNoZjTf9mk^&)W1`i*zr9iN+b!WCO>jlfUo+EX3__qAL)SJ%I1+6r0^19aoaR&U}?`R!HQqTo<k;OtOn_3~ivKYhVVYMWZPD2dRnTvp;L}#4xGu8&exgbgVN3pvJi-TJpjP{Wz1(t}E1M*FE^&^*k1&8>-)(c}n?*a-!T?nT7p7=#Py=+M86roTn5dFyv=;!kkV;)F7X=DKN75>y~O!HI#)g7aO_E9&%sJWutq5v`*AMh)y3MKMs$)h0%C}GD^`8ILv_oOy-44Lb7u|AKB1`(23TF}9ISH}CMq05GG7sdR#M4?)#Uc$9E>l5h2oH*pr3!O&baqt}2dlc)4-@;2Qc@@FRARi?KK8|^nEL9_uEu4${LDV6u0)XT3BZHopV^3`+T{vIPLGt!gW8fQ5-G4{Xn{M|~wwiYQUblc=nTMdW!Hs+8V^vCK#Hg4H^<&?h=>WPn1xG%|->2DMfJ9Aw8aj^VU!`Mr7cv-r^I7|MnidfAB#gWbx$dElKv+%@8o-67Z<qfwj+!j-YzNz><mWM_71XynuUR#W1*ra)BcxCfv3Ds-5n0vdboESeMAjYvL<0SkMJ`kUHp9U2uJ2J@xY*$4HO|F}8L6X3Bkc+>!}t*eI`Bq=2V0`_C~NU)f1z*zMg#))TYE?|vECDbAz+>qU9POUIS&h!gd#I<i07&5#8VS;(anrK!vmSE;q0ID9VYj1WX@(Zz(>=*6`X7cuP@&e(Ec7gLd*W_(!pQ8A~6|pgLC4SAiwgICCNB=DcQ~hPnXe^`8p|TSUF{GJNB56h2;BcSAUPRuPTK9n#hEw;>@4_AtG6IPR@E9uP3vkt({p!9BlRw#dxuu_yb5FEkVm;m%TZK9}kt5CwB2c&o|;42Uzj~3d=noS+J%sx#g+X7I1VC0<GD?$3G8#zkWvPn{jmFt-0Jk4+h4c%JOn0zJV_c6i>W*6(wxsh5-WHEA1i4<Q6nkl3Bhk(0fJ1<!&5$7bhvAwr!-H7Tv8on*jdfA-?P^E1iKT3e)d+y<2!J6a<iN{m0JbMZnRxXJiV)A%y8QT!1q0+0?|1qXrmP9FK(?+fXG{*dEm0Vpsr8TLy73nRu|XSY{Gd^jmyp2gZKzMyToV=#6>b7A<ulmeFMe#l6>b1}x-g;H7!MYHF9Xw>=F4rnHuTp#!R~3ScMzmi!@mOCvjVp7LbQD5R0VQ!7EX|CAUS<W+?aO3(jutj6~WM;54K921+pJb(3geo2_*Oo-1H<8defgt5yyFln6!LRUu*#yiXuZ1uO5JU*v%SQe@mK@Xev?3|QfqUiBl4hA-}(eNo8p@Hn^SOtPw5Tx0Z%byb~Q7Db!<m>&T>)<UsZ~j)<MG#3k>*%@1eTU)2jR_xe=%~tpi!dY1M=-g(@K!6=VXN)eZ>T&QSJ<k(e$b2#ev+L1nI(m=(zM67fpBwkgE$|F_CIb$)-PgpR@-%J#xjLjrZJFclWC&C!UDzjI}gEgt1AyHQa159npW<Fa<HQR4xFi?!p4Z2{NV;cD8xNp3E1>f3T}#C95<M*>XI%EZ8SZUq?Hw@U`yeFq&Q#OvYy-;G({aPUUEtJ+{}Lc++ZAAsoRRSM(_#2=`}d!yS2j7y~F_W31@B|BZothO0neaxgS22mVzNu-m5?ieB<PtAvimVs|AJ2;B7+-g>@Z!Rg(m@zY&i2M57-S`zzWW{z?3RCJpCQ>1H@Fr@{)rKs4*JpRWEA>xr54(LWOvM!UU#1dx@!9G2)WU*MqYAFC+V>2jK<mMO2|Cnx_#8rxtsn+E&aa3O1G(*uBFU`#PS&UEPwaJbQV%1OWcd8C$=&vw^i2!990Ci0}AXa0o;PShv>rRs}cC_w;pAJ7ub|Eq%>+`DNiUJj2!#U9R^0eXEUkhc$!f;OXN*7n)$DSjUg>PsFDrMIC7+?d|xBGA+s<Q8r(pLHOE=E^Q)L+2V5TtQ$%E5(p4?l3(&pCgGr;mfM3KW{91dFfxum!8_a=-@XUGZ}T9Fl-}vhy-KexhIzUBX0tEaG*DGLL^^&tiS@3-3lmJ7v%hNTEI7SBC-Y_QS;SzQ7@IuD~6Yw@q=LEsdz($p*`}JG@JW-#uNn1L_D=8m4@+N0|uXqxJ>F$XJigOF&d-$PSo+?`Ho%ig5UgyfX=}stSA%p8DWqYDC*=z=*?jUO-FFE;-QTBe25L2E9w4ay^YM|USv1uxX(mvS?Mkjtj{duL`Ah4D@UE8);-KKI4g!77^i&9VV%?&x}B0ES6I$!y|&m=q-LofNipkw26~6HS+*bmrRUWOKPGDy;LQe8&)UKjttr8UwGy#Y;gH1Dm9aNs9}97Z;XOjUizg33<&QPN0<%&BR<i>@uo*>BXBZUS>B-k1hW;ZOGsVWuET=0H+lQv50NN`%R3Ye7523d}{_sE42mT$a&#d@mug71P{MtVb#r{ZWJqFBWFCc>hr6G^AT^hBTJP~Ao@Y}~z3uaU=t$S4<Ne07-)fIDRz%SC5AsB`h*dSZ9Q{M0r6Kwdt+%f%w*^;407`Jf3Tew3A>pv4+Go6uGseB$8Eu>}p4aUMj*_Tk-*U*+p&N5<oS7;(giITcz5CwwttV=24OHOH%VLTSK;VF|#{V^7Wy8J=cM~Z#0@+F^q>Zf+iP6c((xZ?O2p$)xjP;cd68>4swh@=rL6|o5@*egqVV^|z!<pyvQYgD+pCHlxM9Dw=paJZ+$Z<{)&DYUTHCaTOsd17&cWWZ+P=BSE0j!g}u^ZvQ38BH(YOU->pE7%M@2T_1s-tK1EITOrTzNwrgXt;F?8c0UZhY4&R^N`l1Uz8z{V=)MT))py`JX8uhCdoujW(3QFzC7C<<^6Tx#N7GG6xp(uN?M$g8e7;<F4vlq_0I7+j>Py~G1Lb-WD`Pl5WO8_=q_@u0#aX6<|skq17;6&qDTu$8iK$j&%YXS@n;v3Fhdx}I@xx(cAKOaDp5x45W-7ZUM!~SmFS!Vd$SdGrTVOSQ3jqBI|TBJYs|RzgL6zBjVXu3a=Wc)5s1Bk>9V`&F>9V5z8V^38G5N973f~7u&5uuXNqmVQ`YEg2yR9^TbeNhVu06~HQjivN?627=MKHoa3WNK9~4)qN(r6hd??df-|1F6(}=Ny6@2|`wK06(x#K0~E)9SQodvwem$#pahw^Na+ubyO>P>8gDl9a4Xp!UJTfwtc)Vyol4%1Fg@q=v1@b?+gROGiMH092VFipD0hy_psq9l*$<Es~tklW-6N#Zf?XvIWn)BKU6Eyd&S9X#>Yy9=%bYKM%d&A@QqSv#gav8%y`zeb`*8QBI3@Uv>+>MHi#=6MiuYXU5MeawYPzr7#neLQO}2SXs1l!FOhyu<?wZr0@jcS1xEvchi3)Upl!gc-Y(*#&s=Ci{G;Xf&`Mmu0pP>o$e-j|b$Q70G9jE(Sgrq=@AQ>(8A}U?o|-<8ws9#{f8<DldH+cp3QCMP&bjkG1=-24_-X13|GFn}u=*S?ud<56KGDu0t^(w=B$bm_0<mk<dFS>0<7*upu8Jwqw)>0RE|GL8MQJQCp2@%y?~v^JF}GkQ3$@zYq24S~mY(705EFkmXg?rbHD*813npLIkwgBS%V6Lz>|Bugc>KupEHv*1;%MFz(jwY|S$UC@E&YhtSPAr2~@Emcu77I1Yh9eC^)qlHyx=Uy1DZR_c!^;W{!4gb|U9fs;K-);nT3@6V%^bztm)tnxp_=)S|+i!E{hj2-81P8k-RMFtdo*;FzalS#e2V;0s#29#8yK6~+{vQoy0fwUZ4BwSqh=yS1$^#D%l4Ur+a1L@(YyAz8W;bA0#)*xP!CxgJoX0|`v`?FL~36CFiMP+py9vdh?g_u1Vq+)z2c;e(2n}9x};y4JBd?#@q5nB3cQ1*8z^$8D%8~xi}s~4IcpoO(WOZcuGr~YE)Yw0XY42mm8!dR7O+M)72;;Y!yrt&+ER#=vR<IBZ4Nl!?EANmv*7QocPWfD*rHyz0nVmfW6lkz@G@{95s)jlF13QK|Me2>CY3+6Du8?`J2SE5qDRWaK!rcLqgnbnmy$NXx_Bm(8!_Lopz&l*=qiCPkzT=Mj2`^dCAj&56vq^umk@P||Sl_xD~n3bKi1i>Jy_f-1#zOWDw+9MHq*jB`lU?WhurVt(GE782kzziaELt#KSwInMtVHJdqIk#nD|G{LB=OgcTsJYmQT*$@9Mgj`~BsZ$=XDB%Apsck$Byi<xvvjullGb1d>ht(^IT^^`Q7!$-(jcYep%fA-K{^3jXJH+#S5#<JTo04=nt>Bb5B}A+=+lJ{FY{NzN9_*Gi*`D<JzD%EYYV%>H+k4H2NyUkh)7O=Dw%4(4ecmx24^yRkX!CV)g3)=b2rZf>3TFdL_!f55nwFf=iBlLLjcnP^;;nZC7&*fxXh_8ta`P}d2}MnTEC{>qZlx}8MF5Ryo{yK0ljNnImZmj6Cw>Nv^lZ`;#&4z4;4X)+xQp-gMbG-XB|IQzgTO3DiH9AtbTa|{oKgu-^1Lw-rJ`qC(ns>hdtGL>d)_aq3M3H_2|iu5{QYgjd-s*J!)Trv(xG~=h23*4Vr<*0Qo1J?YuH;g<~w<n}g##L6a-r!&S<0qmY9aX+_&Z&l`Y~ow|HaH%ii!qEQUQk6^&6*!cLCd_-aG#g^n467^@Z*CKPP$~keXNO;&<s^TDa<4rh>Ojt&Y5{NLg2ZE<S{$w_RLBA`#a+vw&NClOBZW>OJ^8`jcZO1M0vWX0bDm=w#Sc6nL*cAk0L<n@1?DrOS55A6Bd?p5AwB|XxsDN+y)lt|8LOQu({8jH3NZbw~mYwlwqyy_e)GeRcX$`fU@#+aM+THVG0OZ!X39A&$h@iF|VXA8saE1@P-@QXJ<WTfQ|6c<x<Tpi6@f5kl>*iQqH<8`&1|-us2gVV7o7=~&g<jtHF*DTrjRA`PsRqKj+kO|%cB>va5j)JRQB8HNSKWTz9JHokF64^Pre1>BkUqy7IRDae2|P1@h((LrJCTWNlXgMxH*4pO`OX0+1ahPc$v*@%fKz`+;V=_WRI{7fqQLj{qJ^}mU}O>rC@y0bffRY%P($6T;2hx`%R=&jFcol4=_&`>jJ3I<`og(BTBFvLB)lgI*LHsMt4$juPSoqPp2X<nudr?8QfA#;KP$$Z18cv0;ULjIH~TgC@tw!+WDh$kQYI<VNET!Zm)muC^vOKaxv&it!<J+4;G9t+2*NP3FJ+iR%+Lh;O&mYDt}=)=L$*S;a|opXde5ynl-Ov#DoFUCrjrh82#YO44AaG=L8!<F15vw>MrwIY&V_Ff?6Y#I_&xeX(+V`_={6xRu|pcSnZ7$!#~R(zlF!@RUcsdpJot)SaVf258eY7fDkwv#iMjp<2+}Nuj2#BRbBj~W7&@G?H&q@%tZB=$q0@Udw8R1YP!gd+$W8Awu%*{s)U-_NbWSoLt;xa^(qa1KKURtplq?QGX=2k{38E9;l&kwAF{cSG-yE)rl9E$SJJdkPqH!;L(XI59ThyhXEAZCla!fTmPv!X)at*~$pmPBj{@%>-E96OZ!uVQ**~z5M$dK^wkaiZ5THsmm3U_W<JkJNODTMb>R8IO_80E<{do56?ZC=v-_%I<4LqG<q@#dEi2EVg5lxSCq4m=}A!9ccAP*zh4t5_XF(sB%QGy^~ODl{=$k>i++2;aHLAVedKw0XjGA=}RD!8_-F=m_NdvngLk_k(g09SIoaZ`N^h)RAe!(yp5({z}PfgZT#koN;5U2k+QVhvHuGU*|m5N(<3v-=lSftq9MC9&ZDn#QT3VCSn=BsiLwDHAPB-bs*m^!m#zOal@$X-8Bl}u2Obu69CpvUeSqgz(mdRjmUIuhieA5Bq2XsZaBd)GZL;Vxf)2U*2H<$OsMl>-Ka+)i&A|pd&Z>K*!+Q+T1O57mRvZ92i~ml;am#n_*58h1JbC#p?Li#m%;8F3i>H-4Fu62?2#OXxpWsD5}&U}kqEaQ*>0o!@Jj_nd>*rsrVhG{Hz(Bc?E<UPw3`*E<RHEvWxn}W2^>hAo(SJqLCL?-YW^Y3-;M}TH@mMfA=^G}r^_$J0b(!nTSt@X1m=)9N@u|Uq}I3QlE<wma)Z*%{)Z%~d59gM*cE&i16tGsCPMH`rlt)nl0^eajyt}ly72pSM@)MGhq9}<uQ$lv)X=i|=#0QvgXIyN-D(T1;BBETX{Th!O`GJ@Yr(KMJXll+MFL0yP68dffn#cRHWeaC(?BCNON9wBgi)&iQ9f9rS$IP+@0^oDM+QYfbDIr=j0cSZGzXXk8iz_{Ry0rm)N=&_MDM**X%K{I;2^_-#ep(e-C#_P3SH`xgTDn`vzVPQ7^q!zdu1e<1#<z^?X@H$N$k2@n$6gjldIpkQ}SnLG?Pa?k;o@vF+WcJW5^EKQSV%g8Wz^sv6K!v_+EEc-XVLe#DDJh`rpJw#~&Sh;!RHEOQyv4<`<nyhm{v6UttMl<?#PSmhe5Y%QulRRuu~5$JHb<MX8?huQ{qw4io1rssAcQep%^$=t%J-vaG159(2lMgG_PH-E*j9rJ6vBa+eWuLvHU?Chy>r(P2x6Pl=G*RUBSc4-ztD${YTR?%uiG!K)}Klj^}K&y|YbyQDn2th|Ruk*-DPU^hEvZvI}2)dW^?!j&f><vGQadr6@pRXu<2y@uW(rHWO2VCTl~OgRbR<T*^Fthy<F&kj|jM0WX91>^IlIBxy!#sBvEsb)uv{q5LQTd`{shYSlld9HdqGZ(6A!dg8rAF!WjMpQk*tRs(L_3bXC5SWOgol%I!$5h0sD$R_k?;=ASmnD;yGD?zQ^Q00l+}Mu<H^^Gr=T0@pzERRjav47Kd1mg!STrIc|G;37kYO|l#(Y=?-6Qc@M1}=}`JtIor!-eHiA@Wp5*pJt3TcWjiikE4>yj8)cSsaEW+Q+AAYFbAj%lg)oF5kTsU_a4{1htK<tK#-h06jt!#)R8gU*@ikGg{wB(R?eFyxPp@nGJ$k8E}qsFNny5=d|r`auy(gwmxVW}@3{OPc@gGjfalwOFvaxVV^@YwyFV3AS0ol(fZ4RCo{vSq+lNp^C0`IxT^Ojvdv?x!GaW-MLPu6I~`7>ZTc@lV_*q&fHcvPf=$%cwMkbwsxV>KCf|hTe^UptLDYOZ-f~;#YZ)XL2v#lEcnA6O;N(e(3(wbMw@u=5mN7x@;7AG%9hQUlvS9ZG^t8&Hyub<7c_A!l|0y_Y<)lviAxjf$>Z&pYSz+^?KN-en@SS3rVIztX>#VxIoMKqyD(`M0w!rekA1gZ?m-5ocIud#Mw!mVI$|(s?t}^-WKqL}kxZRh9U2U`_T%XUVLQgn*jiD-eyTdgaKeZrOrI%y3=D}X$Wm<>67x(=XY-&#q1Dxn2@TCjn}lOR`XQ}nLn8GMjkTnY&89JckcePm;laYfL-Y22-yAvy^{CbjTek%FZVM;|*eJuPBT!BU+M5}Uh=359!hav{=uwOhf?U5}npmUrZ=T^ijnqQ;5W2*K<Q<!gpMLL+($z9SSBXV1cFPD$q)91IL=l%1$LF52dmI%+971=e41mK?FnfkLY_Oe5Prh!EzJr2apHZaSkwOs^MV$_m37H`iBygk|O$P;AsZ`=~$U8cDY;)R1H9vLDTTYK+t}Mn5h<eal>p8`2RNb5uK+U47QncHa%8cG4n36>$S(ussxfZcTZx(MJv7_`U2tdRTx1~YQVK$bWmA}|}hWV4SXXy9?Fwn`pMzxGyBAc~u>5ffA_?e+8_Q4VH>)`0%fGj$DBx1X`n<H$m01Gf|C>v{_8U-6iW5@pHq%zRAmzS0V>Ov=_X?Z1{zT6|(4N&4?ia)a%`mx(d@U5Zg0!8;6J3pVFm$;C_;lSqDNjT8q)Y$LgA+<-TAe5C~%7d!GoDj4cv|EE!i`Dod(L1TpXgbO-KNK!EMY&V|9-qJNe*EqAH%f=ETgLYs<(_*KeCOPYl)wGhEt{iG91_EXL_yuZ-d2Xm#-R`=kGVYR`}-J-9#7P`{t+TL*Sy^zA65T`+>m<sE^3575P={B574K8suu0UMhdBd%>xe90sU$OAP|WFfP#fWBqCKG8c_=w%M9V{dl^j*O}auX6{d-qld=`rh`Ntu&4x~d*I2_0v8XhOpad`wEe9^J3js0VAd(;|+x(QRr9nuyNm+!TW|2A@kIrU77PnZKMc;iaJ9|%Krv_WIaT)}*BqZkL5+ZelhNZ)yY)307CdX`_3v*_$j5Dy$tWQkWd9jSIZ>w}|PLQw|y5t>ud2pP;2%V%Jl>QJp2Eq4c>J{^-*UvG-(!B?!!DD6`#6l6AG}%)DOk_jgi4oXn5D6q)n0h>tXJgeb`ue1ct=^Y5q0)lLvXOcBlmG(1ru^-ieq8pxJimpGBj^tQIe#BrD|=+Z{=iJm&oUqNGZohSh^;|l@Wyf}ND@b%8^i`Q0~2jF8;z#ovf2E{m2l(h3TCh9_kMi=7cJhm_OpYL7$m?v1_O%!>NR8ObP)xGy0|eu7$p<Zq#iaQHW}0cVR+oFqY6!kdGx|238su26g_8J>3Xckx=0sBp&OA(5LyHT2K&xm>pG_<FVagn*p%yA_}m@gWB<5s?=MtdQ4DPT9f*A?i;0}~bl3;W;ULC!az>aegh^a|s908O0P2%7fXUT8_|V_K>k8xvaP32vOpIHa1Vl`b<pit<29FfU*RSJyzE$kVl#3BU{s-xPLb-#Se5|~?_*xq3AgtcRv4buoQuo$Ur#v`!@gIt4Ge`vM2-XlJ7@PWVoQ}=rfDSHYy!FX<l^4TUd$-N<-{%XuH8E}2zX@tYX9JOKP4F;|hk-HAhSXUfY<@%_TYz<lIJt+=ol$fqr&-zuF$8TkYuRiz9D#uhtm0i%p|MFKq>OL@0yfqi){+b;LvsP~zV&Mb4dPKuwTZEfM2j>ukBOF>pX1Kqa5yFoj!2tsNFK7m^;B;HjRa^)GejLk!{syQ29qE-Rzu?x(SQRs(t!nRgaHk3-~b5Bb*Lh<iV&F*7J_3n0AORnF*iQl&|hC3C&mb)YP{&f-ay`tJeU#1@L{RReqW$K29*DwBqCm*=$PblVSSxNM*xE|U#l1FqMh=c@PCoepK?m+`;*T=;)3vCdHPY2p~nB^Xj}^?Cg6nwg_|}DUX#+jJ=Bkjak7ZCL6|S)OSNY*o#!?q5Cz){&0_1*g@;FrHsY@4^hSGjO?*r+ii!Q$U)8mm?K^2>fC-TONn$~^k$iwmNKAZ4=p`{RvHlGDj1!`mykwZ^Es_9&pa3+S(DrwuJ62ZmvSi>)@+jd)+9gMUOlBzgf7$>gKojcx2-=XJXHd|>$rfa@zX2R<CkozfTjnSy^x~|K;9WV??x9B^P%jS8*qJ%CAIP%jE5Rm34)C_?t(#mNyy<@qB(pSv^2eKHxa;`y#@_>8FF0*PbV}&~6F>ZYb;AMuWIUWlEf>Xi1`lB6TCoM}7KJo+VFglhxQGt|NCv-XV@w}}F4o~=$oKRy6&m_Ej^OQ%%k=Z>rfeB1Q}&`}>ct4*H#w_V=kF15?*71wNp4qWI?(+7?_EjIWY4}Kq(vG!Y*&yWj&WdRt@NFAw2YlTfw-!?e3EJlQiV8BS^LY&%?vReJ7PzE$m-)@NkFd;9`RV&+-KLhFTm?3nmZr-S&JoA`u(lEUkcoYV}ES43x64i9Z_HG=w)UKT`LU50u4a&_RqgiO}w4+@&Rgub6;1Ie*HCAG*ZY{$1^gXr|>@BrLdkfvE6+R<ORWPXP~7w#Bb@UtY#-%_Lm0DICv{5FjS&_omR5<G(l5?e>t{bdti@at0QDNp~4Gdd%9O}e-%+A22J5&)ouPjD<8CGc86|fVN<P&C)JD)ythyXm;DGh(yh3Du4p=P)P(#nl_RDM*f4`erJ2D07Futo2;&41=AQ)5S1qSvJVIAn5?WC+z>c>T>|^eo{@dP1FALJf78b-&0<}|dO9@!@q{j<cCqV|@8}*}iY#_Z8qf?<beW!OhUNT-YllkMq!mj!RDN`K&A0ocZ)l!E3t`w7m%o#MC$Nx^n9VzEAy<Px^rl0c{fSW}wyR-SM^P!1X#58qn__|FmLgpLw3}AMrjUJQvZ6fwb(Iy0FgdQ0N?JYI~4S)c)7v7f1IL}0Hh2sDyiMhvGmj$u6R>8#~juc7uI4$ZbSpKzwX<RGr)~TS>M1{~P;&d9B?s`P#BP)m=NFWyf76TMCpAtuNqB9qBBI4{wEzDC0*%v|9;4^AC)#C#(JK>w@ZQY28MN4-4WDM{jP|*Z2uD{xt@kWcrSb$xrXr<4#oDGvfkq(Dapp9Y-@o*-~zW{{7Ng<##aC?ITZ)FlR1zIFQ!Wti<JOAprLA<6=&&1rFR2oWWgn-^-a8rF<E+P&I2c9_`oAzE9#u_6kb&p<VdRgkH6z5xl0;|ZX)x;(oIx0ibDPC*HSwKFU)Wjzr<ZY+(fCkQ(EI^(j_fgsboDS7!q~BsCoZPassBuxIy!hYvF&+_z%8DV?eFUGGzQ>WS6{Dybhv5TL$dA5j$qh^6=M=DU(wnVD;s6AoK9(d;f9VK@VzE+dJdnhZ=Y=8K6UAsNjDw_5Ju4Jmq@`#^Z%@ef+2Cg?@yyOi3+Kcv#$`Zz*4->UxZ(UNqyBa?vESJkjgBFX)gB~rUW3Gs_6-6n8cUD_kcWlws>)uGy1=|_Rk#`JxhYt#ogR6fc^QO)-l~GhpT8s*VuUi|`Y;I;a^7G~R;SJc!hD){#6`99)0<#*s6dVuYxT-fSyF{?bYKLp+f|m3M5=~X#3ZB(|C+A<>!l(7aT3l(V>pb){6~ABx2dGn{cFF)f9>JGwuwm9fFKbGI1Fzo{R>=Zc{NL}<fP4<rC3QqO~udVi3BF)ZL=@p&a^1MLXjz6Q068SSz8av<AZ>~X}oXjI_IBrS?XvzXI@iD9qy2gpy+Ka=_vkZ(gq`L255n*!l<IGN$pi1F7~uk+8jplFiSep1iDqMf%HPzqu=<b3S3pXm_aBScr3Ca9JrWt*sh$RVx!RrrjY!k29q6#9`aT1JM2bR_Q$cnXr}CoAm5bHcqn;<66LEGt(3~xqaFGN2)q$v{(czu5(ZsV3Kd?D%01^fu=)XtFu#!-)@^Rzg*3+Xo$X{w)Z5wpwa$#G!&x_@nb2Q207(a`J|889>o-F@nbs9E<XsIW&YlChe(~GkwvUw%4NuzQZM8f{Zx<U4{LEY~1q#I6gyt#&6^-g$bz@A7F@_8S{`~Bl(tOn20OIg^<EA3oohtHt5EI=TAM|M>U`jvzi=E*#+1D^ECDw<!P&Lht2q^VHA~*;H??lQQ4=zno*)f<9cRa-k<^2wA2E=kw6(ygJ!0GjA_h(x4*^QO1>MQbg-+PNqo4y^e>Wg~1c~##MZ`BtGa@BY7^8c$>qUJzLDXrkNH;_J|=rC5_t~mD*2)gy@)4Mn<TFQ&IZ?HF)=EK^p@w;G%s`xIKDIpTN5}<n!Ddc_NvTML+Axb&Ton~^J9|<YAU6ebWvtdzrFjm<}z#Dx3X9#qewN^fivw2$oyCxZ`?7{K37wSd-ZN9%qH%!~_5axS@8ZnKoVO61i`;Sy-L611r&Z}^LZ6rS7tFNVhtsV>4_|SbB$9uuV#%>4Q95cko=wwKL?Mq#*K8pN&E2#n&3AoJx4JAtuWM&*uh<Yd%Yi_)aOd}oWmpH2Z0o0j5M)x)TVoE#~$E{<ki;w9ERGJ}kOD(MNfJLPd5w9>q6D$<7ibhSdt<r!SZO~NS1$)5?WWcx1(Tf5J^BaI=mF_2;7I5p-qXauHQJp3|WY42#EW-NQ`$*>T#OA~g;fd%w6P?jsM$Xy$wROYeE$V~{*f9Y(Z=Li>c__mTkezO)epXQrGpOUugXJ5d5~xB36b<k>1Ru3`s6i>O=VNtV4<A-j=S0UA!a8JRd*)79Jx$=k$x+fs;0{Hs{<sF#f}_$})~L5I@iF+EJq0!@xcI={Koll1o;+C^P7hGDikdzNi#NhQD&`I0O9(f@>D_A)-0&YwA4bRMJHg{q9Z*mNEWjZaz*;Gdzm<<+ASlWbwZtfgZ?14q!~u;(H)Lc7`hW_g$L5Y{g;KHFVOYaSoPMQB0n9Q=3{^JRasc=%VPfa$m@F3$CXRQ7^6Ya#{5>EXF=URr4cR)ij39lVv3@it2%akQxF2FujwUvIc^iRyF@NQd1|Ta4WTAr%+B-14Me=hwF14zF65ot^B04x3mOU`k9G3ob(9X@*AEk_mSq1!i8CGfsQPvjFUy(2!5vSaB*rkmGG;mdF^-n?|?39=j4LERXISWIm1#(gsC$k3GE2(yp={HQ__8w%OtB|TpBg;Z5_J!H6;Z_|xw$YUc_URDm@CrHhg4aZ99bF2t@`_eD!<Q7@vY`8@ru)G}usb1{Szys_d`7^v6_6o5OwnKjod!$<V0lFtBXmseg6e67H;i0k8HB6W@30^|3QnqSi4DI}z(IBuCZ1)sm0}0%bvdo4U*kb_nCKY+u@!)K(Y5V9!Q6>K2^NqIx;J6}X0qv5Bto#vkSepkaVT(bLy~x4IdpNRCP=!4*vl*I`rr9<@nc3F+XgnQ6x2MH2_7v+X(_}^bOhFqR?spTAw7BBQ!3{@0Ax1sWtCTakU`c!o>WT>Q|4tO%tH>qH|CKaMBoJ-FyW=a*QNDbvIbnlyJ(!Yc$Z(LltWtQcSQ|?p=&_hoS`C6Fh8m_g~pP(D@u|#_|EW<#<9s<8eVb;+|NgI^8{=P?AL0bU^8P%78-;Na~OCBJX}Ac$&g^@`O^NWIT=3+35puJoDsi|c_jt<2$uW^6FMNyQfV%lXHd|+Nxb$7G`<}NEL47e(+aqYgYRk9)J;}k=1g>DPg_Mkp+(q70U|!E;N88m`)q1By6Mw1tS4xZWRIh0w9Ad0L0^XGVa9yp1k*-}YE(cnlj_LVO6w1ju`3an|F9#K)vJ%jj?5lGZPvSTO$W#^A{(niXC`P+`zLNgubH~o^c_&GC;cjm74Nz0F0ZP1s)k+Ywq>d_0&z(Gb@4S|_fs6~LXF2*JM3~kgc$GMMpBryAR<0?6M-T5Oh)-Fp`fm~#DjBlrqu+z7*?y<?#~4rIVQ?LqytC;`?!(o0bFsUBS4_mq>vcr)9G*6oTRREnZFFo<-`NY1EDmxArHF#g~nr2^Q|VkNe`QmSKC`T8DM|yvQ~+9ZLCQMGs*+<l?vV-;&7L26<*Y-5713Vg0~t}_^uSn1;cpJ+qru^&x@~Lfe$pQix(YP{3+z*^E#QmlRw=d5xJZyJ?g`9B+7T1p8lZRQpwVIW4vJeS_cVBeNiGGk)KMm2j)Bw)l9h;8$dP{G_&il)hMK(ORF~;8?E+|=;^C^?JP!gH}(B{M!?45ZyyZ((pY~zL##*iHeFLa8RXs)@nAf7ck0Q&5p0XwFNUs~X;Bn{4_NX>pRnz;r+|xP+r+i1`3)UeHDR)wqx_=Zk2#7+PfPoRl@*btF`DO1PxU`mP<1?M_nIpLd4pB7oF_xiJrnbkCbry%za@Z;tNcYhCZ0#O+WW++r0f60fPCz<A*Daz;cNKAKhI3tts83yqH1o31#oaze-F`{)Yl-(rWwZc0Nf@)mVEgy`J{Gd7>qUA7tgl?44%!+uC*dS=oE!k`qdn9{d)q}6KCxTOzSY-Q;g7)4#NQz5E3b5xSf6A<us`39)EUPDTA3Hr(4)C=i&4FyPCl=Zl_A0&Yr!j$$i#*a)po?y;o!KlmrCU{!D0ysDTF{Y^WOH=qgw_khy2j+1_uBD$SJ)v{~jh0FAa1V<FdV4+OC_jih~)b*H`de@;Eeg&(E{YLf2V(hw<ZMg<Lg#`pjjk4z6LQzK^%cpRG=H%=C8jHScvjn%r=A;7)2fEOOAz1@G6ga-~Ub@N<$!W7j^qthmDxxGK5&Pl-+tr5P{@i;-T$)Fp6V7mkrlS}$cdT|ikhwHOPPRej*D#1Op1I`qmc%VPSH@8s~td|az>na(56;NWqZrL$_&!-7!R#wJUE%P&aJyjvD05zfiAPv`!@M95y2*&+VOzLhgwgkq_{NjF2L_P!>)4kOBH=ZQbtyu?J95Gh)S0`Z%UTMY^)|k_(0WJ>tXX~bd03iK}RuL||vX>kM&&AZ#(E$56!k}g|%9l#~;1U3IKLg+Fk3gJDNTKNbels$e&S-w$i%=yC>B@8u%TNPX+pSxZz?g3!DL~v4dej0>fLDT|Kf8*OA2zGv=XO+49{>yyH`n@NE#LyjI<=z!2y66q&POWBOejF(M`mJ~PiF(n`S$K*&s#Qn^tXz5?{$+&D+D;d;Dy5I=DKE%>Jc{!^%ztgrCw(9mP8V8ZqbJnvCFk}<lT7$A3mpkk#2VP)~%a*A_gPP@cl?_U;oHoW~~doX7V4WQnjx~?8;|0C5R@A_>p)lEC9zs0(C*2?2rauBnF|oJ&mf?*hqm2{OP*i6c_G~hGCj(|JMNKE!J@1qf9$84_wj6?WsY0)c4yoS|<JrS`*SLRhfM<qnIEQWQz7FJv>^po^;@Q)cG4G*g+ldvuo@8#b&nH1{60em(1OS0^>-rbkrTGDt?$0b_fh~{qGE|m<i;wbj!XvMzv7;H<#pYs{5tKpD?GdY-s@|av%nWSCXZ6sLzV^c|wDca#k-zxlB?eQ-EY|xc&s(zFMSGXj%c8|M)ggi~b!E`7`n!1VwVoe&}lL{z6&E{y1T5Jo^U!bEzChq6{k1UP=ZIG21D8E&Z7@B@h#4&6ji@je)Z}XK9t0ro99WgpIBRczAW){+mOI-%Zx+wqWqe){B?k?GzPTUp#6Rj4p--@B(K5h2bd5Dyf22VrUn&H6ura=~b19_06GmLHU(1KM*8AR=;9xxB&r$3>bi5G7Z^_DDQy4H~SBP8gx)a?UUMsa#b{I%Q3zeLZ6fZKMrr<d$_LmN77MARAgo)RqeK&8PQjQw@9)ncpvN=62@-*{b5Hz2tYa{o&?e961eR^5dOJs&Es{Jn%ZtRx-N=S%JcC&T-7`dUAoe-JjOc~2FHJurU68*MB<`XcH3!U<V8?GrqY9Do<ysHgGwWq(8XtYUCDSjX7g1<xrc7$BTYV_dwx8}#>^tJ(03%`s`tc~L?pj|x~kO+^k}f2-sBFc-ReSxN({a@{;Q^mNS)TO1P-a0pe*m-_6&;Lx+}Q56rd9jq6PS0F~6LN1yLMSj9uba`qfmXO!qazcGX0~l9V3!tl*=YQ#pkNsAzGAY%zFX>G0N*1~ZLNHQ{%Ba)dz!qgXc-%hmYZGiGCc9?4L|L|r&}gHcL{9%18*z!y@q4?C(+9x8oeOyt*_MxdLl>S0zmtE05zXPz8d4zX~_j&VA5GNm`{Bb^6ptI_t4ZmMtRlx<A^5zsd!q&;baG&?VbNiR_;$-ik^p)S%Wf+?#3QETg%O!f_vSNj><EyZ>}5nkcLC6+|vG*ws*xZCT(V9O(hTYcekRXfJcv9N}{RDa*#LV-(@a-3*L3`+)=S?NZyhfN>lkMIf57D+@YUriS9o+-Gu!C`AsU=J0fc9D`zrl<l%S0p}2m*N(N%=Dj{=R(_2E|o*999tgm!$HU-f~Wcz4!HNArSyQ_(IAy3R3qUn;%*HtN{GM>J6E|pz+X_!=fxy>UjXzjvQ}rxW)OF~+)MG$7%J9yw@PscN7%2G|KB&<8cvLjGlN}{XZ6(lv%b*p?%`b=Vp)*m3tmjIGZ;!az|@jr_Iuq4_K;Zy&0s9)+Jgzr5`l9}fS;+<`zTc`tO)bh4lM7|Z#}bnxXyq=77Z>CI{?yD2#}T?sT8{`%aiiU@=`SVn6*03gR>w5v*-nM2N<!Y@$)g6?`W9Vk_#I;%6ro<WIu#8D|L$N$=nmiO4B%bqU=Li!QcVCcf^x8`Rjk$>Px6-%q$YS`4=``sy}iOEVUVoyf?D5@CH<j?PUoC$Cy?h8^s$U6Q0)%l<#os&zlh1kuR83>D<2Y*%8xrM(}XiKG6dHXos-91@9~Y%K7y3l35_o#~xG0PHpS7&Byj*3Mo3y)beYA<es2D9u~jeGQLywe=_d01++CSU&!vl9~X8P)h`PQJ&7e(V*^4Ya2*^U52KKW*bwcKpr45R-f4m~O_B(?maZ~h1v^*F;qlC4h^gQXn`Go=QksiaXgLYrnC?;pZF$NU(CNt;<#c86w(9{R`(TXRd)FTTZA+W#x7^V|Z|_xShX?f+V&kiTZ^Gv8tPohGAZv%0bib-YDKXCaCN2Ta&z+FWr|v@xAqYW1keI1|Kx~>DZn1GI9kZ$Ra#DVtI>?7z^qy=k#ig>7Gv>)Yx)$mi$fXJzHvpMvA2hiZ4c5iZ8kKOUVfVTek86a|xKGsacH!bKGAxmMA4;&eHP#2Qb5Y$?fnfeBc}=>9v_YSXzmo?jS%yIybMm~?&wW~a(2mm6j(xYjx20|d07V;0cCO`P&EmRGclx6CGyqyf2;~Jbt1f(wukjI&ad+{PWG+sLj^Ag3nA^$402kB4Iyl;rC(is^_Kth9i)F46W=10Xms9n6oanT9yWUsIw>n4#)~KP9V}@`K|0;m6-vW7^#w47_x#cj90QR4i6nTn=m8?A-C&4YF7*A-q`00~v-b*xe3iAZ%s&dfF_IQy`Y&Pgp`?PS<>6hAyjq~$kE-uHdS8uze0!NALzFNEB5JuzsbA(j%Uxwx@$jQ+w@>T)GYBC(e3td++uM+9$xD|f#NC*Y|(9&6APsSPY{HO^N4N+Hi&J<fM`om|Oc&5R}-uTj%;h+Rl^+3kC;7Can(Ji&<r2tt@xGUipG}5vi3ip{M>IAEFyJ_RCyv(4d+9z%G#VaKLQV0=TO2)%t&bS=NZZH%Ul(sgz=N}sXnF{Ob2_!kg>GC-aK&Hh3>~XX5fPh4Q1gkeL*RPa_4=U;~y07)`AsJCPDHr#W)&w6GFB=s#^%a;NjAQou%<MoywZMq&ID=+YB;1jAqA;^$8351Itt|N?A@0$6x_A8m>6))~rUt^lR-=w#Pe_<xcxrD%l9L-!O+Jv|`%GIb5|?}2nTh*RP~nRtI~EGQ+HmSG-(s^#NrumUdG+F;%5i)u_5#DCgy6>P)~G3@IU>kJWG*MPh3tVVt;tLO93>MJVrc?UcZ3oF2Yr~QWI%{K0ijNv{__zG0gzdZtIG#&*F3`gB|D1VQwE!ISeTi1$jO50x$tk0A3C}hq_>C9tzbe;kuqnHe(MAd%*6v83$=@bqhpFnDF<jnm@sc(4%XDn5j!kh*6&oafxi=r6~HO0;G`HU3P@ZDDKflJhNPDh0|R(pPDu~sZJ7uw@$meS-d;i*yDy8_$4-||@7+_F3JOy4YI~OxdPHW`Xxc(C<8_>z1i7ZT2v|DiX`P!5L&*FS>4g)g8bUA7+9ClrEUkVftR>T%Y0(F_cF;5G&ROga{@T|y+M@^}5@lc#TZvUG=VXOV4|;Jtvx{Qh`q1%;m4hy=Sds+Bt-V;wC#aik(Bn;9DgU?F9>m32<-j6~1(v_>muR(XRs8sosQCGl$`C#hd+Y$HC4a`!=Fd1G?nf+k0E~7Zuff#ZN&spUO0<0JBpyMak*l>$30)i-!|{?6#-prIl=V$Oj*VOnOdjZ;LnPCp8Ge5y>+J$w0VTZxA@Z3x1(qc|+dQA{u%<V}&mQ3-$lo%^c8n~`0=)y|m;KsE1k=3=qG=>@X2H8KMb?ge;*AOWV1b1L=^@z7G^5pRv#T=WUl!`%HE_SHKSheYlo)yEOz>JccUOY{Zge4Byqhp=MUX>KJP~gBOFM?-HW~Db9`E!dP7Sf-zV68+`wi;@Y_?A}J9k_EE(qFRwUGkSy&+3VZlYSvHDmSBGp`YHIarU8XWjVK;{Aw}al;Tl48gnyUD~d1O4Js@KS{r*6~lfWL#~iml!z8~h<b}nAE6PmHhSw2B@qlN9dBjLyD1{S^-_G0F~9#9PloU5L4)TYTrRo|-xstzd_D!t)YlzmnqR7XEs}ZMDIAjG3~A$%0t@Id8?&>3XoyxJZ3A}dd4^p{3zXs)mPfW6*gR7bl1P7pQ!V;P>S9|hjIwD$<xTnsjz~JiM;9ndOU@m@4!&Yt&eD+R&QX{@mT>{b52|L~17Jji?bp*LntVz86{Jplj_Gqi+r7>aR5y_X+E?%a`_=;hCquz|#&LtO-vVL&Vv(m01iSsF1W-mM8Z58h(TNzzUUN*>!y+p+FpN~)tDO<i9~-Ftga%^;jd6qTf{ZrW+C}ygd?5`ky0fqlao#{m*Bi)A>F}6?$P_vFI<Ac>65;Tn#X!|mHQ;-KFU+0^`EM83l{%c&;Av2ljJ+A1Rod-hxQrhJB$Yl~h61Y25T7)%(*9CtrFQ1umFMbhf>)8V3oK%WL1j?eucFR{MO`sDUC0MOTOOa3LW9#HxA6R@u4+Al4~ft){C&kAZMP)tOEJ>Y*gaHWY+B9S=zFH4qlQ_l@$7|Ncl@P1T_HKoq{o}RZNR3;*mMBf-~2LKq}=OKYtzMeDZ?=p&AePRjSNO}d^jxcZ8UiU`WJem;e)?|_s^R?G#C0$&<YE@1i~zJp}uJ1oim2M!yW-%BSsQ$bPCzd^O+p~OunRn0@k{b+Wu|5QtrxaJ#R!<FjjfP6U2Tg1{QbXW}Lwrx^$kA#2iJ-fKB$<X(I@oJhQvdM1<(9rDIadPX&7aF+_(M9iSU1`fYM}2PTryPwvzyGE>>0LS1ig(P0f@p9ziOcUljTrVSUhk`+QCS@{m!f|nX4^pqo$<~?>uR4lhXhHocHC+XF$cC7^nS#8=yU~rUP*J+IrW#Q_K$);92a!wYK<mr^h+4)0k#3IZ3CykcHdsXE?K2bI)-0KPuzZ*bLYA{JL1vTP2M{s$SQi)rqVAl~mw;fc&&Xhps5j?kAIJzhq46fJr|IKiwa?4fipKP=Rpw05@04)$Hc<e5{j$m*9uCm-0)6)8&m0ZDF1ltX&0S;wdy<D*OgJ6cq`9;lRlO&{lR^v>Mz^VD!a3BU;YU&pZhlpL2b8W>aA#)bO-cU8}8dMg={kF@T)k5sHWh0qTw2UN9WX$MgzC+iz=JP-*UKBWmMnH|zP=nXrAQ>YL*G4T?&0yr&3wm0Ac5J1G8)YKG>#b(hIR#5{APHv-vd>MdDC(+ELTM;47?N9b;P2f<UYD3OgmvfytgJ6hV0a~G^ARpyl{YTsDr2i4uV@X`YT1nLa2llpXx(Bmp~DKQ+;+6jWUENvHYB3bDiFYZftPfPTFXyP5?py{GmiZ%temjejhh*Xhe@PKsKit<a+h_W9bi%cz}b0fuz<J;4R7}vnUa8x-<8qU92Hpa)cxmbrdmUuatXU9pbUQ^w=xVudoQ0t2Qu`K+)f|BuxR7ASkQhIjbud3ft@A%rdb!H>kqR+S)OB|0OI{(mfqaLl>o9SY@wKY&AEJzlPfyWfqI_;unMV!PtV{svlFBDr15lVVITC*egZpotK{_~8WM+>Lb@<hru0rZWjyDmJ4hmzgFgE!Mnz13UGVs|wExS&Tk&02;$c~TwxHIPM%YAuS@YY5rOoOc$<xMKo^=apx8N8c%anVU3KY_K!pCr)(FUn-r@G?_*E}%JPZi$w)wQpeYolN=VOz{8eD^mJsBpp)Kjyt0gy<ajjDu$$n6oCf`w4yHS>~*hf3TYJSjaAy2L;r%eTm(u&zW~!_1Sn1WQQJT70mC#qwdh@W*OiePsPFGAz{KwtLXg{q>x#2-p<ggp4|LI=4-B)Zx5AtO$^5Jt{xB>WebWgJ*s&@I(4IU-<vaj^&pv48V&+<O1XW9lgZy<*u?wav@Wgy*1Mb7<d9&Yk*LRn`4@}`C)bA#c=J>S_s)0_*rtXr1v?e)MOd!9kl8Zksy1^s<M4eeuzye_NRQGFUfcRybBw&58l_0AhoD%~W4i5U6=TKpBJrjxR^=@5t)S?3`@}Bm4lBfqJ|e3*UUIBgu%YX`l!P8lEtV#6H9eGwip-r@h^9R33ZLtNOq|zK$W9zkfxW@X4((VLkV;{oc^9htrwT(HOd{{I)CL1KOLx`*BiPogNwKYxh-x8(fRGIcqTJW2W75xtV;=Hr1{@L&Jdq~j?urE<;_W$mx3IyNhgm%(gp}1_Bh4l-VdJsr-lUu|U{_phpD)4%B*xD5XxZZtQRjV#hm+_26?^20u5d31KVQA#^8ji-A#W$#4CReTsQF=4oFHY;QKK#<5*!-!tYv397tYx{iz&9A$<#H2!bJf^IK8b9D8M4YFplnIWhyJTk;!AqV}tcikB2Dn+vw*wNbv~-&E$%pdfb+g<$ZAQ^)SiIms3!-6Y>GOq9Z3b^D)R^NH`^SbC$pU)uSr030c9_0*BHNmD=g-;t(7n2!F6GI|Z|+^dAeI0$DJ_5W(2oLXAEI+vNCbh`H)BBjEI{P+;s<@Zu)mj2or>_U)0eXDIx#%a^l?4|rb}7fER0_hMz8x*48F#8n7^ykcfYe)%PRfw>sd7ho4b_Ip!u$eJm^RC5189N*O>!gnAk%1&1)5DRW4nYNQnVHZzbLoJ%81JN=?VK=1+#up0Buo2GU<EN0!%<v6;`b#vy>jy$2CSd~A(K^|NiycCzPU8TV7QW845(mrc6mLX&+;JsA#tG4mO^PC1GkCb;@;TtpUY@Ngk?x?aWmq{UZAOh-)vG)FzWkk2xS{gLy1Le&e$&y~ektZvO!Y#;t2lNzATlv=RMmRJQIn<$LdD>2J&O)34u4*0t=utfR3JGZ?>{jXCkV2Xlq*zndg=hm4_vij*5o0>8!_^a%`K3?$x#FKxx-LHMglU=5TUF+V!5jUG>UiGT&+ZY#=Kaw)PG?kk8H7G*o^4{mdjDxYp&mfv$RD-yG&*I2lv>2?x5qkX^*%>n{APZ-I+X{Ef#T43p#a~^JC*!r6HZxX(7vD(4BkkY;bbEp!6(WUevmIZF@2+mB_T-M+ULQk^JfiQ!rn3M<Bdja7hq+BbXux^$V6H1R4gTG;<Ok1_civj|4un#qX<f8&)xfF#>2rGgq>c&xgzMBf;rle&3d=)@WU02bVK#JI>X0T3USPGt>yuZ8ZdSo3(jY*Z>$;y3>kO1Q;*sIj)1woCJ+Z!E+?tE5dOI2fB)aeFpLo@Z!_{%NlED$*!D&@PBA8$_FM_lwrkY!sahy-)=!(efLJaRt-3fA4D7L8%(_T)5_?zE|cjUw&5VlYfxV5$S5VUC*oIl<Bl6AY5W9F*mC5<7wKC2YH_=}%qZ`aoUg54NgF-N$2#=ES}n1N;b?qR13h-Qs=I-;-q@6K0ZzsEsK&aqL3i?qd?2hM9oB0`_bQSIRx<0esatNBtH$)v`kdG!7TtiW`yyQ%ggCPuXR|$NlF)U{Z=w~tu&_hu;|~zMh&YK|Zxbj-tqBv*VlPLcaVl-bD~+LTEQWhwK2E^?WANC9ujLRUm>SIwzJe<r$06!pwbwXCZ9Ht7R%R%Q$QV}NaAPAhP7|zyd^?;sVj*r=`Y{KtG{{W?7nf-4zl6A{@hNck3k?ZWxf%s5=mFn_2pAc#F0)lgdk#@loT?0og%|8z92O%18NuAYAg#+2SEuzNjt|sgR!Lj_`fu(7oyBJwRi0RC^baiY-LWTb)d7)(|Azo!xWd-CA9r>9BOH{glSg)YEuo%iRed~{9yu<jp{>oEV<aTQ#h6G**l-Uj7>%jb-1h&Y(e0m)81@Rw5W(9oUrEwEBz_9zn@Fj5B^rKEV0BvwNbG3?*aQM6RpJKu5VUbm?nLClhqz^4mx`<nDvB<FLSC9@8j)+!Lm!i)4JZQ0a2FHD>_FsMUT4Nd5>uwn8$kOLxTBYuvkXZO9p=fPCzFsQj3Q-X=Edz0NL8CVzb9p?sWVwfkx4AW7E~Y$ZoM6%BjB~RW~@q-HE6))23}PnCW8pf@+w!|7>g5PVb@bE<Mxt-eR;gU`I}GTP&V?p6~_`Csh1t9`;MzsTjx_X`q+ih?nrNMPYB2o^9{-wI%5D{I7rg&0_s;WD>kH%kK6;Lx*ijIE@2hZ0BE9wMX22&M-cusV({3&cu~3Qy{g#Oe1NTWYf_l??5_QbHDl}=`Z+)kzgw8?p~IX{z9FmOp7mG1ke%i+-lwDkXq5>_D$MsmfMuk-qe~u}%;&6=Qb|#_MzFQg8!5+pIq<sHB6SBI$;c0_*!<zxqss+-Q?}gcdC3!A|AxkMPkfthrrL^BoE_+hzAJaKFjp<J7f#x23KIku7ntyIYYlC?z*>Z0sETDPak4|Mx$$3|>0}mf5WY+_p1MGaM97r}FD5%rCMD%2B0vi$5s;oX>T5(1)sF#Q_0^}Bf~KWB+=oJdeUvnqcy!NG{hJ6U?AU1znr|{GMCDL^32k<ak4cmdB+Ra4?@uv*QANqy+}7xq^w=4A9{Sl@+v3!T^gIjEVq*9O!$$Pc7+6{@xhe0vahL+Zk5%>FeIN$|`H7b146RTPFM{*-%<5fXo}DFR<-7O<?hNznm{UgtknND2@z%x!`h%nz9c7~b6F4LrkN{Rsgx0i7IW<Ot<L->&0L{(BA??tA=m^)O4=o&NV@=iHRDQA?E2DDn$?t{eL7;>+ZC=mS@ZmYc5d5B(tlmrfaqY=5{aBj_l=HH+IDH1}GsD)}K<8>aa5HzkW1+TM<3-$vzOzXu>Tgu=@f-e#WrzE{sQ{m?s<K`dWBG!Y8(tPpq{(1>?{>zVuJGgbvavO*p|#m4k1#HpTJ4oCE8x7}ZLuKyu=v{_8c>XIQV*Ep+K^$!b>A?;D|IoM>+$2Vm_HENq<6v~Q)$fE0M*lHn_Vcl)9qNi__DE!0fY$pb=g;7afi>lpU`Hf`0j__nlD7~e#Nzh?1uy5p09&uNNMnLtZl+dx^Wx;uWaTY1Aa~+Ht|2fk#$9R8IFSkg~hH}<hekC(68$YX5_3dYv4@{h&jmGQF7sR=$v%H>XnipMi;9W-r0y#`#_b*xSpcIhG3Y=x@wbVOl0KpZ=B~mi*z0Na=pVCmnxqwarr^nF&0E{XTqz}UXZOe4ATy)T}iaeQL^RIA_;Y$eOUF0?qoT^0WDy`Bz)mBj{}{gg+Pt>B5mfaM;rP0fIWdiE6#ZU*ScB`hmQobhTan|qT(A`V?Yfe#3>V72T)E5`}0QD-Nc&F*=lrm_iez5{+PZ7sMRSnm)Ih0aTaX!mx&$)+5f++DN^OHVq?Vx<dfJ*-P*z0($%6+3^O}XyaGK^?}Qo@;egbHW4h6x`Q|cXfI#>`V!$D+EXamNyc^jo5Mu@pPz`cq*qLq>lcj$AP5cQTh)1{SfeDHH50pC8s>2=Ak=Zj4D&4<a&&}sLUEX<cFEgf%3_cZ-3eTA$j<h?}S$u(-kyKc+tMWnfwl4aN{xL)<7?36BZKTH#?cr_7H8AJ=t<e|grMvyMO13BRSeXRgac}0AH`O0f5ak)2``)Q$6sm<zIthakDC$b8^A4B*b)oH|ODHgaMWnPeW9kF?lYOnwuk6T(YG-^ufkqUzzx*nYRQoyACCgF*f_Ld=vQ}8){RhNg%@AG6jAGzazNF{XB?<LZF{I=cv49k_ROyw!fzVu(u)wGQItl>C!|C4>rdun;dr$6c5r<jGEkzP=ZS+BsF4%rgQt@S>FfTE&ad9S#F2^gyHcLaDog|2h$b-65TZ;n{{Z$oWfyd)DT;u-SLbDFzmUd2#6YRkC(!PR1XSrE@MTwfU`iZLoja~=j!BXMYt7EYm^OB@75l)I|!sPEU+0ewCBdKfIW}qoT8g?C!_CiW<XXa;&g~WL9&nNDb8uRY#7ounTZrr_M`{4k)O0$YoX8s-9Eu4oW0I)Y=UNyjjndDwRLUB&ARivrn`!*_OlRUupRW=|s?I&67lu}J!^kZy`Cw2Oe4@E&(BN>WC%Z)myeS~OX*x4EmyBWn{=49|%?Km*A^k*4JI%NSkQ2w$c?~o+o8Y^hi22iYiZpfLi>|EAubjeV#A@~2NQS&ML>l(6x@q$XySN_7cjWEKCsW{YY7$m9u(OBP;Bd*HdXuF|KRskwQ?I*wC2~`VjJ|Wupj=zJl^d3omvTm}h=7<EqI<FEjnDPh?m^0lBU?s=ZdF4;|jDjI_W6QS^Vs$B$Gq};sU_O|?A97FBx1<_`k&u)Aj16g$Chyr&M3?U;{>{TGNNx5ftUOBc@iCNGi|*KJb{`PFd382$;frwUUruOXtQd=^>==BhItpLv#p`-9sO!_nkx&Bay$-3b5J`4u<*2672?w51-Vtl?=nTppWXRiLkF%U?2R3+mSqVuvo3BHO`#_ttbK#PBySXSWAo7WfQ;=PQ(0YG<CvBJ7p)Og&(G)3<9;W}we0ce-Hn|x%xDx60tH`JTd~B<1Q`=7sumq9qv`ogKGss+8RRQVZ@pG}$x|&-aW$<c!7m+Qy1c3~sZzICb^~aKGkk{TK)lXX|4KC})%HZ9EXDcqPX3}o~9^Ur=Y6|GP4oh?8GQ4o5P&n0T!51Vpp@e8Azdn#dLMDz4XpPn7EdZMWREs4EPAj1(94)%X^_DV7TL9ZpUe7xI9GT7WOHI#4z`hj}(N>5$y0z;H2R3vHa16>R*G`Kkk!yIG^hGT!s3Lj|c97*oGCSpuIPF9YQUz?Mh4+A3uZYQ%l*-iBg%t3|vULHs;4;cMqlK3ywQF7-3VO@Bn)+AtG3L|Tn@ACKr|O$H<H)sG!OYdz$$<T&`<|0bArNCsrpp4L=Mne$-iUz%4T+l#XaseviVjVNr*aZSI~q(>3dS)?q?F2GCyH>gMmfU%)(bGtsUzZ|@r|g>H^OLy?TJk`>5w>wjZHzCAIn-iQ^@$>k2H@MSgK4nY^xHDlI_7dSxEmYQra~QB`J;diNdX@#*O+;bp|mDh7YuT>SDR9*Qj^KX;f^jv}9<tsEZ?a3cym!MMVBqLZ;u5^6(ndmr9g#tK}5LS`LeKUsp3x$NP;^p~lGe9}M>2E1GEKLj!s$Gay-=+8ErVy?|i8R%5>xawGiuMA)Ygf3?K`Flh#v?j>G~?Mv9NO3uX&3nvv;A<!wfL742md5Kw|Xdhi*kJkIAM2{IfV`7H?L-^Wa3g4f|yw?->#(SMLUvH4EEeBX4qX#o88zxSm<rWYBAJxsTe0oq~fS+|~gnlv_mQt)Y^6r8Kd>jyUz#)O3iwhACA)u+f)YRPcSdD;%cT)$9!<m{KctCqAy=r3xo>yT(hMWSorhf;ej<vEL_-ig=L@HH9p$g^e^>`i!Na55*E*w5XhSO?Z6EVkUp^x+@W3-EbVDPI3{^FGxUy1*-1nDXun$v*j6c<+g{BiNkH1p7WtIs}^c^SqJ{U?Pd^YGi@<G;S$q|^DCz(gs&Gq7CprL%)GQDmsbdsuwDq)yH1cuRwBgfK?9hCI!+euvigQDZDdzfORV4z0`k+4uADx-0qORtEfg9@L|j9Ga9XbqwUOKSjml>F5I%aQaA`<eRaW3v&kGrCqy3Yg8PQgVxZbsLO#wLG(<z2>kR8y2A44o$vE8i}=g$I5>&F{WQ7#0=Y)GqB%b}usLqEa$_>x@-h7ti}>Mi=#STD1Y}fWn=6?r296I-LM-GUSZu^b!>y3d(97!6$vkQGkKl|qlk91pu<3_TZ>gE!3_03Slvt4|2q=8gxj>3JRL-*y*v=az<+@Rh${ojRy`G*1EkT(-GQDnZJV0Vh$d|||1+E)tLzNo7hJu}FF@Ss_6+zX5M_Vle+mSjQaZUm@8DW)<VDKodEYnvN>iCHn`QTVGE?5S!Oe8K~jT#x{Z*M~47_EZB&;Lc@bOk+XCl<ZK<sYoFvkK0#5l0U6@1<1xz@;9^t)D5$6g!CwBx=3duAZ{*fZ(QsEN@S+$-fj&%uR$v0=WN*chg&M9E@tIO^4(Jz=;YyqdA>Jc6aI6ZTYhK`8)H~l0m!$eCK8JEokfTLaL+xOKt7guhuZPcA2jhA^!Vn)H@~yXf-=?Wc@qshYbV0pNk_njtpOk4gBR(8GHMlPz`_8T=>BUrA8Rr!&D$%RDCN7ds6d!_f#?~7t_)2RWWrY4v6;!-3#6H<8b)>4|Frqa|&pO4L)@rmA6=|R?h%DzV$s?gRF!DQ39d|B0s5E=0pO{**2KZ*VsY0RKHssl@k7R-xrIny0Yr4ya!rkMkQ~~E>HG4;mT2uH2rmtTScu$Oo*IpLjSbkRf|Q=ndfgZ6TJj5CR0UUg*uA!lfK))IH(2&`0mGX1d7X*>NGk>8s~r6j%`A5t;<*^u$K{4OzTtC^T#&k(u3a|m+8|wgEhgWhc~aLV*i{_@B@QdidkFmrOw_Nc^B{iOU!>%wT0l47EyTR;PzJ1hf*qV?bD-<U<E$1Xa?a6vx59dj+0=y{sOK9JbsI6#lx2+A=&$vaXwJm`5xFv|IJ;k88`_pJXwKT(OAw&PG3#<>R8L7{KzK<Q`3_;;poJ#IKJtRCH{js+9CJ-*43Q)@YXh%>Vn2Y`?85zq0EwD3ky)KnpWtWt(y!mIYqRLj(_e<8I^dLyS~~ayg`+saHB_@;VnK4yISI|uix&<u_6`v1tme^zyQ*<yk|JJo+%XjA%WI}!-(*B)%FX3^2k(B&p)UU=UM(wH9FPP<@PYDYP?UZ;eDHQ#WJkEE5Bn5e&{n;|G&}{^ch-SFOF5<_Jx^UG^a}&?L+Hl--T$<*@MP8D(X1(nB>VF2B`HTN8@jH@+i)#kX*MwhOnQi9AWk<XIV)0)Z{pH2mmmaX{KKn(IGq78%rbR4X;l%gbH;kr5~#p_uWNYJ<8ChQvi7x&wyIPS2!P$Ta}_$z$?{K^Pn5zmsmJIy++8&QUZtv%;%^8>`X0rXvb<XLIKoRUPSV#_!C#%SOOIzRw=<J0@mbF57mu>#(O1Ee=Ne5H6y7L46uSZ@Mst)J<waXL~<tFB=_t~p$KnCJ|GCqymqOW@R?CIG-{k<HDpg;zy1(|xKGkvJ9q<1fnEIA10HKS+<>N*Q%Ns<7WiE%@3<BCz)<lQFdSM?Q0Xu;Nqq8fA|fQZe@L;c8NJeU5Gr8f8|~h7*2G?eWQ%GW6@D=eDP^e_y~Z9Ry|N^0H~7D(GYLPobh|4aBo<!Nv`)ynutF+de7I;ZG1Iqlewl=X#+jF8{bCqe3J5(yuJw%&xrxxf*Ns=qA(bbLfy4-EY9l{hG+&{v@uh6+l)*qV#J9_+oAtbc6uVw@0XF)&oQt{6NrXm?0Je5@TO&7(;*>mgj1IHM{8w=bg~P5h9l|SO`cW%uI#B%{DwgyGB{pl(J6x8HDJ1X}@)i0N>EU+RajX{*6^edzRw|<%93bPgt~Cl*IK^W8m$Ufi3zFjQ&#L0?4S-{6CFk!e1|WiWdx-H55m6Jon#5?T(HN`VaL|u5_#{FX*~+Y2<$BJbir6TIAgSaO3&!QSv@UfhmQrMT=)HeMs)B?Rq-#u+H{1;@YfnU4ny4lYA+lT^^&fcps=!b~NBA}{@hAL86Xcc<%oL$tZQh(HZIRSnmv@|xyiMdTT&CSFYZNIliSv7sibRVD)y?-=kXBGdKE;$9BWuD@4kQEgQ)m$qUPOE+3fdcUapiIIrJ9;KU1PfXMvueks}Rj2Lt>XW!2n0>u_(o#T`%c}bT^mHtX*O{d~+vz@WtXtvP+zwclntO2X(8b8Jun$mwixD7zI`J!?IddW4kJ;v})9qe&W^q3`1dAc;Ug0bj>wl5oE9gVxPih<68T0;b7;{3jm4tx`TxF_re+v9837CV>PPFbz_EWS;4Ey;0C-viZ5pUcK((Y*tR}3q9lE!l7F@CZ(0Pj3AAF+p!tddOZee+Au9veE5f$J^B4J6S0~d~;VX(_S9qg?pPABDqAuPqoS*(+^y(uN`N$U+>n(RVz)-&q=zlYX*v3iYlgS95-V&n42FWh;u;^^D!6n{@YK$H325Q)}!_f>*7y#&}6*ek13kZDc77H7J5;R_spJV)KwK-J$QKgt?6rqi^{X;B*=mUf0OPk!5{1GVw(dCYhM~8<{R3kYw1y$y0jW2kfSbFhj#aw{vEjW5i%PYKLNMV-__cQ(kNa7b5y}#&*3xH6Hs;M13Lfo`E!5*H`MVCc)Az@8-tn9X<oL5~AuL)S{HyO@OjyTS_>jecO%XG#TUhWk#^d3DGM-3b3>!W6hjbNyzhf)6{(dbX!;Yt8g?zM1hd+Y*X^0J@;8|CK8SCb5T<xhD4saly_KyCM|Q&5yPs(7tjPO$YVbJDQM4}e8`qjG>jTc0S}<~1<&6FCC4-ABkRrpl371mGOzsSeBf&b^<z#2=Wc0*`lk^OOQf`(AkUczzo45d^M81_hOgj`wF?KF1&3anbiksLpYA9Qo6XkTqHMW_mmVpvFj6_-@1AMA8g|Y>O@(+wH-6B=j#FuGLmoY2_T$+E(}-7yL^E#&JcYH$=}~|JQOX0-9t#MwIl|{`bz8kOc@W#!Ddj$cuCwP6uMPTItPvsGT^_8p*)9&s)F4BzQ~2vepilL|o74R?a%n#JHs?|5u86Qd7Mq=RKU>#du3f&l<LxfS8Q*^SZA5CuV1O79h|FFpPOAHldQ4CZVAJQoq%go)V`FVN)PMG~<<`G1Y4~Fi42t7}bQr)$J3d0b5w-j)Q8EczuWwhn?1VY`E>{to?#aFPO*4uCneF26D_hg(b3_VX8lpqHzMCG@<gJqnjhz9~3q#ZSc|n$UmHqo^xRX%VVexsxMO=uP#j3C_Y`|0Ii6`outy@aXTW5US#C^J0!OgnNSdarx5W*NrZ=qB16+<prrEnb9$ekP7M)732g3*QL8}blBLIYhWChh-<x%?n76f47Usk7enUwjBA<WPpKKo@aR4D(1e!(+RadIPwf^85dqSL6h9dS`QXnh5k?0aJM@BZkq1(x^3leK<b^o%69`s1^hl{^j+e`_#kX^xUjmltO3tzgksd5~^^C$Bws|3{vuih9e>CPrE{KyURnWEzCg0vb#%~oz1%u2W%i{_tJ3@uDEoZ*K{XwBh*W?kVr=KJ}L+B=;#9u4o3vsg6@L1$U$@FMI_UpXCm-(W=37*PyF1Ny6>6^Si*%C9-cy{du#0!4;#33oL&`YEf-fxSP_l|$x^s%JS$`joIji@HW7osHtTk>y<^^&OTsU+;SrRtRZtRIJgh=1|9Xco;XqQ0V(s!CUNX{uk_*KezhM;Ch_fr2@R|erTp!cXw|-0Gl0oHH*(?F~my_Yk#WTfW<rL1>4Ob=4V((u4Dy$@6qhqDoU^K-z`sdzlfG_Y@XbLuVmX>X+-{Sbe_T5u*`v^C_nV7AwhJFET8XB;$bo56d$uCPb<Mb$ER`=-70C#%od`99UaZ@!*QT`cha$<F=|6Fh*RqxoH!dSxFv#)SC69o&3eR|O0`4^w`aJ;bf@?X$^#yw5d^@Zx|8Q)G|M)Vf8lh@b$dUPEp@U{A~hT>J6y8CLD5pfc!pK;vRoU%SU&fB65bFPkqGWO;1LXtW%EX4RXli?h(t_7udE2&jc*!-A@=~#p5aL-T|&gsg_OqUR{eu}32q?$Tp1kVM!D}Y4)+RLuabL@0GzSy0v~qF`~%)CM(H6&fb#fv3w9@znP6k;18N|;1q6x#<w`Az!fMSgnFl^X5I|wU&}E(?m|KR<wR`(xC*6I*tZW*&6rS*OZB0gsn%T<3S2?$JH@+<m{OcpSG+2FXcvUY&Ox=qF$&w6W|1KStilEIJ6_FnQc0o+G=0h3kh#EjHia-m;pAnsO*hk=xRuUT2Nu}V31v65Qq62<F7I*xhMB7U!|IHe?Mwl^@>@SyC-ayo}a=55(xiV_h_};!j8(&N><F(Yyq{bTHU`!r5eGU|fd>?MkC?AqYM9OG~T;&Y3`PWdk#ASUyW}QM-N*ej+pQ=5rxXvux^^EF8<YPPzNWCw>Zs2vrA@3MBw^0F6brQOo3e^{A9<0OiGM+1d^=;5f%p2o`%2a$3Gwui*Bd?Ws$VBCWpH(s|{mI6E<#;mCI%#-vp-)5#OaqQ764T^Rn(TO8e*T&vve6cs!xLAWl4N)gjS`365yMyifW&ALkn5DU4GnWldN-!7pq>$+c^Nae5YtoibX6>6Cea8!H^8IPFda7oLjlF?JDB8GsvLo#=&^Ajq#8o42s|KMxLkgSW>-+^K^~VQ;&|2Ztb&qP{Qh)*pFcR6NoW4Ia1bICc$es3sA(j(vT4b?3j{c-FIkLB(96WaE}@aJy-FanoMuNZd)AtGd3wdUTNtU<JOt)YH})v};O(h!UUM!JuE5;##i4u4Y5?Uql`;i-68d#f$yPtpehfHqsfgMYp@rUF1zTx(6}gO4d^`-F`_>;YB^~yYvDg2rDlyDQr^mzjbkLyPEEC!w(H4b^F{pTzwBuS_f`t+|kScXF7&mRBYzXW*?3W;DXZsZz8Uaxxq+Je%w}P%zLxqI~t61n=#f4G<Ra2-zo{IkVVmnR@*T>0K4{~y$$jO=E+vKw^31b7}GOpT*)bJ*Fdswyz4e_XO6S7wnxZfZeg^h;n$<1%c+O@0c;I0-6lAp<`#Nl1Qb_JPOc(~;Usg5*~SLDlRP*DxQao<H8^+pq+OFr>kiCXCu;*vHZXNBxGhGEV|EuhrU2t#}+tkV==HQOAe)|A|`5#5!FWLc`W{U`n8W+YB8Vo&{eABVi+Ab*HS!<F?Gh!Z7@gF0cPE+$(xj-=VRhvslWAC7nUEWoi1Ll{73P-Q@*7#eQaq{tV)6ZIE|u*^#kHh5Ce3W)aJIdd;bXQ7gWH1J3D<SMPTfu=0&m6)3!WXRda!;JZ2!-pLYgY!~ZKA_abY}J%l8&>;hHDsY1pDf3O3Pb_dmZNY)hG7JR!yMWJPJqhIzF4JKmLF^~0R2(Z<2@k_7qz!n(J?Sl@HsS08iYABY7{QiPg4AI0ZX`1$f*I||0@K}O!xuP7Iz?mc>|{@pF!|CdciJ+tl%^^wUIxRK($*B0iA-j!3*^`#?JOt_N(z`3-PbMyrlf_#e}jG+m^frP;eGgPaE_^e1u28H3d?!s>1?4yyp=^2<Q_;RB4p<7C{RMvr0Q3O*}3gX4wvcy0nZ4?2Ar(i5_;d`$hL4!4EgzE;tg01kwfLB=*ES3&N)#AhlC(H5mdyB*y^&kc1Y*SW;X9jDQds^?0|7TV|J0U;6SrV11#RVgf4-fhPo8ni4nSjUj9PmNm>Zr?K)5WLaup!qjH}yjHQ0TFB9(`E3wc9SQL%KPP6HIPErB%y{Tm7#u>SKU_*n#XLoudZJ*A&!7(RoPjaT@OpP&F=3{p6c<4v$BbAwJI%!il3sY<Lq<TvRl;i2DSgXk*<*qoiK|6-GvRi<6>h3UZfvt=cfJ@?3*=d?#b+Hjt`cI5&fD>!2danNHktTWcah-Zl-YxyOur{JDhJkP!<@)o4fy&-k3MaU-m@8I^aLTi7`-yNA!d;Egd&bd$cnL{2NJJ$s`<J0vXH^%zrX_1Khg*B&%QD;-yJvL={0E70!T~;vhR*V+`0BW5l$H2GU0oOXKGM@{v<$B%ndj((ijeMD<${)sW=!#AJEWSQFDnaAyS8PyK6QiP+rf4LjFaTNa2fIM*F2ov?rWBJ#O*}Vc{Z@1e?K3L})zjq@F4HfQTzkEW<A@ZOn&y@MgV5c$=5;zc3?uM}P<3sng1<DwM;?(<HpEBD_Nf>btr%yX4r~fN=;~j(+n7@B*b150EhSz8fR^?kcS&F(d{rTg17O{c`nYmsBvk_=}BT?rBP%epu{!tpre7EoScuFmM>!_5KyNOP$80d5D;^>I-P#WXaF!*?r>Wlji}m@HA88jIYyz2)+G;0L+GCL<eVE>vlD$cM3@IHCK`RnE%kcW@ynPK1<a}&Ah4Xh!>dTPkKzkqyu=gboKTHz0d#fdd_`fMTKscLh~m!4_-<0c5-*OEm&&UO|qNuLj-x^Teg?v5^(w?{_feGu{&~Kfeo2#>;@?*N6;|nU9nJ^bgsLZv|NluU2d-~>AxRwFaP?`&RoT1_<7Q<gah@N2uoA$rjlHk2XZ7|@u!a6lPtyp<>dQiQldF9ST{Pzkw*GPH4i1jF0^(>K}?ICA1Ay1u)q6T%$#^YL3Sf7+L7oJ9}XMBSd_CRVj>tk20$DM4<Re@(IzIePBgI&ohm+7>n!tS%8M3pTH;@GiJiDeKw%6wab#~{2iwl>___=!!DPR219A+k4l#O2m}B%f#;7K21d$>YCA#@!bc246Y|SXzG>OoPbHtZkGk@d-p!|YOCI_Z@HURqWq@sS}GP7Y8_TW0qgF>DKd{94J8I!_9bivBb&W1441y>hyiqZuy65CEb4eewUkVDB(0e$Nv9#NP>JY9E;M)4_en9@$Ue&q<#1NLk~zw11IL+vZR9t8L;|Gfrn=>CqO%~L(>m9_PPYmuudRLC77+*>AGK0{T8mF|va57`@xSXt#BZd#r)tpmjP0{Rm1!gHtmnw72bUB=R5n>H**k;FhEU~-`t-}B)sI#~rUB&Wv0RET#&e$&#MERyVgD>5vW7L-E|HnJ%S;7E<_G*{DAqnOe+0C@hKP`<dFkbpSpNcT1&vtqVG5AqToUW5CiY<nOUtX4@5;lw40&rHvzwT~c#s!6@yvh^|otOUP>`Qv9iHU>y1IDyeopinF+7zW)(iXs3rDqM&*jL<g6osrf<j)|?*2&&U7aS&{OZkLDpaiKqA67)a8MJGOA>;_D5;KperJ+Uekh4BF#=;wITN?9UD9mGaQ<vaN!)1{!p;EES&B&q;sG)zwPc-AF9@;D;f=SWi@{3Vs;F_E`u4GJVkYok`vkHOWw$W?LCME0d5$wiUuOa}Dg8;aX{mL#FO=^mfA9e9eGB$u@Po3TzC1k;eVFjIZIs59x4jo?t|j1cXBkMtd<AQQ}`{(!pajR%?hat$CrVz)r4U3h=*CemtSNe`&C8&fYvJ@mvp3~}b`vXr=cc(k#~9(Dg}ZH0f#7_{M~m0d{B<y!rK78YQ>W*$1zA;E^*zzbn;kz9_`;BE_ATl^<V{sL-DRch6gvGOp!RW`UD^3U~o&QT(8z$2B##bl;j8ld)MngitQU7Pl>wRq2%bg+T^eia3T8g4WDq@6$NFhA{XP{Okt$=mvSP&V;iY?|kJ3+RPs4`Mk8*Ii7-2Qi}(9_oZ#25_G!ljOYXS@8#MIE`sE#Vs?-7%LRf9zjKnAMuCO_g$S;CMs%>RfCzKG3&BQ@{U7LN+!S5?{VDR#RN6}UBuuuv00J}e-*OH3AwA03>>1a#Sxymr_n+4$!TICg9d0Ww}v<&2H)1CL@FB(v?LCHjy;@~2%p6YNaH?A9nRS{feTo2CDYv8PC@WtPJY~V6~+<iW+&^T0#!yJ&{Q6DgD;JR5sE`NIusl?Y}!)$Mw=o}(yyw-4tN#&5MnJGarFU$2z<WjQH4Yl<Iet`J;0<1OJ#`C-|4dHm`Dj1QbEFs9i*ES#@6h{VNZT@Fhzykp97XVUYUk)?*<^k9!OE=)hl8ac-8bn5ta#io@F7Di1=>?lwQ!or#rTZRuIo?b}S+H&OukFdCpK?#28@^#19@yP_K9)5(9EiZYrNF$3NPn(KG2bY+h%$q}tGeH{VOD<xW5Jjok*I>EMtZ^_Erx%-bq}CU3=6!X=e=GWZ_ZF0*>*Z^4+$jrgks1=de4&`6+j-_$WtP>>-?eHvZ4VxWe{Oxb2TEqQM9U>Fghl9~%KWf}XhC&<?XR|rmckbWN6Ua|#9#djs`bovNnYG?<IPFrPgbL2f7n{PC~7n<i5O(C)=Ox@}i;ZCI`{P2fsg-(FWpb+b<BoV$HG-}$+`DpeXFv239$wi0#s6OO6Ae|_iPOt)-NT_i%g8l!oi0+^7R5&SFN8fUwnXA`@g?q)%!x9v$SpExgNY-ludBv$gC)f<uz6q3w!ay5gusai|Nk0V*!)Ev^Cj603?rW<z8})!{o%|JhUL~#Ka2!UK!%4A0fyU!&V}j<TM8j3$>N88=meiW{4FTC-p05B0uQcs{9tfL@9b=+(l?!dx19ysU<c*DT?-Jt`qT!tYatt&v#v$ii<g#3&aGapwLau|=(V=B@>Ox<ynxydzA{i6jWFnd$O0ddN3dPy-IvY`v|H?p>fp9yAqQO0*az;53o=v!bU^VRrgpXx6`r;MG3fUca2tC>@Ohz7uhUlic(s0U0Es3crQ8!h<cEga>t82(3j;^cY`MMyk?&+*O30koJuO3i1(5OCy2x|y=7jGEa5=LhTGY?XsvQ)?u#0+Q3oR$@$1uS@-9Z~0j)Of!N%)tVb8*zP<^n}R>=xBThdd!rl|ER3GvNi7txHY*s&q^HK5zxCPFUVA!PvN;Cfn^R}^uE?LErW+yx&OF`Sq@5xe5Y7+moNVU;{hVH8(Gh6A<`sRY3Zs$;wf6p<lhsNfL%)%#f4&q8o(DXmHH(aD@zN;2{Jaumy??~!2yq0@$TUU=M80>$Jfnc2KQteiC0O5dF{aab#vcIY0Pzz;`Qm_mJ4osro`?&k*x|$aP^a*XE(GgI)JM5J-~n_gwyt^qrj+LZAhx;LT^xx0&PY)=Tnuj{{T&nGeW1VHExh#x=k(heK+1=h85zqY021tWnK#|MO__0J5+^v6}Le8vE*-2cRX}_*kj}XpUHVcEGXm#C6)y|1?^{ic_6R09|G=8)_h8>xwWskHo-P&*FVW_-+ATnf?=R(vy^w|X2fA$sEcts=Zr9>N0d^%?o=D$_e_=>G?z(kC3U_QFmSsuCV}|{ZV%Vy_Lk<xs^SR#@Wv6|3!9SXML<PwcM;RqNh{%-+B5{hGG_FL`FeMV_&o;XUDgcT4V8&An7#KO&A{}WOv0$ZQ0u65RSe~^fKV&1jirD9nx?^=9yvkvwkt%QDpb3e6{m<3p7Zx_4o1nr&tt?;-MzFbfUT<#7DbGo{R74;4W(d9b&sS1^6d>Wo8~)tBdC3f;b!DZV5)NVrg3e!JccYUc43ByL~3RVK(!h%!byO=a{RI7EAezEuzkNVHA|7GK=gpj1S2urg#KKi1TfiP3RUFuIt(cp3(DW>zki0<H0TBn+TR(Bl2xyZ<lMKvL#iFFu;_lJh(W>uLBDQkJ@_Zsw~wUxI7YoB6>QggWMB+kfC5?47Ic{Qx{tl~n|wMlXFX5!_1jIRIk0>g6HGD~1C;KD5&3U`e$yx&GUqbdR0E(C<lT(lu{%>lQq<pnHSWc5!`x@h`vLt*jo2hBswa9wmHL41)6`H4*7QnO!0^om44Qu4WPx~ssAHOH4M4Al-u!v@g^XlOn#ZGEZ0Y=T4S6YXjXEB+whJ`O={9CxHmX8CO-Ejg<%tUv#pGI#&_=Ths;<0ky@w&VX6}DlVr*Y)R*?XQ;3GHYWGy^$XH!3ujwhW2ZMbofX3c37fCF@vNR#+5D^};UP+9`9#(|6R+QtV7q^_-4oTM%dLlC%IraV9y<aI({6bTmvc#ToQ{8S8tl6SRMaldS@Sq(RCQNERekNBm^@WbOy)hz~ja;gPc{cVCp*9JSS>nNoveARp|VZ|D9mDb#uDbR&wj^v5#2YT=W&-NzY<R2_r#pO+En!s~o7y5O0Sf@hiX$~l#?YOthUbkYx0zdPUQcDvMwV3eOF)!aCNz(zna7+{XB;GP%PSnC7)1wV=V|zxxlV5BWz!dWk$qvfB+z5?|R0ZUye^-gEJt!n3#wZoW$qdIrJer$-v)9U}-c>R-4Sn$-;}kV2LKlwUaQS|~Fj8)DJ7D<}DcY|}Z}wUb+TIh|*$&hEC)cg8oG5%LjJxe)nu`RCmU+{``S#mzQ2J>+q>X%rUQjM^CpMh|kAD@hgX^0_gMB_MQAN`s<Ip6oL#|!QUX<b#qm`4uh%bsW4eAVoXtTVxP~>SLV~rulBeNGLQG=uZj5fE;umFUQ>Mxt*K7FNplU0QOI40Z(5)i~B881B$K#=DGz>{ZcOLA=;Rqe{`HXMr0pi5JmUYbM?tmVEr69H0nJ#$a4{z939C=RfacZ@sgnplexPQJcaGZ2*bfFs47qG0V))}(7C$$K1b?!>Z8NQ6`t5H}MB>;7vW<de1KT?;d;>gAwlTdq6V@%A!W=AX%^(~LWS`CsJWs5|E$>r)qb;G^h~ny;WhuEfy6?k21VIbT8Oh!d7~hp>{qAPgLoKceSR2kE-|Hz97lO2UXp>AuRZI~Kj7Q7Nvrwr^nzzh)VA{Y^cOZ1y2p!L-<Xg#D|5X`9{mnthv{C7mntQxt?9bfXf~Q2Mi?n<cRY)35Oo_zMB134hpdER25TzQ+g%K}x~Hjx&v3u>-6|{y#a@5s)LIPuQTCa}cJ|E0U<pDQxlzfXSmcgJ_&<`YhxUh_O3n-j86b8{xYxk`KnZlo#tpb0#eA*Y``?Z7CzX0f2=k17K32*D{0ZHUlvrgC#OKFJiB-i<1D3by#3v%H1yXQth>}UbYxN>Y2h=s6APIJ=V51$$Z|>>hybJ2{8kd<rFN@aZMZ>5j{Eh?MI5}1b|{%F_*0NNwUmaF7)~40qEgf9}>36kHcJPDt3#K5_*+olQ~FPGsB$ro-)t0<AZtV9^2NY+`=Rn7LijfX3w--q&>G0B(ac%B<(m@B`)K4xgn!F^#c>lvGH97N~=7EXBJ2QPjf#!bqK=F^6S2-V8bF#(`JVdPQ_~6eQw?~eF2LK2N>SCBeu2W*LzdAygxCRr0^wIxG@K@e_v$CYniI7>|6E$I#s0Qk<^?8%Q6b2p9Cr&D3b2Epp+$H`H#7L0T)Ty`7C%h#4eOlp|Ib`)Bh*Wd}^@TONs6Sw|~#&1;O}=9RU_LRx7|mfu#C|bqK)7w)f$SM7Rydf#<e`@b3s?t%iY$r1S@mhaNs+V(+>_v&J6#xT=V1@TT6rd5Dk%JB}7CA$dRE)VRM_CA$u{>1f@d!BH-nEXqW>pFl|&iuHJRTtj8R{d0b>4At5O61gOxBq;(p3C(MBgcfBnj4`bsCozb`nFR$?iB}JYC7i|@e6v51N{vaSR`B^RVD)b*@_g&$OAHJ$xlSt~!80Rdj_QoA>5<0n!|onjs7-1}qJaCCc(v#+sO)vi;;Z&p^EKlXOowthH6lj4B`BDu_qQi#ldOE^1mG8+a1_E@gt{8%o0^1BrcEI)(OnRZ;iH6@V4?4lsVv0T_dd0rViM<5ciN>*K=l!-ZM?}tbkQ~}kVQ6hO$>y9H0x&~qKWJZ_^?0Hgj6-uX?VsN$+}W%Ms(NdxIi+2ZZ=2%+P_}#9?4U#^xI5NbWU-NX5#@8>N!LAioqzp!3=tFG;>70gDa7RRU~T3R)lC9D4-`(7JNXh(=w&$PFoO)x!0Osae4y9DYyl8d&dK+4v6#OA<Y+`CI7kU8Wz2@Kh*MXOY~~NbkKYPEi|ewH19A=8!NHEcE%PxC8?n_Tz}4+Es9}j0XE7!<1DVjMrq<APSq<Cl#__kS@fk>6kdm%@)gd1?73}^gacpGt3DW)(9oo$bCEPNtAPa+%!biOproJYRO<mlGjDvGxBK!Z7-QFIX1l3DF}Pn$E)%cr0HH)mNfE&JKWq~H*IY~l!Dld?xoz@FpM$=$*)susZ&8mT5NK&GUYrd;0eDE;V1j%|{R=w}i1gBmoQ?Th%p7ZzoMwahQE|OF^pRBj@Ol(s#iKxB9{)aJd2};|b-*n<!axkK8t&PWVYvFaHD{Rlw(J4iBOIh`3L1D8^`W3)P=m1>(#BI}6;pAxlspp~eQCe|EE#&VZb*+njykRLu<aimrf<Xgpqh8^2yeRUBi^GK(0@ZAoqEg17+slsdI4T3A?DLf3vj&7w0araG)pX6a}Q4-l*yP%($wu0f@sj)7pWR>f-tJiIHRt1e5#xewb_t^O|7>IbrWZ<utRu+2ZZ4NPa91OEAl9t^T2Ud=33X7n$uMg8e?O{M&M}hOB|Km+x#|q$QLpTk2~mjmjE&$n&UHoM&NKBT%OHPhx#xQ_ciKN7L@?}k)Q(5R?+3}a~x$zYnggHBZ$AyRvx_qV=JG~JkV^zBnZS#Ml_CRDVrwycTX(cRIOoPp#g&5fnZNv=et2_yA3s?GOJuT<k<IVYCv>bb_&)11kx0%PHq!n^GFR6Og1K}!Jt*`z*Y(NbkKJ!#M3D-=~3}rDqQH9Z-7E@$DE2~Wu1z=j!uw3@&y{s;i?nqYV-i3Q+^}6rJhR<wH3gMR=91yi0HyGSl4HLnDA$5wNpyl&`G#CKT%;*97|*eU}uvR^U&?{fkFOPhwxu<f(+~I(87Yocyngo-<irXKmeevI`0x+Y~Qk7L{H4DqL{v5i5Wx!%fAXOpv)NPwPqVYcZ@YS+@5ixwKpS~8ck<19Z3{;j!CkH!Vm6<rgA1CC$?FgB;#li!Ufs{6`o(_MqCwLmTMtat}FH0)ez258v3u{#QJs6#;9#)454l>d~)mW!h6$Uiv}D4$ix7!W>aIRqlgq|bEoh|J#H<&gw^{JFtiE$c?pz>sxUUIiX;oQ4)h-uYxmttVjI^6^@mt`W)a+3CQ)D{5og=^Ysw3b5KKL_5hWS)fTuHr4Fr&WR$w=S6+i9fTx~Uzh#n!RW)K8;XvBsU`!Y92_PawRu7ygtL#tg0=qcoUhvE#8l2*;01^DI0&o>w52%SyW-IC+K16BrIRQN}6e7y8EZ7cwzuK^LXnqlVgCw@Rz4I${cx#>ZbbWzf+SXlMdeI3ca#8CMmaVEqYeCVy^80Qd>QQ8BMtEjvqH>UOStRS;Z5S_dtUeU|ZlZ2_nY{H_fiC-uDpWk1#!tm~{iVz3ar8ptQ&OKy6%|vk6ti24favY8*wNjBkvNx??gxCP8ytEb|5LvPul?odj-l)V`l%TI)ky56VWGa1o9zX&Bpn!7$lmS%%Q32sirhe&0my*3QmDdE<00Rx1Q-cd1DQg3FDAF>8e8<M@s6=nH%+C0P5+B<;%|#`N7W0s5=*T`sM|!_VsKyf||Gm|rOyZMSbs<Y%+{9F*?A|3ZwnUc<seT&MMQD~f*R&@xWEZZ;#ISI!?IF^cR37tWa}tY9F%;$ng%e6xE#jJX^dX;l{C3x6rYT#r)c5aoYDqk`ALpxDt;Kv`Lx(~XG@zMeh)(8YeET}g#M1;{Ur^q?CA!6m6O|-0_qawcWJOBV7+y3qOrJp-N@yY`OP@vhGOn3RrzXB2dZ?mfs#!*x$T-WeaizpEMUQX=tDI34t%o*Pz>@iVhlUJ#s`^FD&=OoI$>}g7wRlfe9XlXXe{16L@(e>OJhDKDM=~WkY`ATQdbdVohyyrCfxdzY^@|zgfXsEl2`w{33GjdbPk;mxKtKWoFhBr-0VFs;f&&N?FhB$fU|2wa!vO<;kRgPb00>lPzzTza3LOB@6jC^h-~tOI7$5>G;2i$K940U!017ggKteCSR;E&@vvTMaIFQ%OlK8H~>11fwwx_ufLS%7qT+VD_g(zKX^A+hQbEuDFLsJ`)tN|%#9+Qk5r9Zn|J`q`8X=PJWANt0gEys~6u9<pS$!l_;5i-``8PY?;#~bm?u&a+$4aFxp((<lb^WS^b$ibcDiisGBNqFQ9{7ZRw#wM|*&UET2N~R^Vgl9aO&T3HzHO!h)W!1isWJYspt$gJ=6a&?i2-c&`xM<~JBx%&jt12r*SQn3FZ5<Q7$>m_s!AKQ{{V11C`z-GcspynfGh9WR_Q9yps79Uf#2_Vdyoy?N8Oehu!K!#z<O2*ioz2WhyYOL#52AAUG;g}iVckO}u2)orKXyOFX@hD=f~G77C1$aMbgWmt_pD#-CaUhm&7_Q%x0+K}YBlQQL5GG09w^Isq6|_DmsGWkeCPBpAyQ4Wl|_npt!4vjQRr08XI2+tiA)mGbHc-*R@M7DEx1~Z>a}KK{Lt<exl%NL$@Wb{Gvx_65)+rog{Pp;cQT3wx=Q6?_$8uhYag0Nd5K4eSS5Y1Q6iSEp~#H<Y%L*UHWWJ&;$tT{C-K7Mx*v=K1|bUBqm2^x9R4EgvP6=IvE8d^7Ed+BXJW*0>zz9&!UI+73gOCe44klHtth>wBu7dUlsRLjg#*2kNamMC&dln0lTXV&LJ!h^B7cxoCq*?PCR&O3hR`#oycOc1ElO8VD#KQ$jZrc!4uyQSmg|?dOlrv^wwT72vTzS}W+KEO)p|1Zd0NGF?A0u0yJPPZ8|WdQDAyCcR4kWrHD^@MP|8FkMdAjDH9?*O$)c~2x+#NjAyxBFCIzkf{U(1@sRxzrNHZV0P{x*19w#KJo+f*y>Xt~OGo_ag7*-)E`O`iVQ?4nbA>nI^AYnT@httox`Y%C3ua{k9nZ;>;WxNco#1D4Eyi*^lX=dEAiFTceWujF*v{R-!B(-mfrCMeWI*jX`3@s8hS}w^_(w%RA56__?Pq$2n{&`DLPs_#k$&N5aCeq-_%s7fpjlactSCqPCkE|a@+7O>elB<7}Z~9Uq9}-apcP|>AGQ7ql(#Rdzm~Xen+FRz1S5P@~r>+bAAXF)tS;Fp4nVw|Uu^hcG-L_BWK;dL&oJ6#3Gg-rAMB>(DQrqJGlCCwAEJR->Cyp#lCsiy8m$Eg8&}p}nYDm8__kRm|nJC=M@GUKDnp=sOGV@^NR3<K8ovQLOHp!m<F&PDMs8mxT%{s4$ya^e*mrBv*8iZz~hGs^H6NaZ{oTYAxZC@v%oUWSXdOnkQZ4b@#4I@Jup?Mt=^{qm5g{+QoiU_DAj;w3E0b{fQ3>F6q;?Ove<BZ6VJyc=HmY$nP=RqkfAVkG5nt~9Xf&c<A0AL`1s0w8;zM&~Zw83I*&xFJrgfsw}YwGmfh}@v~kS691sfSIvEHV-|nwk&TOUmUzqceVaxxr`qhN_}x<qjb)3R{J{mDl#-LywaMT`icAX5nM=lovHj6T7~3JG(}KTZ~Xt1HG%g+3J$Fz*_#+VGJ3jaPA0r{bHj+)+$24-v~ICz;YVse@NFl^Ug~G1V`i!Skly975!Nka(9COpNqxJ0xXOKWpWx5EX7cx=>lvc5MLHHL%1;ykyj}bTc{C>JQ;q~C@@oaS&&{csHMIqWy!c$t8j%Kvnr?I;}MKI(aT<(@D#K3X39ityjDw;Zy7`XJ7svqcf&{f%Ch%z-4*E=uSojv|5dJ`f&X-ft|Cdt6EXMy1*72#GG?S5j)~15Ru89$UhEXnFx~(~o8JgkS2`}nESps^LDDO@;Z(aUe8Ztu{h6%I(m=B|&#sK}b@k`qG&&|DE`HI-9q+I<f4vmGx!`C7x!qwG9;58a`c&8t44{KzKK!%5WIIp!H@Ol}jztIUD{xFJRj1y`76%P4#o+4{c2hCQGsKLBUSf?OqE)3up8z+tHkwKWiy5$PvkNZBe^eTw`^wjL?@>7#IfXRSbal@`zP}0V=33t7^#_ILaP%`n8+z%kByA_Ko^N;f2bx=lQ)yE`Sj&aqJs0m!0l-gk)Mw+N5(rLT+uFC1*qBh}`BMZo6_H-729rQ}-<xFkaL|wk**I_}O+AMkr6Vv-$y^CUx6=|`dD>YsP9o4*)MMjmN+kr1R@!lnf`NlomItrIy6P|+$^>}KWKrA^ZGYPcuZ=I)Xq#W+c5>~osAX{LiXRJwH5Vo+v&34U8RXA7@|g!wHrki@$tKr0w7vmtSxz1NM+i?i|8^XDl2=W-a0GG3a#=^D5gD@4M!9ItlKd^np-Ce~whCQD=jm#uc}g<{3RQPp1^gq#vWUTQO#dSPLfOd_5_+6X`6&saYWzaa3cBN8Mo6ZB2L4G<*V+4_<SJ2}aVR%i-{FIyVEg2hj)RUU%8aT`{xu)^ayuJGvw1Ix2(cJ0VMU^mIHd_ANLJCQrv7pF&+q6YruWmMLobSbSd<Vv=xtex(ok#v86TFVEZlwXpX29ul1xJ*z!>xR^abwn&`5iKXZpk7h?0d~6Dhld^aLSQT?ckX=d>zy>`+VchM`S?0yhdpA3>5yRi3cc`D>w;MMG135-orqtKfi$-N6=g&#z-cf4->5{&^HPm_OPRQZ&nt%H7a@1dW@Nq1xLfG)S}nty$6HOdQsO#z}`(pX`*I9j#=c)R(e1>VdadMvfLFP6dATrvU{fMm{fEVkDH1jnSvZUlrBU*_3d1?$FR1RGMS-(p|i-CeDF)9NB9YOc&@AL=}rc9(Tq3V=Rp}tMsD_Upa-I0m2;kr=9@{2v{!pHDYE2(f;&+16Z<_P9%(um%7Cnm^Mn{{C5BPFzTipU~NcKtqC+r2<f^^9M9Hc>!<|2(%$W83Hq2@eO)XD1#@WhO(FLrR6tJv5I{l`{9S?nLAd7Lx=fjsmY0)fZv+9RqMNl_^7q-xa#=y9@6e(Av&Ia`y|jjM9f6^eS^rAz+EZknwJq7y;HjM(zLAqfDRHzp(eNzx>|Y(Gk?eP0N8l&`ax*xUv^%hIV^0rYnJ<cx{<kOz>Lh_Hfa)ENvg64<wi?0z&B^rPH~_K4tW09W=uwG$h8h+8iaIE(e%XLN92j&`(GTYhw7QW!m+}6$@`9g&B)?!9mQmhUNQYwPCZ<F<R2j?`hNo_kd6jT09sH#(0Qm4@A(v9nJI9Za`EUw}Wm*mkyr3OIIGp7NY^H$rZ~+g3E5y&J+ChG39Hl^`Sh5@;{?LzrkHcf-Wc6&e7+^}NGP3yB>|)>i&n_%ZE67wNIiEhB5K^2=jw(AQ!2lJd091k`DpIx252}3ER-(e_Hg$9U^BS`e1W%Jn<z6BJggv4?8*LW6-H`@51`GmF1@4aSYW_v1JK&stK(H!H&gQ?i?~X~u_BMK}`Rl~N^l-CQ<v{4DRe>lae=2z&-)LC)Wlr?t^xp6@KlcY8WDpr9(~j1o8o=OW`zLL24g|`#)eq1%`&2@{&cEX>68`{=3Qfm@N0yTI9*fv4!o6&v;im?GKqU#+fL9Sp9LQVR@#+8-N8$^;C0YhwwSctbSB)vwkd6o#y<`C3w%-5-DkTBsk_Rr3lVtV}TGIm16L5~=dpfS?Jm4F3hdGti`5bK<05HJMtT@Bd%e6w7(icNsR#eiEm!g)0Bv6&rgO!BsrNQ4FT!hRjndus&vL<IpT1ikf#emVlXDUiJ3H$#k5=ULnP*PyQK>E=__YB7;EzPDcuvP6S@%R66c(L6LNK-zqtR1NySv8jFUr3Hk!kL^UW9&Ys6o8?7tRQ1Pxgj@Y!Vg?Y+&3HW(a9Ezdp1Z(>LLpmB{})kOy?;&X#u@Rn>u7H_@}@G?4Qa~3*yrvsUK;JEB@3I$boeqNhafdPyy;u@m>Hn{nEqp4AS2XHc7f}SYjkzc~k#9Hlz9yA`tI^*qiHuKR>H#&j=SKnJ<zeX&`*?W5Jl@z-%de--qz<V`qs0M`?un_y^1QY=@{I<cU8C5#dG|_ywjkQ9?!V3?Jx=sN0lw%~?sp!FamQg3|(4sZW15bnlI~CQ?^XO(eboqF{MMN6<2yoH4f|3MRsy%l)z+Txe_t7_%7NsiU)7bjP*%-+8~{>ti`6%x%(<W)IZ(8w9$VEJoRsddCXA$N=jKUV~aSnF^>}*hjbMQy@$QkuG=0<xXMuG#?Wfb$4uncyXZNv>t`xg*v`ybDDuRAo1q+29C+I_eL?y$!O-+BLF=B)g#{m&*<xfn)dYCol@V3`M}FZw_r}tBc5~ZRjjQV-8dOj{n>JR%KHo3sy|5q{tnK%&<VlcS5TzXf!e_fCQ(#!-f$BqPBfa2@9!R4ga+R#SEJ&qry%okJ|7m?N$9lEeCKM%N220MC8NI8!Ux8bD!@BEGWnh3PynMdMDNVqfT2(G&H<6F%4vXs{~c{SHo29`@v7$jm7<NQ1HXXtF#*_10T}IRu$vB7(le%YijU;eypxSMgb^c}^U1))fu@c6p-jvfrNorHR?c&jEpv|<ZldKMMOTsd!g{P|?uBVH72?c)eG!i8eH_Hi=yhG?9LLBU?SJ~{l*%4Q!G5@C6!V2TUhA6zluwl=+k7I<(c3STG&f1_T#Z+t_MeliikY;La4l(|#{;L}A)n{Fy=%cJpk{f)lJFnd62hWphccL&C==EE?#Gq^h-h*vHx3k1l^>SaPPGS^z?U6+Z#b^DfS~H06J}tsTJH(&z>*d$C5xh?bL@hDo1!p6?Dx)DHiM{DZm!J{==Cf*9ws~-u@UhH!ypOTtVSYguq5=6c0X^zQ=)o#D|EGH4SSdQeY8S*VCi3EuhD9PfAXKDa^P;U0zqJ~V_X8A@`&w*(g3gYq+jds(HF(i)xxQE>DeH!?nzW?Kd9KxI=OGxslXGdK^Ff)6c(Ga5Cyf(fu#Z#d-^72-nVU5k^C=b74w5|zn|TY#`hRF{Q+Ap-(%I>oI|$(DFSE6!#0Pk(H(_=YU1&~C38FWbeTSnJD!;dB9~k_hc~`UZ{?z(5;d=bz;rG!B>0(#){cv~I0z8`dJR7c08os$09Lvk!Pa7;@O2w0z=g-{m7<6d`9z`0#;8IeUz+c3J9B)*dVyJ({#s*|T|91@v{<{I1~1G6(PY~&5uC)E9h{=xQwZ?uwTg0sk!yYai)$=vIZf^YCg5WG;Y9DP45qQGYoZHwHFT(tASKy+;q8!$Xol#Eq_ey0h4xmtV~ED*S3yMGf}&?#1%v#=I4NOwSbd&sb&!>FvBY?@5t{v%#qX+9Fa<F2-$!P9(?IPpzcE%&&#idG*2AYKw`gNMKs5F8ws{{9H#*|{Zz%qDW?)-&Xz@nt*Kddn9)r@9&-x|gB#*r65<hXEBUn^o+F2AklQ)x-ozFpc+b9lU?JELXOF)u@y$;;YlZ3v%tQUZfguxu+0$ku3S+gjy<&0HIn<(-c7!})31g{_Pep|hC+%rdRS?HI5c@m^tFt5ZZ?Vw14msVslgjjg_tKv{h>{U~+PyF<3*sIAl%UescFEhH8S6&f7?;zA!>AnQN@7f-7wS}oo=~Qk}Y=?VV5e(Kto5-qCuL+y(AXEG@AM<l5ZX|iL&diURb=82__>9yd0;ya=+tqN1-olBF#jKPfxK9T70s>T{PxYi=i9%t|I0H7UJU!&6KUOon*?giw=`78=41@D4sW^AKTD;UHfWL{9OG>elsnaxg@5K7kQf}c^K2j>bZZ7{<fHFLR14go=RF@vgXRl9n%A%~sO=9~|26Nb67HpjF*>)gjq`pEyBDL6e#M^s9Y})QQ`rY>B3@Lt3QC5k#6|^!y99%+Dw&jP)tt#srEOOP>W`&M**-yg&7At&|Ih92=j?x>7g>lT!=4_ZFw?NZxP7}@qO_6;58-z{LS&PeY)fDg+H@SzXK7{}djkQB?ajB6^Sm<~Eh^c-&-?9;CjND89T~*=qLQA-lAOzF(5>*|g&)(c3V7I`pykPR57(@I>kzmwXKpbp=kmS{UA*W6cqse3w1yA(WM4>X+Ef`l&ru(=#-2{l~0QZaa<_^%FCb>R!6?;$ha%a>$WiKx>OUCS=2leC#q}i_2&nFN*J4>kI)#>HZbODr@WzxqziD}pS#^486;~@$2_lal7YzGFtAd<wHUm~_f2P%m{wM|wjT0}OffRFNvK%z>VHEv{^J6K8uvFK!?Q8ear0=E(`DHaKuI4M0}*bh1+cLk~BFTnV|i*ISW+^4JU{7F0PYiW9k1H>u-HV3o`&OS4s5<+I%q&Cf96{3YcD?4J&O|jT%zV!(D+31NbF@Rl0@0&3}|L~-+(BQvxRR1So|DPR0+xu_`g=ZJ-R7a=R2o$#>K`ZS3PC$G%t{to(BhVH_#h}CFasqAl$-Cu61Nd4c?SSpABF6Ag=&`+~ug@S6rdmGsrb2(Mh0#0Y`?%r5PyQj6t86iFrfruKirY@THSrrm^wJmlys!~KT`LhZ;<9v)2gB7{$LG<egojW+T5);U!1ANJ^%C6E6JZKhZhp8Yl75&w?BuEN<b!Cx!9`rqf<6cvwT5(-?8<83UFj-D;RKiJnu;~n$RZ%vhF4pyuaBtd9o=_+6loVwV%SK|HDgn!qHYPywu8r_2?!gVD3vY!k0ODFIIHev`OAP%c0+$QaLUo2b}7lBs$_!Vs}X*)>c=u=lv=z08ABy<DKSFX+JD8MwlfS?F$83z0J|(!*~O?NaVpFjic7+dcpg-)Kgx@0J#~gQiHtcf`6$IfWK?2>vyR_+2CghnUMfY$%p$8&*q1iZ+Xgl(yhh|rNR3+G_twd~XiyUQ{sXHDRWQ`2m{-o=wi#MM^uYvZSom3AuZ`%Xe0>0B{v^`sR$b$c>S_Yt>%;@|R@N#eK~xK_QXnH3abemyyj7y<?KK+`sPur~In|6-K9cbK6;55-8y87(XTDHrD+ZGkeaXn+Pz<ysouo;aymokxCgJyO8>Ov-I~LkD#tKS2q8+LG*NkmFYz5OX`QLlck<ZI77?wddh?nlf=DvWtZKPpNr^REP|98<lf1a0C!~L`#0Ve@CQgM)kcl(fb#HS{N5tr|e#d;lM?7+$XY$j%-=dn3=IB%Ft#dU7W>3J(Qo&|9}2wFbUxbv2+uS+GycTjd{Oj-p4@TnxVbcomAV%mjH^3{oDM~uQ8MhY<lYlo4Jh||tD<=%%_+J4k^Du_<AGT`+H4zP%+HKf8{;YF?e6|AhyoQPtW7Ug`JwT)F-3*SeF9}nqcINmxnEKk)IcO{Xt7q_FPnV!l3BCpgWPYQ%7s{j9vUo`?HUJx@msZ?Q7<4%dSh9s39M@fmJ?zFb68z3Ob6XZQ16dYAMKKcDQ@cNt-y3UQDHkam?%B^Qz7x7sG62D0iOF{>6-H3=;ITN{jLKn-60KO73n7>vEe`Wr=*eoHUX;tkvaO&rnJ^??rP&))^!_pfO|EFIjf1*y?KqU;~Tbpq`{QnpscLvz6|5PT>Pw5R>O<L1?eeB>-W)Y#N#zgSK#YYLX&h4=E|AW1g!vH%}LGMSIG}U>XkX9rHABlF|BIX>7g}vpPGf<f<3i~0F;lihaGA)khtH@P>XnR)cz*WE`TZ;`tStfWuN;W{R);jE4T7!+&%CkV=Yw4wTc@+1zO@A)lpg?RgD$3B@=Wa;TM!B*TAnt-d=17Z~as5t1ItvymtMZJ%3^9hKgl=9JMQ%;FyZOtz>Bx%@HTKB5GXz54Ag+j;S+zw5f#RZq#e@PXbTN0KgOXuDtIBGp2*Ph3pP+~_SHVe2kt@SZD369Htu6H1DP{jo$+XcGKa4f^4U7K+@Cw>5qT2^MiuM4C=3oSD%N0=+>ucLJqAv^buIqK_w8BXyFm;|7Vx0R;lm+yuQD#0gN&|H4rwYt+-j(ANPC}GNWjSd%xzZZZb_&hukZo%qKOKX}5K{(we3Kp8lz}99H$L7eOdh~iu6nNk1N`q8N2tT9T(OJ+d)c57v;vjP3ScalsfXdKY+Pq_L(Oyf&>_C2iri+rptbsv>4s!sf*&(@pQAuhs2_)kpQ*S+#arCw_ensKx~t`(?mu0hV{ka8n(q=|W94DW`Cx86m1K($ZNE$M>RV2v8D#a^5QKcxMqB~j)j_zgkQ?Ad&lH=>Zypa4YV+eFA%XBQI1QB3L{Jp(s#ueCnxeP2bia~{nYoBVPChJ8oN?A$^J+u@?SG}szGx#+nJ$o!t_^EQC{5<S#^?|+F3M3WD%kRMPjm5$HxR+`m<qXfomn=?tzo?VXyU%!O_>UcYJ89L;~G7yl11UUSt;<9{Yis&G-YYa<gQ@KqzJBmw%Z>(7-3bSFoO_n7z0t)#GN~ypU_%&AH)xsd(x56tTD2fsWjU$iX`8=^@MBDKk;er9s?*2OqE0y$c&&h-{`L3PkIIA<)R??Lx%@sfdH$001n>(-2mSJBwCe(>xqKn7!fv#ZceRp>eu?kyC;8BZh0hARPiYZN=3GDgqxA<L4TaCRY=KH=F)M9JZa6gTZF$%6j$5!V&6GJCOE~&;0DXe^~Lyg%iO+6Gg2#xL^Pd6#7S3FsUng{QCF_8V^Sh_eWs{B8<Bh3uF)zgG&3oVLNAUfkW1Q&GOXVW`E!fNbosQP8Yx7xZKgPnY?5%Jkc5~eQ{}N582j7mOQP4a@rZ}-+OemF9P;CM$_84<?$BlmajC7$Uqn*6NfcgrIyb4}#Z#4qWu!F-Uks(aBQptN59^o*jYhd2>rBT9g=_{*tC!BNE>XL#&m8j=%Sc4kiD#tB9(AVJ@Y7BHI@Od<wnvI1>ofXi+}IW2%zD-~n;lY|`>HF==LAKA<D3`~620c#uztKoh^|!$W!+ST4OJaZi+Yz+zfIF&otCUTht>3uMmb8vJ7x8;p%~TmL_VlBQ-)@U6cKsRT=`7c&qfq{Lrv{Nq*i1y$~QEuPL)TGg)Yy;5GQ@<;c;9pGeII|xV;!eBE3vmNIPG;Y{W&1R564!-K?i@m1#54uX;*8S^1Vsos3Ig-Av7=q%M|6Vt6Y1eqjrv9x`L<r)nwY{D`RD8h6G-u?$lrp|PumsUk@>#O-IOr$?lxT76w!KS|Z&lujgnPa_)JH1nb)a!*Z+j*EucG`dWa*GxlW5{)kvvzXm_hh};e&B&OdB9keHU8Q<?@&tzxXXh&GRvr`Si54}P9Nm;9Q@Y2k86iv2#7sim*Az0X&dCf>)n2|*5tT@qlIM|0gp`)uF{sLuxhEsE3|S)+Qs+aZxKuK&wi^=5D5g>6dKzZfqAA%sk4ly1In8P7R7p7YOyxC~$M~7=8v2c@|JZb!tD3LY_?qoH%^hF#jHgQeJ<~MZi7umSij;}7LpI!0GLgllZ_qo_ng;dXh_Q<B9~ss|LrE|4@yGHEgHEdoKYh63<G!1Eq-d!ko{&*I5~ylsUiD){McZGlDpkaCA~SYcJ~GB6=3<<cQI@o3B-%-tGbM3;b^i5K9KXmns{6yzgxhs>g@x<P+=gyQ-pbUcM5IL~c`sF!lgL*wTtmhpMQb@~QzOMnyefk<Ovu8vhH)ZNZIgPVfv!6F)Ou<$erZE8oVPxmq7bb}g6r&5UL%G4s6&>6xgV2-2_Q%eBt$Vm8px6>Ne^?-F#^gY6opb4jj$AiGQ?QJ2qQ8QNgyIpC3#$jUM)!Gm3xmJL?P38nFk&>zt4IbDh5_r`wblP>yZ7+2P=UuWV>JeXEvXpOF)dLpFKT4GXHFTtc#0NtEj>)WDVWQdn*6=U5*J!qX4RqFNuLbwzpLJr7Tadl!ynXW0{gn%OX^~@r0`bvpG6Kfg#_uX%_4{{&r&l(yr9zL@e-)UsR2UHXzc%d$X#-!DwsoGI~I&rmVgwC(qjGJ$h;+Ib|JGiqac$QyIC;1p*EU6X)TL5C^Fca-S~n@ftNe4uP9aFvl!a2e$i$d>Y(iac{{v_jyIH*~~8(9Yqhnc!GcvG*4>9*YDC@O{t(o8Mk#`43L1-X92RvJT@}~J3(aOn@>*Mss;~#kwH`NET%vhNfL@t0$KT6B+XmJvP{B?sR=C*Di|rNMjemTF>RFqwJnqCYCFBHMx0kT0vtyiT<KAjZ0S<64N-T5l2*|zdpvT*iMTOqr9D7E;Y>J!fABbHn8?BqQd|z*E9IZ6;4O?pw5GC8(tluFZJUjS9^~U1K|#LJj6xkf1K}tjr6(N(hL{duP~t@?&#awJM1*1#(TV_&DLZ(z`bPT5OlSetg3@5W7hibR2>H=CO}M^9Ot-G@fZY|{baaQcao8{JfWK&ZqU~w&NJa$b2_>N2ASyAn!WAq5P~r`p^#{WVW%lxkCLWIVS<!rS+p|0@)ucMTfsc-EW9I)v7n-yraXRQirtXd!nQPtzGGl7~Nn?*Gc4pSIQ{PI8pjdLgu-dBd(w4bJeJlG`#X(?JBnQC+;{D<a#8r^{%`HaR^G~t?I4X*2l*7dz_L{LaS&bZhX#wKCMuQM0ZMl+z^{8O&!t{i>OYO^r)(gd;s!<k9L5IG3Bw9e&pUK<r(V<sHjvyAo{oXBeOE@6-RfjX3aX&9+^&U=n6wC_RCE3l?L;TAAO|L84&}%xM%m^X|r__fwm7Gj9J9YBO{KBp#IM^k6(+e64=!l`%KXs523g~U`O6Y1j6V;(0BX|F4w*t*uvKao`Q{Nyfc)-+g(DFG0dTcEZnbPZ6VOP}tqRh*Nm2WZB;P(#tP@A|9FUZfjKfsyxK6;Zh5;*^?|0*^7tA|jgD?dFK8d8CC=@JmHA`rUxzs18Ht0}YZjzYap)!@?|{qtO+(w>_W689a-`<411knyLjfW|sXRf^0fs9g(4_L%+0Y+m?3Vz1<sARMtmgQ0oHQ$o(QGpXR6ltD?E`~X?3E3<d5Mip~G<Fc%hqzV&ON!jCP=P07#6sH|?tqxVm^Q?mx7*y)fJ$$uc7pNgDk%AQbuOxu-pstp}s`or-G5gvK@R@T3`=C9@9vOaK`&&B=;|L%hw=N$ft`2d7YyubsQp<`Jv_OwOgV{TEW4Qs8T|q+;XS!=5!r3Qk(%d}!oPsNer{5Zxk7US%0RDIzaQQXS$JbMLV}h%WI_I<iba>gGPx5n21vMNsTRKh*J0ZXTafv=46p*yqtl1UNWG6l{K-DN<+1(3V{f_~_?A#d|^x2R>dj_~!N89rmyIvzXB6#U3lJLKo8jv(#Xzf@OdQubZ{Nt(XoH7KRo!@}Iq9<ylgeKuXNDc{U0?I;_-+~v8m9RH}Q*cLW&R&u@{w1LyD?G0IWUQ2-8f)?sr1j|*cRu*4HwuTEc**JeGb$g?Ehz?&vFjiQ7ufPl;usB~@nPXXqSqJgoA(G;Jl;&3*7~x;s<34DoKLE}J3@gLFHo}0vF1aVmjS>0ixGj*k*KTf;8wpx#8pBg5xtn0Hy{#Nkz&1y$FuGQ;`wojVT>cKirZm4gclQ>8k|%V!-yb%1!r>N3=YqTZ5sWbUmHv@WF^DT&<nNGee#8bKVO_POB>0W$tuG+-1r9pXwklhBledTMKI78m;f%77n@8}aom<CZk7n?RRf_b%<v<Hu}i%@U!%~R(v>{?Y?FjkJ<dI(o-`zN#zS%j2}HpsYnvh^^rt;G<}l(AF2}VN9s&{+o)^9Yk(CsQ+xs41hM+qbLV`Mj0n${|ki>zaejR{%`ykJe!?7}Mm4g$8elrq*dWyM!MIychDMl|%)P^yXR{<$q+cy^-O;%RbU`UEufTMscdCk!7IV?0GfA0m&#L$N3eh8UKQW6a&p8Ul}!k)1+_4x1cU64Uhsz-vFY}$hN!T~6ZkDw*hYIO*RQ@fmhtLh;R^+173`+|h1G7-4rASIu7nB=Hp8m&-C`QRv{Khpk?cTKTPnA#zoDvN&I0!#8y;6TA>>8$#IF!~@&nQ;TC{qllAb{3aUd$!dKL^M%)<tyk26s0mo&=|Bs;eXaJe-)?5>?e&O8WgG`0)dp9c^^`UUN@E=kW6#i>J3DAj*?KsAA-oNPRHi<)SFAw>x~<u)yq$GP=D?YJVew2<lt;p>N7Vyx^2#UwVNJ|rHfN8`!b$_=2`^n_O(ItE<Hh+;eZsAxzSIAjIv<5YBJL^$mW3U@P6zeahCzafy29dAaO&w<a_PgFmNt4j1OTbO`L9T>AkJ7_dwP6>P>UO8+PZ;2<SC1Ql-#DZDFFY0h*p@RjZ`l%2jsCGSC}979!6LR$1hG8B`mkv{PjSd68nO(6tdKOZHLKPDLNtP?E&PU00#I4%<tR)NP#9UMsxqfNiNinjwwaHxCZqn=XpGdh0u{#-vK(m0%CyP|{eCo2B6F5BjkE^^`71QwC3fKoV_QU#7=0j#Dk?n%ZOllOa)Q0i&w^f<(wibDH5GNKW49Vw1l7F@WukUh2}Fu;b$>8hYtUK+Lz(KoE6(GFVK{D&ImE^TD62!xx|xQ3(d32(+GKONW>jO$N;bDjfk6h!B0%?8A5ZoMp5roqtm7ZG>I2=qa^n#us7VKBMXRJV7g`;MW}x>x%MGc|H2=HFlWJuXN0D7c+vRh#+H7x$Xqq7Zai;HKrwUnjqgDn+f?^ROR7vwvnMc$Z7L9;EzovwHX3{8Mfvav?PpjU1}4?v*0S{w#`tGQcR@n+o=Vy**!4tuc0fLyCmehUY3%Yvg^g;7tW3&+V3}imPpO~-IL&`>M4=GxRb-5v`gt?TuF6v0OaM{Mu3q8`UAj9LP>NV9m;bMn^kdsJ6$^L%!w~}1rf~C=RaEsb=1B;b#1jnPbX@5&o{!Rv9jB*#X5Pao&3{wU`PFIpdvjXeE@fk3m`gkk%RQj=t2!tGaUj<6~<K$R=@W+VQTyWtn=z)7xsLn|0#e)eq!oSb3~Z4oY+<5CqY*^Ym`3iw_N4CoO^RlyYn*>WQ`Ra0aGQ)5uFVHhVOx?Yv5H+)_--ckx22=abw>GjcOkCPdWt|c3IFT3#ZT@ozRD@t1mHx^ed}%C0u%`dK6gcft`^mruq6Bvvf;Y{rF@JN994C(@Ko=SkNt@W-e?di@a!cy;@txGRFDB`Z#{oxWtZ93{sxIDi1W)&|5XnI09!)5E>J5aN5iGGZ`6F`@=pmQ4hfee`tpN5QYfY3*F)JP$K;QPW#@W6Y}vWC<VP<i4&glP1Z(DRJ`*ELvxBgz|?+tGk`7`P)cHiKiD5$o6ePlX~rNtlPK%%=PZMs6M@}QW1-$#)ZxH+KY%{+jdC_hrV$Ighg5?8|1L1`(RfM7P`0>&-ToZi6W8yjp%dW^C0Hj#*5X4Zaakd7bGhityRoDoOf77I|9|2(izBoI&tQ%9?`kw`aEN<r_Oypp8dkf97nIx35ppj{#2mNPKAjUDO%aM;;b{dp{!v12ew($nVwPV%Jg^SsS>UklnGV3By(j7e<X0p^{W(V$<14+k_sVS0@hu=D_iU&cM&dMa+8`bI9{dSq-Qm|pt3BRTOoIZL!7L{1c_}GR!}YORj&8-~-zZQ;Kp3GymIT)1;H4X{H~8915r28vE9$)egBa^kWMvy{&-+m#eF8cXt94sIF0#r!z>y#fgCL0I4QUF(fqeZz5fPCxBU`bZfcn88xGuo{a`UO7tYDum90=@(+VCtI_sR;Pn{z7w0JpdXB@hG(<7h@k5jBMbhxz;B2RB?cYrG(=jp7Gm;-&6x4(QpZ&b|UEv3|!}S7-iYG%mwhyR{H*9SClL{|53URfLDZu%8F^-M9D~)rbL~K%&ZS+ecA?u7<YHJZBQomFBicAVN#Z?Fs8{rF_Yri(L}M-=ifz;SS8A14<xCGe_`FhSUMfz;{}odQ8SEw7zv$W)S?>tc5*M*T{}xX94sJRvL)RFgtz#@xcl5AMu7|EToiDCYh4Hlxgof+{=0fUO9200q+7O11bX(s-I~X{uz}W7)vptj(2x>VT!h)`)ke?17kN*#@Z}5sRCOyQdRACXLr}nUG&Y$=Qa~}7Eg|ool4K!JwL5Tk)5|Y$N%1*YhD~DbqtT~U-Q>I;sGK;RIYPs9D9=wyI(?-x6<vuJ7$Ir&I?ME3_BJ+Z>%2!yZ89o!+-Z+W9!TEx$nA-m9e?j4f@--MBtVeR1OdpI6z3yfD!=$1IW)vGH09KGYVKXM98M{yY~ROz)g)xT_LI~Ek!nW$Cy{WwflbE7d(^>GCTR+^TzSLix1KLS6px^RQaVT!WUTv#};(&Bfm#~&aVI7gRH%ZW0gMk@?MR{{|%WRx<~&O88ZCDh7LO9ZrQJ&+sDr>Kl`%2=1srtXMY_|2?&`?CKFZr(aDa4#(!I^q1pE;v2wA%!6l7C8d9O++Qh~uHjBaq($wsOQJ0qTvB)mMhb}UH9OLtpxSJ{+jyG><7D+M2en~ME^t!$5_we~cGAb}te1;FcJGWl@S_H-2oSWMBV)F=HBOdJbx=kj5p-jTTgao9|-tEghe$aLN$JOQ=qyUi5;#kL%<`aE+&iURO_MsJycQ(8K(s?vEj#e3JX2__VGxN}}yHmrnvv002w(Hmo8@kr*UvlH_Z|<)}KmY)F&AG-UnVY(^D7L@z?T3V3Y;{qQ*h(#tr6<*p)bdfI4W=eDb@`r2{}**<7_6>wJacxv&!x8G#(L6hh3jT5eaE!h99JT3ysuBQHX4XsG*U;C)jWAG(OfJ<5=#cTNNL;ae8MiyMQ$$LKDYn;eg9Ul84(#785tJ6y&9ER0$D(teenB9;R4s-`{)x8@PI^y@--(VTu5v0HQ1t)9pi+Z0DUYfC<=-MhnE&GR!9m`Jc^rCG?Hy|I0Uk->Uc<ekXcn(Ks1P0_)fYepJRuQWs~gO-`zh5{U!AGF8|5a{~Vk1$Sp>H*;u-St)p~L%Jz1yo88AI;d_5~5eBgWM%+5~;<LJm=*HSu%*1T)W||(4W@1-Wh2E^{l5wG$J4J}FG?54nFl_UaM2HZ<@~F64%FfAdPu>w`*<|)IRUXe)n9P*ftY#vaCD~vim}O!4%__4M2D1&iu^r5EFlSE_3lz*wB3fyx)l7VPdT2hp`(X^zXDcS454F?5#4`ICA*aLxiRdKAl`zMOr6iO_1&zlf&+0snSga0)YsS^gz+7XG9fSzMA3xxSXSb+jHL!&033@;-7aENw3V>?lcrFA|RUl_1>HSs5*lN(ZG)42d^~>3FC`lz^oZ7a=&{`Qt99KsfMCRpUGDUM%nD}VqPzRB)kOxQxRHf6QDyy+EAzP7S(z@=0gD2fYl21z=i#*#+q%1Qhhcg+h!usmh?BrZfXBtGUCMp*v44?;qL=OZ&R8WBG!CrvDfrV?Uktc+GFq!BE8n6y`I*(2Vnh_2vVd~qaE~Zk9nuwr_3k-}^Rdrign1xMNCl$*<%?h6cEXF=K7CAgjNEkqbgT+!?!Q43JzyRXGJ48r|`JFx9;{d3<P?b$Yq3-bx?`VuXCJqV`;4l$k9?W`X&~6LSUCz#r#oURh?dz?Xdj^4^(Q~drZrQxm^*Yz^y>)aESxj79v_p0%MV$wxJ!V!xlm$-*-tlyFrpG&!S@5=2XpEY(f;k7!IE<Q@pz|I4j!|WQgL?7yj{pChTNyXLlf2G-<73!fYyHhV_`H4Wj?uYvCu6(hCSgC1E*)&{wa1YCql@qT<6e^|(mD5i-<(|^zQd2t(VKgl?{=-F1q~4h(7pWpIrkQu^nM78Y`wK(=9+K22o+Y5YG9z@pg%u$hTQAEn`~zYy(LhP&Z9ebi|i7%d$PGT$s8ek?Ov2mx{v=ofxSQ8-rR#sz6YCp`{DG%)|zaNK?V?ra}FajM|SeXhY6FF$ZW<xekhE>+51D->RzRtj#iZgTO5*()L|MOZPpaiXmAWl8WivSJGNK2@A<jqy&H-R8)y@yUeKpCcE0=IKDq4v;CpYXi@QU0IFAm8DZ|D%&nc@z$~XuOdZADcMKbeKB3&IE&T|Uop_DlzvM*5-VG|BJ3f)zPOWQJa-y%^Yc`4Co^?FDbX;`n>r@ytnB^%jFUPYD7Mt7TB+0%OqYuDtFTPk`m%T;cEp@N|p6l0gmd=jPH>#34dk!n^hOTnfl8Xa3((YV@Ib$_yut4rkvj5L2w!oMPEf<B`EkDn@uTC)2^VU~;NiYz+T?e=-3NgJKDPh3od!aUla$<@}&mL_!`MYMYGFSljrdSi=lPra!4-eUh=6~&vl$$yp2FT%1~|B^$@ay4zs7<AWC7^aAny;%ZPD+9ACOvdGcx_!N?w_{Jz#<#0g8h0sYGvm>eX}2C_j&EA%<5^}XWi(728!pX_Y9&%*YgTXloGNCw6|HJh!&Yuq8yl0dSY`$b7PvWJN{QIS5@95kgoJ8r@0_c9dE3-ntp?JLhhaya#AC61Yc$bX4~JrL+u)y?fj-O(C6i^(<%eN%I24o95wUj%+nJyH%nl@1b*Vgf6ADv6CPePB$*EAxscTz@(g@4eNCwH~VzV1nW?zqIZP+JnU(HS~mS?M}Gd-5=`0rzpM$)K;s-Px?w1Gd#)Yz!3Rv?}%<+L!sMx&zQ;jw(?Dns@afo@F-wQ2M1S&Mvwv$vFra9d3h$*c{#Obro-UDn0IGjA(0>9>`U8Y)v}k`;}abbr;oyqAuOr68W4OeQlaipnUviyjg+nNwE`n!N9%=I2w*ev_LojozA@wV|R5cDdL&P17S<)w0m$wWxNAJX@h6F)JHQtLtl3R~sx!nNT+R<Pz=i^k(7?qjV?|(9CE9#v;+4*_}DLvl9abiU9_@Iz`7|QB-SMnF$At*78s&lg{Z-*<b?-6edKJ;^12*!?7Fx4RUZW;m~2)84kNlO%p8GfCBGMSPMS;!4UZ-@!l*?#b$LXqD+P(Z=9k?QdJ&`S|$v|{j{i3Jd=rcmWR@zNNaUk#@Y&-p(E4gq9T*oiVOw=Q6`i~1)UW|LQ(PXRIKGbakajx3SC)2ZK!DKQxHv#=#w;28x<QHTiJ+g?8Q<Z6LvA@3|oQ|1YjZH?F*^E1{MN<#Q=LefC9S}cx(V7H^Y6feGWe2cf~f~*^OW$5CRgg$70~|SP{$)#GywB8Hgi*9K-k!oP>xG&jAkTxswhL7n9if!2^WX-W@)|L4Y3UpkP!M5Dwo#;E4C&?}4N$5Us)YBE*Bn01afkju7q-1R5I@h;IjvXc9iW=pZ9J1Mk6RBBgYQ5Q4ivnayTZB)lg-XbkcAA#h^=M?{b8z)XP`A2<vdZ~z7_B`^VmEAVjJ?*Z5zAAqcMNc#sK9a#8nf#@dC5<8!m-C{cHLQM&#6X{+Wk>udSuGvir6;On-+@0)YpG~Ra;IPailc{tYq6wtUq~?*>-Js0P`*MjCO<_NvWE2u<PRvE-7RB^zQLF}y*1=0d#U}b}C+logEMhAbQMqUHStlj|E!$L3b+8fb(yp=fk~OOo0>Lmb2??$)6VnyInO1`jKIta#9^2o2Uz5OR0u;CagXV`qp)g9d91F|tc5ry+1clS;zO>YbvP3gOv>42^Kof{bl}Sqpon4DU01{zagRom{2LGIN&h8u9$h&jjK5PW2^YH)i`-SpmYvO8BjH(`L9UA_Cls_0AGbrtAJ|hVakoi%f0fh_S9BGUCrAOE5?kI4ODr~SGObEaL0yuyG9=Z@nG#iI=dDa~E^7qcI%HOESpNWAm?~qE=&b58-joIBq{lpPeVS?i8F^m6T(C0leDcOVV&;RY+?AZ5~IO(g+I--cs%qG|Glg55XG0OW$=QHOcvNC44Zr{Rh?HbeBAjjR*vqT$r;IHTI_68I%49#fSV$n!BnsAS~ndqa)0QGd!IR%VDBU-?>Mfof{II&0z7GQ(+Wa7_+veRV8T63)Ze;Jk;DakyRd5-l{hTNhkamqy&izPGLFU?~s87dPRigv75Mo%IclU{C9Te~<CeT&r70WF0>d7qM{%y3dT70icX*=Xu7^zqD&?Xb+5*_K!=mdV9qMG>SWQL15iERY80FD@h<2Uo+bO-;lukH+Ega2BL%tJ%3QP4|f9g5<d%b>@49$1X>gJc)YdigYxlE+k3blYcZb7Ep?^nKU5`3<zUtY|sy=jHqNcdNvcF2m<p!03aTai6atuG#U&-APv-g)Zxd|&5cD#f>Jc5!YPVo5P=2}24DbSKrp}n0A<oWz>}B%!jj4+Q0t!Ila<-n_XRL3CWdcubK8C-6pHguu4NpeY(!;5san3t)H${`jC=#ytHdoTTF+x!?OrB}CP{W`b^!0pDiVl#JT$lMN24D<1=qk?0FIBydd2*v-OplyE^5E3S9QQ-J)0ReqtYY!#OD_-+3ac-4066%E$c|4kQTF1tt-bdeAM=C?7qJv$R{P>{P`~GF+V37xIJ>qPd%&elg%2P)h8D`n}Ac##4B+ncxI%)m}`V?#lm2xQvj|l=;jNB_5DvdB?tzNY)t`2SyRUmQd~0lwNR{kIw^pZi0*C4(FVn0tBsHHMB!R-#8w0L5vt!c(9U<b;F~yX!mR)R4fo@{u5P(c^Zv))LA0mNWS(myh3k?~0lPs^NT#50r2`u7Or}BglDEgxlUic?or)1-r1!xAvT^S7k@qZuI{#E1<EL$llDSop{oHp_@Q)~%C}ZK+7oo%69SZPW9_p~1DcV;d(ohBwpK$N{V`@HAx=$??7V^po2}gAE$Z%2kD^;k!1K=w!F}3p?VcCkBjjP(4QMTHKx?EID2j3!vV&?J7@kcRWHsS@Lr3LZN736inZ=4~+_>yrc4O@tIm0tOt;raZ(A29-k*?P%l%VSqf_Fd2<0^MKSXeEjbv_Ve8`r1rgV5O0r209MR>16FBzE(0v-M&46+KINasufq;vS?@*9)F&(Az-ktcf4v9$Bve(dpe@S^BF|WS)80d3dS~)u+tAtQc}wv1ev@7J^_82J~rVQ#&)h=Y>J4$bvt`Twvp`P`yg!AAdXBKFc2NKY|+sg*;be)5+)o})iqFeBb{V>uC`Q|<yYaHWZUbMo&cIO!PZ-Z{eh&IACFE*$Z$m>cyx*IDrRG3y2MdPgS9>g1Bj9i7Fld=ku2+CvmE1oU5B-V>40P<L8fb3_T>x#)m$ibFE8yefnZDca}*dIvrd?Lf?c&$s<AIRF8w4<Zj<^_BP=S<JTNOMc*J=M13w~62oKI210wCCUS7c^M6iG2sUjsN`<EW3V6216A*^DW8i(GP(JcKIf7bs5kTk7;dD1^ZVn=>#QbOycFw!{HvCe{sCP{X`!O;)8<lectNCcP(ZNmqRdloobzL?}_2q>nf%@#jM4&Zx3n*|WC)w5}24DDVSAt{arvd~}AIHMs4%rf8<a+~x}BCWTN*-hS1#PJj4kr<8fkk_8QA2p|yrfcu@j&%)<-e3(*OsVE*t|5O;T3=XJnj~#5Zuw$W?0s=256aaQ?~+;1zRMh)cvw}k4d^}}`}GEdjCH$!27wtV`g0dbf8STmyw~<x8d8A*mue#**zn_?1nw4q?0#6HblgfdKz_q;-L1l1-~j8mh756p5;KUwGBy&6_gLqG0;2e1E31$f;nsel(J8NG`Z1Q0de?PWm&rPTY1rM-Y1_F)&bc><fw?A6cngINieCs&CGR@4&S)h$OR04j%EjXwDdus*G8)WGZBJXt%2D<XKU*IMr3NCMMB^<pVVqn8KTEEKZXzK*vSZXtkQW*#l@Fhgb689P6u&<>h3Uz0^?5sT?FVzd`4u~spr_vOvLX&k`lj8$SpkDLabLYr|7I~}KW1*3AU*?KVgCu~q-oEh#?G~u99$u%&u(6rc#YXTw#EB>tbJ0|XJ&Li`Umjt`0wK`?7bqd#6Z29mgB+GrEFnUqUmq-B&ml|c5%_th4KL}VcOrqDGc#A=j1M7*YM(?n6P~eFt3j;xiUs8_BuiS(JROsNmRXyDtqKKi=|v!X(mtShDAKc@^OrnDdI`Q8SD;hl&vIDAtb^c3_HPDx8tNle2y48u+hRW_v0J01r%uJdQ=JeK?OuNQ1<EWc9Z`rjGl^90_a#~E{n^*g+2fQP&gGzmMTtMk)JO!cAq?7N%pV~@GEvmouen_lYGu`TC_=_S>`xPo%`TqH48lu#m^yKRb=(Rnd}544;n2xz%o?sbQhJnr&iRa29a0BZ!|bV!IZng7w1`lgA(RYLssf4qkKZz6l`8w%%B#XYpxmL$z9(pYZ+hK@=b@vX{e34UehZvWD^2-m^42q(tC4rK9y{f22bK2b0JqToQ_<p9DsI3{op~7l(2@%f9|S^3^psmT?Zq9Q!_6K<VOJunZNq!=`;q;t@E@Z@<3b?#1kY`foICZ|HN;JgsG^D;h%I1L9%yOSbMOyxZaVHM8Q&cmx-9AX1ZKbx}SxR(ip{EYQvW%Wl{Ed6?pezo2F!z!^i=3;p$nGIRF!r#tx7c<|9<~N=6QE@va#pW|JTE9|#=0u;HHy-F==E>8OXTok*sZ-IAuegftZsB#j-=On5ZuV?p`~^dXV1$P1~0d<kLt0eU#CISPjm8SUH5uJa<&gyrbn5kP;S3Zs5Dnl((k<)aLEez2)gv&{gOwf_cz&Qw;)pn94Eq4Zx_QQ4HN7nDbTty4dvg9JaJobcQXIH)p?r`*j?96AF=iRd6OYN4~rNsW7-EM|u9N)nsEF$7EP4#jR?bU&UF4f6Szpj>u(uc?tTID`<w8teidBuF5x)g*1R1efCKF?NRpqDZx(#AKx}BE-WBx${pds+A!z$;=l)9X|J~Jy6h<LH~{as;?#36rPRXkX%}E$5$$~?CE>x61?y~Nr>3>*%WUGpeE1pP)}<Wz{AUw1HiU8a`WoZfZocx{v_+TXn|{|nw~E3g@tA9pm%t1Cs{5)x>^VL<-juCYn+o-C@h{yJ>O}VG7*4TcjiRQDFXE|l_`pkiawZxCQwurXhYY1iTepapA&QRR1J}g=vfAV_GP3lfGX*@8dnJ1WMTPWl-2w1y(#slXQ+3{*I)@|%5xfy0_!!RgldfzRy&b|Xc_EelsvDlC35Vn<zZwfA+Sehz%kg^MvSr{f|amGMp+~=&1B{0A$1=2ZfurfiRDAO(lX)^CON*`vCf%8v5=0GT=CYK4fzvwX4%B>N{{CIu&igh^x>(sWGy<5Sz*s7ao+)iVq6c-{sm0Rg8UR8=`||!2Q<`4>z4v+?+&~+r@4Pe6kGHhcn|kuQq5j&)BX^OuBirA&Q|f5I7_x^Wg}-0Q1P<gIBd5u$?-Kj$Z$G3hkG>dV?W%kq2|m$PONl+mcZE6-_5_|04n#gX#_Wb`=-Ih$06s9D;3hK43QC;si^P&uMMpzj<1vR{in|3-b&TOX1gK>)2j?6M(_}YB5ja32c2}aW0iRG9K{nRsYROJ+f%aa741MdHQ(p;n^4wLHZhRvUqnaEtt|$+2+XOJ4>EMd9lJ<DRcM%Ull`$;D*NgIx61G1yw*}Z;uuI1X6}BPSu00GTK2}4&I%Za$xc)yM;S=$=0}Q+JpK5=>QbXe9D-xZ0*`)O?VUBFQBF4Gi%$S3YhCW~VEpWgFnF#DyzENq4Lu;6h$-faN;9s{ml>wjDGG)vAHtm>V7IZY?`D~clvyTuO-7R&o#GAgLzbX^jYR{aGqlxs5xg`!!qsEfp|0Krn9X>3P=@D8%7Vc^0gT{UbyMeTqY>3B)5>&{F3Jgt1JbzXtybp_%A6(-iL+n+E@7udsU1NdTZ^S8Z4)i<gb@|UG7_kT^%1!{w8<(j^fdAqfEPEVx^Zpi&mB6->TJvw`^dQ^o>^S#%I81b!FFjx7B3&ak-eC^)Xp@KoN}XqHWG@)-p^B7d00+e<JtdGNfipg5A2e>%>3`4RDSjW<EK%~!4p!Kh`G{LOkHXf`q#+mdw<q`y*Lh6oL*TjFj`GUXJcpQcLHo4I*goG6<w_$z4~jDqw91`BWVZA>LxV0#6b^d-m6HR8CWO61o{%;*otR1sE2=-QQz1~dS2;_|G>F@F4g+^*{kVj=JnMW!rO>)8Rj;GNCss?Kt|lKttpB=A2U!MT2wVNQ=1q7LZI_FRp)ePo|FC~_4}?){aX@RRc?wBp(I9SVdf8k?H|LkHeCcmi|C-943UW$jre`gD(Ym=R`8_l6Inu$C&_82f#Em@P}X>&Cy-cd%s>*msu7Bmh~wg2=}L>Dl(l5JY^A(4aRbu#hzcw4gtVVkO!A5?{PeV6hw(}C2dKlUxMZp8q!29qW#*%{*lc2if;c3CL{OOCa!p9`J(2&PQk9v|gJk9btz&u#n##@<M#uJ{-6p%k^tGT)b-Ix`ymdgz*$V`=+W<y_&RrZIIg~svWw*^gnf}%N?soa5Je!0n&!gZDs!<-5P3K6Kl~ehTwqzd!j8DQs=od(DI>*AU5E0o2F>`y7M4p)VH&CYnlBzy^+KDtU-s|Q<+Bj;h7a5_JXR0f?d%4UL?#rh<z?y~Eew2&Eq%e{dW;}>6?7>a(5k;^FSF=t`o|X-b%!t;kOh=STmBsThAo~hc;f(pP9hCfZafkz`2foZ!M>8dq7t!2*5ofkNvW+%X>?eHy)g-Mlp{08_6yTkM9w`=AHu{4q^Ed7I%zkiO!4%trV{*~umsvdSpJamTNtWj=?mYN0NgMcSrV~qu$IG80*wzhREG%hD2wOm(TP8D+;?>z}w*u|p%##$LMamcudI%{Vg1GLeJ(x+>V?B{JgZL=)L0_qV{vbhD%$mWOK<CIykdzWl7HorXZJ;`5(3x!cM#8;fFUJ+}2kPQxTR|q+Q`;443RMld``nAHwjL#@k*w<ZB>xVM=WzBpDACgLVHBhq9pRe`u$_B8w7ZE0FDQpRAzHq=>XojM?G^>5I~AX!HC!!O>GzA!S-%mERQ#Yd4%_)qRk;X6TE~gkUPjFkxLw;65|6WO|91h(1@bJLX+26b%>)%4pLY->EZLYA-##(n<geF0U_J4y7HhRbBZ$6oyNm=_13iZtV1mpMs93sE6VN;t2#74aFAWdwhzLQz)=U8ebybGQ4+w2jemzxKhHPO;91ce-KfemPzeUqVrW}Kg>?JrmgWUXYiB1}jy3?7D5?@ve^zkojN!k8j2qZTC0u=40g`fnZy||t26!dEPrq(X68PwG4#j@P73!|&Po{I);jJF;X1gV)i8strc-C&9~XNBboggyZ%-A`=pD>M3w0P#snf>f-?dkLfx2S66mkSrlYV0FFpKdT$Pk2v-u&!TzR_B-&50)Br=qt(iqpU+NFhL*%xse%>?5ZqZcxY|TB@i|!fd6WEiTS*g>xX7}232$-@gw56<bQHs3BV-nwJcO-Gg6^tAi(-f%t~dCLD6rzm^7VM#Jlk1nlgu}q-@^5yDqz~uU7v3<lt8J@c{)bcDkj~dSKN+>?NBnXh#7F#y?`C<ll<E?kk`@aQXl3z@9Yn6-6SIZ;qt#d-P+6=76hw&^I#;a;Q*b;g#^kM)1=FW9c!C};nQ%qSWS|s(C%e%apZQPtW|V)y0wc-D-2KjEumocFA{I0V&Z>woH1W>2qf3<RL|PLz>ytn3_bgKg%_6ob;8qOVRpqqk#h`r|6qXV{fC*sC~%RjW1<YC^@k>l2{C|F1^5|&{VZ>W+Ts(%(*42F=Qp&F#5g1qKbm)qd7k!E=lW&^V}iSu-lX}LL@06^QPg#_El24xP19DTNr%cxs38CJJQ~m#G!-)e5N_q@WwI;#yoH&%M<Zd?QD}fegDk~_zF}nK!PQiaWdnv6^BiIXvTp>gjw-Fp&tq{Q;KH>)c^c^?1dX_ZVXV(0=1y66UUk^xD*A^DO|w2bAaF8V-!YFjKp7{{Y_kN)P~fpG3RD{wu`G<%t2%9j1lb17T83><oehG+bt5nbiYZe27B~xi2~QP85gvR1Cf@t1ooEAIIDWUpyqsv1NR(#zPj-s^c(A9G_-$O2{?q|&`U6#*!~hOOr%Sp~Et-y`rKGW;lFP%VjuzCMlRlY$XL^Ha(i?O9x^GKsaVy$?iC~qi?Cb=Cw_+8lKWlJ*HycuagL{b<Z?NLHSk%bzrDI#5bipAK^616!D`0!MG9PN)G#K!S4t4P6@yf4ry1@X=B-gUvT}6(-9+NJY&Z{`8J0v~-@ezoCkezwDfUm4XyB&VYU2q_fJGx5N<(MV(aa#yR$mM-%ertV_d1^~0t<yMU8-T*gRxFex75+rpH`OEJi&fj?EH%x#dNyn^SV)5^or*X--?f_i?)W+NcYsdwY%E+^6^fMTyVOBW5Uw#6RgCu4Bi!ErTWeh<grbcDYCMVbKyoDKRMg$=4pXGjlvKW))uqe#(0cV(9am1sq|UoDs;@nM1@3~ghKCg0Z{_oD?yPD=^o}{&G}!14cIrUNTHZ>L?3{F%I_M8<;>LZCeU78&>IA}J!Zqxwg{(P~Fq{GR(=6$Vf69s)JbGDm3_aQeq4?x_-1L=19b(y`LS+#)Br`XfVcXqNoJsV1lwq@yaQ1d;Uddk9CX%^VE^-dL3t33VoKDLn+gB|A0Zl46f|p4QcgUB_g?uya!<$i7nViJ>hw?8bwiv}L<=l8Ca1}ynk}&vc&YDHu7et>~3ThPm$p=-`wwfO*VspM@B4Egw{BdMXKDtsD><Zm@y`xzV%Y`Ok*^r#gXL5ySlD*|WAK@gWd{FhPPVQjlA%QacvKvxeu}RmeTSO{w)m-?QWDijJiHRhCkvT3)C=dzfkLl(gz6efX>+6Bg91iRnGBmY#p8;_Ov7DXlee{p_SM<VhL1MD90dfFEUaz54XP7SRwo*1Z<OEL$Ps;GV^B7^OFF|+TrulH-UshbOu#HhQ%eQU)c9zpB9$8}PA>@|GR{jzJ_NL%%w{AX2g+|_c0p2ALfqFyfhQx&_^gyxL`;;bR;jx*4^FGDSyj@T4&A{8c;Z40?G~9u<PNq5y%Rqz9B5xDGZbfQA++-oCXFEDP{wvOvKeV51u1=+dF0ru1aB<3}l$#@p7oNblTAxuy>{DZxmd*KvoL}Y%2=vA;nY&^ZKJ*cY`89V#R<MgNY)37dXc+7Xkr1$)9Bd;-fbZ90jbGY>UnXWR3M!lbnRr#4?UtO9C_X~%1}0S1Toix<Wo%rn;Fvgk>DNh_4lDAkfkqmhwGb$3L9TPSwjc*|$}cmMt(qRmF#NKFXS%gLjV|<tv7CPj&GFGFEYwn(vqWDEJDo-nyVcjR8h#`Xs8lHxezxG`&6{ZvAK2q%_(+f_38)q`qvVqrn~xHE%_#GlncH`lL%Y&U^3@9v0<$!66<ot86hNPA(Kdr90=r-xY3momlEy=#*~ZP$GQ5qV!hI&+!v~u5BY|R!P#w*Y^8)p^h{i=cL>S6BK3BA?RPsjKxHTB{G08VW^w6o9TJ`KxuwU5n*JSMkh72+O02mJ+)udEFECOS>VoSjWHn#dA*WBtl><+&Qt^;F1R4u;tcQ%~$VOaV?@;B}I?oF&j+xrBs!tD4h&MTY_?!d_qdeON;h;}(8ivqJ0(9@kt+|pb!v>;@&0b88qw)5PKX*Zs`ugc5jprZ>63%>qhjnbvEuKUH8z|rN^z$adkNHlP4bP7Kv_jMBop{1Fk$2G1%=1ufW`Si*+vIl|v?*iKP?VsE@ctKcW=9|EhCt|bVlqr{+XhGwg;E8_Xf<jB}+eZ2CWAzGf%Gjs?(x}>v-z6;o#gLhUad~6qR!qQO%o9dX4UN_}jH2eAp+WDkt6BNY<)nWf{s+u^^(A0enpY7*d)@e-S#wyf0``&~meb+~h0YU5woDSD_}Ba-D&FS2hBISubdj7=B#-OwCYY>fuaFHXkMtb;|5GRsipWjGbd{NtYrr>A-i<_ZcNJQ~(~|(-81G}k`ahJR%rj1Cg1PIo#QI!oXFLutzG*)?kI_+f*5?9Q{VgZwIl-)b%g6dLx|Lw;-|~JK`E#rtRc(`GM$lrdrZlfz(Hf!SN&8`u+e8E0e|!;>Alwucp!I2C`-oh7+1Bu|;>1H~m#YuTY4DMpaU`<1Bem>;Dv`|@;%;q9IRAL{;!dUl6O=e|U)5Sju){^ap5QHWD^e{S1m}$NjfM0k|37UV68TxKF}!}Il8AXTIpHGj^X{B46G#Q?RwvzH+E$gIDGarDQrs%zjl%9`pKY(r5)Lw)uW+-QL{2Z#Hs$<mYmQJ=KEgI=g2!|AvB5s}?aBg!KZqoT&&v7IQXC|sYaT-S(Ps<L<9Dtf%QTgwry5rAD|(JL?+}dGLN4&&LpvKYTSk(RY+P8lJ8m@_raM3NOEgtePD9#1W$h@PA2hcvaNLRmjjow&PgVBrd2j6L1tBH5eO&tR7@j_3(0N~tmF-EJeyX4muUz9Rl+f}BQl#K4y9+vdGr<qjfuUfyG$R)hfK%7W(ECA<4-3y3Uqd^9VT?+jInkPY6*oiOSUda9M_Z<mQvJD-GaBK^_xm>*nKo8lQ4EP@Ha$@Z-d)K9GEmajNytLf$x@!$!wN?mkU|`XksNtqQ)fAwC^>F9v7z`s7Oonp#M_%z+Z6z9K`5jou%IJ^j@3;im#9%ENG2+h!x7!j;vbIS?8$YjKXu*8G17g3Q|BWF2y4>E4mX+oq(TIgz;vn}AGKlF{B6|;y2fbyv{tE5g4uiZg(1ghZ+YL4jB52Yknw$qHih##>CuKmD%w0@pv_U{^OL!dZZ~g)%Y5)Qfc0PNrq;F~IB7ig=m}L+LJCEzB}pffo4{AN{3~!RiU&*_TY&n`dI1H26GSzlw!iiC9(?xMru+qW$E*x*=<~51l7@@6miJ@lOvcvD6LY9#La+JQ&O93$`HVY6vk}CPYI4cwLu}1wIRXr)uOkH4I$ay`5nw!*DG7bdwgadz#T4jrkNfI#Y-8V$cHwY<QJ5eDVIhjbbj`_sT%ZY2n9Pezxi~LO17f_qFp*1$n9fS27a$8Nzy*Y`cP)f-Z!%8%3lpnSNHd;V7E$s;D~|$lCCQ<n3ivxIB<3TlO2RDNXbM!&3y=9fZ>W0Zt<l&dr;-IvRnUs87(73(*^j=yPj)`z(0fa|-X#|y%w8rX<4hwl{6s$NJKW`^Lqb_sp+I97+mQw2DJxVKvSM8s$PzWXAN|ARJKK0(;T-jPB~+FD0-7)c=~O}Wty!?HZ%|tqtyp_3#i-5Bo$HbEIC1GXI_TKX^ib*;uVm(nf%+tq@fsbzKxswwk=0?Y?zIDhXNc*38=Pr8bCdupG;=tU>D8bnXOaZyw?xMCXqapg<e|{Cg3$_79c9Iuna^s1HOdHbGD=Ae6=!oXQ<0Ab_Mf=!>}&4BLAz8yuhrrvHDLvS*^_O!WpA)Zgu!JnrV<|>wlMB)SIuRE5u?#3(nhs18NQt_4y%(pzZ+JYc*(6)RcA9#5v#MYX^5i$Ki)_2_8KO-4u)~Kk>onW!){&YZ=KM~-IEfTksE0Rt0jLbys%Hi*oXD*IgOz*!5d-UstM6G#|sqs=aFre>xlfEs}vySC}5&MMDunOQ3)HhCB}v_r6;P#Tm6{S0?Qv>X;SgisL0%v1Cu5~D2v7WUXX0#Pd46J6?R|fu#*TMiOSpqT$QmA+8Oq{oSAx-eV2<C@7ZDhV9Pw;RKlf+EX-y~mWQ&FQH_-<evj+<G_mg56w(~8dNO$XM6URx!d3-LupzGLCXIcrvG`!aSz!-FA$OTShl~NMIw9|XgdO8Cs13)%&aze3XaTfr4Hz##D$a(3h7SN~hQ<+9mPeF5Eqn-#5Sv8*+!-cp3sJ1<g?P$IP|WD+qT`MNlF>|#-53^Ry1~K`;jDYreddAVNVSYO;hlVmK@!^~x^W>7+UG(+^7~J)1!_99Z)r#SVB@M>y@*m3^4!m|lbBVMM*GAzC|l{^<|qL3rowKzHm4xP@k3VKc=+K&WXlDm99V-(17E#lD>j%g#=<=)cOR!n3=nE#Ump^?)0Xn&!b)dZPHF_}cYs&7J8gQaUxmVl0%+Yx@I6{f;uzykYKPhG{ite5x3;!~ek#u)s=z}BM-9|u6*XCsg=Gv{lI>^w1ceQCIv|!cn^xOFo>3SmLsE0S6?+(r0s_oENXza63C0nYkQ(8%PieWL9`Ea|VbgVXGp57DWCGkOaDPLUnt@60%)^;?1aJ_$MRX7ql@6g5jjXOO*j-*E&BGgPI@6(x#HIf1xYX$!@p3_f?n(0;v9)|P@m2k3A=wG38Fef4;B8e0@h}n9n6Z$EYSB$qL{y3E2$RZJ8V$djA(0CLv3z5N5fD|f1<;5pesnOR>RDVwu<%fY8I($5#8pj1l@cSW<6<slJzJE!x405_mKXncGOE~=*f{j+nLqtS_3TMeZBAZPSBqMzH5Jsdni{(pf!D5$rfXbhPp=G0^^1W_-|U)H5vgNF>i4>%!Vk6ts$DHloB(o1pAxUVsfrSvv_a|*5}*VwpK*9B68!c&UmxwO7_TSqQi_w6zpW_NT~QSYL)loBp`_)Z{URA|nxMz&P%ac<nFXLNz`Vc#?wQP%RG2J|CUM54rd;TvG)Q+Y@Yf&+bFC38?dpc6e9HuU9lL!jg4Kw;mE~Mr8O_yIq+x<dc}sSP3rS|RIFlvKT;b<r)2axm$9`s^IVFisvTAcNf($XPFOvYUT^>fqEdz?e2W$(8S<dkan+JjL51L=RM#3LGyR8nMz(sHjC&0ks*O@?Y1iu|kYE)7KFmmQYU3Tb(JXuS(LQ1Q5U8yiK(pcgzTJH!Ak3Dxs@ERmVkmKYRJWo3Ka~u|qr&@je#ih{F3#hj`VB<=~^MGTTxh;%;U}@tZ_l^u5n3LzO1VpLSzW-isfw4eIPphd{6x7F^6UY%`0n$={jH-{C(mX0gVoGh4Eho9(A3KVarhutBDyQo7+|PaTrRxK1Ssmcw4fGfE^>#pb=Me_pto`%RiG(<|6HzpoB(*R>)%j$*;ptmC@~r~pM*C^ESEMP=0FUlelA#d>fe{vH?SGXel69)!46s7Z`CSI7b^=5-Q)66N_Yn`Ks63Lu?gyW^fV-1x*Qb(k^6v=uU`Y!XBMCcZL`f=t<XyS>GaTlySt8CS+r3ZzK<zeYh0fF=HRzSm44d?nb8yBuBJ{b3fbg_AV@Sgi+Y)Do?_eT}6=h-cR>DetD^hzR{={8`qhp8hI;5xqeC211whfvpqMN*xHzFG8JUb(cPeGtoUaxpxeo9a4*>j{20p<S?sx1U>FB2(=lIh2W!Ky{6tX>kS5f=Jz>HE<pg8RGCL0`MkYc+lm0byCNAH{j_a3_)M|03czP@GtMT8oC3+_PKOLtnlJjzx0s%JVp;`7rz?-NC9!rWDUom_3RrI~st1ga1g~ve})jMrdEC7r>d;2nH<mAOtJL?TRM>88>Xe2G3m{b0#tn*JoPV^HPCxHeG<7(%^u?TADm&F&0pgvCxy!45V^T3=|>*DZ6EoO?gSoBUTKA=`P>-MK_6X(^-)hY1V|X5k<W&q?8&e;)>zXgRZnH692yOM6$%>Xvr3<hUK)319cBV1S~>*rp5c@jR6_uqQ_tYh`izqdyp>SRp}J|`{0T7<4zobi{9w3w^^nXtu8+3w&{GZaMIN_+jVzr-h@WN2Bv^&je!J8>;~wZ%>QOJYh$X2Um4WZu+Zj2lPn?@G^oR9dCckAj8p4%5!=^B-w2`!J?bHDMbUC?2vWb~xG7Qhu2$qs&=KRj*`2UYt{&4AW{{NBpN#5}^ofwDmO2SHwvF*C!M*iCFoBC05cBKf6#z6Yfjab^5mA2Z_O?*$)nDqK2VIH;@d?gw*|n3A4n{bP;?3|7nN)v^A8o!e`tOb9bsEvv^nB%30~$n3FVKK*qnwdN8-jFuD(*-OeFpESG!B{@;qdfQ6oQYPl&%n>c>a2cAtL0nZ4B9UKy)f-AeE!t9-I;F62k<+lyY}9$#I#hZM8ikkYPp^f9j?itE@BkFmSmQXL2bysa64-GmVbQ0DojY`7!E37*G0fUUb7d^ocY;QaQ!8T9+b*HELz^6ON*}XbcaMxl(2z8a*JyFu7}{qHY&<B*)B+tr`?W-s+3vpZnQ+WMH}b`Z*_<DJZI)h?T`Xig%lA@!<hP4+q6wK=xhV<X^awZMBDQXIOxlLBfI2_7n~6xh;(R6+~d-tX1$N2aa~b#KrhiccWmUv2FNyV35^I*&|#{2w(N-gA;4@>|ePD?<swfdjWhmsRRHTG1)h!9$M<`FL%)EEnR(o#!)y;A}AR225!Zpmy27LbQjL>WD*nP@=Dt-o_!+f14I!1x&#tRa;fdq%HxZXL$!<Mlbc_-_QGSG*G`S{|C=I~yb5PrzzL69GX)ReZ9<C7CyahTh53;G*}PXHFeB31WS>8RA}q;;C0-6OV&ONf?iwH?ZP7t8Bj3cFmi`d4^I#yOD~~6B_bhB2cdg|V^&<q^r4SrgX0M7*KV)3S<-Hv2wIT`xQAc2yI_To0&UxHGO^wkad26=Dus#^OqTdCP)zz#^gn7|q3}tb#wGz5CU4R_Z0%zcSs_Tz|b(-EQ>KNe^zGa42w>++|D_)^N)|fyHj{1U{b&v|o`KpYCkwnXo0W;V>X7Q%X17=bMthDgP2CC2Lc{t1)39OY+99db0y56EE&FYJfm^$C--MgoYT2Zr%Ko_BJUh0v?D%1jqbh#k`OL(P$4%R)I9Bp#xb*CUqo{>dX;&*Cs-JMBImBKEsQ2`{+I1y!3;A{ibw#;@MW7QGqhHtss8mgd3MUgI{hOY_vITQKq5)SVmzW^TfEU4_MzW%6h=u!Xp=}xQD`gA1D8}17HjdpG7UNLKABW!>-*%>%|WS3+KVWG%JmkGc4$ltfNTqd4&MvaV%#*)~v=MzQ=Y>%?N;}#0|PbAqIbjFW?<fE@4cFDaqOFbSwU883u4$D0x8?{M#dhl9Kb}V5{x^vz|YX&kpz4e;8Klj07+kz|VFn(x3#l3a>)}LkhdMu}oZ^C}~oGHa(VZt}miN_C$Y~ar^g+@iXA2;Cf;0pLS4?)}(j9F()oxh4at9ij7H2-XQBcH1uS+7k}*Z*rVqwd<d6^2$~^&OhjWfFu@+)v~#a<&e<0Z7vfI%zYzETo3XiY@Y_qTu2vWOX!qktzn&x_W#h0!V}rIHwj`-PMcSEruE?BH7qeLEPJu#|lc;lEQBLM;8@+W{RBphw`8xUT6&Ct|c&Nw1i0tNqIwSBwY2cCvPGBj@5C?Q`Pmj3X??~COljl&aTK@FbMbHGsH_u%<~)lu!Y6rBRPK}&_F6m#zq=9Mb>zPg4J5JuH)j~l!!r)xyt_xEq_7lk?45>IJ)#2*=OxopoacW*a=X>8)H2u9di5{7uoH^8l1~VYY19W!5%qgSytSgfQnK{m%)laLb8R^@wXeeJ-|2?O=Bjgd;3x`fiE?18)+&rs<8(CwcPlczMQ$vgc|wsnfNs(Z^M*nb{&!?S%S6F?AplX(S||la>lQR)EOM$leLeh1ZSmXQIbO)D68-Ynor4>QVZ7-6+(aJXSJ}YhLYxzH26VhSb>2ppuKxVvZ{<UGp}=b#dq#!=qAkMUOcQjgaTx_dRayz`U22xl|a=L2T+gKSZQYFD29)*YiHuFSVkkb=gA4USh}8Wq3(z@hz^Z`u;$$b<6#PiI#p8ka_!KiALEvK{k#n@WKUn#^}bAeRHDY2EthI)b$9@!Dk*-w0eK@cFjKqI%O~`N;bOhyJEYn7ue4Kh!+)d5hYz+Z>->wEV_YqpSy)Pwq)wEe!=4c|srSI*w{TdO3Q@btJ)`p0)E463tN@{3sAcNDQ~-fwU#MYAwtQT48h54p7HbwVZ_@Di=%B=$=qL#3gXhp;DtAr}-f5G0^vRp&`y}lSM5%asl*Xv&J&Wj`4<Uy4Mk>r#ORnuC5yxU3cU3r_O;>EcrbUX)l7v)*Bm(hCW=)s7V-T_SxiWyh2>~a&wO=!X`p;7@2pP-r%;uyW)n4JL&QH8Sc<TWf3=*$Q=y1x}OEp}VH#!Xou-a|%W^R_8Xtn1u1s2a4m9{`MF+oHPaA3J)xRCn?h2+I0xv0b`e&$fVL5Xy*Uv~iPbWku*060$nFouG01SPf2umhZRjqztAf8%D#+q^&X2m06;xaGR2WnU_1(VH?XcO=l*+1sIhT?=p(9}62$;AyAiF_WS^rgzA1*=b~etYxxg+0^{}u1pfvDHkFu^4d%w(LseHr>0NUX>*dONdxN%$^8#6m}>d3UFX2|B`c^XNWr*ye02XtKwbyfmcoeE%FQ3N;|bCayfelOQ4bRKk%HBR<u-EoiuF(+<3t@|Lc(&h#E2_SW<|i(QZgi5dPNBGE~-jlUp7m}CI}Pn`S3_F#+j1G`<wswtqHMzETzyy_AUnT^W-xvl+8o%zj3x!NE8by1pB83^vLnRce1d6z|jT#u^M7ZawfTMa@epWYYUJ^E91?+7k1+W{;Q7h!Bex5)Ca)}`0h5Nlf+43HQ&T1f|tIqHP3ggVQSY=bBT{wNSTI^J+`Kq5j;y}4Wx8Ps1sPV^XE{7+9v+ODklj}xU`aE?m2eBeB%*2PV}dElY9!a@Im%*d#fpIY2uv}{fMc3CkCuPTg=_7-Vn2CTiU!Kmq6$*G^8<DIxG!~+$yM~^+uZo_XGZwau{@SVQ8Jv#JnQ?&|j(Jo9I1{>X*pm!3H$lvj}}0?ICCmvjC)74;=0%2imT$C;8*zT_PP69$^RJGh&S=E%*4y`fUHRw%XAVsy)&I`@si6OaY3h5a$6y;kSCdtU2T@V7maz<($V@{6Nf+_t=dzY!kRQLlVQdBUawDObWI)a||)<pU_mqD)EPG*9>P431gGZ7$qP-z~MHngngn7xE18PBFV{TTOExm!?bdq`c4!UFz%&Xh8&W71@@`@Q3!G!$<&7D=0!@~Swr<P_E-EXJc0ug2e>^fDT&q~u&(6agVY=kBh4>&f`}8)Y0M^tMYgG(<h_XunSO9xNo~V39miujnygjCgW;ce6b!5%Eil_cuYD4Xss`RbF>b&}L<T?D+Y+DS71KVoRLL<>wD+;giojk0qA5=~3Lcg*O;636Mc>b~hc{@~AEy1HiWt&*=_Ie;=0`qvV*$DfImyIy)2QP(<v1O==+3*Jc76$OrD5H!85o;&3NruIJNNT^u#sF&umzRhhmj1P9#ph)_CK_v{OY`AT`9JJ^NAeB-JTg>(qhy7mEP7zer>b`q>PTC6=+Ezm_R>6a`DmtWP!(${yLya6DB54cwMX>s2&SK7Fu-Tqn5sVsOX`PN#JgMupL}@6`1y~d1qJk;@fxI8v{(ju|a+BVi^vbw>FDX-didOfeQRxyk(lZv495l=585&sj>0V!(ByvyYOo*jWU){XIm|<cNZtua0v&Maq8Jn&;@|<fs$F8xa-f##u7cTev1!~J>a8C!R%^bZ5g_@rxRcKYGZ!lc$a=o;fPQjoE5X^--rM=Ji5oHEP?obeFf2sAdz`S{(3Q}OTG&klWmh|zTi0{QoSZx4<wvZbM4PjtMb&cLq?q0$nLLgMCW?Ai~;@j^o)IS;kaWAwr<C3kA((`SDc{Iy^gX0Q44uDp6QZ-rPX1-Y_cYvgH9tvvKK*3+A_k^(`MtNHI8gghrHS4HIP2nS#j+j2FczR9rpzV8%;_NcYA53<T4#&0mot!-<;0)a23~~K0YU*pEIYR#{oI&a}QALle62%Ff|;<XKwj=Tem{ZXJ9}ewb&P1Y#1hS6<gU#{SH@{KCe3HJ;z|D*gCDh6Dx;!QRYx%qrbljOds~zna}h3v0)LeCmZeE5XePhwo+lR=gGPdO+^`^sWwmb?VDQUv0zGOrbS@V5=t&=qM9OEJEd>F9(9h(j8Nil<N)dxRFIaXMIbtl`(Dxq35HlwDChD9STNUa2882=nwVaK@G6JstvK|vOIpcUXDSYObfY_7CmUc11JU2gap$X0Q6H0o%?y}1=%57Cy9CCM!7nVApg3Jv@76~qcCK<l$bMMI4&6i$Yi%~gFpF<B0gC?`b{BDoc6%LzvOQ-tKp5*8*;T?L4=ZQ4Z0T@wpqjil`pX4W9H|4>;$E~Oy|Q11=Oi@?9}~rR(tDwclWYN`SzFT<lrb4e96H4_PP^71LB+G9*IJK~Jc6ejOX3?JCMHoWj!J`=j#1NO^QqmIF)SDo%Dha~#D#3Dbtci?foQ3u53dDlE@@Rt)9jlKXAz24ME;)Yn2(}xZr>6TM=1HrRA-R%b_;G5Yaw9eD$V0-xN=^l)m&KooEM}2$z4xpxZi~BQ5Fq@A0>DaUBv*+fD@?i$T$~uXPd8#t03wBljf=1_(|2P%nFsF%G?_*H>>IzYRPN{70o@54-nGtl*5&~fhKr^I|v8m7M6_>u8-P0joF=`6O@bd$ahUqFOfmNAH>y$QZAE7>sHJq)I&Fv%P-_eEx<wc_Sf^$mWsZTHj)W;$DuynBx`glMJJs+hSBBfecdV8P^ulIbl-W%vl)jKd!^mc0C2?Zw&bR}g#TQQAe7kNi+up7yLRF!U{biI09sUyrJS1HGNwpVt3JoEsr--y3*p~7_vD&^OYAzx_czRdKly`d=fe!fCx9DI=T6u_0@XkyLFyu7U>T?k{icdk)5M0$=rG7&3{XG|eZ`M|@KKDkq^P3AqItU`fs~;xVr<X2ai3-AZ1$cHIj<+pYj->WnA<qfJ>pfn&=*Smua!$Z66Pe^v)@&hZ_YzoP9@e{UNO7Uho28zMp;NUWsJyMDu<1!J4^P}mH-vfwrjbDh9FPEB_3(6tBT7e9BG~}=f`FJx)pYN^=TY)wUiGhIf7P(>aL4@our?_JtwZp%ro0qV!z<vgF}JT0XucjWB9Q<#+NZ7o^G6Kvp#;ls<ivR^sL6JK=FkQ_yK(_5#pq*j$C`QK{pqNy0mVDF7X`%I66pNXWfeMtR3stD~Z^+gd1f?NP?1=b8EhO?glO&cqjd|X(@t?j}~1T`>>p=DuWdwLAc!o-{pK53+njg*T;l@+JZi~8!RHL+C!hi*|h1zkSHb9T2-jr#B=0@pw@}^EBlwL;KY4tP2<-SiH~jp(fMKT%IGYM=Y#3H2+j)&3AnXn`^8AMeT70glMDmHVM%uR>z)C*18hcrmslxuIc%p%6=-~jBQYsvd!b=von~UcVV|$i=<nl5`A{%po6G?e_=<Gt#xR;=zUd7inBr*F<`jYuGRtT6IFmTO^0Um_PYI(%>J(5Rv0_!&hL8;=9L`p>+Hm{>h3W{%KJ8W}YCUs^?J=oY9O@MbO76%+xKe=yuC1tF9z13_J<BGSwZt26r(&9I8*T-@Y6EC#9QyU&2BI}#4hk0TfO^5heY?wpGxm5V0ga%*0<NFOUIMQ5UMmqsnlPmWfEDX&^oKhw-D#M?WJkDPB5s;$)xQAdPiM86>^`&bbq9=Vb81p0V+fcw(K4gHaG8GL>flj^{<7inj#O<E!(X{}h7(n44;Wxw&It30f)rt*Q3hpxRH+mxwxo|gr5?uq^NXO>GWbCpWyHv;qO5*PYm_^NXdF;_G$xpey`jL_Yd3jdIS34q**k&K&PKX}WezN{US9Po=e?y4<XpPKq3nw9O{H&5Il2s=B{?PZ<713D>pBTc0WD$}1LC|nsc=}-(X<%h5_SS+y;YiWTRpG{PFXTwLt82(auYEiX$)-&Sljq;Nx<JXE!3@WAI9H9@%*@kjjP5)TH%<&RCF1bla?kD9?JhwU4~TNcRMjSesOEWD*R_K9UF>O%^y`fVOBcE?@3i9ibQz9gF>p{yso74@DfBv=8qvU*wJ<*i5Em`=CmF~SGSuTy>%F*0^=EYTeivqm}nhHZzXE?C@w0)J{#dJgw=l$nTRK&JUZG)PswD%pL&W@bv;Z(QUF*T4zTV(8yZ<fvfOsFI=uA5CNMw=H?aGf2b7!Qp=iMi8N^Z2Q5LKo2l<pDl<y-JUEq6p7&Nxn5Iotgj-rnZ??vU$E(k(+SM6~}F<eJaocWcSbBIiRz&%l0CowEiY_o6$blf%&@sHhFLV~X%8pf-NbAnJJPOoM)2(|M%!m#T6KDnP*?+~xI7RF=#<@E!zc7&?dOY5C;0)$Sut_Qrw3H!A`dXCt!p_B8<N-v7?qXa7Vc=J>l3t1y#{c5ORVLjcsC4d9eiYyHX`Zc8O7s})<_d8=zd^g-Ft@<E*FV%U%$jFBP->uytmmQ7|TdJsM-0uDD<LSkwAo~;vg6y(=!Vc3|PZ<nDDErO@x?$TQ!#T1?LYE+*7`RtB>f?k|w>?-vcrA|Xk0Mie=Yeu_8;z>;HR8>B4Fu(b5JZ10L&u`*>KNJMT>Y9AK)#@|R1J;?Dt-++8rm#KsnG2*i9YA5!zfLYMX?lGU0XzfhP|?F32Ou$2nySTJ<wi*H3zS6O_KP^w`brWk=84+jKsnd8%+FCFh4|a?kpE8?+#Nvg57*9(EQRPQVgsy?FIVLl&%_M1ej8VgmH0JE(8x8nXCB%^*+a$Y+T#gE8tr3+j&}XTleY);}55DjO|*Yy&c{?zp<(e6mJa=JhfIS2HS&8!TM`6-@sDm6D}`lvlq+?NS37pFVG=zGAh>_{y4y!U)s+)L&c;9>&`G&3j{wUM+@Mcb%#VN$9bP-d;zM~9r^rnRKDKnYXW;RxFElhZg!&l5>Nh{h~!6tg~K3%0K3Pzki-K<44gTe85>=Tc=KW+1b4%IjSl}6$4l`cz)DdAeGFE&BY4<s@mWNC>JpgHT2voGEQ1L<+Oc9DYeYXan*ig9%2A@$ws!rX?4p73_0Rn068e!C1{1}Jo1zQc31jPwRn=Qx(_p0){qP`6m6_O)hAh!%B&ofcG0TeWE!29;%<e~fi+<{ixM;sX`1vtMQ-<P?PvaJu$7;F1F&hBTXXUMQS2)!l*w=IVoa(P%c{ozk=QhgnsG0Pk@1n_RrI9pp?_4PR-<}8mv0!pll+i`DL81xSwj3*0hOuj9*^>)aBH-yJH!jKUCc{P;e3O`#t>Y<RlJQtAV!~o;mpHhiHwK>Diun1s@9M|p7(mx$Y}EI`lp3@IwVMc547&uXq)}*1G{GBCh-lzSpYj!;ZHDhOKeZ*i^s4$>A}m-g7M;&L9L39X7c|Od_IQ%8fnz&k{u>KO*3Gr|E$U1{x7b4}0n{BcjjYafwo?Y^dHk@<z7iF2wWVtY)pu^g(luB(5P&ikTf?N8tU``M9iW3u<U3(gPu%)0*Ct<GJ&`{n+_ao7J7jhQ{4t`z>PNHI6F$B-7^k4tD=j5Db%(RlPR$XpwC`|4WXR4Z8r~;dZ$iX9p61j?s{FJxIsn77Fc%K7mV0i9km66y)nQ{}$QSHP%?^ic%zs%KBc%FKLp<d0nkXIcMA^1!V7vo}N<u@>a<SQk7$HU<k!d`*$LOad(Nh9Inss7ieA0id{>=a$1W?t&j0RPc9-L`qc8UN3(<`#WwsCTT3BR3UfjgqQLOa~4bHu{}3edPyhscJNQgiqrU)(lz5&(OG6!`kwITW3lsgRT@#3Zlk)QFv9(K3*`lu4vsJDdMM`Bbb-LE|R;Ni$M8H1p2rD{6Ns?nDR8f6~E*TaCmqYZt1eFfU{J_N2h4{ARfhpy<qi7C8iGIwM|$ah%-f@J~Y%?vlo`hu}*tl`FnNj2g{@)-Ez!z@*Gn=$O@NMHf`b_O)QSJL^9R-|3I6PHxR{Fe7NH#ygEImU$J;H8xiCQhpH6ZEsU|Xf$?;6;sqelhb3I=8G?VPl6+;PLH6vpe9APO*bgGe+XX2SmH5<3JTT?g;_3WJJvW2Vmb*^`h4l!t#UN|m{QS16AIkmE=HKZf8LVjO`qxZrKsO3cC;cu9Pbk){8FrVMVK~Rr|tUpJ#nU)M;f<;!8&N(RQE#81u3vHaMwcF8)w-vO^g@w!$WD|ji)e{;78jRxJxgF2;l6Yg0PjN+ow0aQpZ%7>V8+PyX-|O&I%c1`j22_#xtPVo6*{QpNIs@6grNeo^w3$J4<u>I_CX=tjK{KSC}Uks;SPuNc^p_k!GMZcbPm?ghya=K%}F6lBQ`|3;dqLX;5YNXhmc(i&4wctlcm>toGZ_76nA`J7)_-U@v(l7b7LYqr3xKKn8k58g3Asw|M)(z=QOq#@f<-JM6b}`#gVLNGtr*3zMe24!ZR5Su@vrMD6Rub1<ScZ7Y><>N1|KOC_z?qc}q|$Dj(^X_JEotz~evN=bzT&>_j@ld1xJdrOMfgbe-0EF;E2>+^!Ms_U#~-sNCIjgtX*3K9hLl%PV|8wus{F-rB?R;e<%Vi1FvKM5v^z*cU;Y=5d{sls!m%TOkPp%<vxr|7kGak|RyJV5*ZE_BQvW({9cp8mFt@x27zFE2teD(7kgY_U=^Gut5Mb&0(q%#~CxEs3OS*pPvk?zYGmNB1aahO=*x(5_PH06swO2yJ8%I!afMtF(>2%u`dt^pE;k#UXk(Sfz1X0AMd<gRNs<U!5q(&z`dPkuu38x4W&^kp9naztU_TtflJ;X3^!n;&m)x(w2hj46vlOJ1HM>lu0pOQE5sFGCE3WLwVfI7qg?iJ3+w1yKl%^L7`&@LUTaMkDXr?ZWibSag0jCi*O^P^XD|2GD89aqXjW2C_e$D5Vp_m<&62b%dtsn?zu<@>Twd({&_bxZ;8p&W5xZWN7Sh@kpu0#XjOXQgx+p56gyGeAl8F0$#&ROQI-9bJz9GG7c(krfkWkEQlPvWMCM)ELN|)VOzrMz>$F#_!F3K;3u%-+!31=H3LTlU98#_m+9L<NdCI<+9Uau-=SQB~4Tn}C-yR<8Z#n%F2?-scUr5p<Li9mG(GcakhGp%0qZ9#IA<UB(g0-U&^isUcY>2Onb<C)db=OyS^zY>P(CfniP!X#Lpw43T$UEvJ(+NwFdHEoQ)`U}uRpIZ?0`#w5dh}<eCupZXGax(r=%Khzc+o+hiA>?@2%Xc8`N=Iq2%BdauGIX?FQ43z;Pl^QL3F83Oi75}T`RHcN!mpTV5ZAwB-5e)lE5=HM#H9nj<ZLj01j}dUAF=<Qef|70f=$uL_aG*@9r%yK5)EhJB)fA4d?Po8*cO}UG$Q3wx=p5#2#;NkQyLCT!#ysu^^!1HtoZa(IH=BT`1NZ*}k+2_KJz&tPG`fqgV{gR7$WM@CTgC%}9PQx6c*lgtM9C__oJa{Aop{leZ@RV;Z$laE0JFm;Rp^9i)(VfAPMi#9^s8{v8LCq7eIh+*2wuZAO(@x8HG02!=973eAf#tf3n!H9z;<C89@d>z0YTT0~0CSV+=zq|dJKJeGYwl>h6cq5?WPI}f3vPz^as2)teNx?(S=?UW#NATpN(G^`4inephGC|mhpR$R<uE#jmI1XQtIC?uY)5<Un-#S&tE3euGdtc>;mv6Q{v7rMz^wK{`CEgkF%la?jlpCZg-XvC8o_l~LsygOANIM(El*}2n1IR^%92r|b%1V4BYasUWjk0Z~P>1sJMBKnrrz_uONMI%0=zs}zYN|t4Ucp2w!Sql%6vY5<2In~I7Upo_hU9^ChL4LjCKxDwUHBN{%Cy@J<tooP@YMT7DmG+?=@?Eh5e^#daXWeKHWXD<to2fN83Yu>21)@r#MU8p9E(WHgzX!e0=8P{_fzrV|{)|!(L-{_8vmxVX9_w-dToCT!$grWx;2*gBjdoB2BSgd>|4oAMbUXCT5E2bws|LlAbqI^))FSauAcy7>Mn!gu<XNZ_f}jmdToKVZ^FC%X1GFg+t2nRXA(vkRD?x^(bhxrT5b{#DA$pBqkw^GbfjtwfIE=zb5*<^mfB#^Zo)*!-L;$XCL9b^%s>}%acWFmpBag`Ykc5Ap0NwCx<}r+uxCzM)d^fW@KQVVkp&%PIK{5MQl?5F#A4eugVu3TQr5aMZbkRJOHaU$#gN9U{o`1_I_cUWxVt7D#=QzAv;elNgNRf)m#54}P{PJQZW}h7YIASKEb~q#qGvQ(BkBgl%V?%=KoN9Q7sf#WHToaR|R-U3Pb+O@OoN9Tun5s~kOeO?uQ+g)%?DDN<XtBEh#2dmx!;RcM%}to!>A{BXDq^-d8+^AKfOWo~^?NJyF#ZL&a|gZHsc4#Q_)TzroQW*Qv|A=*cb*MMq}nVhLRioVki7`#1dqP6sy(jlC;HP4!qw~uU<t_)c5-BJ-BAzdk7rlla2ML_j(E%+pP4uJl0D&L>leE%U+Xju$dhnH8p)mwYl^gD=@^4*5~ehQ6<OS^M?_Q)BM+9JRrc&`+Px#O*@5ON+$6|V1J_9{30b*~H7DUeGfQ)eMGIA=Y_kT6YF`F>5~J!}w)zn*CS#|;p(3LZl7i&9z6JoP@F&8CVPwgZk}f(_|5{HfM`%K`@m64_JMzG)Db3brMARhJNX)m830aMf$=@6@!*wPXMM)@ej5GYHomelEBRRieP@1wSF-~)2W|w=P)R+&9Y->+l6ho&|8?OdhBLTzLHtD_d`}z?~P+JvbPQg&`#uxmGRucnQ$-Id53A7w_sPgAoB0a9X(evO%6OW;5;=y4NSuJRDJaCy4k6m43V3u2cD=2`d6K;EolIXR(jL&-1R>En1N?8zE0x+Gguh36ttmE((APakBvPeg>B4dU57e6{t*Sb>Nx6?t)kNYjqxvqv%l`UYMkJj@jSC49s1wCGVrGwUoL#%073zMm@#1PrhHF@^0t5WFIPLqC0x*tw4<?M8|o--Nfw{RA3)125R1KWr(2lis6QTDoqGjY~C5`zI`rv>%jN;$zdeUsp4B>~i+h)q`?^M@+g4ZzPpPMsjv<6vwuEkRi!pRs`QlW{$#g)!`KPMAan&(JU36_z|?N6>^E8acS|oNBX;!F9<7Z7I(2x$d(!w8IKq*WXi?5EEBPUc4&8gcZ?HT=O?tHjd3A1D=IFz`&dwGQN<}YTD5o@Ma#km@gfFOB|Fy+0gsx(LBpH(MymXXqH;ByefM6Ad=@ls$0NS^}>;EgMxoqlVKqWBjHjqZeC(TOSbO_&a#j!O4R6;Sp)XqvE8f%y%SFjcJ|DVEj{4G(~EJfTzSk8^ct&j0>!$|K!7JaQSdS^6KW=k=Rz<62X`GqXN_h<xVn(SCZu?QHWW$+<iRQy&!4HUI4~l+gBoH=?Ni-OaO#-^Rb3w<{o*pE6W|n<E63?tD;c%w6*P<RJny*MC<spaz-kNrdEwfp^Pqp!+~xV;H>`Mm)6r!$Ivhz^4Wn!aBGzb45WkpLy=QovU_iUu%g6dHIn{Zi&HeqXZh!J{c4cj+2g|R&y%(yZ!8)`}WFyqS=bh0rQ54<k7}Tr;a#hYqv2sV#$=tXW%&+Aqqg?3E>-HSh;o>oy2vFtNgs;Yw8_}vl3R$L`aif|g-qFyqJ7M^csH=*)${76^LMyh@G1lAm&qP|t7Sjf6Tw&{U)r`@WIt3vrof}C1`+;Z9h2pTNQIRn+_RUy;R%O9h7c(8)F*<h-A~fQ#ki;J($ENR~38U{|#25rHa(1~jymc27>jT<SvrtY4jJq3{NO#32ve9d0Ksje=nJl&%(^EP&;SdNTJ*Ga;31g}>7w}tC)OeXiri<#s(LO-%g>MqhUQSH+3`>AQH2{oOGr&8A!MmyU_ML|Qzfe0MRc}i@6m)(}pyw?ZgS(ID$S^F3>`$m}P#VmjUNFP@HZU0YK5(E)z;h^(*&hunA;L-2nP+crX;mc_9nxy_XKk==!glFJVoN129+bu2r{eShuj^n4bCf?ZLBT!UAh~8y+&ou3EZdZ23}!_Xxo0ntNS8rVH{DHb6#4u%NLES4g)oj_%=%O{eN8sNig!l?7A+8o>1xyx^VZMQdl*1SbHpJBR%WI)(~Y8l72WxA&;M%HTe<d!z)Rkw6&4rnVHEVgE*=5NOOLE8;+*5O`MT6$f57uznWXG##9e?H0pS7C1k(Hy)V;b4j9?KX3T0_IrUAZrUeyQvx39sx?5dHtY4b0GEEm2|hK*@sM9e~NrL1P%0RnN?Y7@>wx5^hHqTSI?0R(OB-d3u?Ljj6VfBGZxXd!8IVgXdEKv><LMdbXjA`%B|v^@0!gu1|XOolmTP2b5o&^G5QS<5@Q)9f(|*fNnR@nl<JGN`k)*E9G_W7f?<*ja*=C~Dc@S-KWudZ&Tv<&JfbUI~j<lqO*R8_5T_$7?guVqoMBfb4CF9l3}hRrCH^c1wGD);gxqq`yhSTJa#7bA-p^sH*wJx)R}5^|316i%3SnF~OjitJI7>7<>gsKkpec;ZxSG-p;C}d`pV8dmi)PG<N7PFgW6Vi;?1@-KeU$P2<u`dYKZr#9M8q#72d1&#dBS^fs{KFm}CeGb0!QjLgp6yM|3{St#>IwiAhariN;2oQ;hl)|3^~fsPZy64T*?kL@E@;#C97u&q&(rjHBax>f#)D3s?18A&_WFP?HYj@Iby=4i_>uY;!ZsEq*=?;ZAu1n8&g{;}o4KtiFll$Ia)j)c-`=0qI^j#$CFiJ}cWRK%O`mmFejWzd`?A+J$2SoFEQ;(G3%>|3faxXpOEI>aF6tJ!80?#gPVt7y&wqlkXe<324gf2u4lo`~|N9B8pSSQj~DYkzS#sl-%CrdRaQeI^)*gfs0d{~is;yd6-RMO0acn-bv;9cyn)FytKsjYdLVe>~`tYy`>DN*9Zq(R{+xT+DHu<0Y<pN9g)$K-;u_?^T7fgnTLj?X<KF%s8IeU!UHB=ufbl{50Rv>K`j^gqF3#Ep2Ou{j@?h@0yg+_4=WZuIS8bcxNlAhKuEY%5}JAVG$?ElBvQVz+HKq`8G_rCBy<&o@OCpPa8@PBs*#i+<woQ$P9CsKvXa^X4J^he!axQObdU=ZFZ=SX6;lrmU5@bgH^vfFR&yU)?{$4Itw!(7E})LTz+EIr2q?(<r!L?KSUG%ZnqO{%5aL~%P#ufupmPc1>hhZ6VS~!$J$4)FrgqfMK2N+;_O6C^fXf{aVr8&LyBBXUCWr7niKMsN~$R=O6-;EZi`a*V9P}|=^|nIN(}}TQ8tlG`H9^g20(QbKIOcY^y;d2>szrI3mL+|K)tShqNdF`a)Ym)XmQ>ea8f*iT$uRE_Pt5CpEg&O8>-WtDYF@5|0U_sdE4aCgA<Zo=!3@}H0L)y8WSwmao_`lV&SksEdPD5O-Cd!>@B<nRMmZ8HczB!ra?2+{uVJWEGjazy$|{4_7kilc|r7<<>oVcv1kR^OLp(kbmLC6(td2r=3D?yje%tOraA~pmUpNnKf2^>3e1RG{MB7<)J}R58yLZ21-krzyAh7IuSu|o^(0u~g&o%C1LeofKRiFO#xDiAVhF$#D7*;_*h%mu%R%Oc#h+!yUO!0>^Vigsux8zHpb|K?A7AKsG4z+zIh8)tl@?)~SPMECDe6w5k#t<>Sn59g;ogS27_o9Coe~xWzZV=gbl6cxO!co@EaY{|3G=g<9IU{QfxLNAJK-LKw$Vk2^xz)vmdN}71V!(Hn}3BgET6UQ2_!Cl0>|qPoHL^L9YNN(B@u8exA7<;s@p~de25I3jw*hn)>8^46{v}VLZG*=b?_X8(Y>_~j=d#oMEoV5H$8TKqq|pofPZ(#v?F@Vur9JRf*8`k3{&skzfvHq8dA5Kk8dNX!-R3>IY((Q?3m;}=oVgeV_t0Zkb&Dsm2f396Sr=YCGWEVwy=C(gR@R2m70M4;Q*Bzi<zS{Sa+{@MFNjQhFXK3;2FSx>BskMM_?pg3cf6-{jnRabUWLA>`u42vX`3>#Qsn6;FcZ&2?iQvg==$&efQ8xt{KS)!uxL)1aYFO?Bf&C;7s8Vf%UhwGo2*ZD+R8#aXEa-A*U7+!Ao2f_C@B{O(!&y+09TfyX<z@xTL&qE~6eiEDNpYEhkaXMq%o6+n|*T|ABkY|Gof*b{A6cmVj8o4|ZPLRO$fI0b1511V~GOQciOAkIV7ota9<<SK8eDlM<*>3`pUBn0P2x=y_ye4Rzrng`ZT8!Z>i=Ch#o$EZP?CA+j9&3R>02=nmIp06qSv*k!K3-dh?DD+wpcM=&ZF*}OfgI~4`ONUo87tPbz5fQwjedoVXm1g~)1Lw@j`pP#X>-2&&{WJxe>?AgFVs1g4pN4Kz2jrU?#BGuxMV*Az0e`dA@CzzIK1<)e2rg=F-Q%rmQI(o#8a<H=mHl_`Y5j|=^;q{8e*o)I)x>y)6la{iRW5L_y8C_fkBm^;wde)Ah<7E#8&SCNz)~=ayGv2aLs4|0i<E*1ZADGEcgT?suHCSL(&-Z>iM{A<PWoDWB?9Xoc5kY)Z4oUt6EfpMr8iwN*R>nD`4(GGfEHz~oMY`A!w$4!5LIJH-2C*QvA`aq?ip4SJ!*1{~4q#;SyuyqQYQ|_qWDjUym4VeUm|AlvV8YfMrm4V&y68oi#vq(x1lkZ3gK(^xNWH1ZokWR3qVbc?$Q+H(pzn142<iduisOF#X-xGZ?L@q)qX^*HXWSNZ2%Ox;4?o(rBjUu1{nf5PdhK<wiK}^%Adhljz4xv>$13>Q%Iv5dP_7a?0i)64aR<&HL%LIDC^ipIk54jEwgmVB%(Vx|>&m~^`-r|@NHUqbD{V~7QjE@V_rOc(U9~{lGT(k>l9#7V9Lr_py*whAa$;2vLuQ^hS2XHeJ1)A=3~>ms$437dA{Jh5(8NNBvZimjm>YvoWT$*2^wiPEvjx(r^>a*D{cD{oRU@g$q29h<XL9u<RoNIv`k@8Q4~(HaqN;)C3x3N&49;Uou$Wr92gnFw_fv)}7U0PE2MgX<t0g=s>6zR}k3#mx^Tn=N^T149qO}C&_XdadgVe8#s)mC|T{Z(Z27@BqUHJnE<VJA{6oOq3VC{hn6YyID6j)}#suCoDlEeNkHZHr{V%EAjft_IvD%BApB1JUwLJ6&s5gMqtP+@6d?=)z+Sw^XZCcD@|{Y?hp2g>NB>A&bzEW9|mExm;ikTgwYRiVI+7~kpEta;FU<gDuu0ulh%+^&c3oMi;(E-Xa4u6qco0OmIuaJPuLxWWTq18BjE7<3_insG%i86b@(z;BoBw`)Ntvk$FG%hR5ycBP^jZFVt<V8t0rr++VtUp9kl{PT9%+uIQ0<O3pn-q$JKQoVlD)UupRX35mxWS_2Ku`#it-Q``{+LaIYij9s?x{)s^&pcNpw#*GN6!%CQsqdJmW0D*HIl#$Svevd6EKl`wuXRNj)UqKH6Nz6Rx)P`fFr(CPY7A*5PEg}9EG}T)6Eb4M8u$o~kn_=y+sVSdAi3P8)>9fNPiDEbKicXMeh{{%5JZ&h_9{CFj7-eJ7FM>j<fy`%Sm|0!m^GA-+BO+<!*wEmltT*0(W}Y#LLVVyPwVWb%qR_LPW!cBXI7sHI{9-czCpwX<b6wpi{PcznFI18JI6()>N1=l^iVlB)7#zaKWY-|<yImi=NS8PI&_h*vu3ZA0&)1C1*^$Sw<tB+3<$esfd{4uB;|3)0N2u}*WQ26n5{10H5PsCRx{kS;mNgqIPEI;V6{^l4QrgnlA(s~YCmg2bS5c2L2ui-&{mY9JV<dZeomd9Vzh$IY+J76-KY4w^r15HxC4zbpXRZg0D6!;Na#Zb90QfSdL)2RV`iR-7--H=uU{dXjUG`RLDGTsVSmUuirOP%sV7+v1y&B0@q9%Dy_SbHG=zFpnvq_9GR~n>16S28tTyaKH=Zo(1sBk>9@&kUX+Ss|RXp;0PZ?K<U9eirIE=Z<<?(1~PmI5uUx&?Jn}rfmFGhz@r%}g9_qfrGw>Z6|QZp4*EL;pDGi<Y2CCxHM%m*5#XwNp+MVl0x{e`XukC~#vbYv^PWvP$jyrgc0F{C`J1clswDsPpWF;?0@_#T{2bPb$<<Mgva90e)mITUHRKp6MA!NP$b<N}r6aim4yn(ElQqJpr4uF4~Bu6285(eX_$hrR63MVAHAZzodA2ZOO;utTIzkcIFO8V<@Rh{Eva#(~&O?wn?_blFv8RGAq&Ab9nl(8}9~s8`=QR{ig+8rnx?wor-J{+4vuAga5Wjs_jhP2s^4*y_gGVq9)2R2FdGPijhCC5*^f+z{6sn9<_=+IfWM&lcdcKq5y8twjkyx!x8;{9&W~AB&)6XJk4@9x$j<1jK;hI4_xATn(d2cPM6JOeQR+>!3l5_*8b24#@5US5?u~?a)Bjwa)ed4*;fUn<M!<d^LD&0^fY20;+Iz{fD4wz-jSP<tgO8iRI8esEWUcw^tQAP5jy01W=rKcPS>nft9KwQk?b;UVyr%PPk0W(5Mou`%+S^BFYS;Ol=@kOP;DgBUbWV|7nuyK2}1g^dK13y$T@vQcGdNwD)p>D(h!TJyy^_(Fig#(QbzUx`-`K;-3o~TzzTBzaCckePk0F&dvw5qqp9C8crB4o4KC(90<@w377lOa9gAd4D)~F@c2r=`LmPM<vaD{!1EG(WU;Y))sDlPnhzZ)Xqx4P<B`aLaRan8LrC7cWxPC^i@novZ8+6?)xUu)#?@7|fXrs*gR~=z#baYO5BHh_!ZIYEcw6nVXS!PEqPGxArJl`}dW+xdZFE4b6zqIE_#lND@XSkx#JfKOIuLnAAGO6FRu2zc&nk#mbx@fqhl15Xkg;r<mbdNCc8MiRyY<2YZfgi~(TCl?%(+aZEAzA-uvP5(&^2aCHX{#F1t9)N0hUNy;WfrstYj@m3_DsVW;?NLXKVpNvZdw2(6G%0b5kr|sY@x)!;QMf+ros#4fGvw0;01*sc<{5Z~RaEH1o(PbccN}tEzAF83sZtfg(K|pE<=^AGt5_1$sE}`w9QLE#@TXWr-<&JmUtwV1A^ockdPndK<U^1KiG%)HEkRz#(wptUFu>L)%F9UHN!c+{ObR22h&v1(1i$9mC!Dr|KF-q$_{?oW4Kjj0?qm>}G;DG`h(h^vsd_@kID&0k{#C_$y@>|6GtKN~6UW7c+H$9|yRHdR<_gf)&<+t_&E7w7+n!QI!9CD{Ve?bnq_6d8e-mm}8_gcq=aee9de<ESmlLdPw1VZY72bsHNT(N)kmT1y=P9LD6euT^J55@9Vx10{zjr!xFGZ^rTqUuOYJlKO^Ew(CKWqWHI^AeuIgY>7H;PYNhBy%co1xVrpOe>*J7gF!U%QB2~uu?pEl;0eWK@r@8pDp@CZ7iPb246?LD)k5m?b_G=qq-qToGI~Y8PS9BPs4HT%LFmCo{iCxm8_1Y<`e>&2eeWv(FyTmCfnEHekJR~y2sSU-LOE(MWUz@m4$FSUN!1_QfWu529wg9!z61HN2MsQ7?i{5kVK)!;#)`rx1T=T71nw%_;TQqxnQ-npJrm<lS1^!=<%Cop@TtXDTe4p5dF(4qJDZ>zLDpjL5jkct2{>tRT5eFL-E|$l<l#`i9lL4vUgTW1T8=+5AZ9{MP3~CJXuPDFOdayHWaIz``#m$EN#S{+ZuGqW2g@@+xVdBRE4xdpCd$Sqa7!-O#7T+8}!Tex;L94^g)l2AFi_J1wdC51@o*I!wJu_8cKD*1bc4?E?3Aa*E!*(Gv)Bd^<PPbaOUAn}r+Wj8S4!jZM@Squ!UQ$$w00_*31O?Bvo9ihP-09Df%)gnEBl|9PP4^(B?-$Gaek&))WrRKs>!atPu>rE%xt9f)79dfwP9<*I{P7+zkWS5AU<K^}FN9-&4qT)2m-*C2$$QeV`UvugpuhIR9oaTa%2x0Dn~^rxH89T9hATV<PS77MFv0JpDf=g#0ELgE>!QIMDINog<pCDeBnX2U$J!P1liOYi2-@5V0=`}Em<3P9U3^8jNq+;H1F?Xav&K`Cg0QKf4ljP)4lpV(OzG*=Tic+gr#c%~@l>USSSd^4QLZ-MF=fiOIQij(Ff%vX-5m}q086r}R&HuCtUKMf^dRv==m;h1*Pl}G(h<X5I%HcO8N7!#E0d$btExqR5HLb1q8LbyHs9f#4M3jJ+iPVW6AVG(@QkrYwL}DvuDvvU;5c6aC>^lMN2`JKOITF1>v5!~H{Gs38hJn(H8^11(WFK#NDC93DFkzUj&nQT^Xl9HIu9K;`|ipDFYsqf=5uUBOkeD;?0z%5hyhH<wgp-sM)SNM3DeY0_zC5q_q=Q14o6iE^}Rm|bFau=i4fO4>q5`tE-QyZd8uEGD|<RMZJTwwq$#>(j1Rz@p)=)48*bpJOf(nT6mVMVtD}=&H3H0`{7Ek*LvAtm4(k;1wRR)~t|NWXVup$=(U<cx-hvnFoV89C!ymr3jj-fk)+=xtZ1M#MwZ8x%0|yBdyCC8k3_2PH7{0D7E2@}wJabCN=K?|-p}YkFyTlQFwd4zgvE2N+*^)=X>=by}fGR{)m0%K~Q_ua}D_@<@X(dxoHq}s>XXGxZ2y3fh8$^4#V*g|kf@So^*lyw&0ED5`DORw%sR`uBGviSkG;YWUvYm(KW<ar4h?sAYCw5a-kN-&rajxky(+vO9nPG+PeMho-vBu}cO_1?-JUJ4R$<<sir@8%%h5CAD>p;)FvEc=~jC>r%!t^6#PzB3o$dusBwn$65OR~~`KjrcZDm7OwlNTqkEF7`FkpE_YbTel64;A9Mo}*&#7#?{5m!^2_*?gU*wzw7k`&t}I-56@H9UTu&N?f4;Co3FDp`3#u4YO)_19LwDMb^(zxnzg{VP6u4K$*Uz<m1`o`@)85^_04eI$eJAV4C!@F{#MqrOR+&hr+SH$9TGEg(j9Q=!B7t5vdt>Y6z&%K7qO(RHk^Cufg&>;L7nL5RpqRoW(X#$EiHO<cBkUG-1<Fb4x2v2~c>D?8&tCwahPw9*8l_DEbKzVHw_$tsTsATf1IrW}Tst{(7cGgC}sXWwHbV^=~bJz3@K~=;zlG)-qG2>Io*?DMLv%IrlGB7$}@SGO^AwtrST;1hGQ^Kb>KJUo$OoKRPZ`Y3+4#r-baqnusP={(1GJGZz>?H`(oi0JaOwRrG8C)&sm%r-~&q+@X1`ZZ{$AvZd-G11y;`qM^=@l~*q|7V*|e@ZeOOPTqPPg7IJiQ&N-9u*0)UN>DY-^4-ggXyV!z7X}hv#dWo#58{fQicca~jVzgFeY^rKZJT3}`mZpPWtq2M+0duLmnTD22s9$dkvUjQCK|o4_XRyRw5tzi>U@Qmx-sTautzI^j-{<Zor$T<{~P$E)oX{(WwR$7WB&%c_x;P|WS*w!2-W6^SQ$MzPgTc~4OJ~u`)#3J{4;iiwwvg<{!6#uCY>Q1-1M-F*-_5R5H25~G~u?uXAHZK-GV!*;~5%GKxJIwK6VUP5#tC;US`SRciDm1)8!KU5DxJ1v#2zZ4K05g&(B1s;?2(@1N;3^s0YF4a~Hve``!)!3^|bMdj!$U*vkAlh3aE`#N6agc3hc}cn1Q{MFltLk56FJOs6kpzAINzM)q!l%(J&RMvK~CV^U&lX4COWF~da;gEHDMl}aI7+{lW4n&QrSMkQqeu0L#-vbh03VKdX5AvJK{jvgu;21Z^zfy)Kloy&-M-I-rTW-#n}>JdF130N&xHE7QSb98|2?g~~9DQ!p4Pnm~!sYs~QQeuuAY;-d+C-qh#wf@{ptF!6L69x}wQGjPgjEzu^aFHYD&_h>GJPcT0ZMVB3G?IRB12pw|s!4_I71dAFTFPFR626V5)me~1%QvT^ABAP50HRN1NI5!`2vyMJ>F%^#Re%wI%u=XouT0>9qlv;9Ps$RisLiPxU`af_t-)By)sfDK%qd*avN0Mq!fErm5D^<~`Sag!BG>z0FR`0TN=5YVE?A_tv%e)4=G5SC;;YVjrQKl;i83UxDF0bkmK)gMC7njViMar-8(GBP`$C%H>35ZxBq{N<en_-T#`*;V7wnEU9mAzVk(Y2X<Jw-UZa2Ru0~wDEzfsy<WZ3(VL4uD+EIK>Fz=Wb)A7VSP1y9$6K4tRH%)k+6nE@x{XF~WMHp<?|sIc=us7XRuLt!xeB8a}v?Y6+5cn?_=m4g8^7$RT&!q^GURcrZy;8u8_Yl#2gzB@-Y;cauVniw0MrHOO7L)-Q<d<szx2f{`V>O)23H2u2ABeS(eEQd8;Td=U5EALi*^LfBPpr`#)d1sZy=v)*_n{}N~T0=6gS(6#HXLl9#{NZS_N30{JrW3x;^~bh6CJRe|XM6d;+ZOvmAe8_S=hi4%hC3Q)DaiM{S5^<|{`PI=!!4wc1;a|PTRNS!6M(}YA?o?eF1Y*wxaJ$nzgPk^(E`W}PLjmCh;lL$%we3=Li%Ja?1H`fS{wi;zND6f`L7f5CDx?OwKbD}_{5Q);%4o^_ybYk<J|Maj0b$&L8{2wn<4iIyUyyeWg7=g4v-qz%S3Pz$MW3mH)`@FV`IlRwW@V1@c##HHQmtJ303SsiQAn^Dlev|JSZD*fdxV^yhO+cVikE;i+uH?bnfJ}0NR7#j;u!DZzpx8GA+*ul|Lx`IH~z`p{tDgR=ymKL6X0bMS)Y{Nd{EL%20>BMK@Q-oNdl4zMvjNCpw;I_LVlXU|Fb^Bg&uNSeQ*{RV#(4A*79~TJ*6L+We5SPyHay+M58_Z+#XBy#Yh5C)3U6Kv%R$sbejEzwmGE1AMJtm@1otP;8_|6g(J`1zo#z-~!FlnGM&V%`?q71fJ3J976<cUzr3;ahYcx(E;bGr8!y_H524yWK_%iy>w7ol1tF}Q6Q2!AP8lBuRX{sT3F!#N*V}ePyRG?PYU*0+!_^i!*BEz04`xrG!$ea>GZKk6q40j;6w(IkxfC~4QUjq<}jc(GsW5{uRVpAQB~##fY1aQ51+aYb_Y5as<7To+x(X>rT9|>!XstV@_=qj1lz*JrtSq0!LWN@2#VcBL!A4W=%=W%NTKe`gBf?VNE<ruo8ftvK=BP~E}}@cOO?#3!%fKzadOOC>^|7$fQjD5ECLwQQVT`vSG99*n6T5Xfg`H*OaMicS9+k$H0m=Q1^eqQ!<vYJGB$95c&oayCf`+`C8yE~d)lcDy|84D>F*#7@R|fIo3F!<R4tsNo*}sXwwB(|*d0VAwwfM{&wZK#0k^WwD2FBhoH+q8h99H=rbS4u>?4p8l>GTMx6zqVF{e!YG2>31<P?i3hNxNnqC4PpfCD9<_UKOpLd$*6Y12WYkv=MP)tusy@fJI4gXn}BbCCH7#*dfGE408Br<GXGm>9qb1k+uMhpHK;iqDokwXNf|R5S%aVG#v}fG21Np|O~uORk`l`2YUj62GlRuGhbUj1T#Ml?m$5B|{jXaLiAUk)?fs0ieio8ge3N4Y3uVSpWbnc=@obfJEGJYNfI7KbK*>SgQ4zM)W0?!nHnnH=ElikOku*PS#ziC&)JTpF{>**crIz%&8&C0oCjE^9NKop1*uP&&JK6@VkYuo}cpCNW@j2=~C!Mk0&=FW>eS0Zn~dKGG*v8rsoQ2!4(~b<La=5-@f}ar>Qx}5ub1aq_6gD2a3bAnx*47#*SGO0}F7SVgj0-Qt5+*HPTmDRf=5mXOo&<n|awR0K=cD@elW>aA0lm`ctuf$A9X4uE%OqD+B8Gh-h(0wkPpt+(NV4C=!*h&WoW7?BdUya<(q~wnhYS4wR-(Gy51VyZ-pSz9p%hipZBaAuBD{0cr;0I2SM^VQ&ukwWgbv<0_M%N|L2Vy0Z`rGY&J)bFgJ?5~aJCnR9}$^7pyX`UCp@F<Ykn=;)oZgl9K3?X$^7iRocww_b(Hfn&5|E+pm3`X+{>jf59F5$rf>Ig%cb?~+-tA11)oW~4xwCDi{B6b)Czmu)WwwSoW8X>}Bf{<85Ny_2%4<SOX#&Rwi(ceXOE_eMuvCiuqLAZoz^Kt7*}hMUd9Vm^ULQfB=@YZpN(u?iJM+SgdJf7RJ6X1omW&?(gHo-9cJWgEDhl|)pbj=o$0C2r1=+t-|9I3NLbSiSU3C~~w>|6ozR)*yyRe}G2$uZJMn4tYdSA{|l2I9f+UJM0~xn<WpdxC`u>4>zu>Kk5y=MG=}1P&r$*3qA){zDjn#s6u(~!9<>?p-5A)+uylWyTqkA2^S9#TAmh<w8p;1I0zrK^MQuBNL-PoGrYZ3QCi*&4d~nZG~{gIOStf0&rNd%(bwELH%y2UQ<nE_x{k!5PX`<xx5dQmjFMWygr(QyNRz%s<9~88(=;5V6OCY>`}K40<?iS7Hr`@x`Zl0*3$99r_^A=h?_-BKe*+hMP^6h@xN-r+^!0ddc+iliGh)~oZKgx^mBebIrScy}9PRjaN?&z{6bBAo#%O{8OqWv@yz!(UK(~p>YA}dOm!(!2d~yo2s^-Wfol+mqmPYQX^dZ@Kyr@)C<8+i^Iiy@sVZ{ukHo_-*AXGC1AFuUFPR-M;n&G9l)^$*dE*-o%0mdztH2|49{QnctF7Ap2KaMGyGL<j`gGpHjjK>SW=-^eu^jCW=;Ju}kQp%(}`<M|3ko5m|fd`8Ki2#BC^Uj27*JA5x5qY;0kGtDQ`Zteb4P!%=q$*=hs-7o5Q#!pE8zpCP??>h0d5*!3P%LdG!%;-TIS5qVknck_FlpA;b#5H1zw=Z3K|VT|)1lPPj4u+95l*J`MKI>(v6);725&1R(>PT;*)~h3;lz;XzJkqG=RWIZxt698SC8%QYs#m0@?>BhOs_Mt{c6og+WNo$@tU)8jBBmCe%F8R6ch@F_03&}FLn(V32XYKI)Ao({j*}yy!5M%KmQnk!34#KKsW%K;ZLkW(P9<8MVJCn?)^+vZRQ<$B<PXeJ+WWM8_kQ;6qQru#TCUp_-$zQz#bev?bL3i2i|JVlAGiy<&K&#2l4eea@kaQ+D3KWAlCMd)Y8UVXSweBRpZ><|69L<!4^gK^e6VeIGbs$7FT-ianJXqc7`0n_X`mzv(`?lZH44&w&4C;&hqNqZL~aI^uBDVhH9G{ArNP)-xkwd7h3O!G2OSaG=MgdIR1W{9Ma}|1Fw;U#LQVPK3`uPNbiGAx8r+fBLNs4BOWhT$ZVxbSfa%P#_D51!Qqu4b~wbPt}tb7PF>uKgMu&>ATSY%u<(^YE526r*!();y;pFxT2Ith6Q8df8x0X08{e&6{{QR!j#c0GFLjVm6x~&UU%Gyi<^c&0fQ1pLlZX%ilVVE&!C<KsNlJCz_OFol^(#$pis@tTbBe?%vfkBqj?SpmJ7zV40&^e$3=RhcWpcS-KH35XapDKGKuQ#g6(p9(8H_ZVAr=S_2n>J#Kmq^&cV?r2*+<5Tfo)D}`6B}z5`I!iI6zB^ejBu;-kBK$!4g~kBRnA`xeeU$vIU_LQT{7qa*kYy0v@hh_)&N$`Fnw2$H|10M5zNgUL{O6Q9wf}ec}#8`(fn~^j&%2u9hBvqcrlIB=(P%{@@k~a#IG&rD^(AQ5b`5Ef!o1*|%G046@ieo3vfnhU)pRBG!M&`2T=O7z$6zYaH?yeS}KUsMyHo>gq-03JfFJ%z0aITUrgru3)?Rj!E5#Z18`=vprZX6-qDg*m4K+C<ZcZ>*E&{#MyW-ahxv;ho}Lr?wr_;gG?V>A!M2iw2eJph?IlvnN5J{j{i^=2)lsW5vkSQY3_v$$fJ|BCTYa5L@sCmg?-vrOXdO8Tr`Uoi`00`Ab1%3^wCv;`#^j_eJM;8*;$a96II2YH1`1jTM-8~(=-bqIrQ)>vGy$7fPe3gsJSqcZtsq9kpIxapiiTFWBJ%Tnv**6vWN&Z@#{cR$1|hjj=;@vd1KZzpfBMHX_gB$WIONSIu0S`c^%tCa9~U1R$W$|r1`xg20{3)+Rr0$%OL%j2c`VXP{E*$)ZWEBm_IAAd0{wytR}`FLA0kN&5^%+*sbP8+%t#$q2@Y#%3$R17<T^-uP0W+mbDQK&$Rd>&j%kNsygQ?hR&<bb3ikjoCGkC0D<1Hy7^BgP$4DtY+wWj?>33z=d4wuJqIl9;UH{{!FBI%2qrH*XSJ)>F=o%*4_f$I%D9Bt0pCk^rU22m@)Z-6JP1o9bi%;v(t02s_6qBxjNN_h3qV(@dN2v@Ck)j(DXot$bCPaChE6?>J+QU_@nGj_gN--oxuz3BaTnzCGZo7gvDofZP6|Et=yzl%H4m(LwrXldbuANIa|c<MX0E5AAQNBG7AunI7}S_!&ZWBaq3q?u+Ifj1`%(Rc;IgrbFm%{c-gVaC;sq~>2c^Prf>B#`W1N|Mr5H867=+(BWJ{rwF>{Ta7=Z?R2PlsvyYwqpJ^evaZvT|A9F;bzmZ5CI1a7GWW5jsSg%a!Brn~W!E9qS^_MYWioUfrxVlKG~qfvhijvY3oNP%(T1X~JFKLU<wr+Pw)wOA5OmI3*~rI<A?OHe#3=DI2mR?u7BxmKB2E=UEaBX_GjI$|n^mGtXQRrDFA8OJKFQWn(+-f-Ifni;AL5A$u45_{Dv&=Ub46Y`n%Dhy@)DW|9iMZz=PJo;~n@{kQqsH&t1!H(-5@_Y+2(<R_%moH9|ktF}M8{=sRu!6Opo7YeVAkgBi;e^M~i!^*?oE~XNa)Y%kmed@+#GD*D%`As5;4g<xTdC`F<-=)?cHD^L@SFNP>~WbX3~hrk1`CXew&d5LOs%BZ7t`w0V&h0Qk<wErD}8*n6ER~>rKt6O^HFPM+E^80vtF5Ejh$6fvQEzzVz|@D6)z+tXylb)E!CJ{D=!95$g)yK0l@SFK&pU%ltMpwbjO4eE6%DIBWX3$1Ax=?xq~hwtxJ)gLvoL=8CarS0bHX{Zog#5=VcKH-Sf)xx7h|SEf;USN?t$eQfMD@0jq2n<gG|eTmEL|)@Di%&Qg}dZYQ1$Q>^9|aM&|+1z~aUrga=}T=6WGG2vum*yhM_E>>7@OU|>&>C&)#SG9=5U&H^S5X})9$3q0sjKCC}|5-Y>KI#D7Ky!Z9Otpv81fwp4^NdoivH4Dymw(E!9(PGor2E&xP8-|zk1Lm<lYw%2lC2;&$pu2r-(evSS@BNZC}JpJ6No@X>V!=;YWM}2bl9F72L}orF$;i{kRBFwwJh>uP`kEA?!FR1s7s*6c_Zvz2je1o$^sGk!80#Kd%wer@6XF-{lTHnx$Pf?pk;{1%t@abqv#QePs;{oQ@;rubV!=F7qi7)V{<%0zInPbOJ~_d91pXO%l}zvo$EqHGK<MEL}7`}8+(>!d%0&E#zj1*Mgd9V5wu4%bm_e*$|KtQJ6<8PK?r9jTF^9WT!s?spcPS(+g|g}j*%JYnq3H@63i?7+cZsOmT_fwj#<$6oLp%0x=bJ*&rY%lf$7oeq&At4z5e#cS6*S6IIDO1(CVgTsusoe?UcnJpB*?qy&%WAyS5m-FW5K!qaTTU<_aO0<@9??5+gkCF$cI@yb|j7d!%gCi~E_K5h!q3h#7|U3FKBQ+f^`1fUA}6$D&XZpMg`{rhF`^b+{u?TGUgf>R)9xzmn8s6MwJOhWO0&-tc*Z67}X76XsB~@!Zb|%f;p#9-4!?syTyFli5{I*~C5=Wz2S&j+MWb6r%xLpn<u9XH=J^Tr;mj`f^w|&_jpteXVaMrcL!tLLah-C>p)AcSxRhask|On2eOnvXZGl%hOkqM(<8gJKXuG5`)|uHZ(ShRfa1Ca#cuyDJkGm2k-HNNMP_<({4(Xn?uLwp~)#2jIQ$cnkMU9fsW)Oq{8LQlYDr2LMW04W}EU+Xb$pWXp3*=tTzaMaP~%>A#v=^a9=&P=)fi|+36_AA|x~8;;HN+GwUr2%WxF0y^?Es7zIJKfG#{+yIKgrwA*W7zCh4_WPX~g{^eSY_IeWuFQLN*NPfIxUmexkPLjP6e{1A``anDgDb4)!iWIR8EcQIG2kkO=sf%Y}!{-a{X5c`5!FR>`Izgn`>I<@CNS(ql=5JUM1euy*s<=qm%e<fYt_+hXJ~maPYWdmJV_>j^ox3n0{EzNV3SKRaG+KIgT_}V<sTQ48XF+mnNVb|Am8$8;L;=6JE+wX=H(M*##ZO5?Jc1%lssecg+b6U75Q<O0N9Gdu$l^|BD#k#om;a}8fNE=75zr8}7rq{mTtEnwo~+PM9Io0y!xSt&{D}3O+(keaf0fel97PA$ZDl-6p+J$Q3(tc)vA?Fqq<g(EJ*m@d3kH2BfFhy^dhQcgDW^S-C_Zk;BwP=<(29at)=Ux~Vi}sDlq?<mGWdu>&7J3oC@|~uGnw~a>><aL<PhhmA13L{z!XHTNS*ew!**8TTV?q(H?ly@3Gq?*!8+l1E^$plhW$xcjC~caLW;$C7q7%(N;U?iON2XuY<31T>Kb#GDkyF~<cA>OYrc1z)eS^-b@Gd*+N*q3a%I3OGfv#lxSrR6kfDoYX^gZ(T)Iu=+oDPwDH>Z0vO$oLq%`|!^#9jw8KokE5mj|w?E{pWaOzx)w2rj)Qb!vxk=ho0K5_s%m?xX(FXZ4o?ML2cSc?90SI8FDAFfMwLiGhA>(HZrg66yi&ZNy#3L-!<cLt;;E|eu_$LxT11HnU>c3z<Q&SCa@*xE}|<6Mh_qLv}vQJz-pi)6!9+dTHfgo4)<AA$Dk#}L;Ak%iy4Lc(Ib-*f#gt)rt<o^Nz(uT#9#_+*N})JAAZX)&C>PKz+%>p(!s1m#tNktc5$*N-@>Vs%xHRL2>~wByae5ja@FlhL`bHzzO(k}K|jV7oyTj6jR&fkwn2<K?C>feE>usI+Jxu*IR8ff+a}0~6uvhBRB0=5%HT<LnsmyBM^$^<U4HGo%4)VmT7a2Q5IN!;A9E7EZ<r#f73Srewh>;6z72;WS^}1}TC4{JZ=bvHJV~4o3%-osvYb`}c?~ALf@%Z+_|JU6A(rav#YJRM-7nZlYL>bHXa%L@|+WZd&L0`kV}hLldo6h-AQKHfRRBERpW8u&Rohg(cbk2bR8FTDq+Lhf0#!xG$e8)x6|KU*Rk^QES5hBX4Cu;0L_jPz~ohP<c$nY2?x3exO4TWuB7_?uoMffB{PMBYryW!e?8SKu3T*OUcQnlm5Ky6#@H8Y3kTSLOw!)9*DfiOtCqi$W4(G)Tr`ABl^Y)?`89iGoT~vjkyS-x<dxXk#8eiq-Y~9TaEgAm)joePNyitN#bdCa2<PBaho8OPkf*N1H?`+J7DF`2YWSf2Uo@fNc<9(F%H=?A<u=@%9G0(pt&(WtVzO^chS6$={ChM?Zl%Yej2%GT6ylL%A@QO-REqiW@`n?u4g=x>L%n`JGsa%<mNpWaiB<OW)?pLn#@KOJSu2*|9g^PNqDAU9y=awR_7BDmLoMZfhnj$Nos**lJA8s2Yv{|W{o!HF%3P0@f57G!pjB04tKCEHu|c8C4uQYUzkg5u6^T*Pg@dhh+#sf(euW{Jsn;87ab+Mk$2+07mI^8jEXfQLK+)^e2`e<w*^+3lza%bWR`(al4lfw6@h95uig`Oym{x+__*0!5PxjMgs)3KSlRu|GQnzxo>IwujMjfcQ!&y<%L*x~dw3?$RPC8SF5Kqrlz16wWUq@mEiY8(nHrV;-C`ymg}TnTRa~Pe3C5J(TmX9m&c`h+(4Jo^H|)Z`ihlvz(-8eKoZCd<M!UffoRM6<)^t!4RA515L|E|J*-V1$0&a-$?;MLf)TYvd7fPA8>eTPaMQ(0MV{6ocxt(d1MO#MDzVWi-gj0?rCCc{+Can0n?BROeeqP*o9WcG%w}Y0Aonk-FPfo-epuCYiUQVynMO^eK*$}_#0QeIn?t_=lJ-eo(^TtCff!c;<Kh>R~4*wA{L!(XNv_AOUagbK&j;&n>%(TX5IqBc}3^GXW<!|Nj>#D61pME^A5FsK{kcD(h28$tMa;+xzyLwCUG~^q?a5;L~$lbZZ><r1pLRU&W`gm_N9YgS!kR3e}SiiDw3`OINcitT4Y%Rlt9PT_gx<FdhH~DSgf&9#o#Cdthv%aj3nh>;Pud;=L76Trg4M9izA_;2QMmw@X9wL4%C#M_Y?6WfYHN?HDx}E?AG%llI)is<ra7vz{r7)kk&lr#@ks)?7TOeO=xUA3)EDUgie85L~ADc{%wRit%vqk}-u%W!L6ywT9|ABo1FffZU_PAPHY?4aO&ta0}usz|#VZqE5BTig9M@7kB(rEQ{nYDmzF-%j4iC$V@YG8Z>H~`j_P*vZGr6J5E_J?}K@tv9DBpF3Y4nfSxO6+*|Q6MjUj=wJTx|*gB?JUMOM@W{tvE6UuS9tfzmm0n=dUwYQ!EsHCU?9TKMTKLt-=Ah>>tEF8R!RQgP1)9inRA;{F?0TRN*rL;`nouv9mIKR8aOy1x$uDO1KF9*Mp2{ErdcOvM@|!E!AtA6-W{(R*o0B!BpW(Eb<_s_ajRZUacWm7@u%EwZRn<JmQ~w1JjU;uIfr<-1}-5;EpjZ*<2F;q{Bl`g_eaZJ{Afk$DfV233>0#yA{(9<*V2vxxyNx0T)IF=O31)6nE4}uy9?a1`fU4y34H0$cH3dj-I-$SmC|GmCZobJBSSTXDJ(%gDHm|Drmj`HQuOQo$}Kd)NRTzxRF_^!Qt5wBYIn&#4rR3?PO#chl}!H*TL<ou-A*8YsdUtoUhIRtxRLQN9P+J-ho)9tN1P^^|7EFY%2F=kM*##S{kUiwr=*)VT!pPL0u+_<YGvj@ns1Ly(q-;NZlKK_oxo7cnQGqfxsZ(1E8th9woXt{4dXJ2;pp~Y>9Q6Ww_~DParTu|`wuRz8iVbqfZmwUV2;_<Q%}uv0k+3mZi4tHUiH{yGv3=!dEtek!VZ}_|2~%Hl(v|88b6yX(2W@CsApYG4`2>6qQaSN#QweX!L$Q=rlGY56Ku*o^A!;BiTP+myHzLOTUrKxTbXtrHgv8$f%0nC{!?!|+Lu08o==W6u;(X*B#yXMFhK4V+x6~@ixAx}u9D}lsw)N<It5gwcQ7u+<}^qPx{GUe2^2deW_L$b4Cx{X(4ucB+}s&mnohEA1%XiH)I~@)59ZkQQFt{>1NEqvdAiivb-IDfIo(im3bu1%-rGX1tX_e2UU2vgs6GrAx&jyt#f(@rak7tC1xO&elK%~{*4;OlxM{+cNN{y>m+824m~=d|wY8wv=7KockQ>ap1wx8ptoe^g7by@+mv_=%NM`Tdo@*}c+MEkmX<o};a{X8%%cf0tw*lz^52PQaTq_b-K-C?fVUSxxt@MiXZ#JbKPlq2?gkl>v{<?n8Nbf)d6WSr)XN>90L3KtL$fQPnP{MAT$qWdv5ucnbJM+=90eVx?K8y?O273e)>=zX!1uJJJJ#=Y+CaS8Bo)jSO**<RCQvn<jN#CfFz?SD^NTQZr2mm4IQ=$HOuhdgO`_C_?s*u$a#H!36FPw)w&vb5}s@x|!x;|J5F}N!ZOy8A&?9eyk%j#$vc(m3BhHo2<xgaLn<g_v2h;jnP@D1)Rz+hX9g-?cULNKh^FQMINiu(tj$0USi;IStFDT-f@q`_a;s8J}zakHgcY{D)onw<N_J~+qgQyE?`9}^@?3Q|{fk~6HZnp^py2zCWJ9THGCu14%q6RJZ)L;S6cm1l4m2#15@+Ad$k4d!!_+U?TxvGk0ve`ya1cx>Yw;;GnD3v0i4U_8feUW*cjV~mfsa|l6XfKW>H&6ObBP0!!`+RR|l^{9oemJoL}?LryV>h79gSnHM5*G3Bk;9{NC&i4k3KuLbM-2g~eD4}D>Rdn+J0TfuTuS2MF0-tLzDWQFnR!J($L^XSyAk#NFtixF7;eQv-=j0kJhvP3^N@JYn{d|VlI$ezVxY;X_kcC<gqunSCB@!ayl(|(fh~Ldtezlxysfhg$2L~@77%}btsYYCs-Kr*{^P2ouuS|rfm_3y_*!9t0L+caN;CtSQxioXA;A`;7!Sbl-{0<Xl#Uv}aYyiksEY6J}I|L%H%u1IZCF1AoEwhPF4ajv|CEmX``aK3XZYZLb2rfbef$;|bgZG_p0Us>EbCU+3-QwQgPSi~Sl1E*sz?D001Yu4@(Au^>Weul>I&`&Z+j<n)ASJDoAZm+DaLvg|RZYzV)XeFo`{ZXK%AE46@;1e8$i=x|zgE*%xyPs>=9<`c6WN+X#pN!PSnJiioP<znQDGk7Z2?D-s6i{)ji5MIFJH4QK9#$x326}V;wN}yDVCv-+Rd;`8uRr=R&%g@PVN9GVm5!QTN_FwOLRPn;_qzTnuSrGRD)(|DDGxK1?p?0C!n8Osv;@}w~*UDIB5bt^EyQzj;>*!YWUTDhFva9qdKUAVu%lYkR0Soe&T<c2o+y_-??E5)}W1C`_~%Y3a3ke0mkj3yGuST=S}4_>2d)FUp>OjivWD{B3Y7pHaJx{YfSn79azGF{KdSwcYu&nH&2RrYvH|xjP6{F!ZwQ=b=5NMS`Ke(zDIZL(ze`<ZB~;;X>fBxK^>q^YN`+0H4FhjwW-o-7OCh9c3lvVP%WkEyHJsK`IXxH@Z&_VTxJ#eLrjH|q7+uJ&-6q{cFv#Q5~LbG2?w0`YvZoYXp^&LUH8gKcbIoofwv1|pqYGO5EvR3k@kh10J_N53n9vbOqZXGK6L-`vs=39##0EZPnpv;=O!zBd3+$P%13A^i(r|aUv<Mg!NGec98ES%%<4MyxNkEx1Aj6q=!PdLg>}KLb^jU)IOM0TFwOA!X4T=pk7}w*yF^HPr|}cGMSp<&O>pNBbCC92Y(U;-MSAxoTzHSPG07VpzA_>uAG~Z_q{A360;jep3!EbTnjP34z<~zeNy|O(>+`Dy_19Pyhdz6d2&xeBmilvdsUOn1wfmfI`i~hm0_DOkGo}zMx|w(-StE5R@j?-$2jK@<N)q8?N<+iS#<?xlyd?=s{WHPA;j_|abHg1FAFydov<AfeV=@9o2j8*pz!KN%Fwi(22TSky@Q-p*L-F;bbJBjOv)t4h#77tBM0L&<BCcDsA3fcRXCPmY;7-l>p}RxHsgq$x8JmwBiMY854bEhpDaAk<oEkA~MNQamEvr;qTj}wzeIX%9;4>!~ma`jX>c&4ktRLI+o5xArHt`zQ8DP991qC0K+2)!({XmlMq%0(x3Po0`36*=^Qfq|+1S-3QH~HlG<XMc``lZ9_WyXQYHnX=$lGQs46Vu0KUI;Xok(F+Bz(J0<mIZtrksH)?Hz5%ls}6WoYrvzJiNN0ZypF)T6G=da0hSxtLFaL-F(}|hO=s>D2_tPQ@vZ%Ut-abgAv|ci88(fZVBm14@gmOWIQjoMNrXI{LN6DnAwq(H%tfbG1e+yYq&c%^V*`78oxmk>NMh~504gr27C_KEC$`K&!MhYFoiJ$65nCS0Csgh0=k(b;H`D%8KiN{{#x_C>PvSCrE^nKo=L1DOl0Y=&ME5ioVa<bdj}A(3&o{+yxP~{pL?Iq;@_w@W0<TaD;K)&KmJxnO(x3c-tf9ivP;H2vbNKHd*BFuH<04ZlFhnl+)F!TL@*~R?bu|M7>|bb@<g!#9tA%xL=5GUw9-EP@CLx@{<4t<U?yT<(Jo{c{@W!(CtbTK#DSPj#qad&I&YYXTa@@=gBqGQGW7qNS6cB?3AC4&q@cp2195=5+knX9tcfBq6&w~9fLlbmq7dTOa;lMYi>I2yiU@z~|&z5w!$QvRzLx-^GVz$(ls!@9E-&6oDuh2(yd?B5l7HG_230B_CdU)~cUR-}z5pNByit&~b8vRD%`6S^K^(fh&AMKP<w+B{kqqs+SeB!&Jq!bA2T80&2uOLr^n%kgUZvCtIR*6I1BY4&H3lm4>`WDm#vAJ7IPyNHj)*KxtONhuU09xIG+xx&V;OwUj!|ydelnSGK1gsbHl;ek89~vTu!onm)f~K8Un2tE6VGP@+U6Pdm55VU!n~FRx3gVg)%*Qj7hbb(av9_w07gK8GzM+B2_Egaqb1wWa#J%z{*%hBJ;G`RrIm-n`Rmr3tR!ZG4RmoSXGF)R%;tyh~eES8ZSTiU}7;xXsa|sGf32_ymuFOOHNy-|dzQO~BM{I##<n|R=ZSLlP1ZpYz#PxDoWBhuS0#(K9US6b3k0?Mlb4}{)M${r>Ls=D72_Eody0PVX=Uxgba()5qBZrKe-S*J<y%VjJP3mcnV}`iLhoa8eb>}XLKbYYXLS~sUnKs<2H;y#720j(S?lo`%y!D_RPA?448J(-PIohFPP1^bcVNMZgNY!#xGb=`2w24zd{1vL@lMXU+5ebx?)lY*p{Sds;j?L;r14e+ceMlY(ORMoFJ#EE*6xJ8>*Ra4<3>5cn`keD20SEuFoR?aJm~?3iXWi~v(DukHMycYpN~}h=`<KEllFc+$U^1aVRTZO+K7X-O`(akd2mR8%3;zVoAy49z$5*428o08rkq5w3Bu?~}SRw8}cjKl5b0{|}^sy`DEBY%bs{xXO;Sa&XC+LvGdRg7Y$Nu#2D4X>Js6R;_yIUx60-p@*yj`9m?DW6UV=%Z=&$gyX>8{r@?G7er1z_@#;++L)yi%7cXeL@2M^)QoBNMnBYY~)%o3DF3;~BUxVjhm@Wa=9k$76d{KjyY!8A~f>(5_I@JWnn@{OTSiKUy|QgE34uA7=}8iazMi>9Hxb_X&@3pJew`catFfNY@yF40YX@mvk`r&4{e*ip7zKOwJ18zsu6fEp00=&N#`-H~WsVOE`n86M{H<Y2WrCh%FB=c&t+G`?L+(b`B{m)f9;==T`A`QO44|FRQeKKOafXAa=otlXvsXE**(lZ_TH?0m5d#7<w&+Q?NhwZlXdLnedf8avSq{G(P2VVywK-jJGyAmEkF93zwrv%7NThvT!4dKx6xMPL={f@Gv<^e4R*~Ki6|p8QfxGU!+ua*@j89w$?Hda?%<Xo!BD-;Hk$2b>nEI|8^m}o)Ox6Em!JO_^A5r2FO*$?}i+74OoGMqc{(nFmk~;sI5%;^)dr?N-wN-mY6bN1b)P|pb&3Bh$G(O0C*~QQA|-46!%j<?&0ga0)0N-y3#gM8yw%57z>6VVclyp_McJJhA})v_n5cV48$}EEoSTUo)?{}9bKFk3PO%&ZWAfA<IlMeLmQS;l;y-Ud3Z`@5LaX&qH*9Q<Ku3c_=r6#$&#?cDHIirkQ(*R=p%v_39+)F?QGD|svsLu3^)|R%dBT1k<<=YumcGe;DrsYw~`Qu?aBx<FBbVrm$wq6g(1)fSSZ?IW3?AWP(&wXh8x4$@EDrh5%JxRhK8h>>ww;K(ezh+f?o$?3N+8<N-EDnAkzI<UG7aca4thxf1vZtIqGN^?D`{n#If;0TWTLdbaCxLAJaba!s~G}nuK|F9<+7|sMZpmg}&{XzxcI#$RDKZ?=vfz6{kHOd8LHu7C8<DuIGKxGPzDh;4oS>xHI1wpp<DGP;u|n7=Q=<+$^Cd&)F(Dgn88PgukPP(upvQiJ2DeYvv!oC9%oWXF$?}Z>!YNDWt5%2o|HAMKin!=B?;5Z0s;`VTE;N5~Yz30UV$Bt5K_m61>#EtfpG56J3{9Ii5|n8Ad?=e1h}+mRln@_cyfZ=;nwrcJn#S@QL6pbxZQ;dmG?O^<TO75WahAoqG<eb{7*Y%-8=%uJqfd1MS}>20*Bu*B0F6P5P(@6?~E^IEy*pcnBHYV1eVuTjD-SKdHaXXPJhT6}x*2hW1L05~%~>@j&E=Rr(1zd>L>V^6+z8>rM3B*33O&?{6nPjcB{eCZs|K$sH3UFVqT=|F*S<3VP35gmdc)fbRq})I;ORJH3DoAjNn`AxMARAyJloOCV?RB?*?!0hf%iUvTqiXFzEO2d?6{g-F-LWdnE}5}sZew*)U5N@rM>OK|xCXG;ZuxIj^_PeTWKEXWaE2X7sOxPD^gD7$YF33fMZcO>Jzh;g}(u)#aeWu6183SN|%hkK27d2^7msQ}UsPeeo@t$JUwrEM#q<Vp94Ik9U?IT(E=dvokJwQ%JXM|A1onH4R6j6_h{@f;*<ef;l*^mSVIUZgUskjCm^HX=LSzR}Z~7CjBtN>p!)4~3A6J5l_q^rFsv`00|WBkT|5&k#N((!r3c=D~ky?M|F#s?zBrzC;#&20#lK?Gi%M`&}i@VA9;e5w5U57>kU)6$1mu^0Z25IV6LKM;vUOW8;QedzO~a2$H=gtmBYBOB7Rznz=mt?1u`{`Y{ww8MT4E`@pciqJG4oaFDG_=cMhZpWX}W+dyX6?B@=&7UdkkHK_yy;s(A<Ep_J+GRCs~I@w!SY2<dpP(bGHSASrKOj{eMu+-l>XmN3M&V7&<E@!?SWe+0)uht%HKYkINhhNJ2__7m%T~x;5k$k0F?(WirQU?il(qvhH)@H6=88kz<76wh55Y>M1KqOhQ7I!IbN&Qr-fd4<~+Kd})R^b90fh)LW+n6Of#elml7oKgVbYwk5@=tE74FRE8T{^7ibWI4O@ClEk5vqH~T=(4{0H~cgns3-i4I1=@^@T+=$1)>I(5ZU;sF^SbgKbTbGxKPzH6sX1u4i*!EhiVGVW}mwAk0Hb6W}nYZMy^B8CX@6%0n=oBVbjZDu9Gglp1!v%&%*bBGN$-TEA&xM}5m|SWdWqoPU)fO>lqHrvb1<7xDKorPx2gLhGd=Md3cPQ?h9R)A;3?2-I5JgaU<`|5&t@ot97R8PD3nC(lDN8A;z>E@=W9>0ibv%i5T#N6T$wR!SF#3b<(pNaF_*2eiuo51%&eCTj{3M5<TOnYEIs<j%cQ8%01KWpp<b&fA6jylOoxL>J{!q<4SqN{{Qd?FjEsY7VqrRPq4pHo)314VLa?5&$hB2cW*T-zxNh)J?jSZX|A!)4$2=ZCA>Ac8%$@`Dqi&<OY6EMy%hNpRIMEvnA|q#(+~tkjU-Qrq>78D^pv+AllQT+7ZR6y6mWmVg^raPcMN0Ga0CdpAOpT6@uXkW^3w%5H#B^49=Vp5>YKpHR27H)1Zp1i3U~67Qy=v-X$|hs-p*G-OfgtO%Cx}T6(?4HUNuW#a`Wx|4nDt9Wf7hYE9a3pK9bw0EeG`Gu)buEbLEyu!A;p25>wN>qgdvIC;&d1WCoiBHWmkA^2A-63Ii-OQgUyK%$&_op&+m&O0h=ShnwwmQ2%M(p#1`eY`hfiaaSlQV%Mw)~Jlx&TgD2tcTB!4$x<HEo77el@0U_Jp0cBiZiC2Jmgp=D}BDXuHiH$EC)^56i)?xr9*xh|AGC7ZM9f?5W<!Se2$6R<3(#U5<CgkZtos{56&waHGr5p_u8q$3HdiZ8|2i98-JD%pQCPURwr%piA1FWakh4$&Rq`?%fQLM_No+*E>&aaWmH-9I<kei-Xf}qWYf?VD8@XO^=6cB+#`DvG&xK9FzZECspyaMFB9TUL+MNUwg6{kt_(6vtBNW`Jpjd!3}ajcBme_?l9(Dq0CC$K{Qv*I8^?bA6P(&C*eQC)810x3&ro-N&Fp1ksHpum^L(!(9SMd;nIUL~X?l}e$|O@}6H3w<%4MOd3RFc2rvaM*fdRT695x;%q#L0Q>+z3}6m5>0wi^n~DPiUXGkK1OLM`_M{$+uA`O4>q<pP3?=%d={F;VrvwT#uoOw5d8r9sn7G#dq!xuFZD1I1$4l;(tVvu%1jnr(&CC<tTjE(6zxFAdAC>LAo)GLq?0EQsYjb+^pKX5+R~+12Hym|2<|nK^APoA;B_o)jtL2t_Wl$~fzYMuNOg2(wc6x@%6A;O}A(#oVTmhMkzSs&8Rs5yDxMve9($e7fjOG3(s+q)gBjSs<k_1*^2rr0D46(ibM06N<)e^r`cs!nn9g7nQ?sm5s8@qw4w4o-%VinRRp0w5l*0+03jKMRVumLQ@R8C<-H(W+uF_#kM&fY`Qoejz<OHa6R1!Z6k8K*=#bZtO}u;Q3g|DVy3DjX?Eu<!2z|;a}n*aad7yTH`1<Fu?s_+ZD~`}Dq8f>GAP({@o+GnxqU8lixA8&p>$`4%ikQKhv-Q~(zOy|2P){&HX{kf+|0Slna-1Feu&UOIUhtNpuj;if`inv9$96vU~5^OV2GGzh4b)9l%8Nj0k2oGcPL+3TZQ4!C-IF`M@Q>Bv>u%Y3bh{P-)?b08Y(;11NgA8kQGdD6{Ldgh#Vb0Jp6AcxaDH^<9<uyuk6f-<%r{yU|@Q5ZH5uKQ9h?~>U1XOR<rh_Yg#NUQBLW+V-g9ZpdL;g7px01$WXl?z|?wjk&gT1kf~!`H;~qPOCEetIwgTNa7YX0Wpwwiy#uX-O&v@VQAt^}_xP-qj)bXj29Us9mx)~-oSPUB+D0U4bDf(Wi<Q_lpaB@Q?a~Sm8$}XGQ#GT~ZnWFB?dNUl+x9j+vg3R2+ni`9&^7!%u5!D@QbrIZtM5q~gstZv(d`&f(G|+)S2D%@$>XY&P@NBuXhrvIk!$KLGcqVSxyGa&x45!PlYFq6KB(sVwZl32Pf|zhmN6oMv*QDV;YNWMc^laGb_+(i%@F}1)xWMUy%%nOi11%}OSry8aiauA;#zBamyCJ#=u)b;CEwvj%3wo}eh(_-*PYk)s$)qSos4Tc5{Xt-w6n^gbtl3eb)eTI9>cH<N!qYjqtT599VWUps@NkjzA7~-?;YS&=`ezU>av!*=$cusl3tEfR(UJ4eaO)xLjI|9>oAEjE!>RQRkn2h$}PwO3{>!UK4DvkaN~MQDn#`0y+}64=wBw?-JygWC4@+SA4zNyW&5Hv0R#d9(Rrj=_6~_i`eXn7fcyD3<Q!vk>oBg25fXjd-75~|pZ;C&m8(&x`cDrbkv~Go&nNbk!1W2FwcRGX=R6p9^xocWz-P|6yB?F$fbsK*&#+&<e~c%(t0;K+7j;0v4F2@Ja|{<;L<rf{<3CG>rnXi?cYd%jOaU$DMN`*Mjohy<RYZiSf|8QfKAfg=5bd|_@1k)vE)ahIem<GoE8{Ga`nzrwzT^TI-tyNFH7050|2upgv48KA^hxVPi-P9n(Sw(PV}2+%g$Q7l{8B<BxMVd-{TSiYN$SzBZpmfjx8hHD;NE-TTduOBXK;Nre|~M3*-cf6sw(uS4j{gW%I!&jsFKzxe(`w#)SSB4BMW7398r6e2JuM7On>Uwmswc`$z~SGL`k$8{Jd2)$iK;-ijzdsGNwnRF<8aac6TFfR%pe95h;Qu1RVpJve`Sy#<<;Av5S(R$>h`Incf4Mp(M)8aFjqQVI~}|i=9%bZ<0`2O>tDcBTk*3uwR1s0PV+|C0q)ZbVVG%3Upmup9^-)iHh>>gA|J-j)$M3nW$)@kE<FW;*Sdq!#)#=pa_eq-PUcd*EuM1Y<0BwRPEN=c<=K8mInE9LpwzQN&@44QPH=|4bk-pLNt|5wj6qnv9g|XpbY@r+}POQAOXL#kpm^wlaRxyF5d2EyQ&D)aZ)Dy5{%9KkaZG-COBwDn+Vg>?Fb}N50sLDnb4Tl^3y{CmQPRpY+$L{(aV903OhrUl2yrv?+3I02)Q%Q6vp^fv}TsM{*%rxU;jGv<yMyx<%>mZ`ozHkgoQr|2Z^8GVnJ9q4}P)Rn`1|by_U4a@io3XHu+2n4DZjSe4lj|&BNm2zdFTo^}Q)4@q_FvktoGDhI||5M#WGaCT0hZkfG<OM0$sB1O#(102CG?5QyX9csL%;vKUbN0rX(UkVz1P3Pa}rxfGRQJcJnu5P<*+2oMYg8v-~DAjh7p|03)Qb};3C(RlC+p{n17pkh?g5y<VoFl;8_WHwq-^#3&mj#cNof*|cK&!>BUI43NDiZy3S8LS!-qlDSKmINR;;FDfqe}I+>BNYAn*%H5Oad~v_y2OIUN>0WvSuvJEr88;g`5Wm5#IHUl2(WF>uZoP{a*bEf7J=Tl^**U|OIeMinli2*L+xO|vWrsGfYou}+<Fx~_*q~ksdUNW$(j;4V-jy(26nZdS9S8fh3EQV#oe!5nvuIKRAQ*iPzcwl4fi8XqaTd>#5q(Yz$&v9ZS`|!c_eJ0;d>WLbZd<h?FmaU#`-laR+)(k!~L_i<L7YRbMBzYUyut;AN3&<O3Gk*kz)dHJr`41yW2Bb*=4)lo*X3U(i|!9xpeCD5*Up?P6(Jyb<-e+`cG<P$x(OblSC||F+)BREx(2Q%4B?>$(yLhn3A4_id$QqK1F*`iz7H-dBPV{z%hL`gUBAnuCC*g2enh_#0zzb13J9eq$E0FhdRjxUdYec7DU+W0=4~|1YPdQ#7W>WehU0P&~}X`+kt0g>{58GjNYtH2xUWk%7wK@bJI@X(wm@y+C5D=cwEw-35&grpG{L^V}rAdCvK#=n2wP6aYeLKkV#B~PJa?}47fkygL`+*q)MPPD6z8++A}-&9Y=>NDHC17&}XU~`)hbn)F<~9k|Xp1=aR;Rw(=gcqV7E-N;m6<duK@|=Ne0yKEXFM#E}2(*n4eCno=skxT?7=t#QX^TH+o9ZveB=r)VJT19~APR?y+AX=&V%@YFRi!iK>VR(T_F{caBT#f*FA4{e*H118bNFwgH$+YJviI60BI6BtXoJ?dtW4`2;_4eg_RO=A6D^rEstqD4ErxFlZB764+g(iXa&TGZUVAcAuPe6=rtlO{@P#?=#N{a^`G`?!2oQhc+HpW7x@*M8KfQmwUfnKLAnsEoGi!g{v8*tb|BbOwWn%ckQd)EiYBGXz$XkqB$feQ$_Dk(1)V(OF}5LRenC0Q&GctGhyz1s0(@mQF&sZyS<n3jG~4Yz%uflo(?Iw5%<T1N~es={@*Gz=Wd*ML0YQXVlToTMd_Vydvf%eQca$Z$HUfKsu!d2`1kdyZ<;{ku+3{AHxYxChd5lE)Gr6<m4uMKS>%xA&mYVAz7M%UsBKTRYDrenG?AxC+TX!Pf(r&XJVWeo9lIAj0An6lN^|?I9G?sn<V2;%fMT8d02+EX*#<%JG!y$Ne^fcS23Fc4Z*k=2Lm+3!jw3TiGSe)6NLOA|9?}eQN_anT0n+S_yTmRebl;NF<Hx<Sqwm6g|@5km54en$h(UdWv7;s<&+V?XA@ZFlK!_Vm!#T$AtF&~$Sc#8j(Q@xLIeaJ_gTd<zH&K<3$QTVGA;GYdA;@Q=~4>fO5?l91KcT}bkXYk;fBDw9ORliRoJ=<c$m2(q7-11!JR4E>PJ`5d8*<x8?Kkv>><sw*tKSy$+;yUjo8$dK{Q?hKS*uD53z|a0tQ!!_nc)DrYm)$y+SIKW$byIBtz5gQr==ze>XLUT35Ek8S>t^L2jN=NBUziP%}9C3j_Gt1yHrol<1!t$%AS@ssS4DXrwnq)=kMTBg`FQVLuWiKP~Vo`}P=Z36cqw`t(4mxGku<3I;feSQ|qX2vwHsH}h<HG3=nz@LigDHbFmRs~%+`h`dx+(tg>I<}G48dRWrh4~goIcx-N{a1?>g_pBaT<4S8@ke6g3FkQq}O>HGbz>cCRnpK97N!d|Ik6U5Xmjaywh!yNp8qXvL1}6}|E*sRhNLBr!#qOEYM3Pd0+OQYKQWp628eh;;u8q*=^Pspp(i#)bHh$gEKFg(d$Gl5{^o_!!MMJN^5^5?WyuC>nLd(cv;+sT7k_co5GdzfPY5YXI>U<2F_Y0Kyc-Y`ZO8XF!Go+zJ^(-zl1J<%MAf_TK#zGSVhUVYD_E>zFF_Ydcxrq#d4ZpiXXL;X!*uf&o4_AE`Qz%P7ei`JI6@nAwJMJ2)8#%hOMl_)avlB5ip#rd_A~dy9X4Dsoqu~Bdv3Hq`F(5Q^C>9nw%01k%Fo?NEm5n`<pPVenalo2Ztt}Uk5iAw-w#%pP!`2cF3U8OUg38_~N2Hu8Md5VrZgoYYnNfNN@o<ORcKLn_Mlz&}7v;`917?CkuxBUaUx<!lB4{lnjm0YN!n7veGAON*EtsCxIQmH++J-KaUsC^{AsUTV8}6?N>sWI?3N`szHvY}&E>^hs-x4GDYgH%2;yI87t-sSrRcBoYxRgZA>NekSSvBH}i#)WocxUl+W{^^U$H!i=4&jH3FT>m`ft<#XVvUidUGMSxxJ!|#D>-pN2&*y7*DR`yCzC~07_t;)>@&d9js`!<v?d;fnCM3maba-WlRy;4XEL~LypZU}l%tXJO(}3Y%d@1EA?r7zjEV2hL7X@`5ASiL@t!=i+)@SkK)di#e;7FTf5m#qaS&bww=mxfjde9vk|`)3t%&`>goiuEKh}GBUHE%hksheWQE4(B3DPfX$-oiRy&m&5UH6Z^>{aGI4+hF@2NBQL<T@5K<VAyiPa#BvQktBzXQrF$9k^NzWTbOPOd#>DZ3B`ou?r@ZRjm*d5asy&p20<zQV<F?D~)flnr%_+7*>wqHS>QySpkk5@D={HW6khV<w=T-WPlwTAL=k{d&0|qtixB6K<@y=(A7?k@AB{yw67vW9%tMDX}1+0q?7Qcf%-3Sr&o=YiQ}Tux?|y&0hqHKu=wOskg}5mb(NqrH?Q+HZb&tSVGH$~QTp9J?=zb`Con61o~gd6o7&jCugF0MyO=J~s$D|JtoY%D1o5A}0CU;z#G0PBq|Z<H5s3N^2Eu)1I)qIlG|K@Yj=98IUJeM=sKzu@g|xfY&r2jG>R{&W#b+yP4*af+ZSluUi~5<`!K?pi5LW@-Q49W9RKMs;Ih?F6P-S&W6y51t@99-8BA_v1)}VUK5h(1nkMW)(9ZULemM7?L(P2e|+p=3_ZC=n0^CE8484Kv)>b8`=xf-<$)v|}D$K#V2*qU&INt8w@Wnu7Uu@VX56=D%$&G8FYH3K~D4!#z`w%t}7$2Cj$w+=jr)C?>~NT1W~I{jIo5ra3f-T6{a3>Q))XRH)v%Q`00F_|*Y)hRxN%Hf_(*r<+t$OhoZsY9{oWM!$bEMuH|BRIp80ojj&&h^U~n4E4>gd>SFksV>d9xz@76+olNCu_eM`_i<em0<NVW7p4f%`i(dE#dB{q7EAx+(0xAUZpVZMM^`2qzpi|_B2v8uCh7AO4o;K5Ek#XllZcvf-@cySPNB<0%A(0aIgmo*^T8C<OAR55N>ih!+2EhL-i;0t5U0ibKBi+Qx3AqNSOOIn%!dUa|R)b>)5Ty3_sv8rJ~9n6n_Fc)3&qeVRQn7Oa85)GkH0&C|p}NIdTYG<G-4ux6x<C<}~Y_MotQagoH;7BG>UeP#=*PqNm+oKBZ@#@yZ0OrIV`5#nEzsgUk=(Iy(`#O%h~V+KUJeGuj&s5cp3*hd8NiQUUjNShg{PV>$$;n0B9{vo&O>o0`{xwOha<0o(}XtfZDIdlt^4M9nU{_468Gh4@ks?kv2OnR+S$C^ab}>*bZ7II(aCqSPK@*aty1CS_C<u<X8LQxE|r(tW~VhCQpC_RS=W#Y1-cM~O{GZDn1*XH-FY-T*pA84luN23IpcPM1Tn>P!04dCFJS=OhW=`eK$-OJYUw4$;H=1>V14g-J{IXbHj-{2{wS$BT`jo=8m>fO09OdfU7Ne>FvTpmu_<{n#K*(hqDw)}6!-68eu^;X_OzJ#|4L^nQX|9iT&6xdSGW#-z@Q8GXkf<%17024*Jo#l|_xG|KQ7Y;twc&AD+KbLr|GfYevh@nPw*J`pu6tJ}{Bv5?Q=V)MQ{T6Y^YZGSw6P%%i<b;3IZ#4?J|cQ6kI1$;D`<$d!TE|lx#;ZKa-7GA`9n4_cf#?ChgiumV>$k@wNm0r@Rg1dyN{GyCYNJ#*wrXDBh^IzdqcjFLSqB*rR=gP;DL%c1-y;bMisX68*22*7lU~5_@ZTOG+19^N?6JN_UZdBzAS7vH(oeV(>wwoPEdDG*ijO<Y_v8HUcY2z!CDcax|Q3=@leRjwa5iVPnL}T8c{<&hrRI^dTExMafZ|3O@zEVwbEwkY#8Er)!SES+V;h2r}7}5%yA<@uuIP#xm?69Zed8M@O1LQf&wmYQy2)YxDmN`JWG@v_Z7JZi2Aj_^lE_vx2V^JSFmfwKP7`I>UTdZ8JBJ~U>)`@^Ph{=$42^ZcPBca_yb$(ZdR-M!iewBXFCev8Jcu#*jUX$`5nA8V&tm;I=#VJ;<+dz256-ZmosS?Hv==cL(#Cgtg%z$DeF1T`lMFW8ENb6bUaC%gGkk%1I>nTwvLj8R6E4|-jUJz-y$bt~m`$Pkne?f=u>-0l8GOdnfJ7yjzH{a#tNa%{3ouyA4YEaIvI8gln3H1-0!EhCBF1)C;Lrg2dBnzvjWWy|JP)j;3yl|^uN~e8}0EcbidYhLcv~T6>JbbE*!&?~B0Fu*q>XBYxat-iO8CaZH=W)JQ29SRY^c)1-i&1lfn-F035Za|->#{P;Gsr=W7Cv1h#hjP19?Xf0EUJri@8MFN*-DxNMHlMCSL;rQ+&r}R^wq_b0GnZ!_C(S*4A>6@^cRo$m7pD|3mR6*LNn^j1I;U5QO=h}-NOd{PT(AMlM0!C@k(7sqw!v;!Y&_85k`)7?`KuSlq8zyc#{@R-ZCj9j|2jbqn5LpQe7&AXnp=Xr&?Cm;p6H<g?*LF>*y6+?n+<5&Rx>W*QS#<9^-IOSw*GNvS>w<GaUe%r=EjCXHzRcRsH>^e{MP{Wk!Ws*4#}o+5(7ADm5y`W&21Zz@ftm9;lw*0L8#LOycga<0T^OglM0c#&jh&sg}%ZKkdP0#<?a@KGTf&DVcOaJKHpKzsvf(_z($C)-%5UzctKO)XAYAc=k7Oi={M*ptn7;U8lzcv#W<|=Kex671QxUGJpwe!n>#lgWzga9Y<O^IRZ(W$)GrCKk~t^gai^e&%mfw^SeJNK0q!KOR5v}iLt%dFZi)|sVl(2QV@y+G{ZMKdHUH;(|xhJGj`^FfQ@GKU8svkOD)rf*qs=TXK`wSCRy4UfX;1NC0UG!;@-OM8HN;(FbTiOtnA=|hjLlT3E*=jYPpzZZVx5IBs`Z|(AS}r+a(aKUf!1%??D5yXS%+2yu2*)t1pxSInaJ2$K_TL$^sPCMD9Mr8xHZdWwh{k!?+e3@N6t*VWX$$yaS1x>ZEl;Q((dkc<N-E7iyZ$J5l-ue&h@0Ilu&?KtG~Ge)sZ3uiW|Zd&=e<`=pCWlXi>P&<+)qc|fC9?ciT{3qY|<>P9>vo+=yc#jL~JS5e}uQ{tj3Z;JEkCDgb{#;+9*7|b?hV{_2_0p4?J-zboW6t`us>yQ8oRCYKmpAj_Tt$&r@YFBA`R8rSVmi5IS2V~#+_^5!kfgVoCybjP`ICci5gD299(=&s`gh|}eDR|fc8lzgtS&jC3i48D@3E~FZKm@+aLeM^yQ1Cb`Mm36nio55P5T6EmCujHE_@VD}SPTP>gDQk%6<p<EJ=l``pE$_<+LD~_hyCUpWb@X703wQ#XxA)>zcQLl^kGLehHk3|&__#tE>)6G@5|?svG|gV|ERS`gAjr`Fbn510v$C$zJK2yZOj&Bx}S`E7%&GNE@2@xHfZ-u7Qz!Yj)W7Y231Q}R?3ZE$+jiFeN+xgRV)M-X&UXdxq<rzU~s9#oMH8G0kzpbeu0~8&E=Vx1b{b^<?TWVPKpbGc8wB3a9DM~f)|!a?~08%d?*P5ryr5oI8DZ<n0Dn2%Wa_SQa}WOn@sWz>qYZ=Df>w<ghUX)(mYQ+sbQ=TU#Zw5G7iWHA42x?uR@>Q3w<TkB$!y3uwa7R5MZxcrHn9hF>?I!pU8T{Y}RA27~Wr{$bXS(X*Fu$0n^gKIT`6V(p*|D0@b%bZNeyVyJUpBgrka!;Dr3O5FytKVVnA8WoFk0;tENN3ZyL-nS%=VxcPWj&xw|b+J*6dk;*DzhSmgwC27a8D6qdE%C^wh!l&#B@_p|Rq#~zBZq`wKc3i%%K$RpOEaD~`I+Ry(DkGVKuYwdR`OaH`&Xm<kH@&tAoeU#_h<JpiIG=9~Ew5O!4zS=DxJaacATl@(9_ElxHrtK^LUpVD=4A-zq)Pdjv-IL%`RGV|Gv$utS%;+s3Pd=nsEdk*TFHkv6qjE4I5pk9xYdtSvSFyLZ$4oa2--35kThY;xv(fzkpMiX2!?YFL~g~ZbjHHAW*-Lc4z59)o5L`SF%@>7YSJ=XnBo{<<-FO6NC)1DB7hOETAw5(MScg^je#?<1NIr@$1v0=Gk7a?LYBtys?-3#K<DxsUgUM-@Wr}<Xdn~<n2id%;q6)whiV@P2gckXBOprB;$vcx$*`c`VS(0JAcf!`>|WuB@sTg)jFIqU1foOis#8NL!02^VSL+#kCGAl*NwS6)OCvH__&O7nfGCraQOs)G_nKURoJc7Q*5%}E7FuK!<24FX+aI|vf}-m6OknJ>q$YoTd8@V4Tm*5gwxigtrG=j^VOtTrL8xKGrT~)the62EEK60*E9V;$rR*qtSJgPNvUJX^>kSgGRTC`V1<67wGd%mQPYF3t>^yTMEn(C9<ge(-IqHez)W!VC*PHlP=qyPNKz{zW8%gk1B@N_N3B9D8QKH0quQ$97Yn(Gw6<2Rso8|_X%6k~DYM)SbHieVDZqDXiR&Ub^jge&nyxKhjd(`@y_v!UU2;B<RKMV(q<8GLX9IFu&lwR^`0BR9Q>{a6`{SwDkzyHqjOaH)fhkTrwSK8c&rZdVoNvfn%GXkh?a&CyBP8zU&f9bVMKoYXge$aPFK23}nMGp^PQYVMygNh^s5}ezQS2;nfwjC4^mV};GZAgLo94)##6MtrcoepgI>{r^SQfKMw_|t#8N|Yr4mx<<vaZjc6j;K8D&m{zBFD=~&-76*-_npf29j>+V6xOjwq79P(@{MwG&hfB>OgwGJF@k7=4>B2FPVczK4?E=7_z}1^h#aX?Qm1ZIwP5dec`BFge)BWg4Z4`=_}a$(FD&qP$B=Zp5n&WDDWNmxhtU(fEaL-ifov{ZXgHkll9Cb5<s~A~X7^*YtF^^&vO`m>7=`3a2D1&x79WdI9-zL3#9m}4GE9QP1Lq2F`5~WLU%G1^-_nrb=c>nkqrg#$@p`nN2r$O#oi9FRCAX!xcU<*n4sXVc2g=6Zuh>8Uk9z5N)aqNu+2M2?F+V$$!*9^n28pZA)_u0CUMXBjrHY!jvLa{&Dt}#rg9}E)LRn>)Ou`NmV|76}{!xekpoMwW*%|r1DOz+0gArvm@xzBq4U-MA+?n@ov-l;j=R8IE$hWe*G`!)twa3R4LKM~r&~~&lZkRn;h-YjIb;Yb|$4=EOk}aSt7bXu0t0fv)_fELS%8yuyunY)7bBV~vbK}siR`KDf80a=PPze?)B(3|K2}5iUIycrC3ZkDEwdUi?DQwe(@y5vxj|l4-Qq?8<Mv)&fEW`2^s?#uV#go;rpkz0SG1UDwOG%IDhOfVQGrYBej9tS>px{7(e-9e=3eDT@NEuh82Wr10l(!a|_e=XbWv_PXarnbp`*jW9UB(l<&!2c>ZK}nT*Eo4}!Xa?>cnqaEpE7kGxeywtI0EiJ(25s!57)PbSplf@sDNkfjEZ^j>dDNcYxGQ>n=ZgPkXzFSJYknbcE=;ob1fp750O;n<R(~x2r7HIpj|>Ty_m`LDS$>DZv+nf`^G<$B_|#fgE7ziz-<Y<U)AioBVm8M5NNAj8#j$WmAv@FU`G5T{u=o|dC9C_%5D|#w(Vp?$nnO@!_-D{XcJZ|n=r}XS1;zaXm>*VE7X+*?aidvxq;Oa&8SVYZ7ENa;rPf{ub&;+VieDX8!=tJ6l}H7$##$sEx+Y&X}vcisP5C$X<}(>Ez3RnBG*UrVOc+UqN8gct{j77H)xS&VCZ7r$B8DM(2HA6F3f72>nNMRp{`r%8)(c>41ii`cixwqE!~<1z@&g>DzACQ;JXDRHJWX|{DILOXk9!4;oprCKQNKeb=i>L(X@D)N(v@@8;|f^P7^({xh^Qh+N{Fuji}Nvk1dYnzRJv1aQuiJnXj19Q{g4lhpmJQ`Y#QK`3JX?;?05cI`ME8LV%uA5p3T!ad5YF!H+c*FI9K}cZw{%Z?N2GDhG5${2CH5cvWt^-CM)lh#UXmhHOgP{3k(d=f@KuqAz-wQfbAM5Y$BKMB%S5#P@+~NvCEElc5TMsD+C|zPO$+I9ZJ_mo>GjyCbjpw(%vB2J|zk*QpVmECp+jRxd0JBt*J8m84HtH4_hI3HARQP9wRA+){hLxYN{}PdKeUGip&HrH){yL#(E%q6+5$BJ2#CHu^V#{haf!JFVdHgbvhm(mXqcDhFNp=8%OD@p`24&bW%sf!tmYbz=b9<7>0lgh_6iesx<DQV`A^I^jU=*z$g;j$(G^a|<=)Y5LiyBl_)>FypTRG>)KQT2tIQp5#WT*+@pqdbyNFbcOy%Qc&L}n~S&I1SHjhN8{5jhpWWuJq#Vu`Pb)6hR$BVk>5rXYS9-VCmc#A`<~6zcC8p`bx=PRtxrB{c0j`EUY!ZufXW<!^9xTA^#mo=g?3)5GieG_F<dS19vy_92b6C-+=UmMJf%6Dln!4kh*Hk&@t``+=v1Ii43OY5B4t5MMYx$l?qubv0CIv%NPb2l;oPO-3}Vs@tIUq4g{5<F2Ef+U#mbVV#p(1Wr2^%<hcd&DWe=|c9%^FiDSKx)FzNcNI5@2<MwhMvlaM<lHIujj^#NR4rDNu&%~iioI@EdL<<}`DD`4Y*n_`F~s$$YD)wQp}38tC$$K|XHC+}GqW;+&_O4n~{IaME<>i@Bzp28?^#Tur<z;|*b!X-JH2(^yT__;%y+U>_qZ}Tj-7f8is*k=RVb}XB@0b0bSd;$$HC~@5-9SZ7~t>jv}*TL?L@rR8u!C!Q+bA)<|Pu8BZb5v^)aoyt!vYXj|4joIKv1@MK5{d>C8G(ti#r5Xw{fSu5k-03UZ583u*Yr-dCtw`$Kx>vw<H;RH1a?nKl1Jxhe$*a{;qp4<HYuA7fAbu5nvA@0Mz$K8j4%>*=@xsuWzysXlr;RfjCGY`e7D=eqUBV9@!l~^EOBw(?HgX!U9bdo3~(&9Z6$mlq=hAH{>SZbO`9cJR?<#V6Rn}M$JMvJ_5wG7otf#MJ$rS8nV#hyY#EB{vDpZ3n6wWHgB-08$p38v@yns7A)_DAn1<7FWsvTJqRCpIkI=zJEVnLvgEB@FYfKEPk|rxVl=Rs8VVN1C_bl40EB);1aN>UHL3>Y(PFFYI<{Er9V%{p-@dQf95F(|6pX<^@KLy2?JrrM;&GAIXpzR>Q_hs``)3{8|BtQy&5@lw=q|?EzlkPhvsur}E&j`ZwFqd){6z5ISk^zWPS)3^tDOj@?ClB}lHTNx|w-rca#>UT&Tmfc_$gXei>!>?*JSo9)Hgc$z!@#f8BqS8DiY39HDw!-)!6=z4s7$$7g?4PnzK|$3*iUd5ZVCza?3toMcO$Zm=b=H1t))uZGq=J-u)3?uWP)>3Ws+SdJ2zADRgR!kzWZiESlgK&_jn1#SSDrz+cT7S>%=BnQ3ElFXatHk=&Z@Q?{PVsc^xNug)?;0!Mq*m4V1>;EfYv?W0rUNP9sSt#~VRoE;uyjXK_RuU2Ghxx~5=ku!EQmS2Sx+;Bn+7z(48HnpWTz+(OZesV71sQ!o?Sak9)JavXN(Fw<tfU<xdGVi$h4L@#?bQECk(7oAi(7j!f2e!OloD7n#~04pHAZRQK(K}$l!@atPVW{O;dU*r9L?F9}_7F$y)>VBL|i$65Eur&_ClbjSY%c3L?QzCj1qMq3VtW9#jd9~`wT%98*SEFUMS$Q65JY3b-2qoGet_%JgXGRWA?;yn#4C;;PIO!d$6bTF}#egC<YQLA^RXA!KCsxgX<8R?qXfwtKySy<WPSMfVD&4WL+p)n>y~9<ofp7vb;IMxXQ%rZH;E;<YFQxZ|h_W>Z&i2qgIU7sl<ea(z-B!xKIeLh)GNV*(?Hy{b^>7k*h4@ve`X(i6<E$vz^h3h8BWX!p=2WuC#R(rQs9~bCey;M3Ea<hq?=<fb+Fm}7p?>!%F{nf!R@We%<*#^~x)pGq#qx0-fuxHodh{E9bGp`7y(ggyZxD=+{!es@bl;V|a~m~?0ExGsqJ3|47jUpM;$S)tC3;i>88=GjtbcLsl!Y@jtj@X)Z~bgBAPCn~pZQPvWox5d3qV3`H!qdWStcpB=eP?aY0p4RLonQ-ZdNIKmYvaj8x_}d;<USkkK(t4jOlCjfDt8O#MEu%Jw4j&2U8^3jQ|?){K+<|k2*7zes&2eak1Tt9QJUht`<!_{2?-U2u?B@)`~85Yb8}y<n&D^uS5T>aE3V5(gn6#!wZdF@4DbwB(cLh{;N|$Y(^uKl8_n+F{MmP;j3qiWxi@!PzDr=<DHqwHW|}BU;5cf2q-|R9x!IBv(h2gEixcyaWzs3@@v-(3mPQ@_JaGXU51pihk-@rfyCd+8U;23IMoBoH3X43lrPq?!7yhbZ16(lCwW21orvhRQ1=g(IR2AM*|E{aE66I=Qcs#UDZPANtF9--vyep`0{^&Y3Hk`AWd$f{L$zn28;oD}(BhhNKrkQs?ng2eF&6RDnkBTz6+f%v=`Tlv686%C!&uq8mK|#!1|lSMw7LV__`w_0AcqJ52l3zl0Q9x6{>xVV0lFdU7g9dN@!XE()Vi;(DmPHcJk_R6YDL}DA8da@47(qG?>(+}X9cBjY4i9<6!FgK_Pa0c++>LWauV0@prwWqALIJ75nR{^^mvKcl9Ts~15N;{hNKQ~{^YwncOIw4E<N#$a@T8nmZwU=oR>`Rsd0cR31uW<`Cq890;5)8&EUxa?l&#3eqy)?kbM5_ILawG4}_A_ZnB@@N+k%NPAnULXCHExJrKFKNBBq$A>=9s!?Q{Syo#r?<1<dz6wpBjrWPVcbrMcJ;*GplHc~AR9SJotof@qvdeTjXp#-!bBpo?6C&kYh$I1JZc>&`)7o-b_ViiHa98a$fwd(6TWu++bmgure6;mL8YweaRHhp<JUQ)QNzL6FDE>HmUuvrC`$)y3Tfsm;qC>5#jWSYTwy12ECt0$keA1#lnTTWGTIpvLS=eYqaNKU!KKue30QR%<W$m}5?Ex_5+(3PQ=GoOgrj{0pQ6Vz7y&Rk1^RCQY1`(i+@PJF{|XxiQjhlYK}rPaUgK4y_PrxkiXnXbxkAgsW|PXFwW#|hD8p;w$QP#-I6BQ(;c^(q&kV?+uYlPI+ExE#y}jn!0M-M`=$hg96AB8dpeae3}nk6xmT#>}AX@;crFB#my85iM+u0wj5(l7tvQ{<+b0=F`uuGcQK==I~ogcvc+ucw(JzrxsmGyCjftMzKoduBoogI6QO_*roEC_OWF@+<?;leOxRv-A}MUp72hg{za4Y>Q7X9@Bzu8aCC*i2iT=?j8vZ!@^+31%={@nO9I`u>**e?8D$D4x;md=Pj=gbY)G_7h!XMB3oCha`FXvx%S|M4LRKZ4l_FBb!$<q)WNJy=Ea(Wp#>|eV*U(YM+N9dNn&hOTP++{a&$S*c8zNvRqOD?x(>}gXniLY`QH>|ceYHWws*;%2$_t|WVMP$nA7aRNW2jK}8L8M;se7W(CiTVxRGFC$u(K)`cs6!n#^BKx-E+VsNPg19cq{O^mKx+>W)2$Eu3EqcG|6GT-J~MH<F04}%_EWo=q3EG$jL52Exv%}?dFcY`(~_Bk)UNak)t#`x-Jki29Z(Sks71Rh}o9N!L;o<a-4-BQ;mW!#jD>H^pshKKu2*EOI7!h*@_Cdjb6u)vT*Rks%9|hD0wc1DZRRe4u8tFxCfT3V&j5_HFrl6U_gUlW?VoBmD9~q>pPD#1s}&&XW~kepe9Br#z=z|C#y9ArR<9J3y>A#!mLanAjr458%=oy{l{mj1d+!D_Jj8Nn9yRbUq0X^U@zO*uaEKEIK`C)<tIT0`2Hzyjgp6L61^C@>b8VEp2vJ=&aQmA*Wv``nmhzZ4J{)j8!aT+oM~zPB&7Tifb5Z$acK8gz&y7Vk%23KGrVjs6E9<>gU&_tMUQGlPcGby1}Wn?K+GsN`*p|shsn6uqyY4}lw785Fm1pt-0YLEsBa6b0Ub52SW?hsqYZ{;{}j-K8Ie2s8!br<<2xEYMy(Oi?x{DoDYfa8AeO`#3>>m*!zc~!WS_6A@^AGC8Iq&EXu(cBTA|<9<6W>&R28!xEF|<Ds%ZanAIPa_Tn1Je^zEULM`HHc!hUE`ZbQ`Q_kB-ZN!UQ2{n}7mZmP|`;s5*PZ^du)>YP!UOg6&5j1Oje(gajz?vL6k$*m<|FjQWh9B89&Ds{v6QD9B4<f#%M2{9de_iB<2-AJRYx0)ioyL&th34Pl`BGcU)0Nr9@8wBjqF^C2rx7fGz-`TDE26kF1o`xv9Wu#z&(@yCjGyl7TwP+8fk!of5x2$K-JebP5adeW2uxu3x8MuUs2ae{9H_d+l9(eD(sbFIj9&()u+L<ac8?Rud(a)LAPNwiy&%J;$q|eFX7bLMdxnbbnAqBGF^OA-np_90~fEl>P@CDouCp`n$>+DFb1-J}O>%-HNF5s(B7%|!nIbcgN>Y)$vL&Pv=&4e&iv8RKOf%V3CYn2uXlwF!LG%P6+A9M=$tq+(*W69cj<Z|Xc#{wm>lIM}OZWf-PW*E{H)Tp1+sz*V5V&O+opxKVM2qkNvA|$k3OBQ;1HtaFH94l>Hy(Dh$^?b2XLXi+#4k~2QNy<}SAGs;Fgx=z<(RC<W`m+r6`Ln(%ZI7nyh#j3lq|zN8mNynFN5Y=Rocb?$F?6TQcejQTB4C?)NwW-1j^TjOWmf540GjTD*%vl;ywo!ny(6Us#_Ac3aJ0<k!<EOS(Ek^V)>*bH$wiV&$fETm8tMWet1;z&s_q`1QmsQca5+q7JA845I>?du-X|Y`<oZcrn%>1w03n&uBi-g2jKVt0C{bND(O1jGg53VXup1J@K=bwxk0#S1#v4wqphfam7s?APyB&tpYq3kIoF=!XS0XpBd6>5gfRq^rWRZ*)7^R?sz#~}Mt|tAF!3S(lT(d4G(m2W(lt4Z9okXDd65LjEWFcjYqN*Wi>1WFZGNS|yuEU|4t`EW=PJ?fpS+;phlYnguTEqXYb%|)U6~@H*3&Nn16lsN^YmfA~r6#tC<W&mc^Kp!8nr1V;>F5g>qms~{c!Vk$v2aZGq>m80CsqrkPlAem@`l>J+f46<cwe-fXUrHKmgOR$loh!&g~-Be(6TQ>j?q&Ed8iMqb@0vkE((^yij~B^{SR35(Sjazg1BMrpEjg?Jow$-Y=p}!v-JVLKhgC9{3Zy5JE)Rsfm61cLG_obd^h#%vcP1^Vx5qVL7`az;K@Z9D)DdmvWr`@oFX~Z95IP!W+`JdP_bDUTab2?RV5HjIo80~&Tq?5-Xzy@GP>%GqVAHMx3PSZW<tCGx(HI7YD$TRNM#FQ4?dXwO94rkB4X#?KDKh5qmS4cwpr68`e&Lg&&a;RN@^ZJN*T`76|-fm2$+bQN2*<3trDmN3*XFw*sKOtd~u?vyGml={fx^WQ!6v#T1fD;&UWwALnF<t@1TEF#`{Ug>Y-T)7IbdyiP4fLl!P)EMgKJfeYJ=~b<~S*{G4LP$uQ6#YZK~W)O&YEbN$A7!7qkas$=udFYLAM*c-Pr1?~|Yft&w+BljRHf)Nmr#l4A`VQ@TU&JgQBiMf)B_yd;QJdWc8b2GTWK`#7Au`a4|#$$uY<1m=xZdiUuEZiADNUaurTSE^XUtfU}GXN6{gJS6M^62s119D73Z8lfxQ3tm|p^;1$qC0p1$T?YP(3|4A;nL*FbCOxO9ml6l$^X_dRR|CdQREdzq_Ee#MN3bz#B?Eq)+CB^GE?K6<mVpYX>`6?(Z#^Y+2>5RK5Odgc}s%HM^k!v6Lw63$U0*HnJG_B6@-E$0FDjPc|2>_Tht)0NsX((G9$}?Ed3kDjY!QZ)ctI)nModWkbN`3?h;jQo_>84S7_ZBn&IudvGB-w2G0Z70LSKy`L=@e-Mj#G*SvI{XWtb25aeAZ*UpB!DPc1YDFDUm5P5lAExj44LbRl!{9brNo~?5QhemECg2oE7_Qe%EM&aa;;32>skG=M4>9;`iv??DSgEjV}L1K}kDZ9k3!)l_dWVF9|NGET+NbK)4yc#EEdfdRUA6NcJPHId^K7F!WQ#OjP^7Z!kYs|OC8&f2S;HGZ~MaWM*)X1HmE)^z}GzkWa`?_-QOcFES%z+iFZPii7DeyWT>-S4zFZ9fSIoKIX?S7!mqS*3)98yup9>s4-*(#W*s8U4K=E(U<A9G2`qSD%t3v-113^rZH+<Jme9e0b2Z@=RM^lYF#Dtz{6YSY(tcSKZ%6Ti`%q8)Jv+3Gr@UqHH`2a<SZUGe5r#Z6>%NlLOee|LmSqxtM2?m<o1X7xNLL~H1?2wtRwH4AIzM>eth(&9@qa8#0_2x$ru5%87#LHCG^N1pGFA0gL82*hCl7QdRqTQ^~e(<~fclK|Ji|56Yb@T$hF*=0ls*`Z*TF_31jG{XAyL=RdIA&%Z=V@E{v_{=EhDNUxAPni=5)sVOuCntHFtSd0GMO7M5c{%ZvvPDa%`B--Embzq<R0L)Te+7{sAsxSnI-?Kduam!LQj)z(m0UOdt;^X69}IdGx{N{3jv>cyP>uliIoa@rGxX+&#jcSQ61W=3(dfZbQ}v33i*c=$J9ky=Fyc)x0{MdLx?^86s-z8_Yr1=l=}ZCt9o<`nE6+_HI=Bo3Raq>vN$fe{%6zcEgn9SSv<<Qic{x-f!zf<?;+#fY1VGY|X(hgrVlETJ2IcRBBdnCRxb(TM-sWTChIA88Q5rIdiZ}9hf~rd!VM&IF*z5X{kOJK0@Y915)5(|10r7Oa8Iju2sl==1WeRzeaJyNPYXjkp?n2<ycSBe8`Y7dYl7vlTSkaCwrz0orSs^c-8|y&J6rDB_0ZFt+6M7&L8RoIOHOn%Z%}o+d-MD%L=48svLTJf@J;`en7;!t|1$<#=tGDl)aq_P!=}_1t|Bw>sdw5#|d8-B@OEPDzqU@Fhl0*$b++9lMFNaz(<tnKd%~ATJ9hv;dSrJ(4<vH7=-fq?p(KtE;TH>P#d}YGhqQGKgU%C?6@{!(>S?y?Ck^~YZnY?stx#Ms$ERS>bb~fo&%Wh%TDMa?18|<%v`?QI{Nq0$*O6d>rkjvN^T#~6uT>S$HUoJlShYWAijO`O%5+%uxnPsa<vC9aT9=pJP^^j7$+PxqbAyn0;kw~ol5?@JCZBtdf@eqxQG5yOI<ONQ+QMpxd>OoyspF{jmGPNx#<p6@b2r!!}M3x6NPbSp{9C(x}>9l~IHM6}@e4idm^~2(aGY?Bi81gSf1>aZ>Qy-JP-h~JUNG^H@ub!KkWw)?`Jq?}&*luq~%ob552;Ak3${o&K=1wQLW={_#kORS1j0U}C>z}|BLb+`$z>b8uC|dBsN4k-%JB##!x)<qiob0#r0IEkz8Z%Jqh4(~oRbrf!;Iy^Yq$D5TH4#(5C7hbeyswf0bb3HHy}@n`iLS{t{{>=lQel9pa5)>cimNe_8&zXo-In`iI@yC<#ndCwX_mq8G$AD<WGOU$?l@6!`~)5I4gZ;8ysOqVf=n7&JdlXkul!4>HajLa2Y5nhUY0W)<N^Y-1lVczMV<gvhKlwfNsgQzqn2JuK0y;?q@%jf+j;96Z<s}HGfMXmBZ%GxyTyX!h50Y%0?t0O;-1H}7YI@h_R>qn{Ko)=f%s;GV2<h%%C-G^fi@<es>O9RnotQ;|G}CV_OL?cP&-WY?%itlAB~jKA(7iiA;AN;%sYk62W;BnU|$XuZXC4RgBK^}ohB0lK(Zt3kssBRXpjlF#h)_4*;oz|6y!3bGfHk|?tyTHkZ3A@kSx{5b%RuRNZ#-k@~Vvzhu<JbPB>ZH{HOp&qAF6Lc#MJ+9#c5{>Gh~U22ML+ijdfWe07{Xz<F_qBsm(F3x$O$Q;yb&JA_AV?7h4OlGd@B`I4qX<DagMLdi2Wj71BtWpif-AZ(0_B**;cjS1TDPVVM?q<dr~bj;$T^c@%AlM`tHbioN&WxbG|6C~r8+eGcz`OIE=9d$^h3L~hA6uyf_NgJCyP3`OZ^stz#0kABQQzpw8`$G&lX!Ep^8B$p4pA5{P*`8GT{jH$OA|wssj0(m@s(n2)!TO>sWV_#s0uT`3g;&%Go}SJ=0BXcxHZ>4X#hX$Y3Ymz}kZ$!h)UFW(F8{zDOZ=gYi7I#_UL3al#!CychC()J;od16&+<!+BxANl!YI#4uP@hm{J@><P7R+|IFnmH4qOk1hipK)DsfT}CzQU7L;|p$Uc+6{=vbUN+$W#iU~(h{7Pg74iPIrQz?@E|umRs~E&4J*$XH{%Xv*1*?-zhEZU8lMYtU5zO+dyfu*-E;zi@iZk;x=4h`>Ts%z&=VgZ%Li5%%Pj$<qF=%{+jn6yq5QUZV&R*s{=f=`KyONg*TgZN-)*iMU<<iK-qty)lXva4F6lQauFh_pvO{&~kn6=ZM5rFyn-93ffeQ(Jo{@=RB3ki|#}X86(3W6?;3V3Uc*rZc%!U^A&uHFld8BVlgzjD#->fo~_R-3q{R+!K3kNP;56M!@?falAIV-op;XuvTKSXBRwNQcY#pm5`lA3@_J|xmu%RJA%LcFyB*4Tk__{7h0xc72vG-e2PPoji~=17qVn)*LN2w@p9bi?OFzDl0qf3}G1=uOf$`zkj(tjx_B364Aar%0%3Pq%-b(*0*jTy4tvc4Zsg&L$62Dt#y+5&f3%T=~$X<3q*ej8f289sVC`E%h1z)%8a%V6bdqY~a5M-wXOo2|_3P(eDDY=Bn>+!95>_OfY=R~B7>&{?Krb$!q7w^x;6}K*>Pdd(8A4yZxhFM&FScJyi=<xpLD@-OSK#k&)NAj>Ri68(sT?L~8G9kd138#U{;?Uvu5Wyf4fjUFZar=u>nGr{i;J^u4ZBb}llJ_Ey1a;I}Vc^<adW4mQp9qK%RQG`8T3Y$0RDE~={E*c)by?wNS84Re>o*wB=CgPrim;-3AD4tQx5))qejNtB>VU(lOQ@s(R^?-ZLQwGMr)X}dm61lW$a=)4L>1kPZoK<(=3A!QY6d6Q$Ksc4pOx%jIzE(5%G`ezQGUt3VW2%^N=!E(p)ntCP6O%3UQOgeXa_A{Ulah7Cy`$x&1o%^0(4fv4kc0$ig*g0;l*_A3%v-Nc~PwuRA9jZr8tR;Io9e!(#9X<TzizP8;|faNKv52)Nsp!Nh4*L18sUrDLix(qPGPkIwEb$(2TN^YrpJm;qdx=TkN~yRv8v`XalF~Zc7Gx*b!#Z=A{=ZZ+!`{>hxf&y~|2N3i_0Yj6TS_;L6=u%izK%6}j|qv4$>-6dA<({?8jaQgxm2{;&1AIGf;NKBKeZpw0ceYdml41K4KMcjdhiQBsJ$>rHa(V>3h7DeMX(b~=uh#=2n?dalQjTd{MqW`<U4(w4dDa_d@%j!e+VB31X9`$tt-VhwM{wv7CFC=Z_`vA&y#8Ozw36u!Mp{O?N#Ek=h%RX9moWETKYl2_cpY$|3o7zHPQ4a~R!=t@)tM|6O9^wsblcyK%~L5yKnY+0=Xf+?0gY^Wzgs&l1Y`eki6S~flDMQ^C>fhNX8mV<PYQ+>^zq)+tnN9GvIGVLyrnOXeizo2-86CJ9BTJ#`D*2Hdl;u$lh62nnTSNyIhnt5r|)lfo?j%D^P)Y7{sjJ6xP#Fzn4?YznPS<p8XD}$wMGvuX`NHXlO2DQa8G>d14CKnMKB)X6T`Kjp=3z{=_XLQ;fpeJ0cQ|;P)Z){YuS$@HDzNrFd6;3KrLCaH{!-CWC|4=jve>Y5ueW7A~O1>N}#6U-S*-Nt>*r&4Jq*zuu%Ya}*`mNIn0(H2%7A6(FE?D-q)zi9!VQg^~*;CJ8X%4HFZChMfA7wV`WqeSHV4$ZsYB73S{S)x|h7Gn9LClpPb5}*G5jk)QtK^+!hdB;3I9o(n4pYNRxcT7)yAoc~B6yA3GXrV{VKiM4wJjLrGP&Tu0@xuo<;Yn&UwTealpfh%1)TiZ5|WFbl*}F+UY$G=V7>vdjkGdkq4a74seCVD&o8)Q1wio4)0U6zjj9+2+eTDWGjt6A%SGZr&r2*J(Yr;(#r2oYtV!ZZ*BOZGnju_*YpK9haCjMT1rtQD7nY@BW-E?CE=S+Dl{gp5QvQyNzZ!u&m|~zV_7v{taG44y+{<3I<3W7LE_h9)9D-9&HK%cFikA*f0IL**A!7p&MGb_BhZj<vv){Tf&G0|?X%-ZLu!NSRE)LI#{Suw*&BPS!U4hUamr{C~w@`<E!h!TE>IuKPbW(^IV=TkL{R4H=qR7X)#j(71V2W*CJ;D>35|owu0^<~r7#qbPC+yo%1s<fC(DrYwXLP;A+eNV^rXI=0D5&)zK+67xZXsTNwpZIw`37T&^AZQ>?&mwXz#p-iBY~ip`T@wd_jf}2Ec!XYVN1aH3LTA~CIYAcjDqGLz@XFO#|T6Q3GHI83OjD(uo0hM4J4f7i5ld?x@mt}L|0vFtBqkB{5M<?WIUlAyFkWOEng!E9a&GXd&saY@pdK-0E`kaMzfIZ?xO1#0;S7(dpO!qOdPR0(gLo=9K!6cGg*4!ogpaI^g%V{`zM|k$>I(}VQ2K-f}BiSEQ4ZeuU-`RpbfkD(R?tqN^w5xJZDWNhYIOA6!gt1>g-g&`EA<DtkeoX9vwauIi2f&qjtJCM&VkrO&RDim?}tXLi@q&vv3NK=Rs@YPtF~1c(k!YT+&nreiGPz$RYFD4BN)Gl)~{XBy@5>``kfm+QfmASA+?dqZ!;fl&|R1@o25d?;3{Ed3Y;+x{MwXs>yzhQer><ba1tJ7w(5)o5@2s#{9?x=n8!m7woN6GH6U}ts(BlETVUkRFS~S=e|Sn$FQTD4_RQXpcxHjO3ajP_lU~~_<5ZU=1{262L`K#g_+pcJ@SpRpKn&!knetln8GV*=@9{dcQO8q3{1#Z{vsr-Qb~~MD7y2la~(p|5*A&Jv?!<s*bTXeRmH6*G2L2ipI=+2KFVTorwJ2fk>Y7r)M-)`F%JV(J+c4~iL!g<5zBdi7KhN$t+*r*LsOt3Nf0sFfWYsA^e6=3@fh_DxitAdN-OdQBmVG#v4}=)DM*!I`@R94g&5*z%Yq?z;8!o%hOXq>;I5b>auB|8%!F2kkSJS+z2;Nv3LYR3W*GgVEV1E-?@;S`QLKqB4KM|<wTRb*vTKYdXc#$Xf)n|B(cT>b;P120IZ7C~EC@tD!ODi4m_&FbothdGS8gANgA977ZA~0TVJRVC97c%X>Ug1S{>MVRY7tSr;wg;p;@)18NWHxLc|i$)c64FLI!t*{@H#+IGt9<XaPfW{Y?PF}8FrWt<CWuj4cVJ*){y?~<ajZO%IJ@C&Tc>zClY+$CR+EZR=yE|+>bdb)lV%Fi`>|wJnf#Zoi?-;Cz=}Zl`m#h3|EN?QSIEb7Dl0$WrhA(dZ?E=fcl(b>WURrOPCQV6sNMOhn4&*2WE4|n~wc^Ht)!&+Oaf<nDqS7$L$t??GA7U5)g)0t3DD>?me(5?02qmR2XG+5wv6gxl)rM@G=%#^ZP=%^9Z=y9@*dU159u^=*MF)k|D8rs}%(vf(otTX6|GB6L~m~-5EYCKqTIn`I`V9-<wN3PA!TzKEQ=ag?H#2QM@djJB5%o%Cv`srAt*V^E1MZ?n`R84u(tKR1K%%rR;2TTNLD3^`q{=wJnQ*#+}xCFLZU4_lFY)`*r62kMr(kH|*8SE}8}3qxlNN$dcH26M41JP&g><&M(f7-`z88G60u$6#HI)aAay#Tf6JhdyRv^HB(vCK%n8i`H7-VomHz9u!XeW4Dr>uxz#egZ7SD<MhX!1Kk%(kp&pNWFk&y{Ml9O1k{5C@-=vfc&nAdov#cBi?X8G4ONuF@v?8cX4#d+m<f%iPs!3CPO`S<-0uk=EpjgrnAMMeLq`tO5@c@)@r<()I_kQ)n)r6{5Mlf_-==vkJM}6jAJ>X#yLmFIBHy6rGTUsF5K>m*(u46)iit{;&6#ONi3VRH{FoC!~s4Y#%N>W_U;b^Mb91zR!DWy0MbORn!bm}G$?io8Xw)<Lq5?uGD%jrgh9*eK-*raSX-CD_E#siKh#*r?x3CNXW4sFmHJPK`)*n+3XsD{(YiRU9ZVSs2-&2OU-@&7SiAn=Cfb@O-681L(;M8wd;B`pNg{iFxl(T;9@ATW#?a}+skfDdZ#w-~_ugEQW{4Mo#P=F??^<f+R#Htw9{^*X=wMyeS3OSA<WSXbdUN8@x4@%bi=g7qr_na6{)Vh^!dJc&9=YEv#d!%q%)@&Vim1?uDYq37UH&FVHM#c4c4S1f9Tw8B1cj2}v5LxSKacB%-C-o~=={umSjgqfI|=^%pJ60w0|k4+Fd;%!MJ-dO8Y_LE=|t6#|^M!!rV(mDokgstzGMUxS`<5WhhUX5cCO`p=gagM>h9`iCAu%_d~^fN`4`}80g!AEcC*ZP3;Gnd{*;(TMrZXb&2tXAInnbAKj59WFST;k{di-`Iv%s_FBh1sRC3CA$YRiAovNSl1x+QK^Xms2x_VzkXJmklix<92fxu{i>R@g-aVukOGGEtJ1RY)rrKgc9kjoQc;07&YNbqPruupxl`~_~V>g&;qv`!Nx*7zS*1GMn|qUGopQP=b25JLC_*ahoNJf!EocMQ9VI~pu@OsBZqJ@66c2=K+h_nzjquDcOy;2*S^gvnU(R2#pi-g-2~K9<!<e+X-yv7kP9d`D#l`EaGyhhE-y)_BV?|I&{oo<?^s|pO-50lYxAb@=K%OIgZf+S8{16FS_SlotKkL!%U%#Y^(^Wf$s(sF7)}Ka$FgIrJYm{5h~>+aD5REl&2MW$;c+GLrs8#8!0t|-MteD+t1e}G^bY>joyNNO296~Qj6Mrn*AD8ZX8|l1<}e?cutl&bS(LQ2Ab6ZdJWdu(7)1Fgj&>SVK3)o;U5}%5f<SNyHP%hhUNy7c9E(-uSA^l66E?^%O`^6C>y%;HaplKTT%j&fqulrmfy|Y9u@WW>!2cNSau@=s=ZIA^1QI`lZl_IEw^1AIm_ar_6{4{2OaiXyJxOe4qe&n7B1FJ2>+QTlvF?;}`i6LpNyX?|x{|4C0TjD&H_JgsOm>5mFeOljzCY50Xdo`cm3~uFD}~_ICKB7s4KbbWnKc{3Dga!^Ai+YJc!~0!pci08=qDF4j^d1IDxW792uDgCgjb$*V{zvqd_{G}n_MQG^xP<|3}tH#>>eV1N|0g@+6Cx8SKB;A_2c(ud8Kknxr7QCE<VnL0!l};sjcr<KG4&QDszOM9f>c}(7ByOA0SHk%UXHhT<>xs@^JMsVZb(wPJTU?)7seVtXI^nul3?(ACcH6qZ1b>atk7YtBY+&GFA~Z|MKb$O#V9fB=+@Jph3HXuT5#25LM#*0XH)7<aT9_V_4aiGBw)SB?`FwJ^bEx)bU(zA{YyqOSpFk_fGNq-}A<8T=_U2+-297`~7fun5eHZcM*>r72sf1Bq+BlnQ~PYDpjLG$*_FxX&*FHXUB7$q$ia0gV(7BT#V-P1~oZSU>AcHgr&*>+Zwl4&mr{n^XvhfURWC153z3IiAHZu(_S?+OE=J&_)RJi`G)p1dyWGXNB!=iK!a#T4v`J}ujzP+A{&JC3~AyIAxJQftarCqSqvY6urZ{>*166SO1i!d3Jun@0f~GhK9fjj#cg8~#e`^q$9JlyFtf@wuSqB`rZl=3n{rgwzYjYS6J)adu_nqLYxM}(M211$Np9+NdpB5iBmm2SB7ni8s1(@sb`p%x`%ix^L{{dDve!Fveuc96#YTEi`tqO@(FR=QvUG^f<dTrdjeH6d3?YzSP$2SuikR|TmWr(SAAJ`YuJl@Iky{9o(8hi2X>BQEx2|Q`ykwRw96F*hy!$Kzye<+i$`S`X4L5vmtzgoqPQzcbG>Yo9=>%V-AfST`OCFV)1BdYChU5-f20AIVDL89Qy%~EcLc|BrGLtLeEQLGyl}SaR9Z3T)*m(G3qcH}6p=3&?7t8Y~eR0xIj&}l~`xJE;csrfW<s<jpU|;7>3@Gz#sQF_u;o}CWbjn-!LTMXOvc-aNYDg->_5!gQhEZkGD1ea!!z3W)>BZNHCEr>SfmL3xx@C><;@r}r0h(%@hOv*Hc}qVcy|gJ;Z?>DI{!xRAt2VD*m#mWXqng=4W?|p<RRem&<8w^29spYjqYrq3*KY+AMPz+(sb_VsbAi#f2croe&ha2nKwT8eT9IQQk_KS6XcAV2$5d+uNP9A75}kLm7j|bPUVI*QeqY+G1vtLn_F`)(gSezbfUpe4lclx%KG!)=8{+AJ&oUD0Y4CA#BCzA$S#YIA73o|Z=8(s7hZAWY!LbItv1s3)F*VF024xL3w<xD6B`Y=WkaJwNR<)N>I^N~$`zH?C#}<vyZ2EI<?Z&zb?A%rP)iesH39QE(b%r(PQ-<RjW#z|13#m(y0$Kz(v&RUsxaBSM0nwP7N-xVsVitO2yUcOE?9v_G{gw5N+!!iyX;mSL#k|*CeuJosGF2R-)#qe%?zZ|sO1ip-M);JZXUG|8!NwokMS>DS9jg;Qpmy4gl!D4Rp@8P>_5+h$FtX>Qi^EwUMMH6^fo8Q10sChvSu%AH9!gky6IIelry00C+Cpy3sC%)taTHwdhPsuvE@F^Nh9cRNctzWi!#@n(Rl_;vz4Xr@Ep=oHFB)DcBzG(Q0lOj?C2TbDE`H@;S~Ch%1;Wtn*v#N?s~9Zs@=v~oa=FMQ2g^PKXF~Q4Kuwm=pK$KpG&@3N4L>J}stY>%Oz3YPvVw%~A5X#j0f;e49K;F&1QA9p$8#b_*&EfwU1H1h5@a)kP5Zz^TV9t0GC@>9XK9^AK5nl=;iQ3~u&v}?Nvq{X&^tnjC0M{4d}M_T_Qp_H+(984bU+c`#f^oJ0f0rsT(~TjRE3lrk5bBqtFw*M*%G7Mk6akJkmng61W@sha4N4uK)ah!D+aImCVkiLKb1de=J5duM~MtFglPYn+x#M18yGSt3*exp2R~j`=OxKlqClmKi2&++=9d=+m-&~?KXWVJQaJrurBJZqA=RRKiAi2rRh#J-Lwa^I6w#i#^%wGpotp|wdD-v5NB1%`UQQa6C9wIRcRg1E5C0pumCa1BcSgsO=ee4!4CD2!=vR^nR{`|Vl`M4oHlTX@R&;<xR%ZOAOC}Op-nUgu=#9Yn4-w={`*4VI;^*bx9g=arimRi%kQtZoKlXbFBs0!H$i3BH5*$FiH>=u_dhW>gwIsl~G@gm_!Q5errNjr-ukx0t9!<ks0-#~e8p}N)5LkH~#mkZm&Q`wzM~wfb_T?*?ZB@otEd3LnjH0bJQM*~f(Q34ItFykfKC+%;>rk<npbE1Pd;1MCPJsGAioQ5awXHEV{xOmeWLp5!BgiL#&}EcNc1olgVNW|`<TXj=G7ZPHIW8?=q{9)~U-DkUW|-m5ErIk@!PCNzSUuU>I+JbPct$d!eIjo+!$)|m{R$ULblf_XgGz*Yo;Yh5?fnhKMtS{qjf{m9%%z56(UF4tlwf%+QpOa-j5Z|=clITP3u6;lh!#`&1^~KBk4=|<u_GGQ+1PW-vUwMl!sUV*3Wfbk0i`~~Z>tJ}4XItK@ODdpm-1dhd+Y7rFeC>lol|GeDTa^@JW|nZK6sp8GuY{$YcXVHe&aa#<Oc~FIS6T$I8VfjmtJ#^|EB$HUo6@3Avs3LL9jb~OPi%J*Cojxw#6nRU=EptHe~Arn7SaeSWv>fuDJeE)T+(`Gt?&>bLTaT4pUqVt$b}ly`*y}93L*i=AB>na;E4JeLI5JH*+CxXDHO=ZzKt?LkE5aY~2R{C$W0sNBcgvN#A%}`Ke??)(V(w8CT5Dv`&V0!S3)=O+#`V+r{uZkHU=B9zDSmiQ$@+?>pL1N-E3T4N<Z)0~Zmn)=<MG%2?kNP3mQ*M<q)Mwnfb8rH9+ZfR`h&g_rW!81P8Z8zQ__jB=_JP4mTB<b1JmQst^I*%XByYZkoq^|SD1plW2sEL$p;pmi72646eS{7$K#6P&PdH}e*Lh|cmYdJ^24yV;3-(@a2j+>_nR=(l5CojMKFzF4tv&eM=`W&_X>VfDZz3(|jyO+Vr?K$c|<OYA+O%d9jPflN;uX^fdS@x|F^C(3~{FO|`>>@ZxF<b%DZn8HE?W(<+@hfQ!jCtnnr$#pgCUg_p|V;b-ZvS@$=eAt5pLp{-y?MZ8Cljcdg&y7{2k*==kxvm7QZH9l&xb$-)z^43kkn}<@&B=&PtyzEqpGAcO!gx?f1_K`_54?`{G((7eXuVMOjz)kG_8Vd|Ng#<JG!%t4Y6<qa?Ac6zL`##Kv&r1CC^CVa&x_+6=%fBDv!iPnJ?v@s2trUf1Lu=v@s#wh_P239-diapXp`?I#7P@EeVTYzO*;8i7eEcaPnLqaS?E+AZ$n$GhNtCaDvPR4M2EpLU8z|Jf&^+ec1q1S3WfF*1z$jw8>l)jPiWViNG1(4ARgAV2|BoDtCs<i&CCbTOQA5#s)NfEYs-bdobdIDM7dtiFMJYd^ikV2cpqDqa38YkogD5q7c%WvuleMax=gZef#n)8-^GdI1m<ck-C1MdJ(??!yTHIo&hvVJ`#3oCil40XQ|`qo-95d*6~n;urUU97Hm^@<Q}i);v2SYit!)JREPU*29Fw4_)g02RcNemh{<{+PTq^%M_V{*O=R$rMgFb$UBFAN!Va6lsDTw_x(Ag!DKs-E@ihTx98({>)TC};II(r0)t3i=cDPkO?zds-W#Er@pFlQZfX53K-Hb4fJ_yB1bhtW2-s(PAg4GeiKAiRLj1~Wnn@N1)n3bVSkBf!VzD!mMP5g9h{8-!qHLw`kKsW|8O4WBp-=mILcr<T=Zp>>=mv{p@@xIS#-&B#5!PHrKhes<i1cj0GRY0Ra<R1dpbJu^=ol&(kN#`w~!$7FlMfMl%=W-C)^hAWbltOqAxUWf}1F$CO3r-wc61_+5RDd5%6X8Sj`I4tWBpMyd_zN?7eD^Bt%iQ|xz=9ntL3Z}NLNX}5krGv~u7wa&!@WmSDz`c=QBI2$GcAC!z%Q}e5h~xAqMo2ep>}(DPXuh5_IBuJNY>ePIB6-kytc8BS4gUiJTy=+gHSE`?i-MgHBJ<pjp!vv0Gw=%4yFj59Cm2Fyfma3*rpvTc9}*9!(d4Ct{|h?tTO_CKutXN8X_`d2mCt9>=<>eY;{TVeMn&#ZFI^V1vp&>7@m_)1|IPrr@ppL6sHpb={8Wm$(D62{j)X!p%rY}JZvQUK0*FLd>^@`L1+}#m2T047PzrUc5`c7Xg!~J8iiSDVLD3~QmE?Zzi~REo1jMog<hgYS!?&%B@lUIgp1`5_<I48}-%r$Rrf<2qj0r1dGoyju|Ism8N^IXu;cA<(g7Y{*uPfdW!<OFQ919Z51oJ^)0%ce?42k#ZlbmGc7<$%9MrI$OBR}TL%_n{<oza6VCc@C1#>RY|S_PNYiv6!4Y)CzqpL9qH(o#fC_`Vaa^$y)4TPTpvPLDJJj6PT;Pdn<Q3m9%w7Wsv3)FFcGO>n&cP<22^JLZ}!7q#fg3ljNyWG{YsP66?|o_zqf6ayW=AsAqCOd{qYi>8e{P2LuQL@}I&Ep5XG$vJ8D8MV4ow{yhSMO0(|IbL{~v3_ZHQxuuXT1LM^0Z{RvBz>kP_>!y?qA8w10)TISjkvT4&U{nop<B@ii7|Ji0GGu_2rf}dPo4}^s3+WeWOw>TaCHrz>#j*LUq}E;#U@%KBd@|u_z?&}e5wUKGk%ksc~$=Rmj9lgj4y}MVjwF&01WR90rw`M-Bar}rR?GqeWXA{FOD(ihOR`R^j`-=fiF<gG{Wgyj1YjJia9ka`D)ViTgy;jolG#42ZJSPAI0<G{6VvE_~o+gx%)L1vI5He`?UtV!+2SS0~XWa2OExmYg#=e$RxknRb#<1jxHP|)akd;c7_vsBYD^A9*8L9r;zswR-LEK@m^SNQ~(Hm3K_{gtUQ70L+o!crC!)BXP%sRE?z67^;pOaCeE){(bpDu;V%t9kR5Rl7E@`HtNsUPcVP{+qHM4?(*1+cb~f4TMW&b<6S*)JgAvDRz;u0ir(ZLAssG40L(X~AEjHxB3!XSG3rLRhRmWvw3lZTJO+7EZZ5!Yk=7UAX=rRbdJ2*C@vn4x;<U<qhsN{63#~S@mXB*)GrE+GKuxT(0M6}33<ut(-q`xx4kP%LwMeOSlUdsUb2Vcj%XtCr=VS+UY#=;_HNTOgrsAX*)8>T5<dn#62y?0jqjFR>!g?exV&0!yA+Do?@IPwY6s3yR|1?rf)aQ`Le0D_>`?s8|^7-;Kk{~OUyoXYg+Eb05f*2cOmoizl8`9DyHonR{SgkvXVVN7QUw#BcQ^<q*nA4=jZ9n1$(SFuT_m5V3Efx#I)q!&j--%%){9DB;vm2_G0nWvs2J=Q!K_6OMp;gdNRVc<}gXx}e{?qt7i`uf4IKVk<b9Ag<lk<NJa_p_pNUY`^U0~}N~;ijBAaLFAbn_!CAX-K~nvY~4!yNc}Zlt2KguV{|MwP)6XoU!x{SEiS=7{)4@1K9=%fZ{PDaSlpDuv7SicdOBWvYVAbm6o6tm=^n?2AE1_pjc<_X$O>!wDVaQETLp$2xfp{D%&9gArgFL7)nOZ_0^=J)?Y7w;ho}z?c{h;xfr57{~ZA-BcuWEA4E=uz{H9u1{1TMgiv|`l`KhSH=}mh?369^+8~tM^C2fw3sigyu?p5CKdFE_#?<2To8(rpIia1=%Ixa!f?*AA6!ly-IM4X3rs44VauLyouiGE9<-#YNY^#+f6bO_8l`J5J{k@tr1vm-_@EsQ5$b4Z8J@W5>@scylgl6b!pmY*m;DAeBHSUM+Hs$P0UeN>Kg}pHeyM%;<l)`CX14%*lZM-e|M6Aj_uyvdi-+f2o^TjX2v1C4LU!FWQEYt}TW!5cI6h>b`8STF}B}##Y7CYLAaa|8(a1HNxZtpv=P?+pY^rjZC0aS`ACA_K{A-{Y_R8VJ;WH?)4;E%mfHt$9ed7qHmB{4Q5o>RfplEM_VxFb-M{Gg<F)9q`92!K4_n4CAuF`YWn;J*p+jxa5>CsWnPdQ;;|YdE-H#r#3(#1Uw#>O>J@t9~~&taSoFi(t<IBPm#~3n2Nl1`8gvKvBb3YtD5Fm?%$|)1d+`z+D72K+jJim!h#iI*d_8GVQu`ln}b9wy{()_iIScrt~b=X%?uW&W}Du#ZZ5fB=^>qkjQlfa;rJ2UIjph&r>5@%!lb#@dxDwz-n5S8^j~U{Ah}~Q=ajNy~Y|@=};z{a`m#oG^mRt3kp_4ymHE-fAD4@$o=Ge)^gzP(gvJ$^ug0VP?TCGT^crh*O)Ob);YZLFCpTPd^(f}({n3Det0}Dti!qzz{eS_CV}2!ENzy%mCQ<~W~lB~o_v~iQ5}wolYP@_DMCPV8B1=2jO|EbOoA)LI9xIge*~T?C^X2l0D>=@my(ex(rL`QBwUTN{7kk;FhxevYm}!GOvEnnk5?~TzZ*5I;ljGhd4<Ks4XIWiMYlj1yH$ZAa7qajG}u?8Eh-Wj0dbJh>S{`IU$*${Qs@2cY=WN(hD%R#^^t|0oRv+A7R^^pP@H@{eW8aD(>PaSng|i9hQUa_W5P~3bbT<HPxY@QmJ6cU)@iErGfs>FQTd7;yBZJoUbqlgR~`;^D^zy@*&9seBt*>>t*=5^T(S*iN<Z0<ZYB%=G7v1d9a#GeVekZog7yxX*4=y)IXPE1LVA4{N87t@fo)IVYiR>kUu%h{*EO9h!<i|WkCtbQkgjN(-y0%RPqAoWk8lOA)B)HMVc$A|%dnSm<KG^`1twV3mk=h&>*Tr-0iuuTf12-V`)olo+jwIGinPRKyh};93to^DHY;P0fBXoTgRDN>dj+Q8WFptE2?6;0cjXxsvBgCV`t$%hPdHhCzI}!h&1g25xIHw$YpksX!(WYk<I;9;OS@ZURNXk~s1ebGou|o)an>-8_6S+Kp8%^xfkRPO2EB71r4eVl(Ol80DcEy#@qqY?BP{Q!b4~Oqz_fwqU`%Y?A#vG!$0bq$aneW}6l}ADdl*7e#;`xFWbH`y->vmstC-m`fI*Os&51chrWC*?@nFusCEo#tfmqSo#|hihr8KK6A2<~<U6Opv4{}}&B52i&Gi9kK(rz5CYT(f1X!`1V)~-la)n4k?iN(ye->R=PSTlB-#jWClg>zY;O9`BRI$;;h05V+$@@5PRyrpR9>t>Q6s^x9!)J&B_9bnRAR~P8}g47i!2UjG=2iw9pBFTbhz3o#KRGyVRKH@O;D&iiwOotco=q%8?q<y^?o>;e;7Wfm%%Yc_fwVx}z8cUfbpj_VSJ+iRl;<k+a9*$_Sf<C@KD>&ntjM1>zzj@-6M=b%sCfOWMC2&s>DK#3NO2sg(HJf8u?@5-yYVaPP2~5n0P&8Lp=Bz0y@)d-Zr&U4Uz^>Ygxqv+Z5G^dK6jz2pIw6-9^wel@M@!ep!g19Op&D`vpJ@vw7tCj^|2Z0JA#D|X>H*3B0&FRQdJYnWqx}`x6mSAFf>j~^z#+G8pydE}gV7_m>c{9B@E*shz|m2You#U{g>gPjIH@0UFUx|a&!GlaOZK*nvWctgJ{MpW9Fd;EVCIdpu&>D1Kz4Y!rT$qTX?nPI!eZHofISgI9(ruggB!NWsDS{(rRf6qf5O%DSQMQ4hfwGgV5`$@UIB;!mryihv6dr_<a<56>gykumk~=1$U`agNR)!MOn<SWydd1z+<v(k;oh|jv(RhA_MfswvA#<3^m;Oc-<wK9`xz=QpwDO0nx>~P!aDqtQKE(XiPd|{9#Ot7bmF7Dss(-}=|EBW7D9!i$02wVD|@a$S?&&6Xr8T|dynkdxb2%ubxA38V9Twa{5ROJH??jj#n&fE=wGkcMi-q7N-FtGREy}INV+~FH(BSN+3u5WzYf^D4vrCXkqpQ$NWy2ikKwz{{{tnVDOiN`O@i#A<pCUQOF<L8xVY!mU|Bomr99Nu?y-HSd#_lys8JF?F#vMY>N`MEsV8}}=UM?odI5?@+zmPKlBxrcHmD&Za^+?nzEmz|GS=Sz0acvdF#R7Ij20984glG00L(9?lqsc1$>&#Sww;M=9ye1O%>dB=&Hy1su#~TP!nGIV3fL?&Q2!1T6Jt!#n*qf4e0%~!Kcp^uv4)WH^$(*0dzqn<O3qB0nJwL)Mu!wix&VYh=S+kWPD&?7W5c7Pz_tWpUrGe92LfP!RS7r=&{7dHw2tNBshkGjvUQ7ddX&yu9W{J?I-UAYr_<>v<=Bu#&xC}8gaFA@Qc)5P$g1jejQ=cUT<YxbpL6AE2fMPtN*R`|nN;JuV5EGEsbHj1tzoa4L`d;o$JDtlkoaI{q{VlqQ7)XXindyEGH)u30lkW(gjN+3i8L(Gr_*7;qd?SPqhS(hG~v_HkDlSEJp;)|84`4m9zB&$_xagj?ATe8ets;`l4mk|j+~9+h?J3;#I6vLj%l^32{svr<=*aQ`{8ix2juB+8KXyEZCez1F!=nhSMTm#W-h^3!MV{g#>Hh@QIG7IMz#|{327k@e>ezvPL>n?ZD;X}q%;zWgXKlp>WL4zDcsEJXY)_*<yG};z6Myx50Zlj3Z({&Lj2w^qpHM&#|+$}Lr)QKOQ0ALWuz0zjD@8T7^!6lZ`B--pvyqnUq@Db-|C=zE!ziH$Z~x}cNb$S9I-ZM(ij8?*Xbg`Le_}t!mPVc4~42!Qcmi&;rMiHP^FrxmdLtol(M$gT6--U{j($N-(*xAeU_7T^nrv?_B#sO4}hG69-$P?5<##Lw0R>L85<iGj|bwks#RV{2uS2L##M)hhUOvvw#-C08@^mqNHeV_AEbdGwsiS)e`%**E}fDmJCitFWl>osgtK3qmE@hJ;gkL_FeViY6N~)$w2hDVv(=Al2$oo8s+Xt1)U7Egdr6&ku~dgIC?_Z%C!rHgse{AuG^orY6$0zi1aO!EPt*1D5iPBp1R5X)8V>~=2)TMRo5<l<RT9os=(8MYlx<tBHSJY0r7Tw}Rkw8;xujD2P?e5tlT~rpdvAa*<aVc%s}?wiDk(wjb&YTp4(}*MSFnm(O{<nwJu-~WEITe>>Asn{n#>;8>AJ6AKfi-E+edu==#AUA_wTs>a{9J?cr$PQ*mSOHGRuCtFxBkcP0Db?N%_TeCvlD|1CZCOWSTcm0u%wGFaQ)7lL#fkfG`q?k}M2!e%feyx{tsI&9PlL_CIl{TUdQ@-|5d0)S&yTNBpG<gsw4BF=zHgErfo)YwE8WFw}`skSlof)Rj))TJPvd0fn@weaYIMlg*POVcyx2dO6Lzm40mGv)m9#g;EJ=;Xy4+SG#3$dgVHPMYaMpPQdfAR2buvFbBEu5Uq@a4=>!*_cx@-gcwvIIP9UWKLcwOAI1=x-#@4ZD`aqLh~`zX|66b1)#t+xx3*SAoVIT-g<~0~LN?fFE5&QRbVoSKaK)<;g_BPG+??s35H(&t7dU|DuUR#Mjm=-iVR8)YOZpO(O70=(oD<Xup$k_g(+obYq8@BxN`mr3C-T`U1;HawR*WaDWN)|j7u9d^@ujW;fEYN4iH<g+eU?nPMxfl^5pQD@6BPd^fC3R;C)|NEK>Y!m#jEoH31xlpGLT`1dhv_qYy<?ms;)N#T3!qKA`n_Ij`%eG98pf)UR`c6!2M`n5W^I=n($jVoF{lXX$7WZ=gN&3<WcvEw^-d;0rzg(CNV?Uu|RT^{7R@K!|&ka`kmEL=K&t(HW#Ne;4Dp1H5PA7-GO_jJ;<OWUfgq8*!w|pMR5Dxd-2n%ucuTpLHedzo+qP*oItI>BY4TKV?Z<*FwV4LCyD{_K#ZS1!!-+{iQ3hm*K<EzrPdwF0H1n|CUCXw^-r%3dCrkmPlx%G@BT|*^WpqVHQ}a|)CvM%o=;r5hj@OW@|eaQ$%!8Y^`Yl9CJ@(*U@;R3kE{ERiSCmVMeO1h7e)_(crf%RbQU3H7H^RMbG>$stY1KKb9ToUPonzqkkP&Bca?%AA2H^g5gRbN3htw<$qVa)wSjgg^fdjQyJdx;i<Z807&Q49_%M~_Cj!n74}OOKtamK2I9q%{>hQ_ORu%$})$$>hh5wGqlD)Nq1*?s@el_ah^2-tUXq#LbaPV5+4z_1D&V>|P6^DwVXfQO^f1T!$x@tyKcy^7DH161i>iq_)v2us{WlTTPAlH^CQXDNbpOZ8EREby)qm<;vKa-e{HxG^TA<Y<iW%eo{)>C!roqZ)#13&p1S}0M<$>od*461qzD(&pNjen&%oJ-sV#qT2^v{}jB`8kdq`yM@7B^(aOS^(hBtf10Fk7?#&B=3a5f+(5L4Op41>hBM9Fs|!4Nr`SAB<on>1c!1wy7Y#&8Nbug0t(`!7lQ*}6LNjq80*#$D=fLFID%e#t5`THS0N^xTnkT=#UL#l{0QF|LsI!RdAykr6t;&|fz1})6+K0<AR&;^)80Uobo6n)_T@d*v&}Anr!k97OlndSN_*u|43RM5U-{j=cN#%)s8dbPp9}Mo>r*-EDpc5}5VoCd<s}F1hc=>i(Dk(Ei#=kmEsv=?x#T%%u=Sp(nnQEPW+MeV5lFOauTa5`4K%x2lMN06HNo<w4ts{^C6vQ4$u^LxbShUukRK_(8M0$<;HM@c*kQa5QGZ>qEGn(c7=C3*qYvm9Byik;X)8z!AyHTbLPk;jq5OmnC?Sm&a&6;^`xXf*laFLrmbYaaZ%w+R%WDjEPqrLN7_hyvuW%<5t%;=*G_8<Tii5M7hs*9$a}-MYb>t|(C;jj7p|lV_P)d2hh!oMPJ^~)$ss*81a+dTpLwj~E&DMzqx*ZPQAb{G~g&+#`Y`ptT0oR3%519!KFw6c3Ql+6xIrbFD*Yp5Di&a)28A#>BWTV*^<v}}=<W$UXy?TN#D!LL`-L`x5-nZIC4(4Hn0g@1ttA4aTBl}kAiD&RDRubTjz#LahV&UCu2+Y~)gM*lpp6t0Qpw9RGXDhPI$U+cbgO8qoY|L{<ik)AGj@muPdNWG`0pc&I(H_{P%+UKRwkl8L^`qPx^v59hQgJB`C;IHbIyZlz{KFcRSOHL?5{CZE#T4%iA78y@Syd^oM<_h?Yl9ueW~>TWPZc~SDDmV2fh;sp>4|A)1VtxDUrat<5kbOjU-(F@Q#}mHwCG=<Tq?Gfi)HtA<P@J60IvEIznj%Tpf)+Nj*rV2H$cK$v7EgG8qH#4DS9}<fKs!UYxRp6W2iX`mG*O%F<2VR1gL-^lh6a>gf{&L3Vn+j<x>-vC4h#{+vhOVkMW`F&|!un|5$93ghFVc_p*1Enqvz1ztHvp2Lu%k-3V1P;m*N;!x}UA+PeUp&X8px#nr1owU5v363#bJVZ!z#qx-3%>KJ=KZVhyXX&(6EQlHu@p*NSS>A9?2m|OgR<yro(O$gKT<T-d?83x|e7eI#TYp45dpbX{$fRxg`I_nl%o8RH7X3-Dn7=h_tGjO&g=1Fdm{LGomvy>%jQM_T3VYKH(&kH!V=BCVaNZ<<LVkhi%jQnhCocetA!thwxeZd@Lf>z86+*{{yb~yk90&`%#^Z~MwY_<UEZ!(K%1}YZ&hIiDjkH946fi?pO-kF~viELrMQ4aS;RLYXocwKFwru@L)$U4I@pSJ4gL2*T=3TTmL!Ki<z8v78+=Sc|KTm}eo@V@JHX(qpYGF46$-2KKyltd*72xO#rYJXkmlPO|I;=^Kz%NNInjx>bg6qF$>Um<7j#sR!!-dJ3P0KeSFb&pv(489-R<j1r2<<H3*xd)~_p1-lf24#_o@vGwP$)uYgW>%Ibg(nkwFFzv!ZADQq19+CcGT*#^4=cMRi~yt5Bg5}49#3$%h||`?pE9??F1nOjKHnw%e&MUgfUj<`esPgoq&$vuF<d#gC=XP?h$fhyK<ovn;8Zm!24G`&asqG$VX6P{F_i)e*^|yBn-Y(bdPN8=9n63#Y?3l%r9anYkcSg|PsfZVvBoV;mLKhpdO2x+ZZs&9{^&k;ffhNt?+*@-{hV*N!{(Srv9Jpvx_1+|4O9sTep@Oo0@rM-_)%yJ=iyr?;0M^y=432TT0Wy<tf_N#1uB@CrvkP<K53$IyCrFcQB8%_XP+jv4Tg|yYx$y&F^4Bc4WQ^3AC6Q}3Xg+VWjClw*2aj2Tbdu6fval6Rt_wXTjg#Tk%9Vbbrhxb_dF5hnJR(0J8Er71B;~=*KdH!;s^-@Uj4s*iaBqkL_`y>#m|01@&KuC=jay!gNP(nSB>}h{cM6;VkMFQQ>=KfB_9cA!A~q!M|sSp5`cUSG-yV^PIEd`z+q;9B4^hstf^gk%pA!+qewNO3MzAmVhR?;JKDAYJA^xL%^F=n7KXx4@CXyhtIBq+^hd*sU8n98&wkQ`0D^SXooliuVz%W1c9e)2350TIVAmUvAkBi6*=`}tz2lKwn)!A>X1hTVNDCxHc%Tb~#rV^*J=%KpO`?2A5ty*El_T97?a3A&KRY{MMPmtrlhCJRN%<Ba5wMsD`wN={&)oXb6(@`@yTB0)FWo_>uWRi=T+#d69buF(vxT*RirY5uBM552u4Pi~cwtmDgwv4vR?*SX%eR)mGO{$+)`atm^P^XlavyFGHlYiKAn8qY|M#cpp<ZRLL~#~!h6H*(n+@tJT|Glz_~?!-))m_)aKI?4E3ej5^O<W#_1SVVTRd6XZom4NE6i0)K}@P(p!M{8lghAoB#y9j#;_B2@W#&bD@d~`EBQq>Fg}2CBFQFf;C^VIXXd7l;*12TL&m*CH-)7+KGe3bq>3vat4s0#&6mK(sv$8dLD2ZR=^|5ABZ^Bwa#ImQ*V$ql`N`JCocqe>7umYz7Y~g(CAn#(dZd#dlsH;Y#|!Dr)Ys7}bR7V;yRl7~*lNGt^K%E}VgZ&%>kIf^chPD2?JSnhPw@6>$?+i0tEo}DnE}>q8_g5-j$PPe@zUjZTWGpb3GO5X#3d(Qt~YhLs5lSwg_;);Lq}#HiCV`M-E8)@C<-dY*VJN01T?n+j6w9A>Ss&l{|bL8=5aK0hm^pAc*{K_e0LB@?M;|K?Fd)`N^r0(Megq4ivS7(Bv)m*^XfVeJYF%skq8a|C18h-dNRGjnM#iOKcMM|`r?j<4H0}^3(jKM9k*ZeBE8|OErW}a8Qrptf#UCGIJ2P-+N_~&$pZ4sr5l9mZqAf@S#K>IgY8EpsewDf6O<6nLcS0@;Bn?2X1Pcuv2?tL0(m-5?C=yVnhHZ1DGfz&+*|u=SeE6J1n^p2md``LhKR&zig8_=fEPD|Vns76&Cw{U335tnXwj29sJ`6#TAnLT$q(*>%Mm@GboE>yCIDJ=S(vON>)4EWSPm<3G4h{XPAe>9Vfq7jiIAY=70MpaBp7Pez^%LKDwTQ!UVW}oPvM<`bs}hB^k=bLUnJpb&aD=jbNGTQyEAl#?ewwX7C@^Qy{RV@4J4bveJRk@FX6WAc`HuPW1ma<KUyl!2=HYLaH@G$ryN9W^<pUQWysBe_jFT+mHFG&HhE=rrJh~_9_iMlbyAS60Y@@a0wVwbGSp}$&n4?;Jc#v72>=81jteqj3dCJ=!p)$Fx6j37^z9?+LkCN5AoSlE_^5nX&!`&}`!)G{>YM{9=#Wh>R5+nyNqGA>nnz^u#Z=G%uRV*v21z{L$W5xv)3UeN=BcXA+BOd;tGqrg9VD=23*A&}3?`F?|FyzYJwS;{pREhZI}VO~r#W(dfaVF%&(`I5KkkDzyXzI(vq%5(%1?2TDg5tgryjQK!jX6G=Q{ax{9sr>ZdRU$bx#_l;Z4SRX`#Whl`Q6%Tk{`TM|c&1taYEfm*Z(Kny`P8=90*Evj?m6VlDmJ%y3xVIqt7vxo{_4aCW{mZm^3m^PHniGivo!eT`aFlkD9hgyYbq2xb6<380mLt)r?X#~7e{7L?%lrTlCNE<+Ku2zCwJlko%uI^JE^?kw?gnmf2@BqAVAkX(bZ6GpL0JC<Z8?HUeta(n193(;$#P!Rp5MXGWclP6o+m$JSLae;Ffx6Qz4{-7RATIL+QEny6hfqme0BO~M~Fy1la?uQPt_eNAh%j5}J8GEWeU3`R{w^%M!-2FOTncQYR9D71tGy?%gD1eRK$OV^tV>QNRhfAFsFl8FT>JW$nOh83~{ID>+9Ol}e7L9IMpBp15x5~?G#D$J$f`%>DB!yu>ciubO{|FXd-S~}GPy^i538`l6pZ0XPelW+9fSkv8Bz!D2GHSz-0uj;0Mdyi%OtYd2Tni`#-&X<>u{^GuMN%jx#Nd-}&+0rVq7|^Jn`rI61Ue@v+t(~RhZV;5-@VrNOo=JWjNmtQD5)lRyg`XUR&4YZObD-q9G#>w)wqhz%qi6SwQEh2x`YM~f2~;EW9=R8FeZGSm~Nz6)AHW~(kJj3n`l@VBCI*%$x0zs0h2)?>N3WH^-aa~Qs)u6zDEq@>z`6XH>WtHtjO3=_<dX2K4ZB5V$P0<xRKRsPmlI^Noxurn2ncEM~+Ru<3LQ5Wh$6zU0#e;Gua_B7{g<$X%<Ka1<5Qp<8JJPA3;s>mjpO0cD6w@(+ztmo7x&zL!49E3WMIpl5xezxaqyHQMLE)$W(bqF1t=xeTY-=c6^Z}_;IKs%GHpTIhwnPt@SYnc`!w6Q2h39Ce_1zc&vivi^mX&lG)M8t<olEg_BKrdI{?{243mruv&~q$KIa}A}&K-1wB96q3~^GrnRRWjk!nNVat%2P8}<+TrZ-t<m+*5VJmr2f-)H3I4_U-Hg!TE(nf_o1pJHz?uAQPTM!RN#z>K5@^>!WCkUPwh8Peb3~xZBy)pQBrg$QtjvCJ&W!)hco04YgOG6sdi?4%lONuw{N7QA#{O_#c@lrELLm|^r>iB6$RhNn>1Va9Hgm@WnFHGd<Ib$V!F4n+ebJ%6Wdz;9qTH?|VXPQ6ufWKdABxv{PyWGm45YeHIrz7%5S-}7~xF#9+m})*r`cln{Ywg0gyS)qTLE`;oXi>=Q;j+`ur)<>FQ@N*!l7S6+L3IkH0sW5Y`M{SkI8dG-Dq~=qtu3Nm3uqld&0*Ir*9*}ZpdM-E5x@7ZLG58Gcs}SZQ$vq+Mdr*Xv><4}6q$e=kQ(xHF?+oaQ%KdD3F%uB+q=~_g+xifp}QUe!~oL-Q$EUVmTUh7;MRx5<*N0|$v+zeAbugzt>Zl|N3#i!uA6kfM~o5>&1Ht1A#jRZ>ajj6Epau!<z%=yw!VVR-rYG~1|dLKcukYi?|o9v+UzdzRd9flM6rG@-jsbK1-V!Ez%aN-<tIE+e5Y6+ZW3N5?S-W0cuKd#4{3q1vT@@(pH%$i6uJ`~Hnr#@s`8NTq9Ms4j4s0GjPP?Z%&{aREdgw;6<_dK$_a81s;SF!qLdI|6RbFUG3ja@{9ls3vYg?G=M&lB@U`}yZrvJz(g3KfybWh64l_Y-{1s|BI%~ux5X;+*=QLCD8Qpa^l9D^olE9D2nK!+MqcEbnToq^Ra+)U6czsg#L<v#}Gs1=f<@kdL;F&UVm9Qob9xI5_ui&j{I1T;q0#;0m$DUCO@+>n$2sVUqbOr)wFLyRRR$UfLIz`6V$cDr)vc`L<Yc?hOJ$2nFSH^0$Dil*0RE(lK^Ti|XDO;XFvsY8r(S-%WLDC3f4Gs{S+3nJYBgHU2T^H!-KKJ{8SUqkeqpOgacR(LaMP*kWVd!S_6;C@U#s%sE+w>6<Y*5}W!16perXbxvcSG3RDR*XU7CiZ@bH^<jEj(xd80%{pqlBrRjLtaJ>GO$(f-U&Rxp|W8L1n9jv+^?MtmTGHutW0)_UcKczaIRg6fu0AJnwU8n>o}uK=n^5hs_k(-L?ZVC)dDs0}devvuAlgH5d_a+rR@ONte{_BxAe@?0y;u8`?Kqe6EUp@yUZb2K-OzzMo~$Nk6fFM|~CE7x?A8wdjVHNJeOTJrj-nsYaD7CAV>`J*QCkaoi?O=%*Ush`B4Ufqj^YICY6_I#{S%cv6d{F;;cX<7fZI1S92ip}=iuYewZ$Y>3JzxdVv3c!{!&@h2582*%Kx9kF|*w_+>oT{o!j*8W`jKPO1`6DBp(;hfyrg!G~_o$rk7WZ8;ex&!))|7l#rq6~MI>?GK?5fTn+hwfp9dZRQE-G~qGC*_`67EpydceZu9j?K28CBOMayQe-(Snh=adRck!4+)S#eLOn+ZG7hMwP)Du>8ogUK9Kv4@Nmy$*qb!K`;L|E)d)Ki%}h{#BhD&TO24uD-tl=VaCEpLtOkjcCLIhnPO@sBjjy+=3?GKR+Jx-?O}o>L1ApUGGpj@_=_Xkb8Zd^2f33qTVwl$TTPHUE68_WUF=thMcb{u3AJfUIAl$iGJvYj5=rEVGd;>m})TLxUJ2I?}CjyNBrsQ~O#YX9k<~wPzv3pglIXA*1-4HAYQza$oc0KUJb-}6YOP>DqdI5PD$d$}{Nzyo*ryFai3XS6wFf2B{uR)FfBxpE&k5plBGAP{brqL%O;gkJdBjf4n7f-SAS(M1%6=BA}zQZm`p=~<HQfX)m=?nD!LU%%=su04-+CJx`wm0i(X=S~%-|8n_;GIX-Iz3mknk$<p5zGJ46|jhz21VmJ4f>-AXcW(2f(aG%T*)5-b@!OM-m2IMSrD`vFw;5tmn^mR4t~k!`CRR*uO_`n{<-PSji-%Dg8v{sJc4^{=lEEDmGV$dlz$A#w(X4$({a-cc&E2nW-rSYO`SZL#oGQ00v=seby@C@=WZMw48IOv8b_-hKU}DAv9*X%9gZLr<5}OI=d|u;^sM45y+Bv3Re58oFBj66OB0rb8C%4ACSqYC2(jx)@$Pj)%6XJF8fK<%LgN4;GU6?cVN8Yo+1cLt&;-zOzDSG7Z3Qs|MBErYz}r%2M7{(fs^UV-@oEB8Mc3(-^A`=dUlqIAxtsPWLgf+xG+%BB)*CDKdt0sCRvy@7zsev+(gkZt@zSPS7Y6ewYA#)X&X_RFkS*M2!?x@83_Ek4aEgPFB<XI}0tjrIUl#907<e3}pnwRU^r~vlU-)SV?<<<LJd#Mx@0yOdT5c4_S)n0kidZquy1#GK)iLz2-dE>*hn`Td??Ebx?hA`kD*`1nG1S;i^L0`FmZiZ4xb_2Xk^KUMP>sH%i}w#*GA!;%cz|AKADZ0)n^727Eo`ux&x~?D9_RcNxj)bNf=3``<$YA8U{_0gQ(Nyz#t5A8nixrFw+lJm*4}rH{<#90a0%q}eEV(Z8p`Fx1`bN%yalF~zPF}an|DPA<8;*06;MV~AGSZbLEBc^X7ZHq-czw{EAsMYvMUf2#womt4xcDy#84P&8W2fW%Rx!XUuNi!qzVj2mJtKKsIxX*C{q*1YU$CU*|BWC54&``<dpi@Qe{^9-N!Q|Ma@Buq5n`SDe>&}a1CTfdK3k8z#9i7rM?m7<ujUDN2Oj<z-=csN#Yi!cT_!#H#=g?B@r|nh(Fz=mh(ntH2MJvQ?VyEV+$j@#@a$*S;pDW4ryz+(_g;R`Bi(#vA9jOz*`k}Df!5GNHjito78Ma&q*|ey5Tx|T#SZ!A!T!xTKsm+t{_{SwrD5b<)x4T8Y<x3fsdT9<!;!>d7+3Fmc3PPet~-jO|A>-9o2NZiFZ+fTE}v2XdQ0v6$#R}+6toR3A(fB3A*_9NWB8*Gdy3odQBHXCcq`ZQGigC#e}8du6)+rB&&^UEue@wL#g6x26g9b!?Mk9HLH395s&6+W20be*m^{2Q6>x12$QsOsGa;~F-)BUQB%wok+u4yQ{jAa-jn6oo$ikoh9@qAwf7xRFkHmH0x)Qj3*%2hzp@iC3<3ZgnV!mA8dcE=49!8K!1G=n0?|Ap%nJr=0%^*T{)9=+w-P2z>VrpJ9d^HQSpi<O1c%Z<95%KFM4Avklhv2=uB@kP7WotO)#?#|CeJQ`RQTIR^Af1Ak@j_pA}ec8`!E%X8kxVq{$53%u}zo%WZ)o$t<=#PN=Qh#0rz`%cCM>pEfk1!n*Fk-=lRjJojYklKIwT&LE0#|-W?6jf)iyMMr=e!QA$bmAaxvc_T1gCVZuI6kgdy(M2o16s_nsUF}AeteAl_dJlG?krN?YAu$0VX(y$qlK-hd%PylH@+Yfd_-y5Z^7~HL+q9@dP&<75kcLi8BRGC<7OI(O!_BTSkUq930X6eFfAA!H!l&;uhdLf;I;R6#h7~MoI*m_S*8t@Y#g_^f}A3?lniIIcEBLGqHr)X<aCju*45T+>y=s6Ru@2oDwBfUKwyBt-*qh@Q>tum6WagNx#pkJbSsT!-PPUSU3LFOd#oZuo_yhcf6ILnI%w3$fX{OrUm>@T$Se2K6o?!kj<zT%gn?XVt73LJYqWTE~v^nYO+WR0m9^WH`<W|+$Pm$H9e;QJ;Jy3oG1Q4kt*{ERyWVXcesmsad3*cxUhS@=8@5Ny|?%;DH_yr*PC;2b)J%|)`smB+k{1lpp1Vy=w3E(20Y3tnEF2fRI&EU$6z`05-(8CjbrzdXO%QklI#GBoRPagDTmi?7kc#`qVDOkqhguan%yVynzV1@J4U&eTt8kpEg!$UC&gKD81LTC-lH7;61Y^W3j{x^rSH@8e=(Bi&@q`pa|Hlhv-Ns_Cq-c^+)71h}1eIoSGOfAL?uirHv6VAJ)xV-zfcn^P4zD8DHg;8LnMi&(uC<`!KxA+#4D)P3xe375)%<OHZcalYt{Oa2tlK3+mm2%wUfN7zF7Et!+Y_uP#>6ULdjUh08~+({G;01d60IPI?h5&?GU)ug-P{{01ZJ^&fOF1YYC`v*W}#BW#=j~@f<M`DEgL?bA)*CHxwb>e9u@hRddBpo_lWD#^y1e^%-lRDKgB&wJ<?)3!9EyxyQ)mfqxY5fyil`*$j4i*Sbip1$-s(iKYRZw;y7pylAlmd|T!H;Jq`N$W{9cL5}&Gy$34&1XKwT{0vy$P2N4y45ezbgl~-ULaN*x)jc8?^sGTjtKD7Fpnwjo98!0i~D0Ek*NJ{7D3v3wO5z5EcA1Sa87cR5~Fd+%$HstnDKD#}UKcZGbgveFbv-;o#vW$1PPKJJr0SWZ_E|71}z0@i16+)<xTW7|`-6b^@xor}7jkxe!zrVjk=~$RcHNH|C3t={^B(J&cAkjTkD>nrznVbV2CqreXbRlz;nl#!(=rF};ge&R<9@`6{@zTiVNOEv6E`i45@9%g&n|fHqTw(aMMS4L7UR04Cx9aoY3xn_5RNrYK?zvd6G`?r|@kHhb^A^=23jvwm-B2k@;o6fi=KEMldj1I`nV*#=pe(No}(RUW9MO<Ca}CS)>pcor-;XGU8Ag6pr5Z|9paKzpeMtJ@>?)g%l4To0R^$az|ukBmmx<ky2&(q<pOPPaCwH?VjSfUplBN%?At%B+Q1Vx_Sfb{o9G0YczZV&jn@MxeO#MYp0Jj5KgG)0(rk9gq3gnDz5P&{%B?<6uWT@yRNbjTo%*s>g{-&8SY%Jgd{?uJ+_huvm%38@_{^(O4NypDbNVE196=IyE!L-{C6{EVN3J+=}Ol&p^w)Zh7lR^I3eau^MDc-PS?Cpt@KIKhTinn^@l({RwzTa<aYWtciU!?8CnK&ROhaAo#f9V&J@*$)%N)WI10|HhWj<c0psTCqZiZU)L5%=|}RoCNsV7qu8H?{SYj;X?aw|a$CuUbLEfOiOFs-KmA>xda_z6J`b@(s_A?6g!&eQhM)&PnVGH);sudoqs+i2znBk_w|Z|r6@eQsW2Ph)8%;n|w*n-HDCV7a?QDja6L>k{Ls;GEhX2WF_Au;m9(L>6jKs*}8#!zL#F*6|Zzp`F`4-~9jEyZ)F|BAB<V+8wv?zlqR@-69xdF=~kl3+GCzX@j*CCLd5Fu}i1QJSfE!N_{3DEKK74oy+!T(db1k2-Tv{~0><($oUn^x{S!+}Hc4$Zzb)a0*=M>K0M2d~kbr1;FTVE(v}6%t&g8w7VIQ3<pgpW3+9xs1!2IZZ>%F1hg0f}kF1o~K$jG2yfZgmWyHgO5M<mBzkU8R;sX;H8jL1F4Ni)T#|g@krnV3>ZI63U?-P-N@9n?i581<IH$;gXFx84UcKO40~M1!7aSdjxcrUI&MZvi{ZETJgI+-MiD-RH8Bo&Mc2kAYOTY6x1@>DNS=ht0UFqn={HPhMGryxU3Fh2o7&T2p}FR)IHhX|>0be~TDB~1A8iumwKo;R&h0QpTH5g0yCc#1SS^s9dOZ>f8=(p2eK!J8Z=@iqJkZJm>cql~?HGmHo&9OgVJ<ffrl$cp(}(JBNN6!0C|^$?akA3RHm`Wztspx9Y`=*rkJr_wr5%GaoR#mgGD%q9ygpQlr*trLuj57L+1dIM(X3tytSK@*pP9!@WtnFegh4&(@8w3L)jaX>qb(&Y7|w9SZuI<asGfRH1qLGuim9msHHmV{*W*4h-w<EBAE#g4prH$dOeWJBr~x2CfFeCSelP=fv!KC`LBkWKd__R|Qat+bH~#}QI>n(G@vJ4ApjWMon6i&Yym`QUReTTLXR%fvV67Ba_yLTZT!^#?9TCLXDHW)^p#xJLNQeK%g8~2-1?08JJuWZ2799`3l1#ua0R+pvESll2FS%}?B~(pnv3jQ^VVcwRUA(%pfR5!GY1*g{2&-qMy#_eEKtyBel@`Q92GBk72X6=5r3yHy(gQ&`$K%Rl(FmG+rFPze5(6F-Ps2-`u2AL1&5wLPFnAI@r`&&y${SX6rmr{dbo4g{CacC(-?20da34A}x0cWuiOtFpQ}81(;DM|VLE0+D-8moWN&`Td4<<f+xO{cO7Ag<BH>H$^pQ1=_Z+J!-i;vij`1<?^)ljCn?y3%7Qt;Thr6|fQFKTJgCTbsNW3M-q?#TQ#xbFduz}hX1hsOj_4rwZ#8!)HjfC5l=P55`FY#;~^%doNhkzXi7{JJ=p{!5X=e1F+Jpf(N7;_Ze4_`VvHE6$D+)P@{l;W`LGEde74A|sqoscR;Kqo)QS^E<1DG<bUR%c=XA25vGpDF(pG?N0Uc@DtBcsqqNllDvg$yuMTqeh%CAdeH)mR%M^_A4Ey0@PQvZ){#!?VNOB&f?U*4>Iy>|4^58{%~JSBXlIiF`i&YL2b37x1pt@6N1E2i-~HeLtC2rCi1c;*BU7h$dM<YS3GJU&K3fU0ho^}_35j9>?EA|<6zh^BG(sb^s?u+P@Ww{;O499<-7r9Sc000+M0<(>eu(JgxXdDO+M?sH*hQ0=2~!SnFM%zMF&k83Mu+^O1R#^Sw7zAvUAtVApLiW)E_k)EsEdKLR7>b5P<-i{AiI1$=+cw$@wSA^&88l$zI3rU%re(Lr<93cBb8FT`hJ{}`H@3LSEzqWeSTU+$Wf^`%P1@NSajpJs`s87s&|HMLxdEH9{BVKoO>AQ;xZU;{m|Zox=2i_*T*a_zFIrg8h`EOn(};3ZWnd{%r}Yt4Dz8(zCV{r=uYTF+I9^|%%G0XhF2NPBlIjJf>rCb17-Ee!AL_eLL#8GEvT@hplpK{2+?~(?M+h@`LHDW68zxpT~g+ysbI&PAP$x)$t5u2gf#x5Mz(YYeQu7iE7nc>6{22v-=^WSrxZ1xM&=0HBK_{fi`Rl-umUJeYh9>V7&>z((;p(f_ATUthZMg|Tsu<pmGJppQu0NQ+iP}Fh&W-AsM=&6WaF}se@&(7SyEbUJGP_!bfq6J=4j=nUCzs=>CUw^s6@u_4<u-RR&)bpCP_Qrs#UO$5OF}<eA_$?K_AojhkkD9x-go#`JhL=d&3NZ>QD~arnC70(ooJuVm32IIZDzAS+pwFUQQzcla>-o=!Ft5i<D9U36FR$xkKbBW{LZX^AIbprG^2G;BpmFn@;(Mt0n=fdK14q=x@}F(77l;XPF~D$O|GYbwF$~G(GHT!pOI@MGfJtlxMf+dzRe~NxCRKg~V*Q9K8jmO+0<@gymE18r7X2D>48DsaL$Kj`Q8vQrP1YK}e}_t6?!@`@67g+v-7=Lnr`LS`Z-vTS-S#ys{p9DM@w4Pn-e-u=w<7I;?m-VI5&u(F3ztUxADjNn!!TVNGN^XLVrebExi^hpG%Drnu85O0Ujm-9M&>*>Kq+TFR=Ay7z|UE0QKKYHo!uqD2rN`3k!OpWsehP)>sYjQp7*?6Sk@W0*<p;1YrIy)IG+GUI`E=tY%;2e1l5O+rX1!A<6Fn;u%y!AjTKP6J}P>W>wL0LVVEZ$mI}-_b+_=?@fiPRoH-GAT~`RPj*&#-S2Eb`C|RP6qADP7J*lN*A$70}?FS<-4#{anjBg6%JY-DlXvozTV3SKS1c2-Mns5O|x0#dY3ERksx!(o+Q;&2#2N(JCHUvV(GTC9C-7Z4fiI^2=r=8Vxha!+y-auY+LDp!WjmW76j6;9YGjDjG{G5_Y@UUBdhW`2!Q3AcuZd2ZANQ`rtwci@}xgD&23%$T*oX(+)qW9JAwcH-0dpQU#_$|@Y8nnTcW1AL~_5AhWwx2_YgN_SK$S23j7y0Q^A}PlHRnQ`8<!5CVY|qx~)2a0@(6x1u6f#e?<8x6h|?of6^v5*+?*x2~;pl_Q@3SB@PVGs6%i7Fg9^m(+t+nPX&ZHl(xNCt#H+aE#lB@R<gEp$?o~+E>Z4A^b#3Yg%p>l)bXYm5-5u(vw!&ipG&9r)f?(QY4V+#qUR0ymEn(!9>=o@UiYj_R>9v#7H9VkL4yD#;Ke~(wYdcXenPq=Xkarp-YsdNSFWSkua>w<_~E;PfV-w^h^P|B*<B@kIQWi6<<B#P`xuMkSS~mr$WTaw%XPc2M2XCF&w?!Rb;zF{GU4o@KQ7)=8bj=nS1HF}XR5sv5>KxDa6u$iTTXKvF`SW9t?RcGzkiUx$dXrOwMN^UAQC6RQ&0Dcs@RA7*_k$+tnr-=3iLud7G$A0ea}G#hP4tV-`vmz@IyCwbIDIzXH@~v-ky4PHn+Gg-KFT-^^$@F9G0Jd_KVy6F~WiY3DhHs%3;M(e09O>rj{@mFc3`kTC-@F;W{26di6SqS73NY)ojbF#A@yDf`ks15YecSsM~=|W47mmRlXx(lUTxkbSr6I66#58-bN|b9t*RNv`*Xhsou1I>DB1>t@*XV29209)ocrNSTns`${Y_JI~T}fC)P0o`Om4t%|bD;iL(YgBZ&@mJLckD6(xPlBe^$0g3`FS?wP7D56PvS$mY2oIH~s}94&y-7Me@}Y|#=u{aVQ=LVa3d5nv)*4G3#%FiCbT@p%z`LkRQ}Dw~LI!+JHDgYZ3dp-n9GKW*X`sSqA%S>i{VDErgmCjQ35xrwXSo)Zxrl6;SaukZU4MHu<oXH7sGZYXX?bar>_1&(1VUB@OmeBmJgK-4cr|Knfk7fS+g$(;E`gX(?V<rk?3=oisi_aL_1Xsw1Iff6_U0$@;VE&$svMz{&>;nvBjg~A>##VR^^#pD`{=57tfZL$%N`bXFl(bjRbwFaY=ANt~B)L>-qG#HUmt1osR0sG>r`9rwErc6UmYGq$BemY^Nkx;4qDDnH^wmQWFIgd*sUoO5cojtvlSYf2>H+>GdD;0c}vR^!YmtUOKla%>H?&R5Tt>7JC^b{_NddfBnvw=#iQH%9x0cvWz4>2%LlXL)s1z7=43e?nl75ILOg>9{k|3j_fDsC^vo(-auQpzL~xwZjdUK>lHWS|Nr0oVZ30EVor6kpYll{VJ&3Q-6?e9*{95mBwogTtZ4!LT+SmwUdmT_)z5nc)l1b@G-6IZt(pa%W9EJJF`o<wBG8`P9l(mfpX1#mb%GIjSjhav5LUt)}QIDv1e8Vm6pSgJr=il0*PSLcyVM7-58jaWIH*zzCs(1^vs;^rTfsGrNpQ?`|!1Z^`u%n<0hG3NSrO5-ha|1CWqNCKwVNNPvL`Xjvv`NEnO6p^2fws?fkd4XbDe7?X=4LvrUB0vN_fP=Q$zhDnS>1*U<5LxN&iEK6blEf^IR8V&<jisUpT5rzfBh_F}~9vFsUFqRKMpg^H476}U^3~*i+2o#GVSztor0>gkPFcD#t49o%(EYM)7z#On(L>3+s4-DLeMHLW-j;l`oT6>h9wxg;i@$|Q=dWBca4<0j~-_KH4QH|C`iKi4!u}AQsjtAtnmiV~cEN#!Jw`#M^%Dexv9kMArO`EPRn!I{sXhua@#iTaUS)bK6O`Egz+D|cQi8iRlTUPwM`DR}=@rS0jvfp@PlXQ!GX9%Sus?pauj3DIUu*4hX;oY1zbl38ge^v;+dWx%lQ&worRKH%E9VZXhd(`twq^q?rgr3jRdF*c2+gO&S2mKF>=uvzG0%C~jOHZEH68+MxMRH?LYyOSd=8@_&O??+y=`xoYLMv&X+QK!zTE%3F-WuPPV%<wO?`YhY>7_(Usg^k-F5&-IVtMbYX}h|aDa)%EHCwhiJH@-arffGAtzOo(>%rq{nhlnzlRcGAZSO_iyjcbgd>WSbYyNN~osWk;bkCK%q~^O^=WLDayl2j;``U<CYwC4uV`EOK7Vl)s-Crf%%~nRXrE01*q_Vr&E|XXPbNy$oqFPPN^SfEEcIlQT-p%&FsF#Zh5v`DyLNp=}MMkeIb9p}E(PZCUygD9qDX*k_**VkEJa-cb(MsSj6)H3yhXH`Y&5aLaA_4+gkb;bac_5*Ph=<k0yNN`SNCXcBfCFS<aDV}UL*`@CQWV7u(Z_pgd#3tARJIYx2*l#?boHGT(O{+0tyV;&I%`%^P;s1<Obt)VAevgTV(PyovXkUh`temKDsxtnVf_Ii2+C92r5_~!5DU>1vL>k(CYo*OB6OX|ZZ+?gsYQi)N@pLhC|~AW&EGLQdit-~uk>~+*PCj%XDw4Rdym&TTjifnSJPyCL}r(YSgurK9T{I5sn@z@iT9UFtL&SiUgF(GREDdjTC%hTkl3gcSX*^KL;wI|kpK`7qsjyFm`oFslv9p<<bcPK5}t;UgNuO?DM$)LV<3P8AOJ=vkb)2hAOI1jt^hulbN(wlYkyxWX6Xru6<B22?UrSb(eMoeX-iNR1L#O5!J+)`^0VXiYq!hWUC{#VQdh<bpBkz=v!itO!10rh4}&(H#*P<((Sgj$ZvLpL-o~CoJRFki8E1S*f3w*P{21|uNCc7_cKdhEJ6gAwQ0^*t`=T8JIE2}c8%;&8<2X&#hvS5g=PB0+r+zXDd!-LeBTy^2tkr|8*yqo{T8H2f%8YpqS|_dw3|J+eSY08gX*KsP|9!;CoSu|&$&gnOXwqO|!S4JY>JSLiZ??qsswbHGBV4+|^G@FjLC{k@Ig%PH9&@|bg%%>t`K~!k#qx8GVH?~_+nIy3=Rq$eoa@uDeunX+gtrWy{-!BM26AtLTIdHJYF@Nx#lNCu2Ri>L^NbNf_D_q*rM{IdbrfM|wJSv|>B_rab^;dDgO{w@K8KdPqhTs5m#iw{#Z=|-pjp%~bM|3zeGMtI5Yos!zy%#`zaD5D4y=Zf7K*IiLI5p8KBY3h-~G3X2JPCxQ$!!HnQ<+moCsZE*{l`{XxKZ+ACTZ5S?X0$0#X1;WB%%zEmN_>uSh!riWI@mxjZuzOuwG;5^C8QuW<H168ko(yjup95EFza$<RL@^nnNfBn`S@QLo86FdV*oZ~)d2X-jS*GPZ1r&S{upi?N2Z=i$0P)J*^69G^-E-J(-INKuiW!S}&(gHbiO%DjqDO70BXH5H*ee@o$=^4e)C9{D?#0-)zuDmqLRi{9_|8N(FCVV9(e2@cUM1-Wq4#^e+yD^^$m-DsHELS;irHnLtoG*HeDvN>d)e8f(*pRrgbr<{*y?b45%3G`v-mE^}sQ1gJI7t(R3-Ij!mN|27gfA#nS)>zAou({8%{zQWFCxTiXpFNo-j8esHPPK>|$GHE`HWB>=u$0ksktTYxk_oaJ0Kvw_X^_U4cp*T`BTxgCHXFFBVX1@~N+c}au7{=59rY%)Xf{4~6E>%_jK>hNqGSjkz2=eDZUb7errQVs<!JVB9H3RnF2Q|d%gr*r9Tg6a(Pqss_AoY;>vP`{ycNO^y%hgA27_+Es#L&=L@YL`!A`o%2SkyfUoaiv*oJ~S7|3oLb_{IK!!50Yy;Ls1#<i+msdMv2agGd|^eyH`{pYETgR@%GGP^0m{{BaRHWZ}Ih^@S^te>JY-OUIKCNi)T1?L~^C{F41^~{}I7ghx*=Bl?}DJl@Bj1wEO?g(Mwa*BT8=<DRMJxzEBTs@DH_qcPWcP;}Uz+aC$kTHrQD*?qjw+vlPlGMU%tj*oYBTASNvyB_X(9!O84{I@}xTh~3!HQDn#5Qhp#bni2Z@B6xLh3jx4?pFPqOr_-hu=f3cV)1@VbrSKl7iYsvKz8XU}2Tu$a*nWPXkwG8VRPgVrG}zS9`lGXu6T?V*ZZ2th=3(UXk4X{TQXU0<KCvK)c#zKYl92Nxal>V{FSSdoXvFxb|burk%-Qs{yaS$RX289RhmXw)_)kzsQE}xYgpGG66=Z-UW!n0SZ(sg8?yRo6!}L+eE?`W%)Atoni1>7`-MD38VxuRQ=!CgoUtkP!0}T9v_>u1{EPdZDHU(3%weC%^?E8A%=ULFa=5YB2Nst7bXIn<8+80%QK@-bzOkTdKj@C==(prVaH(C2ZO49hDXS6`;SIN)hv9FjPlp)m*ecg>*+rJ5%$ta)HRA@KW!U-Z@pZ3d^GVz4cy%=&nV&NJciq!O;|6%Z#1j|BMG9la>YlWJl0Fng=6dQiK5-Th163*RXC(tzh;V^vPu*WSd?Ix%<6G7-j|y<=iU1kqm_4?J+ctf3P^ER?IlDv{8G=?!#*U`N+?`Ay$U2DlpE<B4(BGBjeP0cpp1T9AR}VnQC`MQDYiSpU_8=Q)l>Qs%ceu1BJveNn2!V5LgDh1xW>B^DP$9HVgkJl76;R?J~Mbh^U~<OdmPj8@>6<{{aJcbBc>7ao!DeJu`dY+IZ0kd5x4+qR5GQ?6q<#@@9CLL#LoL}BD5Ls43$R2#rbE|fcj4#<JQ;KA?BUcFs=eudu_jR?;PAN1COQd+BJXw*j%gS9Go!VF9~D$hSJQi<%wj^^I!Pw?h)^^pNa?4A<f2P?FH(1ZAmpveFqds`iLND1$kriBrT#`4B!FNpTb!8hfh||pD_!0t_Qm*LCJ}lK=f+JlFI>JzckmuHr7tk;mtM#jx%16Q7sz7`0_;Z&k=}@jlRm0%8&1?B0k?(lD$nv%fbU&*wMFn=dr{B)c_u2EL%O7^*w6mThs%D>6nBsy^S?&E3`%xO`(KJIBwZF&1^}NL>olUjcux$u5SD+d@fE!5Z@&_Z)Y}wd3Jy~OOaP%1TJZ2+JMZ<-;-!`7FSH2MS|(<dZxGTq7R(`74<xN!5QWv4NHRvDz3*P{cIv9U<;}mTb*QBKpbE0Q)iR*<|?k;QA*X;2W-4{C6;1#W0d+o%qZ@&TH?i<9I!Q#yzwy|uQiVHYW%77jtUR9+i8!qU+sL%=R_cGNTUTRC~@pe$fDRopOlRfWF@y~P#k-PxNYmb62z*!ua|9&%Z{x0MDu$X-(Lg(sWHSDj^{IigADdiTH9tz7GfPTt;0J#^txwtEcz?O5)uZEPW3`v=DOE^z8qFe#M;?=c=Cf0OhE=y)4ptU7t)w#6}qQ%`C9<&dm!its^cBB-kfa{mF;cM4|uuU_6sZK*xb+I(Qi*`1LN(gU7g))Csb7wd~x}<cDAvP<H|c97S?|1&y3T51v$2}!z{s7Iy11oz2(zJfaGtL0EJ07<pQ7jD+WQLUqS!zrvxsT0CFVAe7|R9*-ZI56&D(E@Xy1rh_br8iVGrlo4~REk#fY|o@{M&n73V9s!h1GYeI%Rg$lvY;AefaGQ)lhbtUcA7gQag2UJ8!b(cnEQa{?#R2ZRXM=bS<P$i3-6B(hYWCf~xk+7T&aBmh#U994jS4|sfM%@g1q`@2v0qugkJ@96vsdq|21Jc@i@fS-vUHHkTxW`w_qbZzZ;=Y1Xn{n7)q5X7(gR{t-+fMkPpiTmCrpj(NfeOO3xda@>@jgP~q-US`f;^$xn}jB(@Q;g>?54+Iu8nKH1g6xaZYFd~0YWrx)CMsu0j%=~MPv<`8^x+5uXHNXTq&28>a2>QDJv-eI!8svO3BJL?k2Tr5bu=O#tw%r(L!BH_z}P~{`a-?IKbSK{jvLbz(+@T4Pb$5)=*xSjm2xCbd^FAn<ICJS6i62kt(uvi3vGlIAR5&)+<65XA|#3eT<o-mF-}-yLyz5z~5%MEOTb(ZmWc`hN7D*^wPiDHYK$|1J=J4z8HWR$ZK1sW$*+x(1G0+uzL46#;yW4-al^+#VI+er;ZXBFDQ9Y+UUn)2p_`IWCKxQWio>TNyVWqsXM9m)D{=>ElVK$NMZ_DSA+^5vd#~+YMz^vAom`q$wH1=s!HId@tD`3?=S(4r|0N+ut*5|3T90t3FHySU#RZuJv`zfoW!+;Xf{Cs3u?RYo<2vJIXFM1#$2dnWJVi&k&B#dT*tJ_OD4ei(Hmw>&L|Q{+S9tPhZ{F85K^8MYS0Z$l(=4{cHIcJa7l|X1jp!)PEtCY8uynSH%HaCP)QUujL%#rq$dbBT}A*;!3WujS^flJofOnRoBaZO(E6Ccj^nQI0@@D@7Zi?n4B9jtvmkQQJSw7Po#T@MVK-8aQdAQQ&RSkscR?>+lz{8ug*ThHo;8}*+nS7#d=q2INVl(dIdkyv%+=R(j7BB)wqTR4#Eq;o16m%CAy?x1ioJ1L9OCTE4n4jh)Y~c$>b^(a|H#X~YfyoBLGAP%|3Uu9fB>KpFfly}{%AhXGl|gyuftYu%pL8m56i$E5{LNMk&LfQQYf{W9Q@)~qO9~h36^P<K5$r?<U1Hn$tBbi<!Gj(m5=yf?Ggup1(DMND=*EtdxNU7z7$>%eJ`K1w5IeCUuD#oGM~msh#U?jI}Ns?w^uY#T(fWr#c9MO<HOx@wbz&Y)AlRPvK5k1_=_420-hbBmr`?7BmDfEsHeJ5%aY5<rdENo$m%c}560Crmkw>k9?#N9>Zt<C^yu8-WF%qK9*W(7Azo<KM()wKHdX?21-Uk8mmn%pH8SfALdl7M<~zru=}XeD1@U#sqCSM08}$@oA{dy#N1Xo#$f-Pt2%Z213EW6(&bNxdEF)7ZRj0-9g~rWr?n|bSoY+$hDI{=i9o)f?++{qX3QFC2crMm(Djjks^1$=OI1+G2V0%YFD;N>^*xlo2Q9!bNyiPrw?1P5Xr?<mfV;|VoeI=TNWaa~P-%&Dfetl{&ZsSQ-T{z{h`uxWqh|`Tvx1z!d8n*qO;vLWb8w8I9t%5mIi}9wmW=vV!zsUe*nMu9lA~)i9+>urxv}~zHHm4Lx$hyR_{*Zs+<y?EOT0g2j5J@)j&d-v&4I?qgr+1mpB!49g6LjGP>rjV+bZwE>&FFgjFaUe!gniu=)&5Qa3uA1~l>;>#`IDN{K5tTHugYx&+uJ6Q;N<c-pDS&52C`8~$*W!;*)@`s9|KEqit+~JUtPkua6lb8<%O|3U#+Zf`w0z$@j4ca(|FJ;b|muP%_8S?SF8r%3Cd55dx7Nu?ZJf#a7Lp7R*9|sRsY#t(?u>h%HFVg8<;o-(x#yNmRX@+4&Q>K;SiTX0g@=|V5tX?{Lop?-ioF;Qb?nl#F$)?k~GW<TkYt)v8n$POWscTGk?EmU+Rd`)!j6cA6io^l!4cp<Zy31szegkn##eXvDWM3WbiTc?j_l$5d&ZpOH=!Ox|N(OE9^;@X)tDmVBAqzfZ;BFKF$hejIdbyMUGDa9B9T&nqdmgtbolUpal>#C?6b<5f@!DH~_@wJ;Fg3+`^IfH$7+vppF!(LpW<fPwN2C45|_DQNY#E5@ZW+3%seVv}=qc7cV6pJdlMZ3FpKvLei@r+EAdW-?jj^tx*rr=ocyZfs<`_GW${=hZvZ$0qNSTwf0V_bUf$QP9&t~Tr{T#5ahuyl{)bUgyo^L;Ba=c^R^T!kn!b%Ye_E90+`Ob?wR2<kby%xk&v3tEKpHpGxj7f`BWHAG+(YA=^6@{$)n9?O<i-@!194PjpYJWU^@U2_$*-)=Hn?@1al==oyDTQT^j|`5#HBJQqClX%=ua=Rx{P*TO?U8I9q$fk^=!f6C#y_S1fMcFj8Kk))7`noF8G=+vxdDUp2XMd8cC4Q6|l4xckCu9q2fV<8c9@M$)n|5^g9`N~ZVu);b>9F@(j@)E}Dty#gBR<cwY!E{seX(S4X0#+2&QtK2WK@k%zJRXa;@7F*bI2qf)YN=Kr>MgWcEd6-vd*BDQ)isk~VfEtgONzRkW23mY!rTNZhC=o21312L8%h;5uWH1oTlW-DfF^B<MBkEKzPZmLgzo@edSZ&9QM<1J_**gR4xRQZ@=jcg@<#-0wcQ+}_`dwMi<C8m$&{NPmjNjADo?^h4<$L&qN|SJ`N1v7O>y&)F{aHWG&+r?C7M`}+JCGTL8wJ9i2F&{l#1^(EL})d-JPHyHl~5SFqc0=PP{~0}tzyuaA+E-st;X1sD#zwdVjIw&epWmVmZTAOnw2vl%IURJna%F`ZU^gAmEaT<G;@X5`g29OCCkE4HnI;i<^L`~g*fu%`n5oO2N5zoP6594b=Npt%+06hN)lsTFD9Ve?TgR4+lUW>yd?SiUz@F-Ep_6!vpeEe${C#t9Pw?SGuO!Wgl$U02Ouz^FxDEIL}RO6Qb}#Dq1D_>#{xjBgD&Pl)m)CUJ@;qwZ(9XyKrP?DaBjOL=Nvc~nro%}`26k|xPC1&VnUaTY)tXtTf}34M8&>KY_<g9p9>3qqy?s0gG>IPA!7%+C66+)0R1RYy#3bTvUOEPSi`k*ZyA<6ElIY;O5nOcJW-|Me9=BVuL81EV*UhwNt!Epfq~tYP@nacO8Y!yu;Mx(=s+Kg2iAIYS;<cDMBkif;#-Lq>#b!7u)SSvbRA<x)7KYIV(mS0>;_&yYe;g*I1L`iDOsef*81o~yB`ukXV%(~`I9zqy{~g8)ju@tr^dT&frx20f#GJ>gXfHHj<C&}DuwELS6A|~E@>C`=%TJk+oD&OiX}@eY@iIV>`VsZiAk7vU(^FSl4=Z`vWz+5S2g2Lf-%C|G33@pb;kSvq8Bw&2uV7V%_IpZTwVOZKn>j8Mipq#;hW-iZ_{z(n>5n+)kszhg`;XJidEG-dphf_ow5WZldj*NO|y#_kXhD{p(23Qu|8$C98*3Y*br0mAuw#;UAreiI)J5e?d@ZZ;zdVqW@9@3vSbXso;q$`7QtpL4GW5IW#QPv$cI55H?L73mO9a98A6d<5FT3eHRifzSG01330PzAr{73drT0yw1%U4~URmH59F@Yobdc@m5LHGAY3(_Qt<jRrR%-Pi_kNhBL1!40a$--iL2sw`B-lF}^)3;;nWn)_=e8pFbz>Mj^X;Qt&nH!ziD`1nIeLQ}Gck{29R$VqUSxsR<NQ;XM<~`TNI%Z6iki~6`zR&IVjfFN#*oE6$=%Ye7VglF(Po&6xvB_jWvSV>oC{J6`pW#}>s3Cxh@wk2r!FuA@^(;;>t-G*6qTZGg$Dx_g}!SnGa5%h9^~3lSD?8}mSF>jE;y~gw1wX^nbbZv*mha_KZgAsr9~Ts6m1?3m1Q8*9F2s6BZl5!)8dC?gH8!bm+4-;7uk%UF=z`mwrmpkrWy{m?82(P70DrFKUM=h3bjWDTc4tp?7~u=eD`lgh9e!8t*j$)5+&UODcxk{0hiL2=0_=7p5j1eqLbP)JuT$r2^!EYb71^VxF;b=UlPiK!bPb3G-vwS!qHe|^0X_c|I?>i(KunNXIyaxaA=pnkE9y|;5{Bq!WMJ0z{~KAo^~%X1IzvH`%JbGgz|T`&eN#7G-_V4c~^8FOSQ7v^m%X#cTkV|lYd|oCt;2oT&JtOHxbp93Ow5p9=Q3ja}UhWf%_a&mrsB67ucWknf+1@@cCQzqFWj3x(fC-No509tp+u;ll@&q4^eDj7Li59I@}(5P2&(h`#3e3{|2+n^i<I_3__nuf-^+|z}>m|^_39sT0+_>!W?ELYK+W%1dsi?QenL^XmKY=;+@x2O^4B8QnOKGBV>5pDqOs>m_ex^mtW6)FLe652AjP(n`9CzGWwvbwTpxNLevUUn!Yda=0BM4l}>GCaZU529!M5C=Hq7oV<ZjS?t^<4#KLQ%`dpG01{=AqKZ15_ZA!A<$N&V|c}b!)hwY!uf21vaPjJi336*3ZLV9al*)^J-<A)9ETifI(MLzJ<<p)HB8H3s_ELkq;IwF^%LdJO~jTIyRe~MmB#N<x#!4mGIJGn4K@PPrr|4=3cKMcWeX&K`>a@2;Jn+WAIpttwCv;HOmnU?WQHOsZ>q}_JgfXV>qX<Ws>M96Z17TEf=m#f5FM77q3&x)d5M0tYrIu@=S;j}a~Jw+RHA`Yw0Y_VZ33!i9tfW_70s$`5{k$~xAaw;Spd9dewK725#DJ$x?-mnla=?jBl^!!mx6C-3?Va;~plp2_SRTNycm`3x-Rj2*z-<?+Mg##VbC^}W%SW3H9h0ne&+`%4%e}Qnf#Fo8qjW8v?Ul)*(5<j&?nB*oAPiUW8bFTG<_M$-Yu;e6P0^(I8M(Edb4STCcoSG=W)w0LQBuFZhk0BJ{l6~YxWRyJ7fp^>YFcx390$-?I!I5@2MsSK$D$rvE!A8gdZA;`YKto%xa=)8anMUko_iL0#A}^##uY|jt+sV9h&?L3ENgk^?QSu7r)Z!sqyw2f}c6Q&wU^-~93eOXsCvB41VLIDT3HssZ<`ejU<o;)<ia%G;4R&MiM2f2cK+?RuixYQ_+x~3YEKs6>ExpO7$QL%&P^U01tiBRMPtmR;#aV7<+GcYJwE$&sjvEJ))3Zx$&=$zjMD(j)yqKAaBQI~8kL(@BnUDxMxtT=?{F6GWJYR`dlj0vNPOw<ZnrSTIB-R>`e8x632n^io$@C#kI|N&d4JD6RohWC?&Op(eZ(6d$Ssg-YJHQPiV?{Ohv&=rC6ITtHYwF^+ghFyfxR07Ud1nxqEd>x~OcQ%U3*QvC+|1}`q?}$EaFYzE=~|L*1<~(XZgR=gj97FzCmk09**0`x9u2@8)RE2s!3T_q$=D1r+XQYVMUBbR7?NT-o~`-{4JNA0D9EDNp6OQcBscV`^pC<b#LS%!aTw<$*IV(2C&A=4kL5+0Hcek(;b4EaUr5`?IsRD*042x+QK5oM=t&5Ru1}8Abi@X>$-iU|YPz^3Bs!n>(-?m^f8VnYEKLvL#4jF((#f_m^%=i4J2BPJCK_V}e3_e^>k6o|yL~!5r?NC{F_`V*csPyJ?V~(><n4S(RBfI<B4?lPnHET@k_!HM{_$zO?4K}ux(AGfBo%`;nmlf!M8%*3-qTxyJ?P>+9<p_hg;{z%!dU(bkKVys)1M$XS)4_<&)bwZ83V1qP`Hj-E_$mJpIa8-fkMr4g6ql|$Bz>vD8PrR)xJuBtu94#0XC3`Zn1exa)}~)?Sao!$IoAk?Ld&}T-~2njegA-4Wz|vtZU;1MGey=H<q#H&lio}FS-Ozs29aLIe(M4nDww07yv{K0CWi?KVT?bKHesb8dBF)j;CiZJB!{Fnk>O=h0r5Oi)d3U#-zWBRFUptH)N$|VXm}SWQ*R0FwJ=lnS^27gnQxt6_4&Ub+*XbD@MdHolxH`y8w`xwV!7vR66tT!hD+n_R$($b~va*=<b5e+t)mLL^?xh5%*#qc#Bk!LCGM1VXE#lMRH*%>G)1FzfK5Y8Dt@B@+MPk2EnR%%<i`@-SEokR5&lB&RHA~{9I`i{rA&3EfBDx93q2F>QHS;9LBlS#p-E%3U137gm*~oY|JEg)U1jgwc1sj@J0@$Tq|MapS#@&sZ&;cb1NnYVOhCva~^Z!>N#D7nlVK2Ie;gkuu+_X+9nGkX<2*)%Y=Wn=#I3jv7%47a#`K%HP;c>7s50#st=_TXAEE;-4%UFpXYl7FK&lJU#f?D*dJ!=cNjF8mWfBTeRTN4-4JuG()q5gCPdNh+M8JRH9yN!#779tr~f@Ce%w)L!>Per;dUa?<>mWgnQ2|qWv0DTE(cUkiWSf37A_{tn?L|Snu-bDaIetbrO{an`)ulS@JdYU64&`sV%rE(Uw}%({Oec76W0c#$<~sPMrjLr$!10m#|*Ba4~^ni?F2*Xlb5%hCsf2S2kA8snR1hJ@M&7!AVq&bvawOzZbHvzL%>;EM#d#QhQhv{Nw9{@qyW7bWuY}_ShxIpQy*h&DM~%xH$v&2)R=C}*-qAZTk)V6l3|w^<u6@Ti*;~3qIUg@b@;i6Vw??@LJxXxu2|e=l?vmUu12bR!BVeET+!dV&w4S$akAF@Tf{hLqfmyHTQ0DR>JejW5_m0QE^t1U$70krMp>b*v}_1(#(6kTSo&+;X;ox7OGVdHmY9yCR*aSYO&dm#F_<<U|4Y1fo@9f8^|Z;s+Zjnn@1^b<%h8iZL{blmkdaF|+}VkxvQ3)>ud>QsBAP(T>c|WTI89~w$@-+S7jN>nxrbSlTSJ=u;i{sjpmSjB%_mjEX0%o@(!N?OsxfJ^+NbtDJxPC^i||(fKnI8qw$h!9sH-Dp<}4koU>)--5!E@}_}2F(*ch9Rym%fKU6{?&yZB&_<1^u|oSXD*0}pEE<G@Xz#TRW-V#rWODw7xb0%jXMfp6s;{_>MKUrhP3&kpM*^-Ei<8e-Tx^HiD&?{Oao;=FJJ<&GX&4J5#zy06o^u{a38=cl^;`mn>uC_)~D#sZ_U;aU)rn9@OXma_aoL>Cu%7&hJ(Y>S;LUVygpRhi2ns*qfFc*V<;gXPOOmxWrE{vBt`Ut(R8bepDYs~djaTuID(1~O!BSZjF10id6BfrnwImc+im3wL97J2_%wk2Bb-5^o`79<%_bf$uDyu!u;ZIUDoWPzWbHo?L1Zd4BNZ>z?J(5b$^gq9?Mgg}1cpwA(?WmK-WfcTefjHbYC^F(+oyOsgOFRZwFCu$93QrYZsq@Hu>7^Xs&J>&8G@`|(ux+P+-~W6$X8qnzFr_)Q!KCS>VO0$H;uR^0l|lJ5-)zf6EJ@s<}evjvx?Gmm#Y3hee@=aiCSBEO~-egDY;K8F$X?ggi(623E|U|6Ognrp$(+z|kxD!TI0+be+?Z|e6M)L^-pw9mH@Chu6wsho0#<gnf&L!hB@tuCBPX3a`b#N!S*gyJdFs!nfKRty|dyyqsp)z&<{2*7{$2pLuH#9LGF=(KgFiTk#9{#hR!&SNw&KFEwyhAI@p$}y7?3=Yb1qTVNIP!>tbqYnhqAFAt8P?XDV%}7T~_h;OL=pI-Zc$Srgsx)6&i(0#-!b}x0=Gz4KOkF@idgAS}uoGm;I8zp1S_MK#80{{j(H_Zu(Ux>;)h0HVJ~1h-A&MqkU_HOxLtFi?Bz94d8Jn2u4<M&j(dvIPw=JiEXR(`;;3}zOs6*nHWMr#|n+B~OC=FT_jF=SaZ6<~4#^#ZxZ-PT;I%r$H-TZ>YRG#|<^Yp6}@(10T$w4ow2fgDTYTmoInoC$bX-dHt4bEBvc578Bg}osD2rah2alt-Ds%tvb|2Ive;S|_!gu;%223FcT>3!MNGEO|76nX*oOdvBt3r)LPQ99Uti70zY^QFJdCG^e|GNtE8Wm@ND!P;_lDqt`5+2j|d7*<_DanvcyUH+W%8nI3j+ylXzf;H}RR}&8XW($p^I63$Nm#vq!pt|v~KcW%p0sn}h{qH%B*~y0P;>6RIj=f~4LrbPeLm=TkEL;EMekv$el3t!}h<XqlNmgExVhz&b7st|e4DN^L)lAnlg?)ho8c5I+KlNmmUTT7aSGcIRjYHF82AvxC&J?=9gFWV;G7`mzmWi3m4u)ld-MlXypeQj4imvuJG;LouK9u}-f!xVJO5AnaP~4li+iQj1zSd3tL4B=6dz>1wzQok<eqbyk^&x@QGLpHRB%gO8D5_2u9Dc%y`U~M<l1!%JeA1?vNj4AWzm_(ky_lKV8T=6)4t6gXj9j<*xJtdb>Mn##`nu}rWpoGt+hVa0lB~kgDev=lnbO3<@<KP<x>J1$;Oh=3;~A+k&^YWuz9l>Hkd(UBLMBO9iJe8w^`Q;uuVdGdA-0hSppViE-GgEzgUN+2cA@{m_rb{%aA!q~n^F_x<-}DK4yrK0me6@^nb_g}OzhM+yt62GooG#}bF0Uy(alrj#rS*5k>k>4al@{nCp7cJ7U${_2>EJjm8l-6wRWo#u~<*MHHCdmBEz~^*T+{Az^zf56FkIUR>Xjf?NCbrR^Lvz;JGo>A)?ngz{Qjbg*ng;YF+>_`v9oL1T<Xq&Dr1VBxpT2Z-D@2X`2}9&5<BPXg=sFw`Xd!prLuKNk`lZFSK=7lO|bk#sZ~(93~38`y%^i^4tedj$qh9|8$`|q)bBgYDUw3Ar+zr>xggC8cj;AlPzL&c`xc+m}Cs5*9=|A7>d$M4^lv@jBO*5AY@%w&pX<F%Out(UOT1_qTWS^YdlO(lk97)=h{^w5>_P1=A|Q*-G9kc>sGe*HiKO>Q7a`#YH3QLEN0Wrbt9SqBNPq|1Om2vakIiwp0rW>_ke6}vb1JgAwnEIP8@3nm-`c9kqYAV+7VChFUY<AuTrLBR&tH=L-s|976Zr2M#@W4J)Cg;&;5~!!QZw}i?K{D5~YXAsl)ms^fhb!hG2#a+tF-o-q$W4j)e{gH&H9pDl~7UbIpSS8>o%hA9ir>qMLWJWUBXnhiHWf^aA5dNJf!}DVFqtE2b0WbGLA@AXImTgvMK(ulj1y7104&)Z)7IM6@1E)S(is1-^;@p`*P!g)Qd4*=$L;*kohpsl#-PVu<eyH_-(`bpB@GeCT92$?M=PWcsDCE@rEJH^?SDJcVAMnR0u+x*YU+3QvevL`ZZ<aVpRPa`}aNx(%|IhUp-x8ud7RJ1iBi>|0i#Sl}M}bbRD?=4AN!Ir||@?Fo#((cNmFPQ`!T3_z`j77DQVDY%P58eBx>nHTLH3lqm{E53<un47f6zlYEbHvyV5l}|uQ-qJDqNU%Zm^Qn0mJs2?3uHW4JjJ*x!?U^kdsvDe*7@J2p-$BOI&!8m;hXR8ksSk>(T|&(R42{4YC9-~KZLJpRUBeJIU3=e-;i`+m{Rj(09is{Bb%YEui<rVLGO?e3T8*NZODT1M$-hv&i_pVRYY%VuU5NXUEQ>bBp29Xa&p6Mm5Z8R1SXU~~sbQngUD8SlelAC*<e5#MY9)_udONPP>1DCF4cmhsYgzE6Wpk>irRG$fN~%z-BjN_s9eojXLP3&VZ2gP4i~6kaH06~(Hd}d~)CnI^$y`C5ODV^{TfHdb)re@g#%LSCkH0GIT`Bb0U+m7*Zk26~=mBu3iT;dIL0NNb5Wm`g-G+gy5D(V<d&>CH@;nTvywr#!H%spOC+9C8+^=N?MrGsDdli|sA1zR-G8$KHbqFGH6VQsq%pn^oI7ct2iu5?3COQcSd=iG^JG?wfc;>--N@;0P*-A0|Dax9xN)kvys;y_c{Un^nQO=;LNSqr<l{|sgQbx%XSwB_=K`sg(W{e}YAdp?gWuui?v9%Ub_`5=n0pC;*UCi9-sRCSD3|ezdtD&ShT_x*MH?;z?rQyLbx>pN?p-t4nLqCj(=KAQRrRuRS!_RzF>cPM<^y&sBPu>a!Cye2hh3Wt~p|R%nU24%FxtzWHp*%xjuQP}-edAos+4d78Ov~Eh$h}c0z|SD;U5wc*VlC`)so^M4v7ajxgwzIB%n^JMvd6(89UGJ2EDc~X!L#^b67cPVp*r!%*eAN3Q6Tq*IVRtxolaKS^`p%=`8G-X6Ka|H4{4<UG@-Yp;ZylZYEAX%bo9AI*&1p4!}Q6ie=orfMOktL+v|3IRU%l&bJ7zUgF`%7$`bBLxJ8>3M&`)5@fj%xdVl!m8X>L>3X9>GER&Q|NL>eJXfchR@0L#6JR7D<*uo?CchU1*s6`5+%0)2t+NAEEckP`6UgJQ|4sSbZAELIvGe8y3C#y3qhbx%Bctj}(KWiCI?FZ|%ZnI$vb;!dz8hkl02BoJK(A)@vaM58>JeuHF&d1&_b9@i82&z3wBFr5WRFLzXtP%?YYYU5>Y2kk<=kh2pE;JD=<K#8-o0lVCJ$M%#ix`o=W{yUY!Cs3b#?6ixQSQf@1J8pVK+vbn?W`n-LE>i&mK#7i^BckNxrGB@6+VK|_{8QpK&UHzudj!|z|DKf+(DyS@4)|Q;SykX$Ww!m<zy%#oN!ka)TlWoh^$QPMVQZIhh9E6%psaLUos8F^7KrOMN5sRcKpGDM^|U~R(iRUu-^JN5uxw^4z<h(;kx*9d91PG7R(iiJ)%pqOw5yO%`{LvX3;+MPZp$CjCVCVA*cC|G*%S4?pK%z6y-R1zHMxFbj@5Aml#bhN5nj(Dcd;AB@={01<#c2;vebDXU3vE4CPs9ktKxem)k=C",562971),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",14558},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151582},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99860},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
assert(W.weeks(os.time({year=2026,month=12,day=27,hour=12}))and W.weeks(os.time({year=2027,month=1,day=14,hour=12}))and not W.weeks(os.time({year=2027,month=1,day=16,hour=12}))and not W.weeks(os.time({year=2026,month=7,day=4,hour=12})),"wrong weeks")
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
