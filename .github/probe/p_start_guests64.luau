local PART={start=true,guests64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpk>G(0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^(AT1bV!wN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caT?C{AYy>Z#|31g*EkQup+YAfAlzvh5Q)k=v`t7T0Z4EMQ4oF1RA5I$N^?bd)MXmgU$^Tn%4G=zjwhF<8`}{41?5^}NH`8X-%yn&vA57csoBy|8Z_2o5tqGs{Z$5R~*skSgc0AdpNoBV(T|!OggX}b8`7x)do0}<Jq$Y0U05q8t3AUy^=vGxnVfueTr|aCGrdIbFguf!sp{$8Df?}u5?5Us9?~`7uCVZXGJ-=hfy3aa>4Es5?LyB@&;E+6^E)#4C1wzm7<y1yNwb6cgK#@>hJKc8v4HGve-!670GCX1WU46W+U0dDetDVmCX~Yns*UDQVEC`bcS1PK>&^dMe4g0-gC=uy@LRJa(ZD;2&mwzs!pUZVl0w+t6;K}yBesk%X{_`{zJfN|lL1RG#8Vd^0SWpo$yc^hQvu|tuzfN9VDVpGAdr?x3{CQ<~c)+P5gUfQS&6Q=%b*=JB`G(4a@F&n4y8T(%wQFx(+5ZeO5wD8tv0o}Jr^+o>ZIX$^v3$+!|Giy(`udR4ai@AGmQbOs-{9_BA-6;XRU*BrOzr#4lHcn3a_+mRf$vvDtV(;~N3FS&w%;F%75<SLVi*Pt{`3qF@B7GASKEBS{X(~HAHTQO>fnPY4hSfqfWwi10tyiDz`_KA11JuM0S-V=dB6cl0}h9TqAjAiO}h~|RNUr2^{#XR1t8$4xTU}b=u20<Yuw8ylIN0n^S{??&OhB<gu%eKl6`LX?YEmaM!VN3RPNl{_ux;QCyt&n@79de>#O*kwFtBtfpVuV)?ewqY5ual4d657`CK*KXJ_|Yj=&b^K5@`h2YbKA5{HSze>Gd8i{pL6PB1r<3OYCkog`EGDuotHW<<RzBTD~(%GQITR+{mTigyvTH*AM5n`-JBdl@zd%*LwE?;v5yqkKbuNv<mA|I>H8l*g~LCyuj|)9FKISNEQiw5A3jr78N`fCGXCi35R!gsJe|YQNNZF$<=C-Y}86di(nE+kH@?%%58ZxyQNq&-7e=x4t`b*1VI2-;(wBFVVJ*DSSBtWz;vtVH+<u=XHh>8jXCv@9F(>&&H!B#0hVrm3ItukVs@i@mjNlQmOp1R!U2n!q4y-N?_{0_X!GG$FO~ZLipaRu-x~C$LpW&<SEOK@jjL_rAx!@*zK+=gnsSYI;KuinJ8vaQpnM)%!R7RrgVkjCNJj{M|>>`PRTEzi;K)8=n{pR`au!2;^*AcZ*|L%+wv}UPvQ>E5p+e!{8A{Be}=2{`NODUz2|to{hF*YzOB{fr5M5_<xSN-Qnrq~jFmwVfil`D(&K%_1_fNn|HZxr^Rf0Q<E}q(Oj{?Xk9>`F+jDo+gNSwd`#*UTcF?^!Spipl6Lk0&>QU9WxAi_`W#$Lr(&gPLxnCVug>YD1pHuj)Ut3+v+IAoRD`s^~Z;sjXAzN+=T*)_c!cE;!)FcK&>LdwB1n3g5Qsv}{Dqs<!WoYAJAs{Ew5?7hJvP)ZSc8&F7f%peVvaw7^=|T1z|KNkvhCXdAVqnoK;d(S;Y=m^2!tD2y!-wvk=1BM5<7Uv~5+5(aOD3@4QIvJU3!$0IZJV+Hp<w|-k<ara=yKtGA|6nfkVq6BY>@Fmd`*)^vnnDBNNpm?Lb5c^L`h;!Boe|6rht?X%ShhDKtS+jJkLdJ?PBR>UF0TJ(vot6tjMSc5pk)|tP2E+AU+R61q+V{%`gHyi9(D6K+O=T`@s@Hpin7gWMpLMB?6Qd77AfO5yB&NAd0;}<RjWhL*qeAZjtQLN*9icgu0Z8=o-P|fWa;h5HYn*2xtQXGLfmZ35Ar(_&kv(0^yAj5`nx*tc&lvyLAu4!?WT76-22$g~S+%7wz>okYJS172k-lpafyVHf6#aGZ0oGOhK^0UyZC7VR$;07&p`9lF5-W#RrN}L7qmE#zrwH0Wzk1@<JgQ9%9OiBU(JU5-SV_qAVRt1*JMrN(rK9E)NcdhseSbfpjziacHZcO^}>a=n^@dOpi`J7>kR<#QVkyu>!+@aDf`wIKTi#YUt~gZtKh2b|Ig__9m14)&0so`*KtGwbS%bW_c5A?QKgc`uy29^@VWR*{O4Wk4cuhxnHN;{ITn0jbT-Z1M_?Cw^o^Eb``g8VbcVi!+R?^OeRksWcTa%{Y%Ykqc-cFK~;W0#MyoLtbHqUy81LrT#-xR_B>f@-Q-`X1JZk@hWS>?m)ufv)}W?vYAOK~`5&+cWR#E~V`Sr><Wb%`@212>iqQ4lhj2LhB@&lZR=Xvz;;()3&%R&kTK>2z)T>b5E1|3$KmSXb)%nB%&wZ0f%^bM7_`3TrU+Sm2%ycqgM^Wg^_K_gnr5kzfxnB~wyA}oH>DCCvH(L)zO@Jmq_>(w&hUzGeAG`kZw$HuoeNSE8w(7R?b^5B?bPsUu|DXL{dAnPk-PQl)OWfHB)0%fADL-&uN5r>#A?m7~s^B*pfJCG?5jetStMDKWhDq{r)6v%7#8D=cer;wMD5FtjA|y_v+lMBT*x@xKv-S6o_+!55)LHw-yuG=*zirhRvd59fmp!J9VnKeeiKgz+-KL2+!SKjL+{!#z$FHmG)>l_oQXINFck2gN((E0up|a`;D{Fo{h$!BJjd0rblZiTTvz31RHPy8o;|5$!7Ism}HuCm%f{j4bM#kcFB2LG`dLyetk>X-Wnuw!16V!xgf`Tq>BmG<DQ5?VHmDHapm-=+Op>^NF{noDVd+!B&m0LAe+d5Yq29QxNvyujhPa2*CHc3Ug*RXX-Q1-dKerz8_-9k>LcwLEGcVB=YSKr&!;Xd7j&3d<KIy>;XXaCx5dh7Pf3g1eOV+FO*+&40l8O$xD(IkbURrMG;<!0}6QC#BePa!+(?rpgWzI@dw(xhg^3C2;=v?4PdndCr$9bq7B(M0kbx+0S@UR7}Ux!#15)^7(K&K(jgc;oHO-=xbL_B{t?3pqh8b{?KyhV<NXFqZ?G68>x5yvhBJsmslTsw*8#tsJ}+?S86lC6!i*ZfCiDB@NuX&fd<!D0VPXvbqwe>fEWrF2lAkdpF6u8AGSfMa0UMf<9NTTxb5z4<B2Fu-iuUS#>!ecp)|^E3;*(fXdW&Kl`@4t8nGoAhj}Y`|EDcU|&iJklmTTGv^w6FM(-oCtAP+k_J{tfuYNHv|tFnSmB9r017AxNF1JRKhpscP~cTIi0hQ~sdFdiXD<a4&c6$vd-$}!3-1Po>chf9glG>9Jy8dCSV(aa{&w6=sd%M9($*RFQ^&3SwQu^U1mw`gLczdXmTmXbhmA4h=KCJgch}gH6qwfo=t5;-Ull(03;AEug-8GdcDblmc>cEK{I}`)nptx@xj|k0FyHa`o4Yy?XiL9++W-YLR2&B=K;Zx?yH|B^-E#-O$NTh`w?pTxPHC7l=VkgV+pR;9?tAZ8QfIGK9QtWG?Uml{&kRz~p-U;jjC=lf=U<mNxAT`Nv(4UEGgEu+y&kc0sR$7og!vIt<JJd8jL89KPq?3;C(M4i><-<WzyDoc?^XGFvw5>-?hm~|7aWf4e0c$><gl^Gx5!1peFsr45;|kc<vH~dAu~Ca07c&(+z*D%LBB1mP#h()Z_NCwOC~S-mD*2@StF#IwVP-|y=8IJZj^2=mbjbLO;cTnv+j1J&0a3)-v7ep#+h1|^A2S0Bk!rwG-O`TJ%^gfwdqQn9E6&$9$6l4d%w7dw$<D8oTjUGg9C)zzWfX&+rZ!aB00m1G8xtUCeXn_6E5_Gk5@zG7ga$0B-LClmgqHAuqkZZD)nyis}?ot(tm<JagdpDrnNbJ=<r@sZ@nthUPqX1s!X9~t5PgKG7~3Je!8xSf@C42xCu{Gl3r7h`bE+1xyS9k+`aB`vTMuQ%t5BUSuZ*ORlF4b`J24+?grSfAB9Rq9i0D7B&|V0X?V`zyY@bOmbA-$%~4obbzq?Z1t#7c>aRU)WzU7~@<FHCyxK1JnIEsm{@yz$e=gmzrxwXTPfgo<l;MS_$cp24b>9#DRk?3&J<gJe5bbi(YBsM7CVHMgfB<<}yW|c!`){TUxAJ4UyPF?fEZ8<7YhpyoiIEceB?_BeHZ-myi$X?;m=z2S2pcglEEx|D8RL1JuQv*8aA*z=?En}4gUu5f)}qwia#gUMC`ielt@cZ0Wb~)sKoHC(qSz)z(xqru!jqomx!2xvnzFIOKC9jehrU(C2#B?|%S@ZP34%kE`k@4wi!{DJ$!~*<l6wF8Nr{;$h?g>Si;q;ZP%5!3f}xRA5jn+Bq%3}VtP&5Da0v;C3dXw6{pRd^7#J7}6YYg?;<iCsr0m=Eb&}=Hm-v%H*@`n={*#5Qq^C+DMv#)EOyH0zDk`AJu1p3KH;9O<ny#AOSCb#nE~yX1MT9<&Eg>o_I5!odJyNi2V9D?Gw(YSfLX%PTr2ds58&6+-latX65~T%2PT%V{ZXQ{GWs!}@2niMGc0tiI^$+6eR!YgUDN71k{T|WEj>K1>ONHl25Xz{ZF6%=<1s(r1^X>>-Rhg`%%VVsb@xRVx2TA@QX*phyf@E-6=`q))(2|G|1`+$Qf~CTK6cG`hXSy0m48;dQEMDMhRqr6|>_N>6qDkppY2t(Ag+wGr$5HVl=#e6<iHAij)a=SEQDbYwG2xg{hY6Z&P>kLZEEcsIu|Q3u+9pzA!XbezI;ju~hyvlVPm%FhCK*KAKyqCYBt&uZMN*`>Dphgg(M4-dAsDGyB;`k%U0AwY6coh_)w#Tt>(Yt1U|cdK1*vC+kx@j%N{rZvNDR-2NTVQuMQkjYn@x;(Hk-|6Wk-S|@hnOdE}V`;g~}+XF3mVHJTzPPv`k~QPUEBqt%T9A7&{TvgN-L;N)HwWik^akqD7?vWztw0pUq~oc{VavcOwu7!~>o^yLiMgu?@+HY^qo!EDwdJBr-CXrFViUHI^93-$5i+YW8?luOIn1C0mC(BFxgBF0hndM~ziN8*fN@21Q~8mKTR={%2i}HOFa((`klCWLoPOXR}4L)>`w(9;Bn8kpYP`4MAm4FOF*KR<xm!5S%Jqmgcg#tarIgY#zrdd<LQDSR^sU;xY&6WFivG;dm%2I2;ezx-}#rk}{QGQ{}o)eA2QYfG*WhCIot(r&&7&A*Ih8bhf_ivmqXy1)lgs4Jx?B;84S)Coh4pK^^otc7V&$p>egUSV2xeaoRF7NZ;P*a3nB|kzNHgkQN?C1_lB~IC~AbK!qNPNSJ^tn`;e179ue`#7+-jmBo}PWm71Tt0^|1crl`?UbK8WJto)-dM%G>w87))P>7KC=&bnQ;czxc3P<(Qe^f-7DiXtwPPWyk<2aGTTqQ_|DnJxAh$hlPbl}O1%vh<S_F8p<CTQFnZ-mc`*vW{llN^{qeAe!_5za+kWb1Sy4x~8wNDd7Mi(qi5hDJtUVhlhd!x8`l!vjV^P6(ChnsdrfV^eoXl%C^-<H;!Yg!&US6ErRDgMpxt0Xb6A#-P<AY(>PSB61>PWyFX^f;3D62nOzSI-O)r#22-kXfH}RkzS&9dA75*(@Cq6a@MZm#2_Q$)Zk0*W$DvLMa1A~o1mB}ILr)13eL#L;0ei{<fz(e6CjXEnU>~J5k1KG50y(nFbx<e#Kce!Fc}GAQv^kcqlfHKvqO(d@zIDAQR9Npn6R*DY2nad1)wl6Ac#$kB`psmayBSzWLiX!>7)Hd5D&|gX=0|k7UZ#rBXJb8B8J6^Q3DAFSXi>GW$6Tfk&cvH``(?vfSNDjp+QDCOM@sv14k!u#4OahXiJ8N7%dYTreQ6{*j(#Eg{#Trb*Z^QvO`sBm=27E7#SWgX+cBc5y5P7lazcgo0Tb9E*HzH@(7|gIh@DcQ~VTqSEi(qAe<m(x_KTLVujq~V^QP*1cD+8Nh>Nxa|sNkNHYim9jhCbPUkf?;i6Gxp2kTJ)V38Sf@K3?7RU>v(cp5qbdWHdCo^uRf?egr7(1QR$8u6RnA9}VAhAN{O=tuIX$6})L5mm!2xzaATwoGG)7mq^BGhFiVbH~uV{7>s-Q6+Bf?#+^3ji2GLdF9I3kk)C0U||$F_Gy4c<-VwE;bv>Mk6<}y{N>tDNa-b04M^pFaR7J5)S0ycr+YO^f>W8wBd*p4A2C`Kq(wlQ5ho{Y7{|Wga8I05C8xGrDa(fzgkD_+0?bBbZXUaxFl%8D%oraZ(54e-PlgEL@JtS&aDmZ(VNy|13zL-T4g8h(xGixQdDz-P@&5Ulq$qhKLJHL<JdAG_5r57x)TNmI3G2dY!L{7D+C>mLvIQAa_khIZK=u@LCvY^S1pwrXr7badY%jDgZ;Iy7q$IOYK>qDY_PL!tWe)ihZnFD(AY^CRBw81sMJ)H7?@;AsDwo{|BC+*M1F))ku>5iwM0B%pQ5*)C7NuZ0;uszp_={?P9;16>SvT7BSM^zlO{sKT9y91AkzTp?f}aW8^2A2bI;GRQ^k#feGqs9s;?@XulH^iY=DZ|xJo>gnZu;;K$aVga8Gf-EXPN(rJ^fz?95>5-$0Cc?-2`=U$N1YFMN;)b3jxK%#O(S|Cjg>^Jj2bg6B^qsyk^vRN?#XpHkoP4mL>$r}IquJ#B{3I^B|jkL-RQ88&LVivNqibK0HAimzDIH1X&R*b@E{d9McOuVv2&UFUREipZZoB!ld%E%T6bi`kGsw_k^2SQ_tio{I#O#4KZYfA?Z`YOyC+pea}7f4tJ_+*Y1SgtEQ!?%Fb5d7EAz#E+mveid32|7(V9PGHFw^R<R=vBY|Ae%4_Vy9h$Iaub+4z)6lQ?3`$zS8(b2P)t<jch-r&J4P;oCypf?i5@afZ^}d!{lrcIsSbzIK*#r9t7><-RgFU8VuO|d*j&4F<mJ`{2d%Gn%yjP!4;Q0xGRBiC>k9Yd47f-ha8RZQLaj$>;9QHctOd?mKnpIOSG#5^+j)`)9(uiQJ(A?t*T6xso-dUSGlS#jWcDG~d+X)7c*#>M!^@FvbxB82+z&#4NXjroFAkdFK!iQ@PXXSTpYpvbl1jkpBLo&H7{V$TuEV(kIW~OkzJXc8vEZbkOz43p-aLOtb3kzn&IOAGA}g=~K{=nQ?VD?>NJoaS(t-z_D|>tk0)zGFvD^@{djv;)+W16sCipX!$Fb-GoInc^9x6G?b31viNUy?H)6S(ddqqnAfjz*%oPvv2{z$9-BXCw#3<6oOUzJRnvhP5&c}g>{vLcCkB~iSUY^qd5b7C}>Qhnel%~lgbt{K)~$Bd^Pb-bGS>L<WnH|V%Bk<~QD@>I+9$i2e+EvpQC9Y1sQ<rOy6-qJqcH6D_1ltxXidT&eI{#+oh%bX7J<?RX%SviSz*us;YucngG(P|#|)N3mu(MU~oIKmURhORhYmdj%Nop><K^kw4Kx9JX#G1t^mv}bC6Ax`+BmAVI@@k`oWY}l#%VROg77z5Dtpo3N&E!IN2Lxv+h_2lCe^=4a-n}A3u9w|sRWe1zCp)tpTE>npnflWgK@^;?=j&>|@N3Ay$Y5y8H(S%jBFUaG!;hmVt4EVWE`jafX9#%6e!@4bKdjMNG9P;d(i>$UeB>SH5<NSi#t&c}qwq1;-C-6`8k^jQtMm<VN@Qo^_%V>nBAh;UUiMhu#21*rEhzW*pU!J55%-YX8ZY*x<Db)b^8v@MZ0vl-uP4cnPDcxGWtwE9i;eQHvI3ljn4j;gdIQB*P#lC(};~}fS58ASxL3gR`TR1km6<!Pb0^7;vyer#$x%B+N(OReQd-<y^kyI@~;zUW0JAg;;o!!1kc}_>3B8@%fMC&pl=`?Pz|C!nUmS|zVOa#nWt05RkSDONZW$&P<ViR|gmjQ+CLwny0<OrL^MoU^vb#g}%lO*EpHDQPs;<?##H5VV~>#tSzs9dD6_j;abj-I*14>2`;`Ekt~J~&3=g+j{{shKq<D7}ujSm^yp9<~Hb6A4j|D#U4kA+$|IxU1@Ef4nSS$v07RujU_<jWz9kMxs{Ke(=aY(sV0QOf{eQ=p8Z|y~W=ya8f3?>ouzFBx<3$Blh>j{*BmD)BgOWiAIFTmA#D9?F}}3Odtyy*2zuK0cy%{Ta@rtK{8tuuzxP`<ETjlbK+r1t}G<hG(O094{kPI(?IpfjnPLloMIlxtcFIcu4z%${=()DJV&Q`uSYKhemHIH;nHyOHiQnV8HJ(->HLdIFibq42tqO4NCD#vj(7$3`kaNC$UWE)4~;XbV;ZVpqe$0SAl)>yY!Js1tA04x|0Jci*=k$kv0HfFPsEx@)vUu!$wZOowey0~6Q3H3kqYNU)-q~60NtjOa`BQ;ifFv?8Uyy)Av7kx_Ixoz7b}SOaok2jFgA|)!qXW8YQzZC_2~F2{A1eW9e|yFjfl{om*^}|6$@!bM0+q+Fiu*w0yVv%=#$_Jv&X3CLDwENQu8GkG$x?oJL$Np&DFk~zd<B}%&zp$+v2m3KU)u3%r%?sHIh3kRp8!1073bJfm?gHJlMJJ0HU7yXRv`gCj*c{oF$a8u2g7A@6vUqrSn5#+`*-7iu_Ow=Jag5>PB?XMM|a>2GN4({?I2N^cJaZ<;Mur2q35^N)qb`AXG+jKkuuVKrrMrIFBc@eP3I_iKg_k143HxU-UBckV<sPgo+qL%$xE|UWnViD`)+BKTq_7OVmSKmkg(Yw?M4x+y!D$^B;#ZJ`|G53y9j@4eB6c-sX!oZ5<(ZV}L_~jM@FdcCWMJ9I>YtTP*3^?GWsNBmIwr%OK}!hRXISPV}D4fRokcvJws^ci#V``J8_I0asu=l&JKvd`x^zq_4G>K&@Bf8A++9G>MBxPDzp&{vm&*@Y71b>q;3@rqa~-Hwr3Bs<qce_^+PXnMPZaVle2YT?|?4Qg~{+yS0IZ#gMkStXHy$F`b64H}(Tu{m0jrWSTHTml))w>22UlT1svMvUVK+dA@O2%XIkFsw5!VfnIT$IV|j!lJP1Sx&y^;n;)nrs5m;9aSRE3M&f>2C!x<u5Ol)}7D@kreH?Go@*hhY9fcc^jzR&tPIhY5#ZD?23q7o@c3IYTz6>lIRRS$2P7Tv0?%W5ln}ctBBZB-Z+;#2G*eS_x<P@HW;sBgj!a;H%bXIHG-`;UF4eWH)v9g9cPP-T*y4SFSQoUNzSFK;a-T2kXw>RX9gV%jNC)j&%TiWSmxsj8<laRmypPSOvsx+)#Sb7c=7$jA6)P)x{|3VUow$tE3j>4HIUKPrN)M*Gh$1^b?_pp_wI~kSCCFJiyelNRo0_!^oP`|5RwsbETvJ#hI`v56r{>3dZdayx<dwr2@sybb*;UGutO1_NC=5H%c!d9DWEk_G!eQwxRV;cY(P{BGW@jcV@v5j=1HgYV{e!g<;BSN#W=L;|>trZG8mfiW$umy(EyO{JAh<iL&j}&3f+Mkr+DMDr=>+J7MZCW*XA8Ol*PYjlGLCb*Tag`2aQ7Q=Iz`L$G2lhk36iZ$ui8d@KY0a=<LE=Nq;TE<xp;Xuy#(UIJ8t=a9*yF#E-FS5c8dQ(#@d{<Gja7sK?MF!4u}x<&OMxcrbmJP<k_f2G6#qazJ%3;f0i{*TAcfpJ2_+{fOL*Pk9{8F*1%5rH{PW6r$Y<FF`8>Q%!k3f)weIJ9mm7vM_GYa#_2_VOZ0;%_EHrDO2-TPi>7sS6Mv{tFy-9N9Yq(;o<uTHO^rn#YSruJ~$vQ-vTG&NfvyWKd_;JTzRiuNP{Pe}~*=pIf&8S|w550nFq5c$=V=`7<kKI*j<?(f|HC4hPAew-XZf*v~?RIl+ZjJZE8qhYZ?e1EseE%Y$0wKK%XXHaY?`=_Hzst44)yZKctNEH<ro`;WFvRFYX{`~4S~t`QJC8~EqBF8ybVi_jNuavutX7>6+d!_`{TZFDYumoS{LmgcitnzM>!i~N7`O4B?=oY%Q)Q#%`QzCJVAY*gkzE5u;EGaArVWbZT>8UWaxh&di*}itivS;)73L{NKajEE{gH;mBxd33)sq1^KUW~Nl;KN1p`~!ch7LY4E!T*gIiSergChHFzJD7Ku(q|?x_2j280$J1d><o<<_x4HoX!_#t$4l$1+!)KT-NczIK1x`5)jcPF-szB`6I$!R1ErMqTkmdgUtgHGFaIonoIFO=a1u&fDKjX!7_>+?&ft9i~<~l@@{1R^p{NTb;@^!RcJMZQ#HI3+FoQ7L+L@z8@9?uQ_@`e=@=1;`i>99x0sz@q2UAVd<KG`gutaVkA&ig94xpXM6BxB|MmyXWgsmc2L3`IFtXoS48pDHK(b*Fx&(WykXxR=J2<G1Ag>QYFM?Rj#R^^ly$LxO4g6orNvmQ-f#xb~d5)&Zx&NWfq!i8h8tBpgA@1YDo$cJniXtwoRQO0geY;jcVDra24P<`^5-dcp($i2#NA0nA&B<cRkeM=20YDaLvc$(|>q#x(3+8x_|M4ZbYV>^~!>mHyA`jM7DUx0vLSR&`cP&DHXVd4nCDYouk6x3sMbTIK_C!rA7y2@C5)G2UXr%s+j$g$dcCcaMF@j5Sh;2DgnjlH}S0ica)go6a-GR)lh7K#~ME-AP@@h4kU3#+_{=fjjMvi9rJZAzmr@A7pMU(}Ln0_PHIBoADM+FqR(5R6(SFY)1P(#%s{7%OEuYUNF33>Y$hkz_H0}QoN5P6`)zr3xLdH#idkUmuy7v&jjBEx9+8*N_S{1iPHga|t!uMx>cR@)kU+AdjXf0tsyNC@=3trGc36X5wl2@|GRa}jiQVcvC81w$O0gio~Q8{tKE>vm!3PViHn99SWVZ$*`JT5T#IX_@YYqsVyXja;u*sZiwKMHK*E20Xat4&Oy?icoyr1~s8H&RADp-;&O{gfFhj^$|dutC)eMJ+Zv3Nj2r3%5IH;X}5C&6`KJ4S@4DCw8DRRN~P>EiJx2(+Sig)fZJH^Ln|M735RFOizy7a`re{*>-7V@{71=&*!1yB`=VU;F*u*sf8s^%=r-6HT@}&%mo(G7=LWt(bf57JD7>B!=+*OU=_f_Hr4Z!m?mW3Gx0VlM`k~-XelNmG^XVIqx)74igdg%Ow2({?i!4Dah>ZcJp~Vr&WM1cRB|(C6YXd^@DhdQbZlpo;lMc}@0Npsa=*1UEet(}8Kcz>20PrMJkYfEsrE!`)QJ}~n01&PgU~(8MZ^M${Aaedq22HGg@aPZ7nor{cD@*1rb26f*->+v?#b9V{raLlX&?jI=79Tp1Jr4s8S?t||xW7~9giRBYd~e%F@kX=DlnV9iN$&EfJE7GA{XL<}NVV`7Qeu(sY>3#2?LzF&SOm%>f;;ht)Do;i?SaUb`5-lN--<q`Woz0cy47f<=jAEgmVr?7Zi@%bebjehc(FozAbVqVqUPa3<^1)<3i|JB+Po#7GzlR>)b`IszZOEoa@s#Ke^G8`snPm}-sUwREA<ne(wfmMAvt&;^j`t!enk=ee$HIJQ{oGEMxJJEvInblE6XL6G{-03`Gn5T&>3P}#tMZW5hQPo$kAs_WQv2^uR+54gR(rJ;f3soraCV%?|#rWhB&CI(9>ULJSj=TX$El2`fhE`74}7jQQA`8z%~Kgfc1HR;iD&2J&e4&VUbIBz;7a>*4?^0VYMs=FOX=E^%d5YXQP`7phPoZ5k$nDOj9@??2W<pbea%*zhGp5^RdSF3uM{SSkok8aen^S?oA!LcDT07m23TQhd7I~$a19y(oC?_EvqP$I)gWuuBoKggr4bUu;B+xLSY~=u*}{tzYP*8={Qdzrg|AMut!5Q<Zy#YUb#DrbxI3CrlMO}x>a?V{6oAmRq=gB-H^gniv`LD(qc~hy8sof@&_U{?+O7j9Dt_3q@B7Tq6`pCg42W^&hhv>6YFqYLlcqV4Iu5#uV`oXeG{KlD%TcZ{B*dZE^tXdX9r?GyRIOlyZhg(M@=*-$ExMFiwACJl|#I?kfdD_w&bs}Vl|Nr<Jeh{egteEzUXm4P$YR6e!}&T$g<#giI!SJr_HEzs>fkbH4MxM*)($z+oap*V|NtWFeG87>tpevo{T2{*3Q(e5*?1sQTM4`T#0c`bIMcw1u4Y+kPG(1mg@8_x9D7<M=0;G*N4>_KhQ=%1N?0cnKoviY#5=P6E(&9Pjn?sPd4E=?*_~P$Ewj-apAI0?xy_(4`3ZBs2+JuP12MUg#jNhx=GxX9`IM0!v{d9oqqH?LP3;r9X&mo%X6kx@E57XAo_}xu4NXy^&+`e|E#T(w#-B70e;L>eAzDi28cpLj&2*^o_8k4h1tKV?ByDoZ}}q@N&*yiCkKiO3>a;W@-FC7r0pD;SA5q!h(NV@a11QOxPcs$p=nRYeTYE3mtro5^Z`uW)CID-aB-I+D~EKLQR{Y{Dy~B;^P%x<TVU^2>ZJH5(g)$s&oy-KsL87kM0aEc5D1VNLq+IYD&T=AaCG4-z%v|OqL$SQB8>j^q2vioaIwcSrUt>GSC2{DAnGjO)$f49Dx^X>S^Ydz?}VN?uSA}NoymqL8ioSnjH(B31aT-m)54TdWo%iZ;rJg|1Nv;Vm>nVvA~(qo#%2<!cu+Ph*Q1^&lG0BC<?ojo(&<zbO$nAVV0rP70qGUCM0Btx<$xC8^F@-*`7IfP9=A9;9u77ZNZ7lZZ5KXkaQ4tCi89Cw`oc(yNJ(hVIeN6+n#wY?#fY&0f?=BAZxK?@TrNx^N;S<wS{nJJVXkUSUlQI^>3xzeBtMd=U!;ZkvLGv9+hYpPi|lCASv7^3J}lPz`2ZB8oPNZ_b`0yA1{j7SM;?ii3cPStKjx!%$@Fh<h=AmoQ0!{bCAMz{BCU1o4bw4L(qn<)2)U^CS(*~}=wCm^z(Gy0=pPD1)<Qz2ynFFjJ~6GMYu+zjGpiK)rhg-g0l%<DRtSzPj-Q-q{2e`XQ(|cv@GI1`gfF!3TFU8y-_W{24x|5K3oNT<@CH>9g!VtA8d6!el0lR7V=)|veZ#=`DX@0-h_?Mi2+dTeMtl5!#*HGM7dhX5UnpZXlxN+!dex7Fn^ABK+p#Pp^wE2Qv*2xdPN=z%N!XU48C#WA9rHuXc;|hd+dRyz64Y5GZhYF&F6LBzOBI)iHlOl%dwL>%-V>L;C?q78TwV_>Y)_!(JaOA7v6kXqoSQGXLG-0<KgjgV4ZTAP5)^$TNY5GniVe7y{IR!B5-vqbOMGC%u+^6U63O{Ruc+5V4>wC<a>~lX><+I|c1>hSYLo#*+tklO51ZH;y{J=55vNdzt`Oo7*m6+$$TI|d)hp@z+=C9(()|X)JssVeR}5?j+PMiqtX=sDv*Nx&mo8t8m}PWrZ$Zy>xenf1TM@GVkki`4X?g9>zIj0y|NUsemc{eS>qNspL)b#aeuM9F*k)(c)Nt?+`rqQm@v9+Xqsav2CtSlC=@Rpw1Cm;wgFYOr5u&0omdN%ckPTKr7*;S6K>}kBfsAM_O^RE2zyQe~epd(9=)Bhy)uK>50Voz2QjQbQhDVGC@|Rgb@d=Rxz`m7WVY(>g5HJB1j1+C)X#0DT90-+j^T=<hlFXn)3`v^t^|*?kK4U?3&oh(YFXj`#aVKPECh=DlMCoI1$Ad<#)k6s70QZ0HGI5Pw-nED~B+?kU^k^jwvUG5u37&d1s3{Q-U*Msqfs<7__pUh~?WU|4r*uNP;NwrK8P}iF**zGhBK3iw!9ctY<*(NilKG|5#SU^h9)4hyTn$3%lLJTeBxw|eDb0X*utm-092b(Y2*VIGMPLd}gGy+qU}61V1t8cnqqETIw!ogdz{TC1tJL^a3}S8DsWr;<D$MB*E^h%in7C6h3xu8^phhX3yovfM$NqxLH{)`uGw)#@8cWntjKaJ5tVEubGbmY}IgUwvap`v8+GhSC_t!?FWo>A%rjpnThu$H73`ad&>Cu|KvELWg+b$BG>K{vUt@-YQpnL1lNA$PLi6^;ZHH37S#l~ke#9q;zlHz)FME8&IQ~8=5yp3@HFXWm7@RU9Ki^Ot@rbR*b<y{jGgPL^vYXQx89X(`eY24Tyx7P<qFGms9<f1^>rAB8QF^3<YkEtSfAlJjbpIU$rHNm8zuUFtegyASz$39IHR#Gg%-l9oeXE$WJNNYs#i1;uLBI5kii=<MByAo6!pizs!rzWFM{BtD~?r~eSyBgLjMK<qe(m=%QZb2W;3=e}#V<b*d7{Md|S+RtCnspcSct%>iqz$2`rKQzXlygrp#s<2S=8`Z+k<^)Ezt9iaEQ4_9xr06|k&Qk^*lJ3~t(-kL+KF&o;5A+XF9;ugG*M-xm+)GXKTrG_pqSwd@5A$dQY9lp9YV>>4Z5Ks7mBLn0W^IXhhb8Rh&V#V<jzX6T|0E#C1xYo#B5~>q`rOC?<O%5?&Cc+=r#uCi73F|XTAAD@ihVshJqQ1=9!i*2JJhnWbnlyEBvgC@f6@C{~n8ooVZNsdsG4#boSYlA$|zBx=N>k2W7gv2}KN|RtjdrgX(1OY^xAq3Dh*wg^m@$J~EXo5N0ZJgnWq1jlz+1o1{CfMIP8J12*ihg{TfnE7kP;YobGy0c<`;B#AmKM&sMfW(!@fLW&AB-ae4EEE#B{_HL4p89nN9Pq;Vg-h#dJ=aFhJMWq&_Ger0MbEX7gz80!%EbQz(bE@$G%$jAZ5EUDjI!ba7s|Z*OODw)ZgJFdV>{CS{u-72%c<sp~sn;qi6Hpoc2)xZJ)CCt22u4WSrR8{lUKM#R3U=zSbG;0_u-630Y*0m-(GqlvY}HoFKtz8%4ir1+#|2Y>1LZGf0oVUhQq6#R<)i1xDQE_o=-PL)tz@lT_+Ll9@}Y5Wfe-kzCp5>rOh9iqAu5cg-qu)cUNbT_tOD%5Bt+160aXNr#)?M8S$L^}p(24C!?kCNPIne7;q%Hpk-4IP+X_1Y9h-t5+6VG>_|S;Z@3-v+>O?aFNt&(JvFce~nrhqkYRih2Tfj6{<2tCuxb$y8;U)%~DClH|Okj5CI|#U5F5UDDNrOgWc7*2nt5OfvVRL_g%o>RbaBG6ia|=A!caup63RPx8F6FFU16!YBa6Nn+A=Jvra9CEk0F5@7#p%ArgVNenuJf}fjLLKQ7`cpMO1IoKhW%TMRhHDTj~0uW8o9ukwU%|FLDgkGt8dV$?-XV443fw^!@qmx(;7(?*+-WHvCNNS$o&7O#)lmqK4_AH%-cAPFV9>n+{qsVW;91!?#YpUq$s%*f@YsryL2f-kkk@V2(PZ~uPA@%C=f5^TAASH<{8PfpY2j4YBC_sX~Ha8Vvqw_P@t0;i{jf9EGyFDH^$Lhoqw7#MB0|a@YY!ZR}$=>2R)H_B9`aS_*GX83|Hq-ZoG$GSF)M})X;|$pmq&B?E3bNonKdCoDgtn02DtGYIhLUl1FmOpw5*mIh9%(d)jagB4JM#bw}hcVi_O~7P(?22L$_;1)6ocWT|-lYh-DJKsl}DdUdWPqir&9uL!O(aKCXIT^eOaz9jFApR|myxgb!ILGD2M7>+RbU-(Y2gN<6Rc;sF+*}29AkzX)vHZa1s1;7Pi2O{8D986kyAZFERUY}qj(+8;h5t*kCWqJ~O)P7M_CN+!VsI?$UIcm++n_D1K$A3!+em3EYF~<?Kd3)0r`9?MuwZ??M0@$#6LPvZ&!l?^@<5mDGt(7nXZKZvr*gTN{a#%Zc<aAVjX7Z<0F~fU)B%4E@5SNsZzB}#6rrhqq%2{VRt}57tDDdm$!1J`s-o4fM1=T`PoM=Eq6@!r=ld*t4P9C7WU^uB#;i)X)gy-C?7eHtSqP!DL2t6d<JjwJ;vEgtt6v2-%t>*!l{B=+vj?C9RwF-UKzL_yu3X7C^gLH+RI{t7TI4K>6#HK@@jVeaycFiXp*I8m0#iWjP2`${s)Jz>6Qq|Jj_vgnQGhs;kJ!2n>V8?XPE0mI$HHQ`YsiAbx7)oS#y)riCwgSc*sLDbY0cHz0-n<>s&|^IbMK$hIx8v{gk?l8xO@zfDHVC73MzB@~g_vL)6fHn;kWxvX-gFMy9pxVtXJ}t#SF(q(%Oh&UNXs^-)-lxTO16Ijr6&f{o@OmNUHSE#U=6CJuty0t4L~YfOc%|=Dc5u2=Lt1@P{`2tg)K#)f*$|iM6!=PFlF`Ug}bq2L@G5fiq{oeZT*W{$86Ou-Fp^*XZ>gT<5+kK0~*KyrW-H$*=;+<3DEgexIm>LfYWuSr#6|!xVk{x51>k5p^Sn}oydgXFc*Py)Evhqq<&ipdu8rT+)rhwZsfk-AnmMY=<t@a<1CeyyYHw!BCwlGmCW)W!N3`JL~>vFw2!U1h`bmjT72<Eeg6{s5-9=?^Ge@y$(p?)n~vK_qvK3!4qW0xD!yRw&S~^Ng2;Tor!0?}1PV#+N{`A7`O!0LHo7U)62zd4&XUOjT{qx3N8*&U5p04t`j6zSAPI6%g9hy(He(JT%^yTChG;7&RULK6v_56@rBT7=E{-plxy`+R*n)}=j15qU9J@eBZ;I}~E^vygzvisdrOw0+(4Y1STY+So;1li)aA9z(Nf)><?y8WK$zMY<$~kDPE9X1|XaPNxdgv6o(nTAYJZ*#x{>F2ga!md{@5eK90<;WPnj!TB{<OWyBNPk9I~wNOzI$b!*}I91IuxkWjZz~C92jeknQL#C&KJz}`ZQvaI;IzeOyvgX^7s<_Bj+Xc>-hwYsXmbgu#rl{x*o*{?jU^%DqtVUxr>;dkXi-#j4d#s#0cqTDz^e+@u!9=EP<m^TF&3ky5!jir!`a8gd!2l7auWiGt>ma4KB~!3mjM&bQaC;3%OyIK}ZNYm|Fk9JeqK+vpuw0o<7S{nz95&C{-tC*ZXVDd(xdWVf}qz+HPS2!x?`q=o@yE7@Y$=pSwBztLbf`@ld#v3E&CMzk7XdWXd}Xl8a>%TuEOd5-yf$(D*KeA2piynMx)8-}<n8S3MOODS3Cs0q&nJ4kBNu#YC_*x>0qHd|$vn4nljsm*gKlU+WP!(dJ6SAuI`qZOn&2{1<Ae-3E_aN)o&b{aQ$G%E<gGq2UEa8-Z&p1!l*5`O_`~jWZzu$2Hd9-)@?5@=Ipp@>>F*Z)i7)G2DVd&7v4Vw?tgAYyeTu&!&HT-?z^>5Xiz`18xMu;%&e|uR6$>fViAf4!{5@W|elhDlrtQiWc3vL^O2CM8z*!zm^FdYoEE6WEQw%v9Q;dAyKNs-%g;2<W~{)@TsLq7lcElRr3jj%vz0GASTD92*5$`35Mbn_hqSiH%$r^v!Hbdp8ywPg%C10sOvE~ImAs}RIyUB{?DItu6R54xE%H0M1ors+Otk}y9}i>|ImGsG0hta&Zb0dLf*p)e;%_e(Xiz-)Mz&W`VNx?v+9kN8Oe6mO4X==3K9;`e+kM4q_9hBV0pxbK_?ziE{LRlbGd<(-1ejy;GFD|vMSQtx%P``({5_v4hImxsPqnIlq?tDPatxSQEgh$RM($zR;LJ_oR182WT1QEF<=XFMgsIn%q6j}CG~I6jnMhGOv_#n-oWj$k0LJ9u#^maf&~YC!0bFy#VaBjx9AoMz(kV-5vW;8qoMaU5l*Hfyv0kHagv6o99tgDbs{g=JUdFZ-&Z^e@m2y{XijxlJag5J$a2;v2&n8)<UBf>owvtt%u)h&WlGLP7+a#e1SbrZlUiJ(nKvkRX83xqfJL^vb~6AAyjt)z0>E7hqAdK+-Ld5#Y#Qh1@C!1cErJKQj%>jgelIni)R{jpg#pvoyHxJ_d)Th>i80rhfQO7h@H>ufqDZr-(z>iAGh^Rf0i7$E!<riLzwnRlWlXfAb4}9M*&-QwEgW2h*zSs?7-i?>R#`tB5FSllc(&HPWC~R~K7~Kf9?TrMOAC&+)z_p$IggNB7@B!gmY+sEn?*2c(}1(Hbwv;-KN_=K2vSj<IWUknrJ$AF>hs)(T7{2(QPk#?`gmGc&F*IYm@|&H#sn~HtQ=7vG3+41KRJ~Dp6mBMN%=}LU-$^f^G@}i`0SxT_wcVoP4M>Mps{WXTF#%R_%%BSN@4K6w;0@;(FK1+C4Uu=o$5(6q}9Is^)~(6Fke-5F3HxaH(Tp4Kc%)#*O95-b&yfS&`0G#vNyZM$O&pjvr9L%FVhPD&9n#x^9rmBY`7dS;{vbX_%z2gjGZhn#u{_fZ&jDq7ecPlmS@x#w=v0OHaJ5tOu(>Hn>(5HEQu$T$(yRiZ`T+z{P`GZrF`qoTr}5RMcn4h0g1rNiPLdS9CI3##P_fr1eJ2BMK@viG(!dY=F1L0N`j{<U?%t6?_2>_x6!{ej?@#~*N0}#pc!@w3W&3#fQSDrChj@+7JUH~fzLSuZZl)%j6PjzQ9^h{HSoMB(QzC__>=zg?|OPj-hE?*u$&8gqqCS^{U6mSXlP2FpBGgqj>NsU`n#2P*D5|!LJhL)f=KlvirdZHZc{lacOS5PTtu=s_H>ecN|c7}GysE)5^)WX%Rk$_FLo4)UNz1SNU|~vrsfv9a8bS1QV)V75HJ1DX@nqCM^Z16RAiCe@LS)s>iK4wRNb_O8~|I~8U(p5#A&tZHkmhA{!Y_y7P35kSDV~cm~7QuY8xwcb_@2E%9@U7EGjDNOUthk)~<;FNX|9yEM0a2uJ2EHZr4$#yMH|3){^S4HEkUY+djFwRFAaU{n#nJoWtFjSW&0?4TUA_Y0SZtbsVUsaaMbk0tGtxu?yG;V69w1(+c6V!Eet#CM})|;2fd`HoP~}Ti$FItqbI5VB^#<Dsv||(H7LMacgvKqU{F8w!mGhd+F`po1yPi6O0G03`r&mC<s@E9BuBM?$>@akH0z#$--1G+f-59)ILovarWM2>yeZ7=nm%tCLS}j42|3wbl^w0VHXle97!c71B_!R5Cjh@H+X^=d}ai8OQu#$d=kc!nir}*xlvSw?|Kj&g=&+?#B|5{R!z_JO9Fc^=96kwHLKOK2{Tg$4+}{q?6_J(SZrq_g<I#w)c2S6(LR7>B;#d@Nw___H}108s?D%4GM<iFPI8wPOk)o~tI<`(RHunqVs2Am4ZNksfLY_6BCJXAiRwtQQvYzlv!Ib~LeBV>_6Lp2ep9QHJmsFoZJss7Fpoc=EV0P^P_s82I+pE8!NYcQ*I|ictv~Fuz0w5!ie>?&XD%2<$$I<Npj2YFu&EOzA82(XHX9muVv&x1{^b-BO`De*?ClyxrrN#A`+C$<g7WuOGjwE%?J`L<PpD%-rJ3Ta>5yqKLH^0U5goA4b1V!d@1It8fXcjmy}-Qyt#l!gFF~uA^argVcE{H!B;YP*%#6RFVdA52x<kkNM7iDox3_mE^mtLgP+EdB^dd;1%&Jx1;gXv(p%8pFvLTUo7Us^zZ~>D<rvRo9P-aF9XfSC}X>w(W7bxJAsZ`I0Kh^la9Yk{~5hOr)qBWr|zb4`V^S70QsFv~P|IhL=9N;BOdo0+yCGRmK_LA^FsXWF^LTvy94s2ZLR)&LwX(#_j`u#h(ba2Z75yqky_c-)t=0;0$^QPa39k8r*0^M9d+JmOB7Lre{ZuQh`;PJ>itlO*_cqXXTXxg*qK@8GMk-J=5lr37px1WsR+kE<eG|}6|J{3Gs%g+BOYPV9GcoqXfelr0>vT4uaNTSR@;UBzCX#y1d^sWx5pGHEc+vutTq7^s>hrEzv_Ora9%7}>Ys-B(9!8bG&hp=pM(MXCKHqCMyVC#jDB49RrIJ<niZ+NcL=?s3=)^XfPcsdVF1OAS4g!pffyAZnjO8=IUzO%)@Em6BJ{9hw6bmuRnL<I})fE(8IJ4!Aq=$V+6MAsBlk;o{kV~*O&PTabu=@;=SE${svHE37&a^YVZfsK~i=~x>Zx4i&9A{%t8P)$U{xy7V$^~fw{pv#Y2bqo(^`kkEIsujh2mftkt4zj@+ngS!R?-Y_ieNN1f2cc6pV5gsZxE5A9ORXZX@e;pXZL(mUkzS$%bkb{zzKan~jq{lubCd3J8e2(B*=@tmN0_^&^uXLBe)1@C4%WBDIZ_u?UWW$%7k7)u5wP{spkn|H>yPxI;p!7123YzK`^mZ#18l%&H)ABM60;o%tnCsdQty~1Pg%HJ4RszN20^`)P^O0CN%n|}EjRryROGVD?C>AH6X|N(7omWe5zvSQR0T?-NI2^d{(*x+2%jPFgnm)o;#3m--*q&(8l@;Y?2ncL(fCga8-rw+99_*L6-8NgI*YFxQDQaG4Mzq4id&VIVRr2iXl+Dvc|6fb6yr3It}s@b?#-(!)`xP4@F5Z7VaX7uio8k%K)OOCanD&mh-CRPDik|*om~4*<$#P^4UE)A=ZgHi>BE&G`ell)2Vt^}nG@y8p~+mTTtj}zFcX=%`48s!XTp-Gl6149vjslND3f`wjO%~*U{;RnN;;WtN~&s*lPwDSFfBbv=h|%{RR;!bG?1WE0S<mPz+xA@VrHrSZ%7T;e9j6}eSx&4G*#pbD;)Z`j5(>6ie2pXmilXFn<e%KwvG2#wAXZsyv(Yfz3KMR7q&bWCy2$@`ef!5Eo#*uFa}TsC^p6+qM$GIMI}+WL2dIan>S_KWeZ?H4<`F&Hi5@huLTe)z13j-rI|H03{pUCgx?64H$Jd40tlRUU3HZK@TkzKpakTJDE@1bD46_?VS;(n+$0)(ff@l?Q>=r*g`UVai~u#wvC+GjW-@Wrt5I#J6>%>i08fFehyZNR+$eVuv<?~M?UYkX+rJCkaXD&K<~(uUNUW<hMO<xY)d4y`pA7YHqGDj)P*vO6?zuSXveJ?)!l1=hheRn>{uzb|&GOb<^JOQ*=JDBL!(9+4KXiXjPSbip)AngCLKiXh9<G)xku~gBaX^seXw3>dq10(G3^HbL{n*I?8KiY=9MOp|s-Kh-KAl8vmt~2;_hb8AD%QamN=y_&Z+#sxZaeI;d|>AvNzimD(CaPCJapA1f{4|El@VI2E{D*qM}O>+qFSigSo2FwvCk65E*iM?f(tyM3d91ap?{5sTbTL61+K}6xgLM#Jib~B0*j&{#@zSWt6>gP&`Qw)K5lztTyi-eNwRBXO`wJ(b_}KZDQITR*(-x+hZDk#C?Wn`MQL#9fI91-eu|)t5(^5#kKxYDyo#B&M_4+O>~sObDZa%|sRGbkD0s4P_c?w&B{o3n`c4OXv8>Cq=?WB=I!>yd{jHpoRMoV4-K1Sq_MBK+)bepiNhGr>{VXlB&I3azM4ZcybQ(wY-MGd3>_eYjTJY7&Ph!($wlxbjVYff}_`TbufJD;iXV>l}ph(g)dBuN1Bztd^y3!IoWnuJ_Q;FYR%HB2ZM0wefa61;&A@_wdDJ=_AbJN{4&9R5{(nLs?)inv3B@A^mBEXR>8of{}<r#SxV+<qwDKp#FcI*&MH6TbA59}3-7vaH8#$%duhy$yzuivB_I(!@9tpN0c!sX#2pgMf4AsLZ2w!rKfCoSvN%1j}kxUHsk)UWw;s4oE7(f#|C|KSQBpk&B14vTekM0u>_hNE0YLV0<RE>6OC(l+ECm%zP{y<Pze{s_X$Bxscm?UB%YpD?UV)VTN#AjO}w$p)w-jyut)wadobGir78OJdiWHVTXjZN{ZMVQP5COxQE{`l~cz&Mf!!p-MqyzbF`OT=$w=Jv1_#6HN{LL{6N);1-x{q7C3;^(l`t!N~(qY8yWLuYD(Q0oJ#IsOr{5&h_~>@_-Q}`SqG?A%cxfkqP7Z^#kr%H|uQt-7X0(eE@@^JXNoHBPL7Z6i*>Q9(h7At$uy3{!dEhlQTtzh9ZvUohaN-Bawonwe-)IEUNynQ8l6djZj|x7P>g0>{gD@F1JJYJZUIsMp1&-+k=<=<$p>FaIx+r_>NQ`Khe+~XQGvQ6@DBL^7Dbsp`X)?AYRyUz9FPT)jaSt4x8op953=hexH<w<EVcQ4J%7dAoo1}vJ!s?)!Rk2&(upNjQk+DdbINZLMhb}O!!_3F{N2a*H>-V2Ps;#OYH7NPGBJoSBQA?=_SAMV`NZpkn}{{?xO!VAJ|MvYerV9j_q_cQf|qvI2=Y@FZa7qo~uw)X6%IAqWW2M2Mw!_29E({wie}8KVmx_qhQ^z#ojyRlnKS2%m2)9&ZIR0;+!ca`779Sy`yCJr-2d}8grGL4EnHG!+xtj(9KhFCFoJl_i>$PD;ygnJTh<ri4jaD3MwOJh!$?%5P;)aDDeEO+Q70T&%c(ytpvHo)y-}cRLUweSEW~i6k&qEiXH%};_|!2`^Y~n_US>@i{c=W?m@`~42(AUSu>dAU=1oq&9Zi3p+K1idsz|pTaxmdl(w2D*I5)`gZrv~fmO*9OV*ET*Yrs-hQ?@MsoLE1o~4_BJ+{*53&-rt;19LvBVQAc=$3QZI#s1NK>SbqTTXQbz-_$b6(Cc_P?WWOC5oFe-R4|jq1@!bakQ?;*mF&xt4Z$9V{}w!Ver8*c@O(j=eUn2J@GryWlIJmcAe*DW%R^6mLg09vJZqNB1R7hhZ{f{pzibZ;3ry#dnZ9pm*A`8V;eGwfVey(%D#sHxQe*vP;0wa)8Q_lF6Ka5FwHV<wT6L6lfsUe0tE%Cb9>DvRG~JE$71#VqE5AsD%iDN$-rl5SZ00cW2Ed?OQkzR!5F~RaNmO7Zca^d#(#=IZbjg4>rx;0U}aa{3BFNm(o2t(Kxx&+n^4^e>ID#!IX_$eTsps$R$^tPfmn;_2IFmeKbG)Mx4jcLT~7wBk-7(2j7^tzdMU23VWg(mzJ-YjFU}TK(cdnkFiczC`D9h%lUaBr$wCNj4*fw-P>x<3dWgnsPy3k|Rvde=tvULkSV=|vYW2J#2mNfkR_34#$$=Q1tezG}zK{H(r_3hWU9MTH9N&vJUnTWw_Z&3HD_eK~Fs0rw6@Y%ZC1(rgddK2pe6&Y~p|lXPP!R7B+yN`a(@Dw)ylEcTT(uQkS`l5?&Dog<{fD*4bgW(bFB<Jj*XToD7Y7e=+9WXtF0SKLwu5O@k&-?=My8orVEjNiiBb+d5bsKFV2~DqbP~<muteqxrQnK1>{c(aOEdD47kEQC9BAvXBG;4HtbT)(tfZkbDs$2$Yp5#K6J#<+xI}X`G1v4U96C-qENKBRp7?}~2rE*w)T=ETN-rd2VC)Pb@YrMo$uQ5aD)_|t33nP}?9FR7Pzg>b<3d}@8B(^UU7*P%RrK3ApR`sMprTdYFL5}uiN|dPUGLq*h?`<*65X)dSR<-aF>UJ|I^ny8kH~L?`Js#<&SDY}YB)k3V=W*iNvbaQ=@V=R)v!i$yB+0u!%~%=A1vv;B8pw2VoTc<6_ZbK|Fa6}{C?t4bi*s7nFNf!S^?BTf5>X!I!gmei&AVy*h#RReT<eEsY||glSN&*6hY}eg^}*21{Rhf5Nf0J(2z)+{?wCVfd!p#e*?}^>#Lb}-0-LNbFrD5GJc?*gno8GL3>NcJcu(pOMin397Pau&#j#Zfm0*Mz@bwdIgX_*bjW2c7<2vjTJ;b5fuVdA<Ed^!*wVTk;Ll6yQu#YQu6(Va9ymaIC1kZ^GDm5n?s+vJSWZUew4wHm4eI@8czKVi99z#r!BwixQrqhQO1S1&wAhg|H!3OcVdLbZ)u~yAZpoI#Ptks|I6^G+1058d@N%PEi+)(Mh!=0f*UG~5q%*Z8%mJ7>1S%&Gb<`e=v*jQFDtXl{wiIOBI&D^%uJ_{biY5L)`&QFS=d8W<0vpos8SU6d5Z?AIKw^Qcv>NikYTlH}h!bf~-hK{#p1x{6=iaydQALOwB2-xN=6^`htQNJTZqJT0oJRgl&w|9Z^I&!G#`|+6mD^in56*1a_>Y{qqI+8+SYa<g!&LX#{GQPLk>kMfff@@QW{+eM@hA0Z^~n<B#*hk9T+Viu*dAXNY#~5FMI0$bH1^c9kC`o#Wg)<<(d{#Vyi-uZr|RBpvl!W1%=mhRr$M`)55fRIhSxDRq1Gw{%H01P&`r6hmiPt_WEjWN+5xp(*Sl(NP&aFErjs1ATvPN-=h2>;d4gODJp@pJAVR1GIv~D9j%-5qeQ_hb#GsjqUrjJPTkF`fg0{qiO2gY2rMp;_d@^^E)W@AJv9?3$V`N6&&2y3$Tb0z)cu*XFmy;B&p0WlmpvuGCedHjZ4y&#2!;p?_+?eXVb8z&ZwbQ(CkK**;5ze2Zk}|qGpm_t%M>Y(?$up%cS8vJdT;7KX5Gbz(Qd_09*}@a2(y<s|jkIT5LZebA{RsB8+}p>^*}Xh|Qc7+$>hw=&jpmZ&Hk0NW+%DFUV!5nhUb=o!Zp_?Lz*6Q@-H_16q@|AM(VYkfuq+5#7u<Eys*&GjB7pU<-yfb4K?TrMtNR$xKz(fN&~bk=OYo;BZ3<(dIM@PeNQD-fnk5xvSb#HBK%A<wdKTEDqPj3Gek|87VA^}eh>wf|D}|AlzJ~eL!bzFjp)kcUFd}AH42~kvCe3|nI~V%#96a9Ghv=AB4lstm4`!!oF(`{cImF>`8(e}b@Kt2iMXYTpOElj38*KZwB|e~k95hX{-thSQbYHv{4^5=103*OwSd>9*b`}uF09scjN)@v~z=v3cw=dW-@|fvEQN5V)1#MS#tS;y=*0SQ&3lUGWN)ZngU{Zf>5@}~JP3b=Y5<xQ_+lglFv8c2n?=>ch-NCaAF&_g}FUmH3&(IMA${m2>(5M-+AdvUt(U$8qMEa=D8s7q53WBovZvK}ssD+d@`iA?}U#TRwtQ<o;7F7iCA%(^LDk7L@%gYnkovv_atL567NRI;UCAh`_NCR{5eO)I<B)$w{#}B6C6?z*KSvaCN>Xp-_{!@-S73+Z&(Qb@3<5i?-B;v4RC?`@eq<jrEy9M$^U?1F`(S_inWCUz;jGofNTY(9F(_B;`=|Cas7Mc|3r;N-0->i_Wf4*;Bi6ub{>mrlhqNAcY(F>q1d(?>|%p*FT>i9cj-11SBXK~ExG8res*ecLL(=1b2l4%GIxi_*2#8A3*h|g$mfKqT0q;$^R(bF{=+&RY(CDWxh<@~_upC%P1{>qGz1D&r=?#in)LRZ>*8WOYpVNshBxj;#%>bK+|iEz~pE}uu>hGrd@_19PxB!ju)*yMUFQlJLoJzTtqL$isMMy{{0WNfRKH5Q4qhxo8<78T85EXK|K$glr9O0u?Svu6vDJ{zD>1vj^XdCYZLdfzx`-u}o|(yzSoQ<t7aBGAm20zcyrAU%8b8~d#sC-=eQKD(qxXCO;bgTlIzCQJETMQ=UP0c??c_SH?pIK3O!^gx{pkLt(h!ooTh33BxW0F+F>oSQ6Q_0FE)Ah{R_6j}r4XnlEQ9SFv3>5M~zFL;#D&jOsI=;?<NA!5lpG1&~A9xTjoSHa^>nmgJ6OkVrds;dv3cVVDnQR>`f9do8{-p)FAXye+`IIwU*GEsE6t#JtYgdz^9f}fWvkriB$GILF;`NqA|CsVQGMWW}58`tAD(*N*G!S+B+xgwtOlSqX605&3Q&yD24zXMy4t>KP_H$0d+*>8UZY7v>!l7C^U@zmo2_9_iLZI`XuZ7a!Shr6li?}<9<z>3{V64G7{AqlM84as@;+e-eyN4jcaMr~wt4gaUP^fSeSkl=Dh4EkHU2XM0aU{kplF2Km*MH2Rb=75$(u4~{+1}RvWt|$nj9!Ct)Q^|I}5!{B7hMSs0SZhW|#ix*5&>PD>Ym5x6kJ=x9DZ^&G=Vmh)kHxX--lE}sL6>MNk$?FI-CG&4&6xT%80x}YsBez5uywJXDHf(aFaIx}RC%FL!r+bpk~92Y17AE@?UGY7kpS%=ZQKOF;lS}uPR|%~=RDx56PJu!8^MFqn<vO_rOewrRZKy45m<BMQb&Jhf<ayoF@fn_xxr`%37|LkT>F(6*GbX_m?n?DyQmbftlX#2#kxuWZsz|{u<xc-?qY1u0>b{2t0ly)n%G^OB{Qw$BakKE3!n44)2rq}L_ISIxW@ZbPSwZ|-JkQyw$gK0D{wVSI4Q19WNON6%L``!_RXQ+i@V{n8kN@^KQ<Y;{xG80WvJIY0u8P%RG7Rtbu87n(5Sl#4q(Ofk2wVm$fw$0UJcb{M~Ck7nd>fT*OZnuzM4jf|D!mn$|TIfIO~R?(#5Gwy*FZzbYl7Ar{Lpc&ZcL@%~`3mds(aK;DAqqh$;xALSHpYpNtd1m!X<}iq_4-7Ghbs=u;=<Y4Qk1@H^+k7Gn9YNnQ~Qb7d<xSHZ3?e2V9vam9T%u=iZZSa4h>kAkJORM<s3Xi+XyD&KNLdOjdHp@n_NRqvYX#`lewlU&adaI`1xa!B$UjyY2Bi855@5zMO5<CgY&#1_=5nd~{*I2{^c`S(8wR<bt(un0v9pPj|Kn%8^q(_~`jG{56s^~NK&Lp3JK4uB;&q$qf8go`jBd|qf#<jco<iZ&d0jQ=B1oMQx&;~7JUk+T*M7XQf?AuzSbD5_wRC}pz5MUNrISMb>Y<vE*BNJwme_W*PW`*8Vzpy0<O(-%sE6L%eJ+-cB&k2hM!H@5<h?;aU(Ld+ppv0-LW&WxJiPu~#vhk?OSJ=%MM*-Z~S3r7M*x4qxsGZZxr26WZih_22pCS~Qm+5+Y|4v)nu0m_lr+_&+o9pF)v@d{jm0tM(jKEPuqsGi6bn@};ia&-vojK^Bj;xN2N9RTkGHQS=fo>j(C26CHDrjJR1rxRr<ZYi5gnT){HYL79R-y0i6V~v#E_^|wa8px|a@wr=X*4`6dYiq1Sg)ZkSVBnqW%SKJT5GH6FNI?GQv_GL;cBxV%m3RP8HiH-y^dr5yVAd3pG5Rw;b_IrnJ18L5LtuZ+9s_}^Z(179;KQXytwfCP`DV;lFji1t;@47V!qLUdSw=e-s(f<?i8JS>0mNgGC`wCTB*FQF77_>m5d+HtIIxo*PiK-q668in(i`*4;SAWX0=4U5<^IsZh5Qu6iMZuTB;?J#H(@E@&?e)+T`LmnYCOmx-!5Yx9~i%WH<G5t{rTOkWdgt9o9~M<t8p;(6<kd;GA1|w(90cRFwiQ(9_R%d$Svx*nMlXkxMooM?!&VN6No0)77WJ`rSZeez|ww@$at%Xx(TZgWy(Eg33kd*L4t_UMbOoISam1o;AI>de}AjJ{z$TF?i0yZ?3EGu0&2I}-51}qhoZY|ffo@Hq<E)l%jIoM$4HzmzU$TY5o1yNL)!Mby-f1<X%6Y;#BM#F8WW2SLZaUS(>lfX#WaZ_Rm_9bC1n?!+RH0X$TNsq_h(WuS~1YejDRhJVX`fx@N3%9MggxO>rrP*TCoPDj_dq06{8*g*VaPzrpTr2?f^=w`n?Y){V9G8!z($T0yA9&u>WM8Xy9*I-c&pz!s$V-4*+@C50)Od$HgGC2d-vE5jycpspAjP{j8CN$g1g6NbqR<WkfY83)UyS(IjC`JIwa&6W`IA)IOVtNY97??w5TA7ef1KSJntRd_<kEhesEx{u;JKKJ&+n=0v6oq!cZi3V#wdVmOhlqJOXn)-v%QqhcO}y$?F0I@ThGtR_g;ENa=4GcrmS0g|JIt}Ki1B7^qHBzK2+{r0YOc}M~V1`j@;@X@D{*~#MfNZmE<NSIUKo^5iX+*$9svb`n9gyq4d2RAdLH6NZL7w#g^Z2e+f&uSvT6-H)bD&%(V)PLkoxs2iSC@@2FHZAByMWt+O4(l>=c7&z5>0uZ;f|j>IObHUiI&cZlJbiWY>p@w*XDv6>lxGUT1N%pxK~ya7TI)3xTi+`rMi@gOET+<x1)O3fc*TJ2so*P)nnNGGwbOJTa^LW^0iEWQjCa^U8EX9y+h64gFEqWpIr<RV8>ney)#A$|ZCN<{*)p_OcMZ)6d$j4nZ(1h>$cP}Po|Vq(H}CD3`Wa`v2r+6Jc-`*}z@re)YsiJWMzY5k>RgFg$WlNI|0Znx37D8x`cWXAYN28s^r#&U)(97(Jsmy8l{;_v#O*r~Y1g^8JR;}#x!r9|PVSw~Yc4=+fv8{ah;Vy3%vWl>3XWV(?)cXF-kY^bD5iueN@hK>*{s5Jbz~2yJa{^ktD&ZJC^Ni+y%^2-1+^V+{^V3`hfyH`4i&?i8U5pbICY{?xnFC>k^>pf;B+z@q3F!jVm3**i0a;c?%6+V)G`~D!gZOq*d&3cM4g-C5{;8&iK;J%5%k=BmMf>$XyQavurPveMZquPMs+UrztH1O%#jj&S{~y6eGm}r4qdJ^)hjMp<(y}2m`U}QnQh~Dfq{r{Bbu17DgM6<kb)7GWf39pAhAUkyIYOzw(2oJ=jS2CmMNIVf!K-T371f5L5PZ)4VMzMGE*Kuq7zGuX4A84bHDdWU@Fl_R#;P+GL7$mOW+-3%yL8!Y<s`osP4ObfwcFzxH}o30s}TUc41}P#%vF+O$^GXJi#V^p3GWj16@$Y2!!G$CpE>ljTXnK6;9}6RXk=}92*YXJV#i$65K}1CB3a5-Bbi0fTi+HqnPow4*MkE{R_T<_U8~6&XA5iz(L{K&fO_jvJtPvM1lTKLwyqaJY|Z+d<m_RQ+F=b|9+gqD`KY=*5Pms1)zs&C?H#%J*Zt{@#JgJP$l=*<Mg{6JhfCk1IWrqV~`b-r-l?fo@sKZsVPp^Cyqyvi-~@Y3RM`)@|}IN`@7)zmuLRx!Mx^Dde~#eIT%Q@%@UVL6o9G>@F#;0_2rhcy4)pSvna?PyQ7+QZCc82Ak(a7CK{RrmJ_29+tCx+!lkl`T>G~ik-wAUUa6Gg=v3W%d%Z~K0y+1C;YS$jY}`N4LilO6i!~o<mnFHWFiPjv**^@{mab%+1@x#|nBaxAtGJ0vanJFJ4-!V9M&9FFSq5EJ%QA9kT)7&IJD!t+jJ$h|%ta7A{Qsi^)q>XddT~E|A(FT|fZnW^F-tcdG5Rp|;~RbrI@+?2^?0jzY9y#08nxIH2KA%{qXrxz%!?<UOmyszCaedLzdMkXjh%2v-%j$8#($Wn2hj1b|L};ql=PY%F@R<pG4aCl+Fw4i*4$WRA;x&vy<e3P`LF*1Sj$FJ(JDpdQ7=F{-808w$9cV<#!Pn|KH5(5s)aEP7?NP*vIFJ#MFZj52>Ej^gpSZvP~OItdNGpCYRh(}FpTEHa8R_nWhaz79J0lkUsobVY*`4N_mF**u^1$HQ~nBIEotL$Z>a|bp;sn^ojVV3zS|To&rZ&IW-1+lN2+(zFiqFT7lC#^w?oc?zI9Pf9c#N!oNiuBv?7WHi6epw3=A#}C<3!%^}(FDjGQJmvLJ3n;D@-i57*e545;OWe~-}%R)l@rr1BK{=;)%k8+*a!Ms4pxG#hpV^I9}=a8Yfv?+>a$)sCaIQ3PK<zA6p!oyqcq7QRbXXEW$sus|(p@-{TnZ?-11ssNsllY11^BoD1iSz<UmU&I|v3M#0^%SK5fa?r~;4em&thm(HFsYEAmw;3YM-~{xuBznB#wY?W(^k&44s61Cs0$%euDk3g+2MYlc>xW@umUZR|*~yOhYXev#;q~f-Jm5w2rV2I08f7?>4h=JdJ3*WauY~lqFey84-UP)$0KU3lu<IPa4we{c1zs4Ic>QwXO1dvQ8BuDC>cR?Iy%Z}(bhqhv%z~j4%dviPr>!5z)onA49lIUaL-^>dq9C|NEF8XcJm~+gNCG^hRFps3X1zXSJ9G3aB=Ufn$;s3e77SH=aElSYK5_Q3ixDvavIH?fa(pw;Dq9|?FLYQf_!iT#f%{la;6MY#Jg!jEmdQ%R8qXrG%Ll~uAv>C0nlbSz+h<(#4!D1yV8x;q@WzQ5QpWJI_kMOsynaq{!{$+j4)m{T6C2rK%kb;Uz^_zGQzrDTlbt4vxmX2<>5<B$9;LE9(W}WUGH#2I8!G!H8Iz3o(hjaqWp8}iKJD;T(_C~sWsaL%EyMHKV9LCe5=y@P*2nSC=HFnSAx(Uz2XbJIVH+PHhauo=U6?=!Gz&kDNThO`&6z59Ht2@};l^Yh0n+0c<keOSpu=NZY?d3YRa6_;tDlPC_#`og)u0B`eLZh7H8OWc`yJ#=<Y3^UA|C}9&`Uehc3NrW3^+g+Xba$*hCRz#-P|rfKjO-lLnUH3h<EV3EQgG33tnc}>s(zw+yU5&-b*wiLzm<*w<)Q4794FO7B54+4sj~A*zH|zpxFSt3H5`m74#x$mvbe&z5+eFR}CY$r(DogHH}`GcW$>u{uX%~)2Tc)=Lp&>8lt`2l;jIRiq_c_S}lWniB)*~Ivy>*QHiPZH)0K}bGb6PLp&3!?vUI-#A48U5R6Xs>r+MGKH(!PJ_<kdu)u7}(WpAWNX92JJ&Zq|kzEtdeup+zIkzB1`#e>J;v3jtcT@3)iQ@Htu!xMTq;UlSw5Yoq0PhwyY-qUr(q2uO$y=m%SqRj}YC42ug>^h7)p8|Q*kTZ3mL$0X@$Z)q!v}Zcs(IZ%8qE1QFq+=(FbXrd=9Qnv<t8nb@py9pV62oy92D);L5GY<-FyH#<=DSe{8rc?*3|_pt=KyjteYX*BV%|Smq6?HTV%*jYMfH>&j?1AWw*HK=Q&_%jY~6c5;(Ic7%Y6)_=N`4yBlHd`4IZ`3Bx<ll5PLhFpxZj0BNq4%Y1@Qk8yu6(UCcK6fMn_R)_9`VUrt{_mHp)-BxumGvCfGLu|3gKS{ZEjbz}ctW^umo1KY_rzh*TD|ATL9TYLmB_CwPinsORFCaN@MCVsuTY=J;d_kH`wmUj7k#0cXyl<lUDvh&MH)Bp6nTJ6Ah5|(eoxt&QaKtn`nJv(FwC8J2pGVKg6qVE4vV#Eo6+9iOehy&|B8cO`i^b~xjHLyWyVBWYT4251@~IW>=k3JY##B1MJ0*O9KAE6ke8spKl}wchi^;jGbVQZA-W$;*+0(Z$buU(jF_s4+XE~xGd)T6<pFBbupp%EF%TkLZRxFDpUreDNFVedvuPYr3bF#kw9;n0gt^x#3u#6Pc+A{(jA2#J|lPp63v&_yVj0h2?yRp%RPThnv(zRUPZItYRG8bTSq#S<bDcQkDk_|F**i2}*`R!yI?$~ZS!ise?d$VVe*ac-l-Ajp<j46lGRhLtV@Qa+F;03FQbKM?E=+qL98zb4Q(1}EF3vdKs;GEZYX+G%}Dm0HScY(W0D|#RX4=*;gek1a%CB!wo$)@t-Sfc}tpb6fLk%YFwt~K<iQM6gWy!8p?w__gv-GcH{zAJj_SOi2q{D`xAi0A_Vsgj#Kv@DaMEz<01MjV8C73jGr)l7lli$gUtsj0ZkYngs8tr$85;bp+VK4<!ZvN2*MoRDao<&PG7sN(C>h%TivvhXIuvRg(bbSmaYv-j-K&8|79<ULdYg{mc<P}-{79ZookVnXm=+MXHN3Q_d4BkZmx(Js~zg6gg!V3iZdqL}OCXLeu+5kF1rCPSL=_RNCHSYTI09n?*}f-3ByxpO!eUzq3crl~zYW7z~uhZPVp;wFE7tDZ}ZiNrlm%{*)~c^Dr;LAgQH{m@eqKr>1<#D_u|#%xw<Rj}e|nAf@T?rG2zqs^QCLHQCJJ>)FWn?mc=##X9i_f$3&y2N}6mVTO*X7dL75D{WPDlV}Y5yL1h<t*iL0?3plK75MJrIy7FN#bgnl5}TXP!S{6>|nI%O^#vok{P7M1!!6`j5|7s89!`_8&$BdwJE*BwxKwwDL!mdxPyFMbo88Zhia^(2PNuBi#avg;OY^YEawBo7O&^DN~n&izCra&!KX}vs;|-*^8VHq##*I0NkA@PVh-FJ)<&^VbI78lYfUh6ITeusi}Jo2U^Q-zi`1S;J}Zt9m}1fpOs*9%oE3v!*g4hFGdS}FuqG39S3(!P{DJazv3)_iSF64+DOKCpWTUs454o<Gsl|&>!aVmgq#~)I32CKRNvJ;vSLL<BWoGxfu$(yRNmZ1qx6#M#e6w^E*Cb3NNBMn1RrH5_l<v$g6?a0ToB>m?5lq3;U<!_eDFnsWZxs$=21UV3|F1^?gML*o)eDwAL&pdB-s81hOcV~O54aWRe<VfvyfEk6rn*Y*F~(6gWxr~WRKwjRut4I^kMO09Z{$5Jn~*gD(0>9=!$7>QoOb^Zz0jFud7uOG&*=4$r|-jag1}JI9OX&n6c2ffsd?tlxHqZEp|x2ETsZhoF=_;V9bT`>P8wELMX%j}>=dT1ROYYE+Cdb`r^0t<<#zv+)KgR^QOgjB)FEUZrz$5S%@nHceI6+ttoIVAMDFf%t}lBcQ&QH@j+=3RD{@6M=`37)!3f`Usfl8;CY&>k-jJ<Eh>&R&;vxnW98&f>#YgEkXh3@tP;L{_D+8?3;RE-8GD}hf)i@@^Sg;3cO!1Dc9@wC%u?0R9KA1pzSVp)Xm~L|4=7D$dM<Xq;P^J<jY#Zft1ld!~7}-c|MEqc!J^U6YG7Gw2m;xts<;fBNG@OJkM!AXA{Tn%8jv6j*wV>>71lDXPAB6^LeX3BL$Ayh^I#WJfLT2?N7JuBdM2JH!_^n@oB1sj)|2JM-?`n2y3(EduLhw!*6_IHRyO6Fi25yg>p(nr>&_EB0eDL*u7Jh|a6DzRFdS~|60Q6ah9|&SM;Sy`Wq(#pq@8lZuZGXd=6ja#jRgdhg{)ED*h3EfftrchO@!$;watCEmCtBZUcKc3_-f=L3h+zSAIL<Iu2wBii6&fUSKf5xW0g=bgOz0*U;g}|jlV?wB^D9K4l)iwu882nux?0S>Qn^cAFRX2@kADYtJv`NJK8W*4Qq0<5ymdwzVUK#UYh4-JnmeHrsH3#Ym0YI+_wZvUT>Mbk3<Ly?-dvJD#bIGj_r+>>8d;Et(QKtzH<rBsQtI!O2JW~KMi%1qPq>EYZy?~G7@G9Q(i%lZ?G<3K_G~d~ohw+Wt<m}nBKgK9Sgp92)g%Xnv{)^*jI@2HdVxa0;zTQ8z)qiW4KrNsv=GO9|4Y+Nq$zrif5`CXZaSb9`qloYDN+I$1qhaaOmA%L2eJ+8v|Fta-+s#8w-Rb#o^Drv#ya0P`}eAF$f2H1`nuchLU!;rcn{qk=Qs#wM>9bW8*n%+k~4HVRTQc@Z0=d5n;)jaiJ`s6IQas@<!Wa&zM#qqEz0SM{Y;SU3(WwQ-gG(yU(NjS!@LjdO_ONzjA=LEbl*+XR)La>H}7W2__V!`ZlbZsylS0TfT?-Cx(sL|>_b}A=*3%W7=UZL6<aliN4^OLXsY#S?__A&Kt}8o``akG+}t`qWLzcj_fD3vUs5y?*;g8GN3ZNC=ZzFsAz7ff!z%%qz2wy-c2T1i*84wUc7P6<{TZc(yF`B!e*D<$@q&hS%%h)ts+|1cI9!yf*@6XN*|D<^ZN;hT;khK%b7s7AUg~M+rX|um_enscm|!Mk4wOCxYk<U^E!V1}m^i$u<c4g~sG*Axvl9Ob5+ba_D7p$A8Bor;>5b~qN$u){gkka`yIHpG5SO3$7Gd$-3RWQ^F|Gp<Po7zVGWyeKZlxXwmZ3$AEFgkdF=O=Q2wCdd%+q$5VXW8L3gj^q!+sVrH^3(Ik#TH3=LmFd&rI?B0#jIF$;3jL(8*4e9v06KKu-k=mwv@<nFgY=k0a`=Jw@n-rG0>v1AT6sLS3T&E216xmrCrH_d+%bj%FTCex3_1kTTn)t<6EM$zBEHSV&-xPu61K#1N@0(CO2zz!$bsYn8p~Cs-G3w=6FXocZBL4E(v^iCu6f;z<~Ge{r=n>owgZc;AwMtrv4aAD3#?4iJg`U22*?tV+=+!D;8#roIfH_-s93d;|+a$k8JPX(K^V360)n&Q^@^<mPTIEYQs3^_}wAr~&o8xEAJBv=kb0sn>Y`6j2IjwB$jY6}wN$yruHUs^D0qMthKs-sj#Re0;W*2v_q}q@#o|K!%m`<2OvszOLi~FV`;X7X?N;?8BB(RimDg%QUR@gL>d2FwQtkP}8k$Cl#sY9NM=;YclvGP#QE5vRuLs#5-Fyl@K(nqb^>T{#jC&e6^yadZ;j!i%|3TIMCEcW9Ku&{iN6_PfjT<UF%_kCYyS0?$^)gjVf>xg@r%_cN4)b62_|M{GN_@e!0UYACyXfSnO_=M!VEF<)H;CQ+WPFh93(6aC3aF5vdp)F2#o;--7{CqDW4v?p8VFeGgsio)Bgtcj3u8Dwp*7y~5?<h(4dADga9&|3h;Qs<nF#)(Iv*oiicg>T)j5_Uh6AwAbXW-CD(HlrMU*Hx4|21zi-a6O;v?Y6Ew>leJsTEdsHbEki?eRYYUO@~9C#@ARV*g6lHD|E>S=_yMEks`x#v9C2y_1sfiEK^2Sy8nsND3sA}TQAYj_qAM$QGlF4`H3e_bqA#nqn?1Zt95e{I3KA8SptgYCZD!~c8ys$5NCLqG$g!WWzUcG`tZ6{zlXkc4|D}Wy4v<}<uB3}Ffg?N8K^isIg;k4k?6JXJ702^EMHHZ$%hJSp7%7|wCT9WPhz%de7hXEarodHS&}1#sW@w0>XkZO7rjx;pA!c`47+`8&Is0;yYHb(<Ma&{gRyXhf34>xHB?pHT3)gSt*`yBN!2mc{LNkCUIV3Tv(ne`>1tgMu?iTbmjR*o9K9}U+hq@H~OAO5_eK5F!fiDX9xf1H0G6TsqL^Ka&lP%nuPrs8hiscX76^eORCfjk_Pg|z(=P8_EW;m>m>OFhY7OfK|S+A2<0c=hGSZMqTg|rc$wVoaTRU={W4TKkPVLX_9tK2bsICaXNwp-<`KE+1xnimC7Exdt0qn?wi&hrNv4Xb(Dlxh6K1bDnvd%8<jcx-YSlqm=EUNff#Qs)L_@}TQIBotmwbJv@M$X(Y7MfzjGe~rD-DKi-gcUU^>Xt1;7#rT-w*_2*#fg3NLuEk|>Z|+hU<(tNG%c`v&CMsTi0<q&m1Y-@cmH@z-jcRs@r&=ytS+1ZV)AKP{e>q1=vsiMV^zwbfNeiWim#AM%?t4d411OM+G|(c516Nr~%8%E?4BhVh&~2)t1lf$JAt=ERy`bNw^uM}fBgedRnJU$Bjnf-mqkRiNt68g@5`Q|}ei5P0!bT?S8}5OqL}gK*73FLq=U~wsnXo_^#D%&gwO};ZHS=kn(7p=&Z#-vKm4(xNf0XLn!8EEi%?3!0+|YCkv68}(Pd^2hgd0jnY`A^!UjfhA8MK{p{ESKh<;&uPNslTYnYD_wJjCv4RgpKX{y}bQ2)fGGvWJ-OrkhNmE`n;ZM&60n3VBC>^dT)UDO%X7#_JwRi3?a-{;bi99?m@@Hi0F9CL`nPXRrqh24=m3LddV+b<Y8}kXIPoE#LWTPz-}oLq08~fQijVJmKJ2o{BRd^f?Wvjy6M^E`;OdkjIiUnaJ@M2h<X%@8dRQrYeT|D-n^^rLZEq`MO1{AT^1eUXW$8WHhhSN83qfrN){rl>{_rmDO3KkG%a3=<3p@rYN=wGCo+R!Jj1dc0W%-%tMdK?9B|aj!hzd7b?MVjQ($`gZ$ooi!=ylPO>Ee4g=~p&mN$G;Uu{q6fqPh7LAzTXA!^6x0;=L+fnveN$N-B=+-vj<>LqPzW(5r2j2$*qM&zI2#{pV*xstnUetp9?ZSA)&Fy)yc>tN}r?*f3$OM=Jc%$#!kt2vb=I<8x4m-rT8dnzHFS#6%OUCG3GEVWv>j+tGD-crN_^WIK(BA1nPIe>Js=Zd}Yox$AE2Z3_<1BaRU5!N$@9lsl@_8O6zA=Qi%)Y9l#qi{AW(#MY(0pn|Sq(DrqWMA>&7n`VWIanX0M=V)u!Qq>sUdW$9<9$V_W?g9?12V1A%Zz3qv@w&t;3|t3G6i~9D!ZC2}qxxof*bFs%zi7$y(K6vL%8&+K;;`&>gwa?Pn$A@m=Bjx-tp7zY@S9d-=yt<7&9L3I!~UUXB&LT`M`W;w8%*OcoGwesLu7)C3tNd36dNwPu{gLAB^|JGbvzjI9?e4m-VkU5E7HnSH7EXIWYP(QTw^aMO}n(YBHLW+UZQ<O=o7Z%6+E7}lXP4eb<eGc=x{g0V($Os_0WxVQA^_bJ&Lnx(3yb8&UU$6J^N9(Jy$c2w{ws13U|W%9*XK))FM)5zHFnO!~_1a#UO@A{szcDl8vN7r~2O|OIkB`Nfp&7eB!3ja^Y1&`CN2zG<we+A|}Lb#~Eg^$#SCPDS*DYb(VT_L1va8?-&8-n;zTh#Upa0w$A>MreK+MNQLc3Rex!Zil5BTvsr=%B9eKT|^BnTU-_g!Yy{tcfN@F}8KG8d&oU!PawsNM?_)8=rcc13Xe@F^zM0KvbpJ2aq?f#dQO(w4898Bppn{H;1MKF1e!B%k|w<LZoQA3xLX#7i1@)<3+yJH;z;aJnuuETA4mHA%MTegbH)1v;3LUY*K?4x_o)yc)Z?`^8rTioP%A4n<CSLpt{YbO!5^KC={C?3^k9s#k76r?nig{@^ihIp-Oc)kqlqn7ux`<$j7Fq(p>~1feE6tGNLwB@vw@19Qdk{HxICIvvYYE)PHBbq{#fgf9?U@>(^(ca62-g0+v96@5cAMOluzZB=!BpG?r9fjnk)^Y0NI*V24VcQdZ{&zRjP4(c@jJ=eGYLYA`3gr?lEmwJvhYv2be%{_Wbqa4L)2VJw3VQ90%><RgMUC_9g7fjmVV>MYNyUtg(|q0UpuJOB~RcGBH)W3=*|WQ*Z<Zz@FmNJiI%D_uoLjB`?u0^qEgeB659^W)s_R6{D$Ih0{!FfuLAnFy+UhAi<^@H)WGTif5$?fDqn3f_SLMB=Yr@0VNx9x1zJGqn!mf3nbjSj3WB>lijL*Ba3x?56<_00&WH-wh`~Fb0Up80pDzZoLf%z@%9j@<Te{4o8-FyRVGx53Hn%?Kfc|89orDJ>@Vgppm3~LY@yVb>AYEewz*+Dlb`SQx;;Dd})vt-ePHsbRrIlqc@1Dg!buLBZm7jne-#X4O_53(OW82w_yf&0_oGDhMQEH>%G#$gMeaO%RhNJbGEQ|py5ysNZ5*$={O0PLXKgZeY(#lL9qrybKdXGnv}Y={L*i$wP@~cxFF6VjT`(ODA-F}y!##AeJIHQA>nDhYZ|L&Hmx)!9I9}m&i@uz6L+qwSU?xct&V6oRF2RhSknc6JVGqRHdnCx6sGDCW+g#`1KF0$LRp9Fzm-`UL?GRl;S|O`tf=8?c{tUl<$1t1PBlU^Z}jRQYjg@)97BpH&T~F^Ho|d79Cd9&7gD=Jw6R9_p7K0}07*mdK7VXD@+{=aAdm|onO09c+#96A{xbEG3iQ+vEtNoL_FJKpHKw!S>HB|q9WN%Fr5$uL4_CkO=Q8ItQ!TymWSvmbVY}fxU$qQL`z<E(p=Pu7IjecU#K(Kk@(t8Ihkz-l1#_m$v(f%UF|9r{7N5me9ZA`~30*aZ?I!#*9^B=y+Xia!azsq(QDF{(;^V4~*|H8dby-pVcvyvwVyBtewWoC!j`4XqMcLgk<kVJ($hg2T+5`(>>7yST%O6~)`+b-wlwSF}634N${m+sWT+Zu0ctMl6H51*|2Y6WQ90ARSb!<L<&&_)PQqQ)PH`uQpZC7?t<lWjF%1lIk4lHCZa9yzh1BIkVE(=<RU#Vo5g68B=EWC?9yP||Y^J;l#2B5M13Ore)g|J7IAu|#~KiDfZQAT6L4E2W1JR*i^=4IdA`A;vcxd#jdbb;REX<Lz_x}n+zJV(MTwy~K9p%x?;SB{c`^`PN^Sir<@0_rWqf23Ii?Po=Jxqi{}KW%U`b<gv%GYK!$){AbkxZp#fdN<l2#BT$(XPCv~mxxsh+}Q;WPhhyzh&7)tcFKoKvCC>t`={-Y=6_&mq1kLp@=BSRszT>Gu-4?3=qZqTQPFM2Xz0f`^NFhld0jKHPNLY}cI>m!iZoy7HV!4tJh_Xd9(G~)o#-hiMIs6vf^IZ?GtT8)N`ER@=oA%NM0h)r12xC)3oYx`PL6`Q6k~j1A>Z%NP~`b;<Go@gOt^OOhmVP@!a!Q7ufxrC2$mc>(k@yY6RzG++IAq7699#RWXUk~Y8F{@cUU#jg{Z*~E{JxgFf1P8mV=MrlrY8ml5j`ZQclqi@uAkXu{;M;uENfg!lvk8Pf$-5_`qPS+y5y`g66q3#`%d6wowq)RU2OvMV?>iNH!+JhJh6qe0^wq@d<y%!WUo(#iC4a1Rm}yG!#kW%pVI84hNIjv$S#6!ol6KEYCEn5QR%Tf$lhB$-rmD)sqF*g)=Z%$)=UYG}$K>1K({!^hq5PJQZ3p{?#yc`_?>4G=3_`_0YBm7OI7G8Omu!u{7LAL=RV(`pEHEA`|V@!YY8IU5;fC&%RNcaBSclAsZ}1rHSBaJCG6dSN|g9EujE2!ovW5?3iT&U=F*DWE&M*Mx7^UTqWzUvcg*TN^Bu+RJ30s!;yJDrE-*!F)nDv;Uwo?F;1JqcjYK^&ag+K6cq~oi$$VPt1o_e4>qykU^6AU76nIKhGlVJIV;9dMK;198q0OG$<5-@jK9o7>1DdDD@ul$F>phzFU4C6g{C{WE}Te2$z7h~PwXXgHk>m`R+NUXkrNF-(M=`T#3#C_f|}6$!533EtHRm@917(p$;DUk=<Fw(4bSM3cGeaH6HCe^`>`~5LyyD?7HoIC&i(<mUnH@G!BRohs!=<u0_D`;fCwIA&z?*PwsLaxp&l;FWdOZEr<a|<K~M8Q3r75Dd>2zmd&ANkaz1VDfE_C^$BjOeFe)!?ToYyHn}EAjwkF_fn3OS`iw-?mZ3!A254b*{?n5=EO(<+m8VD#oY>W>U_=|c8)ExOx{*#n#3hKDA^iYfA<@~Aj`=S_)^GmYUFYh>w#+MnZAduR@Sv7euBzf~~7K_e+Zi~Lq0FC{~Y-6_RRdF=`JuJV}6yntsd$A4jl0@S{>Oa5CxM@ePGvP`Q{|pourDZ%Nq~G=s8D3d@o7Dy`egx{Km=9ChFt!vBdJ&wB%6zD%R{<?_?@C?(YdXwFCEmPg#7GLcgnL%T!B{44TCZJC;C}kC;R}xZ`~qpTDVL-R46cn>bl^3O;Xio~QDZEBp$QPRam2?OSWlnlAbBvs;o_X=?}1!%WA){bExC@wU;i-cgB90gKGb{dSeqA6(Fx~#p$R1NhNe{O2&CMH7Xgbg0f8Q<$m40QqC!R>*pKZAdhKK(q8^DOoP}m!vTdS^clWM`?`{WtfeFOMv?JgUE=)Ues~K!#^d@0!k-0QRVz}QW)-d<Q*mjq>{c}Q2cijb{`Cp-YiO!U7h<R_ZDvuL~G_6uh0)H`oCt^L_(YZMQq24ZYJ;^m$byKHj$>vtzk&;wfb@Diis4rBNso8v7L3me0(~0?@5sb{Gl1%YVlt3j~wF5XMD1kdJf5k(7r!7<g3DMn`nILW0E%48EokPk;4pEOFT<Aw(E0-R*(mEAJb0>0~h8HxKb_k24#e18ba=#_J>`E^&rG{c(SfkqHIE*cYT{sL9m<!;hoyy_&QTP{0M%Lone6R?-`c(R$7bcD<Ur3AHF*qy?4kZ*LUwE^F@#3iqm**#RZlypSpXEPYv~?W6lOlU*K6kqInlg~i&+^jh2Q-o*fH^fB2qa(B!bn$L9VWX9!de3Uq}Oh%<Yk5@q-4NztoD0Zjnda>{>&-Lg0`vlADhy7i3ucMZ~ZdW_{V>OHTw?l(I7Wnku)lsbGqV<g?bLd`?5$+3{@qTmeOK1<{-FPU)JN>mgv(H<|M>YV6&XFsf%o#Sj$(arAo49Bc~TxR(FtJv<`+@B+N{y79m~!Id&X2;Y{jz6d-Ss7yRv#abC<}?ET1pRhW~ut6?2FCNJ5`>O1?J_b1MAH%3N-I&$b<M6tkrLy(lW)c&=Q%FL&?;~5K5W=R7sC9XSc(;V7_hKw%^f)NK*+FF~JI3<~m?j+Q87bih+&-5)eBB1E37U+L3=+`iVU_o^5<Q<A3FeuW5OT%#0?e2cCaZFb=aL-ucIo)1!j;MC1lk|e<0Nk!+M>rJZ+pL>A%*%H(h>ZllM7w7)I2?RN&Vj=`l-aH8nlA!G@_!T5=A7VSQ)+RY&K}SK_=+I`tCSf_pi@XtPakRz24)#2kTBi#N0`9v{D?vdtD0*TU@LElf_R(NprG$d#w6o5BQ;TtR4xL!H1b|GXJlFlHW)2K!ODy1O+m_?zdLrU2JOI`Jc%*`1@)BuY@-cwi(j<twcY0a#yv!>cJ|{t3*&U;-8+sk>C$OyMxqvxcX9}5RA0uGZDhDW2RR6%T?a|60XFcHaw7|%TZ+fb*>*uvvm4V-%8o?vg-{Jo-1<AO92#q@?wr`n>>Zr=-`JCb<3TBwqxxU22n%&%hFngLJw$}e8c}(=f&D|s-m(m8C)3(KT_-LKg)PXgOh0CaAJ8?TK0r0yrD{WpXo?q0;C78!UbYLQa+}1J>-{syOJsboTc|@1bX0b{j7YZc%S69|MkH3=&4$WG7cQ=wtXptTfQ?UOXGJ!~vW%+mZDn}5VhF;CM0Bs{bam0kAK*4vC1uYh-Qvzj*X3$*(W+^17;vZS>P!Nj#;kZNylz2T+9jWv%PZv>-ysFb<tgfhSYivg56rMj+_Jp?+~4WVa`~EzH=*jk?Jix6>DjY10{Zwr1_vq>zBr&uY*4@Fz0)tVCrNZ&mR$p-Ru9?zI`(YN@s^=Sf(5hbMQ#BUchUshXJ;OiUfSO*Ag;<5^!ZAw*cU7{C9%42bVaHkffCtElGqIeneb;0l6zizk8(u^<*QQhaxA5SOGXOPr$KgJEmIg{<j)1@*a`4BtE6mZl~m`VQB1cBY~RgbkYC$#R=%lo_dv9B!aH=V0a|tPdVD8$a})_3znGYsL2dGX$?+0bhA!CbEYg4|v=U)r8aJv#Qlw5!>{;-VsA?)qs~ArG`HssreLo1rO4|^kh5NJ#!Fuo!ZT@#l?cl(w6D%vZ0iE6mNb}lNbTG-P5g6zj!c5#k)PrBBnpepAipP;Bk{oHs2!({?hnu9Q1!NecZJr@(a_tPP-;J&2Pc6#%D$pa%RK^#cD;;{0JHR=v*S>D-bS+&~@K|$jTmflBEMy&PCEqpo4&ohSD5GdB5}G8RCHw|x&NRY@xl<Al8{0~<MQx|72;HI0KrrlIyVcJmKx8VE0f*x%`!(OIO8Goor#?-q(S~NldHx5w7RI*<-m|g-mT;d2>`pcN7l0-s*vOXQoyPH}OKFk6!>CGnoJh|J{Z3)%tVCaT{6>+fEv(j_ZVLA_xIHF5B}QtE$Rlr>^2%vy-p(>Z%pJ2^Jy5i?o%$3PXsY%3>8vzxr3WtM2-Rb!B*$XiIOf#aA9aB`Ej&(66o!7<><_2=a4X6o7|*(iHPHYIT~qMw<3|sJf%k6`os`I;+th<Z3-GxpJ%H%a1OVq*$^P8+ue&Y5_l1Ossqim%aitod#SP%TZzgaYXs|9NamJP*T^;T-7$sV##z$8!g40?Yqmw0p;%0}{4S>Zk_)6+hSNr*B1S)cVodDEBx!oG5t$qNvcqZD-SztZ+N%0{T*t>sVSJ3B&ngM8-P5iC9sOl#*`wR^{<;PXvMZWYbunYOL5BOv@<HR33D**9JRGek|XazA&HheNKP9eCxE|nb_cu(%*8UO2~nQRG<qZiz_1<2FMDsz&Kzp?xOrnAC4F2R)~N5}n5(ZXt2-U7HEBDh#DNC#UJ4$(=oD&mX^G?qt6u&iWkOZ2>p2r~#iq$u2pb;e+OB?k_Dnz-bhgtiZ|15<%bauSz(@N}ktx}Ij^m|~R7pR?<Lbt2Z867ZCVs7iBv-xjRd0PIrm4w;KL@h|BV&OF~<D=~pO<A*%k&ycA$=z_IVCl6#8!YnPGE4o0Zs7m%6)`=dGgwpRT--^Oa|98R_GFk=GZc%iL!2uG$_}jj`ps^S;jqs`{go$Y_LE;AcOGcp4&_R^bt&`r-H+f7`#dH~OdQsnDH!?^#C;gasYPd1VPjqLhM9OQ?Q(WLLldonK2=n4nE#N|!C>ggSS5(mhW*Y>4ecsBO^s^71;+IF93TMl?+GnV7urs)8P!TZiIEQb~^;fnd+i}MV#In7oV%9aX#KUQ3b;052WE>(2xsOd2PMa}S5W;D7^;!nR8#w{#fV0vV_N7nJO<NklxSDnQDsifbTbxdETU1Cy(V`zsLGnql^O|T#J*HgFtZltY+V`;84Qfe~aCwEdNM}#TCI&5(SKHvAI0@Fzj`bQHhwIINF|OTjEUx=wJNY|>!r!tMHj_To=+ywqs>E4~Z6>8_nQ*wOzD89VMJl#3ARATALvN)9sMW$20+~Rx8pVAP?Rn_x#=(_7nmm?sEeAvFp#>Xa$6>VepGkw<EyFVKEbL3-5G{)XnXGQMmNIl}-^#?>3hZr<7^FzusX5i+RfTg(qu^PY8<fU3*e>)b_s!T3^P00vCUJVFeE|YYJ~~@ljdNG_C>;AkqwiDB?wwfQp1${ZXjI4lP1WIm{}Ey$I4?hx132RVem<ujLsG=j0$1(vWL7O$5srd|qpQ@^taoabb|}?Fa!+(A=LfDGo_7ySAlNp~W9n3L_wn)}!B1dI<=#Jj#HC_y23%pkZ*yt{lRyMiC?b7}=~Wi7O(;lJAQjq8O{m8KqCTW1tlxr)L(c}L8WfhYzdc#z94$>Xk)N>%aCc2t^O`(6B~A+7r){xTzXHJyt6wrn0B*mq$ZH!NE#dEJLceN?PVz1P$o{KTt&f~N6)YeL8g9f;$N)^8K>C^eK&^HEtgjZx5>VNnaQws+IPn2$A|~EYg($dpDLySP25hEE<$rg92@};?ObetBaxhEQX;}r}cM^fmLt>0ZFLrDJu0#e}Z@u$6zBan;VW3~=Laj+L59TQ)PJQqK3jWe@%_BP8kgyM3-Gy+?+19`4C@`1A`U`m0_Vm7L_(5*fpit6Ct=bOq1=hH!Wc~Yb{57u0VDe$Pdd{xP^#y3UG!${AYh!|*egfS6rD!U~pg2~Q>?X&xbxO|yK7z(FM`)t>98o^^QNKOJAhMB5JmJ#|+uczC1cj1Q>S{g&Y{8SHnbWE?%2jYZ&D#9*+5*oCjV!V-ybQcm@r%Jb_u*(h3C&vF3jsWb#_tMyB`8H4)eIQ*ok|a>oU>s$FNqD!{C%9>KG{olLER}#P55kxNpAxguW)(L1*mJKA#nW{(mJHSDp};q(yN8mLO7`@D44ycz(=(ZSJLpciN{r1PFlB4gJoCoVVT^)K!f!EYGPpP#<HahunnsfMMg(q-5JKaW(m&Oh3X>xU#j;e>V1B#t3u<cHfURS3d!7L2u+Ba<Y{XVo3OGS2CZF(DEw@7_VHMM32cP1sTdaOO0h_F;`CGru3c)@Y+sBpiscNoGO41uX9@aqH(op;qYYS;`4Vbi3B7sZ<E0X?DBT!xqhPRN_1Ow6*Wt^12P$IyU}zaTj($yE9+mPh{eZEgbHb`wl{Qj&9R!PxLWJv#NbyKBZVnj2-GL1i5zvk%SKd&NOjA#P!h|3}yQXaxbQb^$uG=TQPnJF@O+gnRs~?)Z#;>}hPQ)<MW6or1WDW3CKxkken}bB!uI%yMEb8e<U_ftMrSt+!L*!T1oe%RZRIG*6T$l^);KG?HR7Ul=#X|m_R~d-FY(&h)r{B?`N$^6~Bwb)MBP=WM%us**Jj50U_y$rTq0f#Yo=8bJ5fCp90$=bVL@P5vplZ%Y1ixw|dxHj=&0*cNnH$HT9_^DC&P@cWbG_XoI3r`3ps8obet3(=_!L{$(Gs_t2b3l6GiYw8Na^*gQf*JK1(!yv9D`)?05`9IzW}{C3?PVWBlH<w67PVbXz#<e?Vg;$RF<nuI}w}*KHzpJsTM`?!ae=iUi1-+`Lk<c?~bi>FyQ3mfW$K{eS&5$9p+y{8BLH8IJQM)-LGx$KAetjvn&ij0XR3@r(v~Wk?Tqxvj;+bt@&xFH$O6UPY>P!9H9q#7?{-<oIqv6aq2Bz;UpkMWTR26S77!6O&(%Hh;W%P4bg{__N;@wKT|<@7eJ2Hav71Yny#(}?_A_fSBKUcwP{VV{Rb5#&P>ig#<b!U-P_&e1hHB7qR}iGm4(6*akg4Ty_XDK4u3Gc-THjHTL<sz*=JSx4+WC_m$Wy$8)l}VKXs3EhFEKP)7|}poIy=sWM+~Q?sb<m5S<&kid}ZV3D+}a?pF-OXd|*!VK+_LBspP>3-lOSk|<fcI1Zd&Lo%-KOpd3Sfub9;4uYoHYkUpKhO#1`1Tu;>t+j_o4<XB%8(JybE#UY#>wTw}XT!aO3uetUP3iN9kNW8%TVCFw(gx+q?rH3sE0H<RC&9>HIf8<~q=w+ZUe&(dXRp*&#A$F|Kk9^#FPN?PzOkCuqm?BsA(6f4FdRg*)QFcnp%}<@+Xf;)%QtJ>BC?4CT72;3_%_4nbP!Ss;Mgxdn)HeYkR@)kV$RuvR=(S>ZTrjZ<5u?Ra>6?7rLUF^9FW%juQa?Aj;>jALZ`)mY4(Bt?10G$ZOQy_u(8<ll^6LpptwTL5YrfgnwIL9<b0iH__w5Hj<tyfwo^CE*p96My{x5$*ATbuTp0-l@Y}3)N#Yrxa3DuhB=o^~sw6{L1seIi!ax!wRe&mT(GIEb1>$i5AWCa&>u${zkhT*)tqEW1Gy!~XdO#e)GdWJajFn(WyZT2{3E`BmiN?7Ip{Q-KbDiRQ@_6V1RKz>TS2}LaO~N7WeNte8?ieTg62lagg8coRQTiJ?V?cP%syhk~aNW9!FK@*wabEu(OyzPu0j1JMWuwyWqLj_IyBa5eJ@E&P5r~@kg`a`f(kK8vs}zPWrC(qxKhH8p-PV$6ZX$<Ho~<IKz}1|`wVp>nwm)B-6^+0h)b44XX^_9GYTdOK*5O|CcYEQ`9lBkP9CeW|vZo=UIq*!HBPhOZX>A2sb}WM}^S&InIN+U_n9`-{t!g0?TO)!U6pc1<o^mEO<GD$(6YpY3zRWFNvR)*FqBsW3S&$G{>F3dFkO$L(qwD)LbkhTX6&LTbK0kFSx2P#-fSqZp&I+)aC0&lHp><!E&K_LrFU^|e#`24g<9Ea-=Tsar7vO^|(n*(V$$1Auj+1z`0!P>gSQeXxUa-g)@b|nCRd{4@q!N0mUlYRbN4Oj2c>nZ{pVx)4uR!*RztogHMca0DI5MGWNEmTy+y=@ySP$Hb`Og7PR&&YYX=f>xVpUsxJ_Cn62)xX=nJ=d`mRz0O_rfAma7p}9u9^B5?tJOt&|5kfcFgiRVT-tDk)ZR6EHk-<+<u|jMk&ZXmjZ)Ek-ss`-iUE^*lhy&O9&*&jdhEN(WF=KWdnZInXsPsghL5H?e$!CmL7jR{(RTohl^T(;!OTtx_$y+A+jx|U@I!n?P_V?(inA8CKkl_Ef#$6gqQ&J=L7td^<^nS()Y-J5*iKGB%>TBsUV!K3u9O|maZ1XUzQkS<in!@(Bz{##euL!M8$Ej9veT8<A@k-;c4Q5O}uQ8Z)w3*IqH6;l{s11n?!~(A7Hnkq&i30yIk3JTT)WN_TEBN)sqT%K+vP(3>tz`r3ENl>V;vUV}7zy3r5l-Su62Oxp{4nUW{nky2cwIHjrv2t`eK5G%#`_<1+T3<K7rH0n7j%bV-^gU4+Jp7`2ncaV=XOj<mvkKxfLT$0Vpg{DNO0EwmUj?YNLe^nAr9A~#?Nk6?rEZuuT7pE4v2$$A?m>ndkZH_X7sL9H-E!&U*j!Ui<Sgex%*2x%Q2o3(q|?dT0hfQAf*B=B5PnIo8JMC_|-9ZMpJCoGUZjlbMrmdiv<ooBX9OP!_rjpjCqVqQehYQ+X1d85S>5ckVweg)XxKAFI;9#hLaOMDDzgh0Ekjw55p;hDT$3RQ#<o0M|UBnt{NT_>ij`+C2|^eqdfcONWa=@%93J8nBJ!J&q{Z_@IUI&_^%Jco>1K&d#U8gekmN-_a=>(AAz-WZ$2osqhNmJ4<!qA|R3_yUNo$Izb{YBjhW)UXT;M3K0_1i&l)w{N1d<TGSLv>f#VCJ#6+sO>|x!Ku9~byDL#KJ3;#1JO4{V3uo9T2&Sf1YiS${Gm(`68GgVrWrcT%j*tEAGA3ppY_H&J5rNj1R@<fMeBTxM5VJda22VO-YT~5nYun_N2Vm)oxYzJt5S!4R2Ma0$$&B}XAw<<T*R$`CaZFv`-w^d4+WAElfhes03l^Uk0Abbjka8Ks&%dYUiJezsTdsbhg7fa4;9!l8$yXr*=<2yypG~}rEqXl^snkEpTC@P!3PV&jK3olP$tKWs||*+BO+{|Jvc(R&*I6}&rTo|io8e+qLzEhliAc;ea%-6g3kB6<<vYK!wom*Q1DMVFRKy?4zh4upH{r4Y&7Q{iB<WleNT!23Q_^d!>FiPDf}WMRL~F=r@pX-B<gE=St`f7Ey}BhRD2+9W1azPS=QF3Yf~YVthNg#WG(sjFl;cpWh2Jl$Epxizy2swde<>Ry5InNWKNM#fcu_=Su+~LK_Y<y=B#G7Zn6}w*`=-r2?^*=w9(T7HxQZHIm=un5D({a=BWYUgq$Y*2H5=GzIuvYlDJA!(TNPqn}VLY3SXAn9R<5J+oT{m8Tdr`rPEb>*^eJhv9eutl3bE%IwB17VZX*J!5*Kr5rrVm)JLebuU*@#3X)hYru+AwhUTsO_Cz}r+wg?~?{ng`tQ6y$L@0E3Hy5Fs;P6mh0?}rv6IU(|31hN{dc3lm7;4f?=<U;jq(g$8@qc7{gkF%3gA^{9!5#CA;pb<TjYB2sbpb;vr|J=k6(H3FnS}9aG3~0_7Z4hQM$c4(m|ctvEB3Zm%mR7Wvg@Ra1)N9gX7LGFP`Fce2AsV|+vyfq(C$HjH!+_~{8;u;lQgkRvpE|R8a|V0fXy&_XK}z~T(_}4wYV3H5X%-RP7{qaI8}?b+{ErO>-44EuQ-fS9bM%}#^2qy=0i7u)yd>B5(-Gqv0BEohY{Ynl+0Tnrk@SJGyxUVP>(O;prNKAybVrBO3upZ%>d|gFcY*Ftb&(<^8ChT#NmuCM0=YFXv`_##=eTVk`1I^^QUv}%jqu0fW`ac7ZhfKPFZL^eq65e!&F1Fwkorkq&p4gh}4`KtuaALT{!9FEhY52nKauOk<*q%jX1D9Y=l50r@U4KtVcocc$?Y|4idp{r_yM~m$dO~u1*;viQ2Rl^{~5f0e-q8QoYvvStm@9gb5hg6*WFNZ$NvY$<9dsdr>iQcjvl<M-S*EoMGL5d3AI+TLnQ#yIM&)UweXG{n2yJbWh+w$IB<`i=JV}UiS^$mGVS?xFnqMjF-$n<c%cWoy}iQqZo$++2O?X{Uf0N_X7_TIltM=nE5!4h6u*hW7PBp1y~zAgy3k@@2{J&k$VKm?^XkS0%O$a$q?<KYGA~18BpxJs}y6X$6Wa#@<65vC;Q-<VmNBc{}w8;4B8F3zF~%%swB;1n%=T&tzbboF(he|fHF4vdY#h)D}$b!4pu2>VIui^IeztV{OKr{8cefnCgqp+#EUYm(SQ~#H?7icker*Y&_p|)b*vNeS<F6o$cj-1k>e|5-O2S;#LFlG<FsNe|9dyYM97v#YC2~8(jrD;o)^3|YyaH=vb*xADqc{t*<ThY{|$w5^)@J_#Ccv^ydVHl^B1o@#2_()R3k2B_AD|GeiU>y0Z1RTsv*=`@BtJ2+TNnc8f{h(Xm(ly=4!^M)lV6`bM+;oDv=wy9y-f@WrmqxH;R+pO{hNZp}-Ffvj1Bcz|SYl!Ba<Ga@0M>DB4QO3y2c)YiRs#HzEoPOzaNr8L;yb$Y`Z@{m+XnEvb@{V+sSGEuefIM|HYr!tdS)3729bvSL&I6mF0QpF{W|qHw6f9P)kEOVjX!{K`)d4mMNtK3#DyNO$|5*hyBwGX26I04F)Hv59rhQgv`3X~0y{xqk||*F>ijV=r8RhGLVLIk)PJLdVhAAXrUD+|_bQKSpaY<&cIJL1=Lx<Q+M)8EVwxJ~J^&1_K2GFt8gea$$SZ7_beT;FDD$T&pm{p~){xB7cVNA)b6B-@fjL5S?Dq7Q$6kgq7amY)w`R-@v?LkjJa<Tn<l{U89inKh^Xn8@Pkh^ntgAf<gE7^#R$`#BjY(vKkj?oo3OMH$*Ctt=OaD*8>9RIr2Mw7j~6!z-10(*-kByv!eJg*c}pUgYTIhLi{7;Fan}QGP=YzE;z`nb%rv{xymp`cwxZ?f(17As_HHBiRF^#sFiU_dV9@#$lE}ppgNx#(#52AjD>2^uJ1%R^gV8b&c(wICe2RT*bWE1<RXrO7KbXHeJ3KVGghb)he@Q=s?&LqvH7LA7!r)u7Q<}*RzWpe(&7U4DEu~R`j)-c?VX{eBB~*X^et|NeN^O<EkFfds;Q59dUeZR&T?ZlqYfSlxmx;0B3}vHNbaRfr7;$iX348*GuRc5;J~&gVq3nz`w#l0%51~^oIM_olQoyM0OCHWm?TriBBBlB>q0nI-xKh`xeT4(qD(N;A<Gp{0NjEm%4+A%PHK2WJy;yFQzsxKJOD7j@5EiRa=ADHzCu)8fRF_S8Gxo!)aDbwk`=J)*S4{8;`|G&{s8Jh$O|a|Yl<5Mj3AIkw6N5{z|al3Yeu<`?1$Z!gPxiwlSqucEFj(g|L8xItpK(Fu>jTUjZ~9o3^GO?foM&HoI0v_U+IFvp6BgRfMLDjQYshKRXpZ7-g-varz}&;a<s2J9uSr}<8IfC|I1oIKWu`Z=5_#37ez5nNZ8i2@2FMc^nuT<Dh{yhuNIj4G7bZbD(uK+NAAca#*;zH+%QT=$!byedl7;uCVIN$9-ot#n~=r$ph#VE<n4Cd=S#TL`aB6qJ|i$6NJ=maby0cSFv{2NB6fzoGQ=<p_gb(kM#MHxOhSgZJ<nTR{Nf+m?O<xmZ}C?ebW%s(u{evAkw|1Vk%&80;}~-7ogLuV*QItD6vcZ{%uWnH$C8E5`?chyc90q%)ZxK`<iHSBz5Fd%mON)Em%SJ$?!sVP4X2nU%WcI;=s}Iq-rr<Mm(<B9Ef^1#Rt(KikJMsepe_{k5vYq|D2ig<qQ_P3T2-a$p29_&+v(FR?1h?3=Rydh)xy;lI19Oz+;9)B3W<cHag;4pTgj^NjGtK+FH`XAXc$e;Ypn6Hp#a!3JYX;85(0rt6ZN=EWY^^(J3WLs!4SHg$QSLzykMGQGqjUN<7vbcJDM=<*9u80pVSz0=y5dWX!~^@dizb<ZzpELX&FA_YewwL+US(AtKbstaIlAa-I<eNBVu%g=-hfgU~XK|n}%1g9?cspX2GfKLgOg!HOAJkJF=sydT40lG*V?gWeT^<E!;9qcpH|;R}f%N5y60g2-zaW5(Jg(l;Gh<Xx`I*P$rfIK9-O)UoWq<uqYb-r&lA9N+*j$fMa(Vg<`Q-mZPo`pmLt#OfR8lM()<;&SjUry#EpW!JszPCz2w@96s|&1X%NaR^?chRXJMmnef={nF+sX*KT(wsGYCO*F3MA_*~tmH?AAVsXot9!mTdU@;!|;vJtn;LhtqV+PIw4(T15m8tEYahvX!y!Br*)i*2aXSjuSu0HZ(vARZ8i#PM)6Ceh?2bstng#}3L*M2SSEQJEMSWN3;69AL&6L%?7F2%7+N;n+pu1$vU-elwO);)UVWM~M2yU5ZH+<@2Fg*n$qHWR?uP%kpj2!Gc)K!I0cKiI-a0&)_|6vC-VS`eCCth+$N{O0IigD}4VkZg3!DY6Oo6%}5gU{mmI=4rR?>eNn|sLsiQYeOSu7x-A{hD3`x<W0t@4t#urM<QHh}*9<(y?qbN4h_kPcNobOXe<JpntXGs{;Vz*^wa?`J>VgNnCa^!{5sEiCQ@<|eF39Lne`Wm&|ASgUY4X&9g2fy!drxl8l8i02W$p$mb6xM*2(==Kk{xj5Y-iZ0(W2Oa8`+dCus<Iq(u+jGBGNk!9y1onutDk%3XuT_w)~8}paD{(0(Yf!%7N3QU6{;!9Pin3y;6R}aSSpjodiGw?1&YpLqNTg3|vEjWl_57`qWtC)7sG4R2Mzor9%@a(nY|E4lP#&05IgH_kaHO{a-37Po4&I6*xeB+Wo>TL`RV@S&Kjww>9t%;;i<I*vSS*BDd78wI;VAEIk0UNj=i{HDD*&Z@)8pTM$YIduK{za*ev4N67awoA((*OT1@nxhSdM>qYe3nn=9j=q7SmvH`kh5FL@dzp+G&8L4t|Tv@@>MyTzj{fhb!nKt*>!v_M8WRw>?Ud*LO&Q}zhWh(6)M<pDZ2vSP8))>W+nMDBC9OTcAx->l!#az5FAx)oJ5D4Qagso0B<<!98uOs{<q<3S0@at;^_3#<D$KyeL2;`Ck?~C)io4{77D_i_Mj7+$vV5v#1Wx=KjJI#CL6Sh_2YkxDOe&{!nAx`AD5tuLaQ15CBX8pE6#r=+LgtIz5PeF11R@4;*DT{Kd2+fDn_^SKpoU_Zs`&>?#My-Uk2L)Xg1MQJ-P}NC)M_1F{t;*SYEo0tC*A5s5<s5j+cIsVZPq=7mBne2ffNTO^xNg56Or(Z)i~r(5=6}g@d5+7hMGZn>B=c3eMDXARd+(dj<_0v!UxltIR|1owoOx`EU3<zwg0Z|RL1MfIk?7K8A_;|;q3z3z+%9V_rI^Hcp#Y2J53ZAKSdv~S2;h16{b~+2f^`;Y&wkpD7g<C2Y&mXDd`U}v7=9P;`ajBUdai(l+bt=Ll4u+X){Sqd&fNpF5-+zXAIX(b3CrQ5U7iF+O5n7@Z!^<gQA^3(PP<Qn78&wO!sly_-&pY^yV?_V_`s<3Kxtd7U4~-4Bt8#|oX=`yVNoaz+rhdkx#S567~6Dz+!<xsz4<Q6D2Qcu_^j(2qc|{rrG`|8xc9NFxyTu@{QH{nsQj1*gnQ1sPbgF_M;=ME0S2(MkQFs6Ed(3ojp^fM{e(hX%cK_d9FL2kvL6*eDpW2{OwDgA3IbB9|H4dF?^U(SDkXo8_W71dIw5eLt{V<s&?7SBjjtYF8!=s_T3{$!Ys~yr<McN_@%=2aSFo|ZH1=4i_kxQ}0e0+%tr;#+cM!E<`k{hcVq3j)>sn`g-l+{`!~S|CB)*kHL_S^s`fi~|Cy0Wxh<ONq`bxf}Da?S%-kp!wcgb4KW)w-?UELC`wfe8Iigs@c_TG<0(Gdh`p9KG{h^R&+x;>1zHpA~Vs3<B2ENLdC4ug|1ru}}3E(0Gk`Zj8O<P{z%i<(Nl-_XGKK)T$QaixG#c@h(oR#rS(TlV8+u-ji{C|EThl%i{<=lSZh!A^6H%r!xycBpp4(zMmb`%x(p)JK8C*(KSnb*K0IS6soQkl~@dmEtMXa7kwg`S)0l<d^f7#h-<jrkG4zFNEvKCBSA7SPxiG>|PvX+++kS+I$Gpuofm~1V9d4)-8_#&(V#KhDuNY?L)eiJ?!zUZWjY6Y7_=I9E)srwH~K0hZal$LVj@Er~(6IJEnACfR;Z~JmhHY-j2gCaYV;N{3o{sF6Q6d5^l{Nc}8ar8PCBD2i*=lV+OgUj`Mzm0*Pqen5s}QZAkH6QHUzSEGWp*ZB&a&NORjfxI!1WrihmY)NH6_jKs4Q884^60=(DQXu&j^k+%e0PqH-&h`xH>X5DZ(RX~7j=9Ccuw6)%5yv&K#aS34wFCq9ZUW3~?4*jfrg#kEDC8(+Zf@u(k`}6WlNK^s_ODmbFr}r`TS$i05CjpHF5Kuh~x)L}=lx_B)QEEib$X&t`SIMkeWRtIFo4EF0_Kgh$G{M?xcQI&p+8nmCd-T*<66v9CpbAotj|^%riR`W={dWwuBm|R!&2+oP3lDaBT1RW;)qci1ht-NPx7WZ6{?cYdV9)i@524q!UJA-OBcb3D46cP8*w$gKF;F|$YH)X)oyL+n9h<Br<s|l_^9fm}5BiQqn+3slRJO(hJAEBVxW+@6`Y|RO5J-d5oo&kN*WV_pQjg}#BC4y21cz>#t?9WBjXgo@ERgF1ZH-@S(kMoeC0L8^hX_-F_v|)tO+U7vc~01ua9h(N!94C$d1R>Absm{l^7LbmAO{y_L4gP&Ee=K3HE0(#md3?^&|rAECC`OsoE@|Yg6z#JgK!Bryyf(uZuHlOXRV=!VYJ@F^Re2s;FUl7D8SCs+~!!U1|Zy<-Nr_&s{j;AU>BE0@W`A)NiYY=Tw51D7iUqlx5BG2&c%iu7*|!q@@ktQ7eCKnfCT7Tav~olr{IiLEc8}61|rabakdFMjTGeLpD~>Bi(Pj9%_l&j%5Qs__|mH4pZL@dx3vrZ#|_i}s)*Lz1-lw9R*Ouw0<vAud~yyZWZrK_A;gTWUGK~CG?zy2vvJ#$j7(ay5exJoJppUQ^(r{p!ahpC%S38d4G~}zn%iU!Q9T5;!WZJe>9QNUb5n=Sm$;4ofM3dK0{I9~dKaiQB~D-=1#k$+$fwOK%jCO3re7a^HlcV@5+XVVCLG08yqC8zK)J+`_ICTEu^hJQo}51sPE(J7zWu(<%!l{0qn##iad1ZUY@k8p^7h0n>sUkYe&aI5h&4pDYhtAjjx5Q*6$OljC}M@L*I~FmK7C)<x|vbt4xcnWcZv&D!&nDT^#cK4!UF*5xb(OjQqpX6DT3DjY9T#$49Z@Sin>9bz4ys`A3<WR2~u9C0+D^HSy57dBVLs;jF%;Eoh5AAb--Eo{!0pc`6iFI?rR>Y0!Ac!g1jNBh}B)%g&A@nak^}N3N-V1Rj*>CG*fY*uEoU2B^<+JfN*|T#(VZ)@DfV`J1AGoeUHOkf<LsSmUkI=c`I`C5+C&;*cZv(rBJtv-{(>sv+Uu^RD3x(>CWDpvP}+^ZsFf5&wEH)I*IV&0XV6VDHttfeI;ow8RNNm&<u-&`6p$hjEIE(Eay^+7}~;TEocQxX9GwHpSVNqky!?A3H$@3u5uEde=RXvJ1h;?o(cXlo$x~IGy011&p?b?X1+<QhY>;g0=jU9mDetLZ)P~Zlkl{aHMk5K78z4=@cU7Gei1&ovKwK*8YPNae&toY$}qY*i*63dJh!j?{P%@BT`KFB16!`@<6?i__o;5+k<1UxesM4aXDnG9N{^qML9#dY>4uE=&ISKjrAlqK3|{oGAxtl|Ez?09Gw{A5!|{N(g&cC#t*^Yq-A_9j%qMdO+{N6>0Wa3$F29fx$jzFuIbf~@It`|EtlQUK_Gei=Z>mR=&hJD@##NU4sn6-ELj*#YWvG@ZLE{isamCO~@%5%~lW0=+Gm}LdJyuO1wKeTEzk}qnGJ@b}>v9aVYKl4}=2_WHZ4oiLeXl)ht^<eBvL=n)U9Gl7Qd@`<%etK0ui5Yeq+P)$8@)GV;de{)*~H7s3`uy~*NnS~V9BBA-QH5P)A096Yy#oUzLij3HQN{XfOFGPHJtl;wJ@<4MSOqIQ^W|QtZ^fz!xsiR;P&Y`yOnzKO_91QJSUlYZ45R3vDN7So$6%qyZsQ+oa$v@3O!vCThv#?@roTg`Ds)CRI;EpM+X}A%gPWSkxCV9huv^X%1ZGA)qzBz+1y95eK*n~7sYN&Oc-BJMK~;^d0;4)b{|&j+smOy&)TYz>mDXfwPpp*EEc#EbtL18VX=>q@G+0$7hu#R^(F<zR@=Cb_-QoTkLR3gKaHM^Aq27To?)e~?_j#n{aDb!e46&`Q2cNbTUGJ{ZB!TH?*BWHlD&}C8v`S9LV6rBmr)t1OS<=>rfQ?(>g&_;*sp&3wEWaN6B}BcOTlb>7x4EYM@_b+@8>6fj;1dAE#GJK%ZgqF2ENd64GHj=gLwJ`2jkHlX1TmkUbkwES;?+Uey0HpQ*IT?bp__;{Linsjz36nwa!sdHrP}WNxXC610tVIGZQ-ZjaVZ~IgomV0RY*Zye8a4d>Qd*Vx+Wk3xbc2uykS+MIdNN?jWhN5LpkBn>pmWdz)l)>ROkXbM7KUB9OQWr&q1bVYOS2h-A{EMqWX-U{6Yk8YS!nO+O78Nl2+=Qb9F_t2QH!4DQ}hl#!4^!iO=68S4&t;yy53JSBl%mq(YYsQsymy1#1jO8PQohv9=Mtnq*x_d;4@yePV|7iqKEF*|+G+MXH$`bF_v@ISUGnk=(le+fumUlaHxAp+m0*2E|zLH#(uF?ot{+L${yKG26@aC}4sN!)5TJiBgHt+<7P{FS$B;_k`7e+I5R<{PGYS%R1JSflRGVJ$ABI;xo;C@%x?9;qRBcO7|jQ5DSq6Ldv%)|KoQH|~z=bKE8G?{ot6(te6W1ir+&5#naCKn-i^@0Rr@+s!|XreVDYZjXZD+nd2WTF+JiV*`or#li%}z6(5!AL$<|dG;8Ole0z-88?1JTQ!q>3}s`d_byl%2@nj%ha0z{QdO!0%th4GneoS+u-wjkE^zfk?F6~R#RZTFhDcK2Dx(O<3kX+X%YoKj=E3$Zr|aStxJwgShs@=2z3eF4Px*JX8B{pTs+VLsbyt!#Myz015cp@4#5PC34Z;+akUpOtd1LT1opGR5s~-S?%#>X%1dBn=Y(^M%J&_@8L4@P(Ru1Eiz!tYIONHIpUHaWUi_6EUvuCq#F|!TG+zA-(QPO_fa#uz!A~emsA$4r%1s8gTD>xj2jbZIWX=si#^Nm0ghtTYqbsRp|Wx|AKxT>gv6{leW?M^k{W71ZVGkCf;y{c^(3=z4z)7&qan2tVdIg*a9L^zF(?oESYxQ>!-)NOigsRa|v$($QUykHF%cUA}fUqGcGSL_qlb}4Z$aXStdR9P(oqzmDtbQ1dOFvlnvm|GRi7WvVf702VdSM?G;T3Su9y6!PnNKqzM4}oP3FTCf|8LG0+q)s+E^~*8z4T+8RiK9L+0(x#K*bZlOoZgJCMCGkDdPCpnnxpO+WEHW-5uj?+)@Jwzt?vOuI@+;WMx;5|+&0=7a8_GoBVX3Z4(XD4qg6ReQcP2_1zL=drWQLdcNOj^n~me3W$;zc)~!3YKS(+Q*&=|<0ZCVoMwzx36QaWy8kKQVl?pGJfIU{atezQ1taQ79Vd^kxnf;LOfQ-4d;%WES{!f1~TX4C1Ob9km0oc+F<rXEl;DV5ivB#&S@O(o1!>mq2W90C13n?QApfkqtut?W4y3UFBIat=pqI?kd@mS_1I&GvBcOk<VC4w7#*=49Lo&nl7NJgk!2l%*o<#RWw6LoD6-&VL)+5DPVFqS>*4Go@8ey;GoEWu!!osq|AIFldYio1Lkr?zE<>r^WYctBA;G`d?9Tqu=I7vaGe#|#4UsF2T5dhmY3eVS1eC~9f{#947_IQZCt0_|~P*IU{|<AYZCT$XLJnnPL!k8pP|@~42M<g%sirR#>Z_;)7t?bdPtsmoDNh~rjGGf|M3Bf;1PhK_H5a6RcDW3raDs%0$;U0B*5+K5#lTGb;3(AEqYZ)YLg?swO^uC(E8FIz%JwlhIUDx=lmgO9;%1RBP;3fD*?CCBb81l&J1*ny}$pD*xEOoMM=HKuQ`DNP`Pj4;%qnKIv_(pLI(XrMPjc%SBMy@F&zk0eM2ac1#GpKQufngL7@v`&sugj@r#?oC>F!6h7pV*DbxP}uWCv1mW@zi{T9kUE|t8L=_)@|CMd^kc}ddRhEISu;k$&W2dfpJ+okqR9~gHoZ;|c~QVZ6hnqUghk;D+k880YhnXgHkQM{c-gwS!K(uRa$@v_0#^JB!(l|t_6oPbqUkIoA-@%)Z+d9?J*IBamR=|Cj90=P*StbJ09s7Kl~3h7h;TgbQ41)&UO?t7iTq`g;*dS+&V~l8nA>rf%JU(SF1RWhRTUDlIl19oRXc7;Sk_HG{#Z=Xtmffa6~wwiM?&XAmxV^MHtjdqY5eTY;JTxx8&fS%&}0~sMk-So#Kn8<&}L2f#8+njC9B(>E-r3^S0UEO<k)onbGqm}gM}Pyf?FZMrfa#F%$01w6>^%b<Y~OT`OKyyM{IfeX{42TU?&PVDD0h|Q-w}45c*MzvV(Sj^lTbG<p9lEpJyi!8%%NsrxX}lH@C(&nM!^_xj6_TdK*K}Ww$Dqb;v6`8)xxx=9flzpe^)1oaCeUB^he~jYt^^o-C68+y&p*={F|dgn+rSJgUsfsAKL6_kIl~1?Kh&SAH;X?WmSYfol55Uy4qDzZ-XfONz@NDoJr`58aEk$KzW2j3$f5@kLFkg3P)Z^4?XT&QmxArnJt>^$tmeQadGNs#_*TrlBP*0AucYf!RylH<W|$?@aWXV0vu7;8+w*f>D(Jd4P}R(oX(4HDSAn37(B&WAX@Sih6-~5*D$o4WTn<fo<kfDi_%ZM7=%sBrVCA3Q^gOC<&cQjacB`yp@={P=U(0%@nCcK>muY->k7R+90nYief%ntX%$l>v7q@Qu5vBXOEiOUF9@_$~@FkD7*f_yMVU#^jBMD<_2o_#z^MDaSNqa>BgJ^gBCWD)8<>p8{hTR6YgTUz@L<lUOjG6K1-ntvv)>9N{5I)Zx+5Y#tE?{gXu>{wCcsa?-u&?E%XO)9o1F=6^F#r_$2npLx>kQO5yVKgX6F)WPzZmsDlk;h%tAVzQR^+as^N^=1}{;KuPe*_`(=&VWQ9>D&P1l#TqFivRU5^=saX0#+?k!Po7i1{A@QzTIm&0gGAZ(Rs3C!=7*pOZet`FtY6-E<$}A!$ygL2LR9Ji8*Ru(Boq;vXNT+buwWAu5<zr60T?&(N3abGyCuQ0B41D#Ak~|9L3{*_aB*8GJyA&5{eD}WJs(d8q-Oh3_@Q#yoW5lV4>F%z|8@#^j_@d;d;+RCKW}OuiRzNVd71r<QTEL@D@ivw$|LhWIh@f+0k`3dG|R9Z23ekw70z3=+`2V+aI)dJz4j#U){40BJ1aEuaFa-y>#fZ8=A79yZN3<j?Pw^2jR{DXd!GtYUm0eh?IB5t#q~D~Y!W~~!@#NYi=63kMq9rIR9=V0^ZCeI!MqY?6hgR%-6py<f8jeO7{F^4-|Gg2(es<B;*^5o<n)pp)jZx{j7VqnE6fRJF*1%vqbdNm<w#=(&V*N9BpgCnenIr6l=y*Nu@J!0Zv4bJHny7TOKftjrkRKhVDwsbn)%Vs3iv1h2|VBhz>LYMOJ=!NUHvDOSWqp~IOfdVAJ&sB%oAB1S|jIQc!gJ>lviG-NvL$0**;{Ko8@XXe!?)*Vq5_@`P#q@;ZZrPT0QFoTM%d7mRG&JjdVm?w^pWN9fg-X8j4;Xp<oG8j$buwYjzW)5)8!_fQIeN0S!T>YzngRO5Lxd0FF$N_(~vN#}&Lb^M*x{<o#p|0QQ)}oG29C{mKK^RCBa07gWfwqGKiCK>6!eTp18A5owHn+%34kAZ-&#YS)z3WyP4vvZ?-4>riw$wO-&?YD+6}`Qv7?=*_C0D}?Nnq$G!%WlP=XrjIkK&wR$QDNwflazK}rd_75o7jBlJo19_96~X$4`D~EBHoWeY8A_-1=d2t`3jlRhnqq!i`9zNjbV5~1r~jyeZ*mp}0a+LWQ#GFH;1&rF<2GT!vjQaU1HsXd_lXppH35JE5EAMmEe)94GDf2_0x&=Xt-NHx218#2f<_;o<YOp{p0aR1vrag)Lh$AhprQt#IC+w&S-drA&1^V0Lr?`*V;AFIzL!U~N^58H4WFkp6jOVPo&_v5wgIU?`3}I$Y&z^WYT(3gy(y8?1K-KrLKk45eT$bIM)OGO*tg=#o1$%C5<AQ=o76P8gX}GE@IQb4eR6Ylwy|~H0wmHg=DUnDz-<JMZyZY@QT&DF%nCYZMuWx7Lg6@ZO7(BU0YMF(uCw(X;M#G+16D#s7W?)iT)RivU!8%A0}6Z?0R1&ZXa!1X2=#N9CONpYbQq9~Ycvh(it(ulB4&)@QeTuWIFj8W6?LEpT94Jri>qvw(4?CdSObDV>+feqI`C^i@}|Ss8FNoJ$?Tg^7K%!f=8l|(CT)l%f~Y(NoneZswrm%PV*mlKM~_Q)IzZZOmfh$vAb05APs|#I4(nHNi<9m~Ei<7+&j3J|k#3_~)I&Sn-uf~q-*zyX2H*l0BtRQ6E<7aEij5lyaH$55`S5s*9F`+$*|D;e4TNzP6RBP$0D^gXKc7-oaKFmwz0HNCOC}}l=4OwSJYJhzQIQy+nYcy>)mQW0UPCE!QtF@CkA2yYNj)iUqC<+>3-4xm|Bq8|tc<vRD|RZ^2@}&txLBc587p=k=9+HjueY9?N<kyaJL4susIRh&l&@mV=}a^ZZe#J8#NbUoNVEJ{Q*TIPm*h`Kk9#Jk|6l;BkK3K1gwHh0e1;dHqM$!<hRgi>1sj{=0}ImqOFKzYx7<1d6}y0h*3VvwQD^{++Ot*$IlKs9=CX49UqCE@bN*Tlp2{~){tD)Z_E+LIc|qp`Ey4RwUN%N5pA%56S;3)otsyeF27iIa7~WCAai)$w(QoR?{Cp0>`tjwt<;sc2U59X7cDKM-Hlx-<7Hl&!R87d}rz@O(u>8Aa1C*Kj%!NTn+X#(K&IJ%3^C%=0^A3<1j6t>!WfxKOJ@44|Ub-U8ZQ8jtPq`3O0odC}P0cv%QIf!PFwtF$^1{Zl$Zn$t_J<lEZNeoYfj4$kfx$0To;`7Dz6=ZZaAgRZzE6^ACQWtcZv}H|m9gojR_YvE+Dl~2C^jEMSJ~-#OMe@H9c6nm6luP_%Xt$>yjtM4+Eg)8){;Y*oeT~9I(ppdVW$|W7Kvziag4U#<*E`OtI(PyZhiFoM@<lxtUxSetMAQK<3u3rh=OU7FC0~`Kw<$=DOd*jC1)$ELPdFMrxa@;srx#rLtugi4PFYyZyOjA&Jt($1;R0`N);INB-{B*zXQw*)D9Sa1J#O^bM>5w7R-ndp;so6a&MjiZ7}iAKbhRfHhC&`^#C;y01!G?6NhLqA{tddMKcCL_G5QgApH@*QOzclGLS5?iVvewjXZDP<6vGq2AzmmI$7R#p%7zm*4axHfC-uEKZPzTq6rcGc{eTV1{6?4a0i42#fJo%%xZAV3|2Ti*bDc+q0{I|>1;v+8%=P=Ael1PzOoA_=F;UzOY5d}rrZmkkvb;lUM+CouhqIS(16BqI<F-a7jSNyUcM5pvKc*>TGjIr&3F1`<r^9Sk;)1E`JDnBbOQ<<^)g1_OsJ*}@FJw(HaJ^gdV?)h^a*Zo*ajSGW@h6muQN1ks+q_bbFO#=-x#xh--wiP{d3v9Q%V_$n<OH%C)&UmV|Zq82-^ZL15X1QmCKtfbjCc!rk|-NZxkh(Ar4xGXl_Cp#{`3d1q}_2g_$<`rh$1AT@Zf!8~1r*E?Z+$Z^s|p?{W3@OJ2{G=cyaz9B@T1w(}0AAZ+vVWt+NXlgzP`jS112lyjFPT4R9m;S(`Gvx9~-gC!O_96wW(Q0Q^PR)?_3j_u&e=VUjR%-e5Ywg~^V*NwN``zE7nUw#jrL7rW<<|3BCKo_K{As0DL)a-a2bS}F4ca{%2)OCkZ#@)y&Uqa{XaRR$bjqo*mZ&y}Kzz~AZF8_I>J_+|d_wOEL*M|R`J8w8qp~9k}(I_}@8V6F6(eA5<ZAPG0nP6IrGB7$@ad2eRV>M~sla>79GCP#dNef<Sv*3YFE`&-{wK5|<$}S%U7#|cO(9lq=P-SpLgb17qijHT6=A0icb6PMGAc%Z$u(^;p5Sb7RVzU%8DNMx9sT+yCV=B7j9Gu)o%|<y71mHk6X(<K`7-X=>VB=tH6+h~-gpyzME_R~%9`iPPT$-D=|Dy|W&*riHYxl<3TJb`-Rp;(M7wI~}&%Sf_{9*RJvxd5t<o6-}t~~yKw`|<DXQmR`7n@Ed6UVFz3jHs>=Z>B0=Qe7q8$-}#^PBtM+9NM};|=Y<HjMGXed%xEa`Q*1+bq|8k9a<!g!(L_yQkmJy=8y=*jf7f_@3PEx9&yA`&r5D)H}MU+s<9P=iqzrWn}mF&g=Uy%<l~SbtUsZkL=Oi+Zd&DkRdxLM=%@+nfLv-_kK=3{I}0J`0Va7K7Sfzl;8apx@&Lk_2(eFV}<ddGkbh+*|}WkB)f~f7a3nyuG|(|cKmIRx!wBeI)pIlLfEcE{b7XN+wUPqj;CaDbm!*%9`|ZsbITn#>w`7)I#dwi<`=!UTfgMkcJ2&`CMaa{v+U^HvSkDx{O8^5Ixd_e7|NVFD@h@y2#H713DXJFNfTirmW{H5ff3Berh?-xdj*}*WFowG$WXz-W`aVp!L<Ak8S!j77fnUUP(%Qsd@>#skAw@22V`lEkd1{01|+lTOt`RsOxb88RG{!6s<7yA=^%OSRyxclqfr5Uct|K79y~roI-AM|W#e&~K+$+K6b{Zwkc`J>!{PyTU?N;P7!MC_Hr#&)1?1w93GrY$96l^aG8!P6$^(*4TZWbNP&(d2rMnq(5n*R>@#svV7J<M68bJqKMMcCmP(&3KQskP0M5|;&tU5HRV_>(}aRa<no%Ebn?@c&@HZ>#y5mi^>D*@)H+fN-^E2Ecl)`|Pm*9$lH#OVj%F8hxza;`A7ZiOl(8c>B>MPt1s?&iX+{TdGdBW&jNg}p1^wmx6xelk|ly;b)Y)jI-1NqyAr<1Dj_j}=A=M4#|`Pa`ij(Hs53A_PV%LzbWs`9CEvx{_+loT4)|IW89V7TmYpFScfZeI%PzYA7C;bAiYL4d`a*9GADhKYHuKkL%xiP}O4LvSjv;3H;>3x%gmnZ#o>w3)?5g6KjV^!(HD9bd)RC`F?z+qR0WwyV&IIKJ2OjaW?^OmsQ`pguKxA`Ri+L59v^-M(6AbC1`R02U&u}G$yUyI@cwHbDyMgLYjeXKltxe_pLzdBMZT2-S2g0s8T}ZO5eHFy_vxxq9CdeQHVA~QKVs_+v<<?`Gcd6q8`QIdzBg;dRw=8;mRmnwvL1o(qX$Y9o0-mL&{_{i!Ha-1g)SD+69IN?loX-fkqU=yfA^n0}6lW@4%wMf`a0~gmP3gjQycpU>NzYn6#Ya-U#O+uLP&{Z`>wv)5qAP8E~gJNfZT9yS=*^@exefivA$Cm(1+1O;qnsZwvuj)8LHXs-HwbY;dFAi%%{J34&D{Qbb`QHg=<BFu<4+8!yd`xh8C0FfX`ZRuVOrWYDK>Ft&NYl(1aI1caTG^s%`3WI&8LcXCr@;wCL=qEyqv<=bJcFmIEEN}8LqLJ7%;OtJ0TRzZo%cw1#W<B6IR({OAuoZ>esqnTpUXIiv#(a@P1ylt*WUuc_(cdczQ0gFi%)yXi6d76iQET)-FhI7$Z#$M>o<v$mr<c0pE{Flzr<4WxiAAI~PclrCp*uPS~b^LZIo_p^;!LEbxaNapb6%_9&HZF9q746#--X43O!kt(A`_~VA!X;?(dQk|!-L{QZmW@&pM(fPh(aj8P7-f23v=*|#ke0*O_&o?2u8h1TbA=4Rfe3!G^p@|jEsXKPga!+d>x&)X^M8;7+AbeM?&#oa40pRFzsJk%TZaFdYo44HW4lHpjbJB@Crd*mtHVOQj^VOPZ*Ct;UsrbHcTrtC=p~_bydJiBo9}i4eLOEPU_9znKjJe%1R+BdSy-6RKoMCGU6|Zrk)7M%#wcKUQ3nV}I5S2<(ur0FgA@Hy{$>Poa$+AVE_5aqDAuh6Bv^%_!YyQ+uvkaIKEZ9l(P5JqnIu%O*o2MXX!oI<=b)8Fld;ISm{eX-XEKnBq-hWu2<CT{y)~1~5Y2Qj!1%Bz$?kRam|`2$y}L)uMHopgwhZ=w4HJ=r2m%WN3V?VB(E@a`0bUGh0uvCWfphz@fj@qYVdlhS*0gaypEynQA3`;-fe8aZI|IgCoLI$PB|%gT8aTHWY9U}v5ND}Mh**ZsVr(Si>$WkmTN}|f7PG)EAgUB*xo{Q~B2=KLAY=fX1|N>|3Y-xEg9Ho`ARu&Np@Ii<mzox7Bs0PB$S6yR0%;;ZAZkQ2qL~sS8$c4Z(XjymQfWf+XLjs=yB(D4*kecg?d%*grY&0`OMo0PDOtbnb0uMr&Sgs=m)WuBQa;9D+*i4iCJhcU<QL^SSvdwDO2Dp{E~bmUhHtkcJ_wPBsmvX7c8JWm*1n2VX=RE{B2r`wFjTcSF6&?$5bh5~n*mWGFbXy)fB~3>R5>sd3<v;o5HRY&QHgYOp^^Y{>Ck*+^y6|N(htjJf=DSKN+N*}glsYpf()Jwrehrh*?>k!D9?FhL?{-IjppLw!h(y3;}UYwP%3b2hlh`g=JG*-2Ze%XBS8QH*dW0=xEMMV(1+rI*Et(500<xr5=`*m0|dm=F_NKBIG~Ws1<(ZoU@jaACS<^9GEVW>WGWoX1PzX*!_prf2<;Q&$Hns<Aj?Mvtv`H_st*w_MvQq<Qig-8I9MiT!Sbn1l(Za4oRCI2>-}@^WxI9}y4#N5-?5pYbiW&Q^_NvUDU9i{&_WNQXwV5JN;ZlZBO#d*b40$~_F6}REs1$yR;=P^$HUopq|K(+iqxrsd}vx<d%@~W%&E5p9H44C6H7HAsq7n6Ch3Gt*h&yzp{WH^qJiOnIx3hhB3R7%e`QrFyS(dVH-G)T&KgQ)57Fgzc0?euy*FxfmRXZY<dz+Cre;b=Z07~@0?jC#ys<R$wsph=d3(IlBv}$XaoCPhCQAD~Pj4yZZV@CTY^nH~1c+@#G9tBzR=sWTfy2y9(r*)FG0Rx!Ym;FT#+>Zws)l5^D@wgu?8TLS7n>x;Ak55sZ7WH2R=NSg<*6#Jm^P2+@rz&;C}SxG7!?N+kd8DLJsuymP@R}=W9M+4qjZfw2AgSgOY`k<``0`=-L@?<^(U9T*N*xi$Z|CFv0XzL*SUvK|Ft*IV#+k0C^CQC3S93TM-IqRcle%E2d=_VI9Oe@19Z#$4Q}slJLYxp&(B^x9`#ftIy-pq5M??OWgj@0^p-)GayX1%pN3LVnO#w~Frv@gh<z09=fj>qOQ-6bQiZlu2=$*P<l0RCIowc#GAJt?n~AatQpJkqsxYT&1;yYnk0+#SG8tvAsn3i_5}oPP(xLDKhgze=q?Gwjj5%Wxt2iw7l8PB9N+t7`ZfC@nZTPnwCfDxu#H5bOxWP=!O6t(>wj@eLBs`MNDq^Ch1=30UgB{Cenv)`JrYDgySTdB#?|Q0P&5<cFq7FX&*X$)2hY{Bqk2KxGWfGSNX+$>~rKW^>bVfWVO%z2bRczfnp2?&&59hH&n-Y!kcsz}1nlwq3gwF`cY5zoFoosZMiq*7GB#so(d6x~DA{&<ywWMiffS4Tgr3{RNN^Ec?lGAEp+GILZBTbd2L^TXlnNX^bu9t2r&FYBJ+(~K3ITn3Nl17{v;!Idt7iqn89vu*ih0P>U>m_Of8|CICRqWeB{JynJ)n;m@!>Gjf2s)bq0001!PyiSpC=^M=;b1fv1zDQu2PC416iiSh<UlEpLqG;u#u)~RfD8Zu03Zke%523V14<@?p>@JIj9hLZ-;r8O0_8OUA(R>w&X5q^J#B;Ya|wdAz?&?Y@d-FrywDmDv8yR-YE_Pt0_e7B+e_2d&K>$GhIH2Vkb0=?wS5UB@sU^~xnu`>9mr@h9M^MdilDe%%sEs^6TUlnZ<;)_z;n#qx@TwX@bfR+o@8;~#S=_v2vB<RKZ?B#r4zZ*lxp`Ho(9r)gn0rAD3<&OU<}|V5Ai)?w(*L8>*#(2li#p9#&)5hLFp}}+uCl)^T)sOdBHbcf9f-EWd_A(i;5awTfV%x!~<A5W3o^e6HO6dzh-2@PYi`Bsm^<vkMr5FKlWp|>u?uh=5HnDn`?S8XRqANF|@@FU_tx_j80GdsmwF<b{Nt{9~t}Kpr$`PMkf|T0a<`Dl4JtaYAa|-JU2&_A&_krSbxfi)WLbO9;|j9<@b3l_%v7wR*Ty9dzm<Nq_xn#&E06@gBo@hA-inl^Cgc&k_Uj%v3iZxUViY>z(<(Dz~F>pZXh%LL{OarJhG0&Pw$$KvDRcz-byP+l?H9>9ZbuyJc@-kCSFuP87{{h<0~=YdGwY*L-+7r$>sqNkx;~j%7pUgkn*)sB8^Z7*0p7*DTT)x?5JZ>SyKT5Ridg+$l?0%MR!4Y5<uDXD52()x5;vk6Z9j)EN4jxp3C;NVFGVk4sTj{7;CiuPrzz`n#3p}cy-}L@L(7|5(H;1bZfMZow?Otl6qIj%&*)Ra=PDN)=of5m%vaY%?Uy*4T0g1)AyNv^1x8apfOdXRx`O3$B`By)_1Ic`Uw=L!Tz-Gv`~DQyp)bgSUjV-py&^y(0!m=i(CY?QkaA8+DFs!By2W%v0AnuX3D9LrgH`edX?cxVNDd*%$SHFhxW_kuL-!+aLrWQ`h$kP^rNqHoM$SSu7(!r{y6b|E?^xvyQ=Si<9X6%RQ7|V1aOnv$q6CA_8hqDdh?0W|5|P`-WIQ6YQrLtxZkV3^jZjr>l*$s8hQptp%Vi@g+!n6AV}!2JUty|bE_dK9N_3`01&S`wA}_20&(|dxD*)V&99J!62b=>wFR%g=4bGZM!CZkK>9QRAGeET9xmU^8564oQAot<>}!wEOgvi6Ce!Z5)kc5ZF(bwf^f|y!z%BcI{K{~!*5Mf!;&&#3q?K8IAm+K>{`@2fH}nf5;hqSvH8M!D6Z>s%dcVVs>}ZRNX+`Ky;U0b}++6FL)kGo0Hi%nphui_PGs$49Bwf;OJgmdz|2jXHxa}tqcec)w@A@V3M#NmK5s4@!s>&NBIR+a!K#xyB*{4)ondUrcc|VP1`qWEioT~#%aM<)!)Tu`3PMLe)7qv1z8Zh9Nb40nEBi>H><Rc&MOo&LNrj=kJE~XMBG0C~K08HCHoNj+w2m|Xg5SV<yXpI!!G!%2hxb)*Y?&WzpYPO!)=uPzfw`WMcV?p?&r9(etyQlMd;*;*zaLMyQOgTX#Bb*;HTYco#>C-$EO7~GZ(HYcr^r(C322iFpK8(Uyo#l}&1g;zxp9@dS!XU?Jtl>D9*_N@jU5#nxft|ot#6A<vpdJV^39mL7UWr!{;#*3*-7*@QsjE1^PS#B={k9x$-8<tz#e505G%m&yXAr%~08s5(m|Pc;lehy?+@Z*yok29=-!9H{erS1-!bNC_EW!l!pk<5x^`U#ie!lgxl)V2$rC!W?t#R)kaTPtOxZ-8yP3&VJK@L#PnWosjx7#YI@Y*D|SZdg)<==I}>?!QwPNNXJZ?&#=;A%}D78B0L^8Ssu7W12aJ_LZvN7p9Ak|=!2Q>YrO((F>lP^U{ELD+wKIhmCBGu022YOlRa+cTLM#tw^`<&7z4It_ALVN~%q_#!bTDd`D2w<b#{2Ga@vy?Sml5q&123r_QqnLswd5d&~*@UN(tosWsSiHv_^vt~x$nP8x=ARPzH4_ieptmY%?GY1)x3QALq*${eUhZfHv@xjcN0)|d4YyRUoX5q6W|569^<3c+jmhXkFKGvBtYJJ4sCep!7K_do|nY`<xx0J6pl+(_mZ<is{plPhpj<WYV@&!4uKKKRmap0&s5{!`aIU6GZxgb}aF1D|7W{y#n5>>S7H^$qKt#S0t86IeL&LE8&n^0*rk5XDIgOC50TJgHjlO6=k%%(uu>~jyp=FS!pXiY{V*McjtCtSe>U<DLyeVgBHu&hHp$}>zAbEPD&p0(js!O~$@aJYN^E4a$WSH}!qLq_p-?4-h#%Go)RnoZ~NeRTSP>(v`&q*}fIV_u(0qwZJ<5ukbYH!69XRN$y=9J^Yha?{jRIEu$TXE?AxXZ$RyIO+hb<@rlIy!v(q-P4QeeOU8GWfJBYK{W+vbml0hZ;m=mj^}`;5yE<cSJ-kd(PoR*N9PMdK<^Nsm$Q5Si#dyHPP7B5uHPuHfcB~D6{iY4Pz)nR0EWytagcaj9-Opnxw-H3n%}0)OsP+R8?92~IY4Hd6#(iJgL|r7n$X>oHb`{C@6ib?Q?1b%z!95D_w&e0+2Ng7uher=?g<Z$E{~<QeM<y86lZ=LNf5C~YG5S^*>+J=fh;nGPL0jUhs!3Jtqv3T9w!cd0v*w;I45vCiYq|#iy{vpP8YlgF1kR5tWVX5TN|p!i^q;*!r)zz|CJDojM56y*2_WPa#LFFS0KOQH`X=H>d4upYXs1OVCt;5&XrV8Ll#P9B+&Y0<Oc0eHZ%+~Z<GY<EZS2X&A}dnUCiR53BX;iI=Qkogl&SXr2r)lf6UK7d6$F!GeBE$ZQ!D!{hD{1JP1Sxa=H$W#kiZqvzmy<)b|tPmOrjL!or9T1Wou^$0mh3v#QC6$8Lbkd=d4GJ4GIO9)l>o8&TL_I5pYX<2fUD0PE=E4bY2Dsk|O6lwL1xj1uOpyaz7xLrjW3DBVf0PJ?4E>IVU~j?D$hMgcpP&yt@*Duku`eiNnJ6`1_|0gAbbhv3&1`k6^poXYP!4>LFjxQcr)0g3&6(IS%4oyZ`;)K(^>e&ogM%hs$q>X|q%oDh=RTe6y+TlxkfZ_wpJ{Mjm$o9Y{Vad_vZ+ISl6m|t;8EhY9!pP@&AFkvD7RfZSn9*sWr)l!Bf<d$EvE!EfY@worc3_Ggey?hd*T^yM{QG-$C?5|S2px$ailAN-ig(@nGF>-}u>QX_RH3z$+LMLzUL_CjS7I1<10A<cvVArt>icJEt)AWrk{H$*i%w)N!;uG1cr%NN%bJN65IcA8=BU<$(-P9)`SJ|^avSi~jhd1*{@c5|z`q<7hjcEb!SLx2G&^>@pnUhZ+J6`zYO_#Rhxmx(wF{edwJILS;dsdAm-C#M%;^tdIdHG|=qm5BF0Gex%Nu)Tj3SnLq&OGmm6p^Sj-*Pe-1mAQ$N#rvG1;KeVP?yOrJC6bk9R}DMF-J$r&RE-jAzP(jCJ(qF!y<WLD+&mR3z6M=zzuK`Lv5EwS0Z!reh6X92%3PpSG7&8G0X&M78b|Z$qg81eu~f&I0=36jUWVIz}<lmnz(cr7y}_?Bu?3qsc?|8elFO<A69<&pxy|1C#Y~&<58P_Tov#YyjG)eq&`X_JL(-ins0T^OeyCVuh*9qyvGL_SHV-HEAH(x%aY+wZ;CfBlw<BZud={SVLzt)sOvq%db!Qn7Eb_tqUJGQpI99l(}GN97age-M7G#X&CGg#lOZV9kcMy-#9Fp7XgzSyuw^Y~v}Bzz%>-ZD67}$)F3HPN?cljjTM8!<5rb79?6iWWhVpR^(QWvGQxQ-~>+Q>dBSGv70+{@HRFNlHxrJ--A9%3~U>}9$wN09y;60xnqaivUu;de#P%^p6a_ez0ZtCHSlpV>buu;A9FLG6`Nb%uMQ?i1X_ll`WLV0|x{?8v84_EzPtCv~U&4#T>ucq+%b_|+^wbr)mQ}AsB3dr-W?-S+(5G)LQYNF2GCAyY9k=$j9(Y_<9Gg*LpbA^PIR&e&*-OH?8t!z1nJ0OVTRT$%rS`P(UKRS*XF&qBuS?B;yO`(+NV5{y4*)#`0Lx&<r>_{n*jwsDc#R`f;4%WU-#i2RO=nP$zDtcv*l(NhsF=ZQN*fJ(FL;)`zbpFN+#GQx&xx9EO0-xnnd7_UuQi0K$?ygPPPs13fk&d>r&hG(ibJS!@zte}1+FCgA^(28{kVBj+z1xJ5PYPD8wl*l7>Af`XIQaP%1g>RHjTA5{?dE5v8GGzD=>YZ$gM9fZm|DlU_fDFNJ9OJ5hI!#Ow%US5+Dcrou@NrgMIofuQH4prJ1JhXnqyN)NLzIHU?a+oIMh^sK6JHR&bG?vP7|c%T-zR9WPmiVdX-B)3C3zlAwsN4@;gmp5u>5xR59W3LwY11&&hhV=y+@z{Qsjtr{9zgC3sflEuok{Dc^eRF(2%xF<+tzIr|o+R}e{#u-4ACmQHgHmhA$F4y0>!QFsDZ#uE)_(ZC~LoGRXA66ZQbk!BAFgyf6m26l+VlUG{fuPJ7!sVtEX>xVe2`2qpDC*OPF68UOKO=F5ANI);_z@qNe3@Ot*F|yE#RKfqvfV+h;y;UYq2U<Q;^Sf|Z+-x3SKf4vMmB-g~ASI$<ZZO}96T)&WL1H_8<pTOUL7UN+CAhQhTB|RAem)qnG<KtF<M)ssyoET=VZvO1;PocRlgRH?2hKK7dd}HQMI)JAYzLuSzsukZ&qC{HVN3qP?vBKR&0$l)#{`B;Z8pe4BZxtw{Aw~}9)Wj;X}WTY@4yVNCHo0XLI4@-pr)_AnuashG>+@C%kddl(=bIA0s*8#3V;2eg*FQ(@`%ejX>l3OMj$+Zt-uisK6rpRUlLZ>|342Wz|Bg16|9u}wmt6eYPA}o;nOyk<8&x?{^T@KSCU|c=}V;sEWLareT`-^4`21ilgB?e)pr4I{!3aw_OSlU+?|#}nJLGFb>0>Sw{#U^d#m9*RSQa{inDf9p1AZr#jzHwF6u^b(B%tqR&^LKM=3U%G6rlF0|jBV3>f$a4k;e&Q1~AR^`FGqYB+6NSeg}{im8Vj*R1hcKJX_HB_yKj0ReP)IF=8{n)!yjyvIrXJE1g3HxT##A>aOC5`=B-Q)?Z0R5Sq3;34YVB_7aAXRCOpyBI%546@bvAu+d00$lY{I_?Es9XPNM<DR5_G~UyUbAbe=6*u=Sg{(Fol~{>-#VlP-%5S3+ZhC!s>Il%4UlJWINHz<MrB$fEJxVkbpp||9KWGKj1YYO??8Mf5A89EmH$o!&DZ-9y9t$VQDv20X$uiBgx?dEb&dC5n_Uw7`Wvu;_Vw7RN{-niFJH4LFZH$#N2YohHn+Y|(JV$_-y-P;$_~t)v#w5lgEkxOJ`~NuO*FgvsfjnX6K!rFG8eAmP0<Er0p*@5AB2*Og^QvxT_<*nozj@Of8{AVi?HBSq86Yc`d=B!<Fi{Zn&Ble1EX5tG?I>wv*w_HCialTuTNadHsE7>g;vQr{9T#%}A)rj)QcFcHD2*x4VbDH<qzCP$l`YB8#D=|uHoGwoh`y5E6Fa1R2goI$+C?H_kl)4Y=~wb8-p0$&!nN@RA7dR+Ab+5gLP1r)NWQHo<~=4Ue{~gTI8pS2|78xywrFrn@xF3=a+9;$9)fh7WMCdP<T_X(W^z7eBp_XncCF#)kx#?wlz(!J-{ZI!@|hqs-Jjg0_@ufS{P{#_K~DbU|0n<CNk6yb!=~@1Q0JKcC%ukdI)+QU$t;7HKvF5}h=rjz3(~Z#`IDZH$w3c#*j9fNyf47w>g>D1(wYIMzBjh|elh%)%pLKj+sd&<THj@!DCoE<v$qKE`@q~(_bL*Cq`~oUAn(@!IzlzV8CF1#^X~c<^~}#iC%rqR>fI~MSS`jSKRI2L#F4Jao^CLvGbJ!(qd!8=`u3`ZJGHs2o2{oBhZ;^oP?7o8=7xA}5iaW+egftH`vXkKL?Q^j)gXPY6(e>j5XNz}dy~n_Xg?aShIEQ++~`nrTsbmWv+FL$%}W3RnoqTeQmy$FYK6Xnwz89=Un|Q88dpy*HIi&L=ldJrvOoa;5HwIKT|#!cc>Gd4CLM>=UxLtI)!p`56goI+gt{7ik+!IUET@IUe?qFwhf#^~oz(cVhzfgTom*vDc#jw*yuo~@$Niv6%AN^9TJ3;;@qw^0LW_Pf+U`(-(K;fZnj;pQR}VOhrjq&4Zf1~}B{IBL%126^h(iuE?3tFS-Oc8^x_P)na4df%?^w4_Pr=APDQ*sPU9Pr2!9#9G;TswnO2LC+wjjNipQ<e5Q10b4o18D<{xpaY<`+h{s9@kOMH8GLlZci+)^+OBVf_zPuoya(KSP?i4dyle=HVrN{R^3J=@uvoG9<N4zNXO;p3OAYiAz}uDc|bNDZD>vcjFs^;)qNUX`{I4l<z2E`In5m>b4m$7&-zY$YHk(Q{VwF8kIRA<?U@gt$~8EBz1|BB3godvZ)FgmqfO`-z6_>%6`R!=yx7BDz<Oh5}Z{h33C;LxvxY42Z1O7kbcMDM|Tdm{Nb93v9=ZO!`3gk2~F)G+8l_1f)~*W`3?x@@aXjt#;^_};iJWO5N{w18!h=8mIE{Z;ip!Vp%ZM{%2G0F+O~07$VxWxEo#pIM$}4lG69NWQ$EdneAhDVKI}r16?!L$Xfj9La;`k^ed<XP!dq6Em}J?l6JKaWph#j+-Px<ZN2*7tVnZCjK|K0;Yy$qz0jV)XuMv5Ju`6**pv=)J%eZj}ww!5t(`)qT%|?^tQGW$<tuO?iiM=bpdRV^rK8J-zNh<$0O?@#63Y;#=mKq^kl0Hy+ZYM@xnAo+1con8LwNTPy6VVwI(i7Ct7-F@tkoslspCt!bBY|M6XIN<P6QmF!q(04Gxh+_<O@QUfrBw=FwASvsvdWiCvD?bjuJ3Z+YmDEPE*XT++<A!u#YdMr{Z4h?!Cz3~7L4eDm?$lO_J$&PGKE2ReW+YA!zVI9;5<JXEo6P@P%Gr8l+3Nw>`@Q96NXzuwP7w@!~jBNK>dn6D*{%^%ML=e-QseARk@-ejC^R;63t_goTIZ2lmn>>@I&ZoWVs5&);^pR2o2h9<|KuvsN^AUd%w|$Ug2-aH*P%G+;GvUPDF?+<b-&Qk~^Nv<+=^+6ojzWj|>szn+#mQd6bu0M-FwV2}dA8$?TjOyT!7|!H`W5l=d}wYcv|56@zxnDCViA0ANlYJ0S$n5|#MF<*DL%#w5}q*Drm{a!&biE|dH(iFD#^d=2K>{=DI`$}C!Kbi3_n9U-};CpV`XI7<$;=2ilwV}l~w0DvARle8SGU+eRuLK!V3ArOq*1z>_#FC>`M5gEv(ArPX|<5SJbm26P@b?CnNN_ul4xbkNTu*e8%;j2eBEs*V}2i|4m%p{?XLF}_=TCB0tfk6~FQaH#6NM!)g2eF_B&iW0%!{2m3+d3%Buz-BKrAK7M`Ly!vwz`t5*s!#3WnJk6Y2GUX{yTy^u;0l9F<FDMh-iDqaN{f!EcCTyF5uhsq8C$w#ta&P<pzaT>z^GA4EUL#NwljiKu>70OFVK~LIP5hstO+Xy)Mh9Pfh<`59b3A+ABJ6CS0|}et>I?|D<AuM{hfE1_FyGMl26<o_<M`>dW>z&81ddFz@Ns&GBi_I(fN>pjGc+yTiP6;8qfz@!zvip8PE8$5_lJtvs0R&uDMy-#!vvM{Pzo!1ItG0%$fYP14|Klz#CHMHU98s3=Klu7fI5d4j-Qa)!P55=CgrKJBO-Hi%Hsb}VM)unZb+#Yx@^AYW(-2gts^E8*$ZV=`D1x)l*)9nr|~k+XX8WybBD4>biq0J7MXBVOOkX_xEko98?<XU`tHDsT(adVXm6=bIrb;<OBpg*{E#>ICx>CV)u_B9I#~EDT~lhN<3A-~pm%bC$*I66lM@FPpCBHsfYiJMtT9F_xFAqVbre7m|x8H2=R!BUpZ*4AP%H8ALGE=G1xarehVLS`xA}BcycN#41Z%Zf*D;r&)3)YY?wyXFc0)0%sSKB=<n@3kx$QceSr7Q>{W0V|X1$`DOPj`xR!nw6ZM#ukBaUze@u{85a+;0721MhLL9q^#GR)qxd1F+y8QA-zhF6Yb#Rk*_5Aa^9O#c7`I7fTt0e7_pj-mOba5C`e(*F`k#(g3v;{M<Sr}Kb6MR%x!lHc?Q7me=BX>UTE|BY6#Y7#b44LC8rax-LH&-Iubf(x1~1jw-;qb>xh-IOmkcD}4y&kJFq_+d4U5S1oX<TKUXigo#aw<#2@SMlP8oFVW?bw8`dDt$T#e3|T@h;%lAcJ5%v|36eJNAOd(^(G3h_DpBL4-8=Qiz$1KA4~dhGcvA9lwHQ}G$}ND#SM$kh)>zaBk`GOcxeN8TFq4@{8eZ%%4~0>X}D?cqs$0W{5K-a*<!3e5_t4Ji%-QYGO0WylCP4`XGmscwS*L~GAJIPalz;qJ{M0n_?Ph#LlVuuldM1N*Y>PwFWI-&h3%2|Qj|oBI?OZs2ZI5rHL#Nq2=5s@T~Q9q7Bf&>s(F{k0T$aEwYY^b5RfuoEY^$8oa}h2-haW)U$*De%(oJEoYoUY@BSbYG(*#G<kAm_Hu!CtF9vSF=pyQe#xbwN=8hQ_59;AS>S>%6!pq!Mw(x*|LqE12e|Zh=8497`!&C2W^QJJ)=#4nk2#fU6{gk$}wt)@R)dX@f%l=WEgY!_SrP}Vmg^&f=B-9rPO~jsbJXc1L^7fZr19oY2cW^+fe#FeT*D7YNQ^>a5Q@N>k~_p;>Cp18o;$u52T*=!}su^h*UaIlAXc~Cv}w=N~xe7uBCpO@=kCRA>w_8PU8lhM@3DN+TsZVT%xeHuzG11@bF1Xc~x?8Zj6P4ZkaZATl@yKp?*jLf!S~kBDskuHF`spvZ;++E>2wnG)fQH!OV=~^0MMv>~zr+k;2kBDZ&y=2-c*)KH3{aV82ngd+p9<#B}1(zInl)&#|AsCcaj7bM+3vDqbj}x5UpI3N>wF7HRDDz+g!=dg`=f4BL3-4Gyb=+Jvsw77hUhYRO+%-rYdqB$YyyxoiZT&cHivU`lk45duz9V*;RZw%=frhGKc4g&mIt0`h?zgCyFk+(elgQ93lTeDimMpk%GT2}1>JKR;i|G@Ck5&mI?^q4T(mw?yE)r@Ph-$+k)`H$jc-nxSIOEL|)87IdbZ#*|zOQbF5sOQx&Fqr*K-+GCrhNyY`h_yf>DwlNTgYQ?c+StjlsIfM#~XCjkFd_N)X7GeH&mlW-U@X-E1sAEAdr)Ggy)~LH=bk#`X`E>|4w;|ICTJ^4u6=q0vkpWN664%N-=_`Y$*+96LNKg;D+*O7S+y-=4!Ge!fA7+=^#P#@Ooi!~HyUN<T4BYh@I)_`-^*VHu>?7cjG%JH)PtV~y+V8Co7<%jo-ZVTzoJ>Xi$azKE47RrEi=mxVysJ>pzz}+&97nf<$`A-qjrGsn5$gmoNzqL-6n_mY(&pHFP%uq6;DZN;XSni_0$iG_ou1&%x`UUO?iBA%7`X6aF5P!6rCP&llOLB75c|p_`5@rdpQh#QL0iG>bq0i8c6pvxYur7Sila;0_mFe88ydtBOTZge(Bx9Y3WzBM7{-}EDy|9FHLF(4{qXl;Tdgd^N%lXn4SgKiS)4A|bN1xiPC>26z9<p$&$O$1WyO6?I#nkzDCCkgAKec_Q;|;KHMU8-f@+BlWlyo><EGRVFGS!trz5FoKE&Z1R|)sd;m&}%tsw0vD4z*MMBxc91{1SN17aq&;bhEA$)<riOfRpn;mGgBU4X;FEf3QSJY_#S+hrMH%{WJ0B(q~0Tq6c7132QD=c-2)jO_tG@L(+b&Y=?$d{9WJ=YS||8kq!*l$RrAc@-h^ZF=~E8Id=|PTOlA=5O}s?XU>cjr?ga!dWJ|=daJVd8{&LFva!N=QpWRKw&gm9}rV=QLAIi%0#MoOfzY#divX<lUXQR8=9zUrDv}<LXCJ&eU>g%XoySNK;wlI`TW3q2M#fri~xn^e3FqR-b~UHK4<9s?lb{`Od|SR^FFSyC}j~&)^=xq>iIIrq=xtn;S$<}daH#Giq8h?i4cN_aIXUAXfrEUJJSglqptOXGy{i_?-+u5<ym%Hwj{FHmgsWA7c)%tmb`luRl+0T8?&4h@aWo+PAa26QUSRWszQnBZ{^USbmR{fFsfI%UEYtR)rX2M2+dH$a);Ts#!YqYV6U=5fMe<%+b`Yegq6hKk${lCH6!60XN9t$?4lPlY<GO4_%UKz_k6f4u9yn3B6$d8A{NRbT+kxEGz8BlyKjI_5#qXErB;T}L1n&1)B`=hQ1|E4S$TV6+MQ~etWeLKtXw3{iL+e?h|nFINJ|a`tH&N~OId<sL>9gRZ#LH?+Nlgw6bfqrF0IwI!yr&LHWCMovMGlw&7ad6xp^DdQgYSQbWsmy3JkuQ$bL{e;6omM2P)B+jyTK5$LHmb70VV_A{=`W3*S_B`}U@9I?c)4MD-+r)AHW0H!(Y~HLbjfeig2#@m>sSv?G+X?p(B;y!bwM`xiHAIVb}lo<mb{4$A!Ry955*=g~Zq^2>fG9o}{)*t{JcK+z0q1syh0Mfxb%aGov56#q}LE5G41Yeu0gO461DAtdg_sXj=5+m-Wc749Gx*(>>N?fM@(P(S!vp%qpaEw7t8ZjK=1<!H?-JU2NUv|GmT$r;4Zge{Pie^RpeMX3$eYm|v7Rf!eC_vTmqGK{ng93UZVzbl&fBn<CtBjKvt)PsYZX;UdeYFFA<2BnrF48+TYlB#pdfqB2d<r|uqMAIh8Z2oOH2Ku4~rnu;VIYlE80;#r_OyY7NVb>6OWeM^zaqPr0=M2N$wKGW|pT4Vz$&)zmoGo-r2SOHtX3uOsyR2g#sn~9W<ODJAyoNFl&bXqE4ts!+^k%Y!0WAeR+rH}4TJE7)NK$;@+vK4>B33S|Z(Rye-Er4p{=Fkfvf)(dg6b6wT`Yn|T#g<;7*FJPjkYKp4`7G!D;OkG1=>Z#Ln(NdDXzq!yt0e+JU*z}vX+bkv7;-EO;O??WbrKmlM5OKT0o<?4jwfJ&n6fWmgxqlF`sNel*kC;D~9EX?NGYbTB}<-tL%FSzsG(^^Xww+<`V?W1T&et6i#wd%>Zo2ADt_>`uq{Ft)v%>MZkp)-b7dw#u9<$&e&bad<ZPcH&tA+(?k=KxpaJ{Aaq3u?2BDJvOmkb^<Yzj_cY7hj5|d^r3R7H-E0@W=PG(5kyTK1N>VUY$!J|bd*}otgNw+2V1*`Q=KVrz8a*r%5`vy%s~Wj4cxF?ENJn1qKgUvXOkLz*Cz-QdFe4?`@c4Cp)WBGqXvkU$n^Al`@9>&U$*vFA&@}`_aGU>;Q~^zP%>tH`3{{sxdV!~15=Y4rgx&~P%SOg?4x&-1Wl$1jDv4u~MA`ZgO2%uo9%2sol3bo&w_U~*h1K*k8l+(!oZESM#fAbS9Vup?68#w%vf>c@`FCC2OwFeKsvnZ`d<x}(UL6ES!iRB49hE#ecW{u0gAiZ)5oO9xj*8qzfVuI4#w0Z2Q9_a3TlFuu;we`6KYvhz8;4Z|QA(_0)hla;B;AK`RqX;G)iLglQ1*rEc1^&OM3u>bcFB%hWt0es;@JTc=R+F|4@k9sT3nZ}7nvzZCkKJAlaNd*m+1b!ySmVt@6M*md0%!#&59gbWy0EpW7TjoQzcbhcjW1@7XMg87cGbox*68=lk6`MtF;!l6Q<f65k=Z)zz_BehzK#!rYGn&pLs=ej?qUNC-gA*SQrMut!~-uI6W2h?;}{4_@%O5V=Wx}{3BU4CYSrhM^ZSdTT!_M_V<AGxh;bo!j***?a#%aS;@|vZjz_EKb#=rj8C1Bozc|l8gCi+8O?BgtpLQBR+LE`5r~#^p4zOf@RXh$Y>EhMIpScjQQZsm>nTaCYe{|dX$SHhNS3gV6DzO=Gr#jF#QV&zW)%p`i^$5hj^Jc?;zs0v4IK7)+hlGEN)sa*3T5e_tZm`9e_czURoXkjN;m0BMA2FEYeka-Vdr??Y5+%>&6h?u+l|Cj0T4)s9DeH4U@5foO5fov9jJFTCWV%kGA@iv)^hR0ny6Mx%Q!1vfI&+;(nvN9Q(>l*LHp2zVT9cbQ4)r&dqrq<-_H69e0^5f)lC(c_F;+<Z@FzT%uc*Pb+Y*QF<7mwS0y*>@|*Q}2jZ-74ABtBF{RwcYBU1`Uq_|hX4-9c#C>Qg8J!G7Z4?XNz{EgunD><&D!z<_VX8DSlkK~;qeviOksH?iNUop}OkS@zf@TC5+2sITbeB0or{PJn9njmkVZbc1Rer}3kVf?g*7P#$W!cN5EJR(1QPmEQ*E=YD)Qmq|QsHcP9i&ViMvPFld50*Y@eQ*sfe*4qJ?kWy)Y16NgaT9K7%pWEZ#Ho;ROf<eNy=AElHeKd@>n3*C`011mX#$bt1CJs_BJxz2dmWUKanau*Co#5_M=@uk7xCE;4!NW=~lM^;On4{`s+D}!0G;W<K9U}WxUEY+@(kIFimCK4z3>4`kVg5o^9;}pt+fx#|N-;47O3{1uwnI3e&Vk$ZYAdawGpN?<A52p0I_4GUFQ~4k<u2fzFR>&apZ&L#0)U%KodhG<xCqup0@o+C!%z6InSvYFuk8Ybpkz$4IlJ=9#NZ-~7@EFBYoq`1@aJIcOr_au93wP8|XYpW#q9x7Ad|C(CR4jRO&K^Hx{557adC^^BvzJ-(HbDQia%N4*Z<D<;7@aHW1f0UA?B@ww#g+rw$*J=4&vKr<|ILId%d#D(oG1YTMqjd~Q2v;u~CTd*lo(gf@SfIa127~Ot+uTHi}ZdkDkK^U1=U7cm*6wUCqOazz`WH9}<k&FRbh5=FXuY8IveNDxN#-=0tHC`IqCJRAe<=$*v&vuIJA}SeRfvyaFIfb`fan<_pIGk6!ttd(p3a$}V7!Mu#f9wvhfjU}l&NhK$kQcas0)Qb|n3~bbP=-}2Nx?O%q~?)Smh4hrnw7TDa#=BnwI?TY9UTAi&Lh-h65hQnlqn^&KyjmUrJ2WC&d%HZW>9Rh7i>7{csaK;aB31(caCS@;Xoibo26+M3|GT+QtgBh=A%D@D1Y%T-i$;jB$S3doWLOr(yC#wEn3aW=}1-CK=7c|ay8Z)(fVqpj>+Ft;q0-2HUmp5Au#YD5@HD<>TR7|LZ!K@Gy~<0IZt!R@V_#>bX{S($_?spE|SybTisamjnhWxdIf?;j|tkCZc2vW*ee`i6cJCTkBpMUKa0`}fvP+=c_O~A=Rvd_5$df0G>V%xE=^wi<6+MS!U~rLjvR~KBXb7=xL+l$737wYI33FZYJ_AL4%I+{JA5E%-*EFVyqe)H#bjgw7<CXWvpE@20*Gbl@TfCITi`yGj+u+OL7}sJzfl1<kM{ER<VA|2vnBZA=3UzGkfmL=XQC5FjJw+6kR60eqtTNMjJ|1FV=u8AGnU$&Sj9e$vzaH$Z8nB2eZlqzJdqDEQ2pWKcef=;5SBny*aZDBAHu1L<GE+vL*{Q|9TH*KWyHKl+V|Xc*dc-S$px~#mh==Mj_WG9lTNmAmQ^u<q^z3J*|t)7aFcgft4&a{WQhho0orH8cR91^sG>IH`q8Y2!=|_5%aRG2QioLeS|!TJy-Pb{PYw#nI~>Q8Koj~{RZ$Y-Ph-F%HlRKGM2yJ*m*!U@RPy0SU~pV4e+#*F8n|4h&CSp4!W8l+feFn31#Vak14Xz?rm}GrhJuim0Rv9FK)DoTAXL+mN^^m>njZ&VvNN7$v0b=ap#Q*Sv$y-OZpClr@f!IBV>M-@SzMpRBI^n<ee#v3CA5*TPXz&=Z<_-%s+Fo)MqFwckt)hJ;<&#BEi`W&hY@*vg73pkDg06FwHfZIn+jC_APkJ>%>FXjD!1rmVxOwd+B8iI>RX>MbQBtwfUE!}vvzuOP{1_Ou_@;xX~TXl8;%7q=P?~@5x{qeg!F}1o|WC|l0Z8;jnM4xv4!EFYjiYKPLJx7caQdzV58A&cBU`vkcGKQ8%l`VZz+@hC$o0PW{@li5A-d||HjtZoIEF}-4?l}nm&*E9@BS1-)*N`WRGJAg<4{;z7LQV15FL%Zymq#O^WLJQ7+PWm&}6sCAX29n+R~reN!s&3TOy$RKbi1z50A%=9u_s`@rL%e~jKRZIA$gv4pqq3-kOB*Tr$@XNDrO0pnV}PF1Y8rV;#2I^3_+JQ~lPt)ovJq5g8@@l@UO>f#B=O2r|D(D8|FF3K-GGd<S+k>!RNkV36m>`xdtEw*5U0aFP8yeE9=k4r(|&5%%dqs`xK>fr_GO3>#N9KV|^?qfOH%?2mNa*B00RpalO>J~Ygu^pajb#KSd6e^gFno#w5R#3I?dDdRX3t>~RWjY`Tf-JpIk+gxMUA-k{Q(2%@jU3>D%bX9U)gu#-tn4VB9{G|HO*Y6U3I~pSg3?Vd&mERKTR+DT9dnb?{Y(Up`w%t{ryM~`2Tov80`s@Ew%S8p4SDV6#S)*<_i;Pc3kZL3&;XR55L4dDtG4hJ-!#njJa|x4WNq}w&US1PBQOI$aEK${yBvIRZtFyeNLEvsY}d19u+`kebeYPeid}Dub(t%)(x9N128CT7t>~i5MfaEyBB2=RPiK<@38Byo?q5`Q1fiIY$cZkgd(~-Ai)HFys`sWcv*!=42Am*JJ3S*ac9B|Tz)@~TIc!pvl}|FwDNz&MWx4zb|7%Q=AFtP+HFcR>(Voc5{Xqm{{JfoY%9JI+M6d~_sFjjOvbbNg(5zk3;o=ETlxxK2$td8)ncQ9GxFu@xzhM$p(3v8bJC&e+E|W*;pzWamSMiXksq-*Fm!y-92mQ%qVU8VYJqz0R>@X;$>@DPmp5SVFw*8dFW*A&xU|+_bS)F6ub7iEA$>&0KeS2bYH2K>RA8b2RJacY57~A1wq;NQU?pupPVQM22)t@&(a1440dSSP9)AL!m9gXR21Y^#Eu<<4p`xr*!pw+%?(9Cf%ffN(tN)(M%uFbE7uf&z%z9-yizIJ^U^O$sqt7Jhk>cm2&Z(y22eFAP$f(-3W3{WyZZPSOliYe%^eM;_mL1`5t8?tT}?waGPWwA%X@&pU-K;fJ&U1&Q=dwrdOW)>ZFw)nvq5=GG75n&v5fPDyp;p@Fw^l)n>p63G=f&+41P@MkKUBg5`Vj|sPZkqH4V}K^jJOEOs_Ut2(*igg&cj)f_4H2<?aZ|GiE)YS+S%oLWmI@+dJagq-BxbNqF6;+f1z|}d-OUfkD)I)lqC^yn8{N}BID>qvv68EjL-B3Ndu9ZHEFjY#SyodzbA1W}h6!4u&YTqnt0`-Qbugg>>jz*PSC&6B!12)#5{3_xCx^GYMcqL1BEpa8cH6R*dt{XlQD&H%#n!mMbisMw5obL$R#@VVB!sP~p?2Fj>g9+Wa0u5u;X5d1WULvUR$(jw(JyfcOpmzp>sHkm4XJyy&pFc;fL(nVG8Fmwe2sb87cPtbdBY$WO@GsxTvrk9(&%`UqvEfOH$_z<(Bp1;Sh8Zy*HfGhoPH2k)(hz1(9E|T&lg&VI^#|9o)2Y}`UICjFHI>wUqZpgLPp<o4@T?dA8CZaJMGe_;4b-IM~yT%j?P%_UtQ%Oo{EW{c5~%iyimA{&{5+|1M^CxBG8!?*dV#qWe36lc5hN0lA%3BP&?!X`#fT=RtR?REq1!WV~}W(iUpqK*&L!8B1q2+2eD48jVz2Ti;y^26u2cC(X+|SMZ8INR}K6aqezxuM}*L3-^<5;wn#o|1~AeOpb|j3x$lkQqxe{3IlFOgyem8j&+&Z-ZpfDisE9Xc`0NO^H~mY7*8jcmHZlYh;))rQOMjOZD?(8Um!!rUZ)8y;7GAE0`9w;&Bboc4#@a54RMh+jCLBmtix4CVPaNf->R4qGW)&iDSM^M8r@#H$^krhz|7JuJ`5|=_v&!vZ**oa;E$Cn3QF6nGj384A>;PT<U^FOyhSpFoXMMP+KkywIaF#~oHiAf{=VUdl4f^sG<tv#IgfgE&DX7y$U<l=E>R9H1p6q_y$pSML9VQ^SSn-yuDl2AII>bzkY)lR*6?!GTwkqXwL*$Q#=?Ohtdy^(cHu*{iv!8&44iauTXPNv!2|mkos*fbH16}(CvPT)$Ep`rI!(EHmnepo_So_N;kN3{dNxS)2q2sxGuH&Q=8T4_CkkF&_n=7aPbnrKZiftr>eAy=#tBwKySUTY-qmBWE0tTMQuQA(U09M`ulWUarKuNoEW`kv^wh>VO0x;bThf#Wt@;gWOcl)3yS24Sk0F@Fxk}xbTh0<t_Rs9lArtw*gJy-&l(K@N)RuEFUecNi!fH*S%4`u>4Vp%WO%&bA?x9$$5#fCB-c>en@Z}HR5n@fLdqPFXuS$H5QhCOTT@mq(qXr#3+D8n7$H}3WN3fy&uXbGX6H+>ut3Msqfl%k0wE(R#45JBb*v_aTaddFfh)M9!(!=SHfUE`|i@ZN$xOhd7w`E=Y>HsNBNvYiDafe_FTe-7ZFs|-fmD%KkP7gN?KA7Ffp!3ndgn0dO<GM+IKF1`$@No@XKs;s6O-4g^P%Bb4k$I}QXEKg;ecvX`w*0%savR@ehh?EAUc&%r~p1VZz@J%S~n(L+2fDM~g>%S+)gIfu^&=?Mq_62b3i?OyX{%>ofWWZ?P0{^8BIL)KoB?Xae$og>>PzuWR`t#ogsKYScr=|tdiE_11X5;U`k$yB1cj#G(N$(--mLDUi??1MJy;mGr%Gvj~=htPTkYt7$1{`Pg0fVru?8GqR9n5q@&A~RHi3uZF2UXAj_VcSnKZ9c?0(RWlAqD7ynAK^y?9zoiI26-}TXPw87jj^2=J?4Y1wRPJt!4iEGvgKA4RzE?*8{zq$wS{#qLz5L{ilu~*~3IeA~ZI1RBCpB{|tg1%mcW#q)}(OCCW(I#2QB)G>mV0G5zO4yI&xaB|_`o*HRxRtQ72QB?Ql~bobr-`swoa;6R3PnDzh(;=S)!<GzbZbK+_hX%5H4M7%RsW#H-Pi3qP#UzLRFyR8S6yu9!Jp!Q2^W4v5yHR>up3}qlqR&%2x29$4M?@zTks|oXHFyP=A1zFdZZiDg|6l#vDUn^6WiV$MwEhSVT1KTCj=0SXq&Peev@5O>CM0n*v7LbR1<y*rebY(+&*IKS)B)Fv%voBVzDOC*nM4~OGHz}iP<WF*f&4sk}J`L}8H$yDE+UWt)A1x~8$?#9M48wanbXhihj)}3~uMfOS{;w@e0LrLFB6B)AYY{GYEIgZd#!ovs5R0w#9N0G%Dpq!`@HVWS61_$A1^zz-E0=@4QZz{glgcD=UEVM3(ENXr7)aNv0`o#>gvz?Otbl{vAu$Z8Xwxccb*{Y0IoARi4r7T{#85q3h4C;78}jI10L*~9rFoF;<F*fFk~mQV_7k+0j73l(3d%(etP)@DiRSQ`_$%D(iCC~tYs0t>;v`53c;9`zN;ek)kUjO4tr?bk`XJAuy0o%#l8UNI>Ki%9#iJJQ|EIh?ZNdP$&Z0{Ij+mgn6a|zwpWs+WqR}a-2`91J(8;_#Ds#-pMd(%T5`O?J0%8z04ghKd6opp~fRU}(xk8tRhM@av1l3mrI(#Gyh{5il1I#pBHwy+xna6uQmyz#@cdHaYA>ml%eR(|IqrZ?nFf}Qi?$<`dl+Jb{+9)!;RB-H$B2MCjle$n|sI!4!hu-j0p|zAxsh=`y5P~cdizZ8gENkczi?`Wb)%muf2-~2n6jc}=Zae-2|LImWIl!RHg@F-jlsG}xFdi;zfq8NDdl;LATrwJhqpKuNr51wF+SGhb>X4gK%z(f`j8Yrhvq6_0akHLyN|43+%e`{}Lnbo7@O^0MCu|Z(@&p8(Gy3^6<cH3b+u`K<Kw5aR6!oae!p#brA)V3P+T>?!8a+xfa`~O1s1d>?cApI%a0`fg-7Ez{Geg@J8i6gI9TyD^AyRg0t!rG#OUZWM_VrCVDyCtVS&cC=iyx}^{Uw4?g{VmyM?U%l93^Dk1!2QELFp-_&?yxx8>*{kfG1CclAMr7P&~pji$qI^pFaR084SA1LIB}IU0)+6zJZ<Gu}ynDBt-T&Ha-M2;pDgw5~}KmJfK1p{7|lWT>TGJ!kzRuP{eg~H&ZAPIz_XI{=ZsGPl!!Jxw3{5DU7yI7W|y8_R2)`=i-<YG!BX*F+qCM6rPbBU46Wyp)uHPfCCHX%h|k)t*Se(<Vbxk6@{e-(kD9~t7_UWeHz+0S&$1n2|p50Ku94bh7_5GiIEDJA+LXgz>v365RvoCU3iunYglp|b65dh&{gAkDT0Vr4{>A|vzk9^#Abu-rA*UO?0#lCu>@rw68e->-|DPfc5i2w{Vs_4s^or7tpWWRq_ZwD^<fV#BnIb5XSoD*TMsb&X_>8`E@iSnQ5>a(?Zl?&J&)ST<R;PXg{+*s5W%ZBV;KPMQT%FUo1dK*y`N4L2!Lr!#R}T`!#qkBlhTeuV-Y?uDhYolr__b4sJ`gAaEmkB3$*o&aG9ZWQtxPlz8Ae=e6#<w{h04zD!STVCgWx+Br`}_tLg-#W6<_%_BOJp!|n*UaN8;iQx8eFY_7?scTZwG?+$Q5L~0yTx(@%smXqH|tSW%V&I#Wc*P0k76pkgffVGqi+{--)G^QS+efkIrpGEf0@KV9H*^5QyNpy%e#Tu)LSeo#>6)Pf;CIV|=W5>X7F>5tM28``R<(w1<HqR2;$vX;%jhgUvr0QmRb)e2x#6|RRj(@0hXP<Sw9b=s_Y23oRcDVjVkZA_ct%BCrFOo+ny=jDi8e-fV!ao+}=^4RVP{HtJUxVXiJcNY8aTkux>*#=x5|ep!f)dor^d=(g=hfq#Yc@bv2FKPB2t3j_UGYl)HRp4{ygyyxH(6HLTP!T{fQEJ=o8X7&qf<01jb|OH<N36s$~5QG64$flVg6JPaNvpHRiI9SiK3Va8ah|3;S7`xnW1VK?igDudha#|O&{m_gVOd$Frn`r?U=(1<f;gq$X0_32cUUtPsgrOsy+IKuKvI&dzu2)50IhX{ms)1Mqiv<g`jxX;rFNJ*y%uhVrYZO%M!tW6%ryvhtE5mI=;}90pb%IE!&%51L*C74|7?Cqk4Q>fxtcQ-_2pTLrry@R!J1%r7NPJQlPaXOTWj)13Fanc8?r5(I##J?ZqW+*$`8j!WIj}3;?EibsW_bYqgU4i*uN}cuf#z=#ypXI@!Y^P&d~66HpTHVl}~u{h-aHnEh~f5u||h=#rm3KIoZNq}XzlvdznF;oN)$IJ1~Ofe=NZ5cQswT&p5{%2UWS_GzN_3mvv*ji8Qx^LjA{ryT*PSO?Zf{REi#{wXkW5uun95ik3Tb6V9QO3G*b>ASuJq1ih|xcxLb2y{-IIrt?c(y|9YL}{8TDZ(li;r%2SHv0q=g&BS+z4qA(Cj@JP@g(gIUG5By1g-p{8nuQtk6fo#G#wmRb|ssF8z8KV^Z_xr`rjOx|KR_xar?if2LlDAY<+NjHeZoOm8x{hGW_(|3H`ak4;Bc-%M71;PV4d_U#5h64>7~b{K4q5>Sru}B{oGxS&VV@P5$<KYP_(<iYyZ;n2Dg1EL%Mod^M}F5EHW;hW)LYg1z{(d}&IJ13fWn<X1ErNTfmxr!~J<T<LC7jywEgLd4lFMypF|Z9LQMjo|c^iFxqS%>0eSOji`~E5=Vf5a6w!0%#eW%fAu^scJt<Z@0^h-#gce3h;l3VP!m~K=>b46>Lty%z>55*3^qTo`4Jj$t1CLWdc+_ou{n>!!Nt7Sz{6GCY!ITM9)ThNGaIamz>40LM3&yo1JoHzgw29R#}mq>_jeqAW9KoN@@s<@Veej0+bQ|E^6FE@aT#eo5ZBbr{sL8YH<kiqHS|4_Xrp_$l1a2r6TmwhRKy(1=+${BZ0xOr-b-$LSKPY*A00#vGVxiWfHTE=>CS-{>$Unp02x^XchHwIzdf6=LWLvgXum*P(@t>a%}t0Vp5MIt9H}@I+cj!x(bS|Hz5W5QgW0^4>DGiBiMll#b6>`2FCV0kC~|?mv3q2u!3xg+5n3gtdevE-$Z2hv}mr0kUC|$&0Va_aawN!vl6}j>L*NrI#EB?a$ntqiDS(HnYX!pJ0-ZLEDq>flgNi5f-{7bvYOzJ)b+U@S)nE<oX_1+_Z>D_kH#BQ_;{47Mmti9Jm_CM59GR_*DjcoU&{{8!^&p9pCf1<b8j7kimPHcEtzjhjsD3|@SW6#5WvFyLStJ(LunnCzN|0_rW~Od!9NR~3IJ-b77DMGi|3_0IIK2o3d-x5??9AJoLzaEZZt~L?J=IM+uaTiDm^A)OLLO<%~z^FW(BaVt6+G!@^n?!82)mUwQ}up`}Iec@#O5BOH+z<Hewa4c{$2<E4x+VV5A!NWVfTZ$$bP=*S9d6Mf)8}n8bnuxL$byu#K?OPcSs#-2RwNeTpV$>lj>Mw!(~|hN}T|xxCJ?hQC~t1-e#)7JBWUvDXq-a6ae=CJvUeSC}YGd1%aajWITKHoXvOW81>Ot@zpB69egj*03Dqs8P?3*k!LM)Nwc35?w2!5RWi16<f&uP*$E;JM_q+iFXt01T3PW+Bxew{#+s66#F+B0$clYi-|Du^-_H&EOPFAX$C%Np->*wR=z(031{vvmH1aVGwjLTdZ;7_{zz|sJ<n1BDEV94&OzQ-_3w@U4H<H(a{enAhWF0`&(JiXm+pLTg_h4a=#dhlI~5{8Guukyb8uOyZDrkxUqg4=J7G3!KUPsI!ru*~5GTjXqF<kPRC~ku1^5mZ5d2ffIc2zY!$ZgP_3%uei2@v?SyQLk+8h27UJ!>r4Z?00hQif%5o=eHLCmls2JMUQ^I95Gqf-D!1?}!@n+q(_@dJ($!a)8yZP;8+cvue@o5}_RV&OL%3DCIa@o!yns1)jD@m}@g*vnlJCNEEGUaKqSiaW&ajlJRf(0`(^>S-A?`x#xPko`N+G?v1mA|+mxJpwP_cc2}oaR=1}fq!h%k>qL-Zu}8~%Dm^JGhR7!H=!!zLg7YsNkuov2K+Fk&TE7P+d~jH>=%RKGT^<U@@0{yE6|b{t#w|=HI51(J9}sfWP*DA*`R47c3~&s{VV>$fb#k$mGnUDE?=Gkqo)mMVcCSQFYE+GM?zRYn4IHaM{IOq#Ni80&O0JKo)&Lu+_S0d$73{7ILTf#&XlsY#m~o4B^+^~n*AVjW!~jVCd+W}kl1Ge7i*OmyA6E_=rYO|`^4MQl)PJPim1~GLCik)Ys-%D&|v?*M)ba4sL<0r?59hOnGAJeepB|%dQn=hPMC_=YQ{|hD{#W)RNEKP;U_23Hm%0=>a%9GFb?{5lZG2gN?qJrn$t1)_5I7d#{WW*V<$I!%n2LK<q9?H^Voz+<V=sGLM4PhyX$nGBIK%$Rh1xQJ@GjaV-mmS$B<u1$UW+?y-M$M^UD5rI4n0@2)QNi#8V5Ff89(l7WzL1U#xN?p&REIv5ac$6LkipqwWV`E0W%l<3ebhe=xI?=9rN;b8AXHTc3o==}-I4lt^W(d{HHreLcis8>#;akzUmH8?vzj&0dL`KdZ2IhB1$oC{5P{^j>rUZCxkRPX*2~*%Jk@plM-jzKXc$sipHY6uD8pmZJp4P)?BspbP^801zK))pk~G4gvQL2dO6(ufp`Jg*MPTYJKm7C?^4UNekcra$yoU2vabnf)?S75yhZ&ViJlolwb9ZPbe}H0u6F$@-b`wH)sA}k|K&JY{WLnI?S6<N!nh>Jr!2ifX>!0mCWS$kp_Ag<eVTQTkNDZVD}U&j7G^IicBW9xj89Bq#hgCMQbwETO*)=VQ-Y0CVo*P4)$u2<2zn_cPzV}U_FkQzYKUmmPW%$JHM8ML`oR+5a4OW)fHcq%MMg;D|rz#?oil+yY*7gs9w+!$iIWsDhU>Zz1imn8h1~UCCO)x9JVSoJktQDiQYt19_xTqW2sT=9(FmkP9?|LunMK00n*1*nDQpUHTAKLn^JcT;YceqON08U{O};La#sG4{A%R^@I%mw5A$1yJ9ow>xwy(FZo4<|0IDV{FU|eZADP)x$fQ|+%PPd>tb8)};t>}aY-gVtnhd~%60}9!TsIe^{FN$X1Egppp;<_YP35(gsYLEMTIaxOPDHG8i{|2};kToi%f1fou$mTpnZR7wL?tJhN;Vpi+!)U3rF_Z_@2pai-+HX!LLf)kuLVH%hgv7=6eRQLF=6D_YGFsN{YKB#0B0k>U`j*c84jLlyQGP{Q|&u7Js}uU@Lb4z-shsQ9jrJ}MVxL@>$F!|D*R;$A+X^;KZdKM7T~yA@6?#GY^VR=Xc7mkgMmj6hb9A{z#tuY{OGGlnYf*V1x$udL>HEu9Y_o=)yAjl=pn1f>FEb1<@kzt$4v2QC~VyLc@Co5M`FEv-!v49o!p!Rvu7!{1)z@kK4`#NmKWuOZX){W5@x*(Sg!RbIYlza1Ts-JS}L)5jl>6RkC`YrkYy0Q=XUO3l~KQIH5#L%4lk7~0eD|KG`V(hWHRQEo!Q~4pX4&y#9t7<ih5qt87Cx&cdC+3aLrAIe#{vtjVF=iHE`BsELt_--;DuxDUw$wVe@q@VAPgEe@v$UI?;EkxCRYs&os`40Is=ZGpo=oS|PHaVUI+o<$*{{FEp&OhE&A%C*fi@xNLe-oz{<q55OnrxPiz~89y$CuoW)XUf>!kPOW#%S9`Dj&tIS)tRFx)yOnzu@*%iNS_K9^4{Ek3OIUIux0E5g8co9cjDnm5pv-PPAOT{Al3G>Mo6#b2BofU~G#i#{!Sa?t(swb1ijwRSK_A?p4DOp%IQtJ>?+1Ya4hekKq@3cMG~ay=m#&S<zhEQS<4-tnodq%Klr>qQC-x7l!+B(mAqO`??<k<+Dsi8aKNFsoDxoI+iKG|Fq)9~Q<)^$}H8n=qe-i1&{U4&6vY_?a49Xfga_XOCLpB=E;-pRShFnzB4sS-0Nh*JWE<NO}DS7RvGzH>$AodZ!z66j#QfONmUPscj7}j1b7HC_G^U^?QORL`LIv<N<kWv`r&dOFV<(Suv{UVe7k**$Hj^jk%X<k@TFLQR10_F!7#!R7ww`TOSg2Z#%46(hOd{WB=8kKt)oo{o^t)H~n3N5B2&B?&7@Emb01AvKTa5`pOxa~WI?tOn<p^ZzsvsJC9+6l>r@b0uSC^x%NhzxBj=aO>c2Kero?ZX6V54GNt*Zuv<8VoRU#I)6`+O45AY6ed6jKllHVmSgd)9WdB_2EvrWEMkUt7${ZKrZma_k>B5Nf0CNjeDoLsWsSHe(SZYNY~WMjtwvm4#g{&!vLr#NDf%=q<IoBl#NgLhs=&QVn+u;f<I)D31MuYXii9l_!89-rnrYDriCHZDzYN%EP(qkc?B5PW=WAz2{IVFGE<ryT;8Uq{}DQYT2&fEg5zA6%61%;LskYXD741GSYb(~tkCn{9?%^<Pg||##}Ie}BF0?d@`DSY@%qPW4ETjJ4UL+?u`jWOXD<y@H=F5UkJ}9y3LlUm&S3jg5TD&lLx$A#p$r+$;}_(0phylN)UZi!67w?aT1hb{kV1)c%a9PcQ0fv})d4!0>VlSOVgXRz$NLloL87COzn3CB8drZcx``lfP2bT7AW<uCian+-3COGN8JMr5$e-s{(>W{>%Y-l`Yk#02xj!aybju9U#xQ^k0eF<uxBU|K+a5E%?YlWG+7&}xcJCyY3ZSZ(xc!CgF=xrJ+QX+0wwhVB6j!3X`NbpjqfJXv*Jv!}`x^+md1WcTwB^<N{upLRX^~fi94*_^!0P0VNsNrf&+_NCznq1aMl(qn?iz1}S{yC`ki9#1c?hqzNF+^#gQ5<XR{jaybgvd-O%?5UHU1m#%)M;7s1MojSifRfS*-E=u*zWXGvO%oH+<16P|!BaIRdu>Z-ku3F<C0Vs4%XKZtoEu;9=}MxAS1j9SAsFd6{_rMft>K9N?61RJ9S#4;8!5DZ1R=Lf#s^mB1eX(Bf8eKTVtb)w-@`WQyd*oCFp5^vnP6g{on)I)A05`l(AGubiwtuOa6dZ7L#`a*G5$^duWiu^fYS4q=;CB;k_|(Qyi>!#d<ItxFBiLvuwZ`{_Oo8@+Z7_euYs(hHf;QyRO;9T?@Qa{V@Y*QU1s$-s@B3;Q+3F<|&gQ;Mjd0netHET;&f*9b^~iQ6&9K+9Ms%F?Qg>E)V(pwU{ZNc18LMIyqnewvI%E;lIu@FN&q)9OXJKw$WTa|g8VrR2y3-XeGiX7Z7?5s^rv(#pT(ZW2f!k=J;$cemYh6VXlEaMpA>=<6tc%0bp%?&5mf)o_Luxo_;wGENeNo$~;>SL~<Q?97G;yLsu_J;DP_(cURy-DMPzf0lsYB){UCoHA7MPLL!tF!F=*24EI4k+<4~mC$E>Rl*8>azECkG+v4KlE{0^2%jVor&QYUaflpEL>R97d|CufJ_gcAut0N$r|@r`K-DCSJNG)jOX%f+&rpbUlhkYwEY^(lpw!FwE!^P)T2Y_?#XeDRNe&eL0SBxqxKTu<^e_nJ@*3YfY`T|qDBUK_nb6&tz7Xy~-hr3L!nl&VSGR7U4Z{u?Mb%IY8ODropUit0o07Q2lWm=(8%`01#79220A>q2XEh<9py+QlWeS2J9Imvi)L?vK4;zBq7B~bVpeKU`PdbMp4hT^@ucA`Ylq&-0oHk&7%Z3|Z@n=_B{xQq2^;3(zAQAOT9!kD{v1_2A+=F%sw6xaQ9Aj)<nw`<~^Y7OVU5|84v7k}JQ^xELoi#FW+6Aj$UzuslYIPR{RCOx;)CQ5=0t&i-%ImQTm$Az(ckB&z6h-qoimi7)bBr}zE)?21$3sHk`JSG!oZghay74{4h2pzcIM~FV-zx2i4%=pJ0z)ATlBQ;5k_Kw;sAK@#FXMEEuh&9^Iow%{eL?aE?n0ZDH4<jW(=aU(?l=0Nhpr2wB8;fLM^7WNasuxz7nyuLt8kIQ5C0HliG<-HBA1R}y6a`-6knoco4l;+0ERC(cc6=HoI;XN<u5*FKZ@EKOmR^bne?7e<a_|4reWp#v(##iNkDYvJcCnuqK$EH)T~2o)=bd#JLG5IhqpXD+{w|g+n6;QolM7w<lHkT@9^|+pF6zjW58sh{cr=hG&#<u0QK;Iq}08P9EacxPj>TDV*hZ(JOypANb9L6^omz}dG%1sQ#NsaxK?mM2<a&>gC9Wx$F^R*KVGqXm^<I()$<{Z8K|FQsF{ULPHBB|+36GgDtMRAb#>JEg=cvfk8U5q@TkWIZO>yWE`f4}Zfy4r&Pl{Z^+Y<ze{|M=%9ufa9))k~uPqna)Xc^B6EZ+R2711NnQtnWh--N!d@gxNZdFpvL}AGKlA{QmwN4ic=}V4hg&9+$zekVR$rW*}ex<E#vKUCf>A_@pD}AHCy{%Y}SA7KpFn!Bdng4j$aeYDXS<O3VGAxJin`pP+R8o%vFSc{hkDqf(6+m_}N}Yv5X;$NNW-dcPjTZL<j!@`~nLEsI4k^DKi9@7LOP$&4#XwgN7u|PZG$XQMy48%9|Br6iAyB)N7T>7UhRj^SjcayRI8Ux0WhJf&MBMhVry-v}aiC&?_D-ye_-hnJ@GI;8QWu=i-W1gn5Y8Ouc_&r)#F;8~esgIKE$jPdv%wqmazD{gV>Qk7O>sOfG+5epLv$lHt4NCD3^2ewxJh6J!L_aa2^TV5;4^qBB2_#Bp&Iv+aSam^E2zR6F|Bm0SUiZhi}I!1?W0t3|D^@Fbs9hL1GO~ro3KA{nLj5y3{Y0@(b8j6U||HPd>8@l4BBGex@^k2-8%!9=-s$iJ0v(F5`+e_HXP%2wt}r|M0a<H7qo=>>WKyRXun&6N+>}@IZanrP)j~C;7ZA)5|Cx&uo|UMn_+TlFfr^Ru~1Ju%{st=ZJd>W+!xl)=tA_>qRU;l=FEa~69bd)N;yT^ItSr1fpF0sNp(@FR_`gz(6BoZi0<irbgl=dKr8enGiI^>V6VA5hg$9}kqD1F<d%_P9yG+Xu%Fse6@rD_=Xxdt+AN${LgyU8lHAcW^<}UrZ!g~lzppCY8jKp#aKbtWM#tfl#E8CB33699ttlo7M<<`uXgL5KjP*rvh)#aeDYC7gE;2!rG#9gAJZ=jB0^1*}ZU~iEwslAxxPHZgc`JFD9v6iy^Bg9knGCI_y)~HPl#(C6?}tLRU%N#)axIurUR6Uc^g%N?P^ti#xve$R)WB>aNjBRD#+g7PPIM!lATx-Nmg%Xc%0>^nxvxS)E0fP$h{yRR3eP8Ol}!T7%P{+LWV$1!ov;(Z7lck$lpU@p#gKtk{zuUR@uo@Lpfw!E0f*S}a@s}>1J2#M8j00y&soRT&|Oc68We&Io33;Gs;pn=fe!PWOxrrk!*_Q$wm5>dOg8~C1{RS-VzRxF@T(xwDk97f>;Kv5CbcCpBr_`*WeF6XqTz}nNr>Bo4rxUCMYUkgkL?Fm)|AZ<82!n*XM|ESMZGP?ZlsvAh$6F+^-X{QI!E+Zs5v>?P@`QbTQfr|PF}^_m#K~uJM6J^B#Ev^=~k9*)l$|0{%o#sCOY7m{=J)*LoGOBGAoJ>j+AO?(n2-w>XcBgIFGL{(CLeOT8E3aHF-&$lPjP{(Ig}wK`FU6rlZKmsH?F*3zLyg0k$g{+6myO6cRE?Xzb76!hp8hpr=8EowOCK!osvBKEl#=6pAh$)<eP6@RF&%3<9g&Q;dMG_&s^{fK!@La13#uI#mutETJs096mqTymjbPC<v7c3uTkaHIN{V!qyP{hf=3`_HK*=wzI!}NA&u7;npsA2M1s20WRaJSVUx>67+jbrc=Ucy<mAbMfnAaMA2a@Dd!+@C!I@J-n|H3ISp6;ij@J}q34levow3-F1LVKDosqUnJX%<6l7lvy={myq8ZKYS8|sGp3!GFST%eHhr*r|lr}xEVD<zII5Q)@?nR2Aw=XmIA&Vq+#o7{Lvx$;rT;G-mr#B6ovZz-HYl6c9^nE{NO+GMbNWQgyP>x=s5cbdpG%}U-ieP@kSUN)>+PWAsyy^g6{QitW%0hK=sR6T)&76y><#2p$t?O{cV-bC-WYjfGhTDM!<gQ_h#Lu#A#YY^vS%-_4O|~9d3CDYf3zm{|10~2re#3x2<1Z6wJwuh=Pt>#iv^`O>4|nedIbyk=AAzN`;>14?GKZk7CnTLx$Xb$gppQCCJ4_0)4Ppogkscg?g{jo6pOSLsb+rz+|9#I2HU1-?TaeSqr@q%HiSfI}jhA|A^>s3MmyjbZAxJeKaQ5jJel&+*d-0YxiYpDng~TQ(ToLD`$KwPF<6BpxW7VLN3%U&B{gkW^3_B9yGkp5?mLk>bUV@Q19_+GMaMb>k^S&C!?m)8J(whPR5((qH62<t>b-t%w-}EN^PdFB7`UV(Q+W*kg7Z;GxuBtMb>ae85HJi`@g6$NZd2Tw91hScqP&x)dBhw5Inc0PSp`%xgC|?{&gs>0-zXt?1Q#zAEudQ1}#;79`=^|&3MtPl(pG?k6rth|Rib5)qZ_i#yt(IDz=`fBZ9LA75v)!1r=2%s8q-+{^q-R<Jo!XvhbcQ2t9xcGB^l*S$z9e8VW_#Hrez69kMhtLRnLI-#mj!{ucekOeXJQ7<cShaMU^Mhx@^gw6vd746yNXN+_$z>at)A@tS@0V+RuG<zea*D<SDI>NqO^hb^@3=xq0cSqqUKhpTe6k(=7W^zblRYZqFzUO0sIRC(=`yPNXXIwaNk~e4~MFCEKysFy1FCiHg1K+SICg#Dhn9(!{shI!#*!!QNH1<@G@+u0*>n<Pkq8y<gX&c!RVN@n-;05^Id0IMQ19nurr5|tpk|TYQ&=6o|`-u5<BYai#Z>^Kk3SD_bA~y(2MF^W+|KV*zYOxHbLkeY1N|=z}+a9LP)2bM2@$II#Dy+qYC!zXWOlKF?Z00r`ZVSCxZ>my(%pk(JxuDu$1_fOtAB5CD*b1s*;_49i}&n+JCj`&Tp-wB6c`y*Ta&7RGowH>08)J<9fu#V5?0iY__T}jE;VsN=qTT_x<B&UA+Nnf0DK^pK_~SFRKfy154@D{zb}bDwxdrMSh$E5JBB(Aov~d_8cH<6q`9pW-+qi8u@1AFa3t)t7eU-Qi%mOkVrWn(LdGMN1g@dFh!>||DsfGf&qy`=4o&%D8M2nDsD^rHfv-)|L~NKr6PrEX_5m0%mhayeq0x{L`+6!Va;Zy9YC(({G_Q56#z;krr6lziJCiFZcI8{D`-nF%Rb@h3+tDefrTx7FIVA`=7c4`p0^zqMw^JSap3;XN+R;Lj!mryd!v{bHv`GU<|xsmr(%xakkxr_-Ob8qa8^9f$JmL!w1iB99lv)80y7Hoa#Ae>im>o)0e)sC?A9_uG;1ewAO3}i0J%W5I4(p%ytU5xI>c5pb6}1Zn@nZGFx_;3SvDNr;St&LMoq1tgIymi!W7pLC6Lq0jULP9+30J{VsiRIc(eKl+M17x=7io3sAiqz;l|uvo_Lbe1tY1oR+?Fc^0)A(3SS@eJa)joUO)6eXS**$E;Fdin>Q8xZG>o<ASDL-8rT}U8tx-yg^hA3L##SiVX2k6ZP%77VqL)_Q*mwauOHLJgF_Qopn~1S(=g=w;{_WPhM`BWC&MvDR4Y>`JLu+EXQi-G9u)tKp=k^q9WYj8+h71u*P+r$x~9wU8MaMwai*Gp9M~vCQvb5OOoUFIER$1+*@1oiT@Eq>%nzj9%>$t6>`Z;zk7VU@?!C9xyk<}7_lUFf?Muj@C;OELh$ot!?LCQT<|@AI^xvlZpMOQ`aV(<8p8=>8!QM$?Sku9<+8aLhWf_^aQzIPy33~;@yO*epnKpEADZc<%Zk|Vo+0<b0W+CFb;Am*mwM~2=Z7y_vT$sXXiO4%OKG8x_Yq5_`c4)&0m(qCaDcPE^x|zSoyyI_IGl0mGc3Q%RZf@D|6AnK<kOrg_`iRE@&RYvW{5DkmVlqzfqmKBV)Q4?p1(h0!JV@z#89ozcHifwE?*w;B&dGb|aHs?0{&H$2bUDRAN&UIQ6jvg&A8Z0EkM$`r^ehEmD3^}*6s{WmRoL7V>e0wysEl6&h|Bwh)-0OOe8YbpQQKN%Sh--3$67Q*uP1ase3XcVt%1f&=|UZIHZ%)r<}9Q?)ngw*)lhfvNcp0M!M}`24i}+zEs&hq>e^1^*w06Nq&-`pDq18#Q5|2~U2_~So*71>v_cp7PM0|;;sH?`Gut0tsQK45fn9tXml$N(s=H)U5a@bg#u1toZjQj#68NQl^U#8cpDpYFHkjgg=g3ohyMxI}y!WRl<c_jF*rPJ?xX5uzEt+1{45ALCI4G7$)m0i1qAY_9+6H3niCzLlYfc(QnsY!~@cF*5WEx?DwtLK6ZbF&aTbvS7F`{D;ye(mszicNgn}?=(bXbB3k;~!rSO#BNS+tgdnuKHq|J2{72^f92w^2y);|7n*W72a&|CaVayHW-alu2usqgyor9Do2Ab=(#8io*ZA<b~!A1m>js*EQC<M~pbpE6|tb1FQ13hXibyWp?Qbt@MDg8A!`2kXCH?hREPlYoHM?@v-%9Ba6G|)}IAKB1Pd5#T2VYuqzQ^GTo3Ak=m)q=@LBd=N{fb7u&BuZy_6ZR9VD=GBS?d`F-aoxmy#|_migtR!22&`YSN+cSA!zR{tYJsghR-lz5j%IT+fRA>m7@c&fD5sMQW#udx*|k!tI9sJ0I7lb}=RZvR5<RQ~i88QSA4HQprK|C)0#>K>pBkg&xwt0n4o$Zz??-an-}(uF@`7a^X0oZInkW^*#*`J;=$NP_8A516mFP<-xok-idOagKj)Yy?HEM3xdBD@m~3O4jHdy%Jd$7_n|OAlxv7Fzd4M%%Ez0Vp+=bIk`&mHls(xf|zO=c6c~!z0<=1CJnWI66L7EckghXO7skNZf{7|Y^>>a?Tr1_Ga)*h36|PyQ00q7EP^>FVC_Acb37?!pr|y9L!3=X?t(6#HAa(ZQ-5q+pcM)`WgamYF-ga8Gz}N<q#PpS{rcK9Z#GtK>1G27SwMxmwHB8@X|$hBWhG{$cV1Y|L27bE2rXd(w3}*N9i@&!`l$#Y_DT<Ifx?C|R?;~D>W02rFLNBU-$U=`6qSo7nm}I_*gSU>J>6jkz3^{Nc3n&siexi1`DeBdv=XcqWc0~J>W_w#mu;q_y&^u~7Dz<e*<H+U%CNI+R05avBYQGH5!fR{5=elxGzc;p-;18~5!3K7gjpW0BI#HJClvtvsae&RFHKw~qyG84dFVO>i8%AlTkOdoPgm8r{7^(*E=6Tklx_Q34uOH<c+&~x`SO5?=}Y8Wbtu~qmZ*x@?~koU_c%}Xw(Czr2zjdFEBSy;hW1zZzt)2)KBvM<7UQcLNcqr3$FC_5I+W}!Z4@_t5y_r8-~%@#`>j=NVmh`QYTzVX*a(IztqY6sUpDsvK<=76VZD&)r3$t(gIJbYQ+-OYQ_NgI8>%eTjdEEc%)l0K)a5c|85WhRv!@`|QE&p2r7<=4e`o=t`%qb@05+t?ruA3aS$M8P?>0bBq2arBO&>Dr2tTi@Gres`HYC7>m)I@CX5$rOAM-{nJ)!Xq0!KTerA;BlC=twU-08V}0k%|KBTBX<QV7SLA^(*^M69T<25re)Bs__&0SQFj+0k|H(zO<EH83Udy@&X3G`znegC$`q4S+&M6#<JTVTE1w_r!wR3zep3rIeIgB||pW@BJ!^#|nw8ki;5luMpTRNdc}#B$=QX>9slH99fnSX=>Su>d|;8m(ZBud1^;^8JZ98<`v{&!-JSc4qjPyND(XWI=&Xuv8Txk-Ro4fsMeDP`^Qik+WX~=>4Y&`4Pf#&IdvhE;*F8j51T0&+11v9uVR>Xt&<NeeDEi_<T;220>SSvi0y6>Z7{JblNCfe=jH)F`&dxxtKA4Q_t_5;)Z{1&M%m)fC<6pd8M1El@%(soL4}1i+LM6P4UFMDr}>EsGU*^J6yI^V<lBQWI}U#)@18U;@@Tm@6MeX0Kh<VOVlYtDh#hgI)4?}asM>Z|c-l0bI$?bmKjd=aR#3VwI>|Pc_mGAU+yUsOEUoQ}(9XrB-esm|NL*-zO9$rHIiX54W0C>ylWlzgC{JrXx1DQ)9PzDa<ZEt_w4~nJDeHWg0y>(w*Wq4`<oRWkGSx|xg7+u=UnazJEff8=3o*FWI&@JkC}s&n_X-620SFXx_vgbDJ`|YpAKT5qQ&I};6aHdBW6xyFgMD1i-K3!e26B%<?h_RqjPPi&&@4DSa8N8vNLa@i#j=uVEx@c`pvvEY0_Z11cY#s--ZWIN1(PvkFT)0qk)@_;(6Jsv?`SocY}|0Daj1H#AAllB1kSQI`s0vj1xk!vu!UjX1*}gXHXd??m;pK-B&2Yl9j?+Q)0?equn6F(fXvL`R!TDV@2v8bARzN^!Aq9OmI75kG{J$%2l2niSwyOgyv4xgCTLF(ZlwR4X1TNv!Fbd{<q5~58F_sAROmkreB%$a=Sha0qZXFmAh0&WvRH6h4-tyY>8+Qo;I93PYzJJq1fpjI8CV4{10&#qlsXRIf2=E&xSm~@0u>sH<qGs`zAMdKjvvn@78Lqt@Q=7a>iigR5eg)J+iBK!cNRux7iIZa#USekD{=QtqOMq6*rj5a!<#M&loKb>o>BF(j5S7NbWB@tdtp7UEQvv{Paq$$+Xn4@&LUkU{h8v8cLRhtf`rZm?%((Uk;aNt+pI|pl2d+@5RED3ETconer<s&fpdBwiDIRWut(GQD=4yW;Q@`oY?VwoB%;+au~^o<Duk;2@hIR@KmY8MG}Z@<#pW>pZ<;A_b4ep^3Dwo-YQR4Zql9kyC*Hp&qbNF$aBuA)0h+xrPu@{A+x+l{h&c(-LpX62zb)@=TUF?u(S^SMv<P?fFi$|ED)bDkk`VE%!I3LhR=*e+6<~Yy3asd$tOBkdN8t)zNwxTz2q+LByzGYY$~zxdY=3I6`W1N%&rY5&i`3_EdyRIotddoDpP2vJ$IBq50T7a_rUBHPIaC-%V17W9HT;8qZ{Ln!n$bfB+%~;BGFrla%E+74>|U8#2_kdrG=3p-K|4GQFoT)~bFH3W_`juWYC7~lO-s$v4OlAX(&o^5qOp(OG=-bVGegBUKtqz;w{z8u3ds%?Mgd}$md@))N#v~q3fjCVOyH0>Z7|Fsh8bp<0sTQ<f<Mqw`y7;9YqYM2yItIED4=hK)_;pIgQ=lW@&EpDEzo$}BY+mwtElYW+%i*o%S1%-!5{%L%-{$!FIfVf0&4;vGImH0$~B?vzFb-D|4W5LlgiZQuump#zFbpWZ(KoJHE5YRrV6^FZb$?xl~JX+d>egwf1v!hRHtcT0O-ee=c_YL`eNumPRbk~{T^TY|5N%pD{aQc)wX?)%Xd9(%9b;F_nS>*Z9t^74yZ&_8;<pTLn&?QE=wHa%urxsTW3GppPOkpCO;~xY^Sz1+n(M}(KwsE?6eg+tj<tkFWs{3Dq(jTr2QVLlIw~bZ#VX%P2sF4DG6;z7n@2RW(WHA%u4X1Y}I#FDJnvi9D)RNsb`_7(H>>Ar|IIuqyle5a-paBJAbztBlX!wTb13j*+256r4*1CVq!7XuI8U(tbOf6ihR&Yk804dO0mmauV6EanA^P<RaNfFM5=$2+>I^K<<94gT%6*>W#W`_je5y;^pq6}ga^aR@3E+fNK{qYkQ`_et^D*&Rr1%9n;?uP(#dl*n8$EBmus%<b1#=vGWF?9ccZ|mxwf;<w9;9-o3vsfoZYYT{``g{AYudv14?W_Has2$ONcTg4HA-u#yft<q}ELG*Fbib$W5Uts&VZ$4Cd*GYNLBeT;3VKxPDV|Q{ZOM-}e(yR8>I-ZJfOtW>;cn(E~2~#fVufYpm7iEn}rps)@(4H|5t@`v1~1{(N$+8j3%z*?w95cVYFS{yDZantu|y`{Ue?D){Fq#L-nM5}J_k3$1L8#%e?^#SBoS(si$m3rQz<IZd^nDlV(YRERVYcwsFhmzGMoO4=`SM4}3MI3&)pt=s12kxB#_B<Nt`Ai<*<U+;a1D$HTn@zYy&w3Fn7F27eYsW7WhjY}wR2VrX;9Rp)V8mS!A(cS}9GrXYSwIWExEyhD=7AWDo5874w>v#75(+BDS&Z=E7<^$m?u3ib!MTEd#z@VyLThSwbKA%}5x38)u;bohIUv7IPm+Gh<BLLE@64nWyd@x_P<2Wu-B$AVpiYpFgv}<E2$CMjc`4vE_s1^!&Jfv_CXr~W~nJ@FDm^s8<fcfJVV4^AtRxPJWqY^RU>XJe&#YMI#h=GH3l~_0?nut@m&r_UBsdPHAaMeyw64ZRguTNF*%H}qI!d}4vvD4oN0nXk|$)=KFw>Ne>E%$e8SsRqQHQ7B%$*@yN>ihGdJ{L-h!^B5x7Jxw}4y{}k1GsR4$R!hD=aO-t&15U?wPk-oQlw_tefL~jS!p4<wbt9+M_NJ=>KSAU>aq`!L=lttkDR=a5rUU(JM-tJkZZImD7~7q^4I46_T+trZkJVzHiMh-<43n8SS`fO`vFif*S=b4;jyxfEM}~%ehQ-twPq-wH33`g^Z_D)5gfF(6(V9pNEN`lcSr{i;9x?82!FAjSa9`hfZ@Xp*Ja`uX0(bwwBQsIGSL;ikBLF58DNmXqDZ1sS9D42A#pv22M4SiR2dk=2vndz*yn)20@)FR1}s2K4yu6%ki%n!iw{uXpv4Lsz#t(5lZOZF@USdAn6m;9aG+|qV1yh@*JTcc8w$olBQbR{U7whbNHDb<Mhw&1XyoDK(oRk=?c>Qv8X=eJ<f0;L%>;vuL7@V}GGalof@xW4D=Q)tmW&;f@d<^-hzc_amzeVlOL1A|Av6M6L(UreUAA|vUAy^oq7A3B-}hU>!*u_4nAng23F#og5XvdQaPdJlY$iO|%gFB3x+~7Rl{oQgzO#<g$qAo?xKfBmQz1wpwi@%#OF~kJFY^tV;6G+w4PaPnY+{=9;JIdrM`I+!SJh4>Sb@OE%tG>{H3W|Q^{KSj*;XFV=|@}r8A=lg5C>3{NGl)AAGhPNI3I)al+#XlV&GWsk(|IO;mFG03a3PI8mH7c9QWo`#avY>H${UFG5AD`R-GVO%_<>7x?dw6-4kveCDDCR!U~xM$>=~)x4M)&TND(EU2{wW$==RXCr%n$Ft)}Rwm7pk)7r~0H)`xh^S-VXRn;yFh6~M$k1t~qO{~9^kh({Q^CN_l!+C$oMhohA15NlYgp^W337Sz(o^4ilE1K-D&cbGRd1ox8&*)Y9{9x|A_vLyR2*C@~&8!<=pKSVmgHp#0%j&ZmR%hd{j$Gu9k^gQY-I#B>!%T9>ewK-*<hlXEySX+$bZ$dm-E)i`nSPtqJ$$3~x0Lezy~TfUW?tfSgzelV)ateI9Wib!-Jl!N+eRgQ;|{{LH|b)PQGyFuV`s%ai0YJHlPG7$#)IQ)bX(iT%I!4=<!-zorF`tUEcW&__r~-6a$^d+Z^rmYH`A&r<u=5iPiGN|#86~WLbcz!Q0HM9HedFxadQ`z&G_D@;B9zecVyiBrZ)6eFVSd3f`sBkyDzqeHZKnZUkm0kgAbTs&P_WTyBXD@BdK6O#ED!gnukS2r5QN?H7+%jvnAM>;7;>SduJFsR6l&qMsAgFUOU`c8|?zIN=YLrv6x|*E~@#ZySI^EM&)iU#`wClWS4tYap1B#1oYIRyV~>pD2-jEo!>lsqRk;1fsQ)ox6_+=P8)fePML`1aw6|s2eT2E$kEkCD0q~KG9m|8v}C30I25-Q4cyGxQ_kq`ek3#*nKX$p$)pJi(x+fp+{@<Uj_5!x%)-I~DxnbMx&*`kh#}|-;Z|~>2bx8$gBRctAsm9Oa3Poq=uz*0cff?dLEjsKkQ*EwE+S&Y0h<xb!5tz-NDk!?66q^kT;#hesB5CjfH>qb^%whsBrspd4S7^0Z%9XjyLl!Ok@U^3C<T@xMT!xYb(#v8sCT&r#*AMV@m}#q-+j5TQQqXA7e+mp2TF`mbvLFK-p1T1>AZwWIzFnn<X#jvA%<ZX$v4niRxvD&Xi&H)8*^RuTz0Kti}QH6y<^dM-;;+&CYb@j9*sbAVkREPvm$~%Tf?Mg@5(V1DvR&6W;O1Suv5w=k{E^d2=*Oy+H@9_lyhGHU3~ZYl&N!;aZYL3ID1+tq5nJGaESumd8$XEnrOwcI2C%HBU?wsIo*OD|JW1Gp;mUY*XW(k$GOErBkfH0_xZ#VA8J{ip6#)_Em<NvA1mK{e^$rcOZrtfqT*{K%10+C5a#Q#uvD-yKi>ll$!u{Xvc*wUONSR7KG(g^=TaxH96y;)o00<;7ju)E+MUv7JR<Yt<RqItYO4G4CZ=7zj2e$ixtf%#X{6XF%kG@J8Fw4Q52xHq<78%}ku)ZAU#`jrPX2&})-VHVhx5vS(E>j7Oo`&EGo;21HfEBlam%hI(_LA(xb6wVOZ)vDQ{}@v@c)jg!{|(Hg=&KtS4N}t%}Uo@=H&L9Hv?m1ZgwlFxhDasJg79;nk5Ak36n4Y92$@a<l%TQ7>uTA8mS+oK?qdJPs9l0m7qKZR1gh0;s7%Sl!1X6j5J9A4Cl<R*BDN@r0jv}rUIS#+$J_6ed(i&K^>0@k1g!`K`Begu{AA5ls03%Wo%^)eCBN1dt+wt-#F-Tr~YF?zTc;BnOC9fDk<=SO50-zu!WT`)933Yl$$r%eQ?q9#`gCu!~~iW-y04-eQT6gZ4^@icHu(0Y+kbM!fv+7Mau^%jbLWc|38bJkVho3LAjl_iEt%K3$tjt^%f+7<#C{q(bE1{Bw|iDDj9)@D})H=(^BtJoTz#jwk3JC%q=}uAlXEK97TvWPMFfgUaMDgsIepn)wCfqoR@+16k)Kx^N-M}Mz0fF;V?^8TAq!Ox(gkL!NM?n%1AUWCj(T1ocik!Cs=2cI32;Q{SFX=z*Azw<UBg52b{5wWZGo-*DRL_rfOP)r^W~frNOOErJg4QEoC9l7vMu!XXu7v6DOR^h_@*w_Mz6LtgbAgf092}X#X+@ZZjH6WrODFZ*!5p;21^YR<SXpOc*2w>kX7F3)B335wjYR=uc@s5#ibqku9`U9};qbkiRPbU2T<k+z^8v-zMAz0A@<RWL+hJp6qs~?n1U5EOxBLJo2D?6+U_wFl(N-1DB!e|6Nq0&g^9!Y8UXSMMW1A<-d!JU|oJee16%B5XsNwYfZht#Kgrr#(`Srfbt2L3~Pyb7`js3SMOevmBJd)Ps$>c6@Zh1s1sB(x@V8V3bA7uI0qG+LnY;Ejsc3xH<0a6;#UJ{VweU0Ml*AZl0?YpcjYLJ5@P|_?dQyPDgL~Q9rs$ynA?M2gBa>VasDQuFX(<bw`TtO;%9dxro1dIH5^uK%XH$UYV#4JW7Eh)Bx(|wnOTj_g3?`mDxL~IqPx&8X?a|VtNI%q9MMp{pJb&f*bnsjT+-2O6WhyGMKbKM24n})3j-af9_jR)_REdcIGZ<e@Ib7eBgQx0ee$p63dU~z(@Ze1igY=)iAuL@8AfA)nd7h6Wfh<6ZebXqL5zLHvy;upe&xu659EEF7=)Y`#@0)4EspAeGh4xZ87kZM<OQkghkGoI1uk(PWha&70kl?t3#7HTsRH@{HL%vch>(UHWW`{OAWpggaL1E|88>Sq^=Bov6P@^B93=FBszdnzMw-T7AOx<^j^8MFNLY$yj&OQ718=oU(l&?$LfD`(QEWsE6*GumB751W_`Y)0g&NYfTu{o1U(5lpnr|GaDNMA@=jh9K)*(a?KerfR1>#pP<UurjIzWHG27W;~mf=NcLCrE;!BP@B1vGMU2a&tg=G)JSC3ER|KOx%CaS#b)H<<7Xnhjv~;5kP4<1`OjK4Bt+xv+rfx}FMxv>u`B1kp934XQ&_>H9F7$ib2M+Rq3ZyMGF(+j5!B^C5<~{h>HtD@*<*ke(mNPL;xJNx^9YaN%9P&Wm3K8n^i`)L7$0`KiOhxUnB&8}PraI8L!^b3Nkek}>!n>2V67igbjniPzYfX@KO|X45a$QcGzJ<Jo&Dyc_}9zExEB4V1o^pgyohE=|SuoKzM6LSNxnN}0fqF`Zs<{G=D+J`zl)zl)CnW=kg$$^o@?u}<|xW`iSiqpk4-SjF>Z(M0}%4G%T~v!yEOom3pL3zC#=F*k`T^*iodG-!nM9^T1NNsp~)qU#8+MHTd*V1vYKxs$zPiMxkFkSePm5^i^$WO!2UO3C#MVXLED6iE^Pr8v$u-5SER$iA3npwW|u)t{{3RTDET_gL~d0Z*<jVvM|(S(S?gs?hLK!nw~AKvOFLQ74oaJ6C!Z#i+6|HDrH_4kEf+mBLMJ2vH8EM!7d4^v7K);bTN>8?R@yJO7Xq-N7XLx#dfR5xFrZqzHwuaQZoveGn_XxD`eEl^Eme**>`tsUfR!phmg4M!>*P=UsOs>IV9&+9h*0c0+8%7RGf^a5Cg!EFro)RcGXs8D4S7eg6OXrwpqg%54|K-syLqRy;?{uH~-dup*`?i>Biv3bDE~&u_=0v4$GA9%6ir{IHJi;_my0ciaW)Q@TsmeJU;_kDhE~-<zDtTyQeww1R>It1Yfd>Ex<=p^wPS><3=?AL<OTK~yu?4C4{Cz2zRg=3FwlVG=wzi<#UeUf4wh<mUx>5zri@ClR(o&+#IAV_c!J7j+wU3Z^2{u~XBq$A6AEE<sG*e{w)Oz~BttVcH}Ljp+=^>Te4JB-e>_E}l=T(o!b2^O*&2C8p0(JM9x;t;s4h(B7EDWJ~8tLxH2W5Jpf`8XJy`eWW(|^cJf&MRly4jIM@{5)Xs!nV9aHwyf!=$8fx8&8wWKn#E#j0mM#RWWTZj8a``k2l3xU(;s^<uIN{yX-!cRa7^J4qwS;9q!vsF1EKk*LgzWr)Ch6deJ9_zK|HC~KpHOlF60r{bQ^Lu^IZMLcyRC^?tS8?CLHGCt#I)s*7E}08PVJoJMWU>B<9oB_Nd$%TF61IP@Fzx-T|u6xd-Amnh4=RCl>O<mA-2dI+MPU1>u!xfd~KWeVh+hDqgJc&_l@?1Y=7o*P|5(2G|CWG9Z$q`5h2|*R*rodUY0zuzO{+sU8W`5i|q<`z>HyOuItL;xrpEv+Gz}I0j2Y8_MZys5`|3J~ODcIY`+B&!BsC(-idWlYb5$2MnbPL0b`o#KpcC;P|>l!PIMtUqtbf6d;x`RKAiTi_qM|Zjt}YA^=JfSYktgn~AZSLILR+M%Iot$taLVXs3UqaafA{8n4=~xM_f1o^l<O6PEFqlrBcFjsrFTc%B|6T5*T5=sCUbrz{vq9ZJ9>9WfYRTC^%)4C>~?|6uh3p}i=rD)38-g>?oEJ>2LhqZ)qndc|f;a}Q$46!z=Q3Fem)|DeJU$7x+mB?<pFR@Gg&cDGih4dxh43e3iNyfNooDc-SVIe0aLfKt#H|0Y3WO--u~<Ev|E;~#~RX#ouMDzW|~oJ$*$eJAf|Nnl;$I;8;I9gJBzT=6wR7O>JJc#kVep2^znUlyL*Miz<%{+b2vRWzV=17Gm(GnlyW1-}%*{=k(<Ab^wrYzf7Vg7KI4@3tf$vp(KI7kZ`27s9yQe5L0Vidm(sx0AlN{0k7d>D1k6Y<EBI(;oI5%dQttWC9m<art6}$4ld$&xdibicT)-*EFe(kMv0-rdZ1!X+0mj-zt}-g`qjh5u~v}!VAGsaqWT#QNm+tPIc&-zF-u_;qV!1^TSw*8nCRD%Q~x3F#^5SBs{3Poh^7qT03VT3WFqDG&cv#WO#}f6vf-1B~(eoy3rv-SpDOcmYm_UX2lRIx3E!(>&c%hn1_)zwxq^yo8MFe$e@4=p@^%;9N(2Ebg0uJiS=9v)|FMm6cI1H@JZd*bSPFf(*WQc&XGGGp~Goum{C|R2-d#J*J{xJl)->Te6a_;(ngjFfCxV8Z3{S!%`PS&QDxt62n~gFxUgGt4_C2Ot^&bkUD6WrdKZvfAcwhju1O9GJom1;khZOM%w+RMBuF{r#VdjmsFtpVBnZ$yX|4I$l?UD*X)Ob)@CwWl7r){rlTca3;{0%wxQOsjT^3hF+fF$J@be(3!4I=4g&!OW$n-Iz<RNn;Ha}ilQ&iBJBl`S(N{@*QPSlUFXblF1UI?G!8cd>Twn3rJhusekD0E)I3?2#(y}f4eVa-I)$pKp>-OXeZ`b_QcApS&iZehv+8-cOxJ9)ZygD8B$Fh8pJNbDrFxOnPMve0blrS?zZ`NDI9D8@?|+n^%>MLSs;oIoxgzMN>}t@!FL2mAH$8T|wUoumV&s!kTzQ^)VXI17VaB-xs{E+Gh`J~=(Tigux^#xCQmyNgT-<xrxPOom@<AxJ&QL@%3&)aU8b4-^wh^RSW<w@+HEHp-?KU-_2W#g{7tm4IBt3#+xebor0>vsdtqLHdL8>AdpNfX=AR<n_zLa4iHA^){%J&jFWGK0Pp|ocQrXHRAl5mcaU$Zf4n!o$0d$+`bE}T?ccTB|L8>KL=)P#)>E8a<6IH-&FVfQ8R_eN5ph<O7uuxW7~`<ZpJc`B{G@Dpl+C0%I=vqIe-MM21VNUqh4@v2IGWHebX}APBb?zO?FC*pTxT0pj#0dDT-(=9#eIF-x&GQA&Tadvw$aDzba2?24=yDpQVcA$h72yWfg^Tq{1g&sM2$97Mfoqe1&V(Zr_kyTE~<H2S8~G9j1Yv;i4tS2Y@AsJ_Ln&>LHrV(3S&YwZm2C+4k=8UcA(cMyS{FLrpL#DTy>BF6zmOLktx)n>y(PVb007=xh6wRl;aVY4w>}s;+k}sKp)iA94Pfcbv_F5?<#bYI}w%nIk+LFc}Utz48&gTCu84m58&CR`!p1Ihxk*IEX;*#Hv!(fiYUBKW71aQEsH!|A)4n3t2d*E~5Ghy$X5JE^Ht=*v+TVoqBh_-d8)+J$;GkARX0CP{GCv&V!R*i_!sh0r;(cY5rc~g|{ld!1MqZLcl!jw5W@QFck5>2PEMMXPbApezik%-mtBP0f#mkJA@|UA|~pa;}G56<=a489YsK2ix{Yv6u=$wVnh4wI&Gq}gFcN5^!@7+Hc_@#itH2squ)pJftUUAM_ZlEv)07=(+;1*VO+MYTs4?A9GkAnt6WJ^-262&JE0w*q59PTf%GR(O;hmLJWvtaPnJ~`sAHNMK>*e~`N|EU&#<u-Ot|MRBDIa6F%SwimZm*DNGD)MRlzyQD;l!KI2E|BX9>bi$dTH(#x)=vFpeW|1enx(-*Lr-h7z!qo-KUicjuTHU;6)>+ZWy7^P$W#1?^!}$5OsXFE_YWDG?xIlFc`na5;8IRo|BtlouJ_%np*lBPDz|!}TXGSvu5ClAL+{HX{q9jk`xz76OtW>+a0sbl)Q3v$RDOet6AM-S=qmN!7qoz!;Kxh`?s>X#+FgU<=>dsNKLoV^vse(8|bA?~Xf7#iG&W;#Du`%qs5%eEJrHQMe9>8$b%}ZexRcm0b=2Y;<31_dEitau`6CZy3YW1YcrXW~U+XB6ocdwe2p6|7l$Qu#E2EnZqHS>^zjw?rk~*_U<M<Pf4yNsh{fY#fzJaGT@_h-Fi)dcdmzjz7XqgM+n^Yd-AK+4}c4Aw)f&)4D4W;Tp|GK7FbIY9?ZRJr@rb=+lmT0<V!wzUx>x%)%X3LXU#Cm)mpgQsLMrEzGbe@mNUX9Pq|#ytHU`NDQ6NZ!42y6AeV;8hyvIZXNAsI4)~EFl{fq-FF8F#m)ozfJ2-QC2E2Y>pZzuz_^_op(6m`)Q`J!1@_-S>HzFmL8UZSR94PGXC-z&CEl{Jwz>?ZJ)8M1P*JJryxy94QGmJ}jz;PsaZ&DCp&7P#c`F90yO{Y&CS_|?oAm!v-))Hhy`_?YrM_n%;^Dw~)6Kb87j#$$n#>OO^e>MwJYOl9?*|DoW7i%r@R8d<7;-ya%2CFC?rj>;RVkuG2n?}qAXUTdn>7{xFi2g4U{U)co;~vk_yKN?-gFunqQNFxSgYmztY{=!wTmq@a&pV)u<pKq>pS%?C|9DFgAvV#_MG)q)-Y4XrJRR#q{8scr5AZV)er_fu2c!Yt;PsiZZaB-ctVbF4_~>7$ScZxn_vbGj<Dei(@u@vZ6hOvTe*&!5S8#*vunESN+$axgdxtB^ma$RnctwP&PDDh^8Nwi{B8g?s^@&yRKYpH$)v4j4xuajh=(bvAOt@u6?wNX&;wJ^r^v!XaHVIfFni;=px@nE4S%Iiad=00S&;YHe6S;PSR%$p1w5<(I7RzocRH+PMPou75E8K@oXQcoY)B9IYga8qRghXCmSz}3WAKgKGl2($QuY5uSRd3@jUQ#FdY9<xUJzi<=F&k+(4#IlOUmv%ULWGtSoDGR(a8?%b-v+^=R;7R-q!(iAjNL9%>u9kMA~fVPl)#rMWy=4iCLSu~x~jnK?Xj3Z&BOlpTJqsGJ63ib%MW-P?x(t?af3MPK^?T3hbj0~)S?WYZcyl@-ZX!<Y3YD*58r~S!3l97{74^0@kJ2vpzOLKUqUo7<3WB4YF!{WA+L)~GXxpO9FL&Qb+`j)cS_oWtAHk?@aroAWs|fG;i>BN6u18KYYyPVp0D~88N|a`tslsR{Ojj1z$0YZpm-Fz3Ht|qUdZ`?XEBd<8*_6J<sl3B*#Z3oI}U_PK0xU+v_`0`2Sk9$;aFxar3HaHLy(}ygPbb2SR2=6C7tF|!ZuEUw%3U(eXd<!urQ=H8D`DMyG6@w;UX5XHS4w5PP@4lx}%(9XZ^3==eV;kS19W|LneeN0Z``JgiA;IlF4GokXqN{$$Y#Qia$0gZ)aEsGc+tR0|`|**2G-dsG%}q%0UAO_)ZNwd1<RPz`{I{dAcSqpUmGet%x|7Mx;839)Ao+cQ0%aidyTa?|TEA_g=Rvmc19zrEvT@p;F!i0!5E+B88Zxp9Lp>*FNpNouZrN<CSfJ4>kUTLOQ53DSEM6ctnloEXL4<H$xm6I>%*Ed>%Pwd)+n4x6;VOKJcf~g#MNGTmN8P9YmvN8k2Yvw$Su46<}HD_UjH!D2L;Pf-D~qkn*@(?ybKY*Zj;6M0^g$IS7@15Yi<)gA>KrLwn|+zPMoyqAdE)E^(itg}Qi6VLxTYOPmA29?#4cGaDSw^AOw>iy?MAd3QkHwzzADE~>QY{d^U$`ns`=ZDdJke?+J?rD>MJ#wqgC9bir#(R(q}K~f*oAk625upNwB*wPcb?7186v-d<vX`HXd`Cch7rkYgi>|pt&Ux3^`3^{3Z7W0PKTPsAqbsLaAD3|((CrM;sFQ<_rrUzSt-dM;_UAlk<0VD{7)Uk_H(P3xzaq&?ZYl7KZ6ljNv+X@kU0D;KOSRLwCVt|Mmo;7*EWn^STVa^^5ImLI{Kc&-Evy8&AYbfqe(7NU;ase=GgBzzm$T6_b5DbUK;$?-{rSD9uTfRLMB~6MA6AeWJy;0myG0CqwlI1Ps*{r&2G%xmRJ5YzJw0kE*5hj3WHwt*}u59-HN~gm0SD`L2@F{{P_qKS9y(nW{fDKM*R9@{CF$>$bVN0yzIE*Aisnw5>m6FE~MXxaO5JNlOwYmIh7_9rj&JJz7Q$KN47ZxUx?oK%KF<0hdxOe{Us!_x@XI!89->iUhED>J{ebNVQ7xyitxYl7JEW$Cv;aVlN7T3DfS%M)7P<Bs8bP#QjxG?CrVr1+|z8ir<`Dr_nO99;oB*d@0Z0twoK<T7N(|!>zgkXB)b4sq4RF=qW|1WSbK6pBjt|>9IOBj_rNjmHRqE-SeJQ(9z9M#6*f_X%WFDno|hLZv^KjuLfN2hFt1le5!CqFE%naFfx0z!Y`3gOS;1_FX3AUVt38)Jf?K+Lg|VwBd4>O+0bYMVZ&gy1X6v4+vPIgcBKBlvC6&jHh*NOmtphu}SirSnLwT3lO^VNiFFCeNMN1UrMCwf1WMwgy?@ev^aWSDjTx6I7CUbXXzz^mbm;SfLs4`A{s*&WNs7KytTl=Ft|FG3SC6-*pl(%+lHMVxru0QdIYvhz09TnAL132su7uht%Y<lNX09QKL8=Rg*aaKxp>k{Sy_p-@L!Sb?z1j^vGaF0Y#{veK^XJzU%@BmsEgy2a1}}IKzzc+5nX?URF!`-!(HG9i>LH3x3>a#gPY?Wa3Gu14+ay23UB@3kYX=P}z7&kNij)D}!OEN2d1sJ{{71AzJt70sX%UkwgXLD}h(aZ*;YNEI<FI2h)Ir5{T}XwP~w<D{8AyelX!+a0bu8baK>m(6nefKD@t4d!X_HU<}%XzJ__YA-sE@iY$Xkn-b5R^_|6o3zwW{KCi*^v4wp?Ln>elPanl_X@niS0LZ?K@k|ttMpo`?-}1gPUF75LEzu`qc%B)T0Vagqey`L${vgA`4dHQP_cjWk0|fqafv}U+X%WNafiJE}f7!tku!9kFr?z1cjL}s!7*glF@lcl~`7}Bzv3tZ|7XaQ)W1NN}Bu8#OT(*qs_T|E)<JDF6g9<LHTP+Q`{WDTF^X5#sE~}Yvr4dy83Ja@S#MfvUjMqA{hVMe+`ncuPS<9>;^36bv)It3Mf3sf6HbtM<(5G!d`jmfZBldo}WR&xH>M2s*wo`u*+htKrAbzOy+~s$fT2|Qf#Q($RG?@8b5ulfgN09+uYz^ur`Z^f|Ag2O89^wXM^BJN$rXmp{0Hag8SP+cKQ%4FbQiH+mTSZr1Y#V_LG+5Cegu6>jv~Ruz_(LE<c(nvIQLBY#IfP52_=NRe(r!ifvN#+JPI-v06L7?K1J-6!94QQF2zZw10C|{_N;(-J`G9IFwB9#Z;1c=3R*RPP7#v?V>|8q%w)f7<!J-7AL}|@5-WEwMOqwx(zP&ZXD<)xE`GL4G^crMYZSuQwRgQS&YAagxpCY2Io3%JoOP~4)r=_RzL{+XJ@XAjWs%607%?M|B@T{!+9$5zT_n*mVUx5}KzB(#V2E~ma{j3uJ@keC8|1c!-#!dO8V6EaKJS=8>Pt`9}s^nDd$IZxxAv(MRD1*nx3QNY<5<PJn=-Zz_kClw*mmrJl&mi12umrG94~7(k8D4|o+(~;pJTcz;^bh{rlAPJ|v0-c)k0KVh^8KRpIG?1MYVxj8sS@)8w;NvW&SeysUeRoD83PY!>3UM}10fR?pm>-=Wa?IUcqt(s0LX&-?S-hL=elqo%i_L5qchYSqm+;+Q<tOuYHKdktoS#jPOqR|vp3%sf$AUd>kAzPi4$^~DL5b$lUT1Z;1@b?hAU;w)A==ou1bsP-}z72^9TvUS6xpfb-)ea&CkQStYcelK6oC+gHlU9l%p+5iz0m;lq0lGyzOh~C8qg)m^Ds$S=_OCzuMs?g({TT5R(i5_Uz63ridW>I*B>@23jm|CdqU``Pm6A2^Em5Oe^P8e?=Cna9E819uwOhb~yc%-u$`nfmC^S;m%$N$9LF*Wq)Ue;D(HTI@w~O;mRI6u{_`!BNx)vyRX|_jVQ%fKgtoCXGbF>c#@*+EM&SMS;6da8AI-xp@k-+_qrf-0NKpiI_U%ce6?KcAHq0p*b=A)Q<tD0-~-p2Gq6yhqiJAk6-5Jtq)pPi3;n}~z2oq--cjX&anG~Vk{QS7Hj=u^57IS!J{;MK4NDddcZ;9KnSZ8txX!le&8WF?Iz>kAY!m1!igEX+7`U{Q8jngQ&+X8?VY(ffv`o#w!AZ%!SIC0~3lNtE^!s&Zzq*EB#T0np_HcQIWvK1@gYT+otLJpDKJxR$?R2H8>71+#)@<lP=<b0Q6&cX8fyd_UaUcESkG4m?i(TwpzU=#d!vPYVLu^Qg!Gi{aE5^8;7qWPtU5(~loW%1!0ZG7^5_c1#zgBsODPR?CHE^}}c=hXWm^N{BXzf%Q8kbywoH(C<l*1YNA`s8e<s%_^X$GY*70iQO^*=$Z>t*o!avfBfulZV-6kDX#;35AWU33}j^fin>wtow{n(@wEA`vr!VGIHxnDhsOX)q7NISseh-ejj7*KvZ>6bDftxP>;@?rA{p%(@tJY%;9(#TxohC2>Mc4~hOD$&JN2MIxOK+U<&R4hePJ_1va~mVQpK3KVysqokf0w4fUfi|e<BVJHZtdgpBY&5xsf+uz%tDV+QiHb>=41_QQzCht;BT_P>)fQM2oNv}LmR|+(zInDNF!YJ7%;P)c(Br77<7_7MdRB^NB{XOMGUfo*diEc5*)kMiKLVPi=m-)AWaxxjmeW#$;Ko*BE(Y0z%wNk9ibSDSJHO$lx96~bs3M*>}JJk{S)Z3fn_)n8Gd(h&bCsgr)k`kYhMWYVf_oL&foipbTnI^(aL6@%;2Gd!hj?=Ee4p@tjj(3BBeb~xc0_)2TIcA-1_E~!ipojjk2sgt8t6{bQTs-`OUtVac(BdJBY#GktAZW|QxDB4?4}>MCHQ#P+&)+DJ1JRr9;Q<YI9}O;l(TANk$;`Mbl`))@k!jEH))$h32tPw@Rw56$fLpeC?ALI5jO;9uliQ}TT4`1?ZP*LrQYP(PUo<ANkx?2*9Fj}1i`LH`l3Bx{8|;GUu%=72C^n&jPhqrt6wLz&5$Hmi#u!J;HGX~@1lPq)jg%{Y--J3x?J^KA3$>%}6Pi=7I4ktcd1kX|=^s!`o$AK~vx4&P-2oQf45gx}1obvqF_10UpY*PV&f?8aPI`Y_ucIkS^#>ae{_PqBx?XoJ!M@G<CFVEs4i*r3+-XfR9D9FIpynYD5UIX7{dX-~RTCZ1GY+-0S@q42{q;@*_V-Us`X0c=y==xBu;!63?wbqvmND8?OWNlC-&y$gN%xh{f)~mSMeELGzI=0b5Bm@SgEvQykZg+Clt_YhSNDjYnx5Q+UrlnGk0!%t4F#xeRf)Puy>zEE@i8VULJA$1toqzOD{qk4_IawzR#*FSF-PH0lS3Q6lf>=f%*<f~SMMJcN44^%4MyG2(=Cj$m~YySr8>oi`wgco>ixz#BZ%J{Gwfu3!DW7!e*^k5ZDrHSI%ATJZ18=VkLLn-l99JdV_3na-jB3m49#g_HXaf@KoMJR`EBsT)0kqb)rOV0GY(mISvqm}WL<{A4R9D|Qfadeyr$Sn`)5>5#kE;^TZC<7Lya8sSc5NCI_CKsC&TY?IFn;^2}PAaZ_xI65Q3TP=dmCa#M1pj#V<4%${P80!VsgaJ4k7H(Bd^3Jn^L#Tn(=Mv3)0IszyiRAS0pV#ICxfCtI?#jgt+42t22G#$3vi&@9ZL-X+}&wJc99nCGDzUn#%Gj{NEJ5t4q!Y0xyMKPNYm_-|Ex0uxWP(OMB%#h|+VJ$z^6Ua9JInO&+Regi8ewtO3m!K-zKS6l+mDrLmbY>mb#RN{sNJlS~S<%utZ1y^_5Nn?h&nS&x90I@8h{~!#=ptQ>uG*}m-*Iu`nBV23amAgc+ESL`M7yl<R?OhfML<*0*ETLt`S9k;DDq|fIZ9zGcnA2iuWLPY8n#Ze1@rtE~p>3D`;Vn}Z$(HxsL<b+iwGiHG2KVud=x)T;hVkYVWujF$bTFr^?FEVhMWO$2yu}fNIY+=Kn<^Qp+F(t-fDv3v57d;96j3iM8m4WjX)Vtrm_KmahrA6<i)L;3CGyckXuPW@Y^ibCF{0Uexb7&&=^m0&_CjayrX)GDTiZ#N<%|@l@Zq`t|1#-?)ovyZtP$|5`K@4M(X4K0Q$e!lW5c_nzm!$f+PPzxz=Sajj3gsTWrLE#2<Uky!17u9)H!RkILRO=o!^jYh}eUA<1OEH<pRx*<p+x<_2cs!lTpSEY-lnr7O(v(@s8R0Y-;swYz$5oI^H(I{*VGs7@Fp*jP#1hAO^S+{fK|2g}qyia^A)~>DsL#<v&r2A=m#T7(pLjlW%7}4IEtu%0AW?X~pbBZU-tYBlYVRDKYH>RHK&)nT+k$*L89yhEqOKk@4iosVCSZmcWngG)m}p52gaZz;NxNE9|0cXgo!ZxV*T{@==r-blQiJn$#g@KUa0viZ(s+G$Ts#8y}Q-!G<&ud0s3q9NBbgR$Nx9RPpTkskW2pg4~XqZP^w_b$G6DzGWX+9j6{tiKzZyKqx6vr0!~8%3ldiqjZaw*nz}DYZi%51YK8j(3lISwy$Zrqwp1Kw9{>{YEn;Ho`%y!T#bZ13;8d!CB@p0ZYa!2{O_!zSK2btG)p1pz>taaGW>+ie%kGh2Pu_qCTZTwzt1z+ta7r&PwwJlz-k&S`%b0+VLSpPbX(@t-3;Xe2Rc)ucN%$AW@vRMOPO0KSi>Z4x-3&@FJt*Xh=s$r1FqKA`r6iCs|}_EsdB+U0V#}iY0PkW?;$8>7pd*I*3kslLLZ}2zDj?bYj^6`9hP0GnQl@&(9dOP0J_$ew^x2Z`>~XyqyvOxKhOmLWj#(OG!>y^C1E*XHv^p>2WDGJUhWu+X0b2*nJs4uQ<%m#Y!it=!j!6;9up!MMg`}>#v<v9sGk`=<Xhx45)8x(rq9BW40dVX8&l87Il^}%#M_A>TIZT&rz@mcxV3+0%u5OXhg`24PoPa{kOlD#6gYSBbRn8KV)W%AmNX@9Ln<xfgb1ta&|=XtH{}x-v{-*Yu?<%^w_)i6geZ@)_FN`yu>2SCnPC;odHz1o2k5&^f}Ny=uM>l2oZ8@YX|w2-Y>P80D6G8}c!K)uJRV{%H;H{#uD-RXF^v;#`WSEq?hfVqp>&*pN@DhpCH#S0NpC_yQ59gaApR(#e$bt2><Pn>GG%i^zj?6Xyyq59ia>sriO=71)DAz=J`XtU!k!=`WU2;zT?1D@1c(W<o<1&8Aap?~9TANszmAwt0+6xuZzE5f=-}TJDz~2hfD#IMz0cy7#dPFd)+E%0+OTCW96N5N3j`Y+f;_Yd3v*}YG(a7!d!YfY3XI3RPP$ErOm8r9K7%J6Zp2}6xw9N7eHw8WE2F9gQA@g?&FK;5M~;iQ0cfOJPa`%vXbl?Ko07Qlsji%F-*Y~D?T@7hf`GKHlEe5RO(Lz_H-J2n)!Vi>(SnK3D7UQu9Qu~vg2~KhpZo!aKsk4LJ@8hLmR0Q-!e1Sc-RTNWG~WVx|3_LPuS#8yrPTT>;K82$3kV*jd>Rtx@5z1@fIKz)HfWhUoQZ`}kh<apOTiib7iUt?!0$R7=N2f-D8RWx)htL)U%>O?RGdnXP>SapWyO<0L8_S@56T&u#9D}|e`guuJMk@2nV#pM8Y8tfzpnzYwz21+m^oFUa=blh>7zrZPzbl40T=;o@VwRI$_MxX)za50s)j_djy+E%51>p%k?D;aoHH67%n)@w@&r-4WgE6Uz&6?e?NlsFN9@lK`fR_j1jEQc@QbHQmzI}Fs=Nl|#%w_>fkyL>Ke$VNCDqIxmGQK2Zrw5gc_9ojm{0U^|4ZM{f~SRf0_MJ(!uL#5SqS0RQt~X_G&3?)P{&K#H~24lN3|EkPraK=jei=fdtFgZ+RpAL46+TjhvBr-4-T4thN;y)tmnR9wf(SLqBRqkxuHmSJ*79E9FRTzQB&&$zEaKMe{@pe@F#;l=>rovd>*i}c(6oU#rEcDdSz%VY|~ASQ918z$OnaqK-p@GcvURe#nt9|+H%ILMsoGBC`zOZmoM_A5~<(M!H;@rX0THk-GG#pKj<MEr}F(Tc_K)cnVCkgOko1L2b$(fxZZmq=pw*PWGKO@7oa+>Qv{LUSY<3G?nx<uIV-;?TOjk^Hp|1x<iEY3hC{3h4@eKWJ<VS}x2m|4VJ{cRkUEvB&rFU0%Nwb87`oJA{(_+lM)9maH(k28o6^3(oZxg2Cun3CrLvwe47a8-T`lq>Etq=#gob=6GJx)9Mk1vzaKN1CFbL=x@yao=eBIYQ8-~0bW-2B(Ch7>bpfgR@oa%&}n=MF^h(?$>#WE4Dq!sX{63UxF9IC3~^|gk$$inkrC#=cP$ON~y{qXxC6-3&@CoXYRN`FbBIZNUl5y}>O(0CNh(vY7<Y-+OQbI11`Woj$3wp5@Mq30rn1{@(2Y)tqXmJ{<)F|w(cB@EW!f)kcA`$-6?CHiCku@DRmpDf+=8CJm9Fak7|ur!uaTE&Z^>CUx%7F7=Y8m3OOFZ-$HvnDxFi_KAsvI;d>%6w!438mkPwcBUGu%uDOnB?_8tJ}Lk@S{*q55kVp3{Os9O-gI-HhP)l&I{@X_!OAGw|k|zC)EA^Eu>XeMH2l&e}?u_#~ak7m0!8RL%v=_WBywekj#zCQAVK+%ohPoRp<BH9>UuP++^f;4h_}W`CBBN3VoO-ca9qeNSEsyx9W4=wHt1&h^aixmLwdlGYIIspGXAa)p>dn(|5~3j3{vrk}N;t@tq<Evy~*VN-Qlo`#_+lHKK+aNn-*M&IY((sJ6tDgGW{#&+Z_n*)~;Oh*6QM$@{xK7~a8*w)7+H)YHTGuZ9*F6(mLaCVW8-PRB5APh5{ef<z4AIs_OZ2gxk}`YuGD%J;(jjQM6hlc`X^H5JAUt>yK?17tRAOC)r68swy<=`7M(1{bT+cH{u}q>P*m)Sx@jcC^$iTr(m-Yr39leR!A|&<{knC~=Ucp&}mLxkQx#GF5q^4DlFC+vF<xRpZ<2CdB5AD?m<a<Ry9m2Nry17B8_QOWP6delBoprSnY`l}=3Ww1S!COPJRHvbZjfK&39lE2uX8_-W8t9^m=`E{B1D6?y$ZDvoFaJP!U;Lm2(T&7((Gr%q|riK?&we8Sf#@DV}_Z&l1UgVb_<*>`!usos^EfvW}<EJM<#H67rBy6MeZTh%`g8JJ4VN(!%ck2g|;I?`9JkEJsa1>R}wkrqD0RDX@V$s6kS(<=p7e=y8wJ`8Y^flJPbVv{wE)YJ$<w!(`hkua(-=+|l73^j&P@F9ua2;vx`8jlAcSWeE)=#(ri3j-0LL2qbIcfcO3$3R!jmf&>gM9oDG@m!xda;x9hNa2whoY<IRopVbf<Z#_WSzi35Av)$8HOPdxM|{F>xB<Ejfr7Thpl^OZo3SRU%ma+Xe&STHJnjCSy>ptO4FFCzPM%`8Hc+sUsuM3v-+NHL+j>$(`g^(@AU#D6C9{1;-noRk*j<lRlv)6^q_{x;-auWj^A}kqkj3u+ndP}`I8D@goEz&$R1yx#)*Nr45@a7lh-un8s1m@^-uh(Yw+!SQQG6Ul8vg(+62>VE9Gz7|b@`I;VEoD`^FuEi4$yx%Nu=s?ha03bc~=pP<PULRfz$hE_qPRkU*H2AwoRJ=j~0yD`<!oiO{EB~OE6;IsIRENR5B$ZhI;Q}l*|t?UcnOJQ>-uQ?<oC5AliJ{#8FxxghWUza>Lu%jlmKcy%K+2MzL_T#94nSUvJ-BeI#{Bx3|7%<@jV}FKGjR#;yiIDMRIaseyXr+WTYjH?8~v>|y!Kd@5+QxrOCUc*HFD4#Hlg3&m0cUEL9r?+~S5M-$UO(m$&;Xy3=QeT8JDQHp+xlLKnMBia#%M-)auKariDh9=R6mbLN$a$y~#W@YhA3LxkJjhK}1*?H8F#A2SX<mvMl;KDJ+f9%MOkuB+(l-F+Hin$3Yo(~X8$+E(z^a9xCQkeNR1O-JD6u1l{3X^BF6O`=S30sAyC=}qfJLxco#WI?a0RyE=UOICP>M0Lh_XJ(lR1F8bqjGukeT5|mMm-1r$r0K`{2VASVVY5iXnb9R{l*Z9r~6vS*o373A+r!-iZ11jp=(jw&X6xYgKpPX`2pl!W?j#-*c`L|lZ3i6F<Y$$Uq&`2C4O&{Zz%$JU9gsTd;6?yFd_r=gkeNEi2Ms?ZfiRn+**WGU$43cL37l=m13uL^^)n#-znMhjB*3L-xHu5y#heO(=<=u7DDEbc@Q=&BZirP4on!*x!c{h4A7h1UwVmQ#j`s#z6F?RPBcl?%1!TJTXPa-j;>i_*D8oIuq1q2&t=MPS^Uu+?)jQcPdsOV!|Ny}QF|mM_%f2o$_<Y7ql`({JlnVnM>R+!E_(;+3ZB$zxw{?176#OEC4Pb1GJEX;9ejUB79rg_FhN5@emMnz1J>{*-9mB_yDC~D)On+y(3;{XOM}bH@#Xtl&hb~EtPV&|1E6^VB5Wb#xN?I#6zD+a(5nN_mPj425Ll3Z3h%~Mz8Ac!Hxyo!RPI=e9HVdRyuK|DZo28@DFL+3p!qN;+Xt5m(hiMly!n;H40G8v4mX224%>kXq-u!<w+y<-qq$lkPtWHP*yCl;mi26eKA3j{I-elJnJytHtCs9mhYm$|JJ%8a43<SuG7gUYAj<<WD}a6mm7B}|H#YzR0xQC)bz9_@a$d<7hnOmYy;Cf_#`bbo!9u#q_2x&jhb>1@*!#4yS(Y9uHplY<-aYLr7Kb*k7|`YfHRrWOEgnkN;W2vH#8UCX`$jJ@ipmIItvlUI%#86jGr)V?f^PQHpjYqxK^m!P{d#m7PyTcz_A4Uot}H~-Z@o##Jm$g;LhB~`#r-E=ROatT`0t5d$|^6Mo`A!p_kjY!e<cf{sq7!B_=o`DnOhb`vY#hmsYC6RUS_#OS|>+YsrFiGF)TZc$@Fdiq}~&!yV}xLRlYW+abkR9SS1<^TJv=YtfeMH*}Y8mUk=^hCCVsAO;!er!N@`sk>k9|znpPp2X!BU4!J8m6N7W60($nu$14U3HzF64I3gj?UM|Vtxpnc&rddUgw`OsQ5p8@IQ$s>gOF6rvUlRuI2u7a>RPLJ}^MB`fmx@&Y%A-l>L-C0zBTd+`N5FLqwu7yA+-S>lZ5e#5M+uY;Se?mUn<IH==q2}2?^Vv}a*3@4_GU9b)kcDbkM7Z$2iz@O8db`fXe_pfz;<Kw$)AdT1<S9qz$bH`mezudqnC_@%T39;&WSygCEq<b&Y)bq&VtxMzvtAtrvMkjA#-u8#^+OloI-%f0`!rpijPz(<Cljsz1d|Nlj__Pc{A2)VIL`o`tXIwf`u3J861I>6UN8b(a084kGs!qV)g|LeGod>LwP2!k-R0}AAUpY!*rfenRy0|-{hk0a-LzTOv(S+Xp2%>=>aYQxS$}wpS9@`eq6KThq>aX<+7vrvQhM6ZvZys3^t(;3SMR`X8LPLV|H?v5@P!yY4-(~)VIFYN;ri2EdT+$z1kziIrHe*ZGT!sRq!O)B~hF`;M&g1ac3d$Vu8Lk@kBwB7tn(K=mjfD6d*Il{QIeDtP1An)no}GQtQ%}O6$A#1<TR=#s#&qhSYbiZR2J?5)v-NFUdyYAKV=Vi0T%axxX^^bO0?pxjJSlm)%F!AcrEC!2CA3pf2JBa^cZvxwL+b&Ux6xz<R)+Rowk4_@KLuy5E-{RqxiI%trj9nDG<!GC|01X`Y~-|2*;y@iVo+{n*uii<*o9eoFM03e`HFaD<SJ{T!Jif51243Fjs~XkFGIU8}{MGmFkI2Pp$f9dAI>`&;n&)rlPkV&#=X2lTCxYM}K16ZT%1orh+T@%Mw>w8~gSQ}BCj_Oz{Lf$2{WEM~3am==Mj&A0)SG0;>AkMGr<$Cd7YEmvWq_~EijWGDQIS0V3wx(@rU`8}*s$IY5GSHb8WZ=5ZRd45Em>I*Amn9b}*4>{ic?#N+riM3lsIDw*<kmAe-Js>^h+R@>RLy+Fd>sRA_hod&0_hH0jws@4XNz^7tR&<Egqn8ovEJ29Z2d)vY`YQ5jw0Y{z!`X;Gyf_pFHm0E-HCSTt*^sKnJBY!>(L;wNK;4SKZWlD+V65LM#-gOxH1!41?^7_F^nb`<fFV_+OiK@oarmu5np9a0rtVo$^H(6noG|zI4hz*@6=zEL{oA4mYSv%ae6~s+%qB~JGb?8g@ldf|*l<vv?a7&#?1)Xw%|*ah+vc1;0JKwetBO!+Gcb&asz!D)1!i!K4k0}7X8o#azfD$+trKRP`BfD@eX-;RhS^{W27eO<POLE&y9xtSgcC8b&^-|RB1Y}cb^T`3@fDMCc{qV#ESt2-w3+s-JWIy1f?wb#B6p)MTzyTF(@yl3)Cuc$nq0Jm5_tM2(ej6U#?hp8#j3$~r2CDazL|w~0dfX+`7w>!Z#FO$i_riy#pShF9^eJE^4j~Lc`}d`JK<O^dkzl9A+Q;?c4@9FL4nDh(&s+oau=k2iu>mSsB-?K^Y+rEo28nXGytcLm+DgM|D`Z?VY-dJe;u<6Fs=#`XxZ{33ClUE;q<5jTam;KPgax?rjYYzdp5h!@gnPnUvvh|c1{rxdBmT|pY3XE)B3H5L(afkdQ$}OdQOC@RbOGVAVEqlsI0u7bL5Uh7ItTJIz2Z)FrrS8oEhGl^p{PkhoK7G>f;EByGWTv?T10~vlAl*SoAap(+j(`f+jXqurfy{?3&t{x4LK$VxSxAsV-D3D9UH=mc1w@D1As(1-!o}%Q&3x`|=gB9#^K*PB>Mn!FWOopGs-0w9g-F67$Ir0n}C=LWUqXw?|^T_9O`)A08gr_I#!`&{ZA6LB;!Yrlu(})<-2o%K^L$fx$EcD?-(>l1f4?Iz5-CLnjFy8l`hu;_EiOaY1uF^fx$Tddia49MaUUnu63^;oJOqj4O~kCxg)<QsO6_6D~jH*OHl5l}bzdHv=>~<o47uZ8L$*FZ2QFF`3p=dPYmU>S^2c;IK&5(JZ0*C+_D;L4g(h;TB_A$C~1<zj^V@Dkmn|KX3eFpQM0N%!}$?N->WFl4EmWY)Vb<2ounB5OVCbeA4}a>wbYaIpAZ0hxn5C$p_J-#41=vnYjT0IA6q$ptLpCp?S~_KVo;%oG$9*gbL>vjakYA?4WnBKV=^UZF;`d_VI_Caa?hW4<`n2ObG5)ss*-NM}8nBBxfsQ=JR0DHL!;<Waa%8?JOYcmBH$&(OAW>95i^UW=g^xT!a_f#x`Wr13}o}EV3Lp0Ag=`3L_}dSz&;{cj9SjaUz{g<oO2^3R<8oF;|5*^!?9+EYzx|v@n6BGT-R2Lt_U~ua9*rxKJ6ry>7-ZJ8U2V*q-mwN6=J0^yS}%0=zs@zwcr8J4}ioLB}`A$joRsQ{OTVt(2&6l*)0>8hL)gEN@<~GWf+omUHnsu}%`>S5UmjpU=AYk>{4g)_&f%$l-FyE!12+z5_akk%UFnC~q99X}1&|as7!y!H*QD{lYo#ESCo}{@K{ecXO4i`peKw&O_%<gMxd1?Rg4*z3E!J@&mF-DIqg`Bfm<{{*;uFIeM@AXB!v-l?(Nvkp_33o}SG7ve{LCJhYsA1O@yLMtSSp82%$WAZg#J`X1Y)+5Qy@p8{7+7c|XdDlDTlH=2T^CpA~Nml#e^<T_e6fCPbu)+cI$%)TJR7f4T7D<9+-j{RCe`4zP{FB=eQ`sneP;Okh(giyMTZ`bp)+x#sd$PtvyC4>I7^T<A(j1*6upwrcUosr?0C-R+a`Q>*Ys*qNFaA!RCFeWZxx~T2{0=MDqoP{}Xv?wAsJJb`zD$lwvawpaTgx~wHy3(~soV^SH%#z+hg0BLoG&`Znj)DqV(oqF7IKbL@EP7@lr;S5w5RU<$RkJJp7^!DWsdQ6Jp0MJzc=bUMQ>Dzly<1Q`6GmjLr^9`zBURqCzBNsEFk3W2M(wW>_;$<3`%yGPsFHn?cba8)pJONH{{UTsTpA7C$=xLQseilX{fX2iF7ShrI_A3&J$6`4_H=Xu=PXFhW#QX~?>*n5Fz^PV7?a2t?PYwFLLxOWc@g}OR1pG+9o=E3!(xd56m0`poqlCy94F@UWOnLQLdUQVwIr|>yOUThf4yRG1ZMVNap<nE*9tFWc1a%IE~t`(CVoTAW(|q$K6__OJSRFaqBDp*H4L)!!Li860QWYP99qtJRV3P}hUdyVZChQN{y&M()#+%Fy2G}bTfD+-VTz_(7=2lDCnw3%c=9ZxqW;2coDils?w8o3?K==O=k7!Kdm<gt>8^=1G)WHC*a*McRXgT97|pH*s+lDEbh=V{OKn+3!wvl$%q0UTLhql*F8zU1fTvEZ5Rmo8eVUaCL+afghHuFexv~R|*^Vwvhm?^|IHxn2DUU2eJZ?HD<Wx)HaUu;pgk8oV`OmppPy1?I`ko?@JhizwNei)ul{xaVoDDpwSZ}nmd=HG4%y{Gtob50aqxZaGayg?(RDA2Ug+Kt|L9ek~0)Tm|+x96h7BoVxk)=5YiL0%`M<hrfh~|PmoH?J?q66Ps$gV);^~04U0iMiHm=O5YttJld5HVi22d3m~f}b+7k0)M6bxctJX03Sl6%{GBC)qd1pc0+2zx`REf7ec}j6`vhiwBc9@KbZHGzR91Ki0!c5Eh$u54Lml?>zv1ij}m6l;#rT$=x1%gGl56cnPE!#7`T5!{w(CetY~)uDHkZ<7ked{-*jo%Ox{|NUZ>gY-BWYTlQ9Sh46er;rX|hiN4?_*8XPN$MdLuFmyD+;w2YDCj{j@|KX&3ISi-Yn&n~xyAzrNT95%MF(W>pQwiba2_>z9m9cp?jfJ3sshkV<chrI>A8Yh6MFUoG8S1;qMKm7|O>hsW3MBMGXucih6mZa#Ye1U`+u!P*lclN-Myn4xB5ml<r3z~Tjz~@IQX&iFq#Wl<)p>c$oS0AJCMX0r&M&f6xEykvUvcprDoA%}N-YV9pH8C-G7@zoU+wMaj4%Dzd^p_~e*mun%q4DC6H5D+`m`OIJDm+r^wM6vg)yDVW4=<HhZt%fr+kv%e1c6#&&I)mzf%`J>mMDBIagcTanfN&HktKm*R#IdMa6#vt(lzJL8*DCBF6e2$`yAC))YWVZP-GiG~87-I0t0iRMhmq`?zbWJ^A04&Ea+PQK=zSIM7Q(gc|4wa4Ig0a~0flADP}x#dCfx-#(<ulf7L&^DIpdoX#>cf9v*RU)j>z%PG8^qr`Gkn;e>rKye>ENPT5&w*S)NXP&T#ZE3glq4Dg|QJ}xNENPP#*1pH`5T(-rDDF8y$OqPmCZFufoD|!XEJSbvQr1b4ngTqt?jua)BpyN~V-TK|&k1^rmm^#^*w^k(-(cioNE<^|Z8V-qdXey)@Un{cTFKL!ssRA5WIOvn%z%BIueV=~KUBR5^?j!kw|{U)H3&egj5B;&XSC4$Y}Dpq<W+}ti%x;;<om~(--o_Wz?RsWW)2!2wsIXogdd1)YA#_m9;)6b%u2&c*5-CYLQt$8@Sth&RoG^cW9&03x~5Um31VXijWL*JiRp2yCYVU=<%6DdcBltg0Ks72{Bv;Q2p$&)C#~2O&l1)j2h^#c_Uq}YLF;46KvGXD?5aP$3R-?F$hXR{T77(vRj04eOEYKuAEdwAW7{2rDV?`BXlddw6K5j9nP|V!``K=aI+XNnZQBraV*ppmX<d`VwHM|zQBbit^d|?A!{(0oh8~^caMm`FWauJ;QS3p+z);87D02kt*ta<?|5IZAi<K<*;F(5IJZ|MSYr%D~S*ws0^W3keP_8(yjt8lGIMgux*b}OH>mNOVRb*}tt`goO$9NCmzwq!CP;K%a2Vg&+PlzJ^|Gb}yivZ~Tr3_q+8GeE?av=&x`HqbD>@QcWux_3QsuUqwXX`yHAQ6|DiKAWu6{Kz4mT~XKAAKH<yjr{T90b7<nPbbFERR929IrXNarO89Xkd%+%XLZ2sf1Ecmu1Ssl{s^VGN0eN<J>E0CP0#6YsAV40xb3g-CQs>P$oK4)!j&tSd<|E>w=$S5U5_e6zLLLq$~OGvP>c(x}kGbt(Oc#B<efsOtxkD-uHb)O|I$R)AYw~%{V{10XMztiY7{C5HGZ!tJe09DFY=;R-B^Ecszp|l;CMN^YCOO*mNPANNOa)TpC@eXtDZnFT69Y*%S%-a+JI$jhVzQsp@Wn^9*m6SfNzt3pyzA><haYBV&`9!K|5h3Q^?Uzx0eWh~<slC2W+~hqqBZ+&+^UuOD=V)#%X(eNC)aV<*dniF>=*5L(BG9xJi%G#|0M-e0~(tx}rpx}oRq{^qcN*>e(7g6du~&Ut=IbF-OvK}TfT*;?owB8~UmN!h==GX=c*89$`>azSNdCF7xi9?4lay#UdndnKE-%<<rM$N|_gSAoUF$rSR2+E?TK7Qj?uD#2gq@g})KFN;oR5?Q@|#J*pqJ^7jMHw{-V<|5tY-tVKplir}1Ee(yx5nl1DeAfG=P$En&2;}Oe``>oI*4x!Z$Ib4dr`y4F=BKv%CBE*KZ5QhzGSQo58`fyRj`<@uiuw!|q4Ar8!OgVHJ2I&d#dJzB|5VLmFsEXbM4^%&=?k`1KhPGdp34eK`|<k-tWNW$&BLlFQI^?ZUQ8sJw7r(yY;)%2)$uzO9?pVFv!=lOMK;|?7YF~T>c|*9%sn$CAj1u=x80(n=U$OaQXl6ybD*d5hUQFys({&!wFR&1$FM)^kEQ2>wM|Iu?FRKDZ*w*lFJEo5fIcrZ?hS*A#ZBX1;3$1>LU&-3@0S}Mzw_DjJ*Ovvez)5x6TyQhy~a_UpQgVf;FwUd9bdWlm9!B_3W1SWT+W0W@*|}dRBo#)6+N5>NW3@%NcCZjZ$!bOb>wI`NvVeBYJ4Ar<I|=Ofirzqo2r`@(;q(-WPL#QGK?n`dhZ}kY(*)vPbASSkMacTXcw|bB0`8RDj!*;DipF5{;5Xq6^eA(hR4=|vUkbulaH*|E`qY**-`3-=|x*dz5$3k`5@%$g}mII<SlWHn#TvRx2Skwzzx8K1-haK*hf(`_rDIwY4@cqL<U#tDyi}up{*6c(>q$C%YpYoL4Vm#MBF2B2U!I7N$Bx@1`yd(GBKv^8H(I&Mx|uy@<xH(?AXir6mUcv&1_-;T}oN|LF4nQNr)yaH+auMLs(MDJ|eTe?Sc_(y(!dk7UG(yLv~6Kxf@XexN+V>_aIGaz>DN&r)?xMxg=K|k<9#n?^FYTSp$p?*%RtQTVKMFdQ7KB?}|NKt4BaFV^dD<K%{$Z3Td6;aQ32%MugS09KPSL-$#51*l{RYhYw1Yo;562$<D+1MwUt~*B*jF>g}NgRJ?>2Z`emqkW}}ZxET;LR2stGJG4`5KQ98iRy&V&R{LB+d(ji*KdSpV3O!9|9&$N+g@jlDzlxV7xB}>PF((aUtDk##CI;0evW{e<=~6*4D8@CB-l!scmahfCa2<_F1ik1GG=w)i%50Lt*)^@=)rL%3G>*0c2()w+^mEM?=OFdvov~raGK(ngf@m<}!M{2Ek1#T?$2C=pbC9mAIV!sK#-q^wMUD_bTlI(|VZXpWmnRasON}aWyZ>OS&5zhf5>adcH8bRKR>(ml;|D8zx7aEp!ys9c+<c5v&Jq3hgug1_+VwtE)?)?(sg~Q;33DTk*@nIN&P@h`ZE`_WGfgH#kcg5(^mpSA$pj>_l<3ken0|_DF|<jqGkZAWFZVx~RMsa%zA81~<pi0{xf#Q>iC;AGU=!LjyU#R0UnVp?b~A&043xEJIp~{~Y-*TQ9tIw*MU>tYgP27caOsQZ1{U<{J7(l`MWAvm8fef2f@d|}>`!!rf;a;Zfrf0an9#KC*PPN4A@IB+jrpGMbHYdk!MNuPUUUZs-j65f_@QN+?5iKk#gRUa!(h~-jNC0@-O-bgTggM`qSz`(T695E;39+cNm^N)hWArf;7#(3PZ1N^GHl>tnH`p3zBZ(8tMU$na*gWsBDxq>=?8F!QClypJ3)f&lR?Gfu;gJp7W)%Dw=l~)t7eF{V2C|RU4&ahr$S_fl~dEwT%?|L`>AQB3Zm-%kX((327%Y<59ri09dDcjE3_pcu-wxYbZ^&oj$EFk(|Mg%1O|da8bnJmr|2~G{0`q+?=<Gc5W$NlmN)^3=}0C66Q9!qx;L(D({YeU{;gjC7YPt$!q>yzHv7uHIhKp*V3qw!r2hWnmjZMoDxOCO9bnydm5q||AYof9694N$hJs#fY-roz*s|zg+UO9|fs(^Oq!)MNxbH8m00;-hxJ0&P!MGa3aa?C6Ga;A-L<8ONRQHu#DU5kMqQ{#L14I$dvnD?Z`iQ0DoI*k03ZloNHi!P{HqThZV_eX45^-!Ns-j8yGkIwbTiSS4ay*qE$UNYdaI7xnwFA9-<5Wr3I>35a;&^5P-cJJEif0)N+6{;U!#qZyiZj|rK*PjA%+!-EI<88Udh)3q<fk5&r#+3mLtpeQK{@A2JI<Wrq_i<oE)q5EQIAd%RoOlLAbn;9MLhtsAN+G_<&ZVpafWkiS2R91G-W`^rBbi@QrPn9o+;}A^7g<pb_uh?IfZ&b=T!T^f*4qr*%Xo7u11n%z*b|vPue94nWHmi&L}}sg4wF$Fu=4{`Xf=nvl<`5VdfxA#r#`*ZUkgR&_QE2lcliEwjWlh;cG$gdiH6pW4Y-9V5jXgLjHIX)j3cx))lSR)R-vQEXUYpY&-dt>q}NB2@0X5tw%@wR}-ISErVR<p$>As=#5{BmSslMGphI#?8;fZ`M&s*oc)(=^%nNHuGfTn2Y7t6w}TYeWf!)@ANux6gU=85DXHlKB(Ju5Kg%UshH|JKr#3`75e<2D@nea1zd3)$&|3I?-7&UJ=gXpxKxr>7X^a|wrAY;xoQXh9nEhXcR$VU`E2SS4gOf@VAY7ouVCbleyJO0ts<+!sOz9#H*F0P^@W;0a{^WA_GuK!g=nYVE;Ud6GMJkC+*7>4gzL8E5Kc?tVHV*^K)De3;rV(rX^Ftwz^I8*+7b6~3TRFgZ95Gb_39=-@k4k1JlJgyR_=Lb!+8vwXlqaf<RtoV2mE%BNEndkJRSarjhz8VU*QZ+_(p-3>v~fpZa^R`Jcu^u&anMaBl?iFzwV2M}XNv-f6@<}HgBNW}x2c-@Q5Z#DOoCkE;)`O(Bf%R3*w@0+_V}T@_fIjaFM#m8jmGdC_n1PF73EasTaX+&V=^``SE?KTpdpzEj;c7y|J)cb$#D`SYs{f>=e4Tc@B<WCG$s=#ey)LDu5il358@K{`-J&;4-BFNL%EYgvG(;hixkEn5<iyJg?O5?GuOMJ`m2~9SEo*26!m(=f)DXk{v3>-s9Nwc({kwm5#xILoxKRGnIJfvpQbh=2i1<Bd<ZThQn8~NhYH?_53AV*r~|<ismec`3P5#x79z8Bdr_bX3?shR@Ku-;FCz8z)%<++GsrMl*XxD>yv-ZcRwm1FGN)Z}4rdWxEyJ)@^tTfzs%uf69(>yx6nh%sByVUZnh!6&>wNyGzhQNR=Q5#4*#-=jKu1X*0Qs!=f!6o1^f5epxsZD#u$zyvo6J@TzKQs?OZjDLRCKJhIH3^df9}NB)M(k(9r$DCF8Oe649r$YdJ9$UVhF@StgUE=Q&|7WfIPO+pKSa}Zk!C3JB<cvUop+G&jwpP#c~oB>ldTU5r?94OA9;L&6Q)1d|L_$t~8p>HXk0$2F4YdJ&Y6vj^)P(hYUrM-3V#E7qYjw_ln|O4-P=*ytkzxn*k*&bJ%O~@9a9v{J!hOvDV@tA}V)|g&ocm=HkcKoLrKWTiQN;?FJw=9CviGRc3gcd<d^1e*}zN0Ff2`&L*#M5vo=(3GqUQ8|(b*qpTw`&4c7(;;OPkm%q{bYzxd(vQ+hfE1E!HFP9aJxzVE5*<Om6wOV*`dS}YjtO;sVNzc6pha{ycYR}br9rC8)yw!Zc6rOT81je*xE*8+#rcyHfK{kcM_Xj_#HivY0nZ_z9()rJumdwF&YMBrBzR#jhd6_5&Cg48Bb4W%w9?4q2K!}JUNe)zmi;bho7neC85S9Z{YF3!(ePZvDX^L1qGtN*0o544!{OtM;U1baR+DYhG!FmhWAVn{eEknZ1SK(Y?2ODy77q#J}PX*yhkZEXv;)hkN<JsTE|41=!=Kx-Hz=*Dd9qs@}v$Xpzx`@=$CiiE<q|xo7Rm6=V5>|B6q_8$!Lq5V<p6Ed1MMrzMVviL7eBe!hAFzaxz*6bieY=_&YKgN*t%(={p3A7$h1%_5Z@7Bquo(>o1_e|}WECY~YOKN<GL&H34e?8ZnIi&oz7e#CJ}wTb6WDd)4)=*R*dr3ZlzSQKn-NoWk+W{xsiD?|k92qf;O}4YwU^mzo|W^NMq%A*;J05cP#qMJ`MreE3Vw1ejJ@*unJ2smr|fVa1fZhil_*G#7WPb8kzx?ha$8U?QaWEs753s-!9CClQ2ZK8pKYKdpt%WSY$3J~n>Kx^Y6ZqWcz2Wv*4hGVHZ3|-{hEY3r2G_AFTJMp7}efjsD>k`Ix%bL@uNf?@DhL1NI_UwQ08Sn-d0#FKU*uNh!MD?pl>P$YN~xgQu<W~UZp2;xq_G|L&Ez(`sROY(iPYLN)6^)s#8(-tFY2OG7X;&ZJORW2(U{^oYRO51M_!Fqh&BMD|)gE39Qw=)S)Zzecn^l?MhfFePW-6g$w2=C<K1g`Y|f4{Oq5p13o6?*z4G56vZ&Nw!3~O+_1lymBh@fn;~M0nmLhu`zuBuyc6_AH{qKaS|TCohyrg?CE9pNcfx2+7CV_MQV7ljv#80v9)g=7w<LeEAK;*;p-PvM?Kpt0nZ$c8tp<TygqCm=5u$-+lI%pi$(y?1E|#||PS2~kF0SBBeXcMqW--LI5g*<H1OprU@B%`yjMz@Kws5fuQBdhj5?Rk4*pT(cu5lvA%Vy4qPvpADk{jRmAjpG@*(lOnQGzUj)p22<nqHQSYMIW<T1eXIjNv%lBr&Kgr!T6Urz|61IMp#RhRme#0M&u=98f`6ywR>#NG9Z27FhiuUw0z;P#_2=Az*AgZ)ok>lTqrQ;Z(%7MF-_az#LWVoq|K}eSB*C9T2DOYKqTFEv1P?5n8B`S7|9r6g6dYaZM_RsGF&h6%xXU=a0ohJ7Tw0L@16Z&A;hiO8b5lpG5w;iemT$dG=t0BMS$V=IcL`7ri;qrQlDnZA_i^`5-e(YB+OFUa=0ih?hI#3>w@CS42u|Lb2hIccr9r@-L#81U6_T5h;I$xscP?R6wVK*ujfMGd-+NBc)>qC-xcQu(9Ej06stTMn&;AVRb^Nagj9-%M(-#csb<u39rSHEBc0o`HX~A)=q_5o-2~cZ}OwY`h><D=;FsSe$PX>vKag;1K-MSVcpn`f)l%k{WRIwX`CIqTh-B$lTBppWPrZ5_z6K2wRf%Jb>{4YUjv_zdEDQSc5;9R%VR)4a<SSXt^1)C#M~;NN28Ie#M*SUA<W3p^X{VS6G!A~M}{XiRdtp5KLn6;k+=Wa){%EER`0LzSF9|seC(LoVV)w5#oLd@(GVLfCHcWHOp&0A1L}N=ftKhcrBr11^J}Se3d`7^X376`em1AUusiT;+qTOos<H>~YX9C9>7GYft(9@;VCfeLlME$%PlSa+<SCXuIZOldMC7G)@zKz)b^Fv-Z#Xs^dsJm&9(z_RDFoP#^NqLmvisvRm^p8X!KSu^gZT<TV-L0L=UwePd~6e#V0cc#DOBB<B@Jo{?@_~ymr4kehr2q}1?OGOrdm2CAbcc#s(R~JE@$6OGhvP0x*XtuV_|4Pk$nKe2OxG@OLM(4Q1{pMZ;Wt?x+t8jON#92hZLMfBJK0L&^QCua!0)|%B&bgd=3uw!FiE>WJl16-6U>wucqFbe$#qZ7LyLJpc;<mE_AcRht_Z&@+zNIy|)vss;B@PAzBg3JE&1pOtL2L;*#MrD;3<PPOvcD(WHKpS%(YFume<q?<*?r&%{pGT8fR_L*5#Rvk&~Nj4uV|2mNjp(B;GA?hswlShrTnZ>+#TGzCl6C}@Ya<Ar9e@bfx02#TG(Dq8{V3wTSb^eU2PTZ*3J6_pVTGaT`TRZPA!AQUDMJgGVCasA>w;G`aJdH};UH_+B^VbVGSVaN^j#Pl;ABSa~bWa`jZ0mo#P<*>Oelt@j!5x%{OgGapwZ<QBBa4B682&7u4ml!=sZoDatS884jB+FX4MKMNKRxukURYqR!G$AT;mBT-uTxR>1E`KcztAsbl!4E&~7C$KQO*)W520RkGm9X&nTWvKP9t@4%Je6K`(EU2){ykRgQ{lniSb4xn_EGqu3R<GCyw4oD!8O5;z#>|ucw3AGD<nAdqj>E~!DpWx>(O_xDXD5tP5vYr-!GX_jGd^}0MigX%+tIG9Q}E#J?%=*f%jY;JN#!fM!V=Z&SQB0Bz=(p4*cyi!BR6|0oNuBW!f4({ZFuhC~kzN6B?qdOqxYTn&b~u16?n|WCAddiQ|(~rFIh7fOUs14mpLk15+PP8g?L$eKydSSE0AgrswA%>fKCTaalnQ)B;O;vIUe1g-o#?YS8YB4*+Q<{#D>awT6<no_ev5(YKANDmp~--r#<xR&*I#kr5LLAiYWAG7~JI8%^<l`A0I+_!Hfle(J^&v4BXn@7NzW67*(*Q02mIujxZugqv22H*qu=>l(WqILlF7?OkuP1o+HC;BWKkMDi#@T5Ygd!a1U^`&&WrTDm}CVfEjV`S0uUyGg}SvLNPz6{4@3=UDothXVMEdx1hwQkWy+*X0DLF+;uWzd&3*$-4OMzbrhMM7cKx`?lehco&7|aP021#a|5I@lL+jvMHVnAuTNb(O}Tfndyz@0BbD+DrUt;$1hgYvGq|^fln(s_`c+%S=T1(8^ltM;sa1YIcOID8i)SqMBN2r64ZS@vdcNtCO{ZgFD&8-;S|sTPKVaN7$y>-fPCCafCauu42x|ILIe{8yitA+w1U8>`A0e*T?(vq-H+|(l&+j2pX8jlpv~S(cgXiy6_YL+aBhrW(uIhf@u61$<k;(zo}Ja~|G46~%O(3C7f|U#jzH#++A{e34uq>^_(nqMsmvbmQHVMvh+8odgV5n;gq-Gh+T|jj1<l@nvjC`4BbnjEz2XU5jSr#8lveg^l}K#{$m?ls!-M3~@`;O4iqIWjH#aNDXFBGTTAl)R;3Anx2mp{CNHm@<=cOlyGI3D|R`!K$MuCDWXG-B^U^y~mez%-iIDBRH%x*^tyUlKlGuylu-?L~EjPb6Wso)aqJ2zbT-E7;;)o6uF`VJh`$52zQIg>WK_9@7>Mz5*;Mk0*nQj6a;uqCLTW8O|WzZ(M^+ce8b3#1AW_y!9DVBOpM8QW5@Wjwf~gu3tG?rxZ{Dc$?zk-9erCA!!9gKLD#r4I1AH_kzk-_i#MLSo#@L$nE&V!D?E!gSBrR0&(-zN~PUT)9yGLki3tJv*Bcf5Z1g5%h=gWUOF-c1Y0%R}hqCPCOfLLnw6wQ^lxo6GQ~lw(#v*7kl!8Dk6=VkhnB_YsZo2Y974aS}G6S8t>5)jAjUN(Tw)yOnkj4Bi*k0N(bjy%SP@bEr*SiCiNki<)#<$obFP-u2!!NZC_O%8c?W2R~s@2JD|l?UEB?m1xp0$+Z%1=l63?*QC+#~Lk25fEFij{*21#c?9@>8B9t;1g)*}5Ij9a*Ry9@qPPbY)B0C=Y4k;nOvXFxjLdUawejJlRr5XrwMWmg`8k&|lO`9sig*-a!xTGB(*42xwS;T?|3?phUxRn`hC@8H?7K|1G9!PTmpD%a>4*vN?1G$*BDLmL9+6KUB?M|oX=k9Uv4@4T(`YYz^)&ShKlzezSDzx)ld=yLG&kTpC16-G;Kni(_1IrJCp$Zi+vW0Xw&PpE1lB7)OXA>AC`UaAGeEZFka4q&v8GySfi@7o9rP@^xO@S9B7Q%xch(JC6TwQ)<-BB`(Ek3DP8a!DCtGE!qHmkbN&$ZN1MNur<LW{T9*!)Id#5o|8$z#O`_~U|FEtw6Nncyid<5b&_HVFCkG1IiCYyj(+2ud;=ls>`a*y2iPsx`4-EUQ_z__Y6R69lAxCj)wcJg2JW5diw46tm26QwQkI5}Q$6+%?MkXRGB{<xw}hN@2xCVj+pC9?xwjSbj{l|E?Zk`R>%aI6_>zKcBOK!=<>}hQwGbYjHhbg1e1);Up3PbX7yM^T2vQt7vGwHxpEvza;rAUD!+{taYY>5y(2#Y{w<tAc@&Y&4!L+tdN6t=I$qNiuU;dCP=7qxm`Na$;76H;)PF`ZazOyG&}&kB2;Y!k%$cUQMD7Jw{i{$WD4aZ6@UUekum!7%7jeHm;a^X;@F7)fLal~FEkan<JDZ(D2cG+ZIFClJJU@;WTM0mj5jF}JpMHwx*>9WtJ!U%(lbM3RXvDS!7lhzdxzcMDoDWircZkA5l6+05c!~LJo9yV((DqvP%u;^4G?OG`gOD62hgZ-5OxV17AFevkxwT8^II$vC};$;L#gg@GtY!fH?-Cuk_3^mk};xnf@64D5?q@I76f`S<nPiT{FEtZ{lqdx>T3&T%s~i*MAc?+WGNB4tNE&owwJyz&eb#@>fmYHoCJT%gQ6S#E@9i=HAA>>3Sd~iZPnplK8{S4+mN`=V1Spzfx8wkn~hAPDGJUrQ+F|M>fcpr3kM}1NgFy}4MI>C7+I(-+FtkPrU{KK0zK^hbFwTg1Tq_3Pv(?BNvALtBeuW4C9m1GQqluKM2rHhVWv|#@})yI%mS5Zb#$A&ImfeZr$9JG7MY4hwY)&bGJk*^khpmrKbtuo%0BFPzFo-ThNV1~k*=?T2z#xHPO8J4v~@~UfVTWUd#F?VN%$3FJ#%-=$RZ!?*|2TjE#=;d(e@qG=TEy*+~^*MW&>dMLuQ76oHSjah<@y^2IN*u>ZWj8!PFI{p*`3n`6fSXMof%94Kk-`@PKUWKa`@u%n+aEEQUcm35ItZL_XYgF;|Gufz)If{UU+9LLJ=68q;|7kDlE31qv|fHKravL$%R`5Yi#RM~XI*jj!+^Fglc^)G4G`!kY=uQH=<`io%chH!Ez0{Td+a8#>YjUGTozV52U5?Mk^}siyKCc}7Bz@g@{%W4MEFxVi3h&wVM2Sim@{b%IPW@dMrPkq;=VYT`9Z*0|Qz>*hoPSfre5J-0p;<mZFGDcXrQe)s?8W1~bZhW5w-f)Tu)fW||3BWKMe@_Zr^X{4>E7Rgu~R?pi>HfK(C*MtO8Hwad%X+Lt)9;O@Qz@5Y!(%}@s8vUO4eBM?q^HlIJ*AI>e$RFndLL(tx5AgSj&W)IlfT5bbxg$><O2g{J-7KqIO3C=@!Zy~65da?aPhR-3@~^J{Bx1eIaoQA;pul2Gm)Jo$O-AA~*1AqPjmgcs+(H0zD-s@Q+=#k#cQX(sk}2dDV~@5#)N;$#dm%N4|M`(L0BedVI37zXhnyCV048+}xdSQM9VH|&QLGM*ampUG<ZU*i-mZ1W*V5=RiE|n`TNdGvhrFsyccqa#R#y_aYlkZ`ic9DdouCo;mPTZU0-Y){EMwxNSp+~dQhQ`|C|*YaB=FBF&?6Hj1pYSID~Ve3`G(UVsuYJ{0+E1^ymi{l2)DTE=|)a{IutxidMG9lGWU?dLPFUqg%1v7^uWqEh#zdX@Td+Ac9!(7%;$HfAA-m$Eqas2c!*ONQrAR0^fkLKwPv84Z>Vqam0JlI_EQ>`Q~C$AA`}EWoQyAVLQ){~5kVW*VBfc^MX=VRV+|(S)bC_1S@NFqz5S5ac7s-&rv2=M*<qYH0l{$B0{bJm$k^)J4;(nYzY`Pq7R$D3p<|$DFH7cLK63z2UAdzy&!Qb=bjzP)$zC3ApEjjSozau@K<@_exP*U<3`8>k$b7$omtp65PCQDK*<TxntRt#EIz=yp$KuB?x4ygK{$Ossw-74F&_GHj@;N1-oRnKXvqqo-lv|Ix84a;Ixpnk&+~c_998GVxACr{$0hFTH6O9ee99m`#Pxji`PM8BoO6SBMAzqua6or|kd~IJOwRT=?*<Q_qk({3Fi0D8<sG0=+mGr~&edXr|Li32uye!qkd+^!FVznfdN}{6VtW3O(o&o<~{PkJ*Gyk-~1;86B)@U6|Vuev-nlfwLtM%+66`ZVO@t;bK7hXB`G(g2WSElgXFqWfiz##t%xm8?lKqVdks_JIYxhrBZ*`|;Z_{CylBC0tG7Uzz>#klLVz4X-6ui_J%ySt|?9U0+5CTlcH5f038@s{CwSYp&km1B23Ctl3ASR4*ePx;nV4{b^3Q?j=H_s<_jup|ffORr^6%Wxp2raQQ7Adg_CX!p(zXza-1w;#FeZ~UIv={3HwlG<)P*huy+>xNI(;(%N?PWo<QTd&VxcxR~HCDoe7lJ@y9K+i)V_)HU{VBEd@zbBe)aUoD13{p*2La%2DM<Gsy`Nm(I@67=vUu*PX6YI|Fn<JG?mzbu5^0!qXLPsdC#VUZq#r^nu64Ag(c!-2in>9-YDiRt#(3s-SphZ`y<=w|!SxB5QnP30oLcQ|8xv2boh9Y8&n2B)<luHBmhfFkxBFQ5G{$+!gHj7w*Zc#3`$DLhzsa5a10gHzNdgd}BSQBz?P-&0jt%shv_rdidAEF`~8ZQa_H6l8kI>fWms}3N|S?om)I^G2g$6OvltLSLZju*3kZi*vyd~UYkA-5arZHz&V6}iG4qZxS1XVSOUXX1*tqC9^E>EEk$NzvMoJLwm#FY(K_pb$5=1qVAQ;7*5L*R&k-fS8wejDhK2rNIl>&V>3SL`^JkA!CQxt`h&H;og=8XE@P@EX9kMG!<@U{QoDG=E}AwR5OBUk?}!Lv%Xl*vBP}XVpxR--g``(e2*q*vgy7XF^xcbth(XCy6{{pY$!qEr);7jL5~R6%n&=dt}Jl_T;lhKZ)UCrFfniT_e7D61@AGc70Ys~P@fqAHUscLev^yl`K<zbR1(|f4KQpE?!N;djtX%WAI%MjN)4d~Xl%@n3DjF;X`tP~&4C|0=#sWe4PV3mOm=oIjDmMST%KbEIdlSED?r&bQ$WhGq``W>o-4v%zq_yNr(-F$sjbOZFI;9d20?0C?!xb#NGM8GQg4##>!Nh1QE#j2@^JsDS?TftBo^Dx5&8b9W?8G&rN}p^iHrMe!lzaE9*pZqGO=+(Q`WrIulQ@=k}~<?O#CwqKg@b)>#3TYF(oXEd?cBsbbyEYG0Ta+DGS$cOr{T%WR@hT^Im#}3+9kkKguogrkS1U7Hm66ojbRDrpBk>8zjd$1_8LA<L#Rl0AHgp73qQiI9bvGn=bCgu((>y6ke8}T_Pq83Q`yNGJ&d$_EzBHbG8a@MY;-pnOgT|Q>n{5Nm>BEs!$pEbe88?8M^|u2E&eBRoK`*Y7I`df>3)Hp_>bKVi`pO=c{B+Y>D~HCpK5=eapfXQXbr%?SQw@R!7ezM1X<Dt05{h7|}@C<q}p!TQbv)3D9MPVaa#+AZ2(NQCdMuQyB!aEw+d<>6+DBs8(1J>fmPw%0vxVP08w7G&IOW&0AI*0e{80`X&PQq}nEIsBQqGxRA2V;$2)RN_SRJ-B5?})k4Ds3(av|USx(6*d}os*9X4GVgy4B&Hr{?TA!o!?sd^kBYC}CE>c)9ZEzHRtvxdDBcHw50OLGwN}<EN5GwBjLzg|7Mljn4<ILERkloR2>{0%vUHD~#VK)pmj|93|vdIXH*k5c6q({gGf9T2%f{MTrZSB;0n3mw6+Y($^8}qWEfy;z5v=j)>g3x6*Hnx)!Uc6uVEvAE(_+1d+{K=Z!>3KpmhMSZ@T(BU2Bn{%E6XD@aqJ6xzG_Tbtp{g6@I*RHBFPSzZ`X+T0?=NJ*+)xYTWBRRKYJPzFp8n#Lr<zo79T1hni||)y;Q?p*ND6tFuI`?L-N5BO45A^5Xs!}*ak$c*?zl5BdKg90%2R~`@r0~9MHJtSMLOZf+T)dh)v@JMJ(EZ7xZ;V^hn=XNl>(@n@}W=5STGZFDMHVBGioQd>bJ#C;8FAbwA_x+O-<xdjhe*BnwUP&jA@pZ1_%I1{3i%F!}NXyOUGgS`f;cL#gi6SQZRib6n*O!%O&dWw>LlAVuq+mrJ$qDtxrM+apDs~iAjF7TZ2%unOd_oG@rvO=V3XVhBRtObfCCpl9t+Mq4Gkv$suC0rh137ylOHFOb3dALf<D{`IOg)R)ij-BAXwgusDM5mkd!H4Izsr>re%)p8g3Me(UYozgvA4?v+{97$@2m4SFF=XGR$psT@cC4JqSoLh%*?swICo0zs586<+&~PE>eIs7Tck*_$&!TNfb%wEr7};Z5(oYC;x-11-HuF2(*W1tTV$Awb+}DEfesRB-@gyK&`oe?y9s_E+q=;9qV4%o&db2kK0uf_9XX@?f~3!F#I+e}11V6Rg!WdoMd2voC%YbYq0>Ew!sevXbB09fQ`h6lWur0LNi;AF#FP`B0&B!gXG9I3T4AeBy1L?I^V88{2mwP&fy@oX##zd#sisI8ng97HDV0)(AXlChzy@l2_>itFAdJ2VFe86qyhz9MQpkZ*253#q9)?Lg(KfP6!-IBg8mmUwqQcvO*wBpBNI&3#w=rc0bVHA_`8e*#z8~fnYs<@yHXhhb@7${>1Yq_dSZa1zNb9O2eRs|Eu9{tVkMX2hG=V09d)UCQN1H&bjNzv0IzFK_9Bk@rO+|LgEKy-$Gxg2|26J_6r5{z4ckcvHLa1=ex{&N!;$ao*W)IvadEiZzCOYzPUtq?<2}UmFT@E!fCV<B9-!D*{GkF->!#opKzjY2Kb;DdvUTh3E*FuSUd=H5o4PVHj(j7#l=VH!%f0Mo6+!3t_dy4SJ+^FSLuj>ho+q}__gJV1+{=Q<^x@FTK_qoIkWO0b%kktZ`4Fc5)5+I(%UKCCdz6~1s(2eKe@s_kQ2NL><n$YisiigxXffA%5TWwhOcnv|F^`)6*;VSn;H4+FWK)%ZOgxPhh9Fp7tdCE1xD(ycVfQFZA&t7@Xzik-kV{4MRm0`U3J^Ls2D4ONc;w$sue~yKrJM5lPa%ZIFs<Ssg^zP@4OUJFqAW+61Sv*g+9#Wy7XGPIonohLd^E4ZB~ILm0J!2fL<BF5mB@!C^8S4EeWUVlu;;NoWYr^qP}39pXQ=h5fAVOBhvdO^k9cS>_APRabUK2JTZ$@5Ap`&M_)_K7^$R5iR85`*AB&-)r>4=K5dkYVHI{f8UUs4Eqg;GUdlj(i!rphNK-9fLhl|DbJ+&%PQN={f80{W%|r2{tTvSr0K(ztstd^Z0AW`O=SYsmh50`?DsuAzBY>Jq_F74qf_E$R`?CtfB~N}7fQhqKmLR?t=mJg&tW59`I!6Y!p`z)a^U*r>zyBxcAb2Aa&2&5fFr$|G-y;)H;!~~H|5d622Epv;!!(o$xD6eNp*he9Hxp}qHYNe=G8QRTN~|UDm<T|U{5wMu0QmFei$gnXX~uI%d0|;(ryn8>+c>tjjN&qoab+s<cVM|HQzO^Xwvl^5FAD4i^jWaxRGF_h`x$?=-=4eQnIiLVxSdfyZnpzI0^sLRyr=hW#D2@d8JxD5>EI22$y3N)snv^6^x4?<tB_0fZ2G<fBTb^_KSiAdb~J6^5=jr_QHGUw`O@{oZA}F^f3i3a@?fx+?DX~U;*Lz_Me-!=ge=bCB!YvqBYPnvCzk^|)P=RGOv#l8C`Vw*+wgn0a^=M%XM-!V!XEJfkaf}41ajIf4#2W3sKcOT_<;G*8HJa6yPg(kXkxgQgU`vpFyI|_d#g~`YlxlK5ikWSY>d4HX^s-|^?R8Ss}!4gAC9@r7GinA2?U5lI(OWC)r16kZ8=mJxJPn>>DZT+Mr-DF{SNAj0LdVfJCuzgMg{^Sv*XZHUOP}#=Ai?~USy!%I)u$e=6O@acVQsO>XPJ*%ZD2^RjVwKmgRl7n0#udDyhP|bKc3Y<cM^&VhaSsEt_E`!C`D!U6u;M4zy4$t7j#9=m?C%AWZ_D@2(1AaZ*H^mFS|Zx6T_-ZRGK)S6gNn8e3P(rSt2uo*zcLdJW3>UU^U~68b@oGLNCTzd(IPZny6_?~T_qS#P4CK_k!<FzIE+6lk*8B%Y)iAzEIw3JHTQ5BWXBrhjRagB`qD_VOqCCJrNY?}E%IdeFQ(!}YojlE^HzmhfBPq$?Kfn%$H3;zI=oF|tq|+OC_tN0q5b%4{0xQYi7m!#&aPsp;j+kGJ&JoP%M2p-Ii=)>B<N7}K8<m@N0dQUFa%R{_QrlgQ|tWpvWeo2b)T)XPZ_^)+J6Ds?Uwd$A$ePvW-+Ac@RO5E6`p18=Ab(VUP703sm({@6zzFrJ@s^#Ei7oRt9P`lc&Tk2)|jGc&zn{{m7_P>}SXUPnFQ2gz(9`+i+YnNmtA(#oA}>sM6$1Wk|tp8%r(uDbM3Z*dl{5_<pIuKR7k?$?5W$w0hmw@r~}1|v6S9f6dzS^BhyVY1Ss1F2GYm*Q<H&B|auY!cK>z%YriNed&445APCq3z4Ko4!65KSu3;$LxHc#<;9)KUz6z?MU0d=8)Q6_owf>(*N9c`T9*_3k|I<L5aGk>CPHmRoyqne32J7y3_Z5?#jObnb2u_(?U8JB`+<cfRPjhmLo@!6#YW%VQjCVsZmY$q^TZ+7T>43Ny#owav%qZI(KzVy+thZujI%;@c)9INf~R;N1NQo<Kjvt>&nf=3xP0EJh+E+4ibl%Fq6ZuhmhlENo?$?N~C&|xn(w;gbb#T{0&YS-Ta>&Z!=hne&_8(buO~G+w{{q7<0AM!gt3JiB(7fB)|xh7_0){)b2W@sORvBgNl^H=KDWwJXcJ?O8<n340PNApL)lnGkLB9ECeEqi!0p*Li%ya6J=2v`20!$=_IOQFxkQ6u^yWPM5y|r1cAQX0s)Qk3z~iJQ^q2Tvl<35jb){V!!n$!rOTQ$RxZWjNEatF9F;awBM)Vla$&ZjV=7sYskXSeJ!Cb_NFa{Va9rgh##D7XK6y>kWjSlUY=jjUNCO@@ym)0_1^;aXB6m$B1}2SWZ@zYuy2*$LiQbC~rYt7L!YtG9HA*033+5Vb6~9}>L#|lIR6_#Ssq6eJB<#0YQ|Yk;K7>?zs;+D8=dQK4*}9#Py%GtWfZyfU^PdN+F#WsF9^2cpj?IMSQn|c$7K^2oMU5z1@;K;vQKWu683TA?;fdTvZlm{8*RP+U+jZ!$qlSvCqiUnLNo&Jk5F`{5422SrNSww%3<C87AQj?!j7{)zH<#1SBX6dR=f+Swf_jv<2J)z`HhckT7qa9WfepPVcwHJ(3J_7y<VXq4YXrUa79sSYBHRdWLv^#_g*c@9*$1MB8vh)KFA`0POijGVNyGJfUn{7HWf)}DL9}g)=_n(Jyt8_amT=kE%R!tx!>M0vuH2%Mr@x*zn!nHi3x=yL%0D=q$VmXC+JHO9?)gghzoKM{(LP)Mg8rQmd0u*4Wkpi<%*<*DO9bHdwM`Z-X-eM#GT_o-e-WTh;?Xue^lR{^e9s9+zK`-6BVS~wKB?$nVQm@~%q6Do8=jk_#CG(<blbq$OmwLCrs=y>G5Cf>ptY8!gAxlR7t7Ywx=tS$1^vs@or|-TJ<|wn--?>M-~{4d;B%)^ad^&9?3-cSY-hE!hszYD*ewTW2)_IVTP|p>L~xNMdR|L~*OSk7&ttPaKZMhwrV$o(m;@gMwu|-oFBK4LVu<z7%mtkv$|umTF(ag*KxubSc$i6w)vMJJpO72Z=$0rcK861l-QAzlrJ$RLkj$hVA&&DcDF!vqW5Ex5{8;zkUGzQ^Ea~PAf#7PM?to<R<^7S6qY86(aA+0L<(w74P)93>A0_qOoQZ~Cc;7kO`E$=%jg4I!z6{nh?TTNsABshXvwXujj||3CO5m7BK=e4>x(_x3&Q`Rk-wJ!68eQKqUaL4F(|>k+{Yu6Lo~lA~;8bpzp<#95Bt~fmXah`1N1wI$f2<o_{)qehaL*PK0Se89EE`zs)ffiO%r)B-W~}#@H+w-%Egg4#3dg`1RlFJB&4#e0L;5_J_o>88ULhu$P3{T~)h2Gve5l@3m+tu>99Z$e{jYe5<c<J+(#fR{#r15Jtp2MdDzszRWjg7{UlUetSs;($n$^dkbev4N2^CfMYZI-H2tm@9f29h8mI`q5+%2^}_|uD+^x;ik)~8K+;i>}hc|XhdJ*9V`h>L=4QVO8#^ZQR?8UPE&lUV4B+p<s+%Ny-+U-BRCo?(ggjNxS(H|A6TU4{Kl)@}&D&{OcK)N4u~x$XO69q6ir*>g9qqH4!Ov0%#3Dbn^Y0=~|kPu(4g&*j{5UHK!wjJabM$wWVu_PoQy-1~oJb)$87$#eh=7Gy_WnH&D@!P{;?{SL&5%(LJ!$<UPhEyYsQRX^u<c<El?Y7wC)i^!6U;ocJ~eea&kxgVjv@9#>QPGG%8c|kYeJYY$W$NjI1*B#SZ)_K1KmZb?_EuHGlc&m4LKomdla#5yYSg+@gwuX+7eW%!93gU%V$GaSuHIHyLQbtA^57~kmZ*()w5qz=ZwC;~EL5F=bm2KVAfaCNXU%J7Du?~5jM;_e8(Xkg}Lqx{?&pn<WosK4xGMzxTW|eb=zo)IdwVz_^o-i&)#$@wFJvQQ*I*2{kN$i|_HB<1!8k_bV##tVTeGFA*chczP*Kd&;$}Wsm7!?l}bUhbl^L#bchxovHfzSeJpoeXo@geK@Ak&PQ?zsU5FM9|h+;wgR>u9|;ab7fCFu*+8)=?ohb<Z8lgDXA3|J3iHw>J_)Y6<=Kp9L5{vEDB|A#nW6>{_#=uR=I?-H-M*h5Jw`&~;A%ZPnTc!X1}t{OcoZ{OTIM<Ce0u6f-g&N7a%c&^kY6ys`IxbCoi6An%H+&B7?KHjy}M^P)%0XM(A`&bwmCOd%m$p~2P&n@VDbu<)|zq=SZc68LBm+s8f|L?Ho|eU`2z>?&BKR`;}R*ow*9B?JfuFVNqDnXoaTM$)|lMDg3*7$5KYMy8$2T_D@YjwA>}A~@mk4cPtH!O!GDfuJDFb=&f!+hxe%s58`+CpG}0(GhY304G`2$CA9CJFRpu^P;oAgV^+bEzfjdJa4OHb%~vy{PGpRMF{lJaa?jvXQV)vH#l?Z<VCfZW;e-8!D$Y(L77yoe(Y;?zcaJ&9xpP^Y39Xh>BGt@2wTwhrwQW4^mmFeYrf&9|2^3B(>4qb0u6C9y4^Nv_$?PD3A6;an3t1{$5^cly<iw%#u&H8t}G1XSp^QC(~F8446?6a`n7A*qNFfc%ZdimERxw%6Xt!oEy2B@_wxk~UU@kGa={y&<jq)@m0@5ib^1nc1+{mGOXP(4kUi<-%Im-XGvRT#1ieg6$R<F0n3lhHkq=IyT<NorX<?=NqM+4y5t@O1%Zz7CD{1YS^CcS;QimnXCEaKQS-=NX-RUsI#qrNsWVZde-#OwDo5I7~N@gG$6u+al+N2V)OX%O22R@Sl8)8|W-GiKpz%GZ2a7y8qE48z6a$MCf96I-havMX^TpDKwRPCk*DbXZX1bYhQf@X0Q!s#;)Z_>DHRyONwmO%gQy4(BQ;bs#XeUFiAGoE4LNI!G?6lNO{_}<A<e^ns?V=c<_g#2fbsEMvvswBDV=;9$V^0d|Fk$JYgRfJBi@5<SBu*=RupbVut`3e@)R$@!=o1;JpS(7G0<uEV{O1pp<Di!P|T*31VHR*B(1y{Mt_At>XrD!F=BW#!A@U{hgZSzg4K9{v>Lj@J+GjZ3|Vc=Qwc_?>TwuARE8s-3V5}T;n5E(+rK%aTC-onW(q;ppyu4u!NhyDGsJy<LS@O+V*F4-x3BQU#DMH)F6$y$2#@t+lf$L)G%UKZ?Ge;ke$N&VMmRx|VhTs0T3{0$Aw;v@C0eE(>5Sh#_=VqyEzG(qfzxC35CM3U)IrUlU^L`1}Jx~7&RMmSRM2Rt1;y8TmbSA3->_t3vV$Z`lxZ7)Ya(g8o<btyE#6p7bFvNq@e9l$L#s<bEI8~Tg}V2i8KO;Rog9L;|Z(h3eZE(ezw&Z<ylKFq`@pMuAWd>>@1T9bcBVl5Q3A!0xuX_22&nC1h$vp^zB4;)xNsbFW7#(8o|2vP1hp+W~@GO34;{q}^}Sc$E+d758y-}l#&2e;F001o&B#(}5koxyLISb^L|PEs6JjJ0(j;2(jgzT7~(?~q8|f=aQa!v(b3ni)5;*M|L0PZ4NW#tmvf5lAd@1o8$-5iqS%MdZjc1_69!5a4SsE9>%iF={*A6C&446?`&=(lh+{)LqfiOGryMqaL*?ddR3pnXI9lwypaFzI+18{$G()?0uUec_dg>8ZpkMW(4U3BQ3b$q4rbAX*>5Ij}bk*5yPn^o3){BuUZ-=+`A6qRRpDa7&iBw8s$Ho!uGS2MFWN0(w2rOB83;!K<+aeGcXwn6rr0+XUYt5nL$oAkhf08o(6+qEZZFso^z+!gli7tdeUN!G8RTs$&m{sK+k=`p2u^gtaaf{bXwW{;S5l(169;QOA)!CU>9f);HtFoq;)~*C}E(j^~5cd>IBSluVqC_K3})b6EM*cRU)8t{q@^GC$pm-drS^XGzE*K^eJ9-$wHJgt&SZvM{an&K+N)}3r*g(uFs{~ZL?S$uFJ_<m#9RP?6(B`v1cyZ4B<6eY&oK2i1<M+$b2YWsST>8$bj}?0`~b#7b*E0*Qxel*nTAM_(UWWkaz4gIwC6z&SDJY*A=oTL#qXS5ICy~gwAjVE16<mW?Rb+QpfV9&?TL{?7@sZgin5u_`GqbDu>Px-E$8Lo&p6JQ&N*hK@=1@92)QK{|@_$c59UJFmp1b@zRA<Y@FmZOv&=7CfEttMbr&oh)^)0JX<M{`rg9WF$)x4&qnMPUH9)&BylSmV(GZtVHCvSXa#g&xjnQ->^AwEqARQ*LKO|++?_UPD%>f$q?l1oH>DHI1`SVO?>I_m$zO&?(}*Gr@kbj>6cgK|Q!9vZlVX3!ExU9<qq%Xl3n2uOJUn}Ma6Rz@8rDx5-Fq81*$%BQ>Tbxlgstk_utaX0j^0yO1sZcGiVxH^b6M&06^A{uagxgMR$d9^tryN^BFHeswJ})i0y21^p9|e3Jas|JzMc!BM?8|;zf@oWN|WW#g8K++R^?(kJK*et+5r#`D3bVNUk1kJwQg1f-3S`Z#cavIEbT(NgnL}<X7)}FJJImiKw5^amlD%!Xfxc<$I7k(0Ui0}*wj80`XwmFd9TbL0ZCEtN?d*#WUlH$8_040qS$rbOss;7!o=-e&K$)@AZZ$dB6*^th-!ZjMgp2DUhrb1rs%BQgSP$WP%Z-G^P4(%HHfYsVU}Innm#oydw629aJ6YuO;$O9@`w$Ys$7XFZcvDMCj=vQ%-J{*-Fz0=6EUp0bZpN+m(UvY6ojCKiu8P`vZqzDWRdC!g2M@nBn;@k9ZTNRPdK@>4d9JF_E)rLO=|MN@rw?*!>MoisSh*P6}-oXjn8KN?2@+Gpj72@G?8}Z*L?z2u}fxHcU|+3X*%oCcv$1;F0iuND^=~z?AbO~B_ZbM0?BlnWn`+cr7<qW<^$U4^=yaxZmEqiCngw;c=iToSz(&=*uD%%pc(JKXrAheV`Vx-B}MJnww5Lji#=Xh1YI9z?@ov2^M>R)pKp%o0?Q2#sbrqPNTA%2kl}P%Z{YXu2OxJ>;DL?0ui*lc==#zfetb&~R9kSJfCdI0nX4%dPU|f%GG#GVw6e5OmCNgEaHRbx_vT#!F!_+<rYuV)fDHMK8tqzp8}E{?cYxg4l7~EH-+e{b%9Gfi9m2r!g7WMIQoPeLc4aIC7$y~j24$F408jYBU6^0MA8>8JwK(Or*-w+swGr(oX0*VuoYV|o2Z_bTe2sl4Vc6vMbBaBSNX@p%Gc<~QfH&UP7@#<RQ?9f+`m{#sj5>$d_v)<%7WU0-X}6t90bIQlpgaxElIQJ*n00A;s;Oa)DWSS`saY^_l8cy!`%8jOp)t*a!ce342JY<SB91?TZ?CWM3j3VPZ}38te+*Y162vGZ8qns4^z84ekZ_eHiQwtKkp^@Yvlx=#Xx5tP{j3=;!g-iBfwbYfsI`|hsxO&r@}})Ip%p+DY$tl0mNvcnRtTZD^d-iKh;d}s7Xl#>ETN{(Q80jh^M>2BmF+ziRtI4$<%2oh2zBT4@Xu>Kg1qB4il1>NA<oYE=)hrXwU%}|;Spl*z{ytQYP8(ydXZ6FMC@_76Un^xAdJ>^5u4k?_+a}_`A#{j4Ps>>e6jf2v17%5wNF^=Y(01Fc}occw0k9JHZ9hjfQW|@$0u()NNyHU0h}}~L5byJ|L;`u%SX2alN7L)Uoe#FcE&hLcBs*<mB4G{?HTf8^L!aQH+HwI$Y=llsA-e+EGr1RLCa#$Y=>VUysjaIBW4q^NIaOHNhzWsF3-Dy)CHy(tJHUQ2Nevyk$U=^`;PH;Qco<=A%mnILe@|>JcjCV@$`K3EuBh7y4<;KtfC4<ZR{UJx$fA6X`m$MDp_2b0-EfMCpsXFC>;P$0-XvE4Im68%$7I!kG=vrN{x|huhDva@bq=}pS|}sH@Zb8nNmtAQp+9ro(uv35?~dYX98pbWCFR|?v!y^clDpGLjo8lgD(9=|EqDwuM!Z_U20P-SH`TFW|`>HGwfsnx?TSR8yPxK5}R|+!ugIx9h7~whAa6hXACoHGyL0FGRpP;Bw|LfT#xyK)R#BCH8)-cW)G!fepSh}22JhE&{sFBrLlQEJDFr9Q9M-RV^m|$9oikch?M2Tu&PZ^D7|ML-!{5^#o1Gp8R6i-K{ZE)GRKl5BXep}`_ydAMygEKAFQeQBy6XLprU9HJisJJ8+Ed$8ia3dpK(oZ`5IFcxKjY=jCQu8W6W>5#+JS7<#>&mgTpg5)V2HKfd+7!*@Ff+orjySSRYOEv7EF_0sNbwUkXalyGeRAgnO)WnXY2*r25OsFxs>7k2hQ=1<FO2q)&G=u(G8dtvo_HFHoW#HWUWrxL6H1Z*v=0W7f%h@%m@>(w({C2Z!1$^|9q&hKwNW@|T5|V?m(;xoH#-rIcr?x-m)dcuHY>Tv!?mWx4oR*uk<eEKUR$76;=4F)VlidA54XrAZv6?@qQ+NB0_?JU6#(O9wO`FAxVB2Na`mYezxwo72qa(BwVSHvW*?LC_#zu3jhI+;hXr5S!`y;6Uv+=RmD*xl|hphy$`9lxmc=qJU`Q%>!RbJ#u&q%*b%f$lzCWhoQb5jE)Q4yNs2Woy0`9hL2Y#Kgert*F+^T;a;j-&ZQh7&-Pa8iF+p1+EgAaTwv7)93Jd=EaSjtlzrJ^vy-?f8Bo$J630m=LvX?d#qr_>eSLBgTSX+B1%?Idg9UB3nl-UMLk=v;1?11v$J*-ps5S^{J|RzgNO%wtyVc_M?mLWTCrw<UMTY7|)i)6ji>eMBi;QXd$+iPd*ZV!Sg`PmlSZn^|QcJdKl~pN|)M0sCTQ*x;<R%l%l%fZ{{AOhJjJgXgVzWVbpJUu|8$VqB4vwcEjUs-Q+q{V!D<4Upx^^aGs2Sc>zWV!+V|DT8+B)Pk)qFUknN!okb6~mU=-t^n`9>dOe%70zTz<>mHeG(r&qmO>m$kW9eUv5DW_=s{SoxUuBRRf4@80oWd(Gd<p4@U>KF{OOL_9#5K3UgCA#C$T0z+BKUhyeyTQcL;&t|h(b<BPp2K0kBFz@wtH*XoWsA1FY$?+@eW;=Ck8>UK}4W6jHn5<a?rc28WG(Zh+%(zWwf*!Qp+|J|HNxn~eHtJaFL+3xc`lK7Pi@r78?q-yX{Zc}NNJ3(SYNkuqicpsdTR|s~LLX2#64p5pY@&h!6B*MI@JNt^dnRqFQ@VamS<2~Mnz;0^=O#BP{edJ29_>p~vSy|eUs6{$(vKkB$LUH6DX;VMnvC(nO?qWWa*>1F<-Nz=Jj8MG$;QGoJ(AU#rDF;y(+-G?s0X@L`B|lxKaXR$$gEk{92_n_n>ERj<1tspaUuy4jD$-}kWda?Z#axI4mVUo)ig3Bl8p`!85=ZE1H_r&Sbzb+aXO%g`t)R)IuWQ(IU^EcB{vMm1!^?Za5N%Nnu<kf7=+kpK$dDO7Az>G4+cCyJU31whax26PJ|H(R&?$(@@fXm5Qj+@5RY8^fx*k5gXnlLiM{L8_O3RUUTQOQYtXaz`c0M28Oq7rxZ-N#igUG{JGK$2B|4|HxrbiW87`_m_O3cr{jPfc%WQPg7<VJSjb%4mH~q4enGRL!FRJrr(YkD2mpz7x)nm5b`PgmZMjQ<YOvt9<(NsHT6CnHAuyW;D3OePI51WvPGVY02d3DG!a|UPZxNd&-XKI&4SlGRDKv(7w)T1(H?fPJpFXhd9BuzBJHe5k>nbHR7tE*d8ZD$yReCy-G%}6H0_Kf><&1!2<8_o2Ax+LyOi>9U1HzH)9U3MFA1FI)vW!j-6$gIlyt<&*=(RlvLP=HA+mB<E(QWkywkJ!hd!CcmEYZRE-%(I#8Y7`j}ZJdS?*w#taWq)Sx+oe-!*B9r^!hpvi$RpQ&np&rOy}Q$DYIAe<lMpi}|EfNd3FOf4^sU!Tbb_Lm9?9J_y=i}WA@{htx1FrS-MY^|s5$gMdFa>OrPPZ1-U)#w4tgDnyA&hAfB^#r)j<QQP$m@=C{$2rG$SO0?x})b$ArjQtAVD10)rJ4HWEN*AQ`AYO{L<f3WTMimWP7}i>YF90itomsVGV1LPd2jV1NclLIHiYYju}R**BdD(!|7L(G~*36p2I%_~e|LA5VXt%J}j1bSylidgjCDz8Yw9J!sr&!1;(sq6mf7C*`I#I(fHt{`!V<HdNVe^5gXP(I{7XO!+T+waO;?u~k8}RoS9EqfnmZy4pk!Zs!ktmZj*@tENU2)XbbGJ#qG0C!BQ!b&NMS6C4^B$5CdJ+NMi&iQV(r)%RiimL~qVtM2p><P!vaPyA2s(<XJ>c#$5ye3uYM!T>NR5g-Qu3OE}Z8C39*M3BLtfF+SQP6X;g;e!CJ9XK2Z)dK}Hs377*xL6PzL=dUq0t%b}Iy5Y(i$hTgJRBQ16vc5A$HM>;P6Tt|a9rR9iDHzFO9oAc0162SsI_$_6o3E$0$5C#kPZky*`o3@J@lRHFOsB5#Ls(vw6Qjcs?Lw({^^5ThV8-Zu`yd!RZn)l&tG%N9|x&Z&Zg~Le|z0ovVE8}opF;sY46=gA9bAB45KrZRU?Y-v(bLW%q&IiHIu7TU9oF+a%<`owYJ^Px-FZG8aIQ#H`Ov^ql8WHFiKrEaQCv+fEpaufuRBb3TW6=eWsf-Dn~*tA<hNIfwFlw%ecEWf45-){*^=|h;M@Y-eXS6$<@<cZBf0ua<auD*^Ir3c;*b>v;Nlg-&}Z>IC9o7Q#|BS^u<kUhOA=gkRc*M3YHNjMMQI-Op=SbCFzl#)t0IZGu)}0T+#+zp8fWspJ0`MY5H5v&TMvV-D0NSkn2yb@zQ0bq<k9H<EzTru}y7Ut8ai{IE_XVC~6tDe5g6xlGGxs{`yEyf})Llik3l7kdAIzMWanipjo|I#ZqmWrI`t=mcRoOahaI7oUFiBfti4lYJq^Lrp!(%#m(XoId_5hi6%4@XQ_=7Jq=meJv+NIZ+)Dco{w8~@1EUtYtP1UHVL9GH2okU$ilt2<UGb5*o<{K7MUQ+f??4>KB6arqIK-8Xh9`b=A1Y62UN{}_MCIA>C)ZXDbvQybIx3MJ$}ELb4&Gh73s8~j=ei;_8!aCgkXV#W6G@5))<wI1w()0lj&WyodK*wR?Kw85%dBRQ2-PUkB!9ffIuJ;^`z7I0f+bV-l0+9{lxA9cDsIWM@zmH$@~2z`}<i-fw6vP3D;JN!}<M0UCR~CK<RM=8oVr*YhVBeeM8nY5Bx>0c3SB?ygDYD0jO?&TtaywS<K@U<6;VgBCyS!UC?lQX`W3LZ6obT842FH^kwp-778LbBb{~1t01u{{%q6!g94sZehoA<k`1ucLT!~BIN^2SKOZ=efZTbn4_htwf&Zhbq<aaxK*$?P-+<w&Z@wP<tP~yOM=6%pjC9m(Jbb#V8D)pHmfuH##$BKmw}4nbVr5Yy-=tIO6R}mKAhe1Jid!^(1Vs2KfTVIJk?@MKNxExUUr?BHRSgZbxjNS9uXfQZXULX9W2W-uC}A|7k$~GdE1Z*4hA4O2UKcW-vERTs7a#JH%Z^x3gMoJVpP?V_{%J~4NrrbL_&((x#DmrAcWpt|Js6xT_-b0eJ=@V_Xo6Lw-d_EbmIZ_?g(JN=q6kFeZy;iIwj=*Kd<0gYTs#}Jff%)>wUrmNR4cIW$j32oU{>LQA_Bwr4cFmc&wOWT#3hOp#-;K06Q3`hd4DDYjc4&k7ehw_Sb?huP#r840kUauRr%t$*sI8A>-<BfJyni^-M(|byBKbR-&JQOVnbpmtCPz1k%RkNrJxU$zFK(t1(YwQ))>Y!vd2AWj_CUaw~Z8SUZrvl>z}XuuR}UIeMqRGm}?6RR(7vt<@t=>rK^>UWCsDHjQ+{q0_b%%$}f1om&&)uVYoH$p$ibqs;Ca{Y%&Pw;|{@50Bt<w562*S7v6dT?!d(@1Y|Zi#;nR?gly0j4Xg?N=NOIrW7l&W=3lv1QP!_bF+6umsl>Ud8_fcU5~G`$!Cb&=oqO>C2ZoU>F+?aQs#p}$n7!1B`g5z&4p*ax+lD6C(hBC{{)w<$O_iWz!gP|m7Vqda+sh76po|yb5OT(ODR+T#4+|ygx!KUJU$O}cM*c?SxIcp6KAyHZ7+m*c^DH$}&t=uJSoR%pQ`rY@?Dmy^X-EQiBrkFQk0zD-sB<S8eCQNOCRqU-c_+dOhSL6usAukuxR^%b)~(@3r%6>rQ8Lw}uU#zk_yC2H2=uTrX`HV~;~Q1dZKrp{jorvZ$SQL023=&$&rQ{nZ$~=f8p@oBi(f$>>{5xet7_e00Hi>m9{Gm#t~c)xO$SYq6|`<f-Lybt!2Rq1QCPu1Jqi?yF6#$e1fb1<osq%vR`~sYF^Bv)b+T=kMC@AS7RV<=(si4UZbiF^1nw7*ijsvw!98~vsPR!BIL-0E;I6AU!Oh)N@ikI*omv%>VLt?-ZIna2O<0$*fZ{t+a2l9&^^gp08>1O~ErUGFyGdDLY4wLk3GlGI-P{F#Ee~L>{Qxl3kJ!^b@0~Jgce@0tup%a8!u2{ypmHaMY@O}o;p`6GqW+rvM(2&Byv-7gB5qOgSy%>B_5fKc)?IMWHv|flD;>eGqwevPwv0wNeLesJlr!uKQja(&<f4&kLG$dr=h*An1+>IuM}ZOLp%dyy()gsXCvdCw0)>Plsn)+DBvnv+X=1)CJ)O5N{+OYvkM%{mM}n)uqD4}W0i=fg2c9=2`uqD$W2Ig?W_kK*@FL<MGqXJeFJRv&#tCFdAmSWIQgr+nf4u}+Efxd%D$d|^k77Sn7xN{_czufgCbKg0TyE+XpF%!oxz{f<iI57jm64v<<{PsVpF?=deKO&K6b1PM1J<qdW#Lz8`U6E)k<!`(5LfZXaWc-dJ&>hXO{66)^S7)iDk&AM?*B1dCiuu<pVwVenh44PlwEoe+Bl}g9&Gi?0gM+ZB0iDmTnI(oCGzGtQFGo9eMVRiHh9Gi!?0GiI;%g9$ejPl9g|u0$3dj5u4l^tl|LK?o38H^CVREP0v3%T0(l9JtS%pBKE-8j#*?t~5X|{to_rlDFGIetnyT+9agpinZ)x>+iGGtuPe=n;Hum~kVcMo0<!HZj8Hab$$KfgwBm*dUU|ZW;<1gnxbY&jIxtn6t*=&AD%FPHhC2q`72;oh>G(Zlv+wWsoFMwE_ub#9wW+TsJFSe&FIa6;2p2KNf(jg2?SKjs@(6LdAYZFhheXBG9YS=?jFXn_yULy#n%XjZFJ23m6b?*@tv`3{k?k^yL`UIGq(<U9$b?r}0EHoJkgqFh?ruhkczyQVIr~Kv+AqY_@X_NM?`8YBPs1bDbz4MztcO7`lL~w_Krz7x<yDT1trD4LkH=Ef#|Eze3SO7o8Jv-cxCiw_o=QZnS+-oiSDwgb?QHCM%hR-dhq72(P&^0fL=YaMuY7Xy&!CKzj?UW*u%JN(Z+rXe5XqlSsL<M6=;GhF1v@*ic^{_$*)UV|~gACHP3_8$})gZ;9Kxqm(&{d|QyF+x~G<^_566x67UMGY6KT{5qjx;oOOj&u;s@0daY#Dt;yIJKk6OIf)mU0~-j#9b{k<CBUv(c#8AEB|%HL-v8-Zjczb&aybTM}f)a!M2kMDz!?7$uPp|HV7I%Cl#b@qqb^GS8+6+C+|Jx+mBa{YxlpG|d6sjTYfNaLto=Rwn!6XXW00yEN{XAA3fkLO$*C*wEs@DASYZ4p_X2O}1Di<2}~X3Wj?e__%=)3N-yPpfX4RWSR7L>SXhGUeX{*y~*$dcF(ZX1p;$HG^HhtkPB<+OyVYZkPM7`S!^Pw<v#s7fIEkXZNs<S`+F%22^;%~7F*kNi$951bFdxGzfDFge6~i07liv}1EVG&*@a~|=+&AKF#>4PAXO+AZ;??ebyb7AvW_$hgre_q4v!>no0R|kSSDr={qd%Up!|p{IXvXOo7Blp^t3XTh8v_%Q{QC30Zk~9)OZ*gTww5g-7cW=du!;+;VZJfXprhbB@!}r=5CO;QHg?j!>KjqoglibPC>Vn<F|Q)q6%Dr*w4@l*LSDz$^pZ7rtD-e0j~I1FEp{FGv4NO$<J}c!<FH0Qm+L~%Exz*+9oeUS~4XW14bSUDfrSW0yTxoaU+3Kd+`Ot_mi2h5JjHH;Tb3hLvBFb+05T%$|?QW91)}seQ|(T|0hYcZCG{G;IFDa-0Bu014id7qD|P!P@vXj$XXDZC-3JS|A$>MNed~%0NDYy6{TBtL8p3a=7k=6kw?p<qe0{+rcW?A3Q_?g1Fn5EkpW%TkBBhSeoa};QSsnFpusdE^{-f{2F3Ezf=1kXLk%NTo+>*YPF(+EynGl&oA8m#wGOPe=5KDr`H!gpPGi;=MG9SpZ5Vj!<xT`3&uM{+$rnHYJ|^FI&@+YYL1#?4&S0PLNZ8R#l{6c(Rs~Q9;0>0J3OFY6v=ZK&uSS%%+a={dUlW=czdStdT=+QxRiX`{Zq;w{*O;M7Rx*dyWe!lK<qwk}#Ja(M%B12ag3$y}&g&P|swq&McHm)(XV|bczJOj+@dT`J_t8`8ax)%-XkO}v*K`7?SJpD-K(ldK4|ddN;=0sAjTzi~SPtM_luvdW&H1@E2$ca4?f((r#Q22=PC7(aAy@zc@FCdhaT<!o^?Uy5n*svevO)howpuxEa9@s5FX~K-T>9=Y0HD-Z0gWTL2E03GwjV$h=HNORL<9YLh}H6ot6TdEjkTuW6@Hu%)#4l(3AIXYsI5rd3;x##B}AZ}UR!&#<~3X!5?~Sctd9*?+<Jsg+<-oSOM^zRl=pxpg{J|epGK?*4vwk=!Z6XIR`?RWf51!ZEr`dW!$GK@Bo(5g%GeeV)IlzvrKP!E3RRGI{W9@>|8{)eXC^W`iJmQFMD|TUpefbp1a1f<Q^;8%SjM<{lhGc_FJb&gBC^^+8sw({E)WFPI$3Synm7KNSmS^mZ4=-+T6lTQ(~8b!b04qBK<m1|+a<d_oD=|<d#t1cWZo#J>_k4M41jPMR@fIgqmtiL01w&aSf_?pG#8BZ35y~e3%3_mz=gl~VBkVZddx@;mvIjoU69}WW<ZAtQ(SaA8|>~4amRMHai$hxkKEo^sVrG#-_pm0jw7&SuMqU>W+8n7vakFIIf#my*Wieg4|db#vAB(UXF+!RWQN*maDNzuGXN@Uj5(y2??0F$AA}o@1iq?VSY|WoGKNshSMpBaBm@7Iuu+q-@vqEj_*ii*v%r;F|C`cb{|2E=15}Zt@y`}K@X|jm5uuJKJ>^WR{5_R>ZaXGe;m%)qD0kyM?$wNfi-ZBh0<AmF7PQoL0z0Vx1+V+@H!=?koTxY$ehx8IyY-KqaZJ2nfs4cBs4Wa4hm5aR`m({ApJYlJKYjs8%3%!e=PjTa{8=+Jm=&;NPm_xYV3TCr76k`_QFu<Gg^X(rq7F6`RO1<BfcozZf)$8$if%FbGtJ06-n+clfmV952HwBjSxk=G77a&x(hDutijWu%A1yL6QXAzLL<Ms@d3T_#!Qaz5F1Lq_?E0aPB{r|Jw^zz4TGl4<%_I0@0yrBUE*je;!H?6D!V`phD3IXyX<0=4Oy;LcW)zSa{VYhq(-zh}th*bEO4nY9PD+0IjAWnm2la#M9%C$58HFl$^3XVjO!%9p2vsL<nI%AQXW)ZZ{iTc@<K`}v@0?>rI*eQVZT}`U9#HPBt48xUp6tOPf<7eeP7=6yRJmsy;xt4h`v;U&es2rv9B_g=-1(pa&4%ei#3EweV2`5DHUya&38%D#XY~0J20s@8bOfeS&Kd%-{Iv-%KeEEm*HjNjV#E?k25k+!lMr!9UN@nM2tjTZCVY6>bTE27aPtV@6UunIA%hty{{eUEwf&Ia@EY|ZywGTr6Z&w5yJz~%{GaR(4_<>YWuoUV8-S6LH9QxH6IE)G2m}QL;x2p+?R5+Xi)-)r{HoE(dn~N;e3>Z6=1A`O`r+zjN3FmxT)sNUxj>!0`P6-dcE%Wj)G6Vi?z+qfffB-1f;hX%ip_7>{<zVUVjQrKrtekBu4BrPc@p37H)aF*b(jg+LU$UZNKLO*!S1kTgNnJP588{G5ueV4$izF@nCy4-)0vObSSuFyxw#%{AE7FRTQzWgN9aOs`3iGb?iDxH7~Meg(1-)(+A|9@w-Z*(EIKX&TvkgP$^hV>ay9^+w;L8%Pv@@c#S^%PN94i1f)9MUzPiDhh4Xc#e63e=kD{iJtLBX22Ra<-UL~Gp2~}Z9ZMEs@!1j??sp6|%pKJCPsD-LRSkpsyvSButFEdp=V2I_9hD?1)C`bbtV`h%^s97=u(iwmhyR&#v(<6zfS*$3?*1K-K!P0mKSRCTmN4|%z?ewM+Qxw_rE-wLKJjb*pA2bmb;s|9B6tx(8r;`y`@AkIoEt7Qyr6uTJO@(K;99>>&eh9rDe&xcsIKw#6lw&zKP@*w=WX>VLCm&O6avX{&q*JfcHL5qoh6gi4SL><(yJm1l4204R?9N{~)9f9>KWfE(VN%XVB@VXZc97DY%ajbNeHr>vo+pz5?Vl0jjrk)b3%zAwZ;h#D$>J5|B|gOmGC5}aQ0x@X=B0*v;<wfP_IwU(n^mT~y;+@v#kV;r<%JzreR$*!j3Y)~Tb2U@K$sctRiy^<YKfJzz&h_SegFe^yyleKJ<3Ap`&MDGO!a@5G@nx%`r5qevn!AyabQ8wPgRWVf(T~|D3L$s{h<Laf$EIyn{=(RUmO8Pwfmzx;FO1{6TB;3arZ{e#_R^`ar#~&4Ro|U*^zmB!(0P8Uj}>N$1&I`WdQT$q_aPgR5>mTaH}xf{8=H<jNlv0L3F6uT?f;{V|o?oj^_@QjwMXP6=gd)+$Acgp$#wVTe28lK|6<0z?SYJkSBqR{cYksE3rS_<~KU^A@(z^?@J6Y!G{eT0OhCf8sa}Y={3N2Xsh9dy&q;4ICx&ea35x0$J(^P#<GUdphP-x0asQkukEW!xrEuoMCh(t3u|J^jfT*O2QT1n3?ST!^<<Rlcpk#&HEuS`vA=oL-yLaaxxYm@6Dg@+QYljZd!Em_8z2-6a{V^f2>FDziY!Xs6CbCl;bL((3eN-noh}!iID=GdV608ap<2=6dJb2PTbt1uGMxBBH`tK~Jf5bIPAC6EYbh9VU;8ZT0*(H*1)^?q8pOo|!8l*h^1^UCOUQ+?Y<QqQpsJ>pp0~t2Y~KeQWR)1NLS{>V>$J0f&zEw0MsyF5z7m)NrN^rAe_SKj-n9d`ShBuYE$r#zuB}oQs!+<MfwUegln?RCT+Q|mv%Q<iy+mlB_G@a_D0Q*!dDso9j`1#9A_D}#H#gFqLSF!{aD@jX>y`NW<spSliKqbw+xeSU=N(nZa9YxmH9;?|*nz<2K;_#d5ylHukK~kCp<qbm;t%|n)J*yDq*0x{0qKWoWPDbNI<!5Wz@Cf|K?c}#!*RtJTNxYOqG&w_WR`p}6gX05vBUQuu`|yy!m2U_7UEF1+md5@qJlK6R`l`|zfseM5YOtIuC^W*ds=wdyG8c%I{lS@BQbG$4XGDCn+#zZoS_kt2Mh=xHs-)7VbS!Wz6#5v6CpZXf>fz%?4>6X9K&xIz?g%4<XaJsBz(1UN1K#(;OZHY-;qFK1i4d|ko<xsz8FCNyHllY+{1Ci+S@5Ia^Tz;f#u5}5;I`)8LB1;C3uF^QYqrCr}#<QI`|`|wX_AYSVtlZ+X*of;V?ldDnib@``Zx9i?7C{M7&AeN5|C8_UzBI@ca9iX-z@TnbJlQP?Agqeiyx{SeS!Dg;}Juteun%K8<QNx%Hfm3DFW-ic0fx%WEaex5>DGlj`Kp6L^eqJjrKul!gF^Bg4Wih?ks*y@ckmodw5V{+F+g0k7t(r!C{oAphw=e&$Nd1W8u{J)xi13QQ-|ec<^r5Ak|`2sX$QaNWM#o875x@>-F=>UX=jlKK1KDqPtOw_s{86eIqnUMcPq?I`N$<?$`OT06be-0D5Oa6kZ#zn6Snw$mZ&;k<9r5k0Yf&6~n~i!QIO-t0SdMPW<rfWWZJY*k(YLh_P%G9&+yVj&|stjgq<?@@n>HSH{@Lqd@IctM%rMMmDV5V4ke!Yn+rel8yvfWj@PGLm{6iIVYqqZ_MTbRm(tWigC*Bs323(4>Ji#bTJTCFl`jr(ey*W2891gGe0^q+LEe&7`8hcCjp@53G=SGWR6&<9j+CFWQ#rb?8_Go@i=*%o?)yU!aro-JhrAc`r~YJ2tqGPRi>c6S-nmA2UY590UaqwGHo$Sx})s4z?);v}>>}%b&`nuFnrUF+M#8i(U`=B?&Nrlg*93_W(mIAwZP+M4ISE@@X-hL~<xD$LlgZ+!c%(uZWDFl1eQ1V0JT+YtfbYHx_zI_N=E!-G^N(NhAr84#o%+i*&AkE%qvsUn%7^-_(P_4Yt862Ef)$>K!P?MO>BoJFpsatu1lFRZ%qdNuGTwMm&6Z^div&&uMDoB$p$g&Kv`r_^xpU1*KKiQ554=P5sYb<@*V1AvRZ?@|Bl@C5q(cM`5RYD8%O)Yy^TF>gx6W??juU$>XSx#Vrp|%~4<0#9x-K1UsMlmXtHfVf|IswUBTc+<lsaS*YvLPI<wZQ<&I;zhTa_5`od!PJ5b^Djqtm^j%h>GK+Rf(hhx9N8515;$I3D&)1J)q{C5p9~Z}V)7sB7JB<9JW!1uH3Dw|nCNhA5kw3}D(tS&i!k4AH!}wu3mUyQVB`5g_sy>#6z~9-D90$sWV|O<C!tyb4r(nCL60*DNOV$Vf?-L#p&!IrchM;`X=)hT7g!6KJix&2g15=Qeo6$R!uwEQpe!J2`Il^)%U3{60NOIo3@w^*cA7O0=ceHZ?L3@niAG$!N6{s^aqC~tzyy^gu(kMcXzL*56&`*8r6Z^}%|3rvs`EOk$fU?@63Di~pS=krBCg&;;L8{PK{<_7;+$7yKgrb3jp`35&ycogBM)O&VpPs)M%sU~fwgprWI+{N{Qk*o;_MNef<(pieT*;H{gGCCQT?Rq>im)d=^mt}V!}dWVccXJ@@*mj&`%B@rfciH+)}t|b-IkaPm|0D6mSx!z7wFfzlfUa!-@V!@J$VnH1!(Du5!X*bDdEWV13>})JvrwrdK-`+aKVW_d0ey<<7wuYjBCb6bC8IB4?omM+-~7~sr1y;?w~`OGXW%x(F`c3q_K%6z$_8Aa{w<n$&mT*Hc>XBo0@s;Pz8pjlpR3e2ZKrzZ3zk>VJP6ap|Np^BHKu6s1(AL@3BAVFTxEo0zaD9KRWKP#daUSeQ>kY_Z!>pjPMH%<!_NX2G`rmR?2+yp45MO;aW$_xahv<%^-ow6b!U`h3in#e&+sr3^l`)1|c*Z-1kDfL2xEs>{MAa-Q_|cuc@&$xJjJ+Bcu*<gN1oT5yPmRjM<B9c2y!wEP&tL3VjKMMzM*qg7&_dp@))!aTb^@MYPq1Cl{~U#kV6S2ixTK#-w$tD*D@B?D+S6JJz{t(_jaCgva>S#RZ-+(xMMugbof($Etg)fMctg^nRoLXW}|aZ`~BF+z`o2st;#<9zW)$L@_T;l64<ndq260_dn3@9C|UE38A<HJm5DHZn{ad4rEkF`F_CNf2WakjX+r~YHib+!!_x7Mn<~;ksQX@<PSmiW#2qL(08gjxG-^Hx(~}}TXAku-?rxV&sC$+k&amD;+<i+9it<89(i)0@I=x~9C5HD#Qj8qL%8pe8tW6bn(KpV4(Efy+K{QFDmw)L!-{+UTs*6eooY|i%@6N&Ob9b+4Q@eO$V#O|Vm?EpMm=xMyARwQJl=UuWgnh(0+-r8<VIg_t_5x08r(kmZ>(c#HrFLldf7K@<11q6#>QAEu{&{!*hy^y{%61gUuu_33}yik*coM#Lm-j>H`o``TK@R%3K(B_qaq}kQj;fb7+A~8av67lKJtuk3p6fQBw8}|ycvq{6L0}RhegRAT1VT(!WA(7x*2gLo1lf3#EBK319ZKaD%F`P8b7r;K^RyN1g_>!d9P1+A1Uhd5&f+%AVSr_VQA<8jr?eyzqGnppMCd&3Gep^*LN@Q!5%xF<mFm|4>~%N)Q@aRCUv(Q8eaUlU?$a1Q3nX0F=m)HD=uM*hUsJo`O!9kA=dL)I}b}}fwTIWc^1@MW*f$9fzakL*w>tuk^1l*Jow!&Ug2tLtMk)qp&>?^PJCh1ZY~U)uaC~Y*@5$vv7`a*P+7XhuIsJYOzUR4hvaKRr0x-WS(_UQ^4&shM!4Hz;};6pta2{%pkw}A{Azk@wIqtL_xZ?Nn5|F;@^By%KN<x({T)bp6apzrKl+G}_$WN_!8|Ym^<wS<$lmZ*qtXk~!x0B>T4O8szXK>aWGk2Ej^u<^DTPOo1lC9$t1;=82465O1v8p`OFmSA1~9fOCZ#R*->(#cw7LE!^4boS{R1wLJGo-g=y0jXbE@Fz<4Tw5!vZUI!dzd2c>wAO@D;f}-xu(X45`50@>8#Rih0(Eik61>vJ80t&L|bTMd^AC45h!^x8R;KZRZi>r=Xr;L+%Kzg!txto06hZ7<vR9n4(qQJs;TPm(LDT0KDR4Euv+BBPX*$jFdQ;ZLDKPpdSo}GVk3HX&&mT+D~Rg>%XT)meBRm-xV-g5AnT^uw0<|)>L4BzD{;hNECuIy&|({4)7^5dx}pLnJxVA)tJT#&B}Y+#@#;;M7jR!$GCi6p&ebrh3BP^Gu0;!F64Tv%6MhW)e;udf;t#MSO=0-f0^(AH7Me@(#sBLVF9B%E?5a_24#?6u&F^RhAu(#5t}&4L~!g&)%g#Ho;{?#+TcZyd_zzfzOqjt;m<C^1_t&PWF)yzo>SUGPy3*XI0-E8v8y6-J<lZY<v##b0@$!vuzmJ7SflMDvP;Md4>J>Qw#<qgfmW>Gy{agEwLVl6U0*R(HI7XuxSx}e4IxvIfTU(B^<?bN&LRRCIP!`1!KsXjLuY~-4b4XB2bv!kK!uud9Mi=Wh*V|W=E?w>>U@3ND+kEf&V!f?X<LLPw0)n8ITyu-iiWp7AN^$aIWbjN?5z<#&Oh$CL8+pQEh^Zu?Q8!R%Lvz*B+|4KO-ks_&t^9?PNlCCrVMN6ZOEKr|2x2oQk6F{m}D)Nf}ryJle+QwcA@BIJR)qx_%%scFs)r>l%GaYfD_#}$oCadBd=3^r%W*m2Yw(x*xzBlomR$rUS$zn7H-9;*oHIx-^D>(S0Aq40x}nB8V-G055T7~_tQHl25H38>s_l}V<S$+ny<qx(JtPH@cQ1GFABHed~&QHUi1Pkm8Hw;ZA^yV5bX|h)Y{i+cFcpQYgdI<xh-d5m>F3Q5)q`LUM1$Z@~xG=9LTX9aDdR`dW#WGh>Umi^>)L~uuPQv4R1hS<}jc;YJV#unwj*VHy&M0mxEDkhRKaGq9YH<e=K7=o)zp21-dy%o|upon1El}_5n17O}eWgg)@!V1~;nC>HJ<{dwh(Ta@3KOL+5Kj0S+GG&PeqXkjdhjeZkj=OVvv6RMbTKH~hkPb6zB#F<OHW*37|7bMJj4=*?AhhAmWyv%rh7C6-{eFd(yS#g+<c&4x}0YY1hm#H@b{X!Spm%u%R3mtTMpopw*Bu_1Nj&+jho77MM+Y+cc0x9nZEM8mFVP4xaGB1-HdZBgPRJ>vDE`2brtl+hm9^hUg)T0D>&Boh57hwU5M#OCSFv6Jaef#8NxBK!t?Ck=o@IHQ4G6kYko#svaZV^o1{x_p87?l(+RNO%fVL2u!p!`H~b^zl*nbHJm;5mJXF#SshBAYF+g+zD|+ua&cDs9#aH^vuR<fmNP}k-P?vy%K^>=?a{O`19KvIUT6rN;&Yc7K(?I16be*3&yUS6B`f8?X-Cy1%__Ny<r)IUIOQqoKycUHE$nzATA{)2lI+)(+W@D6iyf<&jP>JF_m#kYbHidashS;cZgJNC}_axL#>r~b3HeID2($P(LTSiqeQgAyuvA@Un&9u%VG^5v=7M_ZNgD^paZ{Ao4SH}wLfpZe-+54hzQszsNv~?p=R~gcnvA`Oc5hn9-T=y#gEB-y&EyL(-*{n#gz1=iK+KQ8@{$d^5S>8(xTu2u0`MlL6?g9!=X^eUHScq%-zTb$@zw$(<haYb3y>GZZywwe2SaUT*JA!DTX*@+|VzmRd=Fm`3}!D8atwg5MS;^Ki~+*lwGV%vV(SgRB}`Tp+fSQb^fq$CRr}Qyxmh(eb+P1qFrFEUU%KKi?zf-4#S8w3x|<zMtuAE`3H<k8~r{!7HZqNnjQzF_7tnP!6-ncDzN6N)5!!^dNNwNRyA(42p3sNNuJ<4mnye5Z!55s)N2n&Km`!Dj3Q{cB4@kfKS$g;$jW(3Lv-*pp1m`B3z6)avh-)5&%4BdIs#ru-QQr*pSzZJ%Lh%<&##A8hQG-@j=2osJuZUD3|dbHJ<6Ga4=OCjL_*a`>MXIBfI7-Xf2akOn`@Vi6GY_|i=jo7cyj3N47tf;&$DRr-TNU`J?tHL2r?;jj}om8=N9&sXY})^BYawx*AIppgf*?g`<|p{0Q1b&Z+$GC&#mqMZs=8p!)4Rbxf2yZ%Mrl!YfR4ABl!xf<%&zIn!OqmjqcWj6=bQaJ?<Ztt8Ej><68vqizhR=ZWAWQYOu<UV+>Yv@98<3a4ELW7^`%=Tg?G8y3ZDWO=bEG8XBxvH(&Jj4l*ffT{;fg@5Q6|Vp@syp&qk_yQ_2qtpdi-Az*=0>K$5XRLnn%B0(hL*NsGG#pI8q>u586Q7J&Gx3-{xMkm0Jr8#^Xj(9f{3*c$<Oz#kK4;G5EpMt^ak{!|7fPkjKdDCVIJi)-wazHCyUBCR2R6-|97e})>Edp!)f1pi>R!1BTea&VTVO03=M;^>eg_|Kh-q%>L;<XqP@{-d3SdUQE;~6(Mn+4Rh6-(zLYS7Ss?*Oq?9kPLOqi3#DQ(wz=*6E~mariE#XcO5d*lCmW0hJbLa?1Umt0WKV4Yfb|Nn_tcBU*IITkn0>QN>I0KV`}h!6WnPdhJ1)0oXn(B_zpUBb-&UPMwL`9pa?S@(;5uWRLYXvwfj!8;*--`yF>}2OZBW5lsBtjPsHbnce^%5~1?7w|<?9A^(>Lpul!M6TMn76roEkD>~-I4p296r!glBO1&MUS-WQ(MTHXXt=Fz%y6-LOlRU;$`6ZIE&gcrNQS=Tax{*$dsG+s*jU|7Qr8Oj{!ij`^YD)VYd#2xl+)qo%&DC_GNR?ZSuDW8Sp)P-9g~l6{6`4?i^8(wy3=%W%tVkd0z|HN5FqC9u=b$xRb=IZ!GOFU|1zd(Wtrmg!513eDJRkPSpF;NR=05p7U^(x{<?ZWcN;&Lh{=a_Blu75y#dgGmbqHyeuWM-TJ|}xkeAylRUzPL5_2bLexF|_Gw)OSKeUFkOOCBKEN0fVS^~5J;(Sj+t@16J|qlxDwrbkTdD03%8%g7Y%%aMQZP5m|{Q;51zT8Z^Ce9~q>N0{)vR0(aKA|5|2DZ^po`nd5AC#HsG%Gq+$cL#Sr_9lGQ45B#BiS2o<f^22m))|vJ+O4bD@M~$@GA(JoAg;0;$c`SrnV<G{G;*6KT^Yt}ezEj#nGW|ITRrouX9_5IuAKT=>^rBE?en{$X%<W`(u+`C=JH4`4^`94ldS0U8*}kg3+<Z)-{d<1Ht>4G4Q4a9Vc@F4@^>eQ70Vh}1UIp#*;HLk3kMzi87&%_nbfVW03y!s)IjM6WLk2>uc|}1SCP(loS~%};{G#1O5dBUIby=cl4UBmko618>}G9#ZO9J&>r!ig4CY(xa#GLk(g6cT4s!ynC$!8aikBQfU6mHJcl>xN;c}Jr$5!8+Sj4dld$yp8*F-Vs4+`(OlglU%(QY+VZJp6qm3XfK!uG2~$M~y^R!NU>G4C52&H4%m5mmmCkg8BNp4_(>I9Cx*?o0~qZ}{6Dmgwll8+EgCfNw(alw(c6^;@oqbv0>sZ~L<~GNBx%{ISm<h7AM)$FZX74YsSnH7(AQcK)H=s;5kDv&39^-#-TQ;O4GRQ3$ihHg>{*jmvN9+}XVS9J0vY6^T?xS#ir;CvdoAF0!H~76n9|xmcx3oYoiL4N7PB1^AlI;e2-=Soe`U8U|sN^xZ-bX6cH7!7rh*aiPR>#Du3AP_sO+%DFR)PADYXDMRZz=E&4NaI=@PO**nVk7Bpfq8L=Axg=o32+xjtu5RBxp0C_hX7eyrGI53cM=bNB=c2jJ^4NJl(6lt-3r^9@0MV6I&4;OtUz`Fd+$s=;)x@(1AjD9uh|z1GNkO?azR7$**da3y?gTQjZXx7QQ7Cta5<`6*=`j+X7{v{_bH#>+%z}=8xNVgrwZ0=L$vnb~pa5Zb5|=3;!j?S9oeuRws!bSo{pNErI|6Jc4Mf8P{{^`s+FC$R@`nFx4Dy=b1g%UMnsjWf|5S;hF~f)g8{E0+&TC?yvcxOCXi!FpZ!w81<rEdfy=O(&*@*s0QNsF+TIcPvTNGTKw+DB=U1Lhrsn~eHLx7{=8eYVF(ewJ3<JE~Whr(C`f%LP)ny9;N7f4@~C1_73)%Z*wiVsuz^3a(gDCmHqlg+zGc99qt4FH4-1qCibHYNE3RpY>i3X`{lu1@3z-zf6709hGW_kgXX$Kmtb^ru&wCb?8zeIb0qiqE_N_C!ooq!%lu$+lB(Vr{Q>CM3+ii-p61aRB?xcx<YKxe7vKs(E@M{F;TvYAeV=Yd=WLU4!Jqw%OyW`#ea*dAnBAI%J~T-AmOfz-J7K;sE2qIJg*XAF>-bTbaPKz8J!}S@rjf2ciI4e%kpg0Zmb)VTIF8`$_D<@FCASp>i+dpY-cyZy;vBDCtZa-?-(!{H*l|LaGmhcIE3F2}d(~dbL*ZvfV%oW4Ok#=o8Yl=FYV=u#Ey@BTl?(!J+{f@#sp56~P@+sfL;%;y&Sm8ASE|$S=B&Yj+i48OLhBzKFQsSR>FHKQg$A$-p;dUND?Jn@1NwZ7>wLE3xH{IDhhB8>nLfhV4=SPCOv>+DVy)1Y8NxcR?gpm5nuQRzvH!Z-MQi*i8>5&9`L(y83JyRe^C2-E_3&7NtBiv3O-NLc7?=l_$VhQ2EGhB>@h{7hkgYZ7naz>x<#r$jd@(X~9O5PFze5+cn2zF4+u=zt{(}iCx?%OLxaqqRL5Fh4iD`+jK1{Ei;2;A4<{BPNI700Auhq&)@Y_RTURFeCA8{IkKg7*J&zzlwX-<bs>vXOK;MIntq3p=t~WOysIn4`AeF=a=y}fH+5Ip8h>T3jHcVF9Y5#b4g3EQK(x>$pSBMJ)nKQ$tvE(09khu2rxJ&rST4bd$NaNSnqMt`G@JZbk7nXU&gCImeXhTh?RdH`VGV){X4;J1y1sVrRIcQJ==}`6bv`b|nj1i$70`}E7H_4S2!-`n88)banu-Q=4u1*s7C>|)m_IC3ufr%z&Q=ou+&47E330^XO*{kRqY(e_Bf1fr=qPKjW?;T1S$}=*$Bp%o%_D+<GT-5kkC2|X38(%ZI)EV<P|l(#MG%~Pu!Epon#2X-zU88Fnn?4L%%<Xj$uHpi)&OK8rHtY&dO7QK2wK}a4_IkEY9tIWPn*$wz=P#f-XH&_F_EAzqIb#zv8|xHAKk7#yn@7)0)UNZvqfSc@)11V>TA>?h78C4lJ%Zo{n~M%V7}!pd?CF6o)|nDZ9ebR7;be9+OK<^ejJ8w=&vsw$=TxpcHufGTSrp|dCG2V8$tW=cF)W*x|#^eD-dr%UWTg}n!rc5PJySf6Fofw@5?^%d4eO6hq%0d{%I`~Vi@3j&xh9Vj@%2n6CqNc){JV6Uy4U4gN->=>|>p;%&?HYCFC(!WR^E@HNLKo28#a>b^2jCZ1G;6(q#*=W}zogr&l(zB&m9|C#Vm;1knNz10AnIUnYd7MXB`dv%H|zXb`KYm3=)L@DX?HYc3a=+af<?n0R347BUD6fYj)sa<uEwrAc%Nv+IQx_XwLWkY0;01#*c1;1b?k`MCmX`~eS;q&}HdW%lBtPOacvNF;A)nLS*+_V%zjbi3|NWHzK$l0uhsg;DgomgjeoumgTOM+o0Z|De0(deVz}*y)T=?8zZ0m;)g_c~Xi*3`P@a#QIlTI0#(eql#jaBuxr(bdtu9lxHtAvq)efl#$BV&^r+y@LZa__A4ZZuOC(!3x78~C5bN~pnl|aHCWURkzLA0%dHSnB<TEFM$%rMZE^7fFLY#vVBg%O7`U=S=r!>Sd?e%<84$oy(v~w}YgaK^r<9eJ`6s7)xmapd#@L0y8N!1F%gLR5u=<|Zss#5{H<A-nuD4C>M{LI3+x&~kaI9y79}$o>t;gMivbLSg^Ds&!qsz&wvpBu8EH#G(N<t6#O^f%SQ+D0nE2tkRz6)9%7hz{(DNYH)yTDB;&9}1|@rp(_y6pTM>tAkC#}>soUH1ObwCsT)hp20w6sN;<(Cf)j4^<Bq@O=D0EbJjA=p!xV1_fG8>LglhXQSdJo$M4UEMPzIprJ5yMm=-!^fWgdgqOW{6fIHUeX%)V*#g2-=p=Yfz2%{)KL&^DN1LSz*n`n*0)o=bD`ct?2=G*fKJKx$GfHsz^}nFr>UJwL(BfK-7X6lc^I?>}|GoTwh*>38C19eCnSuTk^tuv!VqOUelz+ra0$0y+6vPD(dgfB4GMDX%r@A9H7ZLr3|9H9ZUhV~nX4(Mj72MBwa|oleOSPjGkNe3aL!1>5Ez1peP}`YfDh4UMk%wTnB;xLJzYQp#qaaF2VQV#_RB8?-G!t6J1-=;ojjOu8ytgUtVo~ugif+z9p~rmhB{&T*x7wBs8;YVZHo+wF809a9bm0al7y{^d-SPycViV~qj=7mk#vDTirr>&9s00meQ_a;`IWRs~^M74|p}pE9Ij4`?>t*#aEgZhJuGng+f$n<B3J&Hix@uxIitlr-+D4gTf+*bCvZzeoBpniw$t8&`%2BL;)X=*3VU6`o7sgy0RLViA-qwas#^Yo`{ZZ_T_39qsMY0p?bi1~CxMqzV+N4-`b;1?bOX6Iv5S|}K{h*xk$HBAA4Tc(2$Q&rYXbSYqEChyi`Yg+s|2jO2kuY#e=YGqs2|iFl2BD92OG0ZF87P2dv>dY*g?U`yXDUb-aLt2Br$-7SLtvE&rW7M1h1hd9pCPWM6SmMI&Hrz#ylWDatzmBnY+`ljSWvBDeBX5suMV<90}ystWIG7Xq>D^AWN@YTjIpBd@p!Xxav2*9A37I^8U;gJgLES4KNTYVG5m~A@r_~^KiC8kXNcYEF#w57qeVl+#ZAR>TPXS=eYEaC<pL^V>U!|T5@LPw7uH+QQMT$xY8voMeL^-B+a56$yg_08NbgYir*DFgp90N}t!hZOGj}8)1s~8z6Uq+ke2Pn$>edoF%Q9cO#(h|2Ha>Yjs^_TYsntoLun}yLS7UwtEJDG0^Xp<-37(^YfUf;xpfj54C>%?);HbEIo~NdN#pLTB4R@+-5Rk$4)o>GF)otLoA2R12g?XgZ;@4dD%?TE9MgfXM_rY86KdYiH60ay!i>F!XazhaEZT%u<PdH*&`|!wao!V{y6B&=W?P^||B>{~&Rk>y-egF;uQL!4rOo=urVBGiid!P;3Yk7vp_cw`Kr${SEZ!DX#AHUMcdMea1ZVB~p*$r-1Xut5v%~3HSlcBw7!^%f1MdCUR^vJy3Nprg{b$VC}fVn`rC3<M3H1{AuOMQ7`iF0Stb`w(tSc_b75cxy|Do4V!RYMTkmKq#MxujHphPg)`9v>NcvDc;1F`)t`iI7#CS4jz22$LM-kEKY_B7BcsvkBbKF5=PMv)sQ_N{sA};m!&~5&;iXp72gO`)>O>!L98NC)Q=n>JT!)f~o<@q{b-;Acu78V=YN0yXgRPXB`ejw?<2Ge;DoUDI1^+0r%mR@h0V-GTpZ10|_tyKLbr1si_iYxR-`0tqX=`_(OqouN*=%atz<S3}mS+f}gyC<4&iuz>!rNe(1wCJ^K9z^~H>(=(xJIyvc|!+9<0QlB^<<W{v)ZbX7xd#hN<Hd?+_ue%j%GQGCXGWL+x$O=1Ui%6tk{k2u#OVf>vAc4HvNu*Yc3GQXcvesh#18VO_CPH0I63j<eb-hySo71EL;$JKB+<zAe_QBW|m^lzo-L6>Ra#dn9tK@>TJw<_*&Vt?@toof=f%`yE~KKGg298ar=JU@g;hxpy$R?C}J=D>K^!Kd84A$`61e{YqI2B{cZr&A=#naV-ZJ654>Y1bW&M8!Q43*<$J?mJzZ?Psc*SQs{f`;B`CZ*Uz@F??tE`_=9#;ka`y!4XPlX!oX$`wWh)Uza%)f|D}4v)|4!wOT$9+6c}<0HhSX0{)sAsd%4DZ&5s;#F@FQn$FJPqd%HgD{gB3nF=WEodgWircp|L9f)@fUD7>~>ok}2&kN*qi`D22OW03~{hwi{=_fw${15mnRjGg?&^54J86j*2AVrQ5>^+2G#1_wEiaS<8{m;mm8Ap7+*>4XJS$sC)g1<3&4X?jiaZl`Ptbv9vtB7CqI;rUb6N@_leGq_(!`23Y62Jez6N*VmbqER3O!BvgP@kVwi9A7vUkjC<`SNuEiojk;oFA@12|Uw`oSj;4*bU5DiSh$MvNB9goD?cZo8rmv_^P{Aii%l?*b<`l_l6GSxD`Ub0E1eT^31i-Yzw(-m+`3eXfoMqG~`ynkt@B4xIo5|TW#a^P20xoJd3+?`v1zPqI{mnax^hLAvq0yo7X4`83iSrSVKWB4zcZ_HPJUdy08wZ@M+9;Cdyd=U096)fz3^4eCj&nekhnM8YW10ktDi<G%B*Z8a)GVP7Zw;rZlbx21dIw^;rr<G+kLs<oz6}jaOs5vdO9WY+Q$Bh2hQh!#S|@#YztVru=ms5@rjkDG8*re8lRS8m;MhIs16?A1S$g4Wedpd6RmSGA7K=m;QZ`F(ylu0<>#<EJ>RN--Z6`eMZPRL!dR~`Dk%liaTL!C!78u<v&JlL@oShF7k)o8dPTVAU2{O92S1fgtnD4#o~Do`+OlL;t=`f8{3`LgHhxDM_B1SE;9X=;jZ}>Kh>v_%V*V_j1owBV44MSY=~m&W6M`Q#`I}n2BdA<VQfXQ&>bV%52?sqS~MU+{i>-oScdNAT<(dr)-|HLOF7(CL9v!EYE59d2wG~<RLVRsfo+UU%?#$X)$r4{jqR_nJc3Dv2>J+PYtrPl+C9qy%_^EERbtm=b)k=#Pb5<Ep77JPPjcilK}lhCx^`M(9qf5_BYO>JT*L&X-LaJ9G-99&bXdt*g5ndL0D7S>pCt%8<&Yq$eX(2K5pOFI-TFu=jXWb?_IWvokQuu;ZaGOK;%elpr(NDD=2AQFB)>`(6FT}mRB}48#|FU1QJsIuXUXBf$Ca<(qvJm9lRxtZB79uICww&A+-j+)NJp)qGoc3lP@h&lbZe|gx|`OsmJgwP)@uWC9#dNTZV||<jyyKXlUJli(JMPdqF!M#^DoowJ)gr<^5k;IW%QnV)`AF=itn3oawVmv_Xz@Lo;On>6-A&eQmljEx)e)C(dhTswmBZ3;g)yEo8%Abx+pVfo+*6b&cr7gH$l*|4w~>DqZNlzdhM1-p^VEF@e7aj#vl#8`2XjnFjc!C_JRQ~Xo5(tk|IRhKJ%@k6h0Z~teo7?#Ov9?s^t;Fa@$TrbWH?#LY+W24@u2^*NoID)popPvNCn9Ww4+~sBe1J#9-fC--LZlaAn%vTC9^docNdCHe~B0wVZ+KEH;5p*NHWM0rd08qP&W3Ii`=gH%VoirVwjoVtntaXS4aH6<NH15unT-3O*I`HQ(?}dE5lA;3n}>0p1LB`k*O1z?|VhQAIZ_W7bxO^c&xJxb~5|0_ryV@;Kgq7h?yUR14pI58|bW-u^t%1c=dX>Fy#d%61}j^9smwN0QP45xOClKkSoKp%8#BqXI&|a<aBuxT@Ss<u=rz)X5CHgq64KR>828xyGMlg>b}KDIuJtDgU%zVHyf^j7Jow3E2WUT5{x6K-!gl0+TaBwaWRoY$$y=c&w*ZF^7<CBLs8kf)uW#l;lgRDmi(KqVWyIG^V^5uCYIVpw9`$o5oLd#AAZ$->PZy<Ox`h2ghxh<ZolH)ljA0dw^ZFPkxGtRo5*}I~a;}T-}K!D%U;(GLgYK$hE#3he?d!z{vdfi^SX$KLgZWY}q!fb~k&*Yu3UI>(Au>`$4F>+)b@x9&33!VDx$2RYd^YCZg{E0|1h_y12|*4rlMUp+j+i#`E0dLM~y6q$YqQ2jWXq9SqdS+UnT3*-=~H=Yc8oDBVwM(dZ{A|D;&@J6pfLN={Fk>2ZE0cF;7{L1%oP%4Vz(@9rSa5;M9cNcjCoH;PQ7)+o1s$yl^4@r+D{&d?WPKtRTXldOPe2g=;;1r;&GVBB~;>4oy;byY`(C3=zDv@ttZ-pitR?Bkot=3G_QrrMRJ07~&*Qfw?@g^a7`&g-W=NZNy#^1c;PpS{{<^$!qTksH&42dPnlJg#@tBoh$fC+R&bOItCkWO1Ur*Mq(lWgz0{zfuqtyAWBREo@9UMkk<&^6%C1pr|Way9vaACyPmNjaRPTC*Yz!kb10ez}DO}6Gn+rU<~9Y75rOzqPHw`=!n`xc*w~i8v;5O({7@*Q`bJttr}>=o^GlHzQEnr!1$eX-*@VJ0~)jrm4AnzpLK6;#iESq`XCGZ71V|`$m(3I)0zU_F-QtqxE5$-9p2E`O(*ve<*!_UdNnI-c~}`pLRdtswJJN<M5B7_s3(@@y`HF82WKm#9z4HnglH0Xc&+>+eiXD0+(+@r%|i*gEIS-rLvZ93@Lh2Q9q@*K2)Vs2*)}Rs=welCmXrg^h@NQXAsOZg<so3Si4_6HJ<7B#FVQZ<*68>Z4YBK?zL&25R&Y_@2GSXC)XVRHP2{d;<ij!zOFHh<1J^)GR`MNcfWeev^C<SVMUWACin$`f@fv>f%Di-%uB1NvHAQwO0OT3V|MdZOAx#19p?)apmFi?e1doWcpvUKzTT>!)wBN_67tg3Xa<Q=T>-r3WT+(21CN7h^@4G<D%$R}O5tjiDv^t_oyOj99W!(vA2cT|7Ii_W3UGghhjXJ1);OKu~xUg*Fy0!3EW0U@D4?C~7BUR}Whe~x$vu8XSYqSXvF1=sKl`F?U93V;xZFmJON)La9Q>E7x6a?-#4RnA}Xs3<KMdTz~^N0Ssk{QwiVBL{aOfvV<IkEwewPaR`5{(g~21E`bxJ<GQZY0z_gBmd6j~;Cus?=ndxXwzB4hf8!qKuW6)_V995=?vMl6`W{JZMpC<e42Az84?H_%~B)Cm_)%E7<mxz6@?eUiKzQMUBnTns99>#u8YOq4e|PX<mDvBiSq(ff%eZfIc60igS-2H&h<LQfyd$)hxh4a+ljMtP06_{jhVQ@a(y7xjt+|?_yh+Qtetz7*2><6r^1gn<p$>FF+x_QGVxqW9s6F3#5Zz5m0bUQKA*MNMKjgDYS6UgTJlhjv=iX<Znt24+jEU__NdZ3t9|SQG^t)nyQu?3-K2rsRc1Rq^PI>Gkyr1m@@gc%_Z)y$mJKdc>osXv5<ru?pV(`)tm658f0#TN;RE{Yy_van%j=MZeue@?xc@DJsaV}5tfIK39^bN(WG|D6Gw4{t>^TG#)(3}MrsF?N9_AVh(f-*0UG*%y-g}+ovg}ff>mCpcHl@%m-bMp)C{=3<LLyIGFgx5DjlTVhx$V&r~%16_g|XH4H9d?keUooHDr|#XKt**nx~C2j2cR3t+lgS{e<k%dN|uMSY^q?-y{S|aE7#_YBu5FAGX44!F3V*NHXwZR;5hH!FEpoOw@;dTlz@`q=?0}A<K}Fz;4T-U#)I#xHDKG66;%vVY6D1gDSnoaL5XY<LKyggxv3$WIVMG!sYQMf+<sc-K$vf)cBTgEPGsIU1c6XXou0<#O($|;7~=OF#=GO;w=Z`15`mn5Dl_Xzf3A+gG*6P7K@GH%<B+XlOWFsB_-6T1l2mJj`Jnh$C-tEpqVbtrO7LT8Y4CO16)U3_^&I6V(zO(6P4n>k~7@~U=F*A|LNFROT@4)n;^SUiUcFiF|)lh8d7Dxx}P)l>oupn*>-E<rbjdE0(P%&u1j6ozM1AkGyL(F(MfMfe^Y;xfOZPpSRE!A&(Qh;1DIN}8z0Ga6-Ng`<56e-8wY+6+fXk{x8@hHP(K~_kHC?W^7)`9%ZABGg%?h30F0h}CB~4mFZ_3rPyrG=5V%F)4s%QesGp8p1;pJpw|@~P&9cj11=g9~;fc$UepV+zOh?f$2OVuJg{P2cICPzCNhnPs8Wcr+z*Ip$IGO;Z>|rBxSlWd=@@K=>y=yGjll#<6SB2zuWbJTV%5*m;lUq%cnubFxXY)i{R51$#Vl#hXFudZZ&r8vwIL;-AAkN~y1mJ(%{HXyv#P>(vsYNH9yl50eieQ$2^W9Q0YqdP*_|Vab!)QmI%-Z2L)EX)Q;4Rmcr8z`QcgH}n1Q?cd0_n?uCIdWPXm;$@vU4dL`CJ%{^+8Y>{{Do%KQ=A$yQ1h2DC8}0NnkCY`SY+Pi8ORw<j6yX2J`3xhIruiipKgBnvMgD9LJPCHAv?mE3TG2qHM{6HJ+1~LDPr^3C>3U{5m*yw(dPl5=k<xs3C!uuUII69~yvOTF#CyxBAO}oik1Tr%x;(;1>(tZ71&b3$SZlws>gWVn&NH3sbVk)au<SLR0{9?q5kMzB*ydlH@p;+-g>arVfp3w#OJ>(NZJloFEQn7#6`ArLGVm4&(-pJ`nnAb8~t{mrB<qHs_2gy}TPO=UFZE>vL%sLXdz4nkk4lf80?zQCU?&4Zw)J2_8C=(v}nQQ13A+0E`$Spl`1(ux)~7li-wh0u&=@LGlG|05ws@jkIX#kfRoxg$oWiRcRYS0T86jHuRVSdZhITQS_E^^N1MYSZnfn|7WzZ3Y6o=c^RV^CDtHbBL!&3JlzD&o^oT2UPp9RGaSLnyOfdZmYNv6^y7V^@Qf6IeD2Md+dsX_54=9+p|N`&1A5QIM=t9@ig4S6BAG&><+cWp{RoDP<L|QylCv6%*;4+4J!s{?Q)zjO)G=%QSxS%3zx&e1K=cK^={Uh2q!8wZ+Fu9Ai%BFSsa8@)Q(-h!5ZF-x_>{m4$e!;IM|vtU6kHR|(NHvBDW@9hrQI5SkN^^{Ztm1yCR!-`Ag=MHTZi#gEGcRvnJPLRDDSKMw0ygk+4B{a#SN(49a0S851?MM`&psHfX}!Uld7maiS8r4lNi=<S77ecjzkXqJGzI>$^#T4L+rstZ&Ltm+DKB8DY2X5k<!2$cYh?m?tR#OymUh$B7y|60WI?=C@r^D6}P~Lwf>xY3SK)s8=In19>ZE_kYB3S37wK)UkVf}@#udccKAvdJd1HI#HADLa>$~bDR{0(KA{~LH{>wFkF`H$hbFy%gT}gbChRo$^H25CrVKA(Y{_gZpIvQDX66)A#b*0CtK#Ca9qb#WUK~S#0Uk!p13#aEVF->mvfCDy6JyQaJUrnM3%gWcD)#e56bjZE=Tv2C%<)Qm&_P$A2)>3)g4I-<=M(Y!GMCuM#4FlJ02OAnl<_mze%DK0iC`-P%&4pAQ-EcIEtP41XI897A2fGne{Yik0F+{Qc;3Y9n;X8%P!cgVtQZT0+)$u$;T~wIDKG=L*n`|36aUzaLiXHzaTNxx{|MM3b;0SG;17D~uFCb#&xt{$|2M*>?1)s<GwUa$@dRZY#$7P5C8Db>EyHJ_?1gc8GgOCba_TQ*KfhS9{4iJ~uua?-t!YTKIGGivb`5@YJF(A*(QOK#9DUB6CMBjRJ60Oa6Afl)agIOC)Yn(%Ase;{a)juB?sZU!ktSiS^%p*yp)snG-k<A)C8FE?(gs^AQ-?vjIVaf^E06jZc2OnMvl_ijzUabxpq00i<CtWEA?j5P{^amg=e!;korhnx;PEljcnU&d-M3l)5CrT|Kj-iOT-RAUykKqQ*A^^3$g08#fqigy72qt>;pm_dX@}vl11D;K7R1)GILDKuc2a@lGW;=E0fta67>CIIY{hnkI)IfMRzeXRTJ8vaU^*<iEFs-SUPI$$+%J+m;AdivS=*up(XU0_b2MJ6(FjNYp{>$D1~jIV$?21{^aaKvK4^r42tdO8k|XX!@b_yU!i>`C(eJrpwlPPkE(@iJKLS$G<fWdFRUH3AOSFBwXA6M0*IWYB&e9$_9);<0N|g~ut64{_AmU%$wfggh0oM1pl*%H>6(r6ZvY;Jgi+Njia1GstZJ%s>x2M^Xq`2|lkTbh|qN>J1^hrTnU?7>(P8sOVGKx0AScS(tLgY+f1fwAi5%oHmfHvVujsX1liPiqzZ07;XBltQ!vG|ufD!Ajj<8_Bv#DF$tUiM*obO@2IL_gPsihZn_KphUDY<Lj~hZlB6-RL)Tu2o~y|HF@W#Q9U$F8_PHppkl8JzlU`<(eKt<e($V6TlvD2hVA9lCJar9>E0F5c~VHnDMOiUq+P8%u_=0hCt$zSsdJfN{k6)usF+_>c@?PQ;ovzu}SR;4;as;$|v{|t4FXIy)Iiuz4S3c`TCr(kRT>^p{oRCqGT-p3C8)Iw0Zh<>V(oCQ2FyF?)~c7PJdlLqd0iUi}FK%5#o(zuUYA-NGi9fKV9KV_*F~E%j%FRSG+Heo%p9dLLPEGHZYKcIm8Yg#@4@(-b!$;NrEygOJjH#kZy*3c2O*h&4#lJcN}E59wfz9ILNm+swP1Jt1+x&4SBVqTl|C?F{H)<6;lS9{+NbA4R_ia*^b`c2XdtdL!9-90+PwSruaRGjBdhwTRgFY)UWoNQ#C9Ls|Mf2Zt~Sj8BWmx?<PdJsy=7K5fdDM-u!W$?5s}WBf>5aUunx$B{MXG7Gl3u1^2kV+o&3EAAX_ZZyHkXqKGBT27?XeASQEAF>M4xhp1SB`nK5nk9`IYFTi@W;6Q^xOeE4GC7Y0GnN90ZV+zS`A7VzN4Y{mOzJF^2-QfU!(iPeeZ}DR!$`?A3c`htFNr9e`ZA8|RI4m>Rf}$>%$mTy#0cmpyF$s>ALl%-Q=)vZ-6~MNY-pwDW1OEO9NP%4r35L=;gO8%#O+Y}5!KYt{zQbeu*u|-q18>G1vUZNfbPmi)9e3o8r>Qe?Wz0`lBG)0BZgW7E>{-m#DnekC2?|T$jlT{GO>MZ$ScyUkweA0{pBH|^2bcleTMce_sQ}?7;O_L|6(rv}NZMq$6$()xPGX#05$q*)7dK`<$(*rg+rsE;id|z)`ivSc0ivQCU<QBp;nIi@WJ>`?@0Bz#k#oR+EklH4u0)^8p}4uba5S2!+b%t=DZ}^Vu$F3@TwgP5D|?GuW&1IslzlKDhk^lx0EYmG0G;mzO`Op6+)hSFgmA3eIwkv^kB;FVr4(m_Os@c8K_!!%82ulTdZT70FgNpkPx4Qtq^!_3#E_#vSxbL^f9VAY5eEm3%C}>|uHd}*JOAI7bvK{6KWpDngY8hARcoY|wFbdU5R)y7c^nnL`TqXykCF}Q>QVZi0STiKWM^Jo6a!;bxih$l(!Vms6_%N!;!K-?4_^FYzogd~QCXJJj^nzO*_E5JQy|xANgJ4W-}P)x_P6JwqkeR+JNbiap#P-S$!*gvBq%K+B`;(9UvdJJ#D>X3Sy!OZ6m1VLEPFN@u5<9>KdnLJ*cQH?-dx$==Y5jWjJY~Wp%9<>SNNhjVYY1e0i-!4>BDezm+rPAC3+YZV64OFr+TWVX-_A)Ao@Iy`?lt|RFohbL{nw6A4R!ElO+TbRc%hIP0$Avynatot1`0kv$gkVndNeHcZPP_O=(w~zpH^pb7hNzZ>H3L+gw+^G@OoY6LsV)clP06^vJ@vuFuUEyD-N0V9x(khRcVxGC}o}dUJEF3zIK_jKMU`(XS60#u*1-8H`8#>-{;98QGpsIrgf(dvO>GE6X!jph*vAEW?vuD-5&MR3^fhUt8xzhc63Pi;beqs8^^lHmWR&(Rg7N;56EA^I_rLr9!r;KRMgcH>i~(uI{XzisPuyZB0>*vayG9!})TJ!AbYVDq%ZvYvj>e4UXolWZU)(0CO+^95g^2j|t@Aa6FhK0h@h>PQ(B3DFAvinsQX7PMAkU**dvgYSUigA`9>{GcZcIGESt-g!B<P=k;|6@H%^Oy3nw{Bf|Bnt%ANLSVOt%5nZm3p!Sge38br&DdjKD-@DsCU>}(xDGM!`=GPh?Ss@W(CdqQz)6bFIVM<|UuA5%PP5jQXuc1wD;;_}?(m1$6$Xg+LySCD0@^-|BuEzkxcU$c3wvx>`2;fOr!eVH%%(j{ecU(BvjJ|IjAP{z6*@I@?q~^$@Psk*RNr*W3py|UE5-co`2*k`aFI~dz5v_erTQYAmQw77)yyJ_;g|$5|43c1uT3R_n@3wMBRvL88(#1L15<T<%9_7rJ*89W^vO#ArOr;^?poCLQj*Uf9FKDRNi#FxFX-oG20gGzQZN>9KDF1Nn&eNXI;47Zh`z7!!|NNn8><96uKW&N`jz?5^hv7jjcxm?F(uNm~$=J&!>!;h@R~jlht2GUp=SzhY5H90BeD_!TNbP9|6w*m}C``q<Gwf)ws8M+er}jW8lqeha@p`W`23o9ahC+0HTyaJgE`p)D-i?7YFY($7Hy~MAE3a={hJ~6=$-32d`ZztLz6@gi(ES~Lz`B1AfIXvgy>fmGBuSTb_0tU7vwuKVh-dnR$7N)uFd5e>O_L~;7KpKaodk5lVibwa18~abo+w<2)UR@X#C14r8;{1dzdnVDC45{Iw6jw0*MlXyjE4xTXN+H%6e*x+G;muze*G2Tegl(W4=Ycscneryhfx{hJsb+N{8}77qY*+l3b+f{RiQN=84{K12x{ju3P}A34q4tM-AFMNu&x+QfCa1)j{Tt~_=engW$y>{3zt0X!=ymz@;C7%87<+GmymGdO{}_2!x#GoOm(+>$gyZQoZp9>QlG3zWt?2V<I=)pbqpq76>2>WCIM*FvtTpznI1vJc{A|G!kLX!;BRLve9Z(#f-w$hU>2GVdeknA`S#+kDY<_w6~%evTbg*Ym9;0`jut%(N?c#=nkvEu5Et<7pBXx^hW1>rHpFC`vpeTd;9#ZL&`?0f)eBQQFEk6rUFj%~`M8M&<rB9)H~8SZmx{U&K)pFH!43$n>Lr~6wte<vE{^9U1rT5{M7^&ZVw5g*DY;t)hgVFq!xdgMrbx>qXo9rNN3&dAmY<IJoAMI=V$6ekv(T{{8A_tL>vDc3Pc4bzrxq{BwKnulvn&>aZ&{d*7WRZ_FC7nt{)ROQs9vFT^-BEhoQ=&*QJ@-l5AffC2yZ})fP@QJA7JY!_Zfw9+Prt&ue3PQ{>lfXl&Ttn1m8*+2ZZxMmT8u0=@4a)EC#UO7@0`Xa)o)x=E*3mM*=8e>2UnNs+1oSx~Zz}OV%PiRXh+(X&Xo}#CV0CUkIYfe+wLUhxd9L+AE-`EFW^m1F%$>JRU*nlJL|!>a!B(*s-yMO?Uzj*;1~k(@v~KD%A7(kceeH%SD>%!A)I=q6lr{`RKEo8(}<BeLryW2w~PiAJ{>!+dNQA6ik|1j+cnj!1@T<KpB#+Kky{p#^J&fzATr90XXu|cS^l(@u@Jzn?s??pSMh_Gk9EN%MBby-2Dm)+8ODZbG#mSTlT3&G;P(UGXF&aAa3<!x9}d+GS%Omfpotrr0IxnEe;r%+R^9zQ@YnU<PV*XR<VRVaL0FP!chl>k*CK>jFnT-NmXP5EGW;%_qL+%Ka;!|(VP<Ms)6HX%n*HZz5%L@_Fc>7jy9O5(@*VFZBH+~@hR`EaUJf)&X{-`!ytMMpMVccvV`rc$XXZn0G?0!3n!9)cX1KcBP8z~poMtIo{NMmycPh~*Qac^zoNZzHh9?KgC}M+II#mRmfqCWO(O)nVhQGBu^HWx|LffV%sgN{vdUCU5M|X-rjJ{a%VjalQ&WCLlCKJ0xet(-yDYp63<3)7>raEmZDjcdr<5~yLw(FXKx7unH4BGK)M!JTI!$4@-b6Xkz$W#;eLT<CcE(L6kvsWs9!zVCq+vt~045j@AWyrS(74@b(m);Plp$mAx_4;_r?qTD@~K&aWHqcSztKR)E}naPhp8XZCS+fYBD+eJf$n#Yk+u-Y`DYnK61*p(%DXjlAj!|u7@`*zkgqVI<piGuHGIk?#47<9o%nb;YE^(%KfFhvZ_q_)Dq_MtBh`~sUB@lml2N+C4^y6Pm}EC(wgfP_Uy$NLQ)mrhBSIDc*7j)T69D4cYoZ1U=9F~B!CW>55U!(D+Y~t^ax0gUyQt697*Dnv;L9WaF`%Wng~Q3Ua#p!82tq9Tcs;9v>$e{t6lal^hL+GOUTb`DUawSHm5J8dzi8uK4fVW9^1U0#Jkx}elRc7Vz6f_pS<irLDYgcCaL{sj=wMCwV#5cT;$@_T_Y^NF?NP;R>IzAali`cg9V>ggeXBSrP8yLGJ`xmm0&~q=sJUoJ35X|p0R$Tk&3fq~m336}%)ZXg-bi#Wh(NC-wR$F51W5Hh*n2Of5{<d^+`o0qQuEFmVgCb@{yWA!4W3Br;$502^sN`#Tqc5U|Lu(-wQjGxT-5SoM2l+Ot0<sPUei-Ke*2Hs#oL-YK%GtK33Q{(PkVtx7ElY=fg~O4d$R=VIo_KF0^NlSC7I#wwdHr8=0WVGFg`8w?3EPMV&|2)3L_`RAwn}-u(sxaS_~o$qWs6(zL}MlIb|UmKBjlYYAC9d&Y~n)Oc&3aU?vKyAbLMRTthS?T1H%eU5s+Eh?wrJB!um^YdyYnEHr+O17>_Pr|*Gdq|MM_q5Upw)>PPghtQo>=yb=1Y>OiVPN)7np}a98=Nj|&_rR6CWLJyX)e{dVt4u{xLa`8gXHx8$9B|Qjk)pYlaPJGDpORGh1EbO?4>zQ?7LNddv<RdfpjsT-&M%nvLaua@J!MYT8dDAK86GXzG<*ZnZKz@#iZP;Z4~vahVP=0$ec$BRb~P|TSNqmwP~iZvy!HXejUHIjYy>|M4Rk?`UL&!<rqbhT@+3F6Nk|_!aiBKwrJh*q3$dvq!<?7(R~hMZ2OdInyX+RK-vH_(%;6C=VgJd;gW6=qw)L59oB1?G$6uqPuPM>-$_f4Ys%Op~0fz>bsCe5;I$!|9MxMekuEqJk8CcX5?%IQ!7G{w^u}jJVxSS?7D(tOE`fdFb%bMH$6eZf~-!J-(+T@U`IWpD5??lVH;ywj8M#l98aj{d7F^zIcCWdd2Us|L(Lx562#))?QJ^znv5*@Og3jrN^7NhiJKZV0z4a}n5*?e^}`hC)vX%VD^(zAOVsNF>xcX@1gv6{9!Sty5>98=9&bxc}t@`Uu!lZNe_)j$reCBFRO!Zdp6p8MqCCk{MO9N;dYM~XL3NxZc+pubFzl(P8-r=m?^CK1(%2EQ`PDkyRg@=c853|i%#9HoUG*QX#lFnt_7!=ynDL-L48b7j!1GVnT_875V~@9dm&9h6!fBFQld6G34|he%XL&>{BsMG^-p?BP#8F1{I_=7nug-^(0oxEit4NfP~k8w(`@d?q3R5^mxG5pa<U6ZH{h4N4#?U(W?q_o2GQK(z9<XkutTQmiH67^~N1<`5V47DeP@d8$IL#Xox@qHcb*cijd?6h+fADJyR*Uemi%Wr_$vOY&uSs)sVP9=5ssVn%Ao8%Op%p)RM)0Gt!efpG5;l{<y31Ugcf1x!+llvqhY;EAC@?a?Kbq-X>Tu&Z{_c4<MVMsbf?VE{YL73LJ$>|*RDyt~fWOTojheMDW!%lm1R>Zk$zi=rSNQ0KbyIE_f~Lm~^-^_^c(ZoA28oOT}dgZrUd@g|0FZ|7kn84hUT1`~hW$58BW%s`=#+7DfY^F+aFVMD7%s=8SS<G+=N#8bB!r`*5*!&T})sC>r99#4RZ>tca+CNkGZmoXKdZbF)(_#mPL>OHz~igAvV#_`~Wvvk#=>IIQ_5a990QW&rC@(r&Wd~Msi`Lx+!D#sRS4L-w|&SjPg&f1%-nox^jq|E}Xku-q9Kr&Jn`9M0sw+H%YLlyB9HKgfNpe`D?km_MP*N(H0<2e!6?wC+Y#sQorm<S4zAOnLVoWD>t5qVNq-K}aVR%AG<C^a)hbf+um1&IC{`5zvEN+Hc<?V!WG;M3zjmFXuEX(U}E%(Ba|A>Hknli<j5pQiyBq-4jdpP*D9F=uPG{Mi4<Dft$cmqsTxjt`H)WUcMvfs^Bwj}aG~TSj)xA*|MSUxVk&^BX*bm_jtIF?LL=kFx2Qn#d^#jv}0R3TGxASP)iyp?gw7rATSO%7GoUO_8A{7y8&e!2l1BMzl6B4ixP{>>1Z-824OmA>DnlG1Q#+(oP}01cPRrHEyk~*XF30ey&oe9WSd?2?uwkw0?@56XW4%3rOLNb<2pf;C%$UXSUhp(urE^vbUypdb=)1>VMF;@}c(W`(K*LWMZ}L59|)*DJx$e8B9|*06tH$O~#$Z38W)P%}l7Qil^fP`1;+Ghs~Ai=&;%tE?@>`gEMz`Wyp4glMLX;!!?2atmPh=!meU}eBvr(`onl3A|!ksX)qLsr9^<46{9z-4B)rPT7Z-?Cjn&!;B_b%<v)&o>4eDkXHj5NhH<2NBu4Ed*IuaYABfBvWyVQ$Ym(j<<)bs^>{4Qw0)QEvPOG1Q;!=|JGa({Scz+cQZgK};wE|PP@BvrnjWKWHELeq-QUTkKT#m6WQv|}KAW-eau`?xM&9LidvelmXb!Y!~2fFLS@}~+Zz(9dn2tYIO)LWdmz9x`TM5!u}W(tvj2rY>dAMrULjE{20T0Q}}F3{SE(g~+#pO23EL3*6_jjiXBDv~}ctC$F6Uj<t<FBNOla09pX5XC$L$%b4%BHIH{8_wL;@usthN8W^NZ-WpG_jDc%N5Rt)^@W+v7=XrgKu*5_dI{o}QZB6XMnc?)B&x81i&6|jC?^_Im>H??m-#6TrVNyOM9Q~`C>L4<cQRo^*s**l+8&D}iW*8MzGHFJV;z_w{vL%kEw7E2PSO*s42~pDEZKtfhS)Ze0E2MyJvv9TfMa&87vYgw@VCX^FY>c3I-c3kSG@G?==EC=f!l0GkYwszlpMGhXleD~le3Boz46I-|8qa3_a|CH&7TvNh*5wzGu5#}f3%|8J?9R$QTMpcA;{-B#vWVc&Co?b2(QTo#gEEPq<$UMgp(eTf7GIj#(0ouSa9M|z==UZ9>34-Gg5yn0U16zAv5ZiE)(;|9c+5*%c^fZOTo*dZe37k6QJ#gn26D%^z0M^<0qvDxEN(e3S-H|m#hfPz>YecpMPA+OltQysMr9dE(3iQ&#<->k+UAT{uEgGtU0oa{zg(ad;7@8V3V!zNhN(aZ0qPfk)xG7Ab%8Q$SZ_O#O`6cbea!HAa#Bcbnfq8Cp?RsUOaY&UsllGLQhdH3Tz@iK?g#12-Y1h(|>PYVRO<iYe5=40dhdt`3#O1<gQS?uXUw2(SuSVHg+VEOeFWWYD8gVb=8M%Uek`!3zL~Z39&Haq>*;?zYs~SWGsbBrbYF^5}2*1=g0|i`kO=HV2ayM<N(0S4rx0CpGClP1HfLRu&3p;b9X}y48U%l#Gms!+M#DM(o6_zAF1qOg+y57n6bht<o>;)-%ZTrXz{M@Hcu=yhXX6brbZ^V^@~01hBFQws751EAAuf3&B8K%A#!ul87;vk=do<*DkgLPX98|Km_cFNLx~PS^pDQSdirfS?L+r-X@)LKPIv(+I8+-O_2>Dq$x(LY4OuJmg%`4!yVM70yzm1Kbm#wwq_U{daE^(A;sdc-%lc<hgRow%5X^HkE~x%viMyk|Rj4zPoqQ5s(kGNZ>>~w={|u6%S@1DQKGDplYRhI((Q;r@x9r8@8}Y6YZvEcCcTDJv&*KqtM2sS3cVzzz3@nc9QTftab1cm~+JRIi7GFE`(~6IXXi6v8l;aq*L>Z6^eYxro$fdK{z9>*q@iyRqq(HQWWtOpwshlpC{>+ny-zd@TCLvE!4ZT0g)Zar&?Ms2+#&hz_>N;ok{*MpwLe-P2G}?SMt;*R%5(Bqr!p(sdkbl*U#{G#gHk9~yA*6j{*~=y(ANS^g<cQBfMs@i${MN~Qe=Yfcg+i&Zv7m2qqkvhpWFsJlBfixroG29K=bYyh8hI0u@xRvdJ6u}+1_S~F@m!33p;FK#o&a7@vW`%WAUELZeD1h#l-H?Y9wCSPbLDoY(U+!s6KO*o1Q{L#6tIJdOuV^RN5{9|nefT|Kx1f<zjvawH1Yaa$P_%%b62fV0(3%A2T|6yYqiY2$cU$lnGb--%69}X@V3Q%3$=!>{F*|tcG1LwkOFAQxWNbHES$6#MZei`_(FpDY#?^?5e27b2R{3Ea#wXM+5wdSdb<KBjC{&$L$1G5vhHWGh{_@}bDU&4PJL0gl;XfJ8iW*g@Bvk%?6@&{d!;UsmDl+!1^3j-orBY~Mp@=K%}Was#;n<6+bCPc5+OWi(a`B(IUvWCe>_1EIy{S+BbgLFupIl2wjns>2ER_6PNq|3B2pfdGm^d?lTqc*#QcbPhs@6(N;q))Kocba<^-4(DHexr))#RDorEI!08g&9PBH^6!j(*L6Ocp|Hf~P6LGJS07PLi?r?i)4iZk&zG5J7AfR}mM;YysFnksf5kIOeG!Q3?QvrdpOV$)xjQ&7Knt^<Kxo^JfcJWzX3bHv@Dc;j_9>?&%W!2}bcd<Fk2=e+M{6s-MMib#;{1EH`!qWz*C#X8`^1Td|Gflhpn`9WPI2jHV5oU4p~nlvH{eQpwFx8iSb62(+@{1XxGHJ&z)(#Es&)w-}=5pweC5pV$*Q2c`{o62Nc?qvT_0|FQRo(0s*2XcS`*JS`G+9j`shDQdVlMF3flII(JlE*F;e<WX{NPedVO7Eu|Mn|~uyCg#LEV=UP$QN=Nc;@{$$p{Tv^2=Dj!{P@OYK(_yfFei(dh%&va9KkVnqo@)46(r-7_eDO2mXq#Qs`f>0@c)@F_TMQVHp)q8XUu+Iu^G}e<hWd9)-!=LwbFklfp#%@Sz$gD;jt-mxh?R#jZ**ZR((q&B=kP3KB}S1tVM<XN%{sk2W`^A@<L!jVK;aPXE+^En4;d+(^+`GZ!N#cv3Cp2w$f(I($@&^qHrx<W?$gMf-;T&?!7m#fJqZM&h-1Lv@gKjv09NA_exsf-^#n$_+o2ks5+%EvU;+MHFcq4YT7+fIibCQZ1AOTm(<Wt7$GBH*G<Lp;kt)NC>XeI@tUlzi%$I_6&G>k3DO9bgw9xi*L9>PE_0q<brz0lpIbG)`|n!5#0;JQ$Rz<J$FaWAdtq)36y1xlVFt^_E|j)u!?fvRv9L*qEpCEiEV$L^JYDkvGF~zo=AqC%z}ECcfG{#NRa^Mr*C8}%pEJk&J=VG9!J7G>BmY!xSj)YHpGa_<@8VUXY*jrQL7@sfcPl)6|&57cEcBkG^*e7rB}WAc*>9Zp;A3#?S~SsfQ;NN2D2$+EoV}lm+4uh$5-qip-!<hoE8-%oX>_kk5&5mIi(SSf6UTNVX){m&=4dh+ai=%9*=!Hk)pTuSDL<?Jq+qA`u=kBlLwEiG^=3{AR7JnH}WW@3AlFzbLh%oUa`>=K@W1_=H0RMLfV-W<h5N62<<zn#v~hsV@HqbZiJd0qjxNuWn06P^RN%=20yhR(!)7<EKImae|QUeqofwm1vA#&cJVx?PAMx?COei)$&&0S3a0CJV|DWp=-OnhY@k)ni_u8zq=L{HgK>2u1h?=7Rs%j9DWsu(5<)bu_qJ<$K4*RZ-L`Vc#KqsOcDs^9yk4}u0TXm=`={w8j+#2;#PJ2wZcoUCg^&tS#>m%Ev0>i@ZJnB~$m&<2mN3}>$1<E!B!TpwkP8C1{*J>CjiTpc2E9}H!HqZ0L<15Q`fkR{9gGytfLn%ViQ>C_Nq0Peaxj*pmtlJHee1o$Sx4Fhc_^r3$OLLq$2q+AF>NJB#r@2ZV(}Wi0%PuDgS?GgqIC4UiLD<FL)^C#UbtTBw4T1yCxj|MKq9xyZsaqNd}|rD-rYgI+P5TP|Dv}HiZt9PT*O!tDTTRa^hHC{AJ;DV-)Cewn-#NxDrm9XXl@+wvll9n3pDd5iq5ogdd(*_gZ`G*XTaD^rMSxVID7ImN{Yj`5#jg09^>fF%rgkPGQzmeNoiHOTtcr&zE>9BWC5&f>>c723ioiP_?`CDJOGAZ64CVu1(DoS!Fbt&9(6VI=vRcw<^rj;6>K6$;wdl})!PyfhlPy%>pL%V2ciyz{pVDoZGXpa))H8^{?s!$Hp6c<@&=OZ;l`waK2(v~l+gkT*a;9J+&9b^PA-r>3{F+Dko4x%iKQ={LnG9h>3mCI9TZ{^mSy-4im)7^*mD6AQro7_QPQ%AkgOyw0Awf?lvhV8q|r4n%`kBcbBV-T)<1)t-+(pA=rhJtyY@F*s}XZ64)ZzK_tD}V)J_}bc_4HCuyyT(EG-8*o6qRe`I}qVGOTawb(1{mOP|!`q9;h=fpE7tDNqNSBgiV>!NM7dsAK_n{@y<$oNZ!N+NVa3p;Vb6=!9tdg<(v(^4uFlmj?5jV`9@Ds?Ylvy~ANB(Zp2vFkV(vSjM2UPDKU3(Ha!n;f~84#Syt_;xfJO!Jmp9VG%e$;|XlNhyguNE<WX478>}Y&!zHdFBMrYs7@`>Rn6c($Y-h{sAqFoxI%!k!o5ZX?_^R_Pec3fBer>{D_6JEAP=Iv2#1$hu9~UD{p>yrK137%j8lN@J3$muIW+>F4p>g`JNwO_{8AV?`T2($80k15q5xU|UxyTonH!#w)8($_P#wM1r|otgaELJq!SAPiyFFhkcccsIYqo2@+YbFfMO)j2_Iw;*iIXxU^(AgXn&4wYC*@={EHUtyX&M?}lCJ}K$N1n>Zx`!zEfrWKRpp$d2p&4aB{QveZc=2BBFKYtTJO$yewm#C2^~&cSif+8qjF?Phx_M}OWvcQ<Qi}k^h`%a(S0kS+$&!4nDlbQnS9x*ZP7`=2*|}?O8D|eg0=e-9zh9&7G`?U=qg5uz}6?s0=<<DF~UQ75j6!aoMR;&1)9l$nxLY3L*O?UJ`I^1h!=W@fDM*|PH4UKcd^>JScibZFfTl<<2;2$CG5f+H@^4Nb9rB{TuT_v0K527Iz@JLv-$?;mj6FGs~AIDN<edwjm)SZ^Nw_kJEvKdPw0hg2CRtsZrFAw!O|t8mrl=&zDZE^icZ}0!K9Pc6R;%>5Q2w;490pyDn!jgTg&(i;00)c@mZxLK+IJD&Yds07NDj4vM@Sis>?Bt82)pb#_*RbY^(fcPWccE-29CYGBJ)}Q?1~7Q2}iJ?iy`a4cg1%2)4&197^>OICVXOZ`1N5TA@)hy(k618OoH)8gj^827sjbe=n6GXqvog;<?>sbSPy5lH5WzchchvppGGx!kE^{Gmi&LQ=O8VkpQ~6n6X^l8jR?H$!Wok1jstqxjA*##|ct6m`!@SiV1yI`vyn^gCGHF6QI$i)j#nBjKK!Wss;Y(mOuB*{L^;JF;fV1XsZ;M%2~d9W{wWbrVlGRdIC@cJQ{0bAYlzbfS$5o?A`=GEfpT$ek!iA1DEP+CSmqunZXT$hq`l$E}1iYIrs)55GipczI9e-jH{LDg_B5l+nLN(BsFyCUmoL5tczKUz)}@s<hVrswa$urV5Lf{0WE1zm|VK<A(L!p(y%_(J}5ctaoQ(BfHu_U@1=1t(TuXgT9HH~4ML{{0HH$35BJ0<!3+(aVF_$mt`y|XKn|EP%8?QRKyw07nY-&1Vt4#F1=qWnaz@KfyuirLTFUcnrpGER@KNvpkTO+<S!@IkL&ShWs{Anc;|sKVE#M0&Wb_^9-}FrRyRm|uA<iY|m!o%=U#Upy$p#dKZ>>@=TG?tsE6!+?`<&jKg9Xzk`32`_8VubccJYxyI~z~|DeDEDw@Fix5XkEt^qpj`=To$-Pr0}Z@!siNkGjrRqr?R(aKyHQpaQ;*{3eSe6+G|{bq`&8&9Q%apLWXs6R26P9uWh6&r>W;ri^rj>FZOO!z8QqyR(HBj4JVfDZg+TY2c1ZA$sHuZ@%j*8c9emi!iznIDi5t95j$L+r5$jWXsdTLq>a6XZUQ@kb6Y@{z>A~rY*2sE^XMELN?7Rj01fTqVI?M_sLh$pt#ziBz8MRH&Yc<TYs@^+i3cQtqi2@sm2%rztsBqUWCYy4UGD%vIk}KUCg%Rk_BuVt3=KdR0C;e4Mow)8-Ef46@6J}VdlcTi%Wo8R04F-Qzc_hi`BGsC0%Q-M#fpA#-Jsp1jRv%4>yAzSWw09rAvb4&vZfm<}3qzj8B>%i1N?mlZ}v*Cr9sKuqv8df;shF+M0MA7a<GUr4Xp6FdUJA=RoV9Iy2i?g45ZlB|u2HsBjm*K#=nTn1T%=K!rKqI2MMT8I6LeE8;*Li-7Re0pc8BlldAgr(R4koGK{Sbjn&D*TsPgY9j_jbf7KiA`%>QpikvSK$O@bNfC~G-_Fm*VB~ESoM2fX-gd_$%!9hrIuBH}tO&<yoi-361){cOvUTV!n91mQwXst2#)3%5pzPlvPRT#KT|##!8!EFN2W5kOiQYR?M|lY=c;7<@=Dgi?YxIsaN)kQhlOpPQDV4YXX%6vzh$qxbqMqWA^6<f>X@xpZ4zLW`cB7V6eNVN8W<aXUyL->J9MT(LENcwDZHYv3NH^5dMfu#K-kv?)V3f}b@k`VkZ0u;NK10y?OZc43p7|(^=K-T){gVoNS#g-|jCJy`{-1Jlx5aOKRCY`UUJuE8MuG0P6spQ(O|9qX{fC^Cf{*!NRlf=LYY+Ez$`G<dzPoEr6?;t4ztp)6Fj?QipNxbU+8h+i;t#8tChl&5s95PV92IPJ^mH9n?9(zFUv*%(cDjsm#r}4cr%VkTUnQi)77a>`jE;eJbPKh5M{B$2!mGvRW2>4PuF3(HdDKErW>Nnz)8!)Z=}cx>_gR%u;D6lOfFJF%10RGfle0bllb4Xm-kibGy`P+L{!hHGYJS=z><}H{>ig)^6q$;JfAYIw&k|Gt;|ovvf<ApKnYoK*dCxoDN`eW<`$}!syGjsWY@yB;_plfdqgq>lP|Np1E~pnUm0+u)>+WV^xhqQ;8pRRr1q3VurD|=s*m2)tI5>0OGSlO>9e2VzIc+|P@^*}(F81k}+vuF`pe$`iMF77q%1?PGYxazew);I5T{`N#%#ZoY_m=t5cM+Cy;9tp^TnSr8(~dk0&J^Ua)me!_ei?tubDD}zd=qz@5Hko}bAsS|MDpxR_x$|PueiRbavk$*IujF5P<|0Wp05n=9K)is4(1wRONAtu=t*4{r@uF%guP7@v>_M?#_-*)9LzYYfngO+c<vAWg*NG*b>NUS1tA1+#E&->sc-R&H>35i=H^v+y|_qjCp=-gVlOQS8Gjbw0}hFt*54bYqiSmTSg$@i+yQbcOzR%PgSdP8J|yxplR{!eGf67LiN5f3y}iaX6Mw>{pW=;;N!foqam~-IuDHu}3IYRi5t85qd)3SOzZD7cMUC?_!O=V{#3#~X9OhY!qtOmOEs1~mizh^0PaJj3ie@KkiApuMMQ&tKpnjnNO?+I3rxlGM`WiPXyKf%`>MvsV9ZRMj_uN~@!g<hdu_13yW?6`fVzqIkqrlsE<*PAE8a4<a4N4Iik$4kn4Ym8ZXY~L>P|>;&4v}y61a7aaaB5j`-A)c3pQ|%q(TEGOW0y#Y?OI}Nu{zEhh5A(J1PYYw%^;2JS9BLAkxDdjBhi`%BOb}){KraqNsZh><S{}qEjOYhi7cwcRVxw;9voJMW}I~UooI5+4kT@61Nr<v(xAz$<hfLk!o}&ETnmibnTeTe(A^)O1o+WbOS@cK^0OCkXM};>oqRazCDI+u&FU%DI_rGmdM&0P1CDv2X>|3_He$dYex&9D%Q;Y_shrD3&-n&`d1~rXyti-6C|!!9@!;rH6y)QB)??`|fGw}9AO9sh>v$M?TNJE0*5zpOL4V;jII8bJtxzjHw|fUVF|*t@|2-51I}P8?af;z?+d_C-<LCF7coU1?`=YmoSNtc8H(;FrfSPXtyl#xwK8MukU?0%uN*fZCOF{aIs6L1`zem9a_%-=32yk5|$P%j1?Ei$G){-tk&^1drXjH5?;L&t&$?34N;F#5+Wv8gBw?-_bu-*jRJZ5ia|1yc|IzJOsA~4SX1?p5`$w?%uZ3a)>lB@n}SUU^oDs}*EbW;hC<d|&ClYP`P@6f$9A@N6djUNguEAY3pK-ZbW3~5W*eAF@~YY-gj%MQcn%@QgrfyWu~MzZRX02)!x2dl3<j_)(LQ13Cl{t|M-N$4PA612?U16((ad4CGlD5)=aLW6bsD{_))6Dc|3Cg}8~nuq<l;g27p`gtquT`-<`i(5I#mYZlV6{o9vS*nrWa4x<6;aP5}PrOPXV2oHhbbwZ37l;oLaE<bIyStr+h$*PAY*jlM+ugqfk^t;+F0?*ELYFdv{w+y3xxO@^d`|2fDD4n{zcpXRp}X&s0Xif|_+U8hdKxL+O?+3Eha&4MYk5y~Y0Is46RA|vU8s36`aGv_zYjBseOm}al(IFEB@Y?=PbL1&EK?SNHuX<pj+gKjTH38<bVp##`-A_7%+2$zs_Z2~i!w@*=%aXk2;76YRS}M{Z=r8i<boa5uZe~Y#%=vm#>H*pq6k%k#!ppmL5jl(C{$KKl_VLf6bs17kaENm{5I55(nbK{8lLR`*l_9E9j=v_A8lzCz|-u#cQB0kB*}Q7j|8vwzA=y2^#SLUU(zZZ+2>=6OM@W7bmA-LC6DDi;eY`Gu8ep78npkF`+mX2&D0M-prgjisZPLuq-dLrDco6PI=|_(s(q=U7gGt}yHvw_rNL~Rg+K?0w;BQDk^mO`uPzXII?dXD6sY~ETD@8cKV7Ua#nLcli4YxP_T?GMB&AF#O@6QK3bic&08{{|lmL$ax&XQodiTnAV$;-Q9##t4!-4{d>x12=@03wOR$X8As1bHcsp@kfRQbOBfA#fwnb~KQEo1MS4;`vbj_>NLsFVA_iw|nTM6rU1Kta4iXWm`c_n$NF{`~Ldb#M3H7a{Ld8D~F7`Pyf9oU>!(+4~qqeupjLKa*?g>xmh)h&C6BBYBDAlguAwk9cgWCCrw6A9GQql(K(9$<aA(LuWZ#_2Y~Uqxy8-c<`vWkkVESA-nKfRkDn7zR$Po>~r<me-Vb@>h?#5?=sHkQrj8w^ym+@r<5Ay$8~O%&`r?~V5=k`5LzP~-OjGDf8WZLGRB|M_2<T(^B>OGJ$F7hr9$Yl<3q>|-+3~>>BKuh@wHC%j_^tU2wD4|g#5h9GXNRKy}I|>RM|e4mVkk-<3ygv*GNF%{p2!lqkJ;<Hr@v?*L3b{Q;mLTY;IVo6eFa(#mXuqOb;9NC<w;i#^o$~e`5B>wXm-1;K{l5Q3}SLxv*92WiEE%aFt{vZp0#$NMu49wQw$~t8vLgNpQ(HS}X$**NfY+1}qi|%YzkADiL6DED@)Hk*&$g^h_K8x@v2kh&ofIE|ObGE9geqNMl1lgcI4c^?EfoVM<+Gm>59j^1}~r^6uPq=XXuQ)d!&o%ZbP;<*=}+xGf<waRGRb<F;bea9TlNHaI?4GjL7xK6)F-6f}NJkWpwUBxWvU*@wlJ@FaV*e~U^b_l#lZMD6Gha;xdgXg^+NE@iyJWhqzRsI7=zI$VDad!o#t^5~IFHX)#=8%%*h#A+3Rl4v-MWQ=5NJT*_@bM~!!?nYMJC_`8vVV!T+Jsqi>uzt0fweANYiAfyi7<Quph0eUQD>g$jB9fFODYOO>iOe1Yo?g@@G;WYNx&qL90?Zck7}SkFP4HSI`1_Qxf$BWRGt`L8VvXqODP2SH?)IwbmnD%Hd1a~RY{)8L;1GHo@Ix$EWYs*v5&S!*2q*OdcOVwrq-Q|>g$#OPPDHpCZ8wLPeltPJa!7gEI9VW*^HD8;u;?TGH#jMJAvD4GjZ|=fm{DGb9$m`N+uHP=zEuifS3FEMT&abt(MJp<hU@q0ro79DvpU=1hAy}!SR2_$*;Z#@KpZ-zE~uv-9b0^18j?fl<U>{w%8gfQm^dUa#(xRs$WI`Or<2DL7vdd76yCCYULs7Keq`Sp7WXD7>?Kq<yR*qmwJB(C=$nJyMRHPtEo3R)D2sUZsV@gR`U}K64v>0E_8X6ks?}e`lMzTOc0)OWl@ePHOuv{OC)9Qu>O_`hE)pv#h)vTm&{C%FRJhsGF0}hx;-`Y!O^>5tNE!DDj3U!T;q$FpFcUpRc5J)lLZ8KBT^J8p(++^7pU?IH6h2#fs4PNLtEQ?N`QvBv(gCjRbwCA|LVI*bpk-QdqMFyIn1ogtW8p`g#AE|%Cvwwx)PHr#q+}m@3POMV=(;+qxz~s0RId1B=g&!o^*Ga}S&C~R?*no~TLX2_2J3zEl#Om&gLFf?OE)&ypG%^<1XT^-NuuwK$@Vz#?|NffMA8$DD^g5ih1zojct<*N4mcUe`BLQbB+LozrjH%XFOB0Im!+3!Lu9LrM^Y4}unsaNV$&a{GdRvGJkNh0545pbzkQCyD7dNE#%+_n;&y#nwMBK)jq)5IIW=X|1C0(|1H|IJNI0(ZjF>hFPL_aH5$B%S!^{T?^dizSN^?4f=mrydAPnWVs{`cU6h;G4z`-`W=QaTQmbb@u{c+-VknLr7N@Hkq=u9haRfsf<doYKMCj@Fop#yy<Q0XQo_);OmFPqDOqztbJ8|6r$alDQio;3kM`Fd4V=WUf_?0O>eQL*zo(e3D~%-dpE#B(u}+R*!t?iP9i0KORiO-uyPZ0=5V0M{1)hQ!-sge#2z?v)y%^`cp~#!xrqy#*<aKwD+<LckisBuQO`&V0TGj*Daz(Shx0>?%{i0)d#gbZxhAoxUOPU+0*+9s0*T9_B%{M#`p$(4W~GdVFXR{_KLp{;<i_Gl~*>QczjM$L7S$<-&dBlUBfU6Q6kZIk@Goj4H?8gi44ds|FssnH#a86pyO~L$h07hK6?9^tFJgq*+c&igx$ZCRt`>V3h(n9MG{!8EGCqXmd<ZDH~+5Mr@*Db-BZH^CBWq=BN}KpVBw7Fl7N#67Ygaqu_vyfGaL3K{qtrzPEn(s*gl2bn_c({-Bgt7l0ssD^WGo0)&SxL{0zs%cCCeJ&r2m4(-*-V4JGX`4km8a*UFB$+2{>%qHoJio|qhmqdl#W3E&9V8QC>WqiTFjD^zU%OLAFI=H_uN!f@;p|UIvGAVbHVg@_b9MJ8;O^C?1B0^nZ$xDI5YsUIwCge>CG#bSRVer`|m$RE(Jj8c(J10P)G7LAbL}W`riHl3YeE_q|{(Cm4UAxGXkyJI!*AUoZ?Sse((SQv)|H!(AsJ7mvo-tL4e}$+hYZz{-(y!fUq4S-se|N3#mj4s;pktIUcvnypuXS<+0{!()xm(>(%&Ms5GSk@le6E3n0sLi%4xQkWiNG1CIH78anB5mQF_j!VQ8m5o%P!!WhJ)6batB!f+KN~x6;H1q(^!>mA+Crc_+FlAQlW<XMVM*Aj#4n{1X|oN>C=lX_8OGZd_usTb#P5#r)5Ek$4~=|Mty}_oW9=$+$X7j^Do->ZZ`SEq4FlqMWI2y<@|e1-(8~i_`0`G?FDCW__aY_?QGJv3=I;jfX8YK=7$}mMx=G7F8|;bo<PDWI~_NlJyeDhI7ncl^%F+K3?$j0FHDY!z&_qyx+-sGXdrS*N-D%<#nTCL*WfZXqU+oYm;M+fPipK=*u<9P9C}M1bODCnG9V3k4ti1M-?ye+b9tt?Xt5ju#)Q_0mjG&gdqsm{#D`>HPB?vfq_Cl#qaP$c4v5c<QbGE4slKH2<-%KSi46m{ufsQ>4l*$@$su$&$sK+SesEDJyl{oeR8w#pI^VMS@7>Bc4{n%5;?J#ysKland<jb5dwB#5As}EF1%$GXAYlZTdHyxFy!in85?H2a@M%_z;c=XEn;@umHn{SFk({KVXOhcn&(ft{18j+vF9OT`EZUgzOy(jkCY{GgmU^er#~4%m^aL6Vz%>2PY?*EH{|nZ4E2=Gx7m%($Dn4=_IJEz}-%SmYppXNBmA3TzYr+WX*Vb9$&RfZ(1C?Bh{U}AE`m6&G6{6{2CgkDV?H@d-P#2DZN|duiri(@pO_UC7E2$7D(bT<8A22OlaUA9LK{T0!Yy{!`QNX9M6k3Q>lo`*tLgXHV7FM2ceS1UXP5UZzOFP#r)u08!ZV)@HFm-{E9=T$e1RHWX(U||7sRUPp7r#9RmrRP?oAfqkjgkI)i5S|*d;~>7ms{8fG%O%5UsA)tNMuPlrpOfxas0Zk^V*+^y)elH$-ImRnE^c<o|^<LrJ<G?zw;-qbBmktE9vf*j|!n>)4C+QtNnS%kP~1AkBTHMp>x$irH0Z8ud8CYsD%$HF*M!-a{3y&)j;BC<LoxF`v$&1`a=MF&FV4yLa;GLV+nY%sWFWh_Ial4*ZrsIoY|oL%RcN_{+z)k0n>b>rs{Yrt@Hi@C#w0wVhN5x5Ay;2J6bd74<wKrRB@RSb*6Jza0(2v5%x<j&>l_D&WY)I)KEkfU>Q0j@oMBP7KuJ>MN^199V<1ZoPXx8Wt!-n(MoxZp;{rKPNZMi_(!m#M5k}TtcfCxLnZO*N)*HmsyY5dKU?tS>UwCsG|->C6_ymI+$cd*L}|&vnl4R6Y5!%Tr|`1qQYO?!VQ`t&8{W5;MO(ixo+?-44-rlp0(4(Olx+qhN=oOgrb{gYZcLlD=8H_u;<R%B6SB-NtSpS)$+XBE%(VDl<6bbB>Q~b`tEoW7v@f<S)o=YyO$#@zX%Qu4)1q@pp_sKl2%lwcE8Fw{T$M&1Qw&YKh6J^o`PTUvf5I?)!?dQgdN#x?F5gv3T;TLaw*+|_ig?^_M!M2(uu4t%m5ei$!LaDh1#Yp~%?6^F+P!^O+Fw%p(GyU9dUHwBr}FjY=}wA665oJ$KzoZ6G+UpPk?Y#y84>b_7NhC#Gr_LKy6K+`=k{CDbgzgpcGkdiHN1v;$=Ms3;o({~mtD$lonIz^W<#LvCxjJAlYrPq$zJV}shdjKlL=>!u&h}cY#aL2X4s*m;_F6j-Z54g-RT~20Ua4wkZNX76$)jvF6SOvptix_<Nq0ndP(R6-cs^KbHap1ON))Jx~S-B@e}y($WyjfGaEAMsf*Lz^`+kbCzdI_AxO}&(mB?-C@@ON8n30;6?I2AXC#MaHPqVWx|HaOdy4dqrpq{QzMf(?wIuNr1ssm@3FT;-WYHBWBnK>al?)E@W$$?<ziIo-eJ$Pw)Ht41AC;A;q(-;gcp||RaG}rpkLbu8x9uZof~L6Z$P*}H1dE{EA~z&j$2hyUI4vj(RGJ3_4(vu`rUN1Rb!_%A)GpRuG!{Ob<FhYShq!}7S)YYfd0Iq_J^7rvxTjBZ3StgS5T`{OU;*AeWt`~gRg3<9rsayvaV`2p(+cR75VW*+HPXJM_*NrfG=Y}{0ciG;v`TMl+p3&}S(TCyI*%hHncaT;hCcEL>9OHTj=foOgWb<h-|=RETnDz)S-%}H5zk(RP{h={q!%}kMs^~Vf#oC@F0GSA6GAM0eOFgcde1wB%;dImweT&+N=gQWoP3Uo!pB8vWD8M=N<>*}DTwpzqO^Z;jGBETgYcxzO<*wlo|>PEpS<hAQhsnMx%L`qDK(I(S@2&KS@1_FjS}ERE^0G~J16#wlJ;wuhRaexVl1St688>2fZN1XH1fED>14HO#)ZSzz_iy_2?|E`LSPh{ev|pviYCoFd5Mqnar1qd%7aWd=sN-{XiIVHh%(G^Be>z@X(MEfA6YW=*!&KGMvQ8vxD}Q$`%c4zNcl*H{a`24z4&(mVN{1;2<o@^cea1k7}->@g6IeYZL+q@8awEKL@g|S+_lWuACBRFJD-iR$p#f`2KjJ<hbdoCVf~$PKqav0bVoI1ndl^#HRqL7&5to55#b4S2t+>&28X|fl-IqDe6F=x#YsPI%Pg<>ORv9~n8Ii@&+tlpDDa5O(7#-9AHLIw*hCh^sk}@fn2o<v-VW#sA{$&tcKr8x0=ros%tC<|kPVy`(Z>-E@1eoi>K)o(v#0sEj_^z9*^C0Z<zMCrt1Uuc%k5hWdO|Gfl`@C&Y)8FvDirn`3)G5d4xVy5WsQv~E9I)V^CX7mtv=ik+!O-N-g;Xty80>aF7^oZ!?00)LsCY^utDZq>e+S$Bw}*I7nltC?xCbrGz9cU)#3_MW~booFEHg}^#LNRP=&3D!L^)<xYdKj(*Zz;b6-fKpWhhA^2_Q_=0gF;^F{r^5|}&{KMisl8i1=<*}_gI4<>~%^`kW?bqrZZmRUs7{9vfmLjqi8g!`3-Wa%hc*h;lAUrId6#j_UG{AF+i@mk?D5r;;J#aQ#uq=SaW#fY0bifGYr-q49b(BY+(*;?cpwR^6W2dIrLPOCWscHJU31+_~8vg6+S`HwTtwXHF0DsDqDSA^zzm;@FT86R$al&Dp_-d1~Gu`f`A^kwIWg0A+&926tewb3g@nyt!*jb+);Q=ipJHLpRY0eaG4D_)_28O~T8zB%f3|LoSco#(PL^sE?|IIvq*lP+Wf)wE+MBU$s`D$G96hx|1}rvS(&-ATo*MP;gpKim<v5`dCH@!r1d=lQTh`E)eiw=rfqOLyPe`HIeaU}ITF#L3bYNc<9lJ3vK%F{flA#bje@=+(AN&%}B8OsN>E%HsCXJfIE2w{6mjjr~-&HopK+J>m*3gcL*g!d!MZnsZIeEwkV7abRT9S2j~Pq?ukSnOxJap=#<t1a^c%|6#>+96+Rd$PQ{SyKe4fHc9p(fMjTnjADCzgEp|yKpLIt%%}?786`o=73MN88CxV|7PZg~1{Xf`I^>6*cc}|Ks3Vc{IDg8hf^aR-8QNniH~{1$BdLV*11cqbHAld1h^P%{d*(~y+^ud7UGmFM9!!!4y)W1orESmJ16t_+YA1c30(+5Ffm*XOuK}#=B~o_xrk#=BI}uUlknFE0iUM54xj6$d15*RjI!_&~RSMr*^k*keTC%%Gj{QyhJHlnOkeXPRNkthB48nmw5K=-+3i=dwawm7f(Re@sAB>U!ilRI~Q6q2`9vL(yu9z#G506Skgk3z4ga;3(3r_?JVjehxJjsi>io$IZ3b<XY3+t-%U3jALG#GNmtDHmudw1&gGV1b3gRzF&Wb4*kRzB;B&(c6hr(bKl7cS{fkaS`~RIm_X-OJ%%pL^d_U9Zj=awjk*G@Qd(!J@tieH>q%?xtNxeJ`f5!LM^Wq9_V^Xk&vivXRQBAK^$=`6eplg#BEE4&m$PPeO=^=6YO?`}IYvYk_b~`9LHFkthIcE)*{J(wf7uxc&XQo14D+CM?K2DnuU1d8_4+#v{IPK}`yRv&;ozGNLGoq9_XxC@3oAUbx_n#nkC&M7+m$M*;Wuh{}nOn8-?JgHjv9Cng7c#!1yc)H$gULe6%I3-6C1;sZQBw?NIn1NP&I=})~I1eEAAqS_CLG#&X8a!L+yevPmbN-3YI0!$!+g0lD#a4Ntt0$F_k5WuqGY)~L1fdnuYOCe+q8~BUwpRNFpkB)t)LH{?PPN3qk+-~D}v88uxczB%Vgzoc0Z~+Q1n`wYdMS}$j69vdX41}QmN2YKwL0TwyfQtziQ^%tt>+}sWXaL8@GAWccbE!3Q2r{TZ;glVsU=ch1*ZK<ZP&kviZ3;}9rG2$N7y_msIz|*_p#d385ZH{Mdz=;ajI^nZ)8V(*pAmkwuu2HKqn&nkls>1F9lugZrL?lrZ#dg}Z8~MYZI>V2<FwJG&sZUq{&ULt92m9kvfJ8fCH$w+ZEfgZt)+277$KbAw%?t)oe)ZoPE9Lko$xz0r43!ep8c`9ZGWG%D^t*VKm2H?^tV;Ymv;Wc#=uI<6mlg@NKlw?Wp}VQnmzv`9a>678~^TyE@8KQ3pYd`4()X5^kwuaXZ@CL<@bMd`5r5+mh!Z=zawTLtaUnV8)uBMy&bc`7Eaktsn0rpItRwp=XB||sclPROGsP#TaPWNW3}yjOLyB(>HAA6VSLWCZ|6(tu-#k!`^0#>({B0J9o9;1A(fq^TTZJ{<+)glh!K@~Sa!FFmgq~P9NQ&w8m#b}w|x~ejNbh+v<Wm`>(~v(*l@o1YWIutJ&ad%${($S(xZj(WztH`pZD`v+t6cWWe9<7GutyA&R1QR9i+lo@yFTIgv&VlulOz28RM*YT64$7<vq%XLeYTkz|veA%``2R>3KYlk((}kAo#E5)6rye2#JWw*fc*ZZ4xn&bVi47Y8N9Y+iVC~<Mhg2U-Pusa<ZH)QcA5)S_S!<=_Ff(+}t*%C@3B^H~65pe6(tMDWB!Lu0K^!wQNu*Ugg<X;Dl88V?Hv+u0aiLDPe4_9dxXq1TT)?;HX?;#rNRt+JS9Lt^f9qi=WFQnU!Uh`}pVTPvnDfAB)rc&+^ZWGd`<7*C$Mb^I`dIYr(#zTdL70Mr&zLpRy<X=1SqTKYP;et}JK6mlf7%Beh)LrMpXqZRzy(N~QGrvdT##v@k|lV~?oVaz?jayUxm#A7{g8{po})Wu@$Y*V^%?gcO4`nY77X6USMk=xH0Hds~NUGI2=;13C`$-nbxLO9h#mC(A^77~BpL$Ie|<1WWlBb|;({1A~mu<#P#gn=n>i!N{J8(<+y7*Hy(P-?b`iHs0M}@WDnOAJhGi+yi=4XJ{*2h?sOU0w~SI^<}M`R`@eA$aNsBL3zP>L9GEQ_H{X^ZifjlxL||Zec%v@dv5&Af7$P={Z%U$X%741Nnz?L2UD$gAQaDE%z&wC85xAbH%{q59FXZ91OiPD0?8Q}f-21Jl_$IPRPU2Ikdu@D1!eE;3~Rec={M<#4re<2Uh!DOCa+AVn$pes^Ka&MHmEH3ayH_<R2W<`w93NsfzN2N;TW@|(!p*A!!$au!S#GXK3cm2ARzs_-E<qdRxP1<b@gX$jzno1wXsDql7l3Jfx(i)Y4@W-n@k`;-HMv-gsOP%n^-WgU}+R13y=@Jq9m;}fUu!QTu0!fu_KXg_zfR*L4&j-R7*fA`LMnq9*=Kk@+Ma%gyAqcLXBI?U{NN-9U*Gcp-~v{0ICm$HB8fGny<RJ)3bn}jn?|Q!JG{o+Ta|QA<H-#5|<@7E>TFsAj=hjBtq_nM3p;vM6RUK>;AE%$4_g^g&Ks@LJ40s7Xq>3Wmzni$rEn2AlpSz^bM0oZ*U8PNodltNSG_DEQo-rY27P?v8*eUu`m|qL>5Ux<*y~&i?f;&Nw_rci(9lbH*R3xz`bGK5QxL~kb5w`2O-N{BZRr3&<4;yZ}zJQrkX?+xKSt+5XJ&o;EG7AoCT4}f*tvAph_gcAqfUaNTLvCf(a%}Aqw#oStt_w*~I7EJ{&<E9zdX5-5W7@U2MwM+$=k*T@I5zHGX28(qim=rqREqnBq~q9t$jw=z>IjVfdLF$xukNe!p?KfIy%If>e@j<Iv#F-FNkM{UHOv?(>#yJR6T^;$+;ajg-xJK`!Ko0B#1(2&3E$#XihQJk?_lvCN9NO@5Y5ZR714ZkWR~O%$rKE0fZ#E2}QoIvOVEm>cXs8J{O&;kpW@4OT_P^-)oAi6)0pVQ>}RAN@VZm~mH=nHp@z9SQ)*SdmI{;Hl~LG*5(jOE|muzS|^Khe;%=IIf5)n#p2e4P(qP_Tez=dRnWXf_rhWR4_TKRoBP$LAmCwFosmYTC=#|VO99?@d3FwxRAr}U!0dUQAP#^MrC2RpU<aR*MVTJMJ`e3Q6imjF=Q;hCeBCYQR>rZ<u|ob!rFn&btHUiW$=QUh%3$lVNr-VSewe#s%vdVP{xc1SA-G4!Vm$zc5#1gD%UK1(^9oF^qUcZF(NRA2$S25Md4P>jMdyK3j?KJoVm=_LdxO#$;z<b27_S=G$<GICm&0%m48l8r}WNzu*>c6&7xc=E`CjlMm~+?b-d?cNfTmcO-E}Bv{WA!%hb@4LApu4&)8QJay;S)i7dN0%bMk(xy<A`xV4Cz?&ZD96x^B!o2k1TDMO_i-;xE(K0YOUx3iliQ^+6hbB>hv`_q4EC4>``8>JTG`_*3^((kLMWx0LVM_Tu5dv$2gU^Tv6A}mUjErS_@bSZ@NMLups{h!_Asgv51+TNw2;k}ajEz9S2@<%}QONX;|eN#GTL4UtKe5H2KWR>(~G|WvVBaVMCiSsbNmCr6Gaza8n*`?)VQ#yMGR{LO8M02!SapvPn%o7@89Ul^>lL=K=1*<0T=+f%e>V45_o9w~ur#rY*?x%y0P3LafW;1Hf*Mfbd>k)~&Oqqa1aFZNrvzbOV1cFDqZ==yXYIM_vq9m@Uuw}}!?6PH}c`_n>Wm$D`%bG_M#|@Ew#>WA|QFU1!oEPi@@7$53;d?Mo*wB31g$ib=WjY|WN+=CZ%j;AcEEFjnn>ZMjfs8X4B^@M=43j@;B$>OJ#v>yG17o_Eg9me{ETHgYRrV-%z~JPzrrF?3(loO7>`l0pEX%TNRN;#7UXp2Z-Nv=aAEs7a?PH1DkESV_4Bm5eEmT)iD=Z*Lz_4I3VdBC9wlJ|G8fg-@_x9WxmF}%gO%#&cV7!#+k)m&)P=>{zKUvP+;E&$dX1bBBHxUiV)<7MOZrfx0dEuTdvNV^(5)cy)AUNjWup(B3Mk(i=4S{E0fR}_lwLe)sahj%2<zt#ASt;{1Ow%+`F&)N;A;I1^<H4&`w|bD?r@nWi)rXA+sRgSmUjC|s(k*;<HuYV(TQhfX+v;=i0`JC+-36-)qLMJJ`a}r8WMaA<CYlG+F0F;!4O!Jg$O>U#G#7dJNlXw=1SQyD11f($jMbYqmp;F`+IMu<I9$elDb3p8+bJ;*LtBIS?6E(8HF%SyMGNH_`}H;7s=VX-=3!>XA5UNe^iF@zj`(IHM6|QEx0PClaQBF|6+#f7eK~Bh)!P4bI>bvzYA5V-V(X;V$h2Xch;Z^ppB2Iio0Qg0>O_Uz;V~iM?^@jGc;MIeToL{hGE&N4C-o}XDa#l!!Sg$?*plUKHVq>^3|DxR4FPah53mOhL?V`2lss9ZWK(ziA;KiB%ZCQ1JIZ<BmDnqBP5#5hlGUJ<@UlpA%{3?i#wjax7n>jmdte3)7@_-&^3B(MJ^vL#Zsv9}nah!;)-)ei%b-zB89gJrxVY3La%uA0q$Go=+vr2$m5d-zaJvwgf^Uc9vo$PC0R>tf#~yb*R=ZleL?61DOJh#vk=<;x;WUYIu{v-DmL!t|!XIw;W}3~2Lop?}9&U#_9tMV{fwR%uWEvUB#Dxk7A)`vAd8k3$S`3M1MkLBO9HCGatP`l@*U2rK0RRB>0n<PL92^qJB=T@H7z&akPxL)>Vo8)r&?MA2A&^2q1hEVw%s^s50SpLWAOQdXMhlCh$zdK|IkI}Ofe2SM2U}-o{B#?}JNasb22j@{3zIFwZU>7Uc`C#Wb1|;c9;af?2e$9`!ZuxE%_zWZ(&h$vCy$5wCXci$YsJr1_$W~%i;7gAnsr5Jo0Ir?v?zH@8@>8s)#a};+7`Z==e?4CT+<dQ`GaAuv%OF()H$s-znDlFdXVnECub#H{sXAXYg#^eW2dXrX4m7MQhorZm(sma|6Xwl__+(R`bo*t8uO3b-ZpQAUR#`1R1q$z3LbsH+pM8Le*s1m@xy82ysG~OwBk$Tp8R2jch-JC-Wg1*&yL7@B~C}W#^k<uR26cDyZg@(vvd-cZumlZ#h%cN4AC9|x{;l>b%k0p{`6*LHWDSBmuU98ZaY!le$o<<WO#U*FJT6+2TV3c;0d9N;kyF%`cp~G$l4d%6~6Rp0jkI$g~|t}&N9qZ878|yni9TJ59~!KMk^C;+FAM-cTw%+u0C&l1*4HS=OCw*&Ly8%l}z3Y*(yJVa-dS}R7ykRDX0?xM(Q{l&)e~?s)qqs4z|9ioiKVZJ_g1Hi7`M;j2yLcPR*^_I6TwZz!p*Y;rdh;0c-yXM-@5GSm>ilaqOz<9aULbBdG=cllr*=&`P}IBGSYt>)uE)?Q0-6zp}?PLg$&7YdSBWkZiY6YLX+?n+f~5%PU$w-YPNe9xz*N3s_ug(H>R(A#$>xgoMxWH2uJYE6B+dNFtp=^vLSB;;__hdi%6D)_d^7&)$s}YB=Cv_Rt(W*h;55(J3;OPEeML2;r)~gm5A`qtY4ow{?~zdKylKylLR`Us3oIxI}~1gMb3>QDIj{y^3=Fqbv4?l@PQ@+GP}thm&MDXrRve5Xo#|iE}6Wxl*#>Cow_YXR%_Pb(AzPvn=FUblbUdpg?iTRW7~FtMZIhMyb^Sd?=$XkHjbr<nEy9cAIHIsM=jz$i`_tiNlDIJzD0>akgeMPdd0m?4erpCb1?!4`2vc`7n;~(9r;+!l$XdunnbF{{K`rmRAho@8gC5qt%<Qpn{{gm>GaLGark^C*^XgH!kP<oD<2nBFy^Y@|h@K6jS?ORl-J@vQe`QWL$xuI3iWA<s<Pn^`TH;!OO&vGMw7pn-sUn_&kw3AUScuzN*J<mq@oPo=F@FyEo!bd^4EGp^JxdZ0SaF9m=_5`E=N^R=u&Fm=36Hw`_iRB?r=ko^e2gu;27!Lv@IY0nqU(dFIuPbqTDh&VL9IDqs5uDSM1XP_Wp^84SBP4Dtmy*FQl3KuiU!gJ~=l=U8Z||BEqgic!ol09FM}IYp=s6Ey^Ap9Sa~!WZrk)`LOkxQPB0p%p8e&GbIk7O<<#f;`nSgwj0oa%rxogD}MgfkYA^mTn^vG{th^64nIS55kI<*CB(oX63DNI1UQr%E=AJ&~tjsXt2`Bc#8Lw!^J!Ee5cL^rUR6;mf*sWn319-nj?DSUaN;GX<RdwA2cU@{<C8WC=t^im+;X7gXE?O;qV++o_8aBgYz?7Qy{@%a#~4Uouj9Ls`r}To67w4BhcHJlMtQS2!kxL$p=yTJ$j%FS=h_8t&da5FQ9SeeNJ?$W2|C3+hK-n)DSUf5Ai@@=>O9Z6fWyg?RdMU7I~fgn&Dtwg|<=A%z1oc%{419w2~`MOQy~PG3SJ<;UkCifz;-9;bp~0ae;aZ(=qDZN~<~$r<MsUqBfos`qh#<5Ew9OLzr7xYlJB_sc-`8fs|dZwhrS!Q7wrNu7C*aQ4>j`+n%;dXCp{I`TcTTzu^ily!R?RE|fcozgu-IF2m2+dA-U1e!R$*q=Jf}yc(Lqc)n*d?nr^A=g8eC0@Ax!3+T{AGvwWhq`m|J++RYK`4zL*HUB$16G8{25UL-f*B?t(zgUvKZufs_f|yryH{!GcaX6ftq%1i?)a}ZM4&OXlwqF2lQ59JwZoP?>iY(>UCn;eWu_!E;-Ax{O?JH#mSpGhCFm-3vrQBz%0;|*v<C87J6a}QLu!0)HEZkk_GW;3uz=U_0Z?Dc%L&f!T<oIvPRo)A&h5A>JO;?a!O%PB{Z;;*`<efcYpq!Ljks+TzVo2hBkyFSJ{2WIJ-j}W!J*xBqGMal8CrC%sTH(GbD6!@j0S&Z4%^5&SXTZhp<Ir3+5TXLWGe9>VMR*e-)NnhY+c&XQtgZeef++A?Oh6fJPZ$oetV*6b0E5vf0v}KyQm{{~71;RFBXxAugI?HE@;*3pt6`%zG2JiY7QZo}e)IZg;2;`@u6$(Y4eMZ#j6V{~V_pG8x3Evx?qR#H$xnjdZk4fj4v^cA4PL(iXlutWLp}z}pFIc%N>#stM9rU`m2_}7bUGBv$4vtmMysu?N)^d72sVM{AqoT5(*X)fG*`&Cgoea0y|Km$l*AcQBktG#z)OwaGqI;pKlNi8dU~OzPMlGJxonqjDU~kYg+bw!@@uQ&yrTIoWfJT)`?1=V51~&B<zSOtL^bMENH8PB&*dHSimc;{S4+_T)D5-rWy|Y*8jkUgfL_G&H1M8kp+|(gtB1e12N#@{22c-+6Lbm-*Qk9Q&iTX<R(S<BNv8EZ1|peXjb!kT0<Q$-`%T)L(ByYdLue!ihJLbt?bYd_Ugq2*Vtft5Vng65mVa=lxTsCjUaw#9`C)D|5%)7|?OgQ_GcBEeRHJA?<j*<w6c!AMnVwwx=*gVz6~c^;KV?=Zu0<`1p?p03AiG_}d`khVfeM>1#3HvZa^~N+*aKzMT5n%n9eqZv0PLhmzmv>)<O<k`D>+WMyfy%KZe^VWl(U9O2%PhofKV9xgBA95pJ4Vi4UA&5nURFh;~zM%RASwUe*R8<0vp<|oROvfXMm+G+`owwPOoAT9%Bgw;V*SJWTcl9cW~|L`XA7cpydS8Y)@tAFSc!uAB*n&(R4LXca26}EP^_3;Bo@-Y49_j1SgX~mayd}viT#RS=i$+PpMVw;)1L4?;@_e7PLYf_fTMc6(O%?_mqnY6JK}-@*qY>R5~kT)}cMUvS6*Fy}p4weCfVyjVEb0RStaFmO=;0$J%`<W09^dan;!ge!F>l^N*S#h>^d7&o`Ml(i&z2YpI*8#>BuKqZ=`6Y9Ya)*0<Emk3JcqA>RNadr=mij;wfEblk+!c6>y6mZ@H(hG7(@uMZ}IUVP?L_&xW-f;s0*Md}jn!~I^Fw|5wK`ISb&xuevz$P+cO(AG|PlGkKaq>WL9{R|4++h7)}<TAOQ!G}ZDpP_bsY5>~;|AbsWuwJa_98LnfsL^L&v8;_UQSjFZhR!C?GLTC`Ayonl&*r`Ra0T`b_e{al<FnxrWzAKbY!u6d)4ozm&JT#U(Gy&z7U!I>R+v_S`*<{M=0##Y=%HPGva`E2%`O*VdTC<2drUoy2sv7Sh1cy@Yg5ppZL$RvmO8{W`OyVlvLuI`$F}}mGco_+ePI61>LW;*r6k5qRjaIl+3GJ<myP4s@`c$pCnknYQ-Ipr+nRDUst+aMAl8-)82zX@sE!WvU>FqSGeNchWOxKX1YuQGhFDL89T2&}c&#{jbq^{t30@>+jJeJz&V*lS%A4=G6?{`o4f5NRG(5x*Pa#EZ=K;7-dV865B?@Xr23~`O^Q{ov+607<_dOCDms?O_sKeoN-(jKnw#bTiz6&)eostG%)M|t>_q3aCy$#$dD*sw0UfzWNBjdP|Nn}*k#Da0|rQDko+B||I|2E?1F*&v*E(i??(gSMa6_`Mpn2Hl(uN!o$4bo`@BuC0Qfc<p3pH(tE`|-wH533`6)(@Ph)WelD(f1L0++YOwF93RnMq|*_ttwx<6~q$sfyS!#NMQrx1fcL#s#uUeo)9@(>@jq$hR`7lLp9_Ym%VzF#1)3t&%dR$B&XqeK4yu%2lE8Vco0)0k{c$#c7fyY28^8vvXJxM02*R0GOR<avq~dRc89z|ek>1#x;*gbmVZM%?f59UiS+7={klcn%PE2TQRPzE!v37W$8w7A+9p=470bozFdXz@=s|8!ZHh*+n(^2oEBB1j?CCJdC}!|+ENmb-=f%%Y#OB#)q_750(vY|!zgXRiaVGQ-hI;AXnHMx|=3Gmn&Pj3;!2h@ptOgh<CqQ)Xk;m-rOdn#|h{5<$XgjoHiOL27A0TSbg}Jd-9H_()pmf>HP=7c;X3)RJhpnaakznH)Ie0Q&cfAwI9y%Z62xXCYD!oEmO&4Y4R{HP!20<iH6#3z}NBp4wT5a(2j{gEBHS%szp5tq3U%^|?sA>{2k8>n~nJu0=A<AArq^xR_JH;iBG`_3w4IqIDWMW(vE#h^YrELRF0z=_8F6~GVVEph(D$@CBzWe<q&cq|D^K5K>et|rrw40MD_~F+iP(I`;7{uP;#Ac%IZ&_3AnpRqpsP<vFzC8ZP9o8#Szm-%tpw`Y4TW*c=Shemd4@rz8hk$g6P79<?>?5f&O3!rgoDWJ<&nlX=54Gc~R)CK{i1o|^1^%k&Z5_4n?CduMxO>^egpzFvCUxTX8xCT;Z1x}%o1_rF*E3`Rh<_U(qS2ti+UpM*@c0XtSbV-lyGc_qY^+vh%(SodxYn1yVd?Z{vAa=$Ge?et2LA6^CM8IRt!?t_YNZ5F*P5t1ixFMM5k_aP?2v(fc-3hIN?UI$Mwu@9YT&G}|NObc1;D7k2$Hg>c>pS9Sb2FFt(*r^USC9lqQP5xg9+bPd?BoDJ4i~@QalJL82@q3?<WWkb=p7;f*gQ%PF{<PWQ_!eVwLLPIR4IAYwQp?vrK<r@BXCN6QZdHf&q<mWl+|#yw+ABWus2y?pBZ~`4GH40K%X_1!tGZj$No<L~_EZXQr?mf0@_<g?a)LFW{vI`U!Vqo$Z8F^l#tM-Su9_yF4Ha86~(%_=3kO{1LmE<ON1{1yTwkyuk*EaD_k&5D<?d&L+B2Sua_HDBX+d)Qv+o6xUK0V~>cGrOWB|nrB)>=#oV;iv~Oya?ssFz_9}oQZZEc*66CGY2m;$#~^ep!=M+<wLjt3Qk9KyT6qhLt<qeH(&4=%i|k^jKNe;_=Gli|(zIq3TQ0JOn`Zxx@HQ3xIVe-ptjNDSMkbnAoUs1}t{`ty%kzdtyBDN{u|<e21(T&1)oy{0o;c?I(Y*|#TXVE(e=cSd7qoa#c)llQ3D>|0r4w|&JLd)fKl@r>{Q<;ui5RZrAdPSjey}C$A%Oe|UXFziN^tTzIz6Bp$xa~n*;Z<@2{o20VHQ2d+nIZCI6}C)N48XbHrUC^X$A6vLiNE-;>TN8e;7e*Vw}TgRFzqbzFzP6;E;YJjFO(><phL(js*s?_7!*ch*vaK<HtZF7$hzbjNP5dq=rCu)?NZhLf>4?z09r7QlBjnyIND>-9OUs$4qOKNu$C$=x2?g`j<U|5)hj^A3(zJNxcVX9^YqdeC19~c4TPt!^3*C)iadosc)pcv1Ft`OtV&KLbkFI79Qzu5vpp)_9m1Pkf~7?mm(Vr(vf`;%ntTHb*Y7g(>-Fu&lS}m-0|x<P%CGG1joZy+88T{NhDS+Rx~eXu1+;IOO-OrK{Y7vAa%kga+p5kd0n3ZFHpz)Hr%epvNA<Eng6F4G}#x@ll`+ujL`T<K?aKwMu2Y^(Fw9+>&itmh}cE+Y=ruJmzs2p%DGmWaxQJTD_L*)$Fu2g93^FLv$~n&>tQb0Rdjpr#e>o(q2*H>$Yj)7a<-K)5Yn+Ujej=(3GwsP_tPaEPOuCM5P>?><f36XV?h&j3!Gd!bbJ(7ZO2Y0Lo}R_^R4aGR6cvcIrMc2_b=e(n~)<R0;YF4OVBrZ-PXIoCYjX(@q$q<08Jm_40_se9pWcjz;{ANN$dcN17>S7$ok_p+cK^1hF5J7y?L7QV3TT&lL8>J19vM8TrXkbnx}Aq@?QUwpNUnvMNqdVFW``bWrwU<Euy>}6$_*-=ok;^=%g24^Xn|79_S)mBL@OICK6%3cEi;WYheo=5@+vhCEeoTa~+;kR*IsA-9rb!(1y%hL8II&97U8XoRZ*v{CshtfweprC|>)JhB;u1UPL2PprC9hW}fn5L_gmE#d#Ug%*rCrk40V9wU~0q!Rl(~YcVW|J^+~z>XK$E+zQynAt3u$l1JF18Qfa>sHZJ$ap5mTt>ZI9Z;aHUQpbKvNcaSpTTjtV+Agt0#+seBA^7PzhryQwForQhT6GQIz>3I2NnSCrK)As#F4P>F#Z_+h3$0kqC*^QO%tO0vmU>TEp_{`&e~pZ$@D^8JrX1U@=oP`lKg%Jq-fxB9T~Jmp03$U)d6tbX>s1fycO)y=2@wLnd)BwIRqaY~5+Z{^+#)6pVM-z_)9}1x%kl9Za~kfsFvvi_-81}}WmgzX0@l>yV7V`{v3wd;p<0Yz8I_)b*Tj9O?)H@8S|Vvmm%nfm69deEzc1l{iD75m7gAi74KUxWaab^z7eftnDh=sVgsJbNG>NMDUY2Sa<JX%RL@;!$>T$L4pd`3pnlqIA+sXWddlNhyy~ZYjC$Wk$d$FlBe86Ip#=@3<kmV>@G$0=jGsU}ZJER~=ZIj_i@eA3$*?`PR8MX}sMrQ_lf-3S}j#7Rfy9x~BUIh{BPwU0dQ>yZs*uJyFp|rkb&7#8N-OoOV2c>5Yc^=s{7;rjGxQV^XgA{gzl#9le?C$S!aR&d#z}*#=!JpQIfx4$uyy>O3kr)Rap!Pz-!3XeLQ&e>GS1TT0Z%uq-9O~5dEbrZ`zEi($s1;AT3z!13%3<U@;wH4$AqGGLa-#KAB-91*0(>vv`xuVN)Ix_PH_y)0bkiZANp_mjf2&Tj_bJvC*}$fds^-(@u_b(OCM(8?W|rBAV8+m|r$_DhLmMO!sPdsC;g>E>1Y%1k+fi|B|1uI#Co9*yc88~tJMOT=(`b=1K5l>a&4Y~o3f&(;B{wa*?K>8=-S2``l$AelBW3;6HhPNEK-1V77erwPc?P9n4*pZrOjGX0fPzOVfR}n}WAT?WJ*(4rOvNEQ6`O_2@&D8WLuR^%rcLp6RNvpR8bd2ZjX)!p)dSh?rd}pRGeU?i+$7yCQ6Y`;0E9sgQr3|(TbFOx`OWKqhSnPMT)GwvP5+BH!pe-!GVC-h>{IS`aPsU7eN6Ey=+16}7Zn<&t${L~%j-VbRk@ck#s!oaNVsjvJ&h?NC8RNLx%j&LjdfuJgvLCNVhCaw98>?4C~QvNs(fP~6Pt0>|B5rN<aP`~B%sg@k#`_ZcMBTEQ!#6%EZ>_yLYypIzD!V_OOU#*+GC##IQW{t65%NQuy_g}N|8}ec=rA|<#lav2(1gJ>rkj6OzTqaH0!chvo5i9UT^L_n?Vd(mqn8#B2|~8a1|L40_iPdT`)0Iq7o%!KrV(JZ~g%<O3g@YZgMw52l)0>iUWK&-8U#v$Hqbfe#54e1oSc)APQ$46nXA$WJT9bmiipn<N-ONIMmXDQO`cUA{ARloR$xo1ES1xO3*{LW!CZXm2|q7oZYS$uy<q9Fv<CHdO1r#r;8W1MGQVZW{_TLyyR^LS!oD2;k<!A#W9#e$Ug!a55?yr!A-J$8zU_?^y8xDJUqc$RS{<nbR?)|V|LHNSt@TAMHa0I-bX3x>P#dk#QYK<655<3aX)Dq`x47mur%>=YKCx-ftu6HT7_w-*!eu3$n{WFG1531TJ6Ki39i6NE^q!J_cW0K#wi+{t{Tsm%mgI9jA_p-5x10JyhK*YY=p16v&?kfkc}LR`(dxWP0lEn_lL20{w?wDp15uB2_wAnfLxLD4&;j;`=L+1r<=>0!lHnQ9&T8t$)Yqyczo{}fXr`UfL^G2xB^#M$~X%P#KfMwJG>wz+&$qv3U#WNV6+#>%F$PW#yqZ>S+rL+b;Lmj^@I(?bO;jLuCoqxX=2@qH4jRV;>7xcp3hLD(NN@+(B0`McjM^lh@$=&Z+>8_U=Mh8fJ+aJVOp{wM-lWojNh^!{W23*D@~g8)Ho!Kj)2Ue<i-Nhch1#dItvNjc&c7NAb1CP&t)T=;NC5ST;j0VK*=_|z&xW&%#J}$WE1@)00^!DD*rZGCYd$=@1gLeJ|>a->D7fuN)H7>{rsdamcnofAm#Y#&&;YifsFVN<c{{}3HPqRCmXQjjBuWL%|xETT>9m?rQD-w)h*n3OIWw98`=0<6_ppDv&mwS!Ui$>syZ8$obBUu)5+~n{ozSg#F0)~7W}2=I^CF7(O`Xpt(c^)S1ngP@=4-K04Sy4RfaF({~lCOPc$R)c@Am&rza835sj)E$@4(XSY_X%>MSTc&VSNzB*`ys5hc5$M$`M{vUgFIto5^z1W_=^zYtNZpD4ab1q;XpC^EW`8W<@Vsu0%XDCmCghlru1fqq1bV<rq*;I7;Fx2f^^%xBP4DZ)Jj=VA7CCwg>ikmx!G8INI_COP2cQS}CaELHNzgqO&46B(JTad&pCDe*3?7PK>CDODiXhIgg2sU-rf21+=EEwz;O5JPqeh^#YkNfigZ2<J%8wa2b}pv*|?OY83NK}HEudR^K41OpY=>^93#RFPM~f6JKE3=eKc)%o9I{Tk<KhWRb$+z-9v^~#lkv}L<^u7o7GbJ%Bt4$fmw@$Bv;Td%2f!6sPZn(s!>mH8eOZO*Z&U|tiwKJ8N`ha`yp^_u>L7v>A8KInImurqnRef;c&W!KmqH->kZ_?fm19I*{+puL)7X`ZlVW~FMgBNi&J^d|nZZjoSYGfVTHWu@=%GiL0FgYc%UF=MM%qC_R8Dis;R!(x+ph7*LUjOPe+CtCu#V}FoCZa*j=+<aXH=|qqJ&<F*3|1>O_cY1D))fiub37mZO!^}AS=$|ite`Nc=wVsI(-r8aPHM5ZZKy`>xV)gg9SLfSKdafz8#{Ww!r{36e2O_-?ls!XCL57X(FuHpLUJRSQjugX2&_AZ{!0wL@8@~T?RrT{>OHVtFf_gd6L>W6$jz1q3hxfg1@qTCDUHl$eoEfh)JD|hwL|Ca@7gtnZgPlZ1Srrv7btkC_Dm)(3cT5JXhdiHxmmFgS`9CYTK%y>e3CtD<y`G_mercrEV)o8FCLSE6Vp;a@K}yeBqI^u4&E4lP8>YH$|1_F>czu#6L9HJ~CP67m7@3L;J6X<d5z|jp?;vsYwa`sN%s_QW;x!;K8))6&hC!8s7MO;V{%X_B)ALgjh=(F_sH*zuH2D{bsP6$)hlo#%<9UX*ne;#`qPV6ai~`+PVCwO<ydGgJ!1MPPw)tm*If|qkS0#T8QpG-gf}PEX>~TE_%7h4=FW|e{u>k{3VE+p`o&~m%rsx(X^_f@$0-g1Bfg(g<<JJhR0aU|hG`zUgD1l9OW`65|pR<W)i5u5zYjnR`s-QCGLQgNH^7Sv+11<d2s}&oniI_v>gp(t0<S`+c^#)n=S97<T^}k0B-fXd2W2f!OsDM7nd%#}!Z`?*UH8$hEMTY1LYeGjPjAPyGmLX80`eAIDo!V6BnfJ!vngQ-*A}q_K_-jFZlkV8?;n+MTGBCN3bV3oyPJ$c=xnXVDKqg9%!wZqzSouqiU9ht7&kLtmfxx2X>d)gI;U!@)dsimqqvuTGV)aml%8{;tFuK&MttEJ81dx9RUvn$(GihM|(j!JmAgeTzZ5;SL8<*=cp3%2TRNTEUi%SqXWF;6A)*oLyZ~$o-Rwp;KWJMyjk6h9Y5N&wTRVf+HVsgE;Vj<U!^mU(0L?ARuRq<N-Uge>x=%BEobwwR1PMusc_9>PmWYJujS+H^0D|jrFuKuqwgwAhAsQ59RaUaa{YIaHfyp{SCjmJ&a+r2o6qU0LoA3s_;N^058MjUMgHh+%<m2~0JArHyBPm)=Ieh}*puHA)!Y~LbSyNpAX{&~z^V4+>!y6;O#ouw7F5LwPsS&*f=e=7pi--S1}i$R?XjN9E5Ad1No`%lw*N>kO9z&|dV18G00*kaWW*>9-96UJyRfl?g7NBshhKCki#s4HlTzJ(KcakE*b*Z}419?`APBW0zV&Cj!)B;GnmELAusTThtCx}yQ%5k+0@u~{8oE9&$jSKiw39V^Ur8pk&y1f1B07AADYAMyTi31<NI63uuzGxYuV>{RBne<Ho{;m5P&<HtuQMpq?8mU(T!`YixgjO7st(OZf#IljJ0tiCMdr7D(GR>R)K*x#~<CM}7~<m^j+F9-it5bMdZSnLx-t|<PTqSP^0tHog!H{5Z~DI6WyY=#f_R)Md%81+hHmAnOWz7ndb#S3XEP%^az-t(aD6L=s_gDAV*uMRP@VAJORlL3y92@C-7!ARKQ2cRD#1ciQ0Z5{S6mJvAk@vyi)sINQXAv>tzmu#F+(Om1qbS_Zo@C*kKfq@)Uu%&t*!JEso$R}?4(q7Df7gyhFM*7m_M<^yGu;Gnk`cZ}OtLHb=icn<eMY+?UL!0F8>;^B)3Up-?iQ5kb2qY{GGC_1);oLmZpbRCpVu^u?XLZ`@1Md|v!wE#-S3hv@Yk%X%*1l34%LTv(3QzdeWAE^5^-lcS<7(Hd;#Z@U7GCrQ2bM#KNI!QQupQtnCK3C}Rp@oOu_$OyhsgDkX@$FKJWK`gGXp8=qIi*)sJ5&PPXBPLH5aa#kX?K!j}Aze2`iMiii#2s6BzonO`=4OQP8r0?O`RmMx_9za5HUe#m1z~T3p?a3qOBy|8&8i4B3-d{FIMKa~vR;RsVFBFJar{C`*K6t2r0Z1CV5Hm`7+Y5??2%3Q{N>B%1Q1OF7YMEw^;9No;G0Fuj4E2S!}tZp($mPUNvI&mj=mm8sbN`pA{0%l&n@1v7}X*TU3_Sjq^`H*{Ma%FRE{$W}2~*2<j~K7b$AP$&cY>clN@*41Erw<p4`AyzU+P0OOhV>KP0B?F($sW|e#3eA+9F!4+m>PkVtRaaU3djbJ^!Ib*X<u+&Ig)mM8L(=VxaTC<BV=tD!w|k@H*oW}FDnU`@%R>>bQq%uJmBtbAn&7Ig-94_iB4$n`?e_DH5<*9pzy~Z&59Is&v(Y=~obtvCwQWwcA1WI*@wvIc+RBDDGyQQ5DaVvKhzBG?+Tay8H?mdQ)kyfR7@zk5lDuZZgdC~?j@A~hY@0Ot`P0_kSwtcsU)tkG9rKl+?;V=?;%q|s1(JFQ64b1o9{CA4E4wI}uiRFULo|oVVv?zlsN7yLhM`f|q<>$Sa5BpA!7B!;_(n9|S^;_rhakc&pmFjNE*-EQMey1T5${|1zy!5Q5;8)8TEi6#p_)lyT6mUvYX65I51-R~Mx^p1L~>MRG7iA$X$*rfbWmL)KDBE9{F4qs3cOz1$V82(CpXx$*#dwX$LbmUSzB=(lXKwIqChj8ZWN-#4LSeYzT;$hD&|PVm5`*wdVugbXbHDV%qXThxo+sVEX07wL?m6;o4JUivMU#^%Mv9yf&`)<G%T}A^TH97C-*K~ud7nU-vCgAK0@`tfblUOosU7BKlk00gKm5-FSWd}&-I|x%=Zs&`}&88K?_RwSZCi4!TU2ajJMEES}A&zM;yfBa7qmV>}^=5)<+W_^nk#>gIcMMxl#q}#>0oWawzMmxIP(o>tvGg{gB})=EhnMRAPg=oK--XJXgl68qu09<g|ZgHl)hS{g_sBSj9#O8DSmXc-+qzs2#$dUWJuo;PBG6G_Rq3TnubKVagZ<tH?HZd0CvK3M#lqsg(5ODt?6p!06%7eeJG4<YAI>=q~p?*plqteAN^@?WWT!sy#RxwiPII`YHe@3&pT&T~8!2M%d{i$Vbv&A1tlIL0sFh_&XFIs^C4^6@A-_vO83T_fEXEyU6Z1=%9C9-po%CRuw+}HDCE8Uk$RD*E532u`j;%gvA%E{SaglDF`fa(B)2b4FJ7%tCbO3Ad>0+{~QX-5%yR*4GtmcRaz<q>QnoZ$3Z%PKLp(Lv#0fhcS3@_&hrPWzvNF58Q^S4Igd>ubXDAK&bD_G)6U{=pJB8^+&=s3j^;w}mfP?U`jslYZ|W>PaXno$lr#)RmEaI+B9qj4FSWUORbcg!)1`O3T?7-j{>NKh9Y{0GYf#(e2KcMWMfzyZha16Xr*pD|mWWreaGw1?Q}MnbbL04(l3HV0&8XiFq5>=}9(o5VCosm>;yf*+@2VwD^u#L0KltZ;J}H`A+{{KCiTBX3lLr0Y5ZSyxNpCQAgF({j9`kkB4o~#43X~T7Auw~HAk~!MC9wNI+~DGzIUn%-hVU36AlQy@o8G=?EDRxv7?belJ(vxe0w}{nVaAk8&Dc$YpLNSORV&!YXuqzb@1dQ(uZIoAbJ%eFqCPEY)DP1M?2hO`*5!GAHH}Cy`rnvOc)ghu8X$vP6`pUMoxia*-f^Nk-d;yq+50!lEz$5Z$G@q6<%B}6RaF@_)AdTR<<2kHKc&!k=<JI+Nk4s+N}X-@hBs$Ye{t%ftCS+9P*B;&(W`xCq}{w0$UA;VuU@=Lh2@h-_76vd%ed4L0K31g6sHSyYo62RtEz|~&`)=$H&{lPc*H1Z%vkG0#izE&*(S^Z+s`C!CrcHDl7DbX!xRGj%<T?yHB?Unn&Sz=?NX)4&~J$yVNlkFLu=|^YH-VAUE3v-q*F8d7=){YxtRPU^7N-G1flD10p<J~^S(@Upcr~k77w-m6Y;-vw~vs$9^PfRlS*UYH3Y08q!sR-rLXLw&c(7`_>+*>?a%%HTCA$Uq%oXx$E9KRR?qgdoKPv6{R|r5<eZ|ZsF-gEWS4^P8rU{F)J02Ny;=&74HULesidJh9*sC61ThD<5&Mw_Cfkp7Y$i)+s8T&aH_9=y`so`)4Mb^irtpE|L5DQ=J1qRpO^NhcZRyidBGqlF2FyLT8RFP|@Pw8`I9&BW$UE}^SSS@lwx{C#S(IN;m)$=mQv4#TUcLVLr7cqQ($P^v2IEvNWsM>wR;pZ*<e1*(T?^%Ru^|bfIC}rDxX0~|O&or!cp|`X2ix9|YN1RIXmS!uH%eZEAola9#2Mr>60X1aL$SP#3W@TdD3z&)ybT2*^k1^z=R<AC0_9#lY+cNjtj*(ZS+ar%OtrJ<^f{Rb`O2B3s->ev;vFgZldNu~U%;Kvss0mbQ|6>yhn=C3HqJaB95>mkLLa(xOu8XZNt7K8grn2mfqgyzYJi%zSSgV}Ejg!!<39gZHwysiQAKbSkaa4kMFmAjK-||Oc3NMP<E|M1)j(OC);CPdpn6A3m-LR_zUC>4_at;tDe&(X5*UW8l`E9r<|Fc9sBi#MqUH!X60T8e{59P*zmM!DBBX3R(J;G{$jY@!c0&j#aB~9EoBPIu@X#xV0y8XI?^V;`hyo2a5Cx_p;2R!|Or}H4CpzsFrrRvWrfZp`<5c^A$le>qY|kPISRBYsEa)XG*eZR{+mfbJ8Mo+1Au%XTm_o7fJD}~HHle?gz7O$qQd9>xjKWJ!{Ev@?tAITIgY5(j7Y$L?m&TLRcc=e{KKm2%Ksje;5KyO@;NkexVpx+PSNQv#*SucDyGcr0J6|LYi}X*sYbI(~MU<L)wnloiGl7hli6~}vGTA*tHZzAafX45Y4?-5lPMG`jRVuKWMW)ag4lZE5x0|j-LYz6RlKZSPYfu%a#Ai-AUe|<vL=Q+pAPkSi41|zO=;|0bB}?&UL4^mK3s93xX10iKquBfWU1_P5?Ck&N{!YC9l7V45@M-vOQuXS8fTU^ylF^2jMF<xVEcVSGIOzXkPg^nH`$SqSg%Owx*2;l%K<A!8CcUFEJJr?zv3cnqvU7L!5VX*;Xue$Sf03%$Jhj@c>gS+g<Q>0-+*<}gGCng&yQssE*+5At0&#NYL6(R~9*b7zdOdFVs6b;vxLPXrw$n`LBhD%bQCCa+=F~eCFJUAaQRkF~b+J7gpk5&~YD^u=l1LhJY6Kwmg&0`X>asQzDr%V!=)o-hrUMq;*f4{CdaXy^Dq1l#ecxb1+M4}%cM{0tb}y?0%D$JbJxM?7%SZjoSA%8I#86dQW=Roo2!-O6vFWfRaNZXbJyGh!5Ipnk3JTQdb(UJEKzO`JB|;cY7Ed|{8{smP787<#@a}QTZfa>x0DP>7)YJ!VHZB9x^2@9G6LU6^34!L(>IK6=>;b|g@$$>oY}1dXP&qVqPx`7$ES&ssjElT8f!0dn1RB&Uv)-iH!P#$JHVAddt{1u<K5`+0^DKEU@~!+ua@y0Pq)a#QIB;V6VPx;uA(cdn5$01l32OKzkB8>w4(KdM*m>yc$^VP7ZZkV%5FN_ZgL8{D9TnROCeF60a7ZOQrs>|0etKFJisdi7@#Zr%SU+cX5N)^@O^8i4ASel`b@#uadcqYJX3Qnn=j4|*>k}S#DCVoSMFP&I(Z_!s#rV*^F=K6K;|q72x+~aBWt33Gd9Vf$e}$o738mZ)M!o}QW)Kl}B`ykfW3lxdVRN~7o=KXl^{{ka9juwQ*FX-k!~s<d^?aB_tCwF`KoMV$i>NcF>;ZPAK>_4=0a%$?U#GXsXLJfn`(|-xhrx8v6b=fSJ&a!rc<AxtnAJ$!pCZ>p7W$4L>Uzd+W8MFH{<d@94h<}l5L)&VNSNLrA+4;FEa>?_Xu>55e&7Ze7cI(jju7#{=32Y>-xP?)wVIf5=J!vmt`8q7^CYUDK+JjDK`xo$JW(H>GlZ28tidK`RsR(zwV=EK2|4Ry{{d%a84%brmW3p>e&@ArWwc_mQyX3PT$9})1nFJyKTes~92c934TXq)yew(L$%iGwS4#pL9wQ$~MJ#?rmh8pKj@$;5a3V`f+v&w8QsUNklH`R7pO^Cd08k?_Eal{;u{?5#$3U66J*^;Q1Ix=m!|m)I`Nyp{k<d+MsjTTkb2sH2u3eNGXY5gA_Cp7uwZLByj!iPCj1)JKhGn$#q802&5=g_s5Yl-MA}_HKHi!CPhUK2w)}S=#$!r~kwjRRWSkP30kOP^(lOe2agKnVl0U}|@p-SB#Axngk>sA~Ks!fB8P4Vfz-(Z3`?PRa_RmN%Vv7iX&Xz0a*W)B0^$Mb7?DF^n2g$deEtqT(|LB^!}EBaRLMpW}!pVU+_Qf9)BnvtE)gfInY?r`r872kqN@NgIr78X6%49L`rE=o7h%0KwT#mbiaRE{$Bn1owhQl{OLggNLKgS%{Fj~7{9d5zb~Y$K09*E+zs$URsk|3r*@)sJ!3P<>8x73@sm)$5h-V*b}`gw8--U4<fSIeb+XX)-G<Km}K&0@pAw1E^cT;3Q0;snVTeFnsRq4<fv~i^8e%S)F5wm?X|N1#m2&pi@Yuh^AbT2Bap2^u08pyoo(3ETsD1JkmC067zMplZGGhzus#;*i$U(GFsfDV`)Y;dPv5IR<EWGPIK-!0kIxyMrIcN!<Fr|j_EO!?MkBr{ocg@GT!Z>@N#l6f{c`eLTuW;^@u2lU+g(*gwD#V5VE`4HB3>LY6DGti_i#3^3a#t2gYF!dauV`T`NXrOD4PI%tJ?ZarlP>Z(vg6Q#iN15!hxsvrOuoqXh#p-`jLMI2^pCNx)gUp(P~92)Em#g5)ua<Yp+W4b7l%<YR|OA_7V#cl_#80;`Ou{5X}sEdRM#RgK~D$_hexnlT+xo$MH$=AG71!fW)Na$zNL3gWYz-CBWGt#>#Hrwgaj=Z3pDc|G-+Fn;5hj65BHT{QFtDF*~`0I`E|?cBt1v>>$nD&?~iE2|tN9vfNXAf$D~$G#y_PF2VPHmdCoJ{ms9ZIw654bU`%!yZ!6NCJFJZ{12nHY$r=(y({j@HI@P4lwK<Hb9SnVD@3jz0AR!D6Fq9k0T5}<tSTd+vR6cZ{MenuVwZ50#Hmr43ylJ-ERL+TD(G~eS>|Y3y7>%8%wN4;Je;f0M07v@g#TVA+dkc7Ev&re_Xn+qzCH0ndOpkE%5!kPI53}Zf?@)3O*ziR81oq7YIKE!2+N@)aw#U6S2f(85f+`2A%Uhh3~}^F}NH2szUQmX{<!S$|r-U6}-7QOc?1bP6YhjG7_PWzPkhRsC7m4qf*Z3`xPjluj*J0$hoxQ!Rl|w{um46oj%955fl#7$O?i*+>EdUNDdID#f{8$0%AqTH5eag*>ZzV6pI<Qbv|aUD4zBzUS~M(@FJE9cg_uQnh%bd8xEJ8FE+mlE)P#I+;Z4CAG=G4DXuFv2;q6`2EL%IK-2YZ>rg*bqv0tM1e6LZcAAv`B4LZNRUIUe_h2IvTtwV@ww8(T+g&hYAkO*-7l};BG+#8A0Ia_#$D|7w$+VHN;>E451{{vseu(f3I+xrvNL$0%kzs209Tedgbu{}MRw`uooNXV;kC`;6UlTwrcdTIyw6bsVdjt?*VM{sy^fv<D8p2PL$}r4P42_2-BTf%SB-rz%q0y{Oo9jhUn$9SH$Xx)BuOzbxW%(y$MRe2lrz6_Sm>YBNVzS8;-3cOWjRdSuYAdG-d6meJ7tdW5K@X#Ty|H5c>C<d+-`WZI8(qN5MV;aj?<IiUgFH34w(S6u6xnNVjnUp{6gN*WR2TFh;DDphn_K5^4;?2BQ!L+noslK0q!T@%J3eayXr;oSDIRdvgKR^4i4XQMb)|H;3@A7j7$-(pWUMIZ`8%Ai<$$c8i3a{s$PVz0YyfPil&eWTMHQpD!JY7Kcpt>?rC0P}PyR-iKzAP&T_?<^kragRlG{+AFvmH6QG`9~v`z%Wt`cJ5rz4_4K|G|wOZeD*nX#Pt2M%44R?6=!sR1sL3^&I84A&uO*(ah+3&WYfZGd<8riCi<_QyqLSKWm9+m5LKV~WlJZA|Gg=dFIF1BkA<A-hGwAeURWwFP)8Q-rY+*F&Xxt$ME2&$|z}*VaN}vrPXUoY~0II+``-06-i_nIz{RC+o|0Qk<!6h!_w{9n+7HLA(Q=*5WJ%Jo1|t29}dmkk*SumP-rf2T+zufx#{114_aLk@t?u!~xqTLs^OCK~K9NE}+OEB1gzKD235JKD7Ydgz{L3DX8nbNGo4PdQ{)yrE-MalckljSdVrM3glRk9g=B?IA+UkIidNM1NFC+5(xrn7CLp|67NThQvdZEqTM=%>;UT()1I6c$5k{M$)H)V7`q<OM&s~Z$?Qci=k{z%_dSnU20<MVL|-O|<QSTc7fl=-&Nv|gNEDl)qO{ljILmaB4^a~g;0fIzg>xSj5~ZAJM-!FBe&ga6R$n*(@p+ERo%dW8$R=b<ki!=c;Da42aHX%&F17XYpg^LH|7hGU%ASG=zQRjt>gI3Nqq}yMMkLSS+_k~C{WJvHZEr~M&=my_i-xA`XkGg21OW?Wj?yX0TNBT<SK-E4mv7td5R@U|MgX4T#x_i9r;8PoPnXS`yqNwCnkui_JjV?TnykP}E9X8(zC^8&a<RXp1>y819C_a{VzrWuUvn1yjr<zIWeeQ>L>WCIa0_*TTSARdy-FF7Fga|<$Os2ZFI+>#gUt&SGBVq^42}i7TB!PLrdA8(^R0rV=maK)?IW+0Z7Y!|a6rG9G%LiQv9Cao13vyQjMPIiL`94S_7&OX#c*#BaiUaE4a+z);Qxfc#UV;rkJX=2XsXP_`R=9S=<r2AHmQ{?&zrm8<~v%$@6sj*zW99W>NX3~v0EhAYrNzCqbKwR1^_(Bgy#)~-i}w2Nj0PGGa9v1PdDWM@GSVf*R7U0XB6!pgkm`!{kFJ{^?Op>93Q63Y8jNVKkn3oJdmkCAH;cN_`dFk>W6+;m|g~GuILUm);b(ZVKx9dVpk<TJc15&5OG25q^rIlL1%pyV;?#m#VcT~`5&!ZzQ$MrvgQUhlSR*T;|VMmgi~rezRus$(LDY_`Hs4o#w)*>8Fw-2E09V+1SWOyN$8v@4(XqfZ3bD+h5t0Aoj!wi;Y`ldLG=CS%hPkHwLv#P5Wtbh2$DIme~@^(ZPiZcwILCD_{z#>C=3NUb|`*~E$bwz>kfEil#c3R=4deJbh#xYO3Dx9kc@U=ZoPRQiunx#y84a;*c+6()D=63Bb=&bc<n3DuOr4FOOvDc?danHH#RFW`|(y6Q?PWgHiwKSk~XMq!hfsp>KXFJsSUVkH#jb*36gcvAt?6sfjIn)9&Q2+)1Nw+7A3&mXGd>pY8kpS$zuCO1<{z8f9&c4QBsR}rlgsAl*?ly`-JRFAmFTd|MAagjU}M82_q3VvS>AP*=z5)s>8tNOrbP%*tah<a>+|D#AV?gosr$?3=>Us65|orS(}N#56Rpc{LL550R#{V7?+~gbRO$2`wfO0QVcfD0A1;>YTtSwa;?mY30C&E9>c26*xWs!?K;p^Cyz5-UsC!p;f-#LUD_QJ2D~p`av0<zqH9J<6N60Z*SZLRKpS4r$m82Q;csFJeDUkK>BfgazckXB@jK02Q_Gl2o-tbIf`7lKx*j?`=wGu(Nz*$@8rPb?_<8wLHu_imV$#?Dg^V<}Cd)Fa-+DlaBG<-N3!dOfC$!SG!Uv3_FE*^4M{9LLTaq(XMXq$JJop-f_?L&9#r2p(%mj=&e4o@{G$1?h8)yZN0<dg#(C!ZX>l8r--D*O^xibxU2tXHI)j6WRi{K%eZ&-^;aw?80y>in4*K@}mt6;n#;Gn_6S~U)w+yT9p<>*JFNiTczz@TSrFGArs=Giu%x7$o~vy|_j&EZy?IEu_graJKucTUfYn3Fx*2hcMk@)h|>61fmTzNu6xnV;WqqcrT`mii=UcMXAFcsQBK=hJM2l+aM|fyDdBw|;`dI4We_X3XVWr%PjtGogr{>qsdWwG7P1yTB0*F(Bfn@x<W(&w3^_9<}d21*)DgbcPzCk3A~sS5t))LWePiO3^;$)DL(&2uDfyrkm2B$W!yrS%idP{)5jg6JOSGH=>sKibbv!w!~F8tyz&xkmewb9*volnIpS`9Zc;5nSfK4xg5uJ=0j#hP-1$6g<XY*(D-L*TAsqS?&gV<<>#4*2zwMr?9p5P4yT$25y(q+ZFz-FRk;deoR4%57r9^;&|aM#sv|hKh|`m5xU^s+fYpF?;vN<9zl&_DD&Q>X=pdkJb5r^Zqc?`Yy+L=wmD?#(2&{tjPkh33!3?)uh^M#}P*tpWNRy&$rn<XX7H2Ab2H;19UNRS*&VL+d%s^5p{f?-*30LJ4A$;mf4F6WAXue%!fGDq8Qv;3(q?Q@mR_t-bFK{-_R}6sW`*LW?4ameSO0Fk91ccX|H+TNdR>Xy{6Lj@-#^2sJa9FrA@K@A20sr6crDsT@4BQIhg&Oh;P&SsrBk;23V53`Kkb6&n=5c}GUYODE9sY`{3%mwH{ciW9<VAK_Na4K^J8iy@f01{Vbqy~j!$PCKm_B@2dadkIC4xc(-<h~ttiIlJdx3|vx6psKcS)9}z3jD~Nws%*K{XQSu+v^oc|WhFc~8r;H{JBr-aCk1W6JpA*VC4a$!5S^c}uHiDVtVKErhW3_+}A~4Q7$Pulo<PU}%nyKcsANb%%I9y&PL<=Sr3)3n`@I_EfzTnewjT+&T|1e#j=&F#@S<!MqpY|LD#7EBR|ds2Q3TiLk|^qn;i*Cb#nOq?C}fqRN=sbJT_@%{kfi{4!LQ?i#qvN)N*|G4KQNd`0!9nA-WGAwd|Y{T?3~p=b7EbCGG|7S#R_1cF>9#6^(WmM1FPt&dbM9nwn0RTk`$Hk(4q_<7`f$4;eD`IEmgzZMe`uMPEplc=IKluoGE`<T)2H{nETA49qH3K2tYDB|aLA!CnaB=21i6#p!gB4V+AL0Lj2O$=}k4?2)bq7oPyt1h;az3A^OZarhMIw#oU6dbK|4e$ffedlSL$J5XHiMWJuw#U3u0;ju9pqs}`7Rme6voZ}P!nPy)X|__|2>xuS$Fon2_cb%0I3u`Mt^nr7pRT!FGXwVp?D++8`<?tAlX{5h%1ce<U!l97M9(uocw1mXE5LPYST)7CYzoj3TDrXCav!BKp5yj<%MR;%^p1g+VIWVvKcY8vI}B=Miok?<=4?Am-Nu<PkON;u+&8LP+vl-Jn5AEHkk$Y6$CeW@1I238MboGuNr$K)AqdUtED*Uf2+ED;^`n&L9q6U%^l7{7hFpCEcWbz}23L~L_VZ~G($0HeaEdFWcdZy{ms4)Wr0DDdxSl|=s4RIB>j`$dBsDbsy&gF_=k3CyXF7FJ518;qg_`LdW20JkpwnN{7zO6|5gyZ4NFNbNEarusgrcBXvi?`XAJ7X~Zkd?d0qWT+yM>Gmv4I%%<30hTe*h>=h{d*S5m4~l5qZ%S#GHC5LyOQLQ}NRwE-UJy?N4?Ak+*m`5_C9ijqTcDO#~b2)-toMigYwn7hsRB{!nRNn)B2zSChdc0xT_h$SAL8@PY%rw3_t@fLmqb^Q6+G{Ae^25p-yu2mvjaC}elBQtbWNpQ>fhhCsqEV#Np#o#HnFQVIDzOGYr4X%Ux)!hTrLYnRY;|4)L{kMp8dl$#oXzT)a)@}*FeQ?C&0*PWhnS%UQ_?Yf+q=}}HaseoYUU9?Ofx*k89Fr?p1)idH;LS<m$3s}W~0zC2bKwrkE^AAwwsb>G%zoG^och2*bDpOFNn;YF3SdavFg^qmp$UdO64jqE$Q66mdxSB1`!2!N{FJ7p>EIuvIZ7baEFGW5R&4mE^G?&`oqjNkDR%_^jeLMo$I$qx(P<(j8(_(el1bTmNu3UaHQf|LcofUCn@uDgcbHm4iYfYns`;mWo1fWRGTZ`Gz$nznR3-pN|Xg!A&uh%qIp$@b9fBPLyeYRlU+sNt6%R0IQtr3aUk58#LsN(Q)!9b~?34x|5Xbh+&nD-tG|6;3bZXM>AH^9f36pY5!K_n^ssE+Cxg~6NLicKp~)%Jf$)31T=?ccfGC_l-xE@`{)ru{?>gGTL_4~@Xq<6$qK4)e-lSZ6E^nnDUUVouKP60;CEAZx^pWZ4P|IS#D}y;((fg0DaDLr{cb<x!wB;BuV{PnURNHBUC`F#n3onGjr#Ng{X`1972jaiY1>ckLTpg%0@x*4-t5V*Xl)TG1?Y^GdbAz{-<qc>E8<>!@&*pwhO5c=Ogdz4{%Ig?pgc*6(<W?E0PlhS-sl_B(#Z9aLjT>hQ>C*X)(j{<i0BIRY_v_HmP*fOs~Y$>+Df=&dnvcT~CQDp9vl%~CmX#%y9OO!rzO!vuz30+RsvMW`gSSym-1djTf|FkgqXPu7ff#IBEK{x&|6K`lS`DYsm#Mo<6qN*5l6HUEYzk0n?p;E@FP$ny*19XeoDwi)&|Qzbq;ZF~9~>dw=FS|@8Wjd|NPV6~su?Y#hFPm99`RoM~QnMNR4>x4N_x=-1>Q7Lo+D=}5Q-g6@XJZ}@PQC^wbxx*SFq%<$fqhW-lA5`)uQ(8b`Z1d6)AN|=>ES3WrwAj0;Y>F9y&2Y#kboVCLJ%)$7aSI2DokiPik6_Z9Y?j#8Qc@#Tdj7nIdN7$M&_hIfc@j3QFwRRFLUVF%Iu!T7dJyQn(w7ZI(i1;&XW-lK5aB(UW+#`<FfbMC^F~aa#CCDn88#*e@}6^l*ahRo&!te)FT7Yl!X$T^;F?eUL;bFJmwBy&-_64mgJ>SrNzYk?f=*V@hiELC3(Ksn8i@W>jTDX7Q>KT(dQQ+1Sdu%rm0hv<7n-5cIwD2Vc`C-QQ*?cxkv*D}d@*@8aF%4mUK@>htk^mnyyy}Aa}6^nLM0yjVaF}tqQ0u=&Tkw4!y#HDzoMl}Ii!v8@$Q}WD;)M@kf|Xx>sL`TF9=f(PCO>*fbcJ;r+)O6?}^l=!Ty#;mW2hN-p!_}j1{LKmi7PR9dlK?M58(Kq1b;)ax)W)2VT7GA+#y;QD1)g<%(d(H;Kh8gArDc_B*r~=u9yWnS|QeMe27|Ab$K&^_XI@+HmL)WebqQ;;-sn{W8vg1(Xm_-F^zr?PgX!a*_2$XOZjIF`H-0C;i2U-p}X$apADcJ?!NS`0_?>;B%w4Etu~vLP0yU3ieJyF2E*UN+2L+7O)sFN}D<f;>o^rgns@*vcmaKR{zbt+H}8j<wV{DZ{fo1-?PCvH7@F~Q;g8SfxX%1p~Qb%<D2gCc!l#d72wFI)Mx^RAGNg%5^w;9kPizkM9~~!dj*T=R3s%F8WCB!hSvq$-Dc$JCuQx*e5(JKDHdilHoezn=I_)Glx?UpH~(obnm$q+b+zWokG{PkPw(!0h&^mV(F3YXh=?BRP?L_|sP0y+)p7;^N1iQ{!tGcHGIlE%4tyS5ZB+=Ag0*b(0hN~&Na{C($dqMO@;UrN<ms#CdU#C($*{K1a1@mcffKcy%84Ij!;y_|4Sn)}GZ8N}4QdqDhTe3}<X6*USN1($TljPHac9UzICvKMDCeD?26lS-q>+cPWc^OT^L!NU??ZedwO^Cs9*dh@0bbLx_Jz&CvNSg|BTj&N9e5-?k#RhNCo7zz3hVa35Ph#ZqC`2@L1iyZf&7(aWSpJ1=SfF{%8j1I_DXC%z<Q=hc305wGi3b!4Q2PXdTfg}lj}O)&wNHcuXABKIm4Qao-j1e?Da26%xb{oM=0Vr39!Md{aD^BqHD$r!S70SSwG%TZ{JhMAmRAX`(k*gDU_*^b#OkhO{#YXTbD9yjS|o!u>Caq=*JJcPgHhdepc%#@OG_@+P6<HImT`RCEI3IiYVDSrzs?{-M33o6<G*7M42!s^<{E%5pfUS28V6_o~V6KSemEf0S7Po$HHVW6|YBeRd)o7Whqaq@cEa<ebJ{-8F&X^>dR~x7=61_UwYc-^%?t;mq3;R_t1+<-vgBwL0S=5baq6eDIhjT`M4WmlTEauW}VwBG+yX$#3^hj#zgtGpIPbr=n3JP>_$FHCJL3;<jMPuR)Ye2GVp{1{agva@d*;pCXV+7c4QXwx)kVOxRBN_ce8(_24X4H+6nM>Uh&Sf$%IGG^14_dq0tyJgKw};*5J+D0H>Fu#{TjXK#-{m=5F{TPGP*ZkshpL8KDf4I?sGOvX>LPTR$Ofdil;XXlLg%ZcK{MhBIDkK-eI=as_RrB>O+vk~U0=7=^=Bz%RaC?!BjC)qH`dUN^aA`j;p7&S@6<0}4$K6O9@Op*9Z@6u$@o=Jwa#$Cq$*g{7+kSz{_BaOSbOEZ@Y^OU=GT_drydVj@I1{^4s-!SE0$7LE}ienl6;`)SlQ-Q_=iVEa$1+#(|cn;4|;6@Zi3%EM7^<NGj$B0Z^Cj&eb8lAUeP;5zJ|rl6iUNbF)DZUQRLB%@=;pLtj*&!@fo$3Fy&!VJ@;&@Lf?K>6IwJr4F;v=E0v0!ME|)@Cx;@`exY&{rnUbm7Qn1H@9Ya>;}iIE_K#*wOxh*3<g5sX8>!HkA%%FLMdzeiBC9boy4o;ajkskRbwN;qbgVkRO7G=I2N;FkO4^89UBhJpz~(W{&>h;-phv=E@)=(FY9KHMJOyv^oBcMnS2ROa`E0PXA5TOQ*+PH(_H%u9Ypn(&FFOXVu(R%tPGv{rgJsQss*e_Hlrc+6<pQpi9GRQqgdCpxj7QWP%0dlZ&Kya`;0Uijj#aH5%>e__^IFnFaA84vTUL*IMN(mi31hT@=EEC{_$q#JR%L$tPX}w#eKJLs7pyn2Dl>GbnmM&v8Xy|0aLEQO6pQx2Usb*!NBQ{S>HVQ+;pg`5ZV&{vef9MqqD@6}jr}+j6Wb*uQu=QLX-ZT1vW&0KvC25`s&WFc%%TdZKcfy55Q$w~kfzonC>9?FE!Bm$MVlJ7OJNUCvPyjfo83VihG%e8N^`iOaZ9-Txi*3jCiZC6VGV#Y1yC*M=6Ca~q0SK_v+uW7;S}vJ<ryqrZ75QdV}*C(I9Y!!b%#aHE(k`NJ`Vv@GIwmNg6FQ@Eiv@(bV~0VmMUVCBx;Z8V>A?C<byz7pkmvl)=Jf3?3~ihL#MCtOf;3VxIe``7bm7HcgakjPi+)K*|M^K>L}NCsY>lWRT8*JkC%U7FCVBqE?sJ|Apg*Oi*T9k1Z}@T?X!^c5#zxfXei3_`#!2ic{ak?<{f+3lK(+_XY6h2*NCYK~z|xl(1SN9e01QU8Db=V!OlEq4bt*1RjzX&27_;sY@pO5dMX+st<le})#ZV6E)$QqN969ZxCasV0CjOG@s9IKSjrabAxhT$wYW91jj0RmDFuNrjms^K;uQAl+BhdEGr7OEKX&iyjCzRQsl<8{TEsVyRiE1vpt5+@)(Wy8$KhyjxMj6cdiY8Iq}KDKak65v=d@-uh-9noDGy-11F6?ium(vJI%9*lF4BpXh^XHs|rHEdJ)ypx#GYs&4+BfY=k8zaHPazC2HofJB}4HF=qo`Zx*5IaX1<G8SOPdG%mO%L71|%Qm}!b?TSXEoe%gX_XG=elQf@EkJFxCPBJKgb-N7+k(8Hc_P@g=_1E=4}%Y9cVFu}ae)2wR1<YXS)u@)LJN|m`667%egl+$UdF0ht#LLs5}MfhI}BAvzp}4Aw9XPG7{kI7$u>c^81lgpl(R#_IVC{uDehw5Mf{>=R~nuMvRh|w6tvEd7E%JLxZ@iz08W<sU<;U+F#OC~Sz}c$$gDo}+YpGgS9{5}$>a`MeKWV?@7V@mJ|qs)LwS5Z+G=3iL$jzvmCnTGU?@|&FkHbB>ViRJx8N$j3#8W-RMYC>KVDBv&*oEss8+#13@;{xEcm7WJH>jdCx|2XP`npUJh6DNCn!w@MbttYb^8(I*D=uHih*KMm6Tlp|FxPqL*K`tk7gJfW2@(|L*gGpv*d8nO}3CCHzB)?Q@7(W%280qt_5P_M$8>u^8;vNfMyW3jCZ%Mdb6ffBQ3&7<NJh`T<H_Igx6!@rwU*@MBX;lEjnOCQGhk^Q2nY3+?5*H7)u)~0dsMuRHo4e4|oKY9!0R00<np`S=|UsWHbIF$_U*9#(ZXhtnKr>qAcXH_A)mee<ck}4(zBUQ_c5S6W*OWgfZNq_@k<D@r&Uox;9y0AVZ@jt(R8RlZjuTSkKD;bRLog5?Ml8+9+Nhh2e7cbsQ`1JMa+rfJ0}jT{NiY{30IOu2mwj)+PX_e)Ku{)Jdp3_h)f-!!iefxE%^cr_8#4J&!=^1cE=Rn0ErXnmd6oD8efc(Mx?F;D<pP(@sx?#H2FPePHnVTj>d;Vxym0NgOueu4ucH6ADa+6$*s8&qy5hBtkEi`*#(bRJjl%7q-%e7W{xO>?nvlI@s$?PfxTtF%o4Xw7cotpE~D#yl!U3Jxh3eNm^y>?x;zIF$zRBX`{d%#e)e2`iToR70gf~`)`DCk*Ng<B7mNa2DLSP7mAKfY9~EkUl8a_nXSuQAQ56FYDkAU?q&qv%p`wP8=px17mdB_&k&j&$f!u4&hf>1Jgg!jIE8cb6$Z(eI{U~g{I)Id6`#&;WsB%#QK~~l90gHWjnUz?BIwd}imNk!q1>0%iR#9R+(*u+L{UyKqiGVt1gzb7g1rlzHF_oQ?<LkFR{%lBl{R4>?WBLflBQ&348tRCps~=FLLT@vhqDY9muQ5As7;vFb77%Ggv%cpCwpDxl?*{8LRiS)k$%!8%vB5!-XB8YQ1Ovci55o_l7%ot<Pe5Edj>Qbryxg8$TjH|L6N<r4eq?1Jt$0L={3X9xxkb{(QcIr&TCsZ*BIKMrP?+6_cKFL!Y%`!Lx;P4LV2exB=P1nU=HuY26nNMb$}eP%SJ70EZb^IW9|jx!4SS?!V3OshsP@3bS5VFma0<MKeTpG23yF`@Z^j^xAM@gDGEk-GFRQDQa?K})xMg)6Ngd)Y&Hwr6>l07siDv&@&Y&p@y{vnBD&o1Tl;QiO0-Y4<uV5P=FHqtUEJ}))m0uLAu<7t!}S{w^`+XHJz<MTR{Y$d09US-BNG%GHrV9fJqfzHr!&14@-9l}yU>+3Xf|2NoCwnntboY#=>evVL6?3L<S|_A<E;ix{7(nns1^*D*pgtcDMHJ2eG#Z^VdUP=DsT>B8tK3nP=MB?7`ZJx&vG2d__9+-aV_gzaR*G+fXi7xAnxWda=Vj}O&PU~@EG^O+m9p=F;a_+=s7-qHF_DX(y`01U$l%seN5IlDNn6OdU|q2kZm-iRgVqV8cIRqZMeWi7avRGF7H%kAiAwcYA+PAC%mr4tYt|(Z{B;I(`>h}$KVA7KcoiC1e+hRTjMnKec`{#>FfURf4t4tzN{1TrTrb&Z<&NKnS>gZ8>nD_^pDu^Vc{L|cTNz=2uU99v$oHmMWYLiHX<?@au%lN@nLVt<CU2!MjeHhp)|=yfPiKKIsy)care*Z^Cbosolr`w5S4EwKplPPl8sSjnRBb+pBpGGqT6^%@X?4xA%tnNMv%K$UX^u4i}%S7akHrtK-{bg0!SSC>>EK4e^`J=FP#<q)|D6q=?DNKch1V#tU=8zxfnO1NGxtxwbY>#bW%VSGpWF^E90{Z8|#-i+L^s(Qh}j)2|r&XdW8UXw+C)rpIJnMW&Y5aQx71ur<PNeI8F$2X%7q585xVN8pjC!OC9Nw$69fwq|T#SErwuNT58bW53Byk-D=T-1fj7rd@jX<)PiR0V{*(unnVC8%T^_2(9RU<4Cq?wR$~*cD#gp$RMJh?;=LcsDhQTq&SWHc)(kl*mYeOT#|28KNbwWqi)*4(AQ--88Es4DKP`Z=SoRaU!*h&9EH@*78!<VEFhLiH`@a3kF$J0)2*<(*|KevOJTB3)p(W4wF|0cbcmpNL8mpUm+V&!u&}3eq3c*&+5(R(o(X@G~XpZO^M^pjk?KdG{M>H-OI3v+Y7BmJ&fP0eyv7b1mXfA@L#8Pw~Mzx<H11*%N=S(rW)@)!m#UBKrXx}93ZCaiFu5k({yT#T3wGPu;;ROg;IiYaadgjGST2c10GDXh7777aAss0Eg#->i&o09@Y6fXT3BE*OOO}8_1Zjra93l+$+t16c~vzuVGNtY(wP>7gA^gz_p(9F0+-tvAI_Jb6Mx~r6!{f?XmBcT+@#yND{GiRO#s9NDB{O_%GHPaWaUXr!G+A&QKG0Eu+!;UYp+URjZblHp{PFYZyi-aw(qy`?nxl^#h0D<t)a_79L2U<GNPoOgx5?e;_+LipFdo4gh2VS+loq@M(QCM_pW#lqe#bERlsqR^%D3Ga3!?d^cFPy0cl~u!(ZR3a5qKWU5r(4^rQ*p$DKd}tBArFsuu4&-PX!?ImU`Z;7s@GH?wx0y~(3#g`+-;CbZ-55d?-PhMhqkurr_c)enClP={)|FHX^MJIIRotQLxDxvb|V~w3=FR(Tv9sat0M*DD?zZCL!2j92ya^s9ZTOlX+w=+&|=A(NDtrBN}^}gORL3-_NU1nR$B#gs>73zrmb!QCqzz>6Yk#-TC9XMfIo|{)WF<bzeZ5J7K}Xpf;PaF4FQZ>PA^(u5-}|3JjuA}M6u8pgr+4gx$s`ON{O65q`<HsnGQzmYO|GpocWQ}X9T2GIEdoJDN@{KL$?I+B40Xp1aLPaQ!>{th%{}wi=isfajoO#D_Om<AmyV>he8cABY}f@fEl$2ADkhu!phlBZR&!{{;VMcXm#Kc4DaYmj}!8jxurO`mC`3_DC71lQI9J*#~vec+348mTawC(27taPdT6?&5{9)p7MDIeg|ZYw{1jKoj&qy~TX;nK%3xnmFvZ~#-atq}8V=5+AHhiY0Mo!r5zUJiLPn)_MNKn2TSMHIp-)aygEQbbG6LeGLv_||0K=uFOC!KkCMx;EBQ71zLRLg$d!(ppOr$}8Z6;uG)?VdFeq1(9Mf%h0^)Mm4C=wyLJ~*gT!w8QRDXt*J>RX1Ti2SeOMPcPL@TWyMpp5Ja!OMD@DzB?J$KNGRg@It~<31rA!?&Gk?3@tfMeg$gfH)CPVuTBu8#G(VeT-_dN<Z{#Ap$GG=?p4Nwr14Eg*PHfopVe1i3IkY?Qmaf5=4+vqzESLIS&T`P@3OFJHE~+o+nHlj5MVG#2}VF#u1D<G|EN{ZsK9P&3tP%S=rj$(TS)(8l)?kR&Ph3_NLNA-qK8ku-tv<A31frT*JF&hm;u*R~C(kDS@gApr>@c8n?~n6#5qrRb;BTlC>~7JcE>A^B-~3x`v0ahfOmCf*?lC85u{`ugnYWz8sft7U+!s3^prmk$^zbq+WsFj_ue{TMO!r`FEM~tc1&)4pY4ro9+aW-G7WS(tRDQcEZLI8<5b#;xe=feU+PE`llz)r1cm%ok9~Tv<GdBI(|xEfs-2o2xE>IP~d2o2^3DJM1jIrL}%aEIBoN2>t-L|KNSa_v-<(d<E~+lW0n}h^ngrf5t&ENTRNLVZ*~(oL5u^yZ>`4*^a~@yvjZ8s&{FU>QrBv<wyReyI>BKc1|smyUrN|D3M7buzh>V8C^f@ZPxs&-`}Z@x{9o8{rC$3RpnvT8cJ}xhqOP%XG24T(hSYwaR4b9kB3|#lW|a~oQn4hrcv#Fw4S*&t%k-~D)()4GbDSr)&+}TKg-D?%Kvyzt)cg(*U8eGaV?s}A!Bq~B<5mROU(Jqg(WyY7?s*+p@}vkUT-a|aaE<qPZA;;AqWNd@{TT9Hs$6;_&_sKx8dSt1#eGBP2Oj<AmmYN;PDpjD#S6-vogd=tF~G08+9<v}#$O{C-0)5aI?FYzRyRu93mO-L^*>Bu^+RTC#Www@4t5HOD|6FUC@hjU(WCK1&3l1Yiq{4osWx#xN-rMd29VHww-?N9$mABR)Yl_`O;tPx$1}t@77x&xV-g8tAwv36)(ONbtj%O}E<@u|fE(tHiYn<~5OD~<trJ(1W^R|1GI}rEb<v+irF!&&Rh{dzK;%RtlsZvMl2&vCOZAGF7H8<W1Efy9K9enQX0OjRgG@!JVfuZ^Ja{XC%nHbbf*5Q5tH!qE?{Udh8Fj}LI2e>tK8T^CDFjl`$+t0$YVq)d<rV2YRfVTN;eI+{ghhuEK6x==Da%vt5YYM32uIYKOK*y-MJxJd6s%uB)B(WR_z@&k8AskztUCP*bs<20sq-NU0m4`Z9P>^l2hTE7))45e9fS3%wb)TD;qvwoC0p&=ezV&DA_t$Ov~gMo5vfAswEI3i31yl0A_DB#MX=Z*pf+9`7R0XF^!xpIuOrgaN&bX&U58y)g_mtakNb3N21cJv#vso50*lYly{up`4Zjyi@EUX+%)w4K4Xd>@hCrinr5+$RLaGD@%GM3c6l}ONmVVzrbZIUB4|*RQ#;}3~Z>@90WSoywWIw2rKt>oQ-4dD_hI8oTQm&f1%l#|ifsk`DiVd%30Op+>Lz<KwYKc~;WCe_Z#Q*dl%PA8jLyHy~F3C4J>OazkjCsacRvQj-^cR~-Et*T~=I}d_SZI)st6t8afBHTf&m*+)pJT%4wmD+-i3?;%^0dM5mu3h7%mndM5(`a017Li76JXu7Im>I2uSS)A!9P-x#Cw11at{n%W@0L=>Qx9xWf=s7Z#AI?JM$R8Rg>TEGw1h)5y*wvWN8h!$BV+&BrI>AdZk#tlUeu@zLwP-hV~G3j%Kf}+nn*veUErFHyWJ{jbsMGuAyt4u%!xXEWNvYJ0H>_H<4qx86DJSgkrNPD^A*n?}>32hB8F|si><F@e$Z;wGEdzN1UFdjR(RXHZrMC$zf5^Gpv<`Z*KLmXU2FHf#_efWB7wZ%@sZVozbL4f-Xg;Df8#U8ZOMMI`nSg=LVG)BTF?d8xa4-8vu)w#qG}Ez~v?UZ=EEi&u_*6`b<oghST*o9WTsOh&me$q_+QZ6!6#wVFF6Bk36~t9kHv4kGgI4h@re{<_u;;B(&`p1841W8-dvxi!aM8T86Fs&6tT!GmG|5wT&kGENg6>fxCN0JPA53kB!A<)iy8-ipu+{d*b;h2*Qm4z#eveU<+gw4Z^u<<}kt_JVP=34`5}p896Or(g7I87BF|HkwJTm#i>v+Q1>u?ezlnu?haTvR4kW6`YJ5#j%6Pxrr~roR+M6QYzWxmS?g>kdk)Hm@B1V3767+Ck~HtJvMc)>8y@X_RMSs69sQZ_eVCOgqE*%JN|avMQw_ydH1gEW&D0soY}UY80#~7orauTi3u4@5G||Kz7tZv8Y-jbVTDX}gsygyp<=novt2`$1Dw5O$F+{T9Be468tl1^mfDc-oW8nsEuk@NcB3MD(1A!|!S`JcA#pD&B2lR(`rAt_WGrYu_XNdjY9!^U_*hJ4NKY>y2!p@g>8Of92KIKR0kKQ9BmyN+GA#&twkDL&|*Vf$1a0BzDN=k$d#dKU+2r2QMGjm~0Z?7l-jHKCa3A$tIaR&X-8vsu7%ONBQBZFMQq@)BaoGS%5SONP&UjN0r;(idq?=domo(cCFCI1<@33nG;@!e2Q2U^l19z>4qgY$D#hPD39a5b8)MT9w*xw))5c?Bup=kQ6)D7U91ORJ{^$ia+d`V8q#%oz<le6x9=f}U<O3rY6TZ;Bsr!<Ibsvnpzu5ShNd<xwSQLDe$BBEiSt@LeJ@jO&IRc$E<BN)%+LeTgM!mCwJ3|JG~6{j%q#x&>N5!UFsU0KVnRY(WMUu$$<+ax-uK?-Q}&=hyC>&j%-tA4*R5b;9qXu1yF93?5vZMh5%e@<g@?Z?m;ui<>1Z5^RoF-A4}u2-P;>OyDlf?3@`LIbYBc=kLt`YkG9rC2q_J0^Hzb>@$D>+(U++3y4=+AW<HV^Wl{9)RU~?4J|jwS59=?Vfx>up&<fd6mda}J4b2(1q<VtziCr87F-5nSw~q&7NYK2<Us{?0vZ%vEi`6b4CXTf<SwcM`$>y{*rBUj98-is9pPN0l{Az-og8X&)^TUXaJr!bG2k)?^K)MqxzM3GU9t;yN>@-)j{o$smlv$4R`*;BDDj+c#_Y75ne&^JM42a%rgq$|5P0jE%aM`+G~F>nKja*;bZb#PFl1d98<}oNPP&)mAS!#6>~c@R<Yrl^Y{_3ZS5gefKhr|DVsQV2O#UZGuAg?qAT>;@G9e;9=mQFkfq$z+SGQzh@8Q0Y6Vt)?!@+|MC9;L$4SYHxf932SmFOl9Eo{rxkRg=dGIOb;Ln+pEF8HuyiS@uUZ5aRNuHK8__f(q(4bEH52@W@E>`4;phc$6bQp+Yk6o$5~{-I+-sXunX-2X|?UBRN#u3}zoO3{et_FU}GZUTF^x*8sNWIL8w*oWTj#ci_>EF7wb(X&nLBDdNz{g`Kl&42Osr;xZKny1T-+q2bmBT>fQbSMYpn6OM1SJh)W&p3$e9S4*Jz(v&B&44yW2uN?=609BPmgCTA5IB^2veiznLtx=oQE6k36Y{oW4URQQxk)Bic=GUDdm}Zod|2&`=AdAVzj^&f<y9KX2g0i`%OjFiAwt+*lnKYMFsd96klrsAf-cGo`g2@wD!H(0lc!8P;wrl~G)d3kp{}mrDDqRC#>j?@LIV4NaNG1p>@nCbLI+5|vkzLNc4RQA^yp?*_DPJ7)ueD(0Gfu|LVFJQ_Q}1KJ1y02Sv36!aIv6;aLY{zur{qISJ9)mKLyX#cALJm`;u^hJQ9MMj<buGs-s4ZFE?+<^N|395Uo+?04*(N@}NuG7310K#w*xx<ag6^tKGuOU9s4P-!kOoGV3?5>0)@%3mY8^s#j&t=>u0MjT{mJY6IKbkpdFG;dASyd6Ca^(cAH}T!g@4=mk+#v{3#{&_G{y&4t1N3rm)G9%b4%&0?S@-`&zsVH1Gxt<R@9lq;&4OXNqv?ST=3^%eRo@gRH{<%qyPH}2{Cx`<Kr)uXi2;muy>JJtnPD*Zs%@hO<+<1!{d;L*0;0kM+}1(l>5;2c0FPE45Bf>dSZMiYcSkda;|D>Py@8=C^XI1|mkh6l>)4B?5e8fK~#hUho~-sn0=;2eON-@Vg*vk;k7wM~)?=54c8-YNVmCj2ttG)Gw+T}2da8O0V>!4SQmGy*8iR)8)kAlFMURJUr$YA?>${|bB%2_aTh0bO@k2M9uvARYJjcLDo#ZVo|IsS8Z<G>j#f14IqwM51~0Y&TPgUz_A45$!2H$K!QStgix%!)I&Qz>U->=G~|6AxzTXB;L~7cVe?qyEW{eXChIhR|w>2LQ-0tj6p2pJQPd8Q?rbs=uB~AwIOqA7Lml(MjnJAW=#BFjG`fI%3^1{l8$P#b50d##Rxf++^>_!P3|M__4?_5#<&Ijc-L8PQ+<{ddx0A}V~=r_Ng>AE-Jho|6KuZB1bgj!pQCSfI;dd|hrd??ZxHkvB+VB&Y=3G22z62N3m$7kl&vcq5dnJ<pakHIN#>}%D?!?*9`FyjA~6iFI-&yp7l*iaGAeW;sYBTFfizN{J-b29f5QXHh(M6i)YhR%1Bj6`?6yK1yYhbZa^04u4=8OdT}}LUsS&8loNOviTBX_F(MbAgXWv}PidP~kUU<4I?;}p?>rp^*bvt5_Dn+p`q?CzoXBE%}XFX&yLEqZ*^fgA(ylcH{;d8xK7~a)7ruI$kFlQ@ZW7~Kj@HSn8Ynm@U-&CZcvjyA9>Fj+fjq$ZBG2qAX?_I*<lUZGm!2rtX(an%upZ-lHNdns%r6|ZBLMSM~NR{B|&S@6DoHZ|!5h37$+>w&lcgm#$D5gl*#1#cl(1VO_Ep#AJ1oQx5iFANi=KCoaCIIjn;9YG1X}8vrg?n<r=mK}cH{{b*&oVMx5$fO=AaO5eVwV|rd@^AW-O9t{8FQ=bV(pI*78Q%ljLw8n>27HC3B!c}Ow8ix>Rf6cC5c(hksNJttjK^}$4l(BnaCEi_OQ0tLWt-qrWSl;Lm;dnvQ!VzCmEpaFJ(*{pgD7b1rUiLV&)PRdd3J;!b6@<T1&OsSaJ84A%9hl8k2$<f3sS_s7wN!TF4s7t7YHD;#$?p(;d^cNlXHj!K4IkMA!&J>SJjJOjKdd*9+Kvcwkh?;N7Q{a2nxEKVZd2Ew;U%(4852yze;#7IgHXg`fi>bpEV$65Ao`i>x`RC$33|kKdybJ;}w)3Xs+;4h$mQhu&x|O-ykYJ>hNKSS%<G_<6*g<m{Ux(<C_yzsvR34Yc{+<)7I<kpi{d6TpEB!S>i$l%2+N<l<W-0B0X_Cn5`{(z1r&fF92>1eZyu)t+b4&`z{g{_OR+wMUh=L0|r=E3EG?UtJ!uxb?y^A4DOjWfR0H8&lldOY9ZMVPgNKfX2J8fytrS5;>PeY`z$`It(AI3lSkbq$OV|F5AQYxYF;~)~AwKe`6_7`_Jg^-y@CUc{n8TK_ZiY?}i)1v&RFT&md6Leu3ePzb`?5dlNWpjq8cr!0-IgkP}>B5X3w~#0N%NQ8x`-8`MJDFfEY=D^ain#%CkhIN1XEcILgv!1?UGZkrj$Iki&Z_Y9LdCJ0bRBJ^flute|jLQW+(P2LHTev|hq2FVV`ZEF1)Q(Yy~Qt{}pt?P9GcQ7C^&H}l{*H;8*Va%9M8x~na;^5I$+(<de)PCLVHJa_~?;-`P5b!sJYFjM(iB9>lCWC_lJ*gc!%wn_}{=$Ew*(*iUFq2jIpj}qE&2jgFS5`Mot4T0h2X{ee)flM9E9}q^sS19eF8ekhlsGj))X}27+rKvvM$xN_ge6Lj$d~H;cThSKWw|qxP7j6f;<j{ffMOAwDf>k1oaE%7{(>7IED*|xQUJ(5tEZhS%F{!&qB`L^8he0c8d#Iucd4zx<^mJCp|Ogn%X-O5o@AtuuhVp&zmUMMhq}xa{rX3&qv^Pk<fEmCUdDZdoA3h!+lvl|2;Bw7{R<S4)|26s%`$tFr24tKRG3}MoSOIl4MD=JaDow15ZsPkK9h7zz*YkU;Q~J`&N-L|^glLwqD0&#mVf`}X%%+P=kn^CjOlrH^s=;}n?WB@dx(w<eUd4O58?S3K9nR}n!tTLG0z3fhgqjEHU*|Tj{$;60&vXGG;u|}gpELkfk^PYUk%~W%2ED+r8ZMee8r>_vFP(Po*AA4TKJt1=oKgyRlqg}9iU&E9-wwHaExp;tjdJ#KBz?!`BDuRX22G<R-RR)dKrE}yl19Wh5wB7A`n~~Mn#5x0<yI)SfscFmNp9&(9oYg?Lg?S&(-fu{PEs)t|-+6L-uK<atRfA<6bD3Z#Ax(9bv;i!7l#X45foIH;?~KU{F&34EKh4xotE_Y|9x-eA3}Hx&qV8-NKG{Ui}q()yg1uF}dVY>gNb-`V@c<f_Wf))xlI6vJZPhXSekr4HvY%SahSvv$bX_&GRQ|GcQ~*xn#C`i%AU-`<TyxFCQ+YO8UY_ne%*s%auipreF3YR*XwmKA&ZtCli8oKW2M!p`;QBpBU(f(_;i<f5aIhPrdH6>zePW6yQe4xTbTS0iZ)Pj&T?Hc`s09zYQ6#OpXDkGpbf-s))VXp3I+~qlA3bg!1^)g46<6UH#zup^n?1Dh#Zr^z`B9$s%Z}0MadXtVp_huHku2zUZ3%$`Ya-D50c(eMaXiKGdz_*{q$Qy~<>85CnECR|)FK@c>T!qiGMz?kzjOHL?B^$f(JQ!b1aekF@BGC+KZyzxXcYiWP)rx$q3K460U+6<L0;^qFl9NQ}pDH9!$f(JuJ<J-w~M2OkvwP#_knu$KEFXiTb?g!u#36@d&s&3g6cRwf^EuNzK0BQJ-wLF&bn?M^$U8>i-uC5%nx+Cx0-na)j@5xSo@)nc+dSO!kVf;+GTRun~Hy%7zuCFZ3`?#II0GVYq}CraL$B#Qhb)P3@7MbjniXcjRfCQ6p@Mt<T)WBRksvL0ZKTBO(WKQxo{{>Q=+OyRw*0X7kmfSR@ktltO2q0jqM5CD^|UBwh^G#{<4zMtzD0xwm>59FRPGIVfdA7uFHf;@Jukt_Mlm(&6<I^;%}I{^pTD5*ZOse{03W0zZpPWMW!<x}C`+#A0nDj?R98I&y^?Z1LvY$lq~EoLQT{d~H#GQ>zGcMyIQHx>N;XN#o+>z}MX7h<ChH_|}-SU{I$$l%IMuwF1vY?1<B#LZ|A#C&N?t$M;)42l)?V9>+c!0qrLprR&emItZ5|EaPYk<C%ob1Vl025G`wSP4z}j`4)*X>ByjCgY7VGgyM(Ku#kk^e)C6X(B;~9fY%W&RO7M%8G_>lJj&DBA-|U7g@>5kZiHr+y7(A><>{Rf6b!}oG|RIKH+RnAK>U&>^itC27YzGA)^5XEF&3vWoU8Qh}F^u-%QS0bZFaCE7@<t3aeI{G<nJln}2zKGk^l~)X}q9BoT3<!UeKa6M!Pf_XeEd-5a&NE<QC#4@Mg2h?I-K%u(S9*IdI8S>mdL#dmHEh8Q@V0vgT|NM4EjF`<BP&i{3N@;g>N=0CFW<;rnUJ-1$cKzcAEpi}{|AQqn-r{56@FujCz7I&zkFe6(%02CyovYogOGAGrtg<ZnSkjB0`?xKu!L?ja+5lQ}B36Us6Mq3;6U_u!vsk^`tQK((K%r1RvS(PGI<42PLK<vWk{lB+(v}6UnyuZ1mB9;S6^gvezPyt~CJR1=oAGfmjw29aP6WoED_G51CB+*dp3*X-shn7R+GE7V8zf3LtjX^R1#=lew;eK3)?Dh;!nCukFm0)dqgKZ!w!R-N+qy4SBDNtGxUE;tN3Zk^$$lFmPB%2a7qyms!NUvOcCY5?YH`r-KI#t-4G?7ti;t{w;uMXy5i;sv<Q4CScYp{<>`PY)>4VJ@gI>z(AMGEfAZL2cL5q}wZMA;EX#n3$tbhjCMw1wY4!A@A%>Bh&CD;TlLV-fn1Jy(bigQ}3p-V;%Ay`c3eU&?JR;G;`stnU${0pyZziboGcRk+e=aI9iW7{~<@t^pAUi*F(>A>twW9m;U1=^mKZ;HAs|Q{U#M*-R<LmxJp;C++~Q*V>A8Ln#Y-0#8eT#Qy`k&xuG8E?_m|rIugTK2|pWEH>TIA9)8SJ`Ef5{`N9y$rClWXe_)epxZ(wg<F)nU3@|qR<#4ak1kc(i`uqHl$^4a2}*UGWVgvP=upi^!Z@suGw_e-GT}Sa;-Oat1(GrSpC}8KC_PDgpu}$6yX|A0s*?Ltevys4lg7E>#5fH{W0O@=?J9Ina}r(NLiX&>_s;`RQlrE9QXrxUk6Le1-{Y|SAMvlQq98kAU(XKAFvV7Pd$R!B-oE6r6I<+UCbx@G+&S}t?_3hec$!DKTft2No?q08)V(IzSC?e2!T}Pg3rKp)R2mKAJJsr90juc#2KT($5O8m|ohk|NXaXn2p$`{Ii6o!?(SNqn`PEEg9gX9xjz1eL$NOYy<TJzT>;fe$EieHF@gA=s_KXV$td~I8t_jiSpT!Z>kg#u+zV;=UpS14Tgb+ty%F<kbKqcnmmQ5uJuIjLRK7b(Tgog}}=p`PJWihWHo0Oqz*Iq`ofT$`4g0!)d3ql#e87zz3HuB7K_v|hUj)c~D5A+ln$$zGV`Ku#ulQ5<ch3KuUM?f`O-blXCIi;p{9>~WeK`F+UrUgt0jdQy$L5?i|kSN_&_idmAm4#?^p|r7vv(0hbPwS*Il(uYoi(jyC)+vT%Qx2qfW3n;kptqt^F}Ei>MVX50LuD#}_J{xsG|C|I?ul#kzk6nyRgu7U=Pt=na50`udj}Z5dM5@Ws)zQN`TWbP_V4(M58;u4xaSO54QZt1#n?Y*pdn1Qfr$rD&d7&E6sgeDYM<Rtq@74)_A_z$rz*hGNQ3kDiq}fa_vaMS;Xy)GVCY{5uQ-C|8KNzQZT)bRE-NboDBWPrjWPb>Wy&(*hR@?S#p`?e+7+!c<?C_~nO71YgcohYex7B+q8mUQd}W?1U2(p51=F|E)TZk$UHt+rI<-1%b(%f<7owwny-<`8sfynYup*l_T?}N@VgVFI!NrQnxQLQ6!9C}#&#)%Cy}78S)+V0}YFF;-AjDVRLr!6=$_fy9LE7b@wj>({6?c|9=<r=$z8a7BCYGU=i2#?^y{g9|(;3j^YA1r^*&Say6xbQ!qVnq~x8PHN@L@Jlsg%+b3QGVz0NqH1kr`S#=~wkDl`yI#pxg8AOMr?07h<6)ePkdAK>^`X@|g}c^%d#<pDvw;xBD-35=5wdv=LgSZK%AL---mO{*tuZ-~IJNE8_M8U3HWqNDD^aPzA=&78t2WvhY<%!)ljKDW{Mp)5kU*CF?O1P2M;~Yx{UuE56FV7&n2`_J3sg4+66+$0qRHAh}=){y}^ih>pT|7=Nt*FgpWzMFh)agiM~gxP^<2f#+iXJljx)3|gE%d+N>X9rl(wJzSkAGvr1}bUuTaJ+m`uVhDf{ap9xl9rJxzw^?R_T>`os-+is>CVTx6%_=ZXitr|#pHTwKF9$t-&%g_<)EijYsVUWhV<XFE*uC3$J7zbfx>|S|Z!wL`Hbsg^R#Lpa(RfD&<-_r<dX`^nOsFULgIbbmV^(Q5CS-1-f~msUT<X8=;Nq~D0n{A?iuV*PM(|FC)B*5{ukplczLpTOQ&hR$!?!IkHtei0BgP=(k!xUmB^V7GV-1}~@fps7<mSNfky6SeWlFMpXWPr=e&VqB&M?r(0>1*P0!m@nF2=63Bhbe~$GlJ$ozwjACe2nc&DReZJMx%|eN4;A@TqKPJE{S+AEj6{3wS<+LLU#e0t+hW{OAu)H7!(7w1HmLoaV&lq^j8DF{|pq=OTf{a(q<G*|}7g%jGgB#zum2p@RSy7m`m!1Enx5@zc}t*n7jXC8PejK|>_7pE;TySZC6Ad_gKntBS>AP772;1_$<0sW1VA>H=tjOd5#CLk*xko(dRdp<+$|;lWNS6(kgVHpW_Y;n>}eIrpNG6aqCVOy+dpn3KkV9VjD@Ns+t;Un1QG{M+InoKIRd18mDE5Mn|B-;wwCld$cZt3bzg0S|!z9-x5l&YYYq0Am6&@P|uDnA*PuECV#q-ZJpO3*Z1BP365qFoFy+t`)!m*G5be5e<IA6c2C#W}m37Fonq{vU7>D0}+6r$Q6P6rS?*RoW6-B=!ipdpaBw+yA=V1xC;USOc-F8OdME>lBl`sF0_tQ{cZtJu|dN^ysmiWDwWBj{B8xX(khZSp-7yhLWvS0x)`B?iH1LcfS5Q+n`Hk+Et7Ix!VD6Y!0b5~pX7JUE&1KGCo$;X)4>D@pm);Wv+UTP){dd;e$1`42Au_@aj_%#O-jhU-adN#_HWJ?E;6Eo&fTtGl#Smz%h#mK%mL-uz5nOk&$W*H9>dvUI|p5p(<A)o{BOdRPQK&FFUr?i&xh{X@sk~=bFVe$T7$8>LCBI@N0<Ek;yZJT-Ilg^li#lWy_X)j+w*qOox|pKkD1>?4DKJJ{N@cKjNkS}8Q(u=7$L`vMZN__jtILUyZn#sqjWFZU3@8@oj*$VBDa)FS=#FtAB-AFwu*^p8L9vn3^t${3(aQWFEuLLC)uwG5}S13hwa6*v|Z}-s&urD`TW2#(xlon8PBJ_HBAv54o9nMI!Ksw@xwH+6&fnuI$5Gn5pn^Tqfm$=9k087kNqblvdK<7h#*-A4kjpw&>)K#y~dD7t}%3t-#L%3C2SZY_#j9A24#PHFFM#{eE8imLVw;6!v5zN5#c|&gfBww=(7LC=Q6U#)*y8E-=4o`Z!fl&%^|!0*Rr|yDBWFzFZns=D4~NAdUMaQZ1)~)Z~ZVz*Rf#(U8c)s^Fu9wG&^Au?o~D?5U8VA#+e!xDzMJXz&e=3Gh<^Z4kC7<0`WkSprj$C#3Y2~hr|S-j71U~{vaBJdj~g82|PQR)}YY<Wt0zQ0ojNS8@wP$D8$QEqi|)u`FmQqrd7B`vm@BrA%A?i-d?+O?Kxs?VZVlXR4VH$Xeq3!ravQ<PRQJ7V0Jf7A{=BB5*7jl6Lx|JSp{$IoBQkLW_`c8JCNWpL4t|V?ot#*E#)yW$tO!;n`BdUcBjseT5vvQH^!tL5m>mu{Gg<f+$qgDcQ0r=cMQ`Cl<86u`fkk(#YOiI+-*S)j%99-NE6ig#s?am|26sOE;O4~6A2>}ai7Nao5uH2y}1^#p_OY4D9X9KRxPZWGWsWXp3}n**;v-*na%Y^w0ax9Zn*^A+nO=V7GdH$OEiTnQ3zs)L?T^@-A{$OOJs9%2yCSExpV8&@;&jIo2VuvpjMh*1sxdFO>8TL*+48TEF_E$=+-HsUmMpNM{Y2(%={2+S1IZP2#}Cu?kQ3>$yX>ZUxQgiGNCX8MLNY>bM4MS$;%)+iOam3Y-fq-q8rAA4NdYUEu+ZnEA6*UUb|M?xlB+B5mBrLP-La6qt%2X8RI#t4I&L2s%omo^q3J5CMHG}Dm><BFD@$d!au9hH0S8U<Dx<>Dl9T2E-tDDa{~4ud1O9%@zR0BfrJAJm_${jDq}|;(o2U5#BV#&1ROPi6sfZT)5aKg^xoEfb9R^&|1pn<{*{TJNmBPL!*$QF^K3*b<&6!J*$KiJi8kJ?UW``S*{oWYvzc!%-2_$hqixc6);5S)mZ+1#+SaSFxs$=wtp)W;y3O;3lF-Sp(yE5`wfi7p(Oq|sRUoB6lQs|qW^HVhzBM!ZK5}e{t@P0=!P&5~&%`7gqjovwYZ8`mSRfuiM9lR}9MQ(iTqc>N7id1XjLSqKis^uXMjxZixbQ=3saCsXjC<@a<Qw{!+)Yp2Jg!DV{lv>|7ZRBlC}NP;4i6Cji0b-U9naGINJycHEw<3Bvh-s_I)s~oEiB0binU+^g$To=&}B9#$^%;6cA-I`zN!{O8ma(QqRS(f2JC`MqruFH$-v>ABwrhKE&5y-R|iIB>bh%kmL%zO7QYrTB=@re`b!n9dS9}y=gp(#Et_A*o*#?P$Yr>#Z_PobjQCBFa~fRxQ_3&h6#LoiX7llxbHiqGsEVu)q`ENn1Gzdf7$1i%zW0E!s)5R;Y*JZYObLibe=jZ|j2JQ^C@3DQAWcBDas+>l_bK{5I<xwvuUWBjeqq_%^}sTT;e@s(|2fB{^8MN~cFsjbeOo`Sa0cC%;X?PV@1pds`L_$=Sq$dZNyp(}FwgA`JN}!V#c*JpTb?jcf9)sEALqn)Cgae>ZZExUd~LbW<2wm^+0EX*Hj<(3$||>2YQCQ_39d#XTjSh9U&|GW?Ne(=`Y?Ys&*3;k|1ZtbZxf=mx|A6h_4Nx2t~Er*2}6GnYsVKZ6axbTW6G-5pSZ5c&*#GovF1ZJXF`KU_oF{GmrARxAn#$Aa(E}l<V?@^A!b3Ul!G&2V7yFoE}73vez`=AZiaT^*c-!$I}h<7B$`G33nTd`Up41bssxHbgP|y`C@caGsvFeqa<^LMrMYO8+O?sFkV7c6s>|E4WHS7BI#{cNY*-x8YvUoq8|DD908EuI%}LU}3h?0Oq!v_dwW3(3U$!sqP19oVcv(Jn(=$Cw#VA9U3P1uFh+r7UWT0E~u+#PB!St_UmZC7TgMsa2z^DbnGJbmj!YAW#X^hpSEkyTnxk8e}Q(L(a#whn&bQ|BC*rXCPb}6Si8K|W``okOonbLH@bOCl@Uh}f^0uK+)9IZxm!N?=l4OB+#rKD~v7@owW2?VmLn+n1&n}gEq*i`Jg=?xIZ7V_%dE{(CuCVR2!l7n6m*HSgjU9~_pU`YbRoM6-@<FyMIEQ?_vo|}x<(KfBi#Zh5c0#ik*t0AI`#JU5qPRAV04)t7+Bb$~E1skkqPa0~8LWMR-Cf9?OOcf?Pa0)UKYyz!(^dvr%;U=fjykla53QH%-Ywi!vJxZZ40*TJS(vO&j!>KTiXM%Jt8zZeOb4nUjwb@V@(?LYRvEf{k^QriVuZE1SI#`=|T`QWVVia3JL0C3{Wf*qhY|Oa<0XD5PLd<QX&X|4eCg$UTMVb|)GJ&Ef4py>UE`h03UJjLn)Zg0Ny_<lEFe7ERI2TvdI^se9$i?nG?|>+D8W~yYf%Nr20!g2~tCk-^wx{@(%lA|s&&&T-Zt*eH*AgPkLI*4o%Fr0}tYeRTIpjY!R=r5fkO#lY_Of(0#Etbw_r75*d;bD)(TX4-tC|{C<0BMZM;szy;ThU?Ooh?FXv`31_1elL^eREzr5?ogXSF8B;z!9b$t#U^L%-8f>5y_{5t;_2{9OCNW4l8#yKhJ6E&jvTO|njtLoMwi5I-nM-nKX|9pkWTSJgSpp1R$z0RR;nMjjhlmXUvc(%PRhL)}dpj;w(+Gk(yBmQ#IRRc`T|0j_bV1bJ$u5dZ)H0E0jP7#t)U3B=K8FcxNUBq$#g;zyIojRXqAg{U+{RS?W@3?tGY;s6j3V4z6=rRWv*zw3J+;b7Z*C5Rb+0~!4z_Vy&)_HK>K_Qt$1Ob5X;P2l=x`<k<Ret(U8d~L@kzH6f=cm>g3nE|1Fw!=ty$Wzn4KsD>IB~N&>{rY*P5gl=i#wZDlxZi2~%Bv$~kO{654vel{@vb}16CWu`;oApW?vKl7Qf5+Ui;@%7%;ZQ{bo5FJnd+7Wb!z}d^z6ca_|b^%ux5(Ie1$=*;}h&28xPTO<yMGTCBOD<0H%nw*A4Zi^R6CUV#U+FqFj9p#mZT)37_D)&3;*oyrEw7HI8wJ6ZJb#5i#;OVdo(aK)ekRPby_~cvL7s3SU37i;c)xtQ(vaioIa5009+FI#LA{90z$24wj1L5oE!(B^7v;j!=MQ990*fmRr?{83-mEpdTD&g6ycHzChrXM(Qardt*8v31go??g*d3z&(C1IRU5)k6^<+Gb>Wl#YH#4;FcHu{_d0}XQ>DT8r~PcixB~4jPpOxGKUA;+CM<n)}%UNgLd)k<W!8;`8=WDdRky)$3uQ94NO$Y-fmIED<D>T@Up|;70nFrLP_TTuc~j#gZEt8+KJ;UoelcmEruy=e*lpscEwhi>OVaQ6K`f=)Oeh%`uOS3vAf;0Md_S97!miGejZoORQ?$u&W#?uWnns-SAeghWP%F77|V+8uz^uwOWT<!T(AD?6r>92-1XKFwCdO85Lg9hZl{aZz#$)6MzNk&2smjF=|1R)_))=Vr*uzT${r#RPPXrK*9aiI0Z<AM%N7vu<X<cgx%&}N?|pOjR@Qv+=QKd5B>ds;tgdi$+amE6WVdc1Qp0Z?EJR#_YR!oTnz|~enMcCzdr9J@8sCc4Nhe5T0f0Y;qNT2Szm2R`pj+>C+T$95%}#hL$JhmY2<sFN_l-VoD3-0$YuhK16Y#tWloY}cUnm}!_pHQ8tt_p<ymg?JQq8R*FN2T=K@vXHdpb;5^E$n(`iIQGoH6D)O|}y&JH24xR8%R8xg&y|wC1yq=^fqCog1qhk5a__l7`AG3(Yfl?Po2mlK>bF^RQAX-L4X(_Yd=)l-6%2FmM$x1BswLag~pwc>8b-aih}*77Mhzgc<cty~xg7NBMEpZ)K_M0eiR?Ut>b&y;qRt{H6)_t?wgzb2ln6&AS`{sLQ#^yc4b_^nA%!iem)TqkzBU{xERn^BWBc5$AP|{O6GrnGn=js)X^DgA^8Fg;WG-DvzLnniL$VmVc>Ic1}P_zY9IW#70{uFQAl#0?j5S<{MIb2dkY^^hM}=E=XRDP=1+Y_~qzCrItl$^J6?vo_K(fEV>KdT-Y`4#qe5QfbrUIg5nHJ@coU)EVe$nRTI5)4Rpdgf)mhX-M-Z|DNeO~j2Ywy;m!IccPBHjpuHG**BEkiBhVZR9vHZ_qstgH`IF67X${BIOr&14CAyc8XhqNNil-yg><C>PJX-)%NogW7?ZOD0y1So!6hU2**RwDytD0bjCX!o(JjTsRs0@wzAt4;W3XqYjM4n~vg4cQq{_e>HqvBD}Jh66IrY`Xns&2dn+TF>Y9qv39Qo;z1no*0+mhRNY;yPD|#xSkl;Ruz56~BG5>jEC$J!Ax|i8HTDH*qC0pmV_=-I=1&<Tv#r(K7@Ma5d30YUL!Tu~_Pa>}4N+Kv!sEMF1%>F}7*yk^}h{;7t`$?|#-mfC;+nAw~1hu3NM#xF>#dWEPtTP?1()eY83S<-Lox<tpuiCB_lZ4)lMe2V|fkHau5|nseo1@p<mb#iJ!h{3pb-u5GSI+TS0lq^IrtRii-352_VrT^FMOERQwY!h82FSaS>>Pys{a!aG3qBNl>qVSIAwEz<fDY!OW-@EyTEs;wusE}zN~s_Xo9mdCf$+LwcYXdO`sM+vHWRMD$K^d=)XQSklkJPcIcxz3Mg*a^Uf-v&j+u~aZkx0L!fz{pg1eb2RfwddC)1st#N`}N$_|GEtTxWRLVxT))`6}?T&NInJZ;JPlHN7g8}dwUCP4Er?>fR+563bC;_<vwOp1F592o+Ia^gQ4B%+w&nd)}=&gRf~&mZR>jr>ZwwCxwSakGsDZ`ERn8*(z*>!Yhiy{C|^%lBu9X8gwDg(57ml@Hwc7Hvqv>|ZD0s%jZx*?4nEqtDL)6>DPX0`*PD?}a-9qo)}@^grtQxNCmur^rdFJp^iF_gwr`(@@ot}NG<Eb=86;(iv|1_j7&1`z1s+E5f*3Ob+uaZh={ct}UPg%{Fj*Uy7Zj639RR>(0pM!(bTH5l7lNnec?}1_6PoV$Y-(zqPY#C%Y^BuCy(z`;(E^p|!RB|>QJ1cdEBX@2qX7#7QL2-3S<k7?Y*4H@f?^cuH^cAoWjZKto=_lB^aanK%nju72<SE!--hTphHfsA%7S($S&N(RV|TrqL&`Z4%-gK(Os1X50-~-vk?rc2784-Ob?CBc*mWVxNe754$7Q;!mJgnb2p9%7nZ>K^xR|Xu@Dto$sarvphYTYH2sgPX*HEk=Qex2tI!R>%UDOd5QjU5qbszRz#t!ZODTTW{FtVTX-@A?GzBSK|Z=eh%XROfwIvhY<g}kD;BD?ahBSfdEF^F=pXHVy$C;{WHTivIOW<CwLU)4$-t5-_8Qbabdk4m5dD*BHLoVEK7d(_bcFD|pjF+!VYj5dQ0VlV-!$Is@Wv-CTF3FR2FuTY{Bm^*x=^$0&tQN(mp<(^!;Fg)25|6jh0m7djg#j+piS!I#i7B0rq@IraULKP#m@|N$&ryIox_~R?%N1kdl6)*iSgP!6LV_pV`x#w-N%9x2YUo+uqk|{?<E7|6w1DydEr27|&tm{vh4AARJI36^OR1f|ontO1yT3uA~G=_xf7BlnH172NA5t?n~W8-J|`7?CRRLV#~+hCqKTAqry7BIrPh*Xj@rkp@`VzgE+8UFlt?nM+;RUolVaY-@@#Z5<GUL}J*;W}hUX{RVA?UcphfU}62XEB-0z@)A%`=S;BAPZ@4eB)v<(j<H52d$3V98YCRj6Q|?0@r3Zxd<>yDVtct^4V-Lrco+oM8KMU<Xaj&6)PY#LnGYH6{)cC6_S0{dknLYpV^ZAY#}=D09j;o*A`(3+Z<VWKQ{P)(*HZ%{ReMks*d9jPm{kiFPU*_hD#uX;*bIE42AdkFK-BFpeOBM97JqGik&7A>yTHP?QbQF=h}=<7kQ3xPGHhU^3R*ki+uzOQ>hT#HEs2{KpUHq@0hh9_2QeT<v%7akFrT}p<F3P<pkRY-l&_>QJx;$r3In3a9>O4<GxkUHz%+(YuJ#Ptk3Z!fCb0uBa*~?gwp0OiAHE^Of~e3Y`Het@LJg#%7dfA-=*&TaT3l@5TD^g>_g|V>3C|gZ)`Plz1=~&zrD@2>}8&let^yUrGC|ixKVo0akZ8-gH8*qKAI#NWuZa8>a!~L_mzcMee4J12qp&C8xZF1?y3x^)BUW0R?YPT62C^EHZGDs>4A%z)f3Rq3dN)e8Rr^oNz!B#IU>YAa<F%WVpR@Xh($~5Vk(+jS(U@+qR!-+sM<6#>X})7w=d#ZY@8M}0D&Avmsk{?w<EKs5G(Df70Jko@|M@&g0FZx8{=?ZS_dz}tQO>8mU?RyoJ=upUN<kv9knfDcYNz?1;!ML4}Jt5l>y}7dv#k4C6}j`o$cnHDkK_lO%laW69?ADicnsZ`R>2R41TXCR9#@Rte0TEDfvu0-wScqD;5x_1w8e1EB?2K12_SD1PP**#JlvUVFp`LVG&Yr@U|xJTIjdu>|n6rb>xI9k+R9tz%@*LvnWyD<-gEsgE2PT^)Lk{9?s<Ip{gcN17>R_@Iiv<0Qrz@LpKam&}4TEpcqOvGwV)*ZrF|5SV0iHljdi*v4UVPqcU)il!~WW;s*3|gDNDApQ)*Tnfd)J{$kxxp<EnkWWCgExO=|ee(BBRgIxgd-KOliowD|T<7+U(8<-a~zgau3ScfQF{%rY-0{N`$Bd|JNV;OAjm682h%LBG6=7_p*i4>qFcPC*KG_OuCCBIoObz~C-XTR`hE7;sKXfC12sajQo_!&Ch^Nshgb`6u{Q)|I1zP2rd6DCSa*urf>=Si&sXnfTw=XOlbI7JVRg)K==Bf}VPZ&9+O2{un|FdR%KGl$1UAQ9%mhr8swJU;5E9~}8)Y1%B0<mlsMqU+{a8R75i8Fx+o&F5~`0&Xrn{A+_pqrYGi5^i`tK|`>oOe$)TJ)CXD3sN08vE3=R7s1Xt^lj}u=|?S3-YzP(94F+4<9G2#U1l;h(fvO!ZxrBoH?`;GJqbcBt8`Ec>!iPxx_@aFwd+B_4q=$@5rZnKjk`&G+V!99wSp&4Ub!ek;Y3YGdqkWP((55O8ruvL$~{n$zB!ukLR3E*<{6GhnjkN)`cj5sHvZKuQ?z{8goZf>l`dOOVG?hk0~2(GjV-Vmv_8<4G$C!^Os!S$t+1n-u}-4)8@qYP?y$PGQEK)2{PKILqiXCqU5$LwxW;8=<O_#BCXGwMBmUWNS|<zKkN*5^+CI>FD#otSa-^8e<@Ny%*L&|0I{YYv0B>Nw6j)%xYtmMx1-0;PIY$Jz%=*=?@T+^cPR4|A?Zn3hJ55EF*o8fKm_ARs8QWEPT2VU%RB6<q83B$35C-5yay+yX1o-<fwOTKu&6?qjNJc*mIxN&oQOlYTkL$L6NTJq2orvmm|0icFh6#<MbeE<m3f2F+Ne4X7c051^9p~6VU+Bz5@YVI0nI??Mhk=sT>7)`i8WoLvV^-V$UUcJU11P<WAzvw#0+B`g0=Qu4rwTqr|G>0J(_UeMjvP@@bRcuG0Uum_8T52ap;fNY8r(glWaKNj0=rOj&kn(78sD|?D?B#>x`_j&Fd|}NStav;;IpUFNt+*sU=Dxs6<RnlH^ou|;+7c{^!Z7Q_)1}hT9ngUL)=I|d|pRmuKu(R?)BU?`_S`R_mDrp-ZA7P$FHz54XH~jOSna`M}z&diik#?VK-e5bU;_2b@(2mPf0}Uqbw{ASAghfyZ|FvTtHvb=YL2rgocT$<O&}Iy#if574F4Pt3w``uo?iBe@0i%y_RXx1M^}HuQh|Mb#51wcU}vGLIqYR2cZJ#!<1av=%A_w2KX>JTgXgE-eFy_gzy1CT#mD4B2dbFV;#durZX>h6o7I;_OgqcJ<#a|ggc1gK39TNKKj-VFU?l(tQ+|>!5kVBJviu>=fMocH)(!-*9gG1Yczqklna-{L+A?e@!^qJ29gCeDZjTl&Fm46=kIZX)dvze5<!0j>nGSl@PGlK_bIKY5!SN53uYFPq(JnZ1qLM(|7CbPWu98jAYkx-tY2IK1R=-Ny+Y>+E({6h@ST59`Ztln1*K7^jP|7Ns8IL`ftXy)fw{|cj;-z&juzB2M;db5S#sqPYEDO%cRy-w%Gv6OfTwa^US2=OVC+`c&!g}zl@FrpJXe>I4S$`o@8995r_%qj4b#x)KD6+d{&;w}CRPZCzCY8G$)H(_0xr=+%(->P2<pnianrK`uH3EXrE+#kN|%uvImVSUNX+xlR8ujwh~OPVlW@BQ7J(*2{{#?F$ewV`Oq3j-4FSHZ$lRG>N$8ZUDt?SE(keWT6~>NPRr4ivSrAy6=TMAJ4r#XDoN6B~!rMBRK}X_mYNhDVeXT}8F>dyU_)o92i<N9%dgF1%aE7({h-nX(q;Ou4%4>DIY_cx)3yqfcR=SEf9=C_QoX(LOF`JdF=_OU!Wxm^MZIEsJIf<<iDN{XdF={vl*semp2+YPFTTzzqsFIABuF#D%E`==AG8cye8|WEVm^TD?#xBy6B5N0^^1#$rPL)}UkN3wu>Uq6K_J0XV80eHT6zR>qtyytvS3Bf<p4Pw+WNx~5t;<Trer3b`W7WYqAMXNE<pp{s+rQEa`ac+8EO*_QEQKD=H@f9le@<QpZ+_(uK1*<_B_?+G8tN02HT6qQDEmJA?;B(Zsy4_e{X0i~q?j`=U({;s)P2{Dw&7N>til`EbcR*zSZt^d#>9D~O|#+E{;xfE?FKm-Yk@>*x#`;P&xb|bR><}WenT|%)hy-pL0@)Yg79U{cnErLJ$@lQ)C79aNKIM{M8yr+E3l*vfteoz%KIu@0bky7ii2J%=oA%ur-(IN;PuhJ+1|&PutCJ2OqtvDtp<SK;*aF(1HOQ>CApvW{J!K8OG((y7wT~Z(CaI+0I^Tu*N&(}N-@?>8y*PXvtSmLA=S;*e(?b_U>u)(_UC0iNL}&FROp>~43VJZ5PffxY+Omt1^lcD9U7%B$Qv-@q)QAgEGWf~jo5`->106DX&7CFvy;Hf=cw#dSMq#x#t@LLFj(zLT8od-RrFo$&E4Qr6xALu>$vWwzpwCJg6XJf%)snTOx(Lzd)P^x63|kAX&vVfxI}T^h}?SLEt^h1{BfEe8Wy*5W6+!x1H=x`v4w7PA=;JeIN3608BjE^@9aP94H<0{w;myPtvY%Ou{tSnc_Yi!l8GtNi<Qjs#=AEr3v!w<rNY?TEa$%-;ZxARpR6grNuuJ!d6jTVmCzWERgqOrycR1|b{n4Tdvfy*ViGYteiQ#Zu`vy0O5GSf3mx^=jOF(Ks!zc`|1%X4{9}maWgI)T9T*4YcR{5aCvt2bPK@h&5OHh4`$rQC1aQ{iDjB0}Q!Bw~Fuv{SlBJxGd!Fk+T}NXto3YEQGN2j$`t5y{FJ$?8)WSYxLVf|dd~5ABEo79>fDttJ^<z>gd66*MU~$nnv{lAIa>EnSV}vo=duQ6#{rmNJi(MYXVzE~dMQ$8c8Au9`D|4#chfUK;xz$2B6V(H@-en#hcpUXOzU|F%GFd>gilnHR{#89%2Ohu3ec=W8?g|@TLa)SkTjHGSmzOf;0lszTm_&m5e>6~&n+=ERC^M&|qox4?00B7E3E^Bv-VsH7rPNrkM8hm_2-ZW1eXgtKS%HZuU)Y{r!m^bMw>cPLAtlQj5vT}8q>2Yv$U>m}Q?^H*wLUqbXytSsO&^RnWsGu|_W45k?9#|h1?2;@+Bf6VC}G5+l_&b8-Wt3^YIvE17Y%dw{%24Nv5fUmFaZ$Lu!gp|Jt$)D;dv3{M1Z}xaL}mk@<1wVo{@wKQmB00I1r(_wd#~YwE$48Tg$^QR*(w{w}nDF^%(qCOPyyN>jR75Is^EvJkf6{`oJC{vnc90N4lQ`1gFIG9H78PqQS2bj#~(j$|Efd0mZ8i)6U9j=xIlvt%8$tWiO-Fzn{FAu$KnBD@S4p)~<utO${x^y9VTeuMkFFDOB!iPG8gPLU*-thbX~s{36j-$-7-aInc#Z<CW<LwM@E7g-O?9D;w~HdI*sI(DDVvl|of$I^1z;iH)d_KYR0n?z|)`f42(oP6Ez_PQb|r2PG6gMp$(6B*yF?qWmfc5Ojh>3XEK!Or#aEkuZl#1%$No`Oit;J$e#)DL7e=)&X)R%V5zq0U7j~Y`haDXBwQI!p!~^W{?@IOI>x6h_liS(dKI`vDg8I=PrA)f8S=<2^%G$2NEsCHX1&eY$!*%Y9I)T%Y^=VcS&g(bg%%2$}96*DF?Oz$aRh^(TFt*5h=y$-^WE0Gphos2-~r4am0$FQExYkp@ikkjsKKJl~##8sx3j$#1f5s0~{5+HQ=D1SpE-M$SD(QO_I75r34l!BCoreH?Dd&k;zO~!@HRLk#MNgYEad%pJX`1lFK^v{RAy}Iqa0hpg9;&RgPcXria-uGKmuBGKjE3C~v;ZQFa?8@suihw|(7bpC$rW6*Ri29vd>EpL={GYw1|CSEHyI{5^uxQc8ODl-P(w{cpiVEhJkqKEu0&U>uZkU*21enwZAp0g4m89z|1|O&4Wg0iD1K*#vvX>rIbV7M_e&f;_Kqk(w{OPtE+%w~q{XuOW@5w|<HM&a3*=db?5p3?ikj48L!Qj%2Or@m_f(UY%uz$J|FRVd!Dd=!x8K|FPKa6x@^*fwe#G-@NSqk@F&tORv*?ccl5P&$nImR52se=y|*+S^l3Z_njmxL^hqtojj5+HQKT0`j;*t)|%U;?n)P#%`Wg5q;yG{y?HD-<?hr1zkP6;n_g<pxfDok%@;u0*>lNUVz&O096Fa<P)1Og{`&v#_kS}hnR@Q^WK##9jl@U`l5=j)eskj^x0HDkMm=g!F>W~*U;CIO9J)&zctaCoB=Bdz0G#o%@5=GQWGazeNnB^T7*Y{7POrvhbyW5w-_(j`Ytf8-M@0ON=w-1@DzsnIzi33-y)w|=*lmNyYQ<P6^FNpe@`!T}=guxtbyQwX-cW60!LOBg>UfbUO90B(M0f}#z?YHWdXmj}<X?Z5ZBVK&0<d6|g$9=j5X*i+ihXjNF!&(!JlxpUJl!$*<=nfRM3`bO5l|MwR_%@v@ck@}uwMlH1D3JF|Lsor2NSadCTKWNy86V};=UcG4UR=uhLBELNZr9e974Yu?Yn=IXco|;zV;(3K$25Uz|82ZeR0VU1+ts6Di;d&rrFI1<WY=S=xe|}<6V9)1jFMw_ykZ<Bpz{uu0@qNOv4Rf2_U2n?2IJR{NOb4v<==CLYO#24u9&H2f#sz%R9w{mF8T?#-)_Y6L@&Sc{7y~#4i<(8j3YS4$!94$jm|omv}-<cN_9>snLrjarm#miZjA(3ZQCJ=hU^xrXMlP3^nWo`}sZXpxdsXgp%2XJzx%R^%nhU``CyPW&l@~KWcu~cN$Kn2tM^G^b!zGON2|MSlHz|5ylE|aT+>#{^4qVEk+KI3YyJ0i0J)=!3VtunW~P&-jJ)XbFT^o(!V5JZbc`9#?gBcllU9}V)xqrqFU<M8ubW@U<NE?>T0b)V9Kj)2pv$PJxM8r>{XIHILDm5$Jm(=L1B_)-2uJE7#@U%{d(*B^sgB;;;S>>;Bw1`g8hWvm6iK=R|Gpd&f_ALwKSyh2{SirT7vIELW0{B$?3n`Mu0?d5LRezo9C*s2=FvF<_(97-H;SDUa1jG^z0;Z3j&j7VqPqAvixegISr8is8!5IV=Cv4g#N_4s}dBXm(4-v?>JrIxatb-<0EZsQFlRwtEqg5JBo;p^s5G;l){{_ft6=qUp*r2#QvImkWv4zJ`shNU?|;79-3Unz{C4Dx98iYB&uNk$igThFYda%*Jd115tOv=U?y)wB8V(-NA~QV;Bf;CwylP3=XV5xjruLg^W|~SI}wz??$Wsd+r+M0+_xZ?$<=$<*xg#g^eIY2EPwh&c(cdDO2wWc)a5NRcoufkU6Z$8hc&9_gQg6)kG{*Yfq{HhFU(Q{>eJ}y_*#9}^y?^I?Wqc`;r8LEx}~#_%}kDhc=lZ;ZUtG_<WMMYUSp7TLEW*U%q*b;WF@Wm<V_sg0PeFNX1mi8*em*KjhLXd^xg;u2(JV#`((qPxU0Hx6P)M*9WVo(_fYL5r0Eso;3#6iN${3+mDGV?yKhV4!y7QK555RFY)&{}_x5F#PbF1}wHV+lDRqnb8aI*L8}<kX*w4p4>9O<L5oQRf!Dv(+J~>*$iXxwkL<{)rwPQ=M2by`CM=S0;&L3c&vGM-L;5QyKTeh3vdm@VuXNUoPL|ul7UPXnJvi2<_0@73}txO?S0UlhcX_oxmy_f<lHN|X7;~oJL5g`O^u7L;C%0A{JoSrK7F!lAYX)Kjihut--7Qr=1)x!?1bpMBYb#|*eI`dU;+e#D{!LLj4$k4db=w&mYFeI;((Pl`9KRxiw@{-=xTR;s~Fjh}=ZOA<PImP*Jxq+q+s-*F!-F6KUPW4}qO8E`VxZr}s8mhZ39G>)lNiNl?T6c-B)TuR&T+nQ1Dpqr}pC^faHG9`<MFn)8=%e-<Ek!Dx{3lR<^9^_7MNuPugoJqdxLYt0lc4`(nm*-?Cgyj!sfZ&AFG2MegmVMaix;Sc99XVqJj9YCvC1!d7jfh*4ayvz8B;LQNxrY%DCQjoe8v)nE9E0~Vwcr=P<jMSkwwO$tNaEYo#R5O96&*4E7L@47J;dZgoOoXgFxpY{U>{*m2xE{V(8&X3<qkTf)fG>(T=4An|y#?;RCJFkOdUnX;59>rT~WBZNF^L7(~Di5;2hZztK}qy#ec`EN3?@a@_TME&fv^0R<M8nFM29>h4wyo?mEYU+5%Vz20`hqc_rt?(yV?vrGQ~l5SOk-9lfiRjA}}Q#D&CynIJ72&%xE>Z$2ro(^_UmSp&<3qTuFF9zXKTUS@OiiARa{SLIyj51J0d`iK!@^v6&8m)yzGf9))qo%8B)Y?MyX?~?U(L4r4)ue5_rZAI8(#YviwQ4foFl#Ls0)*1|eo%mq_i(%LZb#5fhh{{QwkX-OC=K<qp&=?PQzdwCK6I;uwNd9-m7N0|$eH_jtMqs`BBNP7K=2+r%wgS=G^;&13O}sI-f<zB?Xu_zKd&TH(VbB<suM9I2PTY7m^bMs;g<Z3RDdz0_Z?>RSl9wX2>20GCEg>o%lN^G!PB(ba1L6~xLh#Wa>O}!7K<kt*4tn<@dT}ltzdJE-G(K!zR@`Y<1M3V#e;g7sqr1bhv7w;g=OIilCW6Mt1OD?W`Q9HCScH&IUY^vYj9fln^RzyPypE!j67zn3Moqqq12b%%Egeuz$Rsl9ak-w;V^0F29zwqn7ZqAV}EId`k%Zr5KBYqc3%eqP2cR$xZY|6&~@Z&+*Bfdr^*HLZl43BX_x<R9E$6Hs7)Xjt4}iXmX18Fno5jU_bs%f#{X%@lS=i3xUSv%NlE6<#C0iXW)WJ`4|WlYnGQC1MNAtq23#V>6x-0$qFzUhv_si8h4!|95~mdidS<ZmWrN$~6bxJ~6P~=21S`(d2p61*XE*{{D{RA~Orv#-3yS}2NSQL{^}!$I*bRJxCvC~N5<8h;nsJ3Jd>!hAS5FG;%<dPUU^Aap+346B$;ts8{KQ0o;weF%Pu9Vo>qg1BY%`~>wGi8-%=1~*cfT9<a!PoYZ#GEinL{X2)jD6(^{wa`khKneDC4pc{8D_A24O;J3`w|Af8aNVi^ZTdu9yCLm5M5-tdVh7kPHf>>~dtZw8##2&)&2TY1g5m0u*K-@#Xyhwfs?5-hB<94vhMu8Vn9uKRD%U;C&M*4WFwrQ`pz#9)f=ZUR@9v<A8I_-6eSm3$!qP^BaFK7z{hGik*I<U?$Hmeft_YONS<crgv7_I^%Ni%;`J+S8JkbznG<weB;Z77Jn%yhhL{*wza1!JA(Zc(}~`u5O$DR?z=NdxT3%8;<i+XxM8@rBCI#d)YwF1Jj0#?ABL!S0$TQTUPag}k=^)1kBQpMlM|US7qXH|PMFI~UGq*cnZ+Gv+<gINt|yEY{aTK4&mfw=RtI*;-(|`m?XQ`PAmmSt%_fCyWUAcD*(KM{BuC_Rkgd{hmVY!~B59#)YL%k|><<ma4^&-mnyT^aUAb9_SSEL7X5@4;7-UZFIA<q_yBKFjWO5+&BY76yg04pA|3o^BLas=5jdkQa6rCHnl#|a`v!|*ef+2GS$<xhv3o(V>5r%7fW35_-;vC(Zm_E$)q~ag4go=?)Wx+Yl9@=TKXL`%AhIZh}?nB;75vM}Vl+z?VX9<4B8Jx-)sM@KS7e4fsGZ8bU*)N#r30Ka7&7(>MYYeZGAa-)(ekS^thrpu99aW7saiNIPHJb=YsrLeZaXZuMDhKCgZ{)v%f#D&h5^@9xV<z^{U`M+?O*uf6N#^GFMb{jZbH-1>O^ujfxdR5q)SnZyZslxIi2Du%pN#GZ#8&sw6XudM6j0@~rGEuY#0P4H21<<zZaL|Jk{jP5B0xB_Ni4296yCRC24YGZr+=W!7&qI8w#@f2FgJ_v%$Q*G2+(N0kA2(QqUIO9ef@2MdU4P!=WC;JyQfx&WN5y`J7Q@}0LzPo>)0rb6(4aCxCVe{C$Wy?v4R3wf~fzkrN!$#xKwZpu0KG;lFwU~i;pCn81L@CF#aAPo2Gw{tQFtH`ztxr2NM{cac(Pfk_W0z%=vd!3IJeLdW6&$xki$zcwL^QPJh_>N&;5Wip_0$2XIhhw~%R?i&DZ6r@)_3MM&(Y8K-G3=PE5xG&a`t|19qG2a{D&y<BeFC-YYO`UxmDu)L{pm>qAOIa>V<G_HIK_^~7Lzama*w538~R`RuO<f;s?idMo+1?}U3j4=GmBdj#3t~VF>*HwXfPc;ji>J+mnj6CG#e4n4$0@(5L=K*7D&rK0V)4exPbY89KqT})_<D{`vBr~^2%)P_FFxY3TxE3nLCxR5twx?5-K`yRLdqQ-SAUM~Ffebf`@JO`x#VssXn@Rvgzodz@U;HmNu%}8HkLR!tSJ_dn9oao$Ul%qY9Fyi0Gj(+3UquJZ&{w<zkbhAC!^rdo&=VoJSSyGW&C_C~<HI4#j+EGpHC$cmA9A~WNWjg>iFZjnog{7v$}Fs_uK&Q17b5cD7G;$k$JjWkB9rhG^Jw(0f7uWun<C5hrei{(myL;_@9S}}g<I~!v`9*PbZ&rg&T?H1Ee24-shnW93Y2WqgOqBq)xjd45uy&-q)S?p{Fr`<M~VNm4uN=a5UN`fx#~6$PRfx3&8BnV>r-wSe6+SG1R@>cYgkPgVU-~29VjKcEuhl23(!&lorxyIsWIWkr-E1<PFF6WkpSsB?BqK!Wvp;Ukda;opfLmfxkQ*~P<^8(n~DPPJl~ULUsk&{s>NpMIlFdq`ieHl=fHbhq9Pmj)T?5c-H}UnXIqvhO4Z()vcxqVt-;HD`cI_g3{(Fc)W;?ITE>ByOq!R!P*d4?R>V0V|8+9fz@}*1+N_BJ9L(!;C(t-`6zEZTmj1Uv*8LDJkv~uP=nxAC9HZI<6Qv{cKm&d8qGC5b^47ynpaKw&7~fM}#&7sNy|Onaq{|0ujxR-Ac5WC>dkJK6wQ5vdoIJ=!hV>lq;IfqgG9|K2Bj^<|U`}+L3(37v_iQjFGIMNwGk_SyGGL6c@R(`R=KadnJjW(*4d!cHt!_&`u(h{EmPa|by*iW6T$N~g|1izhrAip`0_kT<G6q~m1e0?((e|^^l8Mj)`ZJ+O*p^zUgOF2H)U>;CW_`X8J{ozzsKN*@reB$ep8M#AN4%B2ov=(SF)~|DClW<zAt+OGI4(@?9jFX26ZgHSiummna>Ogza<=zM$=QC5xlD!ZRUI6_w5BY*L9`8wRA&X>baBT+1@bCVP45I4&4fTFFkZ5@dY(|xSga_;_rfsD+6M5O_$W*IR0dlIU1n3ln|!BU<52O>Q7TBB=PV?+HQ90&?<rxkoD{y1&<nH36QH#C?D2`0#y}?OQ}&^wgexn*w*m+y(oFIbBiaVgO-?^;>!U$;>HUfbIm({Xp#y!rbr<^!&cht#UlEH})|-4~s1Zm?R?>|NPTW3$g-nb2(jXr)2%usJ#z1vFAnO8U`%8&;@(Td}a{@TiFgcHn`Km<^qLX8n$FMPewsEutzOhLFgZ5!b1V|c9j>W;aoCB%tst#T%a)?@bp36Xy{h2YZ1mX1bn<Vi`5t9z*hR#1|aOVjxzznSWA|QUjfcU;bfUjGG@4V)J;^`9#wB}yp*Z>s&dR>P5yI`0L0ESct0Ym(6H@Ymq+aa0UenW?lsJ;#Emgp#m`P~=TRN9yPZf^*{YLWWE>^lY%AMIJu(9$U#mZR~vSzcf+B@~>VVxClt9XV#|Gqmvm^P3k9#P^sE`1zJ{Ax$TEz@&{53ca!1Ik+xLKAc=cT1pJgzG=*~w)nxVjIlqPh0SeaTuV#@I?N{j&W@9@{m<0e%1u>u?R5@|-#Lt6ICZ?AJv{c~e|XK%#;J0dHx@k*>c868aim6p=B^GFK{DCYLFy)$3kPwqTg5!^7Jz2cga!>%HZk$bOoKQRXD_q}sg23UnXfb%Y8VFv%N10~uE&Y%B&2})PzH(f<z(tb`Gu3)8L+4?K)(oXxB*->LR4=vMy+*hkiw*}|3%;CwxxL>t|W+|MTvWA3CIWx7Q=QjX%Jr<w1x}vGey)iG{aLA8j{8Gq*c5t53Hww`1OGv>XIc)<!cy>oU&dp`f-WPNQFk67AN(xRHo0yI+<$%O#+Z$be!1f8eU`K{QR=ZHC3)2UlNYgRmUW=g_9*RF`1w?$sg+vDeZ*T${?iZ+v`QFubyz(<ZJxqpxDSo1!tcaQgYZxRvPJ9bfUdzpbRk@zozx3Ot?A{JvUswMc;oB+%R!|suNp4+{#-g(V{Pv%(SJxJr4TI4@piU(jq!$5Q|}V(48F1mw<ANu<9*^elwYd!&I%;1HTe(FaR2<8SaX}3S%ztKmoG2v#u*F5ZmQk9NA#ScfK~YxGDhC0N~~4q?nT=M2&^9m6xm`Hd1G8ET0$vOP)mWpnQgDltp>l7MYj@oY4D}A`;yCdq$^lZr}nE)b%6l98a=6?b><!S^&JXe!9`*^vJZPn+Z<zM3RAF&|wA6+oI116xCJ(`aRT`e9NgrZwG4u>dE=nYjBxQ;|B%310J6;^<4Y_{EnLeTKU|Qun0pIC4e>LE>fT0MejL>41JHe^N=hrL;u(YE+#{;(IexFe0z`|bn|^sx{NW@6V3g|>g_#t-*kRBkJHkbvwR)&kJP50L873EidXh{LX}ynTY%|O%c5(8`>!Hb7?_9n7z`>?<n~P|ApH_DCLyEA0Qv1XUSYgUJt6=ozsh%g-}sBZQ8V0(u#mi~`qUW_Ys!P|>@BGrM5rN*6X1|rbyVFQWcJwB?LM?O!duYOb?VNR0PJT%kt<Wg@t}nG1Ce9<emSAH19oaY<Dz|zK=(m@Y<QsNndwohB1)I1uZc>q48bml4FQ%Jj2-NIoBZ!NJ9vSEH^fF7W?Cz8au-ZP)`qyX&{N)VBn3fA$C1@xCmj49ROEl~Pq;_z7TxtDrR5!idU9Cy4<1m>wDU|t@qW({FUh^fIKl|NG-_dHYhDRmw&e9idZuyMN7Fkb*jyKp9GwuIZH|08eO7agQw04hI8mK)ZD}xsnTIw>0QKlg&A`OvNE~<4q|pvnjbkpw5_2<0qxljcGv38iRIsu^Qbla?qu=Am4uRj?iBA26LYcQA?tsdoR{T>#bcO@mS*%_eYtA=frBUd^AT-zCOMuR?B4bhm=rbuCMYUgXvpca>jdwVicola1vzu_nuUl<EqiGJOf;aE^d267wp)Rl1KWfP0d#ip4Iv!=OaP9EF;8PD+22jzvjYPpH8~%2W^INVk{y(nhw#5Ttz!d@wT=KN9qXC2ieo|M=%e4lO-!p0tuFtW2>k~_<VNs$4dyvQ3+vIzxFe$YNWlT{D3+%<}W;Kpv^IU(fVy<H@JH%$ynidvqgrk#~cJ^+qqv#}a&L>b{uFE9H`>AiL2?XPZVHoDufBE|Zy;D;zsFTYkPAaOyj>Sn)C5lRb>64c8;BhOeX-KkvMR)s8@%j^nDJy*kz16L8o9PX+RdTIX*pTo$CgwiT5<h;B2f~RNqmoMNK)cv>=vU0PBfP<Nxn1xxD!l@}f$u$g`G2)q=qSXgG!2z48=zFrJ1>rQ{aq8!w~g>8KWe(4>!UcqU~n~~SuV^RV~N0%Zk#2>^Sxg{ym{cf-wgxc{pYSv-JRgU&WW3BW6N3T8A?h8!~&Q)Q|DNeT4IuWY;oQU!}+`8=9WGfg$_ehRDm^WkpgXmqGrLw_3}{i2o+s9W~F2f4-7n_Ts?`Qd%2=)*F(-rB?7|n^=V_?Lhb9-48C*4VUQ=+4a)sGM`s8L>GZ@DvzT&r$o|M=67d=o7U`0d^DG>-dK?ViQ=6NX+-ayV%Mk!4t*L@Z$FHzbbC(qB@CeTefK2noOZ9fi3_|@<Jby%ALIu<iKl1QiP6YND#i1_AiydqjwETH%sy$7*1*Pt<3yNVS#^5ONaaPxOWe=QBSl59!rT!?u$Q*;73-D1_6T6oLd^9K>aK57zEbBVw0wIV_|D{Y~V2-J(fDK^5I>r`UJwD$^ihxwrETPmQuBH&!uVY0hu^LS0&p46K7Ijp|MDZWUVl%cw!&k@>)kno!++W<<!|48$NDeE52K~T9!s&6milnH`JI+1#8}mSXD5AsfFJC_m^0_F+{y#mzcP~Syq`zkyO8qH1I>HFiAvINFHmXKNU%|LR<n^zwIR8#7A802Q?L-?Pz6>p9mTW}G4C|M?FXf#cMES}6+`QF0IlK=SsmG(383;l^1nYG{JIlvfB0I*(vm6>-tY)dHQ)`yOh|4`F2!(S~{&*=7Qc%H$p}dA{i7b_wiK#7FwI;AsQhkjxTnc@z4(1c<o=kpbCv>11UJkIDl@Fw05}GJmm<1&>_Xd>RSe}U=ZY7hym~uI{K-Q7~q6r9sQ)xSN3|RsoVR&s1wg9G8oK)?vAVWLEc{ygPyD^p|gudi{ko4B=VKirlLKpt4f)*ln3_X4;jke`0dLnCsj*u-nE%!nXZ!p>F1cEcHyPqQFF&3s6Py%8Q^J*YSALMfluuB2z;kK)G=Q&n@jyv;EHbY25I8T=DAY&W1N5g86o}j|*d)&PzoY;Y)WzPL)fXW#M2B<A8&G^b;4O(Zd4NWnQ@yd_BIGQC_3=7hol>0P51f}4um=lsjcDU*%Y|{ec3WW8JLG~1GVMB<>e9l0yMDJFCH3`ZaV|jH>W;4XqE{6kEcGz3OY8w&AOxN4@UsOt|C$k5L1RqxOSrb~)FJc%gk5iN%hPF1qU_$^6Q-5RT1Oe<3!7&!V;p~O^Ah5*%;|LUoi`AzeP%kCya*rfu5W6rSo59LbK4R<NP>BipWuQ=w@B#^@_@1)ne2j*(F?5!42`Wy6&O1<CB~siMEhgp(w5tqB%U<wHhTPi<0{S~D`$gN0PX2Ud=0qy%TVaUp<>5-*7qm{XUsfTIa=*cTLCEJU%~BN#VQ50pay-|Aus+j(k+F)7*%Z)Fm!ziUh&z<c$YK>e5vS4EVg+cN%Me6J3&UkWP`fEwz)r&~ufHgN%4_vSv|$T=X)g1(H;Hj>Dh}!u)%D-f4G!1XP19G@@|5gb4?`Aa=tuoP{Au+ZYc3Ag<fE}D;gl9+z;KQ%rK$>H6@A|8a{~eA5{=!zh^$VMC)zkRa=uR~eXz@WKPFE;`Yj|>+&g|xB+`}Xm<{kSIpYC68%J+%4vlDl(BqCALIB0Je}PC>TWc>gvD;^~wPRQv1M;l%7v>Yw+@8&6lK+r?_z+PurgP<4);teohnJzU<WkNX-FIAx(q~Zbzg>0nv&SUv+6s*H*u#HZh}R0CbJD^^yiD~(2pvzE2Qg>V3flWc+L`2P{{4;nbQ^V<vv%MQ--8myQqx0v9i|rAE0fXYj;>9f0wimseZzp17?Z4%7FfrA(g~;}2m%QM17lx!R)R;7gJF^O2xR5c2Lkv%%unzxfg7^2f-Qf=_JI3d@6>{;^X>#kF-)dH;t~CJ75Ac7M`E|T^f#XNwf^;A`$DM9cZ{BPn!0MmFU2zg<*tFjflT3pm}HhQp6HgxkL}R|Z^8tO(~Yk&^x@72d#&i6wTN=VuQE}>avPnwPB?#=>dPF&I&E7^v`XkLO^;X#X(K2>eTOY-C1x;<I+_ic#H^vw!CwUV*hpPxnIJXxfpjrS2AG6VIRZkMs5~U^WfEW|+=NTUaf!myW&z)Or6*#(7Vef3)YC3ev&rg_?gz|Jx*wQQs*_1Px64tAfGgEcn?Fw;*wdrGV%g^NyK`W<?3TmgkIec=7v8W}x+EmgqS{wN2JxDLHLemmzm&tZQJ}M%J`8Fg`{KuH;L&>UQO9voHe`jI@ctoT@EYOd4M}5luPIoedw6dmYoRh>vZ~Ji4Gcr0qs&Mo%kj!*S<H`3R&ZGi6S2(TL<_Iv@P9K~$7`cT4ERSY+L*Wv^d-$E+&8%i9mlpaP--t21evzV*7^8g&t!e`*OY{{pzX4J&dc7EoNSUDENxn;W(!J`9fUcLR~dzOLwb)Pz9W+FPYd74^Z_38LZ~+k*U@g|2LJ!Pxlr`squ3$x+f6YM5GhF@8(s(L^vXQfTv|jKkDMjOjOUzb>fbSsH^m)sbHqst3*!OYQD5H64RA*wi$jy=|9JOyTqwjHV0h;;*1?@UC&Mt?@dF%nV1ZLCLoP($Cn~^l)vF^ZmUc=LQ8<<fo&4m{9tnzUiZN(VGR%Td5lYrqN;!-`7WbuOGr^_1$hbt2!@afyIb^Sxj}OJEXLGcE2T)B^V-0P{07MR$wggOWwir*&7#N$w9FdK=6Qr^Hj?>?yb}X^h*}ngJE6nXMkhD4M6>p+;hM?=XOSvq`lo>Og#mcj!llNo!+(1<a&PU53T1+i>=<u_gZaPS~FeH0~Lym`-KHf-zR)AI8asU<Bs5bXx%|}6TxwL)!jzN*83TZ87bx;t&rwKJi(ITdXvm)`F%>W)b+J&qzL!3?Qx9lWjJ%)Mdn=4z4IpH>_Y<$==Cp298gwh1bE-PrLK>1q;N+NeJ(A+Q8O`4>jDCkmSnB+g;KnV~TZ<M~U+x%8s02<?3rXbq0Jr&F{pn;z$YjNdNP4t9-c(unvV-+4MWB0*i>PQR|KaR%B@F91X$gCGBRsBPwS~2JmxE^eQNqu4|^QvN9@+<Rj$;)uCcIxNlZrVlY!f7Z2MypO}yrz%jpE0JqM=>mUjiAf7E?rLx&MJ~#2OTb_99qNf<+SModlYXlp<A}ccTV}B(7X}_U4ss>wya5(q)GgE2M;U<v(oS0Ee3}}E}6EJZ0J1&F=9YEM(Z+tQJKy7oK?samH0*#yr{pAR(Sf<*A{%&ZImNTLzB+wln^dnn_Ef@6P5=9XDwggslVsBwJwlouM8sjgVun*AFvjf?n51eu|Ak?!KQX_Ry+%Xyeygk!`}CQc1uAy>CC7j{D0F3kfEfc_3cLo;$0SaKm_p5gtII27>?wFC4G1r51^+Pbu4p{hem2Lh~PZRAYQ5|;uX23b`qX9nf<JiQftk~w|F(r<XZ;Q37q(4P_lwkvP7&JD}_|VO=b2b&@Y*h4U*aLi{vAcM9Z=pCH5&8-Yw&Vi>0&zsl<9<@_K;9#zw)`NU9rLg5y9s>)JEWCE`j)r&){j@`c6@^z9|Ai(dDt1Vmx+2u5_&a~Vh<g*v_8>G83PKVc(?<%h3|5AbGH2`uDncjtPYWyfOTPy`Bu;|8WIrojxMb#ZkM)I;E?drHKT@(wx;37-?~Gk(n=<P@nH`azYM^bUst#A~{?(F&PLP{8Tn0UUZK*dJklR{V4>p@9~3d2s<IztKEImsw%w(uzgSz5!}=HH*X)Y|?Z!q1$>uG>~XV{d6&Bm|b-D9Og&XBABBySecjv3t)pv5n~Bjpwj*&nn8cbWkGmFVhn!yj2r+4((s$e)nHa%Tf#jIL2t8>D$ugXSm?%4Zqt^tXB>oei^K#K29@aTa}Z&wK#zT+t~W5)|0TRA2Qvm}6U$`{giqzx@u;`4SX>Ks4u>GNBsecZx5afB*o0${=Bzpe96R<E?3_J_|B0SNOmmfg5m)4OCQwoflGMq%?#_eU>k1eTEnR^e#TLxYucCr{FQr;gSH&^k&ukL3er=(~<3lhy<kCy~oD<J5#Kvs?LH<IQ8=`El=tEb53ZnQBV|4(+Dd;$zk0U*0uG?2WrcYC~CclI>N{R>99qqsf8-U?3l3<H%BfPekJ4`MeUSHW+XBCSK5RE)#d{0hqiQYfPNQ{Jn37H^IH-BQyh?A!~(b2cOT=I4fhziRBoGOQG0Cl4Z5+_*awgi~6tSfaw3`F5+84R3DeW6Vp^;andBeH}<*XMB5`MMBPVVKHBt)PvHoBbwYz=KG=uro)dv*04sYEa@xIN7yX3C`su@f@NvTYfCd3(Q{1(s@v$DGCT2daVJ<&!VP(bPuz{@YATh?61rAkX#YIUv+`&EqwO2qBsduKCnK}q4Y9LE2FNW15uv^5@?A`XHt^i0D-YtkqO@4P&kr-VHLCxXl1`?7A<2w`XSxBk8=-hH9>fG?0tDs8ZzP)MonJ@Ih;(w>-P<zcc?B~QKc<3)hmeo$CtF+SMjF-2nl&oDTsb;7~9r!fJ7B4%?Y(X{m&!AV|gNuKvo<mOL|iEjPOY9T85?DA{5ah<`x?o_E6R?@)pKnC`F6?6wynA1NjCbZXEh!D{RDS-^9zodm(Qudch7jvj|8DWauP^A9dOPlV6*tHnY1$Sr7rdMF^65LF<tfa-Tal`UMpla%qSLLs*bGXbjw?M~ajw+S=eYlfl)QBmTPl(!q&hMvq?VK2OTg|E8@(UMq0!U@kKKJ_^Sl2w4H@wUu+tEgbp-J2gId6I+tIBbSIE$8bJ6nLNMY-PiRvpSok9sw`9S(D^vM0+Xbo9H!niR=B;wc*dqUK`8G308}Flk}&lLhYVU<&rylWz43qhoVlZ@G5;2KZZFsWxi1~7^M*8H17ZM*DCz-qKl?b23qkWFsTQS7h-50A<RD{CZet3=!mc+1y_m1x>dh3r-ptvu7a{Ht9i6lo{97ABv^%F@H~%U5;LRyJ9UYnB+qDXt!OA<5jE;NnKvn8VU&0TQ3__tC4`ih=16aXf&P1+zSeYsskqj$yluu{iik18isXmhj`Aelu3#&+064JXKir0u59%HbSo1v{pBc6;Ng~!d-Wspz1Day_<!w*@8&iE_n$f6n}xjis~RXC*nintkwcM(DZGd>!TT}upJNogvET)%m=e6lXB95I(^`iU=kH98uv6VkWGAWB2(xPnDArNJX(YZ3E3{>LNIUwcv*M6Zj@u#(@Ipa=U-RZ8=nn4W+CxM=^&^a*EWJ$~8_*w3Qx2(4IwQR<>tw&9ub6-sV}gNP~mLt0m~nm#Mx;!UubXI^>g^A88p$8}6s3GHC_6Rw%o!*m0oZS+})fL{FaHFg|Cen1Qi;WjYKi<;i+q?I&dHJ#lx;05IS`k4){pw1$3xI0R9B^W1R09N)OiZjyUnrc5Zi`iZW{53Fn4)mg`gWq7$s)$kicZHmU|ID#<SxRUbIv%yuWL3qa9cVr(4u~@ov6!BS6w}dV5-qXx6zGA#wB!gMM3nBM4UO;j6QWVUT<{rpQR~>>xTqPB^|7wyqJ@u_Hf&_h?Rpa6Id1)_Hn&awikjD#Ss2H{-F0B+6(EEF;}M$|%T}kUBIXDvkkt8@(54HghUV;c1vr3j10^%$(&lvJh3tckeB>QhGxvLUTi^Lfdi(|@_tnTb!e4JbC0ueU6iz_TQcs_FOnluFnDL@0341`6(iU}$?at|QZAWE2aNaBzEx`c8VF|1%AEB04w=I@pxxyWq)cbrZfOH=J5jcH?`MbXNcK0{THlEwLMx>)I*$L*+7l}D0PMQ+c3Ov)7uOLHTFbAo<a8V_FX#UdjbT$u8SO;rwBU}RvJ7^`5BFjuIedO65oeccxKINk00_bDxSF83u1UCdxsQPz(l#ai4!os7200zWHU_K=`l!CWpMzobL?np_WE-yfJd|mXHRcLTG?!t_wH64_`SwG(I!g0Ul?;CvH#D~_o7Otz08V`miO~FKQQj+(cw>t;8o;Xm^uK~InT+4JuBTfXCGl10`LS<LC1Cno4XPlM_z`txLvW1r8U}3k!I)8y-4P3=jjiWWYpDRXGzrH9^kz<qNS?)~~&iARBMQ_Ifat_IMBHo%ORxpctjlU`?|KwU3yfn~&Y=hBO|5i+-3wHU??lHVXd_N2{PHqR?^I7`w0nOnR()M}?0a|I-D^IBGLYK*O&Vh(Zd)NLJ>fikYCjQ$esy4<g?<KL)0wABd7EhIl_p6Hr>g*p9KyM^`q>vX`dD1uDuM5PUM;~bNz_fU)oinE14;BJ3lDb8GN<Oe3<8J@RVo*`vO>8JhVDoyl6>%ZML@B(;eL898et+jx^vV7-Nqns~a_)it@RG3WqRx6LU_magPiEunuN<hn?rD$KgeethxLDsXrcGj~L;||a<`@UrKi&}-IUmB;Ff4yL9bst>b_CZ#IRfZ)9_SY!%UMe#ANKQ_?giBvAU1hegU<`dZRT(#2``WVNPCOQ02`Q72GRdi1{!6_0fiB6x{BI_Ea0r@>8AELRD$*8v&~UOO+^OQieMy51`wqQM5QSKVhg9!k(u9_qyYW>RsLwC14#s{s20KKbENBz0_doG{9<;9?>LW@t-Mhv;=nuhqA9qP`=I0KNJ-ta$R~0s-4Gdv8o#PJYEgOp(ghlQHbm6P3SrayhW7vE*<a9s{ElOuR#%w1oaw~4&?2MBTm$7>{gd7dBvY+Y!^IN=B204D=W_rlkez$=c2?82vPsJ75IE0tzJI5c=z@XsH2yrUGllf)<~3EFahpFBF8TY9n3Ci&Uv-U6J6a_<iNR6Mj$zQaA46SdS}z&sgJ`8nSN8yhpEP7wDoy0A2=+Rp7aAeTZe&||h=(=Av}rOBj*?71zr^<KoJE=c;id+6R?G@wutnOnO<`AS+I9iv_!eetxMQZ&SqoRs0Q7b_e$xR8V~n&l%r7zCJe&EXne{G)m7@9WqM2%!uY|s;Mt$unYO`9tr77p5@{|=<Tbc5O_zZ%Vnl@6}D<7%?84D_!nl4u4x?pC44_1d!_p0M8e%CQ9C0Gnr>|{b$Hz62pnnm4q=zh#qH06TsDAZN`gM!@6BdV~Zww%=N#qLO(Vo4Y&H1wkgTmH*2?ic`&5cO^b1)MCbHZ)a~r{kXeX8mrX#_d&vl@Rt1<Vm2lf;4(=rIt|6CCH-?lhK-j9FkrP$^o>zi}z#xG@jOcrQV(SGl;Raz{*@rpzO<QGJJb0?1+&PuQ6WbGWcL*ehG%@i<9DhjoJ5U3Iy3&e!tMaA7;=TTGM!An|mzmt13Fg@Z`)Hze?ajqPx+BAgfK)WgGfmy9Ut_Qxkb4{74(?0y7pJ3anB^EGe3`UnwrsdF-6A7Xa0Q;>fRvaXo|^5Ro0?_GY~eiIdJX_he5oy%Vw`H!EB|jG2L?$x5B3wM%h>+mz%YU6O2z1$zN_hvZhhP&oAb(8HNM*2kkU+&8fA_~i*&pk8Quf5*z_0swUjgRN`Xy*oYb-}xZKNPQC1s=D}p3C0%Sbrl5a&xVi&rg-WSHcvwy1_B%^(ZUN|$3ZjG%6t;c^abOyY{T+2Y@y#h^<C_PZF0OQ94B%dgLww@k@ay3jg3d`K25T6<)7!}{l%k=$Yv&eB4LB<bVd12W}S)GhoYE&zm;*3?^1W-w^)k22-xvTLNag+6EBi^fUo)dY|EyXVRDGxC5McKqUfD|naU4wme~3ankc=pcBwOu-z7Z<g=zHxd|)O512-rAc|h{AMTmAe0hU-)KoRgA#gIM@=>&sleeQSMzz3V-5SW#<MqjHAk;)|X)=lIRK4L;psN0a^i!+O$Fy-Kg{(Rc)Rsi5WM<pIKmM5GXrs!y6Va^ZcKsm+T$QrWT$o`-S9I8WLFz)jZ)ld;2X>R}-7*mfn>>!YQC+>K}WpvXXl!_({J<rrhyLzi6^{11>(=hpaQj&BL`~$MOLlFGi_7$8}@Dp*UNJ?#-UG?fD_-92bl(9WD+ZMB{K|okUxDp+(ezdmoB_%i=^rqX;AiaZlRu&4P9>LOOYktzGm`{r1L0ji&g<YoRxuaJ9UT`6<q&|=Puhpyq<_TSwR_s`=J!9kPRWaIJva4p>LHg=B#(}>0m@hq$2Es#BD<2T|bR1cZH+DKacfrk^ztU}BY=w$J+sZRBHhN}IRFa4iaY#Dd``w6W(fZ=5i&IBP(001Gr?EfH{pU-)fILHlVXk#ykP*SrqLuI!xV;XD!CZ&Wzpn~0-=L2`xZumx=eIZoieI3yH+aw+yeVwWkBz$lG-Unr57}B{faP5eFyhrJ8X4F>r2TQ(0AJNA#ZcGz(<RJ?cUOYiu~$mqvV%9HdRufiF&Z4)N*(2mn-;2<D_FrZ(j@7Pz0!E#E$Yk}kp{@rnJh901;wO2Ehuc2oMg#-U6T>r)V`&hiCSH!6!<+?W39pQihqrlHvPOBDYWs~^P{kYI>ToG7NnOly`&%6b6rSh=%E5%iwlPJe;-E`07hAB4?6@Bfl@qNO5Q|{B7oLSc3jA(p#g{JU2e8RW0~@)_MB@j3j{BLMSm+v6r{-~hjMK8qcPgNmYBTGt*jFmPpS^wmbTySY%+@Fd&ifr2Bs#O(|!SNY~k~b8ZCOME2(WF2=GV4R+ehN97s1X5pWsP(H!Cw0ZWcGN7K9j@Ie!#rpRb|rbIaR@e(P)c$fGF(&Ub7`MjRQW9O;4&ts#wvy+Mp)wBGx$FIBuxw2P!V_`->4zCR7J1C@BOOB!0+6z$SfyjveT{7KkZ`q}aI(@?@JZ!O|oCEp(5SiS$kV{ro(~TCMbgsC!xb_GX=beiFHov5-%H@J;#Dem_8UYefNm{!%@unL$x3d#MR|weX!b)@H8f7N~f%JzO;BmsoKDRW<w8Y5Y3;{(x66$4WhAi_MuN>Um%fu(DLxF5QT8m3`0vDpR7v3a&b+CaNWZ$N+=;I;^q(Mj@!k&uW{$Mk_m=VwW^)~I)EFWO+s3zFZI+>Yy6?=$T9kG(+0r8|AX<Fc50RkGnS;bMu7)wFUn4Q3gG%fRFu6Lq-PAFPSqfJ5Yd7Whp0oQq`UI+3B1W)!mq@P$c_;C3Bx$984Cm(brTvW(UB9(V#IE{ARJGpAH`y%7$&@V{VF^HEiXh7)H7=>~W*Cf1BByq)*@Q+8j^k&h0{WIs&wj5VMRFU*ESpFmL=e9uE|514X&}g9_$)gKk%*C9T-xUEuX#t9W3B$`uq+_r290g9i77HCzsU3IXL=sPr%|TE|p}5n%6KS^~A_1o28!f9>2KlcjB;Ke2v}y9yA39s(FqE=E1=H*_YlquQ60aV&eB}XSSmi^(`9g6Mu+n01fn9EbQw%mW^niez%GRnYKzd$A;L|#tzv=Br^obQGfM(1@uB5}YN<(Ovpt1<OcrPA%dS=AJIaJrBTN}2VA;>>%-bwo_MWtKy2bo2PJ*%vvg8{52vw_lEU~=zOLyn^Cd=_>VP-mhlSxUYN6LkAmyymT#4!rxi#~eP)0j>Cuu?8vk>^Oc>7for)0NcEfkArZGDL;+4Rq`QA&ZJP@xM+UVgU_n-8H)5_=l(>i?wzBk?%4VuwHKi(>KaaUHW^bZuaJ1lOK0>-v%onbjl#(3ixS$r1gdMDS|B#!HLiQA2F}FeG7`WAVet^_xA(IZw#}m6C`9PAoLUSr4K59*g)CUah5W>12S>Xufsm2>cnsb_2}k~0@_dv%i|Ql_a@m1=*a*UjF4pTT`kjPgKg*x3Wen-h`qyq2|7zB$^c&J<XdbSzLG{@x$+1D#$jrg#&5<JxadD&ffgbhgdBWA8b`Num+i=`TED?Y#eOb$_re>5SrhPD;hMQ_aNK;vsiW6?|JmNeGBnHU>29Uvcdp;%NFl1A>>SSog!n8^MeSzrR%MkY?3y6DD)ZCy)=b{wcVdL~8KlBgOchgU;jveAVunM1BFXcv1u`&{b+IdC}DisQGyI&r+8E@|ySN7FTCV*ausK*AMuui}h0<;q^I26Dsf(VYqbjO2;z&umz*-}7yPsv**=Oc%uXYK0y1I|S(Wh#)$1+u`36pf;8hJHlo8T8EClUn_eO_rfiE`FF+A5Et!T!7)klFoA%^!<qes>MD3tQ*+vhSs%qwk%M3a<(>*B=QN`*{y9UvDlJrl0{PRsXjDz#aR<kq5wmA{*0M8O?OY4tbF6#<1KnLAi-;FtV)M}pCQ@&>w-<z#ZvcA2x;@UObtRmjP1?WrQmvmDQ#?Rj~WFd0jvNC`40Dej|-<ZrUfx-sH20Yf`r`-WBr<Gk=EEIarKZ1!wjcQB&*|*x^yHr(LDd4Z;EH+QD+j1*&{9vAEGNx*L$q*QxeazhY_9mDm(7Ke!*bj4i9(3fcS?j$qK_O*c$eH{=y@7zE?`}DzEz0AcJKLj66tU3vDFavff^9o_$U@-^Ja1!o|AC<z^NWXrFHX9KWPD$T3<I9hNuIm*kUUu<77HRb5fm`E3va$71X%@l59P-opONSTlvU6{bxvj-zfx9*@IDgoney;Bqg+D}7__2&kdu^Mb~>3m9Ha4IK7nmUNtr@(hgAxJXl;^P&mw+jeZ2jHAIFD@Yjx+DV^B(y7YsS-YVz->-17@<v$wPXTQNhF!9sYD8G>;95}kuM7xLgbSlp5^ftA3W+8|Xv^=bwQ-st?O6@~D!+n8iSAGHM`-IvRNPHrx(&T#S`EC>V}r3})ii{5ZA)pj;9|MRAd@nQt+(oIGt_ySozYj&s1_&*EI2+^UBeV#QSChH@`Ugu#ueXDjzvwmt|Fz+JBsVS&B)jR_pS$+Gp8>9K+J31RRK?f$Z7ZkPb0qCUf9J%7is31m8APFRUE>x;E3*|TXm9DHzTZ3CyjMcLVPB4r2B8wGzW2<I>QOg%g*ydw4vwBjQuMp9M`226=n=)`{DPa-0V6A!Atw5N?or6LJ?}=ZZKmdld>QCOE7B6Bu<ir!I)@_ENWu$z2N}h(Cwx9Mn2t!A{CUc2wQW8|2$X+_uF{kR}WXp+}OJMni~8`J%dJdSSIA?S?c1qb`6zXNWYOvKiXalZ1Pl8ZU0T^A%i{d=83zeN?$jEWIdeDwrXVt57RC|Uh=T`9S`95>|2JiS%v?6fp)6*4_enV#3-=51}>eht6{f0VxT~^sO_fS2Jq6zy5u_BobP1^{Vex_w;AYK48BP+KOS94;a1xBCgo*m4krNxonXT>W<1Z)V@%92O~)OsJy5~CvQ;omnd60l;pDQBo`4DqL~(e}CAtBSU<xR<Hl@rSHzVFGvf2HwA6wU2nGwJSu62=$YBN*JG0Yjctb`u~>oeB{$5b~PGo|YwAW~#m{iGL0(2c=`1GeaRW|I@qW)g~>Yhw%F*-VENyTQ^k(pPUNK`ZD5M!7PXf_ZjlCO1L(gReZK9CgCxWRk{Cjj08U8Q*KNh}S&F{;OVjW(9<&+c@`jCPuvS;wS@4p-5wQ8wN;0sat}Aj$gt{0*+9jm8bZ~=p~xc6FCC0b47D4M~#VIg)_JF!1S^2bSoOrJRclh$uZi*QO0lV7)v;#7hXpB^C|ie_*~hE9`~s3!x`s^;Q7i}8ZH;}9{=k*oJj<&1}OnOH*zCos9a$X-LIEP$23nRSqgRs|1x_?g<sJWyp}yQLC)8Gr%6iG+JyEjN9QNt$af<v(ja_p+B0nI;FLz%>pR|R`MS-*{NK@MiQcc(8_2cYC0nS9Z03Y@-e%vE%0zRHhuy<-Rh^G1J?Tl+LLIUY$zdt%FK04cLloR#U07l?6r56V8nPFfmkEn+0++q|OK(8~F;DEZ40qV4C3}1Ro}l4AXfO}R+fvc@M&~&-L7%2oertI3xI4jPy7NwhW}3A5Wq)iYu0J*7tYAf11Yd1TPrhTrlwQ=skS1S8M*<DBNX3+AuhpL+mJ})UdzGUOY&If*8C}#dogffTR!M|y(`|l?`epiHvBRLXNQYx^>x7+v0-yg?YoU-e`A;Dm!KKb*mksjYK@eO$twdx!R0m>o8Udf6YYR^$@XWv8&NP6hBB~%uV;EtUPx(@>nZbq=XLyQqI-~WzRh4Pccfem6_JOS$Jte+}jga>&W6{4n%^t3d65K_9OhcAfE&+h?8+r*&d5ZSI%*`r&08(PUQ)Rs01docZ`!ftmN#f`wUZn4(6!b_M?QB0m$)CP(CrJKqWj`jd0}Zrg;d3R1B~<3hAG7w2hUlB=eQ@+@$rsmN^a2N;q7g=hetYL424U9+K?Q%_;XPNI`H>7S^HqpBM*>DXrdU}h<j=3L7*t30Pz$$z&yV7r0Vr}Y)}-Ck_1Z+^vej+LVr>#YhR&=Ic7_X06rD*AJDh60qN;t5=G@EF#(d~1wL*bJ_AOCJR!AGD6&h^XM-+Zq=|%|)#tKF<!<i*VmjA3Rf!res1QG+i06r+PBAPntJGIR3=Xx$BqA8ord(rCo5DnTLwA?$KPaVsfY_#%USLC+ACb!1|7;Lin<7hf8$q3P0tK3Qb57pIe`eK68(QJKU0{CaVlMo?&VG|A`F@kHLcF0&!H}khah9Xg^)C<&daxcN7R#X|jB^U!eI3&U*xvX$%V+cM7?rx>le-E<qe<+&O&R*+go3l$R%SEJWL$3~YoWCpV(2!fxQrCPbc<!qbhdw;b#;3Ii<M!eWPl;OYWLON_#I_02N&GXNsuBw`(lK9R;bseNJ(YAocO1#Y*S-8In~Ha7+lUChN;FncTn`Ia-_kik!I`hyGIZ-hp@u?nMrOG|Jcmd-$8eD)<hV(ecKa9E2!Xm+pGUJ`6MFd?bzPvvgljPsEm$yh*sH+&AN5{yMoAvq&HPL%6rj&qXo*Qa`?ddRS3Vtk{=l#t25e{q0p0%CdnzGNJ1B|i6r$zMYVcvDY}*<I`wfPRRW<wzK~U>dgIPMy=2H<HK2c8JokPuwmcBfgfeOCYiz`h6of&0FCg(DB2!#T|bG9Z@ht994nd`89^c5pHw`Z^=eA{q24-DTHX}m`Txan&sSWw4M;y%v0{W4mIhPr4WHL_vf$tN^8$X?z?Y;W#yfNtwE^psMeseEU2nl2k#WR6uvdunqb8!5Lj5lvsJAb@{oiyT322&g>8)qvNGW~xAg(|RWGZML<v$wII$9tX&awKSg;&H6=|vEVllnRoIcy2M13i5S9Z4IoucK$6vhH-C9~-HJ{COy8K4dH7z#2tUD$K?+k3{>TTM=<GEuysC8O{lIXT=HSSOE0*iyp#0+~sC5eSLUig>^#z{aS}ewfvkQp3L58Y021c+3K~cwqy4S<0`N4;d=35fVQ4yk4mpM#UqEi%o>g}iTS9=JT55SC<B9jrBOIrW|KDMEp+UlV2Dh1XLJC}MFu+%AE8G#xaCtQwI>hS;R;(7BZ>`uLm!&fT`ilNczq@(Ow2&1ls#UFfOxU!eZc;k#cXk>8*t5<ZQz*6ssirS879KbUHpPBOt9wZmAuC&|BkmU${SCF1tz^xJts^HWq&go>NLYRjgaerckemUlR_af|oC_jL`IFHE88B1*L;%gZc()ur5SI)}aF5_gKd@~i$kOLVC4A0TgD<?ntEsE+EEi!Z#rrZ__-E*`KcTm_mVHh(=1HwDE8Hz1sQ|YPgKAT?*9@8g5HjfASjsB3l254w=D=*~1ufyS<zrcFzvnxoAK5$6~A4WD3*2~_PW_gxi^|k?jVc=~<Q;OT#L0x_|TB`zJvuhwbi2o7t8`>s%CeQM`B=(RH1i6wIVF#^o;)B%8rC9g+cTq@%c@I5h(6spmG?K=L%=);=hlAlNsWgoZcYa(A%z}It2IJ==P(AEOa5#{jk?$Nqp_~YJ2wXvvxwYy)z38X+p~}Km38u@>fzxk<ul~o4+M0xG+Hojjid3=HlQ>y072^Wa`0P?~768NbqPvo}u=%(Wr`le!;EUGb5s;sROpMJp;h$d~nzYAAh8WUMa79bR_LP40umF*~=Nx47FNzAyKZDHHY7F!EQ}S8xLMvi2hBL0Imqh?K!jT~m?L)p;LXNkF(L(!yasDGB(D^dORD=&h`9vubfVziUJw3?p$Bk%bK5+lD^Hxzx8>4v_h01a;8Mdn_u=qsTke}O6I2g%NAI0Ec-n;k{n)Fwj&Um<q3nBhu--di6e@6wXbEW?!Da*0m5fD=&wY*!+2`oyVkMrgY`8u^R8{5U6C&h&Wr|a==NK0S3^o{Z+ydNqrJOCf98~)Yt9Ox!TY5C*0z<dLk(8s&PF(B@n#(VIt99D7rw1<V$;5Af1M-YbY16N!&D2Fx<tIsRs7B&a0LW)t8h0iL;^*vY&`R<h$`3S+w3STMG0*f~dN0m?%9jP2y)cE1#M?c{AkB(eF+5~S-Fz>yhLS9CGvs_b{$rz`C2y`&2$}nGs71FGrQkC!I7NY)NQA&zHMg?U|C}w}_h%5!6D*P--!z%!L<rN5}8)4K*y(Dz;em%J@SbDdz9%+(}mFJRTBzj@(+=yQZIgdhe8hw&eGPurh{38Bj$)4@c!Vm+gEMNbmCJiUrfrWTkp#}3Y&X*H9$LAT&lak=wj<8em#{D_~dmgyNXh_V^aGTyOu+Rs2iJehBgs=m<l_uPh=oeFkOTT^eHxTI-c|1FUG$*-dfVN`lTqxsO&y%{fHhH5q0*<!lZvarEfd?~1T>1(Q13qu9@*<NK{YF?e;J`>%f{L}pIOCw6z$rq1{^hVr6WQEY0i?7;ItY@qpEFL!RR73X>Qm?g#dnTfXMZ1i4rxpf?P(5?N+_1#94by!?Sx@rT2Ll;+^aPHaT>X%G(??RQ{RyEblzqs@%`N1T{7j(ZlH<UX7DUFe|iRf7bJbvRL*JBvU-}dGI@jzlO*rV$yYGY1z`fb&JwiZQH-cPV!>5ZGlIDPilY|c<eoHiK#`*;J~*qfszrw%r2io7bs3Aq%m^Ltm60m?E~hg@l>bHSlf{o!<RZJ)ZJV9=6hohq%&c|(9rW6Gg~64|_sBNNW?;`hON1xlJIHZ}1Li<Wh*m8#w#~s%ZQ4N&f0!&RGWP5s_By?XfdWI6EJqP2X6wc()OHIJ#Z1_s8tWWHB>0tUJsBA>$U74*!A;>c5SEM$&pZhf7v%tel?^n8AyVTY*(8TmNpC`x%Ewg%Owz$UZHObeJuUXdG6-@ZS{N+35tvwaZ2mfLoHZy3J#IK>Y2Tp!^Mx_E$XXVX$z)xKIcEsp>q1(8$u30bb&xUeB`yH0ID*f0Aue<Qr#!$j*rpQXgc}21i0+h1Wu87Dk<Sac%LNhfCqlZ4Czu;WaD>^I)NJ&UoKI4V|4^=ogZbx!m@6Ahl8vA^5op~f{(QxD8xCuZU6S1e79F&sq=wWR$Aw%E&4FO8whXb==MVxxxjM1)fYPy;P$8=W_p$jF-Hjqs4B@4tp}oFekr)yq|4^umB8If(g(x1RVjyA&ubLILLSo!#X_HX>NWzwA0$Dl2hS&?3mmH53Y=|av^n=6&OZQs;zeVE!9?i_dCh|8;t{nke#|%-^Cxvv5TI{3{!uoj^q8Rt0Ao9bp`bl3@S><SPhWLQPlUysm$IW$d)AYLh{Ez5L%gpABj^|!lea;7hjQ%Z-Mmnm8!^y<c{TXvy1AUE0=|xt0@K#_a!LlPU1>E|c!Iu1+%ug12ya^j6m^vS*<zw-x-yz>=N+A9GidGd`Pqkzvx|&@f2%AB)h&=9**c=*yR84g!^6DmeB}v$FwB3NgqUpXJ3im4GTok@!1V@a@jJi@-+~zUIAw+2{<W{fio@S^w{0ft!kQvRG{P30#@mw*Xbhc#+9ivZPKfqj)eri?wL9rn|yP3h})_%uU0KGNAF6T^B9cR!=<tJJ-z~<}GNj89TSSHI}d<GSjNh74SBoVZoj$J9K!L~o*9D^E>L!NKA;%a_}<TN0s%X{B~+Ly~OcxHm;Ko`U@4GsKt(Q8|#tTYc>Pdn8dengIb#(-y&hDU*Erh^k5CfJi%g})HhGvx>4=?)bKxhAVJ)S+<aLHGZP*pf4TZINQ_y|=bx3R7MM?hG}}A}QVWtlpDMB!g)E96bh=ak{y!CdxEKY4}?3US0FU?!`I<X3aL04b-0JuL=_{v>3L9;ImRK($VxvGC6|t67Zk<pi;jQ>bfX}UF810FZ1Za6fID6ufF2)3{=Q38yp*3kA14Pok1goK3cwqdGvFnK|I|1?)~Zihqh&R8Va6^PfC$(Lr^1A*7b+UB;qDA>JA|0@G*w;*P513Hr8rH-a&@zaYxcIPp^+F$hhqYYGbqKn;Xn};a?B2`1uGlD^Kv)265awQp2-x7c^QJV|C*Q->VDvnJ&C)v!x36teAVnE>6(HGc3-BXt~~MndaH7Cc%Fxmv%ZuqU+g0i`5ejhB|N}T63}LN>4P{z0Bzn6=WPjs(}lbmgLBmyo)uDaob*18aYJK+LXpnR9tdi`Is=gllbN-LR_+PE>~LMAd$O1DbVK_D#|lsxnf!Z`9m(~2#bf-$^;eR!$^Qg8FqpmunNrEM3@^RG`tOvXbyiPCFhJTp8deGMM+HCC7U_=c<NPZ>8wVNqYiX2liVsVw>fzVNzrO-@fp%lz~y@I0Zw7l<eQ|gtq<=mAt;x}sTaabe?w9s^pxS_4l495Tfj#lMEJ}oC%6cua8gtJ#PAb<y}i!8<2J_StHC89(eB{aN4aFc!js>q++8iGKk-<d{L1Kl6Op{h@6gSD2OpxX`CgTTo_3#g{S$|>iPn4Q)ix1Z`7*44W2mc0dcu!69baB6=k%ow59_(2gO>jQo=WIN8<3%7>o-kLR*=VZ-)v8u(=t=JcIgR`V7GyzZEQ?vWWv!DrRoAf=n29?;N)2?Qjhj@HjJnol+B`geew{qnYwmI)DHuX^WpWJP%og<nm7euuN#iBv@JO!(>EO7*x`reQ}>bkss$w3#-XQcXuIM%)Uo4M=+v@@nKfVw%>^X8nj!+$oCC4SnNkqk(bljn|2n!tg+g4X@PFomXp2`>Gt@Y3@Z;$QcYbJZW9_K0v4}>`J$$JY7u!D_N&l_xrwk+)thh8$HgThB?}PowD5b*kv=xW%8NO3_tcz)0nI9ypEPsP9*Q@|-J{3mHk)_4a=P=AAmRG#rh-^L6n(%ZR)unkiQi*Rmd~HXc(H#pc!?;=p;K}*TKCcAadbQZzF{Kf@5zB$}&=I`?1UX6D1#P>XiuJ+UV){c^{I+I^d;5f2ng2|8q}EAKvL?U(lwf2HN|u9LzCM8TUCFa_+((*7eP*kFkS7ENKjMu4Xx?kD9HdfMV-)?4l)>#fbJ8HtVig37A`)wkK8fvaDYr%G*H7FJO9<_~EDPZe6aLo#bc55ry=T}jgk;w4JTYDW=w;a_n&6|LppQ(Xnc~mnL{7@(N=7_|LA-raq+&paHwYv!n0ny`-Sdkub_X=ST-4Nznly?trlz@AlS)!#A;m5bary+fjJ+jOwFn%WBf>NaA{TIroiO|tGY-kY>I!Jcg)XIuV1~x*B|(%{%pW+{o^<1g>EGdW7#Gl-Cxr&u7OGt+w^lA-m0OMnB{cAGU40?9fX=%IZi(<_$Ms$rb5X7MA#Rl`zGY1v<(TbxIgKk@Ut7ze9SVW>ze=c>7J*Rg^oI_E7NNQK34`JPlgeoCaYDV|3hd%T#vUwCofRKVb*YLei0?*GitNrGPIf&fEQ(|_8;AYBv7u8oM@L}DLp1nbkrelk_8w@r%p-e(++vN?vWCWh7$jIK3R|SOW*!}{Mn+;D4=Tg{n066b@B|KR(6SO83S}`zs%s(IPxtIuJ7oYB$lFsI0kd&8UT$rC0Ok55k8&J}ec~i}B{)r<1kvG4mye(%N)TqF-L#bi&s+VHy8rfVLAiLEF3kn4PH0Ds&XM>t^RVM_YG&HexptALP)Z)P!gX0(;$}mjB=nvkhPSLmI8&mdzVv}rXOeV~ew<_M=EIfXFb~-7B(7n}mJ&mTsje5ub>84mfAo4uUeMp)U?@AqRNo_h0^pa+NSzX`h6n^VIcWWSPO#?z)J>W!VElzYZHsB1-$9oXHauta6VjL~vbZQ?v+>e=g&9K0bXxK@1p(!OgHk<z^Y-bh3q4lN^(vwEM~{jSm&r}k!FmYeooa)H#&;LNA^Jp-x>3Cxv>)*aMa744n4AC4J;MFqISemfVN<^mmspP}A_GG{k_vps-&Z13O(R<%A?|9<A&VsdPWVR<e149-PL_J%d6|TCYphAZIla13J+Rz#y;s?4+VS@)6ZFC=kUhKfvllpa+=ADopvhyW_W!3QL$OTj$g3FaXoeB60^(0q4@Wasag1DTW5wTnYyXa?4a7Xz5otqCANo)T%PPVMaN6`O>*19njZ0zppl?c^kim^Xy-)`o$6;Im{r_^riWYTxsiIVam7h;n4KYXL?Eye9ptzKAp<TgdBpdHQ9s-2RbYZ~-eL2KNGW3|O-Bu}#UnD^%!e|&_@s%DKi+c8f6fQVKpo0BYWzbAa_k<J(n74>ddK_;~!9srm&)7GV0$jD?X@$=3=370(sLZ}|?w|HMOwJ^T$Y%7Gj|RF0h-|2)FW&_?jusw<%<#NS(qBG+GZ`5*b>cV}zY^3X85~xpbLU<e5FE+`m(gZf9p=$$a7@00WVYI2qenCw;HbbRp2ElY>2J0Yk*+!?n@W`z&FuVkXEhOrq&=>fy=_$gUL=rW&=}ZruZ{3gflBKnyIwKo8p(n0lDyDi6pt_+G%Cbzsn-St^17y=G1YRs=fwBxR<m!ec{&|*W$vFCLE>`<UZ}@6P>F#e&a2lUf-S2X?ZH^l8Ir8MUxrG+^A&ioTNEsJ!)9-Cl5y9zMY6+1O-mU=fQ))vm7SxdGa5xv^gCV<mYXdM1=67pT<4|8B(&%3n8I*-;CHqEpv>GGTHHAIhA9)rTX7Q_s$dG+!Qu^rovKNfAr73^5JsHK%!w6~fzOoD*w3U0U>zP>%=_3ixl0o=tXIXlaV-gt!K*<wWPyRJwUb|Q88l1=+AszMsH%%N$^lro9#&Zz39$2&usI<?8hMdgNrMT{+0Y<hSJ>0^94J?w{$63va=EBu>2Wg8uS1?23{%7mu`1$tTa|!&O}?Vjr1dJVt7*LPv@>n9Z>A+DIj1%j_V7k9VYxj!b+VW!20Sp=014k{U?(RuR2_X^fsn;1noU=Hkg*b3tg&&Kuzvy_>=n<Oiz#~vBDT&PdpdpJp&7aHbwLhAG_>H&XM{N!{Ix8+?QlKQdi(8%>c@sAwwfIdno*7mS&rKo*Q&3y=ke`XIP^^+(m|rszs0fqC9KYdy?jGz8GM%607=?p8n3~6p!lB7oBrIoD#L2ZO?)Clt6gHgSVi(kW2&g#F}fjt7+em9&}}*hn<C1on}nI;rnSq9=BUAGGcP4=Wd%-`r7&Gm%+R({!mkYusG|u>?k^?`<}-2GOC2iOS{^AABuN8#zFRb2x+8`J?mTld>=`S}s}yA`KQ`>W#D8iqfkWasXJYG2KIcpX<I(=MNL)6)Z8RKcm%J}DlQR7CeZVFf*$C{f?)vCoy+1l>h*D#f;Y1e|rBDP>O3EE`wUF2;%+#1lpQs$}_SzsUSV^d`MCbDk{9S%P6S<z1(-pQ%xfjF?@r^Egiq(m1uxa5!Q>Z-|T#A8Vjqy>dOH0FHYMm$00n=Y|TUN@#!d_IUIixj7lR7@jFdjIKqJY+_@BY$u0cd?dvo?R`9r&Y9PCwzLjvMNxah@gU=~4n2b|4kh7%kgd2i~5q4dOsi58_Z~8;Tu>>4j_rnyn_dKtJWPV9cP|^^<JGxRiv41~%JqqGabCE(6HvNYMW#&#Hmvjr*_9+>8Ads8TN->Q2WjO&wlD+ejLt?Mj$#S^54*ULa3U@F_XjlM9uwzycE=3s^$SG6w383rG%~NGicc;(YaisJAD@iQ(1_)L>sCOYBf)DsV?6r?`K#nBvbf5vx5}X&CHm^ziu-mq{S_j7-Ou7!7~li4-22Z@P<c`DHqk(mCP?bI(NS3>3)wl(^)0^k%3*pG@#U@qomqeaI8dX}jOE-Y#i!tZO$A+!sY``RXpQ+Ko{oMdoT6E22Av%$k~K$hV3+L@oIIVN2B6rfHjpBYekdjeKlrX_KqXNda{~i+i`CS-Btph)2>2Y)TdjfXF6V&l+7aT5|-CwV;dBf+%mZ%e*%NJQmh%L43;WT`wR1daR%w2Iky6tY)W#VCE2FsA}jR`jU#FpOVImvGHeC>q=qkqd5{l8(CjfbbQ4_4+|4Nia#{Of3Nt8)hI6ZzI6p%o5i76FA3%c$D<<eU~y<#;?=g-HnR!s1DU9P#&~K2Mn_Uuuac2u0Cyr-9q9~s_<b1-!_dVL$f)tOH~iNNo4}V_sxLNMYxD@Utc>P$n>E66&orl*&PYTmA5Ol7Yyo(MIebvI%a!IfBxb^=jE3(rJdHG<t1AW%7$kO6O9AhVLPlWX<QWb>B$vvwu@K;{g06c|jK)Hjw7fr3)oDMFb<bPF@lk~~G~%GZDdKkE@ro9KPw-YO5j<n>CGm`e18yZJkWTWba2S@ZBe%Q&cjDm$l@hz5>`j~1LSI{=GTzP8jvFulHtT7Qip()=Y9oF7&s}(HdbwL_9&m)x#sOm+#nH{_ZpJ&>fu7~sm5;*itxwnrQ~G9@MDmyiye<uo3<+(Efhx4tOzDB~Z&+=TtmNdUz`VDYXPJ@N|1nP9jUQ35m&vFkPjZ6VuMH@2^PITvEUa@vjBj>ReVl_EA(R86(?N!sB3~+?StZFGB}9DS_drLJw6L!sd0aB;S353x>>?886XO_NHU-!2RTU^DF%cnzT#}ZfgIIh0I`^gCEW+rhKJ~mPqp@OpqrA7qTzLE4ISfZjCD-GoU9)Hf0?5Gh$h&Finr9Qg7L76}z0|V`^w=sy_1kr5M^C1A3cDE*iZo+U#DH@*hji^VDWS!3{tj(@LyS<1;=mcD7clT-<-@(J3QxJ(xzEiV5a8<pYn0Z72LT>Ncj=o>$p6)g`xCZ@_-YdAZp)wWo7iv_F8OS<$X!{jqO)Dq&1B6FrKZP`L3~N<_YP?a>w90Qa_6-q5xF(Q0_uRch{wqB)x{)iZ-PUTc*K3NVq~=Ke%PZeRj?Qje!TU?1TSHF2eYV6U%1|^9V?wg8Pr^Ye3YRUP=Y=c50{tY4R*e-A$JC`@aSVMCjE9Qn!c!3bny(awPXq7eDTs9nBA;XG`JHoLCB1Ei?RwEP7{)R!3Y=fnl~9pOHZRg>9|rRnOL_eq(3~sJEoCK3$S9`z<}GuZV>Lzg4vjYr{ER|AA4{bmX|-pyA3+`BBJ&v%ewh61!pP6fK%9v0fbV5EVk?HisbeOw}WvGT=<Q<+#Vth7wcV-<Ygu=`pSQTT|UYg0O_e`G|?wC)%H!agc(Q>2g$2>s1U?sxS!}(vTUxoy2|oWp_3P<k&-rwu>F&FN)fc#MvhddhP2@AUqsIYVEG6xJB3kJ$!<=+6Q5_SyQCy?5BIyw2_77j77aeE^n-j0EQqhzTm3J-b@dNXe%1B_$T3_;LIMF08DQY#3F`XfUe5>R(G(r8T_<e!r<j3HN_#Oz4uIB<^QbAq=CjHIyzZ+i+hp@np^n+H=_`M><a*war%FK@Cl;X`oB(QbG0=&zhk>0*JR2gXI40@gKA;;5A;LonXskheJWou-#)jAaFtlW<EC`QB&=p1SK^{p^ppB<J8S%yVGUs{DFV?JmMv-<qlUkj`cq6om?kULM1=S~9BX0EQ_8MGhx|0?dG+L6n3XaU><+0hBF7+m^m;oTWe61RnZ;Y>EvqG1b0FycfS%%zQ+P4xE8?FPW7>FRT7LH$*Yw_u-pAZx9bUJDOEE?7<A6Ki05bR6^QRh1ePmQmL0YvAT3N*P=ftBjCV{DW1e$T8_MjP`DDU-@Y^|ok&UC%1+(vR>aIJpYx(L%|ziyYk+l22KA908ES^ecB-)ZSLIt|bJey54rG?R^O)OoKrfdX;?>LqaF;U`?BKa#y0cuLK%6bmxU0OlmlLZQ!aUrz_u9@CHQ92FqvuZxnN}3AvDhiI40rFl6o~w4pKNfRD&(XPYS3*O>H^`o^pYAk^pO+r?xKjZSsOEX&4~3bs<nDGC5S8BN1#TnMSqC|$27B%^_2n(p^k@uQd8ekhs0QbKBWK)DF1b6dpXK(e;lCEnz@qB*#(XhB3e0jk8R{c5zNv>BYm?9r2RCyDOpAzr;%Lsr)==WrB?w21(B0aDNsP6YwzinuSE7{>g5CgfT;y|C)IU4YSva@Ha`Jp;vL@Mf$W1Kf;fm;*uAxB{6O3=$#*Ftj=9i`TjAy%s70OSkbc7DNFL@Sjz=dHqeUy`eykr(s<K2YR`Y)#r@$a{aVVPA;5>?k;jlc<PVl^WxLZF@}-ApNJs{!>;5#eA>9vT7u2l{pV{dV#rBAt_Xs5Uc<y9DpupoK@Oh4;GFev<#Q;b$YO=ID(|5uBEZQ&T;it`2WraDD0a_}o?unn{rE;d0(Wg}3uYO(`m@$+QT9dcRJcV@c+4~qYZIgKW-p9P$b}e{6Tz9s7EcZS0yYt#-xdA`crSKV(A(#t;W#-@VeV-je4f|)WNwp*gI!I4u!KNY#yz-HKJo?0;wLM#t2N2*f(3r>SGQgx)YI9R@khN|${KgJ+xLu*BOSnfE~oh*S?i4DjQA5^oVr*Z15mdfFIjCnBf`XX1hvjO;0(j+Md_*MA-4c9x{Mcbt*BEBil+#zFTsO{-7R&)7m!S&9N0tjO~D^G5_vhn$IMmlHwHX@EffmNZu^~4p<DI95lb<%He|OeQgvxka{zfW8IbEn!!BSMpnZxn@Z;ghCI2uc$AlR--y@R}H}OJbde+Wa51s)geB{^^NyNlj0LRU+=3(|xl(U;IN`ZC%q8qf_0bG(cP@H&{T@iX9r-p)y06JSa)`#pzQp5k8awG{_$F^}r^})9>wMK1G64IV1n{A)XZ<RKPhv2HySc$8K!@`=8QJF1^`WZGBJ+M~h3&&9QS*gE=AJ<5BAMmi>k(z)ZjbtX<*Br;gYw-e2?WGK;IBA&%5AN!aK_Z5cp#_U`T8btZ-qZ@nb(MurJERGr&mn&WFwL{)oX18ZJZAWVnhPD&7>o%j+%sL|8nqPpV7=PKM5LAs$=R0;%6&;PmC2*u$XbDfoNklw66=%34bzv3)v@Lzp&v6h=j)Fth8}z&JY*_}T89^|r}zyIxykAO2T0s3hRhrW;qn%z$oM*}$?d8xBdzJfX9L}SHV7919(;&UE#amyHW1<3UCg#jU*{(o#H}d;3z@&)C)cLb2ugE>!10o8uG#K|<1l}>fKbq+Ki~YLqHajAr^RX@jM1(y4Rq*xPAnXx;T8CAvtL{oo~O*UC9;IlN1$^KIH~T;Gz;G(y4q1T!kieAIAlooJEqMbrWP73c<G#MSwQnaL<-?1C~Cb*7e@YMdcQuR(408)KP6O%f(Xd-X}one!kl-)h6&YWJ_FAP6m(}X!o+GydR5dhBwG%^oCxq^bqh^QDHM*`soQ%_4pKmbk=jw1KH&A7S98yabo#<MRN25+(RpA<n`ne=@;U2xIK;?2eQ6g>i@%!Y*<gsl%};LI^xzFbQlfUN((C$?wbC~FZ1&l$w3Q3k@ZhZ=G_d{CW?I1T?-Z2_QQw&btfN!A2ym@5gd0Zv-d#5fclWYed1NY}WTWcm0HK=O9FeJ?_f{Tcw<UI5^f;l%GZN}n@-#ZJS~>G7NZ!edDI-UP{!+F<;Th8kurnlP(s1M;c*$WwJm+oM4BOd37g1sC8<0i?hra!vYzDhiDkwC0Yp{j>0E7ez!@ON>lK4L!1wGuAk?lDC!$%2<IAE%rbZN>nZkcfWpcl!SrroU2Hb*;4p#<kAD{vrjG84WnSjn%gT=S!zzvOsUH(OuPD2*Qqr|Di&17bb@TZbam$*I}_sdx)%094<~NS+L$rVV<<?CZHi<{{<=Up7+3Qd<{pLwIZVmbVpL*+MXnW+hL>fd(4<H|iQ^UMoxW%u6Nc*;;Oq&PAA385N>C-uBSP0k8(5Xa$>y94j;n5xb7QX()0$dim=Iep>TenSe4RzLS5q`SH0g+R*j7D$eWhFw7wm6F9;G7nT<|he(%fR~M5{Bq!$2k+0rVPfITaOHFYy!Oq6Cc{;`IRxj(t#G+j6hozh^JwHU8)|m?7A;E}V(3AG>6KF5_RE~~7X^N@CkM$R_d@X|Ey`J=Z38-AvYN6C&Gj8WC`kFL~MUT^1GakqMbc75SJhi|(qyq&NAJq{5k?oo%?gESz1FF;nCP45m3{e}b5{H`<8*g2!AAV+B3}&hpbu|TE!6&Lu>e!eYe1PB$=P=RC&=xgd?(W{SQ&Qzlge1Qo42#2qMTJ2EO9D{>7T!SSopVmuxS%LtZL?u;;ec@fW&q3rjigeU70nv}e6CP{$h~(e41zEX3~*t=BB4xHHx^T4LMe5J%qEGuhHO&6G>h2@gMrvZx2a4dvtTZOnz@c-q==<1mtHe6s!6K9xkLH0Gn&bx9tjH-6!X*MyZ0J|(VHLp;|9OA7%?oYb7LvnYtOmvuDn0?Sc%-u^}9)njXz3!;!IBDOQytUZ+6jL`m0oN@)fQ~;>+jn-$j=1J+ezTkug>k%45gXBr>E_PkF~0WKc3`&JzAtG4jhww?jwBlgP4y58ZR<kv*m~=gmnfS*a!uPAC$(%lNn-Gv_LkZ_ml-ucg1I#K+w#l9!c(eEb-Czjx8wJGV=`ijp#^9Gvo8so1?s=+R}xIXH@JEWY--xiK?y=UA*JuZk0{IQb~fA;b2P0wb)PJLg<KXOB|FDmt+9JHsa5n>fit%BmZ(dzMs@64~X$>P6>IY0UbYi~sERQ_YPS`@3<gw&KPnk_!tvajkMZGZ(6AvRXkfBe0)nLR1~Xt0M=%s@q*iA21O|JEIScj$y>AD$R?j-y%aCm*tWuT~Lx<^Q02*%h*o@2D7(XTIUW~ThE}hl3WH#ooD7wj0FQC@(v3I`IZHXSWJgq&pi>2L0nKUm>rrabxM=!C9O%ZGy-FKMnRgQiy)#6#7apFt2d+x8<Q1a0FW-fhQ>sx_naLT^{FG?tNart*5&7f34N4hpQpy6B2JCt*bs<iG16|u1_>f;tI!UDSRharMvO$W$tY?5yU)le_LqWsRYgU`v>J0CR!y+I8fK&^Hlo6NxChk`i6q`$tYTxG4oeWBJF%l$IX6pI-COH)I?-j4p>3KUI(c?t?#ztp<|*o|22&Mll8jYgu#aP$-Igk#)~Z?Y?;GF6PSHUot>?_$1O<P%rzn~GF$UI4VlSA4dyfykOUmDnp;oqR&ZMit^rT5ua=Yn3x=KNl2Bi|mnsiYek0avJw0iQucJ`ENC`vyv$GqV)l_W?_84je=<jYxWucdT$VbV|vm?R2v>zg&z++$$4)5gR!x^z;jqs5Zu&Zp146*Wv4xzr)Gp|NPxb~v5h>$bSpqNo^IKUEv^n=GQp(qH=C!Xl#TL8&qeX?domvvIJY(CX@jgofs%ETS<X?U2^9ACdY821Q97n+;>|5CMV0f&+yG2j=bVp80bN=pgHUtUH2xvjr3cY?R;B08q{c7`K}lhJbhvn7(%(@90sC4uV|2Uz%8B^JkvnIE`@M`}aITLh_DG#?SkEZ<KDCo~yK?7rP~dBhsW3C`1sKkfUqPxjBvsApV}aQwYG}D40Dz{IS<fB`008NMEAh*Jl*zcBD`QMNy{%Wj^MIga{mIMpL3-E0s!g4tYl>k8Dn>3^qG$%v(+lF4q;~1_T}CD9Sa(Y*gEv6hO?Pt5USvmdcFY0Wc+sO0qCBziUjRGmA5ixIuLa1Q0RAZDG)Bn2n`lH)srJXHy}PGz~NwX+r#7#413P4vt^}{LIjBb!bHFHZ(Rg-ipo+iPlow&GE5k00#K=lWa9W1|Q>S?AXtmR0ity@)8w!y01xTT3(5#Q|^)Mh8OWL<j?GdcI<W%JZosWK(W2X&d=xPCGO*JIFB`M5zg~BHTH9GNX${H_hjXl;-G3UCj?Oq+6`7IR-=PN-=s#P=_tSK(6`(Wy2F2u&Rusqe)jqsr9am#qjL>5*BpG`T5}P)bJ(&u>ZBntNJtRs{&hxWmSmg>apIViM}2?YdeP&F8rL5Jgw~q3+vB6^-;evje{!Gu78Sw|A&5jUf(YnSfGQTP#6}9Kf{g<Xv;oci)d@%d0tvtb3p4=&k*W@bsD+GWesI>kj3$RBr9Ldv#LP(-1zCu;kA<2I9SCeS%nyr7lju=E1JQaQ1G^6o5(bE*hsriPU2AFZ(QMKcA&6O|&W5A2nUKXTmSxdz9m~F)!`O+jsL42xiint(OC)hVq@KXAbU2jl=mdqSF+UgPykHM2;|%LF>(kP8rdCGRw^cSaB}Ab3x#S(2;^6pt@ipk4^nb4{=)E_?S67UKuAgIuWqS@x1INs;hlL<CX|m@67|4#m6DN?t9uh>jEcJLKPsXZW^wr7cePI$REr=`|mv>JI9<XDY0sd}GKQ4P;p54C2(Q|+An!As!l^rr)cVH&xUzv~knF`eGh^#?kaK>^cND@b%*+U2P0<+m{G@6OaX7e9czKyOYn0=z(+jRz7q;SvLA$!iSKkDsWpum1Az>hyV#)J9R9<te8piP=23zP?g<7ORIXhO@Qmo-H!UCf}!`O-?4V>zgcbXgQMBU0%BgLuGTzqxDO=5XR5y|BH8u5RCRcYKch)1JA%P<cf$kM(yT_N6Q)YTi?_4pzeeF>aF+!ek#z;;KW%vZ4r}J~;%KT$_9U-2Jz%JeKgN{pXR1X_RIG5YuCM0Tcv-M~b9t*U>rODt2VpVtkL^LAIYjm&nP-%D0PC6o$6<DmQ7|Ui*l&If_!JI5cnZAA)GJhcd)!h}93I7aM*!&bDT2Jc&yeZhi7y<;ASk-fTnpuXE}(N@CiqchggdPUayQCBd^e9)`6%8B&MpShFMY*aNIT#Hsyz?u$Zaa+;-e5JS*rvzE<f!w{IquqM7m6B=0rLP`i1I1i7l?yQbnKo^>d2luQUD_{=}GGx<Qn+O(RXf&GWG0}4KbKE%`j>e>+5h>FQi9@nSJ?u@Oi2zM$erS7WxP0c!Ski;WVtgPRfWSgN(13+F-~k4JfCT1BD#)xLKqiEJ(4ZOukTKDi8K3Uwt}l)gV|-CHUi4pY9&bY&%n0&xSUB153l`Xb^1q8f#0wPLihM4tudnC|V9@2%YQ?H(hrSa2FY@`rrcmFV{N)j;2M#DtI~e(C{N-q*_DM**3JHZaZ5B8tr91nlpBCdp5ovoYU+4?lGnvjan-GY?+6oP|)~5;%4i;s^rJB<j?O95qLt;^o*pB^GrKn!}P1+zp!ef7mpx)X<Iy@vIBswBA6(J$9{tWty!&&*%qMl*?)aw~GJ^>7LYL3B{(MM!2_AR|F2}q)PxKw!QEs_8Ppa2wNNK=Z=1<8Vim@r0E5DPKFfHMd%00RUtGMfefPvB3LgXgWLA=vZ=L}|iB$<L6OW82fvuRMJmIs`Nrpb3waWo2}o$%wx`OpCwKUxC=0%k5vu`_-7+u>KFMUFoksvLgZ`Jw0xw5PO9ZS)hS1Z{~TFwu!fPZX2Kmj^OKE>E&O8K_7)bbYLTKH`D54K?>R=4R3es;JSR`!wj@nP5dpADyumNmi<_;&JNzN6O2+QyuW_zArmwc@QY&$28Q-HWOW3|;T2wYsi%9q`>RhPF?@{8FkFTJ8seapw>ykv5Z<Z?4^{gg$a{@C*x8SOBi&Q&=NjITqi)C(Q#sm-0Sm$arE~!J-xPH)wFO)dS@=n(xoXws<|CrolF5o19qe$lVA}xh^tUf1z4Q-rZE+GunWZRj$CQm#Pwudg(Zppsy?tu*j>2(=Vw+9d^$C2JDUthTB3NK9Hqx?>sZ1W>KkX82)SG(rcVBaq$egF)v}-6;_`kr-((428VEVa!0TkbH*_~L(I)8W+L`=hK^Q_xQCS;o-(CES@+DM+_Zxg+yvE8InL+MrG6~DzgX#k32oA+%w&eKeEEl3Sb8P0vmio&P8LIn$ntE8B-Gigy&$E2)1O|x2Yx2%FvGbr>#5!q1~-F1n~hk6h_C&NGgEiGhdK4p*fL}f0<b*1K!+S79ZWM39*6J5AzDUlP{=oHr$w^b)>5-myNga)+XK*bYEr2e8N$a^Yw&{8f}JGDOV!Vo48A|38R0UQk(lFgaMoq-dD%|bAZ?)I?<B(3DLI`lJ!V&5QwI0F%JLY$*?OfPpQH60~B@=*evdQ>0uiyDWHA(>W=O?y*;2UR92l?qTZjG*;%j`JmfkVNPzMgkBH9p@p~6d(DJbNakbYEjcG@}<+KKm)ZV?2@PGy_7Nr&J;D8`sY;%Cbw)BH4>CzRs3%lZHkDaXEjd68KK9f?_qfsi^kWCqxa!{*sG5Pas$Tqb1H3|h<B@z3IM|A$CAw7A3K5-Sgc6v0wnXuv#}xCd@))DQ*0?z(JQ>2Xid%NHKq8z2DpVv*Ryl7gmd5*<4V&WR5wedZq~ob$lXdM_IpI#=mO$c-AX0rL9Kz*X%Nez(La>{mZX-i7%U1|NzBVDh4!(&P9@^nd0^U|CtfJ%c2zLx^S5^yL#P*AA2vd<=?xlGJ*qRRp`Xe$aZv#k`6gN&Rmjm|g<e@I&8ZNM5zM4_E7KB^sFLjFm;??fuqU~Jt!xNJoU*gd7_L%UcYhDFilt)z0vo=>!1g(4Y9kUiAPEr(FT*=Z|KcySfXtFYa?;Ih<*np-r(z%T1RqIZmF<iCXIcz8j4&E5-FqrUyhnr%`XB(bHt$cS&TT?%mTa-I+Fp}IhZl#9Ro1s=KZ<2!()?fCjI4s^!>G#BM$09GGd^4@mu#bYxFs^Fg``!#fqUh_qhG*L6_nL+&LBIsdZ@N`&g&Su*j_nm#inSa6VPp?qLUUFI`Wmptn7v<E5@<FNXu-2AXW-!JWMr0QTf#ic1mSv;0}GC1@_JvdVwVQQh_b(*(R^FS)Wseok|VQ*l{F><u<p!=9R0WZabBd19ygft2bmaan?<7CUn)C4EN^O=LP+6Q!~Wh(oSQB5TL;d&p4o8QO_i9;B^$j=1o~ll9%U_`D7!7Sg1>aOo5oc-rS(MqVd&LFQ?>~VKCT$7Qb94wiUb^SYD2AoGMV=siDv3ZqUtvfIck}Qx?&`7!#+tsmA1pp?$uGdMoFMRNEL5nNVP-t6Zkze5ph=#-l~t@qR1B_iNHJ;Pz9CsG6i9&F$l?KfBQ97*e3J&+1`O?{Qt9)>GMMd%Q(u-<rj;FZyNKcR}s{W{*V0L8O${GS%L!_=F;|roPu|@H4n=?c=^#92TOKS6h+j8<ge)&#m#VWr(W4i<l`P7P>Z|Ej}qEOysib#4jF8*@`=j@SGpXDY%UhI-Rp&QSe};dXlt^WF^iJ%DG~#43@LGRwrAN6#MVN)wdU>i|uX3ccmNVI{*={y+R#2Ff{Of=-yH-)p^iS1nVwTxT$uMH{+`_QNT8e#c3A^ztrPX@Q$%tLN`YbF%ma3g})7?ii<h6eikK#g+-z!r$qgidQx**7GkH~h-ESdY7=Or1HBF>!$ttQ6UYF1jd@%YPv^LG4|4J$@&qc_kQt~J)^hUbq@7AQm7*0dtm%qIu*g<5z$z<fD)0gn`1}>|+3o0`5&L`=;8a-w1;GL|EA^<S4z3jUB!U?2kpzqIM)tmj-8f@&G6$I=I*yUeXroQe+^==@={W34A#}GZ0B3|t`m8)O>ITS*b4Wj{6@eRUd$X108z>7@p(7NHv78H!T7J}^o!67FI*)|I)1)}jfq~2%GWmY+Q%Ft|aDQo|q)GBgBUUUgE$dXH(vlhV0G#+3GRLRDh5#-;s5TIdNSu@ROT!6AMXM;$Nr(#-{!yeG!hNya2<>LCMdQYQG!+~j%ViE8q;-H$3|N2zEcBLF8huwjGJ&8VNfby?Hodu-px+bTi*Crm4(tP!NRQ4P?+T?@rDMB>pE%V^6+W1KlnzyP+Hwq7kcWxYbj*Dh4}6aIczF_WA+UQu#$aqt3yj%BY8l~ApRqXBKuj4d^R#}5y}X)00P;41`eF#4Lok3;5Gda&HX?R9_bOZH(i8Bw0xo<r<`mI^J^;JJs5xN&=OD;yzBrYFCuVi@!(;4FBSl$5q`%;<X%wAu+>oO-(qFkssQM=%5SA0{fCe8|Yq<nNs3|h6i`g)SoL5rRiN_kI{QG8PiB?Fhn7+wEDfbn#UBj&(c5Hzz5fs$Hc*a*H>;>o(0lE-UkeZ3Dk`lgUUeBWYXfF3-N35De?+;o;PF_dgyL-s!6R_<Or27FA{;;$V1d&B1cc_3{=^-O$)gOeb&p)ytJPA&!vh?iGDexq_s)y||+sac1ELu(JzOVJ5x)|j~KraIDmT{k5E_FMxRN@X6hwk0=Z`N(M6lofk2@hp<UyqCoib2xr91tx#5DD_^yvM+W3w@p2e`PA|ecUjDm4f`nG7(bCQQnJ~iDQWFhc`o+j3COqE+h%(Isjy7IF~3cF{G8?G*2qZ4^w8@0O289^Npp>4_&<A6ePDaq`S1vtyu#X@vd*bxp-H&k~TwH_jN^&FrjO(FlQK(6wF6zP0^TR?uwE`4WctVD06Ij#)j8Uf`0mlHuJ4b!C6!fY%??L$%2}&;UNR>8{zs{GZ_*QJOk{%I;Wqf;z3bFmvr&_=pkZYNMOl#l7dZ+;u~X+?k%fxuh94hbHGBLIEPJMzNgiv2C-b2Grg5{Y!$JDYGWUJM0|L!B@9@*1%b;EbC)*5I**oM<~@owFm6H(;>nN}GsaX-&`!CiroNb&Ji5JB(mq(tZb)GMv5r&*u0C2kGW*B88FUsU9k%0`Y%Fx0nIwh@pi+Qf)1qS2!J=A}v8XMcuB))ydQ}H*rtD&DTQ)~S77c7;SHe4XH9Xe+hGIm=%5H;0jbZL>Xl2&Itg&TRaS+M(bj{z3f^07F;N`Wj-TBv8EO)crp$S@9mD~#DPNfERi*~p{a3w~EL_MyxBQXvu)8Cw!zusyYvY2+tiE|_m*dg79z!kBJ$72%RA0@l92$LiKY;UC*FTaJfh!X8l3`%J;Iv8dwb$TyEuhwj}yr>Hbpj%8Zwl=8nCfDVxVJy|#Ia58)Y1c2_5;Pvi3;itqg!VFM(GikADMKQ4K(kH;Nf8ODdY4&ttHgDAql>`!aTRiq`X7RZ9KcFC7R+%ds+sL0HUMT-&`iu>tA$8Gv_f(;h5-_Rqo*&?yR#Vbzo~C5GXkfFzk#=qFpc%sGX&~HZ__;0lhNE;QV&MgS7tq#Bf<8l{dCA}BP&JmXaEIofrOb!?`i8;+|Q6L^Zf=w7AKgbKT_7Ha;1)r=QFlvdSx>iZpO~M>4W+o+pO|Q`=1;<Amf*cO!H)L!!tz=;fyASVcG<+*(iVEkBJBQR-`(y>e9_W5h0(S_leRkbIGa%{sHI5cl)^pg>0N#vH%1g)!$!xQ}h}fur$L6kqn1U7)rjRNIrR@vpvQdX^6Yo0Y<F6**#*BAbjIOtF;0|j{bdPd!$*r6sJ9l_oO8#(jh$Hg(8tYgNv^Zyhsd(!t1X@>uoTzAM|D$);jz+epd^!l-jAX#=+-s*5tDdBCfd4E#9m7eSHFi>w6{!M%2awSoUTOI=azUW5|Rv=&1KwLy)G_478EMZLg0eC1YpZwG9knn<q&781Jr7?f+`^oap@g6Ht>t)zVOXY(}{le0ItKxTex7piIq>eQ>*MuH741_T?lFx6N1Ua)1Cwv<1AzNYz08i$tuzVaxb=DPXMM=GRWbe8BDf{5n?JD6~etp0mdjEJX$+0e7~`R1Yp`=%yD3fhJ6jG69>RGol1{$EG|}EQp8I3|}~n;zPZ3*s!j09;^Uy3#euXtj3I*nF!~~os4Ftp|5!(Vmx5c03uX5=?K4<2t;7e%$Fv+yVVvm+zjW#*U9hWm1DY{oPV#EG`$G@M+?1YRUgEv7`&?cT)4tmIjvg2wvc}yq)`w6^dD&zeL_@w$x-~gO-&yS_>L_M`Vvo8sg)!xc|iB&fO3BXVz`79rOq$7Bi3|Da{pe0F<HpYaEllcH3-sf9i}Im`M^j4Y&w~b#9&dpQdIt7S>*VTa$%CUBPjX+aE;&$&95T?FdPe{9Si_bIdkWoNJ*IqED=RyCKms6HpP71vS0SCWusVst1$05Z8Et+fa(pjC~R@5Yi3-J24rE)pgW_~<H+t3_5$bPx{xCOcW@mgv3bO^o`dvwn?QT(K2bdph)Gjhf267}NL4UXp_SeO^51HyS_va|U3<EL5v37~A89WZK(Rss#V1c@fd&`(im(sRtSZrHq(Bwy>AF;p3nPaa;mbAQ8w7bR0MzlL?i}q$f@lP4sZD;w_iY+wllCQrNuyO=2{~{!RFH;&gZ8NoBobn;dMqAw%7+OKr5?ZRI-N<_uPUk>=sn~T^ES=FA}JOPb+1rmFeEh_(&vi!J3AsXjqWMk9+HlcSfXNgV7dE-eyPEq@S$oQEntEq!QkLX`n@gmbGbfG1Tg;2>V;J<(~Kmns9g?|KY-hV;<%JgBOr?(--g$8|89K$Gol5dv~z|(_ra1OLs^JGdBRwH_U(~#MGRkv6e`LuC4WxLRx`dv`wW^A<_NPMgE)_d#$1(CWr&@YucQcsv0e*+adlm+sE3kcH(9US#0ZtGx15%@NmOiodDMCsT}%j2RGa}+%~7;XQw6PIsP#Z}7Bktov#O_ryF=NaG38c&_%J~xbV%DM2?7e(m;ga9HQ1h0-k}sH`wupH>YxhYliHx=s+?-ealRi0efpyu6mZddxU|>%UUErsWoE@k?ds3BsILSXlw>20CT#y8jr9ipFiTPnLGm9@!q{{fVs#)0{kaY2@%l^MzZ?Eg8|6&umvtX<HP2p`F7jA@>pSj3iC?7=Wx}p_g!q+M*%%oOBY4Xs>ZvtPgsQNKJ_0BdO|-mcGL((k%>Sd@o3ANEbU<{oCy>}^JR-}}M>5QklJO;e^83jv2rfZWL~rOV{^+t>b#$J@;AOjjHU2~{Z4FB*q_z?G^4@LFJf>TByv~pWbOTgckiuEaxWiZw2@MssO#Di?YN}`HzINEI8eOv_CB!o;`1o@wCvJHv$k?IoG(0RC=JcdPq=9Iy_>NDE=vLw=rvwdTG`@N+lFiST6MjF56z-omimstYfHr_Ni5K~IPG#jOq)z~eBoNaGc%D^N_{$DZlwSM)q&V6jhF=n8d#7|v>?Uwj)L^`7v;vVY)lYcJHnbTRXyHL=72AM}-H8F!-;|Ot$2YEcBMn}>WY|bkZ1%bhwR^nUKb*TIGb881h<{uPLiDw@#InGZS{JqjNMd-(7mBG`Yh4}J*AP}k`v$)TF70R022W!6KDc!=wbMNm`y2oKPwBRZIhM9H`PX}<IBOfSUXy$F@Q2hMDcJ<FDp1fw;!nN&y)bOFe$qS_-@b9F92m;0mAr5Qrd@mlu4+9W5LYU$OLD!^Kq}2lBcXEAUHrRfrU)OFT)BkjFSKUzVwt=zTYHBtlQiYRNO$MoOEI_@DlUVzN-+_4=hx!!@*5TnXNb2m`>wWGrGNahCege0f-Vlb3nIstq?lr{u=RaD)SY7XN!<y4lUat#P%P=XgE!q7f%{MJnTa0wC_(Ibq{C|m#Oac}S+jUt-GJIsDK1DJ0BI-$NS6Sq6oq7#*C;j1BWhfbTC!*7STl?)dN-&cBi%N94oxIE%uQ_B=?2ZR)$bV6BiCzI8ldaRfQVzQZHPVNPl&S409d_7#FO~@%jRh-vR=`ySR@|w|M-qns^lVIYcn|XZzZ!h2GsH7WeGe7gH|7#+6|FO!u<x!ci01HDG=I_51&-O+`jqj_|A4lH@IpwksSVj2qCt`AeI0*Z~b}QSU+In$`C_AUFa0%^Y*IGDk{a)GGJk#dje|wB7QwfzVpgI8UJew8!BKoGJ<fD3#%*riw=ce{t|<*xhGC=9W0Hg5%V$JdX;FSAd0_t>W-~Wx`G5yN=8y)nHF<x^LP_dt3;<HnecX$pF#`rX}}lhUFys%VR<O%^pJv_P$b@KJt(pdrp!Hi{c(vcX{y{V=W>wJ#j3!=1LTF+gxd2>*t4A#ELVoi+F@;7gX&QJplTf_fj|+=o$%o^-9v`DE~iZQYepPKwjhG}Yz#=<+-!+xq~BQ`;Bf`LC#zTvBHPJT^JMY53fUm?Qf<N;f=sjrickxJHIuY{Aym|$zYeMC8_6D<h$`MLyts>uT!ht!k{51`JV6wEs_p|I7>G(<!_HN=?{jfK(}ABgWY9(jo_8F$pTzgtQMxoR@SGI4Bq<S~<%crk%>G!zTleXgUb8)!npW|Ac?0RH28E;FFoa{+UHp{H#W_U($(bNVc5)G_%MkEC)xnVe=j`C|UY=PhZ7y)8(Zq|FQ<5clblPL1gD=7py5fTC4^deXL%8LC6~V07Kpxm*66JAjKa7)r{b!uUd5UF{wU@O?aEDwBVOlQo^a&2v5Dhm>Jz4fkUCZ*cmgM~#+`8dD4W3~ArMC6P5%ETdmrLfW_duzDKACmd)-KS%XpAl$VIQ%Vp=k+vIXZ&8Rjv5Fl$+?F%PQr+OZwApWmFys82}JkI+^pycpIJ{wP2$;YRDQJF{?%6@fl0VG`Qq9UJ5XjCIM89$P^V5=q^^#EfshKgDh9mO1LSFv{GmP6y`+TyQ*?G?P3NmGnA?B30wX9gr6@TYB!gXD6p8P!X`2ahQg&JZEdQD2_-Hb#JW5JwVYuO_#7`H=EZ?L9ArEoz@R^})*FxRS1P&(6@e$ZBbNUl0qNKjh=bhH5b$AXYf@3TSAog1af^YU@y|yHByw!W%4ix`vS2=nLhX`e_XwV@vM9;OxQ7v@dyNK&sQFrlbRfJQHR=<QfrYV+r#4VzMbgj&$VbKBr*AP+w9DguB>QKgVlf8)u_*V|hN-x0jyIdSB&qhxs3Qjz{^JL+moby<32qo~D@_sj5$V5vnoIL7B#v9D7COBceh?{K(g}@SBPaqmBVgh~hHxstp-$O8=@ASfkTXiCR|jqj9xYs|?8tRBHo$V^LYZ9TkcSk$5W}DgI{YUnY7dvL2az~M5YZs{)uH4$_X;}J_%3dWN-3}#%_7^Nsia^m_zjw)7+55azmr~}{hh+BU_fyUv|_9tEa6IsK!N5mBr!QLiT8jxO?n~kpV+D5VNy<d8y5=poHDU+J87TZyQeG_6s7Fn_O3%{ip+}CVhcH+lo4Ws<nGQz0OFYEl-z6{YVRkvTe~MFp>)xTEWzktY3nAepiFPfh!@WLpr>qiCfKY0wNC-mM}8_SN+3yWi&a}VCo9r9>G60>Eq1?&e$Qh?j&ikP*%TN~?u9Vhp(UM3k6L14`F{a>5K3niTP!jhz|0+f0@f}8<Hv{A#m|pyhR`^%$2>zVH7PA^gxrF6KZ1f6z~}+lqD;*p15icDjJC{9ViWv`c(wj0oZ`?zInaB;m{k<oGKvYvkwnOXg#!KSm1NRwW`$P}bo}8JD5Y0`6t5HaVY#zpr|EM7YqCSUr6XJ%|CWF3yuY$6FeE@Bsn|x3Fo{$_j*afc)Vx5Z9PHSCY-FMjHi~c{E(c45W+l7rdIe@2UqKzr0l4q#)k<-ga$X*OCVW)RU63%j8*LoN-U|#>5bc2!i-KF8sg5AIu^as&)H{(RPDM;1uY0mye#077r|+}NR=TbKg9ZDm2vWf4I%Lg})3nw~&DeAl{nyB84n{4>GjZf^@wA9E*{ETDgI4T8&)dVNCu$3Xzoe+sF14RC(XB{C6Vdb@q5`t%BQ`=g8$I2kBocy3!|l&`cSn(5lcYSzwB3K~$;f;3paED%E|(0i@B6ur$<qZhwJXO!_DeCiOfsq8Dc7vXnIWTiK?3xcBfAqxG{gjvwi$HlserCWg8ul+%~_U%F-4YyAgn)5s)YiQx?ENZK-pfQvZsCoIlZam(;CWB1m+HSuCG|Stz_Cd6*{}y5PS&<235oG(HN0*`}GS)nqQK?!rh5a$36$RbjLY@niEO5Je_=CVm*-I1Spts9RFb~N+8SuY~njX^7b!h13hM<0m|)Rbc~U#Q+V0-IAEoQ29#Bk0Gtu9$Hoyop@Cz;F+I|Eaq&hw<OhF2E`l1UJ3A9l{}F`NfCSM4KpYQtsUkkH<7T0uA{;I-9H`n2+XtVGzwL3%`0o;OMS-)9d>U1k{Ohcnwj|pEr~eCv=+XxxLjkKZ#0QzIB-bKZ^*gg=m*)uSz$c`#>m5;hQ0LnABURUJQP(gzeU<>AEsjqrM!{)Ou<-mwSJAi<KQf_VD4fI}%{Q4SGiRjj>>e7DY3ydJ?mg2xs9`pG@$8Yf?kG|@UTwIrr00jd1;J+D*>q6sZy2AnSla7R+@=e$l;LU>4cEG8o(!YO@xUi9f=u2h^b5Ud`QXRw_~#8AorWMLXw|qdfkqW)sH0`^4sN0Ec#Qyujgf>vy))Z6dy|TP&Mz6Gfc2LRZ=a=iKX;{#=Z#ERFgS6;6J%~#&5JvEW}JzeyL6sOLXQ5;04Dq3sXhn}d1m*a!Ib>7C2vybr{bpn2-OrbYAK8qJGOv%=RBoa%AIx(v(784RH!EnE;_KX>^I~vf~VsVS+L`xR<T-0Bn@B0s^pbb2|b2o3OUIRhl)kT$6&CNyz|Uj?OiLdLhy{@BmitGlONPBh+^t0qRBU{nsSyUBoWmq&p_~pIK(2$@+TTCaqqE}1G%qkLa)~q|G!57HELW%G37M&eNJpyGNlrFC!|gpo?ec#m-2yxq%u5}UwG*#861vY-&C04Huqv>ynj!%1whC0>jXYXH9UGxdL3hLe}J;=CZ-MfL9>*>Tg=-HDh92~y1ZPl-h*J4#0f^twsCAz^ITeQ#fE9?8PI?^Tq`ZY0~K*DnsW<jG?1w(l)IoNJ`b`E#mU=6!7@XQ)}m9SP}ExzCq&!trNn`*T=Vf!Dzys30%4$SFw~NDF-68*!(k(eK{ICLSr^yVPacHO3bWWmc)h*|z8}F99V_9C`S!U93qq`zPX9Ut3@tlZA!w3Q14pW+8p02BRIIF5j9_@l*}Myn($+V;>nbCE<SX`;adlW;g+Gmr1GFADnLuVEUv7Jw5#1}&5E~MyZ8-rJUU){}SF~lCHy*AWZ_)4Gh1euydE+MM+hg+iN-C-2Kk!<eNu0)P0)TfGuPh+yng;V{rI^J*VeY=QH9G}X|2YBrs5P!}$Z`n_C!m&pa<VuLs%WoWBm{AMFuT*YGMKdSyBN@Z$&F;BO~TG7ebeF*dfdc>@L9sKP>}F`xl3;v;_d+19I#Z({ia<$(99M2@W6Vz1F#CX;G~|xTV^3f52VJ^orSE||Go=c3$9X|k7$M+Ua&D@ri{=}Ic22N;~maZ)`Nm~Rg4N^8AwNQH`L8vnF#!@tM*}$=eE$KjEzo;tF2kLoouu6#8R8zY}s`g34~)|^5{|pVM{&XEve7wf>e05vU<Wf|Ht_$glD|EmP{PoAir`zE#^@FSuzr68{tVR>b)GB=o~i2K_w5&LDt*-gmCjLbLz?Hy_!lcWY>CSve<@gqjHwK>#}Df7-8C}*7k50zB&h+l@AW@crgwhrw~4{S|!M*V28}wsO=2b8^X=cIG=XK99%<<XT`WJj|zc~Q7UhA>0iwW;i(sl_a2<_D+tN#*$^W()RcAa@D}?!5i5KD?Dp^#;D2{h)m%uh7!eUMVeZyO5hsxc9e9wG%`4A<9<Y!Gyn@{d!y+tHUI2I-<Dt>cP0aYs2uzjU67W*`VPCR77ffPrJ3X@`^f12G6boI`tdm&4eru)a7gGyM-U>9`ZeL-S<%AWwMIBIUCftJFkBX69&62RRiN(^Sothp36C-!(7ouYxc7^78;eO|R3b~0pRD3rO#UUM)<)MTOO!<ZC#HpZ!gJ<%dS+qg=y6Ij%pbSrpHJzN-=Sr6)0>VL*JHv{Z=nOfMm;4UH;Z~3*VlpnTRDdkrowI=o%UmA@!ztm)S`8wnT>^jRkVQQ^$|(a0(ad&m5l)UVwpNc;6_3b#-ko?jHK)U|N8PN2x3loW*ISeaIpv8(c4o}rVuVDSAE+XMlq(%IEHM$yp@G&K!=`gtn$4>;MTC}3wG9eKBA`6naaD{0tmqrY)y|tuWu**HdrUcyU`YXaI9LES`f41c<itI6#pXS3Yc}P5ke@nDGPCznP!kdIkzN6iGx!rSG%+MEY1-Tu?|+I>m4Jt=lxu;5X%nS(koV&k943UnZ9txawWUDsf}#T1Oks#7Y%az|u~OSe`WcFG_SuWzs8%RA=2if5qvMP)T7CN#gW=CK<GRb34;5Lsxy~SxvG9Av<DD89(IeiK7lE&wWrsNVR>1`=VoVo<U4Yu_P00j{U<sy@{Qxp>SCaxp07)4&HCf?na6`+qt;>kJY!or{pgZ+TD-sG@D`m|3p_0Q!0EmyjM-pa+ZD`XwqzSek{wE~K09ljPEkQ1JEJ5lVmvd?0>f9qSK6#z~N2G@vnk49-P`qQaQm+=eUdgzB0glGYvtwAR`?$4?j84PNXpXCr{0<*dzki1t9^+D!YYpISIx5<CX<qd~TjTJm3(i1@Oua@`3U0W0r>S76C!Mrs(WM3C^Ge=w9f(LBhygJEDQ|IVrc3d?ypnS#2iEzSs=Q%M4jDAL(0{kN1tK_sHlh9<CvM2GgUlBq2AfYzq&0wqvUBB!?@jbhQZJU3^=DY5BRi@X_GdnUB^kvXuJ!A67J-=2u1UWB;J)V19W&;-yd-W*vn>PG4Ung^>Du$t%2gM#^4NH?AW1Pg^Rpb<JCo-M3QjEx>dxZDqF0%PThw!PT(#CrWKixnlDLjAj`LMX1VZTrl?0)Upcg@yUl1lC$S~+gGt2leFZi%{B!8eSMzkC^tfm>pu=SSa6Uj~hA1)mp0T%+T`xUF!=)Z;>E}XT+J@?#cFN0hUQ6us<oRjU=-{4(O0syKkYAd`VVDFu7E7p)5C(ffHN*&+5BA-KWQmFUhGrFIEuK;bgvc|(~9xA7Raiunr{Kb@cSXK%4*8Eo34_cg5cbuswsR0|~6w&APH4(4+g!|~#lB(!|Y&gl<YY3OJlH^Lm6F;pG;qr?nv3n<>-<E41`l)N}DaE(6>7%?$a+bJ$B?tDXm03p>tVN$pjIc)OF4A)fcQ!V#!W)}97vQK^m?~D69Ml?<$O?oN-o^G3bgwE9!HQyiHc6H!%T<G$S|6bGh}9Q>w0)&(1B)}eyc|c2G)b3S^PAcV9U?k}zKH-t4-HQuf!g$-qeQ~oZZS?sBu7JR#!};jt!Gy^Y}1K_{usR1@KtGI1aPnWp&!B3+p!Zhwc0$7QAPY_D9{4@E;2TWb-B?a71x9nVYD3r?O6~v9)Gl%V;p3Sz{N#0_ON1Zss$A&_Mt!mZC&|*l{nzrDW)TX*JU;bu`wcw%Izg7vGD8usHR1cgfkd3670G>waQb&<M@CuW@Ve@@8LE&^@2as{_@1)=SFbl?~ciEtLBI-LUjm`$hEZ2ZE;sE9^pV&o!qtCY?|$vRrTb#^y9c(hnL&DQYLZ<E||s|!Ungf;BQu|d2^FzBVRuc8TKkHa|BP6`3kn~ArUF2H<6;>l|;Ljv+gE5Ad#ru!6q1gQuQ12gdm;lxhaS|SBP6sHOM0CkBaE^5ngul%mB%?0Ao<lG6IVMwRhnG7>QAyMShN0<f&!)UI{3zz+LvsoCVhN_?suwcQV;ZaynARVlL{TGR16;{L+?#Po@bZzs-;g+g<H!ll69BM@8-0nvg3|hVlXHxA__fF$E&0<#f2}#te>$rJ%>U%<m;S`Vw=0GbRVcY1`Ci`GcjgiZ5SO_vNWpg`Q7U?PGUJ8*1L(1`(8j`9|*<IuroU4Bp@M0o_*}iF#7VjVFepq{r%h&0E810I;O6IJCQ$;fTm%#~{0a5m+{RugdFy7m!=mCWXmrw{u&(JjUV>G7D(pcbnVq;ZV3I|BKbBll+^mkeTN(z6wbP%*%!(HOYHjfb~}1@g|QA?{gMTsia@GMzqyJ8!7dCf%2oKM|FoMI>~db*gWUh(?J)OQ#L;7dHH-%14qZ^Ua?Jsc(qk+oPDZ@N|Y?JFd!djFHK4|g~6PQ3p_YdwT5RGcsoLnK*h*QoDd;bTl^P9I@zkX3BF7qVCAGOF@DYVi^-ppiJ@{+G0*~Tg#4$C!=|DTDWiZ^eg*2K5I8g+7H=S+E=rmekKK<~lM&$r>&Y|+KsK3rq4sZKLd_rJdpyb~EwhvK`%{oVQbhtjw<Q`;Tk!dzw>*su=IGU-os~7Um@s6qw*mbW1E;Q*Dv|dsG7QWoWYwJ1Mo|C%{A{H;J?K!a7Xj#*sN8!?DmhC?HTB|a-yP@qcupN!BijY`Y{)StkOA_wa?0o*M&L+BFA1<oQI=?#0yjo`=k83hhvxQRXqfc>c7%(e#}<z4vZj~>O25p;mElPjl)VYT^S%iwknO25*us5y-n0biMkcGx5`W0_<lcU)^MG>d(ei*k19FD5wKj+l6cJQtu6gKH!AxQVSrM2v>FE6pFCMeRACXy;y*FKP0IRAnGAjXcvcT$Pq3uDIWBYEWpwksb-d;|iW<|9&>%9@iIi<DQlcR({$hKG;B1wAS;RueJ)W2q2n{Caw$}^1UQRf14z2{XJqXZ&LUQ`&Il*UA$qq_K@SvmPuT!5PeUp86<ETy4euYn6JE^vSMYuP-k;QcaL^9}E~V7c3nFf*Xe_jD#1Qi7Wtoo%V4E^ZUxl{xdv=p1;7oBU6*WX(`@CYZ;8!n{lW@?2O&q}I^{W~AJgHQ%NN^bhXZQBv?av`*@Q)$52bvrA(YRyN|C@;8;pxSpaEu7a70zG^pmOmyZtZGh)I3v`S5GU10YR4AV;%hE@A{TD=b$b^Tgy%=8AHF-PWrb!g^u`&FaMUtF9`vlvOZgqK~2ei>5q43UU9#1vXLgVATnE4RxM=tsJ3~5l|TIW0<WL+%_%8vx-4Pg^k6pJTZlZP5mfK!H0pT3-Q)M}166;4NfrN4~sPR@2Y(Vxh#0W*#YEk$gRU#{wn{`aIu;r;*nHAVLKF4?%ffUGA+sfDfaZ7IHJ7sG1jv{#_b6%8Z@-5yW|a7<71UGr<7X8o9A>yW%wb3>zV=KM-SPKG3@g-lyJ(_}GE?$h7YlyHH7>oy#ipv(V2TZfuuI96&}$OpoW0L&Hke6HW+%7g1RYn+wgrzojNooV8l)(&+QUrKY6R7~nBQ_*<VHI>mE9wNmDvcNnx(vYH1ti9F1F|!(j_<~q^ZyA`(b~)=Uli@}6**teswn9o@o)LM=jxHk-P2(gD4pRcHT}ee`1v9=b^ewuCGXk?kinL}TIj}p~SHBAQj?A`p#y}IT5rxf{r*cb`lvBI2tRo=oE=-xM4gB=;3nE==hzn&}<VRJ`<$7781dLY4lyN2&qT-m^cdc3w{G#aLKn286wG9t|-V+w(R-SuLO4||>BSMynBy3CSgE+q+xPt1W^EN09NK7<XjFm-~5-S0krD4us2?~wK3^mo3F((H4eOE{VAB-_r5E{A|o{fw%;+zL3*cxaz`U-lTWy>%sDc7XEPAUjAx(dj5k*bGR$M(>eYUyMRvoE3{nCvpGQLLgQNpH=`a3%sDyAJewA;Y=b^73OL(H^vV(>$ewNjP1A=;?PWcdzdLaNw-|Sd|FN#_t}^?)nTedsFQi5DUNXUOsYSKGj>K2`h~Uo(D0X%pn<2CN;fNaj?u()3N$7DkPLT{caj$Rnti3@(Q|&T?Zz2Lj<gWhU#us>@X7~`2Ths$U5e^5+q$a0yx9GjJkJ7=y1{1eA5P*S2%9yNm%xZbs=9eYiuZ4{?rcolr6l5!oi4MC20_U0opRU9R*bul@SIBO8z+Hd$QfC(YJ%%P=Tue=~6)~D|RYu!EGr-+f@7=VGBa3<mcQkmn|KUARkvdku_6(<3MWD%^-=lt|BN8gsCVPDloQ)C}~#LN;!k4+w9Im_WWu0L`6&zLnwtn^%&XEszLIe?=rc3-@K3>d9rFlbix)WX?UNl#Ol7I$HMLd_5W9=rx?B%q-JwMW#dt|h}zxYYkaQor5Ik<$-!HnhA0VTUhj2mzCzeyhi<;JjWTi|M|nq+!Q*J4?4clUU1*bTqa6tJ^JQsB3aNY^0&X*!)0_)O2)3E4=>j4Jk^KZ*HCVBq^NG>c=R+OO%3up3PuUY-5Pp?D?DVZ}+zkBf5;ydVVl)9<V%estt#gM7f{;jBkmAsBW-eV_0U7@I>C>gXn!6xn@N|85zil}NfmG7BUGViNY{?18t9!BYPgD~FPW4o!?|sqOE3%~a)NhxK+wTE@1cq^qrnztp4zN-z#;enE7uJ|i(!tQbKG=l>9vm)cRlUm_g-wC;7E7|Fm5>!UxbJbpr`Ii&z#^u+#((EI^62=L+_MqDu&^0z1t25jxUO(xgI1tn=uNr$t?x>%0qP!#S}^8~=+)UlmOID}lq03sgl&=H1UnX%BgMT#38wEF+eL}(u@_x<ipY#L;V1yJNnOgT2*E|6tF?4RAN4*R+Rlr8J3(&Ri;_Lz3r4ASIT@fbi*Gr)D+FT4Wc0EHdOpiO4L4%IU!ij<0W_kERRyn^3900!;g0eqDn&&gGAUI#`ia3gxmAv&pz8&+X4)8WQ4lX`)5KsjGV*ICn@Fj+W@A&!<p;7B4Hq)LF(WO3gqDP$+gRg7DQ4rhPOQ@Z1vHdR?LbOn4u^;Xs<vU&DUrbd2Hy^}ji6vI@-<qUVK$bx5Ib(PTI@#godV<Aa*-2nQ-keSQ6Bb+DRUA{!nK^Fyp|Kvm=~xa)A7bbsZhqq?~liQ{5l(Lr_iutl@G{pr#2{V767n^%+{apg&YfSo5<i4vAk|!HRj3m5?o0gqjd=ziITI)LuHcsDh4{qHV6mbx4xkH(dVOE%rEu+)sZfP=S@iW|InhdnqvFSl=mtMVDVnf7RehVyhZJnnDt;D@WRANyxd}z{;#?T%cqBI3@YQgG-~*d<}U^Kz2`3G%t->tEIK5xaLq2l69W1OObzc&z11MDyc6TVWH=+~*?hFhC$mjb(7CENSaLVaJbi1F6BB0j;HAF^AgMPMgAklg)H8%QSPm-x%%$-eI8FrTAtYHoBKkD{Bv^MbbDTbmhE8fX<2(AlHNdh1^3*DjPH|zlFKU(F(wS4tZ}sPgGS|2f(Eq}DGUvcMe9-r8#GlTu8<^<IcT7e}q&oX!CUlJ7c_OyOOVX+49d8vO03i$m*S$4+?M$upy*MjRKd#qA?x9}t(DwaVJSs}QaK-=rnGUJ6TMk`5N+1SuWIsh<a^mQNE;#W>oGdnDu@dHvS!+A`h}HyyqzApENl}*%Vhf_DbVh%ACyoN?qj&!2V?SaGzvEyf{w~u)`PcIrQ3VV<|G;K^YUMo19p+>DKo;@$;Ly*m&tRsXdY>!#7Y2@hNQBs@hG4B3W5Yv;$oH~(#bll+Q4ZmHo3>_}=VJP;qu$b{sfMUwQIw?56l5B{S}tg0)+Xm!vd{BI!n$shqH+^QM~|SV0qIcYkKnD>G#=mu1N%ZCr2zAWn4#x1YtUhjj+5t4s59CNKX^oIf3O|j>JcYVYCCyWX##^sFJ_t6zc$a$L6Hwel5t7uKOz&!)N9mzqMUA4Bo3jVDZdp&5+}5#M;-gtJ9NB*t#($~oN~me!})yi)IJD-M{-5yS=eHt*Fq4*bGW-x*_TpqIYAt^C*<?5V-0mHWvL_DzY=XFRvz=KI_O11a!_?vg1&B^#38#yYwK)Zy%+Pd0$Vbum4Yuc*&JZnI(kTTzY<ehBl%UJ&8>mrs}973z8e0TjY(`?W=^bstNoZX(0_9_1Tm4}EAfH5d@S2O+!U(e_nIZY1fgw&!FEgo@hZ89s8o`E&zFjl#8Ne#{@$QeXJBE^ZVjgi1^!<<{Jsu!9N;v2nF9+!>|QK0T&zBl3|!p$awdbUeSj#4B5b@~DO%>l%jawnZ02k1ASl)Ee9njTYTftsrK=4|eU($$NNTi@<MQ(4w(edoTV^w0_YPjsNsb3qm7S=6H`LHR<b?EGmdueq1BOkiP^^kxJU?M`8`uZcz`V)*s2YI|ay3t*0}<n#lee)=0Mt6}IzciUYQ>zID!2Z4U@kpOl;c`Ft=px5J4F1l)l^Zo6G}p0@L@5tB44`9$%@<s7$AfDkFv55ywZLYUJ*F?O8Qeu#hWz@)Dc|ZA&X{!wEm9BpHMgn9;p>DDZm@IsCGRFSQ3)Ghm7}2#^`&V;vG0QCTHM#aN%|g+!)4k>ZLhr@mI&1jM|S}Ihgo1ixZ1ZzTxr2|5#!3fyfS%1-LHx)YaExgQ=}h8}uuKR5O}clC>-V&FX4(652Yr1BWLU&(XW&4&-PhhUTs(KM4@1Vkrhc<r$fWtn}3^?oRaE;T>$L(3hYjI@X3zx>mgjXXi5o*8Y9a!Eo3_c*eaI2>?E_r~3V8`RF{X|BFZGueu!R5ey9*)bM_3x?&mg-<1Q$uP_J=5nn)T6@-Rf*AQV9ICNp=4b5rArUusf`MW$GgdS-8PO%yTq?VksGC-1lJ9qqbC-3sCHqLb`NeBZ{wU0dXm`o?DpPHD5j{yMIGCQIR{~UpdzA;c`-ZcAERVvi^DPaX{a$k9ft0Nft#0t&^<JqmX>xJ_Hxlv8gD@vf+Gf#EH!AU6O=h(<ujwk`32lJ5?hjpgL9(syAji8}zmSItMzWQ@f!;nBaC|ODb5rx*cr-xF?!C3t((GZI;VxfzaDv4Op9(X1Uof)uKM^ZTx77||ebHW5~2r!rvn($pPW!hzw4Q(CgSRdK5$gjVX;PGMGcSmnF$>0|Si-5=44nN?l^;A+<-w(fQ;YscxkQgfe0)G1o7Bun9Ot~rNFNX-gMA<kNZ+2E10z!jrR)l~z9ZT#Lur#T(M#ZehUZpG|MX#P?IIt9E?L7WpQJI*JEw%0n9{PpnHLZJBU0q4#+YcAr3e2pR*_Ww`p+)Cqg<H(CmhwP<$`$B|OM(bW_PS2R6rfsTSV)XewN7}KqE!lijW3C@Q@9G69ll+3-K^tlteEx^2C&9L>$w9rN+QwF2>7+DGa<RR6sI^q$LLKP^cVi8AmUUw(?LLmWIt+UO$RFXN5$q|WyNMheL3XWC~FX3EnlHGksgemA;-Uf=s08m(^(df@hjIFjfFski~gCj2qafI#a%;L#a(&<juD+UzbObnM0V7`!9S#qn$R_gv96Cct$Lw$f@H%d;aX&iW8K2|kpiX0mKp@f!_UhIb@`z&hgAPR)5ClF7l^9QRfBZmiSjbLfkW+ygh&(3jzg{%rL9_sOi>lsX3D^G8#wU^ztXfoB?MCvp<l|baOAj1s&UCX&Z&13AssGTdY6?5DKXRhJ&6d>B7$`DLD|F=i^!*M%8eu<bd)g3Ui~PvpQIWQ-)%vA5iYLWxO}O8GpEUz&fMs65Pj95b)-n_)F;^ENIg~?^0g}_{q*jZwHex%sE)*(zaMy6v9RnC_vg9&K*0fIi-MwUH>%6l7HmsK6%MncEnC@co>cN0Xr&)`K|!-A+y}dOaFni~8nHMPz=PNa6WTZ(KU{e1fHb6o#I}aY;{(4~z!Ast`_;>uwClRrg3DGAvI3lG7f9_ZrF)z2l7MZ3q{eM7lN9@|Hu$Eko|<eb2JPI?QeZLnwJ;3QarXM|c6dm>Z}kbAKDD=^J8?-l%J?(WyBKyskH-4(iQ{LVj>$(@wOAuV&w*6yD<A%w5yUn!bO&|F_>_|nJ#CQerw6Id#|^IWJ|f5QhTkBHwQx8p=R*NNgeAiQVzb~8-@3HG6DR{ACG>L{KURxE#ov(u#gi(uach5wK?8s=)<3Y9+j5Rb1&DcGX*@c62sK=iLkSqc{EqlCV~nM`L{^0ExSr&r$HHEb8le<+wLg2~%OFxbg;)EpX7mAUq^Pppfzrl}q?65jWObb{x;xS~-956~zVf^RbcjO0ryn&rQF6rL=iV;h7HQLo)bP1ih{!wcIj0$|h@9)AIz@;eKA9diwQ;w+BZDBma*-uo^{@*n$;(d5Sd^RBuW~i4j;rthVs1N$g7WWKpWrZURH9nB9AfKdV}apY;yvSeqb0ylU7yvr%_VETXLAH9p<m!JW}_psT)^kdQ~3<*t9w6ki9htI0{`skB`;kJ{Vv1RqiFJ&k89eAnnGC<-Ed=GK7l{FBUsrZfp>Ctbp13V?@N}|kWC(^-vvqCFj^{#|I_Ac@Lw(+hxn28+SI>r$ZGqrS~;g<O)Aafz4;}={J3)M4RP0A|D+rXH%ywx)JwYj{`Z)b*awUo<1qj+x<Mxnr*L|%7WD8inD04I?__X4(5)E4?7l^xZ0+G(5>d<m)~`BtDZTY1{|AX7qF7ZPPNW<Ij)AC@p0&1`Fd-SB^BvClKOR>>8X&Ok;4r3AY?3f$nuKcq&%Rb)0zj|KsA)`sKI3B$j%m~ifI*@N$G#FGTekyP2s~PyJJeGP`t>1W4kq0(Y=}P5#dq!)Igleruh88o4CK^H4b!uY!&G&Iq!A3DbmIj;ubo5JA0#ZUZFtiFDmW~n&$--(<_WJIsxNjOFJMgA@;P1a!KsMEz@-wu$X#=bUJT@vpVD5XGbGXUa3F#@$;JlAx1xtRSrYPi6{=exSIb$!1Dy88)tX=D4$S4dF))eS**kZFm>bzi67#|FelL?iB%k-ypX>`6ImxhGM1V$IwO^{ih56*toe+W6u!yKEDYP*_kkS%yRwEn8^w-Hj5fUTN!F*Y?74&HQM~lDOy3Mx?T|s~zbHyne-`yDm9GmB1WLPZ$gX(8jp9Pi_c9R#{&J7AkQRwV~F^$2^npg${kdPFM=C4+3EGQYy@E=W-=b*J_9a$Ocx)dDTos6D5n)em7IA9+~Xc4DMi=0(pIbeX`U|Xj#lOKqp`Wr^GiZOXgz?_DjRe|UN#cH;M+fi=)DJ#Aa`%<9mj7+t<WBGTpw0u=gUDNYA8wJtG@-B1xLTstN0QTx!;osgoTaLGsP{+%9(6RDR$lp#Jc<kc)45~4Itn{6HBi6070vu*P<XN#hX>Z77n4LE@1<zh+hzp@^e=2YR+za8Q(dH1#WEfhmWR$-5Zgy=H1x)mRmaDpE1dBd4PcYys5xA~2x`jJB#9-}X<pX3Z5Ar$@3SA?ShVzrqvB)(0j%+i|+GC&ZS-L5t>Jl^8g##j=juS8EJ5Xs)5H{5^wc*g_r4>^{&e$upQjg;`T)Z~0A6cRTQ=;9~G2FW789qbngU4v6n7OF-<qb0$pC%(O;4~rJjtklLla02#fo0j@b~8BWn>zY4VuX_AMk`+By%!_lZL9f2NUDLc;Qm;4*T}7cg?Gb9BxcYn-_Tus(J0*S9sm@QkTj-?rarqM*Kpjb|GbyLaRH7X!)ToT`>xT$6~RF3ZSV1gIkW?yW+lw;iFb>C9$gMFet*5dro!wtY|Oxb6+)|k;3%={>uf;|uwdS*JpR!Ou@F|@&fF=2H2>?5E$P)2udY>QZ`0RR0~_bMB^Kq;%p%Va<y^wK1h=&Hfw<_<r0`XqNSQ~2<C+ze>NBJy4Ab>5wT0G5ij?4Z7ir}MALUR-U;}}#2*mC9bF7mNZ3X^{P+DhBGfR}vHS_fmJ75H45$*>j_Fl^PY&Pe5T$!O{f1<?l<e=uo%SCwtDadUNN$(rz<BLHtUK<FEYTAJjW)DfHKei$fQTX(n{P08~Pew%KDtApAY7OOST-J!ktPy0TVd7*y|J&1vKg<Gd&&Xaxj^lOg>T%)hB45{K^1{%$#f^ciOOV!7pvpkw%Q|EsYZ&BMmk%19{9`z4nTk+irak0ips^AMyDMER5`$)goosw$iYMb%#R3Tnee#098gM+p7gg@kWH;3E^QIaSgSJ>Wp12V%Nj`vRoUrwd`h4{dBt{bixo*;XXlPy3yH4sG>KUmtFKgvCB6?_rjt9$xNpzV{15jFNNFc+&4S-qp9aQg?>LmbnJvMv^soK`E0uQ|kHJ2ZVrzI47kjE$yanE#*qM+nhKW#b~pUj-hc6I@{)RQ5KJeQF#jA<kZWz)pFBL+B5AJZ5%(96VPE-*NwuM)^CmtI6J%WX}BegedHw@|9q93Bj%KK76b;eoD@yM|Z(tH4b2#fH6;C4lmRN|holNh)>`!A?2TN*FrfryuQ#z(U?$1ynpQIWFTDhos@t1N#p^NdfDm?B~bB76aj#vmp_?4w~7UWw19$eT%|_))22&c3k(CU~wKkQYGpJW2J3c4Z)tne>#WltiD1cbU;EvaLd7<YC%^L+ptgv5er@MxKP}Hs+ovUN-=&L(2kQq>*GYF2RR9&$jJ-!HysSggt?KioLxH+hHwui6?!Jl>M}<6q^yeB^hI+iY+^{4+&oLxuDMDX&ed3|{1ij68^pF9m1WZ5;T9XpIMRq(oi7uyL^UYlz60LkCQZbZe1c#ls`e|yV{BBP73M;S(UOfi_G@TF{`k^~(*$QVl^&()3(;xAw=1<;S?aLqlKA6yUc|n{p84@^24M{h4iV)BN9!#vr=3xSs`I@rCY}~UNwa|u&5uJLe(!KNkRuz0FhI_r$`D9!Hr&V`k}nukT0oR}xnYB7Dq2aRJtH&s*$6hOz(@oBZwI~7Iu10GwKw7-e3rdueGjv)iX9(z{H32)2<5Ze9&>9=i5z0%%c`MVy5Wu$de;9Iz-@a=r*s&`AU4dQX2uA>jrK(nz32S!F9GNrH9h79X&9&hz>1C`1WwJN;Tt&N%*~@fpc^#$pHnK~BH<necu!XdTr%AU50;|?L1r72$ut=}mg5Vg;gbsZXZBL^tr8sg+CUIR4DaWKNbuO1x5{K|VYXc9s;-nfKfVooJ5k%XN&}wG$dqXZ%7_mY`qj#T7OT4D01EGAd<Y@>kO)4B_WcWVu`op%<x$1sbmpz>(5MSP@~>ZX+S7=<n;k1e4iaqH<l)7K;z&YLHV$rou~`sy{@cq=J)z{k2qGOvlpqQ1#m%Ik1SG>CGHSDKb!f?5Morl}?E(7>-82>0H3<BN+0wRO8Loz`5w8IK%{j_4c4*2{gVv@tgyppmf7U{h9!(H~=<`VI7BqA+%EV2#tuo{3xX)m#DlOrnDAn^=w5hN2F%sHB#<N<U#0(E@A1o#ul$8Gt6WQYVg@<XJ7EXH64?NN2B2KiTkACS}Ul!Li#=F%`){4S>ffwG?`qS8Eg?BcLsik<SWBgfXjuFMg(eoWkdPwlFtEPy5b+-Uk6`8%j)3E}j#;C*E(5!jcs{!A;(W6Vdvr)8}89f|)8ly*(ju11jYAPdn;@RYF=sCmNPaQHhR0DLfSzSfLQk(XXg=gO^e3=_oC&3ytwIBfIh-@(MQFlz0Q-mEx0}kCi#5uKTLT`B>Da{6)xLyp$c%Mv(T@E=IUr(o@hgzSBD}f=0#dcR?Nx!_F3x!XMdzOMmT}G=X5ws`9J_$FuR4`{3N#ev{CfsakSD<GK0+8{_6I$SlOZx^xy}wy&(G&AB_7*n;a=3rtI|i-1ioxXuc^awfDqcNw&c3U&WS45KHR=kMadewE0T+atxOu|3`mU$k_f=^%NeVG|*;&q=YRm7ZU6PdHH7+(xx~KVY`eE$rH2{E8xnNw6V)0>Y*E?BkDCHd&=K)EsdTqd}ljXG4bNj?oCy!mt+G%dc5r2sW5$pD=AutO^i5l13-R+7}4-}f@tIi^lG5?`SO=y`TXiL>u&%9}!-5cVTKe>c!hC_dZgZ#FL9z_4}Yi@j}1WJOXLfsRa5wD~KIytp!45Bt1G1+bSAwu)yEZYm)l1mjO?(ebta(84NgFP8Bc6&M)_s{rzSENuTRM&A&ieDU{&V>^O?>_`_i|)16&fMf>|9R3;DWBp@kEJOuRwWnA9W0VVwW&_=<XgsMa5Chwg{64{)=nK{c_U3w)j1_`7h1ey0@Dt@A6H#FzQ1QJ-kvy15Uf#K?Np&B3YZOEEK1u$#0eOe5g;<dCv8f^un8*B2{^Epu!?~dItzK3+h9fHB{8;Iq9<Hv!Z6}M99fO92ijTdzMh1Xe1W_%aXETn9a1=?!N<5g{#G~I6-Xm00vvmYyDj`qw!25s)`QRrie%wlgUHJZOMW4hCSP*%?8NQz)Fr*;N@-g}jsUyU>4j_y2>ug%<%wY;g&M2u&gL@H1)0upiqaA<#|1|pB;Lu05j)6G>GWGkJf~$2(Pxdb8r`_`Yf8b-^_|9GDhcpju?89WhNNp^J=l14e%u-q>ps(qDopj*#j|1s2aqe<$+<fN?z~K5pJ7i1a!%_%9@RADStW1}&zd}C@Bp#v0{UKi#`CQFv^Ax?xs3e~NjEGxB%5Iau+Kt<7<5<Av&vbJ5lxF}74J5G*0Po?((Uf6c~~rvTY{fzWK#q=S3G;wyr2taOoh9<cyUc5XfB@(LVSLt5t@u!CECY_<<dA_oA&W;tJPap;~|GIz$NL({K}?Pjygi+D%@{EJ-;AZg5T!-H7y?;L#7jyKy-uwC>9WgLFJL9IDnlBC!#{JfGGecqUna5*w`Gsb$S&~W8sA4^5(wb^zTW6YR07ms_!esVBQW)JWa-u)1{*D8N{Jq!kZ?|4jiokKRQZb$sdRgS6#2Mc=}AM!lY=h9mnyk=zrwz=4_vZZy!WJD*KwqvuzFa9ZJhVtqxtFtLvZZas(=&Wu6R0srF3ce&(Ad-+B^3q0^RqRjMJF&QKCCwf(cOCNK!hCYO+)`Zl!D!<mj)gYZmL?LZZKUrtXZ%BcRF7ULfe!u_%iBB0xDfhfHEzot!WM3tN#YGgN>ju>^h$5|L+iq~i<am9W#Gu0f3Z`P`bu$a-&hD?>cm+#N-`T-vn@MveQYxxib!)@q=taphnV`+2~1}*h}5XE)LGf615f@`eb7~eAn*EjkXd!7?D5jauFnq2fT)4Vn3J?%b_oEQi59=jgWGmiC5YS61VeW>j=n4coGqwacW*B&7}T^V^fe^_tvs6e%s=1FgviNZsUyTq1tXHAhyU{=B-aY9y5<rC#0IqN+uHk6x?F@vTPl9{o`UDCeCs0jA`{%rTXS7&02Y64kxy4t|AE}ly8aU4p?1jYM%{BK@mK}`!>Hh3*3qUIu8aoFUSCnS=0N7i+2qYC&mPt*LMv;(ED0q*nG^9Szk+g&LUwDB-V-s{gX3=9)XSPX!aYsymTbH<y1iY~vHX$EblAfurtD@NTtbBuJe<@r(Bl||TSMi2Jlo#@aAu0uEq5em02+EQ{<`;aHeuc|~5coiZMA~72c`T#K?e8lO|f<zQQclxG10N)mhKSToB=^E-7bcA|oFk#Bh-%SdtYYW7oh<xT2Mg7*h0n7BR42^Kl84wu>QZ#@47!;ahAW%LztTEih%4ZWvrP6N(3U6Sq(izx93xwyaak|UBPeWH1cD_<xJcclf@k0Y8cqe9vo{_j`k(86=D$nFg_1xWt-qx8MsWy_q8>^UWDXkTKliN_cTnw3u-a6IbW?KcdA`o#(Afn|}20nFecdJh9TZ`s$Hhz`3r}dLKjbvi3<jSqo5HiH*52PzA0BZPcR9v=eo2L)Y0Eht;rRKswS!QYo3c62l(e4Qkrk@zw3!{Unps%C>)Aw1h_!?4m*;Z-Y92tcJ?`{kHqD;QLC}bdt(>V3E-m6p%Ka6*i&=EPVl;gS#tnlshdPy!I6OesbjHBo@xrp%})qxzuB@Ji04l96wgtDMC-~WGK(fu`@i)(mhU{&rpT)jk^Zw6;NEP<|H{$Hj;vh58K8lGA@q-BGB6XF+zLHQ0~ZE&oH(+V2Jn_&ttzK?W@uB|$0Yybd1`40BH?OY7QsQ=`PlafJ_1_kuSOHC`q!d2p`FiXIp^p^Dv1KG=v#{kE(gbidS=pgr4E7L0Yg|_|!ckPq_rECYg1oAON<K9bhY}bU*Aq82qW*I~wC_#ggse@In&@yd`<6i@EgINHGY#-j((SW}pSY>_+1wD^mXFc%Wi<>CRu5zZVUOdro0d?oJAF6yT3muGC2P|Yaz-M|iZhVtG2_K>x{7u7AH@Re2r$t3mL6HnYOscMVRGi0G#{<feE#1@P_9Uo`J-o_t#-=$P5nZey7?nT=qb=k*L%Tn0W|gHEz!0A^Qzn6|5IJH&idmL*9x;p;w!mvxIJ6^fK{;obj7SBIhZ2uLi4lpirmkd6Gr3!zW+pEzt*a7x)C7tg7{^w4>Z>5g!AqO36;ZlD()R`+y$()5DS`hTi!S(BU0_rvLMuj`iBN2e1gmRTm95@&#Y~oR0uPq&!%=%wA*jK1@zS9+%2=SZ@Jo;rVSL-Tsm~lR$eI-&jx~QNH4ZOtDjnSOVI&?-9pkkd1@mTEC#90>dhF}dy|6C0@|ki0dm^D-F~Q}NAig&=ay@{mxBX>UtR#H&f^^NHr6&z*>w*Mn5j^9hTKicvj$m?B11#b!L(Y_s-SRB>W;PCCi_{KsBxJ7B8K&YuQ5Of$E>!_SN-Pk)DmhuynH@U*T{CiAtB`d23wYYp&mKGwt}q)y@|*NLK&`p8uemnZT4|SjPHqR4cOn>qQT@|KU+?T7FK1rc0R#Kz+AyZpNKHN3RqNLF3@kT*D?L!9EKDOeu-wrEk@;wD%vaX#0|f!@Q_2ST&)H#QniOz=P}6qTk%9-cI0%IOBo*-ULC|)0!Czxb?{vqI-%^<XL)cd)DGyGM+dPa2>{_GRRmEWL1&AW@h#)8lkP_`{^vJn`-gb-fQm5LvT5&{873qh6DgeB)oUc<U72{r17+mi~SmH6h=YN$~7*AoDDjrz{obAnr8_IVI<Eu3v7M7+Yuuw^Rs&Q==7ORpM69J%L&udtB;Av-&*k^^GdOpktiQc{e7@MRs(0wWc$tsdYxTy65VG_VZE&(!;PX~=~dK|!btiLx8u_><h1KMXBj1s#Zr^KhRzgJc$t}s_02{z-v4}$)}OgUQ#I55D4$9*Qf*ejV97<y}l)xKh8@1zK(5!?r(eJ(#FnTwx4`ua`NStnJ3&6~O0x;L5Mctw7}VCf;)LttJE%QC4IG<gU83wEbRB<Txqv(LQ@v`w4TyilNl^}S6}TK~g}!SSX<VD@A;<CI;!(i8-IFad)Wbv|J_o*?R2Q>_8$_1c?0?_Qv>!AmoHv==PBO-mxLHXl;&5lY5D^G&zG_p;F@;M2t7FIk=lLpw|^H{{hcyMT@5&C`1r<!<IKs14uhwPpbUatJ<_=uB~ihjTWX^N>nuFKxs6i!?PzqktTYmPFdQ4YLY2rv=3lh|>$WnC6LmgrJXe#R`+URA?Z9r84D`$RIBm5Ti)AC_r|`BFyt=ApNJSwaUB7!KP!_m?HUBD%c6OD)S(`Myl?u$lF1+c);JL1iP8+8r6{#Ro7L+x}}OWn4z==Z>CTnEHjWN6c^~x26+CMU?fM>;?G>dVNIJnC&UGEoyY3XDQ)XBrDp5imNTze%va!NIZ|rF0-}ZiJv_(v{WsH;pmaW`F+Yiyod6>>YiD|3117aSo8igVjRF=qRpR1c<YgQIlb@=T0Q)arG5e81MdtCcJ5FZ)7UGd>zL&lBf_m4Z@l^Wafw`xsF%-I3>W(Y-0|pzp<l3W`<03_K)x}a+?Xmnl5IWnyw86=B7cV|eb_(NtBsz^(0s=B`J)Q4XHQYfzO+BOy2qPuLBXR#sm(%LsR)}D&CdvMv5BiR($$uQ$#D$Ts3+0Q#j`6Q@63FdF@zcPtFf=_2{-!oOrZQ;!Yd%7=5Er%C^q&D(0*IMG`lz~Zlax{^<<-Ag<c>pt2tW^l0KoB5Lji<-E<p7>LqkdC)(16~GP}z|muwhqwN+(S^q^Vp8=)IQs{dzx$@RYubI`>DEckV71$E6=YZ?w!{p27Bsqev+f-pq^PEywD@k)kk9D>1#1zzact1N&I3xj_fh92#cRp4DbF}-_nP>L<0JL;G~8TIA}GJ1c;<$<Cdda$ZH8IPx17gb;{=&`4-@<aCSp~Fc{2oo&7LU0x5F7FPukiKka-~e<4@S@Jrb!Rw2+*oD600NkOC0uv31Vy95zuMaW^A=veWefZb!9420M>5v5FMNanui|J6y57q&Z8k0G+^?Ua6FVqYOHi(KH;ryx5)7DrQxt)}bMT4r!%4p|UEcei6zvJp(A6~%Q=n+<JgU*aPlk2G(NXL}I4GJpT&eUDkq9}3C0${X<egkD8W%QwioFE&*cUU$N3a=;Fu=I%L(DGa`!vv5E{ya8!I<%OP9wY#X5kMInACQo%y6sCpen2_T0+jdk`#793>4{MCl5@SywEeX*Q$Nl0`=8qiVlThWA)ttoW<1edGA*z?ujMCjEyTte~G7S=)j1WhJ)W{Qp_bldeaI<iTh8AOTHy`%WqF+4^R5gV?%wM*FF<Kx43wq5nBl0d1OV#KT!c^E^Wt`^w@m-j@oj}O2CT8UTKjr)0;>EZ6lt-LN-24>|iyazwr`GhS8~i4EqsVl#3Z!bz-QE=IFm}uB4|96WCcE%-a=g{^R7;?9hl)J)520ig(Z#;HGf+;El=3wr+phH&qk&CqyPG3vxvuz99wP7x#HB5B)2B%Usi21zPc*nzQ6sM#1&rrt$$g()|M}Ueby4G54MEb&{FS;<!2LYM=_$Fh(AYZ?^f=;1w?=%mY_hp5sn1vSLS;2h-xHQK29(<c0ytVfKfYWuHX2hvPuiwuScJk-Pe3XwA%_j}!Vpgt`m6Y8e=tZ(QMJHs}ivV?!iDD%}#7kxYC)ex~`zUS;1BxanivVarihkgUE(`kzcm8G`jV_fSLi<^H)apby>J2Ftl5Fv(E_a$1>JZwM_;1{kvfr~ou#^q~d%J0oF$!zw{D)?k%=YbrGhEwwUSK1_CeR9Q0*lP~*V%H-<OfpiEM!<(qH5=}Af*&p6L0i)(UB}4&2E$>z2FNo3W_QF@4y5=kUj!Z|nfNFI9-4dnDVeW4~Xy;cBc3y=rK2?b0ErLt|=9|SsD7l+LX^|la7s63Ora$NU$p|9E7k8iToMN`~sg#vV>v#2$-8S9>V`<U0#gv8V=$g2N9yDu5B3wjv9r=+A(u6HFRQ4n5%m`hd1%qc@E?FUMKqbu4|KVT6;DqEUa`P}*Pqd~;9nHq-0(*o*mwQ1c4(W>YlA1Ysyn~)N%vJceWLH77y(rL=2L<b(OG=s2RHuze6bP?%y24ljwGo~QtW3ZIqW>AtGlBFyK1+u8;v0;-b^T%O-vOex<>?@bA2j<2$ZMW+OgyT`0wu^>)|8}ZiG1ZbFuD*5{0!K536Rqn51XkO7gd#+k;IooR+dHTd!_w#L{h$9$=4n|?U6h1ul~J*aibWT4mE8}3uHAVK*1p_rUZ)FJOhay@Sl0ZBz?Q@J#8&^{XN^w7!+gl#Z)x$ZD*V%kRbd5^y^`fl4W#3D<GfY?j)a+*Xj>UUct}`pg4jW&_E!!Eq`%!0C}P7Z6gEpArBw6QV>XuD>61lxR`O&lsZjv^CQ}NJm@2Bq5Aa*)oP>AcpgPRvE>majCW+09W6%;0~_vz-62Hv$wtaB=iGt|+{=7V*~%Gs`}HTLVR#0+8lsP<BqQb~+0ra0Z4?dzMpjAL(Yl?c3i8POzhN8pbU3^n^FdzTC@H*I7N5jDnymgC2zk`oc}sNV<db7~Js4uTsI)kZ*C?w8xlMD&qLs<eEg&)(q2xf_j(!lQ^uDOifKzQomG|=ss~wjqM;vc9=44YlsRG!<2^2%<7?FYyJg?G5Hp0q>vJ-XS_#%<ky_uRnRk@t8F~t%%TKXl9y4|0C8)eoPDz(Sm{CU*^fI^GoD?<9h;c8o+1y#p?a7q3(I!qR24E#|Q1z<_1OAG3VpCLsz^=M!aTR|HudLhhnzfpU7+lEgCA^?o27jG?_1|1(hjNKGQ!@$UgRlW*R!|KgrcG$)k;6$udxjEt3f6)}%=+-`k?u+aK+E|m^rjun%4NjVDyi|kPs}ciSVd|-b?-&!)Q($t6LR>2R?1R3Tg<zYU3c8tfOug<@L9WUdXeB44PDiTI+Zdf18QD30F63z|R6pkBwyVV{7LN70KI6fJ`->%=a)r%n&`r@3g=~s{(PIFXpB^y}wLc$V=YNG6_^;9+!(4M-14iR@^J;I9OdT{pD0y4a=kg}S(^6N6KG3Wp(|%y-4kGE>zY6c50x)7%XN3Y?XY$}|{K=!W^hbX(@h2lXdM5Dr<g|vu0^AYc%9%4K_F$c4=EWgf*W3gF53{U|vQ=!CD?^^ID@?bmkDT2$^gqb8_3NgMQ6tZYQ{5c&$wk?P=TGM?4b=z}M&iMm?bp4IwX0C&J5^@rapn0Eirtqm?3-{uFTo^Hg_WtQtUN=lfJTe6cHetR3`SDf{uD~jyuzLJCKTBJadsLfr@ZDQ1hcC)f}IR{Ar_vpNe`s>D=+}8c-e!2LEg>8phMbpGe^PoC$T}qJ@3sCk^Q0aYp)XS7}aJ8dPb`KL)L{zr>#a71($Li@;BE-h#Q;DO^V}x4HAqFJlsgp`gr+k%C$xq`$XZt@d)|&6T*|P<_$f!@;z8VU7UC;OjRA}uOlEAYOVYbYi|Ju3B9!}0iFe9*sCCdHZ&qPF1N8Ib9sK!XPY)p-WIPY*|CU(Df(G^qU4BQ#@(^sS@puC-QDKUC|uW#(AjqG=YSg9=j_>Dc21o*9D!P?D1QWMg)@#7i7dUA!E+F6H-%_n;iOlPQeBL4m3E2@FrWT9Un3M(^HW<*G(@CPjam-pbJX6Y&rIxM0OvmE<+Zw5Z@P_DvFm%;k3eSx{9iFg!R|WkEScG8Mz024ag{yIpl6`8Nd=PV>efQ94uL_Wc&-@`q=s6D3dN=KT<bOI=P|4<Y#(B_)IJ_jBqSOFZ;{J98*xhdtdlmGI@d609)yK<{BX*vO3$Zvu4mVjZ#KJ?NHmImi>CF>UDg@f<Fv%v0BX0479IedOb1o3)J^`=fYhiNx+|qjDalku{zPq6Rekq(p#f0=Ndb3^*-?q!Xqlby2_-(ZcbbbzqQyL<96GX((UIOS5~}e;$$xM4P$u!oth$h;FK%KgQg-hW8C#-DhEzX|NobZj*R&@xWEZZ;#ISI!?IF^cR37t$jLk_bHpNhw7Z+MsVYP^B+R=x6=JDHImzkz)(Nf>P*Qq7()P9_=)?$93Lx(~aKA@Roh)(8YeEWKsiKhv^zM#B&OLU7BCn`y1?s1J?$cmJzF}!ean0|vel+Z*>mOhL0Wn43tPECA4^iV~|RI`jWk#V+R<4TETiXPz#Rym_8S|94L0ZZodJveyKQ`IlxhOR(ENlp(lQj7Og)$s%}^|vM-FV7BWg-0F;@kpjb4;yaVL%mxgHiQBpyg-iuhWf<}nn32_poNwjq6LglfHyz`4J>eh0|!)4K>{jFpuz+TAV7cx4jk~n01pZfV8VtIW&<oxT>>%80x*aGKwo&_Aq5&_P$2;nr~&8UHOvDBEC`Un1{OdV00IF(XbBK_&@xa0OfY}|1tb6uJRm^mfyk!?IvAh;0$?~m0SQhpVFC!O5T$EvzWqoc^H3khhNd<o`2$kWIwl!8N`EGoiOBj&OO;Jcedrr|w!?9xifg7`R&sfu5i-``8PW%bk2m6(VOJli8j4SHq~%?==D+u<k%K$Q6%#QMlkmtL_?PnVj7?%qo$1t5luS!z3D0;moz<ccYM3>p%Bp=M$&BXITKUTL&;zKZM6e!h#ziY1Mv_LYys9!prY;`K+BznDlgsHqgpn!^`%x~P_F3K?Qqd`|X1Izr?SoOHQH?s|d4QD2@hWQ7Wh5Uw30B3!A|!Oc>1<|3+Jzrx_#i5mPxGeRJgj@j#Py1*@W<{Drwyth37WDTl$gaHq+`AEy=VPuH&JyjZYE{Cyw#k-wHkHupa%yDC@9N$q770EmsGWkeCPBpAyQ4Wl|_npt!BfUO#RZ0q~x?$UK5-I5jbp44m5nEED+qGNQ*)aGvx_65)+rog{Pp;cQOhGx=Q6?_$8uhYag0Nd5K4eSS5Y1Q6iSEp~#H<Y%L*UI+TvGBd#RpBwm<Y_k;0pfDnc3(ME}T4u27LSt3cq*zQ#{i>I36Gcn@0_0Am>;R99c3gOD}12|#DT2XpUNsg2zD09Zl3=i~5BAH(nIWw#0O+GFA2t7#uiTs1CIw`6VG0{rIH-w%!<*g78ZBe>{QX951ZH$s>l|vz)t>yaVEt6XEh%KhEr7YZoohcC>Ak}&@^?6#wb?ntFX1inW6dmXxpD5Q8y;Llhay4gE&rr%lBt_x|i8Vo<2a-i!Q8#T6E~IMy$)uoFzu)AKD)pe!9cku67s}Xj%HxD2)zf6pRNWG3bf)y`9Iy&W$)EO_mtQMWDb!gxbPOTLYi3D&SK@RsG;B|EBZSD};<%jI6!Acr>X6jFDVA!PJ?LRv?`&w1s8K1GWGU&+x4(zy(2%EFCPe?drKqRn;`?Mr7$XyLaAjs3MW@E!;=C(L-Lgm4k0Wh}PbA6Jzsfg#DUlC}XoI^K4Nn_hV-jiPj+AQV8}sefSbLl1j#p4QbEmEg{XwWwGP8u;oiaVitYbNPU%G9d%mam!nQ;=)w#{S?lM#tqlSyrh`%AjkOtKJtnVg6$O(#_>3YW4uh|p=blnQp-|1IccqHr_Ax3r)~b1M;3W+SYe%EaZXQ&nDuWY2%bJlYV4N;Rc*UJ-c{GIlSOqRlx7%}5Q+j1VUbPs=z<-4xrtPDD9fHOuvUCh^)Hn&}-zhBQL+Iwa~_h3E=d9pkkqbSmdFs|&G2CJE^|;bBm#>V2IST&)~N^;$DAerR`#Tq&BrWc#L}iWR7&E{tou0VAXV3>bzA;-GON$C)vx?g3;$2$vt42&iEpG#bUFC>nwQ6tlzt2tYspAOI?r0YED(W>5-CG*D(wAi<J4dZ{{$WdvfY!p#Ub>?5;PLSsJE79mb0zhE||Dbx|9zHVx<o`6{zb@D3cVGo-DHEMAL5l{5e+bG;6OaG=!1YzCkFw8etq1m+z$KuJ+m%eh;UXI5hosTAy9@zdh8EWaaLlhsKG!((b`WsF(ys1ee0mYa|cBhZf%-Aa~BpSv!&{K&Uq2@`)0Yq-4t_WH5ItApc-NN56x@!My&_2^xc$<@?Sip5VBK<TTlT{(VXa*YZaF)NT7=HiAuNvy=XBS$ftorx2Yme5I4yrLxo;=yrnbzMZPte{<9c0guWw%l^^`31U{QD^e+~)x|7D%puW;EkXT+SjbytJq$I1g{50Y$K=5$h_F;KFbzra|M^FK+ihoTJg~q?rJ(niwD-P6BI*mf6_&PLU`ag<z-wAG!@l+ZnEx=p7Cc8YSygs)s79jnVI1efw(=pcwsdCOEB>=8*e+V?wI_Ps!#_(UVt$h>icf$=x6vZsa314jjy>OOPQ^tp-$bSpcGY(h@A{R@T|(2yhnRu_;%x5^6^4Mo&jUc4L)OM_D49dN@Rx*B-NgDDD{czwN;Pp@yrm<`<?hxway_4AHy#{ek+Y-XJOJw>kqc`zz4%nJZp4(uMa`AlKM}i)q?YDs>Q~5Uy1F?I@%qZ-{iAM&gc~JCX<&GMG_pd{JN}=Pk+EO(XNR>aRp2($(f=I*gKqt~(M)7$oRX#F%r;Zjog|sdW(v70#=FQc$A$yU;g+w*Qfs;@-b<fEIwJkjC?UK~xh2%Jo|W^5L2LKRE}zD8+CeqY8<f*!)A?Gif6XZntHHO}xV;x)TkDq!fJw4=egyz5i$J#;2e}8p7~sphb-(nG*U3eRV5RieALOxL~z((RIJj=kU2RSD1R%RbO<id3@+fxjdPV{^Pc8Zcd<T4?wMmrvm8>LAs~|d`3rYDRmZta^8iZ74aU0cdSs*MLd0?-dM*9l5Q<(%~O<EBK!~o4o1EPY<cx8pEtCdi)zUq#NtJJ-7-OoUiU9cV3(ZsCuo#&G?2YXR<y>NShH$#BKBaQG3+s=4t+QoKR5Rw%?XK?s%umM?~KT@AQGunq<$3_%M(M{i)u?HC5~oP*Z6RX{#2<F{mugqt&Y<Cua|iF_;djjCF97H=FD^vJ3-hMF6l3+u!7=?(fw?F-RNu8NY5Da^^r8r01E&ttozkTNL}q82ebifGGR3m8S9t237EtQssz%L%?04Ao8G~iRi;`{*_4<LB$>DaTc3bqCB&4vVn<t($E@<FI5~3Kai;HZYV6?>Xi$x{bKxw9VEizGvd~-4p~^9P;#utVK0xFwK^{xqzDeyVUBl=*6q|n-nBjw@C0J!-f)#T9+xTlAy!Wiq1Ve)<aR$RT)10V8zMGTH4*}1f{kRgt-6JS)k6`mKIN-E)u=z@c7{H^hC<5^J@%(mF0>w$HHm_ty9sQA&p8R(*Chfuj`bzX<A{Tpar{%LH=tG{Ui&j1CVn`zBP$hLzx=)!^nC&^1dQP3l7gr$JshI}4C~w9#LH799RKgKenX_fdQyWpe5*?*y#8Lw#$bVX7W@oA19-n`H@hoETDZ{d(v;!ZGt>6KpDX=$OAZ4m0TC-T~00tU|T`5{D9wdmrzN)~7TO!5D!Zw9ZGre#gPa0x&f!)esx4lz$2WBHD_7q}5-jpfApxSW~RH#1}SBVx;wb;%qs9bGgi3p=s`OTfC*V6(nzGL(Wh(RRDJyu>khKGPFZw>S&JQP?JJ*c|hbizsZuCMsEz}6{pl>hp^Bc;lsx8X~V2r>@F!kh8g2Li{;3`x-NQ|bBfH+-s9c6}tLp9w#U?*9AT+rc9t(b1Z?07l=~U%M?zu7mQ}_5u2nua!9Uyvn&y;GeTpq4^Z>$MYQ6V-bhN=FKdaeAmcj?K$-gIGRF;1$osaJ|7?$b<&M^P(FhwFCabsSLN#iNXI3o-Z=n-{WkzymXbMk3EB$;xMa)+t&Rck1(ZbLFKyd@9#D$xLLi67i4<Ks050ZdR?xuc<)RZYrEx+Y0F{KGZO*8N=v<DmZB`Nv&PKu8x`51rnQ1X#SCcaott8@_Vi3dNcQlj^CTqb{wnm+lBn3oS8UHb)YAqF#N>jWq0Q4T2{Uz67Uu*$Kx1Ha9)_~C?6DyRfx%p#*a64}Qj3?(*H{sviYQSbbBkF^0!r8CnJ#`QG&k~W$ecHQHsEGxDGAH+$IP;Q+v;fki&0J(f{v|3w^PX}tLCjZ?u#bdNz@Mu`CSZMA$t1fRbd+^e$SMM+pWgO7Yg@fRlDdPymU#NFJjS!eAYTjw3i^A@+?&hWmbLF$R2u`FUoxXpE`0^Yf_Ue^l~Sk!7W61>wZt0n*a+YC=aC(yFa)F!^#n>PlRwIc)HkJPYDO^p_W`>m>Yh^HItw8j9#1zzI4yAr_GCF!?p<qZ-0OsS;o6k7x`w5Dg8FI89dmh^*dy$LqA!~}$s3ykCm5p)b;a7ETq8DLr+0A=9n7IZ35WJ*w#sq;<x$Fl-6&g}_luL@8!+DR8rZ9PxPZFDqjf9r1D4eYZ^&mM+<Dm2#!$kt?j=Gehy#&1>{$`d$M}?+b0#$I;yZ3MiKXNf|3>-T$!Htb;}IPY>TgED%*1S>C<^jgC!^npXn{XUx0N8!BZ=|agI-(c-S`Bvgly?;%KHx-)pz88&mzjYlQp)lSv(o(K(Vq_N)#>hWN_2TglGhVyTm@R3k@bJi$l&=rj&Unf41{OSLl>xd}E#!JUNgnN`^S9g&u;m_k>ycZ1H=(Ls15aL+?mEf<t4%JL)1^I=BE&_&Xzbi~uWn$*V#oF1eNUpI@NDX##N23$TUf0`~+LPLNRRv`~|2+{u7AN}$N}=96uBmYV_jLz%`|#l&2=jOS*QIYJ+^f{^9SqLZ2U!drN64q;j{4pLTry(LG5Jq|R<=>MynwH3Ca-D3@Q{j$d=^AA3aO1`cR6+Ba*;VVk>si)f6Kj19@nl$%~o*|ygK<#Xk6jv(=Ns7@JLJwY_f+SCj?@pNVkc^r$3QL}P#6htECJt{mHHJ)-I{>wB$(F4lU3P1zBT#U@vXN>JasnM4cWyYiw}2<nJqKoxtJ-(h-J#dCC(;>3fy^=V{*8nJv)Jsnv&?3?RaAS;5rpbl(%B~Lp|R=v0fObOwr$S6x?LRbo4p_HkWwkE^Hz8li;JU}f59!;d^(Zry)DK;0MKf;_1!`yx9Ds~$e^6^2yNkV1}~E(IcD%tY4)R4ddfI`h{GI+RF;H_P`rxeJgob6`3F3j5@h>`qUe6_P!vuzCxZ$Rt6@*d)NH#-6=_O2!I<An4e;!u_I_prWRtnL9EkO6=J;2a6<Ewdo^|}Gg6>ni-sEflN0yqA5Z<XbE91fF5V^_ACA9Hf{#NcIl{9*_tY)k+kr3-dR32Q!xIuL3D=qx8LL4)q$dJ+-eBLAzO1?ge9WDxDsnjGGF{Lf4Oh)xQ{F3Iot)=DT29(T#_cx4ahwT;9wB{O~Y;bdipwwnKCa&O?+QEj-1r--RQC8k*aM!lqba6cmwqrnj0XJ>fep21<G=oETm3y%UF4?akt;C6lFFpa0!upDR(Js5YN77CUeTLTR{DzkBEqGZUm|#dtjFS;o4{IqROAKV;Tr4vdRD|Y=S^Sd5HKqV|d{#6Q2!WtJ=5EHEbvcRGWF_}RjaPT`b84#LZMZz1hU%sA`cmS^ndJ%`LB)<*4;8V<h8Z%=I@XIJ$8qH4Ac2ho&a3vaWgD;d>LM|D@blbyyKQkaR+n59?B+)>MK))+b08*I$IGSw)ZGAccnV<B|5#R;5@pU>Wp@+T9Mo;GXGKuI1Ad=#l!h(yknn|m@kA3_$N{xaacLNjB)Bio86||-ralpY)acH6O8NwD?`S2jY%?IT^v;<<<yN4800T2Zy^GE`?%xWnz>`T~tJVjVTcqsp%@`^S>yMkzf2lvxeeduoF848WzVsXk2|{fZM-8uPi#8TyYO0a*R?^ND1rhy&BQ1-4j0$(3yzspxRA*~urMR6!p__pfHt;yzr|gdjO&`CxNel{LX}Bd$itl8_+tF3ya+3hyB~lkc#R~ivvB8VCQQZ)@J>PQsgYx@@^s51E@+S^=t#%ZM`%CoG?5VJ_5ZfZ05<5j;f{T=e(U~^39n2ZK_e+pSQTxvHXP@Y6TT?T=+aoz^tLGEPYHDs1Qc%!aibU6Co6n)`RTWQyrICtDt?<{E{WrLSMc_SZNR@q>s<b-CXB@lKI=fEEHA?lXJ7E>TQ<Cw&`3OOO*7}JXDHYyGl>1f0Zv$kZD33re?rcdGjw|}#QockO2K^{plY2n_t~yRoVQ0hXbk6CHAEgpam~U<@(YLT?J;7Aqlk%M+7==+qKm<G!A+oD`fuKA+v^=?66lN~r76p~teLk*jDg3OTE_;b-2l|Uu<|@%zh}>>mg=hcjW5B3XHh&-vSw2yMrW&v#HrhVcA6&;!#Zsh-B%5Y&O#<>_RuCWe(E3soj3+RgO!yiWwx3MIW_vB1M1Ul9@+Bg9IuIp2uI+AxHTy>^v8ap>q#&0R9H{t4ChJY6RA6H@6Z%GDj^i+txH3DVr-^RqtA$<afvZyZNC}0r>zX_)?Tz~`+RhWQBfs{+OB}DPf_QqMeNgfTF?73CTUV&2$XSK>*;jl=z-)>&XO~ltWKDmNWprNxsCm2`cuMEa3-!1-<##&z{Sz|^pLL?Oez+EjXM1%D=*4FQ+qLjPn^iyY1wQ*~2PzP?(boO-ukhsf1Z|h(w32Ja`Px3MaC@u5(2#6p*$OAw*pNV4Eg!n5Lfox|>YeZm+{~yp1rbw~y{*J)J?@0#*5u!Ies2WC^%XW=*eL2BmY|WiM!(mL;gZp8x@dh!N|^s@+*xe+dC}e8=I)a~X2WH+9qyi;D9!a@l`0zWfsq!|A}$hvcFh^JUlW#m((wOK>iFk7hWmhTvBMgv0tiX#tNlh0NC?4>Xmm~sX}^VHm=Vbp9aV{=?geIBvd7{^C7T%mlqK=-;40@k=i-^lGIP?^We3n-01$DkB26NNL6smGcSVS=KCQ7^AEnLi_QsDM@8d{Q7Wcn;8{91o3tUEIH`HBrX4!AWl4woLI?I>kh!h4CfE7wBYP{-dO{;6-BZFH6(@YF{wzm#wC@y;lc}vl?S#8xHFQ=V1H!$Ge>obal6m``Ix5k%Y14&t*i;`8U>p8?nUKW6Jm!fr~$DQ*6Z~~y}t(soF1p`>$kAB)DRZezCU}Ijw&``H|D{GZFL8uF^qJ<J837htO?e?e&^@iaHRD2*bnr@7iRf)E06&X!wK5eJDTu8_BJyzQ)%v1oB3F+}++A2?X5+&B^H|``3Xj?03AK`w#wv9KWM0B+N>oS-z(e(-)MI@JhghH8zCw}*3=v2crfH~}!YqwV#>j~F*{rp}acKPo_kZPSi!Ty`D7WUWpgSfjjOn32)CdmlDy2)ZBj*smZ%Kj>gDOn?Y&N!cEd8QnlvE#Jg71K_@U=c!D{!{H-0PNR=efcEV4qVC8qxMG1HO^wn{z9{j{5I%L5H2_h8my0`8G0rac!a?24Dcp?aMJb{KvG4eG;b!)kN5>Eqc#y0o>33k+FsFbZRVR5Gc6AE=|LjaB8)_T8k4sdMpmA7S{t6GJ$5OC<iqBV%8mh-K?D*~OCHDhR@CYL0$<HUOoW&o6iHo=3CEq{Y)wN|wvQSeM_s<aUS3#W&WG<0B6Jkhojo}v9C&eJp{}Mzj^FSN110Z)yIlEm5fV@q5lDjlF;0olRQ@-gpD1Pdd4yS_6m#vN;V<96^{*2WwN}+timHC1<CAaLLcJr%)Jtzfs;FP^{fX4xj-D`>L@hdPSjvAxW&YY<c$0+U&C`^(BFg&o!q{O_K%)&&4T+Gk>K7%{D-u%er&qxPQ~<_Tg<&7cBvXfV%CV57_c+aIyUkoTW<A%Mp24YQ-HxDS?F>^zhFZh^Ur{mSTzgiGzz*<0HuVi?DI>sE$1Gp3!gbXxlZlc0&KHFE!BR?(==v?(irzckAY8OgDvY4MSZ^rILFW`EAP$1ODJo*-B)3C~vtV-EMn7{n;-DdwDB$a&HmFRye2L6kOV4}|d<<42tT_7y&8ytZytzd$iU<abu{)*c=<z}i2gIOv2G-gUm7_jxYN;_agOk)2l;PeTOM{Nr7FK^sSxzaL7+vv0>8ilt+CKmRc*Y2He(`K*K0s~<Bc$7E5tm+HV{wYU6!xxb7f|00csqe9GCjly`J13*^r>lPS~m*eXuhAUndP=C#VFiTl-OoT?oqi?0ntGU?Jvu=DLzFVvv!C8#2)|3Fn?U4fxJ6;?XXR6pRLFB5(0*n-u9iN4hDi^*$4TuwJm4`Dw)dwbTCsBp^0n^?$JRsPp;5qX^jGFG%mF@>B)3u1U|4|McyGzND3gq+u<`c!H5NmTm1VZPDwP>^4JTZ?b9JZV58_03NY^QNP$<(r;VBnO~kY3zPv!lT4_cIU%f%dx9^(k@m+bm<BHtC#D=EW*8VI<_*R=`7x4nZH^nsmr-?ws?y6~#^@5`JzH|?eie|ltLkk|3C&)PK6_Q;LK;u-U&6U|kt4tR~(pAG+CzK|Z))*}><8mmqLXE9?Pri#^6Nbp=V=5@lb#}-mx6tsGq&fxm4zXNtA>w;nCCsH+w*qHPPO`w~R8R8mNXV}#6J$ZhB)zYH_SPR680E>LFl!@O3_9wXiE$*)FR~`ggIH6zy&CV%8Ut#3`)2P&kyP!i19KSqiH~yOF+gZARfbG4ZnU2)hIax#_tdtQ76mCD<d+1^$rFZm+@Iyku)=24ql7F?yHw=g?uTjr$7Tcx(8Ln?5u}m?pFxvYfa-#56mkQ&5_X~zKHt{DaWA14&_0aWl|u^Zp_@5SFWPIy&T@78A(<oSThvLB69C-xc0;*1_SgRc%(e^F*`Elr26r8jyw#@%oRZ*zn21jO^n8NZ_`rr6_hdYZUd#QJIfECsa>k4;VECdSFE6Z_q~w4vd=SEvFO05fr)ANF-N(?dr|5ZwhJ<h&v5mWu>AmY5bK_LTc`s_JzZgMSx5*h-cmA$G9KSy_VlsK<MIC5r<o`|=gC?J8{yT9I3Y|>_LWW8pBdZJ7m0g;mWn?5m4s?P5t9~pF;{f3R-T>nedD5C~w+MfkD6Y2c#lCZdOmK>^!48&{>x=R0mbrbCW~5dWiD){Dh?B0UQbi<@qOM$F$D~B=`b<%MHX`@5U87Z0Xl7Czg<c$AAeXckZCJk<^5+(j>GFbVB-%DpoJTfEICB(|5VK^eJeC7ve_MS?^m;ZP@$g+c_Oy^gejHEfKnvL&+DsuXwUzmcNJ=+}!YfbbCRMz6s<N<*GzZ~(KxyyDY|1r-G$edY5hQG9=WzO2SN|nQ==HLTEVChIaoS%QZ-XoG2isxZsSnjOGj7>LyH3S2(W)NW1Fus}`DA;fIP!s`DQ@hFkTX4No6Qa>&VALD=5vC=!EsKE2#H?vZdgBFBShD#gtBg`LWimjr$xQXso$pQVV#z&JP)hsA&qjBh<D2BqXVP5&L{Fgt(h`3L!^kvi{{E_!hSZQ;2k)%50P4t$td5@usT&9Jr=q=6EotZFFibt%VjJ`#0<9=gGi*8DGO=mOP7tfNRcXrkfxjU6s|IDCi+!R$tNq{lBtt%=_ApqBwSAv9LI>TQFL=^om0QoFWx=*n{vw|nWBnMNtiZ{a5IuU=#SI23MrY&TpA&6KSMn|B0bgW>+<?Zsvf6wBKdn7(b%S$7bTH<YGQO;IMk-mWtzNZ8XA*me5shl?AALp)2nDk#uOEqOgZc-)ytD7IFvX$S6R36m`G2wsLAB$rYxD#J#Nhi`BD_J7;#@yOk17LkX5B#zETmDNFvW8lhU#~232`7_hf{YA!}qp>U^jamrAD9c0*zr#Wbp1kHZXGG$niIQK`~A-F&7>!m(#6uem(N&xk#&V;(db<$kO)9VZmB88oe4I={L^?Ycg5#C*jv5>a*H8L6^Iohdf_boAr_H<e6eap@cM&a|dM{YH#cg#XyEJ~)*0A|HP&&oJn;s_@f?D?aYKsYi;ID&h$l#Z!T*X698tMpU%@<*HIeEGIH!r{yDKOkys^Ss7(XYeu5oC}qx+#QD|v*Hdx)BA?x(x<4#UxLsFQSh&v2b?82GnR<y7ndFzM%1OS8;Tkd)DO$@>n;I!r;#C{OVM3M%+Zx7+NVQGs4F|gF<WuXZ#rUNS$#CBKbc#Z>A_=auQ+bVUrsh*p7t13tJe7UFu!T_%nKAWKwG?xHL{x8$J7c2QhAEQJ*p<Unkt7?21*|i6qq!e*g$W=)3?xKBNgT+UnxqG`E4Mfi<v+JY$@a5{RxPM+mMB~-)rwmNx>i0@Rvs@W#M#*PJCncUl*KnlrC8%eDH1nRBzP>H$aHUpIS8(hyM;n@PzCr7v2b*P$xSWRp`^cws=<1M%iC1>eO}?3Bjg36bJxSMKRFEv8re^6xYx{GMj>;O8Mnd=6oCHnnX_e)_cgP-V)Sg`fmMdMO)d|2mO;_s`Jq4<U1y!QfO(V-+&gP4G?wWE(FH<7dIh6D%~T!G9_nokAGM*9S_(TYA&l5i;f%<LIBd?WN`C25kT3v6h7yW{`Fkxx@gmlkp|Jq4({LuR2GJ}&8zumiO0kz?wov|k2p*B+5XDp`BI!TCthT?$LWhyZ@lrAI!Opf=B!|#7_dG#5ye&T+qnK%mQbJZcod<<t-k^0$khDTLT@yZ%E?Op1L1~)a3o%?VW<+RD)7P(EYr^Z>1hiq7XoIyjc6%=pgfF_zJI-9Op}c3{Qc?yh92g1UuG`SL1S(F%X)Ze|sY__j?wv+AKIGxDCV*mFrKRHt%->ENg(l}-qYg9VE1{!C@G@`8B*sLa_sTV4Nb)*6RsZQLBWN5NE6zjMs+Pcmxpn5>%>PXssCq^@7@>2c#)i4LtAJ;lTWzxkcTjCTxgV-g&M*Eb(oDZ5s}a91l|&ZsXiev&?Nb7gJ!+|Cr6;DK)c&z*{nyT_YBc|v=%9Fyo(nYXvv(6M9akBD1+ipB@7+>Y31^;Pt%I3v$J+`HygyGKMM`(>xEaF`U-RfqFBRL+uH$_2<wf!N3Odm8k(1+QM3Q{cn6S%|gWbX2^nz`C=!k2VpNwuBg4)}=61sYsM0F6AkxpN+x5DcC^j-7gH!4w9;CZL6{NXpk(M_BlvYDM?1*vmnDy^X!ZPdb0L#cP5kHpt~QbCC3{W$|W?{hgx%j5G;&E%+t<~l_vE0CYO5*mncJ_B-zR~dxD@-v2tjunVID_J3{h^m4A9leVkh0}i^5E2bMRO3n<+~WD8S3s4HO3D;z;F>w$d8bqxESMLdBDPiL3BVv$reP@baF;ARbh1&-o~3ZPHLeDMr7Lf%T#b>r85%ugb)Gkwpi_#-pOY($Mmx?jIaTNoFd08*@yQOVJG$f5xUvhf5OYgGSAPZrAS)=HN?|QLo&~6#vR<Da73`zNL57=!pYp#IVHkb@lp2Xp>||6x+>{a^-m6`jtP7f(DWLI%B^aLEKwprd@#6eEHIe4*!?86t{(6;>1L9qo7Ud&BTrlWAo(IQaLDKN~)OQ<OLQBly7C;5xHu33li@V7s;g-yW;+s<e2JpHvf#8HF#EX!a!jC059fR73YNt-VC@{EV0M>@}48MLhRkdecGwT38Kx6A`v?&T+f<uxZj0hl-H0Xr9vFOiMZC!#N&l)hwHQVj~b$mtL`2tfRxDuu^Df=I~F4<7?TMUb1RnFeF6!n+J&s~yG@rPjeWA;hl5X!wMDR&@YPB*;gLzj9JV{{>2>I()9QGMi=?n%nnZIFWw?A)33dpA)B#9-q@uebXZ&lB{@k_@}F#D<ieRfT0zF!)52l2pY!?^-+o>odnP#90OcAavUnJdErUaq5G&DmLj==0PKRF);6VxWKAI+N*f_(IO_E(JwI!-hrmV<BamhVj}m04Txe8Nc$^2hn(Onf6wTFMswpA7*h-rjRqQ&p_YAu`hpIxew?<Asv??v>^g@4^`8W2Q=mJ#{e?L%mjBZkU5K`R`ROeMe_PkN4Vf+HL%b_|T5^Q3Q@cHn--n}0SKEA7bjj%fcXy8*X^76BU9K}mSd)RQ5bl)Ffp2UskcdM@<ha)14In{TUWh|Nme0N+_p{X)f}-i+C5QzFK&pUA#SSE?)jrg_W>&?~u}Ih|;~54zZ|exuYpwPx5))sL8e3_?*&ic1DRro|ZPb!S6S1QWKBXyv!6<;AdNYc<Kn9wqY<)pTM6`+fexS_ksU#8`2`m^eHY4mFmaqU+C`zk|A0`{m_%0hS5!yB_1!k?rN1S>D^51DagmdnbG=O1x4l(wLf3ZYyO6Q<)Iq%>w`~EJkMNlcb81<dV;etd39ur}NkrK?J*|&z0eC9S_O*Fr&#1I(WP#4Wu4RqM@!n~ci=#wX6ZibKM4P5zRBmo6Or93Ed+NHgCYqVeW91`?5lqMRu$IU=MUCcb2>#rZ7&JReoyZo;XMClJG6c>abTvwxG**x|3()2>p45QV{$8oqYcl$Mo$ionEfM)%SxeatXf)*p$^q@w%xcu#621TG*-C(Z1)+6sm8_^7GNEQ5_pr5o5ESQs;G$<I!NWpf*67>MxW&Xpq<DIJzHwt3DyuS?@aw#)?_D(Qq^4<c>c=PYUUF6k6I0kRnEUiaCiE2(YSud)&NmUyls-9FeVf0S!WNI#>_W?8ma=>79x1gA@7^Cypsa8UMdQ*jxXc=)DN*SO3`Y8Tx;W6ZQ1*u?w3kJ!4<Ge#Q!nGYVdG{m8(@?*W;_&~<_dZvP;(^lm(<Jd$*~9Lz-VYIv6AIag2Q`t`Q|gblGR9>ADQmQ1%*SOQOjYGvDTfT8>zX<^F)B75Iux9%ry2GjN9B!rxY3uZd@-=23%7KKFT59CDZO;hlF~@pJ*>LZixaMcEPFvWF9E9frAN9{QzkRF+(3U}ONYdDLK$losEh%oaf0akW}nCDdM{|3;-gm|2R4icO-~sK$@)0f9j?(l0}nwvTlW_qFhxXYR8E$8+3_^b@~h!F{x~B=ib%H^c(PUjH&Rs8DQoPBq*PhZIz}txOYtfX<HwYYjzVso$1V8r;Hk}!6>r#l$FP$yVx6TUFx~=Jk!I&iL2BK1v9FdEta106rw`Yi`MXPH-!)m>)^u$TE*~XwFrvN0`H|7ojK<s{M~&CMY`l|i-)@(v#I%#@W&sxL+eYU|g!}+;x8)LrMTc^pH)m~^eUV){@E@ixh;$*=>GLsLi9YI-pQ2%PmiHcYA#aJ{r7?ueTt*~#Du{pc9@rRNcPY{*(gzq1WB^>5O9rHm8w%94Q?LjyA!+#hV1aV26ibt8HuC;D7d9@o=j{DcEQ>rn_3_OSh-;6j?MRTLv&yefdeYyrw$2ODn;!=5eDY+i(bV8D6&#L;PyjGwu}oWQy!vVVtFjsi;%|%v;Tx_5m8c+Lr<ltF1%1MDioHxJ^dXD&T}McZxLWgt3l)mDg!MsocULhdqt|$(Tjuc3U`#N6N*F>~A*!yYP!rA4Wiz4VMK$kc?XzWokA<~nyjP<~JNgbt)%a@im0BaLYOZjU4owie5)z2CH?7ZcC{pdHav2jP|7_ZZ<`D(<(E(?4g(N7+g8#Ajd*>a&2bWk0&SV`YC}K3(Nj4#Q=PeA)L9m*s9cL!{FBvdR423_0Va`6hRCG2mHq@O&fp9;K>)JUTD3oegqxak#Zm91Eb|xB9&V+(#ZUFDS$_Blpw`-NB@dOuYb1_-CPD}U_bL=-XXY=Q4nx#dy%fR9Vdvt3t708ThOHmR~q^&TzUuFoyyO^vc{s!}of7e71gV?qobz|Doel#qNpBq4%5tG~tHffH#Je<zm_hwJ=OL?{e0Qo~H=QcO7TAK@&U&#FxlNK#pp%8}^HH`s_fAFpkM&JF-J3n#sC4D8j?!9s)bm&%c&rs7a`q-o{gXETbkc?$@$8XF*?G+xwX^@K=%xcA+*SA9r*W;JlWgc66syGZbAm&veUmaMXm0y|btozCq#D5jpOMJlp1dJ6dS&fD5(%I3GZpVquYB35(R$S0MP@O>-&LIesvbq%n*75a9+KI@<GqR0w+`y9!!s7_ACwaAM^vjZ`tMGw6meJ5cjaSJBy7|ficq%L|l4%Kn@(I0p5MH&*f<uD+*LGd_Hj6V5mJ#}Asj*Tg8UcD!o^&aYL0LN<_sZsl#gEIdyJ~G~TnD0G-~k}qtD|sO%E!b_0(YOw$XE>;@rgRB*l7EJN{}^r_$=~Ff{Idy7U?OpM4W>{$*ssP*^I@(MBO`Dq&NC87B$@l>#LGWV&;!|0F-P>zug$jy)=K*3MBPVyi4yx;wh%C?{`UjJJ3+UFR!+6$c~BX=4Th}0F*RRUW>)=A4#?tKV$~cevcK9o~f~_*r8kHqKk64ZLz{?(0R3Mt1jsj*iT+bB!>to<b(lU@a&_qRxDfpNoo@InyW*9*Sb<{-obkT>k)ZfEKP5(fG{~W0@xo0Lv@Uu1G*!TGe!VU<8-O&7eS>~hoD;6Kco(I?>#^r4ZfjXYLW$Z5caV@T?J^4n2YEyKor}|5NA$<Rw<=SNv5PPW!hWXKqysJ6@{7*?E)kNJp=nodd=_qmPLyD&Hcab?cVdUjnnFkj?SO!=Q`p6B0^-UUUP1K+ewGaE}_a(`Rd-kyU@XjQHgTlhr-vcv18cxj?X!C{|8;u)|IbY^*L0=ckEz44$Q=|#GrD3xWEA-f(DfdhzSv&(PU0HJ#Q7PY>2SUwf^rRg2B&?YW0e&rIJ>p>;AT@s~x}dW5&Rte7O7az1MEz^N$bl-7PRWEY@0=rU+kb8NM<2&*OT>e!ac?y$73nmft0LWY(-3Z`~R0I_!?^E-qZipUCiG!)2EI_`SY;uj|{o>$!Hzoqp7{;go=&(P%VLr5;~)BsSa~+l`IBXNeZf1r9B3R)ixJEbk~dO~GLlFp%a(A&tVYl&{787@@<DZQsV|J16~<<>Qy*7jBUhV`P_Brh*<jm;4;Q_DH6RzVJcsUdK$Ii=dWWFH`znbRA)@hzHp{cC$%jtR~@rLIPU8&D`wYKKLB{ZN;%*xQi4Z@?jqOJ8eF(b?2PVyFnq#;^EyUvtv4thVNLFhMF0sX304<4-KmN+SK6N&0Q}T`8o1JhVR(9%XQ1_uKT%&2mm6_eXq#mu3OzLiroIK43StET47iuv|5+w!qeK2*2UwBIF_2*R?Fv2a>uOhma*%dhqvBmeJvONy2jH+EuOit<R6o&`?W;Nt@?T!#@Rp(vynKWFkZ^@$p&K~l2$h8W5aB)ep4FeKdx)}`d<C@b9S{rH6k=LG%i?KH%r<HbOCV`vd<?44Bo-#u_Yh?5{V1tb1x;-h;#2b=;BL`QG!Z<J{J~LMJ0lR%L^DSBn2y8<tdhpY|0)TiKweSJQ5$=R#g`f4I&i!%XjkqHhe3c-0${&e-O4y*w0(~laAdtx^IpfzkOv(=s3!MQgZV@^Sg{rK74Y${Uc;|@Sk(UA9Ixc9{i8*zghbClP<ZR<o}m1@;mpF{SZEs9{;`P?~l;=#rPceODMY?+}94fBNzhh!qF&ZsyrU8GMY)l(WQ}S*o2djWS9lrH!F=+nT$3p4(()^gE@JkSg2%_B3ad@(hbFjCx|=A=Ci7w#V~!;f&%(bIvr5xHlGo4N<5H=A3^G5H+HBAwNYW?HOa#|uO%1ElkwcPni<-=_Vyt}2>tfKKKS-!U0B0TD4rll1cR~JY@z_H75z?)L@En3AaX_%R@e2dF$ce;DVpz@vu@r&NlPNe$*FVDLX2e~ZDbr}Aek5p$`s96f#S2G$NESFjXXp$pe&sZWzh|e2^))Ednv?Yr^Sh+p4j>(@ur+;HO-tItI;ZG^G0XKh1E@ixGIY3BZUFh0U{9u0T2bK9w-JF99+E96?a0=2NcTMK!eulbUKhu2bvKME5ck)nZlThY7|8TVPIrr=vr&NR+n~Z6kQZ*R`?`9GxTBeEpm9Eh%kT%hYO|Dg30;ym;mv>9U>&P>)jylZ2*?UP!>*9vD(ug-C0ornLH{;fCEL8fo$WMVX@Q5Qr*wRREnA5)^^<9TLi+2-oJy((lxJV{b%UyIKqf7C@{F;Hk6_cB;($0t03xPr-SZzK04FWAFExg@~Yq(HKzr04#0IZibBGg{?IwbCD|QZnC9l_?(bh^)aWl)zgy#5=$>=z?jL;ZJTk}lE&FBUmg^+s*Rkb8_s_kB+a5o@=Wm(KrO5woeeQaDIrN4eecS!xIP*J}7c@)|05a>oe&6k)lg%E1v1vR0ZSPw7BV4eG)`kTS+xKlRT-JAXl6xU+jzB?v$L?hpw<Y9f*Os5;bx!U^2p|88^2zt;&Jwoy)7<VKZ1O$m<kL?FJ9N%T*Ap^`ME)Db-HrS5#Rmx#m1vKU+o#ehx_LW<y#7_I(^*w@(U`}iBX!zFXK`byZ8Us?(niJec8<;$)aU#9;>`@j1`foD5;N%I+<vP*s88y4Klr@eT5P#PbvhuOj<y!M*73T+J|v9;inUzhGTJpueq^wf5q)@f!wb`Dt{_r|-OqK?j11*S8jPdsBn#xVU}Gs-Yc1yP?S6j!u{kQ=bEfUEof~KGP7*~Emy;DSW)S(32KIP+_G8R>qOqyeRb=6Cma3B~d3tVvDVsWar6S0#)U~cJSTdlMLA8d#%r{xoKc1>dC8?$bqZDL{vf?+UmK7PduBA><s8`Fi5GZl|-ejFc(ge9=xkG%eNyKvB8I@r#SuD2rjrsMp#7P>vxlh!Lgvvm;y-DVnOO~ef9Z6Q@x=t59Yjl$3i5V5&W82QGs(8~n>AocIldP0f%w1||S2DMpE{3H{smxYHYnyihRZJtps*DEa!g_tIjFlr#lE$aZRV%7e-KM6aNyD$6wHx20(8r^@P||3aJUCjK9F<Na*VwEc^Ep+!uNJOyQ$zK$;^3In<uWr^u&~ZSTa~C$E>T8;Nl2^>Wu22T>#Cc0E8Re=<5|d(H}PC9&YMld)YDPH)^V)QrGY-X3nz0WPu+)Mc63yHM9upl_wM`8>_C!L7|Vl4scc0=LiDfA4ok(Hi>d2SOR|!eB*TP*!BNgyyR9A%<7`jMts9;TgL$-?I@5E}PP@JqZKTcG%nE6Pev`SuVbNvTxl+yx18_DhEFhlCXX;wG%_Q*Iv>-Qe+<9{nZ|L^eq9p5>n@BW_(=by*)X^{uW5HWHCYhEyrjZ&flV*|@oS`s##jK0@uuuxx`PoXNnG{87*7ipbiK5Jjs|HcLb$&k8<TuwfThU{aiZB`mL+3P2kcd_6V)5!lrBme53KofJ(P+}8&2%kY4VP7+R5bR~672CXXWCAybSe_i)U1ZgMS?w(J9BPFCx!`Y!UWYd#h$<_DmF0<g~N&%^HeI+nhur?HlRR3f@D=3xYKAnl*8RY4h|?BI&HCrgX&U~gbOyHu&NUDf{%VMNZd`DIm~0hVI7M|quIC`rzo0Km8Y^UnM~z<Ue>C3D3tCnPo-0l80$C<rWG^;OC}D6g+`+mnoI_&P%4rNYgUy>g$2Z8!C3dSl{Tv^mP!kXLq&6W1<~|~JxLSAVZp(n77huAVrT_IX&7_PXaS>jAByqO#gQxy#-W*+;aJWzJ)WhBTvZjA!zzr%g=*?FF|m<MIKZI1Z!$44ae-7@X+<YRm8WJ&BS1j|QlOBgBX|!X(b+;B;QJ)d2!x;n4Wbx;KvV>?6KU8HLIxrUpkEjr!b^x4;Un092lV=-!vh8-I)3l~;W=*yk9Y{M10R))>H?ynKZK2V5B(lU$^zjWd@n*ga179Z#^VUl{Xnq6QGsxF=m;m_!;20wqBHPRO6d?GgvUS{4u@GJn&&=n3-Q(=tYg4N#E$E*OMw?3JO&Sh-~kxGnBWAFtpMbe9XiMdA}Tw={Q(FE6gpcV{sdUs?`iin(_t8DPBI+{Guw!yhtodqLlJAGDn&8sZAz6#N7Fzwnrdl7M1dAJ$+aXhH>_RPjKRbTw;)5HY!wq}PVHlRRxx>FJXynv^dY99YLw+oDcX%yEkdgnQN6e6yQU@qY2#E_%YjBX48Lp4W#d+@NCd;wBqX-NP|Q|9$HW|b@X4QmcjWeNeNF-&3S6K;^HZr*TBXvCi;Jp$czC9S1t(qVl2RY)63q;eW-{{vQJ^MSC^AAv^|BxknNa5<+ZURFzn9<p&XC4co%-}aC!mf)_qW~{s=2Xgt4TGga>#vbGz41v!SJ?0NuTQ(MR<rzj}r|jKo^`hS}tOj9iLbCSKuI3*nmBt5P$&$Z~y^7mPR7cbR8YuTtjC4yqDKncU0WZ%s?6Mh$Z5Gr_bB%_D_^g8$lH)D$U-u=#U0|yknEHJ;?3r?)<%Z^0IYt<H$)Sc-!>sJ*~(NCseCEmvlaJLgKEr3nlvc6uRSgZA}OLGE?soaoRyYo~p`BA+ykobXT-CqIk&UP}Zx+0P+0!T|ukZh!)_ERX(~8DHmzM0&G}Jnf61e=rs46V-Ke8PqR`ZCz{tZ?;F3ha9tE9O?`B^Tr|@;gQz8gg<?~|-<WAIMWR7rT{k(VY$cJqXn8&$tyC)BbHdgxoE?_TN29r1p^s;N=*MMFjq>Djxlk}5ESiwmWKj*wbAdKG90Oz0d8nIpZf>H6fjAG3r-MO@X*D|+rr9mIT#!5$q|St$0iwFGCvUPmlSw)ob15WA%~N|cH5X8dlAAQ4j0`AauGp}=VPPtkry_UPE74*f9j_}D$g0dKk&KBVNuzY^S1i@FkS(We1*k!&Bv(qh697RF0P|1)ARds30|I$C8caeU&cl7wfrr#hjm1d>rHDWUL=?>+qKqR37yy8QK)?V1+oB{{rQJ`oP0}`oR*e!&&3%?C937&Ep6~G=1x*~K5-|(ah%kb?v42PNd`kM%jKbuvoRr~yGmnfh*N&zB_46(M@=Hw3$RjNGH@i`Xt+~h!ZbKbPoqa+IpCI9#10`I-G;kM0)CH-}6>M~Q-83TO+$E!06<e%#m6qxo>-qGRp2Wip*Xt!y%VWQpwp*u31ZO``W0oj3dI&i)(Q~tTfkI;e8tB?!PS>}c`&v1(`F%$SC?^t~H7u?+bPUbpJR$OoO)|oLU6UNt9J^^#-4mcrzt2E@4$biXW**a#LW72In-1Fp8p_lX@QK-{X(^M7VQdQRkIjWtx^AaogtO>AqYYxa1meh8<_gi~q>E>?M#h9`qS$0#)rb#eH_}P0kHuyIX8A*$liYX>q$i*WXxI*puzx-&GRLEz$QeE)rs7^=p<=emdoPiIwMMm1ntY;c!6I9jzLI%eY$lFz|I{IuI3FdllBf!8ORt?_e09-EYy66P6G7$@oO3FFl1V_oJ3)4};mF+Qh^+mrHFom^ML1hjUOh0mDKO1>3Q=1kOb8ce?g5dOrCu0t34z={fKicJE*;DhQ)KJ-p)ppZrhM3rOj_IC;;-(18cG@`V4kZ-a5^V{oe*ffh)1xv($$Cw)1=65J~(<;55_wkE)w~CLR<Pl!}J2DKx#rcpas0s(+;?%Cx^ox$jwj!i+VQADTa1}3@VEI2=P&9G&G_iH%|@V3xU>QFp<yG*Y74zfH;1kFM%9FyVZa*aXxBJ826#~wQE}17;bP*Xq=<HiTr_D3c^x1h-q`t&sR^eH>p|wNLNfeMP@MjE^l=G#i|@Mu={+7%zYp-(&}Oqqz6XkFJ36U*}ihR-f7s<+zOB`C5b>_!;gMqp<BST`(e+jaVvKv_zg2}gbeq{14QZ77la;4368=Voe@jCb2N7;AW9os08`Eix0d@xXK@WH$dr^Rii^X#Rw-FbH|>rd%<e979<9j<<};pJ2voal{Ek5Rzilue0%H7(wQfF?rigL8{ZCKJJfB_Jo<goJ$2m#8ws1j94P?w4jkm(U@l*}`&a4_bV66Dqj_jczKV!yCDlQ@CjBq_DoI@WD&#ULE$ld+g@AE?QD<mvgPrY?wMH~$=uRC0(a(3C|&Gyy%2Hz}f0W%v`58|`d7529wot*VVY3%$a$$?_<`c~($i`S$KfLpY_&#;I3Xhux$M^A(Cj}sq<VDD*qC0txD+fwnrx|I2aE!y}3k)!6bL_8O5pRgVf4bxt2oaX7*xhUKvzz#1S_DR>rsD9ekC5LsiD6bOmPyd3vg+y9$Q>{l%ONk@5HE8m5H&}g&6d%V{m?G8!rorwwM&%6>6~Zp;WY~!X>vo8gu;;*`10XI88+a^Jxq#9#lcOzYKa|J>2b`L}dmedgVN$C&2|$D8`(<%4w=M(l2NX^#$x^X|^6vDVW8}#5<+9g5kiR3Ul1-<>Kgj2tZR^Zanoy3QX;MHq{hJVJDZ^9P^S8h+{Fihwp(mmPOvvo+08yz|w4#<Ui2M;2(BMn}rra=maq()Gl`yR|WW{SS>O*LM!RAlG4G!pBL;V$R?}+eIl<^giZyL;qLyc9gQ@v8$Y!0FY67Yl~M}KbeQ^^g|;HUg!9^+#SO`UCJ1^_GS*T*Q5de%@`&0ST>U|)_P>tH1D$I#mWv+3W$3$MSQp2U1`T2BOsIK<^F@dOGPv4S!&j(8kHVLB!{Z2CXx2LrLHZDIStp07SIMUN7n!n+kQ%S_VcYI0wILP|52yVU5vG#R?=Gmz)qJ2z%aW~m_u6soD71#!oen6xl}zcAUf<*N(CrNz6@p~)uybX9=q;03!p7H04B#He!}m~|partJ2d?$XK$LXb3P3`61C)W?F9S)jB^yR!VC3!Wl`fecXK;0_lKQFZhirX2)CZV5~0>t7xcK^2Dktb8JzFrpnbUxpA;rXe;1;MD#bf4EcqKn};!fPW(Z-O9+uVgWEke=TU%Fk(#}!|Z&sIq|tUP+%pFr;0bPF*E{<8PP$U&_a%i&noh+ER6==l^`}pVhHBVJ`~r!s9YQq4HCjJTG?RqT*IO=Scp_-4GtI{E$l*EFY-=n$v)lJ)9;!H?4&wVE?JQ%B9@02BInO2suf=Xl1VHo9pda)t)RrYuKvrltFJ%2DO?<Z@VK-B%~!W7=jktb4e9l#Rft$(+!Xr+P*X8*Q9JYx^YF&WA=$RLZu6vRK=tI^DkbZ<PK0ZNIsGnx3kxgR0mON5@!A_G-LBohbAm-cV?HM}SL(hc_k6c9E@%K&-P1(OxeE2cgDJWl72UjrCLBacP+PbHlfwyU&J#1qszy;pAT5IkFle?HK#%FT-7Bm-Z4HSq`WyZ?r>O}~;iq?%R=Nb3py}j@0)g9oLQ;+vK|7JKZPV-oyF9NzC2|?FkwY^mL9<6M!38!?6f-kJL`t_uCSII3%@*_Sp{Y9eIO7Sl#BxKj3SvZ+f*jv*(au@d#Fvi#4z&h>jmGpkv+SaIrAOp%zzSOK`fz`D$qEcXUb0???+XBjjMv855t>O^GCxIlzTyh~fsE?VLZ!gMy8~~i(-Pi9VvAUZu7`V6R5Q0zvv>+^JgR}^eXAIw$CTBxvc)tAobzSBg+<8^@BJFS>s+VK;ntr1cn`PRU20Q)E*7*vyA->M_2yqf4&q<7nE8#<FKYPqxG8#L?uGQCLgej=5Y+eew^1^R&TDY`{x{}XZl#j9+3xPa^bSBtm_J1INMk0>i6ko8QBgTNO(7()a|C1T;FSC!+a1J5b>Z{+AeFO}O$5mGS?H*tlFET9LMArLUqQ~e?l1ByuNtV`L~kslL%$JJs`7(pueDc?cn!%P=I*OMZMB+6OAfQ8`C^2a;f>15D8q%_eAn2Bv>!e&YHIX|LvS-%;Ha;wMQ0Qg$EbEpaRXqprq8u351>`iB~Lf8K|7IpL*rQ_Vk&h}DF;aCR}6D?iuX@tiEt-A*exyVyLjdzIh09GkW_M`A-rMCkszp*W6>OB25)U42ws*S;kp27QI)j~FhaaM7sBhL%eu=y*heageG?nD(S+11%k=rCv&#vZ2h!N}npEdbXx=Xmq1n%}FJXsPs)vK$+4oW)ZId#}QM44Oj|5B3@o?-8jbW7+I#qP+X~|6o+PPYAR)<b2pDVKxIC7-K%N0}oORDr;uw71&T}y@E$l?ATi)UUWrveeInF;4$@8>DW9+pejcvftcQbjmNCoc<@<TdlZZw`g{1xAIop7B#iU3%n7mN0dRCG@Y5P2c+y`&u(NTq(Zv`oM@a8P!FW6>KP=1az2wJ~p~qS@d|)K8G%?A%~=up4Cm*=o0T9PUy8F?K5tj*%RH7kYk&**`PA<-I<AFyUw%JmG}c!{9G!_&(HFlaWk*dF~DjgcF8cN5)uihK><N=<F=+K%6#NNMc9vOG-quv0SIx<!?Dhx3!Zc9qtyPc65Qblt>L#Ti7Xyt4Ks^4fo%=OvSwdYb#3WT=p%HWRYM#^Xstvt=vTPbW{+Z_;F#o;4s!&Y7}Sk3aRU;&0*8^rg6o#7CAQthSBj++m$Lp^0<AoT=5N@HJ>qHcpZxi=erjH^rJt4d+y7kC)ClS@r7T%0I4Oi>$kF-eRc!8L!6Ys-1tcg;_I6Eh<$K2T9E2(}qlaWBNUdX53P!`uHMK?jU{NqNpjozzT6H?ldfqw^9QK03?KT7>L3tMlM&M1J*P+{*PsWt$f_n%3QeIi1%G;~bscU?tGSg8p%Zj}G+b-FsB38r95MY6pG@S#kD~?3={mlI9lE@nq|6<pvS3_0bO1mHp?01!2NG?V#_b4vZ7#PS%9xNx=g!{x=4>115YwhIXs8hIQg%wytxXIuUd_?_Sgo~7u4Sy7oSQ)>YsqKjNQCU2v7|6c%t6)RA6}$Es7sdVL4qXr6ptOe@DjVLpCh=>TDegyR)YL#e>BFeAdCUZ^?&m-O-UMVrvFNi!5A-v?Cc@V#!m$*C^$?Ctj4q$WG86(O`w*Yx0&h{{bQ}|!z<)KJz@2zpSbV`Y;^4(fNxMqe|N6{38I;Vb&R))CX$MEOcnO-P4DiqsL-Ekw7LS_UOy)hJ6KOrgN5KT?D<#zjClq2fBS;B!&PWZCl5oR>wFuV^q_+n>$;iSaTod-(aYZ$tE@r(E)3iL5T9Br$!k}Bvy+CDaTY?&GY8}sKG2tNFcAvl@TT(nmK{dT2e5^p~b8kWSglI4-a)@t4%ei5(bc?K8R5jfxT%$EGvf`y*9o<;J5eljJ7;F4g@}Wv72t-|U8*fdIT3@(LwJ8J$vh9BF0>o=@EgNb5f<Jut_3}?C2n%oceU_c47zb4Ab%Z*#a@mVz%h4S~PrF^lTUY~SiW=bUD}!LMUQ-i*n+v30Ww<Y!jC#ankxgsL4uam0kn)3ewJCQ_6-G>d@dJm0Vi@(^1)<%d!7S6TK}U`WGSASS9|wvS$VlBZU5+w8E4?!LcWF)8{_qDx7ndAB-fjFqxP$hhET+S;*L3SzyRc?ZlU?s*xx+D-q5g0)4RR)~_r?*V<}+=?sf8eISbb41tP>piKVbGiv5jAuA@T#{CdCROWer<aAl2oIXC*9ILfj>*YgB<&6L=pH>nC}_=S904@r(lby_H65D62f59kdK}3rwYMTp&R3h-%Qci7ewcWa;Mu`R`bX1CzMOvj8I$0~j<@HbLl&;jqUWQ3!XhT_r)cyhF>81s~%Z{0|g3jwZ{;dfj-qv*?h_H=N%>gkIGpXz5I!Z&IlcR2iS{H0zWno!nU5?vd>{V-S*VK-a~GoyXJv+cn+SJ?)-a=DL0E4}0zqM9eq&UmTrjX3hTutEBT_gqz<1EXak<%7<xY%ZA0aEy3_<&vCIAQYEk5OU>f4?Lw&tXYuUTR!%Ei7HwAX)$Dx|QxMri&?`{JOym%l6~7yve!799H#CNe{aoyY3;$YhxS$;@<B-Y^h6p=-fb{-%(qNP~%f|FG2f~w&xV;InuT%xLSKNLMcLte*mj9>g&u_@!igAdnJen61o~Plk%DrF(BguCT;H1r$Re5sSP1JRCh)3y|wqaPM`2>|ps2KNYJuaXzbQOD2IoEDAj&@hV@VJ;d@<v=o!%%96`rC%7xwd7Hf~%|=z=ozT2vEfl<i7b8imGnSPY<<+fjiSq`Sj@o_nNqa@442Z?ao1QUUkspIQj-VG_8F*AkZ^X-!ZK>KnN%KjD-YFP~g!N?o<<@W)_y<Rb3=94I%)Ay@WHUu44*_+aNH<iYXEa3!IU>gm=P%Sq}aP8t&t&5i}59JHIQpdAWE-PL$UFE4$8qd~lT9|2BRQf9f=L_JJy%Fn~j&(}mpe7HZt_Qoi0$3FIToOZ$St$VuPlk6L>$ZM4Q5_rQJW>9`f8Py)u2RieEycq<V`MIH_A1I|I}Z_sn1#XBpGITm%CHl4Etie(%k)Mr{8kFU3v8}mc0V{uoJ#;${<8P9&5^B4^DuJA1j?<y1s&>HD-vv{RKJya6(BCcIXPqJiV3uuQ`E4agZ+y(c5m|9n9Dz;ie-`YZOgyytWb92j+%#$pc?WMUTTL21g7@MK=-Y^vTym^lZD?FY}&d8MD8t~BPZXw94HeCete6P6`G>FitSrh8iW>ZL6SE0N_UmG#V3AQ!Hq5=iJKz1}KII`A7DO4vopr$;L9z^U&=Q-|fr%aKeLw45P4&!>iht@Ut>MZPpeE07zj(dC5P}B>$NG6gIZ{>@X|Ey|?03MUFX`3aS?8<==ufClZP(Iw9I{fIci5q>Aea27Mt%*s+1d^~TNV4W4hH(U?&!Z$|9#|GYK=k6OV`v5u3=sm&a&yup6yv0hop29CvPw6)n`4CX`;B6Rkpbb-$JyK4ypnlen{biyB1N`4=-6HP20TVHE!Y0JVgU$fG>c%R&|<jLammExn-Q73882lXWa1w-zZm|-WUowc%e;ZB&>tk>{&q?0RNmLRKC{}?C<rAVR4{He&%%{+N5*7qSTOnH$XqFUkS^GjyAix2PLGB{6B*l(oJ{ZO3S5}IeT$EfH>LQ%^2<uD+J`!Uj&|9_QOvPPqtz`URj@)`0Bf>$ul&T#N&YD_zN`{5(%=7M&#(Omj;GewKNXh?8D@|}oC^dHeUQYnliAb$aePHDY+MjdR#2D^pg7fQsALV3$+r!($$(GLm+&MV-WMGsMg=BVwut~A4q0VI31-?Dp=P1B4Q~H?8iGViBRyo-O0u<sL4dhZkm%NqAEFfH{jUI62~?>!;9r6`bfF#)2YWH95?Q1SHE_hju`>sjl~Vl1osX%1BsN^{Tc>fIhP_fFM;>pJt!|@h!3~f_D%b6pdSry0t9jCn1aoy%rGkm2yWx`j$|*Ot#TS0Ou(isDG7Ps`pj)=(7jk~jCsN%TKSAyacKC3PU`npJ0C5FNJHocQWfN^~d%`9J3~cvj#E|Cw{8{5idLb<n2NeZ9E&9wjN*?KEucWn);&)t9Otp*8!C^eMP%Ak`j`Z{&*{K6V<!it-ZDr9HMSpRfjA)B&WElD7TC(-KAvxLai||as+dJq4H`I>v^Mn*14S^vXN^X$&v0?YtNFo*bI-ubP+X2nxVBu$1CvQuWR%Qtr321^uoY8pXH40r|fAd^oujNZ-v#)($f5?8C$q#ygMKMbgvB7LSQ2|$SE%#>pBJd2XPO|%D>}fWn8QXo87MQnD47mdN-dmta-x9>c2r+2Rh8HTm6#_nDJZYe0@u^~gO(j3jW~;%dL`lBQqKBnseyZoOZG9k@zjrZxF%t+s1f%g#YnPQ;#UftI)r18b@L-b^xyfhO;SQiy4LUH+LcH*`kF(=2C5BZ$B%r3bzXua5k&99An3x^H;(Vv+;1-<>Qx~1%h-jzWWU(Vl0cfIAiS1`aLv>myk(N3|2RqO4eC-D3_Z7Z=ZR_Z&dCM`Qysa*^>87nW(>S_xzFOsah$QqC9bKEp<T$p8gQ}mFe{qeCk-2=LDLQ}o#`4j$|G`I_u>DgT2LTA9nHdVK`=n8fiUL^6U6Qf1Gfs*2gVRFqySGjEztHiOW|ruvBhs?%-smMQ?TR5Qgg|*q<U&lq*US2Zpi3C7kG3j@LqwDB(1dCFn^U3hDfnA43!yJLQkPLli16_dfadV91O`whxLH=WACxGkljtQ)Sn992sZ^+yb2m4P3(;?I+Cc`lAGH9=&|Y{CDOjEZejEkQ&A=E%gcng-rB%rX*EezU$s)y4n>0rG$r8<s(>-Bb6gpkzDJGV|-2Z7=OI~Y<AKx%c*dHCC(@}%<w;;}L<mAAdwrj8DV{r`BN{9Uec|Tl#4yv>IY%(_wS`5H?n^&c%QY?8=pugl?(E!J}AH*cBnl=-l3$%Luu3U9<Yx1??9uwBZD;~-@m`HB)C34@96nEjz$VLR`Zmnrd{z8por$~YdN=9;DTboO;`=(z{^9IU_<Ru5e2@!oGH~OwAA-YF|ewG^ytY4{;`u)r{xX25+d*jRzV#mr7W;a;0)ojodhT=OZ&>i(gLw4(DYr$rTd^22lfWG%5M~k#gBC?M#N2r>Lu#Ggq1D5;PkdGa3Wr4&WMBxdue!egihx_oFTSz~lY?<lV&6*!Hno{k_4$JQ=E+5)EeoJhwEs)1U`GSBgqgoVcTv)b2Ze=l~JMQ|0Pu132L&}!|?di@8NLrUKZdXF1w3e(TEPKV&H#U1gNI$uK<Ue2=g3b_VNUp{j_N3~LLC{DZu5m?5>wM`_q>PrG?mN4X;D_XZp)xLgkqhB40i|T<eGv46&8HY&L*HRU&!~^(XzerEI3t+rodV29lG8}p@woyiCG_NJzOF`Y8Y_=0=0`JoMN|^LE5QpQC`m^pWJ0!664N?9%MNJJIUMOi75QO2XIYuJ_WV!KP{<y2S2YsC+Xq+MwHw+pj9p2vZz+Uk(XLWWOq~;iOH>4oi0*6gk4JDX>bl)Oyl$f~g1*3snh^tyG3jZ8%WglZOaiKLI#orETGyMu4Ie>QX_=vxt5mFD;a+`y<#^g#7GQ)_t$G>Am@?5`;=HPQ9^nvNHc!a4IVydAFBeh?%^Px<55|dO{mR)uxGl(F8bvrNhbkQbK<l*(`egEu^VJS-DO@Y@07H}qf#+G50QEfx4;fKgm3MlTKKmdef5E6RE6Fz`D%lQCg9{}sk8YQi8e3N-CZpw}S8)__o)>FA3+6<#eCS6N=aN11w&vq6f<#eY%Y@%OU8CefDQaRzB>ZOc?X1K^X2iI!_Ua4RNPNpN{xBUTF%2=W#g@dB|L}cWut-Tv`W9JF|HO37vFDXPF<BNOcCjxtQV7YP<HDNlUGax=j}Rghis?9s*BMVks;Cm7hoczR1Lbf}0pFWc!F;||aSN(!AR8659wGUU$gN(PHhO5usno<%Rh*)eKF<wkCZn%Y60*-Y%;uWwU5Jj5j+Yt5I9nwC7U&X<57YB%BOTYIm>ol6IWj|*HY=NDU2<L-I*F=glipBuo+Ui5SPb=gBB}~{2AU9obSez@?XHE8aFB`_Eirl?6=^Nooi3%;4<deXMAh-e^q9yoUTf#;g?fJ`*C#rB5NW?<lC@`7Hz5P81dQ(fKb(n^IjWZXnwcZK|FOI#Vo3sgw?y_kM%Dom<k3y!J7}`v)=~OcGwoYVkgqa`oQ)}|m&KS~%tZFlK>qu)dw<P}IA&%X&;}mfL`SSBf1e~4u%OX73=l<_XAHtBfcD|R>@Mso0&XxbdJ7^=cq@~K+bq?zD%<CvX|=9*Vr8K^8(C3UolT1d2n9rWzl66Jn&>L{r=1%~loHRH>)LbcfgN`b9%N>Bq?Hxx@l?odtdG^#)ZOC|L!~bpwP35Z(RJ4OC^F=c4To#2`I)#a;J7HTr9hPQcGP!)j+QSzMw!Ntx5vTyk-|UAA7yD$4^X3a-<5;6CPE~OC5uorHxgAgR#O#rr_f<12_Kuv)`MV_F&5gg35Ge1@+|vw&Nkk&HveF=bG`{1uNzsI#w;j7Wv5h)m0<kn>d6a%|8Pp}9LHvIdz(a>`lO<-6-?$3a$QklU#KiTBH^qsz$@fpBkPbc+p$i_CE#Yqc%-@E!ar&@J<QFSnvEXgxtEGl4`ukk9ZhI#qRM?lIa~|Bi4n4uXz8}6!ZunItK#ajbCQyeu7V-%5JZggeq?tkgUsw(xNDrn(LZO-cpQ-}BQCs?uP}%^yTp1F^5`TNikfDFf-XU)hxWmBw9gLWuB(?YRcO!s;FpQnvSzd|ZG*;_4lei<%$qX10i-#_DUR>E>eB3o6D=(loK{E?Tn72-WuMq!A{dh$AjN!sMPgv;jD7sz*abbylL#w~<!G@H)ZYkR74m7*{F)UC910+HBh3eR4TNKipQ#mQ>+=7IOWmCxO9)q<LzoB;Ejgs4CcmU97#@~k0Fx|y`~*^C)G1S9S>v`w?>PymU4|&R=0og-7zJpV`v~R?5RzVqgcBR7=1*xiicIu{v=&^}Su>3Y^Q#4Lt6coXDm4QU;mrS;R|(({d+X7`7ncQCaWryTA7XcTpqoe6*fh~WJRg@TNV(LsIoRcb5<*CeIy!1fdd{l;Enz)8EE>U6DC#w-4&px}s)vFfBdQ$tkS?MsTt^&KzS3yC-Yki<7s#p`@y0<^-xdN$R2L%R5!E*_^dj0rRq3EbktK$m5mgHwQDrqqX<th~JiSF%^l)79r!u2T0*R-iwjPjOVN_v%ifV`dqAE4<SsPX%@YPfRixJWV-$+N}_CMwtQhK8p=<YkNNfo{wGm`zPd*$$h7l_<dOky^cJR&*S>`nC}Nz@gR@Im^N06mo?l}6&&E<pUFg8Jk2gas`TX=0ESrR>3?B2`i5B6O5kG1Qqz+m$`t!61rMS6614PZO{_a8NOmuOy+#^|UEOPi~3^HIxP!*o99Sg3zxuh^8G9LM`7@;IFT?k7c4-x3}`~1fEeGT_qeQn3T6Hht!Z{Rfl6?(%hSTPP46w6S}cy7Nk>>h&E&+Pezom;rg-wVBz>N645dsPO`uvkQmybUYofY5dO3L;sLlDQi5#N@(J(`HgW>a6u*NBgzfn4^nk09CaCexe2`^F0mw6*oEEZLX}c_yl#v4x#4tCHCV4P_c{IO4Ita2azrblygr6I!aHG}!@vp}ew_dAS(j1gJyVkD-QBVZtnbzvFYh93wAv)9#&YHW@<Wk=Fer((GXHit0R!y(a-^Yne6ywu^s)fcf5I@4$JqiGWN|J@JClS;?7CTb1jj77IPSrGXS?>wqt`8NmimX9`=Pyvu+o9Dv=NdR4^iRW1n&V6YNs(oe+QJxB=i_S+PwUc=PXlOfG|AguCoP^5dNise5A+QJIxJq>|Dw$n=4oyjU=KM*yDU<80=8<VOk7#RM-#eW6G@rhPatvuv6D4upQ<d$gA!h9OI9>T3UoZYOHzf)yJD$79@cQPT+a5kd)F34?d=E)ou@-L=#vHvi_w&G%w{SgYq{fvFlTe7PQwt}BrMDTvZZo`auIqfl1o-xsd18AV)w$))nZHsQicHx1{sV2gQhZ~n-t3%1r2weAIRoFz>O;$c)V1elBe~cJDjHgpZ{DnUgIX0L`njTxn#qTw^(+pokaqNQu)FR0;z-|^=%2m=axt1)-R>NC@ZRu#1wou6GiqXBMKs@oqUH{J4%=4c`i$&-x>zeEx8pX6NmqNge;k!Vpm9rinnB*K3bJNT2TNi|A^kQYN@Z**cU1{?+ht~MHZ1JxRs)C#dCp-J1Jlb7jBP=ZW)M!^FFPmRG<c%jy_L`ctEoTO`g3N%QcBkXwyswiRw?xROcYYX_=%zUheXUb%7Xomt45fjTFuzROCgPHDOeY#XM`|SwiJskvh89mDcyfpJP0ce=wC=-@?joIka(rl!Fl2i!iEb;my2}z(&sE@jw76+>v3L0!=tOox){4h+faI6Un*gZ!PStAS*>H(<i!{&np(XT-|27Qjc9tVM^H0DiEoWkbt}0NN!E@-`!>{0bBl+4!=5|rB3`}xzg%@!dOeJ92=W)WV|kd>RRoMc$)C)9;0FuEowvX@+Fs;5*5`Y6SD&y70uNyX7<V9W0H6Zsh4t+5xgaRl|+fFlNid{7=Gm0TOWo@fP?{Edwo~}fP523*?q@L<!2~w3z=U1rKsOQ*CGK?TQgjfb{a?rjSr(PG(6-t6+U4|SMDkOxv}`2gy=PNKToT1Mkc1;k>J}S)X7qeAWe?IeH;@AgBvQ1Va;P~c*;+T<YOnDJDeyIbG-zLh{$Yv@pc{Zn;JooI(WAOCyKg6nWzt?JXB5c$;{Ocf#(a<OrR2@?(NaiI&-)T{I2*BF2yF*3cERx>8K7cQFxJGp)Q2cr62FhuDwGIk_NbzDz-9prq;*o%kSwZ8cHU3kU1+_fM{q99}VVRkt$YpheQA^wK2w^pc||{&-rx8-T(tj)Ys34Nl-z7J}EED$5D*zwZ%^-k$TVw{Q~xDyd?huoq(=Ayb(VG%mfk+j{I?WXxn*X<WmswiTkR8X&!jgA0~p*pGrIhqk(9{7Y2h&Z_gf)xiWkzOdnjK`Fj85{Vz|Rfn+SeSNS9Wp2YN2g%p6r!9KZzo`%!ar)L}&(<BmtL9hP$A5DjI%U->3aSbbBOD=ZWjOf`>Q6D&fU=B+l;l~&8POaRqGdYxBXeP1wXy_N7*L(dGC;z1@^3NtP<K3=hsC8O+0Cgs$sH(zfhE#>;*XOl+iGu_p0-NmRPEdg*LAc;$-$so3#@(G8L|9urNX*EYn4=XQayA&uRCMKT#MeESHjdLOT16HS;&G`|2N>>k!lxewC(q?o?)F;f0`FE4mcbp7OA^X?(x5G(>*Al9&tL0R*|n!jD^|C%Mlbjen(t7bHTGlBztaW$nNku%W>s~i1lB2OU{MPTr*Jr6T(0HuTitg>p>K^WVxZ4Y+^iNTRGy-~DOgE_s|^0bUYIQ!$)0#K6nZBR6dP!t6BpvJNyuYQr1{9oky7^DZ*i9Wp1;-ke)xJ%14Bj4m;zlKzZtDf8(X3lUCL!1JeI7m#@uQ5C<@z*B<lvYB0OU>D?RAc61_Y7&0Y#Pp7ICi?{LDwRAAo(P_|5M9Ea4w>PBRuu>CWn2!aq)Lx&HNax@d(+GV@Eqk92g(6ek=ykI;M*agFp`qvvRSzX@OAVJ<BBST$jV^a6>wFWN5W@YP|5%!U_Bh?7Jr5}kR5BSGGx1{9?6KW@0$vYX6l*gX0I<T-kzQ~-4hzy_Zku5+n!x%`GzJ^Fb?zO_wL-5=fJ$ybP;U!tBO;TnEuPCx(ZT7M|8Xdi2Ac%3<F??ceA>`iXw!-S*yYxxzH{h}Vv$(8BMD6(U?T1f36$|bOU*abok5xK?M~yEvy7MmH(_{22;4>V=u5GdDpw)dW@<2=^iO`fs%j<s*`g!s$&2_|Hi>Xqde&#UTh%Voupf1DUDdB#SyOJ~Kz+1YoV9<$p^J?+EC;N=ZQ%|88M-kMa!Hat_aI1RJ1ri{R1%NV@U3IG_UT$$?q&6^NPrktIZ>trWnk$7}_8*;8G`SGD;eX0E1o0C1jJxpz1Je^Gi72f;v_?|5zXS3X>33|SEI(|nPazbo8W`nKYec#tbAch)gOAW&`ZBlB=!zB=4?mLn6R8H$PBPZf#1vWW`VOl#)Vhw13oDWIAanTr2WtH~)+3441aM^DZDgBKpq&~@ywH$SL#Jdt6FB6(PcD+)#DX!GY1{~kUNsvz3|W@XnScsZ1(d<+AfB=#rh@|w3>sjZA(b%*se6G?F?cTlxJ@^eIKWsbdu?jI8Z2i-GNHzOex|p^9BMOV@~(rvlJ(Z4!>(DEhY$?XVP_meq|Pk>pXmB{I#bIbi;^GIq3N1M(0tZ>DXwt!RXX%D(5t0*HI(j`#D`yE!#j^`3GO95k_F|IS&N;!ZoX@OJa58US>qvuhp;BgkC#Om#2SF^Qwc#+oI(0{jbxkLj^Z*vsGSM*Vi~u-yCLCW;?%XdCAeSGbUHM)56kOa1P>J}*g25Wl!o&O{g|Mt*V^{lWcRDA{lC0^qDFmXTW)Srpu_hi4n+XVWb*#<1Jlj)P82%Ua35Oo9ntJ-BWtI+;cu^S>x0mhxABX!F#^iw3oNC1Q0+>PFQ3==Q15Q>TZp_a?WkRm<IK#h>0KDLSplMcq001qselY}f1w8J+4S+{G_sd&FF-G3D!<|Tqoc>OqSGSe^2pH1&hMNi-qC=0{?6M(eKO{3U8#6Jsy9OMo^5x}mk`6kBGu=so@)!^5!aa^cMdrC8fWaSrm2eZlIBz-HYM?4$SjxD0*<)qc{4!Yd;lkS!>=(zS-q$J@eNrS9&?iMYUc3Ni4)fv-tPe!T!NF52tDOYRW*pql`awnSl2iLr(rVBm)P@!0=vkWiW%)KB__z!00#h<Y(0SgTadiKBo~r6g>g2@^N>i>`8DfuCkLTQ0jTu!b2t>HLeNO79+tvg+!((^2yZ;7JZ~yE|7?scU}xRLv?S%VtOHa2aYv2DYQ1gsV_Mio(U>qO6;C^i-e_2KYI=vqolPJ{(vl}zwoJ{#?@p4iU~(z4B79~;E;`5_6>3UUEH<5p8oy&3l{`y$b&{o#^!k6>6<I+s1r)|g$JhEd63**rTk;sWC^vtq0$0$PA=j9F2zk)3mkFLUWto!GkysCX8E5J+R3xmTaxk@cQ8x)&f~u%{qUdWVk4V^uea9@_D<DkY^TCk-8K)=5^*8p7B_pDmSV|cXmbwn&pU-F7B@BpAx^Xs3$OjK99Q)^C^T=_<ce3E1AR-I+Yh{S3)Fk;GIqXa%Ycu2_jPVM;w-ys*4y=>$sir;<l?53CoPV38NperBHUGvZD5`bX^hbGGr<vc;xy0ubQZPb-9zmzM51xB-y(e@?2yraL`F~KgNE2(r>X$k6aOvhTFEcGh#!)n4oU~JX5)lQk;Is2L_a-`Q(4;%r{lujFP8bq^wv=`cbi+;4wwUrJ5ki;`YlyBKe9mpjbE_=$^o<${PQmzBOCEKKI&c+26Z6lsroTqUH~o7IMljjVgD28-PcZ2F`a_ToRsqPe9$4E?j`w<BEAz*7yc0Vp+`<m9V<Z{R?(T_keZ0M(AO7fs9FMfH`0<9It^6YB5U0g1^BY$;)g1B`AS(c2ygh4TK0qwxdum6D)`Tj|Kw(4eh(S0l-38lmkKvL83SEfU%RdC5ni0%2VKBHFa~tvlpcRds&|%t-SJA&KvaEbn(9x(fjBMu_Z|B0I{azGp$RYPgZXY^7#=)^gr}n$IYNph*H8d>7zR`a%Blsq+d5ud*9Na-%gFt!7*GD2g<VKq7>;y?K$Rl}83cPF*b|QO3GGu1qx?<agrxucq=~S#a7|-?x@W2^lFkrB!RlQ&(SYa&^gW}wPp_9yGXg!wCIbJcTs-^iH6Nh>qd(6Ds6c9}kWvJ6-88>=t-ZKq2$i^Q)yZ)N&7jH#U>!p?SdYd2XX)PAeIpicfrcI+B&z0lk;G%sA{j|&FbO*yaa$R5~V#Sd8@8OKk^TDRsQppy4el#pB_?VlbhO<BFo@BsVtWo8zCDU)~f_Hn0H6|LH?h>@`KJtS{i-GV$9BqwG2!V|#B9hWqk1-28ddZ@LFAY0XBZY6oMF8{RCGe_6_uE+XX{R*3qB#oY`v;pQ&40(V)S4G+?J>T6)880a5-$3v?@*Q@Z}ZkodgQ&eLkM61?ZsOOyBpIUU~k4PD^zMc9zArcsHdjiJxS7I2~UCLq7l0bi2#>Ms*Ka1iGs!h)HW!YZNdF=R!kFWOzRi<K==V)-WSX=Gu95$?RqjnRXuLt51FMT1Ql8%hhU%BM5_(~ZW5wvKIM{$=GQMsLWD#TF!8U)V8&;b2u$WF(fG%6&`9-Ev>p_YR=2Z%&<DzM#8yh23thV>+X&~B;Tfy??fHKD<g2vBG&WsYuRZ7kg%r$V<?!0JvB(U0O*GRdTZpf)U-Fhs11-yGSaX*V3|`vGCQ{pY{x#mMBSzl%q#LN8d&fCbsnJaTMJF#r!Ny7P&0UY1DdB#W(eqerxo%Epa$LoAP^q($H0R8Nkfeqjb*l%(f&w0PSZC+q_-yNpZ)<#wScr8Li~*qy8M$b2P)trwZuPwg9@fI7y)2;j9DfwD&A0wSEDP~WnV=?u{{93oeebnqK0odihlR1AY@BgJ04|K#2C!hy=lg|d<T6B)^m%Gv-&8D>2J@Yn=7UL3nYj?2>V9X<)V}#(57F$IREceob!2csAX%0cfI>X(dr2SY5rRo8=Nc4hVO*>j&>W{JA?_4JtFlM-ibJC=X{D;p)BsSEAl>oxH^5>X$Pg6dVqb*>jjtT^vbZ^z;)3b%r>{JGF(1jbLvwLqZCoFj+1dRR@eQ%h9lE7Lv_-=FH;cd9gctu+%Pr*|?N*rql>3~$fG|eb(^aB@&=+T?Z|NIzpeC<3`rrkWG8r{pi}Rd>db57nlyf@^ADL7ErLBlAhOz|+Z*46gP^K42YyfGV*6mumoitBZuQd-OdC;W1n%a*pOjM`pI4VtKI#W%UtrqR>V|Zz3mBo_!jte=!cZPj$^9X4YCeMKR1JkM#)0DY1jtGiYw8TsYH{TjLx84;bE+zS&HfWIfb_;a(YjLUMDvkf=K{+qe>SAns7Lw6_{jGBurZ-{hBNh!Ak2ybyx_*FW5((57Wt@vb+2*TKmyq=T%;u?-bOMzzv%5>GWzIW|o1NqXwG26f(qYd7A0UKY%F)o>z^2|99|X<0g<-_B>!T*JjG^psgGS&y^Se%g#SWm~qj6h8$#zqr6&-W4`_Sdp&1_kx7GN~x_x0?I3PoQPh(v*Naj4I5k~OSXqmw}%!w55cUwahR07>&K1?@b9-i!kSy{Fy5V7B7cdgi7>!~ZNtE>v!Bh<)&=yIw>!U{}(n$OiIgX1-IoEr(obYSZVu5i0Lk0BQW&-5!0j)Y?%88~uthAR~Xd`hJ*$@d+Tu)7S~JmM9vjB}k>ncrpVeM?bb=8|Po3jzeFj3?R3bE;W7p_6TuPO3_B;e=>JW8o{A%Y1p0?!F{r!+SymW#J`>e4!bWmpKjl-eRN8N3&xNUKX41^<uyyTS9(_+%$yL7np#(LNx<wH3e)<ffU^wQ6gMr8tZYQ4d@Tj@NdY3HJ(=qpGD4n2au4Mj_PVN$Y+_fMx8eL)*FQwaR#l&db*`3Pa={>I)#~1Li>*`OQx9_DBFnTgH6`{9p7z5KNXO)-J3WSqa&P*ZBSLuN3T@WlT~}4V|7@O>R0WELvBn3ZUq}<DMn~j<3}$aOP}ap>E{z$XODYDr9Uav6tegFwg=%y=u!CV-kd3l~2tlPh>6)jWyC^Q71E+}7wv0kHla%h|eOUHQj}e84vE1(P_BpOB7Io=z?NKCx+66c`4lg2W+Dn^D#<Y7xW+_+KS_P?W)m3CdP!bdCDR)?<;%xo`UgIMZiF|I^(h;%VS08MPvB9Xj2>BI4lO@4qD?gKL@t~kNqaK!of=Q9{-=1Z;e^-e9m}Dz-dswG`E0Cu5m10sa&PBtfc2bA^MyI~fM}N(c^8aAMHT(l8Dj=$k81Ot@`0n-S!4!e?mXifSRarh8$9dfGRhz|qKi!R4hEGv|1TI}+TT3=6;Xtftb;2<gGYS~&c|cj2K>6Id?XhcTaX?aPl;k249#SD43|UdHi$ct_dAdv>O$ZnOM}>IfHn`Lsn=seXtNZ&eEYXai2`kwA4|NFg`F1A)r=IcW1Po$93%CK#wFLC5P!A%D^l{pY4cp%r-D^87fT!Vz$%5g22e@gXRsIo}rVVS~U-y;4mjf`z>DoX~#*m{q0Vi32;mQNUjmw)4E7pc9C#<()41e^>Cec(SD&v4@Q75b|ig$#jjWRUsqoyo)vDsOFb$b{gUQ`4vwPA-~_7R))Pl5Gx*C=03qA^~2ekKzl_9ks-m$Xxc<+v0gGx|h1-;Ib4njC1SQoIE#$R<xce}3r-2f#9ZjZ28)JGz_+EJ&2lub#2zEO3IHTDSNa+m!S2*1{oHhjBN;HL?Tv^;VMPwt~QrodU>!2vt%S0ZyRTBt&Qj#g4~sbdWe|QJ6=eDZq-C;^2cFLdP0Yc)&4LqEa}BgSB*}@K7R)>S9qWz1s=$co%3;tN5vBIu>E8O+c!?!<6e7Kgp^JD`H#%=L)I9^tzHvcuvH3DfJzYY1kQdBnd8}A!Rv_qCxiJ9fmsH5-CkE<}6z!1t#_;r?+xw_ln~RvacIiDufkQiA=dCBZb1<NH@u3kq>VTRIwih!c#D;Vt2GD8>2?flPo2;?H9)N^CR$}g!_7H&Ew0f;t@>)h9+uRm{0;)PePxP3}y8ZH8t?b9ta)#8iFz+ct<MZx%braWdwpSVC;U}SqxWI6KDHM75zn~1aRM|`xC^ANSidQI~}(sh={gsEm6m57Y=J?#W{bd60xhnFjCsNoiJM%l}|1|*SiVXTS<D%ci8>F$7Y09+o<)D>_dc_TvvzpIDEV#kUlT$IOVT<WpyBmeYONDHF@(CiiN!qMtrgzUg6fAr=_O@z3*BGq-PD_HZ}G4Hf_#2Iq(hctk$5Aym!WVab&I<%;O)@A(x#zX*Q|M%gXGH)eq#wZYcW*36kux-ebpLO;1^jp-uaa;@UpjqOh|NL_$d*pjg<8ElR+IcJ~o9gzy}We5WFF>CUrqvv|xY3)nQZMHL9gf@qKa*j^7t8D@;;<Xi(cD=_*vKd_$VaToir1MrzeE~32WO#16wrAeh}r6`t1t!v9I(6CQ_PGMP~qn5&Q+M8^zw&vi`*M!Bdd_@jQB+{x}wofc}aWaY@N9gBsoI69s_<mWIkJ^}z?Qki%SPg<@Iln-uHKmKtPRPboJYie{$^gLw6Gr7<pl;5QkJVvY<J(v(&I^=Q{L|j`V4RD#w6Wd5?6-5*gEv-{0mYku4xX<n1;FglrZM}~W+qtbJdn#xO}Ro@dHbR-fr3yZEKg-}re7a;GmQ2#XT&u5)9QDatI)zV<rf2Z!QP=%IX#bO7>ls!bvs~0xieow^zeXv2QHLrrJF#c{OlqBKBC)47f<8;K|1d3FLdyL;cuKt&W!D=ll-nTIR(WIz6PpikmCaQyy2p#fy4%@%LpFUQwH23X?1BFG+V2`FUw$vkM`0@oQ*h)kdo>>QB@MEZJZ}cD7$eOK>xb`u8@F4XE4dSxrwaJPUCDnT?KRN%bix%B3TDv@`(^TQXde`tOqp=GsZ*l1Pr}ynfayE-kwhlATG)m@BRAbc(|c%>uVH2mNb*@D_Ir*vdHol?U+vW2CMaKoKrpe*BZx6`?(dqJeuqJ6uDUBV%9_&XWL!i@vp>#v{;xg#+32IOpplL%qhp3TZWdz;c=ROHW4V)=>nHzUXo#_55kmKFxT-oFv&cu67g9v4G1}?(5D2?6^6LP7}|}+l>wkjF(K*uU;`R7LllarSPUqMa=N3SP&A<ckW~~zrB7`Nq-`m7nsclrX;E7JaHT?2cPu*LIUmKVMi*4eOm?6oy%@(f&-{0OkgOec?|boFkG8dkln$tCMM@=|9(bobnU`u~nXM`nk$Ow_XDINl#nSzqa3KCQ7GILd=CTUdB_41pnTR`Oq$gY5BGx94z`b%0j2hFvyEQS}P5iOzU<pmLc35$I61Wn01C~}}+IK&<vq~M#u(TpTL}Vc76Fu&)y55BLdi>3`kDLm2Khip6l`(%GdMUTU5Fr6epKEC$V~7&0SeG7dY^-oV5+S5&zlPw+;Q>)PlttMZQD7h(5Vcf8(37Ltg-(c3VT3!6@B)0ik$6QyEY0dK2tVz=c4LLX5rneU@*@p~PY(`74ReYBE2hI`hXLW_6i13Z)dUVs_yte))X9j47x$RiQ@x15>ZLh6C;zx@YN`OPg1&s7YB>~L=u$z+mqm-MYHo|KS+qsrVJe@gryI{d^?s`JG1KT5emh&KWSM!V`zP8$QU)T9ZiNVfJv%T7BUYePr%+z<3fI|>fPZHp98lkx0Z?!V=5&Uu2xA!$(gBt3CQPI`%MZbo{@$hj_k;zG0zv{WvhiF~#wyH}YDp_is?51WFx-mupBE_gIiXH2=Qx-kn%?4_CKvm%6|L`&D;hgLJadP(scQoo-6WeSURfLVdY0*nFReEpWvCvNp*p9gsoN&N1UERAB1ZG$F{glh+zgfc1#MS^j6qCiVIkjGI(Hr}0zal2nP|!eH%Vc{RN(_E;;{)NO}_;FTU{O@3;4Tzq@Z8gA2tcoM!&S(-o6(&(-W`OovirXG^dnZGIHL4B?D<{C$@7YThqh_YCZ@Dt#VTpMi%@;zk(@q*AaZ2F;pA2a$@`B#aGHN6{f@lt2LFqK12&d22s%`UYaoyH0x}%7CaM?V~Ih>k>k%CPpYOkcfC3DOrSz@V1r8F$pt#`|6e4GR^YiaF!H<X;o)$1m=EZ<(LQ~noi-~F94s<dO}yozbBo2O6q~gfnjUMb{cJ<wCw^zv0uc@q&*a8HB3x~8Vw+~>k4W>1P_a`sfIc3qUTTc{-M6*m_Vu6@C?~CIX42HwL6=}}Yi7wFQK*&NIp}iJ7AYj0C)B$2Vp8QX3u`oU%$acUHHml-^Nj6Pnr0XWiMOs)>kH_xH#EK0exM3OB?=lT@N7Msz0NAYyWGUVTpfc?HQKYLQrE1#cav3FNvY0lm5R-33U*{xlweyZuqAw$ZRA>(3i@0r6w0Ik^a5v1MZYah&P@Q%1!z}a2*<#}&G1#!)89A@fOn+221ci3C9gK1ca+mJv*O%nmDuaxTuJZJlHl|jHd@G8-xfK^nT{RJpuBI9lUM0afDd3D9T}PALsjnMD$Pbe^VDvb`w@Pw;@o*RK50xZ0PhQ@!Pf9G0HRa!vyrd&xdOr^H^tTsmVRE&j!`cUdSs~u+tbY|UPCxx0+)g-NLZ5gPBH;<lo4CnP-!ZMN^O)9PI>&#*S4X&K_kJlX5ZTK!Tv-BLUSU^M}=QqZhGjp90yJlcq~5U*XK0KGDF4!qiHe7ke@&`iY>~9txqH)cOo{)kb4eu6+OxnYHwa+s|J`1(O7XmdPEad9uCmX!&ZDRoE+C}22Ll9yBI(S>-CpSkGj0S48}_h`W&Ou9XPbeuo$Sz3?dm9`POb;%*6jaZF0k6m9Wl%w7^T*lRuyf9^vpQ%fDhmy)H9g6ma%T*@;sNo88F|Hk>gC`3n7rHk6b4k&yV2i-m+tQr0?1%;t8!Yx35XX{-d)UxK|vT+|MbKyPM-X72XNSomI%%vF6Af&Q&JKRWjefVy~v06dG;<#>ozvRP+}%ymbE>?RCLaEg2%g+Wj4+!uc4Kmxky&xTJaq0c@%;s2HWjG%$5W6Ti*_UBC*T3?=Jq+HZLb@`;H2~I^#%%V%{;$uSmL0XB@G}>-H*Acq(kI)_bmxOvL@1QmXd>3w%V>rMj;=0X{0)@SMP9R3Z<^NeO-rak~_yAh9!8Yor8`cG+Hf-onx@cbKtW8x<1RmewK`L2`=NT?kW649ug-?%(j2az?^*fg3$adcZ@G|qlvl2H$D&-;&UQvSO#Q)~x%}9pF+<p$h4R;0!mWPke|Hq^%oqV6E-*U}H!DYVVT#|o+I!LO#6vcZrrO4LD@sB8&bbtu(L0hRaW1e+puKtcDAsCQLDKv-pcf$-X*1Y{AmL@%Flfz7$eGw@+xR9js5DU95;aK|p;tH@wiRx=~c7TKykZQQEJfL;a>(*XSw^Kssfyi4D(DrG&%<Qgj;=igoe)8gNYw?-s7%0wWqL6sGN<1MD?@NdiDM&{ZSV5QuU@5(SzY&qUI+X!Ln;Dq+6fH#2pCT|~C^!o(?)`&GcvoK{IHn0QGk-cw#AgV)oqyzhgi^=>%|vA!c_2<#GnmnZy0l8P&4@0t`Yg}Y*ArB7moehys<UPJJc28WN%A4GMke_sP3Z5JTI&pA@{X<|1A+oOLYX;9>DM~1Sa!8(vhi0sL&>%8qO29O()Ldvqj}|y4GA^}_NWwSc5@#@<uEO36Ii~nEp-2$yb!Q^Z!WFEG}G{mj39<E{*JRDf^Hv6<bXyH?h=+^17}b_aE6Tmp&?vEmVf+11=Q(wgqtBm48Vy@ipbUB*m5vpGua{?%}+)}KbG%7TdD-@42HfVYI@Fmj-3JeK~PsE*{*?=Ujvx1&r-x7Vv`ZJQopKw4Ts31o=J>7O|3W}m{AoqRIO*&u1sf(cn@I!D7PTNXL_s52>W-bTfLD-qxn#X|5=@GDAC_DbeH%8$<Ey6=gtorI-@|sM$P@0eS?IB`Y<1-93(L+8MUOks$E(zo=UMfJwSuzOr7p~%PKwnBP%f>aAfDWft;?u{t=`TiD$x22i^zg&&0vWQJv4v#MBPQ%6%pR4Q_Ig%b#~h&|Rm>SVQYl^nkm>q;loKu(K`;5E*BR`Yo&~nl+k<g4-08<er*+Yqo;uoulM~=%Jye9-ihVZF@RpL$?DvVA7`9t!6--nrHnKT<FJuUkA){vzx&bmw=sMa_>%b71QoTt=;)#uqxHds7TvpNx;$~AOt-^W>v$wNM`uw8VL7c$LvtZj<5_Q<9tUE(Vu->ca*y>vpd*hvG^f*zb^S_H==%V3{s@ixD}s-@1~JVW?1t_D;822R0A?K&?IENw!TkoJp{yCzK1f^Y}3A7oDBe)0PsYRYj0eKX3=Qnw!kifXU$suHP&G$Nl#=AOtk$M_C9S3Ui|wJ?Il~Fp|j#N2+1gO*SLnZY5gZcz%a6)lR5x8wEr?aGe<ZUv+-hLrdZ~IHL~B<k3!U>X(VQZgyF45uj)S@GDDY4E=rI@aXRDUt7f#9$p!M?kSVv@2xgpyYO_mEzr=tHjLZx&bvan`r{kcux&c8%UnJ76<!3grxKVMk%iMoM?^Fbz7OQ!caAv-q0}9QUIxOmW7H5ti-slnK|HR|Q)kbkxr1uDI;t;sVYsh9eGcZ#uzcnGas=Bc;iZOaEJ?CegYb(W6D5Wd{t-ZYd^Og6cGuwRld(^@n&1}ZeUy*Sr{+l1|W34NY$Vl!r6TjO9(6_5`tFpxba?*Ms<))|hSVnL!bUMI^IwUR)>qwaHN({*z>oa)&I#NHdYIf}{*&9w&l#|zLy<%jbonTCFt_iDb4X6tSl`*kZaM?=@E#^dbBsK#;c9m8CedP@t?VJ3cZRFHJ5!b!?7~0BYS1e5fxj8`&#ld)z*#%{VdB%cTgp6yP7RFG+t~ZIiJi{S$*Er@OA7CQn7~tUk=VF`L7_KWkv<2K8b#ja-qBpESD^+7ko!CW{nY=2X2<zyR;%a}>e&cumvR$yShZxAoA(x92tdaulW^bm*1@EQTw!~OFHXFT9mCw_mCwjZm6Mm@`a8^YZA4GEfgSutAs-PSN8>+}d6xIi#0K8vH%;xncv_zV}z*|=LqBO8xnHAt-{BfJLZ#wb(&3_wzM$^!ocxpE0J2y^z;E3%cK{~$NaRvfyL~@ayxi_hqNTEV7o&*Q(QErX>L%4=IJC_YoJg=d$9B9oHR<YEH&s6M)*wXG$LJV(us$0`dy;q^Ci;zf#Uxd>9(uKK1dn7lR%vG|2X3Nj>=D9I};M5jaZQ^@gc=c4D^&cg5tt$M68y}21*1?!Y?+dKqnq8(zYp@&X7w6Ri4f~}D(3-a4V<MI|J3LVse?KX=e;{~Wgte2I)$VVPXw^}U9eVm*C3MPpXSZb{N4ktlG>c`pDhC*`qOLtF_XzFguL+bfLFmr|dkWOS)}T!_P<PyhreVrup36e|FVp3Hql(m%G!E=67(Tq#Rr$JQ&O!#_isI}TYYdxgBFfqL?q`if+B%(W#>1ORL4YeA9`yQspEI9Xad^+*FGj|SC}Af)M=G%IV%P~kMosQPj7A)0MEql>`T`zJg908lGNzej&dbvp{@cam{YkOZTqviC;_ikd(%s{WY;?jIM$XxSOct5I^y^NkcL?;79&-e`B$6!6Jp2}WJz-{)p%XK4luRJ_AUX+WwHc;+>J5-aHF8GlXy!u-gVAS#J2gX>KdL35q_=$JP*Au`5R|vzh1{{d9pS+^dwf<mG(is93od!S4V)*wuW4O<odIQu-J~HDB1AyFc;fz+ZWU+IJ56YP?pWqGq%G|qZK;Nf2S%{>aj-+vaUD!v=CUAWE-QW;5Uzrho3W~IW}9*ta;%6F@8x9@-!e>fBW}b*FG;dNBA84r^y7#?$*ZdLwYLD4zdP!<w?Oo)tMQkZS1Hp^r2*3aN1k#3F|*H^jtK}@^PO*(_^+zo%Jn}GQP4^WVbNpHub>mYxFAR#^vJpn=Tt^DU+WGlES_C+lBSx*=><q85aN?=PV>(U_lja*1WAm@981fbKK9Kssy?WpeeM6U$&JM658MoN+!W0XH5%U}q8)PU7By!N9EiL2PY5>MOHLON&Hp|;C1`8-mYfFv2vCGwYC*zC3rSoj7KZv*!s-m#*hL4B#2q1@<*7zOd9+9mZaXHKx&MH^6UJy*^(*<ytGi3~mJ3*BaWcZRtuPg6uQeA%<Rxde#X%Th1QRZ5*~VG07gp9!)9hu|b>pvuc`V9WfSNZ@mwb<xPMT)`{SH9Y+m1VOSs-NQ*>dTZPPu_OPJ^}<NdrwWcQls>i(>#V{e`Yl&h6?mRlGMW$AUw3T36%{NjBswbp7*=$uhoU?CPCtwV1aRvUbCn2P(yG3PW^9+~15WknQHB8l8J%nj^0-5#)P2;|19`BAmWekeJ#A)+IFX`8M!{NdP13+?_CLh4MoF_sI7Ia`&yqk4RpZBEjn5emYQaVha6qxZ!_o<Vr}@06A=K)R^hwg(z;7PoWN}`$1LW%)N-GoNGsWcRRTfGwkc24LpouE>C~QNeTiDP@OflT<%bGlC5-#k(Mh?YiyY6U_0VVyqg#u`0$W;6Jz};j<ae2LxM6z)u8>GzH;?2nCzQyYjm4@xjKWP^j8zwDBQzpl~bvb1cPq;XahfOV124kT;7OrY&qv+XRt1EI8A_YZc=Fj$ugbyRrj1gjiiILGyQ#d9D8#ZHp?)vu=z*~8#?A1GC{OH2=*KanMLs)G_nz(L@iY;Iis<J@LWtiI>)bE$By)7)_}Tcg?%p-&JxraMV8c38<;Vi*<Z^&m1xspH|c4XLaRST++?+GN5Sdcj{a%AZ0t2D`{v0*A>Hwr&ElO+q#AAx|0%EA#VL02k}M1nhB_vK#rtc+<SU_&V`VcFBYJ6E_do*e&BE>Xpk(bZ2OdD4p)sSU9PKAcJnXvg2e8?p<j|~zV`J%Gnmp_Ed$j^fUT{=~W(~wJKPExtAkWb!21BZ}AaI_c*tol#_{qu3Y0L~a58dse<t+^vB3A&u>zELQ1aqwEc!lW&xzR<D7*p1c8_}tmQh~H03WX!);*Tw3woW<0SqZf?<(ouAd82J96FwNXP$xkwEJ&%rzz}8Clqnyv+LZy&j>1nl_n2Pw_P)B6{8-dR7zx$uinHFdNtSQ$#XS`Nbz9F%<4A`RTRA;8QSsAwRarxII$~)ygY54>Jsgh!b$ax}7#aFR@&{e(*N+x}79&0A4&jSAY~b#VAN%NtWD)l4sS@hdJ}`q5Y0BTA83PLzF|RgtpTNWq{%8A%lfzmt`b=>1nU&}4g6J_U_~^TF*HvlnHfAP10OW>)bP~?ZIZd{S^g%z2?`%r&h`ZJ&^xSyKB_uXT^F$0*`a$;*jtZA1!8_BF-~lK*Zrd-SA36VF{ZNHpALKePfOBQ?rf|T4;6@V%G6yWqgKPV?BoWi!TZd%ub=93nj^2K5n0cW;m((Uz=+rR|LWr>zG&3sd1QTKHG>`RZf?(i32sG3?sdIWR+zJ~cl4ZJ*oo-qmz4})g78~7iXa8B;*9yP6mN#_hxh67PXtYw1#&RoLT{1tWkktiXh)+Wr%cnH+3B31DAm4R}%Q@EtO^`Lt^a76jX*_CJYO+xQjv@n<z?dHj@svJErPTYuGN9On+=MER?j?P2EUH<P;tOr)(PJk!(Y@N2_`W-)ZRs)Ybt@!C#ApW1SiL*{;z`ogD0l1lzKwplO&H5hqDh0~jY-Q}f8kZq=S8278R|wtg`pb4xb-JlGBF#V1iJQh63=r|4G6Fu4nT5a5lo$-cLlpwq^CGUJ>0uV=3$P6et6H877k;h@U?>Z$D%#8TXXvziCgEi(z*#D`F}DVw`2l(`1vRzuFWo8yd&3rN&{Gk&Mvcj6u(quKM_d3G38JMrh~6dMPw(C3LvSClh7rHKG+~{mI(UHFUqhRkf531H!F(|u^U3>k{+@-oqC8STWD>soUE)o3v=?xy1~Q#f3-=+$!r72P<Nr!vIImDehzwVlRrYgLu^@-3Q$w}rqtx@p9a&FqapVEUs1jLH=Y1V5lw~vf#{F{q33zV-oOi&x_(kc9Oe*yn}Bi2vzToqL}DfVSI|@+M|Zd`0dx01#XPwZ_H*ejtR!ryYOQcEpz`9YG$;UsgmQTMvC{B-0T+#Z@1a*N6ZGEy9!y|TznF}D6%;%?5jMeBW6v-Op)UE+1_TvAmD&?siF9qj#Qv>bJ|HAEIAJJ6D?cqllibVsQ!&l9*MW&06@;BOurb1DjL4IL!dO@=He8&1V2p*OXG4ByL6&cqXOU#a6D7#BSh5ZYI*#@5`W(mAD0hu5H>Rzo0xMg^b09lP^C<~07>MYX&JBwnbyrW{X<rkIRS?#mW`DNSJyXWVXpxGbXrXn)f`>t2VLUiW*1_Mb@TI0F0Td@&***ysTgdX%%J>Un>&npIQGwJVJ;V!^X#~bWQr>y!pgu5K5!0v%tY%ncqh70w08AL2!!#_|z>glPEDoX&BhU<1IEabJNXkqW(IqO<Bwjyf8(Gzed-zUzkAP%=J#nn3zoJwx8anw`r7q%Nc2iquCj@4<@dIIPTT65Gihb6uLH-1G@sz7ADj|<HNNu#Q1mnrd*(x?F$0$w{J2j<Iw{gc}jKP2-G3;#)oi;%-dZsK40jBZ?sH7`HuZk)9ekgx32ZY-A{=>ySjuirL`nxKqYs(^j<uG)fmL^%&&U<tBW6I`N58K8(scF%mbL~XvLN>$~z}6A{XQnYcx~Dme6Sj6B=Hl`m)RRqgFhWrseV|<+xx&_wbSkbjOCpuu?GvFodB20?<tUD_A<pZ$OqnA{k^+LTE6+##msJ>?iY38PN^A<A@qU=<42hm&#E=lnoUv9|cv7-6`OWYsy+76xb`8zdkR~jMP%4jz9YPk?NF-9p2@w~k89OkAx|Eka10*Onh|^-BNPBqko;xuW#eHHHU=|ej)d}P{HXzyf<H}EF)f*?I8SX)^k2o7CB3TJa_!LGs;^M*vOAA}mpux>D@)DXgVhfKp8Pr6SG2|owRa>#J`gNO^6-LIqZK|L_fq-t@+O4_vAl{J#T*o-bm$2prdVF;jBlxtCvb(Mc!jIl@%|oPvP|<q5zyjS`iWy_tiQi8Ef%BiESqAu7$x`hTRT()%D=nA3fLfJ`R<V_K@<at;So))(4DhnJuf$JM#@^Tq85mO!?f1P-*D9sqcWT0N8ZkN38JO&?Yw5tmw@S2k8PKktC$D&Xge^CEpgcr#Rd;2gikan%G?)2~0sJDl@fty8!Uw%J;lc8Kn0qEG!tlz*xR@aP`T$@8nE_@*g{KClp{fMcAm$bWro2K%tc$^++7UXB7q~s(Uy!dN;zk^~M`BQ(^jES#&gc=&63&Q1_%4Y@j&?+R^V~0})Y6)X=+ku7(NCCEDfinZ8FaJgbn%o!`sAdnWude`GGsT_IYn7PG@y@WLqUGN0uxXDxynmH#24p1M1|`VOREkBVk3603rbZ);RH=Vb+Li9pWgqdL9CZsspn6_(?P4VNw1ZHj{Bd5s>$MOQ6Bj<5Nz$j2M8pb+Uk%q?m4>GyZxfE^Dabd?0WGHGem1~-nD&x+PU*^Jy%<d*LrUzLxApT0j(LzO;T=xE`Um*UQ~*@k+fg@+?_yTBz?AQtXv~HP*HctW3c6ehK@0>%CQWAP%wg!=qCvrL)&`!OJ++GlzFCN5YbTYTSDF}delICQWn>TftSoh6rJ9rGV6#af<0Wa^A(L_S{`hv2lc8=BOUX}U~Q@fUXfcUE9^uvIa=xpT<Xs`vKt9%1A%YF@$m8<A+OT+=vv5f7(;cf<dNs480{xxM`vvo8g*(oB=tIP@H%~S$B}3~-#P@6q;D!yws29r%&_~jN&@2;F>`B}$~^m8Pn+~2u@fX72s2@eIBapLm@ULHTe7+04x}uG66ADYmT4OdW9WKRI5<wfc1?hQqoJ(48wC-mxvH;Jfdq-V!E(osxxuLKxalBpAXUJ=qI$9eLCra0uFra9QOBBI2D<FvK$peWul&N|gL&)YU>7<l$PoAlg_-#j#$=de>>_QZb&fSz`czhAG&1w)ATan;(8@yzq1$hrO<ki5D)`4T+gyp)LYRQwN~ky?l18D<z3>1O*iK_@(H>42YT8@xCsn_$GDDPvxFG@*nAiAnZH?Od+ZNz-<VFrr+oFWWx!!2u_;Gap&xfGJ^-C%!B!a3@KqNR!TFE3w*D$Jfhm=i>KEqhG4tmLm-DEd`KD!T_sp`_Lhm?eub++w!P(DE0dHKIXx?z$A_(lvW0B=<H?+StjoS2s?Mj`isTaL_ws*8x=c)w#0D3zt33W)o6mqOwVtg3EwiqpP^3s6Vu<R!iir6FN;FeNQ3q6{--un|dh!Kq4@Vx`^n#Gh0LX(fP457AS>UjQ;KWfCU(diWGfXZ@7N)e3nm8cQ=1aJw@Ame>xY{d0jy)R*S`t2rpYPpZJ-?DV3Z-ahkblwz1|=80D4K+p^8Uv3CPc9BLY%%vkq@s;R|W+w^M*{S4#N9o|NijDoLcC>BsWayxrCRQ&j4;gq^GeFBNN%DJbfafJR)ixs6dxf`IHpbP$x=q|>o<Z6J$6~|bHV>DY5kf;Hk%C|Cg6DKy=CYI!jtVYdOKryQbrMvspM|gO8vLNb40xlZtF+xO0y^*##z$?>4{P=V3-1_2i#k<i%SpnDw9Ek^^T=CBXLO12+ivGVa@rc=7k!2Oi;rhoy1dL40aL>chOV2ZWFC1{s{m{j>5>wO7O&SBi#67A#jvfFJlhn@c0OjFB<p0$hp@9%kz!MqVWCF{b?2)^Elmt)gK?tJuY^*$?ikjurTOXODL|nc`ChK7zR)uaK`VpVdXzrvD%l??-$i@(U^3+e|9M+1Ea>RO6c#-54ZPI(NLY7w)YPI~N&yBAriv88PcXbegtM#*tb<`*B+V}3di>lU2R>ZMH2n=AKTI9h!Far(9C1lUd@RKJ&Y!bO3iaEy9;b1-4IK0=AUE`h5IO?SBP?1fWmi`@*-n%Oc`rI)>cC@dj59S{!PtfsPy?K7Br55k;anT`|MA*SaOqlL0$1?ztO}TYr1ZtD1Oj{&FF!23N&0~(<$7+Z1s70^#x8c4$0`cEt{djv>kVDdjuP%edL#b+OSowXFm?2>S$5MQ%N>4t3BBvuEJtO5|L>Q9i8k!CI*_ALLSY%*@^UeCBK;*6k}e8en}{owVYpkDJCQ-#Sqf>ca)j{^$~z(H6h4)@PtoJg0D$_|Hoxk*{Tg5Z&MQjB$pS^UC_J}!_OwZIw7<!;B%~wB0jG*NbeBjVO%j~Y>XN7?oZ3JZT)MkJ{`Q#-b_|=F39JiLjHrH&%oZSfEkR5cU=Qr6bHlA%$Mc2BwKk~E<8g1j&}+$p--4&NCq-CDY8p$_P<Q_}siYNm?HS@Q==U^y7=r|kF=g1xChj%8DZ7DpbG#_8ZgHfkW+DFO1zgEJY6euwJ^O0tHbj;*HO=l#e)EmN(yL&Ut=BpO9w#+JpiHwBU%bL$ixnTmTX>j{FAPqs%HcD6*qf|k8)GwVDC?W6y5G<630h{^+|@!~Z0D1iWF?pp>tt*YwcS*K@!18|+JT+Kn)54pAGS+YnfAXL;q*|EwVUN&b%b|G%YigP4G((v0qJS{tViH!h<B*2otCC74BK+nI{#)xLxDfszKXau?Ymh0UtGETE*sr(7<)Z=j*0YcT)^DWmct#1usW4Q(B{ulz(5Fn^#UKXllek8fOX*5PN&T$jwSCYkC`LLIierw5Aesfb17S~>u;9`UDrxDpA5I!F>tPYv>-EOKh5=@)U1S$cXPo9g?uF;#k2~GYD6Q08Bx8DiS@i#5&)mJf->LvM$T3fcvqt$+z7k@$$=Q&JlTzlN|9mSKql{fT^JaZ3n}$f>a8u%vsCSmvE+hMMy!rS;gL%o@C;(=nHl_2gk)iEhPb~SR<-q8T}p0hJ1ii=z|=tELudg->emTW_R|@Femcwz?+-kNyqn4)@m1AU9>`%riC0TdPR(~X$Ocx@=q<^09s>saad<9Yq#E?%mF_R8N_;-w2$TY>vZK||9R@6_eSAQqr<Ly2AGItejhYQGBG9BJFX#^w+&I)9eHMs8-_z<G?$3|TvJ&&Ef9<d^ld~Ng0n``EFS}ouHD-WJylla}5F@kiH;f0ffqz03=w<#IbmM43f%-On2yioyJ&(A9JnI(D;|@Nx<MLXcAy;$ya@r=D0gZ|$l@T9+5<}<|c{U*YqcSzS83Dug(zTB$KGF7Pj{hh9g$zXBmG4lb5TUgrMRl$BHwH5pxWC83W$emaE_1&%ehh!_+BS5NgF>$mJlMP=H{gjF3#lC>X6ynw%~t4O?0jguGPbBn?I^2}Ab!{h4G?7~G>Q&K>d_L(5=O~f*PXIF5(rY@eFKybRVoQ22%UV|^9A|p`A<t=akZ%iNuH&9zGBy|`!)#F>x$LQB;@nXm9gyMF}PO@rINA!!%a<KN2cy;+MpFfM!xMdpf&^Qb%UV%gXq7TM*-X?eVcPt*qnC#K%5yCq<1-xuNNyXFXN;Qe~PEBn5f#N33JNZgoSXo`%qnah7UGc-(}3z5o4Gz!Z%bL&;(6OoEe1JNOxkX82(cVenAoD3dneI3e=a8ViWRz1C;KX?4A`td{gD9JT8XM;=P+>yf!3Q2bC>O>A$n=p-BEijpw6d$OzA1DZs&U!zCzUtj4|eAa9kqaiHGe=iC7q-cdbagdxhNuXP%BDBrpbjnq@>8m%<1&BM{8r(`ZMmyVa=gB^;*{-)yT%xF!rsW0JDV<a%eodn^3*iC?v2dEPdmn>n?fl`IM2&B%%<+1EIrvs@>v*gJcKS6OvQ5p`p0|Y3%k$MHDY3|HT5&6O~EMC+a5y1}L5x{oRa$8n;Z#X%_8v0VEmBxqF0AeN)oavvi09xTPB9NswZmeZCNFk?yaCgG;IC;iD#W1;XQe<Kd%e2;$`XOZ(4}1z6{e5&=O8sa$Q~$Ns@kt2@p*0c1Z0qJ#HU=#Ywx3d%36i&6$YNBd8Q23K3!N(P%lHI}EhM{<I?tBxwg%u;%7_P@AA7OxW~}NhAb7a6ICaFY76gc4!W5}F6D<u*m6V{RkL16djmV~2J~sf;rNwpC(+^^yovvFVOtUPRibbFzKWz_Z@%pbI!=#xtc(`z^-aUm3Iv`C$kP!22JefRsA?!=NywGGmh*1L+;ur~-V$`-;4eYyY|2ZfIZT?T{Ny+REtBt`YJ5)CgH1w5Vv!ZWz>A2PA@eyZKK2H_ShM%gIe!6&}wf(b1g|<uEQvZu);HEPq9qksij5$@#%XlF`!V1D&KF_#yziJC9(&ZV>oMQdB?ETy^X+@VKo?FHbmHxH`VsDsp#6!yB89rd>h=%BS8&b!rQ}O0!X@k`MprMms`Rk@2!F_KA;2b&Z@jU`){<orroN(~zec0T@&F#2=kq->M=c9rdbjE))<nYv8dVkkS(T4Vpu*|u$cu0#{Xk*ggbh7FFGzwEBN0f{lOii4E7TnMq{WLeugN#ytf&)J^B!#e$Kq2hYoG7MnmmNLC76wLoJ=HxIT056%*}~JfhT1XgM6MH!ITF<^+can|iTVDW;EpL)k1TC@&`XquOruDs)KWd?4(hSnGvj(ckhcE%OskyC+iQRa6;lAu5W_5#FIgn+acImM<B0P0r`hdSga-7{D8MTtXO`ixX{{cMt=##FDiO;>tvUWR$hmRQx+r8sdT#V+$nwNOG6!0$vL_p|r_i+m9RbU)PSyE%f+e_r6wYj>EIy3d5WfLgLfW=f$69eKX>se5!p)bBm0_}mn<*h8;%Hm41&5Qk-VgW^d#zF`Vt#i4MQTgXTbnRvQT`@=;5S=Z9MYi$!)A+ep{2~y&KnsR)Ng4ym-6}$i}+|Q?kl*1t?Y0VnWt_ZsAkH+6bkNw{q`ovTyhubCntBW%}3Rd5ry*qGduwtmffJk-WNZbumH(b3t|aOsLXmPw!SUI;!NnDZCd$i3CH$7aA<!fL_V+q(^(DzuO5g}D$iO?m68ui)a7%+6ZdAFS&o1=rJBg<H|HkqS55c^!9Cdj#37D``*n`rgxAQ$$YtyhmZs72SlZ@icorl$oQZo6>PHN<)AXmMl8nb1u_9}JZh;f~m)}@<0P%pCr>D(P<sImU(w!)l27nbqX{|6{yGD}e&ooGMqlaXZEm;>yO^3B=E&Q?NksnyWp6yj4ex}VY4oLzMac(^bGSH#fN+EmCAhLQ~;%|R`J_Z9R1f3~<yP+gP?F6tC=%Rjd_64#YXxxtq-CwMmCM5xx$3Zf(i=dp$gmf5Qv2aMKh81H+v4jK3#QNGIY=7_MSW?ZC$rzaVL;N=$PI04RU^<a7_}1LdnDGFbI}#~saG38u!Y*KSSvJN&!+n5o$;ZYCFiY9E-wc0iMiC$1N)OSk@Dd-mJ#=Gg4-DpmJ61gxc3zA)c2Q>M0t?8B@s5y>K1;#72*TFy+1wq|0ssjD1zC;a-)z)u%5|IzM0j}p$tIz^)foe~^0jCNDu0s`1+IcuFGd>h!wT;$igqD0%6DEdNqv1*(aXP-U)ju>$U-%aDF2VfLZfhDt*U6WHqB6>SsE??5eg1H4F_=yZvw`>^+_Z2ww+q<pqtO0t{9opWo>sJZrdgkFp_?A>naXHp-H<G;|-W{botvM7!Wb_Z?2t2X=!m<Ug!_(#$JFU^yb&BW$^jPhOn!I=CRnABghfOXsy2Y#35ItGQs7!a*>Qo5M}#5p2k$noWdd$S_n~?GHi>V6l@5e=}|=vOXw?Db%`lZy6{7u)5i*eP!_#_6Eh^M^bL6ztx+VR!|-jU6tyU?<``aXBj*Q1Kof`seClk?9cW|dV!fLP`Y-&H0;UKYkCdNQ9=iPi?uPqFUAI641N*-F8+wO8a0W90Bt?~7F6xdhgn#!&l-GG{*PeH!C|`m1K@@p+IrpAAeo7~(YGYtxwS({nU(v&7<bv@CwT`xaB@UN>3EOjxs-z*$1fMo}C7aqzpFPuY1U}!gtceXMBP4efuBssneU}SM(oJjgDpMPhvt+-eze5e+HIE)RkA@$HwQvGFBXD~pl-|%ocMw=?4>=fT<TQoeS7jYE$AJK3e*(gVAEX-wK7(MX>@Tq{S^sa}s4{iMAoBNfiWfQAFxF`tvdjNBd>H(LL$yQgF(HBi5R=RS({=tNeU$X_ItC--T{-JVG*LC?i2I4dj~DEhVSztR`&oU#Y=C147Eotrxf!d9Y@2wBTgU5de|AApE{daoP-x0Si7*>}uAmR`I{Qy0(pz%==06)5ADjUY5EOi@Jb!@z(szusR`?7I_$7O6$ca2S#8!-E0dBP5N5OQ3p>fBfm9}UXVum$tX(i?w(Uw>W(fa7!Y-A&VESLx>@9s*2LAKf2Bskc@sPH^z4yFn}RIlHgKcGhOsNgktJ}ZBPTQh|9tdiGe5Li)}vI1^&d&=8_HhoC!meh4KS_akPW5<xTtLQMxrw}_&?Yqx&np{V+f#1{Kb=_5&uwkN_C376b#<h*X18|9A0+#)!?1O_9|1($(N3Lm6lUiBpb=mBLQKqRe=Vt+^AUpB;BT2tw_?14I$7*9!283yDaM7W1P&%B^>1MZo6Uvq6#oQ=%u{bj23^)9?zX;&gOVdg-`zS2Cq}skl^0-~E$QLFdE3NebHKSq+mkYA?Q`Y=i-Yw9$%Je9%9HPvE?2I8820(r5IoRMPQBtZuU0oyyd+4CdNPmE)Px>-?iH;sIOZd+w=sp{c(`^qchv<Dt4xAV}_ft`>Y<FTf%;cA`-Q>rm%Qfk4KsK3${~-Z3YnB4#FGb3qpcJ^kT(-?HstW!?hq|L!qh;eGqB|+aOMbY=`$>^W?ri0yJ{uhn|0NY^v)Fj}y>Muz@VwbPY$I)fBxSFEgzc5CSgeo~rF{)hIj_+*3&$nHRyl=w?a5NWSH^{l%t`o=q;P@vzc%N8vbsFxrvnmj9kQ3^Focd~(r;{#V++M&B(AWa$48DC85{nH3q`s$&bf4yMYA|L*d!YR5PKIWd}MslF0`pP02D<SC*YeIQZD!$vGi49aN*y|d#@xyp5-7x#f-lXbNdor<|OP}NYnDPLTS79dCNf<);A6`Okjc{D4pTqtcsGoerZ4-v8OGkN?5{$2YYUsBaA-fO}k+_N<U@L-=@b34t)Wjb+|1SZfBIxgb54xmk8+M8tucA6B}W}5lJ)x-qWw2Q_s7ft=D*qyOqiS;Vrn$I>djEBgn6Ixbrs<z&Ax&NW+y2@~1zKHHIS<@+TIajnQMWW?f0FPPA0~V?;BjF_+xxY9#K!kvYvL5W@C2OQD)VvOq1H$nw?RFI}#7Bk6?(>RUB6p{)tm?Z8O2Mt>MX>hS_IW17)XhUE}*MUG(xv^cYgOJs7@VO&Yg?hwVAflXIU>hgmZwOLCr^BA(TLk05kU7mR)8rB4MszY@Rt4t#e<m2mb_4ByH)C@8@@YPL6QB^)Fi5C#WsipR0p$8<P$}#l!PyAyU>O&iD^xUXagS>~A48Gy<1n1+{NEXmTlT3yT1SPXiX(0XLBt-N_lVUIM6w49`s2PjENX|N`b#!Tt?kX@jc5R0WVaKr>BsuhsrUVo}0j4gRH1OKy%)pMqF3Y3qsVYagcFib2k_!4x=AH?eLpU;Ge5M}t-cm{_Wm05Y+D|Jm1CNOd4Uhng0EPe^FeZeuCWRn-@-wA1I!!R%2_eXIo?k8{78?_7Jdk2G|AxvP^4*B`G0pnA&W&I7cYbQ0$VdNfK9t&-@m(59;>nbL_|^P%b8Eq0?WKeoCjwBW&C+c#TSzkf##ye};@m|}yv0O~xcX~*Uspc6R0mu6o|gRP>$^%6a#bqHW!<FNaUW`l5?{VeE7bvBdsvQft#w!L`tRMMQrWP+nd9)qe!?+*Qk^~8zV6wOX<q78$DaR-z<{E{L;xIcP4FpLV0gg-{{mcnD({45VyD!RUq^OV#eN-YI5Up(R8E%<Srp6g>(JVLG8<0)%*yVo%^c=7lgQM{Rnz4kzClV3^LfRh*|pe?w2r!33dr4QB>kJmah4I(#>QL4TzCDdapvy-t<TY5%L04)6Z>DA&9qi)D?Q7+^L?qkA&v0$NJ`4AHLbQqa;w>X`*XQ8%d0cj(E>rC_hC*sROb|ZI9vU+8t%%_dOeKkzLjHRXdjKgU#Ew(IoH0MG%+DMhm6nH*Y>T@`=8V8_+HTj1nRX$wqC70Ok2PA0VS=B@B$)(6~eIafT9q7c*Lb6;L6&(!nha*1>h<`fC3C%Ac_L5_}b84^XrKBe!<mhJyl;*g1&lmI7oPOc(-!-|8MvERejsPB48N$hy_N`)tfXAOmqMoIDz^}7y&RTwiOW#mfDb{ROfB~7Ik00#`LC`{uAy#uTH!o>s@_o8r6A!Slc@Wj|`~9TV^$a0%ITm3=9VaWs<pIK-mHYao`8UU<nqPCCSYpS4hin#8@COKmafRfCL}_E92NzY^m>9(hFJ%{tx%E2MBbbbPyh4I+(9yAai;jKVO14I|(L;`LfEyP>|uI6WWu=4uUJ3rui~$<6sveIM}|kNk82MNSlS`O1NMmLG_*HTv%?u_#`=!M(CLcJWQa$Rs13|Cs4?uS#(&q_LxDfAb$F~8-U<I%!2w7riyHcmYNHxSHWq{We_$G2DZCyrU2&92ea+9i=}~FT_8pCPbJ-65aWoD@Iq~$zV+tovH8+za^w*a5w7A_UsA&}p}-x1qT}*L)-=2?ceTE$77~<q-nY9^0i5SHw$aJ~Pmx<=wdw@u_fFIb61QqUMp69+;J_-;ou3(W0H=~WYcUTo&k{D59gg2EVClGt#!A#2`Ai4h$`6JEkl2sgTnF+Pj9lShclCHZv0k+$9yR(*i~sU`@DrY@tFL0bnCd(~G_%Qp1A{(5kQ!Da|49T&Qc|l8jIQ!7OBDH>^*7q$gascCk*z(Q_x=FEbV<*m2I+NT_9*y46yHi2lQ8mt@8J6>aP_U)-$Xqega!%8Ht>FEJ+OnlX8N$%?gsnv&=pe;&w~pCGp0^T!z1LJ#7)T1-NHP)v&}<1*zVlGhd0Gs<_DoL7v#S))yl%LEO!b{iahD4K%SGD2`>G>n;LzzmIqvO30YSk(?3yI#Frw9)kt)JY8;xg6uNW~_w}J|yyVD!75zf+ZdgSaI_NL(!lU5wfcHaClECnRQ8&5~DKq(^it0ydIKQJZTj9u<WsQm?qI34HJAmg{`a-UHQCh0pekEfuD-B02L$k?jT2sr%jPbxePxLJ|rH`jtDR{-8_XOTzI1Me6aqVLmt@>-29X5p`1@6*PY%M?^3OGviXbNZFV#zjH2ACHvHP)FdLE&7O>nb^zL$``q?H_JQkV>cHd8>>U2$qH+7Ot$4tszV!nzf9<EIQP^0df0lL~6MoW;3R&cG?QmM*;f@`N;O_g|dDr$yCT9A)L03qB)6q$VLaM25Ca@!qp6U8U~r^5&*D^jFaR7j{q0Bd<q?`U@gzhYbY@gXmQtYilOKhX-F}vJ<>qAHf<|xsW}`BIXTqMEQitbFNcY>Qde{3d-5FZa6}C{<wQ9w_zZ293JODe1>+|RjBv6!>W53MWTJ&>^;o3iW;UPDQz&JAT&NRQ2JKVSdUk_dYh_wl6=JboSyV`G^*C9lj*BMTX={Z|NJuE;l`T%ym~fRB!z?spr62>d`T;1YUFt#RyU<8Sp+q}pRU9K}8`1+fRMTgOPOY#@P&j|tkgsD{qLJRYMnR~)WXI#O2*lYB8}E<R2CtYDZ@oV7e$$=20H=xQWy93sb&J9L&3s!;Q(Ai>CX1z?)U-~q8do2&5ReaKB*B|D<CLSjvsC(olZ{)`rQ=-e=aDBl&jw4FPT?0rqQq4@Q%z1bw{VP(WKuH%TTEEO*2!hm0p0_hoB+UBOPD4|at54d<mB1|T)VyeBPHu`S}{gKeJz~6v5j(ISqS}%D5ob`FWe-TA>_~<mV3ySck)FMx&jsgTw_w_>Dsj67o4PnjkxW&C+LW^p-Kt4RMFg)Ma~b~wMXVI+=#`xHfo$2!uIH32BxP`h^QZRc@1h$S9oy`TWmH9s{3rd{Za@IL)>NlwJ8e`K5_@PY@lcIZGv0JLjJvuE_;0p<mvJaLRZ}B@LlBdHrH|FpS@eBBOD;JSS!XGelOxc()7KutcAF0&N=0RCAY_W7}4&s@TP#rhxeJhLgqmj&rW&pc`XVIxvv9@OQ!g}m_HkFrJz%GiGvC-H)U?qKQ$NQvfg=T0mjq1P>csMF+AP_unD2xM62f79-@0O+aFFF*YhwO86RuKSNjwV<;1d>2?!6AQ7>re-2GV$kuRtkzXHzyUvr2M%#y%+L5bl!?_&;-TFnwF`n$G_*^7(J-WDh#ECdh3LI~titEFXdbU3SH-;ZQrAU+ePfNk<SqSjeQXlY5IOxM3Bq<-Y72_}HOR#WkL@2$n>@jvQ?F(%ugVAgY^7#0a^pZIx$u&lXtQ)}22OqtO>(CGShnalQ$?KGwU6atbt^D{)34XzpBAbld3ap@ub=KFrnnHZYt{)|2h5hEIHYVTH_cN&4vau`MWXIa~nre#YiNz8jH02S^Gs_;T?f<2FoVZoY8QLb=bVCu4PsVjT@xLB~<n#^uml*>WK{LmEI6pc1>$(nX_E>%bG5vFi_=5<4Okwa)J6f<r4C|(BnP_$*=*4A6cA7vE7&N*=;z;M5wJLtg57OztevO&zB<ml91A~WJM4AW_nS6e05NE+p)3Wpkdwpg{m!W^~NAirco|M7WBR`2DSMSDRL0donP4e<Q<!Con)-d^ds5|3*b4%!UVpt3ai>4{Pi+kj%vg9Wsi-KMIZl^wpXdAETB{UzyA<>-XvZL8Oi9X$2dK{wxFULeA$Nmem>Wuv(=?76aG;$)1hNVMf=Qcv4KD&Q}}vgSWJO%c7GlYg`{<~|gG|3NL1RUL214M`elZj3wI@e;*naXTfZ;odB-SfokEkUs(!O-==R!gd$4`k07Mz^TkU?#kj;GbhHNK`%#BPvA;xj|dnqEGm5EAh`e*YBRY)e{2{W4Gyzfd}ajislYBU`Fob?V<3tKTxZO9gaVvJ8Yn!cT+aTadPujm!X#d&Gc67tT>!*F6Nua+$W|`$_+5M`Ad|NqszNIsCeN89f8a8ZL+N^{#xH{!^)+{bBBFd*U&3TQdf^PYtt7#m(|-{69D;=rC`9Te_ARzn1$UL{kAIE^hEHff;SJUy<H^M}0y5f@XoV;<9)(hh<6Ui~iD|1b&=3*s1exZH#Hg#2JE@?J`G%i{z{-5y?Wh|SRprSqPq87vr@|Y$I%%9ZAK-hg1vCs@E=z-HQ|!`VtA$-vBB8L43Lq<k2qaZFKW+a%a9c(pV!vy`(hE62P80OtWW4D-*IsZmK~kx#=u3@^u=78ePW}Q1&C~wleMVdK`&c1n;a_pxsR_9kfvkQ#kP`It+BB02PYDtMop~@Ip15R|=yuF*u^S@~`L%Ne&3E9zTMYTVEsYc^4-#AEYfBkxb6<QKF5Kq9TucmJk$MCWe?P{vE+7j3-O4+QrSBg4x7&`&OQmn4b$eCulFcWx2n-h6Q_9D1=rtk2q+BNf&53(nO-G*bVO$r=sft;ua+Esm4-<hmkBY!y2`^q}pxr#eD3dEf0D|A3O3{`cQx}b-K|Y^VVHy&_dR)>Pg&HlQYTjeu6b77xk8;xND80kX4AR&o;`K3H-W+^cTW*jCR@`&s_!hSy-#uPNnJrnyit>f}E2iE-q<|Y7I)$Tr#Tx7f_A}-3Q^fxB8yw&c^gCq}LEXPwwl>T&nA!QcEbo5WW5|6kH~&`oqjD34Rsw2Ozh6k3bT_x^^aww<LmJRTPZlEC`ONY~^$Z6|hg~bGsHIru_V2U6+fhqb+n)<bQpMfz4N|q1eEKqEF^pPrfQsN10t70-wi}M&d^hCxKXxj5wA;^y14v15rkNH+c0a6v61Irv0hjMvmIbdPV3{T5<n&25uap(){*rQWv>|~Up%N8D=4YnOfKTpIk}GS7cy1$bVBPMe_KoSO^!&Yc>`F`q$1&eVUF5Qn`dSV1d>6F6%TCv8hBNAEcGOLS7e<@#W)MR`0S1npG>^c_RUVmV<L0gm4|w|pD`O;NUP7J&T3aQTu0XS6-j*iOBk!WMkJW9*FvP^cAzm9Pr&&JkCl-(1C%SLf$gWnPPDZGoo}0M|>1V!N{)KGt-a#BS64aRmg+NWS*&`lx%<li2Byfd$Rj}BO7%(eR2np?^1}lLbC}|{hXPJcHg)VIa1!B`i-FZL_C4@N_d|8ooZDHMauy-GQQDCux2|ZtwOUkZYbM;SKRNUZUV$!IUH-Y?~F2)xfRzx#zK|L6OgF{BeGF*gb7)3tfFpzIcPnxuSh-b;P<v+<YUVzm_^#?DcCtSS8=ic~m@#Y90K4P5LWd<yxewrD<YPZRxszgVlzwuQ3=#XW_C91(Z<1`uU8Cfoj|Lyd88DL}u?VTcD2$W|6luo=Q@zI33&UtoRJCw%ggx&0cJpd=_mO7B1pA9$c&cFE|CYWuA3`|yA>budd62TdE%P}<_YJ$ooiWCY9e(g*nC=zgm7>~|ZkO#q3tlXrO7^{wc7`XtvB{G}2mJ8c)s#Mf-1Xdd_yVQB*TvFn2pD-U*MEooOo3USof_hDWses=gG&k17UVr|ch#!E?Mh1R4HB=X$v8`k;{Ne%3pJ=uZ&U|L<diBnee60l3CYrFQ{*gKiN64BQ4-lvI#^;WKv`Kfgb}hh+G$zYg|AJ<qLNZ4FKwiDBUZF_PkB13qBhrA(<K1%dk7AXaYhtwPh7>P^%u*CrFb`NsIu~WnB(E&Yq-16vR}JwoB>$4xaWTR8Yxd2u=-PO(R-?|2WthO=c1cGqr1<*gZ37CBITlL{{DPj;WeIA+TTAAZ5fnTzVCqZ^I^r>syh1|I!ec>{86R+_%i}V_%C*-#v#Pq(H4F$$M#KInpy)Z-KaWe{IJnRlfLEeQ>}Iy4U*B-6tsQ(Yh=NUk&*(*LvL2py|5(i`0s?g-f8i;kux*V8`x7=XL*VJWS}Hc_O1_t2^5^h6;lx3~x)mcT-!?`?fW9Ps;ai4UKu`?j;Blf5E$|o^r2+wfb$yvFaE;Pp<`S_(J#l<UbMQ+>5se%>=3WA8IpL*Q^!8G=n5hz_QYU4~eS}=Oo6h~P{0eo~ePhD=qUG+W5Ns*qA}ufsu&6yY<KUxLoc_h@+@$Xh)RY5yITLP^QOunJo>l{xR>S-bG<0A+xdR-Cqg;4k`+#YtJ5baxgK6j_$C2ZqJmt)SE3~6tQ$lzop=3k+qaBs=KO(Ca3I6R;ByOJDjSW@0Cbw!B4iEp$EN2Z5*T7AW)L@RKPQMw2{+sI-dOw=(`k@s(PdV%&Wbod5h-^6Rxc0xA<UZLo0Ne#aETJ09U@RVa&@YghHEi1-$>B?vw%ZP3?oJfbiiwjF7)@1(jEvP3rf?ACgSmi*b+Fd2D<wh9H}~BMBk^3jQXT%vm!&^61E!nh<4{pMNi*BcVctrn-ws;`$|HN~5#Xx)sfk<c&0d6Cg)jv2<!X&h&5chSB8m0ORMC{B+{llLXG;1(X<MZvgg56<y)Xf~jPfc3^N5<S!6w`_%td~!)gRqpz~-!F-k7-%L`q74s8Zfm(3^(QnglGmH&{rlfz0i!&~2D~J*wTBkIRoi1}dOSCp00)>_z(NwYfyv<F%W)!3j(~`mqjP7%G*tLs7vInVM!j3g#r*BIz{#Qx*(|WjJ(cQl<wqho@2D&X&a<ob*xHfjw^UTCfRkC7Jn(9DUk+G=j7G%=(tn!QVDdGqOybHBT9NwX^)xiyi4p<0}s(N7}XLUz{jTZj~G$2gIfXcE;t>4v?z=ZCV8v1FTKql1b1&u5=R^q_OnlTDpY0oer~`QU#rK@eDxLH`Q>wjIf%wq+<m=P$tJoXl))&tL^i8H8zHtk(ZKLj@EU$O3FFiW_R0p&Q^w)_pXrtR(N0?GEKiLDip)f*Pzo7&q(&Rx^xl|fKNmS1b;)sy88eWH=Vr?3T~g=Rd8H7GR-twMH=+5ITEKK$gQkfeMpIpwf8aU3JPpOiKpZjhU{(HTa)0fCFX)>&1d=J(GOc>ske>qHZXd?1C6I>X|)N9Ps0w-s6f}yNv~}G8(itb)8UA9Kyk{ArLG4vdP~0qX>FeGY0P@&h;>E~WGcA+YQn}e6A1)r4?bCGLh}Q%0=-GwJ`8R2g8|S6`xX_ggOxKfJ#@(cy{f8KJt-i*=bElnPx>?^s=lp~M3$#zNTQHl#`7dtrNZ>{)+48Y?mxeXszQF523CbnHyi<Z({y+}Rl5u`(e*t`a)n)S$oZ}W1PFa|-B(A`tw(DKV%WFEm<t)QO%64tI4P%F&78pT0!(d{7WibfCIl;={Swb)OmY7p@R)?+3_NxzV_N59PSW7FWx^;2Vz}AVXfa_I37Q;gV;?jqfRY(rLWv-gB}IU%I?E|mSnW#xoCR2bPWubgjjJhlscA8wq1i)iW8s;6YT@wPEDPpqFH7?|ReZY)eJtGy``1HD0v@%vfxrk~8ae@t2gY+G$!ihDaE!!gJ3$LXrUE6l{zM7Fl<EF0)lLo;T^_aEYRS0^s9n@i)peIx!`f4sSDRZ{m5XIqt!XxxAWHI!eMej&v%$d9QR2GY{8)f9)&lwvft)<x8b~EH-=toW$Wl>_J<P=Qg&5Wu>v8x$g!43c25aN^$III2rg`7~Z?&_D(JgM)C*reEn((tLNJEXpnE0DprwrofZRM$!f2~EVJV(L}<pYNp#Ghys7d={SMATn%{c0={ja9fO;T!}$71p@>glG6(nYf(5AbNTYI63&8Hk~hT;(MrMlgkxAX2rO;2{d1z;fhr0*->=-TyHr_K&k0?^D6!R+UWO8$@zwY#3pf}D3BX}fEN7y2N&JX63BSiK<%FE{Y@C!6qN8tlu9VM*G4?dDFv;!^`Q)M%B%xaOVrj*k%3T}zLZeg$OQYEth8Z!OwpQY*mThOS%@(w#8i1&F&ol$?u&!f_^SOezz~8HyWT`zCOO*S7s8qRniePFC?#T;vankuQRHJ#Nm>y!dG-2hR@g&2SD26{B3A$15nXy_Qb;E=I4Ax2@<jH5RzE{`$SS^@fA1|jC8D1&X;il_Y@Ig?v^-yfmTc&_iAi<Vmyr|r=af?soK3e7eIG!Y@H%rQMF)-ouuC=k>VDoX&rHJx)Iq_-XHbwJvU7goHZ2zle)_(0VHgua8)EynLB1u^>6rme?3BA>PK(f{x-_Zmzk^3T@_RwVAIea@#4|0<5~nDp=D!CmF(IEZukt&P%c(C<(!7Q6zK4v?UyNj!MUlE0GSONNvNgt|^t84e?v`!#p-~pxETNzf=+m02Vf!0~fLu+e#FIr>eL?CA6$!CY^58b~(DwV44<D{f1P)hBh44_XP*#+j3N{Bw4#@~8{9C81Nl#*5sXsC9#~D&`g4cC_BtZukl`^ooumv<d7Y%_eR2AtKB?0&qv3qqy)d}FTU<gFIKRLV1n@l`~wDnnYI-KdD!nb)J9BzDUEX5QU)9b6I%{sW6_lBc|XNWPcH#hq&re@&hp#s+SB%QB|0ZQOrgEXK&O9a&fIUi6RzFkxk1Gh(&q%hY%0V(Ro1aO%<_ke@@w_gM@HY-N&P<n-zM;n<u7vn2NB>UjN#{CIQ7b9@kqFSI6=|k-5HU|gXe8*Ytfz*X(b?9Gbvr_sPKz~s6<*n-P_@z#f9@g&jy=i>RI6WvAc0VyKSUi~Nl&G2AMZycf9U=s7kp0JfM+uc{^r~#ny;!qJ9#ZNf6KEVLN}J&}NQF2fB|24_6n8C#6-e35Biw;d+$6%Nc0BNW=5ysAlF2gs*K_BjJ+jUozdi^RUGj+v&c;MsE1+HUbVVPKd_g>SlZ+qIopw&`hHc1rJ~B>3whlVrCg)7a2H|n)Gq82afWKW<P;n%sE)UIxgpYdBwD@;UT$sr>UVb<^&gVBTRT|m^VO)B^@S*?|{C;MUYhv~LB((&y2yE&Uxl}_W_du>*3lpHA?Bw6{lh<d#Vnpc&-n{qCIHcPQY?I_$KP}9PKCWOjq=}5I|J4DJa{OzV|2o>~^sXxgAqdt}0%^65J&Fzi_d3r53UE8o7SI7>xiven#W>a&;D00935`WUiH4T=Y;RchUizG-9;UgLO;jcrDcsz6o%!}o{@0VRK^}q7%Z+NtN)Qlx5emY9D8CpqNj4T?PtXaZBZo^&2?h|rC1rsN%`>${77FHDah4Nyd;V<!Qhr61eLv67=0ljCKlr4FDg$LBWbq`ft9g1W3OgTO)YA}1mh-=-hY0&e`SIxBfBk(k{3h1$nHOX6$TaUUySMPNTL9-8<zN{p^+=E>>(G@auoP{k*l8|c9poBMr1_X+Y8-~hbrZGu+cgW3<$_+#9O3_i7*ukhszZBW;mx=|g$0Gp=G90DTl>7F#xWT2d{btFRfxQS)&|ut9-9B}g6c@+!MxMXjcz$Avy(-{F<{Sip!)>`Cirk^jmx>gXiWIc3j`58mBP7}7kpX%yGzytMYWNfC^G!{qEjWr^MkGz2=wzL9WDzE%@`4fsMEzP)s|{q9;t6SATF=;#{|CCPP+worfCVr@5TZzO4b+c9V-U5CaPj3rG&<^l?XUlIz=AJ>-p(x%HORIBibmg1CJeg^)6`$VY+s?A_!FweyDRB(93OpHPtFnsCx;%Fx_TCsT6EM?N&T^tI<>c+}Kc^<t&6~m<2#{w?KQJI0oEh;&36iANozEpN#4eFm^Fx91rd~!f<~m3Qf95aP9o(bi`#D2DW_~O;&bz2zUf$Q|Ze^MXr)yGoBGXOyPONPOjdJuvW|cWfgeaGe}=#a|sATT%Pa6n)rkQI_d^xTDfLaRW{bMQraw6RYIj8X>0#U{0B_g+gDKv&<vCk7AxF5O@e<ZA&vq3k$KPG<g76YR#?EWiGBF>s<RlF2X6$BR7<HPu9nj@jE~JynpYO?_Hw}VqyglZwP{N;l^R-{o)W}Tf&_S-@oY)&oWTexhQ2^PGBj?*Zz~%QcOqvQke>Du%yjPgSX4K==G>*yk65@AyVA_2OdI0Hl}noUE`kcvy$13E-g<3^6&40|M)#<`0otLfnuPTyVNMaHd#UBBP!)rN=#z7n{wh|Sk$yGKh*f3Us=pts<q%(KC(epS8<7AVA5xVHyQ|Tao=U}66xtT=*RX&q7K*cJx{(tiAq2lm(mPKSAYIx()NZgA6dm-6hg|jAq2cOQ{H5$FiOQKN@I9dzR)Nu`n!gx7c6nCR2mNv1?LQUf=1(G#hpUlZ4M4N6EGIy*Bu;jVR6*@PH-aX{OeVJrz1mg%75##gZ2(EbFcHD)3F0ITUUstL@jq8Q{+s0jsQ*0a-5oO~fu92GytJp>J^gQ9V_4|aRa-|=wd;?X_QFf8=fPm5c*}weuh^vs=n`5PM^zKqh%(S1YZuhRRd<hobq97BaRo>Hk@L-lm$!43{Jw8X8A~fyX;&|4o?R|)_*)NYKiX_W!x*3Liqk+K?LO!c(_$zU%?ZYGUrN_iosl5<NL?^OO51K4lxQ0~V?@Mu#Zr`0CS(P{-x=%9&2KdnXB;0ToLi3KB|PEMgcv^?z?SyGp3MN@^>|e6`Lw}pixyIqQx%nQ(yj7Qtc<pK-_@m5o<C4dBYO<2C-CN-FKtHc%$iDhe#BtE9=&shyRg6Zu3w>ovhw9hxdn8+0iW_+Vh&&EF<YxPl`A0HQjmj)6f5^evRFYDVPN|%C-+)J@TVM5e4P~ibGqr)ac(8CU!>G%*)~aYTahv{Y^aTDotOu}6FV;00vgNd#{Pi|+1n$u*ju<#U+!b-Cl^4j^uJMZU}``SQd-<Tj9|zGtDv?q>DQMT@G0$g`&l$)Knp-3u8TsrfDkvor3LVz+(l_h4JnpR{kR*9@(PT6OzKL6e0p#kV=<Phf^@Lgme^le$<4!XuC6@K&h*uXibDNrAMU(hPi+##??%b;Vx~DEg7!SuhZvfB*_pB!rs2Tz(2S7b1)>-SHe`D4+K3OiSCgy=6G5dIP9wxoX&PN3=w297HnhnG&65(6CdKukF}!6x0}?!R&;~n@GWsx_a6KzYklBJ{gjr>gA6(vws8&&$Hc~>}I3z3d6{&?zxf)&|tLiZ{sw3NX6AiHYg6r6xYNI*6il?SV#^h+O%4(@D3x1>vtcKAc>?Sx33;mh%&1tovUEKS}UJ)nC3vI1^aM4BHgRnpU=uYG12E2sj?9|cP<x;IKp2dF~Y(Dmrh_FAZYvCEbWD1=2P;yL#QGR5&0{`LqqK)NrM*3l-82HlLimg9ZV`&xlgvRvnP@S84^yDqC5<X#64ZrcfYIxl`Ok*)~f@>}2!yBVEYklri`t<hxI^Iaj3XM29T7yoGcPYKqdl|g&%v_jnU3@-kG>rf?rv40Sflz|4Y9g;$iIqlI%e92Z?`HD|Xr51SK))r>i1PlHwjEtNVvU{Qr0F&&-q<%EY6js}uoU~sJ*I@uMD2OMVO4d71cQs(2Xg-Hg7!fBlVPAAYRzp1mwOW)^%j87J;bwiO%V?ZqZ=u3{CZ2=N$JS+cXDOZxD(-b$6&~Su~8yLAUryV4p_xHAu1LEl>r8)wY8p3&u#piLhb$hq!STsci)6mPy})}f#gGNKK|i0@lawOc*|mLbpi00fM9n>{mHEtiE^aycjN}C`a7)3y0@HlCch}b*g15`NL&`Tq3n#A_H^JK$KoKAO&&JM>w0-I&yY%X(eTd%YA?Z+59nFy0K_JWdg@X-U}JqpG$b;)8{+W9w4+qM1twTPm*uhJ_Z*l@Bf@5H267e+s49dgT|L|z*yU|Q%H{=-Icz85gKX;E$d<OP5apWg<>JNaEoESID%tC?<LHG&FDar`f8DIu_+uo4(v9asBB|m?PoQtI74ub;X}3JqEjAFn)a@HVttrvd0<A{9Q~y*5*|?M8SELt(-G`qdX>){5C`B2<XCkw&ylNi#_xs)4Y0jHoel#Uc;r0PiKx3B|n%<u(b4GFF7m{$bUvVtk?5zeS4TYy+gnmLYh&|$9g*G?VsI~XBq>W(SJMKshLX|~9rl_2Y=MI0#AO()Wa>^)%*}D!5bsp~58ruh%AnKfeF78KrVf_clpqohUpkhVQ=VMbU0Y*Hz?>waTJObC-UY%cmOTH_LT=IP=HhHSm_24ZBk`<JeD*X<vxIVjVpF!}Rb9YZ<7b7cPv+d%~pNMvZV0LhTi4|fqYR2JlzG7Mac4>yv8wvLY(kDo3V?-?(WJ9=?nyL-6Y6Jhk@T^b;b}8;jK~<|@BLC~UG&k5nVJ_2vv$^Hc*e6=_zq?j!-!`Nir6-ZF$r;LxTqsaQiETQK6LKh^!J9Nfb?f-!zI#9cH8Dr@4SRQ@!QZgJSS#naF`|SqmBfyknF=0lLlikPCDtlu1iI%sL-uMtcR^Y(sI&&cJbpA`oy6L<JOAB_l}V|*T=H=QAoyW{4G{`D{07X&>snI8yf)QIi_RVCTV^_V!o4B?krY#c?@jLoVate!|Dwjh{}n=|O80`oJrSp5V*ms63my?{^tuUI1oQj1X^S%LL9w|!YuleZ4{9<SxW9Z(lQhTw?0sPt)+isV*vL#FT^1U(gJFI$l-T_%FdiZ|?Iw$*Bxb6IqFZuhr{swH+ZaVa;$?J4Q~0-=`I&1NSV)SBgh=m%cFP~v&D;^5Ug|Q?hN#d0OLv0x-V-jpiAew!Q%0ajpT|}4!|0~Jlx{gUbI{z$?1w8sJi7)_WA&ph)+PgQ3?ru3S!c^~VB9Kq_hDdr`x4=}bSHs=J8Nsp$Bg#$LoFeY20@OZx))FEyca!ynRL6$Zw&1;0l^uA#q#aMYK?2b1<?EuqELMpMIr^uY2u2kMT4pzi{NqI?d717RMGoj-HxREP44hJRC>K=8vvPJ!Cu|W`~AzVyCDyF&^2k}3}@u~*25QC_A9@Wh5fG=w$bLT0i0)L<H@=ZCwucLkDPp1h#S-L2!6+kc;sbzv#AY+?kN9W`;{2<c~8pP58HD{Ez|V3gj|+3Z5)lXA`_G!*Msz{F)D+$&2Fp|*5~L?1H`j_CbF)L%oh2^#(ptXaZ1|8LjWw(=B;9uG(>5`qR}zi?<sg+>&P$D@h8c<5^F31LfEnup9zV3yu=xe1n*PR?S0!Hne(-c8oD{|y&-jkhup;1g<N!El6MoSCy$EGQlwuHLeXj#XhU6S++k(J%AEWoucWTwrAKyTj4G4fE8CST9RlrGw)ky5J?1G!Zz=gedSsVRle5$zD;U$Xv+Vh$`)eI>HKFvOePw|7GFR3~uGN646h#OM2;ODVKj8WbfU)#sHsXw2ah;8BUvYL(WRcvaBcwtqPr0^ch_c-;BWkxaoB48VZ6LiJD62#Ts!ui9;<_Wm;+%wrn<086W+(teJdZ7!?&I4J?ED(!1&|n%RU#SAX3u!A=%VhZ>J<x&{29Wq8lWnXd`kZ^tj$@kV9Y2!i<Wg7qL4n=i0RrN`jVyYb@Mk*ULuj_pYMo|XHI<ScE{FEJ?r<$Oxnmw&Pty1Z0lik#R?QWr<7b+m5@!Wlq~2JfTKlP@`Zxj{g>mEpod-A?0~m=xg)Vtm(b^HVXS+)PYH-bbg+`6sVtAJf#ai$B6MXtJzPhqE^VOQ2Z{{7zhU|fyeke324p{1+()*>AoZtv^IX#?qb^7ufExtWHua7x9ndy3AA;Hmd$UeCYDIFtQ_{ggdc%1_*|vS|&U==s7D`2@EQ@YL`vQuPL>fd8QQI5<00005>O12w$lDIfjXT*g5cB!lK5biD`%L%u+TzCkgE79M`3V@3j>m=Wf@*S0nPf`oO-VX&KpX%7D&TOQ0hR%N0UR<N9@3Ri$Fq7;l%LeJ-B9RX%HEPqBG-5*)IOd>w=D1$ulheK5nx1+kx}h?OjJK`JZ1ISXCKK*gNB)4G79K>3|X>@iN&y&{-ND$@A2qnDKrZD-CYK*&$~42YgHE`=5motkYYis=GWaW5}AzK&c&|oW9q#p{l?{|j3op8Ddnd~n<t@&<*Uuxa0DYkydTO|VqSOsYxG?VqL|xM!#*ahD%@CEfUusj(S!ke!r)D_b#D176SPGYNGXqkRodq#bYkHvi+)1USlO@t!Lf8p7?lg*E;ib1JgS}#<>~V4xvcw1)2hlYo4>3UMZZ76&=kWiipI$0<Ap7@tnpyerSWJyDgejvZ%%}^5xLD|GL;C`N0*G_vsaZcyZ;=VsC{6s^w^$9%GD}%h0vZY?KSN}i#}S$#Pj@nJQj~8guloA8`}cJdp_grelPBGelj))ekzi#ozQcjiY;v)NkV+)e^>MUCeeRDuz@904G575DRdB#;2`y^M^&j{TUniifMEIyjYlX^c=8`n$HozH{v!*l-q5ym9VXO*R6DoDfi!e>YzOdZVIeG>;3`N77Ho&)RD5)B-%@DHNoM%iEtS5LLAZ$67jYU62EJu0zZjV-Cv-ZePG@p%HETV(zEasIQBCQ1V-iW6pgc|;80-r&$WXx`z-v6YNT+*h$kef|uHs-?+bn?*%Gs1;eFJA!GM}=YLv9Z=?O;;}!$fpa70p}v(@ICmD4YQ!vdi+=)xo*XK4=?}r2RVg9*c488qh$L+IDH@!$#2r(yM-4R@(JM+qP}nwja1{Z_C?zCQAstx1V4ru`v(2Tz%Zun^OWQS%py2AkTvB5#0_E6nsJX_(~?ZKDAt(5~||?A}!gQXNy|X=9!T}&8ame?R2H}wKPrWK{3vdJO0!zsnj8vr;JGAcX)ujm{9=Aw+*Z}w-x1F)<6&=#lEdRn>Q|dkkNfM!??Xga)SdKajms^&zJdY*>h_1WjWULju~kaIeIXJQR9Q$apkT$mZZ_ixV9saXw`*wRyo{>ypB2$<PnZxScW8RSPz5IjA~{*0<99>C#lT^+__ngPkKm*Lv?N)CQ;tPee_x<&u-^bZ9x}gutIx36xIb9SFY>c=1GBwTtXO4ell{nncdxS#wTZl%!VFKY!YoY3#CN?6aoU$b)?$Yoe|M&_}UkQ$FQBDeo{)e9pz3bA>7>+N8jZBLhoE{LbZMJ2$9caoDcT&dL?n2f@v-D2@ra)$B{QTvjLy~-(8QVG@|@`q`$~Mp?l_$?J6o-97Y~gFhfIy-Y*6WFl3CcwWa%;4ZXG&$L<FsV_5+_-=b-2sLIEXEmdTMsEU)C)_R=YIfydcZfH@t8kQKHeLtU#+iSBeyEmJuzUx+_OE7rBt#%DkgCp&9_l}Sy=FoeZJ!u_jQP6KKKY$vz_dL!`Ap+i;&*y|nXvwOa`XR!pleA@D%u-MJ+>$Qwf%E2#ZnaL9z1iaSYVFUp-S^z9N>oLmK5+mNMszMu0z{RxO+6@K2SEMAydBv%d3%s|zV1-GvbHMYD3tU{s-q*EVHB_J?nc^ED8<K!6hRNg&LGp~dHE^RWbASGDt1v4G?{vuJQI9CFO)?2%aamFrEJ3Cx?WQ{6;3lwiz$t2cgU&pk<1_2=LZkae*AMd6)x$DI;i3WbYWZ{3wFK4g}z+~DHcf@4@Tkw6MbCO0MYxvz%cCdPy|I-RP9EwZiBqeL6LhFON;1Jaa%Ccy#5ZbG)$ixxF-tG5m`6Jg~ENhJw*tn(tlP<6ASb#{-mrd*cxa90QavqHaJl9j?_d+1!vS~Dh#;$*{&)=v3$zpxfCV8=a6+$j3+qgqiuu<>T(1U=?6;5$RsqTjTQe62~<A(kbXA2soK#C<Kp#;Iwh+T56;kC#>bo9Xq3_`Y5iu?>Tve+3E8(}?_=#LQN5VNz9$YAA1oS5I7rW*TkHo5=kcIqZhlfu46=l+Ctam?Lu~SSiZ|>z;b&b%^QbuK{{Q)CQ*W+%Gv%ZQ<Lf7pD9t*=gd2XPW>kg5SG0swNHA+uy^cufs?<}wE8=ufA%cO*vQ|6Uy0HSGtf*94hi?P~b1(oD79tRc<KcKX9?r5DQ2PP&;6@UYorssk&EWzmFvanVV;Hc&00S^EFc@eE00__|?>7jHDH}fo%%*nJARqfD`(!&&GWp~UE~7m|JrjN2ZRwTCTR)Q>spCz_k%j7pnw>%^j;KXj+&~HVViY+>+GY?P4`cW1_$07^V<}4ub<zSIUTo4FpdJo&lBEo`sA+4f*%#RMpVOsFOD0aL9;5i_?*m^qntU?0nbFb5ab~n;bxX}o^ixvSe3}Y8flJQ@6;$5Sq+eXpJtC~z+jzb_HHHn&$UJdJs*6bo+Y&4yl7dXcH0bo7aAUxI2pZh`bC#-%5<`jEI;ff10d^c6prq935-vVd<>;^Bi=qy>RiKX02i!~g3C7BMd>3^uj40KtTiiR#GC62$XZnP`p{a)av}4olQ_`GL3EEZ7WO*HT9Mc}|F?NHpjXtjiY9G*xl-Q3BUr|fzC*i3_ViCY$N}9Zp7=K5_eKCxC@^5IHr30qW##_MeQ0;~c1aNZVxg;=}c8ls}X^yjoZVm0Dd{tuoEqW2NLc&2}adAm7o-LQbx+X!op0=-XdVvII0KVE{03=P6)QqbSXZ67truLP5R;u{Bj<?&U)pdQ<C{=6Nxq>q!m8gtvb=`Wlz8KV4;sk?1<FeQB!0H86n+$=sNg=|PbKe(HDAGjvYIN4dPKf4LFMuAr4p&!b(u<DJg{6~F?%M`3O;>*p3>(9G8zmMdK#MPp<7l4CNqP^u1121MP_%|;!4pA3F00|Xj#os<<j2Md&TS`o3+nuOkRbR*;r`>qiq=peehf!EowNgqIy-cVpOX(k{Um7)g&O^PNwRbXPD!1^*M&54cg~znSJSuv!VsKU9fi-;IvsL?e#=R$OzoembD^8$`)4BHt)wU{!<?y0?|tDawmqDHnYfCkU!Wm9FUA=fO0?V&r!o2eIKf2O;h~?n<Z4v+afKF;=qStqx=kMw-LHtHWevj(AiY8-OX2%Q9m~r*wMN<8OUcGE0`%4wEXtDpkCb~+96ctOC=gYa(Up!GU%SG2fRC4=;<iA$lnNqPh+CGJqDisdDmz{7f_SCz{iFi!#3#*Zb^35q@Gb{(%|BIs-32^ku6AuD7%gpRiV^kq6?&dh9L0z0)meKeyB5o4GtT1N5+L(4Z8C^PN#IAKJ@_Lw@%4bqRpQ-Rs={=oXxu9#gR+`E-IL@r?Oe)RjOu>Vbf^J*TbwNKjVt8l88gx!Qv)@FqeEc;-(CPk8%;_4sgW|M2Amq89gIdgDYC*T`E7(*LkRnkjO6D6uh_T8&X$mwP*I<rq>85oRaa+#TO-!ST!B!^lJRDq%!^_B=rqcunO7&MNVe*?ECkV)>NeUh1!>-Hj7K{st$iR-y@<z#LWQFTbiTQIXi-{Pb3<Mt3xTbOtva-GDT2SLrfAl5LMG)#2|cvJXk-eQ1Bw;wm&P+Gfx$`X*JTs+ElyQ4#U+<gC6S~=pf>cvSjqyw?#34+DYg-+DjqEFu3Fo~v;AK;w14i>yC&~Oko5e8=MoIPVjtF2Sn*_wVF-;Qi-~j+QGWQGIQBwD8o6}8x=Ld66N%(}JUDP8Wjurg3TY_9Jd0~~#99^yVJh;dSZKz8p*i{20gey5VOnR?ZA3wV;CI;wp!Z!o-YDkzrK<1B2W9Q^M<%Pa<)9t;j_skO_K9HDh^CaD>_l>!P^p7dgr+Acv%P%9xpTinU|nXj2nfv(#j0XQZ4DDF46?3q%f>#DInM{l8L&F4^X1ksf>a#AZPuy#-C80D!rP&&pmGRhe<`PzC>)*q?Oik)H%jkD1LAO-i}%|P{cSknMbo+G^K5(&?C}`#uSCa~2-2=l9>warxLuRQGN@D~6-<w*arA2++D;eBEvf&9aT<-*hWjhRI`)1)3Yq+@a))#FE+XOLpCv|CtwIxGQ4TagE8Xez)!~bPOGzKI`pq|7t42J=MIPEp?JS;W7E<bw@$o6v5q=)=Rm{Br<TQ#DYpfP(SAHC0ra)C&4tWrw&<pD8b>&7obx|*b`WL1AGrzQ>-H*|<jz<9|swRmzF}U?442AVG8Qk+P<odD7(a1AX%DJ88R#M7<^|L6$!T0B?Oq`$JdmJsjCl4*NRD%3H7e34o1E>F2%r7|(!mDr>=G)L%-^QwB3gH73u^%(x;W7J<b#z`A?q0T}2O4lBo{UFo_Lo{RFa&k4$9zq2{i7j!m2aPCf%3M4xaSMVb*wdHM1$U@5TZgUjkMu2_s!KExULFh(z!`Y!0OT-h|hvimY{;^ma{7aOQIY;y=P>hdl%!v)R@MPtR^Q)MZ=0&c=h=oFDr_pg7^xX*>Mc%t8A5ujc|b7CZ8+|x-E{E_pP(5>0R#tgrKVh0N>@*2`Wjs7kT`u0W#5w15YjC4<yvzT)p1wWv<6H(r$=Fr~NNrH(>F^rIE6ewCHr`q6K+_w{drAK87pQHlwU}`#eZCJ||#Q{5(^AQ=M91^QzE6V0W3W(ax?#2vz)Wj|B0;UVwO+>%{J!x2@x+`v?U2gI&UX9Ua1^5t4F1V8>h{EuRCi>T>29szTbV^)n_C6E!gN?L}#2O@QCsvn^iDv{gS-JNU+*25l7}M|+_@7U36nDTj%wYgAc7iIO{g>wQ~gAOhMVW)D=4kpReE<1u#pNXM-IW(Jw=mONMy;Zk<1u+0nNU|z&ccg6yGado@WH}@R1%o{zxukw^36<9jF1QKOi3e6t8`K?4SFgvjb={bMlTFnPfyTI3iK-+G||F|Y;f9u+VNRxr(DCs%fF04OEG-B{3+nq0!iQ&SF<cv&VwpqtU>6q-`xjKyx;c!Ub1Tv~4f3g8MDRtl$T~gU=EIY>8-U!a%WH5geR2E$147N@;>ErL>%-fEzU=LTW!V^HM$O*L1`}@+gq)U+dnX#GAbImZ_OiRBzN==8&9d2M;DaWB@=#~rdMj3$r8my&CTUF!`U%EcrAS}*nXX49B1!prRu-2>~1%WA<>|l>5WVatvkU#o9ht}kDF7>k&AF2<bU#C_T&TZ#*n*xzlR*&qj&Fq%ZK4%C~Jjd3W%+QZaxKQA3qGEK1|2$nA(h0m?^6vnh$>hW$pR{f&;SjjVe>J&kx*irA*(@fFoFo=v5||i-T*ql3dLlO@Ov}G~3eP-aR3>39Q>v~VN6W1aGCvsV_^e(xX_;+lcSH!xsLyEN;6Dj^h?6Rls;alc3L7){bO>)6a3AY3vX$XhHLpc#Hv@|VbR(3L3Z+!pADl;t&Mxcg=LN!w@udlO7TBpX)l>vPH>pF`%Ta#fR>B>Kn)VPRKM1-pDWg)@vU`k8!2l+x_X+P1*sXHvn~#UZLyqkqB@Q}jk#%*PQ8np#Q_wMNIEWfEc$xvKTn@q2m-JibDZHw_0!jGRi)J~$Bvwq(C3^n9z*`DdLTTwAEs#9HAF5Yq*U!cfPr0Uxy0#QkT^TRIUy@Xajyu7pjtwG6Kk&w~?icJJA&4<o_zL!PZs<CnrdPQmNUIe(0VZh;?=1GC?@mbhNI|k~nh7Q`Wk;Dt5(d~hxjJ6L+_<<dUF8VK^wks`4qg@|qUJNC|I;BR^(=pEUMP>&okLDr9M3ToQW0$@j85ffMzMVdbH@OIj|N$zZ+<g~ay=aW#NXS(v#obm>FD0X`37+_|ICk!y-Zc<C!H!>moQZ?Do;kr2cVjIqJ1#?6;5FrhdB6_RF`tDT#y{1?;7xxy4+69SDO!xqeI{?&U><sBT;|It8Z#Dvs@#bTF%fyrUtQ-m9*f}>_{M+uCtV36m=rj6k%^|aAh(bna>d$F?)Z|5BW<VvuKuR3@OzAVT^m#Y)CYS?{duNacYLoSx{VSFMg7*8dS&C5PT!lwwN6yjh_=c8u|`L4y}$IHsU}>b@x~6el5>gc)R0UALN~QX!V1fOC#JtY|&?R4OVvb<H!r7ITo$#7?=ZP2H$?Ud$DqNMd~!1xF-S<fs>&QLR>f+Lod9EO3AJqkDU}g3M=KHO{P(O@}Bx8UfS{?*y;m17Vkvk;(S)L+eUcB8AxT$sWM{*B=Z3;;)b^VGJ*@f?(NeboU%%*opLx!to>=$5s-UIh%2FfW%KK@J7iv$5N?t63+hCoadZB44Bw^chZ>nyj>~o%f0vsNqsfu5itNqOClG2-4qfq}3IJtz|05g;sPLl7@3xN6qHI@B8MIk)pC;=ZdEx%QluSQI5YTPm&dfz~rpNO1JdB_WJX)}6fZ_x^OGC$@aSc+Za@<H*_X*zDW+1~1^ni}v%UN^bT@7I#Ai3i3>9R7Iq{xBwunV)wg_qGRj$duE0v2ii!?n;>60hE*qf1!L*Zm{pmw9MaG|L65Sw`@=J&|_@+t?3Io14e@O0Ze|f`+KXA~WKAP{J3l!2SJ0<*<qUBsfQ3h?I<$yi&{2sM}ttbtob2i~Noz?`O5bl=w9<I#_I+PERgX%?Sj?121QtrMiegwA=ns8+R2g8$Q4=R9IQLysNx|%dYel?A%N0PhQu_`O`QSs9Qzl!Ln#wnKK<0Hcvf+LWfr?K)wC_C-Wwq6fmPgRo2YS4%z}pPwEcT$DIO6<l}=6D?d=Z-wefpQ%vL1VMmdOunU1cGYzLJIbSWAv;9;DoB04Y$@5V&;*%1k6I$q|1NXb~^WyVdJei*H#{bqRTTus>apc+Cge;cGI0n7_uy&ms^Nd|RT$$qw&0I{sAJPC*um#>lBn*P9x9T_&===yIttW%}q<Z8>d?hQ8?mPpdTI}y$P)tBB97}#D2#hhk*e~$G;-x0Q-%=1N3Ml3qotpjZSEgIBxHEpneuj-adh*r9gO+CKBiIEo{AO`#u_leQ^8vMLS|t&RXyV#+-4li`k1&b;CbQgwR}XPn$$7vxEY)(s?c5$p9+LnrJ*2NgmD?p`Y4!3-UcAQzl0CQXYlr0Jn_vAwDVPK8Cpj*=ijXouQI+I28QyR%Z?Dnv#{uJ7M8E@MiG_uqqTn51$*D+M8`=UR-+(738+)N9&Uq)2-{ME!U?!ZmU}W?o8sxWBnkbb!AHQeV9I{Wkm=4sTh|{z~QJDwmcGZsm0o$_u*Cay3s>M^W!CojG<`PqhoVq720Dn}>p<Y5GH;M3TMdHD1S2i~9GJnc`&ZL<HSxCY8+<liRC>;q7r!waVY7z_J_*)$@O^-y}Rb#nZe3Jy(FN}}MOB=}2>6n=SO$$euLAl_G^m}?{2$*o}vvmp{c6>vqHhET~?`C2X#!!G*(KZm_=TZ^0Pl(V%Ub<e5M#YWwc_W2S1GBTYdv5$N_c;U%_UDff%>{7n1N~sjFu!5|^=r%N-w)}VktMgSJ%V`@C5*0F0u(Zu#pS~e{!QJ^3eY2celA~?Pyfp260rD8G5(im??Z$TL_e#XJr#7+0Qr9Pc~Z5fii@D%hk<*cBLNm-z)F^%>0IDoJxMrivy*N)w@SGQw`^Owf})j!gb@pYP#Oz*ZEn`S0T};Tf;0RQT&R}pk9XuIwz)pLB>}jdWGP(0-u-YvSg%nS2@ci{3cO$e>0Pghf}XN0aN3ja4ak%6$u3~?((X3Uka-}2LX%0-!#Bcty;$ue7-xwfP|`e4W>Z742gb75qd$k05I#!51F)xOh6^D`3J^?=O(-ywZ)m<FtWw^a9K002T!=4dJdu1%kMVF`rHDz`mWM{IbgnIroFij89y4o8eWSV-s7*p8ZljEF6L3>;0h|!L4iU1yg)pWbS((rEfw)47q5`eOVz;2eUEF*;tG7f;wcCFDU*xw+*g|XKQ%&0USQN}(kY-zGc;Qoqg1ovf2vQLejP~#TQGIZi-&X+H#0M-qldWQ?wB&4(Q?`|g^rE!sjnSD$Px8&-ZR}6_5V<R!+bNXgTl4P~>z|=2I2<n$c_V-dY=UPnl$8yG<A_k%s{eS=2s)`ye)cTAr7RyTj_pIA>1rgeG%OuqAfiI0U9f5?NIqgHuJ_8R^>hc`tsSRi!(Cg;e8MgwXvfCG(u6VR#G*7s0{5VTu*NlzxfQO`nGd)%LKwVFT!S8N4#Nb-RA_zb+cF%P;uvtsc|#wO#@dRapd+5NK1q|Se+Sq#Fm%`f!w31<q$(*hc#%2*OXGO|sR3?*^Z6SN$m?M6#kpcMuqXsDj0!t&buEagY99s%M(vOgAWG8WQ&pD9L(mT<fz~>hge(p=uW;n}@GmBeJz_EfVIX$3si9O7@w=*5>lszM3{o!1P{WI+5eZrNqKV>;IFpi*%yQiKoLrHdN+}H4<?L=2TJ%BVH5OCbBk3=Kr2_O!V9aAVO#Y_0tEHzI2;y42qu#D93qM`Jwjy+ckd25<fs_4*gV3X?<#f&S&NpO8*-`ke65_<l(sQD&H|SieCck_al!Z-ZcviDM<#JT9X68tqgr)b%T~VBK)E&vGtM$iSZ{pXXGn*Wb{OoTxLJeD$M98ZUddUbzi4q^Z-tdXmIDa8+T)koK$qg`e-oucpeM8mT6n@z2-fUj5GMZLsk1SK*Irj{JN3Gkuo!1*NbSqr{Ff3r4xnb_+SiPX2_mZ~<#LOg_SJhS8B+gq!|4zZL;DOB!xi~X#wz(1OViY+^YE5fq1W?_~+^|BOwAT9d(z}e2gqmeYZ~IpEX{tI$>jelVjpeX8s0fEZ!nykKniIrMw$n*riO|!b4Ta91BSH6J;>k>~(t*L4cxCxi>MVI3f7WkT$!7_`y=ZPQ?kSYsk;&uZ96|v0($byjk7CBSpHu?h;dLudv`$14Z5#<8Hzg-$91l;(#M5>h4*1&dAQO<}^p4Yh*fIYEKLXYUA_orV0iOjs6Rbmbn~o^aC5G&}BEIbS`pW%)KJerY2IzJpIuv<Qdd%$N2b6eO781}8xnH<YAj0*RlteODSrLiww~p1WvlcKwRH0$1MzwS%qnd)U?gfisPFCO2Iy+=1@`s>s%Nd7!esr_g$J8~CL14(ZaMgoXqc%}2y&eJKL=h}w^`b03<rTTDcD>`;zJL2Ob~#WOjedm(3<cCnM*zEOU6@@6){Lp{P!4~BzTQY&KW^Pmu6j-3N>Vku#FY<06QJ_dHCR+Iq6%e|z%~iHag3-7%Kk^;06+`rRcFY^_f65zAq<Hqv5B7_;%b;T#3E<XyUj4Jfj#Fb3O?V;>!l$K&#gU=DJ&|i(SWw2%eWzWvJjrJZMz+_+>M=TEOH>EES@kq5LQbiSqGSKk9CjO6=5VGsOA#I$k%L~j?*6o%WMTL<5*#H>9Lte{sd9yM!lg($js<8AOHAcC+oo*mqvIzXr2L46WFgAeh9J*i>nZsjDnj@R^ft@3s8)>_q0(?dqg*U<>t-c)(V2zH6y`-1BLtnN5j2B^Rv64j4Sv+t)7JR){=Dp(w?U5O-?-ye;8}OuI9VTP>1*Rr*EvKTCDRLXAey{w4FWTA2nxErcNUl0tYINK>H80;)OlE_bp~t0xJD3;AuOfa$ZzD*_iZ)o}K6G0vymd)${>LvKVA{IRyHaA(A;Ek}6Jah-Gf5vi}w|f=Z?rXENOiV6NlMfCKZs@y}#gii5~t+%q_EGlBP2HCT5f@81^!rPXWarjf8MFG?892$RH9BdShb3e=ynn|r_QoNVMd+*o*++L9a!!fGWFCKvpo!rd0?PKe?Pb>*kMnG`vvw|XK0YSYiQlvR^~DnuyK&!%iWHgw^Z=q_IpHd^RpJ0wJu-$F%NuZ<B@cWCl7vE5qBvmSks@1yxS>nEq|=-P*SW3bo_TBHUTb}{c2qM0Y*;+E40v>N9+f=%GB3zPa0v?SE#ua(rD_W;fI-I@Tvq>5#Fta--cyJeCZt+!wLz~~RODjvo2@1}_#h@BC;%**enOgtThhDqMWB7ApgqUYIk3revzsc?HCs&tsghGUs!W#%q8I$|g1D+=^ecp~*-AK@DPm&0Lx;C50w<-l2=WH<{!qvx~<wnv*MxZAqn*A0i4Dm;WcSC-xvSZ<oi0lFfd4T)&GDhJ+9So7S7d;f4vHl^M86Crl<g9(t<S9+LIPsNmQ)DY@~#IG;J^?_?irzSMgp_+iG4XH!E7f-lzvUXrDZknq0S6*{w<4bHB&^W61QzJ523f@6l&0wJ-A*w6DBz?%Lxp^p@z#QOkM9EF%mWuN0ou=n}(rERms7003I)a@Jv6?^?RU!`%fneCQ>feO#=bXLnw2;RWSWwTw6Z;tI93;qNqZLBL>k;Ig@eMi(aeD#O-2rHauPwVKOcK-dx7#X<3pxm=PB>6ITizIIqnH)*-oi}zn|`+U2#}o;2K*&}Mmbrgm9$&Ozg}lxUI5v$MJ@xPxX_1B&i9MUMrF2+2a<MC<wx2j=_<i64nqg$`nQE9L&qGzk;6vRuIbAwC!91S{B~w)<IC8#I?ss~ZB~|Gb{1O+-=nF!>}C$a{KAPC^;}J;i)>z^J!wXvBDz|j3mt?Q1IpHT6bj2@o{9%2h0d4KMA77XJS4}JIn^6X4Bnv(Mv4F|>@8H7ta0TSIl&7_l}RLQU2Z*t_|CAfvtwz&dXA$2v~|^EC4SQ4WxmO6paS+#TJvLF!mB6_oow!w{W6?jx<*puI9@A;LzlTpNDf8lBqV{f0xX!NW4CF`(64YE>g;?4SPv5~u;IYXHpE@4c-`#;^{<D5X%qXy#mXSTdvL~VcXJ2nR#VGK>|+z+Kk~t=@bXq{o~SV5POflr$(@NTts~Snx1|BQ&C<_pO68UZQdt<z@7}iImMv|7A|mc*-UAHkvAe}X!TV(`xz-?h*nMvNurXu&#S3<hQBUzz+H+oxYORd84)F!-W>$Yvo~2INHD|Yks{uvEvq)LvdUND|BB<v`Ru&^|74hlY^iHNH;E#BqYL=SDlQE3Qc2CNXhtAVz)P9QL_I2PkDY=Bd#W`v;dEOYtwi=jBF%ov)E%s{5r1Kak7JgifRh47-ZnK5A<urrwzGI}8_;HTgH{A9*uoO}Zb1c=iY#&I^!jiK54+P=5ecm}Magr89L(J@b>3<Tm2^#Xw#QgKTSDnBgLOsjnD>6u%Hh@XCp)k}Ue*r9O8;(6j^|Up%BaCLajw=J!o+=t_fxh&7Y=q_3<uE2=wDXhF9x7>Yvcot%60Meb@4Z*no~~zT0|z~~6A#*>!_g@N^JNo&(4OX<qa8n|00$jVx*A-URQ41EWb#nDJ)XxqGK03;KOUGZrisR(bn5v(_(8&%1<wwJTXo%MA(0+*7N0wWb;GRmT^O9FPD^%DN<p$|U}RymUQ`%h1KPt|Y~6khkQwKFe%uC_Ya*+;o!v*BQSqe2EwgdITE-B+B9mj0_*pE;TdU+H5$B*}oyllQ(JB{oL#~HJF@Vtt?o#TJaF4xBo>P*nQU-bo?JO!*URB^q&VuD#Eh3Z22b@W&bD-P|+E+R69QiKe6GD#8+}PtK5UBHkE}!)kjsU64wW1nfDs2R?0{HCS`dRQf^MH3;_LXye(g9|po+~KUuUQfxS&Uh@={tZ)Cv!J2!E|smXMJ(RMJ_hfr@GcWHh8AWhmFme5O^Hn5<p4%MAI2a4mML%ViORdwJGv|cAQ;hr#ZqqbjoZqCpQK5cw!fcZM?&tWf--_>qQNf&TQQbfFIY}3~6p&D8TlNZ+m=UhM*-uF#M|gF%!ha`D^U%C&by}wAz}|SNBtAS|~yjg|&vnm*%`Oa}Y{iFm$2@3io75Oxh%e+QvG8I8jOv5t%JT%--3<{J^OuBZQ_6;@Frc3Nv!ZddHrrUr=up$0;=_Qry9y)Cl8kl&TN@t8j>LoJg4gr>2EdX~?7uu6!e+I7K#Jw{}Mr`_cvldVi|#2Eq}<fHVFehE<Y43eHT7U%21*E{a4DeA^>Aax^Sai*teux-HnEq4bcuGM6j#mK`2mm~b*jEJWp7`b{rt<496@ryoM7jzpTe3|X;|i-UO#poR&gb-&6tV4%mv*V4S%&@MF3lf9olCAO6?j5Qjh)67@sLfwjW&)Vg6&0MB&Mf`r-_%~$r>i|i(;SJL8@%{;7)qQj3oxV|n;E?3~6y2?X+ZwJpMq2jwK<pzTkV#Ye$NCp0Oj$If*6D1(;d-AfOoAXvj3xt`kJw7uwJ=ZkGfYfT!8V!x8Bi6%NPlM_cBqHDDjFP0*AjB!H^gEin7G>(`H|U{kjL{}^%BVuM(oJS%(6UlIXj!CP+K>~8u8w#(N{dh)KpG&39jJ;7K}h|nw{D#nmd_7Y<LJ?d}Q>*TKc8_d7;aaogz*hcFeyO;1H)wxlq0}?nzVju6sPIBz{WQjp~$;%;-l_AW|bGro^;#zIs5i%m=0gG@wu+-kFJP(=pxKrJqMaKm}5Dz!+1V)gN-*kpUzWS0N=PKXhGzpg}WWUhrtO%SQ=#7#K1SjrFhWM1jo^Cv31>LludG_}n@&40ATy1}_{x%L_{8L_}>1b^l<=<3GWwE8aJr1AoCS>1lAYILv3#=$c=APgeV&_K!VF*k0e37Y*GF-K2%a$emer#qZ9cjJc_yev-V1BgF4r*0n`0;#nQgi8vZ)W05Yd#>zNr*?IS2V1^&0yB<Q0ADmzwa;O_X6A%u7Kwlc`zirhKpc~?Tq2xoH&g}?Kt>fydbOSZaQ$aGMR)kFb-S$a{Ve-Sry~o||tS}BR?KK~XV%|Bee)k{)ptMn5PU8L-wj6#UVqAaTk_H=r1}`#Oa!7h{6b_)&NQwpYgoGE}UX4>JmgtG2O!Hcs%CWL9htkh{o*d3yp`b|k_zN9A0KzKpctCQP|LxSPa~Lk#Cm*mn(>Th`!>36nG?{`i_Gjgc6X9j!koKW3*^8088^kYn2tiLVdQV$YKn(XP4b8B+hXEY~U}~|3zmovahP)ZMGOAi24t%I7@6?*6n34J!#)qH<Y&vojo3t=z97*oc=LKHxTt*8B(5m_gbDXv3QBMfB%6y_mEhW(|RZbwWt+gv=xbO0gy`<1}izC(jyJ%`=VkZl%{Vy-Y8fr})(p97acGC=q_2i}$S5IHof3zN}ayuQ><&=qU@8bpvB{?Ozz?P?zQHj0J#Oy&QEh6x>(WUdt832jB7WH(wGSn6R&i+e6YYi{%<#i!fr=nTcX4+mR4y}FUrPb>0K4g(Ny%l;CnSO%dsH{NJg=6+1#tG16K~JA=(-JSsBn;9f<duu6)98(Q_mQ&NQ_h$}&HSp2(8=N#=dU<l^%nuU<A4UNZgojxh?L)FVO}?TfrO!-B(H@fH9!g*bpph3I&3bkvzvZYeDfkTZw_{gDbI?qt0&g^K5D6_v`Zi|#3)vE-IeOvjE9Hrfn6%EYad&7!wm@S&#cWd&;2|L<OuJS)W>KNUi}S9mm3fs3P%?ie1Sa_$4DJNAxGz!SmrO|vm~5+dw}oJN~xz{($#qYdosN}$U~w<O0<ZdzP^%2hac&suiQjZ6XGh_tRy1UIDE8!PPLZA)q>6dY`pAv`VAdrLz`6luSrh23kAjFSzYVVawUR+BFYuR)ePhlrHLW2k7{|Mys7OfR`bO4puC{#e=CA)eh@<j8$&dtpOK1v72cB!ty6D2K!KRc0GyF?fn{SCX3QT=(Y*&IL7tN)`dfj|wbUSiIdf2@wqZFw;7AUW+aVPQ9)CqmXr4k6IG6CeA}2c*YVir0*PA=n?t8IDRf5(u1CG*A?7Bc?3`j;5M?OXuBNkC22h+Cm$ki4GCo~E|6mP#P;T^jSi;nX3rK;{F(-k>zTY8-!Wyj!vRm~vJQgU1jQ+jm`HT)Ud${tvB#g+>iT<(tI;DA=a%te6^d`~w^qmMkw6nq>Torx<>f|?kiz{n|9ob1*J?6ND?EI=m4B@CHBqz-U1Gn(=O`j6mLNg|I8>;&!MV?y&ee)-eOvtG7ruRaEC;}pjR<(mW@u>DgY6eVwiS@go&uG<#&D33{Eyj>COUXK%?Yw|E5HK2?PHd=^eb9SfMlaQt(2W*WrSi#+E0Q1~dL}px#&hR38nRtzrMszOP7d=xe8o6*!G)S4x0U~=j>DL{|KTJl=CIvXprKB}&LudmQ;bworlD;i03Fy|i;>e;4i8dOVrKh;dVny!g?`TPCi0^3qF=~ehcTc^dP4!LZ1hFWNVc^iJ4a04C#P<14m4E9eWFR=|iWcm2v;zIU>fHqk<yBqwU?HvUP(}AY7eJ0ht1=MN@NW-7?h~^w8uoKV2^*q-ejjf3O2P&ju-S&Tb`x#x4gZ^8ZdUyMtj;`2CuFnv%lNR_o|=H_%>5i|CEZ#AetFKT;XqsdQo%HQA0KP_lc(4K@rmhJy4RCz=x!Qqy<-aO-5ti$km=hV7McFM0nil_+b&?Y96>Yya>l-=|3J6yc3{#1@ic_8TPlSUoO;S0GNaxdyhVFAjnqkopJhF>=Ao!$8%Hmh2t%t#&;ysKc))1Lc&qsYfPtT#2ZD{=@Dl4@(C4a%*m&j4H0qow?quq3_1g<5DSb{henDy}l$!(p9#Rk&d|GKp2A$-(3z&uH7{1^SaVibqX`LOZ6yPs7eHBm7e*vsQ(L!lA*nuv|u7?(pAL<u|dHrV-CK9qvy)opi9s>pLEY0@~OSZ%ZpoJ^d2MpTiv$o!JoPEz?K(SX(ab%1)OMOuDs&qAD)PHN$I|iRG{Locsw)YmHbPWCo$z|6PApJh$^~lENN@`aN!MFGMzgWGY&=D&Ul_%+t<EejjH!7_{KYVNO9m+QO8KLy~`&`w#hp^WXyE}u(*`2q-#CBLYQf(n~YH7*i)}J!v-5S=3rqSF#%`({>^An@Xz^8k`vF?Mz1U4C7>WLRU4$;!Jf1?p<0dxLvA8|>`|HVh^0ahhpPI3tp(Yl$2;2;EfOa`8+YlNrI^a@_OeAsMb8c9PV$dS~{<^%k>KB_Rys2KPwB-7$Zx4AOnu)Z=%tIKlqjODQ){}X}Og}?~G=|l8qGU+4Uj4mcL1Ao(CsK96Iu<hK7XOwaRVokG&yj%0&)GiECW?Yap6K@ohf*pZJuyS`z`Xho5*q*qQx=f@elrf#TdhDJ=P<(lAtCwXVm3~o`5cI>tWiy#kvIaNd&_>q@!k44LkIpRHBxX%OHU=rff82UOG@}Y*;$RDcsU(@SLc_I(`}9*2+ePv!N%-6z<62HbGd_3pFp^O<^e6tIN^&e5^FQg+#O{f0hSK+-qRYIY<aZm<yW#JPPV)>Lqr$R8B($=kZDk7C3mdfO$dGEZexGNpr>&H4&No@G^j54y?1TT%MV}Y+D5=H`>u$6m&++YdJF*cXW|`;%PJ5!O2=JRG5N<=2R12K4H3`*UuJYNbxyu40Evt4yI${dVbN(ksWvImOC6`^?noS4IX)$6F-<ie6Xdq@YVf-NND5**$nsQo$v1MK)<LVJ|%Qd8{)F|qZ=Dd#OlVPUq1<*l|VpmhTafnn-414s!<XI_8!W1Uv{M$!{YY=^8)-X01C(%07Y&|3U9z&^l7?m>2{S`B3taK$2w?q2wvsxuk2o~Oj#oMe5toS(rQFl#Z{rwCiKc-b?#GR1fcb&z(dk>A&f$u>7Q5~O?5bU9q5-jN6+7qWGPq+sz7{&iJg1#&ci0Z66V)?nT;{;)#r`IO#VGNje#{d3}mx5nRSE^I<&zrE<K<JH2nu7O;PJ!G0zDMpOR|EkNk%#ssVu-=<&72|9fs%72De(s^>E>C-3Fc&Qfr4D}NNrtI<&4LU$>XS)_ik8tNEq&nj*x0C#I2!+=Z&v`5Hlc&g@N+yVR(f2ZUGslpcc)QzNmw1q0lE&7@{jY@ZFv)8njJu&2VXQ?4D#3Zr{PDwN(G6n0^QlzbNwfBT~?6-=d{Wvc!xKLO}L#donJ;ImxH)5&lMBw}Jzr&yGLc&)?{))V3t}{%A_l+B-c7qCpu0PMGqbDm?^A05S)#PJXZ9B~wF-=5<^JG8y?Zvh?E~PhE7Yr3<sYKt6rbL)q<ncGpF0^^E&Paq)%b&{DibC<`x(kLNr9JmA>Om~V@kzMIk1U4WLZf9)I8hd9`6ak*(Y<r04LkiuZR4*8c(szs7ReMd{$>GyPRNU`-3IP{dQ#L=}f){9@kBOP3XNbtCm7s;<NTAp<l{(lpPMS2>h(I7E6(?J&_*9C*<(is(O9&(vC20nJopI!~9GP!MF*v6IrB_}ebl#)VOl4&=JuX1#I{A+A(jW<#xX~9ij3ipr!aHx?xKXs`v7gKdXD9h{0f68dgNHYiRLe|xSI!<xhK&;m<jlHlk1J2-PEM)fsEf&RA1MHxRLi8wpOUhQ@L`9V&qLw4)EAW`{N}`n(n_QSJ?BHP2WyGzQ=2UU#k)iL8c;LPbgh#2*3QZ08+MbSx)^Oq{no+bd4k0UCXY>n5r|`gco>{3nI(6bEGE`EK>`fRR;ne6pyLWp~6Si5H>4aeoaTd`PNnwq`n)Ojl?7FnL)I>NbNl`+Yg6sr5R=&^;8sm|}cgK&+brC4%umFQ!{p+oxutZ!g$JccJHQ|3E2p;gFVAg0E5ma_N%rb_jIY1g=JUuZ0ZAFL!s@>RuSUo;Ba`u!a=hd3fiG*rM$c&S7IZu`p7~7&OCREOyFiY9uQmFaZpe~mxUX|1UW_JY%kr*Kz=ZMy$f8dvspPIBJYnN(RH~rP+EP@XPy$VIft7oqv#~o0P0Pi`;){Zmh%@Ir1NC=r1H85zj#8Y4D6$vfIwP-bY)$cIkYe)k5V71C)TV_<!hW<6(t;Y08h5w3fsKS(ICJ$Xu27;0-mcu00oNz@REPz_zJt%F1WJ6dEm5yPQPXKYEQ5OL;X~+~3pQZSd32z4L?}P=cW^JSN*{$C9W8&80D4tbnGKu0Fc{_qCp^b1QLqz23`kjzc?sDkq!5Gtt&*cC<9b`tNW^}sos(BfOJnQsow(vlh*IfuW^<B_aT|QdgO_FxgxTi8Ct99g*JuAdZ=UQ6OmcER9IJ6RN^a(v&M23m(Zn|X|kGV;DerL`BB9JmIvk;Qxp`C~t1xC0XdI4Xmv(;OFGfr+-l{^$S$UlUDzT3SuklU&mVM=CPt0==Vgd|Zz5Vx6<8Rbw*rd%aBqxqD6Xh$YLGA;shy?kLCtGCa3Lp0XhftGMIfzO}bwurD8*+^GjwtS|yWKw&KOC*6rNhU8JTMjs!tjpuNdOHK%s<T^|bqWzb=V1IbKtF9}a1tyD;8J=)Ja`#fnM=}<8dv>5!o$Uj{vlJ|^sse)nM6SHWoBu)D0aRzl*cBxJv;;@UUx6ZEeOT#Yb1)bU#4GD<ZY_DH@-!qV%WcY!7K`X9Ti@sNS#wx_qk&nOQyF`r5r$zr{--_QONS3ve~4L0k@7)B|2>pXN%e1i|@<FQtcMbJU~jqFv3DqO^szI^qQ2}F02j#`Bi83?%qUtb_*r!X?i6}y}jsScA7Fl9+#&Lw`A_JI$iCWJvo#>9t2wnT6?9|PXwk<%5A(HcO;x8x`Kxo&W&uav&0K(S)}*G$vN(Uy@;4BFax!0yeCDg#1t@ar-@pVK|j8?gqZRonP@KYzDmAAhXj)JhJ@B&<(jno7r4vBDGUG$|J1M*rb@<ip=zAf`f{INGnQotrV1xI9iNM*7*b9`mhODujxGxBOpGw*K+n9$WmQ3g`QwqafkdR?%0FUjhDUqgG!hCUSNYZ<7!X*Ir&d#0d<#&8YqSrLYv%0x^HT5f20etK9rFskxVEm5%^3MMqoIcwozU9|EY>qGgz{Vq1iR;oXUXAS&`3Qvno?rSe=-&R>RSVXIfP3mSMTeE*qD5(TG3T(A|<f0AFRc&=L(rm?JzlX@2%ZGC{lV4iLgd81P`p3cM4Kk?}T;mmP5re4-DIb998qIlZlrh*<tp`?{7-<GtzCzrzSY}*4P9Er3@a-lFONUG+bdM8g)ELmi2KRAr&4aZ}<dz)rQ338U$$&PKtge6(~zoWhu}fqadYYFb<dWdQ_Kz!$nk-Ty~)5>iBwqvvG(d4jGph3JX!D8m$w5d>gf~)$$sMTaVq$mo$t`fZbMwl65zX<r!Xc<~ALG2yPciSpDY%NYHL|a^3q#jFA<#V-~^bYj}iDDAEF63sR%bDolE=y%NE6x`|JBlfV4;>W~T|jG&HD_+H!+hOt#Pz1R0y_)u3}W5MESrU&+e4>NM0&(p-rxVqH8@F|6EJTcWlw;PvdNE!svD;S4Yi!p7!`o>epZ@yO!ARyX>SL6$Jo#uJ~bmcIIGY}xdn;Hy-Tzw%TZTJ4wuAv8)55pdB_0Z<03Q!P{9JWoJO$&WQ6I@!r7F3Su<^t{{IoO5tG<$uS&g0kH*}gP<*ut5-`ce3L7%U?KAw=X!0&zk)Kk5;H`1Cv6mr-9#f-K~H_C=C|JH*|lxt5aV8<*#Fu0<E{-FeYB2||<_<6%(FuJ>OB#w;D*LZYzi_ftUjrZD4Otgd1D$|6A_F9`8f7%wGcGlV<-fyrKkW$wV|m482=DItAE;<G3Mzg`x0oMT0m?7WZ>c3ZK)pG3^V_(nBCPH!X#1zd!=id2e#{l;4s7}0XF{q&T$3ePwpQD{DuhOrB|&$6C&@?tVkL+i;fuCjiCR0YJoO*g<?$6EzIaRx0@Ni62}lv2{-F|t+e%EDK3VtCA#1SNB=$XVEf>Ruz`ROg+|vhX@{<k~aV=Pu~$mk0zw$%~5yae;=RDg@B-Z?}Vo{7Hs9Ss_&KS7Snin1>11Sq=lS9zH1KIyCxIhx88B?-WYGy5uq@UjHtz7|I`bpXZ@H+Sj;*77>(|OV_QpQhOF`+_-?NcXDs4(tG$AzgxiS`Fn4n{o*ci$}UJ?B@9mkB?23QI9EmRrC3Y!495MA$mSV>?4N)shN)W-G*n%R0m8I!d?1fKU~iQ(IOwCgGx}m&uvEiK_h+sIuFLEr&1Ta`k`}dD7grk=p;4!FIDB&vCX+;<3geSUei)eq2^2T3f>8sRG{DP*)4*tPnBn)3Z7_*IiXmsb9Zadrh@*$#UMX2ED3C76^ddk4JGRysxEzii36<qfEW~H!J-B#!TA3+P4;~Xg<giU!R`_7IH2UII^Ubp@Sv(OOSarRKOR6+ra;2|d2M1qujA4Z(I;nw`@v%WK2=(WuC^z)!&Pmo<k4PyIqnpv5cRy#|<8)ii;N;|3{F3dnk|n0&W7#Ck{Z|p?nb|iO+QXT|bRQ(&?IYqekZ$bN1UiOx-14<VwJ;eN`8CFz);%de@AvFbB?ZAtPoZP`m@ay;7hwS}thIs)ELb3rlembuTIpBX_D7v-|Cn{-kv#?}%IN86xMkg>q$K9JQBQvg106-^Z2>Voq-~j-(RLEso4qX@UYT!;IaJ;1!lE47z(%^;l5|YLyqT1H>4o`QUplNhJs6AXvSJ8EpAu2~Aa5C5xtB>vT!<u;OE(wm=`v=OLcG)ec}qvC_A@^JHK~hZ5M0U!bXFVz6vN$`#6$ZVme%y$VK*XL2%_&Yh#Y$uU8Ad$c7?H=j^m`QZW!Iqgz>;u_BLy_sVhnq_jB8=W+8fXf=><woj<~#D&)i(^^R@P=I3%OK2SpL(BWOn*huMpdsFz|4nV!9rV93oab%HwIf$}VaTm0yYOBGpnqUJ!BNw16Iu;!9Dlmn9Gp~euZVn)bI&3~Fi(p@v@!7+@db0F7SE|rYXv6up=}8~@O>Gav7!$8h=tfSZm^}%E=;eROG8SaYT_Q8I*v)?p_Q)riP7A+ie9x?@ZerqDWlSZ5!$z)nt_U>q;;5_fgdQEs{9UNEcX1ePY<!6i_M_T+lVdu&{;0~>OiG9$X?sjkmk@w;r2(`o3{C$;zM%Fy2IQymOYBz8h|B0S-2g4ZWt%E(_dO{?C!0kHO8CYsaMp5Ck@_f4tpN+3Fn&cXQTQW-NfB#Q%pduZJA4nt+)qNM*+%uLtbI}}Vx47B*ih^>kdr_iUZ7H#iq;F3rPS&<C&*8w<#t7N78Y?>Rmy_m%HqKosjA(eMz_G8nWPru+tj}gpl?{NQZU0@iIcmkP>slkP9aR*S&W(EE`xiBD2q}xywHjtUeYV!#cl8!KQmX<Or>aA7PT!Md_Hx-)dDtqQ3<76I%Pda62(RST|u3E{)9{k``4k0<Ll&UgSiceZAr@Th?=Sm^w9Tm@%;7_cg}urvUd51+JGy@wRXYrT2yB`ST5>(;~HZaSKm|?SHe0oyu|gsn<K7(4Alv)b0lyDKmpg@M+B!}S*OHotx_VF8S!sD;pFr$f5)s|?I4e*7^uEIGWUO7mISKzvR*qLiO-=jl(AG4!O5?hlYC9_^@CF>fg+<!zg}2L17_mkl~j%Fw-lzK{;7Yt1vwxrp_Ei8#%08=p(A=TF#>zn5ZcF`mi}`M?a<F(kY2r>@avsUq7mbaWjJg2K;642((z_-bnhJ)ZJVeb;t4+q%3^(iaSq7kjbe~1?AyBnhS5xD`uFlPx?Q`1QLGqKpJZbo)YcI2Wq$*$5O1IDl|iU{W3fbd(E%Fx^Gzb~hn(g};BZX+u<+aa7L-1Neok1}5@5c9T;r$t0aOB`nEnTR&}orl1fr}2b1|QX9XE2=h|OON63)rQ4)THBv|ld5t1h+G*03%98`=ocp3rzMka2y@*HA)7mJ=in8RAU5-H8M2Q3Cd87Bbx(b^Ss@>9W)w`W%WWCw4~qqt!TvFz{_AORumq1Xh|p%cea4E^;He?yxLGj5cME>$JtP6dUZ-M}a2VqKhZZ6;rc@^MTHDn=(1%OOiuN->RbCPY0Z@rd?*GZUFLRhYuy}25Zz#MGb&(t<feHz1%Ss&P`}cF#DXGQ{>sHGyx&Y8euHmSP+-A)d8ObmY+XlK8wO8t1qQHzE48;9DqJ|@O(FM+~gHu!exg6T)*-aeLEgaHTfOEP&0_PI!}w}k)cG_Mao9(u}{ZK!gu$D7~ae{gq!DACO|pRSMi13u988l%+~sHH)bJv4@ndWtbA@16fX=vy8Dm?b_$x2V5ZO{ZQCzy@t7k7?{zxOghCZMaB96T%*Dnnk#F=qz4?a+wmUh*6aq=RMo9p?_x#UmU;>Zgi;$XB#0gAC-J-DLx8DelYxLtVQ|%LL!1R=hiE0q8>p^Y*h^<o^WwFq#4T!QJ^>m0_qEbn>hk?Ew&*vqQ!h7c3Wei4(Lz~d8Hc223qtK8%5HT5oz;B!MC@^t2MtwGyCHs(SME(HDA3kW;)yRc|R0+f1cVAtI;r_Pl=z|C3meMR|HJ>MU)mV{x>idQfV<m({Sp-}xds=Vp;WwGV=qF``4L@v$4$g~Wn9-#PR2W-Jy+)O~#$<v9&ixbo$iIvBz7Pa|pKa$+!ih_QK=hM7Hu=Ql#;eS!)#!1>_VFBGP<`6A#9;sy0|Jg=j)<?0XW-_4EaFv*78Nd@!t5??i6x=btIMA+lt5ue3quCOlotlS0~D3P46g+r@3+k=yG_cf!<HGZytMC-y|J=Nb}lEQ7n2A({w?S1#!PV{k??Jz!CrLb8_U;%d{8ZaYC*Hqh&^go(D-Tu#<qOXoXA(+<*Q=gN*P3*=h$oEGJ%&j^`Y`ed#NMzbBYRAtPHy-jQButYOj3~%D=>stFyl8*kNb$4yLRn)70|TX?;9GZ&z%0gz$i%hF-t#BVdT{fknQ4-zvvsc}5q1O9o&v^#e99U@@ReZ>a8sMi(ZcNmUMq1uw(?RM@O!S2^SZj7IRqL8LdmKFd#-2Xff$^g|tpI2-N%V3Egi4JTf}g)T)5G@ydS9lA#pKTG#cU8jvQ?IB_5QkBd6j15QkWeKj+AtrOGm{aj0+uPh0i+L9QsQ2Ki%wnK$r}f^8ufF<y>cq)@=DGZ1y}Q|##F}|Qv*>$ezJeH8ejD#YQY|zU4zk_h#aZ#Y5j?{tmg3qA3=lb6)z;Ozg1tuVvCVu{8wiekG(S-@-bcII0=57^_l%2!n_C2@wJq<O!2SSG{<YW)h5OOj!!`CoZerb@m3bi-_f1Ou@N7bP&9dnzXm3cYS<*{cX+=<Rt{~{rkf(eaR+E15HFc)Y1p3_9f_mu?Pcuj_kbZ4}IsioCLN^D-@BJ!>s|iu7j9_S7sP#u|4^^3a^$BniqbG22Hv=duWod!hK>z<bTt}!96{k6h6#WaJ7WNo|v_Kp==q*jiC5a)?;n2mkxh9tJDLHZ;s0uu$*hNkt*b{bUZuhnLBzWGN;?r$}RTf{_vBB7Gx?D-kj0qSq8W}LO$&)L`9OBU$cof<|um#VMQ4MdB^Ug<d+5pkCn%+hucz@4$f%t~zqvP<NG0w_YiGrbkOIpOH`<M^3BRabIi@+vo%&|Ca3LjK^U&R3C2%PrbZ3vo1GQ(wKqE>F-nw;Eu{9`nJ>1C?eRF`NYH?R(x-yF=-J;eG=8iVyK3Hba0nZ+LBpx73Xtb<n$HN#5}mdgv6O99&B_@U46MA7QioX8YBL+0#IjI==?IHn?Bf@Ol>*v+XT<jRd@qx{(00^*q@Jf`9i+`h{M0Uk*~fRnc+@pfa$f3AN7lURNwlW6^A5>Kocz!9}BVU#u*ad%8*#Pn($li2ww{TpA*`E8%(un-WKOqruu)N-F`$q4%TqhBlbm!rA(HWL3EI|lGju+AzCax`NiS{}^x0=UG-uP-8Mdp$5C7z@KoWA7frEEj$C=#Vz~Bx?)S_AlRQ|Hx>IT`sHgN5<vmFye9qM*JmQ3BJ~W4O*&xiP&U3!?Qsstz3%N!WcF1CDG9lTTSjvc<_JD?FFIRbzo!RRleC<Z=)mEn;Fr>q9&TnGDEOK(ZJ9#z~IvoWPqN8fRo3#wvj_U8Hpo@AfacKxZnHD!`){R@#$%^O1_eKvG{!UQ#S!rsy2*wP1fYWhg>kZQ86-B2G<-abor8m8X;qb&=OTgeHR6;X_AWiT%9+KQVzh338}wDywRO$nN>h9o*JD1u#6X=r#{8Uk!<DED#MAuiKOrtRC)tiWBEc)6uzUy{WgCnd`{-P={#sBu&KP)cqZ5Bs>`@NU<d!wPQwLx1jmsD`+OFtYd`eUwE)D0IXD+j*d^FBSwvbI5IoK!9*5i}4C4G0$2pBE;d~OINspu41c4wD8iAXlv7PODb0)khOA&@oP6$DMA$U_%Hz{+hB@`g7xT?KKjk)m*26-q|b{44cG5#@1q8YAkO1s__lhpw?1GSMBMedK<NN9uXslxD8Sk5Fk8?;Me(_HkM@8*YylFfRf9gwU{m85S7=3-I-yB0C4RaGTx-*7jJd_YW4K~6DcP>+f~K8Jim9Fr^K9%8FY1FyNCwU{jSME#;!vkk10;kp$PFv=ujm+%CY3s!{w<U&j+&X{85`ve2wNX23C$}=~XcP_|RROh_OwS<%Ajgrc6HiLnk3GuUmqad^^pz&O7^AxS@*PG=@<$mRo6f#^K&x8V>4yc{c_iJ>ZkC{Jngep4{HKZ~4K8sGkl=2t0^6gwha#G~^>Mdc5Eg4OIJ;Q0Cv6)zZ)G@F1#><wG*r(8G7F==*+QC)DHY5tG$eMq-dIOX4I`bq}{mp35*1^}Iv=V|mac;m(BA(o?%;XqOwpC_~*6b1hE{6|4?>*{xthWfNg`6eaAHuv-Jn-*%<2Ea|jt7ss>x=#UFdin-SE+XqX-6e+a4Hhy+jXJbmgP#HQK1@^&+xPlYSr2CqfW931^wV}DuIj9;=Dn%94X+7K?Px{<bchxnyYsq^z`%K0YogU4{aG@YvO5QZcfuyH8hfLpqpI0VT(xXFv8vjC=QzL@_>43J{ThE`Y)vMDntng0SFo6(?F1M9@+2C^0K&igsU+E;=I3I641K78VaRX=7Ay^Sn|qCwc<Fj$#LRnfnRh=r_jCjo7bl(gi@OCjDOr7`u8z|#H6GQeB=b>uD2?NY?T2hzc{CNy3Nht#<#*bfPdAXShNo8I?W&>%%8n)6ml!`h1~Vdn!8dac(Ks~6rem(N}Gl|y(~$hvsiIw4tG9<C?nF+`xc1Yn$lyQ`Tsv7FV3uS7a5dkt+cc)Hb8s(c9IlbL1MSavTW$hESnNKqJH0lmI1CUQdpF&2HGJvd}LZ=($r7G_g0#Eb@Ju}zc2^@LxzQ_3hKaQ^B6-FXCVVgDeDoOv8LX{ym@iwL(2q#a5msLzXDQGfQ_^P3_v~niOd*d!=T|*%8UIo<9d-y12|6vqU^&ThP|DkbNLL5axllaSw`ACqi`r>B$cywDxK^W2EN;f<wH*p#;J*!{~oC-%5NA5Omq=oC0R}~*gSnrb*SX?K&ZzmU-~Xu_P$VT`L97rH3VVoizM@rKgd*KXIIR(-PHK!3ocaK<n_WOHEHT<W^>t``L_236r4v)V;YLcZ6$1cz&yTwFHA+8^_@um>Ry0_lKFN$8trh-6$UD(J6zU4bqpF_0D>1y0?qbJl{3)vNXS%x&b#4--J$G@*o2+$7j4#HPHwWj82^+(Tu}r=*cT%~rL_z+oSCH!AuE8-eka%j_i+djB6066vC?|42whsk%45lZ6A8kFnZ~}ctG~~5YG6csW)0O|wDPA2#7gg)bNq3wYIoCgyzlFKH4dGRaT;3;_)p%diA4@<%d7HTYow(KT*Ln13=7ETjbmh%B*?`jQkNJ3@&U-SCk64{^44SnK5lNxUvueVJ91>ZtZ}}0)g9ISl~ttN_++`XhD;Rmiq~9pqo^xls<3dX&nc_iZL?8Gx}=9jm_F$l9!6Sf>9JiGD1iWfImE~MKH5m3(Sy@RXwLpU0I~~8_K<XOWR{_5s9tiQ+1Vk4|Ct(=j2?vC64u^Cl}yrUQrv#Eg^cdKv#M>h2(AaBZUxJW%E`Z>*a0PO)Yin|;RCd)8jf(&@-rG&Ni+qDhW8YfJCyzib|s7w!f4_H)jycHi~^GaVdyh9GjX`>3>K*QCtZ8FE^__B@+kv5q2~dpsgMPmiZk{h*^4V{AUSzgHMYZLT7SL?EAaU){uJ^aU=gRpLB=3ii12JV^AkB<-KggHg|<u~AzMqhrWYoGyp|LR1xbTmXq^Ug`n?F@<l0c!fS+HIu4N-==t7C5Heg>q5<(#0jj5qy9g2ast7PwDU`cxiN=3x%x(=)}35hNnrOJ)0D>SE(6G+>SG>=@L>KWfHu=0;`Dz9rmyKF`^2Cq3z`mWo5dTG$i-vbhkE;1MrqW3d5C@O^%^G@x_o;s+AgCB{i^Wrm>{-9F13;|j_^Aiih96URl8grJn6!82CP64&zk!unB5|j6=m(27RqvG3bQAA94>v!d$PJT9U__E*hNB06~yqxIP6xi{g1iqL8@BTM%E6Yrvcg7aWpXUl$2FB}KxnIc(R{_M;m29!P=-4di?VHd*3arfM+nvL<%G$<OF_bp~i$0{IGaYaUF)N6Y?rfLauaLV1FJwMS_&xoeA>smOAWCjEof90*-rH2|h&p$^UQ6Q0*{rFk$jn{6lo%gWyvl2$T51|*6aY;*YaI7PAn@`!%FB`)oDJWBqw4==`|>fF4b;V0nEnY5;R09NsrM{_Xck&~tFx+FPqJoZ>!w((ehaq{Gy5fs6GOcLMM#{^+SUlAe{4VqhAoou6y)1L=;}(wol-!xbx%1&{WU4(G8M;kb(eNzq{|W7Lh>G9Gi>3`v4ONz@btrvrXJ#L{mHy;Tq7C3Pr~ii@NqrX{>@;C9&ViyfJ%gto;cqy+FKQjjq~~qjf{mUm`TluMW=%1DFO1NQbrWSBsV3^JEM|9U~EDJMA^wd0)`Iju_53cI~uAOGWOnzZC(+mSh=Hy5@G)=Sk#C3X;mS!A;qN%&29<MV(%riZoTmvh9p5sed=sE#SpxKDiz(H2hZo%tULYlCk$CNzqy=z`mqQaIe|1v>=UuYOQ*S~|J5e9uPr(FAvs>sA=u)+rLEFf>ypS1x0uO<HitB!4OyVBPg{p}u1}!X71v)%tr}TiM*4(d?y`naeTu80C9h2ymUJeC<ikW*>+|bg%xpcSZ%6R@wk-wD9SXfaj3mkH(7{iD75g~k<X2PtXn*Hx(l<WWcq)03wPJHk=8D0YmSad4>@GglG#tmVnHV1P=*(!{>JvPZ7;Z%QzON0XWV6i8AWC+9z#{@b8)~@Z8|&K+lX}_drINjZZIR3ArKirsfPW*gftNCGZ2L%29v~bmMmW_33Hstdh`v~fj(XK6Y>G#ZWfuJU@>w`$pfmaw)0U7D^z4FMBHC?Aei!NI1S4#mk$DSOiSFesdJ>46yQztNQ%^uQxaYeW&~IX0ICUB*`{H-uoTVYv%tl;C1nZs49i)FGj($XDfGlMV%c1v3%d9#VvCK&eX^f3G5f^7`=gfh#y;KgRWoNi5u?Krk(Tjx$%nTwY59`78NpewYrs`^Vz0z&s#c9AR$f5zV;CBxe0`)}mfj6yTn=}dSc5Y0OgrvGc<hzo#wkiG}>(cc`92?}*0jP(_G$$iEB|ZyK^s&9jC+dS9A`bXCd3-pwXJa9DHRwj^M>HY=-fxi2B!LqFG?Y4Rq)Vt=Oyb#CejHMhbJ%2Vw-7dgo#4fB#pt|Gl+V@;jh-}G*whjvo%?nJi}an;ul6^+T+`e9SBR%NCcKe0to=E?tCmpwRr5j3SWdJ-sj`qOkGGLptoCq=+f>%%Oaw#05~0#N3DSW|9y=us9EGAiHNSvjd;bDeXXXjblQYYtVFtv*nl?d)dFkqTfFzk20sPVyhK=e(nPO<UXqFSYzN{$M{rPoCB#kv{yAJP1$`bB3yS<as+-@P$e)Nb>xKiCD>sBw<$n#O$DIzdubHdLW1>U1k1Z)==Udj1f4<H{0O|SUjN<ZRWCeq#08eB03Ja2NK-ofsgmo`O=`4;=8P~S8on0Vpiz{W8Nn%+F57vwHvDgCYls3mUjzxMq`yTxIWJI#R42BO1wQzmHR@$@P1e<9FCUy{HSm`cSC0*H;6gJDHzCTDwj1kKd|rqnaVAdla_flM{^WC4s;@5)roQR^|1M#}JkH5k0qHixBpcxu&#s3PEqKrsy#jaE%oM`udD8e@Edx#nPcB=#g^*w8oB!AzX~ijSl#r>Qq@M-6}@+PddE+qTde&7)eY2Hw;@i18?L@0ldGD8L}+H=$Yh8MQQiN+Hz)XR9aoQwL=(Dcl@i{^~KzCGmZ)^_Xn6R_?fB?UME40!*nQmm&tH+vpdt=WhTn(ai|*hc<g`W4{Ar1@Jj7`aQe~e|g1YuQGxT>1>WG9#%VPJcgdF@1OCjAzRbM3Yc17tYN%y-{hAF&aMYcBaee+9>i_Larr1Nq?-nIHirX^*OSJ^CGd~UM{q_&A3Qx)LZ5J>f5!l)y2D=$(d+1%V5bVvc<x5fj#lbT=r!_#Kp_t&7=nM$E4xHExV5T9iQ=e1dZlIL7j(dGf$%m0B8ww!ngq6$pS7LTH9k7z0}Q7I*xXMnU1qlK7t{daT?J<G+stS65z=pEA@yFKpF^=T%GmfScQBe^5NF2D?XkaEAdU#y-Dk|YpoX^MAhdi5rC7I$kKz_bxL^3EXc(Xl-!5HKNzRBK*+0KPKp+s1bKD<>zpaecSF2K)@I&$M%6oy?JW;baeajGK>{y%4jBa`VN5^Qv-M(MH)^@Ob$#R0CJKoX5mh|Bq-xABD@<HGjW!N<g#(TBnoMiGb^gc~SR*%q;GAW<Ear{=I2&N|!VeUDNSs;3~o-eCa8onV1pw#GG>>)j-#z~*xn@pnC3*#2ELxFy~McD*&{Gf?|cGPLKz}>bi@(XQTLj<W!a1HuVbx}xs%uE)GT6E0=62W?FZ~gL33GutYd`NC712qJPGr;7SMARbdrk(OMxh((*V{i*s+9nT@?@8k`X=SIb%n=(IQGxxpc;P)}ebR1IQA8?e8Ql&MK;c1?G+9l^C5ci)Q=EeY0N?((a%nT1xu(!Vw?YZIF?YTIk>y4RE@MjfcPJXu4!FBXV%A3<b&U#-lu;2GNB~0hCT1gJ@<KTC%L{QliJ+_*bCa7XmHnH_pTM__e}~eNn3c~KhU3Redn2LU>#a>$9rF-5vFBtOak%{z9aUZCzwWvM1`r8Lg~Ov5A>TpOJL4<)s?qd2E-0|YOdvbYu_q}Vwb$WRL$eWk%VmRV_iORBk{tH?wT5{I@v;mH7C}P>dyoIslspB<A;0-mOTht%E)1lu)3ec*4ktcF@~+iC5CO<fVdNEzI!{~6y^!0e066#`GLm~*d5r3X_}*f!dXZhuJel#n@miPG<0Ll-dVZ;*uYKSJy)*zrcKksIj6)^_UI9p02NkgHSLz#Bjm%>(TCJN#`H^8c=0s6?i^1OGzyMN5-)XEFozy~PoT=szbc;1`;hA<gF58mh<j`?hs6s@$VqQbIZ%Y7#wVBnB5n7W3rx+Yts)=e!0{QsFJLeR%t1b<qQ_DBr0hMuHlxJx$)1DZ}L1i$(7NEbP!H^L`AA#7{BU;Na`UYQjy=Z;%r7^*l1bbo8Js@s7NN!nQ|Ax5~uRQ{*t+*Ff{eDW?QwsH9Ky!zEnCUP5UF67mL}Oz83)je)yYS?ab0EQ{*N(8YF<hawYeW&dyb&Ga_;O!oH{1|f5bO3dYlwhhGlC>`g1hDtj&Ea?@#G`;3%}yki=$#rl*HL|unlBavA<3$_Zh^2!5KYBFAj{pBNah9w#(Kf>9P_sPd`O^2J>W?53<e7C-YK-fy-Q?eP0OO$?dx7?}uN1!w#!(j5mUcUgA~V?+wp+d|ohYIH+tS5}#<mo%_ojct+J}oZku&)is-4Map+de2MBS;Vr%Itd`=Ov5&(g(85}Su}ZW+sUrz+;1QiVhooWDDL&!dYBWOGjmM#iAG89KVy{qxGA%O(>&y*p9!f{Ld>4jGDA*X78St1r?a)AOg0I{|$>?y+YEn`9$MToNWPwa$7<sedT(oM>@*}q65#JcS&ytfTFi}GkSzneX<`k@eKFGh>4LmrkCdtISHjruU`OuT8g%n>4QNfzlCk1dBV``E5Cb>&&_R)T{BHJ5YKv=--B0irD&KaN0lr@O@!3Uys`?`)X1}?VNNg*CJDOj=s9i5?*0qy1A8{8|vF>-*fv;fE9FO2VzW;5Q!iZt_OymfS9P#33N;EYN<NQ?*4w)1x4qR;_wVQ(aaU4#@NrQv9>SyGaHo40i~Lss=UP`kpb?siA;`68C#oMZxOUrL^{3pK;Uo^^{9fbp+ZM#tYP6FJb+!jCp$RM$&6Uc)<bZu+iSD3R=phf|9OIFyho6JAwP7+;P@R8X-XGVEJnV2`~3n|Fgl-Y3NEvW$(0;8b9$q%cJ-+;J2oe^mYb+j`H4Aj|U&fO)g1>TgH9#y24V3)ez>o~sU7Z#F)(W(W7H&JUEFIO1qkokU=^DtC$vr%ph#2$mf%5^U>z0U_U~!NCg=C@M167UxC*1Lf(W>5za6a%VxMyyqv8r)VsK4r6R-n9gq9LWIJrZ7h|{{o1l;Q~J&AXa=gN^P?N1VyxaIjkdKV0CHV1!PPv<R{=EJ_0$#a@*&+S{h(YZSWU~`ARaB|NAYG$<#~_TOI^%LhcdD$x0f5(G^mreK=6afNRVF$GEB>aR)63wShtaNj)bSftD@BSvo^e!t}z2!Sm&0?FGIv3%5W$V-E%AJ{P6JY+)AZVFN`zVq(ELUmKH$nRz^yv#$R_U1)qioT(p-y*$u6h$`;TZ*{Y5$qh?8slVGpwhD%2Bk3bw1Q~<69faaH)rDTMRH1hK<30LEmpSg<;rpSUEM|ou3L~J5{;Od3nccTU`Tv!)Buduk!lxp!qFBT|Ww<=IFY*YfZ2K!1`iwb~ZKwMJNy1Izmm+euz^m>0gn^~u_;nL$rePn?kX=Niti`G>$6epiXU+M_NG!E3525JyhVKCC~m}aNcT_4Q#Q>|->WodA>MVl)9hZ7?~RD@#Zt|r6P3l~Dtm4!oZg&rX!dmH<lkf^zib*oSoboHV9^pj1~%>?0J2E~HgftAk?9Zz5=#Jxi{-px~ylQVRSNw0Qsw9)G(Y#!^ymW5&U6_$8=UDK>GBr_#^v^ishbVYk4-w=6vDxeE{%vJD84S*k%_N_3RhAl8R{`VMHFoB}JghWZ6CgBDP5HY6zwcl0mvjt|b@n!}TY0=9zmpZfzUL|L37Gf}e{0N(a=6~V}pbFApPW8(f0e}9R^~{gk;&Ki8WQUyxoD`s5oiU8sXa<>}9Gc!WLsoslw}!tlZacQ5nXTqlOO$lf9&Lid`(Z`GCC`H!A?rc}+;>rq&;)0Yl=~=6YPJi_6|S0sp63@&=r0&y8?8F`MBf3X9e4x=#P$v;m)&<<0~F9Fjl@BNt$MJNp-6}^jHek{JEHyf*LU@gAQ!*}1mS&71pA=U8`vbp<{T|)7%+@x6}_!bMVc;UTU6wQh)j}?pbm0IhloQpdl6fT6BXX@P}S@(Iu`$`Yu2vqRXCLTEy3aqTPM{88p|I$&GxREU_rPnp``%l3p!bgW&oM0fwa+xgx^vPRcJTKL<3zKxi>{D)ZZjcc342)M@YSKBD*3jA8ZO^LXri^dfPu1F*ybW9>p*wO~n0zG7&vW<raW<HF4d*PpsORTIh*bM8HdT+JROe8cQ*;qFk=<9vN`Fz+dLw_2rdVLE3#kIXDw4293eozmeROGnh%kCK(Y=Pxq$)6n8W{jlhsr7@1>P^+}e2ICzh*0+^T)c4@Be%(;q+{uM;a(~8iSU{~LYxwJjOh!z&96jtUSn~+Nbxz=cOXQgXoWpLFSp&9~(&-Bsjg27pvLXd_Y(pIE*dPMTS=q*Lio-;+EwZ9@(0heGvuoChIc1X|-v<TqQAZ*hyd_P86*Mb})1vef@X1c1*?HJcI;bioXdtvrMgbuakTC$IL<|b}p_qhVAponA!BZ2HV+xiN1?Xb(2YwDl%K+}gCC#>p5RN50TWUj}09st5t88sFlS(+}G{vV*G$CAOL|7HVEfwnr`^A&&yFbM@AOKUlzNPg?-S6}}Q>KU=sfIO(sBjHg{Wx5wDDhtAyn%gTkBYa)UFiv}o*u9Z9O7>Nfzw5n2DBf&0+E1$hR63g(cAEY<!a7%xQFjYr6Z;DE9$s`k>D#5`S{maC0epdbC=$a##MN*Ut1MS<E_a7(Xk}>UUJBpcsQTtIR&Hf7Y+Q9PCrEzwrZVlMi0_jm&i?w$=z^ZPr;?A5wQ%T*-08C+Q#)>-?LKt-b!dC2@iD?fG9WX8B>bH_4e#Y)0O7#H7%V7#iy+I<(!%{f%-i(X#XU6*mI;)XG7zCU{^CR867SGO426W+9dgtAIzW=rTIo@_tVOFbW*^bSz_#34{s`L+3E>LB0a_9_Y|s+!X{;3tt04aook~eggB>p$OD^~SA<Zm5B1ZuaMRK9C@KCb4QS2--j5tai_+2GTdXwV~r8{v4exg`;<h3gg_|?*p0+dF;lcYFWx`eN+%S|WDlzP%{3xyYKV`IUUWZ!P1F$fP}ZL)B2TNV0mql19SDnC;a7{b#w!H>V_i`7$&+znN%u6B^4%K(Yg`m6?qY|kWt0eVVc4mkj^r~@3dRV-zHRcw5)CtxhbsQvc$|393KDaJ_1ZdxFM|9|-|k|0t_nNo@j$utA(ZiT8UC{%>i0M`KA0J8UL2q|0tGAOQ>8Y-z|&7_*y(*0?4NTH+)LKk$_L@42;bapZ{Iyee!OCUDJMBsWL0QOgu08D_ELBP;F6^Dm%8UW1JZF-c>S{*ffjbT_nhGE!K%CRATypxiW5{tm;w4F>UN`wQlqC6erKT8>xIy?O5Y_S?j3+FOnT()LXjSrKNvOdmOF0!n(>(vtoC*Jd%JeCC#AM}j0`0g~yh4a;qt(Bb2D>Khzm!=YPkBP93O$@tW6}u3T8f!_QH#?VI-ZA|diP2=4$=WhCB?`}Q)LsH9ku)UeAU%32pYHRs!`QJ)P5SxKL``0jrRT_{Q5=ypvLr7nWW;kyrD_6BX`^y)cS{TEY%D1B;cywFM^9~A^p6e(p#Syi-QCN~Cio~gH(JiHz-+1Z$X?pWb|WexP4r<82ci#lN#WmiB9{+Irjb+}EU(JePkhL=DO^qJXY)_*<y8G_z6Mmt4zh&?5EM!b*M#_;VMde*36B?e#fF|B;Epg6BFac7l$scK!iNwn<!hE;Z3USEHp>gte*?|L7*Fg458v}~2@Cy@deuSsT4^6tqRO=u-C3Nekfhq&Nnau&7G{;KR3s=Xv(7?!C@2=oN=n^08z2sjsn%-UHp;54wbtH?M*r*x`#BgEN8cr79ep5Sl>Lsv_5&d&VTWi%t46AZ;K0TZ=aFDwXlPtI9*EPbW_ckYp%4EWV~V3AWAl)ITNB}I_;ODo?X+6t{ZIyi*wW?G{iU9MxpYdN>`vlz)CF~!5YB#a){=LZhEMvt$edU%PA>B2(>6X{&{jdNtH^~f;K+(7Rj-eaj4A~3a2WU~_-Me{Fo`sp@agDB0V|8iu-z;3Fh(Us#Un+O(lK##Hr@uM)RBe2`ZfVvX29EY1%W=6)=q+q5Q9yJf)0dSKO0W$Y^16P=PdM9jx;K5TdO^-WjbY*Gns02TQ?F+maT<j`&3!n_1*wq$W7m2n4=arhhk!avQ`LZ>F|zDwB@q6)wEhw)g!~`%(5d(=he*AWcIjD*Zns(?C19oXY+{f9=&mDd;gC6FQ=!r4a8gW=8wIo$t?Tn!mQc5o221}lX8pcUg8{AUZj>Gyj62RavCW6>!_;l8<7mGM7lRm0tg5Iqd))@7?KDj!gw?kNs=r~bAHwcT*88s5QAaK2;re$8MzYvc_ZB4Vv&h>siNb!L7ij<*3LczhR{I&c|l*HE2oBx-hh4EN)MJlA2P9JYtICQeY<e{pD_+`b5mQ%r_Rxx76UR@FuNl-xia9*>HmbO@$z4wa(ModRU;UA{xZ>%<KZunlb$Nl=M<9~!brM{05rL4@Nw7bK^jvMRDE<npRIBdBLQVS0Ba?xc5DBseu<AS;3`nXz!@ewvJq{_WWtFJg`BDUMkO(U*MSTa+W30^GROedPu476Iv*e?YlxS@@OFgZTr_7Spth@O)g{n=E$I0{XaX}esPS|}Ve0mxOcMk5BW4iO6iHR=8*zx9=yWnWOvlb=5MPnUj1^X~iM0YAxve2#hYCjxX+h|#R+3h|r<28ZR%D$ATAOD(b>16Gi6d1<@x~8bxC;6_cu)|yIIWGn?~pBmyM(b)KVAA9SWKqKH+90pV$}TP;R<|-*ScPOBJ+T8yzTT+ZN0){eCP>CuO`aSuI(Rd{dC(aha~>b6lZJ&uEwq6^eQwXJJO2vFthpY?+rHk*q^C_iOL8qLjV!^#PNI5X?3KdNd=OecwbN-v_@mUZ~+%Y(va|wyYIMlpIk-6u5WW;^uol0$)t!*<x)=eD)4`<&-cjNjz|_~cdQ1b>mM;z-K+kj6af8*(We<f1fvU%KFT6^VM(zzfb)dT;qM$1Rv6gS(id?-lbaz-<+9dAz*^$LkL*9|NuO}s7GDG(e)w2#AsVonsf11DzwiWX@B3hT$82u4MlD%>A;V;}?UM$an_Axv*)xiBA@o+o<*VoeVh!alWge*pW-0Q_KGc(jKXxGzU+EhA?<9VA(KWR)+tN?6)<PqAGQtO5P|H@7X1wtUgA)?YL*s`@GqG1@K?RldR1LiIt%T0|j=tpzl}9=0oiQPGRS$fnoteGyuWAS45|7aKJ_0{2Q1TjAi(}N@pGVumVGq3pfMwqGl;(L%+b?tcj&+P~lHp|oDw9<s{<aN9dp)OVP4_v;IuJO;p&U;*{jPS#@5X2WhB#@G-~iZ!{5~6FQ-%OaCYLPURIj~}*Wk#Ni)k6x!ep}Yq(vG(;>4JPx<Hc0(+Wjvd)N+aws4E0H;Oa1fsBXt25?MApY3anUZ;At?rwS-8n%gPKrTe7lst+l5+<Z8zdyfI51@uRz3lldGe5b5m!pP5MUET7=4m;3h``i@UA<U2Ve`Nqv1$v9X)=8Bgc@vhjHv3N>9N^FN1gDWc0DRo5Xc6tU9HuOgLX}@0OSsPmgy22;@V^z&{fLF6{h7!hqnaTu>hFk6H)0Bi$ff_c3Tz)yBUML(m<mRtqKzObm+!Peheil%!QCqQ2u-Tv6Dzh%L3uIH^hAl8aj>-GAtW**~V(i{;2OYj<{z#hZ0n5uRT||Er^<x>6A<5WHtZ8vWu7s2zMqFsw;IA1jr!&8=#lgyh)TeSnwc4wE0BX#vH%`QY|G*`m#ZLCY2zZkbrJ}a~%X6ie1P>0ek^~{07E#A^d?o!A7u@KWMtr#7#K^3Rs#tloOiyd$K_?5Mn;ecr;^C9yF9B2g2;_l>+>8qN{3k+kvBZE!M8|F|U0nkUUK;RB8Q_>|2c&&ma$0N#%9~nyzTV!a8brm2=4lRboDUlHjTU;otYesK}Bw3qd^&Za>+8!#!Uqc2q)iRNbqz-E0R0h`W-EA6=Mog5Kw1v+{(rADPyOa0b4Yo=Zt+__Oq`C%nk;yF04X0^-sw4E-9#6k8iU3PKrXU0QiP1NiuNOm-OiuzLXUP{A$XGu$33fh@#P={dd55Qw@QzL*}qqLzf-p7s%5r#cwY)1r%lxKymm6U=Up$SEE%fUfmN0nFifgxch6ES@T3)Brzk#iZjmmcv|0(eo1aOTBox)+d>vtITIt+P|ude<^w<_aYLRgdU6`wCOug=t2-wv6{9l0Zcw`pTn$vYz<w90Ww_ji(<3MqC$&j8>6$@+_?awD~FvhAVJ~4Mo61~JC6rW>@S1QwM*;i-DC-3uayGTmdxDl^8AuAAht&`z276bilG8r&oCI|z=JL>^?8XRy6ap`hs&ytnaw{lzj_~AKQcYfo^t?JGVt>G0>DYdcDkzvWnj9ugiiO$xyoE4R4<;2t&B+85je1#fzbOco+KfX%-n6BrAVTr#gq0mjC?-w^TLr$+k7)82?P`_c3>}rksm3Ivz}Bs3~z)*KA6KRn8duGQ=P|g<`NeV4$Q&$(g#p>bQXfB*J&2(AJlC24O~&b`y-OQ18vYDy0e&}Pi`^4c^UWKDP;+w<8?QMnr4E(vF!}Od~Vgz&2hz&3b&DF<i;;ljpY!k=SfIyE;9(i;(hV!#!PMuY^uB}$hI4I1>t`uAe)h1qWxV}pA3{Ci3Ao)&3w@#)PO@Mx2(v5D^MlgxPh0<LnQeS;1~9BOTwZKgXzXL;d$2L^5=X;jzEf!{Wo@Uh@Dc|e`5Jb!09levugQ7Fgd^#0i4AitbmH-0nfOugl*pMhm{=zYnoB&1mgF0#}nMV#%Z17Pbpeq#a_xpAFGpo6i_HKfEUxFUtHcTMm_d<3|G__<zxi|(FB7Mh^!#7@EuLh0Ms6;T?L%kTk1D_L=!+E>M5+!REe>q9`c8lNX@h@Wo4Oo(4Ukt$h?`((?NHWSm9NZ_m6%@%}RpLjU&qB*tySb?bU?cH|oP<ug=H72XjnU3{pXeyiuuJWmH;$-<J6oWox!o=P0;^GwZFRt`D$5#mQSJEsRFRyQ|L93O+LPJQc7-``k>-jYYCzjOQvKCpS&W)B$qBt>ym+c{ijF<*I$Z&~~I+D?C0}mECQ%r!lgTKyK;!s0lzoCy2HMo-!SEn3IC~R&dFsoAx}?%8n{+4aPO)39OM*yXe8sWt}MOBaQ>%%U|Ci+b_cCFVB7y9+LTXzx+i2cA-S9t41LHbvFGiRf)#H6e|MQl8=nDkP(a3GaW-({Xo9b+P_g@XLC9X;1Dr_BAxCP?o^<@RA9>A$Kg6`3@RPv!vu#YKiUx9B5d;MxkmRb4?}^BGo^_&Yl(Kw`;76TQK#n=4^wFZ9YMNnUn{mJ(xycZJ7NhLiGtE*U^fJis7$eyS<PTmsn27rG?2a>V0t1DE|9QT6bgk=?oR>j(NOAJkMbcYu7pht9O+)Emo5Iu>{JYbHkLS@6o@5DN^Joy0v4;--=j%@g<BWgK*IQr6gb}Y()~m$?5I76i?~0s5OmpI#%Tk-um_qw0^SxcS|*Q%0}4kYris+QMAK3)pI%^@`_>RM3Z48CS&B4Qi<`VbSTeeh63uTl-4B0y9O~8jO3-E@r%0fu6}X_TfYmdwh;ZH8VqIx|0>3Jvy823VY}T^WmWJaTnl0Xxw*9ZKCku1+X%Hb4jAokw;iMcE&$JGgt{d!x-`!kseiG7v%gVky1IC9CI+3>t8yS3P-(l>gKO!@rq6LlBYeF1cO5sDT77Kg1^0~$&kFo%h0<nG(qpIR@DK<c|Xg0C96jC?1C3IaAw2>dkeav~UJYU{5w_ogN)Y;}1N2(``{9qB~1^rh_AE3TY7oqEpu-!%87Q~kHeb0*_D0dwaJX)vZdtL2m`E41?-%arLV9D{oPcyY>H(-GE$)kC>;jzz?EPgdP&H+vDDZxuft#ZkUm-VJDb1BY)bfMZLV%*9MZ&9WFaCVm3cJ_iwy+*Z|<OIMqpg)LSEN}LG?BDa1Vrrq~;gAv_-hMeYLedA3)KwEE1S{;n!E0f%g~{CA(H8+U1!~uh=VrR=Jf>bTX_3=%V1cm1FIAcTyqiic_M5azG`^S`;D#1o7=rUJyW{NFytDuf)<%PiiZj5njdAyPb2hV~18vr#TXF+=I;0y!{5NMRhFRbEio$wONou5z@KFy62lqwC1OD5_>JDABCE$F#2g~#H)ZgJVCE5qmQBrcII3sL;VsVTnu>?@FF4g%Epoa+7ImPI>CSb(N2z}6br8(fSuE`OlDYU6$JyZs_zU0qErxXVF!SNC8P_lZ8KupLjGAwM@k?Yt@Iaqa-hH2t|UQV+tb0Ycy!bM2n(%vU;)P!`kyuhudQ(Urp1TOZ%rk(<yId&rG-Sj)fa;<H{EjfQvs4C(M<`aXCsh!p~vH;{K-V0`hij3rOaGwIYzI@!4mHJ=}!r<kksE?M-DgnNtL6}jV1B9QbEn0lQy=d9Yc#m!-Tit)#+9q4sKx)C4!6O}&w51Dj<KVzU^M!Q;$WT`^dAETennOxvhXbtEJ5HBLRUj_u33mlJz%9%rqyLVmw=^t02G)Py;G_CvJ;T$e*we}1!#M}O<S3gHQ4s-cNq7_UZ=PDfv8f;|Z^RZw4H7urk@ZxY_hd4$&GV|vxNRO4!Q}P9=I~+5_Oq$h7$(D{|Ft-%4}da8eYO%QFOzHfov_IHrQjmDpRM%b;kW||?XK5^&)$>el|#ivMwH)&+>_jr21j1iKi3J-@q-6)xzTSPwlYb+22&#53xx)+bh5}{ZjJBAddXh|cfx(oUydg+QObWYt&s?7rv|HZw;%zF#b8+$a@=48S;U=mX}tR&yTRIF=5<G#G*srBb#7|Kf@61M1l!Qf<(L7srxg@|Goz~Tn8pCTDXj!Y!}zl+I5>)^EZDV6JsH;#NZ;?e{yE5tQ0^eIkcgl~f+TUE>~u&)(vT!O#jYopo10UY*~u@TrX<nwv`Cfl<z$5R!ctbRLfpbRj4Lyi%pa7FN&e3CZOLn#gV^!+CuD?(1;$a#K7Qx}_#Q<yG{ro@ma*CH(~Xa?v=@ugJ>2ip?UEbprDIR5pJpKZ5h1XV3%Ty*Z;HE?hT0SH3ap=ouz7(yup{&`$iEP#S5wgebeHHB|G6<3<d!?bMo`gCCSZVjTm(jzCarldvybe17X4}&uDydAXj3PuI-EYWO^0h0IhLX19K_>0vD9az2rn8$tR^lx5>%Vkj#_ao03Uo`4@kuPpLW)|nw}^I$NBaw{BaNspH*EyYxf0t4zFxqn%Frk7TNmQwSJ(KL>~Zti4G-UhP44oK)WK@Td;fZ#LLm?7SN4r#b!<?uw&b7vco{7C)=@=eRZz=^&Q4WoR_52)D^WfdO*tnJjMbwOoj-1)hx17pj1T3pwPICv8?*0nR*3uWUan03>oxKanZ#u4u7k|pitX<M~V$Ex&LC~j){nd|Fw6IcwAg+EF+kqpEQezm7Z|`OeQCxV4}Rd80==UM`W<jV=G}SkbVWp3}MCw9gUxdCV4!fEG%})Bbs>~dyPzO<qR@T=WT^9Q5)kF1-#-+pw4~byd5*u1}T@FF)RvVeDHQ2BngB~=?>1-qRTvHI~1|^F$Z}#MXX8u^4_e*!@YP}_2!euXC#I$z*Di3v%@PVD?GpnzZ%=4bl-NZ#_M5K4#0@Zt5(4=f-ER}+nqq#b4j=LsMTc4@QzNY%UjkigtSEVxHe6zHYwE@=p3roqduD=$U@%{l%D}VBZ0%hlJO|wk=I5VNSgQ@F5OLqz6nFjLI}epAjaMXKAzJqKTt;w;;)SE&<mTAR`aEyS?k4nop7@yHFiR+QcwPRuk-L84AOnbw6XLF8ah{(o|OiKvLHk3{qkx>6!V<<EygY&u-M_;uGGQZ>Zw{25F|6r@m^isFEtW?3-yg#D_)2Ip^iuK!=tPa0M5N888fDOz5sryUczhbP^-TU2<^ev{pIf|WbNUyx6h~K)DV9;KoiBn21oAd6x2cGMd`VmFJn5Oyp7730*x>(B4r8aOM>ES-!AKgco)EzwErl%^&z2|u@pS(x{=g~#d3;&<IE^T4<MRi2jD<?Y6&`$4ei4jyz_1Xd`oKfNA(+#Yl1y=DGVVrEHr^1$919Q!ghgn>%$&grE594&(_oV<Pl<f^KQvu4vmNVO|HH@Mp+JXnHkNkIfX6t_$Jfxxk6e_&YNQ^Dq*m9x87Y80UxzzG)>~Z_bD~i*?Gj*;sLIdV*Oh&d>~DI;;L>EVZ=3+@c2k9o+5~QllYm4N=V|5gl>t8p@r1S2FSk)QxTR^Oiui7Aw^rFM#p7~(m)O<bggb;gnN^*k0sV=39Pl+?y?0-QKF2Y@+C$liWb6u!Afi|G_AyV{RPuk?irpupU9?yC-qgDNY@DQ++Eg#8V*t%+JrpumyYFb7Xc)k2m8I}jHZ>1Mj%;Ia!U5hmehVsUiIeYKm{X;{wDEYo6{S)+yf?MyGoBfC?mWm5XKp;0FEvr0|~3*;BkQ{0tFjE%f!*IE9+uPJ@z}@;b)n#LMQ~rF+L6;skuWkvFaKk3F{<dLzNH%m&N3z?w_gA_S6Md`WOS$8mP<|7?o4qrdP1DYuWq^nq5p8SQn%WWk@50H8@6*+3juNh%&mK?gRaj&mn!lSC0#~-&Kg_-F?+m{Orm@D(h_SJPl7#2-IC~(<;b@LFFS8)r!C=hnxPnKwv*ixfWuv_@uMW#IPvV@E8Cvac@~J2~$}}otf9u=7)yjl^Kq6BT%x3syGbSD~`Y0%qePu{ntN`wI3+`mD(qni8(ph+%KYSE~yiM3SOy9%zCn^%@L>}S3h+79=a*amhpg^JivC_5Gq8%QBsRb#_tL2RkuA7+qaCEuGV_70S*>-n<RF(o5CpkqS!ktV?xR={13VH@*6FTIc$qV7$tpEU#INhHaqOTVJJRv+^kIKcRsKP92>Z#JEn-Om19Gb3w1lKrGm@ERYm9V6S6TuGC5t;_#RpdfO(4%QEOt91i3Fzquf^WNp}+DSORA;cdsnU*!q038?<5CpCkY01hJ&vq#zy6m3L()y<$k`Yj!0to9;_@!2Sj8%qSN3;%?d<o81d1iKE#l4rXv`G$7&y@gdeEzh}&B7tX&sT4&&pwhQ3(8y)Q)@rY$PZVJe!@}Ln3zyI=KaJaW|$=}<-%<<F3%<A|+?A@~AHpnpFUx4*GR_>Y+<xHq)6U3AImAc&xe9PAEDJ$i;np+LqD2)jQ2HIfdKbw`mdJC78{(3_2|73pEEx%9Yj+s^RKPfP>VgoEftN&W(UwBOGc7$}h$j&V3FrBI@Fqu<Vj7UeJCfS{BL^p!d0@{^XE&?tpK~(aXbufIHR|iJ;>frcN;r?`pW_CkkyT2lEfo>Lnx~&w13BZB6%^vuHzTi}tlh^;fUXX2g<YM8yFfp#l>zMqi5<BJ#G-LDn*NEaG1yU#Kkp+x429b8o(}-pyOk%%R+wti23wLaEEeY~dj}0*AblCl?&~}qwC=JC!+9tfe+?~*`N{+Bv+vhSF+nYUI-G#VqpNC@W;xrfRjnB0Jb9s!kh}Qkl<+X?#17za~3>u;dh*h3*1jQ{1Ii#IQ8*ck~y-9B)upl@weoVs4|Ebh^V{mFH&%xMIM)l1XN$-Yrt~qT4NBF1m$q<mrb}bXjFEtN9qewE9Y-Zne*r1zo*`4;qGL5o((3D%jEGG3|5PNiSyKPwjp1aNUBYY}+X@^!lP312G#H}ICs<?!pF}(FDcn)<xk<Ti=((QDmc-5?@sCk6?%yj6oFhLOUh(ugQ1R;GrDJf=7kwPL$2zABF48Y`|7)u}}1g55cc6hH=XcA*NU(wTYLlTh`#NHS_z^W8lGG77&R53E<c-8_^({&m&{bevy7SlI!rqdcKmzToZz6B3W6v%fAz8q67?N->h4iH$@--AtFy!6sd7lRjwnqwJX&zN4!ko%_Du%)o_40Cgy@V-HaCh2beA_{C<`o(*Z9Jmit&?CYJ!d}5`Z51K6MU$L+(*5(a?}_8%jlT$}Ir6v?)`~L)_l@dBBtEQ{);af(8LIgn7)P#sVOwiO7;_WDDjVN?9m_=sWN-|;{(xI++Y!Qc7bhKz{X?S}79SxKaP_kfp}U3CDg4Q24z|W;#&{o(!#_pppQlyl5!5VOAf<G$tC75^EjG!RUuP^LmIT_ZP~&YocvsLr7rY7AAgAG(;C8N|Tn^Ykf|8UbFm*zEYszTemDP=gN9|qVGRpg~wbSkCmbo^Q)sg<5m2KNBgEy03L7_0T!>gF`2`fhA!bC}q%u*$IB_aP1xxQJgz@VTE9`HqVwdpqXi|ECc{>PggL-c(Jwc@2p(0`F?wT{?5Lozi?4^j;6h0>Xl6kJQ1lS$}lD7*oi2qP)=nlLXy=r|nK^_l{2J8_#O?o7QS=t)1?(Tur73g9#x@+PaCHw3BC7n?BAIl0l#G*TO+Eku@Od_L$Q0>ceo_Pf4bwU^D|Z6**PJ9*a~91en>My}*FR_~B$PZ@YVTxT*)Y#1h`Y<{W5tgl(0vBi!S?K}oA;T@MDf%*=_3O2b0H*(~twF^sP)wx{UvY^Sk0-Z;-*>2)6RbcyHE`hhht$q~=FSnX2QM8H1o9GGp`Sz$e0_TGjAv^P$E)f%y2?Yv(4`t=EG`f<|DuX#%0j$<wPRo*%QpME_>h9TY6wp^VE2|Bt0yOYb8}+S8)gu~2#ZH*fo}{IZT28SR$qEk0MKPs{GAo`=vd$5_v6g4Maf`Cjo4^ki2|tU1dy(l?zQIeBjX&$)t0$2;C<oAx=_%QzlN7ChZVo49wU_6?qZ%}(eT;w^klu{!PnarjsltS}J_riD!<JXh3MiA7Afz;?V`J-Jq)8g5vKnyS)%A4EDqn`aNIe38^6W}7)p+~7mq6!}v?sGKvd;Xp7fqqJ2D9_d@KxJ7wl(yh3@fX!<*QmNWQ3Ht`GU_puy!?}g{w%v(J$paH%*~7-$`~i`90s+rA?XZi=#m&IOw)PZKK{4B^|2=@z+7G=g9qw6Zo_R;kvLU;)!BYjeXkjv89EG@Bd|(&w2zmJzyOJKo*(!{51oLwdS*p0_ecmDljnmK056dl+|t`+fYBDZy%cf6-u$dHW9VCa4`@Pz!AH@elo=kh6+hOmU{f=c||e!;4}?}QkaZjPDz>QdT+oq@j=WA$82Y7f~eH$My?$XmPQ?)PHMY9q9~d<t7#<lf`r<4;wr?W6MzXv9d-U;y0w)SY?WKHkBPg4pF(+Q8mpyT>@_rk%qFRvJg#|qZ7D)I%R>PaPoyumq{a&N4%&KY2u~CDe?Y^p`0K?rY%E1mqK}zq=#++jq5iw9ArgPGZ==Mlo^pO1#oy-mMpHtXG@$JOLg1RGFlkw=krB<(oviG(R(1wA|C8gvc2g7|jxF99qip!cp*HNyPqtX;&C5tmGWsVDj;gCA0VE;d<;87+7XVTA8W+T_&Oa1bYk-7f=C>`iwg*UtW_4hxk&t@$HFAg_zd8giDof`@67yzkq%1{_UtW!ddM8q2U?U6MQEL<@BBI>|dvS&#*7vHm;QnzW7aPw0JT0~oO<9tE@!$fs8a2T+wE}OGg$+>vx8JS8rVzaH|EpdxYe^Msox427s4d*KRgwSxO`U<6QU%O}{sqO{qGOXody%0&!oHcfR7R34h&mqmi{41v=K}3TBou{^l@hbGEtJoaIeWes-XRkLGc(6aJ<`aX=xtTdV0T8R{TE~+z;b=EbXU?re}OHA5To`KII3o!QEUtyhn4X7@z#7~`MFP6gUaxF6rETNYf9UFs^Mvp4ht_z37ez=P6TJnI?Z56RGDvd^(0l5WY1y^wL~aV`Hpd<#FVpwS)g(Xj?>4xI8Z;kpiv-~`U?zv!!ZZMk7sc5wU7FncvK&q_=_CuvS&bQ9Zf60CS0Nl&cy|VRSute6UYE#gUvr~5cLDwGWVuhB?70sP`hGEqI!AJdYi?TK}kNWP_osKz~`rd^m|V6*Bjz}&bf1?sEIE=rWp1nFS=QkC<XC@NDp^&JW>^_RZSpDCj8E#sQ3YlqM_8Y2{iBlSj#%v=_bZKHBUM)3JPKG1K|M%DUACxKjm2VnSSezXgCJMFa)h;vtE5H$i6oXjaTdNx6gBq!U9dx>*0XBAq~ky!L4P}UJh!8Gqjl9gk3M+Vq&X#n<~m&KRj*ttTqpth#ACbrRpXPaP$bB6Qg%McGq(cxZ-KY`rcc6hT%5t_tq!?-<m@KBlctwOgjFAv)7nyu$39T1w5Im!GW=%6`uA%%A(_9!B6u$+IkRFzuoyBzB&gqN;L?xJ&#{=hJtdJ(#{h*PpjvV%?PvQ*ON-xERNUdMhDdg7A*o7_5sZzVXdz+n{0}#6jrNogFik%Ae2f>AC-tH1D87JR@A(ZhJ$8WPg{F|$7nZZ-R$-|wtnII>?rMaWsR~C|E#zw@2J$y^C8)CtDQe(^lE2wC5ub6c!Mywc?#i%IX|R0X;UUBZ&5>R{T&ehz+ya)<pOT*Mm7GUOGIz|HJ^po8mqB-)@>397yy^2I8&WieiV<kMm7WtO9JwLZkyN_i{9`zUnOgS(gnV^-4Qsi@ndN<o-Ws=B$_<|-7b*Cdg`Py<@1`DsQgIQQIi?%%DLbNMoR;do0bxHXl^Un@Vp7jk+@1=MZXuQzN}V?$wQG?bozcxA;W^u;&+8vW~L$q@dEg5bO*-d4f8_+s~5_rqR1F}5X!4Epb5h5CKe<T#a!ycN}C}E4l$=M5vG}Lh?oV#AH!>9V%M(C1dS};$YBfR*5>|L7vVGeZ=uXku<t9pR^kA1<_A(%ltEpr?J#W>f#qY+_P<J(%1Qp~5C{Rtl-NZNFQ#4hT70P@NM7}YYUMkKc}fp_c|5Ug-a@l-#bz+3R(>MkKqYxF&AvWratz=R?`SVC?)9CdfM!|1`M8iT5>Tdtf;;=GobFnm_V((0hvS_&nIWu~Tnu7?XAhK3RC|m`xU>QHIfdoy8JYd=M!II)fmA$^@X%%4SoLbvdZc(IZ~|1JA6tcccU<rHcFh)wrp<VyJYGR`-e|)+G+u^$t^@8C?$wU4X6l--k#)HA>l{yNP)(yjeF`h&2YQ7{V}o?9gPm>(Goz$D6_*33uq6ioTxgYkP5RyYzEPW+(kcdZ&0}#Q%LU-C06G(67RnxN67t$oHioWtI7OP_@Yz)&(M+*gz&rKqNhl0MCDQx8dm_o`BNKU`We3zNg*~vN@Vq<t)1Jg!W*aP>263hj*1M3<<~UIPo-oAuN;@CCQh0$tcCh-!q((0uL!XA&F~zW%+>{j@$ohujP*k4M1HnB7elyRG;!8xv^ip)jVbk}__GT%|JZXa9YTSP>Waw(mryoB6(vM~OqCoDZI^|36ski$;9TZM-DicNBR8Co;+$T&nl+f<q_FHaH<pt7~*?9vgd`^f(L<T?y)0?|`h>3$xhFmE_-H1L8{66y6bs!&|G!S#~tT#>2{ahLKzt1t=C14X4-+XVpSgSLbBGoATfC5x6ge*cp1kE@r73e2+#8UdjVRK^<1%SJMdFARJ|0=w8j|UJS6Cmt<g6m$I&2Yb#aBrU_Z6tlUy3Ud?DeH<;o!tt74p9#&5Dlz-eM;lK2Q(9WR!4}<JYU>y@R9#JJm88d;Gss(1j_kIOpn?UjPaA&d8d?s$)I=?FL5%23IH}gQfLk4!<Ch0|58`p00-H=JGj$9xG{jFnyLDZFR#F5Qmnc4oem^6>mf2l2r&UKvI@b)mS}u;ZkVnp0Lb}Zve6^aS2t^6Ah7#>N;#fWLiF~1XH<Xkid6)!&%U7=7EiX@?_ggF9(%WRi8AY|>lS>b_Du!sQ+d{Hnv;h1JwP9<-R^j#nTY(Ar_#d#b2beqpl_!L|BfU}0m5S;H<rouTgcE^7Y8u@rQkK+x1bMHu%SbJy8#)#-wQR0v!jz{kT)z`lDyKAZ=^+J$|h9y3Ai|_Y5+>S&g#SjPy4!@I*OU@Cd(}q0a#hwDQzCU?`bO4ufavhn;%oeZQ}WJD5@7XEdaEt#hm{`CE=eR_yj&3=?FhG6rUL6&4!S!Fl_Yzk0{Z_!ap**$zjm<uF;V~2}YdvMb15)p*!^Msquh|$SykD>FcDCDb<^0E_TL3`%@~PU5D%uOA~|tK(Vm7yXHT%xa2qn0XAq=3weR7M-fVrXzQqM7#g14(7hwkp_Ps}Ty}E2W(Dw4(Qy^*BB(JFngww$z?McZ8`Nn=6Zu7LAk(>&wB={JR#23G=lf+2@M;6Tt_adnVbD(|QHt7kcDZBF1(fjlw3f)ifePk1(-B}7D@^-5woC-1tdwe*`9n;We-`LBq5dto`Dx`LM@2a;qfF3anE}UjL+|-fy))8!A*3MYf$v7(e5;YJuYv)sjrI<xix8<^GiGrYs<q>i@`p~YDM{hxuGh<(`7_a<lRh*N^lw%P{Ry2QZo9@*&Y-$&#A_t#5fY3fA{KSqff)5kXHP@CatqM*7F0kI`D}y!%NgEq`4kn8c=)8g)G~P6O_F>C6<~92#DV*YzIdi1OXEA%_&{fn_)S|l$2ymOh4Nc)w>f#noT8wTMqszLIJou3i+y0|P++BKTXz==qnZ9@(uRn+eamI=aIh>CcO^&-iB|Fpr3A@sc-&Y;u{dFhTV-q><P5ku{o3>C+obl{<~>K-46=UA%*ltYT~6PpJI=LP*@+AmKSR)-t<VO_NRn8KWoyU3QR0ABcHP7tg5s+2A^xnX+pBfv>IWaS@P^SC)uFS~O+)ho=AfKSgbrhka(k>38E92Aqk?<|AT1?w*9#@j7U`e@Qs(hqa);O{W&!t=%MmNuq<#V2=o%JLn}PZFu}uO;xkJA^*iZkA&|4JvvdjS+#0w&evWGY^s2<8|!icdHn3`9qwC%SSvFnD4zclb7Zb&dDJU)7;wHAC=;EAc7T{gBmKOXD@%4{v(EtI|+xAyz7MG!JH4r^FDvVAT_w(Wb+k&p<0Nn1t8hb?e47h<Vge_M@_0gqD;7_j&NIywwQpHS*yNG$wp)-sSjMUv1Ti~F5;FH8P8{Bsy%D-o@lu}0v@$wfxzQ!?OEW7=@p7Y%6DUz+!ZyhxHKzUsirNSvy9d>~iY{nr3Ib)lS2@Bs9`hOo=`9*AKkwR|Pc^u3PoS;&+lXops<Gz-8gZ#4<IrxG`rGyFZYm<B6FHxCWS^HqP&DM>E-#Fjb$!5v2vW0C$qd*`(3m{2@*dUh2b&3HO@jFlZgK6HO9%NHh1v{3QNRIrPI;!>hXyQiUWV7mc11qasE0!GLI2G88)MG~bwo8`fGd4qchaP;7_v&s*7(zKQ1&gRCJ?m{fHZ+f!f?%r&-D_bcR`i<5yIO|*6(k)747%*GHT1?y7?BOkoB7a=~R7jaJ@6RC!NYBKzH1ck<I}@BforoMc_}W}4Tlo_nvj7UF`2}_-c=e}GsyyU#rCH$}w-s+qo9bGY`<-{>e+ItCz9}0EFOWxpx@0pIu%N``ru9twc?7A1FZ{2`s&goS*@07$VzB$6E#Krg0$BQ|6LOPpgP9DWg1fU1SHzdH7@%=x?gW5woWr^-SU=$b5aMF_1Y@Yfm9b{TVau#!cIT3TEM)p%E<^N^h{6Unmk8~Ut0Wp}5pg@t{=;?Y^tO6K*-e@ZQ&WFzLVhLqQSHYdnZeh}Rwk#LSE9w$y+h&vA_;h{(N@i7fq-O??pHLhuEE|dDbkng$iJ*5MqcteNQFALSl1AVA&!%Rg>6IeyKt31&zkJ!EN(Gqa6*7!AWkl~`-No%S?QhyLE`IBKRqDG*~3sbdE09YH3hIDxnO4^@|;|rQ20clNUXNCX*u?uk%V{btAY1_9IznCtAa(0Hklv-2Eik$^_K$qw*BlNil0pLosQcEAeIGLv=#T~>=u)-*y(jQbOrYCPF}y{C(L<P091Id7_RK&<9gFiG2C@Z3Q{VlJU^9B-sX20NE#%0r1zS<xRh7lncWl)4haK6H$4St4NFpwREYPxl^DYf?+}->!b?QZE>e(UatRTEwib0$8q%1JYq08TCv1|#@F{L38KQw#;!(9qOZC|K`bfXpwo>&5{6%mL4BxuQHehMQRJvyCMTfQiWv4TFXyiOWo;|Vt8@B44I@~4{%a|zEY-c2iscySpypBbJkBKMuiX=g4u&#Rw_2r?QX(wtB*K<1c4uqq1U)qo++W@=7M4MkL6-A;|OzZ<pl&b+@_8K0`E?1wI0&mMHtiz@g=?&`z0}H~p>76=Jxy@E5)=7mhPs>_qsuOzvy6i-_aZo#v^cDC-utSn|PvYx4^+XZYdF}TX(48BKrx8Kj9s8Oc!%$tvu3_QvggrT3!ASe-pI0!h2QcdX1fx!MqFpB#eS;|&r@Qwc4pd}ShoBxMZbu1Va8gcI@Pd&lD%t~TD$5LoHnkO#)yea#JB-&XcNn|OM!@<Xp|r?T>tV|s#?1Us*ag!LWBb`*T>o5PY+zyr#@U-cn?koqt|zrbUop>}u)`#&)P8sng3(W%B7mHKI-xcf+9!}fjYT9`r0fs+nQ&JsDT}yZ-2FPih<sZ_@QGB=OMx}c90}u@xMbB+j#-$UfN&a)4h`K0BW(q{YX4vqMQ{wk3r}LxF<v?XasC&E%Cx`I(P-uTzrw+3b}UxcM%(B4I#M9>B}-Aw&j~Gppt&>;e}&n!hye(fe*!Cq6hTudh9tS6&El7B8jr49Ux3g))5!tB9ph0bY$hYmHOg+>-37Wi0oz`CS1j61BEE`NBX`FY-K8>5Wp!z)DWl2!-G*n&F3zF`EQ%F>>s8~&&nEUtMOzj-HzlaVBy`{f^OeO>*%|&V;@6%PcT7@DjNJWNB?fYaLi<j^a6fW>17a*IZiK4jNrhO^Rz3R+uEGXAzIU<4ZmlulrLYxatU;&6Qk1ALMt;_|V-9C4=MM7z1v$Ivqke)MwZ}BIz4bhp$~tJzXaFwT74XDMlJ3vQW4>Aeg=|~^(uyS<VA}yO`m)6+p9JpM^=2r-cu(3kZSiN?I$DAy9L2aw+lt;*itm7f4FAGVjFgHBs$mpl`d>PuL_8sgclLkDe&_r7pX^g4hygw5ol8ZqQ-~t8!~i%!@i7Ya*FoR%@87%6^a>0?KU?hR-2*znuk3Swixz7B0Py#(tc5%KQ?N%UM7ymtP+&Y;B)dRFL;oJf0fa-mBaUq~Y2USRSfiFKEzHU(Jyo8eC4)Vkm`SZyKYr_=#z5FS3UW`Zii`sY4<9`LIu{RaFhnu2r|`AQ?aG;q(btSQy}IxVkOP1$-DW_Lj+x+E`E<$q204D2(8RaPyRlWF&vNsWN{?IK{_i-eL{IQnjY8pJ4B+dCfHbY<D;5UiOkAiO(`x8?!O&45IYI?pxl;BDJte1FJOd!h&FX0GRyKLEmQ$E=#z<K2`5@@wx>mQ;OJ*l2ka*l}Arv3BG@agzOJyXcc&82S_BAuD$KbzPBSw`xamf@4Pg@OYV&?YgU&Ba)(7#RWEiw~ALz-e(I>n@{Ad*@mHJ#)>!9vQT>7j6c@9R>~;<9^o>4=NuGbSLqC%g<i8_Yt*##wez^>&tX6pBn|)6SXtMy7kp?6S}hJ2lRH6~B|ckB~6h_B$!`xDnlGR;*P!w~Waryy6<B)r1#_&u@3ntp9aV2nuvFQBU=glF<~chEMbM^9CM8Hzz@r)Dc=xyo8KwYg5ypjTlOUHv0i$QW)J#3TtEY@#^Do2+cqn`q|BIA*SNj7zh&jRSJDUw_hCe1ooi!@S*Mqz12P8@6wb4(R{UD?Ge2Lj>H!GaD-Os;kfqKimO3~`mjxN8BPJD5ek2bHLSFE>YVY_G7Ka?De8cGwpBAioBh02%O}{qN5B0k-S+)$j;(i5Mw!x#QrUW57ND1_Bh6k)onW{ymm%Q6;+ZMT`0hF7)3Htq?STW3g5SK;U4?dNb77$|+LIW6(q%cN5%n}ajw9Wne*dK#$b64~WVSR0aB<?=LhkL3VwOx1<|5$+TekPdg)1m^2KI8FL(~&>gsi-@v-;CIZ;T~djQ%0@YVzWme!W0!8Yt2tA8RtY3s`XQ?~96U<0M-d`T0g7XNq3bf<1mPEMXCmd}9W%VZw5an)f9iD1ul)(dER2M4P$Ag-w4Kc$mZ~ai_4Mtlq?(qZN8Y)=djRVBMqin;IM~F`M4ljHNt%%u3BOg1U<%Uz&*|N}w(*_(?AHOQH{xxlD6b!cAf(n}_>;Eg%A-m<`$)&v?VZjtd4V*KO8S@GD&n8v>+!{g(7H0OF^%$XJNVDr}AAksQ0!G$A4{w4t}|l}~}jxdWYe=DiH`4SV8Sa*!Vq(5)7#$u*Tci<*-`n{~b(IfHy=Bav4h^@i@@xDv9=g?|d5pTqZko#)|>FU6_2Cb0d;t1^c*m;f)7)2dADgg+Cz6kHZ;${`D0eLJ@qN~pC@uZr<E#PJ2%ELgB>T_eN~TkozOzetv?eihZvt=4X#L`=3PCQbIff<|r1u~G1q6ku&sP4E!qg+B)LTk|##to%-T^JE+5N0e|5Pza=Ai43%Z7zf3i0^wo;rEsyj*`GPNQ5w#f{RDu~HZkGN@fIR96?BywL5)OhXdWC@R}MbE?b<z%CY9kt2o%XUOh0JWWZ5;7nSHCup}`J1dZ9e&u_RotoHXhShY-)Sj%|~4OiE3SWf*<ci+V36IlN8v3|+OTmC`o^DF`Y=+j1m8UDu|L)5h-9Rk&Pud=bQ0@tNHr<&>PsWAj`)S0Z7=f@G?8BuV^D7F`$Ein<x>qNG+z;M9|nqCiZaCcBX`U<f8egGaWde76xvwrgYhnZcvGC{4l?^Qe~|hm3U<7jZ%?snEP$E5lQ+wY=B;tCTCa63RGtof(BZ4;)XZCMHoH4!s9`J2GkX8QREVNarE}c_<|%)E_;pVHoz)JsC!hY;ESPJuVbM2ZWxe)oT@OYWcZt8HFCS8G(=E;J#LCcTzKH1n^*yVS+DU^b4&bkQhQqFJdsA<PdiYH!TPQ99N-*7H6QZhO&sT;g#AR9d4q;10Ib5Hw9$hv~-wy?^v2G=H;0!`4HH|s?Jjd>KMh^b%tBXf~>^fi~|*&3|G1i-s<R=781#N?PZWxcz7;Lu9<QaUR`b#zk?IviFcwyWTsjQ$TcTax7!Fb8m7akYSeMH=U7^w>|3#>Sm5S99TRRlbN+paeD*_<+JR)T(cK0<os|E)Apo@j3k7JN7#sxp4KDm8ebL@on>gOQct?Dxa?;-2ekj=u(xwc}CooS+I`};j3<UPg%?b1@V5F6OGXa^b&Eh_^rE~27+G5;{X2L<n_MfpHWMLW@{YiabH@q~;qkU?}?kmgs@xioOo_9hR!M5uHvV*%qqhOzH0Rrs9W{)p?7?YS4j#{zk1zrub!dyt|0zNyQd)uLhCT$Px#$AX#B+G&uKu>kM$kXPzRlVjT%ep>fT#X;aqmx#G`UQ@%>(2I6tz2$x@5v)hA*+G^usuM!meMaRHmaygbE>*krBu+6n76t!Iil_zB&pc?x87a0RCt;yrB8Qj`=m}PqLKmyb)==UKi+zgHr0p#Tw}Dtg7~XS@5+yu$G9<58#=z#g$Lk7O@=Z`b+hJ-uwdzYeT#vfi0AnJ9ccU*`8*7Rmzr5}vp)L1)cobs{rps5kTyOK>&RXDk&sf=F<0&N5X8$(<S*7UdpBxwH$+(V<aJdOU5^Be0K?V}FDE5DiSPsxwY0SD+UWYx&RVUi3Zx~~>az@OLprCS?4ePGI1Sn;bpjPkSqDtG^<xDggramL7y~695Co+h7|SF?8)d5;{v7BrNSk;xHMU{;1K`JH(6U*fzDvVuwYB9}EysQY5`!Ar)oO)dA!6aZA5fww{J-R_-uI#SM2SKVz~wftx&gV#TZe>me0T*z?fY?Z$A|(*WT|~*fH{W#P+q5`>SQvO-dI;$O$b3^SfAvGwb2#eGKjjlIty^vRCeJSj@B3Zb!8P&+bgBo)<t$t*F!!wmLOY0C)xe^NZ66SePF1=o(vX5*BOQPxY@xZe%k5rs?Cpf;eKs?`QvHX>XAuH102Gxm9{u2?-JA}K%K6BE>Qp@wSSlvIa_Z=5TMMKOuuGVgYT<?5uO=(PGxWiWep|ok%&v(qzzZex%(M;2YO5XT;t%%U=+hKU3Ha%tEvua!>Lly7fPpX$cE1nwo2m*UbVOjwN7DF5n$|vNEts*&wC%3$3gnPx3#zr(k<}oRPkHM%I$JE?4rvlRHDIGlnvB=pkHO14Rbt_x7*R+IWPwKPk*-gKMc0efmb**udB<)zQ{D6!e`Ny4N2maq=PHIlS@<>SZA=<Tnq6@ITwTi$yQ6SNWQB1;+F(gyu6N#MNlTI=BJ1Ze)c3WtQ|43*sC=M&Pop;WLlaVyy60b_38|g07ysjMlkfWaDcji6C;g($HPvjt9&1?ufznJHy~y-jcWN|1vsOMYY%zaC^9b-iimi*tBMjeVX|jsC|`t`MEC^d%P@zKYK~?T#q#frX3>)2sbfxXXit|oey#M}R_nJ)lexBd06wN5p_x|_ms@PCQ4KSR#A2pPGZE%xwl?4(-V=20=O+uOkr;1Zc0S+!7mJmmuD3AE2t_&Co{No<j;=-V;iA{<Rft=Um!gfs9GJKqMtLTMg%i2S--(ql3^f<x$~Pl#puMUdOaXXnj*WM>ABxYqEz~>hnDAFZ3(~hbFCM`_TWWj(%su?V8iFt1_4C693<0ALLeV@$^}Z9hrfihc4KX&0qmH?<bhCSW&8;n|E7F~hQg~I!J#IRr=Boq)c~q;Vt2wr&)O&-Ftq=~BBNQ$GqR1K>psNGFe)}Ig9);iP+Rv0^OPQqMcLiPQtbqYWHt!x^LJ8)-Vqdpx>ol8k@@l`IX1auy1luGfN&^rFhEKzo>%yRj94fFXrFZlEUe}rXe${O1nwgIqee7|YQQsWXA7O9)%T{$yfS`gQywYYh?Pn4-sstiB0iZ|!+aUsW3MC7Dk$u9Gc8@SHCd`sOAZc+*kUspp-&Z~pKHal#C3y_b7*Kx97%tn2v&Z<YIWg5xDEg+wV1{*b$rVsc@Ahf^tO=dB7$nKy4?2xRL*DOYaNZg;QRtWdBXYug&qN@pN-X&6Z2+jX_D?WpN&&{&tBQe@CXZ7}R319usndi#oWI9|SoauN-0Kl``i_t4;;qHG3)-wRiu`1pA_>O8+Hcg?Q43b@umYdkMB{;4hh>JV>@$wu2@-<ZhpH!DB}Y?TijKb70E`Hzl`+Xhgse1zpAE3f7tk#QnC4aY0@d`WFf?6TII*^ikBZLerQE>3=C73!_(k{m3HwK}gvlTDWhEag^#w6$06>s@{y<(Ts^e`Ur6Jp{az;(@oh3Vkrn<;%RqrF2K=d1nF+5&H!k)+?`La?NVX@k|b8l}GmF55lVZw9nsP_7YT0HV<0$Skhl{<vC6Kc@91eGM;j$kLE8~)#xncO6Fi#5r24XT+Tp1ihsyA61Nmd;XIYe^gkZ@~&?D;Y&&;Bbd;lM7&#j!>KV)fhrDWFhYEO%`tkp{6<d?jKohhS#q10$!+M=5j!o>tV$5N7EcykZ9X>2qBp})Tm5l92!zxefU#w4#prfKuTw0lH5^CiXJtQDozIy@XfU%tMa9^JA{z7s+jM!OjyFomF7Ga#MM)-+8IOCo?+#Q55AgV3R?SF&>Am`+Mt*FCs*9>U5%LVDH_+Mo18W^;@BY^r{wxjVn>SxKo#97z2cnblHkR`aPXAr;@;d3OybTM4coF;RNF;*L#$hk$tsYS8EoSc?VKKODXkZ>JS92+Y(DKdH~0~N!d;H$-wNMEa^Sq^ET&BBnzETJrwb0KeinN<2^3nGa5sS<L*j!8RO&?0o;xF*mhzkW&#%O+y2SmD728IE`m$IWHm_gV>#q&sldUzMIPKb(tX2?j%wVZLw2X)MJ^FK2<!u=V6>rEv@EYExHs##GG_^O3(;p}|HVE4x^<WQqopn2qOY$&O8h9q*44KIhJ&?+R57Mx1u6wC>Vr>0N?aep(u_q-=A9J?yI&Xaqig_CYiQW8SR72Rf;}Nm;ja~ZZLd0>FNkI)|Y_5iH3rmN%=6{VKZh>B}%Bbkir?Z(D5IvdU-y-Qb1Mg)L+{Fd9MtA~WYtpq=KNp`b<AEPFXTxHwETxDO%)CUqVKZyq3F_~4r=kl%O8^i@QO^Q%(?$jaoXO(RZ+Wa8#C+(K6Q*htjz$i>Cv=yz6i*(Fq^eSc_C7wW;fY3NQ8d9Xj#H{9qVY=C9T`ah$Gt4`*r`+(N;bvLJ=`g`1~dJ`J4O7U1z{_~XL`fVu8fbxU#TKY)6P}4+WX*1e-$MBB?Qo=M7X`|PO5cvz|5S*Zw2e}E5WH;-T3C<O_&&)to+bc7MYpi(;N3-kNdlRR}NwHZ8N=)%*T^ci<VrRN{N9jh*q90lm=L}@?@_St^1QtR&c?4*~1eHg6KEcQG+2_d&h~&L4^H#MIcNlG=<$pl!gvF1PgFqC*U4&P^^!JetV4{dJJlV7y_%nLYTB%&ln&^)&qAewQh|FOI+S?ZoKKRyf<O-Vp$7aWpNcH6_PT0jH=C(L#hj#%R;I*6)%qQd^s8#9o;k~t8Q>Uw<P8wFGHdYYcI+HpoX-d(XG@f_5~MTM!T#K4|<p*Q&<8MZ@tZfWLF}%)8Z+CNFic2Vy=cl1RHsBpHJlZx%BcLr_z)BvpjmBwiYh7S_k|u045hT6QHTs?avAjGIsY)DU$?*TNR7}FaR(BEdV1%MAj(=f<poY0F7XH-TAYxy1KR{51n(=0|sGP=7#apie8Icu{azmiac+fVgfc0!VV)N5(gg4$a7wc=&_q4A>mxP(x&#xBy+18|3W$)gElLqV}z^O4t5{|RT{-YZo?0K8bUm~!5O<4xz^0bV_7)rBgZq@;TOs0>Pr~kI_l_Mn@O4$#UKv#jiOq_f~?>T4Z2*qq|J(as<}g&V8WHyjqqo}#6(t@=QttgU?{Z6l{(#Jf+DCQ?b0Nr<<dX|VQ>~@iC8isB650SkVFns93u$`A&L+rAOa#V0zwoKkr5FQW6c58rqa5tm_j&31@3i5*|$*K2l2@*1s}5CfY?yf#jq<J*+Ohh@Lu>Ow)S<Ek6}Bbw7@H5Xw$o*EKsQJISKs`Vwlco;hz7!nm(h;tykv7H6tiK%BybB_6?S+CW|fez^eZh!$COmSPd=`DuD!S6{2PB681?i{zl)zcviN+j%bQT3=FBZu>!`sbh-1xYKp4@Qg=;~omnA}i<Z#v+Itr8)Cr7WOp=s@(7kZMysD||tL?~GnR&Y8`XTfaip<_t^SGc3oI{nvk973{U?tT<0){o0s1!XzYIhmqy}Wj3ifri;S~<xv5LHj2{)Nq0qVJdFUh0h*)3)o59=(w_c9==B8T-91p{+No)h?yLQZ$?H{P?h)h3Ge*^{Jye2mC_%bBrz>9FRSKC>J${dm<8C!G0#Gl)_ajHiYJ3`m2~&6tPT%=#_%wsz$eToy6}Ar>0K5!H1ciDoZ;dKvbeBruYMJqBS4Ba^PJ{9(DrE0<E`Uq;dpL)9dPp<K^Mvwj}Wcte{$rQ7|JgerV<7E_e)wT3K(<x{drk9<d_G7qaVIvo{gIR3h)w7h0{qj!0>UK23@BeU*8y4nbky>Cz`z+}8Z)11LZzUDU?aNXgtI2lw<9Yk@|cOVT9?8=+Ev)IGKfB|H}lnsUg>Kbl7pHCmt9E8z+9(wq=XW>QE$$dyH-uQ(bu?A(?kpKthJqplV}1e!6ZLc-edC0Iu;Y8fKq{3%DV)Bj!Q)m+1!T*avh@1#3V7+-L-0s(v|7UHHM1DB2uuG=Mfk&r~NE2}QB<qqRF5l;_Pnp(*9B{M>=yRGtoyBeePmjTpw$rzZNwS-mZq^S5k{D7$XMc5>Wb&iDK6iy+b)j*r(6tPpawu|5BFWH_5jDTf3JVk;UCF6@C$<bqu4QX^9V1C~wfq|y1NSDKgh0wPzvSH%*J4RxtcEa}U+jpZMfEz!$24fn-C!DSOVF;Wy-HVQck)kn|H}+q5@o@ahb-ZlP{h5NIm}JWg?$wwwq}P2iaxErPocYakJfU^2rsmcgqL0r?o?%WNNkEn*VubOY92u_qO)4P<D`1b4;*w20Ghiy=WI5aunTCY=GJ$)KV!w2Q7p<AZAv#=gaT2A9f!IhXLJnJ7=Y9d2Z{>uW1`?5oF|^<sw$3;bFN!pYA+W4-JKt_C8h$NqR=NLFcGbK)9@Yiq91gk17F!rhCJk1R%}eJgGMF7EXd9XV{UE;iL@mIhzcUokMJT#qH?g-z#MK5QqwQTh8s~TnKbsL;B^vs1B%ivq7>G4ggW(6Oj}^LDMxBgv2MoM<LxlEL89m1&F!^G3sfZ$he2NH!eQ}c+SdizA<V4n9;e3FQpPE@@rGHXw<cXwsHIlef9CFvPW@?sjPFPETXMA@M7|@qHlTe2`1S`V!G>=(BaL!M3MLYcqlc^k*Ae2D^-1I;2sAg7{;ixFEN@<S0Cw?DvVk<XUl>41C0Bn>3K{MXOm^70&zsF}5<VMQT$OKztpmgUdV-6&tj=jkxTjwXyQ=W9(P=MR?!#o;t9$?2y4lF)k?2@rj%1jW{Op5B3Z<P{4|IgO`swp8=K?{hA?U}NQ=PCx^rhkM#pYJ)eLml(UkF^-dm{&;2J|Ty8A`^Xqu>m_$ccwT2#jyYu|A!q=O_DZH37|9of0sZ;ry*LGT)Amy30hZT#VlKEe*ks>bO5{+c{&RO&@6>j)i0QDV8GBo88MCODpzIhyDOS;S5YNl6EmlvN^vXPLW+`w+2<7(Tc`M6SkX<_pI9b_iz=p7m`r28*GH}tD|!PW#te11!ePNTRtJw~Y>sNDduPsQ<l5|D(XI3QRi$^5sc8|!5tX+k#g+PcZXGn&3pTCTBj2q<^i0LrBgV(EL!zN6m%YKcv)9n<ul0*^-L0cI=vwG=WO`<TLfNL+^9>)$V70^HhhKW~smrpUxsjpXu!fQ3YpXYC7VYR5bm0|QI(BEG6?vw^kvaYq-js02)0UOqZ7OY=lES-{6(&#bxBLZTb_(lsq1HtdGpBYRGZiz%>GsW-c)Fuq&o1Msqn@8>&*if?Udy_EyH`d@WQOcjti45&QL>Tu`kS#Ln<d$LUMDN^bVN9Hukd87Kdqc{hExgTv2K|DBPv6jhV@2?_#&A<BUkIpig^*Dil3uZCuIi_94JU&a3}-}P~hRwVj;qVg@phDKn8@7fPg%Bu;6Y*9t;cw7#47Vf`tMG5EwX6$h7DjP7ow!s*XNK^B=2-W58ex4IVv~%i@=W`l?a1i~GK+gvCuSL=g(q%h0EKj;g^cF=*3?OkvWy*k#fpoElB0=);0Eh|y16l=M}_sv)E|`B_%ej+IiSMTYK14v2=RL{?5)0|E&EL&5+I3ZDvtv7lhGhz&BQ2gKmVln$4K4uh3~BT>K%2nzv0KmbGlV1S6k7!sfm$B7&s0zQ}b|5?~s`{%9Lhn|pD!AzKT+va7E3w%95s(qBjkm*QCfDHKGO=QRI*tf@bcgYL1pRshggmkg`6@tzlg<DE=)G*9VN}G;4ju)951D%$QUZ|mR8#`wyIwV(UDt^f6X0t<8bi@;QRDv*e`vN#O`nr9ga^(r$zR1JM0AaRrrm5(#!bX96<Qy~ngcHxxg-|;6GrTZdKzr%6R^_r*GO*&tpY~XlhY`vsGB{`};uRRsNvv3U)}yAig}3}05GQi_n#?H!c~w4=I%{X`j+dbhog=*3x?8V$7O6cBsii#cka!`e1ga;`c#Re3x!vm_3whvu*Yp#c`8jfa9WEWTGZ|7Q4!so7)~BiY8Q~f!Y%sO?Z`v+0*m)CFB>ccB%+v2t@vm00(<c8Z7DE3~H{;VH#aQUFItH5XdD}IF_VVQ&J$3>X+rdkQ%sz)^la7X2te8{NC0-1tJf6pi8b+*eTzovF%!2Zd+ymU)(I)0h<8Y2?C~3J6Dz^~e$f&$hInm$!I2R2n3WJIWeLUujG$P8`q$_;p)xt_N?B)3f^yH5$v3eDRB?BZ){8wq(GPUdQE9H)WQjUPDU7m>qOg|2*@#FG+tvLIS{{|efe6+RQ{Ry7T1nRLuA7op8Ht6PDK$Pd?VfX%ngVrK#8HR;hM8@+<(aG$h*-~9Y8a*`b4-HxSlLHC8_Sr33@UkQ{@-yP50Jd>^YH+p8RRmeNGk7esNeT456y7Oj?KA~U&ViO2WRJ0k{4iCDeZSw5oSvY9z9dy_8DF<3k#Iy=OIo<y{%=lh1l7vKvf^x{N|_B#_%Web=RuLNr~V?=b#l-o6x)9I)jUD3*+?coaR?d&iNE&jK8*sqg9#*UBqF$ZK*}{52%C60i_bnd#w0<j>Dg1=gd#OU&4*&Z5s#1`RQ@NFqFEVB8FUtrrZ?+OgH)XfHg;y3(@1&1v*4{GPz!nq@0Y_EE<ycD1{?3DWy!Ip-n3#=kJo5H20xvJJ+kR*@M#20(``0ZDQkfR1UcFgvp2g+xARG7OPp}iekX4;y0Sss4r9;Ut@bSu8yR}ht0`j)zn$5t1ZAEC2tjJtN%uy8C|H<|bMdyZ#e*Tf+o*@TeSEkDIoP}A!XBAc$8VgQPZ#G%+$P^**013_!Ynv{&MX5@%G5Bu?!K(DX@+*?C8T~5In$~c+Ay*2-_Vc$C{u`~S64R6a(k<S>Ex=xuec!)d5-fDvYH2kCFc}5hNJ7`#w(4!1Sp$F+<cf^>oS*t1B|N2>Bun3`IP|3ej7u7Q<J3WjH<g6^-2U1hXV;Q5D0`HWnYd!6WE8;AC}_80&TRmYSnKyT#Wq6GR}NuDZd?!M(+%M4|Cp?aruU%+m91SL7YgoM|PVO*5Ep_8Dr&ZfSvb6PNA~T(+9l-w=IFDD9Lo)_VLNOdFmJ*-<JKv(HkvpH~9u}GsS;^3W2nx#u8)sUfG?025}R|-cJis*a(idJu=v*5u&1nY{PqU)i1JBHf|BP=i}}ucVq#Ap#g;v8bNp0vdpKD04++RVGx3&-~3Dp07eW*#I2N;GIaOfM8eXBbMOa;BgZGAhf952!J-E+v($*;V{jti7-Hz;2vdZIVXimwE=<5PBiE9j{K(9V7PNVmktQ(WT1@@D4m$#hK6qF)0G#N2`#-8*)I))lDt~R^Wp(f1Zx`p&fJo5g?;5d7-)kdPx7(DbLlY}hBO3(sjKV!Z{sH{=z|dR$Ml)1k1V^;yP#m3dZttiIy3*f?A}6#%Y5=H47Sfhbrofs~q8PWL1g1B!<7UWQZj{VBzF*9gH*!0&zbF^t;;zjxq5*zo{p(GR6Oku3?GIiB9VD{he8@Q$X^Bv_H_+&D1!O2+gNkyod&Rc$Fkp#%RYk+3qQvwS0CZnL*nF^N7jLOhN)Ro18?u?F+oAQ*1=G|xGdoiA(r~`JZ%lb9273_x__&NPjmmcnlec2uRR_tiyi8~=fNE4SS2!smge(8)S4_l6{qHNF0L@TIh)tXYR{O!z=w@19ZiN_{Rg+qUF%IPZ%EfuPEr3;+)KZ-&PDSrfEtZ4Vz<A4R(Hjzwo_Y$c^A2A|`|}akwKQ}y9UnHH!H+=43oF$$>RYKm2ALp_f*dy<lNNYf3F6!7)r75ddMDrGL&8GZ)I)CSPjZ432nQyzq&o<v@0ojJW7me!<;!L(f17wgrdr(Y`0_*Y_~7DvkFSz;<p+=j6vT}!`aC2#?K=0veVdx$5+c`+V;r=ge07hgwf3DMOo)^4*IUQT+{*b~MFm6yG3PyWu9vKtK-g>EJ=e-q5M0ebVSLU<xe#A2y61^BB3P(-zRXcRqAaOg(148g`bjiNi%YXWo`5R5D>~O5z0nyY)VHA3VtGhImkdvX1^G0P$Wd(Zwq~Yg4GV~qbAK>f=5EehTZ7WAw&t)oG+4cRvDuivdKfeM`baGisC(7hmT#sNe^2nHILh*1>?MH!;OewV_OhL)<3yfP|9EI|4a(Ve25eE-)>&txBU!atG&c@xW+s&le+02u-cK)WQIQ=x_)7Ej4ABoDgQWU+43Gbeq`_16P`cBSoJ|-5#=3yRm0n)DW4XRE3n5_v?^F@WHrKZCIeM`o5G%|+X2_4@U|NP^+c*4<#zF@AQs`6ZP~RZHjvRvYg^t0{-==J{o8@gEEx6nz{ZbWkXnGF$ZCBqQpED$GR%c(?PN*gj{Mcow_F7}F=gLD4D_2ha|E{FYUqM&xrbjKf@-t)8+qXCk34;G^94NO5=NPuqH&PHZC5rwBObPrpfgMNzql3zdXi_X5%?p4W>WUe>5cQ(uBK*ISyd5uthmpZUN{#lp?Fvxec{i<z2zf_^;F%X@+pKk$VXI&YiY{o{(1R;P6}r17HtJ_YP305P;cR<<WR<>1hcZH1$?`*Uk&2ua#~Xm8VXN%>Rik4wv^D~cGzh1Xp*ek?<RBxZ^G<N+o>@EIzgW}hh9JM$Jic|V5;RBwpxtRtQk&u1-kjSh5MCsH=G=PYg91Di!0oG84+&)a(&mEj72_CL#z{9G)RM9*?>0(qlhd#9_d0Sp!16&iZoU!btl!O?-V#cPE=RRa42D619&t<7^ge5>O4pUHO3p1mRL6Tz(GQgrgiZnI2sWr@nZ?~P?nbrouR<4AsGBnUW&rO0nHIAH0N~}%=|Utpwg@j2fT?En;bkCL{FEqN$I#FLd3VI3g@;GVQ`QA8z!Jj)6-d*zne#Z!?^S;+VJ=Z-F#21=qr8K^BXgN~?w0FO5y{#@3ufq&zoa&$wn0&@r%t{Cr3I48mYCU|07V@*>H;$R+tKzag7FUei6|b=Q8{%qOuTI7MQVc(kM19W+k_k<x|Bga3M9otoeef*v~62lMBTD<iYP~v0c+gHans<hscwtpXk0SwqVOyPx76RB7iu=tYZVtTgGNO2>PS&!I<^4-jYz`eakc+iIkWe8OvZ#nwH6BO1mhNLxbR8(qM3>A$r{#$$IQNIh(NwezMDFJmv=^h8(wC{mE0>Nz~2+1{lmgeh~AV5dW_dYhhY5G->z}M=1#OY$N1eJK}bb7^~PUjy*X-^g|b9Z2W89x8NgrM#l~!=w?Qt>a?Wz=r1Sr5EeQB1_K|{}nw#tf+LZc&+VYNuP1yP244O(UB<mm$f&5`-x~3(yfoH%4R@Pl$0_Oz4wR5h_Cb4IcrrT}J;wJfKD#@s)PrEDxEId>0Cy)D4Nzqn2&w(QAQVz?zW=b`#)8iXMG7d4(?6B;cUH<Sv<9!93@jJ>>t_1*$FLm(G{0}F~fLx)H2w)l-d<}fy`jyR@*10H0;*Q0xmkZ_O^#mWgW_W2yg>0+o<_BX5>q>A;a8|3D9Towgapox<5DH3gG#=1Q2H;>YCnf~$Pfkl{870ojW2p+~rC5*qURcu77U{Y7T1D$u9s~1Fx=iPgo${?H*@~8pHA$z|+z%#E4maFtFHYXNh)0>(!CeR*qPeYG3Xc%W!R(Njl-ftN^Pi;oK9!1_EJZh(dJRr-=4Lc!F!s}waVUQ5ftF^Zpen#j59nJZBY{+V*zX4L`an<{sz)zsV<ihJ$R_ZtUMfLmv^pO{$tQ&W4#K1HO9Bf8@hqlMljQyS>&eH7;9-UXahe$*$M%CDdeW&NQAAcwDk*lplB<>Q5BjHha2Yi#niL`__IXHoedqSL2SYYb#*<fYe#zm<s&%=fmiwUtkHm=q3PzPX+U=cMTfx*GWA_k0!2(cJiRS8&-`^#qUTufqYagJayDLpX9p-JL|E$x_r%de<y~)|@!YP;QgvT#CuNB|>ijoS{{&o!F-OIZh@QsBb0n5~4My{>6DF^Or8yw0^j=t{s^CSMo9l;6JWXptEzYbb=sh|wfzjgUF50v#|>I1d05uRn2e0vy)2aoinPLr%k7+-c_0P7GzK@Qs@_huYU?PM7Aj#|6zIv#yv=1*<8<oxl{57cnTCmC)u?~9oq<ra+0+vkw5U|GAGD=k0+wkXZRGgPC-HO%QpOz7B{yfN3S)*ctOshub<YrE{#%Cgk|!!UraY(YoH!$@`v?~ylG&gr71TFDc}ofvb0JsO|HLM8GUjq;<!%>GKAN?voTYH}2N!}2h2*D;W@2ko$!gnID!36x<dlWL1VR5%VrJ$OfD8_nf_3Q~uQO`>=%2S_jTeg-=hAX%?}B<7pgG5h$X&zeN^vJOo@9ig?%LPtqg`*4hWo)T$Wt8e(jSbt!etY=Kv^CD@l;o}}9U}{||UeWzsnjN;R&zLs`jXRS!7|G(-#w`a2ktA!v=%jLiOSG305z~;ef`=GHj=&mKdN>g1<t7<`VbuJJ!XdS8V6pc%&DjTi2a@V=(rag69kns~s_Q+fzn)o7wg9QT0qu{uC^Wge0Py32EYM24r%k0SZS3PJMa(6P8E|HeCYVNzNb?VzOjqZlM?S8=15=($*Ne3VsCU(yKHOSA5?bb548I{%kf(aHL0DmddFcLwOt;I!AEH7q4Sue@_4Ef!lt!wDgi}H#x6qlFn!Q<|5|qtoioh=I3XmGkt5xYL(lZ&}qyTl*v%oT=<{FC|p}+=*2&@#d6tVS{7ysrH?CD~G*RGA|cLbQ~C20$Z@fu4tU@cLF88b;&yX4TsvDAoIveVFZPK(7;v7V%12%ZuZM_3a)&xHB3%wIo!6Xwn3onlI-m>qOqh|vLNWPvv>T-28=YGfL2kSN{mK)z4uyAdGkS@5gbrz^m#lkVy(!^cX}`00m<2}da<y~_C-s9p&UBq`3a&&)fwoPpfC%aqd^EEB;^<4G`w$gU*)Z>6TVZ2`tz%%nGynS<7v(+XCnvlIk>Ed+*<=rO27LI#g$0*8}B+DI6PX+{LACKP}`P&*g&bU|TTfX!ClZEg1AfrqZVXTZC9G8R1E6k_ZqZ9Kn=_Pi<2MHuvE^lspLJGJ*P@Wu8#Kop%B^6BVH3x3rlciLaw!~8ZlTVvrEDHfoQxKJ1s)-^y_pF)(twn&8Tf-a9d!y%1_F_`<Z{4`YXpr#fZ)Mki3@uyT1wP(xmxigRry`nL748V5fVgGSChf|IWJHtG_o-;NV`m`@N^$J?Lf*bu=jshXu3r{ve1G4{b*J+4LuUr`x@a!O~(qpgGrEd+*<APj1=Uqt}Dm70qIq$Z;XWdW6mmsfN{_&evT2D81rFYsHajSbqZv@V=4JhN<oIOTDX>I@-K$6+k*rGIczZ(K6J=f5Bk`>_qOyuBio=^Sd2<y5}=vQs=YamX3bm8@O4bIU#7)jT}`6=mlN6)=h=F5a$F47vshlc|n<5v`ooyF$PLit@-Ly>wp)f!Rd4_X<UB%kjDI}m<hl&JD=w!3v)l_9O++PEhZOG(SpvBkQF>ufwFM(4i-o%{`iuWp-vhQG|uveW}p(GpaBm#9j+#*o3L98ljtCmk=X^#Z75|KSN}PFZ}5);RT65|YH;uKB3zG%G~>`hrWWuaC~Vkr#kxNDnBUMkVBIDYB?*?O>w)4~YUZYweowS81T$*G5VA9op?v<3(A-M2zHfEoQ~~o+D309&btsR7bl6(x6o(`a#}*0WKMh=?bIbZGlWSP`X-nAQKC~B>Y};QBNz9YB4#bb@{DV^6{4zdw6WaTJzcC%vTP25yl}TDwE$y9#N#D_=Efdm$OmaH#q7?++c4z<^cB-(Z&moSure=DkiHm>>s%1Vo$GL_9?VE$uPl>=4p1-1=5$5+7J_1UF7%KQb+l=vmsdgAx><6T3Ny+9ZRKhB>P|i#fuqOkBt%hWyu0~J+|GvV#Q}Hg`q-8Svc)55*ZYPM;v`bsTr}m1`rP;JV5ljaNVS?Xx(E>fXCi7cF#p6Sv8de;8vPjS@JJ9E`l#pknpn*$mq9ec%4f$;>y;%qBaCcoI0H}Lrc$Dv}9v!yX&N1oejUcL=={$QD6IA(W7;A2wsnP4(U0OY7L==^qx}}`r^_&%^d`3ycd%K@i^e8-ZM%@d5FPrQdLybxDj7U5XBiwE2$w%GW#sJyC5!q#~x}JD!8hcmkp_exAcc7h7J^eR=p}}SK#QH=On|1K)xK>aotQIbc6u_",563223),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100080},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("guests64",function()
local Estate=module("Estate")local server=H.estate local pr=H.profile[me]
local t0=os.clock()repeat task.wait(.2)until server and server.guests and G.estate and G.career or os.clock()-t0>20
assert(server and server.guests and G.estate and G.career and pr,"actual Estate/client unavailable")
local auction=H.auction local startAuction=os.clock()
repeat task.wait(.25)until auction and auction.board and auction.lot or os.clock()-startAuction>60
assert(auction and auction.board and auction.lot,"actual auction board unavailable for guest bypass guard")
local f=server.flats.loft local ctl=server.guests assert(f and f.portal and f.room,"actual loft unavailable")
local function promptFor(part,action)
for q,fn in pairs(prompts)do if q.Parent==part and q.ActionText:find(action,1,true)then return q,fn end end
end
local outPrompt,out=promptFor(f.portal.door,"Войти")assert(outPrompt and out,"actual public door prompt not wired")
local leave=prompts[f.room.leave]local down=prompts[f.room.down]assert(leave and down,"actual inside prompts not wired")
local attrs={"Home","InApartment","InParking","Studio","NoCar","Wanted","OnFoot","InStore","ShopVisit","GuestVisit","NYDOwnDriving"}
local savedAttrs={}for _,k in ipairs(attrs)do savedAttrs[k]=me:GetAttribute(k)end
local savedCF=me.Character:GetPivot()local savedAnchor=me.Character.HumanoidRootPart.Anchored local savedLimbo=G.limbo
local savedNav,savedManual=G.life.nav,G.life.manual
local oldCash,oldRev,oldDirty,oldLoft=pr.cash,pr.rev,H.dirty[me],pr.owned.loft
pr.life=pr.life or{}local oldHome=pr.life.home local marker=pr.life.guestGuardMarker pr.life.guestGuardMarker="KEEP"
local career=pr.life.career local oldFinds,oldBeen
if career then oldFinds,oldBeen=career.finds,career.been local all,been={},{}for _,w in ipairs(module("Career").places)do all[w[1]]=1 been[w[1]]=1 end career.finds,career.been=all,been end
pr.owned.loft=true H.economy.add(me,0,"guest-test-setup")
local bag2=Instance.new("Folder")bag2.Name="GuestTestPlayer"bag2.Parent=workspace
local Players=REAL:GetService("Players")
local ch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)ch.Name="GuestTestR15"ch.Parent=workspace
local fakeOver={UserId=7654323,Name="GuestTest",DisplayName="Guest Test",Character=ch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end}
local fake=proxy(bag2,fakeOver)guestTestPlayers[#guestTestPlayers+1]=fake guestTestOutbox[fake]={}
local fp={cash=420000,owned={studio=true,loft=true,kanzo=true},life={home="studio",guestGuardMarker="OLD_SAVE"},gear={},ammo={},rev=0,daily=math.floor(os.time()/86400)}H.profile[fake]=fp
local function streetAt(p,cf)
p:SetAttribute("OnFoot",true)p:SetAttribute("InApartment",false)p:SetAttribute("InParking",false)p:SetAttribute("Studio",false)p:SetAttribute("InStore",false)p:SetAttribute("Wanted",0)p:SetAttribute("ShopVisit",0)p:SetAttribute("GuestVisit",false)p:SetAttribute("NoCar",true)
p.Character:PivotTo(cf)local r=p.Character.HumanoidRootPart r.Anchored=false r.AssemblyLinearVelocity=Vector3.zero
end
local doorstep=f.data.door*CFrame.new(0,3.4,-5)
streetAt(me,doorstep)G.limbo=false streetAt(fake,f.data.door*CFrame.new(0,3.4,-90))fake:SetAttribute("Home","studio")
out(me)task.wait(.6)frames(4)
assert(me:GetAttribute("InApartment")=="loft"and me:GetAttribute("Home")=="loft"and not me:GetAttribute("GuestVisit"),"real owner entry failed")
local before,guestCash=pr.cash,fp.cash local hostLife=pr.life.home local fakeLife=fp.life.home
assert(G.estate.guestCanInvite(),"actual owner phone eligibility missing")
local K=G.career
local function rect(f)
local chain={}local o=f while o and o:IsA("GuiObject")do table.insert(chain,1,o)o=o.Parent end
local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
for _,n in ipairs(chain)do local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss if ns then fw*=ns.Scale fh*=ns.Scale end
x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
if ns then ss*=ns.Scale end w,h=fw,fh
end return{x,y,x+w,y+h}
end
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
VIEW=q[2]frames(5)task.wait(.15)if K.isOpen()then K.close()end K.open("people")K.test.page("people","guests")task.wait(.15)
local view=K.test.view()local box=view and view.box assert(box,"actual guest phone view unavailable "..q[1])
local card=box:FindFirstChild("GuestPhoneCard",true)local invite=box:FindFirstChild("GuestInvite_"..fake.UserId,true)local finish=box:FindFirstChild("GuestEndHost",true)
assert(card and invite and finish,"guest invite page controls missing "..q[1])
for _,o in ipairs({card,invite,finish})do local z=rect(o)assert(z[1]>=-1 and z[2]>=-1 and z[3]<=VIEW.X+1 and z[4]<=VIEW.Y+1,"guest control outside viewport "..q[1])end
local a,b=rect(invite),rect(finish)assert(a[4]-a[2]>=36-.2 and b[4]-b[2]>=36-.2,"guest touch target too small")
end
K.close()VIEW=Vector2.new(844,390)frames(4)
local function event(p,op,...) 
for _,fn in ipairs(handlers.EstateNet or{})do fn(p,op,...)end task.wait(.45)
end
local function message(p,op)
local t=guestTestOutbox[p]or{}for i=#t,1,-1 do if t[i].remote=="EstateNet"and t[i][1]==op then return t[i][2]end end
end
G.estate.guestInvite(fake.UserId)task.wait(.5)local inv=message(fake,"guestInvitation")
assert(inv and inv.home=="loft"and inv.token and inv.expires and inv.name and not fake:GetAttribute("GuestVisit"),"actual addressed invitation missing")
local pos=ch.HumanoidRootPart.Position
event(fake,"guestAccept","forged-token")assert(not message(fake,"guestPermit"),"wrong consent token accepted")
event(fake,"guestAccept",inv.token)local permit=message(fake,"guestPermit")
assert(permit and permit.token==inv.token and not fake:GetAttribute("GuestVisit")and not fake:GetAttribute("InApartment"),"consent forcibly entered guest")
local after=ch.HumanoidRootPart.Position assert((Vector3.new(after.X,0,after.Z)-Vector3.new(pos.X,0,pos.Z)).Magnitude<4,"accept teleported guest")
out(fake)task.wait(.15)assert(not fake:GetAttribute("GuestVisit"),"far portal request entered guest")
streetAt(fake,doorstep)out(fake)task.wait(.6)
assert(fake:GetAttribute("GuestVisit")=="loft"and fake:GetAttribute("InApartment")=="loft"and fake:GetAttribute("Home")=="studio"and fp.life.home==fakeLife,"real accepted door entry changed home")
assert(fp.cash==guestCash and pr.cash==before and pr.life.home==hostLife and fp.owned.loft and not fp.life.guest and not fp.life.GuestVisit,"invitation touched wallet/old ownership")
local seats={}for _,o in ipairs(f.room.model:GetDescendants())do if o:IsA("Seat")then seats[#seats+1]=o end end
assert(#seats>=2,"real loft seating group unavailable")
local hostSeat,guestSeat=seats[1],seats[2]
for _,o in ipairs(seats)do if(o.Position-hostSeat.Position).Magnitude>(guestSeat.Position-hostSeat.Position).Magnitude then guestSeat=o end end
local function seatedActual(character,where,who)
local h=character:FindFirstChildOfClass("Humanoid")local root=character.HumanoidRootPart
assert(h and h.Health>0 and not root.Anchored and not where.Disabled,"real seat fixture not ready "..who)
local deadline=os.clock()+4
repeat
if h.SeatPart==where and where.Occupant==h then break end
if not where.Occupant then h.Sit=false character:PivotTo(where.CFrame*CFrame.new(0,2.4,0))
root.AssemblyLinearVelocity=Vector3.zero where:Sit(h)end
task.wait(.35)
until os.clock()>deadline
assert(h.SeatPart==where and where.Occupant==h,"actual seated "..who.." fixture did not sit: occupant="..tostring(where.Occupant).." seatPart="..tostring(h.SeatPart).." state="..tostring(h:GetState()).." rootAnchored="..tostring(root.Anchored).." distance="..tostring((root.Position-where.Position).Magnitude))
return h
end
local hostHum=seatedActual(me.Character,hostSeat,"host")task.wait(.65)
assert(fake:GetAttribute("GuestVisit")=="loft","seated host incorrectly revoked guest")
local hostSeatCF=hostSeat.CFrame local guestSeatCF=guestSeat.CFrame
ch:PivotTo(CFrame.new(f.room.down.Parent.Position+Vector3.new(0,0,-2)))down(fake)task.wait(.15)
assert(not fake:GetAttribute("InParking")and fake:GetAttribute("GuestVisit")=="loft","guest reached private lift")
for _,op in ipairs({"drive","tune","back","out","look","mod","modlist","hop","park","home"})do event(fake,op,"kanzo","rim",2)end
assert(not fake:GetAttribute("InParking")and not fake:GetAttribute("Studio")and not fake:GetAttribute("WorkshopCar")and fp.cash==guestCash and not fp.life.paint,"guest private remote mutated state")
assert(invokes.Shop(fake,"buy","braunhof")=="guest"and H.economy.buy(fake,"braunhof")=="guest"and fp.cash==guestCash and not fp.owned.braunhof,"guest direct purchase bypass")
local restoreCF=ch:GetPivot()ch:PivotTo(CFrame.new(auction.board.Position+Vector3.new(0,3,0)))
local lot=auction.lot local seq=lot.seq local A=module("Auction")
assert(not auction.open(fake),"guest spoofed root opened actual auction board")
assert(not auction.bid(fake,lot.token,lot.seq,A.nextPrice(lot))and lot.seq==seq and fp.cash==guestCash,"guest direct auction bid bypass")
ch:PivotTo(restoreCF)
ch:PivotTo(f.data.base*CFrame.new(200,3,0))task.wait(.65)
assert(not fake:GetAttribute("GuestVisit")and not fake:GetAttribute("InApartment")and(ch.HumanoidRootPart.Position-(f.data.door*CFrame.new(0,3.6,-7)).Position).Magnitude<5,"displaced living guest stranded")
task.wait(10.1)streetAt(fake,doorstep)
G.estate.guestInvite(fake.UserId)task.wait(.5)local inv2=message(fake,"guestInvitation")
assert(inv2 and inv2.token~=inv.token,"new invite after cooldown failed")event(fake,"guestAccept",inv2.token)out(fake)task.wait(.6)
assert(fake:GetAttribute("GuestVisit")=="loft","second accepted door entry failed")
local guestHum=seatedActual(ch,guestSeat,"guest")
task.wait(.65)assert(fake:GetAttribute("GuestVisit")=="loft"and hostSeat.Occupant==hostHum,"seated host or guest visit was cancelled")
local guestWeld=guestSeat:FindFirstChild("SeatWeld")local hostWeld=hostSeat:FindFirstChild("SeatWeld")
assert(guestWeld and guestWeld:IsA("Weld")and guestWeld.Part0==guestSeat and guestWeld.Part1==ch.HumanoidRootPart,"actual guest weld fixture invalid")
assert(hostWeld and hostWeld:IsA("Weld")and hostWeld.Part0==hostSeat and hostWeld.Part1==me.Character.HumanoidRootPart,"actual host weld fixture invalid")
hostWeld:Destroy()hostHum.Sit=false
local function detached(h,seat,weld,who)
assert(not weld.Parent and not seat.Occupant and not seat:FindFirstChild("SeatWeld")and not h.Sit and h:GetState()~=Enum.HumanoidStateType.Seated,"physical seat release failed: "..who)
if h.SeatPart then
assert(h.SeatPart==seat and h:GetState()==Enum.HumanoidStateType.Running,"unproven stale SeatPart: "..who.." "..tostring(h:GetState()))
report("GUESTS64 detached native SeatPart stale",who,tostring(h:GetState()))
end
end
local standDeadline=os.clock()+3 repeat task.wait(.1)until not hostSeat.Occupant and not hostHum.Sit and hostHum:GetState()==Enum.HumanoidStateType.Running or os.clock()>standDeadline
detached(hostHum,hostSeat,hostWeld,"host")
local exitAt=f.room.leave.Parent.Position+Vector3.new(0,2,0)
me.Character:PivotTo(CFrame.new(exitAt))me.Character.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
task.wait(.35)assert((me.Character.HumanoidRootPart.Position-exitAt).Magnitude<5,"detached host could not reach real exit")
leave(me)task.wait(.65)frames(4)
local public=(f.data.door*CFrame.new(0,3.6,-7)).Position
detached(guestHum,guestSeat,guestWeld,"guest")
assert(not fake:GetAttribute("GuestVisit")and not fake:GetAttribute("InApartment")and(ch.HumanoidRootPart.Position-public).Magnitude<5,"host departure stranded seated guest: state="..tostring(guestHum:GetState()).." seat="..tostring(guestHum.SeatPart).." occupant="..tostring(guestSeat.Occupant).." weld="..tostring(guestWeld.Parent).." distance="..tostring((ch.HumanoidRootPart.Position-public).Magnitude))
assert((hostSeat.Position-hostSeatCF.Position).Magnitude<.01 and(guestSeat.Position-guestSeatCF.Position).Magnitude<.01,"guest cleanup moved furniture")
assert((me.Character.HumanoidRootPart.Position-public).Magnitude<5,"host did not exit to public door")
task.wait(.8)frames(4)
detached(guestHum,guestSeat,guestWeld,"guest after movement")
local drift=ch.HumanoidRootPart.Position-public
assert(Vector3.new(drift.X,0,drift.Z).Magnitude<5 and math.abs(drift.Y)<7 and not ch.HumanoidRootPart.Anchored and(guestSeat.Position-guestSeatCF.Position).Magnitude<.01,"guest reattached or stranded after unanchor")
assert(fp.cash==guestCash and fp.life.guestGuardMarker=="OLD_SAVE"and fp.life.home=="studio"and pr.cash==before and pr.life.guestGuardMarker=="KEEP","visit changed old save or money")
streetAt(fake,doorstep)out(fake)task.wait(.6)assert(fake:GetAttribute("Home")=="loft"and fake:GetAttribute("InApartment")=="loft"and not fake:GetAttribute("GuestVisit"),"second stand-in owner entry failed")
streetAt(me,doorstep)frames(4)local oldNav={kind="story",name="PRIOR",p=Vector3.new(1,0,2)}G.life.go(oldNav,true)
event(fake,"guestInvite",me.UserId)frames(3)
local n=G.estate.guestNodes()assert(n.gui.Enabled and n.accept.Size.Y.Offset>=44 and n.decline.Size.Y.Offset>=44,"actual incoming consent controls missing")
for _,vp in ipairs({Vector2.new(844,390),Vector2.new(1180,820),Vector2.new(390,844)})do VIEW=vp frames(3)assert(n.gui.Enabled and n.card.Size.X.Scale<=1 and n.card.Size.Y.Offset<vp.Y,"incoming consent offscreen")end
local here=me.Character.HumanoidRootPart.Position
for _,fn in ipairs(handlers.EstateNet or{})do fn(me,"home")end 
G.estate.guestAcceptTap()
assert(n.gui.Enabled,"consent disappeared before actual server acknowledgement")
task.wait(.5)frames(4)
assert(not n.gui.Enabled and G.estate.guestPermit()and G.estate.guestPermit().home=="loft"and not me:GetAttribute("GuestVisit")and not me:GetAttribute("InApartment"),"actual consent auto entered or failed")
assert((me.Character.HumanoidRootPart.Position-here).Magnitude<5 and G.life.nav and G.life.nav.p==f.data.door.Position,"consent did not route to fixed door")
local visitRoute=G.life.nav
me.Character:PivotTo(doorstep)me.Character.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
assert(not garage,"actual public door route fixture still in garage UI")
task.wait(.15)G.life.tick(.1)task.wait(.15)G.life.tick(.1)
assert(G.life.nav==visitRoute and G.estate.guestPermit()and not me:GetAttribute("GuestVisit"),"guest route auto-cleared before physical door entry")
assert(visitRoute.kind=="guest","guest route misclassified as home")
G.life.open()frames(3)
local map=assert(pg:FindFirstChild("NYDLife"):FindFirstChild("MapPlaceCard",true),"actual guest route map details missing")local labelled=false
for _,q in ipairs(map:GetDescendants())do if q:IsA("TextLabel")and q.Text:find("В ГОСТИ",1,true)and not q.Text:find("ДОМОЙ",1,true)then labelled=true end end
assert(labelled,"actual guest map details mislabeled")G.life.close()
out(me)task.wait(.6)frames(4)assert(me:GetAttribute("GuestVisit")=="loft"and not G.estate.guestPermit(),"actual client guest mode missing")
assert(G.life.nav==oldNav and G.life.manual,"actual previous manual route lost on physical guest entry")
for _,fn in ipairs(handlers.EstateNet or{})do fn(me,"guestEndHost")end
G.estate.guestLeave()task.wait(.6)frames(4)
assert(not me:GetAttribute("GuestVisit")and not me:GetAttribute("InApartment")and(me.Character.HumanoidRootPart.Position-(f.data.door*CFrame.new(0,3.6,-7)).Position).Magnitude<5,"voluntary client leave failed")
assert(pr.cash==before and pr.life.home==hostLife and fp.cash==guestCash,"reverse visit touched wallet/home")
task.wait(10.1)streetAt(me,doorstep)frames(4)event(fake,"guestInvite",me.UserId)frames(3)
assert(n.gui.Enabled,"second actual consent unavailable")G.estate.guestAcceptTap()task.wait(.5)frames(3)
assert(G.estate.guestPermit()and G.life.nav and G.life.nav.kind=="guest","second actual guest route missing")
local newer={kind="story",icon="◆",name="OWN CHOICE",p=Vector3.new(12,0,34)}G.life.go(newer,true)
G.estate.guestLeave()task.wait(.5)frames(3)
assert(not G.estate.guestPermit()and not me:GetAttribute("GuestVisit")and G.life.nav==newer and G.life.manual,"guest cancellation overwrote newer manual route")
local now=0 local hs={UserId=11,Parent=true,Character={}}local a={UserId=12,Parent=true,Character={}}local b={UserId=13,Parent=true,Character={}}local c_={UserId=14,Parent=true,Character={}}
local hosts={[hs]="loft"}local messages={}local moves,entered=0,0 local token=0 local visits={}
local core=Estate.guestController({players=function()return{hs,a,b,c_}end,clock=function()return now end,token=function()token+=1 return tostring(token)end,
hostHome=function(p)return hosts[p]end,recipientOK=function(p)return p.Parent and not p.dead end,doorOK=function(p)return p.atDoor==true end,title=function()return "LOFT"end,
send=function(p,op,data)messages[p]=messages[p]or{}messages[p][op]=data end,
enter=function(p)entered+=1 visits[p]=true return true end,clear=function(p)visits[p]=nil end,visitOK=function(p)return not p.dead end,exit=function(p)if not p.dead then moves+=1 end end})
assert(not core.invite(hs,hs.UserId)and not core.invite(hs,999)and core.invite(hs,a.UserId),"self/offline/valid invite policy")
local ta=messages[a].guestInvitation.token assert(not core.invite(hs,b.UserId),"invite cooldown missing")
now+=11 assert(core.invite(hs,b.UserId))now+=11 assert(not core.invite(hs,c_.UserId),"outgoing invite cap missing")
assert(not core.accept(a,"wrong")and not core.accept(c_,ta)and core.accept(a,ta)and entered==0,"forged/forced acceptance")
assert(not core.decline(b,"wrong")and core.decline(b,messages[b].guestInvitation.token),"explicit decline")
now+=Estate.GUEST_PERMIT+1 core.tick()assert(not core.isGuest(a)and not core.enter(a,"loft")and entered==0,"expired permit entered")
assert(core.invite(hs,a.UserId))now+=Estate.GUEST_INVITE+1 core.tick()assert(not core.accept(a,messages[a].guestInvitation.token),"expired invitation accepted")
now+=Estate.GUEST_COOLDOWN+1 assert(core.invite(hs,a.UserId))assert(core.accept(a,messages[a].guestInvitation.token))a.atDoor=true
assert(core.enter(a,"loft")and core.isGuest(a))local replacement={}a.Character=replacement core.tick()
assert(not core.isGuest(a)and moves==0 and a.Character==replacement,"guest respawn teleported new character")
now+=Estate.GUEST_COOLDOWN+1 assert(core.invite(hs,b.UserId))assert(core.accept(b,messages[b].guestInvitation.token))b.atDoor=true assert(core.enter(b,"loft"))
hosts[hs]=nil core.tick()assert(not core.isGuest(b)and moves==1,"owner departure failed safe return")
ctl.reset(fake)ctl.reset(me)guestTestOutbox[fake]=nil table.clear(guestTestPlayers)H.profile[fake]=nil H.dirty[fake]=nil ch:Destroy()bag2:Destroy()
pr.cash=oldCash pr.owned.loft=oldLoft pr.life.home=oldHome pr.life.guestGuardMarker=marker if career then career.finds,career.been=oldFinds,oldBeen end H.economy.add(me,0,"guest-test-restore")pr.rev=oldRev H.dirty[me]=oldDirty
for _,k in ipairs(attrs)do me:SetAttribute(k,savedAttrs[k])end me.Character:PivotTo(savedCF)me.Character.HumanoidRootPart.Anchored=savedAnchor G.limbo=savedLimbo
G.life.go(savedNav,savedManual)VIEW=Vector2.new(844,390)frames(4)
report("GUESTS64 PASS: two stand-in actual R15, owner+consent+public door, guest garage/Shop blocked, host leave+voluntary exit, no Home/Owned/wallet mutation, three phone layouts, independent consent/exit under remote busy, guest route persists at public door and restores prior/manual choice, expiry/rate/cap/respawn")
end)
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
