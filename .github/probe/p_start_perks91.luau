local PART={start=true,perks91=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpz{qN0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eNLs0qW1-B|89Xh}#$dSg>I255Qs%D*`>yxSOqP3mfb)nRGV6BJ&&zX)!zJc>ywIFRkp}T-uUbPKF;y|3CT<C2|5n0yzQ+NQe_EoFgWs84FC6*+}EmZka5%F<irzEl*W7I2&k)%G$#!x>ePqqoq8=;Kr})ZDJNN5OYk6pfJ&~Fs*{YU@#cJ;FyUg=gq~-o^MEG6`t9^j8!~-<&8`D|EpYIk8+(QC`5YWM&g@?oU(^u83tk)3C9E7cm89dGLz02VV>+qj+CTCq2nb~^tY-`4DzR*F;6*ja*mMj36(L7Cp;7iM6wMWL?lQgA_X8_38dGj=<5y+BFJrE!EFWy*Gdi?Ad#02EFA)eXW#^2ut8DjyfC4ZrZl5VAHzFnBy+|sna-smGkNd%1Ukpz^G)8XyvKQ%WCA;o12KtDo(XX(i7ZwCnCJ@6+6ODdSaOUid@b#jSi17Dwf~L>6EGRF>$DJ%2<7Pp#jF4y3N+m5f2Gn^h@WBFoA>Fx4_!V)SRmqfD*eTCLQnug!~xh=V5sp@{0KlC8XN;e(_c!d;wV{{th^2oO{14rnl_4aRtSg(4Q~9el2VwaR+?1GdL^C?h{ysDCUj0Zr?ej-x{{m@AUsqF!-Z(NWPo5mWPx{V<e$~!?wy=-&RO2e>0rF$ld5$ZqUjf|NBByx^(m->v=WZdSNRVR4ibj?II1%Ge;av1vbyW+6$_taYvX{0hGAmI1(D+48_Wg@u@WN5I@AWX!BoJ2hyz3ehsYrjq(USVkbnUUK%{CdmeAlpKvp;(Q*3brB!XWn-NBS<<bVeM-f*QTdI=~%Bs`{9a%n~?ZFq24z=0#ee`3k+#q}wilu9c}5kSB<l9)zNoeU2XASB>-T4V}4-vtwnobx{boTfc=0@1m=-Webm7&?;BUig0NRDrL0<;fYJz4A>=A*HxR*SNSDWf!?;p)s?D+gdvnlxE|*rhTaC-#AsCN~RI>xYb4*7YmNmSQ{5K6PMX9%ExRWQ(+#Lo_WUtQ$79EdHr^mN>ax6QM6BG%&#wA#Ys21VtQWyi?XO(dbG%r93!31d{hjR_3>`>nP(%`vi1^@!oKS4!zB?H(Wfm?XBzZwf(|!n&;@F4^YHTen|raE8oIQ+ahQn{cf3p{LX^7M5zV<l8cu^lRoqH5w#KgFFv-S8S0sMu^FygPmL0KbJ)w`HliJHTf9N(1_uNN!t&>F4n9zh>F<^#gT>NW0S-7M!x^Yr_y)ze{e;3p0{nCuHIct&Ubn$rNdLeG>jjEjAnb4at{NfZz1t~5(N-o^uV!1@ZK#mb-=?KJxT<Q0uuC|91m4Zs#PUw?5Xe)Ky+H*AR3&keA&L~zKVSQL!?#zF8bt>4I(nkpM^q$Uyod+yfbGBs1(xAJXT|+m1CZ7y5HqGGPuG0AKjqe<;5hN8RUd>8Ud^~T54y)&`&3sf;rWoVEjAKc1#(56o<foy&HiEJ!QV7GmXMK{->lQ3#v@m;?#9<4Nq|tT8;ba)bbKMyke!X9=Jfq|XMu8c{F^lnwe8FhJhH#+SNMMAHD`)xguPesOvN+|sU@~mVE|*=dJC$o7pDxhG=`yLRs&a=;y-kA}OOjzV_b&EUDZY+Nj$<6RBrYKX6DM?r%6L$h<_M6q=Z&pBD@E$M&Pzv8emiuRYJ_iLV5MSluRZ*HI=7OwnsZVC`=7gh6umhtKf0&=KF_^$8w<JVb^2bn7qe&27h2vx#}#Ms`?S(WHZ~U<PpCcVGnsc!QyCvFn`GG2wcp5DtnBE|ntC^h2nrhqi~<C7%L+0_@uwQ6c05=d9~=&ilZNJt<J2FyY|m_T>|FxV7%Poa--pdD!$!se9c);CdJncU5Xns=g%}5biKxLuF>-mKZ&@QTBXk{6;mP33@&lOco)H!7&a&5C`4uA=nS=S`65iTM5wbjsiv!15QDMuyC9m_NU(d5G(7GHJ8yOf9RmO6L`IBYUnCiN+Cr>cfbjq7?YCOx>b)muO5y`Mw9wlTfG@ZexlBtz7&Iliz{45SfDZ{qhSTU$fVN9Hgg^gxPR{k|<za|&VMf4NNgauljrB!v(ul|#Jros``9Klhe{8++fkPgy^<U4GxHsUvBRH`sbL?osGMa`Iu$lt{iekrg~pGrRgga2cO3VdVIIp-zoiRD|@nYdw-SDlRwGd5i(bNHLol8tZTcJ9vjD1J8k*I1aNcwRC#!i%%!DClK!rD&a%kBn2XOBMZnbAA*jbkT!jb#J<^v{gClv-6)yGf!4>jH8VtE}3fE8^7h;c+St$dm10Ez>4&dGU1Y^jhUjoiAlue#jS>oemr|6=Pa>5qh$X@Yd>1tQbeOv<8*;a(nT{q;1@-QrRXYkiffx<;)2fBStfFILhYvOejHmyGG$~msB=|ygDzyq(<VpDZLjq5WMc!a{oUzV&N*^2OgC4gXp}OlbL!R*+vEo8NnC=tvh*9LBqFwS*}^%o@=#RUN~4<xH0Kr?W#LuBYiMYA8mn-!3dAZfyJwYm(SG49S6LR^Y&ILqDN946(zr_VEGUhmG!4){3lRc+bN#;Mi;BwCoY0K#=10cEG9ZS%ETbT=a-1tR<g5Wk2yAdjt6ai04Lv-7G9Wo!*Y(US^X7Y)<k1pny@!Uz%%Fx#xC5C-A;aA<<;TV~51pJ$()|R=3Dj}|UHgfY@F!X3zpm@LF3LOWcc;lC0V%+VWt6ih$z|bk*35ij?i6L=a;N<AJWVE@T^@FMx~i&50<8=6+M-;xc@oND90;5E1j;6`suh(`(5-1vIomk4nOtDjG73@<t17B;t8xkD7Nx2v)T2<&$xlV0s-}UdILXVr(lA#fZq0}K;lXqh9<-L{0Tr~b(mbLjPEBCeaJTJIPDT0QflqiqqotXF$K!3XY{PLDbWoOgK$+`@wLTnabCh){$blQ*a5$9P>C$);peeOH>gDHW#js^6zME2XeQ%pmeb0WAGfFAZ_>cZi8JoZNB)pMp$5Nyry>}2}*RZR-x8(@BCWDPKWgaOjgkiye{Nt?{&pB+;^xs9)LLT|!V7ull`MtEW(x>$~8l@Ng>q}ck^Iz+inu}Vkd6H(9Xe10jyQh<rB($Pt>svH>`1tAHrKp&&EC3!A89q<FE|j0BM3rl$$tHjT!$1HmB9cyJBC$YElO)$3wBw6aOOOPmXqJR2r;H*D3;;+V0000G2mqJ#Y&GdEi~*ZKy7j(131JB0tQpezw4q_!cM2TM(dS3!`_m-sn<rjA&O%`0IkQchpy8h|^a60wJzjg|ek}Dn_~UZJm)D?@b?<=zge9#su}m0noYzDlEH5*C?u{nb{yZ<2vhfW0l?&HWfK2om|7O3nfDjk7&BB__idMMIBXr}$G{~n5LqU@<jMp{cW%K7YJ#MXQkR<Q?JX@D4N|H4dGInCvRd9F{dwT3P<WOPXr-DuV+RZU-1W@`IM0cz}aSMLXW`uSL6^K$vm^#hrK4*S*w_2dO2SIKtZ<V$XY^n_~ko+$b)j0<!TAfKQ+w^@p0A%+tDTIs1C044PFhY^_1g1+(CLtOpqckzsn;oJ!+hOs2@sRW@X9peq(5PD!SGTd^n9TxEl$^(P-+uuhY6g%q1KnG9BjY!A$!Jyx5b8Ub$;m--$MCE8E^(YDA^6|$a!9Z?l2spkk59M`=U8Cw{10^0vB+g_`SX@y3D(fa7}Y*)?=KD&)2qJIitY_lG-Q@{Czvjbn2&T;A3?}18I?BRAkVl5;s;N@6xpp}7mjuUjj@C?f+7PLH~d-e6baSWR>)XH8G&kj3bR}?!-s%UME#B7aOUV+nw;oBC$5P76{b3A`{ywUl!(*Q*+IM1lKDQZrVH@a413`Dh>bLiJ%n)pX@^5SM0tYVup1?=XMW>?(!SnH-xstB6~(a~LC%ByA;;gH7j*`9B^dn)jxQ;!-r{#3_7(KXOcPZZ9UAp&7)D#i0bsWtbnR?73m%gTBa}`YNQ@-D{Z15S8HVL_#=<s2M#HQj%I133NV29)+B4X$G|Za94>)IU9Nh%7jg24`IauIc#=8p_t<FA5H-|g{)dS00W|erfRsZAtJ9Bh|LV0LHK38h!hD!VkBmSCbRI+MeIrb%tGddKjRmYOV^Cfs}ly%t%LK#nkbZiXobs!FFf%q|8nl<MafE=I=O;|7?v)#wUaB2s!`OwP&;#dN2dU*`ijGR;=L|DClbDfE5({w~9(K9K_A1X0ZfwgC7gML2mrwH1ZScz+LEA)&s`h?WT6UGNwfbHVz0aj@uIa!A4ohF(G0(Cl@4%<Lx)exAF>c4(&hJi~zw4kQQueosIaE_b$<tbCal1v7J^!O`8uNq2j_d+7nd}mudqLCqd^ekgMQ%qN*0gocECQ8r}F<rCJXGrm1^H}X>qk^Va3GMyzLuk8YaIx__y#p?eD^!glcX#hr-YhS{NMmbk?vC>7RyV>tzg}>JVoe2-Xml3WM$T3HTa7*Byn|o&QqD~(7t=Fhn5UmtKIxsrij+a77w8qqy<EMlSX2Z)e{lZ=z&_VW%=h`OKV&G>YUIR8sgR|}L>fWj*$VCK?&qPNO?6K_Qq`cU#ru3Qz_nwfFyq+Dabh*w&*N;ER||C=y2euv0&8<;<-pJmiz?w~QA)3j`pnGL8xia}nOT$wjs2P&mgQtK(`wbh{j`261y=_D?@6Jqfdo698%uktiRfL3?RTVCeQ)bHZd1!xKT0)z#pko;tOKSzi2m?{jyH=hhl|~5ynh9Gb^Yqs*v_lg18)}h%1WcQql<PQne8_H@B#$;I0#Qo(>H{~R!A1|mq?Oj)I$x?&76**H(ZdFUsn2Yyr2R=$0y=`xEFFpD6o~8!C<+~d=4hFSSySxVr#_gK~W_h{0dE}s{Y=lJ<u;>OeZBar6M1<+#Z*g;es5#3KF-Q>|ER}K_`Kn>7hfCZbd-(#AYrTEP6<b56&DMqOf8)k@6P7t9_jTjSgK5+pfjAA~vM-c(zN(Z=3^U&W`y<W$_$B88M3d35)C#oNRPlWU2nNlu8nEst5{gZ@k`Ps(-<rmEibzl6awKWW=k8zjsXA?xPgm4Nzkoghm&C(hheU>8z78T?hieYOLoQl!RLzaB|TW`x2t+ix0A-P%wC2oSs>wzIeE`sC4iv+`$rJV{kK%@Va@#*=@NYXyOs8W-D=dg7HyEj_nwN)494ExRJahT)w+VkK$GLd)-t+W^C=rAJ0Ble(uh*(~i~3(}0}Ve{9E1rfs>Ag;I*uFsO5BqRo<<VVL+^ilT6*Lu@nuy=}>y`N5pDHXZvk3Nrgc)a_sTZ23)9->lsI(4Nc0PlhU1NT-TnA3g*DgO;}R!!*GK;uh0z$oh2e1;Oqo0e~-osbfnxD)z#{BxOQrd5CO%DBC-FQcy1oy&AIT6G=P$q@BoVdEMGSnU1bLR^pT9$r~C6t0=i&bA8}2YKXe?!i9}EisE98xCOy<LrH5ohvuz~(U?5y)4b-C5RH{FID3N{NHT+-cUC^HEwUeHbatI-%J%Y}V4GGCTB74EOxjtY@%e-8*=xy$oOq7H*745m1%eurpbQahA|583x_lR-1UhPm3(EUmFDE#pj0H+(7|9@;S$BSF{m{eLJXmYH4P4^xuWhK=^OSWaCk`>PzbX(~T;=_nw@cMTgZ{LfHCUB$jwY9^W>Mjq3y<8|J=ajw5#%HSX3sc!s5B_|z0w34@PwT}Jc2SFBpD5EpFJ}Olia{KsKxO{Z&ID#2`ezE^7=3wz>7=|2EP|mL{hX3^y&%X@!8msViw!pXnQHg0Hlo>+^PV1=(byfwg86*j`XALbjv+xJhB-OHu{i&X<qa&Lb`nhtQRS6o(gkt%*{Sc^Gp2tB2P>8M58cUNByljJ(CVzikqAEY7H}2k{+9%8gL*+v~vU){3*CEr1#B&EIT)-om?o|3!)>kG7efXSvI>mMCwO~FAdeP==bpE^_36)mikv^4MwsNNjMVMl3qCyRb)2&#N_2y9)*Rd{@`m6o;|2jHvpiGhg0raNU5cfQjUgV3IHwo1onivDW-JHvYt-my)E^b2<+@kNUA~2S`Ec~+FH8VGfK{tk9FAzKvIMSZck8ABr`>%uAPyD5&jzn@ti8p%5ll84icy()7zsB!ztvPxuMW8lkUd*YePXxFS}pWp#3&EE(p=xT$)?Qc+ph@0YAxWd=dGw0v+&LSV?M;2U6nd??-#Oqt=-N{HlH*1aJWz*J7~wyzHCoPpi@ICaPw!p<5y4Ft+Wdp#D&?Y!`V;N&;&PB|4NXHr~~Vk9;iYQY7le(_`?;8;hWln_!95E!+3b&H}OoVIksAJp3`H(kk>lntchmu5`}m086U7B`V+qR|5&d&Z{5wbJW8zxD);oe!G!br~x`v)<)?Pd)+-640fz#9z)McEj1|N@Cuk=nk70Pv2L591yc|+wyUHYe=+SHcmWJ(KzMY6Owj0!h%X8ymy4oN36;5s#nFgOxa2`jQ3+^L71A3#6U0NN?Pzdd7M)3shPn|#32!pX{8fH26$`*qb7bM|n(s54Cyf#jf3F9kS<mSi>F8+`lPs|^^}yLPnr`RvMfOFljF>bPuh2)=qeaE4J*<L!Y$2D@thI?c{Nv&jtd9Z!^ua!krA=`RBY4#gP5jLsT2;-7@MnVsVS8JG5D;Fk`%bSd`ze(X2v=!u8h3_uAc?he%n?+@8@d!P0h@r*$R37kk#9P!wDA&zs1ZUlgJV33dKxl*t)~V5q6zwGyFx|UZ5BDgz=r5<wt7D>FDH{{1n&|8X$IOsIXAe6pwN7?_{R}~=st6kP8=+pg0^o^teQ?qLi9l9TOl3$1!Isl1+X~^qlQjAs!vpN9ZJW3-`718XYnkeY2lN+B6foa|Gej_2&TjZ3xaC5=T^fC2-Q4sF7lN|{6%EPh?&*<7$$??my35zr`bUH>yQJBL}w-d88rWKVo=wDn?W_FYB974HGfZs!f67`YfP^ChX$S&NE!GeK)wsQ_A|ICE~p<Kp(Vsq6ffzE5pe#=k>B)TA4DSveifT)D}0>bT`pwc5Fq8GRL->8aCHY@7ikgUSdOq+%^2e}m=097>zmVixuM)PH{_V#O?eanoNyRuq7>WApsxwVD|$J$>90Xr|BpC>HC*sIQc>n?dBC89vHrN@me+9@{|JRK(T3o@PevRW<B!T0hED|XrKXu=XX6M{fPgX}?Bgx_@K*FnG&DSOHCu04st|1mrRfP?Z78j(WG-PGIXV=E1Ag{+72~g3Ix>dS@GP=JK}obW`scC;R)Xm`P5fSO<CpOjeb5Xj%Iy4P9Ol^x9;hj-50@^36OM8JRA&sWeoM%<B2;v97Yp%OTI`585<}@h&ry%$fPybsU*~w;pb0F(fgL01?sS^iT<jC*4AXoCVRcV+=8EIdtBPj|FvT+Uz##Mh08TiHta;ZfE_}-=OzKu(Jh@v|PUi&1sJo97T=bvo0pZAqtTiFhd(5g{cuQWDn|?jB4bxURxPudEw}+m^(J?SiT#<M{F93v=#G`O^u|SkX!a!Cj9YX`7%zZ-*t8?Y13WCqAuTxJl7AljJ#EzHC*C)KhMR8-z<)ryAYi9Zc*taVJP8_SACR)@Sz7aTBZ{4XzPLU9jt{vxbYig%PzFsgA5zd(~Yuw<>sAV#EYE29ZO9<cn`0+fD$LV)gi4>H8m*wuyhuX@Es`|3i>Nu3$!mYfOp~wqYUcNOI$xuL4oQ0kdm6R~O_2NTf=;*3m8P??f^@J@b=elK@t_4P=K=Ww0pcj0rLQ`jc%64HT$hKrk@7iq#O?P7x$C}V+hXn2_>)tS+I_vd}IF_Y+_baFZ-Z|~8x*}Q(x}Y8J6X>yd=Du2&Yx&M!2k)A#yaa0|^ubZA2}9+iI_R^h%rnDca^n}H)!n(N44OY&#CD%3z_~%i>{Z!UP`uT&&y<qKRYby_vbtOPf~}((0*hzq!rpdEllMYhqqEQ8)beq^D_?VUw&D{pG*E}u<wx6!!5obl{L~J#AmaF0RZ=%K+dkr}A+cUh_L*-<EZ<+eFMwuB#CqZ_p7<CsK*Mx}MSmXzvj&5S^HRi=k+aK6g-FKLaj$dRQ=dEI`2v^SE#|TIz>PLM70bs{q)G%!b~K#<{@p1+@u{}t16`ttI;%7)!4$xD;)~nIF@(l3RwdzSF(VIsv37nV3X^CsE8ipI|Gw0&HwKZrRK1X{=%26<55qAD9v;mSNAQ)1DzVBTe&Y$%!_Zt{#!-{$chvs|&%zgq+qKhj5*{BdW5U5lvIaal;5ut%=mIlnVUI@stQqA9EEY8)*&JZ>YSE<WVn9>N!Ox#v20>#H5cIO4PUv~z3V5&k`1AIA?J8}B$3-D{u7MZrgSHo17+XeUILFZ~$h>HL4MO0UHp=LEBP%k*&~h6(L&1Ei&`aPk+ls2pXR(2eTQVv0rq>#soepsRnO)U~9&oG$#1`h5ky`cKN9!_W35I#A=rx!8t)AA_JCiF)C3~ejgt9?SW0{(RrvplS7t44jurDCl4P$dk##N4juzxf{=+~6d@R*d+jFtV%h}%AW*25jrA+V&7o{1?fq59B5{OjCnMT0KZXm2D;f3XyhX;ibeX^gv3)UTnRp=KusqdB6yfJb1fpt^0KWXy)<zpJ9zKAv**8Vu_^4#rF=vt7LHdN)u48K;X-vb`R875Rx5T7$Zi9%}R}rIVk}W~XA6dUB%x^hwr8%{Mpu5HD&8d#D94JLrh!8LmT{kc~0Hq(d1g1(cdlZ?1;}h&mSyT>*^#KTG;#AB~S;4JWgO3E5wZP*Z7L4#c2xn`))>I&ox%0%7Aq;RT-76^}5vT+BiVkh69M6nSCi@wXo2Fe^MP7Enz3=myhTk!s_D?`D~M`c{(BD!qFC1yPaXP`|^UMQD9wA4bcc>~Y24UUA)K#Ce5JM^wYB4)3p%V=S0qC+h2K;XM0rRCYknz>@8h_gli0S+%6%!(jwei-Y*QzOwz*-JpC`=}nU9$~uV}_J*U}M;n9{1n1Hfk7&j20g1Ku%w@agxrb!rQd%}+5Y|pwn346SVWGy?J7$+wd&c`FEBK=!MWTuvIse(FlUI@Et)_eu$g^%9%CtzWzo8q|xA*>ea+}jmfkKIht<h_;x9M@cGI#ps2CEb!YYwm2-d%|+ayg8_Fooz4YvitOl}d9rD3F&GXNRhQ|3kHGSG)4f;mu9iHmf{sUkYMKG>l>01X{a}bK_Hg98N#VhG)P#%B1F1f@K-<qPFeCn4SXJC$I#AtK3$nN#Q)GxY!NKA(4g2^`-Td1{9|BGrilJptW^k1jX)^C<<~=CueOqjWKXl8W*vHN5rX|&E`B+JB6_Nq*$lsUs(3zb%q<Rp2)S%7zu=(EVaH1*P^1&l`9a*Di-}Cvd+=1j*3bRzstbrb{%yRjmJN2g;_zd;>PAJbd{YX^v#7KFexwHz%Fm=6JHeel(=Kt!TreFuR9>IX6AU(nwtqgp%E?iU?h6OPFj}+r{sf73Oem{ED#{dv<6T_G_%+oM_*DYOE;aB>@wHDP0z2TN&3Djb|D!AbkUbf8F&-}k>buaXOmGr!@%kV5J68Ql^8)<;3ir?dA@?!!|~cQ2@ka2i2iRk)(9(N0BPaZvacSKz#@y}e8S9-<e=wdJ~dto{Fc~G=UQC;a^Hhez!p^K@kOE_%S!HUkpCn>5e!hGC<*|$<={9FF`Wg1+kc1U3nrW!u6AcAQ=s-dQ^19m!5<EHn6;id40^DsUgt;GHn`8i*#BverGm_(Mk4|tEC!zQxQTKd%=?J)+@BSsr!|%|dpjDr0p5{@*%98!Q*;&u3hRVkI#w@vtHo=;Sn-L`mFP@W;g(1t(Kcx>!<AO1965KC?X*va0f2pN-q_{1Xa^;SSFF&!N6;@*iGW<}end?PmK_9}D`x$PUgUvBSRys)KcKBbQ*ilwU0xkHXo=2D_Xam0_A8|D(k*W0rbL!0Nx!6WZa6EF<(j!=0=9*A?pO7NHO}OK-rjO{i#=wvm`3i{Hx2N{>ISXEH;i$l+)l&&Y+v=eb#E;@41U19C1~6FGDVO{`9KFn+<17N$X2j5BE=>AFiz4*E2T(k*aCINxZ?Su1kFbZy$>~;y-qmUXf_A_oN^>IljQz}ykl0z%E*6MLXWv|WpXR(ps38rp~uPUXw1AY3FrDfg&l*bvo$x=9&O8N&@d2q{Lr|R#2}Xw{QA;#K@rBsq50AE@tg4QX8@cU<+rvzTR4JAj_qyzfj=+B&h@7`y+Ys~$Gi;+A;NuWmNhkT7w*~ssBbLF8`34Bgpwpxc3=}WwHJnnVqWlb0jZ?&?YqV6c&*H1-4th^e-jyu`6XEj@rZOts7uYBs~=|58wQC^6e_}E0#RL52bdn-0{W(sn4lV>o<j_#?bS^LhF^C~@roY8W({XUFRcP@Ya-5Wl&`x2mbgpdJgX}w8L-uWHpfBSz1&c&%1huTykGrb_HgrD?em1EizJm~m@MJZNVf>6s4-TmJBhA+lrkFGk9eLK?^h9}>gVS$x6G`vr$gZU39C_A)%nen?eqQieM}P(*s3Lb9-@>4R*t&@ilxlDy!AZ{7)wz<Kdk>;WW6}x#AfI0!4-1_kbg~cb_{Kzzj=uM-;(ic<fs_zmUWHX0`xPWX_N_U8O7Jcj?L+esR=5^Q*+CSQZ@EBaiqqPi-!y-ajg;A!zXZ>bDcBUJg_Ge2Hpa^RNhqk>gq+YIJRn|DfnWf<Z5JWr^S&~9=lpgd%ZfK!5F(Me~DWt43p)F=pjz{9ZobANDwmwo&%X$M2{NB)6^rTHbimNwa{fHSp2bNSBo?hx{)T90yfdr?48AP(J(5v1nqv;^$XhQeUVsz`c|7wLIxLnH3mgqdSz*CL%lU3Ld(e03s25M{>(<#LHw90`QfrlXEbRzUxA}2_}I>S_}W@C_uy{3@UR9he@W!BVTdw7h<M!1QfOmPeB~GPpAn4|=HP*)P@MtQOo5NEm>)5OfBs$>+;s!zf%>&rjWi4qJU74B8k>RPUQhVii0T64KA$5Iyks1PM`2Jd!0XB{W4~wlTqnq{)h*#0nR|$^WI(iQZ6}J4_1xbt7C{Ab1s(|tM*|$AYS{5+6rY~=07CXoC!Z(<A9SRIh3d(V!n*FnRWJxu3ne1BTbC)&#1Nu^P08G`O%y`gI5G2R4o19kmPn8*ro^&YDNcPnnihTA#h%9{y%_;$An`A#zCdInZ10oI{|(aTYJ*PGKW1&=*c9kSXp&X)s|t4+liBfF)jw;ET1A2^Dqex1no3@nV%8nnBF4{hwyMyN(Juw8%Ch_N`D5Ev=_fp-FVb7Y)D2e@RK>9@#yj{w-b`yPDT(lTS^;$Ex_b!jaG91unc7fuJ81djF4@wrp=ew(N>3owt4W{YoP#PKjnKTgT1rEH0Cr35EBc@Si7ZuD60>rY%Uw+dUGXfW%QF~Rln&p^<tZ<&`QVwE+d-_>QZy}D{E=8PYi*@M*X)O!ctfN(wdeZ2jlIuJ07Dk!!gi1D%x=~O|Mx{mcwkTuss-807G;IfXD(Ne|EuB(35nX}q=(HSE@Hk-{`_0Wa`)V!oa}bHHSi(Q%U~})P3Bqgp-<06Jx~c+Qlp0Z!sHc7MO^tG7_eRJRoSd=*f>uv1kSd)mt*~i4<8(c^+z5sX+(*hCBLD;Ym%^Cx=jr>bVea!ks<P6^@sP@Xr~^qrK^#jE_xZG^JBs6(kpyVnM%Bw?Wk1aDqiOKSh8@sEQ|z&%xIR-!=Fl^=8KtixDUaJ<~s$|3TpHaA(EgxkBwp?QadFdgGf5YzQDD{3G*lo-U7D7ydr~sF2qIUSTMo>U6#}kX1!r(y*T^IJmc&=8ry^?ZIu`TzLm$*2db32e^5TC#vr3+G2I<h<&lV&r{+S=*7!p$((b#VrfAWA*bnR<qo1UkkO-sRe>6S;8E^OGX(?PEz3qVKCrG^@?G(&lkS-qXYhc<`@I(R>J<SU^wA{s1?8}V&^>U5fvb10$(BhF1I`w}CyM`nrR-%0+hdRK)2YGm~U=aeU4lJA^RebGyImjZ4!2z_Zk#C%S#EQe^QEzj{f+&Z+DK2kVJ46AO9hE(4)#CM>&Y?(m@Kee}9m9NB1N*<ZjR;nD_~NWMi*b>L$v_C|3z8ntt;vS4AwQNKPQoIC;(`ZSIkEueU5H5-`r(X=z`S0s_MwagUMs5SY->OZK@9};hG*_uKl8G7&`<~xIi&!G&=QW@S-y$I)gzoFhUM4&a1=l!!~xomCPt%qvCyR{1=sBFq%yNmlVF_M%OXR{q*PP*84(KE@$b`>v160SL=oJX(^6`c@rfjL5MnZ-$-DA2U>_`^NJ)b{??#s4gFgiC4djS=tv|5N9%f~s8NBFs7OwD)T)T8)&GO+I{#DH?xqDN{$^J(?_ja!_VXM@^0FyIgg<7~d*^wNo5McN^=tOKjhP<F(dYIMLp8?pUfMFf;pKK_n{irh;Rgp^3;dOzK3)&GZr-pjJ7vXrJ<HE)1fa|pt{=T>^GqDmExGni&9YM?@P%7W?!GO0=<`B9i!&YN`{q||h2K9V<g=am)=ze_v80L!>fW+#zEm=$<s3nV`i?ud6_Q9bcgmV{0Mh}c3_#D%Qu7*HJwc_a44aG2y?hz5-V!k_@I}M)7H`s<1Wzd0afLYi>-u>>fama~%V8U8Zv1f4e1^t4?>uU9%f`zTZjXn<C?An|Oe4GJ@@=tS`8dz1%*u3oXT}I<#H%austhfiO`EAZ1Uwi6rvhbQzN}ERC0r(qv1uKG(qiRk9Hf~NEROjH4%9jQV$FR-w+B#HPk>WC-Trq@Ypjf)z9c7>t3AIvTXNZLoYa|Kc8#T11+5WSja7zL-lk@Ah*-X}_Jl+akiR<!XaE=iMwmk$L;g)BWj)ju1SvY5J4wOoQ$$+`p`14yBWAFz<WWxnAk|cJt2F+|d#M{IX8wPKuBll*aF-~J?y8!`p1ruXU^!Zg`0QmvT_FB?Czukk7^bA%9q@y$0^C&`+|GrhY0V53zPE|z~En*Bi5IrF<o~~^pQsg$qXlHRsd5mhCqy6sTjTB&6P&x%ac`RUlNe)SrzSX~ka>P5tYY2?X2NbI~$};eg)vivOw^N2I-6U;Xq8i)AQRRW+<LPJ<D@EVT)={VlNu~e`=5dJLm#VtJxAlfx<=hr&wBg<)^ghi_59-)i+@^HkodoV?BQB!%2AfYF%VRXTgdX3_>HFJ+CZ07ktcq?4wKxd!@E}v|R$jbrz5zGO0w19hJJij6#Pl?3Q+7!0^d|Hs=VU+i2~LzrO&4)17s8%%U1oZ-t$&8y?PHc~2-$v?j_wx?O{UjGMD0pKol7@X@d9asoJrkcaN?hXsJ3}5Ep4PGDf~3j80Wa=;Yy?crWqnN@$W+H8`rQ!-#C;(c=i+{0@#18PD_Bqtr^3``&oZ1E+R|Z3NC$n2rxqGDRf_`w3`CPTjKr>H?a9hRow3o{ZKMDmhQBoInB%DP<K)sAy#v@F+pegioG{2I^q7X%{vc@5BBUV+R9+-n`maWqu0U=K^GYf1V>;L^VkGTbIgT(0%`?XGw{Gn4J>|Yh$!38xE4Ob5>^89I^%VKs!8`&&Qx~Av95=1JP%A1-eA7KsBC%=Nd%xl1n3D%DNY!Q1_iDNV%Aa+L6LC5?j@M-0WpD2y7y-ObGaYRMzzZ4J&#3%47{;={R|Wnd3|2e)A<GJa^TZl&^0H8{;<aL$nTtrmS>t&d)=IjunvXpL!bqkSUbrwB{?k|%u+WFChsF5)&>O<&3ZkMDY&mN$8>5;mzlbjmLS&xwZmBN-kiTWih)Jv2b(lBcue=#j&NY0ANRiUSmF1BV_dB;BN1zJ-!Vc0zxiOPRAzpx;trTILo|{WJpjMfTZ#-Jqw_&UhXjpQ)wL`E#T*M&W1=V#B}+6wpW^KFPac<&c$0LwY@HJ8rqYk-?C8=18X%mOgV=UohHMm##O%(Kk1zMh5}}80cLhiQTHJs)DBy1O9wpFN0djfhCw8wcD$$p<WCrBPl{FA=C??={S~7p4Xhbh=sk8)k=!j!el^@b1is5nGa;L!t%tkVp=vo`e%yU(VVB<vg#En&Jh4PfHBOr=Fcc0DwVv3u6!kx-r0eiR0It@?^JsNZLv8j)dDcBlT$dHa)AwD)vT!W63a~?U8Eut3tf(Tay8L@c_7ks8dSYBkdvOw?9w%Dr?(F;J4rs)udm~mPID3lPe+}m%PxU7fJG73OBie&h^#mm-UV@H#M1EZVhC3v_<l>H&=&-E+3^jBQ$YuONq*Erfqhv(lifW^F>3d2pw7=?W7l{HXUv9UB>)7j!;&I}DiNL@^OKg!g7;G!nW9@Qe?3m2&<V2XHyOV*$vR29cj070{qpdk$W0)kRH0R``oFb8lUk#$m63ev@`W{zYss?<<w!I)YuZP`(iQ?MGG4`!LMpYw>|CK+CkTwK#jL{RcNgutbFS~`flMH*b)B<CP*g-=r-HR`ld8{R{CrHw^yHvHx?5*j}kwNz7a;-W|Gc6>TMr7&XfNT*ZT0A7fisgHrP90rm_Un$dMd^oR{lj4#+i{0%G{5JhefSq<kUU~$bgEsfd!F-O#Y5XUZ@*V>v5|U|WzyGUvb&9z_x=3~o7I&PK28N?S>q}$6OLwG_gph-pOcsXpsw!^Y^7nx75y$Q8j@;CQMZiLE7w{z55(2{pN_}W#fMofxjkkW;zYabF47QoBK`e?Zx|8dd;cw~1(3Fz0zt4dr*;L}wd}?q)E^M?T7J-Gk^{NM)a)$oinzuaoGZ%f^lVA**+T39#5EuNlW06EVD}*g@az1#bpY$B5ta^^711L%qp)U`?_%n!WLR_X<rUSlyFP-ncU=D)$2gmB`6n2xPOMX${@4iFc(%>6qr~nQh`Gwfb%FUtO%Nk<^T@z*@A-04y1`9j!*e!X88^hrtU*jV2u@*LeV8%h1^6vYiKCAqHPY^p622fSftul9#`dx7^{d^=$XlUAUSc)ae*Sx!Ll_K`eqrmu-f#U@#PhDO3yQhBG--1R)th0iY);Op*vp1N!wT`*b{2$EU1com~Njz=o7z;Xcv9#Lcg1r5QsVg6z!Gd$zj-MroxIEdi$-?gw6*$gq)n(W}$146-=v{?%TLpH?d7}<j^@`}8(g;?}bYUwchBUheeLGhoyXcL;Pjaricj7XSs@JHnCfF=DU|SnB2&v)*Q^{3q#i1~R?j4rl8QF{=pxU8j8gPAmM?88c7^YV1+J#@IyAtI0j)|lajaS~LZ)m+3uy&swjUCdprZ){#%Y94$lQ`X9S4ts?7i7XPt8f7*a?JL<JJhi(E<6yC7pxQW73U_FKCQtgam<|YRDLJxjc2pU6g^lfD{}-dFte>=ak?0twx4{ks4b25XtPIa8iDHDb@UsLgIoo7qw17)B10;~m8Vs>j@P>mfi!p?h9BlD6^|Sg{SgZ(V|~{VU%MSB{j+Tg8dXy}<jRG#bVuN|ryeVbY2;;T3;iWVgp?F01B%Xibx&2U*1sBND%xW`eIatY32sImPlqp1oUpa!_*CUd7PJR$plmTjU7>Za=6o|Y4q%LhLcPIw%LpU=OySL18GTbbk`4SKi>&Or`eWE3hdjZ887tD={xb!>Xuvq-{4X*aA}0{sOZt{7krQ6Qr^u~2UR@8+5jnStd&yHd`LA10b1!AfWXkhSK$PpJh}E~RB_P<Wka&(8(cw&P6?^B5ek$AYcksmc<EHLkP?p5gVg$19OKeo>TL}SUy#<vU)>{$fJbEjo1sQpENEc6g(haW@*^|kS5suC$U!D6lVukh@8uo#J5)X<n?vrF&ih$~!ydf15AVNC9^~bT<{YKrNGt$-3VKQPufzEGbg5^b-h-0O|k`48K6i5WZ(NI)L{45{<exIEFff2n~At2Ey(Z2y~=pwD*2tsM)vA<{69=&neBCX&{vQ}+A7t(cA%){%kF0m=DllOX@X__wZLK>e*9ia5W4ZI2<<e~uabfcotXPtNHBaq^k1V9JCj86c@P_G=p1E>pUbjP3za*%(W`0=kwmi&0}cyNIkC;m`jDuYzb6F9(D!v~`#%_ADd%YUb{CJsq017M%C6SPdZxD8p;yRtm>j=Q`p=gqX<3b`Q2O?7rWI;oaf0Egww(Qpz9e%SEOQLZh=kaS6!C-;D{C_MiTWN1lL+yIZ|_4gs-$Mq{|LsqmAKRU>>v<Q*Ju51F8aa0JH8|Z=LJ4|-~N;c}jWZua?RyuEV)traep;H@ltpZ<%B+47zM#YinM^$2%CDB?Ac_oH28-Qp^4=cw-wB8Mv(d>vtA*L2IVd4+kgyUOG2iXo-Fkw8;^TC%CM3_U9v3TDPX-UW9qCQb}4Ec_of<cgnvTju<&IT;sC^8dS1H0o^oQKh6_|3*N^76w+{VDWq8r?DM0qv8%dBmpkTnsRFb2DI}>_RJFYh@}%=PxGFjel!J<$}g`XLM$=K`R?PMl1Fa8p{O5AmhG(V{*j&ArosSf+#T3`Lld@o$QE!7KPb!P5-+TGhM%ywU>>$ek0&2!QIoZZsn4Jog{ZlSs!ZB(Kc-pl|lXuV)VABv(QNg2VtkNW41*BWQX<29gw7&Y^@awO!9`rQpU|(iOv0mOk&AUR1IpSK~DCcn1$TNm3x52)+=(kHm_QX)1Aj`U}Fj`fuiFKkA_@}iNMR!cWIt|0*V*I6y0td5@|<rIb1~uXl35Pjd#qqbuqyfYxz_(=#1lb0>X>)_n2J<{Ex41^yye_2*^s>=#h>UKjgZHH-*Hjg2tm#_6$p^_q-x1h5~406=0o5Fgm5F*m8VH4FBgvecG^)1*HEax3<Rl3Y)(^620Lwa;UBgMUW1A9FAabIrVyOAiJ#Tc2SX)dC)&FiZ6byMY&od^Y`d4a%&3eus_oerV$X`v9@jLtOCSKh?$VU1t5kpQ%Put!Vx;fw{Q_O<Af5f6tGhORvCQcoghtAJW@dxJec96{_TliuLh}Sz=6zURt0P;!!w&VDfrH@XlNA0X%MlVlX1?Q7{wPDjyQ^MXS8W#p3G2Js`UO%(I8WdW&_C7U;JX}#KuL#%oVh0Dqex63rt7}3PZ##HIiF5bvG3Me=~;rxnr@gsRmgT{^fR+?zJJ9oHaszu)+kC@P35MO_xRrvT7XXVp{u=?+@#)g7RP#<2B;Bi409D6bBgCHotZ~s?U^Hb{F^<qo({%Q&VdVVqx%f4m?*x4i!iC{@}(&r!pAnmkz49>1?Z;O<3z~a!v05WU&&GB!m;Pc3p&gG@8jC{{-^6eeOCC7{+*C@t!TF8tx=3nY^NxYlD&jbW8fxxU&kZCx$!x19?`-0S87kx0eC!djIT>FI4&Awl7It`p715dSZd2DyaFAz33vr-}v)BDP9>c`MgW{@eK?V;+(`yH+K3B1;`^nK*t;n2Qa%fX@2|BB=+5GW7AbIRlikT^Rt(UnW(*u-R@EW=a?xKt=8_0@#hD#)m|H^Skh|>$!jWR0$etJ=l5W4>zkE!%_j022?g?RmfJ$!nu#G0eLlE~YN7KU6)#417i+#Ec)KJUeQ=#HxBD(a(%iCFIpocuwW$>-3|l#wE6{}JtRUnpsOq!{w`QX_zD8j(Gu|J+9<08bhI%|bw5AkV3jp}poDp&h+qrCwDJpr|1R%;5wheuUX5U?3`uc)ztgyka=v*_W4pV6EcXB?#jOGhLHWbz9cWRhsKq-^G%aj4*g!o|GP+&;skOFFu(D$&oW0(J(PosV(Sq*gQm!Ih*yc`c+pUm+yijR<hVj4@4Wu8^pR$^KyLI^@0r+4q*1LZBRnwY9)0Y3*tFo?BByKb9ED>ot%Az<YdQkF8@!;c!R&Yk-2TmhyqqPS}PSkm$T8kB>?#%Oq$UjTH04F$xa9n{uw$m#yDasZUN&qyP7J~)Uj`Cp_2nocIZ6pF+&UQu^59d{oRZb)5LsTTor_aVXJBPdDd)gBC22o%Y&^HR4+Yq-HFc0W?IECyyV9Wx=Ox}nugvxHl|3Z#1i&Q5^xE=_V-8vQV=_R&)vt$3I{V{QQlDq`UMF<<X?*R+ifcudD-BBkPRry-0J*d%BFy~~jztxOmDvq@`oV9Hh!!x&Mf`Y?Mg+DAHs{*}W&q9P05XN{7y#xH>$TR*V38g@M;%WC(>d=_EC)lWa^r`)6)Ib~lo>r9>$<|)M63DB$g=NaZT0n-uw1EUl;jT9PQb26rbU;}g9l0_Skq)?%UN)=&l-@%#=^j2YFBMkvPr%56n8zk_jbYQ&+?imNJ%ZWYIT6SmtVxXdgCtRWgPyYyREa|j5+<sl`$4ick6FG<qPD)Wl^)#%H2sGHOa7fV0AbXhobZNv6TnICOR#{SYcB6(YfGTw+;`IE8G7f?`a?W;=)xbo=Yvs)B1gLvRjDqDSddbhpm^6agntJ2rX$+=hS&^1drzqTPCtyn%e*jc!@U4yw>P1nKg&EDkmF4H)&3MTSCRqR^Sm!?G_{GphkIE&dRVafvZK0{_amI~dg+nY@BUh`ZiA9w^s`QZFM2s&Zxk;HbxKphO;M;%R4I`882rvW*a1QF@3(zfmf@hB;Oq{KkW5!ZBQ6T!KwGp+S76D2@t3>ZPyce@sG3KnNo_K#&C%XIf-ZDd$1rQeyOFM|zP?gPV?un`582cl2@+ypVGgN~0lkG^D!%u@aA?Y)=Z%ek`>oCWGmX1IN7^}^99KnW#jL~~DUO_ByP_v>1j>r$t^%>M|1{1$ZvIAmsHa~48SI>Zmdc{#!4o-+;J(O2J#`S*b0Hyn^B-Gc-5<(;*om_0>7C=v0m_|1zZ)SZg5)1?BhO$|ny77Z)cZ)-~m()^sf)fCmsK}r$Nz^aXkerSE+9yw?0DxAu##cf7Sad8NS+|bD`<;Ofr|FuSQ`4+8>>sD1bvV_M@$}^RL138_eA{(A!#EQ$Dax0rfLP5e!_Df;Z#a49Ghl{145Ni8aNJB2XeuH%G|K^+vHTw_u<TA71AIG<IMbev(vJspR(e^7qy`^~7-@HRMMUCS^$>18V`pb)+CMlK{Q=bh`2pRmSy449Fx|-M0YF1FjN7bkmW?Bm5VZkdv4-)S4hCS)l@N0+l}x40g-1y)<Ur^nA+mAr9qpl`V{Te=Q5ORQr!lA5z(JuQ;?(g)ehru9lP~hRUHJaq^@9((*w5wu?!s<{{~mn(u&u}4cOfVDzTvhz+>I^evXs!Dds0S+mTu)YjZQ|W@D48iGWf%OGCFp=4@&tTAG?pwwR{-kg7>>LbP_)J3(iG%FQt2fa}V1y!1$!QlOEqi2j%;R!EtdqCdP)RhK(>(DUn8XRTpk4TL9t#(%?fqHqF-b(58G0cp4aI(;9_D6B#`KQB;hLr1Jp)&B)}oIatTf<3N=@4?rBxMWI~Hm@@Ua*kGpAL|s?*Vj7dLslm~~F4p06Xy?+)q!()v2Tu;A6H<&3iIN~#Wy&pMl4b_0Koq5*Y68&AIl7d-S=gG>D{R~6<V*{vx+a}@SvZys^*(y{M&tb0v6Icx6~~jk@9G28K~12%q7)?|&8acEHuSWRaS>6{s3zpWf`M8kiUS9vi7_{`Lv1<$IwDO3g7xJ7<YGpwjR;acS1Ju)#evlxC<q<)YE^SWd=JXoX2rsmo24t2M}UB-CDQuGMhWty;?v@ZRHZp5xJNa@L;?|~R3dq!LKQ~Hd|*&s5XQWJp|Qoj=_3Ua2}xrpSul<Om7Z8>V{*!5A{;UfGo#w*p&{lGpt8`Iq3R@~!+!Tx_PglhvwQJD$d8|&zlJf&2&KDyes{1R%J(bTC5-=Y`9;YO<#YF%d%siY-5m2iH~YVj{*NE8Z~M^$_Sl@?-^Km+{QODg$NT!RD~!;glkmO6@3!3U9BffG|8tUIgs(+!(4C8rJ@&VCD7E2!_r`VK<rw*SM&xc#c_YJBc5h2j2|q4BZ?8QFqNje}=0{vtg2+5TU@k<~r1GX^S~!v2wkpdgcEf5$U=%amCMjF0xiFbN9RM^H*{t6-`*{*4nx7W8p;+nY3iA&L2ZMropp}h=EsX$^V$W5>Qc*NUJKJ)QNJ<^(cDeoip!??@nGH->96-=;;K8C_jL*;Gd;gZO`#F^A{ajqx57ouj((!u{MuzopV01Xx6oS>1QuPEd7=XFSlTvz9G}>ai%RC~>8^gwweY2AG^$Q@hB?3oy>g^nb`8DyK8qq`Z_5ae3lhA~lD%1C#W6Iz@N1NtG6Pi2-ZQeV=o6k<tz4y)^^nV{6d?GfHT$LtpGgV<`oB(Jfs-Op$WD2pehE0l<u}XkvdKPlUQ%#s`AL~7`ne!6^@3KAM;B1&$^oI=!48>+#WDGdp2wkp=wWVV{uw3hdiZ(BfP^>aQLhy;Nz`X)jRKWeLbIc#%p2xHA<37&)d4G(}>k_h?-7kdSjQMx}nql(=!si_iN3!EjbnEfmUGjSFy`eW;yqWo3yGupI`-sKx#&)Nm;JGe&@q_r{4tw_PN5}4$`CYu%bhSie*RSA7mY(PvUw#C9d5L()5cK?V>4(oX^K0n1bB4`cp&)q+0=0C#?wv92|N7_HU8M8n;(ARM9Y2ye4MG3jPX1rse_YFl9|8L{D8#*7Jnr&lj=s?=Dk>T(8g{!qVj|+)KXR7yk#AqGM0D5+3REVO!DJ{ny#G8A1RX|p{1`H`$G4Z)!T=`1fkEVX#YBW%fy=Z6%f(DY-a<@7-ZkuH0)wGoAdr!eh`?MVFc6oF0tw6|0zqUUC>9iW2$As71PsL6?r?-4&+TwzDAX-xdEn><W#CdtBy+pX$mgT+>{OsXA#^82g<|v#%u7Q9fr*L+#teeNBI04en+hgH@|32M5H$F}0O3rFM+2Q891PG!!I2~E_Yb9W0vC#jeQz1MeJf)_3HQ3~f6hVpQNbc}k+AHQE;{M*`7R)cSa1~(kqz*=!g5^5I5;>8v(DcT7qmkGDz*aq10`~aPDzD^wjT+j0S6#hSqUUk*r}wNX`jhQ;v&=`O^$>BM{}3ZE|>&^BT_nLd_pol3Z?@$o~oS*K+|Cg$cKlgH$VXp5C!@8&<~I1(UFMU?}hbkMz+_n-)Ap6$Bnk?$XM$})s>GUR1->jvw&Eo610lEH|pdTC262OI1BUIovW%JMw(dgj7%94Wo=b|(;HO}7;#qS0VSOjQd)k+m2MLXd(|X`rt79*-LaY$C)>1C)NHd9TQ`;;3y17YmdW&D&U>Xo@a#}{&ki<oUT*ti3Ax)}dXyYD*apXfhH6YG+!fKZHk?h1q$FkRU_(`?iRSDOZ8RVR-JxDws`aECqSt7SMv+0wkue4z>YHaAk5as-&)wMho3d`mQ+LWmsJoPeGDRFKW09G{mc{g0CQi4G&CF>tUrgqfWh*AmD_c}uPpq##LM7(@x~|n0KxyVcUQ}eV)pcDFpKMx{G1t{ZfPRxm_{Qg+LYPXJgn}b<IjJaO;>;O|FiyzCVI}IMOtpX+nbby`owNl|+B{*}VND4kb0g)i>jFtMgwlYZT;oZaFveJPlt{EHnoOaTN>jpx$L%zECZ;OLLjy_^DHUlYWm=kG4jQ=Dz~RzFlO`&aBu+1(iZ6m8v!Evo1p|SQ>99Zns=Dz61XM&sV|2-&I1?8b2*y;hO9hmmsC4#9N+JRR1tim97$hE%h(scRGz_CGtbWu&%TY*=1C;<R6qTY$h+{P4i~$4)24qA=5(ESa7#iA)<DOKiZ~fJ5(Ap1-jmYJ}&2e(W<-J&w2GmFbin~H$iz`wk;lQFYhH#OL02n5=bZxs%Y5aSG4s-CHIZ@xstcNEp7d_ajf&Sz~OGkTRFUs99WBq^&Ld`0(3*r~`=TEgym*%U*2e`$qc?flf(W`_Q$r?N*NC=xyp=p(ITu&P0AZS2C717Te^CH-8F9en{=;AT_JMwmE5v{Ze3*#GFBnhUj4&v|0&gJzP$gfVYh2VN>q_ptprNtyc(Z6%fR7igTabgP&hE&ren2q?37D22V5vHD*;`;5lkh@o}$SQ=M;<jsKyEj<SvQ;hF*|t-&;mq80m#F?ynnRC3piKoH(Ic`zFC}u~)&YG_q$5jZuufh&6_CC(tUGsutM^u?X#-IwKpqFQu4dbt^s!MS6sxsYnj#>OCy0iDdr~44<JVvB=q%-GaCQrFj7MV6QqMaxf+rlQF_6!jEGGooxCtR*xaEO*&m*s|V|}hd6g@tSVGwlYq;+IVT$x*6B4KRYC;+y<&H|Y%+Br!3Cri`*fXW)Kvm7P?I!l#(m@>>CO}Ri!tU@w>lS0#&2jSgZpaA&)A+GDW;j*%rkUM4#&RfE%GBa`}HGKq5k~0MVBNgRd2{L&7yDHSV>EQV%(K3FBLJyyJ%2JSII-xGQEM>^6h_Y3q414bns3kusNO5_7GLT@57erF#@5v}6cO8jxt7Di6=BDKNj{(maCP01&{Q`0o?G>#Yaw`vD+JMh`8MU_^kw6-E5)EX4ROXR@A_Bv+Div6C2fWKVSfv=zeK5&=`bMDruy#xnS}e5fS|DaBxu0pBucaP)_G7l1X#=<LST*wG+^6luEpjJjmGiv(1%OLOzK+^t03XwcsFNW4i~$_d!v`t&STiQ!-?bXii8<3R2CaDaTN6G18j3@=!YS^raM3kiYci6>nMnkVsFM3Y<b5P?M@LY@ZjlZbz>`1^(7<V6H5;~m1@22Bb|rgvt};J*5+6XTAV;@{W)PF!m(?Ba96*-?!x@sU2AQq2Tvc$L99dg@x-9qyKI3DzGExr`MuxH&4#GKPkDuUQMvB^=tUS`}S1CW{JIAGEw}7U|6z<$t7{?_ST3(>A|DE>>#1S~RwspW>6)=OvByUSfnN^7s@)=~kLNA^o^t%+|O|B(`i(P=9WT3Bc<x#U-N6=%yO?Sfee+X0kExy1aXunp<Fk68(=!|(sZVvO<KFXc4GPt)ZXa-o-lcsSTC;U={udzh!glnR!&Rr<a$aNCa#c(qQM9!f6@g{sriNY2RM$~Z<>-28xcOw}uT0v;kZVoL}+)bZ6fh%FNVLhNv0f0J9V0L}U600p5mwmucx2{iJ;IPGd^{%C=C{_c4hpM0rsMjw8TFfkZG*zg4G{Id%0_P5r#G}>)uBr1Yrt^g`^2GK?x{Ve=va9Bca|0D?v??vT5}8!U?Z`=j`zWrjtRj#R&m;(b!7OOIWnoc8$|2!VAUKuFsr#|R45mI~UkvVNY$bk>vX`pO{LNcKGJCTLD2Jxg0u$Bk@}_{FEwpcpox+gRMkoPqeb&WI(}ZWQ>)k0oByR_B3!t265yZ^=L(l=nV=qBhiwJu-<CU?cjFS5&(If)BU((oHP|kb{wO}C;HLR@@JO|O`--^Ij3>GfWH^cuu2RJKBsSaMEG(>Ni2R;R78u)G1gf4MDBu@r++*CgW{8+?KfKRQ>^Yn9=^Im4x?*!Kk%tEo<!r9oxoC)6`CF-IM`ZGh&yBARFj2b8257mPTd9b0~Z~|D<i@&t3fKe>OlO!((yF7hpK;{FaxKX~23Lgpx8zpFyTDc@!2Wa{oVtq@L0~N6zka3AWN;EkOG3q8Xa@q%N1!^2sT|m18qUV72ikE?bZTuMn_`+u<pr$t$zTpx!Pt0|y1?($0iQQwjt66NYN<gV>2U|R}tl`?VzT*Gf?#|tiVtX89L&DmiTtIJI3-PGEzAV@gmG>uILscZCepCSRA<j&7aAOE;5q3m~fdR@tgO7s;C%rcG2+u15MQqO`Ks4qG)^XH&*A#yevBlmx_8uNW9a;>>31$&Z#E~QxS~)GW3nMn9u*0Gin*S8kK7z0(P|t1hPF}2tZukXM<yz%bs9CaDe$%@XKDB*HCcA26LO5PXq17oA$r6Qfsr(A+6Bq2y_Z_oQl5&Roc*p&xDXW2_E{2_Qa<s~nxiu}ldzDbiG?r7zvon2HGKZ|R--=*~fPG4m`LfCc%0L74$>I$_TdGvvwxHa<P^`)@nmXpNe}vAQ155R0KsHE5KiPDqT#aAF_Aq51(#h#%nt<_P+LqjlI9e#Wu9gcLD1Y!G4?O@~zO+YKKVAFbVBnCOPk<0G>F9QZ`n$07rYhXK#gnl}Tum$tSCv_WXd$?#n26fG8@K@TQuE)GO#O4ERyqLF4~`z=(sVM#Cf?j`=s{w~62xr-Y8NEx8ulO8W6Ixx@r369xDA;%u36IL0)UnkV+<ON3_}!94>E2ob3wJJ?{b8f<Jsah9()RH@hpEjs$cj>G=ENhJM?0AXqv>JG%~a&M&d>2yl4i!N;C#qOz%FMo}X5hXyBppkY~a)kxfa5fGEJbS8`>tX9+_CMOc*eo!$EXn`lSjxDvb8IQ$k>#P#wjsGVhnq7^oj1{dzXn|$&jL!iWJM%`D7DO&+FuDA*lHU27Qr!1X~tt%~vTqW4dz_on3G9{8x@=GjefD%V}id8r^9vyB&06ampnVniN-DmH{Nq&eU)>2jgjf5`Cs6h}dXoG;Y&@Ar_i5#nQIXR<p#!J{-Qa%PL`ePd$Dp1nl1F(KWVt0fN+3Q9O7U(ic^^t_Wm8h&&ujruKB)Qb4JoBdwFz87}W&4F^07?zqe$bZt9)E$N0*w;hyq^E^hL$JuAE6VkG5g(^IH@bD=HEZw9RpS18wM$Uo`zjC4nXE~jPP2-c^h8Es+k&4G*nrFb%_8VK1&zuK=uAKf!ag5@n({F2X}md1O^iqXd^vC>!{y$b%M08a%w|GAjyuqbJ3uWewfH3#^ms$=z~dWg2RCok3a{<F`RJ$K#HpuTxV=y_?Vq=`jKIc-^acC#KBF&tnq?%Rab<NK8EV()CD~9Qb4PUk%nzEko_>-4r2rB;2JkFVSlwtpA1G?YK%*UXsIaiN6+N<yJho+BT5*ZnZ96=wXh(rxZf@@WU0URX#4!xR`k0H^}C=4aD!|g_egVvA_4K+oPvosYKpKb%=O-I^*Q?^DkZlXCoVsqHIBcC8}%E1Tpj1?2Vv32SGAq>$!ra2l^Adqj~DT44c=+%p402EA-;jgm2mB`o$=BKO&<31>c1QT{yG6z;cK@n{u~{!xfp0>*zQWRJ)uzyQf2iEt>=7vXOgtPNmS0Ic>;=FCxJpgL*(nc<UhLAN!3SP^v%3oaNgJ5y*cL5lMg)KEIxR3+CPxDc7*p|N_;nWC1dc05Ur+Kqu-HWDp?|iI^|wlVpU_T+dOfrTE&eA{jp>@{W&vZvZN*Z9j~%ujA`#?wz0+y+t+4ShMuZtnAf6X<3Q4L=@w-*7x89r%TG2HsgxK};!Q3!`a=LlgwD0xsSeT<{F6Zry<v7peJ4?!naL&NZHH}*5-ja8oITbU`}Eo*QupNJfAeLkQ^TledAPNh%)kO(k+qCZh1G8)bmu|Qh6{%|+Esv1H~DG2@Pja;iaqvybH9|7^!-PvMtAM}EvR%XU(AuW1)CHf72*JtZ{e^XI@`{P5{0aGV6UjV90_N_^Es`QNq~3%#J|;Sn#4i{oA*YKz(Y<I%OlqJZG5bMt5Ktoodlrcs-L6<doz>~cNA_cf6?-&Z<chDV~`vBhvEPHZQu8f8w5emom5v)_SNEfb$D=w%aaV82<WcyJhd5?1D@oY>ZA7r3yg!Z9CU=M@wA)sSO7DW5(|o3z<Uq7P#}eXJyV4E&JE!xbQ*EhoyZlKUax0-mA+79l)PkE>g4GU;u?=8<k{_&=h=-zooPU@v?I*}k`Iw{KgNE{lUVXS5WW@WGq5qRX_)N>%G(CNsZywUHx<yhY8brtJ@3{R7)^s*;Q`Z-=<y1Yke95yh11M)SjTa|JiYGRB6a5f-@IE=+h$jKq&HKMhz!okCRhQXxDwcSKqcq6PZPUbjWpV!N7U;cC4N-(_tH+h>V%WDRPXz!T-oZnP1hJ9t;I#XQzJlI%3YDyG^x>a09d$%62T&nt#J5dOpWV~X3@edEaK$e|BOCCP)+c=bOLhMEkj?tU?#|tD+Qjxci|($&<Qq;_w@eQ=b2EG`t#8yitZF2kBqn=L~9DWROdKg9k#oJ@Q%<db4F7@KV9B~;r^k&hS3fh$X=|jq;=gjQKg4z3Lfd~oEw35jLU~+iI|nyc)bbQ@X!vzlQwjE-YQp6Ut<xkZ^k5;C0!zC9A!XB&zN%R0`xahhWMppA>nTVgvEdmOcWUaZHFB0&nSm^Wi9!(ei!Bd_&l~FU+TF^fJv#ETbV4HL`sTZT!1s?p`FkYNyg9{7E-Kb2ySa6-J^3J0uEFT&sypzgqU@25u1O%Z6ZscPliZS044{O1nq;F92s1nM8ILKAnP*YWiO=S7c!C4p<+E4xn9wrooKqiW(xPq&yJQ1g@>8|&J*nxtwDwG^+j{~X~j4k%2*yg&EmI7k5p`pWGQ2bY}$gP`DY>FFYGM4IMMnZ&<oPaSLsKn%2coV`PFa5Isxks>zG(<NYV7>cg?vnP-OA(Z#rLLZR1C%J&(RcQU4Ov*ih_DVM(}ry}blw{<16fA4XwN?=wA%?u!{QZ6w`lP1BA2>*`UbQHCb{K`NbZx-Tx%>a`%zuc8N>XW;D}BH5HkHm`(D9`IeAl*_6|3nChBbfq@G$R~dpAxJ+8Q1IU(Cv1^NzIb=^g4t`rPS5<_CiqheRF>JgdQYu{X~2uJA&7j4o?M&!!S7j#r}hpI1Q@gFCEo`=gO{3mH@<s&eMYidT==75CgHjYa9B8CM=Plo>Pig<Ct2BynBCchVROA*1i~*0WBPhkM{tFN;z}&U-B|p+Ul6x9?AT3f2>Gp|L)s?MXpc_NGCQ44o@oI0cjj|wpKun~dAC45J4<jBAOdrrjG<?&0k0UZmRd2%j9#LhpD#$6u_N`-F}vA6Hy`<yj?EHG0=fHAtwuuQc4lLXSp~`H6sD_oXJ6Qh!pKV9t;pj)FBV*qFV?5`g<5FSGOyIHkUHTVNCIOi;im?R6ArSOt$?#Yfl9Cr+j2O>kD0RL2_j_a93~1B-+sSTP_98^or0hr3v^T3<8pd$0R~YzWw;&U|3L{zDp!asI!4XQZ{?5x1j1J_!r`(myP$4}`eoe&-BijFK_^iJ`QU6h6^D=U)+1o|p%C~Zpi}x@X|vQjTBE*%kD^v4%pgui(T&Q<yG=^blC70JN8D;&ZH#$kBHxd7r2vj!y)a-FSVywEZkPn-aU3GcjpN#kZ;{w`OJ-G64C4VfaY)q*pgXf68YOyFH{UBcv&r+e&Sk*G+VB3S5oc0VimW@3=t_>d+U(@=p=@P5{MfeOGHy6_E~BTl;u+LrkKn1h5o*pN!U}*8TmTtV5T1!3gz&iz$rt3m&Ai}LY}CIgSV;uf=Ag}RwI;aoG&u=@KQlU!{2euKW|?fB^FK*n`h9JR$GM<SLo-dDh}kZyBVbSdY*)i!00`8hAL@rw_$FewFHfNyN*Q^pm>IxGT#?VVz8cMjj%ak)3)k?7T=e}xKca{eN@_<$*TJO;BAhdqdG;ZdIDL>kXtjwX@QllLftr__<`^cpD7Jr}61mw5X4K>JpWDRez05qOIUuEO1ghFs_NvE3k!+Qs(I$JfR0$V@dh{XPsQZ+W+mfM6d&<RI33SGxgyB&Kd0KRL-h&lv%dc~>(TG$7qbAU>$bU>wMQU3>^=P9zU2F7FUuZ;h28kKv>5$5f_J&vqaOl8Q227hxKe<~a1<}t8`#}oDx7w2-O0xOF%rE>VyF|nrog4_w4R_}4u%zux)ok<f8eGGjAp)B8qwe_`P~Y1N++q?P(cCBrRs;Scz3gf5($2_d9K(}>(|~)GqSiwNo1TcKi(R7fnQE;c{SnT3BvPk~vxAtbd;8a|gg>Q)VDcIF4wcB<{G9D<pMGM471SM$yY-PE(s^!BOGDgh8NqfO*rBbN4Fl<6sCq}1{FW>Otm)atxZ9}?N<00m404zE+>*SkqW7wJz9cmRq(V>;cV{sX88cW1o%vE!{PtYa%EynH(cik@n@_S-;$BY0j^vLK<uQ;0S3H*>Z#l?5VLTjfu>hrh0~<3fO<B2}!4huI;}TydNs@SCNZ|3rO87FsuA)BYsin|OSdA5mz>0V-3mF@fV%d7;6?)=Nug_iCLMIxxC4qOp7=z#UXk#pu4)`1i#XV$Dykq-^qQN#~ijSa4(YRH_tgQu&auNH|wxyH!U42zWL5&SLK*<e|!~>y8ob5aU21e^0R_G}ChDXK~rrm-3n*a9gNZuHT_YGqM6Z<Y6%Wg3)d}SFGUPDuZcYKO~E2FoA1IWuD&nl#jz{s;NN4{osTrE!Agp27aya8EhczHeq+fYQ&wQEGOSDq3~JnNIPxl@v4I133rh`nN5lk~s{x?B-g7R#vZc$)vz;m_2VY2=3>lCUUDDctGEhG?Kn-4`*bbd-}~aWgZW$COgicqOajph)r(Fp)?YO-C=D)udWf=GzAI?WrE3@w$WuBl{KZ+c{J`d!UrE2Uqn1iW2RA>?qrc9T253d-?`-B`}gpypxJ8j<kytWnONsDGTD$Myjl(Vnk|7dO+-6*+HE<F$DcDeUj!u7#%VuL;+q}_L)KwUf8|~b16;lnvzRYN8Zv+4W7{&8<6K8wn-L$4$>U8270CmkPm7Y`DEd(9$2*-^oK>@lK^mN+65rZtlX6=BUr0C_{#<k-*$n0vN`n|u{oY1n+MS5iQ(z2*|OR0IOU5~{(LJFs+h0_Y^k8}X-2(N#n6`f1e~|^a?DQ=`wO55gBzTmz6WaB>f$M^IE`o71iHSAMC8IfdeLm1wI<i~oEc?2g+Cnz$2$rEAMtEQzlAFz|9rK_tWMRkzyq#0?3|%r&PJIFGjUmsoC{zU<Qp(3SyVA3DiEGr+lW{|lp3?l;nfU!8SfIqlF!*Dnezy!ZSWki;nmr;#3>F#pCJ*O*V{E!i@ZB9?QZff1%e7T5bRbby|f1vqSJ_DI?1?Wo*vy>+I4WCoJt55&<N|SV4b_o8FK%Looaz6l=d6Q+HB;RBOW1}{Ujcngu#(OPflmZCO~>F%^tpbqt2@Wuxxk~5^EK_qqoj##Jfxk0MBCjjN!y8p6>AKl4~Zs3misQ-Ok)|KRThTq9fWzI7_9w_+$%<?RGbuq~BdR$GB>1C_x+IJ@jP}1;qTb$|`tU8zv*JJy}hxuaAt9P4O4L?sJz=JlP(Sg5nu5sWSHaUI+*1k<%6J=r>lbwm#u|4XZ6CjMC9qU-SCz>3p*>P)O~?#Uri|$P^-!t7FWL{|5rp-C#>eD>L342X>Ryfqm0z;5z+!8Q|4wzJ2FPLdCfuyCw618&5`1sakOCVxX6XPz2GIYN9NM@{fLBcHcayV51s!muod=DGc`swm#T+D11DHGcwOz(MqgS!tp~NtgmR|W`JqiM^SMN8ASRK-EYsMh&^DK7LDz!n}nD$6NYII6}FKwSbzXV?fJ`V6fYsJA7Q_g9tnt-g8VLzp33(_faRh@3HJ%`Rfz_snZC)I!1Te#2)8cA_^g++kOY&HVHUoCTanYjes8k^^Iyj@%enSWSB!N>e9pW)Y)uGg*Mp6e2gkwCl7e&oQwe0@#79ED89P4i0ndv#;2MaqXwI`%Gc&P5w5;BgW&GFl7}%Ae3c1AExsydsD>#MHAcJ>FW!o>vloNUO%}Z<RK#$Qx9D#}k>-S#gNGd)@>>q4JVG3?y=Kwc8(H=kvVAp^ZAqMn_hp{Q)R=j&aWQ2+g6&uSVCIG=0wiER{Lj3@b&b8wH*PEFIDhu?PxgX+i6h`LegL8J+9hyPNG`dk0WpMGR+Kdm0YV>l)B$>4Ga-WeA<uQZv;l8QLj9{*Tjzf$kWZfRu1p17dSWoaG4{^k1Ohic`E4{6^`>#ZV1mD}npRX8u;}+y_Dgm0|kl<P-&G;IHrzmG)Oud-~)nCtD52A4v_s0sX^+(5@W#SB4*(W$lN^B-5w4|@}Hg6*IzV*Ks*MKFs9#CG6{ojJRP3fmQAGB_|*d5x!!PXTVYOu$69I<&+z-qf$UN#2U;B-UAb{)6~{f`Aa<yN8+MG_RlGk&;heX_#jhztUBj+YD*r0uv@C!)IM`E~?iTv-8KPFz$Dx;nbNaOB*D_C-XE-@-faWZ$Ouvj&{83WMpPrX&zyq^%95pt+not3OuqJ$Nw+5w@b*_V9m^?4?m3^}Gv8nX~uYiYP_y`xV|40}U@LvMLm|tEC=EK?C6o7!DcXyZ(<;{!k?xw%Ye&_FATh);o@mbB&9T1u9EgB$&m1gL@RSOEd>P@!~tTBE$`Cuywrv{622zH(f7p!D_uhkZ4Y=h31XJB04?&g4usxn;D(r><0`O#*xBSQA|2I@6|3bzuWER+SvGB42Tw-0|8X1ku~&YkISks?y0!tVHWnPHzyci(q+<plZa@K7a+N?azneR7;?lAwwHLQCCaF`6&4<bai)tbkXqq|rCtV!L#4j+;C`3y&f}Ktf!(`E6~(`!4_c>=t8A+qr!zPbNKICI$CD|*&l)#20}HAk?{L8p^+ENmmXf}YF*U6Qo)~dcfr*ti8`kyRDwHOHARqO3vOE2}5zJ{5+@=KtTzE~Z6s!`DTB6Gw&%xxaTSZKh$<fe500*3@pQFEY3?LLxa3VNGMOI8uvo{uG#zm5YoQ2>xsYyj?qMJ<)B3@xe_l5M$b{KVc)2c2Q<XeENxu;P>e^NH}4;H(WR=aFDh)4wpwteQJK9Y*>kRO^ICr8_$7p1!&c6ynTl!sk=03-y1;<}mpR8LQz(qMTs@&hxE3%axxo`v;1K;$&m@G|Nh2|N~{7)ejo4}`oYg^fu?^9rxpGNv{gnB42Iy1y&^>3tesyGYrhR?g!y&k&FJaOH26KDmEA_|)zrpbFtmg2&$=PX1{8d;qCZM6G)zg|ZDmSyyD^p35k2x-B75w_P$mGV*p1SV4czi&eo!RFK)&87E4o9Gy|MjWlPCdsf{Yn~cE~Np(6iK4&2#AB9oC2;!5AOdb!DVEl+5R-#aJ-1jWDj8XVFIO6UF9`pB6V(atoLjkPT1pEo-%OV*#glpmj&5t;Jaexp`Gr(wwvkqP~8CG63$CLdq;Z$ovpiZXrt5w_LbO@rpu3$tmFyW6}^IV$J?`$@IKwR{BEF{)Er&)lwXO-^bB{>zcSa4|ig#E@rf1O;bUT_8O>-atTb4?*K#xKEy?<<~m7)LJ&4bbe!y6R<LUsE@m+*1<^G3PFi_|B8|6y2*cIjLYstCP`lt@dpXFHTN#E`#=pn&Gu@8wZB;9!--Ai}%W`6c9Wy=#^sxJGvSVlFM`kmUDGb0#0?wp7mm9@i8f2r_)bW&~e6YuvmW3eJ#s`E)w}e4@iaN-;;rC@XYtP2<V3xTQ<=lp@`F79u#2f`fTLDFJA<wH8midqK|~L<Q*qeuo>GL^;Y7ZAa0;FuI2MEO|5kq6Rp`CULQq!Bt$U(lYs{Ul<cq5fud(<URdRP=m)?z+G`>JgqdYbDaVwIF$&FY!pg&x{8_%dR7hG-gCXM#>4uvxsVbl)_WuWDCF~zYS(LS-i%5PMHvjRqbX9Po(eU^RKGRFh!DBacISCZM)+E^X#7;f-?;>kYJh5{pOqDuLCI%a2c;@k~<gGVq`mu`g1seF3E<cmYxu~)s{({nS5=B7VC>7;uG#fMCJTYxNQ1tL~1M9HlDE{aA<zYw{E=<*~J<ccz3vKNjJF5V`$ty!;ePrJKaOzZPr@@1o!*(HSW@}{UZil$V&2P9@P*f}2^>_pjWsi*b6)5US$R$*uAi?U<?FH6r2mMvF3DM;T(na<WCnMA?I+CD!r*;(lH_r+MlyvJ6A4iU`=6+4H1#qRvK~EGgoJk-|=y#GYAJz*;j$%b!CR7qGIgkuippOT%uN>4A2l1Q(AP$bR@S#`pF!`QMHj^LI9ZgmW97-bhBZ^0DiISK@N~(MI5q+Sclm$wR*l;eh(`Yy@z)c)1e<7N#n`!)sZs{%P5uUC!eJ53SL8dZD`Ep{By6iFmB+eJ^5svw%Vl-~#F*5xsA@$V8c7mMkh2$wS3Zw?gTpnMg=8W5H+>78}5||1?G(ROWiY2xJDzb073ISsLwFeT8fKOhlv@>A7%w5`G2T?$cZm`}%v=WZ@LU4JOknp54-i5W`xcFcD_RaPO<taym*>YV^CzCBy7~I#$!}lW<^7Mm%<bEaFV|WVc)`;#9Ed?>13Sjq@+0)V~CVA)1<6mq)3hA^{2|bc-AP+g&npu=izaY;@xu@k~bvTMka;-E)Kx&-PwuuL3Iq;d-rol4?*N5;0NEm(O15+dyHlIh7qpZA8kLy4n<qluPD(7L*<{t2t0dC}2%Dh2~rcs&+CVd=m*z9--QuxSHbfdU(0H97q0<@@??t<q52c0I0fEwU*D5h$RjS|g0l1OQWiYm#*HGaSx#XK1ZFHK;(3Hjw2Vf{4heU33s%`u&`tdYrp%J|A8G*3!tI321i=#7v2;E)CZJc!GEA_&CGiM$_gPIXeJWWk|SpWV@IaK7joVfZ%l75r~7;c=&<zk;cGUI5h-SZpcsho>g|TV*-n>U$2{bf3D925JPgSTW|^Q}eZgX6T^td8d70KK2{snNi1!2jWz`XcgW0FT|24rq$@k+d7|*K$g^Sx7Dh33Ab07qH8Lph)_=nVdOt0M9Ga6?pBzpyceC8Seb-J<rjBKH&}S4nY;sN;tI=on!}zZZy*L;*!4>i0$6oBYNV>=oOWI+clB%pbURaA*fyf5`f)6Xx#I)dM?<r)0QG9rNoh&&d9m2L&~dbufPu`<6>~2!((Gp$jEy<SD4%Wc?ANe)j0DnGAWRUD3;f2U=gnIvV6<Q7YQ9}=S@C_&q(S;=N4>8S!@WKuOc(ORa#&Y(NHk992yS-OZua+!unSgLa*S^8nx)T)E?JVta^vdzA+;jpugqb7w<=IigELaG3{pX&TtJS#%sW_?p-uRVg@5-TPt1xPSt#soKzNLSaB`R9`5i9#cMv9>A7u<@dv5(WQ>@)R=aaOstQCJ|G8p-X{o~(w@yaaxAEsy!Zq?>vRTujHCyn`SY*i{@dq>{nrd9l`DVXe&SfWV5fZTGP7qmF91xrf4|DvT$c9q~MJ>`Onb9G?!l-mPi!=$5w3TR9;ZkjS!&v#lvmsda7$x{H5x~mNu;Nn)dOKED%WM4LvE_wNN@!A<30R4F1i)#~&BIuf#UQp_2?T$I51{tKJ5)u#1g5siK?`Tb=?L;R=!*`2J7G3a%a#BKQ5vHZ}L|)&kYY;GouVc6H38h{2^i%>fm+N2Uz4yU~uTAVbWLkG9KQbnDu4I;Rp8dXH89NOigsk`vh-=BCZtN)qX>{8MH@pdyj3LL*@p5irb0rlhd(NEleW>pi5%fSN)S>A7p**ZPr}ofR{BceX`l1)tFN=BMZAs+2;C5oET7gl0RJ0dCdKb?WN@y|N==d&o<_q@no1{WG`EUeIAF*(2^_E+?!~CbQTYNVOdffwSZCvPs5$`h*GpyYWp+sDz;9Umg4hUDhEmeB1yijDj5gY266=1xGEYWP<fHO%U0&d$t*4n@qa~+h!6LZ+nd#o%d1WZ4nOe!(03vt8?Xt@hFJAI%0wC@>{s(6CaK*|T9IG_D=hi-MjlGLHafXlVjYQ3#ivOc?`{kHx+Y0><m2jhx#+cVpxJwgwoVt>r6!B)Mhf0)`QZ3xdTF?7r>bbsasAW+y^+$?gJtq>aGA>2KhSt-q4CqivYVOjj9aO13OF`Edum$Dx)mjHH(0!HD;6b{EZUpSb9(H^vuZWJ}Hm?mnwPG>EkyjgZ=qI>xH7-P)W%2kyT4o3Vjn|&drjJOda^9bRXk^;jQrZa_|*C^YGSAZ}aRUa(=9VkI!2=4&<fdK;7xZ$PDKg-2pUm&F%P1hWq*V`_uZW_$IS^Kgpx!}I21h)<XhUOEVkRp*OWIYIDB6LeNt!b(W|5#0R5A{~MbKrX+CI?=3=30>~cuGSiggQ7OuFEt;-H_}c<y6M3YjspzSZb2T(fsHqFsU;-v$CC~SUso-NFzsqG)wjF2E{<@q1VI7s{3!g3BG6xappLug@v*?ccL8}eI4P!)hd$FWh!8$U}%;<mtokpSDbYtzu*0fr7rhD6?KAf1IN0D9}f8fnpzi~>IPXv<ff!&>>=1Jb-EuV)f3G)#JYCLRHy4r3`Dg*BI%FKFpJ-CrThQjx%(idNe4L&E-sD^Zlw93lGe&8@s)9LOr^#EH2DQ!WH5wKVNfV7hZ?MMVZR4XSNnT)4}RD2z#{bI#=J`|Bl{t3A+<B-t|AXaCYUiVeO-R`fXt9xbHjeqHto>}DLxLg)`Y_YMDOJApn`{^$?$)C(?*umb1c9yr&bCK3FzdoFVesuA{@we5!Tik%eCq&8sO5DYhCn3^=HQJG*sy#nSEGtER#Q1=!}JWIL;}Q30Oc8C<bZq2!q9yFxHj#!DuxRG%_nH%u`be1yrN0*Lbc%CToZ5@ES1``V)WVKfwcId|~Q*9e@F{pBqO&0sQmWaju_Lykk_}aNol#I*u~*x&0#5U_CTC|0oHpAvrp?3?t&$AeyrGTj-qLb;$mjNRRAuR6oi4BAMT0Chi@gt0z*74Q4KsCMFNr7$E1&Mt9qSAfNQcQl-u*u&EhKI{USqIH?J&dR1N+#2QGkC>D4bvpk?g69io^M3Yu@uN+0xgh~Hw@a;0eX<d$#8f;nQAWeI9I`=cFY4Nr>tg4FQMn%k(hC#jh=^kiHJ3cJc>1iHcV_cw7#>k|l*A^7JXggn<<&Xx10aZ8oS|YOof+`9J(@V*;fe#ilR8*y*bGfA2yjYLXWCrr60A_)p<Y+M~SRdV<f!-Q}w_9uISl*gkkB_=*a<CS8M0%>o5ss+{$r%_Z2!4!7Sq2#ATtU?zX8@(#AhC`XLU)R_LEJ|;xD>=o4FWSsti&{~Y|18k)1tG2*rcTE99P7tZPSVje{YvX09fp+*E&0_cK0#3#EPh80!_?=CN@N>&6r%2qjTQ@r^1xoKBtVtvX4BzqZs(^H@x~5g&^u3Ms36DWOTG0AzZmgGQ->0f6$y<<6#Au5p3@To#r9iPp3e5@e9JaAY_SyfTfU#q+K<sKjrLzsiY6vu1I}a2*c1Su-Wy*L^1v{Q{2ijFe?)anhE?S7!#Ew2u#TB*181p(@LU;YTqf7Q>j;7n&*flB@lkjz&YHuf1>KP(qCfFlFD~sSLi{9*$;+QD)Qxb80krGg$1|fCa>eKqL|Hl8PLZA$khNb#PYXRTXu$mxNyLCzccP^2CvMMjiVzPatp;0hn&0!Woc<HK{x|aR`18b>I}xv13{)@{$*SkF>k4c{E9TVUjwtKQ)Xu{EytT+R&#e^F+o7^l6Ly|57ASjIwh}fcnNo>vLa?Gv9@p&(LeznKe_)Ro25wGhhRogVlzbHnaLA7u;>L6G~b(S@8Or9fm96Q<K{DM@Hj7B<}h+FaUvmXn$<IUdW|wq8I>Vrs*FSnFj9N@DkF^e{5Ch2*paZO_EtT1;joWRgn{A0t5SEsqvR|XzMd$>oYk|t*p_^zQ4t5o?V0*n3m5cT3p-lzMA<?P8T-S0>MQvluxz%FNp3CocGla9cMR|Dmu)%*cZCs}owXK44HX}O$FK&_Y1b><w3JZD@IRv~s-Y4WOh0IQW(Tn-St9-$7HOyPRN?(dvkU`@AOC|m+Z2GuX&0Cl07#CF)ckK8cI)0hvu!peV1AJ}4lMSJQ^jy)=S~ByHdZO%JfHcZhu!+PQ2pG78rB#TEXZLP^@e&TMKE@B8JEY9MF@<d^A%jr*(zvH=bSx2(!h8_o|zXmfg$W27k3dsg-9N8ReptlC)rfBMe>#iOu3co*MP6Oi%zB(ljzJjG!o2DaICn0Q@Xr;?eso)e{J^Qkn>G*qx>aslRip_&%h$q*)Yl1*;IyEu6c-VxeK7!v3kZYi~R??7rG?;sAizLBLlZAeaQpzhL)PnX!C&#lp7xE+17%EI$#wHa|}S29>lx4Q#af6w<>(|i7R=Fr;<=$)KITIR`A++j!~?PtT__u*)d$c%3#evi*T5Lj+-eh>w_f}Gn8^RCGdsq57c7}fU>(s2*&_7NhxciU>>s)`fv?`uw7FfEy2T>Af-b^CeU_Y^J7EU$YaKutx>&^wg+MlXJbgoh{%x*Q}jG@cC_jJDM&k+tDGWc4A<^`kb2^ZnguIge;ufYq*hzAnc(w4i>tGR@1ptl9g_sIl6?^QSQ<OD#7bg0KgKr}3D%xW!#;V)L*_G^()2XYqjoY|6uOWZt-PS$!~?yAVEH|SHG&U)son0CV_#(gkTlhim^=x>r%PZqy^Ns*T7IN5Tj0U9Ie8#N#m2EaiaFAj#LxEOTLXmsBMW@Gq2CC<&WbUCHd4G=@D;%fj!uWVveW2Zy6hi?%J_H#2<<Fgh{K`ZS%*PNv&<WOtERc0V;6T3w;u^OUv@q?#r|JZIO2!UAQHwC);3swfc4cKX)3W(Cpx)=1#tM@{WZ=qNcn44uC0PVXk;0IKS)3AWN6Df+9}+VN@R{oHK=ArCjLh58IVCYG^S*HT%h{fM;{ORa}-D;_n*nEluKxB^tqEa%h4HE)WnY&DvspUETN_2V)gWUSs-$}EE?_@^pxGY%6TqU_asN5EJi9CHRCn~4nHePoQ;P9AER)aS*{QYg;?9US?CH@!6`B!O1fU<(yj<d8G90Eh2{EYgW23GFiz}q;#z~o;BxpMUZ>GEgDva0Sx6+{0OMP95qhOPC=)u2fbaiy95$zopon57lrJ8|s0;0*0#dznUs`QxGP;5dxG>Z1Pvi-&Xsw?pW6%x;=&0serh=r_yESW6$liV^EI#R}gfk{M5ioDy`lZ<(p35>bpwdN`4iv-ETzbvBULZ7!<q1p0;%GC0STbFWLYJsh?1Q1>nRzlGd=yh}I7{dWn7<s2W)@aub5q0`&xMQ`SsLcc1B@!H7M8)A_@_UKE)H^FpkSj>1$$9gux-GuR`L{XCZK*5mZx2Pl^rk$H8!Q|#h~!GiI@?|&8TyfcT%LR35dH+x~3sDWyPp3Ll0{KJOZkRrWR2={b?(SiK$N~D7PBVwZpz=O_lzTEY<QNb6#(|7ErtT*5CYu=LWJKsH%3bXqqvC$U{LIE2aHqA%lVmiK6*&0=V3z+YF>|-8b9j?_tT^Pqspg7?hKXMqX3SB!!l<87BsMp1tK1BZ@KFDiGy-UCNdeoDap`G>xy)h=e{&-_ab9==DgRpy)?oz7((nJ)s{gLBarv0xh>X>te=)>U-o1IiPN_cwTu}>5F)9K}5PEF}e9jrM#{jEWtB8-J!9fp?K6wRDR-r)DdZ)_#(fLD?)Ko6OzYp_iCNEfOMMEB*zKWPBhe^0CCWbH^+gFV)ArG3JbXn5MVqxSrsm_O;>cneXQXshQN%1Rrw2KBzf_P0A(&<6P-2Uxn7>{HpYK#dn>F~<d@ms2iMMidF)$To0iRHVnmyC9$b1S@04mOFITY%(jOJ#RFvVK9gJ1Idg(*tKWkF<U=u*8ES8_PfcZyt;m%K{8C0~4JUw1x-3Jr{z(cBLk5n1uMA44?8p{OR{a0_Erz3nOFmf8RPOl1vE0!_}cYkw4%Ym74Dto6>hsUiJ;kKN_Ekr?OP^35(nZ*(%#{6`YN~lTL1f16g+{myu6wV<?f9A8jSx3vr6oZ6Tg>`i*ItlVT+F_(FOp~ZhKaz8RV-=H0x%FI>lnp-B2LCTW+}iX+{uTk3f6J#Mi?Vd*Z+_=nYWmLTfV;GTJ>2wQC)G$_yv{y6BNTKcFDfdYLs#eyI^dvho!GR2zLt%3D~{@2i2VxUx$Z!G#Iz-CQM;tFc5lB6h_z^}LG?R?ZLPBO6VwI*VoQf%B7E#q&o&NYbjlDo2V$7FufwYcSuIh2I&y)j<!|wlsHpyUXOxo)8sg>H=9kB!HZp(2Rps?yy}=LN)E9*`1agL9z>OP7kBNDnfxt%i5pA6eVm?2@q$@CI3#5qv7VeH9&>lCGi2`0Ebjex*S#2uTEkY~%mIQn!f-fGRCmv7%hX8{BjR4)Fu0q?%KXE7W$<8kKshpG&41VEAlJsU_;Bh}9O%7+Xam}mT8a6i`P^T$5kW)mFc1g0<<l3U~F^=PQjjEsB+)G2wVxa|_+;{)`0xdcC*8cS{=kx6MT@(q^QchE+T!QYErvrW!MN!P}Sp4)L;pto}4sN0#{;O0tM1PJ%o*ivo0g;F0Veu|vd3a}uJZyu<Sh`5(9Z8ZT_Z?3G`m}D3VfkiZd?y000qS$6n0^k1kHH78t@x?#zPEek_VKQH{%_N4TZ3P%fBJT-)$z4|L;RrI8h&Wo-et?eW)O5RxLj#<fPT9;WKf&O804$B+RR|Z7@Te2Cia3mYeY@=0%x;#)4NXNO&5pnyFS)noP)gzy}1dTVYYcYGt6v(1I%V4&9<Z{x&edj89B>Q2__*6CP8}|mHh&u_E~HbqYtGxF{+Vh4${hnZydKhl@M5!rHS&rSE2oKg=Uw@qLUWJT?LQayTp~sSOoy^Ia8>Y%WtET=&uCMb1w5SUZzohMXH$Qy~t-T63svd5Si9$!&0cy3W_W%@Zw6MBoI_z{(aV<t%Y5${%IQ4Oh>Bey`t^Y8Pqw1>HC48wKfF7oUg_dhoGfeN_VY!XmhQ3)jDFs-=$jDus*$D)w<@JL;7FNpw;@TpRO{{&6F<jy363dD}7HNh&Ilg{#^B(PD@`<N}tVzB@%`AymRZmoD|v(?dhpNcSufTlErUU&%mSz=O4}sg7gQQrE?=8A9zcu0u$B6^{AE99ZJ#bP)14pa2#pg5a5_JLP5#|?>bBQBW<AiZAPg9V#@rxoIklEuBsl1`h+qthw6a10+aj-MJc_uap0K^7Cd5TYg`o)RAORCD<LN5Wg;vRBwn-2j6Aew(p~F=%1vrLiw7D*Wu<zfx4HAyQ-#Gu%d5%zFr_?4sqjwm{pJ}BBO$MyC}T?zJwc;oJ((X#t{Fki%TgcF8<b&j%k-=v`O5opwO5uwxH0gGyG?_%aiH=D#^~t{G~qG5&0RJlA=At`M0HV*B=)t`J4{c9hjH)GTShhYl(jj9ZVG%U{}<ay6-oD@JxP7#j`Pe9_Y7K5OHHdWFt3u9c;~siTVs`U3agckE(w>oI<!OGGf%W<hMYxBy73<ohuq=YAK!>(bC$7U98k)0E1CB-lZ18ImspI`pZgY)VbaZ-w=NLyl)otsRwhvzK8%=%z`*E=PgFAbKS^?yT9reec7<9k&7s%^u683OCXYmdq9a))oETqsGswrO%=PZ37{zO@PRyh5Nn!k9Wc3|rLdnDIy)&(#vkx<t?QVxJ+ic1@_K~>{JVIlmXD=EKu<CTZx(y{@HT<{)`xRnKE4Gn`wohqJ3^0lsL{;jbK(~T7Hz@)zy7upjDP01?sL~DUrM-ct#dx;-uy|<#e31AAOH*tyAB8UP2qyRluE9X$V7muP27M;38m%(<1|aY?+7;ad4tZex1lR(rfCve2jJp^t);j9olWHy#(`Mj#g>wZbq7s#6^XK$B2N%H19}R(16D)3&gc#RQp+q!!)COPjNEcE}OZi=^3wo&k{@W@{5{N-yBCqS3U0@L9=Wyha#+v-Pm^Tj6lqGY~-H=c~43c4UfjMZGZKT+Fxq$dupu;`zO07W$drT<=`DaV`3R`U}I3~t}@vYRFCxDjcw)gX->O8tE;Z}T#;dNqARUD@}UwSrqxUcCG*hr_1Y5I$|O)~HQ6v0<bNYS{D_M<P|K46sKWLXbz5Fw#+<`vzRI(N8))Oz6uZk+f}PtO+(Ebv%357Bm{UT22xe%6$7V_SM9%KIM+b-3VQ<EhJ0-ksXRZAv8(F<iIltum5X370PJpEVGpW)6I1aH>aK^+kt(A%<2rswTz%)pF~lxX-LGMc;-Dh9B3{&m`YQi0#bMFcQ_R37wPXt@;|QPVEivjBZL^ZRb$fmf#VykhpfkrTEZB-Z<zUO%5$-k*^bk|Fwv~1!b8L4ZarQ7bfys1<!kYmHgKRZp||<Oruk9P1#nMSTe)A&rqrlq<%eY>*2pYq34i;NDq3F$pw#n*K)u^>e2SL|Il3QFU;#Crv;9RX=jGXUcaWm`+)yWG1f-JP{r03;_A$dcM*)7xJ7DR0n0R`l_J1+43*;wS6fGUhgLY<9a8q?5Tv0ob!}_D$aFUwW<p9IP%;(u1Y00DOKw7d@F;R$ItdKOO$O)AXG-I^#kg%HrLDFm8a1$3NM<^OL3%)t@Em(ahT=vbalOh)Jp2q_T&&VX4M<!)`eO3D(i1Jl4htZHVNA(Y{^zd6g1~B4F@sc#w^J6bSg&+-FUe5-OLU_?<WS|<@f8-Y1?}cgw0onWidf;eM2(noq2;`bqVvKySv)*VgOcr4=a3q>oICwuhvS+Hv)Brbj&4Dqbwjmca)cw<Mae>~2y<G&1Dq$g6`C3zOA%pMzG`@Oqx^_d!<#Q%Y=H<#Xe{aP<G8Y2d6p3tL;HpIXd8D`kXy_$uN}V%V;Qt7Efe|=xs@(>P-UZ7t@TYSa<xgf8mWe_xhpxfVsn`n*F3>ELr9q>wkmppz`98eK3lfl9QA0AF7B5`A;B5HUN30FD*!c~BUP2dqeNlUFjzfe-e&b}d4i|}%$lB?5o@_tAQj@6R(-|<=@L$R8x(hhlKI3M@b^zr`AT-Ah@CZt625g;#Zp<mOn3P4ElM=*h=CDcOyJ}Sui8KCKYwZelJ!y$div|!eR;XVoSjpsIHkKmiR2t8)I`7tks}Lef%=wY3PX5R$Xm0{6XN_;PMvsW@%h8tyDQz=X4nCL_dMXD=Mjy%HY)5g3ogm$p~evjr~+{v_Nvlmp`g>Ye;)0(W;E=VmO)*!`P3<$+LE5y!VokJVo`-Of}WK7(XUb^l?sK#FYp!yujNf9?|8hO^%z(g^@BQTlg7)x=!)!^zmJEiBJ*y`C+YZQ85mcQ9>#m=K14a0w3K%e%k#8h=L$Hcq4-rhH|h0m1NIak0?rF83B<3z!pQ3oM^j>l(muht&p#RS6Z?G46ZuYr{&d0t!U-NTK39#S3fZgYnX+tJtzwAmBLiPuN@iN-yq`f)7<p=!0oI~Cj<#lEdc@!cBp1L^ot8Ew^Yz1Pfuy~|)0V<q%Q{-KM~DeAEdotkaeyF^W}e#;9lVuN1mfBWtBE9At1>1pZGd2ed;A=S^qVywjDA8B%i-16{3N#9#1IieY)IoN>PW3n)pVT0-BMZ#1`ZGw5c8vzwmy3bvD6=QP%D{EVYHRVEQIcp2(P74R^s^k%es`_x1OeTIvJKL+Sx~L*sB1J<ng2XE+rCAegRO(_6V2Ol`E$9<*&NnDC6_pGi2lJ+0}v{g{<04EKVv)CH6DE`MbDpu1bF1ZJ2~V9|?==Z7&nZ!sr)x^N`R<y}9XLdpz(0{T$wTxYxz)p-x#rHoaGa+}$$_T^S?_1%{=#?ML@f9CrQhG_{f~XQ3T%7&Erq{Rpsp6ESFnYBDg4({IqyL0DEISV>~KO7T5-V4);&T2=745QKHaR|}p@8Y=6SSIFit5G$LEHQU)x$xqslznaSUOoHNzNbME3gNu0;=klc+FE13U^UYn}@iy{#1^xg>Xr+Ncv>qXuVQY>0c_{E74X_}@2(JB~Sln{wsHN!ZF5_*O6|Lflmke8at2p7Qogj+b$C$Z&R=!y{swQVktAkjROR*M>5A54Hy1LZ4h@e}w*U#nvRND?fQ*glf$m0N8m3x7~MCvNJdzs3Na2+cCb<?#gz!@2q^4y6^`R&tBS)OIk+TgVjv`)NzvP4n0N(c1Wo>2awrZ1$gFWs<2)eEqQkO7n$Wwk(<*fRaE2(->nom;Qk90S6m`gxTmO+57tXVSNg%s}2TQEFgn%HFnLcd{ZC4Hq@sDcZ)Ir7R}%*xz~KGb9<R=vL7D=Dtb)P)Ph}gl0Hlw|djevR1z{yn_(0dB({z`{9=*Ae}aBvXiXOh6@R5-%Bm1Q3Z!%dIT{U&gmUci2BWjgzQi6%H!K*aO+Hmad>z)dqZ9>d%qm6(Ja<ASOGY^ZuJW{-&uGXyKw}3{=d3I8=0m}mM3#iE!9!bAf^{B3~MT3;5G8v07lUkd@Xy`0xZnr)#Kz=?cM_v*SL>db1J3}rN$#--+Ju7PJwsp<l{iu(UB;}B}tYb*-J!~5t1&s_aJu4J95&65KaU>mn5N%b9n(I`@IuNR;)FOkzX$uXQO!KC1d4})rvO{_HlTUd6%zyXnA5B+C*&Vd4r~)8riH}RM4<5t?UxT^7jw<t#5GC$QyWy!YEP-8{$Ew0<i~p4ie1Di|+!H!T(y0l7nG)6;n~(k&Anm>pqK37nE}au8r}Ei_bK0vuZ4J^a?L|UB3A)_7y8ma>kVSGu6>CjEIoLYm$MM{VD^w^UL;NFLF3=IGEpH>*vKzb76jGUGbnE%%Ijay4Msk!)tWAYKiJ9Nn3;i0ex7IlW^BAysYQP3l@0H_%-IN%mzy<KF&rA&Q;WiNUYchgMv>UGC^~s+reSAt`qJqv|1P`aD&xxjjEcYF&ax%jj)R3-DaCF!SO{=V`0i?qbToFke|Pm&JwQ)Xe%e|_&kQ3s4vkM9VE>KD{O`wV@+RJHaV%(F)Nod=Yu;N`|9D@#wB)ad(;4LRJ;(9TwwG_{FvBoyq=c=W9u_6fDd&INE@Z*B>;!Q#VBoC83MP_sp946L04RJ$SV5?0K-)e7-RXdVEYuzQBDS2XLCX4p-6LLi_C^7W{)9hnxL|Uhk*+d@8*!_#ABN=)nr#2LhuN~vNKcy%TzJH$X)XT8nN<bDM`fN&nVaT_`gY*y4i;174p1AD+<<40GLI`!~r@WV`dFX2D))H#nMtdv*h>#f&eF5-zAwwoi^{sdBB|!4k$=rKLJCyZkmJ@C}mcnIGX^Go1auEqbLWeydfQ-l0_a~;??BR0};^tmS2yk1ozTJc(dfA>1WswLBQiOovh!X!N)unF#TzCQAi2jERYpIVV~7B?RWX7RHYDe<1Mi5kVL8l_hS{@y-#%$d%8^iB#iQ<u7z4LvhSrIPUNc`b(6q-dGP3013B+%W{S6pq`{D(*cGzDQUUbZ+AkGUGy_r){hQKxTAnjkx*|2B0B;Q!3Ulc~JI<hbB;`om_3C*AJRC-brISjBtOtTs!zCQCm%(s(8wW|VsWO^P|7c(OZus6Zg+w8DLKD@UMyNKqpkGd96S*0XGufoLSUk>+#xOB1{&LFz<YKS?V;Ur+Sq*Bij@V?>rYZ?9MWGuGhEC8pTwk_WN>jKvQ_oQ9#{F?t%p2j=41qmTN*$<@Xv<KwyXl<~MS*=-1p;aoI<dKOw|>P!6=iP=?rJE@sAR;|$#B%J%N$!;;#HvVBOFo?PqZy^SCSGpzBZg@B<x6&cqPhZ<h!qy>ubv%-&1Ezp%Ckkuj+sMpO{*s?{)ETH`Kf8by8H|t+LjLEsxE$swmuLy`$K*80PLUOT$>!wBAow;(o+?o&Y#e;i>0(;TW>Ip2^}dh&slWS$l4^T|0jp&`RUKk?4GE#pxat6_`F!l(Gt6oPCOCk>rg9zLl|{iXS)4*Jq_d+}VvLgi8jn*gR!4=Nesrl>wK6A7*wCV>=<qv_P)VE()5d;aTG?`=GSOe3lFRfK&b$9nh&mCOI>9geS=e+{^&V)nphQfJ+L)0RS-E+eHKo)_OSb=p&^}DWybeH<$qi0*L{B0eAs+tQ4z1W1`JwzE^pp?j+De+mUb;XNd{_g+awnOlH)csxxLxN#`MTrb~+9R-bb1;#quXggfGv<MJwKNvH0QQnta3#7IdH#wO+o%h+gXupragqWD=a6+Npb;}k;61c@&uDN6V0W-UiwH7zQ|T~OEzU!WjssjCeM>p3|g-^n9M-7tMTL?u%(61#$PK7yaU!pe+RG@_xD;`mm=aK_}$wPMWdATlVV!-FmJCs74C7RBliEpF1tnn{*^e`H@do>V4JXUI44M->Nvx+(LBF+>I$I}+*iF?>8fmGIFN^l**LF+q%w@>KZ5fB}StMB{--5P*W{>|<$I!L#Hz%cv<U)i*w=u|)DZhnCm)J`Ksr<MWD|ZhFQ<Es9K{s;cBvH6bnjK@$}--H6BxLJ}*9*C3Ga_-9p;3=GQP;J^nv=nWJoib*h&9VnpS3fw@DAOy!tvbnISsGIac)qk4Hv7g<plu8}Knbt>hbPDIS^m__VoW|8iD7a~-eD5Jn4;d4yPC|A_xb5c_f~-j=Bn?h!n`pi700XYKh%^T;Q863ma9aD@)NzMm%8NBp=P)W^Y}ieCc8Fr~4MY=d>o5N(^OQC<6{OM25=$b=!rk4x<6w+OkYGRDf+@!uHDwqcb7fyTnY8fKMeC=>#(4<PxghC6cKXU$Vp|tUs3DCrgi#ZvDEcVn=DJ7=%ce|GO52e<i|C6KpGygaX6M?MqRaf@mmhgVFC|Os#+}BM`O}Fay(M$fST@x^hNz{QtC~-`C2Ur@)qMD}AM-3E0>@JsijuV<Ln~3`EBE+q(anZV6ro2+g<J$~KCvyQnX70sc8fCAAS(p0fxv(QE+q$y2+#$Z0A)gq39^`?Q{v?#=R-b`xvH<r_ViOW8xU@Pg*|&G)A8ybii$oa@>Zb>6EW4OE*7TKAqp|6>2;!_5+(XpxTx|yCwt`QI5_-45<<d6l+Z%o>{Bb3=-!jMU#+lRU3QWk<dcwIeHz0^!^d#*DU0=TNLNLR8)eW*!mmcS`eY_^j2dqql?M?`j!-Wn6E5qKnQ7eX$5U2LQCcdhEE%EAhE#maDPt1baTwCD_?vm@5_L>hhxCvQ$KMPRRU0?Nogs<T2vjGQ@3LfuROe?P;osSqExlqGin`Eqa>biD(M*4q%$S+RWF9-pOM6xEBqVGPw<!^yLVk16VU<Gp*%$AwHmP{3Gc{~olc|`lO|p)wI#<zWQS*?j5i+&Xv=kDjbR)y+E6NSEZi>40OUcwaL_?yorJ{#M>UCj)&`I{FFcM~jk&+W7vWj<~X(5(;N@{h=PwcRz5hW54-EL74#kiNEzY`p_sKmk+H`z%(v%Z?=4o7VpPDb>I&RY~?N2)H7)%``ygzrqntdZ-b6Dw9%yUqGzwjEYZvy60f1dYW~mbF!cpiaqWQKw+kB@|0thAJo?lCks6kYm=Ik!mL~6c%GK*6i|=zxK0|x|9e}IH4GthDf~#L!qEB>JKLg#c%O#Fcp_5p68I4n_57RcNI1MS)JCbwi>C4tYk`DZ<d>`D0ac`MANC4aC{+>k;VrJekju*YcKPx%oR7LWVWcP(V-ZIjJ~RS#!5|0J7n$k{pZ^fqKT-HySX^Qn6WHqufOV7?4(D+q>wpjq}ud$+ib^TNL%33_?+pO#ndy$ok%AA%b!`8wWZdR9aLg#SbV%B=EFwso3s(5r;;;PRi$ysB6CMG``e2=tP_VUi%#4Bl9{z(=(DlM7r(`PW-M~3wTH+LBK2ikIAJw75t1@Wf63%U7ZqnSkCfw~D1II+zcik`Ptk)YpHVEYiN~>WMIsvU2+oWw&KB)|Ocb{WM=6h?<wcJbEeq+hafq#oV=m%*hBdSMTxyLZ<p1S@l!%%88Bv%@WmSws8&ZQ1c}fNfs-l_5sN&g3rfiQh6%!?!*F1?#C}K928X8#<D^DkFr1SJE#>==Re3!__%?N)AsV$uiSA5+8ib<%%3vMpHvjF3T0Spp}Lh+C&Dz3RXlw%E2O3LKpcoYtg;(CyTAOZql06+i*Lqq_8AOLbOFhL=DVEdW?9qT#9b+)RxfANo5kxmVtAaj8;o}38|ESyy3PQas4ixtbg_3HYVr#r0*6!)VRKLgSeppaG!z^UtMCbr{n<q?#<8<Bfc{RF0w3kUOyX)+l=1~*|EIS+7ON+Crjyn<xQT*-r=sLc|~<Ejdx0qmxw=K<%k2n*++%CO+uMS=jyU3qtAuC;{*^ZLXnjIUY#|NXdWWL<jNjQvMIYd-a;r}a<titosjb<+}#6ZNR2cTi@9d6=Ud^<W3Ly#ZRPERXtQr+7bkQ$FLHqHCqst#1MWv&6Bv%|W=Bn;KAoq=F&*e$o!PJYvn3GUpU0pehF$e_pivIr8eUAu+C%C_wnXO|-T$lmT*{%gBwWlQmrOWDM(IFc0csT~vGtrJ<8W00J@^1iQO^?_i>*O}5Datkftho)(TxhaOeze|fT02B;)`Qb38F&1f!;8W!68w>?0`l~vTP2z&kCDQaeNa-kY)y_{95*V0E%*oUfYz$^qq79&-SmOAtwtcuK4h8rfynN7zmo|)Sst>)zpA#;HCZ+XmY?ziS!%K<@mfG(d}V+AiH%hAUeLzkCU<1vC#=tj6kPX9$*2oW}B5H>V*b{KaV+PK-uIc@M#QA{@21<xllYn29kO*bPn=3ZWzRCCKLa68Ex{6b>+_GJIeI$gBhkok<A;xd|23EyW!4!9J8(wg>1R7davQjEuU?o%&^M9&9+8u7sSt+QKc0J#l?as^-bjRC9SI5PV?;Yxyg;xsdJO#9$5PB0^2G@7T<J`CvPYilKsTX+BUYMQCXzynFa2=kh}SLplUbA(p{J-h4FGX>;?t*eQbdI4a4N>IGxs`{CCuB*rZdjkoGWhc@6->dPXqUT15Lm-1wl(d(>8QI-s_&yEqeQAUoq%DHsr@PagtKFWQKuAUwfDJIT%X@2W%9M81wA=m5aSl)k02p>HNANg57~f^s*JW+M`xr^>JRlQ~eV>ZQ6sRKr>^{%`Q9k{@TaWsc4&&HsC}frWe6%4=j4AeZQ;I^yvn<<Yn&><sqmgMdYH#q-9_x~EqmKXEv@`TvLoBJ--_b@uaX;KVbU@F3e>pGiRal$0Rntb`Wv^Y3arbCLC)9DMImlAUy2<mdA22hm4|$W^f4Dbt)OT7SQ(pFTDE+XwT~n*d!oRK|X}--LZL^)TJ<>A>+uOxEL9BkTlDeT%QV+Jo!#k?(i#JVSd{Ki^e}6x;<G*9!V3R`Wu<P&p3fl@$4(EPbc;7b<x_EBA*)p%Ty@3zqx)aJL-CgE|h_Z1yzs_gX^Ot}$VuQqf#?Jm0keEPQ_0b!TE>lRm4Y>)1HVS`1ksYKShkprs#l|0c%GLiD)=aF23j66JN-e_A;P#GJ5Sou`0m-S?;)bS;aNz{_e#6pfZ%TRa)tuU@5sN|XsJHPfQlotHc17WStPe{p6z>NHuAi7P9-qwl%RN8Y_%>+t#|!a_P1@Y9dtz3ozm8ry{N`%KM<r2;xh>is4>(dI?wi(bpQ9lO2oPve?L9?jEv*+wK!4hgOar#R8Y;9Fi(2~}uL7mXnQo43La-iqeQ5bSp00ZwD5|MH`1a2=!{g4e#t%JBpWK~H4i@%DtJTLyPCfr~gH_11O7JPaqmlVQKWIn9N`1uN8-UP<=H#ipnl0sjMfYhuvR%GTDl73w10?>}jS$*z7AUoH)M3ws-|{pG8GMZnXopSTr?F@!6>YPCSbU;az1w-C^(!fmTOfQijj=i{{nn+w3Zbx$YHom0o`3EQG;+Y|euxBELo7Yc^0or*rT|7|VvxL3(u@u$S)W=ltn(24AH&1d88)YY>ZEs&0F|JY9|srK6S$m;_g06w*PQcMIL2BNIAP)Y@nRW8fRP70((qX{FY9?#-k<?Ih{h%B--Fkwjl#742hBguTKHh#VmDx2GzL)3J0kbo<XT!WWkgZ0WMEwP=quG<fFJmlg&`)6$W;B_xsoM1($saI0M)MmuK}}|k57cC*aH^k{%3vI4Hl1N=hOdb^}f<hg&6^>&Y88gOgMn3)jV$l(fv1sG(<(q06XCUH}%-X{Ww7TcuPTHNb9g?arcc9r1o>6a_YyXx=up?+_kzwsLqgAiw{s|99Q_E8Ab0%%fc38?~HQ|Yr`pEN~W8ls0Da+w3hcg-LtO^$Kr~t=Y+*#O`i?vfbm|o4PWYZ-50|E%9OdO647I5{<JfACGor=H`)bk1Xg2ZgMqRK4lCmsLBWHICw_Z!E;S{+O1pxc_64{YU7(t$=|v|Ac=|e(g;&^bYkOlomnF)mQ4cjS_;-@#ghX67iVM|kmC>&m`7bhk0hOP?74T;hGyT8LVve?=P1B(E5Z><lX{C?&AY7YRfXlKG6^}7<m_!JuBS*DFMeayE3s6~ivb|?gbsB0Hz{>+Vdd-mL1q()GOWu38Aui%F@Cfjq3W4t8-ta;$54ZgfTZo*yd0NkA+DbakWevxJ_-E<}@blUbawuK1Mwyw@1lxe9Ywlh&GLt+V0v<JnR9lAAG1|iL?BeG|07mp?sm9!yO)+Cs_G4S+2LzD%X}FvN`kn(V?>vGFe583^l=F;C?z*e))bG0`8)h(ik9idUdd^@NvXKjE9k&zUbLKSM<QRMB66WTp7TIJSs-#x{VNX$(8`<K6e`YDr6bNzBf#(eRS&memWOFC~nq8}eK~T8j5hlH}{w}^ao*zwzv8MZv7HLSu6ro7At-}Z*Bus?dG^fMq+fRy>wRll~DT1b6ii)&?f|-Bf;be#aekE7N0@4G8;#_~Pg68Ec=l`T@uCdO?9B#p_iAbd53QO1ohj}i}+~o)#Qv6RKWdt!EwP0snyrnM*Q*$3qJlpcJ8a<I#nDuLm=b|ytsW;PKB|&^%*LdC^08zbez06`72+Mpf)73#omsBo??CaEwRK+{$ZUTWqVT<KKGaWc{HK#MjLyqy5;?@&X38()A)QhAyYdj+#5c2d7<{FW9Soz4F0`eNY7kt`0gNThd;M}H_rx;%d;kzEf{>!xq#L6CZ6s3GFA)4cs*-BoI1bLuQ+?Z1cTjT&eFcuNacKDrh8ij*Q&(^?&QG7nPxc-ujly#2J+;#bHpBZJ2o#DUdJF>ymt0!CGavChE-;)E}c{;(oGFfVN{0E7c0GU2e&NQtD+Y_J+6u6O@tJn3!su+-W&nf7Jb6S0<Z8j;A-s4CxB=}Z6uALyg|LbwEj6O;jn>nq2Sv!SXDZM8j2^(Q5uYPfYM;$>b%{LT|LiCpXC;r<@BTR9wb|)_Q)qu|3*@Ax|%n3ZfqFIN#go2>7mb5&829{U8Gwcok8;{)9tBkH?WKgrrt|{MZ7y~NTHKE<H`eI6z0T3;&%kkrmTtCVY3|g8_&V5AD`4t}Sz5@>D{LQpXuvQA*`4MfiEDBwZKAC>LxxC3vKuE<C)LWp=k7kNQc#(?KNXRDHH_jb8Ji>)D`>X5r(R5WT#Gn1xDg=7B;}R|+#!B8F`tD*jru=p$mi&KnI7<<j%f~s=%(Sr`mx#5++36oL2`x_cv5-V82)l?4m=Oi0In^S@K+yMI%?{^Xho+m1IaDaEi#2?~mr;D_7z%Fy<%1~eXEFOMdcrw)nY|R<H(e)Pk(DKU3}1X2i=4pn2T58zJIKd8OXQc!Yg%wCXAq0lhe1I6uhzPRvDVY`-((braaNbk3z(55nSGnchNu@>%MCO$H-f&%0oRBaDeis241I9H=M4WlT6Rl+uYTTTaZ3V$^$NWjQKES-rVpJo&@GW%SYFIOuRtHmoew#a$!TQQ_-%6Tnp<WNQz{4>e%VZCx%mG)y~^8j4O*rbZ0Dy=hQp3nR-hC-#}o57a-)fc;Ke^I%MtGTmU`ocp17Vr51a$jGvIvp9SKHf6~?7qnkBWao7%bEMebebOSt25dKYWPAI<w3@~CgkT&J8s$m)5}nD`dwiz(Ylv`>aptsLd$;H!NS8C*0tbm?Z6gFnRjGdztL5hI5M_0n7!Wgk`cK>Z~_T$-e;1eL^{sp~NmMrk8SB{P3Yl?I&7!W|(5I`tN*@I1O?x;4GSy%&OEY$4qu`I!1)0RxOLl~?rysYN~s@u+vPtvZNOsexF?zuKSn->TU1j^$x@cK@HJ-Ii9rk=W86+-bct(;ehCZw%EkH-;>@SQ9y@+^0O<qs6phq|IGts1jcj@bhEH1D9xYO2|FhD+eHD4}&ghSeG~NTy<GJb1AD3WuBK9Finm#yA`$$inS<av^d9G3tj5_o9Fv70od^o$QA)^_=5<7F9YOkj9v9z=;cTQq*fSZec$qD^b=2@cu^P#_XeY_x?<7HeutzTRYTPP@d6N_{0b>laHOJDXhgIMXXCRfz6A){iDGb9?X$zu81-h$eWJakPDTW{(7bbKx(3toSuAW|Qm8*GDEgw{TN0flgDTuF`sV<cpU{@zk=@iW8y`JRBN>cRhlZw72Ok?f6w3BqTDSb(cWBugk+Y^%RpzwL#YUXH^7y~jM`a#`p}~?CVLh3}Vro>=6ark5R75*%Juo-%Oi)k4ncM(?h`Z5tZ7ko>wZ_-{(A^(oT>=T9#nkIW%k1A%7GppqAY$Xb97w+v0H~#zVNYuk?+%*m4=-CB0HBv6O0%*pbLE!gr}}rJzZvf5EbVJ^c*wGMDf2*c5dB3!?bjzCqgiXjY`X&o`1_WL823A?wP<-+eywV|f{IR~`>shh;B)o~hr|4fE}TGT$B$He`ilpwcyIK7<?Nyyji5?#FPZ8ZKlbvby;Hv9ztlBm!df9jGQzG(P<(gs(s;O=+s{n%f}br=OcU-`Tsk7(h4??6n`hJI9$|s{iT~gg8IoP!`zlPp^;Sjs`)4f#b3v^Q1=g?GCH)^zVfQOd%E(D*e#@-vK7SjDHn&hTLH7Bt3XwSuCWaMG4K7>YK!x%<B(Q;#H3iP$iG<gx;1;+URvef9!t&+M0eV~3`7itfHb6iv_p7el)yh*WS1WgYr1G=LKl=*6iuF0bmmdKDvIqzW#$qQq;HSGuY@l2;GN<B1ASne-GUp3ic}WHnP4c^7Afg0I1T;}7*_yW-M&&z`e%n4=DZ{(VGa@ts?>Zr8>LF$+pVX&;a3lQQG>qbCcEk;I`DLlT->wwF%nsOOg@Jt51M2w<jQ#FWw4u#>z-ZXsRVLS4%O4m%F@BId5@?nH5*1t!)CorFa(kc@t%(?t{!7Pz+DiDRJeSe^N0MjkL!f^&nb48~=p?vLNMZaS2uL1DQSJmv-D)@~K-Qri6E)6{9FOMaYMVc-al>U<>seTyc#T3-7gVMI4uq)#x}3$%fWT_b;R9%3mgf-wn88Q9d1GhRnm8d5F!G;R<Sli5o249Ph5s<^0%VZ$vhWh6Hwps)&}SE*d`24NbO!gv(JfC#o2kE>f2XUb!=bD;lv5O53B}|2069C&gubMI7?S}y{!iT=(|L}50xt%|@=z+|0c3X+s-fb4rw(L}3+vse=?QK{3k{0I|HgJD%K5et)qz28`v0o?58W>yyEx2oHpLmDFl(nMMXF3(s7=Q0@H2)D)3mfuiQ%~<LA3r2N$ciuV)vVheu`K_K^7qk^WU(Szyi{1EJss*u>WK>UB>;f!?H6Nt{y0D&8cTQ*sjbDGMv?h_2jjcjwBv~MUMJkM$z{Uqn0fRy!)o`MBY0vFG=fneV3Eb(2>Q}ij0zKo|lL5=D0&Le<Arol2Aazir!ZhA?@6F`XXuSI3)N*AJn(>60)DeqovypV7F3hxUC2MI#?qK-%KL(;G0Cfv^g@RIN$-Z2PMYMS}!VG@zfcVhV#&1S<6XivXyr#A{hTexFGG!NwR|7>Ps$Z=)TZYhU?F%&4+L^74L#DtIF%TDlDmwF*RXbrGL>Cr{EKWdS{LZUZaLa;2K0Y0bi39)Y5@c??eupkrg{XpXVSv$hf}&6kiQT`pnKI`A0~^tNIb$SS^Z#ZED|a+AGT@^FAOKM)Sva_zRSntwVY*4wJsY>D53#BX>~e7283SjLgCparL&9KAGokM=ATol^Vo(DDhbFt>@XR?@byfzqC`U;JJGz0_#7BU@LX?vu<Sy5xPDJ)3HX*gWjo)dluEXby~qXc@{c_aPfu>f95hw5mZFf{|urYEK_q5#tu>seJ24=-eT2l)Rg;BB=m4!p}c!Ll10rQ>AoQwCwJ+qFEkx`(+Q@YP!1$Xww=NURS-FHd4rk#51o@nQ*OAho5D}oai_STwL?eEW3EZj2`q5y`#4q-yb|{WRYCoa$ILSJ2OaX>XH#mQrgZ#Hp!5VEi?s5)A1@ij2W%LUco!<{WI}(wHrlJa28?iq3;RXIj^qc}(g`gn_xk7h%j`S<ZY;(eJbAfm1?vat#UYo^Y@@^huJ+r(Sp>{&09s#^3?BelQfxhwR`AgbZy4I=D6PkAuH2dAM$Vb&|Nr-|5U>EO0I&dk#dc-Mti<C%=3#YKiLFx-vd$mmPXDqHeKV42qDc*%eHMvq30W^Y?(TY}RW+pkMKk{yx8ad_YG|9W54$m$Rc0c&-*JCGGuEQbXi_pIACj%aZs<0L@a*${+>&N2w4>p8j#?APjH&oHWtlVEK`JS}D(05xXL5Gz#5lzvTI}d<jxxNOT4Y38<;*zJDVfQbv}pKFoo2{KF=SpU3u($>XEsOEGCL)&tCt$TjA<>3Oz+mlx*B9BG?lj#lTyeo=j*ULDhX>MlIfNb#p<Vt(F|QVQ!$@a)fV0Anz_vBqRZ2~MMPsM)%o?fcboGm_cLl*ZdoL(qwQm?i|JfatG$lxi%PA}#>9=W;!XXR%5p+ubf&4^HBTL1sgKv9lSj^|<zMyK8QF8%)mJ;3qv)>hzp6}rYiORVP)W_5d5C`UdT#Djbx%!VB}YT*=c-&ZYZ?<qJv=;y_|89B)z~B{Bi)j9!zLV#iG8SV$z`?;DR(|zbQz<vE7_6FTurMY8IwUqGR<#X-t=fx)2ph^3UOq9cpCSAN_X&Rgu^*w*i9AHZO2nt`{P|ri9B6|>eESywX!I#m<i3$OJz$vrZ#GG@^q}sn-crDs&7S9z8aqEmHJS}!k*E6x%cV=ijoWx)jiu}np6?LNV@xuX5%UA`nyIW^z*$!*0abTJF+q)C;(vG(F6sK!2pH?1?u2|3<XRe0Fa_YfD0K63_#E#!tr5*0FnR#7mNxlM1Z&zop4bM2VPW&5TNcxHs^_$P(y<V7aAZ`ILUaB6$mt3K&Zf?!#CW@fgN*TaQILJ1PT=FWw0t_<N>)K=t08*6Cx}qfWSb*#R5hM2O$_{lz@bGU@&IFFa(ewL7*Q{U|?}1SMgC*whb0HM!K0PBj@U<@=uLgVO>SE`yRJeR;|>@$clU~o1I8C{@=A+vqpTJR<ElV=~B5@pFTFfwLQC!dQ;U-k+&(Tvzo1BCp2;f=txI)#fJUNvYX||zj=ius6!T%-IewY14a=H5{ttjITFN)m{L7sK@*}>7N$suA{m%O&L~2Nh=>FtA~GXV(6kMHZRXIw^Opt1;$Y5M4y6-PwETq?L{bnGYkz9WjnwY}@t_fl0QA}(S?TAjfI2YLSwn*$kG4^Zo>x-r*B*LOwv!ZmsEJi+%hn9bp=N{k0fvQk90{(g)h*ya<{S#&6P}%Z^^@>aB&0Y%Er^z_@RT4+uDE#`y_+Z)Gz&-xu8B^X0`g!@Q4Hn~)D}!4nhkKF&gb{0=Q5{)7CbmNRy6BOsP`}(XPlzZw-Qy(jTR4z3-;H(^G~1fYQO?BP&DzwoSQlkWDsc(pC)qjyxMSYDc%KQU{J~Iu;ZCQSw~I4ZrC$Uo{7|iLhMN6>^O@N&J#Hm=v4E>Sbh%=O#pef3ux+MdiMa;lbCngYs^<Ih}^o8VDtrD<STHH2a@gT%D}h$&mreeQ%<MO?J>Nd&bDkT^ifG*;#c%fq?Ot^5O#w0Q!kDVJM#IuZR#oI)~bE4Bfr}02GBMqW7K3Q0odD4S0y7p&)Lz@&B54GH5>P4@0~NiUG8v0oe=T+Y09Ig;!X&vYvq5OKym-<J#c`widF-#o`CGD%EDE&(YqrtmTEB%D6uV+tL?m9BvhXURvi0|2g?wo1R0fMh-AXs<Wf)>Qkp-aDPxP9jIRO5-v~*SnB+vk-~n-WrrHND4hOWaQdeA6ny(MeOCkx8%X8j^FouCQfb~BDPqQ*-{k28+P0|jrCRf5pj7T*x&q#(pTZAUBLPXE09BO44z12uJ->aCdYy%e#@Zm;!Ee14&sW@wX?cOW5Nt-m3(@epah%2H_74iXsi(?oP<dyiOPO>)mMQ_MbY511}N}QPFmb%Zr1&ZDp3#{>L$S#K9GDUU{uR((V<ENVGWVH+YV}_DVX;>u8WFxG0G*m5K<U^=Q9i9mJLggEob#i|}3$7kxv{Bs(?UMl<mJ%imdkQoqyteBf@t3-7jT5laaRA{p_SXC>()tC*&y@-ovc>V<UA5biOBBuuZXlBKEC4p?<ctLH=ydxUQ8oXyedhy|yxm0$Ozc+Wy6T$3g)p2}d}f*a9yw1)xQfPvF=gm?Nz|q-0LqW@GWisO96?#br$3^s)F%g6Neh=w1tAsB+?=yNyi34Z4P6j_w1oL_!Ts%m)(}4JH3jbW`<T=#VaRzavd6KpX+YgS!c{wLFPSefduaT*f<2x<kh~QmxKMhw1>{RtKcwXQAYkRt?n7PW;h(I~?Wg2)J6g&oZu}~p(~6&HqXIhw_?n#2j6~#Tk#h}QrZt*6V;Xk|Hi_yjn!-TCDbH{tnyHzz+Zh-XB+q`@w#AkJ*8ZQxTckxlnc(s&5!&TxWKOW29ZXs?pF*;Usx6*Z#K!(Whoa5cYQGAQh;Dt^OQ>zAjTy~vy{hP1{}ndBZ5%cEo7|zl(o}l`#W0VU7iBxzD|p2F^9Mz6=$VjrXI!_U2G)%Y@(xwna<Lg*pGd6qz>hqP<OZQ*c3SM35=a-)0JBA`>LtI92XxEpoF72=VEIQx61c$o0JI_~Ckogd8h0fwWKBIAm8N>QKuP2z2X2yq0)${-m14DZz>Ik{8I2CB;;!Tij`ex~4;EqW1AGBNoZ8aSC>5?%iGqG2_VkT+jo%yK%tf-j%lw>jVghCfV%llr(CdRV`!XGGAFFB($EX6HB=FpEfR8{rg~KirWvqf_c(eLpWyigXd%J}_*kT!%*BSqS@INS?xR6>^3}-hiAqADNzQR-d9Q?GYS(%?56TCk8M0<X<ffdrVvf1%_XX;$8CMk(LG{tkAPF^YXz&m(9-3REJimIVnjH-VQ0HXfw#klJ>$V7>#_tX~48YCY<3zXlTmq9noNrO@;u6jGok>450Luup!U|bCgT@j&+K;j_-71!cVzvbFCu}8)JXIDAweH2_EzCSPgKczey>I;;{f_dsG$NZN?uHnRHFE*U4rva#Z)<LmCzH-uOcO<sm=aw?d=GJ+&8h65A#|et|LC^dK&Z=d%rXH{?@tp^?01Eu>B$Gr}?`D5hmHJTt1B?g&jdMB=>c=GyIHW+fRe@nOs$s94w7_IL%_%Zwcu#yLaDsIolF$!tn)BQ-W5%>}LbE<tytVPvFE`E=0+!;fknYCpi$#p)FNgtzd)lX98+9%MQGS^L8(CCllJOUrz}l4#%{VLhS@sf11Hmg4ZVMt%v%BvAWX8ws=mmj>$1Da=Z*e?@n>NFsvFSd0sarU`A9^u$6Fs*&YPiAYFBfP(-Gs~L>33M$fJ?}}1(3O|on{&Sx*xK~-RU8{1cu=I;CknjE`K7KxS|Au4tL^aFPjH19mA7B`g1AK$1v8D<RX7RNJ>%m_7z51C(cnIqnGt0%s`R97Hox(z!sB55Cj||DF!{N1jBFRg(agnZRo@9M7PCmvq7_JnNbilY@8u4ujTNb&?K=Gb4We4K1`Fs06+PX=**8wmRZE3xB6~An*c@rNcAD>7(L;pt$!OtF5BioOg4J{o~SpB>2m7OR!s8t1p*|{*4>%;&G**KUQEof%iF_JMB`Cj-g^X`)g3Gud<V+AiG-u8?DyF39NK!L{in*8fX7^DkKj+qkWAZzd%$051TWOMW;PPvjZh-vnY}!aM;ij=b3m8;oRH|8wt!k6vr;WXcnD(r>nu!v0wsmW<2j%NPs{-)U(X97F|1^O5-vHG+|Z>_o>yob8H)p9;Q4zZBb-`fEa5o-B<)=!;008lUEUBM0Suz^nTjSdP&Uvcn26@1CG1&rcR{{&qZQ92S7XaGHXf#e<=cy0ho{V#%%?Fr16^5~&=}G}fjz%?4N<>_l9SEeoQDdBZ*q)@9mj;YBK|B0eZnL51IFbr)Ui%+-30QPi})_k@26(Ib%?d-KM9wOfygYFl~ctfaP`gW7M1Hy;(@i)B2Eud7HcNFz-`7o80R)WCHt$QE3hT1D0&_)wA{93jn@zklF$fQ2$LV>ecVWfoE$*Uf<aoD(M-@9<W`n9>a}4tU48|F9A)LD0Zlh5Ei}mszqlyqwMXn255w8h@4Y#z(AVKIVqP_~?rL%j_~d}h&OA4GFJ+?Wc#hEnMtV*h^JAeb<{R116`~MUBj{Wt+8w$-zVFl7&yfdfSdJtw9*A6AF0AM_5OIkNtGIJ_Y4BugumRr{WOwoi@idPm`AmehKLxNEYY{~|_*uXGSVW~We7>8<5}Uo=ZKPD~(J^?QN2)_|wy#oZhW)8<nZtNLw4cTTfcN4X=+0bLQ%r#79M%&4$c)V&y6lD|TX8_FqDG}QFQv&?RJx8DT25@?y$mT^<505QnoX)BboHth57BF5?k!*;tb{8s29AxO!}a(PEY{k&Q9f+Ij3vRlOvQ-gS6S?)T3GTGIc0z#1!<Ewxybo?zA#Qz<%~C0qjxN~0L5V*9RYps3p#UL@$8IsQsjy#`;GyOyIFR`JVw?aP?+YFpG~Pk5uJ0NF%>=gh+3yR?B(~eD+UaA02XV9D9{wy2C%V@O`4PWhUWm_3la(d{}F70ORwymY4rLO3gH93cqnpz0e1j{0E7UxS{{VNxE+jLEg53xQ8b~}APwUpyT}>(vi=?^9~m{9{0LYM5}=|XLLDdi%DfCqp55%GoGH@^I;~d~Mdwql-LHNti>X_E)v{_%x0TOpF}~B@d*`$jruI^qhVi84ocJfDKiyKV@7SNBzP@J%l!*3tNIKtutkT8fH+>;EahZa`gp5B4J<#iToRnJVWg*yE7=mEOgK`GL!s`NC=1kZburnPmAd?)66g$()bV$OGi{#c_?z-5}<q*TJD;HR#k?12!*FCZ^-IoS?liXknkg>Z7K{vTr1OU_}Ot(D+mP2d}jS5pYbC;YYNW_H8Wn_Y!6&@c44Z?zfHEA9+jfGH14R%TKvXT30iCqn%c_9BvKchsH#xN;g8KWT^`t4aos#IcBp;WwOxIvL(G(+$U0zeP54NoC|77mBoY_=E&x=FJ{m`vj$j!fGkFX|o(w}oG0E|Ak4c_Xz;&IxIS&eK9e9~)^g@O2i^;`zSs%NDr_0^4-60k#Dt&B0L3<^%M9UML>jpL7-x>ALCrqmJ#bKRhX=sOhWJq+k85Ri&sqfcv%dR+w_@)j?Yha#laE@Bi4R^$OV*dyH1Sm`?binZIkLyl>lwpgK|Yug`|ZKD|#59d?4-#FxUfD~06$cZDUWLn~`GQc_TmGzJqf5F8?uh@&ELI2uEM-sS@%QPPoM77~Lx4n}~EAmWH2A|xUrB0)xyq|gD;QqjWv`WnGj>kDKY&|SKvnQW44?!j>#T1^fvvuoN&`}KVfh~(;a(&%9OtOawj?WkVnj(G7Wd)<>&h!ieevHg@7SEYn{g@)gwufxGa;{>nMZAV|^_NZ$_De_f`h=d-+!B^kFGVbX_hB9zg#SxN?sJ-N#axOlhA~iYIO}b4UpG5}EUL^{5I2NHz>A<T{qe6J)zdN%C*4eKp^Co$)F4^Efe34La8X*?ysVdFr97p!Xw^)-hPVrokbR~{^5mY+|3*Qm@XVpYJJfv@`8GA4B#HSj4r5(I(f>_pgq4)WV>>6YX#rLeimMsPeye|{gXr|#srKCDFn6iHSAkrCB`jtpGheh<Kq-RFZd3auBhR7@0;nC0@@+s>MFROLbtTULDU<E{Fbc8@@(KmGH0QI5YQ#_0HA;ct>z3BIx979w>a;gloA2UIHUB~U<9VkS@fpSO#MSLQ>0^WX<8gBihj+dy*l43z2Qi%?+JRKz)x*o|2>TZ%tGfO0(hTcVVr-DNbZJ5Tyh-em6sa2cSlWj|k=Y(NwZcOBN!f5TW>8^H^x($R3a9-wK1}RE0RFv(gE(DlbDPj1MG+7K*aE<D$<Y(1)1PlIys9lU@8ONnhEiu0*Yoq(l1ziibJkXA0a&9*NLPQ`*ECK#>c!QR<0pV?!uB-YOnFnhENyGv(u>LJb{<9)QRLcgqf}4<SP&Fv>wOLV_Ypn7MlwHRn10mu57ac-&k)C|Q9qn@?)G0}PW9!pMm6{4lIz_Q{N})Sb(xI^y{2*gCES<hyYk%u5drt%=f6-Gie6r^`oHJm@t7?oGP5kMUA-}bX4T0A_T6KyUq{1c6kLslK6O`M9*Bzp%6T%O}7aFjis}lz0!xmKd6wGiV1DzR5Sz7-AbKhguA-MfUNrCSPVhRATN7${A=H7GOhY;XD9cOlpEvqR@Nn}UMUd2<`7CwU*G?>{v)n_kK{4p|8xtLs$if%1`wKE0)mQusCrbhv*XB!AkpSMkwacCY0A911pP$%%molaaO1<$${V)fq^I$oDO@l*i}3VbsG3-57Lr!8ZwZby}Yc#F-r+3}|?RoW&Jm9ruG->cjUaswi(3@d9zqikn=Nqy)R*k>t6ZLs|_9tGm7SH@tI8A8BZD2UQzOMnCaIb@qG+l&3mI!?_U)iCl1cf@aoS`j%y!)&QxDg{Q5u%J9CX!S>4`0w)aKh(@R64$Mm(&w~=gdoPOIeyy7Ykx|;+pV&!9%6%hV<H@sGBO~jf-IEDhOF@3yRtMGRpITocd56Rf&vXnS0N7<3*Y~{A`feVoQdXxs8_$m6QB+Of7&LBoEjh7fi%afdR->6Ktu}+DdlVrN}rTq{8TuIJ$N$}AQ*vE@uGY>p8lpB4mi}IMaKM*TgmEH1x-kKWk@h4KZN*^V`P{;?Rs!RrlPDabKL)7R5Pd$BdaI{s36?f?Boawvo0`YBvGy~_0hD(*N>R!1OL$+i-9UIsU`2=Gl=Kp0#&o{_m6kDk_5Sd?Y5i;6{IZ@k7rbysn$wy@#MyRn-j~~XPntima^>g)6*j}AU`_$!5}tLF7FXZ+9T`mBP_s|q>LdG5&O(iFwWzx^%9Jy4s$iln}yjKI5=%M3X__*h|9;A+2-1g;Ob=I2qzd&Yyy!!DU3YhvUX4!?iB$nKxiEV_*m<Kq53ux(*BkH0<t+^nL$Zq@b5wqL`{@(2+p7Gs~HQ-B5G;X#R;PjJ<`g;)RFX~Hz47YKUZ|;{p&~jcN1NNo3?>0!1*~q0~URxCtf6;z-6-D0JkXj+=UWi;+RKYa@@NOKP2LfHNWxGU^Lf-q-JtOWqVl6Rl&{$Vij;p_S3g&>}qgA7Jr5fwFSr3u|_QUm`~W9BEy05KEL`z^)#}(Q?{sOX&MjnlR@rx-wbaK75|*p!xCWa<)&{MLvDKWcjC=VpTDdI2dTiEv6;CKJYu+@0l@$^osicxVf3-!*#@v@qXN$eG{_y+R&(U=`woQL<xQ}<^;r?ok3d7K4o;k5$;pTqX~);tyu*|u{6d|xcZ8IT5OAMa`^AFEPm}XA=&nV6c3watHop|ACtmCdO|;Z^Xt;DjLj^DQ4^Wy$SWNWTc6W2a_(UE^ktT=5I{3RbvxlG2HV#9cw6DZC5X`)hDExmonaTh~Wp8~|U0MqiWCR%B<_PT_XLg|+Cx_#?GPpF6E5|_%GJS?#3tHi7lv6JjAF>6o!0r}$wQor^VYCJ3a{38R@Y!ea<p&5NY?^-%PkS;VP%GQuBHh{$fibU}TPnpPAdNkO+q_NLEQT&qarpiY@KXKrGT?tI^fQ0bsh!xgK(iQaoBcVbtFhJ?s)TukwE%O<c#nGc0mxof=a$j&it3C=?Hr7So4kv!j;Fxoq7D11!~<St@VzE$c7&Sn{!L*(Xz(5iY&hyeLJP?S5RD*)>qVI*cUX&aGgnJS8SML;goxN@t9C?_h+^BkPgrp<Ys6}=rUF@}poCib)o2O+TE|lwvDDu~eG>8;0RNb{`v>Y>ckjZC#gG7C$I|ho1o+HmG;I67hg^T#@E)MQZz7JAzWYDdWZ6p|wW#1k03$KB5#)RfNc&Oo!1A{t+e?Pn;z+pycnM4G;1&RDLe<DU=Yu}ccA#!Y(W+ou7hSu5tw2W|B)<eObR+J$vHa#V>1>Wt3z%x1{}PYcI>ruZ)P2MkdX?YsLZn6#8tMb;J55DzVQd9|(Yvt-8{=4?Fw=;?cVnYY4VBd90m&tZ2bEphCj-cj4#o!Mi3!-LZQC(owS4+=-h8$)RgxvUP{TrW>%&ujT~&>X__@Gk$_ll{PVtu?k<^;zW~FEGeXD{OMfgZ)9I&gDN!GceyODOe_~SWnl#zDi?!7XtcFVO1<f1Y4Y?GR3VlAH_Kbhj|V5ziclQEQe`G}IA<aFGu&spHvL*9*f1PR+a%mM1NqY1E8X%VL{Y(|7mRQE6F7=RXcXwhDmX1vT`MOc&Z_3<{msrgADTyvs$<e?Hf>~UdkHm_vT-8Y4a@3a3r-yA)9C@ctiq@3&IRQ?SlLn#+twDw#S%*`rFPgo%d`pzl^$4fok$?~3vMYLV1l<5bLdGM*=&P!09;4G<WJPTcZYMe;DX;^jS2?tkOY_cDvLYnKJ0)YI>?a+*`5j)3eKCu_qrquDdA>vGz|G>V`4|<)tV}*_p9WzbwA||HW^*8*|kN6<Gi<ck2?qE<$%P;k_I?dTw@nj)C4fk2$BZvZ!BZ38OXlN8=cAexO?3ya<i+s2Q<8>Rh*YlhC;#>wS1Qk$2E$oICMqehclz6uxd-r4_H73UN3+qJL74?K6FObc*!j$6B_^|@;Ro0v<Ga6A!!gY4sY0~+SWTZxKiL%}F<8ilHE0wWy&WTQN<fu?Q`6_$2_0G?=y{0GdSMjFP2CNk`CS+7&fx7{++NR+VDH{zv=$B^SBu0=lP986!iL`Hn(^Nf&8k`(B$wtXZEjV^cDm*4NkO*Q^WG^cwmowLVgU?a>z7`TXH>t8bmGt4YGFA{YRx2&3NK~)h;T)&3g0o!}oC9)@OJn;5PrBe9KC=CrMqYyb?9rgXKDUqFxv5-SrAi~k)+g`YiYuN9PXn6-NJCF7&t=#XXQ88(#_~J_G9&Lzhd~U@)-ZfudcDIH6{QZj2OFWPBlti&z~>Hdu#f#q>TCy@sO&uQ!Z5*Jz{-1%j+}SZ$!r>)`(6@IvU&DmwA$cP8~<OEe7ap{=;z+V5{QHy2imYJqjZ8HZHW7?gyye1xSZH8GcS@_QS3u-4o-z<96Pi3g{MAAa%V`!lx!zssigxr<pADO58!zgbX*|%e?Ud$LK2nmc{T<>Ug9xD1912_jEw+$D^?g3I2Ij4wq=l+Q+U!ALp||(J$EyTxKyQNCjJ9FhoprTGz}_9*N817i%I3+ma@T9g&=YMAp+YR#PVQtrI#HH+(Z3ftKA!?48+FK+3MFEvUwEpvDxe}UZmd+@YXNM1&L|zNw$&Eft@7c;g=EglX}L7f(0;0aFl4%ktUiw6)?3U*6L=Hh<E@Ydiegh`&4Q%v_XL1#htZq@+f73-7ZFi3f<J1`lc+jha_w9qj?ZcVMlLUF0h2J>r3|)S?utIO?u`Nwcv<)TWySH1lR2;w^9(lg#o<J0m`wo9VyUIB?t4&Q8c^V?cMPc%$|wf54LlE*-c4FN$$Et60(m!@PaE$7Y{%N0=ogC0qUf!Iz|u}KtX|xip<&XgsOH9K(<J+Scb@o#>!n%awyPtsnn<tO2v@aCc9ZpOhlTAh=<3CTmk2rOlvSMM3Nuswz>=(>AT_zSA-74!t$sv4Ta0dNDF{=C$~{kZO%>bM`}4&-=Ju?guxiVpuvShW0^WeR)>g&LnE4yB$387B$rG<EUH2|$EgTRsM;3LHt3U{g^)HI&6`)4dD%30pGtp~CvH5(u8biRIS>vOO>;If5Ktu`9R??*UyKbRC8aefCFMzJDJT!=LWjyp({@Gb!#VMY!r=lVI*N^xrnQWaOo~u2P{UXU8mJB@a+=GwdcY3VIxYiEkRZVW((s5h+Iif9rJ*$$mkBB(ixgET4|QQdb188s0dR4bp$fEnK;Z()Ah}5FQf-%(YgwzYxOJ=P00zeZld!@<0|qM{#>GJoP^U?ttsv)C`fqOfwWwn-$24eYnARXQ$s#Q(8dy}MWGX08lFGdPR1pPDRq>QGEr-!K;4hY%$X+!OFBgp5OXE=S(VP@mRhOWoz@Kz6#dVLX+kL${)i4{4p}HHvY)~Q1;slcmPDg0;Oxh5_Zka-e*H2V&%A^5sacPXHkB#S2|4HywkgnoSi=9)+_F@nY1hYxQEWB*npgK`dP&)MxgBT3vveN#gVj2u4BZr2SqqMLM)X)OkjG9`a(-6@aX<bSPfjIZATXJCVj@;R(+RapgB0@74TR&HKvN~H$PK@`cN||EciH)kikNRwPbuUcs%6PR!V5V=<-RQ~+Rb4-RvZlg6_Z9v<hXiXm+*(~$Z0!m^lRp3dF<a|a;}hCSXFthOrR39<-_2`P=B7XM1LdVO_~Anzqs)ry{^~B|oQ!6&kj0j97C@f=RuFrWjkHU_EOD1D?M?Wsxa`>xmK#~Y2f>08-H}giBmGP<rS3Xb=+RQS?7?!lbX9J)wc^3DN>h~^Zemv)^*-dJWZZY_vJo$`99#VGk%_T7M9j3>uc=W%n(0|ZPSaA-uH`~PN-&fx0W4Q?ttE$qa^k4tI10c;L%EX%AZ6G()tZ*p5{lZ@me!15+=|FyZo-2BE}U5F?+ZkAJs?RJD$cxYrf>dq=BaR5W8y@FM8ZtAzg$;QpC!j7=Kico9#)PB3Z;mcP>Ic#h#<i0SvO<k37=RK8xi~f@+4|gCyxa1(q?M%&P5Q0zU<X0`g^~Rg|J<8b#2ttiDdsCa-E#)P((JLB1Z;0FVsg&Ol+l!ZlxzLgGS@{TpjLgmpdkPR2bnO#<xZWFF&>~^X!$|_r(<uWY1ckal6DWXS))Ydu8HY&$!E)f2J~I>V%?-=}Z|y84zprD0EC^iaBLC5JT*Gk;&X%UV1tK0u;@@t66HJGOsReUJYw%R?EQr*J93e;ZhJrBLgG#Wj-%A)A#OHrub}=?P{mHJ8CyusNAninX}YP2J$E)K3ja`mA2XXqA%}rW@>ikt*b17IM}9qOiZ-5-<dMi?JGBNS0yL!!-oUuuBUY+;^ISJ-(EWMC#r1_8kwd9WUSng6&l!ZzfAkcV7+#sQpS~vF<n_j+Nqqakn$w1l*b=F{QOT+P%z1;cInDh5Y*2^{KrJ>qiNiwxVWfzX<~pTefUhZs8SW=xel2K6J_<;h`gg)Bus2~rn<Zh0@BSk*(zePh0A@sm>+w~yYrG$*=jPbmAbvCeV&l9$9HDf{OXJBso6_;wW@Q(I+?=XMCL35^MLL3$7jwoQ8C*Udn(6nygZ~>wpJ=cbt(dRus^XN?k3j=SJ$)Eq`O+DO=!2#<(!O^1{<jXBo~g4W&*Qe;W$`04MZQH3r>VCR0n{L*0h{7ivkuB5EiUpP@pi-L=Ba4q0~7i8qcRIdN5DwVVWpPP(rX^Fxm<kE(VhjuUkWVRjsN)Dwk7HQAw$LLUgavL`kVAl?I{o4Z#!y1U@<~$<SiaqF1(xTbb=v(?D~Bv~ObL<idMvB(0I4Zn}`fMJ2M2gw+159w<GI^R$!_2I(GXRdRI1f?1Cc3B!RRjLZy&17$8PgW>MdnoGNcGzt1kQ6?oZY7_x_(yq2LGSV>XK0!IqW!uJ+kq=PnXjF&O@$tZ8!9%hj=@UKYU~sTqP5fL4rOQP@FHh2wk@GM&iq2|MK<IJ-GAV<NL_s5Q$a{bgMKUJtPQxip8aW#qA`<D@xtg1;A`)l=f;37RhR2bRWKu>%G(Mth1qqOFX(@B*3Y;oNY8zB0H+9)6w7Mcp>`Yuqk##;VXctp&%;)#>SADg+x_oKoFTVS;{quLFi|Lx4vXhT7W$4k2C?3q2vZYoxB9wxzRQ8m>L>$n~7(aGWRo^N)RBeX;%<Y@W7~VE=uVmVv%Ip2v*~`tGnPR2FawdO?TPJ+o?z6V<zW;k>D>8On`Khn?&52k3$#HV}_9c{)s5F+UTH7G#0OL>q93GNM1QLNjB8WLY*9T<6N>a*A1jPU?7?naw$Qf#kF`&Qz5Da7>0Rh(zGF$h9v$l<@L%e7S3}O_TaZn}Sfcq$k0PxXJ%t@$WIR#bHvV+$1*=MZUHug~LPQ74M@%Zk*l`M)5rU}Wi9O$K{&u-ekqF=tYe7iRWY%i#&5(JjHISMY|GrC+qMKcL~uEw0W+~S<~Z<NYHx$vB(`v~MedX+&DSgZ0Qcnomz#B?e|pBB@_vB@VMKy;TMM?#GQS{$<$_21-1#W$QLyH1(c6xum?M3osDK=f1QxL>DwrQ<I`Ga7PWfN;{vuuVXPEc+5!hEdPV!3d`5daag0F6-HDWwivzus(u~KvyzoNz@Gfvp+(4spqvj=%{dg6=U}sYcjlrxnPU5;KF3;r@McDOH<6K2k4X4Pr?zwKHORr2k>g5hmZ$t8ynSVCZ4D4`09?-7`kyf6efVGXT~$os?B_xy6ibgA=6OI3nBt|Xg!dU^{~h_X}x-)#k{akH-eUHVIsROm2CTcdFUw4&s@kwj+#7uR&X?5a<#;}fA#g?r;J~tou?Cn3&w_`RJ~T1SJbq0AhnL3+R_z*(g2qeBF4*b$QY=HSgB2xxbSyFl!tb_R+{>9;f9Qz-M0dKOp4oA31ou%ft*R@%!ewKqSe^C<MJwTpdK%+P{@%kQkn;AOZvFg=(tQ?A(K6hZ$(a|^JTH)qrDj-LNdU3yjo9jmj7;glug(396wfsmnGoC+px7Evj~4;cfsRQl8fmeoQ@wxYoW|d|ICz(@OH`*_HoEYI8$uFU}j&>0XIZ^8tWJH5gRGy6nR2K!Jm2~X}os15iFylv!Hdv?(#4cIzY+CbXY|BI<fb$x|P3&Av=HjO^h!umAT`aqIA)Oa=U^0?V~(s)nN)t=js+Gw%Icq6~9;R1hI)Va;v3s=I`)M^2X|ns3%^#usC&B*_A4zTy!2{;Q;xUtK_6|w>10<Vf^T&^r^Y8_NL9VAG~c2OBw4p4Bd8Rz~j<VD}Z}k0n7pS8Z_%BAeV%liucjRFOes=&^Z5zkc?o0BIaU;69;8>E9jir$_R7g_&A9@W)7u6L}_F_6^qCPSp$f>f5L7l>f<t}z~S2we%nOGo+k~nz|?=2jBb(%_^{Ibht0<N3jprO6mW+)fQoTQBP%yDG?zEtsMvCY|F)a^u7AXz_K4kRQSMs-Bt*E9xvv8wJ+*PYXYr+#v<I@9ZR(#onpsl<Ly?mSXE4g}K%g)t#~4msdURA#rA$dtEVmB(u(}tU7ioI=u|aXH5e`vhP^g+fzFJ+n1`>U`i0*ZccDm7XmGzf!K5ic7F$y+<h?rWKWd*>1X?MKD3pZJjQrDutlWm=7Cyd}IfNhJ@g0m^{40l5?FZ816<G2w#ks@42OF)Lqw6E+IWOegFpxTea915u26UzjLgJXj&MF7^FjWko$)@We1GoF?)n^g9&hZw=YJy>xb_$gn|E6KGc9~lCs!)4k-@!&;T@aHu&1>dyiI!%-B@i#tkS8&X6>w{R<JPKK6;-5)AK9Z3OGDL=|GEv&hEjAWj5vj|2>39mT^H17A_;Q+JdCpiU?twrH9~^V)Y6Sdcv<d{qt(YmJt5Rt=`$DaWN>s=2wP4#m^vTFqDVh?bO8HQ?-&j`~cZ*s8<bE5TL5IhK1m`)XkBPYYXS!GIy3Q1*kP5T55J1A^(~N<~kpm&Fd8W44eTx!;p9p7&bGAE4W`4wya6AC`x;T88k$<{TRM=CPAU;bcZ`RLZ;zTe<%kacWS7#GEWTxuk&eme=n08#xp^UIXL>}>At{?{k%D$uU#|QcDcR1-(S+4FnniWr*`Xz=4d+V&XP~?tqWrBgQZ+L=Mk>x_xN^5Gp{@c0FPSp*t`Uex`et>p|$(vw2aVg^P+a1_V3z4H~WkJX{)_@-+WSr1fc>cip!7m6CS-z6w<}IB_N$fUdsWaw(dm5?uwt3FngTRUA(ms>&793Kkaqkhd?F{<cudfsR@kAivW_aQQ62FB3i_tr=@mJlWTuY1)Rs`G{0gmOO+PL9Yd#7aA8nF$HMuc!i)(o}LRj<^NaAmvHDwSh67p$8e+w$!$nm-NITI)13wC<>hPjQOTZByB@U}5&5ywtp0<+=&sbDlc)8R!tp@rm9^s)HGwRH!v!VkO8BR<943%~6k#h8bE;=bS?+uoX4y|0K-?&7nfSe1sU}d5o;c0cht@=;>PNt#hzU7!DO6aIfQQa{v%aYi7ccI7|Ec0lQ$N#MYV<qaW()FcF9qL4XzWNVl}3C?2S_XR+y}8eo|>zEdC>zQ6w)*Q7A;ZFHXlAAzAp?V~v{$G$O<wm$BoFgA$-RO1^}6_5|>vCPwIn4SMPVI}Lp=d^cmz_*`Wfm9I*38?;+I4;Oi{}5oZGfNv_tGXl<i+KsnOET;S6$qw#?w$4kBBAE4yGI9`N20ucmY{=pG2n7a(9*W>X5GFLO=nTNVc9TH)8QEE82)wTw&PjMZ0yR5ZL4$sa;g5STjx*!yLHI3^<JHYAjvpEeQA;tHuj{g0DqGKVizzw;td6lM|Jv%Yv8VD8%jrZ6-Oni8}Bu#kC5QQEv)p6*q(xVU;>f*y~%Ip7j~RW(7#Zu&&>nq9Z7AYBVM0q^%q`$7A`Als5&o2fs<D8?|nK)K!0}ItLe#my^WNK(`N;u`0yGbziDPU@wtvjs9m!AjU>*byY}0f%^ULXbWmWwIwUP)m3@}plkiTkj%t)(oxy7iw?8hPHpl`r#wE$Nnr}Ali=d7kS4G@GGw2PR;Q>|ypnf5SQs<J@*S}y3j*=qVo&==QLv}#|$aX7Hh<i|=s&xm&JTE8G`H8S?KH>V|c@Xg40pz?~i}mfthbu4!1(p$-LHtL-(rsONb~B7vCFR1~n+tq>^ZRM>eU!uPe5ie*Lhg#FD)s49HdJ)Sp3<SuA|nJ%ry1)ue!1HNer31;sChWY8D4ZFjR>#f5^n$mv6Js0W->7yYz%**=oVS)iUeY*C^J&Zt3d|plyDe<>4yvp;Rd9g8Iu0x3ul)SdNoJY04Y`K!`Sj58v?G3L>FipZh_zQc!_Yj<z#}PF(sIIOt^UR%ow|*=>$|uw9spQJj+H<G;Oj;Ll<W*9V>f;+p047*Hng3hOx=E>A7Rs)?e@^2&_jYqY2P5l2covmI0`4I%a7ZzsBTnS@)Irmi;Ag7QBEVsAUC^vXsNma>8hih|T(FS;tN(gvN2!iVNLW2Q)pdpobvwr%mk_DtFT}LPF=L(c2HjG*Nhy+N#8n(K7hd7rFW6+FHR<OrzvyB<~d=klEp3Cjd>}MU@NeeRgUw5*Iq>oT<v&v0Mqr;?#;Ph4jqiHTIxHrs=KC&4n|*Y$j)^(1qc?*!uk!W4S9PK{SvleTgfpFgmQf7@#FFGJPy7e86}hQLm6xtCrzZ<nY`m+D}#ta2jW`cGM96y(&>fb@*Y7j7-~Na54sGZN`9Pwk3d7rzgirq}zRP!v03Sk2m7*N)K7TK6>`<P^(Kv+d6oTjTtYmPYxN>?(Q>T=s&Vee>;XQnSuINkYsLMbdzio`4Q|Duv5j{qOaH6=|QfI0)T><B48xJrxE{<jwxz6xUyX2JKQeR6nv8k3c)KQ3AWive?Zh7n}4Ew*lcuC^c|13AQfB)c<rsJhsN1b?nRtogp&@2H|KhS*I6#qA=-_P*TpnP@!h-s^Ft!Kg~y6<&Bi_BrzpcczB?a~&SQ%>Mp$joL~M2nVAxbX9>-R@kXNc@c9HDfs3IGG^4L^Ri?hVgZy15ec<Xn#0K9(@XIzs@UK7V>e|=_zxEs!3SYO(O-nCKk1;MML>k~voA?*~tVOnBP&Kbo<7T~wMr#{52q`W+Z{hzZkVQ6}Cu3u%{&r|~bEBxg1sOtzgh@-#?K;=OWOC+ViK%o*gact6@D5ruE)|~}OjPfiDBTCi+{K<m-U^ot0^|u8Yd7oKckd`5iLm+OeL(P1>Y%}U`->xj-fm(gQn8Y@D0FT<IcNrAlm??1!DlY;5Bam+BVV4O)|0`E9i0;6rED%A*k!0{Nf2PTCc`2Ehb&!Dk5cj-}Iem_KENRTXN)qmJD(5Rpk+KF;?`HNQH&tF{bWm-YK1J1g^`&Z-_3cT>Di$fjLOJ;}Qz1*_mRSJ=aJ~8PPol4|R*ydqJK;RCqk33a9QKCT1Wnfk$fAIf!Yp=RXxS*E|4gSYN{^E!YDI}u#M{Ei%;UHyJL5GRl^t0$XABwpWi<v&dxZj7Mf5GaxOcq>dMR(CN}2lJsxFDqgzDmdaN5`CKpFWMf*~Q$eLB`31L?Wj(jpGz;g<Vw<c5d#l7HoF0+wy;z981$FONdUC`pkVi*^A#bFv%TRDp=!JjA{+4N!V&so>?jH@|(d5Ax_l;EEI`t%%*we;BjXz31b<VlPnepI?j^Y1(CMLDLt`TBdBWy&y=es#Ul@AoI;mS%n|kAK8zGpM29vh5Sk#EV!Z0o{pZM(%4pBC+%#Lg6)MMTN<{8bC&cI&U4*iXY*GnXlWnu7h*Y_^Bjdga+@aM;0JuVQ}0-40~NHhXwSCO9n(9Dly%K^Lh!)~2xULE!#a9eY{=3#c5@xdQ7(^MmRNzYq&I%O-8^_|5|Nfk0&FP~by5QEq8SMzXqs{F_?1v38jmgMPAt?Dfj}1m_LuzUUo17(2Q)oOgT<L~T%Hy$x&VVb<9N3TT<&1R><g=bjd2!{cTqm>LjI$^+_vaREGTTLO4zNuup!l6#1&3vyn#S=RAc|3d%-c7vyxG-+_vPg_quk1bh_%lU6^Bo;~hu_%VLGooTtl~CX{7SIU!j_VAApmN3$v++X^Z+()mrpFj!OADsNi;U8Bcoi2WhOt&y%mvVJNF2-x?p@CGw7CP1zaJr(nHS)i(R)Cc-Ny}dxaaDaj{10}_+mDnh-9T~y{bBUxl7>GcW!q|}0w6Bqo3-H3OzexIA^4Wj93S~0iqFD<^EmSBMA7098+a!|LIbTzKHPv74lW3as??@nl>UJ8xysx?AGfX>X**lO0Q%lDbk(of)t1%JKiRl%Q;3*2^cu;c@BrNwJBL#N8C#8-MH1R>R@#V8eR7%PyAYZkjws))&D09#jh-LL+&@i2!GR`yft$UP4rb%&>Yu8f^3l_rs^-&*YlAD$9$BE~!pAXJ278NBL>prcJf7@`1GV_&iY$ZOsQBZaiLqo|<rTo`p8*(fGjb))LG?kelHi{}NDf**3*4+s0And#h!cirmw^#F1X|;C}(5g~nJW>^9R9lW?d}^RT_?e9`J<b*jyctl1^kJ%)u2`f1hM@s!XKqZ5>@KT(O3R@oV_!XTo6AD!HDE2w;fQTU)42ga(Ivyyf3@`Z6?R0971h;$gQUIi*VDF~_|xu^UaKKWabB1LcjV~|{(T`~=2wqQhg{Zpial#L%Z%1I;bviTK%Etwwv+cfNBmE9OAbhFF;wb2>DbjkL7qY|QACbG<{MO7&JB5pTI-OHjFPiCrc9j)mO_)fd~gY&86R$igSt#sDuM{VJ4r0ggbc8_w|wsK&&`f=JH?r<^GF^^!E1#tE$G{SMWpPz!72QV3ab&Dx5j*HjOluOBZAGEs%>+%{e9BMfol%=RfuTx-^@Nf9WIc|;|%t)x$L4UtP~bQr*(X#WT^Q{&h;PY#*wj#4tCbR4yiyc^<a(~-o;b0GsgghnitFzzv88y^7zq`Zgo_LnY=FPZ=yKE!E*4&p=ZV|qXZ-QmV}H8VV%fdCSu0}rZF%_ncWbG?^pC!zHj_@wgOZ6L2jV6PA3@q$eV8vMtv~oN)>P*4J^b9uQOwDpT-nWRzLZneM8FT1`Z1Rd8ey44qdvU%Jh|tfOk*@C_)&XWf~Ez@}n~^3KGWRD)=Jf%FtO83RnYE9=<q6zs5u(R(`4wR76L?ktk1stOq)Xyo$>3;Hjm*d%zb+QVheSK>b5UcFKV^`uYi7C-R7TF3Wo-N^9#Pe&@`SNs%ce!=>+HlO8jA8lLsbOty!nL8g^}zXfGp1fj99wm`tQYK_apj?Na;OT8UILNT55Y{4H@gWgY0i5ARTLZ_(x@r=Tx76jMO(2G#S`qUi$w5ct?lHOg_V1C~z==t(aAJ2{?Wu=b?)jZ*KQyrT%CCgTY7wa)9pB4a(SLT5^d0P$2v%C$WRWjx4C4uxCN-SPRO|4@wI_EO+XB83eXL|IvHGjAhOO(9Amj-<VD2@w5V>Sn^i9lSQNXQmsYW6?MS~#@R*Il96+nF>8NDCdEf;ZqUL#Y&ERkZeoL3aQI>2!00iZ$d32YQa`e99m1d~G&sQYbF+P!3<E{gbk&S#n1FmcE(L>6;DoU3%ga(S)5eL&vpt!2wN(Tm~r&k3(wS_QKP~LtN^|y5}uxOTk8hQsxAX%rw>-R&1nRSx{0ue<0DcB}O!HvA8@=MHU9!W5C9F+#_gv_@i05NMBadDS8qLqQWo>C+g`y*ZI@LOdx9=2O*i!kK>TuotYv4o!<BPvuU??cDvBB!7DmqE!fwzu^XD`@(vHtkt}V5pQHFM64P%L19ez@9`j2Oz#ET6uLrw5>Z-w9Dqikt@i`~}%DMmwX%KXUp#e^5&v4Lx7cf)`n@7rbC-i(s2n%+6tSMmxa7%NXa@Ln}^j#&#;o`BfTUjBh1btIT!qBF2_$tpdT=*Cz)W*`5PZCuKjKZHwR|hJpWWCk%fBbR~Y<z1d(|DdA{&)ISxvx9kBvy9~+<+;0L*b)+XUhaH{7LT!g{G)%D_U@v^%EBCIaZb9u*yxL{(@@%JV-2gcw2Qlz4PwcE=^j28>&Lf@$XLfPd<%!M>b(!p<+%>8H)~&FmPS8sr<aiAhf5*#~vt5RUZo(r@FU)Jx?r{9+czi;ty>SVZ!%M8Y6dzx5-S8jMgKgpo(uqm6?`}+?ek|Z{W_T_-3pPs99yRcsDyq3%k)SYw}ojSyI&+Yl#-(rGZN$^DR+LL2R;7zg&2(Q@($LPYWGg4iCAgzh)u;wuqxRTG1&Bjh7)WE=bi;c){05``n02?u$42En9%;H-^!{P$s>i%9-C&z*FSMARVSh2d@O522|=WEc()?h;pS|IS<nUqNs$vSbnwnDgeK@=~-S3wXnY>#@TnOYu9pF_R@C}8|p8timE564J#vGJE`JyA)MkE>@XD;sEssm&DxkH2E$q8p;hYquz=xWEs60%7s-f>HZbeXCF%KYuaBfgaeVg06?U(R{99K9j#N1sIW}OeyBvGk#@HoomVdQyhW7e)mLewo@P)jh8wb{%5I{$%#V$9V8*x{mcIOnR8@0D?f%EJ<)$wgqma)vXbkH`Z5IJ#e84lHYGGZ{Q+Th9LuofvVaC1L760f_4mq;>uY#fzcC8zLRNZS<-;cZ9(^ZPx|a%}dsT)C2*N%uEMLqwzd2i|HwR74D4bp)$z4YGz}+JURZz*T^>%7dvj7t)Aqi#2X|=p8|oXYcN8`Z4}3Xt1*2Z`D%HF1hH|loL1caEA~0A^t!VJk6EIKc<}4;0Sam$$vcM%IdbEQvUq+fbgS_fp*;Av;hoafw3U__@1(Bwb@wXd6C<43IWMTYX<p~@@NhJ0!smEA|-ut2K<!b6(Au@KoX)OC>^EB?6fMiRb4wBbWDpG07EJBFcU!=-;jMrqH}Z_?x?^`0h~i9@UG~&ISC5R8p?h~Q8=My-T=5irUaCy4hcJ%uZA{wrM3dI)SYfmzD97h<3jRT%v=`6Bs7ITGNMTH%LIxKGAQju^Sg`Z6iwPu580E;caNOeG!&uvWr&+AJyGnLs}6@YCB!`DR7^uH!QH&D03VO*3||U1uLjU1V7NcU2GpGbHS{1TDx)ST)Z8PmvXXv~8JJ$C`?8xV5ym6W0gCm*g<Am+<zK7uxr)Qw16)2$W*Y&yc^l^}entlm3r1#EW*|t6-8dC)^v31pf|;RP7G>m7Mdu<1S75J?j72t*-(u<%5rY<2;jm`8Zb=v=<4&Xs0K8>>aQB~WXq>64rR?2vr2-U~dCT@E#s9{`(pfQ3^@kT`Syi+G7iu`;HMBy+07{QYl4HI^<V;IcD`IOfwfZ*S#m#6KQ(!?AVSSiwi5Z}7!~h6{-96wC&KZ$2a{dg=7s1_8y=d8bq`Wxo7JUENmWsl_b&!?))vR^mgoBX6T9>r4JVtUJU4mj9)8i*8gd`XV?GubQVt<lsoR++cK2C)<2m!}RPQnvgf?<G3qxu3M#2O`{%wRD2@M{UA6~pPDFIrjkn8QkuW7hs;j20$Me}xPg&wK$@u-fDfAQPLUX7%_$SmM-+OVB6I-~ij&UkgGI9zSoKy9racP|v^w95=!I_HRHhxS9W>Ge!kO5}$>QJ_NNU)CCrSi?LppJ;SP3jaccWxoSHVqPKMou24)jtB)2))##*ADr#l|xvtp?g~!<<?Mhmrfh;4fB%}u+ikN|mU9Kw?zIXK19b65I%9*q_X(0JB$|?S9K6`Kq$nShuIaRYg+L<&<+oeIy>s;}ykj-I7{J@R)Es;pF!FJg@2`jR+U@OhNh!zWL6lu7)mPILj3?dD+q$3mxMJ`mly=S?^dyZxT@>c25eXgvS=1V&t!<a)d;bT-g_`?^X83MexmAy_p!7e0HroR!yvqTLZRKPSh$q;5y{2&MW|8axGDKl0B#2EqbMU5}x@%o?J+fy-F4>b=vJTzozl^r6@?Gu$U+JeFZ#nrStoz9JbcL$mu0>ivq3dGwVf8anon(Q<~^x5+whC}T$uQf?o63-##pmGa-C|Jn<zb;<KbOw~`@gYqv+api?o<@gBEolcbSIxui%s<;71*VQ+)0zI!s}Ta@#9oO2e&s&WwgTN(di|tE&Y0vlAO3$k1q$)CKhsmd0c2;3-e%&}zO@)UeO0ED`r4BI+3p^~Q|Jp@NUHAik*plMM%#*dl@aaCl}&%s*#&4-&yP0;Us`h&%lITx;r-zA{6tk{s=MiG*~)+J5tEw+dPz;#^TKQYF0!~I?-&^3U>J^K6s|AT=g&`qR#fTljp@Un!jd1*Xm%8v>Ed%8{c3x0-KF^U+bR?W;E6!tRLl)M|FmOU*JxX)0C$Rr`t=7A)aXnfVXPuII9T90NI!b*&zL5NOM)5mirIrIG(}LF$_>ZPsRSe`_dMWi@hjA+U}RqNB4n)pO``Pm7||3qR8;K3$d9us`UR0~pUNUdjZE9{uKaO=A!e3GFr>qS+XJ3SGo3q$q6k6gW4y+Ea~{9j8P}#aQfpsq0v$)~<^T~8Q#_{?aht8(`EI$2whkwI^D8WGmV<eUG5h8#S)et~S)OE>s-MZyuc^Qj=B4?PrnS5eLT8#x0=2+E#njP))?x{Q2_#1%5{7I)`xfz&NVwq&ZT3!P78dS=;sz}v@Ak?gC3$hsGAon@lK>E}&37VtvOrRp{u|1gdmO4P)m^b`xb&VAO=nBTBV2K|JMtZwcs3sT-s}lMiV!APi#FG<{#ghciwOfV+4eV{<_hVmrMSt0X(9jnaS%c$fK|kg?K=P*MIC-a0!Lp4xY1MawCj=Qdfx6Evw|OeJHzBi&sW>)Bj>Kli20%k<?pOlk*%!podz)z`59yt2-#!JORFuI`)UFjf@I;!Dn_E3R`~5g1=a`SwOl-7q`H*<Be~o2FY9(08NltL_e-&RG(P?O=l2irWzLEOv?^(;={UW?_(;fzrdQ6SL64|Jtf}9%U)P+WM8O8s%CJu>g+rUX7wn1Peo!%BfCq=(qn05rVpdmJ?9ZD`VCbEiVovFud0(WiftM;6o^i)f<#*vGM=5%8yk}6!L4qhy0L-}^4?|#Rm%cs}x-hgcQ);3_tw{x%yz$k*kO|XTpnp1ly3U<o6^Lau|Jl(+f)joo#_^0GCSWTOI1RFvVb^aw=v6rQF5;Gw7jfys%Di>RG>NJTgZV7bF#6q{Vw&|_!2}njJ+Yv6j76MRpT2cm;?5W=B{A^o6de<$t$FJp+>jW_ooP0F38Av(0{4`FDr6SLa%2|RQZ^gk&acThcL%wFKmC30!T?L$5hL{NGc9h$kFLP{n{WS*okUfjTg8u-c7b83fg+&ERm~`<84@~aRWEOs(pY1a=`E^TFMahK8i0hg#?Tc5MdL}vb*Y0q$3(KQq7D`XNC7Tt+8??_x!{yWqwHxhPH}3I;_Ar0{H5T%C6m#?mR{h^uVJ$nt$&QmsF_trgg_W>>>$O!6Pylzp$5HODa{|0c9W!gSn^=F_A_LQ%?GZ8B1jQ7xp5%HC|IjvTEN|)h=@k?Chp$tSVEIowa&qy5C^yH{0rWCUdGJVhP*#U;IyJMb#}145^n|n$SsdN7f+{TTQlq;j2g8vDk7MmOf*0{aP}ZmhM4isoZ17cooe(Z{<Q<FeVfp=BYI*aqASSpph(B3qxGA4ARq>q+$V1hPe+$Htp`<VbUIEL-^(ZmZbHnH?*Gm#GSXz+9OZEUW4|>=#`b7cuU)<Ab?e;p1Y@Scq(|z~<rDFWwD7Oj*O3yy?nr>4Jw_d{FUlJMvIOkcH9!Y>&Fd&ILz81vtBPzIdtGAJwzu}6A(Yav=OBAhatv`<AVU;tT%)X3bd4ndE@CH<ZGm8I1|9gNI1ff`GX%j6j<Y;O_wU&V9wPdcv?}B!SP&LauAU&59>ir?6ccUs15Vgvsh_QkAmjnQ56xkM6zD<b&nl?2RM)^GG)f{n_C{77CV3wx`1H-KcA@}i<p8?YM}*<H1xl!;fL{~GO9Jaa@-qqQiip~DcqIUg<j(CEF?p`caTV|YWHL462r<Fmpsf}`9k@bg<a)xTYt<)?1lSFr@SGCvot8p_2G-`4`l%1s2N*1exRMk*Hk|}u0z<~CJY^XB`_MU~zN{j|w|dB-WNXpXyQ8S7MmPy(&ij9GJ-xbFo*}n_<BAO-<}(}?u=FdV#M+s^A|P)#8L^~bur#9)#3@UQ=Luzjd}Ni2owAJdhB6h~m4jkiMoNgp$`(kYS%$}$PHO@$6m#+e_z{UCFh4X>j8$qOxW6IjY)86DESET%oUyA?gK7XKge4Ag1I-wKyiZ-b3g@d{*@;@_waA3{5HibyLENb-fhf-u`Vo?O1qmVSS>_0W2<7Zdw@nmaAD5TH6~s1arAQI!9az_`7H7F@vnsN>s6LlmWx;5~5461=2kLsqblsnz()&QYhyrhR{ePK)L>(tVqxlz((SfA1;?eoEMXT2qMp|j=q*}>`nkj?j*8nmL*bSQ2XQ0J$NEXC%QmYMFGE@$Q=CwOoa%4VU?z7P;Y|M;F#w?WYh4fG%E&>qBvbf|-JG8Z=X^|sw&aOwgQ0n_$DD-<Q0}c4d+MeAde0(o_%RqfSD6kj^<Tj!>o!QIJ$}s=y2Scohku~&L5u<5c@byj@MS7Ju9KCO4=ph(kYz;Vr(fq7A`0SGdCCw|F;4u~(qss~)N=TOmzVnoK(<;Ow7Xd{%IIpD1>#6&=;Iucsm2ci}%A!imjv3lnBTp6~u8`ge=Ym0kt^&$hFM`m|ZUIcMMDo<bWXH)*I+GtCIeleJ1fN-pR6>pqe7)nN2hkRWdfN6;n6^)d(c}1Pq0~3AB^R;bW+JieVDG4FsP|(O&Gv`~$$mW~BGRo{6#i6)c>F%qreb%f1j*G3>E|@_eHYAS$9!y?We|k4B(?fX4jU~8rSB`9LA#4eCkjDSW!ahc7CVWE7qq6Drdc?pND<L@D2ax(GUne@Y{ow|%Ldr^hkA$+Y9an1uW$BN#@*fT4B(hVa)wAiV^}G(g)TUEaw5PwQwwppTqDJmLi%}697ZVWs}~VGBv%}{WH~^PnZ+{&1paVICLnlj>)e$*0)!k}^&uAg>4!%?*q=mp90|Zc!q?-f!BFc#D}U{e#sSlzVvPy?M;Sq5)yJ_9xWu=X?gw%2+z*Pcd+224Q;;FB!-b&}OOX05(@>OXkI5h}`?>^zKiu)>I_QqQTBtaIJBV9v``{M=m$fJg#Sx@WL|1-Qq{j+!+-)@ZLSTM0U0hdPlJQuZR+jKI>u=N!HMuVE;E%hdL;v5A#k8htKG&<4v#Q4i<<h^eQXear{fXT-74NZ<TtN|RvYHo0NRBdy8hMbOk_E#(1a0l0(?sYw0}%=eCCN{vS}JwR?3loi)-Um<1juJoF2a)`?JkZdDEhLXCJg_`w}K<$a8#VzJrIHKEi-M51^cdN5bThL$HdDp#owPSVk$5X5{EDwJ7r183NbBq0BjOpxqD86sg7kMFgFjt)H_&9zU*iA<Fta`SV<+m9RsM<Tzxu>8a+|Nu-=R)dieA~Ki%oBs1ne%7o1?+zs<I%D*ncEvnd}^xjCDhMjI!9o~YA4a-)P+X*vaHCffsG{zh)IK4!7{^h#{n)bq~(r6;csD&i^+s5kz9Agj>;nuHX^DQ%0t3e8{(D|vAjd_O6rNV$7$Q>}LRKFHP4%7hTINv&J{AvS5}*zHbVXKGVn(gYaa<KbfKAzg!PhNE(4ACGRV4&5j$X-Cr}eozheg*0Fr<t|~XsG-I$`do>=PNi!A%GaThjEGLr5%wXfsbAJHuB8My!xTO6!lI(BXon4KCV7lm^;0U^TU$K?XNoo-p(=Vnbb!b$NinEv814$QRB<$MPDH*c_A^R`XWnuPQD>V`a5chT+|5hTgz{&$UvpV{>k@_l%-#x3D#I%cA!opB0d<(Kqwtwe8%(dLVjajaLdF0kUmsO}AdJ({&!fsNuuPK%17rKd&FJSF8_QLS1Oi;g-Yf}R1B(Zd`O*5o8G--pqHvaDKK}NTXQaljXEg0(r;5gvWTzMK7VdU|oLtsUk3u#|A(k=;EoiaiUhK+=kleNqVLJ#wb4q6OUN?u%Jj(X9W`g;B@xFl?ieF(+?<ZrOT6$lJQ=!3yesUd^65r)4G+`M;(z!(_|J2lTnKZ0&-du0`i*H6(u_=E6!|B@VSfd$Zi(Pf#*?@D07|XT1^m+P9+hfNZ`{{I;xKc?|^11%#+%6d>_PH509<~F>&W`j3fF+~{Dgy5~cY|@B7NO@U4+$dqrPq(K1DXSR|Fj5&y2hzNE=oAeKu2JlkA1UyYGg$K97&G83;E7HNm){W0O#9KT{8QrvKyaG>>t57$jV8&f?qKFU@?<~MN0elb!o*pp7X3r%LM@zH=U8R-_;=?J2KGE0K91P5tr5qq&50BdoJLuE?>5<=Y~KWvNxIWKttW+LjW=VC_o(kS&xBj435s5>+Gw(t5#MNWQ0s8+qH{IJ_8r_Txxy5@u_jCNzptrzH+N;G4jNLVa8IN$zz#jNR0i!DHzb){q#V(Km|$~`-`htkCEzEZ{>AP{^AS_+o{e?glRFaj0o8$;aQ%y95upcK;g|Lyf{vrxkF)FH6OqVzUvW~xZD@Gw21)j1x$q{eQ8*eX?Rv_vgLRq{&d|s9uN1N7n==3t0n0~7doP`tAOn&AdZfU6}nf%@##|vp%kJeF?tOq2<C~*tjr$K?@2C(<)(@ERzj37_`(s}_~HRE38eT`^%?C<Fh3Js!jfj@2)zxVxdQQ*&qzt?V8+2J@!w_d`8&6y8Fp1V0A@}3jr^5kWQP|pIe|@OU}Mrurs&3KjpU0}unucvtrW{|l7X}gfpl4DY<icMT@;~1B>KmfG+3=H(Xwn`CA)40AsS&m=0xgLP*1tvcrbYy9K1QbU|D*8>JyDhTB|f<wuO&>_|T(0iEBE;=W_Kw=w#)Qye-jp|Mhz96chDR8vW1X2RJ#IE%1&^emvVu$?fYuRNaPb9dpD4RMsczlaj&~J$4n0d36yX1YKq3mGg@<Bu*#&!5XCG>%gwPaN6)5gp9fhLrupt>#qfCt;D9UGHTZdB%uNL&fP<3R=+WQ!R!|knUiJ-wUv%#ivDdHkJg;8S<z>6Gsw$IbZ@3+&MJ7h^RXd!u)ZaVsD7jt1I=C{b|1aso8N5xbYMzTR*F)@Kqerl0*7dEpj_3ZQv>c&;?FvxFp`>>i%WVJ2w=mcVMHL<d~9!v*n0I?>jL3?lU$Q{U&BgGNW69CE=^E=?KrJO=Yf(_TCHN@LVdf$d{&Ev%~y$&3(45w{!eliQe`E_yJ5-<6FOX_l|{(PshJb`)IX&b1*k&3s7d+(KBlS>nLm}{-q*Q+atxypO;Kkt4J=1zaDnpSEbpwQdiw;p2!3u~kpZKOQbWv86`u*sI0m4H@o+Fuiu><kZQKTV4Q4%)YP_sbvO&^gpyA5MV*<gW&(@|R<<GVE7ne8(T<%XnsN5an0gaLk@Yr2j4!-tM2U55TQvOytY#)k~n-03MUZ^A=wPA8vvpSGcUs4@Ab~#%5j6|uHAc!K9%y4WSJO1J<aBI8$TcFwBD_4N2gFozQV>8rw>p4T9;3AUF5M_NUQ7!-`y5S6UQGg*y{XnWv(4I%f55R>EorqFHQM-;&(m*s{PdoW#He$c^Y(fj&6!l;4a}MQKlD(jG69%QVz@}ZR6)vF{;32<V4}vU2N_f=@q@PU`6v7vBs<oCzjiN+};aTXm0i4EbB9v`xLm$tR3d9^wJEb}=1%9HUkOxW`9mXXNSXa!Ew`>-M4V-Oa|Bh!Rq>?4;TTPL<O=dkOX*C5Y-c+|#dpYo{fiRk{0bn>zCrruxo8(@vNiwJ)n<ucM6~kWfA&Kh+P7r!X=o$ko)Cu_~4t{oN{St3dH?&ug;@Sp;p%Jql4<xNj;8w_Pdl8ry^B3ZT(ua)3Ep<DHc=ZTG^oJesE<z>pri1{D%GSH6Y<JNZjQZ=qhL#B3gUL_5BjfxwvK%dP=q6<ghR#2Jtb>3^EpZoj3WY0U7W;)#n;R^yASWX^KGj%Z0fEFAKCO0G-5ErfVQF3wCs`T2q31=W&|*IsX}&q7yrR<&RZD)zO@#W45JK;xUnKNxH-s6ENwoy72wHs9_unMKZa$c2$M7`*Uq^J3GdM|r$UC`do>qE;=FE~*I&`kh_4z&1VW5ODihKbL1$JW_GmHaezjtOHN5022hylUtuoAP=a?75;x|Gt?AhCo_vw!MB)a%vbn!tbYT5UtfVMcEcsKbBq6K^n;gA5i$ECTE95f!_l#Z0z9^|11!ivMP~2U&HPBGt4fMfvY%@Kpap0-%tBewSF`zHBRuL>BYqh`UTv1qPY99Cxl?oEr34MYO8eV#HNd^Yg|0@AL593bo!t&$II@)8P%0fH41VPw$nWa#g;V%}~QVlSAN8`?0tQ3N++eayOddNR|zzqCF)tlB;J@rX*fBy&E%*bvJ6bg<cdMq+$buXMq(l0_C{iT>OO)5cWNah%i)Fwl0Jn&<#v9clM1WqJ&9?H%uD!Kjq`~Bf~Gf-0Lu-eZVq1$NhVgM2QDOu{D`@W>+yB@Z4yU5bN8YVH_EZJh(*<elhjnt2bG<Z}2Tx_9J66E2Q>7C=O;dmiXFCYdM_~iWQ<Wlkn0KvM)YQ4j|R3{*yrD^YXFTg!;GTC~~$21|*~D;=qzKxh5}Lqp3;|Z=VBmmV7?4AM7b<#G)VS!kDuuQ<-A?+M2-{Ur~5TQWCj(q36RiTx_<*XM;7D?^xKl?%*!sJ4M7p+(OKwOVkDVu(BP;ew*brb5f`pDcH{RgGr^Le}>hk!1?BeQEI6y2YSJV*qfCXVG2$EhW8<~*c)L)0%+;0Vg>sv1d%T@1i+%a5RInylSQDE2e9YAf&<-sd`LxAr7=bX_o?kN*?wPo^O`TBa}CG_qsoQ-8ku3Tc`LRqOb_$+Al&)vAq{a&bXBUzW+lZL3j#EfOU;(|0*H~&Zn+}EuwM-&8IG&s66pd*R~6&{XA!<*C#vSg=Ve65!NMSsPg~x$UFD~M5M>?TSMpyUdad(XUW1p+46F=<?r7jxYh`DEo{noj*D{iQ5YuaC!g&fNV9Iqd5n5AuBiu?)1UY10v;`xHHp6M*kpB@x#Zh#M;7#i?CW9`pPN|oq$e}<e%2Hrf0@ZuH4Tdl(ZSL(xqX{Q$4+Tyt6rD3|J>E)DBE#$xBKQfqWTg!CN<P2a*(-*uqNMp?fpfgP*AqsFPmfX8U4YQT5<a*SsCc-8njSW(uwVWW{M+HMzr>4#yshgsg*~!}3g5@&Hr{GY`lL*RUtJEsN>b4S-z@rIP-D8D;kw~|Q^*Xb39$&(3$cN$#`*~4F@)-J#Eu+-MM#xGa5QHcpeo7a#Ng>z^pg54y`D|TnxT%REA!-J<o(b~x{Yau_HN@irJwc$R{`7+hsZxRzuCIZE11r75&MOSIY;221k=bG1xCh6D&T$M2Vq9;sTcVBs%lkJ5lEr-jR(@s<ZFxmSq3~n(&~C9yT>H4dlNHy#68WVP0<hcV2~sGKTpXSDnXJ}k?Mq7@SoB*&5P3JAA?mQtjKzgDFNXOKYBVxDTe2uk+W66djEk!Jw2`SY<OnlM2dscRN)4y1KVy}ds|Fl8l*M?6^U#GLiqmx?n3hzLXAT-WeuT~BMza_fe5YenT=3@Khz5379ezU-2Q{)(+I7v8XAM~+Urqeh{`I(ip>1);jAYf*Q%s_PK}~%6ywD5Bg!u%2-ZXeRyKtBf`5^&gA-2vw0ux@)-z>@wzXopMlQn(L{*wALsiV^bi;3-w0=&k8W7>5|7RR`hh%x$fY7OTCtK6t`_w<l#L%%s`a~Ib6HFvxtWAmrKxjtb!a79eR<c0}yq(%@dJLd{2B^D}@!dJY;Rz!>=E4npv45^;tjGc?<7g;AAZtc#01N;OU;-f$RX75GkejbSd_?<m)6mfFjiEntmJw3RP9xhqa@UBy{P)eu?oB%*e^Zha9JikU27usTi~@fGcmfY99Iz!g=A7|48dwJ<kKz_449KwIXOz$frc|2=zHB8?U220CVL2NtC@KX&?ZQQYs=x(?a;WHNEG}S3E=*`DFcX=JgMdyaG~<NEDJifaWdbSh`zH=gDBnLo+0Y-(_#_eug(2QUI%j;C50g%!*DTtJPQ(_tL9?i;)m9hF1O}uHSu}WcE*7p-8jWTG0~Q|(Pqipc1TQ;w>yRAG7C7^O1p=|~RyFDeHfYdb)-i#!&3HL#nFf(nEx5;`Nb-sFFwex;{-du+O{HOE{~bn2`@P1N#s_7lH^@GJ@b`1l3f@pRy%~H^HT5Iospu$WTG6bouSi9r0x60zQD~P&ZH>w7@@AE~Dn*9M(6mg;RD5xX)uq;=wNg<P3(Sz5%BatYsK`A?g~~&*yHP#)eX*!kAfu@$z}qeL#y~N{@j2OilC;5p_|yf)-?ZW3>|&obxhO6w?+i4_$5ln+41?m=aQ!)BpKS4gy7`0JcnzA~zX{`?wrct~RTL6G$=6<VmBn^#Q#&#E#dNV^1XXGS#hQ@7zz8@i#{y@TmmLL)0$Y46ESOa-Fw}){KF{N0m~+pc_H5HvXm-&>!+fG@mBAQupw5WMh#I2;M%18+VX(t!9*ImQv;5_3u$#XYW4GxHA%!pHd<Zh1&PtY4Ht5=m&)@tt-)}y>U+fGKuOq|a3g^iQNJ9mL_<&AO;0U34U`ap6rY=5yKD!&_G%ChnfFp7t)`*tZqyY!c@1c9ebF-~jGd-{Q$?!H@s`$`oDh5M3U+i_6@T^W1omVe5y_tedNsq&RGES)-*uS?=Ec(P`_oEYreBJUL-T~wei^29UENob7aI^4U>k5$qZP6B+PsE$eX5-oe%<%wYL83L%q4;oy3Eov{b~~gI0!374Adpl6(vY^&NSVtz-ri1S2s)N3fjRXr+XUZY6kF+B^;D4O-f&h&d*e}yNt&&Zt+=i`TM-Dn;!4_7x8C4442ywR^In9-@_d+AXM)X}zib#4qaBE1%vI=2RF|zGpH7uJQ3(EQ-jJi`t$Dp$R|p6OY|98&jcPTJkUEaNnR4XsW;i*-z((EJ;5zMcI2=1L5W2Fi)IO6Fi(MmIx2qLt;M4~bDha1Ut5rEz3#5TWl@{PIYp{bcQh;KBuGM9kDYe6nDT+m`Av*}G)T86wWh%NTeNt@BO2wKB7czV@Xe?9;rW#lbqHVS_ac6Q`;jt8$_C|bc61LqZIVVQBW@gOsMAgql!+fF`H^msr7g*J6@0wPHD~{GAHuZwrM%rnu>)9YKQdJEWt}2B!6*sx4UTnp2+NN$Qy_fE8wNt53GdrRv#2n|Oiz-!`_af90PlW*k=i(Y-xo}lo#ci=f84Bn?u(ZWhwJq$pcEzp=bzd&r&Ee`KoJ4KOArO*W-DnrqW^$Ldi8d<~IXJ`)%7kTrRn^Z#h(lGQX6kZKMH{tM&>?Kv6Lz#Dl~-L=+xl!U5(m(!tsAYXwIZPbI(*qE*U`T@&qW^n8@fm6)>F3jT1d)@&jx-@_VnnW*XUEq3y#mCk{n=I#?ipoG|>j9dLS-Dk&|4sG(yQgVQ9h^rTcI8p6|s;=Yu|9ZJ6CqyV&m@nOVcr=8Uw(_rU!<_};w+4$(Rs9f`x?M5*%LIY;A*4u0?^gy{DqK5?hb@zh`bd<VOXlu{x)8E#6^D?BFu_Do`w{6oLV5EN$tLuW!{H{z=78!_ERx@$4t$LvyI=Pj}%*yc``Oy5E|p+?lY8i`mFrfZ7hx+{w;$UpVpD1}-6ydU4@3EKk$W2;D9m)C^4&_ON+VK;=j)es2RsZzJ8)#19~A`*7aqKL=V306NGn}2#SI~Q?aSA-*|Nb0oXkB5RQOEt0^5kXOpr4~Q9ejwCEWTN7cU`qoDDE%LdvQ3`FS+;m_>iQbhoyi|V4d>lWRqx7Tdu&EVv=(nV&uQ1pcs^`aB&q|3T5-&7i-JZJ^D%X%kT}V|LH?>HLJ|b9;DQSH0tWyLfFuB=)JiME?oy1gUC-X|Q7u)aJh(?B5g?eO2yw5{VwlZ{Xf6V~ITQiX@KlsqBMYT+)u;~*zpNc;qC6f~B}`n@jR+F{6jQ*sU?O(_N6VHA-h8V1v21GHFi-|)=fnaV3vVjML=7bBMxtt1(;7(BU1w{><*FvWSIj=vy+dG&tk;q9P_wybaq53-23ZP~0xd|V(|Lbq7V5$)UTM$x6#9GK{@>BPudlT_k>S30T83d!BHIOd)hE|LmN`cw8Et@#w9-sI|2dyiXRyC}dW%m@3FCGJb=M6LbpIYh2c6TOQG(w4y*Ib>_g8Disv8-Oc0)3v>~8rUoDH9wajo?+d8ki@VxC7vMg;mhJ3cDp6XOKia{K;h>fM3S$VaMdLO#@o?f1gzL%E+ooN<@UqqoSkP1|(AVM8WJ^~4`P@3EA7?4HB^q+uFPhds76v6h<W!o{P3t_o|7KOHcv&_<I!9EyuZf>7GDh6?G@sRig8U{PE81Oap$0q{E9^>p#Eo30n206qpkDJkMAB*GyxRWq6G@N-Wj0<~OStMRO>u7TWIqSho-sXDeW@c=t|b1mKPd5kuCC;D)m-F){a=G9`+Y{<Ik;GkOQe3Q5{7emeNhc^TxoAR)yRx8AncbcoZ4g~gK+`kzi3~>Y6u)&>B!llS3dET^fegg3Td7Ha@?Zu~ZxgqyEP;C%=uA6l7MVIaFeO3yvU-RiF#lR|_Klj*+72TqHaY~2YD0O%EXm9&`e}?fX4-|?=I@`znZGTXZ9i2=#ALPR+amhqZ7^!T~eSI<~jQxHm5{Pfz?;kvRx5Hh62r`IH@{oW55(tvR-}LxVO)2-k8QW%}EWU40_DU(C$VoSeH`Dy@Z?1T}x7jQPA)UN->7F+FoSi3Z*<N=`pzJ7{cWeLV8V29=ZcomhlMD6>&GX}1To3np@jQBaZ`A4J!5KP)fQa03U;BN|pid~FQnMsDUf|bE{Tx=a*3WKFdGK!Ra=O^Amsy87=k?aoA1CxAaZVU1l9n$g|L}o(7bBfee$EI^9?+ghCU0tl=tHE?`7qJw?8Z5rp|_7szU1#VsYF624|K+d_~d&SDW;QQB14BYlhU*u6H*6%zu3;tA7-Y|m!-lM-~W^CE-8h+mJl{<@MUuoLVoY{H#(z3$!|IZr;M!|x;s;UuEB58C5(^xIm0%s0|AH#2|T37^k357=(FVJ{rW{`_i&?p7@vK5du)!*IcctEbLyi1vGdu51wIM`AG2)d!W0#T1D~F#)b|KJn*m4=0D~|992_bVi6jz%G)==O(su-6iIWOXgw!}a9#jz_1Pvv~7(gHZ128g>0097iP#>5&!}$CKUwHt9X!o+eAQ$*ZMvFotiO2r;exiAH8VD{2Zjl=P5~(%==-gad;-%5e9uOh%_F>D1gOIXJI|TKli3kY*!#edZ>foFA&v{vDm)gDYy27PYNrmc+OI(l}$41@-z$D$An}ZbOwKibjv;-`@2tJv{NLi`2fOQW{-(g{pj$LacaSI%xjW>{qTw28fp}kMOMHARHLUc(;=WtFHUi1Yqp)hY$%mYrD6u3o5X*D5ZpQ75It{~WIF<0cy0^X~Q8Ys77KNsUQ{eF>-ej3Pg&QCKs2cftX_S}s#85idS>j!Yosfx>_8rj8PJU4tHE>JmpG)Dogys{f*lix_gr7lLA_1*LX$=-vi_8Du(SPC<I7gJpREAZSbt8{cFVZ{MSf19E}<CNzsa4BSO+kiy!Zcx{6gV|a@T`CKhqi_E_VXcIvps>2h;v5>~<!%{l3!)H9axDNX8UP=lSgn)t^_+T4s}%?&Df1J@RoBwjYCHdBUkqkDcm(cMRa%|7a}!JKub~H`E8y+-Y(f0OtUsizaXK+sQ_=5D_gO0TuAk~I9uKYP#o+*xusDF`2JlbA?kWy?w{TZYN%18J14zAhp|j}35-Nmc%A#FUb36}oRqz4%Ffd2ogaDP=y1p%*ZcMxGK*K@X$hTQ?$7}$=4TlgGAg#)I3qT_aP$7oTf<ZWWgo63w3{lNodWK0C#R|<KZNh-uT%5>F2OUGyZEGmD9k}zN97~wC`nCMr*Bf$-%CsF!pI6w*ax+rKN~qOJ>E-=QO5!v8tY5+32bIKHFIM(^tXdKS9#-=+Xfl0DbwU-n8FsnSG1)bylDw}p?<E}NBX_yQ^p(5o+!3}%a}2L{vjTGV>TUIMXS&l?E>XP}w-@H7j!fA97&9WkD`{VS`k_diwED#h%V2X6Z8wOafnID^B*$g~kN_Mod#QAqFOZMgfC6$?jq4o*bE7bH4c39n^-##?G?P1K0>WXC0n-Mhs-ik=1}M}C%2WlD)7NH^oneepI~!MYA4vq|499>UXzmKrEy;mEc<&Umq{FJD3%N0Eb^0iRxZLmxVUS3*d=s<0J%_w3h+!tD>RWGVP!`EEFwuOh@S}t*54nxB6&-QELj!^voU+UlQYI9K2^a6Z=+`s}&fy(8mn{8frnTkG$Vz&fLmeknEjoQGfp<i71w~!EolNVH5;YGrXU<2<r}=tqn(tI65C@VRC_e{J+6K<sn#2W#rhecvGznC!P#Z%75MilGf&*PBo87lThrg@8_7T6J(^7#)Qzw^qh1TEYkv2)4?!{oOhu}A{NjrSdEhba%Y)Jd|_2N=qIAjWsimsWGTlOUpB=@!#l&up-@Jz+`5w^qs^*}7J+sve<H<Pr|E*3PJS=81_z+@j{BiV+MXGoP?$jbcsm)aaKeEDL7jO#I~k4D*Js8ZKeDx?1UN(d-0QxKE1h?VZlZ20pFGd$G~qE%oh$u!CFJI#LBM!Bgz1`y*f!Jv0JYO>{%aUWF}?2`=>#w)h%^pE)|CZE|wVF97C=l=nnaWc(yuBmWw?L%O4U1zKoq5*xX!x{Sj3<y{!G#Mk=K4r3fCywq`d^^>fg3zT+%vvxUs}|_$*p$)CGz4V3weendlLp)P6JZ#CynYW|Md8V7RZX?DRn`~T@43k2{3iHBeoOCOljT(Z+!oKt!j7=&v1fl7$AyJG!+JC%g>10H{gVm?)Be2`K$M8Salyh10HKeQ$ZNR-9J<9?2a}eRJ<dx(q+~ggNqjAO;wl9{X_-CZ;L)V6Fs0hinh{znkdJ>pb%t@v>ol@3^e*FTyscbmkDYLwRfQY39sHk!IC);his){Cdh%jo(9*^```#;#>^z}o7L=D#lS}Q#wXFn^&k<*ne7ZfJoBlD9TNP8k2TmjMpt@+Mzx~LHomQx=c=6_>RiO(~mbVZg?KxVi`H+>P(Hu2346GUu>5$GpEw6bToCjiyH-yS;K{N$SvDaiR2nBQ9X4NlN0#ktJU9jo8o<i7#>%)Dp1Yab)!huEGPs|9(^9ui#snjnG4&(?{va~Vh%qbRD)v;B)&yy-qrfFLk&-I;ZsDL8MaG%`Cs%?8VGLV3!6~Z~qnJ=Z4gAhH4Vm{KB@JCA@UfBK1k*p%qU`Lae^yj{F8?QG`(HQNWUHt`*PHiN5DHz=0o_F8^_SKkNiMa4>t#It#h1|2%DE6=NB@5gLiN`y(l(%s_TX$NgczRn|L1AJ$MKkBa3u(w@0p)qcF>nYKN=Q|JeVvwUfTAG*Ybt|V)!ALih4(B;G2(p%t(17r^na7#u#nvetNX64HrmbAQE@$}h*oB=lH{yfl=(6H{>?#>UZ>t9|NIz4W;g%yG3piT=2zZ?LO0kD*h<AZQWovWHxgUHaSw@Q2ZD9~&!>~+NC0b~I~3)64b_5I+wrYl4jLUXLis|q2~8QNFK>=k@rf-VB6s9Q+gW_*yjG~xNM<=jM+W)Pwi)R?kpa{;VWvN=L2%WClpI;Za+s&>hlqbTxbT3GNSITOloV4;7JIeu@MK(uunR3oD+$>Yyf;a328v{JaRT1nFiR(%05ybgA#~16`VZs8pRi%9=XV7>mbdZp*n~Y=f&Qb1*E{sV4#$V1NCHGmcC1Bg`LL-Qt&_NkK?Dy}odSO;d&Cq_WK8Ukm2FATJg?4gk}~XwT||w?y$@T*RSFqba{d+>j2e4r%jg)YNVj8|3&PrEul;1z-i}$DL>_A~;EDs6`10iQN;bZ%&tVQt7H<%wnS#>96YnO?7iUOF<ROqvq@2au`a-_T+ndvz5U-jXVQa6$`_nHvQ+!P01H+iuX25qpjsfL7VF>+6@NFMzfa?a%wTXXdqI7DHJuq_{ndaz&3A>jExrEGkOjz4cUJk~s6nru|fsKhZu9d6XgI)!ng>?B=!W_w$wPQ%ybKX7cEKRgD8*t)7O%VcNyR!B-usv=@3N6D2DltZ}C*ei&--h_2kq3isA2V-QknnL!&!f<t=i5`Va%f*5b65FCViX$?Nffwq@BupCAm^eNDUOi;89tjxS`2ia^eK$WJj=IOHK_M<yR4@c+CsLSY+lpLbxr>)84_T47Ry5;2d80#G7tPFiphf{yP`f)Ba-gd{kHSQ#k`*VK_<^wqa93$0WMQrz5VeffMq352%Z-Hleubt>VGxiEah8vyWGC92C8>0NaaB43?o!TQ174DrtCJ4Dog2E<;#x_X%|NVFD{tiDp{c>qO#<8Nl8C&k!}8PEMDP)#EMYF(xQv=KZdp(@KpnBWQpT~Y0nH17NC2IP)-Ht?z3xXmH2|YHrQ&psb4P8EqwB`O8@O#wg@zypa@vQ+DO#m5<M?Yof&q84r#5)_7y{N0wXPX*;GAo&sjsRfOrqi?=-VPZCI}BICx!`P2%@MaK;|mybN_w2Wu(<;u<%B?^Nm-qfo(w)M6c>h0_Ql0vF7zBEyk8D<A@!9l^`MA{a`rNYDK?+!eaZ|Gzkh=ofvnMAShT2{Uh0u3S8HO;1q(J0_z<qE1dKnPO5}4<C3p5^iMqnvuEotgKEys!gX4`X!?Azk}Xr1C$x}EB<##qE&QAqPHUTX+arnQv@gqPP|+kf-&PwAuw=_0jDB@_d?rd49saH<Fnkc275)^_y(v5F4Q5Ii|51~Rs1tUIMxD>FNxFr;-IgFV-a>wO`rzx!!}Vx5nhga8(4yw6EF=+_x88cJKjq6F#$*I9o*z+-L9J=NasxU2C@FZK)QA8g{mrj;Hwz?+Uk#@PN?zbtB*iJc*V>&AgYkMt9&)W$`os&bM60q?7K~X#3RYkVE!}d6=W#}$1#k9l#$+ML1%)Y9MpnI)4XiX!!3nJ?sR4G=T&u%bVRT8ERkQ}b)NCY#|T+Zh$Y6nHNNt)QbP$>B9BhbEH9<>yDC5cz}Ehz^Vb(9WODS^Xz76La(g_*)l?R~;-bn{0GC5@b9N=U=JsGml~jDiaXy{kOTa>A?5(+gYPJX5S8t_LZE6?5#u3`MTkvi6>-tY|P=stb+D=T}dqGpQpW~Q%$hkEzKC2b^1kN~l76`X_2$vj*u-dX9TSR^ux!Q#Fju@C)+D6<fJ?roQkim}ypv%ah^`A*-i_>HbjreL+9{E47!p?C8$1Napz&uacGX_yZbRu^}Shaz(f5Fb_0!=kY;b5J!+pEcT)eGD{l~2FcklJcZ)}bWDQ0jLbX!Q^Pd9&dLnHNOlUm=SwtB^hjdI+cTQ{A*gq-;PuKZAkggJXM1YE?QKT$KoIZ|9yuv9P5zw(03arv&;cnsxbYn6d@&|MlH{qv&g&AdqY(5+*0*Te3j1%{fP>QTwC_cGP@4oP8hpr02}c$p(~{=Pg;atrO3@KAvB*pYBh1bo?cYGvyB%^G<WJlrKkw0OWd(knR9DYv-f0vw$aaZPgJqoRt|$y3t)II^aVEF7nPD0@Sm|u5$pe9>6Tp=*KL0wS6@zAbtNKEj1UxcTVuRyNPmynU6Cl;PnAUh0L+eLCha8@urf#rxFw|A|x_cSX--gLlyk?Nxj@F*ClK4<_YNBJDrKF?*ZwJ@l?QiOP)N|z%(QSNTe_;*5V==^Q`*kNC`5B46O9n5#KoY2~eqvNe*FHVZW6O#NggIlJFQ;K~J-!5WxgG$)r|-HAtC92a<5>0y;ihZ~q7XUYPVOOg_pc!N;RBeeGXLO3P;OZYWn~2l>%6JP#6(@fRl!oTdg5Cq;ZLA_jw3xvhj2s%{Z0L>l0_nHlx(4+ze$;%mjJtTM%daT{p(q-VjPNR=d=Zgm&46_te?#E1#86Opw<DLREV(wr}WBT6N`!U2@A@`tV7f=c`ibB63PZD@yB5im1W?2tzzaR*uei_|5k>w~eTefI{^T1uMrp~W!fSVLH%*!*lA3?fdbLHOG&q;`yfE3#x?6!WCYVpc^ILCV+6`NOvJn1&o`&L>~WknM*n1u0=-Z1RI``1Ss8d$bA~Q{0ZgYB>3jH%9F$Df%<^*O!%K7F|n&EQLHFBZNXb_ZS+sffaU@>oE~xr^9oL?2-0@76>0#!IyaZ;pwwWa6l`IV<U~TM?#J`-}W!Gq^OAPkgyk`1zI#yXkYB!wfwr0FLnd^1%<@2rZ_;2*c%^L_Qu|>wO!fS@&4MfrjU7CbceaRrBJ#1><xYSZT!c7s?6(IF)h3bY$h8(HY=m*NK1?wDX|!^OyFO}j^U&eZ}Q$K45QmT8+)6_gx?4JiuFC4g}OTae-mKHmjI@~MoHEzL3}Em%guMBSoQS00KI_>*oo@#Xmx#ELI44-W+gY9KPE69DxN$nEEQe&1Gi6ySHIiJ3HIEhS44XY&x8?3ODN*+W!S0<Ig;!|*u%qAG<fX{+mzJ_7s}q(+_+wTSW$|CIi*i4F+`k&{OuZ=TIAns3Lh3n0$SqC{uZ0SH^o=eLzHA<Fr#<jxk2zjNo^T@8OC{q42$-QU=>7Gvcdu62}Mu~t`+@#L(9nR%g%W)58}<XR2;s`pn>4vD=iowOftd71?E8#qYC3Y+A#unD};)*p|-5NZFO?nnDDmIoHp{*M1I==;$5==&J^#|p}-d@FU${&nDVW(JQRU|D?ws3*zd_b?Xx^DK{%sJWa`kN^32*y!p^k1wJWpu0pZ?FWh(s$r}E(4-*dVaHIZMin>L_d{QV)9ab7l|+;L(Bhy!2}s%fXW=}aS#ftNKs;8Vj94e>vlBsN#%>|W*27ne?tEbnX7%#xW7Y+^gJENF9&h4Dt`HOR1@lp_iwG4jrNz7V6plQ{06>BpCe10zEe_^~~Oj*&;=;PQ~PTH-p{ha{`>UA?|__r|kiiMZYLr5$BQ`(CIi6^q=7WY7`XYp^9!XmLqJ3(v({2#%gQH{MoN$7AcY6!5Sr;ym8OF?rzM14DHaD$%b^z4J`t6OtH`7%$5}l6ycCa9)ZH(zQ!n)rDh#xDcM#&b9@4#RsKkhR#4)MGJ;Bf{$AkJ(SK-SO&38k6x@CBs$@mN?vZ+)zq=c2#1jJcECD3a8O(2Jb}abzx?i~MYfLUKs9eY&<R6pK{ETVVXRCCzo4;rr`Q{Ey$Q@d?@t%2+({tluLL4exaN>j+SVPHe-Q(Pk*dOBF|9(EL;(ju#NEk*KJYL!(g;|bd@66wy%=D+q0t<EX6HTB?vg@`R)Gn$?59a00=Q&iDg?g_*KY~lc!O#V0!uNKG)mS8o*_tBCAo@xP*nk!ql&)J?u4vE6q!4(%32iEBMDxAI;9M_zu_U&3_b|##5B|&CIO8ePihrGld3O(I5^ZlDuUcXqH~n7uO*Ht_<|T5V7tmgwEbiQty3#Qyk=g3mo#okI3FufD|W#Sp2sf^M^yXR5~%VU8KNA}!P-)Q+YXEA`$2OH>$}%{Z=F&i|BsS%95nGr8hFVtM;73bUZx`~xzJupDq&dN)gzq{P*p!45S_#G*D(;6a-*ZJ(%e~A-}R>~j6Z&Fy4(_G+XM|iP)Ya`%KSi0AAmjZ6dEH#7hYGhhVc-jM&Qvoq=Gm1OWr|6D(rh0-aJoU44$S^>CDJ^{=O$siP|OhNq*T)WVk8w@E?(X<1DR7<obS(S7f1z_YB&bz`lK2?K|KwvFHPgt{u9U*R(LUdwOUbT9^9tw?4~J-3*MF319-0<rZNr_Bdl-IjB+Iv<2RZy5q+;;@yQN>5A#)7gX?(;aEIG=^{Rp+1(ky?iK9~Ec{LiHTXHIR$TO^OrjaM96!D@pRwTpc+KWAWkj<42&!^-D5NDe+^67XQAH>Zb`_i4;jF}UNAEe4sA`dqrN&M;e*{f+7&eo~iO6cWCF-A;ox@u5;N_n=*(Z98?_voot^(ce;=9yV5aDFB_mk}BgnUizyU^QXBBZvD1Sxty8lSn{m9pEF%L>v(;+XFth{gQk&J}xU6szPZm&qHNVrT|kHF02ksvE^yqT-cO0o~YeLpDe5pD4GV=WT|pR-ibNr(7h!7A4h=1Fpo`?K7jpaNmX8R{}W;Hlh7myWTflW@j_$I1k75!*|vJCjnX=CP2$HYg;Mt>F?QZchrkIVyYH-K@yS&RHn57<BPgB@6MZW5i6aD+W9L|Mbk_^1fRBcJ+yh3!6JrCaa{&C%Bzc=F!9!c2+|-|W{eH2`#R)|1DW!{OKl=A?%eaVu5A#>-G&UNIej6GpVk5j{-T9nL!F0Ze=7NfCyo!d)(L(PG%*Lk1Ut;E_M9X70cTftVh1gF2re4vPy!q|Vmgy?aoSPs{82e8@mJH)`v*P6nW7Jf=m*iS6`&cL{Ud&J6z@n-=N|{0W0;f;5OL;lfz0x87s^QR5H&UT-Rkq3I-Ms<DORSs$pm#Xl*Y6CGLi=QE&UU@lG}>}2LsL%3bcE&B0CwAIOHIyJn4u8-ZBFT13oKg*l|f1_gBn$un~IbTerwcl?0_&b}HYBHDk6!aw?(-|79m=lvq|i0L914gJ(jxP`FzcTqVH`wx<O>c|rUGguCRm_db>Er5WP-+6A_z^HQEoM*zGkP59~$0ZsY>9TXgfw!&1%C1cb%<yD*#=g&!^Lgiua#6+{3Q&rHlVUMk)4_2JMXqFY@{)zVReRoPo?I1GMH=9uUvrP03bK><G<ReF6FcVXPi)FJjMZ9NjTiZ(&g?kSTM~w}izgYeaH-S#I(@u<Kj9Q|cOJuY;C#Vad^EQ-L{J{GGn5QX1yaInK9^w#!)eV=w#*v3{RGBPMaH*Zhtebhphyz6yn_%k4+dRxK;s_U7WBHDwuvDvRg!*wEIy=^kg&{&F#KyKeRokj(BuNn%pNsZ06e7<BmXN^Bim1W$XNqrv+nVbMI8IgPsj_tiORzZtvY8Nb-#+;pjcD913{}H`Sc2b%x#jm*0EG6kO^GhaO_jX?{(a|GGafht_kMl|QEZLnnNYzrx}LHAka;LjRJkYFaNlYin-2{dw}N_f!z%BIRHO_4!Wm>T-#AN)*sE&9b<LRu1g;-_qpo~)TBHqBNk$#ps5Ru@B#ii{kROu%rCdb{SF(O=WA4LFM`~8E2w^?4YO~|tYW+(IN0~%ts&T#VEbBYEcA&Lm@7^?(x#NvnwY*s(0QnAIVyP2;xdaE*Cwqf1MCna&xeYqvor*hxyk@>0_ROIJnoksSz*cy%@ZcuvAV53L!~tT4KFK)6kzgR1%R6X^g6@`-Iy$|kaQauh&%Z}D)-!H!o?`zDiRL&r?5)T<VtCaKyILksec)#;dO+MzBc;(KI()qV6G3x;LTAc}9LxNK<`CVaDq1U2RJ=st9+-p{;Y`x@M~t?=vKWtpf)1BA`{}ck)?_nDUFp>eQE0+xdXF1I7jM7N7T5PPd%%67U2r5}ih*`tTzc06a{Z?nOPgTSsQdzLH;2v#xehF0wFfM{ApW7z9?T<nF1DkUy2`<Q#$L}bs(|a!zD_lb2Jj}Y@mjkH3ALPk!PB~Iqm^BEEmv44bjR}W$xEVH><M(0($s%=k_n*T&aXmNzHK~ExCg9C42*M-cz>uhNyc0`hBisQz3)(cpuI7Csnlt7{cJV9j3RpCk>IDHdd%(q0d&@|^gFbxkwefp99_<Vl0Z)?Tb^>2H?VOg1+r9S&8INOoERtMF3Wc`#%F4P8E(zd@wQ4N>DfWlOBYaaY*3l1mC0{a=t;5~1!ZuX!f$Z6$^np(-J4<7e)RuXFyww}tj<#xXaI^;13m#H?=~hs^lR4*TdQdB4gT^7h3m@$e1V}4W8zF2_#RU%gKph8^jj{9Ew^In>2gqFvSqmf#mX5v5e&#_!dJx=jj@QAS_$Cs<)p>oH4JWKBVOrE;2K{7)Js8Q&l$ZB<N3(!Y#I%6USv!hekhFP75vL?G4uDc`Y%Lz(1ZC0RG-T%QKzjoJ2*kTI_ftxHwsbhn<$l~8tZ74adPf=1`R^{@d_ne>R9NTx%%7sJuq8L>CKMRqqE<?8j+L!kr?AU7!Va+RV^n&`x6OznuX30MZy*?S$tP$@hme>ZX6JJI}9AmBnmE;2nkH;8@3i2A@<-w3vAy8QN8HBI-WSD?=j2j!3Ai;>kGmAO%?%(7{}7$$ZyIN!~Oo7;(g#Hj>AoLK)9T7#4iuGj0*nkK3Usa&9EHr$(b!1S)GzVEgEf=@NHSKne~2hb5_IdAroUxBRNV!VBE!0M#re4QB&MZ<WFL5O|Y|xFcG-gLrH+aE8Bn(ox<^1C?ZQ?6l$#H!%4u~A=+4wECuU)=2w1UPsmTx8*nf8p_?zvFO+tkWieBV2H{had}$=)vFHf(9Yq4(SLYi3H+qTvD`(Hp;gC}qiz4*lLGzk8<R)TZdTp*SJ~SKjIVqb-#C3P|hig)1mITtXwp9x?m6K}flV;S5;xAkrr8>xP@uxuqcV-U2`wzau*Q4yMqR2uBt&@{`w3J|dMh$SkXXN90E%k5WrP@jhuBVWl^)>CW0c%uk?z20EF3XL?pD^o^4f0>4B5nl^7&zfqSB?RkMc>8OcJ-C-XH(m*!@gVoF2;k@V3)7Jr#KXEZ2sG#_`4eUM6sHcQU44eaTR&BB*6<RLdEMElB{_PU1YW@!h~-YbbMH8>oh{8ks;9Y7hn2y{LqpBgu)BheaIrg-5;bRxH`c<8bP>Bm+_miE#oC-@T-QB_j{WkFOp}Q<`9zTL&u)F<58~21NlfItN}#*%HZ~HOz}l!GXFA2(l%a5UDUx!{+yObry%aMZ0V_h(D5bW^__rbe<7x$MMPapN~<X8Tg;T!ixgFHG_gZFs7F|9|9#vp=!0X`ds=!-G$co_=npv*N4E%s1Tms~L)e3NKuCX4(MP3-zaX5Oqt>VMg7C#H9-$zAT*j4Vp;Ha=eR0qOv?Sf8@sm^lBfZC5SeO-1S3bfJE2N7GfBcGu#|XNy=_=sT<#N6Hnwgda^K7c1U$P+#XcZi{5IJ*RK%UE_5+c&g%SpnmJ1^CXnZd+zegMBcJchXyc#(CkFL6gsq>)<9`MlB;0=4j<ha?gw7&dwVbzp@VZnEiZF0Hg_6XZIHgPI}%`zAvx*uw&pys_ELSjTSF3Cow{$BT4Hm-3>Gm*aG;FIO95T*>um77jQKf+K7yzQeG0fdGf+LIn+6%heuMWj~vmSldRaC;TsY1F4&r0er@K7$~7g|BS{O8HWt=w<fN|zkYEmx?KN}y#%&E;Nh70eYJKb!74Y{c&jQ|lxb}NRV*?Gx7Kz6Vzkizph*0PY$x!bU&qNj@Tm^)*kE0~73%5eYu9e9E)T&6&#~q=EVI`U{%tl8>{GmywY6d@w2gAtOl!cww(+$505U8&R^XG?adLi`<Ho2R@iXs(NzbnYyi~;LlhZ21SP_HH5vjL$J4_!cTLa<6UW%tM?Mocn&gl4etxbH1(aQOhqoMQ8xc3Fn=WX%hk6F$P3ru@q>=1oBObgZy7nSh8#K8{yux_Ed7cE$+m(&$u7fK+n(T5LwWBB`7?Pl|TKd6`6uVq^1K_=y_+OUwr#Wg9x!`$EVic3$SD`FjDd3Orm+gK_AWh{t-#d9vCX4&sW=h90FYr$Euf?WKjQ|55M4ZqpV+i-R}`)0XahiCJ%&!&5QbkFs)Wr&<>%+uOZh8wPJ67}F}zuz~y_V6(Q{sv;ju}Q2ngJsW!deGyt+X^UDZbRMN;~5gy;opj_pFi(L>=sGdkV`@t2RSgY4V7+q&jJooSx|=iNqOF3HIaf^drP$Bw*=}BT+_Zp$*kxNVF@LnQw31eB{t*To7M$oddZ;#7olh0VyB9EjBwaoP_;IQT}6EnWcoo7tnr>LW-1iM+w5}zri>OM@>EQp8*Cs6FvD#LNQ;-7N3Hh=lJzqeSQ}@cR-u$>EaA$l4ntw8SZdRYfa%NMZO~0F#o*6Q^&TXX#%NFvp|$Y<gQ4i*SfWt#*jHt$XS<H#rZJm~hixbE^cW$5V<(}4?Hw%Y5V1qcIsN&f*4Y6))7C|Fg&ae5>I`+dDSwZoyg^i$Ei#0tQc??W(+1IJZ64fk`N?g+Jx9EMAh!_03`$CuKj+&1v<u#ceNs+(u#pW?U;ulXtkh0e!r=O-9uXmBDHv=N-YcmwLKhZs2AxP8M>w$55g(qRI2XaCZuq+ljQ35h`ySDv(>%*BuJytJfV%$pp4F9F?6X2#fm?G$-?zi1GO%OE^@~jj;%}~5PJLt^@Cj0-YaxDZvy^kCKB9<uq1*DZIQ9^g>e*kCQR5x0xmgypFz}eAD85(#yacsz*&vGw{glR^+{!2<)OT6{zk40}&~Wh`-*icr6>!=Jy*Y>Y8OVijN&5wIR5cW>N_Y&N{&XP*?sg#P28%kO$!3A2tMd8!Afhhinf`}I>ZbYiLfAQbBA-5TNzg=j{e27n7nNlA)o3v-b?jiFVSD3PkD|Xxn?((xJ0QFNM3?f~Y_e8*4dUhJ@iVb0268w+=QzTOuoCe(P$q=W;ky@Qn!0RSs49_6%%(huS*JQN;zmb}XDJs+%8I9ZZT6$U;aZNiH;fm1E<p>E$nx~A6^^S=0vnXb;!pJyU#4eV2rn=_Y=xjZ=6C9Ftcs$)D4Yrv5>njDmoTOCOBpBGo}ij~3L3Xqi|GtCMoD(TLo_T3g2yUN9*i8#UX`m&Y8r_eMwSGFAG(kP9#O2J{OU{a)P0jIaB^S>$A#R;0?r0g3q`2A6OAx00O6`b8(rP$JWvRLqL_<&V(5_i!r#2EV3`|M>F>aU0ucWGNaEbJ8>w)sQIN(RF0WQo1#Qx&W2G_b)XD>&@5mF)H5(SE5-!yH%dqDL5PN7Z=Bao)X7@Hd0I)=^4}Yeudv)Evk9n2d2u23={XjWx3U_(4dXh4}U#(G5VJn77@myvfCQqmk&cn{Z7IOtu5qeo01A&VUT=(s8!Np)GrzeGE(91%s$#LW|dLDt(PP-f54*S;^#rB&TE<I@l7{8e#TLIvC8`s=O0yAwI`t`yxDv&J!vbWu$MM=Eu>d^#gFJRHEsHG5=CJZ>wah%Ho)FKmuum1nK9O4r5(4(iRkO36AGI}WX=q=1q%h+HzP1`LE!;p6l<L7})t!@6qLeDtr+&dt2hDLf5stDsZnP!h8P5sgS(w<8IYy{t$I^M>wUn{U3upb!e9(>H)NgTl9%e{Y&a31;ThR!u{2BMHts=Zp)eW`mHJa|Of9-nNcHw-3aJH@i-Wdc<%SM#Sl?V`Mr&~UqquI|;9>e6c%CD`o_uumHgYpI=R3q8P>>@|N9zs9fA6h?~DKFc)5E*biGO~SJJEUBUqdR^2m$-Au}NqqD_E_b~80xsC<2GkeJjP~f{^V;tP;EZJ(YUADeWx+Z_&SB!J+6m(kYB~sIfEd<wL6}0F`T@A3C3PZrE*iP`Xr9?5F0bf^1<(WA<_FM#@e!ft93ZD2<pSge6)Lx&p*>diQO>C+D+Z)Kae0`*qs!5@XH!d)0wQJx1LgKHAWEbAB8}r_jiipBLAYrR*xP!+xn|KL`rrVYFdHFVhnV~Rey|NCP=bubM!>?;rfYU)kJ0ZaC`#EzSEaKQ6A>CpP1N+V5-|oMhMloplTk>FE84Yz;<K&2A*BNt@hAm|>%B(wEcwHiRpf`MZD8D+Nw!+3JaK5C8Xzn~W03ly#L*0WZaXHwBfh;Lziyb=a6k4?|CF+1Vh){c7<eN&qX3c!$=83H2!E4oZB6?b1QE%BYu5#=-vG%VQOWB7<qClmMMz`n?Lc9bxc7AU-4lY=!{3yC99gOF{&77gCq+gaiNC6E?925u*x6%dVces;P{LMX!_-Y(l)2%_B8-y>P@gnf1WpIRc|NBm2_R-nYt1GCtSO;A2U7Jf9{%MHWORU>zXo({ia>dc+BoAvN-}gwQq34$0A;V=Wqikcr!`J98e+dXwy2fv12NMTHM@fM8!l`v3}qfiF~i;Ok6Sh$3}fw!(klQ`pf2(Q@c8200Ti|><5p`EH8XHruJT;;3P6xXU%xYvR>`BKX3G=I+#5N;D&q_t0lbp@39UZFR3;?YfQ5@~<COcuJ;r>Elb5zS#|~TKNFtX_|0T!yy}~_3`l2DSo+$6PsLilo{qVWi9**xN^XO&#*+IDS(&e9+3`F(AY~gqfXdaLl_52tA<)%31NjTuh$~YlElSe#N@3~Kan7NB?_eK`1_K9%fU>2V<&`b!jhqt;QSHTm85Z9*Rh72Xv1W_+V(v<y%5xm=wwRt+!iEJ~<a&7~64`^_PEY?zSQqUBtVb{?OswFG`lj1m!;i@POmiK9jtBML`0v!7|+~YTZYryMpSxQHsQ{kP{8`pdzkkCW=;Na|R050OpLYlv5drJ+#aZ6cXQj0m@FE!lhuL$=Y@VtulT@j*xdF<D->&4>c4QT>0SgZ-9CR&L?@b?$;H>c~gL0TgDgamPt#b3%3@CKKK{do{WN)3kpTv9K>92vM{uKbM>z9^T=tBOjvF|ryX1;D!-0h>#Ip1~BoGDRvRYio+r)1fcddjNz{A($@-&qdOOhY1Iv9!wGus=prX(xl}eJu+o?F%qmCxlh=){{Cfi=!Q^O>fzT|(=QeqP$?a@lZPhi>K;uC*(GtVu~PF3MWKVcV;6abz8q{&Sz!S;^Jf}>k#S0mX+mFMxj7uyN<hN6n^7Flwqf;+TDCNk0r$ri$OLjSU-r>+%wFyty67!M(oE^216gaeIXkD8c;3R(1Q;Eo^KSNb3<YwK$&QyP@zizP@lYK?clmh>G~m6np6`twqj0m_$#qt0ifo|2a7F|QJ!#jr<`jIGs@Bf@7q5heb?&@C0DK8z$$xwenTx=}v~G#OjYm3yJKKe9Dwk-|D9qpXOxMUZW+Hb*41E)An@<+ONA|vCi<7wED$Mv|e-1^>n_w~+SH?f_AEIDj)hB*Yi`)Vfa0FOj+f1<5Cf>r0>&y5YLuu%<+5n<fTTyr=>g14I^P*ikJXkQ=;cg&P_ZW#Gw<sUf9r|pmlW<3bx1KeQ#OQ59jUCHgmjR5|Y6u1nztslw-0io40_wguzej{P`z>(wj>!|>qL6qH{?BOeOxTJ(^#1cefG8~>4DMym%c23pl|_IsuKFv=jgxRDU#^1DVG<;HzAl<_@guyJuQIg_4kAv|Qx|7_$p#o=E2>v@g_#J;kp0Q>CN!3O`l64cWA<CmtOz$?xW_|KZ{c0AD^tk*<R6CdSOmSdiUvSCL7N6RBP75ROm*=ap%zhmy5=^jkZr~w@&X6Z&S>YZsE=-!vH>5)<P!hPU>U+KRmo4oLDsCtrGbDuhC0DRuGtl@;h&t~+us?t4AvUqk-y>5X0H=2!6?bRq5ZYS$`H2YB%XmLmm?Vf8b^)+`+^@Z^jaH9G)eW!A^#i=7vSwSMSw5Pr;^pArw`o%3<O!x7|~~*jVhJo(wWlzutPJli+33rr>&RCY5~q`4X25lGF?J*AVYN=Y9W*@pbTbXMc_MNU+PQ?00&X_ja1`jJP~ZHkhc9e62O0-_9tSDo<On#m5}|@>ht-JI|@*v7=Cm7rbPiYS2x=c2!d(^EvBpS@#sZRM|5w|o?OTz)4qauP-z&l=!{&YsNJ84)@X?0a!4c0sT$K2E)qP#&x?tAa)|}WH<?&mKa#Z75$QgQUa_R-tqJ;Ep<O-qk{)z<8XsOc^r)(6y`K#;W%&?4YxhG+pkbIO0w&$G5c43jM{>b~WSthdNEpm^8XG9x3$8seJZE@(>~d-2y8lbZWY@p&Z930SB!}|V%SB`y|6D~d@^A<dE7*U@r!t*+5xrsEl+5_am=Y}tQWq0V!;NxbV4c6xZY^b4igmJ33hU2y^(hhfV|xognk5)SVq1kn-@gGoTqXW1FiuI}CS>YPj};rO{;uhDEj_&n_Jd*?6{MnZL;Nm;^e_e=a&d#eTcUo{c6I}M8Ltl6)QDObi-QMQgQx($S+EVMwZB^R#bF(wj?8f+5=oqX-cD_UXN%@!{;n9_gm#!F^3t@?fe?(9Nh88_Z<7$h2R?c_jU9Iaqv|c3u@{G46Y>Q%bmi2F`Cg3{EA3RD%Z%nn{}kllUse8?h|v`K8f+UeFGi1>ySY~ZF*1O|9D<Y-KRxift@!@3+$I*O`Kxtw1e~!m`qha9Cf`;rp-1PEQ4B{n=5b%v;b6*0RfY-?*v=*$r?pWpr;B8DsJgOcl~-)H&?u9bC-#i-)<L=GU?O#wL!Px_<iS#wWC`rmy+UAVVYQ305JfW~P=J{j=RVdH$~8(>KfyYWmov4}q@M+DddJ<toLa67^#bYfdeWQ)?DvX*yfwuUwu)o5KZ-T<!cL1>fWcMzNI=+cmr+P;T?@5zXgniReT~piGIUq|=9ZQU6Hh*~2jo>@#m`XO+)2jFqMabD?N4-yLhqT!n}pGgx<raX@_!Ualx1S2vgY%ID^m7Fa?p{##hYbfOzWRI%Wy_8GV9`0Y?NR#hV%~n)DNwe+^B2xg!>OkLc7WOQXwDe{xin(q?V;qHKKA9R5@%h?CzY%i>U)!VxCP7OrrUe+Tzq)<-2Nm7%kqie?nS;>=BW0$`^Akd<6S&t&k{Z(vLDmZ;i-boe2h61Y0Vk`wz$p=v8>P#q7J{Px<o&uSdD-mX0sy{@FAGwwfb-kH@ALS5G<gm_)1QdCJ7r>w98;B#5TuL20@({cgw`G1way>7!O(n(8tsp@*p+lG$;}HsBj%A#I7(FoeM=^Pk1{O8~e$qsZJ1VN7Ua8&2gojX~^m`u4YyQ=<Bz(Gmpqp@Gh(=0h6{%ez8@Aia^ou3+AYDzaJrt@xMsC$hpAS2fX`hU9!M_h8pN7b#~*GbV?Pte1a{zwHGb=VPc@k=S~ge=4?S0TR>WwBYzijoFaLRYMrb5!~!3(A8k{>&{*V^sc65d9V)JHl9<bW~HZ9wkqHn7?kn81YBT%%sA%3SI?|HsMNH4|4hR!PJf`zkB4b-;m-`QTwr!LJd_m`71$+Bu#fn8{ItiVc6>bsTYZJ(#SObIcHdr}W5~i4pRQ2QsJ+Wxo%A)ALj|tT{;CW2vmmBOoe#8f7$X4j?>L`7_*`i!OszRK3WFQ)Pbr!QEb;;9=*S=V`)etp8^WQGpZ4@)qVuQ6#|MSgrTnp-M%sndT}U0|7G1+z7c_x-*O$n2K$KM-XvuR1(U>Z>`p6?3hE!x%pP65zzF?~oTg>?-76PWZ6lY@Q&fQ~zafD9_Sl<P=+BSoASe)PZ$qQefp;gLe(#smR8wUjlI7n-Rq<WL{GptDnZF6;$<rL@u{Z%(*fM{^U&wCErI2P^-r9oK)l>|f;JsX#4)ChW&WTuM6XzYPI?q1h<;iiQ!M*@S0vxLndjlyzyu0C!tl|g!M;elZ+#_#e8;czA^{w~A3YDVj1-3pv5V!nT>aEfaDM%RLFMaZ}#Qu&`cTz7E-#~^wEy#<((p=bvGhe=IiGDhx64&V`0{E&=BvD=cpq}`$&$n1{hv__OPCZ@z6;>z0RR)73l(F^3A*`N0P+yq1AJ~`Xl2<44<slXA6|5E*?V{0*3CRkwAqF78l!+t>{X!;k!_7IA8xLG@-p`h2a>pbgv#b+>l__hfI#yOsq{5ksT_=<l~X6*tCwHWxBRP%8{^#5EW&;Pm(^0C|}%TPi#<YvS~3tWqdO8`k=4YXiw+(=r@6{iV2n`tzhgZ<?-Iyx0U>1QoJ6ee;VtBiQdEe7nnvk%Y~S^-I^UC0(%8zu6cbxC_q`k$4ySloSRE6E!q0Lo<3DmxmEQs+ZkIUTEqn2Ohaa1$C_upsCR>$&YzKfVQl;|%hMK0ZwsEzB@dEqqtUbH+<dP(2P7*P+e&3%zgzGy!4b<&qEYOj0Sf>uG4?YiW?f$<2#;=7n<|-a?RI^3)vgScZ+zJFBCZ2mQ$Afb3$}k?uIW00kB>Cq23fP!T$vaRX37S9hEV=$v##@zM-8(hh+;eCo}`xQR^P8hD&B=>VID5+fUwYXo!ry30(`+Mqm8p+({E9K^<Kq>+rC{2mI8@kLRsCA)>Z!MlzztYgMy?+;H&&(oM=#^siR!bWDTbvXLNj6-nY5CqLHQK5%!k5%OCM$WDj+SU?Xgeyb433Q9uYOn-2hmx$h;eSBfHbu}>tYUgGj0HJ;o%JLl6x?AB;#M4zCd4T3VT;(p_Av|$ioV%EVb3EqfAivw=u*Y2*Q0uXNKFLv4`^1$Qa$gpqKtY^eChL2Co)ZKqJ!oP2Me9hZfR1d)Gv42*3OBTIjxvNkFhLh!`L2RB$BnyXhL8N=a!&!^nofZ2|RS8NqndAy_A+qZQI5>4V4Oti0#XB=_b@7?e`h@t=sk>sR|MObL5nfdI2}ISIP#Idj{YO;NA&PA*vLb6a8q)Ws0G_XUV0DL0S!vuX_QDa~8s{tDHam>t)PfxXWX<#8oEBEL%zv`BcqbepyICh3CWA&4n1wgdQxzpYffAVpu#iuv+C`Hds=Ol%**C0_ydJ`a!k%AP%)7aCUd>8p9E*^_&s0n1(;ynYAkh-kXX>5WmP?pj|Cs75x6b$~2TM_1`9C%W$#0c7`}XADSE^EJvyAoW!(#l1ewJ5n$}Z`<izxpOfPU={JH7!*|jo)wyxd0)mkC@D|Ro2v9=Q8gW-X&~-J{3mga?LLu488`DIbrwBI~)UZPharB7{8py2u@~kW)P)LI(wbZ08rRb`b?cAmgHWZI(6QQ!+`>e?Ub1BZyZr7ahVq@`OY3`TyS2;)-+V+vy+_247*h#dN<iXT)NE2$y>hFnfIZFw`fg0jRNpT<vivpHW5)8dSyad!MD|<?XoYw6i-G}WIQPt8$p~-B{=K^B|Qkr{|Vhk6g<91!^LsHB>O1S+bD={ImCvt=D=(yRKp%?Xu_a^e;ngDCPS|vWFC!Req_=M=QzmMg94v)Vdvqdw^dBLdw_TqFmy!F~E44E0v%pdjD#6ZI8f03ede>4P(jmM7exOrh|D&4G~br9v0o!=Y@JEsJu56w^1F|$Yv22Ml@XzRrus~Wr=mwoAC9T4O7ff=@j3D@Whg-(@lz+}xWBiK?2n<_G1v_*Sl{8EgCwgBQ~0{2?fF8V>na+4>4{u_<xQZ-*3f2MZ^1sE=98Wm@XXctB{<s%N;hJ>&cf<mK@M9Ddcs=e}r4ii}ZEd|TWzljNz8D4#MdRXE8ymX1Xmdr~dl_g^f*9<TDsEwhj7swrha9vE8CXRi1^ofA3K#I7T)N1>`zPZ}u24SVhgeYD~AQeef##GGw3WMH@0mbmm(vw-EszS5ahV}>xaCp;{5aUb7vGK!^g+Y@oF~=>nFiA&BczZ?X1PdegAE)P6zYpay_5rYiLa5%W8hj>&bP_BD;<g6SdL{^6b(+XK)Df2f94;jQlwT_xze_v>S%DLtj>_VVb#A4qk^f|Y;dFS&=8yjQGLOEpYPF4Q(IGm40Ha254qRG(JXZ$NWI$khhHO{)>_$Qx?>v*)4!a4y=Ov7f7)(gTsgdYyDv;AB4!ii^eRW-MD`C0mbDxK12xPDsDe>85tZyizfNA(W%Yc2gyCnnUVD3BHn<7DD?4~x}D@vCPvC>1&FQ7+~{MXDG(0(`Sekub>)E$olhVb=9gNcS-I!o-Z)U=(bps?vlqeg5akOaU5(|tpJyaNXu@X$}1Gx_P#|2f3-1pW61m%xNBb-5)8LuJB2_IgN`#p}L1_cN@a=(!<NZs^h4;hzZ+VtYWm-}PD|{r3|tz9P{ujDI(0{dLd$M|0Z!7gOzv-U%52Ry)A?2jh$5n(wumsXd=r?kjx-?KIVo&r{s=6|Nq*(Y<{pP?o<bvPQ51TkGHXg*g*b9t3wQ&7Sn;<}0hK%TjIRfoWxFMJmi17pRb{(uH<n14zO|O@x_2D+^BAu;xI^{%x66`22S_<obA7d~KVNWFWnbl)6Og>is~Y4H}X)JnlR^J^>K7$AZ0?9l-3*>xtm=G$rJjnO`sF+H3RMCK4Cz{3%%s;KPMHGT7sZj*h`zzbQ5`sPbM;se%?(ghWF)jbW}yH9U!_%1g0UOsSmLz=r9a5Dsl!1l;oz5I2sA70~Y340n!&qT8TKELZb189E1<di(p}1#hLCW;O&Ojm`mZ1{kAvDP};Ld?aj0EBXX(yA;;OtuC(}qpxECcQi}b1=I|4c8gXfNNqBM29?lnsynFio9UyIOrf)p_}ssbnwU0R6ef{8pXT^vB_`Oa_E<>Q3p;#-&81!3j+C!@*h><smwq596uIf_Fc?_o(m`~wN~s0hx3g|F7h2wVl}ztsEgmqxlG~D_PrP_FsMnu|yD1BS>Ll&0Wu^H>Pra?Kh^aX%%A-~B`=AA?bo5aEDA+yNG!N4;rfp^KCpcXCdEMIiSKY{J*#`JWLa<0L^fU|i(JhriVZRraKVm*()XRZ|Pv!R*2S8SJ*>HweRewVI?gQ?lX|9rEDc4tu{vvI;Py4B8l3ieS8acTt6^mKJvU`~sNn9x`@J8EFz8D;Jvv@c0Z(eL^Ysoe`ub!n{nK@9<2m#y!h!Xw*qQ#`Gs@$=9i(#XrRVJz=%|yw+vY}>uh}H}!#u62A7OAQzFQ2ATq;?b?io_2PJi@BO6hvfDezzj9_0?)Nh~O|&NNVl{F~)?GZiFRHWDAhm7I?aCFMiYZepzyYm0i`!8`!TJr2bTTvg99-V;|Ij6+1jhYVnvbkV+hD6e<}Hn8Cek|Bd-M-vK6!yX5t2Wa!5KRYz_Xe#Gre+QnAKF~_K`r?6#JVqBm0+_%qB#F*Pcvt_wh*rN^?2k)#va}EGKyF2>Mkf>e2d7+1>ZtyAPjfV<Xrn=4a5%8Vdhiuve#l3U~xrgvXZiAA^Xy!u-j@LcTO*13|;Wj^6D9tTd+kJAefDNzrxoK0&JkYRQP`z}J3{h;lD&fQVw|KjafOi{mRbDj-mKwPFZFN)SrA(Jk4r)rv;##2n4f!eJUmgp7mC(Q(fpjVjDK^j_3-G-&Ve1{++fjTOeio!uPp(*`<zQp90Gy|ohXpjb)&8#1gHHw4A-}9<6K$hC+n{#Mo$laoT^59ojAU1K`I8U*d{9z3^?+)jfbz*oRvf*i0^EVNMgIL;L2llT?wzE1JN8$~tAxTh4BB5I@j|{I?Fd?j1ln!PN&e@s2-Ze!7?&^>36@hNr+5NY*}Wuco^&i$oza#^Y=zQdTymSne%51Pu>KNC>A-;Rg2$%)-3)ysklZ%wl|B*V1|fSR`;4Zt;mOFuW-_4^S{5{NR%!tnGUX$1Cce;`AyPD3n)#R~OLcLl7W|I()w<f}gb(hs#Vgi($u`yvn-fe!JpN|gvrEyr4E1TWFHW{b*9Jx07M2mm<+Gdw-O^JNZiVr23a-xFp6aY-1zE2hx=cvXF3C=lNWz}EOOe?mg?`x^LN)Vm@#)!Kmt2#oP_g5~`;tSMMm*EH9WjHOxtayqma0M<dRsZ&y$E!9)|a}2ot`p6^C}JZEj4G3&YrUeuKxrvj(0_!17=2R;=oD{;jLi$ZgP2VvAElw?1<*4cWcx9;21(fk7h0^2`3=wB@?KrAV83<gVx@!gwv_u_Xi_;Nqyqm8@F_>!WhDB3KtqJwj)A`=Jk(+lrs0}r3~-@$Ydpk<R+u6p+9T74r|0A-QFg!BeJT1DrYd9Y6Klck|wamo#5k}glf$Ibh2hKhLY%$>8zBc_lT+r2^X6Tk|Mh{z4aZ=`|s_LdfZ8Z(|LMNUYAPhwwSuUh<=)CAfm}-UXEUp4n=KXP+Re&mJ@!?J4S$B<GdxnK5_K3YUiV>ILo~H@tT>K`pm=2rstPe-02|=B!Ga+9-XjJM`s=in;S-g(=OB$(lhKIR{D&+z&fB_Kt!c$^}H*kOH<N8gvM=-Dg77Y(hG6*1fXfW%Z9C<L&Z|YU+&wGz1>h2u&oc}t0O5Wt+8F39zq(JQi(A(w-wlNfPo$QJwFDI^7Igcf^N|hiTjb;_M&9PS@7hLfe~t?y(an@-FJ{S5Fx7te#MQ)OT`?OVsVpJqxn@?oq*;QE3hfatE@Z*!(Oo+f+$V!fSem%xy0Byg;vEZU!bEi4JucK5CWKS%pidJ)M+N!CV`yD`({#)SphQ`qcVmFAxGl|-6{8@Bw+*2Jn1~C-1aP12tFZXg&)EN;hQ#d&SJBsYM?PCuvNk)(8&1#T#zA*MfUyY%`?(4qg|@xG!nSj+wLM*RXBMSi&_gj>V8os%(b`Xcn`|W*Y@Pis}~VRe0{gSqME>XqBh#r!bHe}6IOKt`_zAMCD4*3gDD!2$2dky5%)ztDN`>|BX7mFzhvEs$n|p+nUNjhgKR!|zkSruslQa%vQ8)i+aUtiDZ2pUHGoDvRUtEk(d8eKYS|^f-*a!+^?M@uGI3l8Fj~not<ll+`f^L)K~~D~jkehpNhonoEO@7?4=xEtQm%tMc*n;Q(1^<SEmOh!E0#I3a#GRAD5``NkJIH#pS}~Lttu+TBYRU>aKhCpR0wS`F5*(qV{#==rDNG_F{>S0+4}LX#W=-xfMtVUiS4Bvj>a!f7)uXG^wJc|Z_+S>P+LWblxUd(2<$>4@vH6D^aOEg97&?q0>JqlEnOamlzV@OkQJORt|_P>WKh&@YX`vA<2(ZR+3R>F3Mu>^;t8g$Kap+YP9L9yH*&ACt`sFfYY*hBnp*G{`I!hz(cXx$DJM{8{BgETYIqkP`~9uBvlE@#!BN|aBH3uLW5<9N{XI-w+Q)<>*}z)DlKJ490-IYpQ79>4(%g=$NC~Ok6pbD1>Gp=r)NTU4v|d%gRAEB515{iIl0l#^;e$=Z9BKY*87+s`__EC%WRY%N(v)^md*+rnq_WOK4ZKOWutZDQCW4*F=q!d~2%XJ#W=G*3XH1ax+45CRTlBD$;#9*!v**cS5x`4Dr#5+QJx=SIVfEUZnDhAZp&|(JWl&N5qMr6fREliR$@G0hMuG0emYE^O{4y`pN(P;x`)h1C!!nh)nedimz>di;nX~*Mg_J=b?XN&41~GD<6IxcJ`a*}B5xIcT5LfPmA--!iPSGFh&ymZ%RQYps`FrNhO?tRLH)l?RESu&TI$WJv_T-a0HWI3eColn%7#e?ESjj^Lr1CIAY0w#zHbuR$<f)o0Wv~2-X{gmF?n^cewIFhh(E<#yvwlr;hnhD)#y3i^aFF$Qp}pDmB;YoM)KP7~JY;S1Xo<e@9q3YvM`d);8m3ilReK)`EIDm)WNQCocm<I-kuVdlxQ)P1#DgpXQYmq+B~F+fVVCZH>4ZXwNjw_=1dV6blSt54W^DJL?xGDTy?Qj4<CZm2e{pFOu1SUih5#d_)Jv<*XVxQFMYFMPx*sRNtlch5Q_z#B<xWxI-~7Ihqj#d$kv#o0fbgD><41TeRd2jUJ_seK?cPgr#ecr$h0_EQfJxuid}u+`B4V#^4;Oj$wr~f0w*_C06+D>wate>}+*US%2gqRPtzNt#4?u&1&<(>4kf+7AUMlgJ*0=@BD@oXz5SxMYp~{`!dCQjNTG7%`u3a7WgTF&buz7zcLaNhrIEspAtZfra;xJPkHMZ0Y!43Ru+wYQ@*zyVVd7T$LrawOO*x;z#*ZA2<TB3RQtFte{3rs({(882Q0#arE$NUySIH0^1fB5$0mgM^t_gwP3W62_A+80?e-rKyOhm3hZT#)t62R>EwqLIs0F{>^2e_(-!axLP+8_J)Af_r!KqVwnmzy*AaPp%?N595GjR&6J26~qBQx=eAlSb8PrlJ{L?UG=LBeSJ_|rhcg7Nv;&e)O|#Q{$oPBlamzIya_);FSIn|b)f)OwhexhVMcUloKyJ5^XB#icP16Pokk{@jZ229$5DD7^760k!A-`=`N;a4A&4B{Z~Be~^lDEE51^TJOblD#eXo>ur1bL|!j;}kCwe>@qKV6B2`~ei9P(u?M>sj?v3LItZjRi*+b>WSUQ$FUwwYuF&ZaHubm~K8T=fU`FZ7<M(&%KQGQ_yfhzXwUc8k;nU}w8qY?YouKXzLwAf0?YMIH-v>pEVSo|{3E;rH&xX71wP9R>oZ4q4SoK%`!jsD-_w{lvL{*f0j-2;{MIHJ-=^Z5D)kF)*?;O0DDj$Fd|F``#^1*87Uj_Y@#Uj^y}t7Efy59g4gP^|2%wI3x%k3OuPcSFQ0UpS4s#J%q#OKv!$b$8ru46_R@jjA<o~#K5>o7aXp+NaQqmMq#AFIl>ai4~~ejT81-OH<IH4X)P7c2*2)2IxS`~xA`kZZ|}7W=8Jh2tQbPkh)k%F#zB@<Uja=Np21xqH<UGU-Wu}XMFLi!;^F~n$)XhZh`}~NUkyeH%!}hUh#)S~HL?8U_)f}(;3Tdq+#s&Jn@jYQZ~)$PeJR%Fu*Aj7o*gKAx%0Yy7Lt07f|TVIvP3`YY&~3y9!IKV7`+UmtaF9s0yt)<;E^c|838i@{A%zTxpTn|e7!=hg_<>KLkIAf{dUEF@80iEK7l9tBmzMHasx1dWHN54>?&a!!^Y6HANG6x7VAfr0L)(F65<BTt7A(@Fmv&Ny+~+adXC`gKExU=^zr@}c%%J*pQ^gI)PNfQFAUwH@d#MM2z*f%l>~A~s2Ih6RJ6)F)+astDM?W=U0(oEtV^@C91g<^2Y)tpwXkN13@Vkfv75FIIj$C}uxq=ZQj~?^svL1}7|2bnE-5T!0YOW8S*xwRXW~5c<|#kMMBk8cxd7GXczK3JYL53hm?SpB&D+HCsjAk2l4qC|;ZBLtxT6LWUl>cXmhIvKs8_ooO%K!%!_G0g;RmoaQh+Zon^8blzr>1jDBYhOB2e7^QtFjB$rUj(2rV!-V~e3bahbFa)tnbrdQ?`DVde~=c(gjnOU%pIxTGScN_(c#|EwK)0db#3>Hjs4qp=PidaPV_6-L+VUpYp|RMUihA%R_sdlX3BUP{|QX4Rg4LkcW{Kng*C7Vg<bLuktbVxpuK;Jp=vO4k6t^ic>KiWly%pmOni@?YZPaU77H{Vr!z#ZaqtD>g!*uy9$XWYZWJvAB<0Iab%u)@bAT=&b0?>;)ZmvBCOA&S{la&~(+vhLRhifdEFF4?Zm7<5)*HrBuL?qYa7Q;q;+YN`(&ymEs`LI0ZWLIBbAAfm}w8&e|o46kRj7jzW>XZunLvD#sZc$Px1wGB`{!--n}EJa)u>DIS1Hw11~ohJ0ota0o4)fVAS6$pm;LX*hTNsSE=M6A?^_FjESl2zQ($#27B}+dX!Kn(P5(_5jeKi=DMix+eqEi4!SE!h$^O53HbbhlC<MsjivQ^)fCy&e<hb89;}nG<Sc{NGY9_4YKR8$Al?i2Ot0`2$1KDU7q`dldjA7wnoobQuI`;-*$h$kwr>AR9hDR0y|`)19lFVOA=uybd`&b<HsRqnD|fFK^^34xi%+rb<lYf1RlcE24Q5u*1<}`uBUp*eU*61Q9eY&*FBL6>}(Y<JTG53t2vbHJAodqER6NhrYgoAE*QLQ)CZD)8QQ&ZEe?x1>HDf}m(QINR_!M9r2%0qBL}Y<gn^%x>QHZ|1QH=os?&hVuPHmz`@exKH*hZ&iWVznQu#UnD#a)_Yv`8MEXOy5kXvd(BV1rc42d{|Dj;F2Aof?nX(D1nD8V21+5j}xYo{#Y!|D9DF;JJ1<m0+Jw)rsTaEG(x21`-4ho$d|n(L*=9y;HEU1u%`()!5=f-q)TJ9ZQQ7L<@8%+9;U**aYz7W_v;cC4-B1`&+h4RY`oeY=Lk`70ZGCwP-?>qH190Ow6@>dn?cg;t%P%EabyaU9qRHN$t~Cgysw`Whn?-W9uj&-36!qV%uOr9m;PxxDP4-3BbLXmnhXC3x57z+zE3w!dg}uyqV!@qMekwPU{sWz^ZMw`>e1;+^5$O`Vq7L?veiIW8Xw1PCm>@vl2jm;*UVYyHK`%fOVE8wHCFQj^DAclpFaqI8RhPC$xhCg<V>SS1rv&Nak0$;(GN+Y#_Op00G(8=4d@$$@6zq>5EG>9Qd#nSiS{#rOFi+FW&#fN69{Hmu*xYToE7^AcZRIctMPcHXUO?E(l?EYz9@j&3fEjE%G)kX$jXs$b!^dnUiz9NWJ`8pi0C$hhyD#k@)aP+U7esjInb_*2fhdQC|&BK<10Q;k+=mcXCh&_jf0vb$<nhRZTI=~d~fhgr2CcO~0M1l!dj#Ffn-;5bK3)=PCcg0qh{uUDXP6hjaAF!*z40y*Q3Wt&3`sz4d9T_LY^Y!es5?oz_)M4I)IxHf@76l)35ArQ3mW?ePn)QMYKa$i71kXJrR)E5BJ(>PcIZuLdvqltWbkXS$-2JZ~>MW#Mpc7wi)Z1+1M=sO}@QTUcqIg}nyC)D|)5p}vs0He7Mb-(L)^W9;JG_(Q_77mb}t+$Duf-?cP3Yt#%%C=R2(NH*BMR{;lY!!sND#$TarSAvaJ67LymF!K&a%Arsj~-EdR}Mi)s7(bp;9(~8PlT)E4V5%35=V3Iz6V(M-?)wEO{+L%P;>)6@6v9e>x@NB^u=I1S8}MrE}^h16Hj2*pTh=DBS$Hr^(Ym9NIOWyfMy(p>O~kCvd9HEANce?*(AByBnJBC$`PF3;<LF{3Gf-Oh@euTb4q;^r*YD@W&Y-sz!4O&%BsueA){}kd3WCGoeJiOAcMdwkv2u}X)t5a^PUOreMlU+`1;reSJH_1lp5sx7Yd54kb?yl_=WiLa-{kTv#3@A$ToS%#RQmc9o=5cXkYb~UIjraUlxX9yX;dBQNHLCXPel}YJUP3+SY4b+S*p48d1@-EAeEp|6UarsxYXl_8QkW6kN7tBk4OU@E5!5B1In3OH-UFl6$&_;+`jFVRwe_6Z3{sf=DYQB^u5LyLr#7FPF?rM3Uo%CFO%>={1KMi%%O(o84hB*B1)LiM)0cF?1aVNjbMR;{}tMcSLPCXf6T<a3*SOXG_o$VrGGt4#%!6I!PJ@F}-70MsAp#@B{^1+I9v$B~iE|U|+q+_<iToG}xMbUPQUp;;O(#wXmQ9Rc0z}-HX?OvbPwU9hV|w8!}S=WnyLc7yze2%7RFcP?rq2=Wi|k$ow1C`fI~0m;RO!<0301#aQAG*}20n*FFeMcuC%)mtQIzb8UHOu-08Nl->b);!q_zAc;6R!IB{WApjwSkcP(4fwgl^YZx`hmo+~Gs((e_G5is6*0zxlL}g}XX3GAXY(jgU(ExxeKzULENCHg)cwvG%0Rd6vg@qT^U056&8yg$iB6>;z%GG7Qo$9E+W}S}5lZnjR;qdq$ga^w)GC+YNiXcElG!y^`3<?!GOq9w*XmHx5gvrP-Y`_pQ>9zCdMQlRu(ZCLv+&B%awH~N}ph6f9XmTKs$~*@$X&{PY@<5q}P-a3O36RJJL{X>^MHenGh#XiNA(^EJfXIl1bWk4|<Yf$sC<28H%y+pgu%KZEP)If#g}sql;38u=Vib_jY(ycMNP~u@nsOuN)9|k4LmMWG0|!l{*?`!*64g@x;(#X8INHF}WTPO2^Lh_`(NEi5{q*t|@fxaoThG@Lo3DSKJ7Q~x{nv|4|M)chcKuuHF6YBde|B%Fn2DF_?%lK*{|>*?y<t8sdtTe--`Jneow4mM%*9UC<#%=L{HFb_6E(5hq4IO<wYr$;j@O^={_B{{&DWmVSih-j^J$_Z=V9w_yvvC1i;4J`cX{dB&Yap(J^hdo4_%R2v2Al6>$d&Pmi(SA+i_t-PxReO{r+cl%udGSKD}i9SN6n4_Qbn8^ixM<Oh#|Zz1cpwB~Wl+LWYPGQFKjieHU5kAy-@VS~v1Vkq!qz5K#oN!IXuKwOQz-#Ik!^blq#(n*kmeTrhZSDrh(?nn{32^wU$ca{B2}6j@3GgbEC%&4i+jIS*4GlL#EhuEG=%1ZRBF155-88UiRVDl9505=FYO2Nn^jk7Bu4cH8g9dSIbaqS9OAi3co7AevB^ODRGYK2~eEG#_T}sMh>|C^Cs4*aY9KStjfCn5?aD$Gv1XCrXwH^*Wh`hc1mxMhLeC^#P*mF0aG-CSfCjVs@LK9j|h!AZ1-Ed9FZGfr0agYI>XJi8-&?Pa_=<@~t}nI-bL&@EW@BQ2MILJf3l(>cY_OIVf=_8o%YW*Hf1$lTz@xwM<&k%JK4{T1^*E`XV%}25FrDQOw$921VExzd-41Iy%`#ouj_oY~smw<=yW)OTIns{cFplw=p#eQ_#Z$b*c04(6>AWvg9VVwr}j!n(DC9yN^HW)6S>8a_32J`6<y_-h{@%hEHRCJl^wGXsLR|FB7HX<sMFRG*HCh(W<+-II8%*e{1jPEA21kTvKB5<zY8Zjl|5#jsF}?WEtWjJMJgqz)QnQ2xLu=sEvieNFoa9z`NYeAM&AX7;7LyB+AH`P^)7?<Dia?C+d)pU=7rW)@Bm{C4@*65u2-H7d71thNMLlvIlx_chG|Ztw~m5@iHT`*2DMdE@t0$v_OGGu^L>mU7oX<r67OA;F{+jM2*hK34>G33YlUs87zcE3PhXT$Lni4<&^F7)V8%9y?iN!UKb<e6Sun*GrNWn#k`G&$z@@&K0cgtpfWfb74Y#9Ign&{xNfeUxb5mJq98Vm{_(NS<!hpUH1=dBni%PYwOQbm8$#fPYt?F0TgKT7@A-vyi<ss2C_|;Ynkoiby)>jkrfi~_ypWf#tHrL(7_w`Z$4=QJ1928H;_-Zzal;G=%<j36i%y~{uU#BX^m=#tox1=bF9hkCd=*Yc3;emQk*U)zs^XNbk)jr*Xw>7GvC?r=sfjx2;FFVyLS>C(s7jL50+eUT8ZD42rG%E0_LZ%o-opT>+=dYnk4E{99c9~L5VMph4$^9~#5(y?w&IqRvcfOzM3E*-WA?|td{eqfKcz%ri^ME_>ZRLd-*x);mZZreoh79CWS+_TmdlRmt@rTe`b5oqf9vXURgJ!jPlmP6p?t<a$T8iOk$XL}Fste9LI0`v43VAP(_vxwV@thPe(L0~0i#igYau--6X`{pmcUGWJIXnu7z@#TUFC1@UPN^Yibci6f<dWJP=O&?EEgCT7ZwakMT3hA3I-IE2PP0eB9SZ(Dkvxy(f|t<OcoCn6c`0yNCvQ|kVq8{Bo7=^G`Nr+P$UWl7Y0};6;h?aia-L32aAgZ3nl_65(O5vfFcRtL6THpNF<4+f&Mb>X8!Gt%(^hTRD0FwXq?RW*DhbU^*Q$)&7H5ycD?0%>$=^TRWGD>4?>b{<Y<FN=uqpsU5VG-uKpTx^QEsKGIW@%ByYRN^RyQ;nJ<2PM5{UF_twYiv#>!|uFSh9$JXC%G2Wr`kYWVFbhZ281{{e}I)SlcBPVuGn9|w#p?jK1+SnT@>Wh5M>4=uwo!&KXyw<xoP%rFDrJgL)>rH&F>K(tMr*&hzNJK$PE$!Waj*Ufdb|X`w8K7~r-6L6xp~a2S8D4H0^4dGqUP|SvZX&WP&j(tczwUUfQV3zhkzpY%mr6z9ol*yn8*H1LOnGf>UE{K}t9$z0Cd><FBYRZ#x{axsy05H>?qE8$lBtU+@zf6J+i9*nSLGXwxiCV#X!m)W!k3PPzIxj^)4Og9sSc-)FFhQ+$LD@+=-9B$&8(UGt4eKk59hW|ojbK{leE&?>AH}shOE21?LJLf;eL&uM(wr!;(j0Q(oBEe>S%22=9BaLa_x!7H7X)1ok-AThbX~ssk(iP9Qc&pk73?j#4q$i2CXGw>9yvvp7!GIYNtL(VI!F3?+z$Fzg}pUE@Vz^y2$R+15+_8^5Dz0eaR*~r|1xyz$Tyr@mvH=KnySdasBG;R4=!buD2CEUfva{)>A!+2or5M95yDaw~|2^2+p^YzzEgW-Lr>lkDVLljx#sd*L5>*rBc6CPvdC5r=eVZ9UX`a10)M14G6GEDh(c1^F|t~m(gLObm=p`5JyE+yqu<#7QA3G_F-;1qlBsrSp4E@NzT>yIG)~v0vsfDyL&64<!WLWpj-a1ZUQ}-NrVa`FsnriH(Hs<UB+o-0Kg!Eh$0J9p5n~DlB!?0d3R%<E)<GNZF1?`;watU)HpAREVZ=HO;X7%YT12=jMgc!6C4^!NFwdu{v4^vMm<gyDgFK|l2g_;T)O<9Tt(&i^x8PgPS2eUgdHfcQkm@`%S6Pry0-OBWIPp05O`3=&}W3gzla23Yngem<3E1uMx}J~HB|}rN=-*hrs}KhRa+g7=EBDE{-zd`DX3Hxn#$S{5Rf1!3gbWk7#fqw!~t<I9M1wd4gLfIij|8G1jI-sjx|K5oPmJQz`y_m5EK9q06^{p3V{{1bhyUP%nL-u<?S!sEJl(hW*r9V*-*p%W)5e{gUOI28hL~M#Nn$?zvM#s@-wZ9E|lxch>Vi-^=e3mGByBE_2d|EJIGzQ4OJ~H`k*g1q%Au+r%Jx`3ge(erRzkU2hLaIMt9=)pZi4xlN9(T^HP^sXw@D_i*2K0v`dh)`+`zABMt8&CIpnO;(qQt|Mmrev2x@{G2oIa*qtj$4NuJQbIxDJcRa|QrR0hAx%W2c(kua2^Gk?SA#vn(6e^xlh;0+(M#?)#INY&(EDS@tTO}q*#82)yiUU>nim{LgnAK4dV;{h<0hW5W&XP=A_8u5C4%8>S1LlRDONwfBc^zhm-1mtw9)#Iw`4rvoX`ev#X#i0Q%FqJeNEa4%=&*^r-<z*`kAEZk-t#uviFkN71J2pJ4%ir-iOqY55@Y;Ju*vbCrLeUv42^%vX2$euFH8aOlJ1Bwv9El#yZi-QKv@@JZ?eL(eutA%<k9?ME=k|F<na3dTQ*@%wA7@Qqmdr7w)#D$eBK@#xQEiaG1-=a&Rar~5gS;G5kh8}-8?XN%sL3stRmt%cA3wcBD4(Qd$Hq5q|cd4V98!^OF{gu-W!qDU7(dC_H<gljvJ4w?f%smfNIY}kDEkyYD?AB5{h{jg3q<T!w`=K=#$!TTZOgVqk%v$fU|OeG)PFH@%#hJPVc5R)@vjXGq^w64rx1@|0z+>k&MKwYo&A`d8gfb2?w4s`w8@AXc!aRyVY~;ZX{%V%kKhCC%@f?`y4qsqq`}sQ7;jD_^|C^O8Y)D`Lj(sohjb@UmgcNdyjM$OSXR^d=jW=3YtaZk~XssS%5IwgSnCiK9LIk4~Wk`SdPQ}{5LMJarAPIG2vOn+XorBH^!%jFFhM(QiI;IL@6p_V|>#(bzY`XHGvumPkOUhrvx&3mGf2~b)PV!NXbUl6cWLcwg5+gYl0sZBcRA4YvvXt6<}uf1;rnGljTyVG%mkdK@4V^*XA~gC42=mip)a|XnU}0ByZFJ=7h52HLYkYPnXlixQZ%2qGkkMSr$=(J0lU*>3F85yxQu@bl}Ni8r@vFVkstnpbv{u?WtYU*}<Z=vfhf{;8ZReQie9k;qs|`nN#sReQXLicSz;>-6;u3uCELg&SJ@_))XJfe%42HU*pBgaH{Q@S0meCr}+0$Z$}uUtpt9kUS@beS$N_x7PGmeFCWI#BLrcLm!gL&bnZYWW)1_h8w?s1(=14ov=D)CU<Km}RrwS${9V0jy9rQ+_vCp#+&A7JiiYqvS%wmsR7I1BkPwR}(Gfy__^G=$QZeVYmc>!To1a|m<bDLYQ`%V6&uF(9;+>E!z!_5mR&AwoEH~f&h%TST^i=Fdjz2b1upgCf4ruR<q0f;^?<M}VWZqnoY~|=HWNgvSakEph_P`lqQPf#-zSHbcb(WAAM<m1k%meg3;Jm+y*z8Gb2_O|n`#fj2+Tmv#wu#n9Hmh*!)3`GICntkYA{PYT|LbI)@mKZ5TnX4O*(b73QtnGGK1Ev@&{iu;-`wwx0dvEPW~?r6n=expae+c&gC!%|JeE;F<yD0MTBJwMyZPa0N@&&HQmgqu<}|@vi_MKX0KvZl>qx>EY8)9Xe<V85DS!shW<Ww%PaYH}$*L4hzD{rYwfW`g(}vD(e}Gk2NV5WiT-`_9^${<&!8qCf_E#X$_Z()ya4ymLR{$LmrO)9Por^;N<MA*<VMpJcZHGusyhxnRpE6C}57#G;t_0FLh>Gq*SekdQbNw)#Koh)IWf2SkTdIX*oLJQ6q!Wc{8RNJPO%mM#16Zqg(d+vR-s$izp+;EKvdLb2Ejnk(g>%w(4TYma!iXI$&b~|a7Ll2yJWGe&ziz=<sr4tt%%#`yXev=$ezX38*u$o1doLwM`73inV*L->MBR`VB<e0kD6l-KOx&~`Hgh>ug*Tdh+V<$Pi3WK;({mIuVAD~72o?|jbI;=Fp6hQ=Jb&$pR;X1UQ(8Uv7$QMWU}lc~E{T#fk@HVi<b(!z4&ajAuT8#Vp@`K-5C+y2sR7671!#N+5@@cTrOrzUJFp)D{sBGf4$P|r0C1=qIHlrT#;3f6FX|g-GlhykUggKvqn#;KC=#amrnn%S<pLv+OZH+&P|+k_-pU&}wY%R9GpakMFO^#C6Emb>7@;b-fOkYax*vHr1eUShhc%^X0>=450X96wAo8Z@lXWx$a>AhWmQ3w7f(2)wxJ#7>q)Zgs^L2xOPyzS=pX976<bR2!DiNs~4cTIgL26qda*Wmx-JSI`^2Pdhni_rL-P`9|DYrX{4fC-?Jh^=zi(a9ZkE!)Qf|nAis&=ha)BJhy#++;X0U^RrE@lD%94RR16g#Pt>@4Y0k^qoZozJT(|2h^+nx4zrE!=a$UhBoyF3wkrTd7wLBPo0cpSy?g5o-KauY2IR7NKy^*jPvX*es132#0z=vDatMnS4M=v0GZAKlXHYmY1*qHK9#E5)CC?tvis2qzog*&hH!N>lXYgTw}<G)(g{#4>+-aB=h^vpEJ;(b9uvPXmJ@u+B+>NLgqfZ%6axppRU^0x{CXLD+6Ga-B9?TMvD1kOPf@@tJc!Dwql4sMPll>vcc_=PzS<*WV$85aE-B20LS;txzB&(i-lByk(6XnM~6$VHdD0>EN}*Nu>R*X@H`*xT=_z?0-8@h=Z6HvGBMiD5J9G=o4GgNqdfP^4froF4l({$;)sPwuS<yjsBA>&$7IS{0~E#%IyTKs56bWTuzi%!wYnd0PQPrNSV8&N(o6`&Rnnwbv<Jf8o1#U8*f$v%QWgvOy7c)sgMV&dQz}3^{$v%{TVc?}L;r6~;k=vOp$k=qWZkyDMQ*~<7h+(`G4#n3jjQ?g9Je)_yk(;@vJKdB!5rc?1#Fp*N;}D$G;z*hVC@b;Ee5h0v-0*0`UHk@1~K&0ykU-=xu^DHGm5?-KxXSH8Xe_4AmPK&a{_&uj>b}#HX=+C0le8RH}euCG4CHwlx|mcli7i$8YzHkE~}wFgy;_;U>1R}I@(KuLJ<3fDhLD}f~D?qv+Yza)+c+X=fHF$iGTl<WfJ&hy{l;hpatsw<o?PS7Cq_-hjL9m2dfs2q1Ab(%vyJ?!N>5hGJX5sh*ca=-Xifc|050wtJ6lvalzW`FK1AN6(l$Ho_R^vja1dvuFB||=%!)GtP6^(N|(;O^F*=ABBy-vyph%gK1JW`=-(4lBXY3{;kSEmf0?VSFU@-nfDe8t^d}VRr^Bf@uP(8b-pE-7%KA*|WAPg%(R)jBOnacjyk!iiWcBfIjC<K<ZpRW~m!&C5XzKDDabu`-q*NhX4Zh%oH78S&ZrqGfVU|j0lfTIH5kYSfAsT3Kz#+g#4*(uNnw5m$P{}+Mat=w8Ed0<s9vD+SsKgCi^jb`ck06#H(hbgRb(=sTTQYQI!!OrGh@=BE!#PbZF$eI;fB}?B9~_sW@ZlIB(|j?Kyovp;SgHTMf&P@tZMl>Xv(6k>=Sm)FBOz)f-2CPf;u%sRB%#17b9(7vQx&iO{a|o|Wi`@Jpju<S6n(ayk3sk|OXDpbsL8$qPzB@D`q{@?AKnnLPVzmPN{5Bmpd_tfM<n>F@)xh_?yM5xEg>Rw%N}`aUJ<z=FjZJE-FV-+`dQ>Zjrc7_W&drKaN2USE2vxOI4iSI_TzMOGUHZ`4Hc@YQKlER^a4uxS*Q4zLBbj#=$FdDhw1CG<L0_@au0iWD_X^oxxY1>o&0d+qBRUJHgY3xm&e0K6c}k?PN50y#j*8RW^mAfld6pqI@r_-)wVj-)?BNfwAhkFbpB9>c4&fes>3!_6I+Jdrt=!72=iSK1Hv|HiLi`0J&o?zb4JKS8V2dvjiqY(=!HE8>z4zexLZ{aW#h6?1ewf1c`-|!oQ8OriJgkP6H5!lHhM&|YTt5FZ%3ssduZM@=FB@^E80L~_|iJCp{5V!CpGOD+Bt5G4)TO2=Z~Pe8LgN)YuGa9+Eh@#TLDh`aR+5J@8HvEyb(!}T~k-E#4(Q%Gf8`6EXgY4lZv~J*)US&Q2FmbU}F$Ni_4m@4D#~`cLB87Ik3+I9+ixN@0(L8uhoZ2dSBTKer&+KkqbfW@kwO@VW$yTu1SLd>cvmKDcTi4UH@l*bZ5?P`=(*w{~#zX!-!cIG%xWEQs<BjRjQ=@Kn!Pr2IRLpbcZ%y<O6)KV~kI^%1UyZtB-h3DFG&Z{Fi9taPZ=yybx-BAG3kKo*5p-+tDX|hn@`6!z^FF$&f?N1?uDch7vh{Rq8~lB??fn$BOIGEFj@-PT+~QCLcE7f8I`0+aA0O32sNaD}ar;h4#)Fu)efJ%{T98IcIJ**W4sVhGyhvZUoJB-+dM$?a|c}!FX>2E)g2Dsl1RwRo{3)YvhXth4sjRLO#00Y7MYKhw#TeLMGbGp3q!}RN5e_{RY8eL=Sg8H}NdR!0V&btT;vF;1Y;A+`Y_N&bvCN4MODI&G%KiG#msrr{{wVP=)b@_EfjLQ6eBzc;mRnwJ)9SHT;+8?eP_5L^zFda&9Ek^P6x)^FXTVA{hVxH{u+}8v^&TWt7x`g`zDnMfYOeDoCjiR;DUK{?wF`e83#wNmZTjpFMXzOqz+s&2f<g---3b>SZaGg+v;i7yr~yrN6=~c?CBh`ED86HClg40C{hxgXfC*V>IUC9x!Y6J~P8L$f4PZ{l<-DsXg@DB+`BBO#cY|)~4q;F`Sz#t;Yh~oO}YUIVh`9k|wK^+3<F6_2!4{Pb-Zv^n75{jpVX36Qa~DI?7FB)}pz>j6%`NWW(u(*y4qr(+fiLksh}shu9HQ-Uz-A=cJ%%(M_`Z4<80}TpiZ#IP^=aID+tk7A68<TU85;Y3X4rHXpYB=-!9#z9RtdJ~`>f7l8O0Cwu)qZT!WW4OGA4Ir{4m+=OkiJ-y&2ufhHGYU2MzjH?PS%CMn}kGDr{*BQZM3c%84P(q<f8({!>q$qa7|0EZ@U02OVBRs>*c&A>0*Q^}rB!p9=CUvLlTm**;Op!|U-qUlFhE{QI)C(_Lp_Wg{MtMpK8O-I^{mp$kIYYcVov(65_AGsdm85YQVSzyR)W7@jZ^J6YW&y;xVz6j@4A-pKZg-)RrGW(+UNNbSBeL*Q5BCHx66Lc}BTj6Lv486xg7ZT@(~VY^0u?SjhZB9!K^2_REt?UWSTCUo!EU52v7sXC&dPj3@xwtG1P(aK&Sd!nqcp#2s$X9G(}W}UV*XiZ2QdsTvZ;VL_ce`8Bnb-vjMD7^j%ZrU1qHM6+h1l*F?-3}9_ISC6H!s~hJY27{AIkD^&1VQ_jYuu<5Kg0#wSl%kpor=1{;W>jZs>3EP3zBhtk(<rYZ1F&ogld=fA)&J(h8r0MAQmgeUG5Htd{(gz~l36@jN&=;2Lfvw^e^GOZxAQtA<NyGnEq<AIZoIJ#~m(bAs857eX-9!&8>H`{51w%^bDw^k9pCkNND@l~npMOR$syna_b2q`kmji%{iwaacOw?o#%vZ;sMXAtjN3b`VFoNsJ^q6=L%#9sEZcwfp$q0`XSO3F(i8xUYDR6)bK;0%%_NTqykz$gFOHCYvQ&Zn!{Yl0MK2N>mg2OhMSZ0Zf(zW+nswe3VfO85C3^qx>tB33Md(dY9Qkjr}^{7jdGQVg=8dFwXW;y7|*STj}>3BC0(XYp^>2lhW#?a<vMt;^DPF`C<Dfc&YYObFH95=e8mw=z;A!Yfsg^4sKpRyDLG>jWAu>JCnB$2OrmxT*YP7n14^6c5GIPQzf>sJdZFx2u;dXM&PXJpJMDLiyL?M)J*CgGxz{&A@q}bnp~6y(DOsA;nto#%}!w50kqA;D-rl-mIVU!ElSs(HG%UHR#)kZn)H`LEON4;2{l**6KLnbj4p?MzEs650V-c_>)9l2q!7{-7Ajm#s400_!b6yalKh70LL1pX#}M2Di^r1jZ|011}=n|T?eMAexMyjGFXNX4z%E`=N|J_8VBx&<vNl+w~ah%nqTaA570qViT$m3Cvja7qonTU8$mZv7Ik&JWL|=ZvBx9}rZ&*T?M9tkkw~#>O$6sPip8OOrkDv!SVW7P#Ti@K;>w9ta#CZEB9@d_2C^L7v|$li&v@WM$_jNits>jLfRHn9HTYi6wHo71D66V~57r8(XVsm6ry;q-GRB=CeT?S;kukPPAb0x^V$Eh5L6{7DeE@*{2k71(U_374iOq2R0KcqI5tlKGL`F|QB@|$)4>o%`=MAHIdNpA2sb>vT-DF)(+IBZ;MDtf$ywKpFFM87c6UkwGcvqs9T@LgwhJ6W98g4tsJ7Uk15x2z;Twq+XtH`h44gkMzeg)mpbpn1A<ct8Kx>+pPNMUc#?Jq$<uMTlpi5LCN%X3NP&|5A+2dY2<bCjl9$f4&m$)thsnaAvzQvhEIL1D**_|-j=7#Vvadk2IC{YQvQa(W^Jfg5b-R3e6@eZzWZQXeOBInQ&VARBgxtvT7%p0kKTZt<s!o&B7!@I#N0?io?eeHCq~5X4S}C&qkpn_aiaty8af@}gr0cPvhtwb?Trtpa%h1t^Jv3eMwE$a0Ywz68_qMs(H=no~^;S2J~Uhgs=9^+zhXE#rJlPaRG9Fxs3YfO1;h!0P_&vF}vIZy6OgH>^Vq4nVZB{1UNAl;XSFZXnEOCM;u4b9&dAGy_0+tu?}}tmVbZBLsw&pzANSB|fl7jm<pFbJqhh)AM`-UGivi$qu(#x<C~d0JLQ5oHH_2l?QDf^sCfa10<)3M%bM(E^?m;9m3Wrv)rc<R@k(4<lAg?Mw#To=VWO)e{4j?$Z_}qM)6w3Q84%kjc`)UH>`~od8OCnTh=&J2-^vrxHC(mThuJadsh@#drZc(Jgy-lZjNHW;Zk%u3FY~Sp;^t^_n8{8T%bTRiN}?|E}D56@n`jUsc|F1UlSMRn5rR^30KuRbNw*eYySSQ7+-+JfdupZF@jXTc`*Zk{ZLSjQ}fy^jV{g#4a+}NcrLyN9L<m616NqM5B2(`O-mroKq&!FwY-VvA4j;M4EPLo7aTz4Y$<{Qm52^1OlX=qIy#`e9NNvnXPggsKmKRvnl8%CalP&zsvx#U3cihsaC(97iIHEzqM^ig3s)wpb*OeGPC<&0%~xfH>b%C>WW$<2#ym`=-zEG_s9rLVnP2pq62DPV%Np!fzRX}MXx{xap(LI-J=-eqhbk3Zv&J5O;C(2fKvF&+jQ<}I3_;&|p4cqsfm5I%JOWSSb?}KNF6y8RA(|m;^4sb@KU^-sr7<;mpv1GA`~{~v4#~4*tLuq~Oq*8&kY<Vc%t^`x_*M<~$SV3W@C{_}DL((Y(Y`-}*R*$NiK!mBoDxSBE#k-QXlTm0Fet9l$>sw<JR(!WID_ltZsd`34wTl!>F@a{XieKsI`;I4-Lq^zjPpRBbXq6q7;t%*VEmqsEh^l99uXPPj%{5)Zqyj>FW_~kQBaBsL@t6g4TF>O8w^v*y`~v!V9lJ6icA6v^p2^3c&MrJuj@ykny|81thFm%8{j(RZxfekGDYMn$dZr63q2g9b3#YZ*EM=)pYw#;h`T#uGCvJlomWewUI;xSfyV3!+DckT_pW2E@`N?2_@UdRXrfHqgCNr#V2$~PhpiQCXFy^SXtex(5ej;fb!W^wc=~WHoBwDRou%YAXD@`zL*IkcYSfSku@;6p<@&gxg&hbtRhCpy-X#!B5b#VYDTWqvh6;@-;g%j=^n}OmW@SxOZrS!=&#W<}gRIy?Mx7d^70EZXm*xvXTPc*F0d0GgGWj6`qvrP&tF>7Eq0Q0ONV?%qeD$;{(D)YR+@Y6nE@(&`?_jubb+#P>d%Zx#`6M;5H-L7?^~q}AnLQ5POR$Y_!ttn_N6Nb1zl%mDaKQ%kSB^-&5`<6l$au^1g8E~twtlaznT|OXDW|wxRBmU=gYe1LBov3)`5&-s^=mp)iLV@mWOOK3v128t*yQOPYhv{u=Ta2cL96{Mp&)PNgp~jPOmdLZ#5u+Jy0|B3uQ}PGpss=TNfYTSCa)<)y<HlSFwWx&aoPjAoq&=%G3B>rB7_fXq6~^ouvuGA-Ha2rpzREfa$E^6Hs(rb<;TTkEO!+EYR1YU3c5~4@PxQsea->lbZ^b+=6?65;r+Z5eG710?cd=wv9x6`lgA|&<Wm81j^I;WQ17{>;QC7ZvwFg`uP-7jXmCinw%z);i8qZ5znv|?o(O$k6_8lG+sW_Y&`-_@3Mz}GFdIu5MRC^5-qQw4jI^w2-4fwDkFmsv7uPzL-J=Tmvthbu8*UDl;2ww0q4$x*A_5UE*FD9X;m47KVzM-Tz7CoCOtM%Ww)oLzPQ!tN=GUZ4lYJaxzdodSjpk^C1hVrB>95Ix{>#;0?qN&zv4w1wFUl@h2z-mDk0S$@D}Zl(1mv6TM5Q>1hewTEVAw8PVJtE)<}ENxa~QZXjqjHXKf2~`7EkF}HZWpD!py!CvaVrH*h2lwG||i)y9^uR3oq4c-riiF!qH$fODiKi_0%0UiU7OX$M$`b=%s~ZNSQL9y>}#0PI?0Tca{>@am|IWfN*%{U~faT0L7BOE(&ETJWDjV2tk+~zS283jvWVuc3F#yT{pHtY1t}3kffF^(GpS`GlQ`bW1IZ1dcA*fI!|;#)Ej&Ajkrv^hf74AtD#$>w8U1ubsvlHW_{zi#S)j0f!<*IwX<0D3rUv>dx2z|`YY=`>|;fLDyZ}D2dMb7YK@{YAqEVu(q^ZQr7?&(c|AemH=Wj2BK54T5-DwzYk!DcTGbBAa@hf6WIBcQd}SX9Bcn`(4GQwCa_<s?31~y3Bj~Y^sG@iTvcLxchoz?CGk@ax;Xq{HUNrHR-NS0t_&VH5Rayz=jOeE=5@{VY543o1Jv#$i;WkpPiDBg;AffG6!>Z_ukQ*QFIiHO-RyP8x{B!EW%S`9l<J8k@^Uz^mCNYd+<m2Y8Lw2i5t7HpjaUt)uZ1ho)8}*%Fj@HtCk0lj^r)8e=)SdQ$d7wWeQDCqxTP4C$>`woE0p=%)hD!(T!iy=)uoDMhPJqX*(1}!7<rPlX9-q9W;_dD7-)%?X;_eq~eK*2Q^{}2-5Y}}KbUEFJie!;#uJnyU_izvoL&()577d5c5f&SQ1I|asMJG0qs0}TfF<D8A<@`1G)lpD9Hk&q#IUZ<lEkKXN743R%T+rVJ5ND;bT9oKZ56YeWBt))2y^SYGK9p|;@j|}n69sXPqC-p1Q$1!pkvY>f%I{GAqtZgXC2B(x=fnD#;cFr>z@-N`W*4^qiA}~tC5L6;PrZ#IQy2tKRqqIATKSe17ladzh&n97C0R;#Gw*^mcV?22X2X^^iaRi5vMS3K$IuveSnz9Qq<-M2&lJsHws{lGxj6(s)_Qqlz?xMeKJroGI}c={yLdiKMgnE+K^Pb;PYhOJzlXkzu)Gk`R^Nmy@80)<dHkyPKwD?xT?s_6(r01euOyo&sM~M8Vs8r0J@--D=@2Bbn{T)-w)BxWK04oK7#8bj#i#_|Vw%@HOxYZ2X}LH?_jLwGm`H?Chz-ZcZctV}r!8r?FLJa7-UV!QN!-^8fX_?~yHtqt&AUi_;D02(`Ut)-Y?OpR;;Y}^$yQqd&>h=&x|W~$*beP5b7wiE7Kz$evs;sGDJdC(3PY)4Yu-k+6XWDwcwPIL9E>M#dc~vy;8K?iQk}E`jn8ivo%UGj_xuAYzpJj6ai_tTP{i9?=0u@!8b56e1-zC|pn?X{Qh58J41^*Oj;1>s=i)^0N5RAxjN-l|js!KV-AQAUp>%&=Vc>*xf<4bf3eikUQD|n&yQoKhCEw!)rXHja!7|ZD-TleeQj`zuWa%qz)Kp3lNVVC6;SSy#pih~Ji^&pgqP;$^VEvPI&!$<f)QRRHSLRG<+iU!_ekP)BPo%8^0}IyEUOU?AfkSANQCR@c4d)70_-}$6+x4N`A&1?dVVr6g#wiO;zOLfo+RG?S^p40G=MB;>;Yv*G?-n7E-3f`VkqtJr>q}BTFD6HFR>mlVP=_i&D3?%R&qdXDuGTvl-)-DD&54Zq%#!_(FGljCU6~4MB9Pz_T#p62cE)--AO5wTokLH5v{#2D#RY#!8O&ls?BJB3f`mpevfqH1*$$OKDi?54hW4B?Y%A|Bco3GK%EA2<P`%nzYWL#+7(2Qhj?}52kLU`p5E&9Z6+?V9>6pcC;=*WG<JfmYvh6e{wv`a+@}FV3oK-I83D<|or|9iALpS_1kb)2lEpJux;tUq1rC2<)pu#hf;81f@swEqmTED*b0&4-6pexPhhKk#13C<fHMQ$(+W=k{(OZCdT31?_(SQ`fpf`d0HBq~!l`AtlsWRhAyqP)@wN?Z;nhtu<+y@wN_7H3Agv{H`<si_mkcXxuNDSzA_ku*Z~NW(;tPy!8@boun^6S*ehu{%UNMlA@*Js<t44|_5#v6+;@XGIR7yK#sQ-fWK@Xd(rEfC7sH>Z6t{{~2KlSoqrhx9*e3>l}~>dRlx7u@wM8)EtrT6?l{c1vMPubzASE{TId)|5ZxMODzGb--pXb>tGn%E?9xxA5amtCr#4Dr?aca@#q5Z9pL)Zy78qTw_KOc3_+V6NWtC0nW03d?b`CYl%*;u`JxpSl>5@DjNLUt9dvl9`KW>zq%MkCQzB|wfG148yhZSg7)5ArBE5c(A^)Tz&+9WRE5nUs`1@yj$<;riIAj%W3#r(!q`64w*jC?}UtSv)zvwzA?q;Xp(jkyib6{OT&Q;UyY}+p@7u{^cSR21z1=Z5#I>-Q{Mba+#CkIHo4+vkDh352<6Lf8EBm&iDal=v20Rium3IOR~<>AD^Vk4(qc|84BzSj}joRx06F6zLs#Je5_;ju~%>;cHyPKMA)8EL6RwgVv3$UF~Y-_sC|ysd|XpU2a;qL`M>cgITGb>MKI0Rks9IVj$Olc}Ohsj%15Amh?_ItiuG!SSESRS73g&46+Yc5D4Aiyr|Ie<{$lW1;0R{8`K4s8UN0b0D!@b2|SY`~G`Fv4SXKZsSnhKZ;8cS_tNfVPb=5@h+1qQVzDoW;6|y1%YQ9AfB3G0`6Z_;vh|{uMvkcaECFPON<{8*`nYnw$?5qGN`|tTOQ}^?^4Z4PS2?uWsA)CA1p(i%D}svlJS0V?mUh6S(ej}{5$Rwf9<9l#BketDJTYlvt4}40-BAo`Y-uR*LcHm!)Jnw$og4Q{y^VENE04L-k5D^0H8UCLwJTUPO#_a{fd&?_4ZLh0B3<hj`GyU{^?zO?e<nF_L{|am||{zQ#DRAIfrwdFgG?bh)4sjrrKqnJ!xiaz#hbk<Fddh(k3Luu;k<$#gp+z(5B$mVTp{Tpg}Ufip4{SeKeCZ%-?HcPz0Sy1T8C*3Q~^o93Ou}dAm!L5BKpnJ%v4r+Dn|2%_U8hkSpen=9MXCYBE6Z!AMe9!cpZeK+eB@-k-(&L}@#{+-6|{0pyg#p{0!8X!q87$ftJ^(W-hiOkUPU@*qU#QB0ykMY1nt8A(;_$GG;bcEc+gAqSvDgwp}AHXLh_v?M7_fUD&I6z~O2uN|U=qb|3J3A=9u`g>CIh;rZ$RipAJ{YAH;nw#`zri7UtFLiMmYCvZOpA6(FS!rBh4IyN3evqRU+h=g*%dMFB;Wz$R<h%y~KE$rPype5z+>j6ym>3uf+8^P*Y!AzvQS*u^G@0xq%>U`<#EHMs4gJF8!))(z;8I|L6;wLhH1$E~k!d92LlUiCm2w96Um9YoZrUv`K3eKzGwK!tzqS?2Zict=4gCK#LSwbV(Msoz28w=iJ-@$F97t_%a5Vxj`j@!nPSSC-rDy_D%Fx}di|}YW^I=Jbh$pGGKOFPa7zlk$@bwCKW%j=aVpE5e!ENYpdZ=&&mAvi@nAkTTDZax5Zc{et8a}Iu<_f6+TMQ6+AUzH{mkaf}1KZkw9D8_yfJ^0wpcm@Z+4Kk`xzGHeffLIxbZ;BH{yKmoQF1zwDI`?B0Fc>l1L&K;$RZkD5}Tf3D1*@#lml!~-`ZlkN5f==&DX~n5{HdkbFLpL?OU%wLx<SY;yQKt|AmHNb7U{ldHHfxfp1TZ8fXCsSdVDXkcwp0lpGVIEx$?0U9?=vHoJ)|l>>Ib)X@2nwZ$gX{gv?f26pwitMJvobV=@jo4xQr5EXm+3Z!)C>=BsCx>s<Z$$_>=Y6h~uKMrL}j7&*>$mV9c;*@iz#?^njSu}=NUd=7K9!mh>X^nTQ+QcFPqQom0;O`^lar!9jJ#AzUdkggSVOEr%MJ3wvsHmT9Y-ShdU^DgeS+*geW{*`hZX#{$Xx)Rp2t)|W@e5^3f+0xSfI_;c_s^*Bvt1IsZ;T!PG|jSkC~|j|Q9%?Upf)O=0;_JBFR*fV-38{v68HSzqQ;Xi#;uk*4@>iP4l(kYVe3{!pAYbMG4$L4upGR*h+YWUOt^Hz{t`b%5xVMg>$_!MI}v9dM<<Z|?p1T`fxpE1EkURlnd2~Qf@^aZbnv=z_KvF@O!i_2*P@XNW3v<}4wnMSU<!~8h6-d>NamfkF~o&tjRc0RI5h-O+(Q!RvH4&OylBYObh%BdNKF~7Ao{U>+{aC=Za)qlYBVX(O3#MySaJc#lpn_O;OnYvA9iT%sPQZ$N-8=6d=#6}tx*o>fePn?0$V>JEw9t(N4J(~8l_t!p4-a`4+g#8C;y$Q?igO-pfD##-RprEe)D4+3^9z0kqX{h^nZgI+H-DV3;CRSu{JEH8ye1vpD$Og;S!grBtZ_76_a{n!O)uYEqmc&#b)9w^F`#sTEvK^oOvA@((EQrO@TL<t~LN3%VzY)w2I&u4_N?NpA}ONpX@2yX3pB;b265a-#_OLHmHIcwV+*hWiB!8$7u{YXRbna=HMv=g;H1mA|i1@IB!qDNkJ%h`RamRu-b@&O?nsZ#?rX=TAz93r!75ISl9YDZWcC1T6`VlZOew<tf*}J+{%nmWb5oVW`d>R!V|Alzt}tZvFcb1AjEGo0dLLs<W<u}%}{_IRczX<G~XsQmS(K8FCkzaq5SEb3Uh%#A&o`r9uaui0)e1x5!x+R7uj=PAw4T6yu1GyjEY0BrWys7rD&UDH|%w$Fz&1R5*2aR5m0s^?P6n9(#k<%<Ou(9o8uZ0t4p4(iFdCd)*V${?U`iV$`hlfT&sJ>iGu*o8u(&Ynp5Da!|wCe$t%e~cPPu|H0AYq=6=9FH^2qQ^MKeX*O<`k-=a&rngf$3>yH;%-sr`ztYVXRy)UksM85JTYMB8Jd(f;*e-mVefD#*Tk&Sw}3L)j{cI8+4bmT7;fZ0?F4*Hmhz5K%h4gVc7MU%Vj#GK9&1m4v5fUHo&;?2Uy6WNhEn+Iu<Kc)9@jG|%V%WQ~eNzg&k%kk13Rd+!-5psFG^zYCmFX&6PZ4zPn+=~P964FmxwfZiZy#QqYwJf~*B!y4|cIgiEkIK3cB=`Qfs-8EXEJ4KJ+@`Qb*Q4kQAmMkIO(@tP1VKK8F~;(OS@@ouv=z$U{vFo<CA18?64MVmt1*OI?QkeGZZsUXhu|-lXi&_t{A&U~e2wRn9e2K6bQoch#KcR>eMT-Q#w*2d#Ha&~50?+LzTjrT27LLUZQNMUAn&Nc#q){AIA=BiRYqD-|Hy01(K_VwA~q?Y<~22952*aOt$i2jN-t4Cf!=psk8C-pGOb~LkB$3;?)<$+5qi%;6lAEpoypYrfwsb^=Z@G?v#c7d*O-?8HsVP==bNO=1s1PqRdS02fr+{#!WTr~Ul8nyg4Xc)TGf#FPh@N64YLZnM_`K-8kUbADpr6;7uls#=-$DOfdx~+U*$7Y92xDD&nH;08m|I{{K8{)JJ~TV(>a65%A5y`xS6uM+BQ;7Dd|edU$+`+Y$|U`t^sI0(ZSSvRcRtaIhcw|Sv`X-V}DRm$buy=Bvfqx$T*&s$SGs2OZOX*E}Qa)>AikmGcz~`v=+eBX-Z?ovIqvPtox-N;piO~38n}R2JjoWMIvy2LR>{%lN4tZqS7_O|0;Ul^&ki{`W2E%6~l1s65wBGFuyn^-4zW@F;?<(;whR}HOmfeIaih{4$y<<U<WdvK!SgRt5O1?67<j2D^GGF9UCP0O%chrNr_~$@-@nhqY^WDV=FD=qpIEfd%ugK0k~?o%pQlb(sii=sMtBv|3vJ)ahGoz?K6kx0e||<mq=Cc<}+Z@wJ$($K%iAjMo;i)vtxG=oVL~5(A2%qWG9G@t!eSPgxelVPBwvQ@sL9f_HaP^F7OCC68t!TrZEk{O!^B4!p*cB9nQ$;0egyo7MK`I7<-8y|15x?0%zolWW$ty3zglH2t0oH7Xsi}jf9X-se(3?Kjvq&FTX;8<~;Dh2Gc1lSz@#E%-|R;M*$FBE83)*V%&^}_n@Fj>)IlKN`P(&F35NW;Fe1tyaQs4|6^g7&2y)t-9+6_k^I346Cq$U;{mYZ(`(N(CV~mEL%ARl|H6Etglr6W+v?Wh0_THL3EzZ31A=g#4{dP3)qDH=yIN)pFolYw-ozq8%><)(fuscg;qu}0HwH1*NcpR_2BaRzb^}_cp$XX2k>{7<ieZR?22?bJPN0JxbzBz;#swm-9VYxgOyfGV>w^3<Hwwa&<2rdfDw|_Ty4me?_(<q^RZtlNn_dun#bJE!cgZ_JY?#8cisTph`1fqPDgf*izv~A(w*#}OALs8~;%t!yL(H?`!Y*_-F)pCW^lw5njc(1!wAe<>hUyrx!PwDTR=TpoD4fw`?Y`wT+#*yg1OL|O5dA_CA7EzE864WUWHqhpA~9+DS8ogj8$=v}20O6!RzN1;UL)Wn4r1#WZIbet%j!~-9hsqS1wIkKx-kF(Nq!7umaZgScA{3mhamLlE=y`AyrzD#@KgN2@lQdBh$+jZyhp?DHD*(OEElpwL1u0PHyFd`Pl-pQvX@Q|uo}MfBKE<GI+t<>6r~R7d6o;yIC^Uf?83YcKD5FEQ%5%+AWdk|RBzY--s+|A2;wn1;aLSWaAhXQP7T@70BnN2`6BygZeVYOK!`gVO|8#4cbgtM)8D!)0KXFA-?k{=stVXTr2~fDN%5LNkkaPZFgWIMmcac3rBWYOg0a!$wt<WLsdvmqpoJ<8cCv7RrZ6fJQnjVDfv#9Pg&caJrgVM%Cu^EBK$VsW{atEbakEg-;Iu&~Ik@NtPenEV03N;BGDxga--avNAaTi<m#jhy1EFwY)ZnGL;rXQbejUJd2{rbn^$m)7`}c<}&FI9H0z+q#HtFR#wlMvh4nM5}8yNSixTR?UmmN0q6SFA6{Jz})bg1mm%9pf52Wi(d5JE+@;lQg`LZ+Y|{!n>TgYJmGdT<nAs`(4?gc;6a`HKc-0|pU&Yt=ADgpW4-g`j+HVb)zUt?<Q0XOrHvSCDOzu%P27WNU1KJ&#i9&YE=C5hLg2VeIHZbbU$m7**~rqEd5Z#&AzbBTMy+tOou7$xG^~QBCP$!dF2WQr3VxRz_dYE}c#=b>112T2V(0#_c7`s1~!;V(JO>&a;Sh-RcV-o-W_NynXsGnXvmv%0}V~eR07x&r30=$#XtZp1?(Jf1BZ5*QWrSs1kefF2dHlu_$PO{5TgXfvWaiM@;L3E0Ew(8^+5~#syFGoI*$S9y;<AFb*%Yz+l}Qx1j;U)cyCjZp)9MD|H~?=;)1`3UTt91aWo0Jodws@aX{9VR13%1$D7fP$hH`R})w=S%ufL6AlEJ`nr@O+L%m_7H)ZfeXBy{X_w3^<*9;%xN?{-%RI^aDEu=rbm2H;)iDS(R?DSl@D+L@$5Vb%4o|^Vd7Q)3U&~W)xNkG#)J5HX=nkyq$NBJjgDnw+l3Nvd=Uq>rpQbYrnTQYVgxf>ja{)^dtDx|J{>6uV)_ma59&Tjt4#-yQ1S(53;EFP^HIXv-`pY-E&2jixsL{ky>&EE9ei<iNXaZpNq|Xf8;v5(jxU4V!jhQy~{s~zKbhW?-p1Zdbc6UN9!lm_wa||Idtn?=P<vYi&JEn8z06J|~^g>uoVRAR#FCPldFCAZB?L(+zWs&)(gc%b24l_lr=nP`EC@Wgi|5c(YT=|tIEc5=LFiRKRT?OZtX8=b;NZOQ=DmG{VX_DX)=CH>=*X6E>!`SfZS4r4~=tp{lfoSKPIpDQPN@lv7w-wdtsXLn_z+$ZgCp3vM1fAB_MJzVH@Wt?8L<F+S%}na<0)^H41EJIy2fqi{S(jRjBIl13yE~$mub3!%K>ncs&8*DfgWZJaxn~V2J_`GCksDvhd4`UVE#$JRcxCn;=(hY$dQr-`_0qa^LGyJAB_^bb+*jJCOjC)O0G(~=yY0aZZWe}jEO}}J;3$wlrUsTIsyrO*q4&Ds4Mt>B(b2D>@7(?*B%?H?QtjzR@}trLnlCKS>I@E)Mbf6hPyzw=Y{kXOTcSX-$SXaBT^q(RRpJk0(gYI<772TEK~}B&mpHTm+A1Wb=eYs92HVh>jcp|FoaoDue}J~r6c$i})C??>JZ-dOUJDdP?M`DJg&)mRV~Vip(Q-bL&84KgN3uRLfN1t^L2OzVSR7}JO&xyL*hHZO+R3F%I`C?SC<n~IOR_lpW~TcfUWs3gsTIEn{1O0poMfDgGbXYe_<v?U$So@(B4wi`a+87fag&LxiKkwG1f>L{1e*-hw&YE)jp-@5Hqvt@x@Y|6>uuepHngo<$G(Z%O>!9mM<fB+FgcD)oNIKBn!+fjGPo@YCXvZ=OXb$iE-ypk++Igw)98|`=C3wxOjB8FGPcG~Xcs`wsyP=#3nY@IP%?2{YuVV@@q1!h7XhU^y3L4f<=)mV7XP;4Z>X(BoJ1!PD^XTYXAK)mZ+yl93CK8rA>)7rWE>!Xi~}g%1v6|*-d0X@f5z2}67;|$dnn~X-SAX!P_T(20+y(G@=|mYwK0n4#2F~>oJ(9YFt=}R<HpUHqV5sEK&$FSzdTYYYN=YZnJglSw1v;R-2YYc)6*egTgGfo+khfDouQj^y5$JSWkm8+n7Gw>;l8G}E~>W|L90_hn<`nILyWhRl)Znw2)>Z`Sr>(i_2dc;-nxLAt(0{_b9GId{(3XkxtjZD(trj6G|+&<QGf;-SRerj5(O|YaX1FxfC4B9a3F#Jha)mc27yhJ>H-=lP0>G_DO>;n5WqocI&loHqg3UME$f;@zTvK-J4er2J9anda&fN_{igcr+$4QTW^L(IxAyw)T+%u%^tqZjH;J`Xt@mP(M{@zWj2Ufugw0u^>*hajzEtCPCN@V#=GSGg71u3kNKMB!|8Jy05^0ZkE0D$U&W@8q#h`Kxt+^J#gsm!FrGguXRc)Z;3ocjm55y`rzCht^0o?4k-6K;hJ0I&h=5WY1)7Kj!JNb#TYmYo?=A!$jx7Eq-GqR*DGA_1sx7*qNTZA()=O#Q!R|Gf|zz}gbOy@0P9%ZjyBA57^U7&3B`uzK<?;^SSo35ul$HE=cH+1Io?$wJ|CF-0b+V37orfer#7xQ40^Q1x9>at$#brBg1d{^)E{;iSGP!67hmn6me;u<0m2u(2F$b>?1U7Qn+@ML|RuZuWLe{Tos(YB7;K|1&Ul!fZe@EiH3N_?XGYjq*w^immRmfJQ}O@8J~+sYQ9NYpMUrQ>8GjD?~=o-k#d;zq5hg+$TBrqmXXg#}`g>qxpx{H*p{`*hBx>z3(iwCy9^z{?;b1{l}LMB?jI<+nSCBKmiHD|_Oqjk8FTH&Xjtl4_Pp7ZNgt{3hB=K%NcvL|S;K$e3`q&}R;RaYLBybV<ZGwOqhwo63B-qZB}BOILTvOSZXg<{*XB*5ul`g=(Z?%gR{YZSL+n7iHAUDK(Eeo%!Hwc799ejGt*ny2(_3-PLY(Vzai}=x*uq#A(EN7oB3Nr=wU^Ds^UR`_zxbT^;o^G>N;nqew8>93)7&yzT8Aa4HP4*Hpwbg)Y~-mGe=F6B%kM)hk05*zfQ+DOig<Hgs>rY@PD6Z0yw3s%xqAqVz-(`iLN%2z0QJ@ed;biF<ALJ|JjJS#$c_zdl>LsgA7c>POhv+v4|Ur{9{qCHxGib6s0kC7cnS>k?;;5nEHQr)%FP-QXbVPUYZf5igeR>Q-|+kx+CUCk3W+&9#l<!9>;Qwz-t3CTHrNnj&!&W?0{x0@#qK$U{j4I;Xh^AmOt%xQdsDht*A^VeuHVh*A?-pe9kUlJEgiVAOknuuw$o@hspq8VV33EGXc02|y!3cu#?c_aQMmRG<YDDy7Y4vq=ks2P-OaLG-)@3#s!=sO13{AcZh66ui_GxGhD=!eN0fbt3UP8B`iBmgV8$CC2#hWL!KXFfk^Pk5c#=4M+p>SbgsSd3Z)djaKh&+8PQDjp!Kw0w}T1$9s@x!JZuf$-M?lX?+*blbmBvo=8?7W`X8osmC$rnvm#06dIk%dy2_o!Q@DoUgLRBJw721L!%T_0PrPjpalXdIJ|@w$E#>ylvZ6X4^`<@A}G~)QcBMxV{vdOI6xH@$fJ{xha(vT>;dFpK9<MnU|Q&4<5FRXknq+Q;YC;%3oH);G!7i#BC%_23Nvk8WtxDWj=e;puGtjzZC#%1bIarqMpu(#?DZl-$!}lIveh}=-j=QRe?@eeHP@EQ`nRzzzHDZsVb>eg87mBL)F@3~9n0ie!+(?-B$Cf}+g#hee_~`BrP1cgrD_Hsj;cFf%sE#}%?7Wu6sVJBzLF@?CUIAaf#i*e9e$MXaal^e*u#@eEE(`X?F=Xb_#zm950c>@`N?~)Dn?i&h}2f~2Zw__66pv<lR4rj{oE4w<@}gY)W1xjo<cQiM6PP<>mK3F))EHz<}4!dYFO5ur>Z;r#Gk3VQX<(lN!Pn{Aw8*4D&*TYk0MYtiY6Wn=7dZ*uc&cR4ju;&{gIZwF59H-Z>N7V{r1ZGpPfxPQ@ORa^h{-`476@{M}E&$X3pO3Y=8W;jGQivHA7Oaf^Ky{TAB5ct+*)&T%!phAjM&@5Di&`e>m2q$fKfzX}_dRBop@JU6==xPhsBUNnq233?^;EGhqKhq<^(y%U;ZXH8<<-er3hhtzSr^b^S^<5xHGp+5Ng{l6Vpd3m9lQcO}}^Q*)cPre=hbcHO<q_?<?0xx=x`RV-QF1qIN=D^SQLWiF9q!}5xfYd_13bl=NxnyIoZDwjgdULR1%LuG6tP6y(2DvR}P_VXqzm6U-vs^dU8fE=jD!ZNU(QGU|a+eRtdmui@w$_$+P>eM-zvhU3XXwBtJ)MVOAX_o+_9usK^!$%y8P+)s@oKeI?ecAIb{Yf@;i#y?|k*3|9pa9hL=FWEdspxpIDogBbSZ%)ixhXb_Fmv5>AEmZ0g34gs8HmBnYWid{DIZ8v{koRR%Ued1j`a4Y+jh*X3{|;DSDc^>W}+vt_GMU7Aff}48YYgRi*pQ;M81J3Fy&fJ<#fNXqKj}kJK$*TU_e5%RaSIOsf$7X8+NJN^sv`)Xs{}zZ{HlMV%o=V*Kdo>(!+zSte_7&;eVMbd17Sx&##`1lQFlFIUbPAb|+zOwedM}_LAc7aNU*C7@TwGOY?E+^!uZ9+pY3<c_nWqqIR;h?~-zJUU%hZO_=736WwRK;%8H~G}86mwi0C-%xw{3LziKEw=Flizgl7{DyC$CnWt|PWDqBk;|zP(G*w4k*gbMBwRL|c&i2eXk09^J%@i#+KYJM$9a$S7(d(-2o4W@0TUIkJG93~U-UD-BU`aM?gSttJtaDrDWfMwM7$Qu29e=iE+|Qh4BO{)EES1T{#iC1@Ki#plZdvR9O7F&211B!e3S<H$K|Rxbb9L*_GT|+-U|E*Ml1<U*%5>3RvGaL1Q5l!HjMg2x<JVbtItaj`bZ%t|2!Mg&V4#7C1YB<O%;vOxJNAF|)1&5gtvP$bAYr|_(id{mexTHUZ!2Z5XOss1#FiXkbGPq$lxx>gN)FR}-MiPdBfZ@EF=3Rq*(PFQ-_6<(5k`su1Lhn$gT$6|;o`mIKyRZ{Pp;7+Kk9Y^v)1pfy4tJ?pA}j2;??c088X4)K*mRlN2PXbL7YJ>(5bg)Vu7yLRxG}l76yo^ZG#7Lwy?agt~I1Hb(Be)yls6L_w0z|kzFbE#CG#NsfknrWvJKnG^s|V#!`8z!PKx!ee_~xN7AUpg6-Ya@v_Cl8MW@X)g1DlD#LC!a_!qCrcRbo+SHs&^lYf&PMNob1*EKA)3?OVWQGRkmRr}?MU-KkHCm)zhY$v%cwgcg8WNqlM)w=B%YBIA;YP}g#ZrNurE)ACTULoxab2;O$>zzmq`BR-7*5vGUBf@iW~>Uso}r7f%#|*YGbeNxFp?I@{nX9`A)?Mrnq(yzNzW9dJeuJ4?U%cCnYI1mHl~}rnp?_w(}EMET7}@>FY(sQ42~T?1PUb^di^C4#t@k>d~4^OtnPdx+>oC&2nm`FBp{#xNi#?GGk2WZsID8nYni;7+)#b@H~Q^=?@j#;yKN^1!MIK=nKy*l34_xI3Z%64&gSf{Jzc|E)Myn914xx~$s|qWjW8F;SF&J%TV32zH`m*)m@vz^zfu*lh#XUNi-{LdE?!^*_DDKjmW)heNCW|2#6!vj#sYm87nO}eyS->MT5Ge3V`yLv4cy?=`8!^T%wkYtW*9-BoEnf)`-+%HYO`Tau6Z684MZ)?gJ4ULHfW@;d}`1BTPC&*>Z@2O`f*P6AfEL^I1&p`ma?f?E=-CG8la^6B)1y0&%1&94-iUfHB#DLDs7bOy27Ccsn|d&Eg+}*QI^ONssEWbe}j;kZiM1@i-?GbVBb8osc$xkEr)V6;^LsffTby8=X9psyvfCl{7%p7x24Nx&i<*HfGTllQW>EOa*>ck0X4M`l<Qr*3s1ip(QpwR5fMST&<jU(US#}>i;DzFvN|Ve%8=|$^i^A1L|5_CI!-1^>6KACC4DA@w*ZXb<bj4nK|%3AG{Rsm?*YWqOzh0$tr>I(X2EPcSU}|WWB5Q(v8b32+z&$KK?R+)nX+FHL<W=DNjYR68K0i5$id|EGI*hYDZvHO0;vl`s8G^?AXp3_-6vzAvH(h6<!P?$To$Iu+t{Y1^570nL{o8)(!1pu{_Y=@k)Mn`2vo2_7d7%-=zC;3EgkZ|YUi$7gBMEm_RH&8u)JSY@QB1Q{3JIes}G5&%akVx3m6hE6WC}p(qpl#HXsy0kcdbS6g<GE;62Nf$wU-T#iKNkR1t|P0+|T5b5-8+I3W%RheS3w$RK;(Yi>}fC{0M^VHw3VkO&fv28$IP%tysDSzuA0*fc7V2tb-TqXrG2r}&TrVVx?~(==qk*yrOS@q#3D2rtV@7K?hIw^1F-M;KW;5S9x|O6pO*>H;AMhzKuUrx60eAT(GInhK&u^B@`;jYbn;CxR2<3rY|yoK6IV!YHRKy!I(L@Y3$23nOA3#YyjpQf9r^VW1RbG!mwyAi6w|PfSd(r!XE&7*W24Mx)U*G7vRYArA~Z27LLlG{hmH{MbO0k|>pkN&~__b)h0Qn_bwPTuN-=MQU%4h$!(|@KnzW_?vL4qaBb{VV?;rrDuq(!bj8mNWLD(i?A#X#p}Kq{bEkb4yVKWh`<zSTO36O!5Cw#-}*-f17q`mGW@t)4@Vruv_((`20kpRWQj5sjV1aBV_7T`nubHu`Et)|3zC*vPgi?%Fp!Ala5N?&I2;bhnDGN2QZAJoOVz2*YhWcI02wKU5FbyY(cr~xxksh1=6Y%Ca^wexh5;I{@gj)OB87e!BrNfWa}3##-?qW&LPx$R)q?;Zm^4p@7=Z}b${8I_gOv}$svZQSgoa~td2kTDo*x#Mk3WzG5-vj47;_JOND2;&oj`NFgef6Q7l9E^Jec?g$y5(Tt(+Df&<C(qekJr^q0#9DL3oc}=tNIJgTr}%6OQ62eSrePM1hxG=pfUCI*kKKtFu7^D8d8b0VI(Uo&ycs;3h%^v1i5Uagga|s|*}Bud{irgB%xu=bOy05RL^}AnSA>&Z9WEkQ^9~1)<<b3=D+0yq5rDQ%Ufk;BZlH@j)Rr)>^L1$FlnYCEsV^XkgSfx^xE_2N{;Maan+|c^oMvTTjFwD}s2Df<Os~X!9T#>B+1J9u&6I>2z>8&{~voAhoFEKxu)PrJ<cjJDsE|B_~o<ixAjAix_J`wM6;3K=B~($sDNN3C`|5Z(=u_%{svC;6BA7=HT(Dgel4_P(TXs`GUeoJ*)^6AUwQK3N9Pf1U*n%$lW%?+fSpV*T8rZFJJV4AyHAmu)+~Rlt5ivJP(SQ3RW7A$H{<@fmi{#l?%)jdT`K{E7PvjD0=*YI1)!a(YvUK-ix3C1C^C3QB>(9xIjlrjXA4IT)4!CScm{2oG1baA_7MzEwn0BWJ!h!4)0YYGApy#dyh3vb*UM|)rN@=a2=@<J9Jzmyr<xBNeLJc3y_NjH8{b>CBl>{7E47_HT1xW98RO#t91yh5vGKZ9-E$BscASUya=elUl2sW<9Q(YNYPUc)(!Sa5MIy2IW#q$&a>sfl22h8jFTD<Q&txS70q)o09u|*1Qv^>*91~RE}RD9(+&ix$$9T}I+zQ}!Q@;LO9*?s2%VQm$mK~06!QW0E(BPBc}~y(5(XK@8WQWd)ZIkZV`<fvR$d4Fz3y)75j`k4U_}DJJ~Y@kKp+91=TM=*n?x=o5L<$O3%0P(Xet^E)J*978S^SGdt2F1U1o&MC034AN-}>Y(+Gt#lG@Sb)(FG$YHxFE4tkvnjA&}aWwvhFpt_E!LspGGOU=C2wQN{Gn=4X}W5f|^uXbN|zcig=rpffpj2sWE51MjwS5%?MrJUK9GhNkm5k?OZ=dN-;Gj{~^6E<+$z1n-V#@2hpg)x<+03L`iY_fx}kHz^_?Bo7LXuPLD111HCH26~Xl?oJ~fu}rp8nW`JWY#%SsR#f70RXc=02~^c3FP5;G#XC?J@G!YA<5Ls59PB!DI66+9V8iQkTHN@00tls0001Cue>53&jPj4^fA(BGMYn`9Qi3yTpu-e^ng4#EbES~M1(UtW(oD;=W>vDPbzFznffWCg;mH(-8+<(`!G}0_RaTFS8<jD>u#EY*)~G7x2r^X&Y8w(JW_Y9h}YG8_0hm%G=y(f{@_ZIaLJAo9-`V+bzk~-hx|t5q~^zsyb_IMlB?h3+0X=-EUqL^OW5&#(hb&>k2dxKu7b7<oCyB3-;iG?kut<%47t)uVI%qR;v%1-@%jJ~?}x07ws3kskiAVD!ClWsxfh34KRAfao#h`%3Y20SvdhKT>>HKXu=kIg-t_rbl!Y*1k5YnTnm7!Y7@+tHn(p^T&E|U?gA(|k(XrFOz(()8B0ws<q0uW#rWp7v;+&J@%SEA~ko{=GUVq}y9H^Ea&V3U_<y{Q6mYxU*Ua~5HDYA{B_cSS_HaTt#-DA^HV{*())-KJM6kgAn8oJCyJf`D#8<NyGZwudsKHx{+&{1*6*WWkP&;<f8_CNipUK1NigbE>$Mnt4@SPkNCqu8bfW<Lo9A@dliROp(N0F?FAkCFjO%+i`eVxigt#4nCA$VdYSlw1si@@Ej1c(>kf^kG(D20m^=L@Nv$Ztd#jx!2)A7WLh4q71yt7(fi1(V`KHOJywC+C1~lbxo+$?%)?v5gj~@nLL%jwgp1$k^)iB$>bo4zw~xaeL1RI)G@j|f(g;kl0P{DG{uv&lJ_$w5HWZSZ1tHTy&s+o;DY+W7(*Rn#4lhOL6CB_gocX4NF?1D$8fOP{&+qp_=xVOgJYy2xNS0=M4&aHO@yrpUF|<I&iH9a`c$nFemkp!MRV2aG;TS9vb!a32>&MP3$Sa>jB{kK-kwqte5yhK0!Mm`;=$9O%LY{DNijotvI<T%o6BOcj{&;AoK{GV(hazBwOJy!PxLWaJP|&eV*<5aaq=X;o?eOb961i6swyN+hw46+8ON+M&U<E6uXyY$>S}8@4_4r`%uZXeHRXDP-htrYMh{_FP~C$Wq(D{)pX;rX$A;VyVYsGu@WOwXemJHPX7+|5y*%GxkB6nKSp>Hnmw?ANj%tbla;<GclfAsnFf2ja@-FbNbJAS2JmkDyeIO|5)O^!!uokKJR<kr?_QCWdQ~26Gg?*o1*vc1j(-PZ|AtQndnoV}5s$-ti7^_|6TLBn<wtX3#E6>!i2`(O%o4C=RfIS1g%@_&Up-$_#mT?y)pFNHz4xxDR>J~Hz7dN5VyARN?LrEGi&gpL}BG(D6gXWEmVIiiP&80!i)&tNDzoPtm;~8goJtXFYJ!dTo*PWsl%*i{I2P^<sw6rHC$Q57YgI|HNW$|c+q->Q_(s~zfa;nuty`a9#L|)Czi^}(k$DTBfQHxv2q_c6A?33)f(7u<goS^uf{wR69IUBOqpI2gj*!FrQxPNh?L=P%3{ud51E>?%7HDAq9Hu6<+XWsPk6K$nfSIIrl?5l<?9%ByBKpNQ*h?AKnPi>?Uwa<j4j`Yg?Dh^Hi&oR>7y*fH!3;zc>!^B99`a&6CKz_$Q7^&ja*?%-Le2Zwlq|g3>YtyRT_R$W%Xf0)R6I>clA3NxpLrF1_4!r8BdjS~~h_l~XfM~;dN!biD6dipS5Z%IUCQO@+|9EdTrE%7-x&i(-WCyol!O1FjS6*4zcLR!$K<f`_4d?^Dn7PojJ8p2Z%D13a-1tirnvOr(%-*!v)yfI4cCsTU6C{dtw>>a4JI8E2ZT3~0a42VaTSz}KNm8zqIrJfjj4l`k6ZY49Zk_11<)rV9Gq6ozd5L_RM6u1Rr8<)|vj~&e5qfnSNWSQ*hk=`lru&sgAqvVNc53BUYt3?Ek>dvsQ)1B`q|W9$jL-gM*=y#8w12||g)^C0&aP=ii{OP?Dpl9o{wu=v0~`kjQJ#v~L1!8K-rV@e6RY?7wxnHWSN(678Vo=89?h7P_S_qqjeSLaA|AHG>P-Ebxtdb*kFogd!@8u)2_`ov3iG~W%GoCuN?xB|rIPQOePrP$%j-DP(NEfE=sDBhG9SYe-Qto{><GDTo{ZZ9sD1IW)oIymoB`-8L14p86VF@#sqOX(0Hs^o%=Y^9t~%tvu^1NBgY%1kXSW6Bxi6ri5~zJchV&p7Fgw^Hb1NUXz)_JA?4g2Y_ifpcPtlcEi5z6ZNT(h~QEf8+=@F2tH!XK>M5e0%cu1mjj98p=dm3^vzoBYn&=w=jmhIeJs#Wv6)m$cK(B<`dB(e*QM6T!&lHx^1)=dx2acVQvr?=X0@w*(=fuf%uWflZ>DA*u|SKinh#vwSq`TOsmHHmBc1?uGmQ+s7T(j?FJ0;4r39*n-<fEv{+2kqy^HCxb7|D4~5)|p2fK=_JqXboCLWn(;;s*T9)LLx)8%`W_l#Sj$R;nE7&^9(x2|J+fbmy^e{I)%R4)Z;B-;RK_Ai?<PS_uJEp(5bnI@C&#&B?@!30j^$JY*|sPUd3Ai4z;27WW=)@iq`)K^g#L0{D?7QTvg;Bg$vDDIr5P#*KqN`0@;#WWgtZfu8Y3nHT2#N`xFiMv`!miCOu*%PyuQY@!9cvMv35)(cU}!_}2Uh^l^|Fwk1QU2&ZL)N#8G01eVJgn+8C)!ScPOMS_mFQ2%JjrFhZ9&?K=07Rv|~J*1b>+<PghzmYuz{eTG>#DwIip>lXRK^$<%!bj7B)ZyhA@~MVw{^Yc?<ae4^#oR0^%?A4ht`U@Q)QVel5KxfSg}YX*Oj~5cr!kyq%c+ED($ZUp9*~62{S8RN6?$&U(z@Vfvt-*}_XA=lK_L{HL-2;|-=_0lkYPD6OWOJoyAQ@-OATxD2EqB!?H9JeoFc3aTgxD}W{v*PLcji|D1OKK5P@BIu@cXzCqeV$v03=sB1(M7t9R?1#)Tkh;x{up^XgaL*T;o%k{z*PHEivQUPY*Lv4ty+J~usS?I_LnZBcANspS6P885)R4C(NgxA;a}Q3K=k#oRpH*UMp*=_l88NrD+f2Zt1GsbU*$o7RXl2W)CH6@D2bg#?!es>lK}6$8<kb2Y@{RP)cSOFYB1b6>UN8gIGfR#|!VQ#m|c{zO<|8Yj5Wp;W*2<+Bjk)i#_%+B?nl(!u$ni73samu4%|Alf3Wf7L`CKmx%i2y7hR^HBm8j{X`2H!f0i%2grX>yG+&<+t+hLM}8(yI`EaKjeMWuge(n#0j!0M{~`jT~rfULK2<COxuD{kIbnYmL!ZoHrs${e%XAJ(i>o|J_SgG3=#rS-+RaoOnni{D>(W@IWaIQ10We)oeJ>u<ix*7PXH+BtKe%)LvUavN56Ipo0oo|Cvf!tnl7;9B~ZE&yeB&X)S(}Z0gCb3bWVP;vH&Wip&H};tB@ZKVseiF#COPRMo?A*g8kZ5S}E!60TQ9C*LiezloRQ6s+fU-Qo7Q^2-z5f>}TXVCYq6CKfau3aS?zOf8>^6WikP=W<tb{<_-?~ZfuU@I?)%=>Ov>h3OmnA0Wi0T;JjAflZE#U+HF4g6H02XiB?WuU;M@Iu_l{!;qx&#!-^^mwfZ?iB(lW)yIv`ct;6-mt82x)Zq)Ejm!~>0G$)rf5qtn6f$M)YdS!{n<vRnvV9uz~%&7E$lKy<Tvl26WVl$uc>qB;$j_XV3Fc=Z~t%=u?LW*qDbOSVKS*SnY#|*rf2$hv@U0m;MkONglVUxEHo-LRzva}`wQDE8aO=p+xM_U@|)yiIVf$unk&n^L~B6NKg>mdu;{Xb2xqk*Nl2DGtDmYW1fN6$(ZcK)@2i4L%#X|X^+^|i>E%7?tx;|O+k5{&;84#DSRvsVys!}PPSfAD2NcETZmgqE&wZI`P;4ALHg4~kI`DgmSq!RofGEx~dIY<N4R!ohtu{B?k^%3x)MhVNiTo+F525UTXzr47CGNW<tG6w%Vd&Ql<16<Bq;0)vflxy(eklG<w70#8+UkayQ_O~rIrTk$i=9!y6zeH^ydug?Gl2PqWAkm%?YDGQ-VR7Mdwi6Gk*1<pnxQ7L(x+huR>`*G&Mf6S3ei2@{Vo(>7rPFw4p;$;+^HM_rJ&K+L8z0W2QhP~?+n93a|qVeX-B&KAtvA-EO_970(@sL9VxWYlWQv?fF5kO@A2^Rs71;FpRB3s~;`);~TQ`fE8Xvq`W5&0jIso~Q)Y>yV<NXjA@u=;KP9Pd6<#R~aRKbe%HFTHp51_MKrDNmP1rU3U!E?gnII`hHuvIz$YqE<y3s@B5zX&XTj*fethXa@jNgdy31TGNpKhE}u!OIr|G56L{7tPdJ%=ZSalZfCw|E)3T!HfphLYfYPSW#Inl8<Tt3!wn_yhW$9*g@*&%D#$UpE=@(-eG;@m|AkLu1iS(f;HEg<9E1GsZ_(EMR&*hidLP#)8f!ZSorz~7JNFI9=7oPPlUl(N80hD7+$<x2N`f^YQno?@<_#N851F_(>E+o>fx<f%tfrjRbq|?38A=rKXs$>1eqh<&+hSshe!z>kvV+20O1L8-Uy2UQz@ojmm8hd*jj>Vdma$hV>Ky;`-VB28=iI^*smTy%#^UWH2Q6R~bfqCMZSXD%B)Z@M@DGkUE?=wYS0#hr>r}Po$JoE6(;D)So|iG|p#(Y5(!qdj6Gh=pgnA@Z^`R&IyOd{TcgWzGsWhfl!(^JchH(s@d2dpH$rcK+=a`G#f0ZIy1R3H8;x)w&lxKnnp{EdPtcM9v7E9j(3O2uZNE}n?G$l*5gXex*2OE^(e$c@i(}A=A`?n{3=UX%ecie_}SvYF6fHd#G#biI?yl2n8WCB6I=-A^e1buRx>wDwQeCqD-FGUrF4@ulabc-Mw0Q0$WqLkt&kfjkn4bE0$_r)jWr<#i-!Rki}`a}XZLA#ku_H9huIV3c00&=HN?!yAFhglFoIMGu{vLB$Mx|aiYz}u@R0qh&DUTD%AU9$XrAVSk>hPxTg_~dWo!9<}Be&clPt@XfQI8=1%cNQPkUHVUtai{JVUsM2HBhWw&-(J0V6a412E4-~@{4!q^I|)8|7P-e>BW{WGEK08#G=3c|_cGCG19&RLTkscJJAv02Q@)uUM$8z)Z5ApS0X%6YS7Nys=}JERQ8XdUKwjp4505giz<ge#@=d`I!i3B_RHVI~KND6W@Ile~?<-9fr<&_Wk(b!lZ~*IE)&|2GWrP|)>1O?`-WCKficdRqIIG*Mg~2}$cn*A_=e||5v4V}#p&YKgYj?zzs&!>oLQhzkZN}dTl##(dvB25U73WM+=1CnKJschGQpAh`*v`Qt-Pp7Ew!Q*?=EmN+g$xu{B#SCkQ;(loZ1NgCph)=Om{#xs>SY2vYjB+|Kq!t^6Ik1sn^h>|&#5YUp%0V7SYOYFo30xM((7S&s^uAVk1wxP#M6-gdd&R`mAvzqP*5pOH-JhUH@D7MQ!sk0bE%?ZCXf=$2?C_gA@8b~3KMy~*bglcYkLkohnMSoYsZT9{!?6nsV~?E`$miK!u#jQEt2QcYt{fsz{o=9|Azi@&|!zODOA8vE`ZU&^N)y>W}E=Xi5ZySNYl-j-Ns{E9Nb_zA+eMilYGuD{2!qL{nOK$VGTTk1P%dQ+OmH&4V@)T$Xn{zUFSd(U5mWp*@q(ftbVltHzTYJj$}ZPCG+7C;OOA75n4u(B?3HDeI!AG>+HIfR051R=Z9|RVfcn5>aXD<MZ0<&NjOkVn&2!Rbx*eeoq_R-)wqTr!WFi9IXtQ0?Hjg>3xEHiCaqX>Ucj}v!PkD7iE2mElX6`PlDx820kf9y@C6!zFvta5tGqA2tn2A6*i;8%I~XeInBF$~m(E~EcBz)QYIqXnNm1}X&awqBjFC#{NcuvsLGI8>f|`ogTq%*o)VKZyIk}m}_lKgg&Xpm*TZUrum!p9=^swLd&-XO!!h$XY-JRQG5z=*IX>I!aRO<S+&{;Fyn0<McH;+yf;Evl<ok9zp$J9o6?7jhELdmZD-Kl|he6iDEQX0#k=8O_+7FzSgmfMS6d^zAvRW$N4cir^|f#J1d(d1cF+hiGbvPF`>!Rommnsm~523ok)`m+}X9~n|J)5hQD%g@US2|+X%Z~0pT&04VctjCk6LhxY)x0APnB!2|f`1^eI$L5xt`zcz=1#pzb>)$?0aQaT?tn6zbP&YR-8&}%x@}HulDRL*;<*A3AY;h8v=d2JZ{-pakVw>D-&r5h|LeT4BY7jjjKzTAC0@`)(fTTS<t%Ff%1~=AyU^Hy9;7E*$70O*jC5%=EHOsrDt3|0NH}MNC7IYKH{3Fi=1#_nd3OMS=+X;&W_B%U0m^Dh2zqJ<8iR_j@>_?5>$R!9<p|#K;sV)-|Ry@6~wd&pSbL=|w9`D)YLZ$=zt<gdD5sddK;9=RvsO7_C_fLg8tk*W4N>x1GhOtsyS#~F7Ac595WpC0a4{3V4Ho@|x?7z=kepw!{hu0_Cxw_KE0VpBh%@p!LRT)%OhWMJkhZvm$i$oehuDoiMz|IF<FK}twh)W~f1a?=cg&cTG<BtX$H$b-u2_3<JsI0ZhSw(F4CMK#HgeEx2RBkHgqlu`LTjt7|7~3jCk(O&1&A>w%^28T2Fd8Il7PT!klPRU-1O#B><g=8SjCx&~f4JcdT=L#TQY9AU-Ma;s%{DtrjTFzM0e}vmaYdQNBc;T&Ydnb8)fB(&WNSI};tR6CRboz04;2leG9kt}gf=67qCQ<}@Kh8!ri-yjf(Krn53Via1X>T%n<zG;-@2R;^aYwQLT~t)gEJi-SH!UIyOV!fQLd4%)V-D?#m3R>Sx)&>Gpr<p>J99U;y9jV7-$qr-0(tEutJFNm!ll)^$Bgo_(2M+wnp|sL%ohDov609;4{`4Bj)>C7a2~qrHwiW1>Jicat8hrO<P$Z;lx%fL3WXC#AP1%?Qt&9bVmv1#wz?wc>=!U_^(zLG}r}$luS;B?$(bJ&k$q_WBsS__X`@4=(vC21ODwh$}uw&5QDCU3Ii^+H8h>0x6Hi7u+2xy34L#YsiDbP0j2o+mvsXk-=$T2s#`>GXJHAZ+PG(*o5%#WVTt1UX6~TLBX55)bQk@uaGyi_;3G3W;l*ot-R0Gn$WNWff1r#jTKW1aEA_?0`N#`*<Y!56V4xm*($?=%f#~a)y1yhR&}%Hjq?y**5Ug9Ic8##P4YZ0i7^J&x>jpD7nVG=188Ea(&crm#&{vF>x2mYZh@4{y;#xM6gEXl@9~wQO@Cuq6_R_*go-bP^z)@s<n;Y+dnJY0Ti8^k%yh=k%E-okCKtnW$=`PNy1v(KmMJF+1D>+iZ+Gt~9A(@EmqU5k~!H*6|iO=WKhdqEVdkjF1*f^tKubQphK^~aNsEBBUt|K6=$hZ_+fw&8IiE?g}NCC*`tGXstS9bD%3A|`8`QVk#Fv-e1!F8DV62%MbS=l1}ERkg>p|Xr5!BC0=k!`U`el(owOVfg}?cxxB8zMmfarRdMJ++Y{-g)T!XRG3e8{;u`l&@WRVZ8(x(#I9R<{Au?dciJ#Bd!#Dn(fkHD%5r6f+Irm)#_oO&V*QUt`?tL70pF;Z>zf8jv!$ePFgcq#*4L4z-~7eVb-Xnp~Smb!|GX+#y1-6%DHZYj)<87MXtI){JALlJqV7fBu1>hs_eSGJfINggF?5sU=XmW;5D%s53CLGu#GDn{3MOwTJTzj<n%|SLmF8F5%4Jvp0x5f_S)%6<+1+M2YP?DGF%!HH0kNnplMb1$!KxJpc*qQwc6_8AwQGg-^K{OlJEyHrxA3(y;K?K{<>FvV_Lm6!muWhjt~xwYCr&ossQ21tdLB}fNe$Dcp|0buzBiKE$eyTvZ&O6;dpe!*x{rhZU!SwHSfs2wq2<yxEd7FdS1{VESi@Y{<JCCs#fFl^TTU!qO6Hnf-z@`y0tz@HGq)dkF3(bX~J-VLsp7XCi+ujs-8xI-r4RI$+Swb(J9VQdp;zj*QqdhML#oIbBb^k#Kh_(DWac+kBoUka0LsW?p+?ty`D}6o3_@l)-It!4!WL>v&2^WOx=13?XS)J8qFH4YA17F@yBH<YAv}n&xD*j6YQB_xB9Xy4%`3IVNB3MO6<dW^=wKLHS8PJ%EIUY77RF4aJ$hSP*0mgvld;q;wm4N^f!bhn8hF-G!BD<S*x;nexM(TBq_v_Qb|v@dk*RjbB~H(Xe4E~vWMs8DPzP)y-IS0P`YU9)<2chOoHjt6FQ!;JatZ}4aP70<1jV}APo|f_txP|famo53AH>3ug1i~mZBIz*EWD@vOy32T>T5;?kpL(3d1l;Y|L3a%x#w%Y|zfqLlwv)9|`zlOE{|`6iD9FFHb}TX=Q^Dbcz%%4Q>dG)Dx$5ZQOc;0sA8WwHn$&Y6Z`qcnZNsE~@AGIbfwn9lKQZ3cc6HezNeRktDwfptDCf1G~!}_P;J?-*Kjgu(0fJ0qwx*z#{H_a;GqYK0I^D@*;v#@Wo#B*>5x^aseF7D=60=$a{f&MHeM6ZG?iha}3BSKCJ(qemuzmTRo1a*fTYmb=Xb`kG7TlV+z)I)EzcC09MAQl4SGCrujG&!6fP66-P3Gl;^CPG&z7Frr1Pl<`$qDFNJWq*BGwbf&?kOo}99Hn8&YNGP$9K!-Pj8MH3G?4YY%ZT>&h$;=3w=Qsv~I9Cc!<Lu(VO<-Y>5RJ`g$!yTaMB;4E;2(iXr6p}0uAM+tQX$?{N-!ob%K>6@j8v8^=E9Db`gql(7rI}X5$;|TZ<n=y|%Rrrhq^ppaUfpwqrUv8ghc?MbxRRgQk45BQY`>E*3J-~V^kvqRUT@|Y^y>8*?ucn*%qs<X6^P?y^dome+8F?@R~0n7J|EgHKCYnXdQ=fuLi%u5fE<EySRcYdZxt;WonTUiflehL>~#|3C(lcR5Tsz&_5EG&V>l~z9L(yXe-hyo|0q~2G6E3pa(UHW__OY&Cp!Ij2x5%H7wKEQX#R(-qb=c{RlM$U>$8pI6ii^`sXBdjS+ExP`Q#+(>oAqjmKRu<`miFESIiBLtg?VAC6`3%S0c}~DV~6ZI|rUkJHZd1js{eRyL54Bf|-ZLOF*?sIu5uMe%QLa=bt3?GvUMHnpzN9dO|^sTih#M96}kW)g)@*=-Tb>bD!&nkJ<LzEvXk|e65LJ(Z!?~2_y-C9pu|Y{xxcUJ8FhxTot^0`dX4Vm&iO5Y?$i?Ti^;yfz@$cezm*7`Xofe0gXNM*PN!N;Fejj43&WDyZT1khXaD3K~W;Bt%3$dNDP<!Q|Yze2U9ss#+whBBBsx=Xb*Mh9jCsJ|52Yh0vN#Al)bh)f<03SXwC;^>{ZjvT4<?tvCINu^>}Nh%)+U@Rk(hIXB%GrM;@ZlPz?GHBZp>cJsi*_RA5q8;KkpsJvFE5f1To-z!qBFm%J*;lela><%nn4{a`+;hmha1nvq@3s3$UO3KJ!&|9NGeEdGq?TsZ$*Jr&7>vecYe$Ur!T+`5kyrlCT?ag=CONYJn<nNrI-8&I5cBkWPY1rC#s7XBZtR+7tlk>Y5ew}e0X>j{FeDNI9V8`;_o=<l{A6Cs1B-E>Kk(VmopyJ(!a6Kix@7$RfSv`tz_vjYfVlr#xbyCsaEC-AmMq&AIrs=&`UqEkRljt4|M3hy5Cv0$D%Q^z+acO}7B-*9wkjZokR8I8U8YU_DQuyo$h&?gIgg7HHvU?bDpqAP+Pw>%b#xnLPNm+x#F4IL1zbMj;76)r{w(=;^Y$at{)i5bD;xu_)kxQCBQ&$7%z=0pP>(!#OvFGqV~|Gu&%?$L=n=s^8omPyM*^HoiQ=xUs8;9-E7)L^|zIZd(e3aGS#D(dAicNCc5MR*gTz~@>X>F0m$osrH?&H;YDT%{sTbUcW4WGl%2_o|fs=j?>3tr(*^PZ(XfqcgUu8PZE1=Mfsg{Kpbl*u!jF4%WxaY7VM*LD!7cs-{15WOHH=w;>uP^7D)Q<B<r`2IYLWd?@8~l&SU~xFG1o2rfZdnr*EE@(gu$e8v9)9@uPxOWPK0lYdT!gdSpC@R(=~;5a3%8L9z06cCVV@Gj}xMXAp68|+S+=V~B0r*N%y#^+(!E4H8(Soh7HX=iI_39e0pTGxWKOeTQ8aj}SjSuKxb`DI@I`^wKDH>3w3*?oS*=)+dBJ&vv@18?~GrX8GqprJZ0b*1w|DgM<C!Z)mZ<a@n7r%Qq#X_DXnt{zPUITN=p{u;Pgn9#?*tH%u1>ZhzlG~b!1(<7_Zdh3!6@ZCq{l5BlxG4c*-1tJB8lHciv{~xpnsN2I*hw#J@n6X`ZaDJNI8m^s07{4#3vW^yAVq$cEqkU-PD_%3<<uG^&A)kQiO>2*tt1&S!O;%dxRj|0qWya<~QZ^P=)=ZS+x*G19bFY#O=Wb$;Yj*a7=sdjRHj=26sT<6Nz^69%;#(oB_bG{URssLhz2DgauH43YsyJ@a_t%TMuIFTcBMtEC#~y}1EGC?CUM2bvD&o}wCh!{$O{4mBlc<E@)w<7%nI!l)JMbs`<=^$zGr3@J#p=r!=rXjcdf>mPPQD>?=|3-`p%@4E`b2Mz%vfvqrYt)|85)uLjwn_#PrH5Tq}aWm@{2H%v0{(+so2+W$LrVhw*N3<fH3~Jbi3LKDLbjjc0j(D@#x0*Zp+2;VC$rp?u#Pn4<qb^r#hlN@2o=a(SszI?7pIm#X2F`U2-s1kW8sVGJ`fAt=r(;V3|<9N>Jcu4$ZnEnPajIkCVvZrmAGD59cm!#4DkhyMmCgUAWeGL_>hI184T~)=dIX5X`7RRgdmRHsE#}z}TH{Ac(sfVSE)SBR^htN{F0O;LK>BTn>f;_nAxlV8kaC*F?M4rGaGe^bc;r6DIJ(l#({XayF<V^oMCO-V18R(}a#cr@eQ-daw2PRwnE}PDW+Q8=Mt_!t^pB7aDZ*1!flTDJ6SZ`g;;4KE(pl1KlBsi~<JX0z+<_TTZui7Cqpv23s;T3Af!YiXq6knF8bm>3W#?fk&s{b-=_Wld{kyo>2<?<AbbH*oi~8<YbWWnFkfb15?URnAg8Vu;G$)i7e$q@~+v9>TUn1r1{=G(T7moJ1<64tREG7fs5?`8moK)W>vFa3#TxPQvwl?(+HDR8}!BC*(Oa7|1o>@+W;VRK$}DwUolDVT0hGKU6#f;G)&0a)QTnz)P}+K0OtaFH86#Qm_v-#R0{(G=d;4B@h*%kj1*BtlPpj^6jZ2e%wfuz?Pm}<V|qF6(rbo*dvlvxN|BGiA5NAjTs|x`If@}=D30*<ySl5_#98C7o$hbWf$SBc*y-&UjODVP*F=}fgH*VJ#A*69S&1F7a_`GX^A{4DR-yw)=0?8#Gx=2AtL(1_{1kj`aU?Hh$FN<7IO>gz7gYKb*WyW;Mitl_f1L6LJ2%IG!Q}m>rA7|d*-Z=X6^@c8g1j6If6AxOy4e-IFUavHogZY~N)y*(zoV}*9zDtr1w=eiR|Wf0LLVAJHA5)+vzSJ$ot5q4bV<eFbI%Xaz2YzxHYOV|BsvkmA=N5iygOtg$mYt@NYbx<=31k>s`qcDc+ie{s9b@gU40lef-Ff+>;WrR2@auy@R9$|H8R-Yxk!5<*n6AV10(h*@XMe@;7w#?2`B}IT#ymNljQay|403>Zs{g{%W(+Lg4eQf7#J?6n?%E=ydy%e1nUHbyFjn2PDYp}4vi)A^qj*F<xQ$Lcs1~V&o!}i7h#1bvYlrqa(n2-um-}9Ukq6Ik~j8~W<g!5-Mm}!wvTOW5*7NaM-cGA3HX?ue^%O!>6?Xg;I+D<0Bgm2OQ1BG9?5q>P9{K{z>)2GJV9Mh@h@daM7h3N?K(lP&{VR7*~P&|11`$xlWPnc4+vQSGYQ8U%yuls178^S>4j^-)0c!cd4}RIATx);{l{`3(%t^H&r5~gNf;8BrCk^P?+F-sX9iJH(bVrHGfe$m{(sq$4pp15X1%OPqbMs2UfOyAknQJ~#Qk}HIkG;spQ|a{MF0&1_FC!%@-=>Jd-xsU2AMmLgz!S&a;}@o;3|30x`$<M?ym$w>l8VCR@t27Xv<L<Vnq+&;1o(YY@?7uoj2;U!$v^#SxPo`R>`)sT~z$AWIN~_;I*4V5kOC#k$(-^CyfGBZr?%mWYT0uYe`^F7$-nH;XBO4)vplUSG+>=F3PbEeg3cRdi)~*=%o>3*a0i9@*!T;{UL^Z>1iij6&yw|Lg4mnGFZX0O>3|w5rL<^2cSGo!KJ#p^Fz&p(soLQnw^vUfsmi@b!0T=Vs7?K58xJgIi^^90U3=HjfLQcQKR;6_JRMDkD{;eikRGQV6D2l6VyrqZZRTU2~WLUZ>fmrD1nW+XZ-7$4`XtRBKE*602>2YzF{mvEPoYSGA*}R?!g@Nh;?Q(p-+n0HULM4tz>G_Su>GIQ_~nLll-70&E$-g%6tGBc-dqpo=y?NTO6FD6K$sDTBG{85I`@CSBx|a0!Wy}t@YQb@!Jao4p}uol#@d<&BF3SKE?Y_1g1!;1_w`G6|SQ0h@(@h)5}FiAc7oMdb8uL&>og8dTo<*`yf{cAvO&yDM|1DZh0CA@=Fg$07e`j(QJV3I&-QP*X}RoZOn3Q^W4p^&621y9^y+gF{IXFjZS&n3}~IaYG;-u#*e9u&#`D4ssf9lRzG<sng3o<Jk$dcq;KQfOeos2&VeyDS7GSW2S_O*tk984a`0}q1+&=2AmmUYfPYGv?B)CgUTeKp+Wz`zfVJgj1kX8`engUgt4i<yVSGMPK>0Td&>7M{LeaskRR6@-j<W4-^q7Wt)4vcNTlCRep2$W9#V5ylVvk{@i3z>1zANq|i>sTp${{|v!`>O}4lapjP>W_Iu#_m-qHW*TtXB4WX{=3+l1StADbz3d9i|CYs;Vmt5JGinJ-k^GKgC@xU$_{s<Ii$I0XPz9fY?gW$im}9!=$%7wHS{sF3JSieB!EHyTqmscR9E!TOto>VPE#C!Q{K3skUJQ$WD~oTo;?)lp>v-iA2UUuOGl~?n{w4mbep1RzEVf@#M7K&dN}=Fksg2qAJp(=3*k{J=B!NR4emAHl)|0C+pLtg%P*$dFZw-5x|p;wHU*-s!`_vV|X%H_2&m~8DV)6TQ(pVgLw|Y2;2}Xw1LP*JNnz100-3_ZY0^&81|0O>t=>Eg)J{x#1HZIn>{k?{FU-dX>k{}%IrTNWZ6Yy3qDo&JBI4?9W)yN+EQcf+6g~IbRGYu95mo^9G|Vo&P9@q!UZAWwS~?sb&8o*3HEf->_i3XDZ7QAWe)(mh@24%@4Nk7L>vK3)r;yG&9YO~&e5P)?%Gs8+o+siSH*JGp4!u`yuSy#BIF>RJIali6dh$?f}ID3ka{rCFX%LkcC)^XhuDXF;?2Q}-hSgJG;P|EX9aZrSf#F~nTiq<pHU0trA`f^XCh@0N?NV&FLi*W7HYY^C#+@z@8H6RV&~!cETJwIRY0bO>*#9D1`e=0ZBZEQ)US!qm!x)*j!?*EMrf!TznU%JOMx@*tyOvC|4uZM-P+g-XikVDRgv0P(k%uD&I!|W#bFwFZ}-!ULzvmgM81M93Cc3h00Gs|IG#gjg4ptR%X!#Fu|9@eLOuP3ZKGcl)8Tt~B%B+-*VzLwe89USPsUlq3<2p`b6F6~jEd9uXS;k6l9O&C_nHLUhOq1t`{IZHxhCIMX&l0Y#u|oMu1)cYKPgV?w-F=LWmjm_``0qP3|edt2is*&dl&VJu6Ddnty<?X&uW}D|0a(Z{v});QCW)bJ2{Fy)<`#LQ%jj$o90p<mce?QOp?>FL<CXUCAy|FkjWS@6b0O#1dGYHfVxOiRgH+R)YjKlU{D<l<JT@U<W#jhBU4o+niTDYZ+2?v`0W%8d<YE%qOP325!eOG6s5y&?=0__hC0K`|5vOXbyaEyL3xHAQU?~XS3gQvT3YmF5KM?eltV=QR;v*Hd>yyfx;ByO#Oe^_P9lks2`Pv7^IRlXw!csXa2G2yErI_BBbt)^y}5d_Di7l$>Dg&pwdSPcj?A)nN)|G=a{0ShR1>T|$H~AUK(}?yg6upf;@b+N=$pr<1RH^Pg6PGt&!w_paQV@Coc+vQ#J1-K0<|nzs;v;})|{2^bpdigT`kn(ZCnOvKL~FwsP=0R*N6=8f=$LUQjf@=gmav%u@-N`b9NbX2*s9RMGF$@3v)M8T<{7-4c46!1<V2a$H89Jx3tBi64g#;)s3)i2=e4Jav5hkp@#(p9_4>lf@zRNN(Iw2BsmsrKD~pq`^D*SsNVOjaS8sX;Vj9Q{z?+Yq;BCk^ya_OgPzMq0*h=yg~XYcNn;TN>O@QRY6$psUJ9+LS%t9129||NplezZ0cMmN6z|Kz#9!RaMGDqIkfQHh&K%Z%2TqTTtxcJcpgel2Vi0jp%7fFbf$AHE<gf;FMa}UpsgY=kMR)27w`*&@Z^Q35#b<#O?(b{s3)CjBn*=tlGp&#9$TaW)G>CT)_rxcO=h%jVvT)qWI&I*K_c`_jDKcXwu5&dDFpbZNb%62ShiO4CeFa{{m~tf9v?ExX@;vU{x>(+X{zX`KaBP1#!kYv(fW_!YOd?>@#d$0JN#U_Fo<zKMK7!u76Gym8vzM$lGkpazNFo9<CnApzX@`r6M59h9C*e8M4_lkeH+_Ozi9u_D--aSNI<J-w0Wb+A*`eNcffln0O}We+WbGo|&b`MH?kF`Sk_yTdh?qMxH$gA0W;B=Zwr|UcK1$}Uy^;|bXD6A(B(`8+`CX>&APU|iS_69uWCjHEin3%wAJJMw*<(9hze13=F3#o~LB%uotT4Db*E~-i-uu^k*3L0ld(j>BOJONiRsyZIkg}X}Ik?D<f0VjDQFG<)A@*m1D5aknptroyANm|3OY1i)XyN1l!4~;@e-xq50Nmc*MtqV30pnhLn9z0S>fF)goJ|<HS$CH|<t^^OuFuG`HQY=%Rb=e`)_0gi>u&WA%hLo9Imbw`uFZY-i#uga`gpa>8XGHLvqhFB&Uf9ZBMI4319)C1e|#Y6g)2!?cxop1PW8cx20HTf$zqdjLd}7|#nZ{6CcVxcAQkvGxLSddd0a%V73llBctLkwgD))oMeZnu%p|@Z5>oW&hhGH;??{mD=s|w^g-}h+DQ-<<a^j>-StDpml3@#p#Orj=bZ<)9b0C(aB`T|-*gawL%4$5eIb6^ZR65lszE<Z!dkCeg`l+9>C`70Z6$43`hqz=mrg+_SB}Duw{U$LH)>OQSjl^>{a0(WGwBkefJIr-%V4Lr0B-9xXWI3l1ZPpsn;FaMAxdF)`tMPFQ&Jleij*x&2Kw<S7%0!!5DM7|K$$z_LmJ{#Q7Sxx%f#L4OwvkEV7Z94Py5eHQO}JLNSGZFhi{cNIIqt0E<-7wu(3{heWXhF_e<IL9iG`Y7Ir>7^{y)^+1xu+T%%qk`b?|y(#9>m|WDz4A-axS{y7NlYJkf?8Qy>>iq<Rgxqj-Qa1Xf4Qy<%Vo11joY>XEO&EiFhF8x*C0RK}Lg>A*6Ggz_^zR6!J#Hub;*wM8JIy;&n_bD67&Rb5opQxb}NQJ){4<a2&;+N2kIys19wjBW`sCY%gFqIQ1L!=zi(U;<OTZA6yP@WB#(=y&|-OK(AOb};J}k{4xD!oHUL9SX;b#A+{NM055Vn&k@`g%y!W%4(g+*sv)5j8v%RD>@6F79->iaJ~;uU^8+!E*6vgJoNCIQQkpcHOb$cuv*-}qaTltRuaTJl%-p)QmF^);`(|)FX0+7@abODOZXQIWZP57l7*DXqW<Uvf}}Bx2q#1;9QTBC#*P3K=49r#%pn`8w0baTHy*(lV)#?{g{^O2(jQf&ab-9<n@Ru|Cw&%_rXX^gdVH;$lS=%%l6%qseooaPzZw9~Q@2fgt|S2wLaY2{4oG>d)@4Zr16m)QM!HPEeoVA;_Ug1PVU)1BXYbmG9C3bY8kQnp4ew;!iDG8NtGj9_X{0SBXC7e)vMqpzJ;WmOPgLo_=(B>xk(Z%elF?a8(Ys97LgX)3JX7i*Mi<S{0Le_5g@D|nu7+ctZeQu2s#Ce7Gb=}#x^<@Kf$gS^6N24_r!_KY)+)LY<@y|wn*)+<7!8nR9P85l1?@jUcy)fS5jFT%523MMc=ZwqbDwH)GA=n7K&Zfq5b6RA8Q&^L8Y92Hh%e1z(DVr5$%aBt@7VZ)v&03)$Mra_yQrOg0%_#$X+@xi?F9&Nc_mL>$q83w%WO6p6o;E^DO<<6+<}W#c?3%^KL}des=w6o57Z7MxFL4#JnD?DC@b7SaXCGNQ{<?4CfygT;2)&8m5m2^;O{c!M8T%Z7YiUGldFN(R<c$w%;*g|rT{d<XkL(CUFM`RuzhX%2Dmw^vB&SelJ^c`9eZ7ay1AVIo5F^XuNghEA>dqL#8=TZx{L&b;pkLRCDyUm_zrz%C)x-07ShF~tph66qZtpB+kr#HANYvK>aMVL`Oqy;P&Y2q@!rhjJ@k1s1)-z3o`C7kFh;~^$wKXOzyT`oI`UTB2kBMuUzj65mdnSp?IB~VBLk*V!${O#<8onY4Vj!sA<Ypx0(DphTxr6Xn)}qiFzD0UJl=$24461wj5EZ7utiGSs@a~75I?$h)+b|xubEjp#adm~vGFEj!rTtF+cB^c95ijQ-jC{!%2|NVR-H_hOEr?Xw5UK`mFJn`j-m@W6uxW(jg?p(kW(}ha#T|zz<QyXQzA+uSY3yquAPNfB}9H=lp-}$;9Z9yujB**_5^>nR)X4i6)T##XHUiRmoSV_tYKP~t=sP|8Bw+A!x@VBqTJ?D$y7D91u^9fp(-0^VWrPb*8D62x}fCEv+}>ZgStprTepC({v09c%R{Y5wBU^8k0|8rk3)1vd#XHv?$iMQgta4D&xvUv@Px7u_&z0#yH)GV&7?@z${emcSF3S@CkQ}s#2%s32)_m94#H|nMI>fSwwES{Xhd<PU_y&djNvNQn2(197?1#0Q!FLUS(*T=B*U?If{%!c^$*~c+9_g=BI&h{R+5SKUqClW3yUv?E1{RRq_x|mgG3}P6J&}}7oc^5@C0*s-`lq3fz@8A7mXZqv=ot<PJW1YI5|u29sNy&F%552ArhDP56Lnr7@$|2{3-pw5^ZCjnsiQP2(!obK@?-0wC^>-XjYkFnRDkglPmD>Mvj#nMohp^)h)f@&W-DY8DlFJY+6-WRBnEwx%AiqNAzSZCK|Ua^@(n7V#LE>JSZ2!W?w(5;F01hFo9|VWetFr6iZu><D%{L(@ngvkL2a!e0v_Nb>x0AMfXEAHpFel)k#)ePr)|_1!{-#Ny;xLS_aW-L<}^uOL3TSHj%!K4Gw!#t&>jiSeIRsSbLxWQlwaBN`PchU%_vTOor@{4E0rIBRDBDu4+<Q6Kd+W=faY4ERE$#2dEyWgar%|!yZiR$}RrFnDKod>h!hpdj0^gfn=8!O@E;$fu9w?!J=nt2Q@|o;O4PeMj3oQ!@V+%%WLk<el)W8w+979I+bLIAXf*9t~)?UWq+@1uJvNsOi4h@>?FnZ;he@1^ofJtS4jPgx<s&YKFS4RTQfJRpwAcJr_U8uBQBPK+lT*1!h(rXh4*SI_iiHjwF816exk-gf`93c(euyC>im&1v0~3*wa$wyMO4#^xyE-M$8|(HP$44x6&hH%-GUsrv42Elr*5cV=h$-5<zog=8wSR3<sz)a=2)cCBPK{1ELZXGU{M&;i3xE@J9+d7D+lTX|B<9JUNC@>!HX*h5DR@V14`-6LPy4Fj(L<o%~S3ta%QZ*0~*0VNjZz5#!+*{AmU?wdm)K;pJBEJDZ??rFPC9)?)NU9DREko*>F9!VQ_4d9z?{{3?<hcR2#s0OdsZwT+~X^UTV6C&lGMD*vs>VZ>27xmVnsP6e$TKF@#ldhbt{YGm(<WMCI6|&VopkP7u#0;^9+xWG5CFMvahp@=O-R-%7+gK3Gi6Dmkp|rlF2}LZ$&(FoVF1@x9?z8ttIcV8I(RS+Q-53B6}V-@5SCiUZ|buG6to=5%$`a8W&VwAcbrEE0JAPhgo9!7}e2hE8-f;prMlp(AFW!?4o~b0zqM|81`M8o708hcgL`1a^Db6D(D@f@C{X50VDkS&eQsk2mGtNyxUV-o1T-E5!L$MhctCSYDNUcJ4QfM?)<#FAmMzHU;)|SHS@qm;Sw`*MA(?zRTkoN+nH90=KYtlRD?MWq6+pK8QU_iE=VYz^Zwf;ZfOiN|eer>>xs7U%kt0$3dJOWbK&uQmsp^ZLwlNjfKp$3Z(ej`BJY9#}~`pnlOzK&ZWs&E-$6$RX4$kaQ^rOPz&SOdV0QR3d6+5-2Xw@nn~gPeAY^XV+_}FH-Rqbl&PwqT`k$}qS6TN6}a4Fd?AhPA_!{u&EIMqu^(W5XXYsTvlwt>p@9NRSfI^>%tXSg>H@LL+Z+EAShLKa7C!WM#76(1=k8_Qg?OGF2H?$5N_?1FD61i@^L2kF>rTP<xK%S~1|;T)U2RRUBuXk%6^V+h!Mia9rh-r(`xU~#k@!50q+*UsIy+_bC<eo*q<#25UnGD@0D=^431`yF5h})u*t~*0hU}^R%t7K#141IXv)+^76<-3^0`7?fG5X7g2v$!eC7&<y&}D7{XsXM%#+5aP>Uquyx9o0Ivc5kv1HpHdC)pF%=72XH+<DMYz}%*N15TJR@gMV6y_kV!de&A0_k(sM&nx)2Q*2Qhc>KP}K~*@WN)L<V5eu;dj?on|k5jnfSZsxivnjAbr#zR|R@p<wTuS!<A>2i7s_B_wsc{6!hPvUVBSfj-rkdVLf#eKQd?z5LukBMGFAlM6VX~jRxKuEGw(4g*0`Yha=i}jOvnp;90B+8Uvy$0NlXC+2MbaD)={d*{H~?WqiX;@%x9KZasR#_QH4ixV!sbg~$;V+q*ZA@azI!H^8QBMyN-kF&+a`={=d~SYMKmnqtb)q?jqm(e9TTPpN9{}7L%ieL^N#?yi%Yogj)Y%d^=b$=(J`Em04fhyT0kr4U$_hNgrT52%Gy4ujpW&UobJQFJ!=k%z=_!jbIVyIM7Px<0Jgy0b<7#Lmh1Pr2gC!P?rghB07xx5;a?6ejvH`9a}A`dZjfRYB09r)=Ztm%%|b?G0T6q>t5TVKErkeMQ4`%b6bYQ{>cV^)mY+;lVN;wF0mf88aA8MR^2Wb&{05Zn_`O=yH^nWNC2Xn;9~}xb=nz0#1xUM)Rt_tNb+z4oo9Kn;<mJTMTYBA`>J4ScuYIa#F}zB^Z+xrGKp(YbxEHHqvlp|$@DH=lq3)cm`uit8ObH`CsX#vCxi5_LiGmfywxlJ3Qm(tk6-koNP?U_*)R?Vc2_mO9PlM|qKn@x*U{G6@@C#S&eT)K%&!#3GOXM2D9`SEU5o=m%RCBu*JytkjP0B4ipj~ng`zu#=6yw)=INwL=ch{w#`JhIn?B2&ycKu3=a0w7z9?ZZKa>=Tsfl+pUxJpSPi3?7I)&i^ORQvHz>Qt<0i@?NUurm)z)9RV7$xNS6;|yXYMLoiR%uvG=ZEqOrapDc#ttK)TDitA2j{k}YQ>Po-nUpT8N!47drP;W^3KgeF*@4P=&(w4$8iQ2_foMDpD!~m)e8o7d&RF<!Lad7?@Q~DmzE+Ek?0DvAmP8q_rYr=bMZa*MZ9ul0gb^M$-^eqqW#6U&d_d=#YtcZ;W=X3$Y>_UT@_K>JW{3-CPmI7ukU_AqAeX(auXapcETna~OU2qArURW%4X_(JFl)_-2WqgEOM~S#2Ee1(b@)7e?mO<vC{lbSQ~3DBg!r`4DOH$mZ}SXED1N8nK9sbTwN@)kESC7|I;yh>_n_#tk4d=<F&vnM_6^@~*K~^ToV4fcEOzHi^(RLKaWH59IcIXt#ltn;Z{;%;xQj91RVPZ^Zy?35&j;Vwc{}vtw-EpmV4uB{PAO%r-gywM66aQR!~Hz3jO6eZhdKx!;kF<Kh+qb_<f+i$sgp-vdCD)6VN~4Whu2_^$kH4DT>LV^RdEpjm4Nss1Yd0QoRuxW(~?q8er;R})hMGkQ2=p-h7gC~{a@g`_ohukBzf^utAR%<BBfwRkO>uEHSj`GQv{h<pDb=+U>;;|TX|s0Q>39hXtppPaLaEwn~;krbwSRoECeXt^3x!0v<KC%iQGOEkp1B0XPEn}x^L(C+DQr;ui6HuJhT1LTx^!2j-vtJ6)bG<kCN@qhKXMYsQ|Bv-UR?<SJ`G4--0e+qxtI4+Gt!8ZAhP*8aYLc2Gz@n(shVPMejK<f~_K=1|kVh6oFnvgY!o|Iz9BiYSbkiMj#+2`J^6qE2eong8x#4ed4Sc4_teLS1EnNbrab2A1+tcBr~N3Umtpu1Y3H)LNLJ0Cs_rK9Josoq7{60iRIbpiF#9i8Q<55waG^)jRdwbK#lhJ;2uROC!`^tN&An&G=nu^C9mh(qq9osK#4K5_{R4y3%P#84bYRRzW+Kf{DxkMhAtN<xEKup#hGIVMj%It4QeAU&hqX3`HP!7bPg_LByjiR6v}<CGl135BsrUE7CD`4fJJy%*^sSDPUzo$GavZjAWCW+Ov(*q>s%Iqm?>7~c^`yA6pkL7EyL(?JnU>D4~;k<YS+Ma9shU8BK&}U?dW-de&dkAd(>q;BFVCE;19H<vxhCTBf%a>Az+gQ=7`M~EdQ9G&3u-!XMh3bPQY#fcny8YFPb|m<UQ>np!_-b?Reav%;KjK48<NN28wdwfS8<f+~2})r#WtVYsSk9E~p&U@R@mvl8!ZtnzWH$FGpR#3=T5h37o02U0|WeH6(~V|3KI1O1s*9+Mw{=p;a(>MjCuo0c~{7PHe#yZo4FJLcDS+1|M9HCwGvncNCqcU;~HugAC<z4Zsj}K1LS7qM&KU<UtDva?hK?A^}2pl!=w(C;+mogvExCcwgQ#=<@0M<etZABCXKnd{nLIAfzO#Q7kV55>WjpcwwYsrnfT$^on+55q@D=YSce5627{jDltE@s<6!AR`wDmGjYz6@lGS}O!}Fl6PgQdCl?24j;V$)Baqu0{*1t+28E-(JS~uP7gUf;94mTyIm{ESk;j*X(m*dDDIcGSH8RO5VtxpqOYg}P4<7W=00}3#+;3UR$*qWer{tJcji5K@*!GaM14BAoQglaUC{MKnO7Qv>&jX^={Zf{LxT4oOr0W32*rG&$WUA5i7@&<O7dK^)h*V(<F!#JZb?_87K(Kvb5%8L+EyVU(Kr9xs3--2eQtW5ip_}bN6NJ5w<gXq~xR(O3X=F%TdsX@;pS=`O==q(;uYIB%F2`{)T;gU6L$L`6d+<yS1=xQ^6)oo~xAl7ayu^dKSW>BNq|WEh^Tu9*q7>QFSn^X)iJP)~CpPxasrN9WNmy=JIgk`?9ihv?hlezYdQDky0tXlP+`Enxu`z}E==!);6su2CM*LpMTI)pCG<4Y1ogB%@ekxz5TWdYG4nAoO|5Jk4p8vEBoC!;b_dDr!Vg^Tc><Gt#H={_@4}G>w7aM_o!zFsrq(&~rr^hfmYePhY!s5u<fmHQl#UX}lxOj;<`C!<tdnN?ug9zE2p?-W3$T=$X#O86jefgw?Rsz}@Wy(@)NSRJac4>8lPWME!k=L2k4;6K+1;M{Ueub7f%?lxFE5w_BwTfum`wIhA=Bz*aW!x-33+<?vIT?9o|A3A;<vTsRz2RsNbxNxw9nG@+<&4K$O~c`W=Hgx%rdDiRFY2+0a>g^;;b=DQ7op8XX|%i_i!Jc}I(D;Sn}jN*hd86oKp|lo^M!K5lxA7`lEg0${U&1O+?90mW~OO4!*bfobNSFb>G*BwJRv^L+cQ9TYVs}Jtz=y?STm83lUl|e<mtLSK5ode3s4~|0>3WEI#B9VVHelGHg`U_Ztm36dt6Hn-r}Xk-OyvJLO&gANB+-ald6#$`da3gyV>GMkRSIjP&FqYrMAbhA23I+o<9Dh3LQy+<lF?<+2lzJJl)eBsn~SE4ivA+Bg>4v?4Dw+O7KficMM^ZtB;rREa86peH3vXU*T*J)sz&P(}$cx;11BaJL%<?swspJZbU>rZ~$}GWz)U%?BJnKaTx7niMckkAZaX`n%G*pw;Z9l8fDyUS{+X%DODpR0toMKyRe2(HaH@No`kOOD48H+S&U&Q7N~ZFVkVvkN%8q|rrZc7iWYBp7ky!?a~M1+vEQ!IL@5#ZX^TtMg|@1zwUK-ad%$#QkQiZTr6Xu|hqPGHdduy3qbaV+9n;8_eZSt(m(er`+%-Tc@B>CZ{jUT80H#YtR&H@sx<s}`M*rj?7MT&jtgh$cS=A%0Kw{zRNFPIus0JX*#RQVWx5AxV?J4?qhpi@W;fnoUq4J0i08k8N#U@@%R<l^K7R^ig0Tdq^O;-&XlX+zmjBD!yJ{?N5;v9><G2gnBf%u9$r>zD9zd@o3v{JSP*GG#(99cPB_$fc&i=GWC1M{v^K@$wI2nAQ~tIC9)tFn=Vu=uiI+;$-k@b}9xP8~r*d+2hN5%=lEPU|O2b8AZ~W8VB)##XcORk~wJEBICr!!JaWo`AIv<>KR{kc$fc+j<8%B?8MnjR}T;RSM*K#maSPh3T;~%^!XW=azXVz>Wtvv&9w}9b(xsvz&3QUD~i!ZBbMJA_<XK$)udF<eX)}?c9rfyOSf5!$yN$d@DVmj_kahhtn!}-}o+u4Z`;`_7t?Jc|}khF|r@xnnJ#f7d`JJSI6iFwm=EHxcWiX0a`==;wEI3gPiZ^lpHrJgZ5d4_r=#uHw9R1ggf|g_KQYB?fSHUP^6^G_k-)90LRXBhh_SdAJSAu)T?NR>TS6PBYUkm2dR?oz?b47t;>*>z5J}$hnim2vSiD@=r69LeI+W|Hr4$`r<Zj2SMiU~y^g3Vk^n?B47LZK(TP6!@CeK&><h&gfqGvMprw3@{-ukw{wc4=0O6T=BJy}7G(44`VXNBl@syMwQ#<JX6eFfN--Q0Mu3oMuc4Y!o*<DM3cN?@fG~SgvujB^h7WKC*2>N(C9aWpc%%3twT)`DHGKlwG383)*cP%#KgWY)4xH}L7%oDU3ZBf5ugdr^gQ><swCjBF!cXJEyq4Y88iY}wMArqu-aRXhn{4XR?E86n<Y85P%@opDZfq`WrTfPp9(AEz_fXgROPPh3G1nO&@x9GGaJz!jGrOYQ1oJcALYFw-sD}yOq8&UD33(aE*P+ZG0VE;%M<vJxiw6PY81%ihjcm^2(zc!a7EloRhhwMY4lXE&aMCXODS3M+ie{nA5rf^b%WTo9P87veqy+!fS-bBV@oHcU(Ikn;rikMG_54&Xr{%7$hmYg@I^Y5;GL1})w5MmJR9t~8bLm-H_O_92`!#GXELQ*y7l}Is>UUJeo1y6NBOv96b0^$znvNqd;&}TIzd1_h~Enr9JslV4hC&7a_2wixDt~$^BMqh%gdRExFc-tzhTE6YcosR8}J}_^mII4{&>j;KQjK`_Wsj}%YO@pN!S;h2t<0weRurkdHiUmb%>7z3)orW9()o2fhhtCOUxP$G2)FO%)%d@zP^oiodg#q*h?nVF{!S6AAZ}{bF=eo(cq=sg_SpdZ6H=7`=WiC+4>D#IqwKkD54Xy6n1<{e>5al(Z<eVJy;b1_j0Vyx&3$~Fcl5NWlgf_+(YuXSqcHg<LJfT6%izQAM?BdQfB^aS_9ZF3upOW~kpH%5Bvs&jGY%!tZf*v<dS!1!Ok7zz%hH%_DSlZhxrngksDqUtJJJ6y8K{X6d7i|A3@@$tjJbIU%46-$$#K;NaO*Td()RWr!$2vvaQZlj62*1i=JP8UK2{QcBQy>L>;R8fK&J*G@q)W<%gl@`K?6+yh<}&^hMO{G3NW3#0$}S!}X56OwAF$O$y>tfXXhdlC29LAmi=>SgV07P%bHd_T)<YGXaYmqI%ZMDGOm4)C*||xq9F2$AVSp}k+?#y(Ru}5$Fp<>sc_!GkDQXPTV6@Lqq?}4ojgG)axI|s8$5N@wMMqWYszqHPD1ZnC-U08Y<aj@%>pht{sMWT<5I#aZSS6&EUr8sgjggNr4z1krXHt+2e;8OZDnl-d&v6NK@n-C}bJFp^wjXx#6NV{U%}PHyB|<mj=mzpB^kvMF*;aA*J&iX$7dHzI%B9?T`5hErWTKZE8hUeSy@j%sERCIl&E>lspOmGm+z=DIAtJCt1Sf^cEp@n`zDq?*>GJv&%`#39#rV={Vlf%fmnJ@4>k!I?F(w)?o`c6V7&Defsfh$s4F{uNC#HtGO_hpDN(^s`?Ka<3PW&ziB_>3JZk;P#o!X=1eb-YdQZ6i=0z8A76Ur`XfVvBwle<c<N9>A11uDVSq7y1|X<)kkE(ONF3hx3bC{S>|?{u2>wxniaaqrizWO7mL&V>y8vDz7%chfm*SKUV~2Og%jXb6(2dJLDzpgHWEbvy;mAOil+HlW??UQb7W-coIH)X<`?WWK91y2+Di>o`Pm#UYBta^!#VvQMO>G!a4%#rQ#&EnL$Jhig(+eRbbuRJN+E%e7IoZ~@u&IFfwW*otywLihBU`)Ff0VM=yFh8P{DXp5NI_rw%K7E`<xw|{B4&>0UMDgRFo0n|Q7VyeT7Hw~=^n5KWMUGyo8=Mua`*l#2S#yKJK?Wc{(-{WjpHg5l|iWCBUWn(-6c*5{~uQ&cYWZs1~@*O}y^1=YTyJ!;!lK(|D3t`6t=br&IG*4)UYlGmirUk}do2iluEC%(=K*NgdB@1fDNR4r^uL5u&ICOaIB)gp!Si2>68^o!svb~cBQnhP@xJ*H+XB_|m)M=q8jKpBWLsg5u9GvPD;6qbBqxT3qItd(1a7xBIXYIrqd3{z{sGXe*1b`z4*OU%6Ak57ECe*ymCyNO^6T7e4iaCRsnj0=*mX9`(9(KMq%|L5?o0u1yaPcx&F&+N6hk{8V)!cVwW|6npxPbE$j!Fej7e^hqGZJK8i@MyKGR#1HyO2lsLR({ja!F2Br!<ziA#gm+<Mg7&CKhDXZI-epn+2exmv+l@Pri~!F8q{EB&w+%{2iScM<j-`{#K?08!Ol!=!I6bL{&cWf0f6nEGyG42{8N<9S3P!)f3lP2T~}4W2+C{%OFpokGjFNaL1l+68#U2a`s&aDNjQ)PFJ52sHfR6&_*^Md(evkt>X$&XRO$qdb7yaKAKv?>ImcF$R!Pcsm4wN%>s-uTP?<Y(rnmqO#Met{Y@1g^v=U)uEWpVLmD;=E)K$eXZ^j7zVD7iVB=Vcwq8Nv@Hi{h07B6D-~sWm4sy=TB9eq>%Isoyd4@b>M?iPd)D-wAzMx-FV2&h=m+Svjk!z8P#9WR+YmgAHV368Gs`xFkE~gEHJFa*V_oKFgg|K1IqtGLP083rWl7uHPB79NaLW-NsGYM!cJxd8*#^ClO9HP@}?|&z7!o@SMu}#4(ItF=S#~lq<(5T-2bH+LhHbna;2Pg)cP&m-8M*)oP9ydrRTs2m&A)%fb$=)CX3nE<OA|t1~9Ve#9^f>HAQ;1VFMdA8ohw-mW@d;|}cd0X;KV=LOBz-pQPa~Z9N@tK9d<5D|g4Z;IJ2O`YKgJ&4`C3(849r_@tse)S+s>|gwGTO~XGve5ZRg64%p1_LVvlnU!fDlP*TW_}n0D10K2ER7A~<Yr*;#xpuR_9rSY({Ofvj+~jZVN&jTzm?iHQ9S#MT(i;P&2hy1>;y{`lRzm*`CszIo=d8^qOj!(l@{&UG#CW@wnT+ebI)SY%#NCzile0kPc`v=RCc6*Xe?>KX>=T8Cmy#qf;X1QWfb9&LFUnt3D?uVNpmiY`RZ3KnNq8Sy=`WneB0n%<TyjX%>LJ3&d`-C05xQ+c@`KxW;g^1&nZ*jsx4J!S{mLuS53snJ#FkCGTa_I<3}exrE+F2!ntTaN&drjnvy8LY>4cI_tZuW({(4>@1JOOL6T&e=qn2G6}xh!oA_2Thm~G{G7>;b_an!<atqSLNIcj~W5G=^!i|xG*Kc0*s;!2TH+y)~&@Dh`s{DE~65oghXZax;I>2@h#ioyTz%~jAC4HTB&=vaAov4)!fo}Ako8&d{;n7y<*O~<&e76<<`?SU12QLnF=>!C=x$#WIjQz_DtRYg6318E0>v<`32*!!hDL(GT{$9GdwIZLlB38mLmEUNnjJjWyFwhU3;3L8>;s_OEvmj1BJRN-&yC6=|7cfg73|06eR6DAS_SrlptlUOIw?xZIk^L48&;-)1Iu`5WO8JJfQT`f&h$(vc6&VcAf7!v%OupZ(z$`<cZaP*q+$$?FR7dVE2Hc3bYC8X0;bu5`b}W3HrE*Rt*u-=sm5b=#R81swz1B(AthKlZo#eSC7xa!h#%uhcRuGsHmY)(2}#IG#(+l8v|1e^Hg1@d`@b>=3bl&GZfaA`7jmwECOATvZ$7Pt+JB%gqOG9AEVW%4PZ1+>BKnqmNZ{Lmvb9qzK}X%sRqarJ3q#p$(h8J2;j}O%UXe2!VZa`#i(7>6KI*B)jEY92ohKa6qu`N6&j>kP!A4mTH@pn{16BXnvmIX;uYdRTdt=N_i#s~FL(b8nG0WBQBrgjrfH_L{2dXp8Y$v|hM6Yz*TmFX(sI?GHX3D9@5w#<nZ*19%j%E;cez`R1S5S})u!xprShvPY_QQ(-o(;<v#{Bv22l?!Mi~h5Cq_7O0fcOh_m(0R1qW8VFIIdA&?w4WQZ-Clr|@mWqxXa`3?rQyDWcM(uiq<d7Du@JIT!)RMgO2x>L7Mq{IO0#_{r=Q5m%LSIL|?s8l$}+ckOuYRYQeKtiL(%fLg|=ew`ro`BY~%xYMrP%_2iUGFzIuqpKW^_7zWw@~qFx3KrL8tiMz5!9Nd-qNBu2+9To=`U-~N(7RIb5@=>+`Yt2W%>x639~8Nu*}4%79rIl3pxZA=ZO*InGPjoqMG?T%J_K&jI&o6bu{99fzQhA+&5*+}F|+8T46NaRaJ%n{too$@rSwt5=ukN?LI@iZXoQ?M)?HSMYQbasSro^!0Y#Ljn<rypJq;-!2BzM!$q}3Tp%J`9TTOu;M7hnDSeu*YnsUMX%p@p-34xg1vM|8J@j?aZX!hDz2$8l+)=$YP5F`@8ZBLFK*we8d=kq*u7-kQ^Q60@-P|3N%JWX4G=4wCD^SKMFw`n8@a5X6-2S4OebYG(6*y<BwRZ(Tz5JZ|58<80ZZb*fBD1G*i4*HB&Tj8zoIHsU*sgl_(w@})$6h6<u1hal)%c{2vo3;>upd`(8Pa%K}*QbR>El@~y;xjGi0m!xKzQRBjVYSr7__vBU$%m>_?zFk6ymcUK1bguzVL*lkc3{-=$z|0d2ya-e#il#UKZK!2qnc;GjDg2#q@g-Fh3(a2v_aBsY)u}B?t4~&r!;r>k`UE(T}&i%toX09H`eYa!^r(qTV7#yb-eH#p?Ltxq@e899*<*j5nSvQ3v>BuMcuMy8;6On&R<ae_u<J{mavv^&go+ucE_WK3k}Fk(NOgE7z|%CAax){Cs0!^YH_;X(qp9_6Vr>{)jK8%-mnI+2uk2y*0T8Vs<4ooN@IkJ?U{lABh-+pU=X_O&bE|L_1VaQ7`W^x&vPW|I835_V;If;w7Sss?^#!h0EO7Dxa}L9L6n!WXrG01Hu2+W)#6N8fCa=wYB``_BmC(4nE)<;wet5)r?@R^*L|XXuH9j6d`8e_ZQ|MCK88rq)S0Q7QX?^6Nv{+*eDINhkmUfhRXKi_N)X`WlD$t5N}h>#7qz^lk$5Th3oq8_Ei~j^sgLhu;A2ixL<^iiFj><a@t=jf7a$E!3nc|O)Ktdn4TY@>7}y`)wo4gfK;M1=l6X9$PW7Wu5e9?7Z<GQyE_tHo0Kdp9`fQu=5^Ly&aj79&OQBw(PzaLbIxG(yXEFLZ4fxPDPkk=r?!wArv0hC~^^4QhWT<Cgo<v)Hg8B;)kwsIOfPL<6d8{B!(U9+hTU|#Q(ex1z_PRE)hFqn>bzR|g7MmU^fe@%{Y12<~FEJUPfoSlJh`q_0C*k&xpavEvg)HqBk>W+X6a}NdoQ`I}xIZKf(&lW~5<xTq(#?ZJ(7?(_eFsI*wG)U&So&Fz*hWmvo(J0@e2Px0YE0#|;dyD}=h<gyu+7IZxJDEN#tH$O(hNhqD%4L}#QsN^^I|7@xoDmwHGX=Z+!Gp~NeQoga2}%s4#4f3T;JjC_gp|_rxU3c4JhIqse{rfq`WpmrhYXiMIe85Fvi+D4K>zq+ibmAJbA$kIA_fJCH8;*65G^R<gUGW*F-+W!;6y%F(~u;Cs8)QVdgJ}10KFfc12Y;nKYpxq>EC}r$ERDmKXpww$Abi=d<J?^hicpAER4Dfk0W%C319ycBVqpFJ-L*)yoN(S~BcGcv!TJjdOP!G~chx@7;(lC!u_aj5h5@TL^UX-so0Z3EfS4V4TiY!j@SH=<{Qa?Z-zAx9U;>OWn_}ptoyywyvOMnM=t6gU+iQ$*P*597$fcMwQOi!IwBMbZh74!$=t_3yP)j^;PD`JF4tU^}y*$)E^xK1uG}(Q>)unuWxp6UPVixuKjj^7r-{XKGP5w9Lq(M$Ja@7lrx>=B-e$zq2FhY*U*=$`Y+5YVF7np8F+MkJ^fbEz}95ghLo)@L;)?&@uN7!c9rEa`!PJsd(_b<oV7boRzYsz1)Zr9$}mapLu>}=P{+CdLoNh9a!IkL6}x46StF6v!DFGo67d=K{(nkOsOB?-k_Jycqv1S=k7%uyo}pG4fi&GuSnhkLFtXk4@ub*b(6Pwl9cdQi{QhD}WZnWeR0`u;zI{z($tZ@X7njfCcFNUrmzH+b7%rGLAqMPHk~58I{zB-b*o)X#7vQ=Lmn)%i?2@vm3!1l3_7n7I)nEE7RXR>IO>97!))>+gLHHs)*c*vd3h;LsPpy+5nsLBUV`5=0X;TB|DVo%_g=oq_s6U)H^L@Y~JePT(<tb)*cu|>_wj}v502IQ>@8&X(S|8JGVpT^smhv;}yii?oI6nwq0u);nR<W!l3g#}NkpK%nRz`N4s-9X!PR4cBe<(<}x=G<ejlBj`XNVsE?<{{nPx_4=v3nwyRM<6;_-*n1%V_=Qp6tKB!DdNcajbi4$!B=!CU$7@Bp0>lz-Re)H+sZNISlI`c&*1t7fb8*slFt)Xcz8JBEZo&Zl20QLdG&&5S4Tb3^^R$O4(VD7Dxi(fa~R1%<F?n0o56h%<duLBB$B~y?|l@8{3Y?lrWPNKhUQ0!xi9{GK27E2>NiQo_v{x+4GHhxym~!za47yS}^jZ>P#9{T11w3y#61c@rCve)LD&mTLEDp&=$qjgZ%Q7q$8!wGN9I>V{fSamxfr9UB~nQb&ZE!!+z250Az4%?BBx)<6wC2j80xSa^{Uuz$H;-_#YAg?l8f`n>uGTe&9&r=l#aI8}t<7l2bN?fHcBspFHr{EB&{~(@%tBCdw;yZ9#;H4M`faJX>rZA#8vH(CCdbmN0vCt;ld6S(9Fcc#Q>XAH5Nz>edw@zmPs06nK*w!Fo@7IC?;_2Rl!$H!pOlW}sm)S0>E;eLmC&j3UPblYL6TC+Ap$^f~YB%sQ6By8OnsWxQyIZd^7|BaKJ+9azdsY~1~Rk3Ozsz)B!>uxsS?DVu1WQyi-580>!w2#$EyglKUWOOl35SalE43F!6<IJSgXz=5ogR1|y;BCeBQkpsIlW}sz>?XcCpIYeGtnC%q01kJeK3WO}y=jVEeI*T=YnKw&6$ZB~iTpUZpTUU5MnH%9{4LudFp{pf}$A7Tn#UJ|GLL0|J4Z~0FfD$EKWku`;QLfb!n+`&iukQf;rvf8cR97XSz<vwrWVfmJWX}FC;EszF7xONAO9=K?*j%QqX6B{0uo4vtd2KgJ&yg(y^QFc7-_&g64y>9@OUmzonQx%}bNEfMIhZrJrZ?KqjA_NEF<~ygwwaVuL+HFPY?o#OBmXW3(l*eMm!o0|@d|U0!yh+n%no&?QNoIns@C<;%qE(dlkHEPsW(1$)Awf|vy<9Lh}tZ~MO!3+l>D&LMi0l<b$J03wWe2YSmH3SR+-u0gvR6D3NOqiVLeZ`I)H5~m4>ic3OzTM?|EMj{O?)L^5)Ce>bGmVC~|0L4m}c4v;!O53!tsoB!PfIFP;URg4|SjB?YbhD3*uBpMA=NKNGsVGX|go{*j+7Rth;)(kw9!LgnI-fhEoD`~mgmoLiE@H1kW})#Y0+iEBk>8M@H-c*d=W+-#_)21F;GCPcEC&Cnzy_Y<8ZiWWgbLs&r6F9I6Li2t%$MEA3@@(TW9^&iyWQR<%YWgjKH?yVQOWO0;-LicX;MrdBBY|t<m<Ch_;mcX+Mn3=%%s1bZ-FLt>Dm$pG=Pq9yX*V_VtkAg|smd2DaOXtO2OknNxEzzO0qeXwWX(>aI-ORtZ4GMG3H2;ZGc-z~@Mn5%;iJ$4zJMiT3Pdx$+!{-B>E{cR~=n&UvNSghYb8nETr03EXjfp@z$^n97GYhwM>);%6>QaeJW~UzBVYbL)ZsP+;lwf%6dH^01!Nx#muCI;Gb@1yPo9iwb920dv4hw6l$|+PsL3Cvpam}I!zdMkHbRmsF6&hr>^Bk6FaLY>^oI<!_$tDb5=gKLqL;Sk3ZG@eJok$m;$gn9VunN-5LO3Ci@_RmIxuE-t4s!ieF*ni<D@0;{Bo3W+lpK!vAR&Ckp1~JKzHo97Ip%YD!?A<R9~2jxD%{i(S?8~x5sS;ov~`UXW^1^Y6e3Tg7bAR2vBXP4w#*jW5%7b7@5HGX?8v5=#-RN-Rs*iJWAvhqV_+p3^M`yO3H>&NYV7oQcf0tyC^%*l3o=%V$I*8fD6B44F=ksb=_6mfY~lluwq}wdL_AgFWnl~QB<l^<?pzzE*Y?d3l*<4Tik57WA)#U5hnCDRD>;iD8ec6PpBPzhh?Gfkl3U{5mdlVa>Q$`6Cq=nA%<Pg3lEtEI$mFC9f<Y#mvIHg>amMvYV~9$f1ITAc?&lw0a@V?9(RXt;W{<B&VNvr4d)1{Q>AfAZj7Xy#rvmhdZ$_2qqU^$w=p8rDTqs>p;a2^&i9b_90$y%>3S~@C@(Xs<t`+@iDXvrT`B+>Dj*d7*o0L``bva7SIr!pvvwFDypQF6|a9;eb{giXEOiu}yG+=GWu474dx1SITak5C5!LsU3>g@j>`=t_F){zPXS~bFWRdAZ1V~Fs$a`vP`*owNNFIMqPz8ugiFum>#IPGb|aD&lnWE?(}Gyz!pH_s>I9EgO>%+Z%tMI^&ZJ6usVX%o<@vSof<!%}7OaM3}6)jonY|KOen>NL5EYb=FANR<JShYje*IsPh-$j*@kmxDiLqlZdpl)fyB%U(WpYyC4>-Tn2r_1kuwWAtUARk{=JOWGO!7?PKyM~<afKsRbSH=w)y$n=;M=&E>I{yj!qYFBtQWms%yz$y{fk@}fhW}MH_YtnKi+oKlJgwirTlIoWd)G9cQ=w;b~%K`%3P~C^=*)S$l9=&#)MNJzV)EGbu)4P(4^)>Y&qS7^QsxgurmxzKDsFTZ-JFRy{adAnH*hGcTI@d;e!;}f73z-8WqBQX8W>`IW^r%k~99aYisW|bmZky-{IIs=QNiHsh{(ULc?7NL=$<|6o0&ahpodcKWF+J<KcC5t=vFwy{zU+q*ziU$pyB=vf14qE(^+KQ`s^q|(>+BHe5Ntis1SM-<iEfVA2xkeiq{2@=&E0dM@`dn%pCEzQE$yhKgbSG?w^5q#47wDkEoL;0X&bIC(i-MAGd85v<mitKCu$2Y+z6WgEYKJK{QHI#5+4icak!>wpJR;q>jQKnV!@O~&6$J(yG-Cou3*)Thn^*K_t^v~Dd?&*l`}+rMO#AXU~vV&Mmr{>K}4fMNgkE(;jB@DCbViN2rMX3FqZy3&A;a?_!J3&?2B3*Y~0Xz%yqSd^+N<vPZy~4bElOnfQYnC>8iQYXOQEJy0;x7L(-1;WM{FDl4Z401V`y@v5(v+T{aNL_QEc_0S9wwxM_QH_{PBhqKPfo127*G!mvJ-AoK#4BQh4!MDG~e2!l=76m(zwpdWVfAC%qkxf*~@OA7Dtsf?$KJjX#9QtZ~Vy2oScW=jdx%4R7+ppk%*4BGfZfWxAOA_dXv^w?FWR|$M4&3Rk(E3-Qxf&zXXwZApfsCX@!gmcPs(B54G=JB03W)k67TQ34J{>`3XC0)2W8qiA@k4pM+-g3M#U%@cETNdq!c&bFYrL>pC9H=!bo~6&W>wGH1OaU>bvGMbB>MX4jz4FC3QUq(NHZ75F-OTdK?_dCngyBBbPX9Grex9mL*h-~F0j}n=;J=Zd>3bc<f@%4yGJg``N_j`r1S`ut2c|{ke&j$H;)4@>f;vFv-b=B-PC*bkx6~E2zRC<rZ{9NoUgp3Ca4@rzI;U-?gocL~1}zt7Fxpz0mpJ^U@q03NRiBfXBF|JN_7>354;MUg7g}zdxs5P0cY<%koD6De!t%0y3m1hv7!zNj!rM2NMB<@cr=5x$$}(MBba1QdK@bjfd|S72zwP_sa;1^%FVQKP424sZk^jVz70Q(Qx{gPH=<~&#u!$XTg;PGb)+iA83sz!C*h0!oJa{N1cuG>Whmcy31rkWO{1F=NV}8VAaX5Tu0eLe)q99`X4GQx5lBKTR=Vb>LA}mH+l}7qibJ~otu)Wu_*sYvHZwgkI_<Ih6HE5%-$sq4DI94xX(MIZigUqGVUt2J_zlDaV+s=MEW*Ux@p6*e3=!431`7#x#Jye{mQ`$1F%$vstsLw%AcOB%k2FQS))Q>rUBt(@OooR$Z&4zU+D-0XON;5}9x!nK1a-=WJx-?@mh?{`oe`7HQj^{+NeCj`&OW5m^+0%P=auLx^)<n|j9@l?E_MbAS2~F#By6|e9NR%LpmVWFGKjh6W`bH?}Ch8Xy6&Me1@b($AO!gg+Tr`P@8?|31aj*CgSEy57+^DQ!9-&g-Hy{0qfw;Kxej67yx;MCPAh+c`afz_Xv$h;#fffbhZS`}xf(XJnAv;&dbah3>AM_ure3_=kPjT<~+ch`&w-_0c3Am@~>Ovwhjj4F6OEW@~(FMrN5kz^`=8zJ~Gbrk*<^&nJR}Lq**iw0qgumgfOt}IVZxMC(?rsdmwB56kVQLb<8&4I?zqslWCoVPYy`Yz2DoGSvmKO%%R#dY4E}Qc=8Xy1`BpnHc64MK!g)4WGIJmFDtTM6mn^^$gl`Yuk<5rPguuEpds%WPxQn+q6y17Yt*9gjls~D6n@%}yPly%U3m5O>NM(S{3OF=|R&dwTT3d>Ob^oWkL05xY7xBjez>LnUQvUZ&ETR9ly1bcp$ZwlPKj@EvDh(!s&Se_vtuL%z&d7)$46Vo(kTz*b-yz9z91XnwYFd%w_iP<!bp-OiYsb41cB7R8}HVsVct5dJM(`6e~AH=uPiigEw<TQuWJb0Lu|COb753lNkx6m*^Cl!H0c`X`2I9c_W02@PqiCcP;9t_VbjYnPMNZchyraMBYkepGIg~Wmk<F(B+ZB2HWf$6)kz4{b$xnu`Dg-qqK@V_*nhu8_6hI{ROqtoMZRk>x&QR4wflYb=3hbsD<rFU%M7*PO4lOdrf`7FV0fW1y5ILs~kK+v?UgeYp8w<7$2wl_-+|HQ3+g#csKtV~pYXK6+M9*Skwku@#xv<@tRT9othql;MFw%`~=A=^UqY4NtK+2b&lEaiqlv9|@s|0kt6U56na(c=$2N8Wpcp@i~(UELeuqPBQads+qVDUUZk@hL2+4Iz(Ycgp)|s-bw6f@W|#-O>Wq5_am-VxXz~=ck$p@1X~~(h;g!e<X)#-AW4O0*|`-IW6R#obn9)r0ut()ALr;$T8l!k+rJ<#-d1(+Q-KQkbxRb)tZzT2N1#sg1w@-2s<F;&H+Hs=du2-`h2=$H1}{06KVLj>EaqZK<y3ym9Hsq)@ZPK8}5v~*uFdoPAW`xotj}+j@k;wP`s19GsP{4^<97kreu`V+STcN^rI>!i<E!`gfet%?0@xBPmx?uWN8AF$<Nn^fRT6agI)igpDF{;C6D*Fypa57B?1qbo$`M!SVO*Cf7^w*wC|~AHgnR7%oQM1GAxT<e1r%XXEOXycV#ocSCmGNaXh6D@}2%mz)YabkGGoLpAzILVwGvdZm+T1|Jz%^@+x>Gfv)5J0BT`%w%-Gn4_QL2o8ZdYB^$ui#S|8}GJ}(rH6ij{Uyo)=m^`@ku5zu)dxL4~4qWpz@eTHpf-T5$H+6-Sl7#HvlOzRPJk9yQoJEP=`RM~zps{>L-ZOr1sWf-twrI@_X`6L_(b)kQz*&!Q25a)S5<{rdte%IMq753W+W9RH6cEB(OV5>))+q{U+l*=X$q--v72dZ3p6PAqT#-(<FpU;PR}~CE0*E`)y9go_noJD63i!jMUrQ%(h5aQ$s%q#3?nJ{$*Yr(Xebt+kg*REEr(id#NKua%m{`eh^ORZ5azO=zB!N>*Kv~ewuvrC?&!sBCg*YkI+tDvr(IaRZ6#JbMEAPn8J`G9(9`QQ-9&@$MRD*A4h~{o0&^Hwz=LXvsYo@k?Wwp!->?~*2jYuhobAr|V#evm$lwPJ(zl;gZ7Fa<S((2N(42W9<1JaGIO5=$yRn|N2Y6%9b(Ct4RrY&wU=#<#v8Ht(})6f(Tmj0cKgN6aHx8>~JzB_4GVXfr|mNe%jm`IDzGp;r9z!HY+4kc>UVD@a!Ublv!ybUnMngo)3#ZPQ^d#A|mTZCXUNrW1*8dzE7agy0)NOXk~j&uEMgq(II1%VXEMpC@c8{ProRAFm?AP_YUroQMjK6L(Ya33E{-Ost2VKcVfgAI!#Alln|(%`O#Dlkkx`*K?f?BWn6s}!v-4PD!}%J_DWz3CD252^bEr^<g-<qd7%_iSr}uKGUPML*?yn(twPc9sQ8PVZ`8I0<W)&USX=q)|Oed%<Y*J(jbHBi46m?mdo->S+IvcR0*HS}_si4i$0$TsT0+&uPSjDdNq-H0{DNiw`V3M}5W7#o5&0aB6bxP$~=g(z+A}2d?FwcZW>qpqmGTbt*CU_VU5OSJKLGmme_yA_8xQXUV=Fn))@9um&n1B87f>m7CaRE~qK+_3ftSvT-1{{Sp)1Z$XJ0W&>m+3ahETJ*;#-$y@~_j<JcfyCzQanl7ir(e?My|9C6N!SDpD|4$N)+An2!oo+|V$@^)7m;O%QvPkwd7X`nMnO?yxvZfJ3JeLe`)s&}e1`jw2dsEnIf^=wWzfH$)O))0EizZ^|45A_pjf~>+?#0qymC1vUE-<4}wOMF^z%mbU-a3V=0PId`@wuem2=U?(I`D2hvi+z#&-&|IUJvIXQ)fs`^mwqWRDw&i7bM`1e`+58;YO2vq^=#q_~C8ki;ljyBxWH%1KX2M_2`EetEPe)jnt?+lfA$qF4Z7ERwaYYb{9;RmaD7jN?l*V!b|feuIz17(UWC>n__@k#h4XGqRKYWReMV5$H2d`u{;KPDn6qMtUeuthuDnUdC4O@WhHKRb~d3<c}h*{hk({_(jeNjU>95s2I$PvPjNxvYO|R~6^1cER3TPb@K%a6%}2jx?fY^ctRZN-^<K#)#OdN-NpHlKg;36^jN%&woEG|ifq&2>$+lltz@~2?OH9(XKo-8>{JOQ&mo$X$GD5j2sJJJK`Z999)FluUoU$deO?vpK<)Qu!zc}%@)t=RLAv73Z6`!xnt<q?aIjAN!UN@HPv8x4MM?f;BfOXk0F1{r+XE$IMO8ionH{p7zwM7)VShWq)7cFp;Z5Tq>+0#}_OwY;^6Da#SLV;nctdHmMB>+a~#BkWSD~m?ujnY#Qa2-=uob`HycZJPRq)C;QdzLeq3);ogOKm`R<|(EI-lCf)NIMq?ZrjGtIR*nmR^MmQcpbK>d7~o69!w)A_UQNa^6cvVrEyr6curt7JL5)b%Rz9wD8yK+5y>KH*6M&k-7Va=h-iB>p?HJ%WW9PC<nI`XE}b_V&|L~R$!4GYK1=!}P6l8D@@PDiHD>F|YU;zt<7OMCRyE*j>3}cq*c{GUc=hVt&HPVCNCqUQRnjAE7$Mnx|2jzKdq!3Z!rY`gas<Pf1A>gixrL+po!<=jV605crq;jFc_g?~ms1x+kCl*>=j>E}Xnsf*Z-9nN<<w{Bh$p0NO9XTmp1>V=k?_jQF+VhI4vAkiq|Jy9M3e)JX@eh3sK>yQx9ui+wtT_u5-<_P!lG%*ke_}Ffc7b-uOmfnR|6<dZb$f>ph8HEXVtwug(5gM+C8o@g9o_JYUKqC%VCTmE=d$>IYqp4%c310cD8kLhQ+a5-`O%C8hj$LQF1JD!V5j=$GWIOu*s)f6JJ+s1=s_VlN3mwMN(jDb_UD*E0nPj8Tm;Y#H{-)2=}wo(XEt)eYHWyjr;Ypwp^T^y~5B-zF%wZ1MrSTrlQjW&HyOT!w&}5ZtBUioYh@x$t|2j8;ESi73%}cD6a{}*pR_5Ggat*`oNVXV(*tLp4$a1u-0OO)L7Hv>$G>?^`=2bTev-5PBH*$#zi{)8Hk<E@rp&etL7utzg{%dQ_n>#IEdleRn%k2@c!^u+)dr*!FxpW?x}s2vHwsh*ni!=DWbt?8amU3iKiB89&cK_e-Jm+4o5?WL1dqv4g@*6ky)`DIh@!rQ|EpKBuQ%(T$PD}R5nQiW86TGxFrc*;>GPi@HIs2>Pm8$^AeSaF=G()ho_8`fNiKX^7$g8jM3V15$E7x)(rK_nbFkaqgn4_y-;kp)F@?Go)boAMtne-E`keqL}MHAD!V0j-)s?Cc0M6O{yq>Cut;iv^Y?P=>%qN}nIew+yw1xL!mwb*?*J<`uje>ReuYHdq665WprwFa^6oH@j%}NAfWEaEd5Zuf4u;QzBLo>7zD@^zDH<w|S!L4YqlT84!5lv63fKbn6y>HbEFX9E)3T#fvzKQzW8gqu_y3cpreL@Rfh9u4049qI{HIDwPGkZ}NrQEalV9PLe;eY8UxxUNF(zN?^s?vc&VqlFYBpGJGywY`!i;Lz2gu%<6NUx-`uj7)bU@n1nG)^ijly9#O@`3X&#<gAI9A}45gZ26*QAR09vIh<3XdQn=RSnF25jAtU&+;$^wXZ<OCZwV9iAG(2v5z``7%0bkl?KVYAX!wPTGA_GeQVj+4!_naG!iME>dc`g9nq$+sjGFh<iW^D&afkWLsibHU+?ce-rdyMrU*w-hatmg2{Y$tKc25c?HhPx}2@Lu16@(ePE0@79zDm!gg1Um}ocClgGzbAw*z+*LokIoxzuemd(e&*703wsIskfb8f;DN<CXbl%jLm#kIOXK$1USTB}%ro2SQ(uDwwH4oOuq<#1!>yPa{Uklika3NjJy0w~~;*&|b%EAURQiF?X=rc0x)Q++w^HPS;xAf>C&ZQWQSwtDbB)LM1)MCVOxEZpQ?dAitR@v^pf$rzCq`W=WiFN3rTO8>*Z1|OKV%5H!2t(z_Y9COu~6*H<!6^j}%1=#9ab;zbx4L8tJHCorGbke}JZ)z@4ZnP{uA^cAN<Q$p!`T)PDnogdQmbMqzY@9yUVmZQaWyxZl=$MK;mfs^eQobXDt(wrH`V}Ayegxn!@c+-F|9QEUeSKza^jo0xa5b(g3L^-bQDWCzGulA>v-?43m@hvJ%Aw2AL^}ggP*&9z>U7cA1IsewBjT*Gf4vqNPd+R-g3IskvYKhp!d?Fl2f9m@L8Jz;d6JQTodgxE$m+)}BsmN9CrSbKfh;g+iTo7NY#CLo!w$U7p8`NmX{=pKh$i`_KiA+l&Schk&lySpXvgQWvUDf~gXa5fQr{HPDK3roGX6ad3+!>2a$byqu3O%|rJ&WxJ+Y+0Zvyz}39$<lqz~X-)~Tonxql-cJ#4fbdrtYEBo_Eo$?eMkTYJO1$M}E^vYH1B(8urki!)&D5{xrUC~Srv$HXOo9sx}IR%FH}-?oXb94Bz$RFjg->xEO%3kZx*Qj(+W1+MJtKQYT-3tr)<>Pz)MAn(y#25n?2(*zWPdeOenF`cY^XCsM{togsB+$2v(5y!srurdZ04|I_`_X;ViHl}T45XKm8yCuUW_Y3$z^vqeu0yIX%n3ioU7uhnmC@s~4wo_QWOnAxyNckStyTuqM84&C8$x}WNzypS-1UCKNEeBy4(?`M(t=<;1zKa>;hIrXHd@BrrZ52#)V1nkAa7AYTO6$b41p(xSDY|+DNS<&I0<TXhBfu;g2)ruWYOxsNS@+~0^2<lfviVb1%4pkssry^tFm9|Ut|CI#pc_o1F<O>^*i<$H6(ELK%Jlu}r&`sgyvNs@l%Tz=<8Y(o@W*aPDT)x0ZA3XB@q($DWQnSbxUuJ${=<UX+Xtmsv?qo7j-kfowbT%nO-glAN3S!9=R$Yu$BSb`f~<ouW+pJBpDun?C}ES?aYif1d*Kh!h!ow>Ux23TF*v7&v^J*)&@+P&6bTYvAsEDm)lHN(`7AVKn^Zpp$wTCV1$}rvII)FOr@ohu+1;98pm$9XHZvHdD|T`C0dZ)MgD4T9As^9#PeaEd1oj2{gKT3o<lck&NiKMd0!Rs?h{@N`t#tk&*b!t*U`HXIsX^sT;1ufJN!9am!gdny;G(9m8c<+4ziSQ@EqXyXs&eQ2L=Ik997%~t;H@h_(6S~+5Hog-C09MNxK>5+34=?O3})m*f~xHW;I}k>!Z(+Cwjfu$MwLD@Z1^PXDy&SePp0%!NIOE~Z&e=`3Yr*~1cp)ZB9yp2L4^?J<qN1pvOpN7KZ!S@uzyos*i_iQX0#6i&9@2VRIbOS4fiX+{VSU{hYtqCSXfe@c3zWeRB?|YO8G0VKga+oQh~0JrL+n{0I#ZoUL#;8*eZT}VL#H#tm*q0KX)zX9Sni_fVqu52bSv@n3%4=hwZ=Go@gAm#M{GQgOSIL7|kDx25ABNwNxox2NUUo0XUY)H9`T>d%|bysE7Mb1u~ffnP0TYYMPgq-UkU<@^6c?Ckxy-Hnr0k*h;=goU_bRe!}@Vjr$Gm0^hlMURlx-NmGID9%kx;7DY>6mfPLX3pQus6HTG^M1^YSQ2b#YZ8m15P<7^YNeXnNEY`vL9Ist0KKo;Z5De`jyu}~Sb*zFXUM|tC%TM#rR%T(M<;(7#p*TOsE-eeo_<qYm$L?Nrx(Vt|%4uNQNGc4KPm?f$>`}%CagU+O&4li7S`gxp5NB+PZ04pHq;nARt9Wn+tubU&W~qTzqP#I+G}%<CN3qBwqA(}nX)LC=R{H}3GIaJcH7sVIspN&<@rp^);y0SQj#!v^6#NoC4UvgG`cBu`yFp&;lLqZD6f`C#!Nm7wA3bm*6`Q9NG8z9f#Q^}BA;6g*lSb<{?4}mk#`;I$MY2@7v2CYXwJq1je#ON;T{xf%44{rmb0ocWm!amPe*zoE<Pj|eV04)sY}>>3&Rk0Gtvl0rhF@ty3N;kV%W2S<7vwvGvz?OvmZxUG#QA@sJ_K4It)YCLu(A12s|!W9e+Km66t&%-jk(f6?SJ#@V)VV%bub{x`_mU>WP<FoP!B)OsH6X?As1U^*-X=&3Fk-3(2cgJoK*C#Vi~3FYCIdPaYmnM3yOvwJTsf`&~)n8YKHYto|w0(p~1Z(64|ML$Wwo`#)!)-1qLp)ybk#@GC)#xtn&sw=BLF>QHtbIV`RS4*u!`OOpq(zZbR?I?v(GAyTmIGTy02a-2E!k(LHY!l_RBFwT79Fr{hwp=OTAcio>9vqt)R(!yoVN37{_JR_p_%#TouxN&l%g2;`)6e)cr_A9vJxD8=_82)S$JVskmaxlb|k6OINsm9J+ENXP|{KOPKmG=}#_k=S_P2-WY>1KXO6LDtE@?$LB$%l-1j|L-0UBOArsj3Yjfo(RWOI8LOD8o~bxA}T<w<hz1gDPdzcl`Bp1rZ*34t?-&~crIxzTNxOAy+jR?DOpm^%2BC48d@&Kw7vT1o`#%D4fa{`l+sUt<WZ~MHr1WVqF<WZB{#qo#4F&pb~-oxhS}Q>8CG>LaD)o^Cvtg+hcSh~_|dE7!Z3lZB1pCbxalxFe2XFpBb#@0+7jpi&9=2w^1slR;$yNX|1=!!)HalZlK9#=xrzWK>oL1K)3}!IDqL@s><KXtuO#UCL^B_>iUv&AvJaiGuMNeguJ_H#N=)o4pt4>YIrU8hX-;;@V<hsJZV;ONZz)3s=!_yPx+SP#_F3?Y1%3QB5aS1dcJS7l*B*7VI*LB&-9JxGeyJLgK8#+$1%}$8a|Uo;Dl&d*SICLO($Z{8j)^6;Y{TdO9yQuUvwZidmJkxtr4^U?XXb`E_y)oc6qTGS%+~M!rn;UN@)h}nnX(zs^XY1NL1NseznySYGhZn%8J`3)rZub^1JywVq;Xc>bJI~sauY#PfU>NG9STq}bI)BHB}ZKBESE9Bsz8C)ms4IHTB|#UEU+-RmxJ<U4E<(U(-`=1!$leiC_o5dcDVS$BBU`vHgK8;fPdT+39Nk(MZYZC{XKRMKKV`gmV6*Wbm6tO0M&ONR)-yqYx1@5eN7abJf1Gig$KIi8s#Vd)0{s^+@0H{51eQy*jcWx5ztmmm`t8zt+K2KYCv7NSma@{)fFn9C{Vz|kp~mPu{DV?DC2XT?G!FK>+%Pc)j(o7fM}+9)qhkEBc}S%%p{Enh&$HQM_r~BR0qZg3l`i%u%NP6)t<;_PA-W<St<T%*ym4!ynPy#Pv=umQ&7HRMf4<({hgdcJu%koUi<c7LOE#ybU2L=lEl%q%R?pM)Q?CSCsb$Zz7nZm1^6CzGk-B$j)l=`XP8~-DzIQnG+Y1{Qr{&`{a0_e;Tc-QNXpMbm9?2Q(Gn#&t{1VXus-_q3Z%b8%8k}u^;8tgXuq15^GM9d59$D=dYEdOr7NV+_f^%YSE&2{HWMQJiG312aJU1YbK_A)*08Syq3-jCNdibBksXNtJ;Sl^a?n$sGSo5`sokeT1XDcm!b_j{7klug6x$IwWUXhX%7Tz~Vt~oM*X~ZtB@P}il~FbBLJAo?0cx;vH{XvXD~n&BLd3f2*e&ilK0Ay7Q6}`RQWb__i>LiV0_6iqL_ag6t2CIUB+TQSy7XUPrHF|8-f#}CV+A6R{B<2(lcBzdYg&!tL$edLcpkZsq|<u}eG%@wgGMhTZWJP0LbCJ!V`Ivj$<1^h0ydwqZq^}q@pU0#QYEA(dLrQ{rYSMD70$uMk3q9fzJ68FX-F+Er&vzugC`HwO^2!;WkQF*%R$f(&i-4icZN5x{C?FcRiv)Iu=ctPlG2mUjfr?>Hz_^C5{<ymBgO8aG84BDT*`7437J_o`NlNlTm$V~45N-1HS^ISi8Zox8}JzzKP+fWv*e>aW;KdPL(}7)DB%%}JxT3(7Dy1~p{KWIAw&gztIZ!y)#H}`(TWbK<Ws`oxRrTT_U%sy=hJ~H*!;)ITfPas#=Cl^wfEw{l&ieXp)jf7r+)MJv7J)j2gce}??;$EW4YG;9Qp6$2J5S!O++F@vah}lx{(t*Fu8Lm!W;AH?M3jV1MA9)Os-$~R5nOgU3Xb}ROCW(eO=5OZKRo^+$3neg0L_)wagkCU%BP>qT;a)V5c070KNoHvO>s?(vygCeo`|%0^dVe<cJ{H25IPV0@Xq{Lu^<cM2cJdYQ9iUw0(n8ZF342#pzor()8VrYIip^lcQXV%-ckqr@wRABrNFc;r;pL%z#|r&33xq<+RD}GN&Yc69HBEDkUBs#Zj;SbM&DhjSPMC+WB50=Hh@u$5c|z3_X<Cpvoe6tqK|BMRcVm$ViJ$Vd`sA@o7AcA|*`o1sXiNO-<_+A!-9IxbDYmljHfZ!3Oxi>l3?@;uR>^FFORNhp<fvwdiHoYR9%EU^ayZfnlGU)_K8dR#284s7-Z+f)BafQjw;u9tcj08nqKO_iOQ)2+mlRLLr<)z6-4mHM0R0{hmh{Bj5zIH5EzvQot+PB=UZ$1UVr;RVh9i%9>Pcji-}};+0s<n|FGZl$&0Ec|L&=Qa2nGD7DGw)Ys_M@i@pqJ?IuBhi<fA$)@_fRQKdI%K@AT%;m&La=XzaCl>|<|1)Jl%ZVYN2-2lJm%1z?`(bwWV-5cg>X#Xl?bcal?8NS}6m`gfDpZk3mIX!tg;RN(H-HA9mj0w7&?9uIEA?mrix0j)g{3SMmcqEtc-C3or(|AB5O-(T6`xwE4L(Q)-VuO4b+RQ*Yf}qI%l9`LB3~*qSHeF+E{yl5<0}r06cuazu2>(ZKQGVajosR<X{eJc$`3*;2&+AFg}+J^6fnUXqhv!cDJ!lM+M@qndTeq9KKsy2WOGiu;OakN#mBG1Y4Tcl@$f`Qmbt2G;Ra4#AG3K6CzrdnCiF_n?-ldhnwE9WQJYHi>>3}ttlzY9m)=DG{fRz9q9N|&YczR|^XXXfYuKP(bj{F-=Ro}lhRnbvKj8Pi6d#bLu)7o=L0AoWy!Iy{ls5tTQk)JY5OMSXEJ~X3Qz^~PZDZduV#TzSI$ge$TV}8~WD`BAsyYxT2-yJU0N()q6MAZNHRwM^2r5YQc`G9+X@n7jb}~w%1F@_Q$%oxi+9=<1(>zhV%)mBI^e{ddQi=VO*7y)|$*{}r_;koIY|eRGzxwnhl1=>>$*HG}svQZNtMOF}HSa)XZrnfeYmnN9gMB^Jf)?puj33$BQTuZK<2~<TDx<NXG<xK}?&ut`alRU7wY24QAZ{$g(3!A3C?W#c#^(JSe7MeGlJ#~-9kRM<x~#^RAMtG0wia*Xf%IQ>pxH#*=zNfbxi(L7sh$#=n7NpWaeMFtLa;c=M(2bG89k%?_!&2P3k!$`TTDnq78H>6?e{a<GvaFsM_(u?kRuYgOj29mf+StAE3i7zY23saX;(%YsWM_%X#|O2SZq<W#}Z<Tg`(o9s@qXrDyFI`CL1KVSlyS!4C4R?zdz*0_560+g>BCZhAoLpb9n8*u0BBwXj$=lVr^W;CSzDW9?ek)^5cbgErw876J?VeIA3T}Djdwc5Sd8b>oQ7TN;AGLs@;l2qR~t;|JIh?+w2=2qaXhlP+h8uIRHR6*X~2l8IYS9Ve>+Q*T0qoW7!Oaz%b9J%s%ypWW?Muhdmb;(gsV~3}qLNd(qOpaDRMG*c&xMEx9{L5`A}iW15<ONc5o%#vh-Zh--`*W727;#vZrZ599lz#2;H??36kpEsY<cf4Q1Mj&u*e=P8Oc{w<%iKL0_f9H0=k{0aBzLZz#qs7umh#l=XxN=rCMiI?R+rjs`3^3{hd3u9vUTvV}<*#c|^A+Q+(#P-=22)j`F=)Y9E#Oid%Thqj5$c0=<|3^s8{a$`66)f@N`z+8>>tr&qZZeV2a?l;v?&|`oFL!laTu?wvf!MlqT2^<Ys=O~%ON>Y80j&YJ0k{Dog((k|WpXWz`4W9RF!NCx#5~gAjFuSgyd5q^z7opDWtq{d6WRFfeL*Y>&TsS0lZnNWg(9H3n^7nh%XK}56#?sA%DdHREcI{Awr!VHw)edqvPszF#@s*=#F(6ojgbLs^5bQ_>$<GR6=@$yzg@=8>mEMrZpry~D>k|&zN1mHlvX<U&VkI$b;v!ixt*`EY0i_Lz-D^NZ`m$8S*?BSoUz1J=*TOHV01NDvHm<%b6P*L+N#!cncvHsHQc6tLQ*qhW7DM*2e8X{L0_1x7Xgk9sKhwBu|fc&KmZ^fk4VG;i99A7X+r8gG~q_iNl=7|1g0^;6q#dSj0Koc01*S=zyJ_N08lzAx}JuT{-@U_C_U?0gpsnH7Hbl<qjxC+TMNqEa4m7pM|vg2c~_Ju7$cNgn)D%^gQBs`)?U6VqJc+3o=A(xwnH%6sejov><TXv6t7H=CTU61LE6R{Kq8pQ1>;lZN7kEK2kWEutq8>KC4Hp##CfW|RBuB%y-DQv%5rm**k<m~lwgQ9M(l2Cp1vtjA($zUOEz^sfK3V^4wV6iWn!BHI47F>NT?>mnN<%}&Hyb)lCU#gj1q()>%akG7EdSGs7D^(Emn(3+F*<oL!z=#V&FFvr4Uz4pD)`o3=S4fr!ep?%a>QrSpYH81yb(prko3(;y!5F56we1NxS694DX7AIqNr8>-s4%){y`+A$V*wgH6nx+b}ttimOVotXVJ}s$fzBB+<CI@a2!jn7qviS!zo+Ep?tGvyNu2X5q2AE>A`=2hRQYM3eg|Uc~;D1)>}(P}5U!ziZ9nZFuQ~3pUy|vG{^BWpgoUK}6;WK)C*(Kc$lS_<1AHg2g}XU~iDzs|*&kRsFV=kZ8JF^d~<-lZ=7qAfV<TQo7i&cIKdIvVZNZb95R5ap`RU+9sF5<*eFzO6zsvW%<Qh0wEB32LF^?<z1$U#+Ic^ekj_sUL~$XnQ9CtPRNsr+{Fa84#HDOEUPZaG8NgrJC>+(0K|0?h6l{`h`d)Y>LN@<XDu9MkRoKoJFb%cA62rKr_^9L4>)dpns#ZH(P>DK&r8RZjWtL@on0yV*r~N6W4Cneyene%)+zv;S|w@nIiPRaNBo(|To7r;B4z=L#~xgk$J1MTlHB^x(hz)0BuXuUueqkRrjS?E{gqftHiG8nRui&EE*8c}^{{A8wpLGV#M+*VU#6qT^efF7VmbAXMruKM1!Mej-mci?itXc_wnC(7kxqqn#$Z}FlE_&kMH}~sucLXwdnPb4kbM@MsK)8f@cL7Y8mDvpI{u%*jk;h6|AJ=Vdx-j;sDQ+YK<0%vN4m9x3Vx+ttHsa5^TVB-O-f3W1z1<)g8L0UB*E)%>6>Zt;m^oe96Q{2fC1FgysHVBRe6Ev`*jo%mT4A0pV<7AY#C~~kbPni^j3buSH8za3zHV~r1@aFw#peRi!8rB?syi9%uc#B{+N(%rDvNc{rQ-jK>!bua9~mPyIvvt<ER-MDW#gTMA#UJmGPkfEC(#IxDy^gFf3!P<#AtQK_cXyWU?1!1kYK6y?=_9TctU}DwL2%D@qk*gt6VjwcS+}Z1Pnhi{XEeN|$uxF<cK?c~fempR9Ugjf>Zg6kxFmL#y3}zx0ts0pOE)7^p?lH;*eahgf8HyykV{3()v+_+)j0$fRAI{uh*G*|mZ=Za268OI;iWR0q=o+jbAa-29rNTx=(b%8kQkbE|T=mB95>4_a$%b(e#Mq*fCp9j5Y|K?Vs;{<?V~D{*X8frq1(6Tr2&tHg_FC+pA`Nu{gRg;mM;{FnZ*&Wh&kCSpcaSLRqHOoP1aL2~(Vt!Agj)G)K<5JQj9%&X^$F|My(U5B&2HWh0=FfRE#Axb;iQX4Y@4$N%MAQs86XJ{BySgeSbok<6gEF&z!`E&#x>I2$fPlZE!#>d60qM()}`ah!?cJzoHlfI`Ov>)-ofD=vU%r4%c0B=G?Lap#aWg`YD^(YLf?Drf%H4^ep6jiC6cY_VBrIFb}^FTYw(Y-5z$*JQKt_ICDjOSILO_Ztwzenrhm(X3KI8dUG;?aM2h+bv561^t$_@Vr9Ewh(`l}eB|Y<*OwnHK?uY^r)GT$+YhnbKK_ccsvrS)kp#5!tV8QFR#wnorhpD=N^4gtLeGk~!~R0~0EX5F9b3GYqzoKO5!eXBohn(J#u(FmEQ%%YC((ZTNc29?({n$+1Orm#55p?Si=0hTBFzx|H-(A|*|YK`Ct4^l9JsYyi;QulvpcshyGCly&;lhr}pM5dV?N!ElMDR?P$?{cEY<BV+(wH?eYcn;K<vF#q|$fSHxZT^8mA4*i}i5-y~JC(wWm5SJZzq6$_Ve#y+@S>*eU)F2clhcIIKE#vqW(}Givvx7KCRkRP=*5QJcg2TrlLL#F8$A{8F)Uo#Pyc|&ALlEs4N{trOK;oDJn*o6S>5L=CZZ~q=fhixIOz|Jl7W&VJ-08T8WcVy<HC9rj9tV8~av(~@#j*K^2rfjZ+{pA4^2jpCJR(vI$+y|Kl~&&ptAow`<sk%R$Tdm41gJrhwd9z0P-NYnf=BS`VmW~6i^L!wh&>xD_B8qmO`D6M>q!a$;z`*2ME6#mZay$4{^(dl&5;G#zZf2-Qi_mgkyb{aGysIPs)tlaHtfd_H$DFkR<N{dw!eVKU(Z_M@bm|ZhjpN6)6R{7Euux52Q62=2tqClmITZ8)nW?yB-q4{-?BT)EpQ0d-zqX!vlR~H&SotXUN~zU8Uh7wO!Am<c0Rcmc_DpM`0?rZ$?ImN4a5t39C{hyl5Jkg#>>}Lk1O}q;H7`5o+2GKHpvO0^}9}ka<=hOaA%S><BnihfY!j({=WN&IcI+})80fU%U3x$Q?Z3Y*q3PTj;$N>VDE|M>t`OKbz*1DbtMzn%sL=Ez$u)8l`+9ZH{zC?Z_0bLUlWT25R%vUTc;QcT^w7G@lkmPFH><SMwybJrMU+P<4UgaZK9qIb3yauMOI#-!lU<-aerA}7_7fbqKdZF{F@!J_>_ySAnI~7yS{;7RI@l59fab+KZb{DHFJDw!ytY!uOh-c5X$lgv=F@K9w6FxfJw44m3|({kqbKDp$HFF5`AvY>*3@;XuI)*>|DjDp+t2_Y2D7`&zCoUQ~|aBJ%LFUNWw<$8iRUlFnx{T<)W|ZJw5pm0|s=VQ-iaG&Go>=86>e0gAai3ZR2P2k@N@TwXn1>={K`9|7(^FqORYD+yp%A9Dn3fgsY6x8pde&&exW|VAXfI>wD&Ww>qfvDa})#d#ajm=x~H;v~|jTTE0^k^^dl3n+{OD`Ybe9jIc+4-h9F&Pq)?s3AjzddQ7JTHRl3uUR0Neh<W}S%~b6(?KtOh5>?T!fR_gsJ10OQWz7#}4!p#bReG^2V;SePfM)k}J!Jm%@jEH-6T5w;M^133RU=3i7})jz)U(-p_fqM29DKP4g^ZY{@<s-uJ<$E%Bxs}m>OX4MNj7QHL5!-m;Zx_xiT@s{D!Y+Y<!0_;Jr42*naDaKsnS!jg7&5g+{+UHC$2jxqb#SF{3KL)hl+_Y4IeKQ)V_?1n2lX}Sq_erBD!hNoZw(69_}M%ub8*_Sg^x*GIc~Svo^<+r$uc@qAuVS!w(DGaEBRLxYZdA(-=|2e{YD?4yE>{P9E#rQwNb$4Ihge(vRg=d3X7cn<TX#Z?gcnc**!{3d<Z74waI}!%yA{Hin#hD0;}XG<dq;ElHj>C{YaX{t|03?X@V$2an6@N9uaRJ8htJfK>PUGW3b>JEWLG*_SUP`f~p2ABCVAY1qs9I40et(^DOndXE>B;dD>^W7yQf7VD~GqUR-o>|SAMSdq-)q)+Qd<Q&>A0N8e~1btxX(_d+-N%U`fM9M%sZ7&J!t%t0pV$0n%>oWJcjr=#M$uAwBqgH>z&5=<XY@366!OTJn&I<~!d}5=zpAR-jz}NhrEz5v+)4wQQXpvYom{FW**kdNT<48rSbbV^zx=9z&^35SMMoJR10x;n^E_L%hz?NZUzFa?V7PkjqT<J-x%k)14>$KV!$^-1D`^={|zPB5XnHR&K978ELKq%zJW0pP&_mB?S(?V`aW^Yx<yXWeA9{q`~j|1>C{rlN#^`F$2DwD&n%Ppe{;$P<MF>&FpleVxpim<PrXSh}AZz&z)e6z2UjJ~D&SIHW}fr}+U<LsHUQi0#XYEF!NvOn>5Mw2b<hG)rqLqyMiE*!2uuGXP=Hi-aD3wt?Uu(qO^$5lWXq!LOKI&?3ngRC<TNwa2$DRG18@Vf9S=RkMG{-h^v;IbTqTUbDgB6PxL;Y!%Al5NV_rN8y~7=$8zMDT&0S9OyzAa?8`P~L73L-Ec);EA=-6^A(I^n77c3{P3U#d^vUp*8hwQcVm7C*t!`*n&3>;2l;i7`YCm;ms5MTKI!u*Ksjt%I+S#A@Y>TW|j1$bi^CoPq}gvv@I|9L`<<WbI+g@kP0zBK-AQus;QIjJ59d?4`wAqs8a#*q(~PkX_0FnF&0YrrsX31AJRNAoIBiyt~F$4HPXX;Wm$<5po3|8$14&ZHD)6bdNo`W%@_&FJ>!dP)EW#>fuq%i->U{3pJmmgW}O3W-}mSVu_Rmxr>?qFL;3xjw6waQJ$R`Yl$EZUX7Y^YcIqtPJ(0*>kS&^!Bl4VbE=tI8ALAR18!Hg_VUNoZm`h<eFn_zK>#h>kPz_@$uO!G4QmPL(EMMQ{C&;*E<@){g&WMv0Ic6EG_4=JU;7(a_GRg1a)H^7<*|WA=mG*d8yeG@j2=-F|Cgq?4J4#|`=pVpKM!uAep;%&krxG>k+y_yoJ@OX>-I^l`$hr=+La6}&>Q`u^Wag|z`edfCP`Dy*)pJ_?>Xns2ut`lrOUw}K|Ccf+`X6i?nUd6sKbA3}&SwPFd~5R!-`X$|36{TfCa@LWM<&|OkgtOH(;YB{f?zVjSc`jg+H~ox8xd!)ynU8v4Yr+DEm7R88~wT}f&ojl;^4ZTT~1PaLZxvRW7iv#8$u?AAB4b62Dt@t^}%>j7NU>wR5PW-o|bWeDGkC!p&@u2+we7(c`Jbqq;S$i0h{8%IyQb|bXll!EqSwH!<;vEv)<h6xj4O<36&vkARAtZJKC)nLRV(xG8ZI#GQodbo9App({5Eu4AD8vvUvW;+@todW>`>$%JPgjJ#Tl@B2ms3b-+mO32~089Su0f<t)Rrql}-^z4V6iDaa8>@v8gFSdpS(SfAgG+nxS4M|sAQoPt&&3c_spf(_70wgR6FoO^wF63F@&Sf?L}13|fkG>eps@2=-|fiuv_M+g|YRcdovu*@UC8pSMbZXx&jRd-$PT(y7I&Uj(AO`nh$-ihj;qb<v8?p)ZoOWjN{c4rpB2_gL)uKQq+6MNb$aW3vs1UJlwx!faWQ2VvLnz9lM9F)|45>Nf7rJEVY7&&GCi6~Ky5dWq{2~2OLr6$e^{!M2JbkvRqJ`ffK)F;IN&Sd&C7OIXtp_AQ0=@}G3Fc~+Gk!ZwS-)vcD@D%l~AT<U;cK^xn8I89q9>7s@kT{oR5vacb9D(gZ3!5ng+>W6q;ktJq!Z-f7<kO^ZXoox44(<K1tN|d=QLyk8?B#zQq&A8b`=RO`AxW>mDPK}m=6k2x?v0SQ#cnaw*kbeIV%1_tOSO_(zx*fxY|$8<isU;!2j&scuEFKbZvzGo*I=j<`2^uzB=!>1uJrYcJ1{vm7lDwpXh~375`{otSp}<ApaX$8>Jy)G{WLq+I#_cxc7wHHtV(Y<lFNgD6bQrY;3ui?uIp0L+P5jOIn`7e<YNV*&~{^YM!fyQMnYdC5*t*a*q(;~^$(W~P3PFQXpz*m98Q1zfowuYF&kv>vat`=dHLO*sc*5Ya{<{z&|8)YG6ZHN5jx1O9y_hD>$zY4FEkZdb!~;x{$E|ZOBhSCL(&!zEC5M%YXq%Td;2Mx1%*C~J`K>wl3rdbvzKbwa8qWhDz2#uwR{F1fIa5f8+DwCunZvEkqWM<hzIgX$aX}&`-k?-m5z6a8M=459!pc%X`1?dvv?CkiSY7F)H<!yti{AwUKvfdLFg$nch+z)SBxo1^NRYLjMR@oemsQ&o9FAtu@=|OK94#eTLD1U`@JP)UGiKcjf7CBO08Ir;6zZB08`8hn-eodKvu1mY5pFSFD^t?sQvW~@2Bgla`E|(7B!xD9P^FKaaQ9Gy!A^fu5u~Pg1Rlr8;!XOKa?*r0D-^OwvuQhFdho^^n&nNJS5W!w~evP!|mG<iQN2yV+7DJ;;0>chXMkN+*~QodnBA?+LvZi*ztP$G`3_y#Y~Wj=H+1YTpnH1-f6}JpuD(iONoh6^A9#k!sW>(2Q4iq3$>!=0!FpfBkKATC~x$^c;?#Zm+A)6)eF)8P`ToeULpB_q}ECOEwx^1I@blYd2;yehbx<9t?_W_MAdb#kJr+WhD6GlJnq&8FX)%!0K}0sH!?(<m>a~{01X}8fzV~rvG$NKad=0<gmtO-m1$orJJUjrl$TmVo$-DaW_7>KsOvUdIT~R#NRDhtR?boqt%r}|5v~!S2H+|HC6`(qn@UOY|0!lCHLZEPw0AlUZ2RXhb$elH9m*+U>pK^5MF9>LLHLCL5H_K$FcO>|OD_k)s~X-KNl=!)8+Dr0Is!)#Wa7N;H}CGSSkohCA|caNSPG3|_T3sm#mpJ{M9rcKaVYXyZA)T|-(+;ds<NpzVWC5;u}_o~D=pakw9U0h5K>W_z%28}1!4a@!_sz{T$<QuNmMy&v}yuv+4$j1(VIp5EyPjG8ltlO1!}N_3$Do0sBGC|KrRRiKaSUxsZI_VuimkBLDXjeAWRNKx(*)1AD*X))u3({U?@wX^Rfb4zQr=g$pEal&T*{esgQggT>T0C1XtN`*YKLD)ekO~^d`i-d^3U+)up;Wm~=5-Ly<slhSuOX9UW49$mu5K>QAci@Q!KFVC9oishV4hWtAn;>Ye(;|E3})yHx4J)V9G%2ykQ~bh_~~PjndIi5zTVa3bf;b<0J2SE&6?<Pe(+ECZ8wdmNjbH_IcSk(%;AE(!!t6r5kv3ZXKP5;z@&@WCKQ-t@GUVw#LF^v*!6NF4`CQayS%uLmjhERuxg5hIAp>zF+feN;d=L~uigl-fm|iD~1cPV1fYBwgaynvl!=iQcgB$%^^EWWcks)-u&wCFU0L=r*%f$F44l>G@d6%+QU@P2t7^wZ4S<&Phf7`ac!d9L0}Tv}}bSh?aL<!!cfYJVe^(qiVD+;iyR!a<7|HO=A6azQHL_(mIfa@GK&{wXh>|cSN!5F<j#cI_6FYOtsXlRgMdbp1)VE&E@v{Hx>&MuUz{Nb8rS<qR2nIVmN*=X|e%5CY^z%xMw&|4v5XE3Ek})?@FISkdc)^1cAry4&yhRr7*%Z&q7V1S!gtb%nVbj^nhSa2n63?-ipp&SbAnELHI^(#k^0fEUb)fA+muP<U5sTk8rko;z)x6bo+FdA^+I5`Od9kt7O;UrfetuX_?j$C5^Kr222}AjtVI~$>=s>{H~|m_CAFf20f5%4>RV0NDXDE-$91-G~tUj>}DskCc!N1_Mk-(lM4bUJFK1q0bF44A$l2%IOO;h>JgsQglS@}Nsq$^!BDIVKX5fhb+AhsV)PxLT%${Hdn@GU2I+}l=E^gpAZE64W+?JqWZ!r>ij`_c6yqfhYPnz`rpcIQnY?612Za@=b5SRvHHpH-tMFP5!-l|5+@_WcFTdn`r2@Om%`ewevO0l*>}>T%MI<6P#|~P0$Y&G$Pf7$k79D!|bGTFC_%0a<NJ)jcZ{CA7GY;?8z<V2+o+LtJp2aa|I}c6ASF`j&{rKcshrX4@4>E|_7gq?Fk9ZeQAxkrWKRm0yG24~G0h5Kx=60JeD@hYM$}966@KB#7<XVTiiMiKI%%a=|)KJqi<<>lTjLybI`#KXwSF2vbk2Ubl4JA?7t~Xq^_b+R!1ye;x=1D^t`xB6E-9OMtyspkd?1Ka%{?*@Du`3`jZNaJdLT-8_yUkd&o_8MN+UVuEN~p<a=u2#{&v&>jypV*&qzAW@@2p4c=rH|Tg<uw=Kh-N2l{^Aslyj$;O5lXUW;Fhypeg_~2Oayy3}WFm7w#M~l%KR1EK|OdM?naHB3FFoJLp=|_ETw+Pc^N^iC`EJTGPG(#TA?shy)l^1JH_=>RQ#3RNeVcY_Xs!(?|=Zw?8W<D49cAoqR@K&V~$kpd(4XRwI}=TJPq$9kzsPZ`QfrcCx)MpxfI-;&Q=ku3~w@BHXWZmgu*d&oGloEiq{hu#QKpJq8UQO+vTH4m`!Yw{>w7%1|2S7l04jhXXd(4*BV2qpupbO%Ves#p5G^fE$-*t;gFESrXilQH8o9*>mO6(fhUi@JrLqx&}}ot)e4vz@gn=F;@9Wywum2C2PSTpF!%b#KK)u@R&_=n*UUdj=5n-3-vycVmq&68_JBEu{lW#s=|U1wUfj<g<1a9*>3vzqdM0!Hl!e~QI+%f`y*qj(m3|MEMMf{EDkj5*X6^b{yNfi|Jr1oqo0#J6tDaQ&P|H>?Sni1W(^Y)OFI2W6@1KD7@C)bzYN9sOsADd7?;C{37-oP?MF<Y?k^^^cs2q+`#P?&8UR=kxiLD((KBKzpaHdZvp6b-WJnSBYrId=7wVCsDxD|2qGf=C>xDM21=2D=dMEF`Ml0gkS{fZL`pi_R)A|_P%V`7&R$34FzKt-RfUR;VLn`MYz_u>*`3nFv@vzT+&Bab|4&M^_ZSvt=l(Y*pKyX=zf*2l=I*&`l?<+12Jiy5?98WzBK4Lr<iw)3^edKa=wyOEAZgnOyNwZ+aQ{gsgcZk^Xj%Y=;mzJf(^ym;}CZTXFw@Uf9BLP7my_K`hhUVOH1GBwkh<yI`gb`uM`Cnb}5h0Xb7-Ly*lGAaNGDhrs`ruLyk?JVGGWOqSuVm>{d_^p&e9ImS=P{e<QVz#c3DP}Q6OP4Wg7~-|0get%YZ89cGTr4P0R5h;;LU8stD7ZVq@ZgBaxE7j+sE}*mbhCz3cAx2JGLx3SjVPCUM3~`?->9rx7jaANlos!+8PZ`3<c;be!rGly#RWk$vgpoiIM&wz}Z75!QL7%2)+%FHl^dz9?VBaG>SZA!>rgPCKzs{B#lgyq;r6WgT~k@2652EIptElW&remdeP5iSMXltR0ihi(Pd`w*>e+al6<dCuBb^YzoCRi;MP|j&5KWrDk)W-*~`A{=B_)B<KmEV=;geS-tuwEPU|e!FOyE}nlORb8g8DbOijg5$DDC{jQ;lRQ@v?~a<3@yCi?2pllmdnGR`FKaH|zRF2>*V1DXYl1@%GK#|mup-QP12dcOfEE^cp#a-if;+zg8f6;6M;9hX^e)pSgP4@^k6Iqg(2CyVZODt6R|Hk!E##!vu8(c-U+C%k%K7PeCSJ#Uo2IjUM$PlY;8)(+;N{ui+}spfpvtNi_vE`X8x)d@=NyQ~1!TFJrH<3(6wXrzLkjyn2;f2rLO>{Skz?#s!StLl%;8WC|N50Wlxu9h`6V>5%l#xkbS73+Qwqg&!J4}{bLU3`*Gz0a_7@x+fCg-q(aH8aB*rb^TLh(`nLj?KAeU&1U!I}#RoSsWG`KWd6_8V4gvs+!LH+;t_dMwP{^qzBoXsNi?*e<H%av8xRXfZydh8VJNUws6r_p4#*YC#+^dt~;P7xLd0+n_u!<J8wBGeKEtf8JNy;AGo%t<UsJH&8|)4W=oc~Cg{0ZP_^20L2TB<Ls%U~#wVouqjEmZ46~#~a+%jf(Y9NfRfS|9X=*al2WrnYhZsQ~2(2uU-e7y2@PYkQ5I_0SFY8c9OhrtC!9r{Qw!BiXndjq_Yc0%sf1;}h3|G+ma=`dv1Dk|HVllo$IP%<7N%>(7D*iGL1m+)g6RZJ~3T@>Ey*ir~hY0tf*NsR~?q`@bQ2pCanzkoR){785pi3SHgk?1ekX4D8=L^U~#<0kK**6!`d~8fq^W$Ac{~|*AVbrd7=cVvC%nPT`$<Cz{+Tt#vv3<@y_0l&umHHTL)D1<7hzQFTXrZ*gHHwJ%kr2`NkU<GC4dBesn8TyJEbtpjjGpJ2aWz6RR4G~|q4Phwy8zz1bSvTjy(vzf_JZuF<6_r7o!)_|v~?Rt19ab|ww9bq;EZ?+^c7yq=18{G(|1oa`m~tKH;G(M5XI)Ny!14zg&(9+yV20K22CmyW4L3G8V$~@DBkbvulrT|!IB<|(*{NxRz?N2o<RvJ+5weSIFmz#-&;Y8lZk34EYzw{mj5K%btbk2dh7z6adjOA_m~goCd&oF%KD=NC3}nV3-41<q{%9SB*K*Z?OzCRP;4gMGtZ@n<X*I|xAFh^e2sw0%{D)CC56^chlALO<<DYyoLmiisGN0C&M+x35f7ixASr&9pzKkgg4-ZFk}2XF`qY_aGl|*e45)<2P?`QwcjZ8E17%PgBX<>YeUp$_Rt@+CWYPi$JIH0orf<vT?BRUY$GGA0K@>MoT~?93W?y>PNQs)8DxW%o!`xaR3y!d_d+Bq-^1NjGRzi_4GtsE0AqEI<vj~%~*r>2!j((C$)HDLKSFrs*D<D4bK9rLnxtd3qYP27(g7vOWDasKTHtBlP7bX2U%I5k`uhO-ydVNHsQKO2F7l}@8Q<X%n*sFQ2cFNgBe3`JvfA$K{j8OHQqr-%=g`@;_f|uOnOu<ZOFl@s^T&BRg$+@_4R@pCxLoY98j5m%D3wrsg*a}xtz*qB>I+TgdyD5U;`D4E-#}8T}^$srAUzK%U4t?>7^R#BSSi8*q$J%tt5!*=`ZX&t^Eq&w;+j$*5gUjqgsi6{zwjY4y9lmRJjvoQH>OuQcn{lCfI1SRzp~Djz;JdAd?_4i8+nmU%;9L_V^Am2Yn7>4UL&>jcnGSu!)2OuYSQC<Oond~Q*>6&eN(nbSxKw<BQ&0t?7UH!~c(@W^0?jB^F)ALQ{CZsbC_`KPErOao-&T$QgY)JjBP5l(_2OOR*{C50VaU|oq@WasK&U)*91HFNfu?3KyQj+w44t3ai%Lm-gw^c?7Cj99mU5Ri_6tW04_aM@B8DT8??e>!K+wN2{*HAZ@EE+oqIi)lwJ9j7rHZ@MZDp&MBdqFzYWp*He7pY*e&1tHzOb(wyu<y&jOG*I2Q3fB>I2U4h13qcA`mmvJy+CM*oJ++P9so+uMg}H2bDf94*ii~|FM2n4gKO=?N=AolsW*Ssi8DmE31&tdQyfazjdV|*b=u`itQs$8o6d0u7|7<Vn)o4)~hD&^b=!mG-$6(q-z#gwgGkDxYvLA@MqvV(V5UM>)zyWBdwCw$T5wk>}U(>Dpzp(B?9`6VgXM$&#vRh%CER9Kb}l@HTA;3rAf8~+(Its5nXsViMO?G(^KEF|F&Q+m7H?Ej999)>9k?w)Or<j%sfASkrk>dNe@_JmXs|vX-L7aq3&C$O1$#0X6^k=6pUho{5qlT`o}4()<)V*5l~8s2?;Vch)uaqR5Omt6l_r*bs8YH$4xk}W2qJ$<wAx1d&g-Y5Uc&m10VO-kD2rZvF@W!HhY?$Tr<aG-3eOtJ83458x}oBY}`g+1cegHeM?SmK)Lrak;R~&IQG6k{=>6Pdz7L~E-US2&LuqdWBn;3jLD|>D7{KU%!hC<AGWQ)GpMw*EKfbfKnMlm;OMyWkfvwC!+KBY-f}Y!5?KiE74+~Vt<vhg$&P~dwftH~bE^>`sX$}%aeIdDCZ1^AUgsG1FRWABA$4>Y<G<YM2ZA-3)nLzUVXh=-iJ22T2i&1Jk$1LClb)H5#)`BJ=7i60D*-gQu>Xnce>E*fnTY@tW@ZQ|*0~7_uv?BfiZ<~+oLQOJeq0SlB*$>MHhHj`;&X;1s7zG6_rg*qJNj7{9|ST3N)g2{NAPTj(*Z1w9#;qWltyKd;h9j21J~mO`if0NOqwB*Z&<#jA%BKc-2_W#n5>)z@ChayEu~B;r4;$)PJ0_!ZqFHb-eD^muLAi3Qv=)<WZC;^K092<x8e&YW>j}LDEh~(JywP+jYo%UVulQEhfX+R1Se9hTbf|Z0fq)65^*Gc$WLahv|d}^O+-;XpI>%wIomk~`Ehd!zd>dVca>iqvgiESLw3e&mD@XmuW{?XyVm!78#30SmEj=OlbN3uwN3QlZL1Bw=69{VZtlJCUAxq7_ux}~o6w<az5Og~H_Ydr-M=cdu(09dd>gv2zI^EPzqz+}+sV$qb!&DM7%VgpHa6IW2rbh>LS%6B${mZ5hiObMj71q39IZM!Fxjul$J~T9PZaJy-E9ZI!3<p`!$3k#G<-s&MwA%IWf^gR0dfJt#zrQFDq|%mpkPCxg42OMF-8q6F;*@WCV<c&g2qx30Yr>g5gI5jk-A7|jH!{9x20Z7t-0neHxgD;3nD-kfl>}0ILKIUIkv&j>iNrd3mx2#ygg17-~F!gepq;UmEB+aEJxOlxhJ!}$639$8qqXcHy^RU#?OtYw{G8m(f8i`Fhg+PKkZ!gb9eqcL$*vgVl+PbkL6@C=?g^R0{g%JZrd7v(}-#6`?!X@AJv_4ztwHFuOD?!cJIAYhyChwdHuOmUZ~BPqyzGxOJDf9eL8=8-TwXUh5i2ip)$X=e{OX|;d0C7*Ip{OZrr}Pf9LRRx9j%atNqRCUv|CMwWq>e|9;!A+v|HUwOe!RwmE(WNiG}bcJ)2x-rX58Z~g||`Rljle7hUI@6QJxbmmvrjhmCTzq#$U>7KjZ?e|W%HB{H&c6+QA_&gOVRQ4G1b7jBFO<PmjIrmbX;}#;@-E+*!?{43w6C&>GUe^4-tQp6e?uQKovibQB6?~TWU$Zh}hx?dDjUo|61?2UG{CXKOjNCi_X5Pk6T_m|sV$4`c84*F01QrXFOeaI}&>9TEd}uf-9goL_0t@Go!8;8{bN8TxSUxZ!oeReU$VCZeBLt%%p@hS9T?IQ756?h@nfGD=vF*b0!I?xX0)Yn-LI;|KMYK9pL>3lO)L4f^P>2q%^2nEs0aezv4QS46(zmYuCkuha6oCLDvxR7t!0t=s&$b{agQ3=&lkU%Fb^3VH@&itFxxW_mYAmG<`e=m6c$Pt4d8)B2Cwso<cvo8;tHM{#Z{6jGuY&D0yT4iDLcx4W^*6fP-fy}`0qx2Df4+ql1?y|edJz|x>lS)QpnIISq(X`>aeBQ}?66eULr!0r|1p+fc?5YAX8P&o0+9t8z`U;a=_)(>Yfg9mApd`td7(}h?l#B-oce@9YwsN|Yd9OY>bR%1)20UqcB-ur;0G19R)4-!6ghxbp*49`cU)EAsUo1MZsvPKx9VEIJ)f6bgj13ET5qR=o{0gP+Xx!8HYS|S8MR?V>z-h4KFMJzOK@k+Zmm3!zx8pxsm|KHE+KTeRr*H`7tsU}hUh}nA&R04CaIkLo4z2Me2RK%x%Y(mT3I@65UYbQ>2zr;*@$qKLKsda2D2eyFdNW<8U$HL3^^e(3L74@f3O(jA;}F<gM|wcD%xFpgbRy{iV6u7*<r!%@d$;&1`_vbNl=5!D$&|oo!BsTeafU|`D;y?;dJ^*q9%CB%)3PicQzrhazU@(EpxcL{cNIGJvQ42$JoYZxK{iU6~VEL`hO3h3Mpb$98yGGBsi3VWjMfy6C5r@jtEUw+#qhSL98SyLU6gBn7PN|2C)LvEGQ;uq@<Ax3L_Z~BSxLtq%kd%AZemhlRKz&+SFLh;`)SOEk+HB2nNLTn7*>gNmRybmEmhADo$&oEeuFpH$7)m1~0XykyuHN<pNIJSY=T^SOe2ocw<b1+0d~3L|w1d@39=2cxpybq9_u9afqTugmp|XE@ar)*nlpRM$R@aKS>SQU)QJKY&GP3EIS%aB`FDmaU$cSCVn)F5<f5)6VYHuP`hXQ@7y|tZ#6`OJ_X<a1dj`wq4#6z-qS#FL58UFA3yi)?>La$@YgNB=ANxnWrq8|P}A3S{;cuF4fGy&MhQVD*&f>ol%Eh6&ib&nb-E3kmw`a(sgT)vd)c_T4)M{pnt`%r(VI$;zmdX*OD9{VON>YmP2dnk7a1rnsE9C#G)xUzZ(HM7wkS~f=mP{Mde<r`;Y1JzV-vYj{ZXR9Y5B9zz?o#I(54cYSQ-@;eE}cEg|>=qisg%a?brm#RG|WBSx|`zH;~-8hpaLgOa(q@!CWZf#1&$ZGHe11xwvX>b0#hfQ6w=Q4lp!;D7fvp`lVKfY~J0`YR^Sddn{u;paVq|A%Xw|0R=?(glGXd*}y6WHGzqT@}M>K_n?2DtxJp-3^eJ}k&!n|(mf(Iuz|?}0Jnp++M8CjzLFxUoUjKETGI*z9RTX^Y@o~v(c-{S42|G>W*pNtNF^8tv@$G9NG4@fD71?U6kw>RKtuqW2P2!-7&e1~4HY(2h=|BZh6*G^RVr2_5)8%W1Ct9S%9D}scqoz#NhVH^bnr+NhX+T5CnXB0eV4m3HwU$CKaSM7x3yg>8FIR<;5J$iF7{O4O4<NhLyiFIZd>0F{#x$oSKXxPg67ukKd22>Z8>)lY-1>)mC$;2uj=tW0)#}&U5^+&K*R_^`Wli3=Td6|A-&}QBQsf_E|0|#(fuycRk0=nD8R~3X2+$10RdQT!X-aCG@{gKs49e5JTf4d1hHs{5~O00AhLvHi3CC*qRBuAI4Gc_xp-)EAsP=!3FX@d1_Y(@p~+C7Kmh|wrvrnbViB=qC>T1_BLj@a0y4n|<w8eO!2%09M4-*-1`fpoS9`<J7EJJ55P<{|Kte(~9wZnFW#bXSXz*wlKmsn7%>))WTr!xZfOKFqHWdpSn~Fz;K{^xI$a^4`j(d12BM@>hKyo3`SnN~Xu7EKa3<cgFIADmNp`es#E(}31BpnUMlBp<|3JO9fBbX0Lrvimc$5Y`B5zWQNB?P14SfFs>wgQF=5+aL>4;GJ-=cce-Mlc&19*|B6<s*X+5D*-V1_(v-5v|=dAPo)GRmdT;es<Pg?BH&TB-Au|L?Muy_2uh@fhLov>9*a(Oq`IG#tq^IiAgs#TZ!bAu|)JV`&B8HKodK8P)<@ND*1h<S1Om;axYm*y=N1irBw-u#3Wet`apxt?k*{v#Smy$hPs9{m?dGvxIQ&g1hZUG*%h?@spJZ+Nm^?{#KdP>Ntv-)+$=jd2X(4ytCg(N`F)91c^qI=9!fk(!rJS6jO0b;v{Ko&cG~-3L;cI~%GaQmarVpnS-+Obl)aVxP}h6%%XcBV$&Wv7?A+7V+`07UW*und%5<W)>rXWt<gM-7gh1Kt{$WOF7OkSW%90;k(_LpySyj31Y6SQ7<=N?Erz*+#A%hGe3}=!U&eEV`Nv|8Sa<lRL48=ktvPLclBN~Yst&wy(GO~O}pp2O@N*2j5olF1Br;}H@Z<d|o3vxNA(V>~-!XQ~dQG_tWn28}VHmlS5Bs7VO5}}yBYe^HF*s{W*EX95}-$bNxwNGpHTGFaKK+7TZI8ao=)ef7+XzA+UuO6nx?Ri=fC*jjvC}Jgfq%(sgDnU$iq>PosL`4i>oA7s>ie`$DB55WskvLQ^6b)DHRI!RAae^e9`}F7K6C9EV(~)9xr)$C@A(5melT@6@PDY7$(nL{`Qa#43)0s>d>ui1}Se#%~r_*68!=y>7COS$;E!n5di6&JilzLUHP^66{!Fh{{L=c*W5(P;U#33SjNS8QFbZ8-@mKuylW~8aggviYDXiO;8Cn1MTs|@79c~R6z<)^jvI!e+eqfPv5CM!V}33AvzI3ZlgpqV5Ja*5J7MzuIe)pDj0uCJA;(!_*TB{P0ppw(d?2?DLeXfj%Rt?;qBZVmn0dvMkDL+B2BUq6NU;l2BHg{tfP@3AX{uWeto;@f*S#Wv2Rv+>p&Sya4N=u;O#Ex45_n)|VOMYp!__h$)B(a<yTw4`&+O_?UEN~71P#McNun*jg-0FzJv7$7JWN#yZhG>n2M&GZ8_!idyMP(|cGDNRH?23f`#1&D|Y009612>^qf&5CoW3Q!yo(8-pX>PpwlYO0tTw+T~aq@nVfia{gi=z%Hcz#^A6RnARo)#E(GJv;}*_DCi5_(xOuD*GJhHPym;I2F~4Q<)|kfE>~2U_F6XXt`CEx;5FOOQsljaY(#k-FIc<^!l|UrrjFP(3np^^VId`qk=zB6cJe$brzJ^V9_!113>pyPDA|Be+k|X2`&P?R;lqEBA^EgAc6~V8}MA39xo64HM;-z(Q7P&q0u>kW15=tG6_l<^nF;@NP(K(Ng$3cjin{G3$Aup+Kbz9bg@ltU?mF8?BZa81TqIs*#(aX$fhfJicHVI(+++T9p+ZtBp@EeBw$8VW6bBL8jc7!1v%Tn&uT<u#PNHS#|mP?=B_|fS7gP|Dg$Yw<=`*kjZOH&V#QSUU7K3uuWr^eUU)(9<)PiON~*4o+X|s()`|cOYt2$NIEJw|lSG?(4X+9sVXyO@_s(9^EH$vMTzLW%O$WIJ4JAQwV6H=XU;4$hpsjdn^^@0{#=D6N0;h|_tA~fo7(MZfEX3pcGYFl@pVu8^fy4){Av~{RNcx^>)Q!ZWInQa%vVi7NNW8OnON@Pts4W*xPcPUH(h&QV>1bD)_r_jvHhRLrf3(~v3Px6b88P@ZGcV}8SFRr^`Pe$@@7K02)<s_9t2@@BWZ{t3#?txSn{wz1a?0;H1=&uYbciiH|D+<fu=%hD&vnpU$$mJ2<x<OV5=rJBIa&aWR;E<n;stK;?5IwCCQcki2)!Dg$jayDeY27`i?tBnZ580AqHtvzd2!RNDUEl`kGP~yiQQW0;9nq&eIY(vhIhFqQlIK#DQPQgV{_1!x^%9X@9Q+fa#fhRWkp8$n*`+VkfUPs4OcJFZOK65_VL3&RfZ*%T)}OGq#nE3jpZmwlczVGZvglPxI8~5V3}H&kTpkv4UCu--eL~hKj<6{Dq2<WeC!K7--OcZ^hBpqOGMt3sQSFIsqdVtoYNl??te{!H>-GrEbf2B4ytQ&IRQM)cQCBfzKovAqdFfGvhY!+i%jT!UHIqb`=Yqw3g`BFV2yP*7#vBc=5b+2{$|vpEl;-%`fSK}9*JVb24iJ|K7&i*mc%Y}@e$Vx-|UmOq;{x^1b;qIm-8;Gk75NK9a&D&NWaR?)Nep%U8Pti_1Mz%VlXBw1qdfySze4Pxj<KR?^u<beSu=+E0Sl!pmf};=JjTmZD%Rs${$*j8~tRumBH6D4gTWA9Z73CitI@8VU4)0btIEEpRyBMagZ|0^Rr5<UfuqnKfjgtBh&54qjq?JECnn0p=OrRT$ogDX<zubmd>3oFQiDq{!jb7s?RgZK2M*HoZ96KIK!GQ6g^+4dIDA8ErEZ+a?I6HBQb9Fi=De6o<@BF&SP$vy#^Xn+?nDnx{wq@4cX0%&04={Aq>_u)2_M%1#QdHTxf@2OK{A;RGdL%BGBBD4|~v%@XOQgz}=@X*&o>e-U@l_RCiN};+YOKH=oLB3Jj(7=7^9ZGWJgb)cpD0ke@8a*|-ZHm}4f;jskIIs6WrjJyy?9A@ml2_@PSZCfsCs>-PP(^yrK9Uh+F5abNz6$RS7V`7Wo3vx44x#Y0IT8oyQ!<~I@u$KFSau`JtSyHlJ4vnak2gS5vsMes~4_`m|O^E?+H4<zzHW(l8Es12_N6bpYOf0!a^-$B8yFZsQJg@jfskmtGZAu5-}wj8_AxZJ@hWWacJK*6>jrNNA7g#WD)b*3k+P-^LW*F!=ER_UN2LlGk_!NjG}RZI)suyZ4>OGT%mrPZrit??Q+jvTG5qs-!)vJ++4f(}mP+@XGQ{wO5ryo*9Ah<dIBAIeF#WR*AK%}3qpfKQ!I;TVh&JGZe8Dgd^>eB?#CQw)%zEdY7#NysHp8J#PuUxAU&2dj2l8y!yfUPf#o>U0Y*)v}%k?wFq%lhB|;fy&(waeU_W99n{fEsAk_56{H~xQ!vY>UWQAjZ7nBN=#VFX{*p8B&3QtM5>26DZxFQF{4kMEgE$w9Q2gJl=KIn|JrP3YihL6Kte4dyh=FcqrGgU<a{;^Mna`93XTeTK@GXMK^$~w_+c<qF+r!#>xxx$fUX8l{kK8KWR%V&c+TK0O)j6rZ&u_w9}K?0V%iB=)}N}H`~;mv5I*V~s(~Jo6$1T?BwLD9?*UhSECt-YcR<hF?>-3>2ga1*&Q9<e=<Q|s?CADjf2>twoz1Leh@U_FoI5y^9PX4h`+b-dD<*ExW`{XTO<fFx#l9<;ecw<MN1cfAPR+x>6p89E>c;dlWpzBqv3ssnYy)?(HEI=W4yHx40h%Nr?u5XusgM}U&kVu-F5YIu=;R^RFSWXXr<&7)@r^`u1^=YU!%TcU7{H(k5H7um7t+?d^u)s3gDUF|0@A2rN4W>7!|!^|5L$?q78=S!*g=zcGTs?hFx$qWDUuknuCQYe%GRA>IbpR=DhEApQ#*sh>)>7la{z}>2ApMA>FQejhMe`A;<)Te?FOvLO;N2ium1zXK4_m|f`yXkk7rgz<XJ@yA~k?j!4c`ydt6H~45hG(fAWa{+J=h_uaw-QJ>K87eOs)7)OwfWk1L*O@!XT=G>T+ftYYJyU43AS>9R8qzeb#g8%)&xuJMrmTUvn4F~`K*o#G1GEBS=^(=cGS1khreJ?hjN#ubb;bnaCiiu8VSEOuGT@(pzG+ZT21^xv_2fi-(2@EF0%ihAteu_y-^p;s1H_$Qftlrj^mdIm!;+##MOVQU@Q1ekMfI6@PjB?KO4Lh`UWTpo}CtMhr$o&@`ALP;2-CcG4>fBU1V2$SQdwmZ^-X#k$VCF-n2JfK%Al*O^AsrW`9OB||`bxJ7Jt6slxFZ<PjzGAQXZ0&RTo>r6#C8<m1g>M;zP&8A)O0X|x?P|Wnnq1+=-(}xR0bXgdrOQ1^ba6<y6^E^IOMN}P@c8ycE`5ja!j(Y2H&4<uW=1A!Akd~JT$Jc(kc6xzPU4o9X{aYJ(-2Be213Z5EN#Uc*)j2L^tcn3(L%CbXs0j0sg5zEOrgJzY7=3qn932*W{1VUI&Uq_XRE}>(xP6rJj9O+@yZbF{5)S7E2vg|*Us10*`#Z3D*w`*4=kgqp6aoGT~L6a;5RavW5gt!C-sFkP8OG8b<jh8HB4yniQB$vJ!`apReKcoi?%;BD!Rwv7Miru5fG7uyEp;aP@`g!K#V982-R}1bZj$`PK$J%L8RAn$z`h(A+a-0uFY_KdeI&AC`~1|<p8-gsCnVi;G{_XunJ=;yx=?+vnFt!y%Vp)M0XT&Azlapj0kUA;~C33%fCYdjd9KcDZY6DdtPn&#as|GqQzFDx`Ed@*Jjj}sc;>pfSDZYz7t3kgS*pEg#F{ON`@tR-Whm~gasrB1+GM|2(W43489fEv;dq+bV~qB^tYc|)uTQ0cc}B5|3$>yJ{==Oyz%kR`zWa>THgXKP8eE|>tspKnMtIFTWqV8lY&jh_My_ej?&uj0?nJAHjOdVm&`}^z1z&O28ia5zBuf+Dy6Bw)Vxk^s@p#mfu_NQa1h+DLpnl2I~lD8#T4a9wtwx{M7~A&%`nQ3M3tqO^Ol;UD0zMqu=U>UPEX3a*k&KHrSscch5J}@DKlH$HV!i}peURNUy7Sw527z_*YtJ5FZc&XIOHM-+|>{^mk2m{pb<`1w7bpZ*R;fpZ|8A}zGyU~JY9H5J*|G1v)mF!4i=;eD76i=RdwMm4LGu$nyrjZXd2Yyi-#<m9)F8oY9STQKMW0)RIf;H=LKa-;-q6Rm7l=$uX`-71q!h@jc7^GmvrM-5Y@5#P&AzHu9%qEyrbM=SEi5#*hpFJ<ZpSV-Wvw(Mxi?7MNcZS(yYnb*nE}Tj$qMGIHW6u8P_R7I*znvL-N4PZ7Mkr?b-}ftS*r7lJ_;;AGyiFVlg>c`Q5FKc$~)vF3qE-ZO82Wt1<k11Fq;m*X8PDVd%~U#i>dULT?qPX(*(Ne;RLicQP039V|{y6frj4@^?%15C_9;q8emP(lP??D)5@&|In=L)~OiYWYbYnzTBnxIeW8e9GRRo1zWHat#I^oXq4kf_0%44$*NEfw(2Ma_?0FP^oA^Mq$E<@=#D(4FH1mw4%t%=bc7c}+5l(yj4aKv+90}8Wx7(5Q_BZ+pg4>KR=}%nL2~{#!RN*k%f1kM>qC_{Y<)Xn4`_@;`%c@5a{)-yt}GxdPkMroDG&gc)zkT_QwdVYuST3`8ST6`<`rhGV^-OlHrKu@;!Cu`-x<OMI=Zrlao1rkxWe2U#2Vam)#YGga$p7({DuV^bm`_!*;vLO;Wj$RvKmjkruJrFsajble{i4HfMRriN)$G!pA)*uq~0yzPB+S4S*jg;A3vGYxYzk5N`l%edae&i5z-M<W+JSE<ESIN*bp6{pv7u-rn=;4&#M{!OZvkhJiv+!R<2llGVnZWylUOvbc`7hxA8)N(%kG^>kbLe#MTzD+%Mm6{b)T=DW)y1Q@`+8Fs>72hDOK4t0k3tx066$NZ4+;@~XT)y=eLoM-MQIP8lWMPPf$ER89Z;aSnwGFwrp~88b%KT4htD(8@<to&qisJCL(7)he+I>2C9JizQ8V=eE+#+k1L&!AERMkPL${N17*s*Td7{IlTIG@K0rn4j8(8OvaW4d#@vHnyf${{$IF2?~bfmFeFqR0dld8;VkNhE6`=DU8#rAg;CvCwJDA+27zdL!+GXQKP<Wm(Jn%>Zif=%s(jQ+EIy~m67?ev&H)q;w1%mYU=QkYq^k<907U}9pl)Y3V9cG!v}HoyZa)Y_7yo1Q1U<ZYj+9%K|4+*qOtqX9NmyoXcDxm>6)3a+hspaD?+sk>TxZ;_h>YytsX}lTFnIq8^i`R7U^>Mn9``vq<ici0jKK(p4kuQdkxK2=93P$l%X+!NLxxd5)7Cwd!k0cxDOCY<0@S|`yjB_3y$<!f^`~nVOp4O^&L3Rr2>Hs&&B-Iq)#i^U67}Cvg5jP}qlSeEK2Oryb+vFI8=-0DaCF=SZ^2(Xb_@{n*X7m_p#I<c6EbH`wy*tKaF&?``~NXt0ZIrqWdy??+%HsbBkR$FaGYdWl91xz_Y-?rte@#%s9ZV9n;QbyG7wl#TGSUn+jiICH9COdIH)6nMo8VlQ!`?IQu5jDbA=KlTiT_vuIPkB@0A4p>nl~jZY=>9aE7D^HZXArD0>gA$%<f@@NKA~*HwlyBQjDtLLs&Fc1;CF>rBjvg{xT*C0^O3k^rxW08*e<k3THu%Fk&6)vv3En~f2gpdFYC^jc9rRx#${N<|N%_c6%;(T*pZFAoPC+$0{kFAJTtrFKC?kD4x<^P<63dHEaxepO++&PX_L#w6VF-#Mcl#IB}~kxK5a37EZH?R$~meZ;P#Y)04Qk%}OK*EY18h{y+&9&H9b8wOHDP>O5%L4~P2je!L@tG(n1hiVGBHDEg%p=DGbW#j^34C1sxN@xM#B=n7gMc*M-S^&No{dAHVi&<mUG)VCgLp_)2|IW;(OjZ5>a?hoPIkC-4&r|E0d?z$F!yfBYJPF4ZJVN2;`G76rKrY+XDqamW&TIutz>`=bJdEfU2FZ?(D{T1q0Q|E_rq$LL=!x+ZnJ)g2abKlu^2eB&3NMkO@dTxpiA0PxA6Ts+ct6mF)XVY>f-4m^^?A<Qu?GB?6gy2BQWB?FYZ4{5w*BMeDmjf+>Zaej9;&wX*o8>4bD+fpM2yK%3$sjBg^`3Eypk#ZsC!YmlK~6n5*mT`_OVIvi-G~g{fC*mVJQ|t1SVw?Iu0qj`w){?OS|RwKbHfy6)xUB%46GX5PmAzZC)|14!uthU9*Kur^2rO_Ob>2U7c3P#e>{}tjnrzIb&COmcr8`haeO7lrvh*DIbrwetpxq(l6Q=*de{rMqbdTpL!R7C+yrNr52QpEpL06>=N+9RkkarHf^}4-4H?S?>L=VXR%gcT7Di0skFXKNvMl9oJtOrzP)Hh&S_@1i(wj)l1Ph7f99!_tr<3msw_hUfISVT3l0e#H?I?j41k5R9Q&;#K2Y9kl^c^t5H+)=>*t=f2R$Mq=H<YEIUf@wOfc=oO*R09CmjvEil^k(G$~--{o6xF!wSAJFRNGjCNsLtw#bb34i0O98<_u{))tyZcR(lX?x!NV)q2^u+cR3SPb|pq3R{_{xGD6}SQP{bJYLq=k|>5FrZ2K0;>d@2afNJEcGA)UhIQ)K4G-mJEkFL?z*R{s1uvP}6$d}#oa3Pa=ILj%5izS2^V0VnlgOK2o>fp@U)5p4YFc_rWgU{IEv9&^?mp3yKz_>}DS@6-5=$S*#5agCzGz&?tZ~w8eZzBL24m<UU}G`N*6QkgTW&>_$#<aUlHkr%RJ}Xpmm0!&o}J<Nmj}CY-`u<1m?pC7O8A)omItU)>eQ@M5OrgrQt{g(wf11NQ6hc*q`;@M(e<Q8RMI~b@TfQPL_$rGnPuD%)mC`}sWyBF6CW~>s$M01SQxgVp2CsRe6%x*w2{`Hfs=!R-`CJ(YM?y2-y~`lKrkpV3ZyLVJGgd)&oxDnl72ZPm2mKu!4TXM2GHd%B9RY_3|Ezs{ixSbX0=kt?4aek#AVSa2EbrI+DK88Yplg+mokVnAst0VIJ`<>MD+Uze-sUSHNw5yca|rnX^%F|3t5`ey8bn>I)h6`Gx$__x~TV(bl*^}Z`oOC7W~fLlCAVqgd`o?G@(p8Umm!=oCInby$05DIatmj0Cz~0g3lFf1c9C<d8E}fKb{sE&ZJ@ja0SA@K`adg^{rBboD_)jAvjD9)qA<MdKe*<FjjmcV-&&58c5)cF0c*#!0ppC>OekwW-p_@d>QXQVdtKPN^qoRoqBErm9JKY#@vjwu29vZnVK3=`4Omr=4}gKmyhp@dqb0zd25Ocp^M}opmkJ!;1yC`-j$$ivH|k~Dix30Xq93U3f;=Ji5Hv~wLh+n3WuO70zHhH<{w&vJ|)s+Bc1C&A#B_GOfKlop?gH6A)iI^^Z)fg=Uf`mZnGP1VhF0D!(Wx?z!6D#GHk+F6`Zq+?Z2~wjs;RR#Nx8`T@@?C3}SG{yLSIeUdtXlG1zio;c3ZyyA6NA0umO9gSm}n$m>+pcdl%?Hv=?nLgO?i&igRb!yYsN%9|=Y5g0Nrs+~S02jpgSGK=C&tuf(|NirB44Qe5_t8(z>@xTj_Db7tT=-CXeN_N1=8vpRlGM@{T%#~<F6GnK#<Z|6oqiD?h;>0i9h^yrpJ|e>yv5g74bkZG*NqK!rmAnhPk0GCE7g1lN!2ln}Ai{O!82p6PJ<Qk-*%Y$f<*Y$u?&e;WTSwp%4_WlY!IZH+H9p-}&o#5#Zn9dk&MgtjW6~~<GN2n-boQn_=$uR8RzER@IK`9TH;Uu>3Jqd71}QR=r(0`RczE4$EjNMPd?MPJwF2F<;H=<$OK6%c;FL*^FzOS+3}%lpjcaGL%@IQ*lFd`%$xcsU%WqN4TyFQaOJHu=!N7ud+R6IDYMs;Fm9k?1TpEL)G<%uwvQ~DLS?vL8QScc2RvIJ>KO$i$<e&-9I+~P+lz>fZl9CX6Z2DXQ{zyrc-4AmR=928w3%JPJ&FiUWgmX24CCblxR3B46F{Om5Pa!y_r!pF+KDT?%169wCE0Ynbvj&EAE%ly75_9=&Q<S0^P0xTQXq)0a%ZF#=zaH1yh45Mt-~4D*ZwDewt^=cila+-%+)QY3qG!|mZZ=bbOnr375QLVoDAExK)OKouYHN<fq_%qr=@Quq)mNzxYL!FlzY)TRz^>TtaGA_eJEny|qgI?4$cM`Z->KGy`z{{mOOk7_tw#Psac0Q=?Md?}WWuA00|%)+^#cZ{P97sh@*M6|v_j=`qcwJ^c0wLRWE3p9{W6cxn@Ck&P{z>7a+cU{&rNCV@vnk<z*%8BYhF5$gcaG}wIigV10%wqa}9%53i3$9B9KJB=rCGaf4{zNr6~Jl8F4S^8w-UdL}<~6G=#u6yJ>)<2+6rKz*cK;L+zhN^a%a17I>QOOlLc1+7;y$j3@{NTh0=H&%Lfsi%^VBa;4X2dwgeGZ01O20rC}`lcz?~4x@plvM?)h&7?l0AAvGs<2iUNo0_sX^LI-K0h*uCz+RWJO@TRN3^Vi8);Q-6(SgEYOgCfs@_dl^!;8^^kO<o@V&5{(Rp0#S8)`h6SCF0*?zH?9>kVZGvPP*X@3s!=1>B2>8texp-L0Ux-xsEdyLrZin$l+HweFZE&hZX%yz&sYE$W`*NPgSTW`~#W<ZA7M>!7y5p&+$J;YuF_CeE{SW3|dD*5>yq4JEBMtCB<)LC}h<aS{*WtgK~jK~~2}$0)H3&P_gs@)Yk*cF|b1ANleU8fQMpv=}XM7Zv`8KH8<%!{&>z0*euTglG4xRFSN$*6SAgSryW>;k(|21HDT}Ee!-9;$F9jg&aRJz=VP74%6Qy*N@oJ<cE4`Pud;^l`}=i#sht_7Hg{nr^QQ_R8V&nlqO-Z`KC&f_`ZCBDfkO!S0N;@NVP@R6|NEz;u;tBSRf9V#7>5XoOq(Z+fV8;ujr7FdYV;bHM5<AgHV7d@!1KpFX-9l6N_g_jx6R0Wr&tx#?|1cxQ7`?tFbN2^HMOf?Qeap^3RyXHp3vvnt-h!a*@lF?L8qXAnP8?`9>>$ZkRs00BVJW<x^0KLhSno=Mv$smM!#~4eWM=1xN*B5&Pkzm!DkaMi`)%^3lHz$cMD$a`|-WEs>p9+$Jp;76g0ww2LM|q(5S=BDL!KY%l)P*(-0OT$2x@GCD#4WYk&WJd|&>W=cc|tNV+Mak)oSJtGvo{-|VTKNx5-y&atbC;;nmrjsTLevaNKw&c#Jt-+sjVq)eSwK9`9=;f9Lx(+MoMg^fc&RG@#6IbrEU|)8gQPe^&K|}dK)Z2nLM;+u`^lpkm%NlfnF4`?b&#Q9rexbHGOyE!@!&lDRmLr838PZ_WSHr2annhtBICc$4$a_w!YPdAs^UDDu8EJw4`Qgm+qL`P7<obr&`pqmlui5USc7IKxAz97|?f;`izX(UpJnQi`ugQW0w=aL43W&~CSs`%dHC>k02085w-p%Yf^k!{38-dAlSR6_%DDE~3O6_~Q&4!J5J~JCYOxcW?Rr*!TE(1rXYb|643(R*e`K2Gogw}c&hS__d{|o7?RYVV#vKSW{@Gb!8aq4_Ba;+w?jwqEY3OJ;mhq)x!qlm#E#0<ew?z&WYL=lnsEOSA_6|O>BAw<3TP(IK7xLM;}h9*zx(T>`SRi8ZUl4_{N?hn6CbOGe`Y3|M}tOPw-4gHTq3({Oeb6yTkCGtl5aR52FUACzut029Zc})?c%+zb>hWXdONL!GmUVri4BXd9yZfMc*@>29t<ahw8*}q<~3Nz!7R0X>uSdYs22PX{>Awtzjrl#9uhug2MSs0vu0e8ZpNVf_8PiGu)hzVYKg0itmft)*99%<CW)v%VGpOd(x&2xJvZzP3mi6`Z4(i}Z%!?E_iDys_Vy@h<lz)`RiwcgoqAFLs_46i!0e*1?92u5#AmNRZM!575Y3$li5h>WC0lVzj!y#^oU46kto2Q)@TMWWh3v{>80T$xr!==<NTvc=0$jt`qgdG~&uh13oa4A5b$V7LQe&)YJy0(;j?K_0~_!x+Vo?BiJ^vMRh77z`62Au9A~8a({>tubQpv|EgV(QP_((pK!~U&qgtYY<UhrUcV+$xJPLZI+2a*jECsto<l|C)zF!(v&6nfF}L1Sf*H`+aiLlgo_sf0eA~UTf}O5ve{_7^_TktOmS1NOo8<UKOk{OXlm2mD1U-7<q?{gVAv-}3h=kjoQxJ@w~t@l*2)UETDk(#2c|UQF}FR8*|~SgQTK<h0Izo3s!@(b{?k^=vz!+WBpO60-!y&PxE*HU+9<Evj5?oMx|_s7BR7KDhNO=jl320X^uw4$>6wufOdiB@I{eqh5MctJvgP$j&t1lX@mWvTX?LWt?w+EX^isrfHjpfb16okJ2bfGymPJyyg*?bky<S4SlzM5Di&ae+WbGbUFC+_B914d^$SIX8g&7RW6pT<5_o01hUkzUK+fmxc=0&oT%1N^g@5>5tFyD;$rX{|B>SRx|oTaPD1s=LxLItahGB!olyEx$E5}yiX4hAKL$)aQhi^Vcrb;lHW;{sF#dNG!lwdwBn+d6z5K%ocd;S+4!(zomm*^03%#+|+eq%7_W)9vx<wV=Q0jM#1Klh8Cb$$4V1ox8ysbwZHRYpr<NYa@&;6jeQdU^`Dj(m*;}&>f`U0OFvr6c2Qay5>CV6El?3P*jq_y^mcoy9}jK8=WBCdSh{bBReE-N$6IDzgcc+;;4qXN_+G7oa?c0xZ@Xo=F6S!4~uH=whT!DAYu&P)Wk&-PdIbF+EpKn(9JhpbBUm!nMXU0NhL$AC>?wXf(H2-ct)Jn>+nqzCKP6N6UF}7T;P??5r&<)W<{(b=_U=t76!#{R9E-v)xfJ-G}2mlvy-@yNH5jMU^jVk**5CBKI#V00dm8_E>iy1SnKC-fQ)p|+KMK?C`aBzDtK}WYy<`v>%Zg^wS>LH94sr5+0J-1)_ax)fTfeQg*_W8GGv5`K|H@~<>j<kx+>R!#$&%-`DlpgRv1wK$inahsr(=>a064Ik~)VyV8$1tWe9_x&)R5Ti*wnc3MG9`Qnhd%*$yU+SvjrfKAjzkNu@RE)Z-xVFE<|nOeV+fExt@yKmsy8NUki^x{>S+Nq%aKO?>{0BX}?11VDar!dw)7junny2dA-wPTb(Z87Gmbqcb%1H$_e+d&RDi(m_Jr*zn#tuD7tG3#)cd>8Z}*cLKNNNXzo8$U4T;LY*Ndf5S{QqrsON2Z#`Pgw`WQ3hWVM>vW+ToU>>;3gI`Nz9qnmUh?SiJHl4I4;awHtdlQV@`5K7$3hR;?L7<W>DEkwAiL(dxPh>@Ci-os`>Caf7?2XrQtY`;6Mq#sjZQtQ*A1jysvFdr9&uqeN6{Z3#&Y;_Z<cxj0WMM9YLz)HrmGM!Kv8jCLpQZxCDeZm+BX{2CUVAdtBrU9m!_GR*W9k?|3F?vIy_FLq82)!+S##WE?MY)5WpxmpJmkbHsm7Zl{3nd@}V#)me1-g+d0vfBhcNla2Ok`q|w~SHl}Za%GkQ>qP(RtS=_p)(`n`paC=W6MC@nD0r#Uu3>tp8_IuVk=j)4E6-)8A$O!q>YVqH(j*z*uv37_s2QOlNl~~Yj0~W|ovaLp4ui<-Y6UP*l%1$SfV`#mYU?%=%lx<t-6u60uEvoy}>kU&U*8uJrOwE~Y&8ng+<eJv3_+Xg(_GR%0g46+1d;^H`z}{tOOVk^Mq#LK}Nr-9xb1WlC-qWHWK^u@K`z>x1fD8Cmb;`dT83J(JGb_etowhZ1zbVOoaABhTU}C}sg919%R6r3VSf)B%g}5LwtAxQZUIz;d=@2T#6pTV4z0B_!FA+7su_OI1qR@;^><Qk@rEZI(^I#3E1reICFEIL!w#Z;2nm*6ErUKTe8N>`iwB^*HNUDKq)}RqJa>9|Cjl|!dY~0!k@n=A@x*+$UQWpv-&RPTaNbZ#@KIq(I`IEma8A}}ZGTek6v}R2cfqJx0=%(<74<IRo$*&I29Mk8ilyFM>-Y&h_%LawO<9UDq&j(ojgyDNxlxHl}!QRmh>3%|o``B(cI6jh0HOr%-)jC4^CD>Rnn?FSwOB;R`qYWp-csZi+Wy$J0uI9xc2ID85F@NK>HV4iLHor@5DWMNQ<qxhpalN1_Gm6DI3SvqA?5#&v{ODc71Y5_-&#;Pi{d_LhI6-C!`6anXHf994<T_R=>-bItRBO_ZjK2C8PbWcqt-0b$Qj)QI3^tSpfpptjV5fN&hwJ7X8haCIPE7MYg9~f%t&9rBCOz+0YaX`e4mr63{T56RMji#NdnCDdHmo!`ItU%PvCWcFKm^l+);(YhI3q@=kH!AIfz$R2W`N;(0#JF{Ed_BYB7DqJf;(%<y&VH?>obG7v9x2eNt|q*0lL}wy*e9Vsj4~ry#n2_Lm9TaR;ytX`N2okNU8}UN$5IA&WzBNxWm}l^l3ReCW)+oDpZ1;7-d(hTT%=S&h?)+gv|1PXoUO7_$3S8s1#)r&AKBSxRgWZE}vlkruX9x%hTLXTZEdRNePmH;i>y5@OLI24cwaZ!pngC0coq3HZoN2?=HF$U$*L-L97IXH#w*W%7?@RwiTky@NLxedOqI_DE>#Rx^(~WPH}f{f?+}9B=40Crr)P4Ci|!eH=4LbYg({XYNBQt>!fbH-X1M~tV!WdSr32eF+LjDMaN6G6vGmRITKc9Gcg#lGY#$>sCEQF(@K~F3rgqXvp!=(@$rOppVbiS`dlPUL^+5SRFv|xZi#>yFX`s?6kJv#$x^Pa6SqrZG8Cn+VbXKFs{d;uWGZ4A1URN11r_i^@#%!9tN_!u&2cetDnL$mzds!%J-z4RjGZXeM8H!QLx(!Kd(W*s*SLSf#7)gDMHuZ=z5d)VNZFU$RDn%7^K2)P!vs@eCG$4)kLB2_K9KRO>fbY9CiwaN&kYg5Rd+f6QyV}&7~#gzCB?b^%ep7V6AN5V4T1jlii@gL>LERVa$TXTEV839$VAkjboR9T_JL%7Cb_STssr;F!vrW`H$jW!Me0}TsM~lq!-5!i6A=4xK~b??Er^We5jugWON=saJ8rH`06At=dGwVa*>%1d^##H6D%RJ)>Ldb@*A_#JwhkEH5ygkBw(A%m@@wxY1b2`6tV^gI##aEbRTyMzJ%0`Eg|C)ek7RGrmvA11TT|M=>HZV@dZs8lhVpE&FL+CVpj9oLa~UA}e1yZ7cxTt)CYOxQXE2(E<XKKL{u00r6H15)DTBFt)B}t`xHRynqE5jxokXJKE&yX@i#G&8smZBoC|{;(HTq9A5XfWLXD5w<s3)3P1W>f?Co<HO_N}K0AgZc2FfuD42RFh{3+?RtR#=U+tb^ixCU43s16lw@hh~1dB3-r992jP35u5n|2gfGJ5jq`{f^I(maa<#R!rGgpRfr%yOr{*(?h|#B_K_qXW)Qy-F=4VNAMTi8s&2jmLW>ecD3wsxQ@g>EAf_U0a?OKs(v&af#)(5}bY1H+v#n%z=jn-H37UV2)Yhv+&#zso#%QGOt$j|KwyL8C47vsB;jd`S^S*Ey9mIcQ#zFf{lXG207)s;g5uO^ma~wOWa)1oF$;*;6bC%8+K=27&VBR5Er31a+7SVcGBx*`V6HC>XYSgDK$Zu#$+4T}43M`O1Sa}FqV&0Gz3>w9y>I`l-!#scOfZ*wj3Tz}>7UJ=kh}8mFPK^zvy9ph&WE#k=L`VV|8-b0X)tWhg0@!+k=8y~dA%fpUr3vUQGHiw51aBF{+c<I#BPrtyrL1N}W&_0ZEHiuYvUSbEz_%tB2dlsgLkTRK+gu<OvvbkFl2HqR1O_6EHo)710JFs+qsoOZ!3WL><PFE*RlXe`6gIU0l;~aIMYxZjhoOdLsd{Cw!NAYX-29mPa`gNW1z1B(K(V3Nr0R4TSMo+Et^gcrr}!fYHR7j_{TU7_z<Sbi|3n|oUt}=NKMGugbhR;pgmrpUj<}A2(qy(#<hRIfxW>I(5ocJDS2>uI2*?jux|;*sNQ=3Hdj0u+1doy-OdsmmO+b9mMF*ob*<|P<^-gd4mFowXfpf>lMGlN2fHGIyrUBz$y=k3!D>Ntv7(_uRUBoUyu9DrB?(eC%0z4&9Y*E&A56y3nrK*oO%u1VQ>Rt`$kbCvC(o0nfpG83a*z8qttciBGVdQK4rO*M>@X$fUFD>$+`cT%hWv3_peU>QEenIVN#=6C+0Th^PK?){K^cLs*G7jfGRiD9~K6Yj9IKLkq6Ozx6;22w>*XAlOzJIYn><$&wNJtsfQm8Xy5rFEK<g}uWsrLn{<f%*E3^F_c-!p(~It@Vqcjp*`5>ML*&_I}*ICOx~Cyr`8$KtP;&M$RhKtlqf--2LcEFOW<h8>&#5|K<JvKpIM0v*w4iKep?puX*{MZ$oTX8>eo0yWCAVy>BsU<5H;A)$@!Gagj__xsu&Bpc$+ZKB4quIqAm%zcZt@L<Nr4H>hMxz5N@y~Hnh69<G~*97JjWN*a!3?tLmf*JgB8gn${nP(%#8EPQ~+N*THRWg@injm9>K-Jm^%<7#m3Ch}xW@7w^-Xg;|T{vTOGI7!I`5eqa4<Cz_$E+D07SnooP=I_55(sljn3*q~v|=(64u>+Lii-S|RC%UaDHj9?5^>wrSDX=0a86|)`Kl%@*4F@lU`{p=rkkWDWP4?XY?mlYu{foVT(@~O0B<v%9D{s#L^|C@IezHd4Fb~GKNh$pd<(BB8S9&0ytvdR8b!8<>_t?DOeW51Q$hR&EaGiYISk79R9rBKQbYa8e18sHjz@FgZ#|>T^cr9z)KLCqHi>ofIBkmZQBnYspTk74n;EhQI3N=P55hKcG0L2?wBi5Uj+SO8E1a@C!L`m=&om>IUG4<Iy>c3d?3@cSK4;02O?P}?c}*kc<{~Csh*LG=nXKa;xS_LKtKoOdtgC??!l(ro7I+7fiCn$u_T%BTHJ(Gs-htRYp`k2LDa8QqCdhFx=S@w6#*!hG@L?VKYoa`8GyvgZ`i~3k=1k6!fY#ru#U3rPPj~`ek<u!9_G3LT&E})WiCz>z?h!Wx)>UVh88#~B#Dgl*bK&!acwY<00i>nZK4sO|V=6+itJ$@%s7kna%`fe)@qQ78{1smaBh@l|MbVEKH@y4XA83f#?B*dP!@<-vOkJ~>f9hh@v>l_vc%TM(0?1<6QZ$AR?J+4sAaQ%NNZ^a$drM9!A?}ZIz>Fs*evOMj{LO}QZn=)3kbhjYZD^0JBVt%MXDL~|OBu@}eDe=*uh??>)UQt#pAc@p`x7X23RJsIhPiARj^{rD=5IJSZWa9-ORQKhfcf>oF}NKmq$l2)M7XTO@ocIZPukHU9$V!((%vbPw?fdu8?d!iFh()OB?m!cd4_@@>Hy=g1c3p@?ES)Vog6$`AdN#Q2p19(Dz}C}1tZE1xiO@by{M>6x`L*oxjLoj<4keUD)npyw!;WF$Vak@G5}_*!?czlbE*_i@(BRJ571sDR^|#sXpMYdiSz+eQpslyOyMRcdGbEB4bycHBtb~Pl%;bjXW;QnWnj$Q=denvBz2&1fs1Y@U-2$S<gPm!gu9sYe+{tNO>|K7>$=qDh%Lvy(E~U97B1KX`P+&RHwmnbCu8Ihk8Y+Se&nV+74HX7IbcEL!2u=_Krfj38BIiDABZWB8G<&gk%X&!bO0m_2rfH7Kb?uOW@bGgyN5$R*O0%7Z>sn}-d-eU@_QxTGg!z*W0urtO6GQ6|E_f+k}L{c>SWCQB2Kx7YOzqdk28jV2IlZvsnv>4$xkV2P|{l&>C=RUux~mQ=vxroGlI5cE!#JHjf%z{?qL0a|3JPP3jl=6C5SN_g*u4QP)zrs28LO~psXT8A{brGq?NqqV8lm^Hi{aWHMPrhX412er&2q13F&G^^4;^C$g{wCq&&t-5_QHl^b%TXwM`RBo^YURMm~QA{ERc@J>+~JU<*r@Ydz|<tXa{1SnAfJo8^pcpf*EB-`>eF8^N?x{)tOJeC5$D%)LR#@5^vHoO{P7<Fc3`9Dr}lQ2%Sf>9y_KioVHLwKFVZmVoc~XN+V&!wN;JRN2es#jrus4U8^aXf%Q+s9H*iYo&H%<9TKIQA!q})Rpt7QAo(h_|Q^+^~WIOgK=<K4j_(DD?}&7H_(uI*hDXfh{!-3sE2@NfSf2{QL3yX4=Gr|57XMI+xy)m;z$n_3UH3jG(|MoSCh@3->bot%`7IA*`=JXV7m%s`R8o4w<cmd7sjMTb7>TbNz$99@Qmc5%H$=i`^IkbpqwvXD(>92s*ZWGS=Mu@;LfX%Fqm|mX4i$%hcm@F1u>w0tjL1)0>JUhnrITg401rWAr=r9^szb05dz$~i^M{rjdrD@M-N~Vx+Xj&;w{l?7)N3W;aQk2mzK6^m!3A35}+|61RA(SRHYKY@}MP`9rNsT4?XHIy1zkcwkiPyqq9SxJ~RdwV#*weLoR7Et^_liJF9EDe7kq(uA>y!4z?+&=24nV+~iKGA;Z8I{`hz^4mW@)<D0yWjOSJUU&=ayJJxYHf)gt`ERXX>U~Ee}4fg%;=&0oULQa_+8OL%nS&A=WwzoOgtK+hy!f`}T3;jyyW%tbq^&T+3zQ~+c!1XvcBadWHR(6h$SULr52b13l7KN}&2vN7mWubWlP|dPq;23VF*n%7gkrolPAu;-7YkCb~RY|LA{rK?uj^a0qh$&!Yfd~+%L%oUZCK+P+Wck4pLBTz+@64wPME7<q5I%)JDr2T$twhG!ADdV~rON^k@mn|A0vFy_Bcv<t*{HDKPPp;1FeP~@IGjpMF*vk;)7v|B=03O}2s4upLC3tM>%C0Ysn+C{W87i3_6w!)kmpq-jEFk-B+^5A%oGf=-n@S-+HX(N556f_OXOb_@CuHYMd6qWLu*$mVXzg!C1{!YCD(~8?Yz*osm}%i&G6A3f$2v|?-T!Du;HDn(fgB;MU^9kG2W6<Gt4Ln+YBrco|@m)!Nbk80BVWyWryom^6+D-1v~KPA2E(h{zVa3h0wJ`kTmew^GV-Ol?<1Rtu1<ifCFye?Dfa(9@mba=~AD2bk!YhCzn|gB~cB6T>vqxJuzty!}g>$H2w!;*@Xu@JU}OZ$0KGoQTQSkDFlaIhX9}2bNk?2R9K^wXiHE7Q=l#|czXS8hgEC<|KMgosvc@Q(dPr~e71x~xzHH{kh``OPC2;K{dKHXNhM@7R}AA6icxmmUt~E4)>KrxUn{xdJ@JS3H7Yp%lqv9G>ILo_0Oyf)==F$Utfa)mX_04lE!aLvjkA<N#>pWdKGx?vy(A!7%?V<6)22J)frMRT!%OFTx4WCWV&)F6!h8&EljRa5ZN9?LETB&aVp!I3#Ctc_FA3j^h>nfjt*Awlxc!X~w9+rH*K?4xhafLJ0ZgdlQ>{}>#YZk!#Qe$mzIpMsg#db4@YcV%3(Yq-8$7~*PUF)~b#Wt?Um{dmau3JJud^W{GA9z&zQk0sVL(Hk;l$Ew*A8&v_9i&C!Y(x->4<jM$}jq@vFzN<XbMopU5*xFw)h$l%nj{g<MjbpIL_akssCX7uR;5Nt_lMSg;RZS4L1LfW}&Kl#Iko9?1UZ*W8W4>#9K@=d*YdN!Y4zJ`${oG|NNtWwxDcW=~irjqAbC@Nhg2YJ#Zs=8?knk6pEeF6DmhB7z~<K6o_e8_=o+?O@UT_S}#PE#(_SB6~!(w8pv}YtdpD9E2^G7AjcUyr^t0U1>9vVwUnNT|3+wh;T$DYYi3;pMy5l9_-(LHZGHWU8P$gk&&yxnPa31x^|n*&fL+(SM=LZ=*s+hE1dL``Ch*=)Va&k55-&yUSzX8nB;2l8II~j5Uz`atkR=y7GP{-L=#$GghquobZLO+o7{clTG!%2FrB9OcK%e3+*R4R1beZIkuY)g&>Ldc}2O1{5zhalEvJ~r9gAnfA?{Lo~kx~ixuh<$9WLDeuFbS0(1(dw&`0SweAq=V{VT%ov$@@K~pb=BB#f3tYRcedyS+?;J{m?nAsA4$%gd#6bDVf1WYGNnC!f6B@^;k~GW}GlR22B*5>N+yVl$l(pBiTAEYTmWcWmlrm31Sl+cbm>9sRypOOdNqb9z<k@JY-;q1%XsfB|E<;CMR2cQ?Z7!n8CwHV{k+Aa!(yzx7Zeq*3$fFW&fb{x(%N3oUfF_2q<<Kxg7n~sS_SoPCSTD@VE5cd1~cJ>^%2-SST11zNXb6l&8ke%N?L=P600O4v+QlVXTEbnNo##4R<PNs)#|TN&w0BO?nTcJgT%z<V+PW`Q8@`=aIj4Qi^Ju!D$5erZYn5@S^J|ZU{1f=rcFA16gRNp0&E6ma7ma8WlLgkhcJ!25TXEoC#_+6^FwpqC{5w^!$!B>_l@Wslc{HDYB_o=W611fgu-&Dd0N9rsnXb`U?9N-dX`f)}ALey(XH4WQ$f-^xmSDck6$49>O`GSbAID5?q+mZnyWgioGY*K?aip5I4uxLw4+pO-8geLh+Jaa66piKNYr#&eH_Dz`5g&nbIgj5?n`kjkE$*4|Tl;2%lUwjT>%oH;CR54B7^@U&}c>+4>LCi=Mb%%KoE7$#?mtn9dB=XxZom(v+_<_Ovd@08lYVJG6$Xs-eaPIWA#9Mqu5)?S_J(`g;t*M+N6n4v1BIqAb!zi>8n>t#)8>rE0@A*Fk*+SW|4Z9UY96g<Lf-0$6_avFsZ)`lV0Sx*b9JTCC#!oF+VHf0(>6A6wmpR$T&D5V|8#`(P9n&QaKZ;)Vx(N$Q^qAJHDJD$)C|a0uS>1!y}CrC;KCrj^18<%A>RWMMUf<e!={iT%fAn@ySgD}TkpD(@Y8j@TbE&M(3M49t;8$J{Ny_;;#qcw)pWKG+fhII0TSLxyKJj6L#(N1rO{QTRZ)wMPoqcHk<{^%(tW5Ozv5My@>z5xZ&zVig%`wND>q7!Z+W+>~*kYxh`>%9*(e?=I?I1mf4{!bUfy#9d%|+BLvC3%^`SKn)`=XsZOWrI20$&x^Lo<lV$5`Pp0ZkRmeA+#&ql7+wxJ#jF8&Gs^EEYR?X^Qf2!+)0EM$*lGxJWrt!eKsgh~hkK;elCU4bbjDuogzwXkGMqQ~Y>cPQFB1xhdM`{ZT&8Uk!5>7XAbfROasm<mhL>XC2*%E9k3%imT>+eqQBCGevF=|0Z*mW?Clk1?{syHI><&4}ExzU#;w#U<vO^D~cmMLXGJ2i`?@Jm!nt3NCGeWim8RD6M-B`E|%MSZE$KH`pym-DP5nF_c*v7|92GDu+c=*4<yLl&9B2>1B-`CW!uB(+eS7#HA89w2T5kObi#0rp1Y{kbxebh|MCJl_A1}CBisSpi!s&><~8)=vTaaPp#Yl2%{vP^zTNX&>M9P9bo&0}K0yozP&W~&1>DV8*u6n(tn3S*s!)oI0|SG-Hz760m+S=vs68ESF6FpW5J#dlnDEdC2cPRioA3uh=ak5i~x^V23OaWg%j7AoU2U9TEziqWd*u9^h_N{hd2@CmbkV1xW3B2}Rd?<VqQ9UDBcx3DPBg@VMx{kl|!GAty)FhV?_59Yrc?hZPSPK%@VI^}{<1tRXv`<)02Dx>$EdO#%~ZO2f8S{bI)_A*@2;2u3_$ULvI<!fiW>`KmEH>3aW5LuU=M{e$3tzVX;Imr67U<mnmsQkr#aP!iJo7g3Cdn(ITYOh<s0?j)&^G(DhKn}dYQOu29Z3Rvn<4ikg7!~NKV&Lphd|f&gbC)5rs7f6yz!x+x9JGGwlvzWmF+x&<cb<R~kXKO9rtXZoI4gHy&*o7yAvLB#ocQ#sQ~E-Y5ej_!OU=gIiz}LP2D3rb0cK;lX|`~0mQDiYZt4kILocL7gxg|T#Y6J?ZXjQR#7HF6Jy+hwtS}l?iKv-_*lly}5D{u@u&Zz5s)$L50=B&i#YRXFfGp{1T@QG2ab^Yio}hZxado-#61A3GOYaC<6!O1hD#HZP$}38IGF(1j>jCk7K!n9HjTPRCU89<p9c@1Vk*D-x5HQ3(4rjb)CJ7R+r8_K4>Yl#__Y$!v6unTmQY}FZ(LLPxRDl9J&K(u{ScB`wlQKo01a%a!7Gr8LGYU(tlAMNoPQ}lIbH`EnNAf0BSBQ`&)}+G~MR-VuQXHT8x5``200*ZwUk&4lqUWp?Q0TpHS_Q6De!y7?1EYtA&9aYk|G^Ux3~k64)#jckw+i|Z0rcJkAZH1GgL!Sk6sfPLN?2xDrATbiB4(X!W4a@P6@cr6w10~sNXUGYaJQshE>jS3#RO;jrC#OoG^?M)wi3j|T#**+4_<S&Va=0@5R!jYLorftyV@zj?c7({keV!T9^o%>*0g6yyQG!xR5wMlA`q-7oGfH_?{{HX<GE3*A!aw(>NF}X3IDP<pKo}ZO~Rt2GH^&1e$}=t6NzQ9M&fzg#mPh7&}V#Xat+0scjvew1f*X@2k=Zm(NsZf_CJxhMD`GC4+<F}e)}sJl%lI=j^6UFp|{|K={d;M&>rjYu#BQwZ0g1#n60MA={I#`oK%C>N?ztC^pa>qmoQN_AX+(u+;qu60ho`n!ICwyw}lSaI_9IKBM3rAKQ}AwtAbJS)@luoGJFfqgs-GGrdg)P%*pUY@?!_#-Ab{kFb?oBwu;%Cc3?N5bT|0Ojz1A7hRht>!3P#nuRgn3OwrbWRc;KMsFWV{<}tG*AF8&?794b7Kz8k*iaBUdo74D0gmbB&yIa-rb^*&7@g>DNjQ)JGc+KHlAf*zx|AY&<!Bu(jK5nfN{1(kbpf@XnO6veEvUW^xoFE8T|FqR>@JP(MZ8Q85VrK+kCR}I_Q>zQLK)7If^F-aJGGv#Bi%m}?Co)ZZp8>M}080n8apoy#DNo69oO3S1Me3znQCr<@E$VL}7m^yZ0&K$ze0pqycrae9Q14aK{hxRPv`Z)!@@9~eZ~La9zf2Y$PB)Whfp6&mL)_P-ByDK)jN;$4j&hOt8cDpr?v5I?=cc$2@Ug>-wGxl`&rKRi<K}48D=o@fsA0!&9Z_00%JK-`3_0_YD?TdKO;W!t8<8meNKTMPj{{T*9+9V$Oh;g02#AEANbT!r)8K-KRqdU~*b8a3st&^@{m=<=N4=xFqXs4Ks4@*i(wYUb;8Uit1e%2@Os&!GHhXYs@-K(v1CSEv@*R`a4~K-M_LMFgix7hfI)}B~O!aKiM)f;`*XCk|I2oNt)D~g5B~pe)fjEUr|CYK<TPRBUlhax8=AJW`BQ0Bo*W5}a4n}DSKKTw$ITl{mcaX0OvEiec!>Xz!>8ubT5L)3+$MU^5_WLv1hZYiQ)aCw?{X262>H+7?%R)7P))*y-j6;0o9ggKaV?M96l+*`Ra6lUiZE(~SQv<QicAf)Y(NyZOy7%v8c3L9M)B6bx-uoDVHknxKW<JcXJcjK@T}|Th`{Sxf5|rCF;ms0wU!*ze1<BILw6G5I=PhrdszpjDCCp{!n`Agi{J{t#VG6*L+tu;GJ{wO;r6g{`IR9#Jc38eR<sVDa;@p*EtT4LsRUPE&L{3*3TA*+oRJW09`&K0oiul*vvMZ*Q4eLZA==!)9;ui>Sz!o@B|242J*#Ou&2A~r4Etb9HP~FH3ojn7TcH;d+-KGpXfc5xufzeKsUp|L+BF!44zJ(I&!1WG`W{_z5aUcs3#De3KNHzn2C<J)rl-Ab4{-BP)zpK^Id|zG*)DRI}O5ME}9pFr@td3wi>Z->EICZLBb%#pi<wzHG(7!sSOiCFXVeXj!5afwZm}+g$f;LH~%ET=v2splhA9YMpiPP|W9W}gXrs3+p0M(_sc8T*taYcS0$5T=!BFua~B?C4<8A=NkRA6-U%I_5t_9=#np3ljRqxgbq-cVP(s4<*uCHACbGqa3|Ow;PhP-?H}FrQ`twHuj3*T&6NyhJp7+qmz;?W@K85&+p--*-uPl}RF7{d|yKJnQ-w-`=ZD4;I-9LEh?ri#W&&Tcfi=T6FyOL~$;<o}apS?)!L~!l*-W=M|8N4NpffbD$h07jX<1%<mH5MaJpf)1ym_wdZmamRti}lPgc&Rlt8fagKvb`EOOL!nwSr?zv;vb6e6|SFv*bk)16}H1FS}$=B`*YEwy(h8PVHkIz>0|E{GHV~fLATAH4!?hM1p+VdJdo`IzzX6gP&@LUhr_{^{}SaC7_w6YNrX#<dhAv#n+{^;GWp&@6brIMTe@!IH$cDR+aZY%Ad2|A_mo8*I0ttw|^GqO6pm|_Nc>{xgbBEgW!SCS~Aga&MzcJ4Yw9K3cyiezqQ9K$U$oTx~nGK+V82jNDmRvOVqI*yD8D_vj-nR@?h2XAy))eq-_!7vK<ROPo?S%wSLh#(Nm$VaS1B^yQ_ewx!1PD27JUh~l2le_;-WP937t!ecEw-^1x9$ZtTiz{%KhI3S8a2Y(4HAysg*FxmxnGfn_eH&8K^CB$xpoauO54VVw2cv@sbD9<B@vwDwSYGK5Ay2$)pa(@5fb?*gtZ0XNLg>_%*dYGp^Oed6^2&&mB)tQSuq6g-ip!qkPpt4!!eQq#=mNMpbe3>pQBc1<tp8vZhvP!rX=)H%BCkb0-yzaZa@=^3+)@ffapsmeS*deKM}Z<01w`Q$azsGrr*Za7kEJT^;~-4rZhSM-)J=5+1w?mkl(_i%jXe}WhrS;3B~b`pJ+gt5gdJcO)1i14p&U>6TJ8Z(mV~_rMH$K3;8qww90hK{pDhT_T8W1OMz*JX3WC@;o(Of7+*o1{6Q*1eIE11=A%lNOx<gSj2+KPUp%Q@<9}(#9-vH+phRXl>vnyi0F-x}<bBiO86kZZii+p<rJjBuBhc*oqOzZ5I@iMyPn-TjT{MQ<tDZ0k77SZ8}=oS@F8u4<Pgaut6C=-0$_zeR}Iu*-{gD5Kkstbau*yHjpNXi~}Bm#CH6v;Z$aPKa2PH7Tf<k|_tqeqbTJ(^M3K7~Hl^v%In(Dza3vy)xk>Y}*-(LFa?npYbFE_j!ciGptm`91kM;Pee&)8fe=&Pj{@KwT7SrZ(3$l5ED4_$`K!s{N~n%FA3yb_Cz4*AZnoK@W$Cbh++R=*rOSAHtG9i19DcKVL9?3grT)DAB*&EuTB!LVo;WG-er((Sz^te=9s-;?^3bszZylx={#n-c((avGRFv?Ido}L2QVgbO{-v>n~K2PSYlvf%YnN0z%m*nB$(c67cZv<TcC1)MJu-2a2$Fk9xR_9$x;jbTajRh(J<tp!Z6EM|ipn@xmahrEp3<yW1)BLtWLpdMo)Bc{vceCqcnX9<{YB8!~?gvt}uhA_aWlr-E>zbFX%R@L3SekqZe3zzdlf+`%E#Fv0ex{7>%gq*fOTqRK~B9SOeZvz(v@#7DeD)OUm4<+(KmAS^~VxH}2wMA)b>kr>h|I^RBJl4ZLuVCeN9;$l;q2{&|zbY;{iJRvLeVaH34O`ea=OT$uZD|IKCIb;LmNEK&&*ZT$0#W_KQ9sds)!%vTLSKhc{nP@67m@MEe542dYuMYNJlR@LpI*|jor)cI7IezF}?;v<1x63*?93lKlx7(>;R-eH8ZtnEsd2Xoz&`yV`vr_0o0|3o1&nY-^#=U?87&_u%4#_!3dU|KBh_$Ds`EHl-2i6Nj=Xbzn>}+J5JX_{%pxkr_e3w&2=qh(YrpD(ctet<|QtREUq)!4@XF8_W5T)8(?=W%m<ChllI7A#R(#Jrt{+$qHO68xA)j0~@M_UN;Gti}kO=<gEtp9V{7MsrgfFOf=HJQ<^GamD_Mhhz`bw4)qCx7Ey8{j!iB=DQ;*t-9Cd6|9TQk;oMNgk10&1>nWhAW8(RXnSoEIY?Xo<V(x=u$=`t#+8LC)eou3m%}{C)JB7924A}gci=PNOUD|JH2VJkd3iHwE~yOwpwpd`zdgz*szSjH>v-5$YCP-4G1Dj*3%7fy;cvH?ywLKXi4eSEf&i0u3L~wff*DP<XY&4Em_IH6`M<>BI}U#YP7BP!DM}TzObU+!c>GB{QwZuc%}h4y;z$83{$G<U3Y_KaW?0Vw_+t*vy?-{2#seV-lD~J28O9Mie%HuGD=)@M|IZfU*Mn$mF!#b^R_FoS&o2kF0Hi(<2NjuVfvMik7<8;LE#`H9(2GWA>bAhv1jJFm!918na4-l%FLHr4T{iKY8&skALFzbWFL?t0l9EruyW+sn_3Gk4R_@9tS#$+R2YNg;*81sPBgM(@m|CLN-no&AyiM7J)u2d6Wwf;86pJnuYEa-7#?EsT|AZ?a%hW~dztcP4R`Cy88%h4+Lr|-vbc8Sx|6o(xw2JSFOZEU&a4mxVZ3=Ht#t*WN^;Ih`IUn(*BwzK8gg+d@uU%tnlpQ!_~x{$ikxJAx3W73LP30=)G(Vv@G`?J16K+w+kAGNNOU1s0cv&%)RZ~{olPtS2MU|FfCB@~B-tV313<O*8Y-L&PyMIH3piBISpK_IcvEy98C}Ir`Ay&N#RJCmoY=NKmPdMbd$G88B8_k&U_KU1S7NK)SmEn>scV$ulb`=RkU!aqHJWQne5;u>UdJJdlgRb$G#!o6Yq(lelREl<l;yw8s73$1E+>NWj6%<;vD<C^uS||yc=*1(j2a?3U@{M!^6E7@7K9l<+7ur*Gt2Pb#7byE9S}uFx4I<DcXbqsfXB^cc>E5yEc4FIWLBF9vB`6f4+jdkG?7qE(}P|#M9lYBOY7p}pe;wJP5I>V)Twu92sNM+5TF7~7}GOAaFA;Z#ObN&R5aU^1n>kxRALFeoN5*^bFsM#KD_Dpz>anWpJ3q@6mwwJD+(!rhfks4p1eGlzLb2}<1HGpYcW$jYrrR5ECQ<2pE?x`M3jgufE;phu!;lGw@^S&5-DpaIW=%W42Ufy_!^}yd$x5lj)i9vCzYSY`bD(6@Eu;zvBz~r#vK@shze2hB?wSqrqlv$`&9krY`jE=5mHj4#KCk<FuC<2VdO+~11we!xC7x$h}lxDja{O{)vs*mKXKG;Y2iB?vGuM|ZH@Iez0U@NCXEqHqj|PL6mw_<NLK9EGYj7*>;P0VO6eXWKl_R>b9f*omQ_5g5dNF4;9vU&N5=c(*vYMeU!}D>YQTbGwOq(wXcF7^{s%A$IZ0t7?IR<DuL>8sSWIr17$Vul7>|de>cSs=DWnO{2$T)A1i=h63WWt2Z0lNI7~er~P!(MLX!7*LEg)~rFEY0GwqU+T(Rm(jD+3KXzx?aL!8Vw`pR-Dsi+l`A^bC$qx{q|Nxernm{5fu-_6yv;3uKkza!y^WX#dzvf$$A+lbYb~bf9ucx&sO8knE6B&~^~XBt$kyKx@ZV#rNElR@WYP<Vj_4xc)rJH6mn%Kd3v3K0lrdNZF_Ovw{JmDw1#HB8Frr0tr4U@s)W9IE%3OhTu(lST^AxE>@$mdZ<o@W{jqb92N={mO&a}wB|j(?q^5c28gAE@_r<ng&yQHp@!Wfi!+Lip1xvpR}E$RUqt8|AjM9d0$m@YTxmx5iJGEBhtCI<HdIikNvpWr`g*~=`XxnQQ-rOQh-C9KuCVpOOP)_rn5nKm5UhuVG0cSGF<rKZnHcyEIO^0#!XaJ<#jse0r_J%x_(7Y((Ko8qTu0~l=_sNJ^XZxQlLFxVp4<F}$@4R?1mxD1U(t`6WR+=x+j=x+h1^zo96JFxX874!fwK1XjTd2!%Nqw=wFDoi_tp;}4d2MjtoN;%N~$$#tdfV!o{LAkAl^JFYh0*-bDz2WyNzz7&p+6;BwH9&1`|U(1P=~KqaB`aKje6_jYEW|ViTGo{0F9kQWV%g>wVF>_wqqMc;VG69ERGSdEn4w1vdQ&C{o{1Gy;BxIeo3ZejY${4(K<B^}`f!l>h*s4PY-Fv`xJR;zneS?aGf$%Y{4{BC*cPHv%=(6xOxP<#Kkj@>v_QgoEu302(%y;H;Gu?ba^g!BJ1kQ#0DiWt%~bH7>!dUv<;$j5KwfMr86a$52eW-NH)|iI}6y7i$?9RnqRNz18q7$Z`+4rbr#as9@GPQxV6rISv-m9EM9HD&ionMyzzL=t5X|T(fN0iM*9e{wzew_w#O2Py3mA=d6Av;#8rZX+A^_Lv^+C6<CFgUBv?L+S%|G6+p^8^eW}Mc4B+qNQxKpsqiKtip9<Vfv~X3EG8C6|9JHgFF+hiiFNn1s=)FPE01UE9Rs-TOekQj_)YvHFhG)a#M0wOwr<@7B2qpfvb4n5#uB7I@Dc=+zMxf|v(q!ALp0+&tk0FHzy}qbMImWx*Yn1-tO=w8LGCOLLjgwo<s+`{JFO|D|B;$Fq~g2^;h6wfET}o=d9aQ6MVDwBI-NVDUH{~>nbK9z{RYEv3Ic=0Dd|i>IoyqgFroXnFFSFJMWb#KNhZo}Vfqt0gBjYVN^O$n6hniA+qr|{pX``1Ue~K^HX$7V5D`mcM66UZaj!Tv9QSq}dAo_;5RkJ2`WOTKmX?@lu)oD#N@PbqvYccAg+juAEr7wE#F;di{BPQnxzo6?K|u7Nu$eru&51>F4r6`Xwv3c>VRKXk9j1E@u;_;CJFG$<pYv0r==kHoc$;D}TLSsLpj#5$JP$x1+Fi6_1LG`>W+2+J?W6wgG=(@Ge}W=i=(SIZvczP%3Z)rgp<T>+`R%lQy#|W-?%ZA`pJiZ~7pGe?68zPfo||;Yh*-mR)#pR11=r)Sh8SBeTGJA9(~k02X3hmeQxV$&1d2L*r0`0ihrimNjP5JMH;nR}At!*ksG0>eAyZ!K<JFwKL0WDP0di?yBM2RI_wRCO=$j~Ks9m7!KsI!KJ(ph$iu}2J=;$Kl$eqh1LS82$QY(b@<9+|n2cgX8Q&TYWfqr{*Sgd45((F||`DpWea!(<ZRJxX8h}7Scjaqr=4i!+DoeVdFhc8h58F~Z-Q`T3aRu&mSz8KGl>=|E*Q;)&i8v;g#;F|U(Q_TIze!WZ7zXCQp7do~mtzTs#u0Rm&)nRaLA$DxR<KWW0TTnr9uQwhqOf$^sk#~s4=~|jPV<BI8E5pbG)6dqkXlqVo19uVKaSOLkhf)EuRnFIY@HG$#2X@S(nBL&PFp70O>JM`_@SluK{AeWKn`X8djb+m(VF(1i_wRq+%#tG46`bHE!yy6n9VnGyTp*^7grU>DlvFu)aLW(n9THKT@+ezSqqyK}zY@y*M~icE8@Nj=H3jc0JXBQS*977sKG>WcBcfkMKab6}Ml)M3Tm&#JZb-!msfh0ofw(o;o3&c#XF~}+L8Y8^{erssBd?mV4je6C>>B*tCwp)n<f;|g3{y>Z?40&d<+_}-1!QnCH7g+TX}jOzc-{&w$we!p#aBC-QjrZ%v?){ju|e4qk0aFuc;o5sSYj*Ep){6`uP%;I&fovow3cB%3z`>Kta$6h6Hvuu<;8;K3S}J(WyH6$m3=%ljY)^5Fu-p(?yZTXa1~1QKo$q(nY6k25n1ybJJDX9vfpD9sG8>N@trx3>VaSPB}@kN3BS9?=X?Xn=FU<~$PXj*1>t3tv_Sp3&b#i)DqY^voWQuOt;aKP%SxncFVw_LlAc!MKS#>XgW!#}$WRA-T(FTE_p~F)jZByL=YrT<+ZL9wxLq2k&0t2>a$T{VEZL<{YsSo$^h<n=Sr_j3PUtF?`GSef!p2w>TP}S<;NeR&6r0E3v-&1AD{EFfGHx_wME2u*RNG^bY}^w=XGlmYJlnzZx(d1?Dmf!8vWilklmexK5=Q(P8ZctJ4FI>ZL4_9!=Sr$Z?MlA~O%JR#n1K6#MuF9blvL%75%Arh&N2%XE~=rOES(Y(g+9+K9X*v_W`%3Dh)Ae52oaIO;Z&-we;?BR<84<)@e&j;)=s$ymV-lZScnvcW;-S3e{|3Y4~5|b^*Ku^>k&!B9{&SIQ^inAcw_t_cuk*Q@euq-^~Cep3ihZEsHV-DAJE!JZ%B4d6ykr{{}{G_R;?~e_nxRE$S#E|^sHW~tP6~(Tdfju7((=d6`cH2v%S4Y<Vk#dC;=pEh&E_aU73QwmwDaZ;|V4XwNHt1jEp@WGRs$V@Thb#krXxyb-UbI5r?He5R_||rE(9d-^AKRAcn;TXFjzCNA8&q2Fj1}K3>;b$(paWqba%;?Ce0GONEH)Huv13NvSxh4ZOCiWMYPjK-5N)yl_eQH-oTkiWohYY&0~D7K#+DbVe!~=;<6>%vFf2H7p338jotn>!qYjY1Qj6{+QMs8_ltXblQ-zk*f6(+k`qqWPb%gK2|z)A?ye<QKu<4JH+WhGkYqAWmzF0+hPbJLm|*!VcAeJJJ6xaaoQ1F0kOp*PC#-=gxu_b=Lh+4PAp9Xp8AO+`K!p;2ts}&5z;&M9*ys<C;Gv691)t%huf2!7crNL$^5iq<)TX}6U?#mG)f+`4kMc@^^kd)!&ffX;L6uSdE+?I@W}4)RSE%i#mSlpgY;$dgz3xpV=hBmW^C4qE}o9998RKy7E{;5hY8uLR4W<uf)--{!G0%RSj8?efrj5}9Z2~hU~L&g4=?`NN!uFkbP>Ovi14B5K0B<{+G{m}tMIT$sQ(CF_N{}3>t7o60YNfD#-e%1s5#{~v_Xsv@?hmh`5Gpp%#Tk-@8*mwr{Ul?2rq}X$&1pq62!^_82UHI$)1`@jldq!xv3Ay_U*E<sl?SlEI4BEcn#E1<6tj)h>K79g6ExeHa6h<6hm?OhjP2fEFLxOW8|omC+y(f>!{2mcO8)?N+x;V{W7Jyjm26&y%LxN2*J6plg3<$Jrhf)feZPB=*QTK&hcW1ofK5EBs1_`#&StI_dCXqvv;IuZ(+=y0OZ^FAwa?87ZZ^Dol)V+pxb=PR8M<b5x^Eqf4(I@Mj|uSxQB)|6+SjeitdVxoM$bghV4+q2MPcqw;ENSJrW-Z5;kRcPW{lJLqx*2Y6UY)^?Xu7Ss0=nUPTVr#nT=-t|twvdMjHcRNti^{%t6OK1S<fJz(hM0+9OmopRyc)Q4(yz+l-#HBip{Rjm5KG;(pvgbSB+eH=VNZXv%iV&j*rffq9$NjBM=dqx0fn96qO13l>zI^a<2(Ku|n#h~pCFh2>b^U>iMdyN4LJ8KrFt8PBT$GP|R9hYHbU^3h!AHc|^mx^C`>8!u|qD^JsvVO*3@o_XkkL3x}qX{#6eo0=OIUAr8?Lbup?DQ<%GP_|31N(Q;Mqs`rvIX9+8hxMyP`9#+<QJ+9tKq;p4*`<6(BYPjb<Jx*)#}-&7Zxj^$_`KphWAK44F%m+x|*z<41d{Y7XO@-w=Fj`t%<K=yyD2;3Me_>Km04_oQWqSo`m`#$Q`J`&E%n<vLkV?Aznxq&^1A!7=u6fW5`_K=znZp38wTamrt}$G;VX2V+QPibzvqGCP<z+6LPhvjszTRg;bPy@qm3XOo_6NZ1&s|-*|x8&$B9o13vdvuviN9_yKGPCaNJb){$ONuw$+P%4jvK;a!Vmx3BZ6he-3%1t_v_^k+5Hx=#qiF6J+EKTP!h^)ob<N0K0Rwf&1e|7#}&p6nVH!;BI7Ko)Na*>YSLs*0=xy{UqO*X)>l`2WSvx;`p}QOYhi-g~fdBmG|~%O#o*G@=#^Pxw1^=Ht_+LdWCaT7GCfh(P2VEnoS81kxaUi?WD*&aT}kdc6o9XW0(~H&-oY7cFDmD(BTu-|8qO#~UJ+;nG)0-(FOH3A{nch{Ev(Vbg<)NJDFKIXfF4=Y>5qtT~|q{2@Krxs3yfnddNn`h1yrgpR+3u8-qGfQ|!dgDXXI*h`a<)Cm){GaZx`98(8MOFJIru~8ql0x`t&kHiAt;=ad|%9O}*@Z9~-Q%8(aThgzCr5wLfSh|ed&Z{np29Bqeq-89p0C^%7<}_0N;Dkr=WHYO4QE*5BG>T}qPC?^!HcQ3~Qk84jAuMmN5P{X7IZA3N0oHl58pZ>s;_DbzH8qyXxd%}$s^?pkJ5wIFOhQj75xI`5zb{Hh?q;9B7)Nh-Pu_IR00a?C)XmJ{bbxW94LSp@y%`CRYKQCiv`~ju5s1@Bls*9pM2HM7AamOQ3;>)7kRYtXs?%f^DMwU4xoT!PxmnCGH9U*#?%tW;rX;f?W&(tz;6TCvy8yiaw5H@vnNm296D5rbmRVG;?K`bQ*}1MLdO925)A3_(Z;c2h#sxq_*fc0h5J;jx1@%VnKTpyLCsG`b=3%(0ftpG3k0fln8grG_XepLa#%pJEd8wrG%72R^b-(RR{ZXDLjf^q@H@ecf=mtysD0+{DC0Dq*!wR$Nxhhj+>QPu{9q9uF3!zA%kaRBU*j++$J=wISvsBf**i&L~Y+sq>`r2?m3T;2BGcWU88lW54o{#47!B#{hGz<jpi3HiQ*u1Y(n6|yPUU$b(aE#TRhUml36BQ5<1`HII#DM~Ik>V=A0yeOKfY{jc#-3KOsSGEZxX4m3zkva2LGFQa-n{pzTPTNh_Or-Sd`KN$&P7pt5sSiDH<fkwb@J1plp3s=T=TAcpYl4B8{)zJZktxvQcC9+Jp9`CR<1#)haFCrLP>KaM`;IpRZ%$O|HDqEGNoyao$b?-ib6AnY(7Uky{d4<$r*Ev;jm1~(m{^c7IVkl3wK8Ec+on2=_H9jv4yF`CY==zkB@~(t!18W4$oevEK)gNL_NCB$=I_OHbk=h=~Dyz<&=1<)U<%0jT}AiDfRSmfX0Ow+IOdW^?oY5+RQ`(PK0FIy<Aa@;d_{zmzP2J;%lyJsvt+vyI;<diy}&zI3DUgeY5>txdQ}hNL}(Fg}imtv!7v?Z-U|s6mmn@*SjzmWfsQan!Qae)$VM1x7T8n8n$_IH9!YC9nx3Q1d^qncDDUWX#tz{Sie8h&lCz;ra2?S+DJ?!Y&ypIAQPth>NDjQX}V5ncAu-dg8M%DrnPtOTay2E6mj$-?(S$&e9Gm|6|bE#^nOw-zrKUS3BnR>RcirDCCnAxDyxO^Q*9$WIF-<!Qfe*iKzUWZzSuGK{Dj%_>hxLVyTjTUOJdH9Lj)07EiZk`TI=?IW-Vo%M&fIHtJB7`S`{PIhIZcRZ}IiUUf-#+vOX-~if{aQF`bVadyVO+q&bV>02B#xFaQ`BB9Vu~;b=e{4udq64`gA-56cn+$->2$M2yEM8X_4-oI!*cKrjR&nl=DDRwJVBr2;xRAT{D8Lv7lf7SJ*WJm*Jb_&OP$zqH6`0QE^OiyE}j01jQrqowyCb;I+=>Q<g81fB=pfRuvwhXk)-O2jV%S&Wa#x4k@lTuVoq`xvU<+4R<L21m@)bu-P`BGj0_Cd0-nzv!h&xoKW>!t`&e6A9uSYHQdl`Hh!OPmFcq5@r4?g#so>M@|0k>289}k_?@bb^{K(*EC7Ba|C#0lJUJXh0pWKV&}AMJ{0(qEF^B=gsKV$SYEt15*#2a<O*)};Ox52iIZGwc$5*Km<;UWD-fzcp7)5=FqGxIAlS`AvOaboa@L!!2HPBuvYACZaCKpY#+%#&E)P7TMv-uZ?PMX7Q;NdhFEC>xGMx>z5K72R{^9i8wp=|DhN@d$0bP8N#g~#Xkd$>Da2?IgIcK#+7+qq8Bz5_?-qasvvee`R6o`fs4Y0#JO|<r=mr?D^FmD{&l!KBMFp~y*Oaj7o<6DjGM>yMdFC=+oS!rVkp=M(!soe0CMf9?{HJ8c_bw8?<w}h}l`s4G^2BF)Q;!k6hW{mXnq<JB2Kw)R+6ER4bJbzdWBMXB7_qbl6Q_E4}Qh0}Z>xdfNL*dFrq{DQFy~2{R7ZKY<Z2;UCx~!&-+5-1}t_10vfPyHtKvMi<^O89b51HA>5qK$xapqo@J#HQDH+!#eLX#mN8ynVu{4=6Ac>Heyk_pi^&7Ah;NldQtWAgL8m*ee95PIL_KNV7TwPICDFQVWV>m!TNN3-g5@#ANkr>%Bo9sC=G@1Xn1=*H;+iG_{*q_D9tI1{_T-O-?*?PkruL04KN+awDv53aKKM@Nothfk0m_q~#KLZNk*Ww*XRvD!#McNQTCtCh>@R7b*i*OId#naB~Aw4+Opi^!2ittUdNdJX-z43Ih2+veJWk!Ks(_Sfz!Mjsf`ASZJ$of2&E3Zb!S2qZ3(JYyKhOVGwSbv{Kd;`fA7&7GC`TKBkx^%bI7es7jdGitC<Sq5%Ua_NE!+|#HPHl&s;<<S6X<sCYF_eJtgy43E8w$S1{#k5Z+rs_O_c}Y{z%lWk)89Wl?|2LIJ$8^eL>tQ8L`%LG}cvD>V@X^GL_om8h<R#pg7aom$j%7b!wKv*h^Tfe0XQtIgMl**EDtVV`iyJQjEaES@I+d8i0kbLo91~Ei#80VLza(4<JZKGT?Cj-0BaXQaEr9v~3?8tyQ|KCE%c(kruHQq1R@4>5iB<Yx54;UR-AT+o#EUdDAa(BWBd1D;ajAaf&E0=k+DC2yI%xLEhVIpDv!>saJ^1A%bwu?H&Dj_x?`(we8mYdlhLKr7X?tc#RngIPW{K)usij|JwI+UXZ1I^Ym1q;k#?j6xZL}EU+?Tn}8mVKx`y(EyEL^!(<)y2S7-}d)mVngC_!mV&<?CeuU8b2zE&(Ir+IxV7!&F;j!Qq7EL1-c$AL3vP01RiTq8Qavu$iEJ(O;s~sS=H_N^v@aUX{wQ;)nvQLQT&AAi_$9$pyMstd>NwWAj1QTQ&r8leLo$A5Oe#BXKA*yWi3=Vkpdls1B8wV)Nn20Bv}?IW$~{8`17n#5`IbyiKn`Q5gV^P$jo@daLMh@Wuht3Q|_oz+N_nt-rT`89}kZfGPw1vMKh`nTLD)SZVHm)fK2k0+o&sKPYf<%Ky`KzP;YkgMbI-x9*!~6Ix&h!=p}8Kai@VI*i8H$_IM%JcXgsU;cTd$q!MONES-WwKUDLE<>LXix_rh*}Q3p<wr=~?AHvaMbozqarT$*Vlzrn;WZg}wB`AdX+>j;+y|JFZ7HDgZ{`fm@z&^0@FaTg>mY-7HQ#WYevxB>H#1j;#Ft|a+<vU<Qc<XpXd+HHHE6>LZN$W-py>=5h2@#{uXz*40P?7)7u9<Nn1Tu1IAK+8lKcSwhDHuM%6o)@53~+ZTHsS2Oi4n^z2Lr!06g2Pzo~A(;F0D_#HZ25gE@j!16)M~`t;W!GC3A+qKxAAao%2IBg$W2)-=OXK5_8IA-QaqGZ(KA5R-(ATdYD&kBs4(UszvX1Y~KjZ!eh74+T-=1PEMbAP#I`BTR{zl~~g?Z4jhr(?z*R*cm(sy)93Kv1zv1mrY%{cmX@30CHPr>a6VmeS&SpTv;X}SBNjYcuoF5A-Fbv0o5Dk5yzyW39ukGk<7javFDiYuZQ0#jlu*bkYdPDJk0YiP-9YfTi&X#w!*ro?T;ZmZ-vk|M$*l1iRqUJk9Ez~R{OJdUkt~*6Z-tx=_d_l68AkC&k;K2dZY68uq^SD%W`%6R2uc&4XP^Gl%j`N395YUWWbA0(B^4D6)k4QY%{q&-<ODjFJh0Qy`TltJZaeklDv9RL^eyJ@*ODlqy85u34hRKVk^nY{*#0;wjKQ;nEK^wW!$Zm0;ADi(y4tM(8uc%Yd_Ox1>1xs-^67+iwnBLg3oMf!NlOKTRtrq)t&L}#>-_A^~wGH2gq{S-MEvgRxaOB^8r)NbL6s&r{5WGwG0c9DD~rJFD?q@G6|wZjQ${8%p;WGDc9z*q}qX}B<9=zYQji_lYjG+uqpN-oDL<#pDmiy;eotA){uPBi96r8n5GEL`I=a~fjrY!r1A1}#2%MsCPf+`SV;8PbV*3hf<j4AXzvZ~!Hhx&N9HJneD6FxGQTfwvml1Seo5z-6c#RJ&4+H@;e3`~<JG)=XM%!qG=FT)nm^s{a|Kf5esv({^f9)V>t+&XS6dpyZS3l_-xS8b^&!_h)VT!p6Pbs;viV@Z=QoW7h$q2a4id7UyUw4q&sY@YH%;$G(kobcci-kCLG$-x{pL@t6Z4nQdRGiqC)D2a*Cu9(#g~ORQa1iPatrlrsQDX>r}-1uREhLpjKOmr%7oI!r3Hgz8)+BC&9(pTLxunkc{0oo;!G+3z=eV$_{2l*+k{dtz<fGG^gdz~f(|#i`Ig~GG(6HM08gjA+d7U6r{+rama9Ah{UVR)!Dt7lLNg|p4DnS*nf>kJmCn&I`5O75G_)HjS?Y^*gH4p^IXxd=SEF|^6gcfeAC)S})n*UEbOfJVIo?HFmTtE4xRHHBTzJS8*HyMYlxpRd38IVBT1-}so$9N0TuH1b^gIr*;VB@`$}(vDWe;;I5$_1h4=6tYjx`h$rKIJLn^IaTT_C6kA}tjCwYScwo?RIrQgPS`;~T7Nxpy3<5DV*sm_#HtEPA+yq>*k7itRXg5zhjDAA#7wP8laQ;zfnz<O>I6X^!{c?re3Y>zu1ApKPNaN9iTc%g)Ymp75pr{NB(mCo+jH>AXJ8Ike;28jUKrEfJQVcK|I^*lw-qP;MpJ$-+&U470HtBwYhx8Q+;?NnR~>0;}EK6ud0kxD%TyhbfSu5|2R=kVYBipY2}$CwVHjF_34kSpd(tm{^lYIan;mnT&yf=u;6fcA-U6`){fU-f?aPWkT1x18`jWs-<B*GE*;^fPa-Hy^l;lU#+Gsn~h)x6Tw%eN9kusj+tK34ahEkY=zp;K&6ZfJw>3{zjqMFtat4S`yB&%5x~OGWqb6-W|D2qkRCJTy}s3Ysj}F=7h71dFu}p>E5UQ`1cB6e?z=Q6$G<Fo<08bD``2=|H7&(SZAjQ+0sQNU2z@$_F;-#+oD*%11psXV#OzzYo@fxz;fbWPv~a&CCf}KMV25=ovmGIK!yK(A$PJ|)dxTuVvycZCDjG`z+~mFm^#)dYXNXk~rVl=^x)}rL;yi$NMPRfN{=wYsQ3EU&TiATMrWm6nC?S_-D4s{9K?{inGugjvJRP!Q<L(3Q#F#{H6rf{;dOaw4#x7c8|NeK>bQ#RWT%R(YY5wXQHNWo;W<njesSKu~4(6pE8?2ZB-sLrpvD9goJgVBuG55H=;@V)otiGKY`1wN93SKw~71drv1$6yKZ1`vzZNsOpW?JSOA&mWr15n+9ufpHCJ;PbbK5o%WOw$d2HgG@?5;$lK>`t(ZM^u7q2f>06OJ*-znw=ld1ySsY_ELYSU_!nr6575uL&Q=FNL+JEny)Wy!+7$b)lBAxU~^jjmM2BGvM=Gvj;tYw+(g|UKwL)upRC8+S#HyMpRwQ2QpC|)-83s`MjIkH-=^+wR$qS)np8Nad`w$>{xU+s@QPWyZEjsR$BmbmK*W{UweDm;FAy?o$6n_kDJHW$)(5M|zmnJN6Zx<oPlQP@w7Kal9LdQ;f^rACAp$&^UU}nT+9}QVFe6Tde~Y6W@Fw{qR3Lh@%(!Ld2b7ht<7v6~>?$l>M7n#gE{GUJ<S54I=XF~di;8Sd%(J*U6(?cIf+@^gbVp|RfHWC4>TX~5HbdKIL7#``N;#s7HnbXm`JMSR_z|p4lP2CQY(0`|HYS=PDg{%SD0p^4lQJb8!6jk?9%7Keru_uj*vHV71v4Q&eqD}(bfTJ{IhgTq2g_XXLuRSXGT=p`f5kgcXUwU7AC|1zcNtj96!1hu4m8Ih^Zp_X>5%v%g^a{vD;#7b1xhOO6q8uO&P3>_!bTQRbw|v@e$61eh8_P0b9%kry`DGSC$bN)0&VE4_3${Ji4bHj$|gkuAjMj4Vmk?JucT$nVm!5VeWr|NO>ivl1KZSU_@Ajbu&{M)=#t%-A?39m+)gTT5Am$1-Vf&_4Q=25AW|9$bPUey*MM4j0B?-XTt$~pSavFNurE@QA^{`B`9yN&RKBK(UV*`iA#5=;ppXhcPy-HpCrJ(YHo{@ee-Fp^opaK*D(vOO!O>lO&51&&%24;*|Co|`M+2ea9b@-qs;qe^<*HLCFSE*?4@a)<HdZf60Ggl=an@w!Z}Y=ca^~CGw5edAEYO%*S)6JFMxL_oIt7jYB-6wBB%lWC%Jctk?dQOr6q-QE%;1YrM>9o~n8-G4*ir8@WaZ2OBZCJxDim3cuQtN~Zw>5T3&}A3QY(?EN^yQOWs^%Qw;{Nka5dd)$-?n+$cD`&8g%5z$I{VVEvSw)kW}7I<O1wXN^hdma%A~xl42<HQ<4l-t6DbG01r@XWJZ8rnp;ufu>f3=StB7Fuf?r;gppo56$UX@+@A?yct>Ud?Y$&zaVeya9e|=Phz`KgX^@@%ltY74$!qNo&ejN@J$YpZThwr;4sB!EmEF@(?al>)C<QG_k>+}c*uz%WkUhnk#gy82rkv?}7L&$86tSGC<yf{zpbrU2$?&8Ujh{9uso+hHly0no$-dDknrDHQGBVK`!OOK4k{8}5_d|QOab$Elp-rfChf{`;35K5W+#k6jx70VqzB96xPOQ(Z&PD2A$0UnF7u{YyX8@r3GAo)&T3OL5ihte&NIruU-qSC20+=+8gq_%N<-#{UjYfUzbcr-%v@7?R9``6(t+%8$Llz{BBHpz_<9E!b-3aQ{pHCYq1r;hoVN;_TQ1dFa2cI@r$xcDOr_JwJwb5ShY1@X5?~*Onh!NlZo}?rZfC_C4qMTM)aVeXP<i}-vq4(vf)h1?R6XwWLEaxL7N%+Xe+KG(V+wcY>wHw*d_<;nJnj8MR>POL%&aodR4ZUteBcY2y<Fn0*MbTD@sx*tpHN0!QNB>`JD$E(o%=;S}*xQ(3adqsTD{3>Qr62Nz*0VjSPGytDE8$UQ-kaRRz^d<D;lPQgUsl*?W%&;|1#=ZKG1~x8e;YooQN&7Ro8+Z+q72hXRh6M&o&1PejI&8KpIaHnMR=NX>${)pVe$z+bCzZq1&%Z(-XgnxoERnTE7LWEpVnzDsSYs6w2|&|54(u?LmoEL_s>t3U`tN2ml3m4W$cI_%;5G_Mn0~<QKRsT#>6;-#(m0V{W2+4RYYX-VAhPNMx;R6WwkTUHV5Wq997pr*3SwNx|twy(WEMv;admlQNVZe`Oyof!bG@xZ9F<&;anq#kcNbxEkh278HS(#S|B}w;Gu^&<etp^DJdVEb~Hy+nyy>cL1D60u%jasr?DFFaEW$&l|*A0Ej&ON@$TJ{5#b3HIcP*DItZn!Re6^%I~PG@Os3bb(ok>c-;_{upMeHal4U}>WqxU(Fys;q9)#|QChM8&62W*NpZCMQ1()v$k)71@rFVj!8PM+&xs15f)h#@h>G4Q{rT^rs*#6-m_ON07lF(oyGSTV~P*nO$401H<KXMHDF0%LLQcY;B7$r!&fc*Y)ZW5vDX3HNAv$0;mPvlsi>D@7jVSPd;<)@fFt4vlc=dVEcz1l4)qcN!?{hG8>g(m<CG4%0*13eHFX)H)iEw?fN-1Az*z-uS6v|hj@=E)yvZexK9Vs@BSR1mC7?zl8u!5K7U$zN#sS`}u-vL!Ny9@R!f?GfyZj5UIqg~b}29cIfG{Rt0~?wIg>Uz(0&;(i=4GJxV)btA=M{JHkoP*Uor1c`*fF~hYCrB+dYEHOn~c#($#RIEl8F(~`|iDDv==Ni@A$nsby)`b8o2>6uW$V3Bu4?p{8&Le9*X(KsY2M}=>!CCw?H>@hfL=DjVm^TX)waAe`{xRq-Ne;hT?NVXu2e#sYGH0}eod-nxb6^lhC+t~1n1M6LQjSj=g#UV6=w|&sc%4bd*xZgslY?Hq*Mqcz(6s#QKRc1&pzcopn(EcHoD5RvtL1s9_-V6h@&TNjqn{di!REq>)W@apG^p~cHQBUJt03jUYw2V{Z!1$5^A@^juI8A`v>;Ex6*MO?t7xxt+)-1X94ay=ahO-%A~wcQa$pWt%>n9}J~p8Hh#_?uq-S(6Z=#v8+(MXXW~#fEQsX3No?AXp<5X}ylA~j<IbJH`?c15-?<lYp>Bk&LO6M}U7o7Z-qt<rf<^0$sRHTuEloMZ0sLCJRKF*x86>%#Gs(hZQ=P{ddUB*l<1Bd{HYVzq^JkQ)x-7%RCJIJch^G>NX__Otlx;+SeGwY~$6v>@0X->`;XO>TBQVNC1f+E*^WS{M*Zeuz}fAa|e<i<_Y_?kVJQkin;U(txpWXXgg;we6jS+C%aFLU~(tq%@}Krn^{8WJYqTD>LRh6SL`i0P*^zCmqM1Fk_rv!5VxQ1yJ{FMK+4+GfX2ZDSUd2%r=!Rj3Y!*A}xf(b^Ottn$mcG93P)RTMCfDnnV^^k4(fz!SQdLm>wLPe@BvZ)weDT@`Vkl$y(>1w|YVh{7*+hOGN2<js6wN9RpuSTn{qBr@3Uvb<>|x%*x@GgcEK5zQ7nQ{RjP9c<pFjg{vqSGbj$WI-_dMe1&V9C7ePT!GQ3I0d51NlgQ<g<Q8S<U-mQcN;oFW|X0yLwFs8M!eb8h#cGE`bsdwl+sc}(Q*zyu1%7jOi=ZSCmbzjEr1~)E$?(9Fy5@(hgfy_yrYDry4tQ=r#rVww1*O+l2iJB0uE+FEijL1esT%o!R~v838!2)>EpV)DhE3u<<J5c&SWDu<bAZdY7SC>%kdZ-QBkChN<_$(%P!dCZl?Rm=95}Xg(JkW6kmx>c&AV4qz)^OSG+BVk!{YAA7zB?2XsF><(riWsrU2ApZ2!wCX^I`yS_ats?re*JeqJF^D8UFj)+RBl2U}9Jf{sg6zJJC>r3ASKnVXW1iUassbFp&#sYOTD>y;cMF!8t<q7Qx>lTF&mD!t{`?|bDOS@HGnc=ICR0lBN6Cx7Rebpuhp-h=NYil4zv0dJu(mBoQs4>%F_f|-L+8#;y5jm%55fg#xm1TL+COO#hAcg(D54PlUtq~c7-cT{NAEL`8g0?0@+#?OqMNxHVjMkcd=sL!4)Pv*WV=V6FTh%5f8YzuTHcu)e??v{%+8Zyo?WL-Cdx1L2HN8MtRZ&2-w>r!aH%NGWl|%OC2+%T(kdf8@oWX=HikF)Z_U448FIFzweoIt8CRY$3VlylsFjf_Zo!sw+oOWhNxzHY+J(mt69e;BsUVuY&hFpQcIT2wn2xw5#z??r%r_#7k_PY1-oMUE-pQ&k(Ky^z^ZjrX;x8P|t^=`x20FI|RviHpv8J!N5{7Z6&!6K$n%9Ky&S+5VxyqGjFo+E;Dx|h>^U?-3FQlF+n*lU4&wy+flw@hREC8AzfgRD_o(pm)H4^Ku~xE&663@TEac$x8DfO}c$^FZAYjJy=Iod&*uNHc3OT5YO1RSeWK(Jq|sroTlCPMxxes56@$*f00UA7u{{oW%Xa-&XEGH1Gnx+|A#HLE{VH%3akWA2Oo|zjkK8I<+<VDjTIccfC61wAgn5qJo@0(O4!V#(!VDkc*O$vyp7Kn``kl;tz=3@8VR8=d4{pOizA_{3swCi?_4(XYnGVEAkN~tf=gnr*InfjcL<{Sayf%Ws9|P?GteN#v~uKI2QK>lK_u36APlDi)rQmT==WFjiDfu58X1Be@4SLxxR}${7~=!qy)AO^fXOn!K+>{tw9B(tsL+VKKZT~NzM2{7Uewo!e}ZWN%Rr4L2oAyPZVae4O-lhYVwc-5l-+b(}}lTm7;lh_nJ6#`ERJfM$4?w*zbX>Rzx7Wi5U4QUXmb4qn97=&I>;ICLVz@B4%tA@8kz3e7}o0Ue8Vhz1MnQNndUD(dxn%wJ0q~q}_&?Rog?xK>-q?OWOlBoUik`B*Y%-lUw>JyDXbV#cELn1wG9BcG)#iLv1U>A!U112qEIpq&%xZOs|YxC@b0xidMsc`xDE?d`LN7TrSLOfo~n>Jsn|MihyIqbGkYbdf4!fFJLmzVB_EBNh7(|3CI<uu_&H1CUXhMyJaCA$})qnWHE2`2pNOUqw_wLle+DUOipARBErWQdR*M#Enxm1N9kiLENOD#x~@OGsN{3tef3p>!Zh^dzdJ_(SsP%`g@S(xq48m!0LMEnUq}=HyJQP1x$1CgrB0O<U);!(_rUh?T@wuAJOuKALV?i~jzec};p;iIT19}eSmbyBCmjt>>;UvjNdlNxSmbzj0)+V#dVfHxDzp#`{K5LIxWVE25;x6(is5Rg`GqklubWIvv{LF#HX$GYsYRay7yvZ+@)<@Pb2cM8qytKlxG)A0L!`%@hXntMS#f24`8$GJm9dbJv{~d{+*Zo=4(UC?Ji_Kx&VKqYrtzETcV>^XFK%bX|4rW$a}8*x-|)bD=VHGU;hYp(NW~#PTuN}j^J%>!tScLH|EfqyHk!VFGSb@B{E>UdFdOXzuH6(0)k_F@{l4U%nA9Y~#<oZ38ybe91fBjNB)-FPULro`PKeMs)P;aTJB}AZe?x!p!&>6-gBDTc_i~)3JUsu&t(?C2&q8o5>7qvfP!S~cG$|PY4M~jU`8&@eM!%GQ$*xGQeS?%9qPnqoM&N|NP|7&wf2;7rYtYNVU=}b9-o_$^G%ufg4Iay(T#C)H703D37Vtco2n6m#I+9hwAc4xmwp~LF9Qbo954SFw8Z|R`aU8lJz}$WVJ_Zbu1m4Uj%{Ww4^CMRt71#joj|@<=j+Akk8H*YGk_=>ab&08QoaaW`U##8Ju5%2JN|n1)rLcyVpYN9-9ztiW*g|m;X){qQ1fdC*bzvv$w5Bk@8V6*LZ6OT?2~5okd#4GVCq)^v23g9o*Q4VAL|OLrSmKPlpspogvFRvSW&`1pz0osQl?R_vqjT`UnlaM<2=W=B-9AffKynQ*zp+0P$ORO}q=%pL0_s*50~BC1g1iP4&N;f=`rV90<)zUbJ5RMp=TCIm9UMa6rI_K}gLdG_qLKwCm2-VH9mX)E#@JXR^oP+O1QjSe<pSoROT_xaH4Mst*<|s;Q1}mzZDy4WiVpw4i9EZjgHV93J2*_Or=kNiL|;0;T-SLGRY2uefyi1+nxDC~+&iVSN1a|Dv;&-&ZD`^xqbXi2d_%I{lXin33D?pgB&!Hd+~JDWtOya*hY597`#f-eemwYl9(h?J121M`<?Muljjgg<9!n~p1WcO%#g@W)h@s}(e>#GHX$kykq+I!C{1CkSc%oDmvHh8PhZsAS@F0iP&`UF<O?e2qAL5MmMtY&v-fcr5xkI8F$-NFX1uzceeHZvtH-erPhofgln()Jk<OHR!9nv^3p?H2U<ab@TZ(wmZ3ub7cr=#}-q7*+HYDTn_V#Sr9NDoNQAoGL=D=hiVAO<bb>=jFy!{bF`39>)sm|w~aXbeUOH>}=X&DLr|o)G>G?O)1yoI26KKQpN3Y{9XQ-YW7gf;PYc922}QLYfz`Uo4WzrxptGDy3)BQS<rDADtl;Rv~cGkfu7i=E`ow_G)Vro3<G1HC&y>RQkjZiae#i!x%~6$N-lHHNl^fP4WOL<^jcdxs#PXdlPoebHk&+fef6$>ZF_$W#`G4j=brV|9dTTWe`@a7H#{D%^Y>45Wa{TTAO^}hGCKwYKApJig?7PYHXZQodX2GK!!9V5GEcNq!a-sdZr(E)iR9;xVXyQE-5tT@;hlprZ=CJ2G!{ud?l%mBJrgYry5X$OWuv4ONjaWyQR-iD!y0u=nW#$5V0XN`8gJ{nl{HDr2fEqYdJ9G@qmFHILte1VnYZey4AB>NS_lz9)XDtK-xXZpZO$pI_Ys*KBz?fnO2oOpG#y|joW^MAu!2FhCvM23Q1%Nu4YApb%6-Q)-%SG7o6GaRvVUfhW6pf@UHzcpLpfr0xRu~|H$9~4-b-d%p1lx<HUV4!X^Fw1-HRJ4KtD7%#>Oj5n3ie3&AemE{H}X&-eb`!tW{Ig{FuSs~R_eJb8`_4+H5eIN~}5ZJKN7i14)0C!vYa1FHF8h|k`ZYkEgO(3&<?n%6k1rtGMUEo5AepZL_Qlb=<z_3uC*SJ9V@Cuw6)t+pzv{lPC>FR$YGSQW#-MwoX`RWjmKB4Bbu=`;w4JddUI_oNdV`T5*yPK($0#fCF3aa*d8_1bk)Z4Rm#4cs4&(JBU>filmlQjpN)y<#$u&AD|olx!5-l8~#k-E?9irZYn|i&+wl_Z4<gNx5XBmfDQlbr`_uxONB~6+lyqCAOE$wHp%(9Ypzwg^g>^@X5h^8;fbT5NbmQ?ug&sZha1(-uxDO-z>^7M0L2_L!6y4%2r01jD3gWH}!10-$NI)`|aDbcRcKHPgV1si~F7KL%RF>uFH%z@V9yef7esMEK7w@P3-S{JJ=*?C4fe(nl4Eakyc^-U$IX7Tcl9Bl69Sv+Px!hh~^ND2wO2RHE%3o42)!pz8v1bPv%DBZ`5X@`5Lxf&3)?XU75uy$^9C2%HDN-p(vn0trb}ZgiEacoMLt7TVwNV9YmW6iTSnN(!b$i#+apnPbBzh+P*m5Zfk8H3DZ=y{e#r0EaqHzbBu=U>m2ux+^jLUO*U*DefPSF<ohosrX**YdwcgNTu+=_;kFKrLBr`3G-txunfBR_ob14wC!mCP9~Qz8WEFXVo85qXYI9d8j+8r(+$EsPac6OXu}6M6EU|_qerdrGy2*>NJ{^_<zvXBq3?c)O$4a<auoy~CNl0WVJG+%?Xn6SM0V47TG;EGPlIz@zGdrpmxBGN)nXCg4+Rxi~o6oEL3OQLdK<Q3sOmssVEEX(RXOlyVB!vl~rHmLAobb=R(~hJr4g2ufOFQyO?FZXKL$A}mALqesQrQ4smniL>J$g*&ollC`e(T%XhGYAiTkKNU7|&wc+-Hh;nAIpywviWAjUzA2?P%<<b#5kcUe9lO?U1){B?X*R%XRn^-cV&xf7_)DOH7yM1Zw_e<V5Yn-vTR0{Q&wITjz8{li5X4vxZ^{|3ZSTwImk<o?ZoyNmxDMY-^I4V(@7)Sgmv0WAvGvE@+YT$&(ukLkHW&{=>64;cNVQf2-hZyqUi@11RA8lYSA*v;L`<-|Brmy^$gML21;-hJ^oCs?#CytC>$43|>B$H_1Q*-lv1SK^>Udw>BZBZFgIRo*I-iHZuL@-jc4gW)x&@T0HWQR2DrYQ9B45VM<#XEwM(#sy?Y?1vvqG@LT5Nx?dkU8QcA(Mn>XBmsj0c2M&{(dFYsdR}esWPvt`FL>02saJJu4n~$5><Jcy=H8$&m(4Ui9(f&#*V!(%KBf~Q!u-}-?f14L*+Hp<Nf?I71om4184HQAY%~4sHB{=_7G|%HWOxM*}+a4bCgLhqx;rIKms~(TorqI~VjVQVDOzd!UH(XWEe~ae3t%BTXz2hk@1+aQS8BF{FioBE~OyH169Wcxxh8bp<0sSEP!_>dnlkM~mD)%QumOgD|5U*rII)pGX3VXO73+|2@tUJJ;2+69Jhm>1NDO04CGVR^K9d4gthM6;iLrVe<0wn@-ra){TAhj54LEi_{YU{m_EfIo$;R4Hge#MXd`F!ZKES3<nE^3y`Pvlk`>-7O1e37_BE$ZmTZpU$4tV$swk=51)CNQS4n+BB{S^E`GvRFzLhfYGC4=0=hIMq>g_wBw_-)@e(KzGM2099EPv{X`-2a7>S+Pb9>pSal91TJv6FjET01cNw~`~JkOm`tfuN?SZqNf1Acv(CzbS9&v@6nYAdho%2I2>5>gO1AhW8@fODTYCM^x7U?X{a>{IBTLz^W6A3CsXiCVOT$D5dkfGYREJJi#Q-gkFj~<-+O23DXffL9zq<5KNP<*NyVE_#r_&1Yt+ns(X536BA&((fY)+e@kT~j)pC?2tWQ1T!x32wc-(c5xSx~-3Y3*70e_GM}8164E7aYUUIOB|OUtAn&et!U1-PN%bR(z~&qY4_W7njcs#ujSTOyDI!41L7_f>RwK5*VSeRlhz&jQFqunE(F40R%Xh5Fz4UtSJ?3JsV;GaRY{-S_TuEVF0nBW1Nhjjqd1uQ0-yGh+&4S3W;Cc(Ji$H0c>h)Xu!Hbg>gZQ0EH@qof;5SAU85(pdtj-*fQt<YHXO$;z0=;tVltF79wDP+Sq`b4XdI9N-6jNhpGk(LdXGio#slKOD-R{)Kv;~pJq=Axm0%;vkNnc^dYsvBGH9E9<Agdv|^=JP-x5~8T5+@ic1P9#pHBRIq~T<DoN4$FIuNeJe)x3M&M=U9?MRgrhN#VfbBuj8vVZX_gcNWcPjrFsYzGVykQz$7B5oJED8ulhYl=M)wOQ*-?pTrYR9f=DB0^6Yed9-!N}Z~zFM;u!~C?%jTzg)?--WCvKYHsv}9P!_%I}q#Qu~LZvXKioe@IH;mn_vjTY2-22nU2hm=x6`5+o4ZOXL1OTp4-br5^kTFR&Kt9<&o+<Py}^_1Y~1*(SDj9H)b?ahpBbIqAnpUt>Bntzq#Vtb4|uO@C8^wEE)$qw16X(KATW`ub6uHF;6x1m|x>=-@vHksDn_>Ah)rIhpMbDR%S?M)ny(A}?u7-AW76Qjm%8C!;Y&amWb{zEu_mM&Hp8oX$cHFi#RhN!=7mn2Fl=|;1mF>8EV-NxGdTw`nJ&X7{R_Fy)f_VGVAoqwCV%I>2vzS708Wu07y8GQN;Qk5ExY)Pp4o38UNoYALE_bpe7*=qOB3SNg7dPhdh)KrJh6&sOA2$W1l__Ej<(y%-bd@9*X4L(4UIY%w^jH4@|C;{R?Fcj=bK~Xmhq;qCoW-8YTkZ5P3zr*tz#!lrEK4)V)%H*$`w^s(JQAD_6*&(JD6D|~1c~9x?<<i5TTn*M)-xU=N`>!YsU{{A(?`4T7&1txq^j&T^B{`wnub&Bp(v4Dai&XCpLgpF&0;5(sVf}{R16eUxRPbIA1iE}R(efdzH^ae^SwMvIIySHJpU>|Po3!w9cSoed5)$b=$!d{%OB{t+mSrK60cNdcSv-+3aZ&mOyY0E{*m*q7)1_qIZ_3jol*E9blSm*+GZT;FIgQ{`&vePH&rm8YzQ=4c?v=9Ci6)l1WOEYqOX@In7nGHAU*~jj{@1zn<|vhyjnt`?68@Y9XqrR;(|N2{s(5s|E>4A>*^ydTMN0pIp8wd9=WJGfjo<lvzEwP1+&c9CeLivIvt5_Rseg3$ONz+O$I3_Nzs~=Q_^Xgq#mA)TNh6g<svCPLDHin0q_cxe2vu<*QpHu3N(UAlKG(g^=T@n&9Y2^4Q@KIQ%^clOe5rhl#dtudNR*P^A2ZfvnW)}8<8gd)GbcC0rO1`-cg|gmyWH^8Cl|{&i8;X`e!*Opi}HcAJy3xiVnF_oUKlM_ynqt}GF5Fkro_#VyF)B))@}ylURAVUSJd!sK7anD%9nZIoR?G|Mu*}QEDcP+Fdo>iX1eb%qU(=d42*uc+HJ99=88^e(E`FDoA6{)#{S=~dvfngIq_!ZhijXZNYtVaXZqMMQE`+)eR21sn1rQJ-|ibi!8tD!V<5}eGkRh9!Glo|kB1YX#;lYHw&ek1w+h*Gt035pJ?q@$)!)|IfWOUX>(7P~g@8u`CZ^J<qr2mFJQruW;LMG~BOVzz*Lxu(a6~xL`V+@gahPM`4(FfWvbrtn<ep>z!bOj`U~8mw@kIiL47M5i+pb5$YAx!%eyZjy_R&VoIgNhBwAx1>@a}j=%G=p&wQ5wVkz4Z$Nt0A1ET7Zo)3}?iGzzDxl&;j#b!Is_y$h|IveF_e@lSNz4+sQlSi*uNE{O|CFs&7gG+OpO)nr(W{EqQ)L_!Cgu!xTGO-uiAe2Jtpe#knUsqg>iDj(K-r4y2*>;~0WUoNoYx{>r!4X80UU2T-Qoc>gDL`YwQL~TwnpUd|&a<%bA4q@$FMyK+$kL+C*s@yN}|1#fSWOS~Q*5@iIt$psRtr~}RswbE8Im+kMH)yG~E-8gE!ugw9`_bQ@q(@D<)cn!y&8m6%b8fy-xp7MSC2Z>SIrd0E`gGNDXuao*Zl}A?`PMc~ZT9ViPN&@F^hke8aden_roU~AUZtgzJ)PRTIeb$oot&Derqsr!sFXHJ!QALO*FlZcB9eqL$%LehFe3+3Xr}8pRkKP4YAAIoY5aFT5|WTeSYAjpNn%o(CzllWH2QiI9cZOfQc^%78w5EQ0hItX1YsY|CI@=Jd*n8~K#%z7k1U1z$WTD9dImfLD4ZGFe1{=qhQ{VWM2s*%Gom$mBVvT)Z2b`;KgG(5d^g4RndmT}{<yvUi+(*4pzq^;yvmaIqr<O_Mj?0PK<0o04ve_26jcEAu+PAV`3HGF{oCGUxzI}<?Mbn0^IRS<b&2K99ifD%#Q2&eC1?PnKmZ&X5J}|WcrX+TW^ov(AJm};)rpTpw16QbQQ;KCLXt3|2m%FQU<M-$5&+M{5|{Xa$A{0cbeH`dyo}Mz3b0dS6Sg)cAe2DR7c(YKBe_L%ZYN?+mLaN#X5r;@;8Lpd(L}x<^XY%1b~}k8esT#NHFVV{JWLCopjQ_2BF?hOPeV|8JOApK8FE@OkkBbA2!efPaRyFh-+!?REBrCHqC!JVv#@3_$a6p@B6?3(S#l6jQADUQ+$gmy08=D_KfqWyg>L8KR_nS_QsU4`AT~Lqrv{6K0APR+@Ddd83B=I!M5i_kbUNTws^$$C?+~}6&vZ{N#u)uH<>M-8E;5k5qmK_Z`2FT)eYqXiyjbCyDnGp1dmN*oHRS_I*~FMsC4Tq)i~KY;n=h}xKrOuggJz>Koy%FV-$yzr%*Y#viqHIRBf3HA!!N%b#B6B*6SrZN;`4Hbf>@H>4soc9p@UgJFg=L4zcRfF<N@2K=#jDct&{*eT2c$c4nah!MyY_Y3o>xb5S4+a$IR@t%1ZsGCFIKJZ)TzHbpm7rYPhbT4=+V_36Z3TR^A6~zB2cj(5Fop-#8~~+oKf4+-Y1C<bg`uq424bs|JjK3RiL;{5R+=q*&|V8fvhQHvn>v6TR8cI96?}w`r}#psF-t&~;}p*&$iS-vNm_Q3yNjnn9x@0Psf9sbx%}$@r#TsytGB9>nVuQZ-uGl$;s|eLBh759t=(7qWLP+rA-^DFg*H`|igy#I1p4*iEwruhKr_$s8QGJ(*%1o?$fI-Ut`qk?vZ+N{3N4X%Sobrjc|ba;XC_IXUdv`7AhVPh}*Yry_v!L6dHf*Z>>9noBHqp^<hMRr|a;MjA{wO`9R2)nR85q|2>yG%19Ik%V|`Z$A<+nos!F?eFhJ4X_K6Lh3QmWK02Fr$3a6ol4*)08L2*dNW&dx(59VL<Wl5H@$D>`W(!@(YKePRL+yS<i7K3_q_IDv?A>$g-2X5z@a69#S2ofOs3K`%fOu1C+G~5pgBAB;^&KBzg=iDdOl^jKaq5tvMkp`zdgU7#W7GMuC!q{q+f6h)v$t1$b>IyrRU5`6Kj@1Oq2DN{*x>|_Mp5x1apoj3%%pt76?@lo$v=m!i`KnxT)vl(Toa;vJTaHd#2nzf;HY!n$96l7f$*$elH<K8+Y^?w8(OiCSDUzDeA^7vq&}SIEq~|mtSBvf#%3xt*w#J$d=wa=YJz<25Wb-8|C+ZzCbRPTft#kg(|ofx>G^)C=cuxo*AU-j4kw}*n~Q`$VrzSNYnO;w0m^AC;^f}8D1tbiZ;ZbZ@}7s+T0>6_Qq`o8z#5@=z=q|dK*c+U@Y;Wo#Ac$#B4Q`O&amuMki<oQJ^r~RRBbyIvGU=T$CI>I8+s5E~93FUFRc{^7%w;%>13cwE8MuF?otz?#v5%mr`vKSkws2*u|Y|LYM5;Ra5kOkPuzqakf<-goq$BSwI*F#US6RbarMuw>2mf02F`*i0^=VVi;cQhbkoH(cq1qS3FYij!u_=0rIg<it4bl504v&V(jguvI`W!U@iLC*zF$BFTZ3=ZRyc3A34sGg8Ao>6cAn|lixxH63E@}8o}p$<(8<C;^kk=#iUKOo1+{=ATbSuBBgI7QOag8^>ZLiu?)|J3=}13=g@}#{LU30(k6*Ix%#)R@dQo(0Z^P8R|}qiStxGYsf`tpAa98+LMdITf0FYrvlv9r?HpdiPIO3fwr6V?F`C?q0<{8ZL60DmV4-zye{q#^BnB_kiMN0c1de<d?vtc8yLW+w=0{`zMfvz0cqqWC>3)yD<q)ez{4AavV0pV6?rzvPKI>Pg9S#(g3XfKcwPRVeCxBu0I{)b?x4Yv+C-)R#Pklz-X5kq&YR`PZM!Cq{`_Wo}SWT}n4o)ef=2hc;_~o$q&@x1xo_F7~wK2=91xpZb+F)0#vJTqam!3+X8Cz21fO?H|V=~Paiq6`$R}-`qC<w*ANQLAc6`hSAXh@;@fU~A91bN7cbIgknDb5YkyEi(wG2ndVgIBw|;q7Lm>foS<`1&Rs_kCEFsC}3YhPDfZEGkp>j223yGU+kww8&DGS8iCt2Z3&(Ja}dhcvueE=j_dDd4Me4r<!Z6>)U9l>hIxzTaynN%F9iPF0LjW|8s=JVpPfl07%a`Z7Kf7RxE?nq6@+<=Ncd&eW8Sy*P)HMLEt_%rnUbElMXvNkK;BSq?c0zjO}6paI>x9?yMwiqIr^xJw&9Pw&{hN3g}^WmybJuUH-Vak~lWBmeeU}93tE6zc0J!H8u{3ea8^Mvg`#)((p_bcoq=0-pyTn)IaB~snT7#6qqKli=5^P@~W<pG5lWAq37Qt-#rvAI;fz?Z@wBEeH2uDV=bbwkBOP9kz<w-G;Q>$=W<`#WLFtKSvlnaOCy@aDgsJ?ndQs;#90hK3rCmjwb8EHh2p&|qxb@r&}NcyZFB_y1zU@r)xJ$o6MPkIfes`!Hz;FSTu`d$fTdKMeiaGO!M&+?p-PL#+G;!*sN-ZdZ+hJakO??JkI4J;P3SZFS^t!6KEC}D8=Ov|d%i(<PrSUAuhyI!<6lBDjIr#v?1s!->m!V~x}YJqzx2V+_rL{iwKhVNbz(K-n~&yKoUXRfLMrQkSDimA)zNmnLaC;}bvfYQp&Z~-xSa#HA)}(6L=G_<^JCT8(^S(@x1_}bpfHy*4&_>m*OGZnVq2>kuKyqOke+(O*SErBv6kJ8%ikY?ZBhXP7edpZp<obh$BrQ2sNsMk8!lQV7T_BSX|f`s8`IQzM8+e&f%n(FMiA;y^mOWcH70$u-NSap^GY)b!hP!01e%(Qt5d+A;8Zfk#mH@lE4nFa)_U~J_2yaTCy`|9WHXsv4f>QpWTmtg1Ms9cuIiAb>^>41JmdZ1RRzmFm@`)$3ui=Qi<7Ij3a`ci*PQ*^+h-Q_?o2172>>fJ-xI{>BwzvAgGt#0-js%bT*6w%DZW**b+~5ci;ME!z-WI-R-maBRFPSzxe0970f332i^_z`7Nj*C#>p04TJDn~l3%20cuoI&u%<f2)ulNHL!azjx&@$+o4ke+z5gPSiBnk30^;Z*u%FKi`c82M!{e7n=$C_Ex~xDTR)E)wFbXml(<{5C-?$NbapEd5L!t#Y(+eksS-OCE0u}GRJ)52RgLPh>Z7KCbPn8M!XMmTrV5}uQRDGUw*C7vBG72kQ<W}gN8Q0U(Zu8)5k#YgY)3=xgsljcNi-l=?@F3O32-DK6SM4PEX-sn!S^XX$mrdnf-`K7Q5oRoHDjFLQx|D;Jb@tZShY3_(?mR|~5%O<N!WzCVlE_s<ZhX(jj2I!z6it5OHfQHFSG=6I5c&2g_pc+Wiz4!chKyKRTwwaER{njP0ic|3PLBIV%Ox1*1ivhGm9(DBwyD}rW;dfaMbLeggFKRcIe2XriNw?Ppl-mCQ9tDN;}r2=B1mV+2BHbf=Q6<ph7y<f1##fohngyNsR9!NHhG8xt(}9(6F-=RC8A;I0Cc~5zf5*IZ{lH@g-$DEHy6?o)JUo4a`sA~*J$z$cATS~>&hBWixEQ0om|^&(E}K=!{?$QgGEUiq?>nT%7ua>R=p>4=ExU0Jk^e#N--Gr(D?-pCP4WxISTM+UzL-Le-_c(J*r~X@hvr0tNmqK<!E`UkpcGvWSK(WQgTLru*Ylyw$53oI*b-!ey96|7xAb7cK$$goa=8|3Ar@lJj53-<=)$;i>qHiyVyz01NDN|5yEG0mD~OWtc1LS8wG<QteP2LY9tTmuaOF1a(-aE6>ub4vv(?zngzmmrP6sW7&o`#*AXN_u+?<jeRzLakwCEIyvU$W0UM);+&S(6i8gev9!M#T;&+Y8_QQ~>sxWEGrxxO+hX=)BQe}a*7b3Bsx4DK)T0mh#Z_*;9djnSt7WgYlSgPXV^*ujQdZf--J-S3E>B0y&H^udXTJ^EPkSY*j+bQZ-Cx?=Svl>oWJ)DQz-Jb95FM$rJj^^%0fFWcCNtT#dK`V)!$g1<?dq)6>HBaz#U#vPE2eL7&_vUQo^S@LiZ^UmIjj-sN?9u-q;xw(wL*-K-BEMYsfV=dx-zQm^SK6r?efc2~8*Up=CcfJoIX$<COmy6P>{&G?5(SecKl44pWpTkx))GZ5eVgkR5Unr9z(-$1FwvkJanQy)2|U?P1bYsWyu1Y&G%_(jtO0gi*#pmqcHs60f#FF8aNQ=^nUGyc3S&+rwhge0cd5WkCL{NJ&$4!nh!d5nBEv9_fb(sB7hm!q!(wXpf>BL6Hd-<rjyQbrade2U$qT5ci{y=F#`rW`rZEimc`NvZJhZo_RYx~aLCgecqgK2qv9xyqiM*zH7AU3Uka>ox>}k}?d12*2z|_s}G6!Jnj8iTh_*}K?6t8iXHj*$}odSO*BEv@7td8yv)$j;KV8FLy-OO|(aX~JyE!md1iQhL~lm;<)FU2&m4;4iFm5T7X4zRRn7WRrukX!@q);obw?&&57^eP8{TZc|GJSjM(^m9s}?NJb5N!jUAfM;9!8UlGt!$f9~QayxApNN208v@w$2!AsIWc?MT4ZL^6l^PBz^iZXQ%C-t>;3NV*Frj!yhr1dJ2BP3pz5cl!+;wO6@0&#-oIaS20y0z319ug~_-eWMv8w)UD;&!Im{5|{ockK5UVfbu0^lO(1%D9AYsAtlZj_j3Ok?QU02U=0Yy+jbLBYjz9hlfh-7CJ$5lPf=5b^*osMK=*EL5QjZ5gKzR8ryc{6)_>OhlO1Ck2G>U>fC(DB3Qkw$nm+it!x%3`%Xt!diX?A|#g&4T}}Teq0|#2GeTnabcTlEc<)B6$i4XF@+7ZzjS-HZa{KMfO=}T7~P1Ixv*tw5()x_ShHT`-pM$<hLkj@%?6|pBUP}p2AN}w8HPtxrmyhS%E?cs!}RIlYZ<-u`LlBn5DOO^{Xi`tWq`2B^+ZDU>@Ywrv8bOIB~R_5ub=wN5<hMqHVa+)dIiLp8(z=5^1e}JrMHPy{ZV1Na6Nzy#PO-Oy6c4be8zz{%G2NFpi+oT)no|`sqe;wEePnVVfGPUvmFY`Qf!q}M;s=+0Ju)1XsSuKv{u|(k!Ki|PCIHPn#BsQ9HfiZgUZQPp)^|+5P`LiRFqRpL$#fO5h!1fJ?ty++5VkqHe^K<2S)nwV?H`n3B#zj3B_)zWu8;-!-y7$dEYBQmQ?20Qv46*pXcM2dw#y(q!aqUCl3A>=&g{;n&UdoF6_3sd#dL`(j+D=03-OM9@6G))RKp=1%#I{P7AZZU?FsNEX+>QVtG(T0{zl*yZQowL3Zvy=rhH|1DPKoI2Wh>yo^JrA>5|P;%cuW96zEbY-8%?5iR|b>k%c@Dh_XB7A3~E(=;Hcz8&f)p#q?3n__LgkHo3suMNX?e2$_bgW1pvRPxNIo8U}7Q>?Z_0S!h=(Dj$L6)NTP=Ar+TjOAOPJpvN@6)hZg%3$LKO5wQR6hW_%2g-L#K3F6r%hGCMYWL!xH4^9-5*RB(!C%s}DMG;zS0rQ|cVsN$S<#1=&~=anVhx{fzZ^BdsYzu;Pz+u$Y)TB{!SVx&8SIuEvsZB-G4?5d{&%t<k}?#_4Fo|%d?9F6)}-zejpFsS2uJy=msKVFz$aOPRNEf+9*6AG52aUV%8b47*P7DCloRs&qFH8x>f(!97v>4)rI9;zh^Fru{oKQFN6T|Fq6)ClsaJ}TA+|^@&a_e2Fu<ZSP*^j$RZaQ;H}q5YLI7Hv1EOk0fAZwcrg=!}X|y)U7qULRz*(xm*^F3v(%~?eH8nl#idxNNNis77nki``ehzAAqn=QH?4rXu{pU=fnz(S%dhz{%0TMVvN(N>*u_nmz$;#ulL=9P`4AG@t>CPW&{v4#}nT;D@<p2@NzPG#p7rBYr-R9XFLHnW~!XGk@PT(^UVAi8R#R`A3<EJnd>DiCED(d%$-hv<ZVoCJ3mhEX}e4y5rZD4^z2cjH(M@P9Uv60SQ@WjB;Cpv94--J3_S}^+LS6n)wx@jy$g`obb<-XO(xS+SB5uOWnsi~i8>ff=55)g?N9q%Bh$|rCUl8GEfkdZ`)Bl`=ub>N6DptJnASy6pX7aE`OmeKV(eFME@ORD<Y=1Vo+8I0m!_u^8rS$r-Vo;~Gra-WLSx?fnO0wChs|A@eHG{tI%fsZcj#pG|0f~e7n+3=RjbwXI~+8FzIIPB;t%=frpR48;oTy@c%wsNN3+Mlf+5$tOSHlU+i7j|m*PF7^fp%H8=%k*=3F#hO60tG<;qIf|;5LaBsoA3303)|_4eo|I3e=!gUq7%vJVk!E^Tz5OWO1}4JgbB&0NGZ4=`qzzh@|KI@w%@e^NHi;&l+b0(%vBNqen2~L@WbX;;RhH680Qh*wj$0THa}l+RZ<r&o#^#_`i<EhoRl5xc;ZfodaJEot6ie2=o4b{hutPsLgcTA##e}po|5x@80Q|)?fbKW?`F6OxvFL}zki~yo8`fPVlYzWQXGmqlBht*&W}nYT0NTIwMU7Q2KZXU6ys^&W#~Lv$fk*En?4eOhSWZD;)ubsS;R)BMW(KCfWEE|<}dWq$s1;=f=SFiJiavz0xUD2$!y}p!g0<Zff718tzOLSMIzdZ<-K9;@P>ja6SLIXw9?dqp)x%+5UIQ1rS8#ck;}t<WU<n8aN_h=0*j4Xxq!vo2+B$A0v<lrm2U)3Tz@w`Jr2AVLcfWehhcT&bK<TFJn+;)_D8?QoGg6ll(Oinv5Z7TDJmo$ps7>rJk?<qlvqzZFL<p~fl?}%A7F&%k^TqJj9+5KvmG>3Rr{Oj=H5%F()vgR-5gnaL|){fnFmAz(`2dP4{{KwV1_vo)xsP^Km*k@VIE3vRh(*^u%W(2DvuR9HfEC@(Y-yf{#7!lp;4fQ#>IY8b(fE!aMgr7r`+CHVf-CSPcyJFlo>sH!bof+C!X9TV<bO*^g3oj-e+jOUvQ&1vcv0#?2al^wglQ4FOoJUcywMOzYpvsAr#8eC)-Xr9og(+kzRIoqZ-Qoc#yq)sh>Gpe`^b}$uc=9VGwWFN&3kcvhU6sB=6xQk~eWV{>Q0=8j})tn>Ais?{%XoJ(LfSiOxqj@_`Z<_}bbMfGiqGzRqDK{aSVTNc%Y&sj*HR(L11gb(z47?fR<J62vQw<(LQAc?*+;E<7$uWN9`%Yum4LArBHcV49(0;9q836O#|s|JTT;_xcjtSW3xHI&58sV^etQZM-0T@Th69I>0W_{zU{&>Lp%C+~pU>%>aftq~gsPWol#i4-3>KSVH5R^Nwq?#S+?cZ^M?7qUxAfqJy}|L(%<RiEeLyRM5FSioCl;UgDG#upa)!8F=nW+O#p%Mezkpfu<(=P!ww?Xj&Nkd6L_@?B~CtyE9L@gS5>1NDeXiHw?XH#e6C@b(;`+HC6G}*PaL5tz+TVeg;mwwLy=DwQ!>p!t9msYE^(4Gp(t3X8j=ywGzDyn-^b(^4>*rZlg{I!jp{=%${ze6GT$=X^zGfRi81+iI{D8f>b5s7zYR;jX(zg4hCMQpVe<40PM+-Kn3s#!#6wVoD5@y{BLX&PPPq+5M_qJ=`cW;bJyXQd!A#3$U|{&13H@=PQY1wpwF)3kvwK}H)%@cgAbEj|8vo^F6CwABV9}Qw1W^zc~{B@Y!>X?3w)fXv`8>o+TxK~u862kd$c^H>R~CMCX(8LF!K7#D0<%@%%nG<Z8*|c$XmqG$`Dc)8<$@RO7C(bCS@2+pZ0>z3IL-~z77_401yOc8N%6(Jp%wHx*xQA9ZAL7Cb(;&jMrs?>9CDvr%8BWx^|Y*6*?~eqe1=QgzkxL4wG~WdCo?gYAWW@-5vGG!@9|&e$d;~UwpsJK!UXEE;I!(T#^2X39-i<A?&K^&Tp=w2H5qc1*3CYFq@Vsg#a*i$<4n=V=T2fv2`n2SQIHWzC_~fN~~+HZbz}s*6dUkB7nPsu)HYhx8(3_Aw_t3_R<NaI_J}<+*tw@wh!vK^hqujuGm59R+|5R4XNnjM`MGUC3L!dtlgXWFEe1W_6_$7xxmL?&4r;&ZZ_2n#TUm@GClz*h*Ber2IL9B?sa9q<Jp=uI@L~U=Y$5UM1PG#?m}L~HG<U|=La-X^Iip2+7I}=_!U0JAHFa8X9>1!ehN}f!sQ==OhUo*Y-8c&_RSu~o$yB2X|6XdR}R`VMs8=(8FmG!))&t3nXofm7yB&o&QdEHVsH_z43I!Qm?&!%5~rBYJ0oU3Iq`u^P%0n*EzU+l?^C+V8~z!F-(}dWb!tXHzsvg<r2UO#@96*2r(f$N+yVJm9#Zi7MN9!-(3>?<D+fEeFksutKgav0(7kw~UreaoTOXss^PCAZKm#yPczu{yH<IPGawwy{Np(<ano;p79Od?ctQLHNeAPkGgDra>fw9ef1;1oNy9Gm&&UR?cg@8rcGGi25Pep8^6OoF^Ogec5sm>Nq4Kl9zr^v>$Kw45XH})$PG*ufoi(|@6JPo|2e0VW1vK$xBO>{~`Dq~Jf7+Q0nKw(*CY`=&id_`+BBG=r3*&0Y9)7H1i*msZ!tZRlir!m#>60_ae?F69hT>V85KSo67ugiya^UjR3k9_b6WBagwGEwFMHNp6cTzHfKH4~CPA+OZwg^e6OK3!Kvqa#>7U$8m;b0fzrob`hoMuQlr5hubDqz_2Tf})qfd~YEjM9%UF?!XgK;-#CWq8}<ix~lB#uvwNuJZ=A1mwX^FySnVk&JT(d?$C5gZ-Y{M%pJy<2lcoF{LGVRy%hcmA=)3ZGuoH92US63_k>}McVvBQJZkDp(y3E1k0bh>!8aERssZ&lPhI2YsTrcHa6D?8>qilwRVZnRNC7C3`gAgCoADAI0;crV_i_EDLvzqvd!F-V${-^SUOyWKc+F45-j5IyJVm5X^D;U#_%hDNC&w4IN!6Z<m}gm_ttjYg*kKWA;u5qzp(#S;ur4B74sRE8DJT%A*0n?nZ|;zC>jH~!T}@UG1Uu6av=V?`VF{t}_*0Ci=(J{>sSJjTXFz7&VtbXgbJ?OL+)+|v$LQ-f{}zfWSA?%JLIwm=QnJ2W&Px~Kp9yPVAhmR{Gc9GXcVajg@|`ggW;9zQ0pzA~<o0SQOQTuQv@8w7kJ&b$cnM8wND&{gJ+$y_4xevPh`6N`vA7vH&$mA61NTS80BP3zVgn^vX4w_%7VOfpFu&uZMsHG=rk3S9`?z2~k0-yYKImFIkL`QQgIhfx<o@Z5lwJc`lv!`#G&OE98bi@G>+Jn2hgqVSiX1=3bae^eaziHhz@JGJ`uDA0`hz`b?oIt&OiT;~2n}$l0BeO%zs?FmS36!_$mS8-cpm4)z3x5ynuyatZ;yjlz@_p-LVkoqc2w|sxNUyhU2~XIl|`{%L$+JAIg4J?&`&w>5+}o(-I%+5i?_;}1Optx3qO?yaR+d9p1Xq5HLR>%-bx3oK@r=b8_6P8FbCpEX%JPOJw<%Fr{`po0Gf;jNWledkbnaO-j459R@^1p?ff6^RJ&UKb)1^U8G-O&E==m7>_qvcJA(Xp4^z(deCY-#wbqV&Yf`}Mph~JkPg0lVvJ5UH_%KHVO}fwNUFwkj054(>U9k&5(Md4&qj7v0CxVAnDnuLw+q#<m)B<tOox90aP6rX2P}Fk2WW>Z&NV?S-a>1b^KtZQevsrVsVo>~tqyzpHRSD*{;e-D=$b$gPaEMa@%n!bp()SpxAbgD|3QC#_Q#1<ezfm7hQIB6G9`@wss8&g7wB7p^I*6f@dhE`t2+K$mT*!Fta2@(E!{*`&$U=d@;24kR;F<Bncu{7#Ko6X<<Ge~tF&A)9!_Z0xJ4}g<=t&{N$R;%%e``tPLl9Pd+U97dp}h#doI>=?J8epHRSuZQxx<T?FGZQ%!My`_zn381%s4;Pftd@=<BJ&B=o1b?yVq`&#pUq6u&Zwg2gMb=17N|eZVn9TK-rlyqPcD3#D!b;I*}_+GPB_~<)`aN<QM$qAxVGD%YHsGRFs}YHtLsBLXg@cms6a3No7xFEB`|1{G-K*bed8)>EWncNYcg*zqlwH!^23fi|f|7IN&_72vZWG+i(-uOkzG@ajs=4B%3`JxMIT+lF3I$x@83!)DSiqaG6Np0017jTOkIRdk9r9DaT9)RT9cyH9W3eNyzhzo#4@LA*iWQ=t!_FjNE1#6yN=t<LP@(ad(ai|0C~JBu0^tFv;^*o`Ri4KbgI10bT<V6+r`p_g80aqPJB%=T>sT@bt)7V>w?zXhrai?0rUKUSZ`{ZN>y!7-N14%J?oOVz3S8vWG+^%Sl;vUq$SI2t^k=#g)h*D>)>^X+F&{`w~s+(>*mQLjZVo1qi2>xXsD?#aq|e0(_6}nUsw{{bpxi+V0D0KsW}jtFWN>7Qi-YDp-wxvbjMuO~1UR-4&y{q+T#<-iy5J7*8f|>9lgxykcMjwmkcxk_fepXFAA0sqZ!DEQ3$w+BfXb^cNy?gdQ0G>m@=}z*30}N@?c7oA~lEeKL6(fPz_SVp!j_3Z^2$+2w~5?tta-9G^}qJkvq1w5h{84m1ENJkJb)P3&uU8MnlnI3s1bHU0j0Zc1=g(_LKHJhP$<7Pgrp3+1Y?L3sQqw1y@y*+o=VipkQJ37uS{eTy%*wK5;4yNk|_^pVa^2KW%?`+F(uh!Af{mjX{3Wx3VCkB4xP3;#PMPwUWjUeZO+RWlC=fR>FQjiIBukPuc^!VtQ1>4!pDg51%u`_$)qYGCnp&iJWR&^&DbVy5-Hb6po-Xd;YK#zlv2_iZ<|;RW%XTeMkGt}U|lTse9hhr&uH8d)S~HoJIbcWr*nK>msnz-$l-krHRb%m<-=iK1rTT&R)@9qbcoK`6`plq!4vUQf3GO7(0@9!Y*d^DV{s27oV;o*Vius_6qm-RDfKq6GtSjR`cY^h{^MT7)Br;$WYVHJI{XKu>|Aqfi-2$*dS184m`UzFb7fgi%K!DiVWT_lk;sUSy3}uAX=+{Y4y1bFZ*Pi<K&Q0aFInP=mxXoxHN)-;^D5nrmfoSOyvx)+`X{7X0Ha%Gy9mcC|AO!OO56AOdxzXq?Qj;vq;<@2w3ek}z>|i=m|fgVi+;QrC_Wf*A@SupcKZp}iH14khDq6Dt^@scube(nQLVKNvUq^G0>9o_SPPfi{_gRy%ZcqxAfTw=PprKSdW#sHa>Ml_pz&o1a3gmYd_tsLB>Xth3sCs4bu1P#L8y>|lEMF~%Gmcp#4yUTrtDEE&Brq(}fgZg$8I9gCZQ%L(N;mFhYwi>W%Ao+FC|(ntq@P>+wyy`S7Z(ZJiFCtnfhTgeT-l(R^#<afnAPS|?7t#cueZXw{5PPp75n^A3Y1(@KOKEd~Vn8hyQ5w*fozIfiB>_}>7LEdp8Wnw<W)e>4^s3--L9$>a+#+uONDFnlq2V52tt~=&AGEHyp_^NqN$P~pF_LQ2Y?XDN`Y<XWV8ToaHQCukh6dFgteuAI7NFMK~gG=Pv4DQ>2K;;ME!ODYtal%Jt$^z)0)!Biz`GKZz`wBkuGQW0WSLL(2VE*IrJT6EMmJ!PGv)4lbnm*P>VR>o;5JOh-&D2tzmBX8~RuPubunV_XxPdVmxK;l;vk7*+>UZ|vl_P1PpbE}o$S{M*9!aeqKbdMDwl#YgqP5r0J8Vd3M$r(or6OjciL$UN5TSt8g0bORILTzE7mkccxme~t{6^j_N7=o?vBn)?ZGqEZQvYY=^sjt@)yf7t$-;oz)m*5guO;F&er@8u{!GUOXgw;Dl_5f(%Vj=5_T2mkAd}n))aE|p&AI^T0LRP@C8`6AHtF1chXOc_v~$W6TK8AL4_AvAbZ-HL45E=pvr2|pP<_!nN*fN}9@bebW~aSGfcNd!HtoT&3eI~W5@c=odK^_ZacupfTory3TmF{bh*fKwcVLRu84C-!Q<XrgDCU`2HJ(dT)OfL+sagnKK3NN)S<89`e!ropTU{P)y8#V}fmH)^nf)b#KAygZ?EBmQtT6++@6}zcLK9C=hde6>Ul#0Gn3Duu#LL`+&UI`Hv?!~=Ik&ykyt=&?A)1f=j{Kb*;6tg!_)^`WB|1xOx1KkI7JHDII`a!k25|sRsV=D*_m}{DVC)tMH<A#qM=^_h3j|hfz<m7eL^*l29Ls}uN*%wGsDe%$WIw3;%*Z$!xPjB_lfvM~VYVAA?Ba6^`RkhT4IK%gZf3?E;1sdr;O6BEAd6vI&}P4ey#dTz3PnJ!P%NTTV6crakx7#lzAu~M@J47;Z!($S$t>+JzBZClDaIT)2NjeyW8Y@w7;PXO_&WowxU2H}uSQPY-;MF^#%jY#GY1vCa{XaL-7cPMd7*JU6~Kt%z3If$(c)Hg17N`zOfe1B*rT^WTd(-$w2Op7i%_1<LqX!GAhL17523u3!KjInFbL?IyiWba>0lO<tKu=+;{?QR|6xNF-xSfH$V1@2QA9UqaNToFsGW5y)6&;qocAaZUB}P-DZ~YJ@zES{IgJ)T8!CASTQ^<pt5z*tL0RV@1V2Ib4tN;;jl*B^V<s6Rg7j**#(cURc7+A;R$-S`v788d_RnVRt{C0_@OhmB$li5Ah92%(h?+i>b&gnr3A7eR0p2~&DS`uqN!cqqB$R75RP^-*1wF`Pp=?dQz*Vdoz*#G>EqNhUC4gV2$a>=}9=F>mj1|Fcf57s9LUw&o_WX+i&Uc+GJp75_&eM<QFZZVN=C2IWhh5Q4kZXIU8vg7Q!1AlrX5f+lMR3{sHDwz*$7qyABDnbE$uaGaObUD129@0>>&pj;Xu&Aukx<D+fSIe^xxdUm=m@)Xa##k*>n?V-;;Ws$2ch|ULIhpObu!tBsm9NOMR1C@X{<)lhi6!~npkGzWl>?T|3Moz7H0{*(coj<2L125NvVEcVHRHMd>;&_wZTi8YNP%pZh`OaI;e3Cb2%9;0eRg!y0+l;tX*Y;(=US{0iqudP{cS(Ut{JkE65)daC&M`4c}*h8}#uM0ix&cfc;k(ZZqo@^fHc1uCB9e<<5SmE&F3mO?(g5FP3hhM#aZUFAn8Gj?0*6?59Ok0Oc%D{^Ywx)7A@J|52CcvaozIJC;540poE;uM63*mnCD0c0bNAlB+{6h99D2D&Z~7Xx)dqkSB_7v%KC;bmB9fQHN|hP6^O=SLnZ8LtFEgXs*0I%*BDi5k-C`e6g{(bD7z!%e>Mdm2W~V=Zcy2p`p_nWxq3UyD@@B_yMxM##m{3f(lh?a03h)=@Mrr<zE$aGHrLJy<>(YOXID0?$6R?c$Ia`wV32$#GD^#<bO@3!u%Q%Ja}|$DeZdL5>Z2Et4(+=<UQtb^I2L~_qTN`^@s3hoPLysa$pg)snj0wWb!7f1!a+nNJ7I?wkVB;=<6AJPgZ7#<2+PmgcBqx1N&qApLZm2Od))bWa-jHbeCTZuV(kyCdLMb+$EVZ|Dcr>jdh|LVb~E|Lt{fSp<2m~<Xc8U&WTzDb5C9}4V&LifQg*b?q%LJCs|t9p-f6TqNF)Ntvru?jKNs6XW~n+zK^T=*;j)`69uo^ZWaeCS5BMoy91Y)s81Pw+SlN-A-8!yXyNRN%0h2oF|qC2%57zltitkgP*@lvb`NhN5wN;c6`(U)8qWxdNsyPixoowXm>Yq|^D~KO5TWzi;1HC#4?!aiVk8@h-+cSf8*;B$<kms~IRCsrJkztwLP4a^&YC}v>{x{@Kw4r*A<I_uWyaSoW<^GL78EgFC8FtgBFvMj=?%9zWsz-p>rGTC^)87CS2LkbyNPB*=wcWbFDMg>gi8eDwDdlxI4w$)pB}dqyxP5L@aAk6r=W8KJ^_qqT6%P}VpGIZ%pw$chMnSnmfZXtx6R56%4wZ9V6lZ1O_t`}w8BzJH6N)8+Mnr;jyv#AUSk{D4=$9nF}pQzvh2_3nSfseV*mh5sA27A!iP2V`E_^YnoGLrc8vgo>p2}K_{lAlog8=L9dd(iY;@`qA%?4=3cNLX(m+<b*JkjX`da@}%OuY4Y;$D$FoQA7cl;$s^M1jEXO((JLLb>GV|q5M+B623Cz(;f?6+NNW!flyEhA%m76k8|J?|_uxQV8WBqpO<xQAI2YMB~)=Npw)8#C=|twmaw?N&%GaXyYgD+Wit)(jeeb3xI73NC^c6ncCI8qNZh)-5f~*oFyC*Y>2x?aSod?80Cxp{OMIq~7i$ypnuic<!{3Pz4VrV8Fn{C;b&hHFVV748rJI9PIj0a#VNZ!%&yh1E-n03dEISGfr{x8%j;|QI0n!K8Kt&h6_5SD(+TPI(T;NskgIaL87L0!)ZT3JWQ`}{Aqi{st`{7X+rBJDZ1rqYtP@+sv4EMUE;ze9Bnz~CkCC9cjj9ftKHX}+)>*EHHPvMOIERD(4KQS4UkQj*@#yz?4F(NzC@AYcr@dg?6uTNNOkFD+j%dG^JV;n`~5uaZU-VL-8_R=xW6bLY+O0H#qHI_Lm+=HSSFtgW`v&v7IIsR*95R!2gdtMu+quIDAwq+JL%qZ!KF4cT|pF7BRVJ=+QCZrBLcfxE@pBOI=LiF(WVOJY6X4a*}E}WQJJ@*95|$AYg(}hiV5i%g((aLf0({6_E@xb4f6Dv^`;jG)G+8Pm*S7*f;PlbzHKWYC!4klOd=}DBA-=fESJ!bJ=++vNyY+hOL&k^#HrQ%^5<-KrcgdR&dWC04;CrI`em?+$LuJ0-p3q$%fouj@LIlQr<rA-xL}ffPE5*6Lcg(k=BL!m%QT*CVbllKxzt?_&V^~G^OTE~&VTmh$B{p9cMrZkwxI!qFk@Xv2}kf{*{rmtrZ16-UHQ+=Dl)WKwkS*alMBY*-%}9#>gRY`dX*;UajYF;V;lT$M$2c|@EQF9*7}V%a;syfC|~j}Kbyr1atGNs7yjJf*9(v94?nzk@VAwBm}@o(hn3rQb(HIj6Aldr|4=+q`MwG|PIJOCz+;Jpe6e0P0iviJn9hnnDpCLGUguqfU;tT38>XKaYzGP2h}4b)0EGq3p=5Z{6YRtxyj`RW2x+WpWK-Ah4cLYYV6MG%m>~Ak;66umdsW!5Ce#j0*^RbQwwx%FYXwoQYYci2guKLSK~zCn@*Y3K?dvDmdaRut+Sz4ES%)sxw+X`Co$?Z(&edMRAQU;q{o)ha;zu2lJz^ekPntM~+e`CmWzj)C@<~?KsJ}L4y6DccqA({AYlIj%saXsT`EGb=lh?|P(YZ<L`IdDOn;fmrtIRi4y58d|A!qZ_|0W(;(vkXb5!2iM@!)dX@O_Qihcqzi9QV^OAUVo;5)XIE@dAg9{|$Icp#9J6sgt(^Ew+1l(H3hF^GpJXF%^Kl?-zmxv)qDtXTKxgavi<P9EWB`cIR+MDT0aPLOt8rH-Be>Z^DJr!Skdjiv;bQH{$HiNZ^GD<+p1~G(;&3uh57myLgnEsZN?1TVu8d)hl6tK+UyV2#KBZS*4HFLzusnfWf(ZHo@FgOO)gJg!^DRAcbCS<<hePZPK=R<}44>WbINODdgKE0v>?~O;JSY4T|%(J@MH*Dmif<ONuzi{Z>@m>GyzzF;|`<g-GNRPA_#cv`9!k2Evb?xVo^viX_PDQP<w~aRo}J4*$Ac5dD;H0up(zt^Eq19z=?Ol>98>`TPG8{Z_yGIrgAg=@)Pio?{~P6@U4$T$xEzK^CzSoD_Pm?0<Mh<t<fwiqK?07Q}X4)qrpkI??kny`hPZ&FfA_?$7?#OSr891O7om|Hkr1o^+q};j>x%%37-gA=ekj)BNW6z7WbM>)-z5i;N-R5`sbbf*<7^<b+8TkrVNpnW6Ey!23EjbF7V)56X$8(%6{1niNFDJuH=K#-=wwxGG*=pk-ahO7Yut=HjObJ)LE6%E{T6_~w7H`r3#4a?rq^qo+$^0mqFL$?>ejNAn7<Mb{1jH^9wis29~6a84`b3Q5$kyh^hlC0T@Y)~G1AD|3@-i=CA1dV8mVjhM&AlNPug*<ab{|8h~PGK!FaVXDst+8+VC*XMVr+g~s61#&V}Y@1y`MA*4*y840?foiF|KQLonfp%(pxErt8Xz7mRr|u)#oCt;%{u__KOnKYrLyCCE)t`2JSJrYY&-UZ{0}7s{qk;ruh9(%bbk+-+<9apcponB#a>cPzR6wXI9fku?LSz}3+^wt&sBW=ED7X;N!<uv&A{l>jmE12-aR&?ki9M@ID34uS{3nJ*jcvDwS)xdK*?MrKw(Wf_@^{W{CQXoHmP#ff$}S|J0WE}P1`YnZoPIu1fUI$|BmxfQIbq$gVLNfV!+-e$uwP{8WJ$|Jk>lT{K#Ve-Rk|F@Q*S*@7m<b0T2aW?s)~Z8-OsZ{8~Lrxq8qPXyxOAN8uSgEgg(p2%7I0}!j|IMm>d5YQ=0?=kHUlWfNYewcmmUEO0I`)qZLDt(=bthKiPb}1(;DCT~crsEn9krGQA1Cb!aU+E{0xOc>(HADpp1)IQj|&iMKAdRv}`;KOpF-`n#X{EY&`{V<vGpH_Fz|aM+O&X>zKmfM_^CI^rj%RqoS=_vmV=8)j^FSg}?*<Aj`oXjd06n=(!08=nLCQph)wZhsaYGWi89$Vy9>P>~p_fS@O(35dTd$05GBJjltu!V0dl+@F^0{z2TcvGGgXt)lW|BX2*b0nd<OY3#ezjWGTCw+Dz0V#@br?Pv}j@KR?@{DBq=Ul|-r`50k8WQ+g1=fr2?ond~J#WpOfM@(NV5rKwqxpwyh7+|*5AXF(D5+A7(Yly53$x1!<<p5_pqb&@u-D#?=yu1$zkL1xh;*r}A*QLhL+wIo(Pi*(}(<6G6R|F5IzP1##Ah^i1p$cT4jA4xmVMxk~Ygnyum_5U3h6kAACHBTv50ooXh#abtcauh;Yum3EGv?GK8XrW7EsB$Oc~P&yO4D8O4MD*H4i}h}7`UYn>VMb2og)ZkK#BLEQ!E`K9z~wUm9-T`yziis4MDL0h3(#=G~fE^?EF3j=`*(8>thDOOGNQ~lSX?L;TNE3M$5Kp3)*F%_0(1g9`8ERV|t329{m0Wx6)3iyc!5lPRR???X$<yP&@ltDzZ+#VUDg~aPbs|##_pXt2KEzO>7m3%bdhIeMIxlDRDPiHV({3SAiF%IYhM{QF2(Ih;QiJNusL=!J?trrJX<u4Y}(k$?lWzbud9)HXAkjpb2)XNjXsI&mGcmSPP+Pty9^99h+qH^z>zZ%;<eW&@10+Gvq*b$-U6rD$ulF49ydriG~@ZCD+&<{&bM<q4Fre&>sM(H!kd(90#Zuq`D99zh$0g0((92v%cP6Zl~w&92Zv~sZ<OxMxIBZ``T2r^r9pUmO-XK^VjDb;T>fH$AY`^xUcp=p-td7;9wCp9$cn;GCW!R@Zf1)73aau&T_IH{}hVDbcq}+YzFUV5I?0jU5_B5y2;oIv04?)Zird!j^eL(0_z9FRa5Nov|6Q&n@MyQ$nd+Rfb1pynv)O$27}8I%_#13o9>lMj-W^Z)MV2A4tP66aI;E?$USlWL1uS*hvJWRM^3NcJd~S87G<#+b3{)dut2!C=keY>(exuoOHXMYh!))|#@UtSIktdW+_lFL**kf(;>(k%5f+Intlgl{ohd`*htL#ZbaN~HuJM3?9Z!sr$lRLT9&sRRK*}Nk(nEgJddkVaz86YSfMnt$QzP)301HbUP)zPxG4i-?8UpM)g~oJ%%#e$?M;RcI-{sSz>V#EZ=O#ZW9>ybe>lL3()B>~a6htM2G%`sNTFfU{WqXbSq~z%Mue-T@+$6n1Z(A=2Z!keuGAlySwcwAEL=Ec;_@CuyP};?X1Pdlbv3G_jvCYb#%&RaLAq{S!6KAzC>kS67f1qy3vz)FNtvRo&Q;~rh%;C;EK3krC6oeM$3##|yJ7`!6G!q5}Pa`E;K-4w(Lp6F`@cN}4EN+oN{XX$g?XK(^9P1FeGy>^Fr)*tTvgcgUS@kol7O5G^I0`S4NT}Aur;?2^&?^2KE(`IKNLWF<ZROVAfrAQkk?{??#bpa7&C=WP^=5n{V5#Z8pj+;^G}EAh^>XNRJOW$4jA9Z%_vN4*`>G*<)9{?|vVG0)=Iqd3dVaT0Z(uPM+t-nAc`Tp1yEq0SyMTVizPy~}acR7(19Cw6!Dq@^9>wPl8CHnKXD_)kAHdD_Xz5^rsF!^1w)cu1(7Gu!YJxgTfVX01)~k<fy=GV4^W_g2S|JG#5nJ$n7knu6v!lXxTW!y0*ZE~^DvEr6^&89=*(th%)q>y<0Kf?Vs$33!gJGD6i6;#{64fKBp~Q<Z`la9KlZyxd9xfK7o+%xij~p2A#1(dyIL6|D4-4DA>=32{#Vq5AP0zk#d8j&T*36Xu%ilJ;=L0s`t<tWG@~swAoXBcXqxR1O@N}*1BoE4S<<d>sQFvXaFl)5I-0T_vn&FK@^S~)kz3t#`raM-ucFl+Q!7&TI)q>ilB&(p7={8`3bE7aOGmE6%>sCs!w-oaP_O{h1{R}12e;pPgeB~*=dJp;Lfb`#La0~=pgj4I*$Wi3HA}>&9#D_hQn7nnbP0KKC>B6P=A6gviL>FUkoRH=tJxUw?=e3Vzsn~6nQ}X}{rVE<R^u%32l-I+92pY;;#haGHt{E3M|1;qC2|OC8tm7im{+4OGl<-6u>HDdgE8oJwk=g)51S?ud3O?k#gU-L*^p{DGlz-Jyr;G~0pr#|5ri|~`EN;dHm2yqulaL-VaC_glwSFbqlMlliT8NjL=2%boJdZ_6)ZUyjbEhc})D@`_m*mBWcbZ^^&8qz#Q6{WbanKTqYvXYsqo>z9x!M-?-5p`wXj0eoF*-7d-*sMSMrYx~ey~jRjL;+2W^p%WG?wk)-RID*RZH=fVZf=d*1ZDp+WPEUXd07Yk+=ywO_smiv3T82TCc|^)<snnZ8~wbVMF&{(%d!!BI?czYn&Kbjt2e%fW#Q3h7}E6kOZ1{Q9YYMK^QpvVG#_=wQC1m8k*1ABK}kwNBAAkav}t*1+r}CwB&-oAvojlg02JXzGjlB`E^aPoCa-(qPwd>vIU(H*cAGj&3x-;kC)!nls_`H&$j>Kh0AV<-C*;XmIE^PJ=Oy%TnmW%ADnb4RH6gAgVA0y7GxYQW)MbenC*UPDIdio4;|FhRFMO;h^#YVW)*TXH3s#l0)lO<&#-5uK)CSRr7MZJ4VEI|BL@P@B&D&i_a#&Ed%AZJ7<urzKcw(XD;9eQ=Mz~aT}<Yj`?F~d{QJy#RZRn8Dix6LfeJ3x(yo_*9#FMxff+8ZgVM(n&2Ah9yTcdqGxX?zZ}^&2K_KEJoIdNBZPrWX37XDb;t+#tdGMuQNX<!0E6$7w2>|@(#p?vd&#z-Q>%GOiDccj&rOQB<T0&2?mY(O2WD6iZDMX=iF<1pprzYaecmfI_Q%c`T?5d9itgS4(qNS$3N{e;)EBn1Yw+o<K8oP~N(gmWMXoNNSAG^o!bO7Y1YJp(TQX~4$jwDhbvH6!CB>xo@z6WfV{yI0p#TdSe9=;gNK>rtnudDnW3pC&iNXh0OgGwJb_$K)4&!cnh_s5wdg`_bVzQa@ztS(_eh){INeSA_P4B`W_mV~;qh;H1}TI8qriXyU^)eHb&I!S4RxiHL!HM~E-^64min>ys`!iz36<%oA2fO?Jw%LG-)|FtYq$tSSIyKmK1kBPm<1GDXC-@fkyeF)WA@%jmBP04L;Ma7MY3Q8Ms>v(WXp~E9I3nM`SOvJ?c#;cz@Qx^{A70O^y0RHczZ_MqV?Z3#n(xUOVi0Gm<jwr}<5qdN)W5U3)lwiUbM$8sM@7o7_fB9-eqtXA?<AI>$m8BT!L5?n<KvsLQfzrru5HPQqPtAcJXZ(WWK&oDeY{oP;lHIu4bvu_3x<nbo`@zGQjAAYH9-2)F6VB~x^*@jGf)vwG7P-xj_e@7IZBiudqWKWAGf+OL@VX0XeGvCVe8~b&a(?>~PxfmRRGNWun5@6nxD6(*gdRKeBE_oQ8y!~+fqVLgl}2RuCA&p)a+yyhly=%b6n^1gT4BXEr?|TB27_|YE#e5}w$_FK8@Mp{GbJR7#cfQ@n{chuHIR8#RaaF^slg&sGol|Axgi?_js*`hP0$rHZ~OfBHbM^UR-v(JE4+-&3E63b2@qKW*~sLEu$U}#!52e_sTN(4td?r#1?doTW@^cdIxbHGCEm74=K!~SPabouu{P#MR$fYB)xoJBJb&7Z-ehq?ti6YrdNe(_{%`71X;GTjH=2QJpht?o``4(sbjKhv8Jo9Fg`3ZYsa2X%fJpJ9mh^@}F{ia59=C1%%HIyilh?OhVc`UV@WT6?OE;RqxaWvmMf>1hsLzlFX+Rex`kBCHDz1BO!i^ZH!LDQq9fCCT*0h11>%(LV8VFU|u6ZcN;<0m|JA;1qOFf8V6?Mm~fD%4U>$|_N7QxYxl^kzeC5m=#4i=C~$m>5l4%a&(DmdU+?Uj4PKYPs-(fJP;G$Ty`_9vnQ-<nXhfYlt|A-zfT{UIiPFrsC~jDNqIeE7Ig^DV16AaS<hERGk~D-2YO89o_hnHScdX{t<<-K1V0&_7Ops;2fYNcBC`20t}Gr8Wv59*RyZwjL1<84QSHw?npwCWoci!e}UHcGRLtQFS{SF5X}*F_g{O3{gjIKd8V&BsBN|<!5oKa}x?<qD9ML3fsc@^LAvhqcvt1p>ov0E6PBck(#Z+2RCH3jS&QZs~%ZqhpXZaXvuWVq(&Q9B2QUM#<OyMXbS3uQ(9R$jMf@RXtBx}m|74lgFjO-f{^9t>jwVk^#pg_N28ghlj0IHlCl^+w;4<*URB^`n$9Vj_zW+3IrwK7NT)4K=b@A|$0Agbl|>a33vLXaavlffRT?LHT`qOKWDRHCnmAAYWTQ>W#R_^*IB}PwZ1*ZK1k{&0t(4&>W|}Y?ecr`e6t_9(DSO@p{gp&ViPKo1V6ete44LbcuiGg0(<C4n2whb-dhCyF5_V@GPHtCd9dWsJ8BUdr7QzN~rTN(blW2Z|S;jd($y+)lqS2aTwCbI=yXC>aB~}S+@i3NQ1m``uvUHp(3T?Kn>kv?87=-@MY`1p$N;lssdd`qY#lBJiOyO?z+eZ3H4j{@gKXa`1YmrAa4?wZ7*+^p~=2d6FrT{?K0L-y4b0iXY*?!EwCOs%%!-mK}OAT153iZb^z!lG(%CDqaL|RyPbRz6Ln6R}#se5@n>d*&!rVU@qn>As=`9RpQOAn20iTW63TbL#$dduju@}y&q2;h0X2@RvE{3AerV+45lB;()1$L_R*6bTsrfaOH0a8SNw{-~57>R_L%vo$hrP}}RN_{UIzgIu4;HmOd+v?5aCk)Oug``Wx_Nx1#sx6R?t<OYR;t~<-Sv5|zLYV<Y^kl@qI6>)nLMc<atX}?0wI~12^(Bv%~l)Z<_EJiRiC##`lCz@cGzBY}*?QgoUAzk!0)J<1VAKvcF)1H#=RDWta<7|&ZreAEs|5Jmr)cVTIE1F#en!dG=k96SQf+!!p6<i!Yx(O}>yLdzLPQF>8-6=4ye_>Mus4--8d$Tet(XX?Gd!u!XLS?{J4J6!sXx&FmRDdw7Tl6#%YpH@9YcQ-_NaTuI%gdU24y8SA)nDGeGGV*h_;2-0@nS)R1dTbEx|l;=pL&DWEv1-abu1Un*J-~VIFRr}ek8~G<uy1{2=*daNIXA6%ETL)j{CoG-LM&DVGd|T6uZrizd<J!nSGD##H|2A;Of_;)aLgmDTC%_sW+G6YYr;Fu2I>2oC>LssNyg}fXPf{gk@;Ije}Yck4QfEneM+*sdE+O>lb72CdPPK!{%ZTDD^%p8e-B32hW(H4!3u|s=R5PX&UN)-Drf2Y_H^SH`B+wQXmsji8GVwDz=N+V@Kcrz*vLa7}fOzYTlNqDBI=xkMu(>?FT73A5bKfS45cXZ0UAuyzu1G_N9&YjJlON@aCf!W6gNr_5M&TU4kLK2nHxAOd`epbi@o4Vu|<@odSHF^<rwgb<Fw%$=3;qj%y!;NjNPs28wP&J#gS~WK6=$=&rn{8(yI8njYS)v4V}pexqlz3MtT8TQE61g`WuB+4nqJ4(oc7Ska_|dpQ#FmK#k@`E&~6xzbO|<uDY(PhyNa9o2Myu&!2*hX*1t0$wC0E)#mjNs?fWJ<D((@en&sShbHD3md9MAGJ%k*P%F1<g&HFCEcW(!jZqLV&=ebd%bf<r&0s^z=#_0malqC0G0v2A&ITO7{Nn4#wSwX58?pe`)xP8j%GN3PThWuuU;6#_w$MTpGU`4Y0SHW9pvll)j8dVq9z}M^~3LZtyp+^NCQW5lN1p-tz8&S`#WxNPmxZp)!bx(_!x<mq58624Tfyq!{%AS7}dCTw9y7`deMd7le)5L&MXZoG@{cLD}dl3)dguTvGq0W^>?lgbiq_)RhNV0(3ZWGavzAf<`M?hjE`wqAU7;*c_8QaL$ahJPhKT&2*|Y?6^B8qDZW+&Cf-aOD2y3}Cz4+)n8E;Vtr&9<Ka$DY*|)Q!LY=Xv)h0t{*Vl^dHW{olT)g}=$mHNVAI#OT;oS68#5O7DC{*P49ypkbl@d65Cv&}Kj~{!B7o6sJV~AN~-E`*&!MEHwnRn*SD}L^Lur}V?7o-O-{k~x#63`<b=nb*j<#+vi@cNfrCZjlN)I)*N_bn~|Dl`Yw<4bCTPS8v7KBr^t!627JYx0Ta*#u}#ElH*Wryv10YsC|MPAHMVa^8fQ>K0!NADu$^O}<1P|5zi{DB2zoyR#o8F6u<Qd%=C6ejs7MZ~EIFaRG;BA>>yv#`=nr6P&7UfrJOe9;oh6qHv}{eMv2E8YDVu&sp`G$oj6!oUn*85ERqPs?(b6yT8q<cYZPHLaUJ;XLZc)FVvXpWd0}zqFZtU24A|0`AWNEegG)~%)*#f<38>8>{Bo_0Xv(E(@R^08wM8@;`OBj4{RtD<@_=~`Uy5=4=e}Mc(?2L&fq9C24BB6fcnBQDLkuYhqAKvgNpTtw+7aUm6G<LiYrqJP%at3$i4ugD`0!f*KobE!6P_#75=nO_i+|dZPkCb*+0+8M<s;Vm|Z^;Ig4G7YE*$<GFA+yD}mbgHKyQQrhCZ6gnozAKQtpfa52Q7r(21_CS(ii4+h6(mQoo~_Y9-s#576vCm1t_v;Dutzw8r9f@g>69qGSEUkCivD@1L(uwHwX$H$!xq`TA;w0vOTEc0`Ind2XaIW{x6;q}<xUxQaa_&!WUIdxP^N;o|64;_6!E(d`d9M>*u(jiJ?Xc0rN+A`2%kCfM348bFtSV{Fwbr}FI|DAnC9i~6Tucu{g@KA{o>YK>~m<3fwfeCC0kcWLAp3ws0D{jloNWvB$Tv&?I$)`ZOyAOYV0)8Nwp=~w?)-M1<Ge(oA62`1Gc4l7Wn3dew8wb9O1m{>iql3m-R$==^j{R#?IMPN92%?pUZTG&@yy<bHCP<jt`wfv}uZSG7P}pF9YCrPX2o{}3zM$B3)3PXzrx2D${R#2*v9{%nLBegSi-xkkI$Ay{M6=3Zp!!%GYn{GQb=c1GKS<vc#kK<(g{lT2r-RDmOb8<3Z3g{DlkfT|s;)GQwIxEljVXZA<vC0lu01<vub?372$QEs!eG4Vz#=<mfU})M;-4)tIM`rh3|2bE0-(`BZxo-4_kYNfU#!@i6)KRJMglAMv<@ooioYSMndchy6mC$gR+fmc9~2amCVCpGeE!iUT$$(g-mdT-&5id&{dNzC0#hgNeFjkU`TQzkJ>B<+aD)HMIavlYW}cs5nOv;}gq9)WJ&~7VuY54iGodImEuwXq%{Pe=fy9wk1WrgxLod}`IS1%DKc82dANn6c0Y#+8hdUi{C6Ti)hvz0Vd^;LsV>k^vad<+Y6pic6bz|?G$xfN=@4_h&@j}NSF=8XJ`UL242`f1pjb3RW(jVfU8A&XZP_1?DniC1MV!K3fp@w<X$JP*vhz7}8OX?+yXidHDoyjlT;PaR}Ro*CGJJo;eiH+mPMkuo_&$TF-L#C+bB~=6eyF6>cWZ{cq-gw4~d+ddI@!n*d-E<ZhPO2oLPMQ~w=@@E%>vK?@uqhh#d8*7acuY7-2zAnhGlJ)USJLXt1s#!)*CtyY%R?||H<2O#AhPoAw4PZIRP+vYsWVC})K;lm(+{Q$QV5_xvYw6c+n6y@Hm}@>$Z|L14zE1?t>lw)?2qt*+6S{Km2TS*ZUO$HBv&?{&4(c+q-vWPJS}`Qr_J;qFapbtt7WgQI~byc^9p=t+BDlVK}fNIS)ri?he(|pN}2I{x&2XhtZdfy@nCXHzm;YNugr5z4dsv8n?4LLj_IsC8N=wU3_3<%me|jd>k9m%7*=l3k;Lr8@U-G$$|Bn^iQyxG4~3Irwk!XgBktF4?;9~(N_8^k>m=%B`@apt)mt%CqhAiyzTd&r%hNUt!(R20IHkAN8QfV(T$wfeM*he={F&}d{{Qi2aDx}~j<{8_;14hQMw@BmO^#UQ5vb(fg@g-LIPYcq9s91LpEm)St`6RoU=K1K60KUYfGMv^+ugF8-P(A05`IgZhi_A9Mp$6hr5W7jVBkN5cqfnT<nN6Hly!rRDq5uU+-m^_b)a*+f0ApA8R6|heL$-6aBhv+Bp0(kfTk4xJKU7Sp8CZm`2%NT|G2}!1@zyoafdG2EpD3r3rAV^CY%p!Zr$S`@H?8R_xN%m&a=rOH7y_Hs;4TMvr&zSfKL-j0!^eZ<HC*H<JFkeV!C?2OFnYXf+G^i4x;DY0A&`H06lwHghn=A1RnW+Cej$&$vnOf9J;Eo+IBY4Rc`fpiam~Y1*xyjfuRvl(Q*kEC)&cEd(Nt8;h+?>J#LAsRe>XslpY3Axyp%*cF@)|)sf=z(HSllVCBiPy_7WTxBac$NoOm$j(};8X>aLqC)pA5x1gG_gz}oWKG1QwU%A&XnLM#lJa}z30F=i{#{Tn>oN`~Hg~*K>IEYm^M=0TnU`~gIWjPqVPyhkwzQsLW08=Z6t%e>o#6VK^+$JGnloq4G9EIZFQkzl0Y$o6J{zN#U6vbd;0b7bJh3Na+#}dL*=W!tYNZ-#L%N`<2^m*RD(q81b^9ON%<WUMGpKL~yg54Z!>3)!8H2iuUXVW&Cnw*}iNRiyDvM;dEfLZg6j>rSdrCZRS55BX0Nc@T&q=HDd)YA?cJF=3&2{vdsJ{JZ?*$U7sW;y-AXs{3L;p5}*<)^=0vUH8jlqNBU%f=WIFKa)PMtYd|1gyD)-Z$D<PYnGJgi7IA5fC&q?z&Qe=<4-IyH?|lCINeJ3H8wvIo7Lr&J=bh;2$1+c&V&d(16G#fyM^o^Jq8x*vrs8U=l;tCPj@zL@o8D7~YOckS?dlI*Zx@;CCHm03qe>0JN+(fXXCT;q08&N!@d#78M@bD*`uSBSIRfk>N|s=CD)5NWDd)S6pcDLQvH@BS06k<`v4LYT6CrKxc=dx$-@Vm+jBR5olIV(h|4}UHd>J2D|*JqJw}>jK<c4+g2*Z7BFS@Acc(Ph@b44g^?5YA~JB3286`N_+SswM4!;E0y9$L>rQ(7f&sbZe{{lJ#IbCsQ|%FhvNf8h1u`gujt-16#AsJ<i+I8pFiYtPZuQeI>yDPq<~q>B?y7TNh?SZ?VbvW~RJ>@AIhxDmUpQ&eNbWYFnz9KVH=s6kO!eG3Y#(0BFd-dYrqP%qX6PRT9?YU_lN4x}tqwSs5pSuE2rcm#{ey~NVk8;>Y+?e>YCiTSwk8Y@10I5g<Sw8L!_iM@RP2!Vyn{w5J>Lq(?ghcP=MG*31_w?niirH<V4IApA1lK5J}8GF)q@O3Uvk}1o{?KNp~EVmEIKXuAp5{&G@(vfAMYt&q{@MJ$vK@OM)~Enz|FV<F6f20myELd2xKiy@b&sXehbBCW`~X1_N~Ps!M4v&jl|()iJ%s<a6q-LRXu67{;jMhLcVGoAJpB6$WkjWO-roN0P8lS>WXZL_G()x2oa43gr+~TsVCOFagol1TO=HTS1*{}?&vu-AN4Nrby_<N_6h0q!^qvDyIaT|XK%f@7@I?ckw~$W8Gz{{k#8_@0qW6@QSUW{2id#d`VL%RAj$;49%zZ#SK-Z(;MRdF8J!&U_fIXY8t+m*<RSX490yC5d*q7jZ0GdoSA|U0d(n^+PJ|<c(25^KANL<fj++R#R+4k^7i17RFfL7yEEuEFalUZoj6_67?xCOqo<4lnozhdQBrD#08u&yaoHg27y-&t-4hgIG1d!3Bh9l{O+dOoEN?wAtNOUJ3l7Sf1zk8|K<b?x-Dd#jl^R>>o!U4>c?NoFDje~%9S2^2rs)*34cz;*x^{A!zBzGPk&|k^s(y&pdF)sFV-1N>l52q4;a!JMYfHveiG7GeKU-Wc0peKe&CWv?nLi(rE)QB$`jPMfI?jE*-JcJAdFY{u|;NQUMYiQ`)P;r~<-({(-om8qsk59H}B$p*!faJZ|F2KSrHjf`?<veA5TqT|Np+uoU3M*qh8SvJG?~~YQmhwPv<vFn+#^8Bmb*-XcgGp8Ka&k9N?DbaB%0O_g5cdEXm@PrF8yOF68tsRo!5X|IAy!kgDztot2n5lVAn`aYNLmM~Rnb$Q>`{)9jFHp2{>`&V=hO-^>VOikwABnL*8%3b$yd738t79_M%wXqL@{|Y9j0asF<;pkx9&BDsAz)~m&>so_wZV`N)P*JX*Z~tTqbzK7>cyR{ou31%|cqgnsnP1`b<)I%P_>4BzI%X?jsHdnj@B&&&{WIH?4(?^&}75bPOz-<rVSGpT$)gY&AEF^+YgBX;Ew`>YCmds%#-C0msSOA+ABwPa*lEPZA0uuD&uubDao_x6|2#7+QW2LxWfh9qck6YdjQG2m$bKk?6C;Rh!#*ZluF)idEF+wm#E2FJf;o0OV_Dp(yHfUYEvGP{bRm-eM+4<hRy`H$Z4qB2bbHdOD_0RF2qsk1=09H5JX$S}3}?12v;)E>BP%aE2kDqzhh=nBI|8;SFme;up<Z`<a0)F+=82H*2U2pZ1+%st5_>q)81yoEmE0Yn#{DkibysJTrqC$mJGaOm={Ki>zbst$uCf=aK_prJ37wXotb+202}*qm409PLKXXPAn)7SQ+P8{WKPF$V47dql?)q@;mIv4a~Y_>Hk~zW@=6$CHS=1#y@4p89cbI8&9FZC2pEuqsTjl3fmZ3oFoeE^xuq0VO%Y+Y?ANT-xL*JmZ!Ck0DfGAJ$=FI^^FiB;!DbNWc@_XdR)#R84(;SPRgMSPOPPf*yPGdFmQb1?eFAQAc~lYjcZ($gJ%salC~w8g;ZRW%5oq8VcXx&XZ_i*02lwqA)|8WM)oa=z)@|Jt6j%Sn7>D0!+<2}oDywsxtz>VgtBse;L9>4cSVtZ+Klyu0>{J6A%prS4IJ5q#u3GGY?(kvhd?&05Lja-OcVmZkP<V72!WyA#t(pTi4r0BbeMJoK6m#A0d727C5?N_=M?9!XHv1Y)@Wn3oLD1_XFbMN7fC|TIe8MxS<%SITIp4(p^Nf1hg}H~SANR=n`8nvmDb$jOKt=V(_E0lFU`)(v4e(neL&?T=WH3H>qQ(<g-SJb50`z8I~Tr=oYczJY~4Q0H!}1k+BhsL1f0Z6#-EHH)4Zp&iWkY=F7}G8<oZJuJ?i+z3)v%(sd>Z9jAduf=mO7PH0DUFtER8uT<lCCgNF1UTRhZ|lw)c%eswi~s`@y=Nk^F{%<=(xW&g+%a&bkb^c~4?<J_src;0bES1^wAhY2A@m|zdGVh}~1S8soJ^Y9iJd0|x{k60Iiz)m|Wfb-Nv?N^H}lx4M_vDuS{3#b8W(0I9v1X9jm#dC5or6~z5<o*PIjugJX{RB>FCZ{-PGNRrH{lP(s;FFKJZ8g;d${0bMD0qCb`5^O46ZV6EQD18Bu14M-1v~n#ZW08r-!FQH7xan<X^sNPaKTb^bjlh4Tq8(<uc|6|dXK%6(r1aSryJvHp1S<Kk&cdf*RQfayr~j81Tozrn<TQy5M?S&X4V2Bc64Sl;H@?eC1MR=E7XE!;jez3b}L&*@wM_H+cV+anH9<=iH2su1}W`6tpoDY(niSVfN26da1|_z2oh(=9SI&TlT3JW6V0Bo4ejA<CH%4D>-)k4px#TU0(}ChwL4I8Eld&3#eE5L09skmEYZ7>785sVAgl25z=Q-Vi>=)3r-&-72>TzT+K6JJ&OklN0U=%=`n;RGPSC59WQEbVC(V-HWvDMhFH-cjyPx&pRu6UnEz{#D10K6jFhu%gFRc4M6$tCLh1h-piC0hr&svj@Hl{1rwbaV%11?0|o!sFRe7t(WiwswN9qgI&1rtX^GZ@b~q(FUX{OkqL1o!_HKv6SiUblH@Rd%o3XvwtzH$7}%bpnhU^Kd91u!;m^HjCMbHAuQb6?`VWVR2239aEPzUOl*7)xo@>LGKYMV26EEI0#!mpr~_jnKsiAU$&lN4CClxSKDeStyYnVcF|UD%ZlEz(EEO(bky)*E9Zy6q$~3rRwd{!3e4pK`T~V3I}nXH9RQICM3qxSMF61D+Nc!(eM~ck0*}a`%dzdm+o28Z*?afPdJZzllu}BOTFUHaTnPjK00<NWvjU+4rUIE7>e_wrKn2`p_Mif%yEqAp#$zpy#!1W+z`qIl3QEwsNxEqW_gLpLUA-{&PO87GjMAQ#f4t#3D^M=FBz?M*ft59SX?5w)d4Uq;u%Rv>$3;`Yd7F(*W7f&M;pU&&OLykQ4-U0i>SN2l3>h=*@*4~{js=AZ<W|WjtvplJO*1Q(rxeBG0<$OzbK%h-2TVi3I1yZ69Et~0Fn9rZwtCD*lQ>G>$u4ztZ>bNRJU6#(O9wO`HyH<(14?P!+R+StbDH@an!IP)<qx?X1Pub_>UGl1JuhB{*i7FC2Wr1L2dep&jq0jooJ<3u)Kc22lF{Ysfj3G$Zg>h}V7Ovn@GH8bsBeeTVWE4MvGTH;AknQMH=X>M*W9j&YJ!A&sd70R<p_DUw^C2sGpW{PdC0K9st-6W>|B;{U_+FB*<!PkxGNY?(l8Ro$?Sj=8x_Y5FZA`vNo*C7Y!(y?)`tvj*Q{n@e})`rDi)AGQy*)q>!aErXni;RQ$y;ccUO66S_Z-r!O>vkZQhJlFe_+bVPVC9L8W>)5v{u5_k598dqFjRm7X)J;J+2L?ZZE5jH#`?LPWW;V#{sh{r};{Ol_R(x-q7VZyS1(o~)Z(8{IviqzQIa-+tUoRY#?PXo4o^Es7#e^)wpfwb8yagMo?Jz~^8gE^IVSo2IYXWn;&_-&Fhixp96}wf}jXqaBXtJ^ifJ-PzzP?eh>jg!+hJp`&-%9S{~E96QK>A%m^*ki@iHh*WPyz_>06wn$RcqZ+_@K>M+lyw7ycGD(LTz(Y3Z9{?+7b*WTy$xw=dD9Yu6lnix|k>QoOIFt+OgG<KBWMHlhn9arm)d$n=<u#S-vJYRDmpSB;;bM7EG8*KKQkkh87|b|M=F*CH()Wmu0j{k>PE*Z?F`79wGoAyDYaG2hdndp2G3IBz8Or6i>}}KK*Zgb*oqJiEdwrB8)wRA0J(|b7AIb6c!GG;Fe=B=(%XRrYZ^MdsfHHluu8%_4=1T&k(kOeyue5Ct8<H8fey+{6>X^OLfO@b7$a}rr&7+1*yC=u5tefrBv2B<taWr_M@?x^J2239<H_!kz7~(da33||Wb32b)C;2|@xzw@Lht7X?^+`8or|EV#qh#!t5+Xzr5+k(HrioA=3@igGffV|H!jZ5}1e0Ju0SSz033w!Ef_o-ys#CgtPFc$7U7EP`u;(T>DgA*Y2_EfBQnF^I6Mv+xZloVUx{uS96jEO2=NUh^Nv{k^E^?6jc<-?{@8IN<3&S)o$?6Iz(+-G?V7Dqivo!uZi_F%#=GbuY*=!|Cj>lXfjuT0k0GZ$uCMNWT<A!Reng)hMvcUlYLxTotWSj}d0ty7j>3|~Y(-YFvi9mhI8Icf8@`7+&phiOtM<YUIRWy|aL5Pi&Y1G1GWGJN%20TDKFQ<`1(IJ8n3RZO9$g3DIJ2*`G$Xv4F2SEqXxj+(o*QxDYZ7#jkX6DwQXYb!s>72RT?v!y^chw;Qj1z(`{YBp_cl<g5Lb_{;#+5N^NV80I=^1u10o|_ufej2CDv8axhe?k(D0|ZyuH>tnL6}h+!oQ6rM7jQ-L<~`n`GeG#H@!7C9tLI)rDJ|o$u($dNIN_<-K-d1&rV3Pk}4O~_#mpW=ML@IMXW66g;i}rq4b`0eB0>u7H3aYW`twI2GtxGE;%qVrzW*e%?8;>mC4#eQ}apKPVaz<qCxNggrki**;5U|H}??N^p>wNMS(j7fDX~lc61E#uCZnBdO2QW=J2n)>@igQn%REmW4DPLaWWt<k;`&vsvR?l%)TyGwmcQ|%11t29U{uOC7$KgA;-)ZoU!A&`PrYTT^501_r3vLnMY8M${@`)9uVb?^7S4`6OFKo8PHv(v_bmn>ef};A&fKMOdlU^Mlu<;hqzC-Ry%{*Xr>R;N8&b#Nld3Z5x5Z{1lnb%0X49CGFGM?N`lO)yx%$<9+c(z4?_WlN+Q8nA{r!0Vf6VwVjqVF<fGYbjRG^9c{a0c8U;o~m(wr;+d8Sb?9c3dyL2q=`olT1FyL_r^2oKHrq=0R@9wmk+T7gzB*e_gzpBq<0y*?MnOd)#=mbSAJ(9a=dei>$Lhf;OZ#!9uyLF#`P;=;i^3bolOQ{w2z0(1jIOuh3qaczC7cN{-95f(HWl}+bLIs7T86hEbPZj($kitZyX_^YFf&v69C~PEv-as~BftJPMC<_F}qMD0?2aCyKVF9AC#jz-f#e&6A9Ss<e0g_NapY2-RWmEP|XF`&Ycr4mNT$mz}NCBUmQ}g5L&r=yczMf9TL#k&!eC|z!mCb|YnhK6bL=r_Pv_2_!U3BT>-P-x<8_wBKWxL6b)89v<T<J08zwFg2ljz4922@*>HI-+T%ClTon|R@N_P~c}6kU4N)QEzbne(J4&R(m8vt~dYV-1c3hlb-Qvq^2!rMkrK`RwZZFn&uDf814f`Uvs~g1#sIr}t@-x^4WBo{z_;FA^R^#BQ~?z59;R?4*fHw7^ikRQ-y0SX6c3SYS-kPaJT%-tX=Sq>Q!ZPcF4&tCUqMlhlEETw^v{TjVAa&6J`Cz5Hfm^$>LyTEu2&c%Nh3avMKf{tk|(pD5yIxy_r%(c~lPQ`gR93^jz6ul_#dSbg{l5GCOQc1Rcir4j*h0HA=gv5|oVA4vou7!=S*B#sk-QurW1D+dn8LG@6<3@V5?5iS}C4kCzDZ~+BQhen3_a4JfHheHF0syL3~co<-U`fws37Y@e-YLF;a>G;5)=@39MVFJ|JIuivTK!5-i6B5z^0VrGLXL{&6*Iy(_lZc=9{AgociK@<z<o@Y{TZVmM_Skr-s=6jS-{-Hn<d1{YDQDAO=la|0o@^gxO=rB)C+)qCGn-L5Q&}~lpG*50GqV)6*WKB4sw;NQPM)IHw%b{^<;tjWG5C8^4MR3c*aQzmsSgd^%QgdMa9GC$1^`eX!=~y(x+$Y_q{BxC$AaTP*}T^>?rzQBX;^@NB@qeYn;^gUn3HmH^>mxIsNP*US;HdUjD1BsbB6C(e{1u<EIdmbIa|yW57{Vs!>ctz3<nGm5mGQG0yDy-h-mJUNpexQBt6oz+ESGvhC6kWOWL51XTQDZB^0X!Ow-?Tc4o6{>l$YI4Y~g08aKMEl$1}SdVEzK+tlS+eIrA0mPQj5wG3N6)Et(i7Gd?*M|u(zZRAt55cJG+^lBALS4&_u-L#5Eb*)A-6KGlj4-uD%iH(yL*eWm+a8fmyjB3j4q*B~4m&myfh@WU;Rh*?RCwdyPvU_%RXWsfaIXxe@>fSxOYdxu4j&r55u=+v5OoRL3lJgjMU^CXnvB=Cc7>Y&9ctlSGMeEpGF+(L*=A1Y62UN{}_MCIA>C(NOHeSy;bKSlCelzEm>g_7hnW2uoJ8SkH%Y~4!!7+t2sT7FHg`wzAd@{Yurku>n6<3!l&eeAA*hZw5=$z8#9(q+=RDJASb*lPZ_57E)^fB&6d>hMdwr=`mO=db&t-q+wpGE6(1)x5xL^iB!MFWB!15p4J5RXpe;eb3KlH{n<_yKfY;Cn-1Ow`SE*Df!8mR4W%0S1KrmHD#m#^BcDDP2>E*>gV4OM87lJVWj?GAQ5Aw;UfHss#IqHM;lxM)&?fo;`4Gypz|U-Ez4v+%7Bkr3dbH)UUJ=wH{FQQlD5Hzw#jIJ)KrvFEtD?C8T?sV|f3_4(I%JS01RYEdTJ{dM|`jc>g!1?K_X(TZNVMX8eB7Wq)ttr(<aDEK|3Y);_=g9NE!}t5kZt<I$R?(yAGdq3Wr1*$jU%=baFd6|eSQGhAM`F408?poWS_rGXJK!X7l{jwMWU`<z!|^0tL}Qnn}V81QBCRP8S!u#x_7$~s(ws_AUgUc-w=SDpqmy^{?p)gpD3IXPiuVM;JCApsf34I2(M5CH!FZ`<)Tc!6i$5TgbRB>F6}+Vq*~AX}$`Q4P8y?L_HOk|rBE*x;Mr0>r#Pg;oioQv|w-I!gc#JfAREK`-GkCiA|~$R)7CCl4esM-mB|7za$Zi1amsImh+c3Du`qqea@;XHN1h4LU=vFQpQrkNpI^M667Ka$*O0hZE|`4>Pu?K!U}!newtDEto3f-Nk3|ha~-UWHKZMs|T-7<paUQ0_EN8k<|qI<q6;JTe@fIOg^1k#p&6@7!J0pU<f(_#t|Daw8{gOZ`@lYYbq7sLecdZe*<w-G>zOZfE%r7WmKLN1Bb7QYZZZ!KtJ4of6eXAk|~$im@qoV+e2x-Sju}B2{JRqA1(&b477wLApkT84+4UrL7vGc;PSsBKdSTBIX_)76%|{ZTl~dn8+ZXeBZ7^GvnZW(wTBQ+{wjq!Me;Rd>JcE0j#@0nbCVtS*o^414W?~0I$f!poNz)va0;gJI*i%Y`-#&i&bEMc-!?8*3(h8YxpcCT?9@Q=<X_}lpsp@N`E~3^dwFbpwJn5F&;rpfwrquGl|e8*?tEh(K&YGnswx-QkGW#t5}=-Q<8;q42vi=GvKed95KJ&;$LIk+HiDn<&dRN@vVCX@;|*mdQCJ4AXvRR67?xQ(=E_ao*@_Rg9)?+o;WL~@zyj(u-C|bM@H?zRs2N#KjBes$o6p7lT(LknUV<j`C`pQ2^bD--_B*_cZC)fp$jb9l&<-HKD`l4{w?UVF029zLZk*^2JaXnf+IDij?9R=$ml{xY4DeDUzMas!G9f2*+s;3l*$C{CvrAvSvB~?Cvr`5=1u74dEC^A{mtzI{ZGX*tL2M@!)_Xba@fD&ADoAnw8s_ZR7g;<$szUf4_Qoe^j>4*XVj{0wN)Y76J!KFDE~0dU=C$Uxpy~-*sXC#649;xDZ{Z)h3!-A0&t@2SBhaij(Im`k%{-$Vgf__tt=rc*EbF!^%Xq>{&R9vHer5`BD@%Ow5IAdry=U;W)lUBr=8*JHVQ+(KBHt^6#r+h>F4prgS8Q^WF#W==sImwwaCFy!8q;!zYZKpu^jaDxZn;}442_hzQ&hz~ObUVMoY;dmyLDYwLVT+TPWwp#rIR^rW1JS-QXlVmQA812T~B!xVF)X*n`859GXR9nf7n+0Mn~v#?vy2a?yAu`)=+ImHp0)nq9=h245xv>><*NorfK=T?!iOxwPUNaCZlOvn9&Z9g<<W&tx6!kK_Aq4g+UsCO<+@KXzA6`B)~iax`9$D8YBA1M@u`&_6Np$x1LXEZnmQ^qEcy%zwaGValY-FhgUizd<g#l@k3I{l#Asc&sxcb8v(C-PW<3rboo>quGe6Mqwk<M?7tZQaB|t-&#WtT;q=*u)QcAr2iu!1E}IVH)t$Z01d51r0J7+?&wShvXtbykxUP7_y%oi_s{ZvQ|M5D)3^%33aiz=6gYr+L&r9x2$^0Woh0A6(PXLc`8iJog(B{6kJuFK>?!bV9xVO34c&Gke23D!GrUwWsimVKcGbIEPBNh~Ce8T)Ky^BhUind+i&dw!H`Uu#&C(4F{p7MSdjexetqS)g^K5_u!35r~sNMH;E`R=4?bDUCf-hiHw77#XKac^Q+6;a)K5l1wn|L4YhR_)^;)2@3cWq{bf4ufphw}}vZU1iZk(>Cdp2G^_04>KR)0yg7O+4%=^nn_lD9e`XJz9g9n;VI`c9eyWn!T#p$cRuCu;K%BD*t>?U*pa(~Wx+W7D?NZ`4?*%%$-_)(85^-2i_y*ZAYRsrSgwEbBQkWxZ&QM22!s$Ma_IqDLa2Tp^4<;J|M=SWz5a|gSD9Swt<1Q4^Zz+8>OjL0WV&+azCh_;8(S#=Y~P|27!OMybtZ9w<L`b#Kl#p6W(O8^cMlwdvi9O7E~`ajRUh^yNZQ1tbY1xwD9%bo7NJavVVX871Jwf<gNyQefCwQSg$i2eZ`I=nVvtrr-y@wzBxTnjhneuV0rb{`nYe?+Gtzr4ob_fmyQAZZ2cs9@gS|I~n`1Cqp<@P!K_p9K8yoAluYxJ=%WD|gYWO^ED#{ji1s%{K+7)Q8BbLKc!O$&lS_ZkuFk4iWC~#;*JG@M7G+%`=RF?7z4qDkU>9WM;72K>Pw+0yw|0S>BoYjEWq7a86ui&!G>2050fg&CBc1h;D+3v{@R(>`%j~yhmikMy7PCcv7dRcY!MK^0)!_v{2<u}|5KcgW^xdU7_=a<h$!e^U?Mj#h7=2KwT2qM%q68CS>w;hYeH6UQ2KM--0gf|IasM?j#J)?Q($7jT!y8J2JT6Lofcav~Ig)W%o3UtGa3YQI_o`|$I+0!$#)%Iyz<36gXG!o?rQkN(Hln%5qJ(b<jinFnmhSd|^V+vZ~d6ys`sqs*lGuV%Pg9JvFS%3G=yqupU4I<KaCQo3U82;WuU@eHx<l4x*P%p`)HH8PssY~>2NwHO$mIM0hEZ>1eY;o0NU+{}!NV>7Fh}ha$xA;hp_+{;IU#1PneC<NMN?WX(eE~HAx-RU95U@5t#1KFOgH(?Nz@#w8ltT?lgLOnA5RQ_|IY3BWX;NPHBO8Q4#3uP3g6t!%z~bTGZbBs6kf+(OG*BRgYQEP7PG~}}q{g#kaPgeyn@a)Bx;I}@3SZH(MT3tYOp*{NWbO-1@RisVVrzwDj)ZpY3J3wiT+7XjD2jL*#B)YAa6fl8zYcoy9j55E37l@8?Zd>JH;c|oC4YhS2Si1{$=3~PFQ3RjiaQx5Y3GY%yexS=Qo#2R5d0{bOCJPfHslvjrzfvGNknBHM|7|y4BZ|Wc02!<N%EI+dqj{dbix55;NK?IK4I-qcRLJ5DB1mhN-R)qxqE_axMw%TL|F@p{W2UJ&i{d1(8NN?VSIM*^4>7C^(anYkX%B~Uc{*YX$OeBh^ZOu8#M@6+JNpr%Cv#2B@Bm{0OcvYIjZ=r4uqUW-gh##i!`%9UCOBR-!<NS^?1vUp(d`C7%wLc?<0JiJ>dgsXaj64rT*V3?9)c|8JL3J7Ul$<8a^%pj2$g-F}avfK+EKK6!q)@dqFVfyfZ;hI1GFAQ8mNH@Ks?b0C>@gmjVuuytrh2&NoUSymyxi>9RmGV-U~&or{9iU5zC6)#>${gAxy{$$BqF_n|X|D+9tdXhAo)iIP<OM2ra4OMd;rTA5=_4-#BWQH0?#rW(*{Dhjq0eid4jB;E{)AnI@ZNSUUAdQe)%TWR<nl*I%6yj)|qum%Pv7Unoq&*|gSMuYi$0z%#bg#Jea_=qB7Ah{mVJqCmK2R_s~dc;f7uzk-GdsB9yTlWpaUxsiFuJ>gz%%VeziQC3KGk^gbE3oQ<+Te2MO!sA|f@oYPlPI!ZOIj_%d3Ce%r?KADYa5vBrC7%$BhM;Hp>|M5@b_PnS3(4`=_1eLHO~%hg8^G+fj~L@<t8We!fcoWwsL3$=z#SMI_Wle5{Fpv@;Cwv2zK<Zg7J2K|I161FNk|+lozUgekvr5D(7-Q0FBH&OS5wk3+Ks$_%f;dY<66|&j|c>5(`_1583qt4yHh$6ONFtOyO;X?ik~6*p)pN9t)!<5^J@Coyg3F;KHq2D{i$VYG%_vY<vzh(>5Hb(gMq?o+Wh_H1}zX3|OuU7hLk(gR}ycGR_)I0F;f=ZNK*oWq=!(K{h2p%u&k?6>!k|xm&5FiiUMruw_vM!9sT-3An&ozzMXuqzCNea1k-k=+Ap}cp!Snkm4d=+N1Qx5O>h1oqcMNW8|fc6+q2s-<y4$LEI4A?Una_5DWR4Gw{V?h-_38?9Fi80%5#vDYo1g$c(*iAD>?9hv@aMkUWCQ5MmB*IT*mBaXiAUox@jElbP8pzKkI*$SV00P~cVkRJUk?X8c7tCq2eoQA*Hm>u;lE?B696X@CaYVgiB%HM{gY4U+HCsi$mSmA}w(0X887OVs&qYyFKkB*T&p@&?xgg>e!z-t%I(psVZ1o$G#O{w$mX2P&?>&)p13Y5gG1xIlW7K>0BIZ3|Q7@R#CB-(E0~CGkk(Y=8>Pm2E?7d5d`lNvs)bzz*!c$K=8&umu<cO~LU^`uvi>A>XyuECU<z4C$hIfJy=&f-M{TMArxuG!|j<q-4Og&Oknx242=3QB0r=7L8ZG@xE-&isTdy9|AHmD>PbIoeFkv@@!jM1L4yVm30qQMD#<Om)Ho&-a=E%Z5lQSWRCy}_wv1C;i8e5!$)3p(#ixef&~&pCoK#A&!oL{Nmv*&qq9V2`Lum#_$uXw-q+d-)k#UC&(O7#vT;A?$YV@?l>s<qke?XGK7{|}6ft`2mRUatLI*zV)aS+6@lf1(`3_O6Xp(W8c-yy<#<LwqbnWPh<0W55^k_Hd?xa{3E0q@+cx*;gM*M(X<@ZwuP6wJe%A5~OoD(*E$XP_j4Yo??bB{R3jO?T{p(cI)7r~#cpLNiM*ADvOS^nCG-yhjL<!Y(`7BT8WS!=cyaY=}{Ag>z$MP%_e>jXaBIvqN)Co$y+CKKj(i_<~om!DE!h{8VSZ}?eyK`OL6%1IP)3cOGFPye0l4^NMWw}R5$FH68A;mv!eKwO5DCgAY<0&!Al>FNfP10OJFd;Rb)U|Ib^8#~Wgh;qi&{;tiJk!19x6&T9pJO{aB)!B*Eq;RCO4nt5D68}QC%QHd{A>2q1M^}~DU<}(AHwsz|KlhROy)f)L)H(^n@Eh{hJnXMSmOvLeHo;fbln*K_92RC!ah&Lb+xS=n$GI*tY$tP(Y6tFgCQ}+Mt;c=F*E8JLZKZJf4II`HT0~Y5D%Jr+L)=75bp!oHBi=vPZd0I<0$A~TT^|+DqLu~%Y=M6y*r4yc9a><$oix!8Lf}@`l7~hKAILQJ7}aYq&%c%rwcgr2>`hORnzIl;41-AbU-7gnRHcY)tNT}n%^!*9D=xY9xlxTmTT~U?FpaPS`m^ynoiSU4Sr{I#VCqX{0uI2*3_M=hbJ+y!V&Yx&W{g5j_bIyb7Re%GhoJTTr|~ObDUV~{y-8jq^`^o?ifqo5;0-VsPgk<zzdw<MCPMiHMa5&!_ryg;y>)A9&ty(^wFdJmRS*n6qZ^5mPk&qjsaz@-r|wbBcff(z5{-99dIwc{vM|N@f|C|mJoOow5%UQ$eJ{T7D!3}YCxf!XK$t~fzx|biX3ydNizxPCCS{jYqG>y>gc#Pj?tq|LTtn~Ud3G{?`WZQwG3e~1$Ss98aG2^#EuIlxVxahv$-#&piU#4?q^Y46`0c;nWuL<mWmQz(1`+RzTQ4j&4mb0=ez>j<#z8}D%eu0`LS)8SszNPcRF?`f47NKuhCSsv&f=!+UMB<ko>{*vGxblIzz<;{^!nXLGe)8aI;W!OeOHV#VGd_+C?SyZ0<8mx;5W?rxk<k{^uv1_FjQ$U;EKb9%ir}^TyUetW%jRmD10x9MmX9^b_BQWW3Hl}Vt_pecW3BN34zwmopdTkl0L-e1h?*oj6ds}nvuPOxe8*0X6<}BT#WT%rIv}I)|l87Zbg|=aCeD;hP%TDl3NPH^K0iY3jxv{YI$<W*q2N^w-TEz0R3Z}B04^u+kc61J$=|*0;GNkrKwrnp`PKiOqnrn*g>R}K!fL1!hOgqcRi~`%pgOI1{tP!6L3;id97Pj%FkvK3|j47ELanOZ}gW&9`Kc9jS1#fLQZys9Zyt@l5x|c9D9mKU4<hPt@~R@W?E7n1X^){0S7!E_%}d6Gsxi-$r16vY?VZ#gTH#be!~U(a1;{{N@coK_r!_gVnbAIW{m3UlncLFx!Y|yzGtAZU%^1v8@gyVh0r?r?+{jSzkT;v&Q-N7+ZM8V^=Xi*3Iv-XqFv$P=9YNKUbA6ee`-)oot}5dyav61PCZ#4!c`#DjGV@8i88(yY0p6RSl3sAi=y=7%Ap?9k`)Y70Mu^dt17U2`dVwND}`#Qa`$G(uOiG-Z<%{R{iC~gDY=gTjXIl4?bJ+NY&#4)$V<m43y~3yK<mwgy7T83z%N{3AxZfLUl(~u*H9u3loNdZo~_GH>Eb^<V#!|O31bXDba0@=^OE?}C80ez1+35)q{QOS08_94!4v<rX)l`pP#qbUOHt(7z9BFg#yF4xhP@$NF+8Y@@wYhco)eNK5E)6x6!VjYy^-yl!!kyy`~?<Ms88Hlu$|x_7z=`4#Kl8v+TzPM9H-)~$M|v>C-`oWS<-a?D*Q&(;k2T>FGLkGgkz8#kC2ElV7s^RTc`EX4Ls{A?*kn~zbj4&VpGz6tPLeQ<`EbWje}e}^&)mmI|q6Xn(21v)w5r}kbwk*W9clR&jY*v02pvU+g#e@9tlRxj+w?JNBWErgtndqi<Cf0pV*Rw*>azHRT4?+N#Ug19IT1uOPjdt=163q?fi&D7+z6|I3ee~IdMSE#TPIsue=HMBM#CN_N)Z6@Top##ipp^Y_XBlC&{8b!i&|YfQvq&A|=vf)*Q<QHcfJyT*O@Z4behfih^--%X=it_ha%U(rU)f6J*9XE95gh%Gm*kwPD!?#N&@R(1+$#&jODx|La%3fHnHnL&n?=w*O?PpP3*=UNYhDg`_ps9^fI=q2Mo>r^cGpVG88cTsJ2WzxbBR2KHJp!aH}n1S#{&`Jg<UmUKa9Fa-A7rCu-Yqv#m?>6JjW^fGsP(R0>*dI1^%Vt=n)y2_khhzFJXmPOcakJ-@^?g(&s)$8r2n^u&%YG(=zyTn%Rq9T%)_{lHXM#2!Xyt0~2eQ`&HQ=GQ5d^$71iH|R0mRxvw&$8NDmL$w#q1E~FyZ{u;0$Dg8h}sl;+`DpP@S?3G7BLn>>W*a65YL4)C{!%o=vxquSgZ6aTS1NlG|v+BFcWE)G<RD@7`7{$yWSFz+Z$~=n9QH-(@|m3*leOh)dG0xQ1i3Ukh%K>);bpa*)*^90zcSs(F@_Hq&lZjGp6ig`YM1}P%o(1G})LHvkK&Xn^L!NJ6bONse9@+Ro#=-rw6;}6=1(mrn92#+UR=@5X2$}K(P-56IBE~E#8no5d{=_PiDql`J{gJoAIyGC6;M{-2CO*3Pn(ig}9`UPtugz$$m45bV8&iGYW}CGW)MZ23zvWZNZ@5gn+?_xBDr!L)VST8z6oS7RTiG*%}jlOL+2(BXtiYc>)LV@;>DyNTNA+XkozTa@N$r@z55+YbdO?wl3o+5^$>r|GoG;-A_Ra0k|9~U-?js6&MxQ>qhSm@zsNv00xG-N_nX}@&D1xanxyXI|ryN!!Ky!|4LT~IiFxFBr{60{;Kk|ns8X$Q)7-<yXDd6Y{!{1lw82)Bf+#vfhB5HQ9jd(pq*B8Ush|I7VVUz9kEqkv|(PcGSuC8GT+=CXM>6pTzuh8J5|rTKk~<dC~mVQp9a6yhk;vo+)@CRj-OW*g)AKjAQh&=%{yH+oaD-}{Fyaq{GH82*QR_<D8g~mmQVaU1)esQzTVvuvp%SQ)-@$j4F&#X2%6D@$QL-PYD|8N_RJy&W+!bBMjZ+RmgaQsW?_C=AOtV*4BL`$a_W#wx&~YW!h8gGl+FZ#HcJT<8oAQ~RcCg$L_$Nn9|3}Cu0xJAdIHtpPkl^|{k6IOD$=z4D_BHD3D=?{ihKWg`3r=D9`%7B8lbHF5qM5&O%yPMb`J?#kq^>=z5hvs<~|EzdY&?2&O%gSUcZ9S5PvdE@n4?J$&Jk^-?GkRd=kMcXDDzY7X;(42q&+H#?Rbq*j{Mltm#}*|DC($`K4_vAncBhc{YjH^$C*!pW}yIZdv}~BHgt%@^}3z-m7h;8|wi;fhPKv#Pua8r4MqQ5h%bbC+EP5-o_^Qb$s1lh>N<!c-|Znd_oLT+L-Ql_J@L!5OcP_kOrIDeQ-zzO#tWoP}!Y#X|7-sI!=V=3~)zIx-eS3?d7j@rq-#Qt)R4=vSaDNBVSQO2Q&OgLj^l-L~X>Y&>Km(DuQq?+wcPyiWu9tP(%aQ$B-w?-tKeA!`*lHeR<m{llcWcfmuKqdl(HSm*O&ePp&+@EltuQyC@O#qmv<J6qxCHopD$Pek=bg$I&RHp$V{p^t%af-VKSjKPwi^=K>;-S=3@0+;T1dFj9BJU}#>ii(x!n#;lUfTz~~|5g^GIiR<r$M&INoBlcFz(Bvhsj*A#diZiP~PA)L|rN<>E+uGzdyc?{hDtc94?D*}S34gs~({L_(1jP6)i;L?s@<6W(2rUoc#;R~j7z}L!IZ)?K!)JArtuqzni6P`m$}~<a90kqoMln;K5$o{XK|etnS81((g>`B+lTYH7;9+vi%_BrTfN-U5I1A2ke!7*eQ8a-?F*N;oxOUGowrD3633C|R{}6<(?3?N5{Z4&D7v?jjySy0{4o+{ih*od=oYcB>^b#v_yqhYw)9a>?2W(C=^Gix^M;y<$IlV}j5yCwZgf0bobA4X0`}|<EE^1m{Ax!~Huo<4Y%j8OClgOvD`GJ4k7Q$RxcUvn9S)&z)7_LFUC`kSTRs;D5k9VI_RsLg~U|rj1dc&+YD5XP>26uyQ2G)Tjn;RsQ-sT%-(ux={W8)Y~%q^Uv)l%lr|2txNT(%oe3}6!o1Q7M1ArOKf8!Rp9|G%SM0iYMYQJRyijFYiB48+mpcS*ZIY?5VS3;fL{jnI-&07EexEQB*pRP3|0sLR?#V6K2Pb*`HtFSJ!og~d6*(#uqto+()<!e%^%!Qg{Hp#0hC_0s#PTys3ofAg)Wt0*0Y1_w|Qoi6){W;d(acVe+--x=YI?gf5W!YO2CS4*%(M<$ZWl1;No-KB<R5r4{>c=2P@RKn+j`I5~Fp)f_nbo!0_h(*B%>j|a_!BW!dEVs-&OC|;#gAqfZ$ULU?wfkVCn!Y;~e$LSVcxT$`1JWB2qXC~zJOyeO0pbp8vI8ja(B^9lX#fXRmON&+qdoV?b(Zeg@U@w!dlR9ojou(1U8v0nch_$GlmP=)?q(h=@a8UrnjWq#kEQZH&yee9Hj2WC4$OjshES*1I7u(Y1j*9VA6Ei=#g~tt14e+#n8^c`8(P?KsRTWoSHVNfKxdYBy_$2N^QilSURRaUe<%`)8Yy!1RNd0+3+8$-BO|utLvYXlU;D`9{IUP$C#R%M_xC|^{5VEG7=+x}r;|pL+(@|{6dbLK({m&YG0bU)pUYEEpIVW-nuGzW5k(YOGPl~msfL4Klv8O)cJ7U{4nZpaZqcXL@KkEcFJh56JCB?QEd}M==I2VmN=Pzqktr!qVf`a`$P_IvIF^AX-a7x+4}b?}`&LuqtBRmQxFINl4z=DQ0pwES0IBq}2zx|TwM&)}U3F*o*to8D<SFAhJ;YHwLPdclUQ=}=#&#DpVgyhz*cs?7yt|o!j%t^ifu`!vx7@~Rms{DgGLip0NHs>=Puc%@cYxFe9z3u3oGI9uz0V_ARpdB8Q}ePI_8i5Ah1Hzw@Rz~zD6b$j6(;8OH0z4)lnf@(JSfAt1G)zJFciQpkMX^e+?w-3$<A~bi{~Qc)dmTJWDvv0@P>T~$?xD9syJY>um!w@a$<lVsxYKY5r^HRRNz8Du8AWi|1t_d6#(cNF4#V-(Fr+sE!j`VdpuCVP_|;6UZ82`zQ3xd&g6bV5gj=wstP4QXXf8#;2GjTkW@K)flnM3XEh*#92_YF-odE`*x^XK8dYjdc0#)RwV4V5ae+;j6o@RzljI}=t@sA(uPfKl+}y{XerX$d;1&^<nQU5)bs2)4JRh;hE?a!+o;$QgQ8@pA$7!VsEVcmimi?~%I$K6EXVO|5YJ$i@?*q55s&UGE-4<n-CT}6;6hgn_SxOZ`BZDVv9gh%H#A#}%H`;|5O2%WCpO2c86cp3iKSmkPNGizGe~kIY5H}34^{AAM@)ZFJ0+bks<vmqaI<Ou#s|%@yTX{B|<+R@rJYwlWir8DmR-vZFMWwv}aa-ncdN++mS|!K(y=o>lbj*1BwRB6KOXQG0F=LBFiE^eXnh)HINf247bs4oqK<Eu+RzYa3y@BROJ*=4jYPJ30Ru!zz2(*wKH5JDyMZz7zP4VQo0d{z!g&w6}L=!?JzeBo*xZp;4V#q#ut7Z@ofdPEYgfbjxlh#-j;4y^Wn4@2O>P5Ra9+CVDF<$+`fo)J4_T}ujU0hKT{F3h<pe$)(RgGzk;1Kh&QH_ak$`#t=%~4H99nM)Xz7{^fX@m$vsUD>=S<~}?Jd<3cTB&(qnn-mdnBm>@5$X|bwXyPM=FQBu@>{0f96>cKb&9b7g)z2?B?1%%bb+dBoQLCyP)nT<DJNFKTs<N}0-}f&zG?t;Hlj=A>3}z+VEOZ}i@UY>%4F!xnM|D>kWG?&RY23<opIOX+zT!XIFUuX;5QpdN=x;|M$*1$T1q&Tzxk0)T{*LF;+;H)Ly&&z(Fp_Ga3JKS4j<vGcFZy`*i{5&G6P%d-ywF0<cLGe*YfYEhQWoRWk!`d7Kn5rd3*Wu_cCmUF$Zp<g9G|D;Y*FJ^ETnAZW9p|5YAG4*1Dx60LPGF#?TSy!uY7UYB8yO+4m4(#p{Q#0|m3q2oBald8`>B5IiB^c)hvaw@E4RAtiFe$dWA1{qW&=oN^^@|Ihb)T8k9IT_WH?Ftnzqh(v?ol!^B=`TG`A+glp5Ftf>Zz%FnO(Zf7Ka-5~q^u(J!7t@gE;n@*<o*j!zL|<4Y9RixABEVY~^Zv1YNV2q$j`#!}0ICt}KG3K*eZ&59-Oi%ou*@8dx2tQ?oO#$AdG}Q{f4!u>J~?No$E%5M1akZ`S{DnO%(Y8Ba7pUET!Fb3c!N?%!2|+RK)p{eQKQotSI0c`D-!t%=%)?O2bssGR@)z4fMQ2Yxpqv$lZ6h2B~3<qIw{u>i<V=3r@!(YpKC<NphR%Ln;Jkc2_MUz*8Zxqzy(-}R~!i(Sc*#d!b{R0HpMr7N&FH91x8q4@?iZ+wY6c1^NqyL3XIKYkXYq=gw6=yuAiE@JQg-By_!Y<q{bGju)!!enF@I5Rn6%H*L*T6wN_nkw4*L^w~}1jclM#&+TK<;t>n)ha0eA2e;HlKa^;Whu3z=?{g9P<^+qOqZyI}N`W8apwd&NL^gr(k4U7+X5plOW0)Fc@X1A<q(yD?PiZXi6uB7BL+}z{JOlHS=a`AxG6by>o@*3u;BI2<hn>bKsXtZqpeC6)#RzDf2L}mfxBFbqFJ)DEh4D9)ZD!f|*QkA@3!b7-8VF%`K^*A}Qx7>`XM-^ewvPWSsxF@W@eUEiWe~!ApY~A0-;;r0T+TTs8%J4_kT5Gq0CMY8UsEK2ini*F918d>QrS)j9wp+*C8eBqN>S~_bI?2@%iR8^JnqBHkiLY-@+Ob-Ma_d8b)sA~!f;PW2)J?`H-OH`!ggNB1^`faqhgnS-ch+S=ss4scN_&^SLKgTURD5x;#QL!pN`uB#gn^cUb#>aXz$UelR`)uF7=sq5hxl<L(O5CzDd;+=83#crkSCa~OQNdf@Plp+*2yD&xWwYVc|I>0!im8UarT=m3oNtC4>UNFY4YE+9fA}vkTMRIib_`vzsQ5o&8G{z*(?!(mM;Q?9#t#`&0T-i%yvNvADR*N^D?NzkOr@>u|ZczKYL>T$GRx0d7g2?S6iToUvcVOGzD3R=?sv*T1+-zHm39A<@gG02WlB>UBtbMC)z|b6GZyPZbYRO@<4Pf^fDw|{J8c#Ym;p3qLEBGU97jh>!>}Kq?ZXync$IPbp`f8tTgO`D<za<un@4TI!kq-p(1o1%!&s%53*<dQ)(aZ+6Hp*RPZh!wzG{VOQ?QUXvR-jer9iYhr~<z+O=N;&Jdgw2LQ0$jj}MVG8DB^%M=|mu>)Z@P}-RDAf>*9XvWYp>P0OJjjq>gVT!i5^^+uwse&Vt8_sA$U8C?_SIC)9im17w@6CXpo2A|>r%DuwKx$(C9CM~TLoR|#h~{dD`5_gOMijbYbD<u6WRe@>R4{VACUtq(FBxbvyPi@%-J$qq0wI({WM`z6UvWlG_A+>5+68QeI6y7F?GKc-#P+`XSxQ0A%s@Wh9=8xLwljD2x1}5+W&T!fCk9IA6Y!M;Gv3-bmp5j}CmfWXCO#_%xkHs%W0oi2YeXwa3*Gu&43$9{D@(43%nh_TAo-D)n6ZE<<KENrLtWD9AWRS4?lg0zh*pVM-PF(W7ZCrNlC{UWDNl)|HNerPA&{Gbda2HBo~j~0Eolq~Sp;!gc~eX!ohc)TJQ&OupZ`r*XohLQCTB*-+@ox@(ylYUy3?zxw)Mx-I5XdFhM$XR6v*}szu|Nc_tIg}-d6?$1i;2ad8SYMj=7#O*0X#Typ~SAp!?411oQl^Xqx4)mn77<3%NYf$s^Cp1Eu|%?ASDir$CY3?6nWp0Rs|ec^Rn6>>3bNXNKQDL#+6bgE6>?b<Jk%ifA|}*p5EDy`8=IQpt#LeklzgZ!o7NPn;J%gcKFYPu1m&bfH!i$FTLiKQkca4o@wt2^VrHtuw`Jw};AM$2z`rjM0NRohpf%+<oc5+>^t^04+({akl(U2#<o1hCgYak;&mM_pColeOG(LU2qA!jiloBSqzSX!p7V&K&~wD@m?yT&Pahu6o&PX`Xr;vIWF5-Nl#h{>l>jYGYiO8y|j^d0W?-`(zkvmRFQbH`-S-XGCYji_{ohoqQ7$RhzSLT^M--zPr2sjYRD-qOBM0ooacD&W1kTlHtPt&#|rZsj5G$<U}*f>Z7I8HpE7C_xzy}+ie_NLVLk6f9n7NAn2iB{Z@($lZc^=k$P&D(<S-Vqku3wF?eLI2gcP+X6r^faDV9pa;cu}UX`LArAdWiH{}`?p+(!t$%22r-Vfzqk>lh47qJ&z`g&H;QJVAJR0W|{#XPi667$^0$orY*#(6ODm!*BLbZ4*FNC+O@BrYHtUX$}bEZfd*%7?kfhe$W`mm75!Eo?S^CT(SRXDKGea-O*XrcGd>^mlpVf5~)Wh-MOm85Jvo3V6LTetB)`&Zka_4iT$%8O|N|@#OT%-R2W02p}Ki+INr)qLI@_s)!c1M3`JL@3y{#}C_a14wUVniwRH64sxy*?!5ej@+O42hQHzzvxJ>B?ySAq4H0?j>e6DWMc%BpA5hN99Ah%2qEy#;#)CB^Mt3V0g=&uQ07v)sFd3|es&Pr%8GiNA3$K7$*In&4>OQidki3U$RCMH#-9A}8QCqC%L_vxP{$fnPjb)Lq7hXS(mCUXDNHRf}j?u~~N3YaNw;9IOOx~Kjn2H#Ss@+=!gAdr?YA}TXsBhpf35!wUmy2kVB3$je#oq1DB3fffBT?9-CDH6D%VJP9EMc9Sfro{gs$awou&PkKd<qqM5Z$sPW6)R)3k7tAFOp#M=4(avjNk$NmVpyVKWvyp-PYnK<zDlfAW!X+Wi7aOOGodgIQX6@z$6=RcwQ_!sxuWfcqj}0Bz&Z<wHLD<>9(j<6dku;cOG-GiHqL{<^JcJ`P)L6l^noi8fsY%6Vj+xc<osfEHjr(E#LDze<zi?<XO*_+YKSeM{j{gTo;7JmH7l?}+5@ofh7aee6y|dq-;t%y{@wDU@hP*{+2|WL{sf=)96@;XL8yy;ok#<lNq(==qiO5^-(agYj)e^(%R#wA&<382Dy`$RPc1eZ@DY#DtyuAqpUO1P4dLD(ZuvpncfEg6QC!bfk<2()gC@L&3oaY0u%04=p=}-iA@epMrtN&35xOJ{LEnNc2VD4*0NOx37ci{X5t#2b#XyhE<U4Rvh+bSG0bSVO)EXOW$AtteC5okbJ2dDm<KLZQSp^n`25}Q+Dz{|Yp(Wx)kP$Tt04{VK7|Rf4MngQZxU&1YihrV#w;t<<?*%X0)JfYPTRLxV@>8ff{d3vGuq-tooK5+nzDT+&@tdYfA@$FXAb~uVv$XsSl5;3UKD!jv5dbg@OK|!-F)P))Kwr)=*glBe)6F_vOF;Gm(X23J5lG1-{1f75J4q7h#K!OH-OBy~Vfb8QT2EPBWVXh7nes+2uuF~)Ie7K{?+BoD=wda5i~j0Mr)R7<V3a+qG<X{lhif^~K+{2kgpwvFj~~Hi%dUrIcu|r$D+Q^2z({p`RUNTw#7ivNY|gswKt`rgJ}Bun=ZJM`y#LA@Kw>!EmWZ_Wo4EeCuzm%@CSWWfZ{Wz`n!u9;h+Y5_%}o{PY$;17Y66@4nz3*~DeLeo&w%lf=}$u~@O~l+*b=<H7+sV6`;rW4YNcfBh%&Lcci_QCAfDyX%s2N?^YG08ixJxjL8eJ%2Z)2-Urt5IE<P&Pfc%YWv@;&yBb}r42K$u~<Ak)b;^nhAyL|}PHii#a?>uT`7;E31(M?zb!c-y`{vE);pcO&yx~#O;4wNB{Vp{G*;zj`+h-f1#v0LUN$Zth^;hd_GQ6I~CAsBHs5GwMw%*O(!7Y0s~9$gWi=RN6LQ3lQOUZ0AIq1)?qeIqyvD!_wWk4EbV?I5Ap4R)PckKS%^<e#{SjZB1_80O26PdEk0=++qc4pTDzBb3lp6yPVyo$?`k`&VAAb097S9QS-6o&hp`Mt8z<@M*L9yxB`<S7^VJpo+KNNU=36iEjZq^op#RH{jHZn8H0(U0;}vN}<~Oy=?8O0qu$5>GgG#9p5M730{gXy;=MWbd^--k%#bXDwT+RmPc(x<$E<(A+JYU9#NQmh5aJaUBrhB6%VYjLZ)DW@Wf*X9xc+MRg**H==!V0ZQRBb(o+d>AV&ZIE|3<PJ+HuhKcE1TJV{c`PrQiplUkc`NaR)#oqPY6b?;%5bQ;c^@7c1}ClxvAO0VcC);NMyMYq{JM>yX}AE0BzRk?9{i0F){xvc|HkO#tR@?LOAbeJaH$g2TjqyroQU=@THlUx+6^8`JzQ0={4R)@dIC1dEYp@}4(i{}`5O`9DLslQj5e4cN5_b2{0VCTqtV1O=AXtfry`)#mz=O9Ixo%>}Cw9z>)E*XeUy?w~_o6{7wYsL|&acBcK2q#1W1h1g9{hDz2)pIB@Ptqy=3FQbJ-CDUAL|_2?M7VgGiB4E7m?sII;2Oh?gn-Jn?GO7?nQ>E_=aCq0>Y4H*f}LpuIhMsXg3b9EOsRtC>Rus>?VbIk#8^~9Pi1Ucln#oxtM*<^yz%tr(CW{Knuu8;D!1SDbV{+}6oCW;XgW}`Q!l{(Od-fz7N>RCTaO0L9f!|DoqCRtuGB$?A?FHL-3#EU1p?`&lyt3+jFch@&OAxZkzjBhy~JK~4%{$|Ep7-+RM)xsnQNoxvr##PnX=<CmWa;=><C9(EzSgJV!9q05beb&ra4(!qAI`_JhPcE{jToJ_zWPxi?x8{a>A`3l6dZQgBDh|0?bDjS3AD++iG@~q4vM`I&CyVEL&o&1SVD))8S9icwG^KwrtP=)JM!lAj-3x2yrnY&s@j~nM<Svw_+EEi-=O<G`?J%Uv`01)IkB;3T~J2#ssRfQruC;+&NSM!A2K{*7OZ9$lZlCDF#2@dkV8#j<=f=MT9}}Q;2G+;F2G)O3hRWZN65}HLDE7Da8gQPbILsGC+6+ivHoC5PIKRwoZcslw>sC9<f7Vh+w689Pk&Q0~V*E7-aO|U+02SD4-*|P6D09VvhX|rdT{AUJ0^~sSelKn|Y===l{?K>&D!SB&Yo#29}iqx4~h=inbc4xOY9@nV9*iUv<42<<fIbZDUB0MHI-`vYn&1Cin129yZeo=qS>kM4HL`7>2;Yg>lCQ^W}in+X-+UucOTI`zVrcqlA{s_Q%n_`4a2wX#aiJW)1ZkozKeJ)xh;)qAr&(PqfVY4Ls$Sh-bl>@M=&=Wg<Tgxb{(12psFgkv+4+dNfZ{YT)9&Qfs3LUr<smpkg(!c0;QiR6jFNFhZuq)*O(2{A38_7Oo*YS(HOP%Rss!$CPLUVu<Kpduie>kd_23O<Kst)=W*#wKY@#ft6+qoqN&U)I+}R%e#XtRsilRi;M#iFm;h7hm5&&n6Y6Lr%=a%m49Vynymyn)YPc4SUSSya{%4lE6~tnd`dTpB>7+(B%Cp@)pHl5_I!1Q<N$9fP`pK~5C7V_H<25y$e5cx@XT`bu`LXr%aL`=N0M*GFQpEER4khOR9hREB}jE=iJ|x=zWq>NAz2a++J%QB4=F5#V=QDcc<3n%WKw4|cYkYJiI6;eH4_s`lZCx9FJVX_2z^GdUj_m4d7>f$>uuFt>gRg|2LdVXAA?TH)RKLy#UDm58xnX9VJuD){^ht2I+K75+=tB73RcJlj{6~I$tj8_SPh8-RNqthbIxZZk)t1*-T$)&B=Qzu1)@-)^1*s`1GB+y=R;Yu50kO>!y|G#H5cn90&N#vtqwljGr#ybe05jL0U-iX0w}^yiAq<&5O(|NF}bDewX9$G1(*atdC`ib8Vl6yxs%cf<wz>Xwghj|JmWNTw6R)2b(Aa)If!<9Sh>+ka_)MBYs_MIg1ECI)eLq3;QvUs{!&CLpB@B~QY*bNGToWbr3u^6M2@kw(F|~*rbrkS$%uw+DZY@jh*Hrn@!eO;SJesX|IFJLGndApvm5Z_ovd&kWxiu}W7{wfQ*`C{3xsUd*CsG@wx)+PfJIeFB{j=ru_iKsR}om_=Oy;M*}Jy06Fi+g+Xmlcd@5EDd{{;G@asB)0hvi}RdSHzg_|C4uJ&Qby%M%J_s3gg9{~VCkcNjZsxvPHFlCZ&$pR8&z%vHArKWz+dsKYiwP7wNJA)GZsYW_c4xtn|+BR5rp;RW>PwxE?qSF&^1G|KuBwLopVgErt#SH0#US(SEa>Vy;w5#<bP!SUutA7EvqR|@>PiZs7D7Wh0;r)J5q57sWZxs%cND{|r3xx^^n%>)jk5xgvF#t`>ZZ$ob%}?n7-ph)Ogt79c`*n>GvHf*ljH%^{&BX!4)z-=D-Z=+3P_VYt&@|@3>}f%`@1Bp5DAnW(#XP6t5b@^SG|9*2^!|I8`z@AhRXZY2HG-$R_?lgQa(Fe?G@f^`H+L(L<KC>oOK8i4D&ki98%tTEa**_nl{dD0>t^3ievc9YdGB3qo`y}s`$v-z)-N)KXRjgLt^jHZpAshS#{Q`X?{+0PrcB2EqInv;sw;{Z@A)x5l!B9T8;D_<F-tW9q4^OgF91?9o}~=yWTdWySg*VuQ1&tt2A^)Bv;*q5t)mGP<L{daDAlzm2$B;}IW|?G)O^Pp-MF8eblP|t{tGNYoXF8LguSmKb}j>?Zd05<G9c6$?<ayy;9X$(CQ*F`;5p6|Hj120!Vj<26tj1ymS^P1q>LU9?H3XtGR^GCg#pFhtFW0`fz&=sqy}`nOxXO@tC!UUCK2w?@?hVQhwGcaQugP=hsBLa+z@s34E(pQP(Pk+6nRbyj|6Vd0rE8vMZ8u?oL{a}39-|NoRwNv*bNgY8MO$4%$}`PbVL87XW~g?X<SEE$cjk`rxP6g_x9r~yv;$%K+JHKM$OID7maAPO_NGHn5v518#$=p)&kk(c~oZ8twuFvciUK=XR$2D-pB236y}LQhZQDFyn&g!<tn5&Qc%*`FBIh7m)YTHJ3JR81OlR3oNjbyGP-DVo2xN``luSaP_n!5hfHA6qzCC7YU@4fqp(F-BXUr62%|5ju&nLTK%Nm1(8f^2>>8^N+E=a`y|(@Rn_@r4;=Y#^pl#L<3wG~dHu(UsNr>$T&s?mZG_a$E_y*fe=r)AsluerdVOAoH?M@R&{oAW$bC?9a48`k{n8*1AN?RkYu-f@qE=RBTQ{aE=7;Vp6s<klM@x<kw-13JEe{|J|Q2g>7p&|DbTW0j8Q=)@0Eu5W+a6Kc7WzU8N9G93#8UH<_9X#=+q*ngNRixu^9jP3)xzg>Pstrnuz)If)BLK|vl0}GP*gz%_P-?#n|4X$Q$iFRH+3F05I$Bcbr-r-Fs+vgTpr)3DxRI}m!xX<5hZFZMqT#O8Vr9OlHGR|=wA8}1M1sJApPJ>2CX5if3Y5o<+Fy~BiUD{P3X|_{)yQ+~XjyfQf3LLaLDx02ERdKl1X3cN@Dem9<M=g4NX~6Z{3>Gm(jt0ed)uqHpaY1pV=3urG@uJxShp#jS9FE|py*9Li$ruBNRSKPqe7Z+oh7>~d&mc=L>d`hzD&i85IXL{th(g@MEcc8%OgD!<XR`a9fEudk_&j%Ali94Az6nF(&eBHqCbA$w?TBNyFsq5ScDUl(GCux+e;keHs>CWykglq8;g@W@~=9x;&ol=V$$8TmK*R0ol~H#XW`5*V9JXlnY;WjOee2+$;)2!5R}?ytXSX&<C8rT3GBn-UH#Pl(sZkgm{fA!FOe%LFJ_4k=*zsBBBv<wOtEmNIA=y!c@)8Zj}Y*4%na4P%s?3`A=^a_eBC~wXTcJ<Gf7j%P2hHv7dmf_(EyQxncmrOGvn$k9)%qL;Tq%<7k0g4zi5}7UUZ<)CJ4_e%|cM*XEt|K!6!#PE6UBcczr3X3KJn6wvm2F91`&`)P7LJA+Wh4oB1uJvcy-+5Yw1D1&a_v^{uaB40bWIo3IuMj#j%n5bL1Bad=krhM=?=SDlG?)g$&vIB@d>fxg9a<Wr?v;d*c1SW?;9w1T$sG>&3b@odD?_7E>r1*j3{i%PBf`d+UkU!MR~Fi8A{0D6NNeTsw!X%2l5wRj|D%$V09WAhEfuD!lpk!-UNkyrm7v>3wRq;-qgcMA?p^t8nj1%NEwa(4n@vEoj;o8`ZeyWbRYkk$>T=p&UB7OKyo`YO=%qLZEF-cqHWLbjpCrJm=UC6;(=M-KzF%ys@GS_sw7?h<;JreAxs^<~d9Ex^pMxYB98x1fU7o1BYC`{+*q;u)!}vi@6^Ny8mH*Qu3=Ly@Nu;?27t30ImVL8sMJPOg<|Q)I~7o!a6hkNu_(xNalfcz!B0JT_Io795i&VZbDgyTivMbAh?0+6C_X1ME}#AnHA=s(Jl1otdwhb!TfAJE8fliG1ZC)AhTnHA#j8fq0*mp#9H1>Wo`^kIEcl%I?&Yacxf*()?BaPZ^w;OF*>*#$(*KU`EHUQz-~Q+(gtKjsS3A4iK04l%w&EBE2&XK%JKWT;NJZkxByd%~9GCT>}F*vo9-lu5?tkVg+zPJjypu2#Wj@D?gc(-eYTjzVXwGX9><L6PGkuHSigkOp6(J<DIDI!F#*64hp^#s2gVH$ZMpu|Do<JtUcptCIn`X5LF`xQckiBYB~VAyx*%Dj3oqB<MoagBA3inv-(RmKrVO2q_*;oF3M&flT>yjRcSZX&Nf9<iUpG5Z4eS+T#E$0ZG%EmK*UtJ9F|nYtC6QP0eKX;&pmkX8YNi3dPhwX6%l-rdfq41zLqHSCCa`YRDY@rK7qb`#eV|@X$UmnCd45=6-|@`+?Ml>I`qHW3k*D3t-{541sWEGA?go=#R?19$;}^O6qJ5$AhYwwpm^Mro?cQ5^)#ZT36F3&1crd1#du8gcItPW=GYtXu`fBtgAc)#G_bOhDx0iYZ;l7cK;_Dz$!Fb>TZjr}YihF+q6%RMH5?^htb0uX`j~cwd0ZphvQFTTfkY?tBMOdOBlb2x)wy#Sh*>ORueGXaG!ckA0hFAjExe$FScflaR6v<uNklYDJB|VV6@CzC9p<A<IC8}&%dd*+aBNeZNlC(9V$u%_c%M0hURq0*0F`J^TCOxp>K9d`rwk-as_c2&p(69kxF+tA`cD6|<rQ?{L5+@Y(GYw+w0z0a-@@FK+weO3qs}`XFe-NwjEYf4oTQ^g{aQt&MBToVNtFy6wieD_WdtyR9jhzHk5}9`T-r;J()I0ITo#$mG<u&w`5z1LC(?G{9*GZbyiz}Ih_De+2<TyOxnw0GY;6CornV!akU`XlvtCy(S?9+_Kqu2}-t;#RT9(F)*^i(f+ujO+(fiJ(f6II4-!7aZn&Ti%KXhT~xf*d({VeJ~DC}@D#<eHm%f|T~!Bt>uFAl2JPfC@<PYuj?Z`SA<5czD(5G{X`2|-Dez*mw*WJ-^Eg+T>^D;o%);|%ElXSUAKmMg+ZsOGQ#U70zwCctk;vYlklOKoIBC);CI4d^ISN3}*iRWSNw<((r`Jf<aJ<Q|D+eb&?@NE{W99SR8SqA!#{8m$HGDO{Pz&Ncbu99K}Anb*@hvcD}pj-0>~3LQZ<LRMJXg!=Nr5#M+dzPo2TYlSM?ya|e77&2st{|0-SKA+c#HA_!HOr?x=pR1MPGsG_rWeQ;J7*;~{KXp*qjTYPn8}xGk2Ro7Ubne4g*xuOs&K8Vr`%xRG*o=x=q$My?gaWRGhyhSsq?8}O;HhF3(TjATS_F2kbCfW|l?g0Kbqy_!bDZC*qhs8368S;Mb-{tGgx@25r;3ZEszO5AD=^i9(?Sj+plAWC%+GH{F3gP~K$J}48?V>A*DunaYx4#W3l)WY<xs~e>IuV%_zG_3W~;RSGjIY0wP9|v?V5|tuDL;d3a>Va4}VP_9!+P35c!kODeoPH7PcDW7pl8eq-<vn==Rw6P$*cwlOHrxe2U<JiiJ*A?apA;)#*8S8{4Bj9hI{JJSv%59yNZbq`YdoRPd=D@XTse0?hrmX1Xx-QaP*{gH{ds=PJ-WQ6TdCSw^g1!B!kQ<rNA6do&q7R`yn2BKp9^TdB<9YgBEo!1;%%kX+Or2{*P5naI4Pgt0IJ6`wAP`fQ&-zX=3hG1awX8PY=N81@L{*ohmQ?WPdv`IeU0;E>3vS9-w-7mDWN=&|Vt<^RUPo4yZ%@OYQ|ekvH<o3=R0_*OVS_PBto@&*9AsKdzhl+7Rn5e-4r7{ODxnwGcss1%|h>lN9+dztoSD_4w;CW|-W7wSM?lP2G&9TIw`1eHzF%>!SspPKFXK#VSqnkF7Wm^^j=0Xl13$U~P2#bj5eCbG%DFlS!^Pzbv!uza=Dmgr=0H9<yGDg<L7F(Y^<x(iF00d$A{^EDZJw2j(mW~ip<0%lg<+)KKsee+jF+x+olpc8LNwV|?;KyVt<RGhk5*`f8J1DJ2JS|15+6>dyiTT;jWn+ThWB}pyX^VvUPqo3a8T|HXrJC9{+xiTrK;KC^ifI(5Q)W6IV*uNl>A|SydWSk_oQp8j!7qzh{AggTy!55*di5bH>G@Ues#S>0OM=rz!)s5p}PBYq|8Q%Fz!|OU<olsyy0#uaPfB`>#a5MoE*ux^mVTqnRq-4Xs1c{{4lbflTxC(*ofZXBV_D1*|Q}f|P?F)xSc|${#Q!(=n#FlvRHpj8w&$rNGm5~$(Ag=4*9bi6A_0#~9F8EvAsR5_^Uh1gnsW{8E`ChP?aiP1TsE5u!*UD|djw>H*Xgh$j+~O=#S5B4E2HGgVkkN_imjOVT6uc0D*eyt$LpD<1z?e!-UWM@X$NB|0sNv5;5fPwJa)5`xDWKW$Vd;q^$+|!wc@`SxaR+wzz}XdDc?g?Mk40w3jy|<XH!2Z}E*V?-_^eYJSyo?L2JtZ`{ZnMH@3zeMpb<$ZT5(5`HXlf+96laK&p6L$G`G5BA=af$zS<XcKp;~Ve6kA+_W!)5U2gGszcr^tj0C~7$1(NDDS{}leQp;?$(QQkG0QXqHz76G2TjQv*EWDLfub2h&dVT<pouh6<6d2fBOS|4Fv>+}rsU@P=%u376RFas>YBWzVb`r7bZVqD{2`Elvzlo%&i@oC9V<+t&?R8R2gHMpBWVlmJQ42EmxUuCB5<--*ReJMMw1}VkOZQaG|%}0n20bb13q<W>3ygrkPQ+C<f=3(WLIwktIqPr92`cP35XhO5u24L632!ouN^(}6sufgS^knS$}F*_hqR}Kb~Xke;pLPb))bvaHCTgor@X%&b7{Ge!9;t!O%&E81yDm8@^tG{b&Q!IM?3@-(&LC1t@zY<JLo3ddZTJnNT`lypxKY4GUIsotdewHEAjBif5daI+&q<xk9qZjt$%8X|NOHs{pv)&+O#+!nuJuw3K0KQ0kar{)Rk)K(MT(=QwN?$seoTKULu($52031rAlVFpn%~<%1ThuJzv7sk%I&}aMg!SDVgh~W|QJ{Al<0NPKs4fi^vpT=~T6^#7Fw^wMvbzoER@0p7JG|i)1xbF}7bA^|c+fTUlB~N44QC*&nR1HFw3=PDSDKz|61Re3o~h2LnPPoYyvW)h3Z7fpDx&TXx)rZUq{W{3`APGyl@V3nLNEAsc8gU*OmB0#|X!c-VK&xi{C>ZgGboE|u%C7IymYe_fYTlHzJfkP_GWpJ0AX2{X@<)m^W2!rZ#7_%FZbdhiMQ0s|qZ3oX|cF=v}13u10es$mOi&{tx{+h0Yq1a&ES+tKVi^9#Mx@&o6ypTMeE{|Yse(+rMdEihR1lseezvt8q(G2%+Mk?4X9=T&|5gjWkYsEFq5X9E`sF7EDNSjw*yO?fZAqeEf>hW{3BPd@R)FR{fso-)%y0-G?0q|h<L=1)!EmV>RRkr>{jzD%tSWrqnCrIS-VYNT;1dwZMH5I{u3lRTRkTW}+u7)lomq$OmbG-M6BGB=Pksz90!Tr}<d0*{fQC1lXb7q2k5hK~SNr0$)94E~tr?rP{R`MGYWV1GB)6sI(qu73R%HNrvRfw><Hbw}jBmL=zt_r=4Qtr?!dZdy0bK%Zawb?4YfB%Dp0OxC<jv@9`-Q`7IpcqOq1MB#RHEl0`OlO!2=?VEvwMoHH)(EOl3Yy?$INXVcK@%er@plBVyJF-Vu{QVL9W(a_qNH56M{TlC(lwr5mN|?hm(42s5%6dmlM$i#+<g6AigS?R|3F(~My>X1!+bNn>+c?!r)vvFGiw52=hVWQ|2R<Pop)S}A&=5c1sb#!-39c`u9mjGuuxkevUs*-c`C%UzYz37sOL$z+?zF?tn~)=gKWkwFL(@5Gsnv%JIxPOME6|Y01?+ILKa;RsaSmW_!!%IC!!SF-5Y-W*UE)u-9Vp(I!YYgi-htwq9M`s(rWcN?7#vO2FgAK=+$nG}#(=JO13mrfmj2v$gyM9H5DN54^kg~;5+eQz{!I+Ee)J5IL2-sC^>3kN)f#~bH;G|zXXe8B&|336M{f%qVTrZ{B(v-dtY>4$oWMQeAZme+E?CAtb!Y7C7)|<~uB66UVgQs_4>0OMwq)LxE&jXPB=pJd?2izGw6yvEn>b5TP85d35do4o7bq=r!YqT$v&<jzvGU=;iXga`jO?Vjiqoz0&08kiml3f(PM5)cx6yeZ^9bZje+>zT&V24z@c!<-fNv<d=8MCyeWF98HPDZ-;JeSQ;j6>4w;I!jxpHrZQ60t&T}Td_hS|{bf!G`hL)1?hue$%n=A(cN>0GmW2nW<<c~#i6r-Qw14r5om-wQRtAEN8c0n8{a6P?j~yoQ>d98GJ9UO63kNYb1_CJvO8tX+TTIGSKo>K>G8*{`hmjJi+3d!s!9Lg=lsW$mR8#v9kC9Q%=FnH`;6!68c1@{b(>NWA7r;N2K@{FotJ-q4;_J?mMo+prQJPopTGq^EG+?Dd*Ae23@mHgCF=oCV)cDS7?47VbiYC)v$^>JI7Cy62oXezA1|2g4Yf7ZO$ojyXv#!woP7Wdj()`R5`fT(V(;HO4}NtOHhM#R><sSe5EVP~iXI*Vd50TG2;8p+*b=$^yHT=}Lb{V?^_bw@9`-Z12xoA!4d$U6nvGd9UP;0oE&MVdhD)1I=IUt5fY$77B)atX+YZFlKlR)$coSxA=?Z!cj$V@V&X<+OfS&;zz?S;d*VrR_$(RioFV%d!!NhzWr+j4vL;gUu~L}CmMDKE3;8!)IA7-SSt+Me&~cQ7W+mQnE!x^pz9(5tri?;00aX`T0qM(GA)^P9g=5PCDZqw5sx9q`^h11O`$s+z%RNwk>M>Yyt0IMmqX8`aVM!5#kgNcMIZr-crQ|vKo;5m2N{Pn*&xPna>$|Iq#*PlygL%0t<vlF1a*)-5d=kG_kDr^Q)d9}sHb%Z5Owh*6)xYQ##?t0hBA<was2W_(g)7L1FdsN9_=*UBYh_x1&N$VqA4XuP;#P32VsTzQVCGF6W-fIQC1qE1G&R1RH0V#U-@|<d1mVe;Of}mMi&$<VgVDV(_gswl@Cc~hSx+L1(hYv?CNHvAA4j>`y1vATh<juAEco&;Lc|k@Dj7l$SoSY2%FkljyGVBd(Lm=gYt;Ol$~yD!j3@?j;)nSs>{s*g&+%=;T%&FVrY3?AIAqkYFYEb5-4f}G|^)c?J5EYp+8h@L10W1>21|OETR|y3)+puQfO@hKJwDa&2woX)=(JLK{9L$s8@{O=Hu^^TH*2rm!pY1bEaR$SFT4{mZFcDG&!LI9o#}&F#I|>DK`P4Lt*)@Dn$#r-*yFhQ@aR2GE|M+pL^0{UKRl*$;@0YEHP(WF$UFrfz!qw4+9FBFZ>qzxINC%Ln8v9<-1TIjyth<+<TFZ^o`Vm72>9`VJ-}W*|^%<B{u6Hrt@#^bs`*gFW`N>C>F4>h-=pGI4JS1<i4i^UVYPfMnUuY=Xu71WP5F7tpXC~UMGQKFBJKy6m_0sC<tY=H<2nUZAvr64^ibH-H;z>Mm)#Hm0%+B1ew=m;R58d*>iVn&k=B1IT|5ZhduZxQr|^hE=*w{#c7Fxpcy-@PSK*JUuy>4p`h6A4EGR^{a2(TPJ}6Lzqq%4obtF|V{~yJU?(q8G4Es~1S991B!(Ml`~2&dn6FcS6Ds5Onc#Off&xKelDI<!@Fo34h$ALus%oVK0?*mWg36ATRDL98ex;3u4-PamIOp1X05uY}+BSQCP19BUko^#x4(9+3XAc=HTCul2Zy|Aa+ca^`CIx^)!9Cbk-wHfurjEc}dhKNpuhZN4^-nS;B2<O1hl3MLw+@a48Np8H+XgVFET8qre;YSs1z(OixaZo4(1GU8lnnq{9F2tRh-Wrw#`<cy&oxlfr9+<qlq=qjb+MVgX6>+LguIuS_gG?<25WA#m%Bis<3yMcMJ>3k%G!xR_^f|$hq1klTDk;*P^+LK7TwRv((z@o2rS3?B61!Pqu$C<^AJ4^*A^Wx<R52vnotIn%^Ke!Mn1m60A5rWd7XnL3VfyY_Ww}Cs(<mEeDnI$3pWb6qD8yKy`>5Q6k&_`=3oJQncwdu1~9M?k$dYVx?X(S-h!gt^SLGCNeeJWT%ts?hM%0Wgw|mp$r`@;g*t;NqO~b?mzPi%i&HPoZ<^rd^{E;*7cP&i1$DHX2N+f-3~iF#9IL}fba@N@dci#-_yH4%Tq)04-?gLvSL#k4IvmS20;R<n^W|`(903lO8Bm`CIh^z?piQ#UErL^8ioe8kqlZ`Yf!q@Duw)%flTiN@RizKwlUc~n+V?)Iq)i7(09qF8A<oL2F7doSym+;k)&}or*qT|oaP#R@#0>HPYOe-3FP`dXu}owpTDb5~dWvyBq6G$l-*q@=9J3J9@~X;skwH}RVu&}#51u|xBe*u>-vyvU6cmX4nrRRw_1!T58IQS;^E}HAj`!#&h5jd^G5%+a(=XR}XAN*Wn6ffeR)w#BM>^U+WoS>Rn_)|<1zpU+MynF@wsuWIEuC)T`nn{yH#cmW*NpRES^FGNW*2YtlGw#c6=N5@3Pah0S6q#SxjN-e6)V1HMj*T(O^R&e)F0Bo2VG5-=};R0-TH&;!(DADSdGnXqSxsXF+iZUwXBfhyX*(!$(1;6x{5vYip(>{T4MfvnHOtrzuvW;vN-<mzFWuA*8rSr_oJju)IT(rx-Rwu7i{$)3I5~O{jg_&u9WiK!R<0Hp}^$f)}jo7<2mgUS_6;ls4%NF-mf=8E$fT(rtf~<mGX$(sS@hmq19R{!Ub_$C{Swvxyn$7TE)6-qQl)gfB2dyhD{8JM1lnzUj<*GwyR(>S>5WkMOCcVE;67V-o2<DtcZ=5YUJ(pBdVC)`0<&NZ}bVA-5s$RrAcc`OfDvieWw5#lj1WTRQ6CHcL!}L=oT6p%cvxmq@!j+MDHVg1F$C9c%Rt(H&;^0qD@8^y(6=2etup|VBFPKmv@Q#e3Il#=^{J}Iuf3Zpo2)ksZh?7>QF|L*ynq*mt<`wX_L0S&D7g#++}TMkuctKIZasXk@QW%lHyC;{<OMZr#jDx>O9N*v}fOve#)TXfq)?{3)=mls$sV%pFxYM#e$d&72rz3=v4=)X^eNzkj$GPZvbHFjkyRO{*l$d(>+eDm6w9LmOl=*u}o69?k6w_Nl|?2cXxyi*Y`m5;>Q~vS>;pytc)0w@##4_VNlZ$7ahlp2$_463+pHoIv5HOVFVNyno%`5KLK)>t*`y>RB~r$oWN^l3w{?RHA&-v*aK<&G9Gn4Y2}e~R5m)gcWYqjyLk$d4@#QfY_P1W_1D=Xx4nJ88t7#<ON3d-1H#%I``u>?DNT^C@{Jl-8a{Jy+C>cyXVO2#fgKIvlBHr6Ahi=*<Zv1UkDhe{iLD{+mj*i>sYTca!2(Hvr-{O>fqEm`CEqY2z+H9ChVSR<8#36W<EKM|uLEDSG-Lkq{5NAbJI>&DJE^GV%G|#bm$t7tBm~ByOkdJ}7L-bxv_$4)52DM8@|gLp)_u6zr}Ys!+S--wc3eSe7NzzsZ{^I8mb(&qyL_HE%Ep?&!&EYYZArKRiBTXafQUAD_CQ$_gb-eT7^xzh?ROyzTwzp6jZUj64Od(6uZ^uqW#+O5+faE4C=?U{W+#6%K#z07=tF#oBcs^|OdsNeur`sh_E?&2_m9DrZ*f6j>fx+@VBc1DudVD63PnlJ0K%OKZUAxsZ~$DUWWV$5ne|!9)9jAv6*#t2GRZmW|B%$EDj*SX1-|b|{;8Cdo(**Z`Pk7~`uqFKYLEbNaNr}pU{|otYklVb`?~Js1@6z<SJYq|RA<!|>1lmI@DdEbm(A$uoBsapKg#ZO^(g&sLmD+g-O23wnX*$H*J(&^M7-~M_DA-&=h?^4?scL+_}2MPZk^<~tpY-l;!%?SB_|joP$mayoxw&^v^~T!thrb|or4wsZOtKbU)I(1<;wm(?~{~b>r+J~l=GT@W!*6o;>(8L_+HS20bR|_Sb$C(&jQ;7eL%tM_awC@A16P1d(Ea@F0;Ecw9{@%yITBRHx>(qFN}3DrT*Ln!!TySWN=(418cao0?epI*9gN3F1{INS=K$6^FL+b@}VzGP(7udtID0hO_Y9RNsLiprq#d)D}F7%q`%0crfIbMd;+5Cnh<3yvjC!)?RVLr@UG&KZR!GyZFUs3GF#Q1HB(`HeB9SO$t>IQP;wT=+_D+zzFZ}dUm}g>Drrth`Y_Dy(!H%Gb@DJY2(S*>#VS^DT2Yh>q0jR^AJ-TaPl@AjGF4Xl9Ks!%C>>d-Zgbj<U#N83_6h)FFaS7cfHWYK2;{+dEJ^Y;`$Pc-PlypjNCL+&c^oW;@d(b449ggU4M5-w)Xb1DSm`ff@rN$!%55}IwfS?>I!@>((1eWHp$IeX&5;$}$K`Tf@`NF*Qt~4xHWQfMdpeV1eNTxWEFb|_LZAu35=6sCEFu0CG}zufOu1D-iu&h$8eQ~hwEm*ysAe>^&Q%(xk*3Qi&3=jD$TmzmZZaAKFp)0ST(A$VW!i|81wh*H%_9OAReLFGpwJ*mR~^o`)*9@P%v3*O@iLZ59<`29Qy$MA9bc}9d#Q^NJ9Cs}m2*Fr3kaRrmr=VMY<#=vgZ3P|nA4JY#cLl@ocF3etBTTkQzhDX8t1#`WHY#;H)&>iZ28nzO<~~v%DU5COY}Oie}Y!tf(~jTF(P~-DP9APcxYQJ#VEI!ya6NgaxzX-)T4KAx2fW!cG8G6^8s6-1lii-T{Z?iDPWZ7MLKLah^v<@!TNYaI%`Gv*=B0?Vh;3}aLvb%A|F(J2YcehSpY*lJ#lYo6}n0Jh6DWJm5V#9J?omd<eBDy^XVeFiBppt-QJBun{o}X(sEIC8RG?NnbNQDG*@jhrizUctwY;C@GNyEp(p$X?E~9>xXtxieXS*7_wUW(C(uJ;3JG*lhc&6rI9MDf3`7per!cm%%zam{PzxMS2a=2~jBA7j*(VvB2-IS!bTQ>`X!{04j+s-xiOFOBRIC!2O6n|{Kf~?f&<bX(ITw9@x=>XS4TsB!D`3~K4Rs|>H8!6x)NS;>8=fwe(6h_jq^9^g92seM?9j5`tJg`D>Aez8gk|A$CrY+O1OnzVmYEp%#ykPN?t#)KD|^+17W3^-&<(N>Et($U`g`sa+u{zmUm>#)T}!L6As0?*Ng>WK*eI48Qd|p|fPPvWY1C2EoJr?3m`6^ofDQ8$aI%CxLfC3}B*><j!yw%xj&V?9G^jmX$%u7{{Sgv1$_ehO_6Y*KTuq>;07-uB^1~bPu%?Xxe)36oaYMaQ0PIbwn`^d{jA+A9*PNJ6n@CH-Sm07@r_sioWEf>h&a)PzLUjIi15GcWt`8~~F#=o+%Bq8!&$is+&ki@mxuggEq{o7prStFP?qJt5ccFo2<t^gb)iOPI+~Z|FW=t2xlQ!iod<u6*z)d8x$l*XNm$3i2t{jnJTOCx8e#%s3&wdK@wwe1yebh=0C8Q&htYc5g-KCklx{3G1`Jk4aRT<MOr=-n%1Mc#@#TiP#3bGd4^~w4FxH0P3@7(9mp?`XPDfASM!|EVKPk#QpR1LT(7fp*~Gw|de=Z+iF8Ol@8K>3$tP@awYhvH3gqk!*|MVx$rK6>h~9k+~+fClj8@eWKQwpX<&b3Sp9h~j8~$n8}q^C_{9M}&Cq@l|N>MBpE7d?pc$5)E4AuoZRWpydPX;tYc2of6YRAmid-6IgRc4;2w{7!t2#fh&VtaUh>|X4cZ^Gde4+fkU8nOI#~PaUv+hZHc7%wJou%&yreH_!HsvgXo=|PcKmo`h`rph9E5Du3UuhZD19_*vcdHJXX;K0%Y=gqH)+F0u3VL_w>LwbX4D&LCeQ+D*E;l!3GjQSkYe&OPr&RGf_FqV-<8QmxP%Z>HKQ2t~(==(Tq;Y=WQ>K?A=DWq!2VGUqwmvkc7s<Hs=`32sQckk<HA5L1fnB$k9xgZGud1r;~oIqg?+cl5+9il~O6D6uos1u2iF<V=&OE8jEdI>Z>5jJrXzINz1T#YISx2<fgW}Gwd_qXRbYD)Dph^NTsG7!7o39Xray@%pE;9!0(Pcv95f6L2wh3i(}^*(vPpZZpUIB1@{#lJrb>eFm*tM%pN8vh&g6Kp%BpL)MX_7%*xUvP-(B~yqu1-ND2`zx6L4P(=KML-UeFj%v5`1-Xu9ai^nsOheqa^<Z?Rz(gVe(LnTn$ql17LM~XfjGj3^%oeotOMB_mq&NY?-4%4*fI-9|*+rAuW%(+Q97MwMx6=O!18CN(LMq|~`EY>%z4T_CQbT00jX>?uO*<tDf!89#&5kJryW>zs=77ZV|yB$vDj?>o(jHrOl7LX-FEGGfp@ev6}2LrRtGElWreo}{vTXmx02-L->apEQZM*7}!64%}TFmr?uLoHL|3B|p$@X8BnPgbN;BwemB^DOXT#M(2&cr43HB#mJ}IOl~I-b#IC=upj;Z$msHN_~q{#je?8MRrGEGV0Ukl^Ww9A7Cyxb{QG%haRl2wFb{FKW^~kH1*a%fY>pkrGgVdgdzbKT13l-VjvEZ#B5|RCXz%J=&h78OF3{r^AOvA=F&a(n)t-S^AX&+40Kud=ou1kdAP8&VIko;%*Jr^0@rVa`Vve?plcji4+Gl~kL10`GJQM%s}fo6OdZ`*aSn`!<1LSRBBaYCih_$gc5ZfPcS|P-vCFlzo_AVzRf6jT>R7_c4v+%^AlV?U@^r!SP{vgG?2ysby%EThl3p@mot(f3g8I%xZ>m^)#0;8meebYb$Q>3o9K*$W&=tD*b}xrqfbe|-c7Cf(qxZYqLoEy_?2mV^wE2f|HBpGFCrP*<(^-)MhA39rk}{^>ChlCn*)RcU2IY0g+4+x7m+8<fe-@QBB^^gnM`CUd;yuGcKqwi$pWVrPT9P`%^${~>=hQh&LD*(G`oa~#-Hpupvk7tY_aBtOu(*SfDX_Gk579b%jFS)@h*ijo%6dNoa%PX2euR-mpkw!LTFHd1Vb|AWtM^RaovrU3<kSbrAXRt?g8;J-Z_T8<JH!d<b%m63KCGHTMD+TIP{S?p(ZWZT@sU#A%MU=NU58S#6HXd8A9eME00r&)tmBd@4$Ua5q!ZMwg70N65H8~o0zc{3OBCzLh7dfawztu?HgjX9n_`Lgy$LzhZoG#3^a#Td@9CU<v>BNIuyo~+6FNZAW-y~|G3$7fP&Y^h7dApJrF<GYLd?4vv6H_zO!=DXDPK0JgiR2+5Jub|X+yYpEi7U_mL7^`rvsI-K=pVyxIk+V?ULp71f-L(1knda*p8OMD0_K!3%3Voob?vy`UptC-bgE+lY)Pyx3nXB)zQ9Y!>Zz?W!F&OjR<dM=0P5*!ze>>FP^pPtHPg)5_;phX&Z3%hg(58RKESf2rW@Ti_1kkhEDNa9K|;M&`DvC?jC|%onu_d%D&<T3`!SIiYb1B=0W}qRTDg>NS@FFUG|L!4TJ^fM*(-G3i&fVOEyxfIRP0zJE11(cP0}X#2ws8?2&?reX_7uw~sKL+4<)k9ZV!iDttr5z-S)pfn1ELkyn7_l*@{z4D8|Igk^F^7>BIngvSP#T!v^Ck2kHRC^tAV;}oLg84M%`eC1*ty<W&5YkFuYK?*hG!ndQ4Dvnn6Am%yE@WqrAA12P}%flZ*nV0^Q0(1X6t^FVH+r0$Jj}0`tVx}l{0@pX6=@`fk)wyHE)qw98YB`O=TF|f);6!A|XCF%z*+OYw%Z^0sc|6g^9*H~=$<bF5C_GhH9Ea$U+57aurU<Yi7O6Pt*^ZHg6xNCuDU`sppdaj)g}R+we#a4RF71H)&>zPE8NU`rcXht($(ai#mqu1T@oAUa4cQpLeqS2?oB?Pj&1CeYdDdRwvW*pzKvbNuK2*s42@2qP&E;n0U9(M?c=CbctS}twCz16F!P(Vf+{nN?H=;h@J~gERJN64nuvXn@2sU9Js-<f=`R+f1apOS;70D}#&IY1CbVkrqV9Vt?bYI`t3x+0$0*>3E+{lrA*=CvCgH;1Z{xnyaInl&YE<@+b&v1TRNGBAVMO8x%F{zj{j%uxcKNAnaqw?azJg<jCgJNiTFY4Qz{V~}|6U{L|*%r(HJEr*0mi0oHIhNVH&_JuUCKempYc^GCFP5r-?s%L5VFyGrXwHm5oN$QMR3aMu{Pw6h-{*6Yr{|(-=u=Ha01B9|I9TS(w<X@ClPvUUT^f*#0YhJpAjg0yHrv+(K9w{!q@^k%#VzytX0*@g!ro`ZcSwyA2r!9z>etXa2g{D{LUmCZBgcCxAFYzV(8ur18S2%OL)mgD5}o8DB6)#lG%0lG0)l3L(YS%vrd5$M0Ydy|f<BFS<a6FXkbe<-(0HrA6BK#Y-G4~_MM0tV0v`N#H&mGJHfP>BWg^6_1rU{SC3iZjP^C8!f$58lFb`<f8lfaGHqXUOF4S(6m<iw<CFls(4SECV=4KA#h*oDL^BleN&%@;oSKrm|J82OUk}^yX8L%63Ahqn`<qkpHbKliCq115F@1tl(P28j`WB`wa+(OHp;7gd{p#A#pReQJV8^F1k=@~>$*Nni}FKO)GTl00h9~R`N8r4`3R)D~an{goD!30WD1TkNMFGL5qjm>VJ*CO!?!ibeA`)ZCldw8X>X9?h(5iOeA_%-=wYllqdsC>xGTqph=hoL^TMy;X~4FWQ@;{!@U*+D*fOQa!@_3u^%2lOf+cdnCm4Y|w_6P`wD+?jEZh6-&ION2r(i>8?#J%gOmzhwmG>bNdw%4c#j06WI)ZST{f59eJhoxCujiAve59L9M~QkrUknLFT^>gAL2uLvLem}I4j+VEE$F`?`56563Z?FqfxvO~aZTWx}}i9WZY3^wyxb89PZ?xW%85>OagrR2@vGrTY{k5d*OBx&nE?+^^uxoK82jOA%Oxg{7QT*6@-MuFG_?2iYv7tc`>yYmox^?CVip+?Xc!nN|3n9qXH3krooTyf!lNmFEeVp_KU5=Lfd`-CZUhiE^=&lCsTm;i<u&~IC;10=XEKSJv$NxsSm>3|wU7X^<J2h5xhC$XBU-9Jp>UO#2+`Pg`~zX}r8=!TqXy`cQC2FU-v#-=ja-a7Gq)D*`H-ER#wbCHcTfOHK2S6JqGHZmm0g3LTgjd^m{V_q&P{y=|?=KKg75S$;`@Fk%nA0-7R4~Hwu&k!*`u$T55NsegF<5y<=B#Yk%)EGC>obK@r(9|q(FqoiZ3_Ky<K6x-)lc7=lGO*Fjynmq&PzwniK9^3wGRRLFmxMbf7LOtQdnz9qg*V;9w!UsDvM4S-R13<A0-grDkBJz&YhY^CK|zIchCNt9L2HwdZH;I09PUs^&V+e%UB-waN$LRTQP|?Tfv%6K%MSI@xq|1fz9aW_ghGeghLI5S@tQr^--<bV|94W*UOPVQpjc?HT?h>z9dnG=^SO7kx)#49J}Nal8ZfmOQ8pzmKV89V91TOAF9H1#-_Fud1?p|TM<%@H8V}W)L`L<8VA;sH5;oYqACEB?VD=2&dd~@Hn|zrmnKWPS3L7fI068Ff3MaKGvbR!*9cc5#@N_oxP44c$K?I;PCt@u#OYlZ82+jI1ASX(CtAmplK~o5m#KxN^Kr<+orQ@sk-(+Pc!=WC-yOFyri6}K)F0Ej{>BB0GNqQYpMNm+hZXqQE={dD#owTKUrPa^(f1B>6RWgFv`lF~Ss?Ty~!x0^&s1CuU*ERr&;)f?gg`ctYK@qO7js#W=202yfZ&X8={#5C4{0<U<EWv{YsMwkF{&3q^B_5wEm57pK7QVnBou^F0>6na3DZ};7{#GExZ>@$jP&dyQMk@NW$en-(&&xFH1t4f@OkjP0$Z`T(ID$BIVVLYe^|)9;ZpYqDUGJ%#DKlQ{=YT?d$64v;IIDFU5>QSQ*)f2QZQN#S=sPJH!n&bw$4B~bPV(yrF4`rz;Fn4&BKk;;b=zpxbL*7yd}y*@$!A%$kETGbZXvAB2N0@FLY0k-%Do;<Zzn}yXAG;lDG0ZAgrb2Z90bzb1PP^cvKLcpd$6;<BR-3CPU3=e<6#a>O3y{R)&HR8ZEvMZmYq6e$9E&MA);u56C9pW$A$cA<%azS@H}H&k)*Cdxyp(Ih2@z`kx~qUvMvyCKWAJ^{2aXrGYFVU9ai7yrPv|V0D3c?;2@;b8*VAh5|!v~gYI}9<uR6|IAPj{JEC_rvW^Z5Ql+4dG|SYau_oZP4+I^LQ2dwZi%E6#3N*Hl4dOO3i}JpClYc+ZwbzgLK+F{rSoxf#AUMjw!eH*DUOiukinbOC>)kr!t4d2E%l-8}f=H#t7!g+hK|0KZ(idROVWnN7>{aGMURI9`RH2CFV%AvWzg$GZE;Pd>%K5i(=(T}q1~)7%v4F7;WaH55vi8I_Dy91y9D)`7km<ykjYrr5k7WHe8LFCc$+;RV!IHJf!c~v<_3+9s_j+Y$s2nv<EnS;5zENM{D_>JEEKOXG0Gj!^Y5Ck$a8X+U0dl0v$6T6ziw%c`0&;HVFkXk;z!+0Tu*8}D*J{?duREmcUT8BA+KXHqzIHR+8p3Pvr^1tw0t1c<8c(?L$P@d=Xgwa>rer}ylM@quUpfcF(8`?iEx=yDd_sS??+^MnT~S201Iejv6OAYVDI&C0Iu~p)1cT6vl!EbU3YHlr1o}&RiqwVmXMY}=M160`ea5iY4vxQ~U^THUVm=Z!Zzvv3BRIrd0y6I!4rhaq>=m!u@L4OJ|MSA8T=y-zHp#L#{G_)^Z6P&xM6<<t9Cft1LO$><FC2!53VOivbAL}adRXht{yPaq<^l~}2-)TVMtt&0-f!Yx8qD1s17mo|H8I49J+g)#a8V)0jFi3#w5K}js;G=#JqE?E!gXChaYR?dd28f*@L7FE7z-S4EWfbV5=f`2<WI?E(ZqM~nU%-)l8p6&J=Ml_Sr|N@d@ePV%(IyVR}&Lu=+<b3H{P!)ZYurPAbE%o)O5EHkOz2PM0A(57+QgZhuQsB@WELCLP`PBs)RYHm<<H_1;CvkZ=RZe;HA)i!p{#i-03)6MCr8vD;+2p^FRDpP6s2KSZT>tk+<JGAPNsShLF>~{X@S#$ewQKYsfCn8|-jg)h`|!4hisu<(Fkh$9i$p=k&+JP0Cwp+*aUGYnl^a;>23sp!lH7+Xb+?_MYlc0evSqy+UW;3ry?go4^dRjy$QH)&VZeKE$?_3B4&U)G3kzD&^<}DJg(9xnwk2FxPmbpr3SPl=Zz%<zD+zdPt0>neb$54!QgS3n1R)q2Q`VGHUZl$Djmkg_#{u>^ef}Zh{kL0v!MY#BPHO;5BPqc$_tGtI$~KngT_&dk}3<H$6W&LNBbVVj?WCazY-b|J>>tuny55tmnehM9$MKDuE&Be8|1c!?Yg&;##!f4A_S6q*JJbDa(=oq2&M3n_@IxN}&44ws2Iic}MDS=Xe$HiMh~;L8u79jjXXVu=i&Sh|{yJ_ZM7Wb@iuwFx0V?9QZp8kc`w0GF7HX7F$|=J3HjDzzg7LZ$Y8WpygEn*u7;nJXlESvv90tD!o1rXZ(FoqxF|O*tYW9o$^rtT$Uq1Xp9eRx*1$A%mN$P*Q5rE9$%I^upL`Mr&K?{so@bkk`^PPb)}(pISPhLwiP!u<UeuQ4JG)0B2~Gd&A4juIYDML7ug1kZXribM1Lvi82EY^gDoFSJm|1G)xMFy#4e_)tB94JHB!z{r;^C7)9<Jgo<6Q11@T|PPpz2faJ6p$MKA*iP&r4c-k|<jDd0aFTx$z_>n)$OGaE?Ttua%~bT-%k8Shz+zDuG5uc?U@6P|#KfM~HM2^?HQaO^3ujop^%5~V`y_~K%n9U@RZnxSTY$xJ9!Sd`hH*t>Iv`O|O6fjG2O;-Ad=jlpvdA5#)(sa=wz6vqrJ0c#KCPI_W?BCyntY2++cf6KGl3RVPaHDF3a5t@&#8`vasC28m?rf*CR3LN6rFF*zLIYgi&BVv?)j29EiIU)L50K{aMOiO8uhs+Qw?-p+3Nu{vY83_AdMmeb-4b%k}l`L?*3A^FXH`sj_<H3x6NDK6KR;)a+G0g-6<ow_PFjZDrxcCEpEFwvQR8hwM+lzSj>crRR$>=}fANcvsXpI5M5Vw!eTQGLFs1zCM5f5hyZ>f?rnvhj{+_`Zop`H#bhySuq#0BT+QqzJb_~NsH#&3Xl2Zb39wv=Xp$ssQqbPh4s5xBLitG!$kBH8KeA9by-a>QLL5V6C<asbPR;!PGo8Yis)^!8BNY998p?#okdH(fK!*U|Zq`(0x3Gj3#4c*Xjx-;}ktzB>=~yQxinI_ifnBMsVdQiv|QahCV8u{0Vo4bR|O5NLn`_hU|Ao4>Ni10*X1qB5hM^@U%gGo(EA|3lza3Qc7|xYp^BW}7myRWc~hoetdR+B2WFCk4v-{1T?vnY*z|quTh3%0@5gH`8Syb-Q(q`M*qWPQ#LjpcTMp=5lUR26Hk03RS{^ZM{m(yo+j}dseu(tN|5XjtqM-cm4!fFm!Q6;C8lvmo`>T__QddgV#DLay8OFYb2PCA|8|-1n&W85JA~uAubt2u-uL=NX=Xys5!$(avaggnFHCNoL=YX4GXTgzhpO)-~6q&lFdcfVp$fJ>uFSO^O7`v492}rp=b~#F&ho2NjK`uY8MD5?kFY|8V35{eg7E?Y-h$>K<FT>pov8QOV0ptQ-zzKBS+kmDJFU)p!Gj-XkS8$Fi35_jCuvMR6lzbqr8H6mYZHtcp}LnY~cNYFIWM1{DWMu)Q+Kn_=xmDacZ7}s?CZDUoFjz07!wBEU{&sp*L!Z^*EU)D%G(-8WOiX3XxoD7B8M?O;(DYSdSy4&R%Nxd&1Xo30r#ALkBn3F2HhN$5mwqhV$VNx!Irk+_9=|@l=Eg^_%>sIMD6=!Dd<^@Wcm%0$FK>NFclGrbG`Cs=R?a%(lGovl1&8gU^{phylnH+IU5IV)T6jTz+7bLrUnEn;s}dHD8}050_2gPr#W>%J4jJR?Hb?xRTb834*>(JS>z?som}6jT6cqq@%!45>b@k=az<38M&ta7`=5-A`;*OKG@lBf{pv(-g~!0zLM_)<f*2|6l2|2pToxWgM3`0%K*#ib0tn`NvDh5;`3>JrQxvMzelE0_0#q)$r64Kc63#r%Yxbw7FbF(lHy~Js67v%Iy5?_xHDEM-W~P(qA5?*!iq+o=$V+y*DUp$DC?+E-Pz@i_;fA?z{^|Zqv+mmYdg4C-a@3@TtaGlZbcQM;yr_brMSPHaQjZAt}64WJ%DpDxy{3VbpB@Ld*vAqDP7vs)%rpn{hDbB9`NDK%f=x+wA7kM$1a!Jr@J~B-|kmuS3Eqfh-0iDTc}0(lZ)d6J|H@Q)uBBTtED#zZlg~Jf8GVlFslNKi$HGHhU4n|e5PqMwVWniblMUVk?xoP7hCkrjT5KUC<i<$7x<wl2<0gmM>5)L-7haX#HiLX9nDSl`+MknD83wck8oZpS?yS~#~TBXN<S7koiOoV#*lfAttJ!SvpXfkYQn;taQdAl`J*EwKQqPgzCP8_l|1vbp9Q)c*9gds*DKF4EUN7`=R3BLAi*y>t;uNNy$NGYyc5yo0W~!*ipcFsq3H;}8JnKqfgkJ^O1^(K02ld>!nfkk#~T@`OFHwxsOzw2%!?De7~t(A?U{<ORf{d-PX<1qD}jCdn^3y)q|%*tg}M0wNaZjml@bc_z3O8mn9!7pg936Ux+iaaVOZW)V0w!GhSQJw#zsCWAPc!>6q8!S<U4@?(?w$unK!>1*8l$qjW13)f5mZzf>SCII&hd~>p#0<p(O3gCOyxrCjxbhC(o0g#WOWRt!||&5kTi3D5iELsb#v*=^CfcO5xe5uHB|mm_0c?KtgXF3+F-0;wm{Mnbm_(P^{&V4zL=^i_@4bLb4XbuK_XIBH>w^HB`dqZ>z^2Ay(@Gj^Tdwlevw<3hyj*!S7unUotaB(b)=E?oK?~E&z?KS(RWUo}W}k1MW&-Go<MX%Z-aavMw^*z+C~tft&v*=~yZ+p^@*pfAG+VnvVKO-oEOQz>1?K9-PRFMwnG|muWKHl1{oX1M(feCWEHSBH~hy!;PSK`O24WPDsoogpTyQLy#eLZBx07%8x{WPsYrE;gH9NUoy3$ky4SdwTco}9Hzxl8R{OLQyC@@^}G_8=||oVmiMygO~$Drw2W_nz6XCWg?sxZj1pLm#=MV+(R)rf=ml7}DmJpNzWJBH9T3O#8>4vV^ejJ<4@L{8!wEDJ)Ug)YgS(f21~Z%KROdlhTBj3{D{~v}Dl3FnpOD5&&Ewe^k-u~eus8u2@9DGv49zP=7q{`Iz)%Stcm{M;Y5W8;H5Gk@RUgWl9}m1|K(c<A0=PpbBuw?Y;~)rkY0Ai7bls@OjfyP?Ni^M9a%g_-EoN)dT2^%a_Mj_;-k2Z{=u10$rs?%{Hks^7VEp}e?lg+l$zN7U<H%09tG;d49K)N6-2`HAG69qvlW&aoQ9tP|_@a-d@ARuaI<T$4*_s3`XR;XDFA4J@cf(&rR!R6QRIN8#p;-ww&xi|F-&^{uF?v4M`at7;rh^Xg9_xWiR2(5WMMM#3k-vwU-84S@^eRdfk-N~-f`XNtjBK2cBZiJnXqY~r%?-~ci0XM2we3y&zEG~cQzjI*hW2u-sP#ves{O3o08=24;nslLUdj1*G;8Mqc-m`37DP1PC_k~us%mtZ0{F`QT~dRZtgalEM8_V(h1N3Xf)RTNWJ{rI0GJ_^KY6Od;;IGkZ^K_WaAQAG!y^)WJZQyseYy6+z3<}NNm7OKB@)UPbF9}EVNf;Qbz1wQ&spVu&&(wL6uCwOXls#09eIY&BxVLOQ|73)i%$w4!tjQbw3+K-M^k3}!S^5lr?Fh4xd9=TGD;H7NAXM$#-A=0Q^(k)K;Ou-0@^*#Hw;wcE&ocJhug+4E9y2)kudyn9OEZI5Np&iw;{MtEG%Lo-74k8mX{)c_a;=$06Ipr3^wqTlLKfPj#W9ZN!Ef@Ih!PjKPmK<;2+c+#8c2055)GLdQwQTA|fIZ5!!~(V=DvCFt*Vbw*aF6(*W*xex8__``xs)B75iMyU+H$#p7&tJx0jjFwivckSO4g`0{2V;-0VnH=@70V&bmuDzfIpzt*pw-I(sH_P=)LE3)KH-}cDb*qLTekHsi~32~`VIF?jpV7-}a)-t`Drko&18&8<)A#%*{c5tTKRD!W2l20ZlM^l*sD;BcJ1LQ(orUI4-mh7ez+>&gSQ$}US6tXmMUndt!y3T+k5gZEH3|FM+f=RBXRCUWrbxAwHB;2>ZiS6N>7U@u)0~iq5^{!>>_P);$H}~;8*YV>9<Dq&d`?h|z?R1m#x7YdfTf1)FxT)88HN76JBMV4AKq)4wn|rN}3>&uA?cetNvGw1bzf~Wf@wa2%*LLParkKjU`I)ZS<ck{3^!`?xSzB+;Q)i9S6EFX;@v35Do76mIB7rA_N+1%V0i{Cj{^GZ8oOigG+t;kx+TA`fUt_KtlqzGEQnIX#q7?^VvMiO0sZ=8qvX&45IIhczLTuZwJ33Zb!%S4penzasmm^y09#yIl%nTGNR(v|0{OBy`GdWnGVG%|#HApPO#+)YRo6KbvD7vnTH*4WyIz*`xN`x1&2_;)hP*x_%!sKP-a$%7$A*_}=q;iFE0BM;_Kpz4j6xKKa34A^rJ|~|5nH2#aO9F%mSyVKPWdZPxRG<x)OEWDs;KEE82_*tTR;W6Vii%ncG@S<zGzKg@rnC38)|&cr%ie5M-fXXT-rpLm1%DGc^Ko0-TyA{28v6Hpne#9cc{iIvXtN>me&)Hi|3rMm-SnjzBMXQPAx{T^NHt<rAQMXq0LCl}9e56GJS33{7W+sMSn9$mXvHywP|31mYCv_6GBYzx6{HG;wLH;vy<{@GQ?j<`(_Ur^DHkVBSz=~pru<+{oxR1TK3u#l<GK~G%d~unVG>Jag9f{b#DEY59*+Xff&-hB2q_UN7%A8>+uZ8%yiz<CX8I73qHFQG*kL?u_&A<6W(J6Vyp%YpC87ZUAOR3i0G)xNVF3Gc1b;}~@&Yx94d?2YI@$GP_Rn!*W!tS;TGzb?oi4O4P8pPuF@Z5`Cst;>EP7Kjt03}gV&xa>obgT}i!!?eUpaoqUb-{7x3;Jn0H%>fJEWcQj=>O@>s7uBm{+#0X+XxdwkliUSdc{)>p*NJon^nv@f`6QZJQZ88;U7_B(O?JZzdli!{S52R;Q5j)<~iu_@lX$Vgc>HS#FZ{W-HhToZ<C&w+<OzN*icwGxG<B8kGWv*+Ulxkj@?;fF7iFpNzzKEiHWyyBT;LeU29dc%3DPt#MUi+?E$)A~L1Qd|4*iu*b2?(N;Y15{|Yfqm$9H3_(8|c{hHj#>hk8^N2;ODe38!f9NSnG5AG}FRopAlcOfz0B$8OK4@g1P!rXh35hs7elaE?!b9pBzYVq;x-$yM<wsX3Ojw(C?ORU|Y%ZM5&5$a+x)u>b$8bNYZa#M+aTa=ZDBksMWoz+`bZ$cdWe__Vd5^p2?Pf2nFb)1tI{J`Jgzn%K1#=&XfbpMOAO8drPjs@IF@^X=5rs^${A@kJyl`Y+Y+wCj0|q8doc+DY46`X=8(O7<J}x;$ZFsr#ZWQr&yzfbOFqQ}6;{y~eB}-tB*A@D2@JR!yh28i;um;5zW7IDO;)IHl)ibjE$UHHzpi^y+!ARNLQ}G9CJE`vcC7%jr7ZeA<kjmb@H$tY14u<bEa!~GZvcnvM477`vm0&Kgs&+6X{Ss|Y=Hc^;hl(I`YIRFRAb%LvQP$uju$0A6RA~Q`aI{EOoV@b-2S(a)X4L<{NtNCpse+r%N8KA(P$+g?gOBj9eY$RD((Z(zr<5x?v#-DAAVkpCyI~evKM?^~EaHLS_jbbd%auixE(C*`aV8Df2v1ff$||>>9gpRIZ(Od_fzXCze<W5s5nnE3A_;d78bC7Au}-ja026LNJ|7CREN)uU(aC8XjmBld*0&)#2IF8A#W1XcNU*o53v<zMr^3_o%a5m6RO^GDqb_dY7ISxDqz{UAeKu`-x|WP09Uy@+Ws?bw4(o=5Uc`uhTtYGe){fM(;8_t~J@Zl-4ie}U#WEZ9Y^3P4C$vl$N*j*_$ZabOhw0>itqLD43U20V|GcF3?6;tp3&|9ap?T^oK-^Lx7{#E3Z!Ba&SSbo)==%cFA2n^FlHI4+S!|LkyvuA9f0X4z<ESB}3BZNC*Sk6!i6p}(Co&2?OtVfDcl1@VXB?=h8V5tw^+u<=Z>FkaChr{;9|Q)8yVE+r`~{!~D{<z+wfE`UL7k)Z;)@<~Krp481q02ejb8FX)-;A>lBNose)Bar`X!r+&cxt&t4vY?f+$gNFvf5=eM|IT_m#T>WQBWH<3TAe<R)Drrz;zJ1ktYxDC2~U-K1-|r_yT`Upa`t%^{|n!9C5Mkzh$foP^>z7=o1<b?@G_Rj`xNfk(|uXV`FK<uZk#0<8xiLwj#}h(>a9J^v(vcDH%cEMw?cyMvtb^te*MG%Fu~Ia$zGpSY}5Y+%G%tiv<sWe^ng@Q8J`uVh@F@-njohzAEohqrbCO5$(gH*689I3kHv2-6zYxe>dZ&`YeV^q_7lo0=7(2^THEo4(fNqgbGOe2Badsh(xk3#<x|D?)bUdLeTZ-$;U&&8&Gv=XA#siE=W|j8=H2ZS|jY{N7B#CA7y~0QYaOxUV3SB2K)$%?4$V@o`5AGeqXnfe0zw8iE755+y67Ut&AF!kRSZfV?TVaZP;C3JD?qLTJh5eShBvXAvmW6d~Fsa7P8D1f)Va5N4OY_iRGD_U!m0#gw|Q0Ru}}4+c(@16k2y5-dQXYSk_&=u;)}Q;AA>jiiB9R6>r*owa9cZ`aZpT7XC-u!b%hx#<*;*PRFhiGKa5tg5cFvglQE^5=40Kes``82K_Whdv;fu0SzJ$F5pXA~^;UIlds?R6E42(*Pk2yK~MIYKs}TRfMus;CfZ(VpVbNxVZJ;k$cwU^IrZrHft(5D$1-2;<&RufEg%kx>A~jxge|7PBn$8EQ`uKhCXJrw-s*n`sN+*nWX+Xzv{lDgXa4jmQiXHfkB?S{An=@yTkxsyIz0UhQi>NL40q)*_3d32&JxYW5A>az&}V0z;#+(UUHnf@Z%K2P&aaM)NIKQ1ZgkAPee#KReL}YR>$ON&%<f5SdMA9N%E*LP@<pWsYZVi;TRhVj^qYn{oz4|rm@@G#5Kv;_m(H<c!3}tkhUm@MVA9m7EQYb_)N<bjF|xhm9`BpouhqarUns5A-jQnaQcQ+oMRnJGdTc6#Q1(J70X{|_2pJy4xiMP_`?A8byp0K<4Q~@x@C4aW>-fBzviNl$6`bvsOE|uI$vVL?+ujc5~?tX$ImUsxyAW>N{hRF{C_ee9RVj&P)Rm)F~{JDLfS@<H%j0ef>`kON6Je4hdb4xL{*G76FHWV96MvpBzLWKlt6kFq=hs1Vo?TTX&LikT3xo3rLPvGNYuYNh<+=6IuxW0z>NLCbAfZ@-&9!RssJr$USQ2X;7-#%_GrJJCY)kOOo-nDSRnA9@Pw@sv*j%`)(MbF2M%L<uoEBY?l~;5Qy2l|pp=I@+u0BsQZn?nHkG!L2sj$Cn`ov}Q3?c<8x36hl!iN~sLkb;*@CEvAezXRQ-CeF*Jub-xbpIsVG%cthIU)rlsmz=_WoOSOC{H@fkwmWVG<EmSa5;C8hmlEgAIl5gF(O{Q^C6$sQU5~T+AzW73-}TY7B-WCLEwuge3?BU7q5NK(c^;E1?nwTacywm{vhBMBVE?&#-=}*po^|S2|=g<<8R2^At$Hp<a^-`kg;F9V|BmR#NmmWfg9hlTwq`uHfc@SMI5~6qV^(irR;}$U~fS;9#;xuZ6D##ZZ>-ae9k%E6)=#@!8#Axea_%_6N-NTF+x>me0n@Z9#j<CWL)un68qtPp;2VotlS1z(EDpK1mq)7eGc%nw6V3{_g%?5f*+UPzfOrRxuwjC!~NUaKr<NMHTC&G~#s5g;Th7w(Ncfpze7K+WdG-kGPZp1z7T&gFKgin?)i}+vZz;CxDe6BPVSw?BOR;<cM5(8p~SAS<c8NvxJYp3Z*(_+Gh2Rf)8}VtA{aL&SCBQK@w1dupE(;R>3Ja>aD<{+2>wz?rK79JQcs!QmBnR%V%eUp;k`V9fi3v!QKO&84M)9a4J-pz#js=Xb5s&U?jG)L&WOj(G6`ab0a*c7Q4uwrBus&U_zEX=YsL3VrmoUGqu4ZK%PO~2hhp;bMvWNYV*M2K7j0xr&h)I)XLoh)n@#C;knX(6mvnJEZdZv;4c%Bei~KY&Dd(4{P~%|pHMLjFMMi`K8CoS@=YUgnPq?UikH;<%KLfO(%<`y&#p1;IUPmW7>iEPIs>}hY<&u<J+OHy9Wb?urh=8?LrU{LcQ5QG%9j(#xB+P%Y8_H+;(V6!>DuoY$66LWgHNG{w_U>+;y)ZZx3O5JUqp1;S&7b>d5!Bu)?R}d2d*z;?&2m(t9%X!7&7WTGww<T3rIU&_BvIS;2O%jPpF3oTbPMpuONu5z#LH-muZyDEwg%;NZl0|(6r3AM>T0sp?pW{Uhbiav<)M^zXM4~OG0~+!AT>UQwG?!?4|;%4)UI~pTO<9$YrV38BM3sUAU{m7z+7UhbMgA!Ip+hx3`j|y-`Z4lC_kwqV6E{(>&sSS4%vXuSBP?GlTEuz#Kp`>@)?3OPi-CAmN}-;YL%CieGW6a&B_qlfj{0<(^mWrtNEPxZ=H_hq7ApzQ77u7wNtme<b9OfBR+s5p8vGdz47yI!e2ag5U)(7#vlL++fo>mT^Gptfyq&1`tmU<&7p}I!71zfZBcNmKeWf!0_Na&A#**;&KO+`u0IxwN`BGgLUe~9=Fpe8hfZNQ!Q#}3y}AqZhybu0RGY0I9F(>1NgkAzvde*)YrTI(7r(NJ4UjgRcI2=60I{~WzB^`tBTB-Rr&)lK<Y?x(*2mx_{b*dG5D1{*jaM(-QiC^{h^@G#RuGL+YUX5P%?ulBGNq6iyNp$NQtO{_s}seK_@K;A*L0vS05)y&#U~P<`M1M+)FtnC4<txMyLwcER7Q27NYt}M7eFL!+BOz%DpfFAI32v%&Bu@><;6cfVFCjcfIT}5ME0z@=MA~49sB`{0Yc{A7>RZY-uzLkNBd<L8RgYMwEQ8hM|&{inXy2xoQ<1zW!|!0ML-;3Wg?&q#1WRtcIPfre#nt9WN-4Lgj4&)q@e%?~@nS@gg?g%T#EPv4Os0U<K_cE`=xqd~S)WilNpeYcM3o4ZTP1L!kEu2$q(?US0OQJ~=Ll1hj{6G6A+}&no7HL=1~MY11AaxQfCbmi$9ML>f%i0w5C5KESI5CdWfxAoPcG|8JeALXqX$LOg@~&45GLuZW@2p1DEAB?syqz;jl260)1~QD~Yx+FC@6M@fg^>nY3}VDaH&>17OiqTz;XZB;YUkIwR$+yPcEibUl!wZnb^t9{b;oXSvNTyYP+6I5=`zT$Ph%yuj`{#l_Nh`yyg&`5SjDEUMp3JCD6z>7vJisr13yJBOZLDGmHDv8%mbE+KSm)SdI1V!6lFEv(Mguu$}TP)}aZCtSQIh0pBhGbNG-RhH|EZ!|VjTJX*98;Fd<(JBn7&veBy&<?-XbgSh?a8<xK#@Rd55|OJ9rV-B$>?T<$@UY(O!=bCG4;bG@34D1nMua}5$UHsE@a<Snki`euaLo1?e;sYzQTrZ&NUhr;cdLf({w?IY~La?{hE!jPjUI`PQ+9ATri}b?h-W~x}SzyR2@){mhCw6DBP2_;r%F0^a+Ph*_7dsUXlc)iY1atd<K<XRmPTCkya5Y#u?0CuendwAe+Csf#k}XhMIVwN0Dx9N}WlGGzd)02fdnn`U&Hv%Sm%)tC4Gz?zv|6=s8w!f?gol=vcW46FbZxbn96W|4H|!82Xs8RDE5hmqf{u1TiLZfyQoSD0xzu=xMU&8~XxMkU{J~w<2pWF^5r++M}*TzUi&;O?O#h^fh_Q+vnanoMWT;Lt8^c+`*u%s|w?e>hwI=#ZpKQ$ph*^W?*WMZ}CsM{LZ9iA2S=Dt<D;k?ykE8ODX=#)a6O$7nKF~e-PCYODb1E<sMDC^9qYyoKFud!VR5}bX*bc20bIq2acXCiJ+hKf>l3Uuqc=S2-7Kfub2!$NnR8#)0hA&pOO_jR3ZDb+785!@bSJ)zFI{?25@fu3T{?NL(==d3^<x_O`{T}0JV?9Dkd#an-(p-=j@*eIi1$rl8?R${)$^QGBQd6ofaokGBtRfqUSup88Lv=QzN6>hPY#4Y@MQeH4dU6<<4l1l#4yLm8`s|n-PQ|brXLo_E0db<89tO$U6B!or*5F{)I-B*m3o0s)wnzR6RA?#)J9E!1tjyjjK{8mIFnG>*T1SEI#Qy^G}(Vf2GMSib~FL`skhL@^#*z#`faxfO|j4K!r6!!`*sKa$^YV5w%>4f|@0^l|V8_ru4RrehJ!)@G>d^tL#vG1DbXZk`EDrOjcjJ2f^dH!?Z;QyKd+dH>p3%HsFHjH3y|yTmgYAw7eB|21E<*nB3ue=n@S;Mw7+fEQc4}VgOIPTqG6*$6><pf+?lb=HZDZp-jd4${!#Pp@L2xv00pnQ$hm4Khn`DG_|l53YsqtF>dkp4A(xgTP*L9sfz#A+{Uww64ol*#>9~MzqG6xdLJow(5sbemTsMeq3D_8?_*3sw;p6N$aOk<I7-7|LkUfr9K*V*#2f=NF*?dQ-FDFfWR+?Su;Q)*J^xVCon<FP&^Ma%>KDFe1@VV?(G%VjUvJu(xj#5%SPai)5uVxWD-FG(upx_Bb~)W{NG!M5US$9@kB#`~Pq@NYxSqS(7puV_J)}7%J(&eAR^?Hcq)ufOiuwx4!FFzx;vjn^KG4R@GlW6)XA(Dv!o4a~{}g5DF|Rb+i&#w(5i4hJT%NLOI@!8`?z9tEq$me5c<cT$ew=jwQi11;PRh0NW1J>kN>)Fs*dFl%;&0KI-pdV;1PVpt8pJe7&(f`6_?JikaaaYBm<+%{H+P}JB`Edjg0!*&Z`<r1E&FQ>2DsFX%eCz+gO6~q$}Z#VBJ7O41KC9sP&RtBtzNeM3Mw}c#M{HM8)<Qh1+l|y$G8d)1w)o84y$Q|K(v4dCeo|D<{?8OKy@VUj1d_!vt)>@t&?uvto&q`UaPAYxe`v~05p7KDvI+T&^=-3Nv}!@GzWi^41w(*+V&EjJl^Q3+w?^CH_23Y$cJ1+{lnq;5SZsuHdG1p-+9%vu&o?}?WjV1#=+YF+CXNZrhle1o;r_H7P6NWN-F-xOa-5D0uv-7CU42*nqRt_7M^^2F;B7x+D=sic~nUd%h}56AYaa~V+zU8d3H=C%Z3&%ptc(WXoniA;WOKii|v@)Ia%TXYq7<H{T-J%rj}fIQH%?2M|t!}MuXBEw=Or~fA0f{{s{00Zx{*(ye$y_rUM?nl=lWl)M^9*Sl*)Wf5S3L3v|DGFH5~eX7F&uG~Py}r71Llh=iq~qss!rBM|Uk;(mR1aI>BR-UO#4p}Q^vye$-<=>Qr<9C6{3dTdh|i(%d@&!fdR;Vho!C<dn`!2+T;K3^T7G@gNi;}isVpxXnnI~t2OOVdPR04@(?)n)F}L^*Gzx3V7sainm<2P%}p8v<P6qG$^C`JmRcQk0Geo`0l3+i&2X*(k7LwXEi8wds|ZQNoh$@wclY-`B-j>vUfNOnO~BuBW7JBxvR81(aXxqQ)@PL3Kxvdz*&8))+-TQlsfP8Os|FW^_rw@D8M`1Xb*ipc3{g0+4Dc7maHtjOM-V#(7Z063}vK+OgpN7pg?Jo8?@?+E0%Jj}(3fbW&Yp))D0Gkk@UrAi)}}SFO_DiQE8S1R}5k62(4<M$7M3<t@C#l!gH~@~Z%U&38dkk;>kj7jLd-Oj>8aY=fJW;5gK7n4nRe3SQF9Hd(N0A3@h?d`kXVA5tWATO&IwIx9_4LGA?+qgJI^I>ehPzK;sEBi1`lIbGvmb$Fk8#j5terFsV?tqw{AaWtzgtem~IDz^iR!Sj)^t=#WFyKfOUr?~0cU}rPlhrSCwBC3s&UDM`LHkfk8Fz*whQe02)A-s<qzp!T6!93!Kg1BgyQuuX~6)C7lh@`Lw$xG8=aP<1C#g#&ikZ3y~t_xvagz?LT_yIr#XOBa4?D4PMK%CAI^Ai;{IK2Z73bWR!n+6D&m6A1PWeA=7|2LvbnYp8<vSd_z3}sbEhC)UJoy-0JgqnCnN!s~%k9|C2JadR-UKmJyPeTTY+8PuHog>cZsRuFhHjycgI5gDJQo{`~!)Zof1$W1Zh9L>igyS=MyglX09CGLW>vZATBl$Zbg+r5Z1JsV6DjM8wq&D#BPH}Js$8*EQQLrsHSGyxTu>)EakupcHZiuQ4Z2DwF?ddd;4~>1;L<#3K*>szUR=wkWU$@3)x>k=?9o|K>$$qYLeTZ78?<=x*CYh1mG7(X6F2VGt^rzAf&IJ$y1_LPrb#fFWB$IPGW-rp-iG#5zpErZ;Xj}>Zb~jwe&XS!c`r)H2Oq3)|hyCdAFA*!GS5Qfn)Xv5O3kXpv3ZN*;0~9raMxmo4L&mh#uI1y=VX=@X7A}GV2b2W}0`(}MS9&{rrL<~7Ws(Y(VJr*ln$lrblHoG;ErzQaWCF$2iJ9|IbxRw{Zm8@T^X8)OtP478Bk?VLPFOAarC;!J5+y2Fn6PT?bSSmDsk+>Z(L<eFOfp)(Sb@TH66qGYIaLm`fN-sp42^Z4`XNEms7D$al@f*WSvq{BpYJ9TK0bC0zJAZKYxhq=vgzok8`Y<aSk?O2i0?ii`vIW<z`;zwR1D)zheBm%$IQ#pO*g^7(@_C#>0_OAJ+Lk91q&)t66?`mBqSw@q9}^8@SuXCJk$#o`=Ky>J{c3<(7RQj+k0YmCMYCt`Dj!oOY|gipd*ybjl_(S2_-&qS6uLRD*++U(Demo1|5&xPGY-kW)M_h$B9WlK-zrXDL#G&7=2FA`2OFQG5`f8Dkus*f{q0iO29K600p>kIvSPtNHBp6hRXN0!v@^K*<&xD!{bB!X~6Cdm=v&p=yKzL9OQ2fjgE#>jITR-2ry7Vh7%8<v23s~VPXKy%RmUGJKPBt7yN~K2(Y-oV)}G^e#YJ)0|#t`E>XUx8qAz<Ly$oQ`Qr0v0tLv>eNJBhsM3kDDOW(k`_#?pUI><w;3!d)1qWm>MSxR!-7wC_5lWU6#(vH{J;LXczWMJlLmFvh_#NXvL!a{HKm944Uu4>oWqfwZ{SLcfq_DpuoKJpxj30f2B5C(CQ#$ECcL|$Le(jS|3FCY4z1U3IyJg4szF||5ew^_+Lza?XM|L=ya(hR~bE!w0{W+xZ+v)uGr_uef2Kt%FLya(@m~cUTE=7(W`hHYO5~rQnU;ksKPM-$JqaTg^EggQ(kJI^^zOy^*_l8qWDmPNf&X7Xin=`g#3L}J&n>(Yi^u_0vvg3>%dxNsGW9)Crk}{Q$|4IIK$}cGa-&V`2RDmi5PQZyNLHo?VkWDZJW0+jXFtEesbJk2<wfkT*y9{iC496HUdl2%A4!X(gV08ZAHCwJj`u)Bkeb9NHLRh<I2cnc;!^+B#!5-s82E~5SRaf2qm=9L#F!D6%hmrk)&fts?Mhl4Xa%f<jtCT90jMo%cn`^U~;^i{A4%bm?u^}Oe^|}dhuxBknF)^1iMUM-UOh{fv*w0POqV%3cmiP%{&+W-T4D!eQ$e@&xwuDu9$1A62@GWb~ma3q(#Oorzc(Cf<_q~;P`V`Fy#IexvAfY|u;c460+erR@kTIr!Vf7&I+Hj4Hsv|7uAetLfK$%LbLk)(mj(9AO$7-PtT^x#pGA(3vc->hYsxU%laj5o`iF7=yu1u}RSL{nwDnUr8<k;~!KIfhCMe32GbmqAq`T5T`A%&85GnKKqr~L2fKR-(N=!5Vl<Prt>BW&7}XSBq382LfkF5~0>Nl|y6lcC3d5(7jcVH3TkPP;%Lh-s8+WgjYuq$4yJt@D~SE<oy~db_;SMKU=J^+QD4)~;$||NWxW_+q`l(2&RCgOyhhG<8_jH0`=7$lg_}0!PDDj)oAW<l!+@4@h^sj@kQYg$oms1W=o4r~j;4&gT*CM{Obsdw;!HMXUh|@^w*A)ejSB7=XsI3b7s{nlD@D^@}=R%&%Fs2<yk!#>&bzJDF*D`>25YYQR+S!~N)Nh4GuH^D%jgM54(>AK^ZcWw(27+@_$)JIW?%Kebnp$D4cK<OVAeo_tpGS#Jx70%U(_K2`h{r$?`v`q|)8YexfCOr-&nfmIYh9|)Bs8co@auzV=>L!o4JV1o(@dGO$VKm@*>W7D~_;s~r~n;s{3n52+JG~XdYb8)fX>9Fcifk`A0plU@;RYF-n)k!WIC@iD|BMf+dT~RM94c_C|k;ai1CFDqi`8hvF4S+q#5sD)|s&^EwA02M1M&cxwW^~amI7V#QYDUX3q9h*}rC|wBg)+NgnlMvzl|_)u<*8c6vKR&tQDuF-Mj6YxMj9()Q5xw2iBPrU2o=*T)<~ZS7}k6(gVv@(4%-}-Im9~p=;u9Z?lI^bjI8dAQKpVY97I(lQ*9tIN#9NF)i$k!WtB=rl(9rBA;PMLL8P)CM?9LSB2ny!Vnq}cLK<Zzm_V`>q|sK=g;gSGhyz_O3oR6VfDnmlRV(FPl|miIXS|GVv)I)rkkEu72;*DZ?Lt$@9aBqf304pW7Kl_uB-hl4rh<a8a}5keBoZ;vlMqN{8ymW{>Mp*j=YvvRHx9^Ik!!=aM9tDbmka6I(1k&|THWbQ)Ok1{(A4qtvWf%oL|8v6#EJk_A`wRQHX?wUp;Mw%DyKpnrA2@$r}(3I7~5b?RQB%iOpMdqn`M+n*^DaB<@s;x@>Ex2pAFM%yX<}5LkEgjsLg_jgC#-2<sm`BMVi`0g`r7kcGwQ$p{CW1W@`JH004~@slLNbAXz~S6p_sl>$$eN$|9-{6NzMLYav-S)5W4N%2L`=JQ~Gf%mNGQ)!|~n)GStA9+yYuiq*0g?gC<=Fh=1*hc%yvN9g0~&_*q@es!FOkuWeWE-DK{4TVC?s_lc)SmYv&TqVL76@$jwYwCDdTxGh1^qnRBfAjNL`}}iid0rJU(psAJv82&<usD{BRn_8@-a`xsm2?5Y!T{kphG~9rs>Y~v@ltW`>xuzkFCZ)i2vbvzRasU=jm66<EAzgu)zn=|pWJBde(qz($z-;Ij7p`nd$-?nuE)t`{N@k^Q$IMfDwqmPU$L@zw~25Z&Vd%P8Ex-|gYo5EDv!%$;&;jL?Y$%9x*4@CZFqqD%<J*63j}MLsc|few5eiT-HL7acx9^{NQNmhoFNyAC)DwuH;v5uE8n{7g;cY*OZTV$-b7L%ghA+iu}kNRqh&R9SBFO!vtxR3Y}i1t*kUjfRs}x8*u?;;^1VsANT`*h`!)zPC6gtSIgDk4cLiam`>ttRpO9exesS`2@ms(4zCv3eOac4((qS-4lSoRP4pIC;r|;V@`N=;Sx1V-A@q3#+RCEec0)+<=E-X;EU}Ay6T98nZj4;SDZ|2LG{BFi3MjHLH2WusQp5#n4!k`z@<9=j~b=Z7yrV5ufBgxS-Ci*OF$_=4M%yMLswYeZmAu)0ApzX$n6|o``{>K{m!A8FDu75mnyPt5HrjW&Bnx>zX=o_YKnn;NKAiR)>FrnDyis8Uns#-xnyeF<zgG~sHC#_dq@M<^PYx-P`OgYcx2+Mf)LsK?gg9B)0%eGxlT32;RRFDj-LJ$HVnN0PA#e{(}48z#Ssvt(z=;DGk3AB!4l5ip@!3G=1_vjDKX89exx|lQU#y0vP`$OW4pK%$<8Z_k4dey*97X~kKBV?zM!B=#vYKGn%mx-TtD|r*IKkOWN!Wm^K0co7f>6El3x_g4@eD9+pU;Ws#IoVytmT-!fR5H<%D4}!0mHglYzPJuM&iCeH|CCDRWIpETm{7Dg1~opQ=aWI#M0>?UDc5I|J%3y7!->g8=b%7_TpWkPG7y)kXb51razJt5fJ9mdgAkC1RXh`ato}3vgz0HN1beX?)j+RC&>GR$JH)jRi#-~_c_Qqiy$BD+pR!fT`&iJ6kRjv2*B#-z=$I?Wy@H3TsUOX!1DP1xcw8()Min16#+xiGFqKv7Q6Ufv5;ehwOkLSWWFRpsxd*rpDwfp;yR_n~PC&spAnvVt6+~yUe-1CwY;TVjsYCOBS{MAt?lok-v}c@piXANs<V&(@x`yo9H@qzkrh#dcSr8*~hLKc|oF`w+lA9x?@+W;~OzyH-V*c?hW7dVibP-5Gg!Us$nsY?tI;mh(qe^t#pE536LFHMXwxCu)7P}a`NIt3>4BL*U!&5yaPKQA%80*7kSV+VK`Pk61T0I+1sZ*(?A})x}a$I0oPswp6Plo4XazVla4<(C*^@v5w7#xwJhD7pgj7FXghaGX~PRro&bTTOFQfyqL(Pl-LN@{gPvec;~QX`nGA?q847+dZ6i%j1?f7V7H7Q8N(OI*qFT3{8+%^~UPu$sfv!5rGkP$FcQbqT31sKoc#Et&xU0Q3OUKmZ&Z5{M)MaWoc7k|0k+KXjtWl*&)V<2W6VLO2DX3?#}xVh8~Y3}65O0055e_wabg(dp6Tr0aep=rn<~0rTEnb1%(sbMt5<^<;28unr6&zI~qCc4;(F7HHl*w5*KxS0o`|@RB{(1e?{i5Cz+TkVtC@3<9-{4UtA*?3Oz%gu@>}D1mEwb&c|{E{TPV8aSv*cLzkgeK_EC&>pfAjo&g7N~$|>0qqtB+TXH$>ykpYp%bOCRzA%vHB_B-XV;Ltvpbkw>3DPTZxjgxVzn4nZFHTFt_(&T;0X+bC>Lg()r3^(yWWXJc=!e7Vva~>0MdOlO<5!Xh3NwpIZ2}XQHbAfxFFG4`e+%v#3&N_rVc9WEsMNnY@^z`Qk_V(kkqrjUwXo+<=VdG8MN%$wEEhrX~3qg=&HAKyaOwMjhuXYC6%V!V9A@iT|ZtiOi{Zq+Brg10XqgNL&92ARww{ED7+M-maxMi*5TM!{_uX9dK}5dM;19_)bAkGPcD8&3O<cElD`DcoOofCHoaqW<<InLUxfzQ#-18CMV$5bS@P=leE*HDW12sjYs2>&?PhIIV!Fwx&@3XzhYL#m4Lq{FhQoJ(`vAW4Ue<uJ878I)*p-|@i0PDMmU2LrS|`H*vqhp)o>E^C+$Gck3%;NFNEK2Ff}s+Q#Eu`lIze_a9KL&NJo_Ku<4o2-;n*%v7!a{femc~@CkRDsze`tFHrKo)JOsChrH2cn9QTF)tdR@ElDn3kk%~bgr<>FWF%U@vS<Nh%{H`#ms~5XF1S)9yZ>7OvT`aIP`z;I7d#dFz*lWr-3kwv~HGIq=&zP308E9nwTDGwNP{OFH)K_3UiBTzhrO@brR0jXVk43tXL8A+)O=f~am8zI#OY8og6N3H~JNa8s-@?fB(x?z{E~;49UIlzB<$@dNgEp#3s|6h7J<e`0bTA}G36dmlnIb`Iehi#yVHx2AWAj$wzFQ-6hP1g^s>vTE=5h8xsm|#mCu8=&=#FA|13~A96LTHz-jl0BXrO67iB1x5(fMHfW0HKt%lLrV3K`W_gdk1=KxhR{O45qIjcuX&VJkKvZ5@`%&Y3EAD+a@J>I%PNu5-`qj1;9f-+?peeZ<jwXb<Wmp;3JG;ZW!=#|H0ZPjGBLZyB_Ro6S1%N+~|Wq%hP~=*L74XNyT>q_uubbQ>RH&3=Hn>6vOlXm`8xN?h`5!f=|dgv}Q#L|$MzQ4rHJI}3-2fw4K~`+W$iGw@Q;SreKj3peDp)H>9b-Ov|=j?~xz7U#^C^ebzqjkfHL%1*4>DSD)7vYo<O$4;dh(?o84G}>MegNx+sgRV<CIw%+Swb{f+oEY6RC<hB?=lk7`uWg@Rqa6f|(rab%h_AVHmQxTkf4rdag6$J|E#E^sa^hCkG`M2QCapGoSB4KYJT*<ymQ-uQ381o#t+|GM4j2vvajwKr{nhwn4u1=4Yr0YV2KOIRX&Q+{^KKP^HqSw4Sm1<R9zzNbWkzGQQ?EgmfS`10sv{kg6#ioIu!MSKlpS?RHma!7DPqN#{k9~*%w^l$T1%;?Lbl+-`4Z@JJd12b&(h!G)Si$82S8m<hfNR&ziTa!QsRmY(Bz+MiZKx5Fu@ev!vV5aMrG$C#YkoJjZ7SCypu4Dau#3c?(1<BNYt|>Z94A6cf$N6I&y*%(c2qbF!g1@zO7KOm__{S6oT&k@J)6Xwe<puQ^%AiuJgeR6_$3}?1c7#?-`UIY)%EhP!l2nVm|YXD{*{@riiq9C(P;Nb>{S3-<W#(D-~}vp`ValPzyY!9)$sDB9@|w6h-%fO002ruQ5kO5x1kKB=qvHDIpepC5Qy4F2PxKU=T|pcOfl&oDgBra=a1@FSXU8-QRoMvT7=QP$$tPze?yG6bFAl^^M=N-?;4$P&CtPcv;S!>sKZaJY|qh6seiyqCgcViVXMnO;i<Oetm$T9@zL9Z^xNJZ$d0V2X`Ikh>4g2_qJ1za#aiq4FaQEfK7NRN}r>b`$s};AfGS75^E5d@%B^7Dkj$6XB^QTc_;^^qT}{c1Md~}x#>s98~;j{DNCDJx`?Dy#dr(}Z25uZ>?=M-J63bIMFusq4m?my+5cf3bsL#yv;vinom&N)$r05joV!@@xWW;&H)F64wYOJaGbfEDA5O*bFuH&ohw~T{z!Vq7dVOWUi$HwfV)3C6M3B<L9@b+xO(q&TNV%7_q`=eYfo0<Ke#1)~bhn47ZUbu!NzE1>S~|bad4Xco8VJl5q%-8^5hvQ5ztwc|6h8`e!Vvu6blnepXdV^GHp;j+l6~c3dA^-EddE5BJ8`_^?4Vi>z>S40{~F|vum-1$Ui?d;__Bz{jPss9pjG`2?H~hr)4=KClI{$@&nRe<ppt_*aX<>gSah=mvDySus=N<^ZPrzHN+@4UcB+*sDwLNyc$yG=Pg%B_imKH?S?b#|7rdgOtSx-jdS#pGEvP8QO|r0WQN^w%WN<VGz+Vy2Sam+-_0kP)2A7!^?(kp2o=OITqO2zOCDgIFL^qo-YyLs3BLUUtG^La}7=Wz3dg~j#xR9*P&~gC%_|pdta`@3)Xa3jzrD8A=oJwPUd);@L6D#6*1x=@3oDhRBw*PkehKX=b)qE`!Uz=eq|1CO*Y3ikR>gg&{97qL#{*Ma>2CFh^r>s0R8u6)=PrfSPHzfc(7qz5ML7d-Xehmlig;pE~(51#GDZJ@UCuv^A#~w^Z&lRn~43i1C@~KP$Os1EB$skbR+UYRqeLI+pvdQhnl?*HYr(_rc4Q*aBq|H7dMG0JJqam8&oa1F%GvSe04o1kk)q*+%2WYKb{)r%h?I2_rIVU2y>&<N*I!>IzyuuSfXXH1F;xWJ&>`8Gb=7|QNV3=oDr7r=23uR_?28fj6vB1Rwl>Pi#{7JxG`fP6o0i(1Cr$z2b9Lz>UC&|!5&<lQ&lt<z^HXFU&Ju885<IBGPH^)E$6E~QE<%Rfcj^dFITI6br_Ms2s)D9JXmn(wHDTw4v*cka4PEF*=Mvo#fL2t}+RGEq6>#lv;h?8qPfr1Y%V+|E(CJ33DK+kfB&MjG!YMK;w1dI2;kd=(pR3yJZ90kUQNjk=sUq9aaUl{<z6y*s(wED6?AtT64?j?=5n6gHE;+C@Z@vQCrnTDa(_n2|EqByF<^EcW9Yal>x%jWe;SsUa!-9S7bRiwBB`O1&o7e%(=ohwG6U^JrCHtc=!Xq*8&zWin*k30BCTS22zX+1x7@qz@Uv9sl_G(4WWq+#=h6V)ns#v4R+^Q(DHAGmcOwHH&93^Y#nkPVVM%94aGo3}`ELT>fc@dcXF1}3o9haKK=7gTCGTpcBGJWyTpRdjK#4~!M`1F#P1y_3luo;yeju0Mk8Tk=N309XsDlTKCOzgS}vj5vYW<Nz?8B^X-G0-4{R+AdKMM&;}`-D@WtTuwpAau{n&NCDxo>sDQIr$~|js816BvHL+W*ruk$dI6^=?U#<@MD&>frz@Yx0o3>D?#Y&qcg7^Y@e-e<;;(oc3*NdTpyw_4-3LvoW}Z^Z-G!RPJeasD%bR-}6HP^Cnhy+}x?K#hA$ndb50tZwflk5wfth5jl+8zikIE|P>Vi<=l+ld*kUS_G(vDpY)fisUTz?Z@0HofchU^|S<O>u~6jL5$t%#z31Vz|W+qC=4xsm?GlPHMwQeTbtz`d#r=Wq6L<|~8ruc?ZeWU|5R(tNKZ_I|vqLMWTnx83Np=&db%Nny;zFjP&0Zvi|e&BLVbhVwE)SVR(-ya25a*>zxrO@tN4NXzT>oxWqnZ=&QyL~!+X4@24Ju`6Mi$9EA?Jb@(Et+S@QK7n$Kr3v9clrOV2kYx)SV76{UUzY_Wti7d?k=q<?dP3f+Oc*vjTid_EuF~(etk5#E^FDNuOo6koBL_8E4%}$r1ZFy&6Q`pVuG=023dymS-0Fk>DyEfVv!wR^vpX_A0TWsFG46Q8{TX?h(>=^^st2<7=(KrSLn#2&tuUCIq92X`d$;iSr=iR^yLuVS9IX)o5y~GQzy5rAeD%0Jx(TmZGDnxbDiu__BzKH3$NoYq0)a#QpqwUcr!~Fjf$Nnq%(=aYfiD2h8@awlnw$X1drgWZ1L)M6>m6=K2=3E~%Tn8oHo^Qdo5<CcOK3Z9G)>`=q^vw8lC4XLEpFe(KxS{qIk&u<6}&#|fD%nVZv9L@(gBH6%LVrUnmsaPxE{G^Fkck)pTm-JP0!6?&PpVNReH(8!)DmBn0ZDZdMWKk>`_UNqS&J%T#H~@ML6_`Uw~9LwP1~vP7hhV_{%zJ{Nh4L34O2+Ek0{vc5x1ko5-WYiN!e=6<u-8qCbSmg5UGx91#U3$=;tdF|~|*l<(C(6EWHsiv>hK+=}1JzryZ2Az+akbnCDyp8@n<OgwR)T~7L9Xzhx!yA)rHip8REZ=Vf0lfIe*)^~{zO-uN&@(KDys4>by%nocx0=t9+SzN>jdzuMU4R?r}Q9Cw3>L_APKEOd|-A@M{*AVub%bFJ9`oXG+P!DpTTGJtq1Lf+H;2X%&jrFX4QakMLNQT}74}|0VtAcI8P1_9=6nMjzL!X7$U+lKVz*8J#g8Fm)K}_+7VP=*dOXF4=4p-S@TUWv)ZGvvZYi*901*%<u<}qTq;=!RK_MhKt^O?ziEC4qxOO0_w<<g;zF~c9{<JS^i^L>?@;DI`=0ZI+*WhrW(6|BxnaV~i3ss3#N|BXWr#p|f3&>KtZR9}&ysjrd408TY895Q(rX&50z26yx|hCiRuf8RT(M{A@2Pi5bs7Lo~<mLqf~T{-1$<tjH`0_8AicsUBD>Vpc3(Ke8gS8!(|v?FJ-0x2NN$J&z^Q=KvbaU&}lNRy`S3@D(i@fR~M#k{%w9%C;|I+OZ#LpcLY-<pB9n*S#5Qzvse_6{O7tg#ulUNSLro+MMw`5bbZV)GFDos9XiQwl)+7nJglWFxoeD9pk85W`@%Ab>w!kk20bGkfI=h<=KN>s<B;%VRR8;1WgD2mB52#8AQ%%hQk_hjUHwY(oL4?!byE(e1o>RmJ0j^zz3AFCl0w<ZzX}j;#&5p+Z(ih6<cBL3lOK>Zi+CLVpwtahSUQ8o{mJ$w*o^0xwV?s>MZ5nH!~-GVNgh(5IM)l8xmRn|(?0DYXf#ne@6AGZbzI)b9u2H;KPSD)gm90`z;5)v>;bxzUurtt8NnsJvpXya_y&j}z0xGV+accfY#)6GIH^->|omy9cTXnIY+L@!@;r;}r-6V>vfFOtvBO+X#j#0dmcP0HL$tmU(V6flK}Ey{s26@@kdlAVc@`#^zmZcTA~`Mhi}8Z;1eQ)(!wy|Hs1yFQ|Ga;G1}m!{%QxNGagkg~zY^M9&WkZ&jlhjL^&iSsY`flB&IRo<h5+?`n$-`x5eU>jD`zw0$9mMYr)R2f+7IKyyp5HFY$dN-Yas@am0E4og`fcOk(6m7Ss1HN^Icgu7to%4E2yvTyaNPO|Mj3~U%+x7ci`?{MBLc0<xBp|4kSm2u5|7a{N@0k8`yuYCw&Bh}ObEvhihPxCictrRTzw(}zo*(B6dp-!(&b@Yi!7Py$av%xi$)}X;*H<h<oAw9&J31qQ{Cx)R{!WEuG>TTNay5JVJ$MT4KlIZ72!zjJy=mFaiX9hZ9WM2l@DlESJU_3ni#fEah>Q_;d4x4Q;^sV7QP0g^V5k$T1frcE5abbp6k&E#g7)yEg>#pqcK;<Fb;)76q#+6V=ueCk1mwtZK27hQNfR|rSUi<Ozc8cuvsZ-URA%xfWTR`2J^~Jm-%{3Hw#3{q~4DK`cA(DbdiX}qZt`!>~%J4*M{Ki569QRsCVkN`M@UKb)#C?lsB%ZtH$z8J?zO<-pWmu)Ii+)crH2VpIHHHG$liuqhm(L8YsmFi`h~J|?tB2oIVGVi?`bpf0jYj-WFoaG#@?q!THFsv`F`T5Gu)!FK_by<R>oZ|vgkcyjM7CHwE=2tqq00wow=G{I-vpD5rQ#+@qZ>q`KLXg5I`Mp45Zu)!2EDe2%w+WSEhjDyS7G08Z`JaT;Rr|PP_J!KoVc3$r(;dsOZ~kn@WAydGqpL4ruN0gYN6C70aU=8AIhVqR`klI7JIy@{U(qO`I}nNh{SUq5wGWz2>m~UW33+moymNr=8R%aLAqE_J~o2#1%Cg|)4-*>^#uq73=78ErK9@NnmjpT3z#j~O7b$H2~$l_%MOG&Qra=cibEEQ6kp7-0jE4Hm|0nbukzv!!*Cip>{?lgHb@lGl7n;v0+Y^s<13DgW5`crZgV;EiGA!~RExi09|LgB#Mw3L&h@dypR1x`y*G~hWXt0BBJT{XP!0#PD34HHny4IosVLC21v!oO1!(Asm&S3X)*8JuR!-IitoCN(%q!nE`ndaa6P-D21QX-mSU6dowms$~!tyIXA#G!BZ0y~mRd&vZfJXR?+QBB31pQY0dIV1=lf@2lCl>+jzaS$`Hn5k!87f~qpIvQNb=kG>Z_M<iG^Ax_it1}?FQ7vpLq#FR_OASKmP-m$nmCfU3TW<j(%}w2CBJ}*rRR1E!h*bXiw||{C-!7zLRb>2%y`i|2A=yxsHTgpRyIpI7o0zAdXqmvPngy~-O}e5LMyS>brxnf0R(0#VypxJO#}4W6Pq!FUk2`$rnyEKtgA17a%2w{s8gt*F#pFuEFHz8(a30MqhxMn6ovAsMT=K^BA|dStr0UWNdO};X#%pT|5O<hA&K1^sgIV5eG!)(2PKv6EsV6_nwk7BSbIle2-9*(CyrJaklNm_FTlk~LkWyJr5Cxv=EK<g*7N&#z#y^0lP*5!SN|kY(4q>y>?UP^f)>qW1NRl^a|v?K(SaB(i;E}6NGoFeZfFQO4KiQ(*nn}$+wN#{*fE<||6U^B#vu{Wu%NaRPNwZ?LLT;KmM%I+ye*4u>onZXf9FT<rok06TZ{gK<pN`ox5<BPC*uIyKyrddofZy{lYkcUR$ARrS!e6OuLpDs;|42*ZI0qUg)xbF0VD(B#D@Kbyjh>(eOz2i4(B)87Ui2tyT3uG!V<G_f}g-s#m1W#+WPyfh!Uo2-3sO68i=Ij`cE6%`o)oM`QwNvm3cNx8_))Onm<)C@>Zl^IwJ|QV^JC6l-$!3WDb4Hn=2Ow60$>KQWTEN*Z)8KQF%tiV{4liwDd#40k#0=wdLmB!H<FG1JG*0hfMVUpq0~SWTT)4Y#o(Tx^Q;{#2X8c<^^;=4nTRh=6sy673<{vQW`wUe;Z_90kz<ig4pK{<o<>gB<&U{(~HT{-v&d#;bH4eAEW)pOp#(^5H?jynq+pS^(cZjL$*l{q;q`7O^bYL&`V3uac1#==!<DjShG+?^>QkWpF{$LXkweJoo0pQ6~8dn*sc<{5WgLLtFE?-LJ2K;OAmdj?Lp&?UlF5Hu8R(@!St$3qB*0#Q#xDdA!C9yj0CneL(t_}YX8*S9vmNGLJj{L8w6W$=x3!y2^8rnl$B}t8d)*Tp@I<_896c(ouR~ESM{fVA>!%YzROQY(agEDt3gZrIAJ0F^2$Y$gF^t`NlpmsX)`2cjnw<gZW+P-vEmb7_5dSwS4^2p$MO*V0<dJB&y-wv@1()t*6xKNZxy^Ri|8^AXDbm{cEZ;&c0JF+dg1rqozt05i`*+p;%KZgI*0#6`G;^^fWj5@QL7koNIK3~zdZYI8~0Cl96=b5m(+Zw7*I5n46UITQTbwhI0`a_v7;S;uL|f|74s@#@4=f*%TUXg47))%)cR~24UCI5*gjR2=`D#lKL1*EhsQ!zlUI#9KwM<AG!7e(YBfQ5A{2&5D%-ixb0;mkcSHOj>yYei3pJcP|DO^I=mF(aG}24uy31?KMoL2sCsbM%KDHC(R&hcbQkOnz-`~GKA1s7sk%SMzGw4r3<wb?w`wtzSZ+_~p1T)QlY~tZu*9)YFi3|qZKKcOU6>|TPG>Xz3skJi0xCYSzAU{%(ZtyThS7?TEWN<P1Eg!Ywm)i?hhp@C@bZ(wP6<RR?F`HQRY(U)FF(Hm+I`if1f$3o!OE0y6&hhONLdVz6v@n<kyzWln|EYLg^Ri)O$eUnvsrqN7Sv>5|q|3O|jd4wbmR(-(F84hzb3f&>Pr}4BITL!A%g5KSXXM7FL_0s@Q=hVbvEHnyq)u-#)eN`!8tFLMNCoD&n|jN6&U2a`%1ml}RSAN{SNa0y9~a@L^&=<{50A{zPG?lTc@-zeh+So}HN5JvQf)+ZonacK?E=heBR8Cx814B(65kO7lKUq8`UhL&n~m&Dc=9-8hZz~AdOjp*Q#~;qVsPDbahxxeR?-!~iDO~XXx*-?T3P?)<8TdvEs3^i0Fm%DUX`_<8`Y`+lN%1*xYGDYi03X9Ff7HY_6>AiseDL)!b|VK!bI<hhuBC36oK40ok~#uSAoy!J#|T7#g|#>2<~By)kl6Lfnl8Loe00?kQ5<US|&VbT01_WABQu2VMnuJFF&UHTlf<I@FphU;KIU%W(jRc&^jJ6{W~wosq#Dly(&7<SSj@sVRWSV?5KC&j5pHY<Sc^N0TG8_i5svXsJ)V}>_c7?PR}Uzl)+ZC;@8V|X@6mJFkdgZdchrDWPCiHHJ<_bogWGEL*SMP+yaEmq@K(*gOEY=gOE_^f4W)Gol|7P%3=9B=^ydu(!{vm(k($IX|y0_kinb9HfVWuXIV|#7gSvYkH0^)X+_CR>mfbyS#hWSEVF`oA<o$iA>+GYJJ8)L>%C6sgI^8_ILvalI)I=^%?#!sKNtpH#T7wRV83t{zt=W+8L}HwpfCVEc=>{BQBLNqN(;z{R2Ln-K!Iw?G=ZH-i_-pJQ7sfm;8aDH;KjFIgXL!zMPYpHtS^URdO4in2;&{MfrEp$6vcKsk=L#DWwy5!kGuy17$-~oU<F%55I>klR!T&va@iTq>hy@vR-hFW0S&dM#tD|Z4ezv`)8WOYHtl{YkB)S}cQ<VQzau;U0D?AG{v6*1C<fE)VEgD?QNF?Wc7iB!gb(9Xm*BiA{xr>i=DMv8sLdoYz$G2qinzG|ToIPZGI3_Pat7?Z9k?8JyGl+86enk@z0rDy9rx*MeA8uMWg>yu66;rk+Hgw#CSZi%CmyGq@x1}*6Xhg3kgTw1gizTN6VL_P7(9eCtBC0>a($371qCLvtIr?U-3*1nj9<}T=~QW{!gU=M%_x(&uC@*<PLS%LUFZs56o8JUAJl>41qSz>JSR+VZG%eYHO25(O?04Ud-EhXLEfQ-J??9S=#sUBL(_oyMmaXwk}NiYDj6;Hq@n$R?}v%_o3MPj`5fKk8Nf6mkoMPsQLG2%PH!9!rJ^r#JlXAR>L|7iiyh$&lFQ>LYCg>z@H%4!aLWo*O4ejz;u6Y0Fk#_sXr5zfJ)+YAh8=)=O8q~#G>*B$#}Jf=5uZdK5!cVHc(DBuGn_`iBQ5>D0^f>GvXOC%dThd};imzp<DIu!o#&_3NX3WXT^!EC!xC3-I6gR3IO#Rf!mhA#pjOt>0-Nd}uwtuons1;c|KPzzHY7H;p;2>3t6r~kEf?}tZ72)viDH+NfNNtrynM2;a64vFg$-^$)RhlEIpvd?DS*)%51m+s4(GeG07kKRM{qRfl28goV(}M4005Rjaq+m&g^iu~udtd8F+R%>yNbNam>@1e*h#9gKuer-$Lg4zf&nP+zL6lE@U)<<{G=t<7);(W78K0fP(f_iiL1@dYZdERd{b!{Be3TFWeeKhLpL578zyljP?Ox0F8``7*3Bdw*ZTzt2mZ@Cl{2?@{bAIA=0fw8W^Sm3_a>faoP)PhkB`A2NNX<zm!o%!5VGPC4x?YvHyL500)M!_9#XwvRkssu*#>ndL<o40bJcw!TXN^_p0YFN`P0B!iII;$YmL<Ya2X3AeYBBL11(E}!84YtMN#>{FXl$kjfBFpeT$!l($A6zcI7K_w_#yQQ2V+{?=W$;9`^@FXIdD(RRdo(neU!RjA8<On9~(r5E>!%V-j4kgXnCw9k+q%uWH$T^~>V-Y}r;v*wvwb;jIH_!sA^~fa|1R0$G?pakI*Z+7G43tY^P)X<a~tQWJltLw?(>UjK7=h8IjyL??o~jAT4xw8v`45}}Hu@Bww~Z_16DREW8F0V*JiIL;ODfOD*wr!;^4Q>LUkTZRY03i}4Wk@CY68GvG_i$8i*=iE;W+K9y4XH*L3`&(z<n$>aj>uOp{k7<n;xIUJTRQmV1l?Kcpk%DB*5&o<M!&R#mBd%RE=pQ$hNVaUkK^rM>5ZHs<AFfeYSO!bSg2Bn5bpxP6L4OZgPJnZ+W9vSgMcCB2>w_8<kR~q3FRp}|EoIPW-T_X{$MdZysKNK9lrt|^xsEMMQo16aT@I`it%x^1HD(DpuQ%*GtnhJPE$|4dDXR=`VfZ)_m88H79I!+S31Rq}m)|V{F5}(S_HXb1)cf7)#I)N|VdLY!1TxQtzRJ^%v`Sk41gtD|OvM(>yc2;q94!p|R+JrzwLofnea3($&Lk!^KnWxg70k2-j}-R~@6Mmv`>Np!N?bVDsax67*4tAy=(fj^&J?W@UlLS|KS{VBv32d!q+$}a35_zK&5yf>FX4C%65BgE!rV(%ywil{biZUhO!%zKlL^?b^Adb({n>ROF!g3SDsgCxHnh|j1_g0r*Tz!Ktmh5r_XNdt$I@>MStj_42?){Qa!ePqyrZj#R+0nsA!@2{D6cMzRABcpyd{FSVP%A}Eg#@pu@v(DyAbTSCuQf{U^CWs7OT+cO1B4PDH-LLUM2}27#qrTIV>O(|HEgau)<+Q>)-Kc*S}4(zwwiDf_0bYx4E%)uDkWM_4%d-fB8F><wRymyJbW>#FMK|(faQ&v!gy(S2P>D{E(Zpp1{78#NsczUlE`KrJ;?JLS<8h262Q79d12Mh7vete?AsSLy>6j?HqQp;65j8a&+XV!6nYu>&F}`<mM4{<5?mp2Ozx8XRujxfxxlKaA}#RGzGMe_W`#WS}(dO{jT@-!NX)S$OP2iJH!5a1G8!%a^UL}VMc%UNlhkRO52rnGE4w_*wvqLF#k%Q&Xw`oLONWE3}DGtmc!zJj*E(0MXQ=|j+Fpj^|Ir&OYY(j1?7c~QQhIAjpo+s;&rLCr-NtRJ!K)2rw75!>D{Skl8xaN6q7FjqA$J>0g{+47eAfknwxg3P>%0#I4I_62Mh6KsEaF*H=dB3n|7@t#$YuiUEG=~ikl|DdkIyDcnozX2e|jmks|ukgDqD!TT`IUHZh?#%t|!};@7<fG5MM|X(W@A7A|J|`880~oS%0&pn6}B+U|s+54UTl>uFKU<LDAE<7%}s+?+yz)<i5bq6np^I{4Q?x-j8Pygsmm1^=yNgco#~mUmfT<gu$WiPi9BOzBTM!oE&?-V311pO<b*CVELU@k#P&Kv1}bt6FEWo?=kQStwvpCnnSbG@;0!zHLro#5Dn_HR$@{QFOMHzt!z_7rC`Pe!RwbE7V#kSg4_2Wv{<Y!FBe9+Xn%|YZrwk+Lv%FrFKuaERii$MiBqR02;*l%Ax|`FECXB4N=a^3k79FWd3SdoY1y4whz>`Pn3l<?#CZ2rQK%RF&{)y+z*#0?O6Am8B8O2@-T@=`OE7Du~vFS2rkO{l)~NjPqPKNzyi$~7EP+S;6y2@3f}$yLDy1Lph^)KIg&O%R`i$A;f9*u+~O<jnALjOSt&D^Kbv9WPlto8kR}gU)Ggz>7Kk3CFf3~u(FRM+67z`IV13gC%Z}m}MfYt9!^7Iwpe*!aXsw5~wdK=+=?;;<R0VwiJ0$3*=%$I4A+!*4V`KQrE`XS{5`e<4h*)UG@0J((65wIjuiAmt^uI2({pqP+ucGV&*vr7p43TB|vofzaHX?cjhJikSfYk}9P(*m&j2m|oEA_6>iv>yaVnG!4mFgs)cG*w??d`mWTFcvbfa50VQ}ShmeWc+rU;R%D1CHB8XisKHPNT?s&27+C$-%-1!P{&@FJ`*hw8EY&#BVWwtHE&XxFq0~1Ni^0L*3Vwa)e1pu<l#<u=kI*XgTKCCjl|ffawu}%HO>9vBZtj6<>i`6L74x+`G6;BWSC^;l>+!Uab;iOKL$hOH`sR`o*t>)E>hR?=YxL;LydeDqHYy$px1K53}f=&W0Y?0Go6`;+-|5a@jA7&a5D6K~LkWk4k3ek~Tbvl223e%RXVb9i+y@4e0f;O~PFee`+iMGZf;FJD>JZR4wKQ#>e43bSq&~Al$C^il+eW9Yw&)mCe}%R!}+~^U}FN0g)b@r^)vlVn_vbU~j&Q$_|f10d7E4{5tDel}9Y9MP@0vl%(tXiq*i|*hTj+7NB3)n@cSgTAF@F7WLd5!8hZZye)1{^tQq=6;9M%?N>XC)ry-H@kz_aHl}yQzY+{Il`le4Rszn8%~2(l^&QWU6DUkfTm&i%Vrvybs@k+nIxL;ropYI3O&B@?_#=1e*B~F%<LUPr1{`TIlQp;6hFmUnHeXRGKG6QLCCD_yPjEo+py=8c=r9b{3WF=nbl#+k_O27znw<!iCqW|{Hl7?=)@GsDqh7?urqQ#PO7f6XS=|ehJp)@<y<oQ3|N7Gz&10rUgyP_{91n|edSLov5is(?$Ycsew|F~3+19W;H|u24ldM~Tdx%zQ&DcC-(8l(S@m$Z}`;BqU5a`=d$2HSjYzC-2_2Rm<O2Yx@u{^$X2D!?^RO1xa4^t#e#{>k8_AYn3f3Iy{YOxy0Gr?L<&juR;nLaeN-{D8re=#O#vd$I@i%oono)l{vt=nk%AC$~q;H$WFzEJs?(LiMmQe9et-M36f7`?IRMkmZ`^Nk<9z2Yy%DO56aza`_L0`!j1kK$3*X00@chmN~_ZeKmwx$sQ%OV-7yan{64ZL$c<BJ`k^HC3A8gG#{Yi&Lf7D3}4|BB68=urM5HyK|>L$m8EF-o@{8JUp%F<s}XzPJ$k|jIp4-z`TTNevv8RiD&wDlc=g@>K4{00;pQlHr>P+-9e0o38|V-NmKc0j=B>z?&%qv`H*gCvZ1T&sm911i(Y8X!F6$({r+HLJD1J(AFA2Z7(^8f)0r@g1THpLzs}^zXDGuGQPdgP&2151u1>?@n4{O;FnJw2&BAI_Jni8v@@QG+iEl+00;xU1di8pdEd<H0N$Mpphu-&#oj-57fu0%^A?{s{;+nM@3{>!fegw$T{*Ve`so;aAJ!i25EdhE+xNVO@DA!9QIcv*SHI(hhlrAC?Nt6sQ0IY-Dto&J7wpSQa{P%6jdf?|F-m@7JjY;)b^Yk~)@LGeyuW^8*9)QCs&Sy7K<kGPs9}d1;KTkMs5pgt?J?m-0<2^@Pa&_n%zz7@x=RGqA$_|XPfs><X3eY5yH-kv*SbNas88c&p;H+*wVueVgG9iUG;`zJ(<XG2<o;Rl(8a4#IJ^XE?V1Ufn+ElA-Wa_ih&>!8fZMwA&)P(Jr)Y^@ph49Q|=FGz|2CMI~%nifKU|Z=%=4YrM_vwzWjrx27tf`=prrd?wZZ1zsUu776QI4Z+nXHx+OKc=?%pO}2r}j3MnNcYsalz<!39#qK7x`rk>B#SX0nG;d`0g>8*)W&`JgIfnk6Tp_I}w@%)+mCC0{l-9c<I61ZaksKwI;HIW}!X^v<<l^hSc-wxxH2LZBbx7`&$$MLfj}4_IJi11Ls=ymC^Kf5x|2=UA_C+&An#R3_T01daVYkBdy0^6`Qp?R>OE{%z;9XMC=Y4#te0`h|&OzVLk%WwA+$nP9En5YzKpi7MyL6zeu)0SndPB31g_r<V75UhkL=IC%G+RXMa!>Tf|LX_08cM;PUnaLt75t^RaYs8A5gJgD5?38~*Pgl*(zXa(4>JjOI`U<tom@)MTH5$*6Exkst~37dD4UJ+f*y!K#Sb#>N@x^4a$W2(uOwcY$yTvwDxBI9^~)rjyYXJXZWQ6n_l*dBL0LB699@b`F<=@I}lY1Ad>txyry)jW4rvhNehJ*3y=L;~;DqVog-i{utPAQ(=G=wdrutp$b5c2*0MJL7BI4w+6#ToIae8sAQUknjAH1h7zL9J&pe!kpfM~NQNfg^M8?j<0c4Cq@2qnH~PD1CQ>2mC;bz`T#*N)k=qd)Kwbm1TLtul<@<K%-);=d&-*k5E?gUqzab0YT#Scl;=Kf5%*(^ou5Avu)690DwlS2RMz!ZDUUp&iD>wvwX7d^U8$%~Zt0U<vL7!x^O5jC2bZc5oh>o_H2?>ONdr&L^E#0;loFD-M>j4of)?G(vseVoKj!D)$N$6+GKvfEea--P=>^qjkH5)$0au8Cn3GWT`0r|bKS$+6a+0&)_%3(2(Wd3B9-Xdr11{-MlIO$>~p$dN5=UvT`SjxEP(Wz7r0-HFPR75xfr!yhAqn@NC6nv)w2v;TQ#(y7(Jlkv5YqclB?h_V0pabDj;M2gdxZLE4L{TQcayViP?K#*zWWAdQtbS>`h>k2Wx=41*WgT+u94G2SG^;R2KnMA%F7WeEFvpeeTL>%5KEC2<&6c)6&W}C=G{Ma@bPs|?^o*40Y?7vAEn0&BGN~W$`{Bt$@9^O{AiZ$4Xce855MG4MT)aP0Id27?vN0b>Ixq-gK2*a9<aHp{K0Qz3*X?-GL|)H9LOQ=UJj|owDbj@~2Nbt}73ZN*0W|b{2Zt=dA>ba!wG8=u^qPt;Ly9QWOfuOrQ(`U`&~rI}Kk}495Kl8|tqU}Hhr}rS7wDkbtxRX9QBSA#`j{#YG1O`X;fBlZQdYClPnacpl<>`du}ey}EayJRf>973Fg~JWXl*<-@o?D0Nd_QIWJVy>Uhc!}x0AC9PoDlE(2SJMeX<Zmah?b7R7Tx>uuEnBV-eyTLN2E)=u$x{AwO9SFS1n;jb6twj_zKnR^Q)^3C^&pak&V6dM5Y^O%hj!MAC^}wd>W=vrbkjU;OxJAlx*;fuD%nm+-E^>=Z?oY0KvejFquVJ8W+)hp&lFH?~#i+9r-rsKkiCdD`&}_3uba)^5JrKG*D(>JMlK%WC^MZer(A20zc7H+XN8x<;TPbratZ@5yh>RnrlVl)#~WG&MKoz9TRD7h%+ni$txTsPg2J+tT>P#7IK$v55^_e3bk!K^YGsZ>`JvN#nvQHgfN9ZLp)*JKW5^N|&&c;O@4j{LSyJNhR>ff_*_lF2m|yVO$S*^<Nq(N_iBEK>FwlE*w+i*dW%#s}(oCSx&*6sp^X(l)xVAL#0T9)M@h_ZyVWtbh&(TEBU8LXTy!R(T&Se)_Q`Ue6AZm9MWUABoOC$RuB@<$cJMTd69ubJ}A9Cv1CYf5<`MyDo&$g2p|2JP}?sumqAu3iV;L~EPDa|gw8f?b`rOVD$O%E7iAU=;x>m5L?Dna@ge!H?g9$w72xlaFYh&OzC%gZ4u{4NB7%;Bvt$nfVTVeHNGX=!<ZnvQy7<VRR9|&M8sydb1go7SPG-LluV0yS>AYQ6fl`owmj|7&tmS(&K!c%D*=`{~=YYeIgRlA$P(dJ*1i-`z9ff+1>_oCxWv5f#*;8rc)8O@&%h_}gz#N3Td#FQN)SMU$a|otEGAHLBv;%ybTr#~iNZc`B$I=|fiRz!Zx<CT!osr!w19m^z>Cc%p#}%EqT!iQl0n8kt{Ndomd++B~4TrI;h9Lp$4R%wi#Wmx2Otl%pITkR~!ybgF!AyWl)nLJ)-irG2Zrmvq25u|@BJ;$@5&Do2X{9h<5*LS51#hfT)-h`(Y|S@>O9@P%ocz^~UP;5yyB$%YcysbpRq^-G2Bn<5!#-1yx+VtEB6q|oU8dd!az=#&^{K1hW40Pfbmr#cl{f0A4Jfh7$PgSGTEsx@d3@gNa1INI$jV|@oD~pV2r3Ox+Hw_VEZ$TTq=^0FXS`gMm}VjlMKZPVzYV1!LH1LJy$RtPE^KXdQ-qQNjG0Q%%a)y{@w-oZ+O{-VXL$j<lUjS`-GMhvHzb`;d(G*i7VxVawSMz2t|N9~{pK;&kJWq>8Va(iIlx-C>}CSsvIv95CQ&L0>Km2u$gcl{Fg!2|B2~7K?{x{g=k}|E*VLgrfF4!~o9Wych}B*MHD6QmEzKE`;3Y_9;y=X)H{D71W$;rxotv2o*&DYi>^)mlHD!*aAS)k{5O|T?s;A{bUi+uFB}Hyl<f^CoLk!4xdMz5nEt$Ac1#E0%?D?!q<x7n1u#)p(7Z&N(4v*~!ybcxAqFWsr-jr*|gD!N*m5W4FoQ^w!{B>HnlAOkPrPr6Oc|8>Fo_J(Aw;X&{c$wdbR};|tiX43tn8Y}n2bp@tDs}oCA9cU_-QChemrHs4*&J-OiJ*9UhANj+aWnU3Y;)RUeBdxEd|VW06K1QrkbDze6==%&f&4)%v}Ws2iLGY@dMQDc8=<7xQf#Zk&Ij7Jkq>>B4*9{CaSe>SsLo&wtOTLR)zpzbFlulZ-@Kcnut6~5NdFVV0s1<82R_<qd<wuI+|s8sLjUxrlwA1>G7<!n93HHFmZ_#i#v<23=$mdbfx@Qz&sl(p3HT4qEvLl=lAED7BP4%cD?<=hy{!@Sok6ztH#&l5QZ7e-0CvE)4`ha?EO{LxciG&}yg<qAtqgX_%eZEirIGM}4EN;{K33|v$oSZ!DRexribKaLRup_nc7aA1vsW2<kX^o{;g=$>8tz&=Bgdf0zKGM4DrIS*D}c3wl*aWMvVWiKRaKxfsnjtfmh&5Lg&6(g5V#3+2z=H~*-T({Oh)2YN*BA~wke)S!9Wkx@0pks6=kZs&a#>Zf@KcN?zlX;v2<2&oUaVZB?eegu@eAPTw?E2Ukm>20t))riIOeFCkGl>Oi47X7qw`MYj*+FalWpYG^>KrtaUObiwTeH7BU_u7C69Z(Qs`=PWWQFtK4S%HIsqEo<;+IMXi%3{`*Zgh9uk!mO)M0FS|U=#vynF%h()jV)X^g?+FYZ7YN+TGWt#HuW)mL*CEtz(;iiggV)Il?-lgd=8JqIv`3)U@G2P}OmNKYVa(8L-=o$E?nE$+#MN5=YR~N@-bj0Osb_m}$<pD=-rzc^_JS1zk~ot(?d|IKV<*k~K0JHVjj#6J0nuw%#_4)J?R<#v33uhZOEpVbvdX(~!&=5SGav#m8~tCmJeW0iAiw#L3UPH3-}4C?tY0vltd}uL?m5J>aw)Q)U4sxiAEv=YHUTR|r-CQ*UhDtSW!6i|UvFU*v0YprTfCS(J%DsSRLOi-InpXl`JtYpI6FOEVAoTCp)$R^>RPCoXlu*?zlrCIKyT`9=j*cWWt^@%KJs^GcB;+w`kLbjyOkFRa+wgiAoXit)n=9=xotWGREoga>ct%I8lS#^1Sd_^rKeIK?&2-%1j!Ue-jF)zC8{`$y0Z9!7+W;;O{SjO4OA{YB4SRai})u^$XH^rF)#RDIZHPBSPfoE-cWgTBpl*%N9mGG1%`Um#rY9AeJhI__Bd)#MO-Mi0|i~P@vXY=v}7;r34lH;A7h;DHMd&ebi?^~6D{SU#y|()C&F>1xUliny~6rNy)OCt0{G$h{oMF;cZ{FEt2wwbk$Z0JaR_2y5c`oybr4g+<EfJ5n!H&>uPrlr8^(kN;ySRxG?h#?1%q!|#=gw+wFN48`;3dcXIH?{JB1p-9NqUXfFASE@qT1FTZMV{G<2-^#xb5Tr?PV24XPT^!LUdOd%w0QL1s8T)FJU4#Tt~U_0Vj~{2GDv30k2Va5@kac#Y=`>>|!5#7p`5)Rycf?97Kyi$u2^6q3)p&L?ql|1jFOI^P^Njgj`9a<gtmXYW{YA<&|xZ?4!}um_P8;rZPHN#;3k4K=fquZ#MP%{t6#rZ^otK1ae-|H6ekIJO@-49uqey-8xhtVJXg+Gk0NUkLuAFXUx*;Rn^H{e;bU9G6KPDM^)fpWeV49c3kGEtV}p!{$CT566R8X%ByBkr`Yne#*sVL=DRSi6$WMnmI>O3aG8I&h3Q=!PwfO%+%K<jb_j|hzQlUrPGV$jPi>HXD}uJ>nAL6RNFIHh=6BXf<6AgLD{eKq(T5MIK*AVb=Oa1mX_lSnWk7n4+~N#s>MnM|L{j!#n?5Tx*Y;c8S>SV4010cD<qu1Eg@(Fti$Mj#RApa^q^K0Vj5wg9B*{_QWeUn>k;g?o$fGM(1potKe_SrxF(;r5bNrVFB9k^<U>yc>zh#Z?|&{iNHC#RNyY3K{1jxMZ{yRcOAyagm;UWPPlN3n=lMz%BPbXBBC!vwmPBTSE^zk<UjMW155Y=k9!&XN#g^yLabKzCFKk{`R4tjdT<-SyVw{Pli7@t{i!tH&i=D>{s>DVO@PC{Rk-v)WUPKa3(o;D)6^{E{T&W4=Q@Q<0gDxVp??u%lwzPQ$hI&kCRuvj_5e>!syaAjUB)tzkTtF*qM@y`L`j*n51(C3W|34R#is=QnZlgFeDC<aeG-@Obm-31Sbro<k21PTsrVmcZt%*uYke@lvNMfr7C6seQcFl@zT9z7H5hVF`La)BDDI=pWx0w|kO}dGj;*agV`_}Ka74ol6-KIU6NHr$(RSQI;pE=vsX~Hc(O-!IFtTU7hO*SC6wB)2=AEB#s6U6k50Ev~YvXJYcG$Fr|QYXs#1I30Sw3wX=WPMzUaG`gHrSRG9SRKwGH*h9|$}x$9QI<f+lr7w7E)Jshja=2BpaArv4LC*!8iH0dgE7kT%&)vHMO2TUljF5pgilb($HK^XE0J|`k6^;R+&G+jszr`-PyB``iSo`pcf%bpifXFH<ipvlrqcdA&xjlWPkYwf245b$_GhX*VSUui6mkp~$hlq**sCH_IV@Rhk`}XjtsuiBfL|IS07f{dgxA@tBrYAm$`Uw3hmTM889U~JpOAm6K9fmsey=N6yjc0>8%B)XQt-EtJ6zZr0gp#;kBeWJIfNCf`c9jVGj-%c!p3&Lp>E(SApW_w+PJq#16I5Fo5KTaUTM)gsIaw8>=YvBxQdtqg~S}4HI(8%@*~vO>pinS=Y9JHEWP#aog}RAI;DA0KAJ`tz*{97X1WbTWbN`CA?_+-Il2xrdcSV0Q*ELfA)iUe^L6)<=RE^&KX40EPdZ!h;}30;j-Ry{<g#NUw|YLeR`g&JC(xgQwrCQ0f-x>*kAleLEOuNXnRQFjKCVqY>Ov9=p<OaK-lv3DEzOc$!py+5OYY5Oolu#6=|8m6EucF8^YIW2_|K(nQ<->?02P&7^1-#G`iHj->Nn@LQ@=Z#scUIg&{-vXkwU|8;I0fQnwuuG*fAh~cHK!0-zif)gGo&|3(O>L={g#%{_{epk|GjGGMp;&rZedJK=}K%T)yB4Y)}G{+g{HZbD337IXW6A+D8i@DiS0T`me`b;UcT5(oQNHo$>Kp1HK+_-9P-!jP>%BwfX{Afj?6Lpp*z|?kHjM!R^*_dJ0wIl*Nxs^lg!nr(Ud-NL+*g+`C=MlU2bf7`FZooMQ}Y7pzdn9&7tw%-jz9=_Lwcdk8vjK2wpO4qTB9MWeXSGI$a=rVD2le52{rLmo*xJ4*c*6_A<a>Q;6?R=X=YII{&1v%Iak2UV)SltD5SfIe9uoo@F2qXAiO6&8K(*VL5p3i?DPz(p&BkI`UR=*Y<#ysgGOHt6d(doW*9nhVXLRp6heasksIJ%dsvlptHEb6VI*p(p&(r}gvvwJ|6&S&a_lY3%(@TeBc0kPDY~|Edknzi{k_pJIgmrwy&V=aPS{jGuN-<)tpOQlJ*F5>td7{_c4}h~Vxb!5<bJh*opZ<`d-6nK39cYcyl!+I;%(cBae+7s~LY3Vr)uiZPC8Sn*!M-Tc(1p(;b_p<$=JfNZ38-PM{ke)NM%Gw}%`PA8%q5*bkOA;!DVp=Ky_qPl-ztwXT@TAXvm3b#`e&{%Tu7o!3xYlB;$6pdwG2P#}r45kj{OZG1ll9TUWLL#o(*Tc*En+&UAhU2Qq*dM8FjZU034-WEt=;)I<?rC``J~5+IG4#I!iNB(bhO$}nwU*wVk2}wr;lbyhkHUQG@!j>KFMk~hW7fA2PEAPR{vYDgsQqj!4h!Io1VFN#LHD!~o&|IZdHf`(*HzXIHO2uMJXx0<H>`ePecpcY5h>v>4?TO)3go|YJ+r6(eO_wv^KXng)?iHil<T=ow!1<x*d(KBic(!j$XCfi)ZCP?KiZGP%g)8Xq1%RNG{NvaDeIq9Vv-J%!=lz=ZGeT}^GCgx5nW~Of{rYmF;z|~zVaR+BYyqEoQvr|O$t*Z(ZTtSEx*hAZKcexCB8t9cj(j11cH8!JyEsM^LZmQ#N>oGj@>>5$uV67D!-*!3Ke5{dMlJh)oz!TUPKUyC2qw-KNw=M0f{4g8p_%xVWKXPE7J=%4~iS$!z@gWD_*bl^WG6GLQ<aA;qxyC_r;O!=6O%D;g{QZADyWVzse!rgSY%D9FrFAWZx?jeGkB4SGE4NXpC@E(?e_!vhn`MWvtQFHS5oS(0JFs@lN3aFfPQp{&A)A3n%c`WDoMum`Fn<iqtnd?g0v{gaO$|fUdg%h9;;&*Errs+Yw~U>lQ#~4VAQh*U1&g#~#Zd*BZf;dCNP~R1+R!mN&GHfo^N49p9QiCy5shhLv9~9S@hE^FT^joVu8(x(K7TjrWB*q6cvy&v}0PA-o)|yLG@LuC4Bj<CX%0L+7_5Y*WI(L4?lP)heKMBz6YSHzB}yhxci$EzkP1i;MaEOFa|-g~bej2xSNeH5a0ja1l`^)*k$Cn=o{>dRGO(#tamF<}tXggT%@!gudtWfvDIGNIK!R!?CcyFf$?+-bREk1u+C?XtUOI=SVc1m%CDC0q+YcHKPXrKx2Z=wkUeXw_D0_dQ$ff1up1}O>WQzf)&8Da4CHWsU(`4fHZtEqEW@4c>b2>V!Ip--~a<WpXpMfZ{R{;Ja==E4)#%7w46dR)Ei;g%ssZya%q0F2w*QHoXV;J0+koJWDW%G6y<Vq2I+#+sd;Nr9f~(l^Z_|@9shT2gKR5eoCKhR$=C#pgLE3aeg&b|qN9{Ru;0CB?KpSo2<StYY07YMk81#I0w*&9SO`4QC(1by4C19;R`$O$=EF=Eiof%H2flxJ=g6tD<(0I!<ruSSDhllLxi~~%G!pq#5@i0=Kf3k)-REkW9m5|=f*vR|k+jnI4qk1|l3Bbj;>%)Na=BIHz<QrYaU^I1K>1I@(+v|Z9MM2e#i59cy@5m#yR$*`AY0;!O#LP<mu|-zA#ahPW@z+HYt0a-WK(@jshQmKsut8eZ${7|z!kOd-FIfJ(%Zin4lz^Ad<P}7VH;w^GZF$ygE1G4s(O&3O<jkKoS=39?mMG`i>q~<>K5@N(LO3xd}_R@6URhg4`~${nD}^KW$A9*PuKYlS_i!3F+`*|b81S{!J+o0%Swy^R#4;5&SshwAsG?<iqYhGD5C6d7@5-VyJ4EKRq(wSFIg~PO0~V?b{1_GoKD4IU~&M!vVkTbx}lWHuSPT<^VrYLbDrYzyy;=fn*Zv*ZKH#S{V};-d<Ealg&pMaxJ!%kXp<}}bzXnHV(2E4cngy+O+;(GpQ}yzfj3ziD3cCd+<1R9P_M6=uKb+}!ryPzXi$IL_Y;COh6nwC7JfMvoC*jD%c<#Z7p;uJ6@)3I2#QrkgmH>cCnrDzlUp|SAM1aRb}PLRcVOl;yu6$?A^triJNCnFe2;|AIFWg1U=0UrTI5hxxvxBt-ld*TK>b%Kqy3ryFqbK3647wUaX!8FhX^v~GbITQ97@H1TIqn9qde!nTFBk^;IXEAn%QUQ9U8R>ieamb!5i`d*dj}_5L%!?W$*~E$+(Ag#3R(*#=sMf2Og5av=qTDQSFSF_-lRh4#g!ho7}?gBy!1~_@@;WN9?qc`lp>i%;Y>aRu(%%HL~X;ooa4gJy>E2)nAVZTwgASAwvA-|C)JCdJ{xM$Q!H3y&4FT!ZGt;DAF@58BS(6^K?3tQ%q<|qG>ORMprV9k1g<PwY37zM+EM1L|!?*fLJ1scy`gqQiZ{HXLsN8y#*wGil&LaqAYVqw_*b+w)u$yX31mTKQhL`UafT9*wjnx?2h27L%+(xkBo966vG;x!`=iJh#6}lg9AGR55IbdpW^=RJMjzG210{`L}Kf?xq|M*VmJ#AG*l8aK<=L`tEmo(FGJwW>Q`fRBgm|1nQz#~+QWbLl9x|A!usVA*2lv(Fouvga)<Jp|MXTv!-RgZ61B)2$-yX0?JC^aN+=40Qa3?Vl`k!LSFNVK?tiRrOwXxPVNuP^K$V^jiYy=s*gc%;L{Csc@Hy5O4?IBuuqQm43?j<ZHfrq={L?X{|M>u}sj8~3K>1oUIRo#*lSnhL7-Oa2u;b-pE-$1XWRnqumY7i7URO8v7-cuqPFMLByy15HbpD_-1;b_#;KsXytU9XfZX;~M>BN1)hn!R5xJ=n&`n_T>w~!ZpVT&#&q9|G#-7tN@1H?&2cC$1eN|0C_m5OITF<>5%qR+2vRz%LmY&H}F@7H{Nh%h=ln<4$jh`fM;nkYgvoV%Elj(n2_J_L4jCR1fR)>MyB&-oZpsP9xK6aZk~nRoSBU|5BQQCjb%B9aMXpxDjIw`<!mMx?Za+}R*q2}<hngf5T&@A`okykoE*Y!yM{hyS81=&n^3ed!<ogno8%a^U4}xwq_abLNR?h`2k{(ascR_Nu}dSsN!Joguo0Pgf@*C8HCO2ul1#g!*KJ19UIO(b_vbDI`zrk^Uuv>+eQSM958dP$lvA`MZO{Pww?M-Gda7M&bIk@OKzNc4--Zqrpiu0x{)sOw#N)r2MFk?2`w_UdeveU~3X1x7tGs>FUB_bdOGP=eu51hUn!aFJplNJeh#eAhAyy6^&0G%oI(hEGSg4eG`l-5+>n_t!xkh5H>R2)+Ajhiax3B^n9I*!~<pKa_vAK5tCQrJIpb7Be*m5`IFkXN;0!`Cx%e$TQlITr!=F@Vrq{9D&pcOJfyE+E-<+7(!9cNwnZeG?K!b*v92u2MkvaG3FWH=XtGvpEDNVaocVJcmtC2t8c5+~<baSE=LD1BKyeu@+o{9bw>WJDSL+KOK<9WxA{zbfrumsn*%K_`N>;`&Jem|R7QVFPGhb2wOLcRJS|hC3gpEDBg%X7oe>557><6!8?pY!<eHotKCy>_`#D^Sw2q=e&!>B|!vZhDF2HDW?{0$B9_iQ#APC-tCko)RYo;vY~Ke|+Vk)SY*(jyK7fi;qq)9nT>n4{W)y2hvjEmrQGVVzkH2@VE6(>W3C6Ea~iFcCMG0Frng_GK3%u7hyEE~~Ys=4pX{8rS6+6cX@N3a9z2Jv>qIaxgN%Z&mTS-qK108JymShBadh7D_9Awa^~1FLP^`zV&m!RJh&zF&#>A0y{KZUNP2~+8dgIcuZjWaRwcM7t{NWzhB}rU!d(mf1a`Eo0;a0BJYmZ!AbV!ES`z0@h;2(fiFe=x)YYSWJS*X0C3D}IiaCQvU%s^(vz&JTQAdHJ8#8z=!Ix$hsMoe9!JO@du2xzPmcs{l(!Tz;ez4&K4(hc1pdi_jaiU!i6`mynoek$-T{N~EsS~lS+UQ-uaRzj@$_^JhLM{IuUXE3j4C_*8P~$zhdY>~rq&!Y+;Gi)?OQu%+8m*6(2vRe@BQ0>NR!%kByRs<FV9QR_Ks(U>Y@r9>}#`AN%ZM+)X|+QlI-oF)rXLxs-d(<yxEUc)b&>|?jjdZD&$rbN#?*MmW9{Vnrm6Q&zsjADmC*K_Q-hwKMzL%GlnlGwp2No^;q$rd8PXPlb_z^%OmUb!ve()GZwUjF)~82vK>?~VC0<G{IHOY>#7qRGE#*H)G5_xn56MmMw?|Bft=aXgDt=}W%A<8WuuZpXuI0xA_&iCK^CdDp|^YLK)%FI1!5>oR3jz35+JdDP_j{UgU|h{1j`Ndg6O55!f-UgQ3wb6$w)w5EJMnQ-Nk28c5p)<@eq&eHfs`ReKyJnWEm_#>`Q1Rhjoiad)hxhM7dpMH$YJ7%f{^@aT1HWS1q;82^uL7D3Vm*7l87{g?;d=4eg8)b4p;CNHSiOjXqIm0ro>t*9Sz#;I^N8&8Z>1+5zNH1q>$y<Aw<3c4EhZtpYm&$0ag!$>UlvAnD|oGc*$=ENyhi^<=K-q`_Je);hG^jMFR2LFz$M_8f7UX_G%t49o7EGGb;5Y6K)I6-#5|OqEY1Bb7-gxyG-*EHV_7Yc?|lJg=iwiiL;mjK_aUr;t@J4#ZFQ71)^+$RJUr78_as$XNC}u=Rbs*_)2Tm%))}LG(SQfSACy{f=q+tdQU*jHn@gcKXdF9vfQn<R8PkF(I)-5|OdGWv}fXl7vm32Z|9S$w1c3kRN?;Y!&Y#;!25BU`B?U5K0{k3TtA}gOkBznn>NySunWcJ}pWDrwLz*E)k2;Pr$W>a^{@rMn|F72!hSdkm6Cmnsa;0z>7b3*P^+*?UjCQ+q5iu0Wb>wS9D`N)3lPdN%rDT@pHYv;wX0l1SPN0Ce}7`#-N0Pn9z(A^n}0Z2WHNGoY?$91#*k1FA{Ecwcd)-PSpnsbmnN-hBi<$v%Sch58vhSP~lLgDr+2nk@KJ>^d{MO4*hhBNw|X$YN&`+d#hgU`GqrUYprNFrt2amyVNj#<J(&sR&EFn`El^C$fFT4wgz#cTZ2S5pBQ3cfTCJ#xj$bZK*-pn7a9zujV&W@?Hc`1z7`~*gKI_155qssSh!MZWyDIq#qj$Ssq|T-^pL54!?dXNFPy2jlvTr=Z8bxSE)Sm!pj)n2x8R7$e^eQ81s;;|G~mD~3E+P};1_NPsn?t;w!Oy(p_bQ!)&G^+)j%QJFKrMD3~h$h@z4s7c_f4e{F&T_(-dVuF#-1Y{X(=f+ygkmy8{O%(4*AgTV4vXD#66cLF9ztONEJjI1QHeK552{Ve?{1#h2dZ(`rlltA|&Mz35NVXtrD>ld8iYNOQJMdoARpQW5S~6?#>lrO<SXu+-31tY5YluRp`Je?ei7mCXgxH|Gj0Fg-Gvb)G)CX$x841U=D`wRL|>I#ME&4Sz6LQzn}cb=kR3AYuC8`!mQxS5QYZz$q+lhoRd$y~wZ5J#x64l_`7m3;(p6f?#e+>fKY^Jo}M2MWl3;(U4Gs)kuh-9ww<4!3N(1R$n>)s9{cU(w}VzFRTtcf)DI{1!_;eG`G<2Gb<=X4G62Btunl_dF%nGTm}$39e+~M)Br5+^@k=5=E$7CW6|4&VsMp$9lvvxB|pcVy#)-kQ*6oy9Zkl6=v})MR^gJE^o<xF3@~>bPZ?q~%Vo61uF!j!w0uR>ssO!`1DpXTpApdBq|~n6)-^=Ebm<Gk$8;eg_|C;0Y_>!+8jTczd5R<0=8f?dCoWZ<3XhB2)MKZ;U=EYwPB9Um>x%;OY8Yy~U4;vz*uJy96tVwR)GVw&zvd7F4(Nkd6!aF%Q#(s(>bUWlDl-ubf>jg@V{E)rik}l=y`cL%u7Oo(B*Z8Ygug-S)87wv-PZ2#SNnP}3oXu$!bHeD9C3K>BhGVfA?0Nd^XUi|wPK{)Dx`~0@1Aos2(W$M97p2oyyAHp)`3Ao`b!6~=wlecQid*U#DJ5UY`4unZ6zyP(!p2Zasoj*#c9$_0JT@-ygM+@awaWY?wV4Gobq3;;a)TQ$PB<_j<(5^Kvv=C&6TePUOic8X`{QPnam|?E#Mr!OWN7>&zfm1Ze09qQ}G`nP@#rTie&y*I8M9wPM5!hdIoL=n|JfB;EyyN(T5+7ec6OtaUm@Gr{m_Vgk2qoIkMhZvceb01_%N(_?6+tii#a&K&*sC-C-42SMH-X7(dkv`iakJwGCnOer|&rNPROwSvUr)z7PmwPBfsvGh7K2E>n7e!lj5TziTjNuW9QISmSp}nLKCh4$BkJ`@wCNU<%U-GA$+AMo&nI&hFlz6S-p80g!CjFa9PQ_UGBrc`RwU=Jie8JO;iM%4V;^Bg-EM;hP^ALUQ<g`h)(OVYX8gj5(1oi1#rN2lBVGVVRJ6mH18DGf`ppQ)|R^jax<3oM}&_xp$*llTb2x54W6E5@ottA29$~E*~8RnrtakmVjp)vYgz*R=KarYtf4w3_b>g$Ta5W_eSk9H8&g^GdT^eI)&~t6T)6M^pqBz*4vG(uQaXC2q9JHERh40P$*u*HQ!CNW47Lpy}rxNrRRijR;X+Pn0RdJTcTX+U#hNm*YttSR9$?&pfK8b6w;W%6mwSr<;y_&_Xq|P-dRD<xQ5m4Mrlt$<KnPBbV{#&$hf%^XA#w5W<p|x+|&q#ZTBWBa`8kFy}(X|nBcQPn>f(c1CZs(o^T7=20<8@HoRF}h!aqx-kxU{8pOsk3u@M<GKPa7!UBT72I3Xga+ITMzcE(84N!uLdZ@4$WJJ{SiQ5WoE=qSkdJAs4^a?|#sNRDjpX;|l3`!L~L2(Tvm2^z=g)i<~oENqasE~R!O}0Y^dwsYW<P)JXx%^Ac#9Q%hR)B>HqC@?M7|W?O2sf^3t~)-$!SF!&z*&T*5FUw>KgguiS{^t2q)3a5exLrd&$$g>7u!qJ@U00_L`=COjLsKg_@MP%dJ{b@TCX=#$Zi1-4*<*tM3A*I0CrE=YwBNkLV$=uhesC#5@V%v>}PA8#APPgJfT^3h1qAtJI~Khv^S4D!Jj|-&G`5$J$zDOm1?ny*eZ+R>I>?9oyFVh9k3%hLXScLfdjt+NN~5N<!@#7LP_D+=SQpSI@t{vhl!8qF-jzCV6xlR2bmxn=%pL^9QcF{fY?C0yL_iMzj@-*utrJ?1gLCZ^<FZP1yU46<K5uVVZ%8F)e(+>ZtU_~aoL1+467O7t-D6d(fLS;I<2|`w1r{XRl~{BpNCX0<p)V*uCGMSKT;u#OuE_v*miQv(7Sf%|IR{DNic($9JC-Thf3KTP_!U?F}leIF45s-lwh3oE$ASyzgW|zqa9lxhMW?KON)H`*5(Xx(f5Zr&B4ZfjwhqU<_OX!e}W-PrQO8am?K0m1;kG(tS|yPfaSwYfaUMa1ZRvon&;s4{gDC$@4del1{l1`6Jk-y0V4o>--M0Xgc%#9LOB5pP@=SSiJ|e?JChfAIyBi>D7x_+&Q~c1u_#n2=I>-_UmEbTnzEr)NuA`_3*T+Bd*>HNJkJe9C-p9w@v&<NUngwM!x}W<F5jGnw1{5hpesg)n;GGPnhYFA?cq_e#1&$h)_-#9A|W0}{M<mcGEPnBP8#D8<%i8C23GP~<me1*Vqu&+Xt-w(yox~ZzuGa3;D};sJ^l?DP-{xJ(Z$02dBvJ`^QtL-7vOWlq1H*HUY8A={B9cn7m=|>XK?1KfcRS{z|x0M4g`H6F%z7pE0|kvZc`!u!w^WtuFLE0xemg!F6kb5G#hk%S6evhYIsJ2`KoCf+!Q(F*_buX8og~qy*1|Y8Ml9iZS~^-6tysmLQFN)4f-q_T*t%RgUfqz)HEQTc4ZaU)|Q^*`a|lu$(A4puoK+gJF2l6ky06iH>V$yOy=;0!uc;?<)$XTcaOP)mP_7aR#7AGluQPLLXr>O&#W+Oc~m%OtwLC_tc4tp;>vz-d!X3D>CgC<5c^R~;3H>!ETjxY4HR$qkIef8^pr@_{9~oA>@%Qvv^T7#JLPn9GkvIKVoVW5SHJ)IRL-8tD^}gevk6q&{x-9j<uwz$j<PiUfdbzxQ&7@HtBty7mCIFixVP$Y%tYTY<{vBPw!2-`b;Cmvcasd``~@G*-7Te}ujB(h7V4a$0kz3=*uWzKMdBVOT3J_flROpcTx-Qs<I0n<&mx^O^wxwS1^4!FTaw}?dI$M0qxNMxUy(Kvyh11&ngY&xkGWkohNGzM$Z0XMUUgs8=2oQzxPdDv5jYgnN@*c%32>j8>pc>|)&a1+X1hhu9h*lx=#O#$9?~zBAxU%rf(7rA5<qaJVM;Xz>I-?5*7)W45k-HG!8t%xEYfKB&-gRDx+K$jL*3mvQ=xGQa_k$tkf-mV<!^@lXu7%}a!xMx0^FOb=!CT>`6u3v+mo{-@@D|m@4xQoON3B|iq(dPZ?vj7SlMl!7|A}?4e?Xl3V(>(%v!BF=)mS#x>W=%z*0`YVDND#`AXz~aSd+GUvrAsvXyZCq$uXB!vBk41-v#eUnUXW(-&8D06ee&nFavBoiv`1fv!1KI9$2iYyMX!TFK1}AK?^Ml<4;-x4Vq!3k8TO)&mBwnxDoD{ck`zQN>==?b}+Mu__WAgI7J#@dA-sR8gk5Fj3~6Z3H<l+D6Y`f+9*C6_UI3ZpaA&RD(C&C=evs2S`W{2(KIuqre^K3@PW#N!G3#8q*RfI_gM-2cTrRLxj*{g5xpHiKzh+T8$(4qD*z{y^Q%~NGLElM_t6oL)c6OG!(dUpzFFY*r!#HQ#VOGAtTVSd#~tnOz8@>feT5iEh$C$aOk0VmOC@Sp$r{p(Iq0xp1FXz&{SJmvRZaZTTtQv|9Q2^3wBehYpexA+1)p}>>!buL^C-|nc0vg<+$@Q`Yo9eo07Fn_f4lCTCH00WS@>UXrPPqi@Kyry1&SQRPjnDxhMT{vn`Uj^e&tw7lZGgsqn3s-apZeP#g5tALEGOVc^nI2<|fO0Ur(j>p`Qa4>CF7;qQ@K`*Fs?AgL1BPVt6`A93`$xfN(c$wN!1MKEb2409E6se{ib%XLb88f9s6{9J7q_vV)Ci=_8&8-qqp1iJ>*Mth9q^VF##evGl%Am0lwwT1qOWTUS?wr1|BkRS?SVH)1STx`<ju}NNCHvh2(eNc6ETZF|5t$JV|9ovf&&Hsxyi3U^9o7gqyyT{>?uHf6MlxV7uoL#5_C(&MZ{E_W4W=1-Dn_?gU5ePS{xvHn>;Ns62c+R2l0xw}{H;daC%9P%c$f$N?T8{UofyF`liRx87>A=5VpH0mU0_1J=H5|#(fwI$}fTwAr^c$I(<s0cY$^wN&{B6B+DvHW<j|ea4<tQUvMFw3r+Ggbpy0?QgMygO>3>R&))&KYuRq~6cP2gnR2~ViDFJM5EbO~Jq8XKXa(|8cGsX)L=Al#ab!<`^(BGZkjN7|7&rbvpKI(iP4mHuQTkEhv4i2#}gI%InU-1bqtSvqypoKrO25N3dJk>Q4$Dp;H5#aIkS@hb%=%7eQriT(I71icFenvR<bcoL)(%QB~J_TU=;5D_g@LkFE-hT<V~|1PG<TR8^EZscdvV@WI0<*o#~v2U3z<uZ%RzUd=C$ES}KLaHp^=g2Cp+k+eu3T*-cFP{QV*w%Fv#d?v?bFu9>m0W1ZVmu3sDwWX2wP?0GV5fP)3X4h>X`W#+Wz2#YE}z)a(7Oph=C}&TS$Ax!ITz*QZ|%i(o)tdyS;v4MM!9BSCL7D?J6r_DTHPbDgY3~>AN1>h+bp7mO#sE4ry>~>S@6*dBtaMdhK5DbO?wUi&$ul3OoPg2=9XN9K6~uFv+IG_osCB!UYtq!ugim}HInct9E|W(3PW^{0xw4$RKz=gx$o$KyfKYz`EC0o*O9oXgvS;YiU}9k1f5z2nHH?6-&D>4zY>KDN~a>{^fN%QIYd}qiD=gdtoB@fDZf%XrzYrp3-5&-vk?e!2#L7Oe-U~=F6O|Yc0Jf6o?(GfBUp79FfkhA!*w(Ddod*EF43Afym}nx#+hBmx_G#P4II6W9KBO?(T*$?PHq0)hBmg)SZZ(MJX0UFP=&yE>HfU#{sshL$2POVpPE4{YB|N+tL?5+Gei<wd-Wh3V#b90MKui)W=MwSrgbD5T<5%0D=x^Ph<_bv?#mz9zt@}o^V}^{k5Q8I4W(x>);kuumh~7-NOWP^+<n2wKY{8Cpg`BJbyW0C<|`T|qb+>Q_6<T@g9M_G!|GZo!BiL6zhKFXXzIFlk_a>w0SW-$C!Y@3yAaYwdjqJTgUE0|?~#3=YjNo72_hj3N*zLb8b~Akgl!CR9=!>uGzO5A`B)=;6dp#-U;92f-j&y0FUPbrP0~0VH8NxF>b?I3kJQaquOU{lK1BBeh9CN8r>uZTnDR_dYmxyssDxf%NG|_IBT@9B{N<!f96hU;=5SWk4>e%6_9S1$ND7mU(oP&vT_}U9S_ejBA|wWX1-SFsEMRTni&jnZ-A%ND#Lz8$J*k=RlL(BjgAfCbh11{^20kU}+8c~mO^trSvzzR%RRI#$))z*>n<9h-3AU99_E(*@=0&;YF#saa0LdvSi9e@=I^a&O!ZWTAfPxfcZq!0b4@K}4fRIQlgl~2^SSVlEYp!=y0z>OsTNn<@1*{3&6>!L8JPAvZA0rsUu>^>l&E~*l;_=Bxx!^q*K{Mu}?6l1vK_e=>n^{!C*cm<gU7mgaEpyId>9SDzITVQ{j9!ms*{sOsBF8oBrJTr?UVGSEP9k&`BwL5dwY?DF5OE1F^$iR}`#U*$4QMVm!8DMghnTIzi=GJr<M2@610JQiX1BQk%W4PLqBkZbYs8&C%BEB(VoD+VB*B)Qt&M9ru;)@T+sZRjDnld%ID)VSj8?(KkaqNi4&N|fck8heN}s!rNP#i%IsfQ^k8b<5|LhkGrUuB?u!Et%To;B8h}4=}FDAB&)i;plB-3%t3|`>ZwKgww9xGZi)`0WxKDtLkV`2(Yq7S^S8#9CA&_9o?sh*`dLITzE;dh}lB7$=A-IbO-#k}$FJ#_+q=$LFPiOM=`o9_-~MKc9z=?Su`D=m*mXz0n1lHf9vT0Qa19_@s);GrKsUAyph5Oj{Mx(xS?kgMH>yqeWmE{+zOwrqzuy)kLOO^Lli#}oV93h=y>Fn|utW07;AicJ^eAIpHpSP~I-T&?OWU4cII#}`@TRtKQPRGW|j1^gMt{vpzE?S*3%Uo9F4L~q+5hUO%Y{EVcc_HPVj{KFFe?FuJ$UwWdDhjX(u<OFgUh_Rm`=7F;pLUV_y4Vobt+ii*;N^}!(`g2~{xN*T%JHsr7;5_dgTd`T>ezY`-ryCz0`;t-TB1pq5WrTJ;PfjI1?e2V`qLYIv2IbY}texo^?z(DGbnzGz+O?yA1Ajmm$^z-qIxGga!U!wR7#60%;)2k1)u>65?d-=p1+?S($BDvbNLJu^uhqZ(gt>fGliNW7zH}X(#nMU5^&-5{Sm;G=SiF^ObzfO|!-?Gj$5!0WG?QR(lnb+_xEUz!E7Q;r{e09y4*tv-DrnSXOjJwYUUTIn7DW|ZBzIAAbklo-gO}5h)OKRxcW5buC$}Ym18_YOE&LOqwj@^&`U_+jID@mC=v{!7v%1BhqdeVLW!0rV(scqz#Le1gX-(q@?iNI%)7?=3(lIeS<ViXT-WuU9@8y!Td-#yG>DMF}NYdAh*;oz!^)k+!;)EnXTSErHfs<@N(t=Ov-FniOVkxuNl-xE~rv$3&+AVue)8HZ;5KeHXf}@V_<}itNg0IFv%qvi7@y!8$vikw=$vsN)ResAqXR9c&olB_~z?fXKLzg8L9m4xyZJ6aV+)AbaZCB>Q_}n4kk^pWU2|i+I_?UHvvB_`UdA|tq0>H^Y)9V!uo-`ua7ANu9`&D_5=8E!-Ewx5+@YO6aVbT5`mgahnqZm2?<|~X@1F-A-q5vhyqz3ZEjl;9qW8uBGlK`)i0Hpyg@6jxVt?X2h8uI&|@m@n~3vZd(MPRukOisoJ)W_Dtu%O}+B5hErcte|gnt`={C97{g`o;^`xl;`jRIyKs%4NIATe?wkP20H!?HAnt<nH308S0K@x!L@zwL!)HbB`O&=G<t)!b~$3f=QpoXaP*q*4}sA^J?(=y0HVzi?tx%m|jX?Gav!@K@79d6%Vb`^|OdZUhQrkym0Zc$64JjxpwVF<@Xd;n$HWTRWV6@e`0bx#8LBs`sHJw7?6I3sPa7D-Ew7!QSFyisR^d2>(F0wo;MA_&>zD*<=`YMAZrZd!|AL5cRw;nAkSU@x$E=n0}ZevWLo2L&H<joOGju|(!5VoS!Pf&HkoV{C!&*72&zb4be^cSj(}m9)PnMOx&_z)1Yf<?{sAAiS0@SPTB-2iXOLyk@&NoT5>XLM^&IngeQ42*oy<z0y({^S{v)!^zdVe$&bC=kK^u#W%s~cr39dq`BXVXwRgl^q=Izyt0bkk!NW!Gn7bS*<)_q*w+l;O9#eXqU$`wNp+TcP4vQAeP980J?cZM~qNPL;%_toeT8>3CcllENa8x9X;0a9TQR7~!TL%=499|#j3*r%v7AOq}&n%A@P2(O->@LFvkjt#~ZH*D1qvlTvr`%(DV%)f@HyEmE}HAV(9Zz^j<d$6oD9d0|)5?ImHn&Q}vwS30w4cmiQ)W+MDU@pqt8tT1#nW<IeSruIZ?XV+9k(mF1h12=L9*xU0Ny^&7G-@%a=ij`g)AgS_OMH&KuG2%ZC;>IL9)W&9N|QbB@w)*G7Izgpu-4pN8!Uf*LC3#Tw-Jl`5!DMq(Y~GGXOlM|TbHC{Dg~4?pyZGwWZa2gR9SKwWK$S{Re;}T-PX~wS{tUKdUGj$iJ{^^OQu(r1n;j4{e}1RQ(vOEZ2Z=A&t*uGOajLh;!jziTX-+mkqW>@15C7kM|@p_M8ybo%8(gAseymNXqQd8Xo~Yq9?0NJv$yKMv&iP)Yl6AAp@N;^K`RFBn9K>O@&9pT3SX>8Nv~FpCyb>nzlbFQ<<iAbl?~Y5;4sr0UuLWX_sF@<OzD7`0n%iI(m04;>w@!|V#LiY-(d3e?K>aG2z~j<N`RcC=zA<;wCs=Q@_*N&={Pazja%XSO>anPB-!1I!c3jqz)+*vh3g;%dvRzH+J?|F1TRNUCUn=@^9|X>gbAxwpR^jvbepeyUoZd(yw%b9vq&J~s=_6=RGDE+==Y)zh=*@B_UeA>B|ST7$`Q2}f$wA26Ru^$_+W_$Vu}~sM;S7EdI~iBN$^DS7GuH=;gJ7}_yp5(wb1^^$rp~p6XF><b3g(-MnLFq#6c_~@lT&B6ySIb;U2HZOCdl?^bAnVrSg(VA%&dS!Zu$Lm7#U6=<|#C=7{5rNAjKg`8y)H0a;cXV~g?=NL-ga2J!f|>OVWZ*7A)TR^!Jf1+ee>{tmJ?e6%D5lssp1E=3Oqhv?x_f<WQQ2<U?mr9Q4}>$n0Tj}!X=zWbTn<|J7O*|$dE#sl5h&*hm)M6x^peW~~%z>%L<3LrkL`=KzceDCgr&hh?k7wttN?t;(*AO{qDysuEYdq}bF(G}<BJ)PrG5j>C55y}HBT(DKve0{RL)ZMVv6oD&{H<<uN|A<GCVDB~NONsCNc%}fUfZia6g8wUz?FPBUYX7r@$VC_bQroHz56dfAm^Pf#Ave@Y2QH^3J0*1WpU_T5vOD-$iVlqZjdCISDa?qR4=1UR+28X~F}<Mn$C9*eHejGj7-bsd$^|f&KXPXvZPhr_{o>e1b2VTJybRhB`cUFzT|(5&1;C^9zl5)-T#lEn<*Zt0uFf(`39z(+9=|IcxFKxslv|;Uz!M0z1Qh;nn=Vply;_3X838*QBkS8|%gi`Yk18WSww8}><Kj=7fzv;+%e7)(KnX4_EJJeVdhebSo?&quu<_ARU0&3bl9b3<vH%+R_$IGR5<ruh5EFP{C8=Zvaayiol)4WF$fH0qULQ7Yc@PDN)s7F}4fMTTt3zDEAO9Cz$F9-{5jS^iH#|3aHI)##?mYJgXqWyl2JQDD<vw)-4uwj)ov<k=b7Pw*@_+QZ(nn>;7CVaHF~%vQ{)|Kk8g=_My`9)>Z!^6u-@9`WiGt^-V&nNd%54RAD0qHTXRskTW=CHL6NUp<)t8{vI#W(e%JPIingj?9)Ey0TyCHCw_ckI4_y%jEaDhJTEv0Vf7c~7@OJ_q9gU2<da~Q#UU~m}3Ogqes0tzM&l~aQ1QHn(J8V=9&AuVO1YS>hipE4{OEV~4871Nrc8?$e{=1oL@9K(8D0+EpEKfIilC}!lwUTI>9uoHeFAi)ZeF_xuevEL^4u3cLhQ4Uds5D4zZPA&*7MM8+O$Sss)pSz#CeB2XSqn7T8eI(VHa?Db?dS@z4mvnJ&WhjDbe7w>2LWdJiHTFORrbkL~O__EyA#mf;x;DAW2!5dSL*3Y51m!e3O+vk6&d<W(abvAxWXf&dMw@++b8a>nCZwb~>CJ=7@L+Ex-(+6T&J@)q*LRf)0P7LG8Yr$o^0-y5EthA^v`QaASfgLzBhSisJ?#Y`fA!lAIchlV@^gwbFV(;MFEE53104EGJSsLz8t!>fmX8F`5JTHwuE9E=^6|3MqYDhv8s>-e6RH&5nSF)0?6?Z@an%s}W3sG}!M^21J_|{B3JjgsrKXfXXok=Qb6Z(30sT@XW?A8Ovke|^O7IuYQ+C{LXdre`tWBpYUO@m;E)EBgd76+xe$hGXM_F7g!3M<BEACxy5a&x*^nHAW<63u7kznMf8>SOD4h>SpLoD^6O$v}8a`+Dc-mv>cjX~wogaAB)M-b*N_5!7o_*}Yv&2l~ZHeYS5Ulo~Rz3<n1i&r-3)cu&eB;XcL)g{EX5Fh4&^Okz+ej~liGECq-mZKU8Qnpvdt7nS9Q|hv6M={|N^Sx-KMH*t)wb%1+p-`X%Fz=zfDJcudKp+YGy25}tp;SB4t?gACGb-RWIo2~$0GRg#v!LI7Gze6qP+?a2pjDy2wX*-yrOWVQj{u&W2(1<Ed8<a-qpoFICO=5hm6qUl4OG|)k@`WYzNNU++`Yr7fC`$G@`NWW;}ue^w$wevJ0vvXK<lw(A&ZiPL{4YbKR~r6s03&N*RSh1kSvQr;OexD;fq@<bC@q$q@en&b_8IwP5Tpx%TGry1f&oIO76fbM8HmnItP&6bSQ}gBxW8;nlU74G3=21N4VeVf1vt3zF~8(g3LdGr0WDHtA4`@4^T=elawjan?gGL0re}2qChqUT&@Db0+Ry#{y_`$d>C*M8~_3f_-+kS>H=~qpaTwpdLJ3U4ah+I>%a#-00;nSDDT~Y415N70LBs2M8r!_69E{YDyFyyluPKwWl|4F;9){}1n{}yiv&vj8%ZqbLpk7pibHlVnL`i&%7TRA09VyiRc3hcHoWSG41kIZ9Q+U)QYex*c?mKSVT3Z7^kKsJK*B`JmpnX3;N(fPkEEwj%1-5lh>J*#1NuiOXQb|-bL}*f{#_YJKnOjg9^cWP4SEfogx%4(_uiAx64JnUluFm^@2AgicNZ8LlS+RszEh_fgULG>|D$(D_<Fh+ovd#*gc3eleafHiK33Tj(uZ!kIB9&Z>r00XU8FrLgz-K2<m`S@I_h3er|w;x@2)LvdGs5$$N1Ez>leM@bm+2O!|0rgFD<zLob;c!oO1r-IO&WZ-N`B4<XGri<orz8EuGW<`F>LPv>nc;^qsq(6vpYAQm!m7cAQa8O+@3xM7&I80L%n7uo(*tcffyol@_UU%zDi1(FPYYPly?#Ui+|xi!F&g^IFO>6Sey^8PV(hMNttRk7q5bHcZ)sIR}bz7iXu%n+tVfj^GN*7Yi4rjn8IeT`VqE1e2<?>YUyZJ2$chFN`jM#=>Bfpu_X2p7nT03%O=4q3RF^tTHCzBH?|FjmqPpNVJ2}*qV7NR%1Sl@>JEt4lFoBZQE8kld&KQkiNET+cxXs-I_@hr*=#*zD(pC$+|L`iy8v>r;;360=Gd8j>zbQb^-^?(|$0_>40%DlYOj<4Cdc2)W+qafsHr!97+>stGGO*Iu09Fw~ht{3KSGnts+YT1+-aPCb@KRk-FQ-;LTwxHt1UxQ7yJ@+cr|=dahm$l&4}IY$<P`*19&7fz(i^F`WwDkyIzF8qZ@~%QdgUH5w+#*Dl@9r|d7bQ~2J^%pc2+FYBOK*Mls1t+cGSUm@1kN9AZ>n0ZPf7-$m^*uex6+yFw85G%*Z&#-dX`JX!j2ptj&CP-XWRmD|D%_f&{1b!rrwZUAsiq^tYs@<CswHqU-fPq@7CKBa3RpyIrj-F*}g|y|WvhP>TOyGp?;JPpQ`LJ{Clf**j39%FUW0Ic^MfI&EnKmK_1a<arXMDQ;;EU+21$zQj1)XBNS7uQe{gk__b#wpdu-muQ2b&>l#g4OIzMz|5I}5c(nECJ;QKD-klAF<Jxxx&pSoa8R_dEhTX|>TIWUrR*iTL1zHL;-LiHZ_1SXem0y%mP@u&}V0HW(yir<jg$;CpVmCn4;d`$x7FhIy+B1PRb4enRPsJZ17UKB-Y6l8JkmP@njFupL4fiJEjU0yXbP+g*ji=(oAZ@FG$2v<cOo@}8e0wy(t-mx*d0BMRmSL3qM8)*)+2Jk({bRx87ZBZFntjgHz;BOXjlkSbJkR1#xgRA4NIgLo&ZR#K@WbXkiEi;M~ehNYlNWTmMi16quy3?d9F3?gKa-JPrqCQVNptdNVmF;M_k5;>VRc&jX9-Y`#03Y8o%)JtXAO4X9TslEy-wnGM!Ix3ea_FMo_csW80+KI)ZAQF{cvIGhfwwAiIS+zpNWECuCRjSskQoEZ`9o4cRK$is;6&Cy{RSOvw845P)Zbv1u85iqvxn$J3;Z!CU7zTiW5dl>wn6}zjCa9|=I`0hcESU@(kPL$=sdi)=)IN0Bqh8ju7RAz0YlW&J<CB#r6B;<ME<)6U(mb}U5<qX;go@h00R&4Z6Cx43K9@b~@?qvut$fi;>!7L;B(*ktDy3;~4HHsFokZf3AE9sq{%wJfz60>nCh|d20cVo;cZ3jIh?n0*heVB8Z;Dn_5wb>@Lokl40GLLDsTFg<<Cvlj<1B2=2!w4g44X_{h8P8}Y1#-c7vJ1W@GA!CPj|%YjnT%UKcAO3Z5MlX1zCVdFys3A_n>qWl8bc&AqQ-aTluA%f<c^(vlPtXlt8s+;MC9V=mI?~Y{Q@jh9R>7xtuXNY<M{;jnZnRHAbyGwtdFHkaAkch@hbOY{E40FnZt-{$%4%cWxcq_^xR|$1<%lcVyb+<ix&5KYqt{&AA7I($P_zCf(UdmhgKY&gtRvf7oMVOa>WJ=<#4M@7i1T{8%@}I0?ymd@phLvsR2}GA`ll_tYQH-={o%KBThQ!P?vyZ~MBX+)FjzlVpvCwgy6$&K68G+o@jB1ac0<d5^~*`+s@Y{;Lm<*D1}wtg~ZOfUh5VN}Tj4vxe>hV>g@4hSIFpa58)p6M;bPaaD(I&jiO>wWFbAmT9J{xmatl^~iQ|Tt8HFewkI6to?W>{@!e2rahO;XPA<ynTx($=7b`aK<90N<Uk<beTe+@K>sX%3<7~bk&BCqUTwO+AkjE^>p`y*g@fX~)lCs9L{NfC5{Wz%y6@nRw4zCP0^&i09Wa=f;DG`yf)t;Vjs%~R@VST3XKX6ph9o2He=$xdADu71n@;J`TT0pgZbm%#pH5|*()D!OA7^wrozM6FU-bCSU!3phbLk*`@O@HuIOS6pp}R>XlvMhI5jxs1M%n)Q<)pA@%NM#(7uITND}*#mWfgZzt5hhov6<$n8Wk#P#^h>7hbIgoc!Kf(F->yPpp<41M730DAky5Z(((B49^gaCv%0#WX%3A>NSlB%i<dn*v!UZS^bm<0JL^TjG9ONAfV8?X0VnINO|7V>2ooL^kzf!Vp(aQ`_yn0q)?h6s#mb8^VD(U*W0+`AaV<58&)p&Vwi5D~u;JRD+2-+BnP;OmE*;WZmRctb%i?gVO>G!ad^jGgdO#HqapuS@Z^Ol@7{(*2ZbrcqHk4@-nU-Z2PwmvsGDyC)G(^rl(z?Site6snWvbSLA~9jWlLhk%##)LsSe2<s-}@Xsl*mRH()#7Wz^vC1QTjtL2V-;$kCkvCq-(cFV-O3bjr-7I_wvC_&A*)fW^LQk|6ccIbaG=?Mi`b28ANoUGr2vW^Vyg`{^xVMm&v(Dly7N_UCS(To%P3mS<~jfJbc8XN9eLD2Wyl>p$Qw}kBY@r5w~M3j0Q%diZHwwQzW9_1(UggnC<WOqCA^FC(o$kiNq}8YN51fKiUJ<sMbZ_cF5ok?g!_AfjXB>?%Y%QoBz@+RX=NK54k8O$9;L8ItFGK^DcC$#f6+90{|*AkUChzjza!jq!)j!8S9YJd^819)trOIyx?wh%ks<BO7WbNN$-8}KiJ?7X4m}BIw1R4W`d|`ePbutJ>%fUkhRwFe2)w}sG$vM)Oo*}F>CDxhb^mF*u$BBPhqtxXdkr?FP7PLjW#Y^{3h>gw{gK2a)ot^!gg5BJ5B{*;{s2-8rvANL&dV;Wp?<P71}C9EmLF{&u8slHN)|zn@uyGO3f8d2fH*-%_^Q%%%2+HlxZK!1H?l_<&E-;IyG~VXxCyNiBNTb8K{j$6ty8lDv>zj;v8Pny&AH^!00@Ryt7N0(^Nm7tkG0YId+iwQ6Uuzb-iZxh~41u@Q3WO^M&EvR6&(VM7hgZEM{H%6GHvrnu5YvToVNfrjUVRM6uaAnNC#&t+J>DnQEm000000gFpZr91%$b;&3z=%91qRlMf`~2UAH-#R#L7pg0JsC>oKBB9b8D01OnsNR$9nelF7v|BJ4)ktu)1PA{~ft|tQHpE62&Lhj9Qk=OjxC%myzrk%z1RwrT5I9=Ze4ltPciP;|fbGNX{uJ(Vt*51U%o|A|Vk)n{N?Ts>0A1;J`JU=_CzXcd09(CJy^CF;;b|!4QdUSCxD1Uz+WB%wL9YjtDARrnoKPmA*Twk0j>k^*@g)&NP^B(=*CHRzDa0*58a$EJRSZJ6&_N+y%(h!W*^kJH6O2+8Qrv1aGw0Twp2c*S|$Qh)6As+OXWAO6r@CI^)o`P>L<5w>kybc?={vV8&z<Cj!=J4RucP|sVNG>EBYZ%)n$n9A5o|yEPBKckGoV0v7rlv(C30zZ5&Ky~f30Q>;@0jD-I2%igbI?d*;H8PKt#r+SFdw6W9A`P#*e{u5aYIg|nV2vM(bUU&l+^|W+!F~xC)JZ7e}DD(LG~dUFsuywO+UzrI{01zUwsdz%O9BNtMz}2oY^aGdnqRu)!?0SnD#*Wfef<6GREkYJ!ws0I@WgxfK|(6GGAX{I*%kp;pTE1&P$_`#1vnS7Y~-#R~iGtB}MXf2#efftWj)0>kH67GrIhhFE_EZ2myiecm(XuVWIf7TvgGKg-Mb*K}De2Mvgdtog_Gd8^7&>OE^j>B{K}L5C~$E0#1q2OD-w~_rhe^CLx_kz;W@;!o68|VRWL9Jeuy+zb38KM=*gqVqE8L@Cn6$4L~^R2K_npjhJ>id5yT9Ip|f5SZR+ssZs;DwBK4sNl1t2o5Pa3>ASE^Uk-mvLmdsEt=x!~{gwd;K<a;|+sv8vaJ>W|aI=h!M!T*&h0s&#aZ+pLFMryhw~&>|x=|)s8ZF76l4u{PmOLzbTuEW4MNl?ku|OE6=n?s;&G)ll{u*0htz^5(U8wT=(PE{u%Gl7dM<p=BW4)&?uOK1;_wf_>hZ7rOD1-jS_;R)MF4yP|d2>;I3J%OM%4~-JQIbe5XigPK7)PoPL8T)V7{X1QT-G-Q;?~sro2ExY16VWooG1|mP)Km{i7)hYPswJE&dhZ@3S#fd&DiA~F`)U$di=Lii-Y|70fiy$K;R87y|v&pEkfbbfNPrI`rC$?oE$i7y~&KJt#bKwkMnTp(P_BtJu+<}(gSGUvX^J#u{tSIFE_SOhBJlmm0Gs)AJd0SvKV+r&gAWYjgI^m0H#ut+}{1>K*kr8!y`#6YriUr?!!a$ra-zL-dVv0`tV8s-HLI}#>Tn0__%IeIT1VS{TmIA$$Ey-bso$q?9m(^c)$Z34?{T8hMOrljaj>t;KFuJAeB~K=08`uXdZB4;urSZi!5yA&RiJEpE_XyRhAVoi&Uu!7Wxd7BZ2RcX(Kz;C|Wo1$LLjwkt!op(=ET~KD#8VnnlL6NLR+V0U~<bIV1*oYOP`VklI*D4yVs8R<{Q`eq&~WWd#7i4AzXe56D7y53fApv>1p0D~n0JE#XduOC3p=CWWBHv?Z?Iv_^8PtcAql7i&3HH${q|_>3#0+uEud_YFVXDUMp|t%DCE$fNX54oBUG%!KovQ++#dzy?YTcXEtFB<}Xy;JJkWZXT(TAuwY0VaAOr4Sf#WvEc}oFzYh!aWuty6ZR<S|Ai(3L-4d1BSOU_%VpN-{$uBji%TZ5WJ&^_7@78{$&V6D$e<|`W1%F`o&CdecB4!KKCmt9mfFIqwDMz0sLRX;fROJg!xeIl5H%0fme|mJa671WwHs!o48$40zkf@g6O`i~I5=4R+}WbjAu;xBuOL*lsEZR3g_(8HG8x8yBjw;m-v|lkbAW5`(F6nZvT(2jdBfz+oPb40V$Z5wf%pte4vl$t3PbX2PcqD4Jy9KjzRgtDMcY=coP7qE8^;UT<Nu+MmwuG63?%X{{b1N+szHu2(P6Ga8IkzP{`xAHIRE$(%vR>XK@O|~(5?r3As=Coq`g%3@0vst>tJX!h3yE=;;1bL7x(dKLrIgE8!tHup`;frwiz`n@m_HGM?02#%9~zLH5S`Fhf}6vvAmeA0wPx$BCp92U&r;%Bqf+?Lv}HVGyG6VszIel(uPVRb{8#=>zE`oAv4kyOJ)YK<<!z`>O~DB*FFiYz!NKK@h~!_Ww1dyPa)9`f#K%w)Lh&JT$Fn;1w_do$qC~G<Y1A#mAFr79Q+r-nbtx7mrA6yQCMyPRBb}`XUy9k&B6d%GWWXo9#vzSrUUeC@#7`;VGxBIN4(TwLb+j6HUZu7dY?(3jWlVY5uhu4`OR>du@Qetu#a?mJCH{6Y8o3FXKFocg5DW`4OhG?6H3hT6Vz>b6j!@9@Dn4$v(86fIyE#l=V`|0E6;z}B;bG*qRI`l<KE>(|F8-%oa6HDo8^fNz$<>8J3qe32ub!ls7Rjut%d6;2o{1!XIelWsfVh1EF%3&Df{`Rbq!smllK#vv<7iDpoZQAlQiC)>%il-b|Ou`b<X`O0A<YpfUvToW;!QU&wbR*s4X)`kYsP||NF+#np-8@y!N#6E0(2VRs~6P?u5Ol`>eOWIW8k=M5kiV=~RC2k(h80HmN|IO$;XiqVNp#<Fakji7*J(|2k$@7^(i#9|=gQtKiocLCr2MVAIOp*6JBc0q4I1@UmT!3W<l4fXWzf_oAl$G$MlR)lEYp=JzninFrS1y9MT?-ck8-n^W4(1=4NYnC;S0R*}qr71Jivo8=+zRgasU%&)n{ZA3s;ZhHZ^;o~F~AP8{BM4YUG@c$r)X1rS@FwwZLK<^SFrhJ7-Zpx&WU+@?K-^>z6?8xuJ4Ka40soh2%dqR?cFxnT2<p+NM-)|2qB0zVaETmP9WlzWuS=?W(b_+kT##_*GA&p<K09u@C<IQ?zUAoJHD1e2OmAdfL+e>Z+2aki972Y-b0C8!HA&q!Q&%r>olBgX3x-DAp`jtk9sj>^B<b)A8{tqY9boScV>V)Q-cZg1~dwASRZ0{B7CwFPonxUnfh|pj@>)J+_AnH^YYDDP~>Kk409@&B`h>=QVUE9zsDUyOWc~k!cHiQvl(@Mu)sTc?9Ob5YXX5Fw82D-mfrR<G@5}RbJ|7o1o3cY+8k;n2Hy#-`huTiw~#)%Z!s`*q-LlAg%auI%2dkiYygRp171=SGF6IoOf(VB3etBAW9q>+t`C?KIbk}cJ_ke>c4qnBT3B|guW!VMgVYwo?9Ie}pwaq>c|w^$d9oy9)8LS|xxpme2a<AME-Hc1Ckp-u(J0GW?5;WTmV!2^~$XLRZWt{r^D*vx}^*qHymZT|+LMs{;%6fbjU=*Y+QDx}Q$#T98__X1o5c`a3*$>P_h!9u__2t(jgVLh!bx0@gjmU`+m<EmcO=7E&c?MO)3XJnG1y*?{wi1=2NWI@1%VnY0EdiS4bjx=MoO|4cxex_pVZgc<xx*l@J@>v!9e|1tY4682d?ks}G7R}1<SYnkAasMubX?)cQxIBynP;m78`_s3jHLQikB%bsU_DEzg<E(z_E1=0=J$cyw=DBkTgIR@KqY_3heNh=i2Uu22X`tlq4tDgFCY_ND+%V5h6GEl{hi!XWeV`pj5Th=V%)LBHy@v+v`c9J3KxK5nHoc(1cZ}YHGzgI-Nt&Vo9DH_<7M^+%Sf_Wuuv`{4b&)nlw<08x)?qg4HP@sAqmUN=$uLGH)$6N70g=^4GQQTU&)<Ot;BCfmZ!FFos#PUYWF=)PRDnG`7n81dZ6>pe@}J}?WWk~e*lN=5bSSNNXcP$(cQyb^c8i?EZ724cC9sVkH10sr;8U4wVCOm+^2$DKcW=d6R>)CQwDYjk95iXVblM!n&NzuP8-FnxsP_9d+Z(~MwG(lUImG5%2Atk<RykQo!}8XKG?VA$NMySvn)SvBfl2r|OP>PnoV+0^LiUfw4{Yv_KP+E_Pv4;h$V$V|&$K}az+|Mi5r!M4XDqX?$sQ8b%(i!z%CAY~;bnZY9YHptsVdf8rL44N{9xM7Y;)z-!%WVX>hP1lyH{_{TaE>rA60pHA{qig8W=g@TDc~~xa`D>)j`DS0=t}psjhE;1B5mD!s@E5bkh&jWEC8EI?7j_Mn@}F4#5Tmaa(1;jiEL>Pnts{_1sJ|r_&Y9Z0_{dTmg~fk~SNpP$TEL%ZY9ImRrh1QAG;p*lnA*#6t-Nq*C{Wj}GCSSi^;G>x92-%ZUT3i`dRd|EcQ^9?ixltzc>n`*Rs`l<o{YUwpu0C0VXb@+j86lY<Y=-|>xW@gh+pI+r@Vd`v9Z0h5qRLk^wt)J9Hd+7#mm*n3|Ma>|p>eTM-`M4z**X%F>JsjZ^U4%8_fq$JA8XHUSah!n!Fi~^-&i83ldx`uwFaMW6@L8Fq2BC^;l>hI%$gmcMc$w7Jf@);T>iXnug@m6uXtfkZUz`dvbUSM4gk}(tlVh=y6A6#KV3(;<WQj=<cT+S+EX`H&Rd>g3VU7(Y}yKNyG{k9H34LCi`2L!S!)LR-%cIl>|S;u+5`tWyC4mLD@c8juW+z3?acs|3NJ<t>o)mId)tq~wHofyk|*`*U}fH)|5HCO0RQlT^oH}$rKy0be<Nw6J6ZMSySG(<w@Oh{(0q6l$gh#oKV$Km4lRS7kXlsZ&B=9(=)zf%eg&et!H;I<Z<s8*}2j+*Lt!0j5{qj@T^UGW<9Has<Z%o^NslGd=BzcZ)Blvy*wlZh73C(#0Qyd(NJB*vv`n>E43xnMrpHIYk++S2>jwyr^aQmzv3Mnj6j%y4{$R1R2LB~!VP1kKC?Cg<2wk0pD`y4%SijL%m?{1=|H9U^=+YxV7l?qu~*9ikb7V!CVsreSar=IsuJv<OXxR=H!Qem)RJf`*u8@UrW4UJR}bHk(!@N1+9X<?PVgUE+v>rmq4>&`Ug-=wkNRpp}2bEr&ze-E*YNK($&>&neY-;ow^k7eTMZtneAkIy2rqO_x_eDgc5u-7R-6DLt~&QfbcwgoJ`Bn}XV-V$721(n49AvMaN27z`eyOk>Bx5(F5`OOB{nY+i?C<R8>8jZ8r#?|KV5ervn2vc?i`+-e-H2@6yKIqNcw{2?v#fe5uVQNgn36C*vfFdz%JH25dLEaZDWl|%p%`Qz0VupK&Rq#q8WjPdW6($Jp?h@}9PMb=U;AZs&bcClTm_NnH8>0-+5(A02Mt-XmuTSi#Lw*UgpK7^QM5DwbIpjIIrtZ*lM?lRfBI?2rAJXHW$o?r<#Kr7|@fEG0Bj!{yP&pU8eq6DwFLpn=>Z!Af(GG2*D<{&UQD;A%HGUk<gJY9?O1v+p8Ilz>5j-O<000}%{qFeBk@Qs}d{pViwN?6>8(UT$+<5EohCcTZ{9meE^>+*f<yDwO4)3Q$QYgymgJR|7VK__Lr16eb4&qZVFqihLs!kmkNUsvfL#n_l1#@7q)qB60Du*<B>IJ>e>MaHKU1+5A}o4!8a-&ClugpG<>O@2RE0g08;YP)dj25U*p@TKUNMHwLQ7a%1P>{Z?Q17<W|?^79h8CFk)rV+1KdR2m)UXZG5Y4jqL{liDo>?Z)4DYGH6J`&k?*<xt=<qEDsSWbr=0l<Gr6VV_Dvv|ZeSiev^gsDP|@H9#!QQFv%*{=*Hnve3a1FEn<V!+k4_hi>9rShk*TW7JVtbMV1@}kQ#jLFf8A#x`m(8+#u5v3*W8=fqiB(%$NA`cmvI+K+qOeRxzVY#>vcM926p#tz0yNIJOJx*aZWwtX|SqloF;}mylf4n)JkiUS#t03_-p>l7KGh9F5QRQd{Dg2z?{hj=hOp~*Ht^8A7uWso532iuON|XsPPgGNQt)MeQoYhTfs#}qndLkJP0X;Fo1f()Y#M`01Uf$^Zr+7Wx5b>M1YtN?-snbR-^Abou(o_V534dyOi<QnZIwt6jFtBz*Sp3!?4pL_m^&mNE%lPM^LfM8{SSJ@B|HK{jpdr;3W_X^xESEy^HF$`aR*PNFnF5n?_D|&>RsA~iA~1>e4JBh7I!i4?dbR_TAgkbsX})j98P6;?RiYE^5NL?eQORfHfZ~VItT`J`|3USaKH{o7I2ifp1sD~Khu1QL(2;qIne|Nr>~t&{!<HtKK2g7*(rF$ON6P@rH4K7faWJz&9&gn+L?uQc@h`VwXIf7>8oh5HW`m21*NKl0|0{Y;%v0-{hwJL#s(&1%xYA_N0fe1S{%}<!@E(9>pkLa=_{X@cOEci%@4T4GIjnJxH0}tcI?)_F_Kde7H}^;~V8F;8D-}$x6Op!2AJ<|8;y^h!{=a3cnivX0wW~y9LCSU9uiNv#(rh|;_@lr`(190{T^!#D26V8Z^~VKe@?zUD`)ICH=H0><rq83K({#6ymHACvzp}slB!K}rPR7u5#~w~c{3F?n1W`8Q&3QZJq6s5wL32QzD97&lcbc7aHvgn2z!BeW8PGg4<q{?q@1+<Ns6#RJdL0x-g#twp32lTPXKi<X1X;1Dm-Sx!d6;UCpMbprY%H}OF2)n5{j5H!Wi*z-$&$SI<HVV{wJ(}E*~ao1sTaeknv{_310&(#S8Y>4tcFE~Q|ZcD6)>{)B-?^Gr#LKn4^oKENAb@s@a$7(pBpAfH9Ny-yt{#l>Q`laN(Db>9F;7U9dis4b88s52m8ns7mHUBpSYz+)e~_6#SU1)jtrm{OGMo@9YH4rKC<Uot_P|BNV;U)dp~>}HnA6RjpKV9s%KDy`_+!w*{KT&;uN8Yi8>!$6qpae+xBxHKz;}Xuv<v)ka|t3F~7qjQ*c@ccVuD6@}VJ{Wi2Py{9*2H0jYyI^H;hA{{#-(gEI5rY**<b)C&P_N*Vl=9a3y&tVnJm0u<%z8_WkUf)Q%7tLWNM)SbqJ#`^;rf`N=8>^42PDAo;_owLmRRW*9C1I|?*Ez-cruK`I{_u|6T%7iFX+Dy0u3u`==Boy|)ts~?NQAJ&?1#9<)Y7gXtTVoWtoIN*NMjS6Tia<4VAH@iwL}IQaaaSbC8n1R8+Xb{#z(+LgFC{m)0W09vLDUscXf}!W7YH9+<_A`c5&9ngW|wjzKFJZb7v$8qosCri$b;{B*?+5TBBax4JjbkspJhdNUBl2buKUPKds3>1V<#Io>F%lUEY)fQnsU{Nz{gB33hBD~7&A;0bx^`72r!eoGs<k<^g{N`#<5W6XO%8XH>mK!*v8Pd7HP^L^v43J>uteDx3T=Mb^8fs-?qb5?VxuSP_&-9v?t=8y8&&##eb_sSw)pGtD+VmBQxgCT^Vc3NA?jkiJ`hwt*O0>;-0$Uq8d6eCao2h>goxOaNlDK4W7GXmPJ!oAM)h3ay^FP*AUVTOpiO1jxXyPzzuVt%wvoN0@h4M+ie53o;W>!=)bQ`DsNkWfOUaJc-HWR?U<QBW_)eM_y@w=`&KWResF%aIWREQ(SR@Hh&G=OojXEX{-1|NLa?-^<b|BXL{0motp&p|0_Leem{p<hB6c7|S2m9ZMHj%VF+hH$%K)P9{pjF(Eu3ZQtESF~OB_lDz$XfPR|wZc`}RJQ@X8masjfdnM=X)m?Dtcx!hU;9@czk{NK9XB5?%1XhQeC_8jEX@nM_@Oq2ol>GSBtuJd3qcIFg#nZfy+w#+OoFkGdd@VKE@KW!%+8Y6_H)i!7>%!x^L+EvVo`*p(xPEQW3*K&IH-3kILLTX>lVc7yC9<<%rDhDz5q&6X4p_|3kxa}#r3m)ltxmFwMC;KY6W=*$~kfUK`~x!Dk4V-W^UxX*ZZW|x7eCC_6&LWk51V=jBria&vxeee$=q<9HE@LCV5I`*em6xg8&Uxoh@7l6_%e7xrI8AbdqSinZ2Csg=sbC6U}(_(=bD2AmJB)BxKcncHx?v#Kx*ZjUWO+12~Fs&+|QpS7JNT8<^NQ!D&V(AcX>UGo3oM$08v}Rq*k_Z^&*B2MUE5#vv_?mblO<9oR8k@(4ZFF}FxOE|@6H50l4DHXFqjG(rI@aPrkVC5RSzvI$O4W+qe#y=~qKF-6^R7+WcP$1HJSp}OU(}(DLxq)UI%lb#4h!7Sbq;9;N~sIZz60fWV=@4mIz~1#FdOHk+MqAOgjWK_-AgM)Bos+&YlXzJ_zsQ}ODsFRA}w!&2ca^|blY2XQpRfOh^gUr0oxz90Ua)r!F9(8N(46bo-eZv>ss4{68&*7xLJq&DTj+@`X4Pbv`AH|`UXx9=ed7#D7YCHXow!j<!ZZF9h8siS^gk6N3B8*i~wjLJy+pWIY}4)ZenX{Vs9Znq_*6}TzRE|x883(pL4JCU1oL?k)<%WY6iFZvO8Jm8ILPQ=6tZKs6)8<Tw?<F;G#rj>zJnQ3zz@3K^~ZRxnZl{Ggd_zUko(=BZ&M3<!Mq7;5T@~vUKW2l51${jRXrNyW~lW;%Z^gQ5KBka414{Tp?Ruvzn2YzR>8H!#80TDt1~L4j{$}jI@Jg*A%YdKupo+#Ss5MpbK9baVBBPFnXNXx1myiqv0Zj92tV(vKFOd8?ltbu61(-68Hvs5xZA$+#dO#w>f-nB(&i7Ck9QzZ)6jVLoE8!Uh`q1xQs$H2WgmycBG9y{TsXlj1WOKQ6Jpe?J|n~eru19zVyTVD&Fw;KPKy2a)zn&<bw%eI=eH!dE$aAYaE(+hpBDJ$Opf@C|)bBGbRLpNJyG>SS-;epq*3@C1&6RoKUG=&Q>4|Rz$UyRCLwPnKl4#(p<uvpFmU(jQNh;TmeROHqG)w0QCJNuk20>n9^Ir+x9LyK#{4q&lChD*Y6pbgk1?&A&tO9E$IG4?SpYR{GbI=$fwW$1s|6#avj3p<Z2Tmx`%pJz?v<ri(r}pG;rOcLS<Mk4`*V01+;}+s*j2HeF}$5b+)md%6+ck^WWGja6l&JaBEmpT#loF?ac$9W=6wYrMTqKd+VJ?jPhFCn!A33Sqe6Cr%clS6_Lb%gn-*FrK>&Gwtl4QZ8_F&nGdaqAs&t-A2;oz*rqdBGWR~kv%Q>fb{A{QJ*}rjbJAs^v*Ojdfs#pH_70Ve{aH#R&43KFFvny_W!hjSside-0YCtdD`3}BGcRHB5FrJLY6=kD6K5{8mI}6L@AcMDk6mh<t3vXseHQNr+G8C5I-$MQdAZT1-r*yG?{Mz~v~1VkNa|f4f4V|z5=G%@1kLGvzK;j!I7mpiV{DRCDmA~;0l5VO<}NuTJ_VDw3Ym$(=B=xf>^;ZdUO@4!%$^1ZsJj*DF2q*jOkC?X<;xv8EO@(5cnLC|gMWfb64qXc`xb7o!G1WfT<@)~c#-|+0hqsz>qS6AkD~NdQXYA;gXM4*TP9%rFSNgae#1}*SskG^bca~p@8ZZWmBDAr5V5mA&M5Vjr+*jcR57!6X{t<L&}Nyr5hL*`7g>(<fFeB<Z4eby<`OMIGc))!d-cEFMl<RKQx7RowyDkEGCtrC5W>}?Dc>$chM3SCz#yy0aQaAR2!|P;wN|F~4<!A;4)q%3i(qC0&_Hx+OcB6wB$vZ^wJWZ<D{;5)73U1(wks3}D4DW#bi<tb&1N$au+t3ZHd3mgJz?i>s>l+$pbnx=hwGzoWk8UIrJn>NVO0)7O@na;{)ZkY(SFg{i@`4bk`dl1*a{8I8nw&YAo3Q%RunnR9VQjH0NK%>FMC{TAQ)NtD)2M}H)b79Wtj=Qj;S`q7v@a{!@!@CHPrw7s6Jg~E{BQDOzKV+rQk7~rgoHW(mf2PL+3LvnhuB7hGwY$(3HpcOBhhE6R=}5B~c8f0_xNQ7@Yj|LoS08WfDa#psO6x1M*l2)EpQfq*1Rur+Bk3GNqt_aCeQ~D3j&3`e14<Sz`*>AG1@00)D{a0-_XR@zo`U<Lu8z-_^+Pz;58f4UO!KI*a3bRZl*_e<cDCh!HjjF%<VT2GeN;!D+Wsez$oR(*-?&4Ak!V9YHOz84No5E;mZQ*r6hDqnk#GXX)>Mi&`GU-*1}$AP5~~Sa<t%`iTndTbQFOy*Jj{ShiqPH|rclmP{^(*;j(AwJ!diJX&W(y#=9#d7ZLGtrW105Cj&ih=i`Fs!-RJ6FR`=o`Fhx=(8y*Jsvd7b^&u<LPa(>qdv{sTNgEQc6%f=atV3XUGE;N%Wz<yFu_mUF^h@QuIR68Orox!IFN3Ta@YG8Y@CCGoG?@a?H>vyjKT%%&|1iD%1=g)mm9v$wSQEc6~c>u*hTfO2Ml7jMp?<)msq#Z#1eUMmpvy3Bf?Zy%+X0Ze69SvgsP(z<y4}(*r}w)z%oyiWt_1Z`=cFnnqf{Oo8CXpqz}a)=yy?5`es)WFY2|@jLt{2g1hb_3{C@XJb>!$$DR>xT1*C7IKCVCP1h@RQbbP5&Pk?LDQenczpq!M3?dN?)nJ+f=wM%UKqbB#P`KDVv`PtaQoW4GpG$sPGgOy+h~$hIggi1P8ia=90i}#s@tz4|Kn}b{fbNrDdHvl`%&21M?{MJ550(ZmLP7boidYUaLky&=Dx7Zh2+()Wn8+2{*=j=SrqwvKg=ECy7^&W=7Wbs_s|=$9j3zC;c5M9bgI{7Q*1II{*Z75+E@r?(ybuwHY@>YM;Vb`+t+Q)S<Hf2Qhx?rRV+eA(QVvsn!&W4c0f-EAb$V@1q}cN@*O?$ZKCa3HH%mM2Ekp7O(&3?P#sw<z_~2l=sph1~ERw5aWIt6m3k6I-#qiI7@^0l-v6;T1<}X1m^S$O;VuN4>q3u+Gj5UU30GkZs9Jt+rdNybAtaPC*QQW+6@(G__lxtg`ElDf&N*MOh6Ttum%SYa@-_uJ*+q?l3!!OcWIi0H2$)5Ej7tJHuA~B!>sAC|~-qzB<H;Yt(v?q_CFUD9;f}rO{nNGTt|D_B-5LItyX0=j?MbDUp14PDe2mKN_JG~w1xl<y&Yy$<F-vHNvHD}=GopYqmVBr354YRrjRn07xF5A^Fsp^$1Xu6`TCJsDNvUA9HMzpOt0|mB+3X`yv)lm)F)1uF`kZ|uIyebzrA^0xr+mUH<iJ}<i)tK!qE9Jo0M0FnavXUhVNAM3l4_3d`+pS574j`mFZ0c2LfZJX`3SF6=lBPpWFa=Xgh;g`p?l+q>pa$t5V?3uDsB9p_BH(4S&go>2{R#rJN{Fi7xSRo0r!yFa5@x?~vm=gp`iZGU!2sY-BHZJh>0rdR%%1nvQ)|nGy`~Qg(QMF~ramWh&XWz;e>C~@f&Z$^_j(QVvqScW+YLqjG<@SkC9ON=EosXmC+R*}JH@_)!HOgx-tRZBZ*6EcqIftkI=Wj9y>1Rm&%7EL>bspN8&<nyM$Nxh&)xvgBeZcsQ1tO6oGgA8V$_$Mv3hdLQ?$d5bAUj{?sw@2^|dba0)DjK&7W!V?_8)2S|e5Y7fSgca<-CkR#eZGj15ozFxXd(#wR}VJ#%dCf(wgAvG{Jr3O)`|(_@?|1TmA^d&>xDcTe){&KD6i8_T$nXk={iKxJcLHc#ys`0#JguKv*dXQX==)3uH0*YwH=Yc@W+{Y*A;RiW>R9AN;N`DhL-uLcm*)Wme3fz%Fi<-(D1rgmoOSo$tIA9(&v^g|hz?(A7pmw00QBKu-|RsE52)95@>C2>D<w+~%v$j{~{Nol7r+K;LE@$B3)h<GOLlW=Zi&Hw@EK@uWInSS^Lfh3(tav%I2qI}w#f~-?l<!(WP)Ft#zr1qMkX0>-ysn?x`Cyp+V01#Fa=4oPTW|dzk9eeTwrE5?VY8aS}e_?9LJRLseK1Jan3rhM@06dSHe)Eh;L;emHl#OH*Cf^^O`uKH@(%|?2Y8F^L%5UT1lH=;yO}o?n{-u4{zy4!i$dh>j(TkTzEcV$~X(7PndN3Tw4ek-GWLf&t+(Pg%JbHkXFbv~!17?gZQ5u51KBF^6qCD{HPn2wkhV+~d+$0rUJkdqY-)l9ow;~hiMws!{MyRH<u->l0`>!IS>7z;nY>h_nHO!BrAv+}-ssBE5^?K8yA<)aAk~aH*BKvAf0ageG!E3OS49hqh2or=e5e2F+)0qH1?KYbATaSh_faNog{Mvm?))stpP?Ci?-1g_b<cA<>*^49+<imyj*SWVFh5xq&4!@fG4U&?f4ujVoxwD76y3l@<sBn7;RP;}NP7U=I4t1S+{0~0gZE7W_e|Z7=KwB6fr(*UT7(M=0#>mC4phc#=Rb+}`^^Mc3(7I<nGc#`1q5DkYjM~pFTU|`F%e$6~IE&>X{;n7)NLPF!GELI9143s{+bJxKn|y_i6=WcUEl6I%L)~j|4P0%_+x0>)TI09@qE4;)7)wi;>}3g4`C4dNxXnsaa2`!TNaKuEyuU5hQ#;?uc=a^q89#9dksG~rW1a}o@Nej{sy*m2a{|1p^eFV8BtwqB#Au4H(U0EOY(yx<L{3zmLroG&z@<kAc>21>{{t^spV*q@lXaWhJ4t47Fjo@fPu{7p{hfv_b10#cfW7q%s_Ya$@`6n)oK$5oKXiRQCaznr;9S9RdbvqMWqO?35D{;fYLuS7AdG}MCF4k{`QV(TXb8VL9C)$Cfu7oLjgie6Y|%N(Fh77uOjb9M4fYeDH8Ga;$gL!Ya`16VFy87m7<gkoZ0<!AH#+flet9&&>hafs$r_V7f>zy{?o>m{r;%%b5F+kUm)R*Mw&j$~VjK`F-!)Diqx_Y@fgMNy%7SPdX4+8t<5hq*xQCl2ktZWxV_fm^%_N6{|F=8jXo2ap`QjE?3HmMzQpG_L5-6}@-=Z2G09vqthK9@NlS$u=wQ<I=XHkyQf~o-HYxLDa2Ntr5z_RJPFOHz<bPW4zob2IfH)AZ(HR~>-tT<HzO3Fe@(7*e^q;<_7sNAGNA;g-#iH70Qkw}E`X9<VhX0rDJ;2Dbx6!cpR<?u#>bfk>3(&jL<)O|$Miw^G@E85Urn?E44KwuFc(}UE&$0*K$HXCD+Vrn@xY9jL^0@WFdm=sI*G_MqslOa?5L6rs$J2xR-I6l6(D{+?Rfw60fIgsl|icr_w_T%z3P1AJCA84Jp3l3e3C)1W$4-OHlk0NM;1P%c2U9#inu@&`fM?vH_JE&prNZ<zZ|J%w4Y(nC&J2?gc``Q5@`s9T0J*b_Gi^V_1B-iK>ec^|2yK<U?o^MYm-e~Y&Mk~pN25Q`wp3okgw36w(rb|k=wzMh>Vq&=8$}pD^hFWO~Pre2oY5S`AjnHU~g)gFPk)t!CLzycNT@<Xm5AKSOZh%*dRUlwT{HWd708UzJ6eaw>k1(iFnvq$M_~me5>T83p`J0^+l)ZkhdV*1(zqJkI?S&r8v5`>`k4&RL8l8VHb>#jg8L9mps?xx*Aes6pfl<pEgh8QdHDNH;e}U8G;viWn%!yM5`ZI;d1gA1!OVTNsJeAS(nqJ{AGDl<CO<(LxY+U`QW5?3jX;i@S_%hPjGoxN={KfFD2hB7fHNqM+xH{rg-BdTw2l>s06zp63>mo&6pxv7Z#LK`XXz8@R1VOf-n*ic_d!;ksg+lC(EO2EWVEEx~7|4^i>x*HU-Gqtp08UWaQ$e|y#v=^Q#hG<z9>S;oQd+kB_vAD*zqMymjhq|8>Dh)dj3-0Z8*U#Uv7TzHFc!T*0b>XJ)?$xHe~|&|^4q!Qfj#Id1_VI(2lB97Vgh!qtXO-7SZhls#ED3dl@Bw?nQg?-7?~(=u-us6Cjk1MeKV0g7c3Q2TAh;^0C*aqXe_Du@)~wYOR!kN9w{VAY>5YaGc{0w1RN>k055k9o4^G_Eg>AYYO}<-xYd=!XQ7q#XHpWb#V?0AM?rSvS)^_v(*xaTiz|%f{}RVm*Gx_A#^l*;7$r+oAoE6j!c0DUNSuUKfNf61rB}}x4Au6xrJJ<DNHm8z&KcNWLXT@!&9zc|5qbEY6YRbPnx?p!qepz_-RGdij%b92XrOdi>y6+9M27VJDRjKta%K7x=KpIGT?8%X`;d;Nu2Z+f7fwwno;|6Iyw7#?B*}wwa!M@FLK+jQ>l2-+U3%jABVlJo+dVw~0@L!QdrR?4fQ`i(O+$SUI0<c>VR4>0<@2zn#y(pQuF_$^E@cd)F>Wb<&9%L50uK|31nbj=X4n_e5;B2G;q^~^xGgPr$_*5!mB|Lj5)!%~-bfKqXB<q>rYe6XrM)U8vGgpBG$WD<<jzIaRUS=i&c25Sum~##w^IU5sZ0g1{QbDoYY`9{NT+v;K}?+;9FbPzA%4SEyOx_ljpT)cK*n_Q2Pu-yc_Rf8Ya5wYK+EBQg>4Q<A|A&b<v8H6uSKvg7~@^?U${XDwm}R6prjLNEeL%mixyWgmfK&(w4$g{2@7O661g3%<hMad&T46s1-tJ~uFJhs&=>HLVC7Wl-82Clzc0)p!E*v`+9EzT>V4r>aBe^IR84Uuarl!&R+bm5$J&mzxy)gEsboV3XsALaODvoYEpNmk^T;&#WV!S|lFodP`M*JbcHk;AZTTI<J=8KnYQddCXXGo)<K!%F^d*#@mPO%W+lxCWP;Z%&(Ze^fkceA0=t2;PqId8?NpZtsHtJg_<<LD!7Dj?ti7{leC;>c8vZ13|&;M7cjZn|TcphzT7PpunW`im+LWKZx8I4x}sS`-M`ECe2f*RWRSH)>(%!z9X=BG0GrtF?yXH>e9-1cW1u`ej4Wc_m5+D-)SjDkm^|0Q=j@t&{t(oUc47M?!Ir%DW>Oh&=gc$p&70}~(OW{v5@{XbTg@20P)F4*q8?f}jf0eDi49kNxS3+DX+-U?oapca?zz^ow#6zg!0It-Av!N(zVTw%af<V<!Hir_vmbG*FqPu&7qjc-NMcA^+pq19g$bGGzxRe^Ng6qL47Ph3uw{lYVb1fCM=Aj>9P9|8@Gt)?(<Y{FezHm~*EqVu!U25oDP(11Ho(5c0-Y0yQL?IcWn=ynaqOlX~*y9|+Vl2cK;)5>%+#Bc?wNx4n*3}Ik?`c1aNOsjL(#^vBGK(U-`nI+$5@WK)yYtM-KT6`6g1wd9e#re$4Id@2E5l(T{p(y!Lg!%NBDDQ@nAa)t+r-p<wV*U<{g?!qjP3&JKtRlcYFq9pHyiO?%{{P4SKY6g-6m;;IMH6w!GR+z{)hB9ylaxeFHK_0i&fT&<44)um<gs9G<k9^u$O|#fV`gkYs*aWisSMtm{mCg_+3=w6F7r(9S#Nw48I7{^two73Fk~DWo%9Qi@TVZCz)#?f*wM|Y^<T^nYZ8Jg@Uf~A1>#8+46nYy`IC{GKbQ&GKRhb|;@JXs;cIh#^&n#VeGbo*U=?h0rHbd;uC`T>7&!g3WRj^757Iw5v^_^WKy_#U8-gz#_n$SDiAsn64brzp7a=qjrb|Ukt#S0~YDK}QHA>}}qz@4${C^;9c=01*{Q~(Kn9_`;xv*MZ2s%6JuTlxTNbNtoJ=$mwYnxdJsdv2Ca3^|Ul6UCAGu9oDEE$NGkEpSoBsLEp_q0Ul5=|1iAGi@dATu0B7B8#=8pj5fz?<>?%jYl<1`T@bOlvzXExfj_PomF-42;{db)tC8t)4um*nC30MnuL4Nl#$8W76aRiK~2dZNamzF|^JCl@ILBRVjTqhl$svLrrB%ijVV_S7x0?+)xNaR<{#c2Yb7yn*)Wniti*<VwpY6Jo0vfVmIVlS5Aa&Qgg6S3@oYQ7yM+Mm!M8?j%nFoBbG3|x(4@PfASBnTtLo^x+M;W&ju`hpLh)v?6xk1D+E_W|Fp_-Pw&(HtdSLoKOTcO_D5=j?AcfD;W&Ib3(eK1Rt8S}JJ^h2(vi@sqsK&vg~oVg(A^tp<9W{?t154ACNgxdV=$X5?$NHYoRFxa42~4Oc}-v%6*zQW+3_9U85NPPW<-(-vT+(W``o>2O!4f%75-#V$Pl7SK$2|Nd;^CW-6Z&QK^>QA0;lHebB-`qt}q(B3S-ozwbDVJg1heT4XEhSXM9$T_=RLnYO`=8^)g33DHY`gCg>O5G6+omd5pAvO=TzaGnbpnEU%(Qm{P+W46e5{SF3MNXir)qJiLyV>gydA6?U0_l{o{H05T{k{kuD(g;z*6KxA9^7NDU!=FC7iEQU3OwG=IHD!GY~i8qwd<E>H$NH#!3_)u4djM_Eqq+(5AAw|*vNtW+qwioKD?did@8Ciz_247y_0d=x9mx1N%!Ss8rKIQ^z3y(U=zZgq%EAT5VV>3@<CihM5_r)@L_=jI0QXT+`XfFROD>R85u|*?wC_WmRi`0>6#0ydPrv+Bl=9|(09oct5O9&7(_U)bAa<_J^(B?0{2X+0A9D&EA6IxbfcUOqsYYK96Z`1>A%Cgw{6PT{LQp_%hDB}y-D;fXLHFx~ruXv`kNR~$sugY>Ek4`eDokGPF@{5&fhb1eKl>CSk^d}-Sc_4Ljqs6!F$s#T<6dnjkTmRg9qoi=BQR8nLqws$A27nRKX@Ye!$3`v_v9NIgL5k?M2;B{@j}21SI(k!0hVYBv8sy!x(F4zL5}>1$N`VY`Zy-uXvq-W}I+7dw^uA5k2v27&bcybD!Jx!Tu}*`NR_O04n(0KGdw4aCf+Sk&O|jkfkf{=+iNC?ntcZ0Oi#QvLi})<Dh-(D5h#Q{ZXmg#}SHY%J7?^9rQO(g=YpSXe6ymcW#^R|NWhw8TGC3wcE%-Aff{?odOW8UoDIzQ#f*su%F54oN{07ScSfMdxtP4OBnUFPX$#$(?x5%P#iP~ZFV?l^l-k+=m82Pal?SEMd=3>dEVI&b9lN&--hnX~Qf`h$Ka`ELJbf)GbEhD8OsFI}`q}T-P`fD(>_Q8xR)eFQbf%%qMa5Tc29zqvtlgP9|=JJ#vwRj=f)*wF1JHE3s@Ba!dz~p_L|BW3Ou){b>>n2&M>Yj29uJoW;sAj)z1}1l&7@2d^iBwe6{n#NQ@ka?2IO+f{2bQPNE=;@Lc!J0AK`Xhs!eADEwUraFiCgR5O3^_yQ}V-sTR7!|0Z1!Et#=C2ZcIod=xDIPG`)|g70mUl*Esh!BR2%|E0|TWnzuyRD2CwoB{6ab&w)z00rz>8_wk5i#gU(ovY*sV`&v&t(3_VnBry8|3EX>G?a6I);#v|13P%RFJOmI-knY(um(DxSQV@7mCPLx?RO*(pc{|F8RsXmk1HLb#goW#~<=SZc%uLI%06M<qjO{08qMfzU^oWVxE+sZhC^(D)PxZ;l@+PA>W0(1gG=;a=u-a^fwa9zzm8<nvg;~#+3KAa<E_PA));wh;>p~a8pHnBe#~aD?!BqBNCaA0nj{2N(i4{h3fd9;Ckpl?#Dk(2Mtr%8*<O)_hT_+rMLNIcj#pnSFJHl0B$xZlksH>t_5nA^V>r%m-L8--k_peQ1Nf;?y21-RM|5X^@FaVsrdfkNrNee?Inli)L@nHY8enwV5Mpdv&$a)9gFojxa4Ry8%%cYbk5~L8Lb~zyif?5pX0W_e)!ghQb6<X?bfICt%5Eq7nzWw!DZiP=k{vR&PKVwW@Fv{n<uq48cr#m)6hT@oH>Ob=ig3Gv$^U(hVQ=g-S)&c?6p=<vYtV36LBy$i}QC=vBIN2a>HR`c!=cVwlEjk0{HXxoKxL)uz<8DBKlqyR@rx*53&xLwUG^#fX(>Y+2I%cR=)pviw8t(URX5@(+I{CjRm(%nHV)=~En>5bMoJ<<nKZdM57H(iqaT5^^&{DCmN7jCfQZ+eVi=J1}L^PKAS~iBH7kQ3YcmhL(*l3%QaXX?f$dcoK!*7Ly;dui5Z7eV>U^DV+U3{$p#^C+BWQ2oDK2cn7R541ijqzBc0ta8)yNn})VwJbDE(s>Sj&tsA!VZ%yWJ$Ed%4>KZ%kYY%OH{=~7r1`02F%4lcvN>L2@y1ZnThIf_gze0xsn6iuNQHGL&#15AbZA#GijMn^zH2x5Hv%~*3$77L4lgl+stVvLwYbzGt+y$sb>>0rrw1oGQ~TQ84bv(vHrvr5yqDysOo?u?;R>n#%<6%DLPP0Ym)C<KT;0duJzZ12|U**s^J893T^R4z}e)cP|bgTQh)ZnA3L)fJl#I4vt_&n_&Y?bNh+$Fze@p(>U|MGxRIfc+LV-8eKK{jBKg?ne4a`q=5HPobZL;(5xRxpw*hHjin~$ov-{BXL4*Bdb;ulIuQ9PvagnqufH)Fri8eNprGq3f80b?k^e}b`fLhaWQj<PSLd{CIPcz%PeiW!l2ps{otX^e~fbaGd06YRYJ)K51bo{P*g*pPx0ZVqsq0%;_8sq6dON?3d_$_|wvb_XJxlRGCY&T%eZzG8)Q|Q$~;JTBi(hSK(p&f3uXG@Z_%lw`@p{m3HW8QPx2w?wpo7L}FEDaNSbcVKoP(TGGMwd%gW43#2UwgX^$S*MFuZhHwxG5e|5Da+39$lv&O_ksK;AV=~^f;;a(!{Lakm}tVsUAP20JTsmz#G(euAPuP{k^#S0KBbj`a+lqdg7R0G8O0xxgbYa4_V3q0~*jK)Tqb?Nr`H`RExn9?veowVQZQ*{w_kcI%s=L<u&-(_jU^sFC=Ss?#j^EqcQ}V^$5uAEtquvGvv;jNw!UOT)1k(D>7Nfbup9x$q#cow4)3w@xFnWQEa)#4hST!ugnjrrF)yz$+ytxsp+Bc%MR%?To!p21d2POGZc>0iGosgTUQz8NQh3*OxNtt=oV>8h4HoA92nDk^2boa^|=O0T&nf+n!6LvD=D;WNzRPx*c{7~Cgt#sD2d;wgrBF(hfg59tizm!9#zgqv-aW|Q7_;>ZBjC`fx!R=&G4jb#Qg)f>~|?mpPc1$!-}NbESU@b0U&l0svevuWUQBTmYXOTLvP)tJa<uNJ*w6PaO1RjR2vy;i)7h<f;;rui&obFZ195jZJv+*=$g=!A=h*hf!!vzpN8oXpeV4grHQOaJulRsqKS4Nod0VDsUJ2H*?=;WzMoF`;d+t#o2cq%v4`xL@av(&Imn}AIO8pM)5FSXwpzPVX;k&;(zP2Z7=omM9%>QQ<h~@=Oe`(hjjt{U<D<*#Ie+;z>pRNC!q!^!;#{r5q>Gs+9t5mFx@nJP<UKBt?!t@0FLMqsk6Tg7&bg@8(R|W)0ewKJMuPQ48hR3&Br{NeS)5CHQogzBma>#ZfbElyC7cj>pJo-k)U}G>#egDU1(<KjWHQ7GZ_>Wd>v}+JxU%rW!wBve*vZ`1p4WyQUQ%-cW-{Td$)FjEG>q8B@GvuM?}>r3>XtKeuM$61#!&(o`ei!7U*=o>ka{qw@DBzJBaey;ew_jq6+-?ssGw?(S|ZdB@|9GF8Cal)b`hmcWAKU$eG!`etI-F6Y7~N6^qc7(q^Ouae-k%0vHq38wB)#9AbxDN4lp%+P~LLz3uTO%*XrLL6scn{LP6sx34_!ske)wz5_4jchgxc<oAVtJ2viX9^YpZ9p!Os?zBM5xzSAeOLr}K_$lXvD)UIPtbI>OxYmIkM{mY<v0ihHvLMds2m*Hd@-PfNx(MNF69*;EbW2q$Y2y}|^2<DX<OIf;~0zIKN>xqv&)ywPowWNe`@vc=>CdYl~01AhbmW|nYzZ2h5V3d$}JT2+HHWXS_O7v++#qGAmlIiu@WyQyGq+zug0KQf>y$lglN*P&Bd$q$3TLS7iR!jq07ZaHs4usXOaqd~?8+aqn8pHC;Nf!97ZP?6xO1c`Yzrr<0<pM=kZdnOybwb#!3XH;wB}R7}9paEj=Uz2*A@`-yWio;5Xy{T8`Q@0*;a{QMZ$;~%=~=F5gf1x4(yewp?mDSK2_JPQ!Xl%D%!_I-;o<lWDp6|Cr--?OQZ{ZO^9js)uAF4yULX4R&rs@qkh^YstXDY>Cn2Jak*Ox(+&lA%5?TE8Ti!f0ouhUX$dtaQqJ08CyzJDyxsG5Ls>;~kBaCPyAde0S!|k`!b4|AOY`uv`$jB};x0nW}Rvn|(5{zCZ!DI=CyG~}TOxk!%ZbE5~5dqO24aVPz0&;!f{t+VKKz^Qexc+^kMnh<y2{Cr~&nm}KFtcjbXKh^)%Fx(cWf$usd6Hv*u8}Ea*W_stJ$Zi75WrH@m-K{>gHk=rXyM_vlU7A;Z2J(Wa_Q0eA|_;DhK8FwexzAc+~NT77|Z*?UvL~J%jqSAUmTK}le`g0k#Gw~TXxwdiR*Nu0XzrOkKt9$9oC9Riv|>3b4Rezj~1cB{Pkn3OrJ%kL#a#Xy&j}QICb4U$g=ZX8uX@kfqwz^^Xlau?+^1NsoInV@C+S%8j)``*JuXwNV?!KI8IRmbSEZUqb45z;CSQ?L|%F_;nI$_oMHjKeD4pydAWU3kt!>YMZ`!kHCZ>*5usY4o4h?$^*b9Cr)));H7S#Kbywjw*vz%?ZA?P7P0%1(ytT^Zx6*FJx|YU%0~QnDEDv5~*J%;lN{|vC*s9}7Qw=5RL#q#!H9sT~T7neW7>?6YZf=uxXoxe;CHMwpry5YIIwPoWwoTQ#kWhhG#{P3fj=wJpgE&I)f}y`i7_dCkhL!>gcn}+KH;`a&1opFRjl~b1cy&W1!vGbu;BH*wp_`LhgL=xwg_;amxNu15mR{n&lFX+D{da>(y^()iCIMxaD2n<PI#UAFW86FiPnLU>;f+<T;P}c#>=W)WoTML+nAn(f?Q0)ctD_V!Jf6$<iljef?p%!laOr^9f|Y9@BWbOL>t&f46u~~6=sPRt&CB8HX1ZtM_pBwjv-*MVf3`UA!l=Fg>>NEd64$HB8D;H?ZFu5Xbz(-nVV<uw=nquSG6=gQwF&n?)IvyeI*?2VIe;0Q?pt{!Y^)^#)VzGUKxjM>A0AR;9@U+4dw23YgCI>Tl7!dx6bQXyyCF=kbn?j+#D_qC)&C_)Im&;m{Q!*FSG41r2TpF4L>rayLuFOat-15KPSiz52i8>l!V4P7A4jYLv@=rl&3cUv;hhFZ%Uy#KlwbWvN#hf~tGXI1F1edLx=mc0tOhVqVuR$eD(I4QCFE+<=*lM1aYpQ9?=<FbXHI%4F3(@_QZ4HkEKW&^c{)>|qOx~7$#c?Xu{Xn2>K|<q-3Te&?wGIJo{@x^*^?f8t~q_{Kv2gz;fETB!KpQh8b_fmH_+RM-~F&RjHJvi)pLlf;HZh4Y1N6{5N05wPHgLf%3@t;dH0`J!wTY1f_4>JFFU1%XkgEoI<_DvpjwxiOr=c5v`@Yt@w1v^=v3NMwaE1f2pU!kq7G)=O3F?#d12tDOu<q#G{eMZq7jv#GNu9q119i#rGWTWOgUG+zR>!I%Sgs4?L}vzRw!kijMCN>6376X)vH_AJ7oGCEeE>zd{<L>1BnPysi^G*cmtM-Puo8YJ;n%D@2#u>Z+qcJl${Dlby9ZOhsWJ5l$T84ewOS5=(JN%b{*l*TcFO+`%-mXdkzb4jDoqtH0yM57Rql3^4~s%x4~=f%5W?s$ILbUZCY@Y3tklHwNTh9$NWFG(gpzWuT@-Z6S}KR3<L*HahCYJHl|6eQyftjnfX;GXra7PoKB9Lg<VBYBWblluAB;=uPL1Xu*DQ2b`Pa^gVl|Z*{28wjLsEyZBmAXi_Ox-&QuZ5t*7&3_RkIjBPD_vn?5F(Q&r*aI`EL<o2s9i>JemPI6GS)9Xf0)DASD}V%u#%Y%bjpBFQ(HYc?&~B<*O-pq?~9CPZ+P{c+=itApN^c0!4!u=zJi8U#MAK@~m&r;aj1nDgn}lFTIo0_JwDy~QFZ-h^|@n4~nM2YHl_Y1H?{D4gU{a7xyZNND906dXCFJG9c3s2ySYcLEw~cwgELA%}rJa*z*G^_zl&;Q2X*G$Unn&Q7|~ZgjxQoS*fs@IwbVxoG9qmcMp092BIS4_1otVv+IRm}@t_V4OnM+qH;WWdtQw7=-!SDtwMHr9~Ds&-Y(vPGR$-9wG>~cN*llZlN^AuX8J$#Yx%ykPh4pvZj;SxeaHwu`6#FDX+g1wejk<R0icvUIc)US8qZ9?e0=>KBOBo*U>`d1er;}B5*rau3wfA9mon^D`|}=Qb-;p)!@4+c8xD^<MNof(d7VIoi@N(x{oB>sSq;$dIsWC9c*i2k2uWdAEu1g)AxWr_N{?CAWE8w;1t_{k=mXV-U`ZsD&N6=ASNB)4$vkF=6>Y^>BhK+zbUOeC^^FsM3|{dyIM;HGSm<-j!#Y*P^6@H<=L-CSD(F#6cNS45>*qNIk3VBHV<ahyjC*-gwIfoZ;y2j*&tyuIb^i@m_wKI+o{Bwb-p$Ud0J3bsU`#dnzY~Ln{IOvsHz83#jPjWr5n|oGAGDxg_jwy4=mUpQU*_Y5}n4qP*<X;@@20%!B!_>cm{L&o+QV7%8b#|(NP;0gFcvoNyLB-wVbsP<5aoTlAJc?Zx<_@x|RxG0>kbZnF?6yUA^}YmPI)3QbeL}wDGi=mX0mO3o4hyQ&qH(-LFA<$#1mN{sgIRh3rneu;f1iO=)wj!7wFUR+5tnZPfoAagbVGkhb0z169v_b?t2m>DiPwvP+>$Cti&DJ)iij*zg^p!_y6s6mi(uC}vB!D&v~*`AYx&ZzIQ;N(~~TKP-%*C0h+@xD?zau*v^gTtk)@l*l5=1ctg2<Z%Be2g$I%k{de&Em&r4iGlLD>M7d;lKk0H9g?OO!``icUNkQYf!_y=KJ!9H#Tz>gAp*$rQkqZ!1?i!70}!<bG6k(qhhhrOm<(b^tr3VOiBWJ|$EH=Z5<tOGb|>fbP$gu@rB!O^eJpIO>QEJ_7r7d$qW-3SkhrZ(a2O*V7AGqP=k0%_V%6xWwn&Bi{}%$qZpNsJ)<{;TCJNh~r-~k@7~g&fE{U6<!f9_*$hRV!xuRmQR)TU8Rmo|E3p4S7L8q20mH=Jw$g4%9Sf(z1cAWfQlrOo+sO#y~ff5Cjvj!Eod0{gse1e&OlTyCztKI?M{&47zLCCs4ne^YF=QKn@EI$F&teO;U&OjoyqzSQ&L-&$$H3xgPiSF!#2b&$OE(aDO)D>7dRb3vO9G)3+968WWxK-2CpHjrAGO#d@1I5~QKII9A&8Hu|^_!ZkbWLclMzFGSJV8QTf3}$Lx=az4I!hh)Dmec$i`QfgCLEdAk-?x5+hhB$vFfw$;6}1PE7_GlYc=Hx_T9-5$sgMe0pH<we@lJnuPwcVZkkyQz->IE7z`PngbK%DFk0ipdhf5@MDMmxTY5BVRi#zyb#YZC&3{0xTM)c8Y5`Tfr&1MY6>j3-AhL)KsPdhz!S+?FUAE~jT~M$T@;|H%IAJ3keU0EevygDv-j}VIk#KXvkUf<LkWTElpx+OSQxVI(JWFgdW>UdvYv+MV#1feQZ#^yCt#GHt8-c)7WUTvo^oWXHg{>&kv9%l{kLSI$;iekhg{Q<;Wc1C|cOsBQQk|PdritL-df}$nm1;CVPGl_J12GyTCuJ;74~dAMjNedN)dVDQD?sbFF0WsFC2+8r3*-=lYNQB+n8RL@^r0Q8ktIWW51X3JCWZiM9A+MHXdo$;{NtcEkXhC`F_?Y&tZF!>*Qa8NgCDx)c4%;?dxU{C#-ljEp{slIHq&hI@vr%sM>&32Hq*--`>Mn#5-e%^WuwOpz_khpn1`+=g0`%QEF32qU@Zzntuc5`r1AMjDmCy?*PUb-6@+A6fP-KY${!SmZs3Zo)JFb{u|&nlm_Vr<G9j$JL&BIZB7oE5PXrd|+mhsRc$o|d)*M4mRVU%8N_ZjBjAH#z#s6eR@4PJbI&4r@UxsC^g~uiJfDS=*oDu&`0)#=ADYv7z@u7oGk2C)r7i9&YJ?Aj`18@0F?u+pxs9J4fh2^@RVMrwFoSx^fuqa4y;E$3H89R2$-jd0#%_4#?Y3{FZNcEhQ;SPKLoMVPV{C(wD!b0RC&7pbtT=O~LgCC~EpK<@7?StR5fvjt9<u%1(Jp)_-dKn0Cb^((_6l#q$!ZO>-8y3TBb<|dm$^#A?-sYNDQ5s6eGcgd0!U&4GyabQPj__!}6hJ{kO^hdz-vIcWrI9Ser#&$P%H>h4`g&O$lC%99<ztfo@EOshV*kJLqrHuR<?Q>8jgM^E=N-D78cw88S4eAe$?b5!oRRwJ(0RcU?tXwXZFB2TW`Io~x(~n=x+X4N#}1e!KV<G7xl#2KE7HccmWg3T&RE3BY*BHq^_|5p3up5h-cY(mMv~J6C2_K7x0;f1c;xG3g(jxERZ8IZi$?cYTqwujNh4WN8&~t87bIO1*2)V@1V6;~ukc{Azm2IFU`@P>KXuVjy>gZ|7PKe0SMhTcsb0&0*6Crcsac2;Fc;pADR#a}IeBv;)D6)yT&k1fHPa)B_UD#%rh<8)F5l{U=^^oMRoR!DC;KT0hb5d1y8IA8Vv6xb^*-hhqsT?-(ZCm(=@lIgWf1mUtYJ9ctNZFp)!X|AqcYakYdJ9-Q0s+srV&+H+kv3s_peWiS)s1*oH;HoFj|A){4AZ)MSt`)Ih2>yU^37>-H)ygpW`I?U(1rf^~g8hL?C{(9s^vzG2RX@Xf3PMXRQZRN2j3-9)qyzKH)s4VM%9Wv-;gnPG3<&k!dNftA#8<jAl3g2d5L^B?Bk`qHt?Pnp&z^d8s;tiE`tSmc^Gr7-55}1n^q_5yy`A6llK3LpsZFZkAYt`5W->ILna82p#oeSPA7!wE7gTxCMy*S7HaI@w0+RRtYoGa|B+2!3-eI9h@n^6%`U-tCW^uw}~V>9AHk0&{E_MUDT|S`0-qEj7AsT_9qgDko?i0r{ScjritVn$6su}O0<7m7!&1Rn&b)R3sr*Cao5a#;Lsy6klRW}j%KtBT1ZdYbw^o0Io>pqL_GjFxF~o<5`9glTTG#Mwo&=<XoUJfbSo#_77uf*#UGacn24gzmN0n!9WkfPwsSe>m3ZKhg#QN9d(pgQx0M{(iJ_s4qQlU$RPgrI90rO5#rCJ>G*}C0jl|JNcX((xNpVErwv9{0EdFI>|H#cfArkm;g>AZ$iGA+U-k1+P-H|u%XMvb1t)snozt^zc$cWh1Kqd5~7Rz;ieFVPYVTLGo9QPy}UpAAj)sW3cRsBFhCM4R~%<z2|UN`u7GXm&tJNw_-osjqB)(epOYYP8qqhF2qw30vaj_E7Y&B;j+U<Jtp>3}70#mVEbyLIt%N4CP)bdD+%!BVt$EV@fYDL&>b)s9J*AH?4z^>rGHw9NP(50sI1+o!-8A}Ze^l6_GCITw>!xMr+GzT%shDJ+Tr2mMLj-)7Fb6`bmr9w>-Hoxe;XT-0Zh77=HX12;x13;x_Rhr_mNCYkv`=B6l1qs7!W2cbeim`a>qo!l^e5Q|7JI2BudC&vH-^qzQ7ts~2IqnYcw&l6|Me#I;tEm;*(uA{GgbiOR4VHlAcCJ`q&`$~F<W_9SsBnpyl@oB+r>UXrb4;wO(DzSF(o5m)T^m%^Fzp^hVsh&<CSP8%$!qtEbwjC}iu}xc5Qr@|e2dk1@S+gq13PzHYvXl<NHn4)dssx=bk~t5sNnf!uL0Za!RYKhwvBV(}0v1{&85c2Rc817d=|%O`fM+^8C|!fi)3lS+_=1d6R3{4DB51`1ve~A3Ct_J~fWX&NKKim9#8^u0iZw;oZ&7oy>`^7HG4}9ts*?6fBtj99hgLha7j~#iG2x)X2NN4blh6$sR4X~Gw~#=`HzuuwCDk~U$7m%conyqb>HsTRNwHd8t<W;9aMj<|eZp&X_)s@e$P!YG%m1SJ4zeVwln9@Ax|2uME_l^AxTh#IYogvU>yZ(T88n*Tgi6WksE$u5k&wSvC6RT0h#)`X*3a$9(Ngc@E5QUt7d(%jJ)o=Qo3>~Rjhk~NE#r8dWSG0BlW|a(9j&!6Jb;`y)5D1Yf8TV}G>p4HiY~s>Eh{E&xUSy^6ze20;%!OHWHz$k?FNEyT#OZn>DyGG-)4e{lDL?)Hu3&os9H>u-6NP6)mD16d>+{&;Z@B@M3p_nTcn#2pXj#!jb6bXX@cEa=A5*dTyeY%frlBV#u7ar56u2f4TuVSCcd0k4>pl#s1$++4CY+6|HC68h35f=g50=P=%8Nm;DK*RS|SmraOESB?D-ACrg;Qj0(8e`hX0v^bS8i{pC9bf0MCt|Rnh^3g7up;b2*4v`4#d0xw4=gr!+Q5jY8}P@5Iapcq#YuS-du~q?iDhxF7nJN!FnEf^%%JAeX|4DYk)&i-3wxXmW7@^*AVTooGy!gG_k2M|6F42bp-K^9cTA6#jZDNnk)5xR2j8P_(9G))GO{7rXesArq5J+2HeJt+f|?#N>6JV!7H@a+7x33?k%=jo{^Qd=NKga#3HjjW~*J2)Lv+yj|gu_Whth_PzExr3rJeuVn^qV7MD#55%(y*{R*roKETh>JsQt+eMvnj-xu^)OW{K&pEQR#Vn##a&3?B?>Y=sk~a=gSrsUyyjfYoiL{kA;)hwy$8QFOW@?uV0|L*Vr}v12$i%F*MeGHlh)fI6ZKLtQETiO(n}*}y1_b0a^ZSA0kIjCq{O9AgPREL3MlI;+G9>|8vI_4FW?lJ>jhXxd6V>R2h-G6HdlM<thJ}k5WjB}fj-cKcf$yc`1o=Je9`a&pyoHq%9k$t~!oaIHx5t%1cn(IpRm-qGyIv80uZcB7F?c2HZoD5O&nSr8hkwHO>Tt|s)LjTaGw0Y7%gafoNV-6jY$L*y&>D-?kUKA;%E=bFVe<H8x(!3r$^bJTzfu^-nJoCEoj<24gI$^~Xo93lp{gUGX)!AE9DVkQdI>}gqmN-jiO981w&?lY#9s_qcY_!`=ACWDk*axyR|=AQ^w)zjFZ^CTZaVpKx`D6e8WyL)m#4oXOLfkea&H~|7|%yP=quJupUmo=1-m={w)}dJb#Y^|EEX2WlP5n^s#^ilq&h6B8L3!wIWM(1d(kC`rj;-BBt!5IcUdA?jlzSHI9#{v<Uq{;`6536*F6%OMFv(O_5plm2T;ZR9su{a>SUx-&zj$gCP|<To&P^jR#U;%BDuLrkt~8@ydd$|R#ThY!92-_aov~IaKvXGKpNcpfjmzjGN^yh3V8P304Ho6IJGGU{-{PU6|r=!m{{FjkDh0Ps97i+Ql9uAlX)^q<{pDAOCBpNeK9_wNL91Prv*9)^LAr$cXEaWikI8dpBl~#?V{ivB9WVgvG$gTBZKRc>R9lFQ>j-Y%XdVStit{iW=O-8i|sIO3y4FHg#p{Qgq8B35F5-c;&SXaPzNjGFC$^nZT&K0UL%HJP|$4vTDl$3S`Z+8-eR)T-BddszJ!IMl2<yOg*O=kB+@~l#>eNriru|IlXgl6V`3l`W_Ihw);RSoX|W|^8)r_^OC6|Qw%c8Y&gL<;zxv^$Th>QE0=lT?WLs;9?ikquYAMC6a;Ag6zE>GPkz$2&$`?Irl;bDVYNz01hH86Lo2LRdzJ{0+2#N^Z$U{+=aLH0WL8?TIo2-1iD0G<aIn#j{WLPYkZS?b8m|fj#s4IcEGc3oSbJa%>NG$`~vwpk@SPt&#LLT4+&YRG;VZj)jBh2_W0?0078~jVEOXgC<%jP{zn?M~E!GL!KdAn?}vBY5mQUEA@=vngboZmqdiw6_{Gz+F-m<%h-&CYn!Vh$VZc~a_m0PR<1kC3hC;0r_g_Xdla`fm<FccR#hKMA?kY5bc6hQ!nYwJB5J=|2IyNiPA{;v^r8y^h0{W!pv7u$wb5-<30UCH81W&E$AF9Uzqt37u;>QC2`K2Fg|SGd61}wVllnv2k!S68skvlsb6`taWt?#1kvGDY5=k{=8dPqtg-#X9NR9A09(I{<o>boPYy`;ikQIX+gNifQ_XTyO+?opz3k`WGD1*HA<{avM4@2d5HTEft_}0fsu&;Bt|F%eguRSbygdRFcGK`FM_AYEqL`Y32x4mY&P5=%k^Hh_5xgT;!Md7wb=7r;aw$sda=DbBTbH=PC9;uqL67z$g>Lk5tzDrIs4O(yKfO}jWKT@X$2JrCu_o02tH0T!scpG2K2v_E{)9tLP2t=X?dBGq^~jzC1NeVwN+0htgtNTD~+yAfP))aD-1^iEinu!=O6ucuom>eYYKzuTL=32S!bkP;}m&`XQ8Q7BR7JPZ<PR2gjj!=TGT!2Gez;09OCBvfcC}wjL?;xWp+PEon-v)o#7Gk1WKH#&^$<|+0$%El#cXZp~*mE6^A6l8VjXI*>}cf7OrV%At7rP4!zOBK|m}Vlumt`&PF5?0XrMMC8U^(EG}tT^**9!1LxNw;|~MtSFR3x{R;i72Eo20YfS0Hy*<p2=+-Y2IfD-;l!(85@5at8iA!L9%@04%LUAO$q?$jKe(Wcj@M{pFJ^Kl1n^kfYDCk-1q7rY}$`aqpHsNuQNh``GRtK<>t_Du$A*tDzPP9~w=wWQCA6nc8XC!mz;HxA}pYKD6EJffX44Q|$kd;K1%~itwz=PLkj6i?|=PMoG&q+>GBa7kt`u}1ne&|RfK;KyR7kwNRf6%Rah)1cx(TyT(>8eCIu@*UEyo-Wj(gRbuoz>eQJ@{%HpLzsAYiDK%b_7PiBSWR1FClUOpjd`(d5Ph<xq^H4l(u70)&G|44N`}gu?l$G%vyK^dx%X=i+B)wucYDs8e(n$R3;6kiqujog_s`O)mkH>u?`i*<XMMfVE!l4g;(vEw06I^tU|#!+*TthJYI2Fo%R{$NiU>i9N>#D>*iP0ZKn>NKgGRgMxE>;rAeapSj6*DXK+dH6{q0owFYw4+_E)$RS3ANL)cl2v7d11q$%LL(!K04P05`xs#{8eFrsH$G9)yON8XncL^Fs0rShy*0vxTp-A8r<nTeY33GDcrFjo-0Ezm|H2;d_S)}+YE;uO<2yZ^E$k1k2I1DDeLKg_1dc#Mv!qBsMAM@9qdszPkni-=MmR={$)O8GJQ*#mH|;Kbz*7b>4Zp~QG6`_OT?FnRNF=YP&eDAnU?c5feQhChMMz0p|3x*}P9EV}FqTT9##fg}A^vqT}z`-CV@wWmb~EY#aEEIehBS-4Z$v~JH&g{d||7ZHN1V|Gww|J1L7ox>xw514?DHuP5ID%cf7glZsXr+q`2@tXLfh%jH>b3`?>V|k4gEK|YZk_a74bZ2ysr>h`k8Uhv#v|L%!mT*i0LPEdVfuu)r4QLVXD$l})XOxhk6p_~$U6`Ecm~pd{^Ul>`4zWEXG3{(8{{OXBFVa)kKCcMjZUU87B|BcJ!W#jBJNS=ch5NqXU%;d|v1PK27f5uIf}y$3MSPy=_rU4!<^t1+15I1gOKOn*q{eH29ZDp)7@3sD>{$Vnm>MzwMA<98ez=^4N~H325Pg<Jo=c_FXLXV@`4u%e#1fV@G0Q?oJ;cjSp6pO~p#Zb7bgRX|(qay2>(woKDPjRFIs*<89yx$r>l1y`b{pHhAIf7i;`r>GJ}NmcGKe61JBZEF)R-d)nQECyxSOKvozLuU-~>H_mcT5}^X`EfDHF8}ptf-}UgN_t_?3c=Ov_@>LTg@d8El#Y+WieQs6*&JIsmYY4@zSt^Uf|ucXQrN$t*jyLe0d|C`C{ht2|-L`(BRc{t{E0<<INUCMiJP@xOR?0#o=2>9H5T3QEAXeOrg8O&K&-xhh-nD`k3M0-9g~oYTfwr#ECM!YJeH)Z5=hau9{b3v~uX6kv2Y1sw%LfvAhoJzRe{!=I)|ps|3Q**~ux1fEo*n#$S+(V9-Io^3G^5k1ZMny<kwO5{1iU;b1CGrKZVXLo(m)_%1^>Db7Mt=_C>uIlE8=;1iS9nY(-IaGIs54LHe;w1KcpGcqIMwneRmq7Mv4`-!$pdHh#{TnO|Z`+`G+gU7gYgiF)Oj9kjGLY~HD?-1WG{wRxMm#yCqfs@ALb6G)iKTqMN%eEwPP&fR+<07rf1;#Q^p9ZK{cT)|>$EL}GoXUrH@L2nn?x4oq#o_p!ZkJZBVBn;(no;12zDUG=X%)xsr3J<N7YTEIf$ziacgF(H!y7}3qF0r9Zhs%LJf%*pb0@o=g?ZX)VpoDpr$ZQe{4#dO{n!~O*GP@G=F8$J)y~i)1(ng<pGf*c`EOMHHdU9yU43AV(T!Ibo$qc%0Xbek1%(oIo_SR%i90gaSe(X-5EX^I25Od5U1tdh+OWrJiq(B3|z>d+wGy8!Mo2do+r9=KOAoBJiTI{gkFFS$>zKONd%&UyGbqS(o+s?l?yZqu#fs@U*8k})T|v8^JjFBVG*6(i`T8>t=q_X6+thTt@Y`VDX89vE^v<6UP;4dK}qA_&_8XFNXFA9HcPhv+p19}mgotbx;=@qZ?0TD!>a~1Rk&r}eutk)hl5;DqDmX=@p+@jYd<iV-_cj-p@ZVxbPMPJ!7La_TXa#`K>o5mWj2#6O(hAvtD4x3EeTU64JSb;w05!;8!kblNTfy(%IxE-6eW0$a7hd&Y$^sdq%WRMlj0iJm!!k}1!IbeWmPcj>6wN>S%Zns0;5B2t-)-W5ABW#Vj_F|c0TAXj`G{xp(y8&6L!O7_!-fVA1E`)GcW7V1_gxR8{!cePkl%?n#1mXQ@vHj<Zj4r*tpOBtW=~1#-t}gppgbD5GxEiC7>X--1tx2LV9xe9K&SPnb#hgw^7)Ae%=IpVI_l6+mpf%=<R#gQnLoc4!}p;3dbdD2%wz}NJ2z~Ct6B^ueHGMq?o`6DePF$0^p5SV<9JEb5Jk7%RVt>SUwFD>fFv6P}%b$z%8*%RqE12l6CPSP)uV+a5pn2>q24c*QDUlJw)TH)Vsw)TQB@R_k0K`{Ep&7R%rk0SJuUC?MNBalq8%QosSl05C9VCe7<Nq4vnIk24trHfyI$`G3t{Nc~!?GLt+ylR($I9(}=YrQNbOeKn6&f(!(_J#VIV%2lo$W3(5aQ!`eY!VF5w-?o7b?Nbagr`B?;_kVey6G~$M6e_m-fhE^s?%82G&H+hlDhPpzR(nzRxN-4<8t|-XpxRa=4h<^`DO;|>Ar-<}CDYn5nWve`9#MHGpRq?Xh^0x)K@2kR~w9kg^>Ug~xA}6?4#2{G1-dO4xuizXne(;!ZzBkTV%BfK!30S~!WS>(0zL*A)u=ROb?X?xCjNUvsa>K}D_5Ja;iaI`*x=*K9GHhM=o&l2TCPzHj2zQ01l)HA4^==1buw=PZ`LJ-rRy?qLzYil!w1Lz4kbwu07euYazyz&>Q_2*&4cjnDa5<TaN*`I&Zht)Kj~^#t=Et%CD&eT4Msng}M;cb-W;sc*v#-Nnu&~Teeyk%6LYPuWM;1tuL>g2;JS8=Ll;QY*p{yY7X;EE6;d9C0uM}MLv*l~)0n>m6*$AW9<tXr#Vx!v-iVKOp1Fq?X=p43wj}<n($qS;BEp@(LmvRuY>HcmH&3QdqMLD=5+6@#_ARM9ufAWRjm)!-zU;4==?!a}5YY$olA^ojAE7>SJsT-J%?*}BR=&GR;14g=3(oxn+36$?@b=Z3vZ3zXD1Ena5UoI<_58-&%KXeZEO#CQu-AvHGvWwe46?mo8zz1eRIkgw>icO^Ap}m_-yX*81fif{n1tD(#emVS2D|5D?8Vp&g!-dj=$Y5SF*~8zgCH!3!R^%^3P1oG=vk0Ss;N&q`oOuNjBAeVyg*4ASKrutw27bo;(kjSciOYcrN(HxQr^FN!H)FVi*jbBDl&g2-Uy+UV6Y&BC`ccMk(Hjwg{Q?Qyn){1OAM3nLV~P=ewkHh6Xb8g+bqqmmS$IHzkUqP*B|5=$P0=kC3bgT>5Udwoby4Ag^8j1Icn$E3l`>!4^L0adx5sifjZj*+5TgJL-8zU2%>5WxHG_ZZPEbNQ5004ml}|%IgJyS`3_c38ZVc1P84NIBw7Y6Hq0%;~$vP_|S>8`5aRb_zLgOGOT<QdA^<0uvGH)zM%Ab(E8l`1*>v1Mp=&vPK8%#7UHs`}p$RT@>6Q)77|Js*#tH-|T%POcWme;6BY2i#X<VmN!Xr(ElZ&vxRcXM-R{|@d5J%6r8C0wA8^Bek8kgys;Nv$6r8lH0|4`7!zNFP4+dnM0!rP=3Oy_u57@gZ^d)m7dRtN&Fh0_h{NZ(5_`l78D#_F;IWs}7$#L5yCB+QF9&J~cjIhrJqtt~AoLSj>PLEtbo!F!EHGIYtN1L7`Vm{Id{CE=|LI+V|W>pu9|I$av9Qk4wwRfLxl(bGVBc;m&s=SM!9&cZ3@jo;RMv^I^}IP&kM$aw#v9&lSh&rU8E@K;b+xdju)sY3A~4=7HRvPLj32DTUA?4{zGW3&;1~#`3sP;%_ki-3dh!K@#CfwXiGEg3~qOtSgcJsGJoNczo21UOxH(qedU-sZnD=N8h|{B18JHlH|G+^0FlXEEY3c1%w9sd`LihkzRk9X$rZ~qm)TzBp>>7l@JjJxE{fDzGy;RPCcCfXJwCo2+t!NRVPN(<WjYUbpuNgV}ALz*<!w#(@$u4lyiR`MHIylvhd*O+<N$}a`ROc^k68kIx+=Qmq*#SoywN1$q<?t4vitP{C9)+6*Mh9pnJR^bp>YEG@>J4WK>auio%V~ES4el<1+9j>txE+kB))AomS!r_bfA?hu_^6z{|NlezO&6R#v&(j~c%j<Di0Y)Yc^N=3a+&*ZLa1HTQ_RvwVA&4Bxuj26&d>=+bE@)tkJM>Z_m;w{w7XO_jO3_}eTb^Co0-H42%1QnX)LA3YG^HF=ynKtbk#jX@bmy~~1<Eq(p%e3OYPiH>~<Z2@$Uj;X3W@CZUF?)?s@s$X$msC%@hPpij4t11Gk1DyrHajSKb4e(p={AR`=!*j|Qu!@)j<axW5F+{?Y6>CZ?wUbNVQ88jSgiyc(z>L|u16mJjd1D4aP7HSG6%sgO?oxZtuFVjq764=gRR;s&WxY(1fP=LCV?iWOBb=`hT_-?GFD!=rigM1ITx@m+x!O|Sgy%XgZ-;JyfgX+i%;Lt=TUEN-Ch=ZTWDK$ffu&t;&U*$>+$zJ?#dT(2rO~#&2o9sZL=(ngfo)gJ_XK9n4`E(0$N4zyo1DJu)8Z3G^rB^Kr6KF5kvK|WDxucn=k7jbUQ55(8X=<gu(emtJpK9nzo`7`c(&O>+B|U4m|KaZ@22i*FtjP9EJHweSISbc|GhJzkG<CYXTpEZUlrqN#HogE<2||&mMucQ-aV0ld#MM%O$t?$-@pcm+phdw{u(8YOuEH0VoqgiGTY?>Jo;Vz_mAjV(ZZ7>^x9&p4b(z~XPl3{!r-ZIBKT}VXDVm3mwC3Q+hXlO+-mqRtY$D5MUfZWI-)ygNZX4oFNGa)p&Y@Rt^5}%IK_&;r{d5e7PJDNha0|+1I=;(peJ`O7?9K0%Q5Jn4vH@ZLh~QhI~jN8{(h3)sRfvLO6z><R9&{JD+x6RUT>xaxteIE{F0kbh`E97UY}e-A4}?(xZ{Q@GN}y8Y%p!~CzV||nlaHsjy#flAW;T5e>D7dn1zZq*-iPUz{<SnNm`8Xm1H**PcutGT14(|xDi%sPgaf`BmH6H7HdztqKSydin*d=;q2uPl-HXCBmB!U?f&M64hsqmQK-`o>7glqK^7xKnf(O)oIf6&=D800Qvmx6*-yxirGc_{@-S)CnTV{rLMB_FoR-65O57XgOEah#ze>FEM@n@hC!hw>QF1*w;|E&DbOl~LG6LzaWDpW>4!H_oWX|kCjPK5(thZS__>jfpzSz`z?QQflD$$vqD08C^`%Z9j=1_wicZ;@)jw81z)Dwz3z9PItQ-*c4zE)fvD-Hv#f9u40Wwx@>XqLOqR%EJMyCFKILk^KDTa7}Lkphs8<1kRGOubab(u1)b$*MPAXJ&~brl>e#f{*t|iWMI;H{INT)1q`kUWDY;vg!!X8dV=5jV{P;wNh(9>DUm0<pI&xo`^+Ptz7qS;y_cJ7XmL-R6_=w)=dLJjK;O%q0is5WFa7l$Td)#Rq^HfOI=*fAkQe@1}|cQ8I)Um+DOclHv~T#FlVIN2iL)Omj;yLJt$?=IDV#O(aQ&?;6fjvsGYQ%a{QAS_sUqNP%qzPWPx4EufiDGY-I7Thz%WN%6}je;#2^C<`9w9e1A{AxYaZ<n8OZ!=MnA0$qF_GT^jT5(1V1+8UsVZD$mH>)#2SeMW^*;!;(tA7QP%3;CM-37U8TT%+!la0hQKn{hfv~Ya5IkbfI%@En#K9ucq3w(!Y*;ZJ30i&-4zl$|@y+4K&_LfcU(Bpp51j{+*)oU}~<0I@P(X*9Ew>qA-T6*t_dt;ZDj*O>h9=sq3h~IUua&26CVx7^zkbS+NKMR}N0daT1KRl~9_GSWTSqDoynDV%*VgLWI&N2GKsnmtwuRwS((oakpek5c_-w2oNJeLEWiP(61+AoI}C>Pqqm=@Cxd0(}pBMATp6)7~I>gYd3%zM}ZkmtcHI|mI2h-hWG-0#r8{yn9WZ(;iQdTN#k3vz{)X9LZw#<oB+5>adKI{%?BsIRU!r0o4?N?S>0k^_nsUJnVkl{`Y?zs-C({t{2Ji_VXNvbO5hUSQ7U=EqHQ)<n%OmT>HcUM=YLsBh0{@4+zsJ5x~JY+aN#zBmzh;yJ}=GD(7jP<d{M!6a-H`{P%LV>Ogh0v%eq$(?u3rZf-G6Y(p{?~2RE7*;LMAf#)<s2199j%|Jd^DJLw!QeJ8!!{SDaD?Tesyb?DdOV3-hO!GMGXFTg6WyggmGuTENKRC17QF{gTW^86hEEUU#yV|F@iTuLauw}Y%{)X?E(UrZ`~DgG33vmVmbj#EZ8fZnTrYk@vSUYYL*HUyr8{aD)_%hQRv-e*aVw}zattrm*9Y-9i5`qY6l4{S~2DI|!;^>MWt2-dq5kdC|AgYhBg&*22I#$=(v@xftu4`lV(#HGw_gNYL2ayXk8FtgMF3|3@OaAmmt!hV?}M*<3ZyeJSVa+LbO8vWL`O`=#+%{yF2uHu3LZ`@~Cv|VV%s9+U?6GiD;S9#SmE7Ckpg7%};L&Ll3rmuFZ<+3R~p>C|rtZ{6S)>Vvyfvq!nM~gc7H=T=^0uQ9C%J*1=70BU_AP1H3=S$pa+!W1E`#-oX&l~e#I@8}`eDj{L3vm6ro~N;+N<CEiasd)<Y7}fQ!kmW*;43RO1{Ywz#80$|9ZnAM8AB~9Hh(<Q%GcwJ%gLC&(vCd#N>v|I#y&$xQx$Fk-)(0sXtDI9>U~0<1EAC~CZgv+x7A~t9IZ82e{S|ABgv$T<lg{(D!*X1f3`G{WE;Hwqk+M`K(3Dr+a%O~Sg532SX@dowI(=C!uJXAL*BGg#=U_F7y*D^+KL&F21)_kMFb|PC`0uZN>$$YSXAh!bk19Q!bsEGaFC0YN<HOf%_nbv<T(Z4v@lrho=VffQ+O8vjys$gqwS=xsuBVjE|5uuj<5q5KY=lWEbk%fLXN<>>~qUI4lH0N(VE>61?i+4i!2ATV~ri!81$`4q2eljm9fsr2Gvwj3l9Lue#PUy=uxIZ-ao<^O(N#ar{7~4(Df%|jaFDwB;zqEMA8upZgQ#Ig%oEUrzF;TFPH;^HWZggaYa?vBf4e!gwet{n0}iL9!7-FK1@*}3d~9At4J<8JXw?~sLSjju7{Bex;!Icp|%a3x-~a4kC(?)f+1MCkXRiI%Z;S?GHaeYBPEoDY9t?<ymP?#ugQ_DYKU}y32OoaP_b7M0#qwM?JI&&fHPWTS<RFlnghxBXrS5kfs)y3tCLRKa|LE2C&C%^#9<>l>vW9E+w34up>3y7RSXslrE<tEaV1DbsA{E?R0yh)?KM^L$OVF?wTRjbUP{kH${yVP#JbuTSVNKK*O%xIPxf%X?4dnq7!=Z=J%IPfL1#xShZ%N|G0-!rQu0?bpR0eUE=0d#2usX54UcBWchh8GL|o<$8J&-I0Mxh3eLo*k&O0Yqj(f33xa_Z^d@G)G5B3^1%P{61KBBp|_&Q98p71iaR%03G$%byq<;gtX;wE+5I(#Pk*t{1G=ZoqgwF{40JEUffHga#+Z*W71*F^V%(qKhQGCgeMRlGjDaQr?{XSD+ok~f-Rwhz$chQX%sl#Mk0UL98YRoGc&_3_UwTw<B3aB^;ml7vDvmsvA<>Ma%GMspWrXuo07^#>530N^`M*oR;LiUnG?g=6XyS0FP@##Mn_W)NLT*}e<HCOLK|{lZ1SfFQCvF`oKTSZ9HAPtTok3((6%5fim+6VKU@D5Y1xqOjg#xMr7Jy~-?19`Mf(7u|$zcvUc?W$F+IHx3HG%ai^{643KLH=NUQMwsi2hB)8D-DvjVO-@bI=@l5M7D8e!ZmmCBZg2Ou*UM_&Qwe^m=m+hjuAA!|f|6$aA@MHTdXPv1<&VU2CGq}=ul{=6iMxyCFe6sD8F_NB0M&axS7_b-(!oEyTJ8``2p~%=LhOSe`W-V+UKXb9v<N^=a}v-Xbe|9X?-+hDXgj<XZ9F2(!#h_KGU)zzHX$4HaHg`rk?sLosi(A+a<OZp{c?HekKUn-9a>qh?<BM%0N1@x0=IMuCZznKLH^4G#eGmWyFQt=FA{W>97xaBj6AnE$eSviry<F3`P|O41_8+M!{J(k++aO{C|VszfddbhFPbR~jH4QkKDQ0GdqQJMzoNy~#N8m*K)#x@QpK#_%a}UYi%a-xJFRW_AMQ-xovYwRDlgFrwx#-6MXF;wySl$jLhqjM+j<td1c&4t1S?Te2bz|EW`50t^;8X_{ps04e;#{;#R5H;tg(a1ndFM_kM{#ZB&#4$TzG^#n?yo#PW0N<NPXZuHnxW!QJZF*zqZbqu^X6P0>G+1#{eQ>$&&%|H6rWVzL?vrZoV#+Cm1qJrDA{<1}z-@A(kj4f}_sp^twiA2ykv3Uo*b^K(_3P(UmU&{4Zm9e}tX!Nr7lr<Ts~MuwNa;pB4ps*g+UW8mvc@zzAHN1?X5r30j5mKVLD~L^BF6mC|G&?mZpXtLXMxsuz{MD|SKgv~9D@889k{7*<oNq#_d{H^M9SyB}pVkH}CPVPoI7p7j+bei)9ak$OOnVh$U^klsi!Vxj=`Wlc$16|uTGUldnEI9hokFy`ulo!5}({~|lcK<#MrNsF(ga3%Pg96v)yOt^x5#@&-TzU^f2{IJiv0zjO}Ui@~K^Xgg_9)&Mu6!>D=xt*q<3lxC(U;<t%frk8y>?0wPNYRi~p`#3UTYw)5O5(<)9#6Br6Hj@i%I6t0r5I{C3dArsohsb4u{zd`46U)cf_@~Gh$ZgbzdQekiZhvM@z5v1z|Jx}*C4lXcVW&$y8S~n^qtQM8O}j*Du2u<s8Ucf$B7|@)<Ubqcb;I4*{dogKG%y<A@E)g%x5q}pYICy1xEr=s}~P=#iZRaf{^noC{HWl_6FgR5BpJ5x&)kt_8Z|=1#<$2qjC?5U~lXq!iw)FnHTQ`5Q&!HWQ~7Rpcz=$`2cdi=XX(tP){YWw%U(o-sCNc^mS}(#Sm2d+gd*>aU)e7_zee^odH}8g4^sITMTRaNpPsJqoVUw`$Dy}3xYk>VeY|)=~h&j>id#T&)p0_EE>2<F+n+nDndB{4uOWqfEDVT@yKeWl)bE$e-p4r#Hn}tYoXid86^S&!`Zu&{j>9;>QNTJHB8|5$Rf9Lt@Q@W))K`T0J1!kY|N73re+G(zOR9iG#g9Fjyx)X>m^3kkMS#aJ`fn1TaJ)&{{;aKTG-&SP#CIcB&@{F6~aF71taR^Vj7&u>{W=^GLW$Z2iv_G=&za8{l_57{79u5-iN7jLSt$4Ju_R50e+gc9<PZ1LsW6=<0H0e#BX-~(XLYi#=2y5)e~JL1FsPf<+uY1>z*#sY92yoDl#$HJ5)g|0krYMQR>(E=wF#utz#88a}P^+!mfdy!6?h2vIv|vK|V(BOAYh$q{Zd9E~?NK>8(3zg0MS^6fxf1Vx-t%Kdd3x+@eWQ_UK5CiKrHWIr4wYzx+aWw??6iA(^n72!$~xWV)42=o-4EmSnlB<v0XGKTY^dJ?PsrLY2A4rY%?_Y0AWt&^Fx9i?$32^%9>FisF67dd6M8#G3Y@{yAQPRe94!8Bq+{ylah8OX9*=XjUZJ@)SaKw%+h=QnHhHDxSSq<1m~TUbB}d?%!0=HgZ(DEk+I!0AzF)?<6xd_m9-@;Q7US$3BC9e5Uaqj%%9z*+b=rqmW{sWwt6EjxOo4H_j9RDYeVNzXxv(%(-qnF@r8wYM;eGUrSen`Rj=7=5b%EFW~}KS*N#Js)D>zlO>{Xki&z?pfqr+Uss}ly*DC+it-WLE7PCbQ%J!}JgK{@tYJ*p3Rb0Mqr#{4+bI0XG-B>XD($^w?P*QG2<kE@>y`{?9}|+eqvOv#3cC5^3gExkAnXC^0*)=(>a<L>6U0*UQ@4))0@^}3ROTm}*-t(}=L~0r?#nh6{PCX0Zpg#UHYZ0~a@oDrpmy#P(A&44iVCsxz1E(CE_9ZSh~lbK2*4}}FaudDf5^gd;I{W|&c`^%H*LURu*2U2WXZ~jQts5=MQ|tnr>+&$mF#cIdV#|kHhJtQpEIs5X#v8pzMB~w&9=Mb9+Lni_ku%^IXcj$u127HT9Fe1mNrn!A7giywga25f#^tek5{rWOYs|{93UM`71ls(O1;gdCOy{zv8C3n=r-SvJ&moqjjSG4i-Zj1sZGXDhJ?29++IN{Rq-=UREXrIwFF8(Dyn5a&>p7LEY(BYs2^^3^8UW=WUu4V<dc}}@7S1BzJx|1K8JlJR#ZbIATK63Lb~06VHfoH(m4X(X-H~57LUYDtQfKOB=tAtG<x^FnV@c{9+Wty)X?7CGrB!Gd*Yoe(;0%XF0sOU{1v=-kf#q_c}v}6SGkGnN9V7#K=~}TOi{KjBDVjgwm|#d6Ep|`vV;%sE_seiN_1Lt0Sd9JF3WI>U6@`)2@g5@XK_QTC0sak@<)@79Pj>ypSgydo<^l&Ak|98ArDn4z;{83a0nBKmxCN{KOERz$O_p#9G<rga(w)q+fF{7#e;N&AwuX6OL8+pST2vmBt3)(p+@k_?Avm$PpkIpP)1?8$M-|MbgHeymMvMmbQ5e)=N$_I`!)!VU8mJ!YJtk$Dz8BI5F*Uax_L@?_A~BZ+=_EmpEb~N$xnTxg5y9!FEGK_!^2Q)$0bEbco!H#cOi-8X@DKzb(isKy!qbbHvz|6N=`VCpQk{zQRK~CVB#8a((i}mBycl|H_=s8;{3$G&e}gMpi|>FBji7z1qd4y=@@rb(oe0;6H_f;@WA@*YPO5m9U+4eW{~DQb(j}Hr$n;*3u%}xs;_HRsyFdP==>j}2%W949;B0IklW8l&R7!c+IIid$eNdgQ;XEmeh@f3Q0i%+Jm+kMr&2cle(?&vvdc9Fd}NtH(SV>`9tIalBrz`>6(#4)E>BH2>@xbZQd{Fwb)`~PXKyoLoHOk2kDr8_{~*P3h2W+5CA~Tgb!(NmB<BOF4aF});7+Ed4R9I8Igp=r<UyX~8x8TS<j1P)D(>rd$?oetpE){vvIA7YKMgwCa6KU+H*MM(iM<mcjo<{p7-LK@?*;Dy_5%3=K3TJ&KKhxUfN>#7Q^ZMs?OT6y(4C8MgTi)mO-lFf-(zM6?{6Jtj1JMgv75YQGHI2E-Qe+AqI1n;MY?R3=&iZiONSR9q&RnIUg>9{xTIL%<U2|W<-KEUAHO1-J6PH$4da_U<{*QVitE<TPH7TW8ny<G-TxmSc4Xfy?lreanMj98<zdAl`+s7QjlZ$?94hYq$=Kf*zFXou2g-ZJCzSRLHov#`VtaQ}dJ?6jGHGawe{+~TZ|9UZsYr*{@GR1?`0kmTd*1xLj+4qyVx>8}_uleil+ndWlkxTAZ}yf+oWzFK&AY+oocymmN=5qr^G2COOMK5M4)MjwYj@F|`HD=YM~s?ou4m;{*iIZ{TbcB0Q&V9wsVr6y%m=JUG$qxR+Ty4Iu=;iv(uYjcqMeb(*I?9Cb($Je-NgpAxJ|C9(gmmKxluZ`eU258*l6q*Py4zdbITc=c9OfGnL9I=4Tz{gG8W{o3?|8#4g39(cnm`0qQL~&OsR946|ZT{i=`49lrxHniZ6nQI8f7RVX?;);W1eO2G9W7<{ceWrOk7KT(l`k^J?=5i-qwSVWD4L*4x}<V8pq3EwUtCHnWSdih+?Nog^j!iK>RQ+n6<Cu8ajM<kosfJQzGYR(0EML{Lz8Z)1Z|8r6a>4ar42#sC=rrasIFQeFy>_>2@nS0}0IY>8zF|0voDeA{n6IVQ(SF-ni60ieJJ78s^69bnEp>~vln7=Ejml_bpE*uZX3z-Z-RllEItfDT24r7=ztZYf;}iRA%7EpjV2!WiW~_j9sHA2N2OmNqCzyVC0lRuN4QO~5MVni4xF;HbcvBAYQyAkvZX0+o?H38_DKz<9}^3Pr8zW}@1Y&LK2EHdAZea7d+%E%ln+(io>nWi3`4V$ikV3{BD8)d|vq20d6R(dOb^1xCa&=4o?t@f+%9C9ygtOuJyFg=w*5yaCz9$DAL^@zWF41c{7cT4>hfMod#jy|D)ls75B@a5$Td1%|_Mk1N@twYFeyew=|7FP<}Q$i5q75p6et6{$e`=CL!Mj63HNXP1GxiIPl#gmo4CAPMTin3-VJG~K&r)EDb}QT+r11A|(Qz08FwSY8ZM!WS!1;UOJTF-RiHBs%8tFa;9W<58V-<3?HScFyC8Fcl7U)ErUjL$U7GSjF6^>Di7}VJu2AhOxm!9_#G#gaJ7>nHcW9@imr;53*@}vwjvAO{6guWo!Iwf$^GH4L0$-<3sPxq|F&L)k>D!q4Yi0tAhH8Qk~v%Jdmzd5Y^FZE1f<TrK<w@4@pndV(Qb(E8SF;dSs6^LuWcou%a{_NGYmUGv}VAY*vBVRMb>KZ&mL7LW4_rP;8@1XSFzHtZD9ieO(a)m61yuRvw!Sw;)fce|D?!T2&P#%crVq?Wv4NvecKpXJklJLn>94F|E(scsLI{6k1*Nn847Slu0@!q#)CNb|lgs*{G@sgu`JC9wZ`MP-wWI(7>9TpR@kXfDba}XUr11nK7^&fTQgx27q=x(5y9kQ_~<I9s<+%#~nM0??F(jvrkmh=-OFpI!`0qfB$cZiK#g<8AaH!H?M?FFVweAEBeSRn`ELif+CVy!WN%<-P~(&fz<!qZ6QFXvtYJ4($7wRdXJez6RA@cv~SNSik_P;M+!wy6nQ+5W@L^`kkFZCG${+#!NDQEhT5Z4M>eTd))?gW)UjqsJ-Av|j2;kt(5tHFG{aGKlUe|=i>^-5E?*pG<PCs1T}-A+YpwZnOk=Z4vyPgB`W6TvYEa_~gWhF07mh4}i;#f@ry`m*5^OfpgxY_^Dj*9;lVF#|fvxSFGr~i|vVb`br-4Sph5?v^41*2D!C^XVegM#0MFFDc?QvjGMgj*K6fP7?WtEdLJ1n%)Zc0Cfj9S1pn^`K8ffz=YD~&|MU^19I5)iY;63ryB6$Zm=MpijlvAb?40~;dJ1{|=`2Ntjr0~+AK0S$906KPH&NHfAdbW{uh;HY#=4iV<>$C%fNF@98y81-k)w`J+Uj9~kQg_U)#U;zzibAJ+uh=HP85|Ikq+bebg7IbyBim@=bVebTYOgnV%p?W{*D<rZ?R1h9iAAT^l*XR#C+tFC<PfR=pWtGBFoXKJESd-n%UqxJu)J3EmvU*`J<ko0B-q@5NinSP<YHd>(A0I5@h>T+^?l1>`wweH$SQHZrvc9TS#cSP7oC8dRtWy%zFOCExWI|#BL;_b56BFCMpuRetm0qpN7p7CXe8IyJ&_F5o7-Si_MDk+JvfY}Hnzsdp3#21z&!fYm<Cko$rD$!{m|J}23cx^ne#sUCWbj!>BV$B%=A<^zw-}!)$?N`ea-uvKX4_6}R^5?ghL?OAY_3@i1=;l|aK;dYfui${ogyMWF>$}s={$4INjl#@HL`zvOzc@E?`wH5kzh^;su+}+1gjUT@kx<8x!G(y+FXL@Z(|6%p?k;IkC|U{=IR?||6`W%LHFE)@6NdwVZVkfxkaTqriF<KLd?F+D$SCt6A`J8S$(wE_pOhgPt>^Wk|RWLj@vSah^V&nH-6|Z_n*6{QVT&Of)PAGodTM$XeTyONEdJ(bRZANS0excNeV#3B|?&>35ZHcL35cSoqaANsv%0NkxK<NGn3L)Nh_%nxm1(E6XCJNFh?#rRid9jv>wR7?!&``gJ^niSZ+_(UL+V{M(K(W#4eME^Wou4=+c+Vx~MyleQ#su#;PXkz)C`5Vxp-tGO@+R#nZ8@M=dC3$7CWE=G0i4URbW#rj~BEYH4(Pc}|c}weP7pa`n;a_3<5iFWdj!g5H}ObZyN%_}E+2H0k^!!|*XR>|vn@Zkp|LfsC{x_{0csum=SaFiSt5>BF(w7<GNpHDlO>P7I>U#?{P}0toFfZO)FV$8F8t-o9(mcfY@V9vy3IX+DEwsBXSA9@RA!6#?)?*RMS~KMCDGb~nfGnq_>k+jGq>nZG&bke$14{Ma#kcJIXoWAmWUVSoPmz2@KCLw?-P{7=5)*Dm`x`TWl>Ke|WvpuhL+`=v{6{I(^B?b@Rv@{10}`0+J6?stE={9=EEtzSO3cJKV|v7gJ9?PK(g4#I!%N$$tZvFvtIa<|7#lAu3xl5~-sd)?meTXw&9@JR^YIh3$Hx7ZIx*&Mzo`8kfv&T&I#44*sco`W)eYfrY8-jJh|k$qi?XzAd?=ane@qxAPOHuH{%NB40dbduZqM=2dX2M)@A*uK4dkeAEm7&P}dI_NPj!)9h)`OfUEu{Jdy@j*WF-@R_pf#WAJ6x^u|^?0ICBoQj>!2^a42OSP13kspK7)(1=gK;F%nE?b!J{ORGd@P4Z2g61upyB=qTnLW>3Cxq38YswkMgt1>iK|AX(?t{%>f*-uK1wDgN<V8pa5P{Qvad1os4h%seH61OiKXiq6un+L(f!zu3Nv9Ag>pnXL0}LN8mzm1tm_(9p2Q2?Gi-hP-k9UR)*{Z?^9qx8(9AP-57c@sn~7ZWr0j$3a1i4<IU`gSLM5&?Oq!fj1kj!x0#L2)y?;M<#}3~ne6{{9nHg7YCV-eB+a{<W7CuuXA3u)o^-dzk23?H*-XNV<U{hqpqk}t4SJj5P|H-Sk=H87&>Rwf8TN+%u=nhHBEkql{Vu-~MrjHCoTAXf8?s!U18gHBGU2U6Li<=pzYTwt@yJ~{sEPvFiq?3h6R!#V<&Szn*561+63S>=?C}a(={SYbV|J{qiGdtXN+6OfV;&ArD;cyy6<`<TQyU0Q#lR!urp+e{3*<#OP4M<~y@$j7SYYW)JgAFojEsg|>HZ~j2MBBJ|r@PbXbWj}~kuv3&J|z3fA+Lgs1ZYlkMBM`eMr2NoH9d4}tF@?9Sotvm0D_<Z!%zSm9uf(p@n|p-$<i=S<URC3NR<hX1&Pr*NETx%h=mwo1R4VjfB*qTlOzDCddZi0oD+~zy2hPgnRQaREIRvhfGWpumPkzFsjEbl`!gL#^Zakqe;@k>P};wHdbA@J)D^;)IAtgQn;vM~?=kGLv=5P$<8YVFMp-)*u2{U7RnVN*?=FxQ8G}V+<)+$g5u<3*7)$_{kD@gGm@e=pL7gSK*C6a=k;@Q_R$$h(I$46W>z|d8`FI_!5mM-yVgo#uMU>X@<8SyP<h2O2N>$3MqeXRBmse77bP%*eQjef_2|20}vYMsd=}K>k+(LjH|3tcMC~drIM%)={AgjPYtT7<CIOm<znv$Rue_y@`W)tO+RyKidZ9)I(eHah|)ulopGJP9bm`jYwu3RuhhH3lf!b|ErpHXSMU^;x*rb3Qp)D}zO6}#4sFTyLVwJlm&Z^B(d+m~CvLICaNy2)m&pQmycdMieN33xRE{to)uaf6Nm;Se%gL%F*AM%*n%%p;*Reu8Mo7FH~%#^fof`o15%f&rOIRR4Tjdu0^%@)6yxQb+mch@S%C`!?fzI>zoivOi)FQ!XRr1#*7>yotyJQ|AY#=T${;r=dXogj@c5?A*|g<#nGf{1YLGQ&Mr=K&6es$aokJ0z)*JW1j?)i>a6Pg;@SXJP-^imr}*KJL5}3BMWFdECFUQOlig$K31^>cC^}*3LiP(>)QVSvI75zqGXHOei|MS>&9w3Jw!Mdg4q_s@i|T*mZz^ExThOQeTzn`B2jr3h(JWkBro;qXZhGMJ?h>4%kdjv8J$R12tLcGR7Rw=>uQm;q*aC)WjLm;!Xh=)z%ZyHz#{spS6EZj0Q%%F=D@9%q!zo8v^@X^GH5Dk_TAObTzq>Klaj!T93@vb#gi11${F^qi#T<8P8J&r2j(v~FBxin50Re4wu?60?tQt{o-jB={S)MJlZ6UJluS}TQF$vx82qX&1t`3IsnE^k<m-#6?r#M++Pbay+8&&~O*<}B0ll0G&msgc;0Gx!H8ZZ!wS1j@%%c(&0BNdn_^mTNAS`tNX}cU3rN`3ky3NeVV}zG!FNh#Q7A64@UtjPUTMW9jGxTthKIKoeVg)C`BdfMSmN`Nfg(g`qy&~3)TLKId_ayQS6FR0bUHf(-<h#Vxf`h=Qio_TL#Ez<n>4F7%{Q#24CMcS`#mtQ8j#fpFg|vjPgAo76!Gh+T*#gwkU0naXIm3KlqAC|;g(CsJ!L9v(LZ<1PE$rxB#x0qxh^8?QYoF>v#ss`PVRBBLjM{5zc!3L3@a4I)gdmwlB){^k`IV{OK@xb@TSP1&KtTWPDashLm6#BzvKEQK2;QcqXx6V~Ss${Mz^+LveH=Cdm}@YokwV_YgyC4}%p7f$Mf~1R!)HnF%50%7r@UfG&xPWAg+vP$`XqCh`zE4j=Ly1Bd_0o<|HNkSBkvx}bI5Qnu$7}8NTIFG^Y37F7~vJ`!!zXYZcH2}Qw1Dmrc|R(Hr_ZoujV-oUEH-6DHbWV^*hfmAin_|to4dok^&j8_e{lz)?eHX!B280i3$Uyy1yTY0cviz0u2F1{TO&t%l;jXG-U$Y#}aulvXeAp`|5QycL@1?)Q8rNy9yvql^YPMnIA#ypMe+xwXt(i1;Q_%ro`J2jJ~UOCF{)5+gZBjl?p%yOaN>kf4diO)<&!0rY_bey=Z$ta;EmAt6=?ST&Y};Z@iMvumeJ>ifzeBdGT8#L{;BC^mCmxz?s}?z*{2HlkzmG<#4DP>S*ufpB3+<t1RaNpA$T3YR3<QeIxS)8<Q>w(5~u_YZz(XaMKSuV6wU<IKzJatu-?b;(Ec|j*dKcl-mH!C3}+k%o=i?3NlpJoEey%@Hu(1F^WmQdGAUlq6CLeL0tIhv5+JBd-I;=jV4_f#;V*(2ui!KFrcl5v;QZuDCDg`9gq-G2|t4_R%b+Khxd76WG8B#zFxe^vGb?W$3HqE{p_LN-k=<<<2iku?S~{u0x*>W!hPONw&1ZeOlHx4$|e|H@;Ydkt+ea#@;2fK9Dv|xJJIo`rKT|zCVInx*vNQrFIaAz*iZePm81Qf;=U*paMiWilf#vN5b4_;B;|PaS76G_$Mp6ToEd^V3b=9n%w%$L>(kr~m4TF_MyqIJ?<|?da#QjHvB3WL50f#lq%P3Bd?UW=OOx!D5+f)HbdEFA#i`+_HP`7oIJArpp1>QcoPGAx)*s#!cp}atZOs|lam?JD1=S+Rp;<uNbvKt-8RmA^*{Oy6L0!O(gAt0|ioJ}N??+4!<D#D~ujHV(Q@%Z-23DRa6tlva4UcFmx5W8e-1kwOACmX+IZlMLKV_vFZd10g=Nl=-=Q1DBQ{W_N@$SeDtK|~`RPJ@Q{@?Oo<fl@I-bVy(`QYtTKvu-ZCNX61#@Mru9UNPhTk(&()iF^XtUkP6S#gA>*eYE`#Z4H^=^a}@;Sbs`z(d<Z;i8hq@%H1?dMN5rwI3-*y3-EP)in;Lw2(L%Vd}wv9cRE(DiLJje(J$=oe@H$=TGv+RZG0VpXAe)-==-)z|KZNcLKl~e~Yz>C-jqijM+H~cm;M6w=9bmbE<{Rq+M3~TT!idI!%^2>dR2yKoob`W^HKg6hkUgW8Q&d%A6YhH9w#YKT<#%*n#Ikn$vDLWd|(=&GtN4dXYfurXRmA0A&M(D+-*}d3hvpW13r=aoxrlLf#wk3=WJ)8(?EBby98CgH5R_rk?}ekbO3iy87etE8Ld;tYD(Ca6JACUhY|zp)UW#R&Z5}EQJ~SUyJDcU|9@K<yjMM_JLMKRUwQb#x4ud-R)IK=;LfOJ*4mtvEq(Ll|R-JdB+$9DT40jW*&1pP%OC&^8igv^-sW>PXB^%TQP!xXi1dE?tr8TRD{^U>u=M7;hw@_>te+y$p-o_hG9YjV$Es`{1MKu%AE;yCNwF?6oL{nqhB(xB`R4Ew7?D-^l%ixoZcn{sR+dtI6zicA(Y5S;pa^uc=h30L`Pa50q`sliQX!Wl-*(0%qMTK2*$LO^LJrtEDWuMM9u~x-$RfozL%2|mb?O~eNT!g=uT$>8nS7$k~{_CN9iMQZdRjxzXO#(=GMldwn>>mZ_h)M#73MzYn_zq5s(-E9&P0HD8H`|PLJ~~O#?lb8{YSBifZHRH*Sq&0f=u<mSk`LJ`ZDJu_|{8kOGs3E*rVX#pn@C!AqfTPhk*CGxo{%P2>pf!!=ZH-8&~VoWsAfw>Ry{OtVDerWVSh=k2<&-<n!RN67wbDW2qST}V~s5vrafToVf&q)c#`u^oBkqL(%by;+|%<qfwpn7tCet56Wls-XDK-_tc4LglkQ3<3(+8~hjAo7m{Cxr)FYQeq$jkAxa?5Xl^)|5NuI{8?-$uh`$KVSOoziL;@TJo(c5Z%=P1Lj>jIn~lvdh~vy>dH`Pj8qB75aBq4SzKMx6`Y~JZ?ub#tMSBOsOj<(GlALo=W^YNZ!~myaQRm4(lj8ZPNP}L1kamw1Iu>3mx1?n%PXm>dPyx99q|`Z^nn%o`ZV2>3ckZwZ*ie99H}OZY2a^`|_hx7+oL_|3#I+r!_A!|wR<iPD!jUyYSccTd0x(!Fzj$;hX+{CEJ~9pz;=2dVwbLm?e;;Yd*+A@#hW)g!_bVbP9Nm(>dOp`+a%H3ahhfW8CIo@WSXFTV5lWWVEP!jtV^Q%nd>bhE*We+<dS(ak0~l0mso^)O-GL+mSPNTfV)vTcOE`K0qz-9a4-skck78x0DpV`QOVVyi+?;2oJ|hnJy{oKGLqE7PM7su8%aJ*|vCJ%fvC{?$<g3?Wh~cD7Zc>LCChsiiC$I5VAYfRGo+PcSZbr2jwh(Eco*%lSw{5u_ijF`xE?4MwCr&*dCgshwId+acraa#NMc_D1#5J;Cr3X3}>L;)x64L}Ef*OIt9q%&T*QGEOJswuGYxiG4vtNMAfQdatM?Iw~yZ}MV`g7a#xf4ip2fDps!v5JC=mFh<T#q#84s7;!2hv2m14VKEr}a(t9VB3;l|b!{%L*u^nbbFtDnX{e`ars!wudD`d3%&l!Q*B=d}Xwk<D8`7dMCBHTIf1~Dhi~K#*NFalb^M4m2~qo+L2%hLBairwWp?dE5(C`3X%lFK*6gF!IdAla<-YSV{0RIlHBpS4tIOOz2dmdSzR*C&L^1Yr3zWg#5)#{WAgG)sa^to%d#$8g#*>b#jb$f7#ta2vn(!uB{*pW2(EAJQh?Wm7;Tb|%=vGW)YsZFjOoUt{<=t@1b-BzEKI)CjFAfEQeCu;F~=Nw%>9KOJiZ4sD7<6OH3a1OKBn!~P>UR}S_f+AklDH2wVeaZNefMPw6i5%C{L(KDC(`+0xSs7R4xmu;CX5UT>sH3f^GBBfI((&7c2}choEkO9f4EplQPn}k6;AHce(fH#>c*R95afV+&kqhM%xy0Ci*@VkK=T+jdaYJ@V%aH(ud-qfgm78kdxv8oB#H(q&EwU^&<C53N>;f&76>r+6HRy9<QedJHMDCSnI_gGKCN_Wd6NJ=UWe~V0~*CvElIv99vWGgtY;0Y+WttC2!Xq2RG6F$NSVMU<^e0Nesw8oCuMQ_YMi8lkkDcyIZX{gd$S85t3eKMlyQ;Y<1=9n7=3R@KOh;WPtl1cmgDw(nzH8k-oWuZK9$W#rMrABD4VA_31{b7F%$rz<2E2VOs!WK&%FiI3`LJVK7ys4pk7{QVJ~Xw$281Ob?0&0LPm`d5XC}KRh4>tiDIx4RQF*dNRwhuycl0zm4}3>nS7quBff5ZUfbeA!H8i05XHXm?V27(F5BHfN^K5F%Jfu?~SBpgh71}{Cr0+TI|8#!J4nCN=X{C0{s7CWT+*|tdUiJ5w*Em{JWoF$Tm^|an;7=St1ZNNU<*(&=G6-N84x(k+off=MDIBNez>Iy_f>T1cbVtnnW=@p@r7nnal+OZ(p0(?aqtfO{Wn#aEY)N7Ei?K9!x<J=ldpXe8G8uAsVB`azA~9)6)l<6CV+kFdv*iAUR4I`CEcq8jcBTERK(u2t3T4+0VYv8zYyN-*uSysgaizXG%3H1z(T|8qcm;;dLy78Jxfd)N_6Oin3JKL{|%_G2i0G98i}<z)tLwD1n=yd%putQkzIc3JS}7ikh9k2XY3}P!b0yyl$S23A((5v07n`oo8$!ZA(1t8#GT)xIQHqKIYxBlT$GC-MJB>&R?_$)4Z-B+h@T*4NrJ!#FGW|lyEhLtEeaPrg$rhhg7mdYm*<i@&Y!<+R}hpLOqkR2Em_aho4N)vr#3VU{DX~iWRqyxxoLjc-#x~=W30pWgaFBM-B{t*C(DiHg!oc7Rmv~g`~~6YE#f+$r$!DGi1nublBkI!1yx4{p5SZ1vH*>_BS=Bq{mYoE0z}@>WBCWx{&!R_*0s36kQz68A5kDDgWcuc#TZ%Q9@xkDlgvC#;KnyGV4rGW$0x^x<e7OkFGMx5Uv=a?cmKkZi&2ymthS?OSV00MawX5QU=*Dq$?UjJSRwSQB=zzxtV_Rua)KxiW?k7pa4FjR6sFy<xD9@(z)FPbm%S}o<qZJ42UsWjbTPpiN1oHUbblnquTc1V;}waHwNooRbR@i!JXKaea;Z{rk=s<CNy|S-|$r$$BkTrIh{oeE2ktd90<)BHaOfRlFx&VIcb7U361fhG%WF7+(%x$F7YuN5TpdPA0k|M8rY(&u{q#MlMb+4ztP@k4>rmM!7{`8=Ca$E?#qcXB@b8vZo>&`z>EK5g2qQlb{iiyBd$XSGY>GoEFvXn`$^18_c9vZLCM5YgZ7<AoL$v^b18JQsdtlr3R6N04Kj=uSJ(H%75{GiO88F_XuN=308<J|1{fV_`BN=O#L?yHaiS<S-MohPs}D8%PP2_SY9GcA{0K<Yw;_iPKJXOvz#OT7nO$k6348_}9LIjtZX^X6AfuLy34)>}E@ZhuaUx?vGURzP0<0B(3l1#4B*4^>A~+1<w4T=!9DT1V3S+LH3bQ7C*HZTjlaR(sC`G}=KpAh_69)e7Y0|NLTiTZ({H8*dX_$n}E1w9KmP@Ma0kVg6WnnVCjFx#LfN)b%v!W*L7vv6s1Xn8Zh06knXTv#wP*2uF_}1eM@BPJ%?VfE~jroZsOp||l19|Pqbd)}ppV~~`+n(`Nx6(B}LJ9cHLVB2)4Z!N{scX>V_0`d42<}O!I1H6@KJl|oRF*Z8D#r{!2cVVrT&hTB6!f<>we}I;zu!uMo-&x<w0s4hjOjwsaUJvt#irlEA<g15xuGmC9c*X`Zp^e(n%suH7QP%cxLqw<FRFsuz*?BlxzOSpS7_(9D%|iLBLR(dLQK3P>Rt~F*nPG3=&G-4kSm@+mk8j3g*4BS<BAY&OMf)Z8I#)LG;Dm`_Sz)H-|qAeMi8UV;l+=-ex!@EBs9&>0Tm`4ZPEuY{s>mSf^7jt!e^v;+QG;|HX}UTVlT>>RRjF91wM;6MK=9^35Z@CHl7nu#A2K?6Lw^tk6b;_U;m|7*VoAIi3t+I%w!NSpvrb1m3}j6Bm&BWGAYGJmca(#%&VW5aKkfGq~+mnyfCee;?AnV_}!%0SyzC77S7HNA#pu7)*-d%sHvt4p~s@EOc>~ij~SIfi^31;`V}P;Z7!<x_57MIZdN=Gm}33xvpe0;#DDWiroI7I2#u8nt3Mj6vgvy~xOrrhIIUg4^=O1L62PNC_CZP&S>Xw~%JJ>Vm1>Iy$Yu=;sv{Vl)IpJ^mcTa6f=BX7Q1wvAONf5w1|RE<^Ap-6f_NcAde)g8)o?L+e<n(M^I=H=+U3*%O@(>$%21XczT)r`kebZTm>T0xAP^z*@Ub-uAaHEI_CkPkvAsRr5k7bh57AwI=cuAhO^dmB^C<0^EE_5WTrj-9ca!;H0;DbAMPd51UZcD8I3x=W46eAPPBWTN$uDs3`Uol31e=P9R_76N_#Aab$rL3gaTFzxN|H3=-8WIchQyRMRi1vA<UjJSY9?xQmZg-rArd1*SBmLafL1>|D}0{p3=Qt(C!(8pp;@faHqXkWr^MMB7oHz4;bGVK_X*=#D#H_|^>&1gwrIpLtBb<acyL-So93m6r>iwf={1ot-LQx0d9;)lTn+0lH2@Wy`a&j{T1}Gd`XXm%JA@z%$!5o87B-E+T%=eo>VCD#CtK<&)SA06@r+xUIgBH9YZQo#o`Oo<9g(}?^-Jjf1S{R(XaO8@4F<=#k{jB$uhPwapn^S|Cz{>XPlhC+L8_tLe+6#;S}RvJjev~)0yjeQ{X2?^x8yGfiD4-Zb^W!we~}e2$YZuy>>E;@sD1?!=u|9WJ?RJ{=UjY!@Zy>hDiUVh6j1#U$xMr*qXps?Q^F2}m4*v2S#=%O+E8KloXp6(z)Y2`b9aU>Y!;J^dDMmvgop}&Z1w=EiP>q8rwWRQp^hQzXKcpH@~peNeHV)dt*G?$L8x2W<*(Sm)chEA%d$gh6!mX{-vNMe03e*5q>cuy2Y18PEdZi3LEq`eZj*4Z8Ocl^u8Q>jh;37<ufXt7yGAEm=$K%yo8=_yxRn9q*)$h_SR6&mn6lBAurXb3;|>G?cn*+x%=J=l?CxCiS51}9H6@I?n)i?0tR|LU{Ek&IgB5cPgVZhSp2AgUA8N>%2<Bx%diKo|Z&hq(Bajk<XZGWRjD!<FU2CKYze^RVxl!PWGe0&~kI3$~(LR>$+fc)w7GPhA>}=g9#!D}x!w$GgI9Lg)PjnLJR1>)~mzal_28yHQg;3)(kun1HfSygr1c_)tYMak|hXFza6Dl?>p*52=)t4bD79n|ba~*+eCOQ=QgU+e2ucxRu0*4Gxhp6drtS3!P!>c-2KMs1tdrVr!i{FOTc-S+Zm$AU#p}NVWFkzXrsA9T-?_O#~F6Nt=N|e{*J`od%bQy67JgW}J$#i<7bjNpc4ruFQVdWrp+^NEJZA!-$9!7+Y79vDcJwzGa!EUkE>>=4*-3E*HCdN{yhm<5`9sQCk(*EKp@qzx8GtC(Jtue5`V+dfe(<B)f(LtFb5ix2WVI**v{Ds-Z5f{_{h2vN4rgn2w4S7?ypRterGsZ!QiysF!FjQ(@WNr`ccl?Q~EsEe`y)!!!<O~7Zj)!OdwMPpnI4ZX*w+&=?7KuvW2H;!djABrVSHH%JQ~7C>evIL5%+xgqflrkpcUHq9X1^N!VQz9G(F}@kI~REk?%kSJF5Ub!F9|O|Bkz0Lcd0F_Hko@OEHUlQ@G!tLFq!Di@VKd8%kR70@H3oY?1=exFDa`+T@SdH-jGf~HKYKq?T=@9cOC}{<tad^AdNQ>PYCi%JF{W6lNcQL6AL(Uf+9@!+(%cj_99ZIM0mEB?{nvF16Rb4l^SN=yFG|~x2GJMA+gGSTCwaGuJP@1fjv%J<vAuK#KWnsPJB1asW{>FQLZ4UpfC!e2Y1+!OZtrD^=7HlC)~yM+)(Oyv{-Y(;Lv;3zUAEf?=5Rf6e!ivM{?f!@4!o{>vj_UqG$9Hx3F1+1HPA-$N~9*(l8J1x@S_H&0es4E?2bfh0rSba+9*;_LLei-CDKuga^Ed1j8Rj2!<`x)_4-NFy5HcT7X3Sf^SsRevZWKrM@sQsjMNY)eD{R6M*AP75mBZo#NVMxm{awUw+!6r3sf@I4?0|9oYTsOJ+MZq@voC%kYu^h<bLmRswc87?qn7D;G1Isvy^=JX2DkxE|gVJd_jKteQ?yvd-J5Tu|sC{(gMU=vSX&iJtdgK!-9pHvl{?>(B5$Z~<3};UDJ<q{UChPVJbOomQWmIy>At9;&ffx+NJYtfK^+=9>MwD23mt%{yMeR|XrYIWgvg)58mknWFBZ&FuH6*?bSKq;)0{W^SwUvISdpJP%gm?8JJ>B6Bp?LZBJz)I^(Stc0T%eF$qHluk_y4z1|!Q+U)6blq2%J&`t65+RJc!0{@Pm+C(R6~|XD8Np8z6JIAK7zX3GPH(1%(^ctq4hx+0x;!;{zmEG){DDl|ul~iixUAD{%!rH&1sPXGV~r>AvILa$?ZbARNHWC$P&AdF&EXleqqz%%!d8`bh(5_f9ywZ6<ybC!pbo3l$@jA-#CaV*>-Ch&HFG2pe6?0_HL~R`d{f=$%ZGJl3Y~;<lbL;&D}EIp2|0>Pi8cwII5#I4hZgO|rT;&qlE4A*Qb3opT}+;%s+9BzDwh-uFP`yq^9;Uq<wdFSnQp9f8~$`N!G{{_fg1<e*sZZMQ`tLGslbuici-kJFghAb$WFXP51VTmgJ&GQJ8xB9Q0h)L=F-KH^1^*D#;sJ393~sU((0xXA9fzR=ZAj^sD@s$0ypn(Q46YN8)Fr};+<$N8OJ2Hs&i!EB?)l^Fp{bQ{y<ai6K7l9c_rWclX&ibr^lswCJVW+BXNX870DS`AI>s)%^}pRdZKLcJw#Qa%{{~nalP&Y9c7rxBis^GgnT(exkfsEg~*G;dgnN1jxeG>5=Nm{r;lrs22pM=x@nL9p&gRKQXZN6V<C}PqWF?kRY7@zYFq(No7oJ8Rf<F<x|*g0Oa8=-r^qGLn_l1pE6WQ%9QSOryH{y|ycD5-NTwe!)_EWB7}T<{q0l84De+|pc=Fkh_t|dIDmw7ElM`xu5~C55=U7aMdc(*o5J*a?BMC9Z2*<8fL67lw?PZxs+n*ki`;(?T;fTPTw9Vx$Ed<h7DI=hCMq;^87}6&s`$mWbrhUKt0f%rcpv@_4H#G|8FAy^_-8}#|Kpt`**gJymic#|%QA?(0a$4bs7X~{hhYkROhS|f#3y&{`A%d2s!a83h<sNItD&NHgVj>0l?$EV$o<j=20%>MpLc(Ia_fx-K;ZGf2L5d=bj?Y*>_&)_xQsO|brbsKAS^s8D)s2uh_S4b!x+W*RzX~9hscUaHeX~5hi=vn-TBK~Z?Y&5-88kMeNeh9Mc5oa>e_3}C3}EIRew)qzu<^;wy6B`9p&MEdCWwqI?I{yh46>kG5Y*)n(eu}x_vy7A1swMKq<KlLs(XqpVbyQI09GPPKO`O(i_351)BSfN$HJ`uY#t2ty#Qhw=$WPT^G*CT|92c9gydP}!y>BzXdd#WJs69Iu7HBzVm^8>gdd29WM>kTz($ml{lPtFk`AuIC<%G^fA9k@ppuxb3(HR45NM?S{FvggL!WUp_=G1nDL7>8D=*|9&nMIHO0<e(f@@|YuYjEj=P^*$V<0QumP@dp2&lY;oW+{m5PvN~mAijSrS$l!BQgL07%!8z(JYwfDoC-BFxX+dpDAeD1OhciJcMm^JrK~6QIy^t!z+jxfAf*ct;|AOish6MdB05bWz@W!Yr8nQ0n;v97~BxGjxH~cx;IKrk=%F>Gi29y{1hj}SnMpz?{G}DcJ?fvA-OENOaf#O*6vq0#ia;>*EczCY<bGr0);lZ1{onU;M>^>IHJXO5efB1r9BTpybxNmQJ?l5%HW@olAm?~fL;hCAT2kE_AL@sbqgtsM-B(lQ!PsBIH>U5+Iik}5cv&Acm_FJ0LXrEiO)A0v~nrLKpXkK%fGihe6yy8v-jfuDlE3o1$3v3Dl+woONR==;5KG@Cv1TlPyGm#;cwL5U8f7)<Ig&0S`Mh?4;?|Qe@9e{j-QBwU<-k>IYZ^4qlYQV=O~o@s8_pn2UxN;F}+?gHal6V%x>yHfip?cS$heMNEi;?&~X6F9IntV8nuG122*!wOwc~SCEka|N35?01|Nok>5k)`#=-+((#7!WG)Z*3<OWcYFGx^aGDIC8;GHrw#7HF$Nl0_w4r84W#+MDxRX}1-1vd2JyC|rQwzyA&yeuXzg=RZqomxzCJQtIct3Vv)v1QWzJa=L$*A0iq3-O|}g>wdoK7O!za3ituE2lVX{b_y%`E^mc$wgSgaMgbzNJ#qCBMRE$^*RL-esUdIcXwz00Va=@w*HFLl-x9m5LBf<guyi+dwP#N{UXA><8*Ymh<+HEN<;B8bXALKHRODJg_a@y=*Ok+KgUSF-DXo0*3hikn*%$6pz?G1>Ia}t_*yFFhhn|8=dhBVlI*<&HkmvYM(F<LN^@j?8_Ht~AsM8Md8lYo@1kihjAq{>EP2^y@}}Ha=uNif19rhbZyHk}_^q&QbP!pjQYJ;kk$izjdBG2CHNN>i7kKmtzx9PTUH=5|k|W))-~5yP`FaP_YKCeo)NsK7cKe**_2o$t0?{nQQJq#l`otuTuF{$&d*Ng;2nM*unWp(`WvX*IGft`qi-Gh_TT7w#Mn}2*7`%gpday<y&Wg-eN<-`yJ?<$Ik{y7j&8mRth6D=SH+h<ytRkO#O*%=jYaAPmkqP3eHv%fwj*k&xCt1tAw^ep6A_(!Cz)YZOG^8x<-V;Ub%JRu2t;lkgDkS-gVX!swhXkBOPUg=(S}*UJ!UtlE+9b1?T~Pmi1G-Uz(NmTNwL3nV<qr^Erk$+p?0|$Y)WRZ=SOx8XOlRT93oXDpj`Zr7;Z}gJ!n44p(J2VKbcw1qlsq8Bmn;!Ex_?_)Ru|Lie$YN8H)zDRsX7SaWwlIv@Hzi;obJq^R@<OdKRgq7n}2&+JVOkSh6_x`;U6Mi%lTZeFlLAYg=BQVO}hpSgJRn4;Ij51v$ml#3@DAk0*i_YdAfBtkW!F>Nkxy+yg)LjR16_h5-cu<FKn|$RVAIqp<(a#^zqWkb2`;;hRc-@>pOr1%#fqkl`##vN^3{ZszV8)lg7Z@5nIHW#2Ua|&+RHIpb=o@exWAwFSdTsaPge}!y#8qcD$Ogu}|C~m@siXidoS*2s6=$T@m0Ww8ii@>BLJUxTBp7P<f#X`5{%OCr6cD`FG>OHBl@hL7hvbuk;JG%0=CDulPyKYC?2)YT7`Nd00k{j4ut_&w4cI0FAgGeAi40uvXjBw1b_~;~Z%)&z!G_ed6?2FDjm`;WHI=JP5C-&qhemQab)6$wBErk!fBwr@v_ufv7z`PoG7a77CibUli`m4C`cnHAf)$!mNh$uPG_>?0c_!&sV>kou0w^tYJql#Gt3!3bmvE@^ic?_DRVCpY)VhQt;unCT@u6)<A~~Kodzk5T!dkY%l^Dh}`T-f*##9W&QYfaSw|iLJQ2Iu;e?gP*0X+qMMaAk?~Aa=b;NpIrj=fSC^_HvZ@RAtZN4)NL7<WRu_D8Q#(JbK={>-z{D}o>M$geG=%tbbWch+6P`T8%^8w+=K*LO_|Kmq$;8n+2t9{t2$fLpR8yDo>|FOZv3<~ORKSyWU4(2<0^>2`lmQm*LQrSuNVDS4YiHcQb`IfJq*c}b6f{zR6MT6_dxxe+YQy78f3FNU`cN}&%fnD$R}>acuJk+ex_4>`YrgaJCs%}IQfufCyv&qGbeKE%JFwk(|7z{xE5Ko1se(if*pNlE9QwU#8ht1622ps1lyuL}up5Z5hI$3ds>LF-pu8-$UvqXNxtk#Pq9m|Pv?W~EG6kk$7;kl`&KWy4lGej@Q`2&~F|$6gmU?9|rej6fSRz_B*Tft1%-BpTkQU`cVbg!BydQT1;G`wtVKYMAsu`WW5+FUt_lH70e~FFE^_0IZXNu{QOH_bvaM+=VH_MS~XaFgP=%b}B1~|BM-hrSEE-w|`7XupL@ma&cqDl{|g%||H;Kg^qx2=N7B-0)}li#~>P}Uh_6UP4<43NRcb~a04!PpO@7fVQ<V1t*my}+hX8u>uY)FL3nSKe^PBK&lVaby)=#(6~J^MKrkOSz4VJ)$=&nRbMqmafa@K`1<-b7$}wzD7)U^HY@SAk`<<j$oLeaA=jW)&pg5ntJn%rLgx}ua^C*9|UynEZbr%9G1n0@vKt-CBRq?d5fkbJXn)hIMRvv4f@4FayWqmU5kV~CxL|;+7dupr;76gFLA2sub|aeWapgeE1O~riCBu*jCUJCuZv#jK~@}52T59Jt{v4Cs|7~~_+X%pBvE;axKq)KAd3U1BO{xeHzV|xZJ>T?Vm|CMLcoR`P}txVWV%2&3pS#+E-#QcY=iD0Cd!`_T3AsdE27>|di%|pGFw$p?UhgjU6q6#s^wG23utG}&8&7|vF}|a@fOGzd=>5xsIwbaXfV-EYUOE!g-5~7s<>S|!yv}d!=d;+&z*XCP}m<*7pJJIPjrJgItJV%Pjg4ZpPpBm@bz(2f=5z?cx&A?6`{x*NL}dAOY5diVI=;ghXvIl#ovImg1QJ{9h=J(V0HIw88=6OV;y>?t!?W4ipYWGG*%kjd{y%o@yGsm1#m;u9}CcR;dG}Xo%((`tjy9#w6K!zM4!lHyS}Q&8;&TUYA#i+PhQFPyrMe5vRPS=+EyiT0K$LTV@{@ODPE7h<P@s|E<YfZI<`qWhPELFp^)-M2A=p)sJo6{H{^MOoDCv&mDsG$HDDOEm2obRSi@F%tcU(zux>~8lw#P=^a2(Nqyf~e-!9IwiZAUFlX;5)EPlafk9D=i@{1T6MvUtAoFNWzCCF(>Qy2NIbZwcKt3)~LCSY{Cb<dSFIL$7o*_c<j^&w|yA<W=GeY#DNK~45Z?qI@9%~!A^prIFQ5}4cwp9muSLMRDThEZWOvyKllg7;^6GN2o4JQVH{tH4nj{1ZE^HSLru#ifnMa9F^&k7KkoO4kU%rL?xxb3>hW^tU*k8X>wRir;$)3w3n>fSwYHT9F<BOptm4dEkYUsZq&UfW?rJRYQERP^*wL_@98ECE63R#@$&fA)|ognOdE4r&)<WwVbh)dBn1Bv(TuX`BopM0}f*x(dhMnAYPm&r_rliHq~>tp<gJhL00MynUb+5fU7LQW%r3hnoguYTh2dxY)W046qj<xXpS$)i8Z@aLEfXLu#PcUqZLbW92(iR(N7$1TWMftgKUh=0JFsxsH(WDFn@WC-J8EsT&C9+>(^YyUjuRNCVZ){N{95VL)y|LmIJr(r2w1E9Tcr`uy-7`$xH37&hLu!zF2BrT0Wu>z1#0&v)kmTqqf3;Y%$tMR70(A#`DGtTY{s2nc@=?YoYq4;H%|-2k7pV2zLsuKF6Wd-D-?7M&a>Uq(DzVp&uIKQf`Mw3Wy7GL*RDMnkFsvsQNL^Lcz#{gA2E4jM~)gaAtiN>A%nfy11GFEFyo=wTMFASk2l*=<`A5Gx`_q-Sjc`O)4Kn?W!~}QRJKa@|9^dLvjV`G3(NxKM=O}tSPqdRsomT!k))6PofpxjXgP85b1Z)m4$JgE9b60t-=K1JDFFvm&U%DSoQ3=RPwld2@|w=OHVWsT)I}*jtxyk1s4kR-dE}+mWcdhe%PO5A1HV;<tvYsBh^Ypm?b5buf*BY2s3kq1QKU`f#L*EC$;HDkPyUuPs=XJb35=xvF;UFh^Pp^hzlaWo>4Wv77H@GoUlSP;Iv&pBTg&iX9+#OERr^5`bq}~#EZM3Xz(mY%%g)r8JLp^4Uz+!G75O{3dW^8&Ec<RnP!}spi^VC<za&~lI8l}j^&8JUiLFI<I{6DD9FuRD-g3mL~6N2X?R-3nPLI!5tgxgNr%2b+`Z1_yf|GO{h1A8c_WhNW2ng9->O$ry<UkfTWODiI><o;*lm5Ics;}fz?}w(T%p3)sJa$8u8_&!fihf=-92NrV)Oy9XTrkU?hNV?p~rU83lxU3%(jIcg6o08b6t!nyw}}bDiYa*1aG`PVJ+fKvLWvw^iRHERxgjqn2wNp!p+_TKrXP#X-evs`%-{KF~4Ir9;c(vS$U>%X1g`;Rw=_sYt9!V53ixH?yzY-KCDRB6=L?hbHPfN?Lo4aHSBzJbZG9WZPNl{xPa{0ErsYuIpc*<nM=PvDF_y3y9gmp;Xj`ZCUAk=62To6!vNyMtX$s&U^UgroV`Vmnda=@Mj&zH%65~cYbTQ>>Lvg#Ss0BNSsO~t0mJmw3G4jo7GFbGrzu0gWI`)X8m%Dw!Bzhiz%r7g&w+8JOnFhS!f25(cLMKK8cM<JfYbX7_+LqhUiNMA%&n~(JM-f`^!EM%e#l;96=Ej%wK!0-eq_wqP*D8o<<HtwKG3!6d6zOo-uPIME;lD^4250<l3$}M>=iJ$B_`uA94NbsIu9X7BAm4FNplt<>s@gTLe|JATfByVO9Gd)oN7sn_2?4b7-1t?oD<@6^LNPJ^jpISztXogYC_MN+Usq>nVLnLaYty+g#bq<iLAIv6%VEr78K7q1g#J17LU+~`bW8eZ2F2yxgNIs5SIabOiN59W@M=uP9~S(=uvA9q!Z^Pq%9EP_#2Zw3c?=;L!$$h-(+b<j=u0@R$5iYK;xTY;6LrDYThZ%$~>lY`Zj9KO6$624H~n59M%Bf4haFVcQNZDE~Ux&(j9fI_pNq7;=^(ALl}`ooeCTKkSKMAHbxqr%D&-1HI_8f?bRa=+e&ia-dJ%$0pW09&G_wqK`*s9=V4cvvAL7k74`$?>kZg(Eloq>9|MBEQRj$PW?tkP+9s8_#`yxg&Sfq$yE7p%!HpGhvK}Zxw(Vr95bc^>xGMM%NbB~z$t3UtIOw|uLT=&}SaN_Ku1NYG?8T0-xyxw_*OtWZ`c@-l_{O4kAh->ggtaSb6Q$e-HoQL1AUc<Pd5*}KY*C*aJNcq43KgPGTH*JsU;M7tj)NUkGbPU9Nm#5u>Pb@tLL#a)-f@}B2wI%(^11LCwu@)xLf>eUBYEU7Of~Qyp<iMm-~QVmJT}lOZvlgq;cHSRaz`2H6jFnkFqO$w3-F!PSbCq3yMmf|xl~Mi0k)(HBnbH$pv1Us-m@>kXT+2s0avve%>Ex2Zi(Q`N1YQxAUTtXq)gktwp2=V62qkqR28cHs*^Jq#Xlgwg-rFQpdWlQVv{kyLfjyPhNWK~S<eQ2jq#nqB@}~f5zv&Ocv8x>m%=A>Ky2Kw{F&Hq0MTZ9?se#r_FLQy1cqdI$zaM0xbPa`+M8`-aHQjuR08Lh$W641@{BKv#(-21w5wL3n_8F9Mi;k<)P9gP%YmfxJOYdDmW>uO%b0Cnz)8ZE!ByBi^W5Y<T=cMw?%xzyNG(^6^l!D(&IqSgKdEJ7k&Wm?s-?@W=jtijLS8{;;+BA-BK1HsiXAXjB<-sjOLOC_I5Jku37>%Za#+l&!ur%qEL#OM(4_~RwP4OYIY5Nj?nrp%zMW;oQ^1(9N<i+4o5DWD0=KBAPF{ln2-%{*0HT6>48y`hxzQ8kV(UToVq&(m?imfESj8aYe^{Isu+QmHW3LK@Ws8YGi)g723x!JfYL5i7Hlg$&cB4M4-GS>C{pSjl7{|vitf)@lhv(UhE8v{&1zn*vc`XmKi^a$!RruOb44Dw4(kO5t&y|X0o!o8GSU4rx8vOd?^!W=!9Uv-$jpD|Jlf_Piqc$SIR#sBG(8-S{R(A5>kmqKVDvZmi21!p!Ydpy{m_-eQwZ;ktm?i%%7P#8n5XMbLuK{o{T)LwzzGtWpVb0ZFd_eCSCT|(l_gzgVL>742tZCE#F@ci+s{iC1B&Ugh$7@?Tklm1;xS>0~s|+=}$xvh_$>7nmU}!%!GOks+yFL%~zN{VdTk7Dxs#cg6_^%~5gt*5zJL~%3l6|ou*&Dm%tYO^x8rs3&kiFFCg@L(U`s7Sm16583DF^@2pw?+MSC;Rx2T@_7C()sPu|LJBg5*1C&URzyo(x;n01qPGNy}CGERiaqt_l5=pXNZUI$MC0qg#=cCsr5Yij<8lTS~gC>pB<+Ha9Qt!3qcOM^Rib(+KgQW<6a)1I|BoajTek-<z7T2>+UJ1%g<5N>cQPQn3>5(6j+R2*2U##Q7Q7J*&T=(9f875LN@l$kd`4Ss3s-NDXppb_84~jIEaFB_Bx-fau5CvE&*D?&5b;hj=t`)KOCNHY+*F&%6V<KcOs|Bx3ICSYwBv#gLJ8LUDV#kS@DYAhHzTR|8u1;5=5^Tc6V-w@QmQku9jlIjWzf53SPGk1i_9S0dhiISg2U6YN<CYny3DN)QN3i)*xpD#Oh6J|G*<{DgD_IB6bUL?652bz?K}UeO@gJ1l%Lq)#!V^2%St@hRwJL&o|+xqm}&d69dnjaIn#!^|9o#suy<R^)W@F5a_J6hk_1y$dfpcEM}XG)ojf0tyZyXhm%3Eq^QqE<vVPqA)Qo)X@WSHKl}zNs>)JcY||ZiyL6^O9Ji}Oli@$_YLHZA|b&+)K*6U!NJ(&O19)6tn;VS;-La4A^ru}Z7omAZYf6rRR?mAYGY>>Ob35^7h$F*G}Dm~>Ejuz?}A2b++nas%JG|2y}fD+K0dmdnD~%@?dj@`Z?U*D^vzH7Xbc*$LUn;yg3guv!r==V6<tg&m#a$$YTc(s!XE-Fvs}VHeHfEEp11~?QtA2lA(4)#8cHo#t&HbzBF^LF6m?{>hDoqYNkK5kEO&E9t$3g%$7ef)!K!$Bp-q98ydnlNymJMp7ik)X;?rfiU8hHV%7TbHu*NZd6s;LeH&TG4BU&&mDq!2zDZ-$6!8(M%Ei}^|tvp&V;}tMldRmw|)6P?wJU*`8Epj_g9)Jw?c^+oPG=UN&6q!$dB=gbuhzB)Cb>z@c>aLCa`r*FMyfTiqeQ1EYRt6*<69^DDHwPNxplw+?6DcwML`<9_>{Tp=L6TXn^il%(=(vQ`xR4sop-95lDh@XD1qn;Of4}%H#S2N-@|^4?m?BII&ttJr0wS~aU<%d0X7Du&1`56s8`@DN@ivlJVib3^8pzNvs+AzG`e)kB-Y-W$G0<eJK4Jin=3R>GJKnp9zp^Gu4)3?3#T6@pI0$fg6dhVLt*oXfsrQEuAj%no*0iCK-a+i_fO4Xg0BX0epZkGBA+Ve*1P)^skqm03Vq>8MM)uqR2c~e}e*R!S!w$!hdH10YxCnj4pAZ4g2Hzv!7FbX?z61Z?j*c!-qgo^(<Yf)=Vo`!_o2lfHS2wN$yo#C)`jcb^c+HU+MTNf2U{4K#x+nVa9e9G1rp|f;6JmxxE^oIOlhXARg=J-2V!~+7wfsWhBsq`+@VWD4pq)*OL#@g~wQo4$l?RpMQ$8Tnbci(CL3Hs^0F>L!W};CTDl@E`Zw%K%hoxPG!kk>_vB#y;S{{W4;_ZbgGR1+K|NfSaA|s0mTFBvJQA2;MTYjIfJ!69Di8KLxxq$0TK_t(iVZ*4#yIv9ySQUZ$NCH-v(|?=jaN%^7F!C~m^wX}H9kDa@bwMEWWKQVhtMoRxZk~7Uo#_~D3dD1sR`jEef6Ja+7@}nwgOU_76&?5<xnPnx`zIZP&LxjPtau!v@@bBVo~ITB*pRwyLA}1VR|OyjbxdTk1>+lFLt7TB?*aQIdN>_xDzenylf-)!*hw%T_UNQCaGztV;5`{dXW4uKg9R1GTtV+VVOUSHQgEq<srF}-FWgY<3IEs>)O*FA5`tRoMoff<us>MJ*jv8FVNY7ga4Z?Vf{s_f$8`_|<ZJ?nzG>GYv`#^oM=9{6;J$)vTWE;Szs;8}=bgo9{N=j0WvtjNfmLsZn&dR){Dz|4gs1?(eQ4gL9lKs;nJH2w14tM6K9Nn0$=HkG+J<E7q5HtEvJuj)9A7<&c-dE(FS{{(6W~l?)byv1Oa`j>+!0Y`8$M4K;2_V)AfWvc4-eDQ-x@c98)4E;4!qCciq{rar1tsVsGBeUQmo%A$0!a2KIqnPhLGNVV9~EELN|WB^)WpNAzb~(av+#3%NAHz_64a`HH8&RQ}O`=QO@E^rGhIecp}Dqwk|AwnDUbD!h9$kk7O`)lSW2Y84S_!b_Ex@lB?tc<w+pv=MFvBhG6%WqN1ZdcGUZuY2P>KYB9+f@f0VSLB9YPfmDI5K6-Tj<ae3M;+IsO>-Qra0^iA1Xp+u59%l-<cy3~<){*=PCd=Sa%y6ly@Q+Cr5e1nzPVk?eCFN|r_a(PxVN>~4T7iKV#SAWdiJ~=*co&QS_v6|s#X|U<;*SZ_K*1@=I7BokmSEHoA_Si<Y~i!sqasn!I|&+V6R<4c)oxMi`~a~e#Po~|%a2pqg;1Hpc+x9_Knb`o8`b94Z8`IEfp4h3W1eO8k*+y-E_JOVM>i2i{C#R!zkM8ahsH^=*KsP)w<N@r2~-U|gmJ4pvp|(^a6ru!wu*_dhjCz?p{e3KwcH_xR>G^h`e08Y4OKA<S-OVDy5Yf(yNo+f)q9si>l^;zD9Mxqv_7xZDuz=vo8o-GF9dTP1|&S`$g={-9J#bQL$s_o&-Obh-zhxdN$;2uLZ&R^$E=I=Mm=lZw<UygM2PFd6Wd0FNL^!D$#ajGnFD=J?>81#l-WT`I|yS!;|q%CL4ZE%yrLWG{V)hEL;-o~XSEMQu=GRdgsMg4fv2cG)I+vHCX5FFkdx_#T48x0Mg@;qkmON7s-~BoXQPzp(5G+nC%u}XT-y$~0tpFv=HHqjp9X$%lX>A9ov8Mhk3~b+NNn<pX>79iJplsK8md<)@TtlVNmD|_KsCV8$_Sf5e{$8(Bv3_U`6Xmm%5$<JM49K{+XmX7=V^7os)tl4o2-l)cmNDe8%$h>vUgNJAujuU&<{Gq3@ng_D_j$0I%`zLYeuWBUD~r}9f=P>@8<}11~1F&?5M*IzjlE`1+<ihl=PR6FW@DmV;s^cW7)Q+5pWF(I%XV2dJ=pth!}C?taLdtQl*h1l+MO8z~t#bs)g}H9E&q5=*Fi^h1yVJ36C*Bls!JmhpY|51SZ;YGO`%_03E8I-dO8ObrQ(I*vZSn%xoclnGPj1VU*Y9V(4mVz33xy1qnisD8e0H_mE<GP@OSd2U?(9O+2GmghE$BtFY{p?FCIRCr&<Yc6^mkr+QfdERf0rFKJwsM6AInpkkFSPRPwKI1_Ylqs#4WkA^gn|0Bt$!$U7@b)^ES!^t`5!qsd$g{`bFc}`p_kP>Umv3k!S<EEi{G6Juf;G;e$1J!NN-RzI0T)uK4W3m1iT5S8f1*sVI52-lE`*zY#Y2I9jjpY6wuu&uR$|gSl5}DS$X(n)J-k2trB!-CX)?lm;YCPNZBqSB+gtRfz76U$eRchC!LVbTZql$}rp4ZCZcP)$BN)F4p0PX6Bdw$+#y*<qY6YAC00n!z9ucH64sR<2$4*V#mX{K9|B)DwDmu|ze-X=OyTy~^gc7x4z=+>t4{I*3}JLdye&Kcz+pAlIPKM{#4R+8y{YiP&BW+y(1c^w~@RC9svyz4XPP-r?M)MFm>)hdmU-mya&a0;jLSkGaw7s1qzeYc>RnZNWkSj<)Z3?rotVpSlY&-_vQ0TMG(Ej>o&E-!mr9iR5sicRs|49<2jQaPltQvIm@D;$GDL{Pwk2I-2}#v&6y+>%5yV%(L}z{d%V*dhUmraEnAV!=@ukB((JSr^ctW5sjz&T_zTt#a8ZtsQg!=N|(oMBB298iti)^@Xn%)!5DIH32iIs?s=8u!ME=QhaJZh-DA?McAQlwJUe9Ygy5JSYN0{e#~_08_b-Dat_sp%ZZ_RX^`rPSYKPOf_!_mUB6zVO`p^N`s~*UQJWBT&7*XK9%c{0C0s%KNX?JOOo0I70#jSc@dW^+WxB=R1)_9LVzTgsq1<N2EVvv;tQPGC0$ldU(`NQ0^+*wW>DF<yep=VuBDs++Af((NZTz|ss;;Ra;X$h)r_2v#EOn_?hjFt&et9>~yrMFaAQOj${KwDmO<W8k_kYW40vOMp6~O_9h?^}Z2E2oYEp1GH;I6xS%X;5{d3EM60fC5qKk$J3C*<o>FTe-~;F(b<uzpnE7wL&}Ra)_A`9ox46G4^-A2HU(dz1${!FlD(D|2O<T`*N<Y*O%Yz6tg!{$V*CG<zZkPsubW&e6IN<gbmIMXsl*xPFi=_gNm=GdpkG2N+ulC=cNLs;1?cC_y!PCzq~CFldY>0A9;k0meESzpqI9Pf}uGIDbG8s(||JhlV`{NS+FvLQGPXyx7oyo{jlh{>wW8{gH(EAZ$nIQJ!Tif?P)U2GVM6YC?xQsjHS}&V>hrggSB^bUe;#+e@s}_K~{L<1>mt!C9A);d5;@pE}lqN`M)%c+Q0CF>^_GgAZV=63&2C#aJ0&7|YRuUW$FOxbOWN4bX-ON+%hNn|y0}n8vrv*6_AS4~zXwql%;RnMhlu`2V6<D=M#P=46ZuoEUWmA={^{`9qTdRyxP0v36PkvL=(%bXJM8Ooq2QH2Ht@gMO*s0dAHW5fV*K{y@x_qD?Wu1+R|fNyu>BCK%xu(H)EMSBv^Ln;<_tlo8283xp2dSI(4z%lP`1ky|`y;$AEqmVHRwizKTWJnvK4vwCe0AJuDoL;P65@!}2}R-(7w6hXuq{Cxp+^721kcYC|*3an)0JSG*I)%LcAUEIh&ZI~lU^^zp=@j#?C61Wd5RX}x4VTu3oXjJ(@vl<OW4*=5dq}JX#3o0Oxx`iw&yjR#MVrFosWta!#z3!O=5PqKCfzmUGhvS8K5%x6_Ro|9WC+k5MpAdmtC>BuxN}(n|L=38kcH`rMO;9Jv(e$jjTWi(RB_7lIZ+Q)?+ES7b?P9j5uF5_fEg&*y@N)dmvo?dM^j@mlUi}&)xV$iOTr_J`n<9>TgwBo0%;sUVED50v>Z5V5C|c-8vEjW=MCK?u2;U1H7n%}Cj5}4>%8gV>F+;47nPOtA;DvuW!IXE4Kvo0PCcp+-7=OWOi`0Sjtez*NmoR`6Q8Q{4`VP(!*2YD5&o5QFO3Rd1L9#r?MoMVq;9bLuDcu4B-RN1>dA#-GFGsyvj~X3`H+lQ;mLIb=wU4Me-4r6cf01Oq$cBf9eR{OX@y|{x9bZl)1-wv!SVBQgus1>_&Q4NI{%7SA;?Fv4cNQ6t_MP&4?6OOM;&V6~Eg84|2Acbcq7nS32&}qx0%!R)SP#>w9KX|?T9#o8*W+G*oR-k!tGoj0T%*P8tb7t%Sj?FM^PjxjBJp!29(VS+jMmJTLY_YtBKeg|wXAbz6eqfb-*Ax(WW^{mwP^=kUM+eRE{J=ENt*1_ktVtv2rsa1cQZ8Dj{j^Mh~ZMzPwvgslxDVt1=j($+j%D&aOjdPG*mBD{V47x;!zv_4Dl@-UC06;CV<*Fyhh9q2G%OD17f0Opp7I{Q0Lu9iTE+_bZEM(*`*dSD0hNFHYB0y0*IX()ODQq`cF<X2>;h_%`qTlwJdmX9<C0;P)J@MW>{X!1tj*q`B^^SXy-BY0Mz#n6xd0KdDV?A5r~06!yvFutc?+Dh{Nldt1uq_2!Wu7rBOfU`C`ovMP|?94JWHxm6@^$$>o}XiOgaiO_65z2Wan{uuHxSHTOIIh-g>)AUtG}%jx8T0_go`*v`sqR1EmGF8Pwa^6BE9%;V!av&Bm&Gr}SsI<uHDPAJRpmm%jqI|WW0fng%*mEeF}k>%|-KKb^N%x__<t}9OuR3cnU$1nbh4kp|1E9XJcYJ_*eflXj6GwAQ`o_0G4lw%r|pI$1$qyu|_`SM|dNkNS$+fg^-wi`H2EgIkqqger<PwU1Td5mmNRBQzp7<*EhBhoou5w|dFWLNV#2#Hr_;ud28J8#9vX!))n$1`}SB8wp;$9DrQ)ifO~H_=jX%$&I{9c+>4SvUbVo|`yV>WZ|Bw&;soQ8N%^$t=?aZUo1#kMMT!!R$JTyg$^C2HCUW7dcuzPBPbIXKkWm0#X}7d(O7NyXzPPUW47VU-&6F17ySXdB2j}Lrf2))8S_+4<+xyhXhzr4S{@TpdU>B{KPV<spbS6eaD&nO4U;>6aAo)7?haN(!8lmaf%)$iQ}u294;lF`<1~!d}?E|R^7;#fkHeeo?LQ#Cv+npsm)mK8L`5#KO=NB0jrtsx!`fu(4RnW5yl{>nmafV(38t&ErSxu^(in=iUw9M_ES+IcrCr`_`t9S#*lg6S}pYTD@TiqB#*QblWoRK0kC?JqKg3*-St^vC94p;^kzmp4nDolG4HEi`9}8HX5zE*I>*$*spJ7Z5qi-%H4$xyAxX@8Hd>zB+0l{_*nkeWtCG3~^Gpj>wbeZf-%3k=Vs-f7Iv^lI*4&3gnSh@Pa?aDc>O7r!*3%Df_=$_rp!9K@HVYOrfx%L5Ggu^Tut-Ibl-Q^Z%o`Lf1A9AZ{p6s!LUxLMSx1r1l|f7AK9X34VXU*s8&IfUn?|%xUw-SJAJI{kM!N#Fx=y*b?<0in2BC02<!=@-GYEb2ySW$j<)n4p7{Um=Bu#HNu^|yxXzW}L1^T(Z89XQ}`=!BYGfUjePw@2yJ%k^;n6EhneQhCs=Ao6wW%~t%3ix*=n8y$JkbF2WGb~d&NkZ7JCZujQWw3-KHZC)u4;E`5<UAQmvWB5`q^yi>!|UNjJuA|zxuJhSJ#XGY*uXi9cJH)zW~2KC_$<~EB7{GC_x5V96*RT9+v8<P!1OcM;M$&IlTY5?xbrZt{5|M>BD=a+dn~$dHQuQkv)j26Ep-87>oR$1skxv<-vZprNa69nFZ^_@<Ok0ffPA((ByoqWZ(H6RSi43DLGf$d0(Lr6Jql}dqJ8|+@k&^f&|P8k!4X1d()WRcMRd^mV}s``$zbcMx&Q^;TY)Z>o8*s4(BEkefds~zgAainWHxG*9dzFF66#fTA1VKD5_vfxY<8XjP-jjsZARr7GKD@MIe4=8juwXDg9Z<=Q8f^O1L#5|jH;f-Oc&8r%0-$+mFGQm6@qw#)utqxBbEhF2GM~#Ok>zvc>r;A*wPs%yYsc7^6`IaW!I)~DV7VuGmhYa#CsE>Ruu{$rUOL0`ELK<$#ukA{*4a>W_nEb8dwP$_%_jQ5#9j4(5wl0P2}-A-^Fw+Y*X`ypF1(<m1Qr!A_X3(JzOMLOpL|5e5iQh*tbD9f3thmV2nz3!c~=u_yu=r5`al~>z@L}F^dQ3(XZJH{9e1;x1}ZvF$6tG!|<XI4VB8Fzg(Fm8;xAYN0LPw>1CA<vEyGfzBz3c^V~Q(he)l+sk>^!-*lYf%H8pO+Ob}by|6oC31gATg9MjDTcGCjWzxP?(9|8F0bqPBKs<7Qfo_4eWRr3OB%(2FfDhZ%n0eK!tQv^g7N8a22VUD$-RCB1p~`0YN|Qe_Y`cGNS%_AK5DE=o8=K-n$(#Mhh~OrbJ$ATR0TCgn-5>gzoL6R~PX`G*9M{d0QEsKxYW6;>3NU;flO2cL9r%D(tUG6N->D~tE!J!b>u|KKoBF=&F!hly)~}oGsI(O5<IaJ!r>?kx?hGqfPZ2w&5P}BTZLWGnV|XOM9L)S$xQSXLkV=3Yk&deccd3+fK=7}wVEkle&3|Dpi6D10t_k4i1K-px_?F9=I>tu7pa9H|OIuTpDXzSE1jU+OK4w~_FN<drve8=i))wHd#lqL#_i$asnw}3^jnOvpSz>c3`Z&}ig63Jg4g+JBwiqh@(L^#7nI-}~5nn_or0z!+$+Gfw%y1VY*GE9Dp*Ns%bCi4r>WiEn^A;`=%;H}7;G29z)c}J31fra=4?0l^(R%<rR0;9NoI`)v*is_6l=C9e7@PByD_l?Puy=AXJ$N*UDC-F@Z)b~3%m}gNj4$$lP^D{{-V9uJa8TlV{G++Z1P=PE>7o_-g2p|CApv#&5cE6u<Tan>oUuux6pvTQ1<pQ<;5uwr(vUr0R$6@&-%Tzv)A)MJP;BM>^blnWPe?IT&J^~SuVg3*BuPqH(@Z9fzgsRDcOAK6mxDh`4Kt_(e^Mt-N8aV=Qa~~CY?Smp4aFkfz);nK2s->gvBXF>A$2<;mvy177;(>M5n84Yp%H^8E@U$?hKq7bjPan2d{^us?WoFN2jL_n=WwLN91~H76hWjDWYiz~tW(<(5&kM(r+O4*MSq8Dg}7{Qq@@N-#0y`m_WObYyKu3S=Sfw22T(Vqygt=U%GRiuj`Y;@Tvh<8=?;Nq6Gw>{YSz-q2Fqp(dfgb|Q=eYAXrP4*dd3n6^DA_H4O|QID9jr|^tGznsG?G*RN5oe9~&UQAwPruG~|mz4@KiXh&ez1N7vVxp<x8^U(dWg@9}VFa}``leTT-iX~G*cJj#gS8pZcAT*Ic-p3dPN(u7u`I9hKX5W};iuIA^g{(XNz@kv6n#AK5U!3%)q7ov?Fge5?$>;;mdb2BW`o%`lpvclqPyMGOuK@$t89PtPxR=N^(_jJaTt4pNccf^Br+Cke%eN$y=Nn2`q%8GF(8<|Yed#zH<ESpE$m|DxHmoXlaZl-tYJ}`n0NvceLquyu*kcrNg4j?viC>sbsg@|ZJ03d4l$S_hEBmxew0Ow-qZUi2Db&A`wWDOeuB*O){fdSibcri~0WRx4lh67a$N}1m9SiiyM4LIO5la$zjQU+^~N9WjKT7*pQ*aJYER=tV)6LQVhQ;hk07_ll49Sz&*MzuZMMgGG-4>kHW!JkRlM}@prYlwAX8x8U{L_fbLZ!W=|qdY9DWCulfXJXyy@-BP@DnQlK*}W1BW*Cq`CP5X71hYunLTw|LLQ{P&Q#TaVUx73PILF)oGW34jybLUX5-obOD-S~bY8`ljt=yCbeyM*Mn=sx&Tzc%(-Ppc1)YWTQ5%r<DtoE>r$k9&J+(^B_`w;mtBS0GlM)rq3AS*--)r18&gUmr*L86KoNVt%99_g}`M%Zcl>iQ2*7%%-MB7#<+8*6g!y&CcUDF0q$eW(LD$lB(k47z5@D^-fn(s5{)X@Vkztt+yO0{(`@;wjP;%D)}s6G@d(mp!)&tPtMQgS@j}y})=^pfE=BsJAD3c#AlGL0R2lMv+h?Ey81OK|rvG+EWxcKhiX)o0~;rk){s?G4qan61|6wDCmRz+4|<G&VYz=QcH`n**d8+HBM1+?178EVg3w9ZC~Bb(KOGq$Cam8WwI)aEt%@9M`mY8a&6|Jh<gshnEy%J>LhLwJ)<@F#&-E~2Z;uJhd*f!?HpZR01066K9hLpmtN_)Wde=4#7m<&n>kCGxk0Pdy3RQ=?Xvg#Sdr1=4-{bsxxgzPPz>TAIR0OfNe0SQZ(Fb(=!Z1)QUL&}C&a-Qc|t)2&GBK4BbNIefe-m5H9(Td3uB0~*~!Udn->TVX-Cq^4w|6{aBGj@z(?K`kUS;Qn?j<`j0~@@$M%L?>YuRfdXNb<y-t!s^=_ZOoRx7#By<L~Aavd`{G&xl;QQ>%1LF`9^^S#duXUE79(nu1-Z~ExbKq!7kZ&gT9yJ;U<byq=l~RhX3^SZ_;gdj!saqGSjj_X(*h$;aIROvZPH$DjplB$CwmKF!5KySR)xlTIc9PXIbqlOP-W{89Xr_HKGa|9geY%c-;`j?;^z&1tR@ztpOKLf?8_lzr=X4P%)CkE12vvp_7euhWA;!$W7@nWlrI&Jyx=`L>!xKKzlT{_D0ij=bnW5l<^Khu?J@9ZAJB6f25qHZyfOkd;gHVQbYv@8aOBDY)4EwL`eD-$u?l!QmjPVc^JuTYc{(edRK@y+Dp@tPwdV(sYo0*<qE@lVHb|R7RTE(RCWI2<aT{|2@kd;uN!pOZyV~g(^bPR*-yHTVtv<`D?`2oF6&v$C5yu6Szgd!{nX1}&6%&@s2ClmuvH;Wg-TQtKpR*ZViLOQt|jq0}0Yi4V<46K#OVD(4>J5LRm>xjtets;J&U?q&9x*`*}#c<WD1uJv8uxZC*1ZGQ8wKI5g-d6mEhB3LRcl{W~A{3Sa3N^(U-dp+7O0;<cLiOvKpM(rc7^fa|gN~5%KRTnrV^D-E=s3ps#z<Y8$~h}E`-^Pr3<|`}gi;tkQ)p=PUbDzCufFpkim%dWEU`lJhoLh!@L1hReL-c)zgCG;VUcwqM3AldKwK;W?<+xJJ4@$%C=+mC^Iv6^6G~>a5I;mD4kcCqK?__dLybFh#2^$5TV*dE7-c+S5;cy1aG7mCZ}bMb`~(S-aLpAr|H$ZCk#cDFo(55**z(zm`V1Kt?d5W<HGw)`u&~;UAY<b0d<T09N5y9~?6mIYGgkEvBb-;5ii-;L#pCJ0f5qZHvuDtQk!boE%>evWzf)yL&-&0gg_z(24uOKzXw<~d;B)4y;MMD>rYy+EkGF#_@G{lS0<>ho>)mykcU<;Fmqe%SBwM#baghpe^U-`s6rZ=Ng>ik(qTO`@Zg)_mRN1Sf;xdB)Q9<zACba%KH?+Y$z(C<hyo&Jh0zy_!7!cJ0@Ui89oAMIy8#h;j6iLmP(%HiPD3f&wZ1@)@PVTUyUv6A-E0bGtX!Zzh0FEtzK!%A(9Yn<0>{;qlAoXh;Nk{U`)a%{fMKtqpvGDS<>nl*zz}i5MBF*bUFD~v&Rt>#A*^C4G<bz+q1(1~0y4Hor+bM4>tK&`Hkb);t0e~i>*g{o0Yq_8gWlZ$L<Ok#1j$-$l9r6FAz_}jwRw&zuC9qy|^sw^tP6Y)%4kWGnF`N&7O6P309hK~)>N1GGkoZ2XD%So33Q(Tm9x&Fw9$Av|W*-6++r9J~-`#p1Lbvk;Fart@^TK`}r5peODAGEfjGO%britrj&-0y)*#|>rkBcx2C^^jWu8YbWaSb*N+!<7i7Y&3XG(quuYBqv0D84*ouZ<bk7yK}A9sNEEdCOyzgN%~pX=tT4@-Kg~E&4y<i@5#0-1x{7BjyWZ^Ru};=9rvM(3g@ll;~EqPo=Gd!(GeW>KA!3XlT3dXLG#O*eJtZH4av^$(-)PiZb!6ZGhxsQPI;!#x?1@4Nz5pxGER)KgJ0B&qtFJ@#{3%v>Lqcj`IKWy#*FI%e*F%dF{_$c{1M4S)S}Meua;F>@s&1WJ4bv%*J8@P#M=_o?^S+(YRH}OjGLnQ{AbXXXSV50Cyd@#0h-~%Lq(>7Ea*R?01Y0hWp)MR(33#m8Bln1R1>-CM3PdffT0n=NPMHOzZVQ&xM}zk?{+?^5uQGgYhc*u-*2UA3+YomlCCH+upYdno*3-v1DN@9g7in4A2wEI3clh-OP0;Q?G{9ELsESVx+cBzbKrpJv>hM%SP1HWjbTJVb+L6g$C{+Yk3e7y#-LSg|!Wx_ooo%8&^`o(dado9nsUZUS(6gS_`Hsta-8YXZG*b^*_bGoRY%20wb7Am}iKAD3T6wtMSVy9i8FN6_w~%v_Xh(W%$BJXamoXykx3{3rk9QkbzQf#X72~3Z!b2!w2R^K}%~6%oL`=vMqT6AOk&o;Q1ocee&oln!u$sYL>{8KrV9Y0-cUksnH%Nz-?b{f%FQ5F}{}_j@%c={q79Mv#<8Pk9187z{5(;K2HL-3B#b4r^t~$z<S%0&&q({Twt=7Afy?%d%-0%OR0*FzTfF3elJ~Q2YV<u;*Sk=j1dXVcVo$8g2g2nzc(i%oC~y%w$Sy3zF_7IS4_)m-%eAGh7`r5`e=@OP^s)W>}&(q>H#J0WSvSrSl1h%S8@;~pl#-D#q(|BhO75aqn)(zo@fb!B<>Q@9km#u1R5ONBq7PqheJ1`c(0LXJRMSZ&9yDOc*e^~Vk%&TJ`E}??5Z<oZ)MHvMaIfd3Z@tr&_%7L_-FVm0j8N>-(b1BNwS$Y<;f2!`o}?LAZS1k{0oT!CxEbLEVw<-j5cYnHB<?_ofyhc4DU0na8AKR52VZe6IMm0XyTb8<i_ukIS8u(es(&x3w2%9@_>s)-ysr&+k2=?K}b<xos@OLnv&@~4x8k}LP7|=D+{WWg+alspjZ3J+H@BW8NW?9KyLqZM{-Q6jE?vo8C5gm)&Z8gO-$9D@W+GH%@{bK^tgjp<{(#V=<vcOBo&Olg2EN&6XA(sCVhQAaH#2s@1icib*G*#ZWU{W@B7M+ChsD<?r7q>OtZ*pduwehoC?cQ`kR$`gq-g^rfHq}$m6*0pzW}}*ZHtnrO>(8;g*`(L5nFt|D_Kuy5>o86qZh)-b){Xw}wB=HVZ>{x$kiUp&)6#q0Q{08o-XCMrM36q$6sMK)&%oF`~npN)IuKOs8<%D=1c;-KmGhIi`<<mw+9c>deOk+Xo|z_kTV?GedshF2m=R#s0)<!RDg7KS6C+*xv*uwe^-6Hg7XL3v11J$a!^TERO7e(jML$ZcyVw=#drAby~K_U4@y-q);=z`cxq?MHxSDOzN~j6s0;NG0Ooh@w#TRKM@HgjJ!_@U;-RBt=J`5<P%6qwWR0y!Do?&^!o6!9Uhzg6;s<S9=q7_mTc!vvJ3_^CkwT6C4anmHaQO6kUPywFp6Tc{N$49f=GdFBOc0FoOWt)pKoUJC&uS2y;JX)<|wu#7uss2!VrzDWP+SuOq4ZAWKV6=7w*<U$H{TCgB_>(HA%e}o|3+RLE$h4Z={56o&I~fDYNcRnoLqx$rTMT0hxGTd^Dq4@(r1~OQ}dRxFsnyCuhVmYSORH+z3}m_Z!q!Ny*$}t_Y5k6NXP4pql<yV+2-A7<s0B07#z;*B_xi9=O~6j0C|LRqV*$8%t4dh62Wj8m7O*<(?i@Es1b<jsxGeg}UF7RLQ7n&C1V@SvV>=c`{hO8Nc0gTs2;8a66B%@e&~vopB71IK3a)r%}_t`N~<eV`JT6)ScM7TuV$SPp71yz<NZtP(xLjZ1#ST5vJOP-7$0k7n^~cGUgRFgce_O7~24-Ks7KruSWDcr3`$Ct~JAqAqN>^_T^ZqY3LFdvE_r?WR}%Blds>YpySxD#lk<7%t*uRo#ktq)fk=ZyQi{iwi7@UK+D3{a{mH|yzZs)=pAXk^c)xHn0o?DjqH{tWyXAeyF&ZF@@^-sD-M~)39k)2wTW-Gg;0?)BfX0pK{zDSz>M_SKG;U|Il;I4^u{TsH=k0?xU|j<oM<I6u6>jcZPz_n5Fi!CD!8Rtqas3n5x3hp_?9L<s-c1+(6xN%y0=+}ah0!=$pqBmg#(-ZB{0u%L{{my_>)qxrSvNxbV?jl6uJ^ZTDj9!9sb?SaleDlV)|C0y(P;m(RQzmPWu%kLtiJP;^I2(Z=lFt>xfF^us31hLtu4Cs*y68lAi%m^vf~*yq83=|JU}1mj8ely<=RCg5{y?hh|<gT#VZ>Cl<KF*m7FHtt+KhA(yYqk>W#?qvN5T+AMY?AY2q%u}3l`iE8>Rs_vEAU#Euh<)Tdg+O$WKfiL*m=o3C^XnO0cEj^Xh(A!cQ#Y84h>gMT&=m9Ov8*^3LefEj0uxqc_ZX%(W^)Du%i6?#@R*D2>4RD^{jtu;>jEb!J42DjWv146u;BzRZC}540>a_&|KTPKrCjiKuiMDIzuuut;ZxsOY?q`VKKuwybU3+kvb}pPc*3t$z-O38QiH))zh70C#|6h-r^2I!y8_OoUh(Rg_1UuA0T)n!DXP5!DfC=0i=u-Hgf%l_+N*X5C!GA-DcuG)W=FFBZ%1NWB8Zf_>Opi!R>P?WN=D#d#^QSBRwtgS%;Ei1$4;6eP_h^>Yz3{4~-ae%0DmI?}!R!7ZCf!L3;k<fc^@7?o8qjKX40Qn&ld(t2tJ_=z(Qw}vJG7y4WK=<S{)b7l_42EL%?*&O$b~AnO<Yis6(%Cc5u@KEZ4_5nA*yWp7dWb=-MVa3Q$rQG!`LV*y|-Qa|J#PUMP_cB-xvBbk9+vMH3LvWxW^ZQ>4C$!x;$H6N8u2W_BD#QEJ`H!<3|g?*n%z}tK)Zu)P3r);z2BdwkPN%G9LIo-HV@X_)#D>ju9#27P9GW5);z9n_8Je?IGv`T7<rZo*B|Pu442SmD<Xsieo>HrsGF94yF*#pWsWei?);o435+wkjX|%HTbhC(6AL{PbvD2_3;!648SP2OGS`iC_XC$`&6k=>a6pl*ZD2Tc=XUt;8LiQfEqnH(a9G^_P(FX-r5T49`bP8!6JeShuOOR^NPaJ3qLw#*)~{2w92V8itJ&cJ^+iDFbiER)kV;I@oH81ujLWDV{wAfL-S*E6t7^Wb~He+M_b9|(kpdpxkp5QVu~l89^LXUr^3-XAHIe{VE%7~O%HTeJI{^su@LamhHzwJN7yA#M@VEMJHAU#fmP0WJ+UL}q;<Ul!Me*$5b^Y7XXJQUbGh)yfOVxxyL!l(qM^S=p0a**kTGiE83C(%aCve(zVI&6frF+UfybV%iQd!cXA4)7%1liMJuVCQ5)ST5n59jUn3vE5tis|`RiAId8Cef9S$i7|4jH3e_d*tuj;gyHUqFGSXq+v^<|!|8gka;;M*o7~FU)6yY@b2GT!DdfCO~X3S#I5%Em~;;_a+j+?Fk^ed^a8%r4mA_StC`#>s;-$K~II72x*xR>BH3kTOd%b$ol5ah!9~*+`$VYhzCL4C^o{83g5@8Pg4*L<ew95YZRlNiCI7l=xykFZrpm1IlA!ZRy<wxP!~k8yBNf+O+uF6NT9kLC^`Gsw^3?Fgew#H3Ej4_?Ra?}Ob%0UC+|OA(ay0iVs6Q^I3srxzx?~3-|0|=NxZw7gtoXY86i14w=M%}Z=d6Wy^M|HqCWAWd6E1`>Y)#uD3Tj<E&I(C;_Lyb1@z~xAf#%Um?|w`8K{l5bqw1=T+KjjX`t5+jheXSAT3ADyNJxh`T*#~hp@a3>Q@17Lrv^jobn^S8UahJn4iFAlXga$y<rBD2HiV!&mk9i;@TwUB>K`C!BG1M1`(O#1PEV4cT-W&=1UzI&OuZYOTD;^%2;YEACV4{n!rQKY0n*dC(pVuC(Xak5*V~X!uqRN`6{TYUc5Kq&u5e0?0Z*Y#6V*$dZsTdXyqCyNq=E~x;~RdIQ*I~X@X-kOW+N!$D)4{n$WF<_;@?kcYm(5$d%eZ7p)<>2UuV5&oSF^$9KEv`n-aZHG1^2&$=GMe{id5`A|!V;UP~rVEdKx3_)~U-;K+qc|xtzxF|;+!-b4T1T$iEVZ|@)JR0I-tQ6ioP8Jcww6gG>1hewtB#@c6)3uY9;Krc3tw0?f;6XG3!e8E6$>FfxV(WV9AmsSOv{j9Va9k-Xq_&w~b2b1knYHJH4^z3_H$0$5jXc)rejWM<ul9r<aJ$X@EPTEp1oX8`1MheQj7LSJt?MQ9L!L9S8)Boum*;RJp|DtZuuYS3CuglrO4fbRzy@Wg1aN|oDXM!u$OC~fM@8ERlBB(p!6Sm`FF;;K)dSGeR<(lZ6GM#xisnwdo95Uv0RgqP>M2nA%>0iud!N8}q>$0=9v76d(YTF~P{uuTEoRfj#WKO>?}fi)E+&1>LXRSVJ$P`55zopT>5Ynx8RXt=;DB0NLEq~Sd<4+;SpR|^@}l1y`U%L6JN#6vn5b2P9tIKKNNOgbW%o=Nnt9=cDuth4Exd_Ds>8T31txYP8@RklQcmN21<WonyGw6YhkBqX-t3+i^j=xu@zd~QfNg9G7sp62AZ{`G=}S2y_-`CR)ac8*Ij6JU0xCVi-_L@+%g*3(QfUu6vK<rEK4%F4K~W*y=w)OGMAb;?5U2zzw~#oZ!yy*L8DV*t5O7xdAGU<8;iu5%aOr+nls))^aJ1$*mBbil8Z0V63|c@YnEQMRs0FY_?``PpJp*HUC})5wMD*cri@FBr9z^0IGPOEXmV+=0Y00GooHUd6P=;xGBE)I;^|HikohzP*Mkh>WJAf3&TO(ifjT_~y;BH;US&y>>Hu2zRuCc2e5Z1&^+wXqdvPZD~blP|233xUO6e^MYFBCU0FHPd)Gndx&l_CU2<A<#xAcIuHnj~DT_he33FG}(3{D%w!@S3F1nLH)8pG%{+!N$4lzp+)72r?6e+=xvV^p1Y~StS;gA}*H*0v1}7n8E9RhSK`hZ8)6FN<Haz`|#hdoF+@R@O1*3=glmT%ieqQj8Nr!-R@O4y0wd)r$w8QJ{H4{4AUh{FfB$aQzaBIWn<8c8V;7pfoV=TO*nz|1HZ2m3ZdI*m!pI-^Z?YJ@zJAr6@Z7`BGRgxA3F7QhN0@y0OFu5gPPOOe|kwtFywQV)?m2Hapr@u(l()WDnq#_kb>Bu>d&ea-X}=Ye}i6NVy_koD{9K@0vRUP4<8jrb}fo?dm4GDF7aJWU49djWr)#@ky=FR=OsK4i1+|=7q#rUs&IrZ#OJl(H;wDn1d%g<0Yx0pdUCxVR^{j&`XvUA2~M@kYTFQ_69d&617qNwoH~GPQaGZ>oK8osxQ15s;tfr)H#JZPVN?zV5&z^KjXPR+%5t%9Z24s@Q?&d~yVhZ|_Ky&8Y1?c8n^4-MP0MM7rVh%FT8iM7jDxj?%&G^nl<gJ<EsvvS0YQeg<#}XUu*nD)5iH}KuVQvsk4bOK1di`<nL5>pHBqy95>zBxgXhfC-5S1qzDYeJ^=cX~(pi2FN89LJ4K;&l0A=Xa4lDNgY_Hz@zOtI1vaZa$rmNN#^?<SmAMl;w+_m1w=+f8jH$W}Z*IJePq6Ys@9a1X$e?8n1B-RI{SdEeEQv&%<{v~_sFo_QJT8wA9CObe;6x!8pv_|mZbB;ZqEF-egLaDZGpg`U`4?~_o#b5~RoeKBdT$q4CXp3!dtEvIFhAcBD?7?&v@qU*u@zljT*GpUbM?~pwyHywY&`_^hfu?)WD1eN79R{&EddJk{20ty}xy|+y;x{@r7Ibhkr*^U$ZMy_PlEKM=kHAOm-HGnbx*P$&z(O8luw|C}vOW;Km7MjxK~;{5wij!~%Z%r~Hgt75R1uy1{5``R0U-E3DUyCf!%RTatiL{t;KTV+@z;qo-shwM<qE%F59S)xZHnPWIp>L+m^^O!cX&opt$<0D@pS!mOS!?zLA0{R+(F#Z4C_?c8he=g_<ubm(HYh^k#mHBKxX-{0a9$N$_~@?76+gvW!)_(C(DUv+~R_B2%b3Gc=<R=Ym?r#=i1SvSurY4>b|p|eIBL<7cLVqu)IH<vK4ffL53(4v)rB0%vY+L0v5sc%ftlo;mX@ovW^R;SQ0r`ZjdJORO*=v%q!RIx;?;h+q36cM#+#~nqT$C8zceZr)VD53;>vjCm`Xh!jNnvyIvX=QZ*Ok`4)^E$&RjlU-r<2IKbLvT27)j=zyR#ZtJ{Spc)#3ClZ*b&7`_@6ma_L!PcyPYT!20N9U_V@`-=GNL`^zzqlki)%qHjqAd1RHDz$Fu_=nn4y}x3E3PZ~;(*IIf>08W+T-GJOb&7>0^nD(J4=i=PH3)Ym8T|gDhW6Ddzt?QbI2t<<mm;?pq)AaQ9E}otECsGFLI4HIKOh{s5mhvbHf^_XD2lk86YV>3k4yF)chsB&ZpZB$P^4;&#B?gdBb#=D>;*B9SpWXRtTgZ--1z)Co6%&jjrF$9r)X++*Fy6Oqm7&!|`(>F_G)sH{qh~xl@KNA1keYT^yh;fYf9RAH=n#BV=0!8CQW}IYii?QANhJhCE~m?K}<Gd^N0ejCv`g*&>co%lxb_j(xw2o3^KSDAYa}t(we(j(FNYF$&=7GC0VnT%UoIO|i*NP8df(vWDXe!<YUvt^1RDAOPzE)x)RRBf(89;D6Lh1B121zDxbQV6AG&dR1aPj|(LZY=-5!mi<T_g$fiS*^jgFt$|FSLH;E+AZ*2<@n%4TaL)(mVvG%DR?LLL6Uo`MEY~u(A1k6BAnu=Ivfi99MbF?{JRS@ksXnmhBydx&Re~2M4(g2zP*tM@OJd@6Ac|;jx5#(528!sMag;HuHahV6IdCd|t(1g?ldF<hS;By1a(K0N(#jFQ-L4B5Zt#CwcETDrFXb7~yY<m2)gSHNh+P0SVq=syfe8`GEW&1!8r0RwV%qBlC@7M=SuNRs7JuZ2gI3F1cTKHzNds?=1<*IX3B7SE^77cw^H=3|b51t70#6`n>XuGOzT#A6_vn$PNyQSrLXVn^kcNQ(p7*<tEcDJ7Ko-l6(jvT#?S+*m91EtGc`q&pf@>;n%EP@vbS7Kcp3GQH>N?g?9HPL6p|FSFdBgNpdDl?TV})(VSvQGco~zPb{Vn0~+}rq2CC|+dB1}dT2~6>MX-BS!Efu;WELfzqkv0euv5}ehIEH)qPHf`h7B<Q10bJ>-oG-WN*SaYXWjVxM^(O=j?ZPhlSgC>zB%WKOIvZ%_3-K%A;?Q{^;XL>V9mtD3jZk3q)lmQcs3qj`wV*Y$;!$Dd^02=)x6Y7YpW$TV$QR{_<`fs1`8RW{?qJfRxXoHwnP<q_X$O66nHLJ5q<<q^ZI`FhAZA`jm_*7htaMZ(GB0%SIDM$)=7ow6gtM%s9y}`z5@zZepi-v!3qdxQ+QycaV`{t*;OgLHZCbC_-s`7)j-P}dFG)TN<Svub8WRhzND#_I2C=uJI4-Wa!J$m(q^Rq>rV`uMMm+<}7x_i(ZMO-8293XFR=KzWzkW8h{1bC?t>8sgz_y&94gtX1Z8T1Frgfx7NMmu!BGHdospXrodvx=PKH%f>u1wei^_voklXVFs1S6{9d&6*LS@Im;F=yISO#zK4BqH{Xj^B>|4n1v474yedQQa%`KFN`n%kbYpW)>F>57QzM5w=d35t~r`w`hZZTQ>j`k1YYdi@|=xeLUo2%fuYv>Jfw(Xg#F_!VnnzyddXLZH=RlCV<5?wEkv!ue4Z7p=~x}>><|!6_|KA6YA;9NF@b?R?mb}hS1@;qqcY5FkFksu1=ltLl>NYrN?ft8;Y%90B8`0DYLPHZ!h0u9FUZV4rcVuYs9ZA^wpnfe_lp;C`7q&kv{bJwzs9|C5(w)@R2Q(bFG#Cb`3M7w`&7%<o{O&xeOYndW$`qjYAERg8V6Xsb2>mGz!T0N^A9sMw3UPfZsz?UKJqe(EMZ;D8qsyf^ZN09v%e%o8j*TZ{5=W_Q+Udd=~s`A|kqHpA0IpbMl48eMF<S7U}hDVLC$oOTG*dLggtDD)g+>1rY-N2Ik`V{^A0)W|8FFW!O>gttLR4QTOrs?m(xJ9FI%^vV$Au^`v%|mP!zj4;Fbe%RtWaoxHDZ{3{pncMjv`%6EG#H!j%Ch19Tf>(J;KHu3FiwMiN>_tb)tDrF<|ES?|lfJC(G(q8;B>nf5hXwr`tp3G%@Y_|i*6^&o@k20B+)U5j-E#FgsZFX}wzltZTs6|2tx!|WvS$X^`xtL6cE7+P10vJJqI@`Da>7ly<S+98@9pCYhWRAPY6BACvTaw;}z|pqNaNkcz<-psz3FpK{p&@^Un|2c*f2KHvo_UY1ZU&Xfhc$4Znj|SN7KPDK2_4vGS5(OYTP6||w(>z=7dWf6)4fY}R8LlEbURYrUHFX<tBq2vu3ag=Gj-Hydd@^6Pg+0&x-yXqR6Zu@^l?N>NSzq6U_W0$pwnldwT0L<gUC_Q6mS^{iVkn@>a!tIR{{)?{qk#p`E+!7UQ2x;!t&}EeT(Xdb``Bm`S?6j$jBT*#jm_7PYp*IcsLr!9<1#;<+Rd21za!fJ*+LqN+3+PNHQSWDZvyCS+$~<(HETo+K2@_6(|rGFdfR?P<7TV|A>OrK^u_#bkpmr8}3Y2&d%K=AP?dHJG?la)6(%&cF`O99BmsKCdOCFm>DF&EoUZ~w8kfCyl7i##00Yt{qGDmekXuJ&KQnq=tv-(QoewqFm!L5@zK9k`naauX#!wJicw5D^AL_QZ+)3*x=-qxf3}8dpMoFRr>;On6y0=}^QrbGEcV*A{ZHM*2Huw7j4TVttRZOLS9iMP>q0PmpEVAVj>uCHra>B02#P?O;yS)k7^3!d>TAg7(}0T;S^C?cE|I6!x|W8q-`71vaX3^^CBm#K_(-F>FJ-9TB283XzuB263|rTgbQ@3%^nuoUUW4O{>h6I|)H*u=HKPQApvm`zPMZd8S0Jf9sG(06Mdpq7P$G*u=&xguf5bx7D%1lNwSxn@KniIcXEI2CH{p72SL*M`C>X*6Bv+0-0x7j(Ug{WzZv6uaCW)822@1dT6`OTF4(K$g*CqntFay?!IZ0XS@=y*i9hg&w+07PoS_Q(5VNN7tSkNE8b;6-ys~y&jc$#)2m~|Bd^h@HA&AngSTwnMVimkpT;G&eT+~*s;UHLeZpco=yv4r&LjdwF+oW~{ixa`$8_$ig}&kiRF_8y+QxGL+I_<BXS+xflECix&x+Ou$PZQ@r2kC2RVojeezKES+Rf&;9@3DH_1j=;>Sgiiq(2uS)d%`g+t7^8eQb&n@hdqN;=HHU2PGCyIf<ArmC3e1t7D&L=XUP28{vMuXJMJ?w4A(@hw+SBQzd3hr#HEOpJV89EyG{9xED;Q@t(RuyBNP+>p$?}2DyYbNXOK6dgu<y&@0<eN$fPdP7XctACD8TXnV7)2kPR6d>-<v){!2f$SK(si0WvQAcBaa(@h7)mlDAiO*UPPQI-34q{cm=l!i$9SwD5CYj_9iNW=Z#%!S77dN60>}KR=pm>%NOp3)5FH^F?~szF3O^+ZpY%&OEq!L*2<5pzcvtdtkWca=i$d=JEG=NLWUk>Hvl%QRu!-(!vQQx2ml^{%Sp<Vq)gKvyhKY;08ao>02AGWXtt7zYaSsN06-YI2nQw^o}eQ0QmSrHIjbplV})jhCzLR?oojs!s}|&t6NY3SV@SsJOX^gLi|uYNsjK|MRT-b7pb_^X<4iBadIgTE_jRqK*=X3zA(P&ZKWb`+iZl~-@)X~o1T8kmjMEK0E^WNet@_O8Xfh1H+o|7IGjY^F2oQM1^cfx2r$XYHH1?%f)2eNFR)oJP1H%+*N{QffHKM-eVJw;W-u=T6p<7CoO@pFtbw~pRW9xXQ%+`G8hCGJeO&R@bG~-}=wfbskGz&6S4gWR2h2+pl@DE2t3<hXKL^8AJK*S_uY=UOU3<Oh0QX=B)Ci#g{lO&m;JDrp5&i|^xnbikLOrj(v&>o7TL@kTcnzdZxiVMwUl_*iimic*w)I>R@eE82BOK2>q6YqV3qO8)>wC4d5VgiJNSO_9QE{Oyp!vl!aE`*Bp!k3q~;p97$3Ovvmq_AT5LN?xYFFI{bW)%t;H6d!dwhcQKX`tNd#r#2=rL$X+`0zoyS&DJF73;ChePe(41dWkAAyZsKcTIh@$>X1EJ~#g@P*Oso@lae2xrybJqSv#RR34Q|7`$2@mahX@agRhq-Pin(5#ju`3Vy^PI7Te?Bg?C_bokYd7WS{kVLT1WWTF&aMugT^QY%qy`Y+kvRU1#CIR-4V82*RifK^H_(=_5W^VZ;0Kmjx{T1<5Cqhbd)%WoKezca0iy1_TDzOIY=&k$s%@B#)gu(zMd+iODxpY5s}M*AB@_5?)Zp5&h|v>T$#v0?TF?ws8vustsmJPJ9^Z_r6hqog?&1)~QbrkAjAtlvZS9$W(FV#j#3!J|0~@>?7VOldLp{O4dwuZr9N$YWG7&Q5=vcur~rPcH8#vHrN4lDh5XV{j5Gy}VoC*vXj}%_N|3ZLJ6FB648{ye1Uue#oICPpcDO4oDjh7$|%j^NyY-$mGb)bK5;z#W4rFWV>KLAMqJkt0CkQE%A`PEIpvD!_47M=py5_LHBCFB879(E!@Je5<vWIaS>cOV1it-^x4eI8u?25nRr!(;CDYaOUo8X&<>(!{u5^wJY3LlZpwhZ_XUrvPg?c|xl!#lhb~Jaml@vyh>8Z#LLrpb(I2G$oCkGOb<5<{oT;VCgzT_sbE$&$y-ewh)RRDmNmPrg!()ms_eX*V#Dl=2=BpZS8%La)lydS7O@v%!E78X}I%cs^wUGN<gRk@r)qP_N3`QwbsTqs|8+NBxq4a2A(}2wvYf#{%Y%Dw@{?4cP!(ADdmIx60kuqSBtt82ih)sjPx5-Zt;TDl{Oo8*eE%RRo#C}N1RWCTIOaT-3)$G0H$^z>LZ;0rV2PRUuERc+1v27v8H~U0`M5@7e6Ta02dD;SS#qV~L^Ar@Ha;PHPt=5$=dV6Y;y4db8RJ*GD2w1{fbQ2l(?qyH(j+asIQDjhAFPYpFXNcB_TXdFTxho!I#!%|lVZy_~+azyz*g=waYuSpc92jp><;rp7p8>*z5icSoF2_l(B`|Kkx0%lhpU*;pvRqF-&FYh~bCF61#cfE}O{kg{)dg=Z^UWJVrlGu=1(Tp5<?R9qE{y5`u}`TPy+z#$#KH8?^lXbSW`oA!i{fclcU-P<8j3jGY=~(&;GZq#ZqQ0!ZnRp3Wb^8g7=?#e<FY)TJOGn5^MYmrLKT&5i_=%(-~e)Est{Pa;~udAJu%CbKEAIlx1bw=3(EA`Q8TZfRFrRfrhqz=#K^M5xM?mCH_-uU;%V)Wp+MMA0usp7`vMYX45XrYpuk3^d@In(&QvObW}g;;*El*>t0k^i&neeJSo(ah|1lsQ1y6!J;`)t+pwi6U^B7&ffIIp%lwTs&vI-_kK?}2MCyq}ZgcG4}+kvKdR$<)mzuXb!l8OB`FZD>B^esQem6QRcLrZ76l=2D^g?bogN=M9o%7xWuKhQ27&L!hn>^mh15;uYnE(6hW+i&HF&!)1&4WtCL-2VD#v<XarmU41VS!MmOtxDT@dtZVZGBLS%KdmPUD?-&KU%z5_Z!Iz}6rYZpE*^=-*`n+W&S`gFT5&6xw=o|QxLRKa0*Z~GeT#)o#Fe(5_Te&cu`t@D)rg<%9+w>(O?+gxVa|I14b+e|T=tT~C3w0Dh)av%TU+NE)<#?`94&&>s5J=1Qa4hdMJRz%H9U2u8}`F3Z28+&jVcF(sPSqGeYjP)w<GiyVnj@&&CWryTh8_BgSO%<H!!;`gOIs2ZQ|)GTY-<F4g@SC0eS@~A0RMQvK&Z7tKKzh9`F6Q5zHW^Oex7!3ewCu%?|?$1q06k%>l~+LY$G}XJ&*rVR%}`S?Z?P_H`o4>8e?-=QD}d_Rvgk7#Y$CO<zZSs}Nlwt7E(tg-+#sW_2N!$Rr^>Cp-*lRlTp%f~%EbRIfEYC&mx$ZjmcR^OtPjG&ED5kRvg1sa$vpj_cRwI~j$6u2Ojzeu=2s+J|P!TQBhl5v!yRHcG_OH58eVpRFZiOhf4?JK{=mPU3~hbw3yf3PKdJM;j&XIs8S~Wr-vaW4l+;ES_qL&%}u1);o7lga@kD6~dL{6gXkUT2XopIZ~RS%o#KEN+OwG7CAGk=S@B>`v^Tq|B3uTR-F{ph?r<4;u}KGobpzPhqkDJuAr<;8>3`e9QkZ5*Dr6G)RISRF^w%{;U4TviI9R+>&evTX%*M8SF@Pyj=fVf&_g~^t|xk_ST5yi&ZwTDl!-`+#0?T_f;<P3MPE@jEeID<HUDH%(5l~W@<)|=Q0a~|^Pvl6Y&qp|LXzrf^2{?;w?rD9DZPB4unI}ZpZ1xTUn^57)LA(+2^q+1W=VWk;&d`JY)^9|gvjFJxSZL<3Q@Y&=G%`HGKcy&HZ-*%$rg};<}u00QTnq_MAlbY+0<-w-;z{u&D6_EE(eO2iQ;P8UhF$Z$ONYt3pPz)S-HL#ziye^H)%#{MUjZ6vxqq9iYiq^5-IA+6?RPOB6oeJs6HE!d)ltiDk?NHDUL!fjw6su+KU#}Z-zYcxkY3$RxZ;*Y6~(8Bnip3nc_UMNy3?<kc5~eQ{}M?jQwr(CDH5Ic*MhZ?by>o4*79BrGXZ*JG7ZXTxu)x*U-tA-bEs>Je`|V@#3k<!ZOkf!guZ7k=c}M3Ta6Anj%Qp&d%ZVv#$P2kkIR87g=T@W^vkI8E?Ur_`x>JJN2QOX2va>XxFJ&CR)`)J7uavQv0U(R;iZRgAU_*XQ4%+Mx|VmrKCIG{vMt~L!NG#5dHI(qMnwE?~@&2j7-Gf%FH;5PCGUJ7Ux}2>XtpSejI5-d?HD%{#Cx|ONpF@M6}@UMZ?#aL>jpxrJDK1e7iN)-ln<Z6;#e##_K{og(?f5CG75$=}BfC%hCJNZTn;n6i#NwNkrQ=lNlx>61OIk+7|bhbgh|WA^I{oab#&asbW#Ml+7SQZY!o#u;c!3K`#@9n;E{Pg-vrprVMEutenck<*QRwUdATb^Pe$~HpHP)O^Gz?ydv@@Wb9rlMVm7Oq^DYaU0y#))#H>-B!5pM8rwAUq9k%pO^l8ULv0#erparjp)rZZmx@`;ZoNY@y^3aJOi_`^l*6u4y*zn>Ly5C<m31qRiS$H^noN#v%91JF<JOFjFGV4X5%)F4wAJ|xSyk%gD-}_RB=S5mk<#)QRG!R7Xqh2vWJ2nEs1%n<rqy;sVj0CWs$7p@hAo<sz4NG4X`a)Zwoa9VW6$)H*IXXsXT%=XF%KGzaz858nT`_**$kRiFP&dqqIO-MIbyzI8HuPm@r+d2qs|l?emZ*c*Qus_vOQ89S)b8A<HoKCXV$Z}+3b+w+*e&`J|`#)j&ou}7$kblyJ7u!jSyX{63V)%3T>$BaEcnI-sRM9({xy;B`eQiH9e$JjuP=sS$#Axs_T3rAJm#DLo-B*h`ea7d?xH?BMRQYseOplicCiNhKALt^60V9<(ZffCw=MRaa=A7K_X_jy%<Cyy-Zn1d&K$DWkYmvDuN<a3?WT7>nU7i+PotARZqz$E8mi-lX2-I(W)d|PZS)-h_F#~b84Mazt%6_J^7n*%c~)oqKZ#RP%5&GBixK0B!8T)RY=KH=F)M9JZa6gTZ9j7g~V1NF9{d~FkH+DM4=*N0=X~%jWrJoV1Wr396-Q8g9Q#COyFPu4pzVf4+xmRL21GOB18oS#KHvDyFftu!31(4gP33$p$iP}aMpx5WMKtVI9T9qVFZ+f0uBdpXfVJ8i9;v60)-GN0I={u1p+pJ1QZq$ya!bHV1oe&h*|)^G=Us;FeO;{z@`wE5BH(xyB-ucbdW#?9dvNP4m(tsKtLP-zy$z=a0nn?10Z0)GB44A2LdoqOw}9=BEO7~YeWYJ04U)C3o4*sf(8(1T`*)pRWKBM0!yGlg<3dl1R4wn0fB@X=o1SdfN+5!f&>mzm!<CDJW47|mhNZR8osQ)WNna`6hg$7M6pIj<yVcfH@8U2^NO;jS!Mjr&~H@z$0oA5D&y4}U$b4OxhwHS&v;h)J<~Kj(PbRf6lLP<kcOK|CbGEn4SHu<)1ZDM#wx;pEUX7ZNrm(njz5-X7<5`y`02wHANSqVBSlLU@q~=xRiLVwdDV{*6>WdHs#FoniOkq(`N$ZPn2T{%Mp@FDk!UwcnKLDEes%u!R2;v^XZNV?4@(nn*VPpkt}}BD-H^PMsZWVWi%jxfswyXuuVT1{j75spa@08H)Ql}sti-Dp#4sVtgKdqRNK)IR-Z0QruR8hEdTKF#X+tucw?3Vs5Uogp>+DosqnoMul+?xYNDNP9-!E)o)I(-W{ZuW*oF5U@TjS1{D7G*~5*oWQOchD8A#OiIJ?&AAA*e(xt*gru^Z@g80SpobiNUZa&NDGnMD-Nmhf)trgvR4yXhaGb1EGq6FbaqOzyJVX004l3Lp^}G7F5W<)7s9=12~3PE?%lHjg|=|kIe9CMHzEWEKNQj$7g0;OWHT<MeR=@6LkBG7D<l+D9ZQdlAxkaD}+KZzaWBnlby?9YJ6@&E8S2i7kRJX<RuV7IF6^w!z|y$V+*^w3nvzk1jk(7RX_(eZ3}~`QM(v($txin&aGDXfzVB|NM!HSg~WQGEf4jkU0xaWACIJz5EYT{k!_x^1v<|Lt{-la)s^WZg3VT+mnwZP(#K&$CM+9GQsX`+@o^ewvrClBaPyX#T=H=u3Q5CEC=~IRORLoBcqnN@A&qGwcKiVA53)_K;rl&cxP)2+BGfPob6-S)xY29arPISquyydRv@z$op}RUA8>;!7Cu?fqDC0SDF(D3EQJ^(p!LkIZw8x%1Erui#XZh_!_e6o(HMiIV`uyytS$N^7dp5`IZB;oW&J&21J+|f(j1$yvic>?f&Nqj%0A$ezMBD6W&I-de{iJz4K@pN;|DkguX6O}@25<c($7M_^#G<-GzGdHj4Bw6_g6^*N96o|1Z7g#D(swzx)~%Ue1+JAa<F&_GeTa6h_&X!~EV1yPsr%+x;114gROrV;0<sGZP+v_U^S7!J3@cBKWo9ffbl-J_R-(!%;3d%_4%5VDq>I_Z65?(4A8=r2D~CL@Kl5vR6h2_v1U;0XeOCiIEz-I&TE!at0z!&xHwA#Da00QbJZ6CypvO-NLq+(H+wrEATH9%97~5QnRI3{qO@^iZPaiok^LRI_W5G{D0&!g_G&GZAXGzB&nOP1Xf+~G-a$(_~{#%pSS<{cFa<ANTc31pdlrLBhg?*A^^{ZzFh^pL(&l%^!)#>8%&hdK3bNmOojEd10c8lYw8HmI(i*E7VGV5tNU&LDcy<w;;kqYGpLLcPStW-JJWAm@Q1h0UY5fenpCXpT+8e>iV{;ifgT$9*J>RQ@&i_M0xfk30iD|cQbRL@R{MDM;Mc+D2l`4xATM*~u=vHZ9aNI5NPDn;2X%msvsym(8kF5X-y=k3<FZBzmHwnfub1uk<UyQ&y3Z_c)|*Qw*nhB3B4gNh3}K_8dBkdc21ZC^`&=eyL+3UB}BRvEO=+=zf-qEMuH7~PpXu7x9LFsuvqql*LnpYsO@@p9lM$`Y`*3@c&QO*ZJ+=!K;E-Q1d<SNc%L0=uKiAi%k`ZPuAEHg^X4?s4zSgSy=a`7aA$RR3#X`3W>&NoO`Tj4p2Lc(!d|h$VP)UBOq1ZM}i!3RSM<X?w{dq~q;ZiWq=h-`sMC(Sc-?Bel2-<nXc9OgFkrSfxE|OaB~Cp0oBkpy$>~eT9BVoc&P?&6T~B)zB=aa2whzQ}l_BC`;@88;=9)Jqc^aZ5B|MM6*Sfo<1{Y=7WU7vSVhEdRcN&RLeNJtg?EbgN`vEsf-yszB<7?@i5`5tvT9;<>2vT5dgo@1@39iA<e_+b>6UD4vvrzAWIoK34Ho}U#z6@B9b2lES;oz0u=?R5cl_`G0Gz9K&`m7FmF!9S}skSyfRWLZrHd7(7^FPsvUENN~Lg7I{j{OeGP4QA;WL$+}|4@#<m~L@t{wjWz|Fo*6ky7fu3eRkFjiM4=nP;WSie(pMrEG>dNV<B#06<S~ws%2{Q^uA&H{|k%!Mqw*=3ZR+K<*h}a+?03B8jo^20*J+aC6G$eGEh64IuX>b#p^W%ch_W!Y1!={5AFAR?`!}vG)N`kYXWtBf*;7|6gRMXFalZ}cA_TjR&96Zvn*u;vJJLyv7X^TgD)m%JrMjy{})vjMfj~9(iL&?IzgDW}><~t^tN1J53I)-5^S6=v0s!2HlKznK^XXbJ{2yugqA(yEoN^I=n{ZIU-%1|_zjBy>ReW*aV!6S>LryM{-+<|-zDA18?PnNe!?r48z;(jJxyl@X&3|rp2ssc?V9G23*be;%FmO^&&<L<31{`^YpWNY1$$>}MUWvmb^Lbux>s6hxbM>!Rk2V8p*za7L3H^|AcD<M7+IX>NsdilWug%+@zr4r5yhuJPemK@%rEL@ZmhBneiKYtg6lr`rwQn9!dM#yGL<A?i+i}wbXgV_CX2P#k^XOMn}h=wD<V4uniq6^<<)4;>H@fJ74`-xub61l+WReLy!4-hzM7v>98>3Yz+LvKa^h{LUs{Q>}TeIU{+l7nWp+h~wk_`Y`!Zs*3sFUue-c+Gnhj2JZpDQ9LSa`q;$wO^LWx#%{bVU7ew*rhLswP0DdLI$;Yr84k{DrLk53vUFZh*Pw^rIJ-$YSm8K8KHF2`9SU`P`n;%%oIKZNdGod(?~71PZB1{X42A^1IqIFUpM$m;}ET~G#U_pKxS=I9Sc{`6EeEWP*p<ZN3A=bTRU3;=^%<n1tE&8DN3n=x1Z9S;$YLtJ&;auG^x59c^NHed7ZRZ_Tmu79c=LBp#y7@#kDB)%~{7Um6;5+Hs<x4i#r#sMlHi!eiS9+(%7=OtMDNufGLWhQzt;2ltjAB{$$!{A2EfCZuR8>vziFOY2Fg#Q_R{;Y)uoQAS}otWK-2nqvr~5l8Q0ue4^qx8RipovXju{7C~od8Ff6XrqYn)*28J!XDAL-up2punk(dSCdsY}7*)CTUiPFklcA65BWi@>gg-1`3aDvnv}r-krjr1MVlsu5#0O3Pr(I{$8uQvpY9wLO2SSe?6$`}UvrTbJkWDfS(P4S=zul4xBAg<A1rC_b)Jqz&a32(M6b#sja&uQ99{bdlUS+l+?s`PlwqT+O3iwftb>!rdskekrUcg2i3pUuZ(u?6M55%x*KNUZcrZFrZ8(sSkQC((}k$c|?Z=Rxa#vdz#PRk04F?By*ex#a4>)>Hm?~D~#L@dnVs@ABw1q?OfdI#ZR5ZotVWTfs-Bj3Ewx=H$nLjF0%8a$Tqpr8a-e#TH}2p7&`kb1m|PpF}f9f&?wX9d0<3e|m8<Hq6Wr|Nh}qIJWMNZ3$KR<^$Pj6bRZ^6IEFOp*MA*T3T?@cR9c7%x<Y*Z`;+;FXAj!BEdZo8VNWEGUv?$<}h;*%N}stxRdT8lc6&4n1WR8h_1jk)qj89#6Bw87C&3_B!-2JZI&zhe45!?uP;0|2H^gPzr+kuQT9rgLcJ)HO!P(@26h{*=H|U?4wP9mj~hJ*56KV*aiSlX+Vj?WF8yt8xlkcuj7Zm1s%1qbxd=eELv`$q898p<J1N<5o`8cQ*3TbzVwjhh$mmS*pWc3SD|@4&HO5G5!bs@{}*-SOkm}-06{zr$tT*cmfW8#Mh;3Q;*COp0ciMaM-Cz{aHjmGh)4sF!tjTy6@kudkT$wwfaRL1!)reqY+%m-A#3M(t;3f!x<3RjzeZB9G#GCRX>9NcxS|Iz?mVPE9@xw&LpoynBY9Soa>4^q4(>BVBju81J5iRD_ZC0Eu^*$HjAVzGc9$+mpD0J5d2FymC;_G9lyqj0?$fQX^FbWFvAQP2i%eeEfxc^Q-C0Q)n;qm<0{e;LxNMM%GX}pKdVEe<@m$dBF3A9^y-YyaB{^8uhKNrhr6JX^ws@-492`sP7zwR405bwBIrB1%><#{m=vJ%Ezd9n6f?hnDx5Fy1lJDXxo_==6z%z(N46Glb71fEsB|=QddBB1t2383E+Lw@%18r8vKG8^&eu1xvfvpu>hXs|7FN`nH`9$NHw4hpqO%A1(!~K3S{p@v;x@i7_w+KGVL^#0Wd_|gJ5Tzhj5si=Hgi=?ybx0n@&gtfPo(K~?x`JJTYLocpFmR(Gray@X>M-5f1X)FMqiGg%tjm19A=o0W2ljWIpov_#fkKvX3n=e@!hQtN;)4?8x(bkHaKz&WN(}5i)U)xd0{2)Pt||u{2GI+n2-K^_qZ1Ory+DdrX;SY6V?~tY>TA2;ZKH`>!5Z8`m9}9Nk`gB!!t+~!CNQjsDV|0Psk<NlSnzoy`o%0*NM&pbe|^XR+Q^zH6C(f!*=UB>H6}M^4AIj6T6IA<z3lH_ozX*9UY7#@y5Ybd=sBh1pk*!I5go(&XcVy}RU!u&9Y6LFq1F&SNu}6G;kl@sw<Zbs)C!5Iop4ss85s3`89H18MbNvT$<A!^X>@C(!$lKQsC=!`f!<I-3o5pD@bgJ})%9qK50V%(ctYCw0cM|h9)z0xfV6)=p-P;s2_SM{l|pa$5aihRaV)5(MiM!CjY}#C_3HL`tTcCd3`7(l$Zl-bM3~!h+`hcVd`!>4;1-Vo)^iZ{v<A-a^)=b^?sZ`3AcOR*Ew+B{E0cl|TvH&+<IviP9NvCC|DkET8{XiiyC;6F+y-QFsh&PqP_cpb-bz_q4&DQX`_<#84BnvZ$0Hyk=cl^C9rfOXLl01QVXDd{dLs-b>E^f}09lMoysW;r=Q(~fs%=h{5%TjNRZv;r5O)Ry_Uq=Oayfo({@^XR&xPg*lIR#m1#$rN?BKP1KT?i{@{QpP-;r$VxmtT8j7MxJiPx@&J=9cYL7K?fvlZiu&%aY>5XBrZe*h9(TJejwIq*(h6jv900U+q6uFHxl`uiIG+*xV{d61fU1Km3II4lSpsL=x<UD*^LtO8hAI@Jn{QO|s%x-7kHsWUH&qAMuCA^b+!1GZ8GidMBNjf#p6^pIFN?)6W>1WYw;=<UG1pHt30Ff}EOuPT}>W)8f23J<vO0}F2BLzAD-|E!$!Z~Sh{Dd+Gowno3UnpA-2I25rGGYyvLP{3{8q2BS0TOyMbvzg<=8ee1X@t~WU<meG{4<1+6$14WH0mR4f9mm2bVYJ7kWLmsluF|k~)dNW%FKD(PJMCUH`76mI@w!x=yIueaO)JoA;UBJAf@s2V9~(2xmTrmSsJPAAwsf*}X?1CanE6mGFo1QoZIm1$0uM02YKCOG=urN#Z5C**AIYTyBARF8IV&fUK2zC>lcR+FDR8S3d+t$tI%eRx856;6H~sIa`~72)z%Gk!%|3d=xC6xT4B&a@&gsx+=O^|Vy!s^}1>pueJU#Z28j}yuxr(Ded%oI#nu^FTOkHGhgtY51D=PBY+clypw_aElw=8yfnd(h7V4b%%fIJ$0{HLOVBcg9jW9VcG)p&J@^>ajBq*H&*XlKb=k=8}M@lFvV@a4`oJEs^XIL~)A3jPcd(lMx2__tJ(AUUv}X3cq0jL6e9E{I#C|J%>`JgzS6oL1l=;Ds?Jxq~({+kY3Oj@;V#EaOHCt5^5L!y`L721r59xl!$^Hsh$xGJ?=1gz?PY7~f|&uG+!iYDpAjwtINy$0G?ymwo6~@2Ox|`;+tRoxEWmJ+u^T46mCY3$J7k&SWh+SH?3pJ5r{0y-nWwi~*fQzxKltCUZP41>OimSeG=S?4X}In08Kc+YTNo-90CVV<P)OgqJ}O4cAP^5_OM2^qJ@X?v5K9nLm6jZa0>q>LKyye$*m$-twglQONRBa$2ZWTw{2qUwymUq&FVOV%8rh)5Txh-x59syLrFMsbfJA;H>u2>_uM;YwAl1MUHxQxI3t1c>B=#97V&#gWHcOon6^<d+%MLdSCIRFlw!2PYoL^71LMjS*kuuZ0Z}VWMf8;X;+3E*Og&F$KP)~vn0ic$w_>I#18k!q}c23#!bfA%fZy{sLlbH;5|JDJn<d<kMqf;kOlnUD3mTBC?g>c2-cF2FYweeeN70N7t+>ick2Jg#;Q13FVWgZfB25h*A6_j4;COPn0Y-|ixC*!Ll6R3#1#bd<n>Yk;)tujkiCz*;=kA+5<PwWZREm3NB5JitMu!sU+@|Kz3M=?&DRycfhMjVrc4Av5xRb2QZ+(+!&v+pLv$_7Y>sxYZ@_;BZ=#OOuRdRiCfdpJHT>?X5(X4laiqI747d)IlYCH(^>tav!-S~rm>X*!ZEV9sr+VU@DjZ^8$NCtLU7tp?q+?auqey>3OUNrl&6e^-vQ-u;ccLVtt(q|YB(4;WgLPyz_Avhn0pNjZ+9Gav&AJaKtC~*d;jS(S1c{5LvT38Fy5wmnq(@#8rfHYxDwDHO;B6%p$4gmp_&Sj-vaHX+F3n>Xb_YBNBDQ)f#&j)RThg3{#{yUFtmKm0fSvxQ!q+8DAylOA3T~tPYLTwuKN=8CAiqNMx4i4@^419icst~Pv4oKD+Q=UwE55r6uySHHBWwt0GWS9ROI<``+ycaI3(FN;Xa@qTG+TeD4*^mJ{L0DvYEjW2_3~Cr{NZOQgD{SPAndZ4>K(L*U>1ljEJ7r+W+l#X=LGU-bprFX+0gJOhAlYp*pyzWvMv`GMKAJ0(t!IvoJh+(8lpLdNIOD;%|BUXSlVvBa9J)PRbJlsPSFFQ$%V0MR1h2pb;&rcI)<h)1=x$%-39Zy`f$Tp9R7T9HM#?V)m&0#;i>!MhTh>a86}*eQDQsnvwbr)`@_Q9#<S8DB1<0msndY_qCo&i)u&K^9nbM6f~4+vq6S@=V_;K)dEVD`gJm|y$bS-+F;&O~vS_-Sz*Q!KM#Z9ZgF7rnqo%LeY1JvJwy+6f?!d{{wV;}cjAn30_+&)2Vmf|V`4xp%?uFz74)m-M9VVf$;tu?5q+a-CJ-To>5sq{SP>F;2s{wWIRxkOZCxDKMNC%wm#eAvqGL=x==d%R(Gw$=wpl0@X-Nffs4HNQ$76h*0(J@Fts(w2a+=P2{g+^#h#Ah`unHPhNZ8g$i;pT4tPw=Z)r2|7_5r|qeQ9YA>JQpeMDE;3K*N=x6*LuwF@+W(38;Nsx?26BplGz(Y(%PezSF-wFPx(wb%4Xh}TF&HJ3LJ;fmb%ozxgm5=_1p1;BySbz-caI>!enwu8$_W|^zNc{H4*(JH%%j(x0)^!CEL{m{*=s`mApF^oY+;MP{fFPOqoSiLbKBuD|T_Z|1<PN)n%b`3rfYG2n~f8QTi*(d-uWfZ$VV273GLrntfC$)RXhtz@7W~8C4og*nX&`IqT7RE%cJ-6JK#zR*9muRSFWhLlng=I@$40;bgCf2d*A1XHn)M0~VAAZQGYdsdNSQmk}Zk<{WnSF?dc}_uQN5hi+>{Cuxs|rq|`QAl^ri;$K1tvi>Nwp)?hwrzfO-bwDvX_n}gUmtQ6s3<X-0{ZWLrL}s8=+Z}uZM1gKe$$QaUsp7%lrv)5b|2Np;&{GKBQ1)L`oPRD{Pr%tsZ4~|a&#(jq3ZU^LI_l|Dv$rckZq3kWfRQK^H0E=tO_KrdW+&1d1?qCHL-Fu7#<12|GNb;a&jhJ3G5o)%o|M006-G@reqA(A)P%*(PIp6tY-yH<2jVdX3?xNoyBDWx?FrK7qrU40e|nTRqgjrAm*T5L)-!f$y0k1aKwW_S=&!w=LDT-KZ3Ea1V4oFQ{Fl1O+-8M#5~%}sVtu-48L&>^RCO%{7EAG$iJY?)+3<#iQ7Ll$Xk~j$?Jrvhad~LpC5YsH`HPyJGm!9#hGGEtCxsS!D~oKbb@buNy*>xnamfi=a#-$cvdqKo@6dn#d0~b)Care3k-Jnp#NSR_do{_kPYDeg^uQj&H@ZFsizdy9_$N=#zWhZj?sqjRFh?+X7@WAY{9t=5&K$s>EsC7@4Y4Z;1ydbT9<zgx{kD4`{P*kUNN|9030q}KHikan$meabUtHAXR<%L-jlsPdBsHUa6UFL3-19SijT?yXLZl2*`?S2oi&zK?oK)8`+mV?%qwB<?S!sbTHG@uv-w_j)8l+8ICDE^uAeQlZScIV+K=(ks5e2Y6Tu9{ZCDMkfcDNah<Bo`nCFwx?N9F>20s*Cy8MIlXlxa3-Y<dT?mm52b9oU>sH<&@7+EZ5vqx9E@;L+O^flw7A7#0LYEu!5qpsJO2u^=*9@NWKPyiVDY+J_P77}ylyICAAJtl{b7N{)eUi-g**;tPph0hCkGU3*i0D6jxWZqGkt-&_({<!w}yc<k(hx$9<4-+_QHJ71zNpGwZhhY~TQEY;FD{pI*6ocqhVYbRC`!$oWC01VJ*e*jwq76aw8@B=if|FAfHUbDF};h*z5wYinxuLq~=v4`yld6;R9{2St51CFFM;4cYf9>`Nt!S4Y=M5c0I)RhccFCbn0VK)GOq{B9&-qHd1=Npi|r37qUqW%IsE}7heA`t-a3ZfZ>mo#S2?||zwp5}{pD9Gp#27rJ3%mPp7m#e9PDV-NmaVmLis5yNHiC{zVJQ`so7hu+23bRX)S;A;a*;GnYk6SCbA66pB2l&$#rOnEfHxK!Rmr(}~QqY2e`qz%suBIfWG)L|QFtoFAq}X=BVw+~YV)iLzEu%ehEiSLHVISM0vA5X7_#@8Hl>F}hgF^Fh2T%hh+)*nD5d8;!ih4=7`@$_XOe_FpbMm_BJg@Vl1t>9X4n=n3-*?HgZb~^L2q}x)dL*_c{N0pD4y>n?Od7>O%r6wG%oyyXA7qm!j)NP>9O|;f*D~|cl|TG30tfWq6h)^!L|1bu`+U!;vJs?wU-FzA$~4M)^s^odDu)A|PvP!atd9L`OI)S0Bb=(gI=sC<1WH1L`I9Pr@+e~j5lV;T7r_9X4=z{KEt$RMtUTecINkT*c-%|ZlOpiD_kUZ<xh{fRHlY*>0H+Nsq7BChnTvRtT-bRwFMBe>#um_7;b@(D>$YeSh|SmLU5l?c^41rCXBnDZCg0ycvx+i@vL)ob0)<!rO76U-waUOpKpEn3cgstz&B4DwISMm(*7op*DN(iV0*)+*1Lc(6LsNV<jpx*y_n_|;PxVHVH%i{PH`-iHM*CY22I-hm^+J4jW~V2ssA67&8i0*pEAS`N?Rg75vQE}c9oiDN8>L_#He07nz0W7Jy0Sjtm9VTUBa6#>AGX7DpnOI&i6WWi$4xLHqQM-UmF$H&G>oV+97O(e<}<JIXXaLGt~&i0-`_V&m0Gh+C8N&O3T_ixfKp$PekV9omN~rHJ5SE<q3h!vE0HbbmH?ywopyK}jFrsFD@OkHL>mL#y#O3*0x*04*ynSQyEa^<1tiuf;gh$~$#gg*MUdL`$>wD%Yi&N1VR5!DF^>e88yaO;0nQqloMqsmry;&DNpUwvFzr$kd<TC0BS+^f4s_2bI&Ybl0^Ahsk~?XY$ljn(E;wQO^RenE>ox^-$d%?Kn=ofTw{I<zG|Qdd1bOmK?E#ZC23t~ClZF^h?{b}jG=AmpPWkfwj2e$^OIG@bXfYQ@Jrv;7{5ny33ToeI%U(i$-EF{TphQk(`PH6d0?#|{vf;<Jz_`ghR+_;pwV+xo3GC9YhoUd&KF3o1n-L0j#l}6CYO?vT`a(K6qQsuXG1-J4LTn~JiC7{J+6*)5+FcCu$Gl(9kWvE-;Z~SwV)pY!=NI{35Qk__HSLY;nZWi{37iR*i*0xym3QtIGp@2sRC#yoRFNr<=)#~}<CWF=bQ*jN&wln#%MYi#<ACSJV-PIA0;<yFBrLE})i&UG#YwAAq~3PhZo5Q8L}A%k75|B3ySuU?(OogqG~$e%ot<faIvgYdKLTe07j!j^OS?7IG$gM@NTUM2e@pio7d}J3ymvpOWb@casM(|A96#TMaiO&A4kLVbs%*deqAm`|#nF_bYaGxktOKebC{(|48UB?@9T`kBo{o3-$RSd10MB-GhtAt(Wb6joz&6Vcvcy(>R8_m(+5I*2Cw;RLe4B_b#*^jbrx5gh&rmIp<mc^=|J}jY%veUA;nF>H4xJkyP(T*QSgvzw9=nr1cE9wfz?I(q`(x(l;>4&(iDSn`=&tp9;P)<}`}qH0bZvcEg6_L-V<q`qyXbHOGr=u2up$Z|h$!&DLS>>rgviflGN+5+HvlY2WNcIUA0!ZI@TP{Pt`XIRwjw!q=2dt7zF~KRkJ5|GPl6D-V+sFB0`mP^U~pKd@<Wk~P__@RvH0LiewPlNT^~Xin}e3e3cYORy&91JJ2HQCm;O$2<k%hA@kNi^Ej4WT7BYO!zO2x>(|6n1UyoB_Kvh*$^`r|*X#6|I8k&XBA}tsM5e{iI(h&@n=O{K#v0)V&KvT1jMqyf#V3Yi$j2|CthU`+p_n#Agk>&B`FWnwUO4$!-#(KbZFE#uK{UaGmK1Ueeon5nq&H%;joSRw*rE?iw4ZzqAwwp~NLz@Hyg~UUjz1!J?4C8D0kgd(T$bv|Rb=b#|rXziM&I#Wo3sFml_cps9b3r7JL#>LMA7-V}oD~7d?naVlZ|_{A?ANk6c6_b_K3y<Q#_PuOLwl}4egotHhb({zJo`m2Ou`eYqX#5{!O&<lPXN{D@!UwnI<NsE&1cdq?XSkzn2XP$_e}WMGjGp9K`MDNqHGYAkTP=X96uPF0I_8KOqeDHgAzS+VxZ`#?C^Rc4>m#|GJ&#O*Us43^BT0S3+cd-ZXU=Zrms!kcJpYf=H%cF4Z}L?pPHQ<9MqcysTPIxBn1O?@JJ}Iz!I<xJV0DLw<>uKSOFA@Ua-)v>$)J<^_T`C9!!PX6vkAlQ54Su10y42RaM_wRims@sEMINVKbJ1=Cvn+0L6m@1|lw&+5>a*xI=^j0zSfkL@~cN2!tF!B@AWRJQeC3@9<0I6m<YVA%fz`K)Ch%pzSuIyWF{$OEEL;>#p1T78#%qe9uL0$$9JReXrxY>j&expulL4>=Ak{NX9|tW<972o)CU<I<Cp_4s92_tr*;#2j)!RI2uI(LFd2tEu~8RE-Gf@?JfTwzPFNG`A_0~?kgcj2c7G84@T(jWw(^iC4Z7^m)J?Mp-Y!ubPqbnk^SY95I*E)lPS`B?hD^JyMBC+FQ45#xcTnqT0$V1P|&>$9X@v_o#g!ycm23M_kJ>JRO?ZV126hBWar4e@7qc39HVpleo#SrF5S7EWS3$;*pHo)m}QKxACwZ5-bcwjDgPS+dw0Cs-Gi}75Jo4#?Qrx*=bYp`!h}fVJ&%%^B|iyD0uU%G;V)yiPNh|Nd;b_)AGGwk)Uqxb>o5rts<FLuvhL+|QEMK0aX9t_C!EW-M)NQZM+IZI!9TTnbeK6#CQCh+p@+%AQPJ^q`xo1p;p@!nAu$VM5dbL_u82T*9-JH%b4HY{yC|JlYMnkzHW-`Ts51L<IBdfnar-I;<E#~3lXKb2e_>P2tbi^!oJ@@k%c_MZOVYexu+gxvfN(CIxyq59P4TfvA1>Ow`{t&Xc!Nx-i5+v3sbZUki6lw#a5N0VX!z!iO_9E16(q4lRU}z-hSL33FJn3^mU{5)R8=)8imH_TJrIbZ%&4vQpzQ2)tl4m~bEXeulX@^P7(1gVf;`M(7uviR)<zF!F<2y~WuItuovrGs<f0WyWu-?h(Hu^1BEDMXsz^L$rIO60)12AYoP6!{5J4kE*wsjS1Xf|Oh*cC3`Y^_+R3e=bmJ1guRDdvP1>#**b=Zx6_lSU?h`5^ehKOCJA_xdBRN!3*i=eX|57WDe_l9vSHte!^s){AAjGo7`I2FA_nacZlQLS(&6u%g!a#bM4F4t@^?1!GB4TeQktwoi|JSvpRgh8iOnN(OnI2Me#M{KP#%R*POpf=Pq^#MGygY*cBs11vajkRn{8@m+<rD4oDrA2($Ek<W`GwBA~$ZYT?njDT+vMmckZ<vMIz`>dubu=--G}8oxhi!(FiHV5|#A0hJJ1M&zc~9-KsTLDi9L`#qDypifVv|i~$}kPfa9Y(`naoOb<H|6IIXj|gsAQHhsim=2L(%DI(sX#Y!ycl}T2MSX)J_PB<@VEnG$jN`$oD|n3A4N`CX@yS4cH(KyI>khrd_)A<EDw%?~%&>IH6hv{&aQbgh<xL9H)H?H@@rVnojq4+)csDvvCNAJ$JV&WcV?kWqp(%iU*k+io%KyJ>Pr|pjBu*8Q#5PmCo{u6iI`IDAA@w+@Vx9n*5q;w*RnVsgfoYY!%ek8Y)M2kDNI5p3CJ@P4^74mJb#RO+~-fY(rC~4U}GXkz>nvdfq+C>3D3VQhA>frp$42STdb`rv5%UoY}D*mpQBL$>nmPU_jV20kMfv62`eaG&mjuV{*N?8g_1Ko`!+A4jc{#dtlgF^WqRq_vyj`;&6bj8T|ufm!(hOL^+d9m&Vk6K>p9HE+QnQ`N+t4WK5M3eTiZ!lv9zI`74jI4i4y*idN>Fq{ckY)F>SMDs)#lGIiVZy_;T|=);;pq&G<zZ1(Apv7W4K3%T`JHXGe_(n=k{*T9xV{=B6g2(z@x&N)~z9-2Y5hQUlYQR=~ttcf*Q(}GzlHbqhS8e5A>*1oFylzq6m6es5pPWagaMUS8KAM#TtPfPrsQ5p6oWwOcFy5B;d9JJD#>&VSa6r}x|#2kC6p-7)UlUl#*mgDP{&YMl#Q8P+H$k@M`RRJS*(!Wa0aAL_~|ByeJCFayEd(dS|Ww_!|_U6gMVjD8d%51=J(6_Lc^|tH?S_zjqOXV)*ZB`yt{g$K55=Q&zaF#hj8zfPO4Tt82wG+rS2HDTZVt#AkEEh@Edehq2nAGK>K?6I8rj@5rE>A{+Nd%t$sI(WVHWL8jKmZ&dkck5lc|0CYG8~Q5ebj*mlnspqN(7~lL`6gt%qXG^Gyn`hU;s%P0Pe2-KRUn8L2%9q{r|#JPB}2+T6)-EK;J=cXQ!&4{libiUO-$}o$Pv&3gK}+#Z{{rCW&lIzb1>HpiFp58Q$-XNvCoW$lA<H2ZR}VZOH0Au+v69H8X8Xf7|$^5d)tTdMLJ~OWV6AfOk{CcWdg0q4M$G1>j=>)zKS*FERW}GbL&V`yaKiEKdKvIfe@+H1o?wDu&{Y*VImk8t(JfiHo|Lz3HhloZFOMw>xVAfk(jLZ0+MmaH2QMMB4kBtD9Ehn^>$HF04~kxs^8#=(7Ev+mk3mSXHHzWdk>sH@JEdFn$I#P+5q@M=%1(yXM3zxVGa9+ubXifB^Oclqh98+`JLvr1xt*&*1l+S|)FG6a;U=viAvK&>OdsHhq-Z(NBu1J+Z5Zjx&(D;n)*>>62dY5zxS_0a`+c6>t=7=XI9QHg4dY`~oW33V0(~hTj+7Q8C-Q(v30Hvhz2h)|HQULjFp<l_;NK*R6`9rSo+!!w>WUu?sQb$G?*+rz4i}22;|w1c|NzhHx4s$X0~D|G(jg7x-!1zKa%`jb<XKUci@qR!3KG46RY1>s-s|84U<@1?&DFzetvvxoKki5hqM!c@zwHJKs}LG^uU^5;3ABngi#B&0FMh)Yv6cR2N?_YMik%H`*YVQ#Rm++-Z7<Xr@i|Jk^OuvHZa-A|?}uD7Dat2aBFI6&4nuYPqsL;RZi8OOeZy<USk(s(MsnF1CQLkq^`yeHYs#gv4mN=#A@Nj#r-Me3{ufD9(>K9Xur`!zoofRftv;CX2j_W8m7b<w$+cR&*s&jx?!Llg1j)xM??Gy060d*HQXQm9fda0yFzuu}--9LX7@y)_0cvp-69Z{Hb}Moet<FYXk;nGX&q*1F6{UJoOWTZ|5J5{a-P9yzP%;90VdNXJ(SXA|w|wFO<rb`&a`=iBTka5#oggc;7aoC;3yoB<jVVE|F%`?j~5&5)~&6KMKp+8+Ta}J{YGSf^N9czJU}ebeb*h4vWp!Z?c*`YUht-wn$$hUoj6kV#9;ogHI%3X)W-j!mz~oJd_*eCEYJ1F@k?{0H_oRXUp6kbEAXkY>^Brek1|Bq`g8KQUZ7mVK_>7HzSOTNG}3+6=aY%>o?KfduQTO#c2Y`rw=t4SJ-fSM#!zqFAr|*zFAsEX&JkHkLNK^Ek8QQ(-GhLNkHnJn3L_CZ);idf&A#!3c`LF+B1GX2gO;CZNih+T3pRg=Cy7_6pB0veO0?D)TcKcTz?Ycn>M(ht6P@7Nv?^wHQKE>a}4FW?0|A~DUy@5M7DJ#FS}3>**I|Q)&fVVA5z=z<PtHUB-y@J)(~?bqnu%1`CBel)LJ76x@Pw!t>}kO39)o^^0OGezSWs^c`SKKo`;`@J7PZk5cAf}@bA&8J)%K_AL6h}iSj@`%(-hj+kFrwhQn~1RUg)ZoMDJcmDa(OF^F0=q;0lRJl2KX()svjq=ll?ki>O7(DP4G%q||_GS?7!ZfpMS^{0SMz3U-|2}rKUKUVM1PqATGAl^f~Wpk#Dqmk~Dx^RM)_3qN0F!dXisy*G4szv7ZYz7}JTNeP_PJu>jXI54K!wekdmazGf9Z^4+KJ<q19RhT6uSRJ1B$zIL(0B^hc$w0<bwF`6Db+2zhn-#Wb4Ja;kc&$X&xOcY$srk19t3H?>V^VeLlD7GY()s6Xe|gV(V@ONqHE_PqUfZMaKUm}28QdBkH1PSW#o4ht2#S7f~W*iR|0`|6!OL1X52gvO8nFkrZIxT%yINYUu2fGp5?wo7xD0XL(x8BHZ4puNi!;}&7o~m>PmvH3x2ghi!)bpSvo;VG)Df4=w22-cY>qCV_tI?GVjt}=nGhZGh)D2lipvs7Dk)OJD{>Z(Qe|X4bTwGO<oY&kICFBr2-G;&DGayj;Gx6I2ZiSVIXU{ZSJ4*(DaZ6hbpjs;x4;ZsQH;+NEM$q6a*mzS_tdce*@cEgDBG|)^P?^@Q4%zt0f=P$=>-_JwIw(>*xUEa%@ieTKE9M0}5wh^IO<*dTZ_hRk{U;9SeGDHWaaJhl36mdM&Ser*@UHJS1k~B%~K!Lu8))IzB6#SKQGQxZ<Lcm0yoFL=ZtJ(!6IOAmrUS`IHKu(GLl+*-XrbPz2j&`6s{n&f2VRC_Q^{0u7;znOLS7LOFBHo)>f?Lnz@zcKI_xp>f3i>5NbZyd`GXJZKT9NZPf76@<}_90i0M-8n9bvn2nsSh#I!MTqSvxa-(IT1yabCk5MlQ<Z=`VK?3%wp1j5<L?-2Vksed9)G>?9QKuxqGV#+wP`RB*kcp8iE_}@2@i$Afe^&Y$k;f)CC-g$9!Cx*dB2f;Yw5KlW@0yzh?*K!<dvb2eq}Hv!h@Fm?})xe?!cm*@&6I1YRO(Zft`_9G~c(j5Pg(_XVAGD=wU8~HH+_D`>u}$65#mP(Q(uBqvVXu$`?H9g-q_Iv-s}PUQ;?NFu%Hw0+iq2qWc*+la>Riah5PM_3`ji^Cszt0`|YqRN_pS%rE#wh_?JCXm!=m8YX906S+g8GL|@tsHwGwpk<tCQ4NCSsi5ojnmIU*j~CEp(Mbg=tf(#i6RhyBk_v;2L>N5=q>BEau(5P^wMt7H3=L(CNUK=|=eBM6<9u!RV&Qy^?sdEZf9~x!;X(H%t^tYylis%)<10S8vbI4W!6_&4#M`=l(|Y><?g@j;kXvbmXkk1R1Yf$N^i$qF)%o_^Vxu{4)qc8G^S?_NTE;<hjh>(FWeUWIf_aIEnE#JLbML1Pprcu<2U7JhPCs_r9{Ho|!)yUJsy%zT3u~e%S&XY8#e>GYJ<O7<!ZbfvYz7_VgmQ*~2W9Mrwnnz0haD6e_m#_O2kqcB#8q)|>c=H*A1j+Wij(Yge`6&8KiYayTW}cC;t$6~P4aG=$ntEe!B-aZLJ_VTckBx@)W`kY6#tYuU(*CS&kT5WnArd#S!^EBZMY)(5m#Rm)PKaWVLa)rn942eKQLrIx=B=b9#KZN@Dv!K3yJpKk(b#f0Vu5(<tHaW4pvx_;|`~p(Z(a>nKpR7)xz0u7QbGN`SIgO|5V&S!iFgzSKK8YM4w0RU82MYtr{!`HNf4sdft6dGNMPm1gXj^jA*U(;Udx9eX$#~s8=}dEI2Jiu$wM*D{OImS5>EmDV+>#w?dtaNa8XVo#W~b8<QVn8wYLv33C4rD9KnItK&MUcYvm_`dMEEme%#V6figugQHnExN<0%yE%+cx~6aB7)YV^$@aG&Tb2ClBqh{=7m<i2-IRKQP?J7algW~ukuKX?E-@5t+$>g`Cv;7OLg8g+uumEC=Q<%a+Aj;JF!!(gG<{4ZB19gr#HUB9H;9hbSGKmO*Kx?)7-k{_K&)u_hR25*7NxW2Gd~F+aFmYGL9r;mC%$UrfIfu%{GOTzuGqA%1A5SN)logyvmDK%R29Y)OCMEjNp&uj{ZS!UIUp;wUx?uiC=+t4R$eJgXFdt`I*ygsfI8w^d8bB0*=7TIn?SgZ87v^>H8BCg@*0S)ue^E}mlO0RugQb10wrR3t-MD4%Ij^3PhT1g(%D;-$5YFV|5iJ%B1^m-r0XHZc@?mSGPVFRuap4imH0i1^{+w@w5}iONx+wyrK`rR<{Y(x(k(Gi({~aIt@n_k&F!^r5#k58A+oFFiOu<WiFZ;Gb5=4zTa--PL5wH?oG_*jO{QAi+jhVjCWnf<L={!~34uKAiUimTQboE|7Es(dojFuRWD@&S6(snIf>Ky!?K7S54mf~5lgpAAlg$YrE<v-}7lE6~EOvof$%By48k1=k3D0l2;L_K13wRY-Ey!De;G<T_4qXL|iD9K>q#+bYy4FD`+(eTKpR=b{<+NUlQwxFLT%aOK3ZqgkNZcBV4gk8~Q>uy%SRg=wMV=Vv^e^)K@E89Rjr-n7LsUAp3ikv)1b;Yz62z}e0%7lM?xMiDlM#qMb047DadzZ+9oLc|Ey&eF6=mdv#F9wtB^@91sh0>eNDx5=@(T{1H2CxA3TH(v3IEllSl$~}KU0uW;oeL<I*M1o42=vv7VrgGi-4F)@|@O{(p++b?{}@k8y49%w8~xU!O(qNIUyyMEU;S3nc?|S4*Vq!0PIw>NQ#rm(QY@BGKc|K&lG(nnXB$k5_)~;lvM$coB)0SHGc<x?>uN=R@*;`I9<oV7YXHTmnnsDEj9$mkF0)F!7p5G4|PM--Vn`x;=SadBt@wQfe4HGB^1*HcfNXl1{RQWc83*$K3P`HR5`tD_2Gtx4613`dmOlFh~epe{axid`FFxSw4?<`nz9`Czr~eD?pLm+yqHyO7PT{6kskt|bJGxmM!P!vg5Itww*1G#PHAEyl9T&c5Tb96t29utZD8pRAPXz4C@V2(fl#u;N!^>YCE{_uT_nb@kOBo@y4Lt1@N3Qx-S6dH^zCy-(VgcDvLO<TWd#L;2kX=Qw4Q+ut1h7US5U2exam@6l<+f`Y?yv6-k!AZOzKc?f2%by`Jzd_J!bg~XQ8U}OAoY`h4WDw1&?+jnEfh60tMy?WF>aVv>TtCvby_XIxrX{$5&e8z{+Rh@#zsPnZ%&@Y-0!}egUS52R8gipe!-qqBnf8RxOI0IgQ}NQhtImcoo&C<5BKoz$Vu8PA<w0B4*C_X)_uFJuLO+zS_hC$<j0#$__44NpPVtV|Pr4o>-0Aj;Saf&P!ef(6Xxs0{<?%*E+6Ncrtq4MOtUV=#{frd*mHLSG{6+^r;57So6P0W+wt+lC^_1cK1Bo<A4i-LPCo0%(U2>yn*#cW$58U0O?MLVQEe$Yz3Wyst-)6?%av>UiA8}(c3>d($jZp-M-dd4klb}W4n6BMogqf+5p;mC><oA+V1uK)%+J*u-pH8er18LzHjvwl(g2|ETCS|@+*hR>bTsESx{a3bfcpt{Muuu<XV^55XaBVPspO0T?oPxp(7^j*XtgxTr0+oA(`~44jFwW>FboJ+E<BY(Z=AAh&cun%LH^85Qgj1WdJmvK#}&HM=C#bds|5M>Mwl{2OWt7<W<XXuG)!!4oVtE*W`rAPN`b^huYj3^v{h&?hs+9vA^0@qYe3(p50b@CAP4ugCJ$|9BxI7y$oWhjmI_DD&pxAit)Rh)GiEA#0qADLIk~R+h*1~kWWIU;EJCbb%{M9!?byqb?#Nn)$Yli>6tKJ3yivxBk9zdlNq3S#Rpw#B<$9g=5<fG*1+^hLVj$?F9TseewVGAn}(|Bpol4VDe5}PMBK=~p`RT8O#UEAD~!EpSRMoh*t;?-{&#IhT>P>Ta<3o*uRgo}5YOI;2bLq>&*O$70(V&-ao6UfcrUh+|IM)}(WmqRGVf{0GiEr+EaY{N(FK?RM>){raTwE^lTOK^AgmM5q=FLxfhtItcy{(WQ3azF6~{*agKR&=9w|H+eAtt)PNHAGzw-UaO%s`H9NqA0OAxDw8HfhdQ%jltwk~>o!`2g@@uT)o#Djz0{IxxLfnlCC;DwVul!RMyb!p4ov)Jx{5H$iU6^X=ewNNU02R=KnLCCjN&@88U3+POEV0v+@=KLQ+Q80%wjAL|ZQ!C713EW98qiqRP9#Bc241OZ+oeyq^Rz(3&2|+iOMB*tgcN;PK8(?>K5K(RIfInjo!A47Rkk}nC_&vQp6Yutf14TErTqYSHRMVwO4#bsLK<6L)&cfxCoSwDz1?HDVxDj=<=p@2<xIu(~_Qm&VLfzN1ovXMmx>>!;`UNaZHLF3jPAs9J#n}aDFewp+xKBaLx1Ce#({KeSmyLpgiPkHS6LcC^ESNRc6@#IUN3*UW+1Zh*st}S$MlxU}Tf<ClZh0sztpJrKzK&GkoSpWOGoy~p(k)&qTEqJT=n!5B_0^cx7xdnoHbQC5FdxIn?weUU?OAWNnEx+XY_P;Gx#0rcBW>EwB+YO7+w_buSgE$emYeR(VKgZGdjSxjo6iY0<S;HMfZ8(a;s~J*t2g9ijV)B$OHf4;82Wxtkpr>tW0%G8PW=T8p=U8=rs^~5WRV_T*Poiev3kC*N`k+ED~{c?+qUktZ%ri=O>&zvQ%JpKB!3ZCGhvD*P0SBeeY@oX?guMMqAZdX`vXJZexc0szQZ*6?K2;;WhSpbA0<x36|WzMYY;t#&v(&dH|S(qEuD}!@s*>+dfgU1aQo2(qX!1k{pUT`YcU_9lWnmTwK8A1p!VKM{F2WCVLhyn>o8}dz*SN#u?>eE{Ac^FI0Rm%FRlcmIn&S{Ju*XJ+JKwedc28N)Jc=bYc~yf?k0>aujX@*1LvhUU6wwi=yYA|DEQD(EV}!ey3~P)%l+@%K#rNu+nAgHFD#hM>;^wHxn(q;6BOATg^~`UUSx<#SuLufG=g>jg5(sj)s51zvc(ROBA|^u9VD_y^>FZEp~{H?KKiJrpG4$bij=2L1q1m1z?T7otA&Ttgp|l2ZpvYQX!78n#`MgVKMSrW6mD!INavAkF3O6S10#KYp#d*FFh6NDo=cXTk4pSmXC_jIj3qH<7}w2muM5touA}$Hln7nL*(d%0Eq!_G5sgL?c%W-6nP<)AO9;1bKywMvJ>AibL#|-wS-K~&`ngQqxQT8l`6Fk>vhFoWsOKtF^tDZ5RW@omywX65x7nX_Hb#cJw-psbaKXS0)0&CrjWx<^&E+e5Iiom9HN1gmo;4=R*^~ry9Vbdwl-7)0D=80wuSlbukz>c5DbznnQ7!hf7L^uFGvtFwEB?KCPV&X^`wBye^k>vpOXm70<1R_nY-T{L@!h^A_Fj$Tu(H_9DbHy!-?=-xnvf;McnIGRn!@tjWhX?o9ZJJ00Z%wi2F9|{((dF^%*Xl?YjOodOBZ^FNO?FIx?XM}?uqnc<(6n*O@#~KVWOi$;Zh={_$*H&W2<__yiqaPS(KIjm(y<}t+cOw!I>@{o~Sf&Q?x`#-amU_+Dorbp_dpgrLymi&5kb=KO(mL6H4_ySX?>!UzCqwVK!fylpC4aSAre$+>}SXfyM{h%DSu>$Mv6Q;BSrV!fXu-;`M7QC-(&a$|R!oH6&%9jXTo_E}ivQv!6MfhEtA?PYjDrNl5wb(2+6aEu90%JC<P{NApHSpXB`>2^UR{)?_~K+4=6tcb$1_q~c@i@!G^v#L0i@-iISQT(5<!X~v2#DV2({CRcp6G<4Z>v=BEwr`;(XZ{Q?Y{90=$UwG;r+#o6Mo09;mh73<hp17Fs4)O%C%UO`D-K4Y4)v$d1c#_l>dj(ja3bS$|&Yr&%m;q;Dv>=LzNeqwRSmKgNOR_*QNWLb?QwX=R$r0t9CQ?Gb7P4}$gV>A!P@aD72?eGII@01{VsTmd7$_WqjgyooNjb=$CSx1z#w%@^*%Tp30Yj4~px_YISmv!)f0sox6cGvSD#!!$dq&fuxJmJ#+QX#GaxG4>1>Dp+{9=uU9VnWPQj%m=RMC;=NMnPjI%e}u)KnZhB4qgC<#ZM|Wb(1vQcea%6tpouKVF~i$e7n@-x3)qFMS9(=HL*>-P5yd$nD^@KN3W=Wfu(~wh}+%o;#l0ua#2)HA~Nq%_f>t58UH8;7Rs%6Ed*xn5DnW{J&siCu+uN;(-0l{vf-}*xtdb-^A(ef%t1Qb<-D{D2g|ZV+dOQlsaYq!Y*fP_w<J?1PR)11j5L{z<NcJS$mFMbaZVvd2kpH<9oLmi$CMiimz5`oitOB0>JUMxlh7uYE-jueB!ub3>!U8p!ICKO9+AaTp&dxg!SQf8oltWOz8}nOG1-jww`~Rssx)@4_33%^r5H6k4ZPHszAxOuW@3P;@LA1FyhnEZ|rTfu!BuIDg49~;ZA&Dsqc<8X`_brC2j}f%`^fXKWGT_L;I{YHE^r-3H(MW3J!_=tJQaxI@GkvpicCl3oAfAPoa%(cJ76hSxS#b4uTRuwQ=&_An5{X3xiYMFp`5MeohLMd5tJrSgB4x+tDNJfF!|p1EDwfcvpSc|EpWI(U}7M?DG7mLeQHqBk&QYg4Oa{NiXeZqzi;C>@il|Hjh6jcC$g!BlXY(R%Re#19HUVOiO-(Er!Qf#Uh!i69eE6iLY4&LnACZqGyOo90A%m?j#<9w&E$S-HP-yU#@(S6bke2JnMZgEa30OI=$9}4Nvw7|FH~9B8aP|)2O3P$+f2bHTKQ@ix$BLam9!vh0Nf7_xc8WOMdeZ>cJ)2+%#;EXlP3b+@w&-X0#Lb&&@_=S$P(bNP@Nz%TtGv^+<$`*WjTO(3}#+wdK8WCFoaq3W6@72SWlGVK{V_@g*{)x>Kw!StqjgK2ttZ&~EleNh!k>t0pSdg1kldyB0S19eRK$*__clV6$Hi5t;7uT_4m;0--_<F#&3t-0^RdsZ%bUXSl9rJz#d`a@WE$jGGh|ZvUih^8=d1)mb*%0-Q4ivjvH^ws_d^AK3C3ef~>R@oxd(4LKJ3o?THU{fSqD+D?1rL!f=fgaVA~<$x?9kaSwiH1h9J#BGlxnmRSoM#~2!obb089xxt@!vg?z<OhsCu;KcFmzy9VcWA>k^dX)0rg=^)hFC1fiJZY*!j{$nkLxm|w(|1C7|*<<`X-d|<Rymgob0yxjcv;wOO1AHAWW(1Iq^$WiX>>^BvSskyPZk0z$KOfG9`tor56Cvx2QFSxTBp_gaQB#f5-=)65?MSI9y3s;dk9cPrIn%*v2!AxVge|Lv^GME{v&aN~OCTIXV=l40Dl#eeiVuNCX6v!VD7>MCL)o<br(76+DZE)G!+Di3qawt38HZRG!^zTf|xG+a1M5;36=XF<xEN=BGV(hpU+p?5Za5k!GMcgRLrIt_~ZeEI&AFGCg=esB;`T-`>N(o}PI)jVqLb0g<HbbSk2a7uEQP4JYy<6Qf}MT%6zCtqi|=)O1qTZtXTHChoYGL^21(KqPvB#ZBN+;w;X~4y49?CZWaEjDk9wSE9;se#p<+af`KWoHJW*GL%_v%>k%&n!g`m=9RsG8Q?ijkRfYRWQEwnP4cRt&7DdE4Yz5%1+f=m=CYt~UKjlHM+;$e@)rGX?+<XQ3{xbv9RbzVyh~oEiC#>D$r&q5&Zc=P!82#2-BD(PI?Wc7g7T-aR~0(Q8qNIk?@2nCWRVizBWnk<L*@lEErW55HH4ocx(=eB?)k+JX~SHm3@eW3>L6z~?5V~hF(T0eOnvQJ-Bce;s6!6<?19w!1#&>D?5I~ExF#+KsSJJ&rZ_-7#M2Lt;>p02WmFJaS&v;Ut#zhCUc{MM!;W)+p<yS`z>CEXG%a#ES9HxK2@BUQBbD*1MePBNhEcjiOi>|cFWAzu3ropIs}#*mDcLdvO+Q!PPWx^B@(IqbO#Ga1RG7C+g(P{j0R7UnKtNeZB#|JvqN{<q7O-$dEi%`PI_MD+WkuS3(lJrFib|GS9O*6^Nj6OF*2XYOD3yf4>Yl4yh0siOy-s69Np;>4gGu$kl1$BO{y5pET7k)Hdfj}Fz{;D2N%U?>T^4gf%aK7qd<z=thhA>azeu%uT}88CO3oz<|95^pf&pG5_Q{57VE*v@)oDtZkmf}d!)+H~R(*;KA1fjg&;An|_)e|@$t=HVQATyIbh9mvRVzR1()joM<J?PXq?~e-Ty*fpjUcV`er$fMDJ<^;WxU6)l~OIvM|{_BPTB7Xz6pmVlsY&^t%)(Wp5(9k-5!XFsR7Ug1J_SutreT=(8wHco+}AP|I@i+w~9GTQ5`D^r532-7(6!NC0PkX@g+R45nzTN)ylMPuXlAuGyLCj{6g9Gr?IC--3{*$;5g@MQ@9&i&AiGf<d!j8no!Rjm6*zWEb_j8BisXO##x{0AljcU1Hk9!Rr?MB7<5Oecw#r9GL=#TC<z*hj9_l1z33lR44gw~h)xHuSvA0e7Kt)F-it%Afl5)C8kK>2oy-RP-<WOx2jSjpXusL>??QP!U)}EHDs{Q5e!*nBpQ2qT_kU<ldQliUwkK7Yp7tD%E}km+ygFZa9Sj$JgUqvjZAx*716C$BlcS}Iw-4|P|IXX#9<fTZi|a?z_bu3}0YgP#n)^pMI+!2r-_G@|hSm~6@!+azAuIdDfYH}!<WnrY_6o}su!E%b)7yS=8b}}i6X6q(HFTeRkR#&p#)LL&;-OWQ&_93AYW5R~8?4gz==b}?@u4I3iUT?&AhhXX*ri3T1(U1+L3)k-2?6(*XL-JEiDIs?ajE-25qAV-AMkIu67j8FKAxPKWy)qB85F^GG|X&6*JB14BFD15gRpXzFemEH%kiToP=wcY0B9&gPI&J-2Mg0miKC~K)CQ}ta(ibYD}YK)oUCkUc@(ty>te<uLrl!H7EI@{de`yUee4Y0u}2_Qm?7PX-`&m0ySoeuYuPDm8u;5J=HKZww>y4E`cI*GBP&OC>aRe$m2wvoHy^uWyXoWsq8$x>gHL}5?ahCOiEUb*p}3#Ocxr@Y=I49q(?AvVs)$o2geXy|J>wLUPm7zSk)Lf0oDpHDhJ?|h1Ke~rML6&xx%J}^jy07BojeN5CUkw)KBYNA&K%U0KP410ML4O@0IgKjyF@cH`8;(-om`{_@Kd2c^$pZzf)7#4($e(x4*;S!!fGlQ>sWY^cjx>k0jD<cP67hQbR}G44_X39>#GP6k2FgLiZ7eBFT?xrv^>(V=*dgvznu9<*>nFw<~N6HVUGKx!nc$T5;APFUjw9^8}E)?O!r1@x)+o;IiwG~H&S@Eyr}+mbdUSXQpF!6TiC*~NtAmCjRa;4;iJ4)R$){8^QI#jXWe!rS7U<{Ny{T*RwWbsiBwg_4gd0z^rB4McKt>#&hBp;6WU?FF>CJxcCsu14<d7*L;6pxv<i)#I_(jl<yj@1o@bG0%NBz<*DOdAqH7q2!4u%bXl85CHE@m2n^y_OemVeqZtrBLN33Q;x-3f`*5+grqc1Y0>WSHc>yx;oeYwpZr#Lw;rUAlhg$aX!S{?IW{h?Lfoq4B}lRFjff#zq~Wr{>a$+$}gC5yADYRA)Qj<+(r&JwaVULmOZS{F<S$r&7es~%BIB5c;k2d|B(aN*RX2UgZs%NomL+j~qzh{hb2K%jMDho{bw)K1Ndz36Hk0+D+MsAh%QeImCC6sJx2fw2WYB70;SS*}TKV#FU_{NasGSzU**$P^V;sqyVl6R##FB)jWxtAqpoTo(W(<L;JJ%p>OTc#xh*hA#4p<6;x8r?*dOjPm{n-VJ=}hhB~!{vd%$?b7)8>b*<;6+pNK`P(}Fs_S*w#0|f)Z{F4*12|FY+hoaQ$wmm@W69euBC4mo<>+K39L(ZfdJYuC&;QlLf%SHF5Qee+F`FxJ>uuInv%@>*FJa)2z=DtxDBZ$xc`u`W6V{!*oj7-FPmc(8oHfS{jwKRB#!}J>pZB3UWzpYA?++E&U`#Xy<1+N1-@XPqvb;uhTT5GhL$}Va+8mp^tkovm?%i>29r?Njh5v&e^fDk1;-i(#8OOa9`g^=^9>4;VuoTOz8|<Ji@DxsCh<o4D3hTEmf}Bb*5^|P7iivxLqs}LUcN2jEJ+E;jhB`cncNBM>Fk!k_F~>MoSw}(R9fX$wX`GrGWqD&vI|bXqv_SpUY#8+>uUGJa9ku=}PpRI6Wm1m6R_^{+zk_BO`)a+Q;v73anpq|vI(`(!x&7nHwj-$Ty`}?%+4ptmT)*w{GJIlbj<0k47(V_nka`LiAGWxHz@(szY~YM!iqM(N<B+CwQ$e5mW{;1^(%>=ks|3C=RG28DT*`fpp4+w9dRH}gaefT%;_|%(%r&A6_tB!eOd*O>tR7WrW&Fs?)&>u`D#c*-MAMl0WAp81^!(uERZR_nPkC-JP2fQ+5*|ZUs=`Mh8MJ2mS2IwU#9`TuZdORaEacaAykG4ww@x|lP#QPbIC`DsnB48xJo=YlRVxixVJj$Mmmj+1H-|{$D82}&RS>ZI7#AY)b10EB>oH_UY9Vj<OoHH!u&=58@p2qLA2ZBza8V{`ddJVrx^37Z0^>XJKy|G8O~h19o!=dZp~NPZuE(U91lP0)uN^7I-EXN72D%7j_AVGP*&{T8Lfr(o$4-1(KUWQ6`2|F)Y7uauM4=I#-Q-S)57SL;+ndo-)H|V(GqqMfD81W*A^8RPB1=E)Ig-Kf1Tsf9k&oVXe>`^JK|Ce&I=A>M34)EEHF2%}^9#WN&t!SE*reXCJ~R)99GZ$k<4K(h())|$Ar%Xid>}T*P&p*xvF)F;=F1qIc*-pB|IGw0-PE0D8g8W6nS=Kd!_akvxz9ACD@OcB-2G_^j&xG1baN1wHs-q-aivmsvkVKU+<0+=4w2Fcq{U!Q@=3!N5o;(a0=UHI*F{Q+f}pL`LSELp3|xZH)xV0C(uJ+%5gT=6!4SJZs(@xMCFyWmZ9iqe>3nFNb85tU%t+|NwMdcmx}{E8(n(Yd(fK^k&1f2XVH^FRb$^(u*L{sR|BpPP9l&xEF`1*X@II{+bjT!pr`US3t6PDr@^Hsv=ZYwp7GK>9W?f1r8xNM<X4l@~_#r6e4*xGIF`_F>s<wEvlTQ82Bf431oM$|0HX6g<-&{wrJ#NmyM_zj2pI{wZ60^SyVU~NX#x$u9&eb;7F^m%|{Pc^(Y3!|?P;#sKQA4!JfkmAzrWxDTDKNsUw|0^-=sCT8fyu(rhsYq$j~Y4)Cc#_c&?B2Wcs#{_9ovn;H3WOrUbF^0UX`9&)ti7pWK(J<#5i^h_2M4E;sEEZdb}|bEO*F<9el?mSPpTD<-!B8fV@o|RwMz?1cmYGsjRT_#HIpB=82fB+IfyOWzJn6t*gU9y|O-k2WV2I=b1)(`0R|26)RmJU!QcFliG<Z^@EZRw%B1Mnpr_{nml-+RSF8`vEtQr0JxzB416&7-x>VapNm4RV<kD72uLqh7sA@K0bE}S5&Y;Yq&qkRmr15Vg$7frAvi88#i<4FhC%><dPx93=#{JLtHvCf0$p~0#2U0;v)bf-&6OXC+>k@;ibA7kF7OH#|6d)W%?S<b|17o-E4llycB#2KzDef<bq_dYWKovjm0+|BPFdLp!B+#e9<fGY418yU_~bdZ`k9(?Q&UXb?0}J^$RA)C-liaZc4>FgGCjIOZzU7avU`DaWVSgVG3nqw`d%?pWr;`_@_JDmOqO3UE|VPGyOtBM$`p!o-X{oUcn*Mbe3EwqnaK3~*e<y-Nd=Mbo!rp0-n$_6{z)vpB76iE*a^!%U@wPaVPtHmZH);tduVZMV%U~E5o=0XsK8WG#xx2iX5Te%IUfVC2`=n?vCMe^h%&AzC8>2mfD;tt%eFQ~eGJ0@)y2D1l`3&FcS8@6{Hi3rrC2YEf(n7d?zxx@yMPUCR7hZ(Cs&~34^)S83QsZIlQQ8*Wyaa%WRR4lWw%#iD`<neOnRtZVsDN-I*$IL;`?drP+0NA%|HRydY+aQ{aj>!g=Tc%mB{BHnCa_YASJ)4Fb7k|8xu|>laLP3&lpx!M??M{eJze#^8w`!J{)hxgNr9Pkm?A#hvu_Au-06%_tdG$p??L7X!n;pt>oHUAx-ci@9TovEAUuzAVl7~X}k`+-Gx){LR{&qGa^eT>R|E|F-Vv4YpPoZ^&(llPdnHFe#{<s_g`}qPsfdMz8cgWQgW&4WLOAcpqvPG7N1Oz{=H~eqN`j66o6m<0|*+Hkv40*7!}Vp*{QTC^*IGp|G<7n-Wp5|&<OZ>xs~l_+S)A4%g7p}bk$Z)2Tvvm!1+QZD3<8J6g9afIO?AOs|2^^CbYGIJmB&B&12=k4q3ZkFZ2oJ>!EZ{z5H|KhGoKAnz{@HHL&i2%|1zkL}65N5hCgNvg)PYnwb7+ExVa`SaHT)7)0#<*F?7-I}RN_$Mz``^o!QqWnmvXqR23C^autg;wbox#wCSu_M;Q%K0!)0H4le7-EjnbKIiw1jzBbuDWlpcC#F?-9T;{Hus-;hdTG_Et=$%T1~GWNVoNqXwXr|3$f!bM0DVgk08uMLfubqD7nz7JV1W6gXZ_e}OH?@4g)1WPg4;iz{@APVMe`zC;x%OA5$S_C59p6#$B){UWK3T8?hNCtFOJ8v@>KdjcanjGekT|tNYHjdX*%ej!vcC(<5IxH637dR(+9btfToOALq4I}QY+SIhe%feXDoDn{TAyQ81aT2bgf+N1vYTW!%HMZ&9}#G5H#eQs>RAZ3KXE&v8VFPV<I?WYQUap6xJ@L&*PWh&8p~j$Dq-e6H+5i;xEk0sMC0X<v7(X&pUlS*@iIHgsBJeyIhnUz#w~~&9##h2IT92bvSUR@Y3@@MG^#}ul5f3Rue8kv;@h#wt&m99qM)gV&w(l00^g=w|Kj6p)oKg(+P!4rNtg*&&^c2gl*%~+o`-Kgi*P0j>W>RT&#VgGNSVn*4+d+BETWX#Z?*fe3u(kQgM5MVDJ}K4~;A5$OI)yFaV;Pl{)WAwTy#-;*VssN7=(<KA;_aK=|0ReG&ZEQ%T<No)=ZNmL99+*8f^gsenkHW8?*_mI?!_t+*k1_(Qmipwfgqeipr_Lis&DF9^-|mD(R=Ivn$Slu?{KMYgTB{m-QN5rF`R78UInw7(Dn2fHYvd;ptiuQjmgFRL^oj8Hv4xbtsB)mhEV$x)R@L<Xc*r*T_m0zifBT0fyYQm76{s5=S8Ju#1TeytjKL8}y`0IMkPm2ZDC<vvivE7FZXdPVe0rLX>-`MX3j`ILPNG3iLJYA}}I<TRP6e5XD$9(w43Tqv?ud6pt#4Tw_VW6BC>3$9Eup-%SdK7whM%RmU(QJS`Qdejtmg8m7KRwm3<TKM*PA+m}Ttt3tefhT}%p`u$DqBs3?*0%p?@vq7fb;V)Bk~ni^s-?xlcUmpA0Xaw5lR1P9T3l4IUX;U~Armtlpm}g6!A(&KTLkW5ICIk7e<a1ff-j<k95hu!sQS^}1#vl?3`7iQn{Moja^4aqqWl*Vl%?G9<lv}_0FZ7vqVSDw04l7rZ#83RxPaeiZ&lvM=UI`~&}mwvJ`>-EoX@kjgGa6Qz8siRdB7ApExQ^FyPWWjcVUKYAD52?rcAK<UFHCGgGbcxVJ~$wRaMkO`Q;73d<j)^%Ic?)Cm*KcoMS#(G|?3?GCAzS`Hf}8L%!;Vc1}AL*!?8B35)L|y{UlRm#i!W?&7_N)|{(0ke#<X#_Y<QDnL$;HhLYA#hBO*>EUV17ZAbY^^*n(c#%yrT57SYXxE8WBP@!^gn>&A_w?kHgF7=w4{D%=I5T)L`h*roHK&@GgchYaj!Gi5pf?UTrelt_qEwr5Rhy<7nZp6Vhm&q9&otA>6j4A<l?rK4RgvX93puf=e|z@?`PRNh^*wgP(Vn6~lO)LIIs=%tb%}18oS<4<0bR`|okXKU94J&;Zis;k!`tfdbUJsElAwH5l5|R|U9+^n^S7ZsRpMWfp{*^!5lcX(cwC5IPILKW{*Y!DZt;%Xfe@asjw17_kb>JkaJoVuck#G8EMv_0g}m!6$+ojlf${Bx^wfAbnTd;m_3VYO*|$xM)zX%eF#)nC$U?P#FB?P{Su7t$8M7m57iY?bhh|gQ+Lx<jwZmJKuDPX4&cY97!pPC3ZMjhg+y?5X{VDcD{7+){Cy5#*Tcn}2;x-FOGxM=tL%}pCMgancTkRyxI4w5+hbM~@f&jkpUznx`G-|y}H0{4wYOpOytV2S)V|n)XmnE4$DyyUdhFm<Y@(R3_LuRs)RyT+#|HITXY@)ju^<j)FwbGuSVV5~6&D5FHKxrjd`Hm+&?|#cwg<dL!h_mPJdN)GwJg}Pj)^&ERCnZ~z%aRe8>V@QEG5CWbf1dO(ys~lvm0~iVpr?;ZASA!%A4TV~)o*Nqg=*A<OrC(JwS8cjsjMS#rIg04FebjWmVxK^$`*7^YDRzUqyH($B^;<<04>S?R!IG=jW7bqo%EVXC@=<5Uu#TRvn7FjZ3npel5^|s^#Tl$AUW@Sv^I%#w3ztikFp)jDY67Ra$&(P0(EjZk4{kRv}WLXC!kPivE=W=xo0dDWK1T4G0Otg+_N4|;jHtP42sSk!ViGdOCF|UPCU=W#Kj?;3A24XZx3m;dXEOKb3ttWgA$WzHfEJs$CG6($9635jms0hv=vRB5eUdj_4dkM5aKzgDlF;Y(&n#@fb-mLoy?grt|U4%RU?>J>r=Lh1+ISaSVhiY<%2uUs<*yPjte1klBhs>VQoI-3xTE8gQHboXD@P*SQ>Mh$Rx+;A@=F5d6FFRCnG)HQDylmSM;ny4D$c4TQaEX#1Sf?dcUm1b|n>Lg{<^VU-j4}=Kpm~T1cKsrqatC0ng$$Olvdz`KfZB3+tzke0zRM+`-lyU{<+D{HRGKXyrdOH~32A@%yuvuFk~eh6KX^U}t46<6$NZmqAi^?TV)YhUP#54<al5no1m_=1F*n9@7N=!v3dhrPXC2rS1QxcAR<PDg!thV_p+2CYNRp(?NH;a&HG!OAvRGC0}U%L>wkx9dQwe28Sc+IYD$$ZO5W-;W5YtQxp$@RlQ{<G_^s~TcyYTC`IU2qs|llSkwQdA-W*jQa;Ou;vUxrsb+Ar-=RlDGycvepCSRejHSpBBidFjqj059YgX=xB{qOPn~@+yrb^pGl8!h_am<6gV`xyr>q5^DIO@ilPMnbHqr%zI*-?5CQ9oYw;uck_IE*XmdGg<oNd?SAiCI#Ii3hi@yRbUn5xMOuLLOL$K7qC$Kj_DjP$n`$q_Z_3urT-pvJ^^q%z<gdfmVKytCE_1!2euko)r>~mlcu)#%Mbc3XS20KLb7ibDk`%)i0Dl!@HKGH26pZ91W!$>vYy(bIK}a9&LXw4MjarD|!T364p-j;=dEj!cr^ENNPtvh?UTVZP^nJs8F*)XdY_DjSr*vhR!*K!Rf`3o*zTZ&viK9+gq8I6|@3I7}=9?1n#sJO1M9Qz4_o944o7UARmw6EvkXyXE4-kA3)h-*dBovPy{e)-8*Hr^mc&~jniz}=b!}LLHW}1q3p^8J}@#_P({GjVA^B^W-<>jc(FRPakw6k-xRCPklggoFk{&jV}CAf6wf^2d+eqdP5R6!l5<9M8H+~%jDlAqv)6T4Rs3jwgPu{Xyygdm#<5I~LE(tE9*F?LoEd0ooyeK9#_QKkezUsX=CzJrqiZ_`T3p;i$IwHUEYKxCbds-Qxly?uEQ%c4#?Zt+Y0;)nu?oZ4g%9LeWc(*~!QoPpc%%`HCTlz6W!gELwG5x&ui^LX)Rs6lEZ77Q7GHVp#&oe!P_=Gbv97z|?rT@Ac&{f^&^W4ljpQ}MrH2K-b~Uo0wGHnSV8ghDs&Lo0<Rgp4NSeTp)wTUdW<HmM2>^QVsUwma5K51+8!M)82?p<!=$k(Pdok2|W!XAC`kE8-UaV|-y4o}mWJ1=*v}(|qz0!2?YnA4|owT!1)nZLGswTZGW}U@}w@8NEe*sHF3CB19*<1WiHdENJB+`z<1b}^EvwqAtHt~WLxP4TKx|cxQF{P6)25oU5HVSLCWzs;M4e@Hg5r#`H#_yDCAH$FLCVK1cJcjZgD!gZgDj=jd9FGO3Kye7^Ud1&Bc7F@<?~*V86bdPJ+Bef`khlPG7<loB9O7H+*v_M!a3-$8WzZYgrBITZ)!{S1=##GD?wau<suGIlBii3Ey{=+^FpbKk1j}oz1kvI|psEDf!1v6BpAA(53fPoW5!2NJQGAu(qJuePqDAV>Rj?Ib#G|im`>!NGIP*bkA24FjXetDK$^@NGU4pJ*Lx@L)Hr4n@<xuN|K2kxnIpQx1Dq;|U(WybjpMHvgo4BwekywkkpnRNqsq^>`Nk_0@+=ivNI_AXst2uLd`L|k8Dxi+rfOfy<BnSW)o+=g>G{*id2kzJf#fluJZQ8g@suvR0&boG~-xQ1@;Z^OhzE8%nlnkV1r3w~~M2XdUj-knQxCRJ^ASxkqO1!vEHZpeLQwxhjxtqYF7jxOg{i*BD@xw(tqBboR?`f0uf;eS8lVO_cfPQdlZr#%&`czjbMa^y50g#ECy$%u55IiE}JX$K74<Bmj_1YZEBXWk(Y>u~X)SIV)N?W{;ofY$uB?E+ECaO;{c43%gN@ygk%r=Hb7MpGxNVQ3iTs43s;mOOP1QDJrYo+@}`$-WGp8uD^RLfPhFKfAkv4n0+9{2j48v8gYTKj``@p9P)%c1heGbV}Ql1mnZ%`>Qac+3-j7#w{KgyE7vi(UNQqCkdONaLXz6P67o6>zbwFuFc&&La}y?D#V#+P7yGmny=wZu7(pM2MntG$$BV!i}b+pNJ{9*p^INm-owKQeVRIAsXxxQIs>8k_sbT6DW3+c;$R!^eWwZ+gtgK1^dEeJUv`UtkPy)qyI6kBjX`F@*M%~t4m{*p?%XOKMki!<D}F75iKnU|7ai5doF7}WEYSV2o?+;ZG}H`=rdbfd7u%5oeR;0!o3$U4Q)+a*h@%~tn=dzZD|cD3OI0h%u|8Ja;Xihc@g)UDtS2+S;dY540g0fK?#XKQg0$kA9wL8ZD3<oI0CR8E@gwp>r@M6y9`)iM3n5oA{BANw`uk|cDe_n3#chdJr5(9hAv6=Ij)Qok}La#ItWSpzcAAE2aA!?_=O->0|A(cOgnf3qzOLRISB8z*#0Kir;=pGe~0=sC#SrQRAQ|6eKO9A3%Dd7sWPIjYX}urwZOF<qh2HGsuMWY#)+xqnP_dOGgIg6y-+msQLu~f13)FTrFP3W8y45za!|;DT(A|y363`y^+lW?R2f~&NbkF+-G(r~w;<}A;MR|p2J-t6+ZbLAj^RSxJ>`sI@7MjCJ_`JjWavbNn|jJ`f!&mWH=P0_b$R-=q^|1Y<AtD;ZQO+9Z~_jC4-M?CA>u7#?$Q72+amntUwr5u&DH3!*XkyweZ&+)C(H>>d*Eq7cu>1#1g<3i@sCK>C-J4h)|gE8On0_cX<jV$AV<PTufj*O-)+4vOWtM!9l`LvCT2(`RVD%Q-vs8vJP6hqmD@;Nkp<xpsh5>bd}A5LG=qJ%MQ9Xb!<Unr*lk&I%o(;{C0hMmjRi3w#OF^IdCLe&5XMI7$F=E-W<BAOxrz-c;^=J_If1DvK_(PwOr{_}fIIAk7eRWv@&YAov=hbWkj8>|lY)1Bv(b{>$Z2N6y*XCQxZQR&g(}yZ%hV%pub{QK%E=Jqbn~gw8K#%S^Q)m=%){$I%lbm)Lh%%)_*q%5Qfdcscfe%LU%=1ZB-1I<MC77bj|18H@8#6*pFP2rVq~c{1?59vR60lpLqfP03#@P@C5+f+Oa~L>%`Vy+RlF?h_Y$l6OrsJ04QNA!d4}%NvR_466;lc+FZecY=*>&6Em3I@tmQ^pD{FRz5iZ&ru*6ub)v(=&C5nN?en8wJV;3A&r*T5;K(f_igxdT^JOS4rx_nhIPNcS#5$zH6@&O@1p#?)2TFK`hx7RJ_&xdJDU*|5@(LZ*0+n|AP&EhFKNbVG|*mH4~BNi&Ug&)ySNnHhgWCLkgSWN^obX`1OFG$BVJPbjOi8W^TK<+@Z6-AND{_*P=ow+!(#+w0n{g_9VK>>a31098H;?By&nkM+?F|_n^d`yp=K$I{<F9Vx5R!}o!vh5=pX5E6+RFlFVhf~`Xq4E#8`%Ny)AgRKQ5RM9m5SQT-kQL50ys0K%8SQQ-)JOZsA+TD+Y8Xo$FtRgYJ-ghLvB47b#PHgQtAaq+7Xl@w6Kd3!R@9%URY?YZayT+oqm=TUvmPNj0G)B{o4?d>GQysus^TQ_Ty}L^6Bz=JSo}bs+x80F&#|Y{G$W!)g<Oa$*u{ZI)n5N4SGusfz-(35DaVy#hMfS@Xky&4R>t7#AQ-ZmvrTu9j38TRM}Sd{2MGKZO&B!6fA{IjEI_m|n`95f9Onb?=yw(2gqF+sl}+?YR}Wb>q4y&FW6Fk*9_GS4p={BG*xJ46!a0Zw0n514Y@#vzuS8Q$N@k7i<f2^<+LXP+2%+4QhQvl7ePIjSbZgaOWj-$HXG77upJPb}c6DWYdWOqO<bHC)8rAn&&wqNBbqo$FPO!>29dgcCx>DQ>DVT?21_zcDu-1AtT%2TbL-VKze@G7O8mdP<cO1sZtNi|TXi0x_>0~t)L?@ydJP2|>DOO)PD8aiCCubpc^}yC1ZZI)~z)PoN7WaBiB=8-K0kSclTVl`Zu_rh(OhFYE5g(P3cqEiyWJZ|!#RavH7L=tytC}Te35`Fn1rk5bNVHPMW@r(%N3n2R8FBpzqsTM%YQ=;CZ*IIKxn}yH1|zwz!zsvpxaMX(zCnf&oLktot_y-7TZ4xQ-lajPOvo=lU#u;q9Mk!VADr-dsNYyK8T?RW0lOB`%g3QaX#wp?qdhCy<n6JOsTV`Z((Zj^WiE$w9sS%=dutQApE$pBdc^DWwp7C3uPvvl+?B($PwgPtPfcnhCZ>vmz00p%l{8*4=Mm;?z>4yo<tlp1G!hd%BhAP%%X;=pFYWCGmW=EB+N8VdnR4!#IE2w9n`1Fy7dvfT8P<{wotme1#R<wx%*nIPC|4-iQUjlyBZQ8wxjndF(4iu7MI4i-F*xi*bLc3`-4Ti+RFy(FDY-3c2<dNgxF6kVY5(|<%nIs2moR-P$8IOwn=5wi<dsA7<l3Rl0i7RdWVq;LqRfsMP?T1C!E=6Gom5d%iA3u0bMMb8Tvl6JnQ9Pry7PrNRS_H=+C)^~MpXNH{YOn4d%2b7gmWOviT_zisnfPzD+OEgKMPhbGOAvcUJ=j&4cI13!k-d3+-de+aerlE(JzS7IQ?n{XTsKmakV|^v|IHcXr6H5uR#jL=FFSFky#w&vuAsPc7b9crr=MDA|bN)F*$LI5nyZCw7BJxv3k|@2N;(3VsSP9`9?+p#XfE%{JvIi3_Ig-P{I|Omg`YzK)6M{)`e_D^vE_2kd7)JR*!@pQ817sWveT{(zOF+QJqq_{>nox1+C%*Wu!Nqj5MNALn?I(Vc9xS^J>kZzy<!See$Jpe=Qh$q9L~4!}3)on-3bC<Y!z#X+y|TP}5pw4^l_X!v5VAg{ofuD_+Mw^*ydpD`1X5k`zsa9fc})&lz^lPEOxmA||>JQ>|xfscn<pG)Do3gLnpH@gww=u(F^z;3a2J)J95HD?yS{PI~R4jM>rJg@19n!ZnWn8(+;ziYQ34&G~uf1KF%y2MYjxKnZQH?T#IRcd1T0;VMoCKbQTDTzmJ*qF`>le3`NXmpdC2esy>@4~8{Q%6N%MmEW^D>LadG_{kxU-E%?>)s5tk`6|EPtm4cX2LV}WAXXkbgt2e+g8E3ayzrnDvqkH>mczLtJC4eM^z7*9oF5)QgRMiUEj*++RI$khXG~s~tHd}eu{MO?0CO7Ju5Iy!2Xi4f&0NY6p_wSbKCm}{aCn@^{--=>p?DJ{x*VbEBOuxVuDoPQ;{aJ*fME+0Ly0i>kOzHcggv>NVs^Suja7NQ`o-?xzI?V#9u!gN?F&L4V~$};)O&-5semhFvF3pWEcLf8j}-SIEJqkpmkW!ibkDIz^qQSaf{*J*GXqDuyhLi$WuZVu`OcHo$prRcdcDA^G9}eR*{zZ?_Q~ls>r}<^SefqnL=w`QVpV&kH&Rj|tN^MnjfM$k+#D46rhb+q4TtfH_H<(=ayT+zgxHtF26utb44Ah3SBA>=Fff(J*^Llkzv|lhSYym>=Gf}zKwuZ;v)n9$qDY=F%o`%#>XjJQ4NekP>{PgcmpJ&vbB+C!c4XRAF?5hrlYcLSh?E*`qd@EA>GQkIRDGG10(*!He3f`ZAIH`BUu)b?ukygR#?~9+ev-_Z?}T)YIo*ZY0t0DmoQv}z#Mp7pEY%k7yYr(_?6UJdUg(3eU;&Q_I#qW+XP<+h_A-&<d{}7@Y<W;80LnmRIyoa3T4WA~1S@YdoWmq`db>3Y+fZ$VMD!r`uNzKI=^~g|0Or8X7P?+f$yD;-C7tMxlv^YcLtg0_i$Gf|j3KVYNVabMb}DgOS{j5HiSTb>H1&=Gb>%z*J^HA7U@hCx#z4)26Zu0cDOKnWU^*PNp_V+t3*C|L2diohpCKI@9=y?`=^3L#L#cduHpj!8Qx^FDwfIxeZX2ecc@7-dvXe$q@$Pv?=LSd%41PT~NpzW5@POFdS@)I(gHuU1cA@a>xTy#D5HZqJaesV0c65Z}6pzbDBK`JJx~A_!IMY(}@7=+$VXGSzfl!rl7cmhsB_R5Q#c)}6TZNxwkkYc<;#ELI2#$5+)P}~52C!msz@O2g$5H0awc+<)-kOND+j9OTN9Ns@3dr+F>BUx3(D$0D9+rm7{0Q_^doCQu1r<tF40r5}PY7Hf40Y3M_PV4V2JTDSlP<g-D>qaEri`Ac%6KqjVEC~il8>%}r$km({}Wu5Xq6qu26`*+4kW%<>LgS9+h3{ugJ*=?h)7vkn7h!y6OEp)CRuaA@Pni#n;1(&VM)lO`n{VI0Bm4w-4{c|tNR7mvLeGcaZtWP;SGDIl}*plE@!+2kU7#*b$4twILEy-g`W$pU=r=f)Ml}DY4~08N1wZ=W3X$6w(L+}qVGA2Ef8%+iPJ2Q8%U`Wh4;0N4ljRd?XoVm6TBrs*FqL*i};S2hp_otgvLfg@&2k(aYZa#b%-+7{6%DDYZHu2qger)#1-NuRJ-iPqk8lRab8?K!lcd%ug{%q6Hu&stk%%;MZswbtIQk2{}@B=D+rppA8-bQPik5~VcTxKn8C4zD^4>ld?p_yOgebi@tJ`tONntCU%755>YMX+^G`M%v|a7o7lsBz+$=L0l%OJ2lUXCOv#A>P*=%p!>zqV$0zF~7?aVxYM6m4PGz%lOo4*d#AdU5^14V=m9Q5ARxcrCng+S?$C4<?$GB+iX`sEorl+u=E@(<QsvpsP-Hdt6mh`n3s7O;uK3e&S}ShViO5->s9gmI84SWP7y`~S9fWoWf~Nq`M)1}ubK%}kx&Gw6K6R9F4`pmTyeCQ`FyLRGf4^&?ce{jK20b^VL;-r-U!x%B)56%4~dZcFo%qDQ}Z(=KR`l3-7CRQopgc2ecOp{XI6tB$sw+5jU~P;&R52Dfzr@9N2OIkRtw`ENEdqkCNFUo<%~Ch1kyF+WC?<iDUJO9zbpv{ysol*?nfBC9XKCmj(zKqE}lW{`i55YfraFYfNcs<)R`X=?VykA-fVRMAO<gr-Q9{JNfwXnih$*2hAVLCDMD^N2lbMy_h12ik~GB4TRSQ<GKi(m?Jkf5j0JWRF4J4X*^9_~wf+tA3y|060s_8I=K+Ue#)3({qDwRX&>Zexp(KCo4zJ@>U!$l@-0|3$i>34i!dDA0!&V0Z%$-lcn=P5OHsbHErhiq&UGw(4`lPX5G(XD;VGv;I?2kV!Yq`C+4s&u2HCEy+phQ1{@u_Q(vGDUgx&#<p?cSX<ZQaxI1$lQ(n&d<O)vb-L~%^f<xrFG9nXzX^5Rdg6JVN#Z_mbt|~jhtWY_Qmi__i@NP1fe~%2B8Mk++qL8`Qk>b0S_pgr`_QIqUzhzu(U;HVsHKt@l7;hWRk^@Jts9)Hz?Biexkqem|B%14j@wqZ|?3wB?tg=Z_mFP&AffgUf2t_JoQ%CWIBj2SZtrJE<-|J@Q$B8N-@D>6(h&q=9@`p|>>!$(l)kvq6e9<MU#xl>0yHzo?eX}-*?bQ|YgA($rVGqeY#4&g~CQA8ZwNxFeDn|_mZM6Z#8B3hodF(X<(`-is-b7NjoBjaKC!O^<R28HJ{_(;y@1y@8N_r8VmFsC{k7MF-AtqmZ!yGv^m=$c(k_hn+^n&j;Ld0d{<jG?gHNw19WC_ZusGQkLQ_`*7Cvf}}`>QI$xzbf$RJs~uBt8#$Z~UYyiQT0d#K*-pDmaSa2W^y{b=Q`D>qu>jJN-9vK9qE0s5wA%{4u+#`vp!F<43a?lXJHKM<*N9)C|-FelD*`hp|^ON->1f=$nvIlH{9gL%IBv0!CnLq8Vls2*;R><MQogUa{kc>BWIO9lm_i3pGu+WQ-{Dxbs8EhL;3e@vtGqgINIf2Gv!95duwmxqmDq$5Vh*NhobXVNeq(%ENL2=V1v9Pyi=2158rrvzI37<1;y|hyWr2!gj~^?PJ!!aP;0DaE2-M9Zaj5Z`MJ}WEb@7Us-^3U~wXlhHv<wj4q@{r(U>2jWRQt{Xb?f12_sYE7QBaN+)%zVn+b{gIWJQXIc{c=owQ@c>kdn30b(WB<XCf^Xi2Jt@nzwJ5U74OAV-GRM(8x0~s|{P(OFHV+N<a`s&z?fwrF7uT|W@4khEkj)u98Z|urjS@1xeI6%b5HUvduf`6$=2fT+)kkpRlZu6_uMuSA{l0yNh3#bSi8%`t1PWNLXTK7OQMaZ#&nch#cSo*IxHulaK4*8#3VZ&X9#vq49kQL^^o6K=}A@Ze!252OFSgK_T@m|%Kq=0?88tS#S@nxR|uK&;dB=Sy&hO$8`<W@-=H1%=coA4c`r-NfU$nMP8o<7yw4jRuu;d#nJv-~p-^SZB-CH$9);6`FdS=o)*8PgMftC>8hVkg248lFMf{n-}rq=RR$IHNh^A~$Zw1d2FDL1LLb#J4*{Ga(Rv_=gID_wWg!o(;Wv2h|3&6VM><MSu?YBNt1<|8qATBl}(eKsw}byn9rsxoV|bb6V&3`tsOKcuzFdMzXbYJa*OB7m5G8Stdi0VE_9w7|e*J{9D|oMSZ<772`44MD9d~F_43rjO3=krvSkXdAt#9Y>l%%qtraXnGZ#kQi_C7P&hB5(pbeYQARpi3L`H)!OsQhi*JPHC8}T`wIcS4?!6`(i9L&Y9k!RsTm^1_x|-@COPi$Vn|XA|D6$G$%F`vm{~Lr^s;v#cs$0=%<&*cl4fF6^1$+-Nd`kH;MbdwVCa=8@Sfzfh-B!D>l>V;*l4bTm>AZI)>OtH(3$Ngk7u4*vjHidw_M^)Q6h25ri(Y{MHa;bAK&;in$vN7oeJfle0FE@P+DJq|14p3%8_~+zS4-Q4Hy|ejX`B66A!lQo0l`vW#<EczX2gg()Dh7yZK;p!x=GXn2qV~&lBVMPcf|!yZ6k0?C73DK-}0eba%DddI;3JqLQ$?*VOZ9<5uBKMmP!fRmxhp`&(Y#>B?7jhnV(-3g%)WsqGCTNA6BqA*;Ir}1x51dlb36WraE$3qwLbMf5T(cZjDv%bH+ILiM({Q7`h4Nyw+mde#`b%4EhrWcm8)M0d^HQGXgsjDA<72^TUgQ4umV)a*hvo!T2oa__(nJvJr2bb#*z?N{#2j+AqzYz`rURpi`%|fA~Ud3)jf0Z<D?x7mUiVm?=$+%ObShm*FL-T)3~dcmzKpD!<=b`T?6U7j_-iyt;xq**&;n<p|gY3~D?r*Cp?8Gac`OuylR5=t^rk^Px2WzQa}yk*FTTOvcJOn$<k7R%>0&na6ly2_EiPeDYGxv(dN`kg|B|_Q)Wo(Ur3I9=3AzIE-&UH}Qdg9TFE(C$JkEjZ{m4s9+Q|{n01@^Wcg;Do=*7LNNj8V`e@QNnHqQv_`VSfTo2wzrF1AJBn!?Rwl-8(fswg@A_V9Sj{(NW+TL@QGptGiVOxmH|wu+pW`!LNV)yDqHkuFdGPw>H>)usF>Sj65_LWdC-f{TOifp<^oTTmNJkw*wH44X@!g{vwA#eeJt%O(bG@>Q!H`nS!~B;5DU2f28H%w}-eDjz{jSU1;VXb=Ai(g|80}k6A(;%o^Tsp=G~f6oseGPHB*Y_R6-Ll*x(LhjdVU7Mt&uo9MdG6I%{;gN<Q1Z*%awi2z6&~1m{}q-R4)bPi=$Zh6u79>AKizyYpX$$!vcs$!K1gyA&vo?fC#%jra;3(IR6oz4Rq>?kW+T59md;2jQ<6E*{@^G^8PVGa9UV;>ZK1|wRUJ`{HL@vGa=NO02b_vFaUSkeD&l5eW)EeP^Vug*E}}2gq%K~4Z9tfHoG@Lt|Gg;H=Q6mi6E6wRaK#CN_qf*0DS<P<{wvzrH@t<WaF(0I<;U*#Cp70+xZ-}U~q91J5(A}ItC{uX?|QK{I3C_EaGANKoletC=^(*uM6Ym>EwUq_Lja&2%XLn_7rDw`Hd^}>jIOt&bHHWSFJ>4^eO^^^qcjFsTHdfeH?R+_R6PD>7<puB&hit2Jp3bP<8BxfDoX&>B&0dMst+$gV!aZ#e)O?JP7V3PTDrFy*Aer`dB{wZ#z*^EifuAvEouB5-F1UM1j%WARi$d!_^u#&AOB-VPM<{)+Q5&QH`pYU5sR2Ky_ollMA8ey!<J;f!dnud!@2!?A=^jgGQ)OeJQn0-z&Y00ls3@mh?``=IZ>Hd>d<~<~EIyEV!n~%<F6JwN0qaD{%xS)PR)R2A0*Ud6izP4tnk$wbwLq+4pgZ92N)12U`FeRZzxk{s5Lz0J_hYo`)wUywbWkP7q|A7AuZ*o6u<7CN=?xb-kXz7e`RW9`(oV>-vk`S83#^%MMoOaH#9=W6%rUsj6R0K{bnTM|EUAD*N><2<OnJVuYsz*-1Y{y9&BAAS8>ALiCqbkayPL?I)L%E<|%)Yq97vNnkRp#G-$Dv*AG!Q91K9usD>vf3cl&4&e)`Ud7STv0WUz<oq*TWSxS1l6Z$7d&phI;!hQU!7*|1czUjebhzW2PMZ{#G1K7Tvf(T$2vsD7BteXbh|EYJ5{O8WB$W<U_Q^y3@J4=TfjLS6&nQ&>)T7`)c#t^*GOa**;gl%!Xa6J*MT&HdoYzcQuOqPmwHQsA&~Tl!o^NEJ;(sbm+V%{-9UP%_`d?#c_(Zc6ArUpJPKwr3VRrY+@?AZq-034QspO8|3pI`IhdGg+6aP^ikgAM)A0ypA?DybqzAP{=!)_S+$dh4oP~0v=VSlu#ZkCQVY(P+G9!abltpoiwE_rRkWgwD=ak?deUw8(K^}6?QEj?PUG117c63R<6AkYKIAEl)?mJ-Y{$p;>6M9<t7%q=JHF0*t-PJO-8v8oCqy3vqqcr1`;C0(B9zt`6XKM=RfPr#}}*q58a&QaiTDHuZ5q5S|82@VI4k`P;^M+#Hbj_Mkq&@M|aBA}A5s)JlW$@rjLNEwkj?-Fw|+gC-g?LWxThO<Sc**W)GGPGhLuNc*pSY?GlnnRu~kG~<_r%3?jW_x;}pujX3aIJLajg_xcB$<+N*K7@?8$!vhJhgpV6=z;<sI^r9nc6Uj-A$JMDk*jVUNBsfm=k`11n)1M-9UV@Bda2a;}Te*DYbXF)xADQ3K=MNEec_H$halEXSVkFTqo}u5lhUp$0@%~2m#gTSuA~h@2{IHJ@LJW%a*?p-jqjYiRxcZfK-p=y{EIW*v(20hSYK3GS5rXCcQEw2KIf{UaKE-`r&E*D(pBe*!bTve7RS`nmRQh*<q<})<*?x;@3xM>V&Koa?_54+5ug)-%rMgBKW_9&~)Obx7nc~S@JQuZ-}>Yxs4X&9XkBO8w>gzv87;FTi9-k`Y5cS{5)TW)dbkMCz>QvyqNg)r9h8Sq6nXb9)<aF#gbtS=txO?ZgOxyBH&@&$K`5IX^~8Q6hZ6<P1Umj7iI!3LcS_2Kv^gnP-aQue{OYa{s4HGFg2!^>@{I)#Xw(-81cc1_8JHCZo-O+QqTIsbj2%bRov9G9mgp(%$HE%a9(5OuZs5hjeQ+}tw~r)8Ad>-)$WP!q_=u?-Y75dACmdtUn7dCb5=pOzp5Io&cHZZ7f?o}hFq!u74Pt&{aE1^lJ;CYr@u+nVEUeQzl}Pmqj8<RS0c@3G`YZ)$I_UA^34-eDTYcP^(yc_4f{X^DO-&IAo~3nnmSi>b7*p9)50>^=LjQAS~8wr!B-%>mr(5fdgIAWOmToP%8zh?aAG2$U&sXOp@|^~T#_uK^vlKWtupU8AsHtqvWV?5ruU>kP%e4sff=`XWs0t}%`dlCZu+F{4bc|nL+VI5wy~amqXfFmYDiRVN#Hit8%qMYodrrNOs(RIqXSE#Ck(#31Vs%{)-6Pjn`bmsTXpRL7J(@z$#0GR3iXsOe{s8b^_8fFC?ZGt3N#yWx0qWyhlM;bf&&~sBMl-V;G-d)>&Xu9eK2--4=zH}snijiWo<wPZV#bg!w^x1v8cETyc(XaS1+#jC&kk=*lIGuW@Vspv_OMF))uH>9eB~InT>CTDy?p|ICx23tV{F4hRy}!ER2x<w(zJxP9@OS^2pr2qQWLv_sY&cP}%%N2ZM8sOAa3Tl!-~!HB4FxFUS#B;oaaRgB9|sMTSR~Flj6L(yo`FhExYi5i7zXB%qIjd|oj$Yn#O^8LEX?hctaF8<e}J)PZC4F6{ywkXI2HT$>stz7DEoZy#a|!f5}w?}=T{#@Iov8gjGHx@-=N*We5}2r0`SH}60TQX%uIYAs}S!39nrdaq#aQWvuWZ(e)<u_qwu_8nV?2NuD`=RP&50Qu7wO;5_W*8u!=J=J)Q0R#|)nWJau=&5Rmf|Z_=R%ut2;xmD$C`W6cy5Y+Rjlq!o;f;hM=yY1HSp|!KES6uO2B|cEKlS!h#dI%lbxRP1Z7Jv|=%;NHYFO{lfN<ex(|o4~J;{|SmD9Q4j{l&Pe0I$R!C)h_n2-!F%eXd~=AyTG29ZUNoTTojSh~_<n+7Gy*%1v2B>4{PLunly|3Fl9^;*Mh$R)~ec@wS>A)LN|qTwphiK%%S>p};;W1WYdJ__J-gBy4|68t_>yl6b6SL_}^m|2}F5{0gD;o&Vfy|_cW3yjcYcDr9zJ<~dS9MRHb0j$gyXJuvxcH0}3)ghyRiSPVPf?0!d_t)}Q&PnDX?&@4@B71qG(wRCAZB?*Pt2xVRaNK0lBwgZc8iX4(mxLhYvxa8OIWZg)g~{F>mqR$*`{~1)psefAqRM+=n`$K&Ii5y^pv`KD!bzkhgXqL-*X{TwUOGu>E8(7zbK3Ew45)Tk!7OSAOaI@b#6<AqKh8hgcQpaqVQ3-rQvd+2ibKxA7b!Tr4k0(TBMr<^d_D+o_{)(AwwKSi4<yV*?{sBkYXQF&5~;9P0()Y95S67!!<04jQ{$tPen<ec^r#h{Aph;n8Q)sY&KuOrPMGG!fI-Z%GWX+4u~|tP9_S<{>>M?UUNTSvEYUx%mtO@iYM1~iQpTzv1w8aj^HN#kHB->iyk_!!0YJK4pEpd7H-c)7A?<p{mDc>$hUO^#Epmd;+U*c!=(XsHAAe^f3yl5=J}^ygr21kk2c+t<RHu<TwR=!w?~SwPDwOzk=J#`v<NYDeHO$ybht0||Sy&)YmEsS;6MchHAi*z2A0W=wURWBVOR0{J*VIwfWZ4CrX{U}2YNl$nJaU-C%@bq&lt1(06=<R^H&2Di(imn&+G|@6u^!Rre<Y@RE2W33RP!?Orb!l6ETSfbxzAX#7e5Q})|D&*8fJPJwVo;FOobeKrs-}n1L(nLRQWn+hOaPiK$*!}N<jLGH=QpdK=@H&)_kQwx|Qi0&q{_a+L(tV9?tTT8(tmL6xs*OQW^55lV$u8qgvf9Uv$VK`);tUy6f(#&>^G=m#o(8f8Ff*odu9^ZdAiwTM3f0%(a9_1vMiex$oQZV711FCe((kUX2cEgY`>DX&&n6ov!6OGd~*m85R?RLqk@+$w}l8G0&d4L+*Bi8XSAj1*~{H0x=wt88vH=r5Lh>AcaB`Qr@egCKR>(ozlp4yi<l6TP()Zi*@6jezCfep<#(xSK-PR^7z`=hZS8b`Pf=G0%DhFyZoobbdaqew*X|OsJCF*@j`>q#?80_;L=||CNCldK!~{b49`N^xN#6xBEjVba0)*48M!|q_U3dtw>fv5hEwAR!qBc1L=h7Ue96w6Z0qGR);(E`-2=hGVz7S0_1hOj=aOb5S~K<Da|`#;NLxL^{dtt{VO#s22OeFfM)7MreRYOo3nicsSOC4j#ID%|4glsBbrN))yHo%*ram=kq#?g1yYwnPllz}KT}dA34~R%kRZFdNQ#5K-90?;|DR<D(f}y-M7;e5coNSamjqR<m+qW3c2Lp&H%9Q%JfaT=*=_sFJT%{Q!$5EsE(w?7`0=QQ7W2kTk+gE7qAq-s;D5`YDt+-$>m}d3W%Ovxek#8!u{R9-$1Ozw5(e8tvr``|lkZNJDjShrle$RhDydHCC{G94BzYo$ptVK86b*@Tsop=0&(eEA<fP#N_O7S;LT{Gl>Z@d4`IEgz+++v-MPlk?U5#lkK6}ywmnM56%;2Fcij}?JMkDfj1_PH$o6w~=8cU%SxKzsF$w}yZgwO?@DSG=0UUW$ddPCE!Qd0USmNL*$V@Af9KIh`pXb_?mk_KvCjDZg5qqKHxNH~j((t$c)%EL*9($j|AbM;F1Y+}PZp2n>;S?(j#22`3)`{pu8i)09OHk*&*%tEYPux&@Yh#j;b(21Uz33fiL!UmYPpDFCy|4>=07SP6+}5UcdnvQaAoyWI?#=mhK5OKpYCYGD(4YBwg{A0P;PKn8*3M~-)}wwtM;^m;Lw=r*zFY(P271=U+)^N>~%Vbd}OJXS~pan{*n0iNB0#Mif-DOS0uSZrj^nmf^^)>QT*L$Ib*Nfnt{e}bL%I2|mmFhl5YjV(=dGgTCN1eoCQ40riLMKo2ge4G|0QdSnmCihNWw!T7>2nbS(6T%6aYfBJunscmBbzUh6UJmmN?)y2<_0$Cxp}<<KGpl)mOTm4;1T1v;RwJ={i>Cgn+a{O!nLxla(Ab7|>_TuL`8J|X*#$kU^y9cqmF$3-(gz|Y&uQ&7$WXAjWx?@H?mS@e^4qstj_!QTL@_;3ReD03Mk%@#V@h=~#BXql>fyhQ$i@%i-t3Jp^f8jki3us!q9)KswI+jw*`o`9#<nO6z;ZmMK{h(W9b4vi5>eXlD?@|Z;ov~)FPzPu9oR?u;QReobF11bJsoN9D>I11s$}YpXI;DLcHvUx?tA1<yH(rIPzFS%!GZfg;b-XS(J@^5eNkOZmAQ|hr9>O|fRIrde#p>IdDN+hj#Yj1pE#F?K&a19UimT2>1Sf&)-B204Yyd<UTUwP0*cVM8J;bXQGvdSwSPH=HA#CmLD=kk5=pdfLU;9}L3dFLaHrpzCv5NT(eE_IlMQ|JMWp{OafL{t^erzl07HC~%0t=T@8G<Ys?CN)Gdz;*pNq*%7J8N8tfpGDhR}G@Lif`}pF_%!1CdS(diazW-R>s>;a4Y#?7+Rp`gP>;QIn)L>twwogaS4V7C0x^iG>LJXXJnQUyQ{afvWkv0B#{=<lmPKy%okz!A8{3>{4-t1{x5Pzxm7fz}H<hc0<V*tbF=NZRgAMWL2e2(AGQwq@&84d}!mTbIFepOO#xab$4Le`#U9Z0(~{>i_MphLMSnWAIj$|NEi=w2Bj3H)E7|{&FZOE+l*cffA@$eMdm?zmf6?7D}PXR>uuJNHjTU?{Iv&^>n*nUy~9%v<##|;8~w_Y&+~@ZG<ToG1lWEah*7K}Un(fKdmn>;>^lUDTeylQSine>oY8;B5K!AjH9j}gS{D{a6-8hY+6Zd?)!YhVCzT)4V^LBiCUTKBPcS}hH2#*gz*@fD0;o8i;rsqMrC=B~uaa>_9shAl?J<52?;$1Abt2i1_A7tpKGr?%7{RL!{War%7Ct|_c{^4hIAG*j+N__iOBiwdfpz=CnV9(v&~RTbZZ3)1y7VUjAaznylJP|&JhdScZYf6z9+0-IhEUj=P}I)*B4cZ=-s2v-SVNw3I$|=;T&djb{f56=#480E%}8Evq7g|1UaaQSotCdlABMUviBR>D7LhX*I3$HoQEb;_yrn9%DU2O(VE>6azYiZPX5cn4f&xl-qe*}$OS@8r<$Ih76knOgLPJCm3cuNvB;;qAq{snSg$P@n*&?5Lf0C{L?j*7KrL1Bm!HBNzCPv!{-1upj*f(M;YlW%aJ4)qQhi<C;)WQ4fvHL&1MruA(F1?5hrdVWO)l0mNSQwDt{NR;-Ij>;ZNn8X#^YK6G3yhH(#Z$*`Bvd2JZl;J}&>KuG*W&SpbcOwiLmDa=BGc2BH+L@y#dKor{4tS$-F*V(^#Y@6T7vm{$TLe$fTmv^o&~frZ);1YBYp-2#AwVa3zEHm!2V*}i}AdY?Z4)pn@3qC30?klvCXqz4KsR~1%ko~wW`I}ZqC`k?*zx>&oFA};>bv3bZA|$XLcih*GoOl9GbLmLt+`fq*sVnN3U3X1PCce2d`f+<YGDT1)4mTUFuqj&4E^}h^oP=UPzT>kNEjXCX(EOOk~+?nU{cE$O8(gG$2dR&PW{qUu+03V%j?ad<8VDpm00$kH;W&hT)*}>6>W)FhJZO`kxT;B^wk2WP8CZ%F~=%>jSdomNLndWcSXtPQ7k|QR<-;_`Mhc`vKkok7fLT5TJu$-X@LyGh8%pZx|b8$(}=MK5J?}bE9-~;cZfm+~Tuvgu(K?noZk#lQWCp-M>A%Kt>cQ{7qi}mpHjQzQpWYS#9ZaRDq!(pEGG7W^UVZ#}X49JtK$uj5*=O{5CUEN$G^&RiuysZ!a>K!I3j=?$RQA79Ma?GW{Nf$e<&zIQ17Cz{ELk=-_+}5+qhTVzJM+f8m^P!S9@9y7GU8D(&zMWJa!=0~>U6&Q~!`Y;z!jSt+}lHuvk4rm(CR7`gq-GWl{-qqmQ@$#GohFBdx-@0shB+`0;4A0HG3&xP_l{vq;oA(6*Jp31S-gBUME%StmrgW+f}+Cvb%SFqf0VZpk{5%VPQRVQM(BK-xo##woh7CdOV5u<T#wCn^pKzKD^Tr8~hP?l3eeh4iq6IR8`uv_Eh{aejw`6%P5WCZPog%4Cv*j*PG_Ma>)Ehb1RY-EUOVIjkc!}w%w@j}N0tHsE`LfffAF#$z{vBE&41Q;*NkrAT-j4urrj*Zv8^`lbNPN#Ep5td~+I67dCZ^}P$f{Yp)OlI#mEpDtz1&50il5=B4%np{9;e+Y&V)g~bOJ|ZoMP)@OuO!=DWh)#MsK6q7Rh0978jGfabAprOgjMnOwOp)XtYx9bu4wN94R&?NIFUky)d~*f=53$0FH>%hew$bco+XZTp~D7@_IBk3H3N5MPIz<Lfz7k)Rs?2hy+&0u@_3R|CtGe0`Jw}==ryk?p9MY^00GgqqIf{KvYJk<j_RnsscGm&JVr_eK<3VfMjke7C{(XnGjL6(no2>_cCflEQ+IbkfK&|9u<Q_8QjU;F92Ps9X7jFaPoxW_lC>z$E?n-6nXf8Bs#r->ieEF>wR4$xW;UX#nb_2uk?Xx?MtgOyl>yZX<?n_xFl3#ehOMD%rS^fuRy+GB_7NTX=o1{RWo_3EmN~so26ng;Qq>L6L)4(rs~(+@onB#0DG|9}ADUId^6WF2QV^z6U}L1ZDbiXM>!7BML`;>m-FtPb$43W4Ay5a(4XH{93T<ecBo)FyBq@><<dj%lPnH6m$g{RoDrq5T^^ry<nL4TvUL(7;n#eBtP89wJTU!_cmFQ}3UF|&GQ*|I4I3-GvJac<p=^sc`DyjSOH&5v#x@PYJEzNKO+LL~r>f>su)?Je7?D1-f2@FIdxZ>i?Xwl%sure^UDB9-}+Rs9d5+<<fA$b|EPJ5JiCnu9vQd34<=l~NU5)K;*I02v=SrE@BPmOWb62H-S>IDoRo({!x0syyM)$?YNl&+8+x9wTp4}{<?LLy*<2#MS2?youROw~)Hzsb{edjiRmt+~hZBB5nQQUh<Q1Ca?Cm?=M{GMrmDX^H|Cv@Yn=LEV?r$-m9Nu(IBJ<!>$_?dc}DzMVgRx65o*2(L`*03T}%Gj1T=#yC&A)-#SXI)<!bzFA58#IcvMqdKo`C#?iV&Ua=fCk@{->(dIc0d6t#Z{JEXC+iqgFRQsh!_qV|RP4zt@sJYY|J34}HM=ACZ*cz76_NrQi^K#(_35x#Zs<-LEl4pG3bU;3w*3dHpU?7@c?b0#;yAe>dx@P?urWJ!Xq?(LW^GXJm}{_;b*Qph(QUoCDC4A_ar*(3(9hH9sP+vyhzen-(8vbT?9=fx{GhH;2aAKKhCm@KtByu=BJb+zT2@8bkjX9w1mx^aAcz{V??G@?2vbPcZt9&*r_<@Qs(4yIZJ%n2_KfkpdW>|Wk8u3CklQz=)Pc#xtJCln{Wq{fdpfFL4x5v58A^m^ZqrYx({t!eK|nH!c?gE`k3;qgqftctj_tBy{@4Ytli5w@hLiO~gob6wfH-*(*!T8LPP$EELdvXNZi|@mpL$cdetJ{HB*Xw{x6}LR*{4$qy-8cL(RW$8OtK|P$0(uX*r<o?8fv>jP#~a1aa^Z)AZlSrqc-dhm5I&3he9Ec>k`>`WCWHVEG<eYL?;$3!ro{eT)_^==t2m#^7A!B0UuS@3{(Zc6hahC;KRet5>jp<C*nIw)Blv*CO1Jj=WBDTCX>UD)cI-bUzfhz(CL-=3{}Sn_%PywM~;AtpZ~*-_<+K3c6;;eNkg%@-grKo?;cgP^B$ejs9NjOp?s|QUsWpT8PkRDomm%0$<ExB!I77sF@U<$r-uu5YCK%%hEHSP%=r*zwe#*lVjd45G|_HuEk_rcHiuj<&&=eBOHKQdC(6`(gqF2d=<0m1>SKqrsr#2`zGY6-Si!=EzcUF7Gv&_prWuL%GsZ`o=lf`)?(ULGo>Xe6$A2{B@k|@%hC(F+!T{6qjkfG41|Idu{=32*{X644=d{-4Tso(w-CZkz{MdhtFWqhfg#Oq|&E%hwa&(M+Ik}F4Zre>G##D&=y|;IBP}N#@cTs8<BBx3<pJhLd|D)7&OUtC_<J%yD6+FWD&N(Xhm{PJsf2N+Popk3YJ2V2IX%%(QLm-^ou|?X3<!O>;bi=A;X<)~7k0LlXL?q?+uS#XI7Gz?RiNfEt7Ru);i22Q5!wkW$rT_0T_6&V|$Eaf+YHnGko_wxaSj;c!31$MTx2U9AM{NWIb1(o95)MZMGKowklg2oT=lkS92on?{2^odXKxqnUFqlyW0Z0T0U|;|U5CF#wYJ|k49p8@4y(omeN%S>8%9-?*yt0#o`E%lP9%oF-Ns0!J^eZE1_TE^Sr58GadMS+<?^fSj<0E>z?kvBHckdwkX1Au&WgE!g%AAJ)`i0YHP;O2(F(v|O+L(M1z@f^9U0)PeiDA~{yLw|MjFp2REh-f`*InDlH?5!wkf~0MV0gv!ymi8<p?_7|?)l@v@3a23^z$4LyPdnNMrya4jDC<|x#rE1`hMVUCPo@tV^_zKlt=_}$?htF+EgBP3jbV=KVAO#l!j9;J$5wDa9WEGjK=>*`wT50LH(ji=Uq~&+0OUZtY>L^3PlK-@i6cLIvT=4X4o;`GjRh{824nH(rMvrMsIuY6upkOB+8g82cLDk0=2ZmcvyH^zX2HYC^={7qqtbyz#q?b^SHS)<4pp9tz=2GR1+8Bg6>+Qa7l15b|~@!Buwu@7$mqVP6bZ(q_Vl>PllRLD1F5pAt<=Lo*<)>N$iBDqMxFHV-k#L-BmCFiKClM4QZ}FO>&QfIUFW@3|qvAyM6Av@FgkPU?MS*fl0Zc+A6>Z=KTEQQsS3({1^?erJmI=hLLOvkL_f$WYkk-vI)XDc%<V8mTZc#Rkj-4z^TN|lo4hMS`~+jldF<Lg!W+}hEl_<?0WD;f)G<t0nuWU=AeRg9UD@vGKm&jw=O$Ra}2A56<X6*D5-OfMMd}vi03m!D1W-=AoC6(u1ewK8sAN%y4acpE)Z;J7GME5*%m^wC8tlu+?Y>MTNd8llsXgly#cM<o_}(eNI&sNO*u05T8u-n`W3R^kT?uWS^{p63Z7{^C>y562%)o8H}L2zbW%?F#k2G@vOLEmMohCs^0){~zaNO0QL+oM8r70#4#gZ^vudI|hH#rFXByb9ElYd?PRng4kvG$1lj|(Xe33+675-qj207iiRa%Uy-E|iRpRh~N>9}heDr1U$AAn#P+N`dP#^gLfCbH29r#Bp-f?6Nz)v|sEK+i}@fgJ#Tkhdl!hcW~AOP!p1g~X7l0a%gnp&cLcdN+Jw?;ee96arj~3RdAtn9-hU=Z6EAcBl*>`f0I`!|kL{&@ik(){8+wbO-ARafBR?FJA_A5q|?5Aa-hAqVS77&5lhxnt)0+R0{De!yBRzELnKFMC>OUX{HSfI_`faw>E1*DeQJlGRzmgXc;H>45l_E<rh2AQj2z=<}nA8fARvX>*<d+VKwiV?Lltg;RCR(ux${Ap*Q_tbR$HYKpdh`;yj<qK^%5CWk;;L!lNfv*q+0ZfMfna=}dQ@S+T}nHvirA=?y!IhmJX7h<MWbv{W|3IZEy!*6aBMfjS`{p_?FCPd<>&8|(qMDnQ7qC-e$m3lt4;(+o0Tvc^G1g7fdy4bR+wv8GwPty&(c+D*A<uSK(Yg{^4?3|9aUDxlciv%^P?+}uI07cF#CsoY`-F#LDJIC89AP>^`Zq>UQ@Qq61QD!eA7O<w+#@oDvexsHKAwkgrGjYTn<Ims%Zs$~ZxE@^HJuqR2<+P)-S(vSppXIJjKvrp6XyqOjqm~OQrvIiBL&<<|qdF8o5&~HQX@fI&VgEm&vp_U3gpc9d20=5nmMzVLurvhgI(D6_IdKJl+0XB(dB;(!%GLV`)tIjP%Oa(#R1hH0d8Ml&@eWyxm<!h{qz@?2R14Pf{<cwo`3E5++A}VA+0CbSCDAu<KK7QCzQ{YGL+7Zan%tlOnbx*?<>MkR58C}Yh1*rHRJHF!Z$~C<b%3~G^>}q_84#h#@kQq}&0}LIPVE~&TueUzBSa@X{D!oSTmPaLuZFE+<?!S0nT*Zz)JzX?pGK^bo`vWYVa<uiWmi59>kuB36PtL=;EO<8UKv}{@Y^;V1Q-qEL8wHBe+UrpSDvIEKtllwh?xG{NwP35d!jAz?k=6rc*S2550U+I$&D%~}^eSYRDuQ%Mpv#c<L7xvKUiq~y^{WmcT#-eZ$CD)^$N*Gybq$~^7<-|t&_0`lb6eD?3v&KP5!*xV%&TsiS&i1EMD}nP!N(>BZXka{(S{iA(7oICMx}V>JVgwbZ{_#Wo+y5UiN}=XNVXa50-|BuY@RH1p0O_v)QL2Xo%JltQt5m`m@WyccNy99+PX*EM<_)a1%#@(EHP4U^M=YV<uITxKq+-)6D=2lHxsZHkVbB_7z&FFPsQfrXNKEwfP3SdP<ZV2emr$!Ul`zrc#&b{3aw{QI#y(rE1={|6r<9&OVn{EIfhT!ydkh%!BRFYZ!ydqw;zb2K~bS$+9jss@_(R?B}u)t9q%ul`;@)hsaoOZwI1jsl+Ronc>Ukx#zIv~DzB;d_Jnih>}@gbDL!Qip~!`Nz~{)G`XWy+#Iw@y?z0I{Iir9l+Zp$HXZ8d!Nw{@NE?*a*h{j#h$9g17B|9uD5W6rUNs36)adHZ_PsvR6T+nxGGRcg|)F?oB9nY0cc<&qdCSiUK0E4fOVPM7xyqgNny6d5zErc|$mzbOOmPKB?4OmlA5>|~kKY4wwm#l2JQ=#=rvNg^A2761_D>>|R+zy&B4)`@5-fdN>Fh-TSGufxJeA><)YFRxkO6^ITU8>fE1xgX<-OnH%=T67a;_h8OEBplRgs&u!F26mcw8r|CR3EhYG%<K<4Rz`0t8gC;YGwVD_Kxmz*fqw%Zunw3!NQ4ofgv`0;x2BN!-sWhu3K$_Jk4GyG(#C7SJJVkzVoWUe0J+~04C`ybHAErxW20>so`|{wGXU1P<!z@iGSxz{I)jZ-qluqS2^IRyIoGd?HJ)(Op_#J7Pz1uYnz3;6j7zZJTH!g0dF+9V4x9e%~v3hs)7fs4;#X_`mYLydAIF^dE~&>Jcm~xlIgj}4FqZ%>3ENMG*@UUj8z35+)uIe`eC_Xsa)|2Q*KD&^i@ILo1n#VBl7+a^M=?HvPsEMg--CLr)gJD%)xq^p>EW<4jBAV>;s37bn2(l98?9O?0|=SFJ9Q@Zia(7+-g+Eio70rcVCogz`>|0OpPp-rGN%G3kuePgnr!^8+Sgdw&)>WPSz=cmXiz0EnVsFPAAFvJkja`s0GD~x->LUvHD|G)PoXK=*zIVeE;URe$Haood|e5ivrXWIszn)2uG~s$I(qf<lgznJ6mov?ZfT$SCbDwTYZgza73Y-rdPLnMskSQ2@TaEXuy`Ug`H6hh(T-VQ+P|8fJce}shJ_Q!vpBr#i}~exOHff2l=(5hb>Fy!V(1$`mGe1zC<?IYg-#g%7(Uy(ykg;Nk;w+KdkFtQPev8PzR@S%!rZ@eP<8#7!<By1x)Sx3ZqtU^Vp-!=1`iQnq4LgHCfsR%+c7sFsKvt)RR}CF)z7HntN1K2WEImiNvP?rDq;t#XHVZAET3+<4a7GWFCeGCF3BcI{n1pCcJ`>0yn@C8ScsYuW}<N@I-R+0ucWezt14h%&^kzs92bu13AFCu9jAwl@|ZTo3sNem_3vqeyjrUDtJOuHWFnKhP$1v^;5+CW`A9oWfJmnC$R(802HK3#~x2xAAPIM_tOzxwE0ZfU;~F+dWc(4LGShm678viY2W?nYh`faJzdCb&+5)}<B~X(&c~+XKNhAn5yh?8pH*SjNrb_7NkbBmvX*#ZZf9$_J*sEhXyn!mQeiYqaDr{$mu+Ey?iYtJ#{&%dsk{3_W&KK2cnhRvZVPOG*hb6#1|N2w0o)^PwdcbO-0mN70O32_jd(vAvgXRzwWC`d=K;kirHzT0Ip~~!!k*_!EQ@g2Do;^}e9@XGW*zaoYPK?s#~(%=c25P85}oJ0QL7cxdtJ{q>FNj{;T)CQKfjcFTX{|VONH&~7US-g`8p$TCj4d_-zvBBZg)$l<q(0b-Zj9MgSeIK8)|zWSh77fHI_=U-w#B;u%svbk7Kw7o;Q<~ZX_Skyf}M`_C*^sT@%}x!v49`tL(<|Sq|AMQ@Gw(=3&7k-XJkV5vG8^Y#T5?u|AD5(WC3EIHGNa>aHjnpYQ{n=h!Iu*2QOVhS6MX;4`kI$;}RldiW+R^P_n0tv%oy;@%Go_kcm)J#YEJ&gQc+nZvEmTL?RzqSOLnqI6&2y8NwE(4MY`^6dd}ytR)GJU~<&ry+`KoG@gFpb0-N4|E{X$#JWb`*dB8N`d&?O1KQOes|&Gyb@Znf>SC&qXpxawRq7ufD~v8ZV}Ml94<4;U4GO7ObC%h+)nRNPaH_}1cKT4uv$ujUs*|DudtC=5(uee>p~);<f909mPL@JZWf6f65;4$7=_0hZxz1vrR{^%jq<H8us${QG&|FaoL!O$HgNT=Om$x~Cb{Z%k(<HP<g?Bx-%URu<i?o~SGLNLr=9!(w)MHeTW9N7Q6e$1HUjuEgS&2>rKM0#<Boq`we6pDth7-XP#VI^Dg{U$Vzz7g&Ywvqg&P!Nf_OB?yEvi%Uu>Yi>RREkLEOVZj-55smiOS402k@cnpL0}Ogu%`h|oMK;)3Emr_X|O0CecwRF76{d2F{|abPxNU3@n4)f&budZ~2w?Pe~1?B8bGx!GbI3oyQIy%)wXHAOvXTG<^lXf9T+ad1D>lq+a!%rj@*Z%U>`jWh|fHERr$&~7t-Dans>5ScWZQFQ`H96o+DR$%5jLIh*_u{qVO$R9xua5Y@Q2VEDZo}t;`!N-Po*qBncljlB8Gnh*8w`iqp=(AC4K2n~WYENFrK>|Iy)lOkS_Er#xH=<ou<oR0UJEHA28`SDutA5I+CviZJyZ)NTDK0&F*y8!3^}d2A=7Zos4|>Z9Sz;OI?iEtpu>-%~L#>sWsfcMiR9vCqw7Vk2bu{Li)`0F2r*NJ`bk7}$x)(E|f}(2=;MAC0Q%37|fO)(@@1mosd9=_Lz~^1xAAgC(+RDc!x%s)^D~v<j3Xx~ti{187{^AODf5ScFYbk30NrW0}#Pb3Eq%fxY>gXLno<^9EjMFGVjifVpCoGIyf8rt7M+1=6P&!8N9O#^~_@|cXEbH)2pDho9=%fG^lHMy@n_)LR30IsvRo?7g9&t#TR~QL**oYzL;5Hh|muuKmH{+YPz%wSU>2}VIy5(V!@vpi@wF46qi+1!n&#=zUWQw-bjp{}`IB9v+jZ!^L9l8X5JakefE&IJwc}267>ky+J0&zmeTCYou!P~j5p7ab+gZRG{Y#~nlbOCv5Y=b81UFAG|Nmz;^S720d%{cI+4QZ)wOv$v$zq+fz(dtZ}dO*RC?Vk8-{$jepr9V>%p(>=}gF#fC!5wnFM`k%D-XQpq&wMq5;4DutSV(rYw~AtW7=D>Y^^VePQD0|;+pQ2-2M~!V`Np~%?)h-Y4PG98Rg#w8iRQP35|6c!<M*+Z6*n3$Hv9;yYGS#m`;^+ST&s&0lD&+Re<WlH<R`O<^f$JV;KS9%>v-E(tmhnJOyv)5w)8|i5dV8wYc6t~dlJ!Hqbj;P_H%J@tn80lb_!=0_;oRB0fr&t2d-cZIV1#>2@(g8>&tHag<BQ0h9}%F=zNIvbE`>Hn_FEC8(3nVAYUc5D#X+;Sw2DxoFA0ldw5rM^*EJkVepYGy?4&b?|R6JR4f`4%NP(An|7Y)+002<rG>#FiAx?vd_KN7UjpbMNyLEMbO)^YmT>CZ()T}l9%G%)7oKUFLm7voTAbBLS7H)M{Dq1aXk?Y8abT_g5*^j6^TbsON<Qp6D{(Z=gWx1uHkr0zo^6HfN0{wpX4;1mvIiu0Km-_Ez(T!ZOh1sIfJ2=#o6!e;!-o!7xVeEVyp!Pc*}#3gGQz4wx=5&zbZS6TL~h{>Qv@%By%IhaoJ9C=&qMdf<^^_kE-EV^d@6bl_IMR&#wMyLJe#7xmKO4iFMc3Xjku!~K=tx&abV%quuTr}yR@_nYugZ5R<ta~8n{j!ks1t*Y0Wd_=qZ;wdq>OqT*9;}gwvT*pXvMdU^lGz^O>KX*zANTnrnR;W{)7!qEa#7V3%Ib+9P&x)K?{OS@ktgw_6fC^>%Sj#4%le#{0ZJ!~HTlG_7k?TD9x$TW;9Hw?gkH(+e05(hAJ($!C9PoS-cW6ZL$}CZgL0VVpK?XktX|MpvaVibBhmGQeE>Onha^c_Z3!M8(Hc>JU{qo~dB<oJ-}2H07h+d7bMIB%D79n-=!40TS7$0f<fLxD>d4m;P-v_;sh=JSs?lrKJ^%ToCdl)bpw-b`KJGX{=G)+p25NA09#**j0Wc`#2Uo+yLF)LSW5v_g5@vLwJWkj-&H>bsb*X(SW)pOdd020V}_QmWM||j-F$TVP1*3<Vk%uo=C)nE2K!Js~arX)4F<a*-y(0d7Mj?!zFJrhrmnjWwCT8-c^pUAR^rzzU)5-fR+T_g4zH!c<6Zg96G996Icmx(qLg0oEI+(%G>M<1CgE-SyU`$HfAZM=^_Rn^>w0%RDUXVhQ!#UygKY~D^hMg5R>kVF{}Ggv3<Yj?y-gL)B^{g0BnR-FPSH~2(h0OW~@1dqWf!$3DQp*$?wYNKB=J{Xmj|bd=OneaDW``wy_i@csmu-&|E~4UYAfS7%a{RwO|f3%Qw^C?w_#+ae^|n4`k+~fYuCcV_Zhxr_V9EiPVF(90a#DjQUu((TxI*D<&J}euWwH!}1I|CVO>P`AeRaA2<`eV35jO;5FUPgd1ei7b+>ey0#Brxoz!%_o{fh;G1$+I{{PJ6U?3fgy(FSTA9XjDO0dB)+fb|MS_$V0l~B)SYR1zg!STB%q&0><DDQf0nTah7WLAU1N7f6Qn@1U0T=>WLXHWx+yByt$JKl3qH%qEfMaJc85A@0LpV;Kv3ZpANp7{=8|ar6_KY3@^5tJa>%PFrIcsvjLMpVZ4kWcwvT0XP-ATLz0n8YVJa_f4-i5hETM>BN44&Z=qFUh^t7qt3pI@|8EBv_-glLf7%z+X%(h)13!zxyImQ9N92u*ow+8U(|1%;cH2#`9rSR0`KaYEP&eJ5IbXtz(xKCSe)Wp4VKB2LWl9R>CnHACL3uCm#NW79i9po=^VaKGS&C^R_PK3`gq5Wy#;Jr3<b4ptC-_5D5~-S8B#RiLUoMVEK>s_cI*L4L))GWJD7-@X>oBxZdn?BNtQ8}f>Nk)S(Ui4Ex3p##@<salB}eidIpR=ihP9XATANQsXa`bXHVnt;{JW%-{eX)Pz>>I73Y(1XEr7!2PT$C`ce_H+<mV!CSg*7`2~knOEUO{w?pM@%(vdbd|arU*Ash{(id3s~unAUpt{u{Y@>s$2galyq>Z#zS^*N|D4UK5av0(02!a(NZ^!pv!QMvL0LW$coL4TUAm-M^+Kzfy-6=W>jQ6XJ!H!fNLjxf(_eHpo&xkOqBD>#<Q7e);ag=Wan>n+o$wzg6KQ^g5PJ(_<?(ebj}w%P8zaVC$rxLpv%q-UtvQ$=L2+wc=9Y1Fdv-zr+UBqvQ>c}>2ayd@hxH31JKBi28IP{CIqTiqv1mC>V*u7RYgsK7fVxuhNZ>C2fxB?^#Sv2C=~SHDV(|IG@v?GCv+t1o26Eibc}RGG3xWT>eT~2Z}=gX&A{&>lSwx~5fWRZDk6P;V)fWo5KVVizcW<&%duGgp-6~DjOvJVOX02WZ@0{b(BWZgbmrcM{!C~({pGJ}q=(&4#$LuCQg+9R2Wu%Tq9i)ZIrW_60i-)+TD~=eDq^y^iwfTmImX1u`-bHCMYwBlyoK1<cC6>M=t+haukDdnVuhIvhx>&K`~UwnT8A4|5|{N=K_*%^&@cf)O2-_?Q*~~5+M|B*_VR7b7O90R_VX-d=OaFN$n~+pee%RGr$RD6!s1n=Ra5(xk*ltDLh`Jj1&l^jwW1d10&epmQb;mE9B+<SBio$6(6ChC2kS62gOm?hIhntv5+Yw-^T28s1{6Is$Wr6YjZz(@z~i4{*t^c_@dGv>0#c8Q!U|<lsQr*`ClLXsm)mm5S*Wh{D`-iiBDSfEX4FlC0d}6!)kD}wG}^r$)!@aRDCmvhG<-aH)h-(Rn5^Ktpr1;lNGt7JJD4{B>tc}}a?J|gkYnuVNt^L6MyBA9dKLW%WT<j>VN%JHp3H=0!MpOhBUA*PH$3{?;CnahzG6F1&zKyRNk?YNLberO$T-=c;zfo`p`$E$sIY!)Z)T<8K%I_OOhRnkf3xVd6!iQ&!3`@v+OXc>>buEpq@Gy@_kly7XvzS8?+FA|F*6-WP8kzv^^sROS6cV@0?8?VXIAPy3N2wtVG^M@D%)AH?BUih=SXPE=cZI<Hp)T5GgF6&v<HX|RZr0rcbSbo4M-RRTp70#kSoQzpuMLgG)_hzp_!*kKw&{@u$t0oh;9I*cK(A9;B|<K$v}NC;aQDuO7yjA1dSH-FHJ#y{-2SF<zK1kw3IUAhAU>0G2AQ>cL4(ScNV=!M6j^atl;L%ffW{47j@@K0CPWu{$sXwv<MCfQP-LDX4AKHEBY?z56fUXiMfZO?XQ72S$kYC2E{=R!07!SF6dQiWm>#jdn(wC9r=ZU(p?*v2NvM?vE+y@wz1~ut5lHYU+%Cch3So3np*LQ<_U}b;w-~FjdTJaA`8nYG7^Ksb@mLB1I^@0I?Nw{mYaJzJM@*o^$hZkM{+b$fifOzEXr8mi@Ra<kO=Phl8{_&?bfJ+r^#39iJ3}bW}rcIxp|EE#sWE!sxHmB&C~%_DBvZFLc{}}pj|L^7^x|I%FNBGlz0obuEKZQ>VL0zWC)N;QPd$LT5PH}@)g(j!Y&Z9YMAPRnPQMTrQtn-LoE7a>1)S(XFr+lwE8=+?OPI5r|?X$Yj3+r5X;6G@Z*%<RS7a{CXghvp>eo|{#6YRO)(P-hA^_BG%?^gcFsF~)gqYfEwi0YM^JO)#_o2e0HaN*qPVgPi0K+{gWZM4n?Z+DfHPZm@YdpTt{e|HtGlF>um9P1$qxazFXAF<xWW>)C2%prPB9J_qSZ1wL)8z?6xi?QH$-l|Z5+aVD|wQviff63<MB9dQ?l_OI^K4_2G&9@sd)XH>?g8oe5AldpN8smxmovC(XDJ`he8CHH_FM_9Ll`fu`;P`V2B=9=12}Vrdf#(6BQnBJX<x~?Y(P6#@u(PNH953nG>pEV)f9J`yKC6kyUJ@=P*NBSGMDlbY7Y{@RR<(cFIP@H$$WPeu;aH-wahaz*xj^AV^|S%n1;CQ&C`#;J2i30mP`Nb3{~M1`Y=wcZY(!QU@0vw@h1*gTXFjxLeo6S#eR2bnWwh{7sva$IHi#CeHZUzK&@7aKa*5Q*_e-leb=Hc>ztp{5XbZ4m!9{qS_QOC~J}(?)ETrHg?axEv>1A*a>17>RW@KrQYICF%g4||D-0iRGMBY1m4I~EI+JZ6@mR<L^Y$DczXCp^PliuZ1HFd=Fxms?{+IItWPQ-FzuY|KKOeT)Cbfl%o<xp<TiB}qDBtVL{=IBzIvtu(SQ)2I7M<1VtNGKo-{R0!|yOxs1kHT^d6n^3&Bh+u)XEyK3P>c#V+NR%P00BHV1Ad-QThYj6v1HqrO2p1f)(!u;ZSSL&TEH`z}BgV;@7Mc`R(0Q<WX*oSqJZ90^QBiGXuD>|{_&ktpM>@e_VhHJs6ChNn7$n`PX%625%)k~gsU^I7a<Lz*Xw&zrPp24vcBUeoMq%uzOcZFH>4C}$~o=qG0&6p+Q*O)@7Z4D|;K*LeXqO4}&2;UJC5JX|Im5VbV<B5WnF{E~QGN&;Ezu?G4(8424_Lzf=f)$Jne*m-Zs1)hvdL{go>BZ&R9k*+$NAbMRJ5HcTkIe)sO$8>dbIR&03#Ej@Ox<xG5yrqyW6vQXVEsj$p4dGH>0J^Hpha2Q~ncZ|Q9GWG%j{Hu~{_@hHeNdXbIkFn3y+oVyHxy|2))cziGQyFT`!2acBy<S@O_?GryhQS<&uMrJQ*IA$A28~#{sk$!P|H;TdnjzpKU4$7b}GYwwrWFLw{#jNtI6^~GHRTPFhj{AY^&8Xu1XA}t(B;>QSt-vix{nU`J8L@a<LSm86X^Ji9#00ARlcD$psXZbWz#z=-V%iS~f0?1QN+7ewf$-#NmWn9)1Yn;pkSxZp4PjMEkkG{I41CwBFzhF3D<ALW1~o85_o>MLp>iuiv8OVgkL%$!sv}r3+s2k~EsxLM}RIzBMS1t*Fg8@E5O<Tjdi3<TFQ3#adkNv#DX5R@EE)VNwA$YyN7kdKW--um7a~s*CX1b~G-@c26b0r^@do{8?HVde}YplFpzuN6A7bB}eQJl$$2LZI7in3L}N0*$0ce%2A<jEVDKC5}jR$0y5?Tj)IdO1~j&#3j}aIXOv)Ydo{)ER-hO~xx6&F#<>gPw7su)2mAz*z_80;5nyloA~MCG+^9u)M}niQEBF_N$jIg}%eA16iu4C3H7_1q57}i|l+Yc*ds<$@7+wB!no4VOmXB{65K~q&A<|qf_`Up~8-Uf)8?4qK=9;|DG60kgP#C~2JR<W}7*&o0Z77*U%X0ssO_d`troPQ<EDUp=6{OseED@ab&V_={6JMBSP-L1G_^PXc#*Jmk>`B_p@c$0~*5r{n?1XYprQCR^0tW^+h45)HVy=5B-|&Y(f`t09qnhnvN?Yn5ldquHXegBQV2ZOmX_&r_t<#P6iB;qUIgfAwc`seDQ!gnGTm*z2DI?+k%bLPLzL)UMC%^u3^}b$$fSq^Lrmi_nRRTEvU<-yFTOqpuZKh54M(rMUBIWRqJU8Y{f(O_lPw}?aqxKJlNW2ukgSb78H@|N^nYIkchR!1SVNFSoZ|=hTsS^a#r945=EN{%mrDNt=j;nw~8H}jqYJL12NX2}TH}lTU9#P`x9|TPZr=efd3Um?modRSYco^bnDGuUoln-D)7I3#H$U(Zk+I}0@a&}n$CLfRHj+l#VJjo~USa8$^k;-cdxAf({4b`2yJnFrYNm1#zUGT$ekQ|eI3KnH9DU$y4a}u=HJGqeek+VlupaemV(|0=l)0wu9w7_A(Up=uWNzWX8b)1zn8#Nt^IKwX`=cQzPr>6M*9>X$YV-stlTNgYU^|D0BVnlB;$1JE15^@O2)2n9Ac2B}&;ZvV^0_uQUj>}*9xCD{Gv&*f8cAJ5|bPMwJ_qJt4i2wi~M}qIuu^#|^bC~lP2>jtq^AB6e-d~ludy^Lb_#7^85qk{XLmQ7OESX3yy_*Cz9qvnw57Qx5XH=4x%SMuOTNl>jqG7c(kmm98?rb^L@IiWnIrj7B9GSuuITF<kOqynsnHnnyKy>;FmuLhb6Fv*|pS@*rST@LPlb$A$1|B@;bkHv^$t2|K5F*3dCv%a27ymY3jLj|WsaDM1k29K=IQ(}@)v-uNEaFE!RngrI=l3w-4PfJd9N#~-%)CU-a*boxQ^Ug~`X-7fM0^e>hbHe^TIy*O+Qn>2WhJlJOvZJ?kY<90u9r)aw5>`6c)!gm1G6p1+|QHxup;DQvSmiD(aUxre=itCL0;rQ)PO`}7zML_wp0ZR_%<1@2$KaX_|P+G=Pee4qBUkCAyO3jpMglNZZsEyM}kApKe$!~vnmutazknw{p66>?8uP~p3&&LfIzrLK>L)uP^)C`Y^Vbx4t4*To&b_n$PfTF7L|OK2nHsJgQ|5FXCP#TZvwgaHimvq?<4((LJq8d7|IH?-wKSM{5|e#J^xd=MoNgnLEX4s`?!@(US<O+SjoQk1vE!}qzo)?No^0Nt}}GyC|ACPE!nLE6^(54vLTDOl?7jU6!KQ%a>P|8&~<Ka-<pzz#ufU8*HVWOCZpryp?5?_UNhU?Bfl5HG1&T(($dS{9}-{5meB_qI)7-%6*YB>%NG`55Viy9e|K~>m}$VlI^zd@{hN>zac(wAWEt5ZV9U&DV0CfZ#*e5s&qO4eAxGSCCN1N1L@w-IYU?HnOP8*=Od!GbSw9W9dst6VW&T-!NInCwz(C54Z8Fu1KjMc?ZAE287`u-~p*+Y6i?&?nCqV<_uan~<mVlhx>euP=QRpIQSw)Ar7R1mUY(k;LrO+*Vcj<a#JZ)?l8G3xC2m^IyAm6Dov(7E}!Gkk_W4T%?a7+zjJjTn0A@`3W8a=S@aJ0u%iD>~c+3*ufUnPUQ))-rsjo9)B1u!sKCqu09oJNflu&%}-(Iy2x9XCkPsgtYO@*-sD+lKjJVklaWwTt#HD>S&F)c7NS3mYP(*Tek3mFd=pX<Qk$`H)We_}qSmG)?G`qO6RdbV5~TnOw6Aw9S~6>0}L`l^F$fHy0M|@CJ-Ytjyc-FoidzPC+z6HcAt&Ow@+)5|^K$BhaXf+v1wX!4=u=EW<^W4Rd*MF_W$vaVTS0vY_e6R^2&c_ZKf+s0_h*_P+bkVU5jm);J#7M`4M`2R<5467c>#a0|4~zaD>s1#Rp^mb#wfyKIdjMemwO5v{af+^n>ZmfGCVfp@P$)b0cu88$k)DblW|=4|NN<W?F#H8=*H5&hUP4x^N9Q75)Hm;YS@KR|!$=~ql!%h^vtl#Gg7piOnJ7zX%>R-PhFR>G`9_Xw<5Z2DK;_Z>OjT~H+K8d<g|%5pYl5LfnOt5sg{Pq#@MJ^>cT)IgyDJ#ru8s4W`W_k>Qf=Lx3fjB){yw;4nmH+3tg`CkMc%|u1i8Wlz<63f(!CSD)*R8F}1=<3o{M>E-zwR$J)r^QTo5f!)#z_@CWCBvYktLjarXYLwMTgEOaY=$7bttAXXtgn~`&I({?ViT=EX}6JprtWI)kQ#w~1*mlf2nBZ`RjtSY?-*a_m==(VuPnA+oQswe!mDo^u%K}K(K`2ku$)_uL!)Bd$(O-#mT|llrMQ}{e0?s9{!z?Wff-Y5==r+1PIM8E$l|1;7>2&3-R|i+ZIgp6(|)cRFu<i>@0XNZS?l>)>!l}D5ckBWOP&_Ff%<nu^$j~yis37kgi~crLB(=!iaS^Gm=trYaPTDOc%9M$G)J!j8s6<c!zB+T7c#@t%;sqNZ(A+^I2pR&af4!7EtB{y9b7%965WdEuNo&G+k~Wq{pm=>@pkfigL%w8IlMC5BlZGaRQUH&dVV!UEasL2rL%lsZk!;-A?t+u=Dr6hR|+|$jce~Su0f+)Tnp{Y7!%k1ZVqw%82TW%cBa5J<OE!c4-wQi%hLbM){6-WEu<*fxELq|=|T?7YP~!h!k|d@tlTHM3<v7)GI7I<Xs`6b`8$<RaKe<PQ!4f1L4#9=ilS4cX}_kfp&pa*ZfW}LmmL-x{+?fCQOMmXiGqQ<ioj*WyhEMSg3$o>`k?5Kmn}n#t+LHe+JN-_uo0j*od82%l+)sI$Or1DMJ<lh;?XINff5@wG{h6TE~r-gA`C6ylJMzjOLxEZqNs)W31h!CqYld!DxN4OFco5Kn1vb)!B;tP;tKKC%RTZ4HeW855Dy#Rq<mf<#IfbwO-sT7K)N|tn6vP-ae83voKh^9Ncu`j<yo}=C>9u+`%gmq(*eE&0?axkAv*3nO?&wM8aBdNscj~7GSLTlV^{5R1>H^x+N$@ksQ<1tg3wRM&<z=>W%3Oixg+HKqJ_*<%<&L$UG$;A)360xcl({cMZvq!+neYPWwXRaBVIK%f`#To=4Cg-(>d-836iGEn^Ky9zcmb&YVYbSObjM1FvC=h#VX3_wMGG+P>Kstnsie?oU@?L(=U&@-aD|fpf6StQGOH7v1t=#Wk&$&0q%$R@|GwBPo@SWTobkFL1#6Ag0V(4pTR>oM~e*=;#CuvGN`bR#hV($CBG`ZCjrEV_TIpXV;mx>I*y-^SjmA%v50?(E#{E0s1weNd`h-20_5U&2uz<JDh%dCcvJcujouEa|BW&^v15M-+&O*#?OQa*iGK*glLMUqEqs5`-2I~@^B}ISTh9xbK$M{*I(j$<<#iMThB4ZNI1Avvn$KXS2A1ni0^*_~N66WYI(&ge)j|iznpRgrXCpf)PN{Bho`R#_?G9c&%#sF(0Bmb_{WHz33CYhtlEkZTLavTd?4fzJ){q9sf~%3|vHZ9@Ua)qmRk^MP)%^v!ed^&^7EjcG{4C0zW-CY<EW=f9(R4>_30Asq-g#wdQ_1cS+vt|_D2R7YVI-D;U_#6nEL&wBCNaA^f)y`Mk3@BQ&M@lqd>Bw<BiCyOCis2dzb9}E@Z0jfp%s97owwvFpY8UXu{C$^E5JB-)$3K}6o|Y$YW>S&tb}>jZ~y;Fe&`+AGc~H1(Iw+3gtn&l8msIYVS)&V%M<8GMCSIipzswx@Xk{Sh}S>9^~08|@WkGM@5||?6Y=c!rTE*hb6Qd2F!Du#AZ_#@ps$WkWXC^l*wv~;c;fcpd>7-+((_6!c4G*XjIs~Iuo1k<QGz%TkM$s~)*`S<9MfL%Zp)a$jWS&x-MMDb6|;!+D<^*&kP?XpNAFc3Jn#NYYe-8T)6ey#x&GQ97AGKcuR2M!g<+}u?9nHM<_nHw?4m+b-5B$<ZjeDyZXt?0kF14lWO7-kkITirf<!iJ@NusNm<bD-kvjjdKB?ziHt~98x|a8<ec!|_LO#@T-2ybybB#UYY->V`)K-hYC12tDNDPh71SB%QsLJuD@7#slj|2!oJq#_2SL}L%Fr`On&&7ri!40^=NXyL6n7SRUE&m^w`Y*pUD0#c>Qy=V;Xq?^CABsU7Z6y3ACXeN|fq26UrClC4LhWBU>>E+|EXf^8PLndR@9EOe*Fzx^!Up(NF<gGzp9Ir@0ppR3oMAaIFzls%WFH(bu^3c0)e_$GEfoFEeBytjZf^g+zw3-hHjXD~pmj>mH}ER0@`lHhYJr}@p|CqxOo-pTR5gqnij!W@SCPxVT;J*%^%`42Su1MbIxusv<dfi2j;d8J*n($mF0Nn@309wS-)Pr_#Q=c(TaJ4vIgerw1lS8Q5<B+PXCgUWCsTOj66oWfVCs4#cZJ0XCf*crSulEV05aU*3z|)1ane|P)4p10!W%!g<h2?ic|hn3nXWCYT!3hi0og<~CI4U@CAFpjMKFk5^W`mA2US>n)%m;?9W^L*?l?%2;nD)CG3Q}_yk1&<VGyS-a^sHx3IwwHIUVVvP%NE5mh63XgxZUsLtl8}(?#YykWRKm&05irv#)k$(e6dZU107F;%RDR+T!2qn2_0U`cefa>GuY%O-)k#Zpr_~oMWjqp=bItJ4oMJ%n$q~!&sFRw*$mU7om;R2L8q=*@{Qc&4Ce^0>dRgXZjdG_0;}%y88S6`oVs6X3)3MNAp8Y+rY1BFGLvN@PQlj<U2(zll;C6ED_wnvuR7t&Suzmk9y52CM-a0+Qrtbh3XLQVzF_JsT$#-Q`vaF9*Iw}@md6m_-Sb2PJQ9I2a$^<o;#j;2T2mggPp~a%*RZM=jQ&O)}jWOf{+dgGlO$32w5*AOB{ZB2#EBth60i^l_n<8Z^K)<%)84Rq%jQiIA-gwADH`Fe;lX34RTyBA;(QD+=J{~m!8U7s3<9>p<;T~B*<~`z49PJn8fQnWMl{06vNBt$r?dYL7yBZ0T>0_RV1Tl`^h8`mv$oS!&he=P#8TIJzD%s(r15;9DhGj%o?>bF)$WZE{#SwT3jai>OkT$c^PX1QWvr&Xz>ks@pD}Q4d0OA(K<>+2Uh3pm|}if-AN=$;weQ1ACD8$_F|hJuPGRHb|1%!Ble`+F+8|?&M}e7-4X$1aV#(m0^6cT)H|Z$-hlHw*ODSh9*VNcNib9PYE>5KnKc$NWGI6nokVfuKjsf6e&PQ63=(@~o)nEa8GZp><Tq)bQ2&Weq?E9??Y&NAdB`EhPyVQw?b3oKw*Xy%Nyr;2>ml?Xv<##pcuiwY+Gl*!(>imY_?RL`-SCTznZ`z^G%BwRM-&&ZG(Bxu>^PD}PL(*s1-`Sc$-ep)(7DQ&eNl)dP4;hVP2p`4cvJgic;a!pbEIGXf+I2;dkuK}N}S#wSzIxPEYtj1y{_BcFK>ZPo9<F3P-2>30kRyg92s}{Posva1LH0o2>UpMnN&7TG7(8~I<k%$$W(%sa8sB>W1hc?JM<d)6N4<rg&@Cb8y4OxOE!3!F3KTXpuXY9>-9cMS&|wk+`Mt~eKW!}4f0b=<<gbpn6P;42aci?vKWG++TJJ|-kNaa{xLzPDb+c1#-qo+8QDrIV<#+MGY;!hAJh;zI6#$F*WxKZvYKR#Rho`bH;Bm>q?;*g_38OzCA5OLI#)uI+p$e4yt03X<OywO-i2R|E3Gnxs{<0;mC2wN{)F}eR^Hyp1wKH9<iyH_34q}U$W<0G|8C^#9CgPiuk$7!2`Ahe*GiUrWCM=`f&&|2+oL^!(sLc`DYLR?G)r5hdb#L5GQ4ai)DlbQwArNZQ#z2roUJ*64?9vPq!#!R%!&7t=0{uk(VQo8USwi*oRDE=j0?Yh;FQ_ew2TpT*tHJ!a<ORaU+BE$Ugefsa67{}q{=Fu8G+H#QnS6z;Urw0E@-fR@DW$a60VTAB;d9aPk+}$9CMb@Epa1>T?)W;(u3&kqt3=U7I|6VFJbDrn>$4!{|qg26%F!u*!y1p>fev^Ffm^(?*i)`0KgHXNc?MWfJ&>xgT?4TCl7~zsuajrZ7=<GGEJ=L2U4b;tsQma4H^lR;(IY12z!zPdT+PCqK)9{r<DUtL1-EpIE2_ll;w^)XI?ef5xSv1w<$N%z&A9|thifar=`0|a^afOLnJEuuiJPPR0bi$hBW!n2y)LOo4s>Z7I8;786!@ZI=K@HvFp1^p_$4WxR?0^y^Of6xFt6ECPgjq^AjRPfoo^`S^&k2(imm@371n*KR^IYj><m|kWp^ARW4)?6?%DSxQT8z{07y$D@6zC1qbJk2IgmjRyT#^hw?{4c+bDEIyg3{>!nfKU6O<n+VHTd(=diFOIvi_EUO=7lD=WW07dEDQzx$`!Y|Ks|Cf;QGb1@JgQ43XGPss7mIph2+>}O%VYgGLada$d+#;W>V!rFt2z(T26lHe<nsj9RgO*0pO%datE^Vngl{^qXGze%d$0Cfn0T-;=Uqcl~WCnK1<PJ_aBhg*HV-exQvcnqT{K0sBok&F?O=&J*@OS$IXJZVp0mT^57b`TnYgL;Dsl5S2jIZc0FgxS*8Ypz*ht9dZO{RI)+IEmA8R!P9baJ=wJ=;d)pE=|v7ag0f@F}ZgmUkn>X{7)W3Cbi|ZK~H&-%7sw5^W9U1JUKEMJ~E6`5J((hQf0D(K8S7qcF;F?YjNj4W56?f{Uxo(MxDgQfDuZPLQc(&b<bJTs(>=rtt@yR>G<eC?KxiA5-sOecOpQb??zaecxV>c4jy?0VNRB<t=N$;20E<0HkJE0s=a#UNhkH;p$|Jq|c=UzQfgvNoj$eGqAutI>Z(v<3OzU>((Y<!X6oa2JvR|L(RF-5VKpJEiQS;&c}y|u-kyIRV}TNBlEpF4<3u$c##DWxWc7xtndFbuBInqI_kC3j}S10mq7V-<Qz9#^i7rJbie%i9OKwKmyndnQ$OdHD6&joxq;1Bp>d%z!(<y{hgg3;$2eABd&i7{&=YDJAUFW~J(7?|BXosvzz5DvyceOGSYMpZGhEKsICMw7W7R5Ezr5!5$j&N?NfWQRu9v8bP^t{4)z-7~J<J`YAn7W)nu%-G+XJ~&%Z~Hi)dNb@@vsJi*wYJXq#P~JS*@_M9{lvOODiyxbiwwlp=g>s<3NMEgJu31W-Q%1SWpS0oDx;2NvGl5HnWAp3H?S;+gwSw2WHY0OD^(}+d?sFlvrh3n!~RKBvmn7c%T0>sE7hLrHcl&T#@HXH-z26jFL$-0Ymi$(+8uVgIJhR!sb5?HxR)xm;d|=D;JS%AMB(s)D!gW^=|Nveg`M>jqH4yY+N`QRlVw@Goe2*Vug<HU7P~qfx4*qy2KKMK?K#7s}t3vHv8i2S@_HJ7+H3N(Z+H{$E#X)+OQ|+5X^4E$7jq4C;Q$J=PIBs7hMzz%^v>5JOQG@N8*s>-q;8_jzRH6?-k`PK9&>(zyz3`qeEd0BjgFjC~Z1;9yXkIniyGy1k}j&u;Q{f$G|^35_*vX`rC{qaSI3WV?Me6UihY&zh`0HFEV%m5%<p=U<#%@lUYs%eh1~;7l{xUnw7C+0F@RcNm%5Wk5CxA=CN#c=8DKt_VJ5NA%Delszt3tFy&d}+}M93-t+ILh_;j5ugbGRS!^IK`TiW13Ai37=Ny`xg{B9Ke%vh7`@h(&B{OT@SvM9v&q5hgnxu5sUl~*~8K6*CW@Ck?V>KYHbZQ6QXJwwg-G_+&uwBJuBWJ}hc|y`X)6)(KvmmKuM~-!&JxdXx;f7tppRM0hODgUMqR*|oA;FF8ds}M9-g9T<R#WhBd*_>mmAM<pCG(-Bt2{uIH=2f=0N^-pt<;ebkSwoRdf6s}bH2sY(c<5?eL0tme}yrYtUN~iXN6RcL}peA+AFP|)oG#DovfPMk}DqMx9kf+V>ABaSg0RZC5scNZ5osK|34uLY;jFaASVNawpoc$CybN`?!(7~u4yD!L;9F^ed(D|9Int8NM0j+h6nDpF%Vi+Jihr|)!4dy1%acRX(UthC%R=Huh464DZN>Of9r6RsKo3NC~FEvi_g`yDPBMEH}aH%j;Oh^h+Bi65`VU=lw$>vm!|9wJzf$bjBVqfs22Gfap>oIY*+lL9p%;S#s+MW%=>F-Q_gB=7WTcW0~oM#t}0D7OukkTi_Bp{LvaqP)+4pDC=Zg5rw&(g7J)Z{BBYc403Kwl3dd##7>1i)E>7O_oxfTNAQ|(LKVgbjSF;2EUwCZ$Ed8&Wdl)%3sN}yT$<ju3A=V={f=PXi0Cmm{q=7a}*$(BH6L+sG^<U;$lYN27`!q4Xt%lh-#mJ!<m`$KdS}Nt|1repzSoZqKhNjNCqkj!Q3_XA`)uAv(V)T9J=R*Npd&=NYYvTB}v(uF(oefu>%4o@2j&oRW#eSxv(DQ)p{!{L1obj<x4DR_EfobU&Vg5>tAmtA~VaIWKvMg}ynM}`+M}(rN*@yvIDHtszF6Y`uCD|a@P8?{<Nr~|`5YR~QekoM!q~MQ~{J?~?ib$v4`yp6f;0TsQGEZRLLW3{#2xrOG=bXLIz`4<`*LC?_f^--2_iNM0HyAb3u!zEj?iYO{M524CIz6R%Rp5O!r5h4(7WaT|NBUl@h^Fi&ZC?WnpBFSFHhadt329w$E(hu3T+k1^4$#Pmn#J-StjzgySuLR%B8{2yzUSiFjbP+}9+zHNT676o^<!}V%(-J;)Kn*;<ZuBlyWop{lT2L=s#iKoFk>1p6$GOJ^FZP*EE-RgVwafQt2XI8G*s@w!hu9-;bEGMXzf4R2kWMX+XxHy=}S9~W^qLHuPYZ2@o)ShPu>Ta&kZ0Q8tKPL(1Ls8vuiLWwa`Y<ZolcVyNr}bq5;&jtt{#oI!|Vs|7n{hzatJjvLapjdcf`4Wuw&nsT_;Wc=Uv#z0qhvl)R?+U4EL>j@@y#a1IiHlml%}$ONji5$&U%V&9%AUi%x=DBB4*5R-)kTiJ4KcHeeysWzEa-ia6=EcB|6f{$FG`rgmvEAUZ_r`jW^x))fB^t=+aad0{<UYu2zG0rB?4Dw&6A0T075gcBSg^^LLlPTbqn`k+4>)}K>`SZt!8x`$n$Ax+OUC{Wv+51j*<#I7}D^gv)9?Cv{sJC3XwwU@OO2dKSn+tMQS7APcO;o!;&05aZ^@MTNu?pxQF@Ale-*8X7+4XtmWE>kr?>$hzA*^(@oT`jHH>I0Z9}FXcx57uUNu|-|no)FTc^Cd@^saWGmZp(^rTVD0m}4QI7*Rd~M5u8|R+7fU@G0>88|dKt```v5on_hVY1FkMYuqMsitiC@u0|%McEmu_-w(##;dN$zxN^-&4cAc;VZQCA@L`%TDk_#vrh56(k{NP*K&ODg4JJp+g8Wb03Ru0#q=2Tmm7e822?&6&Hj`jx+8ZD#QJv13n{ZuEFig~S50}lg(vp|&p4GRtZbfo&9LfE#5a@y?z4(5@;MQyoX@~%Es*i}RHaAv>WW;P}a^9rb>H(2cLb28vv$eQF=ZgOo@<|4m-h3klrx0O{<w0R@(g2C*P6GKDU<+1b1p>A%_#6fO$gd*fuK46t6xks&&2jgznv%v3!`TMEn7T_8J6*hCssPJ1Un%Y!@)v3E`i056I9TvOTudAqpdsMhxG{cSLI$Zob!B`t{9`}_XvEnwqemoMEFASuF<_!QY^$YzER6~FdT8LuIs!3TS;ER$s1F4Sg2`BfFDhplC*Jn579l0Ff*O*Qmcu+<CvGv<d&}x9J2n#~1+??6w#_=!=Z-}ZH`K7s{e=Q%?|e4^HEe}YV>bRZvJyB7pSGfaf<NZxqM#0yY;n~n=$hd+cgwH#6kWrhA%dC?G^e{jZ74gvv~&r@Qa96@bwEk&U(P;0AW%0>H>YfpS}I!rVfR2l(I7}CfFDM@t&YV*t5}|KL(%G@z0iccP!n$Y293*PV`w2gp5GOqkx>I}d+is{4Z*@BpGv3-d54E>g2XxOi$I&56Y{<&!(s?j%-5^TNtTbHXPb<KIZsZ`>R-04bPi^SU>(O_jhN%uUeugBZ>V1h!9od<O8w2z9@5BEo3t9=!4z)20=HNZ3be6Xr9lGQ55nZD;Gf+A%-v&Wpwy7)5CLivJlG^%dl&8>NE4CP79**i#IPb+pkEjnihomOf958#kmTT^7~t9_k!g`DQy@=`+jb!|9I?VntNS2pC$k@-ojH}ABjSIAK=$kR!dZe{O!GrgzyxcFx*ZNc!!wo~q2|aWA{Cyd$U%0peJ^;CbGMvf6YJ2GF^I{S%bZ}7J?~9j7fR@2GQ6ZJaNZ@uGl)XhHQ;#0-;QBI1E8)uv5AZp6qd=SrV#IGpv>p!q`fve<=>q@o*&1@1*;`HD|Zlv1BZ}%qeZ{>6gRbaZi*(WZ;~gDwdEAAp}zgG+e-lwkPoum2`;1%@}qX0EvfoSXC91^g0N>y$ezd7lO&ERl;O}?s-&9k8mH0O;S#mP;CX9@8}k0>x!EKbG8rn!Iv!L5@{EAy{C=!41$REWK%iVF<3`^MCuy?#U8{5;mikmj-YYJ1#7)F|aqgH0?%+>I4z_Yd3Kb!lx&?go%)4$paWR191<BUCT5f1<{`^Src;MCBra@eG`@l_!Sfli+1S%_q;#*@^{0-7Z$O8Jdf(^+}&3g00vByC<GSi(v|N87s2{U?J({x}f$?-m*4aS9sWXY?xlpxo(dDXx!M#L*-`s#ceH9(cgjev|XH5FW!PH}QI2;d}uRY|{thjRdXYtV^(k)#SxR%c+DQ3cl6(sd|Qk414u^%ttEjO6MaX3PoA+>(#*!8f-TB}l$OCghUX3(GWv#oKmr%vyb581Wu1cwg<qo>+bV_|z_{_ZM0dUQEG!@Ur}vlEjNB)1TC_bJ*>fDGd>CCG_+f?oU0+kiHtlRbo1?MA$fIhYk%BLqtw%z<u~~MQEa+p)cxT%(;Q%IYm{5tu*y8uAKE2RP6eMadH^1!|y8Ap5Kbsp+R9l3>O?5nMdG#z{Vx<W&5(}G7~dfoFf%+$&*=qkikzr+1%F*>@vA+=6%u~9x6}EKk4=T*g*)#*dxeuIsS?RsRW+BlL<z6-Kd$2#xo9pbLZF=qh@g$$D&O9x)xSr5idsI7$3l4C>P!B@~zQ0V<U%~XlArla#CRd;qpDu!Gl5mU0cJD`|<=U)M!^(92B!6lKl$l4`-;>mbbHy-Z-)JB2bWqvn{}ph_O*QGu5K`?cBhJ;jj3<!-MP8Q>IGTp^_h5F&#l;1#+t@)KJi#-$x|2k=B6{9)y!7n21Fbxu1n6QPq=x5(t#(O<A;6<I0*79PCh9^sLi*!!N!TIRxw0PmTZ+V!ag#?B%4wNJBu|qKp}i@M19=WUS|(*?OkQXA1+TF(?uMC0gd|G{uBm=s39=&~ZryG%bOun&B`2o!T&*dKY3+NyKn&h)J6+jK-0M-FTZ7^JdN<sL*{xamgfbR!XqM#Dqv&H+F(3{{Ut}->@Udg;+wuiARE%Bq94~Z+!|_S_g1w_JmiB_TaSk4VIxr;<9QVUj7;j*)UsYoiV*(@h6Le=5KbBI7Dax=Y^uzbyOqq><cIteK!`iB|CjS(v57|R8?sZUd=M$Un28+pf>+xloc`RkG*5A@=$!pPs{DF7^29T8^-{W!U-j~Pf(OBglE;Ux9$ZI*d^vs^y!!#|KQ|~BN-xy7PGhCOVvf#bB6`3-kgBu*@egwM|@e*uWeR$?fTic>V!dy;Kn0HkFoq&M#z{Jhp+T@eKTa#hd4zFfRa$_lfDET(nkndiv76@_UfPw&|yYhm+`X`aGkWE+8`wvuVigdsV<bGd!-j%i2)4GRAJ|vT=jv=bc9@KF4}5Q$yK0-4x<NwnLe&tFpia{Nl-UFgvD#(NWxtUn3<a>JCO@?X`$>l{d6Z_ODI*fBlK3w@LeV*KWut2$OT>=E@FYZwSAj)tbwN_Y@;{T&ud*qS$aVaq(Y!0P<{aCnyB!MP8LdoQA!h(HA#c9D&dO)xFrjuJ1gB1UpAQWsJ*ReHkkQOW2|~xOfcDrgNeqBpRQ-I53G@VO6W-tKV~%3NT!eA1{Kr<lt+O0zpM(%lo>(HyKV~|aGLj^fWr=^%tC5M8C!Qt3ZldF0md;ArrlVHSlTDVk|7-upsj?yiE4p9YLpqu%qz6OsHEUdZ&3oqZ$wCXuZwXhyP6-d3$fR_vt~Y>#4}CbESL6~yVwB~WHPkMnTB$M^j|wNAV~&Qrpj5fQW{M74l+BPU?0&apZX8#%x%`UBbEKMVw{);M2L$waiuvdZ4cs_?kW81R=k}`TRuk2g@_tY7#;w%loQGHtbE!o-SmU=YAUl-9(aF-GkB;C_1HU{;%;EnvpY+j=HW@PiJDPe60xNEg;h2Mn6Lz(1Dke~Av0+4p?ii_B`p5p|AvUsa~{z0C#YvEZ{Rtb%z{{*#wBsk+_>MPaA49!b(Q0ijLn?OJwWV11cH3`!DmG=c*esOQ}pOAb1vt?cSuKewjqNNu8_nq9gOO=xAtt1a0Xw$fC*^uUr^8FWZbJq6sg!7Jyoj!op}avlvuNLqCRMHuE|;Liszl|MnOAH(jZ#GsqXfksYBKTAaBkJ{0p7O!a1$uvk>H>n4o{mU~_5Av}m@T&3#)nv3Ob+?%dCgh?$7beggCWHXAk`AQ9*tz?a2$%%m!i)GI}>!C8ODiu;f}W4@11@^)zU&rf~t7o%K;)CjVHoakRGQ^V$z9&<*P6#OH`VBgVAPJkw9iZ@iu3Ar2^Bo)Q!oI4R%YZhCl)iU|;K|<B1^(|@nRbby@QCD@M_4fvg4crQ<HyYY_m|VMl6(36gS!&k`oK1A!Dykb~Zw0DPIXQcyXfrhVG6Wrn#Sza_i%^%~Kl#4H|6U^<#6fX|;Q8Ph2GqeUf;;AhwOFEc>CvEuQOmB~E0MVbqMj)R!PktgYx5P$G1G8O6cw%@<|<P=P+>Qg%bj`mWlD-m`^^h<vCx|$CjtCBZe)WqQ_YwgO8Ym{PdUIRFoaCw>zSGo>y^^z57o5v(@t$ZsD}QBYMFoeh`oSJ%nUc)>`UfRqf&bX{e#ry&|q+sAeNZ|d;Ibj-m0`!&>)7Ki_64{QuW5E6w23fRh5<>XGGAfD@hV|vs}OUjTzE8N+de?c|vfFMe3eNMX3xAb4(#EKqIIKB2ITGO-^<MKw=ohB2sMLjFLHLJOKq1Kb$O%ss`~ee6x}Zo;de~tnaEo`e^FO7IFc$m=*f-l&mr#t{4;_PCNzb`{xbBf-jNPMeC6shX;-2P$WIs6Ken-kA0qw!WIBkD!4o<V!i&4&?=xo<ETI5re5s<pNdKrKnFAt@<CVS9Bd>>Co#I632ACHaq|p0{1~HbM&ZtJDpo8|5agl34VDFE!7UK+1I`=8kN1(bT4>75%dcU*UfT^GfUe@P(wLb%k@rl!{SgQm$y;cY_*h)_Xe{e)PlwDl1u`0wMHgG<(!)Df9Q&NRM!9;(E_pVG=AB{q1sO4ttsHTROJ6yT-AyGt3vzrbR!t@|7UJu2#&{htybz3ON|axuwR!?wY1RiECotSG8Lyj_Y-0Q7!x$-S*o7$fGttg0GwibfBvi4k@8ULT#e(8TgQ+laW9m0_PV%Ec<Ebg_=8~W=bMcH137a`aNy#V^TNU-C>PtS#HiISPF~nZ3c@jqnbwHfU)7?>CHDoAIfRU9d(2HfMlJxSwa$%u*9>u%<x#MrL)m8-AnFw!Sc8fH;?I(7*FcuQ1I0blm3ruMXAUEvJAgu7ZF-nztT{o;!B4CuwnMPI=r-yInjl`42eYk`TXC_D;eV~;_+V=~E>Dc~V2>Vlk?|`?2qYf9fbm24Q^iM@{A)SjKD<wRhcpCxtbRuZ_O(Q!ubOgrwM$X7U6Z$&*3NEx;?^rY5gcfb$B9K@EZJ<3omGskP@TkP^JTA^nOfvmWE?^4}Ch5FcIO0@*I8)_tw6eyr9A-(Io#r_5O2i+wx7oCu?r?C>K?$C`G$IMS)6y0$+_1saLDRwl#7upXMtb%bLkuOo;<d4e<&A<6D~&k`?%g2C1MT(uffp<?HX&-})5(3LS?J&31RB^=*c=${?M}0Zwe{D45(iR}XFDGRtbd$c5R4+RPm}d#O62^EbL+@$rxL~Xn;p`{XTsx<SYKy;1y&?>m$`LsZWnr>{5Z4BpwN025!<w#RZZls*D5n9J@90fpvM6tDn<E$Ueen@RI50m*r7fOo|{k<ndR90^U)xiZf{hH*5@=wP#Jf(={>UfYJebZcOY#rVy9rYQ0P8U&bK@fC1hGS@A+VaMXGyW#YFiK<BKb?JG?Sn2MBzkr~F4RfJI93#jm82cNvLNle3&g3%2TS!F@Q&Y)#ZVyniN`c+#`hAocos_SF2KtA|R-kuU+km+S3QVBNR+hKX7_2o@v+Lg2-N8G!-zO6p_U?soA7p{qbWJPz&yjO27u-yRz}apnc(ac3TqYAcbLbu1g!@urhIVF<;pAQzmeb!HqJ;?DF*@tlu3rZlNR!le^cQ{$#Jz;I1G<aX^thZBVbzO-7bBu2-0jZ@~_W|z*s8$K+<JHj4pbQeLvu#ViDSfolU#o&?w2bgNh3d02$wbPYz-ypM6Dry3Z-{JahV$YbdjRiHL*Xn%~>9UU$Z|~pPNgB6f%UJG8J5bBKvq@h7u8<?yc;Hnfn#iVK;VG(gyQ0W@*l#f(8>)&4Hta@g{Y8i!enF9Pc3COr5TH2(oZsYNqHwiX&L#^vQku!adO!#n*SA#crok(!Rx>5&fGku<1wTmKDqi2^HmvGjBpMzwm`1WSv#l8+b0>m(csL2=^@sVEX$CuG1zI5R{F|Y%z2>2;0;NV3jgio<KhcX*ja`6rMdkUiqAFYtkY{^@CMdvV=bP_jzuOTP^LnsG{>tDKW?wwe0<Qs>al1hm1;(WeiK44gTW*txky6?)&J`ZUap;FpN?Enky@69uY6nIvxJ^g);lGXSmKL^ZW0LVEQb&TWhV{0hS(1eR3X~OM_hJ)#y-Z2ahkqR&8J_W08)1`TFg2(EhGK$Kn`zCj8OhihT}q91t5!J8Na1u-8*;0x?CfSE4SiYZEx`9xfd18RNy&W5Zw)O<EOb^GG2CEy3PAelr)GLw2^rmbo?&&mYe=buKu%LIZjkI4*N~tczy0GuO$Ns7_0lz2KZDKP?kb_vC>b$$RizW%b*6K08L%sp;J3A*B!t-8YWT_3W)c-7W5&7}tmiOdhn1n^09irr^D3mgv#o)nMK4oT>8oUs4j2ZjA!zUN6^{_9+7UHDdFeNla^!&!gLZpR`Ob|`6Fl5SZjY>7Tf}AQRNyv<5hwRu8JWzm!i_B<EzQ|$)84I5Y6&At(m=@I9p>pFZtvt8MF<7#9*7i5ojbB+xqx_*4#*AQ=Eb;p(2=7kF7J>Rd05zg@-4kxTN2&b*N+W5)i~>f3hH2ZUeA{hg+IpSRiHgomd5WHVKYTg)Mw@GD1|s?i2a%4IMuT2NgY785Gp3xO>oz-D5o)o&poB>fBbyKX^d^Uau<zxzw5a3pHZz7E^N7Gu{wr*+tS$0GHFb4jKc#eb1E^I+&*eIBFUDsZ`wQdz0ViYq-GEtvojP#pEd4>lh#3L1jnVZ)1Qr(_@smE5`>E3deii2m)Zg2^5Q(71(PSxg_4iW#Mt8_VyFQqjaKj4-@O@&w7(H;yqkyNSpom9fvrB)bWO=()bDUGw0uEC<nGF14t;@8<6rK~#`VtPZ=2J;S2Qug^E&4Mu637C(Z9=-oxQknvnK*Y2@64jVK)S_ttB_T_%!J1y!NA&a45bVrvSI9?gy#sIr63DIOR?Kj5IIEE;ZA{zLRWad``cET}O@__0}5`_Mvp}+@J_+2W$xO%LMJ!9L#m^3t?B`lo9VkF?)*6yz?D(Pca&R@tM2Zf5z{!$!mrLNZ%XQeR?pW@O>`6iO8%v7NQT0h{cWOwAX4YpFd!-9JG<HXW3~APRrOT$-uj!;1Jw-sS*u2P1tF%f#JheO2$=76{~FIh#t@HN3Q@2t)tmZiE;z!7;R{ZF3eN99J8hgIv1lO<|DSk#mtu&cqxQX4DZxvk;~W@>Z7l16++ZIUj8^2WrxlaN3IN))5F-bthEK~lm^+;Z%5vIs*}iofmWBD8dEF|B3$i8Ra32iN<CYvT3Cz8GrMrVV49R9eYUJ#%C!jEgEZliOGw#3@<){VD<t)nEv1zhw}#Xp2T&d~mll8e;}4t{R#7r+gEox{t`N^c8otE5>A-RQa@*C2l}B_|@RG<5DRqt`#Rz0SLq=1xT*VwJn>Sapuq$g!?2Q=}=}`Wv)T43`E+^+@WBiX$c$c$_kr*v`ISd8y2i2lw)sZ2&^CfBBor=j(4K^?CX+>-LW=Dzz`eU27M+hhqt3X-B_InIJMtuStGLyJBEDmVK${6hJ<?<;AaMaqr2&fg_3SX%B%zy;dGhv{=X4w3OFpIzVdTnU5-!9o?$fv^MtZChfZ)LopLP|xNGd!7J%zn1op6-5z>06xuZebLt4%{P};LrW=3hua%8yBB0WU{M=!qB=C=6NPrD7_q|p=4mGMb$zYU2pDb6;a4pf6HV#`@$sTQYGo)JlR9RtjY3+S7_5x7Z|H>WGYmv9{zk*zEHu0>?lORy8iKa#MOih%##o`-7~?$raRvCt8`#mY7Fft!Yu|_@{B{&70R7QL2UE=KQF<pje56D-4CKFPkx%zuR?DXmo`>9L9&BnY1C1m;?OO#G<VvGxO8AuyQ>lnis-um88b*qQuV;68U9azdK?wCO$wEZ(GCDY6Zm<D1az!wFDEo@rLAY8|BlRxozIgA<uC35XWBQl&rpi~W>q*@2rd7sUBcT-O;&CXY6(K=HRVjIcnU3ouFSUqK@^w3k`LzgE_NfyL&Vy7J8nJ%Y9PaUuPnxwW*~N3lsh5QSG6w^8gAU?(Pm5pc=_iD7(H|huDXCz_}f;nSga-X5I?c+=v*r0H$u0UNxWEnGAe=ng*~O9GAw<)Gs2v%69BCeYP=GTJfyg*XX5!P7Fp%o>bPS}9o|SV0uoD9aXL@_W+IHP<x0hXz(r8Si{Osw1sdstjLN4l8wuBXtfhrT>@Ci#Ih29BFvul*;V;dS(ky;!;np2cJRQTqd(UsTr3Df`D+W1&VS-#}L!+2>W6O-UqUb__E2f@9TEIUJO9~hCb#5@?FX;i74-xa7|AF(};clm@L;&}1NLyZ*pLCYzw_o0|YELcq3%OB$-k?fD8O^)TTNRurO@VH{)``e`a)$b#36Z)l?R#ctkt?eYwTF#Z&DZ)Yu<id~iP}MzF3i3kCrKXnl&_L1wd6)$e_4!HYkP1G?@~aZ0F1tYv~E5J;WHXjXFU4V57#w~$)4f`=*Zd+JfKuT#PfmM{b<W#;|S1Z8Fg~<N%6eaD?R<C?%^my${V3VPv5*`W@1#I+?r_@uTl2wM(_)3b*~d|yia@k-)pC*pi3dYd|SMW{5GPn)rgpPdD<)QbYaqP?kI21lW~cyY!jXt1f#%*(6AGJVpb0J=z*4AwJVPU6u&f-F+^k*_u~JxrcExz1HFuyMNK;DRgTg<XEy@F986p|#7ZNNnwXsR+2B!+;DVlwd;?~s_j#yi@$4bv*$|dwA?@F*8iy7MOEOCtftY4<8i1>*umn?*uu|AX!FYD4)2to3Mr0;6v;xzhe<P{ymq}g$Vqk^1Vy7DA%zHNkCyY=qnH5d0BW&ajRyjsL6|j`Rw3#o;C2+1C<!Y3+B)B<-3FJm4yorr8hH-h+(Rx6F>p2e6J^0+!u`-A_{6_hhyH<Q#yVB(MLx4*L8I|DTqYkXBs0_ht><Jp)gmbs?(e4%!pFiSXuZsw*NxQ2}+uchescgP!W8;QV!R@ZgYHd{SdB)IW#hzJpVNQRn%3T%}TdtM5LKcSPnOc*Mb4!wCj_WOGG1w7`%b2b=kHDsavv7+V_@AG{RrXxpkAGa1-Vm=<pxc7exmTv(Orz!Hnoev2p1!Pv6BanIvr<q_z@f)@<XnI}T1~ahLzJ>?Rjl7X7mRv~MrT}$j&@&Flw;rnE<%{k8Vq+QDY3Cn1i*?V*a~);F{m<&dTW3Q2)}P=b+Oyn+s{8DqAoz`Mw0xn>ZuEd7*euT{2~CPJrQOfi1K-0*Oc9P?6#GJx<FGds^6pzj}Zb&jp})7iO|PeAf2S^wRR9-9yAgx=jN9^0|}Dr<WJ?b>snMOFzAAQA&7`XKvsQjnIN0dMUJ$I+pY_sI1W-fP_V$BlS1y?FMF$WYN0D7GUj6p$I$Z2c1HpeAii?G(F{!)??fAPP2)X>E-t=1szOSuZvxxE13BZhjnss-sPFQFn!ebQQI(YykTIaw*}lL<P$cm+BS8d@BT<I_fM@zY&JQa|zNP{u(=$h4!20<b>uHr^QK$BJSPJ*zZixX@C87}<&KASh-?_ik4(=F43eEw))In@GJ^zX&n48rV5O_D>FC593X1iZ#0M4&dyYq&?W)hnYrJ3O{Dd#ZZXh)rbBYG|3Z(*XMqc4fP04_sXKt(a6QVqujT7Yg~Ru20f^-4x+fvKgTV_=*N^{?YAGv~x*M!#|h#(b54to~=Ti%wO_x+}G`IeL8dEk_7@?pAX@n*0hF->z_H(RFva5b*K$BQyFQo~Tf4mbjm-{O}jia|>?%V5PjOCmY~4GQ~Uq$r?z2d$kjmN&9PH^g!UCWHVd@j1Rn-4*Oh<OiYWNEFHOZlvGBRfwgk1ZHEcDWJxw;ztmCZ`p0qglEP2B42jQlyOp3*U9-4qJckGTtvF{U9$p4cE>g2O?$emoY|2YmKxqCb!Y)d*B7SPyH$n!4_po%XI~LapKY`qOt^vL*5Wyw%Vj0}|(fLURp|Rd#B`Uh+JQnSHG`ZVMF|f*g*&Rl!JYl>;P4NqJK|T`~aAKWZYwwlfNtw>g4<;AB+C!?#y|Vt&FW?O9R!-d34j16qgR*a47qH&mBO@p70fJJiCh^5?@5Q+l2lEH{;_ZypImR069DNy=p$;k4_)#eVao`bcM^Mu28#@f?_zY@Hkk$Qp?wYTI4Pux6i+raIJ(}crTxs)Go(o;1nFU^|6r~F~L&LaD;uL*wut-_+#I@6dZfV&^rkVoGVDd4jh6)6PgpG2{O2fnYpUd>>iu26@@&uwDftZFzB&zs7L!sMKtIGI~8FSdSC_a?|Tow_=#o$0>=cWf^4mU)FT6QG%O{9fdY3$k0=w?h9DL)pm*xKh5?qd#CZ^Bu%vxT|6^g@4z-tv^A@1FNh)!I?2mL7-_(YEOMAVFEDX_ZMJ#}gZCC1pl8^%?9agTCf*C@ZC~&wMsCm|`<ANYA(#jOG%oc2Y6Bz^W!o7fgVieIvk4nh{>Jm&~sqGn6CW5u=;O00{)Cyc)}d`o)XDm-k^muPC(78(X131KAGY$afWTn$;SxrYq3lYn6cE%-0d3p~gslJ?|PD2>@k?;AH-W!s>1g=(y<}VA`<j!Y{ax^8_}!no(%=2XjSnl0z=Xx`9K=x3M-0H4jdKD!~(N`-MjK9@`_&`K}G-g4~;-<sYJc%pwcFjecYZ`0N;xV}aM&7M4p>-FvjW*K}2{xc>&CY!5v#6FWokoEt+$KZXVDYM5{1`2N6TpE)AVh>}bf*5i|~<;@HLLZXIGR)rk^&{-RLlfPDs-)b`M#Z&$X6?JbnR7Iw|^#En6s!k;yh~85i_uZ4VKpPvr|B|p+zP;`uVR}KAr{N?OL_TkRZwk!*^9xui1mQHR*Lh>9^FkhTI<1~UUxt$Z|6EIuW<n-Ruh%G<qi<T)mTr1?BUeARwJAA5v_9V*YfPR|PM(@u;CBfIU44cvTM|#$4dyR&Jo1(Pso0T4_G`l$HrnERVrc_JI}52N;=*QQTBKGS>@+zerxYLqTZ#>@&M}5dryu40(>ox<(5dfx9vZJdO(8&z{pJ>?Q-~j<3B#?2!81O0&$(X>@RXJ%yyPb;-Yz6N&4Udm6Ck7Esm9_YuS2R~gfIp{oQ!ziSj2V5?_p6MgULLgMBAsnYWO!@|J~PKd6suDYS|OUyGre%GpeQC<ziUJln-uu3HNicOIDlj22*aI0ZeRj;0iVAh~;{_`I>+fR@yhBsB-d|Yamp@`=&#ZBx@M8+OsO)Ku3nP3)>(5zrxv>oC6l`_>V0WxPx1uJ<>mPCq^f@nUM&Bg%*SWyLTE6NhF99<~EI+04%ohqL%M2m{|CO)1k@-0x^f5tx-|5)ap^h`)j9PX;LDbO6Ms!haw;BY1BS}OMKr=5U_lip1lS|IiM~14iIG0L%pRhmmUDZE5_vJ#-M@Nt~^TjjRL}t{9B$93^h>*fgOK8=7GS#a*|L0QuU>ADli^zzzY6zDvdz11c$R4knP5{8s~90h1Wa=OVx_p8ZjFt=mafotEY_QR81YS+H-B;io9H<_GJpS2Taf%{7*sq#8kDJ(woksaS%bw$;c|>RSX-lIro5OHRsj)IBbY>6I-;2>`bC+hcDFlK7G<S36_-R(0P%g(M6Fg11d5ALHDhGyk-Er#=7~0v=0&c9uid*#7XU%L7bGDuQOz;n*V6c9Yz(CnTK>MlM?YskTJ^i!?X^Z#cX+K3|g(Bz?(N!Sl?ME(4Dh`iiiQ<LKya;q6tN3&QsLDk<xtIXK~uk{Vu1P2B9EB9K?sgAZg-AY3y*CLa5L7eMQ17t)PwD_NQnDOiUL71B|pw-JQm1Y2Q@!P0GOpqC}4j^1_Qx%g~PG!B)^d9A!++|J~A(5b`1BWxfMIIfcxVGVhD<fSk)iAx06*B9posGDTVrW^131a&O8m+ir6+xEgg1H&qni4D_p}vco29fPq#`RT46bh*LoZi?h>xwk0J3fL8M>srBKEiD+{5r~o}wu2B6b1qv1vpbjJ((?4{CsOFpmd4~?};_jW%A?II60U&915XR$$^)AeSX8c8oz*9r56t@rplp^w8BSeXWe?j>eBiH{pyQ`a})raNv&F8cxvH^u}XFgoid>mgY6Ex}itJ=*Ea2M}1jwU2hjBtIXqtI2<Jou@o03xobYU_fH5=yV3J0qlUo%f`k4-QN~SW`_=w`-G>H=BO~UeuGHqVw*YZ4OEjI4fM*EI@k4(c``twE@d32ENva9Dgvgae*7t&Ipub*|fkZ(puQ-?J692<y#dRg*)i+b>+XFWjE;~03o2NC#O|^#a~K@H1^+?ck@!Hb`vNs?8C(rghhI$Y{}B*yHN0gxK=$u39_aV1%v4vT~;=cySD};pI_?KOu%#K*AXpfm>=T9TNc{XjJX5C(?S_4PBI*r;)W}XgN~;Q4o6Y`ttx2%f4va>0KDp~{-!)pM3-rzy3ZC?Tp!SW^K`P0D#=2PJ1q7OX}i&!x(~~ear2RCBJMX#K@3^Olp7FcoC+jtu@`Dk92rY8ewFq-JbWC+pP;8ZhC<WB3{2xA9@>r>I{Sg7scb@OTqMBc1%wF!ip;9l;Pp8sIk7cEzlov9qSctqJ(UuDAqL1>cFM>8Wd0LFF^cIolsE5yaVTu_L)WEwy;T?oIbP&BOHW;7T|hYKl0yzHTfL5Qjl*>b5IChEuTZVlz>k7#6T+D1IfB_vWDa!1uw0&<*6|A5!J|@=ons_ev}=i<?E(EGT>G5n4|R9K^uP%Q7VaRt%=2B-COA*xhCEmf;03ColpBNnMTMa+#`5>&X=dXTdo`UvcjWMi6-^d|T>7$rsOIU}N*xMaR9x$X7d;2qVy66dRAu$^wP#cJe@GJ%Awlf$Czn>m-Zsy<hTQY95cRqQ+RE9zCrlAejB<q@L(kiRuH^TxhUdIQBpzM!{$_UwUI^jyV51ygM*JU1`N>^qSQM7t{<C($bx2-VXT*|^FHDX5zOWZCV-sC7(9^KbtEnO){{V&;xqwv1YGJi(hI?2BGB!h3e<A0B;~Wi+HCOwbv+QIQ!kgY&66!}0n!0yZby(%qcsI_?(Q-nV-Cjhr9<UA0uZ=i)U{}$&r}qYpt$*_&1jYJPxL8wLgRpGwE?^U6YH4$#I>WM$JQa@Be*p4ggMMh@*QunTje+hEa&o6iShEJ=@%yH=+j^;f+`-qkQ-_5&lURa>?<RY^sH!iPCsvfUCW6jQ|E6sUJ85@{Rg|aC54V)3Zdh0$R(1_Mw(8YgQep^$wCF2h=z@d@rP~J4<)*wE4~opViYY!bJ<X)6GGvW6(zTk)1?7KnV*}YBv_XgnkqV-^HMLheu)*)hY_a5sG7({;&j|Qi%=$QfyX)-`eJD1uq^k48$YSSVm>>pkyvd5eJw_$=@{o%Hxv~kC;#qH35853+L-h{21YhSbXAs*S6ZAzl7l0dfi1In?4d0J|2*#f#%o~ohYNDQwQZ7<jPThN8H-$?7nEr2n1f|$!WR>vI(9P3EkhuNpUVt<*uiqb<MTTd^6)+ZJGyEvr_*iGFIe(DMEd@+m>715f`~{ZMM}^uAUnH2GH2@p4R2sh%MkB}g=ply^9)LH^#V_DHV+TORD=yGFQZ?=sw_P^Q-iZih4-*0OFjKsT{-R#73+Y|z{jh*bzQpfDy(!WCubedN$1fFfMIr>r>A&d?<17sB8Lg}Oq*cnRo1ygyC#M3RsOhqb!iq62+L5Es{>sdFNcS1D5u23V)u%F8kVDv&c0{b)G#v?W-iMgHaO!G|rDs~j)F|98M$@wJRD3NC-}H4(D+wU}-FLx@qxyqx?Hid}wIu4ISD55)uYHO7<(Rw_K9P{Z96%$4B2@(vZBglxF>DiA#pMmy?A!fM>bdMmbjyQKqeczDWZ&yL30aUhj9Z8meY%?mH}TCGxjnSExxKtQMb;%@5Z@lbD-(2=H1V>j6@UKoz~f=FbQTfl<fXe}4`AST*zAYX(>ozU9Xv+go!W1!J!!k^hn;rAB3ewap`>_Y!46)5OWo0*v@$8GT9S>F-Ks8puq~W|?lDIgLlQ=`ful;=eEV|qFkDic_BQoqwFrTB4ru+3b1{Zr<e}xqTQ*wEgq`j#P8aM3Qt+3iov0MBP6#&lS%br?hy;$0G|>?}Pi4-1NhO2t8xf$@w4xW<8MK1f?@G~FuCz6F)$VHWKq(x3mrw#%k`RrvGq%V+R9J`rc8>(BU4Gh#+Lj4v*ZCc(uDG1vH-|D-^Y*X4CGdHia!R^ypx5J@*Sw{VsNJk_Q+^s^Y`=YaGlsijKiIoqg<@sPuV9wj_}6<-<S!P(%L}1xYe`eJW`nlqIkZa&<vyJ(?uR2d**=?-dxk;qLpgf%plaa2R+kGAw@ly<Q;NN8ShB6HOBq3f`;ldxC|4#Zc3kTM$#87lZ`EEr{|IIFwuJmI_?Yi^4&ts3zfp3y)&NaOA=QPkG$0p01vR#$Gu&sOO{rB?^5RkkJ^@C=ol^+^F6{Jg#Q~UDHY?#&48?}LKwdsp+(7zA*1AHyg2N-eVQ6^(Bx<j(;M8?&0(LQcpo5sVGQE=vqm9@PyiZ;*s&+g+!zdaIoQa&&K^uP_SX`S=Uau^|Oal#1gBcZp48-pZRLewj_awd^y(meN@On-ieQ5;usJTXOIw&#Zfv;_30}^{q2_Qw}&^kPl^=Og6&r!>@l5&$%OyfF85?^f>t?DdbXJEW5Rz$-v$Ur|rRpg45!;82MorDgz#(Fc?X70%L9hgRc#mIF~sZ-jnuk!SNnlTERU%a<<o<;9Sm#~`NKlgav6+Qan6W*ti-Y(4WhtLrxe>h;wK19$(b`J`1L^)?`mGifRG3+d=$LU<H>YpX-ZBhQ~2QaXMbzMK6M<vsA-uIVVHca^<pCs@d4-oAlS7szVjIIVodbp!HI9KETBYuU(2JjGZZg!OM`@Kpj!l>2o9{)s5t4oBbBxVJOtgHD^D(R=XK4Brfr&~cCC4}2mG~%1lO3GqjK;*5~Wf%s9<-%g?y0~uSKnS!)bkL#J6gB$cqN2~BSi0z<plo<rY-VOk?R(XI{}zQtr0#EHqm2$j>|;msG<R?mSnF1X<d+;trMmOtXHWP>)SCCQSe?2S!FnklNont1rfBg%xfqy3UB8mxvfl&|b$Q^EonpKi!ixva&<!wfAUG_pp|lM4_fMU0oKc5>gJ8gr14*K|1tSWGqFBXrLg;uEih&A#1Gql2-g2Wknc92lNwSRF>JPAK8VAXJ0Ld6?tHzrgl81WsCbuN#=Ej~c7I2{;+$Sn}vC#GfWJh&LpWMNtEc-3xdJI5IFzOuC$SCzaIYDy9lUDG+!Z>PXd!OZPDzAUaGd4pckr$1QGiVzT-130eOHqIz*hrtM;Ss50Sx1yk28)OIb7GjIP=8CEU?=Fm$wArYjLVh@TV}=rd<Pm8tSIRX;+MsTZcez<0LXiIO2h?nN$-wq3EDEDJWKb~%eAtWelRw2lMOx9E3H=w#Fg*RE1vx^5?0y8(?Q~iu`h3?FSkX11u27rP!~E@A_~-)j=t9T=?O(w;d&#zSqM;b$D&^?Ua*ZO0H7q1BV<EEi_<46Vqgx4_!_^^@4h%qL%RH7rKA=f0k8vf?g9W#KC()SA@`RQyKu#NOqa+~92^*9;Azo9-MI%BoN^Fi5Xq$H`?f7UBe3e7)Rhr)GQDt3ky<VxcnykzRC^4oDOxGW-o(J*ftW#2u}F~Bm>)`k%wWd$^eaFH-aH+5z_}>6lKX5(xF8n!eXCR!k02+z_}5on-hz>n`{G4aj-ToU1X5=IN#mvR-a!|aS{J;}NmUAM-4EIJ2pO-FXf`NLM11HtN20~)BIFR<E9^CWCDHP`OA1Oc=)eDv7Qv}D-_<NbyLs>uAdPEOwMjovA}bDlxQaSbo>d>}@-e!WAR>+xwqO@<U2X{)3l)9G1aOSOL5@+3wvb3>lg}&C>|Ml4hW=QHZBaPD6VLPB$}#L{0ay=e&Yb5(?2`o=kcQQO^>dED&v9^5UkoA6?Yw;4x~}2mUkg1W#4*>cyr`u@`)x9x{7)Tx&Co=ui;ZjU-0d2yM6d73$ng;n;X?~JRVZ3G!Z-o1i<TnpCsl45fbF!_)*3cFfQ9@EQ=|mbW_m@#7AzvJi02$4bQF49>N@oRdPN$y2aL`yDMWBG#Cf4q%p{3nT+5~nhF#rGF0F1O0+XAH5~p37aBD*dTdKS0@O;uGR%=tz|Dg_t^h3z9k@H{sc__B{oPIk=W~p8jy~-;uN+P)9Pot`kHNW#93iIvi`av~uEbJDQE_?LA+SP?TCly@JtkiL!?V_>=SXCuhM;E`;lQareb(y4zv~8>N+1t$tq;oKC?P=^M0MA!KG7N_p_XSCcjW&VTY7ryu<jI!sz=+noJKQpWPa=4iP+bK?&8bC@$Asc;gBq4VB1T4vf{q2*_g?(0TDgB#K{}t^rU;G{%(Da+cXPr`ddf48(2(jZo;6ko?6wF7oF&V*7+$?_Dsb8~Nm%qWBg_LR2a;d;xkmkO5K93-Z)@MVyML2zpGQ1Yy<|<%IG7pvdh6lHk_9JO?CL)uYU6GGF@W<qmWy3;#2bhN&A)Rn7DQ$`Zo%zZ(SkfAJw&SDz-^RvuMt2D(s}uomB$u7P~%PaTe83-*Nz89=#pc~$E}C1S87yNZCp24!2Lt~5d@O6+6`nv03)vQ4H^5(b8*SE0}m4{gY^sCV{d51%XL4CIE|+Q`r1JLCWpVVyl0hkod*-QTzue)JayV_R0=!pu!Zyc)t^PqG4V*Kl`DX!)bT%ZI=(t2Oec3dKhb~o<@#G)(!O+U>ibb~2^S9OZVoLn5(&<((mQ*TZ+7m%)KaQH+%Z=u0)v3K-rLGDH!4K$Z}>*jv-grFc_|Bv2H7b!{x|;@esP!v|G|8x03Rr*mQe^>2h?CH3h)TFl!^R6jqoD06d7@GGYD9nxPtq>-7ba}&)WpHnK<GRU)yW3ai^-Kc3RBO)c2lTWhj&8D`7@OtJC4y-A~t|o8+lxvGg})Zvv4$k3ntuX!^0ymLZ4*`eSQrw;OrSV!$a<RRYSz0t4yU=CJZevxiiLU#h%0R29LL&)5Ef7pwnmqmACW`opb4{6BJkqmsW$Fie`B$pexTg}B|jC6#)h7SzzX&C0_&Mg3Cw%l!&_8Kdt~sChqPud(iJN+gAu;veZrF}nW+auuZc{ct@2k0ECgp-ndxh=L(Wg}mFl+b$RFHkL$&`_+q?OKd+}Tp?v|^iXDvJR82f!#X#O7F!UW6p-cvN!zYK6g*wr3J0__U9KcxXMdE^6nsZ_5xRMXBkK2g)1Agpo8W1&E{u)SOB{oTllS>Os$FG0O8XtqH)*xZqE*}dv~w~tW2hJ?;f+IZl9~t3)YE?+TC2;`gU}h{P)3AUxVZh*G?P;zrmhMF{f1tI<D_J6KIb`V)~Nq6@q@o{ZvbQ!v)n9_y=<MHY$R=Z2ez|9q$os&JD(E<_2eAkUPt-@#nKe)y7V_;WE@>m%p`@YqBFVeeY-!PB7$sez@Rg8+AA{qfl<FlMr>f?VQM4<i-X~0XjbDtX%HA{yvo$>!R@>&Hp7uH(;G=JN`No{ch)amle-ZDsEj;Yw~M>12tjglBE6E9Yb_?qx=y;^a3-h1<-y|~Wk&jQh!~h8TA*2W9?BDyQKuW#M0U8ie>%gJBZvv}3XIngM3BlM;mkC^v_Yvd+JOI<QN6SZA}0-!G_pEMsL<)1;(8;SO>X&x$eptHYAa)q;|#(b_I6;G6qUK<VZ^;D3mOnvn3g(jp+pwZd42U#F%U)0vos;{EcsKr>lCpE_8~DA7ZX7=rSNIlOxzhxSEHnqcA@=O?Ptcqlw%Wnof-o61huSv>xSULQU-OF<Eds|94wszx^)~DK+tfC+SsrI8OH_b?GNd6Q&6!InTkNg?xtPfZzC<@W7R2i4gb3sNaPFN7DpmC?UWJhPk#x=Ay|09)%?Yr0a5{70ZIYikUt*i^Z86%9g<q|0Yg?z|3@i*sk6iQoGGcHq%xBTMI~##>OadxN-9DmYHWHH<birm)6qy0$UmsDu#fKa<-+;u$JQn%^GcClM3t7PbkXu*Jv2k1N~ne+Mr0+e2YSne(JdXNv{WLINF8msb754`?ye-N7!IR;1SPfFzB?65sPbAUUy!@kUDk#2h$dlaiv`8v3Am99HBm>PteT@b5*REC_Qg@>7W#DZ1@u8$PBO_{pCi?fp>0a79;Om3%914bO|v|#jB{DF!p6Z}Z|;&P5Xz^*<|Cz8ZvY9VG>_}Lvf893UD8_&W2bfAX=>60Crb?}d)(7Wnm0lMCWb!Ea92>c4xMg~jq`<W+wzsqa}`n&oCY}&O8KTYsCfXGs>kCgX&+A{=&R@SL7?a1yBTJ^hzrX)Aps-xk|B(hov8m0rdFkF2GU=|1w=)FDl*Q8?LUsJa=0F;a0KkI8P)0I!=iO?XfiNpWcWZJgW>D4CXCdIR%B?kb3iy(bwLMdD^eNhMvm<8`<v5OobjoMb0jA+$9n6kBu7qCNC!=4G^z$<I2X;m-Q_Gt#l>=TXk@tj_xDkj{l~@u95Jp}@9th^7J-ie=d9%m3YKit{_Gr#Y}Wy0gKad}W5Y%xR59VW?J61`5q6<$SYDK^8XsX(xYa1m<~Y5VM^z*9#bAQOK&C(ehz%%|3w-Pe=AV#w;12<xU_s9f;C28)h?h?%lvM+}fCeF0%GWG`P(WG-<Or}?QjZqU%m0V45M&U0KK|f=j*xmoNLh;SBEl49MJ1J7O<K*C?vcJj3MJLhF+u0*p@fstSz&QuBZGi!C%!Er69)^hV?D7DvVe&^P+*#N!8>tS1<TfK`b%f5S`A-^LZSbTp-?CkDdn}o0E><TFdG>vAmpln$$Z7dsB+*OMPGB5wby1_+jdqG>4=&W5pi2Hk3}R}Dr39TC^x<LBqX;Bh5ST=b0s7sB`bw+R0XdULQ@mv7Q<?5)t})zv+QT-yww~{X8(1%?jzWdqjzL7kB{!r8IQ8)v43Nf(??mx!OQXH_`N5SS$3qNX7BE+;)auQ3e)}L{41xcWe9J@HeAqEP<E_VtI=0hi-R&^oaNBkrn#2hoy3<4JuP#fo<>Hbko4I!&xv$dCzZUC5{gPOsV&P~aAageYFn3CqPDfx+FQBMaX##rp`aXn6_a(8gM=?TIttq{I-G<Xn-r{dC}7|7JQNfcE>t!ih{GyIy^xTO_TjPqk1{qaFcEUxt{%>YQEq30VKR1D6!0xwM!IpSrlVXsB~NyspMFv~sZ0oGzn}FJU8Ug*B-3Uy=<IyyNa;dnYE@1n<xq|Ukq(_9l~PjY_1HXEuc@g8^0WH>Z~r-~S-HE*$lv_tR}k1ULjKF;n@;&2A*^Q4=4QFG+j)61{TM5cm%jYFd{NTnjj(z9`D0V3vY8=&GOF9GPORh{)m-Ol8xu@$(?baXF@=a=g2u@HP9vnuQMz~YHl+Vw`J|PL^j-VH*6tF`={xO)GJwy=k!U(FXmG$<Ll$n5+(q3&mJG7MK#Ph>&+N`hCC2@GE5Nkd0o&@Pb^F2A;?lG#)#@mqG=U~8p2l-?&%%XZq-jZz>NLSlJ599$QM*X><3ZE4eze*gMuugw6X$}&vzO*REJlWhtYVvyrjQ8`k4aV&5=%^+PPIJDrEX10S&JyNJBc)GK`}w`Fxi+?h-6e;JWL5^Llp8b0l16A!*u1~_*fd9=cuF_7jFV60s@mT02CM!$t2=<EE0-^VU$Mw6d?zY36Vq#!p2}(7#X5~24f&#4FU?tfC0f^n*f1&i$&#4x**}GCu3&Zs_vMIT``8^L1HFNsv4Qe_-VXN)*xKiOx6E-!40tYK!jg<1n1S*;3yrgF5`raDr#c+PfO-d+s2#@=-O6h?&XL(ZPRdutMA(5k@6ToNtM7L))n<$d^B1yf;Ou5S1|K{Ii=!J7WX|cB9Fb7DU5~(uw~UZ&$Ab%wi!_y!1+He22D{3XxbD*TRXJp8+44lDNVSl2$BM_#2BO^2e98{h<Vj8<VFdq9mU9XRURgawhtQmxs<8n=ZppofH(h!P@gG7=NK%_<ZE}X#B>T|Y$C)GfAOE$|3zL8D*4POpED#gWT1K%fisY6T;&<f-WtjfGZY6ZbGt^PN$8|2EXG#PNPL&UjNb3e?&wB|YL{xG0_n90;%s&@h3zExph-B8Y)ZpLHyydHwb}d37)11J6~f%=zW*y|@T~})?kRVwvs1h(<%%<g3~K9#GH#c^`?Qj~F{e7S-9kbVe*A^cgm`r=UN7B8J)*2u|EOSg;?U|ox(3QI4Lb)9G8iqpv$-<qguY8#$>gD@#2@zH=&u~N!|L$|<?MToUK!OjaGzBq@|=mx<sYUpKAW-D6Xr1uyFp^(Yj<W=m_EYaVh}LZ%fFKK=nPoDj)1z2S<lMY(NZ@di&s{5lKjX9(_~=?2w+-3&`Hs!AB4zf>Yx7<tV!STvXLtX34n}U`SviuKQ*c@Mnt<$W7*^&{@S8Si{Vo3%QB+?TZ7-&crw+ID2+$@!JTP!BGuOB|B0b1!h51kS78GFE+BhtXN4#XG#@y!FocUB@`O?bH5F|gut<*pk#Gvj581rYbbwzhtnU>El>~3ifiC#7RT%TpOjFVu1J}MnypLb^J<(vo+p+RM(uMQO>-VGMIQN8KU#mLvDj~)URRn984QoWG?F`B=B4p3cp!Ohtzc5)4@HfQI7e`G-t)Wq9$sDUt{8$v9lH^9>BmW=B{82g`JP{#^g=YLg-twYhR}|zIUjVBK#t#jtu#pW)TMY>_o9i*W?ktQgNDU0iRj5aD4pC(+#t^@Xc$orb6tYs9Fj;M4Gk$MVOmn(IuEH;OZ%_Fr7LR_Ka2JieVt@cuN6oXD;2HV0E3p%<w)nH>nRXOmZ(Xx>WT5h(nbd^b-$KdbS<*{NRIFzddyCTmp^`xs1G784lw2spbUerxu=*fOxEWE^H(7d)ghz8}-3Lm!6JE*Al6axwx$1xzScf6sgC&r(!1xB<Ay|RD7&b>u>WbCz>KD3$pRtjk1*zS}bd%?;3VhzK7&>{7ovGq#bLHb~cWAu#^*$+X_;8w)OM1)PO|jRi&;J?`^4#p6D20uLDaZ*~P|lS_ZLre*Id1pj+(zg=<>h;Ilh7DOoJ|OUNgpLDk9*4iaX@#ZZ?W^_*}igL93o{ExJ&lK&bc$VAzJp|+6E;;B8#D+R3-I#&PKUtx9(+@zV)>|E7n03^T_~5j~_B9Tyc)!t*A~Uhr)~g#niaM6+H9vwB0CGOtG*dd<6p&`S}sJNDr96e(pQklNmW^6>a-3c%c|>9(VqoBj%7(U!wpqoG_pZGjnhf?XOGi<nmw4-Ub002Ys!gg)VHh-(R;}y_FMO(H#yt(I_-EAm`wx8QQ=I{Xw|fz}fEJ(>&xw)_vAU@nxu9P=^9fyeF>o04a-Bj(p-K?_H;4Y=4#7uy6F^T8f0;S8mrld3%40wKVpLIsDS9Lb4e@692uhJ^XVa?s2A%q5`d9t~zgHO0KvjZjJnEL0PW~C-m>=Y_7I)Ps*X?(wuWPi83{AD}h}D&zW1(wKdT>lKHZ62ct$A-fZfr)KO{%UT9N$K;)ZOU9W^#h^??>VmT@qRuz+NdJuM)YERIYHSJJTMOmC{f>yXzg73YZ%ZCL_$+QyH!XgC2Jjh&~N-C4FsrmB7lA4HoJ@xO%UIbjQvaHMQNaZb{l%ONT_0DVh_#?+FQVq%ywoE=^8#e3$?8yBpT~uxQZS`ftuP^|>x8T1s06I<7vyt7Y-C~E>`dRB`VNKd47`4NWbQrwp9b==*+lG$h#MnQ*$&PkAi;r51<zoRi)-$hv^tjz=NyVLK8mM~8vw%VY;G|JZF0Bm4-|oq3E;oz&>caAxemye67-Hv}dZ@59%)9p%NTxy-xHh)vcaRL^%aq-oL&VYdA8l02b-(=>xgh}qZ~_YhnU&S`o|s7tCbM|s@Wq92y+iuOp@@~@BPWeb?S54kFF3_X-bMMpyqaO=koJ=Pf+2TS#*1(4FNcO!SME(sF%EeDuap^6hK!@lwS=K6zyoRD==NytYKFbMPFXK++yQ{ySn^LxKoG7lA)(e>E56G;Ekg1LhYga_eh7OyPp(k)P&dMf6QnB*!b*lXpq1N&Zqq)~euIiaXWGJKzv_`}H0bQ~=+#Yv$okO@QjUFKvk{hijw&u2;2?Yq(3h*`x&hiBbAD!DUT$~EMvR@C!0E*mzi|!>Y_2<9sO*?!mYYvVmTWX)feJK*fEKKQ5s3Bzl*RX$-V2@JZW72up(=_XAAJCy6@-J^pVPE3r!(<FwV8fEapJDtpXw0WM9Yw|R|288%DHDiqWM}~Xx>?qXSQ`BFwr=`HDCz>85n4FqLOV^kb=J69npyKQl{ngYqn!X0^GZ8ybbD;{gSO)@AQlcXyU0UVtBdA(Zu2Hi@!|56+&WVVob<P7DJL_UHO_xWd(_nId&Y9Fr^MFnUY19{>t2F!2{Rs=oKc8ThFk9Q9wsikPR^l?Kbjx)&_Vx#ieL$CYyi^t3$Kh6Pe3Gxe(Ym`*VB{<tBuN+q64M!}AJwx5-Ab?GuLe(~<d_a?}JfG#=~D7Z~!W3Id9vLEUu|&?O3)TXhfNEqBs*fPYV#m{up-ZF41TjLVr_(<T$NrfoM4*DSy-n+5d0^N976NYqBC4PT|_Tl=a&r!lZN?q}g0bXyUR9*7?O<~_BU>a0b=o6bB7{tscBXp}zis?JST04pu+!*MD@pU2{KbvXAk^>{6!t%aWo<BPYy``!SCH8MS~3n%2V$#h3;>Q+JvTFHBF=xD3ytLL5brrr&csA;)U8EY{Z#!svOVK3#*ZM`sSLBbm6nNyfFa787wT)QdkfvvQHg4^n|<sO=xEj0c+3Gho?mO=V(qvNAnL~v^IKer*A-;;XG$~ODw6T4dEy<(^iiXWj#Qr!Jz!~HmXGo{%<FN<}Fe+@_c@k^hqMS9VVRBDOwIrLvm*1IOlULbo7<TT4qG8yiRmc{z>i;8{Ya3p5<%#G@uX}#!zJxgG8LKIQSV}@fdg5_$a@Dm1fFZyJsTf&KWyKviuai<x0nMQDePh`W!9tGc9i@)e(oInA$7NRMb8X;L?GJm%j%Wd}&PFWZ^-kl+z7ZWg*T^9}cNf`BG4Tp(_6P7;UCerf<1b@Aji-2IvV%nKtl$z>(1O_PBa%xrXM^{}Bp?AJ=zsL-yWL;Y+6mljX_H%hBg)S{klxQFt6s&vCQ@~r^0T?`cP6i>verse>{|`Y4_bWg$s!E<o;hmrjR$j|oL3X(32%tV<whN+<lBmYTKenNNukWwV({`t$<9bpPCfXga1_vaV;3-t7S0{Vd?_@6~4*0~*uLrrt&#kRewlA!$W)Mc;*g`ff(C-R*;;A9P;9Px%ktJJ?K2)DlujjOhSQbw#KBc}c$0(eO6X(klz-!c_I3oZ{U<_E<Dp~+6xt$#9X=uno^r|8N0Zm2A*W8CLcRgnZl!X*njSJK~0Keo$o^Xz>#)%<Sw=>xdk7u+R9DKdoff}b()Q^vdItPd2AMb_$lyh~20wwi0rW|VNXxZCjS-;Y9oI_TBe8?{hnnd@jj;8lQ3!?4Tac0u>O}#;5@kf_$yhQsX+np)Op^FjsD802#g+`@rTZaUb)&(JX&#@_tl{9B5?gBAWylu_M14<6&y}Rz7^pS9t6iwKU#GHPS#nr{OqHl&1QM5smQ}yhnC=ye=zu$v8n2og2EFln*pMwY=26|)vgM;kWEE<C;22dAz{65wQu4j-qEd4~i=7OhOYxiE$uhMa-B+11&mLDt*ap8Rngmx+GA(JiHXCpIff74<tMz<o#8V{kQR1{Lo8jOB?d`X76Lh7bCwFiZYNQMwctx>EJ%uO)YeknMCcrp6v6}V^I(Joe|g#1SIW0>GLV5C9^zZ?xk(yQe3PLiIyiqi|iOvh4aXp0-wS3_7tHfW`mOV^($^;}~^_((6%Hzgd_y>|j+xp^Fgmn<2Z3@rcD-Ll5B71o#wU#JlGVnbh}mFsdZ1iHY5(`q;8^vwrlIv2mFG<Iz?@~_{?();zozQ9n*NI2DT1H(jxx^x?OqX#~81Xq2%zH&}|48z3+s-^Dc&g1fp2QL&~sMpj;I$I_-aQYm{(-|I!?j5Q0sw|-ABmpFFMmeKLM@hhr?Z*4y#dE|LIS%0aw{^ATI+`-{K4BzM)4``&FtCjMvyP<4Mq@6~H^ZA5ZED<05_M3{@`lxB7_Q5;oc+8Zi4S{#kp%c5G8s?Ad2|8|+MNcqKio`KoA%D6AP~E#a&|^nWE7&0zQDl%f!sq2<r<Gnlf(8bQCJxV88El=^Z=DMpmCbe!wlL3ooyX)4a&EOcIn}4GkNHNmW6-p<8xj2d8dXQb%X#ciT;vD<+AZ^X<(7=%s7k9Rt;-_cYY$gUQ3h3RyAxCBD&YgN~5^gH!^SCAq1h@V=u|lc;ez+tVrC=`=%fB*7RT<Nn6DZVRZwgn;%-#$WV=mB(_-^W1A+dI~~h$v{IQbQ?IKe8{Pwip(ZY9OqG-AXp&<Yzutp^h7k|M6~0fDr-xC_KuZ>Incw*`eE;nerl<R@<1kb=j))I6U-lyhuNrgw+D<|+*-dg*EM|7usOLc8;+52!OHO%f378g!&Gd#oM0hCRNu=u1!nWyg_8XFQU8NjIPN}M$ebyAZzC@Wqi(fJK2uRu&2qfh*(53lz*+PmJ1?6RoT+EK}jgn&4lHlCxw(<B&IMz_t1fp-O!L)0DN?NSdGk$%ShW$!rUT4}O*^=M^Js4NJg@MwjhWmduh}1i5$)wuahw$?z>ORDnW1@`?%<s227w5t77lAq|JAJ1`#+m@5mUm3^Os>xJ28CMZnNjg(ys|Ooi6aBHdP+2nEdV@&Fq=KIAi@H)3*638T(RdXZ6(RwDJ7IHwC~Aucw;*W-Zf#7NuEUrlNt#Tw(2AyLlB`ErjXGac$mcK{`9E&)u#0vZ<~|<BD9Qp4bnOQ=wXgXLzl}aByUn2onBGzDZL{_@0pIAiw74hr)ielw&QQ0*YgD<J>&FDeH@7~-EtNm&Kq$P?b*i@{25W|_Qt<rV<ZdWDTipUgDMZjS)J0uT=`aD=W*KxFwj!~%i;~goaChJ35Q!}>DuQZb${Lo?<(Lt2N(;C(;XiYCBg?_;}*$kYV*2Ql2fQk2@7v57rhceeG%>(1Jg(D=jdScqy{&g3b|Pz3__wKQbE$RuG){iJ)3{r%A%VMkVL9R2Z6LGdr}!)T41q=7QPYlutS0Eq6onn=z;a{4+B_Kcq7}8U?32zUua|yj{(Lg&5PlBZ7{&t1RH~}8aEehrCbaq`gqtiVmel{&+y>N0l$)tATj<O4=JO#Zu>($7Zx;c*_nw&tEpyALPb@?x!0$XBJ(7%NpK?XYl$cT6M&Uj(;|km+<}$<#YZA_GcoU;=Cj(BMo`$NJ~>z-)V{aiIqXg65b=7M9E!m}%4+>K<ZQ3HT^7(-*AM1XiESs$wIlNgXAS%&o{35y;3618+2|eG&TMH2HODGk*VhW;v3Mtu=VD{>`I;_GSYVp80YT*LqWF2hqY}hJaL)w0*pBe?y|KO@QJ_MnGW*E5v@hzx^n#}dW!usAy`V*M&f384>Hk9z0u@{Rw3lrl{2DzI^R{2qL8xF~`~N!JA!Wo3;g_dVy=(;G1dMTXNlefEQ_&u}BHcTZXI5jg3DX2z>9IySlMR<tUzJEJkJUK!H#~MyIR$c=!V6b2C+3?4k&5VodC-U_?06(Qc;XIVf2&0%5T^>{cnS6A5Worf3lOz!{pFtsqx}IRA`hPZ&>906I}jhY?X^$hyOg`@c$<NSj&t*0X<FOX9Yuz9u1LFcI4wN-=Ggv36@PUCfEj=$b7XS}Ui~+cy^lX$5|SFVspqHNl0Y}nBeXI(cky;LJr84?1oefEvaYLNl6>4*(cfMaq>1u4RUe?r$GFBXF>n|Y!G)T3ioEb<7L`NR#Ep3|fhc_lD75l*&+W<pk<YwY)+|2;P`10Yp^J8ep+s@6L*$mOKCP}WXe|h*Lf8g<m4(C2i1w<5IdH3ocP4bufhnR?<^SPgJr;C6c5lR|i7SrCqZ<{uV!DU~NOn7F(hiFwWD?lMS6Y+4-sTD1r4|!h0)6I=?EIVKt^`h1D!hYuEw7HgwJ}8?LFja7_!~yU;eKFz?5AhGz}417=1r0J#f;i(qBw*P;U!%UgLs$XIJ|BO60}|kF@8guqahP(YFFZ(maMw{$^<x@X#zEt3V##T9Q7(Z16Xov^)R=Q{r^?A@&rZIs6RTD<X>BWFWBPocoO&kfsUz*<}AM4&>^(CF-ly<01zCwdB}^&{MhgAyKR^4tucQZe1zdt*8?pmk$6urLE|HlC7|M2j*4Vn4ULs3twLAj-&_hbtYgw6BbdB&L)l1PUoT8CsR)>y(DojnduLh9C&Wb7qjR!%Sj6YnYXrPjA`n^PvmWjVW_>}nLdSQFgR>AiR+}7H8vffzOnWyPY*Z}Gb?m6VPGBJ5|7`^If|INR*U+A7KtCc-D?8PSf`r!4{_48tigAW_cotjnHxX+;O8P?9*l?%rSC1yt=FpZ)C0<*!<q0L9&Pjc4QVQY5=frT4*18&tA<c5dTGJ@-=c6U?&aW!#9AX}9L%FB#EXuJi3U4vUQpDH!TpNm$60cKxC<CiZPcr3u7RT9s<I%$6@Dq9>fXXb3m1g^x)?T9IouV5(Cd0D<7?od@{4oX-8P&N)Om|@SI^j5F=Ufmc-Kf?!@&2{okWZ3)o&Z}y79Vvi3qv4O$(0o^f!XMGm*(V(U^?Mib(m}|X;tG#6=STN3XZhN0}8cjd(Z~9UDQ})D8)znKsHa;11RL<P}$lGZ>Ko>b1^)PmX2h4o^#i9b4uy7#B?n8_dxFi0LlGM+dW@<I#fQGpcL~^F))2>xctmJbninA%Pu~kXINr1q_SGym^LXY-BpCLMTrVM962_p>WmX!wy}E>JuGjK;Ov^JaS-TDnD_KpHsni4AJ<m+V4)IBuE^Jk^t>y~qU}JHpNM3qwnH><9j7dwE_SSAWnE8@6Ydnacd)|B2!=W@43&{q?EVM;(Y@THk%A1{`FRIxL1X7}9jZZla{JntegyLxz}zDWEef0xScyY!XQCZwIx{A&vI_lSl1uCc!ga4g<x@u>fK2_rBXDVvl!=mt1z=ii<28aQEf9-fwM?4rJC^vlTUs*4fsc7`q;f!=CWf9AMnN+AZ%|+>Dj)n4{e{i_LF<<WP|8uFz@%y8%FqPg6G?UkoAM#;XqTmT09%qg6f?2wE#T{-tIwmimH+o!)vlvqF6+~l!Y;W1+y7@oyjmlQgY`%ykz5PpbVXeY(^W%w&ZItwjM?&uwtfUS>+`!LF3a&S7|kqr(209ao{oasvF_8I-K*Q@TYWZAZ|%m1!lp_;J@X>J^CUq(Caken44Id>mC}Mb)Ky(Oc!J;$-%(I0cuj-(_J15w0Z;pA5tiN33h4<2$2<Q$_yNtzXaK2JL46{yC714Ish$-f4LU<8>fY=!1@($92?9NwWk;PdFxIC9P|C@sXL-8o*4+WBn2LeuRe#7-Jy%dOz@GcX96-jhfE5f2X!xaNY#qj1MUO8Gm%8*hS;&|%pO=@`i@zW-K1$n}cnWA86E?xpbCbwd!PpP3wA4@zh0*xDYL0=dZ2h^1ry0)q^KoI4GtVWeVbWPwZUaEj#jDpC5E<cML};ILJGTVzEnUY~amamIBXF{+A4r3A1NC_~`23hsz_u^U<u^qo$RGfgX{ZeR<AE`o4!OZNJE>v=WWEw(-s4}*-}j~N__{u5pHtJc0EvH%0L4=3W%mxT8cg?{pY*@#pb2OMJ_fUjYT`@02;6(*0I|&*eKLZcW=?DU@+(n&@vf*sLwWA9!mzdBHyKQ@1P;Mne2vF|glOl+smvpK*W=2n)6oGJ6j?ENfc$ujx!7XU<>>GkF9NB_e+vuhQ4o&(igJv^(Y*EdKT1O8tBrG#JEt==$QJ9H?^57hsX$fvvD*=@$(08#a%ZMBV-Fs65yj}MuAFpUQ~g7*(FiG9q4c-u5`{nwFNwX#!eq)<2di6!L1trBWfCU>u+Zs6li<><%EXJ4?6`nJ$`@6jUC>9x&P3*31p>DY0S6Nlwj_bN{76lgSgc0WctwMgh<+VWMdv+o^ZA}UbkfdZVx}#fPlD$g9Nm}OS*xEcCTF-(fS-7&m0qD2?z7HUAHw-(IF2udB^}$li2&vW097YJQnm%DsDuyM=q_bM-#7rka;Wkf*g*FYa4+Z<V;;L+sH^I^a$E7HZULwSdMrrM{8kei0HK5gKLBSWmwEy3(K$bqKG9!_lo%$!x1#>Cl$ouvI|QgU6pFZxT$)n#9igifdyY3(e%f%<Y00X&(N-p2oQ2(-Q@#KIM;kv%INuBVnq#?QpPfzY4Oe&dTctt#fstL5&w00mk4m4N)3*+k%CYer!gk5{c!?H6ojP+>Ai~VUGKgdJV<`H#brQ)p)}dgt!_$0!T9J7QHXnxAa>KExmO^GGdVkeo3FKpD+MTMT^ym#K=ay8D)v&1b;2c_dP(<UySQqQZhg&9%aqT53ld2?V->vPm2xh{!)V>Ik1s!U@yk)8Xq0gSwMB*iTJAMG8%OkOdm+f={LSHtDKRBpS_?fA<)=I_%wpff|i+ve>p(hux(HzrJ!Lz@NT9IX8O*#F9dssMi$uFT3#mZOTUFrzyfn;4@g33uqR5BWpdbA@8i|Dy0L%S{q4_d+hi+&@>)jO%9_%e90(OEggGrmi)#4-K1^8)ZhJZQPX&IBtuA)#)>?7wgmd6SSe+YZEiPEICB&!$iUc@YAc;0s+3E1qFF{<M)KEyRdRx3B4Q5;l@E+JzCmKl3uP(-!{YH*s}R0tQZyw*XWy76rDy3X>oiXRp3$y7M*hI-2|GjUE`iBB`8X-=7S|SVq!TsI5}maIq!=QY}EXCNr@${Eb9UE2+N{{Q-f$QFmF}t@*hn_DHtGL^@X&H~Ry#bGpC=PTgqCuYM4Y>)C#x@H<C-X+TK-PRc8$tqnC%r2E~RSJV%}TSCk$;@WvM_s39lOy}Wl`zW+nzc-AYNUPvMoDCea{m-*nD#B$2fkzD0iWw;4&<$MYaYDMc+}X#$z=7;;iFrq{Ln7mLzW?y^)iQ%+cU!pt25lzGtdvn>$|8vRez(r<3qh4aZdP6(sgQP9acgq+LvxRIA$1eNVzIwz?)u*d)p`43^|h&x%M25aKkMASTzkMk2+Qy2kn7QQ<Z|rJOku}xXyEI1F18m-AK$lU_L5<k7(6ESOJ#IEA2{Lnk~(>H%^vR$JWOKkgJM{&Cx$<v$@q-@*#|jua+bQZK%7o$t}1E4Lhto5ZOI>wuoVK7(d9TiMDy4g1MXm388q~&`H0B03edoyJ!N_|qS<xue`*tu>4s*E8WU(*RO*}vV--bLLMJCwCKWBE=slDs5+3$_5=DRj7`RH|<ZkHIbs^I&(h>(KBY^xV%k%F$GUd|0r_n^z7w=qb6z=fuJ%43)Q=rd-E(p^NvpB043hdyh`L{0x>l>0R=U%#{5y&@EjmSxxqIuM;e(&6;6+n>G6;<mYkkOr%w+<@2VAR$3chM%fM4CSEuGT8tC7+#WCrnFAY4hUTmIV0LGSa?oz&>3PTjzk9$fo6$QKhNCD9Z?X(72iU7;+6NoRt321m`qWzVY@gc21a*5=acfjsSqF)xSccShT>uh+U^<X|t|pVJd|L9sdbu-Lj0fD-Nh}TLBn*lRiWffz&=7ToY%d&{X@{zvu<1;?Lw=6MO;d7iF*@!=#)7D>MV44qdySbTp(j5aTs~6yo-P0#tdB<nsJ^S=SOK_pL3je4p$gq~=E-<vcL_uz5@o&n_fa<<={vDKKE{3!a0UPFB2jZoSi1_LB<vLIIg){q3o+91L$|O!tgPjL?wUySz;8j~+-AGfDsyEh0zF>^F+j^Uciy;{v~L-RU#7)ftVU9^Y2f5AId5mZ9-i%9i_We7_QcB91giBveE|s=9guQw9i{aNlc?gV&-(#|AlyjHTAi&r4eQ>F4DrHL#y&Qli;{kR3V?wf(TJHG)ZS4Wcb6ikz#=U2sbf{u(C+!>6ol{iJX^<KULm7&v~Qr6~>DL8@?2LFN>1q@n%e6b9yO&WoG(aw}h9U_;pWfI4KKV#6mLH1sH9y^aL&1d_#>SJ>Dg*_}KQgp}OH_;yg;qx1i~bR-c1yOS(c9J(4Uk5Oc4t8@*+P2*6+aC6telwm1y=K-{wAk^&jomzN#2L-!{fEv(6o3sXw)7Qm`xdL1HFscFFftbRNuR%Hqu8mMsaWpo2PxdW*XigJePvxA<K@|kLfJ=e4OcE?uo+{8#vWqBB>8^ybCOlfMnK@qR5>M0gwo)<3B+k4hkAPOi``nRI(Dj+F_FpQBiEk&Un>lZ)O|jp5w{#+A-SH%5icR|D-Y;;itqo6_!R%S=lLLsEZN()NAos$ls>wcq9x)XrgdAvnge8MipIo!dH?UpnRhbIL220{#MnZvC{(OGf#-FRqF;LkUX=jT|bUL*6aFf5!M(k+kCt#Q#ER4}=GdE{X*c%hSJXZo!VnNN)y^gOg-eqnc<16_}OAI+f$Ah?rY6~R8+07O$$jc9b`lh!>u>>A~k3O;qC1(h`0oS6ICqcnsjLX(P5TWHeUKfwOBMU#T-8QlX_}NSmczy27zFSJDCFKK7&yrGcnr;WH2)?qoxMg?a4eD{~C{ohb2nC*2d{Wn~>Bm>KYDB54#CW3X_8-tR&x28Ax^B5q{eYYSKG3W*M2;}ypMnxt{FOh&Rb)O5H0emEPrWWXDir0{4SlUpcj#z^h>W#lt<())lVZw96adXiQxiwYT<|xe1&*p3Hknz0k`xj4(>T6>v3W7gOvLBUv}7i_OfDN+Z-sQVdTEl@&}J;k5(N+0lQ$)X;sQu|^vqf`EIjyDIpl(hCKtMIGV9o5QfLE5L^l#|aF|w(=Ad@%u!;}`$pf+nOz`P!*Icm)F0;-p7HjL{8svd0LfFJtbF(mdzU9p_G+#WHDA9B&4I56ej<5JE;F%^I(io5ecw@DfkHPw0lM>9%pkaZZ?VzT1(j3;F1ZBEMt>35N<#Z}n-nTZu(<ztYx^S+PQ_?Y{aYPo@`z2kYFxp2S|3Cz?cAV6fZ!>iv)Eb!~>Em-<8aFo7RvBj?o;Z5I?Y-o9^2B))Q69;ZKePoAgXMM|1#UyVvW{<@hbLZdFvc0BpZw#j8s=>}NSi#={_ANpRK=KHD|H1T0*?p~e0xire?=oKYAzM0v4FpWVh0{=ueErg4A+})cQ3@BHGsJxc1N6*Mu`8<AHU+3OKnjC#QHZ`<ZkssK{2-)1@!Iua|)arFhrPz%(&rXvRib|lMj@tp|~9DiF(9_x3sukREN=9qbEGVpz%YAEh}g<kqCc8GUKI{40_9Px3N@2F#uH3*VDG!4+LV5fq9gtdqRy976roxriLOZAYzI;kOqL(TJY}es1Mf=Uvb&~Y?82_sxOap$YP-jFa-6$f(cyQy{DJUffq<>Z#L|zr6<aFHuRl=MaXRwZ)6UElZW#AeyQImqKTZl)_P}q_yQJ&++oGJq1>J5(>G*mm1AhW_^t;XZ5JgB8#1{e0QIE-+%pg?>Wc?iYyL&@hM2}2SyElZVLVSI$F0-aQx2%_DI*h$%TA~<Gp*u3w45kw`@nbNDniB=6emKhxafn_-4St7kCDR=T_{X5V&mkx$ACs!qNBCYxYUGLI>bV#K#8$$WrQGpu&7Cm+g8Yj|Kj%*KozoRzi0=Er#VdeE0znS3{uv^F<cLElnJNduUpG0iu96jamIYlxu)+%GtibCCM9WLO9KCx)OwRP*vk<`<fif9%_%V{<@<-SVMT~8<_P--q~#8H0PDzzTEYO$@V6l9w}O$P72-sYSJK3^{P&r*Xhocjh%g(Y!zAmX%?euL%<EDpDZf#hM-UUs$ihyI-O$u4%XRBGu8Vc^I;fc}$UN5Y)z_%-0O6i-;SRsr$s(Q@W~Fi8ldvfP&fpq{V`rRuk`zdWA29m>5QMKP9Az2IU#4CwKe?Fal562Qs_#v45y38>dut_Y1eJ|&riKFt8P*2sW)2(u>W;^XxF=9_nz&r&2oLZ8!aSv=XgCXj>dd4%ILCV^P9c9=H&^gbPMhLLC%!tHb0IfKC;O*1VW+1`o%Y>NREZIGGF+e1o9?L-f(ohyEs)A&Ic#bmJkX}wZA2(i%r3$N#W{(q9z^aoQaZ4fC@|wGV?WhMSV`inIjePj(SAFaGZ{fVe4M^ci{;S1>JPr>n8|`^S~cnhQ*j)-z#UQHpAuZlmVTqh{*88p!Xs`X$$q>7NS*5e-AkcW%LNh}L+<o#l!Ik=h>b<P`cq?11<z)RvC#%Lgfy`EVRC(%BSQ#$fdS>7AUvyTh<5orsTNKSBHb4_qokA*;f8wi+3$3RqpsFfs1Wg9y3t9m===LJ_+}A~`6p2j|H6F^;hVcCsBy=#T}Fo-Q4o}paZnmrMGPZ<Ha2DVR2lxm?{0S)DLS0(p@`1$vMsbeWDsv>812R&41k2J{6C%!=x!WoeJ6}yo@)E83M-`EIp}%L(GG`oxf6$F5FO#vM3Zj}PWp2;vFf<%ykkAlRmVT5Wy~QT-qyyjja;lN!}A4Km7#ag4}6o<fAO@Fi=xvx&|#?@mfjCstOH4CeG7J&1@!jc&O3qYz0g0k6bzG9)dZ@!$cl^TxGJ2x;x{Fi7q;;7V3syO6H{GG?PoQH%<2U=vR>TbeX>|&kxG*|n1MT9NDC&piK@vpuoF|<Sd)`YJd(oklt}6H|9t2`{-Nq3i-Gx01h(2+PrxPGA&!t3I1-!577giyp~@V!m#zU#gM{@ZmuM6g=|49ABgd?HaY>n`ljOB$`=sBj;#$zX3c9F#P;ht`)q>uQs<xXi;r10St2Fv5%4NLYznuVC)d;cec%Rp#LULyMfY)jA{x?mt8>qP+2%j!jp9|~`G(w(MmzyH03~V~ysi19}fQ;~LN-SQY+Lmz)bHhEruQ&6Sk$nVjBVl%l{z0YIHo;w0o|o7r(`w!q$*r5?+;Q3{m+%Mj*%vs*_K~NHWW+oKiDGLY*@k`FVNq@>FLzo(maUeZjHX~<@LA`7LD-^e{lL%c=Pe%9ap5-crIjD-ft}|&Uh@{~s)8!yjNz?4#d8?@d2Lqlg(<{ZnpbUiO8qP{u$Fcv5z`<Mk4eNc@Ha|d#szh*#VVVl1dhdIBG{r`Ju}wgNMVAk8ldxDgr)}WLguJG<S3cKV+6f%2RxQSb9i-NfGTdJAD2r&w)bLto_|y1su%7y=2zN;=jG+9mS4e669c3TGr+SdN2+2u;Wtu%*pCK(m!|3D4Ge<~6g9Us)X$h2&XA|QyToE?e{%<DkBl!a9E3>qo<kL?mda(+#}|F5E%0JJBHY|FmaT(3Cq;ClXi{QI?k>YQOVwR{V?NH#7(EM#li@51*rV7GaEcQabIwGl2}N@cypit{u?1}-NI(<Ap3N)7{$rj34`f4cD1uk2Tn@3{HIN{tE}~*epRa>XD3t6&g}S*WCZ^%MMaGWeNbE<*k$#G%pBJ0x5x6jPR+W+G+KFJVO}f-Lt7lv!>>KedUpL+QdRJOY_YV`^OD>7$9GB5PbF0`k6eU?I)~WBy*+ec`n7^JGs-n1#%Q!}9`&hSI+oD)bu3G1SpWWPg&@Lwr4Sa48UsqJbL{vtsz!tx3B}M_if8yuY;C)E~*#=o=^nEf~C0Vzqn2dnM`P8cEu}t5GMyq)GxgHa#5G#T115%N`K_sQnK9p`%a<LV|KQc4@jS^}A7@N;#Ct*S(Z&mlvR<9{d^e2Zkb93D;rY##<ui#%5bqwn@FF=bh*Ac4dKS;vlU~<c8eI?;jTX0dDQA%n`Xbd-XTllU^MLY)Gqa!S!cn;voe+&U)m`7%nlG!bAi6)!;-YB*>(WDHKk~Y__#Rjg~_1+eT*#XjByd*iK!2zB-5Xng@7g3Fzd`fg-)2#Yf7w(Dt$#{XiQ7wqyIU*{6q#7`a>2M2qMMA@^R$3G-Lyrkimg3aPw6%QuY(&URTM-+D31md_3b2c^d$6>P?{E))Gp##TQxWZJ6#FU^>k}%qv)$)`*CAFE8xRq+?~^FyvzEvs`bXtPm}nxBwvKA*)5m2Hn_-@nh*T}Q)E?=KclP9MbwZ0Kcd51H1kYf{{VEi46nw9K#zfLH{@kgr>IsxVIpEYx&qkNds`w$eA-GcHygUzX&|op?BLY1E`Q+HbvH^xq3KLKDVU~^;JGwF};5%9(U1_M05MZ^D#`EaghR=ED|GaCIGz$7+qB?-_q?oRh`R#9U4^&Ih{VCSZ1od@4e-~n<n%j<`81dABYoaaXG+ibWmd0B_$Ws~g%>ZFu;965!n27YD`{knN#CH&<J-O9Pvgcu)hck2CO*9Ayj=pVZv(ZJPq<`;0T^;nSIdy+&2}U46tS&|n*`my$W_vqpNYuvVLz^Au1s_3gJ+NV*M_MLIK+TAwcp=&%0#NnrLr@LpH)q-*g%fJU1k^-AuOC`+1q@M5fg@>yaA8oKeH1i)f7Zm!gN2Gda(uj|cg5_De{=yu>6kvS#|W8d_TG3j(MAL&3~pCY4MNx6fSeK!jz!r%S=M$fq9mG;r8Iwf=)_YyPwC`Ai(wu+k0K<iId4-|c)WQ#8q>Q(wEKH8jAaQUJKvlI86?S^{MHrotwU(3%x3{uE~n?fi^bCHg&^!dihXbQxj}Xp@;S&(*Z@*4$6k}@(=j`J;RHSJMtcOHvd0~>w*~d1C;u<;J;Q~3^xQVmgdGTvaQSSz%^=aGqoj4_ZQRKOJ|@KY8*LHxL-w<eKZ64+j&wuHk-<@x=(t7**rIC!&&god?17}IxLywIp>B^yJm1ilY>D}=2v{2?s1V+4knh#44WZK*jEx#E_O5+H2ZHg;J>*3L)WdjMdj$?L`{lqGKSuYSQ=OvUW-7TBZ~c=KF~&AxJu`~#dnokuKFYojxTy|ZA8@w~InNqfWp_?DZ&KGZE1X~aTV}!cp4|60SkQI4F|NgonrOf2%H0?Pb~{c@75SFm02%b&RnSVD&utSI(sH!$iw~*}-n`=gX1t{!>IlfC|3+E|Blj&$yo#I8Y%GAbP!P%I?D!?R;~GLuW`}}=(tVyV-o&6Gh)nCgJdh`Y6?t;cSJHgD2pfhfv-@%fTW_Bl89!``%NOs5jQ%L*uUZ@yRQ%U3N?XIh6hC~3;Im{5roJ>r@MNuo5@P=#)lTop(y(FElbhUWOFmZLC8Ma($Hes?gJ&&cfre5nIVpGZGCgd9#DQG?-hS{DuPg=bJqMO&zrOFEMrE{{zd*3yo<5X+&aEm*4=S^9P+$;IIUw{V7#_t2<E{`w_s6aw@E~eAadjp{ook9Vy`<Grn?Mo`^Lnt*<Tf#}6ZQl7Q*ZQvzKp9subeBvR*ZgptQ20*y>#iMh{cziU)1Kzq-YW0m8emTa5BqDAO|o~2H4KA(WnljTApa9j+N91d0Las2?`uBZ;}T+(j~sWqo7;l7wWB%jE3_g20ds272HcoL0nV+P<y!sH2fIgD6rCfJq&Z?Qxbq&&tqLO?d25>UrED6K8ovQhntw`>cI+=br`1-<Fi_UZ-mcWH&p9WM;#qi#}uQx9-Bi6=!-PmGC69nxwv)nq#A4;R)eiZ%@QMIF~2$<h12oio%d@k#Rcqa{-6_sF3p?;Aec^vXhDfNK(sX=2>dAdg1+|$z$w+RvON~PVk-rdm&Cy7(%TpIqeLTgdQPZ?c({9!lK3zPg9u!aRoFMPcL(c4W$Y8XVehQoUN0AIfN&s{n8f^|aR4r@VAfNPkOmaEzAjozj>lNCo&CGCjP2!xAJ`Eu9d7kWNKCTgiG*7BE)?hoPgv{aiM&l7qS8G!*Wyk54(B|4AC&ze1*COF$b?2sW9jc;SymY)+_qOTvioEKn>(C|@Z2R|OjKI6<>JY?fq;p*V2GV;vE@U&sx^`(aFrx;0^v1${OZkPeDguLfMhoK_|auPdwmW|Yvd|-mKxLS(Gbc(U#w@FRE^}f4++^vazHq6dha6*`2m^{oZqzc{ONno0}n4J8ncs1mV>BNzCh*4Y9+pT$PVk%_t=Ek+Z&q8_XEq!;9GS$P^`^R07D=GjAPj9an4utG!_g`xnBZ02tm6YfSR;2JAJmk84^>Ex+60L-X|RXO@^(bBC`u?t%TvMjG#sMH0494!G25^h~|M6n9Rc41cp)bR!;dolNCZ74@B>&<*<nAj$K1U{s*TewUe&bA^zJh;VrhHqif7P?%AW(*BfRcBnQ8P4NvI=Ee{OVW+AUrXKbc9=czXp4rC<X-|TBaO^!J{BCGZ?^iJSO3V|#O)@2`EA<4q@dvNEAN_#<d^irI$k2u=QX$HjH$%TIlBK6RFo+~j83g<VVBS*O$Ptsryz0re=yEYe()(>=`jn%zYjWxw9E}=jz_=A$deRlP9!?+bKDPtHs%z)Iq$_5!4FH6^7XYLk0Yo)Lx=K3Wg6ZIT^xMAZMp)EH!q=dpwJ}764(%5*dbr9>8@G%<AQ=W_fCtGrB`7M3vaA?UJ?~B@|gS36Ly=@{M_6h+ae?ZQ=c5BMSoV2{o9EzdZ4(Ums41Bg~B)S5t1=6V}1qp>h=-Nc`8$z5Ji^&EL^zMNAsW3o0lIn=Zf7;8QbH|$P=^D=TS1rz&+>`_5)6-0RUQ=|}t0=E6$PQxPpHvvcW7wxiJH|JB$-`#_duZf(bf~qbbb7r{;ycLzE&mb`zg~)LJMFb1Q@~s<aL`f^le+r%qCgr9(evX+X1-?e-*h&_=cb4vxE(hem=;3C;Tm?RrIS-W1MU+s4PV;*f&E4e3b8=wGR<t@AoKv@73Z+jgMqtCgRo;&TAY*08Iht-#@{7>Iu8`+1P{rMXRX8p-N4G|@_i!leu2L$A^&;9n{FM0=cP*Z6y&@)inb!M7xm0xluFGpcPO>8IB+-kDFD2@MDSO3beF<wlf?mJ$ppZqWHIC=!wk3Wk~4NML9V2>RyTxLbHlD%AAI-(&{4)BHIXT?&wFW}1AH%#K4I#tNaKyc9v=C9<x=^a3V0ysU7(y5+~#EO37q}}!|}xuws}!diYX@ss9+z=k3=vK2k^nA=syt38yFUrVM?<7gxnZFt2Ru1$GNKHM@q@u+MG_*)N7NO0vbsL@5TzPY)je6Av?(fxX~IONY9x7&&R?zuzRVLa>prW_4eO0Ds_vkrNirU&`=HgSs>o!;Po_*CAaLH=tX2n3y7!ou}<ujs~diu>!uo!z-t3<5Il8E6zY(vbo^^WZK6@&u-i2r2r$b8!UM6fJXJKD?+rr=T^t1YOR>~^-z?0emJQAQ?FIqxeLl3_{f>0{fgH!e1zkYPZ(|T5vqGqR59;P<r~#-f&gvKkPq#`rbr=)NO;#W!?D=`OsU;6T^Bk8N%Yb0kxbPi{x6kf#VA$J<7NDvsV<Uh>Nf7)4|L|v?AJxNM@%|+J)1cLn!zLd#Luy)bAdt<uFdy`3=yjBoeA1_|&2&!||Bl~#As(<AL8X(JzD_JMWqVu805m);Ko5a$H_IODn;3jVP%NarWBfz=_8i9}fUp}&0T;}5b_BvmE^gz7nb#`bIcX%iRkh$DFO%aScE?K*9dE%dzKNM2%n-LAY{|}S5Eipl$uC_3Tj$c4t#voHC8GTI+I9H+{TqUH1w6j0K|eLa6xB27>c&AA7Q&~fEdWrBAD;drG+uYdzN`@KbD~THPN<Y}He*CLnNRq|cn+rDoYF~l&a<q&MCf_cW0}gLtZMK1yJc~zG>VXd(1DLl;2hLQcXNUPUWAXA>mqSsU(3$o9)SX?<oc2IsLO_4!WFx*gI$KC(dt%OwfCzj%FKS9cUA3!y=PEE=jMwQ=wz`CNks1HYXq_D6AF-qCg%`9uLpSHBO={|79aod#v09b4D+C{eJM2HZ3fBkL#cqzHW3FkRdKZp4=&!1O=D`kK_WK~c#U-qvJ2(61hyIWjCG0%kwz46ZE@Vz;KlL4@QDCk(^}8c8-}h!@Bb-7WbD4RWbmjKc_r&QQbR)O`9)HKZjT#jT2aFebzZ8(WF7?KxI}*~-05Lb&e)tFKsyAfLWkxA`;K+aE}zzZvMt_3hQg02=vEiDfl84idnrA(<yUYY0X5$L*%*S*N#jFGZ};VKiKqRKc~tU-kqXsOqW$MpMgz`J&Q&4ltEX`<8#;ezRRE5RMh0b>Vy@H++BPw{0ibDyV~XSsu_<<-4HmE?R=%W`0S)LPcF#6+`S)pqf@=HJzIhlAql_@ADA&+8gcE)XB9Af;aUk^}x^<7SWGQiK6roZ<xV^bkLYzLqV3I~n5S>j{qqpB_yf*+(jF4#_X|z4FM!8lX!Q!0>tB+&wg_w~F0;p!Phg&3D;fdMSt_Q~mZh*xJFhXZoo{nO@vcb}Ld27ZpPTdrS4EaSm#EXAI%rL}*E+-Jd`>Aqbe-e{!!bbO{@uhRPAL5zb3`KEDbhZmX=TqvBCSk@BniQX?>3g6!BsUT4L|Yxbk`#SeYa&eg!Slo?(FRb}jInh85Ri)b=3~N7uohFvf;(dOY-2S)n2I#eYLcm4<$aS7Ahq+#SuT~Q#SE<EE<ZFNaxMI0r?4ID6FcylDyDHXaq30|M3VNU9*1|+)nTm5B++UWt6DgqVvje8D6;D}Aq`IgLZ;D!i?(b8L)G7;-P9`_^bQ9Z#PN7_l@UMO;F-61O`^iHS+;nWUvXOkmaRseP)$QJn%3$dQN*#_J-|}t%|SMtTAGEqivdfaPNwY%(W=|F?m^}l25rhf_xYVGLz^C_wMDmr3Rl7`@HzZ}LNTEuC4To@2&=DICL)&;*H4}BcaVB83*uLJ{hvF*QGYI4<$Wh#8XH6WoBEd5sP1^R;>ke%ukbzGXUK?p2$~AQ;asM{dWxHFfuB*IM}97RmVX?rx;n0#Jpn2zig*7}<wJ#|nNcjv97}GPsbHodRd9RuX}k92H1ToNM)^G~FFLGnU?}OAvcK-RDx?|laK+k!LufaEoSBYtFaHS|hqEpT8fA+|L<l$C@6$TN1Lh-C+6wVs;c3!u^#<HVQZ}zC0g~#2CHctkcwClS#@x5Mp!}YE1diI|4a|ivUg7w()!eR73F)E>5|&i(v!)`qavgrSxZ*UQ;S*V>cAH2mNh*VKc3KIy8^f1J*YsTMb;L(N%o|Qfy)lg4rn@-PghGbmx<OlWz3ER6nR529V0Ylo8iPAExdfuko(Vh?<SJSGJ#hs7wm4HI>CZ?Y7W(~JD~(WKd_-1j+oSyo5Q&`N@%-BEp!xG@fUuw^AL&H|?kEU)<7upVm3owfT~<n3CU&}R`rt`AQux!}IidvUcdsR%Z0zGwakHbgd&>$*It)Gk*q68YGhqP}nv6$O4wH1DE~cRxuz?dH_?~M7h5NukGfY@rObFqfrlY8acQ(TXJZ|)C{}q(YPqc{L&rjX7CON&Q2dje9?oK*|XJo{rDCTKxgmY`^lpZ@lA1RKuZNqvqd$rf7<y-S^gGFPkvTC-<Shm046bg(Ey)#cr?GkGu0|n2iDN91}rpaZ^6I~KrbzAV_WgxPDET7y9pr3j%fDSx{7+l$<yd0LO>j_Q0n>kt%rL$=gW|(3(YWua~C>Zwa#-_DNVVDuF(vU*zy7qZF*jCg+2Be7NqC<N*6N2#ldyqKBMCT-q)r2O5(6Xj6630l(DT-rbpG|SZd+W!MOU~sglWc^u#e2eqUi+;Gh+-k~iwF|(?_Pz*aE1NuJ{<mP*cl3Ckl8=Xk21(I09Ut+K@zDp{VfLR^nMIdm3$B4NIfrw5K=Jkre^^RywXj-W{@dcF_GXdvRI)IFyLepoxFlt5t9B`5fUGl3zYPa04+jm7t~l0k{*7j2F#}jsl6#evLkCjT4VYxNYTw7QXxHiA5Yp{#+Yvs_VlI6%O5uT1=&`oz$fQLc1AbGH$>R50f{n5%D%bZ+qAhRkV9sW&TlbDn4ScMPozqoeb(UX9OOa7B~(wBqc_vXa2nhlJF6RH_67S`yg^nTyt>HrPXfe{OS=NO{S5nN8cO`rK*j&RM#86cYOm^{J>_}*u|N(=R<p{?EwY1&1WB%eZN8J|I8w_#H7hWE)V9z-11aK0_h<{1M+d(X188}XlhGVw$dgcP<|NPT{d-KYOn5CBwv9MNQLGzU^fDSQ_OJtB)s|T(s}-+P`u1aR6&{2NDKM`%9M95&Ypo|gYba?;s4T*1fx#>$q2?v9tFRjKP?fj9T!~oV%M}3~6!^6&F$lhQgxo2W>?q`05EA;}I;%<?t9=#I9LjqMk$jzu#d~=_5k8xZmAfY6Cl`x`I2Ox$)bVFsa{tWXJbBVa<rZ)^^Nl(y^ZAu?Y<z9xZoTT&vgLo`HmsqF37>dK(kg9am~SPb_d;Oo`FQ2qUZtFMx#@qBBkM+?%_lQ;8RZrDOf>vHL{}zvd?x2pQDsWfER;M=4>gu)qZUbVqp!sm1Lc?t)(1&3lReeEEW%27DxkNV!hLHLC<PgSl`f|mv<xf5Ru<d<3#8G{DS*q#8&eG)<9g2D2LSJD*~XkB(qhp%B4KBBYuK*$DJS@4PkZk7n={xK<Q(Nn?6{;>Lon=ZOht~XlMOCmo_L$&%6z2Sryf^IK|VAMI?ak-Fd%sd9o){-FX0kpP04fXKrOQa+uHhENi)$UP21y(!e0XxMPZ`Vz8SY3Fe(|RO;O%|F6tg)gm$y;b?-bnld85P)3?wYI>3;Kc3h}ZrcS7pl)5TqCf{-A%p@oGsJRu}m%l_)bRV#clo&dVPh3kj`$<+`lCJ!6b~hK2njiDPeF4P%^E0*$paY9(_Y*>$J??G{0+4d3854-59kuFaF3E<+Rm1owUyxY86uktpLKs38Fzidp&sM}>4WtChXs2?3Vp&tHNhZ^hOjnvHBaACDF8)C|rq;H6RxSjy4*J`|R>q-gK~z)NiQ_UPy;MfBN-S}<KJ;y0!p~rwamjTDg-T1+CPKh&Iu-H6zptG}EpMXAB|2M?op2nlUdZ0{x*1ydG>T#otB{?rci)7N>2Ce;-EoXILqj1Fp%iJh9~ONs!%!cgnGXZ(gM#DmtY^*aeYhHCn-@lVM`3KtuH7xk3y!9Ji3C`m2i|||R-_CK<i}u>m6NtUqBplh=jFucm&z2~Q07Me>`1cBz*!P__`M-Po-^I3xI(CFvI^*v;WI<yAzy$~M)3VNp9Ia+3g<e*xJhz<wXWleDuZa4IW?|(GqQqnk33)zx}q*Ytl<&N<1mO~E_>|ivh2^}=t2Y<@yE9-WvWT;iy|c<RdpdbIJ|45PYVMM8z6RtlDfiI3U%Bk?>n&a=2uX*S9Sm<CVTPj5umD^jav3MOQ|sDg$)71?A_EAXf?sCn~H<xc2n=~dU4xgRy@z!dJlc(;tT3Y<AaVR<_9}Lq*eUG7vSAQ$i>{LwzNZVDl@Qat3%zGnrAtwAzq&6;|temxXy08FU<OAx(K~|i_6PzL=$U;_2LBHj1>dJ!4vi4)eRGwe?xXxSDpHMg^o~4wA(t#Ym<jd`Nya}b~lF_5?VixJPooNkB#ER`(xigUE~m94B*cNu#V1EJ(@Kb;H&{k4RAh)MvhQq-K9>|0OGMP1IZxy-U1I7_MV(A(`7;>eY#nyu(_z(hXx2JO?R|ZAhcP6zZvm)F|dP9KWo#|bUGKwR{LckL|&>|s(me%=6zy3vtM*O3W@qwJeCdEaH2rx&nB>jzjRwd$V*}&>K1NmXH7=R6C5WWpMl!FN%iqc!>BMiES3L6u!6H~Y|lGjaCiH4(}2NcR|K|lQA^hQlmrdbf=?jJLg2U5_;RO_phByYH|kxvMur-fLidJAC@#Gw;1$`)?k|L6=w;{0v@r3hPY_ZJ9}DrKi*bAsDZ}tNL)1k^2QP+m9zHpIG|5`rNBFZMc^4^a^lAZzJ%yp}7tAuQO^e{vh0i=2K12R%TH?ckm=@Urn`)3Tem51N_r42)>BT2MQtG?4g|Y<rCo5oNnFKM)<8!Fo_|hy`5}rchs0eR_m%o-a_(UgV(wqM~r`%r)gbQstSnwG~v8L>(gCUr81|c;qKI7MoC9oiq0c*aBs@xPKaNLvR=09}@S)9l)kURbBXU;=8Ddki#3de}PC5A>zZaf|s<_@>R^8L0QlHo00<n|?6nBfqDnM*?c6;U!K^2ZfgTUfeXH`Y8^2L9Cx1k=5+wx02!4c&!Kl+;_`8I9(Z7XE?4I)Az!4NQIvs|c#F+g7+3W{I&ui^PQZ%iR?;qIY^h)x0BHGoRJ0I`518s_}4KR7xYdokhCjBc*CH{*Pi!;dzVY!Q8npRg<6q_sOnZ?_S_&N;#B~99IwmIz2B;hK6LvXOX`{fkkQlL`H!}&5vyw;!$`LJ988f3_yBv6@>$49wgukFGCvTXm~U!=DMA!h?){+y-F*2Z2d=Pn|M1L?_mowsXVm5r4iC1T0m|VO?dpjYF=_E3a=_I%<n>DS&gb>>SdcKVxM8cLvsC(wOC%4^j;#Q2bbZT{mIBK^@+_J5QB8Dnfa=X{-G>;{TQETfgam|-!rpv9aS1wqCsFyA&l=+>N40U`Az!{zeNX<*=Y$TS?f}4m(+bxmXm@BpxWdH9HJa|zh^Yi4GUuev~2B9TTNw@!5mhQ!t2<7uB`kWLG%@tV<%n2oEdHu8~p&gq<qkN{#zR_Pg=*Iru=sV#-yta6!e;JPEZ5Ie&liM43P4zI2u9{{#;OhuA75NV`XuiJgq&J0WyGUivf#pF7H6a+*2z8K)ds1S?~2hlMJcQ6^uve_My2<<eU;#@dM88W)`(QJ+<4%!xmneivo6s&{pw72nphFdx1>Y1s&h>8V2lpzk#)X_z~{UXvcPqmM#ZW4e7${;yI2{voONqJ|wcW{z8#Hm4Ml|mlIajj{KUL%~dcn4E>CdQyuwff~uG`+GF{#2ER^AIgnICq{_#X0AGQ(UjM2Q5%@SF+(7lD5V-6ej!V@?x)=Sofd=Vr-g7Cb!euwzRxgej^HQbQ84K#c)s>}h7i`obZ!`vv=i!Yc*`DwZB2j2k*xlf*dnJ;<ro<vHhWCqsY7L%d9=>*eZ9C>%0K4A)*2W%0FD0N$Bw@Neqd&N4#8gbKKVNb!hO-jP*=-8Lv+e|;V}hE`cddR1%t^{k@md}Ek{i&DsjF=fYw=iPA<6jjByn9Pi})XfS@$kya4|K^5+4?4T=A^!JqYV6RRQFS9H=H#hM82#yTmq?9<4oYf(}y6G{AR<0M%hC3pb`@<Z-ZJ=w^mkRv7@YhSgG6tZ_LsDcB#Fn=Yl-Ug3*I1;+y-bg5H8x*k(<vx6O?kd48oAh)R9M_rRseCp>0AF4N@_cFCYJGXh-?Shb1>8S$ZuG#G|d?-1hz)pTmru*kJLNPaPqJ{{uPc^2%(+Nn8O?>hN^U$9XGTS#faR?ylYr-6A^V4B;G`{jEC$*v=YZ0H3>kS7UPv)_3`uodwdgjwq8Mu%)A*xdG0Z6GGWQM<0`RD{di;Q_`0pb$OJTIg9<UFRy_hF(;&fDIOQ#&&u>(FhA^!ps=j9P}nw90PLrmY)Elw)MhBtoieuy7s?{OoG2pT`lV!xznPXEuSv^FT!i_sK?N{V(Pxc|Y8N-P*%H<yRQUF>_fJmmM@ZB?%Z)Y8j?LoQg}=H*F`_MJhUVnYZX@Kv~D&8C95`e}E334hQQoL!lW!%gbT@z+Y;p^CIzn&(P4LyWVGc8jY=h2G+FCUtnn!EG}v79(_jqJEFs<FsJAn)BR&jyN1y?tKcVIg1e8ZphST#pF(_)xc$KL3(vz&UZOzd(Y!{upVAYK|LE2CiQ}ltddQRX-G7$f(f7}zp$?E|9B2_DmI$cz(ZI_Sf2M~MxTJ1eYGL(&LXA!NhfCAw8t7~ZgMTeln@@ShX63fXss-|E6O6gjMN~TwCF)>2NaX2gKqGt;_;_c=lnp+0lxyG2S%zs<4BO^?2NHMN86kis`%eh_-EWeqs(#Ue64Z(PVh&tX16F=Eu}OmKQs)#tXN`#(FB?ev=Rcn{o<1vKO5;p^0!bqQI~@XCWD6#Mcjb%%Iu`kvYQ4sTT83dqwubMdQCjeuXUk@r!myMv6}51v3xiQTl;Bzwwr|te8+*UB44Gncw;`5jG<0DC=kd*~0s@ew2Dl_2u#+o%(Gsw~IB%8gXqF|o5aC_nyxsMg($JhnG^p-y>@$k(fr#Tn?mUOZ^L}l`z1kh5eOT_~LQ5JryA=D5fmNTEHH~cWw=Fjjh;2TwBborR)7TD7(~Fh1RHVTm+y*CLqqhdxZ;PSVU`)jpUVdE|3#-zLT)9|;VmF&74=nO-abc90AZFkHG`|!2i*IdOw~O#<5g?<S(+_h7aWdp(q($>iH7gkxoVFinM9^HhYX`f8O0K;T3kijNB^;{X@4xv~Z5EkVP_nnkMs|WHqIsQvDG%Q-=%<W9vLwoOEH4{F-+O|jkD{i3aR}vj>7rK{C_sQ;?H6yrGT`f|ullke=55=pr<BAj+55MlXD^(9FQq92E@;tez2oL+l^gdQod+(J(fAf*4Hy<`cwMJev)7=}RDK*F>n`&^dk18<fgYzU%bYa>S)U}QiXrem_AaxxOfsIONF&!}w%mFdpP;n|Y};XxMm}6HGF!=pOLQsCePddM9EK@(M}@jb1Pg+uMHSJ$pPs5<s+)NXUxNHL^foMyHGib)LB&(R!q4WBbcRjv#pfJNNH{VT>83hDqqKEXf5Ah&3hIcK%iAirDaq7Cx##_Y8l7`$_6S*A5?Rg)(b`2AqK*3Rqauq`{^7$vLxrI$m#ps<%;k!2X6G#R;UGCQ_TjR0vcf7_tdvEsUYzMIbA?KME@?K;4>;ep030+wo%98!@~EtHEoO5CBqzNA&SE<oE4Vgjkc|&i?UzL0;A$f|>9GAJA_#(n=ga|gC8k_03EzH<gH7V+nrAN1jOZ(ebV5g3zR&#<a9)f<Mk)Ong#0cxc;42)aWqAd+fR!LbKIafAEsT;M!c`Cr!Sv)q{$i+=;LpQ0f)mo^MpaxN*b8SEh?Ko3iV_VPmhlf8?NF4WpIAWsDAq$0+a<H2aQG9iP%M@UrY!A0&>C#NQqGe90C9NMn_WN+m9(uGVY{~t3R<LpD*&qAZhbd9f~CuGa_0}aMO55J0*}`@}>EH5uykQs(7hEri`fVT0E<EeA;sl^)d~3c|T$1tDp3nhA?sFvYqJc06fO2VuNz(v@KY<pWEMI0h}z4)BK7IN^u-$@5ynKsz`tYC|)A}vdkB0^5PZ!9{s9y9|I)DAPZri)V+5(lXH}`G{gWHx&hx$4DW>+c916%|D7KPf!!?O;!N}-A7q;xod(OVkKdFwvs{%rB25M@!i0@ziGhHJXY#5ap)F&)UPdBjXFRn?z+UhbIDCEuCnUH4`cNzi8IUDO8({sR)!J`Y-dzEbD>v<wmmqIuM+BY#n*f;rbnna=ja-|ZAr&mT^&|BARi$^5sc8+v4VAYg<4S!!w+fo;jcE`zRuy&8V~5&2^|b!2Of~ng^?(P?<VPt{3l~>i+#FPdDi{!ql}C(<Jhcj;v&5P@NcB!bNn22E=J)kFB^XAO>$yHmRzke-6;7qGVPnYSyDg4Y24WA2@bNOCP|$+kq~2K7{P9XUaF(0eHFM??(rsQEKp-q(B;6oirJ`CrL36aCLeMX~B1^~aOtd1;bT~4{ze4j()k`?!Y0FCQW>aa?lzc}C?`~zo<mvsEKmJza=>z~kvlLcUUtqp4Kqwq##3ZV#T$Q=+u4sg=QRQHom^r2nGH$~iGD;4!&l?w8WfW)pA69hJ^(U4G;Zb8+!(<xT@AZ)@#fmO~hB2WACm0mCcw;s2c*f?a_999)@?L*4R%Ek0*?L|lEAn(iICZb^WUkhqRwAbyA=Sa!!DF52R>h$*!%0|Al!)W6lFXlxt99m$shAfT&W04}r)bql**2{>rboV8=S0tR5Myr;7sn3K&{Vm+p5WZsYshhCe>bD`N4f4c6-7ZyZ5R3+nbI@Q6d)*Dr`Yoe4@$7wVDQ1^hA%z2PhFOS=0=8kGy%iFVWz61N1vmy{l}`|1_(wd9Lr_#OG15>DB8t+Usb|!)5}l;0rfKUPW2R3f>-Gv=%N#uVU*s*E|V7F)M&#LJt&ZZ82!Yfq^~Mg4F~B>ewNj=W2IDSk)gYh$Lti==|ZiGC}vLWK4uy-<8=FGOg!Duu4k9=)KSmRwCD0Uj@Po5`t5GRT(crt5}6_Ujbdr9bQCFx1*jC&k8=e?0tIv800;=83d7;BY}!i#KzG!jh!l?&g^dFVfpIWs280Db03ZMuz(7=r#1N8!5RQX-#sL6&z)lrvH@2pGVV_41m{edb`X5;)bjdDh@`Gd08f@nKl`d*1SVJaQwel4K*#UK|KttG2a-N@Qa14nWt)^v9wJE<;DQo^|3}^L&`JcQQ?c7+(=(UJx2xzgb{7khe&DBuNLAKzqp(Hi)lI74HI==*UlvHNCZ-ph+OLLQABtS2#VArIxY>z>|q9hkSEZ}mwP2NgGYqtv=<dAv>R+S`|0LPZoXzgB~wKAH-`q>ZT_2i6N>Wa;W2=odIj-jECvMR+tDPfmN4fdo9(t#)zn2v*&wi%FvG5Izxt8Pmm+!6wN@s${o(MqP$b0fEobF6H#x0oxcoX6z|&M&ZK<W3pSMs7ies<fLyweng`KLls0(2Ofge7!xIu7B{<s`PqR^HPR%Re<hX75LSr1)_j)OoyzB9Ktewia^2<aPmi!2F?W7=Ft+*8n3$5GAID|>TxtOxbg@kAh{*Skf(kvbvKjq-AOiOPtB}G!~jbmI3(b5q@b`mq_~B+6DzpUTs^B6ui<9p7kP1(Af@~t8b!Xl8A~s#$aC|C+p3wDf+j|?H`)2AuzcpoMl#k+15chA*?(1x&}Mz5Y#IPfDakxTdj4kJND60w9Np~8K<_;KMe-kSY4x|23PB1>jXlP)ys}V#SK^|?9-lU+uwubW4H<PD^VHB~wu_zsK>|}Bx2|wct{G9<zXga51QbFX0K45lHDe(uk;nlfs<1}C$1uq;jOZs3;iX()2=?D>^@dCSxf~qUji0;+Q60D0$_A8KaC+gBz!8ulVu-5^Q;dg+>NADCFxN6O2SG=EoS7N1G~5`#+Atz3$mhRm*zuVA;H#@m@s{&@{-|70^9R^L`f$$6%6-32RGcFK5vwPZYa~xUyp3^hZ!1rcCLUDyw-)6YHTku?nf@_Z(?gX;lP)j@yozS=t;#1oqb}lIe<q52DFLbDpt>=nAA^~4qTh+4;w(xSzQGwc+R}0(I(bL@Vx00A)<Bm1j7ThQ|6m~6@rxO~p1|>@euB((>#IOS1c|9~)HvtvQ(fdR(C7gM$kcolE1B4(z*gQctO_4hy+CQPVEPMGzpsGyd?Y7I^)(b1@(Wl)Hg3EU%A;k$G~CY2e9^o#k?)R;wO)#`eY(F#nh2(0`R?81=j<EpAPi<NLz)YCniWq3J4LK;aCdsI5-}PN!EPx~BPuh~#96?q#ruv=oYt3Wh`D|>^Q&N(wCY#Foy*wpT!p@rsyB*LyQ9@AAN&kB9S-^5P%iOe!$Qs*zw`FEM?72p_I!Q*HlCFCq~pOU)nL>IQ6Qg7kmCgzG;$&>WLz7?;pqW|3F_1*f9x;x3#qSf+=Pnc+$#{=jtYg^L5yE)?)28wnx=!wI}d-K@q&SB0haOQjpXvNI=<mwWzfnGZZ;|yHWthCO>(9Fw|Mkzq`@Vkh#|&^Lxxh|9;dYSbxxR=lh~xUK@IN;u3be}wQQlEOW3(8=B!CE(gxFW@J&U?Rc}=CIS)#Lc!cP1ebJc6Y^TY}U-|efDF@krOzroRXqXrG{A8V=o?XAfbvM|5hGcb+XfRkKq#>IS8q_48%82|ETS#jV>lr!%@#fs0%|`a-^w$zo`qS1OHmMG$ql<+bYs5=3!@e)IM19^V#MYEP;7dSni=)IDjBhVs>4#1md=K9F`-KxtLyLC{N+A<Ch;<LyXiHWt&h@z0jQvzrUOtGGynl6VP8mD;_^#$}hAV#>$vogO{LN=n1l#nOl3nxHHsKv8>xezBhxKF~%W9<qoP(@R{X`+=dTJhjF_svy%h@v#`B4U@OgLj|cxz!Hm%Lx-wRGigsJ#M&j=Rt*(rq)u_ibN%%w3!MRgO8reGU&?JgE~HIv%&^><aKxtEU7{y4<UMVr;d!vglzY%B6nBI1g5k3QJ&X1Q*QAfPXtkoW=phe+vXuJK>hYgmWhV1X0Pt{+n9@^Gx7B0^fA=tRWT(+|z35lOs+!;}@B@L|)`2wIuiArRl)&dg7|l=Cxhu>K(3go1q~usgN8Fc%GXT;xWwnO<&4_;vsslMbx<NrW+;QnhI~*isQd!{8cLX^~eZxJD5)SMQU<dTCX1@4XnbJR}~rsL*4vzj<h2{VR{lHypdviCtdm^SR3;%wtTt|mLEKiuLPF~h$Osv1)$C6YOnIXHNplRd7ew%P=i8a1wi;JU9>qpf%+e$OD*t+<ArDJr0Wf8nX+p39VP4Jfb6)cj;Iv~<2Fvu%pB_*h`=q32vMz3oumg;56L6sB5T^5Xsk-drEe!K%fILEpA^l%k`kb^MmjDA#LUIq4eQ>qjlwx}Sps$S@0$Qfjfe99HEaLDp2~vekMQsS@71g>FLO5*C#2-N*J4BLj>xt!%t-xhU2=p&F<f4O%-FnNXVB`MEswWnc!~!Du-P)oKKR>xE?>=Ja^Yw$wLa4m6FU8ugPT&{plRwzdtctwfed2HCyyr3K?llOz-@<gj8`!_UN`9JH%g$6!iaZLUQ}<O;(hExJe$TLtwfnl!{Aa{sC)X&5t=_xt{jM$TQU?_vjf_=ue@RFl$X!%$1dK<LQ0k*>v;vrro9F}k`*-aK?o-GiZEhF!Jz%*e;#}O)mW8y#Eq&1w+w+k!A1)zc;P~Qn9P(Dep>qr>xwlrk|P*P!iPEzx0iv9*j1W$avUU}VNYL*hxuPmm?_7MIUt6XjL}z@U4Mbi1!)msaE(98ld*AXo4;hw{lP-grl^yxPXACualz&87DtakqCLwgfvJ-y|Jk@A_^9r)3_EMa&HWZ|-##?~-l5ub;xo=**_74GI@_Sf9Co>Depv&22Iz#&KXY(o0N0QYX*Ro_sWeSyYmSlSprIrqM8Cu3wm^8M-rqJiq7s9xrLqp8E+xx(d8W*whwEj2<Nd`U-nt$3_=d?yh;Y7d=Scr>z5+E3pnKGlzuiCdV+KqFm4u3kPw=hsfg7^irD~m;D_(p3S}513a1*pk&NCn>fLzT<KLW5@sbvL%wEB}_ho$2wjS{+69Bub#W1~0_{1POA$b(;twQP%%>a$g~@KWfQ``)dr&Gpge;tOxxR|Wt)gUC~*>~v^FX02$Ix;A%evX(Jfa=3@A_O;0i?Gzgw?#|*NG>RD64!KXMHL5#5a2xYeYZ_&-M$^<P;MidWMz?`+ou*xfoMew=X?EJFuqi!;u4^)?$hAj#Hx5LeJ8J_zdZ{{Ub`?Pm*ie*E$*JZz8ygm(*ms0SftMtb3*uWqX(bV|MOmqSOavche8jn(DDs{^h<qlzf&>NG2+Ov_lxnI~j1Jf#564XRb$<%sEB2FqG0ugwI~bCD<GDzo*?NbEt40?kA-C2KJYx=nDK{5F@2I#ej3Z&}<nc2!2=V49cUtzRfmF!bz#jHNM!FSa64Edq*}ggIaDI1cC+1vtxD2eBtVebHVz?uGA{Av}&<(b~DXxWIZonQ3i-V0xi-EGX5~lpYFJa&j%!E0vcOyQKJ1T{iWs7UGRt(C+RZtTA-(TLMFX&!BkgySu@RnR<7?}d+)a7TBoRct`cj1q9M6;nFXU0EoQwLk`Tsv=FSM}F2!?Yzk=l$#Rh0XDQ(saam7sjk8x5;eYh9Q9fWdX9+T%jFsQ2LusRb8}e)QcZYPB0mHL#x+RU|cw)UP5`L*tO6J0^M%I06m=r4;v3l*+IZ0*P)W`7qBW`Jb`YBaTb_Tf*>nYl(8dJ`<3|8U+-o_Z?xF*x{lFeWih~JnaZ7m`Yur+Y)E`<Lum+s62u|`)+#>?e4kix;kqmVQk}4pm@MmF5{h{WWJfZ%#P!eoeA%+FEWe<3N3`ANPli^kh4w&$R_`8EBB!-(XYR;4j*N+a#!*O~BqYr%B$T_UQ+7Z__P13(sik?w+*?2HZO3AQ#Sbz8goq<+NA5Tkz=dGP)WLKIte_oGs2fOC)dmhqZE;D42NK13;c##k7j#M!&zm|foZ4Ak#nyqTA)sRKVQK3tz{!?M7jJJTt!t-}3#wx~-yln)Wd8{b$8<0JNGrGr?2>X$S>vqHs0Gr(1u<9Td_z(`4##dRq$@+MJ@0F6z+Y}HfrQElU(C@Qbot^VVuO%`sq)aSK~1+4%i>TuT$gXI4XMKcCK^(iC*cGG7nkfTmKr$}r~{-OX+~gooZCi!`HGly;jcv&G<iu~{VlM}OY(iuW-qXYLj>2wbXhpQ!ea4Of+bw6$B|>&9T8T=Obw635G3O^?MHR+vTLc?F577qckee&pagNI#js*wZ^Mv-5*41XzIJX3Q=%LHJAGu%ebZxIjGh*$a9?ohz;CkD9Ty$NLne4|9d5LgA>&)V+3I2pb~M1BWIt?xt4>O}o(COEMPu(Tb|wHNmb}X4l4)H@43w3#1ZV$nOGF@=?UHEF;~Nuv(?lJsQZr|;33u)Mm;w)vN}uGDOgU(IYbzbh&YTh43(cv4piI%WU*<zJ(1EiUG)ZAjpm!ZLHe^Ro;U3L(A((9`)ZugR^1tT5BwRV<DNpV}#}l#QZnE<GU3$+eRqhO-m!h}A-y71NCWEist7Hkdj+pPFZ^hx4mR#QcMmq+Ds-v`UMs;qWydrE`g7XJl?n4o&*g}ZV){x3$|8U3!VZ0t(_9H>)AO_7F;uL>2Yq9J(c%OG-*f5OCiB19*%M07_%Q-@Mrgk!OUiBPzpZP=|9IOSMUcr2SI#JS+A@QG$4*?wi*Yy?RjU^Y?0^&O;F?zh}MeYl$XI#|hk%O{0`J_%IxZ!SRTz&V1@eSsej9=fCzzd{D-LAga70ZU75p;%w+kjTr#O?V*lm-GoKazm3H8w1bMRZA`?DuMlHZ$P{KyVI7%xlq^9F0%++5Xd(-3FHAaSKCl$K(9(!KAoG<_8SJPj=kfGJj17y@)N#3HyqDj2BVW9&4tAa%N$%iBwZE*KDEx(zUV8x>($>V}%sn7Ulm<bIvgpmUXJ(THVu$B~?rCN@VSd>l!@0l;*rZqag=jXPq%o4u4gi9{zFWx3#i*z)zC)c`2)1c0k7i-C#Vj^~R=>MZuFGb0YLD=lkz%(hx9OudXptOT?rv7-6ln2;5C^fnP1H@<TXel5?j>2G-ibiKd^KD0gnv^_{;?1INC)OFDb#4iY}zD{CVDiRPm*D@E?CaG(u%6GxyrziUgoEQ8nzh{^@Z5)I$0p%tU09nm4P*0MwrnczPO*+y3E;g+>p3a2z7_x5Eq{FV8DH*=W0ul@Oag3-%d8^YF1%1pvTvB|}sI5}`kHi}LI9e=@S^tM$easv=;UyuyTVtiDsHd!U+n^PyRc*<{t);#nL2)(;_0s>_<F!VH5<9hpS!7kqjHe_Z#M4#=?dpBs8^rIiSaH0icNJGP6<HLRK$qc+6mb`hb3DB`51jWd*@C#vN&mgvUGU`F8!`X|<cN-&|U-b3oIst7V8&jA70DJR(uV1C<nT!np%{25``Dd71-z`&6NBc9Kk$JkMJGnKg#FnatI|QzUovzP7e&=MI?2qq?oz(H!7|}2r3(_>d>D?+CuWN4b?EVvU&yA|z7&UP_M;xM9mH^RZ5P<();|kOY`lsNYBctjlES!}q>Z@@cac)88Vl1sI4OuoW5Yz5^xayAi;4rmC*2lsvscW~e3$X-x{{FSSs?DzV=p*N}g&K@-0ZQ~{8aS<ZE1hjc>|ctS3pFHJ*+;Q67$T<-<nneZuz{=#M^pfB;nte2UpJR+J!-Y>*X@teTPZ~NrYuxhz(Lgp5^_Zhw!YosIV^bAn4`;-dL_3kZY<p$0`HciWx#=|@v%h;R;5<V3}y|{HfTnuf0wZDp$T>Ydl`<oH#(W@cFVFO6dHn(Le$H!f;p+F;rRhnm+t`5l$k_l3TTiE92&;DHuTj_;P<zd8WL7};q(Au8-TtDcGOPUR+=#Dx1c{bk^pQ`#^pLThsR|2*>rUPA}yOF+^pIX!;jqPr8^U|;`09e{;~}!;b%?{D2=*}s7YaSf#}?eRZE@IQ~>98I6at>JLY65sRvho9jT``PuGM}kj9EOntnVBJIJbOecDsEo+#Lh^5;my?(1O8{Hco)0`HFYRInpmqUi>ftk?;y%=lHhisEj>%v8(Nn)^ea=zPU*B1txJd;>=Bl(lAE03o3gF-$Q6xcBC(Q7AL-rWZRARIg&`%SZ{f;$dHR4y4YoFD6Tpm%HlJe4G``AZf8|j?Bi`u;I!|hW=Rd+xF@e7s%FjEm3VyasRZD{6hb@x7<r)L5T84Dd@hI)T=m93HULoVqct*dB6vpi%!~zMwla|;_5zp6p5I8HtIqo)lf-H^yyEk$J8i^B?Si5;EV{y=V457U|I_wPbhgU291*ugf#J7*_{r@u|^xb+jiu~5+8!q^#l<%Dbs2m)+aAXI`UL|L3VPSEEa?Re>!|Wqs^WEU>13)o3Sub@CJbZ_t4d1JVPa2`jEpFC_Es^Aj0O%9)k7U$+ZxPfQ|=g%8%P_#%$Z=|H~V%Y~;^hs$tNDn84(&8n1G*8Wk-L-ximIMFa?1%@J*$gVWg1K0t%!q^wmB$znck0Z*&}VB4NZbwq4r+(VHF`<N{YDg8Xy@I4q8FkVEp$PN|KjELx8`VF(<55PkVv&^r5otU8s*S#CBJu4;;d_pX+AA)`wzZYs9Y*6$L?X}hI7751rf)m%jSFnEqx~`TjC2`j?rMuV3jO;j!K%SJ}B!k>);j77V?H3pE@CC=d-4y_mL=hKo%>x9&X7M6&`acLA3{_4^P{OLO`T|c=_j8u5Rbf~_v2EMMPTxIfp!eA%^}l?sAcnScrrAh^BD(<*cyP1Di#Zj5)8K)KfFNTKLB<#XF-|#sS(rQd4{XH(7SQ=wX)H`gz+0OqA)CR6E+7HXG^YHH$4Y?O|E_w}x3_aUGVG2cOgj|1Ty59meTx9`o~-=z3+Dk@9U|Hu@ev@(txr)i6&rh*F}kE#Hi779i1*oPW}tD((iSuz(mgnwA3VATMcD<WdjK8UA)AFag)cnEmh+}=F`jlXpX#~??w@{uZFAe-YpuqzR^V#Ic=$8dRxe*HLmnROI>HVFbs)f%2Fh#oVmW^c#O=fBF37<rVP%Si_W`$cN6EDhUFZY5T?_UvGPM{$6BZOaLLU>_whYR<@op)W+`<u!g=F~5W<SIa^y60Mom4whDXCVDsq~Mh<`us|R5zy8&}w^HyU0jv&Qf^!fi*XeGdnb&>zM2=MOSHKGxcq)cO;wXxlRAT#y^kUXKYE`6J>K}$%NjtI16nW#HYw4dJ?zX3oVnC$K%XcWN`b3@|Wt_mR)N12qw#GvmJr9I7BYR%{cBN69aS@FqF!5Z}7(y4dT`fHW85*WX2u2oHo#fAsra**x5(>2ejup%Qh?B$c_*<SzbxIHHB!}EORE0vPXibae3Cws~;Cl(Vv$x!T<mnH4aZ--J5rBUTldgfdIQmh~k~6hBv<Am#;d9gXAs;H_qa+mWq~*rsyn3_UaDJ!7bJo2#IEUTMn+#=W<3D&54r|rBu@g#xNRja+vK>BXC3&4KFQPB8E?{8a**sWD|MZ*tH3e>k`{b*Huv@+P^!6M1k;|R+VYs(k=gqaFpmGqFjcir4_Djl$(H|vj4_Lu_I9fzVrh@!UX^T",567570),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57882},{"Dynamics",27658},{"Geometry",155736},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52656},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",8300},{"Scenery",12130},{"Traffic",90279},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",50102},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6085},{"Roll",6068},{"Posts",4177},{"Dents",20458},{"Lock",13270},{"Ride",23753},{"Boutique",46879},{"Arms",94031},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50360},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
