local PART={taxijobs=true,parceljobs=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bph(Cc0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6F_!vbpH{3k#lYesDV3;+yZ0wEGrI0Ar>o3Eh0@!hdaOrU=h@iBF#ff~=xe7Y{_d|`e0@A1m+O*<ohQ<4;Xh7SQkfIwk@0(b&v0;{T?i4cdXMy04rfGXOkt%43=)1I&=Y#uF%<yBYJwmce)L;&d2){R!xYKhPQ9lmUo>*(K`=OT~(4c#Mj>nU4%EhOcIX9GVcdwO)xYxF7QhvUPjBmpXxZ89*nOti77od*n2<Rlj@jZpGW7@F`!>HeF&=X-I|$Irp}pwCwuW;fI>_Pa-B*66f3BW>|HaDNZJch8|gv<?SH+H5vavb=ZB(fFc+9lQx2`aOwH+-Y+>^_M^2!7d}El*p9nq=O3wYzdAzXM7F@)<Mam_=SlBGHm!6CA7knN;AO{TSZh7)uBb$%?1pMY67TXkeE;>d@xjl3r+?D0|XKb6PXLl1cij701hWK<Ala3DX<}B0x9qNCk{?1-&de)=nrRn5{ZPu5APwJGgfA0(n<81MLWTX_yRjLi>g{}C2^s!fV82D1}~09;=-0HlgUt60K<dPsTQ??;AO{d9g>6j0#i6}fj}<2RgKz#4H`0-bxa^_Gv?)}Q8+|az2F{;BFQJR!#We2&-NdEO=c_&Bm3_#O4{!=wlqG7VtRw@^NPQplU}ffy6Mf}gQ}??8Baw=DbtH)b$vxF5fw;LL=lB{Y1Gyjie28!Qdgy*GBS;#QB*A9601wCMQcS_E-*uKDx>};q9XSo7OLHi>dEiVqIv>F=E4APx6~U0MGB73$>x)!4gSNYJ{W(~hKIAyK5cSYd@Sz_G|9)6CF2YNieJO^=Zt-_#Ru{SwecD>y?+w~|Fl)p$EmW2_$FU_(ODMTwN34;@Xz#FF@h?!!D3BBU?2pXb#s9!)|*`gssdwpFfN!?F))+_+jySG$1vxfe>9TO2-rw1&E)f+^Eq_}`@5&N_|%jzZdXuu-2g%N?=f`HIsF;sd%yQ~{{CvsSal=A(QZgal-(`ggR|jtGp@BhrVizypjhXTkr9FZ&W?`?@x(a6w%ooyntE@*Xv8B`HX$C$!}fdO<e}V8Af|Aa&7-%-v`yQD!C^xtNcF@YJ@2uUd+c6={VBsT8xDJHYho?64hD&i2D&P&HU4Z+v1_AAo{fb>20}^G8ZM+urxc)n07h-e6HRE0#?W{o)@U>u*Bp4}aDcfW(Hh}ccsRoZ@2WDp9nuJaAS^TxNV))NNLytj3W;^Ry`0JqTrO1tbLwBV3BJWBw$i!UsUXk2;jE7K#-kRKGFu~Cab0(|BHpPaO?B%Heyi9D-pqRt7^~yq#hGC9<}X`25XG3YFi~B$hIlwt;zS|%vw1^~p10=pZe1T99I!1TRij!C5faC-H&c%M-3%v$&;lEEV}t9o%i(Yjy0Wg+K9duRT_an!s}*V3R0k9)$%aF#RSB>ch(kn`6xc9pu!Aw0U_n6FN@AHSP%4L_Si~B#gRn|HI^JETqKnce#pbkBoWX!0gC|4gLbYIufyEx0W;qjcCZ{k~3ru?<J~j#5?vtDoqg*pH=6Is2M<T;~q8K;D7|In`)obsXmW3^j)*>|Z!%ZXYwAS@(5ErScbm6K}IJ1_G#Z4}%pS8G6(^QS6SE9RH<y0!v%#J7u@g{Ok`c%o%yq{1<I#or*X2Lb(BEeO475C*5WiWvA;L;aY)xNOf+7-Jh)GZ;w-5ahh!bQ}U9E6bM>PEw`G?SBPnn<%kk%L3*piEo{2$Y{Qf)fX{Cz8pV8X;PV6gn#t4bE<y(;0gE*yKz8Zj(wRbW))+R^pTIVWb#NhKURu&P+<vc1%be{QY7(KYN&&LSL5(Ta54j$#$2NLSIV=8#ef|xd|b^_xc;1(V<VL;FPg-Lw9HD&owAr!uXh<Gi=j3AUs4!;4%G|^f&q}xp}{S(b+xRC?CdWpWYsuqjOH0>)D+8^gnh!`&{6oFz~U<awOQI!myiCbPJEkzdMr{C12?``GMjtRB$Lnb|bFp3o+eBx@$4t$Lv;M=Pj}%*yc``Oy5FDp+?lY8i808rfX{BI<g@D)PJKCX8H4ae48h14-AaWB5_?_6zakTaxn<IA=IsgK)6npx=k$(*9{kuuyYncJho1->fzYj(~H+d8rT(K2r7~|O*!^-EV!~%BfAg~6!lnY@q?=eLVY3=mQDm;93r6fe=y26L7F$PS;lyA>IrqeMm1;h$56w0cT?57ve+J*kr6G%o6d9EH7PnCHZ2jgK}EGVX18TQqwo2cI$KDb<afwl)kH|b02W+O0bk$%fB}#Opp;r^W!PPcF}Ca38$Rl#s+5X*L=xeFIf@YXDlLZD42b3;u$w~=AdOB%sWrM#Dp!sA$neX`ktV8>q2sEAiBH{#5aCa81qdWCkwbu^<;#aPo~n8-np!mslmXf~p@8PXnu;-zLqyd?)C^~uLqy$mwpLuOX5xFr>|@<K1h&X}9jOjAn|Icx{<mh3txze@f^azR@9aW-+~Sq?j8CDz=k5O;-TV4ls}mXSi>GB3ixSx`$g4hi2C~e#QTF$XPwB_`TzZ_(ySv@rlk}&1^cQ_P7$tm;z9=OwHY_}mBzm9!qLbYbuj9d&|Lvso*fr8<igKvc;nH?<VGjHBATZA9pwEZxUUCd@L~zil;AqHDJY*&WM3qh`<tzR4%~~Vg4}^vY6V9T%YZGgWu__90U5N!$h}mLS3z+I6gFpcj9zb|dkx(QKngs}vL^kEY!2^Vj!V6zmfUr;6H=T<S3#~d(BkS+6*ygm(%?dSIH2{ty0A7c?o-RIi)3pK=z{lVxB}H6?KsaQkDh0)I_<1K1fm*Jv&2-jP*FbJBQEL*aR2^TKsKAci+)MX+9;1!Ui9B3qH{bn<d9~PV$hz1-fO>)RO=8Ym3^ltS-Vlszs>7XHtq@n<X|Ad|&I9gX+`kzi46y@k*x*hm;Zo$2Ja5`IKY6G?-sUb}d-17UZpi%(R2u}J>n5Fi(Pg`PpS1$)*L?a(E7-;J=N^0UqFZz?PU+AarSM62hmZEQ&-Z5-pHiVvJkr@d?r-~pg6!yI!da0Ir^F=_Ibo!-LHG5^oG|wLok$+Ob-%B8^lpc{1QBEqourb$0g?xj!{7AyQB5iLzZsimqAb2|Q1(hGp~#8sCb4Fk|NYGukM}g1#UP}U*Dl@DMxV3uge}|aZV8kfW%F+B-#o+Mo8Ilo*>mz?|74yY-{N|>*U$6l?Y&W_lZrER`0x<9<-Yd&oI#&ZLS<$}aKyl$nff)@%vwLYJ*DE^*yVJwT`w~ZbI$9nrN2$+N#dL^QY0;3PX3_-_bx^{37=J{<o6gln*k934TCTM92_VTi6jz%I1R%rlK1o>Nt23Cq|`V)9#b(P1c@Zd7(he-24FD20096}-?_XbK>pzU?+?=gfIe=yxGT0t$xX22U}V`n{|B*Dx|(i7OE}8Pr&(jbI-IcvSd-NO@6-S|_I={8U*5!@8xItKw%seS0bX!W->x7z>F+@(F2H~>Mys@m7lP@yg`~T>sE|Z`XLD<ED;)MC1@F9tY?7JC&!ZE&vtB#kV!&G-(gJ$$RS#kqW1LAMPN{$_BV&|is8LJ>YA_ri-3GR4ND1x5tyK^`nHpF=$q)-N(T)?Bj=6B?YJD2?v==J_TQqqF(ZNBVSL|f9e5oDmr;C5H&r6t0z<rr=Nc^BLTew!dOae7!jStlGN|){J8A{i64Jyx_#3SCt5Q2BF4jLFg&ekW;0dUJv>Wpkvp1!G$^*0)$eu<2i%>nK*MxM}*3%{NkukDQ6j>(`skL+!><pnT5b#S|XW5ZW3k<{9Txc6N=1j54iVxQ}FYc6Ltb@3>;B)UkkvC7d_;bnH~K;_xV7C)l;<Sv@v*us@kwT*@LIn*cX3K%SXziuYriSbHcTS$SsbHcTZK}^3Mex2b_peJV@`IYOPZ<6FA{5%{+o5GxPBsk4E$`@qyf&v-m+pj3w<~j)5s=*cB+6k0vOvy@LJ<Jz|`sMx%SQ4zF#>i7SK9*SXWiRUP!Sw5(ZapW>)QJHc_X46sqS14&Hg1~!@O4_lPotFrN9=ipVOn7r0OKivL(r1NVJ3gdzKhqG3E#?};7%`Bi?smS`SO6f6GSq^t#21%DAT~nZI&*M#M1S_kU879Upquz=*J{1rT6E^XN}^OW3PyYK#j&Ckln_NSzYXvE<@<`6)}q+C+q1ySEh-5ejR2k^T2?4B#W?{2UitIpfjQcS~n9-XlZrQu;B*hbYq}xyZPJUV`!ag1gxs`qs&%-qC@E%UE9eFv)#>;3efn}MGQpH<@$Z(GGa^>bV6evPuK{T10%xv0^-S|nY8Xw=Yk%B25Rg3=zv%q?nc3r5dM*pUmelJSJWmk9_mMYsPyHmiF4S<so2ZNGYacsjti=i>jF3&(Z)4=eis<#m1KTjX>ejbZo>3barOIn5~EU8>#Ie(OcNQ`0E!?U-7mq7^;w7lIPIYbz*!@K=#W-2#u{?Rhk`4q3`UZT2|~YP?~MFO|3ut^LWPWCy0MngS5HS!Y+V!)uu&rnYQ+Q&43)I$Ka?PMJ9Z+Zvn6TmEZ#>CeO((am?}Mlkw>6~B1UTBERdsC|D_R{gtn>@k@JX-rcLxUW+Md2Yb0vQzy~buOc@$#1kE6X<cCJfdF_)hxjXqiWIfuWl@zb01~cJAmVC}gp9VZ46abIA_Bvp{s-nXYL{@V#c9uH;^$cs?8!>aB21T!)UZF+c+mF0mKoM{9bpb5zc_WZZ&h6t;_y+m<qrW*WZO2Qdqdg!(L+-=Q2j`!JX*z`JsS}Y90Kp*j@6*9Q@6WtoX_wf;$J_r&DX2ou2PeHCqhTYfMOBi1oil<I^y>O#;3EP@S_tx{#%nHDn{nNBjXj7IP?}vcO5C&nqE+{|OuJNO^=aBioJBhn7Wa22EO81>MGWfd*(CpFe5msc1?me?kTkRnV?#wVpN=5N75|+Oq2R_)TN*&NVlthgKmCjmLcah=2hT4vVx={2N!{3?bsmoF1XCAae1j2&kP_J8zY<I6aw(eecsgqG;dnMZj8&<Fp_eEI8^qNRf~08!xY~!KjPT}Pck(~)AV1tt%oOS5O6shE(F5okK@lv_(O|R4#hUlC@NSgVF$1&uK%b@b@KxUvdHt>APeI}Qam_j0)=S_r^A|)zORcpA5HWywoU}YI+m}i4m|82bL(m2%h^zccfz?*^t5M8TJFf{GtD>NsMJGs{-mRhs&``nK_mLuHi&@r4#ZWXtvZg|mH+6_qZ1+CYT@d<7-Gjq3CsFkPa{t%Q<?aa_R9W8EJ(o^W9t*vCkBiPagiBO1mybsqzh>d6;;P69GHkROM+*^an-ycUc-|R*ZHs+>#PZ&5Q5rJ^fEx}W+t{=Q;w>(S@8^%88vAYK<TDEB#i2q)dTEmKCVC?@i?m4txt;JP{atgkj;^U3+K%VmM`-M5T9V7~c3)S>Nj=lDlf3z`mDtT-5-Yh;Yu?KXHYw`ou!4R%9|-P<Hkn9~)kqCWdn%+B&Y;BoH0$34xes&6Ne9(6FDw>Mc}@#B%Az*jlJ1n1%eklUCe!XbS4HnIL&awGt}_R;)y)zt)>a?Zrw;Pk|6b=8;OS=G(>yXcENj)Gii)pR;;C=^UxD6kS0szh6q&>usbnZLwZ6dp<b8$YF8-qZJHiv9q`IaLF4RN5&#_Xw%mjHykii9q(R7Nseq%X=Ae2*4!B5lTNIk*sGCL<%G(VE)<*a3ZBi^lQ;||1uxbW?iThc+tpnYf^Rh+nwfHU`w{w{c?&AthvT*I~AMAcS_%Wsw&R84;H3`V0J_W3AV$`gGfJ$8tApicsW%S^HL+5Zd)561oPTlA%M@>_z1&x%6-i_zNjwseqP7=Xil)gA`F5)O8RVnIcO(_6~G!;XRn;vbe+krmz!Q~jF`eS+aG2O^{AphsTgI!o8vuXI_D081Y4Q>WUHK|fMzpEytl$^si6<Su5>U4JYW<YQ&mWGI5g4Me&NStE^D2LW%)sloT>XHaDW+hhgQfeuVEdAr7N2X29LKcjClvMm$5B;oCvD`hL`BREL$Wx)2;?d{BryPcHO4DbxRv<HGF`6O!-W+74;;>omC0AZu|A>@-k)pBLR0{?i{pV*QL{6_*zDh#RXEtL_#MhUA42&k}0ays@zsm3NGLpuXJEgdBVhGY|so7idU2F%z$)w2OC{vOKd&P5#%GjZ<q3N9wq^n}r3flhzbzu;)dtOOPSSv_12ywREvP=PcR2q7L^2v*hKY8AJj!yT?h^G}|``W}<LJGQAR8|WmrX6fIh8~#6$ZVLQ@>9lh|7lFlu-l8tx*e&yW!8=_@fju|*ugCLy>?#URUaS06OQW(b*?lL1XXn??EzDIKV@k%MTI9C#8mn}KeWxBUMXHwY@5~IjjMTrw3%bwl3ry?xRu54o`lbr$-X7eNIl`gc5@?7DY1K{I^F59}1$iwYBriIEXjoRKev)VAfrI5wUENAwL(4(bt^ia1xykll);G__VQ_ciqm?Q##XWXL@jt0AT)O=ww2bHKTP1g+(~}=22DfhA#dYt>)TRlTCZ~uM#9S)g47L_dOE>%ha^qHUZc@}p_CZW-Jn;Xhg+A6!HTI*M<FJ)Ri5I7o)~7BPl-+O$>HI@e$_xB;#sQ$Eg~94z#YC*->4Hk=ZuXxyqoA`y3yxACEka{4KPQXZAfkHcU?6pThBal&F$kc}t_)mxO5MWR1Xm0SeqyXi#w%-G_Ng8%Bq1NJB%F-^ZBC}Pib|`Yd7gqq+Z@}Ho@-$$x&rG;=2PZwTx}b=!hi=N)&0i_NIf)R?i{o-ikFDu!ncP$8N;q_&SxK&13RQ$@;%pQ+gO$Hr_DAW*p(pQ`czd7OKV^zuAuAv)W^)w%FBIfBf|0WE>eB2Ccw2qfviJDz#!|`64VYb9o=dC;%R7Q0SbrX6s?>;vy5l~(@wsSM1>EdPy`_DRM+j2U7%=8;8<mIYn<IAxv-^P2u9o&HslfUo&F~#Tz0X05p{6Y)J7ONJ8J4jiD;iJGn0m^Wo18Z_rELj>~(@MnKp>&%+7{pAA4FscK*uEWqShyfvpF)pp@DkV<XE}SScatw>Mad|12!IR*8BIG-)6FxCvA+QanD?OC*02+9f|2H{mhk>f$ZYD_&L0SqjiYY*pd?twL90!E#<5sX0&PWX|_A2Ey6|S~9iD+EtXI<k}4_;fl6eL}dKHD+j_~!oYH>j7tG3*ORBW6C({yE|e~*EL4n--ZHWoM3`ophIT{4EI~X$EDr%h2&|dZ9>z&O(t>ErZv=RvZ8OcM34h;${WS;G9oz#vuAV}Vox>b-D+;&l!E6Rv6hRGw792=z3WThzin+G(iA>H4Zo?p?Uu{f+_9XeX&K?gEytSID3^nfIyfY*)LhjY7(IxJYR>zV^gt^ON_w)2(dpKJPhpedvR~B5d$P)>WY(`m6JJ2V&xItKAYC;nXv6jp`jA<fKk$|O<EQ?X-J+E97Zxla5VQa<--@T^xr**lH!ZYm|EMV@!fX9a{1oscEBd9CEeYmF=XE)H^;f{WJ;*WaZz^qPW0y^0tY$Xrq7m~(f+}qAkS+=&S_h;yE)g?3#Db}3zv?A}-kyEn}NJLOpgphQab5z-oZm<$Q;2IWYMiVIZ$^go}HhutUM`n0<ek)3mxF}KJHi3%(h#I_n*1l1H9FGfM?kDaXQJRpO(fO|tx`G_}hS-<QWndEG4m@}=;X!)x+!5;8AQO?vSGprRh5Be`OV)kW^m}f>@@Q#a2)jt<HHlnl2+Xn%!2r){Xy}yVwA58<UC&T4y?)^q=|=NKP5n~emaNg6m#{yW>lsbA3sEs5+^AClfZG4C?9&M|&AEF`Q*C7RhbEk!G|N60*tgYzg0F}p8-RIXyb|%yy73uCd*(-6B^*|{3ecI@wbI)|4JNlpk?8!WY1=IcL*pHe=oX4GD>R-o0XB`Yr-kf~pf4u)YJdw_YT$rWG#`!y05p>+0i}IM*wtGldEi=`S86%w7kFX=PyZQS|0MldK7=EuCf31hC5-Wbp7?VK^tK2?ipyj>+o7Dmh8Cb~n%;76+YnbkDuZ(`j@b?^%I7s6URTQ^?0XS7ku7DSMD5g1_7n!<|AM?4D)koOsGwACu~zUDV1)Ic7SO0F!66nD7;?{!1!%DH7|Q-a=aw7h3TWjwzBmQ-i!*-L=<tXlohy}f7>|mk(-k03lW9f5T~1w@PAI^KGrgN<9<I7)Bv3m#jZ$yUrf5Sw4I+82!ESVM%PRKO@*Sbk3Uo+<qezXlbhfrP3={z~`u&6emXSi0lC{8sJ0W&^(N$^~wlvP<v&`7Dy&^Px8><Kx>anB6cjDAEG$;T!-VBY#&jqvM?uUWru4U`tlLX|$4$(HwT=6&>F@vKY^t@130>st3YU}$IfaCUE-}G)>6#AjOxJ?Enu|UGPx<%_3bR(Tmsu;IA@Xt{*tkd?4M}XLyI?mSxDUh(M*n)z>6{}3=+PyyJJ4}G1D$LQG{`2k?V5tE`N+9{DgBoU^pn09#qk=LIyw3MSDV5{hR7LQovFaRjS5^@%Ra_vdoOy_kAz!cGC3w1Zw*s`<91GxN;iQ}qUMlc+Xn^>Laouv~*Dp-y<V0q%x`Bwac2tUMQu}j-LY033?nH8Tb}xd+31BCf6aWftJ_*7mF#}niw|Sv>!vA#Dr&7N*#G%)Qm^O@Sd@1!?7Yh8lL{V<Zf~%tq+7yM#p%n99XidVS)QX4EW>S3QeTy7;Cw|mFX&j&}m>Yd;He<9O2&NRWkF1q2b9e+u@pl|VRy;7~kHc)!-0<aEJSHZM#?Kjm;IDq<7LY^_yHJLPLG&YfFS}wQnc&(;-N*5;;Q2#Zu&@^Gfp1sN?y!$)tg{M6SbfE=n&gL^PGtU7dw?~s|LjjLGKkx!vZBu_%<OTl=TtJ3pN)jD4X|^lFi-_>lr5oF(V3<v5#qtyHX%+RZ#kuH3L?=BafNz!`F#shX#uv0d-&gQ`l1sABr{#b#XtdD3=v~<&UhMUpCp1cHa{O&$0NB}`I1<y0pjI(=+-eylLr)5wWeM=W@C_}(^xW77L3(9WRqK7XRZOh{yEUyZBT#>xz2?GEKf~UH$^xp%wEfFWbx}jlzO))cTPM|`W^zB|CZ+cg`<JAVZVX!btr*2{U6|`c^GFoqtE?Klp~zmz36V5uZz?%$GQh%4?sPZlo8J*NGgeV&cMPVmMjj{FK18Et7Ds<BEKHYUlDa+P%%nIeGk|1UWJz@=!wbNzXqjy!Y(Ikt)@1<C{oTM8G~DqMin1BB+G_=f}=WIQv3|+_t%$U8Qva81CMkfCeq{ziJ^y&Ub4w=1Qq|NTc7~*C_wgSzT5XG)QeJHv$QdI(tj-FW@g=Ek`mS#xktUqq~T$Fj^km(B|h{COm(C|L=Z<>a*cSP8}Q09f*D9Fe^@4IQLZbN0p7SDa5O4L=uCAgV|L0NkA|bOD%T*88i|cp?e48Pt`0I9^Rk~<mrAVCDH#GRWCi?VN+SuB?~L~jY?0-2s28k1R07(nvWGun7?B%6JX$o}$2`a@kso*CQYqqU14Zi{sVoo@K{=ibr5@suv;9s8pHsxYUa%3M8|~VVB1uu3$<8Z{s;de$zGiM)w;h-oGQ=^?>Qc6lRXFEMVuqRC4wzoov)|$K@gu6D9l1zRZ&gMaDuolV9<f~gGMPT}%=Apkv3N`Z>e<}GGx`9w8W(OK3-(iPJAzA#4ht%5lKs6tg6|J+H4DIbt*}RLC=M=#Fode9x2%{$;n?AlHH#LO()k}6p~pw*g&_Iz^_?Dj)0Jk_xk-$b@d0o5CG%mMz0Qu)))q?5%G>nr!iP)NY4guM)t4#6fAy!XzQPyN+p7@exdB9KWju_>aFIqS4+EAaTz$+eY&!o;>5PJ%^r<p2)x4LW$G|l#!2DXdRHHB038a$h1WTucj?OH{{ac;mn-8S8+TXA;aM&_n2&$8`I<Btdoef;hRBS5_Ch9!Y9(y>I3U&Saw(G{)zkB8cpViG)B(Yu21T&-oD5Av`*~%4pj%-c#fJ`dxMQu9TL}Zf-%AT!>SiR!0A}0kSIG32wfH({1+dnkc$bf7EG%Q^NX#N@cEeL7s$<3yPQL@5djBbhJ2H7`dtswG5j^!3IEaVd>QxF?vW$#9_?}rjDd-c|ahLQW1ec{2Zpo>jc4frlVzG0hJ6TtYLS|=_(&-zJBV|d$Pgz4*3Xb`oA`myp?%M8~<ny!h#+Hs{e`S}iWuYKJz2Q3q)fiFf}(kw6<zj%^IBH{&Cz{G~JzXJD&K6%LDU#y&vsYY*=mum_NyT;1tW0y1ULvx==M2?X^ldW-oeWY0sDS7qXUq!xK_h;vGxy1ws$9<>|A%Gz$v7NJ%nnoblTo&j-sUL^u+x{Aof?Sbpc-0+WWN-u7`d6`=784wpT<nZv!LU8n3_A_sAfY=ca}@S)kw2%={T9V0+9`T&-?Yb<>%pZV@_1|;h3+XMF~vNzl=$I3_93FxDFI@>MSJ5_vsk`Y-BC`SW8q#UDAkI*6Ee97PaIW}ABQ+wVdG=*T7wrwJr#ykaCB@1+NeAXL2@29aLj>M@V`FQ9#+O{l~6dw>x5{++Um<vta6WRLXJ!8jr{16OLcK1J*<WIpoMJFZSkq8S)sF9R=EWOl5i}RMI%ZN3QI86Mn<m@?p~e1?HDb$+c9<3WJG;P={g{rkoKpma-G0(6j&Z`vM5_dw5ZyZ?xU2^ppuNiW7uD&0|?MM9&Y}Yy+;hpZSTpA)tVR%J&@r*YcU5#DNS|9Qol%p(g9WBxR`dKORT_25OMC*pfh+#7b!BVW<K?sb5{(UZs;|K@7Z}fwQEQrluTT=EbBguhZrtds0#5fQ~9^{H+Miqig2yi`bPC@%-c}vsZl3I4z2pkXi>{kw06a?hl+JaZ?!SbIaGpTKaHsf?o#+yYKCLsW%Bj$*IYnM$J6dbXcpENTm}cB54{nlFL2yu4x(Z)<vt370obDQ5N$uXddlR%5Sy6?@R*H@5^iE8!W96pvr)1aY!P)iY>`whM@OUu9T>9|MeQ&p`Yxv#DRGz7m!vu+@c&VA*kBfqL=Gw$Cd_X=qRLzi>kB875*fysdnK52QK|Iz8KJXqK74F*X$o-C7kx#R_&dM=g9qbtP4!xWjg}t?-zZi3M2{bI)d%cnDK)f-aKkhEL6|K9XEZ(q4oUF~f0^NwBz4gaBdzC&(I8+4h1weLz1r4A9H{m@KDkt`iwY$Z3Fp`fSDcL2gHYM;JNoOx_w^CK34pba+a5j~2(I3Nac+n4@^1@_yMQ4W|I;O8ebuM7t6R#5Kz0g1jSMAh%N_^rmJI5`d(nc0qTBh|M*Mo89JzzU{NfKDBaU5SlxE^HDV#gw=st42LBZb~p;f=0>aU7cvq{KPhm+Ip{6)i$RKt(-GG+IOdZeVOJLqDG!S~eQTuw!jC%efG?)I!Co`c`JNz_qfK1Ii_x_@MCbNQBG%n5?)#}fLVP4hemA$UJObD9!b&5pAKSgnF0cabx-Ze?Kh8_cu&=a5<lCr0#E5@IUcN1qVAu^9Abcf#)W>jf^-Ejb=72okKHctC<($BNZ+)^7sXjTBB7gsh2tmu|FuIAvK<1Nz9S4Z<Nf{V2D!m$xskW<YzvK54Ch9apOT4Y-N3sb@BaA-oGOtwbFc>=t`;`|)pD$qo+bL_8c_hcm1jG5F;I4!^8TtUXX|n?JHY-ceWT2#9j>!Y(xSBuq>OjBZtNNVg@qW42Hd(zV=>1DaTHh$d~v^pN#V!H5?tym8Up>hGd<v+1=BB2+_xhB4}$t`G7_jw9uRkV-+``{wM^7Hsb)?1T(*ZTjlkX3|~M=c9xuhqx_eKPA@%J6(^WPDFl4H|Yw3ft-(8tqVsx1756dU<X663O*YMOAb3bV#ZO3GAz68f~X=ZF;mlZ@`rJ8zB|1CxPzkC1E9Htt$CX%l6K0}c?V~q>laG(9}8?*0CwdlxicL2L`~)U%zK?pDd!O`MO#xPF~yV_;_!)In!7;`Bzjyn(#tx)G&1`W;?kXr2ubnK0wjJpka#vWXi3$~U~a&t3C=q1*T!9XArEF@5BlURvZZnwDfXYjS+RSiEm5}`0opxW91$gakPp1Y-9C~~2TkX=xJuxLAJT#>yr66V!F}-Ba-T^y)r@p&<(?hKX(*4LBmQ2MNc-yhLhm?rPWl0ZvV`$raq7ubyiV(s9iq;XDNpyXu75}MZoW=ZI!m($6w5vgfm(!gDBX;{+a(5eFiiCmPN@DY6xx+J<hJnKJBomMF##^#Vwb2(Jwrlm&r}HByD#hrY{>kT;WwNGIsu%*ESB!Itabu4vbK<*>qEcyp({cFSUfMOQL*s~H?7#c9^AddmkJkM?_uaQvaH@uqbH|mJ~0*mZ`e13v=(b5Fn)1>3~r0%JC5U!R`<A%*E+`3tGNr90xl4YZ6CU})xJft7p^~-h9()5%?n>HfjUKWt7|4o5<m?(>q*0Fs>p<9Yo*_}^zQPNbaT5snJ?()4=;^7Kmgse?cm(JdpVMq_I6I06DgE~(m><jaI4FYR8Vtei3o9Ng$7L+-5a^j5O2sk6eBA1=2|!a4UPs!1C4Y+MJORP)Ce@x0XV@_I+@Mfoki?eHQuzA-~R8L$24-ySF}ay0GWtbV;dh0jd*^sd=TjifX+-UpTc`tzXtIBqK017w1mPyRdVfE(4S5J1P6vqL`A%`6ipeX+;d8Hvm$ZBu@t#0rj4~c!}0%Xt2gt}3B|p{f`X^`f%QM+BKRqR4MvEhMJj?5z=t$MIp9+7%wnHxr5YujGLH_zuystFD25(l46Kd}L*+qR!G$PQJwcfilB-9$NPKdq`r$M&<A?Jw*H<v)j8kp4ir5im)~u_~v3+Xn`jy@DgbNKR7A;Y~Rf3a-K@MwcqWcKjv>%X;s6ct5*b3tnGZ36{xhIjRqYQCE(6y6<lny{x`%KkMDnex=9FY)}^+5#!4V(tk*CuCz^?N2!<#>KaFH5r82QS#TQR<2A;@FX_6R09Nbz+v`XQ>loSaqc9K&DIfTh58*EiB@j{V-S|izlZl-m}fp;uW*iU`edkLd()H#$%OI-u1wb6;t-QEQ&N4c5zkI_h-aifHat@95nxZK%0yd@|8X_^at+zUUcN8zykXB#E@YuoST!+hn~Igh30K$aHQ4;Zp|^1`wErHk4Eps?(R!!qvv`FiXLjv+%ezQ*=?mSzqxunyrr=#&U!PVc~{x8HG2G+?LtgYr0RbP#2kr48}Kw)NTR!+2{)KIiVj$`Aq`2`&dQ|p>j(!1A5^EA5LTdQDHC>33b%XwhQ$jG09NfpHOvf0`;W;7%BSAwJm=5_pbY7ut3fVqqpSm$_}pk~O^wLlC6B<czC6I!7-ul%o~eQFVu}TH<w&9ba{1X(6pK!GhLU|Ei!D&9&d`5kKTZ+8DsIr&MSxnBxSlWm9S*Ny@M|`LKJALGp%Oq|%FFg#&>LqwZ)RcBly}q7W3a-<!}>!bF&!<NKYFTvF^*>#nCDZ~xL8coB56k#2#WBdC?RB{xK%h1RjO3W1zNMt7uN`&I|oTzIDrcQF8B$oPMaP8WEVUCo{?(oEZbKLY?UVy-h79kLj{hids32Tghy@WPdQ>q*o-8z@(j&BOQ@1IjsY2LA^>L+F2$<(1Ty&zPa{U8SKy4Z?E^;CBYHc?mWr$%`m#K6MKx&p;&S(yMJJ)-h<(xES78c@Yy8$?pVWlXa5vp5Tv;6d%aaPD489teOy|~3Sn_(B!M;US%w&tUO54MNEgrVwxE-?up#eECVCHK{ERlE_u|~pHFi2=%iy9JPNPt+x%U6<^8Jg<l5rBGy6IVbW5k0?)XehkpZPk33gSVT8W(>lo#2@YX&%gK)XeN9%UfJDE&x_|mzI;#Ft@)6EeSQosg9urK+|aK(NQm>*MZ>R!FLC$E^fNep$aT$#75;KS#U{SJ*#$81n*%X|m`&uI?#(cFzg_Ex8!2;_2mx5#>Zn`9Sf<)L-qNEQ7g$<FqcX7g#UKPaGxc%r4fi4Na1|g=BclkPm6Id*$uk{K6JnEY0oiq_1+@=#zy~lW#d7SVxw8XIBH4%<*r`4VG?HXIuInG*zc7g66^uc~iR5?jDt|1WuFJxe8-G8)+W8L4X!%%J0+9v}SoJmGP}?b4TZ>xmYUC5c9c#6IB0$C=lGTz5EQp87s;edT;;MD143!1@y+I7|JE6`G36ds-NY7t=DoU_}d?G0YK;WOD+XQfbP(^ST7ys1SSCxqK8~iP!FlHpxYo)n&G0(kj9!uI#y(oE3`EZ(#nUHfWkzTBUBJ(SK#qO=*8kLFdW8E+|GhebCcaV%dd0eCF=X4YtrrZkAojdB`04)B3Q-@hZjRusqQ-+U{DF2HrpyB|8Lo=&KD6D-o3arUjOH$kO<S)aBigShk@QD+B3Oo)%2-z{x^A9wrc|p+6rTBl9Jck2LOQ!{q-L)CfbVv-mHDlpS4Pv~Q(gW%wo2J<*PXHr0#*kRTE7h(EUK|2oa8>;HM;eb2q%q4uz@@{7@mOs_&2hwAsbW}2h7sU7IBrKdyFcJ4mx&~Vw42`$X1jK7_78@giRU)p73?+)`Bvb&l{qrT{iPrc41%-YCPP3e(wzvYlawhi^b%@;CouSl=KH8L*C$Po>t-CR6a<!=xA(AC3#HkHaI@~yx!<dqkL{07(-m{dmLXmp9ant0NEu^Ru1E8GzBDk6W+VCD$_^3;x;F$BuDwcTdh(TVY=ppcG+!Oy_s%oZT{jw?8n?0@0=j!Q(i>W2v;5yrezWe@!9EaceO<Pam4)pSZRXR%vm-fH`7@$R(PVw5RpCQ5+c>yQ+a=GFB|8TN@gvN3o_)RTKJnP6I=*1vChGIZ6vRLmQC;OcOC8FNm77sf-W;e;+rE*D;zQOZix!V%@UzT*gOO($Dhh+xqGDLZKh*^!6R`ShFt&TBxE)MBYE@9&K$=)N4M*G_C*}MHIm^l65>Wm&g-7s${?vGPRX4V22PbO{^}Fb_Qm0s|jMD&}kGmZY#RWg+<^wDZ*uc=<-s2c2m@-@p!oM0ZobS<b3ze%?u7X~s9>PW~;jxSy{=ml2!eLcAn?)Va={c)LY?%|6gR{wovMTMK1(qMl{q`97X=(`(zz|TnqgZRVsO)jDKmZmwUPy_ug8hsoTyoA0K<FdRefA7K+Thj2o+16oXmT5R205OCZ?dG(n*n`-=bAjGgrqu5`<9C~8}98*^!}>5)-yErkb4pb<ap@dO_ZBa_i=<90AQoi2KRBxxK#!)Ihm@#wW04%6x}{(SVbbKq`<?;S^uyZOE<7*5)x8bR0iV4nABl^LSZdeJ6OK41IG`nC+`3YN^%fb1vK7LJ5gjan;q{ZbmcLLa;U3|{c!I0QUy@J9MBikvPyi85}>FueVhiZ7|q5_U4%hnmTthdppe>`h=g?EAOrvw+Q#4_h0VNC8#b`q3KI#edn>%Gz(g{3aCuRMScW1HOSFO-;J`gQ&nk0L1Z)?=3(8G%G^j&peRzQ3Q1ftXQK(&O%VN3NW=Cby5D3LXZIk@fmjK4GDo}yQZGwpqe?zA-{nAmS*#TzLu0M3498Yy{hBMtjz6VmqATrGsM1<&+)C53X!!on@_b`0=G#>wjquF21MF}7V6^hH3b8T|kk=X@i$EI|#jSaAC{9Y6pUI#Z=Y+8_>h7j5*P;m*30?-yf3g<OO#-{xL1;q5m2bs~H8^}m+zPXF(TO(J!kSNZX&BElS`kygC;?4NDRy^&3k1}lDrAdNrx_9R{7?ZB?g_8lnDyJkxK9CB)9^_2LI`&sE6oo=AT8SJUr_mT)Z4U|S4a`UjPeNC9swlxQV9Wwn;#e9M31YvZscscVVr<{amGc&$_pnfY0UbW6VdVZiw4+WGVEGZYEACiu5S!eP9pPal3mkfp=M)9sXd*uD0*$Wv_BfeHOmpZas=8hNBX>jj>Ayjl!K47O@HlB=l&6EVxhGG@zuo#@vztLKN$szeU^)m$;V`8!kGhY4)i$M;YC4)4_<o?{j{r=m+}z>h=LLb(Ha2N>aLd{JiS#?-Sr`zi62jkC0*a!>AX3{?N(&6>&w}B`v=okiZZnzMIm)yt5-QOeztyx+B~K7f1S3x~1EHPWTOv7?N}>i7hg!eisehTTrU;n8LuCFw&Vy&_x>6JpzUn?VD5j#=%PfH?dZke((tA@hhXq(<UoF=ewg?{9!5>1a9|Uz)74!gU?8mC2`_p75N&#BZ1yWogbUaq9)$Vos@jUm9eYAO&3XK+X6CIr3SdDU^d7VT;0N_Myt~HuCrz>XR+eF_lihzM4goWqk?T4jStWv*&2L%zn@-fBPwM+j&_EE5o|5_fr>IIFsr*}&2s!PBpp9hW26<6Eqok`%Rmn%sRz9Z&Aw@4x4)rje{`2j#%vibP~@y+f2{(V##tVS>yl=;KySZj9K8|bNqG0N3KMeepZO&sR3yo#)MjBeyM4iYh?K=E*w&KLrcC%}(hgcB`BW13w%B$$n$g329t;z3OsxXHAOB~F-tz-~5W)I{o`Sy17}#VEmVUp9+7k^^|aF)Y>TXN)`f0dnvAmNZNHA7}JfS`XMPt0E}v8WZ``Gfs1Zf%*mqz^cw)6AfvgED(6n1S0a`7D$6tRy*80YPMn?CTUNb%(%QV$zUb1PRZB)PjrF}XBu~fq0V@09UhAHdy<mVD5kbI0@3wE(s_*gTSMYmoa$Hc#t!j-G3&v`?wkYwEWhsi=?L@dpY?R^CDKK?)@m}<cNau?g1|YYfUWyv%B+lF!l@PB$y-dP(YZE1Rb*R}GgE#yg2;+Ii9l8MNjU!;WsLlXkFW#94@Cp>C#~K0+gjEd7Cix{G|oqkFX^}?K6w1tCtJc)xNz4j)FmFnN`Y|iBGchiq}Oalwf_FU?b7WQy{DepbKy+tqtRp*+ntV){hHTen$|y-)Hl}i*NHxp)Qv%uLbLMegi|O-@SPS)TW1nZ>=GWI<sSuJW77lUzYH-o!ej)1m<A&PswPwGu#tRvxuT-@t|lo)fj$>+m6_2E^{dVYOQSRqABIVNgX|4tOB;e2J_K&GRFg5qLBrLt|7xI6lj0{n55PvyfyW+a#x;9C)INlq!IhjM{BN^B6eg%!^mY`9lH#|gk}QROQ${ZHB0w2}(11*3?`}Ud1{nk@ZXOVg*lDeh4*=k4mzo#aT+102wQ$uc^o*#*VytG8mMk+YFZ!o!@5U!vxOY)jC#HX=Ys1fJ?(VuDwE}BE1bBoq0#)*8ZptKxW?eW37xG8Z(Laued<EFa6Z=@<PS^mpsA3lR;lePDTy&Cj1w{zeR1NjIL`jvJZF5Lx2rtrmYzjRbQK_$g9EsK78~9FDjA7V)w1KC@*fQ24N<W10gyHiy+7m_H$MA$_gqDMFSx&U(x*0#zF@&Hp1hc>O0SKxfCQnk6FK+*GIb>WOoTdhQ+>C0bd)Lr$xl4ICG+cV2yCa%cjg|PC_|6HZRXMT89or(y0S<tPd!`(P$9&c$D(8tCQP}40XSXVA4Mth=!+sZi(M=svdv%!C8(9iVfNr(5v6yKIE^T;@ait=J29fJn<C0{&QmEzK#=M0bvZ_dd)|;*5*?x8~V(tbKYb?BoE;eR;FAm1W$Ms6Ud5XhQAA55PV}9vze6R2tnF`SmTSyeCDbicAVBh#`Tu)v1(xdcpnk*k(sYCm(n+%LvXRgyl12hjfSgZU;NkL1H@^lm!CGjoZ&%PSZerMfbpkq$I*II?e{n8}<FO+GKGV}w*%ro0v%vbKF5Sp;*<SKTV^*}-uh3suT1_jU6V=bP1bt2mgx18Dt-GheA7{LZr4vF%_#oRf1p?Sr;NlY7^Vc4_4zi0nTk81Bi*PXWVH14e<+2wPs4GWJsR4v{)E!nE?OcLxAklKr!jl;Ex3@p(R<pquQEpDepOZgFC&5{}l^*vsuqd8yAyA%KV7wb9t?TpwNc|S-%1~F5p)I_l<1Yz$&_eyV?Qe7ti%QzrTrufTh0z%;W+yB&I^vYo1AD!w&S{EZ4#)5BH;EOVGxl>V6H&>SHxd2dIhhfv{&tTTGE7MYe3xy^>J)?bzUdTQV3eETucu52{JWB82?Sou!!0LLyCTp<7(&JEe7bh{tkplvKGbdk~a2vb88h(Ce*(~2p`Xv)$w>;=OS=6INAr_5cis~d^7#wi`_03MDvc<!Oy!ZkNGL2*P3*#(m?&WN0{^l>Zc7$aY8#g&NY=@Ncv|%Oh2T<n>uqEV}@R!GB$&T2&;n-Q;LfM6TgU6v(L(Ha1X`MwtK#fjVM^XYd6AD6%$$pjx_KfRv@l4uAi+RWpm^k`X-Q3(eOnz25$Zes|l-xjf;Y0iudQ$go&8g8VealpwW*<pB`&+yRfOrwan12-il7j=nbZ&{3kB2WJnAwH|DXM7IC@dCCne)P$!$f+nGE35%SnnMf?v{3iOZ>#)tDUiT<vFxA*M*7sq}TEU`*4Cmp@w*7RP^#tKoDU8+cJTxZuJW#r28i0T(Yjuc&8;*iKC~9P|af<(&1iK-XTW=X6<)_uis(b2$o&<T;0IjuI2JL;-FOz!6#v?t)A9RR&i(Gg*vrQ1pjY^jd?oKt;7(&Z_vgcwt~GYcu&Qn8bTZ*TEavZtz)KgN}d$|OCW#;4hTcgtiQK%z*uaJy?X=v#lS_0dL~_yU`dz&$^0=dI$m5I3cFWv(FS_g8PRra+nGq4fMlHz*3*M!@)E$cy>cg67WVA={Q|0EnOt>K5hEX|heA-)0=rO5QH+D~T1et1_}p&Q{d^8VO@}Zm#GvD;dc6sm`tEz7dVA=kmu-CGZ=}%LbX%8m?%Y_Wp?_I#r_&PBeuopgOLQV#(wD$f8C<4NY^cj60OTHf0&@F-35eP;&&wby7aSQMIJ)VzR3R2nB4#K-Xj8U9f_LFu{4j^#ym;Um6;`YZ+@SDh#l!IX&MHm8XFxlEcl8N@_8*(OJ(FI2Xbac_WH)1Eoe4Htsbo&Q81J#wmrzCC6#{&){!BWa4MJ-|R_fk#0)v1b%xxf!ko~C>!rC-ODS+*AnV17Cez<39k{<1RF#SSG>(zvRF*4*!MHM}9K!!=V_NAbU%Rd(cFzp%g3Od-;0+ZBNYe#{@H2G63u14+&^Dy;cJ0~mW5{S&nicl2J;AB~31c*{<eK@UE7e!VH9oABOTAm5yU5quuI$(<rUfIOV+m|Mm*&lJbX^6l+bR4CuW0o`?QQj_;e8~qAJPjfq4Ek}szkZoH87=sP&MNpok`FNa72S}oq{7tG;(3)&;G0h1ZVCprKMhcnLjP&$n6fhpJ{rF6xMBV|&p6-vbsEil69}1j$$+oetbe5*4mg@YsD6RmdIaq3Aw!ByO_137De#gv)wECPN;!^FATZP~{$?=+9Yp{c*#$UetK1W)pH6*cAdU6~aIme$7mWWA;FAw=1s$h6;*n%pn#72?X%ESCn3fx~5+r@_ri+E3NMU{e5qcg&33+mZ588S^>L=D<Z<()-6wHKB7=w$4SR+?Z2w!aQrA7SD>cbiRAI!{*Nc?|)2<`OU4UJ#zP-s$nxy-|TP!mpcepo63BMfAPSP`ik+lGYwZ-<1LigQ~3m~w@y_bQ3g1-?}EoY`5a^jF!sAvV1b8Ti1;p<o{bP2%z<49dwy14IRrXt+qCl6PmcMh0b>MIeoibK-Z;Yx};g@n{{^KBVq;J!YA5zfZ)%q#4Tm=h!Z}%2?q{4C3XJ>O<A2#IPc^?R@uf@T=1?y6)}4)>N>T@3M4DiYf;1>^+CyT0LXE2{4^!U*|M7=;TB}qd#4Y38K>$OgIxIN7E920}D;!uz*Dkl{Sshq>L;$s*S3i_<4cwydy~_NSrF`X1+dXZ<R8OPnW{KZcF4sJ^D%ij)WLJ*lBPUZg7!g5=#4HWd{#L7e#dst>kGsjvxGIgWI3qU5#~NH{E00`MOOoy9LbDb``uS(!rtft$nU%^Q5TTUb(K7#ZMsU;Y2Bf8s_dD>B|pN`JJxuSzTOMkUOP?kbES=nu%eTq!WG@^zel<jPGU|-853Ux)g*Vvc3+46itbdA%jB!hoOL~)Jk2KCAtYelG<`%47L$jkPEb@?iS=>B-=^I6!GSMJ&pbd=F&FhM-K`}l@A%FzVwCh;&%<!eK@%q`WVh>0}`;L8RQWkn3cSq+P_a>RV#`)1#gR=j&7H}PI`A!P2SdiW>fT3g#e)g?VhDmzpCRturctfjcqT&(y>YcOded#HK1X-?Xzuvw#CZ==GdT3Tq^JF(MZC<A3U<Nmn^imsF06ss$@rEtC61@KPR+tz?=+o(Bxr5R<d9nNELKg`sc!?WBrn85eE2@IiDlaO9mUtF+tGo@xYNzUf3rp6(~N_@N3_v&gwH-X-IRMxA8Jv7>jxmQXnbsWVkkr-u)FgwvKXqULin<gzstOrnsBM!%A(<a>t$XCpXOX>{}jn(_=PJZg#nE@%#Xw!CrQM#$srNYnuQR6#wUut!1Xj9J=F<u3-By$MHPAI%aL5QkCN4WC>($ihy2zNLaa?f1=-tbk@byoGiph{><Zm_W5G%mYz$Chb2UW4QlTi@KTfxMc~WMkOky#%H6HQf(#C09F_eYfbU0^xtnpJ&xiD7xsCFyh9#{GaRNvV@IUuQtp<f=@Jg~XGrbDX`xk-g*GMW!1eP@Qe_^E{q*NJ!E`N&>H2mJhEi$1b%EAz6^!zo^$c{BWJ|4~&m4d7fd0nJn7)^;yo_vc_a5+3>7t!B^?6G=SUG)N%j>4_y&0y**j(<4erCpzSl@^#3Y7M}SgJK07C_3I!VaP!~tN{(HP8`MMICTKSS9d<Z=r~5@T!$r&wRc6)AS%Kop`wbO4a;z5AYdbu8Avhsd(ItKjB9*RX~|~?LVy^~gfl~?!?K<$#&0oEL2)1SnDX(3uvYwZ$c3xGy^H*eM*(C73&hi6zrTFBh-%o?twm{u$h<Br^0Rh8+Fps^VD|#nJn#f#EcW&v9yLYCr|d~;VJOIU(|BaHU&Fea4UH>0laG+%dG;U7{}5Hg)zJ3!vN*wt10cU;Bim!TNk*Oi$vuh#EF#FP`e-HorTQ3;^)+IdAd9Yt`EKGEV&Dzo^HVs6Mv&FvkUB3N2HMBoaLtb2Fw5@YH7F1u%#l@sm$MF{hve%b%VyZ<ivc{PYK~i_=+9;Rnagz#f~7K921>{xw;Ii{!2M6$LXc5>pLy1VN2ArQahk|OPUGnV<P%!M(`k%z&ehVOFd_F2Km<!UGGNH!d2(#tBq&<lb+&l5(ZKJ37B!pp{$Z-N>g`ijNk1*|8}y2L>=1B7Wj^F{)4@DcBJ!D>JJc481rag!e!VsifWO`(OV!80$EU%fc^IbE@^2(~j&T#IqQ`l}b(Xt+uom9!NtkUs1petAx;BLEay>NVwH}qQ<np5Wj$oNru?}Q0`8Nj?kzqrCm%S<EIawq#AUYX+WLFeYzyOQOw~wy+);Mn$Yrh2=SI13a>V!9}=~(Z;kTLNX9BZK<F9y6P<UXLy2MLq&<dcFS;megIY2+mx%CsoDJKbMmf{;ySEZ?PIuzyY1wOU|#vJn2c7uoT00rV#<?(_W2G0;M#poF-cogGx^Fl8Y~NCaahkf_j4w}>jb?hyy}3XN!qEaH@<o%n81xf)Oa_jMj=VmJ&iUNq%66|3reF`C5=e6985A^=`thGyQI#pV+)@9#&#W#cha*uB2HpfJuOrN8~f74<^NqxU4v7?qnJ>HpY_U!^kNXGxBFiTJ{XrB-As<(lI$3l0!EQB`PD$L24WMpsTYF>_im^&bBil(xN~K<N3^-XjXO2Mrb?Qg1J1<N`W65=s1;@dQdsF~!)%R&&0xT!L%bxll@!oATXD?~S`X7OH?G{5eUmfnIO}d&%5<z|H`3@!K;&D?|XJIo2HwpQgz5_sD9Yl-X2U@<S_N;D|yb+f^R#eK9G<3N#s%Ez6f#tYow5Dr4zL`_W}-CGcV0?Ufkbwik$=AHF-4vNxVCa#=+Hj5RBaG_vLX625kieqd;>Y(T6S+}!S1ba1rZI^u{HX30-i>F|c<?G1Mui+v~0cGpd>0AHO^<&U@~Kf)H*1o;aeJOn1q2CHLaxZ$V?7r7E3WUyP*2x^Ssx#qf-FUWCl8g)U(_dD@Mb*P-P04k)_zeNlz42RIQZrqh`aHXafpXPCofJk=xV-(@_CwYMidO48Mv0j!`^iVco&ORBr2j6w6N^RBm70uVOgtVzIFxkyF>2bE}ku`B0?%Gw>pn483wsH@R=5cA}lmpOEnTiL^5!-Hsr9_(&8<aiino!S{lb-k{vy^Bnr?EXsIvW&y^cG{3WWmG4OTJ8A$*us%VSCxq9huIQ|0Rr~A<y2aTD%|Nt=WLuf^cC1Zd+(&f`NGxp4(?m(hCZFA&&DISZNy5H@x28Z-V3_f}x|RRaP?%&)M*U!xJ6yJ1qBLF#mn7oF07folYupy@++=VH5K3Axt$QBS)=2Gmw`0CsvHh$BZEX!?LqKx++Ar(@^;(56bx6^QV|&&rNgB0g*?YDGS=cGU;9!rd|NX-UzpHY1jiy?PmNwFhh4RgB<0f(4i6zn5?;V1g1*7tYX!R#&M5SSW>3Y9H8<hu+|IMMTgILVu~aHZ<KLe{Ewxv(B#Z8fZ=N0jL@di>O#AFz352O*a<u!*!7<xjS)Xn3Rm*bp$VOBwS3024eKzB@aj{}RLZ4KxJz7r&mCAfSi)NXW|(3-X%6MtTJ9Wz>!v`OQ1|H3CrBG3DG2Ae)u!kAHoeK6Y9$$oxp?QmMqsEiq1eY2p1Rj-uG?Hvsae*D!3l3K=s_LeAQ2ex$mrHa-bdZaxWY?f?ptbcpML0MbqeKz1>PD0AK_Q$56PwUOW5@!I@mYcKgPFoo}=<uM!#eaJ_5JxG#*f?VwbT1trMszNvkd1`1psjqBJZ~%jO+-j)>|bpJCxh-S~&*AN`YcJUVr#!HxW&LsnS<Rv5u+xOts^RvqPJ%b|gO7%tYcNem}me8;Blb4%}*z-w0{PC$l3DUrp5K%wUv)7oM8RiXZ<1no}E438%&A3`%S<7Y2Mz#o!g<hJYORqVCha}E%K)^#8}h;VeNb8P%>1+KTNNoFy>{GcRBwq|~Y_JSGdr(7&m-5I$RbjcUeF5>pqS@O)BZo%N>ynQwqsJDeOAOILn_KmXe9qT*bm4!5ClDmt4cZ6~Y{$C9)i4*$jvP}{;mI?lBv5+#+Blx`hN3npSA1a>cW-QkpWA(uU+Z4UW>ou{(+T*<VmV`nw|MDEa*PZ{*e$wuDjnd2dR%DP%>4LN!aAn{bx+hmtD<rd=pyw68P@<(o#n>bgE^*>b@5}-fYW{X<jaXuTEvfTc;!JtI1=0S>BG%?Et*ijbQf)8%vSpzJitidbs4zpRg_eNPMTW&A!nQ;!^&XL`WWGCpEzBz5pi*bkI;TQ$a3j%RAgPZupkk@M&c+bu*)3}YZZ$lP0$$vdggXj5&+NwQ(c`H!5X;O7;EuwziDWfMBw1S9EYBE#!o`tKxFabn$b>t5k7zeg$-X3m>?=<Q&4vhG|MOtV@dQz&TZ&o%QW38WkE?eYF_hRi{Pw4gZG0nE0Ck5DXc&K#Zd;UC^d@HhJ~8swTi=8M-X=J;&aj0v?QPG|Ge-X1SmiNO2bkTg=x*QgOsI@od3ag`w{d_;bToc5<m~*d6p<P63>sWv-&J=|?YG}fUYJ6_H{y*SEG0#nomY^MaXt&vgk?;SO5GGNt{3+20*yXpWjm5v>tI63(%!IupwVQv-_w9#jY$X5#S5jDb63Z*F&*rh8BMCVLqBog{ibe$kvi%c(wJU)1YD#nB%?rBM<{RL8>Q$yxWXiE+#btP3-4RcOMR%8agb;4<g;m{$Ji<><3ABqQ;*ZNGoR{`5zRD4KPLik`qOJE?m_1rfv$g#F#o{$6s{K~C@RX-a10z!)yLv2S|R_M4t-#Jo^lXLEYoUs+#rf3_gO3zS(zmtFOj>erC6S2E$4R6$hmbndo?R-&jmPyv6x(q1;e&FU6pGy^}w>AV~N*-MkwMvfD=JqBUZ(=RUVM4Sj_Lq_-mSKD!>!IkpkM)hrT&)vJX|!+D7UXc^U3VLxWFSC(K1$@Gz{xi$C52<+&9ItglSXJ_LACf)o^AkU=MTckr!bGb_vK;!@Xr_NE&^ZYiH9DzhQ10)Z>8J?!sLPoE0(*=K=Au;SZ$QCvE849bFajnZeP`vOq+G;K3I=O6po1uYWf5_P%}2i4KBd{2d)`A@M4I5r*C2nvg5mFV%Oi3#Vi6d^yPu;x7$UG!*&;h`%v^DWHG)b)lQGgP(PH$Jls)omq(lJcM>A(cWe`~a(ybI2x|aHO%$DE9Z2(1$Pz5zV+r!NR)7p&LR&A&kz>X46|rY}X|!1>fk<o;_t6%KqY#|IJHR$&ku@nF}0A{w8jz5d?3;jLI7*!Jr1NURfPYdAZXi$bo{=w)i$^dZS;8@|U4QUZp9RV@||M<E;kgJ(u{COxSu!&Fu&z>_4keq2;xsD>OJ!h{ruz{AxR+!i5nARb#&-UK44!J-UOM#5Hx`Wj&F4&xJ%$cCeP;#eCLN+46v1-hA50dwe)jLWLmEt7V$rJ%k*0MBY0M_3j{Wq-F_maYVi^)9L=c2kqit2Rp6@%tijAtO(M6W!R7~CJDAxB&T=jOxwLAYOaMXR-Msym$-nk0$eK7h2HmUP?!A@m!y=q)WBhPYnn~$5&+y};}x(Fvi8vWBXgPP%<OE$!)Bwy68aW2utsVC4KT~brDpBWx~odGU0V5=C`)${rk497<*Th#gNBXV*`O+xG0QfB4YLJhFScn+x<Z!{xNPr}R2nC9qAT1-+>mBy(_Ifv0Nv6tn_$_M?~x<=Q0O-Gb8T?u*_Wa{liVgv!rr_`lG!97eBHN%YQBikDYHb6N0X#&k(<LSazL0(JayfT3Vji|nhv^>ssjIdnhsg91Sqb%lzA(koDE#l3Q+frJ>OQKIb{D#$D*VSc14=eRhpvNFp=inES)MY5rw#yzq&cbh=!7)t&fM|7Kc_Jj19EzCtrdkGpiX?M-Zfg&<-v6cBx?Dj}u0xd)C<Ny;P7zp~TX}EA&@vGU2yo#9%^>Fs{?fz2Kpi;t~+au}14de-Lzz%}7J4ye&A;V_^a9#UIRQ^YaOCmtDvkoKKLnDv<i|J<TG6$I*wcvtE1F5H$+*J0_9xH0p0!`ACct?*&5ba92SNSLL1z8b*n$rH0z#YqM0BT9TMv>!q|x!7@ik-C^YnH*6bsFaYWLwa111dJdyo{iU=$%Lwl6W*R96(MK0N?=3)vqJtj@0fCo2E@7Kkl{u7oR*VGgUFa~3v;H5;_Z0@=ZGbU>dX>~_^RJhVTp5E?z-zx!nmfi?Fv8j&fQjh_3R^TskJV$qn}}h=b_Z-$TR*I)#VE*-f_-hsNi;O27h^2k4pPhikk;?%ObYPXb8Q6$%c9TV=Fe?=fYKai1)M4cz|_b<8|1%IGauVP1Sbp371za?lyKb1a82|lxL4@9Pnr=_U=|WzIhh)YHHjH_`ADRvcy7iu*FsDLOT+Y?Kw)PsRBjIU0ARv1EwRK?D>}kYS~(%>n~J_0gQcdIGB(>G#@%ehId0-lx(J-|vEwY<HiOO%c1y?%S!8S5|8*nCVC0&r!O4^u(ZmcMB8{W7ptj0`TK&)Wq9pcAcAPSok<Z0mXFf2i(DGmqwas!=iMqs)(%yQ8Jy^G8(~~!!Uc?=tDxPkPY8vH<^2iX&3_+UhS~UsXbN#Q?Lq|H=l^{$W(Q6rM#TN-9Q?&*g`4vL{hING@MOznCel_S7bCOW-8@+Z+ouDw>ic1+3pK#o!>VlcCh?8>abVP&L%P*%Y(<5QOS6z_kYsB{D=ExF)PB4dDW7S0Zf^x!PE6SaY*6|hlQ(~=HMoe{OE@^)eJ|PxzP{tAx3a4)XIv|HSCM8+xq=I1-)tF5j=ip0E--(l34S9*<!lwS=Jm3|WS+Ew7{$$|F1U;ViW!Z*fwt%^{mi}W%#!qmJ#ow<S>!qfB+G|c2zMjMBl@`l05?r$@3Q?+<XiNb_-$L^Is%ASeL6t+d(LhK6kn!V|t{sP(yg#Sa5i*6{6x=s5$Wgat2e2r79tJ$-I_eFDFuvaL#L()HIIVI2r^CS_GEP}7MS(DDkN>LM26EACD+B`bXXM56MrempINMfg){PzanlR-tm#zZXkV_?rS%_pQ$be=gox+>c^7_OXv6R7j`Ct!$+Ft3zDjmY8*^Y>_5He*`R6jnutxcP$9R$2!`Aea)LbTq>yHF#5gPLO^A<goBWa|&~a?>vqW&JRWjfA?S$#&vuglYO3B8CoLof|?wt7A$V;N+vTm{l-sGTRvs+Z^$WF8Z@Mte&>s!je~S#zD)SCtD+cJdjQmiW=LTnrepJn-?($+RGC`%IwQ#MFB!RznQ45Y)_f>1x2Pj*NiO#Q^x!=FZfx$jidYg*yF&m8*w{vk8p?`i}%ka`Jn|9%;a05P(}<rAGh%{P`~<uuG*?{p}-KQ^n)S3ZyVvvpQzi&m452dZKRDs=JHPFRksaiPSY%BNP`>fqf+8nvH36>srn|F>@<d=KOFL?VKSup7}-G3yh<C+o2vX&Ee+YLQiT{Qm{b0eRYNaY#cAI%tfa3z8ac(2H%#yi72+`9dbr%ax;;QXi+bpYXFv{eFL{&+eRHKZBE@5yI_Q9dCbyVz&kUCDb7{yu%(2CS{U?r{;V#aNpc1j<FG9SOggJRT*P7eKUcWd&q0S@)4Z^g=dsmFe?kkB?{=bpfk^S_lE?XS8i|Cpum%(>00s|P#v<Ri+GjGiKQpShPmNGtlo*rdXyRgVJPQ5J0iHfRc*EzP{iSkBLqXGa@t9^~T;k|ObVM5y=#9?PQDq$=9`GVq`o(jYz<vwt71<?@^SXz6uG`!kQIVjauec3(lNG8Z>c(hPk&7?gb0o`hI;gvks4DO~`3P_Oo(3)7Or0IrhDV8fStZi`m!p4J}JN@OBML)H2r0P>U-0VlaosqD!{7wRN<LNi2OKLplo{a~lS`1vH0KpxI-Ol$5*4fKvqtA0(a2xuto=3-F<A%SZn+gfnLoA=gyA9rd{V4-Cj|9B}INXOV4C#P2Ui`s^l}yREWt>&1o{*!>lahR7saU`Bsy1cJ9!&$Bin@0xrT1wrljXA7LjD6w6Orl{A4s5lGZoy_O&*=c<p6HxW4wMUQa~67ptCBM$yOid=|>k7hmxf?aZV6ug^*gGWoYlAV4k#ZI{uuM!Y6MZK2Llmj9qd%N6pLjGX%a%Lk<_}W@S6GZ_-ykBh%OdBRc2b`buX)y4xksgfhQeN>6a22Ou85;yv(L4Og@*{|tHOfTB`x5TFPCy-*JXrt8FTf$e*$q!h8lxp3Uo!M>n}(@2{vM@0a$u1SC|Q#-22wH+(>ckZV3h3J1F^Wo)^mtOv01vmmXXkLd8-(xkeU2n?yEIyw&gUJWze;?LkZ?zId>mSVKv=k_7g<jTeyMT1Z=`e9TX7^;gF1<Fx9ERWDkCormA+L)VFyxeSm5771KpE~*`E)a;f8b#Z4G088=h{5&4cf5_gUrDAMwQuQ#}&(rY`nNzEWvMUm#=w)93#n5P#~KBy<<o@)$3#F$NNBJ9}48FOr%=#Pd=$sV28rPCtg-_z{lce5EYesib?X-({72)fkRi#u}I|LdA4CgjdO%05Fz{!qp=M4i)duQyV5Qdn-MFWl{8u0Z*J*VZQk8$J<L0J53IvN>j9Z~u^$I<)Q$!;KS63dDk=Pgn>oP>lHXN?73_d(0d6G;loBOhwoE?&qomLJ_|i=fD(UrD6FJ)aG9lXxbNVfV<EYZoj7e4j@n;hkYd&nt#S7{O%8Txdpr6^new!xc?+FBPn7UpWW~h`A*)k?0PBtno8#z2DSr78ahXcdK6$XEmutpTSwvFDj9BUy{HK~Bv<CzwvO6ot~;`7aIu-khQF`>V>VKW$;jN9JKJ6Nc&G1TpcX+7VIm5l|#Q?2m^H3RM{sU`GEvN(exBpNF`#dC43v<ry`Y5fM4(0+`)DzG=`KrQVr+}R>EAJ<xhPf-^01Q$qqjFKP2#?q!9R2J~eS5&)Q-_6Cft<zdc;PQk|pO`{gtXaNuJ9in^O&dd|tJ#8GJBnJu0<4t6Kvc-bYjEYJtlSVRVgd0*dbZWJvuC;;jLVMCG@(|=?6{^Yy?EKqMIw)nI`Dh?VQbs;_=Hs}UMXgom5(5M>EbB(j4SZc7|Sc}ASTdNiI5(6iFxV~)AGq}%^EB&(`HoJp*dn@L@9ss@GuN+m6gg!oY)5y``i{BH9L=?hq&$Zxk`EwEB!1hzh&kKM)BO8+e^u1$><XiQ~G|UKL4yNy{>V#ww3=2lKl((6?=zNh4e|c?%xweKd+_%;)O1CmPQ<mcW*M=xM#gSD~CW>UREiJ`yB2KOM?fJ2h&5+55QaqTAxk<4C{j>oX%gQ*@7a(d1Rrp;~6%9HlvoD*@~f8=h4^@K~=(KNXeuTUBqHvw{@&qL)6iR^&@k!2DT4JQGy1Y8rii~6#?P`5-0hb0UQXJ`!?iZY99*n_E(-Aj;2ERe*NTzsyS~}ZK%AIMWR76h|1#tchpH`$$En|$hlHL%9%S#?G%9FTluIQ({3Q57(?b>u*&LCu!4Il5~i`@u}q?UI<>mXhc+BTNcaSyRpv~L05$oX1_~2tSa4h-%LwzO3gwgKo|5EO-O};8-Ht>YHlW-d;5<;8ur*2dlEE@@Vn0&ASI>$R1oZcil%yxcFjG3(;Csh8TaBxP&tVyHw=FbM+H*2aRuuLIcRNTL1V|1bBBAX^2cIZ1?3bdgtr!aso{9yp?p;2z<lkq}fC53|3^MFICc{lr((Gmic`Z|SaqVclA0}r|fIK(#<Zu_uoJ2vHJ@zU?82#C}V^7!>S1<Fe63&msw+FE$%i4hB8}YsA1^R&%3l>WkpyA2~Sw(FG!i2+PxSXE^3je8g)^}XzLC#M2zG|fd&&GmPD^r%zFkrGgdM7{rJVjA-%r*sjfdMGh0rg0)Eq$DZA3w_t^%@7hS%prJdocr)Vyv4r@X=zJ;2WCFEj33Yl`%($MAJhRM{`v`k1HQEAKn;<;16(Z0!+~BS{5Pg^aDUo0aW1uTIOseIWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMWkM*?619gzYqH78UGL57cKf#<UOczsKwjB<Tm+GV@Z=9biXHAcs8*Alb3g%F8(8_$yFz=3siFgGDV!02N@N5?Y(0zt&}a_z)zS62{e!G+N~I+nS7P4teXnv94hKB~bk47~C}3btuA(ptsYhS$8|-J-?(8daEdZK+xuYvYg!m8ytlvLTzVCu7%E3e~O4Q>W@tc`%D8(Renic%elFR@Z3AMJ7>ov90k#(e}>tGpB(<YCsJUR0;}+DK!{su+v}`5(5JRLmxs<F*v!p%C}RQ^w+90QF${S8vmn!fMv)AFj#mV3JV}E6o3U0FgWlbl2V2Q2WD+Tn2c&ehYcT*UNeoJ#O33f3;bZo3-f@PHO}%tbu1Q~$ay#^qdAYr@<<jUjgzs^$)M0?!UN*skuW@u1`P!~5!l5?h9v?PSU`MyNF5o-%N!;|VDKn_0RrZ$R32o|PzNx8TrLTFpTqzJ3v;wAFrk6*d}KTvI9OWBjhM~CyOr;Bh?oZt8jnT?#O8&lUIUK^G%^-H9aM^38hmhG@1ZaHX}hbRUj8E9LUmvEd@FJJ`scYLu65Xdy}0y`Pt$MLf3>bTA8z`y`%1-3yi|AZrOo(v_?_+x^Ksep)-M0W{(SC?Yu7LrJ5`t8)v@!J_ODLV#9oKW&#P^9G1DEdKi&P;F`JvOJ$14EQrG6wL`TlU)xUU`5#JXR@h|T(`SH@VojG--dio(F9=am4;@ajs)?JJ1H&^m|u54fEiN1TO-~X(R*~u8rS#pxR>l)9~Ud&X!*wOLWa>?&mhxKK+peI-5-I3$!?`4d4$h@QYcqm=%ZukKPl9FCfj*XnyeIZI`=Xb8@gmketO4Jwm7PIjzuRA>px4iLIuUSB?u$w|1QKHw2_*~OFem~9X#dr{oCDYyx=(v;u%wl9ttOGQdYanLq7%xUwczIdKws)#+DdnneBC;pX#<9;|XE-(`bRG*9mLVyX$t2-j(wp#j!L`Y$lx@G2-Dav*_Lyqfx8qi_n-d{QgnFIof<x`%V)4PvA$54z-Q|6-UllMEP|I%fv*S%F6O^p$B+pYs1Be3+oI|9gcX^JO^P2q>VxvJmy8~dOIkbe=&izKxS53w7jD{PU3!PZ!BrZkcue|ko>X0N-2{yNsNGCcuUOr5=)Hu>7!NJ<2mBK?Uw#&+Suq$41lDTYjs!KXXeYsV{Q?2FQ@4HG>e0$vc*OW*PBU%!cAO{DkrQ_hxr@Y0Xq+Vj{`o^}k(g#cLKK`dqJDc^%nI?VZ=fqlh6dDXJY!>U|@t*g#I;QFqzf6RV%{iFGXgH4rj#k}G<7eXg{%gIXFSKvUX;EVG<zX*R4TzbQ7ymID5UUUu)p0kE2R06tj)z@<Bn-3QGx2<U;9Xwl5gD;AN<9Dp#A9JWk!<5}C@#*~*l3=OiHQrmc<gdf04sbz6cLxFQ}-<0O9aS*NT?bIfxB}e7FY|i6N{G?8D<gRr@NSa+s}gr5CfA?Nx3eM*$hjLKW=c1<{QL|w#Xi!bh~?&j(LjI2ItHp>>^H+5qU77gvHilxQ}H(+*#mVSO8GKv*39sEP07D`$DQ-;pN?nJ*r3~3a!YYZ;B&yf6?NsB!!Wo#;BovUXVggQOfQwuvncFOW|SR1O%e}+n=8lxunNv0;S&{1#*e)LR0f^aut(j({^E4-Kx@a=HlQ6PFO0dJye;9XsfoXmm<S6AtZr_Pl<$o66vwa%*KxY_^TUL(#^M2A=s9hj+jc-SJ$Uy8;qvmQh9&TO3&n*a584#&+Us$jdoELqg;&=rKm*1)54NrG^L0#$zYR_NJ8a{Q>Y1o5(AP~$@(ym3MGV;g!WafqF%!Qq}+uP6OD%QojS=jgTd0aVwI5O0a|T_SR;SQPMoq(PWYjXBv3?I%>MY5Z%Hrcql6?(ftaC}q*i)W_FbcYZwQJw(p5T|O-2*3U%Bj<-g*sh+9ztp_qVQ^YijgeY%*B;+{tJBa~#uM8M)Up%wkJ#&-qWqSBUKDnh&<&Pg#1OeAKBS^3cJekrHhkee|A7Pgp2^IcFrLK6GDK`P;h}QJsOrK}CfUK~mA6A_7FAK!^YV0wsc^LIMN`3<_W%k)Q$rAP|T$p@M+~0yMyb2a$t_3I-7jhyWSDK?MY=m;gawLWKkf5CRg2K>-jBphzm9i3FQ~0tXQeAUt>w5g>sypr{8DNB|KKq#^<Yf>0#ruhMSi-|on)W>HgBsFc}QoUHh5mn+=*ocoN%o!e!*p7X8iHmgKh%&FJWy9OP|HuBR!A9QE+-CE*xx2M0x+<fRKh#Y*+k=Qh8?+)A3PMoD$XPwd!Gw)BLjcX48(xvKq=rtR*91m@y8~aP%MZHLq^h}v<u5nc60b76bJdV|nTO0E>X^$%()ol;cA}ZCS$4L=q0i19sJXp*_f`dO0NJzRWcXNV5FI@fTx~}{dx0{8MG0`1s<yPwK`sj;^JDGD}_L6ZiG19Z}B}cqk%@)%p-?z79D<017H6D?6RIOviSN)3ldK`Aocq*GCVrR|TXa7Zri5D`bokTxTigH|rc6Cp`SA<!?Y*de`UbitdQ}>lsl_ol4+1N>@E+)iNH=JLmX?w28F&NYELA~AQZ3$O44BdLyxzf8{>!b~)k1shGy~pO>I&5^<=4RE({WYbwItO#xr_P<ac0oGn?Q~to(?Zr=-gb{7op8T~pGMki{l)!0T+@vHJlkk&?B$X3ySa9R;~EtalSV3Nt3#~dXPRywp9nso_fwd6C-H`Us2sBj#(J%}tf#%WyV|J@Vps@^`FjM3&u^VIHDpd*x~T4x15+*baPXyVU#bhuDY~OBs0+v}Xzp>G1{zp!{p#ydFE^B~w-Y^HUVBpOsoun6c`z6c7?IVpRE~uL^Xn#1A}zaX_R#j&d0Fl_6N7zSH}fo$`ekaCh2?t}$<^19Szr<20CE820Ym};6v#wEgf;JTp?Ve{B1uhO@qIWdqGIJVp`>61ld%tT(-|RDeSqQ>S4whPW8-*w5eo#AU#KLNDwVY>5F`QPKmZsTlgZ=(c{Cmn^Dyl@1VYM`3y>qUNGZ@XP>2|Epvb_$00aOK01yDN74Bv{J7GYSo7fdaF@v%NJNz&UxsXz{vu*U_a1|x~c$~vN{I7x(jd{h_&hdy?fryPg-l01A&li`HUYvsHlCqWjkyDy<ww^*Eg_|qTP>TfhZN8obJ34<Zp}g;Uh4&#qc}81i>BCD-3lx(o`kwF$3D-;`!>~s<7Zfo_Q?SFaFRN5L*HVj4E9RE|$K=(!rJAG%(C8|7xezpT>%Y}TSE>ds+?lOXNGf3qt*<^1g**{&vk}j<k;({`=nnk!DTW_#KQV*gawC_=AvUW?5lmw_TZo$hU{uARH6LL}qJV+5afpH8;7sVO0*&^JZ-^$1rN<>Fi6I(Uq4tO{kZAd#r<H3VBvO6zn15nb&lUd{yUnH}AK^&Die^=|-$;b>#X>}EKBJT0dlQ!(ySk6dJeUd<SH?MXP73|t-+ZWSXAObbitU~-)Qs_3(>juOC&#z1xHhMXa20#?osk-eZ>5uqCyG4u)2kY+swUZi-?BO*=U3jkjdlR+u8Kzkxx|O6vtgqJJX3<31e32M3TF*~*-(wokQIAc;ej)ti4IHwYyo((Hu{O%(L)FSL}!Qs_lHPxJ^`-Hi#e>0q(C-MY%tHpVy%4j%v4Y0%?`~Z=Ts*0XC;kr=C)s$DsFBcm!V4JZAM_BKCjzUA?WJk{eg03cwOKH(r*9bX(GF-M@ecb0hQ-f0$V-Gh2F@k=)=>D42JX?dzDniki+3-DoIR+o@Vf#y2rW@woK&3Xr;!)NRdxrqG-|*)OdiYb#5ssZ9_X^OY3BCg#njJ_XF|Ckznje0m$&;z^=r~3V@ka9tNl(r%jo)uwdA7FWwSJo5Guc;hvk;yrAj>j1dQFJzb&br^K~Xil(iQ;4nmu(nZbvT09o1_MW9D<d%`kxvBHZEW1TNj|jsEINismdPraQUeP;{cYI2)G4f-Qr6U=cqvB;eRpuDE5)XQ+azoj+iOzrBmoP%AhU1*#OZb0%4WEn04h{-Lw}5--K7fhr7Cy^_o}5ZEfG~m8+5bc|fHi^2m8jtVrfiZqQ3QY^N3_RNSMt)Yz2lQL_dgh(@`bK@M)<JD?t(AcSO=m}C6ZbY7<mznliREUG}2nwjf&+S;fJD#kJchS@D?iUvXJKt#C^oG?(@Fk+FD(>I|gL;97k;k#AFZ{Cup0KovCacAsDxO2cn^dal+!Lj}mgh+@GFZO&Wl)r1H^YeZYKvohu+BYquT%=gTKC2>eg2pOu{=p4p-j@d-HVrkU(lU{P{?vYqSiC2WI6;G={!4Vy#XdX@f(Yu~Y6P4j#3%EFTrnPpWe!VT1P9tL?2v9Wi_1<2)s?`CP*hZdf2RK*az(Z&WWE1IobsW<5Vex}cXh%tA{h(;R6*{dw^Z_uDlzP^9>YMjvo16bg#j+ba(;s*#;*lq4(WP!<hzJ8MY4Y9Y&&=^I{hFAHS6M$%DN&QPyN+hm`x%R+^O{r@B+~YmrAQ)0uBFSUKa7gacpIj(@^fbNVgu**hl?E9DdS$D__=Xp%EDiu}*xbeCq3Vl8Gru@0ZHbd}xc4vKF?>o?fS#y9F=Rn>x<mVYvm^SP*Md`4mc@&>Yv{9_rT@gDN85cMsFINua|s{>y+`rHJ5Q+tgz#ZFa)=l-N;T%rHFgbWcKA(O`ONn{B>bg$iS^D}{fXi%A+q^}^;O_IayW$qr<Ad60x%=>4<wwhydDd0sOQ#=na|`C8HD0X6$UlF@B*e+&a}b<80!E7FOy9YTl~`lQ@RuQ@;P91Zs$5vtzqL~CguBnAB^XPIgn344Hw^EmNpF`(xLoW0EiR=+m3gd*aoPxUv>ZOi3~jf+30uTGjJF<mFRV7F&f62S1?PU``5^u#jlaV>b0;-f3|`dg0Q^{{#{VsY368OquR~#+hc)!T`}Hdo1OK4#z=vR@WHDjOJT{cw`Xjjf_JV$+bu`mJ%(!ccTA$azc)BT&0b@=S1K53$)6EhtQL!fOqSj9WA0#fRHOOu&D#1xpO+;BuGD#C*(BWU8MVM*y@^dhh^yYKkw#qLog;cWD_@7vjB1g8b<qHe<?;V2qdN^z5mJHL*@b88y8JN2cLDlSTcWMh+5Q>`W|&r{TmU2tEHu^sfZNIQ%fis|2}Bb2zifv9KIVH;DR`3M_h7BW8b}V@w$8(mq%8cze;F5&!97KKjAcav=36wEc$y-7`0($@p(}u!VgoS}`G88?9=~bdB$Gk4dDr<4tzXt7&NJyuXCBF(_ynHJMJu*hw2`y`_>gUe(I>FO>o3?;0CYfr?8CG5+91E{91=%AJ4Q-pxnDoX&EAlRC++b0I-~|W$&#n2jE%{iOxby@jS3R%7e3@Apw8PQ&?-;uKB~N71^^{nv6&}=H&ubtg82m37K5hPL+Q<JaTTp#SAU2<iBFcCq0+Nl1O>4>G;cJ+DBJse(I~DDa3Aa;(_rjTqxF+ruQn|_+&mShjq@L>{F`G0;$#I;Vs}=FXk>YYIeCTEE_C3@#5CP*x@IPfesBhh{P)yJ&>ewA6WjTUuW~AB8dBhHlDqkok1~f!hWXj7==9%{9G?;$$(3!g;w-<EYHePtagQ#_e2sL!O#h=V--YxBJ6~uor8seHrbhYI^fKBr$x#uHT+FWYd{`J$#x4k>hi9wv@qA~JG9xW8xnz*Ekj#PtN(l`Q2N*DBD97w&1GFo6Y_DU=SWh0j#xjpLNYGH+$j;CTlgb&AO$mK{LY_cqeYZMeZ%`?nV<d+f5S4p!Rmb}QbX(fA$hM+pGeqQ+P@rv0jjh_8?Otv!?-6@^BIxni{~SL*B7Q$AhaA)%HU`5H1id%(XUDvaSF*KIDP*j+O%bIN)Y=O&z(r9J$st9vYSdX!h7U%({)7gIxx9I`iO9b-TRMOgL;LVrvO2-f8p1@IpPAm_AZd&W_a<$F=)*Rs3H}s|JoB$Q#q1K$FWEPchM?M)-2MeyNocDjm!{q?!+?Q=7XesZg)(njHC!OWWr<}qVH_Hwfd7pJaxHQ`3A<5Js*y+2-O~KL8`Lb7UW-CpI_AVbrgo&_3l#+U&L10(rZ0eoy}3Zbt|tt@$z)YhCb!XRBX<5(Ta7~J^BQ1viIJ?|u%fPxHK!hFk}#LJ!K*D66k>XgS1_DII)B$dM-5Y0_?>KVVqrYO&G6djyKd}|^N9n*0pBFd8U4eBDWeu|tnyLOeh87f_v`R9)GIigsdrgaqKTSn&2J_a4>)b1FdR8I)`2FSSzy?U!X<hepAHHgc$HA+D<G$l=QI?}vSihUab4uXF<dU;R*RF_PyLK!W+^U9_wQd5<E-ed2d(7NLMbZc0$gy9?s1m}t<UXR>}zp%xP}CEuUCD#hbt)RyNytIeNvIIDJ_YGa+(8gH0?Fv(Vxf#c}J$_xJ<w{Q}zyY_WBDS#^{~`U$Uso)DrKw8hs442k;pnUY<bGlWuy%BdG(Y3~rcD1uzVsSgBX%`i?=(s&7abG&fS?Opz2|`hAJTxrn5y?(FP<cnC;ia<s_f9~=Pit25vUrMQCX@|FbzG%8yiDnevoE<aC)(ZoU#Y5tl11>um(m_X9n>k>gplhAo9iCWa|E^FA9?p(1{20}V7E(fn3)nNfR67$S`B)EaF%DtbYxyS@m4UPq_AdD5s``4e`(~RPsL75bmnmQT^7lDFDm8Z>lB}nvjb^$>cdI4|SSrwuGMN8!&(rQh;i!B9e+of{6Ys12wC7`l{o!y$s{oULBN0y?kJJzE4I3XUpy^p=_?90amdLYFMh3c4H8@aardcHB^`f)&5A(4xv1ArU_WrSkCcrvw;{zQ@(vRdYIz4BhgVqu@SY~8}IO4yTMZ0*PSe36g>{!ju0FaCg%7%;HIcksGLI1ZB%&PoF3v>)#Z;s(as?<Cdw(bE#(NzfaVIpXN;>0y>roB`?<ruT3GMx0AKd_-yvqaQEM8b|FGCKRqq(nN~ZE{Cp>%r>9D3ZPHtvWwAdadkx+UzAfjr=RiVocA50EA7}E6}Vt_aUV7Oy(opnY1k}F+E%KgZ0Xl+<(WU#XY>6GgTpgX1;W&1*ArlejSbI%sebUl=dR^?g~WxC^sA_>BJM|<4O&LXkAYEGKfp8y#)HybCt5stuBWo4M}x9+@ZUF<pyQ^q1(Zvq{Qt`hkRvY%#i*||(1khGC9Ijc6%oF~WSZ3g4cYOI?XRZS@q1uQ9wjubk_Vi6Up6aNP!?|`Cxog{R8mauf$;pBOd>+EF9QrHizVxh#r)#nA9=tp1<_jhv<N6VguzGYe!r2z3A$Z_+?$q?l}mkZ^@OE&h)MYv5Xd6~SA)WH{Ae_(mQ|G*8?aslJ;VnTu+=^qvyqcblXwo3Yn=ql7)XFI3k1b**ITB+5Dz~HE9R)>p4UDmW9ti+Gq#dN?<ePRF+RLoCy<EfXkHSf358K1_%Zuqv-p6l2J$0>Qdw%ZnR}wC_5di%W!vkIQ_@irnDyB^@kF{AF0)CcBBj>#FIX<ZZU6s5_pEms2e_LRzw=)cCS^{}0sjqcTG0L$;8!-<cGO*H%GJ#l3{_+d2gtkTNqMV@kE_GV_ZGn;w#5l~OHZHq9wH~dt}En-fN8Tq@L~$+AK6&%IVYXupQwy&QOS6svukH%ox^xulIzTh2k5H3Jk|BQRn#XFqizQK7q`xcY%D_9+C6Bm=-LyP{+P2E12YQ!ArItq#xBkcOS}>?^N@iOnn|-YersCvh9x-$47`U2k-n4ZbY$IezwgXR%Hc}~HD!F|;GSLVrcOtd7<?t*OTE%@lJH6Qfm_&Hi^PwlXdD{&<D3Ni<iF84z=Jun5^=+1Lr+EG(80{YZRha}G1X@>-0M86At$(z!w4d%Y4}?c2-G&BVJ*yxW?TIv9hNo}7Gw44+%1DDfzpP-F(wN49D@hV7w6NPxN^lt{P%&6rbNEVrHq+%=3F~>!$@y~?3U08%!Uv!A@wEk@G8wIbRITSdX?=RgNupP#SEoWja942s9ha_;j1l;ojsT&p9h2u7_raKI%~6HMwmKDQf|I-n4+J7?|=hB)ydwgiaBedykSLzExw`-t17~J1g7>1CJ697Qv(Vi(8zbiZ0<ip2aa2A$?owA1!pr0M;^^qLuQtxh*9AvRdG71B)Rg<&p;QSJtTyqX#J8BK3ul0HaD|mz^vi)uyT<&VD%oOE+;ehM@VCO*EGDyPckXY2%C}G%qd3!R$OX57783LI4O8>LOeEkp<1IRZq2DSxi+*U{~ZN&ARSHcFYndXYUT#1ZMep%%+bGcz6<_<EJp3lSVnwKlM`DsBP2^h@H2R0={INa!c&0Nk$_N9G!FE(ak)H7n0SPmZrEr}X|z|_+VRbuKv-&QqX3fG`IdWjZ&WL=hvtnjhn4EFk_|NKmreH-N=7hHs_AiP=jhSs&~JG1{^Zlm+G9XU<E}ZENkQVBGu#SyH~g#n@zwp}Hj>NiTAjc&4pWSJlJkwxo;91V3BCZZA-Spx`JI6<+-Acy7mZ*UP;4VO4WPy7xVaseVY)>r&dp|d-3Z(DKHdwxvGM;#41`nSVPz7@G9eJI$p({T;;+3aCjOv0|EKPD=fv(A(<mgb;8<M65#QZ~*X#~D=TL!qDH42!zE>Y1GQ1$VLzEZc<2)Bl#wV@HlDI4KBVZ@DfG&N+8o=l9>^Y6Rd1-!;v!#CC3=@%i!~gOMo=nZd=d0pobrQw}<Kxr~H86XO>O{j5saY{W#fiTxAR5aFE|it1N_U8jbnzZc75C7%MDVfFxd2;=7md3H!y2Wuns0n(oRE28Tywe&GC0Uth!NJWi%}1UmXEu&h~Bjg<QA1Vn<7mf8@0#_UMinAXze4zDb)KV)*-;w3ltfT!#)vX)<Jf4$iIcC<O%$Qt~@aJNgbdc{arPxy1*&^d67UI<D4f{{H)DUH;9(IoA`6F6LqkAu6askfFO*oI<Gybn-&47#WUpg;@;8;ara*$H)U632Vrp0$+<lx4xi*aKu%Y^iDUpM1y^fy8xZiomM>9<@CcUO2W;tT8jz+dtng9<`-%1<xTneiw!;mF^1>wVScZInBoIxiFE*p8#37JK?s*}+%mn#Y%aW%e15*5z-Q8G}goDpW8tdy?{(K3-T6F?u8Q^10HHIQK>DZmBv3#3;dYb`de;rmIM{hlJ3lG8lEi21VAfva$G~{JD0qF5;!5QAbOWp|V(Nj_r3O$J%)gZYjZ9*iv^S5x*{BKC+rcv4J<!s1Vh%I>3llh<NAPLKrgzpjJd+ft~E>Ox@gFENn+rR@L516fl>p;y<=7g*-*i!^7ZLby?1EU8bY{zf4k&zGY4aWk!fpgM7zEHGk{Oz3ku<;=Kj`T&`<EX8RzL~O7`|1LOyoQ+dR)<207<399m?h(q&xQ!KU^0Tk6duqf2ZO>bZ72Zrc@ga+%q0D~V=lOl2Em32^-e7WuLVC+nQ|vx?eERFnasE>s73a@w-afTQde;z)r;m(p@zJWjWRL^S#!lNwvRgn==0!a`c_ql>?gVsR!T$PwSv5^wttiP-<Dqi%zAzhwFs)e(Rq`N-EI&)MQs!4?qU+jkI3Y^{x`{ELW4Mj4cm4YRrfJ_kjf8pnQq1?3TARC7)~5O2UT#2L3&c5Vwblj1cN*q;)i-mJC&0=g#buD$q#U$eGi}D!mU!1=BGjZM!e4=&~mWn;=WZ7+2FFLedA%FX;dCbCM069qhMX@wxosT0*B7G?dtNEG%zGy1jCx;1h1&Mnt*#HCm%0?$&K2^cw679<5%;*sUc5`u>n04V-3XVj8WrsEV^~&14frzv8$|I@tO1p^IJf88{=j#z}k~G!6wFr4PlNTp%HBskiaJvYV0I`*%EP5yy|DEsjv}qv6A}_sKtRI9NS7reCg`2VTvm&bB%O7x83x$!0-3{tw98I#XsK0@c0K;!Hv|nr+yEL*uxlBB1xz!*^Td|oQ8#XVeiAU*<yDsXj|PU);Bg&$bmvN8Y=q(m><!Az!hp{qngacT1%)AC{6!dxMs;x94B7qyQS{7CGkWWr;XL)Vt%5%=k(Ne0!Ap+TIR!TPV-0@C#|GqzMruCE7i$_gafQm^x66gD46#mf`$unMvTE|9s`?fEjoQ-3Nji;0_204RpsP0HWo8iD0Dx<mPASSWi&c50J{e~NPWRr^vx-6<sFR(!Bs=bFRqtao$g8=6zCYKeDIjH*n~jnrmD&+G%6>+3ldK~jaLDS>c*L3mk6`GbxJ1poSwsZ<==^ooFoeiN(mLyg7ZUZ;weU5$nS20ct*V6*)8<oP2_G6_(TGNH$A3|9`1=bDj?iKj<gEVSC{%?AH?km#1iU&!0B*aH%Wo=z>nxVDiAXz-i%LDq75iLwrjr{jqEK{eCa>JQ6RG#rbeVDRFvP8p^d7m&<I>;6tzx%sVcMjyPLp^2@q(tSm#FCQM?a499#97JC2$>ilmLu;rN+@D1)82(3Oa~qP3(x;T!K56s^fbAG%xu2(3j(mAQ5?h1nzA>!^6j(3(K^8k>yscm@%YRc}Pc&EhDw^5V+Js<}Dir!zvB9|P!)&9wgt>%uZH;bdjG8|jd(uYe%UTfx8A+O^7HCIoa<fI`y>sIn@RBytJ4u(HS9Abkucx*<(`NT29x5?--m$wKs*27Lem@DK1De*odcOIMrS`vHi$g2G&;vSco(0A+e$dNtkae9oIq^R&zW$_HqJpsEP#SvlN&sLstF+}sOI3tzz$($9Yd)4{3|M7x|P;1*&fczb;1N6~3}o`|_E`oIdtCFewb%;^9STj*CS3|c4ZM}bZVe2^GLtWCSUecS#D0@Zb_%F0pbZ+^n)DYtIfHTpmWG*N>LYoR;LhaHp7htCAI_cwr>UI^rSDi%!c_tqlJOR^IX7<A7)VuRCT21pjzD5{nkmW+)f<xLiDk4u*4_u9v(AHB`V8^?w%C=^aT98J~DV%k2m2H}VzBJN8Ol~0l8MS)#`^d_5qCXd>6%&<gD#}27hTNrE8FdZEOc{BoKih{z)<C(~E5g72tMe~H<tSymGq={|DhfP~%<udjEEBQ+^2$IJcO~Jf$+1G3H(z&o&`q{1DBvRS24p$ZyR-IcXs#*S<j1X7&ZUAn;eSry}nYBK>7a`4{x?a@+)Gw!I1POtdB%phZwim4!xmjSi^IX3MnaFt_1(!r_bBV%@m9kJxF#v6Y+Q%8$RORj4as7zqEGEg-qj7!&eA8(gKv%Gp$t>h3gtcyMr+=HH%jnKS^obQQ&Wth+9yta#U^i8#eiRJ+t`W`}UY8?6z=ekKs!3Ct#(3ec5m3@5po`X~=80ptV%ypyANyD_ZAPy+N-|!j_~;`#^AYQ;xYfQFA;5(@4Vjd9M2B6`!exXmRwYYUFd|m;iAdI27*!d%s&0tuC$)wA_YcMR!b>`VK-@oohm>e9<^Whf+}7IAL~XXJ3y4A;=YLM0ll=p!R54z{CotSQ8-IDGCD}EUYG+_Nrtx5}2ezDgox%112f#R62B<)cqJxmYnS%KYQD-lQbaRRf@<1vqqy80i4Hrj^qh330RZqKT1MiKh=w85Qgov=h;_^_lc`L5e%&5k!Q>Zp%(^Vrxqh5kHNhhV9R(t7(>5_MoB@Y0c^#%D&J#YBfVu+<WSE;KC+N_@#SrW;lXTf~@fPesMp!Y35U>Q=<k);4!2>1s<qplC?6Y<G;&J`epC(A>=&L88^ksP#92qarc`nAmD$IK;~X<)?;d{1zaSGc9c7<Dz%>T3TH3v*I|k68pg<l|BSidTDQ#4ewV4hJ&Uo$Pkmw%#A&wPib2VyfIJCEVf*i!d;CG-BxgTRv2I$vz1*d!#;wQ3<a4Zt#<HjvQDL>F+C7zLKPkaV*vj>)ix-C}dDRvhFR=FyO?&SikpRPk(BlEq(g#t(}pVjW|Xn!gZX^07`ub(H^m;Fv#GDN-zb}l;*{au*R_Dgi<MV8dF`)K)<SwLy16`$ifd;8CR<f-szCe;+97lHsq?IB_By0>{@ekC64T`yJTd~C`PrByzj>Jcp9tstqBhG!f-|njdtW^Dxd<XTl@Q;;ms^QQD$*Vo!|ih{VQPkD)&H}G^(9(65G@;r29qbkrpHM4ddI5dX+3za#bkEH*WO3P&dqb+a#SfLZ*|NE7S?_mkU=IRd_;ixvcU$f@gwSbyE2a?ffh&G^bRJIK0tQc)OctJ6T1zfdeBmaOeiBDuxVRf)WNKcPbSHuaCB}eAyU!=PhK84^9k>J{(RtO8L#^6Az<u!=I6>=ShJkawcZQy`nT$Lt=P`vyZD|?GVV3rXi7)1X)bxXoqw)k}3nU2Y|Hbr3WlwB+PfTSz3?iWS74mz(75jQ@K%s_0y>6Zk48;9$nQgmT9V1ql_-1#TxF~TffSkV=|N?i4oaWIw!w)NTaukZb*j4hl1U&B+m{A%IGatk3cR>aUFK@-ckyZVNM+XUuPnQoL;phoUZacAx+J}mk4P2&?mi-)-ky%BTD}GMOs~tQiui#(A)_S;n+_eJJV)3-VtR`JYhVVda7oejs-nuaK3RRCt^WvKnFf#m+|1M$X7EjDJbwECW1u7Leg{A3a9TW?g;MJF<trK9d0Fp<KX{pzX{na`-wcRvLu)a2*e1!!a}_eZ{*fU@t49AZoNK_u)qYk=?do7KLbffciW8LE=x2b(zfpwB$m9x$h<{9FMbV28b};X=Dt~E?V4RI@%<vFv`eIj`@<3W{iSKL>^=<gD-C1k$ci&Oz!h^O4BjUPPYHxRpKB9m<%6`HvZCDXc};>EpfYhZY=P{pQVmBMh*woBO?aHAetk@A0~$zM2|S)(n7k$%<v&(`%!kcSG7EWLE+V@~2i{tvUO<MZf9}>K&Ec9#1}sS>#GNd1fwtXn)mX_Sn2%tH%u{<onw(xT4s@>H)Q8B+Tm7@p4zpD!SgC%w*;@UjV4kKqH1it*JQh_SzI9@KV9}mo(ox1#Dm*_wsvFj;#dVs7?d8SB&oE_vuXhZl947(JG?Y=?@%Vz{-#2g~U_XDe$iR{ZfE4~zP)ju25)?7JzS2`RZjRIQ<`OLzV>Gt=&a%BA2xH1h`junUU`A*n_8R%m@`U@ER70qNC>DFCiEMUoPYB{!*Sxhv*%QZl>jaC1O?-7{9gB~WnM$>`c!$ok8{=B3NP&D__^N~5mj@P20&mXu1BaMp<z&7xVQ~zkjLkzFq+<|w=QU5_^pvnI5n*6$RYoXRsrN^Yg;pe4HlmIlqwy(7k1NALm=|`Slu%!VQHPhzK`OKZf}G2!iV{-h3%C$;TIv=*?kAw`4dyV-)tk0dsHfCv>iCdRrQLUHhkpDgkw~R^xr^=J)+u!pZ3X4U7^DyZiMC@6Q^hS(dFW_A82Z?-4*TYL$o`Y$neGP9W2Kfw-okorVwg4_!`3N*Y~PU7szGOQdtRYzoKcax+ILnt+7z`N?ho+gMLXYi)Mb5GK;9ft;3?v+>oNfd>3<V2^2B<Qx45-t8ZljVmH_Js4eYS9kJ?Fj9bE0p$r~%m+%9g|o)?1cexfj`Mu@5&&UiI^ng&{zwv>_bO^n8sPJvKf4kkDcs`VtK;V^WB^+A%rLC~@2#8)JmQd=`YHtS#^zUJ3TH;N|%)AA(8Beh)yu!OjJGM!^~_x(U>s8T*fL737{hE9eChfBR(+_N|zM_k8pko11a1}0*<M}YC(%2DwkJViJi@Ud^2^FtH@a7(@bnwSFG*ejpEiGixS$~hF+>5mMt7)UajfzPA4@QCgSKF;44&RqM7N4aG+G&<_u2-mrksv0c{J?PA9A|kvh;!<~@eX`Q!4Ks$mbvUgr^;f#!=*@c+y_&q%i!&))efZ>BpW&O91Ytb}>C#k=&fmi+ROY0{+YB`TT!pBLa%itC>#xm1m{6|+rgyJ@LFd>E*1(St;hLF8uwi3g-oL9X0tBWv!qDT$&HeOH{pbb<m#s-$*F1SBcz^SKvk!}P1$or#+V0P5of&Ipu(Y>v%=0?gN|<Ja;>TFW_%I7AU8Y<=vaV2?x@Gxk7c^N{dv<0V8OZR7^UHVP5=%dpU*iZ4B#}v-pzd|cuVbsh5AYfrNxFwBKTbotf989ws83UE>$F=Awu~+fUBjR>v!!nnvWYplN4(H}Fc04o{9kcV`M=UFCl=2(%+_ZCk4^_8;2Xd1iZIjEajnoGIoRFp{aA70npQk5LE^P?wh3+~Tgve|9vDh7qb#PGduvhi$BP`u*!S7GRYx8*tm&k(dLggWU*Ye)=mc&OLkjqYO;M<2y1A%;j`ZF-28KAK5P=G!k6rJRtid%O49gO|93YVt1fXu)0|)!;2cTym5U0;G?P|SfrbUlWBA#8m?355qNL-omX`6qzZL&<zZCgZIm4L}ss9tTinUOCv3sBRs!wZ)etN`C~H%y2#@kcJ}LBjyuHzY?CQ8c=u3{8uX59ytVGgLcBi-Rj9w9lbOk9HCg-DnJaYW8=kTq-<<<cJSJ5Z)cSfKV=>P?L*#?%7(wWL~nmfqg5N)R`muNe;l|+qf<joWvwB9wcb_%c9d^n9}uZ?icuZt%eXIPTCmDq(2~GKDPr4VtK46ZKGRRg{C*9pED&3Ue1`$sqF3P9|R8r`KealPsyujZ7K&%9A9IUZs##&h|h-)fCh@fK%99XK0Y1qvYSWv_%`?{Z1{dVtv}m3C}?-~u-p}y-RNH2F!CuL^nBqCPYa~v%Qj2RAGy`RlI%jZ2u0vAE)#QT`jkqM4Qp$)uhnR^`x3N<W?Q4;RXV|_j|b<CPQw!|!x||^qGZzYNsYkP&;b-nCIyI+bmx`HL#REi6oOP<#WAKY&7|G*G_<B>0-{B&3BI&SBS%ftVBK3KZt38k{34tf!8#HVq(;1=&`df&da)u^nRtwkP@Zb-AZ(qrIkcaYmbxo8qI|oeX4TaFh{e$DJpoO={SL4NWj-ef@Wg&nOc+*7+d(5`k{E?6rP4IrZlHw%${)21{JXyqVxxe|WV|lyjcotOsN=t-w7htno`oLl>IDDIms<dJSX%)JVeg?NWcGA!umg+w5Uv4Sk6IV?DM%a3yA5wN<(n2#)xMlDar&-VTua$&CAXiZqRLp_nU*mofskhhS6V;15rZa+guRd`m=+KqCLge6nADO5+G~kh|1{*&RE%$ZT8+RYk0hV}Y^N06)9X_B920)N(Ud`n1lZ!dGvy5{5PMNEOxu>%ji*Csq~=~)V_Xu`uK%|EW-i)-VMx=E-w5WV&224r1S{4}qn(>{Z!%1{EK3^_m8|U=u94iK!rcu2^DYKaA8P>635y?2Z7!BL_2coMe@vwg#ph!ADa4#E{8zYJL>XXi4+`|7V-Tc@F)2ODj&mc*yYpZ^?bzWOwsm&+(e+$|P8{9*39ocS+Qt_u78Xo55sHBFRh)P%8og|}x(>}tv$^(^1{2i$6M>(p1ZajSF?eU!N3!_MAY}nHNM(HOhU8D%4K5W_dL+jg*&C$s|46n0*D$19M9daB)C@Lh3nB&t^F~l;s9prg<aVJ$wo?P4L~>1F>jreIVgLh{0hc!PB)ITs!&EQ_EE=AfMw(1f*ixr7ihPWK&-f&Z4Et@VTqFl~=eyPdMSHIZI+;ysEMH`XU;HM!;(a>h^tQqmSDwFS*F|Ia;LajhLfCAV$THfaM#lUHKGPNamSeyt*#o!8l#FQ6cLt)v!=*uwP_Y33$CnGa7|=Sw51;=_BsbRkLJ10-2MRgKP^Es2d-&S<xkA)yeorAvQ_-z&OcIpb-u*$_sLvqf^fVeNm#zNDk+ElcxX-42xTB)Y7kF9U<u^7bqf*DF$5cZ(BM*UqWVqn4!=QaM=yTiOJ3ciJZkiohw#e~KbmTc1e|S<fi|9e_<4afiqJY)QNGYuthB{|X$UV(*O31ckgJ76ZSXV|-WeY$$y;R<WMW3s*RlD5M@CF39o|F`2?7zMA*1upbmqVXhqsK7+j7Io@B+sET1waKRPNfKzRfh+-_UU)3I2Mzne=S$2^mD?TAN;YbDkp%PO#0j73kqL5poL=<+Jy;QZ}QabghDhw-j0Te@{REsw}P6BKqi-*nT;rQ2@S<BXEv9TBebl{k${R2yvQ|FQHvupC?M9hJN7V;T~S!?zKD;SRGw!(SfDJVJqko0$pm4b<3J$dzjMF50)(bWI*I(dh2q}JSDA)>R;)o5c`DEtI*@CWPI{ugfOG>CqIifpQm<6Fg8qj#Y}HK*sEewX8r^hpF;H=A9bz}(>U(?PeA=a~XGGX&)f{Mwwdf_+5BeMIKtf^+))9EEJkmzYKMvMbT%R;o{*68Ljz^oC58p6Uy`=n1_^Map<@k=lSF$)??;K*W`H7XFH{wTn_>ck&Sa({O^zHr>9%KSbK`z(ToM9qT1k@uP6QXRbkJF0_>ac90wxCAte5;7>I%7or3;fm1*7PK8Gv|q*DJ=}~ZnHrAe8v%y?7t(bN7S<CV}^))@<lhYKwl_`SATuZ+VUlr^cYU>)?y2hUgDgU?K2MvBZ*o?#y=?Si{_jmZdFqhJF@soib^16<fx!=#c|=+9uJr?77F=T_zlaZ<_OZ1^b*Bi)<Gd5a-~e_=9Ir`<sF7qIjfU><7^W5GI)x#g#HIA;@VmIyBN?aFfEWn)iaIIATl)edV|L*6Rd1hkR_y20`ZR@hYclGreHsOGia_J%egDpY60DM4FfYr(-TROA()0i4YgI>wp;^II93Qcj3Y}pBPdOr&g4OzCA^H3JMLjti4uB5zfQK5xhqRhTKdN<i&5y#V?BerWg44ztOsovB<zxrRZb8Lpz;K8+5U7y0ricylfc6oqf0x>XErZ`Trq1;kT2k;VUFj9xa-Xq<=hbkbvMxlIzPBL@hFRN6lGq<(qKD7e7=Tl<wrQvLx@3%T%>_5pR85fX7ZE>ebQO)PmNLJ)MW1MR2a9G=3t$=L8)Nw>Vv<&(Mzfr*tqDxH@zHZ6?)+$Z`PdFtRb{t4b_MtmmRebnClk;Xp12*e2EC4kBUq?I3<*x$QY^z*%7sPUeiB<E7)%NsgxxtHFulVid5dC52BIa>jU$M)$QQ0A&e#+t#l#HV@dS0tqD;;##9n(nW=)B8p!E_kLK7&<dbte`KX~yZjG|i5fzRHm6ELlQM}Ibk3}uBZq$_79!853RK8NkC;<v}Q)a`B1S4V8?H<G!FhxXuf&WEXQm<(i|4XPb3eGXbjImn=V^<`wG4bp;+ht}A_q<HW-({HInB)iwhKRDS>xEU7BoPyt-;pyT@$!$X>b0A&cJ_K40Vq7GuFv;nHg9^SHFw8J?0}c}YXg5%W&@EHBbF5k$s|<rzRX@%fd^C5f`U#}*~QeJ-(t`M&4cw)f#${s<emgNi1f!jjyHfi1!;Hjr_Ie^w?*JGX;9;yD6N0*%x5n@3u~o7iB;eD$-@S_k!nqOSkC_qqbje@p^fuJvc-DOLMTu-JP{Af3!1|&th&-E((-NAIjoc~78UJXGcjDF+R$d<=i8r+rQ~%o%mC~VN;bABVPXQ%rWI)+oB(ex0f1Xua~D$ORGaJ<Ip^rfbo<|*KWT_;Bvas6%B49%!|t*Xrk;9z0FgA0j5bPhUFg?NQ8mL;SD2o{IX4qaI%(CIAvarM9ZYq?sz?T{+7XJ@m2~SSX<ASjQ%~&5X$09N%xX?evI1@Bg&W80yNoK#9PG;{9Z*6;F#v1D6@{KTD(8ApBi>|V{mvrGFTGeR^kj07IK;a~8X&ugLS1~j9`pvU&mb~GzQu-Nai!kUFhHp^T%kU6HZ)l!KVqsO2i;@lwEjK#0tG*u8O54w#Kii}66)7<&w#9>tOEvuo{20|IvafGsXrd}*f&aQ<A-brW6R6Gz|Zm0D5_%N8jx{$y|mk*mvGRRFxsEs-&|+|<RuY2sPg??I{5QD|7$t<<&Pqvm0j7j`9C8IBqqx3c~!k(KuH7QV5BvhBeMGF2jKVLCT=!jn-2t}RC6slReAw0T79VC@upyM{=-2RI4_-lM|<cX`=^H24qaoFZam&!IHOr2XPGb0Y_J8GQ}*iE?+#_)qyZDZcoU0QItw?A-#|(KPd8kcaB$Ae!UANZ$5-H1p@CjslTvwpXCS&73w5cEKjb2YbqEu4)Saf7m)(L6^&IrI{I1`A!xCZz+DtDzOu`XQVutMVG#nDT!N&>}K_UckOADA$c|#CTQ;QmfUC*7hrFdL5!%SP^2evQl6i0+A$pvYxru)eOz*oulB!Vn-fVCQ`sy6ENqqU)i#265bmwk?MMUP%rR%l46_@Cqbvs+|ybc8-Oc1({K71b(tOvMRkCmTM&T3qKYHxLNBWmm%)%d0k56ss(8z`&|eey{EHDj;R0G<I~mQe!klp;|T2`4dP>z0XZFU|vFYypYvD*)p*`=x@<YUOgl2;mGKj<~S&0vkR~r(Unb^!$hujkGcO{0`_|L>Fr<xsz(hk2X@WT4Y24Pl;k7`Lml|dz#<Wp`VYq~$DqU$G*O8j%KX#~8Z@)VAex@urAmm9yMEXM4M5D>Liy?msqiT9HRKeHznUchS4_U8*Xv|~XAXyt#~#s^z-rU|9wz$7*wq@9&5Z?>`lcMf%Xm+yRKCUN#xYJZ3D`>Z_)zDaykxcovH%<z4rTj5#q3(}!2ot<(x(u0Z&2k=BI{h@x#2!g^FLB#%ydAS)cqq1?*BEq$yhaxYkux#fwQ!l>UxY9GujD;bjvT^pK&B(>tu&eCl6^d(tdks<pqs!_KY7Y$1r3F{@ULP5GSYItLsumLA>t<G_l9nOYTu8;TnO>`a9{rxE`k3TM+kFK0x;aPzd~HM-XB`iWB-Me{Z1Cg8d2wr{^Jt8$+jLq>F{eGjAhVIkUh#wL%jY%CWhNyeAl4tk)vJY>k$siQx6wj$5O8WDF47yz|0UoYj3*c9U&CPKL@26Vt$b<11hhK=M5UM+C^Rt#TD5zBxi3B(emcT-D9Rg<ysN621x{2ZZ6|FU>&Z)lb>_`rgcRfEHCqy<sOZ$^>iFfxHAC@~*<$H><IINwtVI=0ZHl=zxLKa28mKh^tHSVj@JXLB|ZS8SJ4C9Rh`<aVC*Vhb!Rqr$HTldOcq+jGE&~u1^jERikB+O8oYX{#R;U6=Fufh8L7p5g7gYZ}NVNKT^>8A`yvz{wr&+0LTCecZI<??Z}LP*Z+%JoWkBPi+O)utBZD<!3BN!Tug}a>OMYcmYZ@mAc~O|5E_N4E-EVwg(sS+o$g<QOfO(b;A4-L=s%9w;`21l_@~YdZWEra*pkkA^&ltM8^X>s%$+s3`7QGH8V8O{5Od#XWC{Y#tTa~jbqS>xaE$CJ>H!RhdtV;yQX)yr+_wte386A_EYz~dnnn)6tKPHYhX#WFtR<JKALl#MmdkMkxoGb6Y~0qCUJJ;tBfhK4R+{9(f_>CQV-3s2yzmY@#vViliH_27KCPG7K~<Np)5;0Jhd!b^nCHcO9R&j(Yy01!&(rb^=MYM#$P4T{C2NB@#Uy1D0`v}jz`7BH{%$q}^}NoxY~JYJe=Qp+ptptlf=kdaCk3h>ru+Bx3#e!Zvta~{?F7R!1W3vbtdOzl<j=x2kep8sV{!!T8QTO^ubnI$$q#je+K9baMnjHBR#Pzi*r$h?L$4~IXJ2IA{IO7zfoVZ-b8s0SM~gMz0U3p17a-_eYKF-%DBFh5Wgbkbo-M!(9R;jrVeux=lm9~n0j!gd>DB646op%~XC(BJK(0pyV*wX4t^$;o1j@X<N;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caUIe8CZUp@D`R{X_-Vy|qz0I%?Oz9U@KXtZ!uiw79*47}?=72<0{o$lRUeDL-Thz)wnEbyL*8t(eXR8ogxX<5G$nHuXb2DvL&0N=(_`$U8zWIOq^`?w_)|&9C|K?M-jqO@~X2+9lnpAcx(<Rh&KFCfpmLGGPy1ALsMQY+k4nUJhkzi}ugKkxI6sG?dbh^&{X=-(^LHH~39LkzlBPe#-%%1uw{XXfnYQop~-19qztoy8E$grPNJESOg1rEsr>N3HWP$2aDUQT5cR2%J=2NVhAwbO0q-!O4w^6g@0BEu7=-_^(K+O^efzS`+LpGFKJdab+_!h$fFaHXP}44qTg->~01h7ytfCuEgi-*$EmbNS~o`ng=^Byh4637%~4>o=FK=|4|n!2=o#8Z;I}ps}C;jRh4E!@Gf<Hv6{b|Lf${m7)n=wihMk$e&k+hX<T0GPo@F+FV)IT-PeEly9g!2!8^-q1&I8UAy+ymHp2k6Y;9J9{Z)za;n^7)h3xp9Lv|t{@>fxr>_qw9e1jCVhI)6`VH>B6>>{NP$kl<%GAE!EcvajFXz6C8u)%i#HzFxe$<*fY5V=LSm7V3A%<bV;7`x+@V<{+b+yeG+%I(N_VIgbtqwkj;(&kx3OF1ID4+lV4=hX|IDq1C7~lW|l?NP<G~jSZDB2>L+q4^jL&a_WQ}0SAPyhmsidzb7fWCCqyT-kYB6%*EH~)LR=KRy$MHmcxE7|9E-+sG^W3+pnLgmiAeGmS`dE)3P^KQ*Zy}pXyS&Klc5h!=+V*Qowo8~X;+W<aOp3ha&eRg)g<p^wn?h^-Hb+Gq)EOD4f{8zIjx;Wl9>;!W&si1>%&`C0-uTp5SWJc7hGNSYksBAqbYNZ+fsCXAad&744vZ<!7v6o?Uz-+Ag{0<VPJjyrpm*lE){y%-kOL_b{d*V1dIh{Uac6IMLNo#5lQktT_4LBfZkT?)nNSF%Wt@cZu7qejM=M597tGBNozugBV%KW)ykb9hq|4h&2ck8<|XU#iV_$^s~{}OH6n8KGcP)2=I9JcXtb6#gCq0z|q`<~uE_iQ|BLY(j>T6xDn2Z=;R6t6W)D3!`DYo)ZLDf|qdp#-M>d!L}7bqw1lD1`653d?<Oc)b4UPM)&-81G{_Q@S+Vj@|C6Lg?4Ntz+sWm5E{&C50T#%3P?5Y)V%cZt`+Yam3f6;FSCVy12+pf-X_0sUH+UD}K&B{Z_XOxh?Nv_ayGn96?uv%rAv9`DeIFpFfN$)_acU+pozg<J($oUWy@1Qr=YUBW3Hz%UBr{5h$abB0b($Y*4_J{9o*AFdu7=GVb~l$Fy~F`pDN<w>@`9J&0JRzyFgrVF%rtlNE5)H$jJgp&nI@dt2{AR%U(>E?wT8lKa(hRS1XG^*M##`nA=ytZn!4zhYL`^yZj7AF}19z?FP6C*0Hx8HJ)IF&I)ONkAe%mw=TjCr?xXix4eC8xIQsIf<6I%G8xz+G?|FtQQN!KR}X=WkO01vfuazAEY+)X=@P!i&hEOqY+~xq~jE3zo#5NboVqzy6+x0gC3Xoco|+YfenwMtP@@c&0KEVlm!S43mA%go+m+<3-1&0fWm}CqVQmYj1S^#nlzeK5m`WL6G;}5rFkYw5_2Mv5N<F9q=Z;T@+JlXf;Z!NE@EpJOE>ExH>r}AlpAD4Mn#B-ONC}#AW#JHc^E2Kcsyu^5#UJ_VjKW!hDhBHmIwlcN+}~FBSS9{ptP`12n&i39;pLS>;)np(MB2?4`OnQWS3UDa9kwRrA$QE2o?tnc7cG1sdYj?8yJv@Os!2Qq*TV|i98VqZ;X%#<W*u_eBa%zdl(*`6&I)=O6@5m#z?$qufKr=qlB*bMvMg|2phI36W*ACunJ)cf(`y^WW@->)3L<3nJ$-1j+7}rP>c%lG?Fwnia`mGG3ApN3d!&gQ(hd=;>nd*VK5M7=~yZ#)qzq<5Jhu&a4<YX7M2L4qY;QhTLo=`<fKBE$mwKybn?MiTqGvmH&%!h7zTt3)WF681~5`XU$1mqU*5J0`4qM{ne4CbSN7SLo5HW1rjIhqn_z2iTT;>I&%UWIgv-uOo%4H4vfR!6I_2h%T`y}4t4bW0-*dmU$~3d9xP1$oCg>dATghQEdHNu`U&rrXYGxa?S@#U8@&h8y?!#y8Tba|<r&;2PTne}6$y)0s|4JQ@-ZM4Kw^F|3mXfmuHHA}C382XTfIT3igajEQ8~-Ga^4@tjB`#8guJ1mC!_hC1xTLb$ErAt(?UR4@{ZiNR$6cXbh4NkrW##z!U(&43Cl+|_n?!2nz|F<i-G}*7Kh<TXlL<SDLT9#*1nDl_$aByAlE~e)C?HR_Mkv17dN67NGy%e&#OX6sM{)ev^`EzW?rraT>gu*tx1F!kSKX$2fOG%<?Dxvs-RkVF{x4tR&Q6%tydz2Zf%`flzTFE^SM5{<zu5pJBE^Zo5iVPW2XQb=l9!u~w*DrLGNJTqGs{33jVco%aU$J5G?~N>uOXSOzlX#h^G&DD+CS#)&E5TNtHzK$jy%5XF>MqJ@`Ft@b&u{gO~eU?M<(J{=E*vKU1hhvy1J6$(A~LPKe&=+?|==JRZm!1^W#B8@g8i1)3%>X)Pb9=^y{ywuH_gv;A*n4i&D0cx3?2)1fn)F7N-+&Iu_O&SsjWL7faGa9MzeiCPWhybZHyu-ztyd_#LmL{!F>lr`rv!`xfrEc7@-2FW{@(s=3<Mx#BQ@jCz@sG)R2X@FcKFD$>1%txJNk&+YYN`zY!bax%s1O5D2p0tC7G-mVV!=_YK}yG_&Cf!96z*KX5Ww_jHHR&pFGsEy{nk(tb3ZXt~(DHN@$$IvM^d#8)y5@&x3*<p8Y%T@5@t4@(7H7iaqj+&+wnd!(R2MX*617V9MlIPGBnUwLWg3HhKCX}>(JK%8ckYK?ZZ*Tr4UDmMgIWSwu32L$P@bogI=bnSP0SW)LZr<d6$JFI!Le-THrdAH#igrKMwvtM#M7OitzLExRUT1ITU=%wTDOp_!RCVsuVV7ZBn7y0i-Hf5r=OSWdOF^HjSFSVv=ZBB2LfCDi`mDMf5WEnZl$F`CR6u3wyPthq-c`7AZID`-xBYduXRt4&1jz2p-<flby_dkWwi7L20!afaq`=VSJ6bRVU##%NH~<Bd1SAg6wx8($2`KO?8^m?W`qa6T^Rt(N3FqI1&pmwF--UMrL-k={Awsl=hMuScJ1nF)34c58rc}JrAZhCi`>EsB{@OQvR04A7VxeGQF3Yz2>BGhta`SzU>AP#}NeayC0d%3Vu&)ZA`-S|k=|Us`0=rz)D?ESOa{k+Nea)=7o!p=<ewgog{LNh*2(+c&zHNX48Y+$h6rgYbmEEg4xbC@w-{XDy%iE#zR;M&fn)5P!mhIM|NcX*WEUB~CDh~ZLo%Tv^_h$wv=+LE<V8%WFyYsJ0oZI=!l-Xu)teL4j_g;@!xm1J*4Z{2gsd4KABgW)_vnSk7&=Y3ATy}?U&fotoulK5az1h53GxvwypbHL1cD}rTRC3r@<Xhw-;l6_?7YUuQ<?@_*iIABbOMs$p5AFv;=b+yfRw#}V**9kX)g_ac{Yvep#;g(2&Du@0q298%X*WtY7fakt>ZYkK#94Pc(q=E0bnky*bK^{{%XtSf_mTHhX&N#w=$=E(<l1y4P7XrNSC1?Yx4mCnMBD0ZdQQ_-yTJiMZeM<el5OB`evzDEMwyIieiP{6pa~ax!pEzj@{1~<ev)b~7fbY-D%cb@Zk2jB`BjS=b?HArpE$_OIMdpkK6H4mskdI0X|E&9HdUrjvsEdUADM}hC_i1-L_x9;Qrv_mDoL-YNd2N{_uS)lU+!M_IN7yjZRQ|T->erMfGS=J|NKqfd3OVB*pEV`q7KggCX&`5p)@?_@LhW!K1<qVzvd_`tU9pJfC3Y54)xa_wzB6!cln@GZC-7c`^=BmV}I|RlRua4*i(ySpr@woJ<9MxRAj~RySnd({;J$Jw;pH7M2L1d7)@Hu=9R%j&l3m`ATMi|+(Bpm&6MF*eoS|F^P`Ie+a_d9j7T{#QbNB(VYADI#&u*-$S4uBf}sInBL;>g<G~?gJdgABMu80u&B37^;KF~fc|yZll)7843bqpkDfzS2eyNO%{`4CNg4skA+r&t^6zxiQ(z87G+Ivn@Hg?!&)m!1vx2hNcvDS8(X;U{raEMYrlpu4F#`h=rv8Hd3QBv<;KPfRY1@TgbZt;<77D^?SMKCmyDk7&Cij>7qk5%G<5-uSjQNdXEx!;_f4+8^ZVWPbdPTV$Vi<Eu4zD}~d`4WFpC|hx+%YU+vmGo38#0XN7lnESCMMVV^*_Fv);sz0MRnt||`)cwd+9maYxQNi_u_Z)>1?Q$hv_}e-4J`S+-nKm!MQAdrp43MevhnoQH#q?f5~T%2PT%V{ZXQ{GWs!}@2niMGc0tiI^$+6eR!YgUDN71k{T|WEj>K1>ONHl25Xz{ZF6%=<1s(r1^X>>-Rhg`%%VVsb@xRVx2TA@QX*phyf@E-6=`q))(2|G|1`+$Qf~CTK6cG`hXSy0m48;dQEMDMhRqr6|>_N>6qDkppY2t(Ag+wGr$5HVl=#e6<iHAij)a=SEQDbYwG2xg{hY6Z&P>kLZEEcsIu|Q3u+9pzA!XbezI;ju~hyvlVPm%FhCK*KAKyqCYBt&uZMN*`>Dphgg(M4-dAsDGyB;`k%U0AwY6coh_)w#Tt>(Yt1U|cdK1*vC+kx@j%N{rZvNDR-2NTVQuMQkjYn@x;(Hk-|6Wk-S|@hnOdE}V`;g~}+XF3mVHJTzPPv`k~Qj^d;Ut%T9A7&{TvgN-L;N)HwWik^akqD7?vWztw0pUq~oc{VavcOwu7!~>o^yLiMgu?@+HY^qo!EDwdJBr-CXrFViUHI^93-$5i+YW8?luOIn1C0mC(BFxgBF0hndM~ziN8*fN@21Q~8mKTR={%2i}HOFa((`klCWLoPOXR}4L)>`w(9;Bn8kpYP`4MAm4FOF*KR<xm!5S%Jqmgcg#tarIgY#zrdd<LQDSR^sU;xY&6WFivG;dm%2I2;ezx-}#rk}{QGQ{}o)eA2QYfG*WhCIot(r&&7&A*Ih8bhf_ivmqXy1)lgs4Jx?B;84S)Coh4pK^^otc7V&$p>egUSV2xeaoRF7NZ;P*a3nB|kzNHgkQN?C1_lB~IC~AbK!qNPNSJ^tn`;e179ue`#7+-jmBo}PWm71Tt0^|1crl`?UbK8WJto)-dM%G>w87))P>7KC=&bnQ;czxc3P<(Qe^f-7DiXtwPPWyk<2aGTTqQ_|DnJxAh$hlPbl}O1%vh<S_F8p<CTQFnZ-mc`*vW{llN^{qeAe!_5za+kWb1Sy4x~8wNDd7Mi(qi5hDJtUVhlhd!x8`l!vjV^P6(ChnsdrfV^eoXl%C^-<H;!Yg!&US6ErRDgMpxt0Xb6A#-P<AY(>PSB61>PWyFX^f;3D62nOzSI-O)r#22-kXfH}RkzS&9dA75*(@Cq6a@MZm#2_Q$)Zk0*W$DvLMa1A~o1mB}ILr)13eL#L;0ei{<fz(e6CjXEnU>~J5k1KG50y(nFbx<e#Kce!Fc}GAQv^kcqlfHKvqO(d@zIDAQR9Npn6R*DY2nad1)wl6Ac#$kB`psmayBSzWLiX!>7)Hd5D&|gX=0|k7UZ#rBXJb8B8J6^Q3DAFSXi>GW$6Tfk&cvH``(?vfSNDjp+QDCOM@sv14k!u#4OahXiJ8N7%dYTreQ6{*j(#Eg{#Trb*Z^QvO`sBm=27E7#SWgX+cBc5y5P7lazcgo0Tb9E*HzH@(7|gIh@DcQ~VTqSEi(qAe<m(x_KTLVujq~V^QP*1cD+8Nh>Nxa|sNkNHYim9jhCbPUkf?;i6Gxp2kTJ)V38Sf@K3?7RU>v(cp5qbdWHdCo^uRf?egr7(1QR$8u6RnA9}VAhAN{O=tuIX$6})L5mm!2xzaATwoGG)7mq^BGhFiVbH~uV{7>s-Q6+Bf?#+^3ji2GLdF9I3kk)C0U||$F_Gy4c<-VwE;bv>Mk7~KvbU(T)+tU@1OO-kvoHW091;%X;dnG0PxLtPKD6OT6b#S=#6T$?R8bit8EO<kV1xh$AP@im081-nsr>jGwI9>dn$oFNhvAZ-X{BVdWxQ!A7I$Mi%@V0PqB)l~xJQp#kFWiLHEETdxl4z(Hc1i32||TFuT!cJYy1Qh>5OB`q}UIbi0W<_9MF8!XtE6;Bvrt4xS!q<^~>E;_{4gZjir}UAyO@M7tk0dy#YKI1cUvlzFuMb+sPWiS-AnumWo1sIUQbLC!n=2G$@YgwNa_LC^2A?nNSfH(fld?K@jH=UM|vzyVQtyz&}O*dzQ%BLPem)mqIo9M>ySf0+gRo;*1CZASX=;32RmQGlWbZq_+bkLu~RkQO><E%T5?KdhtOZJ*d8}Fu&g0WUv7mwec!Cl?o0Mn*dpE%i5lvz_A=pWlJ5c(7l<#sQ-r;1KvX>On$^hx47`36BztZIhY*<?f-A$Lk!K}vI(9;N>q2I{jfsoyFI0T$2;F7Ax!5P>36scOY3wi1>dv#J~G^>=@tJc0_XH=A}e08P}AhmnPE%yCGx!*z`x3#BXqse^b?W4{*Vl^v$o7r&Mjsm0A)WOj<7Vn(>WIjITEwP@a!GM>|(|qW`U-y%AaqgWpX=sDiURj&bvWcyy9YdeK0?Q68TMNSpBcenmK_aP0ZICzQvMfx%pX#P3-gs+2STJ?f_>xveJE`L9fE4>!FxZnPFHb{_YsN2x1&da3nosKJ^q8Rjd;i1u!}sqJd8Ty~e8Ka;rCrgo_0&0giC(hBlX56*RQJ-YL_)H#}2}#>p5*Dz7Uvk2ByhdB8!LQU$f1C4zIEvP}!%wSaF;cV2y(DYxcH7<lFNianCd0bkRCVr{-u9Oev;&&l40T$itx=i=qvs|>Ft+twu=rMO=R0b-P4NWC~{h6922)G-BkLw?G)`6HD8tB)91q+kf!UAPX53gp=EvCRf%4adQahSJdkPrP~k9qEAnF*pwv4T!A3h6Ckfs<v&etzsQDVWkV!My~AgEm#huw8wHu$W;oCf@tHD=1kzvERV;c4>*A?L^xEk=;r3~xgx!Vt)@FmY4#K;nFscegQ*7>uk0hO{zt%BRiOg1V189HHDx~o(dI49yvnL1?v+FXOR}k45w(f&EG7GaRGRfBl3a6HgO3^iJL*+6Bch+6z0jcZ#Y9%q7|T;F*CY1|^Q!zJ@OAvm*~{;5$i8KMW!HEl;ZPcyRNuX=yZyO=ESHBg;LA%ZII{8~+F=DxcC?xbN5_<T+(WOeSfY`d{&0j&Yz@8QeOWGx@pt0EH1C&5rEjJ?B4bult7w}k{DOzz%PKt{fS4|6NwHy|(uU2g{qg`n?}KJkb%dscb_yBS_tbBWQ`DPnJ#PYnQp{42)D$mlx>m0oOT0{Fm;{@K0sQTb103~O;$E-b(1QJI)I<y0)V?5w--dT$CNp5`KG`N&a(cMUECA~^pzSef<#5QcdoHNjW;E>k!H@F`Hnlz;Y1wu$nx8;FWkdc8s~c4)B~do2mM&uxp1O5uR43*h(@-eYLn9^#!hL~~Hgs!054*9*w5L=9%x?%Vj|*(19W=>DMyGUp`Su4%0)+o9;Ngg{N;`Z&JL1?Er58WrL5+ZP0$<d!o`vpWiErV$a4S3;?CWhOA9Ppt^yO0efk&!Nq3mTEh(uDg1gR4xJ??-VwRiT$CgnLDd5bg>nG>yTh@{iF;r?f4|68Vo`7#kOVXcN>BwTF@vX#AqqKZu1NnQpZw$JW;vy&q%78|W+HTB6INlcoEH`Ih7UWw;s&!t>^z^*S>*(-XHM$_wgr#Xt}B0o%O`z7$2H~!$58x{&LPvmCSPK@-r=3=4;C;8YiFijAmzEy}5O@+`pk>ReY%l-1QASACu&ApoMOg2`u_Zf*=(eJ?n=tvW-NX6BB+M{>KX!J6CyWEMH;QrUBHi)RD>W;?W_u)6<PE8Z>mvS^BBv&>YPItoA@F{^T^sr7!f(~9&=549M%LPelQGomj#gC&T5xj|q<+-wuSkv_2<Q<jOc#Q)^95)6Xy>N<6AhRACk-8Q|S^W!pKkzF$1G^rb6!?U+v4u<j$=i@FtY+tl8l>|tAl)$WupbD;bi)CRJ2>JM*zR*I%tZHKhj=uaQJrb1x{V@TV}o?j(4s*c>#XYGV4IVa?&i*FjmK``89fneW>qr}H*OO}<~f`fr6*q1Sez={7g_VD>VaUJPA}pm>kiRC<9Q6AYX@aa{;lUL5W1Kk-mBwQ4Z)#t+=VA|7*MAnP#=QhtMHF$Q+5D$@@w=#1JXffLA3^?84>M;vA{UhvI?SUgo00kC+r@ho|j#FvT4mMU(g7EMj4{xV)j(~qW<Qz3^Ko;f8LAFqWsx9WHF=Zw#P{BtdxLz2LS}-3kGiO;qqYjx&w%M+Mg&4+&K+E4H}(L!n#r+CD}{YnU>BEiE#(Fwkfiq%gyO$chy$QL8p{dOBjp=(fOlKh|pV9-O3#!&=H`ZQj{dt5kQEH<et2*CV^nUYj7S<X8XRj1O_eY=L_*@0lsKum?4$%l8cHco|t82A6`gq`$o?B>wTN<gUf9UZJilTld%G^mH`XIqQ*Ze&U`3IDi=UCzZ=#;#=ONBZOWR4+-U%ZR551vg~YvPi*v+4FSb|Ga3@2s)kpdtR+d4Ys~MH;r8t9nG6N?ooy+PKJluKzN%IN$@dvKJ_)wxUWBIi8nkZgvEdg4u<};ESPpJ}@j+_c4G5SOPX2LI*c(0c-hH0Xy@!u#|l$6%qFYsSIW@j3<CdI^{oAwg2*2C@8_IINOhIAoq<+7|~bHH?(xNS@iaQKgA-_10=44p8Dl-}F7Gr5#p_Q%>g0P^_8;VcvDtL2j9vjf4zWt3IeO(n6b0O?MO-!{KfPY`i*OvV`!_-2Uvp+1S8m2S`tH!P9<g?*gf?&Uu%X*3F!AgzHC=vsEFs*8|RHWpeKTJ5(qS-uP`w^IowSezf`pSX($X?KEetc(bPQfPIZ&e)YDzZWY!o8oXXv7~~866h=#vcIw8NE+Ct&#~fwJ3;MojZ`wjPNaHiNndZge!JyYm+#t;7Z_f*drq+Lz+q|Ll;ut-pH5~E3%tOitMyV?J!I)QC@@H7(NQ-nYW|BP5Z$}MQ8)@We|lA^1gW<Q=p1iiK*hsWN_R3;GM8|^3;Dfl!U-JjBuM?Pmf6z0U|1zCf$e)!%KR3$#PnbV75Dl{)~o7twT8nSwVQm|7n;AlJPBKEuC1JRqxG3#+m0|FI@ts3DB^oe(@7g?h1$qiM*GFe^`j5X&YdsdiL`cJ*wMQ4L&Me#qf0Sq1_<wXp&qHjoTWbr!_$P!ZdTjhcfqu31${MUEB-N9{(@EmlFif`m|dyJ(t&qfbu!ok1w$-rl_c7*prkd!1_g-^5y)HE-h@(NV;JvIM`^tKs$-A;Ms~B+6=+dCtnZcCxHhB+3$!ngw#7Cniy0Q0x|0*v+>=DSGDrLa-1PXtFyx3<4F@S??j(GiB#^M^j(gy5`XAu+6ot+!-yw@-tIhM!GzpJVf*HD>$6YQMirAaE@>D^G$T7XE!(f$#g<c42uE&Vhi5j&%v`QrDBWu7F!;{Bu4^lRT$IPnuLd^6b+SbAnea$Y!g2#`3@2VmX?u(}{iqD42PHRSi(R~OMR6E|M2ptz#bwYDjiM+(u)t0H!3|U<QqOyrIND#N1d2{Q*6YIUzutvL=Gv#|3g9^0tE~4}v>btiU75nv~6|Nl)D_O1A^fD#pKZdbHCuC@iFtod&LRfuFJ|sFLbmF~W{gO@@(P5=JAzFc4wRI>uTesT2kom+Ox*Fe?mupA|5HxP&J>O-|c8khJ$@Ay4?ZGPemLj_fMr0MGSVWr_<6QcO(Q+`gE{k>t_lqDtuoal6M?Y|2gZl#y33be{m{%tQdVa1zN{Qj|enN|~h7BEjVp^^dIdedfj|D~cZNC3@5U_=8^RstvrZ~}cF!(-36wMisNI0J_zgjPR4f<uv;<>Dag>iqMEhHeLOCp^_*z!k&y{H(}$V5M{1qYjlZDX*~L^PM;fw_-kmGv5`(1RruJKW9dCKv^{2zB1r{`aq#9Q~B<46D#;3Q1~sAeg-fDTbPZtT#k{jV7h3`)M(Dx%8bMns1>y|3bqDP5BHYK`DMqjbaGJ3u#wsL5QsCIsg0z&2DfCJOG|UAP8i?gBXNd(}Bie5K77NSY73uzYA~x9ziZ2+F1m#nu`^_0(uj2Fk1M(ABa}viUQG9_*)zulNbL(r-><=^kvYa|3moWtvK6jktIb0tSa$HcY3o{MJV&fPnypDkP<8#U!|;}V7A(0>zb3TmNPTuGy#A#&~%HB)z*`&z!#A59_R6;ay97tLB>UeyhR?Yxl$y({&>KsT>s;O{?4YyaZ5!@F&(+4Xsa$?>Eh|KSe{p9<OCWdr_qT210BDfJ#6N}#A^hT<j~@Bpfo{}wqK3V)N6=bscZ)_R}D>9(h2e3Oy<=}Z+0NeX7~dG2pc)t+w+_m)ST*yx)xCuC}J9oSmU%kfE<NT=t84K;#0Y%EI<uUi}O4Az`y$8OD5#)U#tbPSPL)|MM30&lKpU>R>s^f^hx^WytuGzu!+1yyPvUnb>yeOU`QhDe6dC>8+mQ-@C}8=N()koxh5ge_l8R3AWgvM2kAhVR>MUQ_l4TaNi~l6Xp-a5nv<ay!ad!Er7x3Dd0SvbF8&oY&uP1<fS_f%CyOHEnKyF1nx#UKe>Ycvcp2;<&6RvN+$KWl>lV}m(zs?_eS1s#>JomTD%VF2ZLVSlmiAQfvO?XIdn&sz2By8w6;vDosAs`<p3@5d<SCW1#~^-kO=w@cQUPvbxeu*;<mDWmJulWR;LiO;=SI{I_3}R?IbsvW5ABO`-KF4sUjK;~zoXk{XLMCW^Lf-v^FkYV0?~cMH-L<KLg-ibuO&>1RB1vGP`dNzu3UaTjOmBM4EenXE6&+B;Ojz7`VT+kv(Q2^fex|+MiA5on3n%WB$s)K!<PgNC9@4kx2sqU2)U64%}+W+)c^oyaBVLJK;HZRtQh({LWqFpO+||NN0r{wz=<+MW&wbfT7cDIP<b1aWT}vIZE`gy{g2TfmdboOpIF&4Z=uPE&c1(bD<}r1Wi$Pi(Z4<cHM02l>F;?MameEB9;E(Gle27^5XtvwJ&IqNU7}QgXGwAwNAAQr73hHrUB0Tp(~%N`d}njyOl%iuf5sqCW)a-!e`J$jp=t*ri?s)-$$b;|IsaPIZqcnnD<K$9X|@c6no(OkIQMDag~N*t?UC6V&xx8h6e{P}7go@JS<~h{`J`%th@v*k75&-}BFkz1asG>P*Gi3UKJ+%P0hQEG^psXHW(f(v1EJ^&Ko=>BXzX+5;++y*xHIB6>x&-jq}!KEtE3w~dEpaUJoC<YahY={{Ec9JYo>xeiy~7U+%63g*Q2xY5Cbn{44UeAiFx~>wlQ>{szQhUGV`RQ4o)+`G1kBJbuR8HGK{;HasycjU>e@%LEj!dNwu!y-HnS}x&WUL88vt7;0Y_T90Y+xWY)W|cAkxhE`So6fr`E$?(|P3e9%A)wz<<q4E`mM0nW!7`4>q4KV#k4g2joSU%Qy+*hS&mDObMr!#2ce&LXoawMetUa$i;fq3sO*!*mTAuL<{*&BMkYFm;7NVqi`7hD~{puB3T8g-GkAjlqo8qhZ3GCL!fQn5|QG1X)A3@};e+VUmqYJ*YZ88Fgn0SHb_2zmOJrqGklBP?bN4Y2H`}kaqx$zRT=XhlsK;nuMArv_j+Y>zP=4Y7K2InKu&J9ehQc+44;;QmFx3!1U=bQ{9V_egzVU-CtcnP<Qv8R}YqG(vg+??K1e=&gu;D`a+VfBy^I$N`%%#62`I0g0u+OHuyH!fDp{yVfcmXA(Lf+;Uz4!cAYjGsZJh;q-qG55pvPYMW0Exp^uO#wl7G+;;oN!L_IZ{{M(wTnUQlimZR>ac5#K*oaU6LdJ0mA_aYbi4_or)U2Yw@LXV!^VN(yQdHleSfCjL}95UIMK*?deJ15c<`=6+lw4Utc%)A?z11_tku>vZ~KHW{*7d*i_Bv3sQGc}1QDM|)hX>^mgD?Q+=5)USQP`jMb@3?{}rFC?Al$YmNtHdu-8H4N<JGz$7@z%xUTK*}wPHtHZsZ02nN%5s!I2IrZfgIg#fIIKZ78hoJRk@cdI^Xg}Jd^~S(w#gMT`(}(kiNU1r%2mvWS01@h4KN_W`!77-WLNoC_~eps{8POc`qeb4(S89x2X+ebs^y{iBJv+Go#w=T31|$hTucz*|xymE!WBEPrMq0m!I3vy+@NDAYhTm3~dh}*M*ATx76SXQFwIW4#1Nfoy(KegBKY6enQE)nxMoUWlU`ZhyL-BxP)j}z{A`DyDFqMb+Y<Atlo*9IbBJfbUUksCz{Uz<BX~YZv=5DIn%<FVPb4qqQUqd$kh34w3r<t4k9+u59Tuo2C*nRuh*llD8ka;0_EYC8q%MsC{77FWx#w9AOjK*wp8fgBjvy>z=TASmibK?gD`F}Iw~A&7D&{)({0x>YjF0^DTxwfc4lFuVxc6I<{W9XXieq5*<u&40H9u)G;R?-W-hNlBFeU7Ax9c5O2aH_%)j)<Q|a9#UC2I?sZXTE__B~6V7p=p&x_+|(^)@-nM5r1bnXBYq=0_P#P$~J4f_|S+aixoNi|-$fIsHD;gacJaEOrPndsnZvJSS74#b`7*c;O^xTMDd;Rtb2?OA#x?#W+mjJXp{u+RgFkL*DLNO^bhlzcv|qbs*xyfSME`=-!F7K5{}Mpj=NSzJCxX#6^QMpI(ZH1JEPumoRd<{Gf23+`d)#vDd>)GV;Ln(`jsAqee1q#9CL_fm%@$73;E4g1ExXgpx;^Du1!LI{1SP$7Gq{EUX;tQc~>e_xEcY_JI3x$-KDgqxx27}{|yB<!Pig0qKhdXA#GkWJW@pc%U>dmZyb%y8#@p4&dmt+vxyRowX4q21+Few8YoiFQ8a@o#z}{Jdw8z6fz7m)u+rEFhjh4LWfvQDUv%UM{yUxgj{EZ9lQ}%#FQ63mGVSBuJh!`ilK_EqSK5Pb6GIN=x{_#<0~G0i@NrEnZQpi2`nxWb%|17v~PIV0KN+l4_KJL)+AtLJym(8l9-~jSHtxp^hm;1=ymX@=-Db7?W4hK-_~WsHK7h!b>~4HLVyJ2--Olf_}L26SLyH0+%kgc9^C0+TKFX^>Q8F+P7k||1c;1#0l-%pT2p4F!258f-Q^l>()`MKf~5S#ry`}a@fPp=+toGA^P89c;i<i;zpAR<wsnG9qGc%@53jx&V!y_e-WZmV=Ra5B{CbVK$w+aBtZh39s-9*UYd+sdB^~gAAV8}ti^e&DXK*&@r0pRKBU|yplx6n59B`+g5n*J1i*T$U}5$svmsyt6(1>W;8^?f961mS=k|!)!pN9GM9jG{<7=&opMAzcb;L81!Y}kEfMX|Q%uHfT6-3EbZ=Z)mt<8ro<N$a7+&AJHt-NayXGo+mbLr6v8f57JK=(fNj7?Lrp1z<%Ujt{Tbnab$KiW;X7;5H(<X{e;R1?>qrL$icrjF?Yp~0?r8tPv!EhO{Xql+EQbiDk)?713*)F%gy=t<Hj3{#rl@L-Fo%{eS2{}F~wVv4|_ng&&9sK~<XU!6X%XPvVU&~4qGJAsSaoGYpEH7&u~)`@Bq4O5sC8eIMYaIm;jkrN0##h*s0E_o9fP>yY?mQSzcG-uAk966TPq8R0S^I3bFmGellJbM_Ey5!RBh_z7uAs4NU+Vb1bu%?pC2@X9*{y2ns*wLf)Z)0ySG`C&UJS8!f&emYY2T?xOqk$+8ms3w-$EpJ95EG2gxPranKPBn)=<Mzv@YDI4I=qcdNnOY{2Vg9F`<IgC+)axT;N{&TUIsPM^p^sfF@kx>($cuv-FUC7VqT6otjQIDuuFE%IBpIxJ|E#O@IbDIc|X+<AUwf@RbQ{b0j|PPvW~@$CagSHg1tqPg3fLz36R#v+!4_?p3b!VR2E5P5qC9I576i=z$XQxz5KZ*6!W;bYPT9T{6se8=eB{g+1-vF&h&=_$4n%yqDZ?Vm$PC+J~C<-beBU~jie1rd8MUDoRf3XVvGTml;$cgN1fD}v|qpvSs{Zkbhv{KEO{GYjPUo7jB7b73fk#}y1)TmLN6#jd~2@CN-E*?Cx3qY83^fZhL^+hC#e!}6&*rh9<jNhA{T0@<N-8&8CYRbiqJknF4@kCgk3*61|Vi*A;fI!2&B$>)$jN)6RzVuHt06S+KDIt+GoAXL$Nmkjj4YbiRPJ>00!;ft7Q1aA#?kzobeRkOa32=sK{@b@_SSbSP1pmlp%fyxVo06fd^!|{0T)2qE-rKJAUfa<7~STDGB5q(glkZ#a=O$EC_S8aD+f{%*}=)37VuUtwr(ItOqtMmxZVf94pme<!fR?jp}Q@N92e)C065W%x3FduR@9nG~PatU0Duj6YXu1kr_SI<yAOi<lX|k^XK_sFD|7PqpyeVgL9*VeZDsHYb-SEJ%p$60IZrNtq@fjcR9*&JgW#;WR_TvLWA!L73?QQA!e^3zj*D*SEko0D-%!|-Uv+0E7S!S5hzAT+NI^FbY2yKC<=Dyuynl)ys*;*$ZX|9n$Z$;j%)?_%0NVaJ(dzXc*X@&qz1}A#`V_!@}8OjP35CjlT!=^nlRdTldYtuU6@}-2J)c+Zh;^8vnOQ7yi8zhIH4+xuHM#IeO}iwHar3Bo()9MbpbvEg~p0T#aZxDrJf>zEr#o5i%xeIdxi7LJ(0OGf7=Q>ksF)B7uuupcKFbU(C-^|2Wm+(f_ay%9;WJDUP{ll0kma3Dz~5=RugqnBXPNJ+TSJsn~ciIV(?#fXlxL0UoMR48A$_;G~);s_p8z=sl#S}FqSov$`RBA+j9$Suw|1;36$n!LN3c$y91j(WiWWS1tHXslLuE;x%(MyYQ^cMhX*xTtK3(pD2!+4vL&{RqTOw|YZm-l3oDK(u#dJBGc~!ud1@_XqCut0JgaY^Q==)$l^GPhJcA+k%;c6yHL^m7h_QqpQIILaPwfvo3_iRi4w<rX@-GXnR``<|gvn@z_}i8vRi-F)DKt-?mv-q;K#-*6QHZU&wyMa`(vg3>n7-1%on|-5bP&U(a?xa%kkhzXNMe5YSP-BC8H?iU6q^*%;y%{V6B_<$K|$J%!~WJy0#_2~p9ei*e?-ji(Ck%GZ6B`QqjS79yY91^2h`Gs1|V?_yg~XNh@D5T#5^H?X#f?E`)St@Ca^?uGoa3eRC4O5*!8sgTy0xVw{=G(rNc6m6D(TAiY*BGmhGB#wPaZFde+EzZ9ti+a=mq~1<+<Pbh`+x2Jn3o6WtndN2w(5TRtfm$y_{85@~iI^%#yE>{+;2nS%{lFY!oCHQ67`g2+qowo(GZw>y&s;Q}JSpg1_N@^sA9X?UDqbfOQCh$1qn8Olr&Xk@=gRVJHd#8LAaN>OS})|=Hjq|Sd!5d1vh%VLf<Xft~gSolVI7PZ6#b%l{(wV#f7fx)R;0LP=iwyTw32GpwiL@|3J;c{3wb=c{s{4C|KRB47+|40Id?jbG}BmH#Zkxkw1O^UM)xm#62+)&`x%Yo-<*@Jsj<6oqO#y`=3h$;XhE%;(#eH=MJf5EU)rQ%b$!U+$#yBL7bRzrDbnh<*Eycs0ZZ^ec`%usAO#;Be{VDfK8LY%czdumtlSv6tCH2N#j^9IZH1?l)Jd0^{v94s~+j5DfeLf7u_Ij*q8F84|u{}NhwH&Y=wI=-qUaNp;T`#8dI67q~?GHV^v7q8GtVkR6`c&3I@L1QS9q4mnxl$#2yZy+lReFm62;CSnHNJG^0BoX~yPhF2s#7Fku5GD~7gV-Rz)EU8A9j#!3ZBVcP#dAufXnKn|D0c*ZRD7YGmtDag#x0M$5+f~3IJIg}>sPY=2^2jFrd``=(VOyxbAmUhpuZk%*ffe%f-YUW52t9)iPb06^q|1i><cTFLIpkk!3kv_b6}F{uNZe@$%s{IU=*(uw%Q^RwSL$tyR`RI0M7c)#K$q=DF(D4_omx#@3Zka#+9J+p>P3RLjcqzPoHh_UUBt`+mEG6f1#Fwjh;x4;3yYibLbowBtZRMiuTIZn{_|sP^FQpzCo?CZoBXnXUBJxmS5iy;UTbDnZiu!An(8tcXV<;_`)Bhxt_cjA?kebO>O8B8xko35A%wUXAqjbNjAOPNh8BGYEA;;LoL4i?#`L+KODz=fv2pbngp6h?n;k}jr`G*Yc`B2)CR<`jLwqD>s&YGIJd=#v~kh|C;E@XS-}OuC}v#kJvL(vAk7~`FxFx#DAl2J$Y6cR*!@ev<}PkB&_Tkz;98W*53FyfgB-Mgb~i=sfay2IwZC$<6OvBKjk$>S%2|PA+u9SZIznM^+esJrHSShO%FJs+nC3Y&)+%S70i=N5h<fN&T<L-pnLG)?277w0O*tfgpZ5bObCOX8jmRyv0btr#1tSy(<7o~v(rdYrpV<XPRvil8>5WpE1a3`c4wNi!!^ju%_4-$0k~~w1LR#h0XnlOS{judGwe{Qujk`Xv1}H-%!e5W#3J#Gz#T2lrl-v<(o{(DwNyfG?p<z_%J}R<WV*i_OD(u18Pg?HZ&%Ly;!K7uT4uni1ii?lrZ!;7H;bxa->;>jt2|A18Ux6$!D}f|LHKdyUz!ch{)LExkEiXS4CryC@Bao`Iv+Hqd%{EC+n!5fZfZDEM48t2AE$$npNW4yvfu6gw{5$AvF!4~hlL_Dn9lCqPVq`iv45^Dn6Wl1hL=+B}Gr9OKhaYjB_q9qr{@41jG*LYe88!0Y#sS({T^vP9P>YMeeRMPH9^$^}JPv~PeksWT{Jz!$ZqSC7#zUAAXxo+#g89GHa=VrAwv;J&ne?@g-qgtaa<Ab9Mtgy?nF6!NeEexg1C2HzFUK|3#oq>+aq>%M=ki<vk2icXiV<!hLCvBV=~^PLR%`&V=g;21f8X!TxejEvUxRBzU~zB2MXx%@nh>`fQ+~hzX=au7yDBi0tB4kBxkOax$VA0!Tfe0S9UGslmS+}lSh4WeS2a4S!*5NXh__b}|M1PCNf&}cXD9Os{l;1i<Q^vfrU;Tj@K=T6l>0KQS}{#f6tiAx2%iWS$_fxNx~a>^H#roWE>f^AS^3Y8Ikk8jdvrPdZ~j3R3hh)*cDsbqG5_p7$uZ4e1!to~Z6Tjwg>@cVme#Ov+8<~)0Zj{&1-9y2$&A)EYem)2K*bOa>%Rla0lcthF(6CChM^N3C>Mz6y}8u!L~iw@VcMMhyRRxz#kq#Sl+tdsa770Yz^GIaW~eC_OHUwXkCEE6(y88`aSo?2pPV-VbObf`lrd_{bVjJ?NvtKYtd-N>Kpvs%&rHK!(7OS8S|7z;mM}_oeS)0_O~5SUQN>q80Jmrs3aILm1SQcd{6<4{*$__KMR=c=I^zrtw;cN(%zGj$*gtzpHjYn%3GtZ$TyjpunRq7djkt2QC+LL8C~`G)w4mGLFU(RQb7i`4MHsRKO9>7Pu9I577P2%b-%t2Dt3XAzysj+(d%PML2LixV3!(h{&)+c>8f+Tw=kN<6qAh?2xQcAS7=AA`zR{UKGlc=u*E>}1`g<m>@{O_L7=VjRLGU})ZK9}!sM5NuEi<p)T>)MFn1h-cw0~j4+{;I_V{xFy*I6S4`gI#zq44gCPz`0j&Q{q+84xbbU3j+E-ChdSJ3fU!P#(;jyi1Ek+v?ZSp;V6uT-cjAQ@NZ*%r8VRme7E+$8SXt_&%DlTm<r)oH;O%CsU~XZs+s-EUiM<eo@rsRGoNQC{1!RFOxI!w#Wo9X{-QIA3t*tAv#f({~o>fj!PLGGGBZIFm$JSAbd8VfaUP7MRoA(;9^&|=`82(r})J_2wF<;-nWtL&5Q(p4U)f}#!lN?7t&B)3G+4y3xTg{8!pLV)f=sKP)?~{r>i?p@4AywXz)j6BH7!}V&n!j3xB1XCzojm|1Go#&T|Dm05&WinDHi8aQQUfHME`7Fvf^Ecebj-z!$=_(UvXhh#Q$?JO~^>FcL7}sX=bcdfLO2&4g{Lh5*-CGW7X4X(fEs&OkKRT}9mH%ms<ior%+NO+ND?Dp2>X9k7>j=|4AN_%us}`sT@wK1zbADqzO+-0yq=7q`*AG>+60q1Ojb&M-4<2nvX^qacR=6((LecM^RM6@d*j15VUprkXyTWKlwRMYY+yD7tYRMfj8c^6&a?NM2@Rh5VZf45BlfUi}x<DR^i~o|_j{D2~9rx6Hd0ht?`}Q$h{0?6F8SB8q#=+-_4jDR&>JeB45^81{79d`grC?W6&Nj1qATkc&Uty)SkYiYzrw9+2cR4D!q^^l(wN)>5&70}&zpKT?DsQ%6!S5>=#;=5UDFv<i7(nXcEgh8*Ce+Zvy@t!ZhM>NXiSSUyA3=pjTUen-u>t(a^T;?6c=mvamDIm()fXfL`b>#N1D64tJX0F=!&;VeXUOk3ZL@SW6Ar@DU(;MOYXueFsL4QnU4+f|oY+Wp)q{hY(knRp|oI)=iU;AzysRGt>7c4k(KD***c^RWwS2Vkv5K|}xGB=T&}J|-<d3*elV1~$A`&|BUT7Ol%KXJ7-;FtT$uIMEi=u3Bq!Wg_AR#=F2r%X;bl->Zu6+={RVx`!km1we$WhFop#oKDsvn$KUIwq(In729M{+_#=4D>wVy<;KVfcyt@*0wx}rs)k1V3@+eDtY8-s2pmZzCj*Q%C=dh>DmQq7xP5X221}+_&2SRNlbRQ*K1onih3^Uw9ffM6#l&>S`ch37^h+XmFy@mYR5h#BvI#SD0}l&HPS~+pLs)EQBehuP##BC+_Q84pTO{N4ib=R#x>xJ68C8*CH<E{r+WA|T)|lEJfUEbbf~ii3S;yR`0t_@9jX_xB%{f>Tv=h~bWF`4<orIuK+_0RnOxlEutB*{ro;|CcliR#yijjst&@Ayt{GonWICPZFslh{WQ?7#($AUjp`@GTwd?3vNLeD}lOq2Dz)>x@T5Mk3KieYDULTuI@?&KpKDe=pxCz>Ia8vNTpiA-g@%KmyzPl*flRc}XRYTISLg_}^Xf{HT5S;e?%(1WaGeIq`w&*oSFOvZ1m_5g75_M*VM(4lnEkS~CK8tJcEk?d}-2_)=pXWSXJKuY3sZ<+&+_e8l80Do`eP7Ca!Y@rl{WavbYE1A`+gjgguFN7laez75R?=Z}*jd21ti4F!#A_UC{7#LveBG+uI5bs35DJ7}iv3{!Z5jzNqR3gZ9^5khkr+rO?1NLqs1JSMKPy0U!$Z&v{Bkgfu@3OJSjIo!%|CHo0CP}dZAQ{-=Lf04$vPwJgAL%>q<dO$2=hrV5UEIf^zm^+KlDC_FM{K~dgcIoE0>U2Ryjn=WadpR2ql-r;?{IFbYT&hyP)F0^n+K73UJBji+M%G!3jThN3E%SR{G-X<;ObM^M6~Rpqlnpx+Wc8u2=My^%*m#I7P|&z+KJELb=DD}J4ElQpk6crif)5}Iv}aQF*fX?eq%r5EvimLx%BDTX^wr9sdx#?j(d%yy|8H}w*gzX2$=!1A<weQ_j<$goZ7eGSBZ|}m4v5xXnNo8nj^%1q}+#ay3hN+l<1wF_S-V;y2AfOfT3&tvPx7~_|BwZh2PQ5vO-Y9tb|=nfr><mvI=nwt?cTmdwODsPs!Wfuc<+Eb)g9VN)gx~BTmPvv9aw1WDK%Fw|QzJMx47OjVq6gE(2XcxK&3>K+_Qk#I4#W(r5Xm33neG+|VR2fIX*>#=Udmhg^P6O^`4B-0QNi%2^7!fQ_U0?Xr>u>x?)O<?E7O4fI`%aB7^-Y>k_ASCwWZG0AQld45~&I%U;zuMm?5Vso&*am|ssp!+(s|9`66M~Hx}OM@N*Bv@a?hlW?5h#26~hxk|4)ef)~9h;SrW0lYLEMRR%l$d%)n)yxPS~axu2pI%1rG%myekWOm6SmyCf1!fQE@p>+_^wFTYF{)3JQ+YEEubDKjUp+mL-+?e3PlEmz_<L3>UyV3bYy$cBpE10c>rj%l!R%2vTO{FVKH4b&rTF&+v)Fz!di&=f?Jph_Al-_S~l7JBUsvqxbkEIn+{CS!0dUk0*yD{U2Gi6L1l+TGKVDdLKR7s7Xj%WA_+XF03q_*WmH<!e09?8m&<tx+{!RgIcogzQw#)Gin^C6x-NtfD`sw#B!_NXsq%;XO1(@(&7Dv%$DC<PRwdaDoX+0lQN~SnaAjQJod>hdtSkM-bPK7FK~A42?Bld_NjhM+g{nFjG^0U+jtp?{+W-r@2#A?wb-$%vz~)mcNG<NsmeEvk1gvm0-ZJKPS}JC-ty}7=oo$xb9oRNrz@j~7&G9l*{p^q18($dp*dsw4A0H<(Q}pGj22C+i6-4O)hlmBe&{ryn<pyn=Y}q`CZPz7$9eR-L3$q0t_j)aWqV!e+>#t_kgJDpUvk~@2F5dWno!cL9y6e_e27os~rvfD)CZgzHD=op~J2nu^UvnX_^99-n1dn3f2M2m0<zWPXY1WM1#ln$^J6WsRNv((_Z2&wCWW@onq2@->MbKWzfS^-OQOff!P}Is%qm%OlaBr}#r>VwSp;ZUaOzvc;e-jl4^M)AO&Kl3f;gyvRWD)i)J})FnxAM<8Oo)`b=C%(cA-0XrIvDPf<@lj3aB>>)2%5IfZV|eOsW)Y{Oo_H(zb*p;aYk$E-U+Kt%&?L%lk3NB3&<cXW8;KQgmL}koFU{Sbi0`4p1dF3?@~<-#u#Fv5PKWui1FvJ%jE+@`A9;iOEINxVfLYmFA>C`7Oae5T6H;AZvBg5mo(Bsk49`?YL@*m8FtaYZRuN}1yvxbJ`Me~$=br`04{LxMa=a$Fy~<gPY_rv3NhwR&R#8Wn1WV{mf3MzYvPjA0ZEcw18XZXB(!5FW==uNY0jP)M0=eOYD6jW?@mdBO9S*-r`}U!ZIoP45Pm3iX69AQv^_%8nPsOh5KeIteo761=0abRg{e>d%Zk_n(${y()(d5Qr%jNdxY%)0b?hhWq@=3W)$1nhxw7Z2(ju47y(5vVRk2WMNp~I?Lb*aNKcdq(`0mCn-gh7RHPV8CUakh4?%CFKtqB|d(TDeLHH8xCAU`{AF9Aimo*B&j6WZ&&v()XDs3|+to}6y^_Tcm`eJA5(u7q2#s1CV3oUuDuct4x&zG+?^(#s}7S{B(!h|*waI}ib0S<yH>t!~Un3ln2l;5eCC(YCV#wy6O@Mm(^uSX_h;4%Z!1#6uid*}m^4h0r-|gm(qN8WcVcn}F(xW1ka<v@6$T*Mn$TUuz2r0WP*0vopWurbC4U5RLoQue=ZA`2cl+o^^OMq9g0E^eY@iGLmo0Lv*nV-;y?vd%Ohhhs@pzSmsYzT_$m>^g54(hkU|tZ8GCRbO02~q=h#?HaPB!Moj=4bAi#!onL~x=4l(D-)oaD^9f%=K4uJY!KYuj5_7!VuAeIPBKxAiAm6$**Xkjc+1xZW_>*#Q{z6;8<kU5Q8LLKl&%~V^fT1?{+^_Zx0SQojD|S^)Epo5V`^W}FkeXlbY-_yM*vw3b!>^OKXQ)}%@s6(~c=rJw6jk+l^o^KfZKrse_3=mvh-sbm`SgEsmrqU}GBk=f2Jb|<K8+m{B-heky=3q6heg#2wQn=!<r~sPg|a&rgm#x4!vCaMK{}BVeBYjr?49kWQGk29Cc)n&aQujdzBm)H<f|a#zz{zlYYyF<hS%^yiqje)9aZy{r*YOS(&tzUFT~BH+%u#8a12;kB7xlF@fSb*VNBjG&OUWrI$`pI;MJpD0tlg0tzhEwQivc_NxHgf^FE<q(A>W6URa!kS6m=gkWUYK#Xlp1;(esATDuGS#~@%cr>*&Xtva5ht53O0cC~OA?TXy5jq<EQ;RIu6GP~5zmK?N8eWZX1C}UZawff(F=@_MQ!<P1TlT$`0e{TP0lsS{E$y?@3Bgt{W9_Sr4yFV+Dz+jo5TQca+#2WIuzJUl&$t%G@J>OyLy!UTx!n2eC5J-%0GEt}~F=(`}S%(08V4*O%XVo6dHa!1W0=FjU2d-|qQP59Tk)V`b5u^wU0#o!SQN_g-DBh1pX|eDQ>g*B+8FLT17hoW^$#I&&B!_EIIck>01q+34G}t#q+=G&oZ&KRNJeg-v2OI9I{tK)sPfW5tu3fWF%2+gJfz`?8W_y<L1nk&KLth+2XO`g8;=%ZuK%%tHiP!0r-Vow{@pB^8If1qDlA{34Glrt@?JZH%lqoCc3Jc{X501~eBFCQl2wkmge;%WwG7E!`j>UV@pL)j)KIvcCiB4EDFtO>ZCoAhF=5ZBaAdvkaG!Zd+NH|;qvjBB3rU$>pI@~)6YPtsB9becW8U#e<srU6g4ZucdJqO=*FPomEfI68&W<d>>@oOFoM3fY2#1%*-P>>rmPeuwgYn&D1`ww-hc2sSyeI+yCLPIg@Pp=@2xmt4FAqocjt+qQA!n!$cA~Fsn400_3ja8TWp$Ds9^3Ldua(rG2RzlUOHk&ExPS7gAlFTtA^5-u4rEsMyYm~xT$}1RetoyNxf7<Gukm<lNXwS|)$YNl6wA+#5iVfOmiscP~sBm+XP8I!jF$!lo&YjPyK0X=4hm0&_Xxq@A_RMkg%piPd%=ggGbeZCq>p#s=5A`~#;Zj!52L{j2{<!i5B}jXSk;F=7alHEG7kA1`&hF}%b+`E5O86>qtoFx2OP;cY5rF#i2B83~%a?MkaH3ak9W#$GGGj^0CJW7Shgc36A~2maC*bY!z)tvD!QYBV0K54>iBRLKMbx|6HGk34?6^i($Z2uyAVk}JIdJAbo>@D1qpB2}=`l5p%_74OoRbJe(SdlZ^aXxnA()fgJS!zK2LX!oSH!gX68kPAuer#Z%;7*<#}x*i#BB8){JlzgD$6p-T(X3!QK21^d4xznR1*VDA3}9;(rpr!#qh+F7>QVsVx}G}i=p&Gss?6fU{l8?1~&}zl+}qq9Gr-uF=pAXrU{jJ{$!lDMb7xFHH89w9#TbvZ}UlPWdZX1<o(;OK%2PGR#4vF4J558wx-1myI(b;QWcX&-Jv(TTL?zZMi@VovEu$E!Rdt~0|V9qVv?lka-BZGcTjyiG`HwZp7(K7>9K+()lo#TPZW=4yV_!^DQ;0#K`q`-XozljWi%@Rqc1jqy5bL64U}hVKq*s-?W{V9va`Tw2_|*PSFfh1YnLJ@RY@@NuhigX84{uTlpdN9(bKPbk|40a68>+)S<198^NwTv)V?A%bN9s$#FNmkFDPhl36Td$LTBY)P_Li}f;^(NlO2F-1Q|HAh&#uzw1o~`%!N#@A79J+L9a7(u5vxqO$bX`CG7jTlUyp9q{r2%6_f%8D6fPplFYd%EqXmK?*q%psNgWvex^aa|ClZBZIWXvZYVh4sk3UE@Lb#0919COa*IYK1s^s}ezbDg%FroEvlJfM9~MWTZhoK}p%Ykcl#9*}Yw7UfU-(*CnBH!tw#+yHbA&+U1fqA^gK)MTD1b_Uy0t6?V_Q#~1ylZBz+JJxA1L3tZt0x0*GFK(7(Txp`{=^^o&`oMkeXIwK3L70Qdw&vZOPlu!Oz!E&E?$fwtu7uF-L?7irjn?DVo)ymeg&+afZ{#pXphU@OB=o4nl2zu8neAnAGLW#2X)vGu2&hgQzNO=>|;o5*x4+x(IR{(;lc(!4vF}6EXdykXGSXLev<VAj{?a&Jz2>WkD|lBvHgUr6k85nf9I8WU>qb>>vG4CeU;`OUPE;BM6Hzvc*)X*Zy?3`!N*^V8rlxV(U+>;*`ui&jH<(q0<uB;7o=gEv-GEc+`5g=caY32ImWrV<HWTK6M^VsYy@p!OBAj6{rzHt3Zpyx6P4lWT!8VrB@A_Iq?Bdg=Z@rdw<ZDc<*O;9iwp<E00eGO?vzI<`Qo^_+kuE$-5m+G6$=YX&MiT8_#l*snt`~zy(!#F1n8x1k_=*b^Th*k*Nez-E|I*j<R-`2kuFnRujVcQB+b+cLyDB0QkU$nJ{^V%;mf-d4tQlR{jA~s)5&5i8eP&;uLl)0<09nv+Yq-N=W}3zLwYf(>c3|$InK|Ef}r)2|=Udu-saWxn``zib=7=PMDW#UX&a2h|gbX|5SGns$*i^;CVzR!VH)O1kDAxnyhLZteK=#Juvl$=ZGLCG1V$^3@A_^Hg<H}ubJKD>4}@dEGZ89fEwnXg{Edng?KB#4iykiRq~hx+Nh{EOq(ss{jZnym@$SU1Hg)C<fX4+nyGM7CU+@Jats;~8x|u+Np#ERJ|)ftgFTmyH+Bj-CXfS=A+Uv6MOqZdqDT*Mn6(W$fn)e8m~|-Dmdlcicl8I`e%q2C&>shyhOReQ=RVyRua-j-T2*icU~d;?aK$-`%rQizD~nQzY!KvwR&mw~ri(mo`qNS`X3BzgRUN1c!i%-6@#;d{Ct4|DQUw^M|CK~KGngj$hk8WNj7Q0$S$ixhEwOuzNyYBKS%%ohu%{P=PTw<B#Ex=@ayT?<#x4j8g?F??V-1Nu%Cg3J0mBDDZ@z{9B^cBpWnFi}9rsr#$t^3H5Pv!qv3y8jUB4O;1lnTciFBu%w{vUxYt2-nl>7TzBLM1vIe1^KlQQI9h9U7ob@2-21|`uOQH*-!=$ijl#GS+X#6>h1qwjSU>jx5XF&Ih~sjW~x=ge+}Tn20rx98|W@>H?{8+oJA=i!b?f**SpRjLh8NZEoW7X2pU_5TN}dF$BkV=J*r@YTBJq_+v3XjXRtT9^Gg@saU}PNxc@&KQV%6g%`dX7xtKsTsBkbkID@R4ii}dUxxMjQ=o%t`9LY+HIg5PMVb7MRycNjRteh2}CVN>0RAE@It4_hk>~=gSJ5DT$8)x%0_sVc5#Nph<sRNp)D@Z{Zx$>-bbR1wF8~!F#(~O1?F)oRwYSQt|-~K9)TaI!T7os596Y2Vx^JmD=eYe>Sc|^7VRNEY}-Yw1Q&~Ob35|u|1y%SE!vRTLd47lY_!46tw|npU7p@I4x0WxGLrOXSAOH7XR$n*d9OgsI6p{Vhy6ylwfW?x@wjA{T)GV8mehz+H?D`J99PX-x;TJzBp-eCZrG=1<C+?<Q^HIAxKLOak40XtUI0)w>6e{`gG{~SCpa4y10inK;5nk-Ul{{2eOfx_(4Y$5_VY6U=KwuDHbaP8awiy@VJ?1!CEVrrxYOniy?;r1zv_<aLzmqdD2t9d*I~z8=)2ol%N^dh_H+y^+=NUN9d2kGf<B>$Lx$vMrb=W5m!!<5l4`$k!Su=K>Ugo|S>nd~xDE0@3|X)}a8R!3q5LEg**<`c2%B6Z0q`%o7M5SQLu4D?r;PPWQ2{DMcC+MCSZF-;xPbme15dQHR!!SVYSZD2XZj<erMjGA1CWFam%|bH)lGxp(EDp8pVX1Ao0$1y7@frb!Cd;a-$A&z+!UMs!tMc-?0(QxPK0}6WPOnze4vRv%hu%@5Fmq2CQK&^GNZ>Y25InPdnN;JTS)`c%OS)sBZ%TtZ5Fi0dY^T21};49%U{E=@!^T58DPiaK)v3wa$ht`w7cG4&Vv%DjGAVD{oMd{Js0|#8C2NDShXqERNKoxE>5af$Sh%8$3n@G{nv0Lo;-8Osf$Q>NRam1gtBlTbtk81%(=KcVBU#KMy`$EQRqz*^tW>VZJz2(L5v8jdE=s^zXib{U&w^O0;${>9fSm-_nTb%N=$o6(vV7%Ro_`u6eO9~Q^@R5B|tIrk0;od%_;}()nox-Kg87%OIJ<uF3ysfmfH~sjqk<JdEMz%b0J2a8Dy?;!zm|Yq!#x_vu#`ST&x{jO%wbSUneqsWVSDbvqa?P6xhWbi>$`)T8=-ZjC@cSaqLjhYf4iFxAYWdU!1B*buwu7t_BD282ZP`LfY6<O_$f&<gzu2`+Uv?OWG`^Wj|a^RRZ);o~mLJvT#6k<5%f&YWbfUH6%N+oZ%^W<D|1`vZ8ZFRPIipRTMbtq(S@&vQy!ynxl`66C2A&&0|V*vrvmzR$K(qNyjv|groC2zhMjI&ewFWIt(*cl?$cd9t=Lk`D<O`ejB)CE<`9eEt6Hjo>~g-qK!r;7qU8UIVC+q0#5S3zJJxLwsqruBhAURXUTCiu5~$+d<G{AQjm#Ks`Exq)u?exi#%dWYSkKhs%@Nx=BoS&N`jTxn*c0;qQqz3;;rU&J&I^Dy*bU_aaX<Zkqe3%6SV`uk}Ohtjy9sk9uROBIx8~r@jl@i4xZ2dN;K>k6J>427{$mr1cXKZ@I?riYAlLkpCsNfS=OS*h_Ng9GC+~bCIS-DH^7JgT!4MJcpw<?BeL|x%;4l&#~K6~G~naZ)p5y<z#F@_7@Y8O2ui^)gOjsHO`OxWE&St2aF`zLKEY|z!<`j|fRWo?H~6548dd;Zu{WZtp)X0<bYHV@@f^ovag~5_%<J)OgVhel6J?wNF6lo3yrdoA?FfITjfqY0F-388bmok2t?fI^;xUkZ_iT@CF;>s2geU{aN+&y9qrd}xvP7|zeN9n;z!Y_B7|lB{jiTQ}%HI2c@;>diRe<HWJKAc`nXR=bzoD{=^OZA@&YfkWmbVaws11BTp69e6p>euYQIcBR-cE)pjLOWBUM*ny{>TvhRX)Z7TR}Z2VAVrmPtHyQ@zr;8!e{PNyQ5Ypp6@9(<|r89PGB$BQY_&}V7M%Uov)~TL-2@`<0c2V<4N>BOCKk}S<?v#EC4}(Wijv9Nf}RLPv8|~M@i}}ZsyR~>sKb))nSeP)Ph39{^6v#<xnK_&9-+CD&TlCaiFgij&<b+<WSfygA*TE%zHN~_u_sO?AGQ>zTxNYi<s3Z)%2CGCR!Pvn}2iUjx-p!6`>yJ4_nA1YTRrIifp_FBm4Tpvj#Jd)*KcL%lf1t!_4|;Kh?2#13%r=Ra7?0-DwH7D?_o9H^2{hx>b}d2i?k{2#mIx<;nM|aGGwW+g{m$yK%Tp4!PKTdj`780Yr{4YQ#Iawj6EaIz|oY;@V$@2r+iOzjn4)i^$}koaW#wCwA9Yk})y6ASB2wFwIbWgWHi9Gl_XgZzOiXqP5)fj6I_~bbnS7qZ<RA%m{cV7)I4X3cogkHY)KOQXX}+Bok{;>hMl9Q!(1(TW#x2Z;D-t=nk;74Bz{3(w^ei!Mf7(DU8$6^!i=aAPW3B<(;lG!ayEm_`v*u{h;H4`$Y^gi{Pqo6d|R(lsf(p-QODdh%Apjz1NPWNJj9JvIKq78BG%A{KJN@KG6}a=+tM!ar6uupq|rbWFb<Bb|rS8+eU=>mvwZlsxZTrKQ4c)(VT#{KuXc_sdy*B#Dx<%CHe=OVCxe9Xq3!%rT4)ws$);&kZN+$nnmL`Ig_?@@j^CQ;gV%hU1Vq*L2}O!r*E%LbqPs`so=HGmmNLLjh(E49jV)<osT*7_(dj7l#A_MRJL~qnf*JsAOKrtWak6UapA`6%vLVOm8?D{(89>cq(ZuJo%-z7DaRPx9>vTuXE$qJR8lGv&7ra}XThPFn;M4s9cX?VRFfb<yaSg2&Ffbuksfs0d)9eFA9;rPJ79G56-33vt|e1b?eD#!qJA-ywqmMLSwJaP5>^b?p6asVATIPDTRQ>CA=eS78qjG@;b?~)l%duKv7uF-@IuqeKcf%ty_b+?ty)ez(iVn8;4H%)bypaiutXaZ{H7aHfO-hh)LZFWz4Bg;$((UO>q?_W1F8L90Wb>jY|UJ_btFfPp-z{WwJ8Ne<!?gPUjdUTNgwXf87<VxK@a5KV1zL5&ePHNTe<s&PuyY?k+zq6%OY}+pS!Ns<TBamyl@4G6^QcdbP-LjCgMtsec(vV;g0XEFSuE2=Uhs-MQzrj%x2z?t0Qwj^{UgMTxkZS12QE$*v4qKU*YF)^G8ng--`-KaBvOQ?9o4>!>JP*)&1CGtiZ>3DoZCH14ZZB6SGNqi){4vbBF!II+fW-DSBmImyHC5C#tzQo@m59mdJgA7&YeZH!nH0UK6LQf}IhpDI$JsRHt*P|Aj8@#Eg`|r}7Z}vx9(Pcj#oL(OYrSD(5|W!%V2(wQM`P3j{>O716}RO%eKKKqVN#DT{~!4}vW^ue;R{w^fe=bcPNow%~zjoWf2c=WhwM|3MVi*>I^al$r9vBRa7(G@CB_NZ@;~0#g-@#J`%#Bh#1!Tt<OG#+0K&ySDcYjq1qd3y^xB3*E_(C@`*}#x5w^a?Gq`ZPKEA3Jz@2;>qGS8wdbp)IjKBa$<IQ+kkOwM`3_YRt;%v3$x*H@Hzh#)7mzQ1JYaNkxC-?4w!%0Gy)E9yTK><-CyvnXMYUw;0($30j(0Q817E%$Qtn~Cc5YU^rk1V=c!g?%(KlZDRt*d{h!CVydom4ZXJ$mC;)m?!|SnCAb#3y5KoTp43%<kJ-)fiiBn6~GoY-eF$Uo;`OTQ%G4Yba)|BFeKCu84$(rbRRLI_7_J@$0J-@4Pzf8}6e&97%t%qGXoP$D|*DRNVM3Je=(4HGS_b#_GtK_Z^m_^}3*qzs`X(Oc!?meclA+}mM(;CAUJyKP(lhy1B0?LtzoLs$?M_5M3*BxZmOF4Jwwtq{$i}CQ+{sarcX;1sNxkbB)<V7%2`boq7;It-vrE)8vb<)C%0M-n3B`(}1$K!Blm`SI1k9#*6bSf=N_dVmv(h!01T=y|Dax}86D)jI#cn)+6df(5*J)c4(dhGygv+lYqrFg{X!}POn_&w-o%W%-+trDk^pn7Q3VqX{(jvA<EZ-}rXo_IFV(L9>4A3z@LKvFigydizv$VVEZVV>SJ$3yeOBfL`5Yj(r{;cP?)3eRVM@a!#fV-!M+3Sakf)kfsl`wN6B8=XI^1-C@K0PXb898VdEc|VmW-L?8?I}xB3#$sAXqBYA-I^&lCgsT_ikGPP<Kv%`66<g{>JvOT$+nJOwnj6E5&~BRLPwtS#7A}5WEf}$HA-K{*u2EKDkPt2TtEIA}jjX-h78HkG88LJ2T)O#gQ@C6>IctKcbW9zo-o>{xT_0cV+5PAXIg9SrW%(Jb?K*M6b}{X9DAub*1h>mBxHO;-%#L-~a^g8en%GEdxD~<SaBGKKV=EaDix>V4MlY!d`*p0>`G2bIiY9OT*OnjIR*OI%><DsH(a7LQwOC?5s3uZ7jxs?J{PFl2?c+PU$rBoUM^>FZ#dN^}=c36Q%S`*znvkplm_JT#(nym$ESIt_;b?tvaWqM)pc*d(B~8kKG3O|_BlToW`njbNP2gr_i1dRKY0i@9>W)2ochJzAGdU8)Ty+U}t#PM__|hG`0!%Ezg^j1x87w4VHR3%CVCikw#}M+^BcjtusNcURGfXlxs8#LcLM}Wf(${9B?7aCB92P?O8hyc+a{yCPV!RcvkW%9HTZk(ux$I;usWE&D8<^=*v=~ulrQ<&fhE6QUoXH)Vk`!0B$~1QDeZL;!BX1Rga5aJy_)_Dc|G!2K@Ry{bjAxtmnjzcS(XaE6M`kvqpsuhmwCeLMmiYPvqK{oh#0!umzy!(Tn}I^Y@<4sXVYQRDn8pU)V>v|!Iw<C21(GHvD<;;si?{+lAkv5Y(1cRP#8}y$anXCg{ecK8R#^ZtPLxF%h1cCXvCHB2^UAGQq6`mE0IE&&$hRBAulo*urA$hh(083|nlR?X7Th7%QzrF&%JzwR`Lf7xTSRV;(=TaEdBm@FMj<MD>(lnNzpq+zv4kn}Z*pxJo@axpOiM}_@$EMs)rK~PfPD;E@qOWs1AB#S9Q!y70mt9M1VW(6>~X|n%59dyRJpU^9|{ULo_Pq6k7qHj`dc6zUfbe}+;FX;+Q6<pQv?8!#5h%hv7hei`N-7G++F*Jle3Y7$?LiJC`mwX*_lZHM=STf0l9!%6yGH5S<~9)ZUOX&d%hf%5Yt(_gY%*}D7G_r0j1YT>I$+Bz#jCDmKhnkqyvMdq~vCSw9Qm_+4XhkrWD6+b!l_U2J=#=-#)E8ilqIV{ovIVDA>Jj7(t(Mf!@_L^vc}1y)E)v$UACI_0-fm(5+|)*5xM4UI<vUpr+t!+3zK+;_=mSr2L9Xrp~<)S(wi4mE{xSIar>A<Ob0jgYH3Kbl5+iGJ)L*A42gF&d|dGW-7-*P0~dYJ(25Sgz${?GJ0kb+R(}|B^2%ADY}Vou!g#OJBNwDH?i-Co9CBMxXKLL?CuW$3ahR(blN+eS7gS=Ey(aJhx+g`9llLrMxHV>uHY4F8AQNIQoT(0_o1Y4_q&m5826e1=J})+Z7+W?LRByG(&3YGlQ!E3+?*f?)>#n?i~d%*A*51QUHu$S@GnkKE1+7mg)&PY<6R4T+ZdY28n0s!ob^K;zIvXAQ+vN-LGcyEEqJYu8*p4Dq|DC+C#wr4^d36@l_5*lM*2Nrg$}laI?}T2wm*9qLr%HC=c*Olmf)`U+TW}I)aEvomVCSF!1p2Y<Uuhw#BAZPRauPrKAelwyDV~^gr+?)86*mbp5podVS?z%$a;zXImmYhAf~9p2RE`}pR~BF$UlKa=LjeEKMCG049A>yDHt3`qd}1GOaZ!b43JizeNr063)D3tsbz!yDtOKXF|eMPg;zLkm9=PJrMEeS{4{5YK)@zeoz7DK)q)4zLp->Et|}{|0)5G7=IqW!&)Wu{)Y=}3?c{9f6ahjz)mkl{>|ZckW1N)AsmkJxDJ)Prz>4qVjciDE1X-9-5*wDRE3a~4IR_EXYLVv<4@n2m!6Dd1)S{;;mSf2-CL)R#sREPN+Kt6`((k{G-Y}V0-E|WzFA8e)41v~%$!vD_%Fuy5GrZ+RggDcgX*B1iZhDJ!yD0BAC41zU3osEWhmrD>UoaBMhRphG4(<AWqiMq}t?7<%#W9-AY_iC7L7kvCr9?}{eM4!J%lSm`MNUxjf>l(x_8cR0dI`skK-O%~#3Ps%I6@eB&b_<1IO)$SWLlRg$?onCJ&*{)3*}kAi#*#UG>_h#NBQyBs3b=45pSk3LX$$)ns>A*+AY|y`b6;CNQ}RLg0h{@{yaq~!V4en#ZjzA^Z|gS<Vqe;R?pCuI`&i}enPzq^jth&rm)$?5s#V7)BxtS9jKSq0G*QX!rov%)_g(J82J%S*fP#CJd1%;@dal@r#l%r9g|`CDkC#D6_=ygdv@sR%N$h19;zln)i+EiZPo7prv*hZAw(E$?}=>5C;HG4_UMpk7wZ@*b!QQ|%3)qn%wF<yH!w(BpJt>tAx(Ju3PI&?udCDx>SkF%wKvnCIVX$}%yW2e)1DuKYy#iF3J@1@FFwDS&ZWjg;-03u2euhx#fNmj+VJY;(J86Kj3OQ)M4_xOo42zn&UG4U;9RK=GH8}M^QLrA4vC5$a+c^#srCP`l_ObsDw_&jB0UvLf5M8gdV@^}3bB?7ln8Z*0l1cOmU4&n<IWP{5ykFO8{&EyaXU>>y7Ly$g%L9uFj^K?YcTo>25Ef(G$#(mjZX5JvYO(GDqj3+N^eTrP)=$TAJ`P`AWat}Ca2t~eyi)j5p|n1PK`dWT7_oHSwOMH*EyvUrlV>=Q2kc$;p{-wqckEOe`|rUVx`#<z!bzW`}VeBBd4c1v1s>NgMeJ_DrIn@*sg~EjGOHOv}fJUidXHWSTux^D^Lt)&7gPeoOP@U&O8IG$pnLypcgNHV7y%{v!LD8u-TVbs=YSZXxfBBu2;-d@luZP%>4~HM`~z8T2ZVN>Z5|Ia{S;j^SUl9PmFp~74vFr^a48HOd7@Y{SwJhew$D&`U4-O!HSoPn@~}oy%cQmrQq3@f^)wVLh<dlhJ!eRqVSUc?-2m4|K>~e;=i7u;{lrKv2GU+g`<1|ZUyoiNr7=*5&5=KqmuU+1CvduU#ue4aK8vFka#yR_|n%KsUB9pVohY-pI~@lK(Fg(xPOTLjm)yZ=YZp9^nA?Id*K;DVAnKe`J-~h!#rbZpZRUvi(Yc*?;Z;14gOb*1HoU1e@?QKmKCceW;b9s1*>y7`FpK)IE9p{6w+C_uRmpB6xB)8VhF@^2&aQnl_Q2`3ORb8=Z+54y#x}Gdw1gM%RX`1lQm?=V4T4Zxe7-*a~Hm#l{a0X;gYPex0wdByjJrTWE$OYmq9Jul;$1q5$Puy#J35&*n}{YL6mg3!99A+Qc}bY9249Om;*4nAkI|}YxwP0gpZ^=m=p(=QLSf~%C~RwfLuJG8Vk%lQ>+oTxGkMR2A*a-@}jn*Js8J5h=>!B1)b1K!O3$mUkNl9PE8j@NurPby&Qm}4lY<_EBgroYx-#!p~1D@RZ#rn2jiTbDL9vq<ok#fy)f}Ui1Q2lHt;`@u!wP?8?V$mu-e*|YX3JOuSkrF^;Cu3q^Yqa+avVN6BGb6a0ZDzI68k8xx(3o6?jg)bMiIV?yM6~1F<P@iEXOUqPx;N1;%{0l;MOF5cU^S4+vC$O5qE=^I=(Q)Ux(eh7DzlgR<Kxe($5mcPAa#IM{<wuK-{;mK7_w5cKN^535<9v~*_x@WL~b;il;~rW{7fgQv~B7s4o2rav2jg_84I?W0q-u7x!KYfV4#?@V2{A+<9Can2-3P8-q|&i+8y^WoUFc*C}Or$z$RE_Jz(15e<N@F;nU!ycPKC7{v&EJ;OiX4TW({|rwL|D%7ItxS21Wi7~O`uhgE9S?1hg~9t1H1qizCG{st5B>3=FOg9l1sJS-Rg7A>3f5k0L_LF$y|DpSBaY2V#(_c_RzofI?Aj?)C@5ed(F$T`_(iPqgyWrG!7(3y8Ucwk#WL&<S@`-&2a_VdHu_XT%5=lMKh=|tv3bn-g4Lr9%&l9LpIhe$2kl;$98##iPal5U<B}Z>4%%a|$2ktd+0jhS!v-8q8_5|uPL&Et4x9U|N+yL>;bQ3C8&0l(;knwGnlGqQMQdPsVLy}G_Lyb>@i(0g!&d|T_+jq@^QKAEJY%{WaN2hhZL6T<qL+8GBtC8LM>kO{G9O+i&cM`MuPzU?5%!QKYV`8fGz`Gn?uxCA;StaT6PiOk+7~i3U62tw!T$1!E;nu+7m2Qt_`MU$*eppjQT8K^H`6P8ba`uvt56n1+~FlaW<Pjrf?d?8)As%km>nR8%>IH>!&js~iambp^6{!wJLZ8=jw)gPn4B(3)tX=dV_C7Y54YNpdi_u$!(33_30}rDfTlI+J@*+RQcP+lWR6PT1#4*HkuBHqsMk11RqTefXw;(Xh*^o+1tJmFZ4_N;M+VfhZYoF3=rrx>B*HS$k=-o4ZidT8e2aYgZpEuiO^oY+Xpm=?7#aN`np+tU1mDmgCJPWbu9)$ma)g$;_WEf%Oc?9+tOMH^ieaAxnH#Xl`N%k%&p8CTwlh;aet`*ASn^^;CbY5>g@?sp2!K<;!a={{R;Gcd%*PS!Yflk$!xA50<$yjnr%;#B{}r)^{7WVN<-L#^1xG6nC!6OYD@d7b(q`u%Z?e~gaVRWo)|2%$2sXr24s^=2Yv7BlsI_LVmebb-wp+@J2Tp!K9|Qkfcw*PB6Y(SryT3?njrCeL3A(Q&U~7xH(8s0PY6nCj|E`+mA68Q|O5wD#wP{}lBR*Rm7$1R!A#(HwquWTLs6(UoCub{WJSl3o1{P@M@%m1AY}A12Ufc`QD;kUjxzul70*a7=ep>QS%8L0(b>7l?WKs~ULZdxSM}@gJFdsSFO613UmGCG89Uy~ye*8O=vx6%c!^@+~`a^+chpn(Ms^X}pWSNF({a6oN2#kRVgK4_O+et;%9EbLeXp{h72$YT{hAj8-6Y=Jj%@BeN>!|D3p?{VeC9l>fsiqXBauW9ZJq3z2(pY?ExIHO$>XY-P#kC$bG|Q$Qjr;H!4Wk8aLSY(&$K71mMMAOa&bQOy<(JE_$$?Ud1&fVlX?B+yj~-f}VhZO^Wbk7F0B(+t8j*^D!&Q7x<b1FpT@>Y{>TW8hy!Vic?+M{d<Q5zmqw<hmvRAlV9MSo6R0Uv3<bP<<LA7?z!8*a@r)v`;&Qs3KS#w<)M0-u%wVP9nM*T%E_T$b6@aUo_b%K)WQ*GdGce-|~x<w$K*)nEFS4A{dERPz|^G-i1p|~!S{$Kjn$4?khuZ-W)%7{}VQ?T)&msG(e&}hiCN`OjEkGA!95Jy?DOCuO2tTONhZT&K7o9>m%M5IB;Uy!I!1GNRjJ~K_H)8KpiLM{+UfE=TQ^+l&=U`;z@J85@k|1YIUxPj~vTP3&%A0+aU4$`2pE{0l^7mp3PRXConD5AjKTrwusBS@h?F!>AgMr_zXuHdB$HU+Mjf+lO2Hp4>nL=mfxF^vpnL}GTA!T|I7%fpwWG-^X9NK+PBlDeD+NC*@kDLFNypkRLUpJnRsNj!ja12h9r$)ST$nKrVTD>xDFb2n0N(^U}Queo3je&D6(TVgAq(g(d2MBG)t&n;p1kQqp<A@X@B!)%GI`Sd!8Q7li!-JsaG^4TJ{4YXx?KTmlHW>&*=sNPdCZPAV}lC?Tz5x~~e?}f&fP)I-VSu5`WP(CsS#z1%hCB}o<v&tF6hYP2yYP+Sp)hBEOuk)$^)xsM1G}LpF>YhK)Y*@{kP1(plOs&UXwZFV%g~wi{L78(f?=^GEAa!g&CJ(yY15@GUHFv#9h`e&0RHP#o_}ADQeK3<D;0~p;js!bHUW|{~JcH6BH@UIJ)9bh#_w=rXQM}m_x2*c=VWOhdClEV6L@?G6YY70Y*{EihcIxTEeR4H4bUhz~g_j$oREVVoN-y6RoU|!DWQmT)<gj<7If6o|NCPH<FmRr=Wc+wd%)ssR58XC7PLOd#8-g7Sofn*KN*}9B8aXC!m#I@fS314n2imtXwZdBExc}4P_J;^{7B(_y-*7%eAt;M_R=Bf?YzK?xal!&k5EnX@v;`x;j+sv*L;EVkzmc3xRTj4H`>9&z4zf}IG#gNN<c7vE#Pk=AeCiY=5`HNiG2-@t{|fv#XV6y4@oOpxkS~i9COsN_T-GYq^GLa;RbAe++6KA(A@nM~_MQU1+ifz9x(Kq#8UZ05UC28D(uZk*pvW+#ny(uv=PqCg`m;uGy*T%b`~{K(&KVh`ABN2^7?|}A3Z1`#7d!|2M_ysyw|wWXK`{(Q4f&#!GA1@3v4o#vc`D9;*yl8$bl42iv=ELi2Odj`$wbCq9I%$4z702(nW|XSUr9t(m%@td=IIu*g48y8dZCxi63+ZgA1x=Hl>%$3R1%;$t6XQ1|H#XCK-ZQw6{Faylkq`<27iUv+iQ6eVh<fBW^ZQ5I%X31U8o2SG5Wu#&gJ*+PtqWqbJCUw00^kVJR6P%hK*!%P{eed*fL^@pGCwrZ)$dm+K$v`PEya<jFoNtm&R|seEorI54R5lfr8$x5TMPNv4&Nh-8jPg+l8@<o81#!^B|e=r?+GN$i$d)cysRDks*ix48KeG4tv?T+E*6HFS#5kOUCG3GEVWv>j+s1E^ws0`Kzo0(cbCgPIe>Js=dDHQ>4H-E2Z3_<1BaRU5!N$@9lsl@_8NxzBq)p%)V-)%kbl-Ru!(Fp!s4&*$gtVqIpRdjiFDa$l6Qv0S;Sd;DqzfX)*Li9j(t^_osbK*oy`?@q;-gL(|WrT8Ht=2`n`y9Doh`2%jdGogKzJS_j^{3AUQT^d&Mov>&%vpgX$J?RzEU?p4Phx)KSyof5z=d-;=}F4b^B3oTfhvm741U4J>VLM_W2K^Bm7esd(+)&yBh^6Jn$w`QC+gK81Mc5d%ljIAtKy!Bt^x}_Aug?*{oXIa_%qnkt3aFZsr0&PR|&8Fs6q!a47-;Uw}7}9}f8k#QBW@v;#g|S9}nT{-QaBoS_?~}4Mw56)Hb8*!xkGHS~9wuK;O;vDTEf2dUWr~X}puai#rya4~(=T5N;78gT5BT0??eu6*k50ULPEUn`Cn=C3nnBgn752}N%Z5{3G3+M9-vr5fgy2zshtJ_ZO@iz1Q)&Sva6-sva3&ZH+XwN(w%V2%fDuM8?Jn8Hx;q8T?bPQdg?9|%MxM5jFhL>T|E7e*Gm;^dsP>jWuZb3oVyt$unl|+ff!1^H$zhMM8#T3?1H4h@GL18MK-8qzXOK59#dU+PgmS`7B%Mh!HitwB5{aVKL+m@Ngs*72vw(UhF9=M+_(lHyHv*{?U@vo?T1|Xt;(+JIgc5V9U;UWVX;On9I=(z`e?0EI<OAIBoEu$+TO`v1p!&^5N%EBzC=`+(BsY(`#k76rE=PB`@^b|Tp-Oc)aSvZ!65Cc*k<q57%3TB?fd%5TGLkk`O}UC*9EhqhXC7c}vv+wIRD5T?f=K+o|N8;m;@9W9@HR4_0+xXU*Ng9YOluzQN%H+gMV3@ejgzMuYs@a@V24JY5~j`!e9NDV(c`65+qchMYGh7&gS1+oY9VsVxp3<a{_Ti^dnyY?Y%Bv2Q90Bf$ftuAD?49nfxJK*sw~gyw7yO$Bb{%_yged%c9QOLW0>+>MvKAsVk%7hNJv+JD?LF+jB`?u0^qEkeC&JB^IO^PR1+)HIh0{=FfuLAnMkU9hAi<k@j5`~t=iwy_I!-p3cf%9G6Gkx=$9+u9x0n;^Ry1bezL%SSj3Xu>liLD(HhWV?57M5;0DRYz5^!!R0br<IQA0@-L6dyK%{{(q=&S@9gc>0J6OiK4_u}5*l&Wtm_8v2IOR}SOe0_W#04K->b^xR{gxfPRbH~vrY*#DN7EoJyv1@C=|mh9M{n>D3GLIhMhy2wKj~G78?s=3ptn@2Zo>@l1k$HKEjOvW*L$Uh2LZ*nR(bMr=6qqVfrg_Tkg$a*({TbYg&e~c`*e>_f?^Fe<Gde+HA(7v`EA}-Z=$)~aAACdG;Z%ZP;f7CarZmC^`Vpjf`r$+u4z`y*tB{~a;PFho$^~?FYa8)Vu3D}TV0}XRyjf^uqGG$y@Xhbnyg>|DU8%3%twMc2XZAXyRr_qdMm#)h-A7ivnfn{SW&kt^l+*tEzbjLoN97p-ssgq*7y`uaSRzxo9BEmZiM3=an#j@E`)YRLF10@J^gtO0iFiEfBx9y$g`}JK_C}GGOeC?s5eN3eP`+?73irUS~`I~?YBY+YfNXu*Y^KHI9~C1mUif79j<;~&1J4?rkeD|%37gB%63C|zH}LK5L-;1Ma^cLb7u2?iL>{hg&U}O4)Iga4(3dkXQTazV_JP_EZ&N*x{|Vq6S{&9+YSC%Jh;nYz75pj<;a+{q{18o?Z;Idvt=Dh>awEz*Kh?L#YQu;c}wdoT;ua}ijuoysHm+sk#T`Rv<Vi%%17Teb~u=I_bV__D82HfC61?Q`<Epvo1EAE@PZ=oY9_j^1+cJKF#?(m>)71*o*VZ7)ShiGZxCO3+pg@Q$h(9&l(mR@9axxN;HqMS1<F8=_$+7@e^SXu3YycSSojcsc0~z)=JoQ<3_xT17kIKr3t^8aLuX`!zOWx|qKw9f3F-|o^F(gb%+$WSrLSIEc@G#8=mN#Z)3zeVV?(tKc#ecwh+{JkKpjXff*mCa9znx#U;&HY0;m^>{|KQ7<j;!mLi?iMf1bff)jj`ZXC=G<trtzm;^K!w%Dd5o5ZVT8w_#3>U&5;vptB2JpTO{_5&L{x>|_rv#gW>cHa~4|j{kw(LZ{f4#F{d*SB1_@V6B}k(NUnsqJFm-!=YQ=%vV+o@_Effa1zCP+p%M#RnmMR(0G*Gd2%05J)DK%H$kUdibPQ85Zq{Zo-vbiiCU>-(WOA>B?9b76ljj!E40_GZE+OWrFij)1uA}r9wN`Ojdu_mVc^=uJ~}4yKLcr{z799nAy{(kXuD`>OgMW>Y1u(kPWTiGk|o2`pjl*r-C@Z{7or9~xFC9+lCU_6TMj;gQ^FSOOTrz2O*utB#7A1&#^M}I7YjR62AiVWJwZKL00)DyVE<8;7EO3-jQbOnu#J*fchmTyNV)bxNAj2q7G|!v@b#hb#V7n33tzw`6pJ#w5qP+-&~PM;Gk+{aI2=so%hJYK3kP?{x;%rdLKH6X1iIshB?F%oS5FpL7tX+7DVx?bre&X46!^9c(I@Jd@Kk7t5m&?5-M98A(fFw#*F)PP*r*oLWhkc^#nNye5j|XC>MO@%iA=jw3#$MUb~%=jc=kqZg!6!Ngha3mDoq5x?SMtldHsu!w}b-B2oD4Bv167AfH~|ol5A9L8FiYVah0rt$_i_^$FhaEsiJ+23`foLk;+kqjPaluhbB3D#W>v@-j$<_bH*NtQdW5QFBbViU48MBd;Y|RgPSSoS`<9u5|+gQ%efdwmD>mf(O9md5I2j<X5capr7qL8t|%eq$$=YcX(?_k6gJ)9ap6QFDv$CUUurMP*>FB3iK8@pJ)9^2MfWPf=AP)HDr!RW3%;1%tO{!<;82vGlrO%Dqcxvw_CM)M+F4u7OjuGb?MJ7<8$J@tuwdQsbM_D4e$j?4Fi8c~R*j-j6{uUZ1H$kaJ9{!b*vjRj4>h<fmj(0!oL=Szi+h^KHW=}x@m+Q$?F&n@*7>wK2ka1mId1ErgwedTaa5EU*aTcy*_zVTFujbEFFF)twFPLfJ>VpRx)0HqHl?sh(jcJZurWSZ;xFnYaB}3s^50Un5vb$F(nBqdSM#T=pM+vG+Aqmpzih{8LSJUAf<kHsrPbttA<4@xvshFIbQ_$7259snvmUc8SH<!2?_uInQ;}Cwu*Ej)C5h%eQvaJW<3=34ZV6X{_%l%8DlOxwkbc{P$arP(eO4Q|_!X$1VmVCvhOttv=tbacG*d%0y#usRrYm_LqUmT4Dsl6sF-B765<aprU1FKI(R%HF0{0V(4SzUt=NF{0Ou3ORu)8#3(Sg@=hX3UKL5*?vTPHx&#sME|U_E@EgQUR(w~KS4zlVO!534T^wuCwoC+>$?9~QZW`H<ebV{K|dMW;CDk0y|)H?UG|$C9!!yaX(U%msR&B9AAzDj2d2g8fe?=rxmth<YTRa2A?@$+n3O+}&$EzPmf%3nUO5ryT)TxG>hpt%|UX(S)S6MK019vElxgSi;;VV_RD0_TLG4yX!8T=KqEAB|6i7LyYc=)jv*P(zNO^Dg4FnI}!7AM<>hyLg-zl_axVB)lCu1l3lmzSW0q!)yc~lqP{S&OnuXF1!3MBO>p3hM({MBN;1!1Q35Aw)ehhkK?&Tr?5hv?opzxLBt*Bq%miS=uE27x>l{)(GDJN(;i@0KTDdgIb?a1o;7&y2ZoHuR?GPp<Ev|QV%Dt8B5-PnElo~Gfg&S2Q+Ay{>>_Tl2U@m+&?P7=Di{f7-F$xRt=7S@!)~C{gUKn#kcOfm%j=`ZYI4Mz#_`=if%ZuM!xI8bRbC3ef_$=w^qOIdNo)pQYAi2}E)69W%ew0_$Goz8z0p?WVKp>r{<sx0TI*iy=piv1}BR#mS!jKt|kgWmFMeTQqH%hK0^FOC39klJ)e{5yv<w)Q?z4Z&~@sH~X*4#U;M}xF<MbQ95&MA&J7U&&@7t10&F;10Ojg%ITn1kqM{aer4w#=tzn6nT|8Jl~~sxIDjVtKyelqzG*h7KUIt^QJeksS<MkucMyTBLDV=h$)HgmY5wC_u_dBKSK+#(C+(*waA%s=%2PR&(!Ao7`oGs_*PC>vuTk?T!2m>PXJL=wgBC4nfk`QajYbDl?znu4gQCnZ*sbNL=@`O>^uL8Zy2x2u2)KX=`m-;*?}Ms*}*D`<w)YJku|+v4CQ2wLs6ipm)OzhXv8OlQ%#N!Jx<{Tp63IZkPDM<}p#dz`bIL=jnQ#IilJ_ozm+>2jIGv72!~bZ?j77pfBIeAT|>G673$!;Be42awZP*q0IiQYyJoj$^TCno3n$9mQu=fO!k2O;4=&f*rm)^fU-h@9(`1MFzjWVK*G4)A7Sq9@FVIatVFI^fUP(s3L@I%gMz+aGA51NjHrofYPkq>rIB~loG9}p7-6&w=~iB*H-%Mx{%(=6G-wCd<Wb5D6yH<!vkeExE&0+C*LIutH}(*<tg|2CER0u~ckeisqzk5P8Hrj%-pMhbQGGeCY?I*vP0T?Ubsgkt4QODWl$&gU&PY6F&e{z^&F)Y?DL)dyhjKMMaqHi?a%iosx^rT)ws&yie`8NRjt5P#-0FXAMOeg*8PalcY!MMs)`-pN2KFB#dpk3zolI-9bX~eI6qX>nQu#3(en8nM^&utc?yUV#L{Hu>f!j1@dC@K-wb3NbuJfNsJ_F-}U7-%Wpi$XDIwGUKFF*Pf36Z$+ZX236y6|(|WNyKG0(4F)trhtg%UV=LZ!6#BieV5=1kt;qfvbybe}LOym6ZLP+>1NQ$1c0cC0C8XX~3OMS7!)#G-l$h5V{3zsV-e+E&-Ki1cnqW7o?~gV2EAhK7zt7aVzuw^M02%1La#T-UwFzOLqwv)7ze<3drOC2ppnN`r?2uv3<RO_l|p+g(T7Svg`_!TK&lG*R8WT$6f{<2^Nf|7Xb?(xRW+;pE>hfI??X4fbcF`pwCCGV!L38#l-4*rz=wJs7hq-lYBQY%7i~VNUnI`J<5YRD7#9<vSSe&E*U9E9|qZZbxdK5kU!U@V`spVtdgRcRZ^XYMlqLNNAm6(gM4GpdGbyD-2<Z?2=CA(4QSN~?C~AAo1-{%{90ma4{FQ*PL3B{8Jb|Uv&aLYpiG3CY24Zg8Id|wV$YV8L{;-Jt)e^i|2r<*^ywf>SK5Z~7Vf7#1cHN)VDrB#wF8x^PB5%M0qFE1pq|(6(D_VOjWnRo5Jqtem>&FoeO@8$Lmfw6P~=EMBNQwoAJQa|HX*|Rwt04}$u(zSMK`uKKeb-Yl|hfxr!w}?T=meC>;UJuy!LgY)3xTRg3p>maeYW5vXFJvm3;TEcMzW#Lye+wNoYEMmhd(}W1$gl%$-O;Y}i(k6}8>9B6I_7&fu_rHC8{p05Nx=3^<Of?ALy;8s*dBnYv<HoisEn-uZ9o8Wi6~@Se&Vu!M6O)H~DcX8@XvU?W?zcOJ)|M5Tp(hf&_?aXLLGZ2N?vqY}05{Efm^TbNpVx&iKKz<ZVWlqjh+Ess1i<@M6kygbW-m^)6ly7OykJM}4U&{X^L)1hhZq6aS35vs>-OOD05am=YTJL-ZmEqs8SI1T-@?GH=$U@OXBFrIaTHPHYTx>E4f$Bzz!0#8X=Iw_Gw`>6+sKH+UqJb=(81^~<R9Q|4AAG%F9_k|1-qwp{D;>tKc3mCv@-zsoSYp|YN_KYnoT^*WfFiI3ojaOGLcBi$tTPI7L;%0(XBY?#iF_qMnR_pm_`cz~MIyQiUa=SHfMEwAs;(4^3v%o&`lj1|HtatyxuCUJ!IRnrl8~j@bP~A^z_6?12%8#?ag?#BsW*0JOAGpeF*2y<^UI5~ks5r~^(F$UmZ1`kcdO~n}Un)K_cyHauGym&oGFcZM$0xXNZ^+Z(D)W*ZM`Qp0O}T|hS<;mx=Z^cUxrNna-V8WBL`bn-N(WohhR~CSs_cvkgqKH2W0}d=*5`Q=5oQiPpeWoK3dUf|y#t4HnmFT~gb)d`qoM*Kxg;)p@N}nunoqN#n1U-gI%n{Jb$G1bB;ctJc}jDw-WJ^L0PIrm9Woa;;$PAi&b+<7R#Xpl#)mw+o*}z7=)$#AS02bHgjp{=SJXqNs0!>yq!S$xiPGe&z7^F>|4_meDx!jE*`nyy;Q%C{_+Ps0piwb4jo?*L4->0ep2Q9Hmx#c%p@Zn@C?~zwH~E-E<>?Y{dPU#FZe%6gOrkOIXt*)?f9MWWiH8^Brij2>CSS`+5hm-U+TlX@Q*yQ=M~0#Y+%^dPs+E;D>1Q82#s7~uHBM)9wa-xFU}td6z$jquP!8YTk*{n=w&Si9h-KSN#jNWuiHXzR>cY#>!8kk}k{+8Zinea7Ak@?9>aYxmJ8}lnfp?`b<x9V)o3?y{aT)0L<?&P&x44}&wy2SaghdaUf*476=S9$vc}%~Y$=f=dw12YM4f2vE^YRLhkWQx<O-xuwzqY|iu?(!9o$NK10qRYGF>brxSY8*zc5-(L<=?UgHj{9uajSvKDw?yCZ6>#Cl5n`5zDD&lqEx&xKsKt}f!<0!(AI!0Op`#gN;Uf;()iGokAo|HGzl>0S_a$LLku<~j>Bka;Yov(E&?&|EZmpGAzBuPn5=GQEj4s&zm>_d71-MzF}RSrQ+2AvtBT^3M#Hl*Dk!aQuw7PD?y0FB=51%0h~xCG_5}=>h;_E+8t0DhQTW5-M&FB^-2$<`dw=io<fxAQ8@<B;{}IJRFt0+9131S4+&`xtOH#xV1+Lm-%B(V2ksJk!qpPf`S?AO&?NF*a<!<Cs&JSEWJnv4JK+tTSKh&w@?&0MFkDtJn%DsO4qD#fz47kE{-!#++CV?2JP(=E()2nQ;O+=8cK$^6hnox}cL~#I4SbYl`hm{QsRTP#|czg2BIaabNkY8gHXzrT6=QX(^N}SZaPupUxWCemPR=;wRK+JyOk=HgmTEfNCglyFm-ThlWk^M(nt&d`MC|HMN8cvAekpY-Bf%Kc!1C18`QBN(O1*5V*%JH*Pc;bW6L`;>T4^eRWE<UZi7|xk0Rr~1z6B5+|MGGVw<X|RVr@IP3?<8`bpTv!tUd+e>TtNg{Z*%8Wzc%XS!+5{Yg<g{e59SFaK4$O&68xo{nn(0-Lu4PC-i2^kxUJvOQJ5)-MG5%a_Vn~B@Pp8*L81gBwK5Lo3#^$@$^YZW@z*#LVe)yodL~_`>kFv9G}Pis%*F^kJp{P>nOaqhRdFn(?DjHitCgM&d?XsnOlWTLIjsE9M}zhdgY}-vY{Dl6Vs=N#5ekJ$sZ0M5up3U2a89f0vRA?MG^_dP`5T@kG_t6|@G|iB#4mz(Zo;McWSh0hFFbe@+P^FGN>CMXq8Tv4cPbT9aL)d6UfT9*R`=n0`{W_nb!exX8pN{MCp`^htit7y7ffA=hQQ-TNXaz)%w&-)%c&Mxjc_2Q0Nw1#1wN{2T%_UaOgye{Nldy$4fasQhh}oe9U7zyR1*VTH<l^Iz_wfsFEaWH>;5p_DNAr?7psd5{8FViQQ`Az4HO#jwS{cmxya)tV`xDfM^9UW*pihk7ij%DMB!(v<B!MiOJE_4p+&M#SBgZclc%RXaP3mFWqWjlQ4nXSl}QziJxkD?yYb=)d2PUg%$HOHOE}FFAFsH81&hXzn}fj$t4}Ymx(;9Oolp_W2Ls6vXY}jy@+g*nX$OoYl@mnGYPgZg`yiNq6e8SbM9N2+aeu&&?+$FJh=5`=Ir4_`WcqsgA*Tch-ZgDIqPrka0@Xh0b-wgTX$iW3tp3pK8o$ydc_N09zH@@95o>^3u|Y$`*c_D7c4g1+X3<YaA_98fD&+}a8Wg{>?gW`{A!IG2=7L-p2RF`4`7$ccEf&S^yvjfnW-4Gde*L}<M1ps^ChGz#8D&|yXNLOg=OMB<z&DTzNqu%4@kC0(i-34>5cq``Az7IThgfr3qWIM(`3E%6Yz`}<&B{0x^=O{F;N3)!oa=2OK>^vz98EbxX2V-N#HU!kj#ju`D4-;Hvq5tMMN0o?m2!LfCb%?OWga|J2e`Qe<OOKWVZcIM6Q<Abig*WtMf)1I>+a+X#=&xx+lk;-@S(IrNwFxE7jE8<Eu#Nm(VtusJ6vp~v*9Nv3rL>v>FYLofn@##%4nF3fV3?T>wal__o3?Ow#dTJ3c$JG{tT<_i+tCgm>ux&Yt2r>yy=mtb9!(I;0-;H!@#u0(1jJdl~ZkT3n$?zA{&ijy)v^8YVsEwLcq(6g@`?jS!a#x{m}}dy8!U4*2{=|*K~O`dFLW;x-7KftW9gI?LUZ=I5U3+GSd34=x%qHS;VGe7me0yge(;H#p!Jo^|xebJN$v^cHZYZZcn_c(LU?TKNN8GUjpACYnYUVe!D%=*<-E7o9_1yat~_q$joGxaIep#foN|iQtYxNPB_VwS-)Z$)rRM-3g=YHCYb?aoTJA;l0;GC#d6^K8j^DTOLDw114ZwcbqJcdUgI?+HIx<kgppBfX{`;Pd<YoU+|)|hZu8^gOz*p1o*M3@S1@bVX`;_deAK6lY(;p7l{P3VyC;)xu8Pb%pM*jFQV0rylNth#=~eXg9(tv=B2I&O{gEexbir)n`-c9!9&MJi0Eyh9!|9;WQUkl>31J{-+cuy8Ewfp5i^xhGu-k(#<J$~Vr-KkFfX9AuHR%;#5G`?M1#`}BwDKK)ZChLZAGf+sw-ZmZmrk{O;D8wWzxwe~IJ#!56FN-}Oj8H^X9rJCXba~5f{lcouPn&F;o=H;h8V{f1in<il;`U_!@ngpbF36Ju${VX#&&ECXlE@gyn^^`?b=B&fX-%&MH0^(g#*=1&7l9y<0ToQEzryF69y6xsRBTei*`tbAP{c~08zchT6asVfM`4WX$|;NX9$pcvkl@Ap3HIbWuyd3*wsH;C4{DgO&VuM2(@jCovRk-lgCsSprYA9T2gUyXc7)_@0U6gbf-9(FEK2y)b;Q0Ua3#f83V$5R^L%Lz;)|Ye0nQhz<K@mU@Dha2`H65DjS?;7o{u!yQ?n&>xn;DO+d`aFZ>L=mPP^ad8IIXFAD^=!g-cC-nN!Na}yc#<=Ltz1uo|}uJr-}viJEStT+kWfp$pqOtJi3QR}W~;T-OzzuT)0UD)k%`e+jQkv+{X8i!}n+=9aEmNp>JvP&9lnWyErWdZL*)08fi-l`Tfu{9;wLD%RJ=P77nGl82FYj{rw$;;g1CF?-KC<<V}oCOJSlztw&26-?oI6l5lLpMDD*mUtW>+@8XVvCyo2H2Ul>Z}5*S+dJfbz1im>8!!E?$oSbZVa;c7=A|>a!w5)LIFPDBAqn5mV9+ElyMSTtLF$?3dv&g=rxFZ{eRCF5t&B@M>(Mv`!yl_e}ubXj`>gT;(1*v`wC_M`^%>6RkUsMgd>xhhD5AT<8GjgjP<~E%>N!BvObrrMLSEq6jpWb^BFkVgTTOyTfUsuv*hY*eHa$G6_+G0A<fin;m)NGhu)=wX2&cq3A>1UmINK6$g=ud$ZZSNbd-YkIWREji~Nn!>`f$(!)_tWUqXSzXsjEE08Q$GFPr06+l1qJPlrkXYQM~7xAdUKU(R=3J6zN{D9-fnr7I;279u+_1+$`oZnswaEzPTwqGCao-y+~cPlyqyS3bb2tV@<66#GVgC!x{aOft$pNrmIox&h_Av2+C~{<1e?j7%Qw0ZlTJQyiEzP*fZ@Ww3F397o3B7m{9{*@R;2`IZu>%2CEwN_oi;dr@R4y8tT|N~(Fv-u;zr-I9_9Y;P>|RlTX|1HwHzvY<JXD$PLQP%k_eI);;#WWh+9$yyQ8l$+ZI>CcE`*EL@3v4J#Z;_BE$C83cU8UL|9I_|}=3ETtlpij~~pCUI_#i-pRj%(TSe54iD1G1v5fSCjd#4m;`q-BaR!w?tJh{9KVB2oi}&<Qs9-Yws=(o#OckW6nwu&&Ass=@?q97GF4G;9?Ba&ADAOt=zLfsoeWv01vOU5MUD1Zb#m2m;S9mAQk7K83!jUb>_U@njA8Q~b*fX1V0JsbkKzxzugC-&k)0QA|aotVV2rkw02I0CARVW><ji+$R(M>hZDsGepO(MkKVG?l>}u9G=J9g*8P8V3So2TDzb>(`{m$b*^W1Oy96zzW2cjmS&LxeaBtn5>#q{`z9?qsgu_U#B;c~1saQEk|9Tej5iZ-wf<ba>PfN5+ZnklXt`i&A{yf>hc5u=dQAP9p<iRoLCwp+KoyD0OaQ#*e{&O+MLxqGqAsW(K=PotpuRrj4^G*;sgus+<I`?kFc51~1m3wCr5&+wpa9l0$RB5dkQ`r+VyvOlPPXoV^g)|r@>y@xvm-SjMj+C$QMAt2$X_~30auYa=B;A;o~i3OJ3~sw-Rbjru}XF5N4co^lnf{Xa+cXN$VJ>5XmTs}xu2-qb5tNHF#)_)1`t}N{0QRCuF=gkr#RQ@uVz1>Z-&7Ue@NBZ{$B!HW+hbYbm$i3i`PM}SLzElh{md%^7;EI7kscV`}jLD0A+HNag|{hn<Byn+Jh^E`7EAP{m}+Op~#EGAZmxV%9TyM)z^INAgFy0Ku*oVF_huv2Ic=W=4Dqx!C4E3^=aK}N{&|Vk)D>nTJ@v|phGGkUTlgoE`?vrK?M!4;@}G_NM4Pmm!a{$+n{;nkcJOLY0SM~EoBX5x)wMD(baa@hpZ)k59<vkST^E1eymzS_3IpEO65AnNEaSpN9Ozv1-S1?h&7`<94-<la?Wlx^CnC2nO*97kdR=0L>oPO;Re2`opYJ1WbtqgW}fyFPRwc2Z-C72?W(5%B}tt$6`e@IyfWy~Rrtc(?#!@T^G#Bsv%OE0M>=iAck=knA}ZTeC*>unv?F>kANF~?(oOJLTUQ9;4t<1L+uF4asyvC+4!VE#(~#QA4^6bcwGFQ*;65iv%PKa$NpzvRcXJWl1cwjhB@k_vB5~#NlrScH*v6~6nV}}lguXN_NIE3O8NWrg&*%mDI7sn=8Qd|?7=9{d*)Ub2ZWl1ba;n~;SaDKKkdiRI7Spb(eZiqIX!cAsi`k{iuwoH-#Vn9_Exk@2SipI-ju@YS6@@!xXSmsWR6A{f2JIdc_!INV#E*3!HF*=uG@G+AA@eht2AB-pbruI)2Xq@RQ;U1CD6xK#ax~*uyHmAm%T3^}woYG~{fff~)X`0jWL(|-YCd#KU^SXN#!CUo9ING+_AtT^mXf{o!t~$pOJk^94K?|i4H_zOB5iQOQgXbU#0&s92LnTU!76wyD9>bUCLB)dLe#mLfDWAk;OMKED_KDLH9s8ZzSQnM4A{Ltjza+^=$3`%@5hBYPZBjWW2-WoNxIW;4nz&K(b^EC)Wwrd-crJ^n<>wo5jkzy;fMp<!$u%P^1*9Gz<Lxa54EY?;4l${b}E@>WJwFL=K7Q|f|w?2(GGhZ7vQ@)64e>apM<~^Nmz-IU0LIk^9FPkn(S0{zZVS?S9gj_So2^>!Wpvfms3ZFzE#k%wDU^)^U){N)mJ_DWcP%fbi90`zUUctY;eE99Vt)rhfBp7Pf^JXMBYf~-P!#0GzxwAkv&f2%Rd78OF!^55%Zg^iJ5=mXoz53Jww$>P=GzhLsX7Njs9u@8`(z?{BCKWzcNN`nhfC{$_GX{E(5mCyJ}(#W#$SVksC6*a1su#sUxB```=nbrlBp!^)bvAQ`Kpv>GW0>tQEWoCtQ*?Q7B`Vuh%<0utN0QG>J;VAQLWsFZZZEjwK!C(qOvFzEVE+o_HtI8aZmoa=R?;8p*lQ6<V_6Sw}kIpTO+Hhpc*a5II(btSh;`MZAm>V4OCr<$rfWR0P@5xTa&(Sz5$O%=0o^v-a;iK=xH0RqYGvH~Y&(`ERFCu3&@Glz4%Qi#GxQYyRTNLktpTkm~f3$es=Z;SfPrB>?t8D;vUF3qELqpY1I)tzpdy^k$C>V9f6xRsAr*i;G?|+7h{;>yWdoE6Fec`=dAp-SpPi9;W;dK}LV80sOr89z1pAC8zG0N73e_P5_q}zeeMC_7PFIz{GZF&j34@K#W$h>+igHX-QS798)y7YyrvFIjWP3Cj9P=mT&|nA}coKPvHi6@HvDZA_^5M%(3s&yfh6T<X8Cw*|C|T_tO>Ef^@#`shwmMQ1T`G32>4_j0srx+*JpsL<3f3&Hbv7qb52@vEafLcqmqinNzaPC^Q_$27%Q&;;t{J^g6T_lMZQb5yTb;LjFiFo1tGV?xQS&WGE;Qz=7Rh@eA8KjR9}qggjXl;aUwd9GZSv68WF#9^&L<@?GqH2=8QbZ6T~07p(Lg&RVjj@D17(gLu69%;gNa>^2IA|EZ>bvcVmkRv&n46b!mwUmwU%O^oA@BCBy_>ogl&c_C5?*@^)bzdRs-&XM2UcVVZ51>ABdW;-<<IV=9d!tRk+FgTy-vGgBlf)M~Ml5rr0alwJfT4$nZZd43ogcKHRBv@d#SJeQKPe3ktf~<_NrMK5$LEc6h1-<i0AT8#+V|=KB?fNc+L$7cnbS{#6FzIm87IiqdS2%GLo;Z~3*%u<xW@25HID8_dv^$*_team-ikD!tb{l3xxe5x|lCmyfio$Q>rhELgvCs@H9U`3zOW)#V*hfV!*#cDXr=t3p)2oyIa+VudvjX9v5U6EpWbBu)nPgr{UK(XVX_mZ_JfmEp3li)<5w|4{y#KaODqb7zXVK&F99eT&3qaf_nMtx*SVXh{zC46u^*sR}oXgPpEy^@z9dftg39KbgqD<}FIi?1VsE5S>cIp5^LI(hb{tmcnB$w+)z^99<3kg}mAO+AQN5y<{E?L2L{mLBcHxBRA{s0<6&<iIJuebpKRj!X02SRMvKp31pWWhYNxEEqeD|a&FhS&yv0RSkfU<R)Mw*ayL@4BF~<-&YxvN;<Y4fjmxEwm5#*FrKag3(b9oZf75MuV}-59q+jW8X6T8E%VV6ZaYl<$_ym?JleHpPMtd1v@(Ob|}EgEUPsD0K3P%PrjG8k%W);k<irtif9|znIJg3(r2qa+owpiu1(r*my?51n48=ooD{0*@EWNYCwx?URkk^yG;O3kMSsjORv01QC~{Ern?a2v%HgzJhz7FDNukF#b#&TqODzKckXv#FY1y0&_O2S0Ewzgx$P0PMQ`jA%a@~*hYbdr_Xdl|V4W$-~r9Ku*gs$hc^xQ*SFyUXem?M_eoLLT6PQ%w1mM}W>%Tr!KJv6pLB7&-zm@emjzi?k5#2F0ECNd8r63Ha*QB~Mu&7%^OT*Q5ZH9{k`k4_2_vAFh{aL~qSH=79y!?HfZ$}GpStQOrw$u4H>x^^ENz*uj88$B$Yr6=3Uvf}I&k+}wlrN^`-&mvD#+u@kFp46#}FM3J7^*0P_ZVb;8ms1r%*CanB8_?eA0?t~bl}e?;Y@F=OmSKE_tFLrBTFS>53Ma0*8>(u0ON^07B5zdFCrn$1z7n+*Qm(ZqMHAPcb<dE6v%_i~a^+N6aU|9WJu*GRc)pD=4?KrYCM{~`2-Vus8*|2i`5s4?=$2$NJ`_KIQCy_JoCrw65zouO-#OjW5u!d_mxW{>=%F+fZhJg#5AwKe8_Qo8(yQ5UaAbqJsWo-67p@jwe#QggJ|%;}HWD_Ks0y8%G05ie^heHXv0PhiCIk~^ZkfzxgJIA<jlczc2CAM)QJwA1Rj%BTMsEJkh?FMR?M4$dwH9SmA!X29bckILhG7@9nphoix_hU}fBgAl=1OwtH5EP)^k>4jG1mAzf26k?eNT?Z%aT(Vxn2uf9y=_fb9BE?q_tA|7}}@XQXcxG_!R0<7)6V3sMI*hsR00^KmZ^f5QxO_a5N^-<Rx_<R3Qfs%1=azWTsJ(7#U<}iUb^B#u!7uU;qf401joA)Jslbzut0Os3(PzH~WoDni5_SiCN!3NI_0<eLh8&cF+h(=FPwZE<vVxlAMdl2vmNjGfgY>8N5qvJ(}a5KI}5jFuW@Cnsx88V(2$x5e{xlL*QZ2L@x0*%QoZPP?r4Fw@exTP<3;nk6L3<Zp#IYXL1gwX5~xTS;s#~R*^<-jl*L%U5gB$ID6}n6is#IPn>IH?PIwS+;xpndyjd)YIyH!0wPf!z4%UN`Z!|#f*c+7SJtopf2nnqCQlE@TYTe%dm_hK$(UDLMmM%HL*AZ^?J1H-*#<|>xP^_1mWmxvBb#!9_;ag7dP^j1pWX#<ZpKiC4XS@o2sTJim!BN~4KN}SaHmRB4sx1QDapLy?w$?TD+MqdXVyXENqD|rN38rK1k|r&5f}<AU!<$9r^Xs_)`tG0y5#XLO)-I@E&^8c({djG03r8y|ChJ#UQ#jg<Yk~MfCHmXn=EGmI$8<OS_H4Sum(1?X0;bIoGdyL<(9gvH5me7X#qe<>XEXK12Cuk=APM)1)*^eWTxOG*NE#rg1<L~d7ltkVxF;0i<0uaUO-Q*iOMSuZX%;48`C|5z&Y7_)g)s4NR=nY%L-v_gkmqlSJnr}wAqUtdkd6EL{Y(Wx?I|FzFe_c?a|I>R6?!^A|-{JjgcIgaRgw^K_1npi%CbKsICiBYN}MZbui9B*eX<0AQ?D}I^s`;bT^g=zr<!xGMsUf!wzbNK<<^WzBpC72}G2-*2Q1I2*N!MOP16w3s$4>b-Y)00(~OBnm0qz5B(z<;zS-Afmu@z^<6Dz)?W+MyWjOiI9rGN6#eFJbJ<gHv2dn}tod-7ueu+db#|GU&*g+^)k;`<P|;;EWF7eym7Vm*=rZlvsytgZC+1y7?SS#1+<~`jYrRYMic6-#lDIbu=p*nI)XjIoMT%LM;&wb_{+B$LWpP<R(L^YxWPX*-5IiUW_P%i%+_24os?b6FO5m#~$Bu0Q*Pet&Ffp%6Q;hpTG`e(OB%!>lXZx~_+tr#&DP|ilB*J2ugX^*lE2bC913wSHzM2CmV4X$2*-yLUMRtfjTgFWj@6b}8hTg@S|A?}So)GBgc1ts(B*vkDbz=?H`S$>A!0Ro_S8{Ds0(1DVktZRL5;(o~8_(+%y;8)r(>9Kvb;|pa6nD)zGFCjvuJ%A3J}_!MP+E&clc88EiO*w^^R`-9SQJacc2w?4(0D?T#5U0%cR-nT^Sq0q1F`JyJ!|^LDC~e=u^}cP?mc&9E&@g@pTDLoD?jGb;2t|~3w<h=A4f`OfN^#fGDVF_3pqw;WBPbmKA{lTGC7OtamU?Id5?-L6{?pfCgcGX1wkp(f2o?P_b%E+m6Cr#`%X(GD<M12&J71&<q=8p*jEqVjToO&EijbNGG-d9amqLU_<k1IE7(}KH1;gidcno%|2pQw))<!<Jcz1c+Ezghv8~>yIIS~2cgcpbV0}Fh65shDA|EekeK*jflSIK;#5{yQ{UBfAG-N;}=gvpuyJD>#Gx|yHu5O6dT8-9NMZ34xdT*pf(FlT=PlE4OL{uXZ-5y2)o8jvkR2-E9wlR}ZhQSFF(|$k2mw}HNeS2wq^-7PFVNE6DY-k{RAYJauu2Mj$Jc+qRD=WgRE&JnT5bLipb>tcdO3`!E^L+K$V5hlu=9-{cJ5;;jX};>?{iqZP`lG<%?2@$By3>35E52Y>$Pm!p>URouxTNKN{2#1Ga>zN$;@`q=Q%)vt7sBnyNnjTQb_Yx-eisKDZZZ@WjX%t5*bkF010cuJ>K4YJ=jg_dhAODA_94Sc4EA{HwTlE4Hws%0$MT+CZN{z3p#akeAviehdVvkH7E_uTpzA-=1vz?lkH?`i@uFiK|DoCf|M^!}3Adk&JTsI-_8Oqa!EguunS$JE$9ZRj5+d4e%qvvPDWrJeFh>=E78qpd#*;;*h`FsixS%UtQ<RquYBtw0M&g-@jGj|q3EpdL^kEvwh+BfTXWN<%U0*%dW?i_NDk4DsbIQ1Y+FEck0_McOaS34wFCqUIXTc;n4t-9%!T?;R64a`|)ij91{pm6$G%5iVOKZ)P)BhOztZW>$lYmAB5KtdJT?tf0lu3KgC^e!l<ZfY!N6Bn0vdP!8nYi{Z`^E+We!&`@yBL&l+8o~5y>99p68lisQGKb$hX%fvM7nE9|A!A-5++O0%mm!(g$GqVp^UZiYJcM$+-k{;+f(8Ne`zx!Xp8#jhR~x~?-I(IkymiZBh<nMZ0kU4%&8r0HMn8U4wFWmici*_a*F%WX@tDf2YW}q&4S=NDqGjUPOpyaT;oMe{Wy~h2n67?XB*}7>u(p8)T8xI5f#ux0)ysdYcSa7W6z^?M#w!oTca0C+KEwoNo#TZfy30`J@_Uf(=RCKILG@=*4Ctvj>mmao)oGVHIJN^JpI#4kjBM@pa2DtI)|_82J}UZrEnxdXbq1dlIKn{?t_SbAn$o)9Bv1E$8!1{jsEoErM2B*7>Q}(xmYz@@E^oJYOu3uqB)jV1CV;Nxv`P(DxiuI2zsRvJcrv*63js|*Y<?Z#VyL6t?)d?!Pu}g<ElQcys~D<%g>(}AOyNboCwBbHaL|J3;iR<KxR8MPB&qrk%D~s83Ry$(aWB{k`zN!{cS%JUwW1PTf?XB`9FDBl-FRi?v$jfyRlj@+wGC<(C1<}m^ktkIwm1%ZQZ+T7q7E4`i70(rVM0K!$vIpg!D{VE8aWbXbXBS0f#42+bKlgqtN^&HAHm~tQEdM0Zx}B*quflcD}^z^hcsnPNl|2NXNTCSCu%0|0uvkK!!SPUReg+9WwR$aI^_)ld>1laWvtmsN#BgzXi%=j<~n~XOHF3R`+!Li5{AI1oZ9f6J|dA933q+d3#hdDwF^XBA2&kZ|TJvdiLWYQyi=zs@*$QdT?V&hNv)Lv_zpRe7z3m>-6c1Ve9T0WnkE(@!Tm8RB?=zJg*;!@g*bxNYJIn%ORC!qf1e=)>jMHbAAx^iqfSU)a<oS-p&ZJtu+_rbuBoud%`J7{x|ii48qtf`QBMJ(=G>`srOf;z!&%Sc&icfNIPIeg-_HCvFNMrp1a_XqY}Hz=955!sZ{kEBc+ClE9&x$5iJohybciN!_rF6o&_&K65@mMVs4uj?rQi$TmE;K@fTZ>i?#1j2ZDX2>|NiwUHbl$V$;hWzD(7Z)k!!0y(!z|sC0|xt>V~2x}}qd7azh&98AGzQ}!!~=8_rD%?FLJNIrjZAZ0X3=&v}3rHGL&d@h1kvvjUt%J+#o&>m4UaF@V8Aa%7S;kj#x*|p2kSnZkMAJe%n)SvOJh<^sdsIB%*YI`UVq!7@B7g%|1$$K|r_?=u&TcIJ#pz*yfC7<7qGV_a|oh`f32G(d(6qGA3$*T;cD_Kl(NQk-qe&)YHxZ9<&zpSw3tbP{L=e?ZjhGfY6Is3)eLomXUMWFP2ax#*=cb_!6c*k6LPDrZMYRllrgbl6qQgay(;=6wLEgAaYcN^o7OKp8c$nAchqk%b@^Xe|<N{-TEJ^Jzsl~~=ZsZ9ZMwa{q@TF1`5CbvIJ>8VqFo^+ZMDR^9ExSzVZs}6+(!Yt;rOaK~(M-?rGWQwnv!VQViyW5%MR`l51q^K=zuemu$o|O^wMq8I-fE7`cDL+n?X=;N=(e3wIUvnKe43ag;?Cxr{d5qdZoLJE1bbZanRw3;QpV;X2K^Cwr(e)!<dSgg3?S8G?$$}LRP5<_mrX9n#Phu31xAv_-`KsBzz!%OnGOFR+>Xn8G$s*!=LLm_&AZ3kqm<~S}D1+PQ&)Kc*g*S`Ty_B3}>a{W0_y<|1L!(qDi|_VBMDtWH%P918No-Lt5yvZb?DR~V`cqkJ+FU)*FuN&3fJEx5XdJ%1Eh#DmAE*uzg@w;P3YpzVNx2BSF>%63Jw3wVAk9<5T-tqDS>G0?Aw6qYm4JJgIQ5AYIFnf5PSlaSD~5}GM*7D*&c6VoC#g3T7+Y=sedVW-+9IBFrTsJlHiodoLh=kdx;}#G;`d{c4rb)FXG!rrQ)yM1J=&;WjJyB$L}Gg(uQ!GqkxA)sYA&N=Bq!+}ikdZyj<>H*%j;kL7}4@aZ%J$jbuKCM@m=ii1s%oOHhsfSKJHB2>$f7D(UTRuD=_dI!!>lklfLnU6C8&Jb{L=XMtR+;wPPi#HhD<{CoF@tDAyI3oAbZ9<~n~T!Bsh{MOk4lnn?1U3mJ&~XPOz&89QQiS=vB)C@cWzJ9)2g6T!5Irx7Ei*)1&2eXOMuqbLW#O!5bk--5`0e7Tt`-}~DnTT>^y%!G3nNfEx{DimI|QVv_(dc-7?-Wquk**1I9Cu$V27v%gj<Ss3xQcML^H(UjbxG=aSj-q%%3Ku@?C}yoY?uomC;ntJ{c3s}NT%q=(s_Xu0+AHbHlwF1orm&6&a@>n-#qnzB%3h_-X2<OGL2G>y2&fmud%<7WUT3h(e*GRGeH~8V4?=~!Pi<+VpbGUR`^NMU<7MME;P|9Z5Ww*<6$o*w(eUiPb+lp<irH1(u8Dh-VgA_x@|Z78^Lhz>&to0BKhCtcnCh=)TA`c_#JNg_+}(BLfkjnR15MC1(OFZn+upc4p3iZYyr0tv(o6d(5)pVG>qh4`iv>EYskvLYn`$@zG@5wjJ#aM&hHXy=^JpDg^>YoRzBdFD82c~qlz$|AsHA;kJV?$yI%MSd5v@v3GBVU(onEkDoghFo_`_}7hDueU4sb3|Pb;q<w}j<8mASyv6W0~w5*O(|CK#effoqNnATJ;sg)IkDdzlB@jhwEFTi`BD=p8bZ%jL17Y(M4S{bms1aHl?!!PFIptTC~UVLPzDQWBdR0XN7{ROb17c*Kmsk9DR(XKi}G1@cl>wGf;JWoENT*!5b5v}GbwxJx;VBLZXGx-Atpr@QnR_bgT)rw*CTLdVQDA#*1j-jhiC<(9i5xyaBo&kdPSLobXl7;fSC5N!<0q)0<&rJ0|Anz)8$)2#FG87>nFJj3Ec72Y^a1!#Aw`5yPSlAOWQ9q3gX!{CF+6`1B;$Wn9kS(YkubRnYra&(6m6!UeiX``-1YfJ5&U{2=TIO20_xVW=A@c&{K0=ZJ3c)m-?dx>htA9Bj-Y(KheFQrE?ufyX($-)$?XuQae;-okpab4A;^wH8B#p-&Gg+hulvU*4%Ye3;WPiIh-d?t0+=yWf~+P7>q+DIJrgAvekOTl(MqvM8UbP1K8r_rn9Mi(6g9FSGSG>(9(@t-!sAGCZ|8q(2@Rdq=7%<i_*&bYJMoQ-_4)?Y~1?#-ymZI5D_do9p<L7JM_dAU1xM_D$)1}%ioc)o7cc>z4q8L`C_WU3=wafdSTUJMr<HZ)R?n<`YW<ZKJ8beVcsT&vRUN`<Mzq-BjlzH>6>){5ufU*A9dMcjbP^`TL)ff>MdS17k6--0PZHpU*6mI9Uu?GCeQ8X6;4$}N<YV2Ngo+W{@TXH>jRyz5{YDvR(z{2j(Jujrt0Qq1OsG5Q3z^JSNzwwMKIH%N}5au0BQ^R>_2#3vH4L0ncLS0(v1A;3iztTJurDfMZ>*Ruq>W_Cgzdf{Gv1S#G+S)AIGb?!~Au;2mlc4$;?QE;JDmM+2uV;ndL1WzHOqkK{N4R>fpNublxJ`*R!*KlxP3krtEiLLjdiH#>(VW%u>!72`ED?9@4VCbKM?#N};+e`QC)#BKh)UjL30mLpxK@i6+JIzEnF-M}Y4GbM$0K(CvgY3gvR#l6&EOcS%d}t$fg=ker3Se8aXFQdKaNqB)?Yi8Cx4mo$jcjLnA*qa3{|8Nmkr8N!;VPUViIg0>vk>rq9JT{dd(Knf-98PzscLNBUQ;vy1Px&*j^;PNqtZI*)uDmjg#dk;Lrn$Am>$iQ4kD4o8-c8prG)pFU}&9eqX>xu(z-YL?}C$V^TZfO0-&(>iDL1-;D5=?Iq^EbBN<{7dHLEYk?7daVfCl^gL*T-gdGa8P(RU5xJ|Po)HmIsAhMzeS15)J;e^H24cqXxP0++<vSiVQ0rRr87K2wP{o~x|g<@Ac3Dz(I&-O~G!6F=4NLqd?#%X#e?F-Ck(N?EUULUVSu*<ySm;nk*!knk_co2a+@8RfAdS5{HED6KQCPK&_Z=4MSSh2w4aLe-pq5*JK1gaVmVslc%yN-6;%CW4Q{12~~#93a#vn~jAMT&&Zfi4S;Y;D?LR@3<H&ck)rOE=yuprBbVCWTbOGl*RG+M&&w@`<m@4koL6GF@EU2CqV_k;xJ1{O7djToMa8*aWvif=$<QvAHWrkt^ghTZz|rc|y#lSdPr{6xK+q^T2Kta8Ot}KhFxCWFQon7G=zJfaKY<mC6ClTH(&lBQ})e4sH@KcGz4nZ!(qigwk>lMC=8Ip3Cl39_x^gVK&Z&<IGQr@IYJWeL2a0@k=zer5TYj6g*ip|M>~NvD0r%z6k+yC3#er)mz8h7tW#@OnS_JD_j{~;2KOVmDSWVCVwfNK9e-=N`MrXLv)YgRwTC<YmdkE_E|+1jpK`&PzBj_v-5jbft{yx3XE%=$Lk&1-K6#|$yBvWjPOEBQlO5x>jJZqx^I+&^52=<9>Mh4e&MmGGYPJ^|EUc(&812Hx!GX5iU}qgjbrj4Xv+5v`6PhEwgRCu34v|+Qz|5~!4MUD?4hHPGn+@U8<bZxmrAj~0B$R>wN!ztZkzedLO|AveZRe6Wwh2@MXX{zPpn)7dh3a01DoW#lD{6cx4X{tg39M`M<_e~LDr>g?PFJ41;7p5?(id-$65=et&+TQh6R;iBuCF%$27jyQ}3QH<pN(OA3gP8mwc8&8P?tzhm@KHe_mQ_XUHa`C@rHOjcBSCJKluQuMg;Sx^>j9GEW>5Iq*qmCj%jVXp~}I(hq{nvit+LrdJ2M>=0w_F!On>+yn@qqQ;>v2KOYPa^ef)#ll2$LsWL-BZ{?cMr1R-8_;>gLJWWyngw|(pz^a<z-XmCqGlvYgIDo)IT}3#UAc{_WUzjD!7CT-5;x;D2N9~H1N^X|9}!eUXsR8q*TaHMQ0xQI>BQl9<&VHN?2?uQY{k5>K#xFgF@pFYF~Zetd3vIpVC4OFJ9`^<9q`6>s_;Y1Wd-_{B|OM{7X8~P;5ovhfbt9A;~cuF{TQkX3g>S27e?8)z_=yd^eB(a`?he#Bb8`{Gtw+|I}CDp1V1=$$#Uza<iU{*=l0r@G_O{K!|%$<$iqw`1+KRi+naO2rfCtylx&BFGHld9y4*WYkow9n3vCZcN-UtiVPKO00vZWUonItNk2BgjHLmhHDxS}0-iq3lAR~FgUF<fxt=S8|F(J}jEB;<?D2$%HOcf^y6o;ahw5aOw7Grceqg7E!ID?UKI2u&}m|Z~{8*nYW;v(S?I`WI{Hl+Xx?COO8mUhD@-m$0EV_#5{nJ>*GYyhKFOw-JZE>^%#0Z8B#I{>CePE9h)G1bj~Qh^0?nYIFFZt}xF$zh)E>W~{bH@z#I1KGCn8cn{R%e?e?cBuweiSZkTQ7wM2zsc7Y69|vcVb$tcE?87J^LBaFOJbxW+l**s4(n*V<k9K!@+=BZ&|Cbfep|DfAcJ5iwg9ATXAWoxGG$Y+jfd)BB?WL;iolly;x#U{b%8fZlqFwAwhpky+~j0K(eGEDQB0kab$LLA+!Y;f0S7v?eg(;Zc!{XS7`1M}P6lZMG^BRbu`WA}v5-v_h*}4arc)99zLHy70m&zBCRA@$`&=QQPD#oiq**r7{WpDNqx#r0j-fzx>y*P@R`S}DM6hsS8Ai#O6jv|SKj*WS^tG((Ua<i>O@7XDDD9=Et1T+#w-q9K%yJWIR66~~D){DSVGxjoF_^0VOb54-@Gx%^COi`$kv~vc2YH`J(OGi<C=MZ^JZ5PC(UvhhS|cC<R?zB87A!FIArNpp_$23x(&8x#@R@arLkk2qj{&MT0HKqoNX=rUCasZ&gVzI9-W0ny?&WKFWLsLBHs1hlN&~pGx9I*~scjp~3zY8wX2zz&elrG6{MMTiIX&<lfGu<xrrNjYWMPz#q|Uw-AKw&h2PUz@hS^C$gFD>bf`b3~KiVfZXJ<4vs9Uf_I%i(XI4!u1<e1K}ln}+tOwLS3b7p#1%pnvGCQhmPHZ%~_-BUQ5A_H8LH=JQ5G-T0lKWB$~6#Uh>o48S6hk@f?Q(P-RDZNlX`(2WQG)qST$GGOlux<vQnkZt1N-Oon?SdmAEmH3VilFMT+B~?;W|>R6>2)=r7<8k4W;6o7>KJc26`V1LUP)%rjIw5Tmo!)8U@mD3ED=QIDCm4s#J^=rNgN{*cn*5p-kAUrZnF?Uj}f^;hdeQRFm$S4H6l(rHj1(aB|-)OdXIE-UB@2UjeG0U!Tq+C(KG}XK#;h@h;im2u~%%28i0!jc+3#SV+^hw9i5Jqr)(gGvp`GriUAPZ)BAoRtl&;oPERryiY{475}liUQ(|~kaz#pF;LXq)A)3A#_4b5PhLBRP%>M1mwoK~5xS<Xy!e00Z*84wBy<ufU`>nWBxlNdup2EcvmC97H>oM27o$=p#ekuhTQQjGsc%pojGo^fsH794HKX4n1?-PS>`azoIW5s#{2fHLcA;9mMoc@CWR3C14iV{B4Fw+dDg^I@h1Trr3?+<Kj&<`x6`#0^RmE3acEKuwM3avkTDMq0I7<JED8RYOHfSJq6(SMCt1kU+uwLF#YIQc7>Bl=&7+vEk!2eJh3f4%4!slracSdRz}ZMBB}!8P3rbYpl%1*e8ON{Qan8biVJ30A_Fr!80Z8K-aIds)&lv}{_nzFFX#nenre(N9<S`oZFK%K#{|?lT_-fzJ*akDm+RKjyiRl;@pxW-w@AJ(NA7(D%G!+q>#OnA@~-$wG1=VAZd;kQ!m*G)GBt)4?+CTFMI%Ws%WE4@?g==(Gukh{SH}C<zR{RC)f#HTg0V-1C*8X!@Qcx0$rpo!1x4vsLb<Yo1akY-v~`Gb7P_)w*&g^_J_~07#VWo=K#6yDtYO&~~-J?P^nEvaBT!VRjfAev@hsw0g`52B<~ieqJM@?YMZVK*&Z|X6dhw#Qn7ugefcV|15uc<5F-C2>YWTc=Dy9>a39%La+`73O&u);-bKL9^R?dTFCCc2h|anut0-Lf%0nu!-TWW89s(^RH;&hR(X<1{?hLN^AfcKM%zHOV&z;tXQBlxVqEBziAcFOXFwY){qs*IH7ZP=iY0r1N(2CePSwOAT8xOs6;RQPL6H5(9Ttdv1emC13#AOKMb`YoC{ZKN+xIw^7ym&gVwO&J-d!lhIGpwFrHVG8_57#Q1&WAAM6=jUTe|@@6cHR9A%gKCp(e8$TxSMj4o~*N9c<`y^rSSK(7<N=n=zD3&2^#a0!nu2QY6v3X`ChZ!qrHL$-7rd9rzoyZfG>1zn0E>NhJuJ8>07L!JFBPJWH+p{E6nDey8#cl|U&cgyeS$G;{+B9q}?p@Jxu*0W6LlR|oi%MwN@Vn!-y*@;3(TK`V{40A9%mGBWXip|z3vS8a?{Md=oSor#A@DP>A2MSi){-bR+lVFsRe*op?)0xknj1CoW#n8(;ORCVRes!a3aLCY}B&PUsjTvV`-k&z*3s-3=NXr4sZgCGCKecqT$W#1Z`dOPmmevhlKU$XRkd9J!yz5%7_#de-y>cKicU$&}SHpv?+(U=gQX*qX_(i(${5248n%?>(J45nDjIDWP&qtWArtqx(69oxZ`&&h5snYZ7*Y!UuzuN!Z>_f1CEzWg3Kdpx^r%}or0fv!kZM{aVSsoC*5=v;L7?<^m5sOt`+jJuIlzJ$)%BL#Ms8sTgB-maXWfMEomUH<b%eG=|_?%zGgt_}Y=ciu3<V&amK(JDM}9Op5D(eAH@ZBC+Qk!V_*FfKlOZES4R<0Wa{l9l}8GCP#dNeg~ys{n#ZE{sN0)iNg`Wtb3yi;fBoGBQ*xE)1SXkl?A1_<*F*obv-_&WmP31dtC8Iv9}$AQOT?bR^YGOEcLywL`IYY(=M>gO&Tp>8J++1rKDS)?(0r0S1c<HqXUg@uMzFDEUqA;%A!gF>f;mrn!0hKe`e3Y#!Ucc5jTW7cYccb?!cdk**^Q?K^kRpJv}X>!@3j{C?!$m&gC_mW|u?+*n5YVpEAk;u@)<LjQ~Jxnt-0xt-eT#u0Sc{O10*_Q=cLct`uM4P$(8U;10P-24&hHp_M2A)t;Zp+3v#?&<e)Z`mI|c9#A=z9+Z)t$PvjhE{Sr^^Pv;wsY6+IrtuY8QJ~4^ZGsw^E*R-UCI2<BYSlBHb&_jWXKN65RC^y=6(O|y`Pg0|Lt=QKD)b&&!0va<#)e@?%G>>{W-|)SYdqV%pM<Hb}kn>$?jq=M#k5bE4Rg#9e>+nZnwU=4k3)X5Vjjpe;8r+_It?D0~(ne-MM+c$Gsfb+;Rtx)WJG>9VQrY^NZ`f-TEcRwsYsl6d@s-pJhkqmMtgv;6LwX*Ky$t(NyNtc~J^6K}0~5N|;KRN*V|Qxo8BMkj@0hUG@oj!`Vo9?~uXbK_{Xj($Tc+00{wgJ{Znb*+@w6sDw5g70`qV4oGzAjgJlmhsI;m`B12!fL!TtCRkK}FilW&z+^;TyOmB8+GJQn9UzekhX;-hkWa_bQR#4CC{#EgPKASW(qqHX(YSy_8I1(YN8{naj)wcsR6H;on-7rY!=ZyhWRu~su|N>{v}JfnP$lyoEZxl-3<x_4497<@waEh<PzM`u6B85LATdo$P?Kx!F-apE;+4^;Zh_ri#|-dRb<}fyy~hsP)DH(Bs&2#=0?bjjpE@Q<7%e$xmAF5By>MeooOS^2vj6BNXA4{Fq>*KWBeHO_WJrIB+re;azs3lgd3|B;%D1i0m${#emvnE{{YCYjXe_DE+I^m7cJZ;oD1qn_e(z~yiAD5A$FK;Yk;;&zC`A5Gibhvjt(jGHw&n)r!kz^8ZTE|<SztfOW|f?Z$MsZTq5uQB89K-1?eCA?`tYOl?>(qWv2a;3dq)IbQsG>Du(>-QkK~2z72}FE1JZEU_W>Q{%5}aUpRH+XK=VpW@^&BgHG#N`0JqDk?_EM(===QjHMf6!Bvhkwc7;+TF@S>%fy6Q-t=>A<C4_UYq<Ti0fo((h?^XA`MAAn#g3r3&>&{T6gvyt`bE|tZ1H~l4WHD8kHcZo`L89C0kM+63qtCLQ#o&9D8XbCDC-p*Uqj1?e5zohmt+e^5ZZ;XzX2X$~<RpoLT4;n;fuVtW4Oo*zA&OyMpilvVgg^9uKrulfAps#mHzpd!4pk~Jg#2HOlAPq;iF1*c;%WUGw^7{mF;*!C-0D@7B|+3~?`}^18)d?jNzotV_L7<XwaV)K>5U;^YZ;93d-bC%2n}x5d+|w0f`VX|1~plliN<O)3<ejIqVd$!n39A|3#J7Y%!{(7BpLLo8;osQFegZEA|k?0iwaRxgfQU6oLjldQgNdss;XSoL&^8UYGK|c8;vwKr={|-0jXl!x9x(Ih4J>nc*d1AE0*EdWLU*-7Dlths?faX2czLLGkDuvj=s=36YpB<Y%(mE7Z=sZG!g?f4(*VbZaNswMPC_vp*xrVT#S+z`jhfsI!BKywL^UH@vq$F?-yhLO8M6D+m(3ky?X?^j|Sv<=R8eFyqDOx@WD>BZ%250?0pG$KJo8gL+}WfBFQU8A^djRI(l6?YEc*MGuuZybJSs#$#K!zN9Tf)9KOcyLCA1r<Q<vPr~n#p@ROyte2;Bmj29v_SeRU2><FL#gBs9w`51CX2VY~j+b#J$mfXH&_^-L<>5*b==jfykR?=7^>1agyuu-pLxa`uKTZg2tE4%T#sIDFKk<mI{58J%WcN>8|o)s80Aa$xg2}LkP$S_S579uoAOchKQDkrhX&S`LC61cpn!vz#)#zaIulk~apOuv@DIdQULA15w+Bo-vrEd(gcA~E3<GDc9WlVFeFrr_wXQ9`N-6G)80PBz+gsOLH8#o=r&GD=J;OVejE4-Ca=5t@hQca^<4lg$s^WEfn0kSxjW_4U|d8`QnKPs~L)Q7$$N=70?m(}U>(>4F46e1u5>D#-xvg%tsbsM5f>{n)@Czs59kYBo}}aYLb4N%S8=F^~ZX13)_i#$2q}#ok3hTn!pHw--w~fHXxONp-@+GJN)8CmCNijf$PLlcpgt3k>6-T49$8M^Qn7g~S9O0`N2ld7N7?h6D@~Fie1eP>F>JAk1BBUZ{{wgok6JEGbLGnTSMI2q%OyDIps~l%<i;fDkDaLHRQ~_P^Z@%606qr~P(zjv3RIt&k@`o|u%ZU-$W<Fi7XJA&|@L*mEf#V=(T!+)<SV2O08<a-F;!gAXBK*OE$1CH5M=-AsHCAd{)gnK?5cb4t=a3uS3#i&Y?0WDG7;wKp!yFbxRz2dCYLDiW9klMtW)Oh>948i@r2fVl`7<=C)H+PQE|@W5m^9UJYyT$r@uf{9?#iie6o-~%6>3w$60sH4fOgB~4Gh)Cr*jtxlV!qMSWR8&-e0c~JDFr13T#%4TpU^ti#2{<YhK%EH`P_O}lb#O6!Dxy%u1Fw5DoPr1<4G=^Cp~J%ilnL2XDjw0t=7Q+L05lkn1Qar8I2*5UbT$^xg+hkslDTvTC_)Rx*nt6kMsx{D`LRGq{ow<3eVDvBG3IGe8xHQ`aH&`Yl2@&=sO5?Bj5z9%-aiLlwrdxmyY2Y>9h(_S_q$P7f7!Lux|kpfZS<mw28|$MWT%NS5s^umA@c3E*FF>`QRantvCE?$kf#HpI-QoJNu8=k2dDM5C3wAxIrXl9160l@LQ>91D*FbNQ7T~)wiLu$G`(m>GBh4hW`e51f%AWhWU=h>N-w+l>+f~eP%`_6N^WOn@{sMlQKPesB#}&R*|BGGCWT@<EtnSQMq%ZRsgSp=CsX9@@lsPnqHx7wKU%3Q?e|>0wUoO}L`2wH@imHw?IjXIwMo0)Hu&ISW=83^=^-)0Sm;t`!>Efn+0#}1*l=H#`X#X!m->}hMKKm(Zsu!yQL6LO4G>D8>*9-P1A!jD3A;oXYcaUEIEaWeq`3&<2q}eX#dI4xhwB`rbNn&bOrw)H-yXMr&7;$8+agnca@l+Bs1JIqM@JvqHH2}UdkFPkdjm;K83!~)=8tQE(mTh|;~}X#d{62FH{m24yfE4Ux@G<bw|BQ4^FH|JXRjcTf-VuA9XxoLHXn(y4;zen%N|TU9>%YaQ<<>LwkVS>rqJApg%oZm#GXTvPSrW732mtm>OaoNwVD2VxS<ARP+B%R5@i<DgfvabVop^Hz3?y)Xrz*4vdWaEJ~Kv9KGW&tQ{f06wMNRcl=)YTIb#&NI7sZJ6*E|tO6D)!&WSDC@NYR(uHEa3Q6H7DqluUomC^4eQI>*GK$OmFQdzSC=_vo;=hCU>tWcfmMW_syO~vxNple<;WKu%Z!KeS4J%w=yalHXi(>+{9!Az(S?QqnZ6b0#=JV;emMJrcq-9R9Tq&1M|F{MpPvp^tFW1L1+)J5?*p`7+t6;??{cddBMONH`Klh4EK#{}uPq%4W5qzn*~gFcmkaZt(zH$pkRBC5_Nqa3QbI3vnoB8#MQjZ}K+_TosHIL)1wj+|rBCq?PxnIn&cDG5VKFCE9n<6@yxQI_<S)q%}&v!X8cZ6SW&UaG4zRbo`8!KlRd2s)bq0001!PyiSpC=^M=;b1fv1zDQu2PA?>6bw)$<UlE)hlmWaj57=r0T}=S06-7`_OSsEDCRe`(Qjp&-!dS_lErQ(Xw=w43;8;!g-M`@3CLc}s9+fq>Aj~-I0`I5(D`?hB^aN8GsFwps}Q?POj8TyI8Q#e?Y6lzE!y*-pE6{)vxig;wH@2Hfg}crH<C-_V6T9zMCRrCr)CKXwyT_Dgk8et$v>va+X9{=(|z#l+6_PJh1&y*`>FWD;L-p}A&;SWY$$D!zLruAc;RVB`i?SBz=EL2{|9VN`{em)GiDpFmVAzGzbyGxR+nlQ7@GgQr8HaH6L}u|H!j_KV?~)h1LtH=+-y-->b2#|n@bOXrE^R+bTOkT3j6ix5`JY^i<0X1(tIDEo%v(X{dS#98)p8jq`>ByE>`W8Yg0XKG4m_Pj{&0<6Mrgs2Ivk$a*`us|FhHdr=BE+1$B%CNFUQB@U6CPEurV;i82MUWr6jloXA!(Pu6DDE};BkuLYw9i|1-lZolV=NJm=2-rL-bZa(N?XK}8}=F494LA2TY7p1D#XnExaAq{MV850an_~iza(N84Rd4MAaNc`}QzZh$Y1?45Pa#U&1mEOUu9N42+e=Edm0Tkf!&M}-4v!2Io2|jdh@0CoR(-4V7Y>1gq{Rk;sE633YVPKtFhMQ7!EWwU0Cbc!SAn+xs>zEv(54x@{C?pk>-Hj4vd-9rW+&JMsGG65@E~&C?Um7O-wx#f<YYt;2=>HiE1E_UU5`t3~wuq_=!y$p-%#m)5(ylX4^Gjmy3Yqz(`!F&0`}^1l7-<$5iln(<ok~M&h-3P`(oYlk$1rHTh}3N+mEt(kLiG5KrBFP9;uqL|_Kg;*4^NlUQN@F2G#3>8VHCOubZe1{pqe6b&~^G~Ql5m(MlW28{=-Z^<<WG$070MlJE^OQ?wWZIG2GB5di*twmKv6sid%mG(3e{DbuIHu48zsPBD+84*3X6I22NM?8SpKawCQ;L;46V;a(g=A39z1ne^+mIqW-@ojf}VBHSBHJ%OdWps-IrV$8cT24@N`3!BKL<0JxCwGdTbW9fT*R<7{q&AccEqxEdJZkA}7ae?t6v-V7J?g1q?^@=)UVNTaq*^4Gj=+R+$yxB*C&_TS@~SSD@q&7@;uy&wveSp9tMk<RcctJyW}?tN{vz#S95*fE|1NCDh3zK=s04r?8rYa#w+;$B*r<p*NU`R&iogK$H?U=Z$!7+NF4BRk{W_V)2RB=AOC?v_>pE)(wIZNkm9ky%X^LJWMk<#wp!FFOhUS|#a{cDTd3Q~s~>|A^b(4smDeWbLkhAaBIX1sRcuU!t<SQPMHku=;sqpp$(=^^<9qjFw-MQKnD5#KO6%utdg8UwxhGhi>_`2Yyj2L!bf6Q8|aM$~o$Gs(&H!;m(AZL27CVEa74*2NIL2OAEoY?WO7VtAz+mpTUpa3--B4;nOrRhf_;G&v7rzSB7TmoQ=js-`_ob<U2gTC*3>xL9=^$t|x@9ehv3HAH<XsG$O+JBh$Y}Zk-y<L#gzCp%XnbU1x*3S8o7)YU6Db{^|mcY%K7~anW4Z?-hnR24f8utIQVPTH8=ea}KNozAo08=y2~qkV$y8!SG6ak`T{Q0_}Fy&`iC-0S2-Fn&-FWIP1O{2R_D2;H7ynpE!f)O@?u5*G}ZRh@3<okm3$E`|J#y3Ez)!rt?F~j}#6<OK1@&NJy5g@^ug09rmNAmu2L|JSp|!&ufi)|A;H>NyT+5D{n;~gU@k*I%m4Y_TAl9s)5&r-C_yDM*a7$6Xm9)hf9q@azm?iJ4dTES*@5nH<pJcy|tL%^y?vDKR&uPA(n*VQ!Yc*Xq9G{dWI@pf(iovspe#?#6Jmppd?=HC2gLp#PD`FY8GfrxtVE@X2mgyzws9?F-eanY~Gq&p%_f?|MQh|o7M7}lv{8{h|Cm~3C;`vbHTr_Via#A>LwNbjm?@F?XG}1eC2cuFh9%@x&K;-sLu>CB)KL{0cAtzR~=d|hr|~%TMQU(v#j}Y=a`Pqn*3cIP*8<-Lo5>uTg9j|Z`7KIC7WmmC4xo}$Z9gK=-N`w-n6BibKEY2rb1I$qb+56cjO=B#PHzP%E!$`cVscb>gH^Q1VrJkI<r`F<jmQdD&?x^SDT8r7h8czm@_=k&746RH@1?}YJZ`$mK`4dZ?xjkohSVWeVI*xwh87QhRt1DCeT`iM$UpOkxjS)48STV+VeL5+hEyj@hIzwDrQKLK|O23(`BW@uF!Bh{a3IjzS<l{^Y5BB!a`&BJatqq{*P4J^bg-dzaBVil{iMa;fFsK^|3Q*k1>(Lm~psKoLkG~Mv>OhF^!^?K!tXrZVYk;+&OYa&N6(X0^SsxKf;l`QfJ`JTomj#Wo?u~@0~GJQ;J3{juKkqsMSPuj<p65tQS4IEsrd0c2zz)jt+vnL)C(uEtFWyN2pQpW<+(0jSmQB0J}yxDslqFKO*QTWW|YrQtM(xmSw|Du+vYzFKuPkd_vz~l^V|hjNhyPGoP5;W9ZU^?t!#Hq8plzPH35Gjm`j$I8?TuMPACR?~C>3J11RFSU9?PEaB^0+SH+Z^4kP^hz(K%R#M2di<%K+kSRMg#Xmm0Xj1!hn111LLhuvxh`i$b1LslP1!_?gx$|&3<2AT$1Z4Prl17{ho_Y)(JA5S!+Z9t>36Uz4R+6@U5BgJ$(sKWe_!VEOu31<r&MrM8cozf}O1*WCr24I+P)e+T*1_N}Xn(Sy;TU?OB*a+JzT$E$b{*{^D;7=8alPuWmDM6_D`PDeD0#~<Kdj?j&hpOyRmBwoE)?xo-fiL_5FyCvIy@HRJQB|;M?9wAK@33txb7YcM0_9_;paN86wH~YCPO?{<S}#7(=(|la=--)qV(E`!hYf0$rn`TjJ)HhqmTSQFIJ@TO5#p>y?0|&Fst(ZaoLYB$%2`52W54dkNKf~aMe0qF9<WrykmJt9vxC$EZxD)E=5;h$U_WJj4F7DKWm}?Bvq#yzq3DVl!H(l?qLli74D0sNQ&&Fg9kIUG7<U#FJ>28Gx#WH;=JHQ$ko2dqT$@K8%TLW7z^>^twL_9hV#YQS2w|;(MZSq6_=Eh*ai0ty#>NF7vcvpyzqN;^{Ed_nK&VL{ETd=9><OM{<CJ-y$VL;Nel+!$Sy+-ZYsaON%De{twtoF$bM2(5w=*o6+%-z6<(=1NRINKye$*wd4(y!1?Ph}bEpMIfMrms5T2buKkf0)d7F?I%ViusWv_r)8WBBDQ*=t#ATlGJsxRG5eNwr~{{2xLjmv0wGjo8)|NGa+>^v(;2+&AMcWCY01JK5tMElseg-@osv`O04g?}aUFN)il3+~>t(dh05%aUwwJ{IbyKgM~qA+v#_d4^1o#1g9vo>uAcdH1AviAL5fC&}FSrn!tnE+OEczen4-O!Bf*6rk(ywW|>mbrg1{nEe-~QVKr#n;+RJ6701iL14~#>;^V$fJ0({0C{wrn3GwC5EkB_31Gac0n{2TK9FXqIL?vWfFyI*20cML=o^dyLI4JB0EE!wM~5N%2Pxyqlx>+Jf|PD$!Jf)t<^F@ZTE{z&s=LsS+MwL3K$PIs8l6Y7U>&lf-tf_!Pv;Dc6Mpe}f2H6(d@za>JVjiU)n2fC84h|<JpDp>!q|EB1r7+?V@i*@BM<BSY<^pLLhTcUj`@_t>bfzlWipBA=%C=T1#W6**5ggCf~JNb2v;o@wvCHc!Ksfe3u5L=+Kgc)cxOv=VF$I4lsr`j-+kJRHj!>EShZcJrFv?d$I}q9VPZ}dfP$;HN6s9Hu`dn4@XsTFJgk+;TZ@0-`dI*56c%-DQh37L^Y)mA=-YsePojik&&`#4m%6yA4|`H}B<J}=_1=Gx_qnRdhq;==3gWg`OimL1)oXP*|Ij>K<6l~RWm!iyq(+l8h36YHXgpTzv}I4hw=YnX=e>U~7)Cy@VEELJy1nbsuxv(hw<$*ZPC%7p0q)HQB&1lu%gXLvrgF6k%Rzi)JshXP*KgE%73llX0cOPH@YldX$2~O(r9^eDI!nlw6#xy@6G4_mN)eqAF*9{5A{=sBTXZTeO=qDq4CATjMuMcAlSOhV+bm$q%F7Tnx_Hp}Tk{|8ED8kI#fuF-1E)?B9o|S4?a{;?b^<@0$3TxXw4FNt2e9qh$CmO=-#}`!aFx`P^!0)qb*{v2t0A8VShd;O$T+X}0>N?c(k+OymO0o;z$hD-pIt5N@$sVr{4NFg@@+4*660Q+7%%Sdwnwbi!tHFe6^*o(xY@-<WP6L^kbad4bAESHq`qn{r;?Ci(doh8cO5aPk?#2r*48B3s*!I?kUqAyg=LW;OknknEcqCW6-x0|+(+^|nPd?=JjtmsAMmPOB%hxX^|I)=-ZcFAM?t6eAsveEtn4ibu{|ljwb(Nsj2K+L1RoLsTa*K=ksRT&cCM`e%{d^O1&}#UN4Q0y0bD32nx{pKj(jDfcn|8$b($iZJ(mHJuPnFNAwHeF6o$XX_eza<L_VAX;>^t#gmj*K%}dqetMh0Y8|pxUeqkvVl~+?`nC88aCsw2~{WoFj7KZgynMoZ$&rHqP=`eO5*7*9;t-`q)Uz3685e;X9f90AG*0m%OTl`82{NHWc@KTmw&$_FuzVn0mw5QV88eQApll)C8#5o5OCIN!in}jkV|E>CzZDgmFv-uGk$?c*Bg!2AfmNWbjTF}BS`6IiN5)YcDrUFS37%H^^Ko(*W3=)>B$&q=LyR!()$}O}5dw4C{&tXz5$iN0qUrlEk7Ivm_l*=xcA6-rRDKZEE2pLlQMSvE%S-30}F7MyNWt=AhVF9)Xj?n4gfzEtMP=)>dxiSIH@$^-2rR2Bvcz;*UYKR73TTmRQuUO)f6QQ}1Hl9ddDn+jJ@~`M?l*&9@p&w6D{lRbE1$g#f(n8b2`Z6=`Fau>KIXx`fwz%EW^%dJ&;_p;RxGq(kCzkTWrS~b0wP$rnH^PHXUy!pRwSXB)tr7n%V5<@+2y0%zz&~I}6YYk=|IDX9Rm@iB>2Jc)O7K(#HsrWwvDNaKB7rC&5seK9pu^v>yg$}4H00$yPU_zYWjdXKxPJlp_79UFY-^cX>xi790eA*iQRgo4fL;Jw#S7iV^f_{nE&2_K>su1=r<bB@FWBn9&E*vLB<-X9o@SN{R7kA2xo@fSwE5=5O4KW6=_V=PjdCC6_36PPKv$MXbhzf&tiP33k#1Tg(NN%0_Vxdu6*Logp=Yq4TJwFRrIgetx$38A$FX@V93`vtU{oc`G}o|xQG_}r1AN)D|Hzl4_EWm?Y5Dq}7Dw&$iZHh^R@fZ$`B7~qxA^iL0b=&*c)jDBi@X_>7>~3Na?5T0an7#`A%p_*jF|%!>dZ@U(f<6i>LyF}4Dw4!QP5kfx)sv{LLvO-TXXFEPTANmWO_2hEQR$Pv@gd*U(1_~ctWxycdW*vbc$i)0HmsWK<2e9D&gS~S*VLskOg&I%mswPF@b+A9l2&Srr3W$`%IG_n44d=B!dzgcq!WK$b2CBE^|)|u=XV&7eHqh;cG#@7r&%m$*)@*FGI}F#v6Q0bwok+fl~ei)c_;yZN;GNF?so`fk49#p&y(tM?eBZ167Lm+2WIrwA}V#pyRAC@vtG+0SPga^8q6Pw{x_64Hk%eBGy0dlOq)#$CZ$Gf>5e`a!1>fYPR6d5KId))hB-v+$T@^xg{SNeK$pPPJs*3>*%FpxWt?JFnEb2m5PX17{yu7iDk`f==n`<deG)=^)kVQ0xUVezAGuMDU0cQ>A~(7!+**25O2DzDr+$HUFH>nj;d076ym-QJe%q|A|Xf`Tnh(beI2eNMCFuWb@%@6u5Yo+{7m%2yHhsaz4D6Hri}2D(?3b<0GjOS24gyJj#4)I>GP~_uVT1Uo6EA<dWvyq|04utd~dC8c+=eAvcBOb2>ydVz=V7xg5X;X(&yT|VV4PE99O$HnY@bj)A4GgrMQ-j4k*W!9&0tb?sA-70<hP7ss)W|ov$z`)cCVil@u{rSt`)IdUxp}X=aDs#{#be0_=x?fnMq2N2iP8i{jMic%{A)1d6Kepx2_>L7+y+)#!`7#T8_9TIlZ+@-sdRO>EzZjGskUI4>L9D$6pf!YKU><U4)h2UXtnOe4{1ko$|TgN-5D>gP~shtf^Y5$VVrG1#<vz)v)l=!bSOgT$;5)3s7R4%<W=bD*KGOQwc2Hs5~D!^e7KnJY=hV*G0gM*d-NbC~OLHSY-?a;rMs(9lo{P71RH>3#fE{R)S2^`==!c?tKYag30^FuFw(=5{HXpahvjv~;pgHlGeFf2fJY(5ZkD(yWFruTwV<U+?R|xrB?kz-^Bq32O31jjr*`qOsmDB~nQ5Ru4wueLK4w-w+H(WQxce#Zjl6Kncq~R^(Mf&4AC)3En_XhGi_v9q<rQnG=V+edp62DELcK$0jMFB|s*drW|oe(hK@s^1^84SKJhS=WC;S`$poqS#=~4R{@wiEfjDRh(P}6ZzO$m<3`J0@0b`znc{s{{Zh@&)Q)w{fv6L_3ayaudT_3eUcq1t>oC$bTHFWm20?exlBZ!gKn)OnqM`+zVpCI=mQh8ujk7yeQWIZLd&V)WR-%&W-4mNBTjqn)m1%J&7n-KTyGX>7Vd$32$|dhpOnR-mWy!=;T-`cA5mp3>Bn8!-ee~x@^avw1gabH;e5l73!~dLM8dLKcS2q|E9**gh6*_WK8;5(!nW8s+PN&^$WJezTS3K7`L-Lu}x&N!b<%=J3SOAm;Qhd|Y7r)TH>7s0?5%MGH1EuG7;`fCKU5|NJVQDrC<vu16^*tdyLG8aER(l7j@Am%L|Hqo02R4(1g_fT!Xb2(j{k)VL!N|-6*j8>@rPR@C?JymyoXPZxtqi`vF895R@oVXrLE+4ud^pgga=GJgR`(wKeXwo8h#rWE)N->oB$6Xj7IgE6;3P8)ktqUif1}YuR&&&}LVgg*+*-{7^{_QWxHVK8R?|fcpyLIU#n-duQKh`>GGyN^A~!6Rs~W<{hsZ3^JQm40I^{rFkg5P8gsw)Gt3ZV8!>N7HpzCI)PKZjY8uGUH8;j@_7M6VDCV<V22%XAZgSf&!i1$&q<H;hf+t5Zq0BiNg(@DO`zy+UY1*vuX5RjSx1V&rTP7bbHOp6W{WduQELX$U_(Eunh$WDG@9&dX5a&p)SD<G{xiGSRWD*k6|IvjFk(Z?)zt&j7)$UpH!C*H<lV6N%UKW=f%qLM$i+lYqa9Jh2@bGqhc$%ocl9Zfn0R7V?t)^lN4mSgqze124Dqh;#@f|0ubP4H?;1k)z20=YB<GI4sqHd(on4NSidoiJZXZ(agdeoFy189^a=^&B$=vi<bHzl@xaB-A;WeU?p&HCQ?@Mg>PI2Ppwj2B3r>7I*-l-_UpXs}5*b2ZcEa$X~a#SVo+jcAnj4SF#m5miDErYn|Z3dqu~82Z;yfJDnhCYETprP3ag;gXM#Td@Y!}_;#)6g_XdV!S();PNBv6d$)lB^Gwhs;%ZZ%5DM8Pq??vt^(g99l?V4;Wtr)#*1zcC990MH2@aeIhuX>yU=-tDQZatf+e};rf#8XmmIs+<SQ4e&Wt&dlQmYhjZ@Ts6_%vu=UhYTG(tEPqH_tk72MJI7_u8nkK8yCp7(PiWE0}E$OK<7FJ`$~?wnjJMc@7~0s10*XQgCxdzw8W!6$YkMS`s&xgQ}@KSiluIL%gsO6=}-a<*3~oa!JwdLS^L;22E{6NzMU~A~bytP`$q^A;IS{5pxM$8*yX((TL$AS3Th>#_h}pJ_Qy6viOR3t8b)Ym#g2KCwVhxc#qvFaD_1herWmUyCEs!GzpKAJ*RBzfcXa|fGGtdu#6Zc3}U^8s$wYg0fMu6sKo3N=nKZrn64I^aWmmMawoJHhnMQ6@tC9+%0(11|6L^@Sa6^$(wRLCA|};V>Xh7R#|ofI5^9=}Na;vo6_z-6ZJ0bxLvkiDjCE#bJ_B!}Vizk(%0M6%Rsoayn6D~PO+ykhcpX6b&F&|_73Pa*WfKQp_bYI}O94X#7YVayLBUuSk$(z<-}D$p_cKgC{BoA>bS@0E6}{e5lpnSE8-8rW+oWP#ZhFT6UDKUR3q+*)XN@=dpAM}Ss=3>QZYtH&va<)d+#b&rg55>nQx|Tvb{RPk{W?463R2_(urc=nG7mG~J~b`^kDs$|s7B`vw}5*m834c?siIjhbG82k?jwSn&u}VU(Z=q@T>ixpy4Dg;nf2ag+-3*#C9dz>JBpcIE!GN>J|is>PToDsQYQ1~QG2fV+H;x;{tFooZ`vkqvTbzdvFB$Y?2hwG#YRw*AmV0$s2>ph2zpHOS?ektc{%12DnXLJn$!Ra$U2fl!jsemYns`32Wk)DjTIDRP8`O`tAF#Kq0zs2C&yaT+Z6uOtvz6HUWd-z-Fu4!N$clzZb;ODebPXB^JU$i)Ta=9V@(hw@OafWUMMd7d%M9!1YRB{-4#-(VrENpPzTjQe>;@*YbhYXF+#x5XYjI-S)AaG<Nibxj;9HmLByQW!%M$+Oi$i;d8C5SeMLt)7U{xKepJX)ZN0=-uzL#2R4yt`UI}lX5>@>`vG@jZ@r9JTz?y(&pSw65$QVN^0$mkDae1s}u`#SznO^qO2MHD`!jz~})KY_kC-*apA5?oJ@6GC4h^7&g?FkVR<a1RcrGiaG1*Mt~^w;sbVryFaO2$OOe<<eZZghF55h*_gJ(s(upZK<h7o20((9+6&k2;SZF5r_Y`a1NI(h6gQ8d4ThdaZV2lyFnQPvH>PHg*i$E8CnN0XJ!a<s1w+g2IJT^;*0ThHsy8ROyJ^m@OQb%J@>-f)eC!b4Ydv4uq>1Nn=!IlvAgaqC4Yqo%_OT6eD0dT4v;s%NlGk&V_a&=|Kmp5rWbn_!s1S<S7*8y`ON`G<Vi1X22u2=56JZV{`tR;QHlSGdakr<fN$7l6=8XylhFc{C3yt4ok4zskSFPY@@+oa3TY0S9S>U8)_K9NPMsyH~`V-Rf;<Ke+bf^4bDBtQl@xJkekGcDJ&Hl{Dx1OqUl)>><B8L%g1nXj_C7pZ3Snf%~SOGGN}!cpN&^a7*^mTg3ytP`07YQ_WHIAy-Z}x5TWay$U$yM&`Q#P34Wb!1{AY>IjuNfm@`#0rsYDA2-><W8C^XdCGNSk9$T6|8Mpeye?S9w#y~k#6M`jcnSylW04f-sfiE6$;t6s4gZbHwP_)OoLpS+B9R|IOngyI#qso%gRn~>)ry<<bwoD6XHEDG$G(+l(47G8VtWoPpUkyC1>A}54f@;uZu5xr>XP&zT7O<;&G`rjyu1_W3tZ9kZRo32R=dRDtIoy)2=V_E=9|w=5sSKuidJf+ees4{{P-AEC=HMCPWGCu%%q!Yv;I>U)4D_V(osD`HhERiY&7%&gg}`!Z>_0q5tZ2X_UuUAB?KLn+>ti#6LKoq{4jxoItF1?ha_OjcdIWdS4&H)v=e;}Gz`_S}DN1W8+6k{oe!7$(<tuOGgB!N~jFz{nYXuY3831<K<f(S7aran4jV^27LeAB0NDW6U0S{O~iwgxSAf@+Tm`?(!k0V^ytg12h-`}@vW2+1&+3&<I^etg$DZ0>}Gm~pOMYRI^x<r(Jrd?f?)%L0A)SsN7V3#cTa(@iXiX?&27)|;W)FcK}qKG9=H+HW0AyVT!ju49Z(1&xRO1^grcLCJ4h_rh_X{HyECQrB+Y=KppDKfDICuL?(HjPkVdXd7mJH8j~0+JMNC6Q(T>GRoXF3S#U?i|gcZH{T+x-p;(KoBE2SAD8rZV&kKgK_XX-7!e;%^;zk1DdUAWD-15o>i2kRhSHj>9Gq&L>?+C(_TxMzq6;B!=g<$+NWXq&2s3PkAJ=qu*%%N6c1LP3r3ZqhS4bcz<`pAQyrUCCal3@x?x(?+n*P`%+4}x=%d;zJv$BuHQIYhak)@IDI#eDjTb@$@&nr!IK*T!4pbW3Nye3QGYJ*=oYC#O!^8tJ`RH@7`#92~ltnmM+nw>Lr_CUf8sb;YB@`3tqt-eoo*SkoLkJ4Ovx=0X$*it+CK4`<y2wvB298O-<CW<Zq}Xl!l1O7)!oLZ>%`n+pO6XBk{f<O$S#p-zqHCu*sf^x91>{bs3gxG_m4S59kv~|#s9xE2i9WL99xA*bTthL-U1r}7H|4eCzRC;%&NO#yzjUYjRq}sFkU;v@jD-1{6;^_>xm?Wj-0`pC$B1p+x#2RrVrs*R<Uy0kSSXcnNsAcL5S&loz5%*Li0OWpS~)=rmB|`W6ZBv`-LFk&<?U%`_o-p8LXB^-a*;S!PI4VCLU(K;I5QB89{aE@RoRgdmG=q}v$-;8r)HqiE39+4v{u&+gFw;PSRAy`rcAOle|Tx+?rpA0$yFoMMLmuwFnC-d`$6pm0eScxs6<^l;w;}D50pPptXnXN@aaX&2~*kc+k?JoGbeN7tS9kJ%S(Q}3GBeqq;fj>Rd_w!doiTZiBQt67NPC@;vwDbxwx^bpbQOo4t2RX<m<n$4v1`@7xS#jFa1MxxWk<w=XN-4K{I?6blymR>4RXwd6pVe{6EE}{6^D^GK8`yNox~?khm77_#nM!SMIJIh=bgpt>m|<>)+i#U29>5c3SN~yl%|634)A+;~1}SR&uy$w}iAOCy2o;wLn_FJjt?)vNm3?VN+15C|01}+n4%f8408}K#H*Ou4v+`7=Gc4gsXB>n+<ZMZ7~R`U1_HbN-;%v6fe0*s@^T1vHb>@Zzx+5O`9Zw`N!fI=!=q;;=TvwEQ~||q1uKpiOc;6YeT7yCCJ8%s}mDqGYmo3&gy`C{Hr1+PwIkmw%Rco2pI*MKC|KMvWt13Vyh976T`gY8VWtQ;)*#s?g38HTTc}Rq!jdQ`>u~_xeI0?8S#N&laG3dxVfyhbzwtw$6b&4A&n%#hV!5cs#mmju?QONH+tM)oRQx(+M?jRejNs{V6RIRWEVgUrR38~aa9cE{VdjV`JmQTwImKRi>@?bqQr)X#RmmUwpkcxdx_#I$Y~CiP1O}Fb2Uz5R<b)!BJYTG5tb*<p~S7V(C2hk*>?hdkG+ZJSvT4Zj0Bj8S29;AfaIi_0ho?|I@fdZ`QunyN%a?tfJ+^;iQo&2B?85r`9+fX5IdA_+O}jTdnP9T==e-Q>Piis7rQ!Lf0lX9!KMZ;Tq3&}cZY&f4dODp*)ROpRrEt5y`U<Tq<ngk(MEvw;t5O!8_~qT3TDO3D}>f0$t#l*0zb!AH7Z!}jE@YFjy&K$zoX>%w#YM2GHbhJDN3&U@az1jfwM-=koo*Iqxg8j@$-|C-4L!}X?V)tHva>u0$T2x1-K{~sxF1}0z<pxhLUC2ypb@Mjm&KhVxv+E4I#>85@$S!vh`z>j8|%%2Q=?1$<q17QOf`{SUujN;Y{YuIggi9Y-T2;Q<dx=(Vws%s|Ufweb<ef5b(2K^>c8ZYoP+rtLofH`0xm+3xp@fyBp+r5aKvLB4_x?SCIkwFSjhvn1v=jlu%(Ov-!)p$;1j2=MVDH->|9_N{N-LdS%U!nEN2Ds!;%(I@aCM%c^k0u8Dgxs4h8QF4>Z+bP@qeJS$+fd~`z*0I8PG7VGlu95Zzg;~@NXDw3b%64l?WRTpye-8`vs*q1F);}*w4e6V(GST$m1lAfxQjy!v;#y@uGf&vj@H^Q1`lAQ=*HSFSZf;XF^Pmy-(?}I!8b`ngq>j|#SHwSvoG5ba1h6e9FR+vC=w=IXQ*QKJS-UycLeW}>p*xSZl|43F%$o0PXNDfEUC@P=E{=Tn1R%NgVxH4*?{plDqCE2N&P4ZONhZJON@u@VjF`Bwg<1GU}lNr916@W<5in_#ELeO%~)3dY{zS2u|O%VYsM;r_`%zL4JJ*B60Zm5r9>_EN)i7NGRV*k}(=GPpBU?2I_Y(ju}DY7b`BlrwI(1_Gvg=0Ts8_r2VoM1#Vp>sMIYFqT?uY0MpO6eF_*$!Pv?m26Ht!i>7?EKeT4dy6w^3o_}wUL-400N1S!%jV$9ffvY={wY<1M}|iqR=i+#^uo}S1$TH6V-CFj04{b0BAx-ssz(eD(sFjh`*Vzm#~{74!f{*R|u`r+X-KRsLvjwx?6#nAEtQWEw-(X*{S!SPKJ*kF{!nA6>G!3M6-T-K%5zlAsS--rIh_xiG6?I>!^_1Omo|gy6<30Mu>r^jbh##m>78s^S+WwMK_VKPmKv?@<X?F6v?qGa^E}=$rUw;$*~nj(2T$$yBzq7>N2O~G&E_Y13EM}3>eY1%BL8}(WoB5>|Tbw40>6Xg{TWLs@fq5dIz_Sn&EFtN`DP6g9N+7h!cV{-XZyBe0kL+ggVwpXDi8)dP|*|2)`5=iKVRc%_J^_>OA%=No7=%G<YVvd<x_R%1~U^qOx?z>Ml-+)kba(!7B9{+M`Orwc+o${ahEYvsr!PcT8miy0vTo;5z7|D0vP(aH_oBcz3c<39oViclmTYjNRC_gR9pz{iZXqX<Hi+X>KUzxdC>rgJjf6!Amc*iZrbe@>;rb+(<mjItfSv3v40HulR<JLkdt$po1csbF6N)P-&GSb@*yMfL?e%Od|(RduZ9lL_)_?6W5BZnhLG+7*QapIc=4RH$QU1jD=P>{{Gim4zmZi9H*MSQ-^@UXE@N!T{Ttr$?_WFhJy&Ld8;dc12xQi<;T%(f8NS*it7=?QLl5pib=5!Y^LAeamMseJnXUi7I2ze&onnHj0KC_a6mjpRAGAyftQ9zqaFl2tw3qs7A%XD0D|z)!JZNajBa1PC#TvRIIP%(Ig8AvuE5}GiiUVwhWtx!E|`wYNXCLK$AGB$Lq5%x?nYumXVa0L8X%3WpM^TG(pR>wXS+>y6O|3Pz%4_FoZ`-|xYZhX9Of(DITWRb#m|Tey@d|_KV}EmcpWV_XPdw<hznT20Nj8qRLy85D8s5#o#0wk^6f|(%iz*3$x4rBxj2`^*n1}v9Mpb!=p%Gv5){2HeJM4XX1LLIrL)Fb`VR2@X6S0N4ICVGdAa8@aC#C}cb>E9a9|)ftECwe47Xu@QoY0w=A}PNAisDmUX4UNB=m-}jlhBFXw^E{Hmzwjb%Zu-Aa~FTadokcXb3e^TjOtWaQ3-mHbXF#5S?id$uV{ib)HV<lF~dInt}4hoToW__g~dry5BBcp$79d7vX6Nt!{+*9>qqepaMZ6#sp1FH=#6e%q@*Do`{C0k4P-ye~Qw8Kt-OTR1n|AvmjcH2=%u88O0MDm(*PR`yr12!YY?$z8Z@$AafrA7+)o<6{3%k_#JBj)#P9owrXHQG<=AJZz$F<Je<KTrDQPji@Hvh**h^#0?1_-cvKlhTVXwwNRo@WLgC|jzuEFOkN5BP%tDGPvL!I!;9XkckR@TZTcQ(3OuO3PkQIbVqtTNM4!vo5V{fq=W0l&SSlvC2ubC&yZGOW_w_tk&JiP-kko@rPcdsRW4wk4Yyh(nT9>S~%;yGsuD(3HD9pGS?ZNa=q+Bn?yWFY|#$pyk*%l4G;jq5786iv2s&MGs3th~+W-nOcJa1$1+g?1_NqeKHf0UBo{H8QhltD-LC`af2LV8dH5Wl01@rbDTGEf8g%-lZ_GC%=Q_8;*%dU<t0Osu+pkr%}K=70{Y}BF4h{mh^`pR9<2v@MK)bzJ=5}4Wus9=H+J^VG8*J!Gvag0ynINQ6k(WQ`xu*LqTNAfB`99ptBT26jTvO+qXbN&5utmnWs*33N2hF(5I%d+1Y(vx8gVRSQ`0)*_!g1S)9+dkTr!Mee#r{C9V;$1%H6Qu+0Gt)#}x(AttpvIu#`w@w>lODm2e=!$<-?!Q<gmY4a$S+HCg}x&f+xa015T=6(rlm0R&LVV`wp?U<$s^&L(awg`;_Kvo2kNjuFs7$zF&&y=&G^um7p8omPP^Oy;?3*hBKLiWP?&H`X{NfSHTQqb&`*n(=%GrE8(UySNPc8~VtV58G)mTWI<9fi3{8(N5)J1LX!Cv$e!W>6&wm*p*s|Hf9?oZ2P`-4eE?m_9#sJ!bEOmS(4eWQ}8Xg}Pp__74~e1O0{ZhmOBFO^UYsh%Varjb*`*B^QyJX$WxSZcr-y3OWdItHcb8yZWGC=79JpeZXU(kAU8=ZIID`5mC2rWbOQ^))hJQNJ0?}{^A;UrYf5kqY=y|orzbfJQ~8CJ+=gzB^W1kJSl&BB#3wxt)y@={hW}iO@_i<ETac0F|ufShKf*waQ*yO(?9%6`ykT*Sa@nHNmwa-d2!?(&({=m%Y@uxSqb`91jlESNpCC%uG#FTSPp`PQ|0V?hPvgBzO+MqR(Ff|8JG%@MkZ7Vo)u#D2cEUV@%q*jW;wtBg5XQ}Q{;aH3s>(}%BU>VRg(vZU@~_I$xUR!N>*ryr**t!gkcRL_Jjj(o}e7lOT+`qP3Y%nLkHnVX=I7uBR+)4%~Od0%)qH$l)(OWrdGQIuf`U2GZ@2X^P#aFOX|U27Bp1ybHtQy<v}NWZ8Qyko`+2nRlf2rvhxl$2}H}lBV2LB_U?nZjoTVDBGQ^vCS~=k0k+ySF<GWQslw6QSt90&(lRI<mqB65j#i@RGU#67N=PVH`{`^DKSC%TgZmfNbs#XiB66Y<->W*c)7F(b=-A#=*LwcRRSgpa=uOX1i(RBv4LC}^Q4UW!WF?r`a!S-hg()Y0!v7jeDvVe9J54Q24lx<>(nS!#0zWU<o#M*UW1`r^DQZqhNVeh^>iTMzbXz>(4ds@&c{1+XILCIEId18i{0B^;6?AY2_DCf-&t+UtI@%s6Kr6OhYAWp|=q7p6Q9ysTOeSN83e19*Jv$Btk-Y`1p_f_>iOo4>jTQ#i4GSz|C#$w8_gopNF8P2^t!z(R9Id_`l?Dq972C><7pZnQi4+dVp8HO5=*!s1T=eHH2pxkcL9Xhy)wFq2wWDc{jbO;JAe!8S#U{ci#AmgqT_|(hH6W$Ic%DRK4Yiqp;44il+}8=E%hybwsXSKV;p!~B(VSRRso|HVtPgdY)R19z0|TtgW!m&{S0EAe5I*Jf98j$S;)SfUyIlijwd}o-Py@ljlSMd>r4zKc<kDT|*_TBpv=$$~g~agLn?(@L4lo~b(tEvc`UGw*i8c9vLlu9V7m5?U^lL8>z?Vo5$xW!<YZ%~qGam5Csh9m4B=%GIe?_@_5<`S@y|{scfeTnr^r77e1)_rJ6VDtb*Tgu%SPOf1s)CsMiSA|sW>v9)10@l4l8r8FFV1+}YR2QL7$v^x@IK!FAPES&M^-11&K#VAlQ4m-ftItozG~_l;WA4o)j9`k#MRno9(&w0goLugB-zRB*1T@iyNL8h?%TE&-X59RL);VQey%lsdoDQh?uZ{ujfE=lL|S0$)DU1h$3Ait2R?)k&+Z+z{21$Qr`0ATAWN3G9-v1Yc-{MH3>WI|;Bz8qt9n*nk_w6(J`cq_B@36=57#glMq_ST+Uh!l|1-KD<s*hG<AF<+9_VvTzb07$=YNVr11D?*_FV!ZJ~aEb`|*WdQLk*19M+*MNIpR<=;<cqQzR5Hq>$?4z=P3}cqGk8uxwo#b+@~(*HM%Wj=34j5v!{lg{KChIcu)m4=)sVy>isiXkh+`ln6Alp*0A<y3B#FU-c&ULj)Ru2(Cj$U!PBG3ktymqeZ71V2s!-5)beUwag)EL(J~X8w1vfwGqNdV-e;CyFhfI5zRDNR>Uw(cgKOB5f#Y{tQ^GKn6`ZUwHEnBjmAZK3RISkiu1j}e6k)h7M3;6{kXy*;Siq=0fwv+xr$T;jmeIle(Pe%P~ra+MveS^LY88>ap^_RVy#VR;eu*fvy8N8M5g6>E>Chx?x?np?N{3!NBxffK!XGEvj}`d!NlPk9F27)byJDsjYiMpUOUKMo1RQc#nX&vVjoh!L1lG`4PT+(okmH2gV%wqHQ*3*>5I{kq8J)Xy%~4>D*HiDqkzK`k!#u^Rh`MIX)ph?R@y99$_h$t2F;K|7m*m1tD;Pq8G0u0aW4t%Ta>kc;DW_tvg%eGS!v@;S>2Ew;;U7Z^bob~qo>Fpa;7JiyX;L_j0}E?4q89u8y!^H(#kT-1J!;ublN#aWXnYD7tFp#u3O+7Kn`~;PB8!1TkQ6i!5;6uMUz(capuO8fm=tF(>93W7-6Bu8JR2B|AF9phKhwIgf^{D4wR090kCw!(W8zlf&wOo$Zs**VIEfA1Db1u_CQH==NyA2sHG85KK(D<4T4d6j&e9h_;)OuD3_R`lmOKdKGHBOPKDBFj#d5=OQsQ7jZIhrpV3;W<5m!ox_#7Y$bfh=0C#2rTVYu**Wsx_cC_verNxFa9{BnDA8&EhxSLDIYNEF5U0HZ25r#c)z41GTv}mNYE^@*h^*3$m`byt*rez74oiBZy5tJRfRJfmsBrd8arx1DORkK0xReI~9F=R10aAD9}wQl3A>Ve&YRz^d?quq2|6Ps`{PO;8fB*Eg(kbe#!psNgAt}50W{TEZtW)HAm#`uKUTg*HsXc_ky3I9`ubR;hST&k>6jm8WD60KA1>Embwl#Hh`PQ0o~7wcO9ARw;{B0)++JG|C2W5HdbdH80O_RsawYQTt1i^ty+$AhPYU3v@$0s8`Y$HiEgEzY-frDUj4-~y7R4!FUi-6a8$WXRIvELaN4^*Z(62B^dE->0SpQ$jhfPiFNGz!85mQg^^viAnDb>|bXhsMlz0g}gJtSjv6(H|N)3qL5{V8VMX{^#Oyht$o8VV-n1SIL*Nbpos_rSywT10QMuMMPI>cM$~oO*&zkuf|%85xUAB}JU9~5h*xu&bQf|BZG_>;g9<(o{H<m5`+vq?+zn~ea@PZ0Fq2o1r9_!{IH9MGI@v=<21{scb5v?@fPW5xJ(#DvwxiKzdL_zEtHc^d9yE+kdolgzLc0SXlQ}}`-q%uRCae_f5G4f5FlqPQ{A%9v*5CkGahUgj3*rOsSaZFLN^|066=|`?#7Dd%S7qSx=&1#-Yh0DY)4Qz?mGr#t{-E|tYiYbpQ#C3pIE>6dO;U5BBL<UiLGMq|HmgzdXg}cK2nAW!msf-GSPp7VsGurS7m5G|=PmbBAxqjNLEAxmk6JzPP{G9lC=_`0K^BmPedSo2BlKiLdY4+Rs3W+;5wnM;ToY9cn_P=6rZ*|0YGh+?g3U#=l|GH`Hy}eSd>Z5d(;q1+GLvCWwhYJPNa!*)9FB>rFJB)Rfc&4JmjGO+My{4OI;$dFbznT3amGPAdJv7R^&H4IqbOE3uJA5@of5rCRFM2XL?xHQxl%N_1(QM<a$V6ctp53bk{C#rtOD~w=!D9aIH-WT-65e2sc6$GY7wry$vM|1+2LY|RK!R<+k|m28XNKmUO3DcXP{z`?clZ#Wsvw&7bYOCmZV&uLK@0M4y*zL+!N*DGs#l8*%P^-ofd`BI>t%R67atJc=cB<0wBBOD_b)x_dG$KU3F<?<s=mqCDS)@l8Xl}-v3XBd)kB#be%<);2bg8aVZLLZa%}BjzpnTQUy+8x8alddQ|S1k%>^F+$a73Xaoc!d>jDy2uKT04gez?u``90=Z2v1YXqHFN_3zk3~0g5pbN}2T0Pwb$e71#Jr|MRiFd0MKpk;c<u!RM-lM&cePA-F1LN0*50uVsB3e@9wp4ZOgd(m41Sf5wj8JC?!4Hk$r$*}mpHe@C)*u8~CYDW>1X<G1B?xb`yCU;#MG>|^Sshgz9&StgN&Zt*H66gA%Y}{+Zj|@}u3;!#!qoEO*Y_}vgp4wp2SZnxPlXnOP~6mwo76!!P|N_sLX4$0*b_jP1aY;VVoD>6mCL=;>xB$ufZ=^;=`-6TlH>^*x@45|XV}l3DVM{`_kp$mvJ~i1nFW{?d_&5iyOqhz*fe^ZWaRQY!%;H?NPIpGgx?kz_lj8zgeHcztu*UeJR>d|8bY+}*3xKPnShdQzb)&V1XNtZF0;~MWEOu;@%u{zp$h4dG=@&}2`UW8x(l*~Yl6~WO7STbUN*E>;QdaX2qj4&kKlNOmllea5I=t)LJ}ARmxTbrg}T~COnd_yxhFQQdq{-rfmnECXu`>HCL~nV8hIdvIQXG;@VI&(x`aFF@t}z4=x(OaBJ7H26X^e2oE`z2hH`8TB@P&Ep&a-*LoJkv$j`+wKWO|CCt`y9rYS2U`L}xVl18Jk+W-?5&X+@Z8Cz9%PMeYXUMlKK50p4|zUtGoXZrN0ak3y+cq4uxpny>3OAIMe_7bBNu**{ac!7Oyg)kxqm%HdJtEORDE#~k6T%fDE=Td|at={6uAZ9f`*60-m+s%!pC8ztDNn*IOJ|y%hX^_=fs_eebE*V=8^Hmr4oI2F`vrA`PV(P;zTu2PgkydgEqP8ADL(?)_zg*hnf?_yIN85=_(QF<ymB~$_-3wW9c_D&VcE+**+@s;uN>)5OCu2XIC=dX{n2r^s_lKF0ES9Ai2d^T0U{n(RYEG#FSzrCpUT}*i+l#dItZ<p7RGHq<2z?*DVfkj?Qu|TgjQDf4zs$(ZR!C-->_63sNSB~(*X(U&QNMu^aOJjF7N#C#a9IMAP3s=S*d!g`-iXvZq?8?rge_ORkyuqEjGcqNGoor@PpA+}YyfL1!)`C<BuGqoKKqm-D7+UrJHto?W3v&9geTT<#}w<W1|l8dc`{Z62~7m3!p4eW!^PZcD6kjXAC;p_AQ&-As3h+&95&hD>qOPh^lCtz4HFj;$NB!D;?6$fdYi^NqtdvAcI|Ne8$qxcz_to{V*yAWq4b8V05!q5H=KVg%F;73s-WU=%DxiE%lr@(3dd16&aI=FKuR3ukpyL`7tx!Dl%H4kcedF8p$v{sM<Du0V|T@?{@0w$!S()hD&J&JVUMw}NYokHifl4xp^rw<R2t7aQpfGn&MM=aPkmfZn}->x9?gMAf>(h(2`7poE2uDBu?8qmdSr&WWVmc>zvzW+4xT=e>km@fBmacHJz8cCQ<CfSZz5C;E*yY%tvx-vs-yPk8@l=fm+UDDSU*69e)l&|Gl+e0a20}DU57uPntKPS=@U)c_%2HrgHZ4aDY`Q6M5gftNemDy*JzDwg6%+W6NHS*svOnp+X^iAa{q2-!<|3XakWZ15I0>B;gkZs9a-kRA0E)7qGx-&zzH*P6KJmhY0HS1(j9hNAT|In$E)L<o>;S$)F{sN+{tT#JVS>pOXtWQ4uPt%CZ8UWfETL?PV5J52E^=#vx^|b>_(RW>hVF(G(y6blay_~+!p8JE5MmW_X*D@3Y|~yq2yW|;nST$ps~*owa?tJ6>9`F^qbd<IXLYI;KVwxLF$*Z%(qMdk&Af6oR4^!zc`~+9HOLq)}OZPCkV~<F~aJn(MzCn!py`kAuTQY0Bks>DM%5fu?TNZf_t+Apf1etN$Iu6ZaAS`6AYedcj$6wkRfP=7tN?Ol=<WgwW8*-z%nQG6x;w|Wl$dwf~)<_k@yep{~Fr=bvzj8C?)EHYqI%_G)h#ZPnPAU%TDOc6@G4kM7+i@yXUtqFZeP+xc3_~yv;veE~|OQqE}*5P?YtI!*BAp+iT2)^;Ts0NWt6!I{C8EgTY<18V)h>%VpT#tSK19rzK0%Y8<GDQG<L%r-4K(#CTfs8^tT_CU@L*9utC&mo8epq}I+eUEBz6U#XY}Z_Uip$jfxq5x;8u)N=ve!l@jU!8!d)UXb$evov-)+z7aHov4@nhY(i6V-}<QVU@e))XWrEv20DfNa6{=AiqfxTUSyk<%9ETIWXk1Z<#gjwQh3x@<jC9`3)(R-I~T({2x^E7`xdhSNE$<$!e6L*U7H2<qwP~BA}$6S_iLxut~rfLFA&wI0THYjIqg?RQr@%E>$fML0+(Jo^p>MT7w*CE8m-gUdAvl+0`{ItoR}@MDvu`2`3a3kZJ=V&sr)EfL$hovk@)Y5IcW))U4BWQ4{5&22Mw)tmn)?wt<Z9a|EEM$R5WA=vn;Jab#+b4M3-f2wrzVm-QyJx-W&5Qt2wjigN^Ccu+J<bj!f-!}Az4m1OxgW;#~DruYponZY_q7s5?Ma!;4fn#g)nrrF%h%Iv1~hNxAd=dV7(JW%)PW9{mz*D7(09ISSm`?uS6Yl`6bxHV~gm@7C#SSqWT@<`pEXR#7$p2FeW9aX=>mfmQ*FohH^qH6RYS&@Z)uJZt`KYAVda<aAT>^y{Q<@<TW%wyixv8(v1gwqoFrrc;Q8wJl3*$_f2xE~oCXbZB%ZE)%FgGna$C9Nd<EEu~0Xu*2h?OK{PFDt@fxI*eq9>;vAK{`Qo$rJRJR|r|O@NA=YJAQN0BfKh&uDNfzqxz05jcpwcGE|Z$El>kR%dvDTn#=7xe{{^2&F)BUQ0!*(RXOA3OtstPTV)hXs#P4jQHz^!BA~Ky3$uB&-=(BUAUJTx%8L=($eii~LjdP?j@g1yJaS&g1OR3$Oc`pp8bA=`br$RV)rCT!>osU0*8aJ=mdw`XgDx;}uqb<liBfb9jcL~yKSQ;tje0h=4Jh6U$R0KsNEd1i+bYKz^>oB;^NK<py|Mq$wZ4RS1QVXv!tD<w_r#i7PaaK(G_fvV5gpZzLD%t!3TdU-zhohBBcEHkD3Py2s_!y7&W%gc`$-E6<)OFokqMA+Zhzr@e-#D8p3GPe1wqh`boN*0#{@vRzYUYr^~P5Jdi;m59;Yh*zk(mUzZ&q)xD9%#=W|!M^Nb^oB(u0vAp$hcRuVf0cTUe%)>qt1ai_i8vRQkwidqr=&OnN|e9WBk>${`P8_uVH?@WN;4~3j1!@V~=laH^5&-586z#);EdK%W=;io7CarkKvnz%5OTxA#0cGV092P-0KUr3+V)REdd-Eh=tcc69`u*5SzT9mv3xv2BRX1u|}rht7aYe2viejiKVjbk25>+<uaa9)h}*c`|H?aDHF;jMY<TQOzs5V$v{o%w$%ssZ)0z6uSU9}mD&Vf-E9OrWr|sTY&7O+6u?I%AFlMuJM403ZBx*j?j=d^AFOJg@c{jc3l!CKQ0JQ0Q{Fn4=9+n`lgl=FMcu?jddr-eO?D40f*+j#`lE3N92zLz{2Wn!ExqnmrtgOuSxj8&rOX{mP_y_|Uv?uRL(FKzlG>rZ0~%&;z!puyEje3wEOOAyJ=6Zx1}!we4IeYFNZk^N#Grn~huI?~tbZ@gYVEw~Cj>DWR;jLixy1sgC%j_L@aqVJ^9vVi{J!5&MJ$UUel_x;<aP$cgf;d*VTww%9H96LsN)pt!H1+Ojg<+1J0*B)#tl^?LdS|LIO+CL@NJ-{C$@U6j_<cT*8t&2W=&1rBhT9QH*B{PaZHq}4dRx?!spo=@Ly(ttuqDWrQ%b37(LynmV3`8_Cd?BoX0IAOE7WT9pu9ve`}oau2?sEqJuZ(Yq(6kOH1DiefUCq8dnOd`_!Sn?|Yxj-HE*C}{zo+bYdg5|)4utf4sdurM8uj2$`L7#{5#X2|Ql;9k5mSK%^B3OTP+?^n7Rnl8>Tndfz|7Ld59YgYFj!da%dy-HA9cSMi2dRveFTUim_klQUBlII766$QfY8pH4*egr(Y8A@P@bXxiQW{M_{6(V9)(tZERG>JJJ-Gk^G*yhxR}>emS2`a<CpYSAd6nQ9Y9Z19lwrL3|M5X~YUj`96u9p2ka}l9Qn<fXXfC>=^XZ)$<%A6{E`bgpLnOh3z)n)?YGIzIpdb}w%xs)~S*nQgJtKo5aHf|qA2X2u=EnzP9#QhbhD(#IUEW-tB*f+JiMHnNbDsH7$$X5j9nhm8?*f@1VkezJcF$Y^G|C52<g;TNo0A|S@mS6-P7|r#64451_Qt9`anc!a*sLZ$9>c|VYqIMJ=H!Uk%Z?XRX`rmM^J^)|n1n$OftXgzT=4~Q*?>w~lGlRW4)x);TP@{`>ir$T{3}RRNnt_QlYNGoaTh1qmJIgLVY^a8C=GC$=ut%Fu?|Qzm>RY2VU<%0RCb(gs8Hh>Abm`XDc>YGp#HWoQz)q+d}4*PG^mxz86G4`-pUV>`>*WueP~&sVXlSv=g#Eh7q`m9?RtY7K*wa}#fx8h2s3*MnKbL~T7|frvnO*b9&sjvmFzP_lL4GifVLQz>*ivVzcOxYz_@HAB>Nq)X}s1mm25pnYY|vYiHK2d(R3L#yzJ;LvaiWHtiA<LCMcJYsOLn}lFdh?7{l3dDUWgkoK>3Svz}|X(8yu-%j%E4pu)*|1<71`Kp6S9qSBFTsL^vafY}Hz#>|jdD}!gUT~Z?NRQoqgPYC7|{1!65_i!<6BPdS95T~2mI{lRv3x8Q;1#B42k6|jQ1~{tLGc`6WYsViPPvQ{kV(8JGp^1jfFGxWiIhrccMr$Xb02AgD(S_}12NI)8_3Np6J>)HNg#5r-Il98$G4y*HA}cp`o`bUXmsoEIG7ZIIXEz7IZ2ie?0jOiT&l|Ls<wZH6ONoAV2{UK|E?_+hPLK=|frKavEj6pWM(_dCV<JjRUKvE*bL(rc%B$*1jnZgPho?uDAjj8EOqX38n2Zf%Lw0!Bzpae+@TJ19{+QQv#W@MWJB{oTTmq7zFXjxCuan4r&4Fq%60H*Wb7R0;isYzMg891K7q#urAG0Y!m*^W+T!IF5XBr0}Ad73+^y<HgR=g~;*CV0R2p<yP3m#UkK`Mg%3AlJ`a0$fGd9G8!XR{Nuaj!Q}S>i1v*lsVb$$_pY&hEPwJiJ#7oxfXuQa==Bc8~FRmLW)Mrvi;WPx7=VN+~&5|C1rK15HwUW|N!*(4KD1oJs*g%q>-;nztf#qyt?pnx*|~S$T^+ySsP=!DQ^xps#BX2II{NoV}{A?}N+$_XNIEQciGAF8|_&OV<V=TCkDe@fRMrPInkpZ<?$g4*M6@;W#qKHG><fcNBDSmAK5+pB+z4l~9X+deVnv(<IU9@>yP6O%WqDKZ#i5{tw|zdChul#`KFEHT6%jArkFpa?-MR=Pjy-gf|P3NhLl(9~1JnlzHt}nlkY`So#Q9UjpbIDSW*PuM1LI46CUYdq=Frd1)Z5rBxepoexDah*B7AXJxCGa+p`aei6a`Kv#w?$8pH)G%qZPmJ2&c0P}<EW2R8RTl4$bL7KVk46$8KUa4hDjLPK=oo~73)!*1`<rXuN*2z#;IIlI9acPO=3mtRQ+xD44_dfrq(5|JkGf}Ol=WXP(OLy8mk(+H4B8mQ#bF|!$0DR-j_hCU=Yt8iJb$`FI1_O*7q5bo!c57mdnt@Y1=YT%3SdIYA^!mzWeYoi?nZ*#_4%(11kSjUySzZ#E55%Z@<JM_ziVAk#-+qlH(%JN~V*?a}L;nioFbFCPk^|O1X`TcOWn(A&LuN;gn9<>o;15}36c`)KnbT7tzC?9|Dc7NiX<<lJimV8`4q%2$UI50lSy2R9f(*utaFiy8i?`{Ge*}`6R+R>kU_DougdIoa5S0NE3axR+R9KP;D)i;Ihja(;&{oUhF@zp_h_NeN4&tI{)cElt1AbvOLnCK!yi081*~<gf&1PEIBbz{m!UuAQGuU1d#Ai1ekRef>N<fB#83TDGD2fB9HEdc!V*c&7R`S{e(pMs#844mTM9slgb%0Lpxu9j5SO6sU@jgXCtY{tN@1?Ac#?^NXP7BCe^K>)<8q^9ZVUHP%{PC(E2IlK1^5u)wG%Se3G9gUSnjdHy?$3!F-7-(KF$^Gi01xHIZNG))wg(Tl{cksm_Qg;aB|FK<f}ARbwtiu2Or|lc@o*f!R`XXD#T968zIXwRXVXH{8coD}ztmtiURmobZ8`SdD25qRMkGpUM$7&*u)2$55(TR<ru_NmFNg5b)Qm)iyGBr<mV!$F((le)9>S|F5=kZD;Of1lwSELQ-K&9EQ$;&o-+$ve(=VGY>_f&9>z6Dmi}IcyRvF`cCLV=;hA(;r3fhJ_N8o+njga#=CQIcP6~>j(<~_s%ZpJR)_8x4xfdJ^0_bumNDxVmQ1C;VjRU5$hv7+}mZI{(8gj)l#62T(?TAXNZplOr8R+p>UPLZ6LV^9^Je)505Uo}Qn3$L^kK1BlL6_VBAH6%Q9n~KP#d?JB2J^4nqlw;84LfFoVCcLFXI!+CBSPl8hbph4$Q0mXgcDl#OM(<w3J?V?5^iC!emBxB<0Hb`WT)fR5+Vqwr8Mv}@i@e4d27JEulp-=TV7F<8!zr@twF6RMbvw&3ZyDu8RT`C%dYN;OH5zO6h#q8#Nc=h04=u>(_fL9QqMNV2EO$^0MUeUG?2nbETrjyv1Cg_Q#@Zn=!{{3MHwxl_5?JtlZ}#ZkVQwNtQ%}yC%LMKo#bI%fJ#bz84)-mbqawTc-Fe58M6Wv*;(rvo%r@(@Ar&+)V!H=xkZ82mBG#H2)f=599XUM*t-B-FN}Ccc69oo4uzCP8LN?M?yJRE;WGI&^!3VC7+>u5HJ5uuL$zcSR-mobgYsDMF15+YwHh4Z0z~M20BpDWWo#99RnIol|li*IX{&LCcTINYT#6j{~7zC;<Hy(r}1bzc|c0dUfc&|`J6dE8u3+03Zz7^b%@RPnFl1)y?Z_a7DmJv#pD&-7-GEA=+dXV>!?ve0X$tSBE8))-n2aHA4Pz;k{M)XhSJq)oVZv7-3NYV|5g&~uX(=CA6!m_g(4Ny?@Hlr~GK?M#M(keALzSzU&B)0_~0uj)Y!Gb59qlgWJ=+0|WDWQ;x0Cdg`7`tWV9kBSbD=mM_GSvFhVjqx*^~Db;-@oh{$e=txI|a1t?raWYTwNN;Xz}y)YrneIx@NK<P~a(Z;SPNo8FSi!)w{l$Y523c!v$1P6@My%$nF9Ppn%Hhu@0Akmt8vc1$IP5V;x~z?}j<%YN9E$?UcsjGtBv(&Dc3_24CIrJ>o*dcjs{6)Slle`Ggp@%`g>f9t^Tn3(h2sY3~@+|LqaubcnC_LfARn?uvb(@&~R&n^j^Y9O7v<Em9vf`rt#C2g(*$tG#un5t(rU=a&_kc0HkRn!)4#)Uxb^;VF^(Mlgk$vT~GHqMuDtmUMuHPdEyni+vm+*{hNlsj(j)Z3m_pt1R+*n^5Zf(xGN#<qKJAy&QW$^x-^{Q-Y(tLT}WvL+!6M(DgOsSM0;Fb9f}a(Q)4BHJhRw$4C>oXGHG+^l-X6yv?!VWP1Jbfn3#`${2u(@W7<hJsUZW;0#K3Q}tp0x#EBXZTLd#*)H@NE_`|QQOi^|VSWHsxIhR6DKLT`!2-u5y?S{rvHY1k+N9O<5t13Go8zaMjZIGJaB|7%M|~>zn$LB0)bWL3c|?zn9>Jlg#|CZBV@~Wq*@kX@_Z`m3z(&PHI>={qo_xw+<$fN9|Ld;@7y8u9$@mi)DIf!T{#2Q7Dwn8haVB>z`AT|KQWl~*$a=_8`p;Sst_ZnHsAq*SPSM|x$Joi$v-W<a5@NELLBMIjWVn*Pao^s?DvwvYG6I;cWvp6$Je0V;EcmPzm@}C;K==u?TMJK8kAoMRx#-8!xup^?JDH`<dZE*w@p(6wp`dn)`v#6UbjGh8W;l<Op^j(}DW)ajzx85ptA~s3TcDc}+03KWjDmkdH|!9|T<XO?RH}u{Sm4GrJ1d+gydSj^^8_Mn<=E4Z4>fThWl(!3)TRF=iXzxK^?zy?O=vSk@yz^Y4wk%=Dtzdfx;wvtG_RJ0{xjG>4SKo*UDQ~c2Jxmi9v3t??Oh?d51UmdMdJ(~;2NAJFoU4lM*l=9nV#?oUKo*P9)Y47d&#zjDTxJEsfU<$cC0QQWZXfSQZ74DDxv?<g1U7g9{5sP8o5o_Ke$Z)36B6M^zmpZu_>%Drc^#W0Cz@hac{jgy>9ouz$Kb*+^ZTAj)=rj1KCZ8aRa)7>l)VGV8lyWLUwh=0(~^pEwvKcAEG6ttE-142N-yzL{fLi_Oe)w3aWjWtSOinc9U4BC!S^>;0rd+Qb6tsYj1QR`f9P|E}%I#!MTy~$#*54BL2-m`b^-s=oXo}xKyk5l!j>7W&J~!b)Py{)+x}CyUEl-?7!N(e$AnV`${~*;|959Vwg`1F(vFLwS0nL0rt6u34s<1BbI<UN1h~iI?bFGY|7iqlflcYN|y$+#x$I841&;cNF{NiFV%zG9ZhRmiNcW*CpA(IKn7!lQ5>?#PbNjSPu4{yXp(MY7R<qI0YFLnW7Q3z^5V7*i38WCSTJiP@7m*{kVT)vL_U+D)pWN8=bBOy;rBf#Z2Pv`lq;?U=g6yi=mj`v1_w$RAS1WAW||t9O(e-?LBKd2I>ZTXM3#gD5n?i7)C9ulA#UziVrb#yGZrH8Z$shn$*r=f0JAd8t_7Kn&}b*<M6d;+xe{gf5~Tz(&=>zGejvW-LpNxL!#FexJ04EksA2rMdS|k)x?MSs*c!a+OG|@7kYUqxj$f7a3q8<%o|9=?XL<PU4#yTpnU*OhFvh_m!bnWEH&TC<L|R3K8Dj1~OV_0GK8B>Sf{|={!qYfJ@g<44P3n0@q>ZQ++(EJZ%*vX#8Dh~NU-yJiY^K&5VeCe}Ig5NOE5W|0FhG}xekhugyA3tcm9k)FwBqE2nY%Joc49}omX6fuI+bp#(p_!JF2JMBKA=PgKhxiH^IoV0A%?R8G2lp3Eln>}jjc`*>JTUR`WBt;v8T1aXj__h*EyN%c@#`X0@9R%TVpzce2l6Z+ng}j_~c=ilBb=(8<i>{1M-Z03@+^Wxeaz20N4px!I~^gYT_d-T|uGT;bA2dOcGvl#Fv3jwR?&Y;T1n7&jxUjG74S=_vusOK-?0>0+&N&2b))i-U<b&a$)IiQeOiN;wo$%g6mM~HP0rEam;qMjCaJKUN7+41$Sg9D?R8kE{#RR@F@|$*D5+CnN|x{g;R_%phy!Po|AGW5_i(Mg!1-9FqhMK^siVMz|~D2DK<;9Hzslm2&K}*^kR#m^6o(P;n3TLIHQiy+<rxLN#GfMc8XQQKX53`i92c20}EzPuz)KwqU+wn1$v90xtUiau~n=tAy%8HSC;y=r)_%Uu!(<qMbINSTtL6~Q&!|dlY{VE_6IfNH9BDzZHOb&`lARYM~qc67^1a{F~O@&$;I!OD5NYjC#M>)2+_>7s4@<xudTTbb36`Frpkf3)?_F&s(^$wut@C8+t!nORKp!&=C;0Bg9f<)8Z41>vl7HaF2f*v#z_;o;zAYO57d+XG$2tb7VcONatF9S3x_4N;>H#tBtwv?C*(T?q*9XaK%zS2cGwiO8N`+dkqsJf;+d+cpE7#hx|<Gf{(aB78h<38CXutwzrI(Lgz;PB#!DP(^#mDgm5?H>MMyOeIP>WjezcZgz4(?l8n_F?g~T2du86kM<M9M!<J&9JU{z8{6?6&XjVM`@4?EJ!Gkl%)R=?BhE^Cpw9qgi5uxnc$=Up29E<3W@((?cSm;K`Wj$-`hx&x<P+w_uxPdFAdZ2}B9?LW)Y7YiWJt~fE7TDhdeAsf_qg6$NZJonv@1PIwps5_=WBhx1j(d-#_p~tI+C_fxYLRe1xz6S!ENh6c8*XUbCM$`!tjghm5MtMxgpG?l}rSC#KHHs;cXU|@DR!db5-Y~BF4P%fzvu4afIb2nAq$UkK>>1>N*4myl`ocjsn-*YHVjSQve-f}A<GpN--(Ld>qk})Jbe^NhWsyMg-F;csvzP(rJ45%gFq%CV{kda>>|vZrTt$Wg{usdURvml!?BNX?Aqa28ZZqBXS4=f9Q6@lRy&!3?+2?F^QF$v=FWD-+^+D=%n6{ZiQL7`b0DgqQ_?lG{60+%l+_&G}!y(i<RMgf|T^$f~|6AeXYceEul|_$o)^aDpu(uXL6xnbnJckV>fbCknQ}6gJ_Ny8<7~LlAO$#=4ey&4S(Fv7T?96FoYXf>(b*re?bL)}|i5&IS#hm)@PvqC_eoE*F#G)E5Gi>HOnS08(eGtTs6!)ly)Na&EA*a(qB8wnHo$w6zIt4pFv+YQ{JUeJdUN*w=&tOB>-kz3>>X|HAJZ1YzrtKWHl51GTs$_>BhDn<p-(PKo+qc$H0Xw9%`LKZ8sLp}M`4(D5oaj|C*s2K?o2@Dg(XStWW+?>foPS(gS8qe@&l+18ByQEHmqlT9@lraie<|mh$~RfRmmfy}qE~l5V86569tX&j;#5S*e4A`IMn1C$Nx!-LoU9>Jx3A!`5-#UA^yj?nBc;HTm7+sUeUZxb(}096GYxLl23U&e#ce6sCXIZ|KitDHM-(honq(jzv$YX9s?`Mz5QEbhpxMko2PnXB{@N6R3V<_mDK=LU>EMnQ6SEK3inb-#vrqW?!uw_Ey}~BEmn*rfT*8u==S>%c(N4rzC~#k>k_dlo1yd`|UMx(E%RsU<bCj6$RLmoA2zA~ox>*bkPU8;r7&|eSmJrZj?)NT3php2*PO67^Q7L>|z^`nCT~9`c&e}QL$GZ?|ASY05!iA_4Z!J3C;?ioS9L>?nCanzGr<)#N#)d;WJP=#n=BX9xVD|@$N^zxL0y({a=&@{`4MtkCRHQG2Z&nvZt@+qxPUydYYUWuU;+5O`#7*)7Fp{oyrI~3c|BZb{+4VuAv_tLd^@9m?rus7EGDFDxnNZRH7>JhgQDU}FfvvEs(LPev*kFe;#Hw=@mR6}7_hGp*sTI6372g)Y`Y}N~$ufb}D%hQ#hC$yCUbInR8F~fN1RP^V6)=Uh>nq24s|zdh0Q_eRnU>JelA0o04Q7bC43!$BF<pj#rEOx1lWGIxz(zrmN|)_jBJ}EHoSZ_$4(!A4a8L!n{7TAh9t=%q!&J9vB<pc=F9o&c6?;ne>zk$JQ$prF*_v~JSi1CV?n!(z5AkKD|MtlLj#jjeV<BVwd4O_R>zy>fnqCZ_-Y{ZRf01cI8sX?q%qs}qJ?Lc2jG=>t@({ps@jQr_qy~d03lY-=M?;&gTjHNxbAj`dg-J+DeBP<?i59X~i#>L-LmNgYl*U_6!PbP;&BR5<96!ly0Yu)e(-J;%T+2qEaM<yIG$4i0N8lB3-dX_SH>K(qlW~S01;qEHK5RSBr_@M<K}z3C^qDZT3B`4PC%92^R<J{dOPv|__fw;x%PC$;>dzf!T@s;1U=v7rjNgZ$XDPUaa(T4pYSoCC!ltHBhei%SMf}=8T&OQ-&GO>RxB2rZx~+MJp9>y&szq1yKcN@mBS#Eu4P<5t7pj<tp-E8FW}*Cbz5I}=hNy#8$`_Rk{pCy|xD@JY0qo3Gmv#cjtT^IpTDJvC(J~2&*7%y;wZ`#^kYOZBD|CVHbeWSPeh}?3v;E<NT7O*=*hO1$iD#3o+DkUYfUXyK9HCjW<_K&pfnWGHk1Uw@8Nv==fhmUfVR(vXI+z@}dmoBg*C;E4J?cRo7eCI@a_LpgC6a+m2fdjTT-6bM#4@O$eQed9=p|6J=A>dsa}KuUpWGKlrmZF@yT`=kh$1tK#VsMVBf1v(+YUeZi*~|t!DpI8hb5m7z8qVRCGmxorE2M@Nk~TVPrdpy!up4M8-;8>Zt%FwCLK34Z)qR2D`fydnYDI#x>cK!0SLh;<F06~==#q~DKuX|U>>?<U1RNg#)y-=0>5KE&?;|#NY0j-hLo;Ar3;QtVOLfmX~_m|D4a~S&KmKf9b3nCu(*6~wOKGEQWPFpOtE?d+Y%8bQv%5msZ~WnXW&b7?g0%1vHc8m7q)Rng+&m|BID?d-}i}9yJ3R*e)AMybyV}Fp91rKH#G8N^~OMyCV7=;N$;}y1_PZD62DZ6vuk*bTJ0Y28ha6<r?yfDwdLU6@;Swl_AhIv=ucmfp*l``@usr<xj7f5?nA@?Nn1R_L!xd#e#=Yq{teZ6T_`a23GwO6xdrbso0C1Bzoi(CB$=M|i1`c(#m8<7yDI?}=lD0kMqb!T%TnU8lmt7iWE$VWE75d;@#|It!VE)5vn~_n7*ydTmTh_d+o~j69D2mPhN*184v)ju6FuBu!cglaQH~*e_YCKuL{G-f?So{+#+Yu`T-R?o6Jo=eXQ{mhRlZonBAB}Y*50GZyOTl&ih`#&q}c@7E?DweXEa%~>BoizTJNw?<`Mb}lXMJ6({M;m$}e(*udiM66~?N$Yc|-C1ys0O`)~PyM*G=RR$xY|2BPI0+~yKQ1_={%1F6R0QQ+v(Po<ErSAC!h76_EFBb_UtZD^_W3J1dPJyd>fQM-8J^7B>0MoOaS6&*Iw3ww2P>|(Z1CYuS9C$o5<HNk2nqnum>^Jv(-tWG-GE8+w$gG8j9-O2nW4Li$5C2&zc!Y2b3fjm$oZ-V|xgR;^5Ui{>$FAXO{nB?IylCDLtQUT1L+E+c~(k5Usik}aghqgnYh%@uNSDg&{bd`<E6Sd^!R8&@0+1ju55O@^F1D#NwFYlOuz68Eqhq6^+nW>2X-q`ANuk&PIyZ$hQkf|!Zk`LHqNPm<6Ydxr9aO%8dDZaXa6c1e({F?n>L&?6Rjc{WZk?ffYK43$#*V@#krxO#Q21de#jbISey0BRP<$E6h<f@w!Ru7rLKCqP=#PT^b)lU>_#moZs5M_zoD9RF@1GccETrN|NVNuaEdpcE)f*pY@EvUH(g%%{b1(iGQui-K_oxjq~!dxBtv;lGo1&_6|`H)jb|9MTF$!(BfLsDEgNpIO~Hc~PAm@{fs6PkB$IC>eUVG5~4iELNn?wsoju)XW*pkyNvgz(=1`LA>$T19O&2ufz@!INgKVnF1|j@ElEy|sAjfh~#my=i}=%lk9ZSW;7M0Ms%n6EJELe%L*~CnnqysH7<?MM#M&8MD29?^9XgRY=GRL;RuM3XR>A8~`*Ty$QugtIZT=idTe4R!dhrkA{a@3C$QDrbbqmq3rNJUO^c)J*a8s;FW8K9I*ut<9o3kJDR+ZUK3T5Y6WTV{|u#}zewJgM;No!02Y6{Qy20Q-k4eapqY}9*<mf{D!ysgHu?NQPky3JzJp-$5Bw&h*zOkJCKJ0dtzg(eZXWcUj|H_)*^Mv*pZy>}O^tG4ge@M8GC<IjY3fE7&wp1FP*__dJNYr)z#q<In)|pI6IQ`O=^K|ztUXv`$I;LH-P89XZ<dR*@Pr$tQ&r(ej0OrB*%4PJ?|btJRceP_-<hUEC#<vULk`Pr1(EBblf1_C9%y*OJpi4`64<`D?NCMPT?y|D@rBm9bohLoGpYmxCK>cTGOG`Oa<=}twsUTf8{djfzUMZQo-|s>W1U+~KnD`fIy|a@Jh6;YOFD^G@c!ia%anLNt)bsOAqKZvhYrdW#jJp+Fo9q_;DBQ4{ydoahXOPG<6aqfm6SsGgs)g|%$XSTu#ed}nY5O`gxq7m{iWgrON?49FbjeQjtPX>3F~O)u&e~F4VW2RRM|UFOZ<d3E-(ncmxk)JV1C@k%di1tWT~kdbgakFI$8}bn>QqCB&s^qj{%Sofwjzyo&iU+h7#izjA4{_0p$~DjfYr)%m5z`0x4l<hpu$8=FJuxC;~WCKr%lDDkVv4Fsu9|Xpnig;33Q8N`Wh&n&8OfgZMA<EHXYu-eO>O6Qn1o8|nW|w_JXQU@&T-<b?D1L>>=)x*LrHzwrmxJ0!!>Q5(ze5d4~9U98`%hlV0^dg%2jxZNH@wnI@aiRd8$4Uhu30TQ?%N<M_|E7qAxe9x{-nF<ZbTLt>s-j#(b$A{1o3kZuc_<30%Sv&>|2n7<4?bzzOI}2m83s-!sp^Ei$CAa$}I#(<utWq(|@l6*6WG9p9k*SyE5o6*8hqeWGZ8q`dk{E3IeDY_tZIIdLY`ZGyFDTxZF+lifN9eT9{*50HX^4wz%PPYlQRg5D(U?MK8J&c*vkFuhoZ|<QNLKzRd*;PoN0Idw3TO<>w#XDfB2z7s$+F^AL00WgMuC?4{%0qvu{>ZY_KpE`(?p3iml*L#_*`YK2KI4yNazMX@#cNjiK6!i{nieWpuroH<Q-MB9S?sfn3FI)ghN+?+Vax&RfR4YQRw?YivULt^8qxfLeJnT3DM6Q9648I^^1W~Iks1?z{(8D3gP-w6t2RR)Qhi)f&vM`#}gQ@zw`0O_P_S3RFRkPEb@f2ND-a2*XSF|Dp{@fiTSU5ybNPn03o-E8$ivOgTi7w<_A<+(?96@_U#DM3_WGQZQH9OW61lbn!HKP?v?F1ATqg5<0~>6+93-7GY~JB)9O)x|NCWA$Ds!`TWXdzVDX-Nn?v`BMt$_5DThoh7An30nvvwLott1(q;RMZfyQKr0>rHYTH3@YOyH0>Z7|Fsh8bp<0sTQ<f<Mqw`y7;9YqYM2yItIED4=hK)_;pIgQ=lW@&EpDEzo$}BY+mwtElYW+%i*o%S1%-!5{%L%-{$!FIWPh0&D`V31#=?%4+{#DkPdzrZ$ItGI8_en&Nun3fihc%gixV&>eL{B3P-6D$V8F=+pZH<;SHuO%nq^KfXI(opI6^L;rD7=J@FM_}c%U($`sOGd8Za?R#9l>uFQAoYA}AY$9s|QmZq4mQq>=R3fSk$NIjZls0vjC5~}sD6p}uv!CtH&9oeG@}siKc4}+0?dkm#jkDRyPFtbF>I^0J(k<Jr5_YFS+V7Dnxvt3Zc4I%<6wZp0lF){9v8m)?cA#(1tOP&GR()5Mq9SC;AxJ=%dKQ`*?NLU1nl3&}D)2@m7kZk%^LMK;QlEXaRoOk8{Uc9WN&$HxCKgleYW_LK+Sfj$$Oo<Ts0JOY6uZpz3O2Kdx!rqFRpqWsr203>-PjUc?tI?J#VJl)CQd2WsF!R<Pg$Wrcrd*D9*dfYL{+5?$$>V}%1_@^C4W7+3BqV1ojg~Ac?_p>x#r3~_i{-kQ=iUsHwv7ZYdiZ)E1k8wNh=n@+5IZ-&u>TqB1V8Ppu`4b!{bq~geXJOAR%dJaEagXLngImlD`JBvqWwRRZ-V&!(g6{s5ZKn#O0mwi|aQfHwA76{e3?XMO77a(8k%TVRj{E7CqpyUyPW=vc_7C-ZEAyrJ8swdsBXmrT;HI<IgA8s-gJfn(dd>e-~CS>Yrm<qxmPHyFbqTsDgi<LL6PCBB2QhztGCoXskx$Qp^BFDqZ*5xR7*$m(x`Hsp7JVOod1jffv?7a%riQtEBxRM<lACheP5l+q!LT9;rm2L4pn@4iX$MQH41SJAQi0j&_oq(B=0^CKYBCs&NVB?I3LJqhnyqNF$YlI@)`nYK9jSyjBFMxW#w~%>p0qgLakv`knp%^nrSSvuYQN`9S!Jt5<?_5h3swFsQ26R`kf9&u7-i?W?Luc-cPTm)l;+r8=s|2!J%JgmuCvAI#V7IF5@HiR9#@;);VA?b=w%G37>9eg%*!s)a%x4=Ef3+UbL0=F5C3W)5)|VE(uTn5c?^Rm-W;s6<S-x};D`agi+wV&Gt1B^Hi}CgN1?^AzV&DxFR&T(uLF1T~-W>r)lHvboKluvc(E?DY3RfU~z#vZ-X)?Ty_|%l+M2)&}KnO?Hn`GVD~6`u=>V&xO+BF!9lv1z?bgLo1iX04|&$a>+#4xnvw@GueuJZP}lY6scKu-#yn>R$7Q|t@U>Ik(N+|dIs5oy6i(FQN$$vBPTCpgy3b{&iuJ4<QlCCO0VXu{I$8iJ$av@+hrA_&ERJI_|a_%Rts_SegIU=wXYUhc&uzAiy14cpTg)utr-evO~6(=eSk<{1P85cg@_mtQU&nt9nt{=IG7M2!e6W>7F<0WVEAyub(uJZ8Li?EEjY!5Oms!>V`7kM1{h?pD3a*Z6<rd0NL<h1!2v4=RR#tz0u?9__BkN1Kz78S0Sge5gKFRb<nWl`;sX>oXtBZuFi6P2<lzB3JS+<j=Bxk&9H<&D7$FDKb(urqhJx|XNKBnf*C*y95=`xe5yP}L8hJRmw38D|`*<>vM#!Z)xv0omGr?eEP^iGLj95^tU|Lq%%8CeuC1b~Ad_tiyqQXqVCFcCXQe2jK2#rA2kh8{qm+f6^*KR(YXv693_x+aeFx|f$CN?BMLOMt=gz`hi4(UM!Cn>;i@j*6hCOp{7$nMm-E6%%>IPq$}vyRir37>?xQiw-WAxI&%8uQOfLQ;q?^9`BcKW1JHU|4HxVw&{exn_w+V<f~^)lMZ?fxyVjLh__F1djamskGSHRvyslM_c_FN)rhX2T+tqD<8}sx8t!mAA|Fh(@uC|;8^dGoWLpJ$jaXer$liYr_?$e_vTf_TvaJIMS~A9_(Y6Wogi7wDj`F<Un3sf6K)<Q(S1?E3Yi7T=s;1ox|BOx6cmbGb4&xt-p*7fP8wS<w#FE?II}j>+RHFEYV1ezzOEHj)h-K$3(bp<FJlr-tiP0yx<`leBZQN~d4I}A3+i|SP53T^lu|+ono&-kZB}<Hn(VL6!e)4RXDp@9=vDgsVD7#5<$4$h!3)&QtQ%jSZ2EqKQpXL;>a!bGXXCGqT;z_C|864Pm~XnnOmfJ6mWih1x&gwwxi&v^ZbM()bBrCCew)=je53Zal=A((#eZ;SUgC6w?c62Q>b3D5F>Wl~pc~TLMkRgY4#KrJ>0*^pf(uz=XT?5<>XcrSC}+pUgX3#-TieFU?KKDGZoDC-eC)X__VzXR#`FDhV+y-(#`s7#)2b@vHpHM$XAz3TP-Ia;wcoo?=V2N)U-r&jST^H(pMtmHh24>H^PAexTfIc15eX8C6Yaj(8rr-(5PU6|%M3nXf;l(sZ0u%Ki;kp%0TCy1sc0S+6_sY-{MWeDP|lWMXM#J;JMEoe>`?viIUBiEzIp9%Yi+a(#406?q{L!|WxA;5m+sz1dKs0wxftW?(vn^7RmFkJ>hSg6^wgre+VlM=ja{Xk-#mPx%^@0rjymVJ)0=os8+n>enTX|bBJW%Wvk{lb(bYyMc$A4UA_rHrWTopk6t@-)+|1ci&gk!cBs3YBG>I|EqzMYrr(jsz%jV;b=s+&a!omV7p%CP{1jGP{A?OO>R&t;RnnkXI7vK>g9D=QIA(#s2QSX3vz=Xd+-y4FE8yp=jB4We=n-R>x9U?|Z4&@LM=__1Z<hv`VYog15IOH<*7yE)FFki?Gc~m8DNJoRac_tE(^v$j)1(qU3iV>D|nhKbxcew_}j9(Y=UhzlYeYvnv-sGPbMm?AZN{mu<H>MWe#@s3Cyo5?RKB~CnUKBSWhG7`VH_%#EF)WT~P`D@?b6xgacCBHH^LV(uW6^lulZQtpnE}BbjX-l^CLYJLB7#0!!=z^K$}trxi|@5&HSUqHQ_3ci7=`u-_8oQFbQYA9b6)>l{OI*5Q|Bz>oYJy!_Owz$|986K5(T{TRF6b8(TZhpD)c-@wvLK(x&=M{u_v5Et?Xv6(L0}ybBl*Y+L`X}^NA-u)UrH1+hccIvP5=1R=)ZEtd6^v^s8`0#n(oZk4{h^%-3UKsbFJ%z6TnT+2TlKi=(KP4lg=<u6v))rA}TselnjnB?m4p<|Z|@JEhHdMCQrKNj7`bRQKggOuKp+H6E98H7QrqNU>3t-8pwN?ly)WPPv!H$;?P2X-ww6T$K-;`~eHCVFuI==am7Y1$^k462(<#NR1n8%p_IgmR(JzyRvX`-4lkF_WL`g%7=O2{~c9_(V5x`)dn-Jj7IC5m9D$Y$?Z392FAwR>{e291F1QvG})RZ1r!OBFaR7HkO<`AcrX}@hG`n9AEZGDRLW1p2;-HYKn7G03_0QeGX|7_ff<Z6NdOEzkaW_~XNaO^_LPOPZ3+hu#8KylKM~1J9}fmOyac$V@YoMd*(1lCIWUE^N$IU{D^`Fm=Lp{?nJs(YPDe)Sj}z+rDqzbjX<1j*KszYyJRmp}cE0L9UnxOuxXI=tiyk(HqHmce(1eHH5De*?m|Zn}Ov%lKF)GTsQehYNuw6k~{zz#JGma4dS!9DeLbe7acG@O|D^cf{MLVarga?$$4Ms*+`};-W^RrR+1R`1?M4eA-dY3|`(Zg3J$@fTZu~~U$8v*haA&xO&3KvVQVUt5V<2k6shD@@&e6NQA^Z2!X#H2BLOl+ODS1RiAY_rt0Ivn-@!|+;0r*S<QqY~xRtwV~zDpp`L7`N+po7gryueLs?<tc@5rM|&wLXlpUavqpIT@BJUM%*b)VfA)WIF&I3oj+d%R<dKEn}{u$P&t#?rpVY2MVE5BviNwC{9&Q_%ixI3XhoFm{zrc|i<IcbpcpssiJ?rw;Qy<yx?@>L^Qk_}2t-;xCHz!`YIj6rp`m$56a|$3s<pSYqo{E+8T2?d5f^xviT#r6Dp`6m-aWbt*%h$3eh}s%gW^*7_?^G3dEO3~g>LEZBBKDacWXks97+upUE@^iU1S8Yz=hcUi+qIrH<unu@&bd}5AP2L?3@GgCqOfdB_?6$ICW>WTTIp=Y6P+?i%?boND2~8(8%bXH3}<(hh^>@6mTw;l&d)gC@%Lub_0T63#5r*7W^B{%q>a@0ixfPNj1u;%U>s%Gb)!@^CEVs*EHjA4}0)o&<|z#`+&Zq`{5im^Z#z21*0!zw6xTaSlwHu$y}<<N7BDmBSU~qlL}_iXLKMS?utox%KS)nXI+Bgamn}T?{#*>K=pnhD=kt#z~6Iu4YTcR^;R9pu-8hC9Y`<IbC7zZ({tJ{H&)|gyn$*5(iDyuYU=KqzXlaYyY){q!N4lg$k-mV+>&<~J@;iEv0`IZyl%9G?LiM1I~MOwMkD*3BQG8Z4|O6DBI+0WE@2flssviLeEW2$Y}^wGq@XwLu{995$bE|4+k*$_S}`tj)~2M&-~-f5TH7K*T5<ptgApP)$sWJ`uNG$9tc}8-RkEGv{7rG7Q1z(>QT~g5ntOo|xI#OABhn!=2F-NB>ESTm&W=UflL<5le9EHOI9OK9pn8exO`~$V!&Mi`MB96Tl_g;@Pr$0YaiFG1(DojcFWXs%5JCLhVuTe4UcHb9(e`Np{sR8@Dd*&cH=)Zk)7-LBUUUa&Jj@OPAFEAsKLbkU+Vp-xWUk}k3dnXb85-~#z|X<UjI_XM66ShBrh>U;0ns)#6$<G(Lca-etD;p@7ii1(X+MzzfbX@KAx?EabWFE++4bi`1-N}e{k>Mfd_5o^KajmEg&C59(+1$eyZDY5qlzVN&tIsa#fjokL&k99FvhmY=}d7jVvpu}`OPJdwm(YM6gK$iSmqK>;4zaz$gxXCzdTDV+!%(X_mX;X$+0b}sMH%Mz%@a0V2xaY65BYbDn8qM<zXo?WFHec9pCtqUO0U$n3(?V90SZ<n@E)d)i%UB;eX6FN79Wp#}jZB!<$_Y`3E*Uwh<VKo}^<naf~iVNVcVdBp%c6pySXW4buBlSAit`am6*d4!0KlU4tSPB)h;J!VXvNo;L*9SP_O2-F0%o6X`3(?J|UhjzT|33L-9LQ?>!v5GX9{%XDrCkUYTnOa-jkZ{c<ilfwxh<#$oy%}Z%jSy-SFjV&c?`#b?Qof0s0LS?ZS&ofdCFBnrr_UGu}qPtcR+$@GraxlTlgAqZ0+|3d*Uc)wd-J-quhdl2-CRv_?zSjwnhdF_ZPzaIJ-GT3eSn0*BDAKRQ7++8I$%RM_P<;cXXvGzw`i&aibz354&R^Fqmb<X0VXL?3sS7^QAP-Xs$>pgzBZt$|io<*JpN2SP>;zGVU1Hx((dKEvb2OyLTsaQwXNt0DIzFNht2^`jc03wusB!Bd#@EOX>-aA2zJGYCU6?+lyJX#`%0iOpsYdp_$(hV$BhyVQC^)eC?y9&>uA&$66wGXW&{g=M#1I?PHDlip5mD)j>``#eYmytbyMw`L$xS1L9Y#Q4UXT_6g+Xc(VOi*j7qS=L6#9EnxnZYZDl#2AHEnl%<Vf5S*v$Pm2d3)_#^4<$Kcd2t&Zw;Ztgt1y9!MwS`SdFlWs;pwTJVN3Ju9`-JHcyBPNA{((&{CfbgneW6uqw)1WD!aZ)ENxXwzn}SfnYMV&W=vmG~`@FmV6E^rKzNo(g&#<3;nl%9*N5G^Pq5;K4=el`o)SuqJg7@m(+-+ZE%3MkShViedo=EDiC~J~~Zm!Gtgnnr|v}o)dkG5a!wU_JvErQ`!lnp{wsg7;#IQA$K#+@%xJh2mhhhCv=*?;VRe)32$CKFX)`n%v~|^E+|f7K5cD}%B`V=|I-4+=~Lz%pbDLP2!4}Bh!46kAwOOTyC$Jy=o?uO4w=?@@ZsI(DQ_j$^#~6=h@1(qa-DL2J%R9mZ78(@VkPFK0l~fUf5t6(XTfl-D+7}1OF$h*Lja`T7*^xU6`m{(vuV@1j@rU8RvOCOO@~CS8PoSOPPKhT$}VyS-Iyp%Eok>HIQ#=(gkPB25+Xz{{$eu4*E7D;pee>vh#xjUEW=fal-MoG<}h{(p=K80rb%E}426~n#^wtJLRlCUIm!p4xaB%K?0CjeCz5NtY`>za0d{$c3()x>#Y$507r_V)xCg*ycbHejl((YCy1rj-K~%~mUm2%}$oN90RUaCy0|Ea(Yaj6JMQc@oTUsovOSbZGi=(_}_@V0+`vJ{85+u{ZuQvmkU%LArp@le0>tdBaYi{GHUiR9(mlbVT?K3%RhS>1}I7g*e8!fvBtJx81QR69^1bu62TXhm&Nkf~=C<IQ6YY?hn^e3i{w)N+oh@ypt+!{eP3NWL(m@-ZkFC&~|l}^H=L{aff7ViDB^Sn;6FfDx79C)qL|EwA)g@2#HzJ)DVq6qs3oJ@iQq~ySsCsq}VcRYKyrP!t=@D94rD^<P_#^vTKJ+Iu$DrKdeEPKmcz{pL$?oMN#`)!~0u;*B|yZ|Q?8Lf-a7b`qo8uvmzgi%#wa#6pgNo{<9Pa>hkTINTK@PV~0AzdpBdZHZp8|Tlf1dc^(7Zf;2_`ar9hfbvxj7sJJ$AmW5&Qj`ORKRk<S&aZ9Fc`dpU({{Zf~R?|b9hB2klv!VImqq8qr6CHyG{GMO0qi}{Xm3uH`1NtbR=t5TpqdI3F%na{oK6#hJa#A>hZQ2O*PXD`nV4faUhcM9S1^ZoQjiJ|C^}Xx;9MdW8od8)O}e&vBEkBfxqE=*>eLr{Fa6Rh2^sF_0@RI0R0~sd}+iHd(bOwOsVk5-}BhEfYaFQVgeFX_Wg$7P-uq_yB+uN6?^4M5N!TRz#xx)0jUUb2q@s1HlV;Z*Q$G%wv|y#7H`Cf6wltRA}9@N$!bV~0R023lb>CU!24s@EQ)F!zbuUKKVmZRlO^Zo=cMozeTTVXyY6~+iXDI-Z$1ouBn?vdaijnfKR_)WrZutok;0ndfpR%Q*WXWhB+B3vpo+y+_9v{)_q0<|5=B4%32{D5eyBcS^ZI6dQ0VFHHG>apCW1~5*ec*|R5l@JYM%%3C)#rpQx4b&jD6mT)4dxC;RA;GQN>4MC#l87Q-6|$W=k)%f9k^*x=TVaUc%o76A4Gzsm`DRa`o`YL>q6#S9dwsuaD2@Cm84?9XM5WvcR4?eh0=GMs(c+_QWs+FFd=+$>~?LI$O27Z?ncOH1(6i60<5YlwxZ^>L8!IEF;ocpiez$OQ_7lNg8NADaqNW8&G`pTgnq(#t<~AaS<;p*5cCL-`#IU@ihk7AC&*w%5wv{p*ENo4-Z6ZAw1OYtWFeXTuRCG!r11-%O>g*@7GiUv158N3w~^;&lc(zUf?M@nD;E<0W0|dFk?4XJRnzeP0{|Qy62~v=|esurkhiuNAeomW<+r_mYFP(;WGv`yu?@n&(y}jBWNxtwZ7-{c#CrrC&KDGvOeuZzj1xCQ?C3Z)&&RMiqJ?=M04?&s_Xm4$d?YmH0PYlJJI{qc|tQFGco*JQY1%0Bqx};D3l{YzOJ9jB)zlH{AJ;OKdS~F2-)j?Ou2esVp1q2QC)`10QoquUD6psP(7pw(QH;$+8-7=TveV`Dh6WmrM@&meXk$Reo0YDL>h6APeu-7sBp8X4<HD|Prgw?+Yg}<UQ0@<oT*=Ry=g%$?g;;}Q_MWlX&02h3Rh5DW~h=ma>Id%X{h~`&s)-p>}|G0oPDTxe=JMGwDP`z2;&s2l0FXX(8ByV3*(CtMVie&wC!4$!U2wt##iW7$V+r#)6ju#o`LStJMHzdI-c%rJxt@^7(|ZxG+tm9_;kv~9bgy4Z-Gk__7X3YRrv)>4}gILuhU-Zw&;;T5rTL?vd=inyxaD19YW^~+h?S2I9aMg^b{AtQ(q2;(Djbn2DH^t#QR!gf_h28?~s={sNdpgW1Zvksa(+SUzem6vURm!r-v~5dnDVp?2n(;>dcz8K3Sgj`y6WHGGFDU!K}U5bi+^Ori0?*MS~L%T6PwyI1TwSKS2Zfj>je&iP&2jc2)2lGt~+LuoB2`Z3umajjv$BG<VV9ZDhNFNN3}g?dgDYf@f3;&hcJR&o)M>Onn_o4D5uQr-2Jxqtk(K9DzlEEY05zQk-bWfK2Jr;Tvgoj>?#T|7@~-H3pL`!4FgT6viHg*)@K-=T4Q14@7*}(3ABir|4vXeK{|?NaR{}n3^3a<-^&oKemgdfp{co%L~=~SRnJaJHO?fjsz-~T^<MT772r;E!xtD`;O|DN2^GxkCuX>lT>iT9rKx?q2Ud}-Oxtp4JjIn#v)g(j2}hsxCj*<MHkv%^}^8<vKQ!Hh8Q`3>%gf2bQF3U8zh6*Wgj4=`-gTPN><h4z_m=ncy<#^i)}P^x`h|_)i+Pu=3e}dz~v8RbdSs&$k9p56BjLN6QLz{_pJ|0aubqTR&U$Ccz%=t1xVN3Y6_HciTg(zVuNu6k;|l$?_>o7_~wm;-oA^*t}K%X1i;UIHKfA8oU8WhtJO3IrJyXnWS_U2*jK&U4eoiCnMb)42zMKGxroZQ%=OvwM)+_Wm-~KoT&8d3OmZ*mL0tpnBAJXRLb)Pq=j`*yKQyE|mmlScn1|?d`*n5)W~R@8pYQ9u--dw?=bE1~ZSrWU5sFhDKf?G#q@blnd<D=0h5h}+eoL|iYIGP_Qd?&ld=&UrET4;S(X`PG<KPZF8U)Wx3L>o8lk_+Lt^ls-^r=JZL_P+joSe%_f=uer+QIs$TkKOFA~=b=TBpMiYZ}Dx$bz$<NkIzjgOFaP>=ozYuSGs8YNvrX==+2*DpqH;vW~zm<?4CQh{@noSq~+>RD}V!`9;9rgXyjf<C$9@$vmMBsEj+gmv3nh?uVWI6fT)3gH#*4V>@H{M?vdnJqma}-g;aR8wlva2#b98Ir2}M4m%NlE_$KI{9uF+H<QQ#%Ybq4I!swtp5?*Tql|b26t5gCL&+NZ6IG6JP>>||)E*@YAmgh)0aoiPxFK^`1XoLLT8FJ&!xd%A*eG_qB0^Osk|G8TVGvdEz_RB0#5nlhe1?vV)OXRG)vpMIT&)5o+%uE+Xgx~llj3RU<~U5794rydj9)d~w8jIgK+@~I&J$NafY$az?(6_hH8Mo))*mOMcEJ*=eulHBk=!vDzR#xnQ-GTJ_Ejm0jEGjvAy2rEv8=a`;vhdsyGfT<KIwtVw(%D)sgrXxbBmrHucY^#jZ8Rha6P82M_V`{MT-K?X2cLUs|q>U24Ru6p@1f&e`2e~ZkK9qw6zeT8uIB%;H4>j%KD}d50&J)s?_cKSVkcJVgGwA`EZ*ZE4z;62fPjUQ{B?IL7erV4qDB_6#Ob`7Y08!DD+Zqnm^mLbilZWZ$Z`Igt!DT(uGl6#a%n7xM;|=5CzO=kfjAxmj=$NZn0?$LBK1=Q_$vmj{w>*B`x79012sjA}oNipld^Fio|++S%2VQ4#=|S(4Nu^GUYecKh&%G^<MDg5rS7x3>NB(><6`P&H3;$jz?Q1bMrshngs~$fH(v@Xu>62P*DzHNqB%^qK4)0bzm-)f<Piekih#u&Mmi6;nq!;OY;V8r>20m*I8S8?yM|Wl}wvFdd(=PqGcXp5wF;i^-63<x{VgyQRcA||JR>$xO0~)AgzfYbBig_hU8kfOE;d9X*c{LwF<Fk1m0`=9UJ7|&L9OdpcYL5d8-^jwp<a=j5A_>PviFUPL0I8l(03-Bb$IdR39(N=FRaKM0}7&Fdc|mehjzN7PdCUSf<kVkbzb3ULz}3;1yA^a8Ng))ZPT^p2teBgt&+ws*_K8A9Jl8ugc@&;iiiZ0saI*I;mqVdbC@3NR1~J#?XZ~LmV19$7NA`el_Mo-L=TK(#XU<@Tby*{+0Gy|6pAmM5CWHCU}Fk(9kj!7+J{d*ELP(hT}DZj4^VU@;E@;JGj@^B$EzAd=ADr2$g>j(j`2D6UEuXdaR({r(q7BEV|__F%qJM_jpZVKV`;CoEO2K!`v2;3>-`45ZD!qA$B}@cR=5^xNC<l3bE<vd=;>I-`GYsvKC=~ZRj(l?UYJzioMfan3JpOda=?V5iQ*yRRMso9gJJp(i6Mvxf|}Y_e4o)oS(+|zEWT;n^fEEAo-;~fSf!GN8acR^M>DBt4F?d9B_Tm1+}#&!Dk6CPLU#P9$JHzQOHeQx_|}&fCPlYu?s*^&13go@kbf!gV|dYNQdUz3K4uTfyh}{{pnU>fQT9@H3`9Ggk{`P&Sng`1&`T3rK?r*?7p#gDDzFw-Ty1b0HU^GkN+IxB}ipB*C%4}WkXEkdswS{z6TVdld^^>g92#YbS6~f;aAMT@*#OyR&g~NzWu5Vgzr=uw3E6B#YWT=6+Cx@G<)u-Q{nonP!|~Z<iG>_S{#hMD6=lk2B+*QuXc-=W$fE9A=Y6yjPxPY>IcY53FEItuRQY5p&g&KIsP<Qtikcj4sE<s<7rhj7AB&1H$U@{SLPDjJ92l$E#jLqu221MR=_!yh%bdc>4Ub5`<7B%>i`iJ;h5oYt&--7OWo=$!4L%~yQd>Mh&D)E7<61QGWI0jjliM&v>nN%fZPb=;SMj0`jMfbR8!>MeyI}zGCeADO4myUOJpYh7cdwfA)Uz9l!vKG7&V?G7<LpzD`^%Uk|A1LYU9cRI3mR<D-amNc>$jp^HLXwQ(i;T*t3DVKP;k|KsvI4lE0`5;mLug0fHcaoaOF|v4WsL{Mboxl(~zFp?=Oyn@*^Nv<~H7qmi;XryI2+`fc&ZjnW`TcCW5a?L7jevtT(|tXmOaN_Rw)=a?9R9YCM8_G*7y!w+r0?7{D=&MMOfYSSD%tVn!%)2>;#Tnu=83l_i5XjdyPxyd)PXiLeM`a!<$@{1To?d*6lQSLb@s(Veuf^R3xO*V9d9LU%qS#sIQ8b^?*4V;dt$s`1Tce8!|$%fl`-ruWrW($OSBru~uM5upM8zm)Qb{z;;8h|PWidxYIz>H$r3|leIRzmvEH9P$s6-J;7KAd62n8%%D;z_3iNyIA#Sa{0|h*)}1*?7u;{8}0-!!QIQQ~vt~9h!ZiUiauB{l5;8MFrX`!B<M?Wwn1SfB)tK(*T9_hyKeNYpY@_s;f{AFyS(A2G7BCa@2Itv}ijpyuVF*p>hXcEZT^=hMBoxyqix&mcyiNjOW_=&EngIKhHC7*Wi}e0wJM674U{9k7875gp*wyWua2>Oo<mpDEGH-*@QAp;p5hq=zB3}p4r?0@6_(LS8y->5UOxB@Bs08n*o>r0>8Y_-pT2-akk|leQWl<>~IIrgb{R~wnP!+h*fSF;&FcR(19hJ86C;6d-!1&h~EzCjfN7F32#2Ii^TOP>f)~BRcw}bf~$|4;SAFL*&thUgHpLJs+n-p2rB-IbJZ<Ud9>_-*P7_GcWdMNE;7T}{H!6doTe%2p!))Kv(C&mMN84p(Y7Ge%6kbMdsbSAyZOlL=`T+TsJ~--KB(p|egb;R@w+IXQrL9v|6x-aY(<g?pplE`n2B&}%^4GYaYzCnrqmw4;s#{@8OrTaK?orX(P_J65R4&HM}!p#0>EutML#cK8zGVzywP8TlS>S@2foGlD<A@SwFEy=L&tMLgG=Lm!g?;1w|dyJEF5&sJ@Bs+oCJ0NYZFq0<cBo`KYQr_5kN^9IvJwsfF|Wz(l<aLi9%rei<WZ?hA$g%t{nyQdMD>#U3O5Ow8k2A3s?)2>5+oc+*;8qrnjN|blOPgQI)Kc%l%xHrd+vl4y}lwi2Uegb<b4kPX)uN(NhAVa#0Yt@ux~_89MkgLIynOAS<IsrU(7~GBVohqD6<_jLMTiaU)1S>jXgjk<{-$3dw!rW_=)7tLO+B@@0HYCH<6wJ5^VAGs>$F#q9v_;_<cGkuhqC4%~+8*(adKN-p}vkwyBy2R9g4;;hq;@dPo3*MQ#9q+K4C80;n$gMZH>r}unl7z>QYW(B)E9ZGseB}tW)yrW+V#(amn5Jz_BND3%EQnqWxj?`H?npA9G$V5O39$qjqh4>u?)`#aeu;6vOI=a@mu2+a<3tt5Q4E4FuO6aF4!>GSz2S*qyUaYBODyY}|&38wjx(?2ULgz=~gpOtk4hSV7)~W#bh0dGdDp>Pkehr|j!tVK3{sZ?sMWyil1F58RaKnfBd9=Igc%PULriXDm)ROp@LurUbd0NhV2-y>F6%-nwXg(cg3a30T?%ceGrt)5)iY7MnNX7vBd-HxOQjvX`#N3X7Rtub^WV)bzc0x%)#Y|MD%lXu>Vv6-RtcC!O32YZToIgWvdM<o;s=VuPXE%i7HEhA#!kO)KLvEaIwOGhe#l}t`H$an-3$f@q>UM>GC<(2r?Fh^>lo3)kgVCTCGB1!lFni>WA(>`q1(OkKT_AW6Xm<LX6bwFawOsoTL1S##4OD}88`2$M(~8acRIH<;Xb^jf5@~>>ylB3K_2Esn<IdpRQE+o{OS05J7RShWMP2*{;V}Gd90R_FZ`=*%n2*b_f5bPu)3z2K3bt`ZMN95fCD1a8f$mS4xa4j%Ua3W7+o5}dZ96n+nVNy&j}l^kkaxT*Kq$r8_m|Fo?;3uE>3zU`?(z)F5Zm_$-_>S1p0jp*B<82v=?WFhIb9l$+0e}f?t$it42-9vN6g!#H~Iq~ZAZTFv)JL3*mv57128%#*$^Ru2Q3D%h;dp#W3fJ-8pXS~dgpHfq<~Q*?k2==t?m$0;40i|;CS!x+pohtZQ{nEwS)9G?zld3;yB+agfq*<A)Z0YL_+GN8LnYM7zuXieS%D`mwi{gb!cg-W?f-+Y>`$Yhx|))F=DXN*D(Ir`z`2d#!|IJP-X=3FbYCp($5i0^E@c$G`npFll|woZV6H&If(M$7TPd(PvgBa)5XYl$q?QTYu|^;PzjZtAo>eQt}j+Bo>V?yx2wrH9Mrw9=ad#2^mBq*PTYeIBpnQ()!is8SfVvNLuvTxZD#9jejn}6KA(N2bTUz}IT|mK4VdqlvJ16y39zsO+(NZB{Zc($sKK1#G~1gAqhz0e-;2nT#D^SWsBZc*#m$=c_mmTPb!(IDxg{9a5+%wA@zZ=B$v=sOlV$w(oq}ESSscPk*Qzwt3du1OpBxO{U#5M-5YFf;+$<y5NsdUPMsJ=Ye>&3a!4U^N0Y&*qUI<3!8+G8$kG`e$n|VHbo5(8#Q@B<*Okqztu3Q7EVJ%cT-Z2LDVI*q_rtdi9^mX#tXXUMc9-7A@+6)&`4ci9bz~T3Od4Z(Di3?g}3pi_%KsyTKCU~Yl5SpNte!I0j|Diw%MDLx4XEfY>H?;gk7iQiBG2=|BY@kp^pFP93zJCgE{JOPSi#)&qj`3!pzDCJooMn+>)i!<AN^+ASVJ`%bvL^2O5;2j9jFLv0kX(4(&waMg{TL4IU>8(}H7(IZu~8Ka3Q^^wXdXa_Ko`<9HaKF6@zdELxGiqtc(-!;Bh)o&mm%@8xE=MJ&^QH)vsmAd^EI26eh0<CRKHI!3n+K#4rt-ca1~93P>&Oo^w^U9Nq04z=DT@>8Sj(z`pTeG>at<)@BV_I=yfO0^$pdxV!kC<QUSHWo$MyVB_{?2Y98_ck?Nb%f7ilQPS62O<1hi6g)#ZqN$)gZfB)2^?*UxD%igO2FdpgPKDmH*86!=VCSUH;oCV~bR3-TwcA?}@wBB6i$v0>BXdeJDIB@jH$)-X^i4AG@VULKW>B&_1)g-rtXp)WAQl#2Bm5AHcTX(F9&tSqLt<Z5&lg~B0@&=M^ktfP*m9;w;lN1hpImF>RO5Enp%%szARp^0n-jlatpVAH8ZpkQ%^rr1Ds#7%FPxiZ_!XT^@;`F^d!_MXxJn4trH=r-mRyM7yGbY(61K*e2c*bDb%z$0Hh81;8e#9pR*yIXxc}Td17_lwi--c2c3_Z45Bcc))<Co=^r5cA%*TFEjfrW8Cm6q3m^^{tvdsNayjG2{Vi>!?}1jjKMYYe`EW1hEhGW#AQM>s~GSUd^rl5F1xAy~qG91BuGEZr|u{6d4FrjdOoiz3>NgOrj7?O&tG6JKh<)!^D6+t*&EX>=qGG7?HBmep-~@+G6&c-a6*&vTk<%q2Jp)xr+yU()YROM2AGd0v6>6}Wrs$e%7B5$I=(22E@F^KhdOe^6ENFX3Mr?GjO=7>wGV$LB=u!Klu`*%OrmZLr0J-nV}Wy!K#t#f0pvBu3=L)}BA1b_Gb_EZZVpHq?dK9(8a#Y0NM;b5P_1Al60n8H52Dly>=o2J2$<+Upi`v}x_TvX%&z1=E}T;{QaZy~{#@Na2x}6SVC43U7d1W$Z)3Ep%oQb6Px&?6ZT;`*@YLU6J-M)a{ZbyjIHMuw}iQXh0yi4*q-1KyRE8-Hq7VFy6ePOtcDz4(716y|{6pDC8f8w>T&;moOIPQY9l*Tdc_!FoI?20X5~5BF2kF!OSdmT+8zX^AB#jkaweL(c}%kR6d$Ejd%5DEiEoPb~IZL*d66K-9zHLUT6(ol_Y6)t0&2_oRJz7{yXviUnae<+Rem)H70&FzZE<z3hfL{sekuu>}hxKmr{#bd+r!oYB1)SkOa5DYcO~i0X^>oSUzi?I%ka*Cm95#^BWZn342gu{O7x-+@blo{2*_neolU4GRnAt4F$l(D$HKx-7#CAO|8C-jls!6$J<62+DhODLQ`~=kzO$w!~j={ACb?bws(V3zT24RUAt4HY^Q5+<oX--B532=^KH!60XNsVvX2i$XjFDm>_8*LNY}bSOB>x8)Mycb7h`Alb-mn~;gl~bTAw_2>iGpp6WE5GHYHR8gJI<{FsP^K3cI)(8c&fUE-!Agd=zB{o%Ug*CUwZ!&sE*EqD_xn&WKBX^Mevou#rGSo=g6P`7@o;62mGW4LiG?D#4&$kg;mBowWR@&aNvQ2iXT{#%YZzKh>WbkkyD3!Ch^mxr2byWZi-+c91`4y?t&ILF0-Jp5nsm>}#rb6i$U2O^W`j(rY`*_vE}1SH}X+!ukttEU~_)8}7L&|9frmN}F#q6|=;-Y-Hkq47aegpEA4SK}w~YNt*Za@AC{ctDJ1{le_pBu$l(TzLP0H7?A)G+?IKDH$(ZrfzH(Eokkv&8Cu=RqRg#p(lDZ%y2|vM#8`k2;?giqfvfelzLxpd>V_$Ks$2jlV9;V6j~#T~dm752Myl1Um75^9&?lvopweIE+MQZ*hh$gEqMK6*^lBCw;HtI#ZHFJwek>)4<p2=a?{xtnQjfz4O+_YHNz_i*%|NHeQQ4NNmitAaS?o)HX3Lqv6sGYF+eBiJFs15>$A}1KRKbTnvA7c=>TQNA`4$yTE`w~rbhB{8!LD%sw&)oU4EXMW_-+(LD_pZkbMtAI8T0St^HL%Hnf!HY4YcVDvLQZ!0_QH(E(9@0NUW?%lcvgTNM%bZ)?g(bS_E3)rhM&!ne{U%fYUGMqgncv4du?Py~Cv4xt~X1Gi*q5{?h^a6Z&qSvXgt^>&noKI5xPa+MxB3Ez~y!&t>ui{^Fj6$McxTO%jlmQx7f5Y~zHRJ_h~3{cHLDoQ~V8k{Cv@#77`k)|(Vi)B%_(h(C&`AMj2Qd%}GrOxC>6ZxU=a@40~^IFH|Y;`60kO^4^VS3|yCdLamzPt~wZ*JupL9%jO<36G2T6}q5tj;Lj+?@tqI4~FcG+bC}*O87Sg=hovtpp8OT?6a};F|B!*We0WbH0<5~#?pi7f+m9#ApmXSU~bLa4p0y49%~S*0t2wElVVdMlN5}b&)`Xi8*w{a(yWF`pHAG%%BZSA)ROLJb6N@W6XGJ?;~8bv(+JHD+7Cunyh&W)qt7>5-_+aaa$fl$AU>-bVf^?Yk#4YT9FNK2ZF8Jzsl*eA+a>@GiCb{tWahM^<N(Ag=MxWs+zNJNRfP<pL}z|>dJ!*Kw?OazNRh~^g3htzr2guAuuuEKqK7H8LgE~FhF^FfK-Id{Y~c=PqfiP9U2!u~a1Q;&*<>^@<`|B%5z1B;;B2I74*sU^X?XFqr4q0zMGuWK{$zJnYIe^<=L{*aKBMZgvkXz4ev5=mAahWSky>lt4+3!7*c(txn|h#fJe#!Pql2gLg<I|LjGnfC-r{ld<Nf$*X=@c)LjqU_-X@a{ptz#QT#Xz2Ga7x&)^ru}1aZ5Csak%(PK*Qav|U?A^ydN{wxh5FWMm-V#UrJg%kv~bULA6Kwk9TlnmNb6-Ce(u-pm=5>9l?BZkd3)5W*>#FWR~PWoT%{nZhgqbKgzjL8h53gz#%Ad6sUP8JQ}m<C*O{^_L_-wa>*5)lFu`KYi9c-ce3zXY^wXk^kC(a@Oewr_8Uu)N23Z=6;^n{?jdy_yx?~P?Ef!QVmZ4$e+ZhDK!FLsoL;AI;m>-no*zhfe9P_3`RLUSc0s2JM1*8GL%zn(|wLxIrNs~gZu=bWHms%A{N}@#H@NkIpg8RbA?zGFOm&6FY=8Nk>5kJkDfGSJX3j{d6bzV=pFfm^2(V0%cRSjnWnI>Fb%o~pXO1xK6@efBEUgrr~#uF3>Gd$1SQ|-zZFANp%mshJH05(A@k8T>%j`azx}_%A)-1B$OXB5!e0aDs5nwuFA>OiovNkJT#P`&JA`*&b*Tw_K}8t=;#mu83O25rxV}I{z&?my)5r;kvgTkI`ld1pEukZ|nR+z)48y5(0NpP?A`xETz@O+41L(Sc<zi)d>DRrWG<ms$RGe<i#R&GBGkvc)S!*>n>yU&+BaAS`uo3vAU)WG3v<ib>RMm%pwYGB+&<)@%tf8b~mTm7U?|WPoNWH@k-#7|QB^jf|O2TacWzl-*Hj2cVkPnnHHNVJnkNkZ%jSv~WRO~3??4nDnVM3_Mfbb8?De@zQvwfKLCe<LBlQSjz(TS2G`p!PitA>V(EUEJhL%`Ua@)<)|HkK!$;<=*f*0rjOD)fF$Qzcm@``P4KgMX;qtf=LQgWBv}KC*#?(r?Au?XzH5(kNq0a`r!CtzRJ6Q5dHOa7Rgpr=qVWp|y4!+ps{u3w{Iq1<c0V<LTRB=6<se(p)zpsdu3xLqn<Km8zhXkH6sQMK3at`>lUSEaCDVqfpgxi$J5QmHnybyzQee8JXVsqLl44qoY%>=FIIo$C?9h<oXa=B_2ubhC=tiRCe$s30=~ei2(2S3<B|zRy-+qOgVVyNjyf<{AYW4r-|S|CCRsPGbP6$5YW>av2I3Etnvs~0#z0&vf|{N=gH%>J4kA_&qfzsROD(hf465NIGEFxk_bEX`xgIH&jMZrNdf-GMw^4b6pW)1_oN*`TN+$r0EYO$vxPO@G2q|$9y))=x*5htD#SBJg-;{2d^qm_Fss`R5vomt2DH?qwds^W?r^k?IKVlSQKLc5b*8jU_m+hZM&N6G#-`c@?_~!5!{`=||IzZPz@w{(sPI6hK~J=A0b?bbSVgyLe6rl63A=Hnxk;^zM88D6g5u2j5=*jnFT%lZ1&&q%-;UzYgXx`CFtdCKGa5h^H{y|})TMX?_NJIH4d%)N96!L}Fp#n$u|H6SayDS?0J$-Qibc2ydz62AN~;NxXcB-R`2qz#JZSIjn)&9G+Ru-LE-xU}yS5ql++4w7Bz;4s^H`X|ym_*fFY}Pe+R|)W@On4?27^%1{o{H%Y%5UUcVQ1?=^<g`uPvFEp{PGz>B4&5g&Bc_Y5f=o7@O$9QPW>AjX*~$v@EH~n+m~voyQH|VweOU+whEFP$4?<cmjmw=Io44mCLdy5E=~<R_1gMj9@)yaMgPWUWZoH{NxbV^?53{Y6y)KA*q4OllSTzSmHAdUlhu6gD(x+G2c#TOo$}n6V$W~(76dHs9PNR%6FI<>yye3z)0*TP6f-;?%&xvry1G+;B@2U42EX|1skb4@j~XkGex+qAX%h?r^^HBZF4J`;dk`0C3K5@_4q}pEubZem-8<S{Dqvq5k~?`_73=2o(qO!Xx4MwntrB+aG<*8n)8&vRz8H%WAD_40B-NuPnOeUpg^GE<54j2PwbGeOzptYsT!*Lj|GpzuR<$7`jz1f{e@FHR3A7z9i4-B71XHu5NAa;J?9^ITa$Ml9$*S;T3@KLU;^D|_q=NwMLxZL5l2IP!~_D5DTyW27uTd@Zi&<iMl_w`G#7t=p`Yk5<I8=HU;+Uy#I3+K9M9XBp3taK#jnfS3WtB1wS)51Cd}2TPM24EOo&#VAS;oqHE^O!XAtxmibhBcbVshZHHLrlu`gix!(T2kf(D~ocmRZlf@SY0=~aqTELG6eVX=G1uKxg<sQyv+S+N274qx^~QjSJZBw8E~*!zxdL>wB?HwvmmcH%TNnLd}SjStF&b*9f6<J$;8xY9G?sf5!MP{$w^^GJlJ^Iw1npE3Rm2WO12q-r`|n}IFKO#tzKfKWzO2&0%6z#hNC%+e5)E}|gAm5eA#o{>&KvVSMnDl|o+0N34BhdFGPkw!KQU|mvknaioMFm&lBXsY&VDDaNJ<;urJlpq^b8T=v#(k`NMtbl|mMqy&{b&XXRLs2}vYcXRJRsclILWEhk6gY;iL2WZbocIi?U0)RkkYky}J)gzenBkuX)QySNY9aUtvN2cjy+fg;9Kh=WU*i4kv*y8T44@|r7v&&|Td;wxE#%;K5mJ4c8XW|hqed+TJLlEQDYHMIWZ5$c4Z41>0OF{s|ENwAJXNa-GGXI_P=SCLng?{m!Z_zHtG+c(Z+6_#MGV8h?wt6-lL=a)=~dHjdi!e4eK28h%?__tt-HXY<k)%<bGl`(KzkIK*Bm_YR;QX?N0}$>k(3~pk&GcXIO0FbT{_Ln#a-Zg0uW`L-bGgMV@S(A^%AzIgO=;?3)YswYZtEIyE!s_^v8n<i~jh@DF6V-h41PX(v#d(v=S*>8?DXI6wQ{_BhP~W-v3j^UyTMhxIJk=#gn11O*+OE0<KX2LYM=f4%GFiqg11Hn%I%ez&reurzYLC8ifxLDhIelZtmO0Uf-mAoA{hOjlk4O&@>%XK)&TK+9CehWqt)1VGi*cCd{xC2fe`kQe*qU$<16G%3K{*r?<WYW|tT=(E=NxC-cI9rYA`M(rqHis#12V-gu%D;dI0jgXJlcY_G-sv*v+FE<Zn-<Yq+r2OGc%fgRy$-3IbAa$e!Z&6v7|y*n1Pl)cnQWSqN--sZ>bVR@ib?EQDitdJgZo6Ym$ca!$@n~}}qdU`oQW#<K=7Qafy;qd}&vTpGbYd9}6L}h{htUC-!j12f&iM)H>8g5q5pw#XCMGC2D{athtPvLZ#>=lJPSGE+=j}9Z`{NBO`p><RK75!i9Q#QCj__n<-Z?!IbS4Pd!V|3);+meG^RCXS!aK!#^mo1B5($9;q=tJ#oFEd;Pt%EPDG<zkrh<BYfWa>75-tPIPyLM@7C|}#qGBG@3suFDit@WJ*vQm?QSg%a>yM_+WN@eAv=5T{GXJi40KzUwOM9%1B2eUWD6}hYag+VM+q4xIt<8=oLx08#>KOz|@D3^QiT)uc_$E>2qTb4NKh&Hz?sR5yGrJUW7s0jgU1fx#`D)-HD`Db(dO2sMwozW!qp}3TkaVF#lBH%uT-n-T*o3f?9whTVjh6G9ntj=Vw&5^v5@RIka_bTV~xy065d$*aNYNJO(sr!S><K^Zqjf&+=1Qy3cU{@G@SR6&SC*|w2!1uXFOAA28?Mudz%gy9Y=lngC1>oKd*HgkSX94X{r@t`WBZiB0P*U+tm*P`Oo?@hr0+bP)ibeVr@XLi6hS_DhlDZ5Mxf<(XCm$K4dH6t-ze0|Y860`a4C7<K(FnPx$5&Z53p*+pY>*1<i8zxmkUS9Y$^M{bhq<3?nMnueZ!%2Vg$ytS>Ev^5w3Sm%=^K{-wxA#YPucVeKis6__gu}V<-Q~LGB0|zH!PcXlA16L+FceFGkt3qV-|9k7h?X9y89x?(l=deg*bltApixuz51iWdG|oRw$Cr_QSiL%l4G3db#3R=apzTdu~fG<siM%&3oyL=XbXoVMhG*<`iH3+tg3SKDr5;Zsded;O7pw%wQ*?P#061VL)dpNuj6K2CFB&uU+N3-Z|(~NAazS*++U(gI-u8<Top@{%kL~}pe@KnU}BqGm=~`Cx$rTqTv@+Htvp;}U_Ic^>gN6me3+3x-T2Lq<rg(5^AZ;*2KtG5`5^lHn<pqoJdX&&w3%8sKXxS_LQQ{QJ0$=Sg-T;jXyROBLXOPg1>o!Qqt&EqIm^mL|9@i6*=X|%gOsVIUN<20{uW>gbwaZNF+t_mLA+u}wb6RTguM}F<Dr>L_xocvtqLrnDgR!Zc-mIer1{ej!>o18&K$w>U|{29JYlM|*Y~Oq*GfB}%GIz@#Bf<f$`by@O~`wn&V~)w?jKfh<ao`RxL~ySj57~ony1IpgN2oN%o@C-H;A_bc{8{z(bz3FPO$4Wp*ZqEs7OyD?I@VXA-H!k>sP;@*TEl$`Eg>>EFOhy(zP*?l{-x9F}?_PNdUzAf!_#Taus|X+MEi1a2Dl1EsmO@hW$|&8cf3Qj6n6b4)S#&_k6He=;1?P%nL$saP4D+vE0*Z{`*4f_sy71dj4`4kdP`O)6zX(9NeprR;sKAv-jAhc^gP^Cd@T@heiFMitm$M7i-aUY3gt9e9qS$JeH!rg(hbck*8RvY}hKFjmc9?bHpWb=91v64dnzM9H>)8tC~=<S$V?5Q)6~A1!JIIhLE0Vv)HO?+$O80)+sZw{Nf6NzEsr%>)9X#Eq@aXC)NmyRfUi#GKrW_=oUzSL8JE9x_)!&_)0gqyfcBpmQC1X+Bthro^8g`g5OXOk!PdMul^^=sY>*k)Jf}hPcFKI5@7lS5xG1*^JvnxV%6L`!u<kJ-;Bj|fjDNnjF?94G8>g`#Xta*;_S6(9tZ_ld2M{;dNR+59oJZ{kAQ;?2&Njgc6+WGpTKrclI1?Ta&J<f3i{^&s4_pxdGp4l!`@6S8Zf6m7T|IN|0UkK(A`F_|BcyzFs=j==+mMjILW!|;q;ptS`oqxXH*;s&Bl4HOE!D&$dScwUko07J1-Fuc_g37$62+7(^{?EfzQAzdTRvmd`=``s?V|cAtUP+lvduEb3~3rW_D+qnVv@=xSgg*%Z$)T`bv+eM_hSsuTcTX{iCdw_Q^x?QxwAmEXtWq(hE~s*(b6pSpTAS3|Q?<eO-_fVsH&2HVZ{IO4~c>W3O}*L_LI!0zTdmVjO7qmG~-N!z|MgD%>g6DV~6kPsQ4(v_gS3Me51GgCv#2AwvnAkOr|WF-gXA4=1{88$YRSD5}owxZ-{OQq+HpxsDR*<^aHYz{HGIk5Cs`Ym-p#PEVH81CvdGMkzak_*%2wc%YF_{LPp#rLswD326dXO+xBc_;~&tS_N{9ZeO%#l~|t6vdPcjYspiqdatGY%?y}*@Oi5CvYC3=7g8g7ETr}NJ);6%0o&RKaQH%1A(jx8Y4>wEpxBANY>P3-C1tdWX2v>GAQMyZUmF!;pDaL}jfCndWoIG*nz4Bin?j{`iUjnn4sxYaK8^msaz87s6Yx>vAx=pAJb^hWF+bGNjqmvUn+>t^D6RZ*XxAu!AFKOnt`l`>pTavvQ<g%|IygG8-?5KFFFn_S`uO4U8~3`!hZlo7h5&bzYJpjwBNGS$$-Ol&^E*s*1q5M?vF!feJ1bfBYGB=Jv{Yd#2O2!3Nj$r=O$NLOP;8@UdT7Ch4<Z|D1294Jvl3D{A`AmQLnpSUhZ7Iz1bJvMfvN?%Pq_;JhyL)CjzZnqEQX11QMrvCduaS1>gn0H#t$mddv&vHufqr~0K@sZJ{G02qEh~y6ySxC<jWqWYhm&V5{SHFMP?SfnHZOO`%<EngL!Un(8!7mW|7m}k--xgWbB96w{>z4|AJyh{tWBhhgP=az4mk8CJr}CZsF$ZSr5?lj3flAMzL`SVY;Qyhzm$0(0w#C_M5?ZE4h3a<IjpNzKg3|)nA5gavnN=8Wi07YtK{g>rGe8l?zr)no7*%8xd9V@~6a&z?XYXKikO=Q7)jPjFh_dRP<!#o6WBK#-a7(BO>6RFv>&c<`5p)$4HB2)OUlDrl+q^g%ns#TyTLM(;^v7xWxvN=G1Mxy+&~MrO45e0VFIuv_4T2<mUwwLLlwJT6&FRId)wI*{>+RdD(<e<wuXp%3fDOCd_he47;9@Y37dzVUA{OKH2Q2k$3cIHd0*c1RXE+D~T}AFp=T(%P&U*P-wK~gFEB7hcR&p(?xCn7q|^?=Pb;DqeT(9*%6)tR&io|Q7j=AApC2Gb(SqC;;d!h{Vex}B7E^crP?VfJJM9hdW<TV!2#B8W3iM;F>M@~f_UustlZu8$51^dNu`@&@_rS)HLDDYAfpt$u;LJdOBk53bsg@4wyK7w-B(jWr(L6Q853<i!oedj7@(n%EtQ0rT;W(YJ~(zP|A)~p$fwb6PwHmCNS)g-?}A8EW`rNa)IDEC8L-3DWG7G8Fvo&;E{)$Xe;@TN$bmOJh%uCm#_Gj~QX*22=!>8VNrezgEYcTdFceF~h-ev5?d%6@<2^B&r);NA5js-)5KF>q@%_Pa^y^&)cPY~lMn!jZy(I9$YRCHUrm|GYl;vmpY<M`G>$8FO!?XU0TRYRu>*G*FPY$b{q;&64N6~Vuq#_rcnmkv8)57nxY4}O(uTDpN=#J~FA;J^37IrAw!o!y~M>$DA%_Yw=D$*|m$LXYrqXMBky1(N?bM8KrzbCQ~eeR0XLIdOoy^AoYTD5x4gVF42pc*@(!Q5T0w`9#S?A+i?T`nThCPw~=Q0pEz2zY*9h2R(}?$cWN(1+d;WB76<kqZQ9yhn7obKr}70kJvLYNeAG;+e8ZLe4G|9y8KFK~`BDs>PgZ*0e9i<?kuV$y1w~6Q&S%SeYX)%h|w_`t*i9%OJn#2#g2bz<HZOk$JW&B`9Z*iOQ9;ZO;S{`zVl-OWKgPkXk_ai3M%QF|zdJAWd{U+lb5t1m9dBhx6xCX5qjU3t1MZ$bPt&B+ZkV2@wLfx)sFXBMOX%_`sB!4e>Tc?%;{%kd7&Oz(_0Jy`q-mb`bmKH`w7a*4l7ZXx_DGD&vUF<kTUFr(tTIm#UAsVh-mpvBJlu(Pr&b%Dsn%hhn9y=cI`aJXywL53Y&-|3-l_2JwFb_-{ECj=~<d$u0Ict{P2}(BD?iWw~T#oT&9JA>@e0YFFNBxz?S}+nw+8GP6tC#N9th`+4NlmxWS9nO%~9=!COm^#h!cj|1zxTf-b>U}r*eKnpTN2xdGSbE+gf4WY!hSNX(c(?QNDDEDvSkh)lK_OV7Zrf70SE<k-axya>Xpb3tFR)GYsb>>6EjsgyjvXZmeWA$6FbE>1N!)WtCholWUbf~48cp_4hB1%+?oFn60H98NEnG^qM+ysRf#<@g73b#4Nxi2oxxq<Yr50IAr{bkM5gN%^Rt5<V7gxRGJn?Fx?;13`#|1!kKYKqc+r#^9q=B2aw6TOsIYhk!ksaUMk=TV0Gsg&>X!=GS#>G3$2^LOvUO8rYmW5gAkIZk(gkt4HI?ReHC4^jP}Lh*|;KPYJ)skE`ZheF+)B0B=ePy-ujfQB=b4c-8&E1@*~cppcaY9s$UEO2;uJ}NW>A_lsONWKMnXir5cHP>5BN5kjs*!;iG@$ExC4cW^aGS9f_fiE62b8LlXER`)|`^>;gf0QWwwE5B32&vzr1IAaD&Gt7fzNZ3<;udv2A4;A*+6DTn=@K$&VO@JHkDzoqu!5e`gnUq4Ve-ko%$IjfsTK%saAh47j49j}>t1Hs^1wsnEC$O{@}Z!=a5)ZigL&<`wG7Kp44sjSs+flMVJ=dHYr3i!L@QCgsipwH{kpSn%igcQ`Fi%N*@p@^p+4~Z{`D{5C<h_RlyQWw>5P`8w~U%RjJz7J?no(soqXR|^ZU^C30N*6)4ZW!V%w1;i1-Wf+suV?<1Nk`6|7V~oonv@NDzzF%O5mltpwXFa*TaOMb|V+Izem<u`%h=q%l42)C41`y-d(V#|{gS1t0<TT}2LFj^MSv!RPM|Ia*Ha<2Y9ow2(ZV2rhlhD@ZtLea_~`n?uX*205$Dm{%YEvH0{AA!6pJ|I_ueM{GMIDW&lS4O&H7W(q|l1e4ouT>hp(QBNi8t?dk2Y)n6uY%9ZLaqZPRwG>p>j!4EqE--TkU&5nzKAcrbB<!@1frpJLWB9FO><A74kI&m&$jgx=f3e7sJ@93sDBZ2xDCFKcJe?~1VV)D&Q#69gtIS#Hegc3_3icSP68uN2VAag+5wC>zfHU5s_Rl_O1VAx)?+>01=aW+r6(aBd;13yjKRW}YF*{BWO|A_E6d)txJ^srZtF4>oeJV4JR@?f>1W2q4Wa6Bc5CvhUww1U&<8MB1W3F~CJtV;aiRioXcFW`1D`zu@YkvB>KN^T)=r~<Ee#%jb3mcN*;cU)?M49(*!jW!=G?So`u?Avm1k8hdud@mUM*Bi%#&zcj63abw!@7^pi3FakU8+t(i|R^CURFmA5y9D9UFsz(kdVsBE|b-#eDm(DsE*S6(bW90FETEFHlT9tI_X5oD2ofdan-i}4rMdmk~OE;8INa58-;Wl%sicp0XE%a<4G5bxR=@v70rfb+~sqoU^B&oevR_?%rR4HWmFw+a7x4TCDtmHd_mVGChx*R#>)s}<{2jwV<8}U_m-Y94LW&ycbP2`JMf08kK4Oa_tLPhKncAU!bmf_YHZ|kBO?254xZI9anb4(o@o_!a}1ZSVXJg3bKMm3-@mz9*z73=DUrI|jIW$u!ra?TWY8Un?JO-chfU+%_e1up#F;{pe!kr(z6YJM$@1;cFNLZsyk6ks(6%zoO6GWQJLJY|i3`2raTSI1L+vzmzYkzKF|FS(^aPW<(9061vwEyfKYHG;(N2EJ`;E3K7rsdD{_eLau%)*tW*fuN<Vg1RJzwsAD^v-S(E*uyiT$6sU-i~;(RJgw=+%v2iuq~gevhxyWZTBlhb;6g+1520pkw&R43s{DrDXj6U~n@n^G;0gLxDIG#Xnyo7fh;H1yH4AOZS3%Rq)bcc5@jF(q49+{;JZvY4dg}I>ckP%x;N{CT;Vw+t`kId3XGl!o#be(#$9@aj8tV?9{=3tQ|5=n{p2i3FvTxUv0PO=((?8C28e3#&G0mxRFtkU@9OMU~R#7`mwCY`f;gQU2PQ%d%6exDASOQL*iE3Dxg2hi#wMgVsQccA2>?yP3Y*?B*Eo&#qUfuz31GCAf)Xk%RKNPQgv~J`KD>I2srkWWQ|u&ekE;0QafNR7Mm8~4*W>11(%`fdPUFW0U9q00b+ev@Qn~yU>&&_PE>HA**Ly0`1jO@Dd3FV)uHN`iVaUs1z8%(y-ci=ir+7V6Dv{A-1bN?N~1i+y4yYSk<hcD%fJ~{f=Y{Qad@giV}<HKwsG*Y!0L&!$b>KJnRB4@sdSVrReG6O#&7xJP9O^To0u#|CkaSg2jqb+*ITq+7BB<O!hogd4<=BQa{W_Ba+-Z<3XzeOHc2Wlju6O-fb)*c>vAx9p-8{*LlO5F^g!0Z-6ix`pMgpC{7l$+dv=O5n+P4*QrJ;YH)~cez62Z*Mkkv%!j@8&{=xX{3KD{q$}J9Z&=De3l8?v?Y&+ofT5Hg>jDfg{=8#AdK@LWg0B(G@P&G(H8c-Cu6<iz1OfJt=r%0wb;5*b{;H&{fhv-QZp{<WVq#knVv2ew1cIwgmlCfj+3lO=BnL<s+a9(v$TGwE8gbbh0)b9Zv`ga_LoZ<74WiA(%ltlJ$y^k?cOL7l+kP+sVf}6dB`Zv(i6PL#Q>U$o<Je7uGwH>Myc9<8-uGN%BFRQ&T;a~KGzZ})~9EB(oBoCt;CdWW5B&_1m1+EiaT@(+)*dft9q!R;k)3YP_>2v8+4E^JhNJpxukww`8Xk1507J|yO25sCMLS<G-;S8Qe^=?Z>Et*GL1q6D43Q7{J#ZlAwGPPtd<i=t=zd|%PViZ4_{#neK*Q}bV2|F70)jW*0{r6G4;v(0Hu%LQWOXw}qkKTy}-BqrNrQR?xWeX#=dvX+8h|H*Ye--K=Y6*kY=UHr|$S_ToNunL2I)jP6c*3p<R&TvuE9;?w0cguf>Vz>6$H^E-_>L=sacc_TqM348A+UZ&AzJnKLv;g2SxU5U3rl~CwaDDI>l8gK^pg7@NGkIa!cdi#@N$OC#@t?7+Jep*d9n$~!Y)c0peYj?-n+rfK4!`qG947AB|SyVN(}>#)*?!8ib2dm47fDKbIA%y#T~P<yds#{iUvGrLP4@xH~W)nKtap^jVMFD*M=}{_Jd6+iXeF2OXGOYCOF}sf@s`(gBRt41M^c8g#1{tO?IV^<>E*m$6+w)QC{s<Fzx6G$c^Wrb7^bUBQ3h1DR7ZN`XsH)jfP{>2JohQhNXy!Y?(T6F<K5wB(JTqvsJhQsa(VKdK2jjYxN`CVXMU!R!op!xx%2<ad=F;9Xs@fo<+#x-A88=iY|nWnJ%KCp&KFc#9F6mX)IE1y8YC2Qvp%Ya7d~aL<7L<^apq9naeg#L=M^zKvr&H3%a*!J4Y@u(j|&c;{pQ#Aq_62cwKb5dwz%atv4F;bBN#t6HA-`#C0UYj)~{Y0aY27tLZpMB>&bgfQtl$GU4lCZ<~E((;WH5bg=q-rBQ$X@k;?65)GdtgpRImyUIr4cTlh`7K#6LAwxkgwkNddaBOjN@Rl~jeNxFqAmWQhar~B-M$m%;V_YKJvS3`L;P|aGlbI0A8li#ic&hu#Rtn4-kA!;jiN{d1_^c5af?j^;coag=`-}E_P#aU<-sTaz;ZY1!kwmGd6RET$brN1$^^~^l@Hj5#m&F=z6gagJd3{26-MH(6wKS7n4#u5%jCT{6Tel^H1*QSwnwCf8Y5WW#2Wa%fhdJT8KF1$Y6P{eh1Noe)<-G>3cejf^JSV4wXGghkoP_;Fx=${cJ(dxC;uO0#K8WM1pe6=jXnlWnkQ{1hJ4SSFQU{G|@JtadVW!lhz8<zbXfx$DK(M_mq+H?@Z_ckC$vJ2r3lI>iE1Pz#?ZTc689>yC`(#*Ri8*yf=6DkqC7^P29NQ?ZW8p|h`3K`6l1UD#sC$1~%aub$;8tVo?miUu$n!&Tm3Xb6PtR~IAtg7v0Q|JQN61f2A_500inF3MMvaRl`{j%?#&$ctGW@y<$v|;g+RDjjuQPG;jOBsL66z*r5P|VSQL@ZvdIk=EfL%F@H=huHK&=1JOug|RSNz)i-~dw@_LiNJy0Fb$_;cTGY4FkEG9?{dg6!31Ph`2I%8(|sBh^NEC8Ci!7e|(u?l<l44yT1Xp*wEdbV6Cc5w!NwlHO?QSC&+!Gnk0hv<dzd(}L>}V{7ztVsKV30z?ZmZGw(JsyjkFRCVjy#Fox(a4m=H_x*UY-%pQ&KQo5K1<(L>E*JtlR3wtSWPuVI<{Rm7@nZ@AWq<ou?!B<*dl_*Xo*x{FIIoa+q8RZo^(y|wW_qbE)Q|NRepIqU$^7fM!zTo;()L}7`#iZBT2T})2ptD%Ygr{v++tu0Lr9=by-M-<(B;A#(nk9Fk^^J}CP$Q_ikEH*sf<bchGGT=FuM@QtRRhs8n9?vx=rodPr|hELK5T>7he=R9?#tfhQ0=tna5|{-6zFVLjkmNZB*vtIFks)s3@oTYe6*OjMtbsvQjhkgM7(Em^Z~iFXl$^B1h<ftdW|G+uH0Mg&$iy(d3ahJ5~+MawUWdKZi?P?o;LCI7ko?43(WEmbJCNnWZqENchRCZpG86vAMt(>XQobxH@n8VyV|T7ITO%?&nVMM8!jpnT#F>2uRhFZ{9^jO#r*$`bl5|QKxqP$&uiWxDXrHxM%RrN7$G)0u~6SNTT}TQvhn)vjmxeu89IgP#Ax&hKs@^c+sq9=SJkSpFxJfx?XP>cw4wpWF=UtlR507a=455Y8i&LqQ9L$QC*Aj^x)gppxDz0CwW6V>3cZvBj=Mx<_)VOJf8_k%06H)Mcf^IeyHoi57f?2(x>d1kcA{IL)Lt<-E6i>LL=gvK*|?Yv!Z6LB_@RUbY&-siAKY}?${rkd)>o}I}k!bGE*q}i!BNZ?{3jLylDDQ2-vYD@MPaDxp6g^(KKon`+5(KeK1({G?tSL8I2f)j5x4jTPoV$ov<7e$J>GqaFwLl$oObAU@@xD3}K`&b1XkT=wzsd?1o75y%4-bzE@P|dNBDp;Jr-@84qw-sl!(bd}ryQWcFPzj<pt#0#UVdEbP#tFcv?)=H!y3+|%yyOEv(3z;U&c#AT4f!)Ngd_2YTuI*QEBclLOV3skj+Nskvi)L7+TJIWK06FdkIGu$Y<qx^lTi&|iklAWmoT<NC)Ymcn3&TAI6mC&Uqtkpik(YpbhVy#}&A@f`^h(9QmE_`m+=#cac=eOn;rtl%PAzY?2^OJ(6eRUS;4<@NSOn=z(Ya_hEi)oCKf}Fp-wPXr;Q{Q}O_xVKm6qglp5Ha<sK8Lrn@w6=Z1y4i-)o}ntxNPE79&(cbS|>TkQqppp-dkgrv@cF#Goy$aA_+eD<7bt(TU53+Z$Uyw39=W!rW302Wf>~Je4XnAJGeO}_omIR_Eh?x1S3J?>2_GhOwG=|_zJ=3b{+8A$`FN1#X|xxqqW_SMHdrW+Sz+Ht2M=rQ>ADW!Iwif!P?bkC*BZp{)kS%7&`v5DQK7#<dbdk6amY$Q9&xtx<S^-pBDCf)E0|@;6r(Vx-e-T)}N?nSK}?g;HyZLKlYRrCQTI<jcyV|-e|lrm?^N7qm2Ma==*VlI+?#t_xzry%{L;gNW(9~QvU)~XFrQWOAT=^R7iUn07#Q1zWx<^t+Q%A(=M#9R{Zw!;;MrpmfTAgO~OyE(%2=h%z2fBaQF_#bp9zNp5#ArM`6zh6pf4^n!WKGMGE>2Q(G@|E4b&a0M{jBN!n(t<jmE4b<6dZv#A%CYEfVU34eeZ!qgVL!$!VB6%>=edz9Y}>Xp|N?V{R|3e{+VY8^&~`g>T^0&nq`;V4j!CrXL*<0l7;C}wNYJTnRx*6yZKDosTts!F1o_En%Ff9R+Q&^dU=R5pKB9lA2lmAY25r2-XohYBU_Gt<;*!lu<JgW%jl;zW(e94Eh<njV9#AJO|=R#dI(r4C)OFY`V`eb=)}{m1nw@>_66%^=_}){jsrWm*4J9q=(Bjb68Ip=gA;-tP3B`G)<?bP}^+-3$|3n9PxQ+kY|w;hmr_y2;nn&JqbpM--5f3emtzVJD|#vdGCikivH+&_zw=^&i~Cx+Q6o>i{Jk3>&)4Y{vk?nn~JoX_N%yD5!*ANeK;fk>n>TX5I7#n_1p2aenH|^>PIm>ZNFDRf99GF8J{lBAF=c;~NmFmcn+7rL~Ebih^3FkjVP-Km%Ftcg+(yUN&<^d?MFHmfZNh2SFZO%tn#siV|dz(@q2fQ|7W@RI_wm)<V+SX8gx#BNagfnR!v{JWd(;!l{meF=Xh42j~uT=YY|{+K%?ULbBMvvcT#O`MMLyhXO%32?1l{c|&WnJsI8R3`3%^eRfb*0wzFXtPLDyuiR6C*a0nV7pKUqJSpuM4WSQ<ugWPrqEJ{iw~kVoL!CjD`ic;GVEzal+KjtxBU<uRY35CTa2i)=@g%9&Z4(1Wk|z}Ne1XteXkPRmk<gosE`{v|wxOx1@4%5+5389Q?Unc&7IAn=oJqhP1JR=d??oA2zAIHaCw&pcNuVSvF_AK7s0%6VNd-C;gw0kgoy=kNOi}uJIANV3lr}c@?B5eZZ+H}c6Gtb+7*|;HvOHx4f!EJ%r|>YAT#3(Am}KNiW#Ck_r6M9lewp7j22N<sfi50A%X<pcDXYN$H1NH$7WT%jGF-80=_jQctKa$IyHy=6IoU+kP6p^}i=Wm*L3`IKzGKck_%-l}l*j#vXJ-I(lRP%`CKszI(z+XJL6KXT1~l4%%DD~LHpGk^4X#}jeRo6-cl_{#rYfME|3Cmg0eK6BwtwVhiXHoF^@=tH=Nlc9F^;FSW${+ffHR~Pi%I@43=1U0=R`T5;@l(pASspX*8EyZp29LYr&;npmY>UMFsujsX!CWsN9F8?yW&fCRlDbrR%`7XI(+&?2Ejrp&=Yf^VtI<?Cj-;iJP~$jfj$oUwMHMiH>ZuQ#^h9qn8%*gN(y1J<9p++z3j%m47T2zs<a}OI5Dv^Xl#xx8*EoQVIKPtBN*PRZz}aR#z=#rLT%J0;{_9?<m0POO~FZ5v+0(O2}~b}pKfpcx{=uz(@a=nyDkSB;CLBY&}1I~^8t*V+S0yP2<rEB{T(ADqOK0->rw&xgBk^?kqG<jE*)pUv}jRpjh+>wnUI5v-fUjBANdz_em99&-K%-9n%}y%lm$f_D=0$HoQ8&#xS{)-x4c$o74J<!D=jM827y*;d1sYo3QX3tU7Ry~7Nt_#l!*tXYrv>qH0uPp7#4sM@C`*khBE=_TARWj_sUyi5$nS#E8|T^`5C^Q|8t};MQcJ=Db|Qv@+)305W9aR6$OO?>UaT`RwSg3U83S#Ps#Q{`*zf%6$zE0mzFZ^K1HnxLqtZrWEJ!842YdbB#<16Y+P|T2si<+fL_|Llv~){E$pF=IT$TNDJ1<$#|WboOUgPlR6sSEWyEVvVj)uUZG_8S#lfTg!P}(%5IZ!k=rGBxuwRKZuGADY5SKM`i?R`2*fVUnR2liv(xg@DYYh*|xUBEvx`eeDRw)1*M;{g&Sp0LuH@QH18SudD7Qnve-fGlrc>XMU>Zx$m0e9+@{`UysO+^d-X611pr$ym~CTLH-vOZ_zBBu#fgcfL(;cYDz?2us4&p@)PM4!8LY+=5^&3mPEG?|=evS!Humg<C10}KTjU>;&O;PlVA*0nD^2i|ja?C@X880@0sIFI4|tMf$yB=EMJ1WV841wei<jOkqX@IS$8qPSTEw2Y9CNp;suA&LQOq}7W6kpK*A;yA}trA-1Gux`+WL(VMiVCn;uLxbeu%|=)fy5ucz;`uEKy_cmczETiivA~$ywV;yFP*ALgWU%{Y=0DcOhXy#!Dvt10I#BG()OAW#K29^<CERJLrAK0GIK)0dX*7~ho`A*Rlqn?Z{UK56M4}7k=YC2ePOp*8)AIx4VW62vI4-=`HK{I(NQ@=kB)Drvb)$#^L{Nzf@9OOqz~4~Z3~gVXN)Ka9(;_vCFo_6@erqUR+Y2ZV2K!rJBKo>{n^a^<76g4De(3l19Fq%r%z-(o7Z5Zf1#)!yI+F%9w#(bHmBTgFtc%sYsD(#-<od?&Zwy8yp1ANp{iB^m^%nyy-bpH27A?t~poKI!8cZ2FW4)0wuGU@9U{;9f_+erITSuxY>}*8?DSez=>sVHOn>)%uJozav>dfNb)X*DasFz?1d%A~@;BtoA1Q)~VWkkCYoDw=f>CyTZ!$jf?kd0dju)sHoVX>`2kYECZX~=I0Rt$_9`K9ySC4oiPz2ANY%oT6glawbe?%7x94p%<HDAE-RoEfr2y2ODqzV*<5jCy^NwZRqdA9oygxRm|l1!8@Gk;oiUTLz!sfpE19%}6+XmDvM63Q?y7Q7T4h5H?(ikV*eeW0|Y7pxO0r764UhB=eNGRXky<!67t_(#oE#5~<Aqc|EOdc#uC@HgPdZ5xV2+Mq>r}Ovjv3%Tu6^T_iIJ0RXZAiN@3ATzZmGCKrVO%960nD3EaVN-4aUD<_7`@0KtN_QuQJ)`?DGH4BV!Vw=~qdls3HV!X676I^9|=LY@0`)!-K8m(~2(1D-&7;4HjXVPZZJ_T9R=rpO{NQBW`g7A9<wglZ<%<sJNJ7-{Ln+7dRfu!?*_h11q)V+s4V|8ji7zdY>t`iP!?gkT<p?jMAO80cIo_jcWaGCtL)L^T7?cx(@oB1FhRK&f$HJfUQqI;6SiSDsYmEbk{R|@CAcnc+OqJSC!vh!c>w_6@WKmSJ_AqNJ*l9XX^1wmQn#Ix}>gi=Q^)qM&HK}7In3!kTTuRkuxBhs+{z@`1SJ{*}<bGh{vrt;W3@$MnJXrRzXGZlAe;sb~>^X+<3I#kELHZmS*(QKrBsZX2CGRdarw4?WRHG3^#`>OiTg@Prz+Lb|w0Y$B<<Ia?<85>yA-uR1?EFI+B>ME-brC9k)f#@2v7L(a#r`oFTt3+uO`jPJCpmmF~nt{`A%f65i$y@9z)q?y*N*w%&5X^FMV@&w9-at@6k!FQwXv)bn6`>3U(%NCCq1NF=>AWaYA{Le=7y+i;R+@1ALckVqFIwX0K-dM#bPba+^m7-@&%p?#aFzoB{{L=hciue%U5{g*3~62KkCkhT0q_i3wc7P6pe6k9aaaO-*etOb;OzMRsJUCFAU_6{RjA0(7SdsNRw5(|C1p@Qo5djgHxTym{co1!Yq1k$4$w_6%yJwr<*e#A1urM@%Lo1z>b?9kW0{s%N1-rg_@8EA@D#>Z6^^JuS*3h345AL1YJVULExU`x<|;uA=gd$hb#IFx8W&Erl&e{0b|<9Yrpf`PK_;jJi>7U4r`hX7;F{@B`nD#=*jFRdsSO45qo@+XC;MreFoF4(5p>VxJyqct0B{zT*h7z%I#737><ZN4r%~Q0Tdl&X4y@s|3@b_!64XltdPX@xf=03hiuA}_kER~S5u(`r=bY^wF2&0>B*|h)i|aAd)NR6RBasZSs~TFnYN!We3q$L_k)SF0C5dP0@<}3DtuqyjK+~yaJ1*%4TTD;-8@e2$LJr%RV?PU1w9gMPaX=Nx4G@tIrYALYFMPsu^Z9|I;Q<I0p=v9<LgYt`s+1VH^>a`lQ|KaT02H`ejL|z+CUjDL`3)U^$42A_)QJGWLPLhjpyp;pNm4t)NaVw@!=v{@Zar>DJe9fLaj*H129f!j%sv~J9t$Fu>fy9XxZtCDJM8{eAp%l29m(e&Ey{)gk=bhbnalZ+=3wwbUQki_e$XMHADRshfJTc+uq*hlxKId<e4s&B-6EwhPZyZ=Nz;y7d!|#m@dFJ~B?w>+83VHusz<#d!7Zy`0X0fS|1N#PPrriX6)bD6zPey0lyyLORBeVsmQtZy%~@qwdnpRzUQPP}3m(7CY4EqaEV}b|3DtI7Glcl20cqvagd2V%aAe%K%|(0$H+D%r+BFZe8Dts_P;jo9IvKO2{{5q{a3=XM+N$$!5Hc3M$OmnK^tw)NWKZHE0ASatlhtY&lG)RG=%d6ySjMpsvGx5ddCg)&B#i(fu(i*+G~LgUd_JTSG*B9jqeJO!8V~w*3fm~Mkf~673oAM!@dxjLmYbjP$jla@><GuhWQB}0ERE?3>2Cc)#7<Sj1UJmGwmPEDx2w&w8l3``gz`e+W$vLH+4AGB8TR+xxV*OrZ69m<ytXU#8(rnlHvrE*!OV`iN!RF!*x&u?K|aNF-ITNyOjDxdxA&SD4&w*<h<|a7L424t43Leo59utJd*X9Tw=lFP#qh*I%7i;8;|j7XkY1LtUnG-Ppo2LdV@lurk;r{Npa538#;fWxS~FazMLJ|*q|`<V_Laf>MUoN?ouXJvkTdBzs%C*i6vYusWf^8TtTB9i10h|%3Z60>Jxa%KUhy{&)kq$J=fMav&_1EOjQcPUH}{?Hxi94r>ljD3&X6hU3ZVN*`GC5rAzme84Tst~w@suQ=a6l!KWkAz`+V9rML6+<wf?_7Wt1$$=pFfsq`(UwGp>s_l%u(}&nHwtBhjR25!a$U?!4z8B6Hffrd5>cL9j|q`H`C<Al<+_?xe$zA?^@X&+lRLahlUIQiXo`eQ@-Tka0K>%8|46roWSPF6s4%NjmM#sQkg9R9C0$lCnySNXE7+Y)3EF1i+wQP`{6a|JnJc59n><r%fD!!e(RUup3lzWW=6xt!pY~OyNArH3T%bQrcI>P1K0H!+~@hnJ>S1do%~4l3TX8M^N+qvX6`dFkQsK;ajzG#4tkyDA{R9ojK9!?jYHTB5v@DQ?>{qZ@S;~Ca%D`mQEu{oYcsx@epqKxvO-#`y9Dr{dLGiez>+4TmnAPDH`efXrw#T=(HolnFJ@dMSwpE%p?Cs(R!925ptpikL*7o@)z;yNR;}^H<kv0r8of-j5K=WtCL?wvc-j`Cpqt<p}>&kp)sM4`9=j6SPEVjKKLTjGb!Uw{9yCKsyZ~=S<<31m*1U!2%@UAsGYRoA%?}Cy2j-Z)@)#@ooRAXTYL*$XeB76pCXx+shGivm>@{wY)iz+Ndcyh9Bq7qbl<&}!di`{G+3BXKamB<l6Rfg_QPG<5fpK{1!rexhknKj2!>j-*dP5OU#l;FY`~HJPJCcZEYGTnj;YSOESj-=G6O(qDjH>D3TTu?FMpEdbNL&3+LbPKR!_<^yBo#h68<qV5X~?i^LzYVgpubJAt%wtdu<%Dj;My{q`eZVik~HJ9q)$YP2AcJK`0zUgc_ad=QMzF7;c@+{eU7CZY_5f8p2B9*3`0bx8Ra9Exq%8Oj4=`bc$j!G(G}zh?yY**?aRk!H*s(%ZYqvctOrm8U~lrL4A?b+F3nidz%L%33{?4rvr&lHLLt9>4!)7%FYjj<`JEFS*nTm$g`2fYDp@UL`5l98GRc*WB<Q+#aR$%@yUOSgg2U3!aBC%O8>?fE7sUn>p@j2JXy=)zlItU9B*uCfQomnOyL<`EJoRYDgJZvskjV($~yp5)y<%DSHxnnO(7*9iUr9;RC5umNgZ^BanI?><*Bz{)h9N0BTQR5GQvwt&S;h*|Ci(9Ez5PW#AuN!-tKx%yqIsXI2@p!)vc)>+LF$vWNrN~pTCUYOn&YcU(2AD;Xq<cH*nbi9>8qT?w#Gz*zv*dqjFi>+dX}@YrO9yb=3y2(e7Q=(U+`A2YF|lD%ZrwcAmkK&Tu74>NAa5?h9dn-iJecnTDUqvU^H?$R*qKLqOyU;@qi(P{R_^5}b-tioZGEVFNNBWc1JM)xGPRBS@Mqrlo_DZmT9jM<`f})r7<4`|<Uprh$_1AR(eQX_kywBs6=Vkz}7?1YISRcYn09C^%!nzkZ;tP|t}{_zYXF7#Szyt#+4&<pr5&I7OUC&Fz=nUzYb%0SqKgZimOZWHVO1vjU<HH|Uwm@L(;++{n@%*FFzL_27dUem+Dg8&)j|JvAcQo;t*>(xW~=`dN%c4jSGC<gQ#^gjUJX@ER}1|6+tA^_<*n{~>EP)(aR<j@7xkJBAt9uxC;h)91zoY(?t)^_IUEeMv#sfmYJ5u=VgO$3h`KhXrp7C@@a9p4PNn@*o^t>tdq|-B%HH0pps%{E>cB1TOZl!;Dvgu4lOarNJMZm?2B`B363Eof#|f6GvQI<_S|9!Bk{?5!5VPtOx9{nrx|E!b9&dCNAH<30AUY-?Eq@(7vm>{bDIR*G6tA?f+8>_8>uo!nJ|(I@t?L1O+ZU;^8RMuLiS7JNtj48n}XM7}YRkxhizdh5)kx@Fu^MMI-dxfjyOnE%0p^nFr7BU^0$?oJEP|Mnk0xQ2>-X=DP(-EOHqzfBfc#4_<PG+NJ#2=6|LgI~}9QJ0LWluRs(!!N(LJTAXnp<xtY>dS8z=(y!my>(ZlRD_d@Ba#xpcQjJW|cUr#U$0rgVp_kW>r1o|N;%S72RZw`?eCSzy<by4v>W6@QJiD_dD*mPD85HO%W7)*gDhRoYYqexDu`JUod9Po*E^vfqy4y_rht2<*HF4`)eVi#J7)8n@*T1BGhx}MXY`;||){o|-50@lHDp04r^lS(-g@)0~E#=0{0^YUraF851w>+Z8mx6C6$EO|ucpt^vH~RlpqcAJdo&Wb((m^v_oWHQPTFo?GmY-cBMj9kir}AZjs*F}s;NjzJ9d0Fc)qR;ddd-5W%T&qb0CG>^8ToW0o~QDG0`?4romtg2lY6K&o3=)w`Y?n>qU!`RiWr;^(45i~_Lq;{Xw`np0=h(bw4bd9Z{t*sUKfP`hsIl~P-qj*NVJ#BZACj|CLM-=3kpN2X*fX2Wci`owv?tt2$owi;Wmj_tGDuKSe4Z6PY%jU8-O$g<ytkg&B-$tSMw_V@_+h94D2|yjjgDC0A+uW!X?Gqq5}#oPf*0e&;Tnz!#y8b*-0KK3>CSiJ6n7V{47fdhIpF)=~`C(bBm630>F&qdR&fDfY7mk6n=$2Oumm+z1cwqecntrhu;w@$s|c#7Br1uwhx9gLk1z!qM5#D`AxfUj13BI*md6C;AZs`9VoiLSdm7LpbY+$D|;FhsS9musHOgr;HPI29GN!8q@kb7<Y#Cp2+xAhWp8Y>lM}XhU->PjOD*|85ZCxgnWX9YjcP-iAVEBELH>jZ;-eGc!JEW=yv;MO)hMB=8_9KCb;FkoZHo4$gcQ?XfnaV~3*^M~UtMZH!1O(9;FR`F#&X@G%E3=as?cJCGfl`W^7>ULmqT>I<%A5*pD5C(644%8rHlFFF0<ibkVI-znFPU=SPzOTzVn525|0(fi;t=UicCGHNBaK6W4$*!p`MiwQmf{Jo_=m2rMxM^Vf{2}3w-K#+D)Jo^J7<ljxa)f-AiFM=~bH8#XtwFPnRAO02BBZ3y8xsI0aLrVN9$eP678Lt<$oK6%!)()Gg|esO7hm58Am5c|4_zpbcA}X$L#v6KshU&FaDXpjw!kZEH~F@va2fww%Ue)ZpuIe6f?VwP&#3h0tlWi0QBTUs_%lvMl&-hJmHN&-U^;)rb%XeX3&r4{`f7g7`~@_#6$v8#8xk2dy;y&jr7KRq5ZTvi$AAtO^@WG&9XA8cgCw$`{!k4gMX(?^dJY-2~bt4}5`Qs39J_`Y*7j5Seh1>LJ;iOMv!DAVX}AGX|9>-n-X?U<hX{eSKW2@LMigOL#$mxYbbf0VS#8Fvxb}%IW@w6esOZvFF~W+;Bc;`U@V`nM8$HET`bXU_*oUZNB~7KJesFt9$kybU0?-{OsV~2;*DorxHnfehWM1t(Q`qO)TV%d(r*DYSI0na?ym-NaWB!N|E?P)!N(LXYa>o-%g-#&U!f=yO{R)Ev0c%!4?;m&XlbL_>&CM@6lE7(Z^M-b50I)@o-QS!Bv=|BV5~9=;eu92^e|Kts5K=OngRwan!!x88iDje{BAWkeJp_(WdKuufN3?ocgkfV`seDd4AxLUu1v#0cre+?@#V~6mtu-a5t5PLErul!(CLVl+GHOui@yg3T+KBm5rZsmylz-*6#p)P><soTi*zY&%(YDec=;wwm#btmgid=vW8;!OQ_EG*!WVp-Euv-J#t8}+GgH<y48G7i7vg5=mVvqM^A*)Tqh?gRg7iVCoi*KLxX(+MPC!(gL>@6acvSHziML9Akf8uYCdhQ;`_RZkJCpq2@5o%K|Z-I^dq0WbonvdAqE~=b>3jvt|~TX_R+!zaN%gZ=8)y=$%DjoqV>`!5FyFVxmg!)r&XIM9W50&xMOwled>Wg;8kE}l<lgK=jC4bk|COZA%`0lemlLt={ByWu-I)i<PX0@j3X5<f7>0_`Q$Y`p71L0xqrQr#`LzWPKje=cJAE02lN%_)wYDHJ1>d~B(WgHwVtNhD<lV0A+?oUc?H9ngr`ll?16vhrI3Q5oEeok7Y!)%VJ6q5*UHV=wo(&fwnuGw3QXDBvKk27%1n-oqRpU)d6;ZlI8H~5Qt=`Tv0SC}_2Yb*Q;dpupFTL60t7<OFZ{?1@C6!PW}ByYugJgvwt&1xv_#ieN<x)%qh<5#Q2IGv$YQ{!XUP~dTF3pslGN>H^j+bF07P$$VUvsVlm(3S=pns`Z8-1jJG1MLa%K85C_l~WPzeDhsC{mB0l6O_?P~cONzk}4pM#?z_b(g*SaZpvm8?^6Zlz8?t3tfz$ydRd*wk_f;(38~K#;)4WIjS?&X7)1G#zn1UBCUef07Ou4>D9sM+yMu{BQpaSpr8sg^>LJSyi+UOpsU-L-~MD5H~S22Xf&KvF10%B*80VE4fPFS^^0Z0ay}oXH)`!e7^i~T!$IWat^sa$)bn6K(u21#vb-fTsSVSj7R=1Emvh~<XYM`axdu7fZc#TYtkGqa}r@cgFE&ca`!t^Wd04eGwR>$HiJL_{WOWU^xlowZ&^5l(-t!Tyzj3$1KBCHdJ&2~8{2*ra><@e-*;f7N!0wOi?g7PHVj<i;ek8L(DF`S`kuJfbjjvV3g<x*22;sWUmqUbk<GkFpU_Uo$vFx{@K-zX7ecAea=;V1u(6RT%kqG71WkEMe*aePUNl-ZaCH^gqdh=F7p0r<zue*sjLO1vKza-hm>-o<5JYd&(z1r8QPi>#_Y;T&+hHAVm6yB*5SKr~(_RIjabiK5t2VwEC^N`(u{mzS@!4$QmZv;{ph=`l-`uxM(7>(jhYADF6t|TUhte`>&Frq+L2eOXnRRkYK2db$G+;!09A2u+11itVb^y|d41`;Uu-V8wZ>sn%3?x}yO1yFLaD&!pRU^{2pYINnPwiBtMtCF6J9&~Ek*-#3fq=MWGt4A7q%3R7LP6Mp7L8@)tYi-zfpHk5Ng(CjQ6VfsifFSE{gd_9c>}6&JU;bk%M3&B>gu?5u3Ogpf#^uDO_|p#51d6q1;`O{F(mgFsL#ml_8Eu0(VQ&kSrlaG^_d<_de2z<OdFf0lXRm`%d1u)!HCO0zoXdcM;d{!b60C${xqn>v2^HNpBcjqI(O&kTvtLJGOgAseM_E%#iG5hd(mEesNg<D7U_ewFpT#~6*aM$O_k1sB7Jx~XAU7X8OQtrh~CaPcmeYDQIpzwf{26Je-Du*tB40Dp9y^xK-OYvc$u@A6dH;Xb#h(295-^lcEeaD-fXezHY8PI`!)=cJQ)B&k{;o?235nF(GdYy32BqecZ{16)Rh4C`lc&Tk2)|jGc&zn{{m7_P>}SXUPnFQ2gz(9`+i+YnNmtA(#oA}>sM6$1Wk_sp8%r()un%Wi?eu@(EHbR-ERYSzZMKk2I5V-ZHhcI7`ZX)2&AOV(x*iXla(eNNR`676mLsuRtEcFlb~(_hDnS~S{Pwu5PiT8ZC}RS^!2&;F>3!iX6O4f#$|2$(aKS4N80{1ht&4EKYibo{^z#K*KZPAXlQi_O4LP7ch=~t>b^1Ni@dneoxb;TSN`Rh&}n<qLOK{FFD;~ikrV}%BS(@H{X*<vY_FlIQBC)xsUCzD->14s$u3TEAP0#$cXds@MJ)5L<j6qq|AL-L8Eel+o7~6a;z}m#%FV?KfiO`#xQBEO5{H>Elf$rwkmF}bZ2MFtQoYICGMi3922)7>2B(Z}{?CrL8LUOW^LC;-7unox`k`RV)lv)J9Y-WqAqkKGBTQnjasl7e?mDEX=kSSxij>3V`#)_wS4_c5|AdJQbld`;ddH+Qd9DL21R{)!E8PY{`f<t=Wl<XV{7L}nB&uOB*}>$o9-9M1sQRJ=fxg@V0gdttntkt6_L0R|4TG4*vQoog8P3(xWlb6@mtt|Gi<23SN*k$>hq6n#Fk8_vl`P0qTio0pvYKWj5Jzb^uJRFMs=6JYyr${0oHbuI!U_ze0SnC|hZnExtKh$lK;*88#K5G{?9JD1Qa2e9A<=tr!IZ_sSeRuRzD5aTY{6W^t>Sm9c*qs&m}*GiI(40Yg@pY!YbrgKz=x1(Pt|p;{oJ+oHe0tdvR5L36Y#tIdj9iZ6{dgp*<*WK%x1!Jsa)PWi^bB)qDGW0c^q`TC{jP3i~&5c@I-DSx6%8l>(|fF?K*VWQHG1GlX|1LNo&(!5F`{5422SrNSww%3<C875qF5=c4Y9}MJk*gyo|GVnO{Uq<dF%cEV?lkJCb++v{p`3_qJ^TRTHvvzA%Gc7QB8MOAZpz>A0gr!E1z$UK1hos3P15??ZJ%@j`T@``H4q@)mzMur3lyMwc2?<WrIL+YKuXh}{&Fqk{l!%Y-jRc==fMC=%h4*vs*rJaMC69<Cg}((%3??KF_k^9#;JTUdTgoNyu-&=v|KjqXXJ`#DzD=c278_<~}!5cwuO#AB7A49HBO1xsk(>}y0NT)SJolQ$rPslR!kukqtxJ#;t_t9-Kv8ocv(jh8NRn4Thku(&i07UudX_D1JDQeqSG!y&%FO(7zfdz<5ns@OEfA{ALbXIzP|ky}Td)!L@XjUpEAan;nR$aZ4HO*rZ2UMzv`FEaI0DLbBFDCl7xX|@wnTEJzBRB}tE3xdD6bS+noD?v@<T8r1O!b8euxaZ>8p0C4c;n9ef9Y&N#0p3Lq{}(IdIJqKtG((SOnB<f3i_h4`P|&x#IXqbE#Hs@6h&1Ai%TJ4a>K1RmMQ8Un?NaI{VpsMsWC_Rn76yY3&ynDVN#3a2>@M^!69n&ur9ePxy6#}I__F+w>#>Eo#W$3K{Bp*MAgH4)#NW#JF3Ls2sh{t>?R>b0twxMVyQyr()cuNIW<UH@hx2>GxgHtpq}pLIPl4D#ox86#<K9NJP`?#|5M;PM;=Gn{Ot}86`O=k)RXkON;l!SdPC^59@kyA{3t$6s`ZAyO*MCwshTjn{NaLOWCIStb>z@t8<kjc~=9g<0Rb;HQkT>yynpisO!4&S9GU_-pv6}&5+eN~8G4DmhOkN30l$hLgoSRL^IQd?nsR~{5u{5yhga7a1644O>LbP*4ABO9nDmi@}OQdMWb_8**n_M#vxBT?a$ThU*Wcfpx4ih@p)Ghmtr-A;AzBo=)7^)^f31zpGEAn4m#L$Prba_6F$_rOPhEI}GzDMYE0!4`bYx73{F~ILWB!+8Pr)9)4hT4`xi&!;i|2eN9X6f%#l9GBZ(@>F9?Q12Te6psa|Ak6{8lspfrOp_EizP#cBg`YZdA(H2<%v}W37tcWH8hKISoEIg_!yEPAJ-8d17%ot+cFcWt1fQt9_DoXRgiz1vc1arj5q!nc}#A!%nRPt0p)riBm+GQxJmZi?H6a3B7pk2sE0z@0{=!Nm5focWNGuBbm`lAGP4-|`YnD@()xqfS)Gga0Y@zhZ9K8xNW9jY)*2P;2(Yw<P*3UH^^AvImtUEHhBvk_m9uj_Pp~!g5$qd#=~9R)yt>mRz%0>#t9LRgN?eUC+<0@1Y3AmA52ty5gbzCGqK(;iod$eR-*KczYnU(2^UVI>&X2Cy7-1sX@Bc#Xe1&Z^caG`6$2F-ODZGbi<%Ry##`T0}IqFl&T%==T2`@fuz@2!p<a;H8_XF58#%rAMvDl}nGMn;7@4Q~SR8V&rtirT=;DC#$FbmJsQ)P%htQ3e6NK^c5V-_D0pAVfDpy|pDNJ!bEFv4B`Qm}q2zKICZV+{kuX<HN(G7^{WU@Bax()3S@5B;1=*`rnmf3J#uacAqT*HbCS?XRv;Dt%4EdGUUfw3*F^rlqbs1ZZpLMv$SKR6~pqVg0K<^PNart#v+;@jfUx83L$u<wOm8_xDdJ*Nu30o7${w^lA^Gvi2-;#C#r}I@hslmq`W^_7{5C8n>qecIYE6i%mLMc=v&C&0=vnr9miW;2T-#a-v;?eJXXQw#{3ydb>hEa_}19E%*r=f7B@4H%1hZ-GuQWEZ+zkkhwLq7%5HmSxCaB>iBMf|03}*9^@YiIJtCN19X!QB{*uexbhQ2C+c}rH}F`JaeX+?&%4=5H#09f`@4q)x3ltY$i?-xYE+jf;gbws;x58ffR0s!bNY)E^svD(u6|DBNLzMiy`-lmlr}><)!y1ZSC6kVAMe2;?Vg5T?6khDse-a4ZGXDpR!kwsHL_*^ej0DuQ9nh|@L<Cbo!IRbqxLhoXox{Gu*I{SEPaes$k59d32cmg#pp_6L7p%0_=>ow>oCZ^e#oi3Hf>l6JhjYpu%sd-R<-dmN*W06(R_DC@lGF3<}aAM5y@)Vda*KcOgBT{P^zE;g}7*MRUfhqog9tf`)?#nO)SBRQxk~^WQ1vL^Zn|<e;ikuKr$`jU0*bXHJ;^Spb0MH!Ja0q;O11bQHk5ICdWs&L!i^>LCrQ3w$g8W1$IWZSN|It<;=biFmZ$#oJQ5}>#dj+1PLXJZ|slHe4Gq14Brw!P9w0+!$dNr#F<p>d^|aw0vC>s+mVEgk${#)vQz52|AUTvQhdFhPh>&UiG%O~#)fxe%rz^UbvDbve-Ezh-N-ndr5nDt<kA_z0P%yL|31*N1tfm2bfI5Wk$|y_@@zu<StJy~D3&T&?s|0bPK=zY)xt-fZEGck4y<*BfA{Y+W}&n~DYv?Ui<c`QOZ?`zQo_=t(q1_LY;@9wEJhds(g+{${6S3)+d)aI{IWfaJW467k|;3QrFeL6LBF=Slct}`R@*>@0`N@I<-!<v(D)3hcUjTFa~us}fV;pZYHbLIP%@^ku&Z}2<W}stjfgA5kh6z&ap@fp7EN%Xl5I(LTGNQku0)X!IgNPjz54o3ir~q9v6$BgtZzSxK<lde*JIWtdIYbUi&OrBkY;g~x+~w0xmqNQ*mk$j8*8FKd%@>`xFe#Oc$Dgch*J?6V_5FgvW_7f@%sQQW*^=5$=Ow{Qj>e=Ul1}mgj3sRBOqzu5Ab>rm0$|CYs#h#Nt_O~N$M*9mG?$J!vfesd-RmlixW<B8H0pK1D^ZACQY+4;Fu3Gv5B+b@jl%nnTXcJACgy#9AbzV(MMY3r?jQ{K<zA$h>|}HtWK)vS?QyloFdMXJ3*)rN}MYd>j%DlI-B!i;x-RO)Lc|7wB*n2h79mZ7_WUeX<;n*Nz)sMHsq5ON)_+6*@aS~T-2BB5I`Oz@<2sgw0Ve(Dkk{jTlT7I6O2<0?aFLMO+f^5VI6@&q7+R@H&hYD35>yZuFTGD?VCFwfBQpiKQbTeCaFS;U#OP{{+~KJS$e@+>1@=4enrm`b)sTxC}v^}OyF7Nh1v7*k%Ccg6L200hDsw0vZ)yjo#ws-w}_}+3;A#7J;*yEfj8nhwZyc*WZOf_ZgzWHgE%{IRcitpW2eT)PbX>nL17`ekbsw^4GEDL1nO7&_>Q^x2nAlK+t3+72rhHeIXk{=wqxbH4=~F1hIQx6_cdXv!>pdPSVviek+kN><q6ye-mr(_ah0_!uMwS8c7HwtzUx5ITcNF3E-SFhGyu33ZFxSop!G#qbZQ}a%ZYRtW}Hazl8T?M+X@5>?d~W+lreu*Vc^&7Xka`h02iBrDVIKnf4XF0N(-c8$eM?mH!l#ST+{@Nx3AXcZtV7%9S+xWvZ_n8tVy<v0RCEw%Or#F2o=kgFj-pskO*WtEL~B9uoz@Odzgd~d?rgu{>F8x2pG1%tUG2INyXJ2e;N(RD#7^~1O4SnEw@msf-#hyRRke8{%ED4F)yXoqz9#AdQ<30XA65Udk^V@JIHu%9N?5gXNd0EpkPAX<*1q}mpl-Qg5uMm6mKu;?N@wX<B!LxlcJ4pF63zAHLsy|maCd;Cv+B~ZV4uYj`phAI)K#oR#J``ptgDzVtnWte~+$+TTt^#-{lS?EIy4^KnlyPf?UK_^1CUz!U_UZ`EbhJ;e&~YokB|r_||k|IE%Bk1qkdHM|maDm$7I9Q9Mih*9I9tV#{P|#c|xQ0G@K&jxJbiF0|>wsDC5~O79MqPy9f`nv+JC-o|yC!wnU>n<OkDUY!_S$em!F_heKd#+;5~0lj7;tLogu$<3~uv^ms@)F$~;f^)<Pf}^w;3yX9>8eNFz0=uN4E|s#>^F#!VM~eEi5gb4vS%^(Wk04-G=xlukT*RPp0LTDM6QAaafdPLl)fBuQLDL?Utx8{|?If3!@^!bFW6EJ?6dn=aWh~&OpKA@N0Q&m)q&OhZiTu)#+F^=*DTQ%fHuBF=QbxS$%a520*qzW$egIyqyFoA$EqZ}4DZS^AqgWx3#Kx*f6~MUY{K>`-LyyG{><(E`DAT^8J?XiRD+$?tK%L*+WY@PY%MNNyLyc?hp3p2@?J-lKHJl)L#8#prR~i&BGl;PhA$T2jG>(XFpF{RQ3|qJyyEFJDxD>q=0cjy4KhMMKX_YKnq{V@tVFDuw1Nu_O68H4kO)iE5=%kN32kp6$n(FBIrNb#=>Pvg7!_27zZ~kGUu~|R9I@@aK7WkY^q@DS7pFmY?jd^akFYV)<&VM9Es5|=0h*#~XP&@K-w$oOTQ1G;1UAoya+RnJ(jSh+VSettOt$yDjv|;6jg4u|3ZxAfjN>hpL3!+3f#`qWgsJr;qrbdaOD35K+Y4UIZCJXB<>!Vd|bk#iH5U=;e%(E_}+|ZF2%p)9S<{atXOxMp1%>I4=a(4wDgi+i2Eg*`nU%KPW|Kvoq3DpZ~dm+iNniAl&AJ;{4XQM?eO9QoXx*i4r8lUpWY$LFlhrHHHvta@VnD?u@Zra;$E!lmW9Xp$NNb@W_W^}nevHjm678WWfkB*>^In5EmW8L#(LIX75=#c`}#}_JN&I_HB>jATc=Udx9{pnnpv!gUW3&!QdzI%;36`SHU@^<3VCS{&^>~TaAy-hNpQDFBwAim>(j{BeHO7tk(+LMme9Fo7+n;ExQFH1`|?qCX_8>9epG*Y(e-U8IEE3-$B73QE4m2H=dfvNIcRBYOxko5?SW%e3FpS&M%7bh2W9G-jIeT`eY=QO{`3lZ%xK-lm&(jZZRHZp|gXCJ|YtL#Z0PV1X#SZ0YuAc;pa)l4DIlD#C{Mz<rS?c2rjUQ*|MK}Om$-LGq-09vsB=yBclgw<dkgaXkZQo=wmmmop~g!tHuN<oey3iRnWr~{yUJa$R|!W<zF=3qnK{pN#z`}L@k7Ps;GjJrOZN94n8gRSpCw38Jt5Q`V@Es@oL<c5li6KWAT$3?=3cTEmqdZY_#-NM%fvDTtnZQeHUka_SZ^Ei(VD}<@dU^&ma<kjb9q`J^f5oo)~s#6fGA4-lsmhE`CO`}qHk{ASY423(|H`tf6#uAbgKyMDtB+ms6iiPa5udFQxR+>*gL~xbi)+~DrY<ZCLN%+WuCS1%=2(>|c?;ziudqGfH!zjm07-F+PXgd>9L_?$|z6fIlCO@{0_wE)EY`$aloIeK#=Xs>gjG#lpq(KDro^I|1t>fbK8T3ImmB+Y%a~qfnb&47rJ(!$ca@lx?2xOW9y6b2sIv{P84ggRBoeB>PAPf;f#w>o-Z;dYhGZJ>`Iom&W6`ywOy|;0rdu5U-rIb=exg+a~Nf2NFsxA{{0$~DT0^IJDaaniupRGdz7$<`+{YC$)amTL_5Yk<0Q!H1;teIw+=+ZOnWCFTf{{tNtG*l9sbMKPxSfoMOS8KSEuX4sPqc+38jU}U8|5GAn6wCFPKS+If(_6FSU10W5I_6iETx-zO&J2BZvtAmT*RzvJR#F8-H9kf)_WYs!v5Qz)P7ABrghJ^(`}o$;?Jdrps!WMTh777bGL$)%9vPWaliH_dV>(i0vJPQQ%_m_yeFG|r2EhYNa<ow=d#XYB=Jpxa^p>wNMS(j7fX--VJ37YvrfY23yIzmim_0l^lS5s*FCJ(Bx0yX?fYX6E35yldG$G5$%M`%B3Hq(z1ijm&S3kJNI+y7x_D-t5tPG<)E&sT~bylEUbV>Sj2Lmfx3epN>L+1rfR6~cdfF2jC0q1RQ<7&)0nJ-@d%wD=PH|*e0o25Rs{L7G0gkAo+@Nz6BR3JC4BBHeNOjS1~D<DrPjF5{<gP|@LAqzEJ7RJSi;Ns$7gdoNRFCfoWe;H{KN9ntiZPd}dMkmkBZQIfT&Bsf`fyM#FXx!RS5&Y&f^EpI$&$Nv{<aQ7=2$;W8y1D0ummfCM*TI3>Z_a^Q-*Txo6%j{dJt);EZB-G`#+wJelzPnY7?_danvub;=ng}DI~X4ox_22XFS`hdZVex=PJWTs+^&f#Lc+aNxtvQmLZ0od)D-tjs<p8=XjEX;2Oc2ofGqRCW|V!|VzZODD;IFmE)&N|CpX|kN5%2t27P^U5?h5Nn+1jitAmENTg{r-pCJcUr2_J2>SJwneN-C+H6I`n9z?`$wYa_e4x`yg6qjg`p}JA^4TQs@ssqO&W160_?SRwueow8@6i69s&7WLq$yTkhYGsl>E|2TWW^0Qag`$~K^q`mDjI5qfSD`^{wg~TYj9YHwhs*!r@${on#Lse@H_>C|Bk5Du&SVTV!@J5?e;;zJM*O+94mnLVAI@mz)YNzmEVmrJJ9{bL=wr;!dNY*EZ`s?X%dh!a2|D+(HutKJvZUIqZ-XH#AM<`B$JgiGJN|30`CHkOTdvFJc^MiA2Po4i>-s2!ZQe*=Dofcbex+?oX59MOY&NTo*{{QZhVTaSUT=5vmQjluHtn7qzp`$&Q^&Sp>crXbMCHX~%^EO`wA?@g<nYFf+jJ)ALEFvkJZ_!j`?P1Hj-@(u{<Eu7x-q-xThr}sM#<POB}9lMBtocWx^yiFH9}!2s032z0}4mNItPMDP*6Z3V_E_p35syfq)l~7*Uu?SIlW61mmc=q<R+y*kR-vQeMw5z%yi<B)YXmjBS`mgx{^Z5>-@YXV;tcoy)q=Z$U$!8y~o~sgX83r&4p=#B&#z^#}rbg9}g)}4|J>YGfOXjo<(NOy7tI$@!70NmL89}GL92Th+rZ-Vj@C0blu@F&N%E)4OQdFm`pk}JY;NeAcu%E;aGqH!ErtyiTd<pnmQ1uPdOp-VI?<=#|3gU<Zw75RGNxaX&8LyXhfE3E*ct2se=Iy56_L$$f4LEaVJ6v1uHst8hP~s<_3pJBO)NVI0S>2K?l(RVG?`SsqI~DF1^%d=GLHR@AaE1oijI$E3P)KI9J=bV=IwbqH{`{d+1f2;iBqe@2XSP@2cm&%tjyMuEe*o>}KnxU$!#Sp=$j_b^a_`m(A<4$563)&1}E(vD?IzI2aI^$i@QFR6Ax8BKz8~vgO$ddSxUZHX9_$xFw$D)gi~s7o4%<y7}3ksa*zfVfUT^U71HvkII;}D}+(LlsE5@M9~P_Fa_OZN*koFu5MMeonb8Ut&a~kC7BG{Gw#zhtBpZ*G}8xaBym?>G%uar5g`NZvfIE7R!_#t^g~UMS(W!&=OYB8@%)#e0GnJal8uQ{7k&PR*yq8)jI7<(C@`~`XEWQ?C^974I1M4Nt&^(D{><LDOUKf#N1QVY10IJUk6im{YMt)&?oO+z&CT6ULd=}}tNKtVkVC)Iw_Zol35r^JBzM#Frv2rG+~exrma-Ce>puUW=FmUop<j2GQY-FzX9GlW(EC{2rI?8Y3l=OW4IGfALaCTAp<+U#86hEbPZj(=CM0XE2AYZq3|36&NC2IIWWWM77K@`S4;PDCAPyWXCW}RdhsGAiq9&FK7WKh^0T`eO1@zgj)m=7a-*hG<35my|?Sq9$B9RpE$vHJYp8h<Q@#E|1XgH*L=ELW{8fbDoXxwVR36V@9$%NJ?<)$_|xwdxxdWTz8wwwGo{e3jbl^#?6%U-QAiGFNRP;FJVD$gpFXSuF65ro@01m9&Ty7a245(PCgXG&9?y;cclO+g*w4M)O*!*P_^q_*i&U1IlqcJ+N2za@%4?y5U|1o;F(-xL4S`?N{jHjYRSkNk$G0}=*+QHcOO08qf`=*Yl=&qRU@1_i9i#Bm}}7YZE&Xw~51IH(*dm_Y>+C&I;o;2;7?1s71@1n|M3p+=mFQsD8}@K6=UQ63HhL^u%4h2wF78xzGUA0rnu9ResKBB0jRnJ54O0tB#_kdO`tK-r@5Gd=X3>o1ZdO2p55ezdVRiK@<z<o>CHTZRq7?6EOhRaH-RzRzEC$sY%)Q_iOCTz`ArS+aeYHJx#jPHFGmNFQ~a*$ksIl~pB*?z7Q;#>^~5?KP9DQ(duZcJdUpw%yLUEt`xQ_kzDS)h=Y?giY`;N{wuA_p-%+7##LtfdT*uVAxcBrkgS<OE!#ba4I+sl+C+Y#@(&?yNw0-cOsb}J__=Ck2xtPS5J4fMfL8=$rh7jGxi4JnKOLP`din3Q{h?S$XUZo;gCzw7dNdLGRsB71&9bKSVou>5Y3%3NiOP^q(^#ITdFe5aHno^NgFis?6()a1giv0)8BG-X0vPS7Bl^ZTz_(nmo6(M<<qDhUscwQZEE9My+Z`UX*8OssAbslq2_Q)Qj@Uy>mxl0iZ=2oS_VBuKDucYjW#WTX7y?nOSNg1W+t#&0uGGCWn$uTvI1KLW&%#CB_g7lGCQdhw+l$*+z7-^G|^O?r8Z9VG-PG>?Cj3G^>K1~K5o^$dv@2YJsZc_q=>4}w1b2q3wOjN=P~}kW~|Gx$P`%@42vcb5<L+Vtz&OR4V74#bKcY)P&NPAbI!G<OLuRlOdB`PIdk0w`Tb_jE!EqVq*Fs3dw16CJ(jBpK_i1>%B<AZ7?sThL!aW5>0LJEWDcDLtVCAKbj1<$0uxaH6b_G##PNVYAQJVY)A#{~_mhc@TjFq~nz|C$!}||C-mJoVq&EWWbp76<R)1QO_j^nB_qJRD6aCIYo~_i!^ZQRHCRZFYrAG)Hc==qKfdL&<3|SYu@fS_)#K{x$YAI<3>AHo&1?3TAsEt#MizyL`z!rCQLE-JCc{WzGjr5Z;5_oG8ipi5&D2U*Mbk-@aX1%8PvrYRa3V2faHPFyVHo#H~^(r^egja?CeBeX^a_7B1Y_(hl{*OwF?j?AEkl#>t1BRQvxs&g+Qgo0XrC3@s(oq-g@aev0lpWSRejf!IcY#{00%HA$l|_w|l1`~l#8;7m&=MvnZqWD<5a6Q#lFE@p!YRfU>8?9{Az{vCHIUHeYFMM6u#2Re@m>mqnZ}o)g3(BJ0`C2+a86DcqTFqJUC4aKego%Re8@{KJ7Pf%0NUYyhJHBmrzu4x8QzWH`;>bS4_2?=wFO!CU~sPBt7-lAY)6x!309GMd-YRV77(%&j`Ze;A`p$gfrz--j{NKJ5m<q8c{b?=VjP*)R$kCjt-!t`AIHFfS%n8h1jyGn+>d`f)t#jkmnc>k*T&n=c)ob({h16j-oPJS3>^(%3>+gs>tI9#C{2S~<%{KFt0JFT=bt-Gtnw9{2A#Xk#dsUMmpU_x4VgoBoz%Av3GQc=f(~r?YO&K3(7%{kBN)%fIqpF*qQe_}ZRBWkmC6a*eZJa%9TI`BLqZM3Tw7qUvU@En&u8>5U9Ds!I|v|U^iTE{K(Dh=e!=^_RK7(H+pK|)TYz9zMRj;*lR-cqcL;F;XhSA{ILy$y@VOIk2QF^m7_;Fqsw$5WWy7>+piS@*$7t*xyPo4P|H?IwvJP&F;kg?_CC*LVXcj<}7~RYa=E7F%+=~x5FpOl0AwoG(#iGZ=?3Gs3pT>rEIHo+@lrX_oRBRXb4}#@Lsst4iUXxs8@m5!}9qa&)WV}ocA?MCZIYK7)04Pz;-G-j}<(sgQ;%`(({Shqpakq8(-nvsZcd3zjTd9_X&hCg4{XB4Ex3Bz5&k?{Qd5Qafl%?E9o%_k)L#IeG$qM+#I}uhel=fFdJ^yyZ#TOE{&Ivy{eW)Uek~JoM?P8<H2Pl**pod99<BSQ7@5wvfwxA<!>P9A3R*|!A&;{1~JXAgT*`Om%q1c&F{0jJRmzGGsQR_Yf01AZYQOZ>Bs(HV{bWkZ-LhEMI4GK)m+t1qph1CqyQ%13+vOe)c02&|INg3>Kh0*`#IpmX5SKGEp#MUaaKzw47O1Jq?E1Hf-;C%sK6j`ViTyV#M8eet5DUSyU?z)T<aNX?{A0s8v=~OWj_AL-?(;Vn+?z)l%7T>Xg)5oMsZ^_Ww7|qmc8RlW$Ey@Z@svkT;K!>H<%^mn_X#jKk2cE%x#2)u~@03xy)g^#!6)_<buGe7!l{+zH>ue_vXLslp_1EM#I&UQ9ZI);haf_1A!ZMh$2gq8n?t+89AyA-P=?H`!b%>|5B{YKR(}4@1pJ9$5#q>WRmyEm??7-f;k3G&UL=jAOAQ(|jC{RE8Mm~f+fm^8;BqSUqT>YCPsbcI)6Z2*1>AZdM#|%$>tS{2t5nL7iERvfGAT{hiaIPuQ-`{U^EA?6<%Tv6;s}Tp;ne8Q80sBEw6d*$s5$8Zw(ecH9=MreOSPbZ^ID^wYiv3hw%9o_#^(p#0%*xDjxv5)x3i+JnUcbyFLMqHwMtWkKZ_HAB4&g2L$%G416yy&KSQpQig^#1@&kR{bN^289TqPXG$vD&YK$c=Pk(RW~-?FBtq*S!J|KD$!;3Fq}UN=T*A}9w?b}4>ncT9~v*y1|}Ff2ku@<gH!A+&Ut&70#S&3QxcjIcx4pcFSe!`k!dtbQDkdHy$dSZ39agGgRox10ege>e;_UEe8W^=g9!EE+|`>Jl7TT|Ufwip$)LCt>FynDfCr`8rfyc6{M9RoheIBGbL!($wD-{U(k)fdXXN-|J7pw3>F5*IsEh4lksSjtfDMjG^R#bx?1Oqa4BLx;%*gZi<03u=yb=JtJ*Od@y$*ggW_XfZTky-^Zk0c##`lJ>TBIM*fdpZ2qp~WW5=54u^G#v@S5+RH1`F(?c!pOgzc<t<nUjVGl$-kP|XFh9I0S-@V7|z^ruEy+>Hk9+lp>zW{0K6J;_@n{=k@TA%7zelpYuEru~n!xQ+F0TzQ>`3)~Z(4$b&Ciz?Qaby%wBk1gV=Qn@uI`Ei@;M4?9N8lTGSv(A5!h~~gHnV&FS@96D0Dg*lcDNy}?h(Gu`_j?4*IM>fEZIGy3`67%pWjbKseE&wyIU;I0qtGX9Nr0owY<68DMcog<+&2Jfk8XaGBs(53dWEiJ_k-{WrU;aA$|_1U(0_68KiCBbD$%uL5f9z(%N&Nt4u|A6X?Kc`k;g)(y_U{O9uIWrZgoTX=v=2vht=?t1oTYGWv>kv&v^C9N&Q~<vKzfrF0h}n}4WhqfxV8LSvt6W`F&?Ym`sw8fA&MB*>2Clqe90=nrf$N+KWPi+6UFV9zMyS@IcW&66T%Dma#RPbeGu*HKuVm;<_}EW&xinkU(;O!mdk%Dw$|Y1}VA_KZY@eA?x)LB)YtrYFH2uy_-jtguSPd#tAw4EH$jaRVb1XcA>WWsm^KGU@NsDdX?Fq(O3e+u{lAo?)pA1m=QhN=q6c7uJ}W#7*!Z8E}QZg-mRrrR6RBI{!NZh;1RM-PeC<3~3X)>rq?Vb&GeYS8&h{=id`XEZkZnV-SS<W&@xmAnC#~HR#nI5HSL1mLOF?7H`p3D|J<aJF$*53xwA9at;rYx0;myek=oL5dHV&hoF4Kl^i_e-A!uA&U;!1mWCfvsJUunz=b9h8frXL3@&hazV<AjvU_XvCE+WwUNlJWK_wD0cIIx-+gOQ$?%&iJ=AEdktWMEc%4xoNL{Sx4f!Js071zI0kjeo=EmL+jFaa)gtQRt|(plc-bmZs!#KV>FXHu^LP0Gi2klH3MAuX9E83RTh3@P{mDgrfy%84R@lfCc-#P`Weu@FVh<M0?LgdsPu+1borWy;BXY>pA6kG^n#SpSnqwQa0A)ZlNUK3sGQ=mJKk_|PV-%1|KIWz1R-`Xle>ng7F1F^PqA!hq}mlU0~4yYQHLYx0sFiv^EXq$5G(2c}0bI|{aH9s{m@WRC$|*UyJA({fE&<*0aWK%hYyk@~M#sC{Dj)dEJ`cSAQJRGuz79!^~UW4wGAMwjrB%dZZsA@eu);`EPE083-yi((30hA#{}>g5;$ki)USiOCm40j?%rJk&Fx>_KBp`Oe^+@VMBqrAinZvr+|62;dEs9tt=H@-PzKoUiT(wc90SGG7y#8NWO{?p*lA0aYUZpl;P~@>hzXN>;LX)@2S*CFBp2AjG=Cf6AodCxTJ-PtNNX)v75_oOa-0if7ocO}&6#Q}G0>aFe57YIZaJf@oUmhtG5#s8`4`hCs9HJP&r%XX3ilLX8>Rdsq(OU6fCD8_oH-Hwcvh5bggF;6&<$2TnRfS0Pvc0`MW&>Tw#1#`Syt>6-!q-Lm2SKDJspZg5|YQ7`IDi(LBdF#w>{SOJYAxCXpCXSN?e73SbN8AJp9dWhBXi>q7v3yrm=;I)065!K=x840yYZm6x)+zbBK2qi?Io?csfwB|Kj8xmj<53G+3SloJqPTUMWfJ=i$u*CI%CWWU3q?tyn2o8?&1Hv#`QLFeQzJJI|Y%ho>%HbfZpEMQXqskx_5cDF~pQQ!4-U?;NJNPnjd`~;R>odccokW){q$2xLK)5LhbOJvFmMNsI5Hw@lz4dO7<(Dx2BN18cAPn+x02e5Owa%@!63v7CjX7~Zm$oTz2`#X^=4wS}rMb^hWT1ClAnKC+9<B-i&^=aK0#a|3V>^`(A_FkE472HroKeYdDu4&;a;#IsE1C<&`h-Ohj)mI`E8xOkUodbZB|T;yhs(GJjV{P<elwuMgefk%oeg&PhPY$R+gMWzsYmW^tYnd_vTy0*0#gxKV6Ra1>$H&C0@+u7gd9Xg&1-PP$p^dX@>tx)y|W;@eKJFBHMl>F!WjUSHO3s$<MtoSkq^QRM*?3}E-bSda~XqB3|I0ZaFQ|pdf1rB+4xuIBz&yzTv^~st^ZBwuz!QlrU9zRm-uH39(d`WmWWVCl%8^?RsNpJJ+~bbtZ?VAJe0ff9{2V|!9~ItVS&~iXA4^DI)NS3|AN>3_#63y1x{2P3_ph$s@?j>&NwD&u)xJ(a?}<EkweDUD}C8u%}+8VjUT^&B;_!Mhw~QD4F0ScI?M{#QKiYn1h7dmZi|8g!6-Z@(L%<x22lqa3aar8FhKqG2Ehu$7)7@v`ZMLoycJyD8$m1mxdz^w?kgtuZHtDZJ+FlpXhrA@hmQmq8EI4U3!;LVoxC&9*5L1H9hcifMt1$s#}b=Y+1o2+6)kI%_~sG(F#((n4;PJXlHkW_N#O~?Jrqdr`?M?~ekSwNC9?^bjD8j*;%N&@8`j+oMWt&mL?<ObeMYiR`h)sGb&oNYtBgXGJ9%gvLni#qQ-rFMx6BeCxHIs<ss2jFj_Grk$#>3TMJmQE_HF-gG#)DVs;i|r9Z%|+1cJT-?M{-qcuKj~7~%|~lJ5gbDZjTp%^YxrJMDZ>7frzQA!rdHZ?K2ZXL|&p842@Q!pr)6v4fv~06L;lC1*W>UH-ZRfFD_FXlp8l8!_SwC4X%VnUD~1J+GU%M1(&#3kyCxYdV;eJaFp>pc87m-I~FYl>ZF(5w-o0-|!msBD~OOloR@JhP!9_&HSJ24-a006lJ34FB^c7k~KURh!a(6k_ZF^1mZ4y4()Xe2a9X(`24Cd#(ONR^L&{o$3{i&`TF7NWk;>RFkHSm$hknBy}8YOg?7dmg48MD;qAK22!Rs9Rf0IX%8Jcz*#5ZDlwusPkEZWc$*yC{k$Do|@Hb`y`E{5H*+O?4Buh=VRl(x0CW4B&rVrYSnh~GQgvi7@*_iBi^wXJ-(pW1N_qn+qY9FC0g<Canen;p+ZutsxSnd@!)fnAC^U#O`=Grq0G`AC0%q;pQ16)>18_EFSpK>+;owpkctf_Oi>g5r*r$*$#v4RhLyuQA{nvL`IrF^YdbB|KfhgEaN@dH1c>0U3MW(rl|VQsbT>cH)h*s0>HSf6Wx7pR4*LRiy7cd}tNmoGC_Jz$9CkA_Trkrd>C8e?XT;iy?M1`-&66g#u{QPV>fs9B{j$mY9iy<us*3s?l=*w^0+ul@9<GE)@UgDx*YFrIs6k`D?I7WxQf6cn|My%Q4<S^xID=^>L%Go>YfzotTA*p4m-%6v$@8xG~dx;O(e(Uh|soGH<mdSuoRsFOcaY;_!>X`oZH(;D43<%9>+LRa&u0ADk>eg{J726pGKoN4wB;UBePzc4B1r4lFGaa%~~&gFUr)jo#4B+v87!1vFH{l<KglC^JH+<RlHxwClnd5N3ihfIzkekkaOXY*3SJ@MP>etSL#w#_P2-rfvL!s6SUl=8xkt3Et(2gVU2uPw`g0T5`$3#wv6ytj<XU7(-o7%7lpJKl3@?H*+z`o5_!EYtpPOq$Or4}G;>z1i8MND%l@^aCo!vml4FMU+UG^FGlKmq0P&^G&*T*td>=XVd)=9dPPl>cQ_ySKPf(voX8DdYrzONCO>hPj+P9-Z0mI&Zog1cyknXN*TaBI%)Msl4_2N2i&R*SASN}G$TlZIoR<ud+K0*=$Ix&itC9(spAdPctzPD4R?u(TWG_P`j#w)SJ2L36tJbc2;@m1V}F}?&r0kMu=$NKeTe-`>-!P|Oz>d?2SE8LyoUJCPI?XS9olNRVejXa1rDCqFx-dP*ReKju(7ORG$@fyT)>r;%4_?oQZ8XOF>$u*_QIMNbE9cABFc;U8v}$}u{{}$I-VymddAJpa_oN|^?OGeBkpfe&O}Non3P1P|1HmF+zk)}gIsyWH6lKdts*0z?@5m{)Nrvo9L3}T3r?5YPn?w%8(7w+;4rNyx_-@-<JM-(g$yVD&<%DZ0uQ7qr2EPL{3`_m-D96+oj{|#Z2{NqoCfh*AQ-nRT6Qwr<`SY{EgK%}53;JM1@o4khuQZ50$Ih(s}S1~P@Q&s-}5DI&j{>+#;*kOLFwUYmXG_CwRi0RE?lfHR*QQ2fM~0fg({SCY38iQ3gtumGFNr|!))(naxW1YsQsGSHA-EqdmeT}s$;y1mdF4B@Xd{Mr_dL`D_r3L$$BNeetAe?QzB}>!FK-Um2yWFGMtvQWKGZuD|R5TIZ*j_Nrdr26(cz%Rwx)!x%dPBCG|^wTxry2Z)EzR8X2FJq7H43C$J}DM34bC-Edto=2pf=w<vqh0huLV1_h3kS?usVNbJnBjIgRqfrU8KZMXE;p6(zWs}a3C#gEjqA;z}?rz@?;)npbP_HL2Q)J=co-$+cHUgPP7&n82d24`r5<N*T$h>baLO1Ln+sIS5@=|qT5mmpQ@dUxrG1jq0j1~BFzA9-HHGYNsK+|eeb9gunk;CCjFm_fdjB_zL~i7#f%|L#<28~1P=vG#U~j2t*OMqv3eh{O!oe1@t?LJ5H(wN#3D>nVPcwhsP?X)SGmEY^_-!*)W<L^w=Pii(gk@BTK#^5Uy8DG_f{_t7!6vpxIsEd2gHW?ECwbEdSBgp?#xf!{?fDmI7UP$d;9Eo&!bgHNNHO>RA>V?wlqmZIXi-11t<@@+CM!=yU-^8_Aa92fFg4W%Uj;=r&_3*u!bVv*21erLh?mw)4{gTTx3>S@ckGsu5Bke|5{GeOdoa82mzwIX8)btia+%tK!9K!OhPq*J#qgJySXo4i&eu=?F@zGVJJn+jKQ!!3vnhJyOP)GNh(q8&v&y*#_6S8J!2np?f67Y+!(@%NIi%XT_sJ)HL~I-=*!uX$6rZ_(w|)th~%t|)A&9T6CIpRLME$RsbRCmiwzQXphhf>oLP@;&NLv8J5`bqEOZ9xo2Fx5&?%7EIPsk1z{^*6Zct0#LXGRlK4ew@|WwZ**g|i!LNmw=9P7j)cY`9-1_;rdSL!wgf$5?DVU-c#ISWun?I8ptQ@eikZ|C+r{widTGb6E#T89nID3u(?rqsnckt7MQGBY=7-miUHt<6otyo6l4tb-_3YT@h163X)R@R0v-X$~6-*~6Fx1&_Ys><;0y$VsDS%#sw(kE_wz|%K)<p5?K`(j*>=&i1{Y_Rh`rZRPv4j9o?-OF81xcjEK#44)IJrNN>2Oyt)VLyK{FF{&xrf=CNv=hw%+ImVGugA8LUtc^ttXL0L^>fOm{_EH{I%FuN`9rB*L+h41~=LUcQF8VH>r1k7*}ykCg1UE%!M|?i8MaZD3at^(iZWU<<TmMCVNg(8OORDO?5U7fa0;nrE4dx%8sG{Zq@OB>Q$a63=2`YN|&!(Qm`Eu0n2@u&xH6#gO(7}LR~ez{hdg29C;kovAEI$C@bp4nmEhSmHW=;*@fVY5~{y~xwa)72X|5MVHTr$G$dnl<^ZN}@B!SJR!qQ@vQwD}rJ6&hRiT$v8D`ODleELWYHAxAKU|mU#dG>e>~wGx-N(h<Zrc5MW`U8vDN?l^?LswppHBugu=6MUSh^|#QsT07bP|4;E~W2uNbDqCB-QuRF!{ULlE$HY#(2&KSXe$h?v#saDxJK$9c6u=|DDMp(HRO%Z3wDGAq||BNN5t*H);VLIWQ5@(lh#`GBAjvi?oP2lrxA7rRyt`K}pVgDV~>u>m{s};EonXAZU+K{6iP$v;uWzMwEz`h*uo|QW{0b(HE0I75b@<ePVxk_n!zcE&r{H1W;C6G=aM6KP&qJxZ+#|B1jeb%3rq_Uz?=6hEOz+FqHExotG3i*=Rm%@ze7cgLx-J)wX~NLPztbM~ai?*}gNjv3!&3lPd+1eXvM@v&$f8UlI1ChaS&tY1lq!<X&|yZT>SmSbr(N7Epu6$9gm-uiFxn0W)za&ay09;sX6zck*|g>bqB4r6=zJv;ZxAG2;43C?y=Zejq5ozbEIMMQ;NV1TGuVCy$GkVm!?plX0;4Xb$zz@8O3UiQDs=FO{B}+8uOAb0&a7GMWM9lr%Qc1iU1|b`IbrCpj`N-e%%ObXBvj9jd_Kl(GX4TvAYJqAh^{Bn$;SH#9abQ6w8lX_Z2_l0Ezf{YBVgM&L*D`bWndw%G0i=nZbR`hH{Eoe_S)q5LgU$KY;z*-Dvj-jn)IFI?+r85i9by?G!|nSz0KuW%ho+Rxm7kD+Fm(jbJUgZo~HHwezei=7IKrn?*n<Rvx!1~-9|e}vSbX|Ol12x1telQCP9&5lWgi45@4TA_iV&?q)hR?yxzGxShWu)hMcrHHoL@Z{pYxA;E9<g`t0uY0tvS4IE%iyi;IZ&NyVZ5r%gkMJ1Zy12koMjG@%iqOHK=~#7d6>w}-livHY|4dv*>8+chl^ddXNp<0j+2hCDlqlxqNwV(ci|;4*@%{n&T}CfwGociBrU#5b!i_hI)_{%*jnEG`{O>drt`R7!MeS``bGRlw&&X)kB9he@o6aG~AncpR2l`G`2NxzTO!r|KZ7a@A>f6@b{<&&YI?@p<UA!|aw_|i9&m&I`)Rst^i6ah{gt(tba0vH3Qe%C>R&#w&&Eb4dSQ|2xRAr|CU|4a_pNnVJu~Y4dy7}R~jtOBVt-&p53t6d_N=#q~(Ws}UdG~?4gU371sqDkEPT*48hq%$!o2xRLSA*L_e~op_%;p*@N-z6{ZG1&6-PjllC3YuH5j&}=sQ>KopqK58iNQnw0{fz@dI&@k;0F6*TFW1(T>;|@Z&ZXNQ)=?04FhX=SuW!)&_|vTZh^+-ibPAs&NV}kZvrkj=df7UL+fa}ShxblUpFJJWD~T|k~p#AbAYZlQ>8jnMX9GYCkO)zg22uEDfjhx??Xj>{-VG21w^PiI1CLPppoCj^OsgP>(_TbB=CM0;d<@`zS#4rNnT4!a6(6?lK7EL>80+rLeq{vr_7}LEvf<GGt7+lX2mB=(J`GYAU_%>u*7;oYUg1IEpS#}GtYux%WT7VCJ^2{2K$;fGEyJDg9pF+^(kCUZFPQnEf>T{(}^#P+RcSwfA!G`HajqvGL|%;9V$!L*mc!3n_-<z_s)E6h}1n|FKcr{LB3n4%?Ni}Z2Uq2n^n$b9(2r~i(gG|u9k!m_C6o63bPUFWE&1-;zy%Sr@t3Tk4A!I=|>+C5+8-<Hkc<yphnDH0NES<UQ~KPdN|_XO`B@v#&-}Sw`%3mXpx-IDy8r!lEfORV>QOz(&!7O7+^-TZ^?%$&;Z7E#iX>w{`-|ekT%!fL_yo3vVXt@awk_z8XYbbc}^7^eRSwDeOO?{PMB+5Fb_aI0k|U9hx-EFks%e>Uw(W~PchFLQPI*6Ut9t2pAw~Fw<uk&fuZ!5`xd`brg=Pq-W1fK$&kCFl@Qy!A68OS3PX>e15>ohyXOOY{PNjB3V>IftVOg8aK~g;h><ELvyXMm2=oP`LFc&}BCSJRRr}S9XubEu$kMxB?z;d6>mh#bBdiu^zM2ZC$k%y~6p}*VsXAm9%>iyhW>4|KA+v=az8ce5p&4?I+qnDZfhc2t{TP(bD-@t>xbVCba;EykO@&-<RT(>sxmv<vS~CYD2<t#H?=Mpjpaw<!R(jb1Ei7Pk#|0}v?x2kJ3)UK>#?U<|A8|t`nGlX~={m#Vl&psoRvWwsl5Yqq!`JpHBpl6U*uucx!i;Pe%7aRO=&>DC5hsD=J$6+@uIHHqzWfKEiU2DM3%0@j2XC}}NOlf+Az)_W(UyIYBhbnf{8<&HKh~>iqQfhtsz$P@{q}Pi-63QO5|GqPrJjua+1*8814mxUJ~)+8ap+7?qoLX8^+59j1E^3lj$^vG0+Fh$+guqSgPX69d*uKb+j)?aA#IDaw6yONF^QtsRME0V=cAqM{wAg>o4qx{$N9%SHz-w<u|)-2wtMY=Y8k;glLVS}(nksH_Svk4#;Nsn(v)H8yp5PstbYe+QL6Gr28*m^dJt5ee^NI--!2s0j7J2Y7{4Yd3#PTJjPlb+3ecYW2Kl}sYW#Gn&y=b2;J^z62-iF8v(p+|&j~4lyTh&6DA;hOzqB}r>*~YRTR`SQO~av2>jC&w=6-qy#UPE4dA)1ZYiz{HSo3wbCECUN5FXfD^F`s7m`{!s#1~$`rLuH+y^YDx8=~ETj#~RV&5n5xrR%Ct9Jl2x3^OC^K_Y@w)T_iChrG4YmjgMr0}c>+TyHVL36b%RzTV2z83u`Rr{RsG#2n@VN9~=;2o5GarBg>&HsWAJTVQolMt5XG@*mIG@?!;4L19-8nG@%+0weHCTR(+nv`Gs!L~KkWhTuk}aXLj;*j^qZrW|!d<k0w9aDan=xHD2cWn{8A*IV!f;!?KKD-|`-{tCaa-JIo!Xa3S)q?&n}Y3aRh1--cwonZ}Cq9*WSY>6ePD-6hNTd}2r+N7Zq!Wu#uD=}-)0$R<FBy$uhvgMa#M5o@<>1;@y`SXK|yOlyOGp%c!Y$JP{E!D6qQj@)ZyM_{rNLzF`$%=UWG(UOHhO*crhkl|qRR8L6gGXXI<*<E2o7g<vEp{^9DG=OHN`$X~?<DhY2xk<qi>@f&n7E*zYScilO_wha-~EPZ3JFhvD(Ed7bod$>m_9xVe-3y+I6~@>FgRji8l*#TggXR|=oN1^9ra7<mR=caEwIWHF_PEdu~$OSDP4i{5PyDqBc}ruyd?)d)<Q8>asUfFVZqpSbK=xNxn}$hq`=T^w>K<<&`Z?Zl5^_cpXTi&55%d&NL^krZF+GAo5C4``&r@FDyA~GwB{=1Nj|_XaSxHY2L;VI4b=J)Z|?o&55@d_BZ%NPR+Nag{ZlxF^h-rRU|Fo;gZ3f$0!ldQ4s_r*O;cA;ulDE7_pbuk6cGVC1vNZfywj}S{jMSPoGD^t%cH;OrnoA(uXiJ+0ewN`SPV!{v?BGMWW(1!NLu{PRay!j7g+?h=I2t|Jsg_qxDme>k%<-g;Qrna2KuBjayAIy)s6mGj!!WRnrk>WH&GC$j2rp|vg%HBE#Kj}Mq@|x5aP@I^8+&BT-nXqq<8Sdj!G^i5-Kzv8z~$X&LqpFiMM;&Q{SzZS#%4m?&_|yc43w{h+*`1X5lc>&1-Kz|NH^dTBDzZ$3kh_R?|a()Xrk{G#JInR4uGrbvc#bN=-&f)~dFR7T_YQD9M9-=L+T4;%$Ysl3MKnd8h#PmQiFaSLAGW;Ia|723a|6X$YFV#<6!M-$ImK6R`da^m&&!P)EQEsrySR`g7OPZuy{T;`#N^%J7%9$1#^7yvIc_nL+Exphr1V@WF%Sm`JEPN!=v&5>Q9k=nu7^a&zsnae}D4Vlh+^B~}i--Jv#V?0FPzzI#%ns)xM;4?!k{?lhv+;oQRB@{E2Sb%amL^7_GWgRrJmc;A!s3}Bww`mK+p^SQPC-wnOWaJXz*I(MQXXgLD7-igVXY$RWSwOny&<+oR3q_N$a072$;wafjQa<y$Dd3=jtdhujd)osG$SPfRWag4!g?maz66E4N}8Do`>cdI#IM)TR?*Ho&aK|_NT>*g2U-a#fstxLxt`@MJ+UrZ~pKGb8@aCen@pjE(lI;1R6O1(=fQHl9yQ6z{&{JN3IteE_fbRBKRFDeB{fz}pe&gcaAu{4Ko!x8UhVgWp7p6MDw?!iKE_D?WKSF&SX8xYVmIB(i4fhQOkNDg4dsq2qlqDtsQ>EdQK$3<Y-e+!f<q1A~^L*LrWGK>o!?#N&BQY&PLkM}hetavTPguJBmKh`5u^?1fjzh(hlZN<{Lh#Iu@=Q==aRVN#m3*mPl#?<Gso$o}_x(Iw1U$lwp6IAje9YLkF^)co9=OX!m`bq5vX3W?$(TErA^48D3>!{=<IcJ#C<lvE90t5VddeA^1|4RvJ8Jq||)I3vXp=LsGlC#u@Q3ly#?VD*|DB6bO;@S3&YuiDGXG#POUu(v}GDN0u0E9&F`r4ykr^t|m!~@W<otIp$Rz8Y?Qp*w@qp<_s4cuYO$;(o2a5Ss!8ONhyg*)rDZ%sG$7WpI}Vyc{oWVAE7rqL*RzlCn36Dw+H?R#UvpUl!4%BgTf!kn7YJjWi>Zz1=SrQ~xp9Vqn5Eu*Vlu~MkZ6<I;!4P}W;sNcLm_b&#?%sW%0$7<kuJ3<&GDYA2DO@}(`s(BgJ_~`<MAx=|^K>PzHSYoUX>13ynV|Ff|Y0tGB5pj99x{;-vcQXG^4>O&o^ChGmF=-w8G0UejG^3uAolSfh2j8m7p>f?~=WASwq#bR26~^sS$u&zJi0pHe>9u;2BxW(olw9{t{E#8R^Ae^<40e>cTSUv4d-mmse-NgAo02Iw-RNqG^)UQtGY3GJ@V->ZHcwUCpOzHEVdILp@xLjiMrX>|MCrSO_aFNvd}#)uIL?U$d96aWvQ_JhNjln~tJwH$Y22BXI$t=gvJ7NL6Tg|?^>*}Xn<uXf<7$4<!M99k_8q&P`K@OP6g*d*`rY@PrIXe3yP|0pR4>v6R2S~@NGuN-FHhp_*JL+mXFOHgc(Wi6fsRHEyxnkt+01SjylSxg*coEQ@{$$7aqML_WmoaSK?}b|iZ5m+b*meoiSxTPP~HKVmK^cx>JV;Jq>Ei=X{v^RSEi8D_vUYln1He5nGP=G6~Z#3S)*?oT0{N1)EE$h`52#^)U&&Ez<`m%oIvXdEwhQ@B?nM%qy_CAKb}gsTxI>S)psWraqOj@EvVu(Q4IQn!h7!I^1?&3Aq`bqXY^Gi-uHj7{U^~e{wkwY(qmlA`^HAIz5+r-m2V`ZDtC=1_bmp_Rm781l7f2;{<eoDI=b;j-K-qon@~LEI}>pImTO{NP1@bt{%nm5A%`h{>@$dA1A)MCtf+c}?P_pMi}R$Ne`vSrDU;hQy;j~=i~&8Hx$9FD!Ys0loiJeI@|!w$Hg7+NEb@0nBK=WT+%h)?94?uQtf+}a0a0fzR_T(M^~HCC(wTh$zNT}S+uaA&eI)OKK^Pu=w?Kkfx?*7POQ>vIC=ne|;b|7sEDx-7?hI)Y3dwfL)4HxXCUp<o?4@jzj;zk3*e$gv232V;2^cZLv*Vtt+qaMBD|eOIJbabRTp{-nm-XnmXs)wdb{-B?Ev@*1Tr?m+bY)fZVQS;ora%I26^CK<^DF`uVz^eshP2Q0VB8u%azEg3;LL-2P>igT5b~?2$sM-DP=`c%2nlbE;x_JFF>*m>NyjJLno5#e(Ggs-kMQD9z%WFK%M=n}OC9V^hx(!UVSS4(`kbtc;I~Nw$YBEeg1Cq#9uSO<owzFlFikLMsmyZC#kMAV-bB?gqmP0%-1Ym;n*-0XL@vHJD5Jz>F$s`zgaqOqXGM1zi2kV&Vtux(^YTza6fl`rfV)htF<0vJZ#=FbKud81|IohZfBlPc+(ehpV61>Z_*p_tRMmV7M8C=|w8s`I@`546hbw*h*-Q}>bU@Kb6I>*_NKA?bT*8G)g^Q?7sr`Yhap<8U$s?gF7&(J)bi6G@Rt6$%z?SRc@Lg^i(yNn6F7Q`hi2bl)G8ce75v3~XixqR^)TuY+v{#=ANw(->AvRzfsy!ASn=4_i($E;uJbegnW}$)F3bLU!A0#HOK|*3%dhykJ9wc<$mesTxGVd1JQnd~6d4nRl!?++EC`Oxv>|W1SCh)8;hH!3H9X;cLD1f$~c1A8h(}?t}aJ+3l341tv$XW_iF3$M3`MTK~h}kdJIn%~BZuu`iYdwOH>I0!&`8r3!(afG+t!=w(HxR?vyKyY~gmkUBb1e;Q(|*{H6Q^1*Hz2hh9a^ypenTpvp)f>{Pq_F7QMy0zi=N}!Tt&FWvGJ}i8ZJ0?`m=^Y2KQhW_?pZMLuX<0=ohGYf&ynMw%iftPabRobxgppT?)X72LxL?DbtXED<S$Wh{US0v4+iRXdU-0uw4|p>7k_gwroIGpH1T_Ft(wauD{%(&qEW6S4&2F78|+p1Q-jp9=WX~z~Ok|OBTPa6$E*GF?<_&S%@ty*l5y;i^*}d=9tVSn_+ng`+zpNi~EJ>?wV3mJ4vgMew00wt~I6QXOQkgDg4<<R6iJC48G?1yPm45;sS@yeCa+%wzTd#-QkP!E7PnlWRYs=O&UVe?@$sUsX>@`b)7hWN%KlhJgxVo?w+l2Rp!oUI<1D|cMjgN{~rU05xQjb`Y>3H>hxw6$1tUAi=GQq;?SSGCAg@{KNCswF~pB%lOOBROuWcBE=23k^_R9C&&MUK5pcmwo3UHh*Y2Ill^hVgpP{$Thn`q-1Lza~*^$WNt#lKiupTSJ1~pJq(SXk3FM-|yh>isFSB2_zc!9~;Y65`!hNd_njySxDXJC93;vcR;H=YumU=79?nB64nE5ZFZwH~r*M1WD|J3R0a((^Xq)Zaq~JOl&ESrnxRf|H+i5Y#bATm;p(WK>QUX*rVFR6H;d1)Sd+K$=J?Q@j-(&UzezW_#@cD@BhQQTpXcGFl;cu$;>K<KHwU5;QJ)=K>JhE}i?)sN=({NW3WksEIa<N(^v5g6FLsjUA%M(AYm&ZxXCoI~5AnTW-Qn(hJZN+oO@^^Dd0xR@b2Iy4T6aedvb$`tp&VJr-auu7k35G<A^g?8decv>$Kx+$^c9iJ-i&b_=RyxZKbL-gWCAc*;7_&?B(d>l3vnc#?XEi~Hx0)^Z_+0?y}rXqyA%UZ*<|B=u=sn%4M+xPvm-m{Y|**7?c|3+Y=z9)m?@c>`DD>-uP*_zzL1AEv|B=jAC~wh(I;dIEKNWg|--sz-Z*`ru0tEdVjl@hXI3LU>w~O5Z*U@@b6*v5H$+(4!$Aal^hQbCJ0&+Czqk2X<~DgRlSyhAt{cyB;H&M3>&WUTATTu=xV%wFpxnmk0nZp~jV;E3n2N@Bm5blUY?}FD~lT3eJT@@=TW5+th1s51T``>)wPuA+;na1W8w@ML%eheHRToaI|xT@SXGzx@)c{y{Lzs&IrYx9D;&55Ym$;MM%V8G?7NEm$Ze4zy&^4w6;jnr64LNX$(nu_ChlY113Tlsf-Q16Y&AhrO9hQG;;X*VU@A)chggn_!0u@M_yNhMePvTrEIj^3L!;;&aY)8?d{_oP@>>SZ)OPe%~TeF3%Z3$W7Podgr1QN0$NVmb|wt%%BJU(zS5q5GP;>d%9dzMS{P_g8!W($(P;!$!V@W!;JWHY0)ona8;bqKW*of@KIs{<^<42I6B*2UC;})O+}Ug&x)js95}qZC=$*}_N-%Cph=<=4mI+F?YwKR}Up?`$pw(p&KmJNNN*LbRdrAR(Q<`zFX!NAZPQkJM-zIg8P@LRlFCI<B9vE_ny5>o7I!p(>o*ea1^<V+d#}C9p9a4fm(o$|vpw*;KqQ!PLD!$IiPNBjACIS!I(L(2sXD*tacEj&?*>y)h>j}Ij?hsb<A3Q=wf@cF-9%>R}aF~9yNveP)7{?~OOuF$xrZ#{8A4urqG}d;$1b>hH3renT_cH@qT;XWdZ~4O>M)mvO`+tX+QDW5vCTf_;>Q6zhE5Wnnm5@OBN4z9(^(;q0TmYeGE>$XX*<Nv~J7RMY(La8gmka01{UFhz4X|6my^J@7FmrZeJ8J2*pA52#Spm>8+HeeNI#Z@>5W*Xi2zE<4?k<AcfZ#a-qC_KXZ6oTX=1fAfpk-N5odF1{s_V;po8~Sy75}2><{T7y9QR&=(*SFuEm>kiF$&`rOdgL>{$dyqZh(RzfS%VaPhcvRjjrM(o5^I%F=Sv0uE&K+(BL-JT%DC0;&V0s*VPc(t4)$~`WU)iRua>~`C99Wt(F?-uBWUJU*4jtCRU^PKIf`!lqn{N!ksOP%GXWOArYC3kl3Oe#rj7Lkb58QSKoAD%(X$K9F*#9ZTK`bPFB_*#nxDdjuB8KyI7~od)31>Yi!Ym-NCDKuDD)O=W@mI{NmLQ!YO}bJj>Kzr9p*6bMgx?K+obrU___itc-cC!#)@Z1-B}$SeBZg0ySh9eXTpBv}lol!dOPdF)Q4c$1Q$VfW!dTT$yzGq>wV?SJ_~SF)~w#@wfRLakZ7ug%)Z2=*G&sCPCR6wuiu`RELg<R1C)VUH9<nAUiYwVT47tgWycM$b>@%S9;GFD+(WvH!CNXvC;6MbAhN)FtjyDCzAeCVbLGM&-fJID0cCKO(1cG*sUG|kjOMzG(=q7R4liJq94*n>kd>dpd!ky%V#WM*e7#gP4^t->yD(Z9lz9PWL&Y)AyZKspw*B14vByICW!kfUF_Jbf>b-RBN-`ppGGdBL}1US_`y_%mh@PbiKR>QhE;^|$;+d9rm9b&P7ul&!Irw3)aMT(WUMzwC#EIv+!+Yy?H?PRo~e?;u}Bk+>Z&h!YAaSuM*i_|$Jhb^87x~3HwUcz29En7)9O)}M@lVz%~ju=U=e2&ph$EdyaoTWD(WKfib6F7nw6d#qQu_T<68E_BZjpPkL=c|wf`>>@O#_tthHGL(0~)IYIf=eU=a`{r6CNJXqN)UVQ;@5+R(k0hj@ISlel+^w1W1=vNHP>E1j&TLM`K#P(PL3;AW-vORn4;71Jsi+M714e6&&|bmKse%-fwbx9d`;hqVBh3#41JO;$>A4-&l8r#BWkb|(EZF;$?=#}x_fk5C{n5~i;j1gUMQ36PXaN(E?`d*tEqk)ap+T^b$sDPWQaS;cvkl#8X1#X$yGiWDuv_t-U?!2Rq(9-%zT{Y$09$o?4atUx3Y@Id7W@1(QuwyzW1+Wyd9T~?kBArmZ6P54M^oRR>NNVh+hl4OdT4mWq!;V`0Vv<&x$1Kys30ZI`#A6|(!spBcrZ%bZ~1Oosv&?Gfgg5FBR!aX32A1fGB;xEF|op1=u$T58PGYF)zB!BXz9%nk8GDTKl_#x9J{OJ1+>J>AVs^jX`@+Kp`Xi8QsRI-Xlnl=3kX;qEhigoIo`J&u#?zF@8Me+IPk#(#1o5YT{Df1Mn{>5C6gnV~8n2muP0}`V#%lv*y`LI!zXe5kdJE5@{ER0R5c?*^SS4c~a99P4qlzVXwM?t~N(!Z6S2VJIx7vCKo2T|k@-m2)uiT%YpbgoI@Hplc|`P^r6IXtZ*^864Y9pZO~TP<%^nFHft2cL5HhV=F3|Gl*~8l+-uoqmrfXDSCt?^uPlrCoP85*7DIERYwFw(n$Zwx6jr!7%KU?KjpP-rzb+1^5o($2z;GjpNR}1V@S;lieFp?K3*Izb<p}1Se(IW51naYV~^{v=N+z07xl%==(J@Qt>{Q-lBLwi8FIq7@eKL4SzJRR@~J5GZj$SI|&%3O{0|hIza6hx}<v|*J&>4pBKpK`Kr+ymav}|`#-}7%ujsy_#g0D+E4*Sple{cGD6r4K#CkA*n1$th%KJS6nCtG`k#?AlZyC!v)>*dviNMo1%G4m8eV_3;<ne<R09oPRuRAIbyCv>CKh)9`XE9ShtUSn67PS)Qx{1|c?hY{Oy;-fP+x^ri#&0M9}20SS>@|0ih#M2I3KQY2|Uu6oGrB;up8L566FCwvipggxJD>Q8^x1>^;LJTR1~uWu_Z+F_lDHDackpx0hX^QWteMMycTlTE)!7e$z<ANXvnRCBUgG8@p6nMx7x<-o3@SFc@}r)^#7GnMfp6D<!EAhLUN}4Hm^|>Dhf)Nv4(<N9AXPXYoc#_bio-?;nSGyOq8<#y097pLdH#phSYWJ{ZJTLG~AHxlR9)qXjEo-Hae2soB;YVbS<tY4var#>a!GzXu7h-#``%^8?VMbWs_6$*|-kN3d5W0hjZ-ci<KS#Ooi(@EX)>^Qwm6FIib`wJz8t?a`y4&KT=iu8br<HA|>@GWlWf#Fa7%>V@#GR1!&j!Sdumkz6<^9eb|xtv_5Of^U>nu5_j^jo$UETN`DO8h`RVsbmI@5HKfeQ25dxIZCKcv34vBl6pQ-@?DIoR#3}O4du(^s`l3etkC4+lxk&UaLtK+BSgOBDe$T3FGDaZjfi<hdu>s1ck6llEjM3A88IYoFgRvEDAv(t89a6cwbk~3gC8(y>)C#)W=-LzOaMp-^m%eaUg~eJ~)S8-W5p>j|a4C0STD};Ym>JAzhvBC^8?e6uU<8v05%kTz)&$8tYd5S0n$75#RM}mZ{e=!OpNvS!dcu!uA5@XgfD*!n;@atob&BllruKTAbCDRBa>r8A(?~!UsIaoLIfzd{0_cRUe3nq`^h1IK_GRa~BSuytxAl=)8hJ>*?AzraQY`FZzvYCCNUD(on|Ar8Kt%0)lf>{;Ol;csQ08=Eza@W<Gc5lSnI*IVAJ^7_kM8?6LH^7cYw&RmLHOvoxmEK}kruUvR)kvoSA9_V#4MvC>26xj<~@Y+S+5Pmc}!`uyG1w;I{sKhPhOE8MX&4-iF$>}%s)Q2_k4~($&<?+$IpB2SqmaeD!y;V$(59vo*)REdEQKkR1|@>NU_v`>ryNoMZ@1?!v=YLhFjh(Z<0T#>!QpceWvt*JJX+P+(dKDI*7t@j8+^<%(Yu0wK6VO#5*6>o3=9eX7Qg_fC1PAyB8dISrbHTl{6t@_L-NCQu$<*vvPAoAzqIItCoxq#%-Go(QYF66Y2`OeMmO<on|DYR5S6e$;{Ngw!wl%PJR1T8G}9NrY7uRf-BJOcCk*r;l#W|+mL+<spXneXWm47`cBgP5zx=3eDW%E%k_2CJxeNEH3d>DGvhy2J)6xpt;pg9i~wckP;jWAula^G%Ht+@1viP83h-v2(+5rA0p<)3iYmHc8MC%Jq~G|)!?lmx6;QX?m&ft`yBIs*q+0mydmJxN^w#HzBtVL8Lw8SM(X|t=oA<z<JA#xJh~5nu|6!k`3WWf485I!vm6NsQ!d2y7Dz~8yrA}tpC9J$<w+e=(%r*WbD}*D?N(tdCP5Gz&3e!-SV?3fbO~@9=(UK#l0@AMZ6Ih%PQmdS~Wku=p!9ypt%5VtL9wAtOE@0tGrzAgGRmjO}6b)>6i7_R_P>ub;$$U;F-V}bS3my|hzpqS}Cr`jSJrr))BtIW>t-UDq#sh4seezRGthx~5w5v(1qv}pnPr2qZxQUF-L9XE42uxxH2SsMPU&QC0{uz+=Vv@CCV0VLOT{9GJ9R6hfzZwLo%YSO!<FT%{1f%EI-Bbj?VIq1A5CGuJ6^hHe<?wpP4LTGDh@NL87m^Z|ND2aYbAVo=nqZ(v*3OQd%N@1)A`c8gkJA3Mp2mKH<WCCHU)cKVD}H+FOo8*$Vh>GQ9Y5pOsbI#Mc=rr_wtLaFhNRz*bfe4kY>guOmyV@vOwY*7q{k=^5nUmp!bw)ZvjgR9_ri)8Mlf!?p7cU_<+Z9K!xBBnZPu8bEAQo^c=YkD%H|AJ)>G}ura+~5Z&GXwv0}zmZ0q&YZX|t9O!-q4Qm0;R3-<@8zsQ~B!GqK&L7vw;YLW?v@RRg@lBKP<RkC=ZyzfEZiZT#U^j|259y^F^pe<}n9HS@DMEUn-d2rN~t=$A*z=6ej5RO-D?h`;!97rWrIAAMoS_z{<DX<1|Z$ADkJ;_@ZI&ehoBRrhskOct^i|J^h<*D19=JpNrVoy000w2Q7YGC$Giqbpvzkv^$hRPp@2%L3qZpG4y>H6jh{1wy^HOT5*tkaqT-Z4lDTeuczWgXto*i9$*5#_I3VS4pKYk6=PNJ3adEVn8<*hHgx?5HP}=DnV%SO>=^r5-%LY=meMcX+M*BYqUL4%|oaDau0$x-2^!Ttjf=Mebd31s(8)e+ap~E!j3IQK(y0YnGG)%7~t5;2|023FRT^(!|OV#yv`zEich7#MbEe6%DcLp}v={|5kL7-v-JVY}Cu_fQ{s?XXNWLol81?>Va!aN_O%c`f<UOV)H2WHbjsSdWyLs#POPb^UJ*Simu2$oHZi5CIICb^Z%6r_AN~X?xA=n=#>hyA;OP{w4lf7ms?OG1GL}SsTa(sJc_We^6UB}fn3sHaVGSVyYIU|%gmU8+Yy&B1zM#BNV~-R-*WE+xPvn{qp8v|wk~-USB;vfeh~COI9yn|<GQ=>Cu2+ZY!98+Tbru<iAkj*r`a<efi+qK2se#i$jjAZAWkDniZ{H18l{K3!nxA!3I+oEIE{3GDV)>6<$`jOrTN4DU6L7624L$*8YY?J(jVEt%bGJQvxUZ}qXr^}5L_hLHf|8=nt==$F^?X$4qs|APh1U3j&20TPBDf`yK8-Y3Kga;bICn9=O45dGV+Wa88(X#ONg7PsS}VGlodStPhSQ#A}4#3l%mG|XiYdi6k|-R$WZ$E@icEX(2;BwjX(@m89<+pJH<K2j~%KHV96VnuWAhBAeqZOjJJX0%)i(;QGWm27hI3Fp}E`^s8qYCCJ?7YEoy0Jip?JuE)P)1ew5#{(3tu^;vnhZS_A|fL6qpkZ4=lHbqp=c=hfeqxnsy`Ci3?shlK-S75?1x{fZVtRSZH3SDmWm&O-b}NNK^(4(TeY!;BaL=cYuyO?rv@i*EUaZ61Jyc`PI$hdb7DPW2|ds0Nu^fl^IpA{#-et>?DmuEW?2!a3<<LC;3`aD?UIV}GooNi?aQ^2AYGVe2`4p>d)Ru#wsU<q`Wn5u%XqZh(e9U~iL(StqM<nqZaJsU0{H)1^IBDm4Ri?|3>vrF_(5x=IIW@S*+D32I1k&;6%n@`J?MFr*`cR1I0CwV5lcu<>-D4C{u{S}X3XRzD$ov>wj33|3h(@iz&95}YA(RLw_t_=m0VT5v@KKavc*m{lnga<JVK02B40-<E!o0V!f}ZOAfYB(U3Z=vS+o8}1BNh{XDqV%V%!<e*BgF&wf&;y5}w9bxr*2N_T8gK&AgiR{S~U-v3jJT<;09LpZpSXY?`5ZYlhH*vcG5ja#)Xp8_9rFhH1z5rF;5c~w$C@+&r*<eJJlf_~iIPW^dt4VM%!b}PEDM7WERL%Jb_AO=+A81Y&XKC_*pxQ}|{s7kz7yj$Yp_u!s(L|;AujEX(0hq(C;tM)9))FzS%O=Qflp?{%bIfe-jD}R1FW~2l{d&!5Z?@f<xarXhyMW#6o9$ATwr{?9(F}k5HFVNj(%;nIB%qxFH&%y9#xu0OzyPL}?8ZlOUByvz(0J6@|HgqI#5R<~(yjRgEYwfO{UdPXq<lV$$+BT`QsISD8vvtcUx_i~><j;0BvgO|Zvbu)xWgP%0qUnCR{?Ri&Fx==Nwe(oSAlh=cX;A*YM<3f5YtgK%t1#ROW_GF8V+42TM|l>hz3P5Ibf=qzY|TsA$xcT1uShMkDS@?1?U<}_2eFECaOYaI}&y{c73^<%jB>Rr8dJM&e=Q=r&Y{W0I|tmn3%3O?(-6~D7tY8I*5b#?*cF%H*snJTk!qKcWS{&8!sB|Aw`=d$b7d}%$gq0*?8#au3@y3C#`n42(^Y(063QG&eC-rru$%^TLKJoI<fjP;F5tFFSH-Kwe4J#jr<RcW?CJnJad0S_a2)T`CU<T2o&-bxFqln(ENGWl0+K1E^_3dLW6nq0Yf}+dqrb?3Qfm>MUG=ipBkidkQG-;9#OVr!5Wpx%b;mQg9K-ze|{aDBU|?#CW$1OR@{+5%2zHF{D+>Smy@%Llv{mMT<3fy|JElE5b%)&@3GT&`(?YeE?7MDZqd=AoP{~uW6Je&icl4RoBLg)6jGfwW=Yf-Oa?V;LsMVln!#g?yJ*3Yb0mm^oP<T-=BX>hhy`*3MV|=$%iNrDn@c6@5*rall}cVI%lT6aE%Z?uh9O8mH_a4SoIgY;ok;eSP%mIa$^?PVLTStKJOuX`N&g}e5zy7E3vZjCze#Y0Gy&>KS{8hPGeRAd@g>c*bik;^$wCJQM5?qUp$rI8rfqu60YB2Zgea<I-h3l&ajXq_z400KSOqTb<BW_^>=A2F$w&dTV<cb#r>7iPqdn<4D;n;A<y~uJyQNqRUiWx7QP@QaKsdQy%x$04<pDrn^U%P($4I|3@sY@SkVv@gpmV2?Xt}KcLO+5(<M{fla^$F{VzQL~P!Cx-_EcIPBX!JLf0okY^Y6a&F%W%$Z#qt}2PuU4q4w7S@?sLnNUD{c(X<pz6$Exv06rz~0<z~j#F3tgEFIQ_J1rFLSIVh|dTF$V6C{9ytD8IZmx&fiKZtJ(>DFO<6-$a5Nv3K}2ZH+=J}%#^CG>oSVR0c%cZV>;GXtp4>}^&gG2kQIiiIj_Rl52}=j4a=xhp7lYR8a6-;V47X7vDdaS$7D-rE$IHZ78rU`o8rV5BtmM&CKeug^X#Z!g_bh@XIoY(UFA3QEguRmCmvVXZ&so`Tm-&&KAbl*h0Z8s%5iI!UJ_kW0g2C7$_rhaHj<1`$-83vuZL+Z?i}W>TIjluzgf1{yg=__Owj+0rB};GnT~9SdRxfAUk|vMI|Yj9enyN@Ukt)0sJKs%YANPOCV&?7;Iz2^Pm-V1Tqw^T^L<Fl_7*M|RsnZ(=O#n};VnVqupGl*4|$h(f_?;hd^Wjm2Gw&obx=6v5Y!Nid%Z@O+|tU*-}US#d=h382EPmNI?@+wa=ND-mpkKoWHoJp-_8$fPn&?97Vw=!53Y?C)(d0Dw{q56_#JeRIQi8A>9lh84p?Aq5nuG~B~1F9jw57fU4fN8=wmQOG`+FD}Bs(H{Y;NL_JyF!+OZxT|vg^K)WQDgKSIDLVxf_00MSX*@w0gmDuL{D|mkOUv+CD0^XC-VD{@nw<K}*v~IkxIPRP32YPhMQa)oEly^|sa>;O-A?Q?Vsx7VC`X@jXF`c-t&WvO^F)KCS)An$GlBKhZODfCfgH^_pnDxuVx&n}YyE}KW@tp!dM;poe2GXBn@ze_?uQ|<Ic?b#kyZLgrcdRcv$DPnvw#{r(Brq`#xX7JLL{i3d(!r*D=&2yU8G-J@HlDGcov3)r`X(`;5h10QfzoWxn9+FbQL#F76dHTU{$iSr+rv86|mxo!*QZ{)DCSa2kxnUM!>FpF~|9(mPq@^8T?7AmWF;Vc-WKuRb#tG9KbXNbfdx#>gostY&wj#q(i#x@u0C2xL?e9BT8bnu5I%M^czyeaC8YqquHf#q*kc`13JgC`RV&z`o+g11T5j8JHP_=lGp7-2>;cpn?z~R(Q|23wmG9zQwyDmJpxi`^3s8jl?wDjOQAmAWD6#~Yc2xRXNlDukH)leO6rIsui2qi5XIl!^@w@He$@B4lvX0i1tgCCv7imI#duqGbnR}#cAsp#+mi{Aq`2{K$TPb=QB}Yq`bt4AFc6v3P7HL;G76MntcAxMA?i#pf>|045!E`GgOYG1jR1W7{A&E(Eaw5!5xg}$@rRc@D!Svl<8_A~#DF$tUiM*obO@2Ipr5OS%0AYbxDJQ7Yj{z8!wWk`-S9Vbu5mHyf3=Ty;QUkAuK#hoppd$)o?5V3b4_nU<j^6@6JQTm2hX)RiLTT69>D~a5c~VFn(>VEA4UxG<tcFT23X;fn-JUqCFTfJSzOB6^`n4;Q;ovzvAK3-@)yri<tz9S(<9gry{=luz4S3c>H3^l2offD(Nz*<Q8F$6N#p#T)I9xu>OturP<`?y_I~Txu5DdsfpL&zi1K56LE?>muUXXdNQG`wqpQN#@avV5H^GHztavDoo&TpkfIQ@TZ2S=ka}W;>jBS4*eV^c5lLTZ~Lt}U}ARB{yR-{;j&5~L!+&jpwAV|tqIH0nFsXBrJjt!d78ba5KKKlu&V#q!V)T#_T{jm{){^qo`XFI}sAFE0ihA!(t8Is9+P5(_0S!cq0vv|6L)L-qlQ#D2wRt&zK-Q=r~GMoYe-c5*@Mt#nNBPKWiy!qognOT{{hlE`~xe|k|N@i#V--~{$O7^&Zd{H%q9)4BFZyM6xMG#Aw4F(%DASTJ6Vr)c*4v|=b^=+~Lk9`atUVzbR!Knr_m`KthRW>2hG85FHh7FS4K4eCu8*<rCzW>$++F=3w(iO%SZ}9_4bSQKp^ITYVk^(7_ZKNzDF)Xu_1w}oW$R>ZF0@CIRViFuBhpdt=(1Xo&OMq>a-pxO%1HSwbkOR9M5)74g29HF&vs!?-f={0ieTT>Rv5Qmf0Nso`GUgnOc@A7!I_~U#r>P@yEy+)Kk?UAA-Eu&>*t7nrRiwZu6BL%h8%G@!V$*OLFquM1YTN%?FE1Pb3@`(@w;J5=Qh>oxz}<DlD@eX|khINkD-@zYoWv-*qS(vbE^g$0(wwo!w!`Ra6wAh)@)@1@Y{X$s+)4pfZ<RAJk#oR+EklH4u0)^8p}4ubaGY5!?{|OqZiBZl+_th)VN+Q*l0=GIW&1HxN)8IJqQHd!hX9EH-*>jwRN{cF$96VApoCwX)*;pBJoM{+7$YeAQ+fu8`XQB~)ad_j)EzWafw39S`;mVt72`$L0fHR$!8-c;`$s=mm`F%)RJNUJYHE`9e&_!iW4rl`eM#Gj9%_TAtXdO0tT_rknlKsHtJ@~%$@lkne^l&G({9f95JnoU5F2yq9@Wq3VO6<1cxleJ^1aoK*`wmfikaR7;P$#5Jx7SbFl=($#<j?%n~a?ju|7{40i}DcWpA;+I}aW8p?BQLBRu=O7c(wuS_WXE@<KxD;y=j?P!t^{2VvYnHdC|xv##vfXg1DG8SiB+62r#VdU|7HdtT?oIrH79Xk|(~=3iZl>U<g38XZX)NB@1HdvvcCDbT;~08=4CKhYCC$$C1)hLG2Fo2Ru0zy(PH0xVS(`!JL{Bwa?X5Y42lnKU^8L)YKMSy@V2UUv4L48tBncXw!?-E%gr`I{nWG*-r(YxA7`+Qzc7rQv*NTIeHV*)Qyk8E`aOgf%S7z-D_{_g<SI<$r3!V?^Uz5Fc`5v4zRjK*n5}-saPY?B09@t_;QlzV$Xph?&@)Px<w#J8NzC`YP<1JJ6%g*G3ngRu@L2DJ*m^x0T8a?ppZLdWB%!pcbg_C91H6D73B`a0;up3Bhm<;39UZ4RWrbcgz~YTUkjv6~|GZ8%r>Tv9EtoyV-ILLQ3}rlWr9`7J+n*<fwGp_6h)VFaR7hKpc+=<l%5Um?Qz4eMI5KP6!f&2*buOX&^F%0SU{n49Xy44Pc-Q*vvK@hE8K)3feXWSTCa~T$MVQ{33GK$$7-H^^(5Xxdl{#Q7Si_2-OJaqX8-3*BQaLzZV~#hW)jZxjJo?{x!i3W!587xoCpgr~D<5E<&c1xk&xKHUEHbq(xGeFPU@K8VXsI2(gmHS=!U@xb850VHB>Lp2tnR&$18Bn%u~ttQHrPz!d`C3h@WpO1H_|kvw!g2Ou`_#olgbY|br#Cjk-`!<A*$)Ks{-!ntPfp>=?Quzh6%N~}rEkVjAEk|Z`Evf%6JLn!1~n2-o;{>)1^etQJfKKEPFx1p&*U};|9d&Zx&T`kBY$DCbSnL_XO;f`E2e$CQ_bE+<SX7@d+nOy6g6@zT7vln=2$P`NW)#TWO59$T6#(L3G&ih+N4-f!UYsQLa34#2>ad#evN(NtO*6o)l&+@__+JZl%KK;2VG}CwlmDdap*n&}J4=ioe{!7MsE?LjI-3@A?qI<PkXr2cZ<N)E??)8bj+D9_JLx7OZH$Y*Eoo~R7R-y(=DL`ru6c~cCVT;%Am8PJ*%4Wz#=SL(?m9@nvRJXe^keQd{_JR#a*51miH!d?nO{bKMfl!4X4@qVaThFZJ;zz~zPXrpy=r&iAA9D-os#5()vHkxCeD^?@K7V5w85DHmn#MFqeJNqN>eqT8KFm)daUp<{Gxv(Z<xl-R_eYQU+cv?uW$)UARhJ&PJieW+{FMjG_A<JvgP*bO5L<+h8l_;`>ZRVVz+nyicn`xEOy3n3u){we<4qh2v-~6uA8v#Y)&lM`>Z)LkLxx00bp*}%5*09h1hXuclWs(r0$5jsrh?^H3CDQo3g6HuUTi*~qqO9qA5IFC34aqu$$W(?c?sbkZ(`JKN}<>{eX2X>Lk>l|;e33^9@Qu7R*Aw1cx+mj93F#7sX`sc!BhZ^j?pz!IMcU6oagEN*tgh7Mf-=0#n-LC$UmY(&CFWUp&sLfaob+}ypjv4rDAd(d9n|0wz4*)yCcwrK{4vf{ZmD;0pA6@nRf;quAxmXuMM%;W|y6FfD-D84GV?txSA!k<3gJmcTh+9!sG4+<%73gH;_zuFB5emfDD_L@Ej1X>cq?e3!m*{YmTpw0tm8Lh2B@PFiMwnY3`PR>lM@F;R+*~A<{Axnjp2>qgkWN^8FE?DKBAP>^8VJ5RTnyDT(N=%RNsQwK|2LM!bNoCF$B}R>xv+GYi{jVVMxi%j3b&vsj~m(nv{HFU4<Xm@+rzf%2GofOQ8lcmp~z5*A>2fK?~C&mff34!z5MWyF!TtPhG%s&5FwLn~nbNauqL)9h>M5ao|Y@aOF}5cVjNtq{h8c^YTZBgG^vdXG=1D*8WXn|iYQG8fY4#lvkbZNrQN##<=Az%vQoB*)erO!hW24xs5HABoY!4;9{w2X0*w=Dni^D{&b+)|9ZxO#q^ia)tleiJ>q;J^zP9EbCY<%G3yMej%w1+7`~D&u(@kc%<_Cos)nEvrad#v#;Acn>JA}Ia&@ZAija!5fp(EB+q`}N4!nc!jrtLmWF{o^6&wadJ*weVU#zAe!ZW!rqLO^ujm#697nACGbo^E)YVqJp2@b-r%uqcO%i2(L_%n~)#Tl3J*uUvFMAB6%T=LGg%~Zx*@0a<`f$G~jWrHAHs_;JEEyTNcTbuS)j?r_*=Hrj%Bgx*Mc!aR@qBz>E2{o80mZuJln_@9+-$~Z^v(C3quOZNwP@~SgLxp`q<yMp(@PVdn!VMy3b$ZqB;Ll*h(^Ol;KP$FbYK-3l7&40=ac^AMB=Y3E)qII^6mhQPKWFgMaV*H0bqH34%+@|_?0t^haWyaF{#06JK!SbrtWSU3E-7W13y^q&@J)5NE@)3chQkmLdB3#R$XNJxFgwImIL$DlsioFR>3Re0~B+R^_PJKK;iouGH9fY*w^3`=ggU=kI{pI%!)s=aF>Z1H^lkVl*rbbu1+)%NnN;(=j4laj#ws*JMnL+OKS^B*N7BQpP(K<?yQ?o>vp5ff!cM-j4*gFcDWBuwQK|AQ<nzGDp*$@qk--&o_l<U=^rvAWbcC_J3N))cz2Iu%@4_$$61T0cu$0o>(<<UB>!e&h!QLyZ#D_7C%7djfKTa!ctrqnPaQ9}tqPFpzxR0PE9jyWiWqT)kupQ7F3up`Dx(HgAEqqZF#l}G><D0Tz99NS8)yw;BVHB&*7khn5P(zdH7x@L3rM=w!I~EXIId$?+fZ@}ax0gUTdt4Om`}G`<ID5ly`QC(62r-5<*ebt6oeS;V^OIJPT&6dpm;u7`n7~$@mhn5^SY&kRe5N=eM=kfG@<9Mb?+S*=9$KSoNO|h`5oNpXFa=XDYyoEn4slD(7}xG#jX#W;$=$<?{l`K)JGL>n-vnGoD3hD?pWR1ZFX@|9yB5?{g$AxN0w`bi@9i=5)dVNffzO%BK6Xp5bG%Bnf-fy_I84LK?i!37^`QWMF6U|2Rq`W!1OURJvVRNrqsNrKpgo4gYG+)J?&1U--UK8m(W)iw7Hf@y8XX5Hfr6X^6a8k9wQd2F-cLtm|QWZa`g5WtqaUFcj$FKp(pG{(LU`Vq&|RJk^@N^h4*GTSkEzY+6Z*d5lT{>y4M!Jvx^5Yq%b}$^Tby&sKuh!qY5J@jDv(`GMKjJ7PS~Ajh6BshxW}Nt>%<v+3+!4DON*3B|3{TmBn`P>;yBquL?SQCy1AbW?*H+HQ2@eEF~gld&`5c&34VAE*)dz=RiEhn>qX*QAXMTJ*?XA8dyyQeed$lSp}T#*vPgxK;VpY)Q_QW%xHFE-o`xIvX_)@F*|?a{K_g@G^L*Wu=k!~Pd(tm_(Y0cEn&Vdgm6lt6%LF-qXgWL;#%AS#M2^3I|kL|5IVoZyhr3pUszM#$=Vmy;10v11)BzvK)Q`A#-Th$eDtu05i1DxXHV#x+=H%$CTMQox&)O95Ubbzf!ye+HO&U_6Tv_igy=Qe18fR<Sd&e11Dk}D+KHpt#FM&Xv7utqjudmAVqaxK+YY=8(XHMsu72yQk2p+6)C~TU{|B|98QWHb*)|h4Mh9P`qsUp$@#=(hHPJI?mqVKcmPq!;OFCcx+C`oMrq<$M4GS!K3U`gcO>47Axag9y;Z05x8X<tKY5ItMig``4pQ2z}o%==qsF55}$RksA@||cw);!Z{W6?if5CffB8Pf=-WT$+C^rfx;83J?#8AsXm_xwNNNp#5XTqx?$Bd5`m^%M?wHAvj-&c#<h(cLFqO^e`Qt;_DMLAwiU9Ik42dE45ZfhLD{s8Y=eHzp08ypuk9QeZpBrpLj3;L9J-m`1-%wogv`!~qb+0X))jq&WX6iSM)q^gi}TsbOz$cC-PRL=;Fg_)S?=;mAQ~Wy*>(=$ChLN(;R^PeF8Gnjbv_NQuLcM9PF+8MJK}c*&VzLzUlhb^xb?5<G`UcZ@<rP_*R`>19wk#Lhk>@u0#k{OHG#H(_XAxEs_&nIjFCQ<OT1=-aok77=iZh=l*PiHjuQD3>Sd*Tfo>ASx7_3o6$`b@PE~Wm;%rTt8~8Ibj#8?`4*Wi}XSf`B@%UA>ZPCors8;U#;mDF`@)bo20C^vGc0lU6siTLCf)FLaK*0v<kMl95Ey1$y<+XVxKO@%pjZ_n!{|~BX&E5pwv22=*1$bg_XRL?jpp{pzhI@N~&l?3~*Juw_SD*s?E7a9SmTlNn1{#o?Xn`gzv5wdkJ`mYacmR@=8BRsXjHJf6*z32kPA4JkBE!eu!kzx}Nh3+HIYj-f8E#e&9ZID<#1Y?sqbbNCpD_xQ7Y9-T6=qam;{1AvGT=|K<sS)ph`}npf3fA&<Y1L?fQC&A8(R(jTf)215TCUwho3Q(PYlyfcwOBP|#Y?Q~<(#NvZ0CD6P_H&QWPb!QxJZs?Xi9jYD(#)H6*(O3$r;4a^M9l;lGdolmO3#MXhYu4Z^jHxfPG;r3>$Epdo7<SssfHxAXpD^%@)kVpVPW;;gO=$y)c<M4<+fyJc8hDWGQ9Pp^XOH7I5x;0ms87bZP74^M1WCLE2J<_=P&G|IsjJ~u74B7JaH=SUBt=w8B<O__y&CzCEdmvXAidf_#Jxz+<4+aWPb5MlT}PN@*J49T+B2sN7R&vZ2HHVN?+CR9l<G~?S(+{1_GKg#{uY;zCMM*H-;Tm$J<rDjAr2`YJ1#iqjO_M@kX+ww4W27+ZtxIo3ae?1*fD(qWz(c-B4;jW6f<n6@Q>xdVjuN|W*{Y0RZ4@T9N0ozAu`G2!W_H*81CWq5rdf*CxrGO5JtXf7_?kwA>Dm$W2iorYn{S-2?mcfYg}48lFiYM`CL^=JKjsF5(jstj((^(BaDa3Eto<RE07T>!2JkzXKb^Jr4v=K%f_1CY1(NyH~&G4kcZmn_P?|xlgG-;AJ{mQ2dR7=GPtI008gG|ql_Dq6G%jmhBKi>6|cwd*z5Nv0h%khqs3}8TtE$sPG_avg^*1bPGtbc7OqM3H<x?lh24Pt@$gm5_QUvz2nl{3X%IAEDZ#<a#Aq982K3ux3v*KDC7^-<dL0Uu{KuP1dx+mZi^5GA<4Dz!7_~^Qy}0ck*v#rO?4+tKNiU*&bQp7*lr&5MWQ<NH%_pFAsn7b65Rm}yuj0YIxdVVxVA_QbpgFG?vnCFXRVY^#$o)v=py@JY6DAdbDqZBXC<#l$uBXXX_RQxy`};dksSnp6RY(g1rDh=@nu(`A;>5*k04a5ds)E5%h&qVS!YuI-PluNAQ4(0o2Ow9?rJaZ;oLXi+TIvTW1??MsPa#$0`X*K}5=dGFTW4PHT-0y@7xlo!Gy~6uoOJ}Y2h43ibK9ev&WuO830ctw3Jv$P5Qd}ZY4v?Erx*pGe;tz3e?TuI#-)_o)_Ei$wvfavY+x+KfPiwMF{Ngtp1;gW>2AuP-1($Dn+R~B1-MhohOi^@Q1m<&VHCATC$`4o)MIZjtN1<2CCh6oNGCA~)((yoCzf2ndZTQ!M}UzyxsJ}!7I2(h$Ra#a1%Dg=P)B~YMMszoeaB1Ij=Fv?5qOvlg(OgKq-4asK-a1dMwL}u>y4kr{m=a=u|LtDY5r<NiP!~*v!^<CjfhrsKxOW5HFS@A9)f(HW9&Uu-gH?Mbn=>PD1Iaj8};k2CS2%<{G|rE=o$|a2n((n1swMg@@sl_laboN3CJkf30Y9TgiOqYI~eJ$Z;ih7Oo6u@*190VW})o}nusN!^vo0ky&$DWxfrEJDzW6^DJ#M<ux|-h@Q=&JWOt8)j192*GO)9FCbhkYoax9Fr@)ubFwe8-KO}Vne1Uw7C2WPnQqo65(2m}VHd@I8ibpa-)PYb*vM<;!-TZ(Rn8;6p&;3p7+%v-I-^+e}iJ<8UEk(Hn*sA$NM~3VWh&!gD|9)RVb5fbLAU#chObDCLU<J+X3Z;Fm_h6z25D^<IB$7Om`&o6PFkD^5q?^~ZL-fLA5GY10TyfI49X%H!u9b|YQ0cU&eXvaNiF%HlAgA0M_Q5=EKj8!LULJDlpnN7LPZhu}jRHSyr=7nWay)?DQWEr>C(sVfWTc0%tbO#dg%uKk$Q@$^sgUD$MZcSs%hBRpnQfa``hf$l5DSJ(OzRi>vKz-ZbU;lvqCNt9Kxzn<;TIxm3Z2msY!V(@OV@fb|9>Xr#)AzM@;sE74Me}_jI5{smQ!}<KCdOA%hC|SI0T1&V>k9Z8k8KZRoO>YVZJyTo0+9<hQ^2=ap1M^M<h0jx(r9O_lXY()mnCbCbfjs^7>((d)<O6<QpaK0Lw^r^1-d4Pv}M1M=~(}Gjxb%amR!TqM2LOmYGF)OP5Vu)r-Y9vR(T!;NHM#oaT%%;1L2Rj3S~QvVR3eyCHjQzVyx+rJ1GON#$bkHHYS{_y~!Xbe>H*o=Zz{`nb@RLt%Yfy3O`Qfuf3S13m`@qG`))zZr9Lx?J^{&mE4VM5mgBC`mQ+{*kvoMoR6J0?h5t$up~4j@kPsAMrxy$xWJUzM7Wg9Fc^<AvED}$N~Akn$WmkSBwo3M*)O%NtM0GdE{f>Jdh0We~|4hzt*>P(%)Z6{_jAcq$(EleK&fTaZ5HrIUMopMk5NLD427e6W92gh}878F~7s*$ZtRv7=Y(uj29{?x@iJ<iIQoAVg@+_KJ$TP;V7=t`8<LS_~#08r>!sXdz-Wo38EPu2zaoIiIG_CVok@t;F-XW{Xi{nlJg$4ZcV&b7BYoLM((0DPry$ob`bUT?NZCPZyeFNn0YBg*3}|_&2J9&o2%7zrC&3oYZuKIgakl)#tkNr({TD;6g`=t!xxgAX9K^R4~1@eF7QFVldGCz?G8-|)Y}d~WaOdDHgNrGl65_cI4T2VX2MCR<J2x9Dy29Wiv}Tq9sYo-Dm!k9-cG5V$jYC|O2O5&<IX`St<je`?&qaN4J)JUvCAl1c!>}mX3>D@VPPQ0<Nt=BRvn(j{Eke@8<>uzqiyIFxxud!rjrSsG7%~Jl{2_*J0_-zGZTY9=DmDge<tB5^?`#B0?gYmD<Uij-O?AifllQjOMs8pN++4Qt<9B8qzMk93L$Pz-ymc8+JZJHDysFeusD;)iOUB%iFlcp43~6nYN(j^@i@KV63pks&x(SC5t}}`)ZqK#d6oxud2;*4Ja~JkImPZ!bn|+t{ZaFbOUy^q(D1*aV)y+RLfe0(5Q(#WfE3mm?HBz~!2#DMfT;@%VJdQr9aJcCfR2*ztTJ9)(ujZd+@#mD;?Hps)l{DNCkpqPR%{-Xjb}_&>%w|5<mA>P%E>RFd>^*hRF-Y2lf#c1$R6$YY)~_ASN#G`mjR$wm%Q4>KxSAb8Bn++&u)E^$6Sg(Qm;{9ep3t->8BCKm2kK3OO)hUa^;)pUdS1^n0_S5Fd9VoMJ#Y&@q;)u#+_)uBhi4qX-f>=YDgl7qQnn~4ersrW}N`|tLUntf5A9Z(?TPWOW(DOnkNmu!eNQU1*E^W%F9P#xO+&}*Ets^+M^HEL0J*OqY5#^?8mM$nKp7z$a8Y$N&`Y^v}}Z1;|zEXo6c`zI_>_v)`;TI<@8T2Y|$F%&&?_7T;}3%h9^5ujxg<%LWd8*NP~I)N(L2uE1Ea@hd|+Y8Xp#58Kc+U7?nV_IcDnF&lA{d3$76YDp&kUMrwGX1p+QVRZ-hG8)l2M0DU$_E45Gs@Bv#Y-lyi$aMN}y47E0bMQmIrKG@tJKRy@Qdj`CEkEv;U>Yh?Er*A}s98}yL<f4>dO0H9cZ^Z|8MCBsz6lCZyaCfu@fi`DOpe$=E!76IHlX)0mHp>02GEH8kQ^=phww>pQW_^}1d{3<LWEdy2r{3{h59%E$p1=H*8iomTUzK6J1f5g4k?=JA;3S0XIgqn~1}>M;@8?f(!JG@LGJ=8jQ7#pdnB|Oy?+!s!zxUGXy!m+HN9|Cl$Qbow0#`sIcNc@%&#2|>RL3$s1L^Tq2MHBLm4<^*0hROBaA#Phk3MHG5m;lEj=*5C*N%p0nyeBj!-X3ArY%Lc_C=cZo3$7ORP>$W=BEdb%xG5oAOL8zf)sgFR0()Ff=TE~F%Qh>35Ex`;J!O=z0h_h_43-51cdt?m0x6|j_c_8og1OZj?p`oV&Sb}%=uvl>js~gAX0^M@>w{&NZ-2!<yKM=(FHTsZ9qKFuT#ocDU+2Y(+D9us)C7i+p@YnAe}auQnoaedvi34PHL&n7`@XC?c7R>q=s?f7?Gx)OPFk4ubS8PWY_wh0k!hs;yQN06tt48n-}e4FhPZE4{x{x@u@>xP!~*13po~+7DkBHK)!OshMg4GI>osnYg~m|n6LqUWe`e{gmV9c0>p4lJ`Ry+COwB4^h@P8w|?WcFd#wbvl%brV5G1Bw+zh^#di59-SH60d6uL{VS2p#koUG(M~Ve`qM(j}AJC-E=g_r}8Il|o^#_#{i+A)2glr!h%5CHmrIYg}hJH9#;l9P;nCn4D>uHwyuTue<ow#LkBcCY=x0XTc-R<P74VFYSUi6k=kwzOOM2rNH7MW{JU$itGm3GOu%OcCEtOyQNL5<~Rx^a$AyHJR1(9DNX8qmh6);vx#=s{Ya0><uDimR<J?8(n40f%o(2p_&4<4|Yj0m5!*Dem(qU!}<<{F=<}mAy?Cpz>nxG_O!|4|&vgTB7EG1cFJl>$?<Wxi<ylY43WJ+00{%&Xmm$s<jo|kR$PV%tddugyFD|BL55LW!Qn(L1FJ_D$&{B?af;Eb!)wzwQYtctB2o+WX}^t8fe}`YL7-1c+p%yJmJ2;45s7)`C)Q8B@1~rhbCsebk2`JYdYuKfb~&`Ay}5>KPc`XLb2%%Bvfsi{-UH;M98fqQ~+hD6qHv{Dqz|gm}i(c&ACMCmif=Xd0ro!w!8OPx~l5>o1N;(Toi}-ne}~Iyq7xDhWQW3oMBj87a`}7fzHEcv~>Q~3R~jq+lp?I4!iUzFAqFH67C3Ni<1|1P#i(l_>L6LNJOQx;Q71XZ*Vr*s<Dqoi=natL$HKsdjg}MbY-|VNR|eRZjRZedZ>=aVss8)LkWmc;lly7qQU|WopoO%<2N#cVk_&o+*}+H70q3C`5tUnq!BKG102s_>*WG^sq%dKa#?8b$39o!qrFsRy`W;X#IF#8|018UhTuG#d*KQ<$O@+#74}Y$ntB?}fA91(4;5wUb`a!2(2MZwWy?u3D{*Xg9|Rv_1pvPkN47{%hh*A}fD-^KC%DcI^C!O)hMgS#Lk&zi4m?p1Er4%_Fvd&`&zRHYuI4lyz14^9jR%~|7{%}_v~RcS*ET!S1%1s<*Y5@zKB$PCcA>WbCs<;(49Tm9n*<VkY?-8-s)o4*9urMN3ruo8kawC7E_u6HQP)!BK~h!iBz05h45xu<y>pXdgOni;h|_w{#p4&+iAd;>;=+Qv{mqmk+41(zSuVMahM8-CQP3kD8HM#NEpo4XN$%0h$(g)htFBy0!3dBeQc8G$M?$sZ6Fxx+L<%$g(b!eu5@)L?Yy!O*SH#GJ)DblWT{y$a{r=3{ftmoKdOdJA7?1{?9Jm+yd%gzC!JN>(>hHIj2CPG%fT3M@TF!Y2ib^=895;FI7v%E(f4P<<oB=lQjdY5%XlHd1pbPkabiNpCl@icIWTP!Apu8h-xO2J<_=L8Q&wz7L*$q2z5=>n(`pM~;+4l)5Uy+M@KA7yJ^$_fx1_(j5gA7(WA~h|^p{;CxV(<bqv@y|^B*1zVfbY)gSPKwRjx3D2nQC*)BZ~j5)ENKe7PeLXrl)*p0&emV;xxuxY$^$^7d61<ZC;~>)psw89oU{N;Zv$F;MBPYzDdgy(aN}GdI1ICnPkcxHRPbU3`UauzmdvZ&~&+K>fA~h9pkbANn6M!CoNxKIEK_1#<Z5_j0bC|PPyMm0J#@4&(&dIL>)*@t6?1g(Yc<@shd8|FNO2Gq_<g2=&-VHfLt)p2~gW{MjNPq;w@l28!TxH{LhxZvNLl?+r2SU<a98=6PP+#K0ITf1Fxxx74@C~i+~4WZ4Ag<LlEpK%VYO)028Ic6SJq{mK~T>f@TtCPsj`s>m91VQFJk!;mh$G*gzy;Eb%R8)nlA<OfPW~32D2NIf^ufzTKC{cPADxV-{HIb1`z3$iLoMaR)1nwi?irW`rrD>mD%4_DUKqx!Q-8!w#okK?sn8`h2#2gNbF7{hf*=qGu4g762#;CBLc@qhMy}28Jc5Wztembp~>&lu<~^3INT{MP)KvuaMpH;~coq#gtB2e$oPKI_oOW@0uRDR^YSX0U%{k8KT$@9!kV81gY{v{D&8)?zMm~6v^n@!@v2NE~8-uV?&$+xmynJF1J!q)RP#n6TV5MbhMJy3^|<9Ek{1Rl^g_^J{cFBqoqUW7Qn?v812h|TGy%<bl#Ju!l5CrKj`~ouE%$4S)Y7yEkwN2IUIF8Uk!=lR^Z%h2cZBwAHhu)NmLKOKfHS=Z8gXH>38xe|Bb+#<%)<+?t2EXI2kw6C``9L^=%?q&EB1j&0kcF2b~fNk&%Y&SSduG-SF3*z9Ny#^Rl?RTY)<$a3VefN#@%t5kR1t9v(8<Q+5W)77h6rh~Mv|^w6{cOqaVo%uFF0@D#=X{k-P;+5P{?@KT`IUQrSiI~6xe6<6DQaoJWS{lcm&q;4jSF(&*{JM*E)A~OUqDp+M-%GfVvQOPAg*tV;L&C{p`(#aYX)yhcyB$N&MvcjU~!ekeh3~sRnXuDG-o==P2v|%Nid#*<IS)-nrC1!)-PKzF12EBej70;z>2$nz71zpW~i7+{PZ$1%Wp2?7n!O3xs-dDk@=p%wT_8r}tST`<$7T={1R!`w`<oBJU0Ql4y$X^L=i#AJuAmLHrE_{I?=MH09{zHHOX7Hx5Fm`6N3zn`82hvysr1T6BXO}SMYs{N^Ns8fC@w7&~((=d%2kuZCAr|OB<D`o?i_d{(mK*U=vPF^_9P52MJ{z;e+ZY_cvRJ%AjYrrAb*Ys)sOqc;^VNE6P(=zvX30|4p)W9#qvwXiO34!omLbFKeTUQ~|L`^m>tbxExOyDa4fbVv?@S!KOIX=EA389nc1PD-JJu?Rddw$6)bLI!WB=Fu;{Ay`)GMN%;*jy-gUhr+txpcH6KLBWxvKguTnkMmRGCZnzHK@14N5F)48Bbz6^W2`sLhJ<l?uH*IG$mY&lcJ*(SGpS(Ud+zQ1X}X0oi5wsKN7qv6%iz`n{}3rYB>abXXssa<|*E8=o(`O9!Th<Z+@vSGSa}GHFe%Y4m<0r!2q+e6Xt51pD>Fed{xXtds8!%Tq;<DSCQ3cLkI6oxYQikD<lEu_*On_0y!?u{FiYPs7o>tB#IPL&ZKVvkp}UPSj3UL{{tzt1e}7LGf``7TXR=jU64s^yw_rYDdez=#tK2a|KdO^{&bRXr9i`lU39og6VQcd^#J0!1}DRQE-3S+Q8V-XNNL_Eo-$szg0`f{N5tK(%s)qIL9ZRSG7FN9p;u1uHub8^&eBwIYEBc_bkCGoWAg*FR0hIQkuKSEU&uLtzDLYd{SyV-BnP05r3U6<zdN0jI_2;LM_jqTo4~Hji5h8*B@kJaXOYTFp3uL4INkpSk<z)*mM6r988$^W_ql%<L>e9PMdS0td7y+VjtbywsyLWvJ^)}0KYHFS9vDuqKuB}eou-n9d%yj-~7RO%U<+dj>QW6Q=EyEuytVC@nLX7p&whGH5tU0@#{RNR*{Ks=&liBKA{6nkb4hEo_XnrpP&2btuMA*$vvBj+u#X`{{hJDk?_tjECO{f*A`pqAi+el+qyX9y^-tdZ4g77r6(A}a=UUfqs9e>9Z&fE53Yr_<)1ZhXf#0xbQ~e_rbOx+&iERw4{OG}3I@eRPCNVw(?xsfg3kE&zy};8@|FMIm5v0{@|j;fcgz5CHcWF5;al&Xz72_TW>VOt^d(7k_@pm9hqpJG=J4lk`l+|EF_its57(S!b;ade9}pPsA_T$1d!^6%zaNS5MXmEQ#Lm1_rzg?}hv6*L(P)OBlf=J#-V@^L2}d2X;_PI7QKIIy$c=!N(=R>H#FOsuv;r68UE`*Z?%O#5^$SJ!oh2KOJLs)r#Cg!P*qXOVX1Neoiq$gGar14wqBJo}kZc4Y%AJU8NW3Tl4YljJfAs)E(5Q6}4sBufMA=@m!f6z0-7XF!pPOa?Xh;R=*(K7kUE9T$cm3Tcn9rA-Kwl;68Kg4(ijJuyQZ-uKID6(nB^7y`daRU}*T^-2JZ32L<wg`Fl|{7-v7#ph4=Pll*(W_6Cz?#N29h>l06za8-=N7^lDSl1;o|61E)B-*Xo;DNP~eYG2oSZ^Qc$in`B@h5$%u`*JN0nmmxy*Wx2jF4)=Kk<>$I3f2Gm7A)8Oi%vxotE{7A)v<seX`X`OpQkNXCIjwW>}-P<>Al+MS|czkqK2=bwWwy|^<#1_}p5B?H906Yx2Z3@mDi{)_gL2uzDIGXQ372hg7efJ)8VrJxp{d;H&b{gWF<3z*VeueP%{O0$}cq5C~^jcZNEdB?^8;&giRP*h~%Wb??FeFC@>wtbMZIPgC4T`VG>Vv%b{RBh6uc^b}z;&J=Z&abY{|Qj6C8>l!*97ITQL*8GMAPXdSEkCs$1IYTMMY)Yn!`)sdjet}bF;I5m`uCQ%>+>b<HWxJo$8RB1hCqk>eMZ`>OaHULBLY6D|*pQCSa0dLd+w7)N{4ay^$U9hgRbU1(q3DTgsqq<|u|#OBwlSU?giq;_1r^1MkfeF)M+OGvW;@)ujMv#GVgbU(GnS&)`blV`_W}i3=n&CSnM*?C$~cO=AvE0UsqD_fBYyrN0U%#Wpd?5%)-^$!H$N=7zsYi0Y56w71?=@)q|gWXs{&3;T3+pGx((8_sC-4}aj6wSrga0fxfbAp*43Zh<(6fZQl=-+}EkWHbfo%67Gr9nbw+J_)EEXG80g6?7?NAh0D_+O02HD4$n42bvuQ@VA0j;L!JdGJ<{*Bz!P9j(WN~cN5-KF`>v3Wn~1ZE^)TiE|Ezk-Gw!eqtBC(`+bs0toafQQO4G=EIG&^KlS*}+)P<q+tfdaIbOnBENM5TaUB8w?hpP4nVToNs<NMiR>&yH|BvDc5hx6~RjnFh--o{09t(B=y(U`17q^8n85g&WyCPJ58j~Bn1uc$Gz^78}sU+f2<ye3xL+YY9!7rp%cNqbQGz1&*vEkXZySP?jbhNoFfWy3dZ%G*QAxZJ1Pv@?7zcG(5eZa|-kYyFl{P~#01qTpeHBplD(v+MhB>NxWX1w!*LHkF!?=xLoFn$1%I%>R}>P-KU0@|<>;m%p5^RrH?%9k4Dc;C3&AQ_q1bp?Er07iVUE&!Q2{fbL~YOFb!e{nQG-<1;$NKz^>G=Z(Qx$jjbDP>A&@_Qve*#b~i5!Jku0FMB=0J;)-_sVx-)6`%dRtnm~g2IUFgWad^lu<%fU0?R75q3+d>T@Af`M&*s_4Rp~*=Lk3WAB>}9jZ=_@9L|lllwsn4{E|hv4V&|LA*m}-d)%CpEK_M{O{#;Z};98A@5WfXFo^z+Gls1vt#7h`xr)khb`ehlWXhSc^R#QHW!K`d5Pnb%pYaHJhs&mX3M^hIZ>sQvVTI!(K&8IXE|H-<BScX`gGoS@Tj<u(pC*2yYO38vW#-R&$sLBbM@JO5rW|A_D6>AGS25x+Zpoo=nu80lp5v7b#9f=P0<fvt0W*0S}%@nXV=)jZ{<oE<4@`Ob7Rl>4`=M2J0F}<A@tetA>@YdJel8g;+&uOTBmwP_@sY?to=_yeqQAn02#-@x(C}-**=z)fPt>#M4rdjNI>BI<T7uge6r|mybp+6)48xsHR_R}sbQs3jF9pcE31$&J<+H~KQ8_@E@#>M6SF_ACF;5ko}61Bort(ImuOY=G8eOOxJWV*H{y^g6pE2XD;$gJYE1G>5?C^h7Rx}y_2PD{0gGkA@?Zs&NCa3ME5vDFWE+E-Ud#cYtF~52s552iA-R>bf^L+JG&Tf8IFU_TFj#XFrqsoSi2-CTKm4x}IVbPVU3Y%hBwT$E##Bl~Rw;*tO~q{qS&RkXJ&xOoRl{ioA)>MIxtf7%q4&|-K&GJaV}guAJ0UT1Da$@AwuC3yqy0NnD!FG2`zC5fhmczhCr116GIJ^86fR4-`bI4!^wQz_bD|f@94e0<DYgOmJl$Lh6e3ou2$V#_>6P)y*mP!|!sqN;_uRc!+$cj>Ac;EPu6sH{DPjF;Gi%)sLK2fW&PAdc4TaCVqboW?Ga{0dBq_88igQC%;ITA!7=SZBs#F?b+!zKL65#u!$17%KP`6h|p4S@pPX>r-R`2I{1~i#iEFf|`r4s{ncN^C9Wl3|2yi$od8;Tzc96CK7ix3MYWWyZcSp1Wk2&eH<h#wY2(ladl%hGvb$cJ$4bd<yEeltNVa%g$k2)d8SEvObtSlW^PH;%NR5E|k5?Hh1`IHNorIJ&fkp4z4t`&Nm8{YEX>@KH;zMjkOx4c9}}O~YLl&gyT6+f{H)Z*8cNQd^}10pjRm>Ou6>m$AhwOhXQ(6CW~)P%e0-#3Uk_Vf>fJk8lD}mQLQOsu1rjqVO-vXXd)Z=|=W_Cvk5|w_ZYov%8zj6q<tVhQ2uHZ6_y%_Cc1?jj|Na^6lk-NAEzq?*OTzWS{oPtlIolpUgs9+70ChR(fo?Dg9zHPN+RMtVWi-L?l)+#79#wpi-voRJf|sF0A{0DW`(V&BxI;q&)U{jH2nHVA!p9FB26&cI<%VLYu{7RG13c)(${PKcnpd6+WALs5FGFR*h6u&mW&nl76_hJN^{>g!Z(PK+9Cci9%lAAPKED#^#TTM6DXowg^r0QUBUeCY60m6F~Uazq+nOHTS}yxyTjI*|{9au);EJVv2ArBnCk0OKTt<-=Mc|oU&0;Ymm{<_tISh!>lB_rl6_;JfZr%G5sC~&Ry$WiwJq5X@z2vcc?u#fNi8B$AF(Xa$nkfo)G3l-1M!ZnWS+X;<7B|w;{4A28$HMU04Sx5V0u<(*he$TA=5JAJ4E*t#^D5=6F^r=KcjTeb3tUowQxr5ip8$faJ)OjiWU>S{m`Y?M3u)1<%O7DvYrN?TSOvGsDhgD1lxZmyxm43!@t}p~t~cK5zv<{#9W#dc_=EhWFfY;BSuh_-oK7{{z`y22WXrHezQA;>HS*k#Pd#vH1xBWE481?^sGVc!IDBd9GEq973w_3b9dsQHYL9QNueXAb-AI_3k|DmW=(L$b3+o{7&?C^i@Z*7}g<M3~e^_ezdzqpLk<027eQi8E7hZrxF0q7XU7{+oZ&m!vF1^8fxoB`!$WB#*~*9q-qq}8j=^n(-?+H%Bawp$kzaOk&GrffIW>pWhz-95E7T_bqmMSH&p+1UUGLpUvLkyA5>hKY>F@WGlQYWcP&-SF6i1{Ho2&UqQp1^m92QQIjOl#xQ`pl3b@+@5|2LzL;fS9O5B??&ah-{;IS}s4{S){aW!CQzV#*I&`z4Z+9;JY&uK}C-96nTmDvoeLO~7z=vXNu&2t}w9P3a?|FM`cHlf7oy2EqhMT|n`D2$DXniN^MWdTz(;2$O$1=d^yT>MB0>d?aX-m>AV9`(4;!f(R(g92jRPlAZ8MAQ@!AUta!Yx;Lt9`*U`aikJ=sIFFqv#I(uPf>{@#{`*|ijofY*d&OkNR;mEk*Lgj%oPe>FIb&|j4y_Xu@LL=Er|M!UhYq)qzuHPIJ2w_GC6nKZU&3F9MI~8n?MkNM1*RE?MopGuPJNCOv#%PZ8Q}hgpMyLxg1h*u_3<e(YXK$l~}kB31Le?$B9e99T2li|2>=8u3hNJND4L6*ATSDfCo_~qyt8Dnv(S$qS~@cNyb!N{8OT$U&DJ-mG*U`{hjaG`e4`k!S_FLnmI;cgEtP;@mh68AOOGKFZZh(m#k`)9DI$fug>*I7y!Nu<It(GbR=*C$xo=76tnx|O-yA7{x?l;38V`+UBdx>rrepU06j%)DHW?%0AW^Txe!;+5qzs;niRv}epzFh@J0!ybOIT7jDzXLo_!NasX{`)n{_NrVgJj5hR0Bkj7Go;w}`&K2i$8?|JE<O?_Fl{3DfW<9-`PF|7-ren2uedj`+HlG4_Jz;Gn&rFYav8EQ1EgE8t+U_wqvmQX_MnX_tR|ekTxj%A(`uXAhNKLIMe~(fSDwV&g$J=m?X?M3NnE7hRQiKC~-2lj{`Xp5p1GIM?778xaQF3=jP=N1my%J8=^$l5_Gc{n6cQ*fOAK?i@5}%)bduyEgYs@k_Cs1<Z@qgqMKDzWvpp!1%B;Fb__jjziec;55z1kI3zFN2wrxU8pZfeYwD-w!{qszn_QE03QTmV!VUi;UsYQW$=THLLo{kRHK@5W9WRD&AxZ{sd;eDBr<<)wKXNyvE#N(`kt4^VhCdb22w!0d;05(;F^VhjW2IroLvH|S%Ob{zlFzzv2B7v&1~?=3r2F%3?-9XN_$c|+H1%yq4GsOxr;?JrpzX1(H4`=!AU8#a-okcRs8e{nhe0S@k94zgvtLWSf5|fv$Vc|)ITcpz<nUn{-=01HIf9>DiB!oO26qRj99<6?rb|RK_(qoaxJz<btE!bIsoZH1o34;5YDpw$z$5-!iAYcIWJMP(Fo#1Idxk}#X$*6o$EC7(vm6;Om3gEeM~}4KX|t(AVZ0P79vtq39MWp`VP>-(i5&XuTYcHzH;5tx@(5_&jQgkh+VEQMS+oQRmCs{8*-`i%YWQdLRN!6z6AuAY>VA%_BKb2k^1)%Dcb0K1SLV2o2C&6T0pwGq~?av$dc}unkE?H>UCdd0iP=NVkHwOLo(uJlIfv%P7=T_cv|NC&YxB1rki0S>B!cl3bD&RbV(>zEAbFkPSy+-6*07g{)$_qhPo4~QN>b+7CuyBX#9`i^o8zLlZd0V*==OE4SWIihrsrl&12{bb7Ops!Pvzno-JaS=P_l!;@=I<nH}w49#h9M$=Od5Fw95lqK>y<Ebs4eR+B$0U)dORVLsr0M{Aq;10^KCD(+5+s_7gSPJzE{oc&VRvqvpxm&If~Dy0Y(VEIrZ@zTg!EE4_N%D)eLQmoWub8eWw7HFbZj4(>5F{l*^=_K?k8+`<8O6=)cFl%h2bf_U--GT<<hHEZ<t}t8haJzbFy&2HYZiO|9Ic`)*W{A=f7HxOcMQP2mNrkv9Xrc++Q8>0t-wnZ#Wzp{oqo&Gb{2_usLkRaJiL%WtL@8};HEq>0<Y3ygwJkEq;<PgkCS=(|R2H^!GA(?9nHE<t3c&2CUy-n^rr8<O{sEPze(Rl@7Ghh|!WFV<G5tuPD6~I#f@N+X+w^!?mBwbI7`na232M3cw(|{t!g{zxTGLv38Dc)=yV1l2qW<VcAWuVG9{){5m+v<?q9#y_apupUEc%l#H*~w%fGPeNwC{@cUur9QjL4_AOS*l^ufLvdEgO<Z2E-NGDWrgG_DMko*B)jThCj3fT83W(cFmkk|LjoQekUc}7ct(>8h@@JuOVNO_C}fExR%PwE`_#EmI;BLArRjaVI@hMfCxtcy;`WKo0_s;38x=ndb0>@KlI_v-Ni@6ca7SaV638br@O=jbPtXnH8V^V3V*aN>K@ux+u*>*nKKf#lF+eWDLF)Q!a$dnjsjhE|IpL2PvAcxU)f5{Wn<KfE`CbuOU?REtSG&CkftT4Gg~J_=_n<M3@yc}s5?Tzj~tp(sI?&1RiY#8Hl#N+UB-R$+bP~rOLC_uVBv^Q7>=fii?ITK<Ur+alEDGItUa&5P21nxm*On~fsSVt3}q$eP^0^9JdvP9o6zUJBRT@(wnbZ-$m#An@(N;%U?FHHazkwE7|&jd(>`V8mU+ODy>4X6bYQt&$5<aj?ZjH5jD-v5K=!4|5O;d0&?hkdPK#(`hCQba_T12%!kGgDzG+bpumE{aiAwZzT+v^jsc}UZ>54vU+9Mqgf|hz$8|_Oez9kYCvG0;>`pll2snScqR^{F$t5Pw9^Eibhv+T#8;3JPnkFBocD9@4`?S6dvyEOyUHg=`X+IA2jp3ID+h-v1fU)+E&*olY^ENQcFshBKr2(f71ySh4wdfus3CbyNV1+yGcQW6xJ@pDv^3oc5_TZo#Kh)VcUJI=F9Y2)HLjD6#k@TSg9z{I{sB%g}&-t~YeKR7M9b{6R_e;~A3@LxEx;14W~Qo_q!)N&B#oY)s7?XO`X%~C;pEF@hemkvK`+r%X_a&QIH&B|%U1r4u(`CfN9C>Y5XVnm@ao6NF;GHIsdCCoU-o9~mUB*?^pzJpjn+lpIDl;MRN#{HA0O~Y&4mQ_QKjjuM)j8UyoTVZw5ciOCkl!s*4kLhF@ioX*EjA#gk(E45coh7(xpO-53<BC9#Ox9kdv4b1X)xt^{cT|r0!?FJV&tsr0pP*t1gM7w7hKa8zIrlqLgGzMM=?(;Cndl@qaL(&h&BmBIk@Ljq5QtiAIt+iEQC{~y(p_s~l`;MJmWhMnFTVa}u7lBN)50r7X22sOLw|O~HTX`$vnf~<=lL?l1vdUJKRck?d2DbZ+40o%1ZY_w43Yvbs2Vt0U>`?(UO|H~e0OMrZJ*|2Il?cY8x{q0g`YYntfmNo&2Hb)peKx<Ug_pg9_%DlPK8iPu|Vr&Ie4JeDeF3>ES9T+geNg(-s<y);7#Dz?2WgTSyn$A&&8ghez^R}Z$V|$xlPA>i!fVj0aq~@;d?!TzW;O5QZyuVIMpHwQ+B7I-(SGXYxNsMSh)&Y6N77!6>*8TjHknZ5U0M_jeh=(aR9KavSp4b;Ol>?f4KxkPwA&Y215g|+A7;->E!XGYNURs2APf_OVu*#NTxp^RH~3bF*Abul@_s7Pc2MOm6$I@ALZh+R&V|?B+KwxmoSl6M9Gh_W|m1O8fq^_bnd7{i-vQ9PE3LhH?4xLO|Frk=UN@cw6WoI^v!^)Tf$Aj*(HIjocGcH$3M@7tuaq3D$g)i*5|r`93(0&zHdEUBCFzYHShf#`vM)LeRj_7=W3#ugJ^`h*1giFSzP%rP%JyN&1ZFMn%9A8z@AjF6{FB*84g*Ud2`h0p1oTNJI{@<(6eP=!oY5sopd1`RMU*%Q)EquH!%Br9}?IV9rPbx?@lUgEh?u${E-dVN+ci*ig)N`f1VFJl26CQ`!@JWXYKA=<Ll6Qt5huOFfl!}1-ZV2;BHV6Ak!%sM={xe8hrIpCT8Nid}dVat+KB9Xm-#d!nbSE>J$4ZqT2ijK;@$qTsS6%V1~Ku{b<28@pNUsDaV1KNnhDaVV7naP@c&-{aWEt2Xf~j6#4|w0XTq&dXU`>Uv~Y!%WSD^B7kI5M@Df$eS=zT^m?H)9f+#&ol&|{u6r(b6xbpG-_k-i*i`rs>M*H!-mNbCppKaQaQ@g)1tkQXq1WCNFtG?Pobv;EBwaN}z;1}B4QPAjOXJ+FZVp}Y%TFFmk_Wvn*cYX3&)Nf8=>KXbeVzh)kyU|Ovoo&&tn4LHcK4>8k>5KJQRa~BuPBNFT*bLJ126+m18`dBsiU<@;d_hz?Bq#HcK67!ziEF*xQrH36YDamD8qq4IPeETN{C58pTbV=<W4vm4=CV+Q4&B=lm{qk1kS=EgT}-abEWg)QK^WqiwBbM-~n~vi9kWj14oc2c`;W}xNSlKw~KXQU6sBIPc)teL(X`WlPF;CPTgKcT^?yL)^M9_-I~kFXI=4G8VKq1YmN89CH)DKPE3dj79y;BIUMZ6eeav9>(x0!?gYk!hI2S8SkyP6kK?P;-Lwm-@5MAW_;qea6h$EqZER3RHd5L2BOJ*p-$aF+u%C<2A$<M(NeD5~T#w6fzrKidEf9_=ABe;t5(R+Gg~H`tT5~uSx4&O^bJJJfgaw&Lg~%g0Z?zoKc*GYjs7XO^mbpMoMifO+6lDPd1x1D23m4q6m^vMei1+yJDB%7cQ8^J36ItnOP-;W?#N>d_IH?+lIwv(k$k|SD;r%g0e1OO27N{9`z<xY2{i%0@fD(O1RQmyurXycMPRSw8uMu`aDdjU&fC)rUP!>M|P6aqdAgd1m0$4Vj4GM%LkO1alDTK^n1Ap=T(-q+H(XkIT=>G=P2~<3m+ig5Aw)Bn-50BHF(0zUgE<gchGYycbXs|$Gq5v6)fe_UH$P_LnNDBoIa53Rx>UeZyoxVW^4dD1#CWX>wF11DuK?W5loU%g{EMmw1T3-Pk3TINcO@T?Xw6E3&L%<Y7$B3dVG$4Zs0-F(ZkF&y_kv6q)I{fzfGs3SHRtaHuwA0Rx(&v=2<5w!FlvY;y4QE@gO{eU)?ee30oHn}j87rjHe@;1{1Ebbmc3WGmg#R?UtquLFwKPr$BZSl2_PbNJ6GG|HscGe`6Mo00w4qDbvp-h1?eCLzWeQsFhac^f{<cc_($0U_7+8s!Lau}f2?`Ug?9uG`AL-CiD%$vWKXeJZ?OV7Z`fzBcOQ$cRS2^pqbSuCAqs#YLX|<H6wf!A23t_F(Y1=qsjP3214YqK~c1nHL`O`Ttu0E$rw@qzZ8e2lz(%*V)NwM1Yy`{VDr}X_Ll`uYM+PCwiblC1K|9xUS-f6dd>kexTQ#yNxRCbbXIju&O=VCD;MpWuy+1(;qqA!hdY?sJsu)=TN_EpR<diTrFCeV1TV>cLM!};Q?-7n7fFkaOuf3y-xj~2$4Nh>vf-p^xgLywh}Aq2L~Y|nH!Uv*t}kP2hPA7@V!F5~RK;<s35jI-it%^e$;_b4L@MFYA6OLJ*7)3jKo=kYv7Zo2e=;J=zrN0ZGVBqAzf)BLcsNyJ3b86Cc<U5ub?vms=S(<^&@&C_Db$#S+xDYZUn736EClWY-kbK97rpm@~W;Dg@s(W>dCe3tLJ{!~HLvO%GEm1kpt6H?)i`N$l*1~s&$gt4`D(6NFNyf}V?qjHHA--EYn2evJ>{Nv*1@<?W7ndLtIx%w0NVBE*zH2<^wbK{K9>d*BF6XASVe%o5Guj!U*G>Xw$+S8}(3BS2gIPK4#^t&s|+3;nBHQGom*LUge(qUUVy}eQ?y}qn+(g-b#QP$WaDz==_t=F!zGUdnFFj{{)VM|#l``@*8{3#*DAWbH1ve(3M7Abn##^~PGp_)uwlEHwE1HCscNY_$9=H|&Vksb!OgT%3OR~5lh{)OEM=f%Jv<8ujen=n>i!N{J8(<+y7*Hy(P-?b`iHs0M}@WDnOAJhGi+yi=4XJ{*2h?sOU0w~SI^<}M`R`@eA$aNsBL3zP>L9GEQ_H{X^ZifjlxL||Zec%v@dv5&Af7$P={Z%U$X%741Nnz?L2UD$gAQaDE%z&wC85xAbH%{q59FXZ91OiPD0?8Q}f-21Jl_$IPRPU2Ikdu@D1!eE;3~Rec={M<#4re<2Uh!DOCa+AVn$pes^Ka&MHmEH3ayH_<R2W<`w93NsfzN2N;TW@|(!p*A!!$au!S#GXK3cm2ARzsFx{X|`me9Pq`m;7iqBM=#*diIpL6X71V9DXM`%$4yCJ>-*MNM}?RXq1iEErg@G>VZ0$cJ80l2#f(*w7=cBXH8#kw`cEhL5_SLD~_jB_Nf2SYHs2$2T*1lPeR#a2Oq-#;s+rC==q25H;!0C=7T2)d#~Grs*=xS6$rcSwPT6Ykl1U9G4->I2sa{B{(ioNW&n@6@er|?uJB_J9$K|q|xjCv82aOYs-ZigwsL^Up5y4vEpS}ESAX=ZnhxXMN#w(lSglG3xi2$(y~aHE2}JsfU0TTD}=GEE0nP?7Uo12NkZkXCESa%niEO5H1CUBv@|zvVBf&KVcrmk!}pMTFun&N%UvUcxuMVo&_DP0RRmK_A`9Fo6bcAqfh=%Eq*cy>NM*r}d^k`glHia8gCrzT2s6P16Q&S__=+qPiT!Nib8a7wpbifp(5>!`7`!evWovGhoz*UfNuL@&F-~bQ_CC|-UsFu+C|-{RmPd3!qP{Tv%#CCyBwD}UxLiOWPy<0KNw;xmaOdv3`nvv*fnfJ}%Ql{k$1`y<Zq-K0X1pL5azp?(180O$?uKF?<|Ll#v4>b@McgJo%ci#Rb`3YoVVY2tU73__U0HRx*3mFQ$J}5C%J@7H3)fXJZLlgTu8)d}OEfu*3WKZg{^;*P#*Dj~%+z2z?oa?g#)?#u15Zt_r+FgOTf*7J_uVF`I!q!_#c@Sc(M%Q#YZzmWu@8q?*V9@B72J!1rGm*>t-3z056U%fg)yWG)|$ly539nDj}OSj!G#=#|Khx?i83-UFe(ef{d_*nx()<$EpmxMj}qyOiy>q2HE}*Fk5ZpTE5E6g64nlEt|Q@FD}xu*L|kze2#Z3@!P-==R$Xf|f-+`AxFU=Q7KRA$wTt^}Q@Lj8o0h7bq2G)Mj1hq`M3~%eEDE=3W~}B`Sr{n&;>=~X7E%t^PgaKgHW&<3ph3BqKlxaCjqI=TPmXVTI;D5!gI#WiZx-c3aq(+XH1cUAuj4%rOPUZnYdTt6pr!h-Sf+-S4AM>Vea60;kmC_YNMzZ~S=KBM&1ELn!L3EybT98+rr_2@*i7B!NEs^C_?9eK_VFp<yPe%EnL_?}pL3+V-=F?VD<Pbi+$gme->?4akbYl1Ez9k@KGM2h+p9x^2CMPq5@AuIY#GcLq)Q>BFY<9C>i_H>Po31B)cIW7yHqs1S5m)a`P@$a2#9{^aMrGGO6M%-@7IT~)DD`glD>?FxyfY2@ed|(9>%xw+2uq|NJuBUw45xkIa;ka^Km8S35~Ii4~f&sget6pRTFr0X?1J$zG$^g_Tcu@9b78+(?Q6lb2n|X8MWtY!9LRUh{Ro{Ou!<zNe;EyOd}ft!K2-`(P$nux@kjE5?55%GG$qI*|O0*8IiuSth%^m&7+CqhDbl-;{f5Px-1XQ3wD8b?nu(`J(wqKXg=*i1+&yL9gtcjlm@5ebt(-Oij<B`91P1q#u<!~4iZO($)7Zm%-u}mk&%IcG2P3-gE>?dP<XN`dz3q1aB^GIY;Y!N8rggHCfrJvWmz_=a7B18$+Wp{<J#m8Q>(7_u|)1i(-chx?>V{_s;j9L77!$0Sg@EdabW>lm{<{wG>O}Ldv1+N_tvH+3Q2A-Udr@H(Kk>i!(z~%EN5@<NAGJh-N@FPh=ycqpbkg3?J@qmaL*Q5noD8{h=~Uf9CL735i3HYl=IGpz_TyFOTwPopRArZP1C3HF-?=Kl=&K_X_}~*4r9cSVDFpp;8m(yJxK3U-@DQ3!$yPDg4Go-f7L<h7QQ>1`mWrqnLD^`^|^R~cjLzHg4G34NtjlBA_QPEG2IRm&4X!|)<W)vtm+|Tg)lIhi#+@!CWt435^S&ml|LWG>P?$VpI=?=JGyHeE@QuxW}OoAFtjz8&mQ~pSA#cMTC`A}v0q>Ft;##TZysiL{P6@vK=1VT?1*nRLPR@jdt0e>2zQTYTOkDT*_Xp6Tdn<1r$fAiq;|qSC$>&%jZ7QHi3lfu^jRUSut{m{q)t@W9Uc=B9^bXN(ec2q?YScSDP*LSzfS5^vQw5ZVuI&)V6i33+iV&}dKj+oC>sLct{z|y9*9INwJ3SAM#-k`_(OzAT9*$EPIr{^z$>v=;+p)2izTZ;E8%64=9+6z0*q5u>Mk}x5ca?f8Zbil8ReU=`+EK>gxt*SWHOf{O|5A@u9iWgnlgGuc5!j3N#xSxw@FC`QMb{D#48y=px|~PFa_TZ$!BX=m;ws4JdQo?daQP}c8NZ8GndAk%p<$mXv1j|<zjW<3@k||34}k~?#(ot5r<+*ay{G*cRUOXO#^46x5+dzkckTw5JE<kO7l>IxV0D(&5THtaX3PujI)758$7HOsN~nlEt&xU0Q3RVKmZ&Z638U-a5NYSk|dAhJ#=D;lnT%!)HorKLO?{Jj3dlAVn6{52w)%q005BAhKi4~*CFtBqBR&LTpaBf>ET6@t*cE1v8qGJbOy(DwPCrFuPQVEaXqqlRvAVCSoz6QVS1R0vI=ON3Tr+vJU?x0lOAjC0A^Dom+m`xdEMh&P`f5}N?C;&iNZ~xNZqLUDq_)`M6yR4G{>}2tZ!Cb;VQFi;VXW<R}#jxZIN<580I=#3&leH(`q}4iLasuDeHSgR?_7^fV#Y<=aUb1x;pK0I_^6q2XMa-_h$50-X`GpU7*!(B~LrsKN8BYdAH`ZMW*6!-I8_S{s+Kj4Q-Vd;93(u%_cCa`hN+xy#(#apVrgPYQM*O!1Q}|^vzc;^zCna?h8p(p=Xf0_Z%^+7&Fqo-<+3Y`^+d1T^pbq*lF8WsI}yqH(O{UMbe>PW<Mjg6N&bDmc~f7hrj*^Gx$AFJ~@JR2zLzAmG#3u6>r9@eX&FMf~o~rAcqvz9GHNYVRDIKvL2*y^p%2PFG6CpGRY_B@{RjNWhi$I_Es^BIv+9zKU!(C@`;^h@@~pjsn?SOwQ9GZG=ZMtY7yW@!kK^GPUxzt2F&GS>x;4pLjdDxG1ig$0(29}5hxec+>(t0Gp!ALL6e`mPjVx+_V;ick(0)SUaS--uAsqD)uuI)uHm2D&lMO~Q+k%0CPvgwL~!f9hI8{ldyF)6hzT2*^DbYq^G1=AonncY6`wm%G5IkW5?k+aS5vpC;&O>YR5b)bA%jSe*Tog=-3(lzUd#iDq!1zjUfGI6yR+&3rjW6I%(MLL-5{X06B_mn<>31~+;cXk08~l@WhtK!?u#LW<IEYAX51^*w$#<7VN&Fs2HU@?!VBOM(oj7d6*xjwSdsNA>hO!YqAXbn#YK8uQRHl(By&Oo)z$~1Od}R2cN)+2wvCX44XUGxE!V8WrGc5*Ay3h5xBUMEa&oD1gY81)Fyv&ETOHyi8AS*kM(IOt0ZmbEGmRruyO@4#?B^4Xj2J21GN+BRH7oOEg8O0*??o#pHGwezElARbaioWp2KXF4OzA~tDChA1rn=F+QV>-;Zpa#~4t)io8^y)10K}R3SS&s%ms7oQIrHb73a}O7><gC{Mfv-f+U!y#EX%+`lWj<I{|bu{$$BjxDYt|Vg&Uh;362~g+cw^$xJ|<6+2jGqi4*o!J$Ac<xMhK4;TYJxk$;+-!8{yYJd_hlH<If(&aKIJLj%w04ff1Apl7?~`QbHDjV4sb`60xoHW-=IA-D*D&sGVOt8U#(pi=ezLx@7Z+Go@1F_C40bx+O!-*wB5FZNu24+0EgDqs^#W3ijZf=>Ehv}jZ8E{*|<Ds;*mQ6-V6CqaIzKId{?xVA9!0G;mw?XNiZQ#Nzx)#bLpcq9uFtCqK_<r#fTE|3o5UJXK)B*NK>jfBT&%YsV`5>7k`R+i0p45l><QkCPePas-OZWd3U(=wya`XJ*ex<>;pUdSyvb^9nCR8p~o9tmPLik8lQ=(T%8AWYeD%`kp;JL#^U9X~*cPk-6GN9P+Ph3tc)e_e6jlJRxU&v#9Ma)&wAimT%snFfg7|NX=$^W2X^Z(~eCC@>@3vq&NzJn84d0~KUpCeya|P9^_=#wqtX(W#EHifwI&seMsH#K1kM{DjN@x6@B}zyD_A?V4KT1@ddINp*GGMnx^>@r_wzRv^%-wwRWDooBwBHw=T1PSXbxWY2|{6~n{@>0L@ksdp=_dLT~f3s^+ZcvASQC2zp7M+E<1(oK*N*4U)N39JWFcD>p<i~~i5Bwn`yB8Epzh?s60+U}hVl79aC<r@8lthVs#tMI;1?#}+*zF7Q+JHyUZE&r81kzFtqh=uan4+`T+JX>)`3W;7jb|ct8?~biPLzm8wbSsjQB@Gbc61L1Qm%T2C-&vRnIuJ&seu!R0ED0@PN%%Fo{|gYrK<V6wsQ8C-a&D4q$upv0S5H*x^Qf}@4seTJWR<)18Wkh56ndYehGoRIusn7*d*qp~v>jmieeB@Yok5p!pRo$1Qge(?whUDikh8)H^9Zv5eW9!P&v>mR{4spFbe>u)E}j?1&n^3UKQ|TXDgh~7LGuSez@OeFy*bc3Z^YnpvTjjsd}1jf3He1%<U{beK8<u=lV%vN(hHE$?N!qQ9Z_qA`^urj`C9}u+6FaX09~5_Czp>yan(qODgn=~+`K5@jizwI?WAkpX3Nq3`mYG0_-`>$WCl86ILNXpVJZOJMyp7CK!Gs9F3we;#7mFD(N$}1VTZ_DaOk#0hTfoXzr<&V#$@{&SU&@UXf$!<^__`X2SYOcF)SZu1=PFUK3%&9>AnUg3BtEY#wIo3+<s{A`UIe+j-P{kER#QA9~_41`4tM4YG@|X!KtC4s#rcw8o&-(ZT(d$SI>Zv2{g?q4A4#WJ1EgyA>SH$4#U!oH7ih^W=IurfB!=$HGY|iI1M<dAN0`E6Ez*;jLPQ1UB0EMwD`jQgt@Y>Jx%2md;=+y2s+u1?Y4ZleOh>RO-in*(YivyN;1z}jLZY4jwf8{gZ76Z)H;)Fp6uymj8vrc7MZ7+d#ZImB2-m9YQ-IPa2h~GJq%B*2`dz&_Ki5l6h|2A9c+_K^Y<Kx1YtFj$3Kct3C!+yX>UTD-@S*>!Ve7na9{1!$+TYPBqL&c4Z~tXrYWYEZ>UJ9P19bl>+cz2ZZi@0Giwd#^beCMo#3dp!h*;TJoa=2Se==kd-&){uI&}@f{s67_8iwDK*LbKKIb62EyR2i0qcPZ+b?0!J1%kt-^bYV;Kf>VC0#9jMpXcI(s;iU&Cy`|*Vt7RC&X17pki*#lmyhihRFcV{FUQS@G628#9BwX_gxQ6zuCV@+UZdYoR`>B-MM~^&MbjN@mJ1()BiKT!WQn_#1zi1QVCD76oBxHy&E#v%Sk%8-gN#CSX0n;0vX$LnD!UJHq?)0_Wo$78o0Seqb?Rfoi}hff%r7|nNOmvNFc|_a;w<NBi{_uV{WF~s&y&BRp)n+QeJ~vA#QpojJ}F+SFZ=kMTLpEzQZ(#FCr?<mbcdtSY8>l*1=xiR36H9$+>1EX*XdGY1@{PjmpQ{{Vy}tNS7dY?1a8uL%j)vIu_2(UqQAvl^;ntJczY0N>*V=;Qn60m{DpW{jBL*#?Nmh*|s4+2<UrJ(jguB>oi2%1m0PEgnU+iFH-X|2-Ako1wpSm166-LE@8n6RY^sf5}d<X{-n2eRk>tLqu}#Vin_=X2(bz}OL*>=WK~cYqY5z@4Bvh*i?z!|)hfY9QPrOjaXxB%o7MM(cpl$gF6%T-DqfW6GtjZDS(#|#*9L}O6DTwAdq5$D$AxG4-gvmDe+T@R;OU0a@QAYJib^($tHNn}sU_eC#MEecE>nwhPS`U{s|aR1n#Ot4mk*oJUNG4iFqdX{i!i;Uv7J4J<VA!mTEHUfHmkKO=(9K3f)tiI#4!0k1YUR@hg`;Xl~yw`|KWY?{m$wmNSUR?#;#GTtby6;E47!6<Ja<q*)}I8gicd{+S}WjR!yl79pNCgEg1mdQFBlo9p<|*Fvw?uYyrspK!6Css;UgJo(KaVa)U8lH}c9JRAv&qNXi&uok5%lzp|7!-*78<+?X1~x2bD*$PP~->D^8c;DX=nHv&qO+>8uagP`-R%HG;kKOw4nBvXF2a>CG^bIOgvLdjy06%%|Hf>k=b4S=atEyds|fNuSD-zqX+S0-QH+W(euT*+!=DQjZcIrT;EO)A>-z+rzI+5MQ-P?9GA2ieyHn)Zq{B2DbY2_df&y6;EuG@_By<sxC;jJn4zd7drv#*mHF2V?9G^r+Oyl{B#{2R(5x0<12^dFMit!J4hAI>8FE4}w6it@a2y{NnVvNGerdkUyaig<tGpn^r?x5QbqIat*z`dW7T(qq2`QOKT4sX+0m0#F&A3!f!l?h)Co;3}Cy!=dcW7$>cx?+i!q8F&B`nLmIM5BUg3@Od&r;nnGOy^0&&rX|8sBgxn}S$Hhe5!tdpjnEmK+sjOgA&M;%7#dPh6+iE38-*qew`hfTFFsL?5<5A5%e8>uU)-;QC81)o0_{beLkb&*ui_OC3a%rT18%~mVS`m4yHuE+Uxe$;#jPDF2eKvEWC9$zddg$1H+zG4(Bq=8#y06V+c6I6x^lZdnd?~aY(?LXK1Ie!s^+><mLaW<MVo<TRY#^u+4v-!1LgV9>%lUM$@fck;882|xi7ZUcCvG&oa6DqYovo@-G9o?ww{d3>2^7)%h}$E3(0`#e<atNDK!O^h+f>c*n)<7#uV<VTm6(U|6TwUuPhAjYFCbD@waK00k}4YKRrm&wzyvZeE{PlQI?mFz0dIjJa2uC)BnmJFcqJC;yfEMWeiL}&k=1!NHb1{WE>YUeNfrFiY!WCRaup0>e{f<mY4-P|d3H@BEjd>EFkD|A|Ktwq6)D_GN*hp%=!ucnMR_b(cD2_e$azCxx}nn#Qiu0}R2ijb1w7{j<zTZ4lEQo1u~92vPN2a`=IH`|ZF-xJU^+XSP0{V%ZYrUKHkFdP@jnX3@1JaTlZn+>nAhvMmjL3E01)wIaB1xoqz#z<!bKE5-_vf=SOy!D>1AYE$$DJ(OWl)nnpx~FRp5;5##sRW_bihVp2K?EQdqU(0;sD`)Scx?C*zROsc&`2`ahuRv;)VGw`HSU7kzhdr`UhsJjDWF)nf!nS=1Z>l`^fozKmAxft2nqB|&ZQ`n}17{}o3FbK5o~wP-0GgfNW%IOq2hy@yh4;2uFP!8`Y^1rD-Ag0XR@IyiuTa@Lx42%TBxeK8z=QjH0@*0&^q*19sdZwXhcs}S3$6MA<m$rOJG*d739(9pqIW3q29)IT~nVKp#QY8t<c%zZ+Df*BX^<O89Gi?PmHLMr;V@95%suj5^Q5Y`(Vya;^BGZh|+-JJ0PBiNBB1$EvKg&a~LAQTwQQD|lpA*c*X7CK7zLOZn%W*h2isSB`+M9Ss`bJNIEqY%2t>e)h5XK5Uy_YffOn1@shID8X#)q=E;U>eB`I*MUnSW_%nxDu--V?0(L!(FP}R%CR%UTQ?Z+0@GgQuh1ev6eJ)vx?V6rs3ws|3K`Up!t3jUYc&KoDU-tttd{|`*u^1c&X)eW4hc63c=VSRQ7(!Q;cf2z(-FUbN}cThLNv1TD5-_vxy^GJj^nu5VOo^0KU)(!tYLU1HhhrEwKKeW3)s}S90JZtRFrYE0xwi4iXEO!UsF}4vmx^u!P(sY<|QmrQa+kij)uokmEgAJ@^sfz}*uRRS#wCB+0Y_fI)%lz?I_TjjR8UAS5x$0rH~CWJX_0cYG*FKM_VnGVwA2!hgd88(4erw|n#}ny>L?pdAbn7k`M|#AQ<NpgSW`0?A8XKuuoe)@KQB7KyMxBk=A((-g-{FqBEB!aIm(jiLINJ%SPtVLN|8!thD72VfrEXKZ}s1V?smIP=3VceLIxl*x>5tg^9Wq(E%8)>lHdvXK@3=x-51)sXZiCnX>kB8&4P8;dTEeHzRT+CO#4go4vC?!yld)j;O>1q!GYOo9}R!}rHAR#p!r_AFL>HO!pdnu|*{8O$L(dfp~g?mKcge8{sRp8_jT<NOx6uDYu-muZ)O(9vhI2hWp_vq;Q>_-IN-gAYbn$1uVTvV-QwMbr?hi;!*f_+*#*@`}odR+?~JYPl<1Z~EJ_>F1snWk$2Q$KuQKUv51_doRa>#w4KvRvXAP)F5*9oLwM}V`&0-Hvg&g^AxAkB^^uf577@Hnr_MEW;h^06M<`(T=aH)2o!C{OZP(boDlJS-Ak+F?Sv1sb_x0~#><+(Mxp|yhjJF8Z?v~TUxS^J)eG_Nkrx1(Si~9Vv^^clBKyJDLB|@{doNDQ7NV>ALo!<^bMGc!?ErfGY4U<iJ`zsgc*rPjK{U)>w}TTO;lixF{v;<83v-L$XHQB^AxRE9#Bx(aak(fK09_DqIiRn}Ccb{w*?D=;O{_)^2X;s#@_cQ0t04x0Ep#pp-q`}Wn#1QNJgHVSiW*K26@aA;0ds{Ja?do1c&^Ygf}8XQ#D$j7R#>1M?L%79fGxX-k7R%Xx1qRquu&1MTn7rc1w{iqg+LD$a#`1V>LKXsN}ccPutfU+B;V8})>Ndmv5i9~TTn?3RgcDTYZauP+_Xi7H&I$=5r`Tza)?TW4J{#g5#Ve+ku`Nk#C92LcH)NMt>+vJUlr^?j0~yFHM}0HDi5V^#b*)WmcO`dIW+5WIg2mkY@%e8!w4}CIn*rioUpoX4mbTZ@J-<@Ocj|5Y`fMg0ulcVhX}pj5`K3?*}MQ$YL4>k8(mg19oCpg=6EMm41C<IZ!W9aIpsP;rh~Y}UpR!3L>P|Y^pY*j$2-iaxF^FP1Hy05aA}rZYA^?^Qje46zR1M#H>yId7<gq=O6^?}0Yf##Q@T62s42Pp!o?@PA2okpq5~Sk&AM7h5m`3iLbt|i!5}ZL8t|z!)Taeg(?@m^mGXO8Ga7T|n;A%E=v>ufSK~o?c*OK|lsvUF{e(*<c&e(4O*PBZ#n*shlNpSk#HMA!7=CDQl<atr4`wqZ!Zka@3Iw1g!%Be&v%cA&$qN|{8Y4#U2a7){dVw7Gb)S4S4C7vHB36~wi=?NN@|sw9^M-?smC71M#n0W(-xwcC4}I=DL+do)be?e2-K&6<)Tkw+t}XBGZ$oj$`NziC1t^2Ptl<UvRjD}4(QKpYjy0h75rBi+`L?EBbTgZ)?22todSe9Y2=pfJ-K)D(zig-z&!HED7s%>`xvs)Zh1ZS@v;jm*>uFDD529)EUO@LTu#$;`4zyg$#ZprpXJ~}gX-NM$I*q<(uqI;z%R*Y4{-24K@V%L=7$=%(W}}4}L%*ILwCfLR5Q;z*gOZY8x^p5(Svna<#j8!r=zuy!xu%K7JB{3NhwGh2i=6Rs`@3%*Wc63${s`(h);`;wqEK6X|5YKX@&}4iR_`;Thb9d$7_AXl6E=!BP`dQszdp@0{LvV&^+@aFQWv(Ly%M5lwS~t7sKJw<Sy)Q`Pe5=(m_jURQ&GnW{ayGmw6X&Sv?sDEA=?qnWfE&fh;;-v9lPf@NaH`yG3egPI=;H~q7DAPc_V0OnlaBM;RKTfe-Wyk%+M}C3a5pA|B+6bJm$d|EPgf5*-cXlg~o1cAc=GN@h96S_fr3H0jUQPc6zs`7-gh<Y0TR$W|yC_&Wr%2G3JpE!3TqI^iLjz4d&UDuYksNGoSjOC5_{$E+a1jiryeFGR<La0mE=AtC}e*Cih4DmD0<{2g|qw_UoQ>+>3()s|l=m8qyDsrvOpZ7zKs(_D{)N*9K6@y0Ew|h4y7#`V%RM`o+3vfw3-jvep|;&t|(x)+NfM>WAu5ZCpj7L*Q@bSC<FHl*Fcl4*~PA)XhKJE3ernk(+r(+%~*DIpqL+hVJVn_OhLXSu||cq@do7kWBco1D>Z}VXf$<h$!y?%{(BZRfj3H0Q1=cwxD8<r)e>%pg?pug9porp)3(Ezsv=CDYw%Y0I<O&4Fc)DoId8=Y`RDTq=><5stkgl#!J^8I4eithMbl9e;k9^g#4qT<ze|e2e?tyZ)4tKm!B$Xp2I_UD-{vuz>EZHHfHrKyrtwVps1pi;7OFSe$GUqV$3feL>rWoHt%P-vG=p`g}WwVr-n2I8R@x|tmQu~96LDUZ6gmwB}N*DL#tiHn_xIN!Sb%(?|uOpn3|$c>8j28a+L7Pm$CIso^VS&jF*v0*)P0Pd)-V2W!cEFxaYOg+r&xZa{4efhu`w=&Iz^+T4#iZ2*Z_#+<_wafe-qG`{Z+zQ>cwzv~j~`nqWv{zK_4pG?Dp@2k3RyX;)m5r3}09fV%9tyTcFC!re>3qfn=M2}XO7tQ>unS<E||nd5p@Q%9paz;9|mOot$G?fU9ahbHE&c=MoWDOQX-==nS|8f`^N3ElmUayPE6jwtGZ@#Y7%3KoG|2fp;s7^bBe0-!*z2l*)5(Jw6GYNMn{PmM#;Xb8w0LT*ez_RggmoU@SQy{4KA4g^IV?|L?}3HsVXj7uE08vtd7*Ry7nm!C1nO_tHm9{|ENpn`9s$d0e(06i<dw9ZIWKUs#HNC|*IE<Qyz!SWf-KI9+2{aIR7haqEc0y%DbUV_xc|KtRASPITzUbD!PkDGpZ<0<!;a&(I@Z>iL_b4fM|SE}+Pa1OF*QP{oAz6#GqCFjUUY*KMkQ-8gSWpkv&%bdT|TvHg<RkZy#*h-z$RiW8Sj})r6QU{+Y)ywd?<)1<M_QYVMK2IT?zxpKBsL*I_BVit>DXZ;!N}a`pI{8mJjwC6>Ev+Oy)OdEkRQ5i~lC&;1k|7EPFBT$|b!Wvl*Wg*X07V=%3=gl6FrmVPhR%J55832M19U`(<7F50Fi{obZ&&8^nKjUKFMWH&=3(pYP7>(WXvI1Qs&QZ%1AedMQQ2!k6DsJD36;on<QbVvad#H7Ch<C2-L^AhIjTUQ7R(j0an5(C2D~|iy$2~PGM4FviF`6-Nv$Dy5#vF|wZ}gGK-q!TmrNc0Ahi>u1a#QE76vMa=`ssLRFR3%|JX4tl^wp0B>9i`_%&|R0P<T7ydQem>ynqkNXxd{+>02TLf8)!9h})7gzOrIOs_$#Wli8pHD8~%$b2^eVa~BnhrFh%J_J)HuO#UF>vjG`H|7heJ^*)-urqnRef;c2Uf0+jH->kx_nEd09QX=r<h`0=Y0$4`=ay=lBNYv=bSmMq7Lj0MGrQ(8%cmdjGi9uSgKVU&5pJtfT0|SBD%Ib?!#-Gfh6jYIZ1K)>CtKyYV}H=WUq2`x+z4F-8AA{7xey8q{%2Ui^z_^ut1-R=6FB+mhoN!$@tQdP{s{S>Y&{cWy|oMaYvv*Sf#(pVzUq^4--586bY4@cjsF)?PQCMT2O7N)1U~~^&4rDvDY}INb_<)m-rB+@(*JDl;P9sn8@~T?RrP;iOHa#>0(#lbL>W6$jz1q3hxfg1@qTCDUHtA^oLR249niw>L{O>R-cMBEgPqh!h!Yhjbtef06_<U_cRL4+o;#n)mt189!G9~bh@dWP3CtD<y`G_ma%qRwV)o`cCN4OmV%hXJ=BmqDqWsyH&Efwq8>YH$|MZf4czwbqL9I7MCNU|X6qyPPI~mGuk<L#X@1St)wU9<b4ncPq@fz4Nn<U*h!`hUC4@^V6u4B_J(bm%wxCwRR7O(oLE%~p7p5_4+o`_Fa<7$THO)Wts0=3d2@B*V(FzOL%Ui07>z%$5ivKep6ca*&wKqY&Oqslyf!pXLZ)$u_R)Px9`@8Fx-umNLD(C`a7o@H#Crf3!h^(nCi1da7|k0M<C#;uX7fmNf===Wl)(Sc2HetzpApPLD1i5J&rYgE5`s*jlSO;2g1@>ML@WG(z*s}&b2iI@ZByptnqx?@6`)pl9*S97<T$A6Cq-t4egW1sEGL;*F)TfkoMZ`{@-44XOJB0~*@wNyu>uw&gU%UCE;ondUro!WHhsrSZ28xihhVl2z#_-paLN$&XY;h2mjGBDgo+AWAAvwj@FxnXTcAQJ`8;e`lqEEXjP2yj?9{)MlmK%i1{_2uK-@XD|^dsnt{(KF5CVx>@q!VlL#0$n<*tp)fng2}(bd2=h@GfA*#%n_?zAVV6NHV#akYnSUD&+S{KFD_`8#f1<Yva*Z|6AxQ_e*iTM>ymr4WHlnQdoE}Pcx`y0Y$zF?VseeOVukBQnmf)V&LK2P74cenukxTqbST*IbwzEWrcO>Xp(&OuWYOG<S+H{1J9sQiI{t4mXU^A0sFW;yb05R=YJExIT$TD1jmJ&a+Z{EDqvRUpA3s_;B(-eMMjSr{7JrW&m2~0JCJ)KGPm);y{UeqgTt0$<?cYu?0~v=N{lm<=!2MmIxnD^EE2XtWAwkXqP>{U3(^Ui_zb9|Rg8?ELB{wotfUYEu<Nr+W@g%Cw9RIja4%Gdma*I_z<iD>5f0(7&1OjoKjQTk^io6PRP@kzSi53v##ffGaY6B{#p@DAa1}Q5YY<`oiVDi>MVyTK&vZcZVs5=-Vj4$foRn6+=+PJTmxX7)I&at9dr{uodBH-LMkS(DR_=ro4OMb)UEzvBmGy711&q6Ccizl+XJp6Wfe0==tVq?|m1DVGK{LTV!eO}g(%!8#EhR1I=q1K#6KB~PFVGQm)je+irXz7wT?alt=_i`+61;U=JibXy_<ci|YDXJNBt6CgoRKpGDoO;@ktyz57t8eDb&8W7Fb+#=S@|93eE#9q1f!{YR@Si_QJAnjo8h{20{^;<U1^G4KoeU5-m%xgM4?qI)KPde+LNK&sYU8lCuRwtVj)#ovgZ;Y0x7ooCk7VP7geF>#y>fw6hqT~;i)PD#U|6d0$lS<33*Hi?ukMQssJQxFC(=LjH$p{Hf(dV2(@$3j*?N9!tO$ieFZK%zF51L)XFK>{R$!{_NPJvffGc%r(Cnh~6;AAp&18sUE6d)ONL6>N4)9*#0vtf+ePu&@U!^n{gzW1uap~gwbW8ibE_MLFMo+=7xEpt-8~nPawExg<(A_nJ{_^X-fL#F$F+mwn&P=b%y+uJw9U_~TKr7r$<6$a@pBYF|7d5=P#I<EnaQe4dExP>7MCVdHd30X7e2AaKR2q~BNPr=G+XqS%jKVJq)E-uUWK<|%E`Di4hcYI~tmW4Ic-HyD_79&K$|gNYz&A)lQr7?xqI8T>@g;^<MOjfCTfMx9k^xC(U3i3+SNQ5zRYZfrDA5$hT`Di)opL)RnM9EC5XMU8dC|fp6ntC=;KY(`fz*KL=bpgRUxi#XeAQo@TQEZr^IDZ!9b*{b^oH@)p}Q&8;n-v*n{CTh;S1Yg^=4sU3!FG-TDr2YA-qHw62#iI8Z1z-$i$_iI$q%8XcI^9SHT*f6GkxUN?i#Eta_EjM<)<MFYMj^+0f=}ln~-XFeIU!Gj38HbM|7%_ck}+9Qy#icO-Z!f2rE=IyL>TSV?XTuL{QL8r;TuyD7<u)oy>&C^2&MiTZ#P^T4jpn;X4@&M9xZP)p`SOQot|iO=H;%s6Z)G{YZ@kaDP*Lw(-(qm5B<10Y*9os%8!g7JBuAjw@POv#lR@U%Al%Jx^Il|Q%kjzc7pxTQ^gm@!`o`QE`cr(;bxjvlF;K!TIi8_hQX!)+IZ^ObA`bqjO&Ehd=?iOSU#BO)};C-e`134^;FZ+1ng3T{Lr-wI$!;h>O=`xyyA!j*#5qcK67vGd}T4-`-YX#qyelP(y9A=EJ`Y)j74EbTuL^x<=w&j?n&6G*PEOva(ioJKiF@A%ZI<5R;-oPV#NM1lWnA`{fuIJ*t*n++OI<G(qBz6Vv@)r1mkT!?DMsxyV=xXI@)!gt(i9!)Y*dn8OM*^df*r#|9#PZGtjC)W*blZ7b|nTUkzdUFhMR6^zIby>b7N4Gr`+=*p&X<j&j^5ouy>vdJ57;^lH3puF5m~TGjtA8=bl+1mb0H7Ps*`?-h>~%dX)$+Z9+hFivYEX0%3f5`%0{8yR4C5`FlU7pX<e>&tI2>1l0tXxRtM%DL06k>w?*&t;C8t!i)9`Q#Zcp(%b>3QWiq7LQZV$71ia)R-F6l$?m%|9$jpsV{r$+p<s~qAV_X(+mMRQCG4y?j&K?bdcDgpOX3Dgdhr*CBC(73R)WB+MrjZ=-<kC-xmU`g^IUfxtE$pSF$QF4<XPQ_!e4EA}rbYJ`H)p$6h9DBrl1GYr#HQz9WO?&C|ifRwe25ki|nZEzP$pX2_wMHi59J=h(6yy_Pp$`_h;gG4#(d`|E54GAJ?Mk~1>g*0>#QP`G*j;3IJaq88IB(`hgk{GU|8}W-kgo<_%-^$uX|bog_U+))*ZwGki4=&Ie9+}ya7_$F-OA{XO(XK|=KdUt|CD$vNs9j<u`exM1$;L9Bk(^u={y7^RIsOrZJqGQUaR{9#wGHH6Bz({NO^S_5q?x$dRn%(8yC(ZX-}83L#dGc;ZO5%_?GLi82XhezHbUFpEx~TRFpIfpt|@Esxp(Dc_X#?d0Ak!lIv70-ZBFd_$|iUW*vyW%L}2l>FM`t%0=2~&%YbNXTx){gqERJ@pPVjJX6)7A$#Naosw!}AkDbg4x$1qEgpISDkosXSKB-tq_3(SP4L88#J}R_U7abKP25B-9Qo*>8D<Q6=*S3mf7(tH*bT&_1y$wi$J9<_5*6rK@Q0J;LO!*fs!Cvk_`LEpVdi`v?}n%{LJzQ!a4|`JkzWcS(cw>c(|g_<G;}1xhha%O)yddRk3Wm9Z>rF+kr8%OzgLodM?b{_rQ$H31uJG+pQx>-3)tQ6K^7bHG1UY~f&JxU&SF3_JGHP3+6tX-S34hI4ddg)1-!jNX=V9rm@%lo&uI@}=v59~xmDF++e|krpq2|iUHcS6yP>nM>QsHf6)V+--TP_IT>a&!M2k|AutLGI4@a-QnUTBsUXFJsJ9@+MswA!^Q4}*AVK3v-MBobjZ>6BF)j4?%n6F9(f`C52q5dEeVay{&q8TPlCjdUREzUM-4hfz)u{xotC|v!MODswe_-BrHn5&_F8qgk35N_8hHABD4-3Z6Bb{$$%h*E<ua&;AyOj59#*>wY475KwsDwd~hT|WrbzrilY+NAbn3<GnZhgck{-I<7erF+Q;(R(;A!|YVn0~Qc4GU2>%sxEzT6m?BkYEeweU}b+E{#SRZR*;7N_#JlxlS(~_(vpWt@Z4p{Vwdv`&9`FKB9Pz|e21BAv!H$_@r$J{+%eFWg-SV0-0^!P4k1@_Y;3_dGB6MQ*oB$sp<PSm2Q44R$ZLlO!*<}J1-rrrYL6MxnBJZKcW&_0Yi}h}caJojNwwvC-${tW_Q7*r-XVI`Gdb^!5<{URAhJDzcUqCpg1Q#}m>4q!S<QF#FDg^PpcnOyI%XE9?<s4@DzUoslBC7-Htbp@zl)kAtm5c>uHqi7cWi=(w+bEsR&_A^hEz`*J)mlgSW3~(b$VjIb4tLl8$-B0`7a(@Ha4WzQ=*jHJ!c&za6tdPDxU9P%L};o@-@>1umoruf2SvFD=;rQqfOsJR+Um#WvLny7761>3?KgLR(M11Bv<wGNQg2gS31-OjaGQ(q2Q#@T4nvDr50)%vXkWB(V#XuW><FKm8oZ-?%J`9BxgycARO2DU)_-PqbDeWL_FT9a4jk%LeArU8L^Z58XkAZKu~pM1zm@MWee3i1P#(V8vLp!Nz5?euNr`u=OAgkW35o3JTf1vhth>3#}G9f=rD4V2IEoht^s`r9}!_<>l?%Dh(u7W^<l?CV9(9;klqkBn!`hBITX_E*t)M8R7VuJAI&HfDTd#8Ze%iXYCg$nZ!jIrVl-WwNIFi~2c-7i7iN1F3BXJ}b~8Z_vVy(Rhu?NIoyxdGe-{#m(!`;O&Flni=d=m^mGpgxzmnpbykYcqaU#6&SV#rL@mFsrX0m8_UVRZmPUkWGzx7#93=rj<F{=zZ^{#>AcgtW+i(KFjX@d895$z@_ZMEEuI4$a*>aLY2uquUUYJ#Td(P{#5u_sb&?0l?yN>651Ci#q0EBGi<oQ)vr>5II;nig@PF?{I1I?{dV6bYttf=G^2XQmu0Py?TNbi85-eQ`M;gghC(_?Zp_nV@wsa!Horbp=(IT`s65nUPsNIz(9y^N*#aTC!F6pXWPf`$q=G@4)Baze&}r{{fMz2uMa7MiwGmfWFv2f62h|%RXIYd~X)1w-i@k9jq^h;K0s%MpyKX?(DoRf?)IPKV*S!<uUZ2<xYFKtv^Pp2J_TvT%(^Q^2R%|{J0+(6zKTeBkiIO!*c^A*$Bi!m<PEa7<nuno%CxX!-p=7tHMDj(rxFE&_@K)BWzqPA)h<%8oh)8(ipW;+E9!3EWo~EYSh3wilvh@=GyB&w5u?1>(phVDAcJXJD?Y{%qI?*b$62tUg*h>kW{pSW%@qzh7~sYfv!F9$n8Q_3AFeoUD4|NOqY-Im(daOinfEQ(pw%yh!6^mR>mgGC6R4k@U+CL4MPachbbsvMNwL6kpdxpBDEl3v_b;uoa2JaFtnK5IkmeFE$TF-Sq1R1Zc)=CxY;-jOv6X6D#*;)0A&YsP3spO2ib!NC8*`6>eHsf#Xw~+?4HybmuNQm;W#eFSOj`*y%FeKb<B!Mv$M0$v}~BvA-h;;1AOFSB3iQq?$ukl65(i%*pf1g#G}cHA%@M@UI#=ST55$(>mjJ?H#|(6VLM>6AhEK~R?q);i?x`|A%pm6t)4C_)^b$r5tuv+rNX9@@DxrDhIG*rRuCzF(Oowmm0A4=yMuLOyr@BJQvpGlOAWC64b>B_urOmT!7?WYR$0IC_+iYSYKue;18_dx>nLVfd&R7EQ5v7>Z7Qu`Gbf{j3$4NWMIfMsf^n2`IT-UDI0u7>v#WE_*ezw&vx3du#RE*zq^$?gxplB>+Fk-VcqRU2V({d{M5BIv3IS=p9=E-*oZ<vl6>J5O<9S16E_DddG7q#V%<Y?9IlBh7K_eOzpX?=mA|R{Zf+J%iry@lT9ohDm4^i+ie&O2v&iOl;`-aS1k@{%4oB-D#1qo$kofJgRXV9>eC`PgkAWpPmS!{%y2PwMR<^C%v9@8*lh8fB~QMdkHN}1DX{Dd#(ZG^65Cg(&w7O@bvLudz2*;IXtpv3m_2J}>+r%W7hb;^Ltp5%=nsl*-6YLqb_n=EY}*weDW1|divf&bW)c`K^e{B9`w{i9<^b54LP558JJ$n7yMCl&nwC@S$TR(a$$h=da{Ep0$gBau?OzLS|3{J6E0iOqj1ig7Wgca0m7OECi=@a<`bVI5df`x!oGsjEMBv4eyfnSh0P9h#jC=g4*;)H#ERA|M}12@T!$iV$qJK_#U4iBv43y%)7$YaKv35{3a=d(e5IjIb}%2Q@5r`?Ll{Ku;p%D1PhN+KmMz9tb_j1f2|KZBH5n8cHD2Z4QMu3KDD)8g;hfe}HQm4{3@?_Wh8Bgwu<Ay?Z21$Bu1Ah)6>(z+`zC{2vda>7_n+9u}shK4@K-G9EIf>#rzVwY#dxYkyKw#YmkA&1zQm6%)@Cpy>f^cbI<*B|)w1Ls(yIy=E{@m3HwFfVTcYPFz>E;-~TsQ;!8`>QW#To+Ji9$4v8N+fTe`UB_#WZe`m`__>Ay6pP%Z)%u5NctiaxXN~G}Z=_&L6`nw!d>8%yzDDpQ<CRb-g7?2yNJzuu&;rMBRVs0fgc*Q{6AVs56q2j$oC3qA<bMdlOYA0`I-k{PqzF>t3{wDS0R^pvM~Ya=6=~pUqDtSV33XH~QDGw0{~99gXC^UVw?An(()a6MBfuWdqE4a3y&g+5%%c-zY-#m11>=Ncz!ebdS~D`U^&eu{F6(R_Lp`oE(i!$H0U#q!sEPGL%kl%E#Y%!gY#P3GohXR^Z7XWvX5|G8)?J_bOYy8;1i!ZhZz4!C>HF;!-LP}JSJ|(wWg><JlU>^8p^fa~`v=W8aIX<y7`468rp*RFOe)M#^#NJghoc>A8~mo3?<^zGVj*ONSli2o<erLT?hMvG<{5J&V~6M<0!lt#{HospOG{K{SubFe|J$IdesFo5%b<*!F%cM@Ojw-eNNaqy*O;B*0UMmI@xk|Ot(uP3>-hnv#Yqpjp_)%#4`L=<OXGM)Hcy=$8G2*i!AUrP+Cd$5ZZbJ~37VIbva5;RR}MB+jT}Uf&br~FT@ty+Dx`sp+jb`(@Sc0N%B%hcY8t{X56fso5I*L$?sOs>l|>zCSS&ZZ8Z@Z``?H6=XCffRl~=MlbJrLOJLxO@YQudw%9aoC`N^y3_Zj00r}}UJkWf(SB6s<2_u`WtFN|p4Yv1SvL{>4!5|9z~UGEWqgBY-Jk_YmTh}VwW6qw-ee(w7sC%P}0w`AWC_>$61axs{LHHrI*5l0nII}oZ1towpW0XU!FbqTK7pL?dq`A_&ko4${bH~dc+JdwUCZTY7JD^YOdSwZv%YuuzI?ETCD0Ux$ZgwV6^Hh>S5xT^ZWlnW{R3ir`hK`aS`Sz6LyU^m5o?9O<7%}KQpG_q%8DuP8s3>joZ4wBO*k6cp#F)!>f7@25cyTL3`Vn%wMk9tuQSG<as1kO9uAeJ~Y#|??)gPz3=+Z)c8fUgWL!xLcLa{QbxwI0M|mna+L`aBE+CV*E!+4XL`Nk3F+;Yk<-)Z8m}ns#xKn9|s)B$CMXU}I`3A`d;8mWgoNbueRa&iXnxBKu|PFBp~psJ|#s(gnR_V$WCs$91lTz>ac1T=)?>M{XEoTf<q&YiIY{g7A$yiu)UcDCB3(Rv*cOnY5SRGN6{btYHOO!7KR%M=D`ONcvOs909l*@zZSd7H%Je#siWO=MN?%xO1hUIiXFP3q?`N&Vc{mTmav%B%=wt{L^Gbb<^snQ<`N=8`JM%)X5Yb0TJd#!mUYa&&PqhTF4m|&lQ%{&#->JF=HO<(|mCs?OgngUO?mmwBb^}67bPMMx9*CabWL=?Cf%liET6rnx`LB7XlM-05H~@<?+vl4k8W6l`oRc$S_sXA3dNuoHc>=q~cx^54_fcyrH+m1N+#Gr1a4ltZ@Y{lN2oS*XMNR{i5?SS~kx+1z{<h2KYuc05(+0)ubz;iVxdhad`K?@8q`_D|+0gLZeHkD+mj|ljS3*214?Zn^B;f<BX3e!k=~8=6YdoBCxR2QP7|uEK=bl+~~g1Sk83yhW<#~&+i>c0j@}f8{__W>qux>-_V|g!AziSfR1|$Lp*tF;)0`bZjxMT$54PVW9L9mrSxa#t;hiYqMmNZ$|8%G3oW;`QJzRE!dPjnX{ozb{ng;}cmob_YoXyR({U%xB(k*j<(cy}Pys2^;vA;<_%ezVXVNw;>BAcL@*`RF?0~1TD8PVcd-DQ?tso~zL|>8PBTD!QN<*c<2uS%bFX4g^?pwU$AVSHIm0|gT`zXW34!MNL5ke(Np-vxTLV%v8TuLwn&OJ~3Brij#)c1A?9|84b(8_tNM_V2Q@>xWdWJ)fMS-@^NY<<f;Qfj4mLQsm4o4P*0_ajchfA|d%w~k77u=UEcr})J2+KrB6&>&dPuGh7hIAB*YeGzQAecRHn&EwudkO2hI&j%t&hQ{NCiOYsJPKW?1g=DBG?u9?jGM(g2&;%<OLN`d_+$V&nlw+FFWMz}zh`6QR7YIOn%yBv8J%<KT38|9s@Q(9)aNY@=>@l<}x7vO&kRbRzTG*w$r*?v^h$X>wA2Zz1O}kEmj^}gk*WhD+4PkcM8##EWjDqJoLsJx5m+m@1KtdU(^nvnL*K<u&xUuntvTbq*X-JL|fG2xFHIwq)Vy)x@W%C)&v44Z6#H%vTaRrgGDiG7kxsQr3k!hqH<u7SLIDPC!j(3bmtwf{HoWpP<Lk!`vlW0E)LXXHA3suA|Iqy?1P7@>s95xYMglm}>mZ9QJvziGRplw`(WBZ^MB0p={(?Y;}t2ik-`Psr|j5V6JRWJ(treA~k5n@j4D?rErSO3!>2{d?u9)W&+MRq?itO>*m@pn+e7$_O=cnIK96-rr8@}~q(BQvePV~%fhZWJKPX~l}?&CzkQNUPyl$&mxT(|qfe%z~8J=Q6!DUjF|m@Vvnf0G?!G^M+4v$17n{T~6p3k=p5}8~T5EnC;#(SId1fiaHF+WPXc&^{w;#J;H7kKhfpA49Zy9Z)z?d$UvZHvOE$$LifuPp&u?xF9$S7bcYOU9S)>08vq@-s}LU?;fG3yfFO44RNsZ5b1;kb4;_Kx6>!)5XIC;MW4zf>b0xoI(Qmr>1m*={mfDW5lMm@AHh-Z?qYek|%9zHCR~hxyLnR<0lY)E_I?IMbI%i~?t1RcpVw(Dh&tP#flQ-)i?BVn6_RKfepiCeLa-?7c2~G?@Xae09#i#U=2$&weYUBYS3|Tmw5I-E2b(pH-3vl>JH?o+K;0yY_tR_m=$&cv}NJcOh-Mr7m{DuWxt&L=;Hv)1wi{XePGj+}o(^tSz&ts6PW*YIMBDn*0Y*uvkZ><ieaOq+Z4jE4*ZBW~U?^ci1Gx65n8j!;-a9m0gJnN)GP>kz?DViJo-vk=&-*VJ2ih_nuj@~rUGW2G)#rlg%yfLvpl&iZ!xhCevB|GILm+wRNH}u&@`Hb#d0t%Thn7A>AK0T5>4DVGPp7vM@Iq_<JTal3q{|7^)6fWz`heu}=TB2h%Fn}GiGQItf?1I66d(ng-^pb!Dwt0=|SRXRK!Db=F%t)xbD&4g9&BPklE>yAET7UaAEE9}X=mj(a33TP;ai;50N_!@}^^HwSyJNzD@5M_U26;quF-WPzAW8jd7YPtr!4BGZyqG3DP0XLK1U*AM+c2PCy#!$VPBYikGUgIwjC#57zt5(wMV!|9*W^UfJSt@mwdN>(=Kqul^A+ElbSC0Lc37>+rA$C?y>CQGy0MX#C;gz4<suQ_1NPO|m00bfr8=Q4MZBs|t2<SnehotW!~@J?^q7rh0uJrHPbw`Mh#eT=XXPs7SN1wYa7X;>kf4Nav8{nsQ-?eNpfj#03Zh)G-XWGxSPM&XnocXdzHyD}>F4eaQoPZBa8n`w{RVbr0lmZJ=tI{epQ(8m)H8OoGvT;OWj24K?@bi26ox;W=~kOJH5?&Rm5>uBnrC)3k=`l?W;2uZif2S>u+AgjL_uZNg5OXh8a75tJ;b)9hCpv0Y`4f~(QJV&Xh7%#ggfP7e$9d3P{^dF$#q`meZzwmp$IjdNC=FY2u25<z#-(YFNDY7(Q%-%dZ08O*+)JFgWE9lN*f^%c$9S4l4uk{hcOHV(LUwW#|w54PD%Wxo6<p%Qxn5kgoI)I2j?u4Bhzuop=$ApM_eoX#8vmK*@jIJ=0uJjjWa2eBkO=2%+?1ofm4>b5XWs+KxRfzLiYxPT?^zvLvLwWo<^tc1_a8*>TpN~d-SE?(Nl^JM>+-((j~i$)e3v9@-j$(-cuVc0AClbUY#|Ufm3kV(vzxcX~86b)v({hg$=Xcm8?cp(kY8jF`#KvRQegCw-EyOgzgQ;+bL5ItU^hg`1N#w7;d|cr{EOO6{UCtlcL&8byryy#}ru!zz_>qvRt0dZyaYJ0|`X>b*ah;52_O}`qY;I|5o8=K9ckPP>xzV4R{H6EpOLW?BWVs;9{JwXuz32Y-nydAk~SI+!L1v$h$LdS{~+B<P1L%bcKl-f6Zawuq|fbuPAi_{=eT#?~p`!v=uZoGh_%*HXeXi@Y>G7MxnkS|DHg}<3jtMLPo#I{S}@r@Op;&?e}_Th3q~V;k_M8ZN4Id8}B&ZHS9<R12}&nJ#1NeO}L;j!c7rOfw)>Tzqsc1k_6IT{o&bOR9S+0*{iuG)m}6Op(Lu}PJ2bh{iI9tm=@38cH^tP;z0DGF5`|~PXX#cD7CwC7)Q<Ct+z@ol2E7dZP6SHm@WOUyEn|T+Bd!?BouM=D0n{c3PZZbmDt!75=&?HNneVjMAr}xxSDQAkxlf&1yZ@jym!g}(U|qo^H+@+k}xe3VT)HoJw298?qStQAt7tUma*D%RB;>4J>2ztFjSU97r4TqhxwEkK%;oR8hTTF?R=5dAdJ&~kB^MdGyAc*D6w$?YL^EBO)eASB1mml6SeQqM^2j#F{Q#Ri*^Z_OCfRmJaWEcr_#9miCGa*iw#fLmV3ZRRKYZY7}RfltZ3LbVK=ppp<H@}h#@x=@$<WovB$EW_aF$0M9yFk@l?N%ETNLX1^9sn9oQvN1PqN;7h4Ek^mG<Cn?bml6YQY~4pF*(__^u6^R&(C>1X{sT);TnVP1xT(_JUf&0{8u1bpftndM=FEp7NySgCIyUo|k}*(bpJ+S;DD@m%ma0CVY2)Lfo{ftvvKItFoyPCkf9gNUi%rKSS)&)t8b=bs+D>@cC#;kxCFnqp5j1;kM;eO_|8jZz2CarqkK4J%~y&OnPWxQgB<pf@`^95OORVT5_6nH|<`<GLNh0k6XDdsVIF^H?N^q+c`0;{W^C#)+7jVimVVd(>WpT6Cxngko<N5ce1a)yDJc@kuj*^ioy&w0U*|I=;cP)uUU3C&_2)`LsZ2XQKBv#T8P!c8s)3C^utLban|=PbgVbk}!!q082`e8k+82j{uqTmcGg}8MvtTu<ypInyJgNFQ+>Q;je^H3vT)m7Skd~KO#vim4%;#qTMXn{VU)P#0yzynVT^H>e*LzgMke(gEsZaeFBhA3@A;A#kXt`z_#2Wc~KO^oO&rki%elqj7tq&V*C4(fbH{=II<s+w#NLM;yQvEGORM=*S0#EiAOM8RR6g&FOONnFImfAIs+{GJY*DCGdRKl&s<V_+(WIhR(R5?wR$v?xdytkPDFtgmml)3ShMH;Ttifg8;1Mf*HSSaM4e^`0#XV2tx85%E|U;PHDSX~&|8-5bpOeL6ghYSR+Kx9K%$Q76Y`~SlvD2x?AM*1a#@1)DD65qtLagd+NXdY)7xJrFk=5Vo7ApfP1X11T;gS5`h`@*i0%HpdZ6#er&A0d=BY0K+ryv+XLio>m1<N_UX&YM7Fdu3cZH5X_sIUBvko1ChfyAE^;}IQ&%rrgT^BESy(}6nVeJas?cXAoiROp^_%zpK5Vt#=N4-^laaJ9HoyA=rFHpPyz|(C3*u=g+msb`)$yjbbv6&STvUm{~3HPRBLA!=1#aNDi?ggNb${XIYXms^qfeUz%9%zY86|Z@kw~!4h{C|%YPKj7BdfTY}O#M3Y2IU%=s=%idF{t7gxu7gY&?tf}5j2?85*&D+2&!VM;PegiDEA0bm~@TCRx>2YbDECQ*&*FcR7C`msNJ@BN!L4pPwm{f(J23A=9birc2oac3<F1bmru>VRvcn4pRlRQ;;l2#44OI#H!LUTMO0X59MCj^a)fMUh5Uxr#NTN|cOusx{2?e<vGh?OR&e>83nM)|Y2OxvbvT%akTD^&j!9f{Sq4H@wlJZ&Snt|5l2p+90no)I06xOCK)a%e1?H7p2C<VT26=q0$1BbFm7tQn1;_E$KGpf1l7)NL<nucjZUX&|eM6GtF#Qg?<BqBnBt>}S!)X>rX}_muMvlN(JDW#Ik3hV8&h-AiUu0vLSoWgaENLpRQ75S!<IHR_7N&cxnZtyDU+PK#^fXj*+N_KcBKtrL0+g@A{gZ8XJAT*yGk+T&$)J{>`;=QPR<Wo5d8G>v!<v6XT*q=P6Y$7_d*t(l@eUoZDmw{#ktr4*?6ztBh6uTIpz)Kn^@F@^8?f46>-JuNv8To1gNn?#>P(wftcBSeD3zORCZH6$0*9FXUhlc7|J}Et)~K(5+ev1%5mFML<&iAHavxN>lqn}5B5POA2|1TFl^n|%RV@kKREc6ncxN8+Tiw0Wb&ra-6x_lzjGb+=wx>8rRvt^7O6k=|ZaqI%9zB>`4Ctq$eVA<6DlGKt48bxv0o{nJvg(xcp4WN}6)+G#HZ9<b|GDsHOS5E`FflM~^?5r~C%mk<&<(vL2xgxjK45~u@^eYNX$W30Kz${*MR0Ab{^2gIc+`2l!|(RTREIP%>O5l}Lg^tZz(~Xv&CSRxUJd#`OALxu&?!@_!O#<S2y8`<+=ivC`9Nx+(j!7aQgteIqEmEzpp!kClzcIHHgG1%*j{UmdED?hTsg`kszVKMD7Gb9`kTl7;zG8n^v-%4jKlFs1HO(WJvjiK)Z@|H3s(g!AUjj}V64AWGsXy`2+r<Mp?g9`4yO9iEI$`1%OLw_jW`MxuzXjbuo(bOL2=gq@j3=k)#*ZW(D7{lbIA>2E8b^$w1-%u%xALv*pw@@;@%|9EQ7j_AYJWHVW2bVJcI{ohr85|RDs>pM~&l-#cJiDW0Wnx3`@SMd-+TH`xREgp?dZdq}$D1`Pd@sCCg&1Uo&l<xu5i}J9+=J!{Y*BDfhsaGwiF4{2=5;ep@hK7W4^P(klEq@^S(12~q+gURgkFqbNP<B#kG|(&hAX>53J8pR5v(3)RT|4lQToCP)gGcK>1x&gOAThnHc58jswQKEFNw)f#_vXW%8D52(OTMx_@yGhDflWl)C;7|wiH2qA2fmrX06L?@+^aA{O!<yv<Zu>Zm$k3T7W<K>h4zd&L#MuS0mAvgX`>4K;X9dnbN_CoxT+B#Qju>9yBYWm!EiWAs_2Sh!f>W2XISBDyV&_;Dv)LN=#01C(1(id(wMno|}k=D`k(A72{pcMJbLJz=pNnxgz8i=f4{wGi4Paxi3_2h>~x=x05>=}-TWT2cwaa0cPLCT%i_*>|cvz)znsa3#0>1*h%bGpA89NV%l@wK%-pN~7kHsZlE$wxWf>0x9C(<gd$2$9w=66~2rq5M9?UsC%qDb6#j`4vzrAfw&M91IJ0d->r6S+BcY(NiA>Jb1FgIjXR34{Xi%OCw6GavfCm(iF&F<wfQjd3%#oGLYPOYAmm(<_oK5o8)!{m41fItGJ=gYF5v9=w))z^Zf{A<Xbuy1}E=HlTi@{@=RR+(uqM0m@bEE9LoVRyuy$Dy;5{ddP(_R$<3=m4eFIl3K<|4AA&EY4mGJVwSEWZ6#mupE>$a2hAmo3dQ6v3Gl2W}^8Q2xAvSU~kOJRdZESM;G%m;FJW#xiS6#%q))7sC692wkx~OQX)FDs^`c7YqCX0w5Alrc2X84I>K?X~-bUdP_MK4;IOsjao)T_GFuv3=uG=<N9J?>wAGFyQ+F;ibLW60>Qocj7+KJUla*Np(#bI^vK!Sp@A{{p0G!J;oB8cnCLL002Em)SLuPBrUOK%wzke<M#}dod<TuKi}E^L0<i*JStgQKnSbx+c!gZwMO{xRiklB%sfd0PIhIf--Qtr?=w-nb%!Gr`HH+{c(5tM`<8dLaoIB+4Dwsrd%dGwjwXp>JFX5kSBa2eKH?!<^~wP95uF=p8$f)T+pJyr=bqxwT<*(9m@!1kkonR<B`3b;NALdWz*4jmP0!MrvXP$gf^J}o&o9j>}nM>D<9VXo0kS*aKtz+Qx|Gc?Q-Znb*bhH1ogVtEz`d|xpz*p&>v7}dKhigT9Derh@tF795A`p_5OH-2CHIS6;vMU)5V!*>}vR?QM~T<9oz#^-uDvuz~2v(!UbbXG+0O)k^B`Ih)kzJtm#hZL#NumT#@YxA*jSmJsbeKuU4jvk{e%!DHZ8S+j6`Mg3K&<gPu!Z|3C%qX^^arL3I;Q1SeA*WBwfCsys4Q$vplgU^-}+E(N;81%k5YZXR;5540uv6w(NKBbb|^VoQDra0dl1dEg3XARC|_;L0VlT3`|Bi0gds54fJ1r&iTzK(DD3ID5HEF!z%%a=#PS3KQRgZ9)za8Vkp{(}DaD1U5g1!@$_yd+*nAF2NDdu`siX4;TNI;bk$gibT@(V|M_;a9z)RcT@^Wq-3%L6>|e`vR*n>_4<(vD{`xBd6X9azCNqwwqhR2wtwGO3Y02eeqfaY6b{X>!U4Th@1NQW7wP1dU6J)(P;`DsN}R(VC0Rr!x?*S)pkwOxeaS4<7jXr_NjTRk;h3yX7STn~6NsWCLq*&wJk37wqVOT};~t70+asPRvN%7ZN46SQl=N?MG#GV_7<r32YlfZQw4Y9aN;cK^m>$i6ALI|RMP-$C$5?@n?!GO@s)GHC-xHCrueYY83kMJfZAL=BG&km=0jdWonyKrc$VqEgW#36EaPjSa(&l<R0-6V<gVC!Tb)qrR<E^Zs(TUIAsw|g}Th$%kLBqk-c?J?Gu0%OBjdEa9acQ@)h!xZzO=FB3MM!sYYcZNA4@Jn_4%2@5Wp64*sfunClx2T7CXm)f+)meK(K>${@<x;Z0uo39{*0=kxl4`a1CISB{=oZCo>yZ5vh8p7H(`+P6u=256dl12a$)~@zP@6S9Rrg7N}aL;tPnU8Nqofgm(Ao_kMUBg{HRX}29;zBw8H0s4d}X3b2pDr(Q-Sy8vSq|7xx6E*7pHE<e$A9M3-2R@MH3~+r?7Vw5~ISq$5MM2*R3b)Rf8A0<M+~{v-Skx^AW0=nibCc^8J$uAcux2*eT)eGjj;nactG{1mZZ(c9mpVoyMEol-{ingFdSDRT+2YRTc}yu^W|WX}E^i4PnSiht0l3NuG4=P<N%-S^zFy?Yv#MZzmLVh}Q@#z{{%^UJIyQL_*Z@U1e43D;z>hr+@yTAPM9CLEhHB(u{}Ot{2FFtF2y_02Lgm&gQii!>RyXDH4~@!-Z`r!~8O@(1N-&ZDZbc$-rLdLM78Ub!4GuO~TwJ(hQUsl7S^a=O{q5M)w({Si>6Se^7|EdC0K)`P8<H-0cVb>_&{X)dRJ(v&LGQcGO)!8p8Iz@gO=1vZZeTUSJ`#o7YJM4)KXMTI3C2H$6Q-_!R^fcWWG6V-{b#E&^e8>GAW60wkJ2Rr|i8f$;Gy4u(rFEPY-#j1|WhPU?E+DoKhoQ3zNHbDY0H+3Ue*bdn!Lx7a0xRQP6|CwokXapLFZ9TnF(3Db(Mxm_Y+Be{7PnM=x3$8Dx_soiM#wsqztOE4gP=mE6^30PaSv$n_&A*Np$2PEnA#vmm<v0K7Rs(+=nnfk5bS5?jLz&uz;Chx&7Yri11y}i9Aib`jnpPM8@p>>l8%_mkwK@i3d~q{m!D;vJRO$^qL5bjN@m@~w!~(#cpjR@er&ev$6^|gdj)C$g1|LaP0_+NS*XrjC?LH2CG{azwtuu!m68{*QC5Mx1vV}Cb3E6F&x*d;E4ud*)tqdDCbnfYzA4pTpGlTeLyt{v8q-CR;Z4u5A-zR+K9!}u0qaM>^6#+XOc>_nc=$H{jMXD8t(l1DW?9|ALSQ=Xinv1_usgF~L{1N&3<Y^EEq9!J@yAi0!=JB5>Bh(8R{d@(|LeDduLXF7U-&}PRk~Gjcuw$1@mGiNt*l6w)V*G{%j+}_azlJmD%4C6o42_z!UQAI>CVqk9IV=CudDIn1WC>|$qj-H3hRfO4F{QZChC=`t8#-kv=%1eQi}N76R_WFzn*f{okI%`bW<h1&g2l0$$^QdF?NAk+N$C6a*ac?-IT`{wkgzm?XqjjNF%z&=Abg4XCgE5qwaOh%3W@n4q<zlF`kP-9NU_E|Pf1)e!oBvnlT!|u3fc*TU(fzD?D~X8Sgv=8IH^n_u3WfC-&S+L->{>EJbu~By`Ltucw*$Lj1bi59HeH>pJUzJ=zEm_d>yIE*zHkGhUh4WtkOn-9<c`#5a<aOELSk+iR`b2aS^8W4@5xEHe$Cmh9DGOKdBvgzJ5)>mol57xj<aR)TFT$=Gff`PD7LY);S^}@&5~Z*<UDV2C#K0O)BGy^?107h#-Y?;42*BmwH2&S2%rJpxU19jmQ?E$)Z$3#X72|a5v6lYDJ)>*c9_Ke^GE>gcH>_6nToAfr-MLU^dJoZuYA^e(-%Uu2+1u)8EV4MJ@q?+E3a>AC*aO!IFl_%0R;-PC;X#VFe!eD~4kkFfP%ggeaRZ`*XoUi3rCZ8SnM_$d#M{N`y(m;F<okipXgTkOB{(^ic76s6;!CCg%fTh|ED4=6eQWG@c+wfskwJ6$P()Ntf<CJ0B=aW9fB;p>swlg`(Xm3r+-EIHoc5K+DB7re9`;S;FoHK8J@}`-Jk|D<tvFDPVHmhaK!<nRS5Nu**hU+F07cnZ{fQ#w*c$&BUtx)quxVyy^x_@GYtWu79+4une}4q2bAlK{w?gt0^jsaAdB!OND;+HPyZ{e}{)sBAzr0oGacM6Lmu|4DSNGC*hwPc#)Ux_$^8|6MM9eWpddO`lkBa(TLvh!geZ8iybo9so{bjB=1Y{t`%YVOjgplg8|pRmLnI6B^#`9sCtsMx+gNdF7obL=e|&tR?+ON+DwGi16K8@`swk(jR=-tOa>XA$fvASZt|ZF*r*o_7ei^oUUx#v*KQHS)WX=_&)V-C?2pv{7ji&rcpF(>WM^qGkoU6xp17{tcX$UtYS!iULmMaIi{2CywvAxghTyS#!P^%(5P7FojY#Z%&b4@1tirLAVOlgPK)p`ZDhZbwM_TqoMUZVgq=k(Q$263J;%yj#MTbBB<1Tk<Wgxn&NNRf%u`IkUJ6X$?Ja0DGo70e6*y-g3oIWfMnBmbLG1cMN=rH2{{RxlzC;!ZwFEU&w`bz5^)@}I+WAcO=EVog?Kzcr6qQk;F)^|?t$p`@+&SzntL5D_n8f`=}AaZt0&kMreOwH>vCmBVB!=JP%M*%v^1V1`_hIDSgm*-1FF6g0jt&S9Tl>iZX6D1oHteLl};vF|o8bnukO2E;G1wzQvG)C}tu{<s7^cSy_FS*SG5I{Uwm-a`L@YxqZ5Y%A-US2vBOx6_|1=G<0BDdYj-RyvxUosSKM44FJyK1RfCn%(V(r2c?=qck47dFl>)wDB9%_M=L;R$mtYxIhM0Jo<cx<2}d1{wZ7nNyD=wWpI)lPH`JzRMnhtfLu=-WtOQK9}0jCFQl^97&}|AT5SySX%O+KM_^|iQ8%kwgRE(Gg`0j4>A}ou?N!2YQTuVVV0dIWvtB<s11m(R7H)=y(*Dw*;I-!*Froh536u3*92zJdA5%iDb_mMR37IoopPur9Eug9RPeUazB00v8b?|H8?h`SS%?3Pr71VVcr_v^h%bZ$h&jLQiDUX=I}jy>5tZU66Fe@dv*Be={4u8c8THmAX*O1$@w7Z6ncZZjK(&KKj->njptQ7stDue8Fph{d%tG3P;2P23o-q@3l`JE+M@)hyg&{{&Od%qICf}vtJmYIW4F@fBq33)yI-c1$VZ$HUKrz|W>Mh`${>5+#Pj-t@|Fl=r#N-7CmMWoe*m~y0N?JAcvNA=^*cA#2->LQpBF3st+m#an78D-C7&63%{!RBYb8a!W<_Q(ZyQ?mjAhTobv`MYz)lh7h!^J@KYiMS^Mc%@G7x<$QhuW-?n*D*C2PL6|WaB+_&@+&nhOk=UCj9TMcQwNou3n<G{@gK55HZQe48x8urP}CmLs*}TAx?2mnTv!iu%reaJ*!i&!T<sN(Q;?Kr~{g~!B3zwm=#+_@Y<F9p?fVLLkC{9zMX-0Wl>mkYGvd~RRt;Z6shi6q$ZH5W5cv>>pz^S4V6{HlWn7g))ML87eTkSSEu5L*MDLea3dZ*@m$crmC^M7n!u7&5LK_KKx|+3_|THqW74gVO5Ff0w%;!h>kn;x)eq1L%J$YFKKvQQhH8p>O*sYlY=;8(vh5}u#2Or4Bpj!7##c%T=2n7$CWkmrW(nT7972}<dD4~}!=S~IH<2EOr<Fuss+U%a74A=yORRzl7F34^Ax)#Y4^GHdSrhI@5bAP-RW<yqTB*U1yMFbzc=;Jz`~`)dE1Mfgk{sZ$z;t3#(0TfC(@n8B5X4GL5>??1ae)$9JT!rkQZfKW1aE_hf3*Fvs?Xp{tDqOrgj2M*orZ1(@glo)?hbGlB2y;RFJd%pY8Epp!Q-Uk=0c_3VmZZFCUc?22qPhddUS(YgeLeZFka={qP};*rG6F>f@pQ%2nJvDHT?;Bpt+@p%}VJbYN)XG45h~v>|>7wa@oMx>AOi~jRt_Kse5R8GZLnuIu@s^okFb?d;GMk<i|PA|1CVAeeIzyC^5}834a<$K?;Y?q#wXYaDZv!WlrYBqafofyTT|7o)JdWtDuiMsl*v@JQ)FTl|u>ZwzuKv(j_f$RwfGh!9y-RXMrlBv1g>PF(y(V*fw*pI4iI6BzRnwrb^}Mm2sF<>k~=8T%Q-HQ^Tm<i4-xABK8=DrM~`Gd!g|DWd0LOIG|=(g^*A>O>39%o1=;grvxL|E4WW!5ktXF1#?b__oDxKjWL`kPvXjj9Sz#F<i1T9Sv?O$v?Q`hNOv|NOj;IdlZW>jai4Pw7es=^&JY-*m4*{YL8J&0_M96B0XLK1)E{4G8P9V`9rhd2J7Ew?|Ko^89U5gL1~>7r-DbWSo2+bYdgw&-p9#{HOpCW$P<zw!?q1%NnKY@~?P3!-<-J_PyJn|@84xEHtqoHmqSDcm1YZrTJL44G5fA0fbnwX9J~{k@M6lsKb<?J68p6N-8UTXei5j1TEBIdtFztRLF4G+749N_3j-evK7t#c^0$+~}-R4_I{v7j<itShlq>&DTdPOAeM1r^f$MB=Ou5xyQZSy@KA7N2zTLq$(i=5!ogWk@1961f?AmC?@Z4bI{N>~By8U%2~x_&@$=C%nG>+?y0Vt)}4xCsbq=V|NHAK+h<$vg-90gII*!@zWw@`ot_nSvHZM-RW08VJ3qC2~%*24HUjPub}U3+CBTm0f57=5C}eA6jiki4Z!WBRLFg;+qdLqHD;ohrxcW0Rbo*qw_%b*dH_WGoG4XSbe2l@=i2-?3!=(_!>f8V^1;LQ?iD{exIyXB9|h5?yzPR(;QNR#IJZ*%ts9XO<c<Ke?ZpymXlKrPmY}PTA-JZLU%w<Gi{{#9iUyNvYumNPb$Gxj+Ad!1le_FM+4ER)ZX^oL@W7r2&rI=!c^dj_jqk<;cue(WBdKs@LkSadL%YBd+r+4jYlGVL*qwv`R16O<~p3H>6Z8ls+gTyp<*+5C3lq-eA&={AHiVaofULoYgldFC~XlmE*jQ<m_q4?OneU8^r1RfOGsSgroB*DG~Pt-#}hTm3%o5J4n87n;{NSgJV@X_LIclUu*}f7KCn`+M<AH;Js`(3h_M|WuuaCK4o;_SGHj(2<Wg9huyd|r<GO$wW`c?;-(XB62&at_S7Bz3NK!C*Z{I~+pG6%h=LKt@>oY(kME`|4)n<~`bOdAcikL0V;JE|MLcRVZTNuDzpX&@Vg;0~}g_8O4RzjK;khg*u3;H>YHILupl&f;;j%jf)D5HE3$8J*yq>z(uW7^ch?Sy$N(uk`vp8iZ}bHdZb>=K~kVumTKQ|=Vf`PvVU*`k!*Y^O!5@TL=hD`2|<XfhTE@}Nwd-c#?I`xk%^Ao<X*kY566uy#AR*(GN}WhQkHD59N{_9Ca)iI?5-_YqxK?HPZwI{G3HpQI>oT7aCXQa`kNr+OV};rDU|><C0;+#w*jPb(h;=W0Ux9XMVeDbz`R1a(~xyVeLVOGJ<RbN~&E{MyCfy6puPTG8D~U~sdi7iduzbPQU-4mS;}d1*{QqjjYoAUDpb1TV_=4a{O}xHFc1-w1PKE&thaA6&+;f&p)>a>QhukA%fLsF=V;7$!Xrnm>kf=;%@|p0vy5E2)7HFe{2nuL1z3og5>Yj2&umRybh=jCj5Oa3ISmKS_p`7Md=pH#ylKP=$<G##uHS4zTqX8!atDQ)}9AH<4IJkdKRK&Y*w#J{wP9wDFu{%ILN^0`-Y&WJvO~#qdY=2m#Ci@lzHHO+X1)e0-B<-Lx6Y3z3ILm44|zQj*4d|Lbx93|?YlDy-^N2(V!p3WU8cp~g7#7{FDV9|kig@P;u+3EE`G8gR$swyR0n&pt_|*nB4&_)@=?)iw+*5p_b;UZdND>YZng7&HeOol_ghjDlUm)jHuw71nTicX@a|q;+m0hr1aa$Yz9?vneZ1vk$)ss4jy7P5-{BYmE4&q1jRoE^%aRo&g&V`X6R8378VaBAhcUAWPJY?_-Z6@hXbzAGBkbgF~OIJpP@#q}4@VM<+7#=YchR%&U6+ZjsLok`@<AHBmO8{|z+&79vZyoxy?2OZeY9NlKsJi~;nSm@Eya>!~^3=cy1eFB%AG|79BBu@8d%lV%@zbPYOUR}&v~qj(YHd(})COo%9%*)OKg+Wj^HyEPUkOD=MTt@zt96G3Da5uIvFP0m@?*jNE~_l|g?p;{h&n`Px`;g*z>_uuubQ&te<2?Cfs;QCA!NGTeGTh&Zcgb_SLvaADOWk}OCQ^0V7dGQo5d8m<<*%;eWAuLe$-oAacGb`MhS5Z_fqeDhgh}a#@K2Yp%`Zs>Lw(c+zB<@*gu#@p@%7#b#BeM$_w?6WiSG}^IeU1%Z_Bg6RPdSnQGz5JZvne7_)$cYc&Dc{_#Nuk?+04q+GstW<kFx}nLaC=ec%BDhatLS9hdVCx&V^Xb>N@(nnW$?s@=@j7vbU>*N~%@FsYzmhaKXpDd+l=B<+1@EQJsrz2JNl%8f!%0N8H1|B_UeQBu~YGYj3wGhW7|aSoqVT#2Rl1f!-cnOS0NTuPgtCQ7^&Hmzx;Lli>Hek5(VOM*x?Nfhi$!<m`^@^S@u;+{$nR^QB5kgbu}YTv`Yx@tresVSQ~c;Q?%<*=`TIW7DGs{gEF4X7bA+BncD4Si!rb1Pq*G1;keY`$As7zPrwTY{Ks`Glzl+_ZsE?8Tk@@7t8eBP*2sfv>_frj_rbzbL@t-{+r<{nywXuIhUDTta^I|Da7Y6NklETrywq?R|crijAe0a<xbq$4m^B;ke`ADZga|$>?3Z9Uvh(wJm51eYMNk~9=qkQO3)&zWrDPVkL|ErVtI^fNfmhgJl7Q$<kEYI6lc}ezsUa9Yh(Lm#AS3#TeQLga0UQ7*UP*@2CAW(Kyc-T-2C?@Vnvy+eF<L(PJ};7u6Jj`cg9Yea0(cFh&T-k_P?22wFz0XwNHhcwO=GS0<U`Q8VLHhHX-)BU98qQB_BC|p{>f_n2pu+>f|MEY!!sO!Q<O%Fo4~u%r_StuUQ~b_#Wr4Dd*Octj7$^bcj_>bnry_TiQZ{9Yqwuj~G{u)IJFW<A}akQ#tlr25VWfRY(@1?powQ40Z(?RIe@?V_i(AGXvy)HwUJWlz`Z&s~;WHt3p-k%A}P8lt5}Zv;_`v=P7W+po321UJxebzVNxwtgT(LQFba^P_l~uq_HCxY^heKxE2cImv7qLb)A`6oREn!dyyt$+$rLB>zpYgC3`U4NJ2jp9kO(5aXm0(T^9>Yx5Q7n(d0lXdzIjFPfBvLW~pomQ#eaf47@%wuv;-}{3OipC+MxO?TDG+rS%RW#2gR@s2aVksYLouW|HmUIgxYG!N?~3L2M<mQN<fz91;3z^KweGl81J&MF5W>C*w+DsROT+$8{q30J3ENXbEjTf77Vm%k?{#M+SF7-Q)yh4K)Hr66#Z#IHseWkW&|K+syxNu>sQ`b3g6@NsvqNG--!37xN&Zamnqu4CieEPNTZoJW^wK>{!^xx!a4w1|L{BQ4e#hP3%0k+LQh0XCpg*{`)7axFZ^?%Z|shtpi3Pi@isj1^CFWOchsk%XH{@i|m~?DCz)@ptT!>HpUsGx2^(AI~pv<hiSk#?D0gVPLF5c=+|g#V@DJ6HXj2HXDKE-CdhB{j9Gg#HM4wH?aib?J&(UR`9~#xQ^**?t895kBv+w803?)Ih(V8wawHNqEEcN~$^`KrMBX%fLDeSK6Fj0)cI^t1o`IpR5)Gqhn>vj@nHU8LZUo^bC`Rlbu{DLxNWioEgw^bb!(`RNIa!I5<{ouJA+i88ZC8ah+FS2Hc@uQ!t5LUTni0cdffm9|HwD1j^i!^%M{!CDxKrEhxXbQE!UK|o88sbC7cEamz3g5t-{j7B0c0i`MSTGparwl9s$N$F2`?M3VAqlJo1P|(3omy8W4?ULNRZ3OeY|Fg;fW;JIINjosXaTdTU{`6NGp^LX!}O0$ZvSh=@;h3b)J`R$5wIy0*jd!VpR!-tQSD@I?^>Y3PUU_*&+FpDdRK?fu6kRmWJX@06Nb-A4yHF5YJqdA2Dq|qz^2s&}WYa_hFPX0>j+!r?2rMb`(?()((X)_8Q(;2i#VXEhookb6!)+m@vVP7J3K5LN-)Xl5UrC0OiCm0dETmnVFlYAoP9GdA+axh}~>t3iaYlRR0<t2(D9v2f`|ttx_1G;pljy>mVsM07QOwPwUM}WLniWO){9b4T)-}@S~XU%V*QXGL(RdNcAzw+1!Ak`hwEnm^8%zbe4eJkAR_)MIo!bR3GUpufZ=wIjW+Yv%_`}1bl;L+=gEa*pIw9Fi~VzGKs}7p)3boFbw&KX5SOtOd)<f$w?&IKfWCA-1wrt?leZ9@nHiuRHK=9zq*GlN!5wsNpIST4Y%pm-+i80MTuG=AfSn<Wp$GVsigCdSQt;u5{e=)#f{a5%Bfid5?kAO5Wbi(;eRofhEE%dwQ);2s?69qRihOn<WO?IPBb@xkG$9GhyR)57VP8A%X*pcSr+XD-Pln*#tkOr7)N)147W@``7#r<wfKFGzG>_p!)4xn?;5;8SbmVEU*xc+6kQPNGQ}^Li4k?Tu3@1J@I}B6fYyu5<9m&Rw4ri99C9Zy9IrY;0B9o)8SUgHgdwRzt>*-3BrXHRgPh?829!cUpAvGWL%UVR$hpH;p&z^Qxb|{MOVc79sFu2BeLK=9FRaXwhqNl~(rDC8F=sCwWkqYEN<T2&E$`PR1@&J+as@N6h?PpQFOAB?$FmBEg0miYnV`$s>-lO%(yX)swQzCKRTyryj`en?b{M!TfTmD9pplv`3~`!o&TT3gp|d4Kays-r73lcd88P5l>i0%r^%J+QQ^5{ZMd)pZ-ClpWr6Q4SjZzfk4?-xAU^JTGc;{)RUsjtR=@218K@P5xpgVQ91IR=q5aEh4DCj^&LoIZqPy~bk@kF{n5a#n23@HG14fw7G@M&LbDZ-t&U`hga0}lCUR?9LNu84_o{1b64m>f5ZQ+%>BL-!}cbjI9Mb`j%82oM#EW=2iIs2Vr)^hD*t0H$a0arKqjAC1He&8bIQU#-aCo#SQq+L*`|yY?`(m=TKC6<c~bvT_g>Ao3*-#m5FH_LoUa0BFu8!6Jx)FflVkDSE~Q>fs^3C#R%Z$f~%srP^PW$750wjPZHC5-6RbPcdX)NYFyCS?5|li#biuwgP5KRimU5?jUT3A>m~j1y4j+;_DlBpES^`Wc=<^Y4}EFrXG;zqr%MIBk#@Eoy~`0+khl8(88SqB3OUc*NN?H`tqVVDL$^TrpND>RY)>BW`$QZdjNEO_aQu*+leVQi=N~*8jB8!1167nAvqt<k-bOG-0u=`bpuu7yN#OcwPPZ6?r9bKs4xdikHQQOuUzkOFT?D!&@sT`sI(ZTK}AnaO6|)GwF>8%akLYsk3Zu+U+s%(G|)@8>T>EEtyjAYd3okyxd>kf-m(pGs>T%Y?QMDm(ogJ9DWLK0$-ro6wuqcd5*sMSjU>Y-)(k{=4e80R6wCHNUR)_UHujw)-fvzC%>QR}`}deec^wW(d{~hp;Bx~8@lf!9;4>PE+CV@x<I$Gn-)7`5qu$XX_uxN=Fyw?EScoy7A*z89SG1c0+YKs{Hkx*%V@eb=f$`HwY@Dn>zMXk5GH|~4-rL5Ea!#!X>wB6Bj~N21BMD_Q77)>QxtCK3mxen5t{=#$ib3?k@tPrj#;C6Hw6=JZVCzaNV4Dqy)@6ZglfjArxiG5w(+v~ckVrmsnH%l4WMW@;UyWAn`g=(Mc?f7vA+;^mexg~vw8_GtKu2mphqoB2hOzM6XePR70A{ty$Y-}Nx8ZnM@W0h9X<`!09p5hKv=RgLc7+@oB4MNt)WZ(xgA$7x(RH-!`}6lE?G#PyB5kGQC_<@D4z5o}I@+@&>7=F*(%iNM4)9Q5v-nR0StmJx?k~6+g9TbSQKA8IXZ6gvzC1l#tEmoMM`IXZe!$wcc9%9Z*dTC2w=`Z6MXz4+<Vl7Vg7xRs=aCXX_0T8trC&dv>WDm7WIdWz(aX3(xQU5?<w4QG#Du%RQn5f0qxEE-vQTDkoK!kj7ZjFjnWypo5<@_kDV$)03c|P9<;^6`33zIOAXxah#g&8o!0}^?C#s0i1o;<!o~XjMGhDvDm1FwKj=+{y=%(f)ZqMx^!vmR;+>xJ;xeq;rO9Qx%5~Eqr4q(=)#->2K^H@j_IRK6Ynx<b-clZdz7?cD%?^okJS|!RKv(%=@$#t023yVIai|5{RKnb7|f?t8iqDI$d^#T;&CJ@{gln$!Rj0GLoZU&f0;*s=lH3_}IaizYBREo9h!8_Gdlh9`%7D2bAvsp6UNgZ2{z=D)Z+Sf*1Kn*$eDH|aFa#(%d0FUQr=ehbMc)>miDo1yb6w!s^-?r!at?xAa^WMb`WT+e~x%vAY5C)a~=OZ^f+kB(RiH*)!N|O$z(FK_1l`XP(@715-SGf(+E`~xbU;U)OrZ55cLa+u_Umfhy@V~P+<n4A35^_P`i_dO|JipdSr8^%aZT7;IE=y*=x0uurVxRdO`10XW%1Pg1lsV5gv&^!@==Nn_;=#D+%J*5y^JF4e_hXJHk4!27;g5liIXy-&(vLW1^3>}tyRKGy9syp2%+@F;0|0sm-7#|!GVeWArr9pTC6hC8I%8FZri#j|`N=NoIZya|O-GNvEXWFQ+ttsGKh(MXsfxjxN^2c{o-6__1t8vHi;5(y=Q@zr^c7u`R~8?%3scJUH<)(*;Df_DW}CGUv^UH(2f@LPag~6MoDbmCKQ#HUsJ&$XxFYL6Y7I5IC^uAq?q-YLLOZ)H{)^F5u3Cb)YBn{Hb+WSLSjy#>)IBq1^N6{@uSVAR7A+&s)swGPxX@SekFkN9%H{bFL6A^AahL(X0tJwHrCBfSyguPWj&<k6=i_qNHAu6Vu-&y|xp9i_7{d6;Tr<Sip82`y8KM1oQ|(RGgJr;UEV$E_z$#HL)mzmNXp+2y<bEpDTCQEAd!qQ(M4`yXyShc5RWwo3j^>et#01F_Uc*n!Xbe7UEb9%{s6{G0|MO;)-ha$lf;phqHE0tV38)!+K=eCd6y$k-8WJ$6+Eq-$#^wXHRrhoKA^cJW`9a*Xa)b`<?Sl$GUHDhm(z%i!`IcG%<3r8}a3>%lTO}1En>qumcJFd^i2Po!wQMTv&Hdt+L<dA#GDF$@&^`p{#ebsw++tQG)(fUfEJK`Ra*^Oibz{N5c($0DtbWM?b0IeBa3c-Gas_l*h78ck1gixzR+D7UB94sqK;D;5)T$4h1?4DF57vI#26Tr9=`Cu-W?V?k{zsIBLDw9Q-b*<|F#H7Wj!Vpxa~a=M;$lW4Fd6SrGY1ktCFArv;Q}$HoF+0l_dz&XXPku>Q@RNFCNWPZ5c#M@fRm?IwPb_c-p(FV&i)WI^4At^;)H2$-4o9E^udmv$F3)0F@>rF#xWW`d>GliS4NB7Mz5Am@D1dwqC?o8D#(5ztbl5zP1925;rzw>`vEL4qmGizB7=x)6>gWMdgBv8ySKm@-nr4*>-ec*dJxk1N90`u<{TAIxaJ#%#S#~tS$uM<F~rR21ki9UfusuM*$F*_^Zl>wli#uGG5?W{FHVkU>Y4P)1JZ*T0i_BE1+lDDIK84!faxWyySPUc1rgcQgP;&2mDS!ps5vQ=E#wj^Lz?!%Nf(8sBZ8TjL=gFN)rdqBGJ0*ytIuShLfsoKL{aVTWp?pf%Tgk-8b6gV0ICZG@Bh8Uqa`h9=Kakj71129q6fM%fC>mB;Ms`$__&nGr%c3lnBWfFm>+XnCrO54pZfkbIkf*FpJ9GN&t+=q?+lOuF#V-ci1oudz_VwC^kgSw&JJtatz84j2(Ax^9BpsiO^?!!=n{vgP-v#r(%r5cAqkYYAr*k@LcVhG`Ki<ky1_sz(xSp|(w2<U6OWKJdUY_zEIvkrhhj*@Sc5fG!oQYi+h8HwrZb*zEmEp47h09<jd<E@FlyU4e1_gS(7w&s!Xy0t33kH5PWLvRoWY3T9gEP9?72vM7*vH!{+^18>jkaPx=U`A0Uup5eSD7~4Irs}1vPpos<M?%q+_KmVjv@s^!|sy@Ox7i2{qNw-%+N{Ot;6phL<k&pZY8}#%4;XU5;E2dU1zw-PX3O8&X-=6F6D|Wd5HudQOC-ZvnFzUzq%|_i?iMX1V5$^2m2M@!{VX^ta38N}h1x>jQqW05KL!Dcn`=c2^QgS=k+seSoPtT-3@<s^kD^35o3oB;O`@po5w`lEq<#{C$5!m&x3r7Dl}?D3FZl|3q1^MCnP|qa}9Z-fbW2RF#}h`DJhXoiyJ$veg+lGMo6AdRL*lnyYm3b_TLP%74T`Ni7aXn*yCCY*sW~cpHlGe}uo9iW1ogJ34P*q$xukHkbw6cJalNolIhHGqN^};?BPpd?(RIMm#*q$_g$6cz)F!Qa?4xj<`@09}c(=U7!$KrocGp-bo3F1$xr?8`AULLx8&7wxJ|oa{`>?hCVD-O2!fN5AXS$&bp?F;cA*^x9@D=Im(lzozDz%tP6;FXaQ#|h@yFoQqNGSv0kE~Z%tf08x~_0LxR3ldZ91z^rUslCJ6t4d1rC~#I`WMTfQn$d{u{?bMph~6J9ewB9}NtmL<31ZhpaCyUsGL1w^VEh|!i$E=bSL&A?pb29lGWyWd@YxC>e%-Op2fBw3jH<}QxBb^c64)U~&=m4Ir(yixH&N0pj-*+4BO3`(&>nszcF49<l*0y(h&n4pZddTwJ9d=ygFg{or%omGnC$gKm*gtXP>&HUob`A;#-oib$Njq}F8W7kS##cR*iDYj8u6P2LAvPYs|pjHM!y0cu9_pX>}EQ^FWn!B4vj*D@3+7rO~>TDRes4d!U=ZG&4+rRD~KLpPP(4JFZ%%lOImv;Ynf`%~K2Id}6IU^s^Q=~>ut9^!_NI8+3*-ypgm8t+#BMsM66g!oe-?vhTj0cI3z)(xwui^-xGbFCiw`JdvRWDWiofYX=)3Ewx(SA`qW!2#ZKVw&lbt`(>6%sb(c{qsrA;}Gd3wXo+nPrrsP$15JWzQ9wIp1~#;kPjC=XSRUV~lv6F`X1Q%|++|B2qt6De8y}#cv^Coz0mp=3!Ki1f<;H`+!OHa7Bqzo|CUnSX0{G?o@ZLokSL~P3`NH;!jtdb|WS%1KiUa=JKhnh=x_}FiQY>KQ6B(#_4&Bg;5JKW6LAx>UY6(26D05u@(61!50$p(GA&X<oc0Y^%OWv*iOo8%D9C95ooD@&KF>#CoG-Q_3X+?8kHf;3_0vQfFtQ2v;dSo6$rMV(9{}y4D(5SfxCZsm(k(yeoS3aA~q)?<rZ{1i1Ga6O8MwMKw3WUp0>FaJ@|p5I!qCyg?MgO1qNt~A3Iwt94{niwLgcHTgVep>>96=^(u-gZyX9_`+TewM&);l+ptvELuL6lfmtnNBQM+_R$vPFG@r8LirCr``zHgy+8Jnc|1b+iAUf3DFVsfNYz}PY*bHUPpv9516=;I)c5l?_=;~&fAuv*+a~Z_QnSn_WI{=S}BOX=nm><eIo-!ls642!Mt}#_d+3SvIN`X;Qo?z0^QW7YBIpgt11|Da<-(bo97^$`%%2_<Zs@=BTEUPNN)xv9kt7+_@DKbQ|mZJ5I$U8DHA5L!7vHV&?LLI>$)RJo&^G=&FL3Nu7rWJ?7W^mjc1j_duEk^K8hSUM@im&m+YQB~bvQt#K-ov*oFgEP0FeAnw<B@A%eI*zT8)FTfM)4WWg5>7F@sU!>BxOpnduQ9r<$mI@_|7oU$pXIussgJNhV5ePN;?95Jao(pWzjj!4{y?J71MnEkg+3=x!A|F9El8{%67J+8bJF|ibb=4=R+v;@o+1!pn}ei{_s@OLIp(|=vB>WPHax9icKD~svdkU5?Cz9N5!0-OLe(iE^}gRBq$d;2yk&B`BXGe$`U_4Eswo7JX<pAuNyQ(GW(gM>49}7ea9E1lC-K=Jm$1ORb+5rAC(FdK&UQ&Cdj0Lcs$eq+T*E!VHPUp1P~tVq*6gb!DnNvRTqxk{g`tv8c88glfq<92aY*u9N2*}@|YCKYw#t~ZNR@R4#N4QWi!CGi~=Dh6!0B+e?JM^zPSo?Y!~nl7~la4`0mWf$pSDYAOnB6l!U4MTfj0v1MMvX54->l@X=J>I|L)hAmdsA9B^&KG!fC@Crt4G7hv{@+6q&cd?GuSC_4}V2#Q=0xL;~770BtEXo8M7BnKKGA-P)-K#02_5Ws{1hRMW%r6`G-yY52kIMweK02LcFEX3=IXRcD2Jj(A@04uE`c@v7nNh*{mA)<>BDwt^a69|ZjqqIr(Z`3j=*Cos#VF}EhgYijz$J~<NU3(IP{yiN`kN|oo{XNT${b}tOy6(r^T5Hf*KpGc2g5RWs-0SV5$8Z1UeBmM^O6c6}`bF9Jy|a8xy38C<p56O@-u+zb$nP<nEw*#eH90-PkIw%lZ0Y1Xj{Ks0t@V89t{p$waXR-}bFMWQyBmZoxpj2O&o90+x7clIi#Pf0+TVNWk-I%_7u`8*Zugk^J;dPtG0Jb=Fv9q4UzG9vbA}Oe+*ssWVC0Cf8?wv)*gi`4vfag(^4a;LbT4vCxs;{7e(}Mmkz}iwh?b!WfWcq`nz7Jq2L4i`vVD^MsvxmR2Y%RIOiSCPPOnNw>zL0EEF(>-O_T9_>RZzk!QpVUs-}a4Nf$p%6I%gOs%WTq>tu;SMaTtUjzS@hbiD5RJ@%iJ$R<1SAcABeIGCUyLW3+~^cq7RxyH~ne&;;Cmat)r;Da3b8<hR+z35<*@!@yN2>p3O2>YL7M1=q7621tzqs#smpUcP|TZ7Que|!F(y}j68Hizu~U(4p+qjYx>zU1eeql6Ah=*>OHvfX>Iz4gN=UB`wEbeS%j%@4Jp*$I<yud+FTKpn+0&eX6_fpumE*1;s685>J+5U~>#hzF7cB@HPhCLuIGBqj)DERxvp2hkwhJGgO5;Mvi%28{+NqkJ$6$VPP7-~~ZKAzrQ;g)8&T-_y!9t->{$9l_QP`Qyv=_S&Uu&k<`2`!&p?QdwU?OJP+t{TZorLgq#Tv%7H;;UJrkun;JiuoFDUDtL3>++R00>-){!fdr2U5=@MCm!c?YDUXRsK3NLeB%7+UJ9UQCg7Y!EF(&PZz`_OQ2PKW<PHE1$dqLZ|W0+Q;OqY_-cWY)SF1ml<ZVPg7EOUEAnxM`%KG5j=ugOPuq1m*WNEo4r`!u%SG`^SW&9#UPtz2V3QO@PHYGKus(LcHKoF0D2#<DigY_2z=)!XoO%O&XE){J4c2ov8~qA6sFLJ&hF66s3pek#;mBAc5-U?Zi^om-!l?}^vkL^UA+wbJw|=)j<EVp}Q924Z1hAz^etw@wlL+PKy@a)Xg&=7(UrN>Lv`fP^G-Pm!`ozCwBV8q6w^356jj(kb4WYj+MxUIy7oT;|<mJ4;L#-7qd}Xp%Q+8AWDaX}@jq+O^uwWr9+Oh+;K>A}d`TttK4F7|&U45NX&@RZ~5t$Bc+DF)^}G;W0;haZ#Zc{#li#IY%EJ7ZqwzVUZzmaZxpx6R;1-BlFRVmkuNjBpgt{B&sS^89VZjUOH4De%p~I;HU|tNSzkXIc<z_NAGRzH)n@g@gMVu=wF%mnIv`3GF<lzJI_Y6Qr_4gnVlevk!a)H>cwcKoz1FcIh*<R(oIk`KiVdJXKjO+Wr;c&tZls-n>!g?-C9tuq}x1iC<&bmE3Im1U%L+y7TtCCSOroFG-(4-VAjS~>02|i?<2>S*h(M05}XYy`%Fy2F>04%z9wNAhXvvRM8sUr#1U=G%w>{UdV%JH%eYJ=qL>aCX!J4Kj0-=smTI+I#<<7+LcXDo$=&qS&Esk`)K9$Zb|H~@fg%QZ?eGBckEpJ%)$uINkAxJO*kTL4DoZ~`q(itV*us)5pjZnwP>3)*3SDM{qCBA0Z5KKO3iVaB7}8J$s1jWsxinxGTpA5#PD}<4?<D!!sB6*Z!nisxGE>)Gld~jApR@S2h#|S39nfE@Xx00YeLZg;EpOTUI`;fnd`2$AZGCGFGG)YXik#En+MiN>>89AvZZ;pEIX7%3hpNc>K&lI4Kai^<gYj|L;(HGms~V_m$|jZd#gu?}^!MTd!iXUwf`a0)3ep5bD@X9>c%P#0qcf{t`kECh=NFdET@Ngi7*1$w@}F~DD&Ma?W9M8{)VKBH3TM!L87_3+`YuZEnt!_>p2c8popc-y2J_tBu;ah!Squlpx#bBH_1Avl{Bcf<XEF|5?Do>z#@Ch`J-(B$m)-2`Ya<!juB>ufrRMt?li+GJvNg^v^tD`}*gmy}q!06F^Bj&t^#9T<{Wc+5t4o=IQD48X;95g;oG|nUv37jnLNPEfFs7_({fX<E{Cqyl5Nkekb0#!sbU*r2bE&l23i2L?DTjA*OwROtA7U1yN;x<a2FA-Y=aTu%<d;j-=w@gqj=eFAxbqMXLZVsZzc7-I@>O#l7*;W8FchT~g+<^&b%WYn?pDjZG#9N>yEgO?atMW1b$L6MOosnX2WxeZ4T~dsZ9HUn!yF(MfT<FuIZ4`A0Uq3()Pkz5Rut>>%l5^+X<7^(FU!YndZuTo7-i^E0Z0G?5e(y)40LNAcDlYinEqAFQWR!(FtD8r7_~rH#&0h`_+&gTjj_74h3H-`S4fh0YAZLw80CJ8ZsVI1n^c0vF6C4w1GUsgf0#ocQ<^TAF2F9#YhHF<;NiiUqt&P`7<t6Hfy#)zl+<kn!;_dafk0MuQ$hG;b5NQcn~GgGy#d15LSDVwr7>37WG_}-a?ndPG9s>}YVN89ssT$9Am#+4HW{y7z+hPn1M%EsypFbMT`rCa!xES(Qe6!ZT_n~Wh;=&VXm+UQf*jejbST(hJ$uqnOB5=!Niw+}v}CF<;ek_-kzf;O<)bI@p$s=UmF6826I56_QC@R@c<xaOg%L<}4winzJRDAiaXb^GbJ-YaWtmgbsH)9|!k7*s3XTounw(F?M|?G8bk)Jy%<EdwG!>)R3JSuq2`s~~3uj|)K!8mvjSzDisWWC@yNUUDV3B48sZ5|KiUZ89WVu`dQ>nZhDha8-wYhsY0TW?H%5HHkuBvs!gZ`0=-Fw~vQRp->veX0V>wyH4K7Cg$KZI;g@hz9{sXU&S|E=8OW2mnsM3{vRSR|C8G3Z&x9{Y00e{8IJk(eP5ewFQI>28P{>yPez!&>(K1>&L=K|oeDHLS)*D7ua~M8d)|wC$J*qk++wA<XKvl}YGTg1AdPi0#j6O^(Hnl4Fur8tsODr=`*%<;Ws54NCdB_JhZEhh%o&j?i2Dhp(GtohFA`+D9OMP?EfDab7ycVb`vzbC^AKyI}(WDmIKfHnc1w|NNx2KWB!zn=~9*18HXbpb;&n`n;+<u5zdZd1|E*00000gFpZn93&hG#L;Ll7G`mzCm$5z$CAm71Pa52s5FSGD45|G2c$v70U#j2K$8I5*sBlHRb@a_p?9#)SfAJkho$C=O;Y>~q~Y>d8Bc=d>DElNH%7-`I@2c8M8Q9t)<E17z}No0=60O_J`+9nR}d<d8Iag#+eQ=zG&Su9s_BP6@q{~V49+tt(Gg!YMoDP|I8NiY%pMQ~*?yIfZ*=jCTkSkS@Uc+}#C~hJ|B8Gj*b}riB2GLtvt_!{vscn#s*4s>{ec;x;R}!D8;uT!%@(7LD~w}~Pt5!Nc(lh=Tp@PP{2FHi&?45JD1bEmci+hpE1K>V)#}^TBWJNBd4l;i(_!KB4V2K=WQ<0fs6RkO6v*S$oQJ#yu^~j~QYq2lutG7L@H9<swv5hgO-NQR_JV~H$VxcrNEK8NALKzebSgTJARXFHIo?$|G6QsLRNaGG*s2apP>}R-ekd~&WDy;u1OnByESv(bjp;5-lz#%JBig28_qd^CJf1Q{0!i<gSCL8=6QhKZmr?jLxN&-#lR+Secwbx;BSMyG`u#x5oFw2@`k=M80^NrR>P7RCQ=n7l<A;7@>PnCu7V=X+Fi|9XyEV|KfH<{*%l?5rG!x$oC67nFs((`+-g9bbKaH<EHt2n;7^bxO1LT(2U9-wmfAt`+yqO`R#@e!)$4^!scNU~Av5uu+Fx+(NXGu9D@lO^he)QXYfz#PrfxnN83o1a~C@Z3e4P*`*(nyBV`RZQ>_+3cHE>%PLR5_bN2oqYlO*V=Hhj=I`7V@+p;Cg^aXQv~g2Ng`Z(!FpzdlZ3i&nDJg!x-TWEGa+)SwOg)e{p%p-Ctn6x7gX6oe0Grv;$lw`oo_B>Y}1M7m1%D!O9|#8V3|#A$<uQG!Hvxsp~>!o({XOh$UVu`&Q&^bb>Ss032~hEpgTRZ2++XwDr-$YCH*Sj=|^7#;%`1STlOK&-vqwT-o9V+rG%SfQQEd#Ue=LLLr%XYa>o1YiVuntphVCu-GbI83c4ZC*h{v1K@;}(a}p>{}991j1gjK@=Yma=kf>Fq6&X85)p)?HQ&LQMy5Mbc&19zGDUnYakSjBSUrRLe%{i05BcG611s&)?aqL>PciSwXH9eh16Keu5D40XRlhij1`OA*Zggf~F>Fg~Fr(f*5m}R~#~oKltVBwNQ4b4fT})8F_o~yJT$*sE^>>7Cjv5csw3g%Yot(>`cVaw*p683DxQobP6!3<|4MWm=e(ga~=e$l(|CvZR7;1i&nlLIk&*+v|(M52k@-rW(Nx_k78I&qT<^-VhxzI99Otp3L0z}CuuxtwadPC>#V4ZV5xCnjZV)m<P<yVqySdI=~x`(JJPr?J`5Dzf!MYrLb3u5D5AiI_-FkUrHx||UfjHGysW^1}z)vtHdflg3Ha8EkgEs44&fmCaKn*s44yg}bYb}GpV`iqhA;6l#92#~SU1_Ot7Bp8Dle-ha$#e6)Oq0@^qHuqwQZtM}R<p4sBA0f?yX8^#Ll=ceK=#0RryZik|5%?$ln1yLtH6|8uBDo;p@zAV5%h2%|5(*|*5#hT^1S1A7II*6B&Pg+2vUtFXC(usI6h3ZC6|-y5aCh?VLnu#?)Iaj733yS<f=_)6Ugzp+VWz`79En+2F}t4`FW@b@hja_;0OqxvMqHT&G%t9vJ2O~H?oGfB^sKW%6B6{yS~&zY>`0wpd)dOP&sA@%4IrgVj4@47a%TSJczc1=8_n8sVB(gYN--bWHH&ry;9+i#N#NuF%A=)EAFZ;&xA%u_x#jF&xpM?`9Q|Lxz{Dtvna&lnZ>~fvJTF?g^k~UN{|S-S_008@cKE}G^tGL=VkofkU$#Q5TVWKu%46YVK^47Y*Sf*KEI>MP(f3eog@xyy!jN2+7H3!jK}6=n2S+H5N~pN2ORsVS>cVB6<;g9z_T^w8T7Hzme}bz1RXnQ@y;KNJlx=^z4g;Ncw!7mQb^_4h6GAa?EEPo4EvA0{FftJa+jH$+?YT2afyyfye?11}ux|4RZirkVZumNDWvz=dl2-vcyuJ(PKQ_uO-QEH>!+y;HU?q8{LTzkPxsPJhKx!4N=g2wXP;WQ7^fZW#rP4%7(&Elq+Y;J>Vo8Qx;#wR#S@3c>OJwh$w0^^BEz*mo&cG8ENfKcE<MXiDLp3jAG6R8R_NeOJ78o)_W7wQmgKu0nrEOyq1*~Xu05j4V&33_}xttQhv@RvWabsxn(@HUe-50>!cIopV!R-^Ari9*621y`MS1SejBL?Q7z_SQm0Fgvss{7H9wR0B6%imN4mbGztFJh7?0l2vg1FmMv1~P4PeelFNuOSsYfzurUO_bL0=7d&#tq%H=!=zX-`mK@=Og&B-buPPc#U~L+C}0sv6hU$>N5s?_ABwf!C`N(uW_TZ8_6OzZ5=uCVTksr?!Gv5M0mbIx@)3W=)XgPRS?KK~b8+*{?5;2Okn)`by3LxCLA4VjAnI^)vh{wq;@`o!4(U}5yYyo@>4162xXgCd0>N|f9ft9ZuXwzv7Lzsy48r>>KDX!ckYTpt;6@Oo9*Px+N-WwyU#V=Mt0LlJ%4yD}?(>|>(4qZzrE~KKM)>2lbhoY8xBA&}eUu?)jurjC&H|_lFs~@9$gcY62*EWq4x%JX*VFkp%3xf4tNRL}<);A?t4^uo>qSX#im>MOu@F>1-T0pZXZ`LNa~(}Q#bxd|(rdGg5oYkgu@a!({E0ktLf!#vqg*Td3Q2SVLu!w-jquYiikLR4I+Kf2gw?UaKf@O&;#u{sSZ+ByD}-a)mdALMUMNLat4dKTQnD8L=%E;yKenK6<RL|~)x-YFKq`(G&C9?f_gqCwGG=L}VkWfsI^{@XJ#RkR#u;!o>Hbxbb=QQ65PJQK<3a97mHA(yGJROB+!vM9jv?`ZFf*ipfS1cs#0^zGnM{VC-yWUQN*TLoKc8nF@>4O01%a?fS(#+KX(G^<RM?YC=AVDxMWv&viXe6(E<1+M=;sLKRWb}ftV5xdb~0hoPFq+Uh!+uL7RIwlXX*-iC~7$XNRjsD<611Lf@E)T(295)<*5vc(VydrpuP!7to)1m027P5e3@;<GzVHT!nLCx(J`Y(XvLPz&|tl}A}#Ou3Qx849%=?iWVVTKQAos(A&Y6<%p%Ofjw~yWgtb1P^c|<WFTfkws&O%HX)>R-MrLfDa&e5NIJAMBp)fCl=MA$O>J0!GCqLWJY8@n)ogS6y{VkH?xwr8-L7wZJB$%d={1@|iagJc+Rw{(AOk2$=(8jc?J4P%>z3?V#d5MV&f7v9@?pBJva<=aSFVs!>C?^Ydoq|vxsF!E-(R~#(%?XT*SZrVk>m&LS$^}*RDG6gfLT~e#L?iSXQw<eI7GE3fz3OWXz3iw^cIkU_oIYpB+-I1AeQ1JhI^H+gSGk(m<nCb6Bj0AN=rRu^KfuQQPonC>v{CxcxY`esL3cW;K0+iKxzIjQ_1P5r+s$*TKKCPV0271j4ajSES5*d-)AdY2dgl5MiC-g78JAR_^nkw2ss!j~XJXP|jC1X_B-t{G91OW1Ikdha990ej#9o<op&reRs>%UvQQLJ*y6ub{_53V<+!wK_9#1$LJAoV~l^u$F&5^lKh?O?gic@68a?3{Jf={y@fN@NET1Ptqd5a!3OWnST@JtwoyqlNcaoQHKJ3ceEf?f*M20sFSya00Wy~dD+lFL)g&IV#n6#|X8CW+#!iN|VVP5ds({1@M248PYCsxG%#)=My#lxzXG-iUWc77Jk30`>&D)#KaC0i1w6x&+Y*<XQUH(8RLRY!M(hep{1qEv(yfreILu(Q{E1L$T!b;2Jf4vj9=w9ly}J!5Aal^@aiy0?tIuLsd-(jI#9s_#iuUdUBTSK{uqTIb=5nRvg8e8Fwd&p0688tl%GVsO4w-SOIP?Gcp>Gl<3neZ3B8%gDT|Q&opCyS@``d_ky!gp;{bie7)CfxPLxwqV%@%!43#~w|VJWzOpvR@wJ6v4a{rv+pIH}t3$d(es(}c0XJ6mOK3A*YZ+|hm682f%LB$0mWzOJ={_u`R3~A$HLqG+k`LLHI-ec|XI^*&D?&UNDlWmOqFP&n_;EVv8BKg#b`87zQY)qoU!j(cBa)h>+_r5}PDZT_OME3N=hj5e_~!tQ?I}s_AtM)cZ~b1<P{K~GFdU2=|HA_yum|Sy|66jpJU({RZyZ^&K-w%za{PXBi*?hjyyow&j5}83EZQ?`J8rIP{<UXVBZ*+23Q>4YLBq1AM5<_!JzUn}OTG>$v)!rai|x*e%eGcL>4!5<CNEsJ<tOBZ<9FnbGR+`0&;7S9e->aoxA@Ped4hymopdl3v}CoFk$)!}v+G5{MqyCLBLpj^jjKuh-L-(7wSsp~Ub!xV;zU7@aELe}(mPUcl(HH2^LL;seLtFTgy=t7&okUknsBe6`eKG+w*S>tQ+N5W7w~fCDP2}iVaAT81EcGTd0AjLv_70GF+$o9hg#d`vtUOXV|7H=8g`Rc?ocsNP%7>^mgQGRN2R~#xHL+o9UADBp)M4B%=?dm3tX__*iRN<efjyN^lhLuPCQ%V{-`<+vh70`F6`dz>hL2q0Ybulsj<K|uSpzC3x2`Ja!LVkS@l!9!fW<$m5c`A&WVNX&omV-u?sfv@X(rc;kIkt)5>8Akk+VMU@;scLYTf5$#-a{Z^Q3H(7IPfmo!5qBG3CNRgb_kWtM{>b*|gxNriO>zYyrtwNB0!M@$x8o!wQ^9i0#pvPtiFKn93&+(UzQ=A!i#@XgF7?B<=57V?SCwb7&1(8zyg_5JV7Zv3o((#{yp(&^+NS)?z33WlXr!ItRXPeW<inoY3c2o{P&$vpljgT61TOrI@TWyP)W^eGA>c(W@|3q^<A6@1L`T~En{=O@xlWbg^2s;?|AnI8xW_L@%4{OZt->4z-?+(eqAcx(V;enI)3pRgBSJj`9&IGY+une=M%Iuzq4nRVD#(_NzvJ)d$9Z5|fFkkf3E3b)cY-*Z{Tw^#=>*h7Yo$nFfj>PiAA=#SRtC(V6Iwq^Z1zv8F?&>kfSR+0+~12hl+Lls>zOhzSFr9se3+tpL#aKf~z;mHc181w-px<a~andS|cm#1;5G1y*kyTo}XxL^YeFzw~Y5=cchas@D>6KG%n#Qm*>Y&XZd$ran%HULoOID0Ju*G%Nr6;6@>-{s;E$N+wp&2_VFPJ=+W7B}2S8$9V}ZhbuWY_)OSpiUEi3Ptp=tX~!$GUC^yQRpl9e+!#yf~81#o8N1v*XZLJL1IBt3st1D-%>c2Y#u+n$7iiRf8<C~{{lEwuthMw280+Uy-gz+%l`f_77^Y8Nj?iQ{U?6EaH7f7`aXex{D822;RgVP97DVUBMC0sBsBh=Z)N(m;|Z5@W2A%vlDc}JZWaRNL^Vf&E^`N4(JdUuQ6i4iP4rmuZkJFn9a*w|bmu8&e+&VS{*b@C_(^*Bq^>tdCtX@Th%UukT`v*-dO_cRo=#6uiOW_dL*JKfk*@T|XK*@L!3urPrzb;)wj&BqriqxQ)*aKOD`&_}|1B`MbA*>luEUouQ#A5at{jU%$wU23#d#5_U<?i9cK<-ZO`!gXE<iax;Vv`L5t^Ij_^yx~ekMZblv?F^9468;C5{y?80$atMYXahfHKdaj7|q?w(z-EF<gY1&67c=;%~}D(P4yJje}~`OoaFwSK4?S*}QoJp~P@~wfUg8hnOMSytw2waJy`>8}ke8toHWZia0!O53M|%qZTn6tE}miRN2yf*=tRgH^p-juMsICJ#8}-G6vXUAzu^4qrX{ER_`b*jhIf*8tE;yDpYJ2w*ofM1FkUl!~&~ar01fti=5(ts+UNWT^=8-$37~NdymZj5_B@qDI6$5n=^Y>%xG5a&e^?Mu^~uK)A=;kNya>v&F2rj!FgV!3<$joml+HH@*4CPVNk^Gy6vTf-X7mKonPIyybcMt=O64}@{N{Q#o-F-J5kouw)|0c(eR|3%Whf~Pd3x9p8U1M9K3wT)y%2)4L4?nn~1VB3$Q#HhOsuZfjyK7=buh1z-#in_U_t4I2xiN-DkOxfghQ(qI8>E;*~H^(bUlzIBy4i=%5M0`!t&&$^Y>9h38Nc=%JC?Y%zcp1w*e8#rhJ$e+=a8D?_5xoL(;ed8wx(s_~ry{&0cXV-RIyKF0VqAqEA?%&xB(KwHarCSPCh1ss>S{j~q9^_DIr$ueIZ#}!~zU(o_YoPy(a!6-t-SQ9o_B7A2UgZ*t4As4jb1IvJZyj|@3%X)ZmcP3K->C6LNK}9>=-WF%KlKcsnS|>P5N?q&}UIs~*6bdL&ir*W~3b#_ofELd%+6D(rLYB`F+^P2G($N`099v<5l&7=`KE?{=yLy|up-(YXd%(EkuA3gB-Mbdk;nx_f8OmI-ca`=qlR7h?rT)@7P9ac<;=VPx*1p>}En)ZrGDtM+ZDk6BW(WqPJDy`p-R45H>)3I!Y0NU9Xkg#df7lxp+9qy2LhhP1^%i1vVB+#d7T_iPQ!>aSnaK@we@qs}wR0uI*xMM+upV(r;eS6%$9ZMY#L3B3=A5d9@&YSxt1OpVuBdb;c!KW<%)3e?)OZ|!{A6O)G?ZI$WA`j{#I|NE+5ek89mV`FtBC4PJ(f4`*qLx(90I>al_rqLk@|4LtZxa#c@6JZnlx{~H-oEW5oH^Q1V_*K#!eTP?1bF+ToHFVn$K*;vhR}t&G*-e@2fnZ<r@$L`ye~{1xWU-m9lAL(>4Q|Y1nJ_Nu^$u$5lzi<+^DL7Y7N4WJ-@tBgywwwVm+qPxtn&JdVPWuOf)tn7lGf6n0mlRJp&N)|GN=7355y2kgGf{3Fmc>T!Epn{&0K$nz5kND1_-{xl0bB9Z&8wf=iTHb}5r3F&6dIR_RmrILrTbw8Ly_V?dydQR3DLZ*W=rxA{-jR8OrIQ|IX^cLPx8u&_q&R+>lmcU`ChjM(b2<KU$6bpEv@_2E#m3MD*fMy}3-Z!E}Q3H{xJFqZSpj;@oN5*P>GNWjfbRLs`MQm)0$e51t<@nj<FpUc85NI_r#`|7h#7{9Nj!4Zmz=u@POwuVD?!*1hvKC?(>Z4EsAXH(^WYl+1qTa*nq6muz19IWmQOTuCsjzD!i5yah|GIH5LUqr$DTTg}si?e`Cq;xH6cmmLg_Q0wxMMDzceU#S%icP3aJxLw?jZWWwId_O>N$mUuLNYH#IzisNJgT`uMti!1bE9MEerv{s}IA?)@tZ=$DK`t80R`G0~Mnud@o_oH@YiS0v^m=2Z?<PEz7$CWCZ^ZMqV*D?h2Gj)9kkDYUTVWfl%s2a#G0?x`J{67f)3x)0iugbonQeuGUsc=LvNsK>Gd4w@6?GU!my)gWeLoP@g1wGuPF5i>&<D3UILmoK&5F;tvDDUi?^M(Md>*(?3L7RcIjS1c@vcxn!AIE47g<50@eeY3tL26SI5t9C|4^;U4V+swB&3VJVR_;x%ddA0~$hoF;{-7Zv7QGuU%oS*DLO*<G#;eJpY50mf)8d+08`P3iG7O3Vk+F@tSfdNSovj;hr_W)zo^{W|Iz(=w1y00$^k=1Z9aBM^jlf-K<+WfrQHNa){PsEH-30=5X-@o#aY&4ER4w~3+TL*_<$N~apDgdf$GtO#NWL`ne;3SKurou4fHA2i7+v$UEXx|M?g77-z@eV8{cc(;&;O;>}tnCy{%sMKgswX~l^H^iWnb%yx~NYW(iEXAM+ClFK4R^6uh+c1I?CC)PZu)-dlJd&fx8a(inD!R6PUCE9m#Wh@lMl&nJMn<$Rh;JZW8*7ed6cGjQPH=XRk{;Ab6p^UeTd=2=W%rCy@GcpQwNmaq_wf-9rWySJk&WL~(R5|wtTM1L6IdfQ0h8nPA4e;J#6y*!&?=n#CK>P38-MNZBL&`lN~0TEKMli~sy<0xTqyvyk_uOb`-Pw*8EJZauKrF}XOZDC^`jSP@-U$GMBp3ySZt;X+B=EBcpvvBM)*7CyeLP<>tNp<$^Gh^yRJMH%?LH+c|4LZ<!{A(M;;ckgU)0xj|fBG^jI|eOW@XO&GQnh(goAZE>H%kT~g}22}z)EcRPXbJ~=5&Kbmu(3t+S64<L=%lW#6jQSXWz8agc}M(~*K{eOdozuApUt?Kn;;=`MpV}%9D2d>V(x$%Kpig_>N9rvji0iWI1d5{W+2Bsaqg^6)eUK%h!`v~24B}HB`LCvlqx`r->u819{7hJPCHhPkWYSpkcOIvk-`>b6yAyT1FGW{!!wB0L<-i;j-{H)fD(wL8enMaRld$AMiB7R3#s^l&A)(bMYUZ;-#g|Zlfye4fgC;`6g1vg1H<0k)lgKPt-zDVDWk`)?KDnKQH3zECZ|H4rOLHclT+wpYA#|L8XQX|@uxs+Fl8C$J5fPjx@QAGK|(GNhy4t2KMz}re>CJ=~*lu`i$o&o!I*m=kmT?s;ZX(4q617Wd#wU3AWEul3+4`%I$(*Wg9HBqzvv##I(Ac}EUWqB=__O^L9W5lyFW?V0fecZbOBnak$f8`ILT9K&43oVKlahMu2gr#+07^XAAUGsy=WYS)8+rJQfeH@la><<8QOGxjTCaiR5iH+4$u8QFy<=@TtB?zHZP-`C62p>S30!Ee!6?AfTn0jp(!==U(P0sH>f!$-|*0kAZQ)<+;l%&snm@zf%kcs>rc+lQPMaeBQNqcq<Y_%@mBk~w-V`tE=tbG*xjPC@T3<*BdQ?C*bK2d~AwOH8YI~m3baB&(w?`hs@x>`XvAQzdN(T+%}NP`tUDI|B%3mg+Ew9at~ooj!Yz1&y|gLc;&S4`rg24d@I%|*!6v1!*6D!lz!K+u&)gFx)>v{5^NKzkBIqS>pwdvFejy<r2fAA;DDzPdx9f;v2)4Y$VDH|M{2YDBiq=!44*4FCC<-a9MznXU*Lb}Yn2Dr;#-;}fcG*wh3g13`k^EA7*Jxg7w}=Rm2@*>){f-4x(yZVVI-7n>j{IK5IMDN(PJz%2-q%%r<mgq7vyG)dY!H=|aKj~!Dny9(_SZ>?%jkSW^%r{7V!$5GW)+*w8*ZBfL63h7h%XxER3kF8g&MJeSFMFYF$tazS?w2RGXLO@2HVI)NCC&B)7FIi|(90QMl->i>sn-0+n^T!Y)o4lCl_KwZOVH4=&9fYmC6^TK_!41;0LP6^dNZ3+hYP$;S2s>*1BodcLLvK#dB)bdG4Io!^-TFQTxx7*DVQ1Oa8vRdk7i#&_IYRMX6IK`YlvS6@o54e{oBo)L_B!xUJtUi~U_JUyWCNoRSiOQZ3g}Ctr~hjeT+>qr>T01-aD?0UqUyBHLPYX$w9<2SS(IgCUGqW7l=7NH79Bc-b!Fm$4uie7;`22@Yy;@cPBy-scE<k7S8GHM?VofbY=gKGqHsvA3*t`Xz&Uf)3ZZ}*)_DO%k>*|B3;{>c0Vk2n)KxA9eCxj5hz}3kyguti;;?z(fWjLvt4xu!M6$)$UP%dC)EAM7*u9}5@zZ`T_KA*z*N(tLNC-wF>F~+vAJ!uB$>OvC@Lqo{_j+-Nw|SV#&I9rR=NTLC4-9_8F|*~md7&q=_;9`$&_K>*kmyx(MJW&8vI-!rq0&kgVin+FrJ82RgWZcMqf%4M#x(8`P7(1!5Sbcym|8hwHp1ztVh@X64-0@zX?57PhGdbNW>P(D<CWrnh*)R0Wlfh~b+M{Mg(CR9RE%sHLmFc?2MR-+O6}VWrTEhUp4oNjEe43lVAUk&iJV5kGnq4)<}EjCGNCFMyV-3@5yz?i<x**ALmn4gfmq{ow?)N6{+HOSIu+_JQIa}!>ByzYb|!5#r};_R=vUJRdM(Fr=ZW66OK2&&(#aQshwp?@7%wL^VvUdxsE?lu)-nk}L8ghIJej@xXfl0qyz>rJdqE9uVBp|@j>&-?)#~FaInqll%MK7nGE$n%VY49xBagh`!5T$t2awxa@^!s_Bz(+Tt-riSkT0^RFAB=CL85an#LA&5$n0hsVqX#9l+m!*b2i9@9)SO3&$CigLXw3Voy0Jp?kPASlMwA%O0cL8P!m3oI}I!W1r-UZhiM8R)ZK2&=9oc*vmg=SnAbOY9;!DQP|6ZZOzQ)oe$(TJL=qsw!qSjnEMncAYr*raX7&=Fqyy@0XC-(eoz*>_VmQ0Br6B39l2QxZldVG4f}611LNSeZ)RzDbSg4*L3G;LcM=O%~GL)F#7y&T|;k9)=!W9{cA<geVb4;RuGVW6fS}R`@Lab;l61IdiIUY69szxm%^p55^xf7jg!cI+M<24nxLz0Y~9y_Zhg9x);sv$rqdhZ7n_;}y;9q)F;+;jv+q|l3sO^XuJJsW1k_%hW&0Oz5*N+ugEj8!!`z+IlX7iSgLb|W{M_yYp+*v*cKJ&$mU$uaOKHFl;8k8FRAo-kt>lZx&Zby6K?GYVi(ZGyaodJ?+LZ)8P_Aw#t=L)XF<fJQoum{#x->1sL-ZVdQLtAoR!Mabof(P~GW$g`MhM$O%Z@)u9sFD5oyGvzjDMC%K~8JOIfQ!8=Q<3o*)4!&V;*(|L1Ei1yZJ+CrUOt%GwAT}|B?#$h2N-x1_L2FJyT0#N;rr`4Ab}B@dwBS>f>^TlPgF#vfN9-81l$^m#j0PwV6UL;j*E#D;cT|1yVhNT8GqyV(2o(F4SH^)>BLJ-<$L>tI@|}7q5LNpeal&+Y&Bmep?uTpza?^V4D{pPd<<eC0e|2AwOKODBbv!agPtfSvy`Pkpe`Y$D!gv-bHWgqOnV9LaL94;EAy>fHNKEk!O)ctmv`9OYZBvME3n+0&fnZMtGG8`?pOAu4)iU7(cakmRyi1_LnP`TnqK)Zkc#bq@$9P&Xn4Xg<a$X<yk&VT`cdewb%udph2{jW})q>=qnDA-@z0MkcX%1$SSrwH|@sNxQ0N8_>XgZ$4;Q3@g|9Ny;oQs}0^+O9KT`HN+s{a4GJXlU)M)`(8La+9;AXTRGy{>PUo}mKk=!Y@{E5QfFM>-n`lxC2Gd-?-^aJX13hT(eBujf=$$;%pgmlVmMamvm{M!5yZVfXM&_er~sDk`wB1mR!WkErEeX5}KR;RBzdFA~Gxc=w}Fo(lZFNa?_HRdn*aF3k}9xTn>{T`CTgM)_S%mQ0|91UA1Rdw;<^23F1V6PsqP`_fm4QQYOwifH;U<<#d}&XPHR<3C(YR8@vqT*x;Vxe)hDLEIR~G%&XIoMvaUF|tOqdy>J9Jj?xOCJCR|mtEDCDkL`y_u_-~X6YK7=*Kh6bM|eB{U<=!p8i(kZHcdqknS<3E$BJ1A?8AOqThts%G4dE4U@0jahkL*K--lHu_CbLNM#E|yWQ%TmHhoo^@aVFlkI{0sj=#$u)9o^`!!p5{gvd1ybh9f`pxi9=F1~plnuM`n}FSdq40sK!%j1jn!U3qE78j2&J2y5YK9KX$q~-kiQyjO?6yn}TyP}M!f%<Y(eY1lgi**7$&O5Y{Rc&dMy}?h8EdT6pa{IkT*32nGuc8YAPYfEZSh#EcBD9#&L<XwxgJ;i|Cdk^^=Vld_vWEpJNLeCIo{R|T;@JRwiIzkNR@K3r{{J7+BlP;f&x{KJM$xuq;f`F#w7a%=RM(WSg^rYQn1GPItk>?#@x3=KjILW7onq?ZX+Fvz`5pDASom4sxNNmtnPI%VfKdoSFjx(Wm+Xi24Tz)BO07&*XJk=M45bUexc}^EpyJ~DUhkT36^!h?4A1a`_`?rJqmeWLGa1yaX^fW9{u}V60`%VoKyN&T#TquduE_ials7@2$abA7BL2dS(~Kcs&?`YG|T|8w88a{UD;=|y>ZLjl!3V@gl9?yqo)FmMttm{zin)?(U#YL1=Ndm#?wkRnzdtUm)Jn_#oi}NW9o}sEP2PC(pcVz3&6Eu{4<H=NFEjx&JwKa-&!do@1doF+fDreA|!dRrBHk%=cM)i_=WND2=!@tdSs3JCbqwljXsjVxQ_2yne#eObrLMRtFsvYs>UOv_RBRSsk!U&Hg)R5?m`l<a;(@a(>tjn8M}p8(_B3y3}p)ZK`6w;Zfc5|W?QV%GDTx!S0Bu%r$2D4rqqk#PVjscYM-8f-UC)Q)qvOVvh$ABmx0Cwk3b)WB7QF7u!dSHDV8H&@kT0_;j309JkZWQ-pdF>&pg6Blj_QHj~`tXnD<n-;4V(Vo3_ZqZq5h!f-Qg(FMrlMq-Icy!DzAj={@JeiY_u;{_Hp~OC=z4{=__V7%T>Rz7;>dVf=ZJ!sI48RR!h3q3fNHixLEpbz<b;UL%kM&%U_yasl!VK>nA6ve}C##S42d$M5(F`*15b%C$JVCj)dL1Hv(RPBB<Vm;F_A#O(Wo*ZlE(1ptanKQMSA$QNr<Bk|FZX6XPCva^v0Q?d4oYqSAkx0AfFIXOoz38#~Uvq7PSbvg1MNb^EQ9^7)Xvg<oGI4a@@Pr;51-u2@fg4bDO+1PX~6dScMG4%a44nlB?d6<@o5+BA5@Y`7~@TbK9YB-e>?AD)>t$2)5s;4@j<scy%L7Oo>YeFCGr}**sPhQ8S7Y8Y<wWUkg7<AuUEYPez7Z^XumYKw0n<|j=AwJ*Ll#Eq^Ox|T*GHd}Ag<ZgE70?W5LYxs3ZgeWZ;qY^10ooLhuFFC`VzbH$L<H9Kx)6<-`bTAiu>?6b?%(7ofF}7Kl&!Z~%7H63?&pA7aFbI6g*^u&<EjohaZk94^sI|HN_W?+Jn2^(tSOgK)6sG*IMXbV)=HRk<KU5(=$99}XZmSg{e>`W=UEl!49?eyx9&Bi+orQ7%5X4mfIC56)KLycJ+(C6206cgaOe4Xo}hbKz(b7cCYUJI(gQ90#Y<4#_(Dw&yN7y)xMLhoqB0`tH}##dInmnJtZ7_xak{%<IV~cPY0U~xb$-eq5Hjosz$4362F|pNFO8^IM&oMHajArQBiG~5l#b`vO4s}_BBp1IcEM-{Nh!O!tqB~FfBMYVrj^`QV&K-^79fvuXS;bOkGZPF^#0MC^G}s9<OPz?wsH)hj0h$NH_`q-(b5y4)%T}ek<gZGDe)rbtf=vN<IM7WA$&CQfKi1JUQE9-5xxJ>jVipAeLG=EEOBPGd`)VO)WT#_dvRQ<96~4;03`0;sGR%lZF9tH`{ZmNm1eU2063Xy>s8&Dz_iv_N`q)C7zt(tAL}B{Lj~9?QjzuuFuO^POJJnRTKmbM4X{{Diu#B!jLN3^Z|Eo?cnSui43^BMV7K?~xW*x2&QWAzoaYQKr8Uda3Eoq|U^(f!k-!#aaSuR2<x}tzFX|v;>QmZ1N2yg-er44UO52&_14gu+qnj9h+OnZRx4habVm{(Le}KMxy@W1I-J9n__`M<?udHSH%J3tQ6se>eU!1r_0;`#p@ukr|WT2p;5`=;JdZgARNcETGwB)A_{7(fSs@ZW~o9@*L9z>_JcAjDL`)u533ngxoAPJ9QX$5FBn(gnRak&Vo?VS#eC2}a^AkWpHj{TW7FM?EhdQFmOq!&m>ZL{tlwE6R*7hn+9l@t(*U_ktzLMWGFgjv0&Jn{5t2(%_&lh_Ot{|8-w`@77U3(A(NgHS{KS2gMtCfFfiZoioGh>pGuqL!s7h&k8+*i;Hje&=ow;A(XGacnIHV~F-p(8E%19qzPIF0j08F2xeuQ8CX&jByxp>H^r<fO((S3gUYN<^B9hxsj$5JYdpB3WY#f;2eAwo*zzjA}vWCW*@O;`dj>9D{H`l&Eo2|!_N|>109bEuCwDPV*mSVZOK(t&5=3>V(uJtI9D^?pC7I$_#d}sXzZ%&+?$FXiS%C$>p0@CK(jdxRzI06!XTs(%*BHW*sUTS2nIm2fI)*kDjS6OrKZ_96J8hEhtx>o<BV6D2pEimfaS_n0hj;8b%LdUcnE{E`+73<68yr2?F?|#7rtNgH{2esGC`_05~7wmHcnyUyMMWFb7Rpwv|17b)uPBfwG3nguD`IITr`NNjb6hA9g-q*8sgz8l7<9sc~VJ?kOx}RK&c&|2k4R|wB&2rKu+N<ApJPP=8{6irv=pQvbfV{<B82RDXvin8(m=RbSKxCgMNP2B~0Z=k4FhdkUK8P#Bs93QCugez4FK6QwoyP+82Z^`VPH_;H!9?7I}c*92PYar{Ja}#*zdyVou|G7Nck{4`f4tX1QtoDYH^XI?WBQvgqSigy>A1BXwd75I3*XNxb)^8#CQfUlD`;x<-<th_uK@{$a`3-E=?4@(56lB&=FXao<*E;c&B6^|)8U3J(B9YKB9RiC;{J$xpy7?yScN3lw%aZ6o1Xam&i4N>&5Iv>7=5xf*lc2GNZ$hUa261YXctjpYjiP|4FN9+YNcLS<=h8zK|47^ixlSkQr6KF_!kCJG#b#C84njHwg0Gj}>KycSG4t)KqCoF2J^>4uGyNsDBt9%ER6@V4k=1lnrQfZ|?qOg<r*r?+EQK$zs(?lmytQzL_dtTK&H20d2_fVl_L09QVDSy)sqi^hPZaChA2H?8*^D~I1>-+9){%fEkY!yzLo*yzjeMV{Tq56XNWtS;jn>ZyM}R`fnz?YD8{&Ev9kb}L^w{3Ep~WRN(AqT)F{o={{K?Ur;}(6Z6B!33Si^#$gkA$DfU6u3Q$)Jd&`Ol3G{GRS^=j>8x)Q-%lth_BLo-zVXs@74^bqc0@ys9tt9!}^n8J9|qi2N7zh<2*IwP#x5GPn$ia`j?OGjr11ub)CwkB>?-GK;+60aZD;9HbDT{zSm9!?trzL0eRN`EKq+)5F6g8d3O5Ms;JN9X=tJvEJL&l;y?gr25$%ZT9dAO&fZ?&@rH<!hOyR4RPO|fiM64x7H-PB9Z5!Tx^ZOVn0p2<0Ttj6wg&Ej-J*{D2y6L<nVyu8-KB?lGwni?(BAI>)bG0Y97-6$e+?}RwR|cvk(SI7kskU#`Doh?33lv4gQGLwvsIT*rzdlCajLI>7N@dPuA7oV7$VR{H=rIe*9_db9Eu}L+8FJ*!hOvBTas>OvNZ=HWS+X1k`(MQNUFG2e)Mdt;}ArVTcmfsO{l0g#OLsTp%n)TgwC{`JB!6D^Ue82RT_nG7!>FF3mOnKR%A?S06&w1qp3a`Pr8$+s&NfxpRdA?e|At#{o2-gXf$m{DtO#&J#UVbPSxd=^+yBQWN+0!LC2%)6RsWp4tVH^<Nql_x6vvX3Bo`2fRf6U!~e(C-LrTM1YE770Zq>I^)-NS08dJqJ>28~@+d~_ne{f7ubC(*MJ!5`=ne9Kdz+jq70RR*MUE+MVS&wAU2#T(Y(oF9Rg~+kUWZstwWcSbE&Ov5gI(Wk!|plh^!W(N%ylu$VW!m8H4tOGCJgHN_3M9sdUtBF0(Dvo!%0~sw(oFKy+jc#ATOh3Uh;THHH{|EUt!uvRBZe#Fr{8UOK*-f-er2WwhH^S6_y?R?i({!<f9(H-~nP{#z>{U9cbgW9n)(ocG%ru^V=?*j0$wXH{QQzfB2F>7QzZjgrbD9wSjrnbNq{=Rlk?x(Kc)x|BssY$NDJ#84O9yXx0id_gEqj)9tjR*kJERk{}OA@3-Rs;PAQoRQH`N*g@nbW8%>(&16Zb<g$RL?%^DLQcLg=9b3*f!}R_((75FzMxkS!6qRC)cTx-(q0w0|S-m_22|`I%j!g-f3j>3IC|5yZVo<KAwd*<Or4v)(YJD2ZxB2^e+2PV$VHo7eb%XM{-qD#v0#rRQ#4M&bJF<T=nM6zng-1Fm<%|nQtsaM-_0;ABB6k`s%yI<aNQ=E-(itqQ)La+EIy@e;;)2t>@lu^QFoO`jGoHV|mv{g*WQRPamlp#2c0y41(TklZtZV+fCe;@y-GV~**9FC}5+ic7_&Dopbh8J}L9FZ4H&uUNU}TIz`UUtLucVzs0zM=tC2&5G74Yi9?mq~`j^xRe-S(BKiUb?5%sM6)TzNN5Cq>>1XO{ldaIPk7>_@aBLt!<Tq-UJh&lcEK2cBZXT(K3}p`TO8nCg_`CGHP<ty^?|FOa;EK{B*pEWpn=I^{>y#uC??up7BRL%5)`@Gq~24c3`1X8w(y;9ERHS<+8`8!GszEjn@u2_u#&GkevFqOWLxBl3E$uQ(v5br!UP741YCCA^Rpg_3MUc!uRm-dFUU9z6QVy~9w~`+U4_iqu0!%$tNdAVM#7LFxTst=Ju#<+2>nE*4|P)S=icy$gvpC|K^fsr`7#3Mr7shIzh*)I^qKo5|FcEV(9_R6>rf83=_wWQUcBFHI&Fu@ma9nk5HF?#k!U%ppt^O&|mXl&b}lLh{ZeJ8tFAUuSaZ+AwRW5F#0fgj3xzbPS&Xyf6@a2b%-UDo)8@p&)aZ&3V5w)vY9!B%{9Me){Pp_AnZLM4<~Ddw>>#cMPeDR@(8&S2{$TfsPQgI^pkyVBTO9=m>-h{P*WQ%%?5nFrY|DhdK1{!bD;qpD<!1707>95zBk5fL3?raW+HthH%a-WI-Y`Zl9JFAwA`V+dI2NPdGCJh0>fmVo=W6YX+zpA)4`d!y3HKARD^LIL7BV`r=re+!eS-cNzC-?+8lTw_@^%oGgFUeb|Zy#ufbQ9Utf^+`fhojrp91;C=2^^VH;WG{%x!Ihk{atEoL_rtGt~gmoGUfSNv5?|-PXD)nSbPK}NKvL?2q-%~JF2B+vc3{B(^!-n7+l=a4}2m(|ifn$8WrrA65LBR6?#<v%Ti(#OC;1VT-$~|n(;A&w&Vngnwd{`_kpb`W0%Rpom;lm|Fu|8$ZX&46wW9TgZ5>y;$wRYfhl}L0SYmCSfw^bQ#l)Yfp40*L11oZPV`wzAoqx^|{=0t|psKSt}<)MALUw54%q^?4s)%_m%3o4)U%?uUJacIK+<=EAO$n(slk#Qd#lhGhimyAx!9eOmIkwq#RB2FU^!vSd4mSKr=7N+GgP+L>9#7@I3yuT=C%Fs%fXd@o{TwmrdJGt!KVH|W#)Ah8{4UWs$jcr%dA}QHjk3<$}NQgQ?{8{xlXzn{M<ws*l$ti`(fU#UGC5bBp*Xz8ma>E%v6HRt+60w|WNQ7}<WC@;9`eLVpeoUTx^|(Z+xOe=XNb@Vx(HX!)TE+wJY#iU->@}hup~o9JRR9W-{Q^<0MtfgqVxZ4_YX`AP2IN}jFI*?~ybqfXFMneFKrB(SPUp(ota+}@4i7_R$)%n*y6?CWrO%+=Z>8$)XO2n!+6x%bv4j8E74H*LL((*(cNycU3J1@P2PS7^3fk3+gg?nm{Ck%Bgf$*A60OGP--E0HjHY3F1*cH8tCG>gE^wRt$w*=(f5U7kF@af+w$zTrs}qn$=mHrAeB&;B7qkcR^InmBM6+P&!vVlNY$tek&kb2$!It1$dwBXj=+rQ(vwVUhY$8*z;?aKl7x$-Dw_~@v^v9m|8UOk}`$D127mS{Enz~`dFa0?J?QVy`flA?o2s6v5k-(PEkFC)IPr@r0+l`+wl;h5q^?K@_HHf;wKQ~e86B}W3{_s+n>iBHKIt^Znmh{Y9{1&kkCm<*#{tlyQ$!0K(G@7lL#Jr)=$zL@2NH}$!<RCTt#py0e2Kt0yIZ{HIs61;=%W}XfzqxqCajL@8&Dys2s!zmJE!ig}D5PDAX4BLor4N`<`X88f!erwWFisy;>cN#d%r$=$-~9DPf7-HB&vz#!MC?`w@kiM3=`LJhuat2}DoM4^g$yD%1#8qK^nEFZV<SLkH=P)2C~v5b)zD-6;A5BLlx@f=o8SFf!oD@a*<+H%>QFYY3X^~{LDn>8rfJ=s)Jq?RrXZQ2HnY_IELlt(n=C+COd?|W;EMp$<NSYpwvHFZix@hIR<yRb4WE0SO@!YR3Y|4=XRy;=#EGh2m9g>hk)5mH<}VHjYr)xN37eO_ETI`|a<DXSDcaG6D6<mg3?4GxZWZYtjrfir-@g{V^LGL~5`|FN(5!=e$PMc6c5@-nL)EWCFmE>_MR>H9K(@RNvcN0zi*soS1PpSP=wUoJ@KOKcJZ*|Q-;FjW%^$|22%mkAhZew{SQdZ7&cB`A+i6~iJNDq6tGk2mV@@X5?9vaCsG|s{@(j6cc^@}`<+WD;Q`Frljk<8GCs*=AEIm>k*%Tz0T{4V$;g=BBH%|#cf2`D{WPrj*|H!z&BSalG*K%^wVLlUosP|+R{R&WIG{RcdkTFb7hiu81+-w04@0fNrpL)Anxf8TwITE42S?y@C-t>HbdZwG(aUgB;)+<z^b~a8IGOuyj#+1!%Jc^ZYNhgoTGL)g24o*jZLo}CKZb|L4BHi@S@G_+INQN8_5<dQr6s{n={w515Fzz;hVbMoH;&OKN7#uStT@~9}cy(M5K}b_-jG{?Q4rfJ*S(_~+IhqPjVFvk=*t4un$U2Sg(zjN=7;}PcFxmLCw@&D$^fRRil3rHOS%DI^Fv<egUZA*Go|_~|lTnbM#y7!zz_}73G2Sm-Yq$BWxByhfu}onJvpolBWk3z_Q1;=<$(Q8`q4Fxjb;de6WFzjk%hZt=EH)vHmEmJxAdy)v(vtd*Mzvy)BDg&F3X}T8Qsz~~y5uS4;j%Ns!P==`!$H;y{e@$X43D=oq4`fgs>@=G?;c1jo;A%b4>h{pBRH6#y$)KkO*qyKyEkaV1y?BE2tu@MljxiRM1jhcDA*nxB7Ip?Sdu2xaoiqQw9QJ6yS5l>hg^bTDZ#z=6o-fbRoKz(<@qw3O>;dVQ@-(ysPdw|6RjxdQ}<Y#9o`McX&Rbbpu;L$@;0};F*hU~43xEeVXWHEldSDP0>64i@|&y||NadvNIGR$3}*1*cnf-ogH`co8Te&!1kCrmzqES=<D^NW5#h;eMgR|`8}+px-AIQDeg~|Nza<=4xglqe4-xcbqj*4hy?|r6hg=v7AcF_#QF8H;2iLCXG&Kk?i)Gqp&y-rDN4{-UU6XI2>>+R>FJqEjPRTM-wdxd75XdVtAz`p&I~hop>vWUPNE9t&H$v=FUU;{RlYW-sil!3a<;lDSjg1-w6GB;UaM_as>F#US02&ZSJGN#mt&^V{oY1#Vur5~Js}T@)za!Yt*=)<et|;X2eiOsTE~k=>AQln6Dn7uYRo$?V_qsbrWsKbs6BAV@NaHUsnV3d0Y~97s-MtP$qgW^*U6i-{Gz|Nk6`k=zK**`A=H&xh%-1{IJs_>nwMi>v$U%W}2O>w@IH~**1}NR9a|I1tLDz_DH2IC@CA!QCyO&n{a(Mqw3vpRQwP2H`>B-#ok)VM@JL-RpdBg0YyXP=JvKE4!V!;a0BwPTaRSMQhxB`{lEmsDY>y!n78xrr~U0~$EERf!wP7W=y`lbo>VL0(N^Hs5yYh&Rgj&jbn6y3r>jJAwTAY>6z)v$s}r7rXsH3|R&<NR;J&v7sVfVPEPYao2QwvMa4(Tl}JV&`xSVxO|{A`Dtw|ABEl25HlAQ^2KTpVQ9ShWM|6Ld0}e$ro`&US|U3v_Nj1bhLIJ{JjnaK4>Wt+)*|m>HHfi$p5*x=yc_p;XUvxL2J??=nbA6WrtiE+ULA+XhQ6$3K`T%=yD>O_KJDvDqu_Z9%85tKs0p-r}J2(O6E~J_Q#>o6lp?{P@SZB5U59!8DYbi97cp}an=Z53uK3B^lkN(Q0uHd$(W}xx{SMJMlDhCcb`P+-60`!{OBf4tQjGBYbPrD)`xpz*8x$LErS#4gbmPq1Yx+(d2S1xDaCcAk-$KzpIU=~|D-Q8h@*Rzz+gnMkm%6=jhbB-;yk2MnbZpANpVNrK@1EKq}P0`$Rv4KNM4OVhzNgs&6bOEd3-NRbjItdW_g@BZ&|t+HL`pG+o9LWQhpYK^uTUqmRNWi2bTRsWge0rVMiN^Y`r|so<#0V!p;Y92Rekm3<J*GRa8o%vjBoFQP5eHfE!#&HLEne`<n^pv@oo?7ILkuH@%|0%tx=#y(@8^gxds2%?^FvEeb(Kyuqlcs!$KtkR1KK9rSk9CA)C6b*6F!v0wQTzWeI#90Wq5Pb!6`Uz<m@^#Wk1f=qL2^>_Q{@y1v_!q>-20bi1ybT}i5s$I8Xl(q;F=$)L!M#o--wU^%#dKi|Y#g0V))?gRjKrFq}er$yvvD!KDa>!m(8w*{q1kNmyQbHR#$?8X;_5bA8CaTSJx9SQaAZ-zZgfD146or81@-Dx?hsI+XBE%3Wln>emN9j>x4T^;}xQArSb>_dn=6_K?QAz00yQ1eAcl5_-)1cG}Y@N+To}WPB;sX^c@Oo|K9Bzw;zI~?>1|!85(s#rXk;!444~QktZ~f?X&Cf^fiELz<#JQN0N_JsZQV5Qwca3qzULho7Gm;<}*EI0gHU{@r<%0|cl+ESHM~B|{2X)SFqo_as5cf1M*ZT3Th1H1z(uf0Mz>6q)0(CzZb{q=(<|PLcrOF6pY9ZDj<4$j58pF!2H_N@4KWO#HRJh*k*s>QP?hs8Kuo$FU7s8Tzr=T?dQTZU7Q#u_TI|H}d3p>ifJD&_4_uiRS^gUl96O#-=p&t)qtub>z!C}LcCOWJz6pb_tE5j?YGjNeg{zp|)5_nORN=qwO7c3*>bRiV4`WhaCHp<O*R)!M^8_fuh*w*EEo_3R!-MzvOMW*!aR}hf}7)Fw~Uj(FZVEmPJC6I0+WCdn?G9o+LFuM}bRLr@4<7nw*eOftU4%5_=x#-o1XpAPLlOB1LhMo5lEUsh*k1Rlou;C~ka*<u_NeK*k^(w<k3e5x#+#jk^$m7H}{QCz)`(HLrI4kdgQ+`1H7VSW+X9Y$%7sb*H!;n`fzBLuZOn`^<ba`v~{DQBVp!PgN%u}y<{+CX{V!BL7NWYJD4O$QH4J2)&!{*EWN|dh=z_#+kN|5!}z;;Dxdaxr`3cS;F?5<hYAm7&mZFougrwn1eDAjMl!jAy}v-K#7L{V!>{BS&`LLJ!G!h|>YMOC+_!D6H$#@gRlauO0`x@{&5p;hQ))IUpBg_3qB`KZ`KR7^}`Iz>`UQ<urKMAlQF2LjcSCwy#Eu8(#yzF$s=#x`-mr^`jHBY)!}W<bV|b*mLE*y`DklQp)hYJgX~rKk0|2l?x7USDQY91D3>bDbBq4g!ovtX(Wyot=tUwLpQS?PJ0mT{uEE&)XII0epKanIV&gh$Al)A8ZsN@3@>9+`HWR&hG-^w`@5^Q@|4b8sU_1yHm4pB5#&!`ou@#>mI<2helcO$+48qr(<k)R-bJ<s_p^x#;|B9CKw(|WK|gqeY+$1uvEnrx0*@c=UXwP6Yh@y+$+q<wY;ahzj=1~+^;nv-E!4VFweS3h&Aw-l!#d1nH3ZYvipMh)$N6gD)K?|mzt-id4R(@s+1Zb3t+%OtDzJ@VCp#{58h=mFr=R-S00f=AM;#6p2wKEF@Zw$zxyd2L$i|?ejEg}AT|Q?F}mRsyrmmat@Yw=O8OA83k5cLi_Tto`?qmrJW{Tm&=HyIc)u5Ci!Fb<_vR)}zRne5VJ@ffZ9Hi{5#>fn-bTHpI6y?hfdFGouHE2tY%@yaL?B|OREzmccF7M&#zM91)Ykz2X2bFp{T+v3xg}Qj7Z_r2Ee^dLt-)RGBBDxuOc6wgO}@`^&xUY*OySt|ek?%dkg|yrsd<uw@yFJ<WSjDp*ve(3f%q{S47K!IX~HhB%g5**!b-%~!$9NYEa;xIq#qw>9IueJl7|p6N4s8r%84g*nTcl(L{!?l?r)*b-A~}+-#&d~W8D5<5{n)r`4p5ss%*ipZajr?|49JNk>(?XIPm02(|f-z{$?IsLz4&I<*jzcG4Xy7e85O*7N0ITp9_qe`;mo$!t9&ah%JH3^=ewgMWCs&;G+9<(}Mke!&lKK+ck^$Ix)*}FZx64VAmC$b(a9TERs)##@<kApmMl%Fj^y1O3-j&T4Yo<aY8K#=zz^Jh-dh`Be2ty2VWtu{MUPg#W~m|TnqIhvDfsWUofm#E#XYq&uF?Ad~1Lh@YxMMFKC;^;Z71>&;}rlE-HgzVNMwc|5F)AlqH80MzQHCsuOC2v!Y2iwYN~o^%qe#M-OTT8TMC%pDfWqAx)rpObPp2H~@~!JOv~L;_t6|M<Z=QBG^T33=E$`U33&cJLTgUv%_?k^H{mc8wDW__=6V>!R6ZrGLDW;>Lvi*9+%ubk8#rcRm)L}jMp!XV9IAHLR}UYHq9T=|G%331s%xmIOb{f1+B|@PmCihGMdIUP`=fF>CJ$))GDQ1FflN~Bxk)n2hal9yH_t~F>NcGq~uP6^9<wrcUk~l2pdmR&Eq;_OusH)Q)L*p`9txUznh3@kX*u5*Oax56poV^oTnTY1_}Go({-cui3431tu*-O9<=&NLyAlAM8S$crz?6vY2<D=w#lD&m_|&SKmvhKl6mKsoW6xKD)T?z)ZoGvS;5Lvq(!qSjEPO#E*Ko&TE@n9%;Y-j;p#Df-Y#o59Uvx*LtDelCB~bw8J#p)UAwR<HYHu;TkYqX_p9dA!>?jDtLs~u>ir^5SxL2(30{cLW3Z!XBVT%D2GxPFpyes-Vl}P{VkY<;cNFSg)u6@qI)<eSi@}PWOz6f<2*yscDBBKQhq-E|T+saqbyfACAZvX@8@Q;gCbf68`{JhX0!9jXVH81^|2jrU2LKqNUR0sLBn#Vyrl;_9^s&=fKhmjfdzEJ;^!$T6hO*X@cF(P<<%+Td=_tfJ+Ea)@&x@gQ0R8Zo+E0U~(U-5I-3jtLl|pC>tj%ozW&d7{;rnP|dyEx$g5f1U#CRd|dt;csWE5wmm_3tCAi%8UR}cEDU;yU;-o+aMxyL+T&DNpKSInF}t4<f%Llj-mS*>C&+Y0`*3yjV@eaO@N3))yOoG~v@AWW6Rk|Jt*AGy!~1FMX^!j&QT5Pn5K3#`q6$kGtkBE4)#Kz3HKC!3S$ElVr1RpBzU%$!2nR_a!+oq!vFN=X*6l4N@<*nq%0+!fUe^`mFoKAgE`{X-f<v+bEjLQg~i^)|VYIaY2H0N5y6uwC%kyN%<%2n`1ey>MV!hl|hg!5F1`UFN_-%Mf-!El*vR77WG1q=I7~m+(^VIA|bSnNNbDy<h~cGgz*MEzk|5zJoc~-fN4(F(-fHKxaUoL4Q-`Sox@pjY(F@{`1`6Uu5JD*<6iJBy^CSYa!nWpEL3LP!#h&wK6UOtm;m@7E6&Asdc<kNCwbh;zbY-@P(h5XIb<zOb%hY<PdA2C`JcdrdT=65~=w?6HTwIUCPYkcgf~JVOn(nADD?!;Qp{b4+yg|5#n4<Ko*ONRs?8AF$Anbx(y*(f%_pd@<D%024*#_(eJrKRGOs3x*E8oh^P@1x;f;4;?U?PY#H?li~a<|hJWb>z*dIM!xL@<2Rh<f80o<rqtAag;_fInd><5tL)8I51#uptFI2E6?O`YbWA>vB6=ag{L>rH|G~KiZsR9W@PcU_ot==jL{OKflG)#V;lw|w^|B$Tiw*$Xu`|9Tt{6ZWmfl?a-SDk7I{$G)bYitjJw5aUTBLgf7qC{r|9Ic~#NvTf`z3Da_NMAmlm4&d2M<8a|8Y^f5Mv~$zp{-x^(=O9{?qt<OFSsCAQs3PEyKPpfbwbzu6;qWfUaIjJuNa+|tWQhnqkWYv;{aYL%$i2XoLD8chz4*x5HDNB8@3&un{)F=taLsww%SBaxAM%5jh;ys<w-;d4<sGUT_qw~(|z&h;_g8ZG^||Q$Jk7Bzk_4E0FUu-m}@mK$T)Dc7~uDcVv+;GC)eBa?{|X9Hy9(tzu;@p=eKl$b}!I)4W8sZ-d}>|2hcqPG-T344KYt+z}eFSA{Dg?-$B@e-1~8=`CdgT#8TH8*d>F8cZP=Ap;1bJxeYX<xLb5Z6dDYDN}VrKn|7+VA6U_Z!zAg9d8K*aE&9wEk#;H3nJh911%<vmEi7b}Tx7{pTyrpEmWHK1AsT{Hip4!K<D+39iT_2Hn*2ORQfLRW=a;e+KjU_!El68)uB0D=;ksyv;jIH-Ut%BY;@3o8NK093vsnn#z1V)PlpHEY5ysa|_V$oZs{p&}U3TL^V-)kLH#yfQyMyNe%y26;Do8WSKjmxoqe0k6EioD9-l&r?o^%wrowljn**q1izK$<`_@$zn)2;(p+hWQ$M78KeU3#~Pz`-94zRa=xiXh$WMAh0$M<a>o^(zT$j^>GmGE;kzDwbiiMTz+8<7KXp;=SV=NHd+P<^6h|i=F4^_{T;DXT_=+ieNbnh+mTla>HKfCC7|#53hvJcTi)on|y?3OBp6t15vX5U46PWU9(Gib^7L<94u)?56<`fp)t905t*#js2e;y>B!^OaqU4U%xV+;e0)WTlgqr-h{ehO3Ns=i(wBCZ;Z3i&@n!`OuF$d31(D{8HL6Yq0`KoP!r_GfeQwQ>Y0;Fw{Q*T1B-6|A2C@udymC--uZB-lg9>D?Xf3Yh1TIkaE_{~s)!QCv5Hpm*dX9_GPtz}b2rnvz_+-uSGD19C>#eR+g?9kGqWU00;bcbV)$bXGbb^h<2gCzrDgjptt6FgQG?fZ`YAo61jLBkNhYZ^xLp>tO_A}8+Fxm;$&u3Z2NV(1*wQwMhRuHq_VgGQrz=yN%jl0gmJ@G+T_M(SyT3C7e;S99%UiwwM-4|R(g?_;Ri$P8$L4&qVjTx7N_<-G&#1dEB3I80ab8nXT*FPbjwvo6B0*<7gujM~EKevCD{h!+lfFKL~ytA|b#_Y|Bp|1!~hZZ1fSSh@ih;-~o&%fiuANuE@d3m^#ekAeX%^cKWYQdeldq}$l0SWdLFKAi4WsqNoLe54FoJW((|Iif#4%?Ou4M=GxMeT6vlX#eM%jO<1uvL~II3E?aP#Z1<7t3WTJH<ez;SCHxt87%d0$}zsVskpzQCo$FM5|db3(z=BWZd{(E7M366I9B;^Yr*JQqSBhsY7*Fy0ux%85;j$<ed~@rFeadd63NrQEe4u)FXh^L^eu#3rq&QYUojvox#FDf{qeYWh>-!VxqZ!MPlBH3c|aur_AB?;?K&L8f*A-8II%4^~zLS#&DY##r_9Jpt#e>RHtuZNe)WfxJLhDJA4M5+VE{3YVl`>)?H^5)uGnYulAzFq7LlTV3RSP@(R*h_%xSZX-_*x?I>_6ePKo$D4^Qh>2YTxp5nTvs^Cm~EF*zj5EhTIegi*CVOt^UtwMxA%c;fS(%@EaTK0lPT*yyMc5t-o^3E8^jmH2WlxXC?CgVlfv#3s@AeRfs2c99E=wiLjqOVm8_Cx-RTE;?u76$HS@vml-O246RhDPWr!&INJksQOcM#k65ZZ22i5a$4TpWIO&4Nueth3&BMxD6amS`=Bz?v}L-Xle#jVoHG_Fx-qJgx)2~l0M;vi6f3;IbvMcWdNDox98_q3_}e?5KD%z%m+3(c_<Lcdl^VSX0Wz5NzDxf=t>ljJ3dZ73P6Q}`mVpt>SR0o_*JoU>pgCSE><K#RXdN#LD-=Xb5_)GoBQpBanQcnVF+jp{qpSK6NU)b@_=??h(mffMY>??m`QRFVW0oRl2{6O>{<TF<PhY>^sFU(e^7G~OHaK}c|takB1IdTo1u&dJ%XP1_N1*pzREH*$+-{H>Z7Szg~K_V*iCt^1g$?ogS5EgpLJia-K=$OPn88YaLiWHc|?vuXLc(lB>>E08;_9`=Bf|)Zc^6Vlk_c3o-zYAPPg5BCu`rxZ@fic4M_4D_f_>l+-FWULS6h)a<OFo=^%qVF3UlbCu4i`bpc$DxJw&V+oQ}uB!E3YqP^jM>~TTUlCmHL8me(`RS-0H!_{3gG@v!zBrYBzVG!Z4ii`j}@~j<6+-m24gS6q9bJU-NKD$T6;g{&NiB*s3dy0RvOlY7py(-45J72I`xT)btARxq$B`IxqHMvBe&zJMK%=aivGi8at8cJ7;0Zau4?G}xqw+!1$;WOKWnjI#)A6BeSN8HS60&VZD3E`LI2B)Sqv4F)ceaSsJ?KTDOR8=2knYax-;8=9R7M_Va*IV3w8EdBScI33_+0m)Xi1awPMIbr!8r<(;d8G!{N&)3!c~UTqTRw)zt^vv3j6%m5D$k5CnTwR;IWJv-_H9Rl@pCj7O$B{HpmTI!NTRCjPGA=yM&YY!th_~T{*$oHnrUG56O;%GZ#XRK%Ibj;^>E?cO7dkRMj_N>2q*cS>b6f4rFE}izRIu9D2e)$()Dr0hzIW`mu?T&4XROYG}_=rSuH)`uJl-|7IZ8Z6=YH-VT-Lg4@MbJvorV=HPr$mfd!j`RgW`8C#ublQl1HX32LZ2%Dkut*QKTuZ^vCdUNc@H;9mX!z0B$T9|-PRhl|{4@;McPxzqGE?S%xF=*D4r#x3dT(!PdJ92}h-)mNRWH8C}7)Tvt+7>ox(Uv+<9O<E8q`B*qPwe0L-h-P}uq%nCx5#c&HVT+6*ZKMBwmYZ$Iuy|=Fm2>NrZYV-6+zn=oH7R?5zXZ3YOm;i6FpmKkkwqOA--`>PCEQ+)Z{(w`fpT>D8q>Z+_|J&xa6bYHXZ3I^%#E$9uc^V2R2?*`*D_;{rll?(YgbVjhU$w{O4{v3&D^K5-S)?%r!~6LGfymQ>Lzd_D6NNgZL3z_@W68G<V6o<4)6f>&%QS(yR`5_7icznAEI^5Ax34-Ymm~xx*9^eCFu$5S#6i&ZR|-S>w>7WEwY!%=x5O?c(sAvtl68C`RBNb$}v)~H;G=5$#7Cwuxtj?uwqeh9^1o$X~bL>(1Bv{evQ90LO3oMg_B;4R6MA#bUIXRE-3)O6;rseKa}zra5KlI8fN!~4z_izq?v>CbFGV5RJkQ$&V9?sXC?d~Sf9HtHl{kum?>QcL6Kt5>L<N0f^H0#AFxHoGn<@iHj_~7WE*=}%VxSHr46W_H6C|E5*pzkFv^w567b_WGfM^KAHE_Y_6Rp@-j+1>>X#M>;`g4HMZDHo>|Z^~wJIQxZs)nTGzsFBucK^P$|AkH=P*DD65SFcb?^0E(s!7JKAtkAH!pEYPh=Ox&IO)2#c7N?4$kz>GSkn#(}b6R#`zF<{f=2BQW?Ln<GbLD)_9rZ$EN7}?we&N{2bUC3}<d9g6At^MYvo{b^I%}a0VT0GPnuosmSfUq09<HcfUp^-OD^>$sz*Y`upl78-ARo;Bofu1kt%JpC(*-wMoLW9QaSbcifH2NP~R2fy!jqZRr{rt|PeC9O-ro!+OVF61{7w9z~RPXJko7v6=O)v(3JTC3D0%UhE!zz&Rg!deXZtS#^k%NM<A^v7GU<2KeAs`QyY02hx=CZ}=88{~4~|1p9lbQhM_Y{GQk-8CD*cmRQ@^dkn%|tRXib(Wg?_8{O*EM0nb-BCW~laVG#aXu`Vzng`P6&WhL!lFrmjMdcvJBJg!8J$3F0Q^ZgYGdKA<S`=uYR%%zCeWNZ5u~MYuCMicq*laF9^XQ_K=>!dXvXUnZozC)O$IJ8;V~2sDMLOJrqbKYn348{vBb0=U%}+{d7OtN6UBHz8ngF_b1fZMsJUf<AFy!t85iUGKfjRm8cCi6GTWSOu8$%K@KIMCTEkO#7+rpF6>6oqeT~dZc)xh@3m=8|X=t*2UY*uQsOq2rVWL9luh~O^uV>(&-afuGbFY6^Z!cDaAmuyz*Ly=N?K$XFI6Wl6R>7OttLJ}+2&O&$}rJ%>v(T4sB2LAL#J5l6sEBg^i8EC*G3t(3YT%R(2{&cl(;zZws-uI%<N<O6akQE#FgdkyLSl??eb`y3jEvP{FJ93M(nIzeIneVO`yrRm$W85nXY5)8J5F<LWYqW4D^Ze+rGXO~!V@;AhQLoKvT()tSEOJbcs6)&O0nUb?iCQyBafei`SA=Wdr=1IsDxVLXrdIGL31LfAkQLj^X@vuu_7UZqR=QDQgRw%9%=~4^jpeVymOxgC0@VZqeVoq)bBKnH`tCdP`-GOVg=olTQ(v@+Lx{#{$5Hn2=Ck(jCNWySuj{z^uL<pm!2X(Ge(y9LLSjHP+$wiiGlc5?HhnRH>Ihq(n1J^K?<53BCD>$zkyOSt&>X&16vwb_ga<`ba<B!;IJuWVs1;#`Zwah{9^xus6JA!hs~Cb0I5)K77`_KAc{!xax@MAfQ_SwghUMZ+4WXX}JI=?HZz$oGWvOc(5(tA;N%jv<mGEiZvv2#Ff2T?<i$5$THOXy)R3yewZK{NZ8R<CJJD}NOh)pGm#2s%n6z*Og%O-$U+CoHxus#@7l+a@+SRZ1J({biWwhZ<9q0q@G%E&CIiRYkyVGNh0gdsP{Men#98xv87;dnG_G%c48dR^LDjJq0N(c%SDpL!Ln|GCv`DwX7&*~|}sLIHlRg_bDDXO;Fpcjc2{&mVP`;|{xqAYg<ayG!;2>VHZi=|a@nS&b~L)Nd7|;P=50ZB>nTA&AC0)ksR`ecmSe>L<$L>v5=dQPG!&3#cjd0&s;%pdX^h$>h|d4yRCH0M6D#>eq1<HFF8J&AwtJzxJcKgl`)z=a0nOB8~T`08V`k1uyDg65K~#w_6VD&`=gFq((RFOZbF_0@=&j5Sz_C4!~{g3~i%SrYheBPW$0`i_8YC&|Xn4<UQs5B?9kD6|`;N*?}X-w*i&!x!S^J)JzpLaavmoe9pF(sdy0VkjH^%38>{0^sHanXRJ{I(ZXZA$cGpcQ6k>l+OS5C30`tvFzQz=uQkyLAp4D}VjsT88R6fVI7p$v!5n#nlf~Z2!mAFpypNla$tD~y;flp`9HNUjin&gYPl)QDs=h9KTgx$JI2(buo6ArY#=uzAATZ;YQuoL_g+KUiXg+O2IjBRF;E9|g6*xtA588gQe>JOcwE*~d|1!~zxwIV+;N#oNsfP{<9c0?wVQ*Pa0b||hl{L7b0m*e(rOwiyMxM$Vg`HHlarh!QK@prboh+1HrD1g1u=p`w>{s@ZnEV@KuZ<M%V3n3mlqL0!=$G3OEfVm|T{3fshl6CnW7xNP*{U41dkQje3#ujJJr#^PQ8~Shgb#zTBX&%z5HJVNcW;Fq5%mYq7UvpSGGm#IR(v&sLRxs2>k?U<+hv@rll!Ft8gd{*1;cYtdgZ#OyG2*sro}<W!cerup7fmH;iMFnp&G_alX>v=Z-&Apb83BRyNqT9!CT5C2!<gaKggdT&jC8E-O8&!_4NYWc@|hKeRg$eqR%RR5W>iSg!S0_f?A%{TRkt}FAnhDsFmWj9;nNSX$`JDxZ}E$2%<j1?9zk*4Sv~QE`S~e6hV%C6ztI1gjhY5trRP=HYj04ncTxZ*pF-;3}w0Sp}2U5@gdaYN-7#-V|+iZOtK(l3ilED2tE%x{u~aXXEZq9P$+ESrZ82|0&e|(Iw<;|`VgpqPy*IXdT{j{L2>-nMnz5fnzkLv7$sF~MKn(8gNl5CX)JYVH|x)E=g?hFA=tc|iPN@hEqG1q@Ce~2AwR?KP0-J846W($jv)r-CpeTXlX*({##w-1YjaN4{JThZ^Uoc#vm3LL`jqPyJk}L4ZR31uiAWK!L}_Hiq4$tJFCn*5!?%!pV4DAk$aFrMQYyknU_P<S?y6qlRZkD~-f>H`GljVSsk~JwrGrtfi|VqxnM~D93QT;WSjg|~ryWLcs_!wzn2BAShlan%O|L6l;zH=Zcq=eIAb&>_)f?y^H_C`wuQbG5M{UQg`R5hI+2MKf3VGcjnHBE5Cl}&I0gih7Ys%7XT~MR$$(O%lg_S^BbrZchLrx{hiCXF<?qI&nP1Nyk;~0wjP~#KKwhF7fecnUCY4RGI03C!%_fZv>rO1~Zk5$Sc@}P_ZCXr(FU?H#ya&jIl)_lL^g#v`&xxzsf=>oT#(oy9_L&xWj)EVDz^79DT%~VJJA61QaC#Zc7QHhtq+bq2h=4r--WC0zEsxn|R!^$-)AXMd3atj{#S22<zt5HFA5dyPkI@(b|<U2h}%J2`sP<aKdbR(>Mf-lJ}yx(mO1(v|AtRQWqW5>DX7|~w1GdCiVgj}Ogna=v)lx((h+`foESh8pPv#_;5D$hSYsaeBecS#{$Q0QY`hVrF_&hZh3WuynZ+dOQUJd0mPA5SChJ$kko8f^2u<tFr4FOf1zkI;8euri4o68$bJ(CN2}{swy4Odd}`ljijAG|<*NIu}5)*3YVLElgh5cEG{y`8$BpXy|yQh?TzbVIUW*)mbXiLZ1Q405~4$Ul*~a7}pd$r(udP$iEqUVIn(tRRAT>kZwSd;^&ajF)crG_9qkieeoT%>(sSle{$dwRC}6trV@k_e?y(Rs=Ym|NIc5ci~GgK7tM%kWYbXRqUjqQPe;~lb$l1wy980*v;Y*Rwj4YgN?SeS<wm7WHI;YTP_67St-O!Kz=X=V=A<8ltw5RpDX|2tc+?wek63UO)r?N=zv4SZxRfUii!O3-#79p%9JT1~gSsDtyDr9Ji5a2exiZ#7-{mZZ9_77=ZL|21iCpB?8rx<UpJMM*lIXS0zk^;Mudt(1`5xIw*$mA2?uhW?Z3np>aljmC2~l3ljHPl8t=T$AxgRFWMQmgp#6O_-G*DoOGUO-%#jKsN$`)=xq7(=l#K1cDU4b9t*OTF*R(WRvD%%t;4|&Mg?97v{aZwKXSJ^<*7$O)BqDyjEm3%!@sdQY$t0bNG(}p;b8`$C|HmC<K<eb5<G+G7gj@qyDcC!X0+vA2~miCS4Kd%^rxwywdyaLaKbaU?TgDynp@6m;rUI!@#zO2cB6$kh~7ovqOc*+Au2G~@B9C72Z3)z0BRMFFi5fQwQxLgnxe<Ez-@Pu(M2o5t_lg^=CQnsX>;y>gSHE;eoE*fQnBH2iECxTXj#Gn7zZuDWzRV8A(QkOxytZEv*{ac8Ep*fgM)s`W)`kX}|D8)|NAfT)&CS%F!fVfZIBEC_Sh#|6cceK|H7afM&<R9wVXu}X;d7=1&)R8p|5mQa2R%9$vTG}a88JVyknm~D2*AU^7%#%kA=o-SO75!%Yz>>Pq|L>}CFo<SmA`|7CCI^MU)iGPZNsvMgM=t_WNMU`h3)zc{D2V*{SpATXrmT8F%@84Q;Uw3M-$UnWxoLeJKmWUQrM1iWBI-FRO$#?^AR~wt3WKfcq3L93b^eSPuCcn=0r-NEKK)j}j9}Symm=5t9$`y<lFTCu72X71C75Url<=`=rB_0}BbE4%`4#0A+O=xQI`Z?oLO>0DG;4Y6B7w9e1j$Twr|s2EXeGJXQn${5=|Gcurwg=IMzg;9QUq=`{){zAVUEpU&P<3pS;(!3uaRbmG$sny2W)1M!TVtqq5N})LP594VRpQpoN_w4BqG(SAVIOUGJAXmv0D3SEedqd1iMi(Pj!Gn1C^g;)j*rCqLbMGn!q2Ay+n*=Dm9Jx){;)p@GEvvQsdQrrE^?rL=HthaK(uk4k^O`gKqb}3AHcBY(cfonS;7OW=c6w&P4)-m@>tD$9g{MfB2Eg`WY@Snlx++rilgr^rYaRj1PYX>egBxOwS!EPS1i<m7$pOod+%dD`F}a`?ckWwPkN@;SXAQS-A6OnnfX3+oP>bGKLvM8_w03R>tXww$o71aE$7;ICqtz9~K?!H0ny*6faS`&tJt&ywKJt4vx<nnnJ_VD~aR}&P%}G>Vs<iN~r6r6n41#`v$Gig;Oj>(FOF1%O_Bwzc4s@Y(4g=T04WbT={6lAI9Y8Mhsd>?;E#F|2xEyFDU2{pL9ib4MF`(X|*3FmB>wGqB{~Xhv)t16KmRYvOyFMdC)nB$3IC&g}@!IAeFWwIM8O#H}o*;et$hg-}4bzRz1OM8$`8t2nNpvT`Zw6#`s1MtfwxVXS%S;W(yI&v*KS8yE>tV#V|YqqUHZq%OsDSn#5E~xnk%P{9c9)FIF#UEP3F;XwB`aE0buj__BXQRL}rI$^%+pTJ(`EDO%J#_O^X{AytT?wJD9ksETl&^D#4VCo$$(1ifTE*RHhiK_#<4Y3k>^RvKqcx?*|`@`o<y2#XiCl}ReXhe?2$GHeAsp!dYv<Tp2tUyvGLYpZ}_1<09MjP-$KVPz{(RGB%;@HD8@(yc}>M;+)gle|@)X8dsqNiWsd;xjCiz~y@GGn&Gtk2gubtuNbML{KhRHZKI5-ms!V*eJut9dzU`Tfm3H-0&ItVz>zH;iTsJ#DFXSyLn@K=hB{UuS-fo${oq8V_q_bh?5UtxqIhOe}ceG{%7ibGZCN3hoQ@U2RBQJ?YfqPpLRX#;+qO(lAia_t8F5-@?}^7$8M`g`h*X2%0gZ%o9Rm%9@gWagO>l{|02+f^btde>~5O=k06h!x7nUJCn6_DTgek5`)(CR``C)m$Al{urRockz!L;$z{$02rk<(kdl+9i=#xeE`fEu0X3Fgj#s&!*Hxu+6*Iqy*3eXgQQMVdn^S2a7*6%64J%t<|q@I@U!-*BaH-_HYP}AbdVaLZk?5T+i!__i5;+Cydn4<1j-vnZoOsRNZzt*sI{X)D#w*-+%0rkw#(H4_R388U#;v3W3?)*N#gE^u?wTLF>_wYRu2HQUkHvSvCPkB@>822<mV4_$3@WGtMPf8?BD>n{b6?}*L6cp22c~aF?S$TsGkXeC6_6j2okr|7lcNmr>DX$o7h-@X(nx1rQ>Sq@>5{~g;_*yfcQH4cWhIRFh6wuY1rCtg4^Y*bpn9^)|1C|4+l_N%l2E9wa3vIj26%4`K>U2X~{0^EWCL{>A_J5|+$fT2=ux9@MnP6l*j4TD(IsFHz^(Bw#if34nBW6MWIb;x+=NPr3Xx?$Xaz;vF2H)~KLJg{XhDmeLvP}>)MFig*H4zNl;?fqmUx&CKDuJ{&tuMl_p!`z-IE0ve<DK;vLe{QPdOY2gqNlPuSKx18Bc4(ukK%OW1e}y@B@=81!~cELqhi<tRR|<7D0-y?mGg@-cIO(fxu_|P(lm;5rKVlZ(<mt-A%!jwDf$k$&facUr3f6S6Ja|FFc)x&O^EvzGY<D)b&Y7qgD$ftFhj)b<yVycV;?xho>B%f;@`m^czo7e#X<x8EmSE{Zp~Y`n_CVIN+|vswE7jdw8ppx>WOeZ$E{u&(!o`Hpxhb@e9J~1<p=gGdPgg(uRw5!G=+i}s!~N1izYmCQ$vSwjL_?SLdd{^lad-daf)8B4;A>3s~;@6{>w)e8>x!o@tvJ+itGX$PKG`w#en1p8;6~5@}Se3ql8c7sRaDb)x|xXd5`!l^C3@|Zn5fMS!32123ssRhb@MwnMaX#IFT641r_doeq4kMe9%A}_*Uu;g+d|X)+t1L)O+--Wto5q<nbtNz-+V|VYCW4hEhMtTRId)D6vV^0#1}bf@mMM<s&o|5`@ucr<{^dkJf%kUBA99ATOV$%f6tsOzcogIV6tTd~!TYt(i7Dmt7<(l#-}c_*xbhxKRi$39Ba)!#m>;PL$}DC@Er<L0}xDOJ51Q)&G9T=YbG#5`(bBqN*WJs-r4$^(#0uH@qG!7W8!e7m8gm)$xf(F!tqjQm0;PL4goKqEJ5{GuC<FJd*|=FdX4e^|8K(8mQMahVmVC2%pUri54ZnY@EKY%!5#3l9oKMf`IP!r&ac!s{N1ZOpH`>y<)0^gY81xWiSkN&|dO*U*6E7@x?{?6h2X^E~%H)HfVl=RLl{FH+JEL9Xu91C-}-6yY`z-iN#P6jvM5|tH5g%eI@j&qht%9;(oO`WL*K^l>LaI2kh9(NzfO@BS{F#dP*qxAgWu^X}Oy&^(tFU^}bg#gI=Y=(X%IidyC`6EO?g`ggiECFMjGQ<ZBWdIh~(CGjjlXuKn~4akMH;2mRF@9Q@sM?O&ZFLd;W|vNmGeL;sJk$clauADh0N{@+Jp2_lA=gTkid7Z|V=)TwojY&dKQg#TYotCuLSmnBNAtcd({jn{G%Y7ek`LD0(UE_4Pq0}Ao3@5765$>#2C3X2mmLT^3tz6*ba@jC)^9vO`h)>!G0&Z5))qj0%~2!!po)>O^JT2G*YfLW#JqTldlC@hlX@3+1Y@Yt#!o}yOnZr17<KFRFDWB*LwVKT&sfHtGld^CgGeq=*y^yQ-iZ?wYWlNp#|!}FJK)FvaiIww8=tt#bNlEMK+SMIFKfK;q9i3a@2YG2OV)5e5DNDf!Kay?>i1NQvaWF>rQnEnonh^VS_0u`gY9y~j<b}kWdu)2pFgJOfhKPQ32GChp_!rdQ!(ot!-v`ZcdCL@#KR>=!M-Si820-1`&mM$%+kkN$+wB`r*z+BvZeb&&;m7r6HCeHoy6U2P?;}r^g1C<ykKJn^REwtrEgBoZnyF-$r+n`X%H(zlvxkWh1-DveDCmEO8w!i>f)U<@{2atUa$7RP;I)g1Kn7-p7VS%-bAwgPnvUOgHbV@tTGAj&64sfnt0m{_f<i?GYLKs6FKZ={zP(?-9E;MfdEG11FgE)BK31PKZW@xQQHa-J7V?WJAi0SaSFz;Rk#$7JU0KF>q&$Tf;a#{^&uL?|~W=Z#QYw%ziXxkY+p+cwl7zkj=A27|*NRsC%=jJqqG?HX$#j*#`Lxu)fuY!Tna}`dJ;(JA%g)>UW{2yMPFY57J6--4uM3LTjuPK2+@MXKqq;=?OT@|Q}*U5CML-{PpI4989NyLqSiFJ5(aC4X_3<h8h4*S_?fH6mCd^@^Hf!q`WXf`SHKVl_9Ok-x*eE;}5xObj63syD=BGWo!_dMdhBf;Xvu7(`Kg|OiCn-L~1cyVFjZG>xx8rBau6aX8WuvO}C(2TlUVmar@oYuTjp2xRm!q5GLxCe=LKJG`y4`Ou|ogH_jW&T+vJGgC=>Aek>1I4#AzZTD}K?<u>HSt+kt>Pr{$Li8g%c-K!5Tk|sVP5-R2v^xb*kmcM+!PrcH&m{INk)xDPkNQ4Eh|vEEQQBPu{v$*fnjY>M;#4Ka*Od1Guw>wIyDH<*6vAhkeCV<^4*4E>5jM(bnnbf%wbe8p;DAtfzhz{i275L1Q$}pa}irVH92P{ypPu1TIF)@wvDKsU2#39d8^<boBKP_08hyN%2l9$tY+V&5s?zt7*3?DoB}O~5KvyktJ{eUU?!wUWTK*Kw|4{~?Mk?ZB?`${FmxWnO+532oVw65C7uXo(cXxWOsqDh!TuXA^ljVTuqy_(62?bpy7U(gM|Yk~U`T(%Z&_J?2Ycs2=Wx)(pS1kky70ic6a|b{pYI#i1c1&5G`0D|??A8$a+(A$H`P#I3g-<$&sGU!Do3v%$Y>b~-DmcA-iHGp>H~-RZ76t5OmAiqXu86{MNXE_h7N<~p-8faa1{)EAJ}xzC&^xV*hc22gGgaLmsJy;H|D<(^Dp)gP^I2<_?wQIm^rR7gpoW)!|hqRcZK^Sc!4}ffuQ7OCs(y#fd$TOEMSF}4Kge-E}$Gb@qGjzN%NIOQ7?}yDuy!~E(3lO@YJD9s=%E{E^`0qVu~GRB3AZfuVFBw(ZlCkE|UP^GcxZ!F&dtICqP_AzUeN4;<xrNrgKCScAv@Q86hDrQ#8rr(3^1v4T<0k#6u7R_|PjfQ|tafz2%L`C0;jJci$4RrP^J>f6oF#ik2!!tn@lXa3VC%AT<tm@Uim!!=u!hzx6b4Lzscp+V<GeQ3h7YNxkcS8hf|CS&|?C=ttNJOh^_N0G&;!p0y4#S}X#zwN@FYw<tBUYq2-t84F0yJ$&-wUGoC}BD_qb49pxGD9us{0l^{CP^qE|=xY;0A0>^MV$;v8)s?{ZK$9T=?NAM<Q23UI9xRN1lzeCg|MlU+)*Dsqz0?)Ec6koPXp+MWj-y5DX2oG|n1|Rt<CjgI2C^{v72>HW8I_RYze-Y)0rEs(748hU*7Rjm3_~9f$gIGVWf;6GY@{!@S-)nsJkTSgvqQ`aYO4rF&*Z3Eosnv<ydZrO(k7-A#^gcSw^y3sP|So~8I8ZoI5g5wR#yP2FG$4ZEQP(%>Kp;a_ZA#}Cb?8f#`?e=3c992u>lrd7V@9SMYrs1)IDDh#|H*&XorJh=BL}p;{`2(o?xxuA~43DUp5#AC$|+805EZ(!rfVFjoe}b3W<lqDdlw^vNuhq1-rITm0^}A0XLWe*o@g6l`_W-sWm#xKX<pR>1AlC`Ru4co1ux}%3k-;-F$YUgCWagE0=_vx2oZGqVy_Y!j{Jj^t!Y$G9=(E1}A8Rn35~7z9GdVSdtU({_-p@&x)g@pY?Gv8$ZATR$5R=#FG=ot~C6~wc=#AGolU+F}_BW>PsBQ2tg!BOb1z2ib_!d9h3xc6rT9N&;y;Wq=kltJmM0OUxm83*;ORWRmQQ=Y*@H<E2BUv0U{O<a!Xnc52Ed5bk2o(2Mdcq^_lmgOv{Shrt<YQ=Cy6h)A=2Zf}Hc4cFlqlh>Qc%H1DRPYn~Upc{Iv`^itm{&@@y**zeWBExm!>N$F;UCen=Q5CgEC7U}HPeS#TVnme?44KYFyiUVhqOxVAZtPcg>C_Ig7=dLJsK!C3gtWt6oo&-D%-K9}GA@El(63%K5VN;VkcTxPbH?f&jST>o^B1e8(oo1s^tC9&H@{=BF2Dl}Ft~8{n72l=+;?Ap7^5$+43+w?z43F82ug*yTzR3!bL{V3J#Z=Hn{`riy6w)moBJ<Xx6728g9d=QhBjNC7?O1$bYET~$^-;#&fU@xMJzVL%GV44@LqYt*a@5CgFzIL9W_n0H(RF4B*pgzH;EUJP;O}PLpuwG33PR?vTc+jNl$x-GODtSOXx`-XEV-+J(c`wv4Y6*EkpA_6?)W2-7MI5O2g6g(>_D(T1M|HEPth$CK0d)IlRy15_BLp$i-_i<AZvnQG0u*I0ph}Dj1&qAve>(`=_O+)Z3j9laM3a%-g}5nSFA@x(v%sy2rEApHvUo30IsK==|!JVwe4A=vCM-Zjw7GggF-3~;69;0$+9`;DpnSj%CEdWM#`{JgwdUjQ;ML?Hgcp;HKYe`|5|z|0Lwsdy&a6wLH>*R9r-+C#w4}herUHcXYL@cv|{t=qaWm3X+eCcZgpJot*9@<>ca{WAewO<)e1y|NCE>VLxZmGfqI^lM?dHo*$oo3KgFW?XxfWGa{%}{&g-8tY>R~x0P;{(={0kgDt3&^rXU%wQsNopI91NlII#ic;0$ifC7k9Kd)Uwn5^9J{%auwG!!g@f>j)41AX5$Eka?0QHa1}PhePU8g->|gKvz`p5B>}Rg~kZklhrQ9mov|Nez7LoXVj)+nbhed#xg?7=PpA2E}=f*6LF(kx7Rd6(+OG#rO`sy1#~9qU4F;TItei1ioxRO@{jgg{&aj5+goyZ5={Cw$ad%MqO_H;z9E-B#Tde@wQ%iHq^PHR`-B)3nbY;X&qC#7c~wn}2=-Vipg7+~cq(T(3{Yrvsem6z1rjQb9b?zj=zC_%vTw{^N|~ggo43^yhk90EFO!Hsfs-ppk9L(zJIc{*C!CZOp#gyCPrnMMMQv)ObuEFY#`Qv=@7@<w0)lNMqL*ux7!r*F<7*15qjn{l%-5g6jqY4%!K4OfW9F=;>)`qJ_GdtxSk3uZe@~c;C6)_G8}dk)LPO@xEDa3-M|pHzdr72oeXU8asqbrzVWFNc-&Q6wQQA~j%(6gSDPt&w>{P%|j+Zp-&83(M4b%<$2rC*`r+H(4B|Q3(=ZBH`D*>c-2bGIZI=4kE1te=n-|d^cESiI>h!#XbCqUIywO>aoN}Iu(%^tlicarXo9!S!g1xIylaSj)u2$2XVE+7Xj`-BQ$dja}~h(U^HdO@zW(+jJP+65k+C~Iw+)8SE!AKnafVSp{;v^j8ljq5x!gBC)hZbO@sy>Q*k-kU&0Fyc0zV8ILU0Qy;re%III+A|i2c-pK^;IJe&4)hOW1Fj0~3CRI-$ld);rB3~cJMRtMU$!$k{sSDcE^K1nTc?dLt-0Eq86Unj90m>p<md2i=N(Thd}C?f95CYvraZnLu2~Kvifn6VE9D+~x&=7do=bL`rk*B$8pXExxg}T?Qy<?wj}WX)Y;7-NRDa@oEtcGsoo%<y3J?E}PK3k`ya@>-6Q&WPLn46psPZ)D|HdZ$=oiiZboAosin{$x8orS89%i5B#OGPPPv$O}a<Cf&c1Xx|Wk&~>P9R_KEPhgj_F9wht~}sLe)ZEdvN@go8UN9{MLBV2o1LEVS)_xbKmD1{pS6Zs&UpO<*s?DAF#vq~C6U#3XGECUjv&z02b^Jey}&(MJmj?WMV|~JuI)O-NbwXU=_Nf|*xdp*ya36N%z<S@-@^8BUzC@#eau|&e`5gL*IJ-3?Y7@_6}nYV8W9yUYd{veh^l)gHHXO?kO8@7v_cK8$Jxg=11DZiE{PBGa!j0Y!#y%F(GM?Lrf2P7yWlx!LP(A+A^}3M1#sL9H4pP0MX0;!z7$yZFPcEB9ndA&1I34DaX>+jGis>2>z^Z)V_YPEoY?l~&|Q%r_1R)qG!A?o(reUGlWy#Z64NHM`Tf!cQ3zdix|On<HY~~*X_eVwsh<gB^8;&|eBo$hpPl*;{8-Ur_W}=7h?>bL(n!d%P0V#4-nUPnxnFL8ib+=Z;KAk97(}ozvXFK-hplLWolUKvx~?Kzu|rmnojDv<0I`wv99L{KdgB0pP~*6R8X_^loE@eMbYo1B&&5%@2u5o0lborqLB<D*OdWajds!<GlGAM{UIH=FxXJX5X?5&4J@hH&rhVWsCF{YLnE;t`N2cKg>FL{H6F1@f{{W1e#rP$Mf!*BV8X1=k+eKYf#h^8E@@!Ci&xY6>z?%;dDo?m+%LX9%x{J`3Y3t-9W4JYRKp_))`sC4+RzXRT5ISD6%{2?Wa15sHiVzE$=I5JlR1^pa{<K&PgfW`;wSj(p&#Q%jl)D1AZSIQz!}A0?St65ABnfob0eh>vXUoE#L?<&oi7+2PCWj2U{mhgYl+?lo3tpI0EsNEB(2zoS0!3Zd=fb6*jPBQcD6|u2KF|6TG7tf&9vbh;MsV{Y+OR&lq|CrGsEV^Q5Gk-4#J!$6hA+!@FsBRr&dEX(%L<NTwl{Rou?G<`!pJ-d0{~k+p90%+C7t-@97-zq`uH@gZsQ!mQi^6BB`+c}^<7#|>&0IgYBn%p5Emx5VtVijS0_=tmF;zR%UXGYJ}>)>R@}-3Y{+}t0b<zxxtT9uxR^y{fT+{#1J>cXU4&GtmF9*~v3J+a;_k8R)+@3JsPw4rIY6K$Pex=SalI7}S#Jpkmj+H4+l++1l{C#utfp;wwM@wHV!^0hp?2xRUU|l(0k|ZHS*RU3XuM>45R1J_9fe}+pg>dz`vxSZf<sCFCz!$RDixGX-WqbDKQJLNCS_=sXGna?N0ARVWn?=U`QfhwMf7~|CY^uljKfb*EuR-POf%c8aGT>S8!x{3%>-~*al$peaiQcFO{@8ln!mMptDB9lNFl}#ozrCRL<6yo`K_Oo>ZC6604Z~eGuT|;IwUU!(X|bZX7=#8<mMqJgfDxljb)|_p&|UV8{RV&T-+fTk7iZRwt*5F@3%vZW5bjseCA>$=&Y8;k<LVzRxe7cJBWMebO0=(E@*{=h#WXH&-=Qr*fchBf?l5PXMcY4`!1l2A-<!z+dk{Lli1J|x=PIJa5Kzli3u!W0Tq=FoO+~7wyTTD5tCc@=MYzKs%N8fgQcc8Az+6C(>z_`c&nB*y~H9x_JdM*UwS+uPSx3g@bF?p1n7zS_x-kAd@4srSTx1d&&L`FS-vbn@I+5~y988%*2m1$?J<V-E%-V#iUo+%cr^ya{D6WCS2(pmln^-r6cqz%)bu4l@GcBd8>|wCn-m*wU8^5{W?T$rsup!M1zy1?s!!_Jm>Yb6;0@<6(ag{mHDK=U-n3Iv<xYeozaI>X!-GYIKmthuQ34Un!W+oEbIu7H7Ze4oZ8i)p954>R41ignkyI+PqIm;=&lL&~x%W<mK@g^a0WK_9B$UbO#$swrD5dU@*(7n-kWC7hW-&WqFc7=wHkFBF7R&`uGuM%f6tUFh(rZRWHA(e1cPM{$Ml*TTBVnO}Vt$%@_g;fAdh=s{+~BtsBZh@_ZY*Vc?K#)omG{RUE0No|em7~c@kfbIoXLrN$&~o)%`Uo2f0ZguzQPqreEIzSyU6mrM|SBZGRCSxdF;5FM23{=DeqW=3`!==S;GG+Mt)i8cIXIs5?NO8p?eNJvd5I>yg5lFE7jz|2}MG886Wp!=3Hg+?Kv6!we<It__$j|^0IP}j~_$t_bz&S=XQx#QBo$AgHxU>6}xu{J-Vzo2S<^O#n)apH)dw;9E;WDRdK=<Cm+Q*WY}I(V1$)(=bY>3>`|&%MF)0%XV~O>6DOHSS#?8p&yp%qBD;K8z3BWYjah$l@t^&Es<{zke>ZN`R@~S`a$#X7u2qg_=0a6XRx1c*1ojh6h^j+)b>sk8b-N4c1192VXY`@bF^pJMrFk*+TV#mivRo3S3rf;!o>by}8T*OAVD?r^>)au0>lu_*lFLA;^UU0dv0y+%-eJKY-?Cs4i|MfIxhKLghzkk^vqLkbPH9rTq%|p)Mqo_OC`eOu5k$0sSSg8N^@cQIW3mDa0Mg~x(3mLop0mTEK6S)<m4Cv-y8N6lp^vic^VC>W#Hn!{8v?N`M%od!RcHr6ED)#*BSxaxWRx`jU42GQvA-15t12ogrq!7Huxf(s)i5JXu@M#C!#${mNF?$0Vig<fbXbB2-H9F5%DGvx>fTzX(}^yV3~kf=(8;qCb7y8$H&3&(8cbEJNitS}!9I?0c3Y}|TB~Nozi)gOJ4FYXw4O6}6BPX6o}y&##~4^IiM?PF?ma&EE-8OQhFaOOIg_pm(~~Au$?c{C=_&<H8k9;LYtlt^JdTJ<)9T3s+u2j9p(y>x9P@_HRFWVyWjK&dlP_njy_VA1g-JsxV3H`vt#8&;bB}@HP8$=`=+a58juuOrJD)!HR@5+I<Wh&!hQ^{%+u?M2uiN5Yi=tv={ZwttZ?cFYOMmHm3yX-V2c^m^q~)2K&c?xpLaVDA5*nJ5vWUinv_o3YenjdY7!)OSY&ML+Lj(j03l0<(9GJJad*;tApo6UYvF-@&%@$A)uu*<f13)<+VBBtI7y{xwVEW#DyrV}kItX(8eraNj&7XOO<21s3@89zX3CTM$89(puy-~VarspcH=*4ac;fOTp1PT$vCFJOub8e2K0*Jro?i2!WI0|OZ4}a`+Q^`r!EYg=K`1Kh@x*aJLK~dD{K$(yEAt3@sn$eUf*h-}mokQNy$s?Q7Duc~V8}pWvgUfZrxB)>2If`;kF&ou3Cj}6*=&BU$wxu$ocK}R@qLM7k%<mf0=*;5GBW_Tg0s%w}aa$Pl8fIhZ*bN%P+1XTxBuxX2Mw$@67qJQurGo>{3=LO@M#OGIV?*Pu=<JYaEydj&AA1I1fL}k!Rs&@4F^<NL{j5o4pl&ZOQIV(nnv|yHm3TVk9?5Qa5f4ND%wA~6ZYROBhNcS?+iUFne12ZyJ`RWTSmPGqJbzPTKL>}z9Hn|sR(>fCss?jH5Y?dFV3lGuI!N?QYBZXT^2-i=%MGDB{P*bGb+_YZufI|HbKNpJ*I;wa!S}5-7oj_cEt{iG8WMwq1flL<XH;fM#+eW&j!Ajc_t&i#J)Wp>{UJbTt$DjWKC1rxxF7r{_qlITAsm881S5!mJ_V>^(MoKjkSf?X;6NMD++Ur51R#(AOt3%`AP}kQP>5Q{Smp<3-OFflXj1CKGEK~!bWxCnX!}^G+0cQ&R>S<Ts5FTl1vC(?2Qskx@E~D;NP4Jjv(vSf1|Q8PT@iwqMe1xgI-3bu++tZ4{noMU%Q=jl7>k;W1F49JdAURq=R@iV3`>VY*^W+7m>TnQVa^NourkiDKC?b8U1w@#bbVW8V^cx|il0l~u_+FYuNPl~?n(dm+JfGDGkkT$IOzI0W>~i8z%+2o40~7zLX#$YE`WjT2t08D8SEiJgv(NoNAhH>`bA%zY~B|pq0)lLvT=F$l;8n7rWxSx#`NQ|_vP8`YaBiI_pZ77*jm{k^K}Pia{iV1sGq4o&5p<#BnD?JcY-8w^qD<$Krb+x%|@e{xNJ86apl|SdV<*}`n_FephXJztR1rF4Ev+r-USNmrvm)=qhmanZ|xzQ-38jDNwNe1lm~<3W*t>%Ld&C<HAO64%%I5m(n^<OIjD<tSrjxQQt1JMc)(!4xoh3#aN;1nu)T(^Zr^ive2)Fop1HqJc||dg^>-llr7R|D-czy;R>J@>Zj%$jWFJi8szb%Hq6nZqIRuzon|uG<{kN_>mhh<k=aGqNlx6`C(_?u76a<4uill4T(K+8Lc4XLMe2?Ejwx2+k$jQgbw~JF0hPL-AH)-5n`-rqTic+UIG;i@Af@rgcGQ?_#)eoc>8-6&>wq|QQiAxu5eezx9#jMrdY(x34bLurpV%n^C(^H5}<{=p+!Lv9XhP6ByQitkTvm^4@1FS#9sr`HIi$Z5|nx%CRL(pckmd$3v5SYiXCcZ@z8d(HFN(dJ?509<xtd3kj7n+I(_pBW&U=I#5WYb!k2o_;zG@9r!(Q@;1+&LVM#-yPUDboyzL$XIb>`kDF08MFrXnSb5eCEtp(u2lgd>|Zvz(PLIfQ2~V0S1781m;RA$gChhCWL*^pc(>@G5K^qcYSf37~_ko@uL5F^LQKLU}psRIV_y)_XP`VK>6QAAmRmzZACs8*4I~b1u*DxYPDijv_oGB{}=iEVN<B@PX6+U)B^{UryY#^H2!ilQu`z%UWJ50n>Gs^lhU32(@%?WqKLFTmM`>$?U_vHnN0{pVQqzmTI*8<2M3EX;!@4&jP@)g(IK%YNNmUcs!~+1{U&V?AmOn;MNn^TA{`zQ5fU8{nu?H+Sbqln#o?@cYEjQHf9mxN8=n9MIyJ{&%jhGr7yFjpmIQ<YqJFGYSotlI00f`_!%zSmAQK6s;b1Tl$+9$0BtOGW$<(;x8ZBd?C-8rjqn@pr7}gR2PRMy}X__IjV=b7_&*b_zzzFC;@*|Ix$^Cbodl$bx&_`1Ar<oXN{`yz&eid*V^8fKsB>gSjcSIczPmi7{tXQFE3p7fR3wU05HSs9tzXR0Rj(M%p1Na)OF_dh{Fh<s<38|0LDYTq4-R{f>$ij(gGtkCb`fm}htOg-0?u!F-d+;tKKwP$k_cvzmF+sD0P8?gUCuom?)zL=MQsLEbJ>5UtUv(l9gDXmh;f`FO!3XV!-J$2A(5%J<sJdy6_fd7;+K(7Ux`Erz)#%7k7-W#C91&!|re!!++64UXR5f6V3g#f9|C6@4YF#19N1STQl@&EA*=f^)J@zu#-|jwonVe*8kr783K_wB5DHW@p1X)OXy3S(%hQsKcU-uh|q(wkopN_i>6*%9_QuK1+!jyd?C^Ikow>_O^UI<Kow;Rrn%t<huco9+s<`+1U^vb{hrXM_C0G2T<yJI1&^VJPc#Pp#yj=Bxng#0skF{Ic;8@7h}HqpiDnN116lU@a;>@C(84Zs$*2i%sgyu?JS18S%j?%ZFiylvWJP;l0OT*?W%juwH+`Fy!{`qYYhu@#hBx<WvT#@*FQcZDPKu?nIm6G+4#kBSe?r{H)-8s=i`s{9|RHT#SV*;fy<;#s$BO7;XUI?TP?ZG}j{L`&K|qyacLP_4u+RDWCh@oozvT23p`6s@nkPz#gwkq)aWU_}^)jB%#7TwsbqY9XMP-7fH;i37<&wmnB^6)A{t%|<c?2=^$FkEh*9W1{p%hz-z5iR#1ZA_~xKsL#yRw72zt-6m0~r*WD|wbaiOoKF%s`Z`xFC+l$N7z&A`cngP|x#agrEoz!WBRbt2XnYAqp5!TGAEje~6S*4g{-3TCoLgIq8dl0=jsFb_kt5=OSev92M<{vH_lT?%i&Qn^5b|Ke=jzjy+^`WpCxneNA8a)u2ta57W=VGXOGhv}i*>HNfTV;x1{<OcE=H$d*=q_F@D)}{G^J+rL%H`p54^U@+u1q2hjV%s<GRou6*NnwZtSlzLT_Og`(;+w=(yrosguZgG)^EL8$4Dt7D)m)8kl^w$xe~1!n~ZUFwgqqRK#67ZLzoW#0UkKR0Rt^e<A0+2&Jj@Va!k>Z}6t?PMxuv{FHdaMSi#OO|zP|5=V<oy|Pq#q<E~HbhWz$rGzBd{May)9uI-N_6zI;L(For&uYoA-kRU%dPwk<I*0;$`6;j!@0YO=MVf>|L;`>?hthv;3oYhi$yA)wfM35>qSRD;J3L8~r0|-3aqUct92u08WeHM6DT2!()aeHSo0xg0X?3o{VzZRuW;3t3Wrvf=2FTo7BXJZ{V$wV@ZpP<=6~d^xtxYd&8mR?b+QW#k9{Hva>tMFls<T&Rd-U{;s^F-;tQd?Urbm41|M`nymea~{IW{tl=;Y?B)H+!UCr7?&@?;muau~<L<iT<Pf`G`U@o=dTik2T(q$riavvlZ-7Dyol>s1f(g#`rIJ|nLfa?g2+Qh9&}yK!X1e$VZwX~fU$Y^NwuZ>R9Dl0qg$&bn!4Lf5g^lTNVu+^&bapCLXoZ8&DghZ?-M!vS5_7Cz!q?@$PaCuH%nTAri1$wmiXke4HY0x@=OE<C7cgzu`aL$jD`*k|C&Pn@B`P~Ht!F0eOFSIoLo(>|Xjqnq~wecBUDsiA+-Cpb;AHR{NI_8~r0WRN2gb2CT;K?QDI2W7gcOMfbXcx;P1F0q2meupLlGJLWQWt#Tbw|%_(^DO#2G|5c%iTE~%dq3A_-zNLm-bOUpw}qnYixyJ$T~zzO*&}^&kTRvU3ADFXPbiW=)z^Uwekb6oeO$|q!=g!fEmZ3H#@T#$x;5THhNud6xJ=od&~*%*(Mcg2J(peaeYaT3Y3?-l>-@-&f}?igbWW1xmj^nPQK_3zN39H@mY}tAKslS^YkO;w6=n|(b$jK#^t#PjO}gQS`iJD!D^zRcjS|Ag>Xj!_tqVFtV?DA8`=EVZ%J@iT6EHnyKh?^?FYY)%aDuVxKsWygF;Weg(%+L(xhwyvpSqK7z#=(id(oHD9}=VnhXB4qVgcn~Z6<tlpx1J2y9nT80-3zmFf~H)jvTjkUQIrNCQ!46%oDe;UWpc#<~uWQ6z$H!uPYiALADAHXo`ZSnirS>v+EGwa*q}PZJx&kjKUnCphJLlPCW|P5k|k66cSrM(qa+*l)cZpq7$0~2j)`5&M8<KZ6lF0>3gaX9algpq@PX<z<EeXA4(4m+yF7goU5PJSZ;&d-YjeR2IvA+kU-I(mxK3F%Y+&%<@Nrp&b{Y&Xgp4IkRe@%+^<jAGkT{9_*`L>v>|Syh!xO1$2xsf+J}sKtP&ri$2lml(ZR(BzJd6kgi3NpX*g4s(JBJ*B=mC%|0ux?A@V40gwng$qIJW6G>z9fMj!?rOY4BM6R-dWOJHj$jT%)xdV!!&Oq9!`BzSWbLvKUX7Tv(xQdtibPPf3FxD|>cX2-wAlQ<nq6;Uw7C>p9<z9ll)oP>!H>zIxT4?rAms`8X`fx3G@D(q_x!Vt5$Y8hchpRodH2u-cZJYPS=5FShngS?H<dNF&<p*5gWATX2@8__*S_rm$Pl$YgJV2y9aM<P0S2JJqBnnUe>4$Rr+tEy5`j9D4|))+q2-Y9D`>hD8oX2dBMGsLKkL^WKcSN|k7gbe`RLj&?{Eq}ofYEZJ+1^Ui_^Oe+fVz`DWmc0gvy9!Aa(}J+j^~GZrYPgjhJGPNZ1W9zTDe+Y~_Trz3KwY3Hh(txJ#KCuf*R9cglp^;7kq}~1#06+kpMs9S{Ins1?MSo*#7P4t%wVY?)J4&m+yTjLh4URb)ft3~1Sqp0EMrb8YH6Z`Q;;pYT8&khZH3YSJM)is+}CnY-Br|vfPez<9`j*)TZ%i;hJ+VV1G@L@-)z0HRV3N4%zu^Hdvpw8U>M2m#~<2rAWG2aH4niS{@8Q=|HwAZP1^{Cl>&-mnPAa!lx+|*p>g4UXp&?y0&DWRmB^oU0LX;G(OYTJLKRuH^Q7izm@@p$bRJRw-`H|~;ExyZfPIz*B$w7%lQjqt?>g`qi+2rIwmPJBpeqJYgswpWbB171Fdsl`WSfY&D|Ku%A<ytI_p!+)4KFbTy3=RTJi|8yT`YPaEtwIXEZ~L>L>PF-{H~vBG9(P~IBWl|IRSg71VwGU%!uD-y@r7@fF)lC12&lycbQvs55dj7XpMK70Sob_6*f8io(7y6h*dIY@~BLDtH>>MNcM3+#0RED%&2w`H!Mf~Ist~Y1X>adV-#(cxXCl9m?0Quj8bxfqQXVBN=s%km*cha{J}B1ivsfxaipS%`Zywy+4smMdzZ@T@HrxpjRB%F(+n>F<rxRI#uA%W3#vVK724wC#lbG`RW;Ht*>$09nZw3B$G+HwDUIFp$GVgFtXMnQ^`B?hb#KFkSqqmvW!D@{B;VA@-*19sUgBXPwy@oIdo^m2+3u7Dpc0Cbg&pUe26n}pQdn?>rK3D-TstN)Ziwk`mQ5BNe3@!y)8#~#k_T)cw;^a%=0(}Zq~14^-2#L~BTCy_aRq@Nn){<fI~L1Ios3>-FP2bM3CT4zTWMa@1p??Eq@E=bR9HA&j>0ge^mY!>^Bm{(yZu08-0?!~;!jOl)_NU;@+T&cNcHWwN04OyIn`tIDr=PlB5#B`7{BTj{!m|q>{FAk64wKB{Gys!USb1eQb99w4_ggE3OZE0(YWyr`=h6C>AkZU_J31fYcc|r3;v!f=$FRu>lqMsqPLMg)f2tkTSyParLVM}%(w*G=KFO>z>Wq*HJSlL-jEZ<x!e=*$0EWXTMhh116iqH!l+t`qPasI(KC;xz0b;8$T=`V<&6*3|LB(ranin&+ZM>>SP^cX3>tgZ$|JU^GBIRX0c?cjFEovbhf*u^o>;|<@Sir2H#(6{>2LXrZNYuj`PbcAvxZoPa|Kv9;lBENXm6xngSw1n7$0bG?L=SlWr*a{v^$~4SmXZu_zo}x=Vq7kA}d@%p_O~RiS_<n1Di~<c7aaI5AVrOIHc?R;08h>5d%&JKJa21auC<wxmL?yW)kQ}Y^a{$m-KhFfaRT?D(e59pIMV7TaR!>Ti*Cy4esd^&{ij70t}*@c|f7vSc^wj@ydV{@eC@w`z<)qyq$qooN`<8qpi=_Cwt!~L2QW=X&-jGORD|vRL=>MALJNnl4rIw^cS1awt>$sJs?w8ZXn9kp0Wkp#a5R)D@)qV<ZuhPT9*w7@B>-EEBjOp=4VQmG;rAaH!snFiOsyA!(^WM_I^m6n~GvuqiFXo;0dfH1NuO1w%e@wxuluZi^I8u$+=3v=5!{g1Xr|u%oG>q!D5E*&_+=oFCBcYs}ulM00s-{W(OJ+qXwC6T-o)_%oOM^4H2&at8_esR!bk@qliERcR_Ax>OQKr1jEf%MZ8YAAN&*3?b!J@lO^g^9C5T*d#ifLShb0yx>v>(c8k+;0!D`X^Khhs0Pj9Yt0*4I+Dneyhi;0`Xn<)#FzEHVCrAy{KrDdnkAUp{2+DH_Nf@19=sO1KIC8sQgfy~{2ly4Sel?K0-MT%jF!Q9P0LeM!gD$|4JT++458|Tt^V!VJ+>RRc0l*n4Bg`+_0&#Jyt#(I1b2#R1DKSx*3ByPSWF}(ybXH;J-jrVUHOt1l{+4>)N4Lp*2m!V<OrtOsqpq1<^~fU&01S#ArM@$7mmq|5)#~zw5RjrAq_&Q3{yd@x&!KYs%@2F)UZkFAg-MfnKT_-~t`W?%OQpw;{P(d`t<{KK4+5n!QLJP9NV{VJ#v3G1NAqNgY4G5y2nEl+s<Nm?3e?<B*PYh5a8n$I-Cn=nFDPhfuEUQs%Mmh2q7mt5h4CY^Z_|j)*)ND~Q7biN!YuYrK_6@qv`;U<W{16{5%j3@HJRX=wSBVdK=#T;U~!&^J0q8C-gtucr&wFmU1t@ps#H|ynVs(M%%IGqu1j=#cpal$pgMLM%H7lba=Jg^P3?tf0h|O>28WR((`~1()Af1a18z90mtJz2PLfL#o*XVj3b*TRxD*meKvn|ZhPXoiuG#z<-2fryDB%ySz>-0wEW~m>VazW3ww;p^>6M%))L}0rq7btU5nm7gr%VZNVKy29=h3kDU302tt<wnVPJu9!YXLW)u4mFbG?u!_ay~&AZ?koYm%QCpvGv}g4#4OFd4Rgb89>-LiUI|ypzat-IhcdR%=7<d6+NE1L(PLAa<_k=OM*-$LE9_^0t!4DfFL&TwPz#mKti|uhlL9rR6+5iwuoGna&0+|?_i)$<`usHE(IR$sQiB*T#}f~tl+3!Ag5gRmEb*+Yy?`uc9_waqdkAvD*qoyRK}A4HC+~E9S8z^E`)i^g{5BQw(ZPDkw}@$?L$qP_t2%QPAtFhj+HUiS846Gud8zj{E7jPij2Y$q{=+?wwou#stC^f^Cu+xEKg1{){fbHiBayUEegaNIdq-pPi#CtBHMIFvQS+nzLY-s{lcs7N6_SvL3(aGgm$Zeawjo3rrfVaAd$${u<U2anoKPJZF@#Rx^;Ix5+q;@PNaqNUorh1lm!tysMu8FSAJ`%J5Tq8^mf(KVM!_*e^&76<WxYX8mb6xN10-H5X!LFlP;HrL3-{xjxpjgf}^YwG&s^g*7I{{exA(mOC(-czk;KDg&u*AvEnQ#{)R`LB9D_k@g?$DOe1(It17`Wbvi}q-hXZi(-y=FrA!9W>4xdE`Hvrc*h7t$Dio-CdZ%o&7pg#SsgqWt4Mglj48^{XQj&UvaRqUt6~u>p#XiSPbp=$<@oHZp?v|#VB16UZxEz+K`7nt^4Gu$Hn8|y@FbglFR<(7VIwsceR3Y~b1_v$;Q&9;aG29;<oe2u)9%VY$zt(53wx|R%Uro|s&lEbh)!3R0)t)@0%#)H0mR5m+kw`3}18!lsQTku=oWVMiOC`=wBqVu#nmxPl1cRz;AMm_XT>r`S#EDcIu|~qQLU-w0bW5d&4O_V^@|S+ecmce;uOq)Zr0Pt$Fz9Y3y%b*@L&bM@s}!H&CjD9hU;2h0!pX+1nGd%>SbaGDS;J}tc19P66LiS&om@=u78vo(yZ%Zs8?QUTwq%x<GXTTf(ZM7hBXA=V*k?laK1wFm7}<O6fI3|QU^Tk}ml{y>wZug;10ang0n!LarI4^JFJ&*w1JnRiYMFanr@qQ$(F@1^7}0AW>1&edBX(j-FT>CgeiM$Ng~>>>(lNT8Je4@sN#n<}V;@Q#20QLO1y5q-Uy7$KoO4BaW05%fpQ7Yb#mGgl(Pl6;-U??a7*Mh3WeM8`ORKFG?e>wc0eV~IZ-M~29ztp4YfCCGx3l`}sA)T6UU;1*Dgl4agaF@CFiU`Zo_=0e`w7hPV8IZmwYj{R=e;DQiq4o?hFgerPp}#v6~7+r-ubbAGDfte@mlt5WFFyW3oqdLR{@1yp(P8#mbVz;I@n{>k2sI0jrT+wgCf%RPBr^<Qdh_U1jyJc<y<k>tf$DKW>q*2B>f(J%0&?eX~g1l=`N)(Em3(FIz5A@oE;C(M135}KEMaJ;QE6@WYY4#F5hfWn8m96;o*&i*kr2dP1u>86$Ymi#M)t5-Ja@DB8ys2KyqMU=1%bNk$%p@w31Wt2ifc%&e-k<yP~Be+w8t|-H(2?I<60)^`3mcWTmo`tLDk<bW>_r@KTJB>w-+w9*S3k4*qtut|NTa@L$Iv+Z(w*ZWk52UEXmk*|l8Jhmt&Qjd#I0Ayp3p5X^NYuNe=e_vmwRa@N5d%iExhbDnofx$lVAv7@w<Ebz#CTM8ivkiJ4m<~wby!L9qmLxE{8FF>nEL*_uK{Qq*8_D5b++{K5<T#P^@jy@AaRwoykb-CHVc?1PHe9lM#@6ppo>E-$}8zh>&oGP@5M5lE(2Yo;8P8U<qTMd;;7{YzDuY%6n8b~C4OyVHUWeMY4XaCurkf%uOWbNme1ovFUJgwzoq@Fmr8qv_V+_St7>lPKudn8}qysrDZ)20b)FSY3~PSURDT@IVCUKUFQEQz4&Tf3kKqcQ&+;USVQLlY}_$kF@qR&s@;;fkV_u1FDEE9q6c6(&6rA`H;b(y0Sa#_#g{@LGWmNDWJC&8ZfJ!e<OurooF}Xy?F=-IS%`jm%K2BB<Cxw-o5J4YItrE8%uD(y|_iPm3k$dQ}U%X)DBDW*Dh@qqh1p?w2nqWP(eHvRKSZ?-E%AL*epiYh&WXp_@HXSeG!Ulrwyz&vBDvRvgv<*U1BdCjAk3y>a}0rBeBzV#d*RU4IV0h_t1EQFBYP#D`_7MnxT{0+Sx&aQ!|*jw48j*4U1R(tNz65xf(HizUktEuO5hREKxCN8r=FY6i%yzSiM25FQsb>Zd-v!UT(_cBIHCr6IG(C!pR3Z&9Ww)Z-pXBw9oTQuOg-0qE5R3u(C;n@td8uI!gG76&DI;zihtACn*nZkX<&ni7g5l1-8`mnXCkD8tIM80!Kf^rwJVOt=Lafh7n5O_rn*f?xrJIxTvvM=(4<WG>)+2XJfPfpYA3_~Pn}LFag+GWjEC1g&yG!9f^w7+8?@9v)qfJaCFIXONE7IUy_e8akHuE>4>~DY9$toK4e&Pz(gBHFI=pYxea!0fg{(I&uYh%6=RbV`YOVS3-gc70Qs><itGG_vIAzLf*BBs1Xm#DCxac%<-AK#G-Y#IK3B1*(tau<tp1d5+Niq>q*NjR1m9R?sVkt)kW~=nAb$wZ0hIZPqKHWCpSVZqa{0m_F!qVn6N~d-r$`soXA1XiSE3+Z~wJ_KBkY6;aAjsN$hm1b~GoeHf7Q~@$^`X{eGWbpBp(qX$9R<V4&KIP1iuV$C94j#JTx@JoX^RXB9v!vT<O<$Iq|TE?Dv7x6sAU13yEEF0n@@KrK-iOWTl78uuf8dIOAFkPBgIE@A+xT`}4S?4&xuz|>W1lLAv5+J<A8NEmiOVJ1s~fE@fFSTHxxza&W}mS)QL3N$kuUI8k-0u+Nz+z$&{fGDO<5v-9I;$0NsqQu`qr4GEGWdR!i2<169$~@Dkf?zjtHDkfspF*@_pY_HweXyK`13{3C!D)t~+b&>d#{U!Q;6?!Xu6}S*U{W&3OUuOX%DDk~pWW!(fO5=ZXo{%KQM?h{a)UX8<d)3n7X#nBCUK_YAG+?zp|>}zIIQ?Soh*Ud`fmVjf7Leyv%De8eezS#GS!TAgK~Hc=W;LxMxIenr^R<863S*m_8cf+51QN_eoRDdg`H25by_+0a~SeF62L^XoexpLZ2FiUX~jk_V^PvbK_zoj@p*T-$ZtVX9VFo0f8a;tWgRrw_rm46G3EPi>*3|i$4t$^xySrcy<U=s+nrj#LC*1)c?$4AkD<fPZ$(2ajkL|BQ_q!j)l1-y-<n*@a$r|aNl0S-{-avhA*q|QTG){d6)M;0Be<AmB%j7mmSR|Uz)O9_66K{A*mY9tZbN_}{0*uG^LuGTxb4>>jGBB&Y6T7_K0EpxVC}AS1no;C;W-3+;PiR`t9d9`>o`tm>~tW^^w<F51j*fxbQfgJM8lY?b+ip5*;s95drVoW0lctkY^pP&_|~BH6B;J@8>3Uc3xsU6d&1x^%K~i_-5GBP5J!;m$Pr{605QxcqKar=$H}8JL^!yw9jKZ$W(S{1xa~1i>hBW0lEYbJeVS@2x7$>AV2xFRllaSoz|%dFp)lJS;szrt-5^A3aAy`=dF~$0zJe?jwj&k=wM}h5{(6N)9i++WQ4;{|VSG~agVVxm;d!dA;)+B35JSTNSBpQo?2>r>GSUU@9?IWKb+bPAo+%EfVMbRxd+4q^;v5;Tgj`nAQ;5BH!6swbbWrbaM;R@0==F$g(?!CR!I+8$Yh5&h38QK1VU>4+n!K^t7kUHWgCEiI&l@o63q4KH>K!kEo{DOyP&e@o8KLh$i~#RrB=K8ao9&#I3Ew}%m!w|-EADBxpRLz5cP0JjjqENMGvDw8s9SDfaVKcT8JOtO0g**^6g}rK*(FXhf-sq9c1{`=gqSU(Gj%@|+5N{M9A@+e5h)^Vzr{Px<nzfL+z+$bD{-k%j}lxIair|)!0iK%=p@+(;iCTRCXmP`ztxT8#ZL)67-X8g#}28*vgcz^-${HvX03=_%RNGn&GsPh?UafLY8ymxb(QjDlvd|CuM(0(>Xc`D`a?Tnk?{Hjjdr~E=E#9;q-+AG*A)=I-2!5%S&U-JF9Z7=YB?^YlFd%vVHlppjGISTSXVR*Pt;d9BuWNB>GchBX1LO6^xOTrY72lN%CD1=;LY%~ed%?u-u?>9@{yP(jt7l=0^Y*dZqN(hAgk!*g2X%sCTosK)HU0FM8vaO`<48YmuEQxwQvhb8D4M%dC`;0|3-~)QlaMze#yz8-%<3n-Fhs4Sk*eTgb76*k~ksByO%Quv2e|Y)m7Q6a|>~RCZ_>Ls*BIF@YeKxEf3AW$g_^0t>4va(IynOyYPDO)hRMC#hl29jY;owQ#C}dMojhk02mV7K<k+--@pr%Ck^2edKfF8Kt-@q$=N^%7nJE6w{n&7ZtxY=D_kwZ3Dc)>Q~|9?O(vk&Ld$KE*1z+L>}x}U^6lt?i5IF9yf#}#<#B{7hioMq-G!ABow;!{qIpa+;E+n7RSdi=MxRrxi~uM*b1Mso<I>Q|Txy1S(Ed9kZOu6dR)jx*%7x(?%P5!dElL&slP#yxAl2A<(m_zn!~J*qxCQJse#1cfg*uXv%mX_E`kS@@xcwz28M64Wg+lTD`YOHYg1Z1@Gu@|{JMmmTy~!2Pc{;sc0kA5xa0AZ(J;NYI4_wC6gbNY4|H1|4?N*8PBbp?K7kI@nQwH^la>^Xu#XG_yQV&{pg)u4s8IG*D8$k1~3_<&@tINZpZO{S*5*w8isnpqM{n}==Ddk+GY)R3Pr2!bi*2ASz&s}-~xobYd2U7ic#nTg~(K^mgF9iGQmNRkSgZxUfE#@r!2O0@vGvR4B^1Ymg=$x*`0eKJ1!T9Wcg4}qPInYGhxSA>&vIB8~A8ey=qhyM_>vGEmD6m~gP#DPFMOdA-&B_-B@A&iwkB<-k6k0{>Q}}_*TD0v9qMF0a&vd@vin(Bu#$(4ITYkp_zEPgsm(uexzaXc!Yv{Yv#;=Mc6YmBX@j^%$yTk3-->Mk8_djS?UID&$H)WR~!GaSJg$Z-N)CheNS6GJkNVPb}3<v_kYQR@;S;1R`xs+FWYh%!8p66yt{3QsSjb;h&lzy1Ptk2Otus2JqO7e5qQ8lfni*VKxOQBCH-8AGC*^<XaLAP5R*k#4Hg10C<KAN<*jrXGneJ*fGSk)-8G|8yx<4iEJG4?{Z;lr-$xt_)4?4AN<LIM@r8&GkmbY<O9?F@YQLiOOOLJ0@q<z1z;Vcw0<y}*D8+$q-BxDelz710QY2T|^tl{s-R?;(%!I~s@TfhW3W99Crj40s=B-zw~&`7lkL5}sx?xSv)NIO}*UCfR~h1~{WH+d3kAlw(Z49xbeoH1)hZ@o;>O{bJ9qrG*!q@YB^}G!L-O6QXyTo?&am?=+vIEEA;SI%*ihL@<YDg4Qda&ZX{bzVH-fJvN18P&mPWru>boR0^<cJ&fTyVLFvnenjChC9i_D=<!gB;BIt>If&ND#N>+VJZ@`wllLKs%9><`2v0%bBII+nq9mtQk&rROkR(fJ%|O)t*N&=$bY!JS3!HolBelcYVnJ|#Ap9vEb_x=o(zqK`9AsPyL-f<;ayDA0*hbCIe#~N@y$TMoLP0sV0xNePXRT58w{NxH{mh=KyBN4cVS!t<^&&nk{0;`Z({3Mn!oI?c;Hn7NVbc7Q=7LKxrhi};f!J?NNfAqs1XBW98033b(>z=Sl9Dk+Q~|EwW-ZeeC55}X>T77Ssp>ARGYX5U)V17)Vh$T28z286NwnG18l2vaCUAaWn|PC)kc+o2lX0;F5mJ|2kfj;a33!QT@;dE~NT=_yk|65@IgU+`lHFqaT*h4z;2>R|&Dg2#ch)lWaUO0)C0>=1JAADDjx^j*C@v9QYmlYs$b){od6g91_2E_ZJ8K~_b9Yqrl!l|3rUFPk-fejn4O2Hdub8RUW1!|hve4l_sTL<(e<{fWP;yqqfigcMRWa5iE(WLF`EO~rK-MQ`I@C1>^)}@6AQuP`zOW~D-x|<Cc{TXqD^0{mh!+b#`e#_@BYV0Sc47K}g<cf*+v_LqEVA)SyQK2M2lwHB?#kl%e3E#InQftS-M~DZWfq~I7HR6TrN_pe7N8om6JnM_WM|HE$$}FX3yNX!LPakam~8v!V%k{i5@ZlT9Elf>Fr4yL{s;`|#fk(bHo{i~@qQta1X{zWFwLyPhe^SE$0Hdx+G6x8#D*1@VT@){Y3@jNviISlYz6cXNZ*$ksx|g&P{RdT8#CwTcN#zpbqzHl>6XyZZaJIW<u3q^lxl2+4grSW={9Q&xa344Ds9k%-7Ch@5Xcp3rNSADAmIH=TS{4@Hp@NADG2j~R;Jw1tVgY^YK*b@@9eu;L{|?At2d(tG{$t%!u9MXUcghj(JLeI(2KJHC4j79Qwq&}^@S(0sF=qnE~BIpow&a(Z~0K_uC>>SmwAh$yw}f}N&QMP?NM!5N8?z7X_pxBjb}ilM+irNG_aE!8_!&TOtESz*j+2s?3ctd5LScZ$b;!##Uz3idwn*pE||(yV;!xJb$i4j0_1zT(zQv)nLRAWWiCw;<JSD_wnFz_9YVWU0HTeFlbDJ&(cmZ)Vb)s=G$cY#F*c*FQKRie9XE`$6U2WE&Kmf7Aczq}O6~_&1Xqt^Jk$%-62chm;5|cuHeeEwu{xaPh8Kid6B31-?V!+xfw<xDgKanBAaevRgrhN%_;RD>Qy}(#4kQrlS_)Vc2Yjb681i;qW}_gmmWrYhwz3clAJkb~T3m}Mg9!*(S(k@jnW}v_KA?<QSH|*ZaWj}z6`yJKd1CE<5zMK(V|U!D4<d_34gvaf&DOcQ+*Q#d9PU&npLN?gY0oZI)t*byJ}!45gEr4DV%x$cn%7O(F!NOK9;wybZmZb{^=Ej)z8SmM;9YCJLhT+BvcCEz66Re=fy2Yn-KYT)l^OtSf{>GH=SG+i#N3|6jL74JxJAE`7g@1Up}snXhSoe|g<OjwLY&NtKoWolbg={5MwDmqK07XYLS=fn0jgqwyH1rk3xD&#B2T8}WGa}1UZf0sUc3WE>PK_t#V<3Rvq^*$h$b1fjH<B?s<$&cDt2pYidKm-fggO_POmq_o*^Pw4&bUAQgbV@aCr&KWWH3)zQFHqMrR3e>J92Sgkq7<;7fAVeTUVm1o>3g`q&N9{=B!h6$rL6^Nr^W9fbhCKIm}d12R-KA|h8IzxFhgS3MTrx3;yN24JcU78&dgGLG2#*b!AOpiIj6-m8K_qYLP<u2Bj{X7{+UsC10MC{-+=rQa>RfzE^KPyX_(CSmdKO2`i8F<xTQ0jA~AB^8y6H^3@N-f>GFPwsR6l2Yl9ZjEW{c^hfSe97dsnrPA;sw>HhTCq8tW6#`ONKV;s<9RtC(+pg^=H5wd`cAb~ah!d&5#1_J$-><7vzJWjG=)jx;sOo0;#z|Q7YH{(u&#>96md#It`Gc|ROw_(Z!CP7jvI)dNTTJ%*Ne#^CKI1>Q$wHy`~>KyjX;>9@KvFJEqqn)r6AUe4|noEKnEoaalr1os;!A|vMwdffyGTGU8wx?OUS3k_<%(D3}JR<zduFDqKZ<dxh?pjwy1H3Ui8V#z-d><<QlfXVj`afrUL7)F!{7vDn{NnVwh><$Exv~Mo^#l`PoQwlER_3kMqyF$J;wQ`_B>r`Yt~FcffgW=hU$VvRyjPkSSvV<-v08LK*7A2$aa-OTkZ41W;P0_!}eRaCe5Vqq*f9kZ1IZJHof=kuMy1x2A3zNk8A;%Bu!~vQ{BgYd0aVYEN&2A+it8Et8=7Ub50G@pq;t*X76B87OD>*5vCm@Wj+xYeRDvM6kJW*9S>$TSAQRl|I{~gYn-O@Hj;H<G`Y8?@gz!tf~Ssvzm~T1+6a&*C4T+%e$QeoUU+kdl?*SR$ptgcSji4>ua@7lqCd1+G5y8lC%d8N2qF2|I2Z0nrFu4pI`(Bb>(BOmvV%$m_TF+?1Vv<(%86+>g#uk6_SVwSF&L8Wn+qfWpwoGH?hFtbm!gAsLh!9?kC8aZ<37#%esan@&nQyqr=6Jk}BoE*y@#=aX|szVKW~yh0~naAODjAS-dDmRx~(J_3iqzJQu<d#OrQ?8R_)PnjohJO!rbdiWzVo;!i5V>Sd&0zYCfQA8o{K^t4E1NI69nh&hbkx@uQqO!VNoH~Qy1v+3OM<-vzB3RXTb_7Z}!ZZC*foC$BGy#TlBKe;;s4Ghr&XJyU27D+IC_PK*bIw8xD4`_E<pYT)9Jl4HU3(bx9ayEh1k0Ryc)6zeMU&?s^<GNaAwvPnz4G9ya7@QTj1}QbL2&ar`6~l5;wquT<S2)F;mHwCL?yR?Q6a9Ps8gR8!Xi;K|ka0&g`s+zO3TXeoQd7hUJ;^4c7myc;FICZ|vn|0U%Ed5-qsA*x@RVYXgVqiRTX0MzA+7nm&su&U@fnb(Ro#ZhT!#JCSvG?N)GG;AcBbCPwQR=U<SlUof#EheFhPs|VY?1B&%k&pGEg%Rl>3*%-+T_<6_N+n&CKqPjZgSedva<5E4>;uH@=XKE>aO}S0R8_v97lno&69gcOWbCU?UB2)OM{xnzVDgfjwWKoaUCnmD!wSUTa%iV1Ue+-4tO+Ez2{y+OyM_k&(uC(h3PmprtFRIZrT$>q1weOE^JbN~AE*%(MrLCj0uYSaxLQwKLL`{6-XJzBCmqt9(9npXFZy;&Z8MvNpW9_k0kMHA7sLNrOA8(0c3Thb34^#ZM6j#e%T-M7>=d6NFz;oYz1F#b{L<9yE4Opq^S6?mek%OQJ2yvlU6)TIvtyWC5CG>dfGYA?(zc$hcUQMfYE+#GFH;oXHbZ4>5GqvhD92z|bF8p>()z)P$K?=#p+GV0@0wEjYmnOtZMJAZ9ETwzN`2P1@&)?Lebk0r?)O%IE4>CK`)ETCSm;A{zczE|V*whLR-pt$rA!M4V*T!D}yM3m1F5bSz|-2PgTYtT@8_j+21sX>;FquT1%H;IPJDt%d3EcO9j>GJrnbOv@TjjO__8AL%?1jw;fG_$UYFry=o^q4|K+ba_Zo?MpR1tRJ%_EveI=odyX4G?E#wRM)Trgkf%ojdzz}v74Ye%me|x-;M(X$2>QMq!kx{b6=OGeuqRGE~yeXZJ_T8;)coz%T8zA&6m6r8@i}IHOD?>XRo0TFo3EgHN#)%Y&#9pKvjiGgF#{;e;o2X`4H9UTU&3a+*N=cQe3RO<%H3KTTzHMBk^}wEWsqnPil$FB92I~%WFCj(<pD@z;fwkAn>!UHk9wi(i99!99xK$hE~^+at3_c<ZTDu`MdT+5wV#<_zE@FH?yJH#N<6AC3N{7!yP@mqiPRw!a7qD8t-0-6?}(Ph2012Ypl*H7ru5@wdRDj#T2oK8e;GzY81XwlGkN=pw*`_PC}Ww_c}LUA#1Wj^9k5SSvl|(@{Tuy$7P`G@j>2#Xp@pQJMj7snuU>s6Z&<Y_~o^^axPq-Y+6?(1w@uaCL2U*VA>v;k3n174s~Q!1zQmBojd_X^H=J_l5aKF&A=}$ac{pb1~0(tHnp1CwhOEYB7|uP7l#fyb7_MLNa)8;()Q`q+$WU5ALzS;ZEOhwO-tVf!jIRkCC(tP`-@0_LY@lPTE8jI?~7Ajv10Y3ev5Mez6ao20O9pBP2rE>)G7rHsZPthP~3zP4+j7Bff5oP!I6O$_<ecnvMHc)v83Eu36H{x{XOnTvR+^$up`QA5-Xk~uOGiW+-!sxElUt>1&l{Vb6w%pZdn1_K|AG|vyO>ebD{kgwP1cl^d8wMmt&LLE5BB3!nR1w*I<i<Bi4E`&ZV#D?V`fkF+pB9K#v*p;E_{klX`Wp4g?Dey6V`9K8o}7{KmOR+<EvW>!0k2i5R_l-^qaSV143#R0zZwllMz8(DO0(dD@79U&WrQ3ed=7ta_W8L!}bvf;*y{sMPquiAkNx=}Y9qNuF{<a=l)FPKxRyE}kDzo16%v5lk;)vWe!z^)@zTdafjEk@k@B?H*~R2ed>V-PqtJx-@H(brL20e@tm?Dy>o)JAp(?QAHayPB8}W6s&ik?K=Z=w6D?94C?{jQtSC>weZD{b_%X#%SCc|Q<}A3NqIOEQ!Pr=$!a-eu$I%W>eZ=<>v-=+slhQa$j8Zkjg>80ZlU2`(FsVjQycMajyW(^*?Qu8A^qY%C!#!ssjtUa12xRLsiNd`V|NL+nUXVr!*5BERRCg!-XJVN-+6If65U7F<9q7;?;;coo=~v+|Dl2Ynu7j|o%h-SKzOgQ=H(4ir@hjai0Q$M284+dY`I0l|4(((o==YmF`#)}8jFvog_a`fUH>j*xk3Vo!Z{?cen~1q5&|mNOAY0xpX#1IzKg~IHJkyi@h`O3v$73aa1)B(tmMe^onA~78z#Zp!};YRxS`%u#9nW{%pTxz;2DztnbX;4z;OVXXW?M^ve8fZlb3ce#c+8-w%3!J@tyep)(p}Ck$MV5rMNKT_wC4UVNAG>xBB>@%&*pjpnp{JWPaowK2GV|89JRWdN5Iw?;{PL1L-WeOf(pI0uft)mo!*o9dCUQybwk>t^s|$))dkD9+8LzuJ4*wJ#;ItVqfNr7e>jK?8W!5^{{K!a;)d0xnm&r_$hQIg`*Fg=FmstVtq3fx-i`mr?xXkv_@?QJs4X}id-CM7DV5xWA5plY6_@F@3fzf@e1(#j=xC!{X=sUkIid)DkkDt4s0HxR_;rdD?X+_$|4>Z4*lf%44nj5%(;@qYvB0#BgB>tf|dKehJ`~sU@xn)PUdNZRR|}16Piu)+)lp%>n+z*){ul5MTsAof;_{=$^{V3U%`3SV>@qt%5`%Ul_7J?^c;E`Ko(^FNObj9#sfr=USDfd3aoC>8G1~jb|Q9fee(Pxc1F+ngGY@m3fu7_9dT0W8Uk3Q`4~KkS(a%#=XZWGMm`vyj0>e{yi6q3U!y)A<wG<faWdvb`RTk!989(z_3caVaQ6-trL&5tY{cmk<@xffeQ-UG<o1jYT8qWoVj0qKaJNv|mt1i1K_qWaK*_(n`_qlc!bLp#%G=AWOulQC)#pQUnbP@$0^WqqA-lbIZ>)VeexA<4Sjphr3cg;*W*}(mA|cfod{JAg@T<p~TYJn`nTSjJD)=jL43;l66S4li<>xd5f17hb@Qn=DCkhnFp=1Z0n!*C+PxHfTIr5G$V9zrUuVV!vODpkuzVOsfEF;s&-%B%fCKHNv%QUSZ`u^47hjO4}2~P71GVnTJ_w{n!#i|RMh6P(+dojrVIS@Twqz!df>TXU<iaA>fTaS+&B&zz|gaaty&+hw*&{fNv`YIz1tf-OA%bDfLT(w>fC6{Kw?m1b}=q(;MDtp`KHK1uB$eHD-KbevL02ne<AyjYr>ip!P+rVO}2A;e0BP{|A<mzdSP7NDpVJQ^b1SPH8t`i`|d{xYMQqAX&C+5;a-W(_R(>nWQQ4R4BS5pl=Cse<{KqF$xseH+nlhtMykpP?KKWfNA(8|)H@SZ?JSMpjZ6-pZdQAemy-YS|w@1i2eACEZ+3ez&cNdb?nMO}V0yCgWg6`A;VjL!F*BRFszFV4_kaItL#Zo#pftlKwhPOD=;q}dNgIhbQ8i=&Ee6yEV0eyksU+<AvK`>iWrYSbfYFckoP4pYF!)PXWf9X4_x6UC_Ho2_dQxH=#oN8cfL<oim{nY%{UBpg81QxP{do`EFP5MNz&_ttM$;|!e&{WB#|WNiXY*MckIyn3dX-iHrF8xE5RkH&O&0Cqw?B)I?31DuEZ?{@Un)8*#oq|mUZhWARSE0#n5T^UTNCT7rZeX$j_3>u=mW;Cn7#|bk>(VPNr-i6lB)1`h89zo+fs&<rTEV)yM0kS`HH2!=_9?DtO%XO=#AsnHqee&|Xm=0k)H6ayB0sx4US$Zv;V@U1!rYvIKXz{6js8APDdU8*4-*d#(@eO@B1@*7-tkYT<h4Z6wGb(yT$W<*lzg)w7ljr9b-bk=CDFIRe^PwvpI#UTA((8WN6=Y^vg(P$5Por9u1bT#Wr9@%eXHAcKs0Sa!+enEbV-b#9RguDA7c2V%4;4fC1I5)rBxe$(<Yd1oJn)7T0Xd;rW?aEO20@gOea1P~iR@|T*B>$v^4o<nvtI|e@GgQJ@c8Ml1}w!(C8hZrhu?Jr$t@d*q5faM25^ajzA!U|{WP5^MCdy<!?9{ORcVAGlxpKR62Ix5#9sdqlZpZ=ST*)i$^t5Soj-<7sw8Wd_y3w^5_oL6>#iWL7apf+9X0C8id4S(;i9i&hTf8M8L%`o>Ab9)#ZcGMs?k@u!jQyxae{MR*M7yUP&r^aNQ_vqew?L<-2%AAmv&_bZ3-HeZx;#NZ2wxPW_l?A*qAK!oZRIk5w&Xs%4=8O8MzaRQ+B<_=p#b(mC9=rI?l>;nA6_$qaf0B@Z5V;C<4h6o0aL`1kXm14qrLGLSZ630LVg)egRRtpvFtbQb5KhU2B|402N&LKWEW;A6|;PK~%-vKmf-?msnpj5P%3}XpG_?dO}TLF^LhaJUmvta+V<R@=2&HvW>8Alh$B>I<e_Hf~0etRhD$Q5tu`5e?rqk=>4msDw0b<I;li?mEFMm_C#1q6OD^QZ8oe_Hv>4X3jEudmTm*<eZsdjO$rIYupsoyyb1~hE|Mx8@{aR~Z=!~3iIFNrO+-qJXns!&AX;S4ZaxrTxPlM)3{JV>^*Tp?B-!8_hjx+}6Y+H=Xz!nkD=#2lYH#M`Go}M&^hiKo6H^Tt3_BPLPdE}DE7bAYMNazh?yRwy;+L1kq&ZKYP<@G}?2`BAlYSKH0b=XsxNNt}%U)KUL3TB<ThuD!v|Z{{`Zd8yKYmGqhEhlf!u8-RT}~IVs0WMKQ*dOnangOb5CwpAGC*Q>ZAxqPzR<@H$C~`rpW4}S-C&YlE0|MRI1pYSjhdm)N!}$s+oq=);JT6&DXup3O}iqSh*u1{)iPFK>8Mi}#>JSu@Ub191~YFJnoM5|kfJMP4>`K`nQ3bZb}?hP`eCvAW*?!KkJi>=T|GMo1?Y*g{BPzfwy~Ry48i#DX+oUaAThHZM!z68xH$G9n)on%11curaJ0{H0RTu`3=70&0TSQ3RY8V8Nz^UqCpHdQttTq}weyXKy3j^({2^wv@xc)OtW|D{F(Um&K(X-S(f>fG4UimigUrnH2%k0+u>^QRH3h)+urhjl_KK59rmzbwgc+{}5OFP>a37cf6@XNVs&5AeHEsf&Y+7{Hb#c+1U{cc^1$Nu9%&W1(YA7mPzBOl*BaWI|dcjr<GM$Zy&b>kquDKPQg4T-Nu8+Wcd;}+IdVCTar#0`mA#hNRe_hs??1D`4vclpCC^xTHn;$mc`|<!<!~n7ledt-|K~%L7jIeU430ptL4#T%A_k^rBN&<$&`kZdt+~a9DQy@^Qoo^artR9&K4$#0nl{2uu;oe7H;$JCM`0!4T9|@i2clxd#C-GrE23sfM<Wwd)S;@S7`F?aqOTS0*b;#MV@zadFC0RD4GI@MC5F~Y(f){%yuURzQGnbCa1+s3^_!kaRwXHE)IcHV<t>y92zeMOWuITfID7Du=QI3V3$+*V^C7ojb`%OrA0>p`NL||>C&PE(glP*_V^}sy9*EmqR$zYzOThWKPdb74`Z3mY`%rlZjC!PDW-0CI&m&J%tDa{3Emz*-i@ODbi(6*X(AsOy-+~52~jjPNIkT;KS7)vQOco;KHLB0QWU#l;fXIDl>6PE;S#y7Z+39ysEAko3G<_IOPTQUy>mQd#oeQF_jeTc!woX#3-$QkGk`c#-kP!Ne;RlBq>kX?^G+{^Zcsg{zkh9&??V;3bO**U!aASE_!<2((3vcna6&V?h-JXU3^z6{p!YGcB7n$vX|5JV&vEtOS5?m#Vi;V(b^lqQ|nlZ5*qg$VyhtQzfALyl&P1h3=aR2qWrs*;LdP|??_R?u{o?=4@&qa+q@&$yGo%<fJ}m^Z+C$dJT@`T6Aglh#0;b01_y{LyGof210mj1RlICj_R2TtsD-6dZ;U%DY7L$jBx#>^ph1Ah9r=)0ailL64xHqxh>C+g{7i1?y;jZj4srb2u}BW9E6lGKI+1pnBS?K?F<cZ}Q>+xj}a+W|&>zurX`1xt77cCA7q%si;+z#Ui{jymE<*xix6k`LzR1m*7BnC$z?+Vdy|hq^*yG7B>xB*f|0VJ&ps1JWXSuWFS!B?>y~FhU6&)&VS+68gMR9gzihY3v#nRWpRJl^MS75WQMACEQc_V&RLmL*Nj<bqrCW7-o-=+v8L<Gv96>o%*GpF`+uu2)Ui+wfD9fAuiN)W#|~3^2Cou41%0Qq^y-$40=#xV>~h#GvNvKT&rYJ6`)7YE#Dx&HKUFn=>H74NP;-bP8JdtQDR|$zX?AT3HKy^u6}Y+<1iCmjufyOgx%#a%E@DUbI#?Tt+<-*omAz0TfUXglqy0%*Sp1(_lZMQ<3D~FCl5Q%gvcycm!sCvogN|2K9H>T45uR-{wV@khGE3MW=keY`Dg5KLUTAjIk4jVVJ~7(KG2HrV6h6cA`eQUg^jlOwa?BacQ72?CU^SE74pg!UpKNrx1_jFw@2J5+d6gG@mT8?VSGSl!?mc=5uRU8QLVFJo0K>5izY(Mrdb|r)B6LEpL=oLBNE(HX?*Z_XGm~z*ln7=QZ_VLWo%VYP$kTiL7{K8;+IQhJ+!1V7-t`{P@LM|rlWdpy7kIbW>LFnOo%e?Wm{TxZgpK72q=iT&AgE7lv@=^A1M54#N{^y|Lud@ES~omJu(dW#Wb@$mGSP*B*=v$>WoGorYL!FvG&8|7oN}({dcG|I_|Y&Cw0L|9UQpxFL~=tGNFg(TA;Pp+rp{)KR7(j1b-`2a_Hl(eVgr1NB9P4SC##bVj|luZa;Mu%uZc^9nwk2wIf4abG2jym{JmWCi`l|;u?dc3e@(>lBv^TmS}q&{DR6oX#oaf6#}^|rUVCp8)uI6i%*jrt*FcfzwQW~sxJe?>A|o|&m0#1Qvxd?mE^FN}`vqjBq{xu`E!uk)^EC@fp8C9qf*DWPweh9dwfs6U)d(}?)^g0T4oz26`G0|i$~r_L3yfo|^A8%P`Z2Oprh+dq<7VzLh^@r)Es`#r^q$#yO*Srr<H@*Gry|utpEMV^5jZ{}ZYpPHvP*RNc@{$eNL$PVPu!DAl3PJES_Zu%jIaJB6QhMdu1kR)+Po9>97vT1^~?p$TZeKfAA0bHu9`&?ljs0nFJOeya70@MLV@$_JDg4{)uAvJJ+>JMshX>04j$A8bC(|)VoIockjJBlxGZ&fx1b~oKP{@Ek4QL~MK1qa*bxFn)l1zk{4{civPpwG5eRTJqG*hE=w)WKE{K;|w-U%JL-`_?Id4t0ePY?UTLM*Ut^@|!jXecFcp57Puj!ZFD=^9VV!j?nB}aLI3ZVs$a(`X4ZZDo`@BN&(R|UIbt|+xv;aALEWG*8vetU+`arc{lc|rOaXYET9Ek^p08Vq4^9khj;Wmh)HOpC%;_Cp?_?6`&{So8-VsS>9KL$S+F&BLBZ5A}cTFkYdNEubYs0Oeq8#L$&+Ls;l05DNv1xKQFi)f|c;L)mg0+m4eE`Z&?)ASWS3PQc%OlbPwqj*VEBeYF$WH$NaOAu7d4k&dMrlJQiKKF8w<7g_QoxABs-81FKvTv=8eeuSZ{%+Lyn$~yt$;SMlVI?_mIkuSrpL^a59-)(96MiaG?PmHZZt$l^~sEy6DLTU+O#LY&Xk~K8K9bW?BH0@bUyN*&#(aW?UVpr-(S?V(OI{ZO(6m2hJPqpzTfp8DZhKQzd+<FWB3HL>zauTVF;n#8~X*S_Qb1dis&^uJ><5xlm!{7v48KF4V5I6W0`67}^H%6KF6*h>ZqU~7Pk8S4u6G)BfJW`JTqpMhHVgZ`e+T&uQ*Avib<6(BhVrPXN|LpUOPWkxEW3I0$aX{Dwc{QL%H>R<26}_DT*7oV)cMjthq=Gq=tBU}`&AxD<hd4j@P5=-`k{-8%H0;#oV@1cl1f$KN;p))Mne(IYqKp9lC-{^gCSgSayt`}&>vHyke|yovYP}6sb1s9|z4L+{98kg6{Cbj4CxILf6oMi$3pg)KkFhhLD$~-tvW1#!!L~~NL{(mLVr>t61F+5*TGLLPh|eDSX63*uR`q|thxZ2?;<Mg@h_#|G_Qlgz7zsLLk*?#Y%46+Ft6L}p+rQ{6tU-A<yY2`G5-ebc+eKR9lpzE(j?8YoXF>S&H(++^k*3fm$Yvan0ZC|Ylu17nz(a$`sNdZdVKs6Y73&Yj1BMB@DSlvW5cqzurNv$?P7GPYyvi$@bGB7<G|p0!0aF`l@cK+RYb{8RCNzVH@JMhz7&;Wl#7(ztGvkFhVDQl@t-}2*Me^|4)OF=CW{)MtBbjW{4DWX1iV1rOO057Ua?5(*%(Q+Cl3r+KhwfO!?RpM$O5dtjeo`CXt*lxr`fWS9@KtRwz&7jsGtn`%K3A2`&$`L@arQ<B+X1adlZV~iL>yOl{oobJ>}8)m+>=^e0&ByuVA<<+6n3N67ItTowVpG2SBxE_#|sC<3}N|~A9;fB(r)P4;H^FtF&A|kI@rXoAH!h$?BkGUUuyVwoPjyB241yb<o`pKyCtVPzSb0J3nRUFcMqXXeGSmZ10>~^0Vi0*aG2lxO#5aP2h;NOHS`(^NnDA4aL}~7a(4pcd$~}6T;${wMA&7taMDA2Vxli`llLr}X(CCS4rbyDgLWD8Oeq5)UwPsUu(-6nKGdT(`z`9Zc^SSJ+=4mU>h})gR$g&KNs2s;gVt5?4jqKw)z`C2f~}pZG?Q^+GH>V?%yZ&N2&3w|>_gw7+|?v&B6wN$Id{e^|2Dg18^fDjY$)qJ%>e0#0bZ}40F*w84&4O1#8tcA^kNLDv$1&|%p{Sn0S}!lN39;&C!Tlm48UBRHjb!~%VrSVt^k9;sQGD}IsIC<8>DjSe3Gy57xk0$ho*p`g%Z&%RX6(P&B2^P7)k!*V#64Qkf=WQZ7lqo|KXi;{p5;3en*9)6PpyTq?>he#l{%)Z@5v}t@<J2eIg;-E#;DM8YS-Rv%7A0q#FgxaJR8r(H-S)G4`&=rA+c)Czxb-p^-WWq$A6JHgV_vHIvQ^`OC@jgshS&$LAj7QEr(^&M<F=NUD3Op710k#?ay<^JPCka}KPZJII1YI-r^}N}4VN=Z+Lik!gP9bp2)iW^M6z;v7MK8O3QQ1w4_ZY`n23X%G?BU=$nzF*1BTMu~%LVrS~aF4iTfVl<)7B3ot#r-+G3ylXEJm<v%fjE*CY7Aov4?fkK?b0Q^Cd2iG}j%KezgdB2|F?x=1S3ov)L_{hwjC7;7L%+k@nNhU65n6FLdD-jX0KK5%7w+EVNjA^!3oTEmsQ<Vw+F+T|f88;2A=w7R+-+Z(&0!+lu(oz*W2bcCrOP`-sVXli97Z2%>|{jOxyew8{Z<@LD=~-MY+Y;`wNT2_lt#<-Q;E2qaw+v!2SUA}J%vyYIvkFFsRkeFzP<x8AHAYN<b%Qa$yHD*=k61(Ka=&JK`g@pZji<I0u30fP<9W;GEdp^08w)ReO`g_G?iav{oQviV=rx>4NEW*8VCqzVj=q2DOa#qW%rOvofRV@-W7YZ<(4e^wYyc+uvj6gl28}RrWk6jgrI7U)&-N2nzyKU&CR62T&mMS3?6CnO{*va?a&S4QdwRLgmJ<)n_Hz8lS7#0B`KOY$fnhoN<x7PV!v%0b0NJ%up#ajG(B*JRZp=(p`&OHScEamy=O5A05A&14eC;qS`EO=tzsY%+nSMuPOqAYD|l>|N9}u4f0Rj3Wdf8f?tQTh2<gB<Pcsh_&r(qoqyH$4txXHf20!?aGdil!l7DiqG<pD6yx5pkg{RT*ezN0P2Y%$Kg=`=5uYGVwDu2>M&e|H$9+VaXwb}v)SC^bi=)g6HCB)<r<>E7)2<AJ+Z9Pnq(1CXkLt_Z~EGRkcZU4%w$p!%l$(=x7eaq=WnMFsK4e$&f?SMmizx*qM;ZlEC#eCyI-unU$Za`1BK!m^CevM7UgL0l858Q6NT_)<5ho&&Z6kXy=iF=)+4OQ0Yg;{$FZ!qJ%4QfvIqCGex^#f9~fYP6NagPt(hTGs4Lhj|eoVDR|3tH6rX;jlyVCr0I#VBLlFuqYRxUS_N&hwmRMBsP`bIAq8OsOm@@5!|M$k}Mfdl<A#&v<v$94EhuYC_4`p8AANG3pMlcFb79OM1w|`|W{`hXAxsH1Dt-YX#mt?h<3}j(m!TVw(`&(<fvI?><qQk|Wo%;zHa^F&1cQ!kJmcxFGm@Fp1zhz~5ot3+e>FsLg<^3P&c6S(k=UEY7i%%(vQqGW_P832IpOh{0=*7Mcsqs?H`m+<Zt*J&mpdC62nMk*4|NX*ZCF4VjR)5?&nb+ig;!N8>?=Je@xWm<c8_ve*>TRdc1~!g)smo3M0pp!s{JAaf>97LB^3Icj&aBmJ0YrLj`<tPkeo9~aLE&Jd1mgc!FBZ7E)*v6d%wS5=AyUd8Q)n3jzweSi=PpC3KaCK1JJK7D%+AhKS05+b4QRBSrNHQ|}mlr&?<c9TN*8hmlsk!SBsQMd8NfMu9hrZKqJ0z@JZQow)32q~I}DJP$D(->ao&VectCg(Q;`=h_2v{ajDpWu1SU8v;V&C%8EpOwmscO}fk_(81_R0cuB#em%dP0q=3wvQ~AdIoGmNY*JM)kfxcqb<d?_~fB)<8A0#fI=?U8_sI5Z>u1JW+6@)cDg)yz$@-{^y<gI#ll>!+piKYub%|bNG9g)Q13y-4;cdY+3HG5gc^PW>LS}6$rCisFc7b)e$548Sw=(?C=hyr>(~<>GJn$9URv>`Lb;O8pT5dDgzHabr>#P}IZ^^=-B-=|4)<`86apb-&?Wv-*{Z|?ewgNtpyT7hD9YBQmdUr14V;=9182WFCMSY6a?!Al>N`2=Oa0Aeh*r235{iyWYX5(2qx(1O#H!&5o>T7ExO#c66&%$WmLO1f`Y((_vZ5N?;hnnOBlFz82_lce06qd~JLc;KPeD_cGfWw#@<^xVwblNHmLTI#K88JS&6dbHCM*r>WaijGH4Walqe;%NoRqk#$`VvQU15EjLpCMj3UFYRpm4<mxxy`#V_Jm0(3bImyEP^7zP5vjL0TbNn~NjI3r)*7<jad-S?DOpT+lEH>tOX_XqkNqvA>4ekV(VIybEtikpX`pSY`hy6o4ssodxT^B#kKJQ8_!`Ts(eo0R=hjhcO?^O?~nDFoo<y+((aA3Cksa)grpdt2A7<AD1`*w5T=}W`tpgE!8zo7l;4V@tRSAr+eD6Cjm0-&?|{%Y+9z@LYy@OrAs`(Z|SQuH1*>}s4SslAx3egOhZ{A`iBK|XPwk}OmAK|1L<G^iyd*vl)b`a%q{432>$Gr2$v{Hb>+}}AG;NDxt5Xuoj(|_#s$bx@k50tKnPzBUI+EHk~|pO^PmB^(s;Hgh2yJW(Ivh+E-;3P(3vCDG%Ok-!K$9Cs_Nbv#Y_e_Aqh|)!ck_ZFQ`F!@lv)<lyRZ7keDEg$N2Vg)4p>+j;-H4Tx*`9lukk3)G4^<>XCS%s)yH(G33pMPD=f*3)9!9Eh-n>?K9;X_C$6SV}cWz1a;ley7mC7DmN8Faj>}S1?l7uJv<y1t?0^Vqr1gPh4R<ePz}0c5nP$GEcsEY=(Zp8i(Np&Hq;2~EXjO<X1t|EQAY-#eObi?YOp}8TM}VWXJF`f17YOo*d$l>7w|N!pDFP`i0n3mZfr8Plv;DNzUJDb>ZM&TR^1{~9*5W#3}#IG?A{Sdt74wxw^5hpqG3#<z@mPmRttH1sw_9W8B|b-IJaX1tEYIk%ujLi+_bX4TB;%VtS<0lpax5C>Tv)BNA0exT7z141j1UwSg!H~@OB5mr^dYAamB#DuZ)wG?7cehCtwYOs)jh2$B|1_46!bW6p|Olfi3`O+L+TLC#l|cWy@2MYWHWwSwIS5s06TAK-bR`tr0w&oDjq4LxjaV&xb+p`(shAU#Ye?4$f_FxSw&~c@SV*6OgFSDh_ozd%+8BpmW`m7n{@5laalek)v7|hW2IPs}&!LeP=S~nNG!J)7k^6+%uBu!;<bBtRsL)M-DY2pLQplzml4I>&Lc)*c7Oi9PL9Hj51I^Tj<;9-+ieASJ>3w6J<DN<kF*iU4SluIR;Ovmce_~Dy(FE1ot}Yo<iJxM1-cLG%D4eJD&y35uCq&{ifuDd)_hn43qf)Ts0iH@_iV=m<11&S%9`$08=q}FA4ANE{aI<$PV1kUgH|cylK8%={|i9O2X?iunGILF?iAN{V&`B^?r0TzK?-HtNfkR8*kINt4}#2z5f09|Lz4D4PlzMiydR>(CJI$^$8($6#>!(n$mO|gjhC;Yd*~dUY_NNdE|}Bbrms3vx{z5-bn9ZOsScB)fQGb*P0a%(hz*aDVP!tkM7y5oh3#}H&PqsT%^fE8U<bf0wmIMY?u{laauT+Kt$`n#XK4E{emjniiJt)l538@*Ja8>kU@T8`l5(g6yQGj5az3AAakj!wKDr7gH6oveH86mDRL77tumbOSgE?qN?w*~G5LR+)>*@n-NicEQgyy+?lVfU#`sHX?93EY!ZLy6i7o&=Fo0*(CgsVKYSCMl->B&*PXf76UWd3kW~E1Yq`>W;--7q55#ts3d5)CYseq_wwC8g)saIthC<uHxP0f?|@(DYqCPJpi7Es6S$qk--)mESe*CG)Z?7WZ@GUus^us{FkAzlSis5lr|TEWT8!$Le_n@6(OVxrzPH*Q~FJScREnqZ;J8|%2rf4~ry_o!X0{18%fsp^xT)SlJYv(?$=rA<z*tLq}o@ux68z~(eOB;XwLp6~NLPs7RTPvcA4kPDf^28mnEbdsL_(FG&+X_ANK^WjvbnmUg|Gm;(+++{Bcdd$7cNd=l4C6ESx2aA<ihHh|)cSS~-)#any7PzA31^yW<OF%Po4IkABZxVRSN_o;p%BbTYKMK=95TcBio+^M~%mwI`XOb#O+lr*XP-fTn5GF6XtagzoL=O_=-kYOANcaCt6PfcjW)9lv0M|+#Ly5XJt7U}Kss0fVgxmALk|LX;pw&{=rYj{4H4fG1#1dG@g{UleHw%Mr2Zk>8lU3|pJ#R9dcc6<6r90F}KpAc1F=VuH#*KkK4|=dzcZiQ|s>?#)B=krYuWUkQ{LrB$O(+vqe1%*KXBF=bf{?yOXyDN7$RR~tnCniJUfk+S54+;I`bxU)WVwn)ihniOrw3Vx*p{v9x9{^P2Jegj(_Z=ruDaN#Et_~RsN3umbncIzBH!+yx0Rq;(x@Z4&?H-7`VBt<e_`P6?T7ou!gz@9d!lm@q;3yyT*gq<*txYvlTW(nNR^|D&+?$?cPOdSt0iId6s~;*mz0+{n`oTS^kMZ9<i|#wIe3DNeuVTOVjsNdQa+&rf4DH3Uq0={TV6(ZV?PT&CBUTCUdjy5Z3by!4N@88yv9~x7m)&db(kOnQ$|wgQQK>Ex@@6XnV3SiP`11JpkJ^!Zaz;d)M+!Z#5_at<=`w~?V9{XBC2xmt5FK`1aLB~$SFzc6WP*gSwZ1>4+$P4`jlk5dVInICX%*jqayuUpo4!Z!!cl~JT~)MJ3g?d(Xszx%Pm0y$ssbO!<3u666w`8qBRz>o=SNRR%<RcUO~r>o%#hc#jzE4Ib5sq7y<!~{^QXV>eQhZJIn7mXa$>ooaW39AaE*mqwZ7VHQpC^D;%WajmuzL+rQLoYKHv@Ad{3{a)lN}LTv8~WM0cVYSn$quwPq6XOX1lu+uH0BlRIw`M@IS?g4cziCO%ZtC!;&5>h@3FB_JNRVoyLV&r*#Uy@G^PIxI<df-0Pb9oVr^|2#co^f2&E)={eYghs}oE3TEib#ZOXB-G@TNwWx=_|C1)=a#8=I8@)C=hm!W>Rf^#+7aX!+!KMHccW#a<|aKl2-4>M>T%lRrW!En|`f3mz-^yO3Fym_@qioEUahiW^Jh4xqm(khM`^CFoa72zd;U=GmUvYjL^b!hp`=j3iyUjFtpHeXDSSo(Gs9y4My6pW2HvSQY%Kwhn7=E6={|&`7%JSGPxFeARSZ;3Ac9MMN^=*cYf}k6kMyZxI_Ux*U*ai7fjFVcHpaiR`b2F!9_<Aof?(Y-O?cCp!K)wXd7EO<$UfJA8*uni_liAeA99WrTL~1m{=Et3+hoq{TZ0^$<Pb&WxP+dPBFUksY}SEjbQcB-8SAK<1eD^hm-|SbWJ=#3^eNk5j`Ti#y!*qX=14wS~PTZ)+t?wJ$nQ9cvMJnAh74?-{)Vo`9t!QF7i^QC#ovc(QJ6ozaFQdyD4nM`^HDFvdtXOJBSvMW)*rYS^gv1q675g&4N*ASy!giWv5*Tg`wBFNU>@H6(&dv?AXHt+J6hsLxdC&pQY>fl1y0fru-qSe@R3y9n(Q#XHfD-Yp-1!pvY)B7SQ$ELZl@9EZf(!YoJBquohq|W`7)J9X4_%E{arxMzT;zM3yYt(kmNYXG{6Q&Fb3owMT$}kCcxbjN8i4#NY-w4LPgP0t%LkfhJG{&2uE{0RfmdY|OU%o;gX_b@aa7tcGIhUrb;V&*MO^WR=Y(VB<d>N$QF&G`aH`^iF!4yf%0+>_m2=0B{4Ut_1=)2BH@a2GB^hZV#uQ51e?|-h!_tt}wpw&c)1d?bB&?m>;#TS3(~pmp@;R&IV}|2+ZToV=RwGV9=dZWk&}P!}1OHT<gGD-C+~TFq^g*4Y+3kDVwMaJV$+$G|at&j)r*RDVd46C0mNk&W-YCz(gsTJzDp#*CBtHX^ybXNms7hI{2W<J7R=4Qt?>p(IofZz+{(t%Q8n-^?ITUudzbRFHZ~4c~xcgsM@rTShPYJ{)3vyn6QMY+xZXTG~O2hZomn{r~>$eceP`N<+rKLMjUKvOI47XxS#@Cm`4Ie2%hO_qoA-tld|a<IO<EW*0ZK&OsW!yu`%)!II8!PIEwC?!ne_<FLW;>?&;^<I`AC2j1LS93WqDK@+^2A*a1wy*J$-D>i6(R_7s4nB3-UY$5n;|_taxe2eFWL{pg*?IRAO02fS^VNg%2eBSzx$$fmp0;X_3?RoF1FeBj}`hMcJuW^op_<qi2pdQrJyz_D-B)R^dYZVDZU?BcfZn%w4-fjl*6m~8&323f9(1Gb9YQ{~_BDZWU7;f&JaQejenz6c7zeK{5Un01);I&6X*sxQ!aj)XeVrA7w?o$6*}AIo#Wptb^dLXq3XF3`Df&#mh#|1Z40=(<xX+r@Nl(obEnDIO8g0NCs4ig{?0=K~@BSHzwFN)BY0S<W;-X>@N6)eDBH1_lToXsi8PUI~0!vWn;dH>=3Lm$bwUBI)E`#TTJeSlXMz3IknYckq{9T%)zOBJNE|=LkB|FYp+WUJZpqxFf{MS)NX8>UEOS!^VZ{wh7hze_8&nRZ3YdIkMim;%!&UbCzQ0M~eTcUzapS>U>7V>ISKwTwX3bTDtn7!AC%6>mIDxx#&8wZH2fbg|YRx^WsbJqA!6THpx9N!Je`T(@j-@WubOM_j<E-@Lm!oLmX*;A*E;5!JX9s1vb!eHktpWyq*$*$y6H^O9nk|GK<;D1JY&%CIeQy{$SFa>t-_07=XE%TfzNCY;?|UXnbZ>{!qc<tAr?iwWAC@hxY!Ea6+V|s+rpYPq|$A&E>oVlilI&!tp;BdIMb|yk4>Kc<D5;xQBfhMmfD|(!=<Zdb?MPh@P7@J>ZZoKfjewR(+_iBNwi$sr=AkfdGf3d24BR2m&(W<st%{CXpMTZ)}^nJmb%76Qw6lqE{5~cuB(ad3J}R=)|u^j>+%+tT3_e?nr0>*Y%VT+MWBZfZ9}WX3$>NQ+ymwW35y#Kf-Q>)1oO7j$O;7&w<x&w$Os`+g6aJqBoc-tw}Pldira(Z6L13PHh>`7mr4rhH~&eN1b!IXJQx(aP#Axc}*TxLvEuZc8%KdBeF-pYpj?`uo9=8TFfw;@k4{|HrCTfxy)m1QZI=v$y$;Mg|vfc&d~rmsG-48p}D5cwGvPI(KG7~+XrziHPj<I0f}<tEz<hW+D}O$$Vnsg&Y>AJfrK5~*y^f6m1=cw<mWXrzS&b$!bO;B(G_9q2E^L{>bIO09sr$82UV}sP5#q>)TkM{E2T^+$y7%EL~T`7efM~w0a5`<0YbiG%#KR*M$7DsPbl%Rz0+J&5-sK-<<OCRjE?kvkx-2%O8$GRhcbyzX4Qo(eQ^_0k+OT2$k-BHGNk%xOhU8Nxu!jlA-ixzCWeJ;Z4Z&or1F?2WNc1iu_=baytvT93adq2(~dsmGmqcyy390Xi<bKSy-qEOr}pD~wHEUO9Xb@c@Bz&vLv%7H<J;H6Ogv5S^#$eKTcTU6I8jM5bB}BELRO?yjp2oZ!}J@(p@b%4vh-P`FXNiIbZX)YqK7IvrkZ86iHx%i8&^s!Q}hT|u*w-#(fUw_4OlXt@4>-?o~nKkH*^IWN^*Lbky^Z`s*Wd+slPSxczJd}D?IW*h(|Iddf0H=9_rm1u^|));RSjOFw`$*&;&9U2Q9SR5G`PY0=xklXkdX095|qY3KCFZ0u?4$009ClaNvLk26#|_024NxFdJZj>Jo@y7Jxwn0Q$lU4=K<fg9-_tKn*w#uVEfAU_pQkHn0G~01yZOLQ8<agO-63V1fYzC?ElN-~j<b4@5pK(7^x&5CFpg3P^B*2@^A$SRqQ++I;(wLgt}9jtxz1Nb(1ypmj_#a+Ll|E)$XUm6j@-n)=W;_H2jaNEO#iy{zQ&KqF+V!84=}4j*sCGsCVvQZ*Ex<VefAZq0x1RU-#?k}D=+BqrgJJMb^%;TfC6nmW^|rzn}0%o3jQXgaG!A=EHyN|janMv@uLskQQz>!AlwO^IMV+Kh`<K8z%dT6tAvh)i8PmbG<E_$HUrfe0g29QLDJI_<N(JEWphUd?b7ZQ2K;Mxz>a#`6Fvk>gd=s>?_|coM9Nheb%}fYaH`jI;|s%<w@}E}!O2w|Q9ikcsORRpF1_Ax;}qLlQJ)IVdrUJxIrT<$KTi)o!BdUffK|czLTig=;nH<UtP(5>QZ<^F$k@7%r)58TroXUqYmsXe)~p@mkG>H<|jS8%fD&ue>HW2_kUVoE&KQNLe7bLy;B(_Dw@G<q0_w6PL<`r=ZVwG71N}O66hrC8BC;ADTybiARW7C4I0_B9^Y9$c+4KEg@q%l#a3^t|aFqUYK0>gYj^H5QXf~Mu~e4e-U<BB1y#9?o~94r<&q3G2*!O&K(rt16At^;mYv?IAO(FQF={Dj+7=SbH>aJ5A;eRnO_z;GppxKJ}vtQJxKqF{DZ7IDXI}M(MrTOgq}I&tq>1wQM!Us8@4iSjFM@ULm{87<@)6<lUnkKEvB)hEZl>gDG?qZ)p|1Zd0NGF?A0u0yJPPZ9q1vSDAyCcR4kWrHD^@MP|8FkMdAjDH9?*Sl0{!pH*F9uq-y@jq@Y#5-{g-f^`O!nY34&0%Gh$s<AfyD(`3(7-4bbZru6C@unI}ZpZ1xTUn^57)LA)n3?ayCW=VWk;&d`JY)^9|gvjFJxC|5<;$c+}?UbnwN$s0rsg~J;9>(>~h8Bq$m2ydzlJ0!_dw32FdAemn^v_$0dRi{NPj-YcG7$$?X2wx;YWywEyQ0)Bdu07M(uVj%l3e|(eAAZ_`H+Y<xO>s?wBa=-kw)%Fsb;=0-)@byw`uNp1(h>*>blS$geoO7OW55h)050PmZSHj+xE#kP&k<xClPJiOy)2dk+?OP)V8?4q-)J23(=R!iOAA)QpKWhDVu``opwv9V8{L6f?g&HH#2-o3)<XD#FW_xE2lDX`RY`amm%5npD~X%#Gz76X`NR@-h_<ZOQmRY4ni|hLo*}93B%Je&QdqUwyzUWPFKxxJ)cRuwufeVhmj$T(7X<b`c@&jLRQCkEef5=`ONA<ERjh<dQNy4)T(-4rv+Clhf%%OOpG7e-6B_t<}W#l7O12yjBC6BBcuTg7={YskZ~l(nK7vD0c1glmLHl3$YCKg8pfq48lnJ{vcv!hKtKQ>fGL#$BzY0`{#wlXgZ0i(CV(oz5*rFdUBGSxVvEAW2=}=I)KzjzFVq$xd@jG>Vx%eL5~SW|YJqO*Eb-9pDz0H!d_RqNa|CHm^n54^1CXV~QzpW}Z*{EZD{rAqw+ut!+32CZa?W0koFKi&CzBq`{xu#-DYHWq9+~uY(E<7kPBe@`LrGo5m`HY~fY8j?t0N>D#yQY4iW{NkNyh=??}b(bE_z)8PS)<(-|+o7|J+b8)98Gg*QA`{y2rzO8VZxm#xI&)$2$bd-y_|xIgXunVf<$oMx`wH_qBg!FGvUVth=XYgs2See-%q~FSZWi(k13wiJyAsX&gLw8iV3f%bOx3&x09_Zj&c+k(Mkisvn%k+h{;0SX7C1bwO}pEC$mc@~b_!d!WkEXcy8<(5u}Z$PXof^+n4Ms{Sly3rA!yKM;&=Afz3+=-YaSuVfDIb1DG|3u_njJ6%KnMgokDjiw2X)J0fCI=-0DE&ubo`3vaPYEVKhes7Xz3CA3Hij4zj>(n%a*!@Ebl|)uSG*?=JE8Uk>yEy{JMtE%cVXTD4(c07QC=k|I<)9%;WTKwmQ0BqosTjo_-~P8bxN+ohUD5oSX(ZQz&MxC`SAJgEUlcGT6(3e+AQJz-{CsA_%SO7OUsK4n$q4G2wq#5lTofWM?0!2=mE>I_T_KRTWAZo>(L;VSx;<aCwuGKba=U2++*Z{oQC7NI45pazM&)$J(3FA%N{bjEj(II|O(<|9M1sPZ*`K^iRHH8Ro}ipRBEIOitPtoVz$xW0y(19S9D{Ock05*u<^E63K|g9$+{36+Vkf5m&_h1j(1sgq>2i~IxXkB7mq{s=8&SxLVk3F#$2r;zC_zLx9$jitIMt;D^Pu*(c`4O9;wd!RS*m*7zvXi*+_x-DrLQV3IzJx2*Q{J#FHEmvYbJ_x5ElW>6!cvny?c;;)d9ii_(w_|2~-(EVJJm;kAihxsIG`4L#oURw@&R8NGy7Y6j7o!`0*MX@TM8qO82xr-Oz(vREVDt@oYB#Aa*IL^9MXLIiUmIKx1uUqW28m^}DoeP5zfG^EL;Kw8sh^DqAvB+|2w4hfrL$xA70&0rz-7C4eVL`YRrZCT4Fh+IB-q6wzo}<4}t78c!ucJG&bSyGgTDy@astFJg-E8%HQ_)pWT$LCoV^SS+45(j!u%6E*k-gs=Ea&%mN#C)6+lHVN2v{d%z_RN9~Sc>@^uoHG)3+m~9;izOu@iLKg_v(l!Uv<=n|Pz8a?l;GGZnK+iMQU6y7o>I%XqdmxDKJ<wZ+frEyu`dfU(8v;8<4qKN?XYhE{2?VZ>8(4v=N-w{DeUbbz(2>5ttD5cQARG2SLQnelYhR<knf~@(|aUF6lwemao2u$`fM@DQiG~1!^1ZKs-P0Cn-g$P^3M`cZY7R)xkO+vf$z)UjMwJD_8&bdfB}6`H1Hb7eCwzL9zm*kQk)%;^y+S7{jUv70E+`amZ+7fZ44%F%ctGg1T3OXQZ+IGlYp%>Mk<wa;!>+d+4J>jY#{f4MMi*MnFg*X8y&zZwD3+U5hkjgXM5|Z5EXYNyh^jYrMk&5yp|ZMUgHzmB$s`Igop)03`<>T2iH(T4F(uTv6A3IJ*iNPNEWrjVAnX76kD+zoDhGh3IQLgn$44?*~Agd^u=JjKi2Fdp~0Tr8cy+eAS1x{6mY`p_xiha12_pbsCH1S5=5dVqkXDSAr8Y5W}}I%n{hf`kEDqDoJiyaiRk|Gue?+n-ac0(8R!IQsLCp!Wp%rbPyyWs_w@${%TeTzf1G_^NCCXwMjV@4`97HVZx#$b5E3&v5?=$K%EZTquChQGku*8Icl?aU{gH{<A!&(r(RzRbFqGQ<wze2x3grdI2Ph#zE1^2)jp0g<f7?fe2EBkcLhYg+n^n$lLMGDdHN~Us%wcK3P7(4L$P>`TdVu1HNiRcW&I}f|fat;h@71b8IuOu$ode*vyaByiO18-*ST7J*k}(|wY5?FGa54&*scH{;Kuv}Q97E#zYjj)y!hS!qwq}*f<w9UeM+lizDoFr4MGq6fq&fFCTFHpj8iLoP8Zs*<Q@6yYP0mnlC6O`3AccVMzEC<ItTjzpG3o>YDL^FT`j3z;H+*!Jrii>iemhHm<%8j%*dos6#(opl-eQlGxXQ@YQOB0=GsOZiro`#lczXBdfZlwZC_ZY!0ko3Bvo7$x$G(UAD1H;d3k!%wPHr*Lc>pSD0b8X_I3y|jJDE^ZE5!%|flHC6AL*Tmzmv%#z#2}HNxvP0h<&IuIwGXsSnxb+S$%`@cL&@o@$_H$fTtN)veF3@{P)=0o9kO4Gh4H$I3}NeutTM6`WlP{dCUP2rI4+R&(o&R5*L%!2uJEKBY5XBM5_?wyrsIP9%bTMkJ3I#A{blh!|5XGMkB{`mLVKHp6)?7>ESZ=tRb)5d)3wr>%8~E(kW_9jRkmu@)I^4bMu(kBkYHwFT1;vH#S1;7lRFT3$#U7BR2m^?;ze_#D6uD1#qI-Fs}ZlU-HE6C>uiFOII;4AOqnwwpaIl0aXV;>z3&YY}N}?$d@(TXV}U%yacoEYeFZ81L5-T84*8)@eMb}M`)bl9o%TbNy$h5jZUPK(Xy^b1-fxmy0neWIMw77Ov!6Yo_!-w0&kUWt5u*!2J_l8y|%`7qdH6!*)oWf_rLh6%f$f?zm;_-W5j;4Xfo1)TBi#sQG9aR;3g9Z(KsZJ1$#y<Gy+sSpE#dUC-Y+bxlRS;pi^-8Ua%FTDL{QF8B0{FD@ezVkwDTjgx@ZQ(lb&Zy>sq?4&8uvn2K!KR08bucY^S^BdkOxuew{f<WUwvegP(;2|!vYzy+S`+!NeiFGj6XrzY2SC!0IssUxrElSwd_fk)wovJqzn6O$EkpVTO`!98Xg7t4Z0gFW$u-|*ZVz_g@07+L!Dz8t0VI1rQ3Xs>eCSFDP5&l>6C%N}#)Gx#3$_(Gkf(@Y`8%P7rLOOa#$hPT&f(i|VXpfJ~k+Pfx63r$i=<BvUrp7@>uMc$6@-aAEM7&U%yOV0F&q9OxH9MNuSa7+}D0=2(n%ZwpsyIq|lP%>WWnrhE-0-uiIH!Qrjz-Q4t0cNOBEpnaRq1UuAUKxdh%rWr(t%U-!Sooi_%x1dPU-OzHsOnj|sV3}3V`K0k1l!%Vy_0iwCwSnuc|Ycvr3%d9tq`sj2S)+_D%&x6bR^kZOPmV;pw({TyM-)n!P$<GK{@3S+QQ`wUSCrZ$l&AD>^G_OuyG2Nr&5q`mJSsmY84AU%=hi`40tpaWbgDu(S90F6fQNFfePrd?@h`y+16hbNm;r0F@KQk{_LbSetz^M6R5Zxh}CuGhW45EQA<D`W7wC1?uuL6<Yxa>jgGF8fRooW<8de+xyP65Y2&-7R=z8hNcGC2rcy>C;pjv>1Ybmkg23o2Ncc|!Pcx#<Kc#aj97ZNez9!Z)TolAq>ANtZj4M>xj;a~>rO9_E5zEJoLo$o$PZ{hQRxhSW)HM%m@ZO9tIjKD+YFH|>gB|??6(Ro@E5K=R6tbVVxQ_r*nrwanYrWZi3f<c!gH3mpd$9&M*<L_x$BBtA_5zv0bgla$>~VKxr#+zM89JczThp_*P=Y@w!3dHV=PYavR`Ny`GC0b)NMvlU2+b9;_(hLvOa%=2yl7_713`TZ&Wt(g@)EDjO7DqUUiIeQYl_9&aC&@BRY>IprNp5#%N00>iXF9{E4;`(GlZIbtUE)_<H$P*8X5=L*6F3n20kt25HMNt;<@}bz~bnNE}1Xb<j41m+-2b8&rImf%L@SLI|FmHDgdHYxd$&Ln4Hs<brUr?Wz=E~iy(>vu1ObGnn-50J`4Sd30+<K0^%R}(!3o>z?i{GNeC*O{u6@4Oi%W~`ow0B>RNVe(*d&dnKPqmRUjV$vSEZ`C^|stUkWV4;+BDu1_qT|uI%u|6i^%1r<*q8QlF2(-eIA5P&u=489ox1q<IjIT3OZZ+Sqq$gkz(;M2IWA5&eR5EsJd%HFuw@@GVWKZtGX2=$b;=nBgsKAUVyL>5pBSUcDI$42otch%yd{uVBSxtc&0hmjL!AQiW8Cl{zW7!M6p8VPo9ZZ+ZP+`4vL?^#D4F6N0o>J1WHcoAg!o4z;qdTjEce9S30APRc@Wj5D?!=M3GuT}Y(3efPSoPq?&gsnfjMlAJZ0^NG)DJhuQTCg?RqqU*AS=TP&i*f+t_NR6IWxb4gSp`yVe{2sNU%5d3K`ZK&?96MJzt6Ism#`;w`;W<Eak}<x?2t;Gnf{NRz3U6GOYgEQ>0R*8T8-O&fq9l(775(ojPjWP_o~Z97x25l>>LVuHJK?l-$myyWB@%_4Z!W09x8P?{f=OkQ@*E<kg;7>O1XU6t)~lO=U_3pvy!R{$c|L3w1&P}=J1#XM{3xDoi^Q}G_ls3?bEEY{?z&v9dd1aWfKfpEKP?*Bjs-yPJk}9{wB69h9_&D*B2q;VORumV0ZB1CA0OLPJ*i$s9+t`za5rn`Cn+_seK348K$55V67iZ22qo6mwx;5k{R}99N!kYz2R+9fC}1O#^lwor2qb4FSVv=n<vA(QDT#MY6Zg`@g$>SwbyMI-!$w3moTM!slsj44&J(nQzlNKac(bg+yJ(>Okn3Rq78PDwU$my^vnr0IpZkt}+Z2m>XH<{&m>wf-Y(oOb|GheRllGDs;xX~(?R13yQ!#Wtdq#`+aMBgen(Gwm#Kj1<wh)3AhJJDdd=}LXO(5b|+ZB-6_dFSypw*LnR?>|zUrVOVZf{k18WP?rTX7{z84^gVoevOI=)1K~y%U~+n+<v5A7UeAEt5FyHC}PtPW~;z{|t>-Uwb{pM%^vK62}rZy?e?SE*agZi<Y-Z4gV*`J;lbDH{7i*);$k2Vz|U8hx;<K-&`R%QpFuU2;MU-;({YkB%M+F%fixDO}`(?UAAavxS#o2Y_CQw0D)(GwRA!P5<amb<j%1pt<jYjCgE~*^oecM5RF-w;ITLqWRs=>Wlx@cyoFyU++D`B42VQ{S>O6Q05Oi3cuB22s8S^2iZJoln>E(hqja$Qz{tnLIUm84t^KbY3U`%ZgWrp+Rd<(tmL0LJBu*5wweq-RBB|F*V3v|ejZ~*v!%Ca@DB>nTGZR72ZUKOXP|J43wG>ipwxlYjwrLBr4a^97y-Tr>w$in$t^IdwsABI&Vqu<YxIplbmk;3Zr)Z7nb?GbsPPnLg!KSw-$^hB-tDJVE`k~zw%#q2KHvni}$XaU?lzYKdVJ*anG1DeO+c?^`dI>uM6$FILrawhnDq+*VQmUqaowju@I1=-G(A4%2Q~LPH==M0CwsXHa38S@{OLY>r+P0dsuW$#bZOQN`p)gv@x+7++@p3UfbLQ^*Ma@pDvov}cL~p{hYewvgu-kT8!c=4YAHL)xDiLwOerik~eE)~6hwNwgL5I7&r=IaaA7q67fXTuuj+5;W%KjsZIcY(A&I+Fgd?ps1C*}0d71vI|CJ|y+elP885bW30eEC$?4qVC8qxMG1HO`XA{z|i({Py5Z5Joo&ST^XO8A`LEcZ3jke%TK{x@nsp%uz+rG;dSjM_hv?q82n2o>LEOt$WeCHuHTIQ!UQ+sY@x=B1S5IjK!xJBR3yAr4mok9s3c@)w8BYRpYT`D0&X5HV@<6DysNjfe&}ACqsqExTK!PhvQDow3e?bxkpKXqb}QET4s3QZh`YpBJ>osFFpA{IPg}&ovxck(zT(x1*P*8c5RVBA0!^kf|bO2Y=08bRi31fpXkl<sFbpV5%Wxh!e5qub0sGv3azTE7pi`};}iR_g?dGhDVE-d#81DV`V%SMj+8K%P%Ufnu)zO^-u$h<pe7$B+ovgPMUjQ+1+c@Vz(!l5S`q>2M-U}c6-e;f@BfsHQ2->Ys%ZbB38W6p1fVPd=uvvsHf<JWEbQ&UJVVdRrhH$y+cBkzEVV`yzoO#Fnf9!Bf!*MpY$7+nQiy=8f?0OG3hRnnDigcyoo^4p!v-(SfZLmJt9ze#gRm%;RM<g%l-^LVg3en?Kzszbrf7(nliv<`&VtE*8~E&Si$f+VQP9^#ZKd*dIV+gA76bFa@yV>lvf}g&nvuAf-R&GQiFN0591xpwpo<scsy+-Q-d78m@JsXY!#s`Q{y0f(s|@#osx;_qZDAEpDa(P9iQN@HRF4A=SN#JJ#j+TIW{XM(>;ZCrFhXibi@4zW8v94|rHFT3ONIJ&z}pE-5so27*xv*#pij*+)4x%e$H)DI-Ym;qSx6xnpu{Rm66fSf6-0+!=p#Y4O#%7on1w?GB=-1IMmc#OjpW@)YKJj;TWp1`9}2j+^n7(;bwCM<l_jv3&4Qp6D9PLhAdQ(Cg%)IEAdmjiJOYHixiw-Qqj3qXNld0IC-8y2@bM0LKvDn+-aenH2}Uef+ydDraY~}0md9R{Y@aRx>ZU}WV1U2vp*2A<?@wv6g%Qk7WO)rG+tLhw___ljKiP0@#CN5N?G$o@MAkD!JNE5X16XZ3yErQlzCorrF--*GbXQG?td|h|ouxa3R5b5J9NO@(JW<A3&ynnc02)`7Hdn|tzA{}@lCA=4g;1JUw8m(OjLW5|6+&zaJb7IFniitNkEx&puCpRLxrKqZWLO)pH@V}23xe-)m0{k^y19)tx#|L+7Cp&+2V(xFkbnykCXKWH*}MLb!KibJ!YmglF{n}3Oqk<6zsy?ZAH@2??Q6Vr))=tc^P9aAMN$oI9l+t&PkfXJj{(AfsWNnmbEAdgBD@p$xu>?nv?xgNAipGNP7V>?ar}ob!w-kCA0=dQ+NC3(b~sG<KQ;?UfF_p6k06sI`V5-H0+b7~QLr1pmEDO-R`#}*jY|o=0QAvuR}Lwxhi>wLdeJH~c9xUd4@s#&-||k1oS5ORx0}kvv04A)GPvD`Wq-oY8ryZ4@@7{(;KYJwU?MsdrpFUoa{wD|-IMVox|Tz|=L}xZ%DEO>z}2EqE4#2Pmy(0*@IlzZEsQ$rn31B}ypI90r><&+hTCx*v8}t2>9y<ZbK6wLNiS-ueldbzw8<H_cmA$L9K1jDVp4LYr5tGLs{c-RgC-x?F2`^YN^~}%AVcNEACMdYOo9L_ejE<s0N?=K0CVX$M4q%}+bzOhCW@<Vd$I2vArqWpY_Nl6<@#d$x@B(Pq#3CdMIxHcBI2Ygs#Fn4q^K)b*fA-QyFOD?pN+^pZP#cO6`Gk8N1+$T7sw^;MH|*{hWxojWV*bd8i}^e6z7pm63!fjB*ZM4Dv#yB*xy!P61|>{M?8Gjjy)}8sY8AoPw7Al*&W(UAuhF*`HM(OH;KY4Pv<68ym+dzu#7YZ;d?-7@5pS*HH9=Jd`%G~Y-i_i`dL^1B}nM?vWqOUA!c#fUm0(MEAa>0Vcw|^)ig71*+jce#WDr**Qus_vOQ89`M}W>H+DtHnVz-HW``8#zUoTzIYHszI44GgM6Y=_tRJrtqH9$`SvOUoLsf^<qTc1yZ`1U!PD@svht>3uMmb8vJ7x9Jfl*!O6ZxRlOc|OXQbgoMbLBH(KO0f-4xHMDNUg|Zly7KQohpwW3tgUx8FA8=9v;W#G8QCahTDrlB+|>2g|zdf%SK$JNEJg!)6IGcSD7{w{i>(rla+7D)XBK?k!V#Ct|tnPV?@{}x;eGZsbA|C@1Fckx#f{eQN^buOdChI8Oa{>$LU&yluRXTh}+LlPmf4Xwfefeev+!kDV<3Eo<=mbY34;q<er)s9TyI@X>^$;ubGC%BpP2TW-+_<4$br`nvpR@MJ7`YyGr%)<OvQX&dycVtvn{u6D?{oIl3uJrgV>6GeW);g)Bzg*A&xM=QCtgsh6)*L?x2Q^T?#M?2bWIp3FTNp=HP#nUFdkD#fLeX|>&uSVl38D%ayM!xl}+-g#82G*365sgiK)naXP}kMT2N59^o*jYhd2>rBT9g=_{*tC!BNE>XL#&m1vdv5Z7iop?s7>``Zm4L{uiH<e6eap@cM&a|dM{YH#cg#XyEJ~)*0A|HP&&oJn;s_@f?D?aYKsYi;ID&h$l#Z!T*X698tMpU%@<*HIeEGIH!r{yDKOkys^Ss7(XYeu5oC}qx+#QD|v*Hdx)BA?x(x<4#UxLsFQSh&v2b?82GnR<y7ndFzM%1OS8;Tkd)DO$@>n;I!r;#C{OVM3M%+Zx7+NVQGs4F|gF<WuXZ#rUNS$#CBKbc#Z>A_=auQ+bVUrsh*p7t13tJe7UFu!T_%nKAWKwG?xHL{x8$J7c2QhAEQJ*p<Unkz|GgtRse_xgT?d2_QfWBt$_;9LSoQqz9p0`Qt=X|G6$o=FcwVYC*SIQsLSQR@E{Xyz-c`@@P3B&c?svnVcl2EWSZ1#TqwCkhqy5$Ybe5rg$^JL9m6~?H96xD!_Aym9!H~hJ>&V&HbBD4OU0+-lkOU^Xjj8gI+K?cRd{6l~R+S5uMZqdd=Ns6gDN5aqG#z0Mb{VizAD?PcyqOro$E<-tWY1a`A8{85AF$R|<sDQRjGym`mvZyp6U(!!n%^T_QB3sbKUcUaAAiL#M6bp*GY~%WJ14j1e0yoEaGrhshvS$){b4<`$%=P$EJx>E9+R-rpKCEEWNF8qNf@DI4<R!vy?Ci@O~EE9Kvl;E@0hQDn<>nEnG?*Y@LBs2l|uRx7&OFtvA(c_Co!90rgM|5s1PaRZH`ln`sD(@|2)G+H+TNkbRXe<DVbM#~g)P@1NDA!b*MXi?ggg!PZq8SDBsoo>*TMRKi;z22V$^+k_epUf4&C<n%$OXz5YBPIb{7a2O2fPxbx{mWKKYA@~KO6Tatt2}(G32E4Wt#mvJ^EVSm(d58R)ZqsCZaZoOW6qm$$e7dvhJs}nlDuc9>N|b;2pW;G;_`a7su7Gbw@&$O@V|%yDbFDXdw`5W>?GrK6>zcUR(tj!uBazY?n5=oxy2vFnaP!8HR9__MUj;st<!<DwVJ@VN3Cl)>4^m*wIAlK12+s+jpiRCIw;<w*8)xd>|JQ3<5R}}KrDIxy<19C!WrdPQ#;dbf7`)n_ov9CNXyQRZpIbjt4+P>rE(kEe4J0dycC~HK?hm}a&ps*qRA(X6n1%Yu=~@SUJ$Yk9ii*YC$}3xpl*9tR9FALs19N>(&-EAR(KYd%%eYfN?gebJlE9q2l|O9Z5P!;R;v_NkT$k-{WN5wMJ*U=DDw^+*!Z|l>Imb!KXZ`deNHB6J$e4ATn^PxzAJ>XnDUc4p@9X?$4K7sDw9wcf7Z~$vBGyB#VTaPS2ggzqjzzmWO@KZLZU&3YP=GrS*(BL1=P|}8J{BUSTT?>*`Gp;Me_n2#Fohn0yxDQ6%2(O{*oETPEty~GZIv8Evq6hbmeW4t1+_uLZip5&Ql{3bV(8MbCPz^=#H~>PQf|^d+b#Nd$NOS9Nj4~fb4?K=xkNc*`KKZ$QG0`DXc2*n<Yb!Fx{s|E%p&5AkEF-r_67~G7KF6tVW^<R5EiAHzf&>UvHh|?1E-!2GCfKQ4N6HK$E%9xNv@kHId@%gYz~wzP;K=FXCOl7VwccPBwslJaLn}8X>rQ>Kkb-rzhrc3!sAUoA|VvWy0l@Z%gJv@y)3K19-iaKyX47b41QVVWtxtjltVtwH+W|RIsLF05&n{8BTn*+h)&vC+jc;Kx6l7w66$Wf=7}dj7gG68q`7_vFKm#t)&DX&jT9DH}%c`U3x_&c@e2RxK>~5C<~6i64~JW7E_61RkHp}3hS4~5nPhc@q=LKF*`}%kjlL%DOZp%O*g#cLpyp?v+58p^(O@l@qOi%@+8aHWst)Q>?AVj$21WG7Qk+zm#mX3o*Q~4mJIv1WS5nlWeUq6fcXSn0ac~>^;kS_OMi}KlbXy6Ab6gZ1xEC7GScl^)o{R75I`h)u{ZCKlEA7%+O2r{%_0__(JL{G{6MwBMH;2xVj>3yTZ>}QWbjwg2sy!)aL;H2jppMQR8kBRwFDZpp>A`U^aWjCMKlx|+ajKPuses)^dAOj14uWj{RKHK7XQ;BT`0Hy`0qUhc3T^Zg`q8jL%S=4Gz<u1r*?ZDzYRx~uJ%Ht;FF^T{_Ym#X~^9lr>ZkHN+y7;5CAEm31w`Sw1`7S<ha)94JbibUWh|Nmcq0!@r!j8f&%K*C5Q_XKxzZ7dJbfet2ETRD62y1SbW_oV-yC5R}BQ}^;XLjiHR&oja`}ucZCtcm0ZHw_Vj?!ME|G;pBN?cF$#dY-HZ$-5P&8s@Ltdc2W^VJAD&jWr6kf-Jfg*CRAy{#rTQi@nVLXRhQa-qZ03m9dFZTBkk?Y@TCKg|RAykmeAYuKfDf?2)RTg$-VgZ4E0e-H2W2(!4$A2J={y&~qrk)Hmx<mR<){Wr7G42asTaMtg(%4<7h&=EXj=sgfKfb+&<rGj>XR2@+nFtW&T?-vnrIeVm9Lg{pbl$B2W?in_rI@3^Huao5<k0gq5%ok6bOXN%rkfUdJ&TB0mYkkl-5A>euRat4G?7gR&=bir&fEKUNpl1TD`g)2NllU<1-O;A_5L-)=rsQkZ!-A!huci2}l<QwkKvN5;S8ItlQTH%Dc1}XoeT*IlCtGlLitN3`<Q7T_v*cu$?1EJpp$K%co7eTUEpjFP0xz-v-;bG$kMG5*y6fTMYd6{yjLsUOh4x!5bQ{)d)xeOj3m`MGaBn_yvf06IHjAUe&BKjLSG*09lT#*jZ)JAZC!rXb*a-29R%DQw3vpBQApxTi?HZ#Q*iGjN`k)KR#y;gLJ=fy1^Bvwu8ji|0wLV4d1#se6M-9pR42!U}coUl6cR1sJ%dsgoxs4IQzPMv*~)u<y}^W21`KVpVrMRa2Z=uhm&i`Bm*#_rk*Q|ipI|$+H#|7hDwn0ym7R2dqU?ocJJuZE#1KnAB&cvFP*a_G(9c=rY<nzv}-2Id(d5W02M#|dEZhB@X~r3?jdaH5Hl4hgN6huOn~{RA^Q02t2x#83%X75;T1%V1+zfSQ_eyaU$$<OYc!{zCul?K{-OhxNq9%)P7a>PPIDZ;8l2;oGg6_5gt>t;YZGu|<-wJu#-@<CONMgC7$9HTRCyQ~dy>%u<la2)hK~n}+6-v{hV45Bwh~56T{;8ft>P;3b`~p0eflVUb+%w3?_P)Xfdx3HyVUZ#w#QXX*YBa`D@o2H+G}w=!br_n!moAIP&~odck&&`?Glxk5~*$)z{Y#q=oAV04^V!$WTM&VQ10_O>l?6?@TCLKPV@yMJLQ}{uh>eQqvrHe1Xic?UZO7dc4E3ThNW}fq#REL={K(f8#n8}MfxoB0d4^u05NmvBI$$RhZ+hE(*P#Kjn5q{K(1A=G^x!-j$h}(#wB}Bpnr<9$kR@JoH&AN{V`P=5`^hg`4vjf#<#4E^FsFK%fp>d{!wc*Fgd4!n<F9;01Rgc(?*L|KUx2xOd~<$8)AO=ge?L$DoE-SqkOJGpYWXGqsfIn^=iJa6Vm>!)&$`~gYXAo4O=P4Rm^St8qesKrT#Na6O5k@Lrp85>dPdeM0{%6ObB^V_KmH5U>QKauvUBUYBbW0eg&yYUrlUFYXnryIF7Q534%KzQIPf~d#;C8s-5Y1F;VhmQ%YzaU67v`_(E66&9Eo>Pr<x*zL9-UiAcy<t#JY>#3nms6M}c%(a@X+VodFbG1<f=1GdC0{Gqn~I$}aaphMw|R7n&x@27SrIHxl`qZ+35o+pPJ{QZELX&dFd(3xf};Jw__)>oG$I(apo0K%m%CX3sxC~IO)eu(C*9=u88u*fEBV54A;t`<`<c+YPpl!Sh$&qb<7T=wuSCbh)l!OZmU;<$3K>NrM|NqgEq4NLKJ2u5~xkb6NAn&U2k>0IjC+*ABghgJYk6i~{G%`Z=Db1vl<vcF=w#S2%6;IIN*8DQ~0Eb2qkcYpJYLyo>gUx}{0SFR2nxUt+b#59aPlGLRjx$_<*bJ^YT7jsa1h5K$AWFiN%TCwK^vrxnTc*=7b^H$#gfyNAo`BlhQ4_0XM3#K|7UkN4i-ywTR9`L`@u>wt2OTc!$x--(PZT_%YyagmjF1iPrC<w!;2*UGLT?K(VzMfUKsUbh=osdy5V}sZ@0_;JCs~YO-*y$d8U_Y28v}oY9#0cG-Q~@Mai;JSnm_P(X4{8XH+U4MoApR@glVO|1IS9)H_mkDI)XAm+J%uM-7s!xI9gnH%@X}+(W!SH(wnMK2(Jk<R{QglZG~A@LGAEL|&;9(WL2-Pd3RO(nJ^(0Vjg~%(mq~D{)Po|uhn9?Ub0{(^`b#!t@HA1sjuzRCe#jzDcftBza+8>OVgmrPHKlqtmZgo+vwJzJ9?H?BCm^xV)UC%ZiN}sKRP@WM4IJ4qp}P6m<vSQ9P0DL&@z-aQEynVgLAU?Mis``ASX%7dt@7PPDsCI!t{S9VZ9G+%6bkl(uORYIoD}kofES$haak+Y_5GykixusWp}$LADVBHg27tAQyb6|PZ?ABFB@1o=%$)<uBY87K;7*394e<7FpSd7`G?S!0;&{hs6JHC}<y%{awuT~54Nt0?p@bhdMe|bysN%doPGs*)G9_Q`M1-!8`oIkHA&l?>>;fbMJp*y>FX=VE?^_lr?l<@Uy0?4J%QjAZ(b4&H{aiyhJj91g)oaepZ#(Ib*(FqYDqr3EcNaQ1Eh<qi>`?gHHFga9-tjqy?*E``+Pd;}tG<TH_>LXyr-6a6EH9`U9xP~hh@gN9gog<bpV4GaH$86@tc*n1=34*f0J-32MzwlD)>26;(sh5^)zyyQ`7vMMP(Iv!`QB@{@%cxG`0f-I8x(7;OH+g|whZ4G{O57KW53>B{@#PlJ<IQsJThz6jJNI#cO7=eb{7{e<WFSyu;DUGe*9kFzSs3_-Su3%<xW59+HgiZ&}cN8s8WwFI}sV~j%~(9-?Kyu#)5{HHVeX#3YK>goR;7)3KvLoqmM>mSjyMpevHuJ$F^@{^qrIb$<p!5@e8*|iZQZFD^o#_olAZWUppjIMPK-!cduin&p}Yju9qo&FS?Gf7sP|?9=q8hE>??ZAQ1sA-)3(1Zy$V){<h*+EZji~0QoQu{hc<S*t&Dh=N-|<vT%5}$?TZUBk~)o(oi$Q)GRrt#v!7ruT2r(Zti-)$j^}%GJMC*U9MYZciqoHKmY)F?t4Whcirl4QRMb-<wwM_(8|IRq1C!X7oJvzv@RZ3q_Nc8wpu=Kk~?N~w~JlxIK1^f>ub6A*EOCtO7YB%CGVJ2-LEBDZq?V@FwO>Qn2p2{h4E6JPc|3}k+iZw9~&lv^_$W#|8ZT**Z1nLpR;QPiUEOvfl<NAx>?drpbChik9|HVT<{J)k1YWK4@g`npL;2xLY#ZgK^I?gj1p7=^r@hrCMppcTvotHAt^ZVDo?R&WK-s72t-}g;gI;?wyLUtC;&pCzkDa(Z^O6J$^CBc_XlCSg#EmwKk3+gqx<H#@!MCngpQ;9CnY!kGr!B|<ijV|+do2f2md)k{4q!A@4^50{+p$LKk1VDN&bKNBENG#*$?4E>G9ut{{9G^UyRRjzl5^e!F}zp8xkyO7mh|TQ|0k!mC;NZjxLQv!zP@JB*QG|zFBFs%49UMG_;dp4d&#DVxf{ziey!rN;eW8o*wQbo6o9#7Q^&W3JK^#>1-gO+k8UE8Q~xzegvtL-PoZfR7Qo2*CY??yp~ij&&6}wYG!Ef+S`8+AM{%X>)_j$bzza6P&`2o2*zTw*+c<YEBc)Zfm9V>Jmicftgh=@V-9{xQ#9W*XWe{*S`jf$PMuqbF$|=Qj3W#r6JtS{qB$!_d{*RG4~d`<2M7j~rPHA-nxQdaW6?KBd+CE?r^Sh+p4j>(@ur+;HO-tGi_t1*^G4^!h1E>~aa9u4M+pP013;n&0v;+TK;=L$z|f%Lovyg^fjXd2Rt5@aold9o=yae7(Xb-S^^_@#xu`}-M3BYf;zHM2>$SSHOQYzbP_x1(0eYbhn{QErgG7V@Kr~b+r4>xhFUN!j2i^c7sa@~(cyE`)P!>)!vD(ue-C0rcm^dg%K!Ze-d2HjEVX;%lQr%C*REe44)^^<98|1-?-oJy((lxJV{b%UyII@T;BrLe$Hk6{yBjes~t01akXM^r|Iy%$S9jjHW@~Yq(HD?8L4!~_RN<zY#{?IwbCD|QZnC9l_?(bh^)aWl)zgy#5=$>=z?jL;ZJTk}lE&FBUmg^+s*Rkb8_s_kB+a5o@=Wm(KrO5woeeQaDIrN4eecS!xIP*J}7DONr05a>oe&6k)lg$o+v1vR0ZSPw7BV4eGRz?L6+xKlRT-JAXl6xU+jzB?v$L?hpw<Y9f*Os5;bx!U^2p|88^2zt;&Jwoy)7<VKZ1O$m<kQavJ9N%T*Ap;+K>i!X-HrS5MF$BKjcAXM+o#edx_LW<y#7_I(^*wj(HO_1BXwFvXK`byWkkL~DP!V!J4fdW>hpbl@n(i%gadJ+#0>g4x8JG{>XW+N4?b_V7F+I6osCClqpgLmZM?3q4oTBMVlCIWi+0VD9T#j}L>=DU@WQm3DTtI|_jBF!;zBtR2IJ^D$pU#T*jS3zT8p`RyPscwY>vwJoM}63=LSv^MH82k6)|QH`H~2GygmCd<~-5ZRO%|Sa5ziVNtHZ3x4@K59lcV~V^`{0*B2}o(7K>n!(ir{Eb1Rm)ufVC(}Gb7GDTVO8&k`Qj9b@Irzq5`<=O|7xPEW4&LU}oT(aCBKG!5-x$lh1u$L?rTl~iS`dZ>7josWQYDPk39^Bp}bIc`6)B27it8!hZ3!gPQ$@0XEitn*)XI4$TX`OUmlJ`kgR?J;$Xjd|~oGyl?OsULHL~EOO0#ytn!>SAh=E8b?tc;Z-Pm;!`%vCF@Qr)Jeqe;WBp0yj_q|nEsyHLW2OdJ|5O^r$?l51>MkNKRc-B$`%xhYcptTZ$xb-Bz87A&l5&{idCluML}U=a~3Ls{o!%)06(-by#n>Ub8i<V`%6i}Pj^G4*Uruyq>ib7`Q@?!w7j$y4`Xm>U}tbE6|_-VeEV-+yKYlB~j596U;8Cm<4{e{F79CgxmBU58qdmAoVwCL9Zna@N{y^>`R(ds=SYC}mkNk5*G>dM?^&*Vi`EW^Lw#ltI7A%+Rptvg}+bXN3Vc859%`&*d|9E!<`j_-tB`n>g;gIf+NQJ+>&xI_4%44dXP-BxNMpXc&gE;H@2#Ov@e9ND<4VnIr{gD9m0l>tZ@6l!A7Cw$f-OMNyiy{n10BD0AYfK@@MDpHDUU&2`OI^w^{#i-xh#IZe|eVil`cyjoG|6nV6QC1P4MnsjM1T}xNwvMQ8{#-2KYJs##v+i8_fB?6k770Fy8*fY5^=XP{rn6M^HP+e2(32dTb6VpgEtcWpBr82GAV96i@3KS$rR;7VEjfO)t+#S@=K%$}37GpH1E;UK8AOi}kDnTvy=m&$u-K3erJQN((p@=k^jjM5rqDfVGD(f<3D(~~MR>ec1bccB=or=Uf$~q2%X$8%|l8IwMq0uOXCX<0Gl!~OnnpI^oLGkcVFxEY7rOhgerILc;P|;jYK{PpHPtrtbP-tkVMMI*Y7Fu~wn#G(mQov|khgy7eaU@HFX=r9<G?p_>k7sEjS5*b(unL25p_)2DfUuE3Xn;X^-vj~#2$x5-l~#08RC((9XgY%T@DZIU)B(Ov0*ycjO3)sPfyYBdFguWj9Uo*Mk^uUJ(I32gh!8%44RAoOUp6>cP@-c84iBF5Zg7Zy06Wl8xu_~08u~w2i09DHfut-C&cXNMg9Fz94PZQu58V$085)%b=Z1!G5<0xtAR#&fPo<O%5k7bfq~UOwC8Bw*1Gf)v{lU5hEJW<M4Z9S0(ZOTzKnNay0gMSw0NDyWUfH30d;p@dA>1E$a6qB61>#SDrTw0EUo#zsq2?shkubB2NP0N!^F9QzR;p4Iqu!=eacnfrL!+sdMj{HdxJj-hkvXz<T{8v~C)|SkfU-?Yq&c;Z?b*cSjZLt~iu55SQZ>r*rWEbQss^D|gQ(uy^j%YnfV6Qctkpmv9ERUD=CX0C76gJ}Y7r4zVI*cRU}ItqKKSHMz&mn#w>~F<4+SpJp!um(Dy>rKM#V){J2*U3!h(}7bxElYb%|z%NHdvvfhbUuEEE}`qk35ofIv{^Alns+fxnmE`_7QYRh{}&9TWo8ap?Zm8$&fWHf=SjMpX{Ej*NalYd;v?HYn+HJ);N?km+%v01D6r=Z%(&*k#A()%_GSNEI?*4kQF%00A680FR{*NHpEXhBw!cSwHXPwbmUK_cJq4#v5XZ_}}UCcDwx(<<mw`1&K<tw=MdkK_Bnfq-+mz`?@>-*`eM%dD*(SapWWrc-!>sJ*~(NCseCEmvlaJKH{#n3nlvc6uRSgZA}OLGE?soak@c2o~p`BA+ykobXT-ClK98uP}ZBs0P+0!O+lN;h#26GRX(~8DHmzM0*oxCO#7i!bej9kF$Yukr&+0y6U}Ry_l@6LxGsv5rarn{E}H3_J=BuHBC(m^Z_F^5BEg`ruA3ZFwvxzQv^*V<Rw@<mIbmxT&J9cEqtRTh(8n`7wBs_TMtO3%TqqU~7D15MWKj|3xj-2kZecO$Jk-rPH#bqkJRFC|v%#Rnw3?j@)9jX9E=ZmWQfI=>@KD{@lQ&tO$t0bOxfGJ5=BYiJnhGdI$xWKj#RYURSBxx=EX>66ROIe@C0eXw<8`I-Sd}>?k}**vX_SrqiKV(0vgNd`_ozy!G&f4R697RF0P|1)ARds30|I$C8Vo`p&eMI=frpfhjm1d>rI0)YL=?>+qKqR37yy8QK)?V1g1gTP-m`wzrKjqinY%4Y8&*;8hpZ>zjA0<99N%)^rZ&@tsKQ@+$PGbr<28xcMJYr8!L8i?qPd?EF;%lLl2^`6xO<vM1{pBNvQ7PdE`RwFQ$z9*mi&I*xMOQ~*^{)PE|<=xkYY}NjLvy)lQ0oD#?W`c*5?W+y0CBVkP*0~_&LS4#a*Sj`j+#2UTY^Y1Vg0tl5OR&W5&nLY7zm>_iG$Y6x+T*&H>B0*{cAg@tp=bP?*!pY;An4tonVQA_DA$2+rCOS6g<YrgI*Nc*ZsuaNn7u88k;k2(9i(K?m4ps6D45?fwd%qsTraL&!@A4gLjX4hi^F^=W$F1i>&ivFu~(Knkwg=`q6ObDzKeupJ6<WEHDIyo%AqJgt#A#x&6~DZJ{gfw~*%B-D4Y;e=UUIL=8%UWVxjKpYviej@BYPm0&$(FKG784@q5mq1Z5Tfyrk&Owf$_Q4vSC}Xh50@9XbG8dc0VB8<d#3dRhK~@r!3EQ$aW(cn)zS7o6;vPjDxdf-2u9##}67Wutdu_lf_c<Q5pY?v-JTVbYi^{7HOfCh6ah^i-N`wi*rOZ7<q%qeEAzZ>z_m8PLQfP>SIbzC*b<FmQl}%GRd?WLklehT8`yZf53l}gC#Sy^R<m1x_v|i{Da<f%x&b~DJWd9D14zI80osWw|=uBuE`=9~1z}djIPmZ<$b$Z$))6B^Mx))_Lwt<SCO+$&H9XrE4#VsI_wlmruH01a`1M-D5&<RXLp7ia<&N~pt|MWkQQ*5^y=M0ZW&1vI6^+0niN)u`g&dr5$xHXYKFhxaJ>Hs5cF7){PDfVtP%jM{*h;PX(W#47Az8|a#L`!v_kHWv@hs?5FFa!bM)c%(Xr9<y4SKTXnEq$vnkW29q?riumPcrKk0CYce<Tq|58vwsyxa?QqE^k1yU9o_;LBae_SSK}th<CK}7zIQPVXMB%P2tvl+vwEQ?*ti-a_Jp7tjj2+#5ADY(Zy}oMb5J~0l^I7QwafOAdMf?%#ODg7-WD9nz7bR45dgfj;DX=(lQIP8@8u_<8mCQZ`T$oC{hDqJEQTI6fxeafgko!Lzz~HG25|6D2U3Rh`AOJa*pLB3WZYWpzt4eu9Dt5uDxNNH@||bCH1K{-B!e*P~>%fUn<w)N#0yvy-W1XGA=JOo%$d?S-Qf$6w=9H&vT8PJt{f4n_Zv5JUsCl1CMWu_xlMuQCH1<`~B!+aNBW|V-xJXqgQgp^|UM%CtH`YJfcN2UnX)0It!5OqCE@?1Lk7d6T_*_;5xU)U1H4e;`^7R`<S*5KV5Q5M_cS|AO86k<XxY57Mm*I$Z5oG@3v}Ao~{V%cenUB_Jk?8AUYcCPQ@tlEm2`}!dix%u(EDvOX+v+j2t-L!Z6Kaow5Z~oS8h@!up{)2{_=`_q#`tM-=8x#VG`|T7E8z3%GS1fDfQ>qDqz;o|HVN4>@L`JYS!^@`LFeQQU1ho%*AE&TU$1AEim)Xh^5-gA@Efq+J-El9|87sPJDKeF>e44p4t&ce+KTW?d_4(?R6J<rfXkS1{#R;foWj$U+Gd(vX$Ouu*A2b_zE6*=^8;&b7g>c(5bF7hT5JzI@Zk#vN*FxPIuBNV8EP6`DsUG>i6gRi8?-kOnW~AM?-<V`u_wD{}x?Q9nOIkrcRwN{8H4tp+<b!deF-DX2p40U!~43&Fp}_z5{CQOtVAp?)APD~YEj1cAwbiC0813JUAJ(4kTPNe=|5*|dcy5B4DRb17>SQ54?k5wo10E>|D<dJ<9^T<%gc|E0+aWuMCe?=Ie;UouM)IiMz~dKN+rU}DnD0gJ-SC6lj)5x5rbdP5wWe7y>Tv4a;#s<E)T&yxln@vx;6NfokN%5;~|r5b{yv11B_=OxW7NKb(V@$9OX%v{h3A&fP^hvzAvaEQI5c3Rq<CL))xe7*b9&=XW))XrkQhr(Oz=u%<`TVs~68Ni12-v_3h+Ifk;md3XJ060*98}U}{68dYovxb3y@ffZ0C(TLE&2Wb*aXjU{dBvd-U`&Y);!+lJRD4zucV%fb_^t%8IUGZ<*X~f<*G0(ym}n3j4i?J(q3aqel)+&LG1p+n@Ml38aa|=vVoMIGfBpS#iXbml66KK<$Rf5pytp~Pm7@9pp-kqrfa<U+zsdmRPMi8KT33CY!KSc&1Yqvc3M^k~>NQXQX=r$<KaE1f0OO{32Y?!lWQ(eSd4q@7zZ?m+#d4a5O#=#F-hEQAj_nt?c8KWcLP}WJ-VOnV2X~>J-qXc(Pp<_mk@v(oDSKt&Rnzkw9J8MRerf;{F=wGrA8?zZ9;j#)6`G)VB|%qT2Ta-`VBegWFH<$JXC(MCh@CnEwEzl7$Gxxu;FFfs2cyj1f9t1OJSAqm>$YAJ#t){Gb`%u1jS|9aw3zHfQdlEZr>y09l_8PuF(FS&grb5yS^|z>J2)}Y7@|<FJu<=K4AU%pa1X_CbMJ2g7E3G%92DFmTBGDRUW9h)pXqJs5a#~2irAP=^fSv!(kne`-_cIccGidI*OIl+IA(J;58^%oxQ}59oZTpxlq2~mRxH;;&>tvKcP~&1ECf67#yTy^O(nLdYo0vZk54uGyP;B3D8{22SYNh^2bD|NekmKJK|qa<|BXwO{Ae!G@X6t}?HrEoB<}ZcyL<JRjP7Eo1=>Kct8s4r)uz_|@{FO}2nkU`l#f2n8$Vx2uP{VvYsyexOnt2uqqx2PtnWWT9_3c5{x{pr8cZ)HR8{grP>uA##5rgUpdF$0w_l2K9FC0KV`EIorGL5uf7BH|udlrFl(NYyTt7t}HOLt`&_-aCv3!uMGw$9+3h(Ekl^eA%u7J<OK=vv>CVQ>b`H25OipAW$Sfs7`6KOS#EgcYlB__kDA&W9l+07pl8@=~q2_U3K(l`VeEDL=7sC98}PR7k`tS!a@qAYW{;XVK@0vh7UEAh9xsW-F<IT2IlFDebsL0@Z_sHeE$sU!$@_JG~Sy1x5oE>dQh<fc$YZnTUywjVWunmZOvA5QevER5i#+7Ye@W){_~ZGb7_<)J88r+!vH|M50{t>~N7u#LvOUK#d~Z!$qnPzR94o0q6McTaOI@{qs%p>YYLxWZ@WFK;B5C25<WBZ(s^AW0<nR?r8~?$9!;yvEY*<I^KIDVNSwg-dqmoN22vGlC-*OZ-o9+|#5=FNE!KNjX24_>G)oG?aK&Msi9KQLs$NrFwXt((Yk7ZH;HIr6g6zaCByYvLr84|NHQHyIo-JYlXSkgw$mqR{|-fE<>SzDN=qf#oN~<qr(;CQFRZjS(6cdbZmLo21G)K(c$T#s}*L?Cv9-(UWxKZ;_+GCfsL+z=;6%pD$-|*?HrnM13);oRFe%V$nT!fH@4$FukMLIaKO){LVkX(XA+uu{TM@pHlj*~xgjBvpc)jA9K$UrQ{CaC2OC2?Rnv3QW)pxA<vam&&IRK+{Ey}CyZTl^lF-V!ElK1kG4BsEPzY=j49oiXVsD2^2Z{;(ZCW+p^g*j2l0iE`w|2ES9!d^LPK`8Yz=?sncOEw&u>w#RNvwN4sa+!NOLJvfLPaSnh&A5IV{MLy-P$9b7U9WgKP#H#6`}uwX}@#BFU>5V4g<?2OA#l93<*#<pI*i0$PrZHdPaE!v5D8NIZwW4Nv{#BGLv+W%uK0uOibYv>|AGr!Vfv0v<H`MtMyc;G+E<Y2ZCfTC~UiZHxhJoDQm=R<ayV+mH5eUsK&eN*I&vLD^z(wZ(X0pFqUw7jAU8!${(2}`=nxik_;hPQ1Pd8z`7!f$iAnUe^C;7bmCt`oq8!$^(E59q+xV3*b8ZwQR})`gjz0B%gO!9L7Q-2Jmmq#-+8T_TpVT!_pGociwHLz9Gs760Y$h5<3#nt%N-!2b3cV0QI%B|Pr3oJFZ`-(JU1krK7$~NJ~>X+0~?eO<JM%uQ_uwe0y4pRWQk4nQBV3vRe%pOIiPzaD8T!`<4`QlZQFx>=G~X@cYkoq#q->Q<BiefskJ=8Kgk@|ldR8MZe7!3qBroHOeb21$J3Ezu-zQIST<=95jJ0+lP1HF-PhTxYH{!2)QliO8<x=_^te$xq~6F;AD&6WlXD_1G4WB<mcCMReUw5)%%%pZK<Az?K~fN#marD#+JW`<pl2C9jf4xs7C5eG1=Pi9wsy@IPsu9R)E66c@3|MMY(+~@V@}1f!MY_J<;?D5q{fymgi#P8JHk^b96R?Dh>eH__acXcg=n2i6ie~gbc=eXJC$p+hC_>Q`hg>j^c#thil1|hXOIt7eHVdvbZ6t)A5aUz?L(VFb|%{n^e(_g%+^vjtv77X?_VYVtb%}Whdqs$a*Dw~XubAO1Xf0Rv9}yIgXnL!%aDaN5ay`?*xvH_71K2}0c>)CpbEMB61Jg7<PN-UO&&tfA*MopaIQ8LyLh4Ea5y4yI4IarrCkvAEgBSN8Xk1y7(w0)ZS&)_XpI4>Tjp|9Ls_u2l7DS$o$Zg?K<4mZI`D4eAB3xDFN$6r4qi=1YwcoZ1~t`sWR^REV2JAierYh%@pZ40AT@-v5vnW%X)+GFcwvVq(3b(U`-we%W#)xDKxXNdpfmM+g#xJ}?MOaRkR^l;tghStSuM2p5sRMW@rsw@E)LJ=%7>BCXi}ZD=d)AF(3<!uRoK!2g5OocwN1npAH0@+mXrT(H0hbdMN$iIp%bY=nX(K**9?cP{|G{y2klG}bmAXc&O3-0*WiCaf$uR{KGExD!=2R*$$a4W{U>u&nRH86{d|+<B2{(vbQQAZFzMpP<942GHvxl(G--03f7lH?m*1{k_Buwl1vA%S#{Tf+ULaz7kpI!qn`YK9Sg^{C2P4Vf4$wg^L|#6frj=}1t8LyIJ}rrhr6+On?OsAAUV9fxKsFYSzc#S6!o$+m5KEekCINwvCM;boXiPRZ1YY77`l%uvILfldO4!dncmeXSI?oJSxMLi|48{<jm<LG6{2ddF@(Zvr-Qqxa^AVR~Ld=`0K<-^^KgQ0WV*K*|biMfv0j?N_jO9o3a+2q1JXX0MRxo1e{?VH>dvaDGrxA;~&MW08J(CIAs`Tm*K?xPh9?DY(GzL~Np9t;N^uI=Tg+uR~sl(Ptr6mlFekeYRGUYae4CuIusgd3=_5}oY93k$@T~$#Ps`=@mEiZ6qpea8-o$l5Wckn#ATBO}M=+3JSdK^dJ;Dx4%e+L8tM(jJr_y#E9G|rey;0y{pM&VF3shZ5fD!i(TMn)o1Pz+0GgX-GdKinPybF7#mQLw-n)k}B>DR}1K@1fOws2WA1;WhHR_?wpl<c~z@|F7_Z*pEZHN?dPaarLKe-%>qLg$e^CG&)_n+h`#M4=+X68!Cx>c)ZkZP*P6%V*k_W4W?0V%#oj|FWsJ7(GW_|Bw01GIR<YnA=JTx!F@z|Nc|1IFIrS!#S~&uleVU#qCi;^he+`q6364>_HxN|s5L^R=5wX%;K!GdUx!c!0~bSkOEbH=3j#+VU9QDm?W1NXDUyh<MqZOFOW6Y3WL@ocnBRB7At0{RRqE=Ym(aJi5E!AE`PBT`@+9*lOD1_KXUR5z!V~&rD7t3~MZIs_Bf1KUVUrUv-MC^iv`1SAvZ}EV0cG85jzkUebE>p`I<eUllE+mjFVVLb4056kjj@<Ofh&+5K?+W-b?pt~Vh^ZkPo&4}9@2RZcefK$q!@yobwNYC-tD1PJiI!&KOrB$cNhKL9_1?Zf-ZH5WW-zfbY(xQniIWa;%r)FB_=y_fF!7I>jjig22%%34V$>R#bcl2>$w`tp_t4MyJ9A5u1^^4K;jXU8IfOIyiz<`tU7LA%>q;06;^KeQKD8-?gY3MffbR=jb^RA4wrr?ejmkPqohB3Taj0?+_i~86pk0k#O_Miykj)ea_!$M7Jz_8vj|oSErvTCmrPu~8Ij4G(Nk8TBK@QEi`8EY_)70C%&>43nu8?tA0TPH%KNhEGb>Gv0weN4mC;snUq3llGbWIR6Js++M$@8u?t&$2H<))x=@CR|QvD5yDsTy|kWjL>(eM!mq+}10zS7A>eG(NYW-mKaDuYe*nn)2n0cFF5W<d7(%1?=4k~3#slm#mxHTd`7{0;)a!OQykG=I6B!weV1xkLcE52|T)TKm910#@`IhzrBXAfVv@il%xERn{=+Zd)!kd8G-ig=d=KP0=wh6&V6p>pA{#_$jLpaJr4GY9_ZWcAFumw-s7~(nEYLBU=*;0>qsHPq!v~Uv(kxdj*Y!K!kcj^<v9L-RXhp*h5pi&EoBufnQV<J2SAXmSQmPYD|5#wBcIcI)&>rtScos;CP#8bql%{Sb!{1e{RRa<9@}t9+7sy&DBvU6-+GM4VUCsUb(SdyzpRmt)(TDVO;73-Lf&ikn>AEVRdi(cyd<&#78-TP-4v)$O<+U3ES5#n@Dl(NtzI_ZaJbOhMV{2XN@1~)m$bNY813IS~6Lyc9soAC9!?9tuvB#s%fkY4rj5<g5{WTjHRC;OC3(1u7T)O6U#Fc-QRWorR}1zRQaW|WGh$}$zs2VglEcc4?suMaB0q8IxIdKJBL(RI*deG4LiR^662Gva}PiM4k#<?7Jj}vxzcOB#sfH&YA8q)q>P8NQE~v@n~xHE&4@6Y8QXW8Lmbjfa@PwmTeCEA8(hYS6hM({Q8Pm-0wTd0ThuS7i^f&T+E__x;XIGx$qmf+Br#2jpFlfCD1+umdV$^B$k-!VBn;(^|0+_gR5A=~#2Jh#oa9@a9^lc;!g@}b)1Q3#ckYavL4#mQFpdX3fvmJN7O_pava(<U95#o@*{XLP1_vhv*MYG=vIbxKJNr)T!?47G<ZIgONl9WQa`y>760@^goQKeK@Wm&C<3;BJ5Us5>S^UUSfST-7qWB-tkWMQl{-sXS!On9zU%T1)eHE@>3p%=M-f~n6(xpqix_S#e0!Q~vpjeSUB00@LN89ExIm9z@(09YwQ(R*p<m{JdjwUqUYIqp!|J2YPZGUa!ARxkOW`+Xm6loOWqyYMImt-vEj7y^Z;;_)W@NGl>HamPp6$m=oj<nx)yXYk?nqtT%<G#H4bJr%|BXUk6C{&Nu7eSFl4bc$qAYjJ+W=hd-BmT7J`0q<*>mZsWyn8hGpGhJtK?f8GOqQkhgA&n65)ncZmj5+x43(X53d{v!8R+KDS|;1=gIeJCw3laxlq%0*AC3~r&G>f_8HnJlLK<X`>zi=0!Xn+OEE=Ns48zHdCz!BK84^G9F;kmhu4h{AG1uC>$7~Ei)*s!|bfm!grXcU0=S0F>`E}^>!Fc3r)x-YNydTbg&eG*%Ho42zTAXKD%?l{fEI^(t1YU9qG{E;T5n_@Ho4N@I2ev%_^<0I!H3G2W)``x=$pp$dxJYhv61mTjRJ-t}$VPy3Z>=dN{z8otr$|8!O2)RYt(zg(`O~lWeY4PtJ~#(K_~Cq`4qbIAA-AJgKMMs!*soMZiGF4pT;zGFBje!!;bTQHu^U3PZ#ifbL-Cyy>r{H95j*9xEpW3$y$$C{xLKhgCz-TO5jdM0N2n4-*v2%$1Dbv8zmJ@`vcS_HMB0L5J-@FMuS0k(CZrz<Y@ziW4g6!zCR6oT!wmHmjfbr}c00Cg7Z~$U*$%*#k!(acE-dUFw>mM>owxe!Pu1F|Ax*_XyKt5U9jyxtw<JQNIAZpkDtpP^8>@Xm$Y*XJIzNzxna&n8HdkW}_M~n1K+uRkuJI#E`FKbvQeG}QU!ARz;D@1rAxvDFITsQS(lyD@dqI#3dp91uhPH*#w@@FtqBRkD;tVBD@9Z!iZI(t#!{-X*Pr{SWyR#ZKW~@9`%#micsH2j{U5PJ{qd1Y1kP$gfNWyCWtU6kQG~t*FP^6t@Im^z(Z04JShQj$!8r4W0-rlI%E^KIfk>N@Le;XlmxOA0lM(vy+DN&JpM09_Pe;k6lA=fPtsOxrU5Bma2?2Z^Xj7eWITypzKWfD*g)2S+c)VALIZNUh-oWd7s%ToD*&F|{_M~*Aq(oiFhYW3YfMtq4jDd+Xn69$Lm+&m%F<|tqDBeIZIaNbyDKB$c_>u1g;z->VU(kSw%JXGlj09vnQ3@4Mvj<0rjOW|6H4;Z36d^pd#0Lbf<cu_=cwg2f=@!1DM`3wG!S=pqab;5QyD_n?cc{00WWNc-gm}HYLy-E(y^1Mv)S*8%pmJmN`DM+Twur;4}5sW!~{RCLA(={`nh@xZ3Ct+o_j6D+5kq?G>fv-MUtMF~HQwL)Ah^dmhIp+~mALr-eg5x`4>RDumiW8HntMho_!~{(tVkkvNM~3;gGA>ZS-t`mCz2c#6CniLbh@J6N?Lzel0XYf=QcsRc74T$9am?>r6<<(b10zsDCl=EENc-v)PNQc_PKCcbRizZ&ck>)c_d5DIvXcFb!)>;{-lbAP8+aMQ#`#WSJ%wTs>TtokKJvD1lRZ-@+ap~BHCW*+t)<<Sfs%+SFX<WM=9$9tid9grx1y@CXP^lYNT;Sw-|sRw2M65BXl>s!wCLQ}-Kp$oe-j47v2z`Fre{}<@xmuxOsFR@iOA65uaR~^Nm+k#b-OZPgTU?X-|kFbnWJzy*UT7U&#!7@a+V|@bW0@M17==HkmtxA-)n?*LmhR9HFJd31ap+($?=qu+8qz)V&-Tc4HRB3UG{6XfrEOv0li4xO)6sr6zwF@%>x?sZ%`=02xG8Ri5wYjiSABU7i@#UqNyj+owhRh*+$2u)$N^WmR38xyH;ANvlU5()!FhifKfo|`-OOWVT7(SZW?YR`Gt7qT-VpPuHXsx$Raa4Bdr8u37-mY4I453vfn*FF;pscqc659K)RlY8%4Z4vgx@Bnx8$q1%inJQ3^zZZ%5%o&(X#sY$#K7a(EP=A1VE({IM%dYU4I4>s>iR*Tn9!sJ>>!suuZVW5A}udJP>$P~qcE8D_AWG7g0{Plhn(jGkr3$$P_l*6|-~@8_Fz@Ennak(!9Iob1Gwu_DYrVm(_WVIrJz3CCql)@=321D{k@^_-6!f?Buh*e8X>N4hvGTor{}Ni-QUra0<^TnEz1F&@D-oDM3@HeCbYOS8>lJg-u5szD7OlxGq8OjNax=nL1vKQTgMCAz)gN7;soV%4S+f}F%MqpNX`JLC@IyyVzDvLJIf77i3=ap;$rGaX0p$cO{(<O>MW<1SH>74irp7mBZVL7^zn=%Ic3I@$-f`{3$@Om&6le(0LS?5s7~*S$e4NC($c0P`k{-RN>oaf;*Dt~zAu!wE{33t}z25SO0#>Xj!pSVWAWP!N<KACVZ?9max1*mqqZ%ag-Om8Csw1p9BaS4DE#?4ZjE^$rC9-N?=dUjxlCrkvFH*{Jy&%+mJipAsY`&!McqLoH8bsLAuy6#j%|ShXaZIDP_e40Sp$S=Jasqc?z5oRA@7To;SI3XB5O=02u*%m+yiL?(uf<lCpzK#@`U!qx)3bvBt!!~B2%4l8HAF-Xn8pgOVg%v%CDfgM|P@QTY3NN|murVrU&UgFKe95#*Uu&~6XGILz&V2(?<pzd7G7><zJy2^7^zg=7=If+I>2#NGMtAm)Fh^nwKN<`K4rsRmIa^{G1<+qJSaGQye^#WP!MtKkrRkWqhh^mK>U__OycwC6!p-MLBpOt{=OhlCjBdT)6RJy|c2&3NOCT?FM{=&(qCMc0{OxEjD{)_6{lcG9!UQ~z6_N;9x<g=QZP%*-M*&8WnT$9IGV@hut18seWHK_`mV@B48y6GH#@B$ILib>4&kVhmZo4u(pWGAdbQZ`7L5+Jz3)X+#A+x2UIR8UvEp6sHfB5ez{qMSYWRHW_7dJv8h35Qx0**d<b+61CV>+;GhQ!xR{2M)GovaKX=Qa#&*T*ghWpvcl7e_S{g?I7&5#*nn@!<zC<xcK^d`&ci$2YV|nN3t`z)Kwf|BBs0rBV;U+26gccCPA&%=VWbF#Mjk$W}!SKiGI?}YBGWhS*|a20sN#Mquwn8iYXW@rNr_%_JWwBfbgr8U%cH~Lu#t6E<XY9;4CLFyyDjwflvm&9i?GaQUa%T<^uuj$U>fx{%0X-hOmpQL>W1dpoMeh(U=DzmPeBf(u*LQ_yr|R3jMkN3O8TvQ~7nLxYKJ<>!Dkz^U?Z+5k*(P%tpL^wyy=***u5-aJpGn;#>+l-;ZPa{w<2iY1Q-<`ujN1iE6xBkhIWD2F6EBxkr%`s3iO;^(4;s$682A9+;{U%c&}#YpOhH{PpQVR?}uh>HGzZdOLW%vt9$!gZ`P=$#R?`geaO!l3Ey`>U^@?@YF6H`E4l5jV_tno21LLK95e7q(JW=xQ7L4`(HRqv^@2ef#e{kYu6$lPgJVrWEEFFd?3P*G9u~5on}BT>N*X^^{H>4{6fNWT7qNAk?M}Gpd=NDyeqLR;$i1(7UmqB?f$||)Pgr)A@Mqh4E<7nVMU&D4s1+Cggf_)5cf70UK)I38|z{WAnROUC?BJ@(zN7dAaxqiN_1Q}I$(?)A*D`$BU*#jYS1Jiy6v>Qg{g1n853Ed1uMD228x&dDREj4qr+_vaQKg?##!8Y$w)~YjC*aEpe;&m?y*Q6VbO;p9gw!sP2Xa|e838&0{aUZ$Yk|><g&rHc9PBhrs5R?$)vNVwSe>pJjJr`>#a0!)RGHOX2-FfFTlvs9c-K=Oz~6o(MRSYL)!?n?H_?zB7*VNqV|QNM>+Ef;g{uM1Ts=IRPhjyaZ?J|+7a91)jI=0an7clDisLI_Fv~IDj)1jp~)Z@W7$r^5E`Y#L9+FUX$?3?LoJi6$jjzDVkIF;clq=$y2*ygo$a(p4Ne$7V=<qPJY(n*S1gZGaHUlx@h=%qBm+#c=CRbiEr)*`SpFcyrXmb%S`;jA+^LZrdE62}X@X%m?X463TBneV4;ZbtcOrN%dLn<l4Vg;O7xOIlpa_bE0ar1xUB6>zCetNsP~ANA1`-gpo4yxz{%_T+#qG4e!oF8y&(n#rSxs6YP!MPdoI`3ePVLu4>|7hY5dcl-q({<<qI2000)ELqQ=*Q$nwLhPBgSO4yX-zWf6voLA@z_WWYo{4Pm`z*>Lf5-8xyZE_SPqb3B+VT?bjz+0T6Wpp|9_dv;175Z6T&tf64VT=td-1;%tUv)lMntAhlt1C5DHzP1&#uDbh<oe{L*hCm|XQ;m^}*oROL7_Ye3sXmPUW5Tw)Rabw3YXV8gC<Di*>3{O2w5sTPK`3fnDW~`UcBSJLW#*1Bt#L0yQQY+r=$|=$=Q7EchDgRTGT$Q;h#qx6rf0MS5s2gFFv(9{pfo)WL>r#QFT9s_BVRTd(*gc8lx6y^LtM#M8k__)qKGFaaImK3ASEcDO3;+L)qVdKw4^p+VB`X>%0lrbZYpjB72iz#3c^fwv6h!Rmi`buA*?U-Eefs(#g!(D4Zt~q_p?DP8=(hMwT~H5`lwLqborL6HLZnD*5BGY~0JDvR1GHHG9qKmM7}*qLed5NbU`qKN^$8Qv@u&7o!LV}M@VUXDk)yCjo39L?XwwHbXpY%`eg9dLbs!lF;7c3{o^WCwQUL{E@uyGjpkJbN_2n5yX*G$2V9=|--bd4&+_G0MTwKFS*pQ2rHluoWMAQd`BGB6sNVJY6P^p#os74N*2+h(o547flH^Sb9g3bTB6lvgCo^dpnVrsQdJb<4GDMFqw`T-T9L%e6#y~=?BQNSj9yb<(a$u2DLGM5p{zLDxq3<9hT9tvhmCg5q60h(<LhBCTxb>eW(f{o+q6jqT&gzUIfsRIG=>i_A7`Z4noE0=h!bb)vr5jcqsS(2pVJTrJ@z+*8_%_N*P3GZs##U!i0tfRg72hDV-%o3Y1=+x^1{7ff_;j^c@P6F%nWUr`&g;SX9uqoH_xUJs1f)cXE*$lwzM$@bnXiE;M78RHzno$O|!ALO+n+6Z~6BRP0RUaE@xKrcdFd?pB3p#ORMR+HBX?!?K9sbzV`DW4Yo}OP(vx`6%+P`@sKO1vV3n}K3{63bH54fGSdjR#VMv~|jd2>9YWh*UoYBAoOg$*4FG2Sc(2>Wp2U{v5A1IV?^SsdWiQOSnhGPjMtqe$2gAtAV50`fGIEAGO%yu)z;dGA?x*|=gnl-UMDlKPvUDOr8r=OAI<&`01}X)8|m^1TLL)n<9?o^kMz1t&*{xI8~vA&2INV7FGwb>nHL*vT^yl8ncmZ#B@cJ^n_ViiiZC?vX7(GGz=TRKA9gMDDfk?$LXOj-Jm46XKEt)Fz46gV!n9vA~ts9qx)MFhCp}?FF8uR|pYp(_Qsy@Tc7q_jll%|13z?qcL@S)BEB3hKkj~gs-R*j{}t5z@Jq}jjA_4cHHB^74UJ6(Y*~Av(A({W)^w<rujo?x~JtOJtz0{JZ?;(?ykiI*#X5j3^R!9JI7KN0FdHv|DH3D6F=})+`Jfc!hzX^AP^>pu*j1{L6M^f*P-mijTpF9H7WE65QsHEJC(4ywI7dfaWhhz^023}_-@yy6|}88h25=>QY)IlMQ->b<r_h~1Q^C$wZP!E2$Qs%Hbz<_vDg0*`NQ-(`bx`JO4rj8D!USLc;GZ9TG6_|0QTUMw3n*PWok4*3tQ7iVEz<I11VC*L^XXPE5hr-YHeZHQFeWmNMDe-D*pzxf1T-(^lAb)MsORMXJm(_hWank$J9{8SWmfz-2RP=TsyHO<+6J-g2YmvMot6EO3NmoB2@!ru)dI-Y~ys;U;~K;7{}yiOhf8kB~;AL^#E?&O(j}1R{vi+k*^8Lne&}cLr<QWt})H9O*y>lsIO$dX~Wqy@5@66gLJ_e`3tGDEx;$kKAxt%RnemR2X!F29u+jtHD6{gTz8b0|C#b?5nc`D_$6WLXF6g1L$(h0B8&usvTYVh=VUS8x;x98aJQ`Su;C$8k>&bjD-6*WfYMb0+NL-WF<!%?<qf9j8|Kl@BxtdW5%oSudayTjp>BC<c4>Sa8uiUudKccqhy!*irVPsYSwcU?sp|D@n_{x>Dhn-NHsYjFC(M@XX!7syni3QWz-kD2dGnenetN?SU2M3+mV6g)_71w*iNE2Gt`zV=)yk#&V%;&s&*l`C(n3;iCD6Ce1~jO*VewmntP4ieuDZ>P@z!K5Y}l-Tq<+oC*?o1vCi$>X1Ke!KaVL%VN>?E?D`e8k@baU>4{*`>BIL++p(8rnIZeEyA@ls5w~6~?%-Nb!@qAQ;c;Y=<=$?;43=2o9%~va|?Eytxabw&g;1rOWvGX;}QL#%3r=q4w#792ATn39i;+^Ls0Q7AEI4K>!b{PsQJhhH*)XMyvlO9&f!qY*Vc;E0A24pZsUYStzl=G2lyoRiF91>tPj{{Dfd2)_q&tDZ71!r((w1;akDO3a8a9n~V^ZSoM^3{_3zr-o>ASl0vMC#|)svEBz<W&m5kkcQ-q2L-pE6pk_jk{@M{GuVX@u>2=set^mJGOvNdoyT>mKU-fr##9XRT``Qw%3ngVRS_^!oXBK?UZ;7VbQDU9pZLSN|{A#m~0V0H3h%Ik%X;EqsWT9GsB4Jn07=@BT&U`G$U%rh*d7+Tj8Y`mUx}lhqV1<1vwDJG0Jir!M~AHuXDSlbTp*7`MXZGf_h@L#`;6lgTg&baHT!tlN{AzJsg#BWXBXCVXupaM2i;>BW!0C+w6(Zk3o5ILNVCiXX$~0FhiXWUld}T$vm^a+Xn|LB9>w)1%`m_!X^G?KGTxyKSaM9XB#1@?x14YKc~(k#}&Vmg#v<%Sim2vA*Mzn$@s`&&m~zKPaeCEck~{2ndvpKAc$`(b(Snn2pQnlZFrw#CGD(PH$G8PF2gQd3TT}*`Hs#dK8_&e8<F@3p5{96+&c9h)*&GTW+Bf1L)9XiSPQFP&Y{DlX^dGe4`?uskeG2omg4V3B!Gd>YJb_A3}FK{>}2;RCgnR}$ojLD+&u^zZZ&O-hc|f$0s2HkG|q=}Yzw_x<)rs-)Ln4O)4y7Os8bZct{6?sPqvW$8Wz4O?$N)2$u<w3PSZUhL8;^q!B*G_z?JpDneTGE@BUiLAJ@a}?VxZc?BLIq<#>eL^C;`X`kAhvqZ90Tq=oH|AA*+T7eRwK1$LR=IJ#jYkypUF0FUwNxe59KQikuT8YyBEs$>Qt8|Whj#<X-CY)3tYSNBgS5n@>Xp`>ayY6gTsP1Trxlpg>gNp(V>Xg}RWLtl}_^Ob>)M!hgHI?te;5ElJ=(Ii6-iC=pA%>5V#e)*i*$h|e0Qsb<le;a#4{~MWL7>Q%ro>CgWYY=!|^68y?4)&4ejh!GmOC>}yl43nu-A=V!kPO)|Tvs>S@SuW$V>$rqNaErC6Fiay8jo0<X;*Ft2~1i)IZ&D#FnW*?3>nx`u#Q($dTQw$$HcDQXYNDLz63<Gs64xES?*r9$@NSF(7)%W(5^q&{h~@S)OvYcyl?Zzx^PDgbPYM_ifPlR%>(5)op73Nzn`Y?CfIvnoi`&G&#xUaUmBSI+<dTkS(?})nll5p3mnd+;BfYLwexI#wq>bUx18%K{mR`Qu@V#FP1j+qj*t8{v@PMn^G2H`#)M#M+7QX>M*+kFk4LD{!J1wkd9dRrK_%dRkPX>p(aARI_pR<s4~<L&ciDsO;KfJiw72FNUKNdR-<#hUU=xlD>U)c27;5vDAae8GdL{&<z~thsz}$_h8?ZNY%Ns5=9*-WVRMd~AU%hngv4p3Fa?yz0heUu&RaV9+a6>`=0b&!B%&6eTIcun;N6~sOAI$K8Upxh~iG{U|b@4pKP?abfenMs;B|rtzuq{|D=Aqe(0Cz<6gHLJIVl;b)6VpW^e3<&WV{oe{SOk;dNHloinH*BniPp0kEY%=;Rj5>XHe+`YXGpBwIW}U1s#(UpetRm#K6#qA)dRQ-?X?Gxfnv`tT{*h8XpGWA-q*}@u6Kd!uwQx*6VC;w5l5bkpt)%4pQOUZ8`Ze>{w#U@BWnQs+&R#VxD7S^7oENY1zS#vZ0-U}%9)!Y%UJZW*i>XrXZ*N|>rjbjNt(`?nUFSs90jWeieUph>@a8N#qn7NTW{-E%}R*%2%Z6f>?*zxh)>LoKyGcx4LqE}yS*B>_nbNnvgx(nLmCS)X&Im<fd2k7FntedXFkvB#fCDYpgcfvLm(cB*-Eg&p6B~QH05T9ru013*f+IJLxZi)OdEtr!-~0ZM72?~c0%8Lq0~75S=$mz2vrrhz-X4G5g;QT_a#XmDgdG?lygClv$<V84Kv3!YU6JT=25*7_~OuLm$X!}&J+QdlcMf;|2M#L2EsT9a-yxmhSnknftmUoRDoc6T~F0Kf;4jE8cj#Jus*GieDs_dIfRB7pdGsLAoq&<Bms+8H7yhWm26`Yn|4b)(&9X4F@Z3)Z_rhuU+5oar?>PCbD$E*8*R!3G?Tm<uEkMiLA`8#xz#Z{3;#TDfYQi97ggB;e6qHtGbm#dNj%J%XDoNEq1u_JWv?}#k~~(WER(3-QcPT`Djb!zP&$vcn(bD*e=$5Otja#S`pSh=XiJ9G-i`=P5;o5Yb1G?7PSbwb9;X>at7wXz_MOkEaBfkgi$5x<q6{=3al3^N+G{Z?bCqV|nLs%&0OW6s{xqD?|K(Sw8@M)M3nYsM7>@y-MBi<IW<m(m7nGcf!m-U)sFRQs_s_lY{e&uWW|v4xWsW<Kn;q^$wRCI-m9(A*2MFnQ%3;RcK=0nDFbEO3h3Sax>!U8h#xo()23^GYhIc*B%K<^Zk8spO>Em;zH3D<>_0UDfRaP-j3qUHh^!21Nv7)amKZ$^I=1?Cv$r_WIqLWoThOwV|Uu6~e0!brSB6c2Hu^ERL1*F~a$Fkx|LFT6U!k<>IEVR}BjQ!^8E|Jz2R9(ZS&^^kT`G`~NEpJhpGVF80I+bZzJcs@b>>j;Y>e^8Ud;4k`kT8EyeRi0^=n3HBY268Oljs^LB}h?ZoGb&Cp&zqi7v@)>twWo$4<M43rkZ*D-m!6GrD#zlSC~7VG?SsOW7~dk;Xb*c((DVq)L+lbr``9qPPaReeRQ@00-cc84`d5^shK_7i@mEZZH|aaP8qGaBx80B4^w_YV6)6N#WA-BS2h$=j!WT@QGi&|o?7>Y+#^q7;M4StzOKq_HW4DtM{s_8*1ybTe^;MIaITi7a(yFcmA>w}lIuM6si`?}A!e%B-xB)~!afiNQeWhWf*wP6xxs$&h}gUFYBno*3ag6SKhCp0N(Bna*yZi%lWK@F)=?rs2B9|_9n8g~OB12cCBp|MM+g6P)(wiDRU^7h)tDKVxklNsLC~~hbgfm-owUp6oKsw}EhCW4PqKT!K5XsEW+*}gk=vc#*qj7gK#hHQ{CLw(d$|sZLsevWdll#Gnbs(xA?3TZR;4RH_cyW=ly%}(%Qvp2IALEg(s<#CL_4)qb?n^xZIIgHXt3ihg1Ci9WMD1XvTP(<aZvbWKf)$1VA4wdwPS1U@ztci#?cC)9QtXB3N&t{o0!y-v(T_2o!w!-QCYA0=+Abfd^j-iP5l8B5Q?kgMjV+bzBZapFhwNI<#d6NQI^ldI7e}OC1p9(&jUj$?I~&?fh1Mf)|^c)9Eeu53UP?WoB|Dt9{^S+&_3s4dwla*98!uqB_hZ~om4o1saMoT1_d)f9$oVxH&O?9P@(GX2LHO%MonLO^8WZ`K{Qin4h5UUp`H~9-|k4kDL5X4fT^@*0axhhE`f37ty|nCeNIcU%=Yv}@G4FVxHKF-St#5u2RBXSnSTxQHpN<S>%JuLi3r?rx^AG7F?99E!_=TJT(^GV?)7Rzh_d017ecK$hQGV|bTU=_`!-<SixXy#f(s#NqYR4us4~iYY+zI$)IE$a7ZE{AW!NByZ^UN(wXfdaHOknAXgrV}Dw8IPy@}h|S1lK@97>1CEH|O%cBArv0|&xQJZOTI`U<J{lU%yep>~WvQ&MN;9bNv3<&F~C5M;<6eNJvOnHHU;QgYs%R5;Ai;XFpTpF0Y(-b$0)R-v%5Q{WjvVj>kezllJU6eDf5?V|Ay21u_h3==7|2cY6ooP98c;8kO;d~!@hDkTmAla`(^Je0^$T{=o+cRM*ap8F|&MgQeZ$3kQ^@<;VsnDRKrZ&g*JqD~Lu0wGmszOG~jAAtC-9)8p(hW!bTB#|K6LR<1ET69&l16K#Wjs{4<m1V2SKukkKdMku>gkq}J5V{c*g|I4;$l`c1rf%v+8kS7<_HJQ76~SSAE(L*AeMcLz?bFD4$x^c0TEe(L{{$XNxLusLd5ZE(JPE&_(4aSp$yM0u$@5c^P*y*pq644E1D&vELlAe%?npP*zn@pWP9S6eDjmn&is7n1an7$)E?i`a1@4i$HNmvVxXHu%(s65yh{$nkiTs=p!D0PWoU05m^Szp9;c`0#gh_l`_~dfodbfGKRa%evo$Ch{rywM(Sz2$J0wUzzb*=Fpm)^Sr>9c3YdHvfft5Za=$t6%}%$p}YShzOg>>Fk13Y(lcFFhP+`woIYde;DMlc=9>Q}3)n!d7x8wMK^2y|d11BXiYYzW$I3xm@Mv^KJ!UHoN!vJ}fV!H?VCaC})?o8#`VaJ!LTrZO(TT_x9Nqh0j7D5=sIAMf+atQ35A4-$$SUgy(SNV-%S*cd(b6HDJCUz^02Vu0VJaL|gR72%0g<G-C`u=Nh<Kfs{A#fORY{s)!Fej1RNGQsv2PQjwjj-Y88oi(*MMy0&Z<4LeB66xISAvJ~diK4yERH3u*Jnwa>?_w&#skyhYj_{72|HcR{#xcK4X-0461Eq9fCl!5u!2>vq3VIWv5>;<Y#Q@Vq(4kd>$F16x<;6cSWm@m-cbKGaM&(<fwtQ9}cr4=`^XFeEz7!_x1_iFj={MP1;RlY&-f`o(TRF&eed!lKQ{J9wgmO6g-a#K@=P*&cy_$1IE76~6#nV#?`0p9%8{<;~uOvbbd9Og>pa7!8Z0A8qfC|%CY<8j84_<7xm7;)~**HC(RU>|@BvoGmp2`@iY$e)PF!jWB0*e8&&d&w81c)*Z4XAd)D3)L(Ss!Rky4q0Er)WhlcK|Wo0M$|y4!Rjmo538ULmk3y0iVk{S>Ial%FtMXuAWCH;>Y|#-5KmMP>7({XkPpf-8V10>=D*7vAkj0JVj$f#EXYo2w%)Bex%FjxD{A44gE0BTiydiy5Ot1}8iX0Mp|}Zzif)-%<<Z`bPnZ#x>z8=^fajR0q4nHrtU>nbMfaH84*(&t@^+b#PMHGx`1~iQ`r{W2hsFBb-m^T~6ZH{2CUSS{4-Hm_F3g-?tcRFbkkwntv_oejQPZ74j`dLn#Kb<Zk@J`cVA7c}F3Hx(u!#;1D6ti(;~Fr@qOJ*1Y_a2f9H6CJ2A*q*IM_Js6UB8qKxb#F$M->H8njHclhA7niv+H#qtHw=!7RX3w9!hR6bfE$-R?Ah-V(~_z51KOD1tf`o!>k)iWh4aFp6UKLz0Xc#}?ZBw*!!@SJd8jP?-&7wTI*ksLMktrJR*)r@Wbm(qWljh>F;IOBZ7jc&Cr03#)J-@-h}nA`{!P3ZoD_K#5GgJI$}Bq<a2plNS&ky045R)8_mIW%i={vFl*Tm}c!LaC{QDUfAoEmLS@7Kew|=9S*RxD_}%qFxV%$-A`R_LU%p(&-jmQ1-swSI_h{amk;NcyTTA5Et}2tHN#`z7A!lE9-eMY=VQ4LQsqNKzQ{3{C|yybY$thO6a$Ewsv#)dvDt-4h|yPMOrESo`a7QJA%P*yIw|s=^j|CEz~B->an<sU2D48Oj$DmAMF0#_p|Zn(;^Y*Rww`JM2Qkb8+4a<U#6uT0<m;(M#9?)=In2o6-8QvU062nxd~op}icYpvoaI=;*H?8<1>{(?kkc?lJ=8nO<-dnJ73N@Rd=KA+SE(qQdB^lCZc}L!;(+!xyurhJtHg&zUM;aOFWn_{0)#%iv%n6_&6xo}IRv*kb5MkFqfF?C&CDhjQjO_^@K3PolHhy7jz>Wtu`aT=Ra1s5%tN&Vj!CL4Tu3nNj`hFUAoT-PCzt3rm@%6F;+?J$A9xi_$cz=OmY<)w3Ad>WOpTa6nyKrZn)W4IeeqS#t1Jwal!l=qQM1Wylg<aK9N)pfpz)Yvz>GCR`8Wq{myOvWcBHVH4^BFF8?GWhrl(CbQ6D$_FtV5v+Y!%fVv-(Qs^D9hk3a*?{oYWJmp%(a!?a;g+Ojv@i<#-oAuB=#{GOOo+Lx?3F94MR_Zo_IITN*M;zydFEr7~zJcZE@KXPlkyL20bBTfN*3R}7Id{W~p6`TrF?z?L3#9r!R#*q=&@(wODy91h~9IbuqL;_d7&~ap#GsjcbM4a=0&HNPT)EwBJl7DhRoaFfz3BA?X>I{0CF1r&jybV?YHgU91H^WX72?WOhC9AT2Ly?4FG0Kx>ZJmk7nxp+}xZo1M^RqyqE0|~U$Se{1x|rDB822O6luBgquv^iM2S_b7mQMGrT7J`tvkG+ktXP>eg>}%y;m?{mxkvQ3pmh$a*0k+v3CF2>ZXGb``O-w1W{$=!%yOD^Joq$2_A2!gUM6w=D%ENOSoh^cuhAITmcNg%12!HJW`SR4g?X0?5*@#J?<pFCkEui-wAWuW2goQ@Vq2wT+uFbo+5IFKT?DqK5@y@6mZhf8m6|}A)P!Duuusu?)Z}z4zq3ZW=QHsb!5B4sJ$?FHjL~p`U!A~c+E&oj2A<3s-OTLk44}kbYnUskOj;7rtzkm|E&JOdK@P~vqM6Bki>!Q=;sy8sq@$aWNlvI*KCaS0^k<&h4Ramg+f|&qcT*yb$OYJX;W}(h<>nx&M1S`8d!I`{Tyk%0m0;4p&+It$<UvoCs$hHFT*d1{6Q+AraD~Z|blOQKB1ajeiVc;f@=&QqDd8%Qo_vLMxA)y3c;NPp7d}`kd>|ZOu>5l3SDzh$4!z^L<O+|)mK6Cp4H7d1pulJVgJ|R@XjrjP*07y-Fmjs5Cb@ObXE=n78$|6;(AZ@vCQ}_NE*m|fxyl1F+Ibi&)(fW_b(=Wa$#LaX55gpVvgun__m`jWQUg9>RF(@IN`f5*Qq=~Lvnal$3>GsTaZih~Ua@Yib3i~?Dtjsn=z>zHamw;fK~t{_9&C)wzHW9j)MCj$d5#(mWkS9^KANv``X>?+I)t#0q?72u2MJL_&3Em;wM~r*0OC`SFP}tfM=R(hC!yK6T^XxhNhDKBUm4K9(&v|Mo&!KFmLNdhVzrWvx!krbNs-y>kgD8-;we-;?nxE&)z*KkXVfLQo&K!yWD@!;Stnc;($6$jxH=LHd$Rt_kfEB*v#fxd{;`lx-H+hZWTJ%V(irAVh~J@=Sa3hvMFeH1OJXw6_5YGUl=r1|Q$VHyKmiR07;COO645!Zcd`k@xVy>EN|<-|k&F*6s`mXw{b0i!M%0D{ok|yQb<VP>iinuUw=zgomhm*;LMWD8&~ZWbag$M{L$iLCeH_{DJ2_s+yzs1i&X79O1lIdXuomGwI4xr&S24G5V$z1&6^T=}$A|yPT9r<uo6PqfHKX9B*KsbyUwt}AOkR9t*P7D9s&V{x9ZZHm)Xtf|=FCvcb7nbzM>HWAR;U!3MHP3$4wrX6!}SZG9<@TZOgxQ<l;~MVl6h1GyRtZz2|wlk>ybvKcXZYwgdCw79*O}#yyz9nUe?>Gs~AG?UJ{u7%dpJ+);CdusvUy72(`8N&TI!L?q;Nr@LMG+5QvQ>L{uqAR~=Y2j3QwvT7Dnhk-JLO`-gfRBk?IRX4#*j_+zN9%M<sWTO>SnRUbIIk(inKohI(v5X8+t<9_TA$N|UX5{~>(rmG#85%pVI!)Cjsi{|^xb1A(O^hL@@;$_m>veAEBmBpm^SydxbT8}33_KF%|1`T;fQ;`8nfE?k?oY?GFk|-7%T50m*S6YWM)psREm08LA=N_YJVaEgsHU?HhDKNUZclfG;7PZg#v6$%9ztO%>T}n4sq$17;d*&jDp+9envmr6CkDcZ~8VGmQW!PY2pd(z|jJ8oDLW=S}{%rz<>2_h7Av6xaeU%j3btq&x?Sh%CxP!(iqoRgY#q-1{K>&s<*bz-OL7xqt0h$_M)}L{9kmuLXT?n(Zcu3j*1SP2*o4$rX<dMjP)}Fjp9Ij&!iMUkjIm;^3;UYd+7Xa!lDC0BvC^NeHT}scCkw;iQ494#bq8sE$^b9pfWQJrHzN3EUXNjFr2#AfEP|UuD&Z2$H#}N*aIF-yUskW6%4-1M}(3{g7Xwbat^ha-*x2H3*66*w^caCe2y9(^xL27$C6U%eposoMc6gfHOrS(jh?r>D2XJXLwOD=pl@(u}F>r@-WWL=I9d_YX{t2`+^)@6nv<E*!D5nJVD%1j_Qo03fKS*UMS;eg%+V%`uQ8enwsG*=K`Pggc{{l;oY+B)582<qJOte+&I$nh`49gLLCZZ=cg0QLlvOFPl^n07sk?9NBSx~N{FBJ}nc!tINI?(|qWtD5%`VZlGeAl!yKat9%~gz+$$=R3+D{i)zuW87Vs-BFG?$EV~ib4f9H=K96GNE$kg!SW>3n?|yeV9hvMv6RA~T9C=XJRu8}b$d<gv54C8rph)WoA!V4Y=CIOf;a43JLEc~MK&w9X1FpuW>!h8u`ZJ&JtS)&Z0sMgcWowk4eCc!R5A=2QY(T(NKiGO-!*7XsXq}a!^ql@geB9V`kQ+8IYLLDjsF`nEtLn>jmfrtCq%7YBe4Y%KKV5oQUCFf8M<V0QGy4G(-}8jHKV;uJktM$Ou61hIO8<*m|ckAUB+c#Wd5J2%fXsD9S615j0xiT;*fqHKeNfijf(SG=G<a>rzQAgTg@N3F?0GQC$z)VVRFy29D7XhMh`8|CmtGCFp9&Xy)S4}$G~McA-lAUfmvet%_$*O;MB+{&e3ZLF*h?@TPdc3DP`GY(S7uvue>Ln*#^U(W79UnVOtLEii|7g-25m4wAPiCZ>QR{9s#?6;&e4`Rkjq)O<K>R-1lmaZ4B-cP6wDxheXk^4tUdDiJ`rNd@A&>YXt|^Q4igcyu*oFIhk0kXIuu_Sq$dQHG#yfg1Tp5CMLEDm%SXI4V>tX#3lh`HyQPxZ)w2De3SZ9p)5&I#Hp)~B||b<lh)FJn-hc};-FPB&!DXO&$z8-$as}shjG)yVw=Q;X9SM!I+i@-9%Moe031C2kkST<!F5v}+Oo}gQH~KPG_ER;uRx|eA+}Zxi&w?+umruKxbAPo+c<t81MUlZTtE+U$RWYBRYagUz?*q+k-s$hEnz4|vk`Yw=Xn%vq8AiBrYyB`ZdI_N2jS3vs&3h?Dkw+6LKPtoh4r5(0PjnQxp{qomPqq2aLekhC=Ki@6BG~`-+Z&S%}zXB-COp4a48-qp0AAzl`rQ$IAVs9Ahj*_b_N18;km7yd6{Y^T&57rN&*`<w6+HNAzUz=o$HGfPq!f<>RA&DR<X#$Gc9{W%wu=0Ax3we>Mqfzeoj!;Ek>k`o~N`Fu)>O&GW{?nqp5y^W@FFu4s|<$;1noWZ7`n~3h}fJu#cL%+&%n;jxt0Y6;GH(d+w`YHA^p{HA-O6FYVRp81|-l(E7H;V}eU7cF-tf{(gYlA9RS_r?iuhwfAq24As$69eN^9C3MI0&ZTA|TRNCa6c;<YD))P_lG0{p?qJa7AM%q?N$AfDdm`!pJ3*TcsD9i+GsBci!pTCKUZ%^vQAJ81X`JrNF?@K#Rr$L$Eg=Kp6-DM4YotwKB6isz2WO4tZJo|=#>1OHLBNy_PxSx3=QH1+IGoGiKt{&uI28&TL?Cc6nJayat?og_k2su2{E6I=0FQpW03J><7P4ec=ieG`-NoeaT)iYtC@1N}-SrXaci>bubXNIs&e<WEET*5iZ(GE62;P+*^Bm*}4zjd4{7P*gVb+|{(<^b13?TSw<RqME8>V~aeYi$7?2M4nz+Z|6t$%?#wuYpq)Cs^$?_k4FP`jD%n71H7cc+RS;io%$Ur{%x4UDN5%&@)<#5cZw)2Whr0tya+N#ia=IEEVV2)Qi{t52eR+S2}f5y@{#yY#=<Qo$r1`eN_%GIJ)&buj77%wo){EW9@0UIj@vLsj3-Hf=QOS$t)|-wOc(V~Xky+^~gik2r$_OUhnv#*r^rS2fnx0|Bgn?r1>J0#TN(CM+@UE}66u10=kT%*nwh%(#WG7D2!|_k2;wf0gxCuK8}9bgq^OiyroT1zoU<X@KOPhODbH7c$cM%IC1j@LV-blInEMU4UYO5FhF0n15z?uP6f}NW_TDSz6}l({G-l>Vui>Ywwp$Y9vnmhRs0BrfBxC(IO=g?U38@*Hn7Ih`4JG0+i@>a#j)1>gu10pe=>Bn>M)d07clx1POauNJ5=hG}9g=tj-C=F1mvx?haBePi+vYenon~wqr8X4?Ox#YQ}V&UlA-%`tGyuEMSX8-ieoOg{46It$7H+FEO)S4#G$jOn6btGH1bFSm!=XvzKYst-TWFm?$d)0^dMg@;zQUX^sIjI{;;FJMPFOry(#8V2EGp%(MPCjkZNj8WzSPLsKAZdi?(7FW@T?Cs_|(#k;U6435m+y452qvLRZb`=57&$M{ZZS8q0}ecyG(+7V<Ps2;l!46z(>e`RE;w{Bk5s8}hcIePsP!PeV(caM!D;q+Mr$<%IOOCfm#-{w9@1{nG2Zc8I5d?++*k4)w~?xGs~@bkJ95H|L-r=yG$AlK8O0-pyXSCY9Jc)^a4Dw&Q8h~-xK9)j?;A4;X}T#R_iy?(TIx3_Cy2D%QKz=tvBvh8=ArXbJ&)LCQ8bp~mN)k?V-=@8$vxR|I8w<C_>-NY__50%B6*w&u{VO9-fB&=#w4ZiQ^D_f7F$-aTN3AeE?SAQHpeKlf6;oeNGbk!=0U~tV3DDcw;=BEn9WgZd7l5;h7#^NFe4+9tnCKWDLEYtZyb)N~wk#JBu)8B{BvA2e4vy3GR`>w>Wp<^x^6HL2<pu>@nI2-RlCmR7`(^CC1XEas_&&AZMb9|m#>_&uT4OBL*&-dBkERmg9oJTFZff?VO{gvGdiEa&c6C%x;X!T#j%`@b7kTKBh;E$Here2e>^PWBw(kq`CYP_>Ws^Q}BpRzk$7iBdk$-;p!)V3cs-WnSw4+({ZmCaum(N^Q82NIMI#<$;tC9A?5`UGV|V|E2O+8kfv0o8>+49pINu35|f#?l-#d3mbe9~W3sX`C_`4&P|nl~FV*&v>paG3s)z1<CphEzY0RiN9K{1~boa6_{xkpts?W!HEKJuw#OlN10=d$16-R$jvB-#PF_m+=!0NlqzKv(WJyhE+*D8CM?Ve%a!CoQ{+gPmEUd458;F5#r-5T!lI5Ej0aJgZ<(Tr=Rg_IcND~x^9SfvFYlXM$s3Exgc0C+U2zson`P+@zQWSLQTemnRqi<1fGPLGCMrLTmnv&irz6wMW-$HL)1&bb+@?oc*m$9DRsNt){?+klws_D3?+~gOhYiBP_`x9^ktbnaZzG|`>H|}FB2DuRnnARwh<R&M|HK}Cz<+E%AsweBqt8rlJ`=ZFE{Ny410VJqcTOv9S!34X16+bP$miMIoY!OvH|6uA`J7F`j<|QdoSmDgR+7X9#(ap8qaW}-!ja(8BselX2?iL+4&L?)^uy=hR6k7dE1_H;1Tc3+-UJ3rAvn?G;IqSG_@P!mMzS#ZyXu*EIH)<DWUTg=A~P>Yc}a+-lB-I0MHmsR1;y5hx*$=kJGQa#p9CiRhlPf^S#{3(3vIv#3Ah%nWT%FflvMx1#6rNgoG?F&X|{q_PUOv&TGfXPjg1aAq@gZnhezhe6gs*94CNE0vGfV3J%RA>6X;u~adO_Zp$W3)S&M*U;Krj!Lv1!H;8SGay590*bDkC~>AJd^_&HR8kefM=(Y-|<98)NZC?0ee2R(KyY>HR=Q{H{YG^Tots;;LAfEefKm#KH_Jw7>H4dia=#kVn+fC=OKgtgM(|CpS-yB1z$YF^~`&*QL>*l?!_5x34GOIomjFhTpicHr12RXPF5!vT_PELx#6E;l*Kifo@ll70_1IS`tj)79_UP9aLX48D-7{jnvPcFVE-y7Q}Zx7Riy6wRMB;g*?UA<P)%hijAW#Cvax;Lx8pVrP(9*u=i7)L}K!-AoyaKxooy=auAkL<O4KC<}JWA#)4zCL%VJ{6dNB#t53pbTdpbfp)W(aY>16u24_7iiOtmmXny}vM?<_S<iUH?_cfnAc@xi3Un80t(Jf&#1BDU+mxr$w-GFBIs)$Ox+zbc{WFqn<@9FG{VUe*{&@)OD11TqAAlN?FZ4V!F}b>MiN#MUKw)h0ZxeVL)NIC9y5OQP{|Z{w$LS8&b-?QVrx+)%+&(<(g_Wch<)cI!jBMUu)h;Cm(Jv>Ceyrp!WWYs}(0l0g#{^x3--7`#;TJDsU(<qj&xMoVYwQ_-La0LjAcdvmQPuX)R3a79NMbjum+!s828S3j)5^C+XmWZvf1#LW`E|g=j?UO^0&I*P8Y5O`Kw*g#i|&gv9(J)1JrS0%9>~Jo<yjT9z@7vVEF#w3LC3oux{!mSHDm(Ua++pqRHkLoap0_@<b3$$;e!aiM4Vw!m)_=i9Rh2j6s6D-MD}N$w9cpa5EYp~5-l=ByzDR}+{J?e!aDHF=)BZq5^vOGYtjxvr5|cTtqdT7*p?qQc2vMi+zuc?iGIK+)yZ2VI;e}I740|$!D<4lZWL?H2!;t0J4~~I4b#yBAm1RmVg$P1?FLa{6-j$jQJq9>nq>16HY2|peQV$8_Xw&6xEROn_7{}u1>#A6Rox;F%8t6_c7(w07C$)KwoM=xZR~m7HHh9`7bkFaJ{j}qlGicdN;CYkep~U5%5mkmVyDG4R6g$Td}H7^HHI)va?__s#>|R^F2G3s0UmXw*t>C~?+ZVU%&9>erzaSZiDO0JO~76C3ej?gUpf7kryT;z%JJSjpO~_-)x(xGPc~RIH@SA;x=;@>cfgLQ{|pij?`~)sV}z{{5OcBl4vNWsk&lp5M<2x*NLyiRCOQz;`qD`Mclbo8n7&^=x#*-z*$6K5P~<&}ouTS*@5=KF|7A%G4t+_mp4=1aW2AcWU4~o-qvu(G<zTFp9iEi3nVge2s_u_^3U;l`fGGfa8kfpDYKOd1E-(O8?*WmB!Hn2ib|KBO(%~eK8{!nGkf$C@d`}-tgaTj+N|{B1>goto0=vL$%yaNlv%<{@;0#pIJw(Wg6w#~=C3HF?G;ndDUZjPc)1bv>8D$C0hOh<yHyM0Il+jNi03&U&a1HCWWD6rO!8Vn-LxD{r&eg41>>%AE1FRz*$SSesW<9<?n-Lte5LsP!1c65-Ay~-YL8xLWaRB1dEs-(?M~a_jHV}^#t8oJOZOw}AyM5^#z$h)!p2M|eMMJu&G}-zx8Ckk8rmXccA}_<AQD$%Ag4pBWdh^PCoye8)@VgIbIhmVxQ=cV!1zaYEiTTC8cQI*~*fX!#K0=Wjd7wNaa#iAGZi=PwN803k#|&IEx$#&*?ATAbHXeiJPtU!ZE5ZQF2D_Lr{Q8g}fyV$d;ykB@r&WJ~$`qsL0w$qCMvTQ^Qtb!@kLbD0;9rohB2rEqxF<4Dp6n;9K(6Q!&JxauLhvp*4-W0Pz-GK(5Y*C;@hH*~(Mgvuol%avbu;M3>WX<PhX}~ARhwJBKT^no)!9RtSTvxR=IR2#d<P~T`E#lIf`~uYn}Q10$xADW146ZT?vIr!gm8kCMFlJRYM0*ss7b7sTZ!aP^VKP<vstf|f{y#2g{sNoYf&CoG7xO=!Usquobu_AGwxfC*Sr0qv2!g%YwUWl&oe}8al*BIa@y7T(8*RCEZ1aGCNr4sY7VRztxYn)1TDrSLNKBfl_EJ_{3x8X#fX_-*{mEOZJ=)Gct;<}Q_74n&p=}YfmN3RA;fPJI7V~yq?A;$h9dJ!SD+K2p0<R7SoG*%t)$u3hYgig-zY!HNwFdhQCL0*xaTY4#I!tsp)2ZDbw)ZKCxgmP4Gc$aAueDiz+<#LIk*fzkz_YIVg`aLZR63&dl0?Kd4_9YpTn3SfFzIJC&gIDiXEqEvjAYJVPn)Q7kPEE7QiEnUB0y}C9|%nrflINdYNHtXO+}TV#I{jFy-iMfzoVpyHOxKIzY?36u=DU5<ZKs15QbGMIT7PSP7ac=49XUlQHrdQ@AypZgnlHfMbiS7(WW~8uG4bqCl`c-C&vF$6sNjcN{kmc(AJQT~UwefFiIiH`l0MSu{aSFC$%cXrRji>v!jX^TGUuIM}7?6XY6vgyc{^3T!SMa&|$R%{yIAmR_6`8Qqy#0}$*3(6sVKLFDRN$5GEO`wkUonJskUwLey%x6&$3Yot-vxidU~3AWQ%ThJRthSIv$`$>#nSBV@sA#MnO0A?^Uy;dm9`!fn~>Tr?c)U_y~qg-#GJbI{*|C3|T@{*-R!~j865)khVr&!5U;)pP+K0|#cMl!>kS_kcK!~wFK^Z~mMuvMW0tcM?9hjq4rJa{tvwse%g!=Zu90DQw46%cl+|HlMD15UzA6|<510G1>4pz1b7u(<!&vy{uyP6gxMyGya_23ALnGQ(+KwgS|nIzi^I4xP5JI<=A(7Ey+hGKdtUdP=I&-B@YvdW1=;OSYmxrKdBgFkJv@m(~gs<}efsCRslx{Ir6Wisl6~6R4~ic%Rq@V&S<!tm#WD`>Riv-zT|HaCRatp5AWrX}B`nY37=Wb0CNdTUu_UA-hPk8Rp`V)c8ttk7p+dbnaBZfkz1N*NTn(RXf_*<T-SROVeI2WQwQ_92lUrg^=W-n0)+lPe$9g=)Ll`2{OhNszcb@=A}W}y~ox>ylqaMnr%Yi#WGF1nt%W)vdqPv5PD5b)s}iszt^iMGufx=*X#B{jWXaLMCbY4w+3_oj*pMp&_1ls2Uhnmh-y8mOfz<brE{4>FeS^|Z0FDttJ`jw!%Ev4Vk`Q0^{*yZuylb<$^(|g4jH<xrDP8BYN`NiE7AoL2@<cxFc#mfO^E@cWmdMg%XT)xnj}|(mJgY{s<^yTm#(1)CF;IQ3x4eY=nUh;h!uoVk?xF7PnY?Dhv!0}>+`({RZXF1K!i32Z}-sfEC{PV8eex;?E%B^9R78;m~+s}6H{JzMjrUi6_JR~?u!XX({up_JfD`-W=;TrL*T$!ciaX;LrDF*u6g3Qbq#z#cWJ&GK)#temizH_X?PT!O8BvU_nl8?*C^DwYi*qCbo+GBvmiI{CqgI%-cDH5Qp&Ej<zz5X+T~qr$J7Bpky$<x`j(LxR=5X8nP?<4hr_uZum9t<kD$^u!DO!B<x~~G(MU1yt)v6^%Gw_0Ahh~Ri0yjL^${010mzK%yowkI><SD8L9eH}1USgthiy+^{`&duy#$;xdUz{4VaT$ApQeP5x+aT0S>XTsWnrQ*JE;tG=v#1FPq%<vOpR!NiG`$(q3=b+No4`=`f*Nl0Ckom&1JJHjOOxA)IEizQuld(ml^;FueIF|Y;I=*44}-4m~q-bITMBB_V%8(ksd8?HmnZmNPkSJ;uq}_2d4?66I$9NBFw36%pOZ5mdZae>9&rcxmlqlfilR8=lE^0V%H_mV}ZOtfI3ZVTkF`q+FWZl=sfQC77HzwEcIK+_IXl-wXCMGgc{2BUzW;kao6S{3P^q*)Q7POpa@fjU2LLMN;jz(a5u+A^~w`RdTLT)Juko`+@o4RWxQvphVEo!NK?~aZ!$LB7%X1}(bzhzGvH}bvjEC8Tk*x49KKoc;k<<h^7z8w#2OqvYlgkqIJPk^)P{1txsq%D40b`wlg%AF^hI_)nF&~e8L>{r08#&@3N)YHFs)shN$g@@DYjv|P?c%_s1Z(g*tlI90#tj*m68rTDTHd!HGz7>6~8wG=7I#?=i1HClz-t2XMgi=h5-uv9qsdafK!kc?*o4;N5btjISzZTC$6!Q-VFtO5^ZIGC(&M~l8H7y83qirFi9`agEp%#gbzapF8sOUd;+!PJ;+@@f-EGEbpAm7ZF?YPt9<=Us~vS+2<MpLJ{AKfxsMh!zw*=0{*wZd@NuuM@UV~&2c)>0u&CxZWH3Xj(lR;C6-z7t?^Y0tTTZd9ZPM>{F2YTv8yh(gqnjKn+D$1gd>h5^_SfBkQLP_R&nn*9GC#4^>-g<#BgM#yG$=fhZ~@Q3OgM{{|A-JI=H`~WvBT=O3#%CArWV6$k_b#0Cv=29P%-?v?|eR;5X+|{*?!01cSzBw9AaKoP0$0a5=zs%esbD;hdXNI^^6{$(|L|yP!osu#3I$=FQ9b((wu|yqJ}`Jz$!Fa4bv&Xq8hG8CcSwmW&N4UEYhgq0IL{HYV(5hGQk-GHt6Fgu=72t&TXgl=v105uiDoR(>77=u@Uk5V!vkho7f!&c!r=Y7!)yD^!}9mnC<>2RGeO%*B~j5vb(G=z(?Wxz3g>_KGd@=;yi9q**hw)@*%jMryHm3%EbDl2vQmO0XQ*mPO)>tS~x0`up@Y2*lN1K5!L67_sntrq`#Gcgxl;LsuUuYcI0^1i(cwsMg!=5X!DH!%LSk9x7Nh)r&Qaf)N;__6`BFNOt(saA#ouSgG9zISOygg9kZ1Vt12HPs@xreDVXA)lF(zN+@~d+;Rye<B(uWcneVz&l1BnT3cPQD(xXZxfdHXXk@|5cU!Ch|=~vV?)f~&ScYjoz+jzST(t2Gny_tkoh_W*7iGB<kgrSr%R(`mtiP({9cwZZ+V#r8qJIB>#5Wk!RI3JLA=_WzI_N3eWoX(JG6n~*J!;kJu4)gV*=I3=2Y{y&i&=r$RXJcSacRP;Qg9f=kmtHJj<6*muEfFKa7$fYW3c3@}bSY=<P)NF&Eem5mW#kuBVy@hb7iUs^8!5&i{}({%uEFj(G{m=4j>>mu_#EDM)5U88qIFPhaZ3L?%N~m4Kh$_WI);q>ES3r!tT#Y{VnAozYYoCywHpWO9e&OYkl`KG8%7wSZ2B6f!FlqnwW0BPN|ezMEUMWoO?r?_oaJ(JnQhpS)!5%UJe_9SoTg?^cxjCIR@?(2aEFrw6?$mw#6v?8_89k7CMg1)z3j)9<C#G)#WYJeJL5-0?*?koF$&TF3NKP;$~5Ji`70tHF^0*DTn!??;2kr_Zdz_@lUFGxXJA8b%Cx3<ei}?n5kZ*#8W(^IY)b@&^JR~<On7PWYzlXMSjr}s{_6uH3r9z05Mr6uUQ#o;?P$QSW3<2DP79(R?P2Pm_BwHtkc?gvvB8FDUhBr71^UxX`;{Po+l8i%o*RIBfY<C)u|!50Be7NP=BJIebb)FBp;JbrsPkjBbxLE;ZnXyweZ)aR{8u38Iwl4|&1{TkV2`9Quv9WXJ-AU?TJv*2Kw7-Gt|a;(D%dGDCPHhFCDUIYD!fu085XAhiZCylxq>z%!qj4Z$nXO)X$Z1o9u|`+nisr%*_R4h<U?46Q6WAf95XrFtCzs8%GT@u#B{>{^PXf9)?sGt@5!M9#(~p)=xQ10XI(n7+B}hNMho*)by-SR)lyBP7aFjC##Ly$_pi)<=@o7=L%5^erj{{V=DZAN{v*^txJ~I9x$cLyC`IZ#L!I-qj|<+v9dll^a&+@$@?cloSRnSCxyL<3A-ut-1Ow5~oi{`(tU3YS{Hzt|+8?oH5_CVeNF})M;Q-JeM_%8ff#%Rw7MW94Uhf~Yn{I8#H69sKT6rkdvB7w}cGVySnM>p7`YC!qFEo{T_ZHu@C<|#!9lS0!)t*c+VC0x1ql~G-D720nRimFK<y4tbg-#Ig2iK+8wNw<S&ot-$5^llKL;rPPq_!vJazVFqne$V44%z4h!_K&FqKhN3%@U>t?UH1U4xl?dh3Y*^n;+-{^N49E0-9QC$dQ44Y(C~+^CQyIU!Q3OVqSau;Nj5<xF*D4jq+TJfRPRbNV`PfX#I%xZ31C9{gMvAm;T3*Hf(~`AA&U~;A%?#`A{n(yasjdQ`<Zg&XQUb9RQ-XS4hHP8C1u~4f)e^tw=+_l2=o8J|4jW?mr4=AeF@=iZ+C9KpG+DZPl?>YD#(?grqo!%jPp|y1&hvnus~tTG+qgMy~fqzQhiNlnT+`olB6~Qr@i%%sG{R6CZrAmfn_k=)ut1qC99JV@c;G#6{x9J<gSEUCAOIqm~vFaHLiqbWqImD9)K?f>|(ebHRSU34)irMS9K2&DW++b!3U6{KFX(0Eg3V;IQ|{4-2e-B<q*a1rsXLnuhJ|mKIqg^p7^eJhhTj`vExgKNAu=*nsIQ1%X!!L@AXpt)*63fF;WK`QVBBvd&SCV47I{i1eGH6X&Z2_JQCKY0u&iYr~B=*Kgv?=7NVAEh|e?Z`q2r|1+EovIs8u&<FLlWA|zL%#0*+y+*7WH5XK%;eEV!xolK>z<kit+E{tlD4=wOiluw7-%wgdnHR5laq?%45^d|D-(<(E8&cE3PPMiGY<cK6mhfkL2{F%w@(Xw)fr&V`q6Qi2Xso5w-cu1-JwW`o-xeQ6K?+%(RKDF-5->XffCQVUDI42@EDjR&qyF+2%eo0wK<2rU%<du~C$rrf2GlJ)fT&@u*ilO3Kr*quv<TbZI=Poz^LBCsX8sWWjfYd*&{h~vJPSVBdp2e~MC9&ViY!MnM31oNSY0NbanQaGkQ(wqck;zz+U+;QrJAv{<J*f{x)t*L2W}bNB=4uEa}a@P&$XWyW4~LJ{<FXWwJ_Qd@_}O~cxOSv`f(z6V_E<<LI6)zW6amu1rnK#LxB<<rhi%|)Q5CN+E%{)j4{dI{6&Gw`Aq~AM)}Ziy+zwAWR^0VS3sf;TPiwwXYzGyW<gk}x+Tiz)L1w>m{2PzT2;iBRAxfI5lUmpvZw1HPUB60zPCO=gx;l4>lNtcliL+CQgT`=#9Kd1u><__?`P%8K`4mVI+b}-Qa)YoI>a12B*mL+hciT)ot7{B1FEqvNcev>YjzpDe5@hNDuMG@Hs%xLOj(_l|4kt%RRSc)@rYI=HLF75-jfGlDVnL^0Odx7x(c?~ktPMJp+uT(8;2SC3Tj-!Gc;`EH~I9j$OkB^{lkeA;lYa_?@~01-1aa~HH`uwlvk*Pe;VrN2P|j;r6-@d8R-r*9{M-Eo5KEooRa@3($6F7&y_=`pMtq?9aXmvh#+FS54?Zg86b|(Ob)52vd@LOn}?9tJrV^vZ&ifn-2mlz;3J44&t0ybhmM!h8B~)ofLPrijDy4U@G?eVe5KZDTE7zE62pY;y+&oy+B3nou)LCuHq&RH={TCsw;a~Q2FiGmEAv*B{Y}2RpC!rCTD;b&4XrHM6Y1~Jd+?f2`OVM4&t)x~jb{nFof}DSD02rv9ov=<#z8$z;ZUrsW1=Gp;7CtEXvPmRjad*gu;f}u-brTs-)~<A_+l0u`I}+jm>3=_V240h{U9C+#KGZ;q4qc_f_rKe<@0od)1{B{UPo7v$aqN3N-4Uq#+>ediu2=T>8)EJj}yRET$mVOSAy-YrFn2>Q*~euPlDF*B6{w#pje7RCvZu$!_bJ#!X#HvSo~T4O$pN$E645MK*pzM!0H5b<tk4CAW=jbBlpTNfdSc(fi>hrC>>%eN3#GIT5xw@u|kZv<H<^Ey(=!mKDgFMagC5kEQMix^mn$h5g-dThZJ0QC7vMLv^q&0*un_Voik@s<$tQz-{ub}rg(PoyLtv=xWc0~!aA$uwP_HpT;_QxH&Q+gK%fmA9(E(*#HTF7O_53~q$MFb42VpKarXOe^*K#ABV)loYwv1uRi^Pks%8V66tSmJW1tD>QcSRCFNuFtVjX?CR*5Cogt|#h*JfQd3)yhY)cD5$94fdcUVrS<@5l?KkJ?ym+mr#pa1C5+1{sv>Fmk)u&C&#3<#{pJid{S}Q_i`D-v$u@{HM}1d1fCO-mYP<ucaSu*EI6QM99irI-us!g~=s`tonA6U;DUCGOqF+#g&POq##rA1jBQvLGm1|zDblxc28G#3Bn?JE3?x-AnG5!%r4Q<N6Zq2y9v9`#^SW>VP&Cu*pLH9#}51ulq=Vr7!EVPWo$Q@aj9}mx*JeJX5p7wfX!N^K>PbK)hE~`dZf#?lLo4S|InlEDAsw|_)7UsO7W5(?(u$FWRg2uS*+Ja2gH85LE0>89zLxNn&~`mGY?BQeIQA>>o;KgrmGPv6a{Nv169sTcg?~v%CJLDp+0)DnEOS>!bNTpE~Fp4;=@18^Pj9%{`tuPiE~Ws#Rr<8qZRQBqtMaH`500a%xKUfW0;KpKH?~mj*MkCt(Bp9+zvj@&H#ws1+ovBCA3Qv>J1r15#|vPb;dmfA4Q;il^nJ(L3wY-36&>Y=uyGM-)m~Vgk3oaI}!4<JS~m1ZG1v;5WZ@+frep}KoL!6_;jeE)Ohz8(6`ak&)E``aN&VHo94``Z+nH@Fg>oPoX6Yr(Z!)J6)0`D#WcnlCBQIY{rM6>iM>XH61OoZX*lW<jUW*D^>gU)?q};8ZxL&+5}<qwZmov+@8Sq5)DCz41_Jn?Nc(qi<$~Gq$79WKq=Nj(!gD8@m@uI$iPedgihhbX-HGeMs(23+9XNOs#01&gJzr8^r$}e0(I&Dh8aAcN00@JzK4>9TP0%DJOy_pExz=KH1VHTZQt|_5q?BPHlw48xVpfDTGx8)x(CXOX02}%gd;MBdt0oQVfVV)aF__s*d9z~#*%U8#7Jr`z6^{(l*Me0>kp`^sb-40L+=|h2GV1=0rZ%YxA0>$t5Tq41d$Jz|JAw4A`@1Xt`4yT&4L8=_WlFWY_se0Q@Zf~?(bq^W&?`wMLkt8Z6Hiqt{XP`Mw=I%RW>6Z-l255{i@?=q{h@VqF-LbUFv+`iMM|*4o13pYmClp}^gaQGZkaUj+UCr_j>0a>qrF33vB<S+Mgfvku${{i@*AblcFng?tZ%ZVlv2v1$hNefR$vAm6Bine0E_^I052w1X_I2bp8QOy%}!H{cSEe1&a*2;sl~#?n~o%y%|D`&hkQSxeN3~yu5)8o{hgoMFY?j9+YhC7W_*{3W<8nG55JnbaBeR6tHG2|<75S8+AQ4$vxOwnalDl>ML2hn6K^t6Bd+e+-q)4SF4etQzNaO}`TDLBhg_AKd90f?Jnlp;Q6kK@X{9>Vr{x&eT6guX|K2Vt8`d{-9KP63Hl|Oivq#(4JsUF3OTFsY^LG&#Oi-8zfCDKL{D~GATC~8o09T*NyCIp_DRt!6k=<RfU&mSwjpsa-^X0=9#WDOlw02+2hEqVYvioW>kGahmnOeEZKYWFh{N+BIS2U7ci|vRAQddg_xjT)dfAcuXFgOCYin;FkRpZRv|68A{!M5e~^e6VeHk)a!)>e9sdFT65i$fma>yea{S!-IY2+6Hx`|Z!=(k!pe9EZpU3cdew(xG}s$LPb^>ZjRocZSyMVNCa}8yZ9#Y5e^=KBUdL_T8C;gy<VHK3`wk$3pLaPPgNGMUxMx*BRM*wfZn^{oW6Gp~VA63uHmT0VN^yaEMDsz?HRmb#X5a3cyu>zyuhkfG7#H;%h^9&95Wg8wOXa^;CUT5&GJ}(GbzW;oZvR|G(XDSM_cGhJaz{BNZ4$S8vihAkhJAU<B$XAq2pr*it|+SZYI(Qk}Q`Yt()H3e%fn`cJs~ygG4;tatUTX;kO^VQue7Eo=;r45+kwW;KEWb07c=3<t$zlDS|$+5!e~;0M$|36_{9iS3Xpq-8i_C>R(Z02ly30uTV?90n`d%=@n3q90_(THu`Z9b4aqNbrB<p*_sy7D@+rgwTWeItDT)_3?8H;_UvJAjX$fCEkPZk4|VzBI_4i;Wn)bw2gyYh@ilBl1;hkzMp9p+(^Pj6Df!9H1FbaMZzb^ku*XtM6M};COhI+Z8CvE7R{o;!slZK^^ExG^SgoIf!-9<H!xKMTW4yHUc+Xlx$+)tn+<Gotr-H6LqE&{*UpOu_RRuGnq!J|dn3kCR(%(;eVW`Gj>qO6PSBAnL_}!R@9~pDo+%o41oDo{+pwnLeZiwhlUvAIw(}l^BO_MNrLj$ZCp{uJ$7+>>f!{mh6-0rm{m4aV3^V{+B4s}_&>z}F0pDUCD$5qp+%g=$Vci%{D%w+3bL2A}>{fmbPtIXKKyw|)Z!q%W!0sR6^~7%2Wn~02GA;h{`QQ@-sLr*DAxW(B97<-B%TNYEfFO0mk^is-qDV<F8yM;Eu9GNG&Z0M3Jf-y?4wbD%o$-E5!E~jkyN30;cJ^%g!L#p58AzBVfbZe7DS-7Yx@DrS4#E`)nHYFCv>vdHz1;eYx4YSYCD7GV5A(sLh5=V6_0l8FPB=DX=vHkWj@R<S2pY#XB;ieW?wUa;*ai80rd%^@Z0VhnlOioTDiAqI&7Vsz;G3FvToDMaQAn=pJ<+8o(BMmR#mXu=h8nZxd_i5h`TP4&B)&YdpA&x}L?~7fh7MZ@yznKs1aN%<lq4A5W7Np5fNdsUDyDAUrs8+xs}&B88KCjTBi0AsbtavCPQ`N7tM*F6?bsO$QfYM5GL=oZZ8g<2E*lT#0*fEFX+QB4k~XiHyl2*1ETo~JGGB;cAX$GIu*0BGq~b1Z!<YgzMgfOaDpR<fSu7Hhh3$FaQfAH85)>KGT-Ry_TQODwE4&0&2~xRokh)c#8IpoxeCFjy4?P6aTw!IumqqH$-cZ~AnjRJW!>qpPyghIQN+pQZgnW8?0Yh0p%2pNSNT^gpA^|6QAF|Pl3L;Gi^Ktz{o>zg)bOpfdBJ?D=@*%(-PCkVeR<MS1^IGK51X^5bIM-0_A`OYmN{=+qU&Gtxv(y}FHz$YjXqLl#{>ve#R_e-J`JOmOJ3Nw3{4J;sqheH>B}`#x!5P1>z$jQZz23#tN`~*b0#ZT89or;KPod)NleZm-4ELU*Hh`J{S}Pl3Rfw7O$|B_OR_|nGbuU}PowirTAt5OtuWT=<#)MmWG3=o|D+NE8tsj6|?HUpY-OD5T2PN`#Rsk4E)07^7O--L+>BNCu^1j)f^!OTxCEA?jH41R`B|9E3i$I)y1b2U|Hh9Gg@zy)$?l<jHA2`iVFB_&7TeleEZ{{<snbNf(eX&^5G^JdM)zGjb7LptwlMCLok@+0mou$%6oNU}?zBbOqL`hYW^UNN?v{63!5$P!HOm&H|xhcfRNDP`0cw(L^wN7qE9pE_Fg_(_FE#x%e%_-wNgOh74e^t!OKWVJTJy9{z?X|FjjqR=iO9iClshpmC%FRtO6(PEJ*vG@9ypv57@e!~Fa6FYdKfxvnzu+hxB<i-|xPgvl7$qg-B8n$k7CC`|T`N&{<kko4ver2HgmI*U!HQnhAa*}c&Fg5-h~dS<&e;qfMCtRmeXbC~3^9ax-c#xme7tFC*?`itZh}rnvg-HZ9orlG$CKa#>aK{>?RSyD8>!>UKf7<8hj74Wu~v-N^t}j!^u+gyS_|>UY39^mA$dQ>ZbWmJhd0GL;=RA+6*3M&e0Ji3$7<1IxP2Y8Tr#NdMfurr9R;njD|l3ZZHsf8s;TlAm-S9K3pAh5g)+RrMBC$I%O->u8?An|6Kn28Ykw4Nob^M?$oQIruR<vr+QF8^SO<8ZQoSJJ=I(GY6~5qU{BC*Kbj=Y?Fv~3O<tOI<yyYCA<4Pq|&hM_Wwim}>b|p}3vk)+bWkVp3*29#+MPXLgVn1TSn)nc$VzTKEZ&=qJ`K85&@~HlFiTVjn?Kr`Et%k?v;I|Q<$63_N*qHnu3W?|5oUk&mk>WQRw6Ny<SuJE&b;|Vn5UsJd%k&F6ww~AsU~xp|0-fnyCUecm0O{kxpi2)KF5ic}Y@*Us|7Y|;i73%%SNrqwyc-B)l*1uXJj>dqHZ9v#NkZOp1z~V!P=x_<1MKnG$ddR}O7Cis0#hx(rEb;Z$6&&0>rcCxqFe+zCWof3HZ-cuEo(ZZbA26Yk5CH}Ge1J$<qV;GG%?%CM-ev22cfMoq>tVv{2`kn>}(`XC5F50$)f{HY?(PlA@gJKByF7f5*fEBVHkZMc>yZ9)`wA2sv6MHvnf^!Ka8-w2GbWk`j3!jwt8Ex0cc+}LC}}*+`#?E9RJk@^)|(1EAeNIY><C&9IQ)go<1g+*aoHcJeZ)}W^JnCS@-Z=gXbSOjxRA?;Rl=`ueLgy?3huvJNV=sCJd5IO`(ciRrX`nVxB8QCnk;U6-ikBDD|uv%sIs}?6UtOc15Art&oeB-g^$E;ZLhYXVqDd+#*RL=0*&_cC1mdT-@Xm)1=L|ij_U-7{iay%)?Y*re^!xtUeC)2{_8k;4WI+#LS&B==Jh{>JK>I+6V!?gwcerTO=0{kGf1W=wA$z*uP=f7a#4pd#>#wtRkJIbF4s-f$M@Yo}n<aNTY?P!%?t*q+ZgUHcT|u3BE=8XbXT}(gY!QiKCT^9>0r^1jyvBhm+8n!z4441T(h`<WLHin)qcvi5AUmtwa<r>tiyR&tAA8x0U3Lb3Y&QutKmX#QjPg(9mM5pwO+V{v+bhz=R1UDEx+X;CNPX%^<_^By2{lj7NM*XS{1|iDKF|1{o^C9YMA^BN27=awjNgW4`gH5m=k2cRT8aMRhs(Wm1C_E-KdlTa7nPTpN4O#elS-t6*tw+FQ7EXtiNUmB>&AuLxvi5Isr5_fIST$85{UicU>fqV!@1=+%S^X);ba$+edbT|cN)PV}QAW9&ShEI5CKgPyeSaG%jG`me1pT6jNPw~&Oii%eE;4}=80^xB?DZco`FpveRnkVo7lmJA)UW7`eNLonL;kLJ5kHv_|PFK)*FA`f<2I!;ST!+2jz8m@2iXiiLcUV}XX3f~$dpe{HHf7l9u#Tv^V+mFDGx=S^GBQJV4@gmD7`vr~_zEg_EF!AdH!tAfZ0X+#3uM9_?FEFk*V^_uKt8#uFAB_o&Hw8jqZHfJ1=QZ36!>A`$3;}|vpz79^HKqX?aX^lfp<xaX)p~Z)x(=ll+iH$w;7$f%gzu)(%qyLCW(Ez~UB%-V9NtSipe-%PWY#@$M1_`H_ydnu_sup%#){>IvKCWg!7tz>j!)sjzWNPN1N+(U@=apH`58Fl4oW+v5W(u-1GWsz)0m6-B`WW-+H1&tFgGAb`D=C)1#^mP71S>bO@y0&>wG9byCIX%gmDXz48Y6=L|F+3Nrzpts;H${_V(|yMA%VFr`iu9Nm9if@a3gCm0bE7&0?q8$%caJO%e!H!KEACaK6*>_dja7JbK&@N%N!Jd4{wVMS4Hbfl|7NHv+fx&6XvsBVd~)aq{v>Kd<x(MgEdneLN$B9-(p%L}oJ6^4y=ABFRN-AbMmYj$>8!`uUATQ+nRCc6r?|gX4g2BVDAn5x-lFT6&k0y?>|UQ-ss+X?Eh+f)}byuqq$WK>-Gaom9@i%55I7z{d4m*&a~*r6XemWY$8SBeljS7wbS{WBRxz=_l`Ex5x1o!!V-6;URt-In*rf?}w<zAQIhY*2s8k1sXd^JWb{%WHNcV02LDHy$EsGNRTtj2!Sfi#w~c%I=g>7NkkTYdck5lNWrXP2@>ijH7){&(6f-#cb7?-7rItr3d9B)4bKxB8W2V=IAVpkYl1c2!J>ckI{@nuOyhj}T!OiFzN;*40k|;?6SvWTunAIly5hg+(57Wx{N`Zn2QNM<maGUqmwWQjVz$1moHRN65Y8pDS;{2OC;=-XDiOR=Pr&i!ofG3D#k*E~?TDJbE={oF?lcpE)y@S;Mc5q8{|2XGp%0f8N>ulFCeaLO&#qm#n732jWgH_5u<z8o(2ZxRFFo`YhZziYonPs=_NZM(l(^Y}Z3<5PTNdb^Uj%O0g?z(*>JYFYh!i|q&AHJ|GX-Y^m%BCH)&vtS6nPjH7~7dv&@JGo8Go6>$V1gs`gltzQ>*@d*jylbONh2ZEtlERR4EH`1lAibJ12JKyrsm^K4AzeBHt_kF=Nk)5cRHrX@cJyv{$T$-Fki@5t#s;jco98+EN#vW3Oa$_+<f@pGdb4u=(uSb^FfaK&{ZLF`58S9fdj!jS%`Y8X`{X#OIEWyprw!?P|cxXpGBw|Ao&$Mlz86k-TzUxkB;Kk7pWEN8|z-rQH(bKZ+{3q={#jm{a_NG`%OTsyteu?cC13S1PyANr_t@@7t2cF#aW^qi2G=ukIV)(CK(*?S48N%P=8>E2WMGkPh`twGBLwa~>>_PXawLFB{a<Z<efAmMGX@VAt6jbVOn#afXCo!Xq_NMmWGsN5tWjm6NZzc2#w^C=7TkjD{H&K(XZ1J${wKXmOu0AXFlc*u`vtzuw}GT03ZA5DTt=Puq#uq&+n6{(;R31cd7b{KCnMp$+B(`vO0S*^Mys>Z;fTD9MGxq>#hIgcCsppDRX0ev=v%F@8z!(P7!11w_TrYKs%KXo1VX%m63=SeI5afvc6CGnW`X)Dy?om=i}bif825W9~~}%?U4sMfWddJxnDlmAX+j9gGktcO%?S$*-Q5{BJ0%E;{ax2m)d&E{^5GfQxElv%>o8O6gy0&TT0C0a_WL7m$?OJc_ya-ziam+0@Rk18vOJ6H~y!k>iC2;yzGjx+aPmEKEC?Bpf+?lmt;yaD{V3ZNUjFlAmm7e$Y{S|Kq-THQ>~)LgE{=-OA9VYc{L4b9nsUq&e^K01e#UOf7Rfs_mOGDBfIHq5Dz%t|wZ-{FFm4Lk8}>bI67>him_@Jg$mf1L7_a)Do(+3~cI=G5Z2^T64Dj(Ez@5v3A>qa(9+uJoa!>3nQ#hm9a@pVF<?|--`?QSVwC`xKh%1_H(6&FcOklEY*o#30C?y5`(*qk3%2Yc>v3Hu}Y@v4qL}~WMi-qpi%B>GB5VaUX)r3j1}_5cVbgSjVG=kS?tSJG#^ra`bX6WCH+NdyQQSUo2A~o@CR*Qd9}pzAkDYHCf*(BBJb7$j>a%la>{Ss&RpmsjS+~c(vKqOsD=@lL>ql>usqg$s@u`%*2umw)kv_%wZ<SeDge?b)Q4lnp!3twT>9JNRWw(}iLM@HvmB2TRQB*f!I%!2R+=BXId!%ee;WTN3xH>Nj#!$C>G93sQB;Vt9kDkrJ#}?pkKwx(V!}hIX1)UOC1-Sq^D<gZ^u48i@VD8gEpw$#mS^g`+By8x&yKjI<CXW4BQ4zXX)zSnZxss2jm5_PI^!}F_2YtLFRgNm0T!pAXI}Il7qdAA=^FEKbuNL<PPEyzs7@<g=mMbj4M;c=qbSWN@>oFxD28eh1~d;SXZwa<O_qX6=tU)$k?1;|Kyyx)$=!BVwf&Qr_gTnhs~T8$vZddHiihFiYiVf6Y=ogsjyQ>Qz$L_9A-^H4?y`lDn{GM;1rJZ|5+9dN)V?%BUkiGEUXK$3a`)D44N^*D?RiYPl>!+v;(7jsZuai>Voq<@61gCGb8q>#>PI26xNTH-8<;=fflhNYwQ9yD(XazF3U+JgqF1<ogIAvLbhyFRQ4Dh9Y1h+?-ql@#bX(`U83R6Zia8?>ndqorHDM#02>}8tl}{SV&iwFfy51zU4+CcS!FPj#{X#|Qz{&|o51l_iFRIERPYOuyxq@rllV(eadf%obA<I)6k|?Jao;3;jsnG0sufZuG|IaT*Rmk?ffYou^hC@JJoz72B<t}qobbVRL5VtE1GvAefXrXT;@9Jpkd9)Tk`fQJkxzK60$x&l6k8&ElfeZv#fWf+$4xbF$gkb2fUm{v*755Lmk4gB?z+-0yq&UC+k_LZWKSm)H$IX^*aS6NFY4X7v`#@o4PiuJDJOWFW6t!1%mbF-6HCp#WI0OVb?GV5=t|r%|CRsp3qad^mkY{XQ2!~TJ`YvA=3C!ob<L#pKv2<S8zX%)&c;I4HVy}BCx&$!(8PAb4uSF=sF%qNg1Z@zR5|sG+Bqazlru(<Nb~0FW0cy#+CD>i*b^%AV(%pm%>!<R0ZAhUT7t3X}U)x|yl;r38=5>V$2g9c0jq82$ynqQ-*x*CVbE4@QG?e_mshcEa1fuqON_*>zIjjM;?(ky>XKV5g*2M8YUj&hy=KVEmYUd(GVYoR@gr0?dA+g<thCUK7@jbV~7{o8Il?_@xeIv2G{|I-K4+b&RpGTuBT5mOr=zmT5s}m&xtAL)~Ihgq5P($w%gyDN`LfA$@H19Py<zT<lbbg-+6QGh;E`0#2D<0%#v}Hi{SBj^zqtx-Ez9lz8r`8ST)$scvN52;;Ck}-zCd9=;!Fc=uTky0PTo4OOAVFJ0Y`4|>8{fYv7{((m)t%%HkIgWV2>RTXMA^nEsm`nxUt6Cd+o%*v`Ji@?3F3FMQh^<qU1(;$>9+8*kjI>kuadL^He~v_{{pN1uO`R6AuLVozlpd^!fP)s<ev34xty#+D$4N2Qnx@xk)8pS<RGZ+)x)pZA`e5ZJRuv1c=S8cbLq9AkPc?BPI~j@f$aaKerE3Qq<CfCty|5Mh+Lw~C|aMdb<8ZI@?s5|)ll3`HZ`iRLrh?po0p2H8QVgxeelr)<jhNoo*do42G#JZ`<c63HH|8$gUS&f)*v~?&iur!XgAbf>HE6E40VAv!uBsod`qRnEdz|$A$J!$E#XbYY|?r74wia^?gbP-sG(gFm{^=K4r-W?|L$56LjGZ1TJPYJQ@%X&y#Ix_2^n3t7(tmuMCu}C3bdSKYs-%&nc7yh+iliHqoi<iMIj=f%QZ!Z?IR2Uj#^YHHj9Xyg5MS|5(=a|Pi<&L+w&_6K75#nQZ9%J?xC7OEhy0`*aP4oB$I0Qx4x-HoP^Gy{&cwGW{k**RoDGt9y-*tWMIgJp=gpX@(8@&RHTxKG@x6=^y-OX62J@j4u~{AaCSvEQ1KLU>O1DN0@IQT9|b-jN%^3d6jKnTFRyBvZ{bwlA&&OVF2=fE`1M;#&BhP73f{nzR9zQTlrX%86>|P`)>9L6zFc+qXr!9p)(%<{;8gjEzUZtMfOGB~vmDG~VG*d<j5xis=}o`7Hge>7fKQ9a=!3mCF799^Mxb>I&;q4MGq5}D8#oZ*+ibZ9`7fQ-m%ld2?(|6lF;FFzKh$3omr9TZU%M~vro%DgmXK7~sbU(!Vm8xRVr^a*8D99Lh7jT)3%&V{i>Lt5TiFKp*qUvLU8xHu*zZ76+6><y25}6A=+xFI+%>0FAe%LhAO}KnBZo22@mvj=Pig<IB`KM&SIbFzlR6uxdk_=4z!Nn;8~<?~M|;TAZNC)xf;jFE89xX+MVxvZHZNoS$dZVe`@}(vOfn@Aq>t0E!q$NQ{aV?%iYt_cJUlNX1Y?WlQE}%SVFtYM@!|M5JHL79QpF}@<C+257mA?Zk2GsvW1`PaBC(f+zll=h+-jn8kE`=qMu5Pw)B0tfR6j$DkxW1HWWDC&0Bv(kn<Po~a$x}UaT&uP%|>Kpt`5kTL#JipuVcAWx-Jg%KeIpyWYk*WQQY(G6?@)5AnU}ypkoKieeA5lajbc;{f%qqR4fuO+F0W2{le9I!*jwuMD6mMTQ$MTaR1^Z=JPoDpFD|+JoKTLv#McFf`I8oGL-`2cvR5*vJr?qzD{6^9E7o2Fo2RvyagsVPs>(9PyiprEGO92b8X9}{47=Z{Y*HU8^%X}l9O;!If0F^=1GibtmzH)eLkqDhbItHPQpETBHWL%-lKzqyZ3G5H&(+uFLcG@wRun4ox@9R0UUCa8_Nj)BQa0Dz*b;sw48fAQ#{6nP6xS$6EPpRm|E8mxh_L(#=9mXvRvZTj3NyGYC}pcT6L^lSpQ}#nXurn8Mg`^!UKBVaykZCoNp@Gf7P2e$=Xo$>x1V1T~-~UydUqvxtT3zWOhptaSzyi-FLTwcmy8~P2&*m3XNgE`3eL<Pi5=Z=!F$5weMnSf``@vC&~<aKI>FBBmDsL5*GUTlMbh9Lt$o@Lt(m@Mr%t&4Ueoh6%dzK@G%!(L#K%a5c9MI;detGFRsoP?S~ZwTNA6|4W)#}%1Q*BES+KvO8fcgB<1hchpF2rZViu#``DJ$3}K=6vmzoaNT5*LHYm$Iel^P~`K#Lrj+?$R!BmOgf?DMkyshY|uhH1;j^)&a2#y87wOe|7ML7n%R>Wb=*$>!FCZ8PTBVcneZ#p5^^_v4mDBNn2vd&MIjyR%W6x*kr$Vvhapyz2emE>H6&6N^_h-d$YDGc{<wyIar&T8Ghri9P-5Ym^~ToPf3+w-Nk7rwNBm)xLiSfd$LwUl}+N|oiRYN(U~yk?)oUx+Dr`zcBl%s4G!)xn#GNszq~;y-{_GOzdxwlzk5g#!!|u?N4VaTWty@J0klZ7H|J^>Ny4e3&fd=M~bWTuz=IPyi6KgnTqpP;-cxBfbzy_yJE#ovqtDxB8%h6&FyCjK-bywyN>coscj4pr`%D4EP?@i+W|3$h+kJ(1uI3I-1#&X#<P6b)*UJLQo;S*T5_A*4OMXXkpCGXpU+U(GH!gGF#sf=9HX-bXu(@Q86S$n;iD)ulx!d>0slC*ifdc`m@0z4)H7PAXbDlg$PjaA;VwTv>Hq4xmEl{;l6m%8WwfMR&kZ4OF1<X`uN*Ldgme}>C#kB+6`;@*K@Df$TMD>fmq#KUkd#tQNEcBzz9V_l`h)E`HK~1^Rl{q&=1)6@K5D@c@k}T0%~N`fSrANWCFBE;t;no6-W+rPuX0WEpkDjeRh>y(a$Dj7LaNTA0c=$L2gOi%c@>{{O6U&uvu?F{Yg#N-R=k<_+h}#SL&%bN&lO442e0_)s~)gcfIVUSuj}(E0_j~z_S2{S8}N$dJ0yiSJfsqvgi_I?St##3c81u+kpc{q`)yNWWE{d*zH`c5tD6(#L{viw3C-KkH|$E{<Mer$2}Y6Fj}Wu$B__lpbz?Gx^qg|_Jpk5XFYONk0f{>Ny|qtU$$GQ5>$iF8Ijvvu`bAz*<Hc%9W~auEw^Ukj2mf$6VB1Agl4!nA>wD_Y_WZ)W`hF|A55wCHf^1@WkUM?Q$_wpx`BM(l@T^?!YT*B&#RR)#ZHZNO5c3<OS@5<u0<)ILLk_$h+dfC82j11!z=Vo{(cRT+$vum#izV1CiyQM|JL$NanXgg;yJ>Xise4nEaJ!_oNTY><iT?id@qNMuM@Ozwlm#Y#H}ReGbt4=+a#H0>ywP=Pt!)56X5`O7LUKV0LF5E)8AakhH-=<y;&>u(H{@{Il<nQ^;;l^Xbs3DmEP<_u1T(Q2Wk_O?!C<LPkBGh&!SU?sK6I-e-r{22yyINYyhw4E^5rwjG~08AA=v6S76r1q^>}ae1qdV6k~w_NX2^%i+%V=ZpRqj=;Y*~o4#(SC|XhN!<`rU)Fz!c-l$}p&+JT;(AJ+{A%<3#_fuAqX$E)_%{aRfL134GNai+oG4T=g4kSV06OvNoGy;88V57eg6b(sbL+jgc1(t*~lA?3y4i8w*M*{keYhVZB{W=UcTo023M7FGqFw0rw2Q6<!Mq_2t#<Ea<x@MJtM6W|9pu;QCs(TEL){**dKm$DT;yR$;*l74yeO?F6m_C}P9xZibAs6Wes|)t#dyu9fu0Qtp=2Y#r3-<jHBjR{_p)F}2BDyepL{sD+r_i|EUPzdaowwF5&#RUHSr%{O;Vb^I^z~=ECVbA8Y{h9WH;=n8a*cdZ;Hg|I+UVTKNE1fk20Xn_%KB?GmZ9RF)R+nn*K_khPaddMf)OUs@C*M-4P&>5X%I6P@UAC+xb|tYug_pg54>$$M@wf}rx8StR)WIu$|!GbFM|^%KNRL$m*C49OC-RgsK1|DFqGg+cEM{_Vx`g5LM`L*teG$Zn&lH5?6=@F!n{Au7#UpyVvn7vq`{p|yw<m6fOK#xT1wQFdqRb;p_aJEVWo6k1gkC31DW%7Cw-v(k6}Orb^mIDo4m;ybpV4;PvBW9H;)I5qni^rT-*|0qr@lq+lbdRtGe#H$Y5yScS)oSghvCS7pp`k08&Dr2spr1x7Gvdxh+4JdwW-&lypQ}*Eb>Me?#sKNR*-WE<D_X9ty=PZn>K)EC8Mn000w#Z$j$@gNzj79j_zha|ct|=q>rq<ReLtcaCN<UR}k_9cT2TRUIhD;VEabdDd3*`YoOY8ElDJG@vu2R#$N811^_JfbgQIN9K|aeXQb$py`L+A#OhL>?q8)z649Pt32-V{Q|ixBJB8dpsjMCs^E(<=HZ^nE^kj#HkE+5!;^?LBu?*#Y^iO9QSx*f-7a=*X%oiR$u^I;I4``t6(FMZVYZ^jKSpXOX1o_9;yI4>1o|dhC~rWSF~nnS;xVGSZr^60H4Hs%`AXE=^`C@Llsk@orFlW%efS8IBu5YoKa?T7Sp@Q`tL9OD|K2@6&6TMAV@*jDUJif(Y<4N5>77yK!BF77FdD9Y4vxjAHg{m~8F*SzD3c_Em`5B8^m1cGt-aTl+z8UWhjHW}!Yc}TimJI-(eRfCsrfOuPZ`w>dz--E9N>PIw@{Gnm(ICIxF6&f)>VP5x5>mEW-ZFIb!;*cGQ@DcK1r(2BW%6x!TEJC>s{5zGo^=uoJU?24di8<RY9Xt|923Hi?^%o^K|Pub9Y8|IU?}tBrE<X5z*-bGkgj#iI7xKZX6!zE4AgGE=@}PkZ>m@xq`bki%KNJC4_4%OtsZf?eY&i&x)k(F2%4^t7;V%_B&lOxxtPW7Ge-M0k<@b?L-6OyQ_K7+t!q$^&%2Bc}Ingg@V*3v7b|KLXko|yoW}phK}Ffcdt88Bj=31VTUR-01qo0i|ZWkN0cz8>ZwsPf$2lrjv{9!#9CuU5HDQM$h}%-7o@X~kV!z82Tv2oA6T1phrdf$sg%l_eQuAy8c#0J2}0Si!hk7W7f6b!*QW3^fwtq{GE*K;xHsiLPcbL>w&}ezw(N-bPgJY>Uqz@?!hKP=C;XIb9AE&y;3fjDo}2IvV6G)KZ7HY40Go+tZEKU~K~3f|^_Pb<DdO-yHzCYIrsQKW8=2{(i$kMz`7y1aM9_bq;GxB)-OSBRGEa3-)axr1mHfF2NTUEqK}L7z3TnGEKMXC3g>q4G6zQGRZuPisraQuuOI-%q5fufnc4V;PtH7lvHVMFDkO&m1a$FUCwB6K~((T~p6}>!}y?mv*XV*+iRloMcR$JiRQ^evrS=n+9Jhu4mIvG${L=rhJZMmP|Os=(EnV~)XuSO5#%*dgruE`TS?L`AHlWyShn?gHHiQwp9kzYHpT;p2A{WC9wC{+KHNF>8@nz$ls*`VsrB6yrydpX}ERrEesx1%UOlH2?alwL2|20)}&wpTZ6e*d!TZpZ^3tR~$!Jrnt`^>BunxfjvNYQOHnBH9dM0NHb!I$0FN)zN&)@{bP};Kmd&!R4&zhP+P?CH0tS9p%ew0~3Qj?_yb-VOI`OWSVZ4O3TvbjGYmwWQ6hu_4wr)iHd;*;YOCidXD-zf$J<qmh3(pv$1cqu&-q*Zcf|$P>y91dC1L_2C3Gth%078cq;Xc8Tn-_{0;IDMUBOV5Vi>7d!M*HPFbUo;E-VH_U`p}aNe^~L#kAJuTGr?$fx5AAsd~f@|c9=$=aZ^HEH=JD7yOqZFm=2?hu_=F(?1%D`8G}X^<T$qsj!@%J$|;jhq0>hPW+z81s~@w*tQF9@+KKWLswQ1Y@vvmbH9&{VP@6Kq!5!Zw$cWnJeq+)@m7*qRIsff<T$f2TPU&!2AQ5t)7wKrn8amD`mU5EHc~FXH-bT(_C8sqHLFCM9o_I%-D{t%{{3Dohs3Rs&7oTTz7X{_$K|HW`41oSt>x3#p8d?@JRevC|?7&fE0zvE(gPj_cNPxx~TrDUfqB>epVZXRjLrlr=(wgx#{Z~W0=SH*RpOT3Tc3ilCI%HE9B{3Pk&>`3nY^A^Bw77nG-Q?r)}j?Z~c9;x~5n`AIVc?*?R3>;V8i~E5+|o2?-SIg@v91aHxo2zECK-KLef;^gSz^E8wjlcO*RO5}JH14C<cl>u{5Z?pty+d)~1PbbOTQy{v4lhoT78GYqt|O{vGX95%XX>|$t0AK1@6dSsyh!Ra(^o@>>M!DV#=N(Mn8re3(xshOb(<)dPqH}LdEt>Eo<YGf>x-r%uMw*OmV0#y3~>X1|#L=aKi8~^|S00rth<1onE4$F-@*)kCG`P&Uzw6^w{?(fz9#(sexU(x&o3`xi1LU%zmxur}prSzsGoj4#4000$mIG+KT0e=A<9@3Ri$Fq7;l%LeJ-B9RX%Knl~BHwr@)IOd>zbx<<ulheM5nM!&kx}h?OjJK`JZ1ISXCKK*gO-_OGz#c@3|+E{iN&y&{-Nb;@9`*SDKrYg_}yIwuFtzP>}ypQV+MnfOpszhtmfC<FcKP#+fHRy_c8U}lYRs9ljfp<{*>}lB+ipi<nk5gaX6BZAl?sUD>1LT{x$k822spys$n0KRuyinEI?RK*=V|eJzemo**drUlnL4*3#61s!7A<Z6FRx@l|?_HXsqnl|EMr7-O@$nFkEFL4#%VF`B0uPzaGrGpERwi48wWMYEkt2lM78T?4oFlU_M^hV#^y3HeDOf#-jpoIR4Fr&^98s8jYqBq524ujri<UrOfXC2#%<IV6XJpp6}a8xmv|84DH#{UehXC^wBaVp6B1=xp+1h{vP*lYzq+Y`HZvsy|~Z$$=D$HsYtqZLeGIJwzPdD!FbL8?&kYVqW^$kgG;6x5F!&&=pZ7&LF!qL%3{IRvO2+lVEW3&Ba|pS!H7Dx5fR6KWC0CrOV?pSEl9O<TO5#v&W`N>J}oSSg%ex_DZzs6kQ@~s9o)AR+H#T^K6Xo`?}W`DU_$JRxXlO#zGW-F7?~?4bULR_XL4>eYdyN&V%aBAP3d@J5=q1+D34PI2K#~xGE^`K@ET7p(&?TWGIeaLt2mg}HcMcHayBJd-@q{~nNQiyA-4ybcCe{~Wg<E$i{>r;sih-j6wUw<*>!pB>fqdGAGD1~(te$LkHtpp8qh$L+IDH@!$#2r(yM-8R@(JM+qP}nwja1{Z_C?zCQAstx1VGvu`>_4Tz%Zun^OWQS%py2AkTvB5#5du6kMTvd?k}ypIWX?3Dxlck(TVuvqi0G^UTPg=F}RKcG}YVTAC*Gpc!Y#9e-+<RO*n-Q${55J3K&M)F=Su+XmK~+lq27Zy<<~V&7Ju%^R0J$ml+sVcgy#xiJD0ajms^&zJdY*>h?$W;v|s9W@dsa`a#bqs9lh<H}uiEJ>r2acxH;(W;7eRynv6c^!2i$RZrWunbAsuwEvk8dc4DaL@!Q;eC?gRNzj|dVJDDLL91d>oAG(7Ve|hI(c?GN7WW|K?W<d_d{V_ka6X@?rokFh{z>`(c~v1hn(5n9cO%UM#yaF(ZnVZhqF*x6hI*$AYDhQeccfe&4#aiL3j+?8R{pcblXwxloG<-U2*7}++XOOt4*l3PaYxixs3C{o?fpcZc{L=Wj+By5B50n=4LkF^Z&c+@sviCpO5qx*(Y?*JhELy#f!tpg9>J7sL=bxfWd`~@wK*ef3u<2*5cUxU}P*SfahN{Z4FiV81kixj1X0EQqx+G(>n)IhT9D<Dp%tYqqFbl!*P3Ywq-YmGu3z9YIF$(FSymNL269WPIvDJSz->or`eO%kroC0*75_WfqT#6+!P|<z4?4jsDzfR%BdeAoH|Kc_Qfpql+P{c5+68k-so2AWZ9f8Zm-t<T-$xmy{bf26zUTPAYnx3@+3f1N!!$e5_SO8Pt4nqjgz+rdFSg6#Vc#8G7g23UP*OyuzFgBGmPT3-Q7rg3Z?iMks|1!*coKvJTE_Gnv6Z}Ud1j-f+kZ>lV^etD29?Kk9kr8sgzAPT-R$#r^0E*X)(1??G8D0K9cz(`~2Vm+K>McPK8Ulq7JH9fv$_|bHT2csH`r86pN&dCnHhGL?2f*K=eK?Fbw-V6hRRdRl8BF+aRxVP~@J)(jxj)+!oX{ufGE<4b$fa?ui0aMAm&#QMgaHrwGYZ`p;@<a)I8(pOlpa8`=QC{l*3qy(2eKQo$KFo9Y7YezvQMP%NJ^c`ilC?>S_h6ypgF`e++rg1Q`mMEZeJGBOE`X`{uzLjsl$Kct@xZ>o0mx~RN<QKw{8;=viZ%lMen9F0<XC9UUhS{=@QJ|X*d?0u{~C8`&b*!RT2;)6v)2?y!<bBq08;XEFc%*{{Ai9wdI^`xuxZir1jPw|F5C;Y6lXdV_P-TyxyZR*WcZ>F5|V0`@~5~W#VOt|4!YDQH^d__x0g#@!k)$53qu1Y<{yCP1NiVzG`m$llhWUg|o4xy>2M0$sB1O#(102CG?5QyX9csL%;vKW#30rcPo5)+;Xm&MHi11T`Y@r+{_u)qKVFfcF}Xb1p(98kd0%Sbbyna+JSfzjII+y%3#QX1rme^N$<KI$@`B>yrR>q%##)m!4OOvd^%d4qbqDe1CM(H66_C<u#MgoW$H6uuaQW0~0u0@q>ecpaZq+Ax+{vQQ^Kpy9=)8v{h)P^Yu>VInncof>0-Q~Nnvx@=_PMDQ5(;r>4Gb)(53!<QKyJv3&<YgV`D>_nfEGO(w)028=$7F5vEJx$2PCGBCty57cB$Wu|+;G4`7cT!!vh)8pR#U?4pO58!GcEL9W<cHwk-aH4XI4G@3>{<uym>qb>(H2Wei7sK#GgS`$8eSCjksAeiM0&urq@6HQ-eXr$_s)o7&AP+hSvHgN#s;QO?+s05$WJ?VHJ?&xDV2C#RepB%xQlJV;vQ>mh1uv0(a`RLC?O@j=<r2oDHuq2x=q9!H_WapZ=~GUJ-9EkxMO`2wgq%xe%c-b_#LfX(tHq{916w+n$hl@y4i}xtZ}L}KFX&}tn)=LWL8L>kZfLDQv2DG4%Q>dg082k8g*X4!&1PPnm-0f6II8!25>+hj$>-mlg~1QAlGqy8+Y|nn3|z#_?-n`h9rr~xUN>gXKTq08p~!n*j`*fU0A6`plXm1^49GlqB-}?5QRcaR0Kt5L)nSuclE;b((6rjg(iC82rXMWDaL(+BGVT8|Da)Gf;FSWVFJ{nXB=?Qa{x&1L56?{_6Nnx@C*xnrwzLrrt5em+nB`IIFZ<nByT01sRzkL-#FZVT(77ZD#wrE&U2D>G*Q39pqO)Vm(foW7om`&f8|M5XJ9I+J$$W@_CwB@)9GqH7f?)sGp*C^xl<>6NYKZejF#zxb9Ds1Nv3~C0p4ng!ZOsIjQYK?qhs642|yE95dsP{Jl(}ONJrxqI>l*B{HsndLBa?1-<z=-)jQ770y2uiLx64-N7wy|`Lx_V&j2J=Xd@NAa;W2?ygR)pJ7p=^qKp6s!GdK{(tmR~F=g3T&n0Tz$TD;3sCBL@pfKNK0#zJMW|yMQ1B=EM`JQNs>uKjjXF-sjG`^ZXz&-gy6|KoWJQBS7L9SFzwOe-qk{MCgh6Idz8JeBB5`VFtzZ9c*xQ<(Xr|{Nd)|&Af&Mj*Q!bU2C=&}i%92EpQ#3oY51FjM=J4+!<mz0Kkg;Xf3+7mEIj;7tEyu_$pZz_ixRJO%g^4_38Zl29Y`eQLrvp7l;2Jp=VP_)sM_MaNE2i1_P0qgZ>q%lPvn3CN_m@`CSKZ;I%E%18#_Izv+mI>YUX^K=yd{A{d1FSV-ZQ>P3)hq>XCdqj*Zl6xCT$(9$Qi{k{-^xN*e5rD!eJhaW-o<!0SkgKR67{=yj3`t%d_d<ztB0<-(wa2nDY6hl7qPWR50k>X6f{NCArUf(F&fY<Rv7xFbUZ^?!D=<0`2iU0A%0!_sBdelS5sVikspa9^#p3YFN{Sj@Vjq(ai&}w(ZlCa(QZo<O*|X;b>sS3F1>H!?Ff*}FKjN+(0dDEO_YS4Y!ZerZ)7pdlV}3MCpKs=WS5;(^wlX0n+HsC=Hp?V8!7rBB*u`2a_d=K*A>>XJpiU6j>bas1`JKezlPZOaG9p*8*UR31OvajN#}RpebSL4$q)DXF8)xK+&nT!Eh=Pe$#)zsR5CKOvPLvTk!2@x*Mv$)kc!Y8N|}0cD-MDC4aSaTHr9a9Oi?Th>?rSW!@}T|8htkQwBbpPpyPm5Lal&Y93$8$4&0hg-Sw;`Vi4YrZ3UHfpqx%Q<%q(01m7-<M*E@k9=8S$w*h^>ozLG^5HEtxJy*>D3BjhRkbg+D8WW-E3jI;6y|ZF#OqRjGDiVU}z8Xgh_MwGzA-0nGeB7YXJhb5+DXfz)_apYnk3G)eyzjaT7f)GY*t0b}A-3cw6ZGj$M_)Z%0&ppBKWlEj;d#|aGA;_IRdQz`+u$RmWE?+(VkpA*iGyJ7Cm^SHq*x=@lD-<`V>yLw<#U|{A#%B=uY4poss@U1UFd&N@;~NFJI47tO`km4X$l`n1d+jFPqI-!Ig`O+e!<2M#T<>_oU(DZvja&fbJjhcqF{V~4n1*n{=CN#;9c_2QcE@D_rjS$NN^?C{;y;&Ijjk<o-fQLp|Pcnxn#=V;}x-wZo<PO|BrQaUKg&tY^4WMa3r3LM{4c!S~4&MtzH-NH6i_@FME}+KF@*jw1aTZ_sDguHRMEt-b^7xLMat{;dA@V^Bo~B4rHQpHB7+j(hv}z1)?lL!F1|eD+EHK9F@Fhz@obs0b#>R<CU!DEXq(|rTp;P`fri7rK6>Ng-hERcI{QtbBYZ+z%D4CXYRRe&&#jY5!BS9cYsjP)tZd&GVTNoRwjx(w$T8I*@`<78R5?d>L)s0Z<R9q;|9{=!eZP04}u)9VB?ZO*-2zM9k$SrJjC0$&(s2w6~Z8+`?`H5JFA@2JSu)v)3Av{op^t3opG|Wksi?9ULhG*{9HzYP}^R>dI5F9YR~ik@Y6jCQ2zsiaE}#DWYcJM<p8#0E^jY{vm%8h-x|6?GFIz1C6b8(nC$IM)XJiO-`cY$V496hKU=%_wx4Ep6+1_JTpug*KkZVkdeu6rT$9r8aliGduc|}@oFdu@)x(B*WN-7aBR<k4-G5^$INi;8SP@YvyCvA>rCefOfSY&5(!IDkT<P1|7PZ_PmBUBz>?R2893BD^WhzBv58l{WiI}jOSY*z;e^INRgQwYmul=}fCmeoU%d@}r#)Bx!z%nUGJKdJo2P!mT>L$ycFGGpp+(mN2PGOX-lfraNbZ}of$cKtKqun@Ut0R4~0qmH%O)XMTH#HW`jLU8W-+r<PKMLv={Bj19r<;7?&*RK#N7$f;bFM-QAO+-vwFmEgnN_YOw)&Zo=-;_!VA@OzzB@Xk!_);gGG&S5&@psN4Dm!6fNKqoq{>(Y<q#`fKe|C!#n%?_^+^Ti944?RRY6LHDY@fdb17uM8Y##zzRw}v<dgvQ^TUS<GodF)t+UQ;FuRpq$f^q)>@SMhZPGsH9Z|%_W=&@F=O=Jsu5O}=bcc^QT7Rb#V3+*cLT8fV#G*!9Hx+XTT-tv%xoWBpi;dQ7o<@$a3N|v4SVXR;7>p>P50X=(zx<YG-m%KXh5Q~>c^yaFN(Y(I8R~R~t(&ToZD}_m1ZMQfXyD*K2|C0{l}S~!x5JW+8N50KTpGBKeHjUq;Z`-TL$sTLMS5r>l#+!~s_c85M-j{}>-F;nVa4&K0(TY|)0t~j1kjmOBkQG5e&SZb9f($Y2x1?EoiQmRQCQhMj7>oZCZzj>W)Qora_yT`2aAUm>mOweI?9lBz?{*u^gIvHk#jh>iWwTsz%*YD2-TNtU*`v3RiE~f@U0wXIbRa1)wCsg|G&Vg6ikD(<Q|QaJi#BSD~M~w#tQyfQ)p4O6jNOpFTr0)Dq@zM;AM*qvS>dr30e2(>>%NYC0F<h_H<-)oqx%z$~$1H6(^W7DKh>n{LwcQQa*%0{)3qbqgbUwnMMd6nN6;)xL|HvU6-zs07&%JT)gpJCMBW<A=33%BewUfD>e_vqjh^cPTvU3F;!TdY-f;8{%6L#_zvdAK!A@HS-Wq3vx9Oy9RB3q+rsm#w@B$2-pBa{nl=B^kBr?-Rp}+2DnOSol`lFnMk)wU&A_95pu`nUVH<}yxQ|qua;}_~9HJ8p@P#zrPR%QBVro>jf$NlelEbr6e+ZIqYBIN6BY;}Y&_bpLv6CgV;L_|!(3`HelwlloBi0llXl>MGGM)U(5gl=Rf6xy3(0R<-lxPI`)4yTd8`W%F?11lX%=>Xdf=?h(T<a}<l8o4_jw?X;L%3xJyGWW9=Q<kA9gY?~9b0q6iGu15D6PAOJZI;2hjyRbJHgR12RN4oatG0(&+-~<cGt&}cdq4Fqu7y}_{nT@`(<LWGFU6Jz~HG)1VZH|lh1s(tTgaMy9pJ!U4#!i(ZCQ^Hbt9^#@NYQ=m<D{%7ZYh-)DI0#N5RJR;jy7cr_9LfSeP1#tf+W16~Axw*FEF7o6VPCwu_%lvaJ^aMo1&Q>`PQ_mmJdLjB6-*Jbz1yiOtgBI_5_iA3Yd{OcILOVbZNGOaw9?RNeoH{WH+k?<55oTX0`YEaf*@jx{I(FpwCH+l%*MU5+28M#DRubwhYv*f-o)=Bch{eLNm`5Zw&+rpihi{@mGW$JhsK^b_oV6y>=H+T|;MnmHoq)z2Hk+<$ay06|qh8gGqlkvS+U$t1G>%0_lip1gRvS9EmkwX~(e7fKkR4?N<q>XE`+81dshl{MOWQe?zMVH8&ult2uOB=Zx`qbh=AWvEFwmp%1mlD_yESnpTu}QF1oq~pl$f7>N@SrpmuR!_zL&af}{uJmOeG`R@=6R)-qEUxlsl^!~ohfbr4d2h|fGO!~BKQ;4IOm&ODv~7-xIkLY?n`xfg=i7@JHp>8vNU`wz@dUE<x-e>1^r!%RItM=5sU;~XXES4h@fs2l?ThBb+w%7FxWhG28G^VtpN1u?>G6IbW*^KN@rP<8f$0^aDC#JkR6TMM?z2XJv{wDwSF=v1kN#z&kj3ABElfV_nG;cu4Hw!q{{XiIoMPM+-%Pv%?O;@lur05tL)rw%jd;uR`CRR2K@h9$JvTnX`~`gdt<kFqmB{O_5-!+<d{Ep^{!`<UuX(ro<2679Kkhs7lkkgQf;c^SfRTkkhq%+3X<xPU)`0IK)UlB7}YAiyFqaUxztz^ouE1f^<sBHiN#Bm0Fjo0P$3|pZ*-37XA?CQg~XkVBYF|`x9G{OF7;ZOqNBhD#H63aX$)&>(jFb=d($doAyN_*)^)!a(LBOL|C>w}hd4dU%Sx&MdmpOBjW=<7XbDV0T$-xB4xQXC+o07;b9wQ8FA(fmudf}GmoUHjgi>$^+UMlB{3=4m07dnZJ8gKwA>M{Y3y&MdwYUL~jdd0dJ>}UuIFnPIG-+r7OuPY4PqzI+O`P*iE&s=lgn>E1+JepKM^lgw(rP*?$NTu*w+Y%lX)zrD*G0Z*hc03s(5O{A=oh{PCSH>eBRU^XO$K{ub(s4-9&+-OxWvOzaaFy9THhq+*NO-RvoYD&pkn?2<2kkR5o9BUa}D7wPw*5nIGmQu5j3bMfcLlBr8PaOyX&!KZShAAWZxV<Dw#G=fLn1U0x(@TVg}`hC(_O7nIUCDHL}*3dD!s{vD)NWjqaI=P8dT0Vs+a<gs00z&|Yj}40-7?H5y|y*5{1?J`K#y+U~j81KsD$U@)IQLi85iwH@$-E#v+b1JtiA$9zAe+Kho*w)W%<QIs&WW=U?H(QNXE9X%;^Qy)N&Ncp)8Nj@zqpUXMLcWwN?x&4bNgrInya<){^Q6uF0x7DNDp0YUv!9EOthYlH7$ZK|W@J#s-gPB9ZY1!MkrQ9mz2Hj-a(iK!t4ictV2!zsD@U^*F`wYPN&q~hl4{@Qpq<_56O|;E5*ewabZIY$X0(S0)3$nRJVN7tab`bJ{1x)XHO&IjcYJt;&{5LR}j8Ap}o40qjfn4T51bK~2;vU|Q&Fdwol3>Urf}lzBJPDf`wlx>a<{kk!Ohou_bsB&>JwaRuAt|t6@@PWA&~ZcaonV#nc<$h}_~kl2eB-&|V|$GEzDl9yv$ljZ>RGF{yy6_8>3DEbTds@hszB{dDsdlWgp353ic{dk{$+^J{Vk+1O=o3?*9Srk>k<`eEp})J72@LN^I2~aEzaFG<Nva~RpJL)BerSMGRL9-e?bb{LhTEmRv2`~7DAA!lwh=fhmPuVyXU?FNEIKjaGh*5p^_zMg`5uFQlt$B&u`DpY!8cXX4*b`l9dQw@$^j5KHplMyjc4LT7si?k;pTGVz3!Jf{{};;f=6_@~wK#l`hdq>GJqzDe17BwK#4bHB2p$Jlw(3y#f(9#lXc=V^;E~p;+~M(w?VNjyLo;B}?wwkj^K#E<rmXydF*RxlN0@EfNZkn3;L5!H>Iel}ZKRwklz;`rsNcesdVzWlVkZ;cv@OloZFDJ?A?UN4lI=)YOhR()!>{hW;I3*TB$W2MizNXOgO{%-~Jxgj^a20jCDG#X00}RFJoW!`I}h(Rij1_%tfW!J}(I^Qt`x4g|DAD1fL?i*(>vro5o}$_s?xrV&^<h`qvj;c&kY8Ih972xNfRAyPw8MyKxzt=98orx&Cv;$RIgA&qFt!c-<E0>Mp6MmNZDxiz`gxsOuVsvF9fS!lf|#_JwTP2x(vID&T7GXa>#crtlu+peOYJ|c)~%1&=P%NO2^3)>3r2FZsJn|dJo&jnFLN$t-yyPR*pKxIeoD=fx|6`^N9U2jmlR*k!Smk%qC%<$y9zB%$%QT5Cbeh5tO)4W1A=csigr{Li5zTO0^LWd?nhWy!YH%!i36&}b7A@r(wMv3O{z22x$*0}WHRa{+r6Uq%pBJW{_RYQadq$%I+HE1?l<ep6{0FNwv5VG#sz@rA(JWQ`oA#}s9f0!*`%yGlWaxBoGK=G2qN$Z;=TGy4U;3wEEdH-Yc)BoYl9gH}$_qMs&^)oJUlBJTeW&}{(%-rxpoqW?e@Dh3vl7zrzNP+p5{nO-ip6M+VOzm*|bWo`b&B4WeZz3lM&unUi!s^o-&_?yjpGAm%(6qozu&)ENG5eMHR4Q639e>8}RLN!u;H{#$Y24G4-Vv0?^IU~s^U@N|(UW4DabKxm-(hwuPi~!wB>EK+K<GkFo;W6!kd3G9$mN&}|3OBe&*>ea_+fzz>OYdJ(MH}L&SRAYI~G>?*gYcS(51EPwu;EX@%5Ga0qx+)9SqX#Msz5Gq!gIh#Sbv`vP>tS9x}ghp}33dFDVIauChcV!f#!wT}LcHf~bO#ON|QYOhz>W%9b4#;~uEKg^*s%PNWP$;e|8g>iLN+u}`pT9&yT$;mTDHsz#-vw(xp9K#d~c#_B~{d<toDTV#93?fnnvXB=~&V3Pfc3Py+3OII1}>bjC$Y;qa%y+b*?1%17cxB}L?pIr5t!j&XS0Euf~1WiEYt7~wvU_>R9Rl;Htc9$4Z7nJdjLIQvm)~n8jQSO_fLWgh;5wVGp9?aS(Z-`~iAn!I4RRb5Dr$EqrYoeD{F+6wL9#dqZu(pA=^NMlv;YnpZWBCI+CSe>qKd=A~kTOET+$5~h#AK%!+C6R`aU~K`K$M$Hnvr&F-d$yJ7!-LG^s-@v=4-%aLJkOIlN(otLSHeX{P}o%;3aKP-Z+`z5rv!~m%6fVt^AM?WmxV)h5Q7^kF4S!l<Y(?2HoGL|LoDm@FkcxLAO>^v1^P35gaJ`*9{H#3eB(GLm8Lu1JzQJ;<s7^^Gp3cWw$z2n*7wQ1G<OrE|(I#X-|G*`KyJ`YX;vl;RHE*V{z1kN||aqa={#+InwGs(2^GgUGGbUSv*kLq<~}F8KHSk_1tH2GP-r%rVBtuBYx9I2a=VLU1<?qD=#9Ahe(n*xf`t0pvvuBaPLAgO`ORTE3kt)Uh$5|`vzksKbsD%!M;!8z{3f=@=EZ!Q;XkT2$WQ>ftyBimAr6aFr$1DPmRnyc_~?clwB#{ZRcbo$l=Dw!&Il_P!U!ei7+YP7u)TYOLs!lSEwrn?aidXxq#IZcTk&twxz6^3`-$G(SCMeb9+LUj>LEQa@fv7C&M5ir2G~VrS;m3pgKa6r-`MlwLJIei+mr=6S96XL`T;=+%pEtZondWz_5#XpA)S-p%=GYT%grF*O6`lM_sVgPoSltW__(1?>qp|r0>=X0H*9LTU*UD9^WmK)abDNvIj<cpk47Ognu_p{J@Kh+GSpTN1Wm*h-R3oEds*lKTTrJ0<?e{YdsY1Hlhm4Jn1-A`Bmmc!S*9IX}&r`^a@^3AFdLn>pyQetc~1GXm1Y0)p>@q5DoO)FTrj!m4myD8vfUEd8xVwxN~CZeSziXsT`Oq0@09&#;bDRZGkn<jX3Zhu1YqgRg*G}gi2^YujFA$WEE55r+U<>aJ{~e=mV!Eo%)bLhjs#@6ViwLZ{BfnC%VJD+v=(}ro6VPjjvi70A5jDPmT0tDPDsVs)Qv)LdpB6Bt4i_gYgiV&Hle(R+8Jw{nqe@J5A2{q-pi3QHv@mbp$%uVl_z>RXq<7_GH+!)xQbq=bV1sX@|!XZlIpChVn5MIjG7jM=XSh`y<Ia<3@BQ<o1H7y93Y~Uwdm!m_(-Ocej;}6m&pLopGRcY<VZtMlnm~v4x28IQ?wb5pX*tUV7L7eblZ@dAM7Dy<TU^ya1<VyIfYINTCms{L~khjiT5(1|;pFy8mgH#8m>`9)?cK^Dh>f3>~_FBa4lw_0g9{PB{5F_#MR5J{Emx^_fpCTBxkj>@emKzD*PLu*)1G;TLX)sE3|}EP#0l<)m3ih4pHITyzk!A5gRL7#4>9JoO(=svcjKh$6`)csL$McPd(+7}~&C6DcQYY;y=YSv`tQa)KTt#F0qYz1}>7ct69!XUE!t{T#;usCCuDN(|BB{d|+FK!xq0wB*M+!mB6?o!gu)`(ilZbd8`$IKC@}n=Xq<NIpf2Nk{?d0W1uqV+YfgB)(c5>a3Ln*kUFOVC#b${}5NG!rP5&=3hGn)8O|<kd+af_t=TqzUkiRs;8C{=f|e?KcWs-A+1}nBUfQGom_!;$^H__ts}%>?(8OZ8>tnxiI&?8q+&Ac@u_Y5m(AP&Eh0`}9ts$&S9igND*Giaxpq}}*bvv_uw|9}Wf$0ar=FttwCBGZ)rK8$0`V>ECf|SDoh1y|wPLqme*;R4mPk3{dNbC40w~YTTox*AmGSA@^iG~9AdYx|)-0FClO0BMc2CNZkIvI+)SeZ?{W|nEDMAQ;%Q<Q{!MssMw;GZRV<ZgRE%tEBq|zxU9e&J=jVj0fZnK32%P9uqy<=D`vE$s{H$3g7U@1}zaV*tnSw4`K!;<d#9|*#AcU~eZF(B=UhUx4**Z(AF6B_!?#QNuXuR6kCx;@L~*JO~IwhNQ&Lt!W)e*wDJHrzb6`n0X!NA#??7Oo7}o+ui23-l$xuo2d+%VA88(M~KaJ%*$~W{0tQB-&Z#fqJj3JynpQMT`~hVh`Fe4o8PE<^%ijpsmdt8+JTSu>!R~=_qkss`^t<?dqXOcL$G0BnNHhzj0uSNDGbQgkL{9@S{X#7DSzgw<2)g)LnT{w0zzWHVgC7yEr(nnwE@IC`EL?ff0nIc@aN=1O&g^;%3`IP-c`n`Vk5+u|(GAc1R!fjK`BwT4v*aYH0@i+Dn#NgJ)QhvR27R;*UnjH>=PTk%^+r4KphwayHs0xL>Iw;ST$oJZB_Xr3-c`bY+WJ>4kqQmj(NCHBKg$?>Q!k@27J!m#=cT<MQ1FCj>t_v$4lZE>P#AT|TQl#0#YEYDLM#B%~3jGTyUy>u%X|I>hfdu~+!;q=U`vq^zKN@2mtsaw%qY(sy`BI{DvLfGOZ;&i&#D61mv;PjxN(*dRTQ4^N*pC-6AIO91!jP0dA61C~?NvYjMC15gSD?Kp#;?Qt}A=<sPXcQyrfZDJQhw&E^+7HPF+go_HUbn3eqsUOL1GiAAfq5z8>-v;i5SwTyZ!0_vgV@8vUg|DHxpI|MEb75;rFWpa=X`x`6C}|DfC7QEi#y2U6#BfBd?%T63v15}Q(v5W-#EBw7+$vk<HhZLp%>!3WEFrKB;%(>VcxL33_Z>^79zng)j#JVTOL0R(sU-~BC`BJAufieYIFV)soI(qyBq8G$Z0j3y;uL{>_2Z7+yGI*j>0Mmu421KD0jKyu40T#T3XVhc@p60LpeWTraF@p><nUZ#3+I>$y6yNh|LP%VWsX(ABzCBHZNf>8K#1Q>={KoT8)uV}O+O^AI+Cu`WxxeME>7eFgBm81*8eKsNCmxC_jdE%L)(F#$9uo~lo+N&Ay#jY&Q`DZ1#v5&JqwWQ8o6AKE6DiG3`w9}uPY$&g*Rx5&+RAYzV4er@6<*OibE3jQ-t#c++=2tGt%DI1F0X;LMBb=+t$B0C}q)*TC2064p)D+FbRTI;v@{HzGbUv*WzHp$3$XkBehAp$bgy@Mw*j>ScM1N$<a2CxR(Ci-+T&fI&r)W^GD|`A)(5->MfF27%?D}nYlcZ%xuD@D6noE8}Y)hA6JERf~myn62#-x9T>^pmYrH%G>M~!Xz>t`{FD)fwbV=fE;N@_J7F9w?9hKJ93f71bb;~KaDc|zyRLZ_N$ixaKh-HAnbEgN0i<?9OfA#Wef2nFnGc#4*nmQJyfZV|rp9#dOFxH%fGVVF1!KHAD;#niL<WvRTtf;>e!g|bg5I5gvta*fmjmVOVPMKU{G7jXMuCk2ZjHcl4P7J-<%@OnFwEIC8@zD*EH5be6Op|w)cu2{j{l6Ku6W;g?s|>2q^9}JMlYW!-ZiuM7Fpdv<sVxtVFz|wc8OOvw0IWUiF0NlDt0-C98;;U`6TrsiX#5Lvlfe7<g+@CL2@)O!X{rF7%StrW#{$7z`Speo_NR~Ke)p*<WMgFA`lz^oxb$ef7z-#KsPk~Ldl1?oZC^HTL0Bm*#>Hur}}hAttguMgY8X-VeN;Xdym82S=0YtdN)3j>E1cke&?$KK=lz&PGV0IY)P&}(767@jV2p`hF&CW$)SF6G!3A%Ns0y3mk6(wJ&aS=mv(%kyy|t3k+G67&Va~#a-0yYLSadm@fZ5Dz}71MXAntV|Bb|}Ll`c4C%<w#CpeCrht`rSG}(c1=g$h6<BVlvl=dMv*#nV#cZ8#B2tlJ_FrU?0z;E*^J@{R9uNWO9VQL|Ed?#TDg}f-bGP!DjHd(0Ucj{bC(R()-h9RH@h;-yQJqa>roHO1F<^}TDx%d<iM5{&s=J?6LqrPlvmCZ$+S}K}ds*phVTWg0-5#8lYaY-Rw6GtxYciD%<#IhAw=PmzW4L+VacvF!IVWt_7vB~XjTs^&5|IqrX%IS0$ms94xy}ujKL2^ox`&v3rMx|$;;n_o$w1BWNqf1LKXKoQQJ?d9Y$546oJI|K{z52Ac_mzNLorngzp=o;|99rm|mR5hd`}jrT9IDX!WV$xPfwBU#JN>gi87HL3LO*@JK-IhKk<dt+)~j5Ez7Z*G45Hl1*J>~yW$aUVLH`QBIK1Lk6-z`+j>|BxdekL~p)qWbWqBR#0g^^H$+#A__5ew2RDuwL>9Df6&TjhA;>|<sym{Cy20SZbpq>!m|EWcn(ykOp6r)&Va#yNrvknhk26m~uwtZ}=4>usRKhHHwP51LG5GTA-QXiv9di5_VJ#RpGC>&of_yBu6j*;4PLcY#1VVVEpvqb;<R*$_$OQVp2OIPPU?8$C>kby)?h&UpC0^v#?Gn=26rn!k+O-!m}vU)_Se)uT=oRnG;7YjNEuyN4w^cXtIQJYl9t0p-iD-?-`_PN$m%ZCUKMf6t;(HF=KO3OhIK5F+w)n28k*iaHvTY34+Ev*RPX(NXBZVbUhKT#L^Dt1p8+NIuLfHpIP0e&XQ1<J-&n6YzIMfU)h1bI)IaBmGh*HwcECeJ~K+OF;SfE_uEx06&lc$|uYp?N+@KwiT6ikxf>)Z!;-UTp5SyYIysH3{0*OgT!^q3Z&h@pTzhAHf)1keFhL97Nl|qkC8g9MvcYQM~W2r1#u15IPD9ma0%MQB-TdFX(lGl$nD+RyBhkOWAudOexegc=$7HOM75{6?+#n@VPrvd;=Z?Grt2ua5>#<j~;UUDR?~wbtdjP365gK95WACaY9=og2=AeSb$U*UvFgs0xZB?%xKCT=)XEssYIR`uo^Ugj|su%_~mym&-SvVz4{o&jZ+*qC|?qE<n~X2Xp}rUWYH4&x~^K-A9@7)?RL>l_diY^U6cQWRD`l!*=S*s&FPkAPeRs@1@Ine(E)ec0?gsIBEYyNIKyY`Wnycr9Ozt3U(`pf=;y-iXpk~F2Z*fYvS0VZ|1c4aO$vCQOOemCaia}t!_5u}G=1B=8qgQx?uCnb8traqfG5f(w~FMZm(h}xFuvo_V-y1+@17cATYH=23Bn_`!@vrwHbT?TKKr~}m47FnkZw3Oix$kt=qLMqo7e>l?^Rst!NOeKq1yI8ihvZ0>oOeE^WWZtx+Ny77WQ$A5jG@Ezm%iw6$%?r?6M77%O$kSH~jKn0j>CoUfn*5Fq1d@%XrFcpEUvLnVVJBN=|Eu8MvI6sDTE0r!qHup9j|TO`Zw?k`U8zcdtpZ;fu7}de;=KclV8_5w350ATq6Z1K|5iY(v1VI|k7UWQ%>5{v+MGXJAZ=;%UTZw}2E#(A6nDWCneAFc<B~G*W>K|CaUanuk@nZXC5_BAl%vK?W|Z;^Cti<BjtbfC_#)?+Z4T!b`5Zpq{J3V&j#~G{$qLv6HF4)xQ@|mh?H<`312{C=U(1dr0fB;A_%w-F0s2E?^ACGkgIz#7P{$P@Nq~T!3?MN*<n`)B;_Fiu|ON+VQj`sva95KLj`!=D43t2p95LdSh%^eHaR)TACm=EIo)1atl}62P~%%Vr@P1I14zFfNEWH(UHq-7D`YvKk14<sE5<42P3{q_%UhGY%eWBc@KCIlD}O`Li&3~>5;q3m0GU!EN<_E(_*oNG9vZ>Dk{<ym8X7(XH;^8E}E?=b|{<O&lJ|@=Xq6BJ?>*i?8XeDjeA_}602tA2=e*Qso#<pbNQ6{v^5ka0<yW6X_g`7815KdW|{6q9&{gEc5J?Qsdp)Q=%htrxr|2WDa^aW9l*ts|63icyF`^Fo8%Hw(fUdn7J!h(80$J!mlvLt*@HY{d8^r)XOM<kAV-2sXdj4jeYwIk0b*#Pkc`8TZpGffVf~g-rY`HyW0%{4P*VW0!VtuO+UXEv@|jSHH^EQ|t%AR32rICGJ6x^o#p17=>anIxB8#tisI`ks$_&oP+Qf^BQYTN~@ltnJlfGZb1GY-sqb?O`3}x(^tRA9HB7ZJ8w?%|m2-#g!ROE2eaM?yPDt3b@cI4M(gV4(~wlZgyrHcL-+>IfZ;g4+PA(|TtV?y$R4k|HCT2<}Z=^QR<Vsj&TMJ#+8kFf#<){GSxaQn!}fBF*;p^7FJj+>wKvax%DXrZ*GP~kdnaMyR+;@wpD^{(>FjqzbwH1bVZd0QEr?2!%H$1<b_TH)u})TOPuH|P5*SV}8aBlhus$fA!5dXyu?4eL(Ykl*;~yS>>6f>~zz1C}|_RS5V^6bQ$nO3Fk|89jsQGgley^xS2E&X#ALkZzPhyR`nvd^1!6@^Z@(Zq0ag=A0QZiSNu}V>A%6p)h`sc2rR%5>2_S$=C`nf&m2ytK|mbDrpooL34J;^2s+7^#TYWNQ0?q-#0{~7=}IjVDhHak}&C0bN=le$=!)QY#M>Zij$(BY3k0%Alj1D49`j#|JaJ1GiFRp#J-?;|3$45`UH#bWYXD~0V^cVYSgVWQR9AYS3U+)W&|iCjJXaS-noZHGtPGj{^*VSNt*Q#N(mO6&)T!mlIMs(KNyAn6@tEa14N;Bd#(I-vE!jI5Nm7m^`JA#J1JuSwn@P+f+&?i^RHRhTbFyI5=}kx2u6bUe-9@E23OP(h!{h96Vb%rY|NbDa-jLSLR0wzn{;!|ae_}XxH>`p{z%5UsG^LA#pE%tIpc0{J)|4%KtV`yEjz7oh0jc1;Sw{%#7e=F?3KLG`A!2COhL`f{Y9t)olsCFBn^>lJ4(-<v@}Ca5yNn4Lc2Zb67D?0M_Ez+hL~sw5HnHa2}Y#g(Y{4Xn`DV$AcWw2Z}z0hf^!l;-6P74{&oci%bopix@{ZISB0}A@Z`~yBG=we5(Kw02D~cePpXhAk^oW|ug<AiL!+w(9!>YS3S=_!XJqNW9S;xXR#{hPdzgIs(}l9z_w23<yXuMdi{jcl%b}#aZRi$W6*td$0Da)toHF0GJbgE(sk;L$UGLiW#}84l)6!+D;esW+%tOlXcpc6!WUJ-6hguyiDTCjS-cWYyhH;4It)xGCwO{MFg2zQX+K}M!IuBdEHevbeEWG(9HWL{&YNJ6yho`z-P1a>=(WNsg-#i48H!6PYjK04bkTSX1z_5-h|0O46Ou6cWl84hiieKgG_V{bu+!}ABNMgZFF$zZ^qs>qwcm8;(uu{@gFj$=G%Av>4n7U>TOtz}4wK`63)Ilu0Upjl?X9mo{U@U(31I8>0=1<{m6-D{cWJ`)?*+fNk6H#F!=S%qbg%pk|-HTipB7n<aE3)g>sp+h8@{#6k>G*6so8Cjp2L?^6`P$TuD8g`}5UsrEDh?s%UuVh}kf`9%B%a9*H#$4xCXy({Nw((ij=*S4o>A|6P;=YJiRo;#HaJV=i#K6Q!|nXCCKgZvbg4bOl%!}NO+j}88AD#^3?k#5;k)DC<+{jAaah2D-~aGdQ&<Rfmg8%6z-8hWC}<AQzA-Cm8Syc>70fcCQ-~mqa6bLcgQOzFiN<cEkH{V$7`b^$BkSir=!`-&Y+=R;37ID^3Y=|6L?zUQjxeQs?lshW*l(80(WgrG15=twgos2)=ab0bQ8e<=$+!|)lCw+gubckrayG&TgMbPlqo8MtkmEHdM}qpCU{1%0dvnC8Yk-BWU5$S<{Nbso^@@y%ajljnc?EYE@k}rR`I|$^Bdr<3rOoh~mQZ6hynyeC7FWs0+meUKSq8#G7K_oOU`{xk4;ECIz&k%}<Isjz4%MGwlmdWwp`|SXD{08lh?}K^$kJx}@bB~pW?9=``eaw{`!TTrHHxQFj!Yuy8+l2f!qP^FlOZDhy8cc`A$K|G^mvKsgynMJJRLG4QhIdyc+<ReA&=R1HOXusJnAmwN`21hszo2;?j|X+>6V2TlG-}b^*vMKrHi>N=yC-i5wL_3ZI=l>AR@zf>+apMjK|z0JEfUZ4Dm3T&RG~k@=#7vjRGTXM|c5WirMOIy%{IdRV6wUw&owAgZ@OfHK4(&=~+sms8y6_^@QZ6A&6(6l4s>mE6ZG!8l%0JzO<t!KO#N?w_aXl^QpJP`Xd^XOM#YfG=caU;I=SWjPOX8B3nS9w<J&>jN2%IR7xgK5L@>gPXEgTx_WzuZp*XV`Z|RWp8F;Iwa}kNXmGZcBs)@qL0rF#KF%eXD~*f&K*GTVNB@xX-qf(ZZ<&lj5@%*&xoDuiHI&CD7`!<IC0=(g$Ylrx;A_;1wIJjdQq*m#zc-#lqoT*Zyt`V9ZyoJfxkz<dYxjvI6-zR9QY9TgkUOkxvod6PTzQ9yL0Lx$j7~Gsp=Y*9#MjYdsb(W*9$=C%3}PWFgU9k=xhAE$3#+(5{;YE|;NCQy-GUkRG`$iv++L8FokE$Qhs)E9J6-N_l5TL#o<5X-1cE&af4x$}MFLX@<+fV@9SIXfeZfl|DI;6)ERqFvOQeJ2WH09dEImxl$Uv<h-V<S}#JDkq)An1FvL4^{A*R5e@HLlVUnQ-hiva8N#=bT9;F=Wv3uH@86$YjXPjA>Nu7;5~s2Y>BRqmIE$!WO)Q?H3mGZn_ufRu0oOJV+Y$AyC96BNuRcxNV#WtCeq7x73EKq4Ca%0J?Sg~uauni2}rt9;WT5D=K>Y*v#lpbAh$HQI-?E_0rVd8tX{2DS2?9qor+5x1^U$}nl0(YuEj!su;W604FIJbW|@&|AccMN`vWI7>Y!lkyw$pWGCF@~sHL9P*`;tLycG-k7|oOm%;okrHX{2QOh5=nC1VcG&v6H`nf{5-D|sL`EZ3f(K^io%U9(Z>2gY%c0_#1%~ZGwy1eWlZiQy>==9Gw>KqP-{_X(lO;GkD{q2=Sq5@amXtK*xTZ-&UTTtT>*FFqDm)}_c<l8G8;PSd2+$xL7yY<YK$ob}Q-C%`K}iRC9OUTrxFv&Wg+35f*-@0My~F@u;}D6WG!8EmmT2ZYT4xPFJ!-?t<uyOIp6!`0=@^>;yPXOpV{RDhGrZ=_Z94!FTrQGu`OgO=Xt(a<y7!S7BP(3TEP~V5_yeEtqy>Bn@`lcuMS3oE1i>uTh)<^y{&LRJAr)U4LEWeDy$mIcu@!7uukSl7psqW^0>u+dZ|x%=X5>Jdr-_<zeW`!pHVW-{VxEI;H!km%G)N>=Fb=U6b=Um%jj@pbe6K7(Kr{=l$QSH5&2<2D!C?+yAV7#WH8K=(r#nR6?)|G>Lk}(=h&|rKq0Nsf03|{kwoS=P3$us9Hff<RNjcv4OQT6rLhk5U{PhKx$4|bqWzq1t3ult-=Y;EF{Zk0!a*Zd|;DpluNKXLv(`&eEM&~mzvheTh4M9%sAa@(&+DJNY1kdRt7bf7l?nPfFgq$_Ti$OWN;lBtN<2ywoxxlVDXaX`&feUY0^+nTJ98o5DK~S$keJLT4L7C$p`1Qgpb2mJ%-8%tI3Gp)$A4C!O*s>t(>a?k(;)RTy+KN4rB;xE+H)<_*dgB67zy)WdNSz4SPu{XX`IeLIr|ZO3c*Y5Ndhw|=hF!@0hxI&=7ZZsZT1kd+o%IW&Dj@c4`sLm__A2<HGHAC1Vlh9|l9C-ylC1z#7TlUU!{ggBs9I!2rpO*tSr-}CI`8bNgjb@GJD#z=cR`=NL?B2?USu?g3p|WbA%L2HyB#iO7c%6@3ZYED8WSSqJPe}FavF&B@IfKhfzh8Vp*N_0uTUJ;m6tL3`gegvN&dk5JP+;By2d56cc8RXx^BFc+OuE-CIVc&S$p%8-oqn)w~eYNmGu_dOLdW2c0n*!qF)*~5ZH*sv8jSD4VrXkFtTt&PK^*`+XPJMNZrcu;dH4E2vfu3%XsV|l$A2UW*^m^(Tj0Gry5<kKl>JN6@GtkXkbQCx2QY0xcaaN?SRrz@LQ5FnG^z3h)<r_yTBAnC!BZ{jG@S~@K@%622_jthTnq}gGmH73^~K?E=px8jv}I)L&*+9lXPj)We`#0-KxX@np*U5R5?F)kpCm^Emr1fXU&aba8~$%r|n8vp~@bv(G0)AZJu^#@nnTz*L6c&R?;4mEwTK1IQXhfhXEGWsR#DW#|DSsz@MLTxp~VTCmF|jR7&9x-ON4S4VxJ+({20*hu6o#muw%Hl9`TY%Z6j_hegzpWM4LDZ#yNX0SIxokCW3tF0ohB>o7C|%Qr6uz@(MPZ$@((07?Nw(`JVQDd0yug=XesUi3v?gw?#f)(VQhV1dk>#BB%GOn=h0AB9}|z^ogO>@!GFMo&${Eo+l9B{BPpdizpX=qN;QOUQH~ZOi<Owv*c4>}}!j%6wbSXX<tr7Uj?e{?Xl*q+<%K&4k=bFU#Kg!o#Yw&e(JpSwjr;DM`@>d8gpYeOk-l!X_=b^m4JjF2gqzVuSwAB05s_Fys5L<+^wW!PPvYv*He*7|zyIJj`EX2~FSKyb;k>A^I+l$+1rz8C_f36-FQHII_a(h7tWt7!_=#ZnI_{fufWG@2}l<7NV#VV3KXr_2cxZMoz3z@7PxRKOm~&1197S9Uirejg;QEH;w=80fYu>YUZyP#}?Vwfhb!QcXykrz8Z}0iQ4!xb^y9ERKXD!0VC))@k+j*=6r&P!)DmB$k~O7o;^&xC%db2g^g{jHhg58p2VTu)b==t@!SfLZuC^E*^|<VUPd4+V^OBoB{D;c-Tc=Sk9?w6weX8xZD!T&W+$F!##AvlVsypiilLd8MqS-b!01@a--W8aD~b_GW0&}pJ*v((Ij6G=pE{RCQi2&01jHnPfw)Ik8UV}C(DXs%1!}lcKz<sx#O~&d7>!P24Uhs{=Bdhd-;**}vRRa%fNzBYXYDi<DU9;eBCsH;@fYh5g+E-F6p^E10Fy6E!1r*={iH0Kt;n6qz9z-8)LABn4M|?3a0%4mZd%Dy^tNDGoUNW#lJHde-cwYaFfNBxbvqfZEF*7`%H0hLi|*^$25K=frvB$xeZzj00vYB?pxjljYD7vfg-P<xvSyBh4bCZ|tV`AKVk>@lxlRc$Z-dtenF&!dH%HU0sBOU@JF5#03!w3eN|J2peAjbI-4sf>wsUgP6Vfg0xjhw!x|5F$%sCL-cq>CXBwcNw(cjDF^NXtJ2E2pQwB=*@MvoW=(FJD;LUkI#a*^{JS3zQ2fwWj$8}G~%B(CUfi@1Jfa8hvHqk$^|3b@uD5tJg!I$UOJm4jTSEdEvt2&WhMJ3{?x26-mMKrz?@x$ojK6j02U@wMZDe<l~%ilvzePJY##Vrz;oKRA`B6d7e|@_I@dFcS~4rRrzDr7#Wk5BSh5I0az|g``L^E+cj=I_k~D4A{GX5I^pu^f#YShkk;B^y=ve-(fluiC{67p&|PRYQIH$kCBTfdG7!R`(ZT!PZ>&3C-DmmQUEV(6cZC+-#98-Bh7@OfAv1Y(mmWRiWM>SNj3&S?G6D~_IFkbG56WtKZnZqjfKa19w22uFXjSSq-u_YFvZkQOuoHi3h6oYa}L9nVBjm68b3WBKp`;T)<4w;opv1~@B##ji~B6>xR1j|bpA4sa84#xkPqyp{cI6lb*-(ohVAg*ut$*ggw}L{jN4kiW)eDjoEY|yv0LIDPFw&+31FjH(CGfF>vtYX7gu{++fbYq5q;zcT+KeT?^I@#w3VG9UTZ3KHU0P_x{Zu^x1$y@fNeqBQx}#%k!`O&3S`iRUHoV+nwnCa4|JYWlgXh$N*ogUMiupOvf%tQZEjYo0+5G0d?*MvNJs7DX{6y=#WsUzO5iBG*M!D{*$3n<mS^av2@F|IL}TH`5^+gZNBbl&{OBR`T>@L=e5u;;q$E&t!1uXh`*joNlUIlnE(!17+ACkN>Ubp7<cAK1k{Y~~c{)Xp43)bsVpd`gd^)~Xyn86bbj{Qu+%Uf~0m_BG$_w^ZDjAStw)YWtV;0dXNs>rl<#X7fcw>0ct%ocwR?v(AGvyM}c6M<K>l`6KuhZ!m3f0DePgHtg>^5$ge53I0%_uzJ-Q^*s5J=i5$_3!v`VU?M6MQybgmh9JN;o<yT9u`5zZX5O@iB)Pi=9{_*`-`XRg!yMS8DrLZ=F(-#e#v_NR);3({fR4N~O9z41{R}U@ehU;+c1mNfIp%jf-xzB!K{0hKA%p#H1Vqel*gfP(hY4>I1C=o`*CR`2#@y@IhDiMlKYjN~rq2ebPb<@v~*Y5Im?Ck!F1>LN2-M#!?&%-xy}2l_4ZbA7Ll?(z>DtID`YEpPm<N_~klC^t`BdqDux%UTyvKccJVW(+L_u?wKGXzb@K4LooRJ-Z{9E9=^(h=%-N`D<-xAUQ8#p#>Lg!$Kf!8zSFiQ4ue=o2v`UMBC<MOOq>6)#H*%F)K@$Oqr12ymX=btE`QEYlD%CQh6W5%E)M<<P~-wNu$FYZ-_WM)_9+Vv@nO7jWRD?xyUiNXpP!sACgC6bv(DL#q~b)P?b}3qy35KpIOz)VeR2G$MQN!Yd(^4`^VN5VZQG$a5np+CSH(b;!iYNEk=DXhg0j5O2jpM%Qb%H+Q&e5CGH=l`Vus?>GWD^Nf61Y$&YaV+C)DO0bzR#@;~_*z3jD0wHnH6?n`{6)a~0o5j={YL7L)n~s~nrf8C}3F8NjL3YWTZE#X?xSp`tUCT$qSvRk;Hev<&@I39OR!rS1>D7{S8?iQe-1D2rVlvSAk$9{xeRZLI$oNFLYqgZKazsnju`fWEDFfH|TlS&}>3ke0|~hlC|c-!Ai`?H%2RX}FW;FOw4=PQ`b*YjYa}<k9X&go8^ii$R_{t>zy1VvyH|6Xm;W=KXK-?xuSk)=(GC0^g(gGQ`MI*mx5ewa`;INOngr&WPV_P#CsS6xUv0j>y@nwyxF{>@})#ZFVQAfxyV0`H9N$J?hmaum!-pXWWF`+$ujUZE4p8wgZ6bUs7gh439n@j<FXq5v%Q4-3z%0Z&Jz$&nDz+mOe*83+Q6a(k|tBD}uZ&gGQHzJa_A_nk|a&srQ5?nB}P!u@^%y;e&d5_G=421m+JV-5eZ!@9!$ECV*OI1jFGHtv^D=sL9;RT;nD&zk|cM>7fh>OAEvX^8ei7I>;KL!opEx`RxJOu*d8U3uJcTXla5ui8_Z4%5htpq2h>7AqCC@&%k36b>js0E^TL!c7KXbBH+F8KV`)9vG@}mKa=ey_!S2+!zkd{#L$IykSsOkV4l|XQRrcuEqGl<HHeguaz4_+28c{5U>gBi|2M`9WNv7_al_k+iKO)^yNnzzX{a)t_kN(=$kEMy^rWiB+_Tf{@ORmBEC%poaFO?JlhVMFGcE&0vvODLO5@JUk=OT2uU^G$U7}smz`DZx<~Vxy5aHgWfm6SdI`e&qD)tb=MOlQ)OS*F12v_RhLoVQ`hft5>$KA?5iPkOi7k%(FAWB~_QU!hBfQo#{850D@Z%7s4@oOv_;E#<X;GXFpG6^5SZEqp#?-&_~PxiJXPHwFJ75yNXMCYqy60Kh*@x+P&99L@x#!{0Jr(-H3N^gy05;>pJztP3q-v-k(3xR^cfNwMnE%%v_jG(WF=+_!RZ!|^UM&kI!&I3Lq>MW<tjb=_{%Y)fo0WR_J`68n0)dSNLW8wAEsLW%SWu&hj9cCwQw6^D7|I(c%j*N3>mkZM2$aroJ!zV}J2EK&h$ZH+gpq=V35pAh6JSAt++NJSYm{9{?5}zKi)ySQR2fydstO2@}8f+|t$2WfwZFJ-}Gb4VfG>IltCJA;>G#EMt7?@gu44@|((C!%7Hgf1qM&jrY9`vjd_j}**a2HG>0wHZy8B&?MSiGqC)J+JLtTDwqqcwTrA;(kEsCbH%!8S(=x<`^wB9#6RDwbhUAB50snw_FP(dJDrodc?)K<aM;U#@2wYZcI4rdBrqSjU>^2~^|aNXR*TXh<RO<PaVuwQ@l7wtOjsLilKdzb!Kgr;&DV+P&Tc&b`lT+)E!`b=kR}*un4fG<`dcU_xXKgwLw$I*5Lw7KpeoU#0JaPziP>%Rv(hf(K{BLwVGMp~z2hk4~fV7C|DU>v3e7Ah1v3*mhHFC3#&B6}ziyE5cBhb0o+o1#e33Cgt^!5CUWsPIMQkL2mqeK{`v(f#@mB!#_qiiaC!prHWemL+OAEgW5<+@r<K361qY56fJz0nKKE_4caBK`5qnQ>$pQ?3A5htlOt=BO3*h1m6%krt_6I@s;bJ`J>1PAA0Q^EAg4?j)Wg&tpCRuM$HkTL)v&c@!RzhEDJF?*-acs7Y#LU9bRCZbQ)S})WjsNrf)$}hav>%ZXWXa^VZwuO#Bn9Oa?*{@It%413KDOkCE?`m#;39!&ceXuK`hZ&YY<uw06*7cJ%v{Gy=DnjQA@cv5*c3ZGojF@+tAqP`y35aVc^dkLB)<#4XF=8pT&(4rF=)N!fMVBxgM#vDoP|U4+E^fzR!toY$xm+^#<3P{z9He>;vee3s|`YrQm8}8w$WGlFh%sdIK}KN^lZm{Wmmdb?~)Q+7d!YoMXVv5>I|tmU9euwkVTE3w8+umw$)<yB>9{)^h}GA>R`24I$ns{{6GOahobv$Abm-`eOHf7!MQqRnlEVyrTph42lHd?K)5nWv$X@R45P2hdJ$ojOy$dRVUemN<a88mB7VtOWvR=M@rtsAcC-cIbh9j%+<RPdir^J0O1rChUSOZH1U+No71>b4LwCS&`ug}SVN>89bq#8iVJIZxj<c-kA{fi{TJGJ6;%sDAcl<csR=T&NA_W7q%5u+;oKORIN<Lt3uxC@6@`*3!$3{OCwV1IS@E#gbei0@z%xz?DVE)z&1-0sUX|uPBMn|E{rhM~V&YOpKcc4GURt?BHaAe8FUusIZuSgR@vWF1s89^v5ETNu9;IW1#((?IhKMp>xO=^`b5AK7Uu>ibrGtQ!Qr+;jU)EA|CRoxmIhIeMoWZE{N&`d=Pm>JKrvLYlfiqXjMFz66R$9!KnI^Agab_y72(jB_S+)semaQ@!Q6=6R%K+mO=@eyEfzHAWzqHm{(!bO2S6CXeI&E}<FBk-LEyI#UrE=g<d3hnBgUUerlsXX{T2pUFUYd~dK}cZMILmMczw%U3D2yZk4E7%W{3yo2X}A)==fyfR;~HzE!JLNzvGq$bOxjMMbNRMWa`52XB9qHJ(>!m?CR|usl}>XDU!83P>O&)W<J82;e~(zz`)wFzCN2oLk*p>e*gSomI!yBUBNV|ZUw0QF_Fw3?{H#H`8UkSK3y1mGKd4&b2v^Lv-PHK!3obO;<n+R^G%1W~X7{<L__p^46s$)SVj7A_VI?elz%;vlFHGf}^_@)a>t2wBV)}MH8vSt22SzBUJ6zU)a|{|*0D>P)LND`7sWV^=9b_t6=iN|+-D%2;42GR=Hf`2`PJX?;7?G4gT+swW*bgJYrL_z+l$m7>A&h{}Vkg0b_i+djB607X>C$?~2VEs|?qj)t6KTSRgGRrxNPnO4YFI^#$Qo+GC{>`8+$!&ua~x-_YH+1=JnZXNFpiy%ks5mp|0mxnoka_5%T@WlYNSaM*u%bahK0=M8^;)dMUXi;QkP~2#09|59yG+d<;~Cr%H-U1zwmO!aOB8#LF0TaRCl!ZS2i5EacgpEC7CGJ6|cGG22mHlRMF&CpA%NO+g_uPbVU!1aDCD<K8&<@#ACZIPyzw|{)f*IeSncdQ3t30(44*Sz+@MU>~Ye??JP>s(74<{vvh}m{WB#j894}WC9J)PDiNg9q`19k3;ExBXI0y16<jYx-AY;)S(RZ!!2u<%sO`()<p$HL)ZOp)@H38@c$r)m4H8?BN0rVEcE=l~;b?-73VAS57$vU)VV)hEA2?jq3KkXef40C9D6;%u-#Wu#g2Vx+MIZ|{Hiz=c*kvkftZ+h6wY(E&Dt|bg70mgr=oG>ps2``qL6{(-hyZLkkrO!vu~ALxQgN9EBWqtkW-iRGye4b~1qp-RX`L3x_Px~MRKZZ#P|CjKvcpEuK0%2kA)r=1Qh`wa8;7A|Hxx7Na1r0d{gQ$XV2X$-bQdgq7ZS=gN{9YfS8q<^Ah5O{u^qX8&od7FpyVILR9?`4KGuwU3|>Q=^u4zK_|K%7x(6g2U1U-_WbJ4ET7(KI2AX4&VRulf2R}Ym=Ot$>5unm}1pz{T<}(Sy!}*`hm$@};DSZ7}L!n;r(AT2i5|cbxb<OmP2h`hDQAAsJ>o4VzPi`tO`Lf@wkM0F%yqxH{6zK6F0W&HE_Wd_-E6YrvcSasdoaY)@28`D?^IypeR{=E9l`QG@ZE))CThRauR%Y?r-QJnXdb3rG#T$XdD5SzOt#^oh3R3jD`_9>~`D>mRG6N<2AN?LO$&NG7?YDY72@c5b&AxUdo;xyLO9IK|oK&>q%pJy+i4Qtn<$a=BWEy4&fTo-^PWM9~TzMVe%aR+Mecyqj(tmUN@-3O|s$(pc{)rELv8fHI_bdUlJFU&tS$nN_S-)xPs@MX*g<Oc8{nd_>pgu4~BTjd1YgF|=#wY}P3uk5m`5GW}4JD(U@=*<0PaX2<nyhkJ1;@1FmzFWo<_K*<@?KywjBw|gK-yOD^y5cU5BF`2WJWh8Bbl;K(CzB*Q66jGX2cR5w@&3iB|>|iIA0j;Z3D)ld3{2SjB^x(pkkCowmScm7kR`|MharOo08_8aY->THbI7=EXhC8K&STDF!9zq8Y`xZz0nFXuNYKxxmH7wu>TiS=tCU1s={p8#idGNw}c#f?<F8wul|N1I!JSJ>a?9=xY!^f72Wp%wexH4o&K$S41Ub-CMWmi13@Ffkl)g)6BF^G(5&(QYggMBOYVF~eoYb=Y;NDuW@+qnNtTDUoXH57Lpq@iVlV-whJ+dnO1Re*&tHmI^{Bv1^$Ew^OAVvb6qiG5pPN80=~N2Kr;D(D=hp?9X?jZEPUQ7{T->o88ofLiNz&`kiJyXf_W{7kte*JMK+kQ`w@Hq8stb~}ZqLNW72$d8NxUxD-F&L4O^#!O7+&X5n9=&s6Fey~+`007QyWT2Wtr<CN_Ki+MFh4r)DQ`b^%Y8!dP(S|l3jvrxzFk4r`p7TpChq`mr`zQ`$$m^ARH@3I8}(H`QjjQzF0X`dbLbhW<q~smiGEZXU8*;v@yD+ZMqW7+{Ira+9gVUh4gbmPS_AI^A@BK!zC+vlFFL9HHm$*o`BrA<GWSp1ICJQ>NG0*lF!09WJ8kKq*zCqYM7%bNU+OL`U%MZ8J0CHmG{V&S${4vnK5mpF(z*c7H7qdmIF6=sRX2Djp3>yAM8HG6doclV~JcnY=Y}K@uJv_tgGSnO1H*$(|~UfL<6M2hdo#@)Dx98+_bhfX_mB$+-OA@iR)UrcU5aGDYTZW%ck1^hJ;TyLu~}p7#h*%;4DDd$MzzRs1JHb6!7EZ0sq$?C4|_+E*oVZ(Ukb6->f#1%uOKBz$e<sECFvZwPrv4DJ4y=Ws|w&BH09X#23f$QvEzfepxphJ!xoRQ%8_^?vD*D(l@EU+TRp%O>fgDA)Lyd@F;C~_J{YbS{mh7%>gy@pC|wY%tFK-Z{usR8ksGXsjTcj5h{ZPs`7Xw$TTW^?37433a#<H{Q@e++Xz(Mm?yN}ofVUYLl6&(vI({e(pA;~xn}-?<?FvNxRm^5D%f%kT~3wCo}--l^WW=`l-VfkAiSF>cNwl6_D(eMVueg2(#*bQ%94|;8@*ifn6c2)^}u3{&OPfDcn=^D{$0SmlEb<lddVD}UNOU!{)+pjN_S5*xS|kv-lRaigXT3YZHgGvF7{2YzJ*3G@xsTEjb#!vU2{k;$X&=%{#}VsOKkgp?fZ>(ufroZm{FevL>J?YOk~F6$y4C}BA|;TlHexrl!~neDjWHNVO_Yf&a8R_f2%Q?QfFdD(%<hH-^C5cb}+LJIUC$jI5yx0lK22<81K<GJF0qm)EXP|Eg-pom<?u%7O+xBZxwcRYX^qs=8Af$dL=S!AUEj2%!>Ys!cuY0@f$vI8sG?2xTl)cV4-!NXSY^OEzv%1<GtjbdndOLV30#JL0b4(s5A*ueX0k}R!{Cz2PIBY=srI9>Jghu!unb3liAu<{BcFIlJ)ipn5v=3LkvW>(G#$j-T))fQ3{lVHXFpoW`(}i;d3<f%e#vCy<$pUg#sKh-yG)zR>h(5F?6=MKL)RePDB^MFg0hfhC00SCci{*yB_c~(;h7AAg*2<_o1keZmcj&b2y}5PpWC80sr_J!6LHyXzjrWQ;y$12nN9GPVd#=KcEx@dvD0($vXlpTC7f>SEb+t3i_O2C?Y_wULu4~tyL=}nnI1IlokuWpkup*#<hKmEUxr43E{1LuWfOsd|EgjU>7xvx&OIz8PS@ipa#F23e4gMGu*xL@SK;X-n0J+6t>WY8@;*>1~UxE%=ooENSFoC5@EUfjOi{YX)7);EiIu`=vM7xzv39<7yJ~BL#RWoOEi@P2G9ok=Q<FOH3EJPZ^LkGD<k^Qs?;ZFC|<dey}-^--t4Du8MurctFxKm-0%M|8Fe7r`vccn6JE<IClPeVJ7U<<1Ds=p#4<rX2xOoP>xMz`UcD+OnLLKRrIL}=BXnfhe7S2BzZKHxK?)OL$WCLE7hdg#%W6d<-jD{AS}i~JkQ`G8Bv$w~)3No8y9Jt1pxh3CGywuXm`g-E>Wqgmw+xH?UjxMu!E_TG^?Fow5CRXYChkQogpvozWyxGJztS6o_>IuMh+CBb&cM+O@Wo6bX^{XkRGwaM%OZVvnMEzFgoDgGN&TGn+o?Zu1cZzHwLf1k$bGP)w5=&Rlr~xpf5!u8^YkS$Q`2`TtANqe!5~|}x6>gm?F%Pi)Ai7$F(Piv#V=T7HW7kzF(vyu6qD#I9CKuT&ZBi*Bi&6~QL#590F(w3hLLe&;pY5cg`huG(yAGy$;~RF|6S!T=P~2=p|lWW<(34)=|k(iWoY+uyG<>QMJG-iak8&Czr~8qtCaq)n?->PxMi2ZF<Oiep{Mqo-IaXFX!?~A3hZJgsL11INkT^j`*0|s*@*md*&N^f8hMpSI{W=vA>MzyEFXi%ceugk<9{?|PX!XmZ+cZ;aDbx=1Uc$-ZL|f$iGdNgYjq!p1oG3=yaK4s)5v=-UpFeS1<!?~<QrB*pvoX?w`fr>Z<htnN`xl7NTu~Cm75sOcURH(5_sh=4fvCtK3b8V^h^v_KtAiBs;zI;?uLU#+B6ugxxv%=$Qr3~;vCIlFe;o1n4+(CdT>V1^@)r#M9#ZzvAQn2DTd>+Gs$sZbX>M7MAWS~YWneQ-2-w+MrmaD7FcjsgJZu~5F<%EpFHu-xsmK@r6Gca_(py}y`1rqV;anEpbI%D3?|qj>Mw*aWW4A>0sDGVe2IrjgO7bLN=QCGOyEoME-c0eTk;JOC)QrsL0|FOV{f$;_rj|8qoh4ap*|Zf?(hzC|B@Dn99e{D{9(T^jgGm?OkQ$+BuRViXtFk_E3_I$6tT-2(N!GZ-|O^F4dD%7-Ja}thb!sy{$(fFYi@9SWT%WN34*`y6{}u8D&|B<oQY%YKz9|JbXo!DU>q2vVM2P5=IA>Uo}**AY;Q`Jxh8Y*Q>5#VCkyl-+r@k`FCq*;)+O5WP0^ju)=htY^z}FF;0ecgBPi(@ugX1Y@LY+f8>4`O$^s+tZv*VP8}7h!zfQyct&p^?b=y_6ey2noslH;<)AdeispE|OIb29f*jkNMq8bz#BtSP$45)K$4Q(Bi6L?jl)yl>P9O?;zR*-tcLq(U*GW%nlnbc8GIu2y7fKTEx8(Epb40W}82xcJosvAm1-|JJ8s;3_*ztimsq%UX4{nO^cP<!4!f>DiJhI~95IeCDIdQoKbiafEUAOiYIewp3Cg0Gs4Ow?<GFt+Cto=nYl@hzkltO-A<f(wkP#p5^0recLcpCFoPwD61Z5F{+}`D`$n@r4Gm;i^A060OtMwG?CGV#ZD?`%n{}BpvAP3_TRkp8dUXg902Q1o(;za2$7Gd>?5xz<8GlWZ*h<1W-x&DsXN~4mCys`L+W)@lx;skYR81gykVIAtm52*g{g1eXF+xTaXoFA33|mt8U%F_<V7f;Yc!LwJ%Ga*9-MwV$8bT6oQdgMn?blwuvB6(BelMIjrkRxn09spU!;>7IG##3B9S!^a%B*QVFk~NwF`UBPys`_%h5^7+1$$n9aL-BJWeZ-2_He6ylc1TT)m_6L%X$DJiu1{+Zhuh@j{BhH~C4R1w<|)%{I~dgN)L9ZyY;tOpD}t+2uUwzEHSC5~HLRp&b|TjBe&nbrxfT7(V<jLgCQUI59bHDK_d1&Uh6dgffCfR*xeIo(;n1-?U2uk`#Raw!^%pu-qj4AZ$=w~$c1Y8y)>bHBFqY)Zd#YnXvc>iqg+RJiz?^qsf19DrQP7r1Jr>Q#U>b3J#$dp>|}l|Crf5vyt0H;9Le`B8YhQfcoI`|kR(BBA_jn$!h_Fb%roEfDNzG7{M-1ObysLTf*8cdY?u9o^#TQ>G}jyiyzPO4pd7Ev$1$<)0zqkYqTN2=BR-EI&McJGVkosW`?NZBU@I8cPcxcPk{NQ|s5=iib}_3ohCeo9uyBOC=3x4sC@7n!#u!)+D$}8^a~z_#<#p1%-f&4<PoXVkwzeBMtt%i^A2o<!8jjf+;d5p;4Z2Hj&$im%V!7{@v)y6D}<J;T2X?mQwY(N5%rp>sAFmic?B}rNKVEZBc*R3y6XgrLH29`?7P-u7cj(&M^C=Z@4t-S07n{L|Uz+Xz_K`hvMYy=>UI;m_~3lCJP3lRu~NN9q-u*rt5=z`c&y!V*3l6J)NdXCEz4U5S>sQ+;z#Y^}>Z&b$j8$tso}>$wKWvM<r^IZJsKWDd~J@U;4?IbaP1fmr1dRJ8<bUOu-`<+G_96Om~x8<m3+>f6|Lx99`==1*1J|u{94^{emSDUe~~`EM*2NAMt0HAzg8p{x?LM9wgDip7IJ_j{{RXqkWuPreO)>2EIKQ6iiaomz*R?%#0jO0YZ-HpU!voeb$PdU_7S*MP~2%cKMr?L3O09?S~lWj~~YA(3wwMg{Xog7zz44DiEIkYCR(yTU@3=pAN9|Y$pY1)Mpr@7|jNW3xo!AjlpUt_?t0o+-(PEX<y6m)eR*bHAb7T@Kja|VD0m0OUT;Q0gzo3Fcd8rL~$SG8K3Q{xpJ$f=;zDD+xaUajA&J-F+mz&Xoneq05QD7%|-VeX21&IlSV>lz@6UbAp$aF%*;bBYsY5))bxGfBgjRt0YSK%6HzdzYy&n4+Z;DbTm=lndPQ$L(@E2%5cH~kA#0K3W7a{=%OQeL&Dgb;YOH}bE>-<+ijLmCYMZs|e>G60eoL}=<<_yfgvLh4PP4tM2CyI~OJpg)d5TUHMYBPsNFZr6BB8gihUn5wcF^!FjU1bz9P00rCOa6=_c>B`oOoAc)(2Z*e34{1SZ|9=#VluKe<KECpNP1}CeuqJqO}E_FM+P-@x;2DX}va)Tnu<wRQpMVLt`oP7s};D?~&Q57x!h%xxS1ND=5$R&j)ATWh@&S{hP#2`Iy;mY?77n^jCixNpaKgR0poK(4IM#<xa8;A%pjbN^)XmRYh~XW)^HzWUe4sp4Jw90K5NI%mwTTM6|G0rI@k?sf1h%|FcGuJ1boyo06;A2-OfPe8x;y7tGCCK!7yrAteUx+AWg*VQeYV^h`O5O8YCgDck@u0#y+AzlXYRpalVz25*~=A^I^AVh`k4D7gDrGCNdl?!maF2^Z^!+>5f!8gwiL*OGnv7B|rnyH62W6-FdJ7}8b8k=j?QYmZ&NTu}e5mzqD^IyszfG}oSwp%y*F^K=Nd*oczA$<lQB_OJXjJ<f<3efRzE)M%?ynXdpyfJZ0_IjrT-L^4`WBl`Mh-p<Ia2IN779x;zXC^M&6(OD41)ZDgmGeX^3hECIK#O_nH5wfq6++F4sdhue_(0(|@fl}G5P}6i15!SIR88NdEmAFE{_F(nvPHQgZ*3uZ=$wv#wb2~7cDo*H|Sf9A!cey*dhL*i{?g1v;jn+4p&casG#Aa0ozk<YQZz|GG3f?|R)=aO>jV>VAcq;iKM%$jfNTWWVIVmHS+3um+uby}pfsav2Bm*iVNJ8FOY1mif1<(&{ior+e4h2Puh8EDiE%hq;+QmI14VE#Lmr{{JIr8p9;?jucA_awnaUOD0`yC(w(OSudx2$t(uGvRaih*s&wEPja4ha*KfCIE-H*C<7?lsoB9kxjRBRWY*u0b6y^GlcC{~KXOEt0hY9#XleLGVz50Z!}|8Nd{!4%D?unCK>r8>)A42XZ2@@<_ES4<FUiYXeFn?UP_0Eq8$DI?Ig;oR*5hH!TV|*p_3#g=F8(q%jDoQEgIj5e&ujFQcIUl9j)vBpigN1)l?c(H8_#jZPcnTwM(a#Z&Bn0ZK|(4mkj^r~@3dRV-zHRcw5)CtxhbsQvc$|393KDaJ_1ZdxFM|9|-|k|0t_nNo@j$utA(ZiT8UC{%>h0M`K904{s4hLE!LFN5NGsiBfe)=a9IE#03+hZIV>Aap@zO@tCoN@piSql2Tswgh5hOa!h60$_hd3BUws83YW?Q*n4Grvboh-KIzBtkqG&*BFNNV;F`#r5qdb$2%!0DX|EgPTR?(qC_|#E6UR`{<D;Esk6g>&K9eov~VsH#${_J)%Y+ODIaGn7g^TY_38<P6YqIW9?JrW4|+yge0Lh<!ujgQ)=Ez1m6>O<OH+xt$3$4iCWc+Gid~3EjkP4uo1M!p@0k9K#Ave2WNn$63eRxVUIHnRG$iOCJ$fpi?(?(5*s)7Z`uWjBO<t0v=g6f|9Fa7#Brhvu#B)leY64DaqjGO|OAG33EGYEha2caVPi<TDj}8W)|MlwK-OJ1-_$W9xTF$V*Y^nChUfRfZBPt?I^kEMNq7QaS;oo*5mk&v%kyIQkugca>e8{yaTutg{^H1;PRQ+te22{unvV{f^6iN)&g!r9dMwAH&j~95whMpkcjxZ4-%19@anizM&hY&2~YnEVb1(^ai%L~+h1I@%3PwWK`-}7+^3;mD=P`*~$2bHLDZAEt$XDTGAHh0pOh=_$*B`XyP%F3*>P#y}3#j=u8H_ir#gJY_-TDOg|YHO{v_oC51JHmbrhQ-l$Nm)ntfrL@^I||zmgq(yOq7|(gsTzU<8$+B&f`Or-ap`y<POF;bg@lAY{A-LUj*g7YL;h_|gtOtxJ&Cl_YLWLt83<xamrwVXdiv$kDS5IxiPKRR)MY|A`^8yH-d!3#>F*+QV!1fE$e&N!_;^8E1-Y&w7ruZaE231rK0Y$45Xi$};G^K90cXP`(rCh`qaOt;i^;IvEAuc$B}K&}MU>JpadbA`2Bp-Ig~0kY0bFLl+jIqiK9<%_f{YM@O^1RGgj_!xPV8)?stD&S^i_^D+O}4ETGJ`3oXJ$H+q#ipvTQ9J+o#InuJ;D`LT>sF!yL81ITRBUl(j-QONV!KqAi!jt)|tgsva3eXO<mVI<ID?CbP$Ny6(TRVL!izIGaa&_vnpN+xvIie>pw1Z6Mx~H-GF!O=j6o7iP`g-6Rb+oRnKk_Y&v0@*=ei;jNkjlG8xhUq@Aa-|7O94Xi}EH%|fx2mqr%02COL2qnUJG!%)FEKGBL$W~Z$5qL^Vg*Ltw_9BOeU}a>8aMqh;f4fB{;z<?FaSL^m8Cav^w-`ce_}yrEg?dg6$#@I<dTR&JeLiGu+pWEbGW+)3FffBTRHBV$rBf|gcdUtwTv31OaMG>!&6)g(LF45p0?Xm~i>gLYm-)-&OpZHw=~R-df<2<$7zBptL;~34zJre=s>e12Nl>KdynVK+B%K1vddf*F(e2iLuX+xA{Dmte6a$%<DDy_NMUn}(t||E6#M=?agyxYDD17DX|NAZjq(5C|A?th?psY;13@7X$Rd>-GD51=*T56U+LA3y;3IZM^HbG4YBjQuHSLxaw+>Z!{n5IajvfhA8^(g2J?9w`RPM(-V9;a3MiuJ7(0O~fA#3Z~O=SfX~Utvh%|K?A+zO#sR9yn`0#Rz{uOi5;{(#Jdg*}_%pBxF!D9QPap_I`_K5!?{QIsG*E6MirmZr{`_kBU*xbIB|4Bp&Pf_KCX##;Iwik7?_*A;xc~NiCY7L%Xv7sQ1(DR|?YjBXgg@6}TF|%GImzjCG{du){p&yPq4_@?(Fd0!&o?wR{0Y;1fsVNv5@sj3(tua^ihKec%|4wZs)%kV-?sWA46V(|vLd5xcz2h0%jWJXppcIun;tsQ1GESr)fPb{-;$pWX30C_w+{k9Dv5JEdUhN6epQ<Rci}UGz~_;DtHG+Ca+_`VW8SfUv^Urk1|23z~!s^o`5X5&>0+2R~>3Ss#4@aa(*5`0&NYeG9pO)nF$qG5=L9a(fE~3p(?2zBMY!^2=F((YF0G-~?-ZYiQ3+oC^uGDo#{IQ37k6zb^Ag888!(=kn2<H2$#*N%$()82#?@yGPm78rYWi(yta;*^>%h89FV;qEwxYU!<E*cMpvjC(V|<G8-3M)>Fmd9R!|r)^{Ces$His(#8EGs6}In38kG~zwxg;2gD`jQuloXkXT&uT2~uKz1`rW?Ty1eMGFAiyiJvcc}&e;`s^L_T7M=(zJV2!RYUx38_ak;#|}?7T**2)a7sZro*@08R*v7XX-S1R`6j^uwh1}Bjj^(ZNRnJ)xy2vswKwxJNpgi^#>uq;nQS;|h0c$HVk|`EsO0g=gv8q(-v@qN+_4A&#X|W&#?^ZRNK8kck+lVH<2}1{ub)OXw24VQ`k^!@k79^~8TiU?<KJlkwnCi_dp@_BpPW|ZD7jDpn})E}Th0|k3pIJHzE=jzJh4aJwa3Psq&<0v23zkVDmMgrY<@`LP6Vl4`xPpvwgJqp)?mXyohDdRWrsZzbO{Y{b+QfkDnaMUp7Nu^n}F;X0)+pGm~>#nA*x(+E{p0b7{gxapwUNC1qpaM3}@vbhDa%#g^*EN{)T+h*+@v=0FAd##eHiU`o|j?mOZj;%e3Ks)b|>?+@qaC2^hB5zAIc$qS(rG>Loi_QT#F3MPvko(-no<N*xOVe1`u$&`ayzCrW@8h>{}Opa_+)WwlUL%jJ^3l+d1Qq-9qoK%3`yg8=_y7dlbMCJ7+FnQ>hheQ-~>3ryt?2d^}2Q%;)#@n)Chgns^BHb{m*%!d|_PAtcR^^zn&n2o(=g3nQO{k(3QFnUkI+Vy|TWts$1r^z)RtxuADtM}p=%ym^#+>XGBD>7I(Mh#8ntomR`%)d{9TooYX`(8LIvcSwj(2j%8PY{T==U$2(K!|>=`*5h6Re=DFSB~+$3RB+DS6}2%o=EiL+M098Aomh;DINX&e9v`+{~Uf&j>@zET%rO)KX@?(goe+dw8CslE3YR2zW(`>9mW_|0N5=m=q1Jsx5qt@B`GRBoYNTx(X7N5Q^QxJkx1LiJ~8T)1|w=(C{YA171NS|Swt5(1wjlfX#Hsbb9jEDHaVljYh~;iIN+_w=7f!^7{yieu!KQVb6>8tC1%Vd^Vya5uQuafQl3eo5M3t02gL|&9uE|Z5Ug^mCL~KpmCt|Wc-D`VL)XEi49EY7EQdr+Xc6ozc2)*Q0-$x(@Yx5{RyceSis$Lhmw{jt&EOw&G;{hHSyIA(ra-khGq(#nKdH#ac1X7O`<3h%!hrM{I)f%Wu*ao7%|b+X$kiBhS-CL#`S0du(qkJLrsuJ9?Z8R~UM^n%xTw@lcjcfAJqJU%>0UwW&^0R@;;GPE5y>5a09-TRz1-qS3Zk6Mx#C$$BuZSoEm*^-=L|kCfN9mHp81f#UEyNa@kSW=8QM5oN#w%tKiSWMIXnb}m>1C0d7Nbqda;y&IoL0Ka1aljEf)33W-+cuiOs%oIO=CUA_+Cn#vKwnX&DCOR`Oeyac`YcmMl76S5v4dC-@uv&JfJ$t~v|@uIN*NJkqR*_=T!L7&7@h39rp%j-Xk*6@Fcs$#rB+m0blBcjJf;{=@_l8R>Pjzcls9<Qb9>V6o)OmzANw975?fMaH^X@bHE%@RA533HJbht&dA7o^%+@HMYr|XDyaL=Rb0ULwr>J#ttNSl*-ym&MOB?_dGc(iciv$@mvU?S}ec{Q2-8js&hqK^L{w2>=M|a8Kuq#zqd0y!HHs=wiJKL#0o3+QYQP_H0f7{6On;U9sv5qC2cX$F~eiH(!3}Gtrv(Uh?GDw3etoxY<dZR{lMxf;LOHS-{Bf61qzubwMy1YJSO$ZF|_nF1GEr_Wy(Q+ipd}kXF5+u-A!UeU(LF|vyR#)xji?ODHG++eeNjN1-oyt507A-?}*js_*gOJf)LTIp>CZ~2^@Y~a4)LXY}=Znlorm9w@%kSz@`)@Q=zoN8x@nHI!7xY$jrY~z}D@fOE5PViHk9ct3WwLY5KiBkP)|*UqFbX;XjmCv-{=Tk?LCE@mp1P+*O^%h=}ZROXVXZ;0P@v^2<J@dDLM74C=Gsh)Zkjc`B7@s012x)S45AMnP@gouA7RQNWJ~2YipIzPqoVgwfxf{VF`z<lBk$7XdAT5+_y-dR*u1_1hPvkAeRdcd(^-jkACei`8;ECbF7<d|9<QyTX*_^cldRVSpmK&MWLxxxPmjY4b0+N;w7<e!?RiM=?Lzrq3eW=u?|Ucl{1S5v{S&M6|U<I~V*{@uEtP<rFzlX~K;ly|P2z*b^Dk+J_yagp345?K7}H0VGfc*~$!N;HjGDu`4a4ZwHK?2*e5`j3pq2LYMoKM|(7@`qra-NP#P14+BTK7wct<XEHng0&0yVMJM51$&ylAfRBL1D)#qh5<KA61vh~(zBL7olD%|`>Iu7Q58_Mij}Qc1x|gZifG_M}MvZ{C#gmo^l;MIq5vPeG^)u1@(aWb3SmwVq-HSqxyF}I^&8OvFZx9BIF0cXp+gSC(pAd(7wY(C=S;!j_=&=PZsH<f43>GOvceGenw4K1Eim0x#av7VKEXJkvok_FBYtlyj9Rtb2a#apu4F&gE?HHV}!{Wi+!KDR*olv`*bk6mJ^l<sIugQS%K~zrsZNi2HAKHDGx#=To#;SloWAfsed`naKP`$;{F0Q<;F3F?vzobsAU&N@&cU+1MkSv-_EG`9@?XU@5mjrF(=Q$s9;S1guxXRftHX3y{xxpjV10+9CTzElSlG4{vUngJaItOfbowo?F&Ai_8-ucNj1q+YXfBD`u@U;9ii{<Agcq>?Pyylmga<u0eU@h5b-mZ7-_8yBbO^#bY(*a8G2vYrAa^fX=Q<uCH=i$3hGZHa|Wrn>d=e~`d^=<1zL8at`TFi?CMm0DcM32gwl{EX8e@ii2pmA7830i7?`68nI2a%NAgbC^o_8-5sFd5oo?xyOC0NMgOEWmRIy6e1@ub9C|=s2Kp*x}EfOkdJWC3pKxx+Ipqm_2Soov$LnIhNgV_G_M6umo$P!9}4SVA;mF`@1=t*%*N~kJK%>fjk}34Wj;=GZVe6XV*btH)tibbw_x`>V$*)w&MZsY-9C6F49SCL%fH=^K{nV;W;Im21Bu=w5B*QY=ByEj6JagaBy8l=OLhkNR>Lp7;#O&4wiBHp#4g7_;_5C8KoWcw0k_%2yT5=pR1;19pu5-BeI|x^+<u3&|6<DB-Ux`*hV>6YnALN<3C$YD=uTg@&kB^kYMq>ET`6lB{i+Ut(J2yU3&yJ{&rJOF%Psm5u9%Nu*Gt{vf+@NY*Xmt@P%9|iB77Wt{=1jv=d{CSA`-%vN^b~0bN@@Zp#u4AP^$_cGA{Ix8!gF{OeTAFrIm`OVpMwcH>^;E=asXH?OVuf7?n^jchZu@vGsHZc19!1$kU>*rE8sHU!8pt(m;uK+tX>CbPo<R_h(7%%mz1m%@bGf(_tS=aSJQN7RiNmOcaMzjN?WMY5jhH7XW*@^|f=18@G5jn1fGg^DG-)rB`tJ8)$xsKLvlMeT#6+je9p)#fo8I&Aam>Q--?rz@|#J|Z}o*s|5zRO^aK6WIS+U`jneS*_1j7v;_JeST*Xa(<?8dhTb-prkrpL(#kIjqTZUb9vdSxX7#g=V^5ow`|0bclqZ!aX5Yu<XCR-&cjwGN!DOQWO(7x;FV1lIn1r`0$F$TJHb(YAD5ToDNU5~S4>$XlDJdBD&6xyz+y2-mh~K0*1#TdCtVuvKDcf$dzg8>(WViV`%251TC^b9-8#T9boL5n0PBe!L|{s(s^G^M;B-Ee;2sfwDg;M@BFZjyt>2SZX9TkSt}E;D@nV@fcmpIN&`6Ms3zVHWsYue3WGCOXjB9ge>M|?+yT^AVN}d)eW<oi+&}vx9+G2=HIEQgqmYMm3<}sn)`Mxb78!Qm}@GgOjkiNiZ5wn0Fx&hy_sD{=sPl{#iuliKuBP<TZN9u#S?4)SP+K1t>Cy1vRP=16uY-~xc==qzc*CL_z#MA}$rXh@9AUjorUh3nwh3VDdWdPkGx>f$%7@pi@?za)f^h*=M;2w#Jk)=ty*yrrn?4Aw3tcGj1pw8XY*{Xn<r#9+v)qakpo1D*hlp9Okh(d6>hKTIqqJu;&q%To8t_6ez-<Jjwv82q-0;*>de(<Sp&vrg?qph*38`j!=Nt*>L+m|dmhebfPetWGSEG7DffUB-US(@AVff56*l=K!%GQ2uDI;BUxalN9MQ)_Z;?@f>ysCFiEY`5RcwYa{+m=Wj2=tu!YEsq}1G60V;L=6H%gw1h^tQ0-fMlvWqE@P}zeN&%ab{$cx?-xV-`lqMqEEb3EqBQK3M&FS%$207|Sh!;%(Z7G~{i6c=m>R?gX6Yx$B4edtoB->xR~1a!mlt!-OrD7h*7n%S&;seCAeoiTSTvRK6VoKGP0S069aTg#S+Lh9Q(F-v#)-47ASY>KFhv1BI11FcrFs@%rpO)TveOJJh-e$UogqmAM4xpEbG7m^190>rv_2Lf&qxs^5?{=lVfFAGFiX?C@R+B>pUb%$R^sg}=45kEGhtQ6fGFL(U2Av)*!uA};_~NJzz_EXRjgIhM|+|u;6JLEY#FlA=`;DwdgY9k(jM1ZYb8xeFa|rv@$#s1Qyt=va>VSDz|Y|0qp-C4f_U(?u?LbVzJUvNW<hVl5E~N0Qv{UUCxMTb+Y1QPQG)n0(jCIirliMwX=v7Z@m?p~#7GU55LTg+f86UnydHw&9x`oKeS!wh)uneeiBR7J5gR|;NfI^B8KMQlRSqoHG<SX*-1&d1)-&RUO!EqF)c4m$l3}5~b8A%<B1Wj=Vf^(dD;$8+)+8g1sh%s)U#gdXtsTJex1mCNc)7o9QwmvQxa=hJnHx1cS?+bB_F@CoQJq460D1s=%;U=#5R?R?GPW|N6c@L$1ay<2!*y)!dLils2quj`?hO4FC}qeAo^)LsHEysd+J7fA3eAItrceS%fSw?Nj%8Q-kO$-J%oX2~j{R2s1caK94c)*HOoxw6K;)E;wOr0#fZqBrovXktXW*rKI;$%3*pj?%bDl%vdB4fZ*Sk@Iz+7fVGipu&Nj;X~w8XBt%USd0SdU5=?A^VO7DaSN(HTvXxbJ;Z6Loe5@kM!n535)|H--=8QcX;%<183@O+_Cc$&05bac`1;Ch7=D{?VdaVk>C*wX$*dcV;S<a*D4Lg_dT~DyZ%7V-Xt2;e>9{nHVv90`{@TIxXR9EgoKgU@1TJVyLzRz(jdMtT9-W?S-M0Q=`8)_tkoaC&?$W$>2NPl`gt90$~=*`pSme6h}D0LjJmAx#c3BB%k4Z?>W+>ve62ZOQuXon%R=tkIAdvTo|fjM8n@TXH9deBh0-Aq%5lt>H9IlivmHMk_+JJG6InBA`X5Rh&E7gG+MEb{%(0FroFNE+>}4d3<v@=Fb<$+03FSphZ3u95=qRCF*eSPSiLNmFLfuFLfliAu0p~1g4WAq-oQJK>b}3CnLx|tXV9#C%I>;=%@9Z$fLMcp5SiT;3x}66^vMyZ>V10YgR^?ve($dGo9CQRP2FWzmT;xBb?j*yg{DB=*i9!(q7CYXh^2x9XA<!C&kY0nXUeq@i{KLvbmoLb1A^x@pzL?cqDYwPHtEc~o;SZW6gSOqoEw3XJyhLbICXIQomTEn6YQ4yfdl+X>8~t40ZYu|$=!eFZ<9%#JXG*W<z4cV5p9kE4!KsLo6V3bVs?%P)Y?IY+lE{r60VY3TrxhFz}~j4k>0+=PU&jNi_LSe#M|nyyX&5oxJP?ay4!WgFYSe#RU;ZLR~&3RLl7<fsjrKyBDVwV?q4VoJ#K$Y=m!>{7BC1L063-yt<_`0oQ1lbmVzRPy;TMC_?fCP!4f%L*oGcj1F(39h^Q58z6`l9LZfVF@T991<cI)gF?X*_V{Cm0vKzE<`_GgA=LE5gZBhsw&h<WPAw8>3=L-m9U$)(s?!f<x-qc7e`QonIj*fjF5#dtXC=6yOZj>m(2l1hmwBA$CfGpg+0oG}EY_=I&{pKC*o^@2S+$#lyv+^J|39y3r_;+~Q_{HD*VaoRjw{3;r5b%y!xCmz0?k~Xmj+NhIgo%mbx(N=0_Dbn)aNgZ}dn#pXTs2k$F-oHr!vwim1)k0CUfqR}mEJue_5Wm|>UKT9;slsgqDU$~SrHCQLc_n-VJren>o$yhU&zQTAu*k*DlnN-*TA52R6N>=g+n*PYeC(6T9yI1Dalt-&7vCW-m?KlzSQLSXK~>4<>qdhv4vin>z|wZc)G0zVaifH-Npxgge^Fw%gXbAUN4XyZgJJ{UThiL<Xw$#Rf!#Y#*(o`{cB9Io`T7V?Z`f6D1%x%>uF3g5-!>AW!rd|{o?O7-is#r9a5E;j63WG6xue&Q<TQUkY7yiQ@a!FR~12KtnDui#_i3juI_$p+g}>7b#0n!4#sC6z}%TxS;X%C=*}u4hXKy<1O^RZ0_v9M8S!zA5**Ao^_cfuzuv0b30V;Qm@v~U^xsozeF5Cg%=0m|kD{9LBH4F0Ge1rnl?wjbd|U=8+1_Ph`PGaE-BCOlNw%c@9cJRD@7PY`V%eq)Ej0B|FpF*d7X%#LJixXr0MFfT4H?cizVtz>o~}8{WZu?-PIb#dQcTU-B0Pt>pV705u`x7V4OG?SsZukbK4&_yEX<^fcwQpJBZ5%8o|HKHPo#i@Qb~Z~g*IMtSPUXaNeNTTKRdiT1~iJXoUf>2xnWJ}1hF@U4<NJ@8Zuu33snR;<~YoN7j&KONB&lmyQ=6bILT?qmafY(Y`=noCJAgs1z(CO7uF|i90wlk=;y%}FJ5}#rh~zfi<(0Wr)NwaX2|T*Y}jR4d4{z)Px#m%1d?<&MqviFt()S#J`NfVQ^XPBX<<+Au6&9x(4tA%dy?uonefDg@kT~`!#MIX6U@a~n)^l#A^soM8|$34Fc6CN9&kp~zOV~wMF8n01|Z9AzRrU)#19Awq5gnds(A?ETIVNm$Nr&?42!$w63~X(hxodg;uLaZB?p7zGh^qE$6bDkuAc`s=MiiKJ|OjUu&X(`sqHq&I6r56B0dka+n3{QH@(ZzKi3))-a)qEeBj2eq1+7EOoEb-CNMQadu#e=-WAkMe@Ee6+hs)iu$|X!=H{?%Cf}+39v$1Z4}&+8sRcn{w8N{|=m{!DjKgq}8PQTX(@IkNmAd{|s=)A|j40rXp0(-b^$>wuE&afo9TVsKK$ycz4bX=oRc0;FeE>7kUmoNb`Uquer7>K7wk9jk-%xA={7^<xYBFJ7R?u=dPU|%#(RN}lOWag?&(aQXw5uC)$u_`ZP~*)LId9BHqc1jLDq?aoD`{jWNL#3tWgOegLz)bibM-s5UbUA`yxZ6#Z~^izF*vd%iN;qcg2YZ$QAgj|F<fWwwAU~jrEK!3#i6d*6=RDPE!u$#UJ^f+;R2~Ua0eiAm^5-Ysh<mrYt>U<P{o2KLxP7#wbX9nE>++qzFcRw!%bNg2@SUzWl?k!?Ml%Tl=JP;Vgl#)6(Mu?nl3CR*b<5g;16XVU}@MEp|zJeS_W7x!JL+ZC8ew@CsgLM-7v8CWLBsRumUt?nKq(Z+p$M{h|;7mhdoK_j|yB{E&9~}q=sTJ6}74+o%x-4c>68SMt?K1j-Hqt?7mNjg0iCW%H2pxipHO~?yDd%9W(=em+4t`sWHV&F>H=Fg^j1-;Y3Xy`QA!k9FRCu_b1FGxw$ZbS|8|<-J##Du>$l?%Y`cq=-AjQ7-=`AQdtL_ci}x<ofes(FHDaBojkj^O(ncN-%FssM%rIx7g-5=+ApXWU;O!0EPP@699xO~CyOCfSXrmmFfu~Q_pjiSnn}AlXki_s>*$yCo&zyZTk&MIoBW>h&(hZCy5VT>5u9P$z_rmOMQLf(gBo|x@pEnd3JLevf?Qp065T{yrFK5;Zft26<IDdt%xgV@NRK3s0WH8x1i+e+MPc*V#{xKXb_w7a`d*p#->on=u}`Rh(7z4ce+8caLz|e|PPpg@+24rcUq4OaCWeJ0AB#PH^Sq)Ed~mu1Lvbc!FsH;_9KF{_n*AV73B9&UX@WRtJtCLIGqq8<CmppZ8i5o|jMa2bJx8MVoplxBAq9|$El2TUyxdwLi?ZR?$V1|;!>7Mqn8xB@x%FBJK}889Cu_%#UPFp&&ho(n%oFLkE!J3r-G#PZ48qXF{o4@rEB-pM51UJ|l<4Co6ZNN|{~anVYrMx1?`_aBOH|HZr1;MrA9P9xN58TSO^9vt6z)NawFWX;I+*F%)>_Ws=EuZ1*iH)G!?C<OD3lHTI8=t5+{xxEop~7vNJihpPNljI6Qq(Byu4f{Kw!GNUMt2}-ua4>Yb})&*!;GoV*3Tj(JV)p8mVG=U!x4V<If?fg~{c-ZnLC}t(57G@hh`BQSa203T%zQ0cwrs)Fs~2UoXNj#`>7o7Th~k)?&lijf%x~qTyumFPhu2R@<h$rdVJstFQ$Y;Pw=xu<e70`@eD*Gazq*t$lsRctVAnM-`du-$*lbDOIRUIG?GQTcqSGv=>zr1voCBm&&M>kf;wMqUep9%@xr8P6A)tKT_f?+d|=4GN<Ur<eU2-TxKSEsYf5VlkQ9k8en(gv`2wl1X#{bmhMV2=r6DZ5K7dZJ;T%N<BE-E<FFDQKdhRMNDuc3cTk{Ti=!f|%S?H@&pbR&5+UOS7($vv04HLnSSK6|iR$4Eou1HYB-vH0uPn=pE}kz=lb8h;5(~tevg7oT7WeI87wih;B7Fvfkq~C@`0@Njp7hav(;hXXzx~Aqm-f_2trK{a)r3phL}PJ5L@EbYZ^8y+Y_OTf4T64PTjowxYly%p2U1r|F;y=+TI{AOFDR+^6-I9z6aV})cyFu|er!V|%_(rM#5vK{hZe(L+6y<U5=ANgoao_JPECrEv#NeXg+s5{b{9B+Q8aLUK0<>zfNObFI|0Smljdm%x}f3?LoyyHAqjEw=8KQ%K7+S5jD}-_80MgzZq}>61=;GRq5J9`{`N7-QP|N4y?e~%RVOgnGPt!A?PdLjIYUdz&EWMiTuh$&v#AK=^h1Q1o>fae6Jdim?MMB6m7{4&ZDI_pN8EbufheA~3g3Hc$}rr%{oaxT@U28BU_^v0c1TBF;FKD(jlMD?0l`657^nu3vcf4JB%pR^ESNM0N81O&>OVUl#;5LpOR0wCw&%fX&QQSbQXY7=&eI}1DjCtS{CYS^n`QQOy4RrK!1{~Eg?;piBCO}DjFS_QHHy`%+u(W)5EW91<I@l^<-?^7x)sF`q@kdhR!nO<@YvgpS<jny$F5%(AUon~uB^Ch#8{QDRy%6r@qBo&+-h0RvAf#I=*Z$kTf7MmZsvixf%~sXO<I!)O2E|6TYm@iJh0gQVY$GYACrL*Y7@&_Kbg<MzQ$@Qkab%E0tV5=MtD`jm(Rt-tq}qN+L8tL&v_>Hb)jGV&8KMU)4RY|U>64G^?58UJ<#ROl#$s3pxXsDv7R-lYIR;m6T6T6IchS~I`jtk?C5u}+NLEmfacChHXJXVIa2Hr(rEeuRWqxV_<2}4K2P5x6o$AUv?bmomYKnNLA*e??cPW{He<}NZS{iisYo@350dg!R&-T3x=92{MKPCsdTBERMm)^TBtl=N8wS&jw#Tq^nAp8*Gq{n*H*&N?X=T|z&PMpmfi1i?ME6Y(uayHp&SZwp6=m=pYhMf%hrq5H@5EOLOXcMMI>gd|ZCbi>V~WP!V=ewgDI+gKLLT{!$~>hLzB~fiHg9oRxneU=O)K}2aG;Vrpk`kuH8}?Gh#<6=2{%6{DMYg@FnwI;6bS^=LBXBfRn8b$pRR6oF2X6!oVp=yNiKS^Ftg|JB&y*qC0yG8?i~H)v?P=L??$d>+*>N1O9to=Y^)fyYAjMb5;y?>(@(F$ojtB?Ub{xFqG)EEEe}5+nm4@R4UM-u;OoS43x~BM%%r*=&&cW~{W^>%HNc=zp+1EbsQkP_rLobv)&WVk#L9>_PsZf{TiBB6#x1m@ry%_%dtbFpPw7@>x|Xt-oR7ouR{(}=F*~eBn^e8V9vefg9o`}hE_`;7NHkEa7Vb_x)+7{yp&#abGoJV|iU`m=(ANR=pu%EyxLe*${%P-G?zRg^r+qrpU$s9Zv^Nfvi_c!-ccq<NuRy%LkR3QZGN}-YC($QOc8oU+%YkHNfUv%!IFys8R8DXwfj7;w!}ld(2E7!Q{nxY@^O$+aGLMuXsT#oFOAp$$=FG>B<wRrg-2fSP6XvX9d+Pl>u#dxboJz`3AC*(yDEA4J4H>lii~ar$+OR-iWn$RC3%3`-6UD&N!DzXA04Y=u8X=L&ZbPLn1#dF^NgW8J(+eaoo;9`!I-x700rw%sI}^OB;yc~TFV;#6?nwO#KR{v83%5m(7O5HWN(DNk-jx)6ap2tOLjfQMU)~kD$B_!J?c)L9$pqxmp5VQg;xpW*CHvcFjUP$QuU@kx%+9*{;bwP4phLSu3Pb~IU!T%=?*YvOuhkJ^GtbFu34G*--VXSF74Xo}Glz2ipVFgJ35NWncHRIbU@|Bk{7alzp*|tak8oXs`EX^W*}t5XH^9xc?+)&CK5h(Psb-<R<K!xEku+p({ifrI&Dx1f2|%;J6Qx41uq8C^&PS&!Z2;1IFe&Ms<*N@`h$8HsIi>vQ6d1jI-x+29xMF+3>oZKK27ZO@Haq;6f=A;m98qQw?SaLrseOWgT@06XyXLH^`yPM>Yd13<I3_@U%TzjUz?>Wg6foE&;ol+1$^hYk!Hwm3{R%Kt*2TfDe<^a!_X)EHT5jmt-)?Y*?{h(Y;_PUpDdZ6g*Y4Z2bQuqb4Dy7^L~$C8vJS@rbu7Vu@U+j%spFUlZZfG-4uF;Aoz~~!4NuHcZw%X#yv;F%+<xyr2P1hw(*jbfe&+nIQW6CCf$xFWkq-64rTBe8ZfgM36~?e04tf%$ApE1=&L)TY-x?jwDuIZXqL9AFJ#>fCJs}=&fo!9*m%iR2GR1ux%*75%X#c+Q*_Mz!#56I$4Ja0dyOaMz6qg(sAY{#~ij)_)dm5oY5{-_)4O79h8w+|QTIEtMhchR~-7JOu6CJNeTLzDrz?l&DB5aA3*}$7-ypms72KwjHv#l7mYh6V7FTRg(zgHWtb)Arwl81h>M>VQ7vdf=?E(wH>x{XJ32TDZXOjE+ESi{=qf0+p7St&Jp<&Oec{)Rxm=K8n9=chG<92M@gjPf^+l^h#ayWVpd_0E)49U%pm2R;^o^Ft%uKm`N95ADre7l}*t`kTeYtJcmy%FiFUrZA<=y;{$7ro=>lwtQ&G>i4UX>=Qa4-*yeGoI!KGh^MKi$EE{G#9P#D2LkGo%btc{g$O{?TToF;*VqOX6;*gcsUj-M_OOP131;xNm;~}bR3PM4iG%P8cO96JAdN3sV@jPt1vkO)FzX`y3b8DvZ`1J^ev0B=8sW6Icx(g2i|N5|rGT!?Tc0cz=7hduhK2}_eQVv|L9<FI)(4OpF(vX#q;!gHY|NNMHF3hsP(j{2h+nul{~G7ho1|#idOt@SIafbt%n1xyyPS_t_nm9A#S<A_KCz$$Z0QC{R+2C-%2p%aN5lbr&$>A=1kqOGkM@tLt2K3I`_CU0>kVTB)#1w0O-b_uzM-6_BJr(8(?P7WA81txqk^~+AT8y->xGrT77<bb>HYXma>u_@jEVaSO^B5|QWFPSbb&LXHlXuwt|kEyIS{`*s}D~`P*{{|S?1Uf{tBWx9YQQJQxCOo!icmKoSN5E+K#t}h3f|Y7pHd-#p@RnA0Iu`S_?i9@C136m5uMtkNLd;Wt$f77E0fZNx}WNBM1;0hBee3**!-p+s-|ZNIV88NvR_EhXpw5i&!c>e_I`pQG!##7O?n0Iy#g@pK$A8NG$wp)-sSjMUqe)i~F7UD@*=4{Bwxo91(R*%_-nX$wjC0xyayBer&ibjH<HgC(3(6DUzKDSp9FMBtkVgK7uRk9+>`}t58l$bUOWwA?)(K2V$5>EnlfKeXlF56fzwF?T`p74F|A_L7RkliNj6i^n4F3U4oVCl}ZCb^{PJ*Y8sM#Vz-(<@QI@dZ%BXOy>nV#Os|hR{k)2g);OFiN6t<fane2(`og5qDpcZODj3DgaH(n1PH89{q}_nDz#)9ifN|w8ohN7WibM;a%{t1v-1I#LTwU<lQ=NodYg&>sVsqnCcRtI<o84@<UT)@pSA!J`olK)1oOQHqnG<z045TXeqtZ4KCsdO~?|0n~R7f$i!RLSmDsfU=B6_#^F9D~|Pej1TbZxejko<{{S&#<PJdfQ8g8K6$Ri5^_(x4!X+l#lzO?5xZ{Z26Qe-Gco(UgpZ7l@;%ZrMx)R#0Sh>v{(LJW_1JC;s<j)f-A;rXZ$B3)uZ*%V%;NEiC<05V`HE!AyftLDJcWE#eC)4A3|;a00+M&0$>@te^J)2yt#H17o(sRc9^Y&}CLKyK~7P76U^tmmqoxF2go6mxVUTjU?b`@wgpx|HQgf^tO5f>?TdNsVOn4Air|@NY-OF<=^XQE0e*@x6mT$-XRZwm;}6((N;ZXfq;vUt_K>}Hev6U)YF&i!2i_}OLp<QqC%ZpuWN|BBaTzh@?l%>ySmDs+nTK3ELJf-I3fICfJ!di!@_a~S^Ay@LgMShpB@Ct*@M}cyazRgu;{N+#b9R&`CL_=5cpTINUSziVma2Hktk*Et3mL8{II~us{%=k_L?Aa2f;I8`pZH1xBct{il1EbosQ-PpehTpAk^>Y%oG#7`02VEx>R`xPNur#XXboX0OWViNv`bY<4T!NQO*UEf;1D1p3l3l(EKQ2p$w<!M{v2_#WkXJZ+4S8n4}m8mh~IFWf+ipB_YsyR^pL&c!xNgp<N<EyHG)@mPm*Q+#1v^Urb}RuY*-yo3Kd~!y|SpiSTu}5_^qRy3%9w>LYc~w#BVCw%6?%X8YE3+hCv(Qyewh8XeY{caJL9p~I~S^7O<yWFYP5R2HjHOvUW1<;_S!Mco#8@vcOXkJ*^qTOdKH2VM8O=*zQNq@9R^U5|C@9hjp9WNDKos|?e_M4P`>DvAt8OzZ<p6l?>+`Wj5nu3n#)KHr4nTO*?r*A4510vCjD)5mn8a-UBp)=7o1PRkmoO(*u?((6RHaTYs~^ey*9aEBycT;b~*-9!=c`P%O<pgS9iix7FeJ2o*J!=}29JxRjX33&2>f-&|#|Da&38*uq75{x$0W4|L9dE+G*kt_Bf2uRD)3n4E`+>`*oprqZbwt|rw650bIB+Cp6-CHXr(aHDHIgG-da~Q9ajWFXs!llSmGpxorjDh@+94225V|&YCoChZ`V&L=&jHR1DO(C{rZcmy?Uopy^u-h0@sr~e<1EWEmLV=vuJ#uR<wl8x*Jw>cpNZB{~9dTFc4K`H4*!vy9xO`hI@QEnU`<69iRD@AXxNzy|%Ph>PemD(5hYhuZ@mj%F_3&Wa5?qG(WN#hj7)v?=asCU#W!l!!(J1BgU!mb7b*!r^r0wOoU^)=_3@f4D=X0$=&|A&pUcziXk^lr%K1Eb-#xhgsLCdP44fo47okwSBAGgpj*U52D9iuK(IHQ7Rdto=c@dUaZ4%;qMQZ((xBfg6E@wek7z@>7avU+u@Dc5BFSirAk7f(?Gu8bRE>s9^7&n$VB%2pP3Yf5m4Nm$~=i>u9Ovh(a)RM#LY?wSOh7`dxaB}T#wg~pvq;eO<d>BHD6t{zoMg$ll+Epe6zPQnI3eD7j&ZmqHPNns|&SXWPr)gVz}c>b)-;T%qf&K>mq3vx!&N9_d}ZE|UPz4dM|l|9s+(Eyk2LX#?a5>!-N0Md#j9AMi4F#58^D4zuG*!5;8!gx>GHf`}|+B#Z-B^<@LO52LwRf_L`gAD(|P>hs{3aVigWcpt^qeMI*h<EmX$$sbi`Je1lB!~e$=$%VNuv3U4w8Q{7LGdvP_SZq*^6%ff&-4lmK|fpU=-mT4z_09ce~T7s{s8dzudIbT`%|z-C`7xhG*DnXTO_+cL__}`#{q;xyd#cnHEG|qQCXvwtXi1FDLqr3p(Q(eIx&+#uYN4+pvGF*iVJd^s)~XG{0|?>{^Bk{ZoG<Oo~!T`%I)46p3&E-oZhPN+k?Z0EZy}$sE(PKn|;d3%ho>pGJ*89%QIr4Lf^G{czBPp!=R9zO$JYJRz;!yp$G8!j{uqP`OZpTJ2Mwujwv=oy<lik$Q!|et_+*Ka<-Av&7Q%K<z|pIcMqF9S<5L%IfE>$_k0kP0A8!3>Ls&`lw2NnJqX1QEZI(PcBe8(Dc%gGr}>(^*7o$@{T8F@Pb{4RZqwF2P0YM~@YiV4AT%EnJB!R{(y*o&mR2$8cF>HuNX;iHUp|uZD0oQP-|4y(WVr0ET{_~a_zY@@?g=jg&jhg05^k2sMZLwtIf@MCu%UORj*;J<KD#V%M3jv)XT|rse;*P?6a7xYp4Ooo&4{&X!<I4mgjZa{yP9wU@%in3Y4v|hCPVRWREMd4Rx+rf_4r6{wcNndb8~XAlDZoL#kI-E_98V6TKAzeXly?~ObVl$NnvelK3;uz96}q^{v*42CB#(P8b862ewD&l(5;w*KENLI1U}RQp|^S_yj_}70F+y;uRWsI;2*JlACA!KJsh|GTJht~q26!PFoshIX@o+aVht<pfjW15wTwrZPYPS$o^92P&;-k_6+Q@dUt@23O1FJ~n`7&pMp34;p;YFcmj&hJs!6k#u0tCarZV6ISUi@()bc&2#6H$(!aZ;VQt(B0x@*!7C1or$YI_pm&$%qAw5=Y-$8n@P)bF2j1J~~<fXtG{gf31zw~)QnQH_%+GA2m4(92f+xN`+%3d3IRbBKCD9jBF-W!6DD$c4S+i%~IbUd^q$CRs0#lm-&?&__vz>oOG_eDXyN-M9c-87Oh%ku#kyw7{Mw5R!0=D7`T|v?E}-Z_WFg4-_Cqq3D)yFx>8MlEBu#3tUfwl(<vUP{iKE-P{VjJ?o}m&|F5*L8gW(m6*id9b=`xK7yvSjXbW>$d_FrfRd{V8-9{W{ekGiBpshQ8{wuGlg$HrzZMRGBxaX(7G|>HV6z1Sl<PLXDtbv*iw!|jzKSKi%mjf`TQ?SBWfd0H@*u}9KTWih7dq>$8$?qeukS!kJPS<*`-T<qE!n#d8R%9^$K;qwpGD2dppBSci(F5}w2??tAL)kfL0rjO=E5fh&>zD01D^-r4iLq=xF)nM$E!_;GMJzT)FP`)?1(=TI}uzaHDyXgYl?nuoAna1PqD@Ld+V5av{_hj*QZ9`4_m3OKKMwEtw<l$%dOUKutY4WCtjN5zQo0G%CS-Ml@nlXR7UWS=%O+PEZc(i6c(mVrg<h5T150Z2M}kZLPG}H0l@ggga%A80TH;+*zC`U-0%eFo<0FFv`uXPCPoz^^b~ZJ+e8gSZD^hs6>;ti5B=U<kS2NIhzJzPI4nMh*A3YrlZ*YY%E7@7T5zE}@vtONuMD*63-=IDwvKI+)F-7DkL4JB$cuV+Ci%Wh`V3vPxRKI#1}Us6oo#z07+n`Cs%fL|)K$J5c}xhRTd9@ZA>)+X$Q$)sJ60lLFEKVVJ5nnDCyTBNZAIP;22oNgC4Fj5NzovtXOdlC88CzsqCqF?Q@&e?1lzSS^=SdYosYKhi3$`-j|IkR!Ob}#Zmd$T*HG~E$-><$;Z@2NED2ehd$Ekd1P>f9g%Ohw9ty#O-W8df_Nk3vvGBP_GCZV^$m);QYZUwSW0efMOSU#0Yc~s_paUW)Y9+CXDKyNvri=mwfko7(?%<xR4|k`T0RMOB^)R7WU?hc0okvV~(n}<mPLP|sg@P8uIL=mR4vS;xtDz{OcNnJDxC5Rj@_<Gp$W5u@o16|-@7<GTi}^aUB^d&nj;iyth&o2Gcb(zpvcN9!Hv>RLC&QhtgEu$&rJ+W6UK<+#6dry_wd~+nxvR@Pe5ZLryoN8)A>*m10&=kk74$YD0}a!`ml}0IK{l4wSN1JgQ!H@%PsjV(&Ya)BM?U)@Pd8$j%II#xp3de!Z-JXq*g}Dtrv(QQo(30zEMG)-)F+OoDE>3PR5oc3tdBc(gQY3c^ND~Vg%0kI1Ottga&rRuQZUk{y?JN`Y?Ha|+0wDZf41J65t(q1@w?B@U@<TkMg^%4fCew^@*qUCXLpfh{jlJzcE`ITjKJ&a{_j|>j!<r&U;#fyThnV49&bs^_oG%US7cX%R$%Tcbpg7*<=&;}VHVoMAifJRJ(6WB&D68sUU^n|Zf&sU!+Kp;nW~0}!c3%<ivKvrziwx9SFMzg?JW(6)9)(57i<rH*D~a#HIORGtT|O=-B!pYB&MkDs7KTt43bQ2{mXL~RTQ3vUFp-eH94u<6j2#-L7lhK>rbIxWS1I|$u&l<h(!Dqz`IiE*D-cxYEXc0t?~eksOe`$si0bO`Yc$suY+S?7~;vee;*n@i9Qd*;-#h`xmn1*FFAh+bidjP3{o4PoOI+)KklMbS&FOnObFt-NoWfA%mp{nbM*pN<$AlTiB5@tgoxp2hnE8gZzH^cge5I%+dG0jwX<TYkOxwdD)6kDnMUVvQ5I<65WhherJMo*Q@+WpV*OY{sAN$RBE}Gj3*wTO7KQ{8?w)Qf%bx^#3~Egl+GegyVg$^?2Cejls&%BnTDiA;t^Kqg3&bV^W3^Nm!i&~8=g)`e&3#Lg)uukjpN=T!;nLmWsvB%LdFzlk$A?!iRKKt1e2i59i6FI|(l6(aKa^L>lR6Uy?oDx}(@+o^jF^lZWf}zoRD*qNsm>k<YiyUlhNI|Wb*_LyYKu~eg}y}ZNqUIRh9U@Sz>wvib%g2f+lLM6SRuo-06L?Pl3O@2IiGgAT}ArQMqaMXy#9__UVIQ~Z$RKM{G>4qrCuVv#HiEF%q7Zvq>K+!6ldzi1o>2K$z!3}HTYIlFyYZb&kY8Lh*?<bPKUVJP396QIeR~&a-eq@&ovCL3|?Y5<_=cnSWD`ZFbujT`iykinuvi~!j|Hp;D!FXP}>wn<q?d%OH%3Q-h0mj;~dzEdz%;e!Mp{|o+{3sthO$P+vQ+^oEBQ}co{|Q2lCal*#JcyIkX)O5(mcM{VB<tsl#9<I(7wIGjp}+Sk_tPEB!1+*(*s@NjiANcQTd=14{-Amun$EDd$osz}N~2)@4aGH@uU;+M5@Vv4|%s)w~yxL1j-8W40s4kEL33;AiUr1f!+7wv{|)@H@_6E&%CLZv=y63kS%`BGKCT3V41Abv5xS^)HN5^C`e2)2K#&r~q43k=!9q8%5@8LJ<L%yQ&wXBuwqB4C#w7OcbA?d;#VVTITm`q*(sN2rOE9IaT2l@A7m>#L!Cb!I*yAXHpG?2N1{iBSiC3;xdYjRjOhBNL*&RG;6{<&DJ~|#7lzC|M<y5<`&}(WoIbtf8w!X(N%@RuuzoS+_T*%cXVwWYc35<Xn@G|4pO#pn3EEzLoLt5uy7)({E@K|hM~_wemPm>4zzpKlPCcH%(2(*_DKv`H-nnf<_X_II6z}ox6~&dsAdgV0CRv}3PW(^yZ(RpfT3i>K`NT(r2caP*G3&B<rAi6e$+AjLpLLjf;qJ%H6;4*QMyhEJot^BRB@FcFOO=pbT#wVlp1djr}P07E&!s)8XKUi1HXRzA3Gj}-|E`Wlw?bpq~Ui3UFxiX0Y*0O9$!KU=D%WJw`}V)n{x7Mzn^Bhgq8%`Bqd4%5C?`&!<g&BpoknQuqvf@^ZZ`dnfrd#Z0eesj~jjLahp-!9Md0RZ~n_xbx(kxf+4)pW;N|+QZ>8;96SM_NB{Fdf@cb)3w?Bb!jyInE%+zMl06`4ad416{Jh^8KH2}eXWvNT4Yn9heykWH+lp~d`K_ri)i5-=rHf!D)bq#{Py+Av3GJL{HE%Jf%HS0`jkGj=@9%T=m1LsYmir@e8hp>>D5=UV_**UcrzzS$A=OR-jD?bl!ImbEXq2ePcfcp7276e3k4L=jF|@wdBTRG;ADzWpqq&RNY-acPc{rsmj6t^Fs;{G#uHLc&pW8~~fus(R47cnvj@k(l%Gif0B3`8pQ(cOKhO>c<$hVa-$u)&+lYXD+@ywUcod)EdvG*y|RA@>x)msR$mW!*3rBmbF@TcaVlo0quSNVzgN3o*GAN6Ii9&6|YsAvEHk#znrUn=3_Z4#s*r>=4>46mI<JB22{%WUQEBjG^w6pO)FUPaWN8YVHak~rZx+B7p@Z$p#j%n5CTTJC{8`Bz#zCN)W0B<&SA1fdh^$n^yL<n(UGPH1-gf6r`W+IIY!ty2qX_#K|qdGpo@JjRv&ujJ^qpL}o82uhU<q+<B*4pNf~tV)Lso%vN5!Z2hZu<%V*Zw4XKeEaSXSti5F*{K09q%p@hAO@B`!uX~k4J}~3gm4J7iaWHY*koMsYFqu%r{E99Ae=*LVPkgOQPYneH4!RKI5G^*wQ8&KCAK@obGE9O8QLhcVdY+P9`DE1BP@#<L!6!k;fc??`e_QH`&m#KFN@ruUHeB?-0fYBc=jnOpQ#(6Hap_DAzY_eeW>LIL<7VV-A&)6oacn##rSdfl?meB{tq1D&R`AQGHO)YTU|q}U5)uFz;_O8ltepZ9(Gx%Y+0T{9F;wv9vu$&K|~=u2mfzHNFqrlFU2e-rgcrvOfIKO4yb;MJ)bBR6ihrefgnKY!2}BGq|u&>ky=YVoBCU?#2j4W9^WLk4O;cpTN*a4U)lE82EWPHLMS*b{7W`TsBFw2xjr;h56=nxxl;4CgM^9><e=jkJf>3QTyvU%H%QSR(Ka^f?d0?%4MCUnfs9K+F%%GZCczGwi7UOQ%3>DUux_TS)<<J(DU^EeH%Dww>P|=HY_E0RY6ivP8f_8_`vtD9vD)JirO+E&`p-qtamI||5Nh6BHE#QtS#b@`8d=T4O|Rlu^oQ1S3Ni4X^wq!Rq;tlz%T~Bi1a_0~%9_^HYYl&1pU>mbJ!;a%;GHbZ5+TeCMQ_78*1XNt;fqa07dcB66Gw%f#pb3B9EgN@`LTPstR1?1D3r6MY7;(AE4_Dhf43k{9(AdHTZAA(e7M<jlFG<42VWMUEKfvzmDU}ZPXYI>EWcPgsq_jlJ(+u0Cbxz${lhkjut68V7J-lDhRrTkkH}v!MXRP-RK(i*R+Ij=O89#OpgW1B_0pYSbai~poV98N+sv=zUYEP^jqFX87+Z+Ej87K%nVF~O^}!yO>wH%j!sy$UdV|czrGt(ZTSQ2SL9KaKMlECnL}}rPtd*<#i=Axu()6-#C)Szh_f#>CAxC?qi3&r6%lGy`L|!-wiH?;v4x$7}a9@YwT5(LMPl9T6(a&`Z0)r3+vB1LdVYyo9Am-acb}U(3jp#vK<S=f0_OQ=3Rq+CMGhM|s6(tpt8+f?#&XZHEYn#i0?qiC_uzh{`9GZ-7nqpQrkbfeHSvfD`VZ+*5!~xK^wAtuB9u@n77+;7Tvz!ik?~W7}hl#f;%!9xV5j<(}^o>ZN02}C@hC&=0d2*dk<XK||dC#U2Bc2mEdPrLf7mKe0>@NT&7c~>0so3q$3J@}O_f9F31cX}^i~%qJFaRw8BSu8lDF%W=0tEn#V0hj6v#+|kwj~dpbJPO{VOi#e@zaW4i(Iid94d-DZ=GTSwt*0K7#Wc`@L)!s^IAlY-5d!CXSvd*_R1u4s~Z18Ivs;HE2LwDtJw~AAOlqz#X@ew4}BU!JiEaeyBN9F%*SI{IO-$EGuh!6$>-`z*!k8`NAKE9(zGZB3H6PlTEv2^;0+DBT)L#qihQcMLz-a1mDr8&XTropR+#5FA?RQzw8)h@-DQFzs3PssB&FrjKm=iMmSmY$G9n^!dUA+F4pST=2?!yI5F{W1A}|6%6cLdTkr89f0hPvVC7nza)z0b~&BRYZJ?I0v2JmqEfn!6ZE+$anVhd5#WZc?5ZA-DHeGHpBN;#84<~H4D${vW?x+bAtK@2-vEZp<ISJQ5E`RH|cb!G&WhIrL2!Ty5vRg1%xRIrM3Mepz~DprG2gi4Uitx`0(T}glH^?egThM$}zup>ax73M<vHdbosF4f`u$OCYD0m+Ug+0MKW$c0X5xcI#RFwhAsCQOo?1a!S{>5QwX*EjCSQJH$W<oYA@3q@yd>v>$X1`hjn;rDi50+1IQkPvi%CH_6nP`5iF^IWF6D@3-#3AJ;G0zj0yM4bqmqljLjCYw@M%`w$hw|an_OtHf+scc;Sx`Qs>+*PwE1@WTUK;*|%t|dhG@F|?Sh?vVSaenUI9>sy<`Qy9j6u2k)>k3w2l1dj`wN^)H0<3$L>_w5CJ&2NM>$n`z6<v||{ovHpu{U@#(^LIvJA|l8XoxA|0-PAl2d!Lq*OJ>#z&=3hFBoAT!PD`&+T%odyqHyz>QO6FEyf6#X-p-wTp~$|hv}>gFzCrgeqoPVk?>`-YgMy1g(oVp<>`00P!}kYAVg<V^8LPE-YaNu95{6;Di+T*7kyv_=qMMraW&EySLxuMf?~ndsNYJO#9$-g>d&LcmY{Unz(6*)+t_k*ui`;gG210P0XH)z49Or0>0!CDX*7)E(uUqGROGu4A8zV83y6?229+#q&@Tx(!c+^6?3zzIilzRKL9b>h+^IQO)=s)m!tj8*6$oyJMi%)R8t&2#$Cam!7q3c$-0XFrgFAM=iD)8qZR!hmhK!Lm_=8Ifztu>kzX0I0i|)XZs>N3EO^T|@!$*nPT!eapSm$^MOX1`sR2t}LP8)VIYb^1G|Ca5E$_UuAs~9ARIvGt+qzgQ@-XZz&km>hV5*Qg}MI9JvScuB{(hvrMzYZjZ?+Hw=bn=xB6!#J#DDs$)@QHMiex;13h4v!eK~l8m<&AaPJu7T|EfS~MLv+fZ_q%NwkZU}qg!Fo1Mn=bI{)hA?GoH|GRI|MGhE=0TlIP8NCJ9jgMT`L76K)`?<4NC~;VA5J5?7MQ1G-IdoGi_~l$iji|I68X@ciN!++(dVjs?S|5GPTpFo;E#BIK~Qb?^(&U@J%5{~=d4j0p_a`*o8eAy%YG+=B(3+xhCoXuNB2)7SksW#i`C@uV&W&f(CB?3{(c<kMgkNj*CclfmpTLEF$Q&=1<pCt3j>{gR<iTtd+eyNJErVy<dH!f5Z}emTcu`q>QSD$&r7Bl*<X#U$2HC5CTUeL!f4dg@@D>7U@u8zQu~%F%NSfyouKOMMgx<WodE?2DVsf`mMDJSMWYiL*?EoNs1PUjL+GAP>3X)$GIpahR@Ujh$J->9OV?&#c`+U`F5D46rro5G)$ouzAcfz}Y946^-r^Om;d_fKUbvaMSPLqncr1Mx&yqRWft!p8sCZDXkn}x!fb1Wn!$9q?i#VvPp}-MX7pb)Eg<MDWlpbgWEe_S#cl<b-Yb3**#wp_0CDhmF3%}7v|A`;{Y-KbHwlgW0{PNO6CXQV^Y*rd1Wd25q~z?SN-~^3RFN|Y|kjGc<wRStn`oTa}A!uIg~IWgkQtK43NZ^tS97dCo$0%_#3bzb!Unb<*@(;|A!q=O_DZH37|9of0sZ;ry*LGT)Amy30hZT#VlKEe*ks>a{#v@PiKJunx(L+`UUe13>X?HBc@SZ<*LkmcSSSqDyk%GV&)W7DQ<;ZNKvvd`@G^}>lFVBE4u0W6U)SKQN^?hlWFYt`pA`HMQ=dFn4u0=I4t<a>frH=%~9=i@5~vET$>#%x^;fPs`O4WH7$ZTqVl$+xKdxwt%K%z0kmR|e76qKGZkZx7$3(D(a_6fZ*cDHH8lHc{i0lV>nILd#zLPX(=!tk$~MKGZ}?CKs~rwM{L+(8U6uvSjSTgMHH;)*TfITEXh+AO3$Mu1u{#s3$TJ;|%<-@Ari4SDwygASQ)$zb6yB|@FnM~v<&OcUuud0hT|_Z+YWFcyF;kpw-;9Z;JKFW^GM+l>`I+`yK8xeEtn0UXWt2o_$X><TTO=7J8+ot487s0`lC9@;vLa7Mgj4qlPsaMw$|+|^l`tObhUq_|GQ??EZ<L5HlKC@owa%=V7a^+nIa+m6wjB{1C`e#%C<F{p;Nj6?A;N=&g#ZFT285A-fIN7x;BG}83=9Mq7I1)qg#rc;7&uVKwCEg85X4N?(dTIXV-;}>7>uF8qsMYt{E|>#HHvm|-&d8exaox`LV<c2`c%(RHFzZkZ90)DOnMi)Oj?9fqsbI~Sda!W`iYB@zN%O?g!Cpq%WB%OQmVAb(A~&m7Kn$aL{?5)0|E&EW5NIo3ZDvtp`c({v<8{e1JuArm5!GLj>Ag9ktkdS1ciVAAOH~n7$71!gajZ&VxYrA06v!&|5?#l`zKaBj-HU#fwP!)+wNtMD|}Tzs-cv{kn1>0P`CZ>CW_;Bgtv#f`-BU$pF_G_0)bfl+C*oM@+~C_Y8c@LrcFm#$BRt0K}X9*FVy(Hjh#AB9g-_#@qNhIX0t=LIpSG7Km9^>`|_N3dELIevV{b1U+tlVhA>;J(NuI<VWZ?davqI(!j0$YR83C(R3R)RpuME5Rf(*XoLF(?PfM%{W`r^dF%H@qc?AY^J5?-Q+fmcn!dw2Gh#NV*=yUT&UacHyibdFV$IDQMPI+2w9oDO!iPRm(1W}%Mn!FHXhw4dXrN+vAZuer7g;=@1Yo6)J{2Vid4wr7)nKViBhF*%u)~6}?nvVS_Y%sR|Z`v+0n0XUa^!&gn%oEr^@vpM5OD6v*oc?p3MtoXiX`{L9jbtX=(RRnC)q8pBhMj<g>)<6TW}icgPe;QPR?Mm55-+Au9?$bc4I`Q<F1`{{W<kkE?g6goXcH5KaX7&@l(c31ky{9GW>~6JPQdSe97Ti5f`NsGJ|25Unuv0?(iJ}OYGDNpd-?qXdj3b2xMC4u=Kx6)_*I%)ruIAhO34vW$|2wmmuEr((~swA-?)6Irkwr99RP7yK4L4!MwKqs0Yv(s4_~^C8+6m!2<6f0@XCL1pxj7Xw)3(Tkue%jbSBx&Y>#V5!%q_Thqgfc$(e+bMs|zdxLfKG`57)#q|g8ZHMm;rDuUeH861|0zXSSi3h$J#cA6q5??B59Vz*gzK1`J&-0!z8rzfbsFG&^Kbk{8=5{}kiPZ55%`60=TYP52IY><tr@@0bsKWgqkc{Vk+sn>+XO3wUFakf={Ax_{syTas0lOVpR?Dx-I(6?(6>=J;2K(>1E1Ej5MOxP&pP`?SmIf*Q<)@Dy#6LzW6XFk3d*WToQh>a%>MP-F7Wx!lyjovKZCaS(K*w~>oCnKn^TY>zDK+Q9y^Dl>Py#yGPB#C&-ou#b~{HC->9=$$-M}9g>!jer-!6z9o$ZiX;TB^gqedXxfJ`56-nvaKxEx$uGT}jr!==nPY9mb@&XYN}#Z95D`uZPhXn0<b$a^8^Ckb=~Zl8&hXQRHE|^tf%qmj~kmx2eWcd+p&Ca<JE%3*j)Wq`Yx%;IudgzfD$(N%P5hfM#%JHnU7Il#$Fj8Ag0Xx*5=wS3&)lIJ0Uq;9)|+4Wo7cU`Vi~S1_BsQiN88O>$NHS6M?KkdDJBWYsnZ3;Ps>g=6C6KUo@H30O0aNccFp-lZ=C5MZdsX^<J2*Oh?AZ5ad8M3ao?3<P&4rz?FVz9k-FP!b4oBzQSmNf;hd8V=5h6>Kz@)v906a3vHW`8YeCrTkztzP;D@J^H*W<L4U^Z9h(uf>}nggzUy!Sh03weT?<dC^6?A8Au&0(fswoZI%X_a>)$4?NG?Np#&J{zES(>P47@#G<i6bXVZ@*DnwkC8dHqrer0EWrNj-1+dJ*m!hRmFK*+|YZU_>MW4qQ9etwaKsBtUgp6t7$goO(bc?u}0Fbj&jBx2Zwq*sw|4Rr8}ezP)q2N<zIA`VJPlp*qes3a^QoZ}@pY=3;nEOqL{n3gg?n?=41e~c3WKp}=8OPC@ki~vL<^1}QN<{MAylb<{@BZEp9aRdq@Y7>P0^oAX~MIQ{W`U00cU-%!XENUfz+?Bru_cBO7;@QR7I3W6bpLUG|({r}*pqr$WN7G~gs>WT-JY%=sBriyQK@j!6xX~aeFb*MFR21h$dCKRg3*Yo7kD^S%Lh21v#|!DxQKnj)QlhvLMG3Sv2*=GJTyDgecdTF3DQ|FFWPh3xa>d<<XG8=1&hFQn9G5~)ZrUHc3c(0u)A@*V4znnsY-ym;V+Y6(`kGd>W9N!(<ze79imZx_GUAcx7YNe6La_PB%`WPCqST;WA{(;VZib=f1QASQ?96mI%}YagclR;<Qhextc{_Y)Vj4N$aV9IozH<&@TzMG)TtIG7$;?Ai5)iJbr*AY7+yCEpS^>gBWiO97f2@{*H`?)NeR&Hp6ssm-6(op6{FRe)S6kv$__w7PQ=CCJTrHA=<$yH9TiqK9kY0KUjq^ueX8Z3Emo-q>XF3dQJl9X0jwd74bn4rtKx&yFe+4--9wseExVgnA(~Aic>J^;a{O`j;mZ<-3ic4~~8i)=WvV?LF+Ao;<v7u^_pexETMP7(_0b8|1_4txNa`s{1{LEKrVC4rm3l_8+TkxqTxuYT%-hCSi^Ac-NPRBUBTM6kNnp(r!PME++tkB!L%+$)$Tt$_|sc#O$I(L5tlNdnK5S|N^sV-dYLv4J{LAwy&C^{(kG#**Fd4i)aA;3#2KQ$n;y?zo6qs2WXXio5xU5lLSW?yuMQ*}7#<FUk~;aU>Xz=C{UB=Rw~NUpJ|W1ktsEpy+UZP1&OuMI{?Q(HIK1bV3My4diTEq#<3MSVz1NYK6dY|BQAkFPL&IgYY$Fm9BX(xy7?<-KX=RdFJ+)ZYnOY!Ax6olPKW0@izHqmgVsTC_M$ZRVQF3JnA?Bi=ugHmArgUHGN>h0ISf`j^ZHh~fF4kvA}G4<!$pk<5wWUs=0+e$wky?O0r{j7Lb=RXf#$=9}wrOa4$S6vSe)haUOq8ccs6YWu$4r&&l?-y}3A^{T%LV5f#4=Rn79G+7U}nPKv_!wAN24*hb7IeI(?-nI+SAfI;<BdN0!Z6{Pb5<KNHQ9Hb`&*aJm4r?x_e#ow*vaTRpZH|u?+@hJ$?CrfcO%00vwi2kog#Q?F!cr9k*{b6H>8AvOo4`xthoQf+bXO<<Pwx^&j&g2BT`1wgaS^+eN%qD|&GSqDxm2SA-u5TddEN|bG9j-}A!N{%2{-G{70K!|eWDAB|L6e;QDfcBXomVpS5xzZ&~e_rR<cSoq^peJresGzzeprbqs8k-Qmj>?{i@b+^1Dr?BZZ4I#!$2tO>&cwGQIN|nqbz}^e;wqx+ch9Hjl43F9>$BAJ7Q2XVzx2Z|~!-DunFZ&YZ?h_CaCE0@(g4+Fb&ZUE2H?Jkog4AUbKrgZgCI%zZ>jX>!IqPF_ct1dx2tip}@KoX>YNledrwQPWY=iNXo!xJTrWHD;bARuyTbA##H)&sYA2RJ2<q<)AYxbbO7;Id*aPtDB+PAiK~xE7YY7Ul<_wze_9F0Se&qhx9rL;$MX40jN>4An-CJ77s|2t`#&O;JrJ(v=G`OWe4j56ad8VbOqAB5dU|a$9LBs511W=7>v%I;3&c3Z{=JrnjPk1cT})G(8U_M{;!oyscTS->VK23SbKqFw<YY{O@LJg4sZdn{dYXS3U$2W{Tzzb)~LEVdJu0Q=H<EZil_e%A#UP^fM3cK83mHILY>Ms=XItnuCQ)dYA4E3lz_F3+_>H2{a3f8J~S@vyG?i&LM=6J&ucil>NR8w%%G7eYjt!e!W{bpoz5g<^4RU)*X(Q~JQ^cQ3ftv0cY=fk0bRIdeVfcw_izR3!g<iyG$)YSB?YFAr^{<6z!68jd6HZP5`gb%=lo$X-$gm)Bb0{7p*QjUYH-&Ru%RbftOq~s4-T>{PF3=kd~S}K#6tH_)D{(UhNSr}ZVlTO(7i!eX4$lI>!iJZwip(Cg!>$U9oBnxAGS!}2=$tGpxmT+CeFY`>RPf6Sm_U8ce)c4Riof+dZ~C9u;aV}a9v&`vl;iCooSX^b5@dXA~YG%`eT>jhk|E1dBvnSD#_VaPC4vk9Wi%#-duHq>rws2Da0Y>ryX{EqsH(oYr3z!1^-w1E;V_8)uWF6?EgXW8IWYC1awUK!N-6P1by-@rgcckncOjhb#kFRVeQ4oP7FtdqzrX68uXo5lCV<c3ue-4BZnmz8e3sXo`iNYM>{Cmz~~ZiZz4vZu*hj?D7ViUd6ufEUJ4s_-`kP2v^n$<zk;X@<>O*$b}n;8$WCf23Ts7+x0<9=+jk$6ScW@nwO5wBHSJfLmldXT2u7r;x+TOBV(G>Xv5-=3RKflxnygR7jF1IqKvU_!8OVl=J`M)xG~W(Yf;|qURcT#?mg!->+hl~AYLC%w&{O{l)JFK|jW$*;#)9lfECQmE4#rg{UMSH7{=eIKbiX8Hp&*h`G%AxsK6pJHIuS2sAR(?w1LR9S2t!X036deC<4mQaPa-&Kh3c+8A%9fHW|fmdEX58DsYTv7sL+EU!ISauE2y{U@L1JSDS6AS>%cQ}@d*WQ<Oc2b&fiur0>;=S#7}MkMTG`z_1y1`htz7fF9PfX9ML_PCLz<jzvwmVt@C%L)<|!24Z3i;<a*%a7tfu=*H}^T1Ldy`mH6QDlm>ER0rmhmwHWiYb!Ezx{qP1|Gn1Khd%oz1v$!K-;R)Gt#;hZQE?6okpZcr0e34&${pk0BK-q|m1WS%Oj3|T?`*PMvZX}G`yD)%tXrUm7ZINp;4x4r|%zH<7A9v-DK71yuwlL+4_EH6EIP@n?j-R(8%qZnvh~RDQkkF${Ld}&{2m`+;k-|5t!{i$O^dt1>xSqT*>Sd9S3zO7Ul~-{)l-0`o*1cjFkSDibKjT3%JCY8_8+Xp>`cn1F6EvI{D}m7-KWU*7%NdOlp~T$&N*+93bJS>ZG<(DHGVt0lkn05ru&RX!2RJk*YABqFLqv3WM-m12M`fhw^|=dDftpPscdiLY8S`Yj9dm|RqJN6>qfjwZ`NhYoMwGBlj-O_s^|6q6{T2LhXg=(S46YTib$+ZVik`qT7OZw65wG)6mvS)mEyb+h{?@J9wWw!I;{wJ#s8$$d@vY;wfVW7RHHqm&yTAqB$EnA}^jksT2+>R6{VEF_6gaC&hQ=5Te~oacU$^{6?{6}<k9&s|)iJwQM9(_%VC-tldz^l4vyW^MTcHWGhjR5!a!HH-0}8T4BY~Zoki6O0Cv@%@61*31!5T3!jmnU&A2>Ot4zY-QoXrQOT#&B8wML*jYeAj5wGt#`&$)QEt)?JPFL8rV3)y)nb>g0Gp%71^a_|-&Tq_IV8JJMgBF_q^isPQCb6je?S)c}$&6o;-<wRPM;?66m(sf`mDc(#C>Vmg`Wo$W(MafWLn+*}fE2gtT{$wtS&L`M-u_)HAjT>}CwCW`(K8abgO!Z(<qP{UQNv(F7*R-*riCD7kP*8pw=c!mt(lEYAiTWh0AD_Fzc39=*pT1-H<nm7U(qSYEx-Yosz(ca=85a@?N;)Z+h8s?lxqBktlzpE7_<C0V)9l*`kk!fc^va+yTxrDg!^9?_q$OS@eJxb4Ob1#WXK80fn_KEYMc*aJm(P=lKpy@?><YIl+5ES!Y1RKAE&*oJtI142Yt3l|%+VPN1V1iRf?4Yrj3OrkL^L78$*MLO40M_`!n=k-^bl0_H$Pp7);7Iz=A%iQ{X3ANEBh7jNKeoOj~5)}yNSZ*caA(SgSq8_UW(oTd=CZf=>xu&K1(3<Wd<!BeYb?4xa4~FXKyq=GOh_0ZkCAxw6qomqrz|o@aqo<YS<)+&`<#7QAaq0_AnrqeOa%D{vOnnLxa)`F}MDN>Rs$P@;>i8vq44_0^J)}f;{YkT+Z;6S7oOshkDO+4}?DVfHPh}qbq=>KhaTiWcTr8BTYcr|LwX7ap{#S*#ejy^j&)V6&LhzrNOu;laF~<lDJA;CYZpx?eJN5kMTjsUzeZ#26)!fPF=~pnnv7epV6CvqiF+TTnn_PQ7CNz0DTAxOKYrN8XM_NLbK-@YKmm<JAhjb;+pqWtQ^U@?swmyEovGVl|x>**shFo01qbU+GKtT``yt-ca-@zA^3|BisHjt>0`VUr5~`^xLX*@3rn_038z{MkNiQG#-8T+JHd7e#*GrC{I_X6kFLrV*Ki=*<HfSk5*fBwQQ>+9PjgWlFW!^C0mr?`W>>>s!_)rl!0_6*R+s0+(vCc2uoezTZJ<ZSW3`?+Dp_=RqL~v9-)c0#z3qg&v$rch>Uzuyk+8n7AM325=Wg8vkRFn=d#BM0Igdq_>slY0sQ5#o(9Bx91pH+h==D{yq*{kI`PBHd7Az4?6()*Vp=jsH8M)%k%mUSF7o9|BIf-bH|6hPhMxnOCsd!sJmkpG@mYv9C@j3|`*<92^fTY?nr(7&&=rd&eJyr@w+K}^n_DJ)EfL^dk2m{IFfh24cwkZCH$^&O%qaZbq>+``-Z&Ty=TP|YAOT(-f!blYwt6=RPSi|_I)E@fjAem&M?!WG7b`b;+%i6+_B3P~E&)EV%`SRHi!Tt~{wy&vkACr!#QXwe&92Lcjo~XyhFaEM*4!s_JZ(cb9HI~9!A+0RDJB)}7O2l=IVxZI&*j+PNi4jgC`iOAdRadl@BPLME-bmjbL#1+?P69wGjr?r<7aZB;%@x$+n0RCqU^>!%9~wQgH&JyN!YFW^US`0$=NMPAb+z$!63}Pk;$0#xRMSD%7pv%L-CBaDHy+pYT%j5yp(eNI428^zXr2fTf->IAdV#~1^i$?>&L|bRJ<e|xWon$UFD0lRjHR{7kR^yk7Q9Okx4vWFYZxY6RfG<PRM=aJ#Y2bwkH4B;b+ij|^yqWK4?`d>9BOghjEk%MJzfL=",563211),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("taxijobs",function()
local pr=H.profile[me]assert(pr and G.life,"profile/life missing")
local L,LF=G.life,module("Life")
local lifeNet,drivers=remote("LifeNet"),remote("Drivers")
local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
local career=H.career assert(career and career.book,"career missing")career.leave(me)
local stats=career.book(me).stats local initial=tonumber(stats.taxi)or 0
local econ=_G.NYDEconomy local orig=econ.add local writes={}
econ.add=function(p,a,r)if p==me or p and p.UserId==me.UserId then writes[#writes+1]={amount=a,reason=r}end return orig(p,a,r)end
local function jobWrites(n,amount)
local got={}for _,r in ipairs(writes)do if r.reason=="taxi"or r.reason=="parcel"then got[#got+1]=r assert(r.reason=="taxi","unexpected parcel payout in taxi guard")end end
assert(#got==n and(not amount or got[1].amount==amount),"wrong taxi payment count/amount: "..#got.." expected "..n)
end
pr.readOnly=false player:SetAttribute("WalletTemporary",false)
player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)
player:SetAttribute("Studio",false)player:SetAttribute("InStore",false)player:SetAttribute("ShopVisit",0)
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("CarHealth",100)G.limbo=false
local function ownedDispatch()
player:SetAttribute("InApartment",false)player:SetAttribute("InParking","studio")player:SetAttribute("Studio",false)
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)
G.estateNet:FireServer("drive","kanzo")
local t=os.clock()while player:GetAttribute("NYDOwnDriving")~="kanzo"and os.clock()-t<5 do wait_(.2)end
assert(player:GetAttribute("NYDOwnDriving")=="kanzo"and not player:GetAttribute("OnFoot"),"real estate dispatch did not certify owned car")
G.limbo=false wait_(.5)
local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
assert(h and type(h.HipHeight)=="number"and h.HipHeight>=0,"invalid avatar height after returning to car")
end
ownedDispatch()
flow.enabled=false flow.protect=flow.time+200 trial.active=false trial.bench=false
local stops={}local by={}for _,s in ipairs(LF.spots(R))do if s.kind=="taxi"then stops[#stops+1]=s by[s.id]=s local e,d,u=R.near(s.p.X,s.p.Z)assert(e and e.k==4 and d<e.curb and u>90 and e.len-u>90,"unsafe taxi stop "..s.id)end end
assert(#stops>=6,"not enough safe stops")
local pick=stops[1]
local function send(op,...)lifeNet:FireServer(op,...)task.wait(.2)end
local function pose(p,n)
for _=1,n or 1 do drivers:FireServer(p.X,p.Y,p.Z,0,0,index,paint,0)task.wait(.125)end
end
local function put(p)place({x=p.X,y=p.Y,z=p.Z,yaw=0})v.speed=0 flow.protect=flow.time+200 pose(p,8)end
local function offer(s)
put(s.p)send("taxiOffer",s.id)
assert(L.job and L.job.kind=="taxi"and L.job.bonus==0 and L.job.phase=="offer"and L.job.pick==s.id and by[L.job.drop],"valid taxi offer missing")
assert(L.job.fare>=700 and L.job.fare<=2050,"unreasonable fare")
pose(s.p,8)return L.job
end
local function accept(j,s)send("taxiAccept",j.id)assert(L.job and L.job.phase=="ride","accepted ride missing")pose(s.p,4)end
local before=pr.cash
put(pick.p)
pr.readOnly=true player:SetAttribute("WalletTemporary",true)send("taxiOffer",pick.id)assert(not L.job and pr.cash==before,"read-only offer accepted")
pr.readOnly=false player:SetAttribute("WalletTemporary",false)
player:SetAttribute("NYDOwnDriving",nil)send("taxiOffer",pick.id)assert(not L.job and pr.cash==before,"uncertified car accepted")
ownedDispatch()put(pick.p)
send("taxiOffer","unknown")assert(not L.job,"unknown pickup accepted")
put(Vector3.new(pick.p.X+130,0,pick.p.Z+130))send("taxiOffer",pick.id)assert(not L.job,"remote pickup accepted")
local j=offer(pick)send("taxiAccept",j.id+999)assert(L.job.phase=="offer","stale ID accepted")
send("taxiOffer",stops[2].id)assert(L.job.id==j.id,"second active order")
local shot,pics=shooter()
local uiLife=pg:FindFirstChild("NYDLife")assert(uiLife,"Life gui missing")
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
VIEW=q[2]frames(5)task.wait(.15)G.life.tick(.1)
local a=uiLife:FindFirstChild("PlaceAction",true)local b=uiLife:FindFirstChild("PlaceSecondary",true)local c=uiLife:FindFirstChild("NavigationChip",true)
assert(a and b and c and a.Visible and b.Visible and c.Visible,"offer UI absent "..q[1])
local base=a.Parent local sc=base:FindFirstChildOfClass("UIScale").Scale
local cancel=c:FindFirstChild("NavigationCancel")assert(cancel and cancel.Visible,"cancel target missing")
local function rect(f)
local chain={}local o=f while o and o:IsA("GuiObject")do table.insert(chain,1,o)o=o.Parent end
local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
for _,n in ipairs(chain)do
local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss
if ns then fw*=ns.Scale fh*=ns.Scale end
x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
if ns then ss*=ns.Scale end w,h=fw,fh
end return{x,y,x+w,y+h}
end
local function overlap(a_,b_)return math.min(a_[3],b_[3])-math.max(a_[1],b_[1])>1 and math.min(a_[4],b_[4])-math.max(a_[2],b_[2])>1 end
for _,f in ipairs({a,b,c,cancel})do
local z=rect(f)assert(z[1]>=0 and z[2]>=0 and z[3]<=VIEW.X+1 and z[4]<=VIEW.Y+1,"taxi UI beyond screen "..q[1])
end
assert(not overlap(rect(a),rect(b)),"offer buttons overlap")
assert(a.Size.Y.Offset*sc>=40-.01 and b.Size.Y.Offset*sc>=36-.01 and cancel.Size.Y.Offset*sc>=36-.01 and cancel.Size.X.Offset*sc>=36-.01,"small physical taxi targets "..q[1])
local hud=pg:FindFirstChild("NewYorkDrive")assert(hud,"missing driving HUD")
local controls={left=true,right=true,brake=true,gas=true,lock=true,view=true,reset=true,garage=true,music=true,lamps=true,map=true,hop=true}
local tested=0
for _,f in ipairs(hud:GetDescendants())do
if f:IsA("TextButton")and controls[f.Name]then
local shown=true local n=f while n and n:IsA("GuiObject")do if not n.Visible then shown=false break end n=n.Parent end
if shown then
tested+=1 local z=rect(f)
assert(not overlap(rect(a),z)and not overlap(rect(b),z)and not overlap(rect(c),z),"taxi overlaps driving control "..q[1]..":"..f.Name)
end
end
end
assert(tested>=10,"expected visible driving buttons")
report("taxijobs UI",q[1],a.Text,b.Text,math.floor(a.Size.Y.Offset*sc),math.floor(b.Size.Y.Offset*sc),math.floor(cancel.Size.Y.Offset*sc),"controls",tested)
shot("taxi_"..q[1].."_offer")
end
send("taxiCancel",j.id)jobWrites(0)assert(not L.job and pr.cash==before and not L.jobTicket,"cancel altered money or retained passenger")
send("taxiOffer",pick.id)assert(not L.job,"cancel cooldown ignored")task.wait(4.2)
j=offer(pick)accept(j,pick)
local drop=by[j.drop]send("taxiFinish",j.id)jobWrites(0)assert(L.job and pr.cash==before,"remote finish paid")
pose(drop.p,3)task.wait(.3)
local at=player:GetAttribute("CarPos")local distance=typeof(at)=="Vector3"and(at-drop.p).Magnitude or -1
report("taxijobs teleport",j.id,"accepted distance to target",distance,"ticket",L.job and L.job.phase or "cancelled","wallet gain",pr.cash-before,"mutations",#writes)
assert(distance>=0 and distance<1,"teleport was not observed on accepted relay")
assert(not L.job,"teleport survived as active taxi ticket")jobWrites(0)
assert(pr.cash==before,"teleport altered wallet without a taxi payment: "..(pr.cash-before))
task.wait(4.2)
j=offer(pick)accept(j,pick)
task.wait(2.7)pose(Vector3.new(pick.p.X,pick.p.Y,pick.p.Z+180),1)task.wait(.3)
assert(not L.job,"stale-gap teleport left active ticket")jobWrites(0)assert(pr.cash==before,"stale-gap wallet changed")
task.wait(4.2)
j=offer(pick)accept(j,pick)
for i=1,48 do pose(Vector3.new(pick.p.X-i*12,0,pick.p.Z),1)end
assert(not L.job,"continuous off-road spoof retained ticket")jobWrites(0)assert(pr.cash==before,"off-road wallet changed")
task.wait(4.2)
pr.life=pr.life or{}local originalLife=pr.life local wardrobe=pr.life.boutique
pr.life.race=pr.life.race or{}pr.life.race.race1=2 pr.life.legacyMarker="KEEP"
j=offer(pick)accept(j,pick)drop=by[j.drop]
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do VIEW=q[2]frames(4)task.wait(.14)G.life.tick(.1)shot("taxi_"..q[1].."_ride")end
local function leg(a,b)
local n=math.max(1,math.ceil((a-b).Magnitude/12))
for k=1,n do pose(a:Lerp(b,k/n),1)end
end
local start=pick.p local goal=drop.p
if math.abs(start.X-goal.X)>35 then
local cross=1850 local best=math.huge
for _,z in ipairs({1100,1850,2600,4250})do local d=math.abs(z-start.Z)+math.abs(z-goal.Z)if d<best then best=d cross=z end end
local a=Vector3.new(start.X,0,cross)local b=Vector3.new(goal.X,0,cross)
leg(start,a)leg(a,b)leg(b,goal)
else leg(start,goal)end
pose(goal,10)v.x,v.y,v.z=goal.X,goal.Y,goal.Z v.speed=0
local balance=pr.cash local fare=j.fare
send("taxiFinish",j.id)
jobWrites(1,fare)
assert(not L.job and pr.cash>=balance+fare and stats.taxi==initial+1,"normal fare/reputation did not settle")
local paid=pr.cash send("taxiFinish",j.id)send("parcelFinish",j.id)jobWrites(1,fare)assert(pr.cash==paid,"duplicate/cross-kind fare")
send("taxiOffer",drop.id)assert(not L.job,"success cooldown ignored")
assert(pr.life==originalLife and pr.life.boutique==wardrobe and pr.life.race.race1==2 and pr.life.legacyMarker=="KEEP","old save changed")
H.dirty[me]=true H.saveWallet(me)
local data=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
assert(data and data.life and data.life.race.race1==2 and data.life.legacyMarker=="KEEP"and data.cash==paid and data.life.career.stats.taxi==initial+1,"wallet, taxi stats or old save not saved")
if wardrobe then
local function same(a,b)if type(a)~=type(b)then return false end if type(a)~="table"then return a==b end
for k,v in pairs(a)do if not same(v,b[k])then return false end end for k in pairs(b)do if a[k]==nil then return false end end return true end
assert(same(data.life.boutique,wardrobe),"boutique ownership changed while saving taxi fare")
end
for _,r in ipairs(writes)do assert(r.reason=="taxi"or r.reason=="level"or r.reason=="driving","unexpected wallet mutation "..tostring(r.reason)..":"..tostring(r.amount))end
econ.add=orig pr.daily=oldDaily career.join(me)
report("taxijobs PASS",#stops,"normal fare",fare,"gain",paid-balance,"cancel spoof offroad stale-gap uncertified duplicate read-only old save")
_G.DUMP=table.concat(pics,"\n")
end)
guard("parceljobs",function()
local pr=H.profile[me]assert(pr and G.life,"profile/life missing")
local L,LF=G.life,module("Life")
local lifeNet,drivers=remote("LifeNet"),remote("Drivers")
local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
local career=H.career assert(career and career.book,"career missing")career.leave(me)
local stats=career.book(me).stats local initialParcels=tonumber(stats.parcel)or 0
local econ=_G.NYDEconomy local originalAdd=econ.add local writes={}
econ.add=function(p,amount,reason)
if p==me or p and p.UserId==me.UserId then writes[#writes+1]={amount=amount,reason=reason}end
return originalAdd(p,amount,reason)
end
local function jobWrites(n,first,second)
local got={}for _,r in ipairs(writes)do if r.reason=="parcel"or r.reason=="taxi"then got[#got+1]=r assert(r.reason=="parcel","unexpected taxi payment")end end
assert(#got==n and(not first or got[1].amount==first)and(not second or got[2].amount==second),"unexpected job settlement count/amount")
end
pr.readOnly=false player:SetAttribute("WalletTemporary",false)
player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",false)player:SetAttribute("InParking","studio")
player:SetAttribute("Studio",false)player:SetAttribute("InStore",false)player:SetAttribute("ShopVisit",0)
player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("CarHealth",100)G.limbo=false
G.estateNet:FireServer("drive","kanzo")
local t=os.clock()while player:GetAttribute("NYDOwnDriving")~="kanzo"and os.clock()-t<5 do wait_(.2)end
assert(player:GetAttribute("NYDOwnDriving")=="kanzo"and not player:GetAttribute("OnFoot"),"real estate dispatch did not certify owned car")
G.limbo=false wait_(.5)flow.enabled=false flow.protect=flow.time+200 trial.active=false trial.bench=false
local stops,by,taxis={},{},{}
local all=LF.spots(R)
for _,s in ipairs(all)do
if s.kind=="taxi"then taxis[#taxis+1]=s end
if s.kind=="parcel"then
stops[#stops+1]=s by[s.id]=s local e,d,u=R.near(s.p.X,s.p.Z)
assert(e and e.k==4 and d<e.curb and u>90 and e.len-u>90,"unsafe delivery stop "..s.id)
local count=0 for _,q in ipairs(all)do if q~=s then local d=(q.p-s.p).Magnitude assert(d>=89.9,"delivery marker overlaps "..q.id)if q.kind==s.kind and d>=630 and d<=2850 then count+=1 end end end
assert(count>=2,"not enough destinations")
end
end
assert(#stops>=6 and#taxis>=6,"not enough stores/taxis")
local pick=stops[1]local taxi=taxis[1]
local function send(op,...)lifeNet:FireServer(op,...)task.wait(.2)end
local function pose(p,n)
for _=1,n or 1 do drivers:FireServer(p.X,p.Y,p.Z,0,0,index,paint,0)task.wait(.125)end
end
local function put(p)place({x=p.X,y=p.Y,z=p.Z,yaw=0})v.speed=0 flow.protect=flow.time+200 pose(p,8)end
local function uiAction()
task.wait(.14)G.life.tick(.1)assert(L.action,"expected parcel interaction unavailable")L.action()task.wait(.2)
end
local function offer(s,viaUI)
put(s.p)if viaUI then uiAction()else send("parcelOffer",s.id)end
assert(L.job and L.job.kind=="parcel"and L.job.phase=="offer"and L.job.pick==s.id and by[L.job.drop],"valid parcel offer missing")
assert(L.job.fare>=600 and L.job.fare<=1725 and L.job.bonus>=75 and L.job.bonus<=175,"unreasonable parcel price")
assert(not L.jobTicket,"invented passenger for parcel")
pose(s.p,8)return L.job
end
local function accept(j,s,viaUI)
if viaUI then uiAction()else send("parcelAccept",j.id)end
assert(L.job and L.job.kind=="parcel"and L.job.phase=="ride"and L.nav==by[j.drop]and not L.jobTicket,"cargo route missing or extra passenger")pose(s.p,4)
end
local before=pr.cash put(pick.p)
pr.readOnly=true player:SetAttribute("WalletTemporary",true)send("parcelOffer",pick.id)assert(not L.job and pr.cash==before,"read-only cargo offer accepted")
pr.readOnly=false player:SetAttribute("WalletTemporary",false)
send("taxiOffer",pick.id)send("parcelOffer",taxi.id)assert(not L.job and pr.cash==before,"cross-kind pickup ID accepted")
send("parcelOffer",stops[2].id)assert(not L.job,"remote parcel pickup accepted")
local savedNav=taxis[2]L.go(savedNav,true)
local j=offer(pick,true)
send("taxiAccept",j.id)send("parcelAccept",j.id+999)assert(L.job.phase=="offer","cross-kind/stale accept advanced parcel")
send("taxiOffer",taxi.id)assert(L.job.id==j.id and L.job.kind=="parcel","parallel taxi offer")
send("taxiCancel",j.id)assert(L.job.id==j.id,"cross-kind cancel removed parcel")
local shot,pics=shooter()
local uiLife=pg:FindFirstChild("NYDLife")assert(uiLife,"Life gui missing")
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do
VIEW=q[2]frames(5)task.wait(.15)G.life.tick(.1)
local a=uiLife:FindFirstChild("PlaceAction",true)local b=uiLife:FindFirstChild("PlaceSecondary",true)local c=uiLife:FindFirstChild("NavigationChip",true)
assert(a and b and c and a.Visible and b.Visible and c.Visible,"offer UI absent "..q[1])
assert(a.Text:find("📦",1,true)and a.Text:find("+ до",1,true)and c:FindFirstChild("NavigationText").Text:find("📦",1,true),"parcel offer/bonus/destination label missing")
local base=a.Parent local sc=base:FindFirstChildOfClass("UIScale").Scale
local cancel=c:FindFirstChild("NavigationCancel")assert(cancel and cancel.Visible,"cancel target missing")
local function rect(f)
local chain={}local o=f while o and o:IsA("GuiObject")do table.insert(chain,1,o)o=o.Parent end
local x,y,w,h,ss=0,0,VIEW.X,VIEW.Y,1
for _,n in ipairs(chain)do
local p,z=n.Position,n.Size local ns=n:FindFirstChildOfClass("UIScale")
local fw,fh=w*z.X.Scale+z.X.Offset*ss,h*z.Y.Scale+z.Y.Offset*ss
if ns then fw*=ns.Scale fh*=ns.Scale end
x+=w*p.X.Scale+p.X.Offset*ss-fw*n.AnchorPoint.X y+=h*p.Y.Scale+p.Y.Offset*ss-fh*n.AnchorPoint.Y
if ns then ss*=ns.Scale end w,h=fw,fh
end return{x,y,x+w,y+h}
end
local function overlap(a_,b_)return math.min(a_[3],b_[3])-math.max(a_[1],b_[1])>1 and math.min(a_[4],b_[4])-math.max(a_[2],b_[2])>1 end
for _,f in ipairs({a,b,c,cancel})do
local z=rect(f)assert(z[1]>=0 and z[2]>=0 and z[3]<=VIEW.X+1 and z[4]<=VIEW.Y+1,"parcel UI beyond screen "..q[1])
end
assert(not overlap(rect(a),rect(b)),"offer buttons overlap")
assert(a.Size.Y.Offset*sc>=40-.01 and b.Size.Y.Offset*sc>=36-.01 and cancel.Size.Y.Offset*sc>=36-.01 and cancel.Size.X.Offset*sc>=36-.01,"small physical parcel targets "..q[1])
local hud=pg:FindFirstChild("NewYorkDrive")assert(hud,"missing driving HUD")
local controls={left=true,right=true,brake=true,gas=true,lock=true,view=true,reset=true,garage=true,music=true,lamps=true,map=true,hop=true}
local tested=0
for _,f in ipairs(hud:GetDescendants())do
if f:IsA("TextButton")and controls[f.Name]then
local shown=true local n=f while n and n:IsA("GuiObject")do if not n.Visible then shown=false break end n=n.Parent end
if shown then
tested+=1 local z=rect(f)
assert(not overlap(rect(a),z)and not overlap(rect(b),z)and not overlap(rect(c),z),"parcel overlaps driving control "..q[1]..":"..f.Name)
end
end
end
assert(tested>=10,"expected visible driving buttons")
report("parceljobs UI",q[1],a.Text,b.Text,math.floor(a.Size.Y.Offset*sc),math.floor(b.Size.Y.Offset*sc),math.floor(cancel.Size.Y.Offset*sc),"controls",tested)
shot("parcel_"..q[1].."_offer")
end
send("parcelCancel",j.id)jobWrites(0)assert(not L.job and pr.cash==before and not L.jobTicket and L.nav==savedNav,"cancel charged or altered route")
put(taxi.p)send("taxiOffer",taxi.id)assert(not L.job,"shared cancel cooldown ignored")task.wait(4.2)
put(taxi.p)send("taxiOffer",taxi.id)assert(L.job and L.job.kind=="taxi","taxi no longer available")
local taxiJob=L.job send("parcelOffer",pick.id)send("parcelAccept",taxiJob.id)send("parcelCancel",taxiJob.id)send("parcelFinish",taxiJob.id)
assert(L.job.id==taxiJob.id and L.job.kind=="taxi"and L.job.phase=="offer"and pr.cash==before,"cross-kind operation advanced taxi")
send("taxiCancel",taxiJob.id)task.wait(4.2)
j=offer(pick)accept(j,pick)
local drop=by[j.drop]send("parcelFinish",j.id)send("taxiFinish",j.id)assert(L.job and pr.cash==before,"remote finish paid")
pose(drop.p,2)task.wait(.25)jobWrites(0)assert(not L.job and pr.cash==before,"parcel teleport paid")task.wait(4.2)
pr.life=pr.life or{}local originalLife=pr.life local wardrobe=pr.life.boutique
pr.life.race=pr.life.race or{}pr.life.race.race1=2 pr.life.legacyParcelMarker="KEEP"
local function leg(a,b)
local n=math.max(1,math.ceil((a-b).Magnitude/10))
for k=1,n do pose(a:Lerp(b,k/n),1)end
end
local function drive(start,goal)
if math.abs(start.X-goal.X)>35 then
local cross=1850 local best=math.huge
for _,z in ipairs({1100,1850,2600,4250})do local d=math.abs(z-start.Z)+math.abs(z-goal.Z)if d<best then best=d cross=z end end
local a=Vector3.new(start.X,0,cross)local b=Vector3.new(goal.X,0,cross)
leg(start,a)leg(a,b)leg(b,goal)
else leg(start,goal)end
pose(goal,10)v.x,v.y,v.z=goal.X,goal.Y,goal.Z v.speed=0
end
j=offer(pick,true)accept(j,pick,true)drop=by[j.drop]
pose(pick.p,20)assert(L.job and L.job.id==j.id and L.nav==drop,"stationary pause lost delivery")
for _,q in ipairs({{"phone",Vector2.new(844,390)},{"tablet",Vector2.new(1180,820)},{"portrait",Vector2.new(390,844)}})do VIEW=q[2]frames(4)task.wait(.14)G.life.tick(.1)shot("parcel_"..q[1].."_ride")end
drive(pick.p,drop.p)
local fare,bonus=j.fare,j.bonus local balance=pr.cash uiAction()
jobWrites(1,fare+bonus)
assert(not L.job and pr.cash>=balance+fare+bonus and stats.parcel==initialParcels+1,"careful delivery failed quoted fare + bonus or reputation: "..tostring(pr.cash-balance).." expected minimum "..(fare+bonus))
assert(L.nav==savedNav,"previous navigation not restored")
local paid=pr.cash send("parcelFinish",j.id)send("taxiFinish",j.id)jobWrites(1,fare+bonus)assert(pr.cash==paid,"duplicate/cross-kind paid cargo")
put(taxi.p)send("taxiOffer",taxi.id)assert(not L.job,"shared paid cooldown ignored")task.wait(12.2)
local j2=offer(pick)accept(j2,pick)local drop2=by[j2.drop]
player:SetAttribute("CarHealth",95)pose(pick.p,4)player:SetAttribute("CarHealth",100)
drive(pick.p,drop2.p)balance=pr.cash send("parcelFinish",j2.id)
jobWrites(2,fare+bonus,j2.fare)
assert(not L.job and pr.cash>=balance+j2.fare and stats.parcel==initialParcels+2,"rough cargo did not retain full base fare or reputation")
local final=pr.cash
assert(pr.life==originalLife and pr.life.boutique==wardrobe and pr.life.race.race1==2 and pr.life.legacyParcelMarker=="KEEP","old save changed")
H.dirty[me]=true H.saveWallet(me)
local data=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
assert(data and data.life and data.life.race.race1==2 and data.life.legacyParcelMarker=="KEEP"and data.cash==final and data.life.career.stats.parcel==initialParcels+2,"wallet/job stats or old save not saved")
if wardrobe then
local function same(a,b)if type(a)~=type(b)then return false end if type(a)~="table"then return a==b end
for k,v in pairs(a)do if not same(v,b[k])then return false end end for k in pairs(b)do if a[k]==nil then return false end end return true end
assert(same(data.life.boutique,wardrobe),"boutique ownership changed while saving cargo fare")
end
for _,r in ipairs(writes)do assert(r.reason=="parcel"or r.reason=="level"or r.reason=="driving","unexpected wallet mutation "..tostring(r.reason)..":"..tostring(r.amount))end
econ.add=originalAdd pr.daily=oldDaily career.join(me)
report("parceljobs PASS",#stops,"gentle",fare,bonus,"rough base",j2.fare,"cross-kind duplicate shared cooldown cancel read-only teleport old save route restore")
_G.DUMP=table.concat(pics,"\n")
end)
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
