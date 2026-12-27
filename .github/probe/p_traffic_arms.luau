local PART={traffic=true,arms=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpk2lv0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2YU*a4fKU>)HB;{m||(qn@_AQZLqK8AfF>N9zfI9A)VvFXX}&X+Z!5=!*?&da%3!|~7_e{JR;97zsZvD=qkH(z3#xgPjBr+NMNvHkh<ijrd~?rs%5+k82!@WKjRqPH>)CMRl!66KjD&g!fG@00$?6z#gyCsf2fLZ2`t1t#~bB%mOEI(tu&6H)A>5JRnv$?YfLC_A6m>I3}-5ngBy>uEYlzhW){H^K?g7!abZ$I&~00E47t1jPrg7h6nohijLedQg|~!}!7jkP-t<P^vxfM+G&Uh6f|mcp--$biSTd1+bA7ASpO3UX+HT)6YX<Nuf${XNQ*Tb~kyq(#i!7N~}EG%ClD<?0Ot2WX_bg**?`yz0cpRz89DBu~+)x`)+57%d@|GQYcDNL{_eq%R?z2hWG08ZebpM2{v@4c5fg|=g!3xCG+J-U$Hf5p6|<)Cp(`X{_xiNna?qH`c15X8eW2CzetLm(p!I(M~$Pj)VOv$vSjLD?-KVpyWB($DPB_f%FAh6eYkJkreJlG;8r;af>Pvr+*j|6OuVfhxj{nP>fWD&8{9Af?X88g(daAj%yosKgAduhC1s}Izy=aP_^+>2vejy3ObIko_^n)unIig3*%p~H+Q5Mm0v%wUA!oXPG?_sXv;n7w`$kWJVq~+qi^}wPKvK*!%S%#`4TqD0WUIKzw(Y+fhiC1;*mmK<5|%(AiDn!oWocPFz)}{A9gtCgywa`b<SKx|1520NWp_EZm|{7i)eCK<h%R;qXoEZ(F92kkXyO<(klrQK{sz%t*@TyT7*N2plvKN<QX#hs>`^+GdRmFM<jHMnm9%r(=}M{8RHT)*QFFxr*GjOBL}`~~=5loou>7o>OL_WuJkt|_=SMLssXlX)$lQIN$&jE#zG?*lNC7PvMnE=hxYs#>WZbx5BSz~BDYNG|kjz54`cCXgqKO*AP`In%G}1{q)Lz!T70+(PJTrn~1c6PK?eK~|DhGdJ`U64HXJ=Tp^xChWlZ;J3u+!c3>Roo40`hQz<g0^CP}Z3sP$+vk+loJX*ZTEny%t|xy;6EB_UQlBn0hs1T3zGY-Fqvxb!BS|AVI(c=VOF(;)DU48Kz_afFL;Oc0Z}@<zgjFYM#vXu)m%5X!TAOz=#d9gRlPKaXq}utvG+Jnt~mQ>+a+%HTT;}yKHC*NKUR9zk9}V=0Nbf&fjTktG`F4)#|{(-;lY}uQy|M%MvTl{R0smI0idlb9W|cqvnUASlky>yV6@dU#dON!`<s@ZS_3*8eeQ}=T&z(XR348dH65=&aam}uk)(sy}HioYjef5dfIbqX|-2VOl|JIR@eCRYmHsk?(wys>3^+Q;|_ndwfn!+yWaiBHfw)Xuj}yi>R8{7(ivj2mcl|z@ZbZk16ivD!I89682cUC<k(8urS&Z)lh~LR5?Y}>gguA(i78<^E5`&uP$UwGFxuJbC{A*@qP>8TfMEb&d&A`AYRQ(kw<wlanKAX%J;9NTh3dJ{ORjkS#TdKqp4gGZ`I%LrrV2$wk=;f0uWhy9Sy3U8C?rZzm9U0G<m2~y9cvVn&?B$b*IG|zx!*ytP^=f0Xhv_Y25T-s`k)tZC%(wh>uhdqXKz>at$#mTd@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngT)&=QiFDpf|cJL1V=pL8KzESU*()rN_~!hjIZa$Yo}aprKYeXH^8X5=sZ^P}F1Vi7}LFRbBc?ESF%;!MZ!rmdD{JiDo!u2$FgJ*sCeC!_sV4X5K+PNvst`X2vpH`npZj<a9K)n6HWH8zvI^ZF~>qPwqkk6}syS_$NGH@0f>^>pS*$QC~}Jo9bAwfN9%G+KL|@8*Ap@7t-dCxhpCUX8BzC*^FsT6^(q9q(s1wf9{&>8&v8d`@B*huMH_3|N7AWI4a*O?x|+9gAm;-dJ2K_EU>L|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV$QrgZ>Szm%Q0#vt(wbin+(mN?h5SkqinC?oMxWL|Cx6Cr}u0;sgREC=xIr1%3P)YsYE*7*_TP1PYjz*EA7PvR8(Q)KaaxOR?^B?E;iBtaR7OF(U#106<UxlRy9%77z%;;b1@>5h&C21F~@y1_s>l#fHB|0EJ^sfJFKv!Uc9#WR;nd65cs_p=$_#y<QhusdvQ|g{=on7x@6Bn!dx0{1LCE3|acnrVKIpdQ%j%%_*I#6}I>v=wxQ#f@4sfgil=^b$O}-EAzl(Edjj1dU~ns=QzAD?Lh?Ej1sX)N{RFwfr7np<MKP*zRR9{k6L-5=_?5VLqL|Rov{aW*qu9)3PhUro;WMQ2WD`KNptf^oG18u0jJn|ZwPAH6-4dfA*N<WXQ-7KQ0m_lrH>Vbiw_#Q9f>?62wuJd+NR4Ehh~*u3oV+@iMAIOr<|K!5nFceDG5}#A;TgBGn*~c_K&Xt)t+O^^~wFEPq1iFk7NDa@;vtl!!a{csHvz+hU2MD&@1Q9T%uG)jiSV+NL9()-4sv2#H|BfErpO6na&UzFz$v;RmxdjzT}jo8~rL>168==H&-o!d`~Ccc5j!FU3frcAd9&RJ^KK`_5J#Vbr-qI(X8cYZzZdF4f>#k5+EvY|NN>;Y}8o^Nx*R@ZXi|ZP&~LnMsHxWP_&Ht?l&rjLHy(FEF=wC;qIi#6oi6@?8|`gTb(UtuzzH}oLzWAzg}UvG=bPVj+#Ce?jnv+79^CIh9eEJmh8KpW>e5}9I-8lfR(@}b9nbM&3@^qGjzy8$cHN`Hbq_JI{@so1q7ZaHNjLYTgsBT<+GAPa#HI$XcCx{?!~_9Xkr)~*Baq@Z|VuBTuHmA8wvj?AMV6Kc(vgbq@^=ZCP-X>DEt>vfX~54S~?Ydi!->HZVHTYMxXj8mNUJlDu^cP(%aotYdGd%>S0B7xr2Q3Y`>2SE4uj@o#_PZa(L7xq1*J6uhJog`&6E?gK}NpxQvKGyOk-iBxlUF>ewzy7rer$%fBCQb96SZ(3xifO}-NVJ*yY5LKt=&Tt<2Q=KdEWn>+c0<^BSj5NFN>0jaqXqUXY9Ul1vBkI;|fS~)b@n+AcF!{dmx$5AU#D1<baHt<V$vxFzfgQJu5{vZjB>BMZ^&v0`ouxIYr^KC19Afc51Ua@hj59uX{l?IJi!g4{RZ4V;~c;6179yz)K{M~8=74(#Q3XRV`BW4w+(El`%03Uclv8OU4k@vo-TqnkZX((?UM04@1cek#7^do#dh9+`J7fiE@2%{Cv`vqb`KA-gv7RsTy*gOcioy!Qt$Raw2`Dt;7dPd^}>`#FHeH}8*^s>rD933&(G*-c9@IQQqIIu?(y(i|?mfr3V^_t4{p(SEIr@}xieZZs{P*|tM_Y0Dz2SfBbfwta{LOvU5y}2H@bf)@CZ=xfz$g7uWkjOKmE?E98*dCk0B1BbVd7CU6S}!#`MkGhWr>$E=SWxM^Q@mqH76j@=1G?=9b9~vjo-cE44?y(HmA!7Gp1FTuM#<uo`SF5-@Hn~I=~I&K3DR>1kX@f2ojqzmPP^BFx_@*IFG6&(4UXOKL|Z269UGAtez3rkn%coR%(~Z0H6d{L?VS*QJ6}mni4qhC{M&Q~vycOrWK$H9gLkgM8+;y=Q<Y~lj+z3-U*??dN-rgQP;1*doq6Y@)L^~+ai%l8@g0oBKH76n?C+I4rKW&w&b~xCzV+a}zH+xls9aU<g-2?^G!~VT*RTfJexnn?WMH@2tk|PLZ1Er{nbzrm`Thxqgf0sE^AUVoY>v;lcVt0y(|g}EM_r=fgP!P=1A1USO;`blc>TK|*G4zQXane+riAzIM%uuej||-EZ#`~*wLgtghvkGG%!$!Mh3yl^uj)NW^Jf<EiAUTjOAOr@(O`g$7x$`YEE7weX4Bs116Z_O!}KMZMC3E#b>C)71S_FZ1bHYC_6%uTITD~SFN72%KE_>NAMkdVA<)e=myfbl(=4sn_B9n{igshw+E6F<c}hl1!gCioLh)L(?<v9=d!c##$dPPuL$Q`OU4LA~djT>={Ve(_hP@wZ*zJ_3r~Y}IZ=4|fk~5kcY9aSwGU<ud^BN-S8l(O8`+P3)Q57?Yq^jy5MhA_n2<);7?R>x*9gjQR*D2`mZMpFFK+WV%r<H)5>T%DUKkr*$gmaAh`bXu0mO^av7mth$ql6dBgO+>?<8z1)L+j1yKMVCGQlJpX6f>ENh+~aFz{9z6a1GsutQ(Lb!xfzhC?qWzON<dBEW`{5&y#TD?|VwD^OUnIX)Xn!hbeqQ+q9e#+I<c>F3;^c@-$|cL0^A<nPUHk76C1{i{J=vciMfpi6P=~Tw(k47wS|R@tY>=(^xu-8dcy4*03;bv!YT&22$a3EU{-E&0{#(1A80l144qaEDCK>s%(wozhp#dS|Hmm462wkg#f>YbRm;6h_`i*5pb{R_wLQLrJV39T`A==ae|gp{1>o|V_4t?KKU=$&drsfKdbrbSfWtq4EJ~4swfWcrmO*Pik7HHD@u8;_!ulPwJ*}HhSi-?42eh9Jg~(%+Q%t+^k^!DNOc+Mh@uxs)}2D0wLW!yxcgR&BZ}cMGxbAO*r%%|nrYGBcBqjt^!pX}nb6HD{Z>#wH|v=@{XqS6BB2AlejzeV1x`o8(C3z4xRbvL<>~8zKPD-<`V8jn-;i^CQe%kh92hvfM-@|HFQqkPr@*c|;~hPbj9|OwJ27<L$6~kykfUa%ffSEzu^GKgm)~lh0chf-W_=UGuT@W&5keoZVkXn$F@`uSZ>ra*ELCHnTU@M$RKLMQI0A+wB=rl+Rc0+zvQ7G}<LgXHP55knQzSvmxh(PTXNj%Cw^?0w`y#|b2X69(tZb+B*0VG+L0Duu#R`la8;3TT{f`~Zi#-un?M4TttE||hmpX&xjSgkuPeG)-1biD;zDaqkM<)Imjy+`^chs0lzk;<;u=(c%AQ<6_51&Nz6bMDI!<DfLs7uwhhk)N1fE-o?^<t+F0?Ek)A~I@1SMBz;M&!^E@jgmTXg*8^OP)){9y$`0LO0S-257@>*Pf2(y|9u-K4_R~S^fS?QxO@(HVK}`$4tnfvAi~5i<vYQYof~Hlhu0W9=ho?+Vy<KelZ($Y)K`$j+-OCU%_-1u3UL)Gg$Z&F!KRRje73@(;(DXhSCV(Ax^cvlM?=dQKiR`RC!EOwSr?XfR2>56V>Xn9ZjD11aOa@Il7b4S^i!G-Ci|XQZ7vBF#sr#gAz{cZ6`p3{6BbMvCvZSeGF#<C{8$au1N6UyrS1bfcT-R!in-agK7n7Pfe9|_NdqJU8jAnWp?A<xA)&vaMUi3?F0IW!0v=3&5|`YpVtkcclsN<*8!*n{nmsVI8~x4W?L$wh6GXQl6j6}OK~*l<kZa=(k@5-&8bUln3<{r#6QRxXqOG}k)Ga{WR#&hbD*x1*Lw@=4T2H{_8`ReKtE)=V3i(ga+zs$y+q6z-oO2QwsYgpg;FSMCNK}7q2MrFJB6+oh^{)U;4oyxkRscXt{7cZMjqPVJ`rv5UL7Mk+xa7bb#@#G2L}!Mn*}q*)2YOgi!gB9zLSLZ4fZ^7DdZho9WXa(Zyrg5Pz3PPKpqh8ZZ;yW#5(RD=4#nG;O2`(PF*K;%dHHL$jtJgUH{Ak7C-H4{&KKiT$tTeVWghV<g7azzWzTbsdL)S)cs}yZ?b`O4x5eTC{V`1Yndhx<K@#JgrxNT(N`(Id!eBt%%IFU9gqP`(V~YKD;4Ko$>&lZo966AmztECH<L0GYx_*`$%!K<;_>|uoLUa&V^)V>TT0=jrnaWB6vTRKDTtCxj9f42y0)zwmU`yT<}cd$<kXG7<@y0{T$BR6bvwSH(xI+>M6hR5AkfXppE-6-gqV=W$P#LGATbjP<RfdZi2N5Iu<t{o`xKx<qcw+T8geHE8@*2u<iHiwP(WFl4LbiC+c!_Jd&K-Poyvv&e!|3f&4)bQ8gA>ac~B}~eS#$UJpweE8^Ax}HIPj3*7i|J#sFEs8sGh>(=ovS5uD0Y5}W~oZGl{xbMv4ZlVUg|AixJn2cEG&)5XymedY&n`qh6AKs&E5#WSpjKM<B;?*qi)|6c%Vu}Q_`{Q3Q;So$<3lxhm%RqxThRYZU_6YDFBi5k_u`$Neg3i(4>nkNb~zNbz64>Kd-fa>Lnd3qG(4YaOUgp`r-36fQS3*T#;B@4*L4U0{<$?I^7(uevv%NSa2IA@1vbL>D2{P{|sKq$A?)Es1?Hw=Yal}szHmCx|p{Ws{piaJ)RHi~C;VgcehSNOz<ujF6|uI1t8T3=Fgk8$xUj$KNTDdNqHM5L4aO#r2T6a$t~HI_erfMO=|yUy_WAW5h9o+K}+H_1((ueV<r_m^bOl?BFXSm%S<e`uup+MLBl4p~-NKq_epYC#~sD{39S0Yv^n4!P{pkBiQ$tL~IgDe+2&Jr*16qzN`yOe%wG<U$aa;QH`!#}AuW`KNgRt0vyE5=B-XXHuTrF$C;mufyY7EZ@)(^Z2psQJ>FHOg%E-A>o1iqJ#!!r&Nk^7Jwq)rxjbo)l6LVanh*>hspQjZ0BcdO=->5X=Fe|rh{<q>&Wb)aLP0H!eo%}41H6qgNU~lP+l9{vq?zbl~+1lH)ODV_WdWHi<MWGOeFfDaCdy8s+~M^Mb_DW^XFTFxfA_}3Pq3+lB4b-Aq78#?2%(J1-9O%fNc=1^mb=1aNI{*(`Mwl*lBF^XSO@lY4(3c5pJ^RQ*RTUs%R4{*?bdCCo|m#M5wENdmeRBwh8?CGoL(|>X(or!NA!X0v?~eA%V*i67~U|&Cx*DrFQEm@Vrv2U^p#`xGdub3zt*|8$pKT!Y3v)QhFG$i6fRMJJ}k9oMQJ!Czy;6G>H(i1bpbCBQ@BZs2|!itZ_^%6(YQSA1-WeqiO2}Z(ciS5|E(*VvqI~Gd=eSSxo|MpbobG_TI3YCquTsSmYf2MbNq+>N{LjN#UFnFl5@qDKP8}^LmWjW=hqSgnusIMFzY&k%Ij1(>doh2b;fPD}+E(#Fs-WOPuMhKz_Sc0<X?;c}zekZkEf-K2i0`jA>bPB{~OLxe!IK0e0wJAbi#y8PEY$ST5*GE;3RRR~B}gNbcjP%7SYHH(hutdXwyrzjex-hSj=N6UO`P+@TEt)qeSD0K}va-^i@AFkcD)iDIQ4=9TpN31p@Y3T6cK`Vi><V3SF4R)Ovp{dAosa_v6rSg!qim%^B}BF2woVt5+Up~-&$iXpd+5sH6S?={aQG2~Yo55bNI`wl*0rjoBmRJR4AqBz9j-iQzlvt)xy3w`%R3V)5~xkM~XjGF*R6-H@pOxf{2#)$kX{E5B(SY6+q1zUu_Eak26i>p&aa#k6urBw5*QWVuTwvC7hpOo-5)7VG^0nz|PW$dTDt}$U>FZ|jpG-go>7YoWIRMEd@7K4hM8vJ+TB}+-wUfFAGg_JW#1lf?<C}5nL<PSoruYHfq8p|*SLtl7};b~I-mKE{PlUdkt&u}HfW!7+or31IdIO1ePa}>`-#5nY$onR;dLbX}{zA=`GNJ<_sXz7>#Er|diR>j<j%|bs5FQeeh3P@Lrf4?$@0f-XGC)L^NlcRSGs0<nOTDRW8DJcCFO0>Mqtzz%91I((6#}AA)3cX^9#pJMvv65a3HS>WBm06g1mnp(0UQ|SBb!KdwXz^QDi~tJVh9-)o>q-I;poGQ_NT&7?PI3D8lT0lyQ8p1GJwXXHK8mjLECc<16Gt;B50|Bw%qIC=pU<5yOxxVI3^Frc7=frn6i?Kx9(*;yi$ITN9R}+;&4(Z9mLEOB*gYYG%=mf>g}#`0fK?<OW5mrXBJA7xUwrfDSq(4&G)uYuFP=G7zo{=pp2-bF=h0(=cEvE%vhq=(t++PHjV%dbc6;|dNrS-{=lWS>Y8hV9MP~16D+=?}vj<YE;q8_2CA$OnEi&I*EW``7KbgsNsd9#-wa0}6aL<f!f=McstTg6&-p369wM3fqq4jh&Y2bbKk;H1NvtP>c%5qZ?l3cpPtkAMcwtgC~if*nTuP@waM8*_O>no$jtcSKaJ2iuC#rP{;AXY00EC@KLk+cCWbXcpEc3-^PDBu?Wcz%x>2i{9V^p!7&v8jCF8f_X9<2<<3kGY|&lkJwgr~amhOY|T0t{XETvMXuTe?KYa1TaPV983!DZg*_LJwU+|A;ocU2yUN_7%EaIO>~R!ymWmdI+RLAdSf_2RAA3Eb%v7$AP^sR8SdPHey{ISs%z>V6h#)XUN7i!-n^y)aSjYXcJii3^}S(yMWYmPg0;^y0O&h8Mi7A0G4(GJs2jTM0;a1q9$SG~Dsvnz(XR9|j)yEF70L<<$iO<w_9@<3`6~x_7hRuR#BF`gEBBCZ1-BZMJbIuk2qvEK(h}>Y14q_myG8#?cFF$*8)R7~MwXG#mze2Z8f3WOuW%+WA^2aIE9vJELx)>T)baWxg&E?Ss!EEQIZ1(AAr9q+`X5##oNo}-F9Uc`hKmaZ5Jd0+r%8`1;)#QAB!YC!sEI24!4|$eK%MH^w?1HTK$H8J?R;+C9Vq>#62$C8+mEq$k+y)cWh9&51C;Z=tD3xLr^Fx79td-15R_@w8t|tOBCdOc`>h8f)X>o;pvE&Qe36b>@pU*O@Sw{f*_Evz-E+2JAQRAXr13|Guw2tg^K@f$KyO!^)||cDZn6yB>32N3VMc&djR_+nvK6!t9QRhs24aI;@B6%}0&Rf#P%5kbl&b@>Jz9ZK=Z*En2#7Par~mN_o(`giqW^W@sN}L`&pzADD&<1oK<ykuY%~dx+zf2Rn5ZYl2U*yc`o81}>F#2}OE&<dxW}swWpMwct0s)V?+f#%Rz?&i`fV|ISGUf`cz!iyYFq`7K5;MQ0=ktFR8z+gfNaQy@cT&gUv?O5W;VC93MYm-g-ly+V-i0*%rtvKyxG=QpxNNI+jsCCLmOHrDZy-`W94_KlonM)YI;cWT?6Up==TrW`~QK@6|-Q+P5F%ENX=>5-CUAgZ2eLe71&nsI}-^67nZ-3iXMoTnPFGfQ)3W^uGAA&$-E0uRgIKu=(X{hpwlp9#d%51&A=tK0xEKZ*U%gK8p%0vQ?)zCrzW5<{&=V8p_W|Cm|Li732-ngt*cCj1@GauA!OBR+j2~k15{$j)|_J_L0JmreQ7}?ii_KfZDX+2bSmytu45Ha(NgAdB*)muN;U(RGXVW46oQiK3?3mkc6Rth2=r}4*hqQGNGEQxSkygsGh=M8{Qda<^{ZJ^4dzww2MKaIrZ1LPEtvrK7s3Y%YXm{0^pLxYYZxX`n$c;N_}1&s9k35GK~Sh!2;mfFs(CIN2j>kaOA!QX9YrM9Pv%XpM_dAcu&#oIwjXSQuttJKd!3%}8{WLRQTS|bBP5mC<yz%r!M;xEIJ5w!WtA&aKkHA6)B`{h0n(^L^M?>|!Yg5NqjdY0gws%YC#}lp%14k_N8sTG!^Pp)0I^*DeNRQ1Gv-Hrx6vGY6ZMXOo?5HkPGFcJi=tx8MB`igBQ)`Gkyy6j>M}iXPih5W0}l>DhB3DFi7}k%z;*pdTsCv*Y2i>1XkpXcZiaZR8d>zm3c!w(SxM3#cKt)USone`8pP#b;DKzO00*i~a_zWoTtg_3AhIib3irZ0U-&$Vf8PsEOiEw}c`T3Bop40o^^(X4;FcsA9Cn6=d?1s4zvzYr>oF4-vTeylmNoeBO={oY<jNP5&N((&?ZnWu!N>ze5bjULpEkSB5`W_5AM)Z7{jrtl<DiVlCKq;yd_+8K<f+Xr@3j|^BI<&yg^~V2W*ol_Xfr0`$0x)x-O~*h3q@d_^N34TW;M$W>+fzxega&W6G|GrJSX8psdVr!Z!V5boMZR5uf%ew#W_;r;Mt1<_tK8LDO^!e9BDdLqEP^G4H9BpX;UfTVb!RaAkZ#30hK*Ag?QCDZ1TD#aBfpuTBR<4dz~BSpX*VR{a?xuWWblo3HW8BbiUdj1da-wUNji-rp6(g0F9do@{p**b3f}~Ean=>h>9G6__{1(NhgK@;C(lyCZ|Mqhcy<Vdc}}q;8w57(}*C+ya@~~!~m^Bo}_Ix?z&=jJH0GoU^dNG2;(phZI*Bn)Rr7}`<I<RweEaB|1M*cU^1p*v5}yHv8ER42!AwgH9l5CNpMC;QYRiOB!>|m-qSWhuAyMPp**x|M>@=U=){)@R}WZIB7vXMOgP$8EAr<-Bn``e`^Sa1qXNB=OciZ(qpXc9Bt+vqMic=f?l2~*zyVRn^efVulpY@C`S(Xtf0zo(DjjLkE4r1QrAxEo))n@<YR01jk+~vRKWd%8iU%e&+>a(wKY4-)uufbDg7mm<_~0E$Cq8}pvpS%#YeE1?cadV^m+uJN&-V49Zo=nbg|1su$qR%#Zt;Vk@Yvon_@-%%2jocQTLNblrJxogHGL*d5k!n&r~LQu<Cd!ktWB>>6L;Z$tn1r#cT91g-v0F=?Ire~dMY0~%e%L+k;=x4qDzEoX?q|vu69A=?HS1cS5Iv0-M*}thWnIQ*dd>WHb4IB*c%hEwQj$al(^V_Q}qqbyfO^^d+==5AqeA)3%6j-3!2aXHxCs36%jci%F&qsc%1oH91Q}%-UP0jJ{=LEC7=KSS5dz;#1l9_*4Wv`(q%nM@e+Z~n#q^)_P`}Gz68RjWw1Vw;_227>Z<u(m<Rf^N|JTBuB{w0GaY+HiP?U9eM71zeH6BH9c-<FKVJGQ9yo+5DM+7!*aY`UD4}85Z5N-lM6srD@$zgEEB7~l2Gs{)C8yr1#PhuS0(1E%-oqYkxilNcI3dF7fwePN6}q%>16CbQ{9+J|GeW1ZrJrgtsS&(rKsDs{E;*(JsYdL&9GWxcM!vP3A`yI;8%2)%2%7GN$5FT0DD&fEWz|{x(5PWf`?tz^py~XdG8(BS4z4R&h|qY%{K)ZLXjVz>pRJPNA6zA4wFS5w(P2rW3ZNeW*OhP`23MB&Ze{Zhz6AdTdPOR_jq_04I#_p7OT+-Ye6Oo>$=4xEBKxu*Ad(}HCuIQmPAtcp&01mX%$}BP7cS1mGxdA#ni9eL6}*>h_o@rA1z#y{Hgg!znR!@97;ExZab(p+9GHAmJN6#?%{8iAPE1^-a>Z)hH@uKRulCOj)#=+Uu%7v-5z|>8LL-K)vy4l;kL(+)?5xo0a5~nnh~sj6l13-BEPR~|uvc5MB^L#UN$BL-Kqx0)siW~31`5qqWcU4FmxKqz)=Y9dXt5~>jngtyS7LR;3+l|y8jxJdzmN!(ATx<xonI)$TLQp1*KblCv_Gmv(r>%Zkp11}2>9)Zx!<V_&!6-E>u6h#2EojBjwmHN{&^?GN>^l(Io}q4f~aQCiqMEenyr!anjd0SN*Rd7gA2D}36vbf?W8Bq0S#>(DUj&BIZ%;M5~;=dLDMkqi&%#bwjYoKJVF#JsJMfQbYlj@$82hFm2O4HmOmwU#;DKW3v=s)h$!t1V{}H_k#T#O5I+IbIy*;UT~WYT$liYEKr{eh-jzkgZ}d8FvpE$HAEr60B|Zo?r|^`mJ?S01k~8rN#L1d<5w57{0avN`{l&hvfCaQsA7aS1!(~1H6r=IO*hNS|)hndbCSKCly-52MQUSeu@@?g+J{agbB(2{xRIAIk5cdRIhHJ!IuEhKkR<;(8;Q06m2Fd^QsF|6Pogzuw+xpMPmVq7gP_`wqw>l4ajIQ`(=|8-L%z6erL*|V%)yiqi%mIK9om&QRGjIUp23K-Q->mbw#Q(h)(mySD;E*v0$||t=ju;)6L%lc#;p!#QlNa0Ti?b2wR+p5-<ipE45ZmvpkDU<u5Bn1&Km1<paue$8{$@B2A641qg3Bf~`yOb=-4<NS*9HBjAzR|zA2^{gFOkX0c*SV!1N>3dri1kZEBHpv#im2JQdxZ|;|UCnvJ2>ylRt}!2(t#2<Kjy5GQE540MX5%C(4w*f)I=-0z;q69Gz)~qt;FN2<OrJseI4Jief6CzqWF-@~5wpdLBygn`pQ)y>G$A1U?)dY@?Y{8yYchd*XGP&(q}2mh0v%#8W2$vJvq4LxOcpZ31Q$C>lv#zwvE6;30F-w3otEAcxiHG@{Wl)}LHsG;(^H+sm>OsC9+wWCVsfhPi{JCnTf*`90($jhW&*OMIh7*%v}z_ntItqhGw~TttVCOaW}*GKsEf(U)+5j&TWL<~oH86!cipQ-q%ctfrqpwCjm>TUv*~4BpAQQ@D2pBF`eK{i`<Fvad<ezh**za5qVEFyGFQ=uf?wgO>4Hv;jJ4uT?RG@LLQ~w&`TJgYx=9!s`FZaDOaz|J6YKhzW?^dZr=a(la(GiZo|LwsH^I?6CvMg6ik^bnO6BJHrb5Wyt&Iv)2JwV6GmWu6#O@`c0@anWYnMPMts#yJ<36LZ|x@h(XQ8w?8lp&1$^?Yb3+w3CJ0?nJwZO3%GJHfh|0x^!;eN+Yp<3#Yi48DL>S)Mxt6FNyAVIa+P(*vIuBqyb?!iVp<knG{zcKvXwf!>Wx;q!Q4!Z!2__d4hUkGkVC1WIQQR`oh0eR5ZITzs!zx7e(*v!W68Ezcjf<b8|l0CTb@gy*_6bxOKnfKjI%!6Z0N-g)K3$=cj|jwvyN?M>K0_nilQDfm}G41r&zDfuMP)Q)^DT|+Pw-Z^lBqN#2RhBOk|*1DEOu_f=cng9Oh+Tb+W}?8FUjyXX!>=Wbkxpp<CC?FgD!%?aDK=GHB?DSo#6n>dmiDILL2`$AF1n*#=~rq!<o>cBgF48QBE>AD-LVR+dk>FIVZHg+*cGyIMZ&YT=sVW@k?WnoDCg0fWD#G}4om*`<DiAs0c1uwzl1$sk_s_95Gf#HoUuC5Og*peH_!49Dn{am&(ac$PR)A(x%yt_#uSpKpUP*$rA{7*4AV##f&kB$SBvDW@Teq+Q_lKA5gWiq&rrej*50&GR72ncHzSEo!UHh$cSO3>r5hC2r9v!56^Z(2|rPXF|VeqQr#q_&dcprstf|N(M11U+?lKsnnee=0b+zP4G=?0oT^_oGmOm%U9H~3n&y!TZHC21k|TIF|qRwU2?K`Gg@<TJQ`gqQesB?_#CI`bS+jW$D<c?BTVM-YHDQOI}>k1X#hN655Np*>CccND(sX7g53(ko0elRt-PGe28j&p{u9DVuCSKVc|X2QM%NSm?j^OZ!cP+Y6pPjB+Ei~kENI5~wskCuy!;7MbMqO7_z2{g!|UemXWPT-dJp!D*2Tp^-*mh%u%f@4%k2CD8ta~8(@Gy{)m80Yz+76uv<?Y3P#BnjZ28ckJ|;Df3qwt9x~J>|BQk~^C$D&RyhBfJ#N0l%J5K+FWQ)fm&*{5tTHLRT9o>!LqSYnG;aZAN`^!BV5%5u)?0F1MgL01sRni9<cdyUDMD)x}R#nz0A2EA|M`nHv9y_eN3s_S>_M&isX_vI4zkSJX-OAW<PC8+V7?@NJY@QSAzy=i63X4G;&?8whL_5IErfsHor<%u_bgFc8d-ht<Pvcg(uL^X%{3~+G&ZWADEEN*o2ZOG+GwCg!e`7)I@rArui!p5gJ{}0yLMeePzJpLWM+wMesHWM=VrZOmtZaDi&@l7YaL0sj0VG@oX<-Yq2Zi%4=NbXyu6ae9{QB9>E(<RiJMx0=62q~Q%vxrp@3}TWELJ;mBhvvXK*4o6j9-b`Zkm{-i{I9%jKz#14kLp0`74k4k};LoQQ=TaWVtdL^<f#<gIIZDE#NXCU)w*vu?Lw5BF{kHy;t8eZmb;~TWyMZoB=h<mUdoTag0>xLQ6ou*u|(c$D{InQl~d0>m@RK;SAbKcq7=pi}pgVT%0T51=)-KxAz|8$a?XnswtNDI(G~2eysQNUchrkZs@&AmySca^q8MlGx<XJ1Xb&4g*o|h*6A+$tZ0E%6I#lJ|AG_aME`v3H-RO-i6=k<J2#7@(-%rskda%dVU?2u;lKnPw*DuHk@u!Rk4mm00FkYJD*{-MD3I%9hAUCZ$JRzB<Rk3L+rItWNwlC)+ZA6B--#snMQTeUeyHioDrT4D4kjnU&*dD_yPX(k1i&}6TI%X4NE#(v2^>S*bhb61?Q^x9Ur6JsBY&wNb6g?JQ*%WIa<C5X{kM=zhOjl{pVpIb3rpfYE?PC}Hd3(hao_hF?4f$f4gmZLC*MV#FiOFg8OxJVn^DZF{MJSojZNx671A+zxq4kM!6%Pfjvsy~sAk^<@-Ca=nOB4*Az8Gi{%&m*e3vc80XXG}-|s!Fi069noy&JSZlUCjOd&BXke4K5%%koLy1?^Pd2Ke-2ga_TxwvhRB9jB^GfNom!`&FM+vgV}l6V-@mxROpjEkpu?jMzF$vaLw@QR<M3R#!`)sOaKkV$IEVP{F&Gp-Ka@23SV;!CMz88xNdwLq`BGIuOdb&fpYop5)#76^^L?7!Y63W4=ZuK!BgOGeCR*!q#Q+R_tvp27;MZKLB=7t@SsctGBkda}qP1*J%kE<z$}%ly41q*<D}2@`IPLcfs1%kaZa*2VXcA^iiNfMf@om?3zJ9JCpZ=3WQEW;-*DdpI4ikrK{8LBV^$9~i&YR}&qWwc1b7E=koWd|THHLl-c`aR@JAJ%0dI$jFWT(0m=8Q(Xg{;WaDfjL+fP@c0uA2aTSYhcFZBI2RgS-atK&f#gn4FL0iaoXtPnAB;1e0~KKl)2bczK%o2*QJ9xpuLr^npdeHsCzVsyNXk-rYsKVT9EizuuevIXGEXA<H*_jPj(vpzkSfYOHyVtVS&fnd`yAdTVDJE+Di@NZhU{KjNf}TNoOSsq*ksty--$op&(ygC{q{LIc!xr88@q&pD0ov^f5+cj_Fme0Tn+Luv{YD-(}RSB+yl2pE1|=OPQ^&=P1orXsFf*<Dn5aabc?zTIbeQcOpz*kCcMPY8L?#gLUR_T+N{d4a0g_CTzf0TOVXTRCa1aKZ((khdIT~CD-G-Fhp}=u6CZoBDwN(pE^aD3-x{!B@G0`T1aY&mRBx-+(9+D@VML})(;jrfz|)Ex(v(6Fg-4=p*c4c)Q-lslTYr?SyL~4{IW;T!Or}uq7nC#d)=l`oLRTB380zmIsvC4GJf!~!e}PzlTF=x=Jq~^zE99|C$8jG?6fc3P|LX%o!0z4w>p^vao&TWc+k}DT`t`hEL!ViLC7P7>i5xEfMJk1eWX<feZ$8SJo>OItk1Pd?6#!1T(!ki)&AnN(vCmFga(}@0pjs%CYH8^mbyI7D7<*c+ReYb~kUF)vbZ)@65j`Ya$BqKJk~MD1$D_BmXhe*jH5*BY2+q7Ej0{ZB^Og->XWhZFrvOA|>P;SGVcGwoG+VUw|HTDeecryH5Lln@*18RjRxObcjBXudN~_z4)h>mD_C3GqM~l+J-B^_=-H7?EpZn8xodpjU)00P!C6JTfVw2_40gWgF8n1k$Y#AG!$X&+><Hw7926LzwC%e`MXCmi0Zg4ntV${g0_dg6fcjWE0)y6V6eHM3%;>s<+XYt5da|zd8dq*vDta0Te8Xd*YeqeU~(CTWC0AL;M*qu+rE$Km6znffPtcx&eO$Gwv*FvkaUri<tvWvmd^tkJgIu;s&l{JFJop>Cb%*fyT;s^$7VKZXHUz-aVAmb1m#&XziF5I~$qi|}AMqvKVEwY2|!N<cgHQ7BK=b?Y~>vAY<Tk7AmR_exzu{ee?6u@pz+|lt~;XPH_xwz;X#K6~0kA15_Hp;{3b(;K43|8f2SMjl3Y`O*AH3g?PC+cMOqOn=0n1vPbIqOaa{M;4ezlDfghX|1DM@s`1P&cfUwFo;Tw;u&kA=ha%XFPw}n^ac4@(toEj)h-wGeaM1)Nd0ltK7T*Cvz33)5t7B0mEyPMDbRf32cEs;WRugl^`zx8sxw-0l=4Bc!w*0NYIXJHuhdwWdvCi{vjGBo?K6-^C<`rc_wT8wza3sypdI-&=N4$m8iUx!N$GJCd5ZMn%+P;>j(CnP6@dGG#;f{5aexueS2L(j!925*pxdwbUAZ5Eb(qVR5poJ)GsHnc)bkyx^EmfW`6=L9^2YT1H*KCnTK0&25o11gir|rp1;`c!UYug%FqMh%|O)%IcW&z8X~%GiF@Cdsk!Rnxj@QZ4jv$N!&JSSDr{G8-1L}<%b=C?e$977YZ}5qJfO(K@kk>{pHxM<45+A9wg+$+=B*KA<7OMvmDI8|8p%@hs-fA#l)*BwpGPWx>DgO0?s>6w%KZlxjsT5@JF~P^Dfp~@Y;mv(6F*Q83Wp)SqZI|IlXS_!dLwe8ml4bVegm;F&%0gN!-db6TXFId7VK`jh@i#1pbjQV@x#e5kd9BbO2P%)=Kzk%mZs>MW~J>JYAR+Z5jk}^yvQ81Jhp!RYGFtu85L58aX#i=H0mo!69<ni>r37@u83I?VeSH&s=ig$olL77yzN-qU0)_e`;!0i#{g^dr+F3bISxNWQ8~pnnF3DwUw+U+1^_be>TZ-1#VjA>A0AO;{^WXi!fEf{r<*{zsS^tA&w&$ZRi)+jAZf+;6Vd@!YC<F>g8DA@eil6A<Mx%)Z?xGaO$xiw+9G$vuj=W<8<`hw9Cnv#mJl<W3Em4T<&Na8Diz|i*e3G5{40Mae#%gxGLe3QNsN&#5P3mSfr%#p3rT9k(i!3^SICIwe;pE3CWf^RtHW0UO8G!D6|02!y{r<5t4iHLjmnC9N?>wBFsGh&fn2!07KGd-^qQ37he=Y}LXiN6+IAsNR3{)199CSbOK|30fwq8j7fj*tuh}~rdjAb=(B*M?-#A19dfRU;C#w{Fd~x*)-!fzvb+IHh!VqxeUD7*^ZS81S*J?I`LYp}Unm-ZY>7y^Z=2nq=vu2jh>RQ85^2(+icfXjI%`9jKgqs!Q`X^P{zB8o59#6U=>g#xUnc!$3M74=r0}Ma_SU0P)7*JNzkJCPc_aXVfNjoZRccN*dB>FCk+NGn5P5yb}k|Ixoku@@<yVSm?7pJVgtsI6gtxzK|Bfx@CpK|!d1A-7`eh=P~$vR5I^h&-6;tr+wR8weD@JzD&qZ1o}R)vlVW!_(b!b)Tf2WzVb8U*CX56+OD2pi%YNaXEt5zFdRtC<uWQ1iK)+j{HDmO}wO`AVKTx&Mg8$ZI99P-n~G<@j`$_Ufnhhtl4)Y;Qx5J3sonaOtnQmxo<Rohbr{dtL0FZd6`rOmTO@T~g_^0{0-n6Ag4-WWX9N9kMmXHr`=*5A<<(2&gZefx|PwdDXY+mw&-&lDj*s#2BvX&u1ujjbSseRFo22J_@rMt@k6s!cMAG5na(z6U$EF-j|T_sv#O@*XUq8dCeCLYfk5bR(?@-CHwoEJTB5n=2R5G#zrE!pmk^$6ge`&auqCaAO@i;`<NdUKE>QUohLU$y>|mPZr7tPht9s>XPCYo5~vG+KPh#O^LoHRL@y)gSRRJ<+vF)?(E-jv)YGC#lbBDz;ZbUbn=X%a6K(8y>7Vph%79RFbXD(>FayI``ADQ}ph-Xl^#N<X(DF^ZLOKE!1{sNsKHo(eV(k9*KX!Dr*WA&6mEm3m`5-ns$Ab^}PBB^F#`pDFXwQ^1Igk|vN1$6Z^6OZzxb&Y5i~dG#6B+ezx`9Hr^aF&v-GcY5GIlhBj|9iG<FMwE^f1<LShSMQj)dON5~Hzu`8|@bE*m7$v3%$qK!&b9Oqn8JhGe$I?e^FCq<%__&m{`6aY;aafZkiJ4B>nIrAF*k#>eW%5CR)Gj(VV2M~;mQA%S4@@X(5fv$!trQzfP*3*+oc=iKU-11^iGLo;hQH3*mP?2J>dBesS`{a-aY@irhmUss6AAo_<EKZ}T{P#*I8!O|5GD5HJ^JxK%kLRy36S>jI1^((GbvBwSx>9QV}97ln?<LuRk@f8EPCd5vY9q4Vxg0|o+l9=?qU5)Sm(N-alY*kG`MZpj=zY0pB%)Ne(4#h;ArWR<XcFeQMD0BcEq{rrMuYQJ}nGM83KYM>6-JLggrwuAsSO*<q%E{X=Ry$ElYOcw_0QtNHY&H<}*~bdIgdrw@{D`?vVt0!5<|!}!BTM|<MStMZ=gx{r7?@_1vRSaY^ZCUSup%yAm?FnR*a|A1K6Z)&gN2y+E@MxIyE9Xc;sn|?x{z_UEnvqb;5<zxzqGbA18j)OR-wgW!gPeteV0&WnyNE9Ku(o*k~Z1oFrw{aFPfKu7AMuL11^#j$()h%rcdwofYDJyWU9F^-4(9;oI8T`Xlw@!?*&Vt!T4!qSNz1w;1{xpd(F4NxEa~<aRmhaU{QRlHi;R*sbOA5Wp6^nr+}7l5{*|zMWJ#Q*7W2XrX@fu{qcbgBPt+QJ?@&kn717Gr$Z9hxCga5$p@hda}3MHGLPEwFGk4kxP3Sqf+pWaXS4QhP9m@^HIlv*^i7`^8S6v|qpvumN^ZGBv5g$oq*GK_LOG#Pt1)k~c2-6zbQ`y%{EBFcW}x?xL;<!93J<Eugr>zy2}f81$2AuW*G_%G<c9~Q#7xlWXD%j!B;QIsW$@fy6y&9bxrsCeJ4pAMN*#t<b)jVatV;qThf#+fB3w2)GWnl`0K}F>8;KnK2+D+U+0W>(NK&*%314Y$aU!q6+06lhreP>F6F2;}glUCbair8ca^szKd0Qoa-)_}NaB;Y~oy&5Lt4w<u$-!tyGHrx%1@#mtQ0^)`kcj>FKUk?56icOVj}#Hj^oPUy=9muI1ik@Tum=7j=~Z;4gXLBqBSBJ2Kkq}BScm&XV|*1)B(*+^6e&WKx&Z*dtr53c#QOF-Zx~d#+&mGNY$>1;eP$z-e>1wRO2H8IISMz{k}Y<*qs67#FUVHX%h!rP-P2(Uf7}ct>o4U76z5XW?(6r6E^Vt`D*VBcK)F4X#v_e5&F83z?OXkj?NXqmWCyfd!0Uv{{Wk06;ziYMA!#R+hi}6Yg)M|H7vy~^Fb2_pjnOnfc0}xwpB%^21GHWo*LedR5SY_LCD0#gE8!sN^94G4OauiHH4AC@nNuMknJr|A5LvzqXC`0P<tCDH8bMIF<ENCROD)pQt3nR}I730_Zq|%_z~-j1b-YGNTA-4AEI>&TqbwtT<XBMaQ<B21g>#J3kR*!bLKa^X!ZV7hj?!{31m7dgPsgs+2E<$e3V&D@Iv|nL0RW7iI)m1Q5k%kw+^C1u*Gc*BfB6rECfMd5&esYpJ)s!oGAU(BDW%9SH?{2>ZFK-tS6~7{0Yd?20cyFkW2kK#+i1UQ=!_$`=B?9<kKsStb_;rE1o_WEr>wCV-We|=TAZ(frOacg;LRJ??&WOeEn^9?5kxN##vILSIP20;7OGC=!9e`lZ{ES(>vFvTOy2WDg}%$-B(Lr^W5-}zsL5XCu|DI%Ug++L8c&1S1YJ~LZJcS2^7h8=XOCXZ>1DPplwfJM?l2(A;-Q$s{E)L5FvD>T?S<WObD?`@zpf0|?6r30%x-pnopP>*b%1Y(F`@EIupZ=aAm?kWMuwY^`2mwf$om~q!?*69as>-i%B{lPc8&4XVlSDh#%8-6TPX4^WHCZ4%hSa-`>MFDpL1CA?=WhH<c8t)nx<9g5VBVu?8dsOstJrH(Mis$`VK0C@wxdK)5z}~8~C8+abr=#4x6!8jE+X{sQqnUzIDFYXj;_C*-Cw*L?ZRJbf%FG+iqG}oyOLxJgw6KO`v7~WO?-%ie`Ep<gStg0Rhnfz<`9QEL8c_!gK)x!UnlDQ^vmSYbB0VK#XPUv`&YU<kxM>kO#>$p|}I?vn1oCWb(e)v0_9d&tUah>6W)2cho$U|LMDX?$CW1x^>^D(S2u(8oe8Qo-8`Zx>9ds)=Tv(p%L?^44Ikz<|=cT-80&0c%#X$pNPtP_r~g2S4q-Swa4FOZwj3?%{X*+7Y4`rDE0W7me|!z%QHByS&#4eT%SADH?K8ELj$>YVzopbH#>0+TVYqoW@hX2H8vTWXQ=s2_I~+QUF^+9Zx6bL)A(ySz)9ph$>}v0Ce-UBCU>^^TO{|zseNDnEo0caC+Lk^_bp1rDdecDVgC%TXr_|?tMIMzYP5|q`S>M^{{az$txwyU-5d1QpW3i7tPsVpZG_SC!3ZUbuFsplyXDg#)^Aa5aa#dGh3*^nf3pV}SFcsb;;N9fk2ffmClbb07C;Sz!GTe2$>rg|@O(lW06LuTkV1l=``w*(TPsqu3U6@#S?Ts$N=ka@Tz1-)YZ&*tA4RILIJ{sHVse4v-~O%XZe1ZLMF0mAkKuy>gUCp0jL~^>-ReH(MrXBBV0-EwyXJR6Bn60R0E!kLQWS+P_nQ&Ek2l_S?GSC7zb|XWwSafg-KTTL3JP=W`&Qp-G6xh)`|Yod1(c{-izyFvz&ZB70ZEnN0dv4E2bS%tGcb_A)UzMIj1WQ$a}R8l<tmIcJ%25>WYlOh5?v2QEb(Hp?7~JQ4Rl13Ce0X+^iD5~^3c5;b7*1WMKTdt(!_dUR8>+kVrpt#Mxy>6i7XQlqnx`c(KQ;GL}_wK?kQ&EB4bP{&vJo+yHbKJU;Mtc|91O#%C9ju$QjPt)sfo7Bm3K?Q<R5JVK2CbQbN}hl#j23=^PpiI2;`vQx|xhG8_domFoe51Ozf09GeacA-ycFeVEh5M92#xGEF(<Rbds7greb^E@^TfluJKtk}492`=HvZZkGR+%+duLQvw8&00SEd983&02qXXyt_=;~#6*(Vht#0CXZ0{j{bMq8?X_Yc<cXMm^Vr%s=eYe|3me>I-<AtW$1FzbHA{*@L?Q6vyg9})@{N;(BoxY&CRg`V2ipeQT_z+$8Hdi=X@hKu$`8gu79}mnQIm%+7KRI^fyal0=xJ|x%F3ojqxjkdlTE@lhf0xba7kSfh*51~AeJKRL$M4C@mLwj;@iB}(yr@+l3ad3K1iewNJls1M}|JKeX@O~5fH{C5sBy$iFEYGeRY>w>B`$>|JQaantu7y>IIPzmSAJ?bDb{=^xOt&=5H6Zt=M$An{tnItfW>8J}Ux20^>jcAQ}>hBO-}NpoVcE`vEn(H?DB*Q8)<<Z6l?JlVFyZLgci;Ld%0LgzOovGp_c5r0+XXJUr!2LLZI^`Vr8Mz_4*uPP_5Q5dUZ&G&qY5Dblor+$pq;ga*@{yfS@9`y8GN%FUK!JItD|OIpdir1a#+ISYT25Ez^!&Rmkg0uRwP3b`WfG2%v;o_gZgKjPC=u6<X$cD1W}SKzP%Kp4i<rv^)#+YHTPNr_Ip#;f!Wj$;gQB3dGJ;-C2aOix$Od6%Tc5HHuG#$jYdV7<h(8j(^gN|)`YIRDio@6YUszm6t%1nP#b1026nzX{fN6Su*Can}ZMA0mf-Qv9(c(F2siDf(#V{i0QAHk>e>q@2i~VQ8IOV>AfbUsAMU=^wD8$XZ;78uofz&Qak^q6=M;1-U8lG8vSVxTgKBfr*GHte842-EU-ZK^y8QBx$+GgJ9Owf2fM|>CH^eyFF2r8HR=krPe&V-C7F43PM>qkuq%d3b6tb?cfS-h0rF`iLvZd7m&9iEg&5((QEWYl(Ty6m5v)EKA7F<C1#m6yb?8Dc}ma0Zhjzbgv4TNIE_xlT2hx~P{@d(>7)suhd@9K6<`$7Z6Sj{7QE>Ezs}+}*FJ+!%8i%Vch@agSijiS-mik|^|1#kU>TwzTE7qmA1Z^xjZx2#`DE)rrWuk|53uWi5m}k{ZeRWPKeEy`T~qRKI{=rhh5quU39jf!+p;=UgpL?Mx4gGe>?0dK@@Q0Y8dxRUP-IIDq1OB*D?VxwjG6&JG#2QeS(j^KGHh8Z>MLQBhb^0|u|t~-zVZ+ql((X#9_BtWfiJo=6A!!mL~K;V?arCbBpa4eUhmobIeTMnU|fRG5Kb(i8o4Sah^ymRI@QGooGy=OlqP!^rhJu?fTbpM!@cAY`5XO6M>5D4!r#?M8fG1hJAOA1AtoGt35Mq!{lk2Y>syrN|N8(hRDC!AJ|qt^|6V)fAsngv511YQ9{4FR<-QAeWVfJ1A))k`ZuqQq-OZhWzndQaI&V{859nJO{ra3P_`Q}ZyD$QOBvh)Yom^8T$WmMu-d(qIT1$2U0TFrcE39q@MR@TOl(D=u2m6iR7GyNHKhjaA_(xPPEfB+5^dYZ`q0V0#*w-nWlLrvJceru+ImZpsZXVy;4U}3fM_$i}II7ytj#tIx)Sk3>;-1RlN;_y4Bp4|=rrkx@WVRljb7~qEb-VROr+#_v6y`o|5ViFugH97Cxpf>ldRh$@Fe|;ZbD>s?R)2G@*?FT{OHF*uSB@kfZZ6E;7YjRV@Y*jS-N(G{ITyNP_#32xT*GV0KYID2WWI;iams30RPb%u36X+91t<!7KR#e&PDhWefI*u&749?0Rr<`Hup4a3B@h+So&QCeb`B-G<lP=We@Wes5YSdHOF6<Ic|Br$y~-=v>)fTL)_N&v?yPQ&mhjuqk_UZ2EJ*J5vf)huSxQ|MX?+&}1Yph^gP>=6fw)Oes=@+%JB^f*8sz!$^S0{%EE-w?kJoEx_De57)xP*sr%?~j{zfmnK|IgI3Yoi}*HaxDUsb6{>abL$CwUsQJjZ{1R1rOfe|H>h9qZU8TB}!INoOp+D;|o_mcC1yyrN(4OEcc~eEYvlXGlu}z1(U(WhZt$7(-D-qT=u(y2L=Da$EIh^_f0#k9e%Q*ZUeQsh^CHxEESK0`4|S2r3Y>?PXA&0&*>1j2!THa>hIMRpyb~a_C3gwmw9OQ~>-<6I|h%$vgTM%E+#l(}Py^s|cfIL~`SMS>;&gHH+Y1Dnk1BE6q=pts?;pvV(%<{io&qB?Iui(pSfNA?mJbn!Rh=zt;7ykWu1AT28bGp4itfF_@QThAY8Q$@otvJ#&;???5d<kd7x{Bjp?qM#649s<pTswzqhVjCVdZMm?E9v{;26ZdH^mhq?nL@UjcniIY~X5it61H3Wv-Lr?^grBZeVR~OG8L;pQP6(lkvk2$XrmBiv$i7R=Ozrwl<^9#C^qB>prLfF+O++ts^=b&0u9Qb?K7mz~)<aX~l!VfSPf?v>3LrzaAMI92DxLK<ifKrDtoswIj|Eck>`xLxz(b#h#P8ij0=L5y<5&Vy8jFi(PBHrviMwzHJ<sC>dSs1(UsN)UpzR=5y(g4@&Blsy7RrtmeZZ^(5SsCZx@3V$+rwbpaFiR=~Tx?0^y+f_bGVXf-lXt}8(y)97P^#I{hx^ljjd+%qCSzoFcjr+|0|LR8s@=(M40%EN`{<Ti%1`qg+!3!6{yp|-<+C5F93f<wa6m<YhHE(ToZ}X(EnNS1L5w=hN{Kwll6o5=+_Eq%eqnh%4_ZZTw?ORG$qp*MF<TQhLCPZ058qLW5wtNy`@T;62w4TVCVF87{fuH$J;U54^SCSA8)W86T?WhXx9xM#W>{|)J&aPt<sbPdcq?k3CX&PXeHnK>5;lHeIFq>1;-rZr-X%4hwHSb7I-er8kEror;6*%y{5jRo>qGU;_42*exm|M|&AM$370e$D)x)3~KogDcQ9=VVyzgZ0=DA^1t4V?c@WhE5LJ=9IPto4SR_)k}I0oQ^5yL`H)rku6DQJ&@DB;5Oh*T;>g8*2TFZp|Y!?F}cmqd<^dYh*yH`o<1LfX9v>(Zh#XZe~+SUnwa&DpVp1Fi0sqTJgaigL4e;M6WAY_xB76-x6~bpAjijJ^*3QY^j7Fw1DFDiC!PPM0K=ex?GSI+n%Ex&Wyu^c-!9>Oq2!F2p+&<5RcB(avR25gwBkj`6(TQI^Y?a0fU!x_C=ANK-Pf>ZI3bkNc8_Uj-)g{T9$lwNA8&gBV(@0RRbCVvh7R@B65qg9v}rCbKtPD##={&a&8llC%;i+OwG0*aX^Vh!BMP?j*O(jS!fks5cVq*ABZv8#>5Ie-A_)8+07s@iYY5g1z10xXy1Iudh8sywaoiRH9w?FknZ56NaCv{Sf1Xmej3NnxZefu1ff;9Q3>XMT9^O>$N1%3?jrYf@J=phu1sT%9$%sJr}O-LBfN!kl1oV1saP?Ru(rjR6O35LQ`Wt)dvLyC}K9?m5QmmCT+E@<NkQ~qyU)#T%2!|>dS(-eOy&>Rp?BBNv7+Al`Q`Jsv1f<yVBnl`5n)3#7aPgy2=hUI!%=VspQv!15yc$tpKUSTCC-dN(@(KKPrh9sd%rXBG;yrl4>Oy#w4kTijvAp)uv3M{^WwA1KGZ4s<vt;XZRuP_=oe2VI_Cvrdm2GOH*Ae`Uodnv%MMAOl7IV*cw$i9v6M<ep{t|(ObXw8Tgmz4AYa6-6=y<L0@&_Ks2gXL_U`kFU8~`tW={PnREK`J)u2ucAMHfat}3_fXbl}J|LFJ>l7?d@oQQ%@<X~W20?N|5WO=uT>-{i3G^ubN*9W1LTVTgW21de>rkboD#C}P{R5osn+G^=?Q|Sl>flS_l#DJFvj#Wvjjv*2mmmMMEp`h1t{yym0K<fGmWFYwxa#smPLSzTHYo51XRz4-UDM>zCJt3~FX%Cp#OHcqhucYw<&3;Hacddvg#@k*2;PFeW%`8^x?f5jg{cFbELKQ@0h_)}dAJR~pOn7k_m;HL-^%{%z&K<o6A!v_Hy+Nlt_0!_qYeI6`7YJ!zFY`jdGQg`?(4o_L&2*T8>{sKobU5B7_I^x_n$Nw+Joa^4E0^4>Z<)Y%z}s@+RD;}av5;isGOF-rJ_-E7$M*A#@&sD<i^F~X;Fb$0fPx#7kVV}q#yz7Ib>f}a2it3%(;#r3=7Q)nS|~m-Q)wzW)UlXah$cRXpJRE%RxJZ(@`pt?fGDtGa|vs>JEY&<@serLOZn-pcZMnoVb7}NS$^BlyCs>VkAXJdmzgoNgE8W4XhkU`U!LX9a!n;LXq#{j8Rk*bDt_aO?paN#rj6Z8!pos?o|XmspRL_cO@@7O;Q}VtV{4=286vCypZU2jeLk+kByI|RRv149zB<H0J+7T$HO$N+^hQ>Wht1w`Y0|z1UR+~b}|v$Fo3HxCXNS|DS0r&dP-+TBGD<$Hg*%jjaWFuncb+^Ux_@Gp4SWzB&dQRypJw_-rN!<PnjNV3;&&=7cBb@-vl?PLExmKU<s$9*|Af3_6d^&+cXhCSt>NLRA2aFRTn2*qC_%j;3$$8p(V<*_Pl|D?h_B-i$)i}rT779iF@vZoG~?$s{`4^T?s$<$qPs=h9XP9yti+i*(!1SE^e_Shjj7Y_Fv0^^{a!;@MiZRly3Z-DF&v&V;l0Zg?lAEp*J7iDPk5`k&e$t4^FaBW#TQUG&x!toW+5QgFw#8YGh0(4tWO2&fzpzhqd;RYDI5^Xrr%Q2@Bvs5pEFN_?d~+Ocgj%dyE0a99X!<$q|(r^gdRysfWR+wgeDqCW>-_wRyL20Wu5$OuBn-?>60b=}H;^;B7SndeI!6)8g@&t8YF0k>=8#eZ6sjS=@{_Hg?x6)^zz-QFx2}v;(Ce6&mo9An!Z<;oqq!X$XFF*^A*J+4Ld4{F#*r3Rk;i;$IFRsdu-v9kvrqjM%&n%S|UM05dA1`G4t?CWdOq>dXk5pP=reMsa>(w3MG^zZFS?<?nLQ@(0*+&}Zr?(pi)Fw7XX<l09`RY$@IzpnS%^4d$`-j6x@Iltw3&*d?ejpDlv=^p4kT!mUm|=f|6KqE~or#J&}+$V|CW@;tvk;%sUbnEm~K<<9~>3b7F-?Z?1O=fBsAyx=dW64#6cBhnY@vM7--ruc)SN0cmnPrx&%DEZ1gL&7Y93v*1kVV^S*;OdR0aC9|Oqiuvhrv+18@w^pMrvhZ4YfAl)8250mhTU?ie`Tx!bkWU786aRYvKq}wiqCn*HTuy0HF4l<LUS+^={-QFdHdu`jGqQBdJD8!fR?_$y`T!pfA}$mF#{|8vHEzZ0wV;*I$tI-T_C<4M`@HxsuF{Rr4ApG`PA&unU@s|3aRb_751_U0sbbjj-uGfEgqJ~Gsj>=H_>nlh{-4(mng&?S*RBSt(c2QwIg6gX=kc7CK3sinUa&4op<ZRT$@4Eyao=o0i$i&l|j;;MJQ?2s>=m<^9MEu|H@9P8-?w48Q=?n2`{=-x$6U&BG}L7`ea|%T&UoxQh=T@2W5^QSoW3pbC+R>vKk1SQW&1dBl-ALfC^JJ>J#JP;AjJ%P2zhP;$UN-lG<$4;M%1V#hbVppT4}|fg@ZP6Nf;`{dxse`$@Yj=oI5kUzn4}dP{6!>H=8W#3?i3`M?NKaSQ#WB^Y9%z=eA<PMi@Y;msA8BQm2v0s9`BoBF|;G&&#I8pAO^R@*Z2A?rg$%(6!Qa(*n54T>i;YD!Ft3ZM`}tk_7U6yWb)9T76ABHzi_k7XoSkBtX_2~GF`uKK(sl3+uttZ%AdQ7HGtxx_Y!=0JI?NKGqA6er3BW{)$;i|iR#>8nbKfjA6vWeHzduxc2wxN0#m5{I;{Ap$9cTl@fpWPr`x5JK}LhixKUl$TIi2q&WD1!T-7mfoP&u@4n*?N<hGj57un>o<iw*rXxp6%l94^`MY<bJq+J0KUCMzJR&{=7oK;8SAaUB7dqbii_+jZRx-}a;ibdh0lxDU<h(pLc10D8tBqW);t}_2|*`U6%W&|NEzkV+sNPu0S?%|It5((uRTfVBLm9z3-4<H|1X_}Vgl%YwTM^B2wMd2xE<}(4k=N8eO~}nm9TtpJl{Kw$#n$KcUwu#D6%99Hk5t+FmS<EBXIG#G7e=A#H_)q4p~V?BISd;pLD9B5S*9|ZJJAAn{tI=cu~nIhcG?~n7WXK0k?Bjaxc+kP2I#{Da`Q4u6cM$vP+erp>x)O%s$2`du-f7YA8M>H`LDmU*ylgc-0M8E0r$v_ro{@a#YKR4#~K=Db?yM@tvwwgEOmv7$9N28@q+?EpE;psTZcy0<z;fB#V_C5FYsWZ!(622d0Y%C3+|3J{C4VBs$$2QeHsgwzb)CH~RaSAx9p5;N8m4r2-2*<NI)<QnnSrgZ=)ei7Pe`PI^%CD8#!n`R_R~rHSmP&k@LRKLrcFVl6OW?98`9M$?4nPBpME?F~&kb@<ea;_gMIxSnmqiN!=2gpx<kL7L3**`!34p?(Kq;K#9?v-m5W#9#zuvzLG@R}v%mX^ky~qIp4WvBHK6=>45CXGY4Ox<D|wERc^}X~BikTR?H3i%Ci<A_NmmjRAgwp`b7%B0>%<3Z|67pt&0?%y4u%x9~1xy3HIMYpxE{LG~lT?lHePdf&VJ_?l#tiB3{+a_gpx>%kVG@TQP<<juMRR`Abd2$h2qs4NhZa%}BPY^NTFUKvl9X0LD61`Ph19PkJohb9@LNngkvrSdmC6i`(f1j+q4Fn)2fk?o*JKs5<;QcTK)7p-QUxh?YUg1r$xN+4EWX@Cp?5^^udQCS708)r!MCUh%ir}+VREwsN|gYWv?JH267B00hWqI=i9vl=JP9Mgt>Xrt{>=#a@A{&i#VFQx00N`Mvj8gNamFT@}nFy|=-8-G|f5_ME@WfO(~%AB&YE-V<3yO-t<16nHNo8oX;v)M6sqb^{~5z$`(A-RS~1GIK6#X;#fS6Jfh#2=aem1Pw5q?U#Y%L#{I#0uUm_nnTuAzC1d9yl;@Dh%V@*OOPBDZ$u2;;nVaDY;Vi5S{GdG&H9PK%WRdi-iNJ=vEt*c5nS#Pl>O;#~yQCtsP+37a*S-ft7Q`Sk}4%HCw)M?Agu0hN)&ar}_pz2j_zjHB1rt3ngG5n(Es_w+k3N6>1ZkRG;27HOy;}<1lw9W1Ob9?ia}-H?UdLhSude8T<>?!2|!3lnqLq09^IG3dG154Gv9f)!z(L;7Mtcq3>w(I!iRX(3)!5$u9ipI?_tLz#Awj$N<6WESPwod5r$KP<e4c`H-jh2eV!&#J=1^>Fs+vx`v7OS{fDH>y`WllM#jXF}%BvJacEuGs<^+RdAuV!=b@5@v(ch;8DzG6HgrwH(|J<V@OmItBk$6PFE#u`SqU{>-|evfkE@;rVYgkd^S6Wbx~&v#LNWehux?EAE-z5!_ZpL>WlfN+%XCioy>EJkG+)OP9n;n_}8?lr!s@E$86{|GrG`+=s{UrCy{VnkssCCWn$ym-U|SMcT!oJQmt#T(=CecA37=ZK_Al7#yc1HWuN?Ew}XvKgY{`g{FPt;)P*Ne42|(xBahmKGbgxxy0<)t2;A)98$dUbgZg^M%w7);=<x|;o&HpiJb%{Rm8gHdVvWPv*+o$}x={Ny5?=_8By{DBSGj?%xw`PfpkDjp0QstZR0ra6k=lu-_bD-klKH531oajlBCuGxO!8mxw4ld+rjqY}vghauV{*2C$!C=dfP=6URtCBiERU11XFD}+i>ubh&Zx%e)2h`*#wHgF?RJ*0m5me6z=7*I5vD<4-(B&tI42Pt>p$y<aU5d+$H2E^4sVP}*PBYlM#jE!V8EQ%Qek#Qlb@@3WFFQ5Q1RdjSki>5pMo^*atqWNvFM{{9igQKg%A{a49hkUtLQ7tnJ#{*qpJs*5alIhXd8-(vTTfyhT&}0NEoF`<*Jrr_$=6_h{d)d5veH*<>tc`Ib8=RVo)jD1bAq{z|18^kc^Uua6H^bEX_%j{wBZLbqpr+b+l(hYiv+bLD9LZC;r(*$k@Tgg5S3ebyK4xYo|X&!sVa}5A)GEW+r973@tVM^<^`?;ywM+y&vWh`C^)!6IF?Kt{vTP9LaxFlrX`OVGpS8LuDYeDeZ3?)W6%o>*KGO$>=kXa;YN%ub!(=Zqg35fTao%40u|Loa=w78ne6d$Je?hec!VtFD|*rXF)x3e>Gt$8D`@5yG<e#wLH6U0YZqab{?vlS?2^$MZhehTBQTt55X=<ay08fJ!})Mq<JXsk(GKEvDywy3eX9G8`-_!T0UfM%Kr|w&1_?sv;j#cvVZvl@PevBBj4t~&;udu%OpuAB;(D=$D#|=o^g%Q0{QJ3N?3gG(TXrPN0+#jRD-s=AX5?C%~E25x_+F{=l=GvL4scjzqzklDP7IYw1g)S`1enH)AAUun*h=cZ^Y$r{G7kYbz=|JQ4_Yp*0_2;SE%}2530JJ{ks)E`VIZAb~Xr^=;u}~Kers}2NQj6O)Ah^anpC}HPS%9**+jQ?C&%|s3<oF_qC1L!GvM%D)*_Ayzol2LC&RlDh515>8aUcY(fUbei7=wC=71w3A|>4Pix?@(Vh@(kS@!ljtEWIZfGTBMe1i!j^C8j{BBYF{!y&2K|ur29Q>fh^5XBZYZ+($N*Ce}`>=?Pqm88ozaL@wlZa?*_-X66`sEG=>;AeOd+mT>eUeNrW0mpSKI37kC(cZbQhiQG!s48Y?Zd~z{R`M31Rn@Gu>Pc;zb?R;IV}K}$Wyi+Vjrd#{-(;ay<CDkQ2v8*mgUq&a^K`x>#Y~WAT6}R{udcySxnju-`H^Vhfr~K-2@z3C$ErsciCC;FF4vl77w6)5sKD>-goU}9R}!e5S;x{6NqE)VXzAiFI9DvcWK_%nJ5U%w83UGwGf&n_AY8ivRB>$3e+G&J1S0M@xc-f{rW#taCL!Wz)?wYdg{fmGOO4M-cW5@O|wo5JOw@m*YQVzmArQH-x4~O*1)AhSfObYc`)wV(2uXx{>Pde;@ZcxjRUaI?2W^2Z5pEslq%bQwl-R#erPyZsvhuZ7-W8+Us|sCn=l$h74N2Y!L29-D%e=AH)Ph3ixFV0FoY=IGs=MuU0bp3eqh%MXzirlL_fqoHOG9D+Pg{44K(E>EGS5nL0T`|5^XDP5#B449*D$3RFI6r&OUag#v(zxg`SXXO4?7gx$7eVd9%o1)}rt&*|uN9u%i2OoYA_^N^yk`yR{IcLc|4Ni!DAq?jIhhnx|k&)y;G&aVY*{bnrWDsF;8#*6px$bi?jR&<?wLguJ8(UD>bGyPufNknRy_Te^iD3_TOTwKE=i=?UF?IXIiw@>7o8LCiMi^{|Q_Ty8LKcE@3dSsXz~Z9XQdK7_#p_hQ1(*8D))^Kgl^+A-$zjlB6eYs~3B3RxsZEO*T5A(@azOF6*hF&e@9ms7!@hDu$6FOBdU$&<oiQMBEeDVE%{P5V)N*)Tp6*8J&P)o89yP~QcyotX-coRMT~^$~>#zK(?qF(5C3rh;6{xU~2tFhVHCFZ!%<4UKxS<@=iJ)fgO{u^0hx_#!%ttAws9#WG$JnTGXzwOM|JTtcdNGGF@Dkm8I~o8A>6)NM!2DAnXFcTjz9TFjADl7p<nT|{(m#<nU-4E#gt$lJIUK8$ixg@AXPJppkDfS(E65Z@{#4kV`;r2y*YeEBvsCC(s(mW(a>Owfuj4p8t3CoYx$l!B#KW4T_)IGT@@KRI}2y19B()-HlqQvS<gIhq0M#egO$ZkfEGs0%+{&~X%)B($r(#IkjdtWYO^y_C!-7bjmyxy{5u3{(m{6J|~h@cvN-`ls%Mheq-z*?EF%3k-rN3>pkm*&0^=H|V6UaC_uq8!{ql3@dA9?|XdT#Ii`KoEvvyi<XCJdl~lWFjqt&#-+d_ORVHS<wVxqih%Qw)Wqbt5*w6zMwhNF6UIB|^tZEV^mF7uN#12rxTE_+qaTEL=_3oAJvg6*8&%I;(BoW1{mk9rAK@QZ&$lH|ODN^<ytLYVXa`K<wYI8R-i{ctp{yi74Z?jk8wt0hj%lt#q4{~6fF&4DP?M4IdwrE{kuW%k?Gsqew8&9yWSM!SB<@_(!G)Y?^pcP{7sttWpda%2_4S|$09v3%ZeTN2ME?5A0P4!N$hEn(<%Z>5qZAHz`^^UwFS8)|q9vHBM2BF>!2?8Kk3l-2VS~m}WK^De5}q&0ELQ)8@mHbO{yDulxe042-c}PXOFXGX9z`L89)YcnDPl6}XwdvHaVdr{b}jQg4L6(dkP`7=XCVwXA_otJ-N9X}iB2j6UuK^xf@LaT9ay%_Cm$;9?05sl;co9eCnDKNvf(QUK<w?=lBm~nfPX9;Xn|v&c0g#FWr05q+sZ3Z5}cEh&OxLi)Oy$K5kCba10rgIkyOScHxj7ve&vpy%T2T;uczmN1^=u~eSY*kyT0UfoLXK^4~`a|@;)old)2QP1|rgyWGBI^hJ5x`3r}9dB~85M7=k?ln>(n?<>KC#9V$l8B2s-2)H>2`Dv-MwV3V-PQHW->@+Z@I4TBCDOj;f{`Ds}E>eDl!FEU`6ufRgrMyrQO#cSk<V!KDc0IzY-Zj-yaQS0z5n&X6fUd(xCM?k;qgqVN#gkE9uJQ3=VfYnajbLp!BB|Ipcsq!QBMl)M+k0o(Y*mw!QvWb}Qv4mJpJap``^@%u-&alI!<W=l$+WdXl9<!K?miVz;4F&?2WK$kYRNeEs1U$;z^ErZne2=V!`*vFwO<0aX1UimB;%#-_aav_v9r<Trjk)Xy-2^`<+191H>IfPIqCrZyh#Lp!J*XJLe??vH155eDfwHVDwA9We6&v6%z7~#U@*ZTn2j~ksuSbt+QNsYC$!LI->9@ct6OeH%MuUvY@E!fp&pE5=K@U72xH-V85EV-&M$?aEtA<gsw)>mr__EbSWBRAJ23*6g9eFzRDM`G#wrB(tUBrDg)WjNzGvii7cB7&CCC^43>~8&^5MtSsdQ-);u+!<a{1qD-jY6<<U3<*juV0(mVEkoJW=Wqz#?6Woxym|)&s7IeMbYLOJ+e3EQ090}LJuErsvRT)bxqOg0L-ZbSo$4vPrJbVF!7JOM{={~)`^AiAM#A<oxoGQw{O?9kjj8!t@Ze~(ziJ~J^H?B%9`O`t^)6_Z$|ek!pA~)5kQLCKfY%V>&CbgsO%*e#0c&(fMmFY3G!5z)>YPxZQ<q{Q_Kmti>l~wz?JbL1?exbk7->B9Yw8@Hw;?8cC(<tsD=y=`%_X1S`u9~HPmuJDKS&}^N=qbEoM)Eao&;}riO0$*(2^Y27iK-Po^2n@G7`VqoI3vpN|<u+R&nUQg)CqkL}qJEC}Nrs$@JF*wVdi>MmuR1|>CH`UaqdKJ`Mld56hlaWAjn25KO0d6TdF?v<7S;gAnZxsYeM8%UnA&tTQzoXYIDRXdve_kazbv#D!igHJ_0U!2lu($B_NbA?UP%X9Yhaw#{mLQxA?-18#_#jRMv=Q<jSooz$yOLBe?uVat7E4DS)mgaQAt~0A}?8!6#|EeilPFTmSXLPW(7mQe>V+&D+G-(D_I+Sy%p+yl;B~b!D;<glB;k^@KnEo7Vc=;+O!R*7_us$*71`PN5uwm{a_j*2AYyWb=`wK@GVglv@!mM6cOq${Ufx|wusGC|2Lz6+7(&}lf7<7R_yf78fIsA~HcH>G{AKT!C2%F58bYGA(oXN#o#EUzkb;84iuIf5n&{zQT3I8S|>)suEEoax8iAoH67RihjQag+MuWJ`L1tt9jk;Mv9?o12nBipC5by1c_*be(;cEX6(*F8qD04fI1jzYHk&Z27&IPmWl9+8JK8?nA}?dyf)iDR?r4O4?T?ksJ0A212nD@yUtpASJIh2K>oQMK?=bZ^EOZy#gt+l8Hq2HCP-bc*uIYE;_<cn;X@yc0EBWafdiB>a}Qm`#AY^?nyHb}Kt>m2>1j^Wd0$wqfsDw*^>Ytvdj2@Mr=qNc&J{3q#oJRSvt}w^!AAT;&6Pc$kU2yHFLC&-f<C4Vl4iLf;N=r5V6@w!S=s=@=!y<U~qFt(d6AoH}3QW)yd}P|rn&EI0UPHu~g5yJXQTL_%C}ZL`loaP*fG&*X(hbBn(y%ANkLm@~J6;=^{$vhJ>g+qoeb`n}`T9_2aKq9pN7l6pQWk<0FnP=j5tS5Ss={SWA)e0|j!Lo?6<hy_j!YB2Z04&-++$IJZ9&h@OY;m;>gu@Kcx%9l^r0HuNxtN@Cgry{#xQviWjwjapWLW9T1u$q8j5$?iPwa;jMPE`(=gH39Ss7Ep+o|m{l5UM8kduz<MD#=3Ut@4bx#`@vv3#9>aTnE`9ma_AqKhu7gNQcTYLc3TP5%gQ9QGm2<k4RJ&>ym}<a?cW6%_v8GmdB?I;_i(oQE81R1?Mllq*3%P7G02@hS$6Z=V9~3=S<?hWYWyYzJdEt<P8$_x-vO7sViYDu+r~{@g<K2e2mC;^zw||^5X{>evNCfB8a}SFd(sq;kJQdv|?kfN}eP9V?3mwGe!VZXi;+jmPbkg5MFanIe_L2-x;9t0c<wjMg{EidDL&f9=bm133eD3B7cd}z@N1iIc+T6Q9BWnRm|&j0JCoDG@yG|+j61ymExXh3?f6d!#mACVB*G%bsc_IEn9wa;$$j6kd!2QSYR*xozv4$9Y=u*=We3OBBqNkl%j`oiqEvPs`n|ZCs58#dw!6MH=<N1LSamgYEPge%Uke8x|50LB3JRcVgnj84w_S9(aY!Yt7&jFOq<P;=p;bDU_`i-K&(I@zZfncvKorLS?y2Blo?ixEgZ2{-$VBr`a9s#G`GKOH-Oq>B-rR14)fYS|6n`jvc-3aVh7>`1IhF8dyIwM8K3Hm|BHXxs}d7u1?XZc_25bN^&bBWzIqU?Q}s}E8?q50Oj!Y1)R-hc5Nm8Y06-A{;0nFW#>cu~;Y5}3mw^I^;W!Lj0scxB2t+~~Q&0!Q@1>^XIR}|iN-3oz*cC>-qYVH6RKX1o0yF|h0weddAYvmy0B%O}j@Zfji|S0jms$ID@moV#cB$h5eJU^}DokS44ySGZ)Nk9n*SY`Au0F9!7oKY|&zjx;tPPPr8+|i9NIX6?nelY4YxCeTX|--&Rc8L%XLp~ezquPS8ikZ}H>t8foXSH00Ul6eTIRWZ-*vlpZ_S%hBOzrz8_=i9)!=5jJu{g)GE`*kS+YNGcBb<Qdn6?0^+-@un3v>JmY&_1r`SH9@j5j&G(_9gaf_h3RI8OYzq5Peueayw)cWe7>#ZAFoXP@|%Wv`KUVryDZ_It#_${P=l|UYg>e^6Lcra;M%@2=TYp-m(n~$@lhKM}TqLTPXoXrP=;mKG&o9mj0*jSfk;rUc5DVfP&9@DHfP3K<CXU4y`4D6wh0p2QYi2)2OjupX_btbA)!aPzKQVv@Y^?Q>sQ5Bo1_hb8~x+8w(wtn`X{GD4{X8J!nUT5B#j1ZfsF&W7{m#ac*jdUu3C^DC4qV46r`sv?$_x*A6SM2Q8Z1=5o=J9{q%IXX|XE$Bd>^`4bmHBil=`o+2I=e!X@nj-QU~syncH_?MZ^m8s#n$$-wLS8)b|Zd2S~T-`{WrC7vhM4}Lg#m9tm*p{LMm)1Ay^-&ueXqHT2MsCb5$1A1+=+b9!f++aU)K=s>#_nKX1~-&&KZWc;0P4@mf=VSN*mDn*7p6Sd5J40^+~4c8uGPxhX-L3Gh~{*_S3f5!J;-{~q3#Ake@vE427tsw|0XQ)xh)T|B3-FqZ|I*l;`-sG@jnznI@9Aq}7kj1|G!bgBps^WLT{)K&A#PAOqzKpBolB7*0V>pU^TW^CXo!s1`?TU+DO@DoZCR;Pl~kWtngd!-A{g}H!CqWevX-8Q7ywL}Uj1wI-mR-u#%A<?CfLYX=#N-?EGnCdZ`j7|5DBV;776Y(Fnu|A0g^M>LhUGgl~hu4|k8Z&D<=ah{KA)%5I5dtPGg~9`Wi|by)(+3E3M{7?=){q>@u^bcdIGPKD1`1x^)|B)Am^W4Ca&U+yXdg1R<iTJtF^AjQtoYr_xcu8MVsev86-L#uE{cj&Oy<%q*!;NDd$S+$KX~GSwb$9-8g5Hr-(D}fRXI^LDr_o=_pe%JCrhvA-L~IxiYf_Ox~#7>(=47WzHNVfkMq{m_n6;NG(aRygp}b_7Z_EiSvIp_<8@!+_NB<-1DmVDaMd)J*_x@!{#LR5C;Dr%;6XtH(-Rv_by@GN{rcJa%?5->T7xF62<w6u)C;C=HohiyE_;=^uHJK-v$EZ8{p}6&BYi3^Pp9Ir*Tr_*I8m>8qvju$AfO@TG(iT_WwWFQaV(3=s<^*xHtp{1RNd^55=79)!iu;&poz-jGndzFCm(w^AKy>s&!4{yU?5FY*QTm6^)G(fyfwX9)6CUA13W4O70LnUx;WCMnR+P)q7xDe6axiC#>J7~F@Zo50?`qGNdO-S6HEfAWN<DC8J9+a!$koUN5cjw2nGra8AyhN3W$gy1>_>Jz$zRbBo)(#!@+|@RM8O8sGwBsl-ru`_IqP?f2*#lvDD7J)vcsM2&88zsCl>SaC2WhSF>&7g>=(bRMw?Z8L{~Ez1ODB30re~PPy(>fT6YNG}99|9zU^_F(2VKBqd2@E)3opJTkH)-fU&-d*`)Xzhue6It{rH+DrFh`)&X3iJPSd)<?+u4^j7fC)~tc)l5`qp8xlC)0-`8&F_^o8jB^SF@F`aPG#H6y7f{ePRH-1VQ#tqf0<=&>uE}zP6bjiPbr<>7+0s<PsQ}Z!p64BQ;L7nG*CR?cu=G=GBN@(GBS-!Bd^Jq#Sm%m4OnG;?#7yxFWaB#1rJUKg%i++6Cq@QK+}W;;kba<fNB$Fct&SDU&e7{?BOo!skXi%Lqm4INU>{2im~HI3Moc01spPzgM-3@$bR<$930#lKfP@@9*V}ujJ<^8F%K}3#L>)COn!A)oPYM-a%uoM2~NeOlc<eYWlL4d?PTl(5pl`tP*f7D%)dhxDz=bwHB=jrC&HTGPUqDv@xZi;Rq0tQ{#t9(WqM%plrP_$YQx!(?^(kdT=s4EY$z2(G@B$raaD9uFPpN+BgEq?w>ko6<Kb*RnYF#ye?TA5wPOB;XyoSQyTtKS+|IAH^T=LSqNt!~sDLoxX%7M8ek@z_Z(#HS$<MmFn)!#AtIC*}jr`f0@2UQ~-hSVFr{CM0EjLpYJ2!t-AJZ|NH924R`&n^H+-<F$n3{O{d%dmw`hPld`YyNLM!lBL+3q!4@4t5&9X0X$^%3uU6E|_adCKSPrumcSy(eb7`@Y-c)6?u;-t?CEx$lkl`FKN8>VtC7V8r3x8+14@cFRb*T1FuFl#Nt6EG$nLLR8>@UT?*-f?8c<D$jMPz!Can&%Xv$6dh~zswyCSHe3;)@hnAUu8jm}|8kS5I`|P9*dgV)37Aw8U?vS0t`(BR=|`ftFrOF~5+4clu`V<j8bBW@7nIp_IwM^f4WhKECOnr^Nz)azk{=%&6fbjT)Cj>yKp7>X5EP09U47?7UPo-($J_Kg8{X|AcjC9E+)%llArZf!c4}H!6*bfUn=-WfAv0!XV>2(x-8KuALa_=vff$V**u$v9@&GX!m26Z>1gKajs)1<or~u(np+N;kQ6eUS@DQn35G}0^6g6Te6dWv!5=|&0iaMDb9LmUpQWRFnkpl(lq+)S+(2j?FV9P^lSU4OWN*;KE5a58zq#Af+Zdj;92v$K0)xkKJl%i>J!IBRq763ey`Ve(g80!ETg*=QxAWlLaPDU44iN&N6x-f+vOh!}4auQ+;;m86zvA_-(L7Zr?%85e=014CeK_yT@K^ak_4ko|}b<z=f7(tvooQy`(hRA>s#9gBRCl<Cr5+d5DC=!I|5C&jUIS1F}K!SjVg$0;{NW~=*AvV<b5T&G05Wxf&SV|P2u8(!7<Z;fIDKh~80@JbpBqR-qV^WDENTH<i0Ys!rl8BH+7TJ;_8OV$>3Wy902mnS10007AfMhqsG#3P4EpGq#-8J>sO~Wk^al*IPK88T#US4qMQBju2IX@cQ?Y$AqLncvWmEfGmqX@GXroM?dtYsH|8xU4%p1`T?vt+0*efFp$k)>T<ULDce4hLWR5r}0^8{L+H<#;bMpfy{A?$G2J(c&nHi1Xd4F|(vL;AO}tN!AgYRyRBWr~)i^{Q9;@0iq4gm`%UI&JqcT3$-e4dKH{49lnxM0}Mp*8`AvCh4>U0Vl&b(h>^Cws^=aNyj#ttidwx_NND)#qwU+$HV$C0JfhEZ2)K4uhQzI)(bW33{y$Wmms;koVjI9Ei@g-p^c%R{hfX`e)7&b%nba+sBp~L-y#Wt2b4&zh^T`j`=sgzzM0Fewspl5T2t$$5mlXDRkp>8E;)5P)x9kLj-^T||K!@Kj^;^M4k+onoV#=ITB;(m6{#ZiZhaNU=W*(+`EW)4m+fsw@fZIQZ_19ErlJGgPZi>(=*f~PV29fW)^3n5B*np}e4B?=gPZsLr{;C)d!1InbPtky!?|N4fZQig1;WA9}#JNzE_+f02aU(V2ao*zI{nxI{#cZ~g<ve17FyIU<etV?m37p=3mQ)J{E&EJW&ysPJSsPaU(yTbi5ejdZV+XSjipwyhg*sl6#=ILrC>M`?U<-nKJH)P3FZcHMRJ38@No}eH8-Kvca^8_4s9Cr@v2S;Q_4b2Gs!bZgnn~w<fh!xL`T9GKAy?A08qEL*f$UfKP=OD8_c4!Opu07;kTTx4zGgibbE<I##`?(49G|#!x-~~yTge_b9W<}H!g)N%^e|J?-kx}8#qc(4(hc}=rBOEhQQH?ofX#@I-BJtmh~)xl6}BLjK|O0u$QCs1`gKq+RJ3ELh;#z+lsZ=K`Q~Mx`OEK!?A-;bG^CO}j##34bDdnaeO%dOiMHKjd7m79QhGBOJ|mHokc-Lfo@#x2F;6cD*=TDidsM)p5|&0^*^cW1s~8R>^Fe<VVX`%2ED`Q)l0<-u0#e)AD;Vb)0rT6>1HL9wf`HHvAD&3oi-t=>Glh&nbF#Sv(&hk%G+t9u)k3F`n8Id5`2Bh%WgjGQB`jRT7nO<4-R?qLIC=XU)~XBAx>KGSAAF7{igR+&7y#jtfONv1cNjvjDn!Mjvh8Ale{L38O3~i79(RIXPo!#b&aM{URMCdEj$m0SpOW*P6DsNZ@0BKD#4<m=M|Hw&Wr%utchKShCRAM@4h%O2t3Sk>^;SHNUAvg7ddTd-ZKxuPc4?S7{fnR*S|E-3_)hEY2vd1AHB-RlDQHrN+$KD*qPt$~D3y_96r^S&a49ZMvsl-c#y~y{Sp>*+80t)hNQj&5csKlD2l5MJGe``4QAhHx%kL`v!6K_nK6#%3Q4{hl5n^foxly@@I2x7d5etJB1_L4@$of+~aP^yvwcn!XOk$*bgW$XJJq1T>%5Klt9#2cZXn$3yb}ip#dcvc4kr~Qn?EV&C>;~ByNx0s?gBm0Qva^e@-Ns3??!N%ZRf%R+()J>9x=XaC(?^Ot{e5hu+uDSf26*2)r0vimdwUyi``~Y>&;c>fT~h3#aSt?>noo51h6})`G9)U6KDUlG>E|XzLXso)YQ^JOGuy2E&QcdS-i?$nbd!yoLy!ekASFwxrnKucAlm?vT7-Amg|j5a|6T^>afd9aYFQ0t76`W-og#&Yz|vi{!Gc2GoHea#o{XTTYDl+Lvef5y6y|N{9nk2|Yqp>TnB=e{4-7_37sSv{2R4Spc<lZy-vEl3xJ%<Bk65$F19vm(I&F-Ui{xGlOjgN<rQj?b&b|cM1nX&bJ6gNwg-XWLEkBw*Qjntp*3uKax`TDgJ^g-^GO!o1Bz#}dA_&-tC`KBvl31n{767*MHX@Vj*MS128XIbt2222BoD>i)2254$NHtc9<GV52i9i3J*Q|eiK1gK^Nt$BrG7v>QCxJ$>_ei)F&o_yfZC(yj5qy%2pJJ<>l)#6VziWW{^tw>eV@{}_r=ViU-TZS|z%D_fpxs&PnI64n;<bl4&BWzknGA&!jtL%L9jTiUOzi|v2!9MWk_DSU-*+|b+Yvmgu4&>vQ!%Ls^XxWb+-3bg2Et_R@Rl2z(1nP}g9Rb@x2g~cG!2#E;ff-l3Zmy!j)C79X5#OCnxm%v-}@L|6ZNP?7@#w2lpjc3(^eOz1;T47X`cCYvi2T;{g<a;>Z01|)+F}FwqODq%o?nff*Y9kh9))B$GlGZ1iHW(a7x)GET|;~+SOxH=7t)`s{XTCwxFL_{ipx*La$D#FoV%mpFS1@QT}G2G%bpao=MlR+$CO)y8Z0*LuoK24p#eU0w5PkESzLm`>z3SHLKXBDY^+tDX<Cd>!+lB2a8n3)fxC%JKbDLts15pA)D3Z`u`5Ey(ogSP1G5AB$k=Wp1wldW%lgq;#h}IbfLA>we>>fwU71XdV`Q~(b#or<Z(-_%zG{_c7NAQ0a3X#`}fVgJE=!Fh}NiLU|4Z@s|nf0+%khQ?!rP<E+kH|6#&LgCT$ofF{4Z@$bc4KIG!ekXL4W{_)n*2n!;_q-R)(~5s+FgADzH$OEzPM7@lh8%SBY0mE*_ePVdV|K^JI?BP$@aW3_Y!6HQSSIx^xlQ9+|NA1^}!lGDZTKo}tIAPBxq!C-k;c4#ze1mZj}dfXfe&Ru0$WR%yys7UlpXta+oEC_7txz>>x9W~A1lsiasp4apOgy~3)5nTNZQaDruSj{YB!PFBFAG{g*rfLxXJ>xoBV6#Q^BS6(rk>#KuqORDt9C)+z#aeF4(V3%VSha4s(`7zSmqAS_XBIT9QUs_yU_$sz?(cBq2!ud&TRCWScmz6<YJ)$<e@hL-z?(l%Pf9dmtIJ3hdc1;F6Vf)3+{caVx{gd(F8b?RaYO30a;<qKL?NcIUhDJAh#CLzFi;Ux72w5XwAot|6TLH1@B5Lz2u@m+)WudjdDE<SF-s-Zq}g-aLiucfq!Ng&Ppf(pn#n_eWYMBA63?=Dxtp<j9)2H3w(IM#&_%vxB8Gr#PQEQ5f|u%!Iis_`US604YUWmP0?;l6pBe-1k@>~+I=5hOV?tN(4rSenQ;DR^uX$>qTYTWw-#}6)w_f?Rfn+#?N|m;POd}~YtX*oLh{2_P7>>ANoThk5rh#20h4mkA0FT&~5FTIsqEH{gmygDi&?hX5C9@2Q-q5`EpHGl|bKQgmoH2Q*ZkWeX5mr)fd7vdiMwEc8V#WmoW&q!cPT{z&7fBH^@RI*PdRMBH>UYXX4rSw&1;%d`o?cIBYP*L52U`~C1ITP~MpHTyVAvXyPUeIpX%>2soun+R=hl*F5uu3yI}Wb8`R5^ihQHsd**UR(00^*)U{*w-33*>IanbGog3e?{4dXb2=H`dgdDu~=)-T0(gOySN%ErGYV<sGoZg^ieSwpdi)djKkr+b9V#3=2tWL$GO6A|a)5mCqdhWyO2T7ABvi$px)glX&{a<8}{tY}XF#Nowx>s*sqY;E&nkNn~|j30e5e$U9jPl3Hm4XT2aX<niJ`)y392d3g)g=LX%aBa7W*UyuB9=B88T2&p>nYgJ4e>uARGUbcww!f4|#wbcQat-#IUzZnzY-^|ivnn=`ZH_SY8e$qp6<a1HbUHCGuWfN8`SypVJ=-nRu%GodMO!QiM`LRF1nO*H8S{KRy8yt!M=?87=3bSNgqkG^`ibZ`6NWxffAsW&{)0v<;48%QkPYB<?#-zXS}#!pVI1u@W<bLz!&c=QDQms;+CYgJvVvuy;Yxkp4R)Zw)>NUH2PzWW;Q-i?H70MugJFoSJTsd6(?&;<tDZm5R00EUg2$1bAXZexpAxlMrn0hT&dj}x%G3wU5B<r0;>RChxu6k{&^Exxfg{KD#mr>z-BO3qw=6%U2^HX@zujsqGt~KLewk!CS+=~7=%N#O=S1cP*Phc66I<a+=S@(~oP{t@jOgFG+hT#+4PF$Y;smFfwxuE`{R*P3<68~Q;*efYPc-`s(%i|=`;0yo`P#*<sO+%6LMt4=v;%@PxT``4KgS8*LjACd-1`nW9MJJH6R%?U?OqfMATT8eC?Khf+?yJ8|D`Ds0P=|>$3^r8TL{49d0^LH08LMvkXBJCrc!_-D>Ja9%dKt8Xn0gI84x-l5VC*L1FF%zOswwr^Ie|HZ*IkhA0w)j=R|mTfGUAdn@v4m(e3`sW?}eFIbw90?vgjrtNkm3UpxEB;Xn!Zjbjjhkg$9Fcm~e3@<xo|lOSZEq0bOut(0I&Z(T#tRL_k23%PZpixT+h(bpX2cHm!Akl{YjKlH7iYw#PQ2idKzTXqTmKT9ts<7lGkRlX^PtNuwjs#L2{jUl}t1Mk+S@du#RQ&@|5hSuEYZ+0nQ6Km^|!PH9g+;G&_6gOg48VH(Y0RgBC{Etp3!8o+sOmWVxG^WMb7AUf$t9)7*+3&>PIe+sTKq((ziyE`gqdJVj!B<?sI&wdu|KgVxd0me?cSW%v*aTj8FfKxZ4)Fdg3q@~Jwm4N=Yg3>-)g^S}>=Lq_5(to^$@tix)|Qh*AhC_@;{<Pme;;Ubep{`Ja8y|@+8~7P#LAnK64edBCm4~DXkKR0gy7T=b0OK<F4ZuW!vwtvbXC2tgyM#x;udp*Z^idgc_@4J(%~+6P0c;h(OPS)C~XoA*{9ZPX{48n4nX<Q7(0J(pE7L-XXe*ZlVQGJN|!K+%(pT^!d;m;<i9N=u>mweM9?S4IvEO3qudT94S278cM)DA=T@Amv?6pOnRCRT#T?<5m&Pq|{cPPAc}F~?CT@xS7-7%&EnbvEAL1e90$<G{E%;xTqI?DLTnbmo0wI%#6*4-8$u8*FWmJAsmNi=PXYfe_)W_)1;KCgQBF`|?@zvzfcx4gL_4$l9sc7!z!c+3`f;TcLa+&A`;sU+m+_*SeS88KBU^E`p<h4fC!JVnbIqS;x(RM9cdp)J!L7e*q*@W-HaAvFf(y*5`XlxU`BQ3cN6QRdtZ+|&@Mj*o1T$>Re7LV}CfZmN<h=h8zK3&bRa9pw#S{zz<8J#$bUs^7`4$GYTX3EWlB%13ygkZl5ndAC4(Gagnr~8OTyjOA(47U;gTZqW`#TV5qcKT;{Io@Bu;&^;G7lbE5E6c_qKPP8>aiUVfv9dhd3-xuFKdR-G%SMX&8QoQqk^eS)hUrp*L!7h&%_n7ntgAW%P|xtTk3SPQz51j+(iraDve?IYX`{g16?WzF*iO0t%&vJH0;hcx0YzK6p;?>HZu!jgPvHy8lM?))Bx+NiJvFoR1|EjbL~4N|Cz6}?)_1acbe{k}CxIg8&2mYwhgwc3Oyyrlu0HjUaU%JL$+6HQ$lT3kjoFurU!V}>8IGj(0ZBAomkyDmG-a0Zq+V#TsYmfNAB=br=|X`1DSo(UpK-vV=Xm6hg)?yf*;;iR^Mn4)KJeh-U(Tz~AT}=jY-TTgb#Nk2mi=p*SZYTI3Q}M=IM8d|D;u%S)NqsX0%m_8xM`$@+K$1+geF+j+r{42nn}a=u%hDbDkO`n{6vBMcz_#(B4vipWdKrdiM(GiEi6bDG#867e*Y1wICe%T!D8vQ#Z1gJYvUP_DL3f$2@t+Y%q??augkVq3C+T5(8^|{xlWBRgO^tD>m1MJ1Ig{UJuw(du9|o4@Dg#X#NQnjL)nJe+9iEftb#4HlE^cN<aBBNQw>AFqyCd2zmu}+1cu#)I%DRVUYYN;tx^QXR?MGZlcMw@IZlV`1){WFMh7xiO)i+i?5k>H(cpRe4RasJKacp&H5R5)ESSCvi+yQ3Ij~rX5nIa->5>xi;@fMhUx3MP!IRU?6#%%MOl6-flQ6OmgRuXD3&O?O2!w;Kok@I247n?VgK%uIg-H%&wL)7e*47uQ-L}mRLsk@>m*W1AHI6EuzhD!)5V7bBliK=X00ErSGvsuaVbwufqXq4I>bvfh0M13{^3iIa1Cn8`L7uoLyK}0nQtYdBEPCBT0@o%<QBaq2LKZ-R8js<smq3z0{(+hOJm&Q&J?dnhgn83b?%Kc6pPC~N+u=bAZ9+55p)`o4CQ9vy$!*Q0=C^B@y2#s2MH;$;d$%~FZ#KbIlK$E2iNg&VFyD>ljLY)pMnM(EJ(GEDV4y8cBF=n<(?v&|Vg$Y2k}kw=ltsL$-PtMz2mh}n2~tB0hbX3C8#AgKyie8hP4V(tk9x78)m{Ypn63Y1hYkuBNdwfWqWGx6%{vgBaEsmDE!G&IV1|(OLoA@l?{33VHML*@5lMOq1he>2WgHt^=S#dS7OfC2oosO#K?hY+wGC(XKPZ~SpH#0kob<{T@Op+_|7ZEQ$lvrMZPOgII`UvT5*oNFXw1kvr<=(nhb<t+7-cU%b?3m6eCnd0AKpS)OX_DuzRp-n!U~g8RBdD$=Y%Gk9@|IyIW=0(sJdFx)MFgUZKsT_6m0)Q=yYLIMj>q)c_{X#rhihgMEv?d$dAfMK^Ax>JVs8+o*86M(E_jq#ZylS%a&a$*W*J@NG3_$Z!{%jD4CJ5`w8RePnGw1{-xq7v*qtF*tu@S<#>RwJ(amLP|NLe%&SCUXie9eV+NY%@0K{P46=e5No@qyP$mx*tW=bskWLK}uzVR4QLvkgAX`rc<g$K$v+Xqa0A~jM*U>$dL&#MJ)HS-DHp|VgEmeTu0T1i7fa`f6<k3yHjfFLYoF#Gb3=a~{x89%M1W{uY81_^u@j$6l!8)pHaiPh-(Uzpul>l<UP*-0lD~2a(y4Lt!PbC1-H`KlcvxQ;~C`5!?`h<po!djgb5d~o4K1?CEuji;6QT5QXA1O6Z;mS1V94)&I+?ABL^$^URYAc%e#7vhVuZ!{5w9xOES?UTFleHguAhx%e6ah&aUNbWw<-X8r^+2Kdn1hX@S8Wc-$Xm{LG*RL^m%090Vg&pj>dcFu^mZqKn0ug%BwUK!$qj=!uk#IRi@iAd+X7aR7WZfo?icQqXp1RMR8|aw;&uyr(~z}tSH=d-tQ~i3iDC*cY!utz_8$|yW4c0dc?Z<F{VWfkxn2x*H*PmQQB7L|Czgp*_{Ze_c?`<i%LV<%v+umVB>v<5q-Vvg?~#^_e{5-W{&RvqO?tS@uj2m&SQEBl+D6XH2^c)Z1lh{bz^v`daA2nRdqQH1<t&)SW5rEn#ifL>b8CWFX<3?p^Di^MicK0sUzs3GHx((dJ7FJ?m$T}pV{kWy^JIO2FxMU9M5?1jHg#g=BMB5~!cq9f`xFe9iJ)4Jai_>64Grr7%g|O{-8>X0pf>9mA@!I9uFtmZ2%Fd_VFHN(!zb_r-9BZqlDMR7J)cC-3R2A)sTrr>$82t~_lZUV0Zan{HNT|CVFqX*S)!<<c({3w+{ih_s^`Tua@OGi5T<fQQfdD#=E|2h{zbBuxL?~9(YEjRnMg9ay>m<n$va!?1qOW{7`sPuiD13F$OqtP2!I12N*$pWA$o{U4#^e?b6jUF)AtV-QAhCaMbCQjA81l4X7tq6EjclcD0l2gHJe3%NV&SswI;r|6Er|9VP|3aL0Rqplwx!Zeqw*SSW|lQMILU%aYBRLHf>s-8*&@I)^JH5`MxQ>1OR6w(2m<gR+C0@ve7*V@J80w>jI-+LS+a6W`#OrE-K}`wSa|SNF=l(C)~Nu#R^gj@d1C;W5$5o&9Bjmst}^yG_Q(8OV3e}!dSgp1P4_t@{$e2REfJ^WMHYPeXwmI%l=0Rg%qt1R>4e<_OaxIxnu4yFp;wd`*KAz_y04gJ?DS$v`u$yGh?&x;6L+W`xrcyKL=GQQUOpCCXPJ}>Id0y4cF}bi$9>*I8sVFj1SNO&*veMF4di;>c&jZ7EHIK4bssmU7*i=7xX}4Dd=-I6TN3DGD%?g@HTA#af~mgYy)u^WoBkp)#*9v5gf}y_Ue{pBA}<sMhMt7nD0v)=x$i-dmibt9F*+{^<A^KcPX_Vb?vp(-~O#cimN_h&&^0WrjZU|?!iFYz2mV-Ih5I8BB92leiH0Y(bhlziAi%1gCS&@*Ief*YkKQ7fVnI$;+Le7ke!RKhWoT1wy7)-sZ+~sjy%n?S(<+J=N)pkG!9(83|-jvFmIp4Rxv^9Jv=8wGg~G-#OE+-K-?41yVeEiwY)`n2<1j;3<MxgfwkcB(yw00Im*-zfPnuU@pXtfSXeq2T)P6?0}(5dmY{9Jn=V#=m*>#xuCx#xzWDD@`wiQf+Y!?VcrAr&3~||w!$keFRK}*p7}$o!3!ju<05k-u{U+>a$78o5F5KqQClZgl?PzmjP&qShq3`b||KMjq8D108=1G~_mPqT`#_ZEg(a=fD7qa%uwodb|y1jen{B?Fvju-XCV)C@)7#f(GCTU}i{Whs6jb7Sie(Y6%hLanPv58Ni_xMlad!16orW(x9x>B!dL!4A>Z81a0*sF<w;qfymOV>m98Uu&9V`HH)L6U&r6CuwZW{6TSydG~AQP>?kG&SEYKw9)7`hn0`ufWS!4||HJ??yU4#6XdggOwzwZLP?o+760&gvohR!7f4cVlGtEI&5<?Mn2Qr=H~F0UGZW!3EP2#L~S0sxc~DWkXc>sK5u6_YfN>Bs%F=~$`(MAUa%2J*y|<F^ihXZh)l0K2)6r(u-g!=<wC|g(p=UrvnFarRw&H|@nru%dcgzyee4kkh)fQ5fCXWu;0o&!u38}Mp!=%|Hz{XTA*TgDQ%8p<j|E%Zh<y9c7MJwZ-KamR1DtNAThH6ZbUf*GG~({6YG^kUg&5ZQv?qUS_WheA_Wm$6lpFbZjs13(f$u|;r4sNl;_PF1Qrosrh;157(6K)ohq;gBCRJSNPNVqAD1NC{e|kY_TcUAN=8GGY{LhpL-k`?%sF^RbL<y&FtdYI#Y3!nKpj9_e)DjJp;4hH5CaIjIy&BwZPj<&}?20lse3Eh71D0Z`x`7XLBW6C$)F$8zdD$`w+ekUzpqF~Cu(@dE!L>EQ!u;6rdZ-4TFZ?x{z~1E~A>*a4!`~IHY1=faAx-x^i|T@68S4$Q^u8==>p%hK`qzm7dp8QW0?D-P_@t*>ibktVoE1J^1-LaxrKP)Lp!og2s+!$aK{MdkoX2M_u2Y|_weSp9TARQi?DX}R1fA8UC}yl7DX1)rj;t&eBm09Tzt!MQHow{$!wbgD!S%^^>dVswKlaxg+Gv9=@DXsj@Kd?Q?4xnus=Me@=EEf+Y@_lcQT1vKK<QloC0CR)3qZ<TZFean=HP<kCy|gxEBI{9<|1R&17cYL{Ej4NN(xV)SPJ>zMDo!i+X)wSFP5-mzjf)yS|?U+e~o`M_zU+}jb=S-`)^MGXcr>Lym)VRB(&;vMZPZBA`r4$i4&4<4su_a-HHx3F<1fslq8@lRy1JdkuryZ#j1_gS<?r^?<x@vFkg7I^#Y7+$gr>cH6_;=&<b$`xqt^+m@P~zR^9c=4_3HqJVmZ`j`dX<*ecnIKv2~cx46psAwS923mCdoJ-GTD=3mYW2n^tTE^fC-QGzdan|U`D5x6h#)FF!ITvH0T??r?ZsJPUC1-(U~8u8RD3-ybzWr_~8qQ39BUL!exLtq_9gs6`DSHIJZ2<8Xtx*|3Caf~e;ABWtzJ*m95OczeU1INvMCiLh;%yIUSuyAp&)(@i7%}LDB?%R-KWxrv&WzIKCO9fYy<|0WDEIq`e5!|8nsCUZwE1P}@^}sv%O`;{}r7zKigfuG@IDY9k-z3Jdg24V}IjTC>(+JL?6a>EwE~#=NLtbAI>kJ1t7ev+?$HIfYJbVdI7kIVLeQDk5;@}6ED1sk!<g0x#6G|DvBI;A;7WpyTLz}WwM=)Lkz|<JUIyB+rs9ELTyM~_aSV^y?yH<IItp;wD$jXOQ<{gw`ne6(^5rD(vX&taw$OiP|7rR+@rv4^BZak%?bA=PGs*U%tdgDTL5<no)GQ7K0wb`?Ha#Y$Lz`@fIt2{!yYu&0<HSZ>FKH(Y+eEw`#3XI8X6kmaV@0EamG~`InNpAL695bR?-6t6%l>9l156OfNrk6faO-S&C`eCfqVNN+fft!1h_;~s3?>j8*XAK|G{glGW9jIDLl%G<<te7Zh6{Csh@E^89Ji}oaHAPF)nyrQfA#l$BCQyDzpy(QZerDOp*{4-$L3_&$%Ab1Y_K~^4PSRqVcAgEV4l7GV#u@B_xZ&q^t**zl1L)e5tEceP2O|3wGq&HzdYMKcu1dQa7L@ORxm}|cExk#lhdPSpja|cRpmBm|f($vYb8Tj)ywb$V_Sn%hCXLkrij_j(1Zb;;SDW5h&L6&Psn_>%>+Km9!Hal#^HA;!W-;KOLfu`}5;xGFB5hmxZhMACWIv{&gZM9|&bu6br>x-V+_KkLGPT8JHsiQ|7X3$vyN4Or&4<*$IL(#KR#}*b*vs8)sLEB~{Ubbu@f~E{+aCd$$?sKOvs5NOQ4w5Y!zc1Ij1x}>5$C>8m@xkuhsO(w9w#yn4UJPX;fYrCIt*{wQ<_unZ;8sHoBLGk8w~<NLtK8Bn}t8oO5I^sB+$-vE3sARkH=FkBG}sr2KzyVfLJdj!8=kE{7Z9%6vXYNJW^p?w17$TJ{JP8*dY15)A1(F#+p@7*WPwsFMhSE(j_sOW!jp?3MhBAnAD2y6w#P7$3Ra&jRos!@jzc~a`Zkd<>bSf({paLW~fzRbT&Iiqw*GQ-5N-zIB!$ivSFLu8;8OLgKJ(pLZ9J6#9w~-HdKH`R0pT6?7Jd<<x09$&oT<?9iK-K45%vqOrJ2TT!By=cVpAgcD?;MGeY)khJ#g06Zd1{$QyF%?<b^rp<s+q9B0tc2Q1{GyK<#wDURv{&UrP0&fL5$dz0U8zDutt;0Sc!i~faGVUH8;Qf%SV=krO`uXjVp6$WjO$pUEda+MN<++5>4_SyXL#FB-$htt%6^ZK<p+?^zuZpWv*TWOc%A1M&IwIY7B<Qfu=ZPG+1F(Mh|HNw_>1~WLqZz&F0-J)}o+!)*R)Fft)GUGN-6GJP0$J!Jm3}knLw=m%2fv+q9tWy;|LBL!gHB*(#GpY3|`PjT2(x+wFCdAhINEZooBT2T2GjV0}Jrh7a2UreRYwnEUb8RgF$hC5KHbK@nc41+J(cdCdOL2;wE|^b+3J8b3t3{iVgk+J%2oo#^u|t}OGmtt1e1ZVVQ%DI6pe5;POTv|a9RN5di~x!NlmPW7G<=W7DWf%PKhszYp%0Y1x;orGY2BcGnTEb9eTgzkzQL0@{ifcn$U8#h7m`a1t^}o*sVf$@?G?g7;WFNbq1R#fu4Fn$J`PnkWXdat`Gu4DMK7YxR72P~vF@{GUbuBCXJ$(BFWln;8)j(ZXnMk^r-r%-7=KK30;O%lZ5dE$t4C;D6h{sZFaIQk4|;GN{7bM%dAkyZmsKdJjmAwfZoaf^FYr?9@L3NnvJ{+qQAH`pJuR+CRPNmigS_vkAT6@UU#V1;hIyr~EfTww5W~cjMBj##w8;m9DDvZo?x<<lk_ChA9yj^UTf1R&eNEd3&%dwYB^h2PRq^`$7yNO60dcBn(!==i@8eZ`Q%wd*8x~>tV+2yVz4B^2ZB91^3=I-?L#@WiY6#S^a40sxsrhFdO2wURCM3!oCM0nCFY162iheQ^Sp**sf$;H%Ko6^f4rep5*-*R|#2&R8>P-X@5ri2-aB(m@us`p}2Qzhuhymgw{KUODP+MKOmtreNfjeDS7*Us32x)vpywffg-hyEo;g<KxJkg;ErW?oumx|!|u~|b9d(bjUoqL!D#%C2j&|V`#keXF0s@cS|%*ZAa?j?wjk;qzhi3V{s`+=5q!DmX7K`uq9x0VpXJH8Ou0QBcP;ol^PDC32}9n#A3^uj~peI+7rs5IF1N`NdL3J0{T<fBj~6I?K&#bhm>zdQu7Mfe~>Vs(IsL6B^qpidovc!m#TcG=32n1{NkLz-fp2b0nWP>5kPloUy;nxq560Aq6ekdeGHBr+m$K~fmTKBayEc;Np`bP2)0Fo!jUO!r@KH1d(6x?i|)KIz5P18||up;h0D@+F2+bAH;qxHBdYV0p4C7t=tkVPVNPn`fo&C`S>V_3bQG5Iqi%FJ56gNRw;9%%bXO@H0s?-Z2<kYTNGn86+8aQwXueF`yGEuiF!!1(?-O;fRvqk^RBqOeJwO_(9n2Ur5y1q2*qS;1naNa>LDt<X!H=w1RAHjyl@0ps(;s;^A4lx%#A)A#is&^e#dE!Z)5E$yi3DvW*euuMDoc1#|(G<!EVwIx_)XtaMaZ=4#s%=@{ojb;BHkU7GJJ2z5QX;9gE;%^!P1@zDo~cN5iOWw!y@M!=17%TodI!zk<o2vX>0nfwPLWK4rt7#2f@uQ2Uj{ad351n2h8qiBcRiUO<JoR&%9gUl0sd{@d9zn&tCLg_ZlL(%Z{(!D21{nLWd8n42k(<;~bara14&$^l_NdmYMSngeQtC~pv`{!-wb7c*c)xjx3;g}Pd+xwrkQQ~uAy(A8S<^G^($BFB93yjW#z8b@MTpGoF$aFM@+kjpC)))K7-A8fC!Q#6b{5Pk>FLrBi!15)`Iesrb%wr`ak!jR7OUTkyv?AtsQV}~x%WETZZsX-Ql}p<2`<#lwfj|_)PVd5N+zt7Veumw&D`HgHwCHUYAT1AH#VXUc4;fVZZ8=>YHr(Da0s`+(k&K}*huEECbth1*!2&Y4S|y*A$J2k>%0|8j@gea!PH7n%p~$=AQ}t85&3W+LlX|&x9f3}2NH^V~lqq;bY_kYF5cE!mf75ldMSww&doIYwCjpTLRY3Ncf@^zdCkTXu-LfR29#CA^yI$d$5&ofo88YI-^x#B8QCOn-Fv`(PWl~iIB!+jqk!I-?7?lgc4aVDnFyJ2qCyd2?-_YS=C@i$_+wku|NhR<_1de3+?yQD_#BBhE1NUNTTXYJGNAkbxS5`}Uf^Hdqy9$W_<?<Enf8{$B0|}huozh636vqyi?pF2VplsiKW_#H}kI{pplOjN?zinOdK8+<$uI&8Xq!m%Nzv4dLYTtW~3}g6e42X0c$yOqeiaLI_BROWE8HfW&GXQ-a1@Q&%xAH4PoDjhi*Z91-?+#PR#7K}#)4#|1Sdaz+lkK=gs7-t8B-IQs9xUhYWKDR2H)ZV33|$7%!JcmfLa`V?Lg6N_qN^$DZuh<;gLPA!05}LLX37}Ux)lPb@eXCjl}|-JRROd+dmCZjOfB2=dqzm<SZaW7I&XB0%x$C=hP%BO+?W07S8eF5g*aq74=Dk3;G0mHGfU!(rr`pe+Gk$6S*4HPSXoI1rW=)#e~ogNP~zj%(ZOVX0@39KIO4oMeF>Qs4wH8N6l86W$)$;A<$l7Sl?5*Vgh3^o1Mi0W;9TfOGPQ$_E`aScAV^q$0KI79-#kz8EC-Lh@A`pNte%T&d4zpfnUIhu{pPS0_g;x63!0|Xfh2wc(d7j=;@nBx_=kYE>6YY(XQQywuP_e>)BLO)YO^@FTR{Vy8rr|`g|x?TJ)$&Qj@^eUURenTA95fph;BO}wg_Xz1foe<r<w?k0!1~)$ep3er-g+V8jiFE*Boc*v?&Jl>h_?a5mrF!jM=VIQz3Tyjt_$YJ3EY!c{i-%8l$_#E<_|VHMawYzAKJmVQ3YQ!9Q4M{IUy!+l3#5yMNyg7qNs+iWu&mh@`PXL_NBLhZy9$c+1{DT`d0FCewfRiuS*xd+Pt%WYGlr_5dI%rGy)~iGrv49pf<uZ>u|u(XUkDpH*wiRJ<+CjCg(fJPNjh9=4p&3wIYiAg3#Z85bFBh#qk<5Wc@#R37%5-W`6sVt4Et_u2aP|F81xAQZAf=S+jo8WRq}13Nbe`MR+|SZsl%tyEdldtvNZFYRu<>lfyF>~!SyEW545mHW=k+ZRILYhN{m>tvU+9=5g!Y1kv{T6_FMX;uRq-ttxXc<2AHI#Z3P$!ncYds;I&?X&*xpRzu(T(B@Wv|04+P3B{@T*OGL6|^<b5!7snnKN`awsiA^LAtqgL4H`qk^sN*)*ExN76=`xYvK_gzqtdiB<TgTNgEs#UL;qybVhisZ#PJE@92>xpUI|u#`6gsnHtJMS=$bsKZhN7dMEy3R+v)%R50MlvwgL}e=~b+!mvx?DN9@ewp1bt8W?)Ma^o{;j~5lxwQU1X0EL-{<GmM>*wr22TvCWJd!SP|T>tSq4dGO+^Rv&`(ZinO6Y}M~xL~Q$kw0VmLeXuAV8c(Ad>6s;YxF+P`0ftHWue2up{c_SiJ1k=7aYX85Xc^N-(Wp7)$4REl?9h{C`Q@?HW^+g0|_ODE`N4kKnZQHN=I#AI%kue$5LJSe#t7~K#0&z1poL%i0Z=$WL;|C+M;u7)}Y9haQ+g1kEVJnF()}ik~x=O@3>l^=Ejw5{e-NixXcN4K;MQf$d7*ZiwVNPKTLrxivtbXHc4S=^2y}FR3+~r1aG>DzO+<7Oh*t*+DeUU1R5pf+Xc;yeUFOia4)1ccM*Esr?+F`gPdarI{N_mv*I`kOO__H^C<f19P9gVi*<$C*5`&8qcdY(C^ZsIC`*}|l5<jFwndYw*bK>v&qtnr1sLCAK;AjCt?nQ-5h8$U7&<t86O?QC9<K!CEc9L0_cwZe4b*98Sm+774-DP>4hE$R;nz9vs~12ap;klfkOX8dEpplO;}3xlcg+F=?QaL>affEfHq7eGk8?bgg$kNJwUPrY<w2s%J%-fb#>WUTsUFWa(6Nu~)+te_1lksGy*v-naW7J7OYMs^TY`Kqcz47G40e8K_sO}1z_&a~WS$}K7g-M?z-55yP&Xj$6i)$$QMp`Sf8G72GiTvH`PV{Yl}=r2k>9%18~(~@kooboB3^lwIL*3$EUS~XyU>knDqPhrT1`X|83g>4P|j&%ioY0<ieB0Ng<7yyFEafn%V9_SI-j&7%j2P7n|oGUau#iBQRr52&MvD+bs10Nx?8;nvdkZch#hZ0Dd1IJT)rnBCzmla8ce%Z`C@O=y%MehjkwISqDDWa#c1l72IEhS_VXCuRXm8Ehzdid51$<LPTOsZ(3E{Yc?xawtvJ1;(?%n%V<a9<$lA3buC(&-cTG9i79g)Z9Zx=wtFz-e|A&6abBxEe+37Mr92W=qcQ~G7G?8*!fk{&k=|4&rI~eFD#&WUyP{%&o$8^+^qO^pvRsp8+hzLWAwko<>tJN?D-g<Q)tcTftU@|_fztdn6<}#$Q+l^$<NL4TYE)yAB#<D`seZ)2!E7|fwS~jd&5=1mwoC#EM$Ak4PtnKJtRxO^|a#~!r%66@UP}LW|5J)}xo2M+7;rN-kQ{2tDKAt7d|53_ITF5k7?K&>s<JtqSttIk>8^KIr^RvV<5+<MZwbPFmi9W8KocKDC8<lB^j%Ts_{BQ~${Wduy>H$9c<z52i_o;Ou<;EFmYHTgqc$KBCrKQWj?XDn~Bc?jo&y&Y@w|9qkC9W!W>L8)sDFUXq4nu?sWNj|a|GFA2Ba1!(d}RVW{p&b%#=d%Vs*_4>$S{5ZCH%w$xncYe>x(FcATiIiYf0qEtNw=u4D;3uG|~0*O4NjURUf-h1xy!;9XQI-rumH}5s<F2+JAK}96v}~UBOjs1A+-o^=(h6Qz7V|3tc^=Llwy8%F-=JDQ#TDORaJKG$pDU7w_887*6n7<t>p87#7!(b=L>fA2#c*2QJJhq3lHfDN}H|_Vu&frZpXp66A<fF=fPp!lwYVXso#CL<NH+>t7^h#j5h5OmhYz5#Lq2@6sPSzeb9&#n6O>DAr(d6k3NaQ*z>(X-DBhb1VunQ?$z&C{rv|+l}uaM$UC<>;bayCnVjLx!J(%h9%6cb}~(h6vx;^fpmrrHZ)#v`-(rf?>Zs3)SJ4B?e$^J3G_#Bn%4p5s*1pz?X0&L!5LrflSkSqcUZSt22eMhl-XwA;MP}Dvy>U^Q0RmrSN+@tIl3hy({rGP%N>R1Xp%V_&{{WIV$gDT`M3QD3hfQnAW<(v#AeSzzqtI&P261#GIb3_O$iG>BWiRcS4sC7DI=j&ibR34&v#}4tihb0J)t}ZLZE5u;Rln>%>Nr6XO3P49MNp7rVdsI{R(2;DhZ;`83h1r1N^*1H~fi}l1*lW6AJmayKl}xk>bEY2+j8NLaP|3ML<Iky~!YBAo2pG*)my7KR0TnoTb!uAaiXKZ&5YlT^{H13zD`?`sNmkn{mN&WBNF^+~^CO9Seh;h!03b^DEFzS9_6K@aV%;)nrvWc~)#3$ANIZW+o8YG}JWjdRf{tUl4w`xa0Sj)AO#zOUP81r!FEWo#~DUg>>3XcTA<VE{Bnck=FlP^1ty(`?4I}?YY-%1mSnF-II(sSR1Ptxa5M<1b;XP^2V5S7*&c#g^9h3Ty&CRf#A6N0#FySCSJbx*}}xGY(x(`xaRR6YsWT%L8WeN$eqsD+a#OdP+c`pVQl|sOTG?Q;qFU^%r!MyN(C{&FX5|ryIg!eOYfp1o}Z)jnieobo5Md6LBG}lM=bECfl5H#VuQ-%w7}D=(4;_h%j{1oVt`5n0cZXBWFO2+0Qa<CUjSeLTmZplbeM2bdhKTuA)c7<)u)W$YZ();7hV+;7xj&`eZw1}5CXu`AGmNgbT%r&{0$P?D1{64^Nc|@fYM*Yh^Q;MpkaoA<U?z(UF-uWMb^dGp=$^Z3!~XG`7BH#LgR?t^Ouy|CPP{lxDbSd$$goI1_m7_Y%vkfLa>Q$D8h+PR}qge$`FV{W8=aKAxMcHtdXD;pJ)hWa3GEd)ToO$l?6A*Ac5}JA`_Mn6S1|eflw8NkC5Ul2ZL;*2+<%DC&u&nD6<_R*e`D(c*Pqb$V)Pe9qZ*POIU)7u@2`9n^5H;7=$0bS8#V%zGWfQaY&kBKK!9_+&**9Ks6$;ePC2FEEC?l2vo!*zOaf;hS={wj{Q`l5SR6R1gr6oG|CzrlAt0ui9Cd#nBmaNgC7l^n>CoE7njFAf7}Ye;J`RH=S1PmF+sY~RG?(sZW>M>FjqF)iv~|@V8oyKxG*~~Jd6-D^*iC3K$$B(h&<R5BLRcms3Ht2ZxSH_gvCgZrjnjgYf`Xekc_l(W=yOk>HUWPFy>T`6klBrR%Dp5py-~>e_S*`rp+MwY!(Q}JZ}d&^-*168mwA9%7|P~t~t0eMmK_p=K+14^R0qz#sh~ZP0I`_Gi7m`=D*BNNK2qDwxq`A`6Yu4N<YmeWt!k9JX+3I-Mpx=4dTFIBac3Slai!;)cCJjF@s>RmCNV(JUgt?h~+CyiQQ<~FTi4EwZVM}$fZy&{y0VO^^5@fVT(o8U`9RZ)PAx%;5n!Dj7^L8>O$L9TvZcDSF9}v8q_g@)yU0=6E9i$E!@XiDCH^$YjJ<+-RMM0<{G(c!0kmkt8(K%rMckscK}6;^%mq&RCONmoFQ*y+`0wF42Cm@o=<drrEd?F#giYia%*EfERi7vHNG;5a}Yc^mnYPgo!G>#TfkEu{z_h={?@>op9Td8fqvRUtpAax^<;tvT7F<oz?cV1OJxGUZ@^Xa4wa;I$w`cg5B<S7U9$`6J+L>-+ZhK|lR_*M%f5ni#qf%@y1kpa%K<6r8~eB0VrAZz)smS8MKYWv_30A)h!t{X1yX@_a&edf8GU)#^Hgvd$J#t;Q$SQ8_*0bJ=O6EKZZ2CN7Ns%Aeg8vS<!OCtCRrPb7oz#ems44@J<-J5_dbZW-3^jB&dhE7N&>Y3on0{IU9v{S(#1B0)V02bQ^9gh%2MDS)-7#k!J^R=PPGW40<{t`EA|BZH8O!Z>3)fzP54$I*IDdw0p&ZTske6WTzGgnfX%ZV6tjhgl#Y;wKLl0Dqo+>~x9`OjBU<Iv55UyzSQ`Ye$UeQNEZjVdX81<C4xWu3R%+)rYMU4JfFx{6&oVH3?7fU3@{yxO+A~RH*_Dh;m<(Gz-?gK}vP0fOkhG67$YvmxMC&jMud?huZ{LMPY%?SzuGSRNh!YaPio&)x=op<i-d5sQEOG6|{BPp(DvB)q_a7#9vHLQ7!wEmSJ>`)*Mu(s0`3DR{rURWbtvrdI?i>>ZYXBO7mLkW^-t@mspDwSlo)=;Rx1v~1Qi@s2@Fx9BOd>9Ze-$^i!(dZ3wuHlLB2wf6=`n7y>Vg<yMCp3?mb8(BiKaCs4DF*V<6J`slzOXIjg{Ogx)6f3pF?G`FlR~GA@t9I1J{}05k7C=h-7luL$Ow6-l_c;MTNDvkm%1ZXbD7yC*9AHI*jWxO2t}YA7-~+x+NCxM3K>wBb9L%iK(vZX(rD^*x8mSCWiAXp$F8<Wcfo!jO&u#MM60y7OSR*BS>z4ld3OaVupj_pPLTEE{0J9*mJ10K)j(Ddqhw8b~(NgIW_u=P@MZT=%zamlKI~Zg!pJC{5k<dr_#BO{ljtx7~V-7gj6L!9Qv(8+KnD-AFA$&PE+gnUK@_S8`m^Uf}!`O1RTgbf2+emNnj~^iLJN0$P?uA7NM~x9_-eb!;RJxusOHe@t<r;UbKHY9wL(_v7NX_bZQ~D@ei_Kl;UxcmR9Monw=EPszfSEfZ)S%G2gNoNOto5b3oNiR-8TeUb!0bUC?NOJH<1Qm}Yx%&MKn$l#$HhpfiUW7gf=gFV6|9+caqQ!eSW0{@fs+UP7)q1+J3<gR`n;!XmTz(pGS8O+<0-_5^=)$}G!fM&s|49dIAX-R#Q*gUtSQeG>rRAY8%Y_&fnq$W_LVm&8c+<lrlnG)%?R{mc5EO1{r^VIit!K*e~mKh+0`Am#D;rje?5D(MFV?U-d$QuI(OUU}8KBgPx<!YC*^gY_+=QHnH0g0YGLKVc#Ky26aD!;~Wcn5UgyXAqZ$Bi<BxV3JBTb6J_3t(b~PS+f3v94d<^o`^%VwF&89+_r@C0yYHlpwWAXuP<jqm-x_z>Qpsl+W)MF496_!z%flw`;t(RRhubZ6l9#g+&Neh)Oid6eZFx9L~;El^ktLmpwGqL_BY(hBD@fr@_IN)WOTQrlcB60(5M2Rq+1zbNliEGoCE$J_gxeUppis>@DlZSDbDYGK#itIs1zdfQUC(uwEkXa*eAR|f$4MwzNNh>hW^^&u^R3%0MOb9eG3E16LkRr2d}o;XQG_UjLzy~_ks<Ls#gc#kLMgQs7u^q*t)i(VRx(+gn-$BG=vuJHS-JJYYzZhHdq&VoY?T8E2lN*gRfG!vj!l&5~b0oNJnvU&hNm=RrLR)hYX|Lq7M-A7Tf<}0Zu%HxC3Y%z92nq?~|N8qDa^j+uJI_DMQ-)29EZ~_<BgiHJv!Aj$3z?k&6*?{GA94HJM+|P^=^gJTk}l$9^c3uH6@o;lw@q2$iSkfD(jkQCMQ=cXD~e26_*rPvv0Iqd?o}o-mTOBWr(du6%&6b%uP?9gEpwJFZx?Tl+uhkO@45m#$0x0ENJ|riAJi-7Qiih=%7o8OQm+Nv5qYA}cH&Pk8udb|+O&UI<UaWFRT86P*Lv<1|LU`W?r!HdK$O^wO0tbhRm|s@F%%>(J0ur55WzD4=nfv)OlrN#9vMjMH=pPpmo8v5W@{DIS*!VM!V!mh8S_+N`=@cMhe0WKc#4=U#LcNW~p25f0<^>CycrX7_hXhh57cY4Ftcj4Kpyf1`{Fc|3aU$9h!g?T^W!&{Hum5db%uoB;&XCYtD0205#m89$mbtzcInuVrK_0A{359)L}T0~<mCjBE@5>f-{iaR8c>GD(?|3|TIN&g}t207L*m04+{mm#F3#exT9!s8MwBccC@NYQNGf6Ytb0PJP_2UH#riYvk>Fr91uWRAihhvQ5!1bCc}g9X6d+6skKN60-Z*19zPp)_m1`S}Dn}=Q29EtTmrG$}-;3p+jz}SWY9f!)DU2ootq|F`-Yb-S5qm(Z`7ZD2DPYiqyUGjm1*AhQ7I90dh80`x_XZB)h8;dm-ZuO>0cLk-Bcn+7&-{du+>!y(HJ>s(SR(m`V2Q+{;B&GFf(Fz1VDq^|SUyC}!yoy$=is0S^ld3JwPb3DPzIBO~IVp`e@)5Fx0zuz)BCFbT1;MYKyN9r0~illjb9jLuh0&8l}%UPg8_OCi-h$F4IziI{PEu1RY(yw^<RXAObxsIfJ+Gt2?OjDR?!9D|BzlRQx*%wdB>L?lU)v}XcWFOY&laN_pMWZKiillV)rz-7(Bbk!GpkVicY0S$W?p=92DR<8{F@gww-aoytgR#5&h4!Kmf<v?>n$>gJi04S}Vp5%KiC;*M8&ir!58FN)6_!QM2pi(K~Q*Kz$`|xSXFV{B@Cb1x4M>v#neoB`xqNX=dlHQo3C+qOEKnJ=TlyFH4vPAD3&q<-DO@5wRJcSGD|9awlst&RJHAKa8FjAhM8rblQ;a7Ums-92vNU7UGxrOcbcU7lx`ja+&j>_*z*OaJXn{L4^O-d8B&L3Eq5MT0MTVL$%A2c!LVLA6JjpY%pNwh2QE(e075jHZn$5`(i&n?g)MiB`Zm^r07Ry%ir)6LP#;~)Lolm)#*zp<g%NTM^Pf-CFvNj5?gxcx*gWMf)11PXD_p*sZMxG*x)GVQMR2_~|1Kn6+HiZ!=+=n^}7`rA4zEf^$7UCCycNKmOGN4Q-ks9kK+5gb1pZP95{XJ8PvE21NoXU?s{5Bw2#(|n``sSIy>`K9LbD_ZY1?fZ-ekX<G^Ye{Uws&HQpdI-WFc~-!%Bv^wUh*RlCTyfH*=;v$v34tE$d~jTgp-RYx5$wx!!0PCSr!v;E!6w`d9abhH6>zKnT39&Qun9(W$GLIW@y;Dj)F@>`!1%|Fqr7?ya3nYf2Dk~$Ae?_${!6ST9t+~RA6TR12%e}jZ`*$vTSQDXsJb$Kc<M*()w&4)qWt6SAnw5w4`bV8QWcH4&O6591Ah!vNA0LZQlUXGZA)FfaG)x6F0`!+7t~Fw8ArL1=`=Mr3Gf1Jtc<0j{-FrRtRR`rX?MM{)0Y1V!3Bs1Bj^Ya1@kem=q!hxQx4G^ft7pL5R(}}&`)gy7bnkngJ$}eq-L*sqe2Z!G)gHR;n01<u{on_n}lF5T8=DG;smHqazEPdL;Qj(Lz(1(v_$Zjczjz?(Eb*Lmb~dPNw&|C8bG0Oz{Y3*U@r8!27Z*2DlD?pX3_$V13B)g^mOG%tUyKi84As-2P*+2ujYLbLV_v{%4SGHq^6Zg(PXp~*y#%pSl_8OrfwD{&1u-ZytJ)s&wvQ)i|&oY*EG)RZSQeVc^8XybI%}@Wq?ue|AzIx>J1aP>YAUJBO(mLyCl+HE76q`P8f#Y6kx*R9f&ApS<K2d*a<Oii$nP*7DFBZjCWh6VEpl4l0vp5=e`O`hGtW?c=Gx+ZXb=nGaXy`>yny5+JfC9vGkx5RHP2erh;Vsil)GBD7fdZhiRqA$%Dt$jQQPn>5sKVuxKK&W}lg-qsVX-1R~7g4I*f<5lsR;L}@VZ7`F#FoNGaTYY})FQIdPYn=H0It?lYF4%pV(1MDvVR+2#|Kz9xS?FI*Olm$kjvC|2_aRx$lija7#(I!bsNlWdOy^@5ULAY}PGXOXMHvptxjJlwju~_PNeX;8&t=Eff$E#kb>e2_6)uGP+H{Ed?s+*p{-PxfTGUZ$nWaDF;3%M3Zsl5VS0^4oE7EFJ}xb%twkxR@$LS7NOwk|><6pEwb*LB|DUVUEzka2}7dI?J#kg%$%1E0|1J=>^aEFGMk40q3jp2VE1eIyn~C-kfxIBLqFvDw>(9F713@je`iU*dBC>I$SczrS`f9?`iOT@sIj?A^l>f!O!ZHno2@4c&W-U%*2N=%eLT{11L!yVQ?rorvoak*1&x^1GPo5P|Qgu{N95F$e*|P@GdpAwmS59@5Zg$wU${LnI?9EGiU+Icu$$%3uz!k|2TjL^JxWWFrIe>Qz{E<%tO{))sg@*BGZ+2gtckU4m;xNmxtF++eY>06;!zWSYV`6_CtBP8$o@+heng_UtQTswEEhO1Z~Q`b2?7w!SHECB&<6NTC~N?c=z_Kv4WN=an@dbtmdEYh)zkHW5fN4O~@CVqHP8s-M<%zNZyCJvqADFDm$MWF7a6vpXqzTt*+ko%5rOdcbh997hEs@_iTxq5yF7K`bGh2bO^B?nxKbE4QP;AOI{b3Ov`fjzt289H0-o<cYUI?oj%U*!#z092Qd;@F1}cSzJbseS!WWKnyzCtKGU^1L5j>KUwxr$(D9C$TpoI9vC|5lh@fHyeq&E_Bx!QHYi9V{Vzr7Ji|69W${kX&k{MBI|~O6R7;u?i-z(XxbL{aWt6iQ2%%$FD|Z13YR}H-JcS^R!^fo&Akni3xZWx3lMro(>{m}kT_A~dV(9^4$Z!WxCwCz`>>=0M-XDMwgI`KWDV<Iud2`5^S_B$XqJZPb5Zg){NNEt@{RNc^B|T9z(!Jl1DBMxE9E{U`bJnd}z(_Xlf!M;C6zF3?JAYAW7HMt=rjBfGvcu=F)S4-+dU820<+q*E9@F&hi(p7C-o(jPl6Y4gDm(6=(1<p^rqv^AD@>4T>fja|Y^AML9kX~c4p<z<#UPtyWAULyb&RCZ{uE^$)$4JH)PdJPGRCU&kw4hhmpBYgBvV@6VIo2iPWas7#>*SGok>SD$-<0#q~x@W_BFc&?4F<*hD+y}F4=Oq=?x<C`Oc|AtUn$QNrq)+JwWwkkg(<rq{Gyp$PkM4C}if}$&fqBSzSx@P7O=z0Wq3$bm>&zJl<+Skj=oCCS^W^j7$N81ULMEkZ~biGl+zQSlvL9C@-s}R2C+R=9V2!%%9K3Mwz)$SShHa0&#kT54tr?dyvw|rC3NS6)D)x=15PTK2hOYsZyr<2@ecBDl3tbr-3WZgE)V|<zrPzU)99~CG?<cT$%emkQzV&&r<FCbEK`O`wb``U~RY-eE2Th9~%7kgt0L^odb+gk3HWAc;avQ9~YYb$+1RxwsEdjtT5nRO3>UVtF|5vR#IK4!X_p}@2#eY&Iw`PB<=<u$iImyXou^!zQ8T%t>LOfof-dZ-~p%(2q9<ArDH!lMMarnE?TNm6UpxVd!I>$jm1Mr|5}PSEMNC&$Jri1Dmx@(t0;AQD{l4!aEpgC2jK@Zqh^g<F>R>R|2+>tq{Jz3@EQPIg!hKD$^$1h%eAY+-#5t>V#;_7GWx*}6A1(*a*Q#IrBTl$4(`KH$&mX)2YRz9mjJ*_LJD}`@-Kz4e(=s!U?NhZ_Cq>&6&1|-dzsH#Z0<vrJ<70?6vXS&*b2+VIBR={h}J68u4@oihk`HB(Jxk15%|$S?G88~h0y#3Sb;P}h&Cn<uZX&By%jkZl_B(H-58IsM_pL&B2dsuJrPzA&t(WcGU0J>Y;(*&$_~vYKbx>$Z=9>H&uKD_aTO7HuAKg)hvRu#L1{yIr>LU+3ermfEpt40w*qV(lzK>aUZsw|Ra-`0D+!y8l~+_-2l}W5Y4jw$syX_gcv8wcV6z+Uf~3j;n$N%`JP>PW+js^*!Gh600}72oGJ1L|f<4j{VfxsnwNZwWfWo`oKR%x@#*R9xmsWOfE^WyzXWwJ4syYRL3UC5H0yzTlZCq*`(|B7Fr+{IJ75Xw^Jf=&t1V{oDVg-uIY<!qTm?3gRPf9Npj#DJc?F-kiWr{;l4bBGonX>jUif$B&dUUiC4>6eWD|?xkMGM5-(jY8c*jSb}u~;k?i)*-q<${xQ#^PnqHzG0$zhq#>C>+0X#v}ayQLe8yxy}(5BE2yq@ytU?*~75R0x?U3<ALrw{~=A6NoR~OOZKBiMlzz%@f0Zf8&#zS`BKlArJOZ6LqvErWenpA&cp;HvJD(WB1j|>1rS{cq}P||>kkef$ZcT3?FI+eMh+ezk$369(jjno2JQr4AW`Ymm{3MDn$V@M;T;r``Qntzrb2P4-g{m_*EoE>>b=Q(nukd$xPcmoNxX9AqoE?QI04{7V|dm+SfPcIBZOZ|dnJypd~EH%<3R-rhU_}+1W07!>4wC_038Z4-06R%(qf38S=yWT>AeqKLXfaP#PKxxi|34>Km>>bu*J|&<E8i!fIK)j27so&lu^YovL0D^A0{+~UfyV0D9%|YOnA`X#{VkmWNB)nNu{h;IwnLGcu>(f>73HO1n5R`I*0(FN*Xkv>9Qe$0g(mXv5|jLj=OJi&N*j!uV!QMjaO9LI6%`iu0!}zu=OSAgR~Kj&{z2oCOk+Q>SL%%=>Kix`N-<7vrj6#%2vjK3QWVqjtip1zc-i;6k;hrk$tEQY=fzQ0g;CZ4IUteK#&TdP(T6(FaU|FwU~l~0|8m#d`z*$5D*D|t#k)7s*wX4{JX=AAm}Bq0HN@h-pHdFsnh|&!vYQ*5dITKelM<1;iOdBD2gBg?gmUVLckA-4oA^d>Jrzs#DxnwTcdM%eM3V-650#jZ<QwSRi8XL<Fi-3i7BKM*XS7)H=*nx_bM`G&X`{}6cf$HcTM|G)4x%gIFn4H<<S^gXrof0kr-=315>%oeocJL87`E?ap{?FDlC-KPo39qcWESLd=EwYRL1<e;#8b;qbsKO1+b<H%B9DOEXgsl*~~}9Fj*h(M(8ikMyzG+Bcg<T)!BzjA`YTXQ=Y!G=bZ!{u4+%^X)g1y^7@;5k&^nUw48BxiIqFv<q{uC-E4?LIkzXnWoV{}+i1qt*i9T3+4$&*#Q%JDCMJ$$N2FTM=b`AL_Abu<xh=yv_t9Oe6wxx~Ghx>Yh~XF(|Jq6wE~$iWoYY?Li-z;>Vp_dFnsGK~EAo^q9=pW#LfqC1RXKlC(VH*4;u8{TlCbb7vG9tD<q`=4IYu0%BNHm*O1~#{wLO%m5>(=L_M{HlN?o`198LSiCcRE5Rvck{P+Z>3e|K#txS7#M2($E@&4il=ELd~4<c89qyPRD=H-09a3^6j@;NGs%`0kDG9Ig^1lqFtu#%7}^KAyKjhtzXdW<IDXQ;ca~rm-YB(>#Z1UUvHFYoRBDB7HE-d)62Eyq=+AMhmlNNgU4bNE%&d8cl{>JlBnZ;n(|R%Cm|5z$Rce;h43!MZRFPU{7#>$w**?jw@&R@~<n#%cA(iRk384lwB^nTyLnyr3$oBs#Ff6D2j52KD|tX7)yd-HTNp^)+n~VMWKg}m;PM|iVKznz=I+~$EnxRo;SAkY!s>MIx7uD`R&j>su8|rfs+Zvz4q|)>D)%vYR*Xo?0@e1Q1s@o{OFwa>pb_;WisTZ*XeuRUd*07YqXq!jwjCI_i3YtY-}zzo=<zxUoP*QrZPTUR%O`JwO`0ltnBE|ntHbg2n(49ivk36OAInY@uk`h2o}eOMnj{7q50w{^+PV(GaDUykAO7BN~6^GVRPHCaiKs58`hWJgY67Na??m5rUBqW#8{vRxxCM}jER^Lx`x2uWbkGA0ZevJ2nu#*+3TkKijj+~!QAoIHi{4BRa6`}P712A<=&Ck`O&ZE*%WA9j*1P8iwG)XIm6t^l4=WeU73?B%jG8Cj1%Ko#x9KprAH*gW_hG=slapwok^xv);J@4X!4^t9HR`Ia$~)i@^m3-CK)oA8Cm&P)qYhKiv{$R<N^g!9;H!r(y#uK`-Q>*)hxkLq5N3FZjcVrf8;xCt~TN)Wi+ZVM?|Ehfke#~49MTb7yMFSqdtv(f(HM`4Hfvtq;t+n))ULOZZmPis#l$j4Kp^~CUf{()RB#E;&$%N_$Yoh`^Q+Aqj**>Ho}Xu<|JsPx>2;w%15TDScQWAzBwO?6FSJjvAQ>1SK6wa_1XDPqnRZeImXdK5|>D|?Tz1ZZan8_={=1PPv9i_I8mXJr;S;ny$e;uWyLLrjdncyB<C!#KVxM7MQcA=+z~`$RHLLpBk7<Txqyhj%)05U4)I^t==YLcAXn$pZo2Nrv0Wq*21a{2Q&hJ{BSV}fIa+Reqn9Nc8*uIKPS0}AQIlbsx#C2llu(^gw}x0IJ6KQR63dmP-#8@@v8Bruu89+8n%Y(x-8`T<&(Nj{ryQPxgM-u9M3YS*Hi6kan>>ql3uigXvS22Y$yh#F85tDDQJ7aTVcdjqc>ZOGkmsB0_bppcQ>Ny8W_&k4Fdl{hG3;g81bLLxT+tzC4lqKXgF_nS5sv8x!h;9nk<xWt&de@vzK2O3ErHg1WMs??W_W}<aCsIm+#OPWWE}I*$x4#$D=4d{Wd&XPN=o=umie#ix~^;T&iY-caw4DwII(PU)+D(yT+W)APt1LqGF<MHU!J9^>a6mxiqjNDQ4(lXrq|ZwvdoiA4%0kX<<*l_kg61wOwg@qO*zXrmZ>T*YuN-Rh*8u;xkb5Ta%+O3CZ;zrxh6Z*#6-0W%fv}u=97kbB5`Z}(-0m^SK&cxc^*JP`zFnysq(3UIm6wyH~9o*2oJo%0~#&O3_Kn$lVur=vmkbnp6v2?GS?4leK^wQChJa612dk{XeO5~j5h(AQp%fNc79e2Tb|;(8AaFkwi(s;?01thN*U4kkN!^?o4@zuJ9r`2jw2`|dhZ~{u3=YuZ_5yLOa|M8baAAt&jsb;@sGD&Jm;{g>A!=heH?Pf!FJ72@_T7#rBCZ~G)52l*O#`0=D*e-H3zj?vlPuN!9*B-c26Z2NoYYWl#!@JwQHqW6F>pOKmaTvk_tsK@j#E0B-b9)Ba0QwPz0516lE!?j3NvS2nYZG0000006JJ|UmrgRKmPO4cTE|VhBmOXPR~Cn8hf!e8vq7R3U}58!&*61gFa9W4if6*RRflm?XMNzwh+p}2vWB1Krdp7C~XrTtL)U~Clg|)##><jDl}UWE`2%EfEM0T-uN@V{pqa6@r{0mpg9n7-o6dK4=N#%6&)4A)c0EukwC3K3^HD#LL9+)EcQoZkw$KlxVD5I3_y4X-26wRVe@YoZn|-|>9I8L4AO0cA)d;KUd)5rG3n6gk`81|I)b5S6F8XHzj#8}Q@om4>z+3JZ+qi|py`J51A_i^1bf=Td&LP7*gI$4X%i6n6TV#ZoOI@EXN(ccfDUev-fpGy?*yNFU@JLG+>KSH47jP9xJUbu*^+zLnQH)^-%HseLrzK+M!i6W|BRfo->HD`16pZgrkkYo+TsXZ2-XoK)P+UxG)5$|n#z*>p?HrQb}a?TM?Rm^rN5HzsE~^)#^DM^o93f69Z4H%>i^XC%wHqEa4JAJZ$g9w3Iw6xCvDcCOSpujMZ(>h9Q%_~2Dj}63OmiX?eIoui)B-105{2zG9i+4U=d(4$=Rkz7ywLm=aYgmm0NgHO#mZ~>=zi(!x&>}95A*7hIZ`v6|b!3u$LPmi>4=^d4?uNf^c{rE4pR&vPH?kT=#t{)FhzCcpBY$cPcLu#YFPd3NojEU!9Hwq^qR(vhOm5*-Qv&4L={BRv}sB!T0xstE-F!zQF%rQ=OD9quQSr6d~{hg^X$K==S35pfk8?w^MX@nBs1;jJnZue#LxB6Fq_+x5Pu*mkp}Tf2c%GPEurL#V)|T2^z+fo)HQR%t!cleK8~<UsJ-u;-&9RYZT@*CAE111SP5h4Vz_`_o4nor@ekfte!9h7=eRFr$8zG5zB(4ndY2Nd1|^d-)r#r!V&h}u+kB35e$#(-Qmg;)TZ3%xSr;ikdpp-6Myg00;qbGF1l4-_i{!4VAHQS=2HpkZ!@lty6+3Vdp94jXiZ&l3&zkzZ;xSA)_wpn^w?@=jFlG5A{lXX;v8c{@$L6g0MUqq(>YC8nZwEyjouN~W2!LqZt8WG>WZ;slr-z%dV@+YT5ZS*(%r+&{BZnzt>|p*Bf53=31FNX&@uv8gj%fLSQ(hJc-x6VFZ_ASmNx|RZ(%cPjGfZleSI04<Obw5Sfw2wNDL)9VX87JEr7#V9VAs_1o<;@DGO-Ga3{7uKVcAnwl<Mr;?3rUC7sm7Vnfr*xre`KY36wNvzeMy0zi4Zf76o*c7ZQ+=iWD|{2vp8sXEFNY(X?1@sl>~qbunjvX6R3=N^L9f70TPqG#)b&!Mn1IZrmzl2Z%x!9^WC=}64Ja{mGbv1p+7o0)N04VBXrTFrY01Z33lJ~vGxh&*AyXOCy;=mkRw{7#KnBj0geV*tn#A3&BS=1Gw2(O^jVt!+l)i6~$1&}z8x{CS~VtT{osmIa*{`QZ}XW?ZV7JE8?FtPkoKwODYEuIQ6olAi9y80y;D!~NSdtbD}JO^c8Ok_NZ4z#94g+V5lh1*ac~9`AnLgynL6(uVu=6UvtkB3OMe$lMC20(dW$7Z8gZ0cc;Qf1$qNQi!?w!1re#g-48pIay9f9U0;g#c_i|DGvUa>WS*T3nG01)hL;amqJL6KH7{?SEh+UvyL4zJ*zC>tGW!&N&=9xmIV%mWS62&*+V#bMQclDO58}>u70Pr#1Zyu=ddmW%1o3_2l20dq7yib|Ft3oW4r|1D>+LX*7xYmLf>y9qW6~8VY!DWV<&rKtO03e5?BYD@|YXK{~bXV-_k60Uv~dT^0xXlX4o!Kt>=E$Ocm9~Y)}_(y9CD-_+cgl7Z^_-$PV88f1|yvT3*7;K*BTG-kQ!GL)B0yeXmun!+T<1D>5d0F_;o;Fe6~MnSIAz+laH$7G5jrD+16+6+zK!Jjg0d>BN5TK4ViuW`Ir_A*D9SS$gY!kQp2~0SMB0v)2q+(RE>h#P#q;`oibIhlFj0K0JER6E(Iu6GR(gIaUR`qN=<#3&>tM7+hHkF^YJS=qW6Zkk2@$VNQqnYb<wkqPH*?`BQ!DlUg=m_3_pIB%zQbGnFTW6!)q35NxBsV<nJryhpsS3Nn0g#4olJtLrFrb;G(I2O+defV4N=fH<g0ur35)!xjd^jYPupfLW+(i?)QW`V5m!G6;s67Y~m=PhT7&ASaRfO4Q(CQ6JpfN7!zn^W(<c5E~y63wAPGIKiOM_Kwq~sHrtLv>Oy(zFO6-80o3i7(*TKATu%U6q|?tYm*gc-|5<>`7|!)w;$i(p4sZcEXCEt7BI+NTF(IXiWqJZf0T`8#<=o(CCz*d;m7pCMD@H1Hu*!^?q5y(>`HqBK5o?!&q;-oEL5z<uG(Smd64p!EUn##;{61j{LIkA@v-j(NAD-ZfiGlHr%&W7Rs}am%^sQk<jMw#Wn=VoBVQK69$ldnNrU)F1C?Egu1FaQDH73Lt@6&`y+JrwwHW?uP=O42hGcXtx}5JpC=_eg7Br{3<~eDzGP`MvqLfol(reX;-FVHomv_s8F={M%SK;%yz~Hm4&;A_^tQT#I+|#>Biv$M?xt$eoJ}B9*9l+U4{N~7hUDCOkpmSr={SlG=SgVBdm&am|Ku24#pro$r$sj|TH>75aWFVWxJu+<>8L_J*tW~=W#dr71Hmcq{ZJbGmQmEP=3xo!}hHkUfjn;}mpDAaHH*7gKgrzK%RVbRO$6U3CdukCvi9j7^oH$|~xb?2$0u=booXXCj)V@kaxMiQ8U6M)Uz>gKg0n;1H&ZBWHI9;jEBCPI<6deqoi$6p*v`tv?V&Z|=Xi2davo`|0d}GAa@r7Mgz!&<%Z4_Im;r%LIW!h~~9W-q;0~t>k5-@i5c}mS~|3S8k1T=yw`vYya9}qGm7=1})Qxx3KBPXKu%K457Fq7h%je2V*CRCPKnZXWN5%<f<3#fiI*bnIn2A_PK!PJ^JnvM(FaSNRWt(PgA)jQazPa^_1Da3~N$n5ot9K<61uV(GJz^DY+wq`>d3MFbRHWZJ^u-_aF6{54?k8M07t5c8wFqIKYxmndx>_$qt3dQt*SoE3EBx6%dcaAl`PF+zIwUbCZJ9vPCAnjB=&3ram8nBm5PD~$B*?T}hg$cLUR8gdvBH^w5NWcj33xhPBDum>4kqigfV<mI<qea3gX-<<+w1+XS#rxmG^>~(DLKR*9dO6UB&D}=N&0?PDDzJhF$jh6FyrKf#RxQ9t`je+rqTTS*t?sB?=aA)j{}e<|v>aEgDtzYkP5R!_ICPU$TVZ2NA;w`R=}v+5LdBC^td{ijWEiLDCAJ8ktAjnJS!&5W)o^GMQ!ED~nreCSNv^kVA9r@x$hzVq2sZJ-g)wo9-FIsoB|;u$<3tS%Q#Tt@Q9-zCh%nG9iIE77{yGMj@C(3WG?Is!(XX=Q%<kGN*!#nnV|eBnepb@2DH5h$lk^u&=?6xvRVlh@7GvgkmAu3k<K8(IFlj@B6?rfOO@9LSgvOxkF94Jknd`Ef5ZMGeT*s;P9wx4udIK`ogFo~HTN;L-CdM5$F(RAr&ULw}zKaP~pfkZmmK5{a-F+*h5ez}}I%90~q@58D{Y7aBb|_P0oXxvwcaFcHFUrs&rKyhce3~9D0IQr~+N)#BvZC2(6Gy0qi-WVK6M*Q0Mjoq7ZyCnC(^i%EZ+nfaY6>$R0_%nq)#8i*!ECK}*0%JeRER*P%DxLYf2;$Zbvi(fpk|)RrC`=36%Y;CO1MU?29uS}mmt295Hgzu#$&Fhy77BC!Ml}AAfb&1Dp$2RlcVT$h$pjo{KE6{HhIjy3oVc)&_3+BO+JK_hMWx?$0~^q=wfuVU;#d<-en~QJnGXYuS33#(J>?#0@*Wwkrc+FcVe$rL}>A$G}}ANd$S@B?k$=fOwTJqH;BN`JGP3-ZS1xnobCSaB@zI0>Jkb}cEg3g$nC<I81x-$z_9k^-`n3|HfVkYW1vW6K?0Blbw5rF+gi{aR2-_Vgf}6u7j@vAV8GbiT&rJx;Ld`StB;^wN+6m)!z7MCLGw;q{+<hYOODt)=eHmEL{G)RC4wMViB(%^I|k0>f&~Yvl-s9r0Mv#UJ0`nmg(zb=rVKY@ZquM1sI;v=r1#k2DE{UFB6<zw{QxU*x@e-B`pnQ+=He>6b9@$GSK0}Wz=36=;HB$0X0>@hU600k;nWkV<IL|7=sQ8vfhV7q<4Ax%x4h7a2%4bgABnefBYXgX;TTPgcj?1>&=b*c_jGEr#;XV=+7LwJCpfRuv^tWxXyeH0P?#C;vBv_8e%0p57(|9A@D2qfF>bVgWKnVpCfqbx^+yE1davk#W<aQn=ThTZo?p;`n$^N^=>&MhG5b%oj8?1v5Q0~vk8bQ@J3fno;fTZRWF7<>T}h54_%iarI$qNuf&D$OEF^TEP6nF+H3LR%n!F&$<Y|&wYixS;aHgIxRi@B6IS+uW!e!2yvtIGcTfAYC`2yk5jk=yeK)}!vd`vUsK0ObpM_6P@6JyxBtRlrFsK?vX*F*C1ENI3ZgEq9M@+>yTW}6^611q$8d?>Gdp;cl*78ZR#5=A$nhiCIz$*Ez-s;|&g4p8$>?$j<1hB}gB-tm}c@{wIIsHoY9+~0g2nz0-LIPHp&OGwUhism*Pwg}u=Z*E1Sof-&-b#n9EHnm@|7+^6{48~J67&qW&C`*zMSH}kh5wfmG@OTu6w>6wqL?R?mWQk*T!=&<%H+)HmI?7;H!AWoR`0@fw&~0Bu5+KMailArAk`nyt&*6~h1h1l3W;nnvQeX>FbA-%(*Ex!(!!$M*aC_SlP{3IWWzRLT+m;!mH+C99*B94ju}(KykJNs>ZdgC1jD7s%`&x^4x9UzP*3;2c*U)0>1IOwn0g}xm_msL@%SZmmdFOkY%Stn+4ERMa7}|yEP8m*Rnjsdq{Cyr>cMoMbHLu(k?6y`QqCtDu|Je^$yq&Z^O5=@tBVl)C-&?4Iv8O7r`A&?&9(Bvt_X1b@;?H2>OB?}Lu<18jA0s(55Da+qPY#N~8I9@V%?PRWaD=b>ku`DK__1<y_{@{nGyegWzq}(BfG{Ogd!!cY`lt*M!X$-3+dBvp1_Kp6QiK*Ou*-afC>fi6faJDNUpX=7R9u#!*m>=(9E#Wt7Wh+Zl{_aww1YvR*{LP^6KJW{xug^KSGkGUr3+h;FJ7NvU>k>_Dn(-A5k1lZ(7AaO8%fTPcu`FFzfwC!F^1?;nGUb&WV~t;xL^o412ot;=C8(dxq=Gu=O;)GKU@FCA&msU3BzH)7QO~<w{i=cc&KPOjRy~b7jV(_^q6k*d5S?STG@U6!AUdNU=D|Pp-)k*)tsh&1AXNfFMm!O1dT-i&`W-G3U-C`19;u7y0_`tfh7=_i=M(M*L_gy_S<ImiA9d6GlqgyXQaq~EirH)8&6hSkyutmEx8S_x#XVe*z@Da%8EmHn^-4tJ1!}sHqsg!oDLBF8KLT*9x%%SzFfXmdQ#8(SQi48;PnGWmAN=*b*^6HnYa>6sxH*wh{^IeQz>aY^-$tovAk&l)&=B}=bF%;S}7}zDn}NC4q=jp6Qr<<qEb6QxJ}YQz2-xK>W|ddv#in*p$~DAvlw%&8~|kv*+yjOugC(qMyb|5#;98m{JL?d2?{It#`dY>cp8@ps^UPcq!*?@1XaoQVRBcwEleluF{Yo??qcAw9Yon|oM6Ia@Xfj_>F2`GA?m(oscj*VolF6ZwI)5PtT&8ck~4nl+1%_Yc#&C%L$Q^1(0sH%#R8^ybd1T94$}xEr_z+UEuRz!gHS%`5byr~!O)W*G+t*liuNrgNWY_iT6Jfc?sR(XyOfd+S(u(|I%F~wF5q2V8By&PRW6iBIU#4L$g3_x9-700`NW&z!BfN^p)jTuCATKvo3PdcXC<-i>#H@r&_~Vz>pReG+t&wR7)^c>%@sHOii0*|H{Jai(S_GSct6g^SS&M}maGrMY5p;t?SQL=rNBW5hEkbky^){~Cn(S@=HUAJF7E5q0L`G{7($?sR0!U;q;C1%%OGY~2bZOYhZRQ<kX|?mms@Kt4>99U31G%Bu$@3*D(fL&Vacyt$qqGmHp{a}_mKtxiPNlZgqtW)sebikg}g0+EO$$fOe1%GlHCWstCyc9yPejz3)G1a9Q|Ogg_(?3;uB*HKv^<m7ejr{xE<meT}}~Jn935w`Z}w%MLc)24R2YgWH<ux)zGzrQWt%5N^?`@wzWJqm4a9o4Pz%Mf#TicUwg+sI%k!*?QMThC8qUzTG2w*om6#hrKgbX3G-lh6tHDGX@-Mrh?Uzbh?AXMmR$ddLBUL~&b#X)lv`s)I_wc6O|J$5<2Xp{K>(NeaY8vkl%2|r9pO33P0&PmjW(NkBziwd&v4$$<Xl17FoCc#rEIa^XjhzFxdJa))jtlzt~ms(-f>dRcj@H~DLJWnqu$fiFjo`{RgBrfeJqk(yy*-{k?>*<__Wjj#kYrBDekm%FdgOd+j>dtYmUdZ<`x=I)J5k9A44-<vztvFNb&)b;!8Wv3!Bqt!WOt7>SU2KMgc7y?$}JqytN>}N$0n)Nn%Pz%$*GSL&X=p4Lr#<j>=Ab4&xX;*TDM7t^sFR+9*d_fel(f%xnfxx`VyL3J-RFIUe6etU0U}O1Zn2$`x8I@Q5ss`4-KPOyJ{EJT<c-;3nZq|68ofWPgS_!WJ%F?!OW>cK@S&Z~rkuArd#7kQ9{Reu1T#U>Ya`_k25-Tug_>+uZiWqFCr&K4{DR52l|?WGH&tbYMHBx^+hs{K5SW#w2eBAr-(>r843O0WH-zSv8ao!Gw=6<_teO9zk4*(6*zl8sMultR0y$o<2v4o}f%9ZDR!nTmAP0j1`|4FMAGaN4B&SZU%ey+$p6pk~wp)a$AMzFQAjJ$XlBnN%kMf+R94E=CP^E6hS~6yEme$a*IBKsj6CkfL_EhBkBZC$!H+|gl4!@@UBdav1S`Kfez4lFzr_)$Deoa_ANq|*`E%jtXyC6L6C2JB?(T8buLtS3*{e$V;F7nM~f4TD^84nu`e#bgVbPJ3uzdmv4>rp`_aDYEnnNt>;U{gy`^hQLNW<sJDo%NL7aGao5&`xRb_F>Jg*{0Nh>5Ib*4aWW0<&nLxS#mg}#HD^Ikn&`n1y<rQG-unrU*!ir&$mvDp1Tz^G}_INN0?E>M)0yJg3D9HYuaFxlkxI%V{OwcDBvYN~B3H|W3>2K;cb6eINQ34MHNx<CqJ;xJWr{k~0X@fTnZTio3(k;NSPBt3cCV#7~JnR87#Ku;53#<8@qX9&ITlBA~U?|!-x8>Ve~RShzUXi<*9v`g#FrfFeVRhAVrF2EEVule43-B4vm*-@y{86U<7V}41zzg?Lg9KEQi@IS)X2&bUsenrKae>%J$>LI?zfq>UkhO;6=+;C{cl&L6)m++GAGz-uhXLH5b*vnCY`$R;2x25ZR!18~o$IEIEDq~8Gl?}_Db_O@wRmz0B*zc)4xF2q7!O&a`bdmi^3TS8-b>t}`$xWP*>Tl3x9kry@^pOG*X8iqD_I<<;qck>lc=|YaOJSo3sCxG19e;|k{pL(V&RexWoEK9`D9ZslK#8B?$RqvUgV8e;Du)&QOHQT+?bw8!y|8Ma$P?If_>QqA9-4G_Z}u5aM>dQ>(q#pcCsr2l<Bc-`z)|p<_**y~ms+Aio7%3&HaoKqk|R5eYkL?@NePY6ywZVV*6C6c8G#((9(hX~r4l5QFH$f4xULH~`k@viQLC3fbsk5CrZTj(5#X%@8gA@8`BlOKVb}w;$Qe$;DL<DXw|>ANa68BlqIgs>uqF;Mx#1OFMTM#`fufEnyBz9^(Bd>!S-0G-24m`<-3{`oBHZt1xl<5E>0`v=5?9@vA@Zqk0^=m|8dikY3hB)dCE7=x3L&(tinF|a5h94}&IT`ga>^2ig9LChg@{{I4c}XBrXS3<j+D~qqSQmH?00Abq=!dgqk6v?0c?S<XrS3Mn8ELYNGgx2AE<Iq_9lz-2s~Ul@0Hj!HjqWtpO<)~=@4CAvwu+)Gw|GV2oKJJD&&tZ08PK>jYH;*9P|tDyY9=V)ze^?3e?mvOA?J7cSpc55X7}^XUR8u<gfFKkb*A`9(9Yeu^R(yyzyofcboSBLi)}nALR;ugh?4Q)YIR=^vT4rp<6m9{3m3vQKoKvA=J$^$+?5cDWpJS#>`_JIPq#(vLM$@y3hAU=%>CxibV@_#o%E@G)BB=*5d`rFBq}W6#N?V1@l7^wHeoxk9oGxGwK`_SmkQGIfYZkoZ+wa{ot*+DzeC;@(CC+R3NY^_PSc+ZGEWcF5d12{nBXFEdMW`KlWXoej-EqB)vsU-Ebm7dE`N0_wocbg_e^<pT|1@QMxL>odr0e>7XNRoVeYde<HE41ZntXyanwiS|!wYPDP&lcyDW4+qlfej}m=_W|b=fqM8&-NiJry62awLC&R1a%7HQ&@+@)&4FP#zXsjI6EV7gOM;lPk>|Xp|_Zdr~QV|~XnfRXpFs^Cqm2%hK>SoLL`Gb<Pj$}q{kcR#Dh>*Z#Z4M?s*O(SXgt}&~e2Tt|jOEdha$_;iHSw0h(oQDqw6xdmSx*^iY^CJhtEfqG*m^3?q~bwtK0iZ1CO}c6<`jkT72w3Sra!=bdv&NXthx!}yfgVQi*=|zU9jG^{|ne30b$9BVhcUqL_;phXFLjj8mMr_e8wU}?7?e<cO%YD2RMaQV}K`mA3x{B`X<pa{FP>9GnUs-=?NWNK+?$^R<uOHwkhO{Y`GjPXF+N8>8sa$>`yc?W2iv@j(#}=1TDbI=<pS_Ua|p^q9f<ip$$S9Togd13}8-OWE>YyT%9|Axd$jP$?@9M4Gqnw*)j8cV#cGOElNYJsv+?k%F`_dCS~pyRCgQe38M*2X8_vZC>O2SOdm5JcB{^w^vaGS%9UU3k^KeWNBQg~LisSBHn-oc>qF(SNP1I#J9jfRa4yb*J!2@*T1P${DKZr^@eztB!vdT~4r(6$H9|hVCcSpqEI35qd8C1^k^F+@A#oD3rQMN3CBOj)%5bva+C5ae6oI0CT-^yAbcs6P@NG388aaGW8DrTf%;x(jl;qhImN%{4MYT&l6~W46-FnsM=aiE8DchdTR(&|S`)}^W1Xgz3ak!qRa-9Wa;tVy><Q>$aSW}6?GiCv0VPSwT0okmqzF_Bl&!jthxDpLu3$FzE5X%CEE9!f8H=s9r3v~O?GctRVxsw8@DF_|}Qu;y&0Upc2RCPbpB%Msb5^jp&$-GC&16ckh|06ZdPr*|m*Zder1G7Moz;5lwM9$X-Tn+zPQQ@TG-T`IAR}%XuR@-wHC28W2IBg{$FeGZT<Kch0+fO1#nk~hL6xzGtkPJP@c^rLyWF3TG)s$|1QP5f3;gyDKQDcpO;l8u@nGU%<rm!jUAjb0T0x>uqDbvWMKx3o@v^i=;&b1H^LXMh5MEgH2;3;lc?^a|074pV_7swwe?53U8St6B~4CzF)P-q`w1gm>vp<j-0)W`9|B~7xWvORI18oUBSNoX~Dd!d%0H$^ar>~t|ONOX#!?N2Jyg<pB@G1iTOyWNZM9p&huQD<z^3rwI)?q?)A#<jQdWjNYqH~Ah^s2wug?XjY_@dqA`F-|s1290|)>q`oajmtauC2zFV$NrsudgQZb&l>f4Ff_m=>@Dq1_f!>nNhD~(ET{|EY`;0o!bvCB^qS6^F2WjjE8A5oHiaty17z}NB<xbJex9_ZXI}RTQ;5wa{^+dA>74{_OZRx!v4hDiQB2v`wC~L0kNg{>a#UUiHMzcrrg1?z2e+@h5inih3!X^p>^Lcub^u>PvbuuwI4iy=K{u+rr^JR#zQfw&4RE6mUz$Na8x&gzK&w1|@dA&@r|jcl5m#CgKc=~2WMC5U&>^m+O>AQ`*J#GS-Yo;s+b41|2pjhvNMg}8KssNspoTzx4G0fsfwvd49F=c`%5=1(eqt=XQG#p$Pn22;tu@f1YJcZG_3gVGI=l<p=p{rW4Tp8xKl55RMK0PGcntFw!=X{t%c9oCtazTgp>c9J%}6Q$1=O(fpW>IH+RI_TTz^IicrA!dFQJY8A=!{LFQkCQi6WJ_PM8N65NrThPepGG6-%#sC(!NtVVO@-So@}i+BU!8G3n!|r4pKX=snj_E(w9Ag@58@3Nc#hhXQMR7-|oxMYxww%vgnp@3zxn9b)z~Q;rZ1Axdr9olo0!YG4nq&+(enCS&R35Z!>8$(~vdt1Ngy<{pGDe0Ml@4o6N2H;QHnQGqaA9bl6LG2aG%ctz=fK@+cmb84A-AMVT}PS^No5TUMfZ!m2BSq6p_eB+I5NsRAAj>hv%rmxpMUXbi?kW1NW_w{9MoG{%6<HYA7s3v(zvKEorPD7K_7#%dg$2l+i>(A4NVZjUYY$*H`6=Ryspvu#LiPZlabv*$J5(SJJ+^qGa&82|0U18vRLD&&yiJ#vH&29={-pChr0AQ;oKgIP!s*j?4=Rx;?X3m${8P6#k311_tFz++b%Q2=@X~G0yBR&sW1m+npf^}iTH9`ijV{~`Pf{V!;h=c%BwXr`~j75ah1Of{5Wgx+s1FC#u&?y^>aZx@34Rew6D=`;95_#x#k`b))fLw!e0nZ*4j>WbEmE!4M1_h2mSJdMz1yEzU3=yta2I$JPbsxQhnX~BR$5Uc)G~@C4XXZ{absFH$8yHUsS@*{OZ5E~hGVshvz4_zT?ZDwK?3<sy+>f~9m&v3Tb;n03u-y<C!5t#r1-%5i7@i<y4e4Llo@KN*%x%^|Ee(_;A})DAQt)0M&arGZZD*`rTK)oy5}o3!`*$YJaRA1Z-)|XdP(Jn3JR+IFecaDQ{cJx3l_|B=0gq$NbvgBsv8scz%IBA{5VxKo8#2O7@eHt4Zz}R%hSLuert(`vCJ^x)RDF(QAC0}6i4+iXDtS8S!wYrn5_CD(svy>eGL7io5!wTT-ZzQMIj{F@cPQ?Q6gqWyyz0rBKrL&11?U0exP?Pfn!1Hqqk!B4Zh7{1yFT1&su#5c1*}PLYZN9^20+<4p4@?^q3egGBuIuQ6Al|y4#@S8nvao^oqOW1I`(14ATms7o*S|U+Pyp>Z52Qztf0(H09L5DoNRDtq-jndV4N?%yUSNr^F?tt(D**jk8~K(ZM8x`bftv&Om#yc9Y>unIr6`_7W+Q&TNz|z$}N}fIcTXoNNCEPrb7b}FM33>I)j#$nHb_m0rl^c5Lt4!-qpwb+>&7w1fL9O5MmXVmBGjkOUx`7NGxBbpg|=5gV(qF58caBGS}0RJd#A~vMRbhvO@oh@fw^67g%8Qfw4y2;84YsrM<?nYxbSV8PLm#m?*rqse4aF6_)=vMNo(;vQexc0vIA%V}>+n9Q**FK`#QGn6GvOxXjK9Frz+>Rbh4lq|cPakhL5*(jL?XfGEO)Wtn00MjhKaX^?o9g+>~~qUF_cU0(5YYA(V)?A7u)i(pgoLA<>g#NH(4Qf|jn7(6snvQj&%H7TWy4Q4ju-%1ra?;2_qjk>m#AZhLIvo9mk3Dzqhm!bw?-KM2m45Q_gTy1PUmI~s7Fk2c2l<dM;xA^ee?o*td%!tACXgQ}fIm<~tK;z8jjF!d_GgC0H2zP%PA4^FW%ZNOYj2!HZ90vo;MnlY(2!+=UJ0dj^5?UMxiS)`9Mc(4{>h$@6LvsPPsenb>LT4B7B-qlNsups52t*yof7z2a<jOD$hR=5Osyim)%PVF<=j_(yhFRjV1`17C?$2OSzEpBGl{Iv4J+ay&_{>45Np*OWNlZBj$yPZi)MyZ6sK%CDEyUQ)Zy8M_n0D9#Ve{C!%i0Fvi>$f;BGW<K)<x1Ks9a=VPhWFEn@t}OGfet7`h+P6ATl-H9x06XGI)N)u#fsr!Io^R9K#7?L5+fzGFL{$m{>Y-r5=J8AE?j1GHrg9MBs*taLQmOcCO@%K-W~wBZ$ly?2}u4doV@MxN}~QbpV_>%i#?;8OBl}ENu?-oio&+0AKmCL;!32OT3FzTF3WF?7N*ve9tye43@-rfQPVBgOiq_EeSOGx*<gx7|m8AaN3VZ`7vI`CpHnk(-wFh#*@CfUdIRscr4=okQ-}sDF$qr2xTX6+F}oxQ7GQp=IaE8A<b7eFyb9S@FiPFe#p}oUzn2E#5W+#MjisFtg|V{6}4O@%wEMESfLL!BPd=^*GSbCU!dM2ogUPqR(oQ_FX8P7LVv434uy7B-a<hJ0I(CBssm=mTDu4XW#(8UU`>4Y>)Deq)r&PDj8%*Qz$WGuiy2B^W(t4qrOSUhd~CVF=&S1ePb6l}Kq@r@s;08p_Y`_?lZY5Wg{3lBV{u|}lvbbMV5v8yFQbV=Yea$S8`{wumI2X+yRkcWCh`3#@i3`~xQ=IbFEbg&55vEwgxXIIO7^0!r&v(eX4m!yO1W3sHc1t+8*=q8J+9T6RN6=}i7uMlA@fCu0FeTbK#{Q5|EbEU|4V1)x;=Q(mp)?_%gxpCF#7_fNkv=5$1In%U>I`)i}ymL6oOqfsN-H!0-lfY=^E%;R*bAO1tx3d(wlmaY~UiYXl19XAHxn2q#+cnu`b;$KLg;Q4OmvnULu(xa+nZ?qz}y!x$nXjMNSAp)b;2+A~%&eOz4m|`?{4$CnbCHQ!;UabfkR;tG;nPfxu=}!87*Y8ye?U$#vEYr?PEh2Tz`_U8>v!U`f1wA}}lULyyY5l@>VG%c6;4JvqVS(OX*TlR+CHT6+$zZupPL-WPt1y>!enmGQTc7w%rFahH83Vz3C%76+ka2sqmB8&1IvEUgnndJma3yrI)ak9LqTTsg6qpt!6I^72zkBvmQ|Wc`3WViIxW2olLA+88(hm%p~@fWEw67(O~L5xUXYutsvkwi2b3+}<af-sq3d7HI=tk~nLyc~6%vMN7T3)`v93Y15{sX%bY>S!naXsRQI*xDl!sid>W;f^Jv@Z6b53>;2%9B><cOa)AQq8^M()XMneGwL7mfj+aWdjSBwm2;86Jqyr+%I6j98ID%36lFz^(raH_|BM(^`FAqCfoYhcjnQittv7luTy4b8Wy+g!P?_LFkI8Uc~TaxfUDp#*dZfAU%xkH$Kjs_#i^kD;B`lJsW<FRnkXEL;mIl?2ygZm$ei~BEQyqf&Ih;w~PnzM_B^5eiylqwKGSlxD@G>!`Xxd9kZXovX_py)s!jK)dpgCA)|dYY3rJM;)^uDKe|QI4!q%BXDweMptG0!qlvAzKAQ@#_DW(Zf0+0FCbkj5a&|Pzdz~O}zMnF%kG)()nqJ5STC)Ppcc_xRFCUW9z;PvM%G1sXl3P?9-%9ok7e)uI?5J#|CUFQDm^J5_Wkj-hy?@j%JTE^8Uk3{o(c@jE<Pe0qv8%9kGA&3_6V4xmQ>?DYU>pS{aPdL^~wW`pa6UT;MPuMh7A^sC?VJ6^juX3k1VKNSuKC#KfHI%_=B@9E=71+41c#TksVmR_gFv%>UherbMr0)?HTD2MD-&IPYnaO$TIPYyxg6tGhuu8b-5;%IV))3~UT@DxECH9)un{TJ#Md_^>9lf&9`Wy4K{7LT^Ze5ZJ7iSnn_JCCeC!$<PlHXfPl9S>WHSRS)ReI!(4*09JExvUtJ_Y_dX2Qv5mZR%5P3s+?Y~Gnk7=aWZiq<(Q2tgyfr$7(QVEw34)ghj&bwx_E*$w%F7gbOz)0TDgn)SCd`h{D!YNm42;?1<;!`<uXYmCCIdgr?nERLXbg9$um@`-m}D_?gz9XBA_RFU;LHkO3V6@J^V*Gg|%Tx0VLHUkF>^lL^i=tKvdw9=D<-GN>4iS__xZV71W6^9(JLo+a)4PCUzsDE}!09n|QUJ@<-KQ$}SAFU~$sgO@}ACoLZZuPzo4Hsh<#0HY9b@b_^pFjmZ&maJMjLG~<X8r4;ok1YLPWK~F@R$aJ9y20UnSum0^$*q?&9PuAfunO4Qq$_|)K9~W=uSUzf0XfQ(N9vPf#GeO|f3P&i3ZwhakKTl<-C2+laOrd9LhS{()Jx$hwSnLqd0KI}6&(c?6=7I<_Q;~|GbB$ioO{Wh{|5C>gDtE#VHm^cfW2e}zw|kWdHaJL7IRH4tNpmVeI&)Qk;u84HWZebzi1>#!t{`^+#&|hfx<s`mnTP`yAe#^i2i2R(iywh|cS<w)lNFPmN{JnO2vN`Hp@!}wgFKkv=#q?*^dUgqQac;9*>qZeO@-;5fUG$}ia>aw*Cu$|!v$~ZEr)GyvJcpSaLgD0EZ)e1Rx?ksER+9rInSUBpj!b2zI9bpd)jb{axlNjA#h8SEjt2kQ?t&_@r4J2fcw&lO@EcgO>jbP?8hcA*h5{H_?mxdPxn-YG9SZNewuBY12Kf7ks1^7&N1Ywp=T*Z0|fBd`<@SbwCejh+t~Oj;@mH~Ysu_orEAAb<EeW-U@K%cMPjW!KmWNgTkvbqN`87Rq`VftJb+u_cWnRbhI_M0nrxP@Cn1#gO}{Npowjl_p@#uiNfqMkQF(`v=VHwY&RhAQF*~fQWbD~RV4C0fdIzsLZ#K1Wgz;7e&6RKjIBN(wEhw;Tlg-@bIi4|aQjhodZ3c5&Q--oYA6gR?T9W~?T%8d`wH+bij9wrKIME~6IIs<Kho`<P|C)8GZY<TnFV(hP5l&rdp*h;g`PCWCpM>n&n9=QwR+?qf4EC;ahGL8Nfp(j4A}395se!m}+;GSGzU{M&=QC+_QJ-&nu9WbGKX{<Z9H&=&PCjhP$ZJ}2yUK<=(@GPeA@6a@^5Fhjw0PApRjn5PsVjo{4jbAbmPCr&h^XHF>MOG{_Tc{g)QBeCRQjF@=+ATE3PZn=n!g&iI44<0TiW~vpbH%rAg*Gdb_YTR-NS-Iq11gwqT=(xhgb>yBIU`{WN@X(Bt-klU^kO;cb3pmDv(0F2uQ=Ekt&!*Vd{MI>oAfOoLm5}@%F&#c1y(%oq<Nh0#<V#rc75bw25hKj^m9ja1X-G^iDpcNnVr25R{dDaSwr&R<&oeu(vUdn8%;+>z(K|x$$w1`Sa~jsr!aEl;s4LV)jdP`5I|<=3>hwaYb)a*@}(p#r;%M=2xQq42RIHa`=2y#^L+^QL=vf<?ONZ2l$?3*HyA)?*6i82`^mz_LKg~O?tR*7RB-t?nJ<zLcW~_Ud?)*byV}Nj_`FbCV&k{CGx(LDNzF(%5lq<w%a7ddmbtim^ra0tSZ=BMaJe2b@VWqBt;s?t`3<%%?Ywe42;Ngd#G{l`1y;Rl@T&runKtN@!DAHw6@xQq3_u18iQsehdd|Qlc9GutVT%>=5Z$x#b%I<L4GhA;R6@q3Zmt^RBhexBNL%YDMd^bAF)!m4<(#WOmeMF1UjuNMsxmj71CL-T#sHNH!?1b;A&8LxOuk06htf1o@yT!#_h!O@Z9=-nwn3mPJ*Z?O3*Q*-*9E00k|43&VwH8{UGR^z<ha`wY4Kn|FFti5GTXHn)Eo}#xM#b#;JkTw$ntTin1y+rZ>rj%Sdw4FANT4R;RGBA7XRJWIbX>+kn_XJbVFa3!mWGBMH-B>v5YQDK8Re^uwyr*e4Z<wBV{lZ#%+EVdFC9pKU$I{Fn}Yx7$(4{45LhE+FD|5Xn-NEox2%GsWTLC)iQ05A$YF30|hHD`L(i-GhRps<G`aS*CWG$O6iB49HuIHg`?t)xOz_gv~4p;^qc5B3f8?#1ETT<j4VPu)H5EzzR(pz~LX7O^LOSP9qF)mwr^)?|qa!B15~oD<TqZR7VXBnp{^=z)%!`^8wKT0|KxAmVT^+D%@0=zQ>p{xDV1Fb90dqs%+jn;lZ2FO47ae&L8xDA02$6ie&1lz|GWz$x#AuLE*WKxvook>yK-KmAI|yX4xvCX|n-P@de{K9Sp#pFCjMBxc89O5E3#sePK-&0S8WNKA%$PnidQR3lF7^FY;@+ET4Rl*X_dhe(>o&2VLyva({PWH^YAqzJA!&<L<kXl6&89+a2!4mU3B2=+8YVBSTBK@|#8{BTRS(7k>%(!+tV4cDxTt`5zy<kI%Jy7^8ys%QSQnKKKgGMRzZy`+{>1+Y^BCNp~kbzKagZ_iqEl;)KkN4bKbKv7tJNMwCTqc%@S+TR<X0Vlkp3o91eYXj?uIo(0C)v_?U>m~>=-rYXio(wPC^!fk7?j-Q8Nx;_~oj>ocCtY%D^ifDK+)2X7aFKe;RXtFg&AP_ieO=htUCqz4zTAdHISd&0lN{co*mQF}X69vI4Q*IoSG&vXrnkEHN6Tros9hvJJhAVD!V()v7fI_ASlV5b2D5N<@6dtP8WogiWG&kmEcBV}SKu2^jaZo+EU(uM8%Hx5Q&zFk@yfmm<gT^#D=&;v{ni1k_P~J8#7`EIneW5%81Wdh1>mwc)<jTb-#xtR=IU~47^}$2}5$C!{-lh<>5f%kUj<DZ9l+FueC?@v3W$5;;j14K=>$d+n2jRyA42cYdWv_J6Nte%80l|ZUt8j=6!RrajQ9*)%!A+WV{)M=p84OIZ6WALjkyCU6pj3>sQ6eafz=gp;0#I6Fmq(=}A@RT<!7wX0sEr~TVj=-345}of!+!Tx_PglhvwQJD$d8|&zlJf&2&KDyes{1R%J(bTC5-=Y`9;YO<#YF%d%siY-5m2iH~YVj{*NE8Z~Kl6_Sl@?-^Km+{QODg$NT!RD~!;glkmO6@3!3U9BffG|8tUIgs(+!(4C8rJ@&VCD7E2!_r`VK<rw)nN91l$c_YJBc5iD@2|q4BZ?8Q_qNRS{=15$3IY>0j2?_^I16P&Ho0y5=Om@4XFdeZQQu6_unCUi2xzc%|@$vBqxyV-iw%N~>Sh@I#aT_loePR9~;cQS$8G2!^U2ruDFemn0M;OX7>e$&9ghV1y(}8Z6+uskmf9{bPVglm;f`tPO82w^=ejeZZw}jo#p;YhZ;>v!gF20tI--|FZSWk$9O&wHi`A|;)g8`VUJSnBOWz-eZUFH#0-WWEfER^xhE^X@<IB3iRe(==WISX^E;yXvtLo=@NBvsfX60M4+MIBo#*EJz%c-+np&%{(EX|S*~kxr9#DbtH0flROlu30c-nyAu5*A-EE2vmFz1WFnT0tHGYgF?biAck%n0m1Yz8FgehCeDP0#(^=V>`w2pWq@!zK3en!4+;&%a%f0EIQIx;EQ>X!Q)N`HHKU?UizgGKAV>(}D{!B{5wW5I?q?nIKe*@d?EAQnbAR3+WAl21>}K~1;Wumk-M?nooPqFp$HS5A_!HfFe0P?#o_lZT3mI=_e%CHjQSts^HN3IiB_wz(OIrLOwz%`$est`9nP0|xKdg?3?D`cv$<h;jqrdzI_%ieGkRj-KCesg}Yv#Amapw%1y&{3~76fYPdfhu~+`skDvCBy3Ovd$oV08RQ<}?KTdpr4`dH-=OAN~XEw~!Dwlkqsqn>qSMuc)Y4s94zT_J@gybN|R$&PTp|y%Eu2CnQV~5)v8-3J&i-PXs}SksUvV%<S>)<;8%|JTNerJg=CTuq$v99l>%n6O*?N6O(rfo0-sPC<qjgh=_R5WFj;U83_dun#==&$vRLhFwjsE;T;h)4sW{y5`sLp10q48UNKAqM?VuphN4jBcAJyW=i;+df&O&RofH+S(TA9sg@pnW6$^}+0|AVOh6Qgbm=no!DG7na$OZ{#Vni%-l5jRa0dpD+&<HVz0T0+`!Dn8d?u^+PF^oo&G!nItlIkVkJ&R4wn`@Q@X>8riE8oEBQ*UZn73-bgPMDn=n~T`kvMlR0eak@#v$^oLD92c=)<h!roNdh0skFz!V+R~?U}YCcw6M~pD$zcbPsCJOjZlX)Ig|nyh&zO)!6+LbldHt>DdG4im<-%_s&-~chb<%{BA(s=21rPhWMo7~M4Cv4G9hxm8r8Qs+1}q)vEN^g>sYEIW33xiSH1^S#nRp|AVw(!r6%ufDtR?g7N!x7!nAhhs_KW4CKNm!9~=~AZB_q|*FiOG#Ce$qlvGk^Y55diDB7)JVUL=m&~)7{Sa+l*#>qA@)HK_?V(Z58gW-_<2WB$0m^$zbNqEl=HgjIKKbDZY{iR3A(Svz_D2#Mev2b5Rv+{5@E0U6waf1y}p(dI$M6|g8A&A|XUgVuxOUfl`b<B>A$e`uOI1EPAH_td8rFc=FyRq{(W!;je?vsm9cPGk+KV>X3Tezy2zUqV1t*6+`oHj2vjmf;iSS&7_$}3}3U0157Mwt6(S=MR`urzBRt!YwO%Cf8pW3I}WYpNnZzfmGA%Qrr^R5CGB3Zqbfgfi@!O3G6Un3Fkev{^}8z@*I;rXkgYP%<}K-m)wZMN6iU!xWT}sALv9P9g#V1tjBP7$hDMh(scRG|i$cjehjPiqXfAgOmU%7Lp=ThGR6t3<3%W49E-&h6xD9Jn?O|;W-%nC|Vn4P)_89ma4G+J~df-KY0QO!CnN$!U_9QemOzVT(E@|mn!!4(K3}?Qv|coa;6g0PjbYIT5JNX#$}I6FP}2(kKpJc7fGwcHCcBK3rwsJeTkm$Y`|m0;(#zW)WNc}GDm=>RqYOk^Tr<i#!Yor0U<!eoClzy<)sQ+Lnw|=3~;)d3tcNkn3HP%Dx;Vr%%Eu@g`|)dr%R7`GKah+580e4Xx;Te#aRzL&)6rKL%{5Q+dAR!iET1lMaGYB?l)hQ|2&LQV@Awc!Q`!;qEw65r7hAI2eW|W^EI82uD0Oup)*7En&Ybr3U4$0%2M`Y+S!i;I)*aMEs&djb_Vo`V!|uTE~O87OAv_j5T-g?NjZ*%=vfGb>3GYN9405{5cAFd_Ij{P%9k_30~;UrdB#hWc{#@J<c^&S6mzRj;%V6wQZZ$?dhb=^7*LO7xp#~!OjAlDh?&b<-*(snq6IIn3ijTox)CE?`o<VKeQDG}#hUB0(C;4?^}@aB&J-p_2COyb#qBcVs$os4A43fMY{`@W3bjTP`6AC$6r8m2D-*<XEGw;jW@5lo!u?RYTxSQ;sR<z*P4aZjRjWjd$3Sti=8%GKQNmD~e!RFJ<NVLXWPt-Fum497Kcx*%JdqVe;shNe;WRFy*j|3x*iG!FOR`>}rHebo`OBCqqvDyjB!P6)`k>t$LCwnR2Dic`=M(EBXDR9XO3C<^*CZX@DvqJzS9egvJgB~YFKVTvKKLOJq(rL8!PDCnu4Uae>u3JBT>X|g4*IG@c2p--qXHxhrKOVg`Y6r7iRQ3PYXala%$ELc)yMKkP7~x4dBwLwRu3hRO?Tu24y`0liP{-a*((9eY_Z6v8%bqWwPbLpO4*(*m}o@lvn7^BRad9@6U7rh;@gVL6LAeMN~V<J$Pu)(^wn7+@XAu%_se;?O?eL}fd5pugGT*A_98uI@g&KgiELQUPXH7{@H5^;d&=@p5`j%-7t<aAd880p)!%UTx!;?VH(DnkZm}mwY#P}ZBshu4e(JLqqOk~eN)paZx4<lytdF;nEO2}635?GNU*XUwd<hN%t95l}X{DtacCaqXyxcA!<~~Qa@XQS{t|$j>*}YHJ=2E3<%zv#Vsz46#Y}LhB_Y%9}rvv&6t;EHm;Z^+%dy1b=8bL*50{|8?D!R9Ur?mNDET#DIf-`~dW!Hm~a*ZA;#(?;oMGJ3x0AJ4C;d1}p3gUYzdjkQ6$}~p$OcQ5>aQv!5JafW%2SBFe2T~BCMCgqnm5@3h^C18R(SdGIih9y-h)t|T98#dN=?t~H%7q&wXOZt_RSK{h7m(zU7&`RS6TxfHJxIQy8EMqNSERkrxn;`IgMyX?SB{ViJc7sy8bxr8PS`R++|@r|w>O17I|11<a49>vxtl5bun3x+Xe(ieppi;hZ??b|RxUHwm9mEbC}}I_0BJJ?+UciRh-(r)Mts2&hAkP+%TSOIWS{|wC;zh=KRs`h(UoB2|1G)=R4KKqU{DG4T)T4PM-2}ky<hLS9?|Q0vy#xG6c>JHTXbEIwcW%UF+V9ziScx(7<uQ{68v9c@F<HRcVX3}c@+(|x@J<8=jyGXzXBlJSt0$moMHk42W(RZGX5R~J6RIbt*j#!!fO6!HN0af!BrB7qWGW$z8s|u94Z(EO#TIYiWC{-f?Os5#E&cRTy>F*X_WU~R0Ta5r6SquzY0(61*QO2L^>-1TtgW^nLtOWNJu`aPJ<A5`1Sj`Ks6h#uuU~Sx{9EE!%#&BT#avl^|+Xk#CWPm3ZvfO8<#GOlVv`7gIl@=mZ%_E2Gnn_*Z`^xOF1C7)oIypK38j#Vm*#CPk5SE`k?UM^qwFcaMjC-fuh(<ek3jgG(k!)K5mwYD^eE7iMd#OK;Hf3K4QZ#=H5N^Fm8kE+wpAAfv1bDOpfj$?-fqw9ztz41?ximX>O9$jVm@sj_17f8Er8($#U5Ua$B6BOmY{(?F*&p2{9nG?Ptt?w|t}}?4v={s`uRkOhmrm6SE9=Q;@HC@n%@dJtT#Dk%)u*w{1tuoHmyogh8>aZI=8}-#HI%XAq0|&%OB+zxB-|9SD|Elpl8Ok(HC95gRj9K71?I1EY)XX@jefk!$F>;J&BILv_9nP4@m+m~m;f2zJY`S`E-7I62CsI6RGKBQ_rMuhgE3M3TK%d9Cwp>H^@Ndg)wYfHiQl)QM*1+~<NRO}bw!5P?p%_ybOUhrkt63RRM`QerIUK2>R#^gp3zZy&(jtSTXj+6C|=(|nDt);w@=L_BNmv<gcR(Kqr5_z)H@{YFzvY;~HUkEG0W)7)w5BTN<7RCFzISsFbNx#n%07&-y|jK#6%=-Iq*`<(=&e956}l4gvFoPqMjn`@PV(OLwIZRQ_!{?K$Y8cBMQ4??@Py!$hOYy|W8PF$Ncdw>E;Jp?o|wlXpg2sFoCcCm@TsxC2-Yo4CcsxeQdtX3Az=)mZvUabu1{-*S3=I34_5qG2rTpv_-0_`chNgX{fT`h!>N~uJx#jXUgfoeV8wy0F2R%!8-pCpPE?VD7&&5dW|Nku)DOg6!)*n)`;dbDJKETI6J?GJD3{eLtJo9V&(Vu9|A)#FE|bo^&WUs0rn$hMn+qBZj^&_^{2Hf3Wag7A-F=v8y$2!(9Q{<au8QSuCpOv~5D=<fu+up#HD9Du395P(5@)62@b6afy4IGJmq_;NN#^F%M<7bHdm;;0>#77mnO8eU=0-I{X|HRt1trv5Eqn<4#unWH{SvF?{R8iV&~ejJ)J?PHaZLDx(^q)?o7@KnDQe$4h00i{-rllOBXGrDEN<Mr23&Z5}v*>ZG`$IteV5;q?E-p3(u>`VBxvQzi=chNhZc~E6H=mA>va!PP@!zc&~cVy;+B|d%dwfV3b%a5;b!uwK?pu}Q<Np>g7zE5R=irg|)_#+k}I$TDD60VIEeBOtT?EP>j*_6ptjnFEIs3$O`=s0L`n-)Wgzk1gHJ9AY?P%N?Lt=!W}l6|YkAZ?52v6cp_ua6TGjia5G0COy;z+VLHshm40hJ~s!5sdxFb=$2>;ndQred{A4qWz_7_=tq|M}<JYvv#Ly#)b{8u|=F15McZ>z<7B;%+(R@;0AKv@<|v=bLzNv()!GVcZS}KHaYPg1>cQS{K-gW!4d(HB34^zf?&hOlDml>p_Mc-`Aht^5KmNSs>a#8h!J?<*HX<`wNn^2GE8Noyb}?%7mMt>gfTW%US!KW9GK4%Kyv~3_2#oC^h^4LsgaYW2a3kl^V<_iONR@kJZeeY%C!=aS@-tJ<iiH|iTIy=f3)PsgUftN!F>Uzb*y-#$+XO91*(i+4VG;lzqiVO5;%eS;Sri;=16g;&DcVO^SRa;s4r%GR}74roZ{y}N!U9?P_oo-T3&|T-iUZgNQ$qPyABYrzapcy-ZEdLj66?K!LyY6+%1?6BLB>8{GdKwgHx$OD?TM*Oo=Pb3T;KQMnV*zY4G2`vfP=S)4-i2Ub;l4^z~P$wIUCuL?e1_w{6mW%IiH?xCE&Lg@c+Fr85Wr*5d!oJth2!`@xj`fUA{dbn`&+Jii%a-oU^4ih((b;)C=*#FrT##OIl;#bpg7Wg{Qg+_K_WM=hi>HlKK%S~b6bCmRU{sS$`bOeE@3=k=VK7RCEnlUw@yH-4J7c<Cly+tJukBV7}dcu<VTaZ0}O7bdpAsIMi0`@-F_dF6HMgi~T&&DC#u(?7p}dm30)A6kQ7X>dbjK8-`(ax}553PM0i<M$VJje{uWLc~>xi9HL2s*&sH08uyq5sr|1G<1nmM!9@Q08M7x_C~c{rfiay5Sk;IYERB|FMgVF!H9Rk;Rcc?<Qk*P<Axd#+O*4{SYj5PI#?T(D!F?-IZ^J(lpG*NKR|pco>V>uF2KH;PpuMwi7_8ZTDb3pC|VQdL*AHgy{ff28=2x|H|q-iW0Kd6jqNM6;SjZPdw*N_d$7_(`wvPG(-|Dvzp!RDJ~~oRk=WOju{=;w2>TmobQolv#;mAjCIp-g5KuWMT8*~|T-={k)XaDpdIMUVa@z!e`YWg>sq6i20+!(6w|+wNbynB~rVUJJAZlF+93pC4dBYgNm7`D{Ke#)t&LxA6<-Dbj7?Z;T5e&1&(>Wm(>H~=qrz6IY91ur+h$<0%z*}m988+Qi=6m^RiPxGoT9puH>ngzy8H0sl(^hp5y#S*WS=7uofaH>R+U7a!U^d1ZA=s$MfGqCl(xh#GqD!IGubZpTPsUr%kn%2Qh`p;t7=u-ST(i0UP)2ZD&f#{vR&5*=HtTc`IQuwye7VZ&h2G!42?bScZ&?Vwl-@fW8p}Mz`L)riL(+-7*<!fgX&(>x1Cq!fZ^!h9Dl58><5o>dmAA&Gtt<X!TDu$2CF@lr6kc~*h4FG@5`%!wY&P&i<GvJP<r;zgkYhCo`9r+3<?T}<?)#MTE6^*O7<KxE>|mUHukVBZn=&|c0Rq}yErAqY2F>fh>pycbh`L49OD7-hWjFTq(6jCL;3F<i6GMGu+64%S0pYzj@+0N`I~6bpi9eBP^1A}q7)bN*av2Lpi8?$Q=7{geG**^UhYTd}k<2y&37RjQg<|oLTDAiCDi!*x6o%fsO>r{Z1-ZfTLTFrFFA(8mG#9IkD-wENWQS(5bYc)?Mcfcz#aXq9VxJ}j>@~C@C#(SZ*0>Sr2p{0#=_yAE8;w=shYx(|!IG?INYelJE^j80;oC2e{Awfzi&4nxH$Ir_!;x^I`@u#<9p(V?lj+9YYy0ekc7T)Td7^JJ;@3zVIwx=ZrJYBV5FA6ot)jPPLPaWN_zxmmGiF8<^+J+FS$Ca-);h-r+dHl@CmS~QOsB-Xy=K~c(S#kARv29XsVGjgSmh?qSe<=l*E9z%R~DAwItIh+H{S4l``*OKmIT|$A!|(J=KnA;hKM6Gi0aaT@uuJTBvhZo_sSRtU@0#m)7WirUF{mItg;pPt@TB|c2ootpnO#UimGZ)9bG%Mn7UeQ=XjUeIk-B-LQLsnaC;C&xxg)Fa940Qh%V@@QG!Xi>Iv;d!7|b`_ddb#sN-i^k59$rEcC|ZY(>p7wy*Cr<j9hB&h6Y$PXA=MZd>|{Q24plPQx;tF-w-e7Qe*+S~Ud+-uL@^-S#!)%onie7Ao_=Y2+vAANj;9le~aq?q<Y}73S>}&nlrqD2*n~C8kqom-;02q(cH=?pu`uh??0K7R)W4dt?VV*LSVHL+Ik^DF?%vI8!6rp5C6GlhWtNX=3F{@9Lg_cq`H)O83fMH-c5LibFVKlw)>7PZ^YNd&vU7)UO5?_0;3F^teuv!Y|q;LU(|GnHUga2iO&)!zA*y86c8}wlsqY%anaIuoAose&&&eT<x1lxe05%G{SH$`-M&!;Eo(nB&9L3eU3{2P)3Mt&o)0#-22Y;X!h?*jYem*soC8Q72d3KomhqK>@CL5@3HM=>6ghs(*z*mmmr|E?j(Q1n}-NLU@JIyW~$8;?w<kx&E$<H0}MR!a@&3$(kgS56%#Q>a^}!(J$QYCDT@^EFHA{?mic&-0>WghBcDe+Z(<gew?NkQNFvlMbm-bxA^Hm=3ocbOJdWheg5#p^z?A0x{`9Ozth!@8#dA%hJs~n@f1~m<oHQt=I7W9JN-qb}Bg!7=?o8ch3Br_>HKaNFGiqQZIn58vzL~vCJ*Wqv2d4{6#Yft9v3hvvvM-J&OBZd>r(UW`GY}nrgCyBokR(s(UCDDeT>o!06ONMc*TaJ`#sw+zeIU<xy*JSB@qNXqe4)gHp00}eK{@?R<VKQh!w(~9&|jnvxqCL5kuEaHrMR3qEDbTvX+NMGM6x5J_0d3UFPKPYofjhRWat-{CppML-a#x6>4yD62Q|0gL^CGMb>mprkG)PRHI-s3Ej%PEYw`tQxg}E3y2t((i9VXj-IsEx#K5*PKI<1td<t&yAe(Qd(HngJY|RhVKF5^<6NE&Pys%1|cT?tmjFA7IgHeQ*ne;e1N`r_5I`0JAk3>t+E=pDGz6sxPbeb1o!_HP2TVWP4#KgTF%Sh{X78jCd>+(0}85UxFhA-k!Ty}xY^@+|rv>5P(Eh+3LxkYIXznr~LTM$SEtNvki7dFKBtntLYVyPLkZxl+u0Z~wr=(NtrS(iv)nQ|vC;eE7`1(hn>><}Rx7Q$;YAI#b6jK2IomIMn>RI3pKEv0OSLJ;Z~?xyg9R7QR|yZj=Kcj^fpUj3pSk?lW)B$Pcbe`hkXbouBN_9YKZFUi>V>PV|Xkp6crF2!nlID;NfCu+5m(3OZ>AH%%`!2UjM?Zsksh`w(q#iGa29zPq0v46W$%0!j`s{-x;rzUkGwtIb@$@Vl3>)p_N=XG8NkJCDzIEFP7``;TWlb9*8i2=Ek*t(JIE+@Y%g5k3J$b$P}H`-6E_=7t+AhjwceiIU&<TpaXZ)@V<ex7na55hpD4bd;whDb?3Dpr$K*Y^T~B%8+UF%}VAeKh$)Qj`;LRPsvtLw=>B+`mT{e2w<CI@kHEVnHisQWtDH)sYnYy+~K(Ffas4hacL(<@k1Nggs{=9{i>x8{l;wPxL`WY==H_(?+yRk_1?J#0o<BLES=?=QJH=Kqoutkdz1T$4oV9DIRLOuSxr))bMaB-fJBJOR-?s;rn|PQGN87TE=057)pI`!j8?>$qLW&Lu5R%9$M`-^lar!WO2-BDv{7uri>CYs0Y7--MT>Bjx990WKWwFP70lgDRDe1MBWyiIPYi$-(tt$+YYL5iBKyv?DGQ?<dFO|Oo7_`PUnqSYsd`=&Y&}+0Nr2hAp8)M4o4bueFLU-uAlH#Nuug!j(sDA@U11_c+o6sb>^%6&W;d&K`jTqxd|`44NKb|Z*ZktIt`E5kq}T;l4*j^I0Lu-_ZE}S5seL!-ZXALlEfB=|IAy!kqML*d=0$SGck%PhwX`SG^b)Zp9XC`rH=6T5i6Zsojr@GUjdKZihlvt2?k%fV5rcQO3rD*^4@^>Q@FbGJzGBo`k&Jl7pcLREK5gh+nrZrKf_OYm?PmqUEhU*fT0@O85f@Fp(Lz-%;4zq#jV6cR^&B`r=BDnfS?Hi^6va*B9n%-7tC37;_;scqfB7$WVEe|imhbDO4I8MoFgeTU3utOT8chJqzMe@r`ZmpEUq;5(`ciWp(&rYGvwypFkH?d@QtiT_{zmc*!*7-8!vq1Tk)M=l1{@P=n}D+%MQZ~N3La)*pxi|z6mLlfOPIct0Z_`7-R7JJ#CB(t#5oofw+eZs(1AMjWt-3T<6@C$kz`I&fG*_jvAbwX0Y^N@@mEKEf}lJ2}&@xfOsY~30KbJ#W1nj<!VfbZ%C(e60SRVJc!>OSjoGf@$NM?a^jmkR!BU?h3}V9;W6_I-p&xe20r$+(%bC=2&0v!{;4BH@_?2j{9R@a6DR1<1)u@?JgPLJJVk9Y4e{Bo5plf|j+waAo)nm!A{Hz+Aj2o82SyxxI5`u-7lpF7x7$4lFq{r3wJ=v{Px4wsNMOoGdg%?${>0Kfe3SD#YKmgvF=kK2)Cr(5;?*IcKwR*bn#j;i@qWuXO-&N!g*!nHfexXJUJ93y`U=a+`6NC)Q04f+rM-ai9k!QG$~IyR2(FtwU4!}(XbF7Y!D4#+$fYot7wR<yh3vF(E9(;&kzA2Z6ssURthu|GeftMXBDI4NrN+b?dZWcY)!OidPn57lY4z8fTwE&CHzjHy2%WKv^0>6g%c6IM=CB>wGsS|u-)zWng0~{Usu_wOh(JUF_CWJ30G_i_Y_2H5wpYHd9yo9x!s(NO((eTFDMoAtGMk6tO9OmMrd}dE8moNaR-%NMUkvI}!Ct713T(v?J@?^$Ui8w>pQ`gWmIz0CtNV5_1paKkQCE(}kkjt>Dy6ZIaVPh#Omt<e>%hjeGRMa67(?M5D*^F$w$ObGipUAB;4T(O)h3J(R|IwrH7#d7Di{24Irj5@3KrrG&}mvEK~h!Vm|UHR6lGDywB3m68T1`X7h=h^+2(A6RYTju6l%k%Y%|G8jTcu)D1+K%S=CO_teD0R{0joXq77<v+gvYMO+^739x$D%>KM>3_dYin%sHpHcN{c$aE1wU7l`9_R${u!e%u1}O%DJEA6ulWQVhUdFk|kytD0z<1Hh!5+(OmYrc@N}c(YZnlG+wL5)xz;kYR7Z#7L`{xGN1W{jQ9O=K1A9;u1L_90AfINZ778R9`rua76>!H(bG`Gv)*WOQlUU>OsGIEXOF(Yp8rX;(hg{5hZ);#mbIqTC1Tg?%AaE*4Jr9$-el5R`>DnTb?urX;ASMl~k##^FGz#BtvBRe^a8(mLK?<T<wy^QM!!vDX%Z7dJh>Vm{<(ll!%Lqm|6#<YK95%UqZw5yKhIdViqrQVCBh1*q2ld`sv{+gB@C!vNb*=Og6X8os&Ia`Q*>&NI|(agY9XELlE5(BFZBo|K$5pt-R$0sNlCpx}Iz~&!8Z9Yt_cJfrwLaMtVa5TD+N}jUIYNPX!EC40f`uA{EprnMi_kzds(6SQ^G_(Fp#fNzkt3;ywhZY#zxG?-J0^p5v`i#4DbDF@U9}NYI@W1nI8#+<_n848SMS1hAl@DrAuQ{iW~(^Nn|b5Oxu9WJ?!ZBx~{jOyEZo0k{CX=}~kwTW&D3aO58U3J%>m7d;=3t<eB&V?M+2TtC`Orr-_#RN`4!RymOG#{Q*yXjVNqdNww!Q}PTjGbC94E&n(*6~7>SOsAEt3twh!w$opx_&KT5faP>~x$`fRfK9ycQc-J#?ng8cM-XAbvU^eiB#Yt4>0K@EF$<J92!R7lpfsZb@N9sqUT+@QFhEME6jTpjj(|{x|AzY!A3%mu*oo%|p(QB3K3l~VyO1#S%8W7t_n`+3YsaPa>0Bsw3CnXH*@3SLAtIheH}m1@HR{$EB+)B$-6t#(Fh<6om6>KU<824c;~>uqCDP*(tWSDib0W|BHtzSuB$0Mrf47ws=aq8E&Bh({8Q8IVZ^wp9gsPbzwXeO?+&5krua0l{8UYNadj|y2<@BAt5R@~=AC*A@0U^KDc1STX2@>jjmY&r^++gTk?teF~e~EMbAWR%Pza8ABc4d|kDzv@`9<BjKLN&6G&;NWjArDS{_1}}x+9v8Ism0EiS^)HWV*#mh%d1emuuu@8B5Mfn9M?C9-2ud-cLc$tEN;ya?O*RLFv3EqdQKM%E~>ms-(5m=By~c4M1*-A-THAt#Gr1HhJYRD%9x>#CbY(ycqB-nbUAgF0XHS3-0dhMECyQ}<Nwl5E22It#uRHZSZ%cxe*t?>E;GYzH^f%tj?`zQ`aE)I8dg}z<KMl1-P*Qvp-K_(wCz{lcTA0)=Nuj9G8fsnPY=Y1REx!e6o{FZC<lGw)pyh?Oz_!Y>pB5=Z3;fW*jKEh?zBP(EF@Kgx{qT*G!yoLj11B2S)G#Je+Pq)Q{YyJ`4i;%DDDkHjBCxc%<x!vWkNVgPNn@+U{qz#6wHu0tDgM0c<Bn{X-Q)=WTSga3Dz?zAh)$Un(Sp|#L*CT9r2--xZry$BOg_nJNKGxqAlqTwhR-(nSb3QQnT2kh6Wl7;W-wmDKzl(nZJZ<#bRRvD}y}>L9lL$?Dz)MsprizaIA3KePbCh?H#_9Qj#6u<i6EV6C?H&n5;lVdsFEvs?szFvZ@|C_M+c34LJgvZBZcoC1nO2*jn<W3TdxHVNF0{s|W(BnOw*nzy;juN0Buh(GiO0-v1XK)}RFsyEeKJ!htehMEfsEVx<O6gh#SvwEsuRUeo5Z62YUZ9!5UYAd$^Qy{j}cB^}X#f>GBc4RJ@GgSdmBvsF!O@>=5Y=}69(k7V?1;%m6nF6Cu%Sh8zdu^S8r3T^z_lsty+Rtn(Lp@4P$W7ktPaT;^~tu^nOOrEVvH{z7>y*o}6i1EC~2s1`<Z^eLZEmPap1-g}K-JgO!K|G_c#a7N7_s^3yPEfn?Igo~dJ&2|G)$Nfz5CVES-BdK?nm_^fat0Ef34)s+B{0F61uj=NGkGXr^%t!A)>er`iSf<dT5z_(ELOxcvMX-bSt$#!&1;5kw7$;Ug#6pa1T9L8d~&rUe6qtTpYS<;RN}u>2qG^qJJg7qT3rLv;F!Co_i+;0oVZ~YtDtj#xvHWU<G%}H0&NLTO2#tGUnar=Djo=0%4_e9Mh(M%BgeZ)BdZ#8=gIppajKK(o+i`JtJSrg{ElaptZWu>-D8E&XwaA{p`>gZ88|z-odq}JO6UxDe|!b~n3AWf7R!car-1JhB;H{QP(gRi_(J{7*WlU@gK-ytyU!C3a+shG39D+}g}*FIs@PUAb96lu<%4ouuUqGd*_X_vWQvqOyp~erS*UiLS0%&PE`tx70v?;wT73;(-is!Ht9IHHXwRO--ebg)Z1r*lX|uiJ7wNKfC<VGw>uyXs!!A+SHYMbz@Y5&n6fZj1yR2HCMC-@2{s+*+%vywlA^{@Xu6|O=)&jnrKqt#$P5}f@YI6<#64)lo*x8#*e1DTJr6+}~b64*ut}yYTt%OBv<9!P?>z~UkE~4)DEw8Y{+xNIIS@o!zF8-ng3e7`iW7!#%reMBN#0KV10#ykDL0aNTuCS4bE(g6~*G%S}KSb&(?L=ViIv3~Wcg~t*(SP-$162~b4-Z+~(*f*BQVOg7xSRYd*P~Ie&c&YbOijjP=(wZ{)QMKnG5J@=*RxIVJWv0`5D94liBR{94UFV?>ch_tHkn=qj_VsuB9+UZ>~bcvMnlKHWkp0AYd2)4Yz@%H1f+kZ4J+DMO>WqXjGVPr>?<DXY4W0y+bu+)Bpn8soWoKy%Qum7dXS9JyMz0fKibJgC2~G!e7c;0QmP{p-`>>gX2h=Q9D`2kcO>_uh~@5oeiXIo1yU<~5AU$C=K2IMMc9yAijxRn_coKVlmK67m^v5)1efs$LeRO>rrRox<uPAgrz*fKRRVpW*dg<GfDGSBK2sC76ga~*VacvU<m4;7wz5GzuKyA;RUE)Phs-%brxyNv!Z$LKHw;SBR@^nZN-#UA24YhlYjXa&os(n+b=*Cua2!LzH_o6LZ|9xeOF|R8n7E90el1f-|9gy##Z7W)6|57ql<%bPJ?{K*kI99n9^7(ZK3SvnZMIkpQqaT$O8`eg!<*;@j48<n!ZJ!&p0PwyE}CuPU{FXBx`GLhVK|SXg|m;Uhevo00m~+arydx9VBktJF(m%mU52qkVUWIK@L=t;`i{4URyMmBEYgUx!e8J#>sKLYv-MMX{J&fct@AZXQpgIy@)hJnerjJ{;2-|vznUQnmmsj!Knc-~n|x`=OdV4ctAjSY?*ToYudSLwNfRkaDmQJckOZqS3!RM;<2uswP`xQIqYO8PssjM1kE796%zG>X_zT-`^K9vQkm7<yk{rJ+@}x0W={P!qrN>0R4n(B9@l^}FdJfv;0sk3bO{zGTw|HnW<$FtV$d?R)eK%2h4J}3QV5v(VR-|YAhx(ewJnb3Cv={^u;=h<aHljv_mjaTmM_qK4Wu=827`|kj478WF9xpY1Z@s1Z8k!qP*g>R0@hl686;{It%k;B@Vc39VYGTlP9|LG0O#(%bFX#js$`?HHuGpY)!<xpOWZ7wVUt1yhEV$1Yp<<gl5Ig`Fr*VNn?BY`Syilr}T~ssvW-eLrb7efiEh!2l>N$1)25JGdjxmP4r{K0tFm!VG1VX;}9pfi94{B-RBSyu<gCKSOl~``PHd45ze#kfO@hXPbV6j!K^%ixq00)u|vnv?GO`Rv}gaG55J9A~X2{s@}O6ZCyv?+^;EStd$Lwn;udz^kN;&T=pBAI{$z{5*DBI^7$bbW}9EhH^t(6wX!I2t-=xY%Vzrj6cgA*y4kg7z{BcafszP@G{8K5C0>-0!i+5=O6etem6{VUux|W6WIn3&{8uPC%aKj4=Tb;tj(K69uuDDtm>79Zzg4pmRI()2Zu^93rz$>(WCq3H;8;KQ+i=ExvbRiZ()--sXlZLv~%~2)cL~ru5aFvjh9%G?0|MkvJJ3NC_gxJu`Lt;aMBa13?F>9^DiPSD+Y?u<O{$iDL2PBK7W`5tSQ}fccXuegWrjtRKaDB30J=stvq%SJJSi+njLS^k30sJ!H5ea#4M^Al3iEUG%L#H-4b|+K<exmHlA;eq@O2KN<4d$OIqsgPI+sZ4Hb2%6`T7o|^y2Q6P!y4B8YYJp{-AoR!A5UtAEtUdSqigd<p(OL^gi!zaK^pGq4*MH&MLw+#HPXL}k5^~&ofsT_w`m)lSSuKaQ5G|{{*Dg<TipgiPt(D4}>0bA&wMk*otBPcWGUeLwO>~(XWMsbj4ASCz-3H3!Pdl6(0vCo`P#$N`R+J1ovRRD004yNIa0!`szl%2P-U%|)U6QH*X)<v~J^rl#Q@O<FfXx>HDge`HVp{)LJ-m-RDg%!;0v<jZSZhm}W^F~6@o}@@C@A~4#A1KKOa|45ycB!wcM1c~(p%I8Ld7@FcUU79@mKHVTo!b$B=-5<0xb_@7W4C5ADoKn*EngOGiE7S;+v!Pwf3{K!7^6+nQ9606>2feOuEXD{B*MvA5y4~`FQBWW1*2;<FkcLbH)MiRcfis!3O%i2463f(ZB&KAUR9KLA?NzU+^Tf=?PVZ`PMhWIF(>Uvy<n|sHg|$GSBV1h_wcUBcvIsih7!3wbtjr9kuX5?%p-0R6>nx>D_LE_k5K5)@lgEaz3MIq6nos@qLz9p05*UMau8k&z}zQQjR7s1Bnt4QMo)Xi$%E#J6A!CWk1vKxH-)i~2G;CCC$l;`N|wp+jgqY%5)?eoyEM){!$+apg(w(UK&_KRJR`NsEmE4Cc`7<zWUv0U+;v15Ni%&M8n%lvC-QvML?#$9KttdiT5raY)&R{`gzss5xUtn4JKs?%Ft<FYv0Dn&x=<VtK*`>0ksiiCudXVL0;8r1!NivHx|;%D@VFn9oA8byama?16*JL>k_XNM+?E9?>FvNq57yIdsELGuL=ALp&Ac-Kh)(p^T}EFT|0+!*qkFKxc*>@(T1RMe%)J>69f?X?qXmn#ZnvOce->!!@w7JarWSX~EkDXDg(}y0hWl+*u$sNGWWJ1ABKif5<+msgH?}n;U&o>VCz`+Q5CEnmc5Kp774Iw+d)$}Dz?e}X|DR7r75uum`yZ=ZXEtvV%z=TYdXpyZJ!pNp++uSdY<P)W`E2fxL6PO3Si^tgq8dqxM#1C)y@oqXh6IPa+jI3qyf`Q2$fU6)b%g}TK%$A6D`R~SL_PnO6k*W|F3UnW-7C2Lvm}8wy=Q3}-O!|=Lc-*Kc9(6n;P#a`0^!Unagf%xcHBw{)J!eZ?7_@^N;rwwmT4h&7+vR>&s)k<elc80s|<3LkZ*1F+BhRDn6VnsKsn&{7L3WjuSl!po?`LAO6sM$iSrIY)x<(yJ3VskN{`I)V!F(72dVT~7Eb2rk;h#sj~B7_#^Jnc<{WnQ*zG|rnojg%Q8S!+5Y3ZHpzJ-QQjbi}%DG%wFV37xgW&bhB{H`LHCHI${kOuJn%dp2B;lPBS-n*zQP1gSN$3+@{&~<I=;W3csk#+inFHkT9G5ZJ7^XP5-*<bVv5gEa28BEHp_>>BWm@97g5<)cfioy_r~kaB)S}-=JJegCm-~<|OGx&ZDqbtjv2JCUJ)*;lwN0Sn7|ruMz$mcoi+<WQ+c%s_c~K4oCBK4PU6G4=kmG>z?>mwZZj)$Ux4|LtNh_~H+rY-bxQgP?uPF42+BBMtv4ddG{rSLQDzXD3t>`%5@_QuN)Ajy|59zKSF2CYBg~tRx?(Mg2A;0MtwIsheTn^PkM8{IqNdsRU5&yE}L_qCOZ)Jh#bF1mup)54(Zn}AiR!Ao2_166?aWk8qiYXlN{k<7Jb3vL2xvMA&Ns}brKH(0!11C<utsc~-#&T_2XL>}5H2vj;*D^Tjf_dJMLZ^%lra4g?%f{c~8qCC-de@0Avo#Kuh}LR9K=w@JWK3Wyu<)MHvPZJOeS%!%S7dB#(;nnmS0lqHNJ&4<OXn$=Ajd2IgtJCp)@v!LruTlWQAI7eZQoEpW4%v-TA-R@%7y?lLoVH+dRY>f8{1VXbV(0vAJOv{Mp&2ovdAjgBXv*Rt$FMk?H-z!SKESDdFscUk{K6lJ@kont7jUqYgj>BGsnqhGr34CxF#+Z>^PZ(Wo_+T5FInSvzXHWd_w}hXxRnCNlwt(ig=thMIjxy4;}?ektWj~0yfm3j~!v#KnN-+xNiwSAsKfUI#h$I?|{CeB{6ojLns9loE=gn^ikS&^{g&ZXSEO=Y-}ELi%Z&LEI0+lH0k(bw38dQpXO9I?q)o&$Fp2IDd>v<WM?zXSx<u}2b{*g{_k#6Tr1qL&TLoAjuuKXbiARRZxN{-S_6aIs6v2nS$7AU>J0I1YZk6lU>7b1)0&yEe@ss7kXHZ^70d{TMdrN($ei%hO+>%&VShI`V)sL3rxIIIm<DH%q4Tc|Eh%O44d!ud<%{f>Nvy30Z#kDV*LkUgGP!pHaSX#kZ#FB_kY|PniZwF1A_Y_Iki6uVx%0r5-#;=SlmN8vx~LbmSybM^&0C=0yfPAg@V$hgbM410WTzm>tguxhY%zMW6KE#!Dwfrd$=I#m^AFiALz?)LQW}<cR%9`USnz7$VKS=ViDN|CKf-0b+9e3Uw{qWa9@8B+Q}cte*^7xx5$_o7azT%)$409U4;Fqg0n;knb|K!RPFAdz!HYNj;V|O+cksUQc`hlqv2yjz?XBXC!Cxkuw2&i<B=o$qHOe^sT3|Ri9-+`%{PMS_^gsb0UCNS>^}hayJi;n}*=qkBprvOrwduM<x5}_lbd!?9Ppel41~DSDJg0H2GHiqQGuUQcF+YIhGBcu$>I0f~3#tToBj-CWCwSX~Z|8u?GKpjq9ud7J1?ZG!&!bWcNV8MxBYG0y%~w?~KN7SIOuF8sPw-7|8Ar7Xh~gpj?}0M536oNqE+L%Dcz>njL|F3PI~=@fhKK%IOig{9=y!jwxTeXC&NIH`HRv_@3bj{8HSMz0z75nap>k#J9CDS0mL-4Q5O+rDGb8zQ3y>+~GsRraPsPumNKM{kt&W56@7`Sy(4uTrLD>-NAcxSL&*zbH8B(ydrB-gM63Mvr#4LrH(Z=@VLV;@Hi3x8URthUBFXr7Dk2BfK9-20}Qq%9G#crUh^m%xIlW0oBujMHQJ;XTyW{4^UA{X??%Df+GH?9TUth5W(r?U2PnuVX3XlAC`*!P8?5xAz{NSywR0))dCxwt)+4IdP4&^svwm)&US+bA_l&yg*cpGupJ9xj}c%p9~A9^+XWnQ6?|O<6u*BrNNNk58%sExK_C7F|2^=vv}Q*EVQZ^R)@rg-l1)zatoZ6(9Br6HPvp;t@Q~A-+g;S<%gucjTlN-BJHZ&u*f4Ua#uQqySoA1pCxPjYUF@Ih|p)#Gh-^y?22}>`B<8r^3J^Lu_$16a}=+FuHKR2vB$0Yvy(i>6I6(#Ina8&D$QAH>Q5mX*1C)n~({BKu~w<b_bFU#W#cbA6c>#lT9E-c!T6x!={uo$&BT+8OH-L#(Qp901auBN3af+J_RTMC2rawDbYe-9)Qr%wUB)2F)!%fM|WR}qk~LG)0^POut5O;sdF-7(h<_|NZaCvf7^8ai<tlABe=RD3L>Sw`GSmGa~SCQF^s?aSRtVh*GugABy1GzXd!wLvyT)~?o=j{p7veTQgI8Zkfp(l6X7`*F46#40ZiUp3BtDIAsC1)WYxe7NW|^x4jGMrqlNL2zKi%kWds%nUxyJ8iX8%W=c-MxS#!@_bb__b|6A$XB&>+*XPvS`EBbO=?@eg3n{A0hn>6)K^v=8z{Gz&Cc_y`-Q{__0oi8f}NM+*EW?28|q{=MK9JLr@d_$Swujz_BLrjwZDPnorbdCKA6thw9P_;eMXA~S|bHtL!AP(-oum?UJ0q3U?-^_8MD<_mvLKfWRu_OBGUix33YC=skK1lo#ge3Wt29l#3;;=jwOCB`lKPOTy&9Ek*=lTH4we&%45rXKZo2A8BS_Y-h$8+yL*P`PltL4aQ!E`K5g-r1egZ;CJvJ#UGe~QE~s8jHY=c2j1ptHxRAdc=kJ_~K^MgTTeNg)8Y8_or5FkxVWr+Ek`%wCKO{m-R!lO}t7hyMSsO8@~s06YLe0QGL6(n7PDy&GaIAtvfm6t|#zq}_sW@^5)o#C&J(%ue=9dGb3Xtu-)c$jmuoRB&O_H5(d+lSxY))OYX!zHJp(t+~!I=UjFz_DZlczwh`@y}9-#)Dt+jw>5%wYa3_Rvkp7g*LL2azOC(WH;z*v=4Pu^aJWMR9@40@gw-Ip4TK&-sDoI<y122}gn6b*&txcoQZc;G``TiBURxi-LtPGjmX&kP(<zwYViBbr9Q#MGzW^Xzo-cM7{lFZQ80nh$EeGYDRT;X->ZxB{UkOcdgi~{V#RdQ($)TS97coy7VM+)c9U`#DkpRp8oXH_ekE&`)KLLXbyu!suX*V-^UnrY!^JQGf0iY*p=>z*5@n1yOumO^q;SJE)P><o`HrE%)<Skk|ypS^Bb^6TBq&&um)Xql9X7kW1JC(vDjv+7$iJNk>tnb}qE<DP2zRta{sGTo{a#%oIjKS>P3@DT=YUKf`j0v~qsJ!n$4yd<+VYGrjhOxqS7e(A*?DI=2f;PZONos~NQ5XN4I)4fdZr{k%gLPH4Z3hUU#m@fGz2K?O>X7J(4i#xNgQ)L|KLP9e2oFHNofy9UXzr&#oo5NX%XMapA$8ZP<vyxK$B2D*nhFVGLSKg`g@nYpxnm)AgSs|ZL*t@Txp|lq{69lt{{IM`1lC{x2vXpMVyw0c0^dDZ89R!>H;mEJhgBx~iG2Oi6aQ-mL@wwMRL+kLSpdle_x+M_6uppU(o!RG73I=k3`BVUqHi#|OTt@YjeJfK-XnJ+E+cvct5wPQ;^b^cb%upOuYEkzG6ScbzO7Vc<{YmFQ}UC4oXLI*VqXiM6ItLnw)LjfiBfA@om9uyj6<9X=!nIQYo0!y0U<IOIfKLr_;NFO@KkBwc$6=CuXES54+%6i*}Ai<MVYFx9oee-m@<ln^SzcM=8sVCmsjr@iQ6W5O)u7}qroxMYTZ--9qr^)4(E7eWPGRHc6`s1zP#)jU$qgVxhB9R1t{PmzI^xa7ZFOR%n@@EAZ9elx>B_sjQp}^@{;dCfmhgs=8QuEcg{<3cJBs<U7LAOhk?;Si?*YAbSKI5N4%-fu;$fAi!G|fI)V1s8IQTwl1^PEY1vWtd~{K$BkDQWPxy(oK;r{dToJ9SYQB<3Re`ZkZ3wka7ke4afbN%R{XnNMNT;`Fi-4%-LP%$@z?oNsP*Rhl;!!viq<ao!m|K88nmpN|L&9axkCgmO47Son-&_u&YsiWDKOWR$%$e;D1gk^+G1i{oy?q|YJn9*S%7<*R5T{Klc634-Dqb!!5}S^6IbA&w&`iH_KR!!W$X`bf(e$Xn940o$(yed;+GbA#B8T;}^&p%oX!4ZlDQA>FNM8s(ZE41aiY&5tGMFL~dDU{WQ}+F*f~j8yh()<L`bu2e9vIpY2ufnw*>$6g*2#lyIdZR4yK38XH9xk_u%jKSD<j6ry&zz=-i3y~*3t3+y_;U^Emp_DsvrpJdO;$;u$o&!{x!zcLbt&^ahwP{#`6;_celVcHf(uXW>O=eie^cFQ@}(m--wENejkypo9vYw%RXV&oFlU=Dpgd*D|F9`(=6=;EgPTRbvNNl6_V1f_xW6rD|E-UqYFq$lJ`2#RXE}SEI^aTo>kJ)+#e#l$Wa%#Wz^6ILogRpic^?3u6xHOZS@B#QOgKStr{REC#kAxOGtPpIOSWPy$p8o0?m*w4=HUu6qo?C(Tfictw5KDHNH&g0z^>9U7a?WMK{i)GY2{xiCW{??_K&}Xw=RwA9Bm~vYj_*RrD_h`<{E)@;*kCms8CS%uw+kQf4sDrutG!DV7#|XC7!D)|*?=t+jJ-4C7L!ldD4UbjKB(Ihe#sCNmcWf(=oe#+K#MIvOOt<RX}oZ-2$XmYRaN>+VX0O3~TxE>5nB-(Fulz#*-4hjC_1r%*>TTYnTIjKK9YKv|*AuQtNOv?N2v3~Dcb&}xTMQhcYiWcO$l-(*d#5)jT9;EPMa^|!-OnVdUQb>IVr%A^1Kj<(|}V;FL=Bf+G_nr#E*O*=ZGW_jTw$~<0D-J3j-oK#xizce}Fm{obg2)BA6C)&BRSD|E{&F9oiNw9af**iFB^ZIW{nnYVYFlY^Z67GSUyD+*A1gq-iu0aIB&!BTpMtL+yV9ch)qsk&%Or?BKVdyRYyc^WXLlBMK#S$Z?k!6njmQg|Tq95xSvk<&ZFDD*iWjm$Wm|@*v;vCtX*A+uD#?rWrH=k;w&@+LKmc~<13@TGkTa8riJ8GNXdGp#-s*$XSENDk#M!1?*=ljgM@M`;03DHH3;@xRP(w~?O|1Yp}tMXeToGY)rF8)>D!QY~cV@ciyMwnh);?az^W^`a(Q1-;T=wRM$9r)+(fpN+CoI_WBl4y%x15dALPDrnyag;j4IloT4;DyFpc8k_i1h8e)5-^ipRCcGG+8FamM{%KVU3$Yil(vj$dgY&bcf_gH$ui4WRg;L|D~T={S0Rp;iXfpTLbs!MX-!A4W4=T1R1Vi7J3Z&}dj{mM5UK7#i-djpK{$Dl5J_uI9(<LcG$x#==VV#jX+)gWZEGeIJ65?5W<hCWW4);ACrW`RDk50FkL0(2WKAP|HWP#)>>SlS0Vg(z2S9a1eERh%fMVhvu5u2Y3fol-0@JY_#qJh}XCGBUgsQ+b1TSPS3pqEd<bru#94KW)dUv^21mz%R%qN~{Ax_Kz#}2<q8CKD+Wy~JuzX!^dLtDaTX|l;S5<ZT3`xDz*pGxeA`dblWr0_=9#kZ@#;=pYOB1{v|ey9ZrtNibUF$S-|y=-R7W1c=QN?OCE7c#M1kzOJ-#0C$FQ1S>{wmQ9~4}IBgv6(-|c9BF47A6Ts!IU1+%0>kdlMV{JM*#NpcpNZQp$*NQk({NQ@gk(RuoAhsCAX;-+i)0Yu!M>LZUAKf9jtiBK-XOK0w>0!n32H|fw)YuYtFlI?bWs@u{+)q<ZOsUl!(8tT8R%s?ZJ?gqz_4%JBE^)Tp4rkCTCLP+|B*$#D1hZ!$hjd6vWz1$b=(4N&`UvgurAH@KFv1ia^Cd9pEOP8yG14C<qQ8MPvZsfnlHo1V|7JbO4kGZi;CLcyMeC2n3m#bIiO>rT^kJdslQbbCba-<@7lzSl<6A%SH-{q`<&148o{WR3!Ewj)pKQE`DKE1&9{w%V=h*873Cd)Jx`nBrB8aWL8DxsVVFDuJU9v;XNj!D%<N=yB^7ugo8C*)s<hjL*F|?i9s;|zA?={-ksC+Z>FyxZ=QQg?#u+qML1Je@8oCqW0sQ*i?8JkS+D4J5~p@mPV=x(s?+L7ArdZHM<*Aav%U+hce#1xnygn(ljK62=Y6($p52aTyXO5pTZT8=o#8u&m7bw#1~ze_Y(4WTu{>5(teI;sE<;sVlyo>QyW7_}9gU1rRyF+DA?93`aLls4`>lWU8rK{lB@*I!%40oImh+vV6<JccM`lI4*s00uO7m~TELy4QtV5*UjASR7?ZV%FL#HwYgABY<v?Mz%9Oc;JevGV%&cMO{)dq6%&=an^?7{7w-9Tm3K|uCfONe6t#0s88&M>YRnir5=NfAx5OF<7^lC0nKSynI_EjGWcn&mlt3=uYqBKd=X4eueXF4?XX2TH$$D-i&5+9N{1O6`v&v-vnuC?I43DCypugaZI1{}9I!fOq^$>jXGKEaLVrq6a2I{g?bTK>Du%ZF*%WtG>vvhlXuHX6w{4C_i)k@R?Tm-W;>#0Hcu=LH0*H-2+lh1_f24uur+-CqI5=hf9ykj$~uF>;W77*R==fyg%*)w2)ZaLIMb40hCg?>wW#Z4`xNR#%WYZ60PW@b(s2JnoH@yF)68I0NT+%3jAT-pBr1&uXcc%0FcA%LYU5xJg%0@A^{m9@}b>rcOQ;rsVK-8f-;;D{Qr4cN)t$g;Z2*Rzw8us-LwCnP?H1xrRyzcQ(lw*>|D(yUY;RS?2L?Sj7mf2^7hao6J|MsENze?UaNJ$;!!$sLPS>LGF&Bxl9Jl}E&RbAx%n8a2j*cLn~-8*e?{O)ZS18(QPWFEMr)Ay0xcnOBi8V~Kva=#@c4AmKhzGBh@$`Ax2ELg&%mRpS|QluR0~jBP%;dfqBdb<y*^HS`=qxz*Gpjm_Mhl6`?cshCSYBmhPR_ZhL%b+aR6~5fI$|*e2t^FCV7hfjiT~2=yF;VO5;j{k%Fw~5QU}Yh0iLm0hH5BNW%KVS8O^4;quJ?BVGjV5eOlgi@i0;Q_lc3X(ERULcIx}$UMk)$be1&nt>0{eAx+v{{)F>V$!iE+&)~GWc#|qs7r(EV^A5%(Yu3$&}K#l=>rZ~<OUd<8tC;6JK7ZtJ4z!5`+OgI54l^Hq_a4Q!2?N&Hy59op5=S5R&)Iu`ug`Y?sZu-4`R30QW*;wr(;@u=G$xP{DKK7dOD!qAdSXG@?)P8wBq%KUtKgK=h*6WCWC|zg0^|wgdI-Mham{yTX?2?;_pz1_iE^S(p~3>P}gV|%_3yOa|GEfj-iM0Ji%<TWv?Vh(?5bKeI6-A!{1Br)0Se!c|q(Q;XMW1PY+T*{zv5){uWtwTk72|o#X+=O1#(tRHvsI8;r%^gCO!A%PC<6J!2s|A(D139+cC%2lCA5q8R)p@klqcLj>XGTeN1St?q;C1IIq`O!AHtJM>tcJHhq0KH8^dFY9;eOUjujAivdV)^{p-F0X73IgVs$FSK?J|0zjVgz`gQE-O@o`@qpaP~8{KR$xXMA%O}Z6fH2oHQ}O=X0=3cCb|;>BOR#pIYRi5<4L3($7GjR{D6oo<$_@W|LHlzH$Hi#t%r#a)5Hpr8HmHNV7T`ojZy+H;<%I=Du;;`UTLjxrs-ba0MIVk)}^Rys;)er6N+g6@pj#fEf~@j&d^d*WmVvxcWF%CW{?#1ICz8k5t6!@NQywXvIvI`y^|`~=8npA58(|ig0`i*B#v1S<fEYumd{Tq&)tH2U2ZB!QdDkC3BqNI%TE?qR&^idbwgW}ME?LA-328|;6*svV)UiRQkY>j-Mz=NPm4d%xp{~18LTRiRd}j(>j)Gi-9{+6sqd6N#WDupK%%^%jICJfc%8dgbX$@m(fS`N?LQ(rCqe791eKk^Z1z9W_+4|v$AUyP56`QqecuTe=f_`T;h5%zV@DIR*HjbhELKTR0lH9u$zH>1EdM+j7`M_A)uo1pGC7i3Wyui*32B=RL*WVv`;8ki8)764Z%l$mSL|lA5@y@s>`Fb99a6v>;6?#ScJo~$Y_3K#{zzf+$I^{{&VXZSxa;u}*bmz#xzf^yzM(mAovEld>5v{}SaeR(On8_3O7g#Tt@v;ahR{nBp)l%K#GYziII0je`iRw8qhgnK-R7Ecx)dyR&yN1w>a>ZVu?TV$%oSmYOBzzes)oTkFSxkl#j{Os+Kvv^(EQAhYD$s6*tCw<_NG`y6v^MIPk?q{@FzV?(j>a9+HDtfm`aFnnY1D!2hxaJjSf7WJASkwBXhdc49C0;wt-pS)2n*38#C*IFD$DHCf=%HuXzvv7j6P9!qQ7~g4WnXprIn6)Hf1q^{X%;?`d~GtP2^-9OM;PFs9@Sf-?P&T{!RIz$~j45$2LSFMEXOkv}YNpfMqD>3H66TLs6sYO~mAbkC=?(LNvs2mY`om8hije3Za?em71J6%GudB(q@ut33Qc<V=?pe}YcS_e=_^mTZQF7GeqK*Iz}fqgxagY!T#RoMLMILJp6^Ulhj!^)7UgpN|(paouLdXn<W{!fMrNjSM_%-stR%qjVYQqOgm8j=^>KG+RTf7*X7m(!m*?RwJ&nutM%L`G(700HsU?6wH#>0rbcKs?xL<7;q~}a*$vc2n94hq@*Y8T@ew9wEq8p-gyCV0dfId==}1qah?I>T%cU+tFywk9*U$v4QCL;M5u(3k199ULs_sEV+p0&E<(b24JBM7ie~59*T@xr@XLoDLa&mQb>lAKYL76KcNC|DwV3`PL|Uo2nfa7k!DiKM;=zyoFwYVN7>+6=jMfGPt-_SA?(y3~7Yn&il84a*T>&mW+14fI8Citgp<)`yN&svC009PYjS3J7KoigdP?IoNmQdmK(D|TGnrHfYY)2nv1H|p0V8`Am8s1z+9v1Od$t@#UW->C`qtTG~6#BWyh(h0r3p2jsVuyZ)1A{+^f<_^M2w_A^zSv_nuF$=wxjz-#&9zhPAijw7=Ft$05>zMz_3)_$JFF5`Kf)r5MSP#}CYOM;i_kU{Ji}RGf&XHV;Ui2jX)n_VGsLKKu=D6rLU5bMcy>90JZK1R$ej?x;d&L&QDg3pD%-$?La6e97#3lUV2ur}1P&-VTNpmpYeLWINtxjiL@R>GmqkN$k1o~;Uc^Nr`m<t&h-jGRQ7`RH<tZrG4sJ1$FG0V#(BPD!e)hw=n@yEt8Zp7vGeu>(wrCB{be@sN!ptFBLr}~r(MnJ_)rEr7Pbe4Cxh2%IU!#~cM1mq^D?^8b=JUV;l8g4xz$6e62$hU5(k8t7OiMU=l+tOGpX^|(Ayg<La=RlV62iSk{zl-WBO{9)ZrUZTPsaIXjypKaw%|08htPOO!r0K%BW><4OiX+uDsx7zS0ijV-Rw5&huJn*U1o(kIs^&JD$CibK#<1hu`rjwP>(2UB%&OmvGGNaVb+Y$v{ML*!>}+;?E1xD``BncqJ-ikA!rGq^a=zefnu2dL1E#{MPdg9w|(4XAZO|%YG9PMMb`TcV1VZxq0E6-sLX~lxUBtcX}Cd|`fx&X29puPf?bqnLnKUJAhgJ~{`yDFQCUn(piEv?I0|7b?(X6Z2ZnG26xav%fEb50)KoAy%$0rRV$$LzvmF+KvIqDQUT~&EEJQtX+(k6?A3tKjtgTruc904?!QsP4As%e#eN#4J=w)<<%}ga+u{3uQv%h`B!MQNVa^$l8AI+QvA&-SUe)uiKBgP>^T6+NqP>A?Jq#xVj#A)CpQ5h=#X!_72!&uCrG92PC@GIfjdyG5?^%!M+CWphul|pC;4}lS(g|j33A0iC55FAQ91g#G}PUu*a$HowLDu=k_JA$){#_T><I-^MZzg!>{Ld<<kBv>ltObCTGXab2iMu7yGk(e~89GgfXMhkn431Lz5B5{%lAr?bT$jAv{<>i!xI!C`@co}X5-y?log!oHPZ8a9$@N>_{LEQ{3H<Uq65x)s>^Jx}y3=>{FR1YFF8IoS12rlbTL^Ry%!%<e3P+AkF9ED`DpbQ`4RG7kc3<fn={vuwwA`R2ipgd^7@E3u?%)$+FBPg2S$Y(Ab-{mNRGUp=@@oy~5Rz4vJ33JhLaTU`C217m~<)+ClLL0ESSP}YR!Aw0$8TD8b26h<eE=-t|$l1k&+lgY>VT>2tQdTPRzpn68B@%-lzM1H3nIP<DBmbpi9pYg;nX>tNRbK-bqcAjvq9bUH0#`v?^oIsV2k9aST#h1duqqL9RV%{hX+@VMK1i2GFeAM%@c(3r+?$95B&Kn6pBh^m#H_CVs2xTo7!k_0;ME94c-VtXZal=y5(|PRWFoSX^46djPwU2Htu-))%IpoBXaw@ZC1;3|woC*O7ZXCeW;MikW}`3-Yu;fg7$!ms932rBf%hcb#hV*E5GM2+q$&h45gU)MxCi-MXr3YozvUYNQMp2So`YU4<^l5XZo-6rPNNf>Z9+3?qZql~tec)N>;k`wL}NZ;_!3d5;ei4lR5XyYk9k&e<%X!39hqrpNC*Z^zL`75Y9d4%<m~hP=i8A;gfJ6#^DqKKgtZ|1{8N9zPC67!35rujsV#4}1&U6ngiFrO-Xv3|2{1??h{9>0igHytM1zge2@9pua1;)VViO$;K|=sA1VAt(LqrG&005*}V9*pm&6TcaKr*VfkKOe?@V8sS`-5gIWhP(H9On#McP(4>gm!U{tTA8mhv-ii!~<-eFFAj#+v=4(r;znF9?xfa`D&zoA^Av&@Rfj3Qe{v-9WyC3C)P31mA$=THH{g7jV4Rlstb8eNO}=@I$}%)6+82Q)vOu*a?JfvrPFT_fBySnbG89z>jH>2KH%iWB@&hvo8GD3d82ySeIU480DdR5*6^n)?lP@|I}Xq61zs3HX3R+3XhX@KNpiW^uYUrcIpB5PSN(WK3821=eGg^m9;Yz=RfQ>lVp13?O$H^3z>>6-btlnfSnoOd7+fMG=pnI~bM?-Di!Zl<=c0*BbZS{*!fyZsv-dT?Yg8}4oNAy1Y`xkIqFu_yScHjJfR15Dcz5M{>ly`~iCBp((=vTU;FfQJY#=+YH<=h`bg-^0TiwuUp=Eya7&`GTX9yhTYg`T@)t($=3-2*$*B$jNY6OgHu8oxCkj=$9?rtjZ%rDO)*z!|5JEjHZ*sOY)3NVDSv$7`07*`cuO;x$X5Pu3w0^+1qT1?2z1jkKFcnreBNiLYt)#ya2q37a4%a&_dUE9Tj<e88_O~xlcjg|J00RVJ>FsPQhW)gUVY{vaYxM|p|<%(AsP*x^9@$dc8`Z-3)xDEv!_lUnDfoOh*-tRR4O`De@lhnR-N6;aP#R2D?d2W7Qs)#fw)X{>5b>#Aqe=GyUej)o;*Ac?R1nouEJ2Y&t_@;9aBaeJ<J(34Y7P*Yvyl9yaaj{zaER&Z`c+m8n^><Z+TP{S%nMcMxW3hHGfWomx#(I`Bx8cWP^}fyXF!fmGoX|ymJ5__e4BmPCIAn`5NU7K0&kD;1*Sns5Fec!Au_BH;lLIsB^apboWcLN(HZr<CB&Dsk8Vi73`I<L5IaD2ZbGyriGsC!4l*UrYFlaVePS5~QEzm!=@fKQut|rYDAH=aC)8Xc?@h;XH-0TluCu2GKE}MdC5u_H3fJVIeiZeiv8bPY=WD-=NbM$(uN;cj+#QtSD5xlR_;Ru*_hoNWAAkT2wpO35dS|SFBax?cF^H{pV;5*GZ)H0<~GrV&T#8iZRltgFC*lPumwSfr{(ZE961Xxs`SJT;YeE-5XYK1g40wC}Lv!FHL30T0g%5c6%$FMz=drYZoixr%si;Ad&7Lky~0azsU<lxkw8IQ&7z4H6xaLISF5-^+kB=kXBIFDR*K*7o-QO-k?Yo7Opnpa(F>1gtRYCp49wbo#gRPw06>pX-mi&tR8q>O|VI1>*@DG?3G9zkS~%oSt|MX9Z2M?JTjPUq6cZ<IfBlo`~6#~qyLr0+=X-A#v@>W4$s*Ki5j6@6tp>d8H~-6m+USbikjTZ3(KvV4Xz4<}Er&!7^>lI+}O^B@#jP0hWqq~1_%a$ulzwsOsYF|SC^gHjH3^SsdAIPyebY4y=c<}5bf$gCYF{uN7p5&0H$vaFHpmRq-lJ#6)OEh^Fpg~LT6)!m~?DDG}~ude9%i)|8{$s2_O)6(5^uu;W&m&czVzl@GZffqY1Nm0HRmLWb~5<sPp)$EiAO!M!_Z3Z~`u{YLaat1*3Q|X+rvkQmA{3Ir;x<PHU=Fq*`D4Az)ixKZ+qRTA02{%xMS>uOadLF_~c9zR$u;z!^2x^NTx!g?0%DhQd={eY;V_&O%AhTO&&AD~~|HXyN09N+0fth*`>s{Q9(nPhA7QA>76aLfNLw061(sWBj>q<D>%MP-Tt;q)54p9OP9k;xje1B%!FIpY%KVyBmjQc3yI15?4J)NcX#5MZHmgc)5rs}+}UTUSp2H-3pjY6&KU<3e?o`rHq`_qlAU*_*}D~W80@yzmp_E31^C^9osQ&cSNU5381wwZ=Lj}sw4DNS_AGeu&`%q8Z%Qr~ag5xx=>V2o3@JR+wS{wCgBP^jWlNIk4c(L>&;4DSN0^l)m2O6>0>IQ=%Ek}FJq^To<%g!=}0qZnlm{Wp05z0510hR0+{e+LPbGko^$1i-YmCjx}v4g>H3Rurmecbbx95%HjPzvn)o<N%<Jo$ml1?wjMgzJ7T1li<xcsVh?{;$iT8oeD5dHF?xTlDr6~KiTWaH0ViqG#(0Kk36qjtcx+`Z--nnH=e@CHX}rs2}$px&A|BTBU@gV$m%;_w>udf8tf5d)&5^>jFJ0oVaJ5s?2q^7{WG+prs}|}0trErl}lV9R9>Ox#T<;tk|(bvF*;HoEXJ`vS#KHFCx(dRmhMR@Ji=&wO%=7bf7>C|@iy}ZX0Te^V~!SVd(=sVR`0fw@?=DI_iy>rJ0Nd~S6{UIKXR$xXOcJ|c5FryW2~xl#8dO}aRKy}{V)da_q;(@;=eR;lM-0wI0(?fp>l6&Zpyd9Xkh}O;z}^V&!@oEO)p-835=<aAaJ=$gtYIff9Pv%2k)*sL~7~yRc9{^`Nyi>|98PU+IsBRFTJGn0{r~sJMKHsXQk^-qk2WbtexFaTnP88mu`7czSvaw)NVt-2x^h_Wh2Oq@}^){{P#gTXi8UyUY_*3oG4O!lF<b2{6WB9m?hj}U<7|<W?%PuG9Z5)&G_G%^%Xy)z!Wp3wm)xiG*RW(N)$hnLIP7nZf*}^iry>@r6$lOyBg6vYX1Qh+H`ld7OYoMJ4VOC8Cf#05Nv%Qb{3~A<Od4=>W`rP<FNs|bME*-tLf+Tg2_>Z{gBY`LD4dc|G!|ZG3{3P!0*U}vZEgi>SY0Z_;}<a6k=13)Hh46{O|rg7vniD5~^gSHej{JKX4<=`s4LjSMCI3gml+zlOTZB$U}A--}@qqM)Z_zw)u$oebo-m%U9kaCA*6>0B94d_tNi>{-Oxw#-&sPbhHR=0@Ve$m4K;sz_b1A3HZCYRjBMW$m5jmSO}C%d{W%HO_2XrcDQn?$Q1DAba@Db5fqYRzQTGX&FQzjm7RP|EGY#y;Wi;A{BGkyktjqOafQbTKFG`yIj>qzD}Zi_0#yCmseEM;z_LFU<L_)OGZ?sD%d{Tw074CJxuMOipWx`N9A)UYS7HvXtE*$#-;bGOmZkC$_hYIQb8e!Eu1H-M&e01QU@>4$|M3hE6;5IY!2i}g-hl0q{cRsctK%q56U-!<ON_T%ANmgfL2YXrG?@iMmWD)$3{YfYKt;x>n)(j#)^6!%326qtEC!zaLTaQ71-<@C+x(fDdD2$Dr1&5v)!OEH21})VTBG31=sGsWj2(6ZdTsQF@s7wJmXCl(b}|>{JW=gyoAJUFh&ExZ-oSML(GT*4wBaGnT?#)8m?5=Jt|WUO$e--irj$Rg)LlC@kASqXIx<i$n^D4ey{P%%sIj)E2D_D@K`BzOum%nQbm7cAg*!SJYX~pGjst<+wEgd1ds!}Fjn1nHDS!Q&vu8{{b7|RUq#1ol%IAdi9fE$Ux`07!R95on67yDmW%>!vhfp8Qr%YP=5qYhs03-9s*`_{)Fp;v<*$&md2G5a36?n2PLR)!K^q18m!u%fa<?AfXn_Zf|GA!L25%C-@1CRhYuaLq~_nv~R<>BdS*+Ogzjc1yU!ty^jS45A85txaW%btiK>{+@&RBC1u-7UiUU5n^tOJyx|2!z#eQ(Gp(>DWSb7_h%q0DAOpnYNzz4^=Z}J<~Y82`kYv;4bH=?nzGaUbM0RDvSq(a;D29ZRG3DecrvbVTQZTq$2?+>IM(%3V=@Q?q)Eg1XLdbHAp6xY;t8;%#-P~N`ANu8-lVNfuIiVLY6lv2#8w@o+RgI6IYx#s!QGoF51Smpa6+S-n{doY{Vj-H=8aaqVq06@Y9NsJ&{aZ&?p|3T^_lL)8Q&9%*M)QJn~PYk<_a@n5u{-F?aTGx``m3kt;KZo6Go1E1=Cj^_IVLEzYx%5#&RP$1QUWTKCF8q~E?Uy~ljVnJsq8K?;Wxh%G^i$qC`Q7mw~sF+_O)!{=ogO`{E2)Vf_y#Z!L_649G8REa>Awk4nU&<LCRnbRyvw|{14<#Y+x$zFJ(M)nmoLt4D|*P3+rCgA#DB9++inK6TSa2e+4o&W#noNmWME|O9(Z+&w>H0aONHPWGAy~xU|xKf~wQzd_XxQ)E$e1w&^X&#Et$5O*ai-7Tq6&iJnZGLvAnCr;ArCyI3c_58*m@x|r#ce$>?Jsfc@DT%yLU*Pw(K*iO=kgG;w4@)`?Hjl27rMKC^@H;Y>^wIctUC2<nI4(J!ZSV-pVNj7W>JGtGvDPwZ*$1J*!-s1IM`_cPNsF&#!P!1QkZ4{x%BS`^IE6-47H#!mgjW*5ks~xY9-qU;%>E`Q_J8-IcGD2pJ269uFsA=actQ1ExbC)A3U!AK`>%V-3Y534*o<ANh+dGt;=UqQ^-}WmL+5NCj#?CPc&*afhemKlxl%GebBe?jqlLY1CydsTHR?(vrJscz<O8to@~&kT=5IdO_vsi0rf?63SG`FZZp?Q4yK^>is5X8D3Zh>YEiu+)I8Wsj2c^MBAuVn*vb;CTV`X3o{HQyzQ(Am7+`pd+xe4Fq$3xp5sf5rl1Jk_%gzgzJ=xDv7s29J;URwQ$1aCJ{?~?Zp(a++CD6A{n|GQhG_mae!WV32`3xVu0D-10a$FKh7pIep-A=UV<KrVarJG|{TiC8xL?CG<xrh@N^mnbk70U68*Nq$Y36}dU4BxyODfWrKKTYv`kWU}I#GS>a{8TSfoTA;ZeiTZwGBz>qubfc52`mqlWL9w^?d924>)dXp<x|huw&*fX@Csj0IcT#B<hOp{W-HG%oy*c)0A{c{qW}}y5FhSq@t3B{Mky{b>JrdK1C=k>3*`);qTDY;n{TP%1YEBy79|j2P^i+%I$Ggkm!XS{3C(0Wap4NOQ;e-y@HMhl=FGIaRx9O$X6`sKOqoa6C#&i4<>vfz6^PwlW<w2LaF`(=u{1?tS#>2a%R<akl8Z1JBHIn84zh3qY|YtEyez{j=K*=no>k0uP=>)U#a0cXY0;+6cTzh(_2kA11&2DW_^*3a!Vl3rq&;~#o9RsnL@He*8FO`9fY{Vd7W(9Ws+v)rc^=*;(cMK^LW^%odGLx?|LCSymJ$@Tk62nPqw>`M5A$E<qVJW$C9q3uGh{qwFG^WG>B%;gQaaPqIo=TyXy&#eT|AGrn67T`S?*=FeI8OR8(xs#_wt*zS=(2gK)N@dG&!2I2~b|5#AiV)?OAP2_=i{QvST~o&b9^TBeFb;B?3`oGq3)^nTLNO6JhMa>}>EYSSuz8sJw`H3fAHbd-5f4osQG=M!?TA(p0nSbo|feJtEo}!$`TOQ62zvWyOA?abKz{8rwygZkDKAqNX&HKncXyI^xxul+ja;$y_MJ?A68JmxvCPBYOkE<|2T0zkr~7V1RX3J3sRZz0w<CO9*5AiTnGRSV97!JBop?vwT=&f_RuPV`Z*FvaAgtaA_d`87f~Y1>zLx3l(lgB+++OMO6?If*wPgE?h2hhqf3vW()VQAJyUzJe3Xt>;e&NAw1}Im_wzf_0Bm8k65WyGe~(jc`I2qo&!Adb#3{{xakRB2peB4vgeg)*p)AJ6p9<8@Y(m`wrVT-te{ZQlr>dV_5AB=xA1c-E&ktCaLAj})IF)~Vhvr>K?CGO(u_7@J<MIoOpK%{4dnr}BA$D%8K-=KaxpXPQ|SI6I1|7%?D#9lAY*?}S$9u#0-~%_Hpk(mhgs=xv)60?#_$*{a(_zfY5zkle$9d@%oz9j^`C_g2r^*5j0^U`@J^DFt_Zp*O9|x)Y$MKNmb}zz-~m2=gFb=o{gyfJ_)~v=7qwaDbu6A;*Qyx!Zu>$VrA8-h9)~(P_zCT~?a|**z-kE_wOn8X<!FtRX*v}6!Tp;~D@_vrX4fu-g$N<U2vDm8;o}mo!(+(KkORL7e!fDH#n}Hu=^1htcF{_VRRwSNPvF;Eq{tO9cU<3L6?nq6Rb?~pcQ;IdJY#7gtRHuF^@mJA?ZYwYA*aXi)5j%V^7mA|*`}f^iRMo=5G3MgX<Q-fd7zt)u(4bT$<VmQ8PhuavbDyM1Bx45@wc;+jsGJf$nHNaU<70wy9E2L=6+(Cd%0&SG{HA$)eQg_?yCV(WCh@?HSm>JFWNaZD!-XyS<`@?3&Tv{?2^%M<puiiQVh&-@|VWIhMg}7m@TN^A|7l<y)NH&mi8@sldBr|A|P+o5RZHkvn-oHYXc@DxZDgG9b2`+4b<QKOL}_jOZUvq3`w&Z_@IZVe=tz<$%h?<8uMS%pz)W@etzg5VYqI5R1YS=BLOriAV+Zd?2F_z0OoRO8*opS1H2Q|B_m_6b@;*^nWRi9NlCKo{{I&OSpZuAUI1s9_>Fs^GI4)MN1Rm%U$QiI8cY?dxl;uN7pBMeVW2A0G1i{zH|Pb;KMJylixXi`znLM&Cw4?0@^x13mUC=NgP!VHDeENFFX}&xa7u0*n_B5Yn@1foDLPQejOV4=Jw(1%H9~LqBh20v^hn$+${-4h`1G{FO3en6+!YE<S2EEu)Uc<qr!}(boG}+u8e@^)N1ZhhEO0x_W?60Bb!J3Ao9nF_kyN-T{v}z$uU1n;D$!J7i4x$N%T%)ldUZpmM!7FJnGBV+s=sMQ+Bt@{k{jDliphk6E}r5^cc>-VqN)rZKZHC~G?huD*wKtbx`S!1<t61xSR=Fk%*@B|B;*X0hWambF{~`H5(r#I7z76dDokK7Ab|k~1qd7@9FTD6fdLfo!Qmha<N$yIg#e6Tp}~c66r&6?9NBQ8gys^Fp-pPaj9*A5W9*Da?<*x~XvmnGOykz4L=`a&|EoA<H!sbn7_^n1ve^4V@)OCTx6G0mQf52JID(U?vMM>QF+y7c1fnR$Qb;-JiXOtSM2m8iQN}0&ks%S0Ktv=G2?~;=AcYRN6&rI5t({`QbO1!)Myf&9S;17C3Vv;PaFkN#7s^Rs<RLY9YFxAD2{>FVF1kI+(keIP8=hwJmR5}aDCLRdlq=bz38!z6b5-;r!niw9Afbh(q@9y4%o!Bh3T6v3Ni6)ldGl=NEop(C0qHrQDXbSc1SqAr0rnk%s&tvt6}*!qxO(a6o5~|dA_g;X<ulV|NB+9+#03yIUU#0mXa{nnQl{?&f@a(B&}yOR=Xx*?HVNpv>jg}k=pyVA2Sy}GLI5`E<hTd$7FETKmfv%2E0O~pZWF!*ZF{S5u3Ag&L4V$~z%0v$BS%*#uJUi4P4&hTFL0m&MEdPdXRCZP=kyAYuLD?hYZQQ$9N`)&u1(!wiF0Ix*Ij#}*%9eSE7-qUzCQy!aQHNeDPX^^m_{$UArF9!9ybN#0b(K*t~9fmX1+7frT23wIG&PLL!p+u-ys_AcUn-RiF7rsFDLN^q$bBdH%NY;Yl`Tn3@_}65ZuIEsC2_C_NL~U8-z>29d;ia`ANfoLf>h%(c7|dSMp&|9Zs2_$2?v$96T@$I<4@BZKpW-PiZ-9ieW7(SiH`)2+joASc&imZ7OpJ_3L4Z-~1%arY&urUlBa=2O|`6W6Sc1eb>|+%I;8YK!428+pSlzx%IolrhV{ZR{niCw{5a&uNnpOL=Q@Z_5vt1w6L$wpBh;djD-A$xURo7*KS<V7w6KJQ<>Z5SH%7g{0K87?*!o#YEJN5Ae}M-m=UUyUWlyoB;RN7$>A&R&o}^i0fYl+O=eC(VfP2!mF5ry*OL&Vea9Y3j3T+<+OXaso7HQcouv-AChz!f17%gpS29!1I(vWwA+pd1kPn2rq|*3MN@cCS2YE;AVm2ONe%Hs$1>fEU?sSTT_O~V2vD5#cSNv#kXFT2>-!(Vi1Y{r3{oENGlpZGnS3!Q<X~FUcSsknj$AiJW)6P!LVoAzFgAd^6U!hA}$W}E_i5T?X1+uVTq3wMR6~oW0tTM+;=p6>pCSn0Qu1*cvY?m1`Q#@B|K71Y`6JE{9gIPVO1}`7?VF67&`|o;gOE?r#)VH!QUeixWlqBMv8YmR`s3Fu7T<Y`kXlK^n2kB{awU;%|oq>W)$^f87HB3Q8_?rR=Vupm;ieL2bS7+EtI`-qMe`>NfxIl6GbDjRJ(Wx#y+AAyw(8y=?r%JSjBUP=K2U)M#qvdNSstVZvmql&U5E4wSXsbl65KXJ8DS4&;p;pJCNFF$|p4}7o=Iod6450<k**hSaR0Q>t_syP#rv<#ghzMkL(h1f`7L&=44u>rq!)=4cv@O!Y&FpEqPB(z4iJy2*FeFH(&=W(1KNpI0(Qp{?ZloiCY=iaWMv6FHD(<%F-q*g!b~N9XSe`Zq4M0(-tCbxkFvB9g9p^yii=2Gz)*i}u5>ioO@mn9fR#G@(y^q0b1DNcN+c1Y&J)Rf<fcnr<?XhhZ8uEf*4s*6}dLxSLd#X>1RdxzcvC8sSf_a3a@O-zlr^CH}d;w(Yv=eok=j4Z^ad%jzcZ*eek6sV-^@raSMO-l!+`|pguxj%p2b6iT1b;5j_ZT8ZBc|ZzA8JmNfxN=p?~Ie*$Y??;)8D93MJ1>Le3Vpzi-dUf7tA{VR+K^@0Jj^J;8L(Q;quRA2p)(1RJ+a9+TLRiNrFTA|LH%JH~>2UGytd(^Vil7M?q8c!>6z;{#);S$KAJmf>0bL-S@SprB8Ws=sr~CDSxTxbaJ8;fBM*Y-hC>amO9-(o6^}1hLt)u{e9j$x#?hmv5=eUlN_&-c%uaEAp!_NvzrehnkQGHj`fHL06C@DE_ri#y|9D)0$4*rz!6i)ZD}d#Xv@?=yE?{~_Pie2$+^Y#uf>xKLEP;Xd)xYNyIO0zD}Gw-1;hWo9T#<h#zLtEUWa`$lfi#&7B3kze3)Tuljv2>8x^i;ZOPCIClXMSvqb_Wsmih{!$P851-vf190|;l0fLmM;=MIVjlyuU7=$5N5ClOG#0cT69&&&*2xBNjGRzT&2q8p7L_`7+5ebqcNudMaca@f0s3H|_9_BO;S?jfC;|5XC5>8zKTkj89*XmpuhxR$z%2Y_x#%1a_;rO6ezTru;g(>c(<$m2+--S0g0Zn=S5m<-DKpRoJeT7S9&BoR5tK{lb(YSx3e2Z$U+~O(Ql0jH=iybnP$(<czW*V>US1g|9^qi)^s{wB9so{bhc$NMKCUTmiSqko`5f#sdkf}+dV>_<7rLKjp9l^;p9aRx7GR{pdd(Q`Hx4&(+z2VJmQ|hZ(uZ3stbLQmTp3~&m7a3;GI!9)G2Sw>HYB6p`mkZvFq{284leNC3v3Xc;+Slg{rnv2Y^I%me^;^~DP)J-9*W&B?DbY(%^x)>kL8QFO#Qgz%qyMR`o>S^S|Fie~m3kSPwyWM6f48rvFPt{9`x9+l;F2m}g)jzF&#!~;N&4-wgkU4iMj~S~n(o6_iqnhSv9@f2>s|R(pR1Z4p_Zxr@w2dGK7OxB7Hk?Q>Pbyal&4S*I<%qx(aG#;rX8?*Tc;NHx!$@%i?>(pFQ%t!gJYp5r-2>s8`{QkA$TQz+m0c&TZzFjm805ik_`}>Jq&|_`f(dEDZ*RJn&8&Y`eM?{O{_cUn}dg3&0bE9JF&e{q&M++$d~GrWy#~?f+LO`H;M;|<jVE2(Rq%qX#&VR9jVp4X~lrCH7b3;X8>egq>PBH2c|rrNE11U7f8O+yw|`))@&on<UJD&-5!RyO#4zRBs-l|IsSGao77K{^NI<}ov3fo=Oli?Dnw&llc78#gmbz%QQS^c1DA0mr>g|`fp10O;!sw3Ko$er)%$F^0?z4S?|&{b3HwHmmIUCvePqYDa*&jYzI20sdAB*-?WjnIh$J*=$p~5Kj6nEtca(1|c@}&l$aXqx?eMpT{rL4$q1^R)?%O?Br6A3zN3vh}M1h0VWtB<Iq@gT2H4t76CYTto>x!q@sN9J$$_LNaClS~+&lWP3?kmE^`YTN@*>y(gDVSm-4o%}Y5w>NY&O`(nQvNFu+UxXKlJRBsB~L1<P|Q1npn|ZlCW!lCrpiIGW(e0y*G~?`3fhwZ?O9K>C+5aOEHLzc8ilsiM6da@)x=(;v+hPy9zKr5rjmYC{IC!<i)cc2-sh#qn`|=dC0wuFZ^ryB-H?+VI0EM~Y27856_b}LzzV6z1PQvWuwy?DfaErcfE?k0wFt80mz5Fiy85A$!W(xa(!wW@Hm?!R<SFv@^5};dF!Rzt-#nl@pDDXtStwSIldLArFO!%D?RF1^SO8@~D83OYNCWg#xI_0~O+}F`!~@iExa^;+oN|aYdm!W~bk_XxklkawYDA<a-T401)JWNbWi2v450<g=VaL>F$y+N6XR;LBJd_p8x9!-%_O2>s7#Yal;P9$Kg=mEX=6KIL@iv%B<=E>n5yCGXYY<ejKds9ons_)@ey9a{A%Th*%_EKYxy;iLWq=o2<<Ir^Zm}l>Y(6p*Gz+h4QsVW+k(G>iVUU}!5>Bk^$X4`L8h)b#X*K6s>k?{CBq3L0n&aFx*P6|v9i>`!!Sw{&k?mWMVTzD1oPz*y_h%$b&<D<e3Vis_l8dho&0OBgKT7~0wfRi^u44S73(m^*<3k~ExEv7I;GRYcC>0cbZ1AUI(waPMY(XD?(}tr&%E3(EnFw(;0G`JG00hIHjb}mVLW!G*v->J1VGQ~esQY3NPE$QmK*SBG>8k1HXsiGaXG6yfcm>wwo<|X$3=T_v79bfc&V0E4xfuSSN$(#NUh={(lR=N5kri|vUj~b*eG|dt7(Y%OBynjUSLS=-ZmqNSTD<J?s}9@2I447l@2DcjevQfN>`1+G#8|Q99>N*G&e<!Ryl$wwY<>(sIqX*UWjW;ofmm{+olkK6eZP*BRc-Kg=*V1P?1zf(46Ct|dL0A$#7)GRTVkv{;m7Xk`0x}W2!kLazaf$vweghxGNg9Hp9R>)XnYO4Z-kgmO!DD%41N{-#8MFlg)<;bKKQgo3<IZNQ`9iP=Ea=@<3$EL7`<miI7;k`n9nXRP!T5CQ$N}HFp{%t7i42Eukv9L($X-{wGU1oL^8S*baZ(D<|>6D@YXhn#R^+|i~64@3(M6%o#zIKM6Omk6yg@}3@k0e3x5EA0CoU>5_!V4Rrm!mRm$Mp6pUh>=Xq+16V5@+TIR7+W6u<|mobruRO|}U5-m~XrB+K?jw$M6nxZJGymUzv(=bH6>Qd?@)Jv!`FxC@B!%$mULXoO8y=0a2t@p+jTc@HJhPr^!NY%OQW|+OL>K*rtqyD5u1}f%TK-hu|gb=s;ZE?T1_ie+&Z78{Yo%dnS_^S6_f6QW-2!#P+&4%fsND_KA#ZbdC8||To9x|=#Z^n0YWDXZaO@~^<A``y;<3oEqu<YS@yw`N&(6DSv(OU?hpN^X{p-;@|bTOGo3>$1~!DOA$a>+QOg-lqO3z?qY3DJ{tv`O>V0^P;_`}f}0R`cf<Z)@+X0W8jXrV7k_N|UzJhL0<({De*N2l(DC<M^z*0@tI_-uC*<P@JEBejCP~XV2_y_=2~~VD|7o;J@Q=2Y%jj4;~!Cs9XL6cmLk+H|{6Zx$iLylDiMv?_Qg}p0oGfId`usTQ3KeF&J4YCjtL$;KldB599lPUF6M|1z?m`Ns+Pjnq3R`RlI@tH~)U?I?vla>sIfK2H(1W_R4mw{30oYb(QWtQC)RF&mhkJy&Gr@w<IetUK#{#nHhNPJ`cTYGn_5=)s6GGI?CM!8ZZOLk@VjF%6etHYno<-D5wJ~i$;=y8tD@;5F8*9$3qfnBpS((?BE+iQ38T+5D`N<4n=s3Fan7oA|)asB9bIYh654-Vw%{vN%v4oKitEW|7d8p=Bz&%{s90~MC|Vn_SJDHm!rQL2}Q!XdFxc9mcPdux^{C4J<@p+6>+ehBI=H@-oA(Q>m>lOi!O_f2dM#SLg+%CU>f!<s2m|xc`SEEB~w4@&hoH0l6?4CKru74g>*UKC?TVpE7#SzN>`+rZW13e?X6yuQ>$oE#))WM89bB&f)$hledmI(hJa~bPikKAsjNljrD4x$Lb<bPlZc%Sm(yf2JzJQMRvj7s_3|}`U+)8oZU-p*-e5*8$L{|kzGnJ9#yid}NhXbGPA7mNUZ}zOdGIUgY_M!OZf`IMFM=XNcQ&HJ`9(yOVhWM{dv#--Rm56NXDz(FT9T)oNsb|CqVzx@^x5KJZ1T--2?+78p?JQmz2Mj-i&{jNZ7qrxDWVc!YCNAW$R4beG`7a)!K>T6#8f^Qq+FP#Y72=-l59M=#a+1+7-#x>cyW2b*B$JYV}KP=QHr!+Kh0&{B}&4@!3s|td$8;l&Xr%SRv<Oj2Te$Y5|7$`0Lmvl0#yYTZFF0=8ZOcF7Az;JzB_;xZoP#r>q>SN6Fyb#G}g(?szP+hjb^*wkU-!bI8#-n66gkTy%li}ya3YgnoT0s?T~H<pQTzkfUr2JLhTdG49Nd?Vq(qw(@U_scR544<2K={QL#Bo$~tIZG2ly6Oa0O>M%ulqN|d@>jVXzG+6;%vw>ZMA&n~4mj@$(a-qP;Z%=3e(8*4}2SxbF*1wkz6w2O<L-g)6a*Zh^aL<&P02*J>vcdu$x0>ea(|I{+J1i|k_jJxVEc$-9lKPq9KM&=1ibq=A@7(q4(?iZ^Vl0aUNWX_VL{0c!Aia^;>vfM%aP(-0fAfeo>GuvR@PV4sBGVpP&RCNo4d7T|QOB)oqCYz)x)j_s8Fue-n)$5GochB;=L<Hen4fZj|<ZqcsaRpi*bqov8QA-fbDmy$4$x<~vTuOzSS|RIBr(FgZwupF;7k%4=G{v}QiTcaw+>eTBkCeTydjLL_mjxNU(2N0#9P%C4V{W-+E{Fq7Ic9KzG`Tlc>^nygRew+&u?f}~VG|ju%me=uL$fASI}*Jso{hmPB#UM$Mriq@f)$ZIlypR+&Cuw@Y}`syalscn-8ewx_P=+bi;_7K8wg`M5iLs~1ePvO*^U!MA}fh)8x1E@|KWBkU{u|CKp#_QssOohd`=iVOTYsJi{>7%%a<gKKEYCvFD5c6rs&l?#K?93XAW(`ZrIVhs59e@{M~Cg<MVHk80xs%jS@Y+sTbK8`pp<X$bN^$%MJ*Vuza-bA*7>fj9m+epbkD&RpaxnA#PsnPl1(`=G)Lx<Z9rv?td%rI2y$LKnzhJb3crzx*v=3e%$!-_ygg=20jd0KZdJ<^#ej9+B)A*B#%uHif%=0U<9gD)*G5~W^|TC5{naf8o6ojD2eCvw2eT<ntY1TPn58*r{(a(Az-a;dIZYgHW;g0bSqSjZaMvstIJL@ce+E&cueVwn}>T?pEW;!QaYX?8TUk15Y7XCK!Fv7Vd$YVRNsLURC=x4B1Y!P$sl1nf)cEZ@N+9BXpKjIcH?C1xOi5onk4()h#fg;^uj<WDNvj$P`?+(Q!{~D{V!#~;92IEhRR9fx!v)#D3VVa9Md2r(d)ZCFgtg~!7pR$n=PP_RvHVXgat|~Wrxag3COLan&|CH8<C()%HeXsNeeNvzt}ukm)9=GQET<gIWb!J^soqQig=u<kwwz|5ZUi)BI|`%8*!y#mi!T)&=E%)YP)D9ri_p0q@|zN75PAg^rW=|ASz~FF-DF+uy7V0WlBjEKSaDR?&gPTPL1!V9d*AiDVtj;_2$<!2^roik*@M^|MVy*InWz23Z=NTfO92|K9+BC&O7Sq-815~Nl7m=5N+%KZf4#JB^#`c_#6fWye?0~WJQbjpVB+EunHaI+}(vLCf?n$dDT4zCZ;|ce-DT-R$I;e{^;x613B-PW%qcqd|Y}&_6mA4nZPn;{_N0ehJyHcEpehCJXuz)=ZOO<|4w>6q}JI3WSZOh#RgGGa}GP2!D%#mnTWO%u;j0iz4J!v5*NLsXHXqfS~<mNLx~XCBNT#aoMeW#nl)(Wa1lv0I5tBwzM->-C>`o|T$}!#+MdMY&BPKn8?SL2Xx-cNv^m7MHHpkYUXt!_Bu>#(w9BaNib<@LB>j>ltf+~~MeeJFVx^@Dx%|IE`!@EWn8%-<Jjj?*BK89aPz7#WL&qkw%<~>)L?BNr!O$PMffp)+r)+prS1lPC3rh*Aj|GW*^*w@Kp9pa}-Z!Wlxak|0l&)aYW*jz$kIDy-a~+Eel!yD*MF>GxdM62wl}Al3XNK`CRUZMhNKEh`9qep76or|d{h9#7hhRhT(vEBLd))7$zYYrU3x0TB$~F(VHgoY<qDJn<$eTPHVoOuCDgWw6tG+SQ46$fWPY{&a1S|H^KSwomG#yyTDSzFZX87hpD5B7VWHsZx&e%#LiQg9!iO2NAN?S!)2;VD2;1F9a;L%1$cfhq5;zoVpTC?JM3%gt;=`Y&OPG%olpBNSFGi6FD&tB>HThn<mCKk>Up<s~|niu4ygiO;rAF8pQ`YZMLJPJpGL0KSq^f<P|eAE@*pJI}fCa@9K>YfsGu&jMds2D#Aak`!a+DNHuy*u17M{yTyPm5f;ouW$X%?gQ5xemHWge*lyCbNTVEo*)6ab0L+PYSJ$N~OU?pdAn>$>1!mtN{ygfw(ihP+AsRE^gR=il8sde*gR2*<<eG2L3m7<JCoTN>tj6q^ObPP+%&_AC#X{rbzPEjs8fo+mS4DFs`l<kZqrm5QKJDo`CCR`w#bN!M-3uY8M^Q;au#H&<zD6$WoPH3GTctomzjwxixPiZkYuo<WSgMc)LEE>lYPw7!X)!Dzim_@LN06>JUK<mY9d7huA)(=>t2zFT4mR2*Aju{MUlQ5D}JmD$?r=l>mg@EwCxu?%QL^N#vfS!H-`!RwgFT5Vfej>ea!2k@bq%RG)!42TEpd`l9BCqS@n?V`U4ICr1VjO{HiSP<W>4IrF2~+mp4fY$HQ^g^>(_oB$&UgJ~o4@2q<_D0wmceljOF;Z~OC*U%jw%b|DB?#{6xHPTOodJLmYjQ2QWJd$nB-etV}B4-bziPZl2TtgQal9J9p;W!?;S6RFfVWU}8mI$fl6m-Z1qqb5mjeCG(bL8;ZrLUs%j(qlzP$RiYQh1q#bno%t{E%IaaG`8*ucHSsXii1`(Iq`?DgQaGlBO?9nRYs)4l?NVamqCFyM%~8PSIrO&ty(_8d2_ZV6*{!N*4*vmM#ewN&Fo2_;Dy;uvc?<*gSPS%}+xseC^JKuk+CGWcOH24e%fr&xvAuV$fQf9U%zU5>IkL&}3w%%AIK8I!&ZKiL6lf(4-%L8%!<KR%fd<lZ|S6b4BFuoiT@^U1W%lr7C@=gH#udjWaCitafAsfj2+;DrrC8l|59AAb0<-s11!7(}gH=+NRnQ(e=<E4M%B+%?m=yFqZ}5FMl-G=%d6@+n)J4!S?N;?;x7l!4`fpgUbLE6~?j=Xe`Jm@|Nc}+m#WqApZr`<Kh6wgz<Uo{%ei{QxEBy+Er0jID>s{{omjohJmOhn=yB*akFUEili=t1eqV<CkAl$;n`Ab%OsB9AC7vq_D1}LPjtfyopx(OmsCc@X(N(b#{@$88U8S|sxahwp_b9iNAOKKa40<vWqZKw3-3%XL;txVhti*~@O<XK(TJVRaG1(9MIUcPK_<2W1kb84V9gQr-Lzc#8A!tcyfT)*z6r-Ll<zu*m1a5qnP)ooEjcoV2SD5wAA_%EHT|d-8Zhjs+sKD+=vxk;=4_6?lD6VIib!7hf_p1fBYx$4(FC0`9^sb=h$>+jTF6OBgtN?>GM?kpPnZyZ&}p9BsczT<6WGW0T?wxYwNEo0Iu+3b7&_8Kd0&2btLHq0VcOClDg3i07Uv)@ze_CW=Q;7bFpqbHT8H{nye7OhxRGAMs1t>IZMH#GU<g{?4ceJ|wojrzek;hJs&q~w;9CkD?S-eWW(I(x-*z#0;%8$BnmLq)$;|=xC%X6tK2Bk|k<Bkv#+1A7#G)Maw~E77^wI}VjbXT7UwGz5As2GH2V!;r`qD#Q|M~?57D@PGJ=zC+crdmhP>^&o`m#JW;zsi<LnUZcO29Hxsg&#+2W5xz!F>s2oVW--{6owZL>JXdM_v3zqf9<<@Sn`t{NIDR42yzaMp)B~CnKEE0ZO>o9xu?UZgRu)V6)OMe2}7hy+B<vbO=PHNS~ZJW}y`k5s}(si6msL#sjYKV({V#0tEuU0kHugYFA5I!$G;s##s&m!$IRhh_(K{G*s84k#wQr%*kf@=1*sy3YRq|LO47m%w+q^brtnlT3ll8&&uOrwQz{g2nPs#*!%|v1-za$V`K=2SP&Hs+@SF!YEvMO3h>fqYVyuS4Tiq#)g$_QzmHX5yXflLsHqUi{=LF=a<W4X*?fu?6zsfEA2Bhpl`6WGo;;CCv-n)CK-#LKg93?&2y9ej&VC_OwNnDwV#Hz;8<|SxCMhv2XuDKuR0yR~9=6GD){l>k_OXG1aT~Y5xhAc1T0=>GsN3p9D$+OO3Ri><G&1sNX(&uMI7$$-1G$ZwYI6>P_n%dmAtaY96bT0pCKeS{=u4Bqp{Ya?vLmWo({afZG@=+N=QtHWsM;35Sr+X9ebTcK(&o)8%)D&yK9&9|=f-7pWelOnNx(4CG^avDfhqygS#VPN#n=*HFs(@#%!6r|kcQ;I#RZV2?TS=}144-|q5`C8jiSOOMIjcbQC0yD)P=Jmr<rW42E0)1;x3Sc2oW%#3Px0EhjAYb7D;O;CK6Oe6DeY#FjO<~VDLaN;f_KrXr};$2@plcWPpcVs%=toC2KVkw{A6+aBvPR2^lo-z`;sKnIzB>>NE#vE6BN({+pYACF&N-F%ptyX%AA9CUSzog9!$hOa)~~QkmDEDx#nn5zA;AcPTC|Dqez+(4-BYsTNhLf;^Yu;_#uYKAVkq^ofLt?aow}w>31n*(O^>Otx^jj~6pzZ+UlKaw<E<wNkeiwa*hW_V~^Wn_qpAJvDnNuU2)ASSM5Xo6MOAv&8oL<1=TPsF>}FJ(XiOULHm)TPqc!Iu&U=*q=racav*`tLxcnlBso9>of_s(c~No%!7*5ZAMKc(UCYbMOv2<LK@C}>y{WCyd!rus&+Gdh;UGfK{FRyKUa6MI$KRnjQ6NYnPT6GjjDe7`>4-$SNFp7u8db31ZMgl-HooSP}TM0Cu=JFbI<VaF&wZK!>!e2#n!IyGbu0r|6{gT;}Tk?v!7(CQu67_@8-2CbJL$$0p+DC+>oJfQD((;e|7CDoO97kR$;MGTmu@<e=CUnM@8C=V3xScmi8umR$TTh$H;MH@G+o)hc3sbHjaL#m{NBgEA(ioT*eqVT)HYZ+sa^!tkP8FhMU+GN4*a@DH-?Onry_2BgYmuWMpEj4iPi0_G@ZXkY;*Tk<*lTv@5v^6+A3>ECEK&<627$DFnn($8i*b2`%J68iI6T>r`t>T1x?qf^i)k7YxTnB_q04kN^=TEnO~6(k(buN@@?NOKvV(g;rODiJgfnDYDMz1?^($jrsh3{;IEbSC=o%{Ka>FwtxPvbTM7iQ+Dz(rVKHfF$9A-Q?}G<g@aPimCBwEn1~YHjPYY9RrRf+L)B*Z&)mM5j3IKbWZIv~>;2i;%gvmbVs&BUKK>H7LioDfXKmko|M$#RWbC@~Q(y6$6R&)b<K*=1i96fnj!7LAM)*hhu2AsuWBW4C&fLB)W;BpJYkkJ;54)W0O2p+}nR-3rE^Gdo63NslL>1GSGK44~*6LB{n93A$qHrLF*mc6?a(j8{=?WA?H2bb*sg263OPg22nwr%_nEzVLnJ!!kvQ#K2sW0<+xtYFqw=%_Nn`~D*-Q7{U*+S)hWy+kTW-^UO8S&ZTBd@g0))#$wpEFalGjCm`2V}uE<@52Oz5ULVb^FRq+*QfR+mPWvy6b6OiMZI%*SD9B{E2GY0*y>F0y0+a$O;FjaKB5-pkTdrp;E?`iZNYTMcS#HWdQReF3jT%8GimCm=H@cs$IHrRRi@i5&ta#w;)6i&H}~)g~e$WEKvozU^IIz&{~?y@YS;s@K#gFfbxkNWdwqtC4wUoMjFgS$TSovb1S1lCRkWlIJy3cQRUyN>PGc>%#7Fl*TVt>lKh;x;-$3rR;8*;tMU`Ik)yf9z~LN)i~56z104jk0#*UxS|TIj9B{9Zt=7|gL=;&h&BD;Ek|Sx7^RPewdAgk0v4>EiT*kBKJcdI*DwJ->$Y_~k_S)!FDnc9(O6NJ4coAddA<3xTKS2PX-NbyL&IfWtWlzQx(HDRPKqLW387M79145Eh7n`j)5SEGwhhf5L8rlF&;6!MGx<GKzni7yUv0&n1fd&~$M2G`TtSB`>sdGRo&!;PTEKllLnkY(8CK$0;v=uU3izOjmH%WU{t*Sv6CU?OvTu7-~LUezjiITdYE;I<G?*vRGNPv${Niv*RoamK}!L7`8t2sb(gR~E#0>pv$);e12K;3i|5*O9RJ`qy;vwEQPIL^~B9uA&#540*RIvTO8#{`MuKoKSLV&OoSNxN9Mo3v)qCKZ|l{iW!FNsJmnfS$CgWjHvRW!)tx2byfFcqp;~N*9f~a4s?wz-aJvG)VeH&p8wewyTMs3!!wmDCi|fdNOhzW<_T;DIhet050i*tpfpuyaotyg9762NKR?e$f>B<cu3FA)!b|qbwCvmRPhLuou~wsnqtQR0P|1)92^o&BocW<B*;OO>j89v%F@b><ir3i8j>L)1dTKZAW#561_mQQKmaX#H3|4g8y9D)phhP!Uv&k^-axQw6D?gDU`FPnx8(8Xg(z_yskKWluuG--pPBO_rLWNNqx*8B@fru-ZiCW7?wz&&;h31U<<Vle*>}XKUlGzsM$BbGqU=!Rxv+}Gin0#P@-}R8{eo-9!Ma|TWf3z@8^67Q!j$AY*SWFhACbbeDc%-bih0VHfAeZC&ysC)9__o&EEuF;dE{uytF|4xn|>EXTARmZy8sY6xD*yvqM^pt6mpZ$3OH5dz&`r^hr=0H^4fvmt-Gfap|C)}o9uQ5LjiEJ>Qt3U+uGtdbSqW`?o27Mmy_*ltS)&Lo9$bU2TuEeAMC3uG_~@gOS?_&dGZQvLP$oi;L&th9Gp)WFm}M`+}VJ+^uI>-eIl{_a+WNDc=88woDrLSYRjjI3eXJLJRn{Ka<Js-Z+8HE4&YpE75x$&BgxQlDOhk#O)=)d%ZJZHrP~%4L6sC3vJ0Q(NG4Lwb)s*g%g5!z6NKuB#dIbb#s@jkK{MQ<Dr3_W&xVjlM6YP?GTQtSl7s~eFk9U30&+W@+<X9Uy|ez+2zs(Pe_JTb<C3m<iQ~q^!`Ra)AgR8*iXG0hyP7;KF~)AkI;{AYSmG)-i_$773taoIsTF<=H!eej-SIagS}v!>)0Bl~C!c-8^AY}a?W(q5gw1n&66vaKty=7z(l^P9xLOQa*?<a;_rR?*z~!i~Jle>8frdzjo{HP>*WijAYoD0V;RRJlw5lOw^nA$M$5=N)W1&%NO-Y<S!k*!J1?3P}Ejy~~RKalBl`=CE0ubZ}Nr}J%;53cN7jS<?qyH!J62WPWEUddT=t}H+yj+K^{@0jtA*eZe(Czam{x85gD7F1vJx#bYCDdqhPTg&tgR@``?Ij6S;6dyj=~)$=yoPh;ii;>E{GJt58ZIJ=1_Z!GcnvP=TSQ790%X>qwzL5^@9SIEQEIwe8bf!5heveZo<nSr^jOQhdz%SKr_a=djM1D3(a)USzB{bDkW$u?S!?0*RPoe#bW3jtdnK3B1t|jXTuDMjk!UsdV#45U^#j|PE4UHKXAeUaE@!!Tq%u?vsf#eNe`3);x2OG+rlZsR5)10r6sVUa^q&K%)zyH7gecWMr^kyaz1_AHd7(9nCIaAAndd?B!$u4-t}-KHJyo+A=o0D`!!&F!oinXa9a0Irwa|}*$MR}}A)$sKY71}}fZ&W(A#V{D%^%dOh!gKWn0fLcAhtoKx)#69RM)<b8G+S+N#KA_g(9+_7B2g<qAlNkR4*ckvRa&Sez5BGCM|a>c#pCNc*WXe!hNsBn3DL_)fKHBijt0eOtwWXv2k9S=@py>S02O*ryK=|=33`*+vgi$w`Sj31`Mo%kQCTh+GUa5cxa2NWLASncQ+&~9|nuZ9IzE{JeocOBG?2j1DFzdVibAM4fu!?a!qZ)gyaL?GSnrP9b0o|jr@xuG)UPT<U@|_D4K1<244(=5t3a`IiD;OUZEgI+qi+7B#!Rz@7stTzq!0RT{loq2vM>Xb;_~vR@hmgU*>j`-ig<V?Ufh(d{oX}I>vA%+oT`=Lxwme)Cfa@q}xe=cK$~1e}p_gt-qz|$__wf*2rWfIb~(}!gTcTS+$k`4g2FG-T$QnF+VGwhMbKBf()|T_T#d)XQ3lX(UKN|CKPquNOp$1ffR7_Ss>&|sF9z7?Wo#~g6BhItnW6EE_S-PjZ{bIUE~T0MQMXlVv!txsq10?t}J&Rf33V^9RVH|Zd7AH{BHJ#%W_7ORL|-!-Am*Frx<L@55=RVvbJ0ylh4ut5)-{vTDYdUZasz_mLlVoh|t5(<r~v>6Wu1Vgg}iVKs^+StvM0j@ouFWPVe1B=E12p`#eHaMh{^5)I5^wUEiXxMn<Dy2&4=3EI)P|s5oHLk);LI-SdpJO*hawB}`n;Qp%ODKoRRpGDW`X|0cVqcMSM{X;a{1<=)T(B`N}3Y1X8DEA?QVYF@$w{-;xapUY+qP5&HOT~;{J@58&RJ^($F=<z=}Hs4rW-`$?dj@Ry}f}!O?O(;%prTG7QN*d7Z@v`ZZg2bk+3*sK|AiEO+930F^6Dkb?sO}5TYLA}EKG0og4Ty=;J83fj7WeZdWbCOw^*;M(eI4l_oc$IZ`Ru23(rCvf#GpQ7T`{U&73S?VEq6$8M_IQtv!Dp%asUdBV>B`v)<ah+3rkeKogoIH{jV~j-Yz#G${$)|*vEKrM~<0nbU(<)6q5A6t`z?nW$Rcrii3^v5h;1t*u_1Pkm~6ZG4bUf!k;o!ZLwz25vectHa^{($swcw41vQrm`s0n)=$|IREL>k4cQ-2o|*>Oh?s@xNmx%oF(H<)eL;`-IW!4nTDtd4*AZSp?7^;wuj^D^S`f%g-t#~2#dDMLWu&qXw5j$OP8|OGBlO1pt~~-Ex;WPCNA#CRHc&e#`9p^w3fc+!s$yIGJ=)p%D-?xO<x=rfeA&CLO^Ejw6yCPWgQb&5uXHYmO$6X%lEuVz%M&41M<cOn?6C2nSK2yO=NfwPD!>f8R@ESNltPb{JS<pp?fxo9DB4K}_d?j?Yaku3>V<ln>z4=5UE!IWJD!=hy~=IcW~h}rQQNV4K!*&Pze(u;BB<hx;rt{wBqR~q#S<Y}#7jl2Vbv7}9d>Kd!EHfAzWMqH5qtSiN~@tmQId-6N=>c7#D#QN!y@W?8R)?A4aqk<I7?`c04OkRgr1&JJOF%b<^Dyp;r?r6p`3ZB-EJ9C42MT88mG-A;>)_tvG|X_)6aVM{bz&N?G|%y5WqX=gKYFUV$w)79y_xlZA%NwYEN@}YD(tdIiJ%{CZ1%(@F-v5ddJ0IWKroTUloyxqFCA$wt>30YxJn{W$yMN9K+w3&fH8QfdI8mE=>gi4w_uZ1MHj8i(b>7;i@R(QH~{?9l~QGU^X3~JXzgwgE!n<=hA$N{yW($k-ac#Q(*EiO7WW$;xwd)U@f#oez|C;cqcDhrIqll<{4aBCRFh3LD2gjS51ZPXNhZ~)Z<vCWjUbHb1%(w+8Rb#FXpZ?NC_<*YeX72xwnj?99^SU&Ekz4;UFW0+5Lnj{%yJ!EHe3mwDOzAl1Du``X%o#zKOkU2>PLvQH0Kx83}ok#&~3e3qVNRRBd5PT$@EuD3()Mbcdxwn0Zn}IK`+ZfnS9|=@!nl5IZog`OE<SP-7-Ne29oexvKntAurS_Zlo(JeF_0Gzwv^iOd&mi>n;5AsBPUVE#3_(q%21RK2Uj{ASpa)9wfriU1d%l9eKd8F4EMjrxgo)JmVDJ(1^Hz6`lzPht{Yo@44XjS&Jn=uvb^KAT$Z^U&@)+<=0QEn+lC(zsJWv+gv}dl5c|<wcU-8ba`yrLq?+Zv|?$(Wz)Xup$fyS5PJt4zzf!4fRpdk{}E3RxZ{6}C?!|_dd|m6Z2P54L`qASwg99TY?c#wMBFVnCC*PFOA~9Rp8Fi!>8xU_;d2LcI6K_DL-Nf-ow&A}vDONFSrd*yxQJ8_hH~IXgN#TI{K6loHb?`Z$CS@oIg$`0>K(g9TdE2)b4vm%_BGE;a}YPt0ES03zt8joYeXj^+s>T1`T7dcF7AXAL53GEeDQl1G>n~z!GARc$`u}hZqB&p<QWDi)x1-6$$`>bF;y@K8$G8X3fV%Yt&&wsqV#shtYb|DZf}zG=q{zo()v^X?nsS{l<hUu5PrXmMrNVMZ(*&N-O~VL&(%#pGx&D8uX95ziA=P?=;CjJSFzV*(`uWcPdV97(V-mFT07{T&JGUMzEL!s{{-gy=JYc5$oV^mJpY}-;J5R*E9e^a!eRja7)}-7eOkSVV(2G4C$IWuc;b26kJ4KF&e$Q3Os~{OGQAKR;s6%Rqxzzaq7Ojr!k{P24&bdNnXmzbwf@n!x$J}9i(_OCyanm1yN6EO4OhTOYOTo#0^|e)XUCVK>fI055&Nlb=oS5t0u=8P^CaPM;f0;B!QBD+s#^D3R0wXZj}D}64m%aFb$jSj^7+UZ1^W#Gl_VAW7X4QVG*L&_(-Xr8khGX6i_+h`PA4mQv`j3xuJOCnlO5b|c(VtMI@~+P4nRAP9<Zl&Mk9t@^9Houu0bx;-?M~G0btYs2oi3w#tI?1C2N=R;_d$OsSDGf{9`{mY;oBI>ii8mOBQnY1|%6ei37tqu%rtsvZIdx>;o-S=-CN|fe*+ZNB%0yw(Di~qC@N-1@{!nlXSh-B%^DeENR2fTVD2a1vv(FEQR$?)FltqP!v8Bd$2$6-g_rI+{`9m1%vx~4XTNHsWN4CfIoD+WI~KycG45y+WO}0#YXa8U_l&ojPZtzuy08=U@xg^97>$0YfQ}_yDl=M{ZDb7v7Ey<d-p}F8i}ie?m!+!0uF<_)c~k-@Vlf}l84vd9SBF+p#`3uqy__ofCKCi3&hGtof&p%NSvw2PH2(<Ac))gRqalshmPb998Sljg2lexFtl6hVfo7-;ldOwnNBQDwo^o-DgWJGUEnjB&rb{VqcOVYv-O=U;kKsQD;`q3P?0(Xh+qa6e!gR3?F?MYPf_0WD{_E8?Wg#z{h~c-@Nk`+&_@SsOzLWLJrmy&TsVj#Cp_BWq!AlMnX#3vS~Ac-iI5&W^GeDHg~9&Jzxeqtk)8Z2J*vWSb4uyC4~W5q3<aPViLTN-Tr799NGrj4Jtt!i=9HC*fwUmQ%9IFbnh9UE*2rHYM-A9?g|iKvZj24%mZ#a+x>aDp-lvip#Trj`Cz;rFsQ$5dp|E<qnSD`!#iXC8XDP8d8P)0S*X+LPtIXx3ukFdU;tpcopRalpCgm7ePTHCyK)Yb`RqaId^tdc7o3JUapPNt7dIu){tI{M5FEtHCoR6|)`ow;CTY_f?vMQixw6E{BAd0>OS}XDtc0YQUgtd|f9;GTIJlm+H7`e%fXD3LfGez5hjc_^CRT{D@TEx57EYB+6xx!(_nyT0~{4;?RyzBulnlSGZT?gl4f!Uy<N3M@vc2^Z2MiD5~C}tTZnZBe7zhK-zlq)2mhZV0XH9T#N_O4V<oJN9&jppJ$%1V5w1j8|fWpCL&LNi5uLsJM7!Vz*scWkJU?mC~%u<x<nGeis+=>@J|`5=37DsbsYwezx4Uyl#TlQ;HIL_7B}bdF@ezoLFiZ-~_M@DLT(j-RngKgkj6D^&Bg3?26_J^b1c4xmsO000wwO3$C~81M(_RrM!swiTUjF+|C4vyC|GlP~oPLEVLh-&u3B>5`&UL$SgSpAQgj>2YeM(rx{a`1Jx#N@}9qX$3n79nV${w(k?sQi9SDUiRk?sr|>!0mcyLeHxy^33plU{E|9PzSVF~Qau$!(O;pXsk|AbI`2Y*sX{mZqw<Og*n*6wrlN;tDT~IQgj8%#kHe4V_2B4{M0d&XaU8+ZdWGecIb)abXwy-Fjl%4RluTTFqR)iS5Cn=#ixXu7qmaomvRhcyCzvJ8i%B7`<*b++lATPbTGrWxO1M-}L|;X8Ma*(IVXFc>9`rER3<~rGqp-C=_&%a|K^Ck(5Ud!>Gb<L7pfrTZa{q$?4%zDe#nz8|Yg=R}L!^X2I;-9^vqEgsslnZ@{MCb8j9`GnHcf%Yrca9uis_rF%?H(;kkdyXHxy~tj?if<iyxZnz%>iJ_ujZhXw3!EG+bV48IdY35Zn+ysACqFWA+GX60MTnJD1A*%E(IDLe9JSd&%nGP8OYGq(wY$)u;7s9?MF%j>JZa)XGA$qccM}2azj#0U*Ext3iL796#+L{~~Mxlb9W!VTtGf7?KKfR~J5s!nF#sPhjBRQO0Ig2QEtARFcn%B2cMf3(xFn$S(UT_&X{CvS?+@4)#km29$XP19^;Skzd@hUZ;|n&R?Z0^xhhmsA)o}jeYvu*SMH6YB795aL|2HTp8ofBiKp`|K#!bKGbu=czX+P<!piUHm-Dtb^gX9l(~;~NX{<^<;+hT4!MCr6@Jj6!Q$IzK=)D$55wk(^V=kUaEFotM-61sfp&%ep|oxDd$RP#dx4~Wu20gZ>4&#PFU4rsntGA#&LJ7CF2VhE%m-U#MG>(A#3c`3(l>S#|GRYXAjjaK>*zkYZ2futTxUxSwz)#t($yGFyYC<Jj-f*8<sVZ>3}%Qa+~<FdPP7Sf=dXlwIN<6o7ASo^sGze&Tif2oO%oPb(wbpfzz4_n8o06Kcl=yzFr=^I<~x+rQy!IAUV%|qZ?4(Ad1z7+=$7dMbO6#-_@3bU?1YImZJ>9;N(L8wZcC_KEW<*eFAH)03t#6iR)cHD4L3XkP@AzCPkVs6aEp8byz>AqM<!yHZ>w>|gc<QhQ4&Gn5Tg!mCw_{|d8cgrUaY#i;mKa+i3fkYJc?}}u}{Fg<uS;)RHRKlAz7MUVV$5{SNm^2B%HxKVzHpJcyglW2|4$S&`cC?Boh-n-|ni=G*)Dpw~9MDM<W~y4utLe3+caG?XdwdDI@V{WY4Zl4r>Gfj?q_=Lo}ujVD%MF)yOWJQk8Y;Cq5|LUMUynP=J}kWMRt}8!TZ*UwA%VqPQQ7w}>b(lJ2zV^#{3V;WPKwtk0Fqo*tvBT<V|gE!-(70xl4mD&D^)5z+ebwLPyc+RL0INaGMkGB7fB=BIGNJRTk=+9{MhoUCkW>7oAc2Et*@iC|<C^&1JNM*-1;o((~!x+f_q2;$qXpXg)c9QGAo0{6(R<W2<?R4b4gjxGE$S$2U=RucxD()lvS*|l$zB^Q}n7PYzdP-9545N+21i1s3%%eG&=T7AQOSX&=YKbJJ8ZH2hs`cu5iSJ2v4zTM3PHa|2CO7<K3-^W_cv4%C)j;>);$_la6S#dF-FM8KpC`gR3ozl@q{YTZj>Vv9PKLxv0N5^!e%FZZz4xRkenL$7|o9d0Ho;bRFsPdOEdra3<@U0up2NHm}-Wb_5R#qZTLo=DeYSoPt3&|=mYZ=Iq0G`>dfwhOQWI$m?L(;!<tLD7%ZvE0|qYKwLZ6nQ}xGuTe%F;jQB2rjFo}|p~ixTg>daQNovg%drqFS-cTjO-64SPH43F)*e3OxRj#BO_r0KqMWOJ};+EiV)VPK*#3cb{c0UxaenNd&1ghOAKJ@wx%WG^hXr;#qS+Or2mjziJ(%-681(F7(}x4R2L2!Qxu-x$-|dJI?nM;JD69@}vN-+5*(Tr1cAdlzj-(^1~@?CG1cu@2!1Hmu_hOXLhGHiK@;1NtO<0AL|{2Q#3?{eY~+i*p<g4_er&^r&_HT7F(+|&r%)=zLJxlK>BKBtet~Bg|B-n=t&)kql9)HBiY3<h(fI)Gu>B=^Q#%ZoTQV5>Y$RjGCe>Phj1_<{#x-&7R!QQ)YqX8Pw}@E^FN8$HehE643b$n2k~->?#kz|`_ES1RFddWXx-@~%RU0T$04c@+D62GaWo(qFGFU;-+f5XRk5=C98pm%s(&s71ykLr>ZOLR!c=9>kr6D0NCCeD7PE{WVN!kycrKA^ERTbrGTSzP<*XnUtlZ(NPx{3t8m9ThKzI=$MW-MuX;+1n<GirSMB&*(r|?<|<i;@!MEUFwJ)1e51p0c0?iFaU7VKrS^ZMEryV}S1RE!tz$-R(UETv=MPs7UeGA#|%<cQ@yz=y>kS1!>A)@BiqMJ;M$vQgNB2KdWrJHV-{JYn&-HOTGc3X#Gfb_{uIe>+o_<05qW`%&jbKu>Mh<(b+Mth(E#AT#D~#Vopa!t2Z;X);}&s8%LCm1=F+k)%^~yzpaPoo9e~vrY-J#ZSd4&r<b|*<_Sn^AbqkP^bei>K2iL?ehf)%vz40jp^6lrpRznpU6=L!-f?E*oX_)JTRh7bxI`9sF0ar3nx4@)P&lp+^!_?b_A2~4!s&2HE4OOhElMJ^{{q~L6<p#Tv)Z~-I||3*&9cZk(NDczI--wDX=cWEtZZbE)-d$+MRK9N}u@V^z8%Pfu7k_L>U5Y-7%mY8OhQ&mpPq+4VRi0Mz9g{5Jrw;U3^PxQ81FACDk4y8;!+*6(goswm_P$@u9hDo<Z7N%wticB5M=9FOFb5!Y63(c4XsABs-w#@OwfKM2t}hw~UEpuG7#w<_)$^2O*u*NpW@9ogNZ^O7HKHuxXF)PP?{~W!4s&t#PiQt{Z8h(qa6NLP|D*ildB+vFUjh13IkBpC%GyAYqM#%7YO*)0Hrne=I(<Z@v{;Cl#KQrh!fa(6IUE8D7;y0@p%gZ$x>Rgg#0V0zUXw5hd^hSlAp^IQc+Nt<7o+Ego5Rj};pr5}5)LfwqzW8T<po`(EMFBcztJy^|aZ01@fuL#uNxk%(9It2!Oh;}gEq$~2$nc7H-W%^KJ5ZxV#Nj%~P<Jl0~-y)y@bJNhJb-UD$dwUs?Mx}Xse{S^g1<22+&q02I8e}j=EdbnMC9iYD>PhXf?$up!?<DT!33{PyGw;fIMSB`xkPNnmGLm3EHyiC76Gl<Shavr3q66IjlKwG!|Pvv<FVxh)hK9-7E5YhKtPNpC?&vuhbZ-&;jaG{Cyh&!0aj1JIqYn0&Lm}1RX%N`cvCG*ZuQ3;0;a`o|88d+s(iHk!E{iSiLk@hT6SrE&^Kx$gkS<!r6DLddwEUH7^)?Z@Z09!Cdyeig|)#aDj7vgzoNO*fRLV2RZ9lQ9OzRQ*Y#9X0rFaSv}19Flk2)-#&0m#C?M?A08rvd+Am99L{Q$(Rcip5v7#1ti<PlI$SUUlKOD}DJFtJ@MiB<B7*A!%Q@bpFyR)DWZ+7VlNs6HOdOrkvndW*8{ynAPKfCte$6;0d&`+{|FSp{eAz1B|A%q{%JYS4X7eqnh6oNTg;v_(aM{HLTXlA=^f^hg5Y0zT<T;BFt<>6~fiimVisj=R}d92JPsmR&qi5&uw-V8wd!NFem{DMhG!58<AY7_gj?kjrx&pyyRt=ElI;v$|NQh9fT|=PMnBc1_El5VL)%yHdtiBJwN^y>bYNq<k)TC#pabBuMJ^i89v%Je(p($@cQTOt&`KhIku(zAXjQ<k^X7m04*MU)m!a`R#$1WPQEm5NY*mEDoy3sd-5r*DPd|U!Vr<Yu!W48!yDv;?E9TvAjZxGomQ6It#UH7yHjrr%K)cUYyMZWgD`LhM*JwsNdU*rhnfccnUzJ<1}gbu*n_Nz_6>bDfAI#e%M*$Oo#A_SbgLcM8Yzf8-u(zCBROQ>tH`5i{dFx>R|IELEZvs|0mx!9zC>%poKb3%g;r$;RjJz{bGDXM!EltvX(D668=4#-TH~E2hYIp3=<Bb7gen$L2XQysLm8P-K*q1hscTmiZ3NUj2@((>N}~&|$=he<f&NG&?+_x}aY9lR*<4pn4}IdI#Bj;yGS1|K#sX+-)^yRI3a1@gRJKWsc~j2jSaMB&Lxe=>MPUy#clh0mFoPE@D}1#B|MDsfoKM_5xEI4-T>y*#3g%M~dKI?e&Vtg5UF7F;uZNY8^yxB>dr9eQmP%$bg=bKx3)Y4%-@5BF=K$J$6(<Whmui|C*f>hqWV9`Arz$Lj-n#NJ=Ro4v%RO=p;ww)nN@dE1DKQuf#1AcZKYQ(2@bf?X+@|iq8N|{m<TNWvOhHOyluC*YfKktF-3g%$pff=o+1?>Xo*<L&vi{FJ4p5s`(~7FAqJCjmivlYsqb7R1y*M-&L+N=CBho1XzhR>45E}t8)mhVCTwcS}t2;_e)*o!Uk^#a;EP5bnqXy_a+<59EYr3$(1Zy|7pHwVHR}H6XLF|uM>M#sg2JP8jOscW~xW*}fbtyl~Gs+p+<u2n8A5)}Wim1R2<e2}6oj&52l*UE$buHW~B3iXSi68n8el+ecNa1M_$D|Rx&{2V?FCri<$v^gvXr-!<AGSn5T5tKzEi#&N54k3uI{<1!b;cdm6RQ$z^?D%p;v~bR1}7fiAd0oH7Jm>te)1o73F;hAWWddx%fi_GWuWD{-~VYa@Br?UEUdy0;n75Psw^Ku$#kA)HBr{08hV7PmRBL&w~V(4h2qxHB7v=#PMbtSg(f2DnlUI@VW)cUvX(e$+kgFa_1_H0X<Q7Zx(4$}kDA#b5{Q1%NQ*GWUcLmK!o8AZ!%x~mQ?IJRl)mR|&W2IQ*~?`e6#|vT9QBB|510K=M0(gdFTasOAS2Q#Q6)VzvkdWJGKIGJq!6_aq<iU{WW=XB3Bt9(3M-^f6p|NLmL3=9a-Lc`Z-*<)22Ey*8BNH3`-U|W2g{CSE5#<KK%2_&s~<gzyzp|xj|PVfsi<DvH)*OpX-o;ePti`CDFCx+u9+L`pWJRw#fG|6Tk8J<X^U1dr=?}@Q7P*-6h1zxmZccns`Pwnb#A-{8F5Js@ZT5{kJxXsGd08eY$Kl`nlp28k~~Vc5)D!rkDucsImfTotC4hgUgSiMUl#}BGY6Jcrb0`bKPfFB<?>^UhTyQHXxQ2?y|t$X&N*UFjfO2HN=F0oM^_JivM7iMawHe&Hg%G_%VlxS)Bg2FY75y-VdeU<zSid|+|<tnLKA1(HUeBbm!mK<oxwXw=4O7NVC@==9`Frw!kO+@0AF?SxLf$PHS?j16ww4Dp23>IsW=9!&s;rPNv|5OzX=~r)b#c+|A14)V)oxxCnAgj15Gn!>yq+9`BTs|WtO=L7DxpN*$3MBM`JT#AGt}c!xv3<YI9yaN$~e9vScPj%GvNm2(Mm?qL{jr2Qp8#H^y$nk$uqY4NaE9K}}F#*AYG&n~;)p_=pq?x=7d*k!n+J$k0Th^r+#^{)bTPDb6BBkerp}{`hK|)?eO;#xXu|Nic;4|Ax|**R;+lF9<v8--fQr$I~m6Cr_Lpw-3Js9!z37!z2q>cR>@Z)y;zmXgw(U?Cam8X;CSl=^Q}_1a=|fNNgF^7cRy(txvTvP0Gl4g8pW4Fp&}pU$rZhSd*SbU#(Lt%&!ec>pTlw%9>hSj|<e_sw%Rq77cipIw)CIbVfMa^1=M0a`E<W(KTB;%~VXYtxWJ*h;2?T#(LF(tk_5!{EI6DpCgc;#Xx~*_o3H3lLF|4(<`QaqW(;h4&|b}_foNliCw9fsUMo0lE4g%#VfyeKL|%MOuR~<WESrqe{aI#>fa{2lTY)lkPM)N-q%i0qhHxUvpONvsddtKrsUY~k^>$;Ix;iY6!C9winrij9mhixQ|SYlt#)!b1)z`3b)D0Lx8%*f!~Ke+%InY;MA1lu1J#UX-=5c7ws`N`HTVnCkXu{QcsET_7KO6xzKmnJRs(l*VgCGb`||hQZJ!;$hIRPLB@e%&eo^x)2B4NVK%#%x2t;~>z8YT(GR>5&%VFjgwJA2o&}qlU)JUAjaFjUg8F5KbChCPpJ5(EJ%zW_4)>ynSL`I~#I)k0NpZ;a(w3g6UGSmHG?3$Uj)K?3<W8w3T+w`RNq%Y56K<E%7zzRmE!~=b~nV9lbbMYID7M`idU>MjG+f&wD$0)0EX@g}s&W~YdJv0U4PyIfRTM#};#p5L2GdY1LL@#H1FM00H##g;Af>=h-LBfDqIx?`CGENacTq$Hulns%QA9ANz-;zw$UHDP4ipbamIa9j1{SsQnH&FWM9Hrmk>4|2m*^8ky5}py`05DN)<O|gp2tavfTDJs8FVq7zl+GCBXVdw<1|$8d-ec18oDf|aERi?O!$jTlvqr%`Jv-d;@^{dMG5oC`=tJI`>XZ1IdW;((T)c5-tSoBU5WH-h&ru{fRx^-zAuzo6uN4+u-Y@okS&?|oz|#;5fFy4`?HX1YPZBsVPEU)phzSN8B+peL?|$V?>m)+zn(0Z#LN=wEYu&ZzOkTmKijEUQnH`jb_#vy}t}@hj+Xi=>S#wOb3KWmB-l84Z{sU020>6tuTeUxET!7-fDPee-X#Np8oAFj}WQJld!Vtq@B=K8Wl@mDBys8(TZM&R~fMnh_s_o$O%vKT%$yrson#Y%fj~VcnNFq-pX<4aXx+Z`G31&hXdap(KM(sY<gh>xKImr<6OHTx7d!95Y{Ab0M!B8soH99L2C);D#ukSKo#MkJOG1=uBrM-p*Ms`on*(o7?ID2K@OAbx-GY%X|FoJ%@IqcwxDOJ~7x`TRd`~_ndU#sSrufc~51tDzQ%Y0N3U_9c)p!FjJu<Xe3NGV2T2P7bUnM>Y?XR(1peGk>8kv=Z1ak4qcLGWo2<Z}*6i+ngDuloLB-b)Mu3Dn~aYzo8@>n3IU*AE2{DbRv=9m3w@0$L`y#p<?&?ZJw9STa44<OAAqN&C|a(hk5KM!q3~;0UvctZaHzX37ZyC>}05adZhfs+>_NaxkP~y@1;iZuyw_D3_914d)O1chnCg&i!7m@c>WMJVA7d-oG-4zitQsDSj#iU5uUP_yO@9p!b69S_Av7h9r2%&B@s22oM_JtKgRW>INPlNlBEENi>cCCTw)-i)1XX_%EiCBrahneu0@bi|8F$th&JW5@bXOWm(#Wl{pP1)*>I?O@h`WO6Wr3z5l1kr_40jf~4z98n1-RWb?3i03s2Et^KYl{nqP;sFH%UX%SffW*bT@?#7w*LtQRLrbOiKJBsjGdgSX#68w}DW(N`#V|ao<KNdKlqWKukaTYFh@p?=kEH&GZ&B@?*Dhm6f)G}^9iBvGXv|?F2t5K{a*!KzxMsj_><M|po3$!Ur?$G6fd_}6>4_=B<54x0ziHHGFCIJE%i)%i(bu4S<NfV~l97RLKGNXN*V@QpB_<9y$)TQ55`DkdOq6C(*zXa1w-p=ebwU6j+qo8L&(nyW^Bot=zOK%FxYLjLY#N<GcMjUwkB)a`nTmQ&y8HJL(n-C=^p^~smjD{haI6XI_)gm_Gl(kBMa6apXV-b{Vp%BxSmE=4|p)1eNgzQ^fJ0m(v-jLg1%1=HJG2?#n50J~QCQA-HJllsfw1GB%bfBUy1`u*#j214ECmEx9@yRmt)L8>npb95Uo?<jt9jMc`H6Imwui_;FRkTXU3lryisW8JD@+)(BHK7csv^rr}iAv$O&CK!aER52udw(xFpB9bw{6-tCE*nI7oh*E4dm<{HW+th=8l0i!7;UmH0+|@#kw8)(dLh~cdFW|Wgw=Wl@_MRrbHPZiZ+A!9@an<7t0zbLRB73H2i1v8Ak&*#k7w6q^%TMpBzkIrh#vUAaue%9gR#;R{Cla7T=BIH)*pt0?Y<r>vi!bz$In2+gqn&wKhHCuMvdXDW`@q}B;JsQ9MKkh6r%2|<#F@Vg+>@gCb$1O>}*(;?{~k`J}RJDGL(@kNrNlbAGZ9u9Z(FlcF)ka4J8o1vGY?v%0O7=Qvr9D%Lh*2PL*@fvFEpA(RN(bBy>P=pkF_k;-%Rt!n+|8B{FW~k|F?$Z3!-DRw8f)LHILXF(W3_zbxQ8*PbYF-M&LmFix8v0>eT6@*&`kDKBm8aL-d}Gj#w}u}+#`$!6IZJW#yufrg$1wdrR!21gcVHZ!SI7y^n644*LuMIQ*Nz(;%~1dAw22u%EfKH}<$K~7UvA}}Ne+~tW!j*}%jrO#sc$@lY4;@RqOQK3*gc=1}L-GOEI8IEg%le?}Sv@Uu?Va|@pY3g?C<^qBscNrJJ;FcFnR#o|wE>mzBoln{ly7O5<QP5?788d`foYL?bY6J<~id$RsnpMqbxH3EUrS^kSU=ugiMpVZAw|7VuzkGxQ=5z=R>qL|r@Zm$|nXAJlLP2YesE{yEKC+jkX^)H@8X2Pglph@MNaxcYJ=xbHBuao`M_DEa-ZKX)VEUrMGnX!{p%MlBK&RwRa|N25)B3OY{Z`IZ4(St>S=moIqg$4;|C@Ny13X!o=)(bX=}HM;naT~7?TGXLLuIeSg?Vz_a(9UJZaQ+7R$O`&1jCmzA5tR4DTJp4F9}2oyddHn=Gvm>15jE8>Vh_`^zd4WDB6JO3l1f~yc2Vn)fT9{%z9zl=%t7>o>C#(Is|;4k-`^GWK}%4QU&&F3}pk*0&7Ex$jW`}z5YUG)3a&}{^qcAB8hL@HsFV+Oez7h&uOKffV{Wa?wn13_TmEN+Jw9)YbJT97dkiJWpGVj%q0}<fH_!Vcp_WxsSD3zGbAI7T^AB#_g}QRebIyhNS{6xc;5#l$(`kfDCQOosFd-KG8zGvN1zFN$jOf*)IDjquS6JbHL*s*{T;Wm{mgsWK!&A{i%%<%*q`~T=?*KT5^a6{urMLq@SNf*F`#nT;TO74l<9G&u~S8Mq?0#}-OB_73qDUf^|`$?MwPP3>ZfM+%CbB`Wh{YKz1*2_C3@mKw|8STa~+CX^(!im;dz7>&vwF?H-tGsTzQ^Cz)qr^Mqt5p!ADYad1)l{s(*hhRjPEs2U|yw4-3K?jzg!&N^PInd1$+InAi{)#Qln9q*;1I8UmZs1<QusEHEMKUa;kaLx%x~hJpmpYtR|CSEEC96NR!EUT}wfV!}1e+v~*;4gcbqTHSqd%ueZcq$z<?JWkq+S)@czch0Dx)TU5_%RjCje?j%*FKaV6X__*C8Z2QF;WD=Yt?P&f>A`AJ5U~}OdHO(Ju`muNHGCQcFrz{x6p4RUOh7mOvvIzXdkO4-uq)u*!m&t3gAwtakAYaLe&yi(i%I$kz-e+ZZ-P+No#eDByHtgffkGlkWuy^f=A({)JU`iVe@{Vpv_*Yh5t9yRL*PkD{#k0aykeNX<uW}E{ex=vxoIviX)y39?M1rpL~G5|a!}CO3!DKQLX-eT9D-{F+l}n+R}R)`GmmpJx9Excn5hc`RLrkk>fcm(G3>^#R-of+A}Xn%zm}jLQC9?Z4HZWV9d$Tpy;DQE_2GE@iCeHIDxQHLNm}WB;IX3v8%LD+xHsrnYggp=K88(F7=na<YI9p11<%GDyl?44>S6_GsHiL2T<uY5SWP->kkA!v;O}<Aog|$0)9NRZeaHSmJh7-@g8MsgN6NHDhU4AlW-CbmZ1!1c3ez@x4;Q6&?d~R|^m>ml)cg-JwiPb{Y8pu`8(91ddRNK+in1Jwk%}&BTkk)JS{KaW%|DAHt}^{d@}wW1B<`u5D`4Vfx9Tq=z-97M$ZMJqyw2qm0)INVY+gxk8ztyw%6NJjCXK`di!e=?lj1}}KCZAp<@lAf)QjR)Mf`%+pZ*yv=|Hm7CZ??l`LMrQilZ~%S5|(B-mfLRCDhTzxKz3n#jl3O?ViWjE8K77*cBQ5kFB(5OD;$|nC#{jp`KuG%~q>cTCrs4?Cw8eW>(p&ir}gA7#6=w6uBZ`scq^Es7(Cl4~$9yOmUk57e*iWAu2Vys4Hl#Ez<ug3$=I_9A1CPtL8dgEKx^6waIhQa1=7?Go4uX*o-rgx4M6ns${Y4yND-_QqMXfDbp+k;p)IT)f|MYktw6s36VIF2Ia>S)*`Feh7vloUITBOh?FV;-MUEGsMb`<Av?7W|GH$rb^(n$o+sAq1fr{gc`lk{j0sB<kZ<fMvaJ+-EfDpcO4ON0La|e+pJq?xlg=%_)-*m2Fj9KOM_76kO!nyh;mQ8{;oYg9CA_EIDz5Yb*j=xrCSxi^r&tQ|WKaO~;tNJmE)`*Z&6+NSQ`eYk8_F0ZUfN{^8az7MuW-X%rqKi}7c@K*MQn|D(L=vB%i$?`fMQq^Dd~g;ki%q#41NtzZjsV%VFU4V3XTkfvtp7Q44qk1c<;Ed_(I33v;u>ybecH|MU6-4F+tTI!!*f8z@t(%sqPw|T9=5tNjW}g1b2mL^MP=|oFRNYi1e80sZu>WF4~EkT6@njBh#2L6bb=}6?;rJ3({>F-%q)MTR8jzG76xw_=#4@ae4+}9trI$BM+v8@BOwmvY1-UB)z!%|3TU^gEt|<Zl7sjHUMDRtf_djWhi^HG3^OyWWP3~`~}Pytm_8vP){(`rQoH?o~FY)Qw~8#iSCg2yk!GXa}sY3#CJqjd<nc|{?Y=Z*k9L;TlK(A5t?<E=D66UCs3LYsq+ve<CG}B9%y3W91fY-M3S#S?Dn5l&%_b{D@bnwRz|HRu{%u+5#WAy&C7hweuJ|K?C<y>UzzYf%Ab_;Hs$@_rbUgjUxA*)pn>3&t@azET<^KmieVuA1cWUyJCtSl)`H9sP7*Vq2wf0?t1&u+Ya0WbfZ1D>fdKRQwr00Lo~SeA;a6r0qkaI?6|wk$z`|q!na!xb^e)0^w*Tvc5ngUX1-5Lg#t4v=*4d=J)hJ(p7tMD9M)@^~1U+(P-mga=<tfn(CbEJRP4BF<#O8}6BJ=E;!_@`ow6B@^_#HP3j$kRS3w9O3<N_@G<Ya+_If#`mErIR?^g*Drr5(MbIpEnGD}&C%>eI(R+JhZ_#5Lvf0wh`H91UI0{&P9)ZhlP(8=@x!#OTcnA`(5eVa!r8L-U{IOZ9wQN^mF^v=B|>j#n72W$E>nWUcmzem|129VOKRSOE0BoIk-n4)yqmq9NF|&}f&$%Fy$-DHP5j3AAs)U|C7*2j}29I7~EoMuCfK2{QkN+c1U;HcM8H7ba~UCH^CqfE5lv=q&h}2G$W4?6^-(c@q6@^tqH|&@r=J91Qzw_BWk3bjVdV^$!4tFA?5>#7uQ2lN4GiACcK(g243Pd#njRUpY4iE<;Amx)_hFN&cUPLXLWmyC&j4C(XKukx}*;5^fUlvGiP5!QBgsF%~x_90$+4S?)sGK%*G~45b8Gz(q_%FiGQdz`#H|C*v>xQy?2XVl03Yz(4Sb4jeJH_6LHmcesc4X(^pLUEHCJM8txbE-#ZzDWw$o<xYFcvM?nG0~Jt869u{idjzinMD;;PMHr98BlS@BDWn^UiWqYaAgch%okT`$mH$_rMxC7bx}2qN?JA!~=F8yGjCZkFGj;slSaVsEDeJxm^1KWn%w<wQyk%zF?ayY+2;X}RkcPBjAw|738bClCI98wD@F*MZP_Kt6)`pZ=6-3TqL-L}hY)BiC;#3W7NQ@y5v`}qJU6%u-(k<vhJ1J002_gH&HYkZLvQ?lM+C-a-4yvyQic+#PE+{l0aL?=aoL>RP6Ov&`HZm$uY`P_!gup`6rcwmQ3~;=ZY(yYra&R^x$l-7}Y%PGJ$%BT1#65>jg$;b50@ah*D3u`?LOdWQEDsNf1rH1omDxxvC=^4Ls`D^{&cu5Vsl?nC)cZtIq#9#SBSTr$?0?K<hLxU3vQf`LW$-E0=y6bujD+);($%~$6b7ozE(FJ;v4Kwq>ZMD$tz;fj6tM{vPuoh$M(0U7k&xzJnvIdwm8djVJ`4i}R5pi)A@d}NkaQSoqC-c{#Qp{$2*~g<WWWchXEI?7@<sV1#ZiMI&*z|?%FGjiAmcqq$V?d>mw7S+P!p5{5l<2!0}%tV_6URu1<047P>2bzypAMAktiD(C3;Ssp;8JZXWsOs=wBj(n~RGFHXhhecok4`;E6DcqdE|FAa(6;0=iTX?CSxhD%2i|B$kL#1W9j$ViPGOMVJz5B#rPqeW@PkkwA&bS`nPrfs@6NDCkive^Ho2=1C?n^DMYg5*ZQ<Vv*OOBv{7cJdQ*vip*TE^Q4eOoJ1lam=R%2((xn`iK-(c9W*i+7#S5TDH9Z!c`SoDF%fyd038MsIl(e7Cy?RG46;l}CItm%X5eEHEaIhvH3*TgmtkEz9EedYPK5J>L?#%56HCQJ0iMj;s0hK3hv8YgX8@T<hPN`U-Rbf>zn4ayNn#(%y!C8wG}8cDCG|3_%zF|M5VSV8C9!nn%vcstSI$;-kSo8fwJW4G3mX@3S<6>vt<Uva>p)+QjAQ^9D$3ZjuT3OF#?!!DL?TSWBFcF;<nNI0^~RVJHGkLNEiUWd*59`@N`)lzWK~B*3>xd--ST}<-R)(z2^2)sWYUpjWMsHRVwo}Ke0_os`;E!nNh_*uP1q?nex9H<ch2HydDb2*OgbM-{@-`vfMPwZMJZG;@W2IrpWFp48BPUKs7yqL;w4xPRK^943K<9<>w*HpgV3Ro6j<nNI4(Y>i;9f}O@#%;WI?AB@?LTN&C=PHN?VqbE3CiU@}*n0a=-61O%}u~xBK_YU*1(Bn^8nnbRtLr6J!+0yo}0FOh`b0M1@RXz^5ZYF@X}9&1NG30UR3~`y4bfkCXv{3K=prkxURNpv3|vD3l3QnHR|gT!3JsQIiKqR7QvjBg-Oz!}BPxjUo|=R+>hn0Y%S|;&r>)Mk3omF>8Bsxw|6eoINaF7e%dJbot*|K#pUt88v%kplkqP$(eKLEM)YQJ`NHQ5s*Y87LgG3V0bGv7V6QAB;NBZB#_OrSQZ(iP)YQZ^gQlmB#DUzk*EanI3prO*it5Bl**9V#@X>m3Bh7x!2p^}IbD&5Tc9s%OQGggGdD{e8eQl@gGL>S-D*#T4hh!C18R#IiH&|pxY<e>LDaV8>!A%&hD{G>d7%$xw=xhrl&KKGtL<865>KQam6Cc4?SMKScaJAssPI%oXd0sbWl%s170cG$FWdG^fAza_*)`{!U$?F6dP~lAc8>j5oBFS2X6h%us_VKwYj3^Gtv3n_87gc<rU>ivI%}B`RFiFP%*k3)&lkavl9b@R1QSbTOkf8UT1xvrYklry+&TuBIC#*&=s>Wsz-%f7h&)$u7QQ6A{r4iMIv^l$Q0Y7tW($fI$CI(pl^0*|Abxqi2^Ka7SO9@R0|uALGCiyb4I)!Z3+4gS&0J65ga&FQYM(K8n6Tago`cfe$k#)Pu}{E@JWl|fi2zVdl;tyDWY01J1ez(pFG(EOqd;gQO3%VVb#PU~!GZL!_o$7AVvj8krY0h5J$RDGkV3_!GqSHHGI!M@%C!^O!1uXSDTX4=JkcjbF;_5vN1?+@f}K|y=`$NNDVmm&25P*_6M_#F^iSro4g=KCFy8m>5KQ2*SF7*V%F=dPO}8?*g1I!RrP_9_vug^oF`0S1^yp=|8f)v?QW@*N1a$6Fh~HsE7FL&Sv~D4nv-NM<x}586s@m&Pr9LZTJ6kRmi@N*8u2`iuNR7-@zW>s=f6}SazTLIes!A*W?YXQf6NXpj@<m-UC#nu$zy+L5mj)P^7)U0%(Bewz947Dk;y^C)<<%`!Ym=o_S}qB4pl41_w9v52;XF~dt88jx?3P<a#qVruGjr;e-j?P{<)xdb_chnH&#!c#c5E0Mc=^+y`Z`u!7wdBBDi_7p#$X(?sa>pAqt@@qwapWOeu2D!auuk}^YG_l%SCgcwr8F!6-J$iDJosrbTdMB^8a?rl#N@3xgQuacUQ6Sf21o9E-O=IA47<{xW)aYf}x|7|0}jG_SLu{=Xy6yu5xkj7vHwr?lheTDjw+I<}K-R^6e(bxt@xQ8;IyypNZGYeVMnVYI7F1*}Ah=b6f1Yad(rKd)L-islWNkY*j_4%T_mS?TfgIy&yGdfN{`3gJjV$Psz(MHe8yU>xzt9dE<6QeNFYn+<#@U{H0Pya)Ww~IwpE0O>Z=zIuuwTqe1o(*9i@fa%xoEC%)u9Vl0dTMn{5!%HYpa1@TO|Q_mBrVvSM>K&H##k@R}?+R&})CgDXS#hwGiBjH&}87v(h3bVw#oTPb_QEjM7{9X;3_9Y>~r|^;RR4Zst)SXFj>`4j*A0+WqN>2x02Iep!(<lPbpk77vHqe)D<b#SiC_p_92q8rzos<}EXjH(5lINfl1cW3tDCxlld>a(0!=XY#BLXK9M08W$_O>9(QUzov<XDFi!uwrPb|77B3`{dqdYUit)u2E?B8p>Q@geoRg~mqo5)n@U#*>(QuBU>FaQ>oGtT3^LJZb!7DncF*Kmrqp08U^600e-90M1ED@;soFlA<V552I!`yot=STvQz<2N=YNQ&gYii8KlXVlju##1IG%3>q2Bi%eJ^J`As6gWO(60!bPg>^-RHco`f-C`*`t4+>3$9RMQ=CpwU`k$D>vocB192Z)FIiU^zu<YZ72Nf7Zk5pRQ=l_26NrP1^F!`{YOpGGw(#!Bhs@NBxIA^lQ~C*v`%j3_DrPx5#uoenE&G$D1Ugg%$=>{@p<l{uX)zg;Wc)Sm}GeTlWq#?@@Cy>i)fd)?$NsxGBwFYC=R`b}=FyX#vyI3BXMxK8B2mKhy=^}N2d$}4NGF?7vT$Vsg4V{vn9kw*YYl;R4jsjs$H;i>HVyOT0k)Yinzzo~`4)i)W$dF?Ed(<0e7P1YJMlpp+&r&hsK9B0MzS-Dr&Uc?%6&4`2wxwVJBvXy~)Vpk&yb6^8yBtc}Z+hOY1namB9+Gg%m^;ZriE-{kOt?O@qFj^^no<&5)VjeCRrJ0ITg42$&Uf;!SVfOB7OLsAJ?X@4aHD8@D73FNZBrq5yIuRk>IuyqTZ(=~lC?+zj>2B`)H7^erwe<64^VNg_2?P)1M-=1iIIp;GHvi;ED&Rz^*`#zF#g2IwhI2*LU>T*f+73+}+vJ}t6}D)Ujj8a3FX`>63K^q6EgL$peKdCXU=4QrlAgAQe~=dHaN4epN{GL`t><?&Zl-JZYk7HgdTW;rQ{kMbFpFCh149{AVqmbtIE{o^&eg`uHEjw5?zfiiUQ2EpF{d7i_Sw3nFt+Kifs|>)oSmk3e(S~(GXLdsSEqD*42VG+=~-Yj=I%v*mv8ruG57jCwL|t@&rNOYcQd&=J9C%NCelmQTl7F2J8-2BtRPVnsL@AxAsD>dS^i`v>~+?PU?cJ(A{-QQp5!2r5{DB#4uvA264>cvlp;jJs>*(;T=^Jx2ZDq}l&(mckeSk?f-y-`T5}^V5GSrBck8z7_8MSdT7VHAmgOeY7pSCns_~o1MXC}lVmTfMshaafM#!spoo=Vuk}F$b<~CI`Y)->R#ZLO{M&-VeX+*hq)6^_BXn-6XP)bl65I+QPa6Ac;jY&54+*Z3i|B9#t9oOgJXeih5>T|FaT|B({_yTq)ICiEG*s3>*_3~|~89CI<Rt<heyi{=`W7bI6uw#`jUJvg&s^j-7^yjvgu4K8nl9$u<0k!ICh<>A9&NPAoePwiE8(L*%j*b2t8oGy?gYp8zUeF7VvIB&w+6$-`FfZUvOiWC$i*T|9X`6d}w`EAVY^yDV5$)>w27yHH5@G^o>;o1o-h)UGNdUnD1Q;HrE*d%@);sCCE)5TjkP2smBF=_RNJbKhL9-nw0z`}?_Mt3kETkttBy|zx$HP99#S=*vOr;A4jwm0I&WEz_-h~SeUIvs1xljj45D^K%pg1nn+dCvcSnx6yHr(^!p@EFea$td^(^1;`DGCoF@KsYm*-X5U*U^EBu{YI?m}atd2m-Qs8xPgy&A>;7%?0!4vDDLHAjCIYr+(`vw}1ZRT-U0}l>ZqzPqxaw-);V@GM3t0wpPY2J$XO7-?7Gx@2S1-{GToBuIBRpH^$A?WvXlY&vc!(|0Zkpj`=&!e^=Ixx~*-Q+uiePTgSLL)>e77u~c^FtYLHO?!RVp`~R+Aw|Vnyzs#H+<LBndtFOMPtU2c0uIj#ZRb6i8t~<?rZtuR#mVZChRa2kUot1U-P3LB<%yo>PX-c}uRDa#0-E4HXblKu`a^6L!nCj^;R-;IDW@>xYl*E2atGIi+ONEo|LxIX=b|0J(2ia>Xa$1Bg*SnSTi4-R?)S`@D8Hxb=9sVW;Ytv&x_l_2wvUSRjovK=Otw=pdJyL~IBnJ=;el&Fa+lZjJ*LE)jqA_L7>2v@3Z0#2Hw63c!VPkKL-=Cd+tMaDsJD}Fp3a7?%z2dAfVyo))_RXRaKR%@Hj6R+w@nY%D9P2tx3{2;mYa7OciBY55=CY!yoT<C&OT}FnvtHY$Zti5)SVi|ix9M`q%W*ed-sN`e%!^ka(s25+%dIQ<Wsc-nV&}8^3D-q^%K5sTceD5dr&<2u%*I+$9H^z|VnCcuqjc!O@#yBwS6ly%)pFy<fU;Zids}ABCcd<8``pqirq12o?Y~mti#NCV+^EjRuC-muy=ZO|IZc~3_LX<{_}m_hY>QP@@k7CFr7FcIvdVV)GPs@G=hDs02DksIh!p6YjkleXTWfc7TaMI1M>P2EGbqo`mehTjaqCLA7`m*%hvB){Eq7IjlJ%ukVO3BlL6k27i6lMnK!R+JpQUQ;ZQAGT3#Yd?KGisxlkzlg0s@(MniDk;kYh>F2E{Nl>QwCXcc#ho-HD0s=iW_R#h<GpX2HHwLOp-KLJ1-qkTf8PZ~%<t5@CYP`$;fo1cpa3^70IMWmVRP<ee6y54x@`b$j1+QsxLS|L}}iUu+t^Cg-FAWK!APi7Vl&%F>V$e}ef)(Z%yrX@dsYL+ytbk<189i3kM_UV`^9ZgKyfnE%1qx5oS{4;Bkgtn!m<nAa&?R+#U@VqAS{T4_@|XA@74VNAD65W(6~+5v<qMG|T6+B<*h=_sd_%e0>^G1FVHnIhx6Xq#32M$K1pKGczvqZHg;ow{~a6`QeHYln+pr4j{9+%_n6*{~no?vAdUQ^#6UwzTHSm?he9Uv(GrH#4Ugav)w*wl-Z>*#55P#n&~%-FB1M<x00QYh_te3uD-_`HjGZAXe&OXd#XEd6ZIiiCoHRniK_#TkHHNEKfTrW~X+%nw2wh1!|jV10~w9XRfq#gO=oLB?@F}Zaz6z-dXzcn4b3HZt4n#xxZ8Q;F_he$yIi;IA(I6oMri;v4?ig73aQ9Qw3vxt;8E$L=QT)?XUZdGxA<^t9;>_Yut>_s_A!Ybm83crFE_@rPuvuS8x3ns6ocrDLJ>SZmIgOj4+^v%Z1AQ#Z}r~sDOBAHfj}H;>Y<qjiPaI?EONm6~gVf*<JhAT9to+r2&Hn3<L`U1{gq?Fqj7r9z4KAurP@5;K2e13oH$=KmjC@2_u2Q0?UKR01Y%yX)s~100IIaNDR<`fn;JJK{7!Cg9s0%36^Prg9i>^EDWYg1f)O(8cZ5IXrO`00W1;*FslKJBmk31!T^F~l3*gR>&30DckN%@S%Z1$Vu-_heYwMKfAGf6w;i;}e9Udn`JVmU&ACA_chy?r%t$3kv)ZVnmPt-T1Ox;CXaJ)?02mw;i3AdXJRA<wEKq&~qKVVW&!faBIUW*0AtVhX$QVEZ00S@>0Du6^63Da+p9S`PNa(}wwwHtVOZ%jus!09O@aXfFwUIS=Yk|jo4rh{X1dE6?zLv(?n8LA4GT+shW$67E?+mO%ny`49euX8Gcq%ubDO@80T0_1SKnfw90{{<v1KjN_mz*Qux{s>;6f$hU0nqo#bw0!{S!H^CksJ#~vB9`|Z}yD=r7gFvTosLB3nlm=Rt!fzOAl|OM;@-y63OF?J^a6-q^QX4^qr%2u>uY@_Ou70$%Ze6mG$D#5E^AGup%!p=`@-`GZyZGps^{5)@{Cau;V)%wfRe6llSP2$v(v2JfnA3B6y*`a5ky3ttU_-VKUQzm^d2F-OCuX6s+jj7FOua5mAdT68n{&Yw{9qO(f~z3ta`gJdB33<=-H;i?4yL*C4IZOe*1pP^=dCc0BcO(h<*~Nqr1UvKaUYQ(zy~X9Baqg#?ajA%B)J=$OAwS!kN&%&5KLVE#TNvGOKplRE=*gnQ9hwI<rb6}W&j>K?cC$Y!E3BeiEGfrN=4dKR)4Lf_Ii!Ti@&^+fFdw5-^4q#&G0v$BfHvkp@@mkV)V^OT*u)tf{FzN;&_nFnJgMao4ENlKm%>zm`n_Mu+jRk0-!rkHVEYpaf`?&Pudm2ZQa2%&{nU$(GDCffkHJc1$yKb=)KscH%z7?l+`IlB@-ZFtrb-L-ubglAo-I^Z^1U}S38Bp7@pTA15@nJsF3j&{r6EzjTpoOVb8@Do(YiUdBWPX=`Tm531uxF3F)E5;#PL(E|f(gvzxv8hBFn7H!Y=NR=wkZdvunX|AX#+2Q%88Q1=5XDV!uuiKud7JL7pzoeDg$lY8^ZpQUX283^Q^9T@?WC05d7~t)VghRatHfJ9DlEONL81?FX=Gs2tF5JG5FZwf<5NkoF!b)hdo~{HI_fNtm*AC}BO}3f3WG$G;8El8cOWS74AUuMr%7m?3ph96(%k)?kQ_1`8x+79ULkiSnGm9xS!Gdxn%v)1O$%9u<=;D7RKF=Y4UF*Il*vou9bnw)K#P?X%08x2OQmkw`U{S5)#!=T%v{T8qQgB?Y98tsd9Ir}$;<||=tnNXHh_~dGSoEbOO>sNCFEUY2|R)PJhF7ik!`718c)(Ss#W4DPrckw#&1^s?EdgY$e6?NqTD8C=mBMz*UY(iP;$`Abqhy_?gciH{ou32?ujYQ00k0Q?<pig{iW$T7qWs=JY`dx6As`T8JLbBb)ilA5xexWR`?Ivr+o2qTQPa;++F;OZoz>#s)!^$0^@?hxxS5mfaai?ccU`t5$-EZ@n}`}0Plxun>j4B$wS-+H%kuQ*QB;~hk30C**$Gi8<?;RjxBu#fj*9rOG*I&8&O}wZk`Q`qXmSJOK^V{*h;P8zTq`K4Xh8xk2iDKK}PNR0pL^sZ0M{P;tWB?w(JyZ!WCDdpMZV1A0XRyulIXB*yiHz)wJO=aD#`*7MoAsdhh=Ux7@83NE3kYe8Lk53A|NhiZ_tyJS^NjgrD!y36R?lZ<wVC2d({@qq>Rc(Km)~SwULKfZiScdwZ&gi9p<m^=OQ9oX}y(#*PMc>+7D|t8qdg7;FM&b-crUDKG%k!tSR&{4Gh|Gttk=-|)B{hO#Vb8hDDISr0^wi|JqLp+u5I%uoaUY`I_ZgEQWffsY}PbYzm)Dh{9b=@A!-i9fllQiHlX6UzoNnqIHskiMZCRV?oSw+?qf8>lL<XvM!+IBn6$xup0J?=U<|RDqtTFKg*Qba03NzG*=eH!%c7tSqsM!?^9SYNxBLO&<6AGN(f$jrN5u1o7442i$q^{s01G<j9d>Pz}{&oQt&@KHK4UN1j37Ymf>q-GW&E@wOjQX9-%FUs_ZJ=#jgk(0)pxuubkaQZ0dmdv)_;(V7L^Iy6c%`D7laN>GKJjEoX6dQoCxr?mhEY=En8Ym<cBeB{88#A()qGho`bb176U*Aj*q)AybA8BenAQa)Wae7}b*ZFYxfM>%gn8UX~8U7R-I@r&hE$5FJ%mdUU->L8wj1aNd#n~aBmYPd!t6XpRGiG}@D)Xw66NMXfWSfk%d!HjU+9t{7kVD4xW!@iK(`(^&IKyF<hyvfp>b-rPwz)kqzO_GOg$+6oYTfE@AtI#{kacPg~$@?p&sosDaghOpsV>&670BMQRh|Rgh$Arwwt}K{4LpVZd(tNWPyP)&l32D`3o~LXQNqXiZ@YzQnQV<GN?`tHi7r$~yLA%S>keX5L#J`$BAlZ3X;vvu-5?PJ;55<%VS?3zxVki!=^h70aTSdAZTp+};(W+bk%2QBi8vnthlMycqC)^?sm$-k=jsW<WXC|slCFz3?)}q}&A_ep65e{Zb=jVbilWYsPXSIh>tVja-7VXNOrgS487CCabH~*$6N=72KelKqi@U-uN$@j8((HYX#f5ijonMkEGelmli!BNJ8mQ&T@Hbw%K_JR+=<}kVo<9Pjrj0#W>h^2jCU$2e+chODaXm5^j;w%P~4`SLI5@<xfbnz6VM!sdKS5$<@04GZByu(JF1ZE5W@Csk22L$LUkG6i)SB4n^B?DV?g0|yJ6s@581n-XVsj$%*=Jo{@kFwKt#2*bl2~MaqqHID1v3Hu6(lAP8@eSQ53=f_R_K40H;!$H1(|mo=v}%<+4V*T<Gpb}E#|Zuk;Y4lRN)l1@;+cKt^{>8N2VN9G(A~}T%wVBlomiZ(r{>bFw(_f47D+rJy$lc6b4WehB$M;$`()1B-1C`1vFbM<DL*B#lB;2<jkB05RckiR@c!sx=GS=eW%vU+|6Pb^u<Hc&Qi4m(W~z=K)RzTchCE8V97X1&=M!K|m6?JtpkR_-7s*|I7Bj~Ob^?PigM$lFE+vF89JnFhP*QU+xh$?E+17+9_dR*EmeV@kAgYEo6DUJ;Oe*F`J0$e&3By3h-`#rU9;yPFWh95$A*OnAFWcX2+i6hpQs$x>Mj6eJrp!V?-IywD)oz#V<!0<0o%1PuPut$$`16qZ^P?hp+V;u~S&kIyJtIHc&U<^wR+-`@V=>zl4INW!XO{I4Mb#na8_go9vld7HsEYbS79hD5<rOA^dTUlR04Y^_R<&g1kDqOh6D=Is6yf;P<o6Jra)YeHSy0XTI~Mr}Uj~moN`$v$4W}=FqCc7RYq!v#twfdryUzy$1`RJ3u(|@vyl&NRfx?I)7OfuPh(`eyUKR$oNQ@5jMq#8H0d(({-sZldX1Q1`ZgJ^A0RO(fBi&r6bR?<#5pW-%0J<a_DWv_n?i3EIR^=&q6uoeDZGL`q-gN<%N?>L^hE;V_)|}1=RgbtF53hD?aLM!xW-;R0(fM}<I*KMQ;rIQ;;lg<AJHu|K@6_2L*%NPx6AvpG!t=w`L>fiBv8sxS%0mdt2d<|uI7R?JQ#Z1RLn<}Z3P2>W=;iDdg$eWA*i2|rpallzt|X#2@(H8R;jV=Ky8auw@s6OVx+QaK5$lKu$Bl9cueLaze(D{Jb(T(A`VaoK1!qNXJ*YjG*5aa4m*DPubninNG<<K@O0&h?EH)&t-`eZbQ@46Fgg8R+6q8DZO`9a9!s#T$po!IbkA4k)kT+3~<I(~)t>ZdK-P2EgqKobc@_&SeVJm4ziS#j7+a4bUX?j9^HyV~B7o-3lV{pSc7NBAH#!0<e={puauf9)(fsaUy8dXvN+HX*zbCcByC8@JJjU5ml0?n8l%oOP-1ppq_ad<*eujgoa3j_k1b~lHL*j6<2^RQuTDirz7KO<idv~Y6~$RB%=Ca5@xn749rXzea)!=!cRxur6_(s@-$(5_Jx79fzA=l&6+-N9P3_X|xZPQdgSEO1T4Af3D|^T`#>Sb<_tK*CbVM?-lwP}r#Q&^xarbo;tK5D35!@HNgV@%#H*s!}3d-K<`013+ziU5>*TL;36KA>gYie7}1uc*LtYxFaK(kIKa3^7oP8CcJ!Tqz9V3vruieYej17|M(ko7b6FRD~Vir3IJGAP-H1~2Pe@fX;LJu$O?zg?Uf%D3nBW%b@~>*OkvONVk=SSTSGz$;ei(ryckY9-daOp-*oF9)dwaec+?)6yFFHu&ka1>-$}^%qX!0nCz<}gH4-!JX>%?AngZ0oO}~|fMd(XAc#l-$(Lpa|8fW4bq$ylcsFc?GF8dx@h7piVz<&PqK&#FTgt6E1UqyPdD5o$yKbPeM>HDH9XR|q~yGEwReH2-#V*(bZAwX2e8mNxqNE>Y>sQ&bay~ETD#xDsD5LP6sTN)QejWtOD755R9J`bapDWpC|;=$Bi_bVNu&A674@MGW))*mm8j`3hESKJm)SkZIfc{HIkt9byFW?SQ?Lj;t=P}==+L(!2JDKQ``ebd53=@Rog@E;=ZWir)V1N?92A6vSnXW{q!=sHS#^^guYPQPqKtDu_5?j(d;r(~oU@B?9^w^$;=?QaImX^RDH{2Tet;9quNF107i_el)EDPgdA-0w$M;k>`NAUBjR$=;yvcOhYk4`McO3_;~-gR8;x9Ovey(XvU|!Un9qun4i)3fRBS)Y!<&G`Y=T-dZ<;JqF@6W{Ig9!g<T&BO>F6$;BMqbI<X|%sBeOIAc3TQN+u6oPiG)rxWO^bTpzwX^b$f2$p6O*jQ)qk12h3P~tb(4PkFJ)s_H)=CV(Hw+R{bgPHfWYN;0vg&=>aROC_}#dY}-+BUXa2!DIW;T(6fM27#%ZSoka`5Lluqy?fsoqy#(Hj0V~2f3fwg7G6`6lLC(>x^3@_;_?!`MJ0nu@q0uTj>7Gf5<Tr7a$?=n3FcE#EWTF|H#pLPh8S%|3q!t7R3P|I@q~0)?wle<y>dhIk>0lb5k|XlZ5&_8+F5^Z=H2U_=5q6o86=K6x}m%Dd3X?1OThh7lw#BU6RE)zWgh(Ha|1an=@(qjo&~-?;Vok2m|f$9;EN&e!S?h_B8IXK63$b_%2nN3dk*_pG(|8nU1J2_(p^;zN+Jddnw)H^`K<GNFI@7-6R92_5cB={u@0E@MvyUvWH<-;;Fbegd4K(yLo&rO!Z8LTb^eXH|S(kkOh&l7{-iu1WMkbu@**?l&xM$ItXcKR-`KLp%WRf0;O~Z$F(TzI7Z4gU*rUDVtQB16Mo-(krLxgE;Wo<uimb68;VpiAtwn%f@%n%5K?uLXQ`7pgT=#^KG(wzH8`}g+RacpTVw1N`D9mzYIw-fB83N6^5%d`z<_aklCl;QW`wDeY!{5~rYSh=vV#R_Uo1obRrNc0RSC)3FK>k+!b`5GqiaRvKmyajf@x@bL)5Glf-M9E6|-mmkx!`Eaw~2rt{m6{XJK)p*_O#ny>t&1Hlt2Y&yggzQuDK^#RmY1ax}1Ca)A#6sO#b8tJ<P81fo`AEY3E2kE!G2r9BA=DDIm58o42_!HfVKDUvzGEHD;V)MGiu(E%qxE>2j)#uHQ{*XUAnokrL6mL$QYq7K0c0JiwOT1?H)L23hQoFXUuJ<E3;98lD#T^q}I5^12ZoMwcQX^>0}Y%KexVlSv{uz(d1Dt8(O%x_$ZiHVb<p=SKqXnAt>N(^?kd?&u6a6KL*)8bnqyEk6+?7=NL1q%>t)nmyTXr*8L_7%Fi!BkTt1c-L-%|=IC!xQWWtKG~Q^T0H$m~+t-0N5FXN5yZWNmV&&?ibY{U1irA0=(jAViYDBZ%k^IrfN`*>Tv)Ya;i9%-wK3^h8jA$lmp9<X&XTlK%+l*b~}Kn=@w&fZn}AG?;X;6#$Ezr1JN6K2vCYgDwCV-j+l0J8jLcF@BXHU_=Y(DpRw#tXuBOsn<TGbiMUH65_A`y;vFpIP#AS`llHjuy(Y<?9VqrXq<IlI&U3?Te8QzH$!)0~5nXP94f=remeAo((Iw^Otoe12&Hio8+7-Ds24XkAC-d|$QI<9Axg5oj>f>?43d~+KbRzH)Q&cRq;^LMC1jXb8X=PbdgFdW}x!^6J!g*ML2Vj1t*8psJUU2V(0V`I`*Zj~s--XOG%{9lbl7j3tVuYXT-s<5{#RJ?;B;{-aKcW+zO&v(iUft#e_2k7isOLyI6t3$f))`<E7zW1Un49=q)<JL`5<)`MegeOBS03*A(fdLm2wwkEjln7KX^;f+Scg0zGrDDtXoCRx?slDveQXC8^_nM|4AAQ1%ko(6f72u2zIcYBrqfzF{S)*rK?2zo{~_#xWO6=9+~Je72FPJnZ6k>R=zEwNWCH@u*)l#g3?9Ljq`VDjtq&wj5ms1=IDXQJ0KZQT(1WUuf<VUkCQRDK0_TZHLRd|G(Oc3aXoEyb%?s|!OyaK|E_pr-NL~9`+7+jGIQa5(uYX-T+ph;<?Et_m+G4Qy5~Cv;dh9`MEaP84J-<Y|EL_sI;_kob@1uko55a+V)LkX<XE+jF`&+iu06pINN`^Q6k~d3x^z><}K~I%NiAyfFHX-c2w{zb#-_6Lag;6v2GP0?ABDQ>W&!fpwcu5N?iFSq&*Dru<-_J<PV@RIV`isaAXu*=L4ee00dEy+j7v!u6w~bc4H?Y<NdbaJgiAU?+0oL#%fJ-pvmG`gXK%HXrzEy18wmn$04-G$#)@|Ng*dBehpj=)9hV@!Sltqjvh5DQ&qs?dfm>MfG!e<JE&<^gP4oe%2fb^qi_<?Pbk8W)z^wCtHVK{rI{NOdQ9l1=<^JI-YsC6J~Y+e+KJh#h}<tB-*;sU4_%ceqMeW;BZa1Ij06+dAgcdF6n@k=zODlD=_I__>hZOXL*ow{@XCduEH*YD}qa4ea{PyG$Mnj&^P7xY#tnLrB>lg>G!6fydlNgm`3;^1yNy2HqzhtY#2KUl<cyQ3($;gV4}VGTM+%qeqZGb9j$r8OZ&$g`PvXj$5cYwA;l%Lyj(0}N)VfKSlhRf<RRJE(pYvd<#AJb>rR=~1A`;PRw5(1Cf=s9=&%NyMT`!Ak44q%X|{izBd2xbm08gdCm{CXnUCZc!6SK*35b|JOlhlYmA1cNVInp?R>nA@8lR0pbba4a7YfqYiW|Jl~ZstCMWNsn2=IGkIX+YY*XV2um3PPC-%wY+}N&Vd5%C@F$yN7POl6J$4cb8_JwfUiA~MM+-5hv&85j-Z<D1kL*uKR@xA;VOk`%r4n=^wD&Y*+wTYb+u8_^760bO@H)s>!8O%cv3}oW)5933MAGD2vYYJ|VH(y1B`yz{O-<Ofkl$(=qGDsqLk>K+5%{v-hWXI~1db$UHsZ!y>|XedK*9KP!8eyIJ#pf#zFVTQEs6Kd;&fUiEan%7`k<%QUtnXWTI+wftym&*V@WFw&DUF4{`uC)G~WSM82Z%z3mo%aaG>F0WW*p-G_M<zW|2Kl%q!y?kubSI&YB)iYa+HdS2^g8vW0#DlqNzq@@;E?{0?|VeZi>v&7IiF;f)9{-Hw$1S$VVS1C~qxX<JyM@t6&?32B*|>W-_>Xgpwoj(EW|0>{0oZfMGOPs{QMC}D_4MK~<f{OjEa*{qXODNz_6a4gDtpYl};`CTx=Bd7O(-Oe98r@O&k?<GihGbClZ;qIEFEW$Bx?nxm!aj7#mBJNy3MySIlPIuD93G`Mm{OFaV0wt!zN%AD+W&_IBX2YMw8{XoJZ>RSs3Ye3I>EmGueajVPXw%hI$O9KzLaobws-jr^<r8>O)dQ^x>+avLC<g-1!1{>x8P`-EH3^u{e}CpsB!k_2=t?SGar30k@Qv*m_|}Ahzw>(uJz9(PB0_Ca3bR+Z$Z<Cj)0!asHTH>1coq_pm9&V?lEn#ZRf#Kns}Sal_eBQO{TR4*B&M}V$UQFu_qVJz=LRR)3MwE@;;q&9#<13E`Gi}l3aCW10uZbIBmz=GE-x){7^IJ@9Nmx-dr057<Al-eSQ;bq3={eQg7Xi+jz7TZ#EW>%^z{QkQsJ>K6Em5Ma6tKbU}{YFT7dILr+LCOaOHQC#86eK^`O*t7pcb0|0nE)q=c`af%F5Kg6Yhw#LHa{4&WAD2?}U@O#|)b^*o7jTW*0N7?((i{E5{8K)8xuO>odUfgh#VA#mv=6jwI0+8bm0MbJ>z0dy-bRsGF_hn|x0E&C#zD!>bBkn$~9hWTJ+lDgnCa_Gekx1AS)c~3=^$vvaW2J=XE1bhJ5eOFA+$(jcFJZubAVuz)1gX}_*g-dV&@;o?1`m|=soV+P+8YQ88>fu_dZu+9_V>bw=6w&3rFhMsnY#9PLumz+S*=*PHsCniLOD}(H%4)S0ti8GEI0ndbBOoLSiZ^&XCq$3jkW`MofSr{@<P#II&C0!*&aARe-E<|pa|HhtqA9weEnfnA?v@KH%6@hWIY(4C*2&d|m0d>;5xrhMK`;`+ci*{zA_`29fEkq2dxz2tAR1g<rR>ZJK#>c9c@lgIjkY9Qe6-PI#Ca}JE1B&)X|K6t-R8m%Hv_dtfS3W=Sc(K^#H%XPY%I0Nm$OnxE*g!km!Y?Qc>m~wt!=ZU&J>oJYwOmx+1ePzC3(J<h;d>l;{cN*$^-bI>eM}hfv-t~lNYed6#=+VZr)otrD-e_=6iyY7D>8j%QO^mo-5{BdxSCHn$q-<T}M&jjFpZ)L$y9)dPV^4yX#aBE}-z~#AEdAin6+l__7+RWStS2t_g`JnAF59e^=GZ=lXqY?*08s8ehOpClHnWLrbI_^kOf->BGeW23@Jm)^&MR$aVe)=D7+Sp!8HR1x_KY#O(t#Ein;;qplR;m;n!XJ@ECU9t_r0IDnyN%R2>v5<1)k&QQo_$Sd~pYd2?wkvT|(ZSLcQPF44&x!3CgRY58PTxxFx&l(l;_d=Z!Vx5F#WJ~s%6187Zto}r`o;w8>A)97ZC&c6)zKOS~<s`J1%9AdwZ4&p0fWH2h-vE@2w6#RaTFzC%RR#Uyr!-0etLWK_A3q4M0cZ7<<%gcbbPB{91Kt7u`?*o;`{0QTaGuNso$$PUwAXoVJfkEBF@;cND~U(T>HI8QLPWD9cA%jdC2_(nt$vKUUW_7fXT5>ivm_hxahn26tA;gdP(C?u1v03*5csjj?|+Qfj=R?-CRBf}!~+)bu5>h>q20>!p<0t{E!f*5>NkwJ;0o@hww%*7up|M04}yFp9UaE8SvxFH3G9QzLixzVP=S_!gMh{J`#Uxgv-js&#I1X481%9+neimJjw4Qj(lQ|ue5_fl30#~Am~uSNb<qo~AqlEbDhrywDbBdhch$$C7D!HL`~$Y(s-+G59m1Qq<%Wz+#8v(zAEpj=@^f=JM`ErkX=E=;T(yzIud1o$Y1r>ubEp@qzxj`60Ba_Pm#OhKB+d4H@W8fR@fD7yEvz{3-7zR24Hl_%o67!1wPPl+FgIqPevufa6muo4@$KZjO13W_6*NhKH_yFL9rNBNNvGjL=A{M&>U8Ie!4;w}G+OCfR5+a2G(j3$sazP^&H5{l6QtuhJlE6wyPI=*yP6KG0YEd&=>}g?44GPjk~Sof)Y~d-C~c(!o!RL54aqzYj+i$*9G*l<dA^22cTLiVKhCQsnFX4ECMH#TMS(>P3E&P3kE{FJA@SFXBIugb_&HygqaC8wNGkN0J*dCQi;l2_xof^dTxq@9`KRW`LjlycaGV+?1fQmg?v_36^kG-+_L-)#8)dXmz?g8lzlqTj;xXBeA_?(gE8Q_)YDl9L${-{o4#~h=E4j|12+9}`tEW*eb#WcK<h@4)88#;v>VIak9Fny<B@S23dxEECz$*>tkW8QSlln0Ed`6V?k&48-9zlq>6d>XS(9XdrPo1Z_@RAZ`fOA54G_~MnT-kz$GgxEdN=_nq9-?19fXhy`R>AUSd7_}8G$sP^#PX!)iwm)XM4Sum$1vS?Wm>{ty#}iUv<n;y$AAC3UlUSV_H*($=E5}<!2S^269)AX$ON}@i~sPRP_Fg478XVYB3<OS{#;1->u$gJ?NAACBKmz@jl?>SPOE-DtMephgBp&CkT`1izInOYHP5lccZxu(mxx2@4@Z?jD6Mzd&6bcSkTA%S2<z|W4By{ij?d5g?BKaTFwEy|;#KkEGNy1Sr=Hh4rXr|Jm<e0lx=~v=QU>v=aHjhor|s7Z%p60*Q8|JB^9##s@*@4m)1UXSQ3!#DjFtPzF8YDDrlAj#0h=dxYoXzAP16BOBolII6}h0Y4Y0z2<Rr}h;Na$ZV^$jHUNSm#v%i@QktYfgvQP}uCa0kkzb-6_T39g8OgX$98-fmptH*AgSbwl+_A05B<D81waSf^f>weQ(vmxnXW#eaYncwdni73ZUfHMwdq(2_NV9EOiqzKqR-z;*o<f}*ubQQoQ8Zn9DGCQZzMKyNEvFzp&kc(+(Y=^dNR}pl)ZzS2uG3qu$sfn#f{%^dLeH*GFR3J(|d-o#nHn?XLg4nf*P@=#@2)%XNMV*?ex^q2C3d!PGwYEhk&9n>TS}Du|X}R##uI{%xk*1nA=jua>Sh2wPbY%js7-AWlpEx*R5EJscn#A)dhn9%2u~wB4YNG)BL9_T2FqXMXZ;WHtS*WYZ=tbB_d0fGxt-4_M3_MvXv~UEoYrZO?tl$fTAoy5n1kU$QN%sa>TFIrnwM4Y1R4CL@o>BF7-%X5u07W9Tg60Jldt_T@dJ}Ck<-OQDJ_sz^z-yQ)zp8dLhby4UhE2ta{Y={N(dp7mN8dxTQY%hwVRMogiO8g1(=LGwF(j4CN@Q`dUsg7jNs+teovu0Bn;{Jo2ltkSb}kZinUAeFZjYj%H{z~~W8xL*A8Y{b32`67w^5mC#MI8448Q<F2n_azvX7FgymPqP(vo*Bn!jB+)+QH=?0!BdtBgQYJ&4x}oLaiTUBFTwMZFM@E8TZO5;?Hs^C0MF9vUvRj&Sry89X_C7M(<Z1O{qr1P)tZeAU;SRC7e}pkB%_IUa>R@PJo{t8J!pK!-jYfDct#p{N^EdPVI_8ys>o=|DW&xO~JlmMdBBrz$WJYxnq$i>(}8!`Rc$Sx_GP&Yd4>A=p?tz-VIOAslMvqnj8=+8sC(g7g2}lI?;dGcoYi91b4QA;BldtKdu(-#iNzR(A$%Ega#JE~QC=7Df3wb2Si3iHi8<9q2t-sqDsxp&>sk_3ft`KIgd4eH6U{Z{~|L7L<Qne%)r!O-s_mq(5?JDo3LXYhFbr3(VT1bYONBVwn_%dwW@bsS07uI*+{jkYovQUjQ<&M{{6`4nrWKi(oiL-v>V@0uGSqw%OGLx5%?^El&^afa(+LvGt4V@RNsd_BSVPMlNF=<$+C{wpR0+WEg8kT3SgQ^K~7<6DAU;_)*X?kgl7R=jle{q$`-Fx&Uw5<#*E6nw^;&CSg2r9`s#wlBJ)lFL?w<Q)H3=IO$sX%COabfc9c*NS9zwhstOtW*&(ZwVbG}l)I&L%P7+DHq6VBEmj-GCbE;`F|hVA|5Z=WbHzmM|4PS=Gx*r>Sf9~;J4MY(WcY(CjhUvjqtM`>NcY>@Fr|=d8iSMofp>^g2X01jDH3;S48sCTEvBRQ*0zYIMKnZiz}dP~M=~|6ySZGwkTI)YLH!o$gjSw_6aW@ZQ5a|DcM*it=)Hdi!ZxxXf-a&D_ueOaQ*k~p&yt)u8j+Mez-YgYsrIr%gKkwIPL@B~V0zNrgpW^iJmdb-v#ho3o$5r}tiy_pnQ?6xL28vIbFA>aYP45}OlUcv*eJsVofNDfufrYWoiTAG7htf$z%?4=1PTosUGdwn&em(_-4kbo57M&Y>YB9Ac@dVqtwg7PhnyPCRVbGQFCn=ChbjbZhcZT5NGR5Gk-dw*=9<hZdp7%R<pMr`WYc*bby7dam#Q$)$HRjJTK+N%KPVn+J?q2;ey~&1h7l)oBxF*|ff$+F!5|_%R;1jxs;tu0n~KVr5`xz-&F56zmi+vJ=lA@S8`w{YsK7UsUrii~VI<uSF?HYP!x6v_3P5EJZHSMbjv%p{$0};>giFPS+ij=6v8^Gja#tRfi*S^i(u*5xpF%*-7nI@Lft2{%W?}LX7Im=bkfG(FD-FV^#Dpf4QqkG)Wxsvhj8+3&f@slfD^#546P$(d09%SQaM3cTDRnI+lboN_g134d;<jW05@n8`S0*M=<FqJ*q`dkcV81jI&C|2?Ow9yI3!hDMY4wYEBFw+;Eu!Pn*`JdRj<7j$R8k|5LpdfrJiQ7ccR)PGhH#zNw1YsOlVY$Reqwc3jGAI`MX_Mg_tB3<+w%aL82t`7SWkSe=zvUpmR13a(RK+&WfBndIk)ba?$)1$0xl8tG5%d!30b53galsw`uE!S$F6u-U07ZKNba5$thfgMb>gn44r@OkSJ;?P67fCVyc|)H%8qLQvQp~~Ck2t6yAxrE0`|lOziMAdOq?=m>0L{auVnZqD=Ng`Ima_SArMNwLZz5P1Th#~AT0#x<g@^jV)A|Vhe<7CuD!@`>pw%DI2HY=PezPR@<{ge&vr%8J?xv1tvM!COjD?s5b3y4e`mHDRtWTBKTMm8FY`->C@(dix5ij%rd>F;J<VM7+-zsG)BHv-k~VMUQRY`i_pEkqgx+Le%(CpViAqYaYhxpIP&sfjl>aUU<~~yZpaByfPVFvMacb@H*5A5H9S?J<vQFBZuKriJxkMQpv<HO)N5@Q{iV-c9%l5eu)y;W=uAt~}+t#=LISoG!J=YioN;h98R=QPM9tss}5T=`kML;nQP7I6I?s#0jfvHPF(pHrA4>|wDV#hoAX@-k2xUK76So|SKfDXnHrm5Ya{n2)VkRp^G3Y(FAUCR6)Ll3xyu}U2=6UL$bu}RAkH45h4g+c>%K~g3MREO-4hK~{ng@D!u@Ty|S0+bAwHe{0uJ=zcn<^WP7J<|xTB4Ij5td;x8Hdp&GlPs#UZA&E<`68*^0$T*M_tc`3$*aclF0=59zqxz74_{87zxv{$`0JEzDTW)}=}4BapY1YPN<C_n(0{vUN`|*-1HO$np^|XrVmC^%ebF~7vZIH^phpmG0O-t311U6!Il%zG{vVXwr|+UfMV#0Qxrw71qn@k&wd;RXu-80KAsVRY*3`%kO0Meu;LSk8APt`-T7%0L|HR4Iczf`lO<Sr{L7O;uSy}iScassb0-N5ehVqk#fR|)i=deQq`)Kyg!rxnv?;S2hGHBV;+%+NM`6K@PGAR~OmhR&>Z1@rbzLzU0aSTHZ(CK4_#@^@Sp@aj$<A|uP8Brw+K(1dtUX{fxNNJOQxn&^)1b{_SXkAQlGwQ7gf|y(myKariuwF45=|L2n$1$di8n1?e1%gzW-s9R2m@{Oe2ub=iVvkC{yTmEtj|F5I1o&Xm|Gh6L{@PI{9DkB*OnAL1QjZB~pxN<u)&eOn!pG(cxnDytxkS$FP^mN4P_#QUnUow@$jT#$4u#+u7D6hun3#bLu{Kw+hpz96qUXK!@ZoRec@5G66GK)@fmWzYkm-t%3E$)E%sj8qt|kqhg!!mi+#B%K_0Ugc-Qy=u1&^Tv$EVU)D%2OS)dC@e2O_6>o#yoTf9zr-ZW@$c)UuS&=B*Y3L$KwO-2|@h%}8w1ykMPFc228n)0Wpoi@ILT-v|eS9%C?`fDGZ0Hqrm%_-=QYSC16-XHOmTXu;;gmJM|{sgpOn@k;Eez8&}qO1#GQE5~8;jFon7AbI-bkOE7+ey3EnH>ed5VzLcEE_?CgNs~ztP$y@MrsY3+oG-5QoMU&}&Kfd$B$CN)aYRhL{I70~K$Qe?W<mrFGht}4jb>-(njE1?%R8bYP%C>r-jl_XuPKqe5KTaw_l4%?mahc4#pu047F);kk`=6BpDLs#Nz*!qenM$mFz1|27)`oPfW>b&DglW|aje1><ce;4JhLzg5fre}A>(U%)}bi{CxClFGDYQ)2nD?YP3Nc{yd(E2=l@wI9xQQhqECAS<)2(dq;;0|JfNgHrUfhN{^?;_iNSC0G9K$r$?uH{h9R~-bb5V6-cT}R8vf^d8qHNG=XP+dLfKK+Tm`9Up6D(a0tE&&(XA>7B@Bp?SRr^}9Qn!Fr<DHbiaIesZWA$4ffIjbw-3umIU8Q7O03a?{&lkXnYk=Mgy~5UuL3rF?Xf1sVa$!?JT^farfa)o7|9iap{qOrne9&(BcRT|T`%SbF=n*0q-FEyNSv4U1akpDB>H#`(7VU^CdggDy}6<8KhlJY7mr?yQ@6A*mS$mRi1=$3T8_FiJ%Ru|k1q?DCDSbx_vs)zgnv3~L8CT`P)+8>S`K6h)yimuI_HK`fw{{H{s=@bIbvWV2M67RkET>mz{2CrQQAfz(90UC^&%HOwGhDK3xV$#0_I&J0;Exq86T$vp+v^)dXQaF!*^`@r%xH9EI+kMaHb|{Ge(ih`+0&W<b5HNqp<oqI0)8gvhbA^cfeyA8<5#f5(~#vLHQTssNkc~0EzThaE|+^N-LyBJrRlu+=EJME1?)(=ZTN3mf2WT3Lc%@n<fr?WuH-k4eS2B;f7PAHR`4Zi1CuxBELZ2ZRpI~$>JXrYV_h<YB6Ih&tU8d0vj*RM6+Ff*AT$V^cr1;jgLvKwqR&%^zB~g0_6oFn7KpbZ6sb!q;|YM%C)m?F%-bdqpI=wUdEbbOsh3^z_gA)?0_Tj*9Un>$)+eJjvDMQB%?BjZrSmy0uM~pf{v%E49_T!m@y~@%>!Gw0!^0>NUsNeMdEVCP-6g21*Kr(PbYV<P!W7gGS1w~QmOY8d8WzFyQ~ygXwaKZ3T)VGVBL`il@GuDRT=j=l2Nb7wpfq65Q=$+CklXhd3Um5)!@2CQr~7#!3xZ~MMd{%c848RAZat}e3NWr30IvUGXR`~k`>!jN=yKnX>3|JC&1TB0FG%(CXiFPYLhJ>%GsE_dH*ZxPa4?@7%46-9c%uEAr#pN`$b)701;S^NNu^fE_>FgsG3kSCw#8%^JXAs^zy1PYd4?7x?=H}RS~#4w<9#hU37>|(x|60hK1NQX#_)Dm@W<*v=Jf%=#?<Dt}LD~bGnz$si%bIz!0nzmkCx@s+_A{EzuLL>MxBft?2z%sD??=upww`9=&cho$BJV)`M<+eMYG><W_9-7e4CU3IlW#hAXN<XJd6$^2erra_|@P`K@2Q3n2Kp%_!zNBPIlV7DRqc^9N+Zk{K8XQJ=`*)!7uJliYdO1J)>vjgQWT02nX-`bNh~d{mtUVL(QT^-^hvUKWDBbZeUg?#yjTKwff+GF24cr9XfER2|F|T>khYq|qC@O8%p=5Ta6UFBPgO1JyMkKp?FFACWZ|KLB3;HgvN^YXvI=q#^NHTolbhGI)QefT4E;bN=H(hj6uQe-{CCkOoZ+{{~$HQ#T&(U)=wlG^cuB{@q|p(<w{npzr@_%u72Huk|Jt@!<PbJbr&l|JOELxNvpv&B7A8oX1n(Hjai-Uz3tNzx*LO3=1{MJUHZH>~$z#_|r#EF}K6)xfT}m_2*sg)WZ_^3RDPRco32UVPXb-^E5;fx`Y=J#X<57af=EluDlf=Py<wr0)*!xxuq;vHGHNmQUx{)cZySrLdpfxT+>f-(d(;Zgd{=%N@3@*Mb!m;@Op*SkU9oLJIjFQmZHauwJkL0M}E@r{-YP!%^jgo3_FJM7Zvm>mywEp&`!R6f+eIAFE<#6-O{>-Gs;kHE{avM;(!^dQ68hVJBpQxy+m|$L#IagMX4?tu*=h^lzO+7xnH!w=(w5H^Ri`@X5@d&b$f|M+9DuhJw3-OBmWia4tl)!)s$P9>|ys9o!lkhG=?8b3wSRLhz1dBT@cVXCoq8;y$6v%1Yr~dzq>>v5@-E~P|GoO@Nr61>OQWWx}&M{2w%7<2WtUzmMXN7;d*1C(BM38OF36Y+2XUn*W{;Y9@VTuTruM<NmW(_=W{rO7VHsy2`o46_ZXso>fJ1m3-i1k2{uImyo@%{B+A#;ZX9EhDT`aVi;pPp<gv`QxC_9K!!fr7YF5`R1s-9i34A)y;6?x+7g?t@&l&hbo1dB@VWy+gq_>}^;8>_zNyb|6fZ4OF6TEG;WokrT*hVKXr){Hny$$~w>n}@56nRK;076Ob+CYLSR1)#S;25S1f|>h^0><mKlbGDKQSkkefc9rH)-!vQ2JtBYB(j~aFOmq;*e$4e3p*J5{alFcS^tDkPvL+r<qw}>w0BR8^1wW#O^<CiYae3I)YDtCy_^APx>jQ{NJ(zms`s8k%h9!t0DM8-66P@XEX6IMd0Y>Ok>Bvb2A)%Wtaqc-ez4@s5SZ`)vW#PZHH%(7v$qJo$HdE3r1<(~iYOpcK!2%@UtDxE^iG&J@;X2dCrNMzI<L-4_>XnV3<1_r>C+pjL=H`mlpi!H!Brz%`2NimYZ9r?vBqd^k}N(*b^31x_9;^7r8uAu5;f@9AxMJ(bZ&>dP*t2oZ1KZlKTn!2hm0<e|A<DZc@po*T0?p9iKItvH~(LofTwyV18~O$Evr^WbN>f<N-=~KwpFBXxI8~St0^=X$;oyJfZgrz8Sf|iyTCYs(!fmfc06Yn*&e_JarrzZq)F@ECaE1aWVVhJ;{dEY3hHB~{0J0;w5@iO_?jK52+K`BWfU;|T12d!d*zG*j=2_^9CW=FsSa1igasQAaDjk$TSJ=Pvb(E0IK>HKW{i(dJ(-bJ39_9$q4oftC3~t*04xOBm#1F>B#Cmk*7J`+C>|&*o9t%IE@74@;pXEB27(JLk}k;}Z(XJ>H1dDBT<-K_*0z;i%e|K+ek5cN8o|es`jtf#16IK7UO2E=Vu;GD_}s>!x;CEOKJ+IBTA{$^(LuU{VY0aEYZ>6NivM0|9-${cyQr5UFQDsmQX7m3Ciu-K&^yaPqehteyQw@pugc?W3UoyKaMDuf&z4*RS1Mqelx8>VNi3{Q;J&S7!)T^SP6?h(Ag}ac)s6utPZM1H<^S?di{k*Rgxwb&w38)SGOJ##HdhDRVv~D9l_+M9`&r@U(6b5-gGD+2;*EjQQbdLL{@_v;AOC3>COnEF$-p=6vJN2DpaC04E`>3v%4$g?v?O*kCh0eIp~!w>%Xjz_vU+LHlofnC>`w{3Y>+2jhFU4*0GE0ZNbKKAJ+K*ejNn?z{aDA8+)Of`L5pinA80vl6%y^Ofq-t*IE_w1;c!hFfWF=v>#PAh_I={)U*2@TH4YT=$L^J$0bW{GU>9{b>31S_EHT3v+Y4>30D|(kg|Bywt+0sW&JxvhUWVC^=-6oyKuu=iF^_`p&MJ5CjzQ`2FjDBjs`>?oF;GtuIan03jIvgmK}P{IP~*b@NqDqP!!TEQIa&o3CQ}2*lMHb|=1hMQ?i3~*8dyaJ5$!(9Ko(4nK{QNz=bJ5AZS&L)pXuUb+2;%<qj`V6GG2V9?-5*gy`Tp*<IBhGN$r>Iurp-qS{@|QorJ*N#bN~SK-(ImKhBX=Ku@#fXh)1}CzQTvnBi|E3V(@MpUv@rzC@l_##Q%v3R(}1+gf4J?sv{@((>^^oI3D3r?Fw;n;1t8PaJDqJkTLUcQ>Bvax<43y1LjTU=3XiV`G(>Rk&-m_dx#>@a8b0ipfN@6|03Shib2d_JgiZZWXq;1b)Ro;OXs3V3d&pH-g)`gh5=r9zJ)5ozRooJn|3gojZ}_FK|4iK$}v*Vg{V1D(V1ab<MI7=hLtDDdIZl)2hHLyu%1|Y)r{vy?TH`Sjy$T1F+y*MLi==L40Je<_pxUZj<)wz-CcS&fAHBB=-WNh&0x7FN{wbwc!_Rjg3aDUT*JsW#O~}2mqGR<*=Nki=icd3b~74ohi=BpU{-#uGT&p+WEHFa3_wVa<qOBVwl#z$+0Y5Cdbm1;Z5bZa=#{!ypS3cR!z^~$Y++~6-=+OmWfAWv&hco){GhsK$ju9x&g7#kCXf9-&UpxO@7r1Ec3*GeI#qAV}k1yNgxIh^xCV5CWJIAX<0a!<OVU&j<_xUlsJ6jbyV!`;6R{#h_5^A%+a|W$}n5ev|dq8p1N@$f<7y2L@wjmw4f8UpdrMDyc`%AH>o5qJ(SUB(z8qM1${M0($=?%MXWwNcEOX;{gJAFN0j3$KJk1<{ShB$`f_5$ulR933o+6hh5t0itz5|;0ytE)aaqXkdI1OGj7<gH4^B)=kL(c@eSRNL5+PN?zJhbgG^jBbkhadEODo(M$wJ7+g3nO^&M^{5m$VX4T&P!jXumq1!IZLHGxY1^ooAnnLJU+;sAfu-ZfqF>^mGi}rMoDBjhnFPD_n4(nWRmIK}q4bvla`&m!wu?G0^qU<l68aQ`J9=Hx1Asgd{i40-iO*Uux0L(AG|IHSa64v{u8!Z2FPBJ48dXYyh1tDLsXny%~s*+|p<-Uh^jG|4wTUr;k=)B}J-ffSnl;x@cn*{ly(Fuy6+*$PMIPRRQ6+I;%P7h{zql#zQOT&B`1of+CA#t+*xd>qlDAkO+s``l49(Ng3!S$B1#ed;|GX+}?OCkK&~!$sPw$`uh&%^YBj+X*fLhn-d=h3gHjxBkmx!_lWsfYA4@J<L&;W)I5dwgws(_8E2!m<qeYfooa*R>2;N1fL;PqTL=uM#>ZK!HiC5{7+oMzD2rXoDsj6AqG|7MLAzwl>a&S21dD_rtGIuh@R6H4*$6>bZDmX_<DkxGC{Uj%q1bA7jAIquf1Cxu2BF|YR^~S3`u||CRio(?(CPP&T=eh3hH?J=k=4R??-j#t{dxEZC)kkypc;%=PYT>_{AGigE9~vXT+^w^C&4ivEsiw(7coRJuXLs+8lLnusMS8+Z-ccHbWap`Z$!Mk1k#YMuH0q~?B<-`2pUb2_Jij_=4#&eo_7;Q-8z^t2<n5f7SHq*mUqxf1Qis*o`23ENnWNbvuHs?wB)ZlK>&l!qlK2|unac`9`kEOcL-YHByp8Tskhpy{*n~a(+&xNNfl6Q=h8nC`)qm91H<g(jXAH3ELK(xSzd}pG}TmW?56%%#k%io-9=G9DXDSz@Fdb7Ko|4+Ilo&92ldO_-4{}}@>tSa@15wZd2xuU1GAvf&Z%jh4Y(>5Kvu+^#-&2U+G$0P7Y`=Jwtj5iUru>1TH41D13U|d6l^-Jy7Lx^#rGG&AdUS-aq?OPr9xMgDXVl<c@sbpnxET54tYq-23tLIj1p6+<843Z7RAlD-Sj<<a8+O9kaIZG$4>HGZ!684AvIPCL2dIduk)l*pREP`Vm=TY6%m<8S*nrxOXyTcU7tY?)2GhT3q*S`mpC18T?-~zY0B}mfL=FgZA1P{={fDY+!&eu&U26R4pX71s~)q=+iZ24hQ->th3wR^>-*p3`~teWnRk*+P7VXDHmRbT@=82QFBDeL-R%n4v5}xB@jAd63dNZ(;5vCfmE5(Z(f+-7LcF3zXs|`~5ac;gsXJzZEGo!w5{J=Kih4-nJd6cp#9P1vYpO|c3%kq`oh!N<NtALK+5nSaOcm~yz=4SRb~3Z1W@M{;(A;b|0g8Zh?wR;5FinZRNpu{JTU|({Jf-gnJFZzxF32;8m@{ngqg<8e6pY0D5YeGef+V+>QloQ`+!3mXo3($zSF*{E2o@45aQYROR{T%igX~rUa7b0HX7H={+aDASn(rvRT?QT=!g-)px@wjD!rOuB-{d{57hH0nx$_(po(ng1DXM^#E(tQMR2iQ-ndJ>?ky5*j1NBih7B@PM6;O6l3UQ9-ZpcOEYYnc!lwEI)G`l)rqk)J9*0-NQhcMPo3#cnDm}l~KqTvpdnR7oyV!FsFeUuQv2u<#ot@MrHK#K1gwmr7D>v7!e5J*iWLdc~pCunXbw6^FLBCjDnzE$D@gI24M$^Mz<%H$mU{aJraODfzCgfXcwtgg3EMkyL4zA9iKUz7A;?1{b_+Yzp6hCNz3Tre<X7IWKBPV+F7@sg?D8erxxmeaioh4l!Dxfd&#ty1q1Mjz{O`U(GnEkkBuU4V!7M1Nq8)<kLbwW)j>;z6c0sts0)y?}1!a7@iV@B-_3Os?YCCWvgsqzx|1|Ly<^{L^@o{Vo`&g$i_CBPLWFbpar6NxT=V$*Mlo<9<Rt1V73yL!srh^i4I~R8XhI?lg#Ze$u)?U8QcOWO=H4ZVOyv#YfmW;<1dRYIFUaN#?_-F<U`F_tCw;sC{n_$Z4Q&-N63_01cTV0JMF9Qqzo%%A|o}k87hK7;{8PQNN3(#A?M)f|?<4FrBGuQnA<2+7T)%NPvIh%_fv}&a=@DcgJfQ8ed8|z)n`&E2=pz-I^3S^jvkMk_+qfL?aV>Shud(b#DP`(>&V`P6kUmU1~1|+dUXZH@qkr>!xsS^1(<>Q%qev@b0Ju3erw>??-<$SY~U*i?=nc2why2-7pC0ltO;W3&eFsnnb1Vz^W-JMaaw3b}iK1yn_3opi^)Qa#A2QeiJ!ACzzvQMD^k@kox~hAa*VHAb@SJAKb4<kVO&`94aaM#M+Y_tkAIxAU#^pA%9qjwvAxNoIYt4L#ttL-n>MIIkpU*YwuLM0>+h$QRMD#+BUetfD1$e>c<HgY$zA!IH)s<#Stuo&n5i~!j8clA0L+>JGx8Cd(Q0JXk}w0%{JHBRmOneR4hC!ZJ-)lN!RaFALG0Vz1wFq5a(gL*dbVZ0oQ7ntU8TA4C`2aDq8XJ?)Zk{VYZSMdKc@IV2;TwBM8>C6YnG{ygL*oK}E9Yx>d3R6eP?UDg$nZv)_`7(3MDF{(VUs^jK5+G+@G6irq%l)vU)hE0SABO?Z-shQty&Y2I2S`BBIIjf?<aN5mwr?3iJ8b}8;-HLJtUFTZ&rH%JfIVvVy(iSIBUnTW!N5)ytZ2MgTK(2^&R_;;Y2fZ!Ajbp;FF<6B>j`I}I=JcHiEUySqGw-{6LiCYFGkZ{?efP+MZ#EpyPaCIbgo=nW->_HniY?GaY(VEPw#87e*8a6{HZS9D#`GE^12&Wli<Y*t4s!*<n1>R0_735r~lpIP3w~pS*77UtUn$bhM%@~&CKfwYKLWWQ_Gtnu`O}^2B=+(C$phVk-ktY+5s|5aQ4h|r24^o_C3O#56)~Z(FO4$Pf2HM3a-2<K;NOB6yq_m1j*FIELc?OtqutTpxpFri6pRM@D!@1sC4_Et+n{aj#6^tUfG-K!!SETK-+y=t<w+;Q-tk{mimclM;>fs6jmzVMcRY^AQtQQCLlk9E~;Y_vCL<_7X(hg%ikSHMlGZLW1Pg>F|SGG6rH=)=yL&C#eC;roU?xV_>HW_>~pJ%{#%=-ZCyXy!FNKlRLX|cr(Y_%@h56|wS9s^(=Ei$qJ<AmMAgZM(eJocGwmQ~Z%7FK?SPOiEHpCZLNTu<wBua3i-g*+oVWqlBmnsUaIdn}VxZU;PIVMZT;s9tHv+-qq;k{)GZosC;j00~Jst=o8AM872YyYuCZPXj(KCVEw=^CD?NJdMs5OX$k-h*M(E0Kx`#5qAK><tZxb=NuxeV?&$>cb?K6?J3lvoo!lHs;0kk3y4Q+%|a+bI<Lv*x^Q92Uj*5BmZ6~)C8tGPVRbz-#q^p;TiP9s60P^kew%xvxV&8bfqTz5+s;eHIB%makOI^mz_O|(1lM!-wxQZz^QTHUUTK(pbklc-17(-1ARDj;F#L%)Ds$tr>^*Z-TqTXGTo9py+J%R=hZ{^lkP5W^sN1+tl9|Ul49P7NcUI^FXackhNY7{BzoV@Vd|ZIDEEVB^#3Jy9g^El*g;B{pxNK)zwI#T(&Bt1b;}<Go1MB^OJpX`xEepaCb@}Vr_U=u*PS5B`zdTzcA$?}Dd0KQ$ki8=+i&roYNj7s8kh0)xj$<}R8w9P!39n;Wv+G_5&UltG|Dvu`lRY(wxCR36ot3IZ8&t}a_?S?*`C~*k)I!lUY&d`g1z_^oDXh;`F+<@)=v>i;MnPWrYKvo^{bF0hr4G#Ti<ueaV#EX4v=Rk8H@QS4JjsbrrYgnZp}KeT?`SK6jM&uPccavUZ0d15)gS`NHAs&RS(!|}5_$(0T1gH`_$yLZTB5G4{)1vNM!(TQU}Dr(P_mYa-~z<kUW8^1!;D7hK3g;9w^yji$3Vp*qW^ca5GPhmLw5qWDV(8kqPf<J&kzP~509;wXhm>0Op3zb%r%Ik5f(VRLC-nW(p0hD#VDCy9XK@J>P;DI|IrUY=x4I#hz$;=@ZGyFTzcu_9mR08;D1N$zfRj#k8ovg$~|8RQlP=EV+#rjR;)G7b+-DL4>bX<5*0^t`A@u`LD_&}Iz;!>t_`zg&QGUuR1gd@F9_+df8=;i#R=d3sLs_5t4i@w?gFW+Gi>-6-t_=n;;yX~D_bk-+n^=WCFRWKrLuof4-m>2*TUHOCBc-RoMaX&DL|yPi$QU<y<o0Ts1h2$nMjV$4onOVChSm2)u7nV=Sk2Z#2^Fp_Cm<;=s$D%SX$IZ`Os^5q>Y4z58i(3QQ+TGOv;r!LH+Kerf5hG`D}26)+o+iD{hN6$KlKGTdy#j_^}$KaR5<KZ1h2Zz0rQ~YoZ|g7^)EF@bE(RK3af4Bh{FH?V3%2NiUA^|CltU|LifuU;UUqAYow0LYa^ZvPE>h?9%8W!F9jHkK;#Fu%CN^wJ6%#;da%F!#;O!npLoR^(S_KB+)`zxA|ACS9spQXMa^>kT4&?MRTk81mfJosmxX}HWJ1(V9dA5fSthMU&3F-ADWCrh;484LY%O+Wmem?r$m?Q3bmNa?^#$?3&>8~lY8UKpPnEkxos#eb`#iQOBd!GvZp%xkP%FzvHkNp9>2@Vmk_ZAgqMfMU2`p&o@cNcn{er-z$S+rWc8-tkbm#VCJORnxdwR1<^Xl~!&v*>otp|MPeehTF5&o?h0eXjqOF6+>dd0c`GY{8J#RGsA=CRSgGStj{g}X4xB<DrzsFBIFV6BkpRJqxj@ZKQ;)H2FD^kZ#*Aa=)09h<4EqWY+ZkfpQObrWn(K*DooITE0g>4$5Ig5FJBkF)bMJg5Qd&ER~Du_MqPn6Yh4TbIrZ=Nx0p>2Grpz;Zl2+u~!YoY8ISvHgeZ|ZoGq8xJQry`>oI5Cbj9zI6^rLiQW6Ei#tZj&E!ul=xYfquNd0QH}*x9{z*mx#RPXhi6w{FvFn&AJyV<peVf9@~|{Lq7Zr<3Z9({Obu%wbdXBuc&RrV{fP|zX3Ba>-=HdlZ?44AOkzaH^5;lXQ4BxRqkwy`w$IpvMQHkkQ#AER|Si07+1$tj5yez6qicmy(yOhqjUmY#+0N4%8!XO2evYs(Ww^<8AJ!P<=DgQ8Ac4Xg~z{5_aO=bIJu7_<5G2WTZE#W_f)xuL~zZ?&=_k7a@OmFQ2s{z>m>$-x_Q@zt85d&Hle75tJ_iN^EI=h-*(huC}ODi#iXpCRk%`L5(s8`9|b*KufM-f$B!7(b_7<7ddK84REj8KJ>qZ`V@c!8v!$67XYm*aRO#m)%(w?QCoUXU5JpS6-TXr<azjw9Qws9>2ys8Wf7UrZwEAw4LUC%&Mj<z%wWV(kwbl-KwoSC)`VqZfJ|B+KD?0fK`cChB)75a+xk<Fa_*kR+lDUa(3}=UNt*xTk!P_5q%!f-}sGy%ErZ3^mf6%Aa@QNO$X|GCURt8Yp$_O<6;i3gfItMHbbL};=5a39eo;3>H*0ajQf#$u0e*~|_GU~NLj2eAXOkh}wPq3UMbhN=z_8r%`MSMt#XTB|!ffJhnw@^KjR`+xzUR~gTr(*kXFopBbQtRPIsQ}a;Y5O$l^1BUApjfMUMH2h)Ot?d;pCUOO`>kD&2gs6vJ-kf?;Zr+!P9I<}j<OY1TU;+DR*X`?1n1J~7KpP@dSF8%6uFm;rNai1kbXMDr3HJUJGs<!Vw4Cmc%mCc+(7wI@)<;)s$$YY#t->~5DVfRS;3yq3`2v2OTFG|Lqf#m%j7(m0_b8-s)T(Pi*MM-<rx^iCew+F?Iz76W)V*6pkng!DJY6oLs7DFk-5V)aY@(2F>RkxfBb5Oeb?b{nL#ZRSIrlbUiJ!%I9)thCK0&=SCV2GvERu(hd#Of_!q+gvNq;L<s$Xr!tT0)@7U#(_o2Se<WH{GpUH{3zsd=<x<r2IT+xbr3GWa7=W-+ye#fs;AA|ujR+V-}O??^xN4=Wq!BndpX?p!^QkrtbpyE~azPNK+WI10`(6m?wU=g+x!*Xr*$P9iO{6TW(q*zf`;i76zKmHc!$XKUDUDBrCFK-QvhB)D|$rrjOj>M$%@OR^f|KEr5)%m7~eT%Ec=VUQ?ud}0^MlbIkOHc|fN)s|gkVp+KlFkC*RmB%W#Cr%<0(E>etTNtXdu$Emp%=_~*vB#Reg!}Dsb*3?u7#Y!7;PuyH(*0u7L6hII49h^gt*9NE~Qo%k<!C}@K$}p7H^B^Mok%=Zez7CxSfa}WLY>-x>I3^5N$;E8sO~S33PFr#jVw!!XOzT7E*2wSVOt{>8P+sV3Y#O@*N1sst9!`v0wFRAW_0iCg>aTq3Hk|w1$Ty-%yn#Ne0h7^)a)v-OzEj8}t-&-YBJE-TCnsu~O`y@@E%QDb)59KoLaZojs@z4{1aSj75x3@aFRsBZ_WVm_wfL90Rp3OCctixTr6S0^1H@E-4Qch%dv+w~{yhL8Y9)PB8?H!qZrYq1IC)C`Hy;r5)!=^|?6dK4K4H%kGG}HO|?1f}KCnlNDSJu+FF%m~&*B_Tyh)KqegzuNQ%!tS^`jP8?r!;Lx;hw8%`?ip50zC`=WYl*)s>eG8BpQw&46&YX^SX55@`dn*x80)m~P%U%KjQKw-0=M_QOh~J>&F-t+z4yB~;cAAMK?mF=82c+cxJ4!r>X*45YU<<=|IWdpyHhaQSp#!93h8=r<1#_O7D*Jt0=oFkgj|MI!S4K)r)7d)jZhU~jpYdk1kCvd&CPBjIm$H1~-w%A!2iC(sRlkW)hiCXfm;r${8hSVmdGTs}QFf9@>dG62NuH;>0em?I?Ze;Q4_rmOqqeR-DOnB`6=n?ypXq=rPJL^FytdyT`0LZ>n<H@(6t?fueHI+tTb}{Lw&CsNxLRoIs(@g`y-Oc-d7luf?vF>LR~7)4vP)QU@9}=`DX0ftD+@x3{>G01@$NQtqq|AUFV^4zgkwH|(%k4wihE}qyAMHc;PdxXDCxJX`ktZzKM6yr!xeCM<fGw_R>O~NnbKfHy|JXJBlN}cNUq=@Q%?01UX~U+I6bspJmtPeDN!{d4;PJ{@coGO&E*vXE+-gW7)xk*vd#0LS-}g@%;_%aZ?7;*AafP`b{Djyc2(8Oq>-F|{G4vr!D))#GD~FGeat`6GreKu?auRVr(DdC?li}BfuPRy6ICVHCAnA)PryujW`aU&K{0E9&$SzE3#YWpLO^d+wP`#AXRYM+8}l{=)eP9knkQOIz-}(p40zGv1oN5q!ku?Xu$2YWg2idyv`zP$=CC73I_?NZ=EJDgg|TjVCfF^rLTmXbG40>lPw1#oIWngr@<IkCoE3~_1B|-r3)1Z!kOMfBgc?>eq(;+Ha0p9V1A1s=-)F=t0p7StZj?92of!9)gGjQ;?!Oqdx9frP&jCa7VN(5^1L$1pX+;d*$ryr+pf&vp%{pQH)G9{_MTM+z%RWsq3xT^HPkJKxfotL#1QT&!wOWfDtqwS4Weqz9p-eD$pc-=6We~H3)Sh6`X(vQAml8WQod|z?5oe?u-48!t@UjD%Dcag;GsRu!oI2BTEOq_n{q{pEmIe4%j`HTSL0i-mb01&-vZ3TWaZ0gwsx(ZeIzs|H-!Ix>kRd7Rp^Time^3n>SP5e^4@R<5Jly~i!5nPF-5PWyTxN*gfbRuZI&OXAUYP+LEIZF?>=xN#m9G^0CFHMIjW$c9s%wLGKkErYi3;+8Z}HBL1mN`8IX<bVxj|%F(4iMJIY9J!y*BseBsiKu%33*U;y44#Gv>(6S2d5m`aYvKPMwo<z+kC)d{~IWm`J=(?b;3jt2E8iy-(LaGJCh<P$gxi+0)!zU&6&KlpIPEY~SsP89QL3`V$lCI%|%`iaDH5c(NRggi=ffF4|o@l+Qi0rMBl*DEHna?3y;5{S_%UoC$R1KP5Mop4F0-#A##=1cLsDem90fLI7^}yhNYk;}zDl;@Eod->&r)E{3{?p-N<#K|d`-wrL3xQ-e1w_Kie~wM-a4vcV^}MSUH&;*b{0@RipZ=hQ2y%4Go;?1pV$YTL5kA{hxlJr^sJ4C>zt>QMp#MU<7j9x4?;4NmKcsWsK|gs`=i1X`kI`APzF_di)`=;u)`0l{Ga`|jE;xkK%5ke&A0O(}mfD815v;)!#s#2%`(<jx!keZNw9O-KV8Mc?2y1SiT3Dm-)La10HOl%oQT<3WWfA+^5z$=QWsy<9z+H{9ML>ZiKiw0<-9&(32SvGUb&k=m_^i2UA0kl`WBFB+fBe%1VNX`w1all83?+!HK(nngQg=joEyjvxMn>n|J_J|Qd&qD5xPFc`!=f}0f=dK0CNP9<84<*kbU_py49Tqp3>5<3(;B@K+A5;x6L32Y*o1?{vrnGiRmxy))_y_0!MYpb<!cGKs_;OxEJ#MNUs7h`Dd$T;+pz7!mYQuYX_7MkL6N%zw*ZhG2Ah#4d~=Wu<6Nt|&HW~;C}SZ2+F4;v4rMY&#8J$$&tB1xes9$0m9(s1Sg6+W~SG03k6-6!HGPozYFxeWJ#YdG#n4C^Qx98t9IB(c_r56C|KWfMcF3=Rh+q_Uv&`al;>bN9{3nOOLJR8xtc_VLM*48BQ4Nqk8?5oIYht2G<mk%&&rWPHtt5{4)oe;xR3$?nNHvE9Ogqc|TlYsTgeQB7vo%ondnRAo4|8dqqU5af-jQgy~1RK{TPye=b=CgX#q%HhN!^r|?+U6q4HiXOCNq`7^iPuljNDN74zg8xtfu|28DFqY2E@7^I#iS!a_n;8$($Tx1y*vWm3l?swZH?__2<)Wu&Dhc8X)%Dy3-b!Z{r0;Zd_2%cH5#2hAzoU7AY`Mnt_}0cnOhBO8=LE)_ltmj5?^)8(adxHwnBkT<m~5+4C7nC4q%`jWjv(Yv0W$?!T^nV-^`Q7{fB209w;ceL+G*b~Gmg4H9t@P9denK&gBd{m&_mY**`JN+4GrRRk=9S@R0Bc2XSRJPfIFgiV3asZ23p04a!_;!3b8N$!&Zml{wWzz>yu?M2c>$3@EX}~9>P~mc(iX3TTCUA&lfzX!$S?&$%aipyZ;wl3E^K#m_2vsg%^)0-eV)3ceB%D4DfAXE1^M}j$)X9m(`y;j%NdyueD;n7$8b)Yago#D(<5mp>Ct_Rc;W4F4e$>7Jnw=^#srliX^T);QECN?ypjpN)G`3#d<zvkxDxo@~h#u%6|_JzC$>nLS6NIDak6LnKtv`IYI{5m`X<N7TRi-)ZiP36~b&HOg0HBi-l?ekNbwb5hLv@aIi}3GZA$Fz5QfMMcv+cSy^yTHQn(=evdH=Yf{8fZCT&1ZVKRj{tZ!my&`Idi**)oE^w+@p7@O7^Pg+7<F@-@+0&B~wk)zjNn*6x+fpmo0>-Y6+Zj$L4c;&%qJPy}4=&*tpN)jEGw9MdAt)yzEpayB9IuKQIy~vcCIH~oEv|sT!S$>xBCs$lZ>#gej=bIETT+mBs^Cn`PwGWf=rJ;f>QeVNdR{gzWTtq^Ud@LR=@a1KGS3jekQ>UoLW#$(o-zE=^d%av<o^tkLr%nuxCsvd>TKf5n-v1{dvku{rP-Lx=+}r|_gmyYG?TJZTcLb&TU~LBxY<;Dg<JZYjq{441X#~2VH$rS$_y5PY{PvB;9%vF&xl$=Y~>^kKbdpKn+P#-3&_W1UTS3QLlyb~Y@V`i#Gh-Y5!67kDQ@hPjxZakdg84sH`f0`8`vv8;P45bck$GIEbQ)vg)8vApUT>>4l7>yd@&bv2G>~ixyhkCgRZt#wA?M{(}z3OkNSauxJ`tDB^fN3C{!x07cYdnKS^0L3l4unHN^8*o2wEnJq<KH-}Bgfq7MJ01r+#*XbzPU+WG@vf-4C8!w7U!iYR_#YZ<I!Mp98*>b+BQ?=^Z}r43n&uH-=4!l}lD1aOJm!5SRAUtuYBi&I2bCWIe-hp~5<7K?iaiJ()NYgAI7@~2@6Ow(N3qkbQ-^cV0tWI@z5qqKZw@18@oy$A#=&c8S`7d=9C?d_vuO`fqA+RrC{9gL_rMYA8xI50c`P9V;gYesqsLxX280$)iA@fU(~+Y6R-NgzU9Pa|4n<-pr~7D3b?%NGVb08h$onj&&#Fj7Oz3d^^u*yZfSq5L#2l85{+K#W-NC|7{XKV0ZbKj}Wk5x-Z(Wg!_Spbo*&e&lTR*neE|m=NyWBt)1kvva(EFhoq#1>^1$dSP6*0)KE!N*XtMMH(px&KFFEpr=R&GbBjTb9?c)O@}yKagYk$(?Xdh8(OZoajdHwWZaY(UY#nZ%{Ic#@=WJ$UhI6>ejJ$&)+vA3cqbiK;c~KSjCHw|#^xr{z#{gJYWo4UA`rZK2r4v6BkAGEQ^wgyilyFz`hicI*FL)KFot;C!)5@~>A}!+Xt9dv|6n2_vwIhZN34ZTA(Z|W8lY;KP9B~iM7GLBi!P;*qnHMU4;7;7;52PNJx?y%Ie3^KFk7g5^=tQu51#6c1-qH3!v@7A2D&+Q)#KCP;BY)QqXPFHQlFOkjhu{wd2O5scr2sBGTRwqc$PU>!e)yqc9qDqS|B;B>$BNw=bIzgV49;<fhq%O7INAxXBI}vskLJE@D3P3f!J6v(#!i(DSJD+v6&q@U28@kOVG*;MgOb#P|18H&v-dr^J9e3;xfWML%Ya54lILt;Q|T#Q!TKSypUQbAzS6b^|Crj*g=WtYun-9(ipxRR;si4jRR`IXVro&b9DiAcG^(eq}?;R7=x()W55ATO%?$R0e5#|P;D}*HWn6_f(4Hj5^@=vQia7SIcEV(lC%KNo|zhLKtr)-tmkAj)*E`p3Z8>uvZTSB0quzA+MrAchjp0kE|4~x@tsZd=+y<SXTaG*-*RL3nmwjVW6dD@DB%PEaG|upjkskVA_KTMnd-`=p_xysZXd+2BGD@;_~B@lf7tw```ovHRH=xe9pf$L?ckqKNa(8_TEXOi@&h=@JKS9c`2|+N<8P@iDT;~BVD~b1#WEq=p@fULaPDzaMQdC+oEKEOVttNEt!U$9oQBIGoJ}${3U=LWk^wJ;_6cVq$n1RP000X^GjfrV&7o02Ka!;36A3c+R&duMA{mVkyr{y?3`I1RXr&==c8Z;6t2rrNxFg{OA*V4Klv8MEJb*`NdN?c5@T|3UL36V>ha)D-h2oy=h7hPP0fl2*rb3{tZbXP;LtmVJ(@_}N!BUf>KUAn3vAS@sKOKC(`%|$XmdMt8gl#EN0hhW4q_Spu7;bs$82{?1?4QVcgeL<O;l=)3YoGSV?1J-SlSynq2PQC@UU7)mF$)%(4ARp}$VLisxrFos+7f=@)W*oQ1nYkRppfzLneX#u8EN1*cj0(x<jRT?bvx;^Aly{nnSBVP8UJTJyVdb1L*%<O$LJz=WLO^4JQF`mG9U!x>{;ZaWC7D4#VXd}v=2f#e8nOP`1Lrgm5s1Hq?aDTjHD(Lx_+sm#Du}aEWF~<0=G!;{uNDBuHa`xJ0z@(gnahLg87~7pr3~0(Fj;Mx_`jPBCe>oW7$JoaznO+htUxnI=JT);N55<mE73{o$TA=E>KJ}>Pl4cE+40XLiy8g#xRkSEV0n<T<q&}9LYiIPLX?S@Jp}@gIrqjua<&#Go+vnO5-aS5T7!8qIMCT!W#H_=(wC+(Wq|jaP9L-2Gnqd)SbBHp#MabMf~>(2rWYRMc)OYoV4*MVk@O(I{jI;Fs5bt_@{H;(gsXfVboJ;4##gFZM)<NtAQerfM=SB1$0X#_fkn<0Og_eQ!vGrsn8U`1vr&Mu+Keanfd|^MVGG>&R>cs5O3~Fc$QuXixY@md26CDQK^ADGZ;<6I*&u7`9ZMA>MI|d$5pM0w;Y=zqWo`5%0P`vSf0lS)*kRm8a!QnQ;at4`8q=}Zg>QT0vkm+P;Vy+VHTiFY|a~9#OX{&h&iLG7a3<rBlW`P^CH4B23C*WsRk7h#OL#hjr9ZnL1QTRsb{D>Roe%x4o`5!C)COBv`-lubH$ch$j+q9sJB?sBV3Gm94+$ucqd|OHuV7TLl$3uS3|j*-=E$jgVm_e40?MkCDfX&<o$auWrK1xj3Uu?(<W$f8C69VQ9z_{8>g>k2UI@X)ilPE>;$;b7vb)U!8Xl~x}+A6UQdbRz(~;K1;3hhLCp&*n)hV8i<*<3w+c0W;H)qA>3Ewrm4w0=j-j%)6NbXb4}gAKv?QUkziOcgrFFpOu_{32)R;&-o^iID4%Emp(yt1C%^0)-Wr1>;3#iP88&8^mtafQ_)Zi(+np96?Z1As4dzkfuqvY5=p1jwF8-lw+WJh`^#SV)2ds2SrCg#~2VWjIVk}Zb!S|j7heC$_In-W66@ASN4Cr*(9U_8dV=&*PxpHb)#rf#BKNyudC1Y8gm27yzC;9cruUUh#k`C2Rdnt+{7HRam>DZ;j<zPtK52a#ny$3RswS>x|~(ipja9APKLB>fuZPq^LkuUOU$EP7hA44ltDgzU!>pU**t48AZ`X}IgYcgfzcB4W7Llj(4Xq}S!5T8#g;mQGxW(R&Otdl$}RMKqcY=(;YMr>{9$d{p#%T;H0rM#lUl^*(58p@@2R?97rH`0iRtTNMZ=W(%)p`Gmq?Y#Pw`FZ(!;@FxNgdYcddk#Wm9EGeJ9ov7&UuBMSWW}lp9l?|dRd#ZC@OVbe%%ZAyy$vE#LR09GtfCO$7rY0lsL8IHTKdPuuGww}%TfinEfX8_!mm7LNjPxNK1pJ>Ou%gYH)qZ8Q2z5j;N&{|B$+Co0Oc`*Sb*ZZm!Urm<y{T<(45|bwoOnR}*n3+cngXC&67`{PL7!w;Jj0&#Y(`YGF(l3OFIkMZu;?G4(i!u96n?*|A4au{Y{SPiclXCnCxNvW3U~ldf1$Vc*!g5i$1@jB{)9x4cJv=dM5+R8xDxvW!9&>Kx;K9l2)Zzci7q<VzCsZ~DbtpEchR;=IcswoW(XnC189ms98jsl{$z`h;2StjRipu0_tEl2iD@3*iXwanpA$Yu@>ZVy|2!I{o)OwT;j-qS;C0jQIKvP;%;#*j>I1u}f`tBzCSO_oOP`Q#J~(k2#L-x!f6!e65*J=FVU@Y`0_y&zdHtx<xAQwwIen@Yd)KiQo89dIOkiiq!+7=2x?*siKqm@g>V7AyG6})lJnb;4w=KG;gWX;o_4P)T!fK$~ENxn5QcM>#Jg2x44x!=8b!=rx;&!Rk@@C&LA&OX$r9c5wR#MA;CWkoe24ZQ*coCh7QTjYyz`%_+l=|GM!+vE%b4$hivc~z|@-lK9(NKR)6t*eS>`btc`D{iniTARn^pcUR@2<?j`Y$CzRV|r`&7#4`g9?lV|IPlA63RU_2jso<PWQ8S!?WM{?kHekj?l<hVWEF%!j9U>)5Z-|X)yBuWf#K=v^9iEH;q`uV6zaA<U}Fg()Td|K|LnUqi9a#73r2)uZZ_=AT#*b1SRfUo%BO`m3~rQv5#lV=CEPdprF4(|4Wi`r*HvTT0wz(jU;F(dCP{yx)(|s@8XthVQnP|c1z^a+sksrw>AZG?ucfdM(ZMO1xHKQXz|Sw_$la{MW$mr&&9jbu=cOYcl3-HF<^P1i-3$3TcN3G=urrO{)N1o+BDskE*L$<LM&wCFYW|DgUexm+5!XJ1cP^2QZJ^u7_690y!?VM8qzgZMeVr3S)il>VAdG{n@#^rU>&wHn-v&VXgbn^*_V)t?1QHem@i?OMaAJE3xY%+*n)$^Uso=<%W^$E_Gx!qQKcMNDe$*P^tBAP!7(i6^E0<+`S#K;IX8@e&)&%zJlYDSt-OS&P9O!fh{K_8Hj}Sfv^SKBFW{J&w^YAj?5;+*oUI<-e70-)aM#7gBZqKXMZJbLx5R~k^4^1Hg4}=z^3b+qLHAZYc9xz{#>2gVUa8gmm8s=hXW5Z7jgGBzDFGV-1zDiUev~Ni^y!rGJljW)`C|z9AAP6>!Q4B^NvcrF5~0tacxYRwMv)dudnsv+x6&)U%~XtMAL%pun|&Vu_!7ic{)pm|ZE%EXZX~*ohs20=1|8z4Oht20n0A;lI16jO6BP`@?3JE&t-=U?M%opOcrZ>%Ev~(5`B3IuJxqKjS(hi6*a!xG8)A}C@wP{SjmiS?&xBg-Bo|7njhKXU$;v+eofcR{gPx{WHRo_hcY9ei4tEcjHIW+v;2j1?YwWs7^^kMBmT?p#Jgu51J9|c3^+erd^=1Z4qElOgMSpiB=IkTgkPeFbO2YJ^kL)4fOqz~KOZN^rB@CF+ZZj@Y@__dz5P^bzKp0kLeH;A)Mm(k{oj2WIF)m8PXL>aWQih35ek^;Dt;GeQ1oSGr+PE69D7mj~3qjo6Ox6jXo}NYq^@XkOk~`^;u;;bkFY-Dzx%*88y8lQmJ%s<}*j;&w0zXC`t|Vr_XKE|G=kp8Ha|kmM3_7q?cbSk0?0tVIu6>yF^8YtJm=wAIvUSCC=N4ufBFTCiF*T9)hdQy0^$Y2gz61`%;D!#xHc&1B3mn(0IJa-mfT)l1ei>wO!DET^M)O`rDa4`*0fsgR&D%DhAqbA{ALgUX3rbw0RmQsf4LEvUIt*WeRZWz52DCG1=mi=uQL3rkGp*96x1>Knsu**6PO#ZWW!rQ#;(pe?gckDd8Q@5p#H8lgkhXGVrFNTM8w5nd+*V}}KF63}zA5-g0mv1~ArDZa(*Dkp^blkO8#$z0XL9&g$wR)xW;fXn879HCFNr)Ze)JN+q-n@2!*5>;Ow6mbR{)3U%}?>8#_Uq_Fi9gjCp+R&k4(1}EUd6WkyT*qFXUPJ<F%%36p<2YQA_n{=_QcQFsu#h<Xa5zG9)GmyF9R>e`NZmq4WE4y(q<Y%#unV%H*ZCFUg}Z(<I_Op--rT>jbj}lM$bjv+zC`{{e<%#bwfEQ(@CuJQyM1;H;BeX9WYpnMManBL6f#GRip%A52nu+(Q0Io^kV)t~8x|6B07<>?vIFo`0nt3pg73TYh}qdOVr-kUxw~1(s&{8HFSUs>?oQh&((>x8N4P)t)<rb_#iNatmV3=Da7+wVe7tL>i(O*kB74XBvMd&@dmWYgwH3#4TmwbP{toh&@Nsqg{GzC1Cu)Mj^U^V#D}lM(D&$7t-X0N4Kx~VFs~=50HCxtcoI}yO=IK5F1PdAj^X1m$vdXsE^I)A73+*Ch^hzAyCsVX<d4?`=cplxsr=h(Js$=Ua?g4MtH3i5fj1Nw7~?ZZ-=^Gqi6j1F{KL^*iH`91714yjBRK6FRmP1L2MEbS>co;hXNcd4vDu+Uh7AV2C@~*w&9{xO5Vw1uo?U|6+tQ=XV2fAD*3*%8fEQP`<lA`Jm$RQ9*{`uL`s#c&jDGoECa!rm;slk>V-C~Ohb{ZY-dN0L#0k<=vrpQSX0^ieAla6tf(`9SMZqoR;Vn|wSwsYex0gO-ytW;w7=;_CJ4q`@b{T0x0{wg0c<mgg98>7t+c6llN4L<NOM#@(9Z?d^9Cf5AZ@Me^rY>-d!w9JxQf*EbvNkjw7E{Ybab0m6`i=V9|lNrkifXVD{^>{T|-pn&~F%%HDn+s32wLk(>0a_ZtWfu<=550dbiM2+oQyr;sy>?AKK^EY(5Ni8-#sYS^fh-m`;>?sA0|sj#j6GRNl~M46QD%g_WnYAS9o*Su;mGbhO`cWDZ~ShT;yO(KR6zkzOen!u)$eQbm(KsU94vI?SW=q1L^VoDOcNBY9jd-C!I33!eklgjqqf!?p!nks=`O!_z3~_*~jX-r_+482K>FgqFo&ytupu%MPc(hCX@xY-}QuG!vP{2iTF<r}pm^mMgeo0fG<X_nF%!T(7NDTNC`+@YyV$st!OPPbX%yX?kiej}mr#rC?i$Bz2XNu#tyIqkXU`o#Jd;i57nu&K$;V5to*|J>De2>VtK5HYI}g`YmLzO_jt*2qE%w!{@|+?-!4m4iP*|C@Yyzw^0lolzykMDGYwewupax$%qd)=_NA{Lz&>z_jun(mx!>rh3zPQAn@V$l(A$p3MXxI!!hyhT$sLl#!@_!WS58ir}O{mj)g=yp;w$xA|Ls5aZ}ZX3b6`VbI?$mGdnjZdX`Zh;pwr_P-YytuRr+!V8dSac4G-_k+n^p7gU}I#|mXrJOR3Qk4|Fy8RLcqzyG(|qV`QGc53xD*H$34A1PG1QD4Gui*;6pYEIN|ldtzUkSlyqc1x#I($o@CkAhm$3>XYb7bBQ28L}(+lmG4(kpK*b@wdwU9>DiU%#P-mYt3U$S%YyRt06yDh75r61^6BP)mqS3F<>Ow8JXUK(E9^G^|B<DzyX#7`Ez0AbW*|DMCblS2AY%JWpZTX5M}KKl<Zs+(P$qNd<-O<Zz}YyKF7F7o#C4jn_Br+qPfLy>NMhPr_^KJu)1mvSPTTWLTm<?vpA>13CmS|uvRIKNfp*?Ssc_;z(Js4A(fY$Lc$trNW_U_r<_#>ATM>l0C<_B$$af7izD_f05o&Jvm|j;!C+%+II|AesC%|o%)Y&^!Wrp0FC4Y7>_EUFf*#>|$Xc+to~xf*jBl{F>3IC~@fEgK9R839Yx3Ut`FW$RWW5S}!Bn!!pN29i)yZ3`g{lRRi9qVZmvgE`uY|(k;RSR&@I=8_4Cy}vYtqTE-;>;fI>>gTU^{ESe(6Ol8_()Y-YCU$+2b>kB4-j;kG8KG#t$o>gsf*SZZGAgA!_+2hoJqRg_hms<GOf|D!@IOtqEa*gt{J{-9%`%N-6}T-{35IVP%Ik>%FvQXkWM=n;n1oEcL@{zd(Qo2V@Cy4ibo7g|BQ@`NAv~0~#_lbR00zd5%gi!mkSjte?qJl#u4!ylL9shQzgl?#1_+W-V)Kw%QJ->2?6qNWfwIqHBD*`u5Gbnh7Y#<OTqU+$~237_fMrCp#$;6lL#u+Zx&^l<)cr;JpR^q^Y*b+UH-%e_P^L35mYh>2O5FeCP_&`FN-#@|jw$sr3a5QeejYdPR-7aeb0yU~lQ;gXY3^436sNX92u!IEmWpak}C<k#-)ey?%T09~<u{ig_7LDq_1DhRwbHYf4zcc~O8yunhb;2Su3hnuEQOJrS?cf)#n4EaDxIdl=EjDIP4qm_@L+5nUD3IMZQF{|l{m$N58a1~z7YtI<H>w(tYYm_iEPFnEBFbPy#Uq`BNLe+af8U#?ox&MoO^qD6h(8J!sUr;-`*d;tW#{cGB-b*M|m1tD`U_KYwWv_C<qp2uX4xzsHMr3bh3)F~^5xeo*xhu|l_h>Dzah^HbskGS!r5UZ9@BaRN*rNS-ZtHBz;cOo3k48H*S!lrt!VigWA#-(5bUuR!gVnZby;F$N8*nCdS`<BS106gXhmZ5JCpy1*W$$xs0fb~LEL$CfM<#EhR`YUc`ZmH1sX?2czCcYeYsUujba!nA-f}RNd)GD-ZXNfN>Kv#~Fm<?Jn&mN~6l!mdOKxoO;9)Lh^4{j`&snK2v6c*>`%`M_l#;qtVVyJ^Qni_tU@Dr^Q=kh6e(3J1cdhd$u@l*wbub<Ni5U?NIK>I<AZ|NBzJ+%8rhzv1^Xb$|N>F6nh<~@=xgm*SoT0Y1N_+zjjPIQ&KTX@BY(GtBpqL$Xkw7_Ho_teK{UHR#8)RzJ<NW+&Hp4|(?<d2OVPd!IZz__p?t$Y;}BO9_if789j4E>mEe%=sv47h?jR`hUG-MZR{cuXgrZhh<wm+cKi3lw*Yz2RLETmf!$Ml~LBjrr4GTw{qK{O4ftxf)`)55tX5<WZ5g03jy*l|~O^3>~$~wR~TW0i=Ng9XP&IAF2~!3JdUvw6t5u&BA1aF4x6h`6?EO$&V}^%?Rvdzp@b`ZvH~GP(j-qQgEz?^@<*ceG1z$#`yBP&UUH&^oJrjYFQvQ_0E~>0GpPu*^RO$G@u*0%4)EVnHR&L2QV`vZ9<eo|4@7kK10uLS^*<b?1&A3o)u2084Eq0c+V`Qxs{XUK1vW96cw~B7$wJ`+T$gKeX{bWXvhiNDAHM&ij?n57@#4~La17@AK+E9HMIc4g*w~@)XED3^NJ0(?~<f9thz!r=QEg}8S^!Gy#(4s%SY6pYou2B!F0f9e-3UzbkFa#xbKC0-%s#6B@ypasd(yzZ#NhvA+HXZf+I2z>i3O-gwo$K#WwUvfyK4}JIAr;LdRITQa^XFobPa6K_WjFA@>|+YSc|<@e_<{9V>&}%R5#(cnhwwg@<P_j28!H<^_gF(`6Lk%j!VCH8+R=Sta(Xh{mE>?vcGJu_IIgki`=Kg`K<5`^jtj+R6Bha$Xl$ZfNK-u^IivaG^CL3{qFSVBI)Bg(+#whn66?Mn6SV<+Ui_l``mX+B(}F0mri~=V2Jx>XV$Q6v>a@OI){}J3u*D!nPor4@-g3bd)}v+)b40;B}g)+lG)&kh(`w#1D;DYsTw)1}3*hE2EWY<OL60gP|(2#qzJP&Ap`f2GvSi%t9UpCscc{kIeuFabU!Qt6LjcA9X9EGz^J3!crT2`e8SiDNPwHWU=M>A-_C+LM~^YX4ezTgZ<b3ahjwv9F<3*`z1f{5x8ZiskkbN-ORsc$>FAytQ!3P@egW+XjpPbhBj7p!m0*&BYVMV<Db>G>8q`IFeqA|XEX{O9OMR=Lj*73!gcx=iYR#eZVmJ^Ujom@P*D8rJ!W;>?c#k?KYMmTqFZiiiFiN)^Ii|Tv*+)t&capcqx+v(9<NnCWM-t~udJScKOpKZJnOrz?A`9i21u67`m-KHmwu=P+xWF^T=mtYT`IqHh$N{*GdG5Igh}bAI$TxVb-5Mt$QR-&GWN4s0-8Df2^GS*t!y$Bzb$0%05Uw_8%XUtSjhoTFx8xcU>AMz4>lx&Uo*HsP7tU&5tHy#Ob}$V3H8N+;PdZ(5J0G(Pt!>!1hjT&tUk`zHsE&+z2@*@?P)E(9B{bLKZL{jx(ENaW!jzNWpoXmoIEu&dPZ#r{M_J-?uDAE#nvq2&~}BDt<cHNi*NcBF1#3)J0XE5l)vb+MtEVqR-yCb;Y{MM6af6n{^QL}tt>VqOV3{Tm8`hu&nau1MFkUO8(M#jF7hb$M0g@vk$v)MBZu4hYr|Fn9F;l?*Ov;#h&B?510i=L04tV$>ukU{&qP^~aT|wsE;Hk5a<n_K(anp!9%3F%GfKt;3+?V)+cNhBB5BZ0o2CB2JzU6uM?03HI(D=}*CTows-7=%z`jxtVapKCDSP8fB%Tngc*;V<hP28z&e8OpGlvEks=oEf>5c7+6^PgAggc8h(ru7Rth0%k!_5pi^foeKC2vhmV>W~!ZOw&pPsVt6?W;T*7(dRx6&-5d@*Vobt)AZyf?NFnLmjPSdO6#K?L=gjoPpmf?3|N3*#1}M$j4Iz@QrNz2TMuCZNe)^d(Y>EX~IJjETi_AFZIF&$$7@3)^tY#(s-Cl;@NvH5cG_s?gPvXK<?=Py~ZmwjJi60HQjSp5~E4dyWS@bWxnjKYorcck6P%fUV~GVg(kOz^_3)_zR^zKOjoSLjm>9SO7p$Ec&V4wGX5Ajcj9asyD|P}Wlm2hf9NrA?VPQ;jfrMj`45cXT<_!+68G1LQ9vGge*=HFdF-wKi7YBAN^lGmsOq(GnpepBN=JM^IEHf&IW0N+#M~efEB6^K&0Cq3GG3yWn~)+YS8Rz|%tV&f#_p-<w0kbn$D2e=jm{>HI$cG|)^#6b+3^m)8;uZ&JpgCo$wsWIwbc+HRd2oD6P4FAS<-+fe2@Z`s1MzG-b6U5f{cw+weqs7k%n?GZJkJ!KtV)Ug_o)b28z>GIJSOMHQNy2<ph!+`+~qZao=4iiAGj=Q@N#^&gc&|YSB`Ln>5HqX!Qs*xb_gfJ3TEw<U5}RF|lGw7XBW(<qoOh=Ng@mqBAW_KQe8zG3PI4<bsxd_lPgL;Q;E$PQGWmot357IF9XxDgcFjze=>=(+eKuC5%iTQozDJmREUX%Yx@F%zPv1_<QEY<&>`4-5Q^%jOw1M5~DoGmV{I!6Mis?6FkTYHob?j&KPt8mFR{r$}*bqnSzCMkINfEgD`^5&JcOG(kC=a<R8<|g`PcSl9D6il7+OF-jyLhJHZ7e(tqRh_Qh1(hGHXc!-U$JMonuKr{yi3PC$NqN|VROK?4~xQiNW5UwD=5z#PY@D$Vj6wnr-AO*yl5oweI-NzD%IGFHp!kBmeBsA4xxX*yQhuSz>$7*x0XlFv<~B<<}4HOY=u2W#sO+<!6B0A*)H`B~3T0F?;`l<m#u@Vv)y$Ym<{ORx4=tX&dv`qq5!;Jeu(a8%|J@Noe7zf7lt`~IiXKppJ3pwSckpIjo4>y=?_!iFVKFOi(opI<8UC4q2Ywb<p1hJ(Z^D8t94>%`BK1haA3r*YRt`Kks^16tscp-aHK;omEbS{&1Z=0|2}Zb-40BM+M)4ojd}&_x=_1!%`C8$eafLo=!>VNGfL$BZoPLzx=pFK4Zmqp~z?AkDU0v3O>-#chBl5__>IdNheImBRq&d9W`|enJ<mM%*|e$>vlKjs@NFM41o`s_hXd`cOH+;^!)6%tmYq8`5#KR}$OLdqky}r2QXxOjI+D7@fNX^Ob1Qz_M}7co%U9hK_HsUR9wFTdw{<?@CpjLQNyar40f7zkpp{%O|HR*R*QvzBT5Y1)7uWpXu+Dv;j9!*?h`jG#jFD^UI<T#U;le?xm}nvlh`DrIj_mQQXo@^}#esRg>@`zGM|OF~A6NInWCcx)(JS?EX1owRF#)y~s;$vM5w6&FzFVi_Jp#YX-5(4h2JVy+j0F*OIRvkep}~G4x+S=gbcPvgZ>An`e6nkcieGv7$YnNPoVByy3ZGiKe#cjYDk~Cdh)mQJuw{vW7@(*mq1C9LzZ1^p}trcX_Xe&*6Sj8XV~Nq$|V~j`+h`i?kr6+0>HA-9-bCsua{3b+q<6B)nEI-1Y*bfoqRxcEgz)-Kvmc-dV1jYoC*#WR(CNFL-acCKTPHKsiW(>;@7x$mrLhz~@jTFuM!AkXZ)*1AbpY8b}X37XT}3t%l?p+&Lg)u)5${VM>39F%L#q#Rp(a*bZSU$RSzUZs>Mq7~Af1i`v%b^|VY1^44gt?Kz2JrvAm4hTBIs`QLN>zOzXIJbO+6P}EuUzMg!RZ6i?zbCxWjQXp21oPZI3dpGmBOhou)fz9Kd&ZKsZI~k*ij=}$0u&%3_x(bX-0xKO+LxBNt0G5w__AJg#Qs-J&Ai+|y9-81Dw<%Pf6o3L?f--Ge;;Ae;!b+MsS?QZ&XBdM89(!f%>kxw(*@%;_(@(lq9JbhTqTCitogKy^WW`uypUqQls};fPn(Bn%lu%I{XO{8RV@g3F%7b3}=kb8p^i2LEnah^!Vt>wjP^)h8kBHjlIBMo5F(g*69`Cj-Et@99&hAKGh)D5t7S+r!Pt;6?SSf)tn>3eeqSO5I@1di`?~}Ms9?RYcUE+)Qlc`#G8exi`|M|M$Cds!h2%uYVB<7@}^4m#`n7X%xAuA5bz>30go0=^^zy6(+GsYttfLwkssa!c?`uuN#Ew2&zEDMe)LS2G6wY4j)Nnd78IL<*i)1zf+MP^FmiY4k)qs1lTbb`Bpg<R2C!qGzSErJK+v=%m+tWPSuF^XPc6Gwu4N%rsbe5=G>;*h*44LC8411f(xi`!He=x@S+r;oF&&oN7k`L&k%V@VQEa72ZGU$Od9;^%1}CCuoaCG^G>%V}a*1FyD5X_;sO0?2WNB>t<&Hh=`7?58n|1O)(xtDtm)91`RGC00iuS!hb(WRXGkcH6c9%eLnc!H-<W@llB53lC4U9UT&B8@Gfq97HKqSJnij99w(bwPMpi4l;*@pl1GzW;|~Sa^OB^ZlyAFW7oY%gYuYHmj~F;Sa)L<;#*Z_K;vdk;qB&meSS<m${_vuP}?|NzI0lY7GcnA2eY#fCaNi%A3nQr8k^ZW@p^qcyn?*Ke*KKG14uLq0;~y_nnHW@|0|DSKDiXgerza;e0E72c49EX35@5u2rWvT8?t^@zsyKfO)ObVWtcXS?aWL&IqpOk@v-TwY;CQuB%|K!g(e_RHY0#+4xQ?OHIF<6(2V7G1u++bmv2B!$Cq`A3Wj<lK_ZHK*O%Q)dHNe$jm?m`Aztus`8NIT%cG6~%TwY;ihJY_JK}|Zw)qc%g_FuO8p5v_D)n*O{3#vQ7arRX<$|su#?lRs_%_*mNdAYqZG!OME!{S`7-Ru94y(HDkvXAchD{pWNFSBrffd_`ak*+o!89Q;l=zXtM-7c4rJ9kp1l^{zF}<l0Pt{b)o?WUCW1^gpFOf9V@7kMv3v;Kun$XDaR^E^Z-}oPgL2-|G+Ml*ZGnJ^8jtmD7Aw-kMNA##GJ(4RP&8dUvn3{5<y!RJiDLR)%F@ib9P7wY?*ct8^(}-gtxaT4$N(tZTZs}V&yCmWlTqv9~Q9&yVZ4v#75fS`~nuGZ_dRL@6y^_K1jhjANa+J%WyB7ff<{j=pDS|U^_<4NLK+Kj1K7EF4XL7nQo@SgeEVqY>OwGIGc<dz_8A%{y1&D6#Ybb^H%j(@2ZG&p&klm<+E$z?C72hz3KwP03G@lZX=OPfKwaiP!tEGppQZ4xx-SZC01R1~=7HS0z!~@Ret@cZdBu_$uQ)re#CeUtZtyn5KK*KdDOUWD71oZU9ywi|7UVaOWerh+d>r<=1>>s0@k!=;{-dsx3q|N~(i_Ka4?L4Ns8P{kn!R_I18~uT;%kstV^D-A&+ctdYvBe0vH|o&Q$Bgt4EoU(w)sEj6jX>lh;kt$UNb~~79MHSPf5xy9k$h+4SSm?`9Nl_SLPs_f)7-q2ii`<TX@CRddzUcu4(1Z`ZL971A6VEXrv~$Z0m^q%!PVX9)OkDr;3_@FZKopf!npjORU0K+O-j~}exx`*mQKvM2%r_8VttgM-G_n*(UjG3PAdfiyVHE0RhY29<Ya<1@8D;6MU;j!E|ha+s}$d)t)hL5vI{fl%w-c0ok`5y?mZK@{Bof<!I2(-(EEe;z?W(`XR>W&2&x^xGX;kp`tlWp03e<EWek5q`<{W6qEt8+VAcjGclKx+`6l_%e_&RaWb|cVN3!IwW54Yk(9`;YSig`kykOHy@8op@s0TNQ`J)(mj4`KM0*!g8VNYR$Nxb~O528e)wGzu#8qF?lX(+M_ecmlm0qKGGJnVQC(UTFa^kTCEFudx1WX&!ey)Hgrc}}TdIX$Gsrs1wRS~iXQM>WQffk1k8uIhyFpzTAUPX<OGX_sj|npkGAv8cPn9=~m=d{Q0c^hwTITbiljokz;4gg=&(rVoVhLxDI7MyfS2l5c_vU@A!Xq}WX>eJr3dqO!NAoI}16?NGKkGIZ4libPI5Z;60ph_cLq62cQP*UON&h-TZo6#r8B8dcF{N%h1$=B9bY*syyz!@QiIhP73Q93c~9G==Yl+UJ1QLy(#lB?Z$kOD9+^|GNWc1rKs9P*w{=i3RdyRrCdLl(A_q{?rRXzO(`>x*Q9>Oz3%rIi1bqQ0--@@+6%wi=hvSwE&K3@lxOb<$vz%uAh;0y{RJQ58?}vUOF}ob6RDQs2P(>H*FQpMi!xy?1FgYq`_Em1+IQ|zDC$xj9@B3fn*`%nq<)oUzrwsRqDT8(B>&Y*SmU>Y|u=&i9HuV80R&ecfhS-V=mYaVLUT7Q#P&vS+eFo)C`!1;g;l4l7#{k;oIc(<j9AErCrz_q%GLMt@cAFRsFpk0&2;>u<;h^d|U}d`0lefA+j-{#V8|@Z7l8JLFJ%lW{PUi^*#L_Tb`^X^DR$6{9{u{!8MD2ZfBi=ylGBg?21FMi$YOL5rDO_FobH9@tWk^#1%ILgjhhtNzZ1rjr2@62S3>HxlAY-G8@;hG9zBTx`^_zqmDnFegH_Cs6PqTBB-RL%<32kAzghGGUJL$X$%qpK8WefszjRycw+X4huQgoX^jqW7p-O#psNUCMN~>odU$Ygx7C*_5+|HQgJpUPf115v=!0CC8o8?Z$4ZLJs;Zc|11O%^&g4>IS?$nnF{KS>3j3e6uh%cGvU&G^`LHU1zm`6yRv`t^J@Idik!{vAXMPc*&cbNuV%RIBHar=yPu`(oEZtMev2TWZW7EJS^4RH+^jt6rK|QN?0@eDS1Y`C^(kv(%@f}&`aXi5X05e(2@m~xnpT3NZ5o9D>x+vW=szx;HYeSB7YiK>%XnW)?R>6khFp5pIDrO{*R*3~RE(iHZat0L$2J~(C!1O*I7(Z2-7mj!lhfne3hPa%!;u=U+N-WXH3WUw$n6>JJZ^^&G3imfssOHTa<$WsL@J$X>&XsCFA?7D@FUVvCAFN<viG){FJeEzg&rhvx`R>ik5K2D5Z>2jEpExJ!=d!{?AO=WFx`HrY5TSffJatm(svDec1F=I<hYkAf0cH;g9$ACXy&ga!PT3;`!N;>Y0Rj0O0<iRSLNkR)8$5HIbF#Tg_c<&B?*58Kyges;$ZlhgXt#rGL4eEyL>#dF80ZtZh5fRzwN}PLz^N$WhCYNumU;Uu8c<+roZ*VZ$7En`vZ39~E-$Em7Vl0-;>F|)5|FY@J&9t)GQXl=3xNG%A<QEuu4D+i`m2{&RZ@jx@sUAnhi7ddaz=bf_0lH5iW^L@3ixy74y-+GS0LvYJm{aFbX@COJeC9sxFt$C0Bwlc{QvLt|4#oOaWuA$(Ukai40fy`bp6BVFbV(w00RK<zx|bN<xVN3jOgC9q*e~@|9|Lzl~@Ft1Z4yYE<e|sFw*+%fWx^%0tRo(z4@DT*~7jE!JMELI}uNBLwfExn9DDp|31g*ElEJV-LMio=@(U1x}?sw@Ad1qudcN<$h0{g5LJJdprk=w&)4f)RLVb?{J#|U0O7-Ds}Nkc&)-tW?n)nXGi_GQT-TQP!L;qZ`G5QMCX9R5n((Rr=2N%J&+J&TEtAS_Wx9l!W~ZCw$DF2aZl;uxnYfVy$Yfe1*qQdATU8x(>Hh_tu5*8yTHR|9{(?M*vL@CDik&vIr+!MmPkODI@O3`-{Ei{(KI<4V?B~=DC(2!cBl3W{Ot2#p2tB`-Qy2x+M!V&~Br<ufoqxN;4av8Qor;YoOuws-*R^Y_+kCatc|MI8LiAdBD})6>B4G+eH5odmuD@ZwcMK^a{Z|V1ZD;2$mVa*3&*eH7fs&n2uw;8*zqxcx|9Ke;9>`emkg*_wj0FW`EVzgo{lHF}eOvSYb@J*;(F8Bsi;{BW&uc@(15OtiSeAQjrYvi&Yn0c?KTsZoFM<Bh?a#`tU3+WF{%3%RcvW1F{ZeT;Rc^6ri%23)lCPQlzqhMTUn5dF?o{u@6E3v%AKZN_<fe$AQlwXvseS*guJ68!8u<Q2#HzFxe$<*fY5V=Lc;OvVL+sL^!Job%;(Z-*)zvm<aKF&4+sE&%wL18q34{Xz0R<FrI1*4m0RkRikU((2#NjZ&0SG7$I1p)IqHUtNO}i05P~7G}^`>+J1t8#{xShZU=u20<Yuw8wk>`?m^S{??&OhB<bh*H{k$rCW?YEQoMZ4E2RPNl{_uxyMCyt&n@77J~^;P`N8U(Ubpa_&Zb+P_R_f7Mc^;Lk+l;?BRbf2BwZ#e>2pt}S@R~_vA9!DS~5&zX(i7bxy4LiYHOezTB9CVRP>8li0D!GYz)h0^s0F|u=MXhx64j1ntXm8jKUshC8*VxOjIbb$ceSU}tPu}Dk`bTnAIsc!&<DEQyoh@;kot#b|GP}C>T%<KM2q!(!-v%5IJVYD_FeFTc?^gSz&U;xf_49U#)YaS952~*3gArx^+%m{LPR4(x=kmMt-I=rIl`Q;@tiS(=wry<T%NPiwz9$gdc)2;RGo;8!$oKo6-oJIv#-pA@Deo5u5uwP);<e_;ghF}elaBO+pW!o%=)ZRg3R=gooq|I6-lMSG_lL*ppRVL5%a8FoEN4nrhTE~*UG3Mttz+sU6p3OMC54>K!epq6>`7A?Zt`+YF~rxh;FLTA%E(Aef*w(*sUH+UD}K&B{Z_XOxh?Nv_aY9_96?tE%<p6(`DeIFpFfN))_acU+po!L^KGp*FU8O$DQ~LQA!TdG+pLWR1lqJ)B!~AG8y5c=`x?y0+9Qm+zQi$Yot!%4YpmOzyQ3aVtkd6rcF?^!c>&iqL5H8A9#xHdTkk_wW_}PZUEZCN`_*yP2Zz=5IfWl8(H<>SDpc}&y={9en#f>OJ*kKAW8>+oZ*njS#Y}26q)L*2M1U><D^*IKr~(!tT81_pDg>k?R^lpCS7vFe&91RpDiR+7MKl!(DLu%3;~#vG+R&%1MGP=nC0vh2jg60vQ<(jpa`@2Q(;Vr(d)y3iu*ApP@DT}ocoSun@JeXra@(FTKzLxdSmg6O39?vtpNR(+DkzeL2Ng0th_7kNWY$H50Vxe6VMG>2J`xp)DWOORHJ1WXLTr<~d6AId-E5wW*jmO?&B{nkqGTmyg}lJ1C^2EV$SlhPiXc8uLj?>D51L&Bc#?$}2Y{L-Qg=iJf`v+Hv)OFa5&=pK427_u2*DwBAd9s~q(iik1PKpfa*Sk`R?2W>B-EW$MArxv2n}YDkcg>uN<bSLkBUsKRVbuX#^-@NkOyy!56I({Vp)9O-K~2XBAyi&s31!1=_5u+d@|bWZy-UB6Pn^1H5Qa0eAu2ycq0bF>VrYB!C!@}2x)jal^8dZ#gfU9GQ|gqQ9YhQq6Cd<Py%F3`J}}{Hblgf7DvQ*awS%m%R^N<l?zIxl%Pq*65(iwh%hRUM@JzKhqemZ1j$K-ERoa6<j~3If?=Vkc;9#-USJv!EKma)2N=*u4Sk)`ZGCy$GUQX(o<y?0`u;g(pMAL}{Mu>y2(!Eiw)VCo6n*~eoBBey?CjJzzsDlW-Q2HJZqBZk^@UX<5X|qn-@4*KMPZuRQQW?TO%rqw@2vzOkvx5n-LK>KFEulb(yV(1RrvuCXZPVhYv0P8u0G8YU*t}>JxkVFC;3<Efb^cJVZN2}CAXBEHK-??no0mg{s-&<87U;l2-)}-d6W0fyGfCeCUkxGB^-|aNW>$Q)$RzS_-mK^v+tL>mOt(b^)8h6QYb6O&;OBTbzZT+bKfXZGYD=jzV1HEm-?wLGnGi(M4>ZVhXm;^UC49K{i0YFkEdH97T;_=7exW`7jgOw)lD2fcKzpVpL^T;p1Qhi)othN^i{X%9^l;nFUo!Pd*$tJb#_<(moIT=r%P+zkfi*;eH{?r?tQ4McB+EcYycFI;zZyHm+iuPI2fkL%S}gHe-by5O!~E%VIYh~g^7<?k!~F_n8Xn8A(^c|hloGsn@*jzf6UvPyZhT#jUjssd3@Pp+AJ1i2UgM4J-XXe5i1%TFcG&hOV;u0D!cX7)s+*6?#|u%!HqO~2W+UUTEfbj9Uep$@4-SiZF`ACA-LH}zy6x)T8?o8uBHmJC}kUYdpp5G9%^H=IGu>osj%M2>QJ<>R8l75s15~1A)=rlOWR2QMtKv*&nxLO<x=14)$NDYeGB(no5JtC7w}bX)l_ZkOmP?hMm@|%9wIJzcoEnl7wKNZ)<rSd=l1%seG_#HIoaZMBW~TD0fJopOsd|l4)^IMY}UI?(;0%-J^R;g(_5t5FDra2IgS_9MswdtOm3K4D3eJFMXTyDbjr=%>6&=N*`Gpo*xjq(%U7MEOlDTBU>q||FEZ1CNe~m*(FMX5Ng@xTFET0P)e>?wCH&XAd6WAcQ<s_vRZ}YmFGahbYTF2<HKN;DZr{iQH?Om|b1;e>jf|{r1gbiB3bD(uEzDj`vUD?sPM?g3l`RE*u3ov${GT5_whCc4jq0=Na!Bw>Y*JQct8xLAsqcRFZFyJW%2gq?GH?6qZqHy}$_bF&nZGmV8hcN1X>BE1zywcfkq6d>78tU8M+}DGix-|42cTe*Km_91_A?zI0R<kVLR_b;Pn|nCKYJ;taQ<ER+{35+S$H=zR3jJ|qC|^$Xo*5F#KMV-@VDdc3B@T7k+#mTpE_>suYJ=;DIkX|m5Ij1vTVDbK5UF3H{bV|zPrYrw79$;Kp7|u`>OD{U&#NOGDHF(FpEX~!t=K+=f6$Y*UXyR$qnk_hxv}j-`v%KKwJ9l+Xg7$f#Ntofyo9?*}bZR>z+IKJ>I9kyd64k^~r;zIWN;^*=`+*bl-c&k~({h0?|*?X|MEle`b(^4qZwKVlr89&;QUl(h=u&{xV^<*&AzSYR|pbCsr;MAwq*NKSFBU>Yx#0a=_UW?kDI8vtKSdL^tQ}f0x&LRleSA-mIDXLw`^PM+c7Ve3=2M<ghWwH%LapeFsf45<26G<vG<7Au~Ci07c&%xE&Ze2>rH@GI5j0z7g}U9+AB4S86{sW{r?))@q^+^_Im=t5K@4RN`t<HBEIN&br%?G;6V>d;bfY8)s@=4z}|SWbPsFsme5DUeG;<n#r~4N}L>ony(&J9&UTj$cVPp>$T}QO;_y)2ne}-`58v`fxmf1a)#N7Fc{VRBoG2Z6E5_Gk5@zG7hOR8B+XbXmFP89uqkZZD)nyis}?ir(tm<3agdoYrnNbJ2=QLyv|fd2ucOO0Ri;q0RV|hsFcKG0e!8y7LL?G_3*p2`SfY{inu^pfi+0aFZujNxb&r!>Th?X{GWE@x(E+I9weZiM<ehgvz=r)SP$&xF{7({T50S~ka}M9N_u+G-UG{6v0>i2U3=JqC@#au}?O`i>E_9a<I@RXYcDese`SE(}@4a*K=h7W}Y7h+c)U>@v7+#5sq&R+8_x;dcm3vKd>v0uKglLy@$)we6UYJYtEP((4^0Icx9d!2JOc-wE$8>i$Kgw9JZ9>-6h?G+!C-g@YHnTw3$hd|q3mGY5Qj((~0m4QNjmjp%A!|I3^Yu1?4-gFkq9NeIf3UeC!&;QOTdoSW69rHNDfzS2eyPo-f2G$zkBbJPm?lEfrD%7;lV0Vy*WPoQvN6OytKJKTzE#Buh_$xMOq;q10z{Php#+(WG`>H{uR=yivG=c^l$e=<cqv22_((Mjr4-8`8VX4lky8vs%HpTTO7TDnr=XyqXsr9(Z_duAp`pPb(Ow88ZXdM8$-Z4*7g^qXi9aWkr8v{&FJVYZda4#;1R2T61Q6-s;sS!~!eB13!bDuvbk+2}nf!@nNqr<TCiHo1DRF_pxf#m+Om{unI-Z!Ci&EqEh|+>0r|<O}H;1ghGRQ<uOt?t53yPkp{`YWoE2ZSwlqChNeh$&f4#iU-%Z2Aj5Xz{ZE~|rr3OfF2=G_pusxnzimKQbSf1S(jk^DW<a=ak*$iTAFW3El1MG+$mCidfn%7y)CVj@1zbQO{qiVuQVw7}J>-aXjagPPSNlhV7&#0Saym`IL}<Kjt>LyE8}o{5E;U0Ee+Y=t-~92E*dA(IV?(R)HgtwJhL%c!P-T&QqNV2n=c0|S~su<ToGo{A)cXp`%jFd>SY50W6wRjG;^k1|?&`bf<nDIe0z!ji?JpeSxs$MRM#OJ~BOVab#fq@I;VMiUb&HDbqe0@5r@U=x~3rbZJd9*st$S=piBP&|tgr$cd}FbXP5GmZ@r&DK3FldxJxaZ-d<%CHza5!8c?CuK?x)&+{*!Xj!>Nq{m*SQ;OVMx%K)GFNvY5(mTso;|ZT#8I*R*g!T>DioE+!c!ER4YTx4Fr~&)Bl)`r#Y)W_Ue#-de4LW4!yOP-X-^qgO0T2FDj|*cBRzv4PrSg=;!w^1tn0DnIPGvc%@2x9YaQckwu#nSYaZEqbR<aFJfciPP#M&VquRO^ZAeH7PL(VxW6@aFvsfxLk7E@+gHUt~l9*y~nR|3F5DMmSJQf!mj)-jiNQtCOCD>HCE)<`vFbJSab(Hylp66-SjzLJVv-M@4EfMi7@Wdx-aKWtxhaMy?`3Qs$3Zc(21YDL5jZ0OmASakOZJ8OQZ*O!s6PQLwuYwv#43A@Tk$@A<UOy~Qp@$$7D&WfIT7!?3NDUFO(*sy#F=a~G6jJ1BiwYJmLR8g@mTxDA3HE~C%3~T;aCkZv;^R4VR($YqI2CfjQN8pXE}~2qd0~f6w$-TPIFQ6#CrpSgKo%-Q6^S7_@Z=^pD^=89t4<JwjC<pa@VSYdO>~{)zzpKEc0ULwBQvsfIuQp_oODPI2@f{W;7|z?a^ezW01`Hp03<F7a!RO7*PK&^8k@R5qVyay92FSFo=~4chC-&LeJ&6rY#>KU+8DGNgsq9V)I?THtWAVSNKl4pAkon2bdos{Thwx*wJ7C8YKfZV+0NQdC#_1#S-Xl8gH6OKfi1a~rB59$A_h+z1;uQ^VP@WJHcTP8lN?oBjlu&`Dbvb0Ttp8tzJto8B$x&b7Gi3s2bWEf*c3rg;^-lJ)a=mXQhX%Dil}i(NT|TTXo=y_U<IHwG$4u1OeHJNBXTw@Y-D0Ykf}rajU*zLDbvJEcdf@`5J%!DXhjW-6{7|d4ydqHS*y|sKqDO~x%RzVp#e4Dgo6eN;VccJ2}dV!#4yydXv>C(7%LSO8P;Nq&9yGn&1CYr)U1%~P?Z{{LxUm4hKNgIkU-%8xoA?8lYA~KQ>s`jl~v`DL~n99kGrS%E%dHTNkV#Xf|#l1iD-xyQj_liK@feU)uM7VpTJOpG=m<{vAR*|bY5c=EE*N&X`J*xZChO;R5Z|KfwVvw4J;N52kF9jGUIkC*i}x9vC~O)SWYVElA1!=BVOpd3WZ!Ctzc6pXz_vo0qu2?3rHelT6-#3gu1+mFv#M{v8{ZJ?$BdNG(;o@04y<K6M+FkLNQ{1IEiRfWV!&}%jk>@ji#arvbU(T)+tU@1OO-kvp@hG9Fh&>;dnG0PxLtPKD5Ee6U+}q#3(fylL9NoGSn!70LcIhKp+4R01Y&mp@&19y~JWRL?1ozJTuDJCjQN=Nz&&_8+HL>xpWLvLF)z`3EK<Fkv7t!7pXXKbkw>%LjzzfozF<lsDLw9+wzA^UN(2-QnR~5qP<Q>Lg!n`CB(LH<kGpYN)P=Tb<Ld78dIqkbhtPGMWtlKD8c*lyo;{3&{DQ_L=&M68Adf)zY(*bnnRUIIW31Ao1{RO6H%={p9ZR^Q~V?fbQWMs@x_6W1ncE0)@eS{Hkn-@$VfDFNLFvd{lc|VtY&%@Jl@NBDpD;R@Q}fiUU8laYlA($ua|548)1!L$8F-XRYjrR01&}WWN-$Mp*yD6o=VN4#Ka`+q#!JZ=2HAKg4jpEbdg5wV^qXr@+lhnSR!f*C_s&{6e{8$;jOk4Ab&=YHzGuWoO}}!HdN}*0htc4atDYEvG{E=I5%UKood_&|ARn!P<>V5e!abUuz@9NlPdRAdJYrP1zBzvksTm&wEXSOb``C#P-h~jw+=DZy!9naK8uZ>xbUGQVECa@FgtPX|1a?&6wTo31kXZBR0*a1r26gsd`d0Hqi>Qxp3c4Wd&>+!>-0l7K4<rRWVlhYEB;I5&n(wOZo1O1X8)rz!S3hFPkYSTW)FKu=(y70Cn6*HAz84qc9})aCCo-b<BlIzv{k&5c`mCt64#F5`+bU8{*F0jf$p!$Z~00q+Vng*17)4g`*&Krw9xblf}iaY2{w3~e*q~_IYY7}{L`9_#p36=ovas_Iz0&TjGKntfi^ob?RvIFvv7&}q5M!?Xjn&}@0z_6BrYO6Q$1|nvN;OXnUj&OBOM;00hsZ9R+aQ}s~e?6#WGp~Ot^L<n#(N;7>c}}H`7^YIJy{Zjin*2)x`!JXS0yBg@e-R$F!6}f>WoWtHs2%u+LU*GL8sr24c-qPoU)M9o4t^#eI_*)aiUt>R4iMN=_j@q-9($nu{8qUS&iu8E#!tUW#i&AQYpFkn9_vIX$S^(|9Wo^zu``y+2Y)u{w#sLKVZDf#70HRG=xt3u-n{F<gH)8cy&YD1y!QcdZBJWB5a`cp$QzxDATyRu$W~w%&D)g;iGkj9jUnZ>%u8-5x9ILdh<e7STp|n#+L?W_bx#K7g~k5Imu^2$(bV=SprAws<{IO3SQBI1fx)4stSF+{Z_X_#eiz+LH>%7JikyH6>&KQQTXaZC&<D!B>(4t70Q)MUE%dV=3}ehcwR30CSDECMaeO@2J138IOLV_TmPe1QVGy87&=Zx$n4Fqz~k<z}N9-PP}~5hX0*fGjNSYf-z;MxliW}rMKTaV0YI<8NOVwIw7k$(Qa@&nWfdF1g@KUN0fT4XdxPrqK8v@71rC0@(uX1$h-p?Oi^7H8!f|hlo^k81Vv2(xsP@TzF%G90iL#`R1}+)7GT(z<h=s`cb}?J)r-DT2!#-!z9-N=PTt?_LEl6RN=c<4F7v)&(_3FThT<}PT2O4-3kSD(2e^@sr4eboxn=vez)2NcT00^je(Si#Oib`=_h~lC;_59n^D5RAS}R4;N{?a7Hgj6F?bEPNEI<BPv}Eh!^ySqRvwmX6qYwEx={}>Ol*zKuWxAY$@YwK6ql{?xm{vk5#Q@?%2)A^Rv{`8T$<&Qy^_~L841UAv5V&~xM>l^w7doXGmn|Hm2tjynNFLrqD$VQ8?FiPsT(9Wye@YGA2MVH=4G46%A-=`Ugj;a~Vg1`qriHn(^vk912cA@&!n~JX5Q!ww5@aVzjlW~yp6?7JnzY|^Y!s<bGbdheh%8>~diy`z{STRz0?b6vjh7n&8o1h+W-FTtiWW@#t-Ks#kpY;#Z)(ZWjm0KQTg`AjjU+HhgmyKdM|xslvnMVWe}rpYt862?NH_9&HqsoRsl^YR*83`P&C7Uj$_)#($P-L6W9HO)w{nG1)05b2mP`o<(akDkYf~W%JoS*GD&E%c@=NI}qvon+Y9<@lw3nMi@%lZ8I66{gD`I^$ukL7bWHkPSZ>M(y6FlEF>IxAx6?M<}JG1{rFj99x{Pl}Q_{kMu!)bK0HLN9&s~^@?Cg}9m6ieG>A*~=+TNH+Wt?}avNraVnY&ci!5^F?1Yc66^GF}Gwq=}9FBR`x@16hKhana3;QHg&c{0BPGRbkhANtv0=8WFhQHF@*t!Wz~*QM~8>*_u0qiI{$%ou=`2K!XA6SHQuZ@xpxHBN`}Usu?M!Au4S|-}MO6=MCK##DT){Pb2}IBn~XcwKOW|7OLqJ6J}dARN*`}QBd=6-bVC9j_?vx0cMeX#vM<f+w|HZUP9~;jW?cSz+F2a#^hH$-{8>21o5uxTy%uo?J8L~g~NbC4S~)l9bbn3n8tSpaLZq*4?4<0hYWIdkRFI=2)+fzUDHs&ra6>73H~@eMm@ZC?G>|Y#sNVi1{yzzj?3G<+Bf&N5i-bDe*XDee4O%U*&&OSX1Qh~$!Dbo?tKV(lrNZaYcH|~!F2~z)Kh(K8Mwbb02#GQ%7%4Hh0EGpx{fWKSM0?dB(+V6hFxPuFS{$oEeHFifGlBPD~N5BdJ3VhOm!!Aj9w!*v0YIDQb*twG7@Kbf8hjzhu2_#JQ>e@Z3=8W+|QM%oAaXh0?G=5l#fdYRIJrRJEryU65sas`Q_IOBxXN23p}%(&2Tiv3Ph(ASRlI2e;eHJLno<R;MDZ;y$%xQmAq&(3j;Z>0UYj!n4K4@>pgwW5qo+OYDw?hihvs&>E}mT26L`pRJKQP9`$5qoU9b`Fg)ntPWDf_Hsr_L;40-qNmNxZxmnCV@=DecIQ42UBPsEeE^+zDsX!7#Kjd>J{MZt7b}2(!{g6}f{f(YQ;k0&Sfqxa6outIp{AvuEtS%v2dfZNp<W4fEpDu(??ktr|1x#nx)duST<Nvt&;+dvqzZ-)_>AdbZlS|2Mf2^egAir-MW~s8iT5W$myHreEm{^4+P{gM$hR&v8+hzy#1QbU{Vw@p?3q#xwpK0{0&jQ`h!DIF7*ca{<TmHHwExk<xq8|LB!DZ)PbzYJlVtGVQD;0}e`j=s4I~53EXT%VKi3|F8?+NhTWJGZJ#a1U384E)4SBS#LDYhgN8!Z?)fzE&-`$s!=l?G1mITm=i5UM?Y!oD3AIaReK<zD0UODw-W`S2zSVeq=S<OGW!fGmAYS#Ct;_erX-z<WHpT6<>I153}L0%J(gQGGU6-eIJ{%VLt3yiq9}#WumbI;RBb69sf{GjUY$uu0M-R+X$twC|#QFC{tQqj&OCzq9M?AFuYQ63dBgLQ^t+i^D*A>|lp`4G?&;I#aZ^WsZs?Un%d+$1Z<rE6;T(pWSHXV;Cr2q_2bZ!0HciOr|N&MiM~nW!$78T)B7_p_yUx1%D!~uL_$Tx|3@d9)^)yOmYHz|L{_e?!z3^&y(RFA#++v?H^iVT03=jP1=e@7_1_}fdU5BGRBHn=|jqapR2kNyh6cec3Hn9ZTMp*o8f68*@rCs7UnY{a%^nHdjc<w;eOQ({=X)>Uv&jPtKM69MK-PtD?$X?cSzf>FT`Sof~M}p#WnLJ5wA=Z|6rNkeSl0UqE%CnLJ~U(g_G1=PT;lxR}V-Hso1)n2y|Yf6<)R+*gVfsCW$QNbgcSO++{OEiv1K)?=CuHj;41B4bWyR@r0pf%|^8TP)XQBt7kGi7Xz-uc=AN~&}mb9W>$+)i1i=hb}b@0tob6g`FKc@AXVOjC-L-=_$+;yg3U59y0@vI#`Zp?@j?QtBbvM3<Vt)+vrJWg#L*=Xb5oqXB5}LVnwv8{v1V8eYqz^GQ@&p@s6b@zqWH0)-g{env0v9p;d<e)(gb=<e^X-rF}x)@(L-zGL*a&!!uCfJMWQoVC*A|<FX@629p0)FCM%GO01icGdsf?5GymE{hvT2Ma;+>OfyW)*^RupOce-pGdHy`x4p@a?6=Y|y7OVP+ZZf2;k8wW4E~`1%TlPh}LCi(tp3I{29HJj02+e)lhL9M`6XumX8_usQFm3jTb3f6utYIq$pSWagB1ao2S~x+`a?9>NC;|?rofPi{%+!Or&NLK_k(P7Z5()3*Q@A3HuYpjacVRA*goT;j5)=|^(B+#X5rBvz;v%vh_GO~07Da+hEZP`6&_pz3@sGHVTj6>Q)zE_lsy(>jRYVvCu!K2oOMUkfnwa;L-+@(NHAEye$nwTs5)=c+!TI-revSU5ar-G^lyd1i4ApN@J0FFH7Z36oh@dcjOLH=W;-{QZN)V!~>e+Ad2hA`<8XgSiLm*Ju?^FyzYtw;<FbHLvKjz4c-!DdR0gfPaf1E9X`j|^}F9E%oGt3tJXA7d$N=1=fg@Ipg&drPeu{UZI-TgK7aP>j^aax>xX+(n}3RV_!q(^#Kt4)CU<0#LuKjacDkFV0xP{cv)F;UIQoR-E+S)Twv7Bo4;$7<_IsNf5oy~o-3a$Gy~J;;b$A@AhDs*13r*N+DblIx9K(BHPHL~c*%HuwY9NpnBc6|{W<5Np_2MoL11SP~8Nsn79$um@`@m}n-1NX|;iF=7+s*?tuwO|v0#VFn#YkZLHsl0Fmvt(sS$dNYb(HsK$5AgRSs+dI#JL4i;g!nL|GT@e#*!~{-T0+2(GLN}NSNz9eY1On95+7`d_3H~(<1~ehJ{!V2eaJ2v#DGKrke*AO!v{K=I0o$Y%%!?yM4L15)G#we6r=>r_2yzs`Z7S9{v-#Gj43&OKRB9uos2P$6`W~Z19?}GIe$a^s(~7wWX1Tt6Imwt4?@e+XTC=pj@Yq0Im<*eI>TU}xWkjID^xXbUB@S99sVs_C&%A|7;ajTm{M)}m-^+Cz#pKJ^=r$2vUi+Ztge?%(6^L8%qAn>4Rhjz8Yx5}Pv$SUwFRS~ee5bOXF)%fFQJ{h-@IMRU@Hz2NRi2{G&VzV7*Vn#0Tno5m%B{Haynl0e+}W&KKyaNfItQhG&C3fDiirI-(Y43R_2`fDd-+e2{f<VJopF8<Z6tLwZGbkQ3558?cVfKj3AInBU;8F0>Yxe1XmqFHUE%utT4)Qo8S+~u*vyM>K-Psp+8ln!vCtxB0$^kbh%i+LnD!}(NR)Yf$AAO`^tTP5X4g;+=td(P%`bHbg28Ld;9<Yuz{S`7vs(0dz(t3dJPRrLhAOO6Kqn~`Yr{OX07{2bc~e=+s*o$Rxoa5oEk-|=D)W6jF2$00znqMuwEHpnnizYl%iKB^1o}kpWO4IX-}4}rLq6;tPWrnhLa=FE$+wU7sK98p45fBoTaq&uxdZf6Ady+<?P(s)T4*5hnlZbbNDhSka7CcnMPOD}1ycgusTqiT)*hri_s;5bpj=I(MK=Vk1TdZw>>&uXkhbq|Ue~@i4(|)vk!SC}6K!!QRLQR{te^?9mK)CGQ*VQ~M;(<b`hX$PEK&UX|BK42m3r5FXmwscDyf&~skjw-B|m@%sL>VR#;zxNu+K5hJHxur%2e2V2tB|`*IrJp(v^G+!YAx_D?8`LHR@1U9;xxxnSwqAB6B*pr!}adF=ypR3|`O~G$rdL4)t(tqvbx;@(%rt;Yl+coKgT%Sa^Ht%*#_``0ZNC1-25vW021SetYyN)m%|`XBWBj0U;qWg50f(C#=eHa07{+tQTROJR1pJ0ChBjtLB2ZT))})#DExF;?97G{d*w;qCU3HzX0O@8RKIM7FU0MZNWUp_`-FeT%*<xh9N|E7SX8ulXeE%YFYgx+8J;I)9q@!_MzeS8kPQlRux{2fy>w%JmNu3rG&RrxU1(fhT2e!W(@B?Jt#whx=wQtycxPRdrnn{eGEDsL9Ob^s4r8vZ~Q+=gtU%R3L`)(tNeUS^YlW1%E4GPRc7Z7L=^tf<kmFN3K~yz&jhKdH8#!MJe1Hb>^pa617ACliU+U-HlGeQ72GK4;2?o${?!!?b$9>0dU%N@HCgfRy~f`LQ)h_K7m@}gp_BX-MOqUXH;zgc1V_N$<mn6>5K{IILnd68OqLCdFJY<m>$KTQck(zaRYSmxkc(z6`%JnFeKQBKtw9nTZ++Y&>S@vBf7VR>fSkjz9Q7`>iz~e5G^aeZQ;@>EFS+1<*rGS@^7qIUdNFbi`#-F<@dG;o79d7*2*ox6U5ESaG)`03{~A{AdXmMNd9N|IcGiN%YOXAsdbffvzJd)&pfX3y)Y7D+lo`a==;m?DdN8dr-fa4yTjG;n69qXA)&)^oUY_9NDz)DkOB)x9=<J>D$@`I!H~2HvT4U=nr10hASH&|e#aMvwk>pv~fd9PPEiTmlRfJxy#eB<;Pf>!iuR1wZlwibY6Owg7lp^i7k$K{~9y<J~K|932K&%+ZT^XA0RNRLR%6sYJZb%)Vy-mG9yz32jimq-*l^Jzz*S->W_y|5wpKYS-m06u@{=7hgVEH)@-HSB!0eT9F%+&UPMO~<QeM=phBMO-=oB(*9qf2?R`s)It_a~J6s|i)?A;#2BaOkD+h%1Pm1-zI$V5&meRwvt^>MCyNneBMwNw%{Fc;fguU>vA$@J1Miv@>m{TqedA5H5^gfu+u8CySjS;^1!+`Cx1&QIHa<^5J^WixMDBGf>R=WkM>MiYqB0N*N$78Dszmgl&b6&{9sB1wJ|>iEe&?F{0vDiaCWt*8<*px2eTiW{rtG8qrn)o45DHSo%j2$DG^7iq@3#o2@7XED#;CAs&#Ac;q?+5^)YX76M3Xq%{0jqwCwwJeAN*(o5?jc`qV0#+Qx!05dHn`P>+eHlFfRTuxZn6Rav=J37|LRQd=L%P;O4_AlUai~KDmBzR$_e~d-PCDFg&&?0ANlEKx0IoK{aIB(Z6^rj<lNpB3o0q3IDS=c1*;P2WPS`$qOQWL_BK!IFKdEVldyeX{<BDY_-1j2Oec=UzLg?wLiT@DyBU;cM!2s(5|Q<kC~FpKbPL0)Lw@v)`L<6U)o4ujfj7RaHR^Xu9ni0MCs7E)RDQiTY|V=-I}`@+CTqP*JkC_OQR5HnICYW6t#8EC~8G30#zz6dy+=n369c+HE1`QG;jSVi_v^wCKP&KYew{Ga5yCTzl>+13NqFqR^Qdgq;;OFqo`w$qs<ZfIJ&EyJmRlq&ZVRzAgpZ+bF*-YYG9QK(2RS-c)tAf7;V`Qdg^Vr{>@JjYscLv>2qeq!kvdV7Z!Vo>EsP&{Y!75mv*vYFm4NVtTQmhoYTVe2jbqtAOltEjn&4sMpl4P|aUHiz*qyDYPIAI-x)+D4apc}S^hY#KFi9nzF@)wzf&zz&Pbx{@KCp;ie2;vP^zElF4)EYQ)3vLY&gpc$KAbHkO7F)M}kXz6-mhgrzi_EYp+m+R@Ry%n+j=Qx2*Txr*y>6<sgNbg4qwv3)%TIR$0GoUQg{u|tu!-bvUrrv~;(0@wcjn7ST7)^IbV<Q{dNbeX6{GQZ4AN0=oMTkU=u}_*7sBEwo;VZ$&1qp0D1PY?DGzV_w&BaF^_(=^|Tjxzvv=(LJiH>4%NI9K=?!Yh}LTF3{1%)9ASnAifr9>m%L%;{L8P3{32}aH5<iInh2>_~t$(TKf3$!s~9j%IneWpnN&odC(p7#@=cqjgwnddQ8aBI_Ep8qB|+C~zV1E&8Cfq82O;I0K>n@HEB(xWB%#nQ1rMLhKgo2DcldO^ZT1}3R=$h+)5x{PjtAW{i6LlZvfi@5ekXBIHT8PkWo#!SL6l7F2yB<pdHF6H8K?D_$?a{>_3k`C<ACkZSTq;zKRVB5CM#TF9U2!r*+6z#2=rbB4R&#LK9nm(|DBC}A@ZTX(70vFSq8>#74m|$(%O<+s{Q+OmA9LfUlwz$I#ClCn7pSJHVc`6hrM}k$$udn4|w(f@&J$7JGOyptaGt@S#ty;2F1`Lz<!O~@rr9A%(60J?z0^86^O$97C95Pb=)<Zqp&?D%#F)J>2wq0ucOdZQ<TiV74&K&C@fnbTt-5s)H0tM1}Zf(y_1$$|o^7VQ&VE4uF$$Z%Z-d>1O7y6n57MIQNm%x%_O^XTe@(w4SKuuWszkp^Ei8y3oX-wN)Pp{2lUXEC-$(}%%8g|Y&YR(uoA8!|UAg>3#pIUGbF~MX*U$5Y}ufkDW$HI;#ESW38u0;u-&QAFTkhUMOh$uJih+2Ls6-h;iyE<e)&{!_Or;(8a-nl-6;TXQ^sv0u=L@wl|q|w>gJ&YcXA6EjxOeFpy#&*ZlSy6%1acUPtE(Tgrr0q;ZL+k!HCug@}T!N~UW*{$zp49nkzrK$HA%oLC+`%&J;5KWFTK!0dv>ZhRZAU|0KnyQ+uMR#o=()0rk?_dLKVSSM5A|(^+2L6hsYsvs8sg#Kv$;W$3;$GlRZSlYR+u0rkdKf;wzC>-*G9((h}l?#n5~ZjNn5Xa2z;1{)$#5o=r&62L@*HAXT8fqu{VM`>0hSQluTKGLFeyPVtjE`xP8Vqo-)aj<sFM+^ILZGJ(37Uf%@##QQQKq>(VsP2K(opPzi(RqF~;}Pd#>=?H&X`Lc9*?>akKa7N(L;gfXgIkWCzOop9vUCPCD?ApV+hU~>+!maBwgB@|BinrsN8`kKQCPEmX3G$O`qLc1%VvZ;Y^?!!&XYJq0Zvdn0iQAS--1UZh}``_FC+~F<3r8GS?_0UcFKooZ6tC(NoUc=r!JdHatt{Jxy;)jv3BL<dWfq)8PiMcH_dn;t%zZeRPy-x7OtL?5by(X<p`o-`g5Mo{-7u<*t7$Mp&ttO}Qs)C{@*iQ$GD`Vh=R1;ce@IIv3OVD{_tJqft0`%8QO6-U;F8G}qD5v9DZ~ayG)C_zVJ{p^xXfV(eoqm^WWvzC5{(Ux(4^40jT;T6}svYyH3uD7csW7@qTVwUpSjX7(31GKxAcEY*_8}-VDjFru(o0?S6e+hD?vpJ#+*xcE&MWsIOab$^X?SFAY)@)vyvo~Khk!!AOW$!Qie|*eE?aS?>S*~HJ=+wZ?bWE<h&rrX6<t05Ha=f}n+bNf%1Lj>e_5c|AdG*jjp<6V6zb0KQ3CE)E|=8dfz}zzniH)DYJ$LXYiJPaCaVY}$;kwn<P3`jUT0*`cnt+1bmdkZTv?v`8TV8Xps9xks#>c|9x6&kH=6PuTLuGnTWYoo{*A?U2PSwtfW7RHTo9jHBRkRX(>0vc8FWh96#bczuU?)e<euysCgDQjQNw=R;7<nx!{_tn!}g1B2J|2uHXi(Y&DF|w91jLD$`KuKbp$>t>Rqbs)8|56qP_qm>hdUoQr82hIJ9)(#0x~1DL8uTnq>W?b6plqa1(NBPUc8P2_Fk|=v@X(^pHH1LfUN)JbJL<p9WNrw&^h6I+VbHg!^aVMW(pOw?B0MX*JQq)%0i?-D6h?tdszK^qB%mT?2ZaUJb-<-YaP*9$gwlh5mk8XhaApkvtHnGh~z;yzs@HqC1Ti-04v+VE7yzmblhn5f>}(;K3W5Hmmp&b;Qd;<E(50Dw8VLF6SDHjuC}N#QDO2<sXcY>;rQNB}pOb4c%<*-2sJc;tX^d!yQ9}im;kF_+ecb4_Z`{=gKSyvB)h{&Ek8WC|Qu&A)>wFK<Jh2vAmt>_yW6Yec(0}ksO(!<RCOh_9Lk>TCNaBM{6kirPiX}o!23S{#}#cQVBm0^G!jc*;{ns+w-%i3wt}K7Y%E+bOhBRn<@f0RLaD6wKC@^EVw5Xt|#&*hr&~HpN?{mkgSxF84fE)nsulg;=(f0xC@NzyW16|III3{)$(#ffsVaQnWqiRuy03EjWHrE#)OG#MC1UBRlye<>g&k?ybBJKDqWp=6;Axiuf+hwt{TcTX$sKw=UtFY9TXd`HbYV67~^_ggUP=Y332$I&Z$MkXQhN0GwH9$&KoQjFQns-<$<fuaq!r5u-K=fk;cz7G|s9+V`EO8v=dt6HuEMq+PA7*=04XS=Wv7_8}iIf7;7D&7q72MZ;l)`bEZasgGN>2ob|fdlwj$cZ~RmiXa<-#;8y*1zILwZIV$*GPn`;<&PHy$A<6;<g8<FL)S2O09YVnbtDs{63f`1TaeBjZP<HixRD7XbmR<QC#w(A26eBG|I5lcet5Kr<2|_&|O#55LqNnBmbAmIdt-l`S*fg6|n=W1852qB*iK!E6{6V3_><jw=g&sYQ!Qo|JIIwv2=YzYcWM;LlVH7tCTdk!_TEFbJmEG$uU~2uxw#VG?6GPKMI?@?t?{oM$W(Uw&D_rKQAz<s*PR(r|UvUk_?R#6@vk;krMVt6T@HrQCxvn`zQ)BI3zIjFUe!Cw^plW1x-`v$%#=G#6vqO(UtEq4B8V$I#3}V#o0C3<L_XoKyD>z@=v_*OGqOg3CU8>L}qKSMDlID%X9}CS^AXl8zB>A}-HSq%CyA)4<ch^n#FO6fq-%~bRP2$TVch{r-#{B5jHG9Sss*HXv!>?qhbuM^ud;{W4+MG1Oo&F=_9zc<IDr|g_wm+~L5kRwj1;Ig!t?2KJ&Y`09QO3hx3O09fo579~?giDZRC-|ZhAPBQD-=3YR0mJLDNg;L^PM8;SZ>Hgv{!-^NXFKlaKRA@gM&`GK&^4lLQ-Y{J%lNbu*s|5d4@IxKu6SL@MlW>tjH`)5C$Ib$7Sj^+5Nm<K$#OPgC0wAo<mC9u%9sK!3bZ1kqn21Co8&K&y<9sq7FsdSw_iAf_SExWTndMHS&dfy}px}<eq7wkWsld-akITZf<!2u=QF&bFL4fy_lgAn6F2If)7ZaIto}*a_-=oC!|(EC1X37FfetR3c>7~0Qmfy3VuQFC$0bQ5?*20Gr4-HEs>I-?!kxZw;8E|@SMxT?gd%=%Q-INUxB7ES@EQ=>QQrl*bB|J(pgZfmaiWZCrx>QkxSLd*>#k)1~v&#8oB-)EN!PagyD>j7V!;h$oJNnfu6f9{BO|P3gV%CClkXH61sbp#mMw@7`%(+6I?I7L>_pTBDwfVgrBTB?=}@RewOuNwy8=NSrWp}jiWPCT_l1dsD+6}esqj=C-1)bJPxS#7AR>bNW2yc-l1ofLLrJ0{Z`Jm!TjZvgLYWqZILQ?jrBFI-i(lWT&Up)Q@KEdl>)HGcKmKfgGQUcmm@M3&7T*|ZIVDH^d(UO+3zJ_R2fDuL9<0c=vtztS8N!P^iR>Z{k~e}caD0uU!XN#VBt0nM~}Z_JvVL{rzU|x`^-(|Tp+NSOMrHLHHl8t%S1(KTc><-4g~L8ZOAOGuwoh12SapJCx2Z)J#Vj~^&n|wN%{l_g-qsa`i-@6XaGzaOaUf?_*@kV0rw?YmBhrSD5i(0A%Y_G%Q`IN@}|a@Z!$SHT`^%uQu3eU^Lp_gW^jS{U*U-?6l|%Sd}ANlVSw9xb}<dm6}*HJMT9xSD#Qt~EK38&!FZq@2UaXho@^bql38I~*8J6h20AEQT0aW70p-Hz#cW<8c86MfTVf%F_vT)cgv8gA?zA~Ub6-_r#kpVtD@dDeA$|w21EVY#=CvtTFi#-i9=X~y*y-y(<87yrPY#m+x`3KH4Wr92bmmp`B=nN_srl32)*d0|^I4m{_`3<kWF8T&lK_yYeS)M1c)&>;rGi|95N;_g6b*eA$u`kkZKFY4*$|%FMYz5<IHMemX*m!cOn!nP2zVxx_>PqX6B0WEc*{9OAi)&X8$snPCP;_!Byuuzw941x7G|j-b7h)vMVMc*r362Gsgv4Y8?rPgFQ4%BslY^uyoxOVLcF#K2LhB-?LraxAG_14KG#s*&yn{+1R1~&eihle#m~siEBm6%Jd0T*7^3n=V3)ID#8oz#9byk}1Q3G1wQdu^zLJX0N{cgM_3nOf>BsEUq}Tpc4(48bqLGQ88eeA-ZIFfA;3CRqD~oC<DL+mX1!X{#6Kct{wa9xZu-I`J{<LV<=3ZPHCfZ(eAsx!{2;;)o)SrUoG~!T*U{L75-7;t^J)rY_oLK$>zL}hvIuOnowdIced7dn-!pweA;O3N1JS}$3vze618AZEd0_JQS3^CQ6IS3S80?R)QKm*iETJ4Z|)kh>icPatGhX@L&!@oXif)@u@ySgoOIe!eruiHUTP=fb)+hlKMA^7Vo`KxK{H1KsHjrCTTw+UVgd{x<SNj|II-de}ylsa{~QlfU(h>ThTJ}Mi@-dh$UUr;mtm2M8XOgH?uqeU>!6?g(*1LA-gJ-LF@r+L-T?PS0ham?YfRlTpS5I&8zB#}{M$Ry8XU>U+G0p+HHxG_uU9^N2ZvZ*@iE&^gI=OhweA>kIdsMUCtahtPb<jgt~J&$WGrkE(1x!P^|SxTq>+)B--1-1DbD+~S=5*e%lpzL_R;{vX^jeb6HBqnlRpFBCk%dj035X_DO4F6u3_~zVG^fgojQqT-IU5lAI`eY=F62U8?XY=xO<2Xm-Px|NI>AE5L%*Kl7Z!S;}ok8&Sf2hvHA!T`BUbIJX5chsC?^YsQtE5c{KPdA2MXDK5jBBTMTkT1?`#9yJFp`C1PenGLLYobDY=;^DM8yE%{PEpE+99BrssZDGG%VAAXYQfQW&5tz%?7R;1?i6_MF_t-D)}->g@PHz5138MH)s}IUeiM25Rz_tue`0TmbR|jsJ_8g7@Fz{L0#g9dwg57$+nnwwzX0?x7v%Ntp11?xr?%-EPm~@_Miw)HrGwgyzE=r`Y6I+a~XB({(%9v<|)5cIn-#_dy>1YdWNOlk51{#Iov)I8#&eAP*@0_h8Rq-Xn|^HX0`qjP~bHmyFKgxtg0wz^bgLY&-U!cq#3jTCKFm<)7J#OojG%8^hRHS)FBO9Owod~i=YyEOCt^I5jTLV1^l{5FS7oQQ+%6%NAj5akg%gLkMPcb)8@eGef^`S`m3u>j!6x(g%HK%*3;B-Gecd4G4dgg&T$c7Vi5D}&@<0C1%Bs)Njdw*aWHc-aG^ng0OkQ%fhUB+2SPw>N%SIVFT#7MS)uAE1VvT){*UNxfBH2Yw;?ios;8h|9>Ie<J`q+`gSM84Fd!RvG6;Kw?W!HoVmX`a#X5FO;&W*<)&sal;sB(Wx_hm&wJy)7rVqHeIdpWu+q#6~NPD1J%Dx^<jYdp7hCY?SV8GGXhBelngOx%%(Y_?B%!hy^1TAs#au(|pgvrr^a?<vJj1QQ;d+QXq%^*opzT?l5#f)|z(%NQ2B<0J<@bo<Hwf)4&@;BGdEAv2crCCJi!3+l2tP9tSlg9Emjqex8&N?La!5!|HBdu!j%kf0lD3)5<g`h;H7_V0QTHL1uM157_M`WtD%cRatsF!mEA1jHbYbW5~Mp@sbe%ZG<h6*hCo)&aix6%Ph{NB(|x>(59;JQY7m^L`O!)q22aL0+W{8+(C;<Fc+ALH$cGCu&w>$#Z&y9f{nBaax`5Xwqs%bE;p!L1j`5AJ@kfvckoW_aW20fxlg0I+xf^LiH6m}rqT{c6<h={Fros)wwfYJA8J0wR@&BAq-*O?Z=A6X$@T+ssVV>-b~;CwmzV@N%a;4(wg0^_UCxBKYr;Jf<cgRsaM8n_lP|!x2_#hyNo@{F_|xfMxRf#c&nfI5^dEqeyac)Bh1$ST=G3tz1B|het>YHE>+r_Ea9>w8=a6{j(Yx;ag48Iezotkmu#eIb3^+@3Ml$O)=raAHF|2gd46tG0kerxacS$+hV6aYXJ@qnSfZ?vS$h0pfmuGK6q^%0S7|#js=vGwxQ@24yXeF2^<-{uB<oqn}ebFM1s(%ozWA-l}#m{uvUC(>LTr$Xyk@qi-SNDa2ozByYjl;P|Xp23%)R`IEaxDDUbK>`_VbL>(|f6bR9dWo{@Tc|7gGMNjqWwhe#N*=5|p6)hgfO8eaVlxmi}B)iA@-)vT>ZxKY+PPS|>j*tX|FE#UL_@^JQNc~|U<@E3%@E>re7u#GF*-nj^Yjf+K?rW?XaH#9u|SGo-JUPrAuq2rk@IwiGgN2s4AWr#Bd*nEbam<nK=!YJaM6FPv%&q+@F(vMn~h4Ie1(*>;ai(hCf*<nxCk?2*Iw1c9bpK+uO`LEKr!OaNQtQ3gs8@htG<wz5VT8=?!G9fm{+F7nSpf0{zhl2ki>;?`Zz<Z*NX3!if5Bo52bq9`NR(cZ4)(i<_3J1(Q9uHRh*?|<S`$UDQI<F0Ju-8@_cD|UYYg0-Es0RDQvNd6AwfmP>a6xXin+GOEV%GA7x&SN#=-7h(15$Ltg?0Wv6M_OVPzdnDE3<US3<7K`2CapGQa46|MoY(C`(tEdiW!>ORU6-l0;|b2%izZ6Qtg3pP{E4gj7cke)_k-^8}T%2jhjD}+U&y2i=D%G^K6#Jp;UKv$OJu3k}Xt$t1tl|n-EFXlN1mldAp2iobsz<Q&YPVT;K+S@$vNCAAj;8xLVx3jPw0Kpjt8eq9r**7<Vd9$giuHiDn$!W4Zanw(?a#y$sS(_YURVL6A#EA3u07!<coMZ%o4=M-nue)`XEqo0N0`b}K=BL8zt$3GM}egM<x0vn7F;!Rq4&>jkWw_tZ@29&K+;6<@##x8N;f%T7yWi-~nh&Dz<`65H{@#u65-O}IH;)YXsnxOM2gx(5_Oj@Wvf3<kw$Pc{BU6E6vdA8<$@jtZ@)qy=wwTZqq=k=W+J1Q4c_$ex=!;GxuONIs#b53ufUW(tPE=9~@43;g0u4`!?V0p2~UuC4(q6Z9caH)0~Ful~0LgT9M_V5m3$IXholvQ=h=Mb2~p_FRg?2=Au-^?8?&BNLZkh6*;dBC-hj?-r;t^j{;*okSM_y^ujbr<|6w&$~dZm7`vqoF^7ggLR_jb7X~<KLB94lQH^D+ymzDIVrSjJeS4XRW6W4fHy(BkTBlPT=+1FQgT}Q29ShkH9q5DxCxZwhwi}1Da<2i+CJMN^rEKTl+`jNa>Kr{3<$y*t(ki#+&WFBQN|3eAG0kWvjiF&**X#U^^<Xekdx5u@=WpM{kVRYbh;M<iHXAQeV8L=KZpI74~+UD2|8U0Cv^+chpuyp;0CpzFhkR-`&ha4BZ^(3NDECGvVEy{_BCbLMF1R2-y#E4b?bjL^cOa33$g*YK*kp_+hf3-2MatwAipTYm^(Rp9f8BNv{LlDzinp|mjnkSU3Se_tH_Ypj-i@41-)2ucETXqc0!mDrN_UUDh)0Tz-PUBPmyP%a6uvXF`_fAtYW5iBAZSsJA;9WO7ZYBYJiUm#gZ&keePcok(K0sU0t?bM)rBy6d8)k9i6Jvez;C*RdroGZ_>^y`z8!6YUR^Sg2-QW3zZgW=Yb)FA(uaT0Upxnq`tdBAMe_S{upV&bw8xRrZsIQzSfj3|ETPDw@v|xq>!K8xtD+<R?pPt{t55(-dgImC9)KMGEe+nzV$l2`LfINpin}=EUH4Tha<I47X6=1v&{Zi|7dR$(Ja?>Nfa6kbPq&WPFD1Zo~EhI0EUSXHfEg6d!n7##M;zA6(b(!Q!!UW7p&`!+44XM48)%8##GRsHiEGNItq%2SC4>Nlz}`Hh=eQGWz~ad>3w}FD1=ySm9}ZWzNUkuXH!QvgTBI#-h4pft$RVGHKN1%$Cs~g>=}h`%Nx4{EF6+VksDD7tU*fN3gq+WtS*yvt0ZNMgoJ#;#M%VLC3WH{&ZM;sIJ`t=qEQ3D#yn$GxbsWNuAO4oCqjL`3p}CJ5Xa0IF8KOab7Jl;*Y%T1T|~aP7>r(b<61pHGMgJsefdNVp1)8Fn5=XSpup~H`)5+7Ib0MhJhO=PB7Om8--=u<Q;YcP&nh&49i;H<McF#7H8!0I@$l=G?>RQ>di?Dx3C{Tdg`yZ!O?e|GM$0K4YJEIn0x|7peSZJvpvx!9Lxu-M5N4goU7to{f+V!`hnEa|{!mc$Li$Uf`1id!5uxlx1)&|0L-;yrAjpqVf_k_ulE47@xEAn-(Mj;)Ql3-MP$SMn)W%BNcoB5Zd7DExPB%ci^u=gGNQWvI?`b44U-P+=g%^A?DL9!?V>koWI*~v(JRZ*v|7_ISDcB3POJ_FuVY+(6DFLKYx)6{IzZBk*D@oT>Ink$4{Ak(N-8bCGf;hGj1M=zh-|?HspmZPUEv?;U|8Wtp8B^AbtX3T(>FT81l51KxOuIVwyis0Ip+Ldd87!Cj8R!lgS08OM0p+zU%B%jQUpi)2ZrInJZ*qzPp+B|%du7goCD+TGMJF{Z*b==%?e4!P5(tax)s_tCnOM3pma7lK)9ISbG0z^@I*I)okBZ_Yqdg>6HJRXbBv2-*($OJ+1z4!n_*jL?4h_$-DuE{K@4(eY+z^_+F|VMM&L5=Uf?gGMB~gXy9Tcyrp|qsDgK2e%vl`Vy!vz?$S_?SMFfXl*n#1dYMRGP8R+}RFf|5jU(#hY9oy9|V^1k|BU|V@B5|(jAmp&op(<lw_CY#%_rvoHHkL@m=#K9t~4?Zn2jISX`P{j<eE?nu2EN&3@EmH0MW7}SG1vrs0B2sQ9iQY`nSvhB3h&TD*`dimA_H-VhE6Da|Gdh}C4fu8pz4!jqaopyUp7fo_!jjR69q)*lfo@`^KoJ05oCXIb(#nV1!6ZTUCp9rWkXfvQ024+}XTXtSzx6=`K)T#uU*C@b(gUsMWVT(p6+YKb8goim^}(_uJfpykq-IC_!WRO5IUY@Rq)^c2=MrpdqfReJA?LoUgf?905VKDSB62WSOVqJPiL>8Ywnsr&H`h%t>)?bS*COz*ZK)G_FzhAo>~9p~^HO6aqEl_dSG<$`<hQ>hv&&@h6P5oWSHG2EN@1Pu3T7kg`#{7G&gz}sT;UiTW#^vu!ZeBWaHP0zJ~o=t_<kTNyf~s$Me?qU%5sNu=NvnYPfs8qBa6k-HgqKl&T%|$5I!^}d;Vv#OmU2BpXR8B>UyeiD68kkFW6^Kx^je4>}JF%VP>@ohQ8t#nKB?}cO}ePTYRr3e3dd*JLfz?AlbqVK>G9sM*#jckK8|G(_$$c|05sSSkiKlh3;~PU<ZVdnGV$_;6Oc4-M&^p(+UZ|Zi1jhO!3ufD&y>&e{lwMT*Eu`oycQIQulp16c;hUtQ~fvub`Rf(Kp%6A;XXLQ;m4hfhaENhOe;@j#F`JD<#sN9~Jx+nOF@4_AVoP0>nd~!!=qh<prLEXH^^iUL`7(veIQPc|+w>upJY>0!SpPiIJu^A$M`oIXR2P@Wea3L|>6YrXIG7q4YtFLw9E=Q^zJjH4O9OYKBrAOst_XX4<c&f|3Y-G7h&BPW-GjQUU-;P8Cy_?-|#c073ucZQWI%&B4%CW^eCsjMfxt<>JPsi7|r46-!Uufw}v(97E1VFa^q#)c++d+zU5E0c!wgk{n;rzdx}%C_X(jFUkndeji0?`(UZ>DWdQbi>BFbh<JKxIo(uf7VjTsL?2#oTT#5wj|iBn;?Gb6<Vi80ewJcKSDjqjQJ~DNk`!NANmEp$iv)@+N-%<4sU>6?s_;Ob9^47VX+k|k5Llo|=i9<rD6TK_j${4Qz9KfW>5Cu2lhCFwsI%{+$b%=n!}2e<R!{^XnP}}VN9_xN_Q@>b%F$LbLjD)?e<s)ax8nWap5e{#Uax<n;iCZv`+iZ9OO2ECKy+$_ec*uND<S1c3KylKUQg-!0CX~XISh50X;AV9XUm^M)!3FB3jRBFW)0k*YulP)VPQvZ(WuPe!^X{zRxVo^S|u+F#6!En;wZt*4@5@jM3x&x)A?aXI=t`;UnmPx+0E3o83!<q5NJ7p=uUezoUH={P%)rxp`}!9?rFhb+TRJdD`xnE<eS$mowN3R1U87_{o9d`(xUHKn8X63YFhIVZYnC>v?gXr8UCEXzy4}d&JAw6M2hfmM5t2s-7t}&S}k@--69-kDUCdso&^DK=lSYnf9L1EQEpokoE%Q^*5Gkwy6bHgRfT2UfT_O3fcAr~L5}aV2dXOg27Ba1te+IoYB-h{HHHxsyBxf;ME`JE*b4zl6md)`$?<@vM8}dcaSH+V$HJ3|HQkSdSgXzn!eW+e5mxHMKV<E$p9+R9F}(Un_NjF;C3DMjz&B;+v?Me*kzq<pYY!+Mwcho)W!<U4VMFAYra{qnokw+Q(i42J@{mIXQiM<{&@1t6b7T|Q>5IQo6$Y(W+&_NZNvC5=9GoZG{R~@01McFo$0v#N-k!L*bhq6aF<Mvh`X5f}2dh#x2M>xy&vN3{>d8NF%&O#x?o$RqsakE(crE4#AHmeG?i$adtX=1qyE?9XLO44pD&nU5m5z6TqOf2>MxM^Ohu)S<aC!8Ve^A?M!nKu3yM`rk;~mog8^iFdTND)+I#MvtzCh&E%{?ymO1?7O?x&U-Fo)&pXv|H|T5R$dpODuL->pT|h(SJog+ZqZjsPDo&5h=1bD|2UsgOo4gn$^S`eDt!Pu2H-e_$daiHWHe$uW<CI<&D-$Gc`GC{NF<DQuA9Vg}T9|14xSODf1)0lH8D=2$ewERaS;<zbp^S=@iUG_M&^9Ek*SZzElN4b4o2PcjLSB0?^;k;kyiIdNjCZ!X2exu~%>bi7$o(3t``a5F?xm|Udgh3pXa5Dl}oDHD<m-vzS}#X7ny3gRL8U}I?G!vhQfK@->Ymh9YD&0@xKC_=01&H(J_q70}wXAw9CN^~{B1(6N1eAfz_^<toqBb!=T>cv`F5LZ<Jbs_O$Z6aQ!5c`QjiuhCkrZF@DG8kL;&;LVE8ZUW8vwA{QCb4^j4#f)1u<RV4ucrs>PYGw7Wf4jQb2!ebS-#*}7ViidV-1t^VTd)^1#1Oy*o-Ovt3CKZ%A4H{qt%~c^0)wELPXN3*z!pW@BM~E9JJlb)5AS)-kz-)*J}R80x$NrMsTYGX3>3ECzFtS84!sdB&RDxHYiSSL~GRR(&hd$5qBEvXNqWJjF#6`Jib4~sliZQ<fuaV&6(X6a%+HZxJ{!A!B@!?*oGOcJ`bl!68z~|RFOA8AxsOJ5cIo@+y8&8lC7Y>-&u)85-97+CcQi9MANzpaCg~5`;Lsqdpb=J>MVK|k8VZBF?t&r?Z~hN+X3P%Px}#R;wf8iD*T5q>S#!kQ6U1o@KB_jLv$w{HOk64p&$f$lpg!-LlQd8GDOqLTm<L2MNaN_zc(_e)WI22i21?7e73kSw4ahR+I^(q1S{Hk{xS%yLSQ9M#fp+t<w}o@%Mjo38jM%hf}bwR238t*zJg4et-7pfDulh$!=_!?OK`D{7o{Uz{VF5L&y^jS4N}Z(|K<tYXrJVf*E_Ln<DdxN$H2+e?8?os?9Bh8*}4kGj820Tb=a>r?io4hG#+c&Rgo?OJS6o|>OMx26#fG7OrCio97$nch|Tc{(zpuCZm9rPKOZP8-p9f#S7HDioAjF@$|6(m;t3Xu3tEVqm35xmIDf^e#$oZHky0@1=c5FibM*A(3?W*{JE_|Y-SI2TaQ7(Vj?5kK{Y#$s)ryM`T^VG!0#E34${kOk65pAYn{=O8YCoWs5;Ae?*snnZy=RuL7lEIfauHTsypo$riugux(<h*-<J_L-j2rLcHrD?zWWko$LAj!b@{dSl{s3M?7;=qdz(3iwV1D5akZpLKO4f&fidBKw9}6B!W6fQJ{2m70-e|2_SSui#4pltU7ZS5-qzlJ@BymyRP4X-1F+)f$vz1g_M;cOMAcSF58~l^G^xA$0sc`uabLklZWkU9CrlJ#+#E9byE%-n<dzP{;*8+fy-<hzsDDxOSf-%UYAB&1G-~uOQ++GexzYJQ7k9@P>GD`Za1{tdGv`+pS!={(#pJwnJiv#s~>&ku2DADG6e<=@JpfWldI5idn)WlrqYX(qZJ7OhMEGla+N2xfeLLsAsfn5(JT=w6>k$B?EB_}N+fkT3{Z4;P<1B^S_J)_Uy@_@fioHH^uf_tGiM^L<#|G(uFW(s3OVEr3E9sMi_2FXGb0$ZeV!{{I+41M0@+GoPlO9GZunxp!xf~|1Myq>aDk1FqqnPxn}jciu+&aWm5K>H!C8d$n&kasbc+LYXm0BC$ae$K~EZ<-4|^2{!CjT25e1#7gpzaO40UQe)^;HtP}r}R3J^dr+sDZDz7n^nLrE>UE)`fg0DCuKB2VKCzf6}?U=gPv`VaH_>cnp78q<GV>5AY9fzi?wfKPu;!z0h7zPQryolEU+Z3;VtTLwG)5QM{i0llc-eys_V6~!s(PE+TcQsiB%0xX&p~FOP|%Bt-))T5L(56=T90Cs3V;cPt~4UYdBq6=GMK*+HS6IRLj#{LOMZB2_hVx-!zk2Q1*N+_m*JzkgD={DK5w0%bru-C63dOm&`?P1(q@{D)1&PQJqdMgzmiMg7jn)aDxB(=vD7+>%R95Fej1E62Z}e*5#n&X*d+5U?$2{=XE?)<Hs!#<Pq!CYSh>hw{bPJRrv!@5-eqJ2VgW5JwCgZbT!_Yh-mUd%&BuPTQvp^QYvbk#s&n7N6_&)+VCc2uz<TTQSsi#>d`a2X$^-fS%71_hOrp~9V2@P2<!gO7cpSEu_(%Y0({3rT8n`p(p-T)gPB}5*N`Z`0W|o}E9_t50kDBdk)>N^2EErhyeG(@kWWKbhg9wd$lGnl;N+1*whD#`nUpsweooJ2;V(>rBk?Tq3CNoscNQ@OjNSI%;D;h=qyp%wy%AlLz9ePaeU$~lb1WXqRd|#uug$liRy!C^lwk_Exc>yrl6HWnBfvW;CN}xU6vfq%nKQ1nmhWJTV?g@-V|#21Sv{-B1{o+;Iw@c!1m5tIrHZBOG^GUs)5}o9=&d0v6rCPYw(rB1_i4DT0+#3Q*;aecY^`zm4HaCRuZTf)ZY>*C-a^<#Z2$xEKc@)^r_-gQlI8;bb~039RBDd&xPXA~kHqNz@}U>B3){gOEy%Ok1b$zDNiE}linlwe=py-^%%fI<DeeUJaxK*oj-iIjGT8}=%6EcC+#WY203Dh{_gVTr3C=a0kU#(s1Xz}xL7l8|pvr`8!8J-jJ<ZKr2YdaMMEgE$(AU~h5ZOPRnOizV0`3Q^b*BPy?<@}C+QV1}ct8%)c0rx^kj=bzQ*bY?NWpH}eaSZgcmILet5Z$i|7vV6&$u}&NA9gL7#Ce2$l*Xdk;^d#WoEUD5ZSw*mNg)D41i(5v7t|*8D`jjcF~T-L-Ny|T8U$$>@-V=S{ZsWd4qh&n_E@ga^N62+}3ET>3+CZg~?f#rSp|}-MbC9$tD-uy=S1iJb{P^$c=cXYRf%0pkqWx7kB!ahY(}={%~h|oePs5<TOXJF|n})NX9hV1>qjIfS!ip9GQ;9XcF^6DlD-J=4Qmt@zOKS(EU)7nCKV?vL+Cm;3KORK>T4Cv>||<!PKKk%ad5&QdfSXnPlRC*{gjty=CSS8f>^r+4w$&qxTfQ4%U^NPf?t%r`Lb7mMHMoDQ|V15drd`!UyaR><1kWTrFadBZ9AmqX;PNrTq9Qb)VL#N2q)BDPB98BN<_z))Dkc$#9l1=N~qN^@-PLu~VN-Hk4<~085-cgN2ksv@5d%{Wg9l(6f#*V}|WNaruKrbGEz%Qbfy7MV}QeE}XEG=m(4kj7<CoQ86Et-Y14pojsAmRuf5U7P-I4nX1x7W7%j~R+R;NRS?q!$*ti-zbyfl5>kp%K`dnzv3g^tnzcXb(6mFuoErYl{Szh6y^NCWKS8(u4z{}8me~akWpi9uXPsGk#rVkwtXf<cGfXO;46ak2+d7RjZsL(EvdqoWfL#2_!bEe9H|98XXy!u0kaP!f-ZrX9;8KhO_sG#IRvSnU&7M6gI@ymrYX0sX9kmXk0Ag3AshRorKC)21*sHCW)2N)86f1`n!?dTWtT>Jf{n*<risX>~fKv_lH7Db=!;WXD$pOk}RX}(N>B7m)r}l0@NDQr-I$mNg!QF9|A&<JN4Ne$D2owCI3@Jb|1jp2^^j@{{9LLw3aZC$N!%Bmx{jT613i04wIzqR`5P+8e-jo6_<!@l?_yNi~r2_8J8ZF<-L385X_=vVg+0xzmtvvI(&q1{d@zcw_<02x;&vR^Pik(-wh`54K3xu`(waCVO8*!yr7ore|J5aIS!Oa>>b1C5z*0UZLtIs7(9nArP{6>e`6&aKcp4r{ODn@fYuRe!U@Z`h-L#S?odup(r+wQpEO<QR&?k0~h2tLM^EZq%Zpop}3VjkozpN`&M$hp6sQ<?QuhgW7`Z6v@yed1=>MA!FNg6jmt>oIq$!Kx`YXyTd*4jdsuDd9P!I-RliFYa;Y*a!nwl{fmlIEbF^$oERv-ikg};q38-kwmGiWmEaxFAz^xL`nl^w&<75fFOutS9BGSAhuFE*nHFERe+ArAq6@-FpX2#X{Y=x;r%~|>d%J74nvtaA0E+tKtr?X*&_nqdli_bXk`4WX&;%UB;XPR3^I-!vD>wMO*iUAE?<Py`+Vq5ibR1Ch8uf9*|uZWCTkOm^0{zelZz)0zuABQC_@7w7LyaF%iCtfu|5hbJhCcEV_TRFhcX}2u29ytQ67-qE{{zT!DoPp%cd=Gc;g8^$<_S<-zfXD$T(-ntB+HaFoWT)V#F~KU4o{2{;zL(5`LZ{#l(EJS*4`zY^gtcoWUzf(yG=WxP}FwO*L>mwra#ry9wgS`_52N?$P5gcR6!v*?I=dYBk0n{3Sma6Ffw`<S?01oYE&QfFfHH9Uc{08_bdra<lup0{6@G{O1H-bK`p0mBTs6q<PJ9IY^Y4stoM4!SCMXR`XKs#sRY^IE3B7nst4pl=U9doX1Qb8dobP+=%_6C)7fBvI<>WKsln3lVh(^$d=J5cJIvfBH5*W+Yix4FhcFMU)h52YM=Id<)MtpmPkcup@#jn+gd|w^;W>gNejaOSOZfwa4DJ`ulRvsks`f&oZn>7tF$Z&_lzqW0|w(czK@aXXk@Re(8E9AInY?peGeD+`4l4gYX{)Xy6Up@;}NY76F+^!`=H}nCP9xs5S&JW|InEhLt#*G)IgZMA%-9E#Al*Y=Fx<E03omgL)m!b4XM15kFJY`d9;AFS<DX)&z+>n?1*uVvk{Fde2d%U!LiISCWNS6eBFd~8qr<vFCVIm#r`ahv=a5?wc|c>T4lu6`l+6D*X`rmiK<o@iD@AT(kwggj9&&2?!6#?<U$?;U1hLVY<UCq*sMc_p($Y`H-;CX-9^iv+#!oCJbs-6A!6?WYNdzs#-PHW#})JaN@Yn(S^HAe7l(cmF>}scx;bZ4C|x)?Q<taomO4_UfrMweK3>|hlj;jOS9j~Y$~9OUIPuwb@%A|s?A9WJugfmD5VQ|0i$82R@n1JfY}6WV&3!oB+6&WIP9liK%N%3JPAY=_I@aU-|KfH<Q}q68%eQQz1!5X?oEcR#N8qIzlh_YfF~v@&Oi+a8czi_m@%3-=Knu?xtIiZLU7+{5XwraXCMQ{%?yDS)fKv}?q)7$KrTR;_RbNK?ncFJn7(9ZKd*?jNV-fDKo2*GYx72(S!&w<({jf33SwB`?9nU@#UhuXh2U{^$$ifnBFe0LP>9zs#WruKK6KQokYav*TP=*0KzU`74LZbGFD1Q>V^)E^WW*o|`svV+`3pGcuXqS`4Hc*M4<s05dU;M^7a863>x27+olsNqs;@U_qn^j9{HQ(YcWx7-?Mrv5;P)}V$0qZblas`tl#nmTe8VlmSUyt#THwJ+)H6jXpsVS%bTO$Z)R8n~!&$h*8$n<oS<ar3MnOZKWt0wHNnjTw`==gr?<B<_T2FQ&uLC5$eWFTRAxR>HE-N{>Yv5B`(4wZukiWyny$&<;x66>Nxo&g^~^dU4fr<Ab`SH8@+$sTZXn28ljmWzyYU{OZG_jj_4YsUS0r8Sl)y8*<iW^+F-SXlTm_QCCgNhyo^u7gIC{RZCxdggk{zSpPhIeBottT=A}<wH3A`p0`m!D{m_qOvmkbYW}z_-L-PFlF@3vz9SuHsF+KNr^7Lo$*+0Xw?Z=xxp*GO8DbsudsDuAIC&+{kO1U2&9-j?qN*1XDLkJcVhqHZsB~HHvnhx)aBT}#mXV6TPc)-T#Hv5#8pO$wnZdSnJPKsr%Q2&WOy?7Sik+`_{m}W5f|TB5>PWci~Ij*)xU2TFW9cdw-9^4G`v||96h2lPe&vPQ5G-qyf=4@y$m>m(rYvIGg${n2JNC{#t+Wy%%Caf+^h#}Vk*1=eGR!Os<CHX+t#vzc@^rfPb-WfsXl){cr68bcIO*X(5JX=Q1zW&Q9C+syZIXgi<+|~wf+u(D8h_&`M|PQKZ_TrsnlBFcR5!2F?FCQUm~-qV{gPRK<E6*)`a*Cjwd0xM?}V;dk`2M_Q$81z;(ihP<#Yu=-~q3%K9*!bdl_z$a)wcJi~gi9*l&>xRNuEp@sDnZsL1g>s?-*!<^xp@OZ?{1=TNHX$Hl0Hw0k9GAj)=U$xGw6q9g^$9opN`bbSjXj7<vPbrkEP(?KcIdPICD?k3daQ^smH??}o-EM%{gVdru<%<}hy_b1)_^i{U2^#A+R}UCJE8_d2msM^EPU?WFpF0iybrIBx0lR65%+f@>6T)USN+vSD*NF>8{rO9_-o?Y|u^(UH^its#O>g4{+*LX$bF2jC?1B=#hc16*$kMfueosiDgD9c0v@HAW&l$$JQ!eniY6Z6?xZk|?H!I+^xh>L?_pUl{eF#5!EDa8^Svc6L9AiEn&c*RAJ2^^1Y0sGqin^%R@P09vp!H;Cy-oid^t%HvQ`+H!V_318SX@HnmjI!20B`%BOx-RNVBmJ`23gaPAwX}ffL-|pTzSa=sU715>K2jovPgdwJePtPP*0qMDmXC8TCCsDH#%i^nzuwRV3Vs(XQ}_J;6c|m99%|MRg_UfUotRrcA-(?ZNn$E_O@a>Ia@kKplzqV*M%p`3x>@Y1*LLZWieyw2b2z^>h^deC&><V12dAu#*=mBl`bsjSk$vx<U7Pe(gAdNj5aT|2x*GtSgMPeMDZe4VDj3#vHDK-`*))^OyFf;-2@8}f;v4%py$Iho4vg<L}1Je?1K;?&U9oN&2v*X+#=m9%DY_2207*;7>JbPNO{^X7>Q&;W-gn9c5DCKv;joxz9U?5jAk*fEYZ85B8W^WQIdJzP@>7@I8l936O4F)s)Af=ixE1#Wa7pnYc^=2BX|lNFAO{9+&xL0G+@<BtvfWy?m;Sf9ERZ~@~lrop5W4JkDlJ6{O4<M5+nD-8+nXKs7GoW95@v97CKmcu=sHj<6oel49=%NPstRxh0kc=4}Ot#0Ane+5(AXYvty->J=BPv(Cz{`bIzCPX?9WHV<u$ofO%~I>ZK__r%y~|Zy<{`U*2hK{0KK`8D|C0VhdG#gfpV)PDX~uWca+w$dsGP%h7BKJ2drW4lc2W+7qE_3=_Jx;&%b>f}*()7Dn6kL>A-|edq|gb4aw`I+{w|jfk%DFRv(0FZsC`7zV9RQ_`D|Cb)ftpz^ubRpSM9v8<rdTWH=K7uFBvIlQ-N&ksR1k#ArH#6{c}pI=Sql4THaD>Bpr+helg!+(G_pmp=;luTkqEf46TP)e8$*jbh4IxQn`u9Sidnqr-KlQ}4xM52e9^?Flgt3GUjlL{WnCSI2}55ba)Vd$ye5EE)bVoC?g#X1}bTuZ5?gx&i6Wx2+PqID?-p{<M<r&*dVbh&n6w37@N$6&u2j8iXvbh`k$je`-SlbfNera+=<YX6$5o6<Iz6RC;;Ne*(rry~-RQ;~#88}%$ipf!zCz0X*XLKa0GP<t_Qx>8Bf(N`d-W-GW6?m+b}Jxq_k&Bd6ua>((PNOFAHjzid~>1i%lJaX+JAlIiSGJyzeS1o_WEw~Tuyx^}AS9_^48brx9CkC8ks2p2S9a05Hi~+Xf&S2@&i<b)+Z#!l0XAz(iGLNe^ZL(?FtcTonHS=Po9I>8Fn9ey;i-i11v48lb3a&K&!IjH(T^z3*HA+>{C9_dJ=zOKpDE9VCEJj%~Ax!nFeMCtnUW#uLMlAMHl8P@iZeMDc{ZjMFux}qOpo}L&%Ky_t0Bk<bm+EblJ45CJyysSFmuD&5cmggo@druSI4_BOTOy+p_80?`P2aDtBGrR_5m=yjR~UTB*BiMW7Hq|u$lafyyfC2O0t)v24*eRLwSmu}_RsX(#Z&p=oIzOEgh=@FZk52?hbcUB#c&XM$>QBF#Lyf3s_+lQgpP(_;{rXoRU5M#q@SWyCUx>RxOR(zm8l%kS?RAorN<T3NmOPC#B>OWgHuf<hGq&edY|5o4%EE_X%X-4;OfgNQQwm_vEyVo(hoT!M>@k7zTlNNU7_WYtiiXLW{|vAlNMwe-EhhL3|V6TwD@dv3{B6siLTfLIAt7^bl~CMX(k*g3<r)e+G9XyM_fSD)Ds$(F!$kuD-R~b2bR(P(QfkXG<mr%P9cp2#Lm{%2wQkdhY*{mIaj@?jnE#97f&JLM96|J^irVmT*6lZmkXz)3sWkQkAD{q#8C*BuMic61c5d7O^nd;Ujd~g{KEv}l+6}6mynun#5&%&cOOK?1%8D1pV$mRd!ZXo>*!i-t)#SvH8Bw+Mu~SrggwODfF#=!?adPy05q@%i9L8ae-^sJi47}oPQCNwYpCw5b5jGcRo)UCQ^KN~l6L^cye(71lJp*C1ykNLsJ>2pCB0*hWi6>?ZNG9}IB&&4bE&=GD;56TQ93q`o;aviFdpt@#iA$#i3i~UG4dyrRvA3n@XVawBp(=4L)2{0$1!(@XOzLyk1TMg%>P!~=+xM?z!Sh)-8k`&EiWNRZ4iO@O$jZh%?B@zFc9`1ICh1+Vb4$@BY{Vhy3~;XParOQkGy4Ak4-}-poM#ueyZ$d)zez2g6HJ_1zu)jBVJ>+Zm605S}D67-nPi<$@_DQ`TW(9`g8F^f8FFuWT!^~3>IGPMQB`Ae6Q_O&$N@h5d>!u1%oZaq{JJWqH6Ud?E_P*s3IZJda?uKzc%Sfi2g&tG4eh&0tqi|D(p{4n0BSpBXJ%xnj(R)bjCfSsZktb<90rX77Yx{_4~ySz0RrA{=Fg(9n=@5&&0O-W(V*3dAZr+41;iTGy{6rtOC#IVuqX3LrHiJn=$*>?pP{x8fLo|CsCj|t`;h=7gVyMDLm!d&xWy`OfyLHn@#}u7{?#avG@ACX^?N8G4BRU^xY)v1t_^#^KO=lPuuJ0CK!v%2h@oXn3~tC%Yin+2BbxemcF%y0j9QDu{C0N#G7D{W>Sy#qzp}OWW-Lfznr4WNv%Uf&Q+3q@4SpHZATNM1*Y+S^u~@<-k4Gq$_0o!yabTh3m)B`Av7-J-v1r5gXAG|CQ)jv$n;0EjUT5nE{1N$yimxc!pI+8phc+^AXo-hqC5M&>Bd(BBZW&GHO%|Pm`^t~Cr;3F_ZA|>SzH~nwWMCK+C_qGxh@(}#yM6%Hw%kK7#)n5RWWsLiLg{h(N}h4pegHSI08ghwX6Tq%KVO$X5%^pxGcrDu*7%ESfPr<xHw4rd1iUa=m)R4<#`}WhY4CbfGA|e>=4R<cBzY7PuqdQSdX(47-J~L`dno0!KLRTBinq=73kWDnR59BHn74Hi-t0xgPjOGES4canhF*!{fgU%?n7-KNA#>c)zA%F{QxTy`rIUix=jC9#3%hr1>%=C1T_jqygW!&o^Uac^0!MT&XKCg{s@C#6&k50n+oiG`1CoT+EZPMG^eWl&7S6CT5Yx`lo|&6{DC6Y?n!-OU$tBDG=<$mfa;WmZZ{b&tR&#<#U$6qrM=ock~}kBP4Y)^DQX9tR@++O%Y%r&y5Ecs>Ow9#>fxa_LN4Y)qyNg;!ZjY4-HC@~n|a)%Qyz~Rpx%pjVRA()gCLiBoJK&gN<m0V9*V6Pe^Sa@){a~SmDMrYgLKq0_XgyVu&rcvn6LUAodN@7a63PK%jE3pN+$49>asr3+qc6$P8d}u>M5~IGg?2W2W|r6VR2-d?qrTs+;z*LeMhuXfR6$tL=!Q~2K=CSwPhy>LBTre;dSqyr4-WEb(C~G3R5W%YW|)FYK=6aNHRQ6irvZNM$)oa4;wgUQ%~f+`HbG^0Jl&W1k%pk6l%*^HJZlL7|gFS*hGL*$pdR3&Eja68s#{&KxeGsPbBzn0l06Dw>2Ua0f$w5Uxa-yAq|SWr0P~Gr#!ETOWYGe3_27d-9_a~PqbIKzBr=$bJPjIifMm{q=PDVuYh%e>Zdy<L|jtN<+E5_nu+#W-L)H_7>)WxFNUU^4<Mn7V(SC}=~GR}-OkdrThL63pxF}oMOVM*ax9N}kmrzoR0X&$ng3OKmfwUhfm{+#(>M{Q@F^I~p+}1{N}##JRR2OssvaO_owcjVip`B+pfHKy4J!QWMvHl4U#7SQp=^RgaVXRlEu_y6U8NDy+ZRosp8&Zj6Z9`Sdx14vL2=UVvc12QUV5ma3xcKcB1AEfX*x*bjdfvaQT}*r&{yH{d`uAq>E<$-SPw=DWMFbF0vWMk2bzSJywDVIuwRmlAli(mWG7*)t8Cz8Fj2(pwiO2SA6D^Sj)bbsgDCJ=WDysR50FNXNTg)hu%#+0qVSI^bqGEXz<~prK~l-FhpAITKh0G<arC)wU2k(q5U^cYItPF1r3kV_KdaIwN((@|{IJgvVb+luxUC`Lc_@o)39b3`It8OxKENG<Vo;@LRBoPV%LsoS+a#F51{_qqt1@lzh<Fl*`a2fDmi3c`#)weJG4UCY_W+Q-Lr<82cEUX4!FaNY42BP_Q;xJbp}bWgYy>Ruli)>v1{NLaxf0aJA1HNLZEsUy<{ui^V^Fo_y}ZJs@Yd+QoRIHzHRmAtHZdj-obFRz;ZmBr*GY)`ah)vEKhFQ#oi}=z$x!DGr?ZYKc4l5ok12eM(nY+wjfrP<+$pYcHH7)S7D(N4_1?+EI^ZUtbbM%Td?BnQD6FgTh+XB`&V`Ce4QPCID-3R4`jGN1-UX;4+-Nv;($ZVW%@~vR-eF=K6rv&xtO!=%MAkC+@mesho8Lcl_wjc@t&y1RYcN7yZ){U~sfyajq2jnK5HY#D(;HjSzTJU#TUwo>!miBOL<nEVhy(kE=ppo~EZ=7>JDU(XSakm-EZ_lg!Daa`*dKn)d?s7Tty=rd&81akt#scSm^yd%jHXYs5z(kNnvNmNRyeYjQ}~jIQmK7}D>pwHxcg3}vCDDsR3a>27V%bjG(2i<snB!S?4Fh+c+=WO(vHH(hx|JmJou`nNpo)^B2Ct`n`pF<GX_XE)xw@qMT<&uaZLzw0dvBiHQ8wU-1E&8ge1^pWTt)s8^T~<&bv_P{1v?L9Pl*q3d?T!&U_83FlcJXw^GW+#`g#&{fg!3a0bX|r$=<L8Q63}_*||$mb}SCF26W{28{Xz?kqDEC)A(LBC;}t4Y610_I?G4yK6Fsylhq-Gj93_Bk3$MSpTc!MswDz&VuA41>XS`ENxmvv85#At4|tSeZ}4(<w@9k7=<u<Lqqn5wcvNTRb&98pG--S-}^n228qr?w?qW_fL!P4l4xLhgm8l*h|&o-Bij5dW^ALcW_QeXPCn?8qDf}r-yxsZxFo^%A0+5E4*ER`8n8kjDPu;ORK@qyNX5TBj966Qw|m$V=80w7PwznSN7iB*!E?29#}c7N<a`a_JB%sjlB#SPYH^|Sb;5``Gfo*0FEpg-tU5_y@K>fpO?#)TkJ0U3tM*}1kBEkI_L`c*rB`#f<Bdf-+gs2kazGCbyhO-VnFwPp!XUU>un=%Oq3P&~G8<%KPxFp08bF__$r_eufo`_WfQ0k^6Cm_fMp_>t_rZEh*o!3F1OszSLetOhT8ELB6IeAdq=I#O2$q)Q<_%*uU5dPS=i1uC=TZ%VwIA;-(7k1&JK#$ADg8n1bzc&eKqbIl_OcE?a@25)Rz6rF(VQxJJI``vNlTVVOcv1XJm*Mls0lhx^43p;4M-d>gKE{7cJ2(y7HcdB7>_>2(j^%UDEqSQ&$8tBqa#jv;g~YDQf;*K%?RdI1R~Toznzf_;6zW%H2D0Y&CvYfw}=|;F!|VVaBuVI_j}nI-AYyC=i>HV9&afOJZ`$4o>I~5VjuPo%DSt$fIffp&pKnfmvZ?EFrfX?c<K9-wNu!_JX+(`cB&QXEJ>)N*bHJ*5BdLuTr`}PD*$74(X1zES>xad*p_6)4EujLrB+jtG=vNd&L^W`OAtSAH%&f+S78J)zTaQSy;HbuAKgAFOJL9{^6-vy4M_OjH6;#Sg?6d5<hQ(YO>A!z)1s4=dXR7Ew4SqgSY3qOuZiCrz=slsX?(x~f+EHKhP=52t{ZqIl@o3x>1>*XIb=%6%P(5JS>KIHco0o@2dIAXf_M^^y~scR#*In=z(VuX>gPif3-D)5s5O_G&1X4TlNwT?@0SO@XYTImJ}?Q-SrUJ(0(+amKrx-4ndF}nQ0R(Z+sZuN8`I@XvyW~v%g+&MLRHJ*>>0jnMC?SY60l8Agm;mD0s?4YW$v}9Ieirw@cXNVlX-yb*d*|sx#$9p|9h(sXm-DT;Kh<id@3*p65uSpKO?O}a8JtjS7EcHD++F9Dpq553l4UB@>B?Qb>N5mh8aB~(gK%Nt5Jn>(tV^g;#3<Vx1<Vpwcy_*4#HE}a2I2l$V4R_Ktj$8OH$dnK?@`p;y`P8R^|0IrHtx)N#;osQMQwSEH?%!&&Ap|xmV`C#gANQE4b3re#1B?1*t#I>f~eAKRiEX2u^iLnO28#r3pqR^PGvS%Ab%W9?IJ;jd$2jg%|dS+6rue02*FbPxyNw{f?9x%Me<JS9uZXKPSX8(AO~%@V%`l4cMcA2ik^jW5*Aium*;kWl`cG0S?r32Pi~O8E=MY!yRUwcz04J8xO{%F}UCO=F&?LF?-5hSf=5xeMl#t_;|jZoPOaP;-kEN)|MbdJVeu&!rp?%P;zKEC`WHlHVN(1wMGp0ML+2!A&yzFf6!YbRkvjZcpmA~K-o7bnCqR_!|ei!ZA5wUaejDVlz}F9`H(OKQ_n#QFi(zkB=+eKpKP%P9^<_ChP8@Rzq~qci+iFGxUp>9f;4X8J5Z#TxJvgs2=t+p0iJ}{JzbMlh1j%uE^??oLzVJdU`^b)hT`fj)=MLF*i?@2J;<+rv|d82t9Vv`LJD2=2q#F`$bs$|ZT^kJw%*z=4KkSS%WeuCG*sMn={TH9qUHId8mC$qnK!#S$l7}fqd1ntW6yIwnT_!HIE+HDp(~~#jgYCMd$;}{!`ZK<%FiDWIr3B{W$fibC@8BZQ}pf?vF})~qykShMDHd5)PAdqV2w#_{@VVJ2**Po&(bE{K;i1Yqq$5}%_NrIOeqzrr);+XPw+0oZeoksIjPw_bCBD>E_(JJyl?|K&p~{OvccTdt!T6zbxf->jYU}TRaa6raY9$uVY|66iwAc(tha&scsUZ&PF9$Mp#8XlW45ZpO}SMRGm~6F=Z4YDjCgl+R?+x0ownlcm?>(1B!;w*673{|{PQ8V4VZ_@?9K%y%1y7_wZz#qZHBV&$&oX<JG`JI{Pmn}nE(Zr{ct=JW*u7+-}8w*(ATr9<&Dj!WVWj~6uCaa94aWHLkHHT7qG9`xPjvICY=QxM5om8L<(B>C<ZXZpNX`DKSy8E&;jUX{{o&Yf?_b2WJru`p*_r=#Uz6|8bQ4!%`B18H1nnJ?(C<RmNNW>4!S`7@${|8joMI+2E0VVEH1E_2Otk57r@RE1*@Rp@UVcvZwJ&FiT?;t1o&qK^Amj0|3AavVAVb6WoIP3pw^2{$l}67q2S$UKuBx@w(l?-$1lOF7J#!0E}6ja)QDv^QS6ilmm-v}1*rYBaRvMjsu%p7ZAs~rnN3yb{0-Jx-V$v^;ulrjX4DR@do!Q7YLJC%CdNq=|7}N=jaE6=3pwjuBF>XrN$O!9hTs02vQs3Yp+m4n!*|9+&ZXN_vP4&|?*tVH1Q0ul1hHdNg>`i+;~ctmscd{=r?B3kNaQzb;~T<EkiB-T#*T>rD}kR_UtgT-01i1;+AgX-Ci}jr5LV(Ur=x{}9G79KXcoh?JDhJz!blvxfI_$+Af2$Vtb$wiw81H7Di&wLQ@N*{0zAZ5TH8j+IT#!ZJ5v{%a+Z67G%SRI!6;-urYtj*#nu?T&k$i74X}c!@kOGDexc)ZJmVFpSDgL&(B{Pr{*1jp{}PI|GVKUFTvX^clE$Gw&LSL6Br{=Y<CKMfyJKCRDXS30m$(DnaoCcd&x(r&9@d57F`|?WWg3XtCsqj1+lE+1-A0}YrMOcyjQV}$9wkm6Fu5LvE)p2kLSP0)no-ORixAPnEJkQK9s}eMomv<L1hLC80Ewq;JRocdoMQ#S`c-M-`fVzUVB7i^MJ*f!m~k4O^s%D^PQV;GHPdWV^f8M~(AY?tsIo#UE>hS+>{fAHBg0BFfu(Y+AZsLO#-&LbuNcKQr+4Kj<ec3jQGgW^|HUGY;HxiAa^acSuyjKaU5nL6onTqqvxSOroVkS|h{k@M&A3@yH_^&G9JtJ_bwvqrlLI$Yr=`EOP_9{k=Y<oA6dlTQoT>$yvtc2Huu&RL9d0K8MeQoVa+>HOEowry1Yd64tV~)b;9!&=jTbk;s^U&|?jiIg@vKc?4_ML;`}x!0EglInEP?JEIs3<LzldQAt|}GO2UP{7e{p0U9yw=EE`hC7JNg<7Kjys%y$I7wZ~UUC5xWK>t2Dk#qNJT*=>ly&>2$!NCosqHb0}dPFKt8>Wd=3@cPd+Jbu~;YKjMpyh^%%9TFD+n$Dpo6v{VaI$dl9xQaNlFA2;!reTPntOj$m-l<gbTzsdEk7AK|oE>>DXF?!*P*4NLm<4ozxv8!4jwHs<Rkzq(QrkYtSy92rr#X<vE_>n=!EZVE$+WGf@aj6mH)l|ONR(46Eo*t<$N11UNM=!mED~0?SxPeN`*gB-&p&{6FSKOcB4qPG%RG_{NqkhAJ{408$aCTY0p_=FbExhSUva6)2+k#4$c{3U#Il3fnR*J@0W^c5<?N8u}W3l-R57&8u^qeW-r3*%eMig}5HJ-sQc^^=t9In*~5H*O0k4>?gPv;;on6P$nM!NUFue-JF<&RyUj^ro!Vb+HQu4n$!d+u19Q&7=K=lu5SBl-=iRNN7yEEoy{7SVHo0H|gML#_&jdV^rouM;Ey>L7d{xg?xzXA{S3(gN-(I}TrQ%lA+dh-uOZ_!KUb8o8OKcrh!8uD0k!8pCP0V(B!@9bjxl%fx;dL1%Z}cF_FCP`-F)+iwsw0x`tL;Y^y=A7jX0VZIa5o$iRwoJ7#Q%ep<u1y|kNgIQvES2atCx34<W+$id+JEhqNj4N<vd~v7)S2Ti3J5-W!fsGPwtW|r2u>>Xh<IF$0v^%;5agh*FeVHAC4KVfOT(_#t_;e8UX2dl8hP3j+gy_~OAi$kwhRAq9i)x3Ml(aPb?1XzO*&nEMTTnV$>^nCK=Cfh!cG%Ty=)v6IZkiW|7Ya&W++l0O^5$bqP^(WJfnEsZ$ooRNnH?i5VF*)AQRR!YsVy&rbKx?*gzh1QTH{krPZuD^L3UE?)~w`C=cCI6(kWd&tHO*%(gB!LiUR=@L@g5O!qs7gT}6*dz>4(3Z54#f=!A?7cm`^}H{R%SMVYQSMa-bdXa6yQop&y|tH7;Cq8@*5Pq1*_tR4;Cq|1+<IOJUEcmt}YFw|L=?1{%ziQ%NQRALTnZdQ^dY1_Vhy2NaTnA6zMb6DzLu9KnXi%lsWYx2}}F|vY7`2}$>#EXQ5n`(FCx;)2@WD}mIibMgT&vC)u7a8XzAI2U6`&Wf$T3?N~Lv1#f{i(jQ|E}lZW|lbmH>d+T_r8k-G&lsoX-i#J%c4xo^yYfTfMr%Rz)RwKm2H|Sk<bA0g+UzRPDoqZ&=R-QHK-1YMycl{?&O)4#F7NGRI3G)*M+m2Kwo00&7D92V$6f)H(_C!adV50AI!wI{=)Z)r4L?FeddV58cLadD?0G%`d)+sTzs35<Su3T?xMJn=1UazC?mkhtC9QTxEacH30-@R01@zLgtR$2xVTd4Tqk7@=m@^Sjg7mM852-fNKm9_wFi@4fCLh_c>NLf-Y0&<UqTh-nq^>JP@>?jtuQF4arSbgahp^%QMD--!AKf|SIw0&qy(;(m62}cD0)+^`sZ($Vnl=1gH1N6%%I`DWItP}Fc_R%+TXRM`Tk}eq6#|u7308AGxP2pI!Tm(IiJg+`p7$pS}dvwjw@Tcut48A2&1lpWUT=n=#z4iF5r1FxXevkK~}Td)KAJoBKSD2h9~a-N3I-lYpV{N*v#V{oS43`KOM(|rdV$EzqBGO;>HYTIXU)-2q|kc=X3-0ZzFrNFsR*3YqNBnx-b-$AiG2PF&lnB*qZeUcG9(}Xi?-&f-Zq;B4!EK9@V#!O(NN4{+Z-6EIt@bs6&M=sBCq?f5Lt5<@76XWN+miY)srnx7gvVh@SL{OJ!~4E5`DVD)Vh+a=Bt1gcC=MR`l)aBIXaUHCRR2pC+i{&Uw&fYjVk|VRSxlr|9Y&LW;)Rcq@QxLEFxyo0&^r<r$|T1<t1_>edi~7rBpHij%mbynoHmn>VQPN-kcvDyF=<H5gObo<$4U<Np&ZOTqf$yDu?7X{7g*yo?7)V(4Xg1C&~o$nHxhvN?P`0XGsH+)OW`1<>3{BXFNR^JFrkt7ZX6EL(%mZdyfpu#D5hYM`bo3fm@1WD6%{7p=pD+nklW)Ak-k9vxJ)N+sCY&L1v6QjoC**)dF;!bC2A9!|$wz%p57-OQ?Ab*x6wqWwDm78`?H#-4xWo6@^iqfIjF5Ggv)s%zEbBOvsRT6C;fVgeO(m4AdBU%xWEC`c-g(wscDX)Lsz6Onp~#9kOFiGtl>+K)SR=68O!5z#^9SK1tLEry<^s2K-eYx93YYVVY)PJJv^0q7)63O=vRpxT+NN;P1^5YlmL2CfJ0c?F_NJ&x3DkRt_0&`3x!y9q%uK!!)K&Bkm^KAM3IyD?*Y>R7p`fu2%NWj#bMvd~l70Zx&;c8jf3m~d5#W6hP|Mo81&LYCw!`DW)k9(Ig997POB98y2aHaC!+p>adZ-CaN+Y%5I`H7l_qNP)KU7nXkzRS!de0x+-43Ncl=m;Ih<UL5pw&?)XsYjka|5<Q<5x~asQ5&TpA7D>>Zrfau0D;S6*OWbJV_ip3(sZePo-(jG4dR(UGnA)2#EKu^T>wTjxt1V*Jp5}pjYU>puKE))pisg}vP5J*cHKfndAm%pHEhT;}p{71<5HwZ!{1iR`W%Lj~bcE{IZOJKEw}3gdN=MzQObaR?=ca~!5c@mRMc;}F2}yM5Wvv{5Eqf{a`uHRPPN1%&fKE#20C?(wpd(0&fE*CK7Xh?q$fMuh`ju`yn)`f)30wH*yErKh(ButZ*;f`gq#Eo(u6V|#EnOYYG#DjRr)JcZV-oKyBDa(MoZ^<i8VRs)0ae4J5R0kS@FlL&l}Pz~3Y2lJv1jUsbBg>!IU)tnkRLN20>9q99(J{ReiRviEV;(Nb%fe}fU|#Sh*N&N0x#rCS2DYhMf-r2+3Y4{^?09HfXzft@yXz${b8K!@QGeZLU6mIlzi;)zPXQQ{?|cdvL!r@MR4DGkf)=o%xOD$WBvb|L4}D@(kn?S9QVhih1C!}6mU31Mq<6x54I)^u_p~x#2FP>Dvy%V##k1tA{OL{ibrifWpJ)48G|v?95~!*;wtYX1WJ&dOTCa}NIdhw)0_fIJk4fInbDbM&I=u|@)-*T33&Qry`{NNw?%h*0J|(~hs@5r_?MN!8L+q4nma(9f)+i9h+AH#+F6nZnjXRw|Ic-m?G$ZK%l_!`VYeClr*8!{(@T(WMNO(;QnDyA3|{~Ve%vTbDX^s=PGNbKRSG+H4NKwz`%6KdYUo(|bn8iP^i3`$q*}^~H~rOjup2qj6QdkVJTu%F?=QL&s^nG+;AM-Y`P|k;FrZwjJ}$(S!kr!AgcLn1wn6E?ykr~x_UuC{FMq@_aZNT?3k)^Xc7|8hhyugSa`^Uyd}TVf9T%+tEW_OtW?jpY<Ty!M-HRMm#(nnD=+$JRX~xD1$~mpB2+M%@qH!RdUsoFIzSO$9X=f4)d_cD^8BdG2<>si6L4An`SahT*h>&!5-Ukht$JEQ2y{*+r`!1W^;4f*yEwAtj@hmxM;)%unwGH}}b|ClcYp?Eyb8icbq1ydM)uKXd_hhGl|1C;jGu}hJTFrb}i@6HhjK>OZm3p%1Ym_@ZEoDTkl8tV5pf{`!|8TIy*%OGol)EpIjSroeI5^Rd#td^VU>J`r0vqOD%RL<dXs;YegZCS(W#HM%momE@OG}%qtg<R@=<dE%rLuJFjUF*9NF63R)#6n}aZ01tvqFOs|6J@Xwu@`ZJ($$PymOX`7EbSKUx0wkMrUhI<J<^(6z=_L^erf7Hzd|K74JQs8`Uv?&U83upOTme%D2$x0M9sp`_HLEqZF~Uc%5c^nZ*khj-w*r=-M_l>ztaU9ZIdKWcyso+ktD3=iOx!h?vdu&^nd;KD>PLapTym+^Y|JbZOh0xv0PHw?qBTB-8_yib%(FdX-#k6A3^SxC?hv^Qv*65QoJH!?&R3Ua|o-6onNR-k#ezKZaBUl4fku%w3budCdq$iF>-IxLd4=tUz$Y>dToVo!PHm@|tN!%l7az$*r1lbpMtr*)LVA^=ZuNgH-5Ag98CQGC;a!k@mkjh|`3hYg(5xHY)p99Di!cpZFA-h?X+EAqsx);&Yi7o1Cc<W)&_lNuw&RXaQ4$93<g&_ErJjodm?wCbMCq7Ywoh*F>Q8j@@~yuftqEZ1)R2?lt-IU=u=#!VF#@2Y=*K^RNv!$=Sz)j2}D{ZtF~RWG*EUC;<|;J;}Uwe(+m0gDAt18lbbo0_$y5Ca!)QfB4P-n9NwN-mr_iz9`g}CZV``*fpUio&fhYA5+EDDvtV;Jx6A3w9*R$pQFZdGSpIhcB&QnKsdxKfj6N+e{8~^fAMq2=`s{HlTt(AAs|amg4;Q*nAoe`dYVD~De)L?Ei|%4!jKwBE%9oDw_itTKBF*ewwFsV9uU@9dZqXfN3xsB(RUISx^PbRa$XToHm2|4di#_w+0(d-nQGTC0Fl-SWMKPG2rfYV8V%tkap-+B71_yxO~zF%^fG~=rXt5I-WWd0#mGg&_e?zU-{?#_at+*2#S=5RcN-dHJX8}Kt{W>Yi@-uy)h{w$g>{55{w+&}&Tcc8GJeUvH(}<<YiAT%=lUMmx+B@)rhaILxI|A|lh`mTTR_nI>&RltRwW-#?U$g2ARi)l9c~w|_!X(HOHTmc`b}M%G5!c=CeBd2Nfj=8mH|4~#>K;OZ2$<FF{=i+W}2r)U?jH{gU0Z-gMl?xA5lzQhg)jXQ4viJj*&^u==bO4LY9B|1dJ^%CzhJ!aU-?iLHM{RM5ND%RE{(Q{eU6y9jHeUVPP~e@dni->Ux^c`~s4@Yuc5gyPi;4*FO1jQuRsc1pa`m@6g~HKhmXns)Uigvzn<<YJjui!5hTb90byKW!3Ly(N9Mr0(#pjB?@3#QS6?#W|sLDK-5BJF4#qKFyqX0Hlw24VvT?2wG6~zRsv?@q~GfhBzUQ77F}R~5hW|^RI0yn9tw-2L<2?P)MqRaPf{C35s<HnKty<vrj;2rQek#)jbCN5Xh8#s<S+`_j10q2kLJk>+f4+}x!xWsh!J{8pkXr9GrXl(eF~xLNQ_&N0Xmkm95jbka8lP<b++eP1m}a6s99sh04I{pyx^ZX%x#Ekd-@D7i+8|WwC7=)??cX9KrC13MG%|{K1e&1w2OLq;pY9=R&*Hf{q!}Fyo;^WGIVnC0o5~hT41xYN#@T+8QaN7T-(yI?l%i?ABK)@t1Jxv;hPKY&9K_K%y*d+6X74f)~YnfV;z}3rw3O7ywC$N3`}Xbl}B+}c{Yo)a1url*=Q=(YcPAFCNHreBwl80iTJ~Tb>_m}pH|Si3t-Q3T}I@wrt4RecP{m&D?)3|+O$U6{)0k^Gy5};A+76*j&^sEjoADZi|x~>StzW>sdyFje96#0{DI8vqR+SdhP<o7J}cROD9G%;WWK@Bh$;>36nmtr#QKFdJ?tM04Ql_9ndj?hkH(~dU~UGb*bOI6jL6hjzq&D}Mdqza#74@dPk=F+qemx_MBw8kbCmNM(sb3B<k$`OiSw8(3F_JY@HKR3C_eeH$S6E%tq_-bfCbhRrj;_;`SJ0s*Geyb8t&gKm=(}@q0c2giql1Q@~*U5p_Mk)RCX~I-&}~yV?GH({`wIV?BJo7#AnaQeLY#PbfJg?nb#tHLeN<-<@ml#pVzx)2@D{yU34U!F<PphOCA#jvV7Y{6QE0*8@Gs|#6g&O@UlS$0qS&+Bn6V2FD@p%3Jatq?rC7o*^E}c^RI2Q<@j+c^yz*gX!g>prU)F+VE@-VUJ3`-EObJr5rJt;fd7p6$q7Bd_PSt$ap_kz<X>1^0hl2&F=j<B1z&CRbu{n~CpCCJ3(dwpKx{^L>=RgL?GTay&n@U?OE9p=mfs?Yrw4_@@kR`2?dDb`8CDjU%Cd!l*p*ZfP~_qoQVAD`m<52aT?1No5G&HPA^K^4_>u!s%l(K6e}o@$`FvSavL2xE_o{M3Q^LL*))7Lmw#80g3;D@+)y1r|cJLxmxe=J;BJSyn#01@EoY^G?<SXd<_cyHQQ*_36;T_O-@>{SDZ{?QWifeFQ1(1+x;Z*`nrH{;p$9@PY1Z8(IOB|)%7x9KKebR(igV)k106wb<4ELp*z*b<MWzM>-C1-9Tfkix91C+wxw8pjSL_jJ(UpebAf!m`eX`Z>4zw>L|x!M7T+vneHH;HL)3yi#xJ=e(ZoLn?bfb_cMth`tmy$fua>*cuZ0q>-c()G7-+pV{%*%4d!1UnQNKE!!;CN`(!Can<ZaFBeVJ6<wVYzjqOJWT2!Ay4V&_ch3fX~ALY^EY(U0l?mu>{)N0x&&rXlaB!Va;rvmu$q;+96had6-y@!t}Ux6kKE)S#Ruc>bV1I^jF%1YEiUPFBxz}h1oy`2*;*V&xUw}YhJ>E0$V>bC*wL>!GHB!xDw1ChBJ(3mC5+Dh%;wJ<q1adbY^vY1lnzDPx}9vKOVhnT0ctK9NYvUIxP|%e1GKE-k|}6sS(Tnu4Shbt&mIH~X57-3)25bOo#xxaB7<<r^%kp{x=^@t{cz}AIs!Xpd6Q6zxMxYwd5SD++(PbZp&FtTygt`~K{JuRi)L@^g*og{Hu}>A<oL!KTWM&TDEKmD{BBMfo%dg_1i-aDmmy2jKD2DU(*({$HAnF?;=TOVuwX%GIHoaHN}!uBdf)P+>ZGGsSmgIEjN}PH1`5*$K$ktsQWU#Lk=`UU+ICb$`A<@9I8V9bi%aXIY{?upF|zV#2x!vUo#N!I`l8|hVvfzT$B`P7-<kEOc5@j6&bI)WDo3Wecodn0*gkH8@(8f3P*SH+_IR%B)s~b2z(!CzR^^=MKJe+$i3atcR5=fH8}<6T(1Dw*stQJWo~*$YrrhE-NXA5`bX{Z3#s<nc6F18yD$h)=k@<~1&~Yz@O~4!g2x^k%(H41QCq~6i;<#YT<40QI9?+k%x?>V_@xIuvkQOe+j5AzFBO2cFiAWtVgafcaQ@4D{%1PTv%g=jz**cMC&==OZapWuv*|t>(ByI!RA;J}w1}e4AD;w*c7V_xvB0#so^$EOLsZ1TrCBplv6yfqR#Ix?0f5<OaG)wz(TVthdC#6Q|etWvzM41@zxa8Vk96ix89D;b+3{(M1y-&vYSKnvpPXai4Hk6=UqT{Id<nRh^ul0)1(i=xPxb%WEPN9h^cKLn>nf}{?E8GWsv1$*B{v8{QOIE3ijW#L3Nr|~86VGweEzu~B^@7}k!qiOgxBd+4RXf8bvcF8NAo~)|5YbqtH+*42*W>BW41+pk4vsAY<W(fmhxt#FFO-`oh4OiS2z{V_EXj+{1xx$zG&p7xNu8}GA7gYY%fN(95xUHVP-@0G2ZF{L<fmtX5U0;XLDA6hBCA+H&!Fp=;;c9C*^zxAMpDxMDEja<NS97zz*Wp2^HxzI&(ujdTPwwScXoYVVA3b~A-SkYN(PjxoWX1wWG)UGvbmMJ#7`9Sg&L5Q<N$AB0FsoiIfBHnYux6VQ^~bDkOK_pn_+O=A5yWlKi0vPSqPOn-MR(&;&q7YmGZ(d;=by-b^dzF9X?ptcKjU~l`uJET+J|yD-q!V?ZGRAc@|Hgeq#fnjA=!p5VgZw)yk%x>T5oA5EOk+Lr%@@7}jvJ0Iq*(^RlQq!L@~>^=ZXx%8lIjP?(m#n)kT|ARrYGRQ!rM)^%UNK?M!4;@}HQi2jVGm!%24o5{R(XoU}aXq+xsXflm5T?IIF(be|GhpZ*O$6$k-EF1luj|FbHhlndn(RCCf4H=*uWO6|$AbZaPHXY#Nbs~WlbB?CAHd&v}>{9eWf_D3>FZ9fV8yKc`@-kN`iidL{^Av}0GpEsh12Dfgt)8k%lE7&y(wByLP0+Jp;Hz@G6TxoHn#79E&3mGJ)@c=AB8MfaQOT@2=PyY*J5s~Mu&m=%3WU$9W`%Yz?jvN0YuC!5_6%kdqg&vg2F0!1&P3ZIi~L4m={Y2684BZD)C+~*<(Jb<ptw;UX|y@9wJP^h!mecR8K1>1hMGbq^x3o^lS3lT_$9J^NiWF4LE1~^!5tf8_|2GQ*SHdOXuuGQQ}qMI3Xy7pmxOU(F-=nKYlOz2if5{gm|b?Hisi{GW(9fI@^$jg0?4D4)bR;?DBNjx#<5iTBX4O2?IskciTTFFk5C`AXc_|`UEAhiHYVeIrfdL!IhCE3GgyaiU^cZVJ(iqMEK)O78EbN?7H_#3+vTj&mwLa#S))2i%#qZ~-C)hf$ON{o$>T66V92qWc54rF{<M@pY=KNi8Gdc(*P<4qu}@cn#-t9%8Jrd=30y9128^74K<Pu0S{mvzOJW5!;X_JYXop}Au!mFp;r<%tQX7zd%?}sU_n=G0fa=~KA;6*unrESf{rHDY+DHxc+A3oElWsbk7g4p+XgQaXS|8HMxiso^bAX;R5=~obgTufGu_Xmt#Q0hXvmW9isx~zS`1(XvJJq4FT+&I_=m%v|W=3l*eM8X35twy{6W+jRsx(8Fp-7f+jI4MX^Br%1GNH*Vyz{-NpBTDRUBaOUB?)H;wO@WZI^eB>mZiN_*_bPMBCbW~IlJ8x)=9_9CG|(o3?rYL45pFt0>2U~&WMRhvJrVxPEX0^!>5t`BaP(ZSV;akXjS?VrlB&wi6CaG5=UbL<Ej+)E<ph<FCOSQ8YlZV1Z)sG;`p7vff2|UL1{9Wdu|L2<+u#-op*`ED65%+c!V}&{K649xQ3#L+U$Qz5v_)jAy>+<v6#wElep6>GgvEyCLCr-+6Gbv3STdGdSGGuZ=*$2sz(-!gI>H*ePByE$|Zy8FI!9b(|h7wrZq~`;^iJon;KfIpeqzsrde(}kFJK<iw#+Ebr73Zg{)X|y^DC68ep70tmQv<Lsea}rQ)W8=qxSjkeo9cTeHS>9zfky9+m0^qMQAdM)_5wP%gHi<0%P%i;JrSDA)XD;~~aDGe}`^A!VO}fyfX+ZzXd3U_=|sTFb0xlAkRF&90<o#pmX48bFGlKRWea1epeT$=oFpLw82b!uQRv0X|3Z2XyCKm-|Nf8G>~EO#|>lcY82g<OQcLlSk3W<V`ylAHO_}4(pMCbb-TmD9!*gm&cg5*yZBvURugOILDO3F55%$e2!Y<qRGE|n<ZR;iP(xo`7^me9DM%ahmgXB3Ukc&Suah)2l-7tLF8<v+<v-(T99t^eYTTq1dybJrvXlK76Sn5=3jM?Z)u>a-MKXt!qdc&6gFJA5{9B<F>@@|8O;WHY(*~5VD>uTHp(dz6|H5FL;kc{af^eM-Qmn;w5|p>fe}C=3@G5Hz-~;{!p=%#%o_;UPZkg1me~=`SASVo{SSE$JNa4p{&hcuIUz?|2%)+WtP~DsJy}=y2D=o)Jzh<7IhHOf8ij-Wsjfd+$sJ^)54;@;2GQ5o5tLLDTk^G()wopaG)u0$7Ab~o#S#_29uUCGk>8t6*pY+@MsTdMoydxuCGp{6Bap}(%4S;d@{dx65w{k}kdZTS!GUD0GnHwMDugjY6$`cyEHJiLl>?DaNG^G%tc-M?y=D+vaS3_zzgM|U3~?$RcE=1T3ETBC2#0jTqR_d+^I)QI(g=4rnStHJQLW398sW4Ok)9R-REaYrQYTQBdA{2G!UCBdMoYJ0E*GmnXG<W@0)i|2wk*y0zT~!NXx*R?WTENiKAB7O1tjbCrLB0VZ+Cjd^<R{7y|oz`55@D^B~9g%5&^x0>Np8@TjIm;)e$`Z0D3{Z3nl=sx&fffyw`<a-Y@U6e%}O0{X!e2f@<BilPHx|w!rxRf7RuIt^l<Fu>cNBk)xJGiily-xq@BZxyLm-8;u946xZ2@d~6|^gXDY@gQj<*oM9|>`5_x=z4k8S&)BV|S?@8ENd>#AnXdh9mHxAH1*c#~L*DKHT-$ZIW-!>FdhoqZzLvPqBO~tvp(B6n!R_S6I%swur>;6}pC;wHI%&K8nH&+Ny~$n5=_~5+I;lCSjFgM@ag<7F+8OmUJu=T(<#c=@$U#N#3MwQ~j;5c5U?f`tkH{`UBD-bq25}pu4fd{F^t99uf+R2GAwOYvhw62|){l|cYMp&26Ejg%sZ=VgRHlQ$*b<EI9VW2&moMhXbv18S!&TEVwuK)#UApBdpP(8VI|1=PO+-wXbH7`-Ez;r4g13k)T0|n7q~c6`RFxJP6C+7VFY<oM8rc|83KF5f7K?b!&S^85h|A)-{^HuM=DIF7-!$1UW)0hoQov%pJuU?KahBk=l^;lH7JJy<LQ$GOp(3T#b~t9kYZ^I)F&1Hxcl}P&nw`S4<<C?>@;S*<$pW}<nt(SqBMOC5U3OA#sM{=_!qro{9sN9!FOi(O7pjVSOMH<?Aa78gE^b}=O4LS@dd^J=vYvDHJv$W6E~|CPRa2jeBePQJ5$c=99HDU|%mUHjmgS&!o=&a(c!Sa@Kx5?T5Z#iEPAFkn+T=|Mt$A=T`~YJne<^*irxW>vVHA>u4x}(ut_#^SW0|qcklAJoR;Kb;#p4xiFf>midXsCaVl7-H{PP!3%Kb@p(K3(hNTRBAZq^`~2keKOw^G5dtuoet#mp|tG8s*CHev!W=QF4JNP;SDf3I>hx%vNMzKMJG?LreZIX54uN~*xU=~BZSP17)EF|#@*_4iGE9(wf1%$4NMW2%IZ%DHpa38O<P?n2)abVOd3Jd)7st#BoB!_Rb{?-$Of*61v3w-Xozi+!xrSjuSu0HZJfARdp1#PM)ACX&=Cbsyv9xJ82jwGB0Z1vAHOXIAD%H*C5`tI&P3I|)&70NiG-I`W#p{qZ^|K6<Zi4hKYUbs7&N9z$Dx0GNJw!Gx+C1N>iIHY-=Cp0(6aY`_T5r#1)IiHiAXeDlLh%pIyB1H>mO)lRQql%;T}5(k#EFkiPDynM__PlCyt^&AP_mt9YV_}_p@!J@c6-^}tF#DpXhdEjX+^;BoNa50QS)z$fvrj^PJ9{Au8nr}xhtScWFhSm4Yx`$c;_n&bK2LNUcc!bpuzbG1Nn^FBx_VDT(D)t$wV>{6opyjFA(glqo`Lm;B%Mvx~xF}yLPYbV>$m40(E9+34J$%?iGneuw+%&Rsw7eSbGJ{e3Qr_<qy!thPAS;h8p6g7FS*)_43P*ji^{f6NwH&2MUkn^sh4HTU2IAgjFxA!#k6qbZ^PKJODUyc714lNwg$)6firtWrO<Ym@VknVHBobaoZ%)XVY$U^mvp*;&*Aai^hY)~<fs_>-nF5uGO;a@`nSB`RiF&=F3B&O)85mCu>HD>#iN+D&*-4zhP}BpJ>wUa&pc_qTyZET)Ki-ijCScP=fQoeO-~#|G<evA#^7buWaww1R4B#3#Fnw%%a~ja0Cf2M)(u!?OhKKM~ouYcelOu;)%Gp}8WdN%KU>Q=6D4q(L6YWREneAB+1!uJLhcUQzxcj5amnF=*NkU6f&)95HLcP~3DQ9cic*WaIRIp@mbk87iNA@^hg}88}D!`etZlR5K?G^kT`WKnj@ysB58ZI1+7PO?xWh3W%irr?9cJ4+ckQxICDb#3e&ykUgSZNL_t42LRI+76Wx)6YrW-jn_+bsxN5Y<p512?S$_^?ZN(+J`B(hO>aGj4>igZdzl<RY;z#+7aYlche{;&Wkn;V!}2PnyVrOH~vd?~On7KM~)WH-j7=CXF=2`DkbatU^7~yQ+?bxGfOqe%)<^AqgC>@}_agPF*v9XR3teqcMEN_sE&D%LIL{H%xmgN$oLSm!)m%$nVhHN&OK=X4x(7v%~Dfygh11F@rD;*k#%4JMu7S%_^na(fq8Bz&#sV6?+))B@888yzcxDh};~-%{iq^2n)$<E(;)dS3!Hf5Kp(Jc}^;%r@s;mR+NonyR2(7;1O8zt3pW(@t^=*>MxQ&3F_H)uH*JvGo=(1jTa+WEaBjarVWYGi~PiZJV38z!$ITD;^XY+)bW<Mi@*3|1mok-l4z^w;<M+XEK>K$ez_eINTCdf!zb!s8miiR;0oqD7NrgHJSu%Tytt7kQIWt6RXCKO{snlwGM6m4cB<eATC2P-i*eWNa$`j}*_BIFj>lFjM~u}1sWKF<nZ`zY5zb$&HQKyO!{1cy(tmy2Geq|Ocmm24%k%Dn4#XC}_uTu9(WL>uk46wdmye$+a|ttI?c{5Ur}Dca4Q|u9Q7l%uKrv)G12C|&pe@o=TF@DxH>RnV)G3armq{wBJwEP-%KNBLQlYjyfhsOhQM4tR{rj$|ssYrFp;D3xw1c!%{3P5t5^gxI$|C|vRla(^ZiH&3mVu$XmNC;^jnm$x#JICavtXm~rBP;~%op5D|JSuXY|prKra|b232qgziJPit5{TA~Pq$=4WUySn4vBYh2vQ#}a{VjxfEc3Ssbd}jRD;QRX}lTGVeWh$n??Q<_oiV(btE9sn%JW?{?hKuwcaPOC~*X#hEJ~kR+NuM<n=v70yZ=L8W<Lpb7^BH28V$YCZ@eV?w0|2Gs^MOILS+Xq!eo^+h;>d_P}VlFWD#sWaWtgHCmx5%-UR!m%DCH6;cvtER@3DOc(lov%ydEoXj<sQ|;{Rrl*HgA4{Xa0jrM^5B(+ZwWggO<lmeHGeQ=`Zr6UNl!r@e@5ld%^++wrWLf-Ocx{@=#O;MJKDiIrg23>A4aNH6V8Bft!=m{Y{2G+P<ZS{ViPGwN$Aaf5v5y9SP_ynstd%9~v6t6w1SriY3^^SAdUjPGw=c&GrWHc)!7-8we2D6pVw3@R{h5~`M`icqI3QDbbY<dC#1;-VKX;X|caf2QfO2@@pStJF?EuTpAlLhG?v7xTNR=BkDpZssqzG7eQN<{03xaeL)S=RkdFVV;g=V;Bh!>uziK3QKiFaS*s7_%W@B(6?2&THTeoHtwpRJ!t=&L}R-9y|g0|EZbDG5aSR-89^Gsh^$CB7oOMC`wq2usd!q(Jjn6#z7;1VojkO@kEK4-8@op%SoQ>4}+knjd2il>@n*1Vs@*;PFV)m7pM^a6}J!Mvc&o+ys^o%C*(vh<x<)#I^sj!8Z^>7A$FX7n>WWE#A&bq?`IAjXcB))LiOO#xUAT+TFEae>8(FsllWRCJT4&3;U<voSXs1T77D~@w&vS-sf(4yhvOcN~9n}ecV9kqOFue8EzaaxS?Z9;Q_X_n$}F!K4mp1ea?Q9MxA;lGe^16^rO*;n9~P*2f<B-pmbE0spPu*>OgUgJu>y%<_-|D0w+2<Dl1<<SY)Ce!8=9Nt%-FR0xw&LRIfEQpVpl~Lb0>GeL+Bw7;dZB7OY<v23NT7Z;Et!4ubdDy?3*=PKbUy?rk}AXzA2EqFM69=bQ97LkLQXAWCvp>Y4}RsBtiwAHuMOAzAP|)C}Gl_y?vpuM<HdK;l@AzN67cAI7!XI1D>X6W@y1>jjxd>;sv7gEBWqXf=RlZ!k4B=DUjZp+p<0wATxi`I9&}NKv%_h0l#Hy!Td!dkkT*;XC6hjVlj+Go;8*+!(+Nx-3rqVI~XaXG(>nm1EioyEEQxYESEe{O~g_p!|-@)L;4Bg9z@o6-|6=ZA=S3#Zhb>N8dlky$;d3{G_Xeiq*29bspJnKTZ+{GfV!uqbuZTYy3NF33WuHo7t*u+E^yN-H0KbkY*HX<$C8EwRry};I@fW^b{gxQK;Lz3{f=1a)no?VbiDxc3-3p=`V4c`vH0-cTwY`!0~Q($4h+fKMGF}kQh&!rYzHR2AO4j2=61>q{xcsB(UP_YL&E^f#m_RxL=)jUivpPmfNK6qxq8tpeYeRA9hbM^FKUdju3I>wfvO?<^noE0l+`^VojTkQDiCsmV;`Y#F{r?SduAq3>f$0`wASdBls?S`XFKJk&NPHbdo-IiW6$WsNEdv2a>-$2>=pyNoqM%rIP5@AGPqSCH9yY%e|twbb}l-s3$Kcf~>VhwDO8ILt@T3MgR7Ny(&o<L>A*YGjdwdfD`CFA}KIZU3k22f_X$AU}WIa^M)c~z-ov)p^)b@DJ~l*0=8YM`W;4U1{DzX65kXc${4@~Nc*9U(zADh*DqP|K|C>ASPS>d{Gmnv-PPCJrKryY(b1m4zRB!e4t4waJ}Cue%HH`B`In26e%-yvQzN9(t<PK6V^7&jr!ih;!_je?f<2_Pt!2$+8qalt8C<nKf4(DS+DhnSak`}l$QIt+K{sV-6(n>?6E`;Yhy(*C348^qYZ4Nki<Y>rSy6`5o@M`I8sJ6j=SRix&ytMV&$Ky!7bJpY0WMs|%C9APQ>R#d2k&W%aGo;oO4X$#;`bx7{37gS$ZkdeYv3qlmMd@St9+!ZZa;Hq;B)!RnLk}P*rhIf5U^FGGGDIG`+uq<$B_AtvtI!Xfr=$_K&kSR>qvIv&CadjG3F(HD5+9jTZXkv*sw@1fj`_q5ZCXXlT8_ZcPJe4b!>fRx!oDh(U6|Zo%$|Djy!|K`qAY#h-7uME*b!scY;o<(>gcy#Yg)yU4151!AZB+iG&?jA>2=A+Eo`RfiM&~Ej2*nwy9>t=uGkMO<`}HaF2GzZYz4UrzvW;+iMRF_Gf*>#?e;a@!D!dV~wnevPo?gdAhYXq7kfPhtI5mW*oa(bBa;B$muA%Ca_m?Co@Pp!@C<T!H{)qOLTt3uWSryr+^nM|C|8j^GUO}U>kIlec~|Q@s<~N#3RjC2~=~Tno$i}LOmp54ZetY;1Ec}V@TPX9i|+C!40@w*qmK_I!dJ0qyFBm6LEpp#*p#nYn>+OQ=L?Aw{IdcK=s;9q1%TNyBsEB2E`6$;=^WhS}Pzn{S7owZOTwiBF$BYZo@(?uak@qRPH`@_Op*|do}Wr{EC{GDPd1Xicm?B;?nV4Y<&o_*8C{plk~)1tpfKLaWobyu&!dkIYb@G&sBAi%{b#R3;q|(+$1$+1&&vH+-dwYpcT$@F0r51U}FR(vG6N#wXPa4{j2><)Im1s_QX>wB7E+yI#G!>60gABKY!xAy};BPl}CIfJ#I0VX^zGyOB5{X`Y<|>zJ4vyzdArf%Ya^k*h18~MCQkL`hQO}Zm^~OH9x(4X9~REayp|=SkXgZ0Lg}Hu><DHiSJFYFno81mxS3US6`L8tz?o;RHKdFw*)AayA{Yl&I@+UTOLk=v;A6e($RyTXbhbj4n!Ven*GpQJK_u3_&|LMK7c(r`76Us_Oytv4MvKf`%4!0Osj_&H6e&2X?!S#C`A1)mzx>x=c!FHAvL$lEMx9IA|Vo2rT3~uJ*=hm7?w<atdZNuw%L<OqDBvU5tW|?m|&z-aa7P(hKtY$3xjFGQIt+dXu_8!iivgWd16yAM4Xb?66KT2&uY)E#JWE~z$*ciDPGnIrnrs@IjC{<@pz``iU?_=L=AL(P`b=8bFda=62aB5k7#6>pbkU=(z~MkhoR_z_o;_5nz2xiV&Ay2VXikA4LHW_oJ9b~SrhlF7~Wks;aZvEAY0|?HL;p3^KULd9=Gagk8IEEc`Tv(!ZIzcsGe$~0%gcRzCkkN_O7GXTU4_h^#r{comD40{*Bvrdj#&%_dUIj-adPZ&=Ghc)~)%QMa3HySMQF^J>$(Cjkdb-9`Uafl(vrtGqwF&9$XCkzL{nTBsVTF?ti@fL$T-^<4$rh(IKykAN{>Q7G%hObsCQa7);PM6oT8BG%As%CRAFehsoEEx5oHw+gz~fzC{RfA=lG?EbHH~Zfv~(a-ktc*t($FTMYgiIh_`l$laU}Jmh4T-@+n{{hF@EHv=XPZfb3kOf@@Xy^AYGE*L)RNX!~iX$qmh$@9rISfk+0IvD|}G(L<0G!%s`#FRPAYzq&&YQd0ZM4nPEB!?+MFb=oIrGnPs?m*+7;qh@4C$m{v%)DSSdWPUVlC&pkx%=fZAx)p%5K3rhdgO^&B3chfV-Tx~G!nElLw*~Rk<cd0sy6J_Wg3O&uYIWAAWq=`+MPDO&!Mg4%HVOO=vBioxFK>GOmh#ytvUMK^2r=s6d}AE-M|ZqvGQ!%sDS+1;`apq;hbzoWV6Q7?^Fi<Rq$USm#Zho@8YNz!ggOxPTAJ>qapiJq|NI9X|cdWp+M-Dsz9{J-!dwWr)Qt4<$kn~hGKQx(L^D|1gxIH$~v3yW}!Ez+J7c_*(k{`D^*ao8hs}YcmPw-1xmrFJfj1MWi&0S15cx=jT=p$uzn+}$Tju`szyI;2JoQ#r8J~*9g?j>dY;5C(ayiKx|5B%GX5{5>A_P-73LnrOZHl*?FDJlVt3~1!5!tZgAG~^O?ndjxI63cNaK|)KG;%6`rIALu6y$kZRDY288^$6P5DeLtkS_6abBy^s_yI3HAy?CM|>^v;BAOS-5-~K+RTy!H|#G#u<;ncxK}8*LB0h)GBU<`o|gJA6UshX2k{<&PARwL8MR+DV-`08;+{croA~y@ZmlfP2hF~n%6g*04IpKr;}<)Mu)yoP?6RdQ0OJNZA1c}4k#1kd+-*E@fDPi<3RQ#6uQ>#_>{)JNP<+ax0?x7|yk>T04yD0Oe&AHMcoL_y$ujgc1@K_PZP5I>D3zgLWxDtVW2zbS3QysfW5|_$gL;~=6ohLj$HX4dYdDOs1*73{3fBg=0Rw_oj4lh9%!xzd0S_APp#CS1cI4`jlX7dw4Y}h?SavHdOyY8kC*l}ZCpXb0<`6Zu^Pyv|Kp0Cpa{aIt1kPeD=ycIeerSKg3DKI4lrFbsfN@V2!g9YmPH*uxyz6Ci>d5A<3`rTaPCh&0nMQy;ovUDrTq()1$t9`z?+kWev}fb>-K}ZhnX1OJ+bckWMvM^#)i^4%AC+)OUWW!^EOhs2&csxZ3VL@0Bt$TaH%cNvS#sWAYDeq*jH3IDXx#(;?*giD=83%(jX`0<6UCOk;6M7AlTb{+A|XLG^72xq8qv?N48wZg{1{;uLu{x|v>I25IP`b(Ck=8e8hVA|X_QRZZN{(xUPLaMSX2HIZ5TQ)n^rM68qz-&F?u1M6x)?G4C=GJq0?a9k1S-9-(nZv9ByQLSkJ%YQ60SH>ZIp*mDgV8xh@B|Fwt|KYW5&Tcpj1xOd4we<5}MImt_bcyTdpe7hnYl<2;t9TsjqSwK@74+-5_k;R9DAuB2GVO>&@dn2y9%!ZSHg>>5NuSwa5}4YM{GpsHyk>!#pZ)l2tG7Eqv22osrfsJ%49dG&9{=6B+^^Y@drHkmF%ZG+1YfyiX`bo_Il=+KOXJf6>1NGefnxr}!Of4xF_XA^M7%dLpn2*^P#?*ok_BM<1KK#QW<`8BCfnSl&oS`0_716t4KzE`Hx+=M&(nwShqIzW|xv2SyOd6Rj`COF7Jun>?KdJ=uBcGe-%!)zoD$C*ru@aXpS-aW}j@oO913CTkVOg&i*{~HJ2pyhAOy>9|$_T*6^^RkYiUpz-OxN!M@E1Vu);2=ybimIteE`O0dg_bmKfPfU^!G4e8>^Qd<K##}J?E^;^Rh%!1g(^Ji<}Kg5D%W|?Dd4MhM6P$D?<Q5}lId)j$l!%mTu~_IRtZc}>aL+2tNxuv%=~hZ?UytbgOeKL^4}iN(Ohnee<2%e3}V7%bMu&V2QAmWK|TqC*p^M`3WUHm_fzUMvRa6YJ$8L6Wbqrq!wR{sE1FAzSx{DPD}CfpAzZhO%AAFO@)ZgGA&HeqpZFAA74u`U@<`BITge7E$+v!H_XyhV4dxq^_9q;nMEeJ#D`o46ceN!?ZVm1Djbw=6EurYj{mQvtqz5Bue%=}?<9Sd08Ml<{rZV}2KIpsTqaDgv=T0i5n}P7tZKyjVPBbh{Mn4+y78h$M2LhUE!X<y|5VDM@IAna_(~YMT!p*i%B5O%MJcqTGrJaVP4m6q}hQq;P&TFM(fdDGjI5gsSPm(exz6eaBK669l-T10v;V&cR+3$vJK58M#AcpcJKWeD_9KB$)g7k>05}D~&!M7ZEhhSW8J1ZHnU-t9LiCren59c7Vc62~At<guShKOLYgCjj`*d&5|Afr!wj;s9P_CuJoWD1!CHck-ddZiJ>TZs|CxA*CZLMG(>9(7hU*d5bhlTi3E$$fKu3-}ylAQ$~x6c8X%D4=`+xPT~Ms$&e**23Y+ih@xl$cXeLjrgbmnM>Hhc|z>D70wD~65C;fW#9b4x&A4)NG6Y>Y;Lz#L)w8_r3OFED<ij%#C*Hn25s-U3N{^zDKRo`8fv#w73sG9d4lAt$62W1knF_s`kN4z6cC`=a8ka|J3TVmUTZ?-nOj^RjXby7l>=rWL;~ztx~(q@B{4VBUBCYQY>+;>1u|7g5-9qdUa-;3qXk2ZbUs``oN$$qQ9IgI0okj@89U)Zc*SDjkVE;AcbfvW$8}+a08)1OC(B{o!m59zsq0I#IwxR!$!VIgp`I016s!d54FYt$+>{}+&{qZilMF0F%j6e0Gt<w~6I|wZRtK+<&ooW96L;W|M{BbDTxPZJ*(I}Fy{3K`##$A){^nMjN+3KV4y!xQ8U>}o*@To=or{~Yr!k_HhFC|qmpo=&UM`~?32%$v8r#CU3HAtvCJS)HFmtqpAhVj@H~Oi;m6YD?$&B>`VsVVx8!%5T#U%ZcTMohFia92z$nLj6vMlp#U16xeaz$rLz@dcJZ$()vUixdyhg!F=0E1NjL{8h`SeFKa;fkgNqShRu=`2mZFY%Vv`ZC4M9Nn9BKUa*NQ<8{IH_Nj+f}7sLs9yRr?or^-_2m}6tVr}E;a&u_EY;-B5N8V3PtJ#p^u@#LeriRn6QuV%K0RG4QZc_UM08H&Cj8Rr^q{YTIcgTJO(Qim1Fm?ci{40>xMPk9GX#k62Mm`HFY>+UJR<-U4k3XgX6XXamTL)&u?qkS+IPu{6bv0m9_<=FsijbSJ!LgLvzp=%3jWP|K*S8N=;WoPW+BF;h3DaH^*~KC#V(I~{a+p-ORLf5tIAD@6+nBd{C_3)w#n4zmr?+GGaTvfR*4g#2~Z+=4}5NQ38ex~`!+TfYWtCJ?OPYyH$_tclI#Ej)g+_A&1`S+3;(mKeVtUMWX(IS+d@R1WZ-A4C%7%JyTGv=CJNRwIWvpq%*?xD4p8{@IOV1IZ6|xEb7P+0D7ry9tc02j|LvpFaF6kS^~pxKP>{o1)UPSk7*WbhsPAu=WGb4a`QR~@SkkW|u1~=xVr#6G+W75)(<3c1;021}_gG2NtiUF~T+&+B)hM<`NBx}i5%{=_xJf(fi_y+2$vT@+R&VT*=1$+pC2cNCL@iMY8p{@0TlRb8sOPn#^$xsSA7IjLE+*(vlsnc~BZdk?rTP_^rAc?A`fE@k=K#R>NH-Bo_RwCVxAvT`Z(EEeGIN1Kid1`;HXgEU#jZ#L@bUnUhG9I`z?D;=)Ukpn8y+~f7*f5#0EqbXxc|FXa7I^7iZquyUB;AyYi>@bJJA>RFG&*bzfH&sS?{Z}-tkZ>BPk`4ncTj7oJpM!SM`vx+lz7G-Vt#s)z$8EzmIh+%?Xp^cj5g-<%zEt1v3ZV{-C@adZ_^#IlCt$@lkzs#*$iKtZmNZqTr^b*coD@rd^R{$2eZsB0T6}MuoV02CDzi0IJ39ccLg}8XkQH^+H8+e>4~_<Lnn~e8LBMNcVHv87{dM)=j?HtuM4pMs<vq17M6EaplS3bpUgqmEkXhhzXn{)eG=c(BWk2z?_=?PSYl%>5YwR`96%FVno#Egc*yL;1I;MCZ%Sv#LK+KP?8E}26Y@0JAA|gR^N_LXnc90%f-QCmqUmz(m^xJwy34UmTYFg(*YSf>58l$Wa(}Z1LcW*g2HePwS%UO&V@sKth<n-%rhr5P|LI)Iuq%u@!PRUed&lW7ikCFgyf36{;Nlp8kTXYM@eJT!3cLzP+oc@i;Z1+aQ9FPOPfNAh?X0>vcTYwD!(Uj*L+zP?z@!%HGPEyaWh%loyHVIuhr2ecTcIBY-uS2F*DeVc4xKEux<6*knJe@)}hFsZC*~A&_`AayF87O+^<I&!bUS-J~-8+%<6&dnBNu&BY8=QHvZbLvPJe{nPrPUhwgb-5aU>ZjAm1{H~YisQeZnCbWA>fR9z?%a}v8?D6~+{HWq~md9+R?t%cKWN74*|fdgnv330r@fX{>@Gm;x4+-_H?%qmY2oWBh106iDA0=~gOB~NASo;K0uAySsm%TJ`#i8BuyQ~r@p!nKr4b{6S-KuQoDAP7~Hru_SeM9~7$nlTu%f9J!3qmMNZ)f(X`W5}W~d>GlUWakY(rj-{Op%bH(PAZkVSjCz+i}X_ZU|RJ2N8hQ43L^3Yv755E0q+zMVmGI9_z*%9oTu*t9CiaL9ThW1;7+Kf18}opiul4WcKZR9a8QH8s|W-Gn+TW7z+y#2JCyK0TXD+cN;g}L+K80kRiUMnGNqIvqugn4cUy=LV~h>Y5JK7lFauBn?^?Sw8Wzl(EOf>^#-<;tDQ{IpnjsHb25DX)jbnmQ!GeZ{MwFpe`lgY26I~E~{2TXqV=h}`Q~%(8kE^d=a`b$8rn*(m0VC<fcHY4hgk3*hHmX}T$s9Y`m=K*=Irk}|H3k?TK9u>H9W<mFJhABbxvGRhj~li+giUsA2Uk8PySZfEe*3aT_^-WgyzSmM8D0DGd*~bEv&+_;#4;G@f>br+B*&4O9j}AVMR)(s@<E5X?l8)@8(HN`=$t)LV0WnzzJ~AZN(u@XLh#w;KX240;lAho-Gl7f@Sk(%4J9rpE(aPK6&|>a11ZU9_twKUB~Y_WGObA&7@f5^I5g_fnl$gpN`7&f9m?mV1-G<W0O0~%2$iU1Qa;Ks9|jm76&z@2s9snZOpzdgV=>Y3M4>t72h5z8%!CLcA0Av7k_RFaf<au7W@eS4?3{W{>>XFpC+8sLK5j1MKp?;a*`}=+G+>ayB7=>Cu~z)34p~CUPkI+S(tMA3n>{ei&D;Ocg}7()*#5P9V{El}A>68S_aBUO9pPu+xqJRH``%eY-I3(?A^)~K{(pyF%f@YcYAm6BvFT(o@l0e<q5sAA+_7{0+)8bAV+guzeslj@d*o$ryrKQqhA}?4Fa0fCZvF^$o8`Li5zj}IP@iRV_w@U@x9pD}J4=5b-;>+@*1ZUMKP$PNdPf&^+qrA^9DEPHjO-5Id3|4o`JJJ^u4Mk_kv+P58>7^9=O9CNupg8o84iTZ`~KT|KPMml+vgm7c6S+{KaDcV?|uv2wYT>AbCBJ!!uZgcJwCYXTrPBy-NjyvjIS$KZi_8D{<g>5ZhdtfLKt-+Y*(WGFv9Nb_mCsUQ!+WabMt<WdpEGT<qn+agEjOzR1o6k7rnPzzvS3fL(%8X5J_S}Hb2Xb&MjL?@WFrH&939ZIg+W&snePiVv3M>CQlzJI~*9vj9e5PciAgw%|;{Py+ekJ2bV;J<jS=C5E=1Y9n8k6XeK0pR6ZJyif4kw<=J>Zm*xn$Dm*eEnyW*>q5^W|+Dy2p070Ut2&s5<z;uwjb}L=xqtUQ{K0G894-Xz6BAv_fQMo)Y6e=6frozEF38L}1HZC5}NTnkq0n^ENc<|bA{~Z+&jE5$~lj(5ys36g3fM_fbNIGp9TGCVLcn_BD<_t!JT?NLYGm)A^0uiW#5I717iEWsWC@3b$H3yNRk`2-7(5TLV-CoBK@K$xxb8fviVFzt$hyxK9Rb7d%1(>65KXojMGCFe3I&pvcdf~>NI2{4pW&hDh&K9oLMIlSc24vx8(TM&M_rh>%zs3lgd3|B;%D1i0m${#emUM5`{YCYrWGbnz+I^g5b`h@1$2wt!5d-TJe(!1Ih)MKD$FK;Ik;;%IXhi<ch>WhRIy0&0Tulzlg}n&w+wK=zv%p@G%_=vQ_PCr4NE(1ZH$&&Ry#4*rTOWRm{=ElPD;6$GX8*VV+@DxD7awfytHY7Ju$^K|v37_w-1VhEN4e7ZetfPZDFV$KvB}$g*j5JOE(6>ytG;&$d7<y~*Vo)0(wR_=&e;`8&_n?a@&pmnn6!H9T$d2eos!B4X$H0p;lEei*8)W!SqMJsey=-2l@cmj`p&KH%?uUN0Hh14g0w-BBn=bYR)4I|9~^yE^(qG6tJLVw+q$S1MjD07){$^RI&33NM^&TIm^7MA#3C0(6!bzPGz$z3+-tyE1R7Bc^8$qm5GMSg|APvOiirsb63Ri*F!rZnfnns|VpHTK_fnjTyb+w%zj52dO&?>FX27K$HB|$M+U?y<%2SxKDEfokUNW;+y+6G%#5N7i__g{?6~qR&>b>}6G%-OiYh#kC3}s{IM$2G;F(Wp9nj15kuzA6};DTvQ)r=&APIZH^%?sv)$Wcf{*jY`V3X4w$#F%p_M_DLtQ#4T(i+ULOc33UU+hn1V=H|3iLNp>&Z2PuZaH=xiS{cunswTxW9GeWQjOL0_pLx*^Mnh+6tVdsH7ex#4`}RUv*VKqzR42<s%+owHVyd|^oQu9P_Cj|q|G5|?FZ3tnzjTfsS89j&;NxBXelhm1ly4os-HGSkyGyX^WIUXA&JxAM`-zPUA1p=twuHCG-k)&i6#xD;1eb6Ln!I8Z!f&_jQtNVQHDR>QY#qI3=wg-WfzevXg)v1A--D3h%E((Xqfi1s;NT}qZ}}eE!Wb_|Xs{r;zSt2y{|7;!?ea0?jt;)YaJO6XdmOoa%kW=w&65+w*uGIo9qgp>B+^hx#6rD};j&9_ZXc1puI$F|qPlj_OG4{-J#6zf-z^3Dcv@h{c+{yr<wJoKA%i4USdh>#Az2_@pj^ZvJGa4&Vc_zl4ikuQW{iZSBSjqyj`Umkn-u0G#XeG8=u9k3tXm62Fv|pmSI8()v2KE0g1dsF!xk|@O{gGZ6qdr#?n61xL9NY3bCEG(QaO@3lYwBSO^eV#GP}y&o5^N~YC0HTe26N^?zQ!}VjI-GyGzVPC`~T53?_jM64C={0?`B-0Pztd2k7JjycpF5CZI|K=k{X*fBYKD%$d<d)W-dMA~n%}2=%}RCM*E$3>b5fVitSW1YtF3;M`uSXaUg#aU#_T63ft8jFn`3-8Lw8(Nfw*#4Ioj$Yt56R@lYDRaB60F;PKC0XPjl9OoCDApye#3=<$AbYh_b2y?4>nMO1n366(GSxyybLji%Rk<G|vMvQC#P1Q!n1_VeaiOHYYvH$IMP_AQ-E$z3nbIh2wY=t}lvc#lh{kqTAgh4u&J%L<i$DT|17=v-2<!+)hILMG+l<TDB7<@PZyN)zs8nM^#?RLZmAwrqT+%ac|$edBM&oWtBxnh*a6d3~yRqc(-I@kt;`-9SIKotpWf=v*R0Hz^Tj?BaZ1i)N`jCycbB)u+J6F@K>n-7hCU@l1dalud^X$3?{EKq`ws{<v-;JGp#>mbMl8X>7X=b;g)Ts*Fgg@uI$7!L;~1hc7JaBPQ%56lMhF#wNB1<y5s00h`D!8*7YIu+2T;(^yW8%}@-APo~x0O11!#M3dNsZ=<i5X}Y9g#%<ToD7+b#w#9|#=^N!(BND;F8$$&&^|GKU_9Rex&%@MNMHZ}lvG^khyL(kvOZ8=lo<1@CJhH?akx;-g2<^xRnxLGaY7sAMDL%2FWa??(A{?Y{*KKIrTg8etG~?JSz%0%g%)~HMT1fxQL>W67zxRYm?QG-w%0llEQ**Hro}9dc08QRGhJ6lk)%!)<YU8HUps=<qnJ}~3phaCbR?n>-GrpFZ&2B!6E<NxLHtG2OQu94!vS?vKv_75nDc*2WU=h>MlZYh>+f~eP%?XnMs8<^B-?wVMrWF6GLhV}W6s>nh>7jIU|ygag_Jj*M&7ojOpv$7J57=(f+-H$(F#>*zh~-grQD4|Lc+F+uSI~^S|lS=qcrPngAW{LW|MxKAQ7{Sg&tiRHepC}vZt#WqT#kGbt_^o?(`cmYGN$H)Xdk`npCHy8z7847UN*C#k6@mj~|6upp2~;U|1YTKswS~^mu%<LX~2=jh(}Fj?y>&7;L7|MVrvK$L(M9=ycn*$kd-)_Fg;cgCNV%(8qQSVO-}PLjBj?JP}j2@ko*R<62<!&T-^`MCuOTlMft)n{d#=Xb0$)`5WBc-FD3T;GdtpdOYf}NOX4a;6c)KChP-;#HP0l!j!{d{QB6YLSdP0Q5IoHpScqIDBRD7J%1vds&h^h+EO9Zf140v`p@Bpur(-y(!y~~lwC{|ku;-=IaMzdgX3WyPe`N5WR)3BeP(Qm=uD@VPK6~n)EXmZrOcmV%o&@Q#UWxZtC*pxR5E|*c1mp7hJVX}a_wGIZ0e|tS4Lu5Q-^-HXsT2s!ZYc#C{#5qkS^jM>|8Et&dPLAPcmh=XeyT9^;pxIBQs(|9enz)*+(!ABa+55P4{qF1cow==(W*mMyN+8<-v)nDq68(>*n!HCarlmoHip`<?(nL+q8+AtO%c!$!R}TVVzvMTSaSLDidd-bRK3yrpV=Ts-lUCGC)iY`cnqRK_fP}lF6wAb!j?uGf~#2L^lj%nN+NhMlao3o2Vm7b7!R?=UDVPO)7C_h%@0S!c5Ui=P`j?EL_x7ML$&+Y?YhTWU+4nrq-y`*9bbB0RR91lTZK{ASe_`#Nl8xm<3sy=?5gD$P<hZMdUCwnx}{i!i+Nt6c8Bz0t5jN0AFmshuE<EFR!svua+8rLa)RD@S=Bx4Zv>DNKSBkuDPNy^Q^G+Ek^0Z%13g0p}qK^0^<}}G#c6ZBJMd<)YP2W1a>*};===-MTOLK#Key++3gm99XPL#n%~xwh&ULLk0V*KiuRG@GdZjRq+3i<gKJi`kA<d0opgd$P6(Z^Wnru`O14<44N1zeecK3<Xv_*BnS0^lMXD#wh#`U;B+zXi`{9Ai{CSXgTG^sY296jG5$^<L8oSU!S|znR2^4MuGFme#7()Vl^Jx>#fJ=~i-EI^D<Ii!#I76c<#EJ#e)T%lzS<8)~?UtsgjWhCt48VZwA(}$%>b89#c|}5v<l8#f1)zzO{jS7RO@gGBfg@OqOBi~(jcM|!fTvz`<2~DV!_Q*jeq?dWECx_{KYyNxK<WY;ioD3Kr4)T$c$$*FyXFbVU|8gT0Gn!`#8ldh$BsAEsiMo&J3b+!rP}=p8$NI8+}1Wjp4a}3bMC#rOr}p!J{c4@Tg2pBZTgZo#|6Oh5tA`>QM4tF{oaWOM@;ylq@ukv1Ig#x{jq1iU4^?1GbUAn-CWmwJ9`~%Jff{<euZFSz$9ei4>3=q?JzcKJTmJ4J53Q512HVf9%I49fC&k(sx7b`^4$DV_CU62VErj4Bt_=wbZ^=$l>hKrxOebKRtt>mmp=#Z$RX2vTd4ivgA1Hl&2^by*-JtQoy>n>riuhtul!ci@PshLz(BxXZUT&c2&!h88D#*8vo7L`aXnd3W|@`Omj-(39kj~6KZ?o2L?jv@*B9X&3oDU(-lHYXp%Hkm!q`Yd<R7sic0%zZqyViRN29-i^=Z*=N|~_(J35&3)>J@Xl&GkKa)>^pUtK_)R8V#|N{II4H`#FGgnvYSm6N#C->{8onDA{&!E2^DjEvC#VG<0W+)GKwuP$>UR2N2#;({~Ay7dOT&Z_2@;O}Z*=CfCfFsk4BV<$X`Y~d+M>+^gn&EU{-%a^Jj?w}wf&~zyhycuhYGeZl|$9M2c@C0_hz%IQ%SV(@_Tv9|j9z4q#Ae!eYR0UAW3)%$B9Fc?aSVy~j5|J@_G8*#_v(DX5(;){0Wx?NxT#Yl`ID3dWhLp<V=XtbLvCLH5`Xz<FRnZrDnP)#7s$`4K{?OohuE`BNyej3u`8a65@%rIalF7+!?PMmPa&ES8y!(U-f2o&?hk@6~Vgu1dTp_6h^}5Ehbp`4%8ZHgTvxWhiLzC~>FG=W^U!JV8IXZ$A0NHT01c=An*=T_Y{pfi!5YP+y<|`~&t#XTv8o%ah&!1^Wx830nATP~-&y8YvA69SJjEPPJQLJJ)+O>yu?o(MUyJ`1LwJ{cV9DK2z{~YiSZ=-r&x@VY=bvSeh@s>GwXytU19`M+1kA87{oBD^1Z@0+M8WWFf3h%a2iQoBX^s{LiT}tAkZ~I>QHf%*^^*<q83cy{o13mt-AV;XRPnQH07B*|}fAIztxFr@1N4C~)cP$w5UT3bA5$XLB?dOeuhC$5L&yUkD_6)Ppm|aFo!O7O8TfMZx+z_$1&`h6Dol-`}``QCOsPz?SKzg&AM^L-D;FgrZ5cyorgvuZ_wM0VWVk`y{qq|7FXxdIS-KNoM&Zf_XZ}$RlE>dojCML?%(n9IDr!ww%Wn*UJexdKYenaxzdw@?&{8A5gPh{7#|JZuXKh9_HC<IL<;p|Cd-Xo)3PxEL};$7&($V}IqLEW(%pg*;#4hmz+uSaeaJm$EWT?+OJr<@nD2E;0}3U94hD5ftA90H?yZ6>VzcOb}4c(q`7O1wyjZz+LxD>O8q(BJ?da-8qTx6oX5-;4tkW0$z4cri?DL9C_%zO=2P+}ePgOdA;HE^PbkwR0wfgRAO>mYUQP3oVzUJI3WC`(-~DdUe=)r<ZKVdE*)N;-A-Aec#W4<4MK%R#s?=KBk}Jz<DmE#rECaR=kL=QQu-4hK+UlTn{#!uZONT3PeJyrPm*=R#UB*SG<*5mEKxV-*lScq8}ggl(v^A`P5*CDq97!OBhBqU7{KA{paN*=)|vEdq4}X_KF*Lti;6c$kfccm@+ZbpwHShi9d@kCoy?KPk6O8oJ29O<Np`7=l0v>^HH~;Jw)cf$^?xG<~n=7R)rvb3)EH>{@J!N^Wwq<_CC$&W?<gY5&1tc8&GTdWXQWF4F}DJbb%Q<h7QRuGsg(HZnG@=a_2DS&!;?Z9UxB?TEG|?7Pfz*&ZMUKki^ZE3{M2@I@B?pKI+=i&t4TvyU4g*EUbo#WQ|;k_U>pGateF!7te=cita!dKkephPvUfeuR2@o=*Sr+Au7eLXjJEGw+K71U6?aJz|EY+8aHkwrP0DdX%;X%KI&-2hdWQI2l_Ib1Ih%Ldv}|=Z9$+F6&m3cT)|y%T`&L#P?Yl9?A+pu;KieipiEJoa0m6Q6pHGN&bnY>Ugf`fy(hl7B6OWI4nt!n37$~i@{iQq{loXxu?IYF&mAK%_QM}@`|XShK__H$=3BT?G5vz&Mg_pUVj2}Sk%4xj+yrul(;7J=;2yqFIWU|JAK^%GsWZ-HE(*k(wl+#(_s*E8DYaRPqol5J)Gnqv$E<-6)~lXr%QG~Wt;R=xLI**BL$g-Qe)jI=Y1c-`#6cZc<2D6>6<-^=igtk_k630DGRZ`@sdX8_pk%vpUFrR;FKv8kK0)-X5~$}eM3hzhnNQGe!eD6{`as&U=vJFY|F-W;jotx{Q`EL6CRxgWZ_s-8&S{BH7&tm{Y(LFg9@(*L@>_vDMD*+et0Q!@i)#S(lYu{Ftv^0OHpKXJsFUzGWB94+U|w<XgV<5@0e(>wEqFKuaX*Mj1Y~`Gl}6;HV0r@{gR>IO+f`p&3EdS+JCQa64jx#I(qzAn_%*RFt`(vmW_yhzdKN@4U%O?xm&8S?jD{j_dps29FK9s7U?bG{lSGnO(V}w74VFyoax4~2L~*^CvXvoFohW1N11RbBVe>7=J8Su8{Z_@nWfzK8Ebm^*AYhqDxH>#*rdNqa$3;ALpO1)G{+OLHgGzi*P{Iq{<{`%!q{dD>a^x{<p{FORDMGme1|jh4h*H0B*=Z&I#@XBrsH2Qcc%J)|vdSG8y?1bfH*m4?k+ANIGTVO-y3VpX8OBmk|EOx+uP+XpvF}&{l6el<4VFG&tE-zU_E8iAl)hd(=?S-RX_87Z6W?<`CgLCo4)^^DrVaNcPbBX*zQF{8S{bSSz>9Xp)^|MHn7Aaw6DT!lQahX*?`A1)O<^IfvXw(OZGiJd#rS0^HG0}H1mZF#C1%1sgJywP%0lek3=emYN}q~tDI6vQfQPv)_0Kax+s|%>rBlI&Jc-*t97$!U0jv`C%tT%gxD`Y~E3!w2ifHS)w}NW~o=#b*ROgrrCqHB|KWTUjaJ75m;`Cb32Uvzyzkr$L-tH7zoVP*#Vp%ETFziz^OXJm}YUNH98$|x4uljI&>f6dys`tn7Xj~z~o16nYMDJgbX6ID*KmbuvI{9elel<4c%-qLRE_}{(c@keQIs7+_@+j^y7aU;^N>kGf3Qn5POd#+!e+TE${$_KIo(p-_R7<Sl_^1NY=N*!=5^b!nyl}JOn@1Um;6ZW0Jf9)w^4w)tQSQ-kWmhBi>B#KNG5aS!r4;onEk3ecB-?96fWYVT*d2e^04*ZM2lD9RA!qjtAtRkX6U=y38>ls=d?3wIar7j)0ZHb%4SJV$(0h#mLP*Sz00_DAM~902gXE}W$`059LAtDOz%I&RefxuA1KeGTKzrRDwXWQ%SSi7q8bhN`tD>>#e)y<+YID@0!Y>a0R|P!CM=_>=M@|<<HJNNY0}W*q3128VKXzVZ!QR9;Cj3zi9K0H5d$vVAZ+t?{$K;Y&c{ZknOm-L@Q4|EWsGAy?^?j2=(9@98uKEiiY&)X4kQ%WSX-sb+pE=Bg@!66$d$1Adkf*J{vQOdBCNiuAYiZZ%_ojOEp&80HNt=@%cz5;Yh?HX%`^E#*|M^alk69(Wwd@Ztp9Sztp-<PQt7qpPPLK8w!6g9xIhUZK+ydob`3LvO5rf1X$T*Nm{rVRr6PFeF3|{ZBf?j(?Y)P<vzgF?)7~+O=9#pHeEbGsP)Z~(;@Ou-3hQj)eWtk@UL}6ZA;y)??A|IF=K1HL(9s>YazL8vIO0Rt_ph~g~_eL5Lx~yQVZ+4GExnKj!ajsxJoUmf}H|nPf+WXNiW`r?(kL92>J-Z2|%0E^SCS>cH|LD{cf$Anoj~0uV*#{pH4&f{uIu#=wtB|vj;i<Uqa-^k`#fy|33$T^n%Mgg0c!K=dA`FKwijm>O^AG$lr(GpYZzLI_=%-6+GC!%tfJL0X9d{58U^}~yE&Wd4gVc86jMNj6^@6N*t_>VzLw++@b+olZuxRfWg5$v8TM)XIImJrAx*eFG;w|hk#*YpoP}k$SC_w5}jC+5=T-@1hhZw8_SFn`~G?G@rvWrdRN*8oPb}AJf`t(VCebu}gE-{fs#|P)$b;O`1-SZu$?OJThMmt-AII*=mmqm_X0=p}+WNcupP>QB!Ns%*Z)k``GMm_|O7ak)g@@O8VltqW^8sYR82s%hErLgjy=ib@~%Cr8>5nbnlZo}nkE};+DqO2pJ$n!bVirQL9&f&6A0LkNYi(AwU;IeX}=~^6a$ip*=&w9PN?4(?>p<#&pz8sq!9dG1`V))CuS85jp@=OsB2WKuozVl??A4omE*hbR~t^>*73)W(>e}#o%8sf*eVnyWXzb0$lLejJ<1JsF^%#?)~9G5$9jjt5k8+5DjwH$aE(R4J*n5+q9T}>8=Q6u2r$!)?ZOCDpr<W`sS(Q}<sX&jEO<eynN|Lnttg9+IHq4gWHBapMK{giE&?;5i^6B@<r@&iJ-{x0(wz6-6>!dCfXyE};oOjA=yq6qAi+8-bbUke7UlB?;;4dw38&2Z#Gr_)V%?d`vqX$Jn}yQIrRXBzF!G_&EdCvUf|CU=U7)vab1nE5Y23pf@E@Q;=!Bc<i8Cj!|3h6@}y^xxHIzL>tkUVWo70VeVE1*=k`$vbnNCTBHA!>*@X9EYPg;*)!!xso=TNMH1ykM#1b=*ya99*LnJcT)X9Z{9_J_^)V1)5Fp~2QM-MWg8g|AZ%N(xg~0d?OX77YB61xDsd4@c~{u`6USP&y1*M@L04a}SYfq*-KEkf_AOvM5-0{sUcgd*B1l>6hQfc&r^lqNR*J*hgvCMdWNW+Qw9UHJ(n%tLXd-PK8xXWZ#i5};wq^VA)qDEr{|TiIoq=Gn0`l#RnjlOrGPUiBoT6fQhG$WTM)8nd0b4Z--Np7f;*hQO4N2=;62Yfe&TB8|>cFvu*Y<VoqwSuq$we{oocPmisiM|g=3yn?FJ|2)DLqCN5A*u&VG+RSOC;Kyh-%IgjuuAj`(UZXrR;$JPAkP@@IoFy#!Jn60+xV4z;o44!8KI#O&CU2-_-a-muV$p{SpaPT?R(7NBEJiPS~8VlceQ~8f>N7>9jRdV+^S{=r37q^0)XR8v#akeG`D=e?{K(nwU9Syv@t?|8axf1;NzgasP>c@-vntxL9WXSw&wud6xO3q^R51QQfiW0f7;Id)6G&siVA*FYG-zV4B8yPP(^h0$A|OPCOym5;)e|(cXu!g#uJnJpl7s5|#L1jx1Qj1;~mzAm#!>=$KHvwu_cC8WW6ypj(DW4}5biTbzN54S30Ic3=*RzL>e^YdHG?kc&X07cpx=`ihIBU#VlbjN3vBRmMp=g*u9@`oQ!*L8E|?{k9q2_L#W*6${YtgV4|C+cqH2r=eeo6JYU4p)9w>z}UF3PCRU%>+S;j<k*3cK-D?gkUjz;UmQa<zU1Z#k7GnQJwfPwFZtB=q$VwROQEL)X~9?7j`1a@`&?rPm%TqDI;Z-A^y>H1F>K;ZAPGEul8PT9mg>bx&cw3jH}w1_r#-0iwu%wMLID=7a_>@>)|MIVo%FE#Wvc*%J;cA>)}1rL_8#;?(C@2ke<XYFB(tgJjz|bdgX6=2tgl1r2r+<0Sn6`hx-ZLinV*TyS@%w&b+=xzsuU1@vg#+9ja88a-Cs!W)3}nQegdA!+w%^$<mU1(TZbQq8-Ij|fbXq?+j^cGT-ok^BF&fY2h-4@KoC+>1J~Tl8}=$fc$aDSoRjxx#E<udpcF4}6ohgdq^{L$qs!UW5_CsTRSBh04b`gHq7Z-f*G&7Om6?Hisx+?}nV355O>U4aDJnP}2nPM6+efFnLK3CD(J_@yMNlWIx;(E1TDL=u)`+cFW<OBSsIl1JC)j6vh>`5IqZ>cVrsPF7wpH^0rwXIYH-qgUi65l9>xqs;>p<?WybiXsFRGvS${Bi@o+B(q<|t&}*#k{yDuW*y`3!14?@iaTf0Jwz3E|)xc`liP*VsJkHBW@~#>Sy%j(hgmCAj$~gw0FWW$Wi7_|07)`a%Oja!@e0ye?J$DN0CX#zuP6fT6rZ*3&aav9#!KIeK%uLQQsp>{D8V;etz@ww*ux)-vGKz?ad~fiEx2H9KGL>uSV<8?|r<z|aC}a?6dh_{+*-AziLkXs4~YgHpX>({uiY&^FR8VlmoCoYE0X;6|*-(+)L*{Dw4s1Nmqy3oUm*PE}>P9P+l64`rZ;lOz_Kq#lONnQVkU;!>wS=y%NroGQOcR`^|r8q4;9lILcDk_fJPJQrx8AR-V(extFF^idQxT3-G!F)K2~17g*$od%#xaya$!-=53S3YVz|C+yL62aLlGV{M})^g*n_$u3%M8;Ju$Ea4NdNJbObx|9VnX0EmoamUKa#LH@L5EiJF{bcQXV!hCod5?fE(~Dx}KHGm`Nn1V)-HM}r<$Vo#&2_i(p0J6lTiQ^<ibjzqpmGy=9vo*KA;bpp5Ck<a*)bD#KW&)C*j@v02KkMLW6=6R`$B5tsbn`J_a+?V$(haV$OH9y=UQgSdnQ=&e}%t%(`*X6o?2qwXWIJ(Jp?q}lGQclRFJM&I^E8+zK{?*Kkw?g!)BqeM;_hY6Z-K;XZFL|-9c(1-jDD9Sh44UC1hbiX6zIiLTgqTA@Mvg%uK+Y%7j*_u*p~(S;wk<GJs<%hHS9QLzOWGTLNcrGIJmw4#uclZqE<ZK7&6TY+J~vkIhuHo!MI%S+v;)`uA_giaB>=&4FUR(MXZ)p=w&`#!fLCRy(I2RCShZ7uBYBx;O?2cmdfP@+^N;sRQ~Cxw=Kmg-c}*tF!o=cuUleC^!d5IZ)Z9YT=Ebt0N&Q_#peZ2?)A*-MFh0;>M|l9K`(W5d8<jlD~-wU^CPNr*i=v&Oqt#J}TzeS;Tck6jngfsy)K++}ljx^3L}`YB5Ryq-F;}0wJ=ChwGNm+=BdM1hI9Y$w$j*jFlK%UBob1TG->4D=nF<1G5@Uh)40GikD;zI2>}l=wl&=t&j7*$Om<z6WV@YU>@@RSRAteHnD90Vy`{NEr8aXq`6t`p*6jlCLPiEXoDgR)PiL>V_(nbZ3IMwRv%Cgx{FnUuU#UT%LCZQ<RQ3;)4QY?mDSly^h+aM>-F#FC2)CdDIk;)8kARmL8d@-O%KB4CtIF`w8Qi_USY8uO9#Wb;OOY^9Zt#s6dS|lF9h@(whn*O0S)e;5GMig>y{3X5y#WIv)jOx3}w^Oj+b>+C!Bh(==kp-@!+j7^Pd{5jOa8S!;Z6vVC~l@GoEk%7d?`)5HrvSKhYFISsh10V9;kmB&A%v00hF0-8{N!4Ox%UQ*HMY@38EeW*z-?dzgMYXe-!(OGDL)^Fv56zEmob9lb|M76>vtk;n4za3&=Y$6Z$CB$wI_wWynJQtnEF<K*RS1o*2C+tWsx17{%NKL4GJUe;$FeT@E-v=qVY`B{3a{qLiSIubLwmj6}-5n9_wYaRzOHhRa+sEaUQqgd&6D-Xh^@=XD;$f@vuNGzc#z^tL(*s@ECrX4CPQyGM(l}_SHKzKrj9a!>auf$$HkNuWQXjnLo-9rn9k4WnAR0+3Ee#exx3drBLD7N}SpIat-Z#Em7xjF2ymg0|a5cnZ8KhFpV5eJgl23AL_TZ7CtV*+oP6OqS=!C_D}7*;ih;s*$w%}Ld=AwbVHoY{2k2O0N|>&UxC#VEYQ@x~jHUN<PB(tNn;f*{v{GDvs!WDwC*dsD}9r;b&Da!I(-3?QWwi&aSC=Cxt+IE|7sB|%$fcK%s-6CS%bNm302iLfMKa*6pWt;%nbP{3O}%FA~@O*&!zh*oAU@R+`?`(0`n8gWsW1rUnGGK{>ZkW0$8Fr`m0S?w$5{f2P?p{<tvR-*i_&7k3@ecmQ0<FeEHrSml_WI8*H)Zae#p+DJaRV2;bfPz!0mY2|tsbws9gdBDk5}#7sY8htakm#2ZolBbd1%S=(RTeX3R`N+710Z?MW=-9k)Ni3~tYjnrE^U>2!N%H_5I&6($oZGk#!4sl9_H;|laQ*`+Z2%PZ6<nlK<kug^TKq&>~t|#A&Do_Qje!EJe(Cp4+<%CH`kuiT=3sqp|<8R0hNK&z>Xh(4PghAUn-`9mIRS!)<*px={KN9hR<3&(~&o0rcenE{h>({D1hilxe}h_E<n@l#yd!RNRh3eG;`uWNuq+ABkY;rX5}1f?RoF^4{2@6b7(~9%DG#lNC$8I7Ugz;R@)~Qq+-5|wG&DTSv5usf?$r<-)0HL^=5Auv4{xPVbWb8j#b>Y#2V*N9q3v^Nn<UACpZ)c7<wBo8(hQ*>v6oFh`R9fW)p~*P)fY?@{Z}}ZI>r12-(-`$Y2pJ{NzW4JjK=<@zpHTvear(F{_mz?39kbABf5~92Z|ybKPGbXm)z-aiFa+@E{zc7!obbs)Dw!m4x}apU#wEUL#CZI)#85?|6hCkN83bAbIl%xp89}Ze>d@GC>b#GE%DA<SS_T+CVg!-a%XUH5?feI!P)CpD;!^hZ-F6V<5iVegBCWYIu=6W(~cqj`pZ?{BSFLGNR9sk(65)!>K=IiPBrP8=-`sO8g2A5v+8F;cmUn;t^PrR#<MpfR8Brma1Rpg%ZBSDOXBI<VF$Uz*ENC+7=W+ZYPI?Hjp8>?oYnaDWfntrMSCg$pxv)UZdE7$#0pFLoREw#W*fhh@>bTG(-sM2En%=<0HRNl-PU1U1Qx@znEbjxixPooE$4|)CAie*F32~rb=c;1(qacL-DF5%yQdZzb7og>Q1$jFtLq}kV-xas1?USl;2R=05GkC<&FsaoX06D$-6^P;!H-jB}<v+@q*kWHl_$y=<plo(m3$nhF}L+0ewE6^K(S4mD{QhBfF7e(>G3S5Hze^Qo>jP+qeHZGR>e49J9v-N9Z>rV=@pn?`Z>aLrAQX$U#u!I%S}kGm-8}zXc;xP-7z3f;6CQxFy?_@mO$AtMyo|g^*FuFZKj<!DkGBKx86Vk||Y6M-HF@;)(U*5ig!lF@G@s0uYK;wC*rkeo(eT53MF;CDy1_vUQcY@H|ooiQ1HD53P-~I<GV|X^~kQXK6)cJqewGr-lD-GlZZ*bor|g9T?1WSHgmKRY6I1nEpCOQ^p*&Ar>iP+*Py!&Y*@Hw!4km46^%#$MvZUDNjGamkq!7E8uQW9W0=GhEVN9Ej{LyYO^ueCKa}OvU~lBdXz!#LaFSd4w8$sIkojCXG09)fXNiuLmS&`)JUSo7J*zY!kIq!K0T1FNBVS=sCM>)o3I^lf^<K7*T&a{Dsv^JwT!zHUWv@L6jW*})$*wtw!WQ~rx4c)Q&4B@*j-Dj9-T3?=|qhVo1TU2vEBO`j&wpTU<L602v(SR?!S<A5=btOaCccl&fJZ>3|pNr45PgIi7L?vVdodRZJ$%lL_1)$+&Yv*EpN~+oz1vz>gr4#?4ZS^ncTfn7%CJ&;nfW1>J{waBF>_S<yW6`u85)<<Fd{tiuoL8C%v-W)5Gb*=2mptSdhO4Jo1W9P8je5tMo21QE10Mb3!(^9hfev!g9*BmuBIi6fTiSGo<VJY{-*E1S@{d&$?%hQRVU&B&1o%WOA;qRnfBt$oGR;;g=OLNXX3~!8-@#t!YtGETkk<lxdWXoO{!^3ou4XQOUHIGccEDA2o;N<Zh>@^6;Deq&x+GK8S5Y^S%`EuRdfED!Gc$g!JhKB}c7(fK>*i2*<o*TD7dV7rU5LTxnQG<Rv{vTj;bQ-V-J_90&yV+lImfUJn_WAD~{~5Sz&uP+)E+8N0;IBvjyY!nN;?6BNiKqR)lhr=3M9jc`hBci~e{D8o%^j9(^~P)Vpyt#VMjIkujH5EKa4Duj<FGosp=Tevgo8b9b`;7IZvw@j~u#couWWUaO}@l6<JhU(qcAdf2VcM$oRC1>^)UGC{bFv6!5C3n&))H*S(hNY7({6PUmsmQjM^~e<WP{Rbo47F5FKl^04dDiBfRe=eZP<&&QEryt1_4vCf1=2rcB+TEeuo9HL<zjv3j$ao)Mr`ZO4c7-1>>F10@8SAlp&-OqTJ)WUkoQJ618^)tP&d)3)dmhxO{o!iLm$`Eon<<K-X6d9qY`=*>LMe%Vu_F8=+_-0<i@6gJp-ZXF+bbF#T^-ud9NTbn>2%VNCqnO!upp>3w2#l1WJre;Gm5*<&>qsr>sP#?Rr&8jxd=n+CfTzJv0k>AnKYIkVoS{J?+wEvpn^5(D~Ei+y*4Vq%LA}E#+z7{PYc}w9M<Jo|11`I_dQWWQR%P)a>L}vGro!iwF(&5G85V2yN{b6xH2B#679z<UR)H8o<qQ5chljux0!7k)vEb`Ol=I81Cdcw__U%n#okb%|?l(heNTPN6?sB!6}yK_dSi~rjt)e(#s%N#H=`E56XFVrRP$&ILNSUCCfxzU)c>*R}oeyz7@5kbtaETJjiT(it$Ril^lk&8}@6m%5joX3%H5wNyZeR*B0n?%>|_dWHR+W)Kb5<5svf*)}PupP$s4tqZD5xT!DMaY!J5^nL$XNO}ogT)KY}uc&S8E6>jIZ?f3Jt#@Lc@Zjv14-;XrW|HZ48V)`G9Ru~EKLiL0&3CjHlXd5oitr(7^u1<Q2%}@YcyDIv)Ggn2mJ||#(GoFqWLdeKy;><j=OJB^xi!DctoFL{MZ77|=oh!o8bq_F--rQ9f$fcmO?Q4BX@~dUm@FPATn0T*u#5b2UTQ?i38|r$SPiZ7wZ&(bw;7dh8OQoRkzR|-C#u@pq(Jczc=+^;w1*E!E?e_(0DA!HB6o+CctK?wKqz`NR<7LokxXJYjCQ3d~7C}(JgwDbM62K&$csb2M*<=7@<)ZOr+##FhNn}mjYgsw{IaGCPg`A9)HT;^PZ^t*$yf`R3agqS@Bo=c^%0E1v7yxl+M<*hid_Lo?b&d~;6~XC`!1N@DV#%twllV-<yv`0~#{`qyVb4T0DjW-4kX_UR^2FLs*B>)C{%hC6?PI&yoa#_eeGOv6**qi|!4={mA-6CcN>cQBlF^!YwjsnsLl~*vd6i_vtaoMB49F|XC3Kq8R5dttzpK!K2pQQXt_%vvHuI2k56MgOI3FbALc`beqh?}?oZ)u-YkvOG*MWL6B)>LV^U>yqzb!u!Pz7w5wJsP!G96uFYJG-w1Q;aew|UD+oQ)Q3bHGeYt!&4WO{6@`@#I;NNE(mS0uShd?#ONV<x<NClB^1^MFSM(U!s|o&&EtmNT-+VgRCFjj}<9$9A8(x8*T8juXa2*uaD3c<~=z#5@|jNsXl}!McfU-HVC18eiRvgs$eno1TW7k(9FWo4<+Jh)i2)Vt(1usEzX~caiXwh6-t>tSM|r58=3nyORb{--ulno>5D$W-KNR^7HE8_uqN4)TXqtmOFZ=8L@u{MG5}I8(`e&T1CE*ZK=OO)dI7?g<TBnLs#TZS`7WMRiR(+dXd#QEU8JjdO$~3%9AZxubVo2e=<pv4v}=J#Rks~Y;gW|Au#)5AbAn8nQ<5TE_xDelaR>?~rs0Xr+b~qZ=8~sHqYn28cuYbuu-6ucE4xcYAoB(eE%Z`0qEXn!`agxNs-*ip^brR~!BW&>Wy5k`4XZL-5^(L+LVFMxCQ7n1GMj`<R}Lr0ZSnDEWC7Y#oyNO|d>Cg)E-QeBq7_yW2fv`@m?q59R_a3!>Y6GrSdKV&Z1CWP_w@u%>+nz?_t*g$2co6RV><q;ubGiKO1p+IzM+5sGgo9spCc3)C&)n@(9<b+<=-1~gyJs`B3@RU6#uF1A|rl{GCHgAF|Z6YboKR~Gws@siKejUt+%SJN9nzjR;ScPQj-AO5<*U3R^fIO`twS|jV2w_7vzgV4o4W%jU(ta0}q3WD1$Z2todGWfsi`_fiTUXVmZo``({G@i9Jk80)l<$G_;W2Ht`kJG$|xip%B3J!=M))%C-V0d-xvIN%bGl2#if??Qg}}urJZ9(=!fVf@6q=k$)*Y9|!&j9B69^?rnxtkbvAl(a0`DP*{VT_Xa~Z<#suk8d3t7NIa&J1T!6>Tf2^M0ut%+p@`%TW5wp}h;y`ui6LMQkc;UuzvMKOwAKLw&Fu*;(zS|uH2G$X%8;N}%3i6xk}6E9ju;f}N(a3o-bPJ|w<RLw!o`CSyTio94;k+Selva~#-*J)*5#%`z)2CI&df8v6bNNQx$%V)2PM_nASqcVs(AsP*IjlCumEKsRu=GLJ!G{*oD!-H8bh$+dPVlAigVpYSzIZui%Hw8LIWLxur=J|wsdhFrot+DPTKLNyj{W_22|TCh5&azi8@@EXxqjWkP`jIIMKBILeXh%p7Zdab}oZ3>a1W(Z&~$}t{oV*^mE+E6w5uyLjwihLWWm-8pR<GP#w@Q63w|+$F)#PPBk}tHN!wJ&Ye@E7f*YN)W*aDM=&w1^;S*U0_+%qkkpQCm8mvAcES`3WitNs7f}wg2bh+;n9V~M0fph<8@kd|TobWA^Y^NxHt?a$+q!~rpr)CxejJ_h<E@-jodbe+_c|2aFl+0;XZrm+&X@wlZ|7zoPfjPUnU`dRZ^5GR2gC!K_O*zV_R_9t*h9e33J}KgKopVEJqQfw@|0sYy7n)6Y@*2r#EM<mv&h8P1In(Z=)}Fnz`t-2f2q%mB&yjQ47kL9<<o5G;v_aUCe5>*Vbj>|SttZ6eP!!9w%cSkQ3(MR{4&(YNi^tUt3!ducD$;~Nuou7{uvSOTj=nXNoZ;%!<4jh!nnp%E9ztoRJAC}(yNyFvTD6o1l*$PSv&I9AQ>nHvqE^5d2vbAHS1)y0oyMK9mzE&`_Y@}O9?^H3^zts?scmb?ak?KlC36h1;!DE7xAHhpFbhqkbKT5oUVb(S@JT$ut`%UA)AIUV)U2q?iMS=)+6~tg24a<^EcJsta1Y*=XI-yj?jh;<ZD_XTD^860$0oQZ~SYM&2%e|W=vrtEdMl!Y?vKHUZ>N%q%_2aW^CX1EHqQz{r9;`RkTYNrIEVL<=4^KPWO&qPO%X@s6eHJF#%z^-+ku@X-S%;_CS>9>GKtfcuk`qE>MtXj46l*B36m&qlfx!f5unO#pyp6AA1TSfY3IfLaoMf3&<RJ0D7yoYenv3B>l(8K(%tPi}M=P6%8MB!8g>p3scXKrIt)OzoP$>Wr|MBN#IRg1s=XeQOmxbTJmDC_Ah8%?^mz9O_afRTd|M=iEPPmJa`wI{jomQ*)36!JrwsY9Eu6rW;B3gcTaBu=-60xi?vFHEdqCs^LFL~bNiEHDGykH0=`8chM0et{;k^ToP)(v75Z{|*o3^+s`%ey1;w1qVYPBFK};~;BdLYk%Ce9khvb5U*Zg`keParhdZfw7$+xN|ke{m={kN?U7Tn~$)~X4VjqA|XTtM^;nD16LUsX{Mxf&fSQrgfhPgxd%hw1btUw??gk9RFL=sB8$^ob{65}hPdRh1_R^t3+!TLt9J?ja@&ee13fgyM`C2^kruZQr7ePmiUGw2|{U7h$^m!g4~6K7lApkSh^HMW#BbLZD!moyOo8FZV13=n4v53X)7<nauAkmq@A8#*_m$fzZro*HqiRQ8!UT@{k7R1!$TV%q)s0UdYeloj#p3%3^6=EUrO-&Na>L8>&xhen(@qQ#uvh8)fz%o(hc}al?cGpIGl<EwlmjaxFmj!E6Imdo}@M@g~0{YZaGxS;>vKvnr7$g!*Tk&_{$uML_P4Nu!<IIh0Tq8O{`iNA$ve{Te<3`12SUY!2Y-LPGMw`p!z#=%R`pwmxQNlh~qa&^0=NDld!*V|3WIL|~(9Hsi|`p1Ho<pEd-Dw>l{U#wx3Jm1bHc2`BI@6aL0x*}QKPraT(kf`>kpFdo%)0*q!SS)_~;&cdz`SlAyy+9Tf!BLf{X(KIP+`AJ{3Avcz#FiYM?Lemf+5RpKs=ZiQ9kf@MR40m-$zf2kNultw(BMX4uY}g<G+k!1-5~Fq|sI@R0Iwqm0EwH$=J5$vI$7qDGl9I!#raUs?4yNmihA<QAco_QaaT4+1Y^CCm;^(|p8%Y)Zct%fjVq_8Q3{9a1!1dQfO;7!oK122au<xl~lCe?>@N=a#u6C1-wnI3~vJ!w)1n03$O7m78T(gmRt^CqvQ}OJ3#=7N>Hfe|QtTKl9nVJd<Kqj~go~7EJ2cEU@0qCtM*s_xW1Q|~Dr|gxv3$8A(%BVbCsqhk{gJp&kbSaUMPIhXDr;9tudCMA*7Y3)-c|tR$_k;sWd_q4Ffr9x+;gTgnV|*M}hO>>JG6R>qC}H)ll3M8rUI`F&>lVX*<fgG5u-1b;EhwLocZeC<O0Ayo!QGV9dH$>>3L@t&vLOmK!H$-JcHqDb_KF6*U}|e<L?nu#%yZirB(TY7VwsG@r1YaV6`RDBe#@XHmqC$%9o>$id!rkSC?Nq*?Wb)seuSoQ42ECSwF3v6O~_LewpVp*4uUInhPHEalh*T?0~;m?)0>`ti`@!M53n?*pNyEs%i7Vg<y7d2#zId1oY++$Nfoc_Z<-oRZhS}LZ7G6?E`I(LIi-{(&P1>Yuc)39Lvo5=RFItAQrlt`HI$T8>bbUWbDizJau4S<>_1?_RZ_trAR<-iJU8T^^pb6-pj5eesY$n9f+69W8Ug*+Vo%17UNDPV_6(dkMD~7JLlw0;5mU>lIxP%3^95K&j*K&;-1B1;b;-v<?Pq&rajSam%#8*#RE{+^E~VN5J{sA`9*RzJbja9<3(8NLfI0?nvM$x_)_l39YDX70Hg@-`;81RO!n>>JF~I8PP?R}z8W85eIG;oV7iz07(JNOg+>Shj%eP-&=RCQ^!<AVFC6(BSq6?H3X*cLLQ4rvE9s{MEWZJa;PI@9}ggMP}XDGPJj&|%>ce@yv)jo40IR=8IZV@hJSV0TZqm8=juqCgUacjZFTS!fOc1JD?*f8_S6nn4g+Kj+$NZ%))USQ*oW23F`<&x<ooO}t)D!I4SB8CCJo8<u<IW@AcL4pMef1Ju)05QZa*NcNC4BUNc4<_wS&`Tz`Iq@9(p(TP|E_kr(&?ZRHcyQMks@fnn6ex+1UpCsN@o{W$>li$)U{>Nz4)5p<029F0J+doLIg9*sEeX@L>RKKo^;N&f$m`xg?^b=_2riU;){hHAIHZsrhPy#-FXcK3?;?Q@QQx*>jd|S69xj+LH@Vg**>gd^yQ4y3Y9&>2A0mN0U(;06nS;nxIhas5CcAgg@?&IvI}M>Af#$M=VS*kl;C1n*5lyJ6z^CY-od-Gk>MJO!{74iVQWhRo9j;+WH>SA>g;q-t%V%6YYBe)l83Zm>c%ZmzCQb4;IE9m28u;Zd;O_`d{E+Nh&Bqr|L?^*EiCh0<FZo<&p}d+D0!Kn6E``cg0Uk^=;1y{k!Cz+S>24FywT`uXaNuT8)ZJY56rLv#LvC^1e|XW|=9S};MuXcUf*@cS0IlKY)nSgs{@R;4oFKvoL}cB7eSJvrtx(852-GT_kI`YX$Ru&+=IRY48tl09hYVQvtBMfDtMxuNFooNNMjF%HSOI`DT~7>3HdNFw5a+<%7Os&Uu(c3V6nk8xBf~s&w6X0S#HZ`Az=Ce!<QP|61dtfvAmhL&)mWKUFr4h{h7To{j3a(#@!6QaPgE-mjZ4yc7TY&@7NS6K-e)w6#t}MP_4b*BZb#boMTxZ0IFk4HlN%fiepbatAeqp8v(XsSv~N;4KGx_Nx~_Zow1JiNGIE*`$?QX#8<bF&sQ=gYXEREQwN24uCxKZ&mlce@%Ei!1)XTK5F47N783ml+h+JMfq`>@8O;gD~o(;r&pgcoCVUP`F?;?DpTs6m(8LY=rA8yZp*P<9{2rk+lNL8u?7%TOXsW7#iL-)mVNiVS)_$+bxgT?d&L6^NT1tV)n(Ln%CbfkmuTjI$lOhAF2L7jd!0vUHe`^DS;nCljN1NZ^gf`aC<_ZBaG8FJ@6Ds#~mKPEGepYM#0q2zhkI0h^9P9t*#|DPog*rCFq69P!<6Aq=L7Quo}IPIu|i=cp(L*xU@c5sK2_q1?b{5?=u-Faqkge5lu$WHKOr*SZX@=^BZCjAu&1mz<lm=a*8gb!50!Wby?nPcH!z>?`zR%3%DR36PR@zM%HUbpXBZ5WV`3}Vnscq1$W<`Borg|5+!5;w6m<AG#<KdWtBc5~+3ZA-N3I<kdlwFzMt?0Ed!5EUDd>!vZ=z5ULOx;~G)o@`lSDn_jjLKJ?-E@??D(F0gLIUYpKglaZWr%E^3IA$(P<hU>(t5&^Wr>@v7xMehiWZXzc?8GLPjkD1+O(*O4GrpdK5$Lb6CELWLM(4*=l-UCY*8neJCWo1CGgkI0BSGnuA(*(x?}94(REr~nfERVD5qts~0Yt#5jFzqHvBla903^sO6DCLrB9yK(W_F58R1aS~CH-8Vvl?i(S;qK#R6KerVSC4L&<S4v0DLe~*W&QDI+P4z<}LBO)aim*G)Af@5{6kV&N`}~__he~Hb6TJ$9-yAFf}Nr_GH%o2#!ccBf*CxE1dM6fn8B1f~@OP>!OzvjHT3f|Ni`FCW_t6kUhaURvjn}+nksbMw4L1HpHBn;Y>(DozW;v#;;LgTJ)V5X6!$X-3}>e7sQk~y~}#Kz=QKz8gVq2@pmB?pbZaCo>TAu!P;7u-(P2(#og3Lt>k*3dYL?dEG3o_4}SmYhD`Pz<WmU^))JMv2Y4|c41>9=Ywxr}Cc8wwP&Kd?<v~q@2^XvXxRCD^#w-<R@qMlCm<c<S^VDz+gPgy2yyZc{F|pzx=usGgQ@^q0dKVk!tkf#PV~tsZcm%G>^dC^NkX<o8Dx>JRm3vm$sXVy2<}Iy?@xG^Od=)bUc-3zxMIn#a!g@FF4@}#vdFCM)z=0;B1YJ|E1{Jp))Q+p0s!T103Lcyn+fM~KX_tN34(dIedg7%47b{39AlgUiU=sGl`ECNiy_@18wp>_I;PI$s@vm@AO=8$_16^@3DWhk5nB1FS;Dq)DpGtcIWC#wq19^aL?ueRVGU1mkCJ7G--S16+V?W&Q>q7}3|3LH-q}Hhs?#dgTS%j-QGS6nN@uwXvM6tD=1O3fa6f2u6yqmvH31bo+d-u<>s+Mzw9hL=?$C0=O-!E(;?;mmm(#ul8Tp<dD3Mwd7AW}IXr-m#^rzxtwEA>Qct^mmwzVcd>Mm-b7W|@==Iq>X(48h5gcaEhW*oTry(=*QNZLt<>7pPnWAtRcsQUUj5!tfbt6z;?XLHteEVYq&`$?p>G;6BdZD;EQh>$H^u5Ei$cAP2K`X#@TA6cd!``y0u{-xoh&M_qfp2{XFFqe~Eum@qyR$vQWmE}D+S(kWpWCn3_z$xJ`$Ud*;qKviD!{{RaDUXf8az(a(D3Xcx}kVWi(Vv~o4pvP+jv0oNC<P!#T+b*GN&h#pk-33VB<E@=5$rr?9RqCJ`W}Gq;JQnZKTFA~ZOG?;wYflDBXP<}|5PO%d8AG;6N`l~2SIFbZ0YZYIF#Kkf<>u4s=gb;3Zp*|^{e~dk&DHkkt#tQuw5<tYLzAILwIGH&8UL&QCtZC3l;U#7!Yqv9+CFMHg!@3Xyinmi?1f>4$CQkTm5h@Yg&<f0#Wf$5<Caxs5V8=r)Q)$_)3rkW{TrFov*0cT{I_06{010yA6nw9O@NoYMkh)JVE#Cs*qP$EV}GAfGgy|r9*vtdv*I(nVsHnU!j0{(E2xYbWT!uZgR7MBQ+fs3s>c02TY``c)3%iiKo;BJ;s}PY*WDU#g$tw-vgh}_`=+4k*RW0Y6pehu%PIc)in6F0XO4EC6MbyyYP53!(P%|bu#~d;lzNd3p=<npCoe(?(a0lM9^tLUpe5wbAIOjd2GwQ3fpA7$r4f_UKuhMxroA2#BYPr785x=|a$E_)QnigdU?FCH=o&nZ?1wAiKzckVB00L7DbxwCBHo1kUoEB=#wMX0Uc<z7MlF;VKW9}-WunP*G!zR>6{3=u0M|4eGZHMTSzgj_taKY-!ovA-HZQbQwau-#Q6ou3ap}Qe6P-nUnm$OM#yd_L<W{fz3k4Jq5{HQCM06oywF7op>i;EZ*v%M3Wax6I#Nxja)~v-GTfiA~o%q!YfTGo192xYi<_8<S!eF@yvos;LpGhY$i_AmypAxYfo#HC{=IqAA76jZv0DMmWUY~r@S(ib5*t83Y$~n?<E<woF1GqjcH}%UU)O=7hN9k*wuqpb;qgE=pNz8j8=P56Q@=9hb0KnbXep(;Iv-3RmQ*0dpFpBB1f|`FAjAXe|8g+#jgps3?=I?V#HOpGouS^zgwX?n0w!VbRb+s?kJ6!0kqBq+&e?n?M?9rx)t(q33-fRrX-mLyp9e{Kaw2hj*wJhq9IswKv$z_@I?2#>Rwb=aK*jRFI0K*@V)gc-58(r2C-7j)o@xs{Q@|`qQ6T(S`Si%$_Pa^^K;zeSO9rD>fNP>drK;D@T6-ey0SYUpNe&CiE;UY<@BRn*)f|}4ol=ihHv<NO7twtz-*qu>nWCC%;EFo(0J8(#N$zCm})lIMG)Hx%#s0%g~A5`z`cdj>%S-0uNt?ji#6TT5piO{C1P?{w`^6sT4{t8fG5PLiP$AW^MNl^tQu2c5xKi-)~W>7eu!Z~gokshKnZJs13LcQzXMDzc=sK0~G26(vO*g67<M;b{hUhTi;ZVsyUr%(ANd=Gnrg+-#yP(f>xISc(aip@&n;gLF8BCSMu&V1VPdiFfbkm`93JP*7I+(~Fr6jMQo;ffT40>v(BI4DC(W5kK3PQVr3M1B21wmq^>=%q({$zfh{RsSZZ)F3Sbu+!RODyj}>k5WUof8Zs10sxBxWYTv(|1^VLFAjl1;Ai~s>{BzA^dCNtv@No-MLnp6u8_hm^NtGLUj9h{k%x=E@*=o=^gFS1sjMbZY`(2H<v926rUbaUIy4ePH?~SE<nXVU8%m*QjZAiiA0AktqKA8g=R}&ghi?x7X^TNj85j;*Aj1F<=%Hhyo>=5cid>xbd(vxy#iEcbONnIs9|D?V85|Rl0I;j=NbFeK-ip~Td=?Xn)Qzqa)MJR4S+|5Oag=SBT%QQkS0FVT>hs7a3gs|wGQ+hD!l!<RXk#A}YTvnGna~JE^c&lYIWXQ4-ime5p48Q8nTwcmCl?@!Iiv6nzWAuc9ipT*)}OHJJP;a^V-(s?qk}-_ObmoZT3Q9Mc1%;(MVQMX%n?L~=1>46I|DDJH#<IXa==ZHp1@tc<<3mV&$cQBqSl~ga5L1(oy!7iDmSM8efoepIPGsv#(ymSFV+5^;=zznB2gdQl+8*Yjmfic?Uu6>%X5YCTZD*vKi+ha*5x<3+!gMVV}=Ct7*S=NW*CV|Y&JsK7bBLL{JA$bb7Aup*;iBiUqFXP3Bh0((X0$1rXZ0D`wt1lDEKrskgSZuI5Fz0n;_dj9)kERYo1w`(rz}4L(gNvA{!?@D`Kfdm_v3qg0CwZ^T2#FGa`aBJtM@gz@K_7!0R<{%r3a4d>sT5$8OfiZm1KhXRZYmvj3pLj(QBi)NdFY$ef?S1Y4I9scMjT!ZR>zk_5$RE~UJ6j;sdEUVc`urVhAGC|`~8yb;7bYRfWBVitzVl<v@N!jV5c!q~CwQa^4|e{A{eBZ?SCa;Pf0D+O#4_spz&s53l)qbsv)0wxtdC6`E5uSAduw(X|eBlue&>DkKD5uGO<L{@b*VhO7t0+_y*(ssfLjH#pUgOE>`$`^~1N#$(B4sD3|T^@w>b1kSzod^Oa6`a*Wejt1GjP6aObL0wuqjB^sVDvYV>PH)%BaLjYq#$r~lkPt+0~@L6A7afM!Ad+x)XYdS@af@sa9bsLzCJS)%dsiHhM>%Ve5CE+CK|b?-Dgc)rB5bkUSZ|6+Im4KBa!M?oWdLED0;Cl@4B{1oDm$ZayGBGK!IwG<TO4tEk1%Ncr-*3t4evKH~w^433X2aA$JG%@9>^^Gm@F&!F5H|Adsb?fW)rz=-Ehm7xd-mwM^{X2ZZ*$T~N+rY3qd7q_%|9s(f?6s4N@B{gvDhcop20Jw{OUh_z8^B9$c@@qb#R@U!Tu00@Hh%<Woc@47U?VTppqojmY-r=4_SddU;w@~*7d|HZS7;C8I#q=!sZnniqX5TUw!mYZ#z3xsQfCql?p0@!{l+skc^e{>Hho1H2OsF<GVtD?%wF|%98Tcr<^%IPM$g%CG-BA^aFg}qj^Q%W_-DmdB3%69>_ha9U3W`%PRj#-A%ZBnlTCje#@))?wy4G@U(3Locu?5-=%r5SYdY=5Rc%VO5%Ll&607A*VkL`ge`W^C73m{Hhdl}8!}Gu+m?lYvr`Nlj}Fjunf>>KqAY^NMIqyj>{G#Y7+W!|tfpCi=trJyG(}#*Sv0d)O0T;jn6rK-VFi3Z7D|QnC<e<;Sf>zr<&d>Zb)AXTYUuT&B%K*_B&g`Aj9Ov%djEzY4*y%Ny$<gCHA6vi+M>LGh=SAGo&Sy=3a28)y1dxT)X$D}sS{_60)~ZP34e?sdgB9%Jtjm_Tz{Pnr?C%Dd;_U~qPouobC%<`gl(Yl3=Ng_;NpH?TuA9<xpOMY)5_4G+=37XU!;*h1FJ@b@=dn2)ayGkuaP6Yzi<DGjwbSP$!Zn134NCN50y4zfjedohEDgB2Xxchl$1gGkYCf;dvzwO0o$u4Id+rpgim<&}}bhTh<TYrs5RH9$y(e{2#%gDTIgwTOk$iGG5IvTx%<H<X(^Ev-rUR@4ISVB8z@wPQbBssW<R$;c4FXO8?*;`lw}+(BVExr<h1CqgAaIMa@Yt-&#%5I@Rv4!-gTlxT!%KkxAP8<)=TO{nRuP|$&NxuOknv<;ZD;2moZ?IDs3xW$kF8TMZNe6)D!3R*Ho=bQ)3+Fb##%pMe~Oo-lf4Z?qjEy1KR`<P$op*(T?5IuNZ7?=0a)1$Jeu$16S3wGkkV6l`4$d4NAVC-B#QFwzx;2rVC^Z6}V?gY>Mc)mpn_l(!$$)K#wgYpqq*+$%4Q{PElEtgywV;Oc83R^{X3AqxJ(4H?G)`@bEJ&}|&lGrUu5T$lPyxSf2(o!iKGw2$@{ntHZ6q{#*m}xCT%&EPH)J2(brN-3KR!iK((MU77Oe?Ai4tpYh)2jAf-(ss)vaGLLQaMpl{@?wvX)ei?@953E`d272?c|2kIH9<CJfUVH9@D81u4zqFDCzL$M`7EkQe5@2x)X%iC;lfcCbBDjnes~k=|CNd`!RTK_LF~~!HU6!SXuDq9BOd+S73r!LY)BNi%(*ql;9ji7I*DB<z0UiaJ(SwTZWVz3zEip5i>haXOz4dPg82*J4t9v$JuA5gH)O2BY(NfeITxOH2!#qd~~)Wn#Rs#@><n=a0N~=jBu<(>5V4v`6B*Ts}7lbDo`HHo<;x>G!@3=E5t?ID_ystof}26%t>$!wE)t9vM@;fzjnZz+WEgZRjxY>UfsIrFFf7@R5#z~RA;A6M8bp@(LfiFftX-Qpr*)_tEQO_3Zh_Q=Edn7)rv~rH!`TeS$qj|F$4K;et0m(h?0YBI62As@@Dr*BwhC&ehW_^=c2(G%(M910sRf~UXY0_b=DT$_l^}vqcDh?eH6ReTpuDqj2!HqHAU6o!cfSuH(YHJ&!-Syu$tEK)h@nElU+@Z*JOlWZM>w4qGTnBUn`#)9SltP+GsUMiSHp7HTWY-@?kCJP+SAMJw(u`j<=)EuY!|S3KoQ5uy6h&ZkrQWQrgZOW<qKON(1#1WkOWW2kfc#poZig?%`C0Djnyk6*HazlE*M<;+h2FDgKr_1t&FxmZ}yk4Xr|Th6m3lxDts36sm9fK8RZz2seeq`A!9KP7mBsZn*;#n#eqD@k`=iwyc~(oBcSe;7Q-?$!NtR#BDeq`+_wYD5Mh8ChFg8K8p6$=f;M!%SKkS2nDv>Yt5#5>p7sgaTP#`tQ##<mr*0Mj))@rSZ;--TKIBe@XLg7PBaFY--wYM95OG}9rvSIv7|0*UBg9`jIvLz{#YO4PZF*mfmZT_5o-gLjx_3h-flzNM!+y<h6F<yJb>*IM0lq}xoN6Ez)T^qkVW}GCxQJBaC#VlvC&?)qSDLotKC3ei}&&I)+JQ~hsJuS#)@STeuK{>#$-K)KI$(`>Pwwp@JG%+ge{V~)=n4(`{fhe1-E8rB6_8ixKx-)Xad3?@`Js6UTDwAmFTn^0hi{SV@a(xu~tX740mM{Hx7Z>L<u)cP)8mnHJH}O&2vIm6a9h`25$ojz<Ll%mJHSc>?lt!8L4s2_kfp2Nz}5uG6dXnT<l)eHdA)3yiwD`yc8_4xvPy<ShtvnO#6^z?4Y7Ma2EyT_#b^WcwB2bpC>qVwsx0bC`g8z%=tiHCsF>g4AtZrZ3SS(je*%xBvN-<>y;W%lq-QhNUu4&L<>|wriM0V8p%V@R9vzj7J%(pj52>AkEG5FJ|w2zXqXRHQ=#{-!&Nf)mh+?1tY3hS%}x+;zfGnR!CMM%2QRMGf%y}h*LRHwJFil|ez~)xel*|e_W1x-hM=QP1%fCKlPpoOQgXsh2}A7%nzY~<yKxe*C#!WIyG4?2ELB5vHX;c~8m*^j7A<Re{Fcq@?m`W{kg<#2U(BEg+!w3L_aC;N2NeO%6EM-B{N_|eyr%hEfPEU!g2@Jtw=q!Mxx<KnB^fbs*t1zjdSu?%46g6KqXvenw2+2<dvRl`#3BAelbDj!a}yDfv*m?qk1?M4Nt`$0eYiGKK<b6pvtQ&xsn3!PQ-r)prz^*&W1=ERc!NVGSN9RbnUIgC_I1eDpuvUJrH^pz#USrUYolFwxj4h3@4Hy^T{afsTLViht)`IcM2KWyRAIzxE3;n8R2~%ei%;~6NFcgAMC@j#DW+7vthvbxR0h@>Gx>+Nmh#I7mF8+0BD9>8Q?ry9mBAZ2_syG2zv!}ITPP%ilO0<@yznc7(h@sV=vbk*t-y!wE%8T%N>)LqU$q`t+Q_%o%_;4P++?eeC;C$klX7JQ;L~TXj|c({PNpX}y_4u`FaVl?X{uJ4HE3%nBQ%L1F7xKL=&Y~F-ABoz5A2*JiymfuOd8$+1<8q1<Ry_tdKhSLwVmb{X|5~&71yv}%+fC9G;}dIlwTnZ144yZa%A<B;z`I*He$jbWOfV@C%O$1aFE580^`n{IlT%aktj`=e;t~G6o%B`kR4&?0bFp&8Ng;XGm0iltbrkaj?(<V(zd+uk1+Yes?Z=3tL6aIHRI5nu`+6*FflZl3Ik)1I%WCoSN9Tg(n|RK3&k7&;*AxqEO@!SK7Jf!@Ugg3&<qSwbcwA{dmTb`-WfFZa+U$Z@k64;8N5FAu;T7vz>vJ;asfk<j)B~SvW!8H8kP<rG5AP5t9@+(!IVg#ECgW}+crY0OF#{KF8G`#7Bs~^E=y4;H(Lj}y^ht<bepW=-~#g3e>xiN2DMU?ut#G-{&?FD1B-POiKNA9DrhBQ`XP+R;tquk_p4qWZfObJh5^`Zm7P|`Z6hIb+vA7ZhJs9qCW4{fB0EVpZl@_CuD9@hra@yE)WO_9D+6CFieoFkT}Y#ZXVZzMHA=*MQ>wvExpF(-*@}44D27dkso2EUj2297U_}(iG+(S8wK*<rFDv3DxP=l7cM-KfwM~~mr{A5sFTyL^!jVeC0a1oZ3%%#tR_(K5EH>?UQ2(3cNm@2dhtJzftlxWCc^!Rz`ofI&;X4Yk4)M(^pz9m#9HCo*NK7u{*b9~41;9wg&3ml}S&R+NMQ&{H29ohB7q*-~Kt5R=N0;)ss@4PNb6v&fP#uG|fNZ^NrS>D*TTIl9RMT1hy}8vgoFX-`&meJph7kULwbdN07DH+2eToXmD}>d_YiM~UD;1GTxkdu_dh(3`?8X+yg|M9!QTR%SbR5^}&~Wl6&}Y>1;LD#A-qaAMA4OQhNu<%7(r%f6Dh*R5`iugoa$lQ8f9Z8VG5}=<HhGOP4ES*^DMe&xz;4qFr&C10Yb2yV>2|;|v}HaMWocEW^|J4v+i0y-EP9a@BGKij-&95`mm8*k$PtLHdG)ef*f9LTxzyPgRnF(afJ9D^YxzXh4iOk5(vg2d4?HFClP7<(ulUZOi6l-rIBTXN809EF&p|c^>*5sL3*am!^8eYLT|^S8u5;jd6uYC{toVkUhk2>)9?<~;(Oz}2N-^pabe68-+|hCkoUT&xMUcKIFv7tp24EVJllR*Np3v_X<yQ%QW<Ew8X&BkHlCP&7K?H_@v?)#T?E!Cy@P<SfXz+aOfLkzuL@F$_I>X!j#=Vqkl;Dm`z3&qD`p>g3#M6WcVGuYQYCK4-3j8*7c0lDQkW2AR6x1Xq3oO6^w<NfM=_ma#0%e}-H(NB_%?Kq$OF7f*HB1i`deAt$@QCYcB|82h$_5f$b|6tKhXRTjX5jl1-UAFS3924non)+mCSfQ%ez*mcTX=fb4G{{m#8#9kaQ)CQnpP>Sah*K?nsTvz2pND524#KHQ^gVxO6*)rrRqXYMWE-u0l#P+gh0xlU8(uTEYj8<TFinZu7)(g@?FQS@e5@pv{Rs^_0HxSBk9s$M#ImJU%PZo*EP+8qp+vEggaE!$nI$#7G-^#OoE@)i3li8sR%|A#90aG1qD>L#}c@VP<H9D7uXRMjqB)cy_=b1tto4v&<-*l1L4p2AdGeX#`IN=?=dbG-%Z28hW6xENl$dxR)|fQhq4oU!5Wi9ReRG${ojFzQ_uJk7F^|Ubyw_Tl|QhV+RTWNd>l`~Y4HTq=o@%QEdB~gOzmx)MhxZz>$qE__4Tg8f(*)hCzK-z!@-EAYy>mHl$B`#5}@qAa*l&C?4U4wF1!&7fy%-?o}?a202*ePGNUZY^jV>jlcqzh#mY@)sg3Z>fT*AIcoQ#1r$cY_Y=@dWm7LqT6Xd#2dCuX1B16}3gV${KavdW?<erJV!`H(d?l5of;1iN{um}W*<|qpWl*0p_Quh$#EP_)y*=5v+z1Wq1sb@VGTAwqa;|}4=)<^A|vijx^F!KdMnV~=x{ICfew4MtELYgIABEO$i&o6b%5WO6qwk&LLYRr?1PXFs~!Iyk)tE0v*1k1yC^#2G3Mm;2GHy%@C43sl;)4K0-PBJ#CCsIPbqI2j|rY`sMApBZ?rMOU1Gl&Md5b**s*z>H)ynVUUT*PzzxrA7#suJNM3qlr?94F_jFZ52BUR^vZSYnEPc>P!>hy9iP%9)7C(wcy)gUJe#^fiBbBdk0g+0PNc&z3R%^5dh#^-jUtUUkg0-UVTt(XPX&qt*gm?BuQ=zvq@1VC`g-ItzsEQH77Dd5(e+E$#~(rO=s@c9`MZQsO$YN2HmSfPL!)rK=tm-Os@^BeOwpr+EqwfpXI!&~+&kKT)X~G9!u`*X*oto{oOhN^BB{k*Q-xL;lsofvrjHolw{E*DQ*t;?zHc?U7L5RI@J}m?>BCPO9)LXR7S{^wJZwjP{R+&1f!#8|b2z+XN3cw>;w08WhiF=(}xKO_GdrIY7&hn821Iv{U>uV)ApsQ}8t+j_@dlYNBPx8nQ@?w&G{NM6+{$@eJiNB9#*KMCpL~FO}xj4fNpLXQc&h!XSdf`kwIMMzL^*wi25{3!_HmQ=4#i+&1v`V7GO<<O^JK>BjxMA!-rP5E|%^LX2zFHM34b-6BU^Y02X?G%WPPGj0Ku!u=t7XSfn3TCSNvS86YHi7X+D)rd^(fJvT$`C%oGg{bf}x&fSE<0uEzzpxTZ7hb4_U+xf1B?g?y8B@M1&q?WT4hzmix<xycsS8D|W>0BJ!>-joghBVIbKNEdT5~s<A;jKZ`}nUp#4R>?csw9v)OzHW$uO(uhqb<cV|OS5)7a;F69P4ssn}`Hxz&=Kb$S*p*u>k*7y=AkmDU=Z9>s8y7DTJ#=1`_WUtR~fQEOU@KZUy_PHOXVKmd&0L2=DZe%KV*R!|pFrAa7*Sw1;x`(RDl53{C%$|Kr3${o0ziUn~iIVv8nh8!Xs=Fm*}R<pBpk!wmw5q@8Ua$3V(RMB-Uc%!;%LGO*IosYP4pkN05xFc((zXjw(65J#NjD59399L5=7#xW3q={P15JvBCb1#BG3r#+w5Q<0}3U*&Ul?69=eui}_$n>H{I}#^?SrA&4D63wgOdx}Z_{XFJzYXDZ17dI(u~^tCcUm?L;mj=0m3`Hn%5ub3++Ceo8iW;@y_!$>MY-SN0|NBiQ(J77Bz;HeS<uV0EIwhtgci4&#ID{j_%#gDs#|8rZ2qQoO|ttK>XH>)0qqIHsaOJ-q~bR1a3o@Ny;_hB#rC)<i_K=tM89%f41}whgI>8}cO1=GjaXI+`^v=t!9;{p(H!A6)X1(Bk{R|FCqHR2%YbZRt4l5&7NP?!-TviYofM-0<n1n&fewBq`#aBcP@4e3$}@+-fqJzxRH$-0IuSG`D&VWF>QIP1or$6?T24miM7Ewsh*2cqrCBC5W+&%kuxgCpgsFFmnJr3^b^;?RT?yIc8S_+dVZrA%iZobYCr<?{voN8FUsyU6g>uKkN>DIKUUJ8mA?Iqh`U9m`v>{I(Fd=1>I12888}tTFg$)*8UU?7J=sHwD$hmSMz1k#7jXQX*umgh0p+q##IvZo0?W7s+*ok_*0JUqdO{=VQ{>vCS7V(Hr9sXVl(W&!FEYJ#0b!%~Ax#;jF<<chZX6G{I?H9o%rzzRL0v*7;O&%f5EM2$K<rbo)(kS|Qi=uM60~uP-+is|ij?o1F(`}NjJo<ciSHlT#sDX$(>D~htY)=3I|7OIXd)1KhLh#JTaY%Qmh+RS~H&MeZ|JzdA^q*ne|MV`nM{rC5kL;%~kyFA>_OIj*Q^sqkVPV?wN9O5V57duX2f7j>elE(vt6ono-g}@BE#OGtJLD0gGbmACHUxEBRb7Sg67gF#5_Qt#JoPRC0?T8OMS-==;yVzXzu*!u?AAHUchB}L!79!9poE8ra9HclEKcAhn9_g`clTWF{Kb$&CwI7FJxCqrHaIrS+os*siSQHRtT&<Tu<%*QyTh03oY*;2{AAFXCv+rEfyzy(X8n|%`Rh75T>SSxOVxOUMEgd{JWKVZpu~+oj~ml{s1?FzY*a!L>B&KAg1{%Aw(z6f1nb3{yitK&7$PLdpm4?MOOL>l5E;l{kq)bpN~WMg7#~E*n|Ro<UY;Rx+I!2LUb|n5%;#V)#o||g@;D#XxCrdXdKHKV0Q~J27n&%>7_JnYddjAlXmrBir8N_%^=aZ+o~EjnK)cq&WEL(ZWdV5`Aqf^%*z7}aL$YEqlptUz2aOz69-#9+?m~9g6ry%GG8rPi@%v5)Y)(fewVsl06$7I}OjaWY1C3IiV1F|CyO+MgcwS^QB+Z|VK&2L`?9pGmAQ-kfd8Uf7AVzH!+VSQzuw@T#51eV^(-<0Fxg;%MSoGsSdM%p(c6jS$G@khyY`;$3VX^ZsOD+vW%XceY+2O)8IQ4kC-=ZP&{N%?ED+It@6mb=H3iy`5_1e3<?IW;<v@1ajGnJdsr~hqwVWLq3mFr#8-nnnt)Wy!Nu<yyX@w|foRByVu>_p7AM*-X=?44`BOh^Eyb9LXodk=?K>u{sC=IH7|(B0h%5?{%XovSQm)L6@*Nrrt}#8Fhkec=^sXaFMD^iEmIg=4?waf7j#glbwLQYU;-Sw(?V-fCwwk!=TV(`Z{ob<Ry8<Lod^VJ99_|NaDi-4>^W%)l?I;WEc&PH>-71eXtw-f=;XaZ<YpuoQ3|#z~y<jxb$;p5a`lU{`0h#l`ez2i3*P#!|)=Y_P4>(~=Q=kR>mZnqSHOy-q6`0V7l;i*|iD-^@zi)i5!)H4n?N+gf2BVq}f#XiYfZP6&=)n3{r<<4dr)uL`CQ?k702RL~LiKgg)7eNg)z(G`v-wd(e|U06T5l<wufk8@2Yo2(1q2MK^a)CGvvFDkck3Q+P<dA9LsaBehMT;>Q#KX^$nUaNVzui%kVC#SUZ?0VUkQ(4MN5r4IDk;-G)fEXb$4Q^5h5XL!*+YsCxji})t1hHFJbeSqmE+CKDwGm0I)ddI<(a`g=*-VJ@d|)_@Y2knh+yQbax)&MQ;EtabybjkcY6;g&_AwEHD*}425TWnoK8y*MFdpW49ty%J7BSok+!0hs=3bYqr8Q=QjtR47Al&PX229*4z62bUJ1_fg%9I1ot+_NtpGZrK%r?0Ddq*aQ#&%Lpu!ZXJ^}X}JDWF8^o{Su4?V8-bzfeAqSx~sah1iR?hB*iF(rV#+$@#D;sR~Wg^#@pD!}T3bpDjQ6)RsE0{9s&8@hk{|{9bDCs8F64b)~r`(pSNoRRhe@+;}KXq`rV!|1594avOOdCQYX0D{k4Oc{`N1S^v4&^<gWr>+S1xkqLA|YFT}m+huk}sAx9~L{|q;5|ZOH`*>H4KGFm{g7YwBvr}sZrqo3Hu-tsq3i_IAW(#}$c<Wu#`CkS5>oiQ(8^QA*MI1vCpjN;!YMl^MVvD|VT)y+M)PBT2V<7_y9coQeB+lSAQK(SMcWKgPTv6JlR;;C$e0;eHNRTAovRz8VZ{32)X%3D98~sBC+J%>Ijo-~@qUjWHxt>N625#<9)KXJMJ;f}2vxs;~2)ifWbPmv$E<GMQIi(pEz5x4EJ@Q9rMHgu|X^fx!$Qo<C;}T#Egw3os22%DfGKY{xAo#O?)x*0<PZw(hblfSb1h70jKO)-H;o#yz>}0`{!KFKG!LVztSC2&)AJVcW@9aO(TItmy<eluThLIDcf7YX9YizNBd6C59ZAV)GDY5HRldmJLW#Awjcpg9+5EJQEcm=RqXh8hTs{YQ&=;6n}``$6IP4V+7vrA}D>U$^t9%dHvxNge?PXNdDVX{{02IE3MRTO?YRi&iLx&zfEk%|sAQ7sSHw+mse9c$xIrXTGCo|+m{Sm;w=*T}sQ2Y(!hIr1G^^HQ97zki-xwY|#pb8#Y?XmO47CtOB+=7{^Pq0Ef8kdUD%L<OqxEctiUc#r1Q9C!F+`EtbMFTw~4uc1^e0nU$V(oWZb5=X2}Ia@$FPEUdYiw~K5T^#=fGmPA~YMuF3mswLp13`~6Q6KuKj<0JJU7$5BHDJ~1lVnpd(Dm=c5#%##4xg>1^+SJi#4;DJdL#q{m>zf~3{Ppkg9(wl*Q7*sjZ$B*2Tt;MdSfa*;9gasq7S4yD9NPeDva17mQfq+Rjc+Mn?ThxXOI7x^N1e*vc6O@{!Jj<J!o!$A~QS(xe3W1;a>>fO8v>_r4ud|pXn$aR>8#nGTD0Ez};8kQhT8$KuU~%8t`*KnjVtgNT>Pu%g1F3`LV;lrG>`sm1hKr*4ic1tr|}TAOc1|?ux%M=YQS;LVE;(9nfXs8V}q9Mx3A(SRC^KR(U&ybhga$q;#byZ8&T$Xjq+&R5qoNGH<Ds$cVezv89!uMO|{EpUjX*sqoOEOzRYMb7Y`QN{Adv6)0V#2r|vNXEtEQb~A9_#zqf9T3lon8C6&Mj+c31#S7{y+p`6$Af7iZ56t#=!^s~jP6nbPlUE@sZ1?UPZ0Qyw^wPOZqOjBWw&<$U7>U+;YGZbRwH%x+pR+q@|EqTL`04u@SO&Eh?}zOY#9SUHTRt8Vyq8SXAyK_Se*4tCmzgS7D1jT}gdjC_eu#&p&FKKo$1FinS4x#O0)EswQNAIo?n*S*MgNv)hd;3-S^D&zO9CGhi`y@FrEgpyY2CU5iNbKASyu=#foeL5rBxnzw<;MlhaTl$!-P9vN6=v_Ru6EnIn*MPC@B%X3kSJUqHnQt|3?yPXPesvt?Sn$34G;%uvGtoYC<gch|J#r8?h1b?xdaqg~d}Ga(9z#7cBYg8BKO?`ms@gR(9Bid5lP;B%$MIH=L7`LWtA#>9gJZ!dThrnw=c7fLd2m|67Kf(ZV*BUCzkep%9$Iz%+%BBw-?uAk`2$3LTI1)8+Ykr%!yzAAvG_q$2~hjg_@d;t=+|hsw_{>K4!ZK)!OA#7Pv5*nuFu@NXwqS!@<6Wb-`vWHtsG3aloIj7~bzIRZF#NIDt{;RSAhM1;)l?EHox_F!WsaKV0rCBqbf84n~cLH$aj#%T6l^rX|52GyY>{P1{?Y(=0_ahgBvKsf}`CSWoOJPngaxI<UOneDt;os2?vm4nMqRpjMUROS>}m#<I~3@Z-EPS~EWpwR}ttUqsuva7_Hs0jV!Yyozu^JGE1o;yOwqbjVDZ`fo=eEr{RJE*F2>AYmIy}E&v4qXg>Y57b;$&RpX;7%7&>6s8dFhjD>n$TvY8xx_1o`jo;U;x&-wHW^8gbz@1vCRpY4q5DcU>hF95*V7wLyAQ(^8-yNvSe;FWC_m!TePD%mr10#sBoG+;wwi%$3T`Ws~Lnst5cmf<z)BQ96C1Qy8@MzTphY>0}{&BmKCx2P)xV|e6~)HHiltCU0i2iZpSp6N6q^f6l$vpv^wNFC^G@W6zYTmfva)7P2~%)c<L8d0w#eVnD+_!uLt7c;srILC4GAE7`WnMKon-@5-^v$wRpg2SCaPqwZ9SXtsMU>3zJd+elZdVsA5t*ctJlW3fvZ`$SEsDNBJu0R9nA?RzC15w0aGd+K^?X!LF4{1RBxD#KmY(yA=tER)pwNt5oQZ)rX3NHVn^E->b`jsqj@>p%exkhZN%Ag<ywAQ2>^rl_ie4n!LQ;maWukh!lQ*8cLvZNZv>#nBMgOmcNBl7ugctAYc6?nSPPIVJ(kUFVilHoPU8xexk$7L6-9m^Z-|EUlp{SKXl`7D|T~<a6X<_T*_`tmVC^I2DN{*idAgMwaNfPr>&_QWOyR?nlNF{8ujEK(+w?gUTxm%LYPbi3$<Tdu7&wPFFEEtd+)Bi7b#knpWzd3giTKiM*>4=#EeH=9KP=@7$~tFSgp=9@0_sUxIRQsZYzGO6P+xz;<tRmHx2{nrYx2B#b`&@LT@N|XXISys7s~i>qt|jFEFW|^^jdX2$YZY!L=PugIn>fsET)P$i%0`9z53JY660*Ak=|VS7k=36Iaqnc!2jOoxjY)bAXckxNS1Hl{|D%u6xWfM1u*0OAZYb6Zhw9)jt%N@gMcdfQh8kQzt&ff+EkflSh3#&ef!`1P0<B1Kl?j^%-P~V!35dJa9m8%qdvMGG%7vX<fjC;(isi1D(WAk8y!A_#I-Xst8+Sg|rMSzbPfBZq)HU!!K#I*7)6Rc7v&TT|Wj}M#R%9Hd+82Q8ko6tenta*nCVZ{u5_dDo@blVP}`7v{|Xm6dgDPFe>0>76vM%Lz`e$p-VKDDY|gT%7fg%D&U)7apS}2UobA>K1K|tcyWWZCrCHq|4p&1{0;$K)I$A)zw?PaK7DF68VBOz@6kIXgWOT#m7kLMH3L#n+^pw9M&{(x>r=489z(XaqFj*Cs(J1K=7HbrOJ5Xp2;ZWti7E+p8=HtKG?}&vEVsRjkt@dtpe44K17+~gWr4hS3>GL9=ug77)#v9d{04`v_;>>q>*qsmx67ZZ*eh9;;x;FmF1eSGViI$d>Sb9l)wX<jwjhDTENom-2dmFOLY}D4S(lsSKu|nIV}K|iaL~NKEgU}}(lZy;Lfw&qs)d6j#B|i0Wuz6c-zrc^aOxgNQX5rLZ38cUc||Z=#X=(^`%XqP5*};G7Rx|aYgM)HA5~bY$e$hB#?1g$ggFM5O|PZX+)Nycr2oTQP1DCQpU_9x#Ihq=CyF}|KwCW23&0zu$(u|w=MO(ynUfPegdE;3YD=|MS``ANj?i}^E#!_K+6HKJhMvl$5(J*bIQo{#t``d;`)sesfxQ;W?7>z2C>-`yk`iBCfdUi4m;}Z_ja`*NY**S#3>BHc^U1@pMf7O5yzXM6Y|A1$a(q9R9q<hK0M|8@lmMLokpQ!Dm=3q!wuvH1a@-+dNsg-3QPquxeOosrscI<}o7X#bDp5$}xJc!N`VkWTzcYm!KaDXW(hZBrZB_g>QE`g?D{><uzPV%OR+--){pTv7jJ73R?l>-ZI!XFQL`X7%!;I8|h|`(oL@^yF<Yr|f_U|+GQ++rv4sN1GI3yzxYIL}*E1QkvE|m;cU&(TH6(g?8bh4Rh*=QHWq#&4ygJEPb$Q`-O(F6o_Q(Myw+i)VOBf;sgB{1s4FNv-nLtNrqmvBOt83FMS70bjCQ?)TCcIXQEStU~<LufUwC0}8LFYYeKBb|G@e?7Ox(*gzx6(%e$NK`-pp+)Y(hQeWx!C}BaJNlNsQx03@@JBecCLCr+BteT!1_AN#L&QGJdBJ!qy};V`Tv>*zav!&jU_T}&`DAqLBCB)iou$f+?$*K_+~<y_u6QXSzhy`Tq@j_K;7nT5xu|y7xv%QDZ)ei46r-q}x=xVMF(Fr($6&d=W$0PmDF2W#-G%X6{45z@#3mbL(Rbe}f9r#tkP4awj)_KWMtoxkDI1gE93;RxEn<$T7^y{>EV)(PsIobyNRq6n;t=^+-VYo?#1WZlUNBX0|7VohyoeGRyA74->eL7_Co`3tl$evMl@iIZ70t}XMc5Z(f7$$aH=J*fNTFAv0f66az7}6U*gEr|R!G?AZp;4<VY7JHYo<}I{0n=V7xsMpHSe~k6Nw7kCj*cuND|udSpq`1kl8!h{VET~RK~Zj@}I<$6;B)V=*v*XivFm?Ih*AGgCGDH7$TC#1M+Y{98H5Tln+#a$InWVL&+i)c}R?@C>R164uJ*{h5&&nAQ9RI0Q8+mrhYRzVm70j>1PYsGF<2BuR|ax64#1~^lNIgBLUTc7^I{U9PkozIwhGb=ggN<Sd|Gls7bqi&P}XSk|EhmEzPgHq01R|9ss48gh7`+b3ERON;uVT&@@L%HYBcM-Bb|cS)Ls6KtIKm^a?QQv1n;|np0eV@e3+&FjVY=0SFaMVf(>CZek@!L0d)!S<gJsnDq`{;~kDSW{y8bOkEU!-L3a<ng{x`QKVe)Kv{HcF;O7TT$Uk@rIT;9&~4j{n{!&gBB;7BFAB>Oi!6K5ms(^D$aWSEa2_vn#^_+(MF+n^;w!K$In^J2Xw5|g6o~&P6tKjeTeP;1%IFu)FfM*=!GjVsU{(c7*}#G6a!;{$1zcvk4+XgLzO*-!1l=?WD&^x51@YNj%%#$Rx|%AhDME08`6F^@XY97Rh=&77voif(Y3j$~NxrvJAO<^=hYJ4GqGG?$y#0qqLT{A26q*~@2BO~okdDmqxth5I4z6@q#Q2mr8-hCtr$=cWj5556D|L5HnjnfrP$Vn4X6ZY+U<7Ki`=)|Ox)n<bb66rDq$A*Fl{190v5}Ykd&}qzxc-}%n-F<w!kW{2f=CgcHMc$Pk*m2<!7eaK%`Rm$Di9^gMbdtw-)HPiX}m%gpFIaWvB)or{a<tVeq}9;qV6UnthJ<{(2a%Mnd3ccM?+$4=e0@#rEHOFJrr>tP*uppnGAmwJ~4gVZ{ykd0}@roLp|zaH84;2X(0%cRZojWQ~M#knY5wvkt6roMGWqU$R)=UPa>-F0P$Zka24`fo7%)94=i@?uZC9~5X9LkCSvrRGQ;AfN2A)1ExwXmVHj|bfVZ*bKLth#^sG{R7OV8N5EPbygT83ipl{=|5gH5&@jf+7vwXOU?cuIsq`MkBc|;Ui0YeA+y~sZ-lukV{9g3Z&=>8;OvdEKwm#Al?$**f0bX~->vDI^kO0gdMc&emsP&cj+L;q#l`ZD;$-qde9wghfd7@@IcW!bP+`$Lai-xCZs^-b-18{^hKAx|4M$aulKlzf8MsX837&!#qaOaQMDKUKZ@1$Eaa^bFQmL@o!gaEv6hV1Ez5^8tmOPSR>ohH7GT{gEbwMO{VCE)o;_vl<1(B{ASBE_=*?Eo)J)m}(Z|E}McMZ#J*z9I15Z(3m9~x>wWMZ+_d}QkKhO1;GgWhG!kT&qla~{^l)#)mbs3DQHz{1z-|rRo1&{(@b$2nn;TA#OLZ%qMNuPQMzFf`Zuvo%8OyM)R2#Qq-;17<Gt3C6SqI+Yn)ggN{ceSJj##y#rl7)5T+1K=sHZTqtJaj<pSyFUx`0K+l4ybuB8>))Ui~cc<PUAxj_3IG-*|(vR2llP_j=^^Tn`|5sj=8JY@jWL?XWA9mvMjhk}5U`4rIeF{pA2RCfza)iDR-cqn47pYj+H3P-_Phw7<aT<m1vj@KOG4HM2rr1mP^AFU7G#`K418{>)&lcPGlee`9v@hs^(DQMLoQ}(!RHY2)9N!WOy%6PAqCW4}`HGECRW&Bsv^{?fVN`BZlMo`FV@Ix<u-~y>zz$1iPh~<ZSEABqS!<<ELOGSqc8%UjUE<MV6QxVi(Up!nScNBhTkbm-(*O-x;1Wo{=K!H{=Z$GhogXI67CCRRe`2JhRLhxN|YE?#!CTBdY3t2M%q&gu_0fwgqnCILLxPNmTH?`Y5P2S~oobb|=F%qLkIXB>c)cImfNqAwJ1e+xL3JNA&$c9|_7!^TTpm-gcZcWkSW72#x;Y2(@Fo5-<kOcs9nTY<Fs#Z**7?1?0$-zTQJCy#x+i(e#@n*vS*;Vou(zE=-h2F=o+f*q?2|D0WwQGT1!myxN8QQ__H_d-kifIjSy6+a@Esj93yHx>(Se0?G@pK~5Qp<wG7SIs4gxJ+cB5nc}^C?ph>;3Vegmm*<ay*PEiRiLMwpGs$AW(p2A~mrPJ=eszETT(`DwME58H*Z(8VpP&uGd#@g95Z>2xaS*=}h-b_%sHoS!OokJo>E@@fx^5VdB`|dV=WdP~M~h;aCvt!UoWn`y87O^_a&i(^|lFMhY6`^mWYvHKw??1<T>uS=L2mpK0O2D`vkjIyX79!>><xAR6to;?L~;V!-nbxoFwNPHr<+IOoxzI&@6xjeLBx_NKus0^RYe4^?D+rK%uMizYwtaq@5%g7FR8QBIG^Pf^vGr5$`fFD`~U9OJX6JI;m6+0Q1RB&!z|8Ysa@(g6$4$A6(xvq(N}rII3yp-IGJo6~>6+_isG-*&7O7++74PVO^-%dTs-{d}^OUf7e2Brc>`PU#Nue2f(7iUa5NQzBi#q>Qgye~)#kPo8$vnC~%_<8Dvfd%ULFha7Ur+0`<TerM3tGIV*e-qV@AxhSM|62yQpN`mnAFF_Licbdhieg$5rf8z(#up*(+z`b_Df{#NeT1rSfTijFU33;|rpZD-lVVUA$CL(nDzpTaz$V>+zQ<bOb&R>R^tXBceKq9)P3sZV5%1MesfozoXG75h<lcp5N=E|wp{00|hK{Pe&37x?ytasHGKfZa~(X;HxwYZs`nS}KA{@5P)zTXCLBC5(2Z3B+`F&dVO$joOKBvtd3=rf>xTVkMgQo{F3y96EBVxE|d@2J3DZ5k>Juy@RYp?Z6{e#XvJKij{>NyT0NcCzJz^4wlN>fK(M9&S%x|J$A)mmIfm52g4-ewhyzP1oAPShMNqrrRS?OSi`asS?$PgG%85tTCZ<CJOKuAUl`!ev|F-66Am6f#kp-n2{m?E?FqBnRwJbDwMJs)_$MD(L}slwouMechTd5(2+(04qUq3hQpB#HP@-P+sXsVi8uJ)MdJ)5(+uqfAU+8w1K+Nn=|ntsypac_fxVGxrM}1dVB*N<wB-J}+TP7v->E*7pk)46YZipQgx;xA)J(~evVk?!jqf<gnnNy1SC{o6xRpO_5dBYUv6w1$s;(LmN)1J!!gwzSL0gp7PSd{aw~dSl45vPfknww1;$Vq@$1Im_jLEk?4+H@!(gt{j_VAV|GL?}gmk&Fwm1-5N^CEE#u~0R^h(hkRqKyl`0Q@EQq797>#F&6M(z7>pKDmpgWl<|b_}GE`guf}ZJ87L|uE&)pLmE!`Tg9hn@i(xhQZ14Cn?DiKL2G3ePaloPeYc%1?(cr={wT$*o+Cer9~CMG1WV{}&`S2m@}*2!XCoRUgn`5vAJ4KR?iPC_3@y58ec7GkCEQhfQxxYUM*qN1jr#h3u3Ii2)=^Spi(aZp1<&C4s?d=!lvScn_CeHPU3HUyLQD5WV_QeSz_}dCB=EKf{&AtMmdtr(=5F$Pn+lFI4I-4@wrHAoJB{5Zg4;uHrJpZ32Dq{{a+}Q=5{0HAd>W^1>T}G$B490ee)W~P0RWET#cp$})RA7vvKES3oH3MlXREbZ{bCYcI<Vq<f?mB;^5@nG>c0is%1DnW-(q@ijS$=JFY0XIp%nkMA(_Q;3D@K4)NM$+k%&CN*R{UwKhy(d3qxxjBkZ62(objUr6iH)rZY9chUrwM9TV*4C_*RI8+sm7APd>-*c-qt+KvJK4ya=O)*#X;;YkfFlFwQ<qXSAO5Adf5Bdu5<AsaJl{Kmx#na?nqf`iPbLeY-J7~ou);fcc~ROlc+Hn<)zD7?TzqW~jYE%$_y@a@<mkxy=CO&NqtG^;1YZIA#Qht7e&2$`6JwzUC{tOz-%M*}Mk0FTn!VTQK~$~}GQi!b*GSnUlV>!?Q0OpfNv0R=B)1{DkYK`CATkQ?56jS%NpH&IahS%}7eh=4KPVoPZ11!fLQrN?bzCcSin1r2NwL?GiG<B<~#<As&rf-hJYnaPm6ONH|TxuCj&Wl8E+3#L1)10saXW~^Ci7Da0Ql{xTIix}V2dLS%#Y@1U@Z+R!WpI`}P?8Xj3f79`P<3lum|GFqL;%^&~@fi@WlEBfffkrcNFq-n<%oBBJ^VIi!5{lpy@^RlN=HDeGTK|w!Z3oG9#oWLdZV^Ocm%5W>T3X3$Jw5J9!X?UR>=V1{N8i^>R*0klk;1uvtf}dI99i5$s(uBE<v6;<Z)H4c?-VJ_koQxu$Ckl%1o4NF0qf1!@z~5vQT7-d56lV~%CMBTRiL}*AEGig#dey%Y_#<!s^^VX&w6+&G70GxnvuDW9+~Y2eq>nv-PFFf7i}L$eZGt<rH}6J(5(RIHNnhU#7N)hiNNlDg(T<BTxv>D6->QRuG=R~e1q{rL&Pxf(I9uGnFQGgGokJVGd4cwa0|nF5()o0NKd#EX<UJI1rpaXVMVg#m3tr^=}XVe9}(O4Yz3UkX~e7gjFg58;nE=$jZ``kxU5snUnEl6oKu*#1QU~$qv8w}M2#M?2wOFSYK`ad4ISxK3Gi-i7KSpu{mQ9<s7CP+JzFNo;0p*{GGGHM+>CZA*QsRpIAYw;ib+gy;KJO7g9jq30pV*HYxHaD2HHfPQ61IRirThR%%4B|rXWtd!CU`TMj54%)1^bMwG?>OW5#LYjV|U={P=vXvB)Zl7BO6~G{+lMDxW#suNjI}5dl`eX?k*#1(X_yJ)KlAB*oETmGM0sz2iA8n^e><ZwQX;SPsVpLNl^O@9D3b&Yiv<p_E&DvsJEaD2LTS-Z-riLL{U96*lk}eE?$6bA8}r$bVi}iA&4lw8@l0snnQ`yFoph5rZjYUHF(W<?tx37VL>tQvnJ$$<))G9ct#teD%dUMq41tgk`(-jF|@<H*(s5HAfg6=Nc{tUSkyi58Cd6!xPNQ=*V}1xWSK1Sp<l@HNNT1UNwF#ZFWJtq@hIQAsqR+tA=%#IHP0LDH_+cxV$g8<T%k87>V)G=sJ|*bX$g6f|FZqfZyNNBKO9RP0Ek3-w`p344V-5mvnR_GX3%mUxNTDj(0*-;TAcf^2_L7T%qYuM?*v5b_T9W+WDlW0MJ!nA$L{kg%2*)j-kTX(mvS6*i(mo{0Q1D%<pz*8$o2R7EPzGJVeL5scSSIX3gSAtrtyB;KjF~6IuyJ>8Fue^MvkTMWqm6amq`?i59_zjI3=agHC*-Rdi*Ar8F4TWqw9WEs-~%&-Q~M+e--M^ii))svX8mCI|+p2CzTcM_%o(vBS6#<eWImtCjOqV8{5(yDVz3d{zKJ9UqOdWD_*Xp1;4~;JLiFJlb_GbtX?*W_CBUaTN?UlO5fG|8f%kE+mlWd6bhV>b>?fc^@f4bh6zxRK-W0)OrArTScjL2!c>bhH7hc$|#2A6dO`&*z^M`0I9Wv!9qiDKWg1|{C3e}T~C(x^m~$$L;wsZc_d?GdBfgpcp!V8*9lJQk-9ty{0y&DEG2s~Q&iSP+*>;a*|pD9FcOu>juJkQdaJp~UyMF<*Hw;t*fnHzQ-p*i1|!e5ELJmQsYIwjvC0UdVI8Xf;xU{B0rn*NZ=q?Uxf)f+vRs*D%$`ab)oZ<Xr-~!%Tl^N8@lAMRlM1x>(ux5_f)`7iO&^N?%XTX67MOAw0GCU%>l#JO?QFBN7>i;7F>+<K2o_Qpk%e)^8N}tOQl+kra&F8pZJCsTOH3}NS<?P5>&08j*0~a+xU9Z*anBFyBumPJ3f!i;b-#x#O7vKAo7v>^EeALzM?%Z32~?{%fQFts27bJ!6#{9t&yW+A<-u=Zx$OMgJz>jfTtFRFe=XGb@Vcxn9jt2vqs}<>T@#b%JOi<Gh5%4f*|ULtqu6wGnsM*TG)XBgyNC28TCxqqL703&+D;{;H!LAY!Kt%I@%K18Y(UwUJ|BA_-TiWNgtF;M1RWF~TeVFcp#&PMYz`N$<6)#5gT2B7mnCgaEE!r&D0PMANax16wm^}0w`gTmrel)7{;<_h?-w=YGcdDaBuJE6%a;aO5<byDLI#ai+AnJ?c>YrXWYw|ScE`Fz3KYGQB}E+`mcV69p*D`Wp`sp#Qw=Sp;Dd*^A0h=CZkL3pH6nJP4$)J&P;a29*?l61hj+nsE0+aA>-T8!#Eb0*+Jqw`N^bt}Aq_TGaQuTDFZt6Qc^HneXR;a7XH=<g<$C^V!tVuaNuk403h7sqKH7KRpb&`<3oa(0fP+>|X1ClMg6!y8L>gptUsa3?SZNObk>v&*xCo9bDO7o^XLw9Y0~MUrL)PPq1g|P>X0G=ort!wECA>U>yT~{=sL@-ju-IX@Y*~8YA$B<?s;{ldi@e&aAx;lec&cvxup6Iitqo;h{FIa(B+$@sjo-XZ_JJj8A9sZIaC*qqATKs#KS9*DaNvET8by|W4!w#HVAcfZ@!Kn!!tbNaKEpY3Q*y2ar*!a+!y(QhrgOuhQnP6p>KOCP0yPvF3Jf~%G3<g9ZvwlN@9qOz=9J9ETf#>Jg3o*cWW+M<Qmk?RncgXvA`Nf&dPImx{jRKzPsfC9!BCSsy3mqpl!R!a<?P>tNWk!7t6!K>?#jl~_--p{dD!{;S<dp2G8WlSV)DtOusrIDOHnYW-L=!%MAa&EL?0MKGAZ2JsY`f0T)ZxD7BfM&nMAys+?us?)@}PZTS%me<duSON&OBKV>_|^CQGb;bS8Zepb!$2M8c7th0=Onxux|nvvs>hHXJ0=om;?BBV6$N$-zr8{2i?0?e2rWi6|NhR|x)wOL=OhtM(U`JFU&bi~6%m(Mn@|+A6+eRTZ7S0=yb$Q{q+#ssbrf`)gKDU1piY16Udgukq=OJns_@6tHa%JE^Mc1IN^wRc>9O<_|&_q3cv1MP28sHD~Sz_vPy~1ywq-P|-nNaL=}}w~@J{3#Jf2U*p*n3eAi&l4rSusAzp=LSt4)dkT$#ljCqAWe$G%<z@iF5FBQuV%8)@S8o=mVb#=a0}v=QYH)Ar)HPmcGLts1uLgSjrTp|wFYJfaHg%w~0rdVLb@6()OSCCud4ej1H2_wthLaAudHg)k8A=|Q!nSb^eALTJhe%ZahueI;vX*1kwZn`g_*`CJ_-l-S9Q<N1WbC7LZw7k<Ja3Yl!`vWLVC(ZPLz_l|w-3XaVUdtJ(ahe{`R2L6%C-YHEMVS@nc3Kh4YY?}6s*z1AcN=G70shUI3(L*YD>&2a7tH!ztP6H-iDSiG(-^I58;JwDt0jkX3@D~teAdUs;V4L_|s`J(xWJ<8_J~1;iLs4NtnZrP9(;g`h7Sr&pfy&A+L+#TGP5?i%WB-y$NzE_*H>m=B5RjF)f=efgh25Pr!4^VUvYiXQXm)5|RzA0B|N)l1Lur)t%?SGPvB4LC8dr6jdV4s#Q8B9(T?R59>-!Je5Sye~EQ?MDllDNhd<AgTMEvIy%VIqxlHmPdu9j*$Ho1sfwDy$I|q$<v=o4GOz3PsMejD9|QV;)|&rayF21Fl`@s;F-fYDI7*<4)^tio2!IOwAqALVT8!4y#V|_g7*%lhk(Q*N$i5PCV(S+8LDbMUh7bF>3>kV#NihSezH$e90I<0v_Wi2T_Ce)gYKE=B8{=IG1$%Rv|D#4jhx-c+sc?Iz`z|z^A4E*5t6se2rG;fdKqLhs_kF67PpC%xS?I+Tp?(O}>Il+I8G-^DA{~kA&<a{8`g0b2C;eByr-%C6%e5*_PBa^OE*eZS#@&nbnH&9H<aeuA@umk_DHjBRw#wuWULjuEQ#g?D*D3++O%9+vQXpf6pAQ3vJ?nkigl5A^mWKJbEch)y1U$G(fC$sj_<$0sIE7?W+j1IbL+V?5EPHMzJ*fqoGlhay>x^6l66LhH!4#oEPLtbyt{%q+Yt`Dlmo>)>5PmkTQ3ADFDnf`fm%bHmE7H3y&Xx<-j4Qggu(HvQP@QPPg-GN;gi@G3G0wWZ_t`hw%J&Kt&QUL?TaHkVPofk|d{|3ib~fC?fZIz`{kB|89({Dxm%NjM<A<xo2S^Ah@1W8)R(kpQsslZq^Pf!)2NRzWjygkM{Ee9{1h2#$$Vi|{rP0pj@7LeV1*a5j;@25<P|eSE<U848d_ZD*;(L+%2nBHgrreFGVW`{x%(+WLUNC23z}Fo0SF>y_FUrPk=k9aIa(4CreGDAOOWX1n5*bLo54~_RayHNQGy3<A4_U(i`L$8~-ao7jyyD4ykf*_FYxTAhfbVTG+M$oAn+kkSRE5)+&J&fYg=L#3FW0H%vrhojcNlz-FS9s~B?0!=Cl>ODE_$l@&;o346r1=Ue3YzM>=_M#$u%v1<g-YZKc5aUaMIYr7km4vVv)9wR^wnx%<3^gmNQTX2|vo}S<zrY5(~swhu=;XnJCIyDhPGw)#P6FK*Hcv-2-;JDtz*Ca(u~Hu|J^44QvBDqu;<bt~x;JZf(f#y~L4{94{aF4)FNodZLB_uoZ;bgFC4j9<v=Hah#o<0C#UmedTAhIe@DBKvBU?u8?%wrKxrac@JesiIa9O*Koe&btH{FL3i0QMqyk|h)RHq27=-+x7wxLxCU-pIfYu=quQtePqwzq1}xsnprTCCc2Q&q<J{L<`Rzc!crkHft@`|uG++DeM@588A3RD`P3UQbpM?R}0gVc2^U(K-#0?n(<N`)ZOj;?4SE-vw|A!7GE_W$e%rzaEjIs7@oDIrL-Evmt3NNN0!o(P;T;!<>82qD$G)HX1F>=p!S$`O)d}`qMs8xcp4AlSEIc)-RejwVF^*7R|@oA0$j(84LNC=R2$(WV&2(XfsdP7!+IEW{Q16W{L#$OO`2!szA0#7a9Lg%yt;fLrn#rZUZx!-6g=_ve;!MAi|6JT!6-0$KE*z>7O@_(hOP$C#O<`YAC0>}0)6Ep`xhWi4|-@~K|SH|3Pm9A_FcoPAbuedXu0f2^=ADHW~q?y+t6DL{Zz*R(7JW*^|dlOgx#g$Rb-#K<wW<{Q9<F$Lyn+7ZkbQ_cAyv&k?{mAC%z8BH&3?R1+aXSM)?6$oE0X%)@-Bo)#W4{-|xjeUk0Pxnh{vl$Y(Aps=N;VeyDl8>0GJS`_Nc*b!+bzzbDB3T$yTb!3%cAn|e#xJxYqG%RUtW1&8AF_;U*8<=&|xqy(me1^$nG3>N`R^zr3)c<W;syIWFfMVDca?nauiK@KY!6y{=Jx5HZUO)y+@Kzf-VX)v39vddBDsTaWY5|zL_8BQbnEIZlwbaP5V*HFmyi<z-@=Iy;U834WVlo&Cp(jStGthnn7-SaZqNUNs7(%3CE1I1&us|1p;j%9b|J~npo?%w#ds2gpi$<<J(r2eKj+^<POqBfOP@JefNo?FQ)+`BXNjSupUqaQO*E(G&1P2j$f0KImrz8l^;lPb;-SPZ{tR_(W<LyNwn==qy+AiZ&7z|&NDPgj%3FNY+<Hw*~}*mK2pcpt0aUSO<#1Z@|!&n1Z86o7dgLkH*P=>Qp7du=ASIgI%_~ssN=KVZkrj{uCC|{sh`JsO^}TA8l0)5@}O0OCqRyviy_iqBA-#N+eZTS#?&`3V<95-^_jew^Z-@+OjJ^*le{A=$SY<cuGAO~JO<=S1A5#nDNOK?Mjgz+a^M+whScZLT3k$XICQA|KWklM6aVr`3Toe;6gUW&J-<}T+mIpx>M48{`lQm{WR6m9DWy!2R?4(DfYsRNL^h9`DGjLtbOL|^@uWKqIg`Fi4zFZqbo)IN)k*h>#r?6~9fZs?z6D0jl;V03hu;%jGsv*u#iHost>r~v68Ll;$L3Z3^ZEUAg4jMldU0h2eH_fIuLpvR5gB+FCb+KWSp3+bP>9a!VhJnON7}{Z_qo>f+JF*_d0-<w!qHv19@lZvGJ%YYTzy?o0#`D2+fbR2wO<I+<-%m~$YcciV8Sa7tGjRawfc68xCwM~+z=}3;;`VAvbsE6{2|iUy`~YHxY*bO7~p_aP*5Ed{NYaSdlQ#JL0PR(eQ}5-Mf^0*I;{&{>CJRf=q)-WEd9qp!1w!GGKO!mq5E^crP%*`i(wk;AEW&rS;~f<OIp)IAuDvD#5O26*js=Wsd{v}F9u-Y#R#O7_R%h-b)dayr~m5GLnHZ7HSJFK9G_sHPAbIzx7NPDn{h)a8Tkwn#^$s+0*Rys`I%xwhKvkM>DINM?HlYGu?xz-D6Ks!|4*y3M&{4p{_?_rXK*ymIOAIoFdj9(KLD=o>J=4We5`Hb3mPvFFrOQYEYzx%K+FLc8iN4@uQ)UgAhFr1V;v(%bX)<<fA7eE0US__81XOG)r-EK4KRSXp;A$G3?=XjAYimf2pZ{<UP#p?t{GsE0kc5jTbFcA4Kh)gn~e>u7gP}@hz*=zY1p}8AOgvWp@J70bhA~U0o-hq5Mu)pE`Wi81v5UNK((;}IUDwc29!d;0S;CT5_ph<>N?GlG?Q3LNFUhL)=G7sW?uraRCgFN3v;RTVU^;M5etVvn#sc`b%mH#DHa;DNCw?f!oq?op-N7cloOv$BodU?Z_#>H;vvOJw~3dT`$}fwH0{GE1#Ay5=SzRD)vJ52R+~fm{dfNL*ihYhIVdtFN_22cG=!4l6F0^sF?Ym-88JXehl~Q0O&R-t!|utwGwsBSnH{ciRwE-l(&11#Hrx_n8a2k<lU5`&jrw-qkqXXfp%n$Pj6I_kmLEVB`T==JG3v_2D-_sQ2^hOy$fjHEz;^6e=O(fKw$}#yZAM#vHk2w8B^D?_F`YQNIj#qUbtVR#xpg=M6hjAl4`hVSrz5X_rw)qM;SLIWI{*Av_jQ?ElL|m!&><M`6=K2|^AJJ)S4v&FBh4Eqq$>ji6f`Rmp+koiEbCs^`fp1@Vzpz}G??u5%M~)hjlsy=md0AM_QL!$%Z(Vz!S9tyi|gVFHX{Z`#*FVG5=HD!DdF}XAJQ2iq@B+EY1wE+9u`qJod_wV^iU{8G)mf(X?@p%rO)bM<y~tjpT@89X~=T#y)G{3gosX{W@y#S`lN4fw)3{R=1j91%#-<7OD?v@*z;!MrlF7iLrwO`PE8|G*;S+Q?p?hnbZ<x1&5qGyZ<A^Ljn`D4E~T75pW}RxYLC+K2;F^Z#IT~7oES59(`*{~thwZ8{xzIGOBbsMAjFV0dQNs~)Zex%5~ZY^%*JNc__n%@m7j06c5aQ7^7RebY}&{F+;skJZY#Tw#`sM4!q;VT9cJ+9_lIR_NU|iO>TkM{=UF(TPn(XLKL%#CzIR&iI=s+5GG=C`I()7bQmJIZR1(71g{`BEizk9FC3~sC6(X5))KbqlIunZ%AMT^Vf<Y)2b-O@1C*~!_a@M0AiuUk(cz(m^v3$bkY;2$WmGc(Ui2CHi7Rv@fc~JtUs#xArx_jC5E+;or>8x)mMXUVRlLabRhgt7+5zu<i8Qo5IpYyG4y4vj937yVuPLK4r6-QTb(Db)euhP=Vpk8g>BHRE@rF8OYs+v+8o2phC2~}~V_gn|HQh#Kr!le?eq>(Np2V10QDA#qY<`fLfQ0i3D`0s`!6e)?Yw1{X@q{K8$EGYLh`kE7+DAgzwO7z*F$oWTfLex-H>1alAq7~jG$LR!`L`QdIEnG)-B6`*<;1xjO)NJz|YDmq7^B*Hf6p$g&8xpd!bq9$27O9kcx5f6D=q{q}xV`<0eoGucU&rlu)+KL;hhHO+K>TW#q#{$Hf&_-GC;}?$RUQN5<?nyIpZ;y{y139u9_>jh*#@$#KxvZ8oqLlOUhejMJT68b&zG+L+)Lsp%(5&4nF=s#HOpcOOo@xqEtT7#+m0Ow)I1#u^L|&LE~zeg5kW7NM3iPIUI%m{!KaRClV6{mSXz9K*<#!?Wh;|RG&RZQCFr;0Vd^j_E$6<@>EisabL-7fN>!MR)Txyc{+z#M+9SktpzE0|CY>;>Qz2+}q}ExH(#Ig^LpJ0)o0VVVdqSb_6wnqo5B-0kPz(ue7zT3cAKe|3AL$8M`RM%T`Tvi<`bt)OT(Z6tVwG5RR~`y=LAOjgHNb$-6bB+xoMokSkkKJ@-3x`TwffpIbO|w)CKtrGnWLMEFO~KJ`k*5tE9w0ab6pox)th5Lj!iDc<YL$q*|Po4xqES!8;08CRxmCFgSh2#UEGrpq`g53?C>J;hxCdt0|uNI5sKB9UrgK#xf|r-X6<4w?)62C${lHVH=jS>Qsv7)aL!w*52I5t3YP^XR4yLauZD8pT}G~llstMbFuLVx0UMH5sTt8eqn6eEt^E1)GyhPdadm35ZcNQ@+oz(zR0hJ_6*5j4Q~zmS03^Spgq>}BY$A7LrEagvk%XbF&#_cK5v@@aGqP$x+5T`+(Z%#7Kexr~s<hUOobCQlw%jIs?`7LKHCAJ4#BGEAY`UQ^$3xP88mE=>y~ihHv!U78DBNr|lI;qur6a*QJr!zCA+`MwGZK;pUxRO_+#JeH()d5?tWu*g^Z&DEGW2BLlZ?&G`sP!5OEhv~rfMY3c!e3wP2GH&vQf4{`9Vd=r&^u@J!a0<VN&Qjtl{MzuFVBpl%MuZ%vSf!f;4>V4^eTgX$>Kn%HNz>Ly5eHE%u;L?GfRQNJ_dC>UvQ97L<rfiF8NAU8!9oS^g~>F`_JFcc>aO5*1~9)IzD~xE3A}sG%COyT2)=Q}?D&lV#j^TSXq0cUS0dyCoV{dr|i_R5fQSA8pi})971Ft9^8Zx5qtFUJqxhbu*u4<kp-LX%Xwh<#RfGKA*<jG}R{^t5TY(r0dL*bb1$F7nSNyDt-!%8~T7B4NqLq<9b}^!L(X1(s<E~#%APqjIZ+<8DPRAI$jg`rltS<NhF=|N7mt7eg8jC3328tols<DIjY7QYk?hCj-;1v;AV2#(oP$tE~h`0A|j-}@u<x$=5zU;My@u_j7ODrE~86%T1WOS8(Hp__-~o-EiyV+N$Yc#l-54?)mBY}cB&_r^Et}r)Hi6UwJs@zF~a$qTl>-9pQJ}ky43v9?ai8b`Ezc*QOR*i`z3Vx9G5si`gHa3q}`}wc)BSiC=#<k02~?+Nd)3}G!_iAG)&YF)FH{$iH{_-SS=h=0TDzqjxeGK0tGMt0}TQIKxG9VsqpX)Up#CVa)%UrGXy*498v8YkcBp`aK6*T6xl)Y6V%AR7EQf54i|g+r&c`zM)^?aFT9I7C@f9GHC#y)YN1y1--z>qP<bjA08@Gm)_ilHNk+iq?uu8tzUV;mlHsCJ42LMv-0U8~3U<3Fsr&298KYJ*jH=d<PV@L@hkJ?ShHm)=uMR|JhcOQj0bFKB*)Bpb5(lE1GWNzQ+EMAz(Ha`5y4AJ?l(>)==gS%NiplG_k$qT7f6LrTWU3JcxmSbGM@8rm+=rTl;sstvrzsPN_*?wnLH&`q1G?10MUFz&Z-lN`Blb=>xDL|V79@*|5HyNq%8XS{vj~?_Tt4xUC%*cn)RluPb?)n_LX!(Rh{0F11+v#WCus;8Gg*T(qkF>X{=BPjF51BbU+|3;kULC|IIQ)QQ!=wXVTr+JU(Qy-_15y;#|^k^>aXDFOFl+l4}BQ0DqnuVd@q{UIEO{zanB2Kurj1+q?pS_GdH&Os}fsYKTPrkPB)^1ZEu%-ofSh)W0C$@Kede#Yb4iboz?oCUN#E0Tn|jf2_gGGMVSG@SW0uxPoVb~>EWqVaz4{g?1Guv4ErOcdFq+6W@7Rqi@>$vkL5jeB`%7L_T%+XxOL=n`FWRY&-21*7#hLLJFKclvBoa;RTE7X$)#sB2b$^7E0cU$|5{}<9}0lnopv6)01%KfbzaW698OD0O0vSYg=+4P@9ya){-4Z?kdDTa5`#g}=iBhZ`5J(EuP$281U7XO6$s+Yuse#ed>Q}9>X3`s#W$3T@N&*pu(zW<<PT<im#;;`=Zkh!E1}Q*ZfPV*Tb16YDS|G3!hTp1hjY+|^PV%9Tm`b27kvCZR8UMdNdYiSZfEoSRzM9r!}TqpYhi;4duOGWaLL%sP!+=5t&uWGXxOh%Opu`mV*`+1g?!ex|DbMM=pQcIa8D3TgkWjT%WN>ht8qK5o@@3fGS+4xZvulFCOWq35U!arY8^Ai&8)B`hkU#+@3+J(%mgO7m%B87vk5%}-wZU>ilQg#{<VH^VOm@wKO#W<C5q^S^!QUHSI@CTt2^!x80U#$bsvXY%6ad(w!@()i9cgwLIwM?m7(#^pc|tvsUj-Os3t(ZvRnN1>i;fcp#R$WM|E28g<B@W=l;6)7p<O%BC-Fq@!_9GZ~2`hF))UeUKz3EsBKN!BGwq~DOcu%4cjcw)YM~{Mi+8QKpn^Uk~JsIFH{bU9to!OdG46GSZcj+gxOthUa+c5d13(~p;Oq3LrB^<pizSF&FI?%AJ>UFd`lt&$u=h1MEof2{n^8u3xDNH>H)DBvQS3z_A~NO+;~0bZoC4@bRh4LJqtFIjNk3od`po~Keu;?`#Zov5XF%Un3YJrdCyqs3wts<N7nVW{=cMY4Y-g%yU5Yv2=|H>kND>kuP4)5GTQ<HmdGHqQR$rCjN)>Y7bp<2JZ)hruX8;E*&5~<`Ob!PDQv^5FS`nul``1sTvk8{sIi3{@7I{7M4o#%&FddB(BUA0f$ivNkWutq8c?-{sWt9-t~fZ#qw^waoruZ(-y(NDwT-6AF&&4sUR2NuuL?`~#Xog`Js~AWCYSY#DA<Sw@nQeHJP5GUV9A%62wt0D(+IM0t`_@1*AnE*>?j+(RrSEqHna;`73PzNH*%c{v*=7QRci5LXaWHo(v;3N4*ell`Ou&}Y5K$lU{m(^a&gyE1#4g!HgU<6q`?3}ZOc+2!FIh5Mu#hvr+=FM&=<O)M{Q>O9nt+2pRCuhp7=SI@#>mB>1#O7)%OFnO}&5U8+V-+pe@lGLC%|0yPYAzPFKd|yIxzZ1;~-{IP_+Q;9(sfxQ4w5@TZhlaJYL^o8_o~+T%28KSGYsPoJh@x`(MtJq8joh5oh1zFg_+P;xD`rqNQp3yXhovBr_oAmmeE(PQXNX;&BfDC(xS?Tz9Lb{_-8;I+V8Afs%=ppj`WHc@4Ep^lF~_{J$f<}xT|#3g-aAt6pA^LYjSYk+V6pzKgM%+<Hmq?^Rh<54c4DQ9U8M5jaJ1`U&BR-c#o>TlXoUFJpnxC3J^?w5J40pk{1Rcn_(^%DhOLKY!>fR1*Ab4DQr9&B(V)J;Ab)Rx^4Un-17K^wZAYMgODy3^yC*J;k1I8CNld-TbNB`xJN{3*k&m=fnOvgQ&$h3ZVyPxCW8fHK6B(smQn$Hpv5ctL}(#V}4rAjax>^j-`AGsdT4bmgBQui60ft-8oUV338|r=!%S<syYeEg}-EwLIMKnr+&m6oPxs-c=YP(CK0HYfau5muaJWFlF4BGDF|^%tBobap_zqZpb8i<nY?(za(KCu>|QCn%JGdNSM}FuYe0q=C~3nGOg9TzNi&yyvd7!UOMCD|B}`?oEgc6p4+fQ_tC8bP&Il`(G7+T{EZ)L*GTQ{{hUKvvo8mj5n%?==Ev`ht%p>H{7(NjCWFsBOoph9rwt%yG_ZpMt7S@=ePgx5MsogD4;<YG4kQ%=>9sTm?SNQBP|!X}8m-r}?*?>Zn+*O&HoWh-W`EYI<_WWl+3%vZ_l&?T@7VA?JXd0L$qJ|VHEfEOEm@9tG8g^p7>OdjD8UTIpOv9iqgWn(88*=+=OJ=ltK}Sd7QUr~4l>Ray^T<0pM|RxO3LaAs;OKFIq{n>h!RFk;`CKs!0s0<wPK)V9PeZicrsB#V>=lBTHS1q#Enu`s>BaYc3C>aZeh2!_>=yg%O2Z+L6!7OYx|}y;345N_;*>y!9zWoQ2_=XHc4y46oiug+Tr57m&q+F=T=308iw3B9JQ2M1DYw)=M{PDWT#v;LfU;-WF;RLRc}YV!vmP$slS|<*Lrq$Ki+}T(f3!y?6uHDxN44FQ4PMB#r?TkeP3p^oG|BX!iD@obF$E06dcfVL`)NpGItO;m58_)29;XATfz~GKY*z8NjF7scGXg;QaiL{khUCoQ#-H`04+cUc>9}gK{DGld8rMiM2F_VxvmmUe>b!&9$<?k(OXg!ZU@bgfSl$2dxnGcG|h_2owfVL%Ccn9!wcV^S(4WD?@2-}B-Id+yDz`U_u10Sgq;QFL%koj8l5SPXH{zL<gl10mv==aoJCGjrv2gVM|D$Pn54}xCTebr6I!y-?MCPRu+NVEtMniie5wf#BvR%i#e0oWxAelA5h&^lB*dr(i3%7%D_Zn04a#Q19-FY&ukDLZv(c4}GGozV<@9a@Y7&k>EnkXS33C<EN?;6P^Ofn?)?PqW#c$WtcJ=@Vi;`5~$}g0nf#XxB@k=kD>Yt+?>lV;cNRi9p8fu~wTnF%td4W%t_(<*C+r<A!P+S_ZSyMAv>oCmf?dV1gE!1H<y+Ht@F1*RXspT=EJK5eZa|YB~2;$^(ubKhaaGn~aI34BMPX~+t7c#jl4SEr2Yd|@0f5<V5j!-ZObs9RuAh?VM@rauZuTIfUY#|F|x2}!9?i_4i69{}5w<aytlq@%rz9N@VKrRtskG4mvtle3S=+LwKYYf2GfzG!=qnWwn*yTS(xtX*dG`FB$!Wi0o$!g{AmQr;<XYI=JC#~Q2+f)RMsq@g=miJd{13$B)vpyy*z!V@Ox<|r0)8*+BEmG`4IyTfiy%}+Vh%2IQinv|Aei7Yv*%JV!BROd5k`O@15+Z<qXK|V1B)me4fk`XLASRNFGHaHuQicwMz(8Y|_zFG~Y)U@vdK(1{JAmLE&l3qUaE@CWewJ2(Q!WPT%GEm%gsclbAP}qJ2*GeZtW3|m#AyvT$g{LJ^_LVhU=NbbLnLztnb5m@P2<o2(Qh;;QvYXpUYJTG520L8^mFK~x0h?|^ScJaAZBLqkaMzh<7b70wsB*vVRDw?H0dWuI->4<O$dFIR9CAG)%Ryg4Rbi$>X}MS$<_0&1A#mC^GXw7hmn>4(F*8oxmC`F%?;_7LTeR7W6BYY-93Xh$z}>widn+v20Bw`Q!0TyGT4o35hYndSq9S-jG~749~vYZ78}XbiqN=W>c8dI16`2Jyt?VaOaDk*zS^x5PfWaq;G}WS+hAgJ5ME7odxRzAQK##WxJ&80_penWQL}+fgCz04k|UgFF5Rm9j83Hrc`Ly=4+%m=@v%7;$pdG0iRNJ5C8%|q6qz1mL})w?Q3Y%v3)V@NUiat`&{pM~<1^r(22}?@0O&9A=~xU5|JTB%Ldpo5T&Qd*hZx#NbBVaYyUkqr9d^#}8~{}Y0WaOS)-X5}tdG@f@_?T5%a_!CEB&&v<Gcss|Ba+v@Jda7eKK@qon6WZIcIAqn2BPYZtbnh+SF}u)P8~dZQzO|9rBA(0E5+ehZMysJO(mRG|*l`d(pF;Ln@^B1a*dL5!}M-vRw4R=I;qpK49^BkEb520)l^vEtT3|$%!*&5K}gY`_!@ahC%e$vtp0iFx*hFI}I3wl1aBgKy9J;ACvHUB1lG9SjK_ijzV154T7YO{ok)*H@PMrKn*^69JE()H94>2a~uW}Q_t5Y49uS=cV7-0Yt8!o>ui&U7Qt!T2<-@2#Sk=rr3wC+v1{FN;+k7j*s+eX_o`3^Yb7!RL8D;g*EX;^gUF;I#dDv?XcDaQkCeKwK1>tp`%CY4jy6vDFu^#9LpKPIR(2qvw=dxm#TYY8M5m63_+uhNb&BfSwn!6H3seba@3KDn8Vudfmoy~Ue2f!V7y2;_<_+_li=gBj>F<Z`Tn*ZOeh~HUlzFc4b~Q1uAd+9#;w?Al2es+a_0~Qhnbl&7B+_ozMf%lDg@i0cSe2`_TL{u)l%LNV0(I$-`!}m>$^!_qovC?hU1%FzYWJ=`b~g492f4py(V@;{=0Aa$Sf);SjR6H3r;X;xSQapV`~ezxX)Xi8fG^z6+y#D_n+6gGt+cOx^3uVNvm?RJg3xl*-@Rs?icRqvWIM3OCR*Q~*po#1YMWNjC^)&@LHdjZJpaGWm6@ZkwK5$z;Sk(jC9A{*aZq(AqMeQax`PzJO;c#<>e&O`x@q?1nQBffp_A`YBw#W#T{JcAPk*$?jWs=l4z>Cno4a>#QG5VDw|i=gxqHsZn@<qcJZ8@*M}Y>3i?lISp5gkf=(@_JB=&S`ng)KBu(%^V!Yn=W9A}yS7_QQm)2~S@wu_;A2@v#U_v*~~bG<MHkQw`h9?iN>qfYW5G?Xs97hsf*SvFNb2*(Vn3OR}r^oic!iJOw|VFLpY#)LeWa5jnEb3gbOR*!MswB7SFZ1v$xH6LFvYJ~#PPJtIg(?Q(330KRS+qGSWP>aYnE`CBjuB8y>d0lYM?Q=7j4I^;LY;B`$vLxKvd@P633Jt3TV`-T6{LS-e<*`*eK|yy@>AEMdb|}U8656hvTc)T;CwoMQ#^xC9cU|0aUR&zL3ecF7GZ1ta2Gv4#fdH@lT(1=0aL9HX=S!+4<EQ01GXmE~<Z1%M-9y+q2tW=x-ElYs8*4Cdl!GCb{{q{Y2<;~yh-jd44l6JVF>k!9+b}`&p{pmtIWyeok@_Nn4nrkPA>@0yDHv1<7iUbm-^^5^;YBWPFRB<RYBKmxk}HL+8OexbR5#CX@HNw?yiT*!Ni;y2I=BCcNaOqHcaXvp!jTFIdl1bObZne<A#F%GBchW%bD*l{NZu!zJ@zV47eneF6|&=euw_!dtSbf}hzaeTBVa3lR?jluD%o6^nfld5`5QUWw*VJts)gQgh4k%(UG+VtWYGl>JF@hWvV@IktCW^Bqy)#?NyUGzX^_W^twEcewvllKXa}-T?DQ79fru8&$IwUbwMZ;?Hfm}h8vO!h`Q-F>sk@7E7`ux6M{*01m1Zyt(6tDx6NZu9is!3M4k2Rapk^8Ji{<6`KR*m9+4>QFWAq-_U}djVfXlN|se9>g*c1#yP8rHZW73rB^VwL3sDY(coN0S*73@xIbkC6OJtv+-X5hYkHfhZOFD1DLOjBG9G8-eLmu9j0oOVtX41MO$#{j29W9I^N`y<TE#I#9wauDe9R4UuyN|JvQbalD%u^BUnvdPix_Y4sn-5B_IPM#PdPgqQ$`ZB)g)unmYhZ&#P+fI#ljdG0_DHr-S4~Yu`_ph4x728LsadYpLunD~oF_Z9%qpL*pM8U3bE@ZNR#eGAV=QKo1;WOL(WzW2wwJdbczl(zf%pUy+?YinZr|8;Vjnl{oQpuKf^RN5{3Ex~w)Sn8B$Pe#I4uC%gR!;<fE=#nIp)2Xmvc{V1Nz@2_DT^0Yv<WE)LQohspS%hy0}sm#7|eJMmXxb_Oeiv(FgA1tUlFjy*d2aETg5C&CE!Zml~o+2@a3;Voim+94)Sulq}Pn#-vej(Fz|%J@OwaCX+Jp^D}U5rXMyBP8RWCnc&<##^yr7CJ?a4ae#wfnX_Eb{`Hap`#9cWMo;n&a<E%^QJT6Oo`g<9KFj2j~HRVR?2ln?|?B=zPRd3a;GVEQEWA~$#^c)DEbkDr%%eU3|q&FGuK*$eA{7Ky%@?UF*BO~~!9~VG8@3uCe<(8|%xVtYicQ<T8#nVPx=n-lRVjto`Wv*qvi}Q8>rJ+t_Ale6Fn<OkzqYA}h3g12eD%-z60x9*~9eWW3E?pm#4jV@UG_=rbL~2_qi`f8eRBA64Aw?Wm$6&(*C#jF$&eX!pY1T&8&x)ueI&)JT2=G6u1S<c<ddHeT=nT@1znXMNH-l#M#Px9gZc!M7Z36>Y6+UI$H}-;`8KgoYc&1U&<#3e+?_m1~Aex)q%L%dSejHe}Jg`0dr^^r4Ay0^3a$$rujaN^z2hpPGRSz8h`vQgJg@@cS&4TD<rQBWzXtZVr(HX0a2ABC<b7uL35Owf}k9B;y0x~*GCI;L<>N$A(gf4Izd9EjPP%uY1AlhP6;T~OS|4op&_i9U=;Fj-2t~iGQ-)k(!?aO{>Jlv9H<<EyOar>I0Y%N_qdO*%HA$y(_#)sNs8_0)uc`_|dJTPs`_(F|<6Q!V{I>U`njO{5enc@J}vYYE!HkVYlKVqn+FyNzO$|c^G$4puw$E1vYMJ%;sVi+s5>-0;_w>CsOJ>NhTmkB~2YUJ`y+~$R<xX9)!c1lSk`&jqT@r_sVLeEEmIo<ER6~Jh<iEMBHz7wdE@{d_dWM{Nwf;X9ny{*4l`rQAA;W0;G0{$fZtBGTmf&jTK!kqXEzc*c~1|72AtKTw`^nn%4={iodDD)Z>agb05+=cHn!|o+Skn>7cO_EzDOrAtYDQ1@;W*&v!L_kume<@3|?U4<E9bsQ$GthwK!F!)5z^Tm<ws=G*oPdUYjnal4daKHD1(kCAl8~tL1Sj>BfP_vcySw0dhKf-FV=C@{eFvl5afIOJU<eh13AxGI5On7*NBC$B+pX*9w);QiuB{r$>dvX&6Cx|-gcqR@uJR`XU7T3i#bcmIC(#I3)#{UPks9Lo2HI)GHHYsvN_W>?776?Mwd7guc22|g-(r1TupkC`2&IC{GpdXn;7%((%A5aFamqL>h#GY1pPf?6lg@L5-;!lz6V|AK3Ia?%BoQk-GyQf%&fV2W<-+i5yaMY8DlQ{$Pt`6^M$&a_T~=iwk@l2Xez~!g%xNQ2-BA!gv1)L|X(wr+7rGV9tc@sa_@PMajk1X0V>pVax~1FEfm1xmP5AEMA-3dxmclMPAPFycDnMmGiV<Ob_0*i~4c!zv!>Ej55Sc2q9+TSD?)ZPlxFt;ZYXzKHUoa%^*!mF#mvrW;_}hX7+BFC|Ey$--tSA%i`BXUGuG33UJ2fSgu89*Gd|z52vP<AfgQCgXv2|E4FaJi$AIX#|g2f_AQS1#;p{u@)1<ufnNa_A`E&CDl7@{v)KPpF{W)ERKL0ASCL0M)&L-%RwASztXyRQetQ(cB=vWY4)9F6XWOFZ`!t_6E!AmqNO%sglOEkdGa-%qR@2~Tn-kj7nopJBwUfBm?Yd2Zn^UMu(?dwpUM4-Hp?t+1J<#8X4(jAX{8BkvNrBsXY7V-&lFM){vs@kEnZN<b4ju?T+CfT%r4#e}@EKe`>U!_YTF5EhuSc<9Qz4=-;eg@e=`6cagPZE1DN{q_XHN419%o%k0$Ee#0&dZ9CJ11k&0UtJkcs#65&xG4iLwz;ulFIR|3@ubb8)^)}ej%jPC=WaSMYEd$4pCPO*Xj*mw19T6gG&OmwnBef+nQ;w8wOxzYw<@bMefatjZ_pHPn?ryV;TaUf(s&BLq`Lq&Wn;GhK(h!vfduB=P{@;DY=cl7l7$hLWBgzgDO+d9yJs9<glr8#w_g!8NLrp^At)_~m^ez0Vz9yi%M0r44)dV6L^yPeT=&sf5J>su(?*OK5nuYY>ch=>dcl9J8UW8;P*j!g?!&@*s4EX=9KnBve_OA(XhCzofMgoq^`;~9i`(V}EyRknE=q}xa~n@}J6^jVQqcy&eI^IZW*putC!kb>(Xu>XHG83!47j&P&~MFOt8Vl;Y3QRFg>JMw2h?hn{^Wt4P4&DJK3cZt*4VL80MV+8d48&Rhv0`d=}moMit3TcBEDaio{~~5jP!TSNROcUpCyNN`sW$%TiD7ZiZFk`$t2()C8DyV+XHEQvIe{@^(d)}c4)I+>G}^jC=RZu%z7{D=Go<)r?=b>nB4U5-C)~uKmBQsVmN^+FF@49qIJ>li4}I2#-NZ77pN+7ps1%37i@e0CXo!&TDGIL`hewD94G^WzM~u!7c3gS1df8cAjiO0<#RbT2OT<|qG04;FFcb;bD=DC3Vm9bNwL+a6aiZx9uO#Q?-e{da-DM$9YPF?#(luH3y<|O-FBNh8<f<I6TPGe>tk>`$vHsNtXO~K_7}hLw%Bu*c#DjnB~|-v^QW4p8Dw&jh&V5J+j|X!PAM%zte1lL+^987fy2VviLd*DF2zdEpuxZHg1A-#I&7APElidRxz|_f+B<zWGWhWnBKEu}8cwOOy}##|wv*D3+K~Sl#q7HaF(5IA1Up*y0u_78rwBIBm5f2&5P!rxfuaX+O}PLCjMu6on6|~A5?RlPu$1z4xFIMR)Y6uGq89z5s+B#vBF_8c%$#5AT7Frs`sZUZIRYik&CfzvU-}N~D&e~G*(ss`KMK@2_&Joh@I!<GBs#dacxW-j=BEtSl<efJ5k0?e@Tf0?6OpP|Jlvmfi@;O&^(9IK{uA>3uzs=X6Gm5Rzz2oV>t6Hxux6Z~!-1`$?S^R+%2I<Lf<KWcw;Yw=|1k9PPKxq7qYyq;$d6PlbUr<PSWoL|PYJG<mF0mAUzijL#cInL8!_a7vJ-$2&j`yoArp<-s!`ozSYL}z=BG7vS{-WC8i{4;KM7!l0B(RtvNtgSq3PysaxS}sezR4pfH2n4(o%kMSYl>HhV!~sRxJj(n44)jh%`IUr+95k2&IRQyJ>UD45dSwHwhG9i}uPBUmgVY5NO2<|7Bb{MtAqS0(_0(`ayXGTY0y$8)}nuG2zLf7DC+mmHuQl-bE?blZ`DW#z95JVp21GP5VpZXMr7i;n{+p6&EO_f;nVCc=VDVamyHq6%V2_pJ~vasjlcH#kAE&{Kw6w)Fa;iwwXuV43A8fCWs`44qjp})iFKeAOJK7fLh-(^vdGw$BBvROKM~}(b~v9+38!SBGy@L6E}1~%2j+3HC0deF>rC0RP9_!c_##Zl}Ty_W-?}<D!k;#`s4%=Obf~pD8A~a@_g<X(7Z+AJ<fkP;X-zGJXRJGP?;1u2tt?Pq({yZz$fhjRMMWrmI9ix*+9NO?4?argQeMv3FA`lda~|q^R{0ypTwP97@HHzl^YT<HZ=nX!jU2G^i}r#Q3=^5rKV?U8M)q_%olesK9VbD-tYT>5@O?J-xjC_Ge^pIf^YZJBGv;-TG5N<T2c>jfQas~<Qk^+j~j>>dO9-XabOQEsLxrnz9?O!+2fG5-RP!pP$?2^g}#Nntjw2&4$c1|a_2qX)2mK{xuYK~y_+MQ4{B$;phR$Jg2^<%E_nV0E={s0UQp=EFOc2=3>GDhHm%#D$DBAg%Mvn#{;cwjOV`X0`ZjE1pT41Ld>NukT;x&v#xO+JzIYnw=p9Ag4kB%yloakB@=})iZ31n;;&OaW7fOxSCG=^kRXZrlAN`CZosR6!FPZA%x@tF8o^}ctsyVf3<aUS|Vb~NfTI8}E!*#k{01#R)vQza9$_;OVraG9%MhuDAx8S{1ArVtnPXU0njZk<Yx-o2ifeEGFMGS8v1P3B48&}Yt7N!$yE+u}Bzbo3_7(d6<*TsYqPROYU@F0z}L;7(9m~BDJKL@v5ZAi>a>084$#B`2~al!usZ~9Jlt2s9hQz$8n9CrQ6^yOx!O63YfEN&Fb@V>KjfUN5>hg~Gy&zy^!9eIWiSFS(C5T#@CNb+V^o+7TGG*S1pk~tj-=5D=toM$Z(HBVdKx(x?4sudqCe^Py43i=62MG!!2$qWslHc+?yH>MlpX)JaYIkz&-C}!hkuQ({WbQ#qPAm_rpK$9P0u$px^8v+1NERPLVXxwrqkfHm?yN5<rl?nmJr(x`wC3uJJSUYVMFXRM8m@Vo3{7;wu;T7Fub~(Ucd`m?eZ90(r?&f?dl3c<`E$VIC7sq#HKmgTsYnlRMT-W~`hS=_p5Oa0s$2VSo0sec_+L^jNm_^HUPk>;%ua+omjD`xWzUqPYw+)n<FMW7NAU3vF!@)hzEf|%bd2r9S%LV&=%Ms7kWrSZWvAjpB1AQ7OXA(4V3+fs{t^vS^0{9hSfz1+U^JhS+EcsEB88t+&w@<JeY}RH5pzpqhehU-$AWCymX*1MKwWv7ELoLQ}iIhHS1W^JaGO!o<wciM~qZ)laCpBA4gO>u|OXYLJFCrR&1X$q%>kNWdyeeY{evbPW|KSgp7y3>^YYjdaQci%&PlDV+Xzj9p)UDxT9m<@zV5!rcH_dhx*wjWa3(k`E6sd>*lyaH0fvbz{7kQJ^LV)<6`-E{9hNnkmv4F%B`*{lnlQ!ofbU91K6u_2W#Q5Hn?s^!{%yt18UmZ}_29&qF2!jp3YuHZ3!Tc(ux^8zEI+nK?oPBdF;M4a8#dGBv{4PL@*}Knf|5S9c5b<-F7kd7aU3fh+*$;RJTm@d2fOP>`Ug;s_))Q5FWndZV>4kpMa*VrzGILMOuS>**-Oa98pRZsGnZpLLT5`N~*!>!=Pg`S-V)il-mvthFVSq?IlyeTs!oE+80RQL-9h+P)LUVn;2BDyuW0>$`M(AhkQHs$EE%VOtqBdVsU*doFKc!TWLhOT8ptpLjxl$<1&>CVQH`{=L8YQ`QYd$0cw)Q1dQ-+t*h@@jBCbH>-^dRL-@jVpVC!$-<Auq^dED_j8JfNGTCDuiiPr8OWmiP-{QYXPRGZU>-UdiEUHX<?J;(CljUt3^OY6}c!!-46Xbpv^u1|e6op@1}`$7#ELw`=CyXl)2lyYhJz`1&a!<(;OK9x4*JsubS!S;}BCk^jq|e9W7jKz0q}2iFYTgLMl;gL5|GI(Re>mC?=R3kae2Q#k3jX@0u`DBW`p5rWE+3Bx!4NCu-gtqEArlSf1TB|4G;M+OLLwHi2oo`>B?{vqXaJT98+XadlVCTZ<TfnZ2Mj-rN>MO_=hQp)Q+Wc}BqIY29WKIlWtARSJY{x=WQTaUp;j!;<z#gI^|Wj_e}_0I>F#XQ=5nVXBr+br<Q4(L7eUxAGu2-JK--h@^yA;LTk&j)rXI1tDT1c`PZ$Qg3WXSj81yEG3pY~K^;^g7RK&*dZw)(_Jruvar0ucF1#Y!Lfw!FmC2N7-l!=_p0Dv#IM(tFv<;SNv7|A(M_Nx$a`E$)#IL$rNR%lUkG5*uH4*^mlBQu$=)HW^h?_3dFl|bZoiGUZZTpERqJB2|G1^cq!i2AS1o#JX0SpFY|ehB1D{{jmT}r%OFgHc?Y&c#p(LldzpdGI<GYq>pS<*j4<_l&=PNgnqkK#fIh6q&vqw&d>@w94sVL$ao(2AM??R>LNeEVDr%}**iDTkS!3v)&A{)LmIF*t3}H29i%x06x2lmz1MoklO#hzk2mWB+ED(+UdnS%%Aw`1@Do}SJ{9lJ4A;=!DM{?*06vpFtbFci)tEQtxAeqm>x`CqdGoiDD1Dz;X9)kCp)5#y^@@3KN=n<PJTKv{)3awMJy@a?D>?(Y0CA-)dDu)1x7>2RqTeyQ3jpnXDbm^T-$7y%~D+<MSbR%7a{gFaeQre_d2v2d7?zK1>XSo(D2I(7+49XB`C|c&Y#VtF7j+Q(RcWfI`N*ZV1#+g70%o>{1QFhGuB_c?FfPQ{%bgsIA*jnoh-)a+>I%t&2h9@CpX)FRrkrQC0L3Qin>n?#oX8=h8LY~+~s3><P_xL!fjOAd4EeeBY#<t=Sd>(*sR;XUuR<xCfTPQUNQ8Kb@B3;dzhFl88?EgR~soBWD*g2?~P0%U$6`larYy*R99poNBYiN_B#o}K_%-r{{RgJGK6dXw(g^7k@a^66<sHnH?)xq+AbFo(6H5#&hwE>0ZRQkM=Nrapu`j9D}o3JbP7o*p3bDvNEFo4a02l%4#^kz|}T|B#-vQ}O#rec<0wPE^!4!>cfGhMEJ+*C>e221pc_lG>N>Smk6PJ{g#806~E$2)cMP8FbFVsaNFYkp{D1{wEO-VG0k_%q`TtINwUa?UMceWHK3{dQa5iV#;X5Mc&BARMBp5V_(qw7PsSqy}X}qY=%&jf)GrJjF(~eUeV|>6V|^hU8n|W(4xS9WU$q$QYEKi)^)D>VzO|kAO}Q@{;3?%uMiwUW|`6C(@r%Ahxull9Hr|9iO6=)P#p}R4z`@xI00LNU@C-h@jzefECMpa&foIVn|B4HgNgF(kT;FM}Dv5FZ>})J8)}&FaVs0+$}$vnkW!hc~abE?xIp<uOpUeF-QpNP%i&)dMKx0qbSIXErhua4W7sD^>cT7k2rPoxTD1w6?shQjuXkVdA49j)+_y9{l?ZXN83+5-sRa@diH?|)0Yh^wx3?TYkJv>0Z-!vi@nciO)GxfjyJ<#8^f48L6`5!MGUp;F!?)C89BLB_d3MFZzpJ)Y#28=ZG=N&VcCfg-%q0Id-|m&DF^`J?f3boB5u?4{<YRVwm{QkjTzMjpzf*KDC_vLARydC#HUSA^oCOtW|Y4SAZ&4awWL3%anrX^7Q|)2WE)o8e$-E<@N~L-+Pz}&HMYExGM0yyjo%ZH-?_3ffJ8Mgb=g<#@a+rz=!~BF|4SC>S0JgxuTpMaRy(ZlYilN<2G~?EG_TgYTjg94r$YIo35UG!cn+>}93I-z8`|XIJwF<V3JQR+$!66x++4WfRAd|=EkZof0Z&#YF0{&dHX04OD<$z4c2Xfn_{ONJNFzMi1%4LoYv&n>uN;Ma3%t6tF(2c9j7kCp^2{0ya9d$RdqsQkCqWf%5>KbDw*|ohAaK76%sVwr%N=WRi(E~o%MMon9E>2aD-%Ufa#zK`P=xah4=GuaGCD#Yy9bF~fR5Wyz$~<}-FEY#xh}0AT^DE<uVk~_o#2Mu4i}#G&u83NO-tpvBGQC=3aEGyHoI;ScB5s5^IDxtdpA6;|5TFCjARWpN|?$A9hxu2H|uBErW9!fePj#rQXVl)u_wa462DeVJh#b{0QEQ1J|0v<&9A4PXMdN58w{I9{2#9V!M6I;0Cc%{Fqts7*2D?X7YPyo{WNQj&$~60%tt<5Dxe|IAv&R!C4w<V>c~b#S^>BnQ_<%Ophl?43>MN~YR5R|7h2ew0wO_4OYk>pLOg?pTpI8Z*40zptB}Hi=K$!=K>2k7v^)o_jc^f=y~q&qEaL(C0VQ?pWbD-e@z=S|YXGE9+PD^Rw3HhBW!Z2{JIZLTo#Bub-$5DW+INI6^jetw!vWpCHL6!k)}Z|8sPXQPR<eqjM0OQZxpGzxtu{dsRol(dJ5wv4iVNr6Q*=e8qaeV*PpQ}P&JZyA19))USrHyh0`&K^kx^KL7Jd9?RECZRFoFbLi!0)fNZWtZgv23k`ca*=id=ZmA;u_`c|fUzsTw#p;|>*~Ne6%uk1zC~VB9{@(6?cXdkN@T$!&f)vnYE6zy%8|DfH?8dV+|<Yaq(zq9qOKjA2&Xxqsy-PU?KTg?)+#F9lb=E0pxqkgUx^-oYT9#XN%xDRr|GLj_51BAe!nsnA(!oKy^W$V8bS9HtIr8Vwvyst?ZuBf(KSRZ7*l?x!}CC0<pj{ItXPTnPQtlc>MkfEO((4hOH(jjPwH>zkcG)c`RFg^pcuk`v5S9caSi)xH4u{e}|5)l>5>zGm^R%ChI5=FgdVPP*=e0jVT%aKn!D^8gOx*mW@<u7~lDsHFkR@iN4s;I^E>5q2crx)}66W%<m_?x#F7+@HL$?OdmziqJ`DBjW@6jplt4Vvv1FYBq?0W_CSq6J7AAcEWH*MMzX8y7^S>LXOo6tC@qx1Y?B~&ILnnuopi0i@eJ^*@Fnj?rcF3;mmC9hTNTYv{=Zl@@6NL50C|%3vqS)>UM*EC<UyGAqLE|3r5Ia6Vb^mWUwHcF?-}2L+;Md!k*FCy1?h)X{Jw=)Dym>TBZ;`gu6}HEUN~qmr?$|G6$P;v?waG(h&6&1&kq5EYP+n=7%NAyrqiqjneIdJ6NCp#yCcDE9yEm$nx-cahzz#u<dU65cy|D`t!c@^`gyX24NewF7mmvCxN0-j6#1Zj7xgdcu5Cxybe12EU$xZEpr>#{81vn2YKzT0AEE%Zokm%E2-fhch3*FJzSn)GI#r4{JUysN6QH~KJxkN;dI5QsGKb<(rf76sosGeQ)Hae0gs#a$GrKgkK!X=2szlpp5&Wi!(lo)?6x~(xq}i5QpC6x_Nh4QEJpuaRK4@X04l)9A?~Kb9;*?HDQ+*AaM}0{_;KoRN1M1XXzeV`pL46;oH#vi7s8peXv}y9h~Njlu?NEBzH`_`@d;A0UiJ|l)1ld9qO8HR8<AF{4)Uk$4U@nkyoRRo_ggNk89%NiVlX4{Wba7Aq_k@=&2l)K(^NNUEq1BL^~;c&z#wX4N@xS<o<{whNf~3kONQ*8sUJU7hBTl;8P9)CatX2ifTQb!!>nxP@KJY8&mFkXtLFr)zHrHOW_r4zRlGS_sG>D=q0i;_-jS_`u$^{dXUsm6e7PaK9Gy%CnAi7A+ah!>!7A*)XQ5hG->RqU6!WH0%ywtum7ITrLj}h+Y^M59!t(RZjWOr<<Pgf})=KTU6&lwhN;HIcfqjhRU*v_8(airl1+az&8N!IyDpJ)-nqwxz90bx|CQXJR%+6Q%?Rab|HR^>S4N@#W!_FSW5}_wJOMa3U!N>-c2ks8A!=b&YAAt3fzfw?uYemtdi)Z7U8W;y_F(Kd`<*^STSxd$}*dZ-khsr*QUOvzRJQk(Q@Pyc-Z2*Hj{O%$zSgRcH(TaRx&ZHb?%f}c4&iw~l7AWuEu7A%TDBuRsDbB+mGTb>eiu?tTC2uNa0JWWkD3ozykIk*GOu-93eQm}e51;^-zG$znF>s7{vPh+tO@nHs4awwTFC31t2V{K#uS7x{CAgF-xo9@;-0c2C`VHEJUD^%{iv;k+Agc8A7Z={4d7&_kE{$o7EX3U9XILUQYc?I1G3BdAsB@z&1AAFFJL>z<@)(P=tlm^bE<2Kb2+v5UehFYUTe8y~bitbeI!#ShFHLg)*Y^8KxnW2;v{{IT?$+z|J_M=rvcbWh_yqyz*WKmEca|T)yhgG~1sn<P)C>%l;5#Q!=tT&KO?_MYFJ1VJ9yri74i>OkZoP}G=A9($kCqzfJ@`SL?3tP*#v_?Ih70B`V-BW<<;%S=XF-c6yHh<6U5FMG&H7yCgs9ocu{Q>c6CFK@$cA`EiCVQglpe8->6vEu4J9CjXfmD_G)~~0O75HSwL2LQUqFgC_USk($>%<=ya_aI&YR9`hiW1&G787IJp1t7ByMxc%v2JzY7j<n>&Y8B`fP))E@qV3x@jv=s?!Yj3mxN7l^U$m;%%?dVJGt!{PZH@YoL*7J1Fg~8BSTo#oim@?d*Xi*|51IhZT64{75Z6ZPE*~%#dJ#qhm|AZ^MoVH>6wrudESsVJ<h3rH2k5ZKuTG24BYc1lPRJfiD%JB6_f(i7{qYm=`sU>IjZwfoSd}M`E7i#4|lT-h;A{g8+UKSmk8j<s)#yewYRMpGrrs9cOMBMbpSpCrV4UK6VQFgEot3b`oQ1L8j=`>9)EM(}?OwXfl#JoWN9*_OwWNwqdgYWUl8l=9ueol9&Yp%A+KNcb2_XM&dC8;~TT~cp!h^`Jkkq4K`>-(_j28Aik&y3jY#eu+Sb7A;sWC`&2$?<f=l^NfKvN+2sZ(6Lx$%q}Ua6hF8>iWj)RaU2Kh{1nN6L0+$2E!t+L52#Tw&XeaF^%$<f5`Amqq5p;nt5Cjw^jiA9DF@{#9#r%b(HW9a$NRtJbHv0|PMCMYLMT<zeCNHmE*`*cY0J)tphfKFSDO1a7!DeIylsOB>tD)_R9fj#`mu~Q8R2JEmi`qn&i{Bo&v6`9N_C@GwM39FmWKCs4bEq|#wpiO^M4?69`Ha5Bo&s|P@Sa?O{uyYZeJ{WW0!u%rDW?<>q!oqKb<_zhPq)l>b(>pxIdA-76n@>y(iA=3weqbrdD-E^Y&|FLsKV*Kuo!niZ*WRU;@J&#B5U4^R7~Jgi2wIsG7^?L^AW7k$FJK>?P1YrXK4Ge-t%@%yF;p!_-gI1ICRortnoC#lf!H9lfno+Ljl&cYvVoVp;m$qx})=N6%8SIFfys~oxbkT{I>icH>6%pej^E%VJMr_fs2{g_7aNkOG1J}sny8FX5eJQ@vbAx70};np(}mMNK2WFuz@S$N0iy5?9E^lD{Rb5tQ}gU4g*^zIrASt1pPSDe2rOOK>k`%_IY^3^s4jr9jGq}DS>WzX{PO%7$uaQh}gTn?z3YGr@%#x&L^QyJ-=OI3jATG4++)LV8SE^rbzCmFte+n7cn{F&BZAbj~>FHb2v=6q;6^Ta}3_K4$`CfW+XfL!v`g!U?apto<0s1J~^FA6IGQU-8#F!>QAjM$m8#_v)Y`f&S_RS5!;>~RZdZVg&^mg6uQ6KC^@dfrmTJLb#bxK$og`H7lM8jokvH8e6+8#en;yLHQwgtzp6rBr2MnwwQ)75aTapCFdOvh8QsuRhvI+#T)dJup-iVLaSjccc%1=H80r7zu6^JX(zQ<U;`sY`!G<h{TO5(P_zWn)f#vU$=^!kXz(u#Me5Wc0-GTHm)6?rzYm~$o-kpqPZh0pSL#O^QOkFH7mbO7J4P)fF+Oh3xum4(hOm(Mf1b_mj@6|Ce+QWJ0L^;r<W^r1-37iS}??-8r{`6eCBa%CG?h016SxTTcWT7G1RvU^N=>e_6QhKr+fJ*kw3$G&eh%jiX<${%5=!Cs8=7}6C+sx{4pA?!M{DRHwm!?>PX)MS#;S2U$sRGI|6TwI;xPnhC0<MJWpW!~fg{I-kz*Ddm7S7mUR~dQl>6sBW^iE>DIVgw@xMuld5owmWweLCPr5gNmw%5%k&^8<_u~-5fo4Xu#A#sjS+VXIFO?f^emDb{0gOw|^h;GT1^5+*+*`KBu!xiS3we+(M<yu(#j!9bxAAsD=u$1KdiURas^WEmtPP^pm#y~U1Z1AwC$!ZF=Rc{JnEA$Dx5S$H<w;L}u3Cqfn8(P#o#)%s~1~!5F<@x?H9dFttF|uQc_8`}kHyKk@aG2(azXef$Bb^|7GJTjBe9NLA+6<NVoD)OmJpNGP^Q>xOg$J2Eyh7yl7!V@vRim7)fgoTa#DrN-I$WeHbOGNSQK=<g7nsm85Ze83qpY21<!_2Iv%cv8B_?uUpM|a(>D;@XMW+uQ+amLCYy_sOI2jzZ@NN_QaTDh>K#gg8puzJM7?!q9v`LA0q+kR+&pzqm9I(UX$;wmuxCtIs_EoiiElE2z$5NQXH!kXEJfqNh8ldbT?J*zQCy9$N;rV_&lsX;FnpaH-Xml0Jji0eeq+#qI$D=2E+X7DCRN@iKZ9@Va>K$BU)H!OWVSr*$&TO8O+zR7mReB7eDV$2q^u8BcUjeQEBkj0X6^_4>4)vFJf-U<6a2Tf8hQzt(n7z`A7VO1atU!k|Dp3juU2!~8a4zxU3?wwLst}IzH<Yau;B2I7UdBz|TX=D8OC>L$6pM_ql#`iOYKBo7AQ-}Ns-RjUV;KyT^({&dL9=@rV{dNX=M~`b#$HV@L)9J2RqmoKola5VK3m05bCAfYw$Hfe^fl5h4Q_FXgw-M@i%q7uLb0&OOqv^<h#jSF*K~al5JYO)agK+X9Mn%&%NRm0yWr20sU!eT1L1H_^j#RQCMjgS$bEc^`2}s4<L^Ruz)I>cIglG_u`W|>0<sgfyk54l#r|)$pC!V+{4nPJ#1hp+lj8`tZz+?I1DFIV2#H(5$uZk6As@nuY4e#Mwv~{Me_5rg8)8mDCwc;=ctY)Kv)pOfQ|2$7wc7Bzxp#Q&7fnk<Ao6k_6h>YzOT&}Sa>+YsA~ymbE^YWujWIR+j4^}sVE{IK2sWH2Si-HMcyTo4GB|;<>HZm89Lq-UgTzFlG&NqY9t1IR538PRJ>yk#SeaQAY>D5!D)Kqh<oDEGNA;R)$)!x)e=@cRdJ}I;Ib4=JcGAViOhZS&j7{Bxd-GDR;j<9@8sLu^O4-p1fX_!o1aH^KzZG+iLMa|T+gudyOlIviOT?6z&)Zi=`a?XpaK!Co|8_!0#jk0-xJ0IusWd+Gv;=5giM)f@rM~<ZU}cbN&zkv3twY^(_X|XVLW8)QMjq1%>mkDcCY9l7u^-v4sn^+O7!Z{J-P}Wk6pKs}IN+G*FaTZO?8?ev`RePQ6+n4;ZYoGL<^+NP%$c^LIgVV-O%6yBvk@knqHzQW*CUup35mpDH>!$uV68bVBIBVT4QqbW0A<^&AM{?aiaF`vCn><?CNXGTVkLP%4av^+s7(|}G9jNa%G7do$9+}Z&$J;@<Wg-c!o!6&sCI-<3kJYXE+_V*-)0Fh%So!iN={Hp_G=@!Mf98h(<vhwx>?rFGpvTOne<~EvV<%jhKhGN(-~+hFRFa}^-&?S|NBkeu@?WK23S#R0|zzDcljs++o5k6)XB3nu%JyTndGuRQ&N>cSU{nL9@LJK2cBkKO-}1jY*agwfERQD@PVI|w^HfQZ{~iX57LHgMA8mILx+A2$J=VYl@Wiz(?u^Lllv_*NM_jOc%x7_#e;y7s?+}ekFE9zHW}%UGohL7M5UusSI_g&ox{=rd~*H3t+Je&ikzV1-SGl9NfN%IGe-m7kBhzHMNvFS#a=mZC5(7767^?W9#f8BvXX>E`7<R44G5cWjSv#EWvu>#JpwKZRW!2zLjT*H1M48(Y}`f{=1tM&B=Bnw(!s%KwG>)*>ZM!!pPmJx93(aTz6~}G$|x9DLL6y3f{FdyS_g)3JNy=gyJLxe=bd_fKPWGSVpctY#;B0XIF(1mI{;t&wwr`1r$JH~^=n-_Wl(AyZ7&gUL}sMH;2C`pZIf}!LXyiHtxwoglVPwX(fw|>^Y|Z)iw^Th91)cY$h5!{H7Q^$jV4p!RgFC?H<7|_yqcSoW0C0Zt5@)v*(R~pEa4&?OId-tlq&Z&0{LM2XjWzpEm3L#(%B*&!AIceC-6MUglX_z9#C!po{ORQ3Q_;E`NY|P?gD;e2*X6UA@r!)$%Cvik!=!yH*f&uJsz};R@;0NrT6DULzh>w>K#`z5O^QK#+B|Q;!v=lENb&;t2W$22761h%4zT}+zkeyyz7ta6WF9cf%JtvsHKMlqP^Z~E<;iBc%?7vRwK*^I;Qet;AL#07Dr8+!8GC>tuO`>t=?3~d{>Se%4}hfeMIURK}>*X`uMwxB^?-x&c<a~^$;!%=u+ksZJS`di<xSA30p@$R6lYE)b-g0w+gO8Y7(ho7aJMUDYh_t8ZI-GeTFany)hp?)tK-r5noKd4A8M1Pf%|Iw66a!=7gM7cEX3UwfGl~pLRF0_ZVkr4FKy6eHaWU5U4n$K$M5!d1oBqw)9H6vmuue(i0&bnCl&hu_Y88%HtoUrh*n!SI$3h&=f-aNjVb8uy=q{@?18KN3$ODR`|0ygoC^mSCOX#L-`Oo7<+d$1n_dNIN3{+flL++A9;<5f4f7%b0R!PXA3>`4YA;X{Yu)(54$p)k-z7Z4%K(arlVuwU4=9_9pXrlO^<>DZ)@H?h6e}-H7!Z}Bv>xrGi}~AND;-WUj)}s-}>?6F_lL`z2=>W%-JIy!E?}0{0bI-uO)PYHPgA{sDnUg4`KXl!##N$GZPw}Rs6cFt#Iy7v(`%9A;MgZ*6A{_XF$+Oy;NmflnE^NJq1EPQx3jDgLZ_O<g)FrPxb|{=6OK&jG$%W7XAR?5kT2Hr1~nkD3-?S>Kfa<!#;KZO;ml6d|Al>t=qor%NHk%%0#p{e|YaZju3I!MAuOe0oiHU&_tbFvgUuFwXn`nRxF-F075{|2&^TvxB59wH!;ueXu9bFRC4F|Z%57;CG!}B<Fyc28Z?my4sHpRwj3LUqX3ro1vAHOK_x8;4lctJm0uXvgpX}K!LLFlx-cAu?gN>_N*QWom4Nh;1(&&wbQp%N_>0zRrXB|GSh*berHK+mBPoNQ_o3|~Kur`dJq@a~1<BO75XO+5r)OP(z=SmcGqVtC3zw3cp^H)5un}};24$|Vas|kF&hnat>TS#-PzTfvi6yn9`Oa_5r*^$-p{3x<y5Ju1l>4k4e?SG$CJeVbh^a1ED6MS;;1)KhzMeAwfzDCmOa?o-(u;a#SS4i5F-k%vzk`H@IMIJ(OG8*XBL$fd;errlZq{1@Iv`@PeD3PL<#FEZKD<Q?If31w?K{&WvqWR7y4&=6sx=$S<cVuGxLVa1|9ZG$>pf2$x4Z<})BL<<`V+6w39ycqp0uZ10yK?eR>R;(_9$D^X`Tjmq38)fW^{T}biu2Iv|Qgy*diIUT;MP5))8KN#pYg}kulKoI28K(<F~~C0O9Q3oGB!q_z1KTS+q9V=g<^0SGv{yq5i$UP{!XG&gfu!*nlM`0bwhAjH?K^U2t2NLnj?jem&~0ZMlL647_t!c?Hs4B~W+;p>kTc$ZdWL{q^mVZ&T)zrvq5lmovKu)qKG6f_5OeG(5k$Hkbpw2Kh5+;2;+`Q0o329L>x{4$W0=b$U&g!1X7A9tO)r=yFCGVE2U5U%D+MS+&G&Wzt~ii#Q!oW3bd^l6_;bKhr!A1@+56CAm4?|7`=@BJiPiTDL|1OP%L>Az@YpU~i0tS?VsMG-Ziv$=m#&J*)^ug1wvloP+e}Y+;{w_m0!P7R<YO44bqjv~sd4YB5!+I6OAMCJ_}c`3&bJY*E?i&$=z3#CQb!Es%HbXqZO|8Wencf2=XFcGX2Enkt+wkiDXX=gMj!{fvu%96~1C#kX!Mu_R(hpR!^Jgl{hNGGgI`J0(>tJpzjyd`^$Si^}{$71p!=n|7DQKEvl7EOJhJo08ePpmj|_QmVg_FNo_-+cJ*!l5Y1*>aMo5bxE#mOPLttYpN0|idlU-3DifE(ABw1E^rN9@p{Y@N6nvu^#I8N8!<RutsXh!*$!6k0OfL5=@$llOa;;JRmZCf6mAMHCPs*4Fi<X4;JJa~agSMLjsq-l;w#!zK~e+X+)CMSW1=SHt`V$1F|>&BmCHZS2`E8Q0jP5)a}Py|q>MYlni>GJXE?oUoiQm}HfT%i%V|j9b%5H@IoiME4Kph#IO_fIZ0uoM3EG{_<WTcW+Mc=%GLOOcXKD14GY7CcF#`L<=nH!k-2g0~;R4^2Jpv1;&?1(>iexOmX@c!^j(sSLyZbpDL9$cMf~`Z1-eS5(&RuNpRO3@!o=<5vH6$Gc7^FBABPhp#Ujk<(>17&!^%f*@LamRXHnOjH@C7G-g+w<!I3kzEjE~i&kxocFGG*P&>^d-&pboI7_nA^4d30<C;=~#@Gdt51a{!FrBof<YzA$}t<WGpv7Q9^6A1ndLT|oeqvgwq5N?ye;xK>Zg^=I76n4_n5gV0P1sR<+5?y|dLrhlC=X14A^0x_)?F<;=a^zD9INt_r67hut8ude5Cz8=+F+y7PX3Z83Sn#GyNukHLi?&Je67L>=Pn<xZ$0Xr@~D(jHMlfcYzW0<P%SFIeqqAbA(Yh8+}6hxQ4lrfm+y#QKkXzk9my|~$2Li&OIfl`F{-~NRGNs@)h;%~r`4&dLCi>ngl;xr2~2p8m%ov$YsHbr1VE<B@^E5z5>H4e8JoD6*Vesh0Y4^8l=dv5udjfMqf7FvN~tc7|hHPQaHKk@_(+~1KHFW{*K_^~T>Ak=Id+bK1JC{!c%gyiNLJ91<Wd*NP}Y^_DwZ)aImbmlR0jxqVZO{7eC<aGn~{cmAWp-%2MAf}-V6wIG3P&In*EMc!1Gc#sd{%iO9L^Z7{4Wg;vUK{trR;#)B69wj7>u@9$f=8)A)nmNPRH>Zz>P4=Vez7W70sci1x&fc`&E;KnM|_v+poUdaavifqTQJ(AeKV0UiKfRB5yR>v%v|s2;l|smoF;QyqHt?YoWRcOsMzg6w2_`{Z6Gw_@UnH#?N`^>{6ZhMz7x^FEFMHQZW=6-EgXwA^)G@9=LW*_phi3yx6-_iW=!d5G|Ny;ivw8*;(SzHgH>@nTPTJLcC)=eKJKguGV>7l>w>l&l=&ONSflGTx4w$>`#xurSR6czBuJH(X=x^392BdNIjW!l-B%IBybzEoEzCW1hb2#|i7S$1uV>NR@zmcm=OEM_oRp%!I#kXOQERd8VuRp5TY!6-R1ovz%%uvhwjR<U2veuBuS&L@X{iYlrx|N9#f!9Z8A3F>#*nJ2-KJSJt`1a<<(K>v^aWH8Y`Xy*<ibrTl~{9KOlrub$O*+%kFG=nmf^L3_3Jn7%vZ$M<-r4k$TmSL(|+yoG&dS6JbrbTh7@g`zxoIyr^4t%pOeS-$y{^*B_R6BjNidM_h`~A;;RWg()lF`zL}fr0-n8Gy0%7bG8?pQ#k2t6#Td0n8CZ)_c}+SZ^<?>o9lcm?=>Z3WBCzDPc9gDnK7nt~9Oga~&>eC8Kl<m<2g`R*dBu-Qhq#$qEm#(P*M0&8|0R9vLTRJV%Nw)g8JBkwD9H*Ve3Ell;Pmx%XvM4>PK@*tdpFKUlWexrag(LHeGw`ub<Py<dE}eP-@48AqIISkg0z7*a03B&Sx*FpslK5pGa1z_2u)t{a~x|Td+H7(T%Khhm<3IdxEa1N=(9`IgMNZ)6J!o4=11AP_U*jn$0MczESfiC<qIpU(n{)9u+Bo$yhiPeHC~$uF#rq;YZi*8ik)cbV=u1>f*)j205fh7WgOh9l=w=}8<y#~&dn)R6i?8@r?T3pG?T!Z4&lkb0enbRLk0#o-5akhD@mS+4bP$5c0Q>s9#yAtoaB8LD5Zal4MGVm_5e0LU>J{@CPF1(aZ5r4J3UvRYbNv-jgoi<<?Fqi@lr#H_!}l;3fzR&-bxdNnxNEl!?*f*lvSWsPC3vbrNlFxdRTn|t|bvx<(HPmH}k~!g7efZ>oVhDU+9&4EuPkw^o*9hZfnc1&~W)H>n$OollIT`to#yv^%kQ5#Gdl5KY8QK(=ANjKWcn-pCmz28wu5a%0-C;U}JMYOofb5`z4_H-{Z`&d%p7r2>boy9t0m5Jj8Y4=N~vvN+hg}dhEveyU8(j2+{(SL+^wt_(<<xwNBK1_9@iHX!MlZS_k<9Fu0%2m6j(}p*}v35yf?R@!^+26GebKTWSFrQ$^<04v{<RA@jDG=wb<kF*WS|MRvA!)GL8C3+cM+E*xm*DV<LUI>Le13B|VZrib0w&>^y6Z2$x`KL;XQ(IsJ^dg#Q8^>Cs%bOLS&Cj45UY+kLZap;@RKi8+X=1yUv0&qOhGY^d`ME%WdhM+Q~?sMCm5^}@q3&0iM4a-ld{8f5?qX*ua_OF5L;h{H6k|CkrQ^CfZ0&gaYGXJ5JpmZ?F)ejn(c4S%Y3_CIil|fFS(sj5_GL()e`^Y~E_r49jDM`gn&EIhFa&r4fU03%29oI-gsT$22M^;!ZDMZ}%36Acgn`6Id=MBr{>D%rsb@APnWjVeX&XWF6%gIepqOXli0n3}7T2o#FlN48Crcri_WExKi7)rr+-R*4eLwGD`>Io^|Qu=Am%yZ4IP}`pkn2$8zAE78e=5o{?;o^zb4#jt<44T`nQ2Qxxlei!RJ0_np8oaF~N6M?kd3%L&oIs|bMH!G_bZ8AmO>jOh2)^>D3u{5pI7V60RZ!)Mip<N_k_fSS{4RSPubI%wwXyB>Or)7VvjpHqqIq1%o#sWZP8Uk?Vd+57CjX~?6$c{;6B$BZ@yl-^5{=f#U?=fR5ZSrkfzkAT!Mh=4ARTkKbWv<KJ6iaFRak9Z^duMui0JpPQuC+>ocj!b%+l2Ki?0k+mR)OQ=OYyoEuv~+`~aV9V-b`goHh==K|JvJnDi<2!%|;1U&~ia4Zn){buWWr)KJP4tbxRUB@ECQ+Z^s@`&L({ZPJvyW1(mS7}>H?;Vx_pzce)3sS+NOKgY5M_G1U>|M-4E&SezM$*WoM)DL#`{S&EqrqqMxx|UOv0Xn>x>|Auc=UDK-wfLo<_hY{WI`F2r7*mk3yIy=(B_eslya>XRR3Z^zKjgv;AO$K37LQH=c4v3mG;R>Xe41m_X_t;MKKv%K7FIb}E=|2|a5gipVOMl_s<#<0w05=+Z#|4cMPI+Yvo%F}U!UzU0iI%<2-De99>s?hJ;B&avWj~LimH|iPZ3EuwcxoTmKLYerof-XGddlshwkX8)(kJKwQzXQ7H(KdyVOY{*MRpd!w>z!Bu<D;92F7e(VQN)EOEjizMjY<v;bW$a9*ba$}Ymqu2p+yXQP-=1MS-pt;+UNy`_AXu~fq#b-AF0M=bCY(Y<@%KftfP3eEkgxKB$ZY#(}OJHxk<M7}ye<1L~~rQ;3cQ`+WCOx%;>hrN{Ld>jo-cv7SRDrIMJ*e&MV51@S+Zh23U@H~Uu<cEFu>dF#-SuaDF#HE+yEbu_l`8P&j1Lrh_BIJs$1Sn??jEb^x+Hw&<yb!yTTmnPhTJC#6YXzMkXJo0$K@#kA;SJdj5cK9M3_ik_I?aFsQYcX%1pDEtB!5rdPYwuZ?1mx^*Hd7;)&M5&Sw_4><O!bGQ%jhF0rXn2X(xy{Za1)RWkaf$u^hHn1>LUevglwoldHpmcs$gjbF@{ME1x@u8BD4+G2dHfg4}xucor+oiwI37Mw7ih_5yTB;cqQavQVOPj<dkyn&TQ-ZH~kLK6A?CH+8ry#|I8PXcbCGiiBb1t&I*q^Z5eJ_gtnG)0dbNNYdV$occegpy(u*<P4om7DN7?6XWtgjP^l;ie>26LM~{IPff-~2N_l4F|`s_LMY7ysGP;o6v;USccM%<*8v@P{aB-ZDVl7}1*q?eE;3wr8^IAlDUh%s!1DF62?EDB)A*~h>bL68DXOYo<Dds6OoKX9wo5f}N>ckolxVhu?6&#T=sdDzPF`c@2nqw+=0Pk4uA1BCZe0wO$<gCJsl9=!pwmzWGQzB@SMz05X_x-R{Il+(KY-8t%X}ZJi9Ge04;Rhg&L(p8QoGuRfkwq`DpJ^o8w#W$AJI>3f(@_N$HDU4DQzhAuMUm9uSeH#N??h!nGI$ivSR&0<$tIKh?u#eY`Lm}VXQ+Ggv}`kM*uymu7f5sysm5zD!jU~XX&Q<ILB05@!!z}hj;K%Z9|A`pCd$4W}oMxRESb@{fy}visbf8{P#KUc}PEn>^-uH=Sg~?Qxuu|Tl*Tn%9fNr3DG5%(&&@e4DM?LF?G>%Xe(c4`{^t`N`XaYke5CmD(4=p)BM#&PqVbJHa(Un?sGaQik?#!{sGXM$0y`vmJdxzU9iCo_is953c^ad9hw4j;2|&;gW#-x;OOOfITpCVzILww1|$?igBU_pm+^L)i}c~NhEXg^D<RxeLjk~9s<Uq<2&_;4>$R=f4b>|`edxUN>)-t-QUahU<HNV~Gupmx88w43QZR#bQ%D_j^0ham??dh<pbjoQv+^c|y&^~OL75R+Sek}6hBmd494o2wIFp-(1h-gywS(qnD8aUU99hMvXitnb5X3LhNB4&&Ow%I~O(2`vUmEVO=TIDEp#p&Y?WW+A5oA9U97M#fuA~h6IAj$Cg-f390xOSC_lZ?e)mXgo(4gf>1_@Rf8LN-pu_x&(3S#E+|3~4Y0N8f9q?Gam8Z^IimdS-k5YAh_vGh3<MO~G~Wo<j;a$_(l=>z#x=-QKYswgPd9YV%Iu{U#fBr=PBXE>XgNF+fa1D$(H#vlpD*cv$m%*eC3EH4sC|HVK>_FyPXqTylXu2=Wg-Q`r_fO*dGp2FR!yb|4&?x$Q=^13Ib8jU~F(kpLn&q)^E6Ucba;$QXP7ZiB%9uI#s&S%jges0>2fhUgB{(1(ya)zAXhFp;a1R7ArdjKydvCc8i<D}>SEsfRz$t?LQX~ap2g+VAewJrFcegD$=%eh((^!o&;5Sc;4o4t&KtQ^xEUdZY<hZ`4x@!)i6o>RpLMX!V=5t--A0?G`#PEI_HoVf@Q#=MBFAt;j2SJEmNmro)&6U2SeCb1Ype%9?d_aZQPy9CJ!n&MHnN+}Kz-?O=D>m@^xgQ|L$$vCHclkTmkxN!a2T>RKoJ&r#cuyE}<HKL?6wFhm8RBHc|%DHaIa#*NK%(J$lkWNF4msm#PrW3&gBpVSQ({p5^uvg_>X=8fNOcC4fQD2`5ZxT@sQ|A%RCOnz5;;3*h=m5w6F0AtS{vt9@F-Bqn!o$0R=ox&_t~a+!cp|Z%Z9_f5e3mLnQy>H)>RAKP4VIg+PvwS0zTKPz8ONIBP)PXZf7Cs(hwquI)Zm)#a{F8H+*n{X7lV{o>+((czOTm|H}fyhi?nv;mVP<N(gsk&D_xxF;grwx8^u1*DFfUjEVT4Ujl!_+cnZDrrdh$qgOZ~af0mN^CmvR1kgwF%`{oxjrulFM{pNmakyCtGaMY%7Rn;Hz{1RIbo_Bt^H|2s<BwncViz_f2bUn=0q2Y0az4eZM=lt#{5ia-p(d@JS?wViScQn!FH=AhGLooI0Q`h`H|I%dJ_o5G3>9S-SH8toU!$*Gi>=|l0;eQT;+bfuNNQEB?ow=v<6OO}Q5{gycDJ3^?FBn&Qv9#FuF^wsEmkbG34dorX1~pM^9<xn5c*q!O+daEq7{tq~#&3*yxb&4~s|6-K)pOs>2>uh5fpJDt?kykzEjBp7A{PzMy`o@|#x%#<jXWJ@c9bND0LTEaHaTSZ*m;xwH?*j(HpC2j2uwb@tdNaw=2jaS&_B$J`)9PWxKjByI10;~aP8MDgUhYUZ(x?Xr|m=(OWUo_<b9BHx;R>(m#HTLdQ^Urzt}S+Hj=a*upo<3E8lKD(pw93Wpl-W9{vG(scZo{{ICIyP`&^=@;IB!G&@sleE;d+Q{gJ$?76Fe>H`-;9!do{WR!cQtdpW}nF=Qw#U*#xBVo~?bd8R+-|~^LK3gaN04aQ>GL|<yRb;S2X&~DK*J@DrK$$AN&3eIbpcGX)O3*6302IKtg}9TJg?yhtBhg6?Ca&3hti<(pXok1w(Us_UnXu>rMWLtvdL*agOK%|(d>tW4WyBHkt_Tp?@oZEM&^{DC5OLq<9&Zn1Id6}l$MG}RmOaTy2;ZIs=gelNBirtD6a<@bT`#^W98q0@M@Gt-FAMy^`1FB<U@Dbcq^6*rIwpw}5gu&22mo4#^<nvexL;BsizQ5MN0gv$47LnBNI@D1C~})z8}pc4!_|8v7jnQGT}aZb;h<yx(Gj7|L_(yVvq6PV>C_|jC1Zn3L4ZgQ%oH#k!zJpXNL_<f1TuWprGAHfShwTQz!^S8vLMc`JSKIAwhhckt-CxlLB7#sN=iuD8*21~K;wQMOr9H(P(xww48;qt9T&xGwcJtsXE%^gB6<R9Y_(%ZA?gI<VQ7YOeUH_JRs0xo>%QC;E9V#ARJn&WF;v=w)kuPpEWL{1$T$e;kQA}Ah%P`l*O5O+pmgn^<$Ob^%-;%U8QME@g;Hn{qT2){AOk9h$6zhy@6MP1I)foN7B%uapur%c3UB%MV_;s9ORF~SXz{CgBKq{iQH1V6P8q?pdNwD)S&)m~iP+I~UKJOik1?II6L##fvMrEh&g5T()`&HP!Ad?m?0RIlCqYT29pjIkL=!xrxe5;Hd9(fW_y7Z2%Map&`4Pvml@h)ar<f%)y>8J=+pG}y;5!N(Ge)aovy}R{8(%7?jYZzZUpMe@Z=KxV8d9AnIJPL|!;5)jRC7<IrOhg5q|+vJHeP>WK#xq&r1BZuK3<dwTpI+L@^s>vtxp3U97S6t3bD*^3^;m;Umz=}7Va2uz=}Zp6B>YTVgku(M)s!>UxK6!HB^RtyEcSrD_`+RgF)W&G8)G{q00yt7DVCR9e5Ea99T<DP|FW^o2)2(ETqkRXbnT4$HHp25@|<af!sWVu6kRmQd+2?et{clVp7to!z{d$vH|by6YUf+tc$$BEu`hJQ1aRaovm6ypuRV+*DJHWu&$hi9lj;Du;zgT%M=C`5{DJ#?N}&p=oteZ@8<Mhc<4fi#dNV38hQqiJ!_DfmOf%W)9s=98Kn@7+dGnuAesZHn*I<}Pg!l_CUek6?|I{PT@be2|2gQ8k&gf9G&>AT71A@<iSLV^R;4?lZVk{F8bd^!FtKP9fH;ptmcT@I_&?2!`PuYOWD$OAXW(X0C=>sB_-$w3O`2m9;sf5#SGue3zqiy=2BN}qga*>p{X?=${0@?})yUniWtmv$1@#GSG>#z*GMG&M@Uv2Kjfo`X%ruUPAVb-oacQB*f_*wg<3wksIw8h_BLkh_>ES!gDdD;ui~r4MK8B*0v&OLL`GjQS3T1lU1u^eIZM)8}&0{lY#}4QXiGNQgBFQ2JdbD)@DQ#3})Ogij)f#XIxTtpOI*Cr+xU2_jQBk=ZHZ1cB@AqVG{i_NdgclD7_}%ewY4_022s8k*{L~K{Ur{%oe9Z&-XjRLD2Dsj>E;^iFoM$5)AH#9}IuX*_G>h`+i^LP#?jHF;pb`Z~Oxi-I?{8S;FG%QIkr9kj@Jw0UHl|dl{xG(fw3$*kKrlUNp<Ln<Z_bA<$vMA1^pe-9E1P&(+g0}s8R#@;_DRd05_4dU%sG87O7QCFIMq>FQ-mXtJ2T@U{3SUkclZA0gxiEn-YtIa-jEEo@bklQm3S@NPtQy(d8#&f1DdqUn$Sv3BC!M2?l__|Ei?8@zT~=Oj7{RM@`-g7qCjc6w1u|n`zhj1d4Pe-4&SgiJ5=I9L>H1_>RTNC_`R|&ZmbZ0{8;~enR+8QuK6`OtpA(1xm&UVa-pTU@JF!S$>0OVp|kXNnPhXD^Gio>m7zP6j+YH{B_cncDjqMv!8JqPK~D>dS9Kh<>CCXm5Ipu;CT+pgul`agrLG7=i4goN5*5{J>DK7SV&GgZ0>rOqD~cSgX?2W?lIk3wKg$kpa4qij`+k6LzaI(*e?kkzk3j=OERYHCTagEL$+}K3>|~_#NX6g^WJf|+nS5byAqsJJcz&GK)VvDhDaOScuUZ2a&k~|asUHg~qEShm!tK{_c%MAnBZEUryg&WU&}t}NP}m=+E5%oNqSwGF4ADlNyo%Z9L!yN@qm48GN={}3#w$@PO77iYp|aQPTZ72}7NQWy-Gbm54;rU!`?Nyeez<7kMJ*r~U3`)381l2x8T#6<yB42F_aZ4~3kA?UE~DCy<9wb@)I~WhUkl=8#@NsF-AHXxKPX%#Qn@KE&m9|YA~@a;WKFmeZXz~e6n+qdj3&9jdADl7imRkt_~BpT{wP#F8q}vaV~E~K;?|b>%@P&H{{p7tbPq`r<Lk;LspB%h<I2A2TT!q7L!gK+us#>T6D`glGkrV`FdtcZx_B3HRz}(l$41(p`Cr-#B=0~qB0jdeakR{Kj<65gXILOe;;VYYp#_X<#{`)fo!0_)n~3Aw!sV;%yeI?JNQrzlS$tTFBPPSZFHVty)E_BM<}f~u;acL~G8$w>48G@awT9yDp_HP*`jbEoXhWMR+3+Dm&gYG48#Wf45R*}gJYdKS${l^AQ2*fv(4e2Bk92y5Gy)HuH6IxlE?b4{<>9U><Wnz7DO+nR&vf|8HxuJTqrKgsy78T=*zjAb+NF+^e%15xKw%+dU&#!wP5)hz9a~U;YzHJa9*sdXjS0}bmcX&y#*)75auNnR7$ZIr$D;8{Cp!GmHpl9CTi5}v<TP97A79KSU5!=^<AfzQ@x(zSQ)$R<BCY8~n>UcX0xn!9M1Brw*epQ?0Z7#Bu(PB1vl*hyzB|Nr#j>J6RC_LaTOo_WEab68QZC!+`IQuaR^Yh86Ob}s=;O0_1@W={a`i{XuXmKr#s#Wk#N@{-98yf{KZVO9XaNtBj7c`iE>3@s?w1zWrNSt@09QseV4))`boqfrZ3ns(H*B@EIeOQ@@md$OhA_|l32q0avKQp)i4JL*G(R~{K84Rv8=@}_k|PhAn5z?^KZqAXi2iV8D8qe)mwQZ;!VKT7C1iPdQxjD<{{x|X>P{4L;F$VUR7=&__*YNy0@Wa#>Npq?F4=}CZ|)7ikx33d>ZH<7?^Uo%o|Yi7nZc;0n*`tS<LAViBP!dQw~)}8jQK5LlZKY9xC}gMy%LjPM{{m*D|S!%8b1j(2@NCsS4;Ui+f957q4#z~;f+gz8kFn91K4!5-EZ%QF157kJsVRE>Mo=LCli4-hi;U1wLLP&1CD$|2l7^Qh@*)PEaIO<Oy@+vB4^aIz%y+CG5l$P&f&BuVJ<*#n_3p~uZ1lV^{j)*OE5^1UuCJ)&WtHrg}L@kf_673crr8BNpo-rTS8w`E9wN<I-A4qiM4zq61oKSW$5-;P<7y0&}ylnHKIA0kO813F7bt^lGie;ik#ZRDzm$`PbVP^ieSvW^wUP1a_zTL^7_Q%N(jd|T(a{|HFWp>BM%yT#$~ZT1kt7}35t~7FUD=XFr47tvjRjueI-#F^(AMHECX1KTRu(4aH$#{hT=mUa1Y9S6(Ut;^SDCQ?Igt>Wjup=DKss2QSGKeHN8NU9HT`2A6Vpu*Y`ExD8M;5MRxW0>}17g*}75VjFd}ScT<6trj8Q0!fx^fD@B**m|+3~(cMW$Ha~!dt{j;wHQ;Qi9f-QEMV7faeflb4(<o&Su>O!Z>k*lLdAEDM$6&Qb^yV(-s#Z-B4qXA5dGBmT)w4=TaebQeTc8<d5HR}ar#Ey});|cRe2lKq>#Qsk-C%CC*9~bQ0gRafn%|@)I}ocl9ROl&!WB-cD*^yy&Co*&<sYJ;5GvI}c$#@Rz?JX&<KDYpW_d{|Q%WgCGASeJhBpWR018kXNCHCwN&-^U_3m~Kg8jZAtI}^(ZvVHP+{?T#CA8KipMH$sV*eVhgaiHO73;Tk^TwNMz64uKaF_rGhYuA^_aa6=`mp`Wxn${CeQUaNy=lm<X``M)IElJZO;>Cmp?z-F_f?L_p&Nwsb;DihIcRcdLm(EbUQF|=Yoo2Ciih%yjdBfk$96DhR=9NoD@UPHim-J+$KeiIR;flV9y}<&WIVlOs7_9DP*+{Up-Q#+N3X^R?D`?8Dx3ldG#zo|+M;p}pnI_S)pyY~RgpYF$ZyuwKVNI$bB&+#CA#j*<yANK*Bv8)49VUtwgwqmpU0cHSRagiEJraD1Q;g>R#KAhPU6cMyx3g1Ew4wX^Rx@Ow^95pFgC~K!gH-a%K4H6^_>pAZSA`92yw+o$$sEa8}fp&GB}adbGdG=?N=`dyG8x)W)1Ojz3Ilr4Y_3}NI!)O)62P_V3EyS1w?HHwpH$$RjqhLr6?a57)DVTjE|KcFpGk57Qnzbl#irf5(9d51u+>Xb)?S|X8ZXf+v$~+9Xmx}HTD8QfFZCH*Up^<N$B3H#)l^HnV5ad_NRbTpuK`Sara=e=4QaE&kzd~L-!V_1)Z*4RsnH976YZ2TCadCd)DBWQZPM0N@isIW@I$n{6|sH9ZH7==g!=EoBK&jxO3UdwWGKHN=&?{O1X8ZPw3S}mVEM_N%=Ajz1!g8(T)eVOM0{Y+&I0T)D;dXaTtl?sG}iC!BKg=n&tCP?`S%Uh`I~PMeq7sYz6yL|10d@=cg08H2LR$mnRrOKS2=mso~@NxM?4IW~3(r^Kp*|PiCgO;$&xrkK+BL$<w^ZP|j9C&fNvhMaDG2$%5AB4BdSKZEL;?r<a^IR@=LkN$S8n&oQjNE_##6s!CCWqC)R%1)F^uTm-9wbQE7}r|dc=H|)4P{zOs3rtHm{m!*%iaerO4HRMgJ=Y<TR*DCYzIey4-yZUs7ck3#Kh`@U5^WD{X0@=pa{qTE3${o2ycFP^3_rsC=cJ6f#?mpYnF5_pGA1k)^NBV^OB#bV4L*IUFr~LGJq6elBkm^tP_gM$*o<(RXYa85z6~|7ywJ%i0%6MNx=fZxpMiZm6yN_JDb)R0t?Pc}1udz#AiKFqF+87fsWt>((L2h*OSe*%q5WBZK&*LXOKmN-0HC>3O5ccm+d{rau^r#UYL=iM2cI{dbDr12y>_k><g9;}CKPRG1Sg0_OF|mY4f+XHEt=paSd3@WFPVlA4OHaSDwv+T9NQ&?gLrK!+-7>no94(BXw=6BR&EF5~%(Ro>HYC01K`#?y>~|mH=%Wnd>Y=^A(6;Shpzga3n`Qm;aCT$-{Ne!vsyC)hFR}eLjuS<YXe3^OLc%#dIh0G~HZmlV42_N4h=4d04g?ejj?)1}6x7$otrL+Ow>3f;EN#|YFml7?hO_aY!Yo#WHOYX3fh@%^7%(Wc5ClLlfX&`UPDMy0BNe^*-m`f%#A#9n#6wrdCY?;jqtSHcr`Va-eI8!hX6aHIr3^z^IQhv0pSo@BX1~eHUbXW2``0)kInDRfx(6Y+o1D9`!B?)UAoIS$sLD2WGDn_WQ}@Pig4~v>KIIEJ_dRS8KV@*a#g?jLH-@gUH96vRFn~gt#ltCo-6lX7F6(W}!<GC>Mq{#&$hP*0Xo36C>uwI;+Ij8``(abeEdtXIzK8s6|3Jaq)+}BhjrygY!H=ZLK48`smbs~Q(8B$Fyu1EQYY^ydVa8;QsJ3*lc~BqY^$v=|+cr=cO<sz@prIJocOsG_$_8TYr;!@HudTOjhmvIXs`toF#|MSI!kAH^Nidd(hD0gM!iF${<7K1CEN15_Qq|k5cjM(MG9t?yml5gM(OvF`-6Hg-j>Vs6-nR<^o`;~1o`cimTwio%o_KY=z1<&$x?3Ca?lYM{4?&(x&iPGtf+Ck5>EATPi6J*b@A>_AJYlKbmme4*_Yi~=2todTD)}Zy=!8I%2gMFvs*!BiuwjGxumM>r6AKCyEGV$m2kO9mvgp`B5m{?xU=|dbw4lH-A^(D2ut3aWag>Dt#-f(T0*H&ra-o5NYl~x15{m|l>bO8a2S`!@LG|bRPu=#jIuz1{n<A0O08m>e@8@+}KhLiY1_<3(jT!$}2Bxb4dn<$U5s^d@3cgWNW**CS`t@~%{2b5W*lo<(&s)gPM#@rb>LE9%c-w?q*!A7EDzH^5{E9U_+P^<CV%FwMa91~?An*1)@yWO7JMqme>}##zOk6fzN2*S8tWN_G36ULALZDO@$O`}!91e~NEcr+x*+?+Jl1Q8f&H@TUB}4$eA1;oQ3Zjw|JP>gnU@Qj<7Wfc(AOZ&*2pt<3RK}^O3eQF3qAHG~E)W7pI1vqobHPXriE5RO42M-mLWP6`<QzK`0~jD7fD4KVsQ?Juc>9?k1YP-KBuSH~p9uR|*UNJE`;i`u3-P$6dvt^8n(gks_Ir*W-An&GXy3NFb$-8)o&TFQe!5q`HPfH?J9D(pzE<@{an<eJ$U<f7uyuD!k&C)q_f`L@Yfq7L?Eby%lxgJ293H+?j)QtiS_4m`R7RuSxkGkvTE_+p095F}x(ge3+qoSH$%Hr>90yYO&XQZZJNNKu9MF(g5|L!aNp_5}JxQlmad|mT1^>6Ttrk&l{VW2uZy8~8=(`|f8emHuePi7f5Dj!~{%YpDCFTQ%h$t(XMyVC<e=<oga+f5DAL-$By4y12-@fUkbx@`!H_^+0e&kkH^?r`u>bB6KUpPJ2Yq^z@^zl^B^KSFkSeHHD=K!HNY$J+_;+9S!<eZiy7wLVtj}#>+;^?P{n|uZ7aON!7GB<%OU(RCfGPYKA!g3QJB2P6nm!lTxEK(;psul={a@*~wQtdDv(R&%FpKTCPu*x@G=0uOn-Us{pzrAm4eID<Fu>U!KWv`W~(!d--N|2SDdC7^bJJMV4axPRs7KU=+Kt7%bium=rV_2!Tz4vY(B6k(S7T<fm`t;x5x@Pfx`(^fk4846j-S=0K$FQ%#|K=^mro8F^L!AexlopJ#;s|;G15p4J4iApx;eb3K67{Il_yOdh$kT~YB*a)P7!M&4L^F_Kz!3u+fsq*@VFCfsc{fQIlN60c>Eh?DR{o7S4e0}-=WT*gK{tKAojCIVBBoY6)%;|snx9=kcz|}}ou~%wP|JPOa_NoG4p7xm@6M^V#s5h3+F4Jx6IiA5tWImvm)d?zNqBD)7~Vfb$+!XzS7fTI!aKa5=$*X^@9Rbrufy<r`&j<zSMT@Y?e7J52@L6-#b#T{F3<0U(W(_HJ*CH<J@9f{hRuKp`U+YX7V#J7?v(3U_iD#A!;QMFWXR+Qpj{iML>A2uv;!MAYJrK{D|ii6w7u4oGCXmksHw?Mw0;nwg5-=TD_Om!owH3_7B4(=d6&=_Av@(!i{&bb^@IflBUs=k0m<3j8-BD&2mhbiqI)J@fMsvU+JHetpMA;q+3j?Yhf~+Dfpw%=Sa{FSxN_$w#rN|-xeL_NRX}Wy*p#RdQqn2(iFOtEB(T85Bt07S0v&w36OwEskx&uizjQyHJ|)a~Y0YNR+#YK*|8|L;^UbA|y}0^nmKd#!C*U9(D>y5suPAqJt8Q>JV>$;rFZP31EE~^)aRBX1cb0uXKu>wMlf;aT;7%zm5banvzbisy^<bU++$W)p@7Yr(YZ<Jf>)Vq{2IdpYDI7t$5uFd3{sTdquT7HHtP5^I(eaFF193^6&IvEPSSu>NBhO;sVyObRB2q)w4f^9>BW`C2&LzSbjELgxvoc>S^}bEs%%t)Mh(T%w+J<-#up0gz0!`K+Rq`o!`Bjmh#`!%bV5p!9n;6cYeqqxFj7yy<V`G!4uM>~$qa5xosa$D<c`R2-SRKu^7>wr<cHCnHqUSbLZG2HumCBi<`+SAVI@BGre}rZz)V4rQ<@OF%k57@i1iDXOb`~H}_0Q!kKwKwEeqH;~R30M6Nk4~wgQi2*5IMY~mO;23cXn|CC@z!#-_6h~`pyw>9h_WHc*-_dgjXK#W!G6WoKE13V>IqOcA4{`pv#4BWe;!4#p@YEB@P<OXhejV_@kLMCOuoNR}>%OF$~2L!)!P;&mt~N*$P(FFonoEsC*h8L73nr``e29MP@1gDnUB4y(H1TNF=vxl{*AD7mu7F<j>}%kj;a;LCULBaDx*44<?}X;WyU__6W^=OxfglZ(W)tE44r^Pi?9p?i-=r<N*)RO_@JXa|DP?j<70=gr!_LpOh!?Hjx8jen*`(&7gz3{q-|l)EjZi0&#1{?4vWBD57V1(W7TxOnH1)3ibu`aF@_H(_``7Y|(88I^q^?Wa4ENIp_xcW6ckt>Y34vjZlM3&TPi7`?sC7#DE*Mo-;5mkVp@`UA!aA!f2kuWhoh2_iCpvr`=!wkOmYsFi?k-B3)&-n@RvqRAAv5Jk@Hy|G_y#=2OwzS(509D{FD<ROGa7^8qV1k4TumsI0;)d=#wkSb!R*B7r-L{|WA@#@RgFWd*B|rgVL(SP`ow5M5qI_BMmA%gTtajo`#Tb(CBgFl`LHdMze-n75o+VWaBQI|{`y``w&`U;6+=r~Dk6?_2Glz3xsqZbw{<ZL0|Hjox-xkf&TB5?Nte5SrZ)Rja!uzt{ONDc9^we9bIMzOm&qB@B=?Vx@(f3L-#3-P4^7JF3Q5Xd^Z{=uMUtNN4Egz$;}&hW$wXwRBnTetEn{i+CBqWV8Vzn&F4^OKLKw>r=YTxxOLcsB!f#Cz2{CxU@fCmZr|zCwL6|)W>eI^N!&B@Mn>|xd7J1{zr?8lFt5qnYvOB*`mCK6xcmDXb6aldMn^ZSF{3T2<GD)kWqAcK!1D$x)ys0YbpkCIY6-;)uZx~VZ07A+_VqiB<6BcXz?lbx!Jv5nF%kcFyFN6$@x#F#{6>#`nm7n=OQb}85mGHo-e~s98EbhWNj&}NC1iDa2(U(Om&Dv5CaFvoEGypzFAZi6-C(F`z;5!{ggg$45Kt0nt7C69)T7bzp#h$`rrVDFA@nnkq~r<+wL!Yb8O&o-av3hUI?3##a&@o$UdEoA&w|9|HzHIS);~5#9z0{XMmdj9R>o|cK}(vO3tE!HbeoO1cy<V@6CL&CE$$9v2$?DdA_{(I%Hi&`7$+?kf-!BeLN@b>;4AR?<yb~zr-jDUV~JamdK7oJ}foF;UwsB<l6+vuuC572=&$ovPh9?nFkf<rWo(6%@3glnZ!*Am1z+|dSp`#P-ANPeH8A&cd+r*bKi@==;P?c*4~wzmN$dvP+gZ800Gk-S^fh`|Jt}p0do76hrnf6TU1)*1UugX2-oGi&z&8po?jif5=`yIlCT6QW{~<!Iq}jaP}6nx=T@|wOc_G`AcpC~1ioRYjzL;}p%5V)Q7Dtq;tgpWxd22J^n}y-Gikey9L<D5e}H#0VBBdf9)rUyp`$lZv%BS1Jp97~550R~xH+QO2tDVBG(qlN^?emzavvze5SroJ<Eaqb^bK6ihuSyL`jb}<kHffJ-u`T`krCp8Q3)f=qm5Xm=d?rxGbCex0~f7q8+28C0}dS4vQ!5dFk}K8(7<YdZc$i$0yv;sMv1>OaG;yEl8^*{+N{GRgTkL#G$p+>v}`=Ar&Gz*Q(xjYec7AUjU+mCX6Xg@ddr}RQmzY>=Hc_R(eK$4p;4ZLt9ga(8lk1SM&RZxf3;%~jSB>N`vb~HNnqf6(PLN7_lzD+rkXb`$q?aKaBMOl5$=-w1yFVJyn##UlL(FT$uTEpn(TGUG`)SjZruNJQbr=mW#aO1OT|G=rYGi|f_MYA0I@2|d*Ed&u=nWrh{T6NT=+vA6C@x@S?G7nb?G~TG>D;o!aaeJY{=gnfvpe+BCOHaLNYUx)CL{|0vyn{42z9HT8`qcGrtRv*upx?J){@pkn*uBG_bW}xA+)tvfH=AjZeae$y;mm1wlAKW+Q4s`Ma>`f?mZ95$OOu3{oOw@rDL!r3h;9Z`Kj@C<*;6=kO(YyGaY_hn&d_qWdv@2tq|%0gZ>}-9$0jhn{AGrJ;fp!uppB(9(pqlNz631{VW8-#ZnM%)Mp3K==v)7Y!uzpqzvdmARV-M^s|0`ZtxL`Id5()fMP0CGFh2Q{+Hapz0ZUh+E!ArgFeT%am;mOn{R9>LpCvER(l69r-Cg@o*otOzI<04Eb*rsZ}z~q-O#o<HY3OkV1d8AW%m|GBXi)wAH?VV0tn)7NThLI9vmzFw|kinax&QrkKKuO&UR}p$P|wrG8SXU6z$emB2*t;lNIXE?@-P@NC*rhQe!Ie%8V)A9*KU{tx6JO54;z%P@j=5Ohz>maQ36@6(B;2fg6YHVGGq{F8}4NE<alMz{c79a^}6OPAn7n6O+^969O`P3!IvUzA#|$OFphrTVnUPQQ~(2=(yGj>!|(L&i(qhPeqJi}=-nWyt(ZRDAy-3Z&^c_>@nfc$#*BXRRGW0QwGAl9&vJD4=ih#A-din>`H})7u%6OgMwR^i%<1V>4Cql>)qL1yBJePc}jFKIaS4WxL%QK;|n0Gvg7@$(;*@aX>BPA5^0HO*=#}RO*@@&pN*ol|cT`4|c5^%ta*?n-GK9KdDwf(^e$mM6?4bQ`|Dp)3*ZDrs96K!hnI)CHb2%JBYf7eq@2o-CMSdHfYe5=fUCd7`Z|%C^Ca5gb|U*|MRhHqai*|142Ln;{6*0n5AC0M~OwW`ht;?20r9FJ=aCi%D!imy(zlrwievqYfvlaR`-<|T2aBM!X<l;Kmdfs3TQN2)vR!5WcNp?!X&N}u4tXG@$Y^4S0UyX8aGWf`}T2?O07FGvb4$*)Y`7OclFnNk`N(#TnRk%&kL;0x8QyQ>oYejZU;hBMuQK)m7$SNjy<o$Nxy)FhQ`Vw;&3G(aL|g{8{_W#4_@NCAYz~#zR&vUsW8J-DR}|{GX(f7-IxnjfNgnLFO%Q@XU7M9W@x^X7;FKKWmf^fn?jgQ976mug}4>EGRCWtnD$sK3Zs4`_SFu$AX}*5!l1X-#A=JxwBUnqOanButqHNT2FvR|D>?zpJs(BJLD$8tE_v`Evw-FAv1%aT@kU|T5BVkxaGT5EyvcFaN)A$ir>x6KNxfFIET5$<i-JU^K|73q3(V<UKvN|>kPQwO$Q&9Sh~MaDW()!;E}?Kc5Z!I!j(u(8rxwzSyxLd^RT+)la>hkb5m;)ksP>PuQ1JYlmjl8zqoM?d$4+e)jH+wLDjUa|*~IO;!8OCMB8<Y@9#nRTIe3HH|GuM+5pM4WzA9q{W;5?HZc#u~a`^yt1NE2Oc2hay&&`4IyoU^{z^$zRouaY-C4%<o6-)fP1w_5{3C2jPV~U;vBUS#V=iqEu2v&~smk0V9Z<q`#Q1S^b84Da0=&qlGpsucy6QlkcdfkuL%QPx*O~q~e+@B#z>lb#$?co;{xRAuV16x>RIqXMX=~o2hawP<5JPcq0N*HEnn74ee;Azc_-R6MJbyCX7g(eCPoTKJZ5)&G)Mf+vg5I%SzYy;Fv`3d$;6CgVM(Vw>zrf-7FYYMa?q%`ns+!<nS3b$w$^zvG0XI9i&JAA}|kx`eD-@w2y$H_awqez64UWj)Ot(|@-1L%h(u|bx-p;P+UP@8069zlou;C68PqA5ud6n$C}H9-z_fdorO%ku4K5<Xoro2<y_Y>?!gwohKA=(F62fE2f3Z&Id<?>8^>qSz05e~d{`Wx$~X<|pGgmhkUS5zUR~GHVFJsezAI^&P<2fjV~=-ytR|8fDzd-S&gA@#JyX?jM@}cq`i^5cCnWJ4xW;jpZL>h|>_2Odn8I`8^_wYrqNaAm@XM6AY#gPm3UVgYAqymynKTq}$IDdauvV75uyb&=C%1Yho0Y@~3_9{m2a_Uehb=iILJMV`^*6%7%#l|GK>ykwm^(#rW{^beKx=zywFwnGpEfb1*Ve`4?<Zr<I0(!)w%w@Io6=PN=_OnH}yW>_1q4`0E9xjESCKwE$!3L20Q1aXC^j!NdPbAkMPSL41cWfPwZR(61q5yeGVNo(UkzWvIvv<zEHycHR}Z&E>%dx!tR?Ct-8n7H3yOkToY(e7nwTgt~+fvmi@df0*(O+Z8wZQVi|u<E*_0*>&W6@SO1*@~L^^Uk4~*Ep&PY-nXWvR1i5VE1+VG>w_!tJ;WX-MP%rm%qIce)pSO*G~UqRJ`7(^*9Tvvkbw+5?Fa_Kpo*g4kzuH~$&%>?!b&4%e6IalplQdjVhM4u3eZz6O`xv<|LoXE*Lh2{z$`jlU0;{Lg<K{N{}p_o()BVLtf8NuM~Z8`iuWjV`goc%7QdUriSDKGw5p*h9B8Wxt`1y|#9}DEck6Qvc!8QyRfw2gx}#8NlMOrr^9$oYJaQ{_YpCl44Ub8CHsrS44=ON=F3Q=ZR@2EBs5#0_$=&U3z1wM=0NBCe*xhf5?<>7&Di%fdP$hT+Z^qN}O!Dy}!a|5p27sczv3F*IBBR{8Hmx(6B7-dl`X3b<V`+3Ep~N%UOwd{`?&9E+iDtpkz)p$A;3M;kz@Ge=Vng9{3%{OBs*XlCr$F<dTj*+D6@WJexAQ<KN`c+>E9aSg=ly@H*t<>2NU20I?YJz;sdFhwfod;?ezdTeNm*#UVoclsp?C|uMRcaRDT{Z9mzXI$WO6XZ4+ls+<5+6Q5q<~u`vY|%|DOo5yln?82^a5%oP8KO+^UCH1Hky`2xD1<r`P#qJWB=c2-Tac#Gl6V`nuK$)M`UJ&ga<QJ<3}8{!(jM#{btb-3VtY^m^~ZeqEz)i}cSGz4VIZF96`I2qh|W-r+P0g7LQ*r8ntX=01J|nqu|GX~3xpQ=fWQTH>xo&D!kl-Lv$)C|WFNgV~Yc28X#Aa)JQ%@Oh5{SW1Yb7VI>DHInov&K0<|G^GBl>T5=N4d$}P(+sjB{o-P(#n$twhVo-~)9{M2J#2T0A7*E3koraq!vosRF#xgB9ena+$k<;@yq6OD5!n1jOdleBBHLw&vG0A@j{?B`M1C_ixbIYhT`AS&->?G^tAHBM>pu6P4eX4*Rs>H<7!AImMJwQaS>;u+s>DmpCd84qP8zHU@i$UOBOLhF`3Q~BxD{QJrI_Qn6r(O~RBSo6p>=rU9XY(*-(ocLlmy_tnTY=tp3iU^AWR0i${E)P{6w~jynVhWKhCk?qCOnE<H5b2E~`CpR#|MgsZBP8tD5inY*wz?=9CK=TJB5B=}cA}(x#BUlYiY;3bwoSeXcrz)?(XYRIB+kNSuLSa;9i?F<i_g{H?QW*vFsxR8s@y{jskOXpm=1)=I=xGz~bX<+X%Z-&?e2N_rUdD?zhR`mSo`$Gm0jMQs2p7we@}ik`k{*b25#wN>uTob`SV`3zX*ezboS_HJ43MM1;Du2CyeQWs;1VYe_kMla!vj1cnQoMU%7z5oi~3L8kyz3}zPL+aKg;vder`FrHb9R;DpQAbJ%DYdX-#30LodaX;M;a59G@-<i?M2J<zAM}?jU-ILiQGI(u^wa;y7+#99V0#mRaWh6g26*8Ojf#<185g=m_<HWKEV<5gI&lQ&yhP6^JB2J`j;dE+!3%Z%EhM&ggve$|(MzRxhnhAJ_=Dn9$a>6FX5sDc7DDdN=ckDqDZ&ZRdwNk$$PnZ~u^A!xz<@aL#=JSfD@-qvR~b+85z&byXhoskU7C_YFfG7<mN`g}Xp6X-vT>D5Z&tMvsOLTSr2~l?jk~jiWGvwQ<%P$8hlRAUVLOZiJ28DH=bDHS^ll9Ui+O?$9T_GG%>zS9)fZW=r=OFEcQ6xkUs`?{jw2C_?aXCF14B`Y;zI82{cX_ei0}HO2ze9pk3OVL?HT@T;THRt>6=2t*^`YVL=toYe&+<B(sKldW?LkLwnl0iziAJ&$%Atz7ewp%QuJw<TOPD5-;BvHOsdJ8CuBb3tjVXSD3=2uf`PT#Al}c!gA$rId=_-Fyu)AZ0~Nr~4i|u!a{ul?`%FU2VUlu&YeI4BQ6VJM+u(_rN7Q-})i1~cp>7;O{8BBa8}7AoiyiECK2_#_2a9lbGu$G&!4M+dOTBEkZ?*&Vr<cZK>4nYd^>RS`^wK_|9R6O0y$7e6=7R;+OGt#=`L!n#?u~YNsq2m10To3$wXXxinpZ3A0xQWY^QAy8C1Hh3Zdr-(UoFw9l=khcQfEYP{_!=NJ&QA5u<x@LR>G`Tw7{1)34kIf9AhB#Xt=`rdrdJmuPBPdAi!el+>z)m#A_`L2o%epj4cF?*kk%tRYW5ZD8-20kWkw7n_?yzh3z`tUC)u}wK%<TC-eFHbR;ZVan|X8wIFUiYCgLfVy9nVCYO&t74u6kkUu*Xyb$*(18Pich<SZXSp`xQgfjFtt2AaA6M>vnQ|e}J8_Uf<wM$*s-poY#^dKyHHSCuawf#+UHu~j(p%|9{==FJg!W=oI#S009qySTY$lSOqOSDsQGJd*UV!7XxO*GdcP}(&Xih1VR?5Qco%$|7?NkycRGwQ)25%*s!@mBKFIFRi(L14ht?K;Is{O(5eh7-GjML_+1uo@HCM7S)%C%RjcJUI(Kym5KDk!XI;Y5zFE<;0|0|1c(sYtVpp(%R}MI_6eW|Ayi7WKTm2Zn$<TUy&4o1xId!LufOt5KsI7DZGuLu99EwP7HFqHjdJ>xaI+8E9&1SE{f9CGUsz_aYshk(O)%K8x`)x9X0ismESz-%q2N<PVx=qt@2e&tIa@9*=afnrJ{z@st%WxW3p(wF6}t3x}y!zR69d)#&h@v-8k9Qv%tj*+_Xvc%#e|<2&8HkZ5n8Benkvc?OG;gSh{Qkq_k)0khnigcgA-*_HmL@Inxhs2=RB931pM<xp~f}!dN~*?i7)1Dy4aMZDoBK`-hf80w)x>)({*6nG$f8IFOxG-(*-4IlvFnwrKRCRB;eTXKoI2C?|vrrSB_~Ax_RqDW12$^(k!2;EoTAK+pnH#6rn;+9m4Dk(bB=h<85#Dy{I4qdb&AwY^XulVpEm?7ztdEq~S)i75SBluGgIKOuhsRWnhu2^3SCm4AwtiI=2VLntaF3@Lo0&UXr&tZ2TpywLOK!ki9KoJ5%mLZkdy0fqB<HnSXKTD~=iNuFAYeP*b@Cu<N)uOh6dhsw+Z)3Axs$b;!zjQ+Vh@&8h~EFg2n$1XSEuFKey0R?a=UTIl6;S%m^?cnd;6`1R}O3&?aTmg!G1H|=3D5V(Wx-lpKuuM)q7QJ;P_^V-_KaY#n!C0L+MpIaPbTbv6-};A|l~VGXXD)S3?eg=G#wI{QdMDnIhiT?Y6D?1KNf?k{PReImdIR7^)SxD=9b*APlCr}<I=P;5jlKW^kOYMl-1KccuFxtHD=MyV_U+~e1x3u=s9=xg$3GT7yyD#l#2eg)_I>#+NapDa3zo1j7wft0<&)A_cu)R5y`6^KUS3Qh^vnZ+A{JD%$l5uGihf8gO2%1>OA{s73ho=m-uBNVUZs>+G~N0@AhXqaGPn`3{3D$@6@zN?02af5k&Fo|*(_%frYJz9wL)Q=g~o33v!UKPW@x$u^}hn65~G4u2$KuqdW(k<lTFy<yxF6*Y*qXZ9Clpc-9zbI%BCTdJ(9-wYKsf0WV}S*d4!&a+G7=K+aAXjki>9e{XEV(3YI?+xvQb$C4~_u8%G^;>rhNdhs8Q>uisC|j%WqwzY@)Gn@NMXgYSSvNaby!9zl~bQ0NC-{W}e}YXpR4QKU`X4%el5#zyT#ME(cHZaV})Jp1<i`@YjBb76?Xbc;NrXTm{&I??*KUqk7ajv}$Dig(3w`;!j1^MuRs-x3KGIN}&{Lyr+j8X=iSn6FRJ8LrPExSo$8E9WL+tHTt~3TyF{xl~qNTcuAl%@6nWs1T;KW@*VPWHm=j;s67$kt8(D%LJMnyn}sCCZ6nVibQQMa?__bnPoPY4epN)7V8+7&9^m_p85@AY(-4wv2h$FW(!Uc3)8CE|Lox57us!!!3+!pwuthdArMC7275qSlRuWOfKnHpP#7dr;t67efsOjoT(>R|oLmXs0)YugpS5J0Tr-USO~9P-oI`FWPHH(<K$MB=CejNnmXiQ^4siA}RW)Y{F!j`Xo-o+>An=ht&vO0#o=8z&2=s^kjy@$mfuW%SU}}z~`Ey4%Ysz<_dgz{ra6I<{N33<!B=4~$IHRM}B#32G`qbTGp!UR{zjLGhj(SY^49C2%St$-vET+?J@}q+VeOON;4G=5^>a)0D=2=|vm~9&G1v)T2Sl1*eBlYxm*Wl;KKZU!ht<Iia#|1Hxb>h2FyIC=quReN%%?{vF#)1aSmdcVlyInQS9$pI5CFg4Z(CY5yvW9OI$lF2<op2v}W40AAt;$X2!6o@~nb-9C+!8<4?eqQGm-$gvZ8*RYZyLRI`VJ)hUjQUa5B=yAyeN$DULG1jMllB#*lP&>qLRt&;baF-q%W20y{khqU@GhSCUP>UQUZY@g<T^Ft)|{BmAqg&4Q4cTmVC$q4e)K}mn3EEznMg}v`OwAXq6ou{Rc0QyZU6(=&h;94Ta$7<;a#J1yn1h=1@F)IYa8n<rKMkxG$KE2&cf-a-e#8YBZ=3b#@xsx+~x%Ric#jE!NO$cPb0zCXzbJERRQ&k%Brz{kZ>SB}6puZIl$nVeumvJzdNVc)0=+`s@^uK>%VoElboJ+_=STfezOeGwU^b3CJ<BO<;s)BhvB8sy&2^XqM;$;dQ#+Wa9(I>>+;sM_3eSE;SXX$k)jpDI`N_t50HH$gyil%np93Nz6?@e52S{!I%aflP>zt16jiU`e7)aHz+{YfWh-pa;93ap?zG{sxli1bFqrWG|e205msG^!e1VaqQo-NrOaft7PBbL-6bGm`9V2+EYLMb5n}{)=a}9($$oX880Q}h4YD3`Q*E#sB#S3d4X<{mkR+JPU|uvW^N89mlmXQLkPHLUiTEAok-(LUTobJ3?PVfBl?t>_Sg;?=$k@^LvP^Wylbv41ZMG?b9!mRe9Ehr@@tD2@Am$JNstUpZEok2jeiGuGAgK_egijo1vvw6xavVwUb>Nga{}7=}jcRdC*8`=uOryd?IJW6x1tK*>o;hcL05{+6%*y3|xcFcOT-x?s)6%{^!5oTWqvdl?&PUI@`%g?&Yl7AY2j`0S98jvrV+)6G+48j?hGnGDnKWr^FG)!_w9l55HqJp`H=+!a%UkH2V&iuJMX5?AGT3J=&w-%w{FA!!8Fr!QWIRIp#P~KzRcczt#3)-ANue%mzZKtWL<65rrJ6Ea9vm=&0NvrRi@h-^m#&u|DT40cR#*dUIMy#M4hVH2qWdk@7K>WpTP7{V_^C|u^j}?u^iJk=xvEWUe9gG{b!RW3m4!ocU~hF5MSr%QG(DgxyufVb?y?q(NYESNy91rK_C=aq?m?sLDpWXbgQ5&zM&yS?xl}@{yibR`wdu%VYj*fPhaN>=L=QqFyhGZDF?GhEqe;{7QjWwNtOG}#jWQ&MCf%6S(V>qx7*vXZXJ}?S+9vrIFdpe+1s-Uq#e&HR@mPT+_$6{5Kt<JrbTy)HOr!tc#?v)g!LATR9wU4mb+F`)_*(FRV-7JKrFurnWO3jv_!8vOTFKjmHIb?czk0hF<%kFF(qKE9$uWb)dw=43XC0j(0M&QKz>CxpOZb#9VDfL3GZ0>rhW3XwWL2!h&_xSqH$RfxC}JItKT0FIx~C)CkZR=5doJ#UNZib}e)*)X*~8f$!>-gD?oQ4%l<-5^a=}S0;x%7$B62pA-k{5wBDJ9gqaL?+WEv><>l^CC<|5u=rzbmw!40Q{q$}XZX#R~g%K~=wNBPzp7Y3>Z4bW?2^##LsPnfMk1C&wa(?S)U>A+&*2?qnbBTgV3!NTV<IHG`(un`=Q1%V?%#GB1#eV)1{Su>_?l28Z0Kr$KUh{u%LD0>f)RN3v=IZ!0F<RIKy*xr>KaKIBP9g~}ln>r|kcCtVonEG{l^GxvkhnidFJOA}*-gfgqT$K>j<%Qm~5$3_BU~zms7yK^A6vA7Y1bmvL!C)8SLuB)yAP|mbY8mmCms9J<vA=JaBKQqUi73@Rg#)GBRRjmi;()){4@rnZ31_;X11WEs+VqNWf8H+t=>eM}+ORXDhNtzNX2t4v4JDp4MIe-<`HOChsFIubZp1F2FN&6hN1pE~QttvAzGy)9;`cy#zu^CoMIb&u7uxROP*TT@`F)5?tjGuV_lEG$Cso^Zg8=PL#m91pz>CaGhPm@gK^zLbVGTxBokG9!osDZ;=Fvmeey*P%z6n*7)mmFj$0_WnSWBEx0rt!Y;jqw=WR;qDo870rA$gg_EU-~mch$AowZuUX!@M&KzmdORd;9(Q1LoEm{azjmuePz8ZUs`W6{~14s!FC#Q0&TJa>13HjQXloe;X};i!7le_xGLem0Rp>)ompQ?E(8xfjpN{oh?`FY`5Fvhw}?rDGWBQZ4P_K>@`w*2m2P5+O@UPAKOUY)eHm{c!6?T%muycLb_#1gX}~Dg6G$um7yDJk6o8xevjK=G6(C)1rH1<IH?EAE0R!++S??y`>E5@SSW6)a);SPeNwI@vka(+@*9W##*mvn_Dq5j-@PSL)x-XUhp<VZ85+?lITy6IJVu8{jqt~^6g4vn5Y`A9mOKubAZ4D+>?d2#^|5%GTMPNSZB!X@`BTg9o-YLbLIB%3G1(~_$yH$O0J${i?A3xb&8^{5aG|cYdAG7$Ev!hM&{Cl%J{i@v9p@gaQ7AWMU9g&L&y>*qm+n7fMAKw$HG-J=K3fGeb&_b%dU0l5RL$Bm$)s0x=|*IW7k=W4=_J;Nc!(OjuKEnL2e2rIokbz3v(jn`VVHUZKpTmh8%Z2i4Cs$8j?G{RrGNsUwe9RHx)FXD=O6?;;<1@nnseqkUPG7-<^*Sj`<i|wd+qOm(@jg~rhN&Jhk@E~Oe>1ID)~iAg^n3r1kI+W2z>fXfZ`Hb&2AdH2hH3+zVM-na62!bEJKK6eT`FH@&D7w@{iO$R3AKpOTT72uC`joxp)n(k$gBnrmAZ;02$$T<e{gh&vs~mTkCS|T}*2exlORgkMzkZEt8HZFDI`Yjp@C$FG(<96N^UNYfo#vcCDk-ElEy>De-_u;@5S?g9rVuos5(a%EUqlqY|51jh=t=NtX>il()|w?GLbh9nm(36wlXp53n6hJS?52P?l!wfFUvnmpfX@vahlF^%a9RBpyH)+tI@1YOSNhmYT8X02w>YyMYR04o)id?nHCYp5YPI6P~_ayT_Eix4|csfT_+!BtM+dj9sIkf)=_F&U8_unD4CxKbEEBKu%?hbaiT|eU4dElS6Ln5=e733~sx6&kidM|HTXYRRm-+jq$7;$y~qr@V9RoQf5Y^^gPV4*sX%dluKmS(Krk^Tep9i_hZuqB!)Owi$L)Q>Mb#f58<??ATsl^zjRkvpNP23m%0N|fY1C<L$6~#ul01kMA{LP-a|cR`SylX)pH`>#FydVN2`1@-W%(_#tli@xvkG_z(thbv*gmqE~C8WQg4))32B(Jb?<>6=n0-1WqRcCo|<1;wBCEq{!sX(!ql%R84;)(BP+2=!wPMl0SJ>dFIBwFa~b;6x-lH^UBoSZP%+PIrhH12zUBt@hc{uYW|RdPxi65{x@0S%xXx(PnU1bfz?`L7&m3WM=Cn$&LH2|AP3v866M@%k@ya}_`K?x;W$@j1IqI2uJ;Sx&Eph6k*mqM0vgUX4Y5r5ag42+C*X5aEo|AlewcD>rkd#&MGz+?$#X$)T6BPLL4SwK(XsEq<3VzyYV#N>48-h#hX*Rse{)K}Uv3Ye_%<Pk%29wA6rDFiGK`<@(V+8df)T&5VbkW<93wTCz#0K9x1}kC~KE4HFxbWo4%5BSfz+kb&{OeNN7!GEx3bF`<-KCaniX5^DTKw9kqKbDUfG8>pYI!%q6(w9!v3`mA4l_=;I4t#SXvHg1F*pK+Q*$>WKpNr{(op7f#$zfGrT>F*<K3nDtIW-kUfQJU8zDhH3&;lgrjhtN7#Hu{w`@PCA_hZA3hmR_Z=+8ij~j20|H{FM2}^Yg6#>_OxhCM%l;E=Y38#_C)bQqyea19wsu0MJ6`5}^R1L02x|iCq*me`0a;$A0@#Hm$F@V0AyO~9|%yQ8{5Chc3epAEU<l6s|U3ynZ;~!=7TcTsY!6-9tDJoGY!10XLB|_l03B;^#jT(Z^tQxSL9SX&>n-|<i&Mp|N!K1HLNHFUM1}36}YVJZEhUNEScp8J6g@AO<oe6D1;cur5w5|h}OWi@6y@G8rq}A!a_8u*Y#ao(7VFWcbWC8}C?U~Zh9NEepF`Fmwq%>DJe2!ZWee!p8*2d0vf?~@(zEp`EaGYMR>N6|~KawA^65MJJ4Ev0-$Q{H!tw;;gKGSU68g(dfF!ia32d6|aGJYY%K$$mp0EwYYjC4y9ju^#rLvtN@K_*xoN?aK0q#b0@Leh-z>`=^NQo?0A8exwD7@Q9H)5eGT7VY*qAvpru8Vy)26ErV~FPhXqz}RKtw~Z7u0sB&!eK&h;ZSI^DePTum1=DdS*3N@KZd)Q$zXS9J#4$0cB<0u!;-0(%T@-ScVGl??tJQfklm`VY%q!>i1J{^comU&r$p$b{Jm*2xFM25d#SJ&nDP}N6LLh`Jfg$P<rU&Gv%C>0Fyel;)Bg99RKF--pXB4D{qN@!q(o7`UMZ-GbqT+}PrA>+cAg=M=p}Z0^p`!wXZr`N6?Pykp3vIwE-^F1`Yg$aNG?Of-U44OYht>O1?LCqDGu@F`0n0R<dY?{v)n`JsCA!$+28_=bzlFzKGUf`ajDY6pJi+2D1jMPJ7R~=4F~AxmoaNSwujcX~ap&DxO=}@hx2G*tQ-Du3D98uKb#NeJbR}e0>1ky`ob+M{T4uG`^T$Lv@c*=X$^~ew2#yv0yV`4LkA)8zT7k;7HU0~yTYtgwwB?m`&NTInWBvU+?~fqr>I1Jof1OtPn|Y^KGi{gEb}g7YZ5(YrA(am9gy9B;+Yg&=a;+9!8=%fc?4}ro-;i=^VhnMOPdI{u*xXtCBJpvJSJ43DxY5&B4K6sC{;Z>&4DzxIyfm3F0fWirF<vxbf&z;JTQ>9hlStb@p%yUEwhmYUl*86;&C~+;E<|U4B8fh1aH?62<>M3uo{eI%-YosOmetzrvCBLK_D`Nkw8|}_e&`kPro+I-a?OQn0HaB`$S8_Mrku6kr13`<R*tW?;X9g_OAX%&<5`{BOqNt@4lI|B4AV*2x3(ECy5Xcd$R*MdX{CzuqsdUZnwGYjLB|iJ!)F4bk}m-h7}n0;W|XX|3*2*p&ijbQ1VE|tQRpO3KuwKZ7Lk!yILjnG<x5&9H6e<w_H_IgNuSC&PU{`&Tx4r%m8mhcyL0hm4&Jx_UjRrNy5Q{fVY}+e>6;ZtdZnke%f%ycM9MJ<I;irmR?_Th{Fpb;ww_Dig@xxrbU$2w-O=%?xP&cTU(9GTtaU9app)vYpj62mP3yGji8VfeF7TgS5NY#!-83?+$HcI~jYujQP;&T3KxhNeU@#z6sLW^=nB1%;xOZQJBTh&N56|KmU>?2v;#BDF5~2ue62`z7nq;)Q%#U7HL-vI@#1(x94<Fh8=~n3d(nFPX2nGv>m<Jv_UK)*nkP!xP6sm8xqH=hYgaUh7;vq*Aa5~vQDx@?`6AP<&HOQRRAA-R~!vX7M9yOVN<!fea)_u55<$dPQK!*{G7JBmn5X-T$`JrI6;lYsT6u{m^8;cTKhmWBA*5xK=#=w;JXVyyuqi9pOLisH-Q`PB(;z@u<JNUU6Cb<>$pc>!ngE295yS*MgS$C^w0nWOPkJj<MK_cGG1LIl0-|m_DqpRscnYea~V=cpmLKEm)w;{lvp^5vC@TFd#13ZCY@k1o+Ux2jc9&xPTsOMvN6hQ9AcPElkpJq<enoi+&PzIGPs@P+^ik)HEzD2=dUj&plz%bsWmlNgw`1P1!I&9EZ-o$4sy{6g|^3ywb_;skB!4vElz9iCu&p^>oK@=FmqjV`>`=rgM^%le`Vr5^C26#k*`?{1x=C5iVG7UVi9|{@x1+Xx5QE;?WXR;)UB)9967I#Ls5|I8u&;xni18~VSu6(<LDv_oB07-HZJ+M=^i3_AwY&#^9GFfK3O}#eqFdqFU<4x`fsjidKNV=Lu^o&LJT|~ai9Xm&qb<%g!jdKm^dJn~QMo94FpcgQKkcT`GAraHjL^INeq%DX88`Z7acZH-l3Yb1k#*dV9FOroqU?R>)M{MZxt)36h;pMd}8aawSU1fLp>(C2<___fVM;_N;L@J=w%#qD&6YM*I6sdMTBA?M_uX}NEL|J;K5DnkVzX)78nvxr%1jHn;iChaLq-l#cp=&FNJ*U)6ulOgBcJMA~Rb#4zK}cqU#daAwEwR*|P_zVJj5pE}DvPuy_I+%|)ol2(Wnk7b=8xFLiqhj8Kv~1iW@hN2cH5<UpDns~MwlYUrV@rn$EH6=P?=rV?v>#G!}p3-#~{q|SBgu_@II$0<>63iMyZQN&n!FFi1p7Tb?jDg{=puVXs}*#a2V>a=cII$9aL&^I8&YCxWUZICW1gTbx0%nFiV++f@zYxN*pnB^jVR~XQ9Hj;l>?K(Lzt$Gnb7Xc>~k$@<zv_3IjG)9E3j|9DGjZz)+%gJdWHc*pPlSKdOL4u*c?7CY>lULyiCe{QFiy0Bbw<1UGN*1)W#7`<at2F6-#sZ**Y~Q&ayM37X*yu|SFSIGAW>0HHs1;<|E=Ew983kRP!M0z=R81H{F9K67bqWiB!lr<zZ^5fRmh8GpH?cv%BdT-pG)3cjB4o&+do^U_g4So>+yt(X<XHr2*PkiHva1VgU8*gmma^l`TX+y?B=lMpu@VQW01A~mTJn$cV41>g*TQdM0*9@JHLpN(-Vir&saJvM78ot=i}5U^KrYNXSJ0S0Tpqt0J20fgHUFl^D2zAxvdM6l6SwPZ7k#~h0ZrUZLVM+u@2sjk!68J3<g^Z!l{p<S7qC##Rp^(L2?w$#^Jjckw9@4OdPb9{N`t~v`f3IcOOZR17JL=<9eSuw}HB!@*9jtGg3_$VfS>XqjGv|oK7g>jl2<m5nDZ_Qvfsc}N=(ow7$$G3p{(h>>3p<jI0vd&TNRj<gbk)>t4gV)L9dgYbDsN!9&7@lwj{i2le>A<rr4GtPqDVmdSm;rilECkBcfX&L7$$I94krHq%BYj(;2`V5{g3%|sB~4k26x8WqgxC|)TxB4SJN!%y%?Z~$Ok*0QwlWH<+;y@x+6EH(ZNB$#Q%pWYi!tWDvF}ln7uXt7L16KbL&qOri{f2hH?!{`dl!HL&LZPO6oxJ`!Xcw2y=H7Mp~7QLE0<+#OZd>aJk%%ywG2eeApPgoqCcan@hM?Zpyz{_<9)`jt<DA_O(a|05U%;A!iv^TeQ5Bndx~5fi%Q)ypRwHDhks$d?m3Pf8cAv&zm(w1YQ;@TrZOf$s~;SlsF~}Vbn0jDV#leQuABQB6{L`0hgG2!gNl*@U=z%1?6Ir_N^^@htTl{JsgLU6GQa7+Da2|7Yk`X~pU)C;vfjW>Odr*wYal?kf0XM1Qx1jWM}!+mPZjOx<bgn}nCRqJ;GWqK2Qsjik)sW)j14aLgV^fPES|mEy69Bjq0<C_MmW51M7Dn<AOFt+nTRL=PK!c41)8;Rn<`>&8(PgJ&xRN_3y&P&)TRF~m5Y1Z)>>=RVlX!MqPA>`4zLjrJxW8UD$zGBjK^-jn1)(8UQ1RU->*sBkO!@-)mY+Ze+rRK?oy%3cuO>=vctPM(PkbMf}=oOB?IlvfRza<6zTIDoS!AS6R2BKcm)9q0C@JKTQW^nO05S8v-DhUoK|xt95A6anwyVnIkbZ)tP%-FE)g;Lw$xlCr9i2`idXltB13g@`#<ykVz8yL&^`qmnJTN#SIXzid@K&8q3AyDFXa|tSgge+_<pw0yD7k;Q>>C_b(GlDxS$LKqJ(*v{nqSYY{Chit5@2q`-Z2(5rV6$YmcNJBQ(GW>E~uLlKgnn{pWrkF34An#%zBg;O#LNpk=aj`1N<a!dX+MX-oPcb_VcZKu>B43ccB5;qDU#fmp$C<4@tFgK-GAk;8xZWD=xuC4X|HjyRpJGDX&E_z|1-dc^l1#}+eAaCteY6_F9&T1r;M)rX3RXJP%zeKmsKB$)2Z5K(TS__G)KqC(^I$b2gNO`^ta%Je8yd)itr5qx+0#*KlWgA=2v%5p!2YS<__F%rhHolq<W3)QC7j5y1HE7Xy{#MS0g${BEuc~EdZsfCHngH+RkGwuct5K%&n5YqDE#L?nyIvSEXn^XVSYVLCx4o^!LdHx7O3-)igmdWF&li+v}AYkq$m;Jr@<(t|zcPa*3(C!hfxRN0050)`)iKIU_TE#ue2J!+Y@15XH%lk)@9~P5deid&|4X$Xk2cKTp;3@aE;J8yuaISPG_jDZ>hE?s;KlXcF=B5TGW$H8eZDU8n_duv4s4M`GGW-4c?PjEUIhWqLdO!^^13gA(3s47?IB!vDE_3ov1(Z-uCwKP=C=?r2pkPgB4Be!AqI9~%w8I5*HHXybP?oSS6dT=JEzD0w_wm2y8GS<qG5|?nc_@VH41gp!CD>0!gb_Qui>CO>pX!&9!-tCawRS&KK;#><o(njSwKKdH+Nx@=FE0#SybR?1m{;AY3rsccpxZ%(C=Oh=Fr|i`hQBJ3lK+r<%nb3jQ=z^w%Mf`y2!n;!o5|&?JBmbvk~kBt=ZSBU{DEMi+hHx_u$u=|swaaWpN4W1oe>JMoOsfBeATgvnqpE6wuB3RZ>TsoZdI-qVBi&{ggJ{knnEtj4_M5aI!dd0g`2CO_cf#)k&hAbt;Vxo=xt*lp2hkcn@2TNQRgRm94$8UV@zGXbu)?*K|!e)(xAYL5vXfqefGvj`^eB(bK0|=i8%_OgRaKZ&A4eKA$8qZKV&=>jZ~zwT!$_ej)oTA##LU;S4>}KR<^a^0sTa#KEI%d+ts!Mb?<?i(W>?-n-2kxiL+Q%_`hL1tj&(TY<~clpgpebm@TxXlHlqhHx<{pC|=IXiA2r+N>%O4hMGCdGpL(o8Zb*<PUQ>Vm;qG^#H(=wN!m{eF2mQmfRD@yfUL9SqeW%t?c@bHx%Cej{&>(4;rQipP(N;|Pnj3Ppph%uuw*|IbNG2sEH4b$_bM^bx5zg%+3q;i7j^$X>Xe>w!74Y5>FP8`s&*<ZUn@N(C;`YGrz~9@14yGj5`E%hiccmppjew6U<(i=^7sz#kQ(o&<_1Lc4mGtzt|E65Tzf*8;~1f*jSt+_NUV$(wWb&zf^Kc3Eu|Qg;)^lfGlL!EGyMFt5%*U(MldN5L7~~#+F){8`$^S6gI|tGHKOZ^TO1MdF_4rFPq-eMwu<~$qnV6-ru_`Dh*x%YK6^I{Ts8%abSzbNnrY}FGc3Wl2k}WufLS=kXW3CY0wl=nZ&M-OC|Q!tl|5*E<RXm}lP}|SIcS50U5aiwjU%{gL}Jqpy@ZUY9SOOq5ydl1ZVz>vPV8ZRdtAGOdvwcehH;M$pWH*2eUTu4<_DmAT+vJS=-^lP(8EJTTGSdk66)k%y|r>YrL7@p-L&4$dkC#&K|9Iwm}O^o3rcu)#=`}iyb>r$z3w0&I+<OctVp)gc?(O(FZsJ4vHRe4V{|a7WZ%vrS5kuBr3dIJyqU7ID3W~9L8}9o2)O?!a=*uK3_0}~vcHp?WXN8wM=|i+{?yNKDsX3llaHIYu2}~;4994$BhOqrOCu%Yq7`5Ju-^2_;CtTpyxvQ07j!S!Ah0Hgm{rn3gzPiF9hK#iam>oV4J}>|7*=%>Aq2KfIs^qod>m>6Q2e2<+;PnSlTydv$L5zQ{?!MI4`TZnS2zZ%ooFVETLdSq-6xK9EW&AfHE2UFDWo>qoVw}V_nn+s=Cy*pr}N2^(QP{HPgjmqo;8(;t(?TXS4A-!oU}8<3pfLGY-k}<-@KN9&?rwz;1p*Q?<WAkfI}Z0!=r)&F(|vN_!_g-bwt`&7E5dIWLMmz%?cj%-t%H4zzKov+*d}%bLe5ECqMuQy2|c)gvH|y+?zErlY8N*V^Fjk?EHf@85F87ATz5#?HP_1%RN=4CPk(}8>GhM=MtIv^bR2mc;;~aNzQ~A&RU4OUmEYWa@rPqWZE8cQE-vdMr;8GTF;zIllDEI0Mr>-w#s?8EF%p%xLTyv84krUBg9koFd44oN%EuBjGWxO(Wb6Bi7_R`NsN89^LVaiyn+5yPCO<U{tq@PPr85!y;}}Vlg!BGDkmt^$qz8E_W7&zSrsXW)5|8YLf4(Eo^pB4L?+VHL0-dm^EH76=LWHZ7Es5|-SHVz+B-fF2CUsN$9<j9og?~Z_&+ijTo<lxg@niWw@-|qUGF;)fbv9i8`uDtH=ivorOQ#pJKFyI9Gr4~(gl(g?h<t*GJy~|30b0QV4yB*HanBziBZ6ZcyEB%@u&klAyoIDfdAx+^mMkK=OvjQHG6X2l31y!SsTwtE9K3oiFZK)?<qk(Hx*)iN6<|s)7op)>|cx}t$RG<cqUo~eu%Dsj1DK60TvvP_jQjc2IDt^+Vy&g3mKQmRgf1;&O$DxF;851mx^MskL^+R+*Bz%)uNmHQHp~}vCIfjGOopd-^PF=aUo&~@~V*D_Np6ke~_gj|LqQ*q(({1rry~~4nh=8Qlm+hw)a-aQ$)GcgXT$;p*PW&s_<nvAp3zDw%y~boE;P8C_Bq{qyD(<t^fn4ta5QEUb*HzVT*bL;j@ASwsNyT7zCxRAIPdhxL>7L9BLtAN0j^UWK0fu6A)$buZfIKeT`|ZxPcRU_gNMk3eHCZly=gS-l_l1p<pLet{>xe);+ov9AQfrHCN!Pppd9R^6+Av-W2GKc~+RhH2^8=?1aE^I;S5|bLYyr7bRND(w2eb!6IVSs!VAUG0yWu-Lka%f)v6!N}rTs*ZfiyMDyAKD*4#+gVj3lK1$1?Je0KjD%TH3UA4?R<lZrpNeECuv^jesy<}-rVzgUT$s;!>RF|IUfQMv?XU2#AOA{k++#`8A3q#9?<HE`s9ahoscRjFq$^GBL(qy;MI-8Apu^upv-2RNDQie`Rr%L_B8m1(Lz9Tp;7!tOf*1drU7viP4E9Dq3%WoE}msim(!^d8hWZE?6pFRH{6Cmu;<iI^L558Whvo%CuL?krybhuon5^?=EAH`F#mr+9-VWDxaOEC%L!$$X0@_1a<*AQAh!c1e1h-^ontx;9jr3C(M&z<q6GjsD;m6l}cs-n@==urJKOaG(c!V^2LzlZ-Ymbz!d$$32jROg@EDw#M>G2^jVBicY*P5eTpR5J$Rjwo^T;T29JJvJ5am0wrV5WL3uqXSwiodhhG!%30NfBRd3%+NN#dq-BAWHuLLWJ5rfXx0xxGTug&6ggV3H<N8}lb`@BH-HgW1gLeOQWI|CoKSLzA#erig48L-v{4J_Q$I4TVlL&$Su;UBOCL|{$ij;FI3R8&G&lj-kgTw@$?41VBR=;g%<kTUtQ}Cc;f53w6*9=MdJXY3EO(!CH7l?NF{2rLeU5I5S%}|T=o-Lyb67aam*gO-PAw>qh{(P4{C1+m=iE28zIcPH9otN)He`(qEsI)YX{Zz%Qfzg)37}w$Qhwn>V;Z}NjM5QO5&ZH2YVnJEAuzHE04>ocg};^1j$zeF^3jr`g9Gay{xj%185hf}`h~Qt08k753ps^=*YY~99u0~Ln1e%LD>IRAR4$q?CMN$>gaOR$B!zV42#$ro33dwn>P+Sax76e_u)_m2V{R+&_>0ZjI4A83dbWxW<69n@`D4vEnU>cn?;J%Cwja(H8k`o=HS#&23}D~qLVfZb;Lxz|Y(I=D!8#e3qXw(KPVvBo*e~r>sJv9rz2jKURL4<|tX2Nf@soMm!&G@m%KZt{Ir^A(i4PZ^9aTfF`P$57Lr{23QwG?uR99<#merk*2^t9JSjJTznf_~q@C0T!8LHMQVEw~th!t-NKSv^CA#Po+g{fM|7^I$~KDDorUmHLKTY<T2smstBF~t0%SFH{y5K{<+NWixg!)Bo(2W{y!eMl<8kE8mhBcp`q(7gYB;M(IS?4C?(>fXM1mB&}kS%$|2rpg)%Y#c_B#xXY_NL(zrF`A>0I4!sF1*jB5I3}`@<}%F67U?v3FBYr9U({i}Ce55tvr6bg2}+=(lxG#NbDCB9KrdZnNfQpic}QyX2bd^vq3kXQiaBJ3o&z7w`6U6c!miQ?I+oHBLE4KZNKwTwU@QqUwC~g*Rn9u_bIHF;Guqzm(58I~YMvIbX?@eb%AxihY8YDnkI%HOvn7#B9ZrIPldxuXq-Qrn>uUiZ)MOI-NRL&dHwO)&y87QD%pwXyCrRhp&lp@kg}!&d1vK~*i^=AcX;$0|M;8DW&%T1e1n&#~UnJuJiFp8S9lCuK6E5{r0aHNqw~ae5;zrY<8s}7cWx5Sd=w$7))Cn>_)|WZyXp<9so`#0q>J(i<^^SF}XaNI8w*6<K2{^MyM^M7j2zji@hQC19=&UCjQ!`T)GTR~BVR+%?ZvG~h`%r2`94gty7jcbZ`VkPj^HQzpifo@3MT@JAOR$4D?+<67_;CcL25^G!FS=9xPGr2yY!7LqED_CjQ^&0C@tpM!9X(ttnGZX3pw>h{0LyZ9vb@g2l-3v+Qh@nHr|`Z^)iN#fLM~>v^*A@Ok&ukhQdI{k+wI@0_t@sQZwf`8gF=*mz6Az>=I6t@Bql}Hy7Uta3k|WD0ke8w#1&0{?M?TCMN*GrpGrp;P7>oP8M{h<{T8ojOp6#KJ3svcIXJRyrSpIj33FPdC830GOsK9OSWORRXRb82YVSSH2}$0*&p9Aagb1E*Hz4+lK+n3ccqp*NLkq$QRDX}BDb^_(P=M0h!AU7bbz#f`5o0hHYJL+<F^%g#gfVlA{zTaV;<QOv)Df!N)s+jnR_<%`5TVb=&0uVEDYzbZ`ogF#$x_O4{8o{`rleuk3<)6COpS{3-%9D&^{0fF0Y;#bUg)@)w(#MZxku~z7cC+Jc)7YxwFy#9f<Z_VAVkt0i7y~PNH%4060(+NN-cuyk~wy)(%P`y-lkohBOY_A7->Tx3e=i6Y0+C8TZFt4d*))Sa)|rbCS#ON#hROBq(<7A2ADwbQ@U8=LVC_5269z-=QTXLWg>$w_Rx|j_?{Ff+Ti5N>Ce`=XdVjUq5h70TqTOdr{3$qn{Z2YwoV~YNqYk=KaxtuvFo!OkkcB7qEi05-mJRjsq{aR)!A(Qv7{vPpZD}95q*?iB7o2Z(hqYWrq>Ow!zj`Xsg|^3ODURjFfeL}{Oa&h$v8fQlAlVYVq=1i7K*`@%0aJu$y29;1PYv~{&gzITo<LxkT7HE)<41%OIXcNro5x`sAWL^z}M4Og|GBE)_AeHFK%Ja019OZ9ffWTxL3Dww~AUju0GN~d0}?$>fKIFFyvs4WBSEeO+W|wggjLLHr1|8f+PW&5(j2xPjXk_AoBar2jcHbcNC1=&P6t$GwU0vWks#xzUHtG6z5*$*Uo7#_otNAzZRm+OXRwrPRZU2Di0;b`tJ^Vof4*=UYj>j>4aGhS(>%1p6kOWtQm+~yG(ez_Qy2b>@TQNbXge#i~@ho)OOjF;SzQt!M0+vbK^F0dfph&i~Vd=MO>+m&l|0bIBJ1GD8$TZEFzmQ(v=Zcxs6b7V$gccw<J7ZK}E&aZa?>uP&isRr^HhM;;zKD47wr*Txp0P{7A|3e6m?zl*Rt2xT4eqrC|=FD4K!x>)pjGcDC}IM4gbs0IUIIQt2;t=3YJOq$wwR(l!GFz!QfDbDEg@b0b(7%79UYrGBBX0R`$|E(SJpfixXl44eD4@Q(#a$kNOg;lkj7kC0fTc0A2%{Ndp5dhIlLUOuXszcFq~QczJYtUnmdHYhJ)WP%|wg-Fr@1A3-fl*l;I3=-j*V*WBb<riskeV7pmekY!dHNq3EJiX%7;ILgCpV%51bQ><q5x`_Pp~Rh5#|)xDrZD{|&hrlggY{J=Wcf{c+?5=Vw+=>Uq&;k>{*ZDr>_Z{a`*dG=J#>5fv*T-p>|yLS*CCtoSEY}t=u=sKR@E;fLHL3PTJv_A9fOg(5Y?-%KYdu$$=4@EXYfk~cw7@2Px+7_#x~stwnse*5gXnh*QnGEJjcecwZUS5SvBDFcOR;ff>Z7p9164`+5tjpz@e<4@v$MTt?^E&Nhl!l0{$qe{ej5^Pja%q;@GY^2Qak(cc{pN)*V5EO^4BzAWXNt9W-_T_ltEeQc28~wQT?fe#5S4jwa(=A7uAS)iAFI26VJz#?x=6^u6N|B{;%C8;}Bf$@lI=An<G2mP9Ff^zS$-+fq>K%0h#|JOVFolBPh&wsQAFH!tfr!&YZcr+FC!p5^^x{0uYaRN^AeR>Lf{f(5^!^A+<39Mty?y;dSAHds&ou{b5jI`KAVWJ$Wst505I&k%%2($VYR>WmmaQIp*f^`tKsP+I1!A_J$hL<=R@?BPK`h&wArO_qkk#8_vAz@KnFBc6SXkQ#qqLD}Uxg2+$LXZw*SR(Je4?%g8}JAf&!ldyg8LSz%@=eXe8SE{eo;pBG>&#S<2Ldd9OUxv;<E=HaB*YU1!N)$%(7>-wJ5NWGX3pTo3(`twu0?YCg?1AoJQEd(cv-{s)nt&fdf4(9!Qjuzi@v3}z;y=0iSNN1^1b3WL55khPCyA`M{@6G=#VGC`ywf0kU~whNp@QH39zmAq-D(;3(!TNM>#txxNSMr`lOOm*DO&#JF+A{bIy6r(I@`iwZ>bP@v+$<%tk}2SoM<w{8sD5KUye_H-X!5QtNV>q^=<fF6)q2dy_96}B_W4ZAIjrw{**|pCr;1IfCFJ!r3DUSA6-by5FC0X$rz%J5s&D`T?RBW*hlOXLbB02mJ3%0xfBFR*b3KW<p|YAP&8g_maSo?wW5H2@*6R*3=1e$Mk)P)jBzz=v_07_kG-Ej!N9!4`W^&Ha?g{m3eN3J7(L6Vci{8YChpV`mxY!|Ii}yel_iFAK)^c>ueed4gW-5}hGFH+u-EbD(Mh~4>=NU(V7F?Lp>drq`VB{9j}zgGY6|r5Rl4@3>G4L6m}WL&7!d-2NCs79hZ;In#J1kI1;Kxm59GNpzN@8Zjg4czNXwrLnrQ*gszXZKAUPrb>qH47<R^dL8qPE(fOorkJ$VbeS9wCAOZw+B)=9>j64}Kg5cj~6I$2Pc!9-&I!`~qdfg^?|<Z>X8dU|SD4_GM~L6uVaTOUguG%#&A1a_H?U?|-gd=&K#002xz1KdghhVPa%Fp+b>fGtCWWUfS?%AvTqyD%!&eoV9NrPRqy;_UVjVx3K8y-COxx61Zorj#5MU`2reh5(5Gi2&KM;&;9`ENMQMb2k|ulZ0a)w;|d0d~^)|D5Yt3#}k$qBy5LNl2g?G;;1(&rs8rjAowHyR7y(Ewqg1>s-v~^_xG26urQI3;HZ2zHtZVCi+}U~ZCN+-nESK#4L#WY)LC^VKdm(iUWS)!S&W*%>F@9UDA}E^AEgf>j6|&<TdN;05pCs?r=WUDeXJ^X2QN|j6_%N!(oCy`9|HKren+n{qBKpTUe|dmvuihHr$DaLl14E3yq?|3{{DP))Q|poCy(&0^Pt>3$#EM12}+9y>68B?FF;Xjl>DQ42OCY%c2UGKClkZY^AO{~twH427QUR$Tqy#<50sQ<+|^JDm3Ym+!WXp>12*JV$fLPBnp2Km6i0XIZapcJi{gQ3Ax1ydQ$0<4I>`nQ_<bD+a@(jm06ZiK2ve!D+K-^zlO+TL)oo6@&Cm%LzWz^At1`0kv$yALn&onIcZYV`O=(w~zbitPUD?v$o2mcgGS`)_Ow++}ppLBN)(kYF4q2k>GPwC-7smJ|%=w?na2ZyX`{L_5#vL<rt?QDnfqcQT?&#Nu4daXjFwBKx`s;0wAThEzpK|O~fA{JzCRUbX@Ia3~V;P_PT45KirZf=7{MtG(JbYQWT5PP>r!f|)GK<i7VK(42S}^l*;U0iTcBu_=wxe%QD@R=2SvQr&=ZN~;)-=gcHg-{RIA5M2oOEX_5)O{utaRJ<DgbjZ030+x9FGa);b=UVBng{+x<_#YUv}xg%Oo2EA3$pK7a672^2SQBEgu$~Aufso?Tmn^9=UTDKEM`5h%PPEX9DeeG&)@VIM2azky~FNolTGEs5)diaAxZ<)mMg28RKm>cnNr~jHYu`>I``dl&+Jz&a=!VE?H0)M+2i&ui-@MnWK+rIi0=^5#C@gP6ZA74JU7P+A7}H1Q}{wk4WWy7Sz1?O(5L>nNr3g`#os>0slxel5$W<le^YXWIu@zGs)M|o}R~chiQb7ziv8id+<NYesI?0*$$}|7XrW)PP`S)0@{l5$=j(Oy7B`M`F624E5X>@x&lv}5>~R6WlCC8VY-BK&7ilP0~dAZD+hpKO$wGgqC-3qmkGfJo3Ngo0vC%N64mrn@uKeB9t&t63N9h<nW<J_X^P;GCd=BJRw|-ml9!gspm%S%BXt^Hvs80V$wkkj`ySf7NbB1~4f3$gp0Cm{F_gfH$ua!RF)vONotH~F*Qy!x0JTE3PO;(*@sWS1?am^TPT>2_Vg2IwtgZY(-TcMrrQe#`Xc`ZL@|)oiEUs_%>ZILXipcoSB|E3veW>gdF{_gS&BIGV2MA-wH$1(r_MwMoJPV0bED&a~%MI93FtlcA1)=sru^}iMzIbJ?GzMCvY=-9O{DA@rqF($$b-fz{ZC(IqFWP{lTvm>EQR9|qIxTgD??i#|kTfTVi9z=n@gwj3djecDI`>NWF>oVY7OG$9*lzv@G@B~ZKW8i>vSPltmNHG^wFK%|^-DYeG^~qA1TcVOVeWF_5}x|3?~hMAZQIr~uF~}zW-Q_3qPU%v>i!-q`7$0&h&f}NVXjCm#n9&4>S^V#0Q&~!%RQ_tv7#+Nv>ir&jCXe^O!Koid}<?v;0riiyC-sMd@>{<)sZFVSKP_?5!JG-O}bUH6|k-t+79nxC7gtFANa=4sGj}<QkRx|etJ@%)$uok%ar92&P%X2<BetACTeT_<x^ciK4d2X7*559dQ_hbqe4Qg-v?-6H97_>RfR4X2U!Q8`HZfaXeMbC;#8#fqr+k&qW_;WCcZWT10*mX9_Fl@be&8V_IrD=!DJnzmfA;oB>$3j<CS$Fi4LY+7_?DeMovY{hKgOl;RBkPyoN@(32cbXHm`QhA;kcCu_2-C9aqCn?OJF`7<aLw`1v>k3`+C29XBOSdCwq9Bj5-&FFrkhy;Lb&1JM5X7YQ!=#|hNUGS%e1)xapd=;pgy9?dHz+2Kn5IFd*UbZEjO+M|iME=yaEFiUya|DwXdot&N6=QJgG+;!D1z*5>%_#p%x)m;E~ra>bXBWJQ85G|PrEnZVR7}OnW6mWZ0(p5#l?Wd&7&1mo+dJkmZVL7~E&kLynNIq~>(A>w5a*kPVwx5u3r0Saw#FT<M1a}Ip1P%D+gXX7=a7%}fJof|~+ix_sN0DU(V6J&O;7N~gH(|Nq`1z{Nr)0LN<lUDxlimX!0^HIz#5IBO9_<$!P>BJSM!Mte-ln(%XbdDD((y_U6(*0zqq-#1<sHMUWHNRbdkIVb0?@TnF4bu#AqPgNZ~UBz<-g@hwXVVKvS@09w#rk|XOA8m9)W!y<?Q0Y46z&7MX%dbXq+e*?(Gi+glPfa2!8+#iMc=6L%dgN;lW-?OT#cf@+|>M9Z~iwhT5AGzuwPhv)CD=m%J5#<5+deg0l8W^RE@JtDPD8cnO+z?L?VZkb8#P3Ze7g>9j@7#bY3_u1XM71~(Q*2ex+PVjn3jYa9YL=Oa=qFdTSio-`5FLBU*lW`z_hCuF!PF##5r=VSM6<=1~Y+dFPfx$UX}Z8N}#zAS$j)yDs>e{-x2X00S-_K|j%7iD~=?aVkF9?lL9-bOeGM8nj@H;{~l!73tz2z!9aCmn!;ivP5@<oF1wumdDM9dbX4kl&0J0A$yn%IS|IuUrc}`*{9|`3)}afIDYyYUZZ71J+vV@bNH1w^;wX-B6o(Ege~fR16Pg6;w9NP07k-@F1b4DnSyL3SNwl>oJZTGZ_N~g2vB~LC9^>=mMvQGY)C`pgoXeR#L^n30)+h4Y7C{r?B-lv=a?Yaslb_Ti>_yWwI#(wYZb^y}GnENSZ~YaAFeN0XB21i6yriHy^mXP8n$iuS*wlaZ<}RLOwNYket}M@*52leDPf0cfj>iIU!3yk&WBb-Ei;jS%ULJGMB=?G==vBd0e*^_9MB(FoigU1!QC=d@}(_f&@M~3Gt`Uc$@w%)wL=}sh8dx=m>PtRf_^6oRRyGstCqQ<7LEl^<i|g4XvIH*+2nItBaRhz$jWPZvmGD=-RC2L;^%vdm(3_poK{bJJ8|9fSoH$wS^-mT5e?}`Neg6tsf@)FnrmE-1}Jqf7xzARXIDjq(LZS-zLANp!e;H590ID5?V{^7Oz3MI1eZzR`I3vraHCpbZ2s&UH9JRz&vyK$4QZlX6}VM!mJmAYl*N18$D<Va-jn^;fo31lH!HZ!jnvFNfC}JPBbf|T296yneI6Dc9pR>p{z6_3Un+%AxM_%FBWq_A|+s!=tU@OxUA}>%M$A-%rl!;er6!py*vi`m5kN1KoKz2%V5uWDV8vX>6!etZ%WPHKd|`6W76+P_vn}y;iyJ*E}=IRwE0NP`u1xdH)=gs$#7Aj8RG~wv67+?Jw2N_mF;g4v{p{0xtZ@-LQhqjUHi01_<aC%rw=4KVDHUrtmoeKkt5J2M=0r-y4NGGxGo+fpTgMKGWTC)KrKQ&wyH3qVhj@+fefat(NT+!C54o~zP4``X)>pbvx&#_q*x89%IGXYp2g_m=?P|HpbApF6U1JKW;V)*E3k`oJ|!Y1d)tGs?Xnn1A02DP&$VxiH}m?g1&lPhJC5!5d$5`k-pf;+vl5-|K*6@yj9?uM%HX$e%z^8~ymrfW%3hmNi)r$c8zIYmMbkQR0DEOpY=$0irD=_#bS*tN?+e*nI53`@?Q=u^)}j>PPRk{Y3>C})>s*C-N#u$%o08ATssYtt(BV-fn<nHyx*2JV!x^J;_3(ociwNxR%(hMTa98^#DA2w&16m5u&ue)Cxgla}8ffqn)<73((yPY@*pNEl#z*qpHXDV=iGQ^TC$YvNGsN~7p62Y0eHGc!c3?k5r+GJsdX=U=3O5~5vhbf!I;h=YY%6VM+W^-X{eF#ZW6yeycTU#Fy`H%R@)pRxawl&u>G1(9wDI&&YAw$HVqZ~HxLXI@v@?r@6<tzr+~hRT=pfvhqA%;G7;6&uQ*>{uQNL&$wUI*_&yk6B`A*__RvD+AjRm6Wf(UkMGo~S&l9}Wigf5$!nW5KJK{kVSeR2P9OA;NboipcjXz!BnBsPUZwA#!;x@&yXCGva1+q4Ko1<BE!946hL8@2nTyFxG1y%|jo&;Lrz4mTz}KY2p>=tTzGdE@^EF^exBE@K*TMIP^o_9u=-Q5<awfj`O;JSAphX>fH4fD{bu4TeQqQYMi~i3Vp3kn3mUpk0k;#TnenJK3EU>KTuMQ(&(hJs=4W4nz0&7_~AuxMAR%&Wt#Tzt-8)oDTB)9HIg-auUJ6E{7;mJjx+1yP%{8DrB%gKU>`QLi2LlAfe2>Xb7sJ)R`1<ejAPvVQvu-udr>R-U+bCgNc|4B@IXrQEb<OuJuqkSWj99C^QkSpE$OhsKLs8!H>k<eT5<lW_hX*YN<n=h=4M`Hb^J_h>mDBkd(7q%sYA?sho@uG!9=nrF!B(lf^byJ7z?L{QOAT3+U36*}}2WY~$uVJm5~mS-7KCU&4~4pbINCoEu{3PWAvvRT9mLfsCp#wjFj4YOvg6pBmtz{BJq6IlDyMoYUQO>`!p>wPQM0Lf`&JOW`!2QF$*2GSu1Syu-0Pe(lJYb+P9cn43Gfd#9bxejGn^`~7GwNWQH}kN`%biG?p?9#Saj9J73(kkk|Ozj+G43gtXg*{MpmbVkLIV8mJ4W(eHOSl`v?flPdc!5;bR6sKZg%9)6#5iLuioz6dLT=6NU1g3j*=o6#J-Wg}gt!9b5L$!paco43m&RB{B^0(Qu2u|HL<-s&wFnP#0T7v*!EdOPef6f{USv5f}28}ig&_-(X69$`cx+wY4NxnVMm^QqKr}^=gOM!OLK!l`6^F%w&QXI#KcrdqwS~6~S8o+ENNaA!DY~lPv)%4&=oiDe_e6OMmQ$=l(6!8yCJ<n0x?B3^F1VRPs^lB#=_uPUWOO#JPkwqivuEK1%#fDC8&xD;_ELWGNst^<wxcUL5dWdn>W{b;yMnaiyaTsYdfjs^-(lA-)n1o{5$cMN;EmGl<K<c4u@bEFz4W0w0tPN8XJLciV*hDo=B%UFnt_GF@1uO?<At}C`mXd%{rBs5-ff{<6NFkFee(V)9&f~oi-Fg?tg!Uj3#%~(NIagUoV*A<{Dkp!fQ)n*11YWb|nAIWKoMAJci!W)%yOb*7%$=#xj}B+Tc=+B1QaOSjGNLUI8NvRAZ8o@cB8FYU*7QiH&6i5N50C|Us59jG&vUY)nBKJq9EWm-$|pyLq^TPMk|#M^#t_5_&=ORuOwg-}ydw{<_3ZZy&L!GWV+R;6>4Rb}Gk$k@$liog9Kf}OYbyPD%RMj(yMX<1=XJ;V!vG^9MD#o|-*5~{p$Nkw_HMBm!fzAzpOdn20zQnv>kysfKgV^cg&O^{2(c-nIMO&0v%Sf+N7nWab#}rM<fO7aNxwz;=oxc{lrT)eZH!J)#Y;eY>CXC<5WfZQuN=WW+yTI;z`P3|z`}WF%#b+$R-wEqkoytIVbf(wCrknas(bOyq9jZicAc8+p=X-j*=`4DpSeEoXQ_fK2AIr3Tr|_Hl8F<Ym4no66II27rI1h}^pTVJNcr7ke3WLcejg249V?ymC!CTsA0O%m)ezdZPrZ~>8EcVQ1%ZIDRj_As7do2;!a%e7xg?OpY>23b*7i1YU7DMb_a<H9eKsLa+U;G#y#|BfSb9ovKYD}m3BX=K$!QOQisy1EwUl)dlhETx=nEU`nF5?4IXjp<X5^E<bWF8w3P*Viq!*jWaG?rurLhfRukN5|eJs)_YB8P2jzy_QmY{#__Mo#Zue&UrvQEHeaHKi0v<2%K*bW{6>c;7Mbk4B>+w9z2gm=E+FIYHS<jl5cp}ygJcuVYT>ib88+l<_hR_abEzi=<b*y=Y?qlzWH@yhM}5BmW2Cv`r|PnakXM1VNOR7VxvV8sP}YX>r$?4e&kkR>?A64~T;!9l?_UXyCYFUki>e~)THDIJlHw9+MOJZK{<kiAiWyN?j);m^t$8DlL0iQb)1o9c%s6A{22g!R_5wQoI9z-*%}UC_ZspzVm5NYP^S38NU4Af<zFF~p5f#F8s(vVxa^Dl&|pe_Sz)pYCx2Vgu1yhIkf_VYOC7E_x*RDMZURc|Z<&7LvN4S%G|<By45QQc|}0fsQIr*jk~Wye%{XbRd*jYyxbT@qGwVMC2zI=l*y#-9yPU;&E&Eb%W0o_7r6Sz?tCL_d#TbBHVpc_CNK-G^hTu7UbL$pl_tgXMBzjbLIBFminxPKEy<9+>yxWNG@dM0)<J{RWIGVpFKn`tR(>{v3QD;2-?wXA@W*@a0+#p7W)T_f>Tc)=Rk2Ln=d`U#qC!-FzJg1_WFVkQR0jVhNGj#M}68Ya6`HnU>``I&*=x+5oa<=Qlqu!UtVN|^bnI`EY1~@`f}0lPjk7%d#Be{o%jVI=oOlSA(O@WMLc$WjN?9#Fj3SO-hWY{F%Q3x7#_q9L=tS3o`9vxXp+o-hV;g>3W{|e$^s0c=X6Glr##BBJantp+`d<x{BQ`4*+w?(`F$*M++6uXR?mDlXl&*#bru?Pev1Q#g+C%s7Bv|TMtPt3h^^ML|Cy8~te49V^IUZcs*q9QPN;8{ZA7w`&xafOgf7B9vY_yv;X^bFkI6<5&0JM&*;>?FPHgIuUMxN%-E{y0?hQOc06OCcc!cnTQKaGw>>mT$4Fh{PU;3^ZrI|rHC&i7$w+%H~@rfZC(-E6|Jernx{^3Gd4j_QIbervK1S%DG1J-d2h+dZ2Q#WRFy4?7gH$Qw&iH?|rILS5io-e0=LrQ&-rp=Mh$-`A9Cic+eZ<eEa@|R`~Mdv;&p-7Y<8%=IpQ~}YY>e9H~SBwo4pHm2F-xu~m#>mII8AGz-XORCbzrJtl<lWy&{%@dA`YIOm*4-#!mX>VIa_B|38fhzpqWsS5oK)j)B9P42W`2hob+-XcV1UoX>@U<7%HRY5Ig08CmmgFHAkP<-h2wr51LUFO(tlo5cW!;%x5K5~Kw!_%AQr)B%&p|0#ho~|1<!87%?I@?lYc&l=BJ7I&q4<Fn8*dR=!v)q=^a$KzPr^j`$k8EUd&tuL>|^6Kz(mc*k5-Y)3tt(P%d*KsRL+d+&}_31y0zDqPJNq_(CD(*+A{)WBN(Y3_hIi<Tm73wS$(xygdMrj6BP1d#xUuWZlWan953K=AGnq9M*nODLo?=4FVzN?*Ua@cH9@eiKPsYRna?!f?_c^ciyG622kec=A{7_oRPA}*(jTIiICpTqLJxgbwLj8?+8Kr>nIm7J2Ig-AUN_JZ42&G8#>%2o%DCgB&y3RC&+F)=D-z|iS>bbsGBE0gm63`&`GIEmAeinrdkv8A+maSZlKFtUKh};Wz$KvPOO_>y2zvlQH32hr`RB1nP&@{tY~7bmu1CiJWhN*&`k7~d3U%$=ccCWxsRvijY}}MPW&t|L>gk#xtjryUp&v^z%EaEzcFvtraK*NcDU&MI)59Bng^LZgs^yk|D_PS?}S#|{wqL2JMDv`z^KuF2|kKA;K&3pP(Ww^!3=F7(gO$IQIa`ThP_J~u%10PgMp;@xpNZ4sZ;(TgnNN1Hh;&)Yvz@Nu+9!SnCeM6`4!OiUx7{B*%o%P{it!o`+9E)HT$;zD<EDQ0Frje!zvks{AH4Zk4y5Pw@>n*p5o7&*I3QJfq|s_WQLoBa33itB+oNf7NmP&<iJAj=OOu^(HFmuMWrkr6H;TgM8iW42E>S$g<(z&$y=o;aWfMe)OI=LM*#dyy3pufU<4{VhTbWc9;#)?J!vWlXM$MtTKc!DTrmom;U1Xl>z{;)3gJWGp{(oR)Q=cq<HqjMGlk1Rf!W!HNCgRv`$jdoZ-k2HfXz;3j5g3c-#nsN0G<9}0Jd0pZO;poIG4HJjFaa;o*a#K=%T|@g%Kg<=M_5%_*SUe_kWF&_5S#<-Oc5D?QanPiI`*Tp7}h1m9lt_C{Xz&W<WTkB`Vm9%a26J8ok3jasWWzFAX#cQ30y9R16z5SB0BaiZImq2$nC3D?$hR{xOf`5`E7gTkl~3Y>ihkCDZEbS3p$7P#{OtGoqw?itMbIVaH!B6Fh}BbVTlsut6AzG$*<&XAi-cW2!LG!+?+|s$0FCyiiRcJta2Wc{ZEHvn)~H6T_6Oelkw#<GdS2dX60YEf-AZT3wE|k_$vXXY?>6&P#u+N+`l}0%v<RST3R8KYu>X<!rU85)95C1yLc*EN3))b;ylse_VRhn~x~{s8FbIGW}ll;L3lb*kUkT+gdsM>O`g=AU*b}g9JFe(BN`ZmvHtloEKKf-{;&!1pZ@|lEGl^HP8^VOqOw!5u9#)`;nqs`$L-kn?($wEBgN8W`GBeKs2jaAV4&loHOw#9|^d3go@BjV)~oWgX9i!kKVh2>SebxDaLDi8W4i-sGbNmT3kmDCz}yMc8uMz1WRuXW9OS4tQ(G6J*0wjl3nNJB3<tmq+CfUqPx4X?pCGqe4SDTrA*c=8D2WBqaje%r7Ej4Bfz%_ma_3vxfDlJ)=6=7XABhU#vN|$2u%as)Ud=XBj3W!=Joh*ZI8)c-%FOIJWz41x&<a899!|CwH{2+4cnuUmtZ+{2=?g%<AU4sjl&o?R>u|m&;N$q1lKx&yCS7sh0ew!1L(_dmm(!{|70H!;u>Wfj%baZ3^VAGN<{A8I8hjoQ0TE4FLO{*SRZZ~k|m0v%L(1_A0<mJNyEZ4DR-2&Eo2?N7NoMEj>PBGq=$oj?E?Zy4$=Q!NiiOZUdiG2v2(qR6i{Ah-sHX?NGaS`4%k@rGOPEBRImV3u=t5v8aDDNQsdTQu-^3~UwL6k^yfuys)%%M$Sz_d5KRqpVfrGb$<S<<5aMHFA)l4%KouIX9I9{Z^rj0UK@QE#6Q#$salJND%^=;EmKea;N2R#T640Jd88zVWZ4g1pug7YoGqV|lO;%moXHsgFDwn7$PRx>FklyK?7kkHnk>(zDQQv7z&4URcn4Gu<x3I`zQZN?w)uUL<Jnqn$viX9$+6pwtk&FP%W%k>m#$jQQTqB$pqQkd?!kA_%S+zfYnpON>xBS#YF`L1+`tu%<>?x(3f%=<BZT8Uu^4SV-AzXii4H{gWA1#NOl7&`H#|e!uo$4m76~y_%U{^3Ap+7L|4<a^1D4bIOl4!O~F{89aL>Q;kC``eyUQpgjs#VD|V47i~JoeK67T%w2{zQb+w%__ps_Iz#&5-I~4#i<t_V(UiJb<2Q!(bH1ygN{x4`H8fpL^zW?$Y^>6}ExxTNB$v#`e*NcB|kCa$zF-EDpR;ht3hCfG?nMLPQiJ7d$^o_XcM%vC`}<W5(bu&JdFpwdr9iC%FjsrXQ9DUYjFlG7qt(SB%ABF;p&*D|`=)D=MsG&{?PAgx^>i6dPK{<<i9w#cB95y6?f6iXCAUIDqjAwmy1*>L~Y5?_C!9`RmT*_~c&dvR=qmE$*r^_@Csn*6@^P;}tH9F;(GQqoDT$QWI?!{x=I*JWzDK+dPm52`@6yXO<GJC@DI-Z-EbE3BZ;tAn#5T2d!HQ0h9z-PC%cN$=~-<NIPxSLya;WM~A2eEkHnr3C64sf6M80SF^JIZMAo^84n<D3~-#uvv1e^tC)^-UG_BqWNcKb`muQ|7nb9p97`^-kTFgVH@uSIqsAuXp*05W9(e2v6G;!`fx(Asy<POEYkhl=RQ~QH7tGKZ$tctM;Y|<*Sx%lVr*(i+z^}EHE1|E63ta~4A1=oQH>iJhxtuc^aIRsJg0^&I;QW^c$vw4&4Jj`r&&0Vc0^>>wbAWgur38yU0!C*(5kDw_P%x7bC9epP{VYv_D$tmKA%+b^5>eCR!jo2i?$10Ls0kvfp#;<hDWQLpWA?($@u$J9(FwhX{^GCtFYA!FFv^9eH_-w}R05={@hN+EYbsBCoNH;q82}l_NT=u*S{BX$5-9(Vek%qHN(o>FvKclig}l>HaOWiJ<P-Ezn1Mu5pc}DOA3=A?7zn3lYkwlRSiSU_J{Wb<YEg(n0|bTZLB@rSNJy6C(2@`P6z~F|VsEX`5tx1zK)VNv8w-jQ4hyNdOhq{6<;NeUM#UODHq9fx6jaabz-?y)9gC3$o7Mu?izKi`_ScXGtGZrRIoJ@ELQ*Pp;M9{5Je!tHqD7Bc>9Z8dx^pQdHRRUdGAqL3f4@|+g3jAjBj-Ss(HmGB@Un$WcLMB-R*zu=gE8Laf5ii)sZPqRkwDhF7>2IW0!GS*<h&TxA$B@hvpL<>$9tuKA1!)giU|hG`vzzUMmz!fIL_#R>z@Jx9?b@uuLU0ZmV?`wUDEdNnCap4Y}yDgH?tgiXQD%0n{=xVJpnWV9>m%Tq+$)hX-^S%>=?};St_jCJt|zX!-OVjre*f|%<O5sL&IZ+ejv_3e%DPU5O2d+_}sIXGD;`XBO{U4+GcsYC~RnzuRIiY(jRLmfrZP(2zC?sQ=Zj`!ODEA0c@E^VQF;TkS3X<q@i#)dwV&Ab2LAIpt7iMfli`eii~oxV?$Ez8N{Onz>Pvli>ni3Av2r?hNZ+zKq=Inf%d4Bp`U&NK<PoEa$c^7$d2>V0SCDl4ErRX*+MyWc2b_%W11$)05=8?Y6_q-eQ|pD0TK5JsiLg#k1r7JwSq5H$>_V8f7545SHlX%4skAWZMkN536+YWp7`)3;Yn5MM@Q5u*hw=s<+-O5=rM!oLvq3SUtM$V+%7%>(0&gnl7;bt$jfOeECllU1$_w2<?Gy9)|I%Ffd}vOtw%lQi(}FSD`0E3gQ|dO2WpeWhvpXc_qa!Jyyg&{Bp!9jYpBsIKga5P-pd9S*NH|Dh1~12uM^1v^4)oO`HNcd!>k`x8EJ4wr4YSi!{_PgD=LXRFN=e&1<pW$)A1Qdq;IbT00FD%;Ul9xtur87HRQGde!n2`qG=C!F1Is8rjSi|3gd%51LXZ||9`S#Cn&a8lr(Lp=w_(W)YdPaZKX-SurCd%8>BJj!7qh)Iu-#kIs)SfR@s{}J{OZMs9Y0l(^L-U1*(CBvxJhc&Qm{WKm=dVGTN|k=i<77+d=|v?o`2=Y4Mw$Sf-@pY9yaEA~UnZI4Er>`)D%AH;JhfFO?uzZlDViZEo4I$B+}iL)8Ba9ocJ~B62j13RW*<L@*~GK(@Ab<3iX5x)grvsgm=)@4UY1qyB~yNw7}3lmtD=8Fgcq3j{j<gRL+j1bz7Ir;R1rnZdQ7zB1fi$mcjPK+G3l%%^jVx=4!o7BEXoOO^6$gaeOI8`7tN0|!YLu3>-!mtSr;S_MavPk8nF@1G4Q;MofH!7>&fp~j=tgBt4*6I4M}G|g(!wi$^O=-bl$>Ocz2{Mf??gq6~TrSl=F!ut->Q2+3e35bue;n3=FI5yY=r}v(7qL*;H4?lEpyt1oiIo)xykWi0#y%5blr+)2vWhdSYp@#ZGY*QR4K76n+t)Tv%gF-;r$v9V4Pr|hj_dt~qe|xempZaKyg^t0`TU1dA8HXNVQ6B$Yw}W2pVU$BkkT0Gbc6Ky<pCLc~63QVZvV4@r^8nmT|LntFRxYL}V;xIas!v(8Tl^b$md(>y>>)XNqCn*>9Z+SarZ;)?Rzb<=1NVHe+sg#2yNCPFX9$@h--yyvONl8)A8|e>ChM?%CxZ*al^bz6^<gQe<6Xek6g!%RD|%NQZBY#sE4r{ps5(?pJLLtkVr99yQh1esn76W6qoCB>qa*8^&O%vt^dB$!tFu`0K&t8RRXI{IoAUFd7&S3qx(E`VT0%l%eU=J&--BD*JX`u~3p3chpY6F8)e>Ut)f_CXrRs#k--*Ghfagr1kKhJhdZX{;kE!DQrM|yCOGN4rd?87{E4gpUHh0xoZV1G(D$@>1y43#OmEZ9dGV3g|hs!Nuq4jAFwWxmN!u0{aB<d+TU~ncjUB?oUMnwu<I|R$5s_LCCI2`O74$ho6&-4Lj$KCKQPa8#|a~<EBi*5VnvKyx*Q4aMeP~e6|DXB8Z<}RbTb$|Mz*GK6rQ)Y&hyemKY&ckdM`1CnDD=G6jw9gR(MymJNXr8nMU&i_K9A%X!KF)1Vh)IM;I3e}*B>537M?b6Z?zrAyb1V03)>4Bf==uYY=XcqiZCJG2!JKhy;UvN79GT~$bnk7eKyUMcriwMe_}tqSpP3IXFu39g!2O}D&<*?}7C6A0AastS>+z<OdXCOCF-i=(!@LFo#f4#Q=O;{Kw&r4z@nr!%fH~16{Ec_IVA0C6ch%Ss4XB~RtnMM~mAj`mMWQJ)X;E4vkEAnm*B4gD+hR<Q@Vj67*>P+{n*GO*T*C#cD@t+%f&fxnL`w#fz3#LAZ;8a=3&#0c=FGehyd}~i4)ZMNqfr=sCW-6vJ5RW9Ju&K-@n=p}9Cd1Li`+z9IsL*0ni#Ymo|bvX@)}n{y03`|sFfAnw~*!@wBcLVne*UkF(5yk%=Sp4iWN4})%k5a5KYV;LrV?O`c6dpNDw8whN}9UarNj#@S;Tp$0fq-vDwmF;VCU@-7?3Jj|(%X(WVvHVwV_1yCM)agPy+|nS7z-1l}t_&w%ChE5M_Y2&Kq(JMEdruu+i*|Hs05NR6-v<RL@fE;m{rS1hVA1gmW+cy3XJW}H-#IMIZfIFNJ|1M)e4)IpQ0WOJ$D!Nu#ZTml%kf{2-0#p;gF1PE!X?JgHJ`H>W;Gg`Rp_Iud*GRcnSxh_hzv1>kYN{garU>eZRbh>(|9%4X^ekAhCGItbdOwOvJ+xP}Rf*88oy|)j>C?i-$W7AQyrpH+ZMa0rYg4L<36aNx81bCQ!gB1Q8^rgY%19;&PI3C}DPBJ6iWH%THG4n(%?mLUta!Tf#<8i}Xjfe2cpx1Yed1RYh_@cLlQ~U!MZ>XFAFwM7jUV6uCUqWJZkRQ;JN|h7D(>VKzp+0mrU*8}C{917sF>nP>fDBb5-v5{tYblVep_`^EHY$QRhG?3&q{UR(c1-BdN>Rk#?J7knc>lx;=!os?t<A-_4vXpE5*Xuuk2;M*a`MUQ7OGPx=BjTTYn8!HMM)=Z?lgIm9Pil}^GE&6o4FSU9KQ0lco71-4r&V~7@3*L5Ms%Z&qpI!uP&ax+wh3qtmIh<GtG$Qs#JFfpiz51WPOF>XrIB#^&T6ImtcK}gin!I)dDLXLcD3zuO~4@5#RtPlw#@cpwn_&r^*q7PY1zho_x*?PdpISTU%-EKVRHJqxMeL7GUdY50gw+e_E=2{KDBC{lnMXv{&#dO~B}2?N9*Pg&q(;5zrguZSU}Q8evbtk15qOB6w%>FVQ3dJ+v2EA_1AprEo|~9=BT`qfq`qI)^U{8NeSxuHX>&eeOVJ5~O%Ah_9YlMt0NQRgzF-A!R)RQeDE?R=bD{mADINzK%Z6BkuP}Cb8Dju@IfMhFMaR!SgA^>&!A`q2H$NlP04LFJYBdMSan+m^y#({gAo&W!EShK}b+WDO~s{&SC=VLvF=^F?RXUH}Ye_?m4fCCivnu|LEePZR1shI#%OQlv~in$q8txX-_2~3{;8*WHMwJiWB@$YNJ>m0A&rCB0e@ObnQ;Am25wP&}9L}alHb(l>o*)vo-*elLNDU*P#Ga9h6c!lHJbGU|sjXhZz<#Rq)y#^B=AF!FPF*6%i3-CA1CALz_$g*ZtuIk^qwcy#VXYdFrfjdgA3DHeOY1Y?GR&Kp6OZPzFFgD2PsS_ZPo)<GjPg+`eYj*6#L^`5JRwcRW8&%*_36+FFsl^YYzi``+SlHoF`hSa1$#5PU>NI3m8hnTWXO>;H}D@2;4*tGkM<Iq|Rct7kW+`>Oq~-T8_vxzm@mu`|t{9$WF@!ogCBI2L9z*{o%HH$^eQ4ju#;S)=MgDJg0l&~z3o&=8RDn9knUT5IahEqk+3d9%IVd4DVS?JtLO8l*#gLM9-x>s`y%?R}piZtmlGu46|G#zXZ^_HF%a+vz6fZ?E&|w|3pUaZ|7HYI-?XJtQI>A(Rr;&AnDfh7DWm_HTRs*!u6z->Q$#_}ek>Yddo)`{rl5W|JviG}HTAZDuXk;&rjRWUv5oJk6w388ap^mbH>p;xZ=7O1W4{<(ZJJZ~&ljUDk+g`?UZ8tE^!rDrY|>_P|#|TIwECD$k{b2ofbgolbUiHUydykZ726(aQ@D%dj!0iTNgTnH7?*>*CE?xEBmk>LilzBsPh1r9@O=!dREIcq|qb%!Pxsa)(q_U>7`Arjigy+8BvgBLv(4fi8edKmalo0)Q-##d5%4LX{K^Q`rn&PZhFYxir&ST9u&&T$kw*D|(OH+U9cO)1}bA-^-kbnaI1@5k{L0k@qvtz5OTRBkraz)fiPaSQvde1wbl~Re4M*D;bPg7AE+FY(63q2^0HBZ7gMBCt7JtA5<d9%*-^MD5yMGOA}pJOD3~BCF_Yk?Pa!*LJ{JWC1z%3N)6W3*;{N%gT>o2u3HkbOv{%ShEb_txL{X#81OOj`HXN#LN+K3P#RP!MzCYHxz*))p?s{%)B%E#0)_s(V@pCqGa{0dBq_88&62KkR-F#6&apG58)KscaEZa0Ool%x^#jBo@u-x<5}~Z4k&TXBqFs(}4yNkD_udtqJ1`9?dNAoWDG5Avxdi14CEn9w&Hy`mf23NJQP8C`mL{7JC(9bkMJ@a@bO}dxLxCOS!coD$1$d17pAY9+%O@Xax<H2Dk3h+28Z({%YEJS^VsLmI5G12-Wp0F!AQSNBd5}gm62@&Zqu&6e=T2TRgM+#SBm}PoazC<?fv4;_9$Y~I%T<()rxb>|JEn=q>D78!nog0IZDY>1=LZAl(}Ut7#9~1Xnj?IhmwprB(68g;hqX27S-?NHbe>Rr2){HO<?!8aCeCjBBQIgE0Ws+x)tnM8H$46lpac{`*o;3}#1?ciy5Wz}B@6B0HZ9w?#ub=_s3qGrmG0`(i1AFr-Lkq-?~HMl8awp63a(&lTQ<_Pn-Kwsm534~;7tLymdi|w94IY5TrWb$@yakei$sF)-^o8G2?P$%$(V&gJhq6!R9U_Z)+O#8*+(08`}y5^sRzzZ+GO^pDJ5^{zJs39<kYPxV~O4<6?hrDy<G4BI1qOnpc+axz8*}ket#;NR7gnM4PpeVYiv;p{bCnRs9&4%iY$~O68jFQQDbFPQa<CUKvSokyn}T@PDQO7i^JZK^6&GFLZ*wl<x?LZ6OBuDtg7Kc`{E5ihzgjg9k@zgukGOzKHEH02zsPec~y<`|H1;LMYxUAz!d5U?XVz$maO6=3$N=g2`w^)f*)jQ&>D!bK&SLkbIOd#&Ytox=;3v(>t<AQZwW2&a)l-PCgvF8vP@g@6Rvd|1aNR^4MW?H!VCZk;a+jdI;GZteIrQIT)gSGl1Q1L>c)L0;(KG*9tX(%;$4gMdtxXe6cfQvd+-7Ak&g8SgeK&;)be=~X8hr%%#Mzh#_@s69u;asgfu#f6gg{HM?es<wF&DFjw5N$^Ieapcdpi}o&!_JRVo&LmrGxsc72d-YdU{MnH(U|n6jC$MhB=tGi)ycJ+8fsvimV3O7K@abI)K9pezOYina7;p5!rfxe1*dhO*VE2INGAF@0C%U@^Ssp1_3J+hf0)YO)e!$uct~F?4lw79?IP<h6pjX=BhQgx{l}M_*ha1=chz6?kBQyx1Yj@QT<dq^nQoaj3!M3CN$X7d|>asU!oeCo&u-h<GP79DR@dIt(X|hXK0{y&B%#>}ToNi+R6^LxDSYcj^XkzX06XZey;vEdFmt)E})EvwbB7I#Y63P|yw9h9obntTCoZVpZti=WF=6NX8bu`JTqjGSL_Wc|>8P*`ogR?b3hUW9~NS4fk--2X!8kP0=NPW;XPAu1(+3MPvJTldG>FN+g_~vKJqllV)x_?qdu}0ryQb@t5ZqOJ8Qx6ZY0OpOwT9JVKcnjSY}^+|L;5*Ln#b+M}kQ#+4E+GcO_8-RU=Fd60qi1LRIX$46wO@%$m5LxBeJAIl`MITS0c8lE|qcxWm|x0oL4rO3jPrA$G<KPHWW5Agx+sh|Ym(5vsgHIu7H3b)Y6Z*S>?0%AS9f;d}=)RaPiu*^c!^lw=n_5JK|M0D7ptX2-%RE;oC(XAubJ(>S9RSpVldPG#zLw5+0sL4HMyu!T&tEE=NU;V^b>OGExiGL%Rd$^NS74hgxmcJl_a^K1`$l<I3+9%xX3=D|~JQb#1Y7kzVtr)XH-qeoKNPG~6&rotX<m8e;d`G)e0u-u3cmjelTMBU?E`|O9%$}w1nZkC>ZzChc*1E3&cZ(elq7$+M)^q}lbv{IOd6&YBsY(1hQBhyRys6sZbt775uxugOwH*HaPfYe0qh`UEzzle;m=OrjUoXnN>V__>P$dWI#@5Ai%}5w<Uxst&zz|G@fgp4fs#c2GwO|vI!NBjP>21?h0oQ0aCeD-#h!dbw#D-F_dWEXUs^b^p&K$vsNit1ZE!r<=OcP?1Y@baa;7+|dyihaBNvSp@1fjDiHicumEYx@m$<b(OSGXbeU3I`WlKLzCiuwjxv&+mPZK5ht9He0755KwW5-y6bD>`%+kPM#x`uVJ!O^r8b5bg>wTmb?3rG(TxWL=WWCzJyx6hD2T;|8{edO*s6dhJMl@<lGqaSa{t$(XFN;~l4~GPOfDB^gN(Ay5=g_=`;gt+BDEGBaZ8k5+ODjoo__NJ&oTTV|jhSM8F4YKY}fOd|g|H|^#!XDYfB%Nl@ww9a@5pxC!#HRxgN^cdKN)0dvpHI8h!d*bJN`xcUl_g~`b3q@b9_G-&&xYK<e1_OSu6qCx1aEAk`VVc1Y7=?hAR;Yt&2JfM>jfs3OPQG{0h)IlpZXs(*9I>OndeA4z*O?)U1k6PN-iHM%5JAs}f9)=ByU=|EZoC8^0iEzWXf|GxIu*diN-i*x^E7NGxh3tsM1)sgTF(9jj?BRVGiH<-S&U-R%NgRPycha_M8!`cfV2S^R6igrCsF=a-kQHkWI_G{1NsB<r1c?5`-I}%1d{B6ng`USp?@|`ID7qCu-JC~SSB4;axM9l1Z25Z86YxY6$3JfgwJo2b8CUQpbzO#>Pka*H1bZO;&WR`WuW{J)7s6vw9`fOmfN97D#=lK!T**5Rs9Q*g{DHctu<CC+!(T8<Ox?l6CIslzolF9bM2~xEO@yF@p*;x7Z}V|8-_-(p^%D1{EwQ7m})TfEyLgfielG5Z;?`CxPLE+pN2Fa!A{VnqBKH?1#qfM8ZPV}S!#|6!~{d=zV4eS@l>(LQ!;5%C__lzL=T<kBLP%_r)A#n{9))^(ajJ@I=zLWLU37tE(zmmH6GICgqcC2BBYkkUb8@@q4b0}s#wBn;hS0v)%qcvzNl_BkvMFb-5R@X;Cq8V;A5{@9z$E$8{=-AV;375Z4twKo|OGU{{o#e6SRLVOdY$K)5suTnUC~{I$o=7+;7JQF@EU&dST#TzSw_9jqmY82eOtbey7CebS~7K0#i1?e(Cq@(F)q7n4m{3MH~Vw-D)IWM&3pv@viN<`>@MkrC#MkZT@-y6NSk5F1#_ORs`eD^D7HH0vL+p9A7XS^cXnE&a0m8LSDZ9<>A`VLIeXr5A8RZcz~@?LB-20Hq}U!7Cvcuhbv0UKWj*`$0Alrm<0;+Wb)n%Upf|O@`dH7vLAm4zS&Sm_k~2+MmNN&ah+<;)iOfHv}sLVWV#fm6(5+8K|WbyQMXT~4Yy#X&Hoy4gM~!DTHC0m0y3sevE_*V_IhgC@wcYk^2(+i{*i*P(EdyX%lullN!73_xy=@0ID1z~P<!*0vo`)j#=sfUniltAh=aI%`H;AY_eaTg<Y{Q<0p9F%RlmU<YGP|K&P)cwqPw4Pqh~i8EX6y6_Fbv|N^OB2knYmkN~%7k*I!TfC=yAm0U-q40HoEa{1`&HYuEEYhd=ZI<%OdGyTCL~dh+PpmP<4p7U9UwS~{=JYmhJG_N-<+xOT9zt7ltGWCegQq>=dib0SGB;Q1K5*L@Xriz#yvAwm)RGh@JtLL04(?R-?c-zXG<v1+S3ogglNOg{mmW<FJ+NJr}d-9wtRjTqkPoRRdEgle{i5;vNYI&`=66X>eT4?V3sfgfBBvZb2-jZqI>Tzrl%_5Pow%INJNt(HmWuuepkQ7Wf{m(qRIo&6ed9D1NoYnSUpqHFz2qBol^Pt*K3RXA#C`%{z<((IGQqv?>1mhK-pm|Uu4u;|NG&m-!l?LIfS_?jT3@vM=dti%sBx_{$Q<WYfjewRL?gInCTXQhdq;;y4}Ac+wiik6Ao5N#df^<3gKq3qBy56FD48yT4nOxNpJ>0>BBj9E`ucyW%*zVr!kxd$M9C&PDIcR!ifb3$rA4$X;-g^u~A1!{l=oBOuspV-$7dgkn&D^T?edgCS!@kR$i)w}X)pAYeMkOaiO%iz^#b|+J%-wbS30+p=lJVH2+WhD9Te$3u|WaspF%$01`EIEw3Pfvc~VgN12uGFX7uI&@aiuV|?-n{;cn?A~5CzdwwBWK|{Imu=SvBG-qiaM2gUeHx04=q;<bcv*-{3vso&QU=+xF}?{5L>1au^}x1aGo(sr598OW8bz2<J7sOo7ngF<WuqFT`wc$2M#5-QK^%qS%1xf^VrCO^RA^43m&_RVg`YflQW{EgEdTsS}I71h1gYc-Qnk8o45gulw84bvsRjM?<qGd>vgI@!34b!8HEPkWY#K_NwX&}G2<L>zJ8|iAkzf;j?D_%qPRSw%p}|_FKhDjink`eh#GpsKBz$Hhl2O60-8zR83!e#<dR{p@?;KJ{GCEf_Ye%%HM#gZs;_Q^mny^tn}E0{>xoKZ7aM5R!t2MEt>yW{(d|!1XHv?@oWj!}53%`h@hf<_-^mhG);FC_3n<G^P69p5`L@1Ob#@-P;Gyae<TE&o?S4rquOA#iTq~!PKm8;vOIGiPcWu*p2cvu3!mEO3z*Ad>^1EVr_)d?pSuBbd_A=WHZ2TXz8xR?UYgm-*Y*yD3Jy{=M90gvtwtrgkKK{8rK!fpocW40{p5_N~gkP+$*aQ}{-!&(!PK3aM+qWv{3C~ZjR2<5eJ*dj5KL}?kaA>j|6mE6OYmX`2%60m{lenC>zPlm7aKwwf==N@K^s~luv9Ht*>BRVJnv5C;f6KS+vt<fM$K(oM$Px6ND@n6xNa%2?MU*LH=`^FX`u7CnsaA&wTd%^d$KVRaN5)Tzc$((`3F*r~>hEuisf6Vol$@d98>XvQp2U&|;isYEh6ZfgD*MUO3Fky(q<)9ST*r_obs6*-h|z}193)#~hO1wJk7X6t`X@!he0ljO7oIh)`Kx7@;nnPEA_$EVjaXCvq??As#)!`ym1xm$7U;wz=y0Uf+1lh9fqSmGAJfJNH`g}<TOBnwVS5J;B6zQt_@_G0)Ycens+Tj&#p`6Iq0~jF+wm<Nr4|*8`G59KuIi{@g6zoO&ozZG2j2*FD#B}}iRFBIw@VCd^I3jP^NupeB`bjqLq(6B5XfpD%dycVeP<JPp2)G#)6c*VfZe`;bnyvP>y0rfvWD0<Fk7-aevFC^`i~X5lg+I~{Sg5_K?AlP>W)Cs4!!Id^I<dd=|$eR_^)(s@4lT}ht7hsV%asi^3ayr@FfIKKr9qJpOO`d$sh{+6;>IX31#K8R1r`WL-Wx%Ag6?nxXDX0^}|tZ771YcxfR?wCWbbIxvX-8;hOvot3UQ}_~fKYHdArZZ*-)Y^J$`3&C*eJ&H#lkrodL8jZVqJ+G^EJ0W9(ZDj%^lNYHL*)CMR?51T6s>(+(}ed?eNzn!JZ9@a%g|FiZTIM{b@lc`!D)O`a|H?r1DVIa<64lA;I)6U56ornmzN0NFNrFZcF1Th03155*w5RK}<0;oP0_ApJBX}-$hPVYhlZM4?c4NmJkakN$`d~ea8osyR9?vZ1E)Bcul86hRHER%{bAlL&0e<Gxem=*LZtmI0rgrng=0zTLT0Te}XfTBX+E@U`lOk6QjIvp7bMTA*A&;$q&D2vP^fr6L^jv!}~yqK#jNG9NBu`H~s(q~~w#>-&H7_V}Y1?=6a+smlSBMrtLZj-HBb6NSUD?UpTA)S7$@mjc~PeD?O8G#{#gmo{6gMIFOQ+2&M=f|bEpvZ6zCx#34N$BJF>U1~FLh5_53=Mvr+Yv=k$U_<$laY;7HvI@kvdTwMK~C7uMd%Q|e*PqkkZ3ZQyK%ohh;=QGjVYgp#2yj_fQ`k1<yu;EI2UezzwYLyuRaP3vJ8gEBROxi{Ly&C8Z4+uMR10(L`X&yMNt%$AwmU3eOwI|+_^AyIvEo0@!d(l{avDRBqk)1($SdIj&O>p0iRJ)H4$}6YK)Mxy+XtL<A~@0kIyMkGswVxOfmhbcY9zGeM(f@0g<L7e?m?PBF?W8c0wuTGev+1NK{Z4J_MWzaC|^k9{>ZWY&aSd2t@#ai^Wn18AJx&;`^s3Ak)#Y4>jn222_g2a=VS^#g@*Yk?}aq3Ek&^paK(IHnRX2iiZpqC<uUo7WhE@k8Ht$f~-)`02UN1rcS0K>+}sWV8F(wGAWc6W2rUr2Qt7w;glV+a3Oa5uk{n)nQ$g`+Y*p8OZ#el@B>UmaEvG_0|PRcFxZTsdz=;ajI^nZ)8V(*pAmkwuu2HKqn&nkls>1F9lugZrL?lrZ#dg}Z8~MYZI>V2<FwJG&sZUq{&ULt8yL0jvfJ8fCH$w+ZEfgZt)+277$KbAw%?ulgiv~PYFat#gx|3#ZRisA?2pxL`}?F_nS$2);YT~AzpYZfwDTW!2P-er$DKeiVS&Px-ND{y_WX}@XekwK{2RK2-S#ci5Op}T)1}jw(W{*GTe_9s|Iy`pth8Fn)7t)yn1!&`>9lQ}F~;`xiw0XbWjm!l>-^~(7+0UurQ4>qEsZT9ZRu}4wxn2X``*$$^kFp2NhBkVe=v#jFus+~E+vveLOR){<z!Pjdw*1Rl5RPzMwRDcQ6frI>S5U}IW~!&XiK9Un}yS0g>PTQ45N2H4o!lL*E)8CF*ckpzS{lb!+2Gv{LxA%Jz5xFCau)`c|VV}4Lw#ChY#2`v!@8>tFFuLQDLn3<LrsTWt{z2{1)qsaZ)_3nM1?!-efeHWI%UdX)cXsnw84*GA}c7)1^-Y|J8grnrt31AyFBdW=Ew-BqWl~=<rR=VgzNI9U*I+UfJtwo)%k9ma|1lsdY)iAYU_`WQ&lS+s0G{#iQm1AM}-uR!uMEvwSz|`cnnfipHekRh~@-&PN6ROGoC|HK?I2C5)}LgN_bL@Y;Bdjmjfdd=I=`JFso3<sTP6mqRiu%PjZt&($Bu=i)vVr}>}dpBwvgeY!w69hTp=7VK+!r5cT5w3hbtDSN_it`tuDvnT!T%5pY*Sz(PfQtRH9PH(SNO0O@goHRlUW0W=ah>9&|bnCV2q)hp7HjLJvPS{db%Kmq)9e+wlH%Jmmo9s1lTt$kWrZKv=g{UMFk6<nw2YPF0kZz@d%*|6pGQAErM8vUkS0%wx{)OEM=e^h<<8ukN31jtD^h}&qIgGomDmMA9g<+%d?xw>B8+CL{w?py_%v5J+F=&vGbn^iy&BXO(t(;c)GqT5ZAgn=o!FfTA0SbfI*X5wPAtdN<fd;qxfIlMcx$!suWxucXSFIeRIqZw)gsH2XOSRs4Ogw+_0;Z~EWDgGCIHdz|Jf?RL2sAwiBxhs@qA<Hxp6u3By-(^uPEP(8l)ZP?c5%{A(i9!Wboia(xe%MYFr8{jH|x*8nA_Q)axX_CUQ5-%!l6|cJRSIqBpQw}M<^YPx*ZJ5*uVzY^ZDp#ZvY0;zo*;Cbwcy%>d)F7iPAJ`V}oEMhzRE5f+dI3ZU=@YkzhdGikhy3qIm9;R61N>X%ry}kPp40B&{@nu%Sa-L*S&bA&_qP4IgzugR~)3M?5O|u)ZFd#}^}ck_!{Ma2Fh*#*Iao5Oaj66dEc-_!v<r%|i|1)?!FBF(Og65ej9T4;=d79LFKcI2jX{CpIooNW-AY6@ex~?uJB^J7pj@(&%;nSkmLCwdFz$!fBy|FPjT_Sn;wdmC9rZH)oLTqA2=@DbpX^x?mHUv?|i&$|?&WplVw83SBJg3Sq2^g*j10no#-c3D@GR=0p=L&HLgOEzOM|*gtT8m^b9%@IB-nj1NM{a?c1|ZYcBt^v|393Ua9?Q3h_4$pmz<KpD6Kq*cxWNM*r>bU08Yn&8j`gC-<V=pumx60Q)1_=+l%i2ZEhb8a7wpb!s0pj$-@UKg9PH8;!7YL~;LPmP}#r^Fb0pK0{3DUMj~C|-{R7DseJqQ_haredP?dku>P1Ohb>q>^;oh6fMs+<jMH*B@ja*nQrzY2(>=JQFA5R&Atg#_Mq*Ln^o&I3sLwHxv6X7x7fnV-K;+lDJKNmQ8Kr?HX>F!!)5PyD}-=y0YqWt>a;Wj=8}Ol<|2W8Lp#X`e0S4aCKCuaET^&QEhM)yg&MTAS1?I4Q6uOu>b&!1*s$mo|;}y^FXL~gtLq9yDd_Mm_#CqV~U8PnJO06Fvc8X9S*aur!@*FxEF{D1(UN{b#+`FlWSfIUq}?JwF??DR)rlMACC)!3%Lvb#d%p1VPITbRMv+3`Fxsnod@O`q=HKndJ{-v+zl9uuZhz^d6W7yTKP?_l(2SSa~%oaS{b~cCSr=SJXjQB5Y~orwdz`%5tI=_!WCUeur^45uUXt*o60py->g*a4E<tA;0p=7LBiyAGkvTHw`yXn=2lr3D4j8v*;+_9Tt8VE_S;-8JVD0fV*cb~>9z9D>FJc-m=9*TA--7?ONGU+Inl_ci9C+?JS=HK?5yEvU4fOVqf(g~RyasE$@dxiYC?`j8y}HnH)mO^JZKIxISy_RH(kqnmn*n65jInIITD9TGrpw?mVJCm_-<!6OQw)N-sc=C@As$w(n<&^BsWSe#`mkAeqTK;%k8@|4{6=6?Zx52gVoq#k+3FFHVozs(xnhi^g%vuME}`6o+_y=sqI-P9^Nad-?DseC%;5QzjQcjzbTzpU_pPsK76Hi&}5YXl7o?Hf*0(KR;$aHjw>-Y#yC18P6rdJFbY;t;L)Ykt<~G2)iyc9?WY4v<$gN&*mUluZ8oF!d@I;Tx(<oB%M%Ki1UH%CP@By(vJ@g@+I^dhmZ{NA8;X*+0);D6mSvYK8qI?N=_|{si(A$_nl|o-^fNvXusR%7SLMNJ!7lL59Yq>upJAq;q4_io6_}-l>3Gx{nKU>nuTy!bOr&&d;$YYXGR|O(gpf9}3{3u{iDd3(nhXZU#l>_lhzx_MEU55gRrV-{z@X%|rqSRm(lWC5>`}OsEX%TNgyD+tUXf{Y-Nv=4Rag5|Aoru`iH3vs9Ni4n)zk_XB22i*aDf7ag$0~JVnr0vByR8Rxiu=?Tbr6FB)P$OC(|QE-#{U540}O;vYf5KAHA>5bR%1DA{vsdfjS)Bw#WF>!aZALX)cK;A}An4aJ;c$K`aQ3QqDU&0?*a}F9~~Uf3kYwG)*5$$23i{PUd@<rir4$bQt5s1bbf$2#-?T>Vfn=^}QOcKG1;Fg4Go-f7L<h7QQ>1`mWp)xHWSKx2--GFYs>M*j=!?A}Z<9s*i*KNGPTof}(jY&C*)P-H=s12w9<vi{>H^zlka0fnWq1Y(VADhp~E7>GP|reMfg~!)5H3(yUWn-i5XX^Vws6{%Y{1N{bcBGxqCizEye0_szS^jz5+_3Fw{vo-Ogs#)xQVZEq{J9^vj1Z7YNxKKpXmWUICR>GX)7kkm@pr^HrCt&wTNND<-Wk3K7e6*eiYl~jrfn<GOp;qhII8XXV(+MY|ozd}Yz`Rk-!B|BvqB`A142NqkZyv?Rvq<3KqZ=z8FcLf2106`>TsYS_?wMjN*tvmie!X&NB2Mtbll=HwFu{YwH{0A3HR)coJ%OK4)*Wd&gr>xXnY=R!_fgCbmgzhuSH(&Sl{A2jInA^c%E=QVL({x;oLq;`abd1cx;!=~yrO9uT5e}km)#yK3ypd6a3T`(7SMcSKe0D~KCzwFX<JjY_$7)w=m*_(mV`<FEGTF^W8%~oZ7ApjEU@0<59{k~UZ>HIdI22Qn>%r|X$Hj)`fwR%uWEq)9tNf_+*U2fG0RRB>0K-5492^peB=UGP7D}QdkK{dM;z^TA5CzmYB@IJ7M8OO*%s65|0SpLWAOQdX$!%;gYV{WLY<c4><;BUx>?noBQ%#g^OIas}Smeb%QYQb>wsyoN-)RUBl#bRcdQ15oCi)?s>Z&7@Q!(}TvCciq8x&!32$G&51XS`f)RH<n;|TPYRC7kL*lHTb!W=O_&?3VHidx`Fkj@M$J|3<^l<h<dHO{*@+HvH<14-6}4Rc~uhdR?4T-nuzB_?0hk^t>GvPk(dEEcd$%2V;kFc;Y=$#E)PeBh~mJ#7;YtmzAwO)2j0J9%5a3o&}TUT8vWf<TG_Q4^%ZYVJ~G(KrdyqdD&}ZImn5R9*HcV{PFpIPaAJV$rrpojw?IouNm?LXoG{CXWg1q6aDV9vdX-svn@Pqtg29BX*h!r3M}M+r2F5Cqg3bjsExLO~4Dg;IuzUo~CgBh`(U-*6FpyF$H1Wl5=qU2e@Pn1$GNCmX9Az6ZKX7bDrB?0`>AI)wHu7?(sHdDj_?{##gd*9%lRw#duZ0N}#woikJn6L+Y?!oQKi{%&3VD{Lsy8q0MO2n)SPyEtZih>9Q}gFA&=aW&4(vXh=rk;eXH>j2q}YIf9yma)!qgUAC7BYlhLj*m3y!sRhV0hZI^Hm=en{5;08t2x;Q`N{y=*p(3qJmFsgs#$84Akh>DSl{<{2J_`r8RtiOZVni}|D`czu?8(7RwQH5uXHKz51c;E~OrN*&psK<(QvK2TB0IuL!gwJV;|L;vidb^=$^kXE;m5%^YXkYw<Y&o)UB1`;GzVei^kc36O5xutmi1HVx<*oC_$P~U1wQM>FT|&b(c-Bi7QNR{Y5uz&QwrT}VhD5IsE}-yQPPQmSea&3;r^@Wd3<GJf_o@)$o9UtOvNl!-GcDUtBLn!FcbDQ16N>?4#pwHT%?%Qwc@bvZ2CgBOV#P{DV)8V5|nm$z(%7S{P4pLn$0Owm8>8)HtB_M6*M87V9Tgf<c_$mMdU6G&meDdfcdu+{tYfML-jyfU<a!GO4qAsn2+&_xL_re7V+YWqR`2Z%sCBItUe58a<*i}(S5EAY#3IoS35Oque0to1ZKvDJjJ#hvHuegiMYxIx6D;UaJndDId$w@RPjWM+C#1wno4dn-4UwYg9q5~^d}J=F*2r>Ig!uSMDfIiJH#G}NfS<L0%QO}Kr#;Fhz=_a5N&)qCG~UCM1}q@)r~SM1ibHWv%}FU_znTxDDEQmAAZlr`tTmRoCA!@$vWpG&#eeySGfEm%Jan39!ixEP==X{(S{k<C#Y>m+-vzryq$R{9IQ)EaAXawwz?)&wiZ5>$%7y&PLNRb#_i(ZmIZ@_W1jaW{!8B=87=5up%hpMlJM#{_Y2PrlE`T{(i74F4Z)4g53gdW(S#d}TeMpAxS%@JivZZO>i=AIn_l9P>Xsft<TKs+px<*h)&s0-at8RWOYHb!$MqW#AZ(`sUOO9$-7FUD^uK6wOUOTW40@_yDHjMDh(tXGRonWUD|O+vU>*bLTuO4U@NY@koUAuyZh=O2QBcKNzN(gIRhB}i*`SNnAV^9gtT;9jSB^X@xCAc&j!3Y==Eq}D4r3x!IZjD5r|;xuvg$c)W`tf}VLU}|qUGZKf4fu98l?j{g+iE}AZAd|GW8F=b}s_L6jIgf=V#ZGYX8~s0ZKgeC(C;@zCluS0XQ1&73VDy-|O>y*Az%#nEY0tI?i!<fapEyYmPGCbe!vLj3dMXGs69g2+YBcejg9qA`1hWwzXs`c?vX?exC$Q@R+2SK|7G}v}yEg!rRGDc&>jY{e<`MU}wDTxkdgVzm^-RuC&`|F>@aO*eS${I=U8W%Mxv8;LCZEwCIs^`arJYx$w6#OkB8LOX+CzZY5U_#HBjqE6j{1;eWN{4T$}R`v+4i1sUOt4Jw>~dLw1~tF7ZR;7CZ~<t!jVa@2$%bz9Kw+G(ul=ayftaW{x*3qN0l2M6Ug>+klH#j(r)JLwnlpXU?V3RJ+ql^5VEjA!|*)g39sd*`tmVFSGbYlnueO+y~7NP0}rfzl;#n_uXAU5ejXnF>1aOO^UDdWu+5TEdcPin9NU5)jkZxe;VG7>=f4lWZhEMEtHQXhhG0v3&yImPnCRvNcVVP-Ag7eUdMhk({ux*<JU@e7+((z*_vV<Ek66OYxDh`dO*gjZY-_q$uE^!U{MHvtW9mYwc&etR?(Gz8!U*Iw>x)i{ocpc6dK2D%8~hUAlt43W9*YULy78;0n7DgGpqCMcnwrvV<fg5IOmT;QxPtbYCcaMWxbPBtz~cjsqQWV+!}dO6lZV1Sp^ls?X?9n*my%k3(mw-Vyx>&!F7=R=}H0A%WY8dtV*ar~W>)2%_n4F_Fq-0K#yfWyUN00OZ0`Olkp^1GtU>$B|2qj?q;Yx3HVY3vlR0I~Tm+bH98NiN=Kb=CnV<KqPc=<?|g2TL&95oEesXX$7#|+WvdHA8}vdOA<uUk&G=DOSzpScx?pOp^jex`Phr!avvOq{rrjq6)M_Bq=V{E9Ca)o6&t`_thRtF)fdkoX#!1vD-57hu?Z;A){t-QJBMLmV;>4OcrWBa+~@zJr^X=9R7?Yy)Q`UO<eI9Aa7L+f3SGV%RMfua{)CI{YfBO73U*b<B-qF3$EqzKYM&Mibxn$ZXtYovVYMg;S6|3GQ^#*#MWOv6mDHNWOrFccY>W%C^mfkE4120|iwK=o4+n9FC~#V0rXCg~#)KNm8_f(!XugWD6+tDL#Wyxcq3mYF$UpvB2?W}!wKsv~cXtgT{sxAASl{;Q1dK0pk`OW81VFJN(-d1gU??Hgrp+z*_4n)qw+V^+HQHrQ`=et@=iyWnZ9(M!4100`<H$@;!Tabb>%9UN((z}kBFDApXc+2`!5U<TjhGKPAO=w3*d;9L{vzkWmy7*TEY?~@($$z}q)lNbE%$d)PeX2S4PRApLNB!eR?n@LkbuJ0FahEGquC2Z5)@bAyC%tXUr%7Onw39E@H`-agC6C@o#^M^sVA^7?Ugg&^nV6;&BDm7mBQ;flW=vm5)hVBcS8)j9J_-P%+db=RSO9u2-_aXgugcIT7R4X@JGVbFc&o%31kbk^ESx&WKZ*&`7~fE2jrS8x1NnLQq9~x8Z~|7R2K=ks=tc}%WLx~#2JTz$*TzAby=WXCZG7jcc24t{G(FVQga<={K~d#9Z>T|^N`DJvuZAucH?!Z%WWy$NIuB!QycS)bP21Do#4S8mp2pDErQ7W70i0m-AL|GL|F5pWJN#;+(obu(@_gCp6h%|R(=T6>W2J1{o9LT0;D4|^Fq=lHh0q_l4VEiBDFk&k*@i8J@imBp7QJIR2Gb<UnoLOU?0xaF}}Ua$0bM_1?P`as3K1Yi6vq;;A!1yR>kLxDkL-rd<nuVwu_7A_;QaLsXrso`Lf~e(ex2gFI;;m*f2Pzd9BfB{=~A~WulRgrWnf;tY_qiLqbl(2OjR7_2Cr$-S9-eLycd-qqQcLG}v&eeN(?nEx{fTo6%%(`4(q>!TC(9X!<;wdh>K&J`|y~*TK$pF3kiM;s1ih7J1-}Rpmec7p^l_t8YPTrpYE0#&(ozvZD)pW{Mi(iKV=^Wup9p*MaOE)o(~?OE?pfC{|tLv(+DB%SJ}e$giPOCnk2ErogQC*EG5FnU7q;L8@6Y35KKQggW}0c45$&Pic(c`+yGs@Cy}H8Bu>CtSZh1V~q-PSH4i`Oq?Jo0}*uoKFe{FC~qw7R=7v>G<x60(D2alokCi>odj?pgxhsjbtt7788-)M=UczOwfS%%=6j?mCcn<u(3&I2O~OKvZjlx3dKXe#I$aIGlT`{u&FM1T`gpiiq#RwDY<+|3A%}4#%g8mYiN(3)H@G*+ebWTT-)+R#WAakTm_R-x8V|@US73rPu?Z*Sy*@{+8VsiqnOvQ_5Kwb*&$HxmHvbzVGeQ7S4P#(vrS7t%NvcEV>Bb1KQN!0A3C;Q@PF03jBM39dP`h#M5e*6y$I%24sRBX%Xh9^+Vvhq_4H=&>3;>a9(2?q~0aq9~IE6f3AK04pd^{pn3(OO@<3ZLU5zsIVwhOF=w?Q8!m_iJ>0n8F}p<o^IhE*E+vOA0m`2jR2)Mdc`y8IjOX~(DO4bl6ScFPuaPfiKhM|hRW4%>EyFm@?&%N{H^E9DQZvp(o!eUIdsY7^3qY9?VytkyG3vy#IoU6R3v?683}w2N;x7B;V|kz(4&6$;{ngtqFOZ!>WYd(?*Uone%unO?P|iA_?I;`K)_uo|XFIWf^mtw5|UME#?mMej2#LE9lUhLvm}`Sqb5^~)_~bs-%Fv(=Uj1oedjWRtlHAD;}BPahkP;pLL?0^~|$$4>dgMEXn9n^Oy{RTU*8($jw%Z*4GvBHGJ_d1M>?7t)3g?>G{es{!$HsyV(@vs9|}j31^Bc@SSV4BX;r&EnMFEj>v#xl=AkMdM5fzyS#p0E_YT+^|x|O>Y}y6qsE1_R<cD0Um%?-y+?f^POUT(@eY|I?o>S;}66v%8t2A!7s8WvF2kaf-LqLiA2=0Y4(X6!ow76@3eqQ&DC&yrvR5bbU?&^D=F!VTBs*hTL|T`GTYT2j9}>vf$7Um-A$dGw^8Smo@wx$FO&kCRaDjOX$L^9z<fb=mP4-~_$!>-2-=$2S(`$)`%(GdC8nu5b@;y^I8=SInUGAZxdKC8&qDza-$Oyf9%GHQS1WD6t`{yz`uX;Blcq4(c$$xqY31v2-611Q(rFyAyVL+@2#-^I{rwdnsXd4Fv1Qw4#l2A17d>|tAX&v>qvLONNWXum(WxBUkhg_sp)UHm-6h{o_7lYdz$<+RN#z&A11jaGY;_s!qX#m)A0PqMV8#8y1TQPO5UjRYknClN6hsP*t=uemGEi4gv4LEIL<PghyB14xg+x9eNp*m259O?N;GmUR<|Aim|D;S3veq{V+l{m`xNZ5u)>9!kP$zdyD|`SeB}f|pySTx(v*60^7wWG)IN>2MQ-;}Y8P9z}>W6VRc<+InoCR1Xn-Ef*)^|ROdau7P4wG>QJ>n4fLYN9K&2HLzfpMb2*Ft)3*g-O=5MUQ9qEXV>MBXavEX(-Py>LdYSmcE|UFrhgg^{vZiQm-okSK&Mu~FQqp*24ZvONS~b|@4TLkQm%UA1UGkO2)fgU&P<uB~k)5bm;7D;P@@w(u+}g-d$U@lRkW3A>LS8~r(dzBR4gtm0oISG+;S9}_fA`g+o8Q(!cv_`}E=(0Y@&ytpaId2U}Uy|U)TT{Hd^<Gf!o<43iB@X-yA%^z*M;pjETEA7ZQn-ETmhnjH+VwU0!wA}@)Oa9dT07QQ8UX~pj`~^j9OkOgGmf?fVF8KP#nZ_t7d?*eNtNE%2Bn)vBBR@<?VR?qfGbI!i<aqO1Jy>a&<nGx;)$;~BDKM=--C7tPj6(78!m7VIh+FLU!~zs$ilMI$cYK(o#{{EXnRqpW@SS6E2G*`jy**Jqh19Sbcvgd3K^|f^<1wjj(4A91f#i$7TN^HOn_eiJMPifA!o0g>8#=C$7G#PpyhHk|7pe!!Mo?l9Z08?Hm_VlgIE-)m45F{(=g1D4XMVuvj`lJP<;M6%j~Yui3d9K1s>;Y#^ONEo_$^da4g6lC7y&;*WN|0iSeeJMuj=d|NK==fD>yy-KKvw64ZMtBy^C6T6C~I;e8#|7(eprJMzP`rZ{}>FxnC-w!5qTT@!(R)j3W2oLw<s3Q<ww4=9dg|y}2s0kaqbO9epN8;CXUzi^LQoA5CRg_+UgRh7oW<c5pr}!h5&6h}FgqPj;yhuc#bor76@&mOJP5rlC2TMrdzQrZB6U5xgwA<;+O8_h%lIe-i4q#6YIN9U^Dt>;l0MOOyGz`A>_Vr<AcS=~#+!i+%{Y!z?Za!^sPpnAq6jBB0}AmA4%`ofo27gr0A4ucGob6Us#+CZJv57bJrS#0pGr>nu>;XmX>v2AgG7Prw^S#3VF95@%4_;B;t+_gtR?9Ux+N&Ehlza0BCyt7rt&xo&D|kLbnITmzfr0#3|$$o$-AHdGu7wL3Aw1$e#w`${JEev2S@PB=g_65YbYA*S4p@3ELKqa6e!2lRB(8ed^`R#80kI94Oyf$0;uFu$OnYBaV)Ei8@$ceb38;NgP;Pk|quq86~B1Uzj+!d(3gxkrEkAy@c};3oadaiM**tud4u`;gr{V2e`XnHiv<Y$#?P4pc;+&Txf)8POPbA<&N{UDoxO0tx)$Qs-M+SXw3kIe&AhDb?yyw{h6cj$e}bsz)DfEjraxjkW~gyq?w3Nun7?D^aPmy-7&l1xQdQ6q^DOu`T18o$Vob1x2aC2B<XlTZFW74X^Tw$wPTm@sk9*sa>2f56!w?j{FPpc<T{zEJ4fzE{i3t6SmjQp{2jZQB!!1Hz<3aZ3TKopW<)N5VrS2!0&1(mM@@~x=|i%M3-fnwj8?FPG}AMzN~N6RJAKZWQfE;+>D4cBupZV*#hU1{qDy}=8(CKVvw<sdS?VR%cd;A1*B3BiOzjtXhQQ;g=O)jGAj86xF!UKYTBptVQ^7Xa`}Y|Pc$=F{=Py2V$6l@wvaxuY#`cZjWdEhN>iHiQ>knx+a_-R|0JsYy{vIG=F!az%yQ^m^*E;Spe9g*X&5Lux6{lC#|C&c_iRn5#c_)q*IJV{Sb}OzRm0BwU>GIa_!`v5Glf*XZir|_%Oa!F;S-|2*^rcn7{)R*j7|Xi@Kp3Z$ARD<e5G*5y^=(%$LqzdrgYkv*rw+VhccaA&8AAPwV$N4!*!25cb?e#VBmCA@uqY~mej4tElWIG!S1h$;*2=Q*t3%_1GZb^3xsH?IH3R7Mx{Ck0J}F32RD$OnmXuaj#S!pJ2mOeXrz<YQxbNsl9u{up&oelwjgUDYX}pdA8k6lMlfJipyI73zeA0PmVx&IzGE;?CYp4xaF1s!O*N0)jbNrB{TpQ(eLsYnYzB4&DK%R@3|qoqGZV!)Xi}I>U(B@odU~j>AK3s7fw~j5Yy490<XP(Ia359s+ASjiwKnA%!#8Lexua|;Gz}6t%fjtn-ta)tzlQw*q$Ga%Z2MiIwiy3ak)H4es7hHJT%RX@8rU1H@m~}6BQa3g<iUUKn`z3>7+@DoF6C0M-b(`|m}j+7V!r-!r*&DFuKb^<V3(bJgJF|x9T@t%crmoP0}g1<S&1pzq2gl_*NhOWi8dYW%$ba)FbH7Keaku?uj@sCX@B!np`itoc`juI16$uBf}k$Lv~<>f3j10hm3utq=8;JJDl6GdS!e={|JFeBb2<JeTf+BJBXI%M1QI58x2MxGQr2h8wJ(h>tgx2+8KuGaGZeB3X2Iy69u+p#H!)u<#+=Pu`QK$D;itL)Uj$Tu^f$^{tU1{QK0{JjHc~#HW{v<zDwB^MEKdnO@O=-0`yh^YO<+aXl%G`|0Q9360Oj)bPbR9aO&y(dIs3kmRHAe-PNbx1mUI!jC0#6i9dCGgHrtz%E^$pJ=R}uc;3^Un0-eZ+bm=IjBwI=#hYkm{ZvG8h0L@f$uG$|V4eac35eM*Oy6>L&fjyy>-+qlR(djiD?u0El7xRK!u@zlrPdZ@0$^+8NeOQYM3ZI=)3M$6VX<Fn}3q;xN#Gs38%ERI19eGqQOS>M1Ko*5ZL!%zcX|kb5K9^G%kr*8KS3$h0@iN%)vr+_Z#u@Lw%rTfv$UkZ{UVyKAfEzXaHeOl~sM4P1I#`pJUlDJPMI__g#)!`zk~B{ap)QUI)<-E5;!MmKkNKsL=s`J&{eJoxdn7Bl0Bj=Z)H2W<gL00`nx$!bu%j`aEAmh(I?|{PTFo}R31aJsU;g?Y@5Ro5$|-7}u3FZYdkNOQOiRxpkG8O2yu`JX^^|91Z_M=Jl8v0IGi)1c8+$Y^7gA$$lP#`Sk*?ZcI!1VF7-%_uJunPE3`3tN3uvxE3K7tX2Ga1tCtUxS?)V@w(=xwZfL=`+naXro%8iS4D2APyJGx*h+Z7;q6i{lEFn_O56vlTli+Oc3b73!Q>c{|2_Ifd7dkzwi?y3&8f3n=lod?AkWrf8BJ=c&zL#B8X(DlMm$OjGAfveh#hyP$(K>(n4T$dgY!n71adKBo5LWy!6z2VAR9hNlisqs|}OjOFzcq0c0cShCFHwzRDb=tWkAY664Pjri&uwPq<+1lap$VX;)7i&g=Om0C|WCVRY0I;qZs{A&JoP0Hh)FZ!_@}wjFkuCm-l;#l<>Z6mCm2h`fA_4K^&&jH~5R5$&$g%AK2+Hm&lM1t+Qg99<nllf;T+HQZl5!8Nqg(WOOINQYF0+weh9@uH^U<)2!p56@RY{IY&Vq&slJG%I{j7)V$s#dP0_981bueS7qCNZuTM?4Fp4tHV$a}q&l#oo(stn&a{ynIMp5cb#Gg_nQ$4)}73XN8k-sgcTvY@}K!MRi*rGKQxkt9Og(#nyC8cFO2WZ9wYg-Yj*BBEdqu@GU&PJi*u2y8SLU^)ZVIH6#bNH{n}(78YRA&ebqK!Pae7}*6qJZCljHe|d$a0Z(8N#7pdc}RG>J50JYu%pg_c^XV}*IsOSRPK||3{f7L#w0Q!Tt=pA+#MShQDpB{W!ah0MHNU=o1^P(?4q<(14pN@P(#WZ%mnTZCXE1DQdx3Z<Z4VU_Sk_wP==uOrCT>X2$F)71ROSBg@KBEK4vi@s>mp?ziP~@t^=yGhySyYc8#kv)%=zN?}uLYnome!*s^`jL83ZN9qea72WL>{J-g=V$~B0!tO;DH=KFe!GGBkoagI$Ii)*6M&pKrCN)pw-p5gDnW4`d}gL)QeJ6TQJ$6GHPw?_1~F(hxHXTogYpjTMK`wJ_U>ilX}XsNam853zGrU{=ls00t5Sr8t-+(v_**#vGdNJQEi8EmBzj0nS2MUCJ)8Y5U|L^4!O@Dl&+oTYy|{9_LK^#k&N>s3{#G4wc)1t?tb-@{ruPw&ksGQ*dcuahtIV7Akb+p`+!kF5W<)-$!pt=+!ACZEzD1rF}xtA4POEw1V0cum0-{vUZc^^})8oalvs`w8@h_%-yb;0873;MdsoP4H`&{<FOUf&b*MvHi=x>OY;e+~n#=-&{B&dsIU?ewR`lzV^Ds-*upN@nqEE%(y~Lz(2neS*5Z#sGdRuc9Mg&=_yd^PHHr$(CD7;ZVC+NfmlAsShf8}3NFs50$D;V1a=3{(33zKC$+R4B8y2Bq^MXT-RpZLM=d6Q3uMFiDab|;T~|X11|PY834|c)?HUtTmZ@t@R)(D>XSaTkhv^+>XmvhTqapYp9~Qg@nwU)oZs5SdaxekYkcCSi=!SLalnsVMk+@H)emYJ5w<GR*Kvf~)Q~h{?p^>B^*p4`^%SeGhD-?QqJjGWp{swrq|MhOZm|TyN>87~U9G9!yA3q^!A8~TrT!L{z#O5`)z2a@aQPZ)nppCPR)kag!3%1@utXTo{`eIO+1)6bd$!a8(mot8mHr4RMQ{9N)`jw2*3|Jzbn=>`MKal!M%z5##M5(-p1^Zu%bnR$m3E3kCs&d}Rkzrynq0C~T9Q&)8N&Vu#M}#+YSksV(_C%wA0P+%GZzmhK9d--NM7PM`gu>d_5sA21w|q+hlqjfa?9Zq6%liGjF`nj|dzq+ZsTqGwhHmtos~?WF0wV)38%gbgNGz`(M~!V*14zk4xj($n*o{+Ba(tu?3x8j@&J+k?Zmym@E+&5$RI+#RE&$zpS6qw`Whk)2HPF%(d9}3$I3tGqI~;3n<#{FtTg4o)>I-~GBXi@xlr!6M)nnMc)wM;v_pvAtxkHvLd}rgxi*}EmhGA&Zg_aCFgX8ktbD+?MH*ArSaac_LtQEtkZX^c5xrDxeMhPWe%X*c!XherMTfD9atlraMwJAHrdW9^4y_f|~E?WwZ^_1iPDnE0+PK3(g>4Wz%DzDa$#N1V>YuP5ze7#wyNmL~CC_jJ~*Ber6{%pkZDX<2&B~%gsPci(E=sihr6^J@X>fpBs2KI3{vZ{(W7}0Mg?*ilRva|asMMx>F<3cW`s_j8a>OQ3i1pb!1p&mmBWPG=3Du9h9udx43?-3@d&P?F6J~=S=OQmcmet`c(H5P!LmJW%;?=tGwcl6*@noT|2wnVcvm6s{ZvYZVw=dgipXQe1}9Bh8y+lBJhfnrkyE7^9!WY-;d6Q*C($*GzZceRb%i&x~<mcp?j>!;ej!y_QfcK=&KyY2|C7?)^=<}J}Op)*IXz-L=ke0DDaTps>~JU)tiQN^m&4rG~62Ar4zaOq4!k<^2wINam?o3?5&gZ$RYjA0D-F3*6ka%drvsO8PR>i6<DZv}`v$reL<g2)Q*&z;wdxl%2TYpUU{=A4?;kqxALIMreACNZqHjFs#y<oSvXOf3#%j{=1^El>y_pq)VXbsALK?YwUIo&_s4AH@uCpG)9Xl@CS&VLuT3lOX^`GPSQ@kEXPbg9Qh#_dzP%!QJdYKfc~@LKxFlf4p*mXouQxFcd`QKpI%8@i^Y7n8m^nr7!M_3@EU=yC%~2F1<maQG&!YCPn{R2#I-quUrvoj$RHH0xr7APp=GfcO*AD*nxOlU4SGdX%J9|E)y>1qc@WwZ7X5km-tdgpia5*&^4S{=Y5?rzONu|XhZhZ#jYHT>|+r7zS4~VewALquW5|cw;TMLn$lX(Zm>bu5U%Jy`vP_WaK|LlAh|BRuA&kJ4b~Bve7QuIZ!}mbEc~lLO0?jLt4mZbX~R?1&1%ih&rE<9`H@G5wMz!@lSrmPiTVT>ihDj#B7jj)Tu|j<)kj7JH5k!4X^1i=cUU`s`|%6p&&)rHJt)t1QW&2Zh;&^8M8Lcl<l;*xTt!)YeFeRXsH~7=wCf{u`U+pystUI#<RqF>j7wo6qf>5Gl1aq0qrrH{Jg-`~gw)4{5Khdqt(Y1R&Ctks`YV&GXjlCec?)I$Fs}u!)fx;Vq;5Q~I)s~L9bh?hvW#8aD!gtxtYQ}iCc%m0X3JIE8iJPyol&e!nVJ@w3wT^QI_w3$DK>F5b`=@3e8QqbU7%GD!EC#;c=QC8=(RYve@4`tB^hO$&<$B?xW<i9uhU-C`d;s93dcU<Ti1DCQm>dcymCtaYb5nv!|Mp*bWN_Y-Y`vaBCK2fX_V*+&><c$#5}Oa2PmU=hjac-UMR{r(a@>brNm$91;h>;LT31<15%EN%)QT9{L#i!-0;X&&13*7{VP82%_TWO4U>UV1A442xU%hNH2$B8zQc<WNvO0(JlM}y+Sfa9<Z`SDqo79$k|43TdcyKeKwRmfWWM`bNr=K6hK0#`BSrbT%0q<4#)ST@V8Z<ok7ietsPv6!gslQ}8V)e<?|w!VB-}(xJqpDtGZdb!^C3EgErA3H(+wN*F@$Q7!bHef3WxQ7!90BK`HX;yB?8GYnaTLC%xS~}d5uq<I(&*Sit`V&N)(8{rY=E^jkDX}w%H)#X*`-UXvCq4TS{7<c?F+l*t<_a5jQ$`CVa<*$s<cf>XL~ACHET!?)d+}ruLE;s^q$TZL;tkL>5Asb-igy93@}b;kxXZ<T!p01+9@X`!g1f2JyIe-MX#{Z*Go15xyK$$xQPf^J!lUk|uNC@CI~)b9SloG4_oIG}0s1%Y8+CFx3Zi5=!f^y|8$H7UTL>=%kgFa`F&?svM55LHfalMbP@t%|af;_<M>e)rnK8y3_D*o=abOo~qEG;-G6@8HI<(J;kQ1VB(<{$a9?rdgHkX=cy5LrWF_ApMOH?P<oGP&BiM7Ey(cOuxr5mIDpz2^y!bSav^U-n*Kix-OlnfYQG6(Dg!IacJcDEpJWzxagWkK8aWj|$MU|<L(OyTt*^$z*mBk*?n|?!x7U38D1!EwmanZ%X?A8S6Up>#Feht^O|F%U7-6ur(_N6y`$8YA<c32@n^oI83=B2LbhHa~+pFCjDvk$8sM?jx?l|de@3PqZHzKT@FaAkUc|*RMqgWNr2gBo1dF>^{heP{qR1;DVFZDr}J4G4`b?a7lNjpd+fqU6G6f8!6Ea7?zAaSC!bOaza`y2m%bgFp>NSI(x0c7ihhrQ0^4+u!)4^w0SxRCNf!iey<xLmhvZ$~7b1>}A^Wrw~Y`}2RAZ*VS;;WYF!O?lrOG9m)Gq-Y{(7#dahA5>+X=-`7Rkf6@kT&JaJEG^#djR`su<1MYum*3^3P}_Xz_iO4R{k7-Ajo>S7oKRw0P^*|X&wQS#=+KZ|Y5b~%WXB-QIFSZX!IpU*`UjOYHR9_@o=Bvt)s80f<X6N$m-8MZ70s?}&K8bT@zAtB2EB4H3A;Zo2L*P6V$!my^0nG(C(^qL#1{O)b8;cC+DSeVSW+;}2+A}$pZ)wo^cbNo7_z{lrM@^Sg^)y);#Tr|N`oePB*R5vBhKY%>?W9>#q66Z)!xWx0vD-u@b1z}Zd3J6#%g~Rq%|IOWI85xCq2kI@qAwmBcvETEap?ZY-Rxsk>R9E!nd$<a9CqCP7DQaFM3u6A{%D3`}+(q|BRY=AfzI5W^ogmX?@db0Ur}ms!$+3a=VNeHS7e)Wp`lrmYQSI-zDFGr)(xQDC+#j(Ys=1^xTA$<Nbd}uV`MCi_1wAP=+In%eXWfI9J+RDX7(0PM!nht0LJTKqqjhF+d^=e#M{x-%Qd84M=US*@k7obe~8@PVgZL@&9E>t|l{$8O06*)wDVd2%C?D+aZ-;L#NnognL;x4z2T)(@?8iT@#&55~yZ2T@0=A|6#H~<!P1|??Yp58<P`n#`-eb0o&{GEY5D<Gvb}qeH(-XJq+~_jZ{uSIs|M{2w%7WE`1+G9fJM}Ba)W<rN0mV`#V)rOrv$QihIH|rk=KK%Y7wqwi&c<-}xF%bTQ8yh+GBVQYPD6sQ!gGwzUwBHBf7zQdtpq9LbAANPdpenfMb647MN3+f265LZu3VcE&N4bQC-JV}SFbt?+@1gUo8&?~MMP8~pUzXX)1eBb76$R+W3Hm*E(F@Bo%MxSr~L<(>Tm)+Ze*w&&kmLo{bnSK=QN?HnL0{9XO~rEeMZ0=c6Ko5kq{$QpGdR$fDrY~S35i#GjtaUu!t7`;~manA<FCW3gavdzJbE-Sks)#*kLNQe;&Gzz*NM(nq*1W8+9)UA*EtFhWm2YDKlC{=lfP)kCj^xyIl`a|s-fa<+`0YGCc$*}R4akJhPn4)L2>AUP7=a&d9RqJL&+Bp*P^IhGlpXWPyRNpCbxy;E(2W_Ac5`+I0j-Ujpj=rYUL2X00lOP=pjzj0_z!TpVG;GkfD8-T5mJ9^pIK98#EhN|G%Oa3rb}p5rMP(&aAaS2R$h5Dq)=wL>>b0!r^>_hoQN2T<t$0Uw-z{~<)+S62RRwrfQrtV%`ahJ1>O=5hhHw-aqJ|uu3OCVvJZRlDFMrq(5kPOfYM7nhtNXPI?@|b+bF&1}+x5pRJOqFhh2kAscU1%Khyw6yMj=^a&^NI9Oh!x1b4<G*rp&C+=!(0fWBdD1V(-xsXU}2}nAKwk8dNGPBvAU{w}wxrLJQ@eL9kGoFwn&2OANNN*g{7=eK{nqq`1ys7@=L92*`LWWC3ve{<aggEE=L;pNS!-d#8Ub<nkvIH02x&!GlgkY~c8H+F;E(7ve8IfqK3CciWP7e{~~{8{vP|2c<JuZ4gaeWPR|+H{tPubo>vN3G1FqPi7vGe8yUr5n3K+b720orW%+*lZVELeJR#|HPvtB6bWMHG$t3R&ddf>pdOF;Q@lP4eQ`M;bXX9+otd=>GQoZ^ve+!e0|+IUT`tH^vdQc}y0gQm&UesKS+a}pKa)Ej_@@k1P=V;+2Z*ZY`x7Sh0?1$6W<DldfV0@Nf0RMW*L(Wg_+BZ}FDZzD8C+G4!GS9G4DI%g9`R6KNWtbqK4iCF_Tl!RrKY`H$^TBOX6MvuXQQ95NvJ#S{J2XDI%#|!u67ZZA*F#5!xEyn%!81KgFF@mj{SAs;Ul2NRNyKojcteM)ki$9AZV_Zh|ltNieADf9J?h(Doqyc`G$I7W7M2Bisjj9%z5iSe5Nq4{nX`J7E~chc0lj4eoq`Q>vEI~e(9?@(n-+@&-8uQ4PB`Ai(OOjn%ikr31qwOrf{1+w0v+cJ@@AoZKtYIV@HXIAruNMV-wy8l-j=F-HH1fhR~N^Q&6CYUTUd@1w#KsYM+47S_aZN^#zw<A0TJ1((Yco)ZUclAxl!pMNMaLvq5~TDl&f*6Uy!9<!rj_fDY9H#m^CJ7D^k`@>}(^=_oT$IgxfxwT(+eMt=C}x>bunb451-Eeaj83Tn3QEGjJ<R_~B~N<j-AvHBs_ERhPhR>X3S_M8JLa~JW*c4D+(obTzdtV0Vv?%#L_YOhCmJTYtsM6@6gBax?v|J`DpW}(O+d<stwBP!M)RP1z^S%gwyhm-Jw+=C%4w8#+<EPrjSo1fs`{0Qh^jssm}DYj-nP}oaN$NV3vC$1n^V=h`UCkIxn&*%VKnV(dP1SFeqJ_hJ0HlKFM#P8iqeBWdv!Dce2gsobGl|l%ig+fj!Wpl8|J8(mTbY~Y`FxydR)-&Ih!o`(F(&VoHrN!xhinPrJcDxdgIAVB*!({C}|0INLcs;K9jWy*MOd_}iS;v<{Wp?%$&@wM+Q<&X1yEgmiZG+Yx6yDiKJ_vwDukNFiMl2#l?m9BjO9D~cFn&);2G02-o%;s0k4P)>hQ0}~N-0PvYt~5tdOi=D$`Umt+W?V7o0g3q#CuS!t6i>7i{dd2BW985{fXP^*Hy~=apNcMId7}CN@gY{>dP7n;U@%1Fv+Is9}7yODQ^IyX&LY0fJ+b=K<qK>2$CARvtN2L(AXfY&DlLfG&~c+^%3|Ft;{>6ij8SQ3E)3cmUQxjz(VlVA`0OZBhICA7K<WP-o;WzZj(<qVbjt^>J=wag5Gyx=|wtOOBvPtr+645=Csu~c;xa&fY08ZRvN~E#ipNO;;d!$$2@6}&?&Q9=IhV^!f+1gE?LDJ;wb9<&<N0aY_F)KFb2vR9g-+!8C|JF2=3Pbq+Kxk+}eYkH_8ZarT(d~yo9GU=mtH>kfZpgho&0~gLoh`K}OT$h_xt-0?iE|5>XDFDhd*WB2?yV#m@$=X<no$w$b-vmxR+df4w6lPWu|G(?BdkFN<ZhFa$oHWTuzmU<NEq2_39mnEG*KOu|?6wrY2(O<vne&lDr&C4g2lzK51rRDdS3G?O8~TXYG4ejmck;^8#|AZ5@+p=cWW3s!PH*#di&8%#ZxR8yCdRM;djNIHhblWhp{B2FEz;bAM=aK+D+D1a2X6D{aJ_#*-I^NclapPM5EOI3J(9YngQd;1!Zhm2Q1p$OyuUKuTos6z{M@2XU|HQZ-FX;dAYgeyc>d2{rK&szO22rr$Ra4LLO+ei^)iF>60&H)NqwvH506<5U6)5H<J&lBpK#zcjgs{dId?NlZ)3ip!HaP;rjf2aU^3`boKi+l4d&7ejn$XJrquGDy_iX-pD<z3Fm%qn;g#lG@^@EA%}X?&MmyOeuId8mmMg_dPaPL1j$g_sn+bsH~;ugR>av67Y709kjH_m@Imn1Pma3%e2|x$Ya#jk{s@TVAQIu60iWD>=J#*`YUfk@u(4H!xD;3wX4>5m>X9KTN9NqV)hNw`W8<I2`<^In-I`L5tUs5w6?gf#hNsNzNIpH5+<yq-2NaWC0~Fy7*PO1C~xyW+jbaB>y*|s(yBP#Fjxh24f;II+;eC=FqLtpVxrO!vlkGqR~_Nv$c3QT2HY9PNx$x<c8&(yk3i&unvu58@YTYi(=@Fu%9O3fU6GR+qns8v>Wt?q?8vDYor_msv5c8AUO0Yzy2d~rdvqUjil{P$>2SAPUMxq4V5&6tUW|Gatt3+9Bj`-HgqfY(tw$6U|N4t2c6FzR$d|?#F1Arl(|tc6kh2Y+(d@;JjxcgWAkGuHSUwcSNHm;0T@;gzWdz8ZMU2!*{?CtzRteU0z_6=wk1Fk#a$09fD`K<<0R|kA%STHRw`i24}b1!_a(aTJa5SY5cuZnCRwmCS1T!Eg&i6y3x-9=3v4e2ZVNP@#p_Z|vtZ@aA9qgL2K^&G>()V>FnCP*DhcvW=|_ozBwz(mI?&)|Nm$mIbqIKC*(5@fzY7k6q<r<^_h~L9tt;H7uY$7+=&iKmgMDnu@tD=|_8><IL36MR*fTP+U=e^u3>uLG#A(`8rWHUu6yyztWwh+uAVR5@fmr9GKZ;@tOT~+rd54RDB_!v#VW;^Zu(;uI!}%8QC&7jH1i~z5>iP71bQr37vq1=+$1t$Pd<AJ;?>0>O@gv!t&=63$*t*k{DK3&Vjji-g5)B?~;7mnC(C&UR5xM07Gy2I{pT>>IIws8`!V(zxi^3^gkf%%v8Y@gp<Z1|Y6!Z&+AFH$E&iS7;oF&I}cAqT>-&+%~zlMlH-sKFakrbFov;GPg)Ux`TRG`JQl3$De3+p%1&p@{%z=R<Bv`qJ{)5ZcSb8ST00Tzi8#b6j8q@&J%BqD5e_y?Q|;Ie>pH~o}fhioQp();8|lMJ6@5M3xVnSvu9V#`PtN0Qo)1|cs|G={~q#sch(g8wrG>_~l@0~b~s9KHby@LXs%Tq2x=BRa_HC)aWgP#%%pF0L_pjYbjY$%E=bKmrZ`rQhZR@Xw)jkq+d_ccL>gNtL9;1au!on%H|%!P3M7vGBk>ky!f1KKw>fnpA@qaRuJq$BG0{Rn7UXWldR@_s@JlMJcCBaN`B2bT8>^grBB@fNgMX-hJ%f@LP)&y~gRd(PhSg!h)6w;aRTaAnW9wK8W!+A0moS{yI%>y|A_tShx%$TTl?&RCuUhbl*3YGn#rseMwX0_fDb!cZ%W0828;eQnZXd?EZ$eB*Zm9+IwqYo4lpxLRdIA=`Xe8WdLKYb5KvEbnAO7Pf_7R*EeJsM5@mv;kUJYpHu^3tX>4LIkQ%=3q%I-2HZqzA^KI5nI)QPWND?sGv}+I3{s{ge$@N%Wz<rf$u!N<hc)xdkEGGm0Z(mFyXLxip~2eE2@-^*=&l_le%{JRDR6qFd>A~qAVgzU86mhs$uPmNJmdkdkqbU@*2)nYCP`rx9z8*TE=3tdFa;r>=dz)f0afbjxdMt{^!RG!!L3Ip7zDCdq?TmrC&%o+TP{K0a;GM>Qd|Kch3clRtvCA-U-dtKL#$hep50@;+uGkhaqNT@NHQoBB<9OL?Wug(m3m(UZ*FK?x@+@z*C5dbg0PA75SgJ3c^U+aVIL<J;FEqZ+6Z<A|4%iY%%#(WBLTrZf^_aOVgriN>OZvdQm<cH!R4a`5Fh8bobsN-1+&D$g*nbVe?3@t0w+8S?Mhl%zZ)c^zmN9(dhDr;kW@aB-8%LScXZLN;-cfZU+gt_yB7$7*Y*Z?JQPX6qj5u1;Mb*x7z*IGEG|8=^492Fe?qu%l=8qf3-UE2Y69RXzhrxJ2X3))`EIazct`#J!xG|ES?8$3w5$p|X5|U&hnEmUR7Pqql|pzY>_%>3jQFDjvCy2Ga3kwOxNLj0pDxfNn%qJy<CZM@)Qc%i32hFWNf+T4^TO7s`1ElzArr11SIu4|sD)eGZt7{_Cf_QA6rC_z*fL_0)3&nc0w?HKLP#A(h<(L4Ibgj1uaJ&=Eg)mpuWtqV6T|)uqAYSes9_pP2Gk@1xMU$x)&u-0QBG8uOuhreH#$5DkTJDFtL^4;xPhkCaJVGO0bdusb>n$KGH%ke_B9^)f7I~2A;JKUGG+4yLa*bM7^&J!4n3nlA4+C+u-m;4t(KF|C>kHsvHTYO(C5zVdnnvM_lYj=G$?bs-_)Qq5H?JRZFywWLidwUgnqy}y(((j&|Ph<!$%({Lk<8PlM6prCPsogkd7eM?o=OH&?hj9g$#Wnf)m&h{7=`+C1Y&usJZ^hWASY|cm;$Nl3Ao3UyXuvl$gJumPVa5+?C53GcFnRg|bROF^K>=3EgQ)Ll9?VBd#o`LorSD1)ssUGLxe^m`?b7gL;zAHK<z<jBrRgg7i(UAA$qj7J^fHDG>V|zN*q-rVH7hIU#<ynsorxu?Eomq#J%QW8e$=3Rw^Z*2#}`=!+wmJKwzD6@J5wR!vPp>J6Vvo{5Fx;7sW;+~_M1Q13ekP{Vxu-Yj>(vT9ZY4!2gPt0s1_9thJ3jyC8xVb_Xb^`?xBw+7VOz);6XtGP8_APnL9fQ!tHer|z=;pZJOM5&J1)2b+WQpR#JasU3Jf^JOA6y@s9p%jdH-DFE<@5^(aeK~9fHE<rhpUP)+yb@3_!n}wZ6WZtz+Y9!t>hL~`rI5d+*0=o<xt=u`vQOcTXB<2_lhP6$KFx;foXv#sL(&fh|Hnlm0dYzKHYmt7`eQv~euFoJ6mv~t?5cFM+BcRpuC29Vuod{W@~{|<4a^H@@dP@?<k6-pgzz+mh~t}MOC!gGjT(W+9VX~VXfqIt#AJ|KY!^4c*bWqM^T2E=*ffzA&k_5+bEW~;Ux25Y`TjOnhGjtkXv{UagkPeju5S*~`B&|Wq?wnJ54Gk%{Qm!x(eDcZHR)b)A$zRW<o^tYTMt-7*{-p<nkUlg#AdN4@BxqMD<D=;Xjz!h*5zzfMGp^~b1rrv-tl|pA3Y|@Ou%M(?}Md91HcX@_*v~D@+)f{yxMVl-BrLuw+3ox-!wxWK<M79(Uzz)05}BwJ!^?4IgLt{UXYzFd4{+boohGPJg6>A-hKnqOh9j_9Q~R-sbw|~Y4?oH;!HS73YpE9=!%KHFJ<s&^Rm^ZiNZ(7w44OR-pw;h%%+~r0niM-e#MI0^Hv~|Z)(={&}BDx5e+*<OI?V!+m=8t5Ew1;iJ6V`EofMMz~Nr<lJDnO7z){=xo}RYqo@HxXei>FNJIigtqVi6Cve=^BMpsW_QdA^r49`mkBBRuf<$i^I^jm>f*!T|tEWB*VZ*qGwAVgfD!Q#1q_PNb(~VD1RjGaFEK=e;{)6ExlXKH?$zXi(ig&IRw#8NV){vS_5PSWP9)+2dlVg>F9dPu4@aZWFcZlO&3CQdWitOGRU?+n-XwX{PB#+gpyOUviLH!gB9(xoPW<UfiIviUth)}O&7p_*ARF%I&uJTZAxXkf&LGIPrgRD-$rHY<}=cR>Q0$4G76L%gk|FPspt1?RoqI`p<)u<FzjQ&apTugKjfM}=O8DLd3apJ#9mtwfB6Q0*oKp#r++?W*0nd<swS?bxoN&v2}WhuC9Iw*0RX@*7-=~q+(COEH7gzi({75v-KKl4e5z@Zpx`5LZG?o}daTB+iCzJS*_-w^?u{n^kIC?FpnCAqC650G8YygA5*TagmhNYIrt8GprO;2`SEz+YYKD1!ff(+wescidGdZ)V6+K-vBS^WcJ;gU#vsg3o)>hQ|esdv8X+W%w(qF7Voi`d!-_8w%OAkivU)EVTJz7K6Ie+cjK{%)df@**t7&_1f|wFM@s%ygG5UZNA9n_6i=-UPS-d-YZ$^e%YHnC)M6_K{q7$V5hw!_kP<=^O}=que<Tp-hL3h!peB0ucz}Fle5HK`DCSLSBq7p7GUVg_~wk_3}%1-*A24L<XJCfG$e|+`Vx3PWj$7Frb<dK4$>M2^?<q*8Cuu)g;A4hxFVZCfCW;SGxJ{f|7fxG<>xP{2#GK)y2lo8t$KRIOzxZNq<RBDwJTfBa|AXU&3Se`FEUhys|#GILl1K(F@U;wzPj|L!gjuT#ZSiRc#n^~_L)7{ypq_s{%)5C0w;$JTy03bRTK4D=p)Zchv>gzS?j!@1V6y<Z#pQRZM(Ut)aN)9%N4a4=5%cr4m1<BV7rb%J%}t5CwUWCrnUl?OXDHpwEji>mMLTuS%;K2a1Wfh3?gQpM>esjM{@zL{$7W0NeBW%J=KLr!i&z8#SJTvHgiHw6~Tdru2p_I*>{GsQG42fKaf8dXYb8N>EK*z3%FsB&!RV<dLpJSY_Q!0e`+lCZN%gTH9Y%x?7n2$6Xy=M@X22a`(>I#WH4}#hdst1>Y|fJGHC}f-H+5%lK68MY4i-zgV!D=^gLZReNa<l&8B$!am%5XYEDRz+W0WN=Xt}5AH52oZJ4W~_jl-x&JKqknJW-so{7v3>$h<x&dMpRT<@N${`7Dx67=d<uZUJToVInYIFw?Uw?(7gB;>~0dkzR@-Yg&kAqeY@=Xd={vnA}M3j37&+0EeihK7bTUyXdp=h^2|fO&HG?_0^=9M-@{dx>&0HAiPpTRlO%MRkZtEH|*qNeb?%@_J;eId2g^&D7&X?VWu$$ZMuoj2)it0Gof?gd~{Fk2yn|ApK7zu`~-0B^1lEWFbEef7~yGoIJ%3>U#S%$v*#QhBzIj#JEqR5GoC&skImrTLkcyJ4BySg4mOuOlTo8Ln?kR;&O#BvHd?nK=t7wN8AemTVq*`t_i`UJfY0UYjBNb_!}rO)t6nG7dA!yWl|Z;6#y$V95Slv8N3hyPg_Jiq9Iw?{CJXkT|G3)y#_kzCqhC?(1mPOtmEhYAb?eC4h9b3|DR$c8J;dF0_F?(o|TNSmzyF!YQn}r&~p|I?mn}FrY!%`Run--<X`7;u6(In%Bhzt`&mcNyu2^8^0Qp7Y<jFi{3+lL*IQmDaN+zno66WXMb(>qF8M<+rIS6y45K=D4$v3y=%g#ccB<Kb``4|(c7@uVujCRzuV!q7U|=m0b}MxM?vY^l%(^-R`&#qh(7Rexc@EKi1zo&=@v>UB3~8Tpx5LT^6D=G;|7k8ZLY?nF53^VG{TaZ<aXKPwii(Y_ODC&>ChYxOSW)~Wrrf?yGb;|n;zd;wQbK<PhbVF9)}j7z2ta`*Z$`?ZQTIax7bM|5&^j|!{N*%3aV9M1|Dswr4YQ!Tx6$HR|8>L_x_9IW7o9>oWCdg7f)5x$^8<^Cps9eCAiz5UZp2m*tT)U{Z1|xtsoOQS29o55Xgb=%LjG(*6$6k&wMXJ5_1+15D{|+aMES8Vx1>O{n_^%w47}-GJ_-L?<FCDZ3O2#XTh54MXzIk=f|VSQa%hPiEv$&I$2b%g`EOkl@T95130Ygshfqw8VUz-e7ndAdkUrXpu)jP+hZPnBTnUljn8Y0cG!Q9f3#%~~<D-2ewJUf(0J^vYP#mrWp(~nJU|t~uvQT%ztH-x;yuvf&A*htJ0Ak+iH=lavvT$$YPW4Wc$*SHF-w>^-u-?hHxHFo9q=ZL4Kg{k@+8=sGlOy1IXNxH5xq&zGnbbPnMPwKz1_}x{_G<z*DtIYphKfzRwdh_ObC{g-OCSWmg%*{hGE0*LjV};`0RHX(_+&e4N38ch#oxwvGO^@mm~wm+yL7%u)YuM#zZJWVWrY&(yn}l}(uL(ho3d&;340Z(Fg|EDf8&OZaOuFIuC*of-qvHV+6q@UwG*bXc&mvz$G-4GBj*)sDVYOhzR6~|l!BUZh$-pxp6~kKvE<Yml@++1KV}0VrP?fyDn^+4L8bIFH31=DrhEXwh>uByU5>fhS8l46Y11u@fRy>=#dP<^f;|TBZQ>Tjuse%z%O2qpus@dA%1S9lrhDFY1^!^tQ9w_PcHpGJR$;>_5`xa;P;^E7IqNOw{Tk^tG%-v22)2MP{Vjx-o@V{Iv|(VH)aPv`onW%!f*1fv5Y#wV_{bp`-OnZOrZsrs0O62ah~PR2^$)4E;sxh*&3HGIX{*xQt~2oR5ULTf0#zxbXzp-kmu6u3X>U+86{k#B8%#ODT42q3<d&h^nlD=ml@XBw5-U)#A3DbC0}ku;Qsj%~WWx|hV%ckHOtknM?(O{;$|Kt13?e96OSJNLjXUR}s;VZPE*odip-3aX5F<S~#8T?<;AibuHM~3{Q%Pa0zf&`y2rCZGnBSu5;1-U_{RkQ#fD}i&{XdJy3Krmgmr3!l8JvPC>;DHh#$;{eLUXk<cmD#-&0{N`PqDR!7+cLJ7x|e1S9BS+Nf}uNyN@8f>=@;sGckHdwP^>t)K9K}d+MWh<;aiKe$XMDEdU;iuc~{6OZfc?WrRhQ>?tT?o44uVK-LSS#kF7Cvw4O#>3`$o{ZZ`SLX$Q5;FB}>R2w-d<VHX@m~TIQg3Qn=Bu-Vi0JRHJf;(PWfD)r9P3xp-Pi*Pr@blD)6)rtlrD$JGK0Nk7c=Ox@=5UGpZ@a;n9Cvz{VT=&)SS;!DC&oWS<FnnvdA)5j6_{mI;xz$=TP8>b*|_yW@P`FQlGGHidBjw7!tmH>7(H0IW}OB6O2x)=O-gsXd@}!+Ura?b#!Ii~#^0$}NSdJ{YrfN7^lYRy>eZT~AALg&9-h1K40<SpgauTCkXGI9P@^5OP~E>%%VZe<;W%4}!tI(8P3*ZS1GhYiwH*v7MPpg*0YWY*)Tt>0k=@JG<TUc{5pApf=<u@+B*W@4!?8y)sMCZTm8+e~f7fe#Ec#?~H?}T?72{A02)*bG{;%)@E6aml&w@jvapzClJ$PRFsP3H}mR1}3U{{BL$oj;g4FxHb|3myuYClfJb;P(F1SBqGQD`y;4gs)temD)#>j*1)dT<aAo?I#i8LVmHt@$3<h@I3}=bF9F1oB7nA|prMJ|wM~BsZ!g7V*@4g!Q~9<6VIb&ybN6H<WPA>Ltj%OvY=zpE`_`wR5?~DTYci^}$kkTGu~DqNf2<a79(d3jnX@^pAZ{C|#BPM1EI#Gm~9|dPl}XW;cru)r$dxnkG%Hc?ahdqcy!#tF@V7i(Vxkf8)~(&V77&f1-khZQL73fsa=kTey81z%fS)l*+aNNkPTcIj!)D6TV%VvglBkA<8o6PG2OwL4<3lHmq$^rHNuIgC$Zr9)W4m%P&l(QM|IsRo$_$f=hXtfzN*f?pto6t-za@sjtvOW^@dk`bsXJmtyP-2LZCk*M=VS`W~`N0n&s|(XSO6P48?FcjIO&EiMsF&3d;-XnfD#a8oD=3=bjK{&4C1!U^SSvWI&Vm3oEKg!%Iuzz+qcF;J8e47DTx?FmAlRF3yFJB}6ex;u2tWhAXX=$rmg=wiLmwI8rMFZ|Awd%|N!^75=2&~F$v!xw00n&6$B!L*m7gUsb8K**Pi0vddpi($N$+5XMZZ{QEvp65az*p^$pTSr$mE&I;@HWlDBrjFmUz1}MoAfm-?*Mdyh!}@=O$pzB~?DEC{1uwF@j{8o%)U!Yby(YgU;8T%%rxL9H0kBRFgH;WP?KdrfN_vqrCfK^(-wPo?B}i8VsblwqJoE5fE%7AU%dy^n`aqQRULpq&)?u1pU<e-@i$F%y4ip{;12>k?bcf>rRQu0RW4l5KC^X7<Jpk#em0O@d#s_&yXL?eq8sH*GoZ)WJ(+}()s4(#UNCskvYy!&LB#0u+pNhOJk7luu$A3(W#8T6xbemX#K$zUkPY(8tun>nrN`7yIl4cg#lGY3DAmSwtIN=Om1Jv<bxnxuW97H<e*6IC$)>Gznsyd;NCY6Y1FW?f)Xe5lx{WL5UXq*Hy;p-@lg+s^CCqD!i%+K*!Aa(WL({-E^c?8@z%)AuC#ZzZ^*)|6@qK^Bq3x+Tpm}}o1y;2kYtuj03p8$pNK2r5M)rE?9D_f_f#s99KRdcDx*0SyU`${>i$`_zkU4X)`2u^=MzxW|jyKxzv+|na5a|FubhomiR_~YBP#H17qjY@U!(2huEaeWczJ)DGlr817m`c{lCs^uXRPCP2&U*PG+i5E^EGJnHRq_?M1qDbGF271g1aYd|ulO4gRyA#P<lt?oK{HD#r3RLn^eKUjf%^b)5pjuQ`KPJWssO9dvC022;fAJw15c_%~B}d@^qB<oKQj#v1i_)oj(*jOiJB%DcFJSx5#lgjU?k8Or_6Vr-C>;!2<*38PM7IuU6?K^Sd{<cp<T#Zseg};YuHnf=q_{H4p=r+9lZs1rV>BzMVTW!p&We!EsGwpry*w0AXLLaM<>%OJcS=?MS!kE&vapYK8Z_RXH;ZBVw;?_$1F-Ob2=M>F70q2|G@rQGpW{`%-txR13y>Wjl>d=Iz9$2maHaSWyxE0a)f4C|R%v5Esw#C*I>2hxjY#4uGq6<bYP}pR<H`?GN_|jCbfPMJ9@#*gD>e4?@G2-~w+W}eReA$Y(AP1KzC$e7%RzJ#2NK$(igvqRshZYZrVtS_RDo1jQ%_Bqo($q@c`inE`UezyTy!g)b9Z1S&AZN=HYxloArJ#f^gWxk&3Fp%r|Av{OIZO)611<d^WLR;Pe8v-DI;`EfYFqc#eq0!$x%<V=Aw0(Grnyj2aa&@e_yKa%#jim_ANr)m&IA`p5nbC;cbnWGZ|E4rl*^UW!93SSqL`JS{V!sYBJ(rXW=EQO~acLj!h7fsjw9Jm)PbE?DS-O6K>@anWJujCMfsJ`gvhK+&JvCX7^7%LD1(sW)>FjQEFK4!<xz@S6&eEMCY!@bgnN~r6@pG+kXw6Pa0TC0TPYXnFb!xKoJsoFj?^M3nn6iAq9x4<qJmBPjK1==$RKx!DkE9Sq+YW#E4+l6;YwkUl5T9;x=6{vw30g>Fn;c`mPYBpIp+!lqk!;F{dCwDruf27IGue@K33+w69jz#wLg-CU^%+)rl$Qu}7@F1ZfO(csZOV=oUl9T?FNJ`1%a_4?D$u>^o5+PMBZAl0ahDbL|Dyc8}LC9Gs{-Y{2H8EH|?j^e<n;nf1uV$}h;QG5c+3WbJKzI8@8v4N-mbuj9|zhHEY)PSQhpf)CqjFt<X#Sc!UVfaYL)Q@f{*01~RA0jx_1>K2!Bq{~&){?b1dPfSnlQ-P@FF;Gn|VvQ{LCEq(0by`o5AlOR0mm@qu6}%_Pl?;4UQyUfWBaEeEDEf&(WKxxIUjhGXb907<4+AmHFgV8O<zeT9$6!dHJqJyO(7!O@Si_}m<YSZ%P#dp{z{ZXLn7rmkVVbbbAb1_`E?b3!vQbU9gfr^w6Hd8_CvZ8c$D~7TVZlP)z`-p#rih{fX+^zvOByVfHL{gU11O=y#n)6aW7+KX5nMfEu#y2`8{=J94{UHV=X+$7djX@%$N}-8=c%n`GqQFKoI3JK8UPj85lp6P;jyManmd;m!lFv&e`4_i<hXTJv%r{-=3H8jP+F4-Goa6vm2XliiUZ<&3HjL|Jp{Vr@)T8tQrx}6AyCGKF2Zg|NRQ3MBg|i`OkpiZ0G|HPIqBWAppqsl<H${73ISPmsM(!7WB2QYc3ePK7=jpW%ejC!&Rjrx9Kj8UE{Xa==)P9d!f}2mB*}IW;DsdD-^wl^m6q&KO2WwqcZbiNoOHlcC@>&Q#I-#QyB|XG(vo~H!AT+yA;s0W6zx+E_<tSUmj{b|Wb`SSxh2Mz$_NpS&dJrxc}c9B-@92-SU;(|jO`wZWV}YV<S%X1ax;3cLO~v;5VC>^k|0Yg%&IW8j6ej0uu;0L8AYK;+ez)n^Ys_Hr6`lsn+r4|<|R#PVU9;d@Q9h@SEsQkNf~0H7b}f|W|C~b<=D5q5FbNP5v)?UMPHE+ztj!7ydu)K#cJEre;?U`v@A+vsQwWi%5Mu*RjoK#uula!^Ct&4STa!oP!Y6|6E8uR6Rd-o#FzbQ{tmNm!*@m9T>5)SUF4D?7X746mj|6dSg=GbSpjT#l+SN0WFo}5zMp_D8P6rUE1}3HwD=(|lyEKhqshEphp&<eKN4X>Ver&Ffo%u`|HIBh_&HP@*Hz-l(UeOf7_>2hp~0Tbj0RYcQzYc&dgTdVF1a|j*X|J%1}wdkFxD)tq!h(&|AHrxEo5s9BG8)SjO)jl0hiEm;PcoE**?MbO9M$}Qw~Ug_koCAylfqyRoG=CJ2lpAEu~Ssr18=(zJfT)zqY}Xif4CE6MS10&-G6&i6Db>)6np6#^9lZ;I<U5BVL(%aOu3CfSZc{<`3vlidK2Wf_ud{#?))5RM5KsxE%e72)u<Wcl_X{n<)cr>@vBGj=sq}cT{Y5yl^^|r(=gq&Z*(T2eWyp$u_yL3nZI8cU!>dujR-?L6eP&%T7;*u5P`i*M+>a)}0p`B?%gN#<PZ?<pC=y8g_cvv+<9mlgU4ZXZY0PmV3!AJ`PM3Vv%cmO((Qm?-s##EsU)FtYXhW+(>7>_yM#g(8$ll%Pg5dmXY0pjBDOihdZFH23+nEU~ol0g4;MV*y>%|xF1U!ynTm($cWlniQWH^wrQ`YJvx{fw?&r(sF##AC84SBNMq|s(QBs<;k8>ssfN<Bc(XTl(a>|@xQn#H3KX#wNxE$!W`)-^<Fzbh&zl!{bJ}tXy9QpstcU0TGl|<HcIX@e&6)5&b%42l=kI>=C8Kp3@<MWlAyx)qECiue<OWnQAkRlk;;>22{+&}WGE%@p)G6>YsHX9HqfLRFLQZYzS>gV(d3nH0gAr4?_>*=94;arfVHYK@VZ@#7zI=)6#bqdkRyYN)5@2+_xnyG+YtG546u=Es5K$RD#p`H9tPmh{RwIU8Ea_!Y!;AIQsC!RS=^s>8)%zm`eRd5HJP0hnvX^Sgz3OI1&>E=#kqcgdc6FeRt0jev+$I)3S1tL#iTf0otC<u?_mnZ+h5hs^1?>!xnE+rQG@)`+9$hL_f!o8^t&jh`!Aw5B%&DR1+IVx8#ibLX;IaqoaZtxXTbUvPDsQFg3g}w#KiS}pr4$o0ENyVOg$S#dg!WqSS0MD|4EpQtLDYc@_75^LmM|jVyk&b$8A3CKA_3W!N~p2fRwc{AN#zITS_K!EBo!#-nr#lBXYx@a#agq?)#Js|DH!#HWw9Je1?g6n93zWTA)^Jb9?SBWb@(S^d2+KoG^3sdF(WvDIK;QX98<;10f8cnkR^Vm!{cId8`3`bkBA7~Re^)Vim_&mr_JgTzD@oHIuTSP6Uv|;HZ5(G3WpH~<A}1sY;#Tsq?AVf=@>Ux$?ED?390rdN|c+X6qiNNBrZkTfZz2~GJBzBa89MsS;B@Mm-M4Jic5@BZ%1I~e+yH%a<>5brv)?38ZQ7Tr~ySJ)-&UkG~BXRb_yO4G*Db{r{tH)8%^N$CwBxEQb-JANKa4rHx0(j8N}S0kyId8s|q;f&+ZAeCN_d>LBYrz4+GKApqYJ&yp7$vmJe?nYDhJJ=O=O=?1ZKyo99qGI|+mxS_SR$EpbD)u&e335OpD1%K^tUal|CwG7M{c5^JNw4KP7Q3^ru|WjJ<hnWj3J=hsT17zU_-2bR0)1qE<*VRnLoL6F$8jn^*i4`pw`3>}23a_kfyszagCo0SnNRTbCuQ-ru@k=jls6AY6&tjBYvk8M_MXSO8|Ez6C5Jce#Tug<0;4*z*&z%4v9<Lz$(w<CoAKY)k?BiLVqnb@oW@PPzgk3=teYDNQVZ9kJCjvv|>s#iiQibAG?;P^B1oS`WS2E_ungZ~5;W!sH$v~o7wmGGj3fzOT<rl<r*H;4X7)|XO<eP~0L>^<qk8pEu`k~fnc_|rP0VybUdi;c~n20Zoy6<ewU!y(OSof@2wq?!}%A1Z`$gtavMEPbhg@mjw|WAUOH+4~FHGAkP|xJS;NU0|NDCUl-MaMKC0NFpfEl3rEerEn981Qy`HV2DgEBZjnb#6SAsgVJY=NvnW}vWip8-bjaTV|bBTI(J&(u34ruUBCF6HgUO$RAS^(;%0WG-rgjIcFY%q8tFz72=&lyS_CC{FEE?RIa8h7f}8&iMu@yRhzZtT^u>%5^6}jA0kD&D5H(<0dq&aYO5?Ey>~h&v>~z^lWmN;<tnUm>Ta1Lc*p6k<oDDUMl<bTDvI@V?aeJ}_ZrW4D>H>-t<|g6mT?)xiuTA<9#-;|?TIQH1UQ7xy%41hpvfvqoM7;|7sFN<80Y{M$5U3nVMBUafL{hp03MOVkNi)3Uf^6165smpH(XQxAIEu|F76<iIp8JmrwaHz1dIcXQl@CMGH`nKb1Zx-<P><3JQc9l2u++Z)RU8&5K5=y#f&<FHZ4g{dr|JC6eser>;nW8RHcIXjaASC}Q{>MHJuWOh&l=ArTqOVo>CtD<x+VA1$H=NW<gBgaO#<B+dtp+ppiK_ml&E~pZT_VZbaZCIVJkWCI11__tlD$#34)Gcd~*rDPM~<6rFCHOkZ!{uAblWC5N+6kjaY3$z;;jg#DU4mX7&tDbR{-ON1xKXHK6vE<=wIJc4l%g<!<_b$f@mejaqBgMrJ@bv1n~fiM?ut9?SV^P>f3{L=+xsYue(GwMXUfBMFf$KOamxd>X>kP2Um-f}dJN;@1fhN?|%^_o7{<NT4&sGuRm@djy9_liv#b(Af8$*^1@nn16b1W+haObQrcZ&od|Zy#0s9k8W7uloPjh*nmJD7T2p)pi?fOsE?l5i_~+->C=zUfIT;2zS2vA5Qx<vfGQ@k0fk4mOQ5JeCkhl_MFju0Mm@VrTQ~Lq|AiFeIjav?l3@A;qGw4hOi5(wv^Ze&D9L;x^cFCYE6)}Hant?ul)kVKo*lK;g%+5*ICVv7wfzhz!3l)kU*J&R{F4)1BQ5|8^tGuHKS44wvZ_n#IF6t3SowvGC-uUX+{AAv)7L}Y#OoRhDi&-H){y@0t!gbnig+Ga)TyGFLu!Ah!K0Ualoe>=p-im=WNpcE^3U+(v?{N~RYw#=1Gq@02b$mSyUP?nIhM3Z3%KeEIP65U{Zs6S6P+@;+nyh^lCK;gMK-;bf~cVwuMZUlnrLsD+^_0=w<ed^OlPy_c!T43q@ZuWd0Z~vT(6R<BaWozjp&7{Yv=8VEC%Q4u8x>5r|_Q<j2OIW1S$R+7RZfKfWQ2l*|rzStA0qaoYcl8s>3%z;zw=*3x(D3CW^dxqF24Zr-DTALCGd=-r2#!MuA6gW_LkW%#WXPm3Tb@T&c_>;CRMyK<Pkik}*lZW3)}<sxm>}3TtL{&V_1p1aO0`q@rFV5Q2sXw|e4sn3>ZOU`H>{djWe{Y><as5bL?V9w?Q_wooV5kc5<u*h0Aip~WdYcc3!VYkIN;VA<<)WstfEHIX$ec{<*T1X%%-xgf5!eu$}zyFJcu)p^|!d>jmU$_K~`ZwmPrJNd0lU+uG<uv|s@ajNX}Cv=+=j=Oj-;Xf{>ib7(_oerHZ!QntFx9OVOEn1~+abfKOb|OG(#vDQZ%4Ff50$NwUAWH&-8C?NV5mbcLqQl27IpZla>j!~O+x@8TAA23{?3T|RX@u4O^*1xkmlOCTR)NzZh22$bL%R>uJ5G!5FFRnzbcD_w0u;w|WsqRgrm5dC>;+DGJ;|S{>prs_qVB?g=+R8!*1&KyyBGv+FYuxj-CqO--;MMFVV^xm%bM#L(y)R`dmo4&SLzhm3K1o)pn-27qO+lqar%9Ooil9tRlxTkIfhjic&p42Gi5&N(%wP62hL!a+B|5!AI>5BOS#z4E|;&wH%8*DDE3_^0<@hRXSA;!n&+(0$_kho3jJeAmh-`L3`bf>x%6-HiEBuOjN6T~5^Oji^cUqVEi&rXx`C;Y`0JOCqG8UUPxO5@D|@oxpX1r+wmGZ%1PNq_(rKsghQ)~JkQniMS<6YF!zOrN3uAR_i<56eeT~U@l>SI5j`z;;Wf=?}naRB1bFc*fzi3#7Il_vUQ2CD;23T^qLjyDC)P|8rqS9p0o>9jC?rO51&pwG#{8%T`eW|U=YBdaPmpY-wUc=k;<<9Dk*cMk9oluNq#=>2L*E-?VhBc7VU0$6JY3-YlgSw55;%0=i`IHrh+rzKM<$-zWt^cXi<wLyq&}`$MOPoh*Oh4nX#2-dX4n|3=2nreIYH>a{_}H^yyoxCFKiV<rf<s{jAOGsOq(ws4qsz4UbGfy^=2g#Q*Y$Jbo)(~`0xuhUec26w!AViNGdO+a74loBW9cK8C4s&bn6_upwKd1f%Ty>9Z3gz-8<pfc%xPx-B*-HVr3TmTYUoiXU@u}^Ts4z}qzKwv_vQLo`?!tRzQ!oBsnv#I`*c{$M5>uZUsDagxt3+|OSNz}kRzTn|BlCHCt1ZB#f9tSz4Se2vIv4?8w9scx<04_;wlE=Ulr!A!4TdM8!SGsGT3xJ>|gjGZz1~^CDh28Y>cg>PzX?WyV$-O+!c<8tsGJ;Um?L2c5X+v4-|Pg?J`_~;C46(Aj2$xU?&?zWy6F0k@<upSRWb8d#vnaKgWh2JC16tr<|f`&T1Q`&J<B;^*iT8QS7N`vCtZMvRP&7=QEr6<t*V4D3sG5nvQZ9bgn=&_KpjVVkuX%`ks!(O!U-@{K#`|yW3R_esvT<YgQPTvfv}z{S<TAHGIGaZJkp$gZ5W?&3QzaB<^8y@gZ6+51xu)t7yen4DUQ3VQF(ri8VUN(cT`ZEQzy;UgG?}QNPR1*Dx{C2ExeQN9Uv7V`G+$wW+Un<Q$KN^S^hkxm7$J_<NO<pdE@8T3To)G1kn?74h0$QUK~ev;7ft$Folj`l}951Wr<52}uGj0WTaXDS?Q)>kR`cC|}51tnaS750U(POpxRC#XRHdf5yCe&}C>$H|k40OIXA<kYjc5;e4$_{eLsOil!@qB_7Jj7popnMW@B0q)nn%+@6}cto{l>5@#%<kU(|PvMJ`_>*+uW^1IC`k7OTlBYuZFrr_b8xkA%~mHF5$-y%VatCk7)DSXUckP>slxPGd@8zeuj=qZBUOE5XBp8Q1u0A3psFWWPtTZl0S7C><Tu()341u~Fh)kM52w`lVpg@_f>eC_q{5S)1bC^^`i3IEGwX#z#SU~I%`GtvJB3NTGDm95=axEXknU~0T76}u0_Zl;M7|GKcW&WRn!`RbNX{u*$srfUZ)aU)L<MhzZp`vIs3{sek05P#hRiQ@G**Q%T=o@5o?(2^neInnVZ(m!|E8HAuE5vF3?XQ`!5I5G~!n=r+Z>oU}fUcx}46?K=92S@T1Xb}2((9h~3d7U^Q$GJH$U5W<8_FNVHn6ehC?H3`frcjFCpF_K26z=RB2Mapj5N85mD)xmE7fLjcCCkZ9-2f%X_|LWdeZf|=I)`h)AtU%^mmRq>vyTbvDKn2WDU7=!_}!ZMJ1H59rkiK<!`~rG47T3S11NPd#&k=tNtY)%Flet5FZYZ>Zg$?vmg)-Udc}a*XIg(N2F;(sNZ$m~^}8K0BfPYpNQlLOd*DFBO0P&n@#-e}eYg%eq&gUPTQWGWL{=c)kk=#bz1-sviCFT`TDEixE<`adF)ekdkCLO#4xbcRf*#>=o5*hltM`KS?&87Vk^qP?0kwu2!9_xS;wFx1H-qH6!V3+1%^aUY`eUfreLM+@n+Q$XN6eoRL^SGd&jl>eOQ0)MSC2=A?2m=;_A#`**kVY4g~O6C15OjW;H~yZKYoy5PB?#ND)5=lr38}eWyk8-##I~9!5(HD188DbW{9gwG#xg)OZHAPC|Lks%-#)J8zY?3+f|9s4qMBy+%$|h{5?6OPA?nS!|Q3ZvAc%6&1;7vMKak%C9s-2`PSZKWtLA>dovOg&g1W<|EOq3d<;Q&(aN!iqE&KJql7X?VtBbI#|5gxVgXNtGHL$KkvHXE0BwSZ2S>!ot{q|0GlJ9=>oAI5(P=D`iBalc69~7*#E4Cu?Skm+4|uji=$aidrVBl6%t{<-=21I0PC(OktI$UK<X-FFFxQEi7K)}-fejX?HC*s17p+YjbG1B*S5RPdZMVg_?7k!(5z8J;({a3jc{*x@?&YLr8vg~L6+~w>w4ilm7#`I1x`LW`D{p}Ol^i`iur<rO+!fol;4R}_F7x7eO<n{PkYFRrGrf|0=7(-|59E;TP#aL`8!3lD1@F1NL}5J73$|lRx$vOG<O|qUVxi+9&^&^4O+`W!%U(8l-fxO%%rZbvKH#OHa1($Eoy#YpCRfri7u82Q*?Z^%I|=Bso<V0A<tl;uZLFm4a1lU@T90f8jiY%ztgfpRmpn;P!^eepR7L{U1t0tJV=aJ(Y?z5jx|z)ZREc2%R$vGtGq;f^^qorQ_4S8_7`m;cN?)8+{@>>V&b3TDC_EiADuoFej*ORw4#Q#t(B${ec-}NY=H0gaB=>pS_*7>KB*lb*I-8~*HeJ;aaeRydA`KXV5R{gUNz=ywVhPAl1PtY_NLlSQ{yu(X98iXfqbkOo9R>qIm=P+*z4qvU{Y99Ahyr@WCeaV`FU!GZLxzuN;XmEYG{V1=oF$Dm^vm%GI4bJvAUEWlLpE?@n3#WOtXtWVG(RPt^!ClzPBh)x8RwZbx|tOMze_7Et3xta+j0Wr%Xn%=DN5TEXRkK$PR&e9Y_;zPF^d^X`7b&&GTK;dhRfd3Xlk9aL9OVOLk0PDk=(L%<aMtx{)e4gq>o)+*891$^t@NwL@nqsF-X3^EZn`!-7*2>lbPVH2k#vErsaVfF820&w|#@Km_droki#xqDQ>FE$zL!CMwIz=ok~gM7lBUzR=&u*rxz%s&Fc-sA=i@O!>S{p;7)N!nbR&q1CcuHdbUd=*(|jVa?YC=P!b096gZg<?P@F|=PkYpHR#IApqIN^noiO{wRDy1+l|H`R_54$9@1*YOQTWr!kj&Dloj&`{5_^=C|S8SsdC>3$wi)lMHYREeVHl~4bLh*4bJ+HR)S({-|2lBNhjAjYT?`E8DU)2IzRe`+F>470PC0O04p_J=sL}Jaz|hFLuZSK<h1lYedPEGh!`+A^?NrV{-?^jY=c=A7oz7CcFFqZ3bVwOwZTw;UW7nVg3(NZ`+3v4{$6NS97hBg1-W`9vF6lO2W%3NfP^b3Lct1|_*z&XN)h}5&=bW9AkFPE*d?I!TIC&S3^}LP3WRsKP&Wd1(LUs3CS<t?t_Wu5IB{`vv3-b}e|*x^4Bf=w#EcQ7>}d8MQ4kfLW`<D0kjD)TB87V&mff@9ay^#noim9I8rnz8Nv+8Ko#WE!rJ2Z<R(tfY_>nHx729GuvH}Pe5E<S-)Kd(0_Lm;#8ffk>K|81g95H2N3VPOn&G68^hk8=Q*{ZnbCFNh0J7Q8e#*L|>3G{&ECj(?xa>ruXo^!3Z*MJ6TTR|pE#nYq#?j!7mvClxJ7>|d5!gmks4j;ZrN$l<md9u%A&ORpMV>2^*PlIbU*lPo-5`hr@KnsHoh!p;;S0uIz>kCD5lG(UM@yG9C7)z3Qm=*ri3=7b4-G`fK5Kl~X7yaQ|@)#K?4#Iidh2*T6BLt6};d~eV)(xcU@1lU&TPPa8-jf-I=fse0LiE`>K+?tUe!^CtRgWoFYiW6jM2{Z16jYZPtW|%{DA7)MKmMHanYAy}vY`7u)n`@TBEC8jvX$kHWl&lLddo<}uNxED+jiM2=sdCWR^Z|t*C40R42hiEB2HM0XIF*^b_-GAHKZqBc_!O~e|$-FY*#x;+_1?Doc}X!=btQ%05}|$_%vZbV0X_9;_To7&1OgxwQphs#_^QY-#;QT;R-AoA5gb~gdB+a0`Pztf-;z@S~c9*+n}?=R1?%$rbMwzgk7bFjT>4pZs)7TG&t+Miq<p_pQm<u@=)Oh$9aP321LpT)|F^n6_ZoxrTjaOq*tm}#UQ<Kyk1Lt#$H#aq+L9RVe7IgVAU89dSrn-lhqA@urR9XRSgrmA(2+n^=`yPvYEZ^#tQ9v{n3&_RtR$SLbWQ^e&SQ!tXapPfJw@aezUl!_Pli7Xhv1>2xen-%V&31UUA#E;FeX1qihnKuK~L_lo$re?g|<j;#6}RNR(yz2TD!NL+WVx@6GQ`0zy>ZMfxQr$Hcie8vQ;U$+e%7qyvCLNV-ikIKZR8W^sQa9FyFdy1yV9&lRl7i9!d|F{`)EBIN0pO0M#A9Ssmr#{p}a+Fep7Fe}KE)^$g*#pAr(EKdSb_{GMn&sRwO?tvyROuxRJ>WC;;#CkL>*UPv;xQWF8Vb_|&DVe#zxp#jesP$x=BB0D(C~0)A9uSUenHTqNJ3~R3E1Y0V6e!f%<;Enm32!w8ky;a{1vkg)ob1QuCrN?mRQczAzFNg()m+q#abpf*SNxXBbOh}~Z7+C{;S-sXtPak{-vbWe0vNb66MM6uJu&O?#->WU^VcB=5CEqKO%ty06v&9!43tF8`;`!n&KKotEVT;dxH?R7z@kCu;<@r1#~9ZM-ChA=S+8p|^8+*{CJsI?x{k4}hjkv<P75GUQkTAQNs91=V<obRl*2&}kM}~9FTtEqTm*e9g9*vNF>%;>3@mXj=}ntloodLjPZi+(i)QsRXKg%@oxzJH!43O_Q~6+vjF=CK7}|qtJFVOB&xS5epCR*blbc!kpB)tKKj(eJvz{EyU`%($o@LTw80`hql-u-<xn6x1eT~}yd=YE%K-1$6>`)N^9i(|9y2l~LbYdU&_KsbW!7N;?_8`=Sl5y5DspL*>NW)#Y1(K81?lC49Lf~mWIlg=*6rQB-52~H#*9UL{#W2RDt5k;Z@A~!o=J^37*z|FpryWT;1>TMU6`W3!AjOXm9^|Xj<92-#dqM-V2z8WB-nIaD_}vlbN@d>lRc$p#Mo1>9<OJsz73C_Em%)=^p)Vsv_O*aKp11(E0G(HFa{hqN?L!p?)>Inc;hz-+G%zUQEoxMx?>!eddF54f5P4<QpnY&6q`#!8&hLJ}ts~kj<3ZEFhH#J>cCxP0)-iv2Pc4ez591<LbHMMg{&P^M;fb=h0(3`O^ac=ewrpQqlyapKWW82<0kZh0Eywz+d@%RSxb8oUgJd-vi`QsJ`>H)Pt-^;LihtnbQ<QK0Q4pR9)kk5T1@<n0j1$fJ$l=o-9a5`BC+c#K1ByX~1w307UKYz0az6=MICInx=k_S(X2i%<;Z5ZmNe`A)rBgh@EP>%zUaB{yA;#CdN2$FP11-K?H}^#OsiC0A7r*L7E>cm2)DHU-ip0<-OE`?*>(RJBGf>u~m_{ukdj6l=GHv*SszmsJ*Y%txC<&-S>!II|Mh(dGKHOq}g=|;x8}FLGYNP(=C_vatUA)1$XO+tweB1XUejb0Wt~KkFY_K4u0=y4Sk0X{K03}PFv~0=?SZxMd$U(9DMC<%i=$m(nUlM7KYROph8jJl6=q-_<BetcaO019nD*;0zl8K*VAM^kNp8IQIC0YF_TgO7usKZAZv<?TTUWTk(SP5ba)~qI}Ad9#O<AInj4c4k_J&OsS2pC))It^5Z2URaLOc_{64gV|4(vY|u_MVAyh#2Ms?oLbi%DIe7RNpY8ab7as*qNUa9FlQ5X2O9O(?^p{blo6+S{KfX7TZRGd<*&0F^GInMR4WNR&?^N-QIMI5y<{Xj{IF0P3FX4@9zpOV)}!je_@v(VlfM;13ryrI2eZ%*!!X-(iZxb2zWhm64TjvPjtvW6UL`nNu&uW7vTK$K4l;ph*c+3&O(TYWraM$(tZ4hsJ%bo40qp}_CEYnJv|a>pGQtE0(%eT6Rso-qi2c8&K94zMH%w@R01@dP1tu5`*%VM!g>Br_yq5<YJvZdmCvc;t@pkic0f`kBOtLr!60(#l_q&9l%l+NK#z-5QMe>gy$ERaQmHP~hj&f@V(Tu$Wr#Q4Amw73A_C07NTSQ1XNO2akkPg=m%;}FzSj>ILrhy?$o~Uc%QDpmZ>zCsF9o=`wssfol{i`qfkWQl9HJu10Y7@66|GhHH3H&;Vw8_rH|_65JmJLufOh^VuRm#dD0a^G_wB&;AM)vg5+5$>pMKJd05Id%Dg_EY*{wZ$HUV&V%E~!mZ9{@4kPX51fR}@@*4>0CQGzZp@)Qb<o)_Kizz8W$nT7s9crHv8$bR8Uz1cSe5k;ITl}%!o(R<=StI=zUxq0#D(48sVQ`9yvMK%BWN2LaZ;WmBrFtMUKeTlPGeQ(6s!S)hwg`;H1)&q~Z8CzuF-9Lei2(q(-w-YKDj>clK@PnGyEFU&pArrDUpptQ6=-a_1w?mMiOZrILgWwJrP~J{Ak7bn*&|AycAuc2^22v#95Lo}-)Kp^opZOb<STob5C-32<1OKP4;*hfdrEHfF&_m?c0d9G<JMXShX7&U;EP;#v;cOl!W)fI{H^V`zz9{>o*~uB$+>w>Y&p7cJ)iC)B$s8q5Z1Tu7X;mNs3!N11QFprt313-N4q!g&R4FcMbtmz1?z5?1G_uJ%CRxz*CXdAFvF4IMe~Okb-=TKc0IMzvjqg8iErUgiN!o-GyY=2}BX`b8o=^FuvB=Cc*KYp>9B=+UxtWSwq5GU;J9#^<CV%vOCW?|;07om?L`+z=Bsg_bfZhKQ|LPEBp%b<R-oU(5`}(-G3gjNo*8w|8!``OhrY(v)az^kS2_G4yc$AnF+?(L}A#zBqX_9SgiG~Lp*mJT#3bste2<qPHtV#u9PqsJi&Fw<~NxSX%B;eZ~ZgSy1{F#(974%Q*^ODZs%^C01e9ja4Yru8{PnM3G86U<ha6_^J)L0Oc^BM%6SuAS3#J1^~a5%|W1YHctv#rtsqMPrewYZxI{sBWB#sYhOm5;oflqghDhb^l80&x-k+JFQ<u@x)}XQ9#*a$ma^^0x&<wLb``jZ7}+DSk3YU*x8gwV%6{yX+YawC3E;)5u63GqudP9eI~xG>z9oZ)LOx)sXYXnG4-LHTC^KCnnaEViGZ}F(Ks19dvi(Gzn-&(V<#(>mrEvbP|W&$84T8YvZ(9H^{Wx9-|HW^3GXe7zRig#l#y4iQQw~3i^g&J<%!BH(c*mR=}=DAY7o#2082YTm!-`muWGI1Us6$kVkokac$Z^An5ALvmjATv?tB?TVAGr)_;8nnFDz8mv}{tlr*sIvg<xWry+*7!5T_&uH@ro4Tb1w{D1Hhp(O^<`<=LCKoyc{q#^pYVW$$KeJh1rc#vom7^=Q2TO5H53|R}dwnSJIz{*N5FxznA#xedPNy-xM1^~t=igz${*%bse<;!yrnI7JP{Oi@<h8;C4xTW@hB>M`PhqQ41=L+WsMAMzx-3+(@0q^+g7Th!|VF;*69hX93Css87Ie<p&=5#T!Q9lll;Rok3jI1$rl)v+{**e66qwS3#b$Fc~WE=ZOzAjRHQjc7uV?efm0D)ItBDIylFjE6yiB@mp@@nTWQG+ob^%-$&c_^qZSTLO(UAK0!556e(MMN3Ikbmu5m$4NK1>zBQ&{dc6rcf~gT=mbj8Vq5CrK9}Xy=qsZz<a8k(UcHC^SV$hL|LC-1Sb@gfjB-Ocv4@??w{*&^YCoXbnZ=rIf*{7HM+eKz@oPFDD{U;>w$M#TfvHb|KMM}qgbU$mRqVqFT~Pi8@X5(FBHxqinEk!NHbt|jR&2jA<80e90z3kUZ|B^1$B#CE1X2YvLw2|Y|Ld6?A*4s(fgT>4`@fg*xGpb3kDFcGtlX2Sa3(=AE=96fcLR`4$)fKla#eUiz6gRSS%d`TK3p1MbJ#9stpjPmN|&130sD>=7QLuVk92Zl{#VjxgYYsCa8Lzr%ucJ%BQx<!R_mRoO{%X?9DAR(l!Zc{W?N5gIs+Ie;~&Ky8@^JA{Y5HMF3V5S(!e(Rcp){%oCSHAuu|4)J%ohO4Sg5Q+*XwjqRYpC6LN3gksMHL&(A({_KZ{LtA+gxau$(g}h`65>(h4(jg$LTBxWjgT<^$)!HhxyNv>=mIV>YG_a_!;Es@rT0a>plgZSY(YaJEJO+S)F$q;L*a|a4T`|#lXLyI%tp8^CkZd?qOBJMjsD0?Lh&8Qc!GP3ip{mg6Xd#vg4<J|<A}T_0A|OyDfChmoRMZC$AedsQFqu#(ApTr?R;GiQLu%y=XIcnVoj|Fzp`%iq2G_uq5=gB~;*&q25Ci`30Xn7WBLKgwA|EIca4va&M+tua-~@U;3)}+)XaEAfJA;&>fSd=oz+ZADLA{R&U<F*D{avtuhoAr<j^({C*uX~t12B%DCL$QT1Zoz*0_U8n*y1KoPNAR7q#Ag@Lxu7O;B&<p3Y7XslCY%?nt=se9P$SsOy&+iKvi&oLS=xfYN{$Tym%k4`XK|LBEtti#I|?_Efz|wJTnDpd6r3}R3>m@sZ9DX;fz3GqUBQ_9w@N#DA~u-%P3{162rtzWCr~slrvKI(7C4W9ll7L^zZ6Gf`sTH_4tnV?9glIB<zmPz4xAk7|{j>m*hW6rEB*0)91Il3k;1(rMqs}ank4FyQA?@r<sGwI~f0?cSrbox)`0TZ#IMyK3aXspYA?Z*%Z=;Zn`*We6Q<EhYjPSJu8IqJqX{Ev-?TusCzw~x_5EDyT&x8VS9{EeY$?p8%~EV+ck{Nx%l#e`_D=LdCMv1KaP{m_|cu5(#;NrK1R-tDZ8a}`aj=K3ZJ&a`INqM_mjdnT~o>x=EaUP%E_5zyqbu&sVLA?fPvjuaQFiM=~Wp=>KwBolcEhSHpZyeK5XG))|S|t*O0cEsNKiWh+g+Eii+@fJZo9CVQK;KVY1nDe^H{b^45c1C(DP$d#ejgs2ITj)Y53=q0q6zeh~ghFByd=AR<f{f`f?&A~47zO7S`AO7J-epL+;>#-{RRlw_p+FUASwqx0o=(<wcAQ=XAVDP{k=84=-sI+bxs*VAc#oYCoYKHrnl;s1*s-}#I4J$)`6qz^uo&?j|=Q$BSOx|>u&Nu@s+p`#6Bl<luyP6~Ure4-4M;jD(Ng$`5g;%;S?5{W+BGEd#GP|-eBqkY=sss;yF97OPh<pE-v<g`I4Z4#pza(OVy9O=U0@!>tdhmvQNaP`CK56*@ttAv_Ggkv^vI2J`lBgf8q6R^!ck8v&Myb9-VxFlb@bU&Z6zt~RUdpFx-+3__Hi*>yvua%bd_N&C&8mXNP4Kq(lgoA8Cf+0j8fgeC*6k_FA`5D#@JO6WcAORww!9<CftE#HF0;z3s3QyoS=~y4;x^=V`o{-v|5kl?f0~Rc(A=Ol(T&K!>vCYw2TT7HJSC@Ui>ZSrGd<WNk$&L<ou3a)oSm-<<c0zxQ^3&m{zO^V*#z+D~-T2?m_;mfj7s0U>><X$1I>mUeW>Fgbl)I}H<UYc|ZXc*V*eqEqaya|t4Z8WYyHJ~?nGY`#HM&S6nL#3vmM_eqiglmRcF!Hav)bqovRBOaM0{|<nrKk*L`4c77Zy%%Z>8x(EG#Uh3=av}DW+o`_@0~YNeMgWKGK-CsyJYP%Orzeq4Z7OQh6Gm%q$a1#XVH0SNuKL4xyaHOgcD$nfIgZ?m}Vo%ect!CXw>83eDc~o*yN)uf?Ct#6~6se~2VJVV|`q9_pHvf%K8Vvg(3VkQxzTVxnZB0;HB01EXRwJj6RuwU$CaFe=uf!b0PMfnhPI5?aUvvI#B5QwI|V7Y7q|cd|6N1TsBsumTPn^Mbq4Ez2)gE5&n8F1`1~|J=cL&Hn}>*~d0BL`~};c9PvU4uV*+);gXqvSA2Slu;saykE_lwf56t%w`z&@aErBSVdM1?W6YL#ZR{DB7HDi{F-;R`(W^eY+>D^u=B1{NqjKy#JjPLF*{r^%k1!*CE7|v?GsV7i|4cUue#y*)6J%hr;z50hvUjZwOzbb%pEnpsbw9Q2Z)D=${@-^;;5SpCA$_ARR_3%8Hq$u8=9yTQeusab9hbnYRFClqw_d&j{Qct(^Nm7%&DGo>>zVQQZdnNk=P9m5r4@pJ6|5}rW(3TBg$RQVlnI5pAza3*A&j;nk1lL2{KTSGC(WghNG%LB3^zMEgCguy*b)Zg~%ddF2O$91Q>^-sa1o)<Cvlj>nv<i2+P1SHgy?d6uhQsBfMOEGh>2ZJ)}Qf60bK#8;kyYUf#4_?AbMB5h}rr>+9cx(p5?>RuY6Cusv?&nQjUWb-2?B3DugRQ#*D^S14j(861jW9-EAi%Qs_m$l(2`GAgT8))@5?0qrvehLrPyMg#@Lw+hq5L$8bA5jy_L#-HxoI=1m$(}Iq*tTKbNY;tm9-=iPBBV+lF?U{2AhGm^!M`v-FbY~}7!tZ@Jr-#q~VG$5(8e~YJ$D`4_Yj4@}V+FCMLjxf@36%Btp5pFjts38KT*BG!sXv~-O?mo!NM*BwwYf2tXl(nsrQAz7-|yNanZu#Yfsmy$1{=+Gs&_PnoC|f{<MGJ;XWq5{>ciu8N;Nd=>=+i{>xZ5cCq2s6&|P3`Mn*;km07Ptli{PGP{_H+RUNuL6Ca%A(0=7)thLyR#Ms(;9M_KOp`!E4W?{0n!$W0c#7%oLo8M5L$;_Rwj+g?S_l1)C{6kfBVUERof%gJOQ&nqK?EwzE92GOW?!{D$gV8%Zj7JWmhS7+3+3^Rn!SMh2v|bqDxSV7$4hIc?twFW`)RmwrHEm-QIKWD+1lHrVD!0`$+!+`tiYthY9gPlFPz7-{v4sEv6_7NIYb?;sao`FY18MqsHC$Di`l$eaFlhD?wai7nfDqb%U^}Okc^p~JWU$dRIqEUxDd(j8Z$h52)<&(w26N@r2SdfxPmj$dB8WulL`^_V&@L)gGh8PCfp}_(H>?RtK3g+bI@{A}AzLm)+9paQ!n++S;+{SzCy$Qhd^?>X;u=SOy&tx7TAax!jKS*@CV@R!RApWZ6$3X(JXA`nIvVj^T)=Q^B3G%7M*QrnR|caxERDNpEQy76gp{GJKeBy1YN>iG2$LIG#e5>@w60C<sHX`P9yOt05IvzPNPzGNHk0;XEic8(k2GNQSe|=KJgB&qs>J8+5FNA>D<zQ$8?OD?Kpv0PJRmCa$#9g`!qhr#SXQS~Wz+@|MMuYjRZpnmCC(q4<!!h+6~mZB)om19VMQ&QXjy9+4@a#W5ae5HW8~Z`tve0JhE)>+ftjimu}G+@iUXc7m|ry3QmnzcOkMik=kTF~M$(kl`Q^dDtk)4y`b#heV|0(mO1P5JwV+625Dlh{`_N+dGQv&GznnhE0)d|X_qsQulN<X&(y(l3k`ab(62#E?Y|JD7^SRy3<Xj}mw=%}AWgfY1{S(H2t!eXTB2HpbM08p8gEvA(6Sl-77mTYTZr50v4b4U!X?QWVP)5HECUXTb+u!X)d7D2cZ`AQrVjewLjHO50kwthL)w<~04j|kf)VVgfb5H4S{>#{px}|EzV%kM6%85Ge%k$JVuwl%*&}9}Ea)t~5sK`(P;Sp2Gzl-$ZuT^6mQk;&gW-hLBs1%uMr4axC004tP02mx38cF2Aa4ZY6I1-c(1VTuXNzQ}`!<B$Uh^io*VT>cvAaDQ(1~Aej05-{+MCV%DvT!hxL_l)QfTC&W1C{pG&2z1xlYaEFoUnZm#8L};L|RC8g1kjg^9<jVBt@MxFWq@%&=Mu=gvZ&UpsI{ZdoMq$ne%1?Pzf(1HCi-6e;5Uohf=v7-k!d``Ys&Vn=d;;i#L$habo+Ng!0s_iD++(X$I3Nm`szFe{x!@x#z*xqR;$xob!Dhy8c(NHkBDEw9ozy)yG(B+ACDx4yW^kyKQQmXEM<dFEtL9G6^70;}1DH8VNG&Dj}xPg%RVu^VH%4vlNv*cFO%x_)N+t`!6e<Os$!q>6#g@q?oC$-B7RtvP9(s9t*u09S$omRuxwm7>-X?x8!)(iz|JFd=L4x#s=UIS$kaAG>zXyyCqh5-YZJgzpJF0)lH58OS4&k<^LNbN?!vsL_Sgf#}$!99;Z1Ec_ZRnAqu2Y>ca^MWw>ylHxmq5oR}IMvMSLF7OX(p!)Ynmql#vbr|xK|cr${uYJ22luhQ8QpmU=t1!Q8Y9++}LQH=A$ftw&J;HU-&oTe#p3WRS=cSpkV6UZB(ZEkaqA4=ZiDZ?WeyJzN!^mK7mNieykg};ZJr_dP~1Ol}8MJZy$|FSUj4TLlS0&Z0w2W#u&yZVEnC|`2QkJS0p&~K9}BeF9Re#$5&N)p{}h5r-~-etwIPiHimIp~F2=d)M4HgV5;&Z?46<6F%J*WM<EDOpDZ`z40YtTN|dJy;=cmS)tLtE}+&N&E4@TD9fD85K+!_W=DApqw%O13?lVU3Y6_Iy)=i#L*Ii3h-={6{oO);=(4H2I$yd{bLSp3hAFK-Vlb=gzgZu1Uqg6iBiHL5=sk|JWCL8@I$1N(-9${g6Vzf{+r4k`$0GsN7P+o_3#G9DL~*YAcN*#Y&LTD$w2Qt<?L-GZS6;VfCPl?;g3{ZKGCT};vAB#!U&`$i{mTAvV<g>FAlPF5hgQ_g5CF}#4BUI6={M_Y|l9WE)KDlyy|@$SX%LKeQ{WgM+Y{E;Cs~Ab-y93N<7?efBc6lTQ6kWZ(}UrIWJJ;iwC$+%rfr}h?AOITEl$nKqn<aTSZ<58He~JJf-(6G+{kDdP)8t0_rtm*jSnzIu&+wljfqRW-LZT1VL%dGY!-6bVmXnyRyJZ5uZ!oFh49_X7GTYxU{Z-bvXQQrFL|?1Q_ijnD?yOXPq#`<-iQm<o14}FOEV1!?nkarWsfa(qdC()H@6!qij)d$JK|GK$$e^VP&F=3DNgn7MoKEP588artr-lYqT`<ZOo;UbJ*ma2yf`QzpxZv6=s_PKKhlzz%ZZRG$?bQ*NN~yeo|CJ(9TlbjY<weTnQ`75=>Ls;`%UBJf&JL>q<dz!UlaD(8nfbJ2-iPTzM>jYWfk^5c4}&@tnIaLI=65{c2SCeIN^vqpOx;SIOtU;DIdL0}Qt44S#dN*SHs)*OCFotGme%XJLXQJ<~CZ_4!ua?j3xf6G0_7R_AvsvaU%k)zZjfu$>5R0Gy~DUb2EhaioUAkGqU;3-5|x;P{M=Fi6jz9$Tdsj3<wDdT|uUUVPDY{*0>?fKVq0k!bJ?8Q_}I?qQl3>s9K8eoRmV0m(6DVIWv_5~Dnk+=cZRGz$(hG&Vy*n1hu@g0B+s&fo>^)>BYC5fj+l1EA}K_1u8Yj*nDjbB)+{Cu2F>^t7cy5o~JeEW$1ZQy)`wu2YSHX>x~S>WvkP|NQO(ezbc?dRZqhuhU-M>L#F)!B^gy-p1HB{^!6mg$8r-z%y^<fYiV+bpkZY-tZq+m0<OSv^z0IHs#3|@~`q+Ii%i?YlO0ix9kf=Y-krZ+7*b0uQ|%e-v1+}#iftdz5-6~VcT+avxCLx2&hQ<zb3)?pd-E;S2W4E(y&aBIdUPQB?tZ|L|K=+uGiY|k4>fP?a(k3$k3W;g?M*+Q7|Zvg`I*nd;h7?2LG%8#pV9uBWn>0K}5WeT>2YnUI|7CwG(WP08ce`b61y1=Lpu7%sPw8TT1WC|3I|-D21a0RsB^gRv}uY0yq|Ueq$a6itbF%%`@W&aKYz_qSja{IHp@l`pLqGDs;2w8c((7d?f`qtg!s`e3X6N<^<dlS(do*bk<6{f6ho?0(RhfFPujJ<%ER$4_Flpl0@4Q0IOPdDw?se-F-Ad4P>5SElJLy2Ss+Hhlh)7EJY2|#TMsJYuha?D8gXqWoV02t_3fXXNepLr9}^%){$##Uw$iLk-q@rUp5aLI8>`aOrX3F%pS$OOMoGxHTJOcUip^ordR>k|A3V~Us8;8QfL<}43GJRFm3!2oLCv!&|NXgMmrB$wOx3ggZ28@pqZrie}kk$OxH>Q>Oeuz)_2l^7kIn`4D&ip2<u$Tco|@tfGKQTZeC0h)c~?CTa&9<#eun2+(EoPhc%3W$NO|ggK55XiaD77PpiBB#-bA|LRVE%cragOg572}t}K>F7z$WWi_)5$ORGk6W{+ac35rqVz8QYU7viA2tqX;U2rPKMVW^Nx7C7Eq97>|(xKnenR1VUcL}lFkL%ZuY9#TG(RByA+vwu4=2Si<NP?pdyL2QLM*HAX9SxrBdks1gB8JF6wT7G#h;$s-t^A)dF)nfMMfQR7o&AIkmdNK?ZzPEKpjYF|&h|H)B^pna4x&cI7l-$j^?7*ILNjkLu%0%f9VCtU%pKsgIz8#+(=b18O_gJa<>*N4+>F|nz5ZU#{9U*f~4Fc4Ih4OS>MkyGV&Fa2oG{7`KV^vk^*u5swcoAH@KK7LgsB|AMaMrjxV^K#FNx95Fj(2UUFwO-ZtY=qL9==r`IyZL!Z<V`ZUvV*0)oXWmKqLHYoFZm}>geR+Okve|@$cnDZ)aH@S1kKE%PRM=ZQ)`(O&7`)EQIwzEAQh?eEL(2Kph`pdgG}^<6+Z(8I&vz^5$hQ*n93mAsI8{oiP(`CZKX;e91l^9p4#nf!x1P$-1tD$&OxE!ttQZNcHkxq5;Q7tJR{Cw_`{cD<Lz-8t>}16roWzKK6LR&mV=(nW2o7+W+R6Yx$`twNfSQyYNV!?OYYg6X1GsiQ(rz>&lj<s$&07#O2v|Hu*V%Z7Lb=vvDYOrJY_)+6kVE10o@coke~&A52}zur)0aKnl{{z^uhWVRLGKJ!`qQz?p)e7=10*4#rIy>E>S)K$uwg^HJ0l)A-Pm5zZX_h>#gQ(iPn|L*pFG75Ny=SA6O!_te<-BC{>~N+ClY1hQClwk*O5_WP_nAWXsmrT;6t`!C+egn|F)mL`Gpa57^~#FcH3;*b^G8VV2jPu>vLh=-y=aSYgolPgIA$x&6B;BTcF&$W*aCwVS+XkluJ<bSizOL7FuW2x{1W!hSkgEod+-7!HZ^}<?F%Z*H2NXjPpW=ts>l#_8EcuhCuMHyMR%l3o<p}zd0k8V}aB%HvSj<U(~NFRbrG;#c*kBy%52vy5>;YR3e+-j&5?7cSH)|JW{nysTkie*4FW8$14cRs^Z_Mtnl>6pW0U+T`xGP{F#FX}dXWMv*r`~YM0vEHK3k&V&|;%Y%m25k}-eR@cQISCouqR*|^-!cg=`s_c4GmseEHiNI-^;HUJNl)`1`C=}ej0zMA^>I=4Nl)n8tU!Q%RwyP-$T-))B}rSO$Wbl(k%Q@q;i__ILoA9}7ZYx7^{O03i~2OzB+`xrs^<sum%oS>9kvwHumy71qZm?1G)D#*QmizJR<1@?-YtWT3;yAD^Twf_X&nj?lr2zHv(%|q4jIDuq;6g(GsL!|-SLHO1v6hLHT($HjsGLYmlr`A${o)Xb~Xb&)yHVW6eNmEMEs|X_0M-v5*Po5Rn>d#P<2_nQeT2OP@YNo_>7aBr@DZi5U?Q7t*3pPXaaDEXChBO(T9Z#7D?zvSm0D`P5!u$d(T-ggZP)#wMgbGA)f-*80gLNLw#4{LhF6T7%{KM8<^lYli?;+HSssf)`;MPPSSPrMq4r6u&^A+ZhrZ2oHa8(O|(2oHzc$I4y;ql&q}cZiM?E8*dQr6PP0@D==qJRkhwoom9}g+p-}b4r8o49<4EKEeeH((_XWR|H(Vd={OP+*9@W6g+UCdCQ-&B|Uczs)1`4hYJreS>Zy5zRSlQ=HoAFxCU?USo_Qfv`I8|J6uCk?TSWJaZ!We5_^}8e=zbkd{EecMg?U7&L{xp=u#1KWbZVvH7blwY?#=+P%EclmNyL$JjUgD-mP?pBnwn?sxT7xd}^&L64XguR;2XO54B)Kvf>)830K9r^$c5<iTU>FGmJU#*zIc}5GBe&S&^RE6`WSfP#W-%p4flgvsx5CN@{=Uq(%kpcUJhK-3=F+ymHWV~E3VYi{;n_PHka~*0QXa5}lUMv*&;en#J2idb<E&=4wKgFYg79P)B7XbZUk)&Sfqj(H3|te`-)#AL0miybH9z1<EY#|ygYh6BYp&G&L#L=+4+?fj!yJs*SoLjOg74+7r%bOEJTZCYq8UmlYD(B6;&hN+&){ebW|&^;fD-vF!Gw3CzGyLchIIm?VR}$~>4ai7_UhIu5<YA`csa*Pmo23*Qmmu{7rWwjE$|MsK8TeSA#HG+TD$NSw4<c8I-zh4yJ0GK2=&M)6?r}S^1HU97T$9}8U@mTn`~t)6<R(f;zz;9a=CEsB@2XJem*Q67_=@YZu+ry6i=qu_E9`Hvv<QW{K!Foy0BlJ7P!M}Qc}|bTd<~7Qvlp%eQH<Onmt?~BPO_a;$wqcrUGYT7iJ;chgBQcGZmsHQ$UqQ9s0=USPx-tXe1+{oo=w(r$K978Ex?lfP`e-)9NX~WtvsyhsdyQt3!vn91KWA)0J+HxW;lf6V26e_g)kQ%>SJM2G2O?cx|=;=UAL3cIKM<E2+(#oTSZBrX?-*Oc7#QK8*%4>$d+Tf8)mjl*}@QAI-=E@gjZ!QDBIw3MNDUP3c$DMr(pl9HFEbiaE%D57oX*J-u?tDzUeQUY{x!QID>GV-#I>SMu=~-!(%iJi~vwiLp-@K>}dGka>yVyMybbkdKAn0)8?Tnj$h`1z&>(lNl8E{3K_5&|yki?trQx22B4XucOshDYFi)_3j$R&~x~E=rs^27;^ISRd|+0|Mns?r(lysgFP9FM2<5Aq1y*OP<FJkx~S|^5;%KJ2a3}Jm^4Zj@FiOp`fsrQht5PNm|~P%+YUkRx2q@c*oJ8p?lTdxYtZ;gbj`i#GEEdPFQa1@Zm^x^b{TtzL;(lH;0VjvD3DIs$ThSLT-3mT7Kii}@@0;9#4FbSZ2&0GaW+x}mN9eI8#qZPzRN9lpdExN<LPGqo&JY#Uu(F}GW_W~-TL@kvDNmv{g@_!gEgWDC;jqtFqe!j(!6~z{@)_IHG#L3!z*23y6W<Ad5~CwfW?Az_icq|6C#hp^tjU1R~$LgOn(^;YMY!#282L|qfH}BWq%iHEFx(H+C2+{B`1D2aC&6SHP}Hg;{gf3JP!~<jsafLBnd7r5)|j1&!zN*^Mng+qf=P~N!^Z6PZ0t^pqitx%aj*eQ7jxMDmh2$WO*!klO+_ajx0exy0e$FUqZl>c_=S0=AIayR@Yn6O_vT6L>F$Zu44#)-K6gy@=i~Q#AU0jq0f|R0W|&b2>cGL$PIn}r6&_abrc1h+KHI+>W&fX%ERZTX9Zl{p~6db?Y>KwgD|p;D~C=n=Aj#>V!Vi88$*+LJ297{CXoM$`k<hmaH*K69xIz=d{?KOabd^jP_b(Bh$hk?AdZ#q8>2t-1^cp4j51H8j81giY<ataH(Z3W8=FB#t8Yq7(V<CO4T5TzK!o`IUTJe0*}RKhd@0;v1csoKo~Ihxyg1}F7{6??6!Q!1toHV`ia7gj4-qn*qYyDW;H+t|RoOv)fY&-{ZIt6A93WCjc-oaHdknA@LcVlnhAXh5EZb2+j+o9TG}0_)Rj3IruBX{Rud>2Cl(Eflk^T|OE|RbZPTWzdY)pJIHull4)q6C52>{hV2e?2HQx1C0iriVX%gI@30ES?3)6v+jBN=~Nw#^^K2Ip-t6Ob?$oiq0S^)Bdlz@YHC>#j`&Jqo_vCcnB<^E#4nia)rjWO^-e_QO$AAKzG0=Vvmq$iv{yDbsP)b26L1cJgn@Ip^{%SA$dUTUP4&Z5L%_24HtG{Kkx818e9M&Mz&ECa-;S?a4K$a5N~z8O?Hhj~_CpP0zMn2}>BJv0^a;n(Gf5)5QtGbk~MM)~E0BbG^f2Ac;l_zr}zkPI<jr`C31me+&@iD}s3C{MawP{8HQz)smfJd$>UFp=q<NHO6=`CI$s<ChNNe;H;$(Bwzpe0=`|Ke%d)|yvx^;Fc4o);|iqYE4%<vks`Jo+(c$G)+shLgzr0aaQ|>cl8Zp`fjvMq-ZOUM%X+|i$H`Pcedd9qpi&v~+?KUlNstJPT}Pa>QWvBIogt-53?lrJ;+nm=ecKvmKznZ(y@J_Ij+f7G>{Qdjve6l!cw1pG=F_ysKI*WiyNb*`;1ikD9#H6*?55XDpu1djU~4RU#&xF6U8;IaOO1)o(&}j)HV_x0naWD8|KBY(y$*lm7!ZxaTe<9@S%m@9kmuM&XY(!XQqMTqCT1B*8cOTwKky9|Z0lLSC3j7~-hQn3NL;p)WxoXXl-NlsX6}QtFBA)vO-31B>}~$MtVbwQJn!e5i9-`Kak6-ov#6pSfMNC9Dw$2o5mYuH9^`u}<sDlRsvrLee-p9lg}O%Eu)PZ%f!2%#*8i%fn3(@r718sVgXPV4>;z<B9PlSyr4J->yltFJ>iZ*c<)HgN65uIdj^HY`qinM#!2#8Lv*{usJ0bVIt1~+t-K@=6)cb5e^XRm0`zi||`QB8bKAQD@0V2J%i#4rQgHS*u&8_t>sg#_^F^W`NbgZ^>;~)w00_icTLCpPCwmtgyFTGV=o-Jb?TjY@3_*Di#g|kZns@ylH<%rzM;GD_%0W0A$Zvh&Qdf49k<}B$WKA1)#UkJbIcpZ+%CUXB^xxF`JgHfTCINqf==RxsOg5<EbF5HtygZ{~es>%9>upKz&RC9FSF#tFPj-wDxql9;qldsgT{FTUV2^>Z}6gQviN1l}xF%B1ovx^~HIVoa}k{}NKek1-VIu@yZ2MY%cl<lkb$WqrQV@2z#*n`)Hh%r7RjOmMCESz0lewiR*K&w-2yl#CF5urQ*I#t=AIi!|u(o3RYIP8BWZ6PLBADtZlVF7F0&%T3FdJiuY(Xs-7ITsH6Dk(}$g*O{Xyhx#Z*Nv+Xs-tW^DZYh^0_C;b_lv??P!PcsQf!aGNgmof=2#y%_SOjp)8#2HZlw<_2bqh7J*R*76aaFRn41F>!$=hHYlN8>0;fDuh9O`j>cc=AB8J{AjM~03VlGyh8cKJXpAhz@(OroX&EVg4kiT1K$?x?XQu*Fu<Q044u3)KRnjL{$tqdF`fJjdyt}1z;D<}nU@zgkF`nz^PSG6qYTG)yZoKVXUNI#Bzhb&kS5}K}J1T8W8_nBpHl3$%SjFmsU0lrAU>DCEY->Jd9#ZQ1NIyMsH_lGFA%1H@2LA>Q67cY})g*VdiaG8gY=sf*=a(0iNK`%uorlNVkD#<b_-a-Ieye6x6fytR3C#5h0QDKH>2J81#ZKTl5Y$LSYi6ve-z?9aqXS&kc)ZKieBvv2|GuVb0OeU4d5xW{l%HlHfzmi>CT8738;DFW2yier7IRI(AAWM8%W}&l9-u*j{)Wn!p0gtjB<+M1ua?#n_{b?vk=W}CSq0YxD5#DM`djzq>lv03G!57>7>r-C-gXVq8I94W3wo*L6A}HkbZsv`D?*wGA>FTX6rrjSNDybM$`}dRJ6k?6C&f9*1S2BbhoftH|1k#bi(QPWv8b)xU#32F#tY{=DM{*SF#z{|siRNx!yLQZsAQ=XYzN;XgjA$H)ZwR9NYKG4!Y6kB>aA=g09-k7@NL1TfP+f~>S&RnpE)Rx_Qf{~V>Zk#xadv=$$7iExvfI2-23E`jmS~%RS-k$g(aLLMsS*^-3KzODj`wNLU&8wc1MkA6(RHn#j^W%;uhC#91>j!f>&jp|An1rMn;!8M8*l2^Wq7vx=<S(2j3zvV_{t|1n`Q(8^+jOU<6bTu{x~@=?%{dl+jl2%+iEDLML0WVgr;~NKB@=)OLN~*j)h38GdYk)5>T@^7JdHG9pJ1vywp?aqMF$Sx<N56DWh+8rNQpbbU?9poT2I8nRE04b=I~95HUMJGnZJ^GnYeKmX;?Y*w&N(KgaCbte8v<cs*I{HSpM2n1ZC8%d>B8e5I{yuEP)?>s5>$r#oUE_rf6tQ|PVJ#7I&I8884fKG=8VAYL++v+Dq6zb=My<c!lR=vf_qdy+?LeQg~u)9r|u<&nHBpi70OCDXq%GVESiy&Jn%aIYRWl*jyd=JtCS?9~<PA{j>$s0MGYO(7uF#+^F8kFt^yc}+4Ofq(F2B6CNz8Nc9bno=7`^~D9u>8#M0(gGN2Js_P;jum1Ef)0~<OP}tD`F{2;e&QRMOVgvAd-;t=20TMH8lowFOSa_L!F#(=-r0mm0%{t36m@0q#L#a5>jYNOm2FA<7E%Gw5bJrbX7`K__H9x0pw#@%G*Et2TQR$vHGDS>(Xmr63*VxrH*epJB0Nwu^WzToS?~I8FfiQAm`{OHTOy_`eJ>itVY)bkrD2-QQf@@~^uwcx)rMA^nn&ScaX65P9{|=$YrOZQu+l{(Hm;}KRTe@^e>ZzCLA0pYtRdtGYXofqj4X;P=reYh`mrH0ml}UIx!r#POOg?{Nko*U@KD#nOjo60#^<nGA@chIN{6(p5;L*9`QROIm9|XBh5@5S<%6)SXOz*o@8p-PPCoCa?Ij>Q^aSn-cn8VvEerv0nKtb6G>~e3wWK+qikvosE2#d_1rvH+az?2LU%5J3=Y$q&)c*3Fxv3}&n&WT3nZzeL5F2X6ixt$dJ=J$p5PGH{)m5Dafz3v@$#tMkdlI9hvsW?R;2eg%SOEk-1o4fYwF9jLih1}86Jydh=YP7Wkx|Z&iOY={`s5M4Dpqd8x*}%mE`*D0YFW9)Cm46wv<+N<2n5d+>S<-UeFBl;08yb`FLhl-2wiDzj1fCrOdu)NSg8RQk;#~FEeLFsiM&_@p85Io)U*RzQLA4co2fV*E4t>!Ya}ShR@(y~-)XwU0o5hi<BxD|(LzCmqp0%DE}w`GjjtL=DTN8J1*<TSd6l$uhW%+SKt`-E8WGhe!4SHa{4^=Ifk)xryur6kSZL1tktm~pUchyGlaq0&U?}NciSbzM1T(VWM&(&Wp&19<v0XN`9g78pU1|=J^~*z&_ivCV+&Sh3XcS$Sw6B3&meG4Qh5ptWqEifxv;67SVWXD=Yh?Bm$mLrzcpSHz1|l_I2cxeyz04jk-x{#s+ZivldNXTR;Gag1`PZhnrq_Pd)mEiI2)D27s!=)%&E(@~OD5^EV9Ut5Cf6d7^4gv(5>y>qY#Nh}u0?9aCpA%L1NhB;o9RtUW6x2lHFAgUT)Gi-L|h4GjFb2Uarbp*d~ogyH(&;FAETgSVWRiX(NPQpC&A&VtE2;jWZ#yL4{ubwKIkC?u{r&~!&`|}Y>^ZrrNc0<q>x+Gm)b;f-oPMrem_6<xx~b4M|dM-*3k&2`{Y0?xP*Li3@zZg*IrA`UVP$h9;LGLfNaQN#>V?6gWvGVY}sx~=!t9}?jr^?*0~HMeHHC0<%TUY0!k5?v};SO8ab>~13&rjz0i*fH7Kx&gL{NwL@5XYxHR{vRcLlbr~VOp*z5H$?ADA|htW2~)5Dnr)x*x9l=z3^JG&h@I`>s?S0#!W!LOyd!7$v>cymKg7?MR&$!17kIUPlqU7y}!hms6dopYYZG^aePofwjAxh>B$RXyUY-9`)^PxX%^m0B90alsvlH4eM20p9<=gl*L+G<S*9sZ)MOE-P<m!dY{FpZc<XHO#8k>P}vkJfI!2mZCOHJ{0tP#|*aOrCB2mg@oRHEMG8jlNi5L8o`w3*~^bNQ$I(bFOO<DWZ(vt5U$V_Ik2o|d%z_}LKT~A2I9yQ4UsuKvQaQnlI*^cQAj(weFPFYS8k59M+UAnef0>MlEt}2W0@OFI2VOnIr<2heWQWyD}v4%zZdLhgACq-@tWp6E43U*ztEgX3|&-N4^D{Gq7{)649x)=4<8sw!x2z0XGwLGO#y^^w=1%7Gl+0FNW@q3;zm#W>djp%S%v7@>+sR<(fGbd0vcFYCKHTxsJmNeJipS+zT%T~mA>u7v))K2y2q32VVC|PNV;taj)XpgRVazVO%7?HlEWQUO>hQCswV@{JYAx52$E54MZ9dx<QRmJwRLIa3K9y)h&#|O^F)C%=1>Ywn6INDGjA<ybV8bRj+*wMQELmLSMw8gqN=l8rzW*~O%=2|Nmx#gk5!X(o>{x_5+Ky!`$17W-o35i-3}%<9Tg*zS5Y<7qEx+S10>K#rV2ZN^L?$7Powe1s-OqBxy#&JR#jBq$PCT*fPQ@Jnuk|Uyp8hY!0}y;{p7;1Y!^mP_+=%%i0&-Ss1Dj0HyBuKLb}~L3B{S;2%Q!~<XV`a%Y-ceLb?qx5%9jyhCB@RACQ_>kHcOIq|2?*aD+JAv)J-<pSukrj3;!x7)mx8<u)LT)(6BHnC7CWRuI(VpvK1-d@SRqSy=NME5gEEUgZ!?w>*ZRbwW42B=;hgUR*SORMEUcLP6e50sFY_REVFnAgia@o!nRr20v2Y*nwqHo`;EU8lbEsjPbKxx7JH5DR<;0B3K%FY&Sq4@cnk;k2_T(z>*`U?o3I_cM5+X+V(k=lIimE#-V`jhpq&2r+O-}Zqbm*J5$M%>b?gpsS(_DJR*#qpy}G(xRi+hnbIr;iY(H`A;2!ym<g0Eq3UmT!_bW>v!O{vzm94$htjqwG--hooI!|D&miWP4HyYhFd7t1ILV!4kvI=N_;V(lVTNc+kp+(lO~O`2S2?c{VTza62XgeXk>LAJ+K|B~EoFw-;ObhOVyG*x0QApU++Wnea5Jk?&^h#x`2yqllZjHnQx2X_8uXt{Ux>N%nNv3;kk_R^WLEW?zRSgO3LDDzFC=t(O(0NZO5bdKi{%+gw+=oi!{W%Ie!wKd+3=7w14+20JMf3c#ex6~*LQtAh@whn)(~`2NCsCf`($MNSp$dNv)Dv%wCfO}!Ur}kM#b>4TK+Dr+}0Yt^C|kG85kT%zdvP%z?%mt$(&Z@6@%5~OoD$yak?N(#R1!>fXn8I0kpu0<~L9w6ijJgm9KunZl<qa`j(|!h6+u9ruR`wb;NT1$}vm)=fp%+KFs>md^6|^<$5Uy&3>ohdTWm@JDRofutckn0Xr61?sJ$V+~|LH30Nv0-!Qyme6ZGwz?6$*I>R}~at+aP0<!Gszloe$qPc<X-$cwBIVVELTqsHeQ^G7eb&qjf<pbCaDa03GZapVf^w)BfW5v*XvVzG<K9wowWPjaczLCF7U@|FeNvm=n=LuN<upCj@L2g{X8UBfUSxD2e<*mFFu-7q^{y<f*X?9Yx*GrU@xZ2;D!6c!Z-+?*d$~n8JxWYKQjLAXCj^$Zs)MK^W{3R;GC_sy3CoNg{py<1iCpc@y8a*{20#}(UxSnpNTZm!wWiVV@du!ED6j#uDVt-+-t0VqD5h|ilopr#?dT5uwUgIstdDwxYu@AA8A`S>uQcgMbJYB%=&rDQoqU!9<eCMRIn<>OtZ@-|GCtNrdY(&)@)|gu-0l|61tt-(5KLmP0_o#c@P(UH+)(j;iB@H|DkJ}m5ojW)@dt+z?LxZPJCUhhcdiaG$H1NT$&q<kIWU}1*!O}HJ=bZTjkW(uoSki>iJN4(~yjw|n6zaY};FG$?0kKl_==-@Ob!}9+0q<YI3t^wy5Cf&q23K}LprpaK2r?jS(<B^Mm7aIaF$1@y4fj7DWec0_gIeZ02+R#9JTqx9dSoD)8^(U}HvDEm)qVX-LcNG*V%q7V<+)tTB<339*?qD!rl!cnl2h&>jpdHGI9&ftlZ)7j<Qa{kR)Tf(tp#549=23)$8#^UXbhgnzwIjSBT*;!`~B_#Xph8CGigWO+c$UeO5pj43`T6+^vawJg{m`g;a%;;_*W?&A$2bI;_05dE)%HRXzbpSfB|O3_BOqfJDRmy$~4VYC}Fx+;7?kiHFy(C%ru*7m6j<Q8*}$`whH<qVnwcA#CL#aS5^D)3FsxTv8V<NhHsq&ss0NzF584-l{?~}BF>vqOXZcE;Oo-J^E1e*T?q`ivyV&}VIv}sFfdYG>MtsztD>Aeg)DIJDOlPTd3fFVem?7kO!ei@dj~l`G&PK-ySLtRUccy~tMhY>TQ#ZhWsXkF7sDWJ*dbi;Za0i)fE3p5V5KVKTuyQCgk&p0aIX^s|6(2ykXY)A6IU);1_B6t$z(Kp@g;a}4@dYNziuCn`dqm-V)sON7la`k6N^)f!svRniq0gz-gwL(?_&WZsnIhAPelL4+L*}Obfi~0T!d_Dbj|=++uOBY;IW%hDs4_C#U*@br&4iHqG4SF{ttw(kZ=xe4P4n}ij9mF$-`4%BI$R1dqZ$ik1U%(H#`c}ZcN0z&rE;<+hQN4MS#RdyMY>cmJ4*W7$6O&VuI5uQ?ktuQo8+A2a9}Eh`MRBjb}}k!u=_J9RGjopf}<mMQ%;F3O3^3!9@m|P0Gc=3$$e-@oU2-&~%7zKP9ESRf4GQGL`JNfJ!(nKuZNQBAF1U#)KOc3PN-MyMh6&cBJcc<YUa7vH}31n_eeGV@Cej8DXqJ|HeNzSp`fzzW-(Gt=3yKgU!u3hi&Bq6kTA?L3Ug&A#3g_tYVRE2)FFLBpjXW)TVCA*~fIWbT8`Z0+E(cn51^lpG)*hihVQhG%v<NL}KSzSkA%7*U2>YnxbHPp(YA`Ft5*@Kws2R0Hb2Eyx9ghQ9!r^`FR3F&s)GkjG9Q8D6K998t03#qPme6uN>Bl`hwJ8+?}H`e!zG1Yq2>Yyj)t7z6|0*wBcOMGLTux%1-q^0U#q8)+fOO)K<o0T9q%2BvfYLhTdKBx<T@&!;<_lwi-1*j7~B<##IO~qv+uVW$UNIbsQD)^|GvO%Nnqvw}s(Rj>taCwDnvSB9(pw=FYZy2zddvv;9N@K?8!xAx^aao@nVuXcOwgZzL>`bSmS>DNxijYMfb<EQF7MJYcK>gcq&{oQNKM1hOC965UQ1PAoApTTUa=jA^0B)HpaU2NwX84}gjL2P+SLdpRBPR$w~Y2c~(p-%YVfC3004sW7d{OE@9gYDa>j;G<l~cc?&nMXJhX{>wMXaS4o6vbH}Hs2~(;dJ#aDg&}Ps{u?4nmwx+T*28SS3T3~u)i|V{bCekj@SNR>AMLI9&U-2xEGLa_B+#}wO#d;TF49IhLkg--1?xFVV_NwguYOQk&m<oyqRr_W=jTt`5e&MqYOjcE@$K0N^yBMYcUkJ*Jb%RR74cYQEyu@(>Vc%BSGsYjiQ6}^5w$2Tjn+d3i4B!OI8@a`2u?_<zqGF<zxm?-J_ETLg4feHUsX&*bTalF44ckp|Btp%j!gnkXc(45KvJWbZ%mELc}Q&+=-@SxL-e(#xoi~ApBeUwkX}!3N)m1QfOOC_YW_j@IS=gu4AweY0g(?3h<{QD6ADC#+G|24KYa?mYm$A!2A<+?v<s-e%apk=YvOef9K^qgsW0Hv4r$o!=RJv0;M;(tIHDk?srF4%DaGqMCBPnrq0^7t^rm3uXm5e8T8h<SOBfml%ZnT+#DZHD^K6H)U<Rii&&?K?%X$3>zW4IO&ljo7bUMMLNgH{oki3=Q;9SGj!^t3}B_qS^WBN>!#1F=1A5X_Drr1vWSt2{oAu~;B;5dWrfB0Kl_EpsvQ|G|SodX*_Y{vVW!=rKkhwlt+z$&G5f71j1{;QoGN2&@m&uCx~N+z2R(lvs)cMyHMRmcZ+0BB`k&_IaF<|MvUlOWCn(S^`MYOndYfh)}>493x6xv=WrH9m12kQ8nF$iVfN1==A?c;U=;1{CWH9TpW8ZcNvEW7S*ysF)oiQ<#+XU(RiA_GumrAqj$36xE(uQZfRCLfB3=3IfYU&EbMRmI%Lw%zKJOSxQu%WDz6sK-)A>=m+QlGO~pB{TeQiQ+5SQKQ6sFR%q<g;##OIMfTZP9d%8*>kLGSrZaXrpleLg&(C_vrt;Qfxr8H+H$1Xjo-FYdHw$WK{#aX+66Caog;0d=Jr{9#)zqCQ--0)Xij8a(e9y$NOSFs(-H6Vj3hi|aDM_j!Q(7O#B-fFw?uIig`acrklZo>TIx!xIn?Q6DAN$gg(O&9n|3QD<G0Dv$Eh^+LED?7%-d8M-0F+|`tEMS#wwXyB%I4C%u`A(g0)Q_y!-WWqU(7}F6Ci{;>srDBu`lO-k!>pm>LXE0sz#V58g6HX!<;=s6he&oD^^4Je>xkn{O16{;MBl_Qe;dX7vS4gXkwOa64mF<L~kqT8NI?d!huN8*N?0_J<0Yor}MUJ!DrO^>Am~($Rwtld2%x8F~VykZAJgyB8CX)D3k{Ey_qrj_@kHJj=%!?Bd5}9z`IXt4+?4mx;@?XTxS93UaSG<^0{lnqDmGq0bA!TBtO54?l}iJ;2uTi=}BG?_}Df-7@DwAF25I#=01K@=KD=_DfLiKh5K=+cl{Q<MJ8_^?xnL5`J}gxoDD65L_jnsp6ca<MY@bF9GP@2$!mj^bs{$tm<MR--a{tW^a@gTEh1znLdMC2mD_W?`Er?h1b|O}l`s0faf`l{X1Ea{k-Y2nsu_=0-~rq5x1`dDP{Vo7*bt}+D?s}Yd%Vg8oOo|tEok0#Y9)<?vY)dtE!~M@mxKTf(PH}^jG(v!CU>UBjeD|!G(j`iuu;vEC4pEKotG!RR2*g*BD%mC`;r-tJJ@zH+3z_4dx0Wv0A(6zS}So<cf5C~&AwW>EPu+83qW4Rk&VOL8N3G6a({67xTklEjO$08<rrpqk^|XQJ>|``kurH?zh}1h!@VcIVFb&)Nnu+nhLj^M`7a_p$0=%~xjH0xTo?V0&bH2$ou5u~+VgBvj{fDHJ)Ls3n(JWQjy7F^dTyy17{zkThlupSv@HN}GWWP-(9Df%W*}s?x|s4wFo6WAVvYRhPce%_u!3$yZ~L90&Dap%!H>AB98yp^!wv5&)@Wrq%QqTgqmX%n9In6CfGU*E$M^$q@`P>d>k#FnJ1MOi2RUQFD$MfFzCsgQ4_n$s(;&Tq--h*g!=sFnUtU2!=ps8{0U9Fcc)|Y1w8Q@zCNaPWpQ7qE5(gtC{KK9_M7VN(e_S~|i${WhtMN2|<4j-ARD=UBuaa@ceGMQ7W7M7~=VbXhC?%!#p+t#okjJxclY3I3L~2olnBqnj*qGH7sxinWbpNd)Tu;{P5SytrEetJ%Vw3pozHaU?Y?4yvA#h->D>a9psGrm{kMVsmaOT(F{`)i8sYwph32~7o9SW&{(xgQag-rlhM$07T(XDElP@liTr@yGU{NZ7WNq<DIel`Bf^#0i@gmfz`8~EK9^M?SU9)FGkyTpu<K|MRrhHX2hYj^MP-eCFLF6@j7{J=K~bkF{!hEpKG5_E*%nXt8h3Dt9~i=#)sH|vQsV@rpR8uL5)D3UT5Ow(wl3Nu$~5#Z5XSyJ4k@1srt4}b5s<^Ux1xw})h18}Zm{U+NGa#mV|Jf-qw;ci{IbF8M8n9=;Tm~Vz*{w1Js%d?I`2RkXM$QlNu7%@VtvEYJsd1$bNlCoUkCYoCZ#DFMkVG%J<uE=W_kMn{dvclz@G?Z^R`+Du3(p=$a<oRKP^1iO%S$RTIJ#nop#x^@ne-)d=U4jB5ohRjHrlTg814DgkV_I@Mau6oL0YF3xh+xu<DXgUE5MnhRUuK2VY2N0lP7J6)z}*SYpV~{jff`yy9wf`}fqif>pbPL~XAf4W{XCy4@J_d&)zNi9-LJ&R7sWWvHjVc7z;PPuI+dn#A1sWlV(?`FK1yV5=beC$LM3pV?|%g|U0DAIf!L8exw6~7GF6RW1BS0-@`5XmZP$XO$dKa9azL%M)WpSpkt^cvs=-`8<1G7Z`Jy^59;*<CZM7ZRJ%;G1J{GUy{-W2ML-(gb@}CSEVKZ|w&W^)TkVkDS;+}J*F$>~?k}g(Xd2Mh&NNKV5FZKz(SqvK`{bIJEz^+<T$7@IenJUfZpe_yiwhabE9=!O9BSu=IpzU7KPWvOyBdx^{Mb>yTUP$u3q{8XJ*iY`D47!hv=Y5GtJuhN@HJlD2x>6U!C7o*Z+p+dI$|=BN^$tCq+GZ()xU@k*49rdW$4jY@f;t<9=`~~vWT|Q<xNONXnjllDfxKs!7W$|jFk?IsnVh7Z5Mnj1I6wz0pKJpoVWJR$2Z~*PKA>94JCnM&RS19O$|cnwTniouDiAwN746e800&6V@a#L-4pdP&4MtZ#mZx;)iLg|6Ls*h98j}0L(rcH8(c~QpU4SnMTFBZl1i76wmXoiHiI|xkp<C*N+zWxa!A#!~2sU{2>pjfpS?FUxEg&7{C&53f1W<j>#7+ue_$x)Cx7ZBY?#$!a3?Ui9d9xS<p+9b~Yr7yl(GRzeb>p6J7Y-DMoICrWn6t$OsA<wS<3lfl#Tk$dO~g3H+X4FGXqH^Ex<{8J_i5n>O2V^ZlCjwARMmIbUKYkx&DJ|Mtfz2^9$^CWIfr11*sUs|$ysZRMYTAYQ4v=gjLS^fWp4@V6zTyz9kNP4sj5po;13cLeCYYICIm^pNl~nfrp!MKjW)pNhCmz4!HwAj0niXt$5^yXvlr%rz~%#tgGdh-YoLBWB}$m&9`eRuOkqIUMsKftZ0xC^5+lf$fy64p_dTAYJZR0yP2f%e&{<kHs5tXt?Z6@`k-mOUZ08fQs4_$+dts0a8QBp6^dF7v7h*U1`P2QC6XjY(gdv=kM<aCK#+{<FPlW)4`(5)pv(LF8pGd%?p$WgsQL_g@_)M>nu^t_>KcRV-q?4AT;1HLQ#U6SXr_rFyh|l<z;RACP_EkMkbD?PS1P!xbPf?CP5UmK&mKOZ87UutVQpdTYKL{jE*GF_WI8b9Z2d}7}Q!-F}pUjTQAFYD;g7>^>ZWtHE(O7)VDe=gF@ewQ~+bhJs>%4oV2b2{O8g{oDkWO`N<)b9d^>i^!ZK6g~(2u=?Z)}wa^&Hm!lBBhm9-INZP|J9{WTUX#`%EK2EcE!1GXo%u*)M?ZYIFsrCI<S<t9Ga=3rE&z{=#iyg4?0_F!Ceb55S0;$8@et<(lVW?C^9{K36KAMh7QWqW>AZ`)*e~{0x|+PTPTzJih3Ui{`aLACt6l2`$4t55mZUIKkbSQw8k-BwZ%CkbXbqJ{Zlm3`U=EIP5{=VUy`Gy^2$L?M=yOFQ?TeFBOtCGL^y{N{mI;t(!u}SLp=gBBnv30NB_R-YUcc^LbKSHF;U-^dA7)4~k6iZb}XLtzgUUTze>apK@v&)*1DJBjZG-cJWZXu@@J{R#&mx-S#)m_8tHFZ~KJ=%)1CZWtzI0ieCyA0!?qP#(^5+aj|xm@t)q64x0gs2eyO(Sgac&W1PdCFX}aY&#n`Ng5P?grY9_db8q2UWvY>MiFNvUtt~7cx6}=>l%|28gtHw+$R(J;RLf}gX%dlI;{kj%?xUZ&PKYZt&o@##DH+HKk#b7JK%(*-e8dU|D~-u1m&PrH*B$n4@4=dgvYN${68K5Gq-I;!qs0xd=y^Rb?I9<V1a6mvbc8Fl0N4CUI}H3r|4_>|H{YGJE9hD-<BtsV2rM{Yuk@>sG^N@{4H-le3RajQRC}chH=IDd-Sj}IA?Not7OKZs!S`j3Q_qmqV!!)&7gW}Wjpv*<R!6mgRa*lE9<WxNsfYC!`mZSr%?UGuw0ygdSXHr7Y_evsnEHri;wxI_0|)*$%Q{}?U&Md{w4zPKZJ;WFY{GX_xzGu*oxz3n;w3`$stn7Ik6{jto4;Qstc7itWkX)Jsno~T<6ue1I@N4Io~(XMbs2^s9=E@HRpL8|eCb~JPGbr1I1Zr%bH8rwAvY3#;LU}s54>N8Jh<INl72{10!i#TNItL3Q*vod7IEh+p~-lT;ZgsL^%N=YNVi@%X}>TYS3B@!y^H{NM6|dVJOAi$Z|8*&chG=$E|3oH!JG^qZ1*3@s3R#(Q8(m5?ENwMl?Sh!S0S`hnqF`$KiJ?Wx%5aV*%U({Z^<wMAv!`>ANM4k{#cBqWP=2cu90y`N6!D;bU7B&VSW;4)b*P4`a=-hNWoff$l$mfJ=v00x!Fq0`>_W$Z@%Kqz7ynLzU$E6xOK>99XQ{Aa88-qA(ABR)+<h_b_S)(|JArmJ7qsLu7j0uH77I2a%5nA2ggFoAR1aNH{`FgINfv$93lc{vQdr)a6Ya_>Q>-Pb2>#97zvyIdCi9)Y{^hN{Eq>Gh7`yaymHJ%!Gj1lCet%hr?Vo-tYZKYIm&`c9^(vMr7VXZvL1x_^gSX;j5!fE9QQc>F)kGU{iozXx=t%-98f+g1W78j7wFrM=O(S`O%$Tm{H3`KodiV(8CNc9?)EWzUjXi4x=aCr*&g9r8KA~FDLZiGG}z?{)m<7eK*q{9^wIL=Ghrl#8Gh);l;K0zDv((#(s4PuMjf#eM<6+L0+ZnBQOxU<cF7aV!=*Wa6ZxrMJLiNJ(g#k9jE+swgr<D`#2;Hs5kJbabTt!E-g<R?JGdL6yAE2k-E#Dmz>3HQ3vwmi?gY1NKXp#ojRK;SD0mMJ5x=a-Pm(6run9e|0<+Ritt|$IfL!8tDKTK@lxD<$Xr7^ub|ab1;B#-t6e97B!1kg(I<2t$sjpr5uG{bq5)Dn3(g`74GHq_%FisnJFmQ={fkz#HXQ}~$M0+Jg@~d0R{C=%1HoAaq3U=rrJqzN_gIDul4fSGy0X+N4AKL*14ASmVtMJM<BOpuJA+FbtE~+Dt-vL78H?A&Iu4^~QhYkIPDITDT7i2EaAdg2rGC@H&%J^O~CBP~=jauep&CKIOt5C~^k#9wn+2otF*91=a%~P@gDOuiCjUk1=1ZQPrCwZT|(8b8C{c`OulF|Cu4TXIQJpPbz!p~B)GAf9@AiPGwvawOH^}DJKF2NI!@^lR!u!gv37i`vov-~=v()+ea%hlRFNq~s{9RX_HP+JBtMIk!hZw!6xqS%4;vE1lY^8qleYQu!Q?Cu<|X6(O^$bvAzaMZq(X&RcLeJ%#foq7mY)ktaLqP%jaA>eZ&dB(39Se%qJ49&tbrQYGRfV>peX04FH1_iwxu!eR6WcecuP{B{<LK;XxSA7`(^rz=ZbQuJ8fTif-kp7<*#bptFfK3`p6Qb=EK?5!Cs2>OBt+P*YPyP(fz63iPdlkBq;s8z^Daw^}2vi!gBpd*&?-m4>NleAN(#Qc}Acb9moC3f4P7*sXH0*7Ltpb;9#=;65<tAxW$HGA<b^%`z;YdU`UIkI4>hu^i>Z%B1|ChqmaWGSWHmO`PLHN{d9S^Ndi^a8J=WvQ(E57j}lv-Sez*ZK6ba`=8z?oxTdFO0H{Lks*Vft0+i@>E{Kf%;3pin1)zjhwgUU%j+vV;QeD3g_R{v9gFXgT42xw`s^tAR<-BEB%SW=;m>RxS<fb8dBfLo8kJGZZ3pJrU;is-kuk0Q|j&Xw?BYr>Ml~+=Dbcv%(Jfab%x*nkOU_6ci5{snJj%Y(N)>k<eS*8{y&HZicba;P#5Ib=L4QylLDj<I(wbOYG|@BJo0m1!M?)bh89&Mq2*BiK@H(%Kh(JKvXryz=v&N12i&nNSp{Zw?(*=Z@*k4Fp%-{Jur|N_Jy|b)S!|XjEEHyo%_F0*y=*qgJLRAwSqS?Zg(+=fe$jlKu$>M!lVv(Rs$C?;l;1naxE^8?`46`cwM0^k0s|TOQ)QTKovkz^jh1MpQVmoxQCe~jGV?k*{@yZA#Wrcd%ellJO9~x>fR)(eYhB)L;1@v=*)dZx1xkaEcl4t4x~iWU_W27I;4fU1>wvdhSh9B2$cxa5SrF}bY;4C)6RF?E<rkLIDNxairAXqlA4lB^6(}p*zX&*-l@7Q2uEAEt9KCl?_a{auWn8?KuB~+r5Nb7c~)D$VTLM@G$&Voe}5iljO8aCK&<vKKIzH-W<<K$1#9MIi;!I}E_T@5?ZK`6`z=Gl@EtAIC}Ly=WgZAb+&JXNR@gz(hKZL0^g^9j<bV}$W)X-IdZ;Ax^+DnMe|l|D%R_fdVL>d?7QP5u1+7O`2=&~6<rfgg#F-`n{dY#VO(P>HJxWkY(bNXFK_;rs<l?LGmrG3)zk2l2=y}qIz7uVol3D@30GpEGFHkuCK*b7BFRz^IZK2U8@zlkjp4ie-jVV@Sec1egG3NQbAH6R6`^sI@G_tIVlgHyU6@pG`bHMhlF+uDV`ZG2Q1QEE314|7zFk$WA`!b+xHOB!8^u}+waAp`q74i4D)x2E84`eY`83AeJIf&6HqI3h+{jB5oSN6_JWvfY*5!ciWtU-Pn-o_#VqF!%yyqF*9s*9~xZ|1pW5h3n~<{cOvtgj?Omy3_!3jd+U;P0<a9UY&jweuF+!Ooq@jDmabpHXV|gnj}>6T%=k4`htP=*66)VcyOBt8R)$M8e9fitRISAuIo5x<ATm7Nyd@y;dU&3}GKPidV!N9us8cW<IM#S^SRng-5-0xo}Ur{mLrD?vo+IfUs8#lkbm_T<RCWk|&|PBAEP$e-T11WRH!=u6fO_q#qgfQNMY&d|CIV95I(^dWo-lHM$ya6Vi9bEJ{PBsD4GXNWmjx-6BRhEJrH{=kG}o553~~VI_HI0?qbmRVhsq;v4_{!=d(H7B`#^KX6~T5nvzPMZm@ij93@Np{!vduP_o;a|m<|9#XbasOgguerJNsJiE$Mk3RpGKEPtSTzC(^kFpj^=|Z=yZR5_m6W$_#ud!oc@&j&Q1~q|MMrnFar>&rAr|I0T0bQ8i*Y9k2g+*q`hG(NxSHb_p0m#7CqPQLP&J=}13z^Mzz@hPzr$Bb9Ixr0uy^0t`emkF&Fr4|?2SYw9WH+RSCyy%av;*={@c?l<QNUQ1vse`_H=^ZmPeBO?B1@X%13|_-+Sd4fwGdN)i3=9c6t(X78<*37OhMKKtY|UOv!PyorCl@u{KKsV#ms}8zZOjPJu7f5Y?qqr{E&4JaCpeu#lr0b{D>tU3M73$Ccx;z$){<#U6DHA+XKrCQDKiId7+5GMp~-l0!QH9EyZ_!2Oxe+&oQ2IEaI;*r-W-wjewJ6u%z>e*A-tk6=pn1WfdmJ(n>xZ$GX$}rMIIh0G>DIqDf-L!eN4|%6F)Vt7S^1c&<>YnY29L>PR~O{s<giVSZfSd*1yGXBW_2mJ#Vzs(ykw=oblC!xDx>y9AyYomW5RESQ&LFZ!th^e}&E2)=0^)UK0lQX|{~jHYR|lp>p^CP?J{xJ(8&`hjxyBS`cyp!H6BA2S+L6sq653#DU<o%v#sgMb?nePBKhg+gJ9*U{mv7gtcy=g$iec1JEca5V$JjYE$|bZu;9bykY^yX5%W^7oTZZDO!>?xVGkoW^zVq`6y^Cra|JdyC)zY7GZMjx{EBgCp8zw9|>e`Dv&|&`fsEJ|LN<>h+Xo0shg4-YpItr;_HDSlSmD%HVowo;_NFyPQQtP4$o>{Sh{KB+ES^;e79^vIyu{K>i`MCt|I6Vu0zw*0^??^25POy+{MCWHy-j=<j2)c(Kc;=sW<Gh&RJPbD}KhLc1zIm(ZkNA@7ohAU8+5pFIuK6S{|tXAV><?UC$nA<5lOgyP>mabsg#|639(1|<2^m1w3+fL~q2RCoVL0DUFbM+$q0x|6=~eqA8OJo<o=2d2+k?UYg8{aX5fk$5e9QgZ$h7&rGLi$O(QHnE{30{`mO+Qv~aQ@4;t_v!lm`~3h{Q84!LEaGD?C<okVpQ(dgn{?KT0gX4DHkpnQQ>B5*;m*NmjZEo6!$lvMQT#NEf+wIqE63a@A@Ys@AyXcFrC|9T)(A`aU{ARg>W|D`&yRk=m`byRnXsSn?Ou@A05QVI5BR*m?iPmwQh0$afOK3`24WqbG7$c!GLYy?4kbo<=_)P|0*139I-A-%uVn6*6q}=sc|IAX6{(Ue@lbM2z(1x0RtrbjBQx_5Bn74RS4q$anve)CP~*k$IXp8u3h15kk;Lp=w;vuWvES>>T4FxoMKjBO`#^bg^uKPpkr!^s*LjQ+!9jf=wa9+`(nzL!mPnlHCAVq*E74!o?61~=BMyT;jYV(ia^4B?nM0P4aSh;a^<8)~fX!N^kUJ&@LNX<SZO=i=ax3c<$oXA+_%HFzG+;5)NIzXmgDW6R)12qH&bZO9(66bwiQ9yv$g|&ZVxT3LB&%yL*a~XUBnF2x$Ay8<en50hwVrFBMWU6y^0^0z^fcsy=RLXwjpX+etO$|1q8EHa{Dx!O^m&J=#kA=+5ZWY};Cw0Z0i&e`cdp0^Vvs%B%}rqs-EF%7^Y|7rHn}h}TUi8u4~^J%Id;<lN@F~<HB2jFyxE$WNwevVg_T{SYDE>QeYjq}3RF7FRUFD{?Utsf|HCOOjkYpj3-O5#ma&mGvvx8SWO1slu^_!Em&#&wKEbD`W4`vPsV%<NF|0JW4px~nq3be2FbbQ+dF{|em8%Bmf-ZWes~QFc8TCh;*hOu#Uu)fN37ewY4=DhKQG_7=(=m1@0C<LaO%er^7Pcgs+RD>GVDD@Fic-5rDtSKy{DFKJ#MVsX(5=7{vu_BxF2t6-w?IKqi!n5S#&yV8PnTw++g>By3E*ccQD_V7%;kWxPhN-N+oQ0k8Ot$>0cbe_D<Sif6sAv96n9?CzIPJ{GS>3@|Nizcv~x(|;ti_YV_IK<bO^h@Gbb=ToC}4DqKhc4Hrvbg_kZp7Mu&Du<LUcFZLFJT>>VhOqe^;75!oILT&Vn!Y{p(o`Uc3SUy-~;<7Pk<FvJCvNH!!CI^lb=#OMdMh!q(q;qnw_)<f#8)OFWhgB!F?q0~tw$$(fmcHkZI6{;7~N6*(D&g5DBNR0ugVNb{3o{|9d=FGr3R=y<wa8Tc`@$~H7xySwE9aIc7$U$0V7vF2ZSOmN-VnIU75N_Z%pSmJ#s)~o<!r}6)?qbn#Q1MoVssvMh!59E!uw0HUR5VC^2|C#B=of_pN5H}9#ejyN;^x{Q>QOsolC0eQ=XssKkjNjhsTrS0xFE}+LcTMfGXeXdNCSUFWn3hQ)SZZMlOiwjcD&M}43%KwMK%xc)x3be^6O=o95Q#wA!4B@daWL&vigA~hVX+XO3$iY>dfPJNv}g0t-hWQ%tT<|R=_?F2ws^8At;;x6&96+2#`cE<jO<34G^v1{aF~D;AtiZX0@-;r>7xOo}@my*j@Ts1QHZlHRNdUiV`HuQ2!Cee}d5jX=yCLR$5K!3C{$09f4k$>0l1p?|e6g<|sEjAC!bc^_$YccOGIWDgu-C?jQqWYNCzy)id9T;~sI*_Ou5Fqa8!f2X)eV)GA5o=_K(!O#VnplJEonn5^!)1OK{x1@H-eY8)z(QX2<Xy>JNrX^{%GZ4XWHsO;*n0Tz*>L<b%mtzAe-NkgH$>D~^cN0$4_LOP2_(4TA#gctHVLUBB3>m03+%hWt~Gs=$(E;E$W$8P_vHLK1Hq3bTXsmhh$OFWx5Mte$j%pQ07zJky=@D*WmqnYGFd=Y-@2=>2e531q~A`Z_1aI;FRbh#K?9pk%PdFIE8o{4FcBBDeXB%O12Y9d;2eQ|JcmqrjYOfT+(Y)ErYLNi`~cl@x-wWt|nxOKG9<@bt$<bbg9*Pr?Ko#F5s*bu5O`1<?#EssHm7HAZNXL(ES>Ou2^`R)M?S#-T2bZZQ#@bm!NiCRTFTYDdRKQ3mzSG}^&)OCiZWVhknF|2hoN(tm`$ui1*iw=}RgJMppqxsaP1?h$dR&XH?NjhS&lmLE<I7=ha0D3Z$mCQy#(JoI54W}eeS@PsHSw%OsjHG+gR@W&7eh)ZwHMS-3ujLZCpI1!^ZCv*J0G8rrfDZA3v{_D;^wS-#i@N=LRN(6ic41xn707EzE^95&&4AXR#HW*z$dyq9{JO~=3i)&tpqahP0%l~aZ$1^yax-QG`~iXsx6)Zb8m5Q7jFEmcc@5PPlgr$IHa_D?PrxT=DAt{g<y0wmd?5(G)FN}*QovbXI(<uJi(WFLuT4a}{n6;sKJ8b4bh9JsuibPs!iZbHl2qnsvWwNEb(7R_7;0FQ$T>b<L<K3{d%uA+<EdKSswWKCc>pJHY_w^nR@$HymdAkj^(a9O?3G??%n0qnD{1u|R3o0rd(dnhP<S;E{n`F*HC+Y|;N^3jzU7lT3rEq&QG9=>nC@J#5_^T$&5oXQ58M=7``8qz+C-l>Uxec1lFKw=8SuYqjED&D((VxOrr|b<6Wj?`m}zwJW^?t+3JlYM$x9w9oN$-lTC~Wt4CQZ=K@mxj@-jSyEE5K=96jv?#V0COf$Tf1#WjS$1^?cK9|=3Qq>=>efl?Un<08gryr2(3bw~AlA7gj{9L`5KO6XL{59uICT6%F)GVk(rs~&ifrU0J&dB9I~pw(fSAkyDL#bL*dOJL5J9RZ0v4fAKx6Qdl#2U;u82SLBQlw}N&>pWa<2J#365B596pP&nTIQ2ca>(Jgr8g%6^O30_dm3Oh6$~o`dTs5})BIk(EFNm=i#LW^kpwZMA)p8IQ16nC0amAMKkN2s2vyi?1VfSg9|EnOqN&2ZQ|MBy4+XL+X6tMuvr_c}V%Lg!qVonS*MS!Zb0D16r-36IQ$CC9t3QqiSe-0X`8Ftc?BtD**gW98kuv14KPqrW~>7L?8C95Zr=<863-%$fag2~b!I$4XuN@b(ehVIm+9nNw|ygJ<Su?LJ{m3If{YsZbu(v;w<aQVJYF~ELXMgyx>Hn(RSVXQLpo!01#Ovgi_@2n^lXnsuO3LPmc^n`kX%F@BZ_)M(MGaoN%p}LK`wZY99Ui*aQowT`9RNJb2kXeM(v`R5be_%D88!G(;CKs+6G8JX#zh^fAMGsWTMEUcWpuxZ5fp5i(;@#IhbNFxuX2o`lHK^U6$MHj5U`mydtmefCh2X^I@n>|c15GT+jM5XY=>0rko&u*XG}njl_*0d-*BnJPKi1={z3Ahju6gQ7ld&v$g=AaI^w%qmh|ZCA6!oPqSfRZbs2+7nV%dmC_uW$snTdCABx)eS;!CXG<}*!ftHOF?iBLJ6TC6S&CibRfvWCWmw2a9-$Gsj0pCWni7$`vro$vwjO*Ht_$v?<da?6rPhoc?V*J<@54ha2F|7_3L$3N>wx>-EctO@8hq=BLNyvoMWM;Il?BwZu(>$00$6gb2of!@ERs88t$-Gd@J%r|bsxs$wz0<o=SE#;n?nYoxa!C;4*`-BknWm)<s+<@<h16+<63@aHxCWr0$)wEqGR2j9w5S>BmCSQaC@%>(==f`IN^Tv|q29Xwv7U@pm)Q=ueh*aMZUP_&KHE*CQcYis^j*y|MIw*VRnLB7RD8$V^XWVA6J(nG38_BUL2lxqH^Q_?$77f^Pigx0N!>)9SM$jatayf{2lgDBhF9n46N#SJjpK_#n*1EYrYc66xrP5S9kTs-8u_dWyaw9^Xp&xmB{_00LvJ9mo?!!=hG>uz@dk-geE6<fenMceZEpGYGx}9t{YhBAzWr0;5vvqVlA_t+8-NKO)7aY~bM<j(2>I15qpEc=7>`asA$_S6s*RFDt)nRZJ-lBH{vXUC%svLCBGX@&{x@b~}Sit@fLHZn*+d&8hWBYQrEOI@{O`E3e(E@><fb}2&ebwl<v+a2H$Kn4Qsy#nc(4V_eS$<|j*Bad<E*vCdxZ%D+o&h|P-$4>mb^9k;mvrXb^)Fe??h<i06diZ!-(w0s<;g7bHgKk*9%O;e7i2Wdd~7&Z1;nu3lB^nDAz3re=MOwm%J(><vhtE&4FVKnVAz8sx86q4T7~W9^0ObqNiN>q8!Og@G^v>_#{gsNGx;Ss23ORY5XeH8z98eAejAI+u5yX8qF@v4ajf#9kj{vm>n-fRXf{)LTQl19<mlAgMOqxvBJdta4DR{xyb=d%tpg3c94WHKx$napYd~OcW}@RvgJ(G`g+<cQoY$sc`nF@j;2aI^Q$hI=Xh}Un65=YmgV`yE>3sEsl{bXVe|l*n8D?1hR3pN2j%yNi8_fWoVqQ4pk+i%Kdq_DM0(O3PQr*+mXi?U{Y56sNl=OW%c`2_S@!j3Tq}#<}ifYh^@*3PIt1u*|^?lc>g-d;-<C(CDy4b20%+OoX><qtRdbM;*U;#Q<byG~?MfLB&$<qX10$ut>b(ysOxzLo>?1-`#cSbb`xGNr1GdY!v1Ce0s7UnZe38y``&osxTy<o{DI$p8P#7?TY^wS}>0!P8_39F8=su(XCb^NT0jEj4r`Q1ORW-f@sfw7xpU3T0Vq9u9G%9$fU(cijbk_g5yW)puuC(dGyp<UXemBjTLhmV_l3<oobPRd-vUt)1nhGj<<K7&d|WKq`QdxHR|2)CExjeKMyjZ{FsVs6a?|M_Ay+;4NjOg&ttxv_QiCpGxFnoN!AP?^c2h`x(QcU37L&=??<{?cB|+mxxqxBX7g0|x8O-ih;?D)%>n-g-D~Th+=4Jdkf4c}c^H0z80wvu_E?Rw4XM3j`8+e^y<$Ax1It8YnuLxEf-PVtN7@Ms1gW8?^2t>!NqI4d2To`&l#;d`_Uxu-7IsdD&P5@qlh!oAifeZ#M}Bbd!tHSn#ZI9^=2FG`;RKbfCiCO5UI}MaR3sb(3o&9R?NF88zCwmY4y!5>saEmz2`CsF|jDIA-^mE@EBlj|_i0xYGqMs+gXZL&7q0P!hfite=)nj+yf6%h0$EK1i|G>L<MzA#e=zV%VbN7@J!_no%fravSpaMl%Ja{|AH3xQ4qSEp5xni}cEb4|qEpGaG>NPp=4wafB6{*IpWX%}WbJ@_Wx`5ie>M`>+0F&JKu}Tk`WZo@9CD9V)Am_K<cvPbf%1K3jsIW}pI>SR5CjAE&f|kW1{^6WKYjbAJ+ih8S~hvKf{v!}{(!-2lvIK8FmiMVoD+l`$^6jUk)S4lg{8#T0$o9Yc2Fm`haG*^KQ-Fn?vNje(2Zj(^%Wn-K?12H1d}d)zV`N+My%z}K>ABZ{Y%EObUee~G!I!p~_6Ucg?QAmHmJ(6mclZNht&GxHNr)ZI7}X|OQ&5Eun^j^ZQRb;-pwKHX+!9PUJkh~BHz6No{(NfgHQ(2U1A-e%u(%5>%&2X+rbG?fo)J?WupQXQ%b$ylF~D{LiL108T<+`7c*VeU!Q5%d)_e-6KIg1NuMmfngDY?;^x7sjd%OAcuKJwD@Q+Q2j*)=K4vH~Q?<)GhU@A}l!RaaRJA(1`8~XD+186?#K6U7V?zp$bKgMM$l$JjFaROF5w)CVB966cT74Kq^%{yQeM-vF%7{&nX-gW3!<H!sw!f=meE|vhpIli!Q*&!Y<RNiX8^8MLP6`Gi}(31Nh8ekCcQ=#q-q2xLy|_cllTTdjhuV$yVpq(|7zveZ)oZ<z?YnS$dfJ?P3#nvfc=?O@>m^Qj~9D4fLuU7s6A|>F=!fy-IdPMLm4V92{J$(c8)S*K~YW8F6OJNy}f#(7(8t$h1~MatRk0zt)%F{7tm`kZjh22RY@=D^Z5_O>n;0wEv!<vn0M1yv6H2ub{{M(f<4sV*d2wJCWzLD*I`Y8_)or7LKjtQ~_nM>Z8`a$&0?3yibAV=6oF58?VFIQ@6s%fUy2WycBkQDyZPoJ6>o?GZrc8WxlwW>gRNWW0orm9sm6D2UFz8ern++>-?x68GrygV@=6hW?OsjxNLt~vSgk3(Adlh2ad=<6P5OoZih>*SF&i|13kB$3N;_<pjKEW_GnAgJrV)#%Sx``_Bn}OR&Y|D7h{Ep;HSKj70dslmO#l61saus-hodAorETj`pz5kdw_;lNNCbz!#^5#*a*#aC+qnJ<x@w}CObU(>WbV=sLAJv1qe0C|NEK_gSjCzK2`1}enWLNFTa?ebTo^Vm;m}6?<7Q!Pt=67k(6-_v{eZw%K3~qcB=<e*zEu%Gu%sX-io^9TY|(u50y34B+3=Oo?^iVIJHw*hwp)+{yz%HYOT|`S>@z1hUDT^Db$CT9On&RGPL<N#@RKm4D@wVvXBo?&-k={?AspIzf%yDr#>tuo)k7giX~{MOH)Dvh;*FSbJ1)u-7X~>;*Ogb|M*@$%H~-sZ8#%BrOdY`O6kD@SYISZra1GawhSG5DAd*wNoSTDoM$+{;}|X?1m&A#DYw5H8zHKD`iN*2IF`%TVqK0}Ouv|0(E?<tr(OlX{*m&U&y?g*)y&VBLIFA=3oS9yXB+z;UdpGh<&QnfLC3a55U{I{t)}$^YIY^@e<3<<S&cnbDr=}Hc(aDCwW@~ULJ+Jo)!<C$nRzaf%qPka^f;7)1*R_#f)E(>lKSwIKubj>oymFOY)zqn*&B?Bblc$&YUUFLExckRH`oKGRB0QYJ+Fwj6(HGB0jPhi0bj`h;FXX1Zsc6(&^Q2ENWIyxzuyxYcC(iOA~r#L92B&*Jb4MJT2;OWoYu+UEix}yp*^Bp$ia~Fmk0+hRWO9FGloWxBLgb8ZM7i^teGkx;<RQH_{v*LY@!UzA&&#~;y_tXoM8Pj#8?Lvh%y^-QABY_q>9MmK*Pmq5@Lx`fup~^yzWaU0NOVu4IRGMGr~`2XpzE1M^ofcN;Z2-3a={I@_snHCg(V^xr*iTanRi`3KE^rpAb!BwR-x~CS8g@l;Ly?#9c>*Y9$6HS`C6oj!NA-%t`;jx47mj8|45Nq9o7h_9=%`)M<n5=kZr#iEAAYO|J<i8Fedl07f0fWFJu?9TbYP&+f2?T7rSxyCEw3q@gj{HL*(lrN2XN$r^=<)NXP30yshODEXZ3l-(&|l&G+HDqk>S_A;CK#@M}sRPJE4=T6km`W;b)+7U$qc;;a;b6~K4<hs|Dc6;5b9HDy((sK(zs`Q=;E{3~Lkgen=wZh!m5%&`-bm%eWyBENYR2cxY=bSH?%vhiH_Fj%zNNd<ob#WP+UE-6qBK=Y!S0IbvH9Uu@UOCBiw<xe{Xn`%0FeO_o+&xD#<d?!41OJ#oZyvnE%}}f<HJzun`@Fd}@K|LMWL1!l-}pn|l|U;igYt?AYCRV&(gG`~m|goO`s8GSLm25LVIA<kxXZJlR<8^AD+BLTEevkU8+DmC+@fs*_pTcfMHEMP3{d3}xC18mpRI>9U&@t_f*pj7AHTY0nPMH)7A2ibC-;zD`-A5ZQ0faG%8PjzAHtiYq@q7IR+Y!qUlt^zaFrq-QRHFA$iq=!2DoPug<?2dwNnMf%q@Le0Y$&)4~+^U6NIi!2VuPt>h8CF)WF1=wC|*hSt7+&RpTTbRKx^KW7p-(OpS)CLw99Cu=yM(PQAUo;ET<}BOpHsnV2TqggL(yG+B=$3^5Ep!MQUo^OR53$pS=Nn{&|SUj(W={|qzhZ;X}Hr#xxFGpmT{73X#9B1M4xOCy7;-b0SCgd9LkqJ?S(CXA1WCi6WM01-a8`2;pbD|JoIAU!U4$L(NevhV(<gRMf8t~SI~6pG~`$arp2pl2rvhy2xQN@Db5y$LIek>R2^Xb)S&luW`IE`<9pR{G=v@OLy-z5o7St*n9d8bs^{sadSLj(?(@t)4e8)vw<$v%*gB<U(8lV5j5X?prF?g*pl_@r!p1_!KBf-TPN(h0`s$?@KD&QmU8Ji5mx5j<K;HjUR%|saci5XNne_W~uQ8OF@w0K7Dc7n-o|}SWUbnTgW&d7gCIq7QCf`Tx(!49CaUFv?l~NE?ioqzjeE*7gZP<Iwt5y`SBr5ez1W+#_GuJQI_!Tf?Dr0iP|#gGRvC63}E<QE}$c}D#OVzth#3fsZ{>5TPXT}1zb`@<|=5yc4MX)N9PL6^V74$Iesgdc?Gt*5q7J9j3g=V7fDi!rKndH5$&NU@%%!J;1{jtMg*#mYSG`OvmTt1^KcH>C*%)i_CzEv7VwW;@?Ix3JK)fKJ;VzTTAi1Xu~g%8d_n=Fv<2P`IxAh?;@1I9&jpu=2C*3$w&|lKCG@M8c#l+pP<w#3f-P+&`jzx;^xH)K23l#pji)}Q=G5&F&{oqs7tgZRt3cga7_Z%i+Jo)+JCM?7NO`4*ZC|~>U>2-ZQYzA7ivi1`oQd?87qO-~ZX0am!xZ7czaQ)xk&SUx07Ym>H$akV&*{@Ky%lm6CKLMh;yd%}oV8<*4{!;B`!v^~5{^}WLuEyNvZ}o_Ow5p!PXhN_jSn`z*9iHU&Qa4hdY+De*%N%vv3GmbylER~p#2p*{bqRFdBXywziR4e+AOcyqqMRg!NY`-<K|=_Xc-JXL62$)LUHRi)b6t2X4Q<g;=h9Ai6Ade8qOecga{v)Hb${1;|Iw%h}j~D#TGL{jb~*XroPMIl^~kUMHI^7x0JbPt7&YTD)<!4Pl<Kcy5}7<PQ2n?rIN;xt+pB9@+CurdGHK^M2Lsrz+X^zDl^u~5r^9{gB*UCEG#ngm_f`dxrdJe99rRRu~e@R<z~EL79>&uVS_W)Ip!7k9hZBuGAhVBBb0iX;&MI@8KaeXQZz2=LH{ZoXaGi}g+aPWPGgc7XDVflt2jZ@@O@e@Be_{D4#naYqe3n^I9=m!vhFDTI&UXXP?CGxaLLlX&H3}Fz(8H4D5N$;RmgVE4WLzpXgB4m5Yu(gq{Ekf?6BfAC{=~@qKj_w0OU%KOOQk8jaMPu8IejL`as&t3Xzlxa`jKd9}Z9CJ_z8LZLiWr+9j!tJRARE3!)n4pS9y-Hs~Z9u`tojnoRsT1KX_xthrC6bQjk$XuX)4*j<VW=`l11h>x|UxmBMt1wk3(6nO(mUNJpkRtF_>?<{h9L!K7WTYp7+?R63@1fBk&04+faS(FzVJxGBI&_Y(#h-yX7VoggMMU^3gg(-wTs{k@2y0Y@qm{C85tg@nCI4V~%k@f#uG!BH&%*4k;LDS?;38Qt)^e(!T5YJH`l@h}0KCVIp<8VkKKPFZ`<0p+(FM2OT5Ez~0n#}h=y%uhozRQXKk-4<+UAhP}CrAy&k{ZZh*aGU1Ts^Ki86C1cgT^(K?s*(8G^K036|fgrc4jFewZ4bi5)sHoWx<L!p<RNh!UBgr7V-5n<U0)s93sD>twQTeEm;XyF2~y>L__9LU?d^}GZ5*i?i8zT!UZRTt;L2*Fhex$Z<hWYW%etmmyW<?#={uP6jr_2;tUg_cn7(aehJYG*9P*TalFmkvlc&KAY|U0DO6jV5mgRyBDXtBQj&XWRsEpY@*g|cAhfOhLTe8_IKgf$6Z1McOh@qZ6B>BPSMJ3wfY@LgMK8L?JC*%RBD7=>n&FCFZ>TZf549X89Fari-)Hezz$IlDn7Pv)-_Q2tNLUbq=gg581~FX@0=_8BAf`Mw2dSP3#UT8Mu6~9BuOSU@gK2hw6L(bbBLkT~1r;vB4dycs6=z)Csxow|Lhzud{fg+%i+yb&&l-wtZNZjt{1V(5D$OD>w(Qxxi%gKBiTy#$ScY-BU7K%cWw?fVE&g7O;1644oi3yLAY~kC8|1I*ix(Q-a0J$~0_?7v^omKT22cs0S?i#P{YrJslfsVR{XI~u(WQttpy(n<ae+8gIKDc#Qnps}RQa4iQ?7h8io<yDb4v#8>U~3HrvEl^X%`ech)?PfenAj#ro+XDN&M#~67G&5%;C#^^cR}nJ=tgmhdkUY`|;oDFiH84D@dX32nuww=M#F&dgHeqqV4$zG%HW=cpHr0JB-1zp)MLs7-L6o2+^wxhbdi{XtTwKI#$qeYF$p~0Wv;_3(&IOYLVngQ<LDlluLJ=qQR?h!^P@}iam`t9j$p^brTZ}O|MoR5fy6yp>RGAn3g!Q6*je&$DeJ^wjDJ?F+HW3F)Ceb|9s?6+{qmy5XvqYlA>2C@({_;p0xUNRQ1Z4akFB219?jqbO4JE*vcdU;lrLFUK#e79?&UD+hm&?2S7*-uyw0|vHIqWEV}i9C7Du|rI_mF*pVWr)X!ZF8Ba7&V}`g@(%Aju6b6CKn9(ylh=9v=;WL^-pdWA2^R`mCyOTk=Z){$;G4gXoh1-(@h&$+YFI$X=LcH)9%`_LG<Q>A&T@|s;7JxmH@$T>|i$rRhl8_!>7qGXN3;^QfcPDq(5$aFeag$%4biYaI&*T?ywZ4PTmDYQcC84KX&${|hp=?O1J+yC|i0yn~QowQMDUv#ojk&0h*NA5NB8-Q10(8&;e~&K&deLFTPy)M~rtl-kgTvcwugqzXlc=rsglM;0?a}va1?p7cTt%sEK<M#A5)C*Et+T0zPWm6ORt{2O#l3zR;@3=}-3JELLCjf$o}<?b=)I~;0a)l3!&rcp+{pMk#WxQC!HU$A-F=`jNqNT5>oNpWTzhmt-&8v_0bxj5o<p3nk$O{96l-^Zm^)LN3YW+lw(eg+t`H0m5eiA3Nfd37yuLH<X%4<K{qN3C^Iz;8)f5)dka`cFB1y9S^GovI?D|x~=Yoo-2>=suRh17Go)M$u6}f)n@CDI#YLE3|nj;fIU6my_`0}3>pv}i&#2cAyag>Ltw|?bSR~jPYw$}*)ouL{*%8j&RvmCy*%V+ZAGRq{Qy9d3c^cK$#0)xNptnN%{EWMTGK$LgBr$mF0B;2Xm?wLvn!CNCggH-%tv&5Vhgj@YT(>s#ZNj;2_J-<9K5*4H^k(O289rf+xd3W;zfw(FI)&FZU2>cLDm|QeJNUzL1rQo`<{0=UIph*{LBx=zMVpkF1nWMf$7PstedG>28?*B5f_FoG?_|*h|EC59jv+v_G><b~OwLjim*D1P7_T~yc8#d!%j2uvW7bj(t5}{-*qiT@to9Zh@YB)!rQNy?wf9O8H)MM9V!zhcIhETVogfz8+TggO3>KKxp3&cPP0TJzOpehUF$WbB;P>_59P3(kQKQhB%4pyf_LmTKU%i}UgW-n|d%AxjwkM<NW+|B+SI74H8&2cg`z+s_gf^sX~g*v(A7EnSzu9T}+=633oyjkgWT)~wgW?aPw=N9qvE!*uVhicC*c~qJB$}ERwQYgIks^CVkXpSy)_r)wm^m?B}F@)iy6wOCCaWA;4UHFg@1}j)y$VWp)s$%})n^PJ^cI=0f@t%_mAi27Y!(@Mm=#b6P6fp7#0sc1v;hyYz&%iBnny1-YtX;OOQEm)_AeKPG7HzMY2e#Kbk(k{8l{SB{E<&f>RiF*RRMbPEfaeJ6%|x52pYGX)40r|d_LO44Y}}2Gwd9w;v^>d^JF_C4Op??ZPLe=^5R;b2$D)uR7;FDG+ZV}#0<A@pI+ngI<}TY!$8tfdR&lCca7bKIA2mEwnR$8i)-F;=D8*2%_^B*l^Jh#|QoM_a!DOZ)6e-aql_ZfBmqZ$*BAz&QA49A_p9ekQBr?O&Pun8rsV)J?^;2-DvElX7SkPZQp-^^&slF$E@z|HWkvc^xbPGf=k|+Iq60yqx-AS4;z+{9!ea9`H?4U3vZ+JP%AcPP-Czq8ArACu|WpSavIW2iG6$F&L<5X>$aC;J|wK}TJ_1c3X4!9G+Np3~bVe|yXdtrm~jax2SrP)Nx`bNF1*s1mtq+(7Sg5r}e+u(8V9NhO0*{k0&N-PN#!O9>XJOv)?wv{|pyOJ$fiA!72A=3(gqv1z%{w<C@;6z_IqzghKt23eCv!}Wy-IUvOx!1DQbn$yl0`&T-96g)e)C)Iu(t_7jf$3u_%HpT)hJ>c>$OCy^X*L(&k+q+;!O`URdz>$3<=}6<YyY0p2V&m4i?{J|4;@H^MJYP0INbE@<83@3kRaj@J|HwD2V%~ypx)P!yy39=VCa825=DvNUiv82#On0ZRawgsS@r-xJy59xaiMEqGcY~gc^?plOSXAuLvT64Mhf-#w%wIV7=LI%C&SSwv5=J>H5cdiN)#?3MBudjmgCS&Y&t<?2$-vgj=2qQGQr|b$|BsG(mJ+k>63Bg?q)7M!$X>lNbH~LIZU46Xl^rlkB<htO^$5npf4X5xJoNLUCTr}0&0KxMAc*jSLejVp|#46C1G>??#i9LG9c9|bI6d%vD(jh3y3ih5|Zg^hpQe*UA0R8H7OMS5~e@ACn5^eIeCFmUf9l#$~(`AIPBU3$8^e8^}i*7l#|wkZTBXJJ13|#khDvaRM5yCxY6W=Yw!F5e}STcc*{K<QF!Q11SxZlD`OsfzkY&(H$&>QU1Pg{It<(&5qaH*Z{Q~eiY{Kgm<yV6!k7fH3U)~H!Ok^Q(!<vWL(L+~ayQgooRh3y+g2Wci-IiX{Q#=w(N%WpEuAqS<;FYSO)OSc4ZTR8PPR^_5lu9@S--+?0Rwj(6rc<`H%_>5WFB*f<B@Xw8mfp0+eh;@fT^g-VGsxHP6!K5%Z%KLIKpRIZ|o;Q1fUKNmFJ!9i`b<~hWk~qP+jA}!_#U&|Ej>mYOj(nbqo$BfR=3o399wF!=?Z%kHhmUjg)qt(lTd#NF&LoRs?$hJvuZ9X_aG?p3iU^0pBa?ER>;i>`2VZbE+QC1;EsjL!#0f?`$QYJ)dm{lh&cG)>WO_c<oHkJD$&yjC1-F8y0aR{4w#JosxP?6te-C>w!cz8rZ}U8iJ07Q6T*yCe0?u&YM_?JkVGvQ|_Nw9moRDn-j|R2GO)mFg=U7@4&pcvFRX(U`beT;b(*i4_>1$yp8BOch&t-4~4+S3R|7y4w})6btuQa%$b{4%6EKwFg&TB5P6e;>C4?nJxW$*H@lx#S~j0$UIJ=1neH@L(xCVT=JS1Sz45SWU=yF4Y2}^p8CJ_q4xcKjkTJrMKa9u!LI@+p0-GSk)=jaC<A&0eRK2H>ZxeP&2(kjJKTBa;DgM{C3K!M}f~cbvN^TN2o5fr|qZ#L<)EUuM<CKUX@fu9>-C|(rjv7gP_nDi4;P5a*rKs>$;?$p7Ns^!~Zz>Q&{I#633Yv~?)so|KbK5rce_g3Pt9h;9A2ate(SSi{{gq#!e{664Nh3HVsu@n?s-T5A5J6qu+0`z@@?xfNH19-J%5E<afoUZ*4@*>;rD^JJ2SUK-<T#bnGNnSuq@BMJPnlRPr@=-gT<96v?=V~pykCru6<yi`4qtViXmUt@0jXsr)DHF<g3iIDi6JTF$)NDSDKrXDx&Hneb`XHj2ejbk-`Bwd7UZ-7UQ$#;B^%Cb0zFtIkUd9TL42cSdG<f{O1}>WczOa3_1jQvNlY(f5omUWfeR!kp9Nh8&8{NJ#>2%0Ty|j7HJ>DV@30vnMh6Xr4O~`Df8H4A<tslohkz>eqC?$u%+l&`N3<GAFXFUk>6TUQkK_dMggk<h6PLWb1q;jvx3PeN^-C60j0>tmClvDFBV)cgC+h8yBE@iHi+8|F;yiUIOSDI(l4H4l#F)~HnTUk;G}SP0*TBc;6qiZ4`;5%NPmIQQ--#m5J72boLhu{T;oG_A30r4^b4CfsqZE7c9eT6Ppgs|Npm;oDM?T~S&FkF{MsK}j@>$spf9{(jwj8=kIO{pLK+#qOjTK&}*gpd18N_YU4u(^{e;D>UD>aIy?G7ifS_>_<6r?fgLsF5tpOD^lZ`M>0fXOp!#iq#u0c>Wopl9tKEd)ss5IEMdMx4fVe!Z^q-biXJ(6a&X@%XOHZVAe6>7WbD3ny63P65GI7Hp`S(FOD+5ko&0jiKRtXKw4_!Zt?pDFE$`-l+7ggomgufPWl+NM`<i@=;d<s@SvZa(8Vdhhl1yr(OZ(GL^mI5NMrW+U}gZCQS}97X9Gjso{(^OGCYCG|8ZhiCV>}8Sr-cGB6H9hXKe`?35f{=?dGUFE>WtQMP305hB_s@Ro4|!aC2y()`XyEGr*Ho`ewm=m>L9P_`qK_C2(0lC_Lx@4~%|bRVc|bpI2iyDp{ZZ>yRn)#8~2hj&gc75i94cUyz5VN)!?E@iiTD1zw*bM)3dJCEZ7MH@=7K{4Wo+79s^K2l2Xzi1$cjy;m(#=Os`l`FuS)KTGVEYU}9;RoW6heJ&Xe`n@Q<7nw$+i+!4=IM<aH~}^vo1;SPm~d*H4*Abrl4yF7TWWSVGGRmc98ekWw!52q?o4pWvP$KT(BoDx5Sl2x4@{`@n2TGN9#Vz`o5i37tp`$aG>R1Nm?RiEIqom-_2pT56!lkzlNaYlR>aF{Drt63yzFtqsoWDz7CZmz*bw9Iqf~$C5S<X_gD7^89b9Bz1(c&CoTEIC57<4>K|3vmG=vS8>VHMZMZaxH!hB#HBV`-FwY#B0r?eTFhR`!<S!5BQ*ST{L?7d}}G1ceBi!yFjY*5HcuQB`E4$j4SG^!jp>+SvmKp^G@rpxZ8ht@pd_+n_3spzFfRiL}8f~<Z}&qB7<PT`oek+>OgXKBVRhyh-g#B}SmB!R{*%pIC|<BCu_esFH3n-F$F=fj<f0#8xx+!^H#XyEIy>-olk$A*_Rcj+@Gq$1FZ%rntLCTKG3E`1-oO>7ty-1=f#<Q}Q5blI@f?_gLC^`r;x!CHxV4-RQ+`8O=&xbuRY(A*8g0*nC>na6tZ)khNOZ-Rp)@vB?0VwSWIf9j$w^>B*^B)s+D1iQYx!#-+rbhwzU9UGoH&1;CPA7!u<P^ORLgiF#Lv(7_06k3F^Tzw2ZCjBaHriZ%JbKQpIEGaCtk2iS_&fKh99Nb9(LCEgAMOmdAxf9BC@sW#!<W0W+(%;p<J0QxmAl7|_^f`~pT@s6C5dww;FpyzW42t;{fSBlavfP*O@fe(R@~lsne*^5gh;Vo~uucrSaAsW^SclD6Z>T^Ziw&IllH5?zcCcFW7KU+`vxkV=M0&6#!OS*`Z{$Z~!;Fdq05J7Tf%FMEYV$-h0-*nJfSf@OEy6se_o1Fy%jTLZ09kOApS(iYl!j4+K|DzSk6W90a-=$GNCVye6?Gs0%R6wXI~e5woNm-R?0Lq}B;^6{5Uq30>7byr&+u85AIP_$L3~Bs>QCZZho6GlSGVRrPUAWf5=a7(djluQLDv(3dR~}EW_Jwk&4SNA#X@~_?ZsX>03aOaMNJt-fpr{!Mq5;=e%3Fws$)zhj~QHG>GjOyK9!R*PE1g8a1Ca1!KcZKJxm`L2{S}q;rgYAeMMfZoCpt1kxzp-(mat0Ha3X;;bFy7@gY1erYq`dqdx0_LOVkCWR{BYb^H60U+jhYj56GLfc!g&2Na<NZ#UZCWn7;yT-@mX?KMrIX`mKjBwBoPMVx;1F5js$@I*yiv2{PXJW2hQ7bIWBKqZ&|gJ$9L2{=++=O*c$TaZwnVlBaKE!=Z44(jQ2JRx=@b2_m1S-d$}zEnjbf;*N9sLz)#JT(ap0}xtWD%gvpf`BSw#~5!4|DM@ysXgY0p-h7F&D*2|-Fns~O+)nP;N&u|M+<;VyXfe)FiFbFqYeK!q+j{bqV~3ux|X2(#`V^d^xoH^!4Vij(euYi3<(l}VQc!+(TWmH+w0H3gf13rs8Xl0DT7wwaqQ$a*JnUntiXJ1e{Y+MwUG-6nb}CNFi3L8f(1<r#{=42I|+!ke4R;;sgHQgMnSEQZ-<kaIc=(oUs;l-)O#p}v?VZ_zhD>^(KV0?4ZSO`6)PI7u$1h7H9dOc@7u`y_2>h62MI()o!iOQBgxwC?(LiWZkdB?Lkpsk6QJs?+P^~qN}Iv+W)Gc~J2~%;21t5S26Z8Fn8k|(%z%G^6WSKeMF5ousXs7=p*%|><61IISas|!;OIp8wbD%&LNSu?W{~&+4vaUN1L132F~<xB79xcuv^lE9{~Y#SKPm!)+xQ3yMuG=`&+_!UexueNSD^fpX>|gJ0=N;>Cx$h0J+@CwPMBHiZgpxn^=H9(2k1^P!;zpL0+4lKqwt=8dNjQTywjp?&c+R2dn99l0dh%Lwe$Mcio95^HwRig0VwyqhpVfDLm_hn*2=zz9w7iH3vvmXcB!XHN~0JQKdb?(qUGb8<q?6k30u5lOw^xfuSJ7fnA7MMF5!V~gIq^!%A15RG65Jd3L!%2js>1_{6}m87X7C7%3br%(F!d4bsDlN2Q1!uT9I4iU=msIb9j!?unxI7*rfzMjU4D&ng150K)#e%{6vE`wWhRPmcR%5)w}Lub2{}gKBaf}a^en@&^zOQqyzFF_GiA$Y3*(~WA6zttzE-ofW>xSBC9IQi14)?0i%BuaE3m5t-WhE<Ph{l2V*5%CT@yz@f6Y9<#4vJ3$1Q=0+MNx15=2;jqT%(LNDk4nAukU#(>BF1R`PCZND?;cB>vZvASl~hU{=1s;(N|9IDXdFXXDwy!;WwSD)SujChxF$+3*dG2zDTxyZx^KfEBBo3)eeg6G@`5jk>%<PZTB!09+db(mWe9o<dkP+-8kXa%ixXrE*fiYuG7qsKh%)KH!PJSSleCL#U6Lhzka5eR~YvahbFhH$>m)~GEd#qNnhsD0f0X43|_5&SxhC-v(WENnG;E3+P|p9ACZfi<9f;ecSDX?+v?_{L**qKBOjIg=!5Bpb5L%r!f_Hd>#lUy6o`lglu8aF_lRB$hBT+)$d+V`zdQr?=o;SK0izA@$IwIaE{t-#zA>T5L2?ofST)DMkl1B*iA14AaH9K~&^}uc%!NBei5EXLs44^$`S9^ga3&(+b4!bXzT6!m~8)9DQ9{9aGK>t(3TlzWSFsdGICD0;aZ@X?PKODt5fXCg}Pfz)7<hoaiv%&n^CM#?p~Bv#L@uXbni74PM=|p$HD(#Vipjh}`s612TBs1+kWCu;e78*%}u~AtR?xK4PW%K?&LrlqNRKl>vC+o8r3f5_Fp9^3B<+C?&b#v{Vg*7>!|}j&4s+g+)P1x&k+9e#Fh;d5T|4A@@*>1v*!N@%L_S%fhlmw~g0Dm_J13M~0OBxKdbHfZ@=BSNUm~MK>RuOCkJ%qQ2|r!s{mk<5fI`O3{`cq5=vT5&=1PjkjMQ8Sr9lXk)3gB=C$<g$Oc>rdUn9*PA+q@fISOQv!aU<3JM|#gt>V33Sh)gTy_;NE8?5&RacKf$e$Fq2osMj}Lr}yb<gRax<YuN?AuUFF7*Pl(ybz;ICSz4gND&2$S3M9=z2lLX`d0*>&HrRxXS_;X7@WZ$ttc1ihsL>9&6wnVB-Y@J8iD>LM5c))AXs1d;U&=Y~<+yKBI5kGSmCC|dd_F8VY$KwH!NBQiO}wbg+vS4)`d9w*$+jD!?Q56${m%?n<ICXaaWXk?1eW9iWEJYyP%%n4!^;*T6Gmy907Y2Um?p;Q|vepFa+1ClQ2P`vxk(O`GTD`-z{4V<Sx{6o6E8QyMdNPJ+ALMNPIWILew;e!W?7@qMa-CgU9sZMZ{<Aq++SYTGL<f!R|5#RhB8eGUY<;u4QDEW(LH9ukV_dHUl+u2v;I^U<1(~Wm#fY{6Vt-qB64`OFL%Etl>f7Q2Ok|!_vzQJhB?k|_qd58_+%Q`Bvoaw?Egh&5w?#+S=?g-|TS%KF!P)H;4ZA9aPT4AZJxrGF^T1zU@c>~jGe?@i2+aCH<0IY!pt>Bd-r-kO7zOL&wO;0jKFNb^aPi1~z3Mf;m@1%6Q>U!=(8~RLlvhzCg4AW6!;)bx41=9n2J<{dC>O8V-a(4a-2V52d+SCjtLhww6s0}QVMFUBW*GH+**z}Vj9!LBm_6F($dO-DwADadfGXi4`SRTRI*M{{0Wo7rKosuedA|#XlH1G_(3_Juw0!ji;0vc&T{9eQ;K$8zkunKP=^UgUZY+y_ju(sJSz<9_o0E+;#K;uB6Op4|W06tSFK;+&#6b3<<1`%Lbs5nd{tDB3dL7|lT<lv5au35}Z7!1TLx=m#wnFVtJ)Xa4xBS|b}vGkgeQB6|)%^k|0ozYAl^;|4iR7{U1-@Vr$jNbg%A2;}|#h77Xof}KpUVF}UH|71YM@r;&uHQ*oZ2Zx|CC;QozT`=K_GTB|r9Vm)B~M|BLwx!C{kzEWy+?NGBr?W|GI{K{l0=4+>L>45gA6)InzMxeRgC<S(*4j8vLv#s;6wKudSs6$&3SVUm84XX2cf%+kNYumjw1Q?oQ(cj`uj<I+>PS!vU-q@A4Bi=E_!?Cb_cJboJgt%pFC44cJC5;bV+d!ZXz3tuf1+=%*@<57AwiCqJ$|<zKL_lu)UnX2rK8#IoHqGn^dui5A4kNone#jNt}a3%BmZ(dv>VeB(lqg)r-!5(wOx(7ysF>M>RKM?C-{{+KL;KIAB;<iEEYPnYmC^lGW;g34!&9CPdXCygG6Kth(KW6ao`*v@`n9=om(<s?x-m`YkfVaak^j(gh{yHBTz>z6$Fhk-_Y(me#pL*48s9tt6M>qs}vPC#I4S5&7qWLB4gtA{X;v*K?1AV-Xk?4CY5OrA}#5y`(iOmP%wy&nBcPx+o&rK&+I+uzEw9urXNy1_0^uYiLZAde8Z(s81d7Uge)au`E9)Q0Sv7kTdM_)LdA^sc{@T9?ZA)kj?G_ZPFxJf(Y9vw1XfO2-JlUb7?jiCCz{L8F|J2R#309u&|g`W6pzB6Kt=B8R?3Zpzs~uK{Z4o2X8M{v9V5vC5X_S*io&Vn;ll&TkCW>kwsEL+cZCP^6bRinHkm1Q`A`vrYzPZ8MDY>9*%K#Te5&!tER=jZ+sX#MF*L*o-=n873{%1MakTcF|b~j#b6ir9v^&{l)oWEt!&wxNf(9bNt3GNcGH1$m4YS>N+pgp>7qW5BjVDudh$4XN;MRvADLs`@R>>yq^1l9(rNPLthLutI=e7ws02(B1-bRjnriMbFx+WlVj5jKsnzjfNpt7Z=iZ7MCX8I_klN5(G-^Lir}w%o?zJc?M%GW&w)jmKQDo^aeSdKgQSG2q*@d(`Q`6Zv*idM7bwff!b5a)3n2>&?^=zd6kwH<?XR~1pAS57ESa_(g@W8yi-7|lF0Uc!Bk99|IZ?<4^fQ|B-8UV`a0ONKu!x0hh0n_)+!#jEuqk|yV@0TXl*!-DiI8Gzn_x?SXxJcfS$>{O^-W#QBWqPjCieBuN5ROQbPMC-wE+I$PoO5#=6+rwwcb^b|!%;AMe)warn@Uc)W|6*wf?uCeq}!1~5fnw84wU(r9}*&Pq!~>I1xuk&qI1YQI(cMsS_Ye)Hs&oS2bb%LaRY)5auns7Vm7L6P6{Aa(N!th?FwZ^?*N!mMI}|(v1aCXjcIgNapn;>s7`?ZB8Ipt40;W-sdVfHjp6KUC`6K`fhLZ@meEIKFZM0HtqX*o85*vSM#OGIV?*Pu=<JYaEydj&ANvJdfL}k!Rs&@4F^<NL{j5o4pl&TMQIV(nnv|yHm3TVk9?5Qa5f4ND%wp(gx0B#mLz4xH?KO6Kc>J`)eH;$wvBoXJdH$xxehv<axk>e&r2I}CR1M~YAgV!|HCU}!jSdohlNybtqx|xtZ@D3KhyNa(yY6=U?DaQFf390b=NfFTIrzS{<|1_Gv0FAroirqdiv*$WUuRTiNyeEFCyq&Z)c4n|7d@V+as44cXsvm>J3LhV`*A<`PwsQyqC)rsQ3QezKtO*2s#vs_jTBM^8wVU{1DgA*5{Li<5`YO6XaWQxRUd_@g-m6BaMrzyCWj`aJ}MNZiJ6lw3bGJw9u;afbRe+RFh43PMUv=EAX*M!U>5@75<w(EP`26W+De0uW|OW6L98NmHXNPJgeqRCtcre%KFhwG%h;K*sL42xl8~4dOC)hVq^8KIbU2gkD8<Com>w7A#8??;Sf5#+maa3kGP=G!B}Ab3x#S(2;^6pt@ipk4^nb4{=)E_?S67UKuAgIuWqS@x1INrTh=m|DX|l%x7|4de6D3fAK_rM^S?cjfo(ijO(N`y%w}o9)S`bw>F7KWaJYdHZ1N_~Xeq8ppJiC33qv!tKHFqCdD?4Pq{$M8OUzv~k84A?=MAjfNIAggJB#EQX3}OR{f!S;}8V!YIv-yuJ-$vII%udno?HU6uR=8*FkUeME9_sB~n812afFFN!Of8z2&=xmF_hRHCP3l<_VuJyx4hF}~I;zlwmPajXl32Q!L6P&Nl`h9}P!`FuCbUAN(gPOpfWdxq*SgK2#6fytdktOPzUS`v9J@z*=KezE6vaH&-+|b7vY4oOPlt7|8WF^}O-=}seISXe4;9ObB7izHIRuzon|uG<{kNt(mhh<k=aGqNltuv&vtwBSR0M-Zill4T(K+8Lc4XLMe2@P@wwFM6kdlv-Zx*Mh3~ldKPSUu&_7Q1w6s10SXx`#K1kvUW<%rc0s~<=&HuT^)+nTNM99+V1>yz&)FJ`UwW*f?Xol~z-mua)!O-~^@S%+kl1kd7l7}oMskUG?7%}>;^23UuPQ~USa*F<M>nx%CRL(pckmCa_u5tzrYD85A$8d)SlN(dJq9$Vd69l?MwG!_u<S-V!iARJ`KrnNQ_EXvSm9uqA$KgXTJ;b=@68j&)sAaO|csE54?G!dXF%@1u54VF18ED1tmGcr6N8hF4$I>3O1G{6B7JRkyd9V*DIAV4OBh0vfH0#HHX(f!=D#c^VcFRDh1{_D--ZHR*zL4FSlCHsA$0vS;Lcaex_fnr+`j|=PTD|!MLbUC$Zu`Jr5uY`Y#eEzU0)ORO;bwuic1Ip75Mt&N9IU1>bm&>zom}t{xfn!p-vw!N*Vw@@>?T+OOePMeh(|KkS0!^&7&`@iAvf$ugQH8ivbGkx%mb!c{YvQt>{Z*x?Ui(ej9N^NiKS@w;Z6cqJi^Sy<p(%;WW&IiS7l*U*sYN}*{HfP7Y&-%O=+pwDg{)Lq`7M$F1fT%JPyiet6A7f@U@#KNvNVt6J@B749EeTEgY%Q+MzGG{&#W9hwt$U@g2yf_I!X?Z@j*}>4~%?lCQ@{Hy^pcFr@2+3A%^3K@aN)82)|y;=%g|OFKP^5jCgO8bLV&d79w`HKcX>7M9Yf~H0A1jmn&%UtdYiWk%JDY3Nn0vOROx_yyF8cV^dGy&nkyM8#TdZD-@i#Gn~?&AwtJG!ptx3^>IWB=+^3UA1kxjcb(xbeto5t&*ZO~m`MKmx5xb=;5G#R0~}NN<G}BT{&JR{mnr<V!iW}Vgd->7`TuI-eVj`VP-A6Wv`X*hYq0X6U`K{CvOG=LeUzurLednwvpwJo1q+*j7H^-wMX0ixut2!K9YoWEcb9;%^c3D7yFJAO%?Cu|*m{a0dycJ+fYJjMUWeDy{lNVdNFp)lNBmVc?gbiq(Ei#TdMyf#YV!b9kInHerj8){5hjstL;JZ79XWyk`977SEf}y*hH@pH0sk9ST}_>54k9UkQdq89^hEgxjcpmVqUKR{R<&UNSl0Nrn2%n<Z?d)+iKBqf6hvdn=&C2l7ebj{Gs)jDF?#3!s6Vmuh_dRVahEkEw#_z0FPDsA*M~@%$l)Krlh+gtP3Z4_a?8k^u)|3NAysgZaw?@)1jsi1;QIow8q=~nzF?j2Y1%|ggKBf9+p<W=NP~(Y%BHkoHuT>nVowHbio0O+IIw1Kv3;qlGcI5Dw%lfLCb~MXqo5q-UZ+~%WiJy2v!&}&Hn88eSPX2*7l~6}t+?#Af>PlWvPzM(vmSI88JUluAbK)^vi#4f)6jfsj@8IwE{0OY(~;W62TPHC4Pz#_VJlJjCotSe*fnmejC@A4WYLarz$t+$EW(@mE7*@0Py}&Hw-@b``UIEQFhLdRFc1Z3NP(dmorx?LL{T^+1nIKdaU5W#CH+z!PYb#s1rcI%R7@K3G^$8qzB?(&C_|B219aL<^$EK;2naZKX7g&=JMU91h^W;3IL&Zc>ZdZ!j|77buvIP+BOE$7LTFQbULofo`D#+zG__GPot_9ZVFCs&c}m|$X+hv{R-=i2IV;KKR^6gDkTR3U|AtJth&UnEPtvjx9-s6*=)YbOQO!7tJsu(X^c75QFo>U1W8-8QTaCB@5GBAYNzne%5v;^wZK-uYVj&M8L$vFQ(M;Gzl|tQog_sh}s2RO0hVEO2kE@hmb`I8X4$#H8D71&8X6cHX`>PDh+w8`E+v*yfRUE5+5;^aj6G+>GjTMc>BmtB}t6mMVG9;@oFDEI?X8n6ATGvh+ZS?Xe4FxMy1;0LjS#AIcWm5HFo=_OP!Fh-~bq1UKwC;$Db<oB)6?Nm2jutEQ%2N5d0(dY>YImDR2}ugkxvwU*JOuXP7uep0NX&_G7MNkPf_=C5AjqadOBC1uPJvzcM4^l5){qGi3B(BBmHt~Sv;-bYQ01iR{2E$`(WYWC;>kdhV%zMChG$wZ6B9Y*7BW?oqNW@|)qD`}Vdfodt8*|Hn*}XbE%TZTcG#S3#N^&Oo};*gN&Aj*GXfWW5JnYjjeDtO%q`$jQbsWM$TXSQhpe?!{k>}1qX##t0(kYjVi1VXJ;1HT=UB|I+*OYMu`y}HCX=sHxkyVK8~Lg;Pj*3;$#E>a%_h?zs6h)F4>669V|lnmmr@yPr$b*;0?|@RfB7I^1dxNFGV)3#_ncbYOB%r0jiU}M!Q5WRvE^fDJ1Z*nb{79CDP*c})=gz5^plg{b)VJebv@kt4Dl~%wlPDB)?l1a9MGY=@DW#fheF7`WQ&~D^6ZkEY%a(Id3h2j5NYS;>Vk?!g|0d~Ws3m@0s{#B_8HTh>)n8G3VP#iCEcB1^!Y$0y7@iOr%l0>9r_n9!D-%KBY;3)AM-<<`Zyv^YXgZ?D?rw1Ql{0tbg6pA16AB{v=t`yo8U5_@}~_b_M~*l?3=PbE1}OCf*@Vrl5d0DqpH3Lm#)w1RhD#po@-qnPhHnXC++`b-}J#jx+$#<(%ve4LJ=8NUw5<j8P+uR6(}<fi(blWsZ!53_vQoY)_5@+qAIS#Wy(TA*90_!O$y0MaoN@I3#U>{=T2jM=SNEvoET%B&M8=IJjke4O7a<8<YtJQq_9?Ym$SK}=Cmd`e)ix_wwLAWqT76dq#LfPe+ar>p|W)hhjTtmuWTpPSkNC8>*!Uuer@M7;u};TfC({6pr-GALPrL{1jg<Nx_K<bND0V%|2~)MSdvfu#7?>w7RldRME^=>NQ4>`LirAe1&{-<ne)+so`Cc3A^?U7WLUjMq6o#OaNHUs@bOijK%E*gm)yeINTOQW%dnXc4T*&jtY~!SY?TODH3dz5T!0ze`6PUmAI%X!Jiicd?sI^`i9o@edQ_@|1VuB6Mj(A8fkhZi_CEKjPHfI0%%zBhQv_wSjUi|9Z>olL+ybSL2s$$WXR(q#q#hb_1H`B~SwAbOJ`I+5v%vBV@dc_N4@HAE2jfRALu#;^*ZWwVJI;~QSe)qCL5LhOS^u{uh))wJxb7%v3i&}1D~|h>b;?m`pEl}oOMFZQXQ99b8y6pR3`9o~D9G)l;bc=rtLVm)(Afz7Q9Ex4wFGe^q~5(2*$w~EbYbh5hZuNxTL%b4zycg-!Xry*q^R=o0fJ&<qB4)d;LU+DBnc#2bYn*A$v0GddJgXJRw!|p9c*goi37Y;A%i)Cq);W+E%U+3Bus2X$8@gn0L1a8D^Cd*sJjQG!@lO|v6Kz5mJzD)8B3l<-_EMclldV=@HXOq<ZT4ki}7?0c>z)afrOmc;M^m#cg@eG0a|Va&iH0XAff|lpz!9XIUN4y0EBD4o+?F0%nIwj&VZv9j<UA1{vwm6pg85OgXFf6D8*IM>Yt>8usFbOG@yX3<u4dQ4JXUFK;AWAyplRj44`3(XRkqGu0p!SbS^D)ZxNWK8g8w#W2>_gL8H!qFTFBhFOoEoh?5otp}A<40rchJ#aVP8?aBS*Ahei7=?huhQ_vBlpEhJ5JDm0d+4z8oIk03A9#LtNyH0XjS)n6`J%eyCU?MCC>zI>jOHw4^6o{H#Ex^LewzBAeRk`6i?@KtS&KYegpnCy$VgJ1S1cIFiO9BEhK=&~AZyMf~6-h!^=1XPvt{oE?7>VS3;}2~-J`$vVO@_1zf9yGb7i1gnrfmenO2Oo@Oh~sJMQX%MxVUgXJV`PcAvAg2N3_p60A!wF4c1t;5R8Q2JgK5IOqtSFG!N;4Z>%{#@W%_7!3IkMmP_lkXAS#^cVVA*@h+d0Fov|g-{lg_p=*H6oZ*5L%-3qoV@qW2DifK_;Tay>JT}p#;RUTgclty&Lx4@e6rdcKV`jW33$J0r4hG&aqU)z184})j+_Zn^oG?90f}#*#2E_040JK0Qz>@dGBpc!^YRyGDjR4&VH{Tww#>+Hdp)}{WM!;Rkyr+SuMrD<lGr200*eY@l9ff@y7xAH_T0N>=o(;><YiFKeJwl5}3mHY@Zf*nywPPrS8N*Xfke)_S?P8Ld>~g(U0)KGKZbe`|oQ_l`t3DquGW+|q8SAuhIz)~kvatX<GtvD8pnmXu?XbnBiA1%Du_i6*t~l7`yDCt_OLl>?Etl(%?wK!k8A@Y!m1EtfDNgK8cKHr5j@{d!DrPM-_GVWQ7?SUT*6+@O%q;PM__VOygX;%gx7qHR16Nig_`%&Zse#q<<<|~eQKVzpZfmYdjGOHAH?oth1Gh{9v*vOlGvomqq}ve0Ds@r*nAGx3$!-zC(ukz(tr&)=-*J2>(f)^rrCvtw@5PdS$zkDQ%NEg#I_m+tZxmnSfC_O=mmeC&%HGZa^*qmP{mwtom?~amSMeuNmcfn=o%~4x5?NND_W1q?lH@re>cvu(wMsUdH#QiIpX^H3sDC7g%jByh^ny9NsAhn-*Z`kV&<qNPt$LAyYFKYHM%}=E(bJdo%2^EVZt7e4j6lu7-<t~k(wO&p#sjwKZLOzzB9waz#e;G4g{mhrYVH#rfB|GhGeuE(Xt0sDb;3Yy_B8%jIwN2!LcfI|i#ALWfJ+bL=uk&^;qkX)x3WO;1{f`QBS`&^$Wl=z?N{Ya0{I~-qRo?`j-I9R?&nBWhY+m*Hk9%g*D>*|)M}>_OD^616E5WEPV*`K5Px9Ptlx2-x^6|SQJmpi11zE-T>X7&Z$?~$RYo%mA_;H@vMTvfh~yIyIx%9b@%tR(4lr=$X6Nih6mW(@E7oce6a9NkHmhdsf=<g9-jk28N!RVcpM*r(18yun@TwcI&z?V1t>$26&d~pCsJ7vk)bDCR%d4F#>i?dRS(8=UpK(Q7-uPY(?r9UyU#DvV0HPc`pxW-N)uXH7%77H>3@XU`EvVAGn1NPsbX)RATbZ#}_P$So*it9bKD>4(UHkv2o})BBP#9{GIBjW2BQ~Qy1D~ZmVAEEz@|CFt85f4j2EZYZh3tm*aFc7buD8{-kh_3a_+j6J`kzU+1rGZrdY3xG_TSvw={w)Ky<e|hl{OZw5mgTkc!E`t0Zu@H?Y>u$T+;ZV7YBU^lOrl%liAs?1h;mFoGBLKVc`tlZjB->ymSbztE>gAfK`jDWXIA{Lak|STv__f%x>r<4H5SNY-K!zyakT%SBO9atn+wiGCi}|DhD_7B|Dvbed<4^o2&D0oFvorRdKXHK3Ub<o5V19;U8BRUQX*9up;E&4}S^*BzQ|&MWc|^UUF={X;apt0hl9$LF4yvOlqboas#?ggQoi<;F(KEdvtyk+!@oQ&S82H`eh*liyFkv)o|r@>)=>n<^zxdl;T7TO~Q@lJ)wo4>cy20zYimGJ5tmKKx8C%=6%@~=!;|Z+Z6$@5EFO5B7bEjbRrJOOfc-zSrGI4_Iuf<EE@;)w>)@n&L)!~1Q=@YkHUa~x@OkZV<K7LF!+0vdZu{0<Py$B`G+@)Aw_6RZ5?^{JYoo*Gvmmgb$jcYL_LuvlP2(fB+xHJBbdp-MsF(lUv8<|h7r4<25eEH=)?GtTE_w~7D%8l<jKy`;4a+|x}1_z#SV-VsKB4DtE_Qh{t*#weeHickflXf9e!jc$KFsDjl7K&#*h5IO<T57zkqe4TDO!CM|c7SJ+PtBK79Z$;Ppm^(xXl#GQltFgpghD2{L<ug>pJ>RxYi&Q4O+_V%1Rhid8h+Qk@Wg7OlUtaA0Oq2i9%Nbc`B-s@&_5yRG(13xC2q4O*iGSW+Ym4lGG0+7Q0n>+@a*LwHs%Gjf><Ng_vha=8B~-2MrMrOXHc8U68X1O@tc@aNCS69`zX68<cGwL1xAA@PP2#?;xj|DQ>DRD=hi7<(z{gqY2R`1<yAW=dcdW~(7^9*x0SHD?q6H%+Iy353;M3osvb9hT;yFshr(|DnS)pRKpQ<ZZT!tt%e&6h;@d1V|Fj0QTZ2+R3ScQevq1ump>ldem2y5TVr};z9l?iG188LAEbJ+mHeQMKT5;SjGa{JIFhbq1XPylA;_`v2{{gm|T^Twj7Upme41hRI~stw-2{3`XLZ5$ssc<I@Rvzxz+kg&_+o%hnBF3doq@p;}3he{s&U@coJ+(m&<Jjg4mriU>>Wm)ZuZ@iIh=lr5HNzp_S&*>(Vug<&nSR;{f@qwDcC}idzO>(cXQHQDg*ZnP<IC^Q2T20Wpcc39CNKlSjtZF`Hj?lzWNA3GqV?-Ns=T8#N!1o$pA7P_>CK@lAe@?27ym^lQ)xJtdB3yHx{ZBnD?>?pI?<<b7*cut=JjfG@vqd!{4Zx*H!e4zLFJ(E`U`F$s=gK}0ZAOse>mqG~Fg(|w7dT{U*HBvp+wD|o+hD*bgBD)7W%pco!43|{F;yQG0)z5k9UIdVX7lnz|6YHMJ6{#eY<Qv<$`L=@Ila1?i;N020m8sLidu2FIF*U~2(MDn3&1gFiaIgFx?P?T2t{AUtcS)5;{&IX;PGi@95(RziM)o7VOcvR2#lx=!T6=;n*X;s<)r(J~si3cJjU2kDrxs5bRLCH!3<JpyTc6K&i?d!+g(v(p_sQw-os}S`HCb0<Nf?XHp2Ocqu-wRo&TGFXw`WiN?)4su{flI$r9A`)jw}Yc=as#@DUnlpU`dQc(mBP$dll$H?h0eAuY)#VJV;@ojq-1}@RiH=|2|Rk;ZedtB6{vacc~Q`%ayZoklDzJE&n~QmvZ_Z8c+{XJu>rjZL@I68Mxvq6-99cdN2P}~t6UD^@4RBXFrK`Ro4n)o>r829(A_fiQY<cpiiL))QY^xK`n3l9=na#G(~V<H6>bb?RkHlE9%!z2?=B8~)R5x~UQBU95Z#=XHl~>EO?QF_$Sk8|J}cj{!QnkdfN>K{%;X$=R4leiME11<M!j^0)hsG53P6EuiHnp2K-w1p(g=`B5n)+gm0y-uq|t)dl6jULQK4qhOS1hja!lhHw@E#R!^D=X#6S;9Q8<Po0|CuSlewNeWa3!mjo-7&K9n~M64_e{p2XPSu}@o$b48<NkvP-;@G4S8$wffbW>B}h70gl)P_g~X61oirty)dW?U7G{>205X1OYT#2;In6kQ9{MKKSey#&$+!cu}6H82%gy0kEZbEdc^1{k)=V3J~Fmogt~#xC}EJ_u@(w{bOnwv=G%j!7x4|emy*R=f{6CDrt)k%S29Ok;1hX{xtHJEDF7mCBemJQuO0Gm_6c+;t$pq;6xiCBl&x$_)&2Z4P<Nt&zLKHTroGHr_~UpYI2H_^&UT^K!FYgWZ`RcmojITu6zqRJsLz#iVd&YdZ1(<+@DKv{SjX3((=D9r#)EVU{xRtu6+4~FA9GX7IkNZuq$+I?Ql|;wmOu^MXiULTrlw52|zvsKd3N55>%8!m<10f+xK7xw%}xMc559Z&d;xo!NEkmC$%n(t?VS*JlQQBmEaY;^u>2|kcl2cM{Ank$d1-s2#*@D*A>O~Ml6pTMICRKW86eGENAqgB!FAvMQ}(+)!zdI<6p^Z&V%V)`dk#9buh|uH)x}P=bcvWd*a1*l-|wzyZ7FfA_xLBtx(q7l8rU;>puO_!P~zAw2Gf9584!DFZb6o^hNhw{4JS_^@yO}XM#BD<f2%YJ_wwusFCkyk3{l1KYx^7u0Lj1qW8<GBAZWi+H|9!-{k#tcm=%GP-%rB+-&$N1g5Qla?-~n4&q#nFwRl-pVfmrMIR??-`6C#t5!@BEf;t7B$5+E!-&g0!FZ$2QS9xJyw@hbF2tR>Ogi>byM%E>c0TX&LU{F#TPo0$cDkRn3q}}?`OguaBA{hxQNfQKy(e!aTgV%}D4Obu7r|OdXV|UG#3LaQKol*V2zWAXp63U}5=lhW*i@F9YEcrO@d7dp9{N}p0BpymHq{|AuSGer#V5L@>rcxd%Y(ZT4n!lZ?jgM`mZ*zW4c$$<GWIgV3DrSrtKZ^ac^^U_xRmCL#k@4MkR>n_wi<11z-}i5uoH!KiGy-E!yot@_erLU!wPWic|b5&fAp_6{@Jfo?hh(XKf0Ia58(rmu@od~ZfP3%u*_;y6r`xY6l0vP-)HZk0uVtG+p$)f7MBczccSpJWSKvV<Et$67&iC3|8(!60h+C^bwUTilTo9t?f0LstMJqUiu5TBk%D}D@ID?aYKoIQ?%_m=MO0|S=RX!{UTuKK7Qtb&2~CE~eko~jP^2ebRD1Dc5-h<D(>+*I0&qk!CvN8Q<`x23S(z3iUBHC;6i~;66QU7Vf{@W<Nh2YsDnO`Hrw4lk!vRF*0^K(Nw>};yN2eWLSI2mFj$bH~4>>c?dKYvYghPi}f>iI}f%W5oQ)F`niL=fJdAaw{vD|iX+T=-*UUO$`x+aujAW%v(M<iP=U%yj95dKcmE9j&^hg>mM2f%VAgsV7EhNL4WW|hA$C$AUsR!le=@vxOi?=J-$Z@x?HT&K{}+e?aH@r9K3*xn=vM<cT)&1@m$fC6`?BbRv>0YJw*8`5UuSFb-IUg|r+Aruj<eF=pJORLg^Ez0y}oHyYL2R#$J^UHnmuYKuw_*kNWqNbL_HnQs7Ia%d>iyoh6oW;Yp;pr=G<giUE=1hUn@Lptj9g4wN^vouH&i`Gr2Wfj&F=mlL13*^&$Xe~%89#m`E`DC{GlYbRJv;$w37)aE@l&mFKPqHkfKd?gN2cbb2B2apMk~lpju2Z+OSSeX(2GMGatw%s;V3AKWf>5VgNBR*D+c<fD#^svOj)mhG3VhG;Lt13ZqSKOupk7IV){6SHM=4HqzD&V{1!j;nq9Ii5CfpE<Yy!MGZm{K)kYID2zb#`Q0>@HZltac7FIYA0woK4&Gx$OXz|SWc0wJD4lLi*7bS%trCA>1Or)%wJ166^8_fv`u67LHh@Ux%hrul`kdu(y5*hts%zI}NXKH+cu6si9_J$Q=itjVevbn9FgwOU@#Znm38?tVbgM?On%~)5I&udsN2P0zSnSkjnei)IIZBDWq;Q)Kk`S#(<6SZ~NQ>41n{;;2$BWjUqCZYv+h-%cPkLZX{Z1h}-lCT67tGCn5yU|5{cXHw&&3XUf9g#Qqph3zPF4x|c@B6Lam*+ob>N9tb`K3(slI(#yWdH{`uUpzE?13Kh9Cm6I4e>S7HknR6PwHBcKqdZk@}A`&qMnkFzx9VjwE#m>m&t0uBikBOhSNvzV49J9?n7BBu<n2y`ifQFODJr2PSf3nxJ~#ns2Vp9)`$?>uSFU&`I74u#+>-<_Bl||J=GDkGm!+uWbhH#>jBW>p<u1!IALR_fiTl!^Mw;+cLx$sFeVcX3$ENz1B_&I+RFCeWu*qy!m1sb&IsmPW7bb-xa4mP3i&QJv(YNDb3Zi;G^6Ows6&l7f|MdhkXZo4`J{*{x_licit-WRa57q;YBzNMy?lGxL&ej(>-NeE&g%R$*j9$_pw7-6`w9-l&l~bf?<zwfv1f>PMpp6wA==f>{B`9ydTjqkQaJ65xDwO_wf%@zJ}l}6Ca0GI0JQ({N#P!x7JUoPUv!m@4)L=Z8it2M{Lyun#A}|BE@k)7Fg#y2D{}9dDnJeMXvMQ9>AIufyX~srSV<2O_VxmscV*L|dVkx?Xc4~G<Fri|EK|k-R5VO?(U=iN1Dwa9Je+3o2FJe8n~4wpb(nwN@X;Z_XM$E~c?qOcUqhwR#5;e5z9Vh~I3`9C3hFD_&I_3){BwFq{|Z<Kn|AvmdVh0Q7JA<3!3CoT8lHf3%MvW^fSPf}6S{P~iNKEj<~%05+-ZIg2J_6GK~s_tv*mR@(N6`q|Cp4+jC_(MiqFj+yi=c)@W~x!MY>T2t5A<NxF~X@?90I02OiNuvIoIM{qIIdWS6{UMa8Rj2|Y?=s^_soqlks(V-(y;ey52wd)GprLPTSoB%lH{B7#~XQ4U?nV{*KexjF9-Nn)Mye31SSF|mlU{XwH0&wKN7Ap1}@fy(O&tlu7hU}`o(G3A%RKBv1pPN}4>6QD2*4<qI!Y1=;N8it4JFMJdwgYN3}J-HbUF<$5G{vFU3fSlyl(FNGe@bEq9bppQM+{$uKOpC{Zwmt-J(Zg;~K)6TN@p8dt4uWYR2QAbPTh%Q<vs5DF{8EHxOama{DrpIP8>I0<AJ<OIPMTJs0EcFh=0R^!^tatImP1%>owk?>MeLF|(a^h>3Jz%Mn$HGNeN<%@pbI@M1`j^og0qGTuYD*(ny`^)i=V9@r3;`}m9%}~^_V_2eZa*!^u-zT?{hPGBv_#@@w#OgLb+_~ncQ$BSz)9hM1@Ac%1wF=%v*BydBTTf`i8MwW#Sop#a4x@Lu1<XY19Bf>j{&I1J>qpo2+%{ydosJAz|}&bpXc;#sqGgEzfe9!j*%znwf8*Yl*_#xS4w`CRRA4Qq8#YuH1Cy2%HfB8sy)^0^-Ls=)~5E$qO3e{gk%mR)WRl51=N(aE)`yC9H~4vHZ#1sWiwxw&-*a<o-bQJAD9wjg8+-(0<#FWaQX^ofZG4;Q-OU#C(A)O14ml@O~|&H-p3V0kSFVQ_TH+E+06#q9RX7Z)5;gr59r78HCRd#OQ&`c$!op!uF?dfv4RnseeQh!r}E6IcCbdUQtdN&v)_84tMQfzW0q$p)VsY6nA58{*{47eAg|0SV#sf#zI;nQ<1AWeeHAGtcZ}5i<B*Qy0ydzL)dz_RQk6|PpG@*GY~;44Ol!qp_*RC`Hut=UfoD0PDhYm$+X3sk3UyN0_7K;ep9}eV-=mF**MVTfjKal-A{-c&obwl3=C9LMMHLAPQZh0IBwKZ$h)rlY-9%@D+&4oxVuQJQ`@ZkW$=!7fADzyFt)&+|0%4KS?l?B2IN|B^OMVOxni#F&f;+~$d+H0fU77^;Jx&m%`eoc4GsBjiSesq$;7(>M!Zl{2GQZh>~A#<{rwNx1+D<=-OcU$kYKS+L}$Vr#Eqhzj0x1?VN!N)IfE*&*%~wz{8vhga7yJhY;6oZP0!rq!oO;PixpdfI;9^vlJ&W39P~!((@VIAQL`otbeWemi&g8HR52}X1!alQg`(Syf?XDitN<=L5oJyH?dSbK2mrS(3DFuvEKQKr^!_IpnS#9#6L{D~L$0^1cGD@!PO_u|a6>H}67Vc4rGx>3xlp|(6%OEFqwvm0Z2-0|x)B)gg9U~)D;}kql53BEv?9tKVYN?a*!rlT`~r=G&cG9CFwWKkfC!F)v(*;XyzwxgP6?IVYS5WB6}VtL7F+k<DFd9_m+h4zoRwp2z8<a6kJ#@#sp8>wjz4eDB1;Q*=kU|5M^qkQ;3tIbG<$}n5x;LfiLyPU0_vz?4iixh&4sPEKAp?4*?cQ0j!4nennB@D0cC;utsE3!&8T7A>MVFFE1dD@$CT;?E3e1Hq=?zjOmdLpNk)?^Qp>n4c$oL0sA_bQ8C<8JEF<Kz{0jY?Kar3r6+`k!Z<}4|{I^9_B6MVBqXiBU`zE!cUAihbjzjp17CQyylOi}eGzG{M2}9&ybM-dTkG4&WAAO9jKJy(6%?bs}ZUrl@F3xyHzi;0d3Hr=v+IE$5rs5BmwQ@y{Ed0*4XeZu2^w7Doh!CqTvLl52!Q=vYF{U@bE=+ckO-Y+&nF*$zjQ}-xSCbAl07(g&;<*4NxLJ~Ei@`^`nEEm_*))+KEfWfhRO+I0L)C|kpc5beOHyTqY_ZdSMiW7QKqX#CF33e%7cgAx06|kv4{K@N)(K4FQF)yjN2I))MM=<?uz+JDN6i-+ey(wg3LHK!&wTAv_i$?&bWZ#?qwKAUu^qn5e@_iJT>Y_j*BY$hbo3;@z`Sb2b`RiH-8o$mnI15zlHG9co2IH#iTc2vMO&&zo>!{H=#Z{C5C!P-PuAju^H@s8ft8#Eb)cA^QB{~Vi6eu51N%4WEfA^`FbH+86Dc3Ec#zv5;!$ylMWF_qP&v-#auDsX-HX*D{}a~Tkv&}uyO`d9g&M{Ey7iOgEQ0u>T|#;7gL|z%ch`6(KS_)N&9<zF?mM2&l8cy}7LmHF(qm&U1YAwyge1!$vNP(rB*BT_f?~6H;n52Xirb!ZtJYX+CNlUXj>JDl7~c6RX9NcIVwnV{8{u07@qQso0(HZvBF(JFhl$`F#v>UKZ84rJa>I&?VT?FZX|70iBKY9~%>k?nQoWxz)tdI#V8i97jR5BAI}H*9yOJ7_za_Jy-BL{D`U(K2N`<sShXBLubi3rnQ#p|cl{UzH_lmK92;>U2I-juu33yXzD_hldH4Bh(3fjM|4KH7qV*ZWQ77LkY@%D2TmDL%*)aTTI(($_}Vm-cz7yImQ^s1$;dWUSN2&Ed}OI4T9fhTNVQNort%|ry9Y=2v_eE6%bwG<Xl-j1WZ6Xy(h{Yo?SsAjCA7pwuWON=~?uqx5xgsZh0SgsozFfKrP@l-0H`xd+sk%$R|725&xRCKROh+q|NeKuW-Pq}K?jn+q3Jz|BBz)q6JO4l|h&TPqS)+<fYhOGG~t<e2(JB0TA0itz@lNhx&aeUMdVfHKrEE3_Q*qc$IQQ!6uMl-C36Gi$M9D4YwL1F~WB=<uX!FACwGirD>gE&St_)S%ydVoY^?4PsTC^(_k1jgXA9pKvU5I5HQp~*%Z<P3q!b~HvNzT6P_6d3UHfCNge7Xg;*fNv9agA7iW+0D>WmMAKAs}aP)ySvgXi!orzU~EDZ>+--WT5T7{2Ww+ifmr@}*!t0J;WKSAPb}##f|a>DW{O+YOJu?NAwVFP!aC=cyBc|f!+CYG@op0)?Rk4uvvaA$<MI)v*XHex%sIFiUxf%8EQ<>EDYcp(y}BAT{;cD$<7%-cczn!P!nlXzLF?Z{I(=7y>_)G$n=l{|Om~e<aL!3(ZX6FmD%*3Nh&(+Ix1g(Bk#!jr`HQ*0@Xa$M%e6qENulEdiU1+A3plVeN_iIUsbJ*bJTQPgpsF-**QuGa@IxM0@?=_{Om&gaM#@0_i(gPqJv3*y$jf|lFo~LCXfDH+sT%9vdON$LT6Jwr(UmAO<RG^@bqzxdDxwO@#awlpEms-KuP1z&{Y(Gu%Y1+HZvGG_(R4Z&AS{RmUxusho2*t<kWV#+k6nPa2fw|gfgqKcZ#vG<!2)ox!KzFfaFnVj;zbJCgM*-)*5k-NEUmj~0P+vQBEs%Y!x5>E4TEX|=0qv?UKR4gO~8wFpHf)FcGJqmtz%4wppt;gez%sr3lHC)d_-6s$>QI%LLQXI_+&{32o@HU)SCBWfVB#F$8bDOPM@<VrE)jjTIyEmW~BA`V$R>R<gPm`uOtt-V)H4EJ+LlVGG%Mw^Ad|p3b-pi_nNfnI@MPFadz-ZG+s%|!W86Z4<c#O6s9E?7vSMo)*5=bKrRSDTotPm;;an04#IzR*U4_Y#rI{}7&hdS#QiIIUQ9loOemC_^nw;p8$CX4+`$wDhYA7`^A$lah2SneEHPn#(<o{70lTNJRw2Sk2Yi|XwKkdjp}d%1!kr%DGZN*4mDw-){uK5vs;H>vw#XN?1wH=rst?8RnRazXeqn{QnAmGk*H(R8j76)ZG0Xcd4qI&cv5HQy5Ujs1zZq%HJTO%F<nKIwczajK__Ks;yo*nM7kgfeId#y0Y$x$7Ff=Bx3!<pwQ6~8a!HVRPBswUH=A&hbV`KCbcV~JZn%j^g<VXK@M|hK7*TRu-YYJ(c^K<dHvIIa-78XJR?@Q>c+Ea2c9`oTj>Ll3SOIDmq{0;TwQvFzm0m@~sMGAce=3{`@+R!6GK=3}eox`mHUP6qRE2*_fN9u31{;~A<Lzm@=_olfVSyg37W@RTQOCK)_k0r4jx_3LXpRO=;d%47#m9n*&twtDss<qnVXe7j(w8f4^lC-ObBP3x`|LbvWtYyY^ZeRq5x^iHy7a4W2oIqsSbHd=J(%7_&YOr6Mg-OT-SF`8xWh0P)RSo)e(`bRk0nfXi(5AES-S3t)-yOCAi)#%jCj-trTt|x`<w(o9+4?Ib<FW$0^JBg-4W~7+TmC1-vWO`EtjXX&F~7@5c`hI!*4McKW`yW3Yr0JhnA~gaC??=?h)pWL)ypu!SQlIsKEDw+=Sh&rkbjCQQxX`Tf7PyPO!UchZ*<Oi=FmCv<q-~J)U15s6eJL3ja(2h%7iyrdjYoUeDXWO4HnVdXJW1R7D*8N>~ktNI^uGqAJCetKH=G(dA#CI3vnCo1)oVWACdF%$&-*misw8au&$Pu%|`-XL-h$zyb20jV~ZLzg;S=djzc*q>zE^26;3taN`FjrcV}9uiT>_=4I0xaG{V>-mDzbV`mdQDg*g9DQB&l0d6Es43&>1zFI~~b)0T1*^<y}iGukUqTuLy<LA?%04mhR@Y0Y<)8G%K<UnO!7($eB@Xav9EdF=#dKo-?Y*3!<jy_he#<8PWIx*#0gJO?J^=YP=Fp;jEPNM{DJfuOj5Iq>FlCA-e^;C9TmH=OWXl8Vql4ARspp^oE=urZJdBI>FYXe-vW)ac?HBJ~esv058xjw5ZlX{aG<E{taP1;+Gm8LW&=IiF2V!3$SmuIr{kLJDblM#1(uvNMut;wPP;1p2twapg)X%M(l=b)gZWOPDzDMWm=S<M;#FWM8{fDLXQZ+8J+$-H3vhUy2H`RbNiE$Fh)sT)99oS-Tw3qW}o1W{ACz=@kD|)5r7@P!b}cdQ0)~V!=}sQkPc_0|G%&khi2lMa1NW2NGLPsGhAA?mfZTGEtY6c#0&D><EVtaDm!o>g?r_Aq?wGG_ZJ;MK=?b9L>`3%v1^NkjRaitQL1JR`d@l7&Dw5nc><jborc(7^BR&3Qn*U&~N$*t{Y35-Ks=VlU6vn0MKZAK;9x%)4MwMKw~47Ol!bWM1wx6$%IF~P?7{y>jlFp5n<SMFtZmDhRX(DH5T&aK?5;CRCF+0N0K0V23@JUS08*hkW$I7Y-Ek|yR6b(Aw(%R3BLv$V8Ec4kAR!{Uqu@9p&w?(iRqw*z3?D4B{kwASf!f6)Q=&Sj@0S@(;!2VMl!rh-(Bk>;Cwe!Vv}N+-c1b-GdTf|Y{x;<v6I6?(ya@?A=PEv-XXDq3#z<L8*se{+)y-O+1{*+?UJ#?hUn_0M%bt9+-t}I#+NEd>G=!g?ef<ory8dUV2~E%kI;NiW}`y+hU*O#xC#(o3Ka{HIXPNzqYBZ+B>s+~C72}nc`b2S&k+gDZA~X)5aq2ourJ*V$kEQ#oO03_nu1}uV+*;`$m%*#&Y)}?T<Z`Wf99Sj0ya|!U!hKYdp0zjn!IPML@wXsxTD8?RBiE2SZ_+g_f9IYLhi6j*nL2}_Uf$V!dGWiTTW=Bm@pPmXbiqAjl!32@;Yk|PWm+7Nhm0KuhZr$BnCTlf|YAzD+kgc@3?F52nWg@G2|^tZBn0R2Xg<GSuIJ#qEF|Ee_R`#bKzQQQ@Cm=AhI+v@gSlG2JNwY1lq!Os9UoP+Jg9y<OwjDze*pLe5<)`21dQadHcmMb^zYDVb|2Q-H=KUL70}HICNr|OP5wa!hHNBv`b#i{iF;Yi@xh>bCe*^u=H&@e7bfm(G2o>UZnby%yfpA^|*rc4xaLgJyu`pw^7E&djS6edS5@&STq86R4HsI)oJS&Y)mLYXQaPAxIjV(jtyu<jF-2AO@W=ol3G?PVN@vb-{S;H?}AVP%R_m6(TeBDSH~}@%|<Yw4W`jn=y;?p*A)oulPe%P*rr@tEHaU6@H&=7Enr>|Jte!{<#O^n$|HZ;$t0vK)u~0pA-G<B{Lp9O?V^O*u|_RKp~s99Yc##KNgds*PQkztT}^C7AIW+8U^6Z{?~HuY7*6&CW6V}v<zzr-vA*Vxs1OJWQ|DzA=y??T^lZf7q~gR?1!&|Kt6rq$mQo3O!5zs>RPuSiLsFW`0VbAm(nLAJ7GE!*la>64i!+a?O(})Zi0m0mHesANqm4~{n0Lrp1YF4Y`bXLohb%=zw-~sIX3dVtI;lzjZ&PfWqE;!5=rNHTDtd#QQ(1$d1k)X8!$5Mm;%n4@25z8kiJEq_S}-CjI|T-z<svbj$b0M8r#w`NX_OMBiq&!^v6iFl;qTRWb-Z(=RLU6H@}p*d)fypMVWEMq!VgGyr#2{Vnsk7!vh~XMLJoxoPDFbO^RMTz7OI$aQccN4#_kgCJ0)j`!#7F&Re)oLszF$y{(f=2M7WQx@3-pxFCs(?o~U5<|3kBWnu7KVo%h-R;CQdG=Hd-fqrJhF2<gEbM1+YGZMnrO{7-e$pHGj37|eNH8U)Lw!ImQFW&SRNvO)q8z&Ru^d#x$L4+O;Qr3P)M_|-QLy_f9(b2y{cYa1HYv$Bm@unARvZ{$q#on9iU10!dd;1+Wc=1{0ACIn!<e$VJ}5E~@_%pLAC)Hu4$)5ei}F7(^|NuPExall_qrpx1IeDnVQDhBC*;(7|irnoTmV?L^H7tH6!TRq>Q%xg0b=#RZTnFD!;k6ilpgihz13nmisorVge06I$)6CFmHK*aX(lE!Ob$6H8z6v9x$Rg2`VIYP9)A2G2Dq29Mu53S|B?0d&}G?aWP-F^O{4*<<t4(oihF$VJepQ^xgBtaF)-2F&gpKQiL7pBh`Tf4Xrt+|Y22m78$@ev251<|AR<$8KYtwPPwJBjl#K#|SwIDLt~88jC4?Yb7IA_qSHz@|-V<(y=c<74_M7V$^p&?{b_5u>3VohwQ629EnbLTu?ESc&dyI2a1k_p;h`GEc5lGdR6X7&OguBl-<kZ@E)>L$YENC2nL2f&yPfE=X%e3g=mg?Yt2v*NszDKFU$k^XqAVZIJmR+STjE17wl^d@-I<z_wvw2#@q?0AjzCkmsMbGkQlKJPK}U*pBaX#EAvkwqcddiNPb1vP^Ha$@0^5<O4m)xR4sqWg<Dj8a0Gb&IuC|hhnmf-;j&M2^H&6AF=cfckf`4I;%*RjX2f#j<1T^2le2Qe3_x@TQU2#P(lg^cc+zoX9f37knHw^@BGVI0^M3#Xo!%myS>lK<ZD(reLp0Z8=X%m%}v-jWY;q6HKs4i&)nIhD;eaQf-f$zxe3}jLP+(D&(zjC{A%{**0Ax_R>Z=-s{Hbf5#g=Oh*<wF`@zjX@XaX@`$mRqi2wz1c-djmqR<VK)3osVk9;Ex`12cx*Xtt4Qc2D~Um)re%kXsS_p(f#35QzU>Pr)dxPRgBLqE{51g9Ad8Kw@{9jP4UVzrnp;qk4nIT&Pr4n!{&Daq%QGB+otWX=}CHtAyrd0YK1&MC@TaQA&<=xTGOzRI6_AT&ZFbANeq$hVfG0d8Eld&E?fx5dwm%C7cJ4QyHta<X`qNG8`u0R{<G>=c$xo}XZL8@LPAz;%~?e2YK^xmuvn!4bx}QvPF`;H7nV>jW)gwiS~`s*U*L-&}eyD96?MX&rLKuZH;b)l_!R3572(*oc^nDZT{mouSc1B*6Cgj~cTO)UvoJyhqT)mAqC;#nC=7)Db9@pNeLHcLfpT&o`X}g6R)%RlviusOY~`EC~xgiOl)ytMfer1qaUT#TkSaT)<m_+sRmtwMxbs-RhX(H2c9T2ai%lag@=m;T_+@kM-HdNq6Y9-@0z5#ypY+Q#s)8Fam5qol$0Kz~&9quj!Sz*}5qLcPIDb=t$)bM!gavbJvHO1O=$7Dz1x-XP6HO;;Sd_JoVd=IdZ2$4@F6oIKcmOtp*ehQ_mFVeY${m!(o>2xSvi2z$at@1NR?0z<Iv^ZbyGTUCv{i6dLZ-@P<vgV!8C+m6vHtVg?PfFR-GPL4%i9LuD2CpD+^_&8g9bsA&C+UG@k0H#8ogW{!o7CEs)ypwbUS<L}q%A33YcxNf;Hgd9};OWv9n)A4|(CMV%40Kj=NajmsE=G2~V!XoAk2cPPg3iT%?0{0|$dq-TI-O%@;K+_t}q_>t(INxP%^F^;{T-BQ9VKuaD!g79&jUnrn62KKOpHQ9GnVRtsM*3)k-I-Z-Lg0z}=Z4xt0#QTMQX<UztU;+BYLtVkdVQjIScFT~=%iROXXVSl`^TWWfn!}A$(hcmC)rno%e^590JGCzlFLiXW=C-u%yEuC$ewKc`hx*F&$*DZ`t?9p?n00OkAEF@z^j<4q$GVK_+3{Zxp@OIl=uZq2bNIK6K19dl$2YIh;+|g7;7kBD@`~;=WK|h+&5iG?A5IEsB%PwuEutyEIviA;m63Umt^e#{$FWK?v5=3-4)vP!l5^<3$reJl*$(pE}9;g(JFLbrsqS0nU`gDF@svV3EC)E%YZ=2t6&DN+oYKER5Xl^#0Y~?(QjAeyTID`QYLmL+CY=#+XdUrj=WA4484c}>kzP=3w1|H1Qr{CW$o&2POb#SDO2niJ$c6e#07#*4WeZ_Tr`}1)DoHws_Z=~=I~r%GoL<lMza~G!&l5#sFp|%BU#8PTR>C^!g%R03&?nkYmG_?pn?nk<SbhMJ4<m_r>eL+0^k^l#Pa!u07SYf4l(|r57Y$qlNgbeD#xnFb^|0{J_(gYwjt{_i5d{7D>f}hkaX9xWl5KZqB+F(Cp100-oGfSKD-p9TS=5>-3`2LPo!3ws9qehWKt`2AAsYkz^|2Qc^g>!6TY=+YLF022|~Z#OHgRJNa_L4JI-Iei4>|O2CEcJ2`Mq5`8^4MXpua-`AmS}3OeMYH|0jx>l}rWWRd3_T2<0U#7CZ>y&o4>kWao;gPD`Xm=4D1ktBW1Ohsfk?0_sh<A`{ySnjmTKI!MWtAl2WUtSvD=6rpkx+O~4CI8P?{V3G~)YdJAb=~ZjJ+EqmjBDC%(Ot%4yQHafYC@HMypjY>Utuwb!Gnx+fkwol^PmO9KGe;|$>HI`3;<~b3lihC0j=tNA%?RYi~CoPZ#T<z<Er&q!H>%1fOvs4LQFr)JC_Q!@q9JV$d#mNzuM$C?QUu!s2H@nX-k2{+s3}Iv&QVzwe9dc9=_GdWcoT|idO6%a@62wrr0RhWvSrmCrjNo`yj1+q!)`-^z0lkuwOpzf3up{#^utC2*zjHgs5VJr2Bdpbg|sv;^;#%F=F}#UD(p$Xdw?h08m{F3ysY}8Q;1r0(yaR1BA?PJ&wOx04n}Z3W}!yp^bg;AqJ@9gHid}Om0iMh*W}@av{f~4?w8eCpm-#?aV)ok7#JI6uEcJ9>DbwGI|W-m7~F=u$wg|Iqm^jaX}b$AEILqfJ}<2cMgta+{8H9^%JMd)<t*X@lAIW?6wD;S91=_2}siqHNGfE96QeMf^>msI;VG@dxfGsK;v>KK`S!5K5p~>5mW`!<GyV;>b%2AP=<2jvaShq7l6sj>dId!H*c>tZP?7W<pH#W!DJ8g-?L7G=x8HQ!pfy4wtko$7<TdjuzzpF1q^)aGhf@BE~f0+M4%=)xM_@OFfxlJFo$`n{>i%R-hW);yWCXa#yh<=S9_Y@on1Y8`C&dimYImHr%ZHVCG+wf{?Q#beUGH~k+UP`Pcs5mvTXj9$#YtjBUOt;2KK6u&Qk6LTsq1LWZe_?FC49E>vU@69Mf7`%i|yX62W6!(Zm~~Xs>_v91E9B7LQS%bo2iA6(|7?pf$!*fOB*efjFF8cextW$C!Y-=0Ho50oxmIO%Aj0mSERf0xpRVnh_T@bS~3!tAqSs5hFz9HT|3oa{3a(Pbod;Y&BnBGC<BjfAjBdXZT=%_#EFbrc!K>Rc4x0djIdfR$sEut_+DrghX@3AABEEv>Cu4!3oFk5@K4n2M+|cw$2@usRfnwAqO8D%6YJ1XQ0FATVeXZT{(DlcgtZQKfT`YKl>l13QQOp4FHr9ENw=zb5Q$(tZdo_Wg0-<4*%#m$0E->d{tb1!P4=X!GygWr)vR-h)9fGs_7HB`?TnVK;HW)O=+S_(&JwrBK#upYP44!IhrjJyp9J@X$TstDk^?KM_;X4!P8j)nS5-Il320*q)q`dX*)q;o*v$#h9tKA=YjVpyTj&OT^JVeOQTJFMm0FoA8_?f2y_cc5fv;c*cs|5?-J1=BOBQ;ck=au#GW^-FN<=69v#12@mIOFLedqoYi`xV+<IZ+J974J$G$v~GPlWkL3O697X(Xs+~h?Dxj}(a%$Qx^u`#>ZBrJnH6xw6aOqW$Hi*=PVycQGj+ze>e8R6kfF2R9zC)&oNfpnlHZd;0jmIGB;yf^|&sT>E60h-2y=s=0Z-vTXHcF9w+=b7|U2n1Z97;`M)2F`UpWjFq?KLomtGWV&eELR_!Hd{-iuBl&VqrmxC-t|rhvDoPgvaaYYRL7fii+{^M)G<*GDV-e((cAb($Nu&_28|Ltb$zF_3F)?q0!(*5v~t+pus3_|&yH5j;%DI$;!M!npUNcwa8Y_8s5!*C8Rn2H>AmkgXm)KBWf1Yd6}Y-41a>$!?>*ov0sO5rT!|gMI#~Oj%!@q9qk280m#z_sqx(r3Sp1thlZ4E-$=Ii_CEd7FMa0adg`ke7gN=7w9H@}a86IwQwV^X(oF&~K=ik;t8M)(?xX3RqAGM`Y@kHc}GTeG<WIn_1>SHvr=(4ClavT}W0Vfn*z+*<a9n58upKNq=4JykHZ$5*Ak}6MpmTM(gu2wPBy?b2}-p^Vmf=3V30=r{bQX^n1MtK*iL@0w^i6*++;WP?;?*V{;{F7k1GzPPaAbrQJ`oZ@SJSD&^86v`xvhR{?I3!r54fLMuFy>YWX4yXTfADUB&@+<(kl)`au&z*h5jOTE;0sYBAds9GNN2WS3X(dvO^=N*ga8j~vp((=!F*?G!p_Gh4_Ma@^KuiEtJa3|g*6zOYi0+}waPhR7xHas?$g9c&|Kg<$#Z@wg3-kjP|(acL4@f|a_yTnQY4*#*yU-N=;Igah_}!aMW7<bpO{WM=qB)|4x3IQaam;1Z2Z-O(oqqRh2w`U?e`MR<7LIys^;QM_J>R??*d9}YPo0<NI?at!R@|58@^bK@ml6_P0bc~U|u0QeHMyD-f%MWtyB_;G#KZSs|=X7=xZnqaao5Pvko9DJ&e2Z@7bP3tkf*P<O$?O{9!z(S6(j3uFdNNR0EhOx8~WmIxSsI#pMe$JL~X)3~U`^eH*k+^<zX(nTlLuhUna5<g^k$TO?hO)O%(%HQ9JIjwhp7`-?maeKKEQZgBKR22sw$WS8sm^VJPWlD3!|p1AlbN&bUqJPdkA@xJ=$6QgN>T(<;0G+Ng55Rf_p_3RnVd$n>s2R(wG?wVzZN%R1pFQAChkmD=^Rl)P@JCs2y)tRstJ+==HskW<i4jxnnbC(}XgdG$j$YZANd{AAkf|A_jl;85piw`ZF%w#J6Te^ffg{w=!Z|-R%gR)uRd;JDD;!n{SH|S;X1s8G6AX+7`T^1BYE(6Y*`1I6r=Wh8@tr-p`OgHvs{NO367{8_|yH;RQ^2MBayh;h>B^9CzHp=|E2-6<zOu6@S!e0aJidZFfuOe9qb7^oH&2UpPd>UFm{K^-y&ofhBlxQ(l&p3ht+v=bVyIFRBgG{t29BUcy+HuEqUxLMX0Ff&3HyB=Bs%;wfM0g<oYp3xF4J`mI8G@99(WHW|6b!;b$zLoKBH}{n1ghrUfSZcOZFxIRhS$f5s)L+p6ghFu+)dV|6$>|FUG}M+2%0efYYW{af^Ry~x0`HwqU<Y>Dip~8nA|i=)?z6)$>z$iBKQ$GWod>gSu5uW3=enAq2fp*EQEX+#S_&a%zZc0k{eAlmV82XB`V!3#QrwqofTRoh@qB^TEo-O$j0~*nA5arHLZD+Y8)=p26<O%R%NM1`ik~L-5ix(#Gdf+{s!}t_kt*RV=3z`n5X6!g*r@97o%MpN78J}Lvy2`5B=}3yWyTs2m|=|UKx)sjuAI@6!{V*1+PV!*BmyMrJ`|M+K*@E{u6SE$}m!h|D!9dG{FN+irOQwxmOU%sl>yK%3@!H9S`?;0=vBY%wx9Jl(-`7nw%P-uN!k%p|W000b~0z@jHh(4D!PqN_0hl;bvdB&_kRb{4fBBBS(*`KpOUGQ?#OEUxE+k&~SC==*;<1I8pXP{uAJoAd|380=zqT2unHPgQvaS!KStiHaRVW&)#^!3J$2?KVLn`2bCbhaRUJtnFX8|28^+@aFyxk&DlbnYkhkqf4XW6IWcTcWdpFz*kRL7oQO|%=o_VAC06z0fC}#eI>d9mpNMHiU+tHwuP_v}Xn;@?)*=kaX-!>(A>95&r=q5`yV+$UVvyi}_K%e}6-Nxo)HsiJ$uSGUt&bVAQ!h3BK0z|$FdRriTcb>Rtbl(SL`E&%tq4ZpWz@$Xbsn%M=%#Ohl|bNm!IlQ=W^hT!njlN?+naN4sAJ_UHGeR*p@CP=*sGS1^k|+jh_;UeQ-h(?lT7?~8!0m$muCjQs>B&C)KWE%wN33RkCB2eF`jYqy%}DXl~PRjCn)y-OeARQg_F`=I!JmM^c}im5f9`)&?$YBVquhYe7Blvt!UZp=)zOlp^t4=`p1W3YIUyaJwNL_<A~WCeQ<|}9)KQp+6hWu-NA!@BeO?7O}HnuHwD(l$Ao0Bk=Xr4@9glMt!O`I^b|;MjGlixh?)BeKR@y`yAN#Wsl=-@wR$f5GlbdPyjX)N{p_QiXJ6g>7ne;kV-3jF!p#2<*`Ot-JEGPUi5JFzB>o=4PCXjXZw5$e@c}2ojp6*>52<*U6bHk5);09Z`aoQXFme#IyRvhF<f~jLBrB443O;igZD3N+o*?Q0ag)0*+cc3Ra0WA>hef)*^h^N&F0VWx0QI=E;2-LFo0k@)(s>z+7d}y*CF=Liy;feeAw!Ei4NB`O^$wjt-_>cdON*^#s#JS%L^5y67c_U`S_mWeyQV|mqukXbRwH=X$DBKRm&-Q0WEsO_UTpAtPg4--hf%NBAOVyj3KQK1JH~yx-gIIdsr#{c9;_rGT?0~`EK{xC*(aW5^60~CoHmN6k;!HdH7=t?z-oDB<Z|p<w_Br<5^R#M*cTy#_=l!ALkl6IE>$<~=FLGlRTxYD<Z9Eg4PjAp?%Nf3kN?A~b1M{xH-1Njg->iuUP(jfWKp6oNVDN(up8iq2=d9hY#+uY6<n0~+-G;k?#MA6Y~XHVw@ZJ>)1ukC;+ZnxzpiMK=0yQ@3q%1Rf2PEp``3&*Gwhd>&l7@5CS9Mqj7Pa;DmlZvT_UOOrFw)XnHc+=lgyWWG0hoR|Lq_vjdYA^I+QfH5Xc>AF-6M!$k+A9`J3J1hl#TVc`%Biom6-tTiN);qNGDaRDe;^1Y&UbI*k&?*~A{yiG8d~U&T01okh0HJWml5lX%HqA}|*+Xc!$w94$fE8QS^jzRrx4MBBYli5$(p4iR_AsmAC##$I9B7>MXpWIEQ3Z|D6Ex0B`<iF)CRhJ>|VCqwH6Abx?gCZ|mEY)s|w#G;<WWx=MXn&5TK%!O1N1Yn=PayW;Hs4y${&W6pT3niWJ6eS{FkQ>{4)~b`yvW6r><@{SgJT1Z;a<_HiY1E>Wu_=v|>qioCIN?>=uL^{5LwgE=9&|Yr|4I$M>Aq$M!hgN8Lgu5vdB{~jE8*@Pu2&{&KZ8Vu6>ci4_Y4})SfO?g$7!Cj^#D<C0sT&a@jNTP;`*@{E@L0kKpU0}l2v#fh|U7)-+$~1(X8T;kQcqfl!<pSp0ee;EXwRAD}7ijOQ`+;>9Q#vcO+O)HABr+!$F{%H~8*M(qJwJ(m^Z}>9(fYE%<h&<8%o~UR&^>XX{FvQtOgKSnHB}W<s)Q?Ir3V_=4GQ`;EJhFOk_W{R`X&h+&yikWlF;3dbyB4D+~IKw<%mT(}c;1B$2zpRHCE7-HLQWYp<3ePR`k?d7q5@7EtS396c?veH~%)q|!wu>3T1DLJK76tvMh3S+rxfwJ)rZb*!dDx&0{^Q&G@f-BxXG*rP$G<Xfz@vP||Ifx_Mr|4@R3L}+WnaJg|#_x=zMMJH2g2C0r;&S|24R8sQJVUvBrYFICA8=dGi6nGuxvwDlft>{<^{MUO8Y`DUAW?EI@KxUqbTeSl5r_evxw9QWexJb~&){gOKZG%?{2-Nmc?MdrO}9XzFQ?yP6RDw7rH7BS8{P&+z2ZS>7-GQ-{8Hj|c{JU18_mM3tpqz})M`WWA^WyB&KLcFV^|<fWWFuML#E+2bcD<}Z7##!V7>*d$Ng$b{NliHD78wOSm80gJ~p`i@vrFfoLEHQ2-b4RrDCS8yfyAI`atAr#NwU-T5-?l({44_VT3|#&G>ZSFzQ%-?Q)R9!yA=%_M;CM&ke|+Xda~nYYsfwxJxXJJIjh%#TiI=NhhQ!jD4bfCZ}-EiokMXF(##HsF~TTF@y;Acp~EeOn=(GKh(((qL6{C@&^r#S(gt`;W%k2nfo^XR`|^~6Vzy(hrw%wD>Rqn`kqauI=_)v87y6!ASmdbhJ5Eg(xfmcP3n-hnsj=!Z~0Op;KsuQ30i-SFcVCyzxWeU-WN;H%h@)8QoYQ~rdiugL3)!XEB(3!bCh+n_53KGDWcExR|ogylM~Mfu^}9OEgrX@wp4bYKb<FmS5?#nUd0B2Xvju!eSp9wzC?Odmxy9NWPjxzV9dM{9->w3blY^y-GqR&FzH~&<0ggYwOeo;L!RveMcv^|1D2t$Olxqj4TwYvqyTcoq^NFQL0^14PGk7lG|Md#lk_(O{r8>6(*8El65)Am+%M0)*U{CfJ!h2{-B#Fv@Pk?<s5<_LhXLLLot%^9JRdEWdfwZHaMr1gR2#9v8!yGR*xp0mwA(<t;0?K?H?-AY+*Uzi<t*+sxJ~(VgGcM_N2{~`mfBp7=U*jYxqgyKBN@)!u3jh=6J!X^XX#3l3^jar6ryYgGtVTRl|+P4mNgemWm#<#DBwN8rKS@eDn5bPUcm9Ca=DTwI(^tes#Qqa(^e_CIRXdA=jToNS(d(z6{01@tWo#4?oRRzKYZd^(Bb78DDQP2rO&tHC!6clZD3z0rX;eST!fpC>e#t`BMD~nY%4g6gxX6du>XG+(fxZmvDNTo<dpj;T)k|@_ZwpjOYmyR{@42<*|7~)c&Fl@mvnC51iwdNP)q%l4S*`zr=UT!GmI0X^hoE?wH2g|FVNbPuZTSlaT_-__9E4B(rTcm=Lc^bt_g230+qN*W(lA)1!aBnM79+C72wF1xPVFo3FL-|6KUDWLL1qEJ9J7Qb=$!Tp}Rsfo)fkl)0!ygkeDn&v(!>xT+mRb>tHqF&@u&T*st{&t6>9W>I`pC5h6cmu*ypcg<8z(Y&c2&1Ih9N;l^{I!TF+cmXRQyRJedVoAv{wkLBQf@sh`d>?%A=k7hQeAdi1Sbi-B}4w4_2m{w9$Q5E>5VTc#%8cY%w=hg88RSK+o8nP#WJeKDbnG_D9qpE1f8UmAq0+waD(;4cHV>MKkMq?pXIaB6iSt0#`1$bw1>O8uQSDynfVPOeI+`G!X!(=#mv^LavN+q&kJSlZ$e~ulyb>aDH{Xj<+CRBqcWOuw#;W4$ro`aVyzSccVgNLj3|7H$cBT9w*2`svR56}h1I3jdrgqns%<0M#}b5*s)YonM+=_mSu&}=kn4K)chXf9rw)QK`Ulooyy<Y<g<6*ox(2b^N(-NT`n2bTXT$eV=??g<%*SFf(|+5ruDQ{G9b+I4N<_38Y}1*dbSboxD!e^yLzj+0<zH#86(Kvn*R$$+6UE_FdV=5X2ri?y{Y2yIbFoK(boSQ~^OQgSn?RQ3y($Y$L`v;A_-urOQ!?rll(E3VA63Z|$#0BFCj7@z<aEB=?zThu`kIv(g7IldRA(f$IS%=NQwJkV<R4FMRN93G|CoU^aFHfp`J<*ijW!IXy~2nB-))BdP;B+^td&-vSs>vOR%ra|zk-?i1kygeby4QQwOR;miwv4JOL4K4Hh+^kfP?4g33Ddpw_{GqAL(#v`p0NGKyE1{-AEiVFLc6fu}`~tk)t>Js(ns+||{^KkA1t)uy-_el#YNL8H0%!0fs)~W+<+)SxJP<$yD1ZiedgT0AZ@YbY=u_<qtT<3fhZOR|en~^g=k={0k0vd|*!l`#apd{%=uv+x%GE2?_Qb*Y?G3+~?>j#MZ|edSwJ^n@PG&FYLK~>AYvjcy^lB2RSrI(uQAxts273YHUku-9+vKy3YCjr-{~Gi^KC15xaANzsfe^s-!&a!sXS2aqOM$-i`siLEHbt)`Q~NN3Q6}r>3tgN1yH9oH3Y-3y;u+pqy!1$~0l)<?#{f#*GC;5TLa(erpk7m5DAe7Zh|{!mqjK7_^7+slvGb>|-%>teza66gG?@*sRl<QQ-;*(nS@2Mi1yE}REESXYlJM^Cq7g~n?11~}HKq~FgXYVWZqV<jB)au^%od4b8Of*J9Wv@QseH5-0E1@nJ*hR`sBxojIfHw>`jP+MYcg7jG_Mys!qS21OXT$mA$2!8Nf&4+(``txY!upjnghH&%M%*t8<Xoi;*Mq)w645~-osE(Gxz-sx<IZq>k{}O_;?~Rxf!1Hvk5(SjFkSSHk`9a6O1$p6agDZq?y|=D|2yLSTBKC(t(R<WXQJw(rhc%7O6|Y9D(v>%88Ic-emfs2x3uyxU@u=H<5ubjIP$o?~e>NE5kS_o^Peho!C-kI>PHn)oljytW=B2|J!6pT`YDv)-g*}^HmGndx|woUs?lYra%&w(I-#*Hqb*BcwTPWBqw|^S8%ERHBsbw!Ue;1xvb-;^p*J(oPB#+!d~@ayaGSVky0xQh+01Ke2ymdB1{7Xu`j1_c@lp=p+IV~$n@9&YPdalz>}XM3)J9RBq)Qe7eYdIJynsH=N}#7tw0KIfmx-UIhlD_h(}^`Z1&nu)Vrp}CF_gFVxOWWOz85o6_@W17)InDwfB`rLW(r1qMcE($2ImCbhfQF^2v3{ERP)Y6voYLPJ>PY+B0v<KHru#Ty=jM-ANnWkbM{=ao3y9>*?RWKw&jaB3eElRR2tqv2kd?pU1RE>_tHsv(s`?^EIRT(m={!gk-kXjiY!xXT-YCdUV?2Pt@q;p8>K24D&tVqw3*J!pF9h$3Cf;I*#`VU>*d~lJQdN1rV*d08aCadM0gK43rwm>}m~Ba?#6b7Z$nbfsEXLA}@jzyPmm|t$$a~L3j@E3*E6a>KaR}7#zLzaf%?|&cjU#))WP2PFVw8DH&elkOwCg{zBNIvOuC=80393G*nO4AMXNnBiG)+I<}DR)W+Xs6q>t`QP^kP4ZwNO!(!b*d@N1fC<7az$2fYmCuHS^4sti)M~Lthcq5z=d3Qia`U0MT!;mAJ6m@>CyD<FXMyNoz0rTlA{JO*4RWt(r)hr#qWTAaoCimak&7+s!{G(0l>?7}Xb3j`L^<IFx*+I~`Uw(?*yMx|Wf@(-(sOUnIY=P-Fz6ksU1a}TU+&31+Lww&8fx94edvN0zH*?sTUn7@K>UCs-Bf)=rP}Fw7Sm{M2k>eDO@Cxe4ySwpd+-3S|a0x79yUn~a!6tZw!y#fHcy%cs-Pw{<*u*bCLB88MMtJj_g+m%(QoENj1Liivu&|cd402v$tFVhm0lqp+o`ET2A@r#2wYp!nP*TyELRu)3U44*$SYWrGrv-J|m{?+;A+d7MmN0NlVkZ%mIQY$x!e9dUnN}o9()5XRX|k+Rc<w`-$AUiP*=`=6@Scgn7Ok^LxfZbTXJvQ>Olrqw&Tq$e=%ISt0bMy!NRUj#by=NLlV>8m-A43}g{)gCzk}7n--TDk*dwQ&%1Ac0LS3$FRTe`Cz|sFWy4;;Q1ZQViJrAv5<Bk)D*+B|UwQu-+eBS?kfh2_kTfDIp+ZyQCZBzZ)pD;2>)sibe@emUBzF_9HjG?~nTUPzrD$>h?)LheU8O2cFsLBV>NEZz#Ns@x<#~i#IhmfH1Sq$I6T&Pl^OcEo{<c}@+)ZmAg67&N%{XE}`V7wnYVhVC5RYjrTftrRT1L1hx6D&m{TtnkPVB5mD??^-8CA4PJ?=wdq2tt9d8!`)MYaCbV84TOe({CC?h@ftnXG+@Nj}O<FysMlM0d8hncctV=SRoZ73GXSD6hv5$+&$b-6?6YQ7>I_wwjm0a1ia!UAm=;t+7O{dLl0visUTB~jbLao=~SYYN6r$eVhyghpR!U5>{2V*<-?e!KUI2`m*h*})-t)|RzmU##x%Ee-k>R5+jqY1o;Y2rx6niZUDtF){uj)^>-OQRepK_lyFsF(8l4*T+TGId<k0%trL;|~oOa&t7oQp`c#AMqJbbfb2o-%(=w7rEgbV9YLLC^K^T~7x@hQAdg-$WL^QmjdrHy0t(QO;=7UKue_E*XRKDs7Q;4_*v9T5{EyU@Qq7HI;V8Y-d0Im<6yQ$Cx4YsfW7cc8!K=$GeTG&oK2)JJ)=>50%O(a~%?JXnwB(ESl|;*rKj?_x8@{yRt#H?@j>m+YAlZCL|)GQMCrRP`xSI=s_XhC=GK)=;!Ifhrb^0t<-a0YP`g^Gc9%jL#DIxk(9K-nl=_|C3YnR$@A60}N_^RPD96$s-v)#{%2GE&Y_Fk!AU6b`7*h9M%GC%-)W}tiwi8#6@ToLnNz7BErj}Exoegb+(i*TvwmHYkMRW_>egBU|fF;O<k^q)3dW05};s<*k}Yw;XIvZJz$M_L#=ANk3WGGc3tb+&5uxw*cY=mapR8o%4FYq2#oy`CR1I}B`AwOgQ4@>CNCNuH2aCE86d2h@?wF&YWu~DivUDBq1%T2%cn{_Y=uFfi7Qrb40AC9TH|$^>gGp**O#D=n#;`V5!WOeg%|Vq^9Ghjw=lI%ci9o~hyhQ-Jpp$BtS;FeGtBcX`vdN=fs_pp2HsA6W@(u9gBlG%jHmpH`AfD`nz4<J&48&dX*pWgR3k%9n$)?lO*|b=x9j6ui8s>-Z+hZ=tw&Sbe?!n+>g_|1uHy3q7hbMH%tbsc0`<Cy)$?l8gk#ZKFiZ_=OvdSDVBJ=G5IOL^D7yhCJx0~6bL7>I(aT3uo2@Idsl}>LYT}3rs*oFLgb=)%Y2y!JMI6eWbKv-tC9TIy&F@rcIb&nEA#hahCvg<*8riqecVFm=MBG!)yCm=yIvXDl3=W4Yqw*|p9k>BYpx0>4Eb5o=N46D!g(O{WUB|Ty31+FsY6h_g?aI(Qz&QT%Lk|$!FhhZ;E=CN+r;tsz)4!+BZpzUxutj*lmqOH1Q_KZ7Yx5YEBbTq-s^i!X&~)7B#@!U+_!B%)>^iy4goT+J#GPz3s|Nd5WgfN?+|ya#@h47}0#g_@;!<I%0DZv<!8LL!lp^cA>vetw8Idp0(HyTjQK3c$Av)D(WFO0O!J)PSWI`jijV#c<aBtW3<^L33T=d#0b?tsSH@8ld*%Zf#RsmT5^v67u{rNzg{}oa0zmfwPX4aVpSQ>4cgL|1_s-Xdbk8QOwmj?ovmaHIp*v%?(^?J*QK_qtls|ZynA%=RhSP`I0?GBFJd&+3-t%!S5(K(@x^b0(Wq*X(q2<`}>a+aABn|ht(^ssT^I&DHJ|5=u}YZYgfYmanTSCHG)?3}F_`eo*i>Q_pP(J-EoN_D5@C#S#*ub$3!G`bPAnN5Q=>m|C5XSXEQnc~cPoR0Vs0_saJvQ0IRmjGf~h0#z|!m?0Hq#fR@J##M!xS@=+zi;W8AaG~tjsmN7obAgqDKEK%U^Uf7k7Uqq?&b&E5I}-ofjtaX{EwTB=DHa>^!qS3Q!D7C5gW+gM|zty)gGE!id8~4uQs@$XDaC)(pQMIRyC7c;3=1jzqy>3V6uDMT{-@TLRX;6hgT`KA1@tEtnXEyhf(hDn)ERKq_o&-nW*QkqX(4K1^u@YqN)$+>&U?sHI*MaED+$Z25&8&AwfWfrHw?8F~>x1oZ;p9F0)O|pZrd*D8Azv3DdXPHAXQKzgls8zxV3G#J;<up(VJkKSBt1?pp!1$>q$ky{vx`aX8JjQlURW)e6UGD-s%WEgPQ0uidn*g{50pSVUDcV^vz*GElwr*C-pkxLTUpf~O@)G%6R%0ZWd`>ViEJ6Dk1t2PX2m0M`56#?jbSu=$UW9sxhKVoJg8DD4z7!)(S+4Z7^Go`%T0fWu4V+5pP9fEFJRTc!iCD2k{?vBG{Fv5XoiWlBk=(h{fL2LJ#dDiE0gP60~+gWv&&&B;NAkCf$sI}~YA$aieaj!N`K%j}F#DDknq(_B=NXfY2dhmP!Hbfou-glard^50uMlu3Ltt1e{ei<_8=l-;{T#+K-kA=OV~5}KvXHSLKE*@Y`IF)Unbdx&%<mB&0GV{;OVO)(Vag@qMTSS{k3cJv{idHi<QWu_@xwAA<Sb!tgGwIAoJwU{61(4mlp4rnGBqLVop-@YDZ;%S1fFDUQc65V3OiAs{0dt9RzvLdBw3@;oUrr#hAB{UI}rOzUL8Q09EQxjhhJyg*#)hwe;WSni-xKd)7qDQ!bRnDl2)`vP|z>@iV4-OpkRP~Fvp()5vlGDSC)Z#r=bsT|A{jG_|%QFqF@JIt89?6vGVZ&{EsCR3`hCtwh7U(ayP`{W#5y)H`tk7~plz<Qj@B~<3fdndGK*IzR9DqUuC`6Ee0RvFLfQAMHctBtP5;l}D6Ci==4tQY_Z~+7W+CmEtC&&N;3I~`#3^)&;VIC|{A%F`usNjJB4g}yqM{t0HR)G#cLIDFH5Yx%fuszL<5F(3<<8o#bD@5s9n{Pjvhx#}+G_@hg9gu?NG0DhL`m@XB6Or|mRyH;Dp>OQjavZ7RnyHtSye1DcLdF_AL;B$G@kTr|?CK*`L-9$Dw7l!q{P$ipa&RZPVj@Oj5+1n&|56^Fu}Q3{Go5;hl4;2-;Teynvsx5F4YQ_HS+#E@nbDkDD_^-Ds)1@s1nbdeT(t6GBx%&jt12r*SQn3FZ5<Q7$>nSS!blZ|{V11C`z-GcspynfGh9WR_Q9yps79Uf)F35tyoy?N8OaAvf>rUbhzJ{SI-8l1cHxH^K8VWY)4b_659=N>alN7{{IUBXP8(E15;SEwC^3sYNXL5Rd(ZmSZlda5+)T=Nd8;{vrB<U(9`xV<fdpkaPqaab;gYJBk?)-TB}A%;wz5bOuhndLlc`_2(WPXsye1f<daaolKeW3=t`yB*vVGIgOnE|%#Kfg?;VJ0zos7bPu2Ojzeu=2s+K1**Ug8lVR!JXhl!&EkC^92ITT9584yB{)h%3oCi5Di<{a`$35TcMh+9+|);V;52OC*UH+r5fr@l;cMCPo~$-noM!e9%y>D}*b@HE_a;wW9Qzk{l^bQ09!87#`@AL^8iDa%NV~n|xaK5qgmR6Zr>Oby8F#VxpCZZwNhe%3C2G+M;v?r8aD3+88C%Du+ToTg&y!TPC&S5nD`SOIf%FJ2Me#kZL`d`aG@TI`(Q7v)!?GiVpOUPn7G4UMiMLxtcSoXDDSNk|J?~#F`+_1IePVsGBwj7g9C<WKz(o-*56qm3mO=jx_V33uSCM<#9ri>S?lPs&0uiI#YUeG^|2W@~3^~<=4to3UyWv{lW+GnpqOxl^C?YGTsJP;t#gNyi*^lX=dEAiFTceWujF*v{R-!B(-mfrCMeWdKlL`8(Ji4v|N&<q&wgK9-c!(o^F{C{qvTho|cR6lO17<OvJ&JnQ;`I8h?xPt|)cO9$7z*v>`r`Bv=0`-}I$KJ|v<I?p`!JZFr4Iq>($aG2d>DwYSV2ub^_~PF)xJgHWYpW(m7HWqOiX$8z+(blX0e2MQ-M<0PVOo5>s|BNDeJliC*dmvpU}WFh)8IdNoZI;mn&xRlL7gigDqRIuazZ$U2;g_{|^r3GznC1T1fgq2g7xO{c0%FB@K`5%)}5Qj=NrFC8rc@r{rFO{OrIS9>24b6-YCk#)^I7{6W+rCajIbAi&^?WAr+8&ze9Y%&ULi0K#>RW~A3RxZFwJ3Bd=QFDdu|y^b={ezHP^;>FofcfJ90H0Ptb~qCYrFwNqyY>VhYI4*IFaMb%+Ni`i>>&+=wzc(9y9Vm`>~l0ObwrkUEaEBT?DvIS-Wb;c=ZXlx&$t;zuz+g^D%|3{D9Xqd&#mE!zKTkP4U`d<%RwzcEvhxnLdEkh`cJ6Oy8@`e{VF3gBkzFu$YGedsKun^NtCY>`)CjUvi8<BrZIJa9JGZwMy+eLM00kan5fu7-`Dw3R1lawYXn<mQJy|3Y4&oy`P3o9zn7vx@IT}=gQJDC=-DJwVDF?CNcCpF2gr-{208i%&wR7Vx()C8tE8*jwxzlj=w|1%}5$&p%m~>HE7uXQ6{V6#Dsz5r&lCHKkF0GF!B-AfWHySV9;^Ne71ckjVgLoIBM2zoNwrAIe&&UFw>}8n>$8<$Ll&a=F>P$UUTgi4a0bc2JqL+?1u`pGxtDN>_W<vH3GhnPu}v}L8|%TliU-p8sq;wBPgn&9fZ9%@T~-udjB&HCcGUUMVv!ch7rjdct$gar1=xXq6#fKINV{~Xp%Nq9Kt#;O>m*>FqlTmugKl*B@K>dppa%}UoBjaA6WxijFz2Xyn#pzj#8Lf_mpl+rL8UZ+uPw`LV!X}C5th_8l!%P&68hz0Ewgs@QjCxN^lgSFF=|Y6cYlyf5QBx0^A3xLF9;o?@f+=;uw;@^^F5ZVQM{O_I?z~DHsbEqP5l%O6~ltPy7*xz=X#J^cX8q6<Yt7JqoCeRf0BTi6ZJ!8_Jx145X{Lqg;Rc69)=rT>mw{Q5nD*>Dgrn==uYSO?wzONgF-V2KR*Dz#^YXow6Zg6f|IRZBzTR(H5=ML3%>0GO52E9VE$1B3;sy#2p2TBaxs88b(h`ijpIt+LD}zY2<CI`HJYUyV@P5wZRRQ>W-8y1&O5+F=mcgOQb8bt_YF9#97Kug-BF8FLa@x13zTYzayRRPWh@l2ot@YAgXE_<&r|~`q_@lCkOm+-)UAE)go?M=b=b^v>~$4kd=NIf(Ts3Fi~fIN^>HxTv0wLe_gTo>KIUBMR7c;n?-$9mlE0rEx_BUR9WfY;}CEuGk5>x&v|#>$};8Qy}Rge^!TFgb9wew?{{9#BT*U}+sL}o1V%_NAEbfnfauZjHdX2b>X#X57%ED#QOIH?^cvz@OBF4utdr4u?iOu&MU>Dt_z?gH>JC2GTI)GqZD_bJs?66B6Mn2_o(2`I`ePQaO0vhVfJR%Gf!iyWu}c(u)|`H%Ph%0#DD~KiLsOn?4mUf@78i7;G=h!Cz#H<Mryq$?ax{H40Rko_&Aw>s8&X0GM(Y}HQuGh;RD#}#u%QO}(hPksb@=gBfrwU*V_VWU(?$IR)!A{zWAjzkbc>C~J;QIneT5V~g8{|PbHxnU2e5tlb(G;~w0~(O8^DrI&PceYeyQgr!y5HYq^hV|`)|6b3RtV_R2Nm55<f;E6P;x%qyJTcrW6tOXpeeKh(0SyRYI+_>wAsoszkx&m-l?me(MDI`~fK(@2$i5e?Qs($=Z7)fY~6vCrj?cu>etiNrdl^$oZ#-8OErzo)boDRdJd5`{lLI7(L5i0;WN&g~ad;(+Vmf&dmwwQ{uB{$*qLI-J1?v5fB4|lfL#L*svo)0=V0Xq9Lyx!%R9P5JssopKx|4*r#PQn*X}|jZ8QIPl=&S;fs;RvwT{H#Lz72eybX)CPwlekEF7PT?B{K4EIcWG>VpaJ{KcX*D(zTQFiek=ap6Oq!KGs@tv*Co;pd~mB692Azi8~*V{J~)ulg;`#TrR4}6AL$ej<1D%wFNIH%+XY@`V3Z~^U3dWh!9YX{KLIA%SZVu7C!e_f}5&+~`)$vWAzVZszhcpM_9+5geDT6T}*w3A(gnChp75{f3T@e(4yNvJ?AuvjI;i2A^Gtw8-;7?xldMMiHv-1EA|k{XYW7ggX#ZWXc0o7QkX=IXG4-kXj{TgA?r-s3(L(_Klf{(7)gketAeW8bgSMjdaX9zVa~2E*ZI%)x=MNMk3WynQNQK0eDJeWg902dAeTe%9drPv_dfN>bRPb@BlWIIur`Ths{$<s;n(=wCuBVcGfda9_ng{i8yY1>iXl$=G8N&p;4oAyXeB*ruIcP6J-9P<DX4>3FUWP?q`nY%*dlgW@e98T|#)kszc4rq_!l0AAS}U}U94Lb~MM1-eKwdk0N108POVQ8Ya5vC;v_hgiMBR5U8lx&WBU|Cz-+q+Bki_?Xf|g<Ntf=^;8rVHHWH=7AAd$>;*g5WF3NL1sm1>KUnSP0oa5B`Gw;AY#GC8KJa#X6$K=jygdm1$UyJev{}f+UN}|P3gY?*!PeeVLP_LV$+(ZkMd1e%Yk~N+-LrUis0Ck<VvXoW8-l)mM7h_2+ql80YX(wSk{%qw15Ji(}ytJF<O?$Qdz*3axyS8J5T3XT0lppO&Mf${EMCR45>tO1i`(?oR6d-iNDaKhrl`+OD0kILEQU?ii*Td`T>LISq9G=q$Aa_Vu{he@@76fc&~Y)hXl9B8Kt=Z-ZL@WLyK3}dBbLut;(OpScr;np!zA)h6&+Bs<*^FwL8Ke_oMi)$A@q&L_XeWF^7yYKT)96)M)i6uMb&$)U8rI?QF4dbbGp`!U1$!&Ys?k;NAPDtv}Umo~YxXRO6L6fhVYNS~W74MlP-tcI^Mlz6!mu_04`Uim4;vTXf&ue0<))c$4uDyN}0)N3#)x_*;*^CLvAPFnGrjQwab_2)yR_3aUGxJi6oEN}4nk2zG&dXU|=U4QDbXc<o*lyuCP3OE{iE@fsWN#hkA}XBU6dMpFPQd6<8rG(?lp6t72RdR?gOkx840zKPOyI<K`luZ@Tn_@i`NO*8aJEpqKKs4e{62no|+w!}$!ACXCQ-lBldE@WLQU9GP*&SZ3;7}$RyipRwTZtA*LG$!Y-v6mX5QCB4tknq<GW!_GouQFJ{I&GTogt=2GiE{%b^RrsrA+3I$siLn5{dPE%hB4#XJLo5`q22P%b!5wU@c`fboyd6Hu$36dD^@LBLMjWNdjWZ!2|&#cFpp12-9fl3+~cg%rAa1wCyRLm%t8#cPqvgAKa|%$lu0<ln3zHUcM*=VMcrejG_wpXy4Q;@bd7YgPo|w(7-jhDUO3tz4))8a-mh|&uyPaaB3<EkWiRGQF1#L0_=`H-^iAPAKuXgQq+FXH^sVYBY4#|+GmBKDc2twJf^`y!0Wk!Lp4~YGQ20dOedHI_0X3r^FA2XR)sH?Zc_>h7BAzI+4r+(imKBJY#H|`kpaff4TZ!hY-Ley?$MI^zFWCZ3K=<@9LrT<6adro+X*;_z3N3Mt(fMy63RsCX`<!KBu~?k~(Q?G?dKRjL35O*%XD@AdM_Bu+`?NNT^ZkzZBb&c;O_<+`n@228^W^_UG(&suX?kQ&%}z^O-P<XZAMO@qv`hFM83u|{9#LpqxrEo@^4e+mIGxAStHmiI5+{a8^Q2O>MXlmN%)-81<blU)g3KyCQKU!26Gf<-<3$A`IJ-$%&22NQNUX{Yj`>e&H)q%9?`s97?t06mbF6A?&g>2H`Vv#}cy`1Wy1U)!O&We00+@p;#h5}RIG*h1l4GKrtTMifbmd#A%ulb&r!9?<NR&Jgh3XcuF(I$<)fW7|!wDJjXI|;jP5>hljj!<Y3>P(#fV3`*sE&mylcS2;zohH#5Muezk`1$1@=O7c80ll0GP`!+8qCuzNx9*OiLdd<?clq9paSi0)A~&}7%!F&V{!9V-5&0&faU6@{nV*9NEzI{t4kr80ofU$aE(bNpnO4q5FL;XL|^FQ?e5;UQ?)!p0?z!xb@mpMG*Lt_CML!i81{^{BaxK`c%2IrW4uOa_GgP<nkK^(9mlU1@b+uZG{^8}e64<R@p3PdoxSB%!<@;Q681KqkA)nOs_@zS=7*Wve(^=anObiZn#i_i&>P3B13(TI$gAQW8iz?Nb|pqbapj)BXfo;jXV{ey#i5*bR=`#+e3yia8k9a*h%@PBy8s}=0ds^Fuz#3<gqIQ@&MT936Q`0QYOydyaOweL-R`9`&+GzLp<mGt@<}ik7Avsy!y*Y{r^=)xL_v`M2>;ONyUNr))zS;W^!jZ)RWHq$8G>T>us47gf>2>h532T8mAyMYD9Q%2A1b#<+TlP%OA6NGoQU;OKQOR&SQqDJgb97AFcM@+h$<X)X{+Yd#$ToWm<mFeK)pJHh<@*siNyv{YWFb~zAI$aMt@Zbxn`m0$><n1<WD2?^v9~E_nYtFpmd*RzV9Ua-KIG4y4tzaCcujlsh3KzLfRf|@PgX=$gkX<TJAM%ewhz{^8i3_8f8hIqv+HGUBCH02B$1)M7WVUojqXQCX_{-Rm`+y>5SMj9*{_h_l~iwPf%%Fv_Hk&mX>oyb3Tcw*52)C6|sb~C0WK+<3pWSm5cz(hl%vG!iit@kRA;dcY74_Rc_6u($Jj^<CqEV+1y^Pf!1%H6ApnLl6?J)0$pQSt7BZh;NmS1xr5660e~}*M1sJ?&7b59a1!}PiLxdJ=_^9nmHX^FtkxWn_1rp^9kA%K3lv5u4)e{uxbQ8y3i@E$8d+Gk5unZ}BOroN5}`uY#ew{vo^a877DXKdH;Y0S?6!_83L^aYnr>2Jg2(-00COqPYMNYES=B(Z`sK=~ZWrG_?wZ#^phFz%2(z}Q@2lBL#~0XCu{H!{2L}P~F{2JXM#;CiG&Qn7w93zp8hTC)XtbT80d%J%DT28~B!~{gB^^+k4iuUqXC+Lnp`1k^sn3SmfzoAUGRGxKMcg?v5oH=5+19MYo$mLVCb&z(IqWhA`m~5otOoiHw6I3Hp}VTIoj-Ml|5_3+0avU7+f;)V5RcD{h(3h2X$Ws>!KyN<-=ZDSYEvxcO96W1<WCx8_61-M(TFdJDJ%50-WhSZt0RP;dKdZZF<SA5?=j(7OFNaKxj6ztED_Px(|@Og&$4ERLkN4(a&6k6d5JFvEj`KWr5hUa)tGi&d#ldKkc_Re^{bL7L*icT!hxvbB-YyP&EcoG$-~z_#DL2(PkvgaJ?OY8>Ftb{3*WrHzKDj6Ko((%aEL2rd%FxbiwW$b-2=v*>2`7RvC+l@?N(slzP8j7uCAitT5?JM+%HF}Akhb97v4?8h49gS_>9`YK9**e(uJ<bDrn#V+=Rat+o@3}fM8=^?YfhI1TXB!opV=7D?TNL#c8foEzUOT?3`Js@K~Jouo+{tvY=lzfU~!gGLYY0#s>{v)++xD0MGFV#tELWtAx`3tQ`2<WEh+1DCO&JG+db}`m)c;g8Y{i-`!wgp;?41E%PqRsjMGuB|(DBx=elw6vW1<iTo5G)Or~7YP@T9A6@xQ7?@b<tTg~Mh%Wms*HSRpET~ofhO}|F4a}0^mHGria&)t_v_1f^K@7`(gx8R2x`nVYuT6rhU$k}YjcU~*?KQ#m{y;Cr0R*7mk0-5+YPq>vTa*W_yxNI*0oH1hAjb->B5ol@VuG~nf;}k;uilf~1S-ZL7&28LTJaKK_!MwV35(hqxu}sa=S#V^u$X(}C!_oWg|wY^brRic;YD>4rLyfd(*5B6qAhXYQNkVVVBH%t=K7hcG-zY~<72Uuma=s8GF)lG^gLPj!PRYe&1BjjJlCWzQDjTGSvFOHufn;{W*OWo7E4ZayPks1i+zw0LIaaU-y8$j(IWeE6f=2A2szU^FL0T<>rBDv04o-sR56JVb@}MD^S)30x>PEEm$gGHarHThkAiXGNo0Sw*#fV4a3{2aZWJA0a?lLcfzdmn+MRddhac9p9gI1ua0JcmIq)O?V29LxrouO@+tvaNb89m{!y;RY_nvAqV^z3;_ub<*c4hbTsndn|sR`T;(XQLj)J5g@v1KrxsnjEn=Kv^bDZdUMB_ur|Wy=<jT7xVYcZ!NNSXGt-C4G*%?Zk{Acrr*<%%?GQF6!5K@@jG5-FSDp<~PdVg<kGcrcj}av#scZ#P52vkyN|sPa?X?(HHU)#9of1QkEcQj`S(~Rlx6ok`v<cR@IvdRiC@rlTz416%r)Iq&GVGr(b>l#Q3+EB@8}Ri^&wWf2<gvzu_0d#HyoOy5d%)ca44lJGE32bTXA=BJexnqlBtvyomeP-ye}e0I93G<A0fKtivlg{8UUh;^wkNoM9a&y#bhK5c1igDk&J=O{wDM+P%cDNC#2yJu3_#dXO-?_eQQ%5g>YEwnDEIdh0DEhgrSAx0dK*{iiW~P)Oa$J`}t`eu^a(JwXDL-eAQQs=Sndv<hm>%PMAmOgp6KEZDx5y#D|V_-mpPQN?vp^i+FYt{U-1(ZGCID_qvyts8uU5)d~NGF8L;B0_D9+d@-J>f#0N)rSH7_tiEK9%w!eD^Fv%1}CZWQHGmHRT`qVw$Lx9l>I6t6AoAWFa-`cEa)GAZz78k-L<PgiVIM;gApD>S_D_t*Qzk0uQ}aybzCa$Z~_vTIv0i*yS|B7K%W9-rU;Fqf^7B^wOOLOGErf`PT3}w3e(Az&?ov5p&J6(Hpum-V=WpYps~mCGmJ{8H7f6x0NmF8i`v?(9%Di^op;);)<H~Vtd3wWn*xJYASZJPfFNdyGuV}lhZ}uG^K=c}Lu&ydeMYyf1D{OSuL2(+z{h)Toun`bwWiP1C&&0IZo%%8lp!rsEe}f3$-d}8Snzp1F#zL}jua1y`6QnuyGw5N!N@DU+&|4M@-^Uu{73(}-oC2?ZwizfJYCNeo8=Wl2}!hha*-e){1>M=Tbc-=`>y%~Szi`?Ytr4FR7~|E4zuH7`Lm3(1`zfa0rXatHt%9fu1pswkgh4)NhnQPzQ*WX#&y@!3K_OmPYxEp?+($CV=5@$bzZzKw?gr@!EXch)}UBWB={cZKS%AXIT?lLI;Oyft|ygtT*!vPCs73_lf<cihPOXUz=#=$!t@f_u#vB8%FFl9|7Yz62XT^c_lfSa#(-*%(0nW?l6*sJ63#b2@qsEl1|Srs%5yEMjhbaGyQ3(RUY#>u6l6G<t|Vw$&n&wW?GInJf)ekI5>|HFMZ#;oZz%VFZdplyCYGKbVQC`IGw2)j1TV-YcQ=6jR43{&+1s`_R}*@n<O658a;Vikbg2aD1r&v`v)|EvcvJ=YtyEIvAym8G5?wBiQ|Z4rOjgG>`g1BPr|X>OU2=NB>jz(FB03w>`O~%$-2wc701JKi4c`FV0NnuPkxWs=rz9xdIKs_H_Mksb*D9oBDs$;LM4q%}+bzOhCW@<Vd$I2vArqWpY_Nl6<@#d$x@B(Pq#3CdMIxHcBI2Ygs#Fn4q^K)b*fA-&>oZ05*@)cJc8yk1p_xf>6nb%Nfn3sFv|;^b$e&w8rppVek!0IUaUR(u;mlD;Ld=q>@>mXx{cZIn(d*fG#KU*(*waFmI^@Ukln%6z-J#7C;!<0gzlfxClPJ9MbZ%0`i>E3J%Sdw&z8Xq<M`ly5DWoCcYl<LYJ3EKd&${|AK|-&WU1XUJF#%(~Vi}33I`NED*`v-B8-BXUU#FV#$@WNbWPL{ej2pWmoLSG>X0t<zb6<6(`JA9|aGVn(LZa8a8`h842+_4Fp{$##(4nfsX;JTT>bGfHrzI=T!)kg+qZ}pTowEAqP>kw&A|KS6DMK?viio^uu6!o!XCn&Ufm8bssTG-w@(m5EQ{~ZPq02KdBTo9#!{fMIrh-JwaC<R`M0%OBkaoUw*@%l2sbUCex>--*D%0i_(XV<+K3VyeOr4BNABk2a;d-LrI7WnxqMK9eocgtX@$SjrlpFQdxHBg5kc7sr9HxpS*$}s%p`IR*o@(`VdHp0+k5f94{5_3mY}3q(lE^(ZF*+_BYSZX4O<pq%jY%}VRLo*_>m8cuRWu`Gii%989CnrJ<;fEqN}QdmtXp|Zq$gU`WO8&<mQ3j$w`PPaMH4d#abHu&v^t+5H$+u?`AS7pB8fbYOd_PT?2bWIp3FTNp=HP#nUFdkD#fLeX|>&uSVl38D%ayM!xl}+-g#82G|y>HTc=9Gv1cl;xje?th&`-h9yA)|eylScCloScX!X+h)g@}z^_c-Q-H9%vYl@VKvqL)ER5FpprEkzX)0zhL8!=W9{$s=X;84<weEhLI!=Tfu!cQNr__*(;9w}O?h$mze4+W~4nOFT7QPK97t4bBIoXCuwmXC}viMbeOWt1hY8HskIlsQup=U3-nPsQ<ze51NQEKRswS65iL&dhb_hUBeGeM&@HWRmw%RXK@#6~i@TEK;<Vqc$~Cti-D}h{J>|54JUo6On40)Ef?T)yb#UQ;YFS8<OF?_30FaXhjlSXQ%QS-Av7=q%M|6Vt6Y1eqjrv9x`L<r)nwY{D>%p^{6wJgSj7*g$W=)3?c<FNgC*qD@hM?@G<hiBou~H7>dvkghRwI0|_CHNF;$sAY_sU0Cvb#l7W!J7nbz<SGI$aATN<vhAhgr2y9=Aht_e?9Qj^gn0IaZE5VL4-B^QZS86;FioPL=GW9Uyms%)pR)cUM4{%#XvihAV%VOnh6E@-ppX-5~vijATlqNU-k?Bl9;Blde{k#F<ATNa6EeY0X3<sS<pu7{znL$_w3j7v54Wz~|Z-Y?o^NO#rST7iTWe=zDG*KsL(zrv`UL$w4B~>lgxJ~<#08WYTG{_=3HZ!grki){mt(Ca_8xN0>K|kP4fj}7H9@g359z~B|UbXcT%Y;{ah0sS?!RRzE)xm=d(AJkwTRN#7vC|}CL~;w?hi1e9Dvzop_%5}a<q!arSP9LXS_CVe@{Jk6wE%y?nRbko_@abiqF;}rT#j_6@;`p?J&Z$ie_222KcK6&iO0fJy{K!aLbCC}AqT?%LRJGAfOIrdJsshcqeiJLsh!TGP7&^Dl>%h0AKcpH8>t0aU}2y%2<n9|hb5jqZ=?a#rR=26^$oUkaqyJ~TN@ktX=&t(<`nHRC5+?=T(YA)G-5j^%`4nH2_VcjbS_SclNh_pV@mE4?dibw==Mi>0H{d~45L;$j$^i~iPmXiffIE!54pvT8vW?JNmGnT|7Qy#DEP7{XD7m~6G5d^5+t%!Kb$0UOJij8M~DMF3SSN)70z;|Yrm@?>ziAQ*;CdZjJ_&HHOgegA9hUHJXwwWe5pTz8>8)dCGF#rIeQe6_ELJ1g{5|xz4emqQPs$PF{0x@4_gbM!Dndzt#ky*fB?k8x!${FUI_=9U)6D@Gs6oEsJlM}9>v@{(A|tdi1)I7(~H_RG@PDK%#RV(p;#ZS{&KRxH1On;NejCgcd*OlrWfqCp(8#~e=0D&DU{pZmDQCmC#ri<M(*Zi-U``3Xfyjyu)VjeK<HDqvf?kV(*sl<E;Ht_LO_N>G8bTmErT%B;QJ2zN|W7Z5n>_l53EUjpWGzv8_qvV%%K|2ltn1BmmiuD8iK?*jFlR%A_-mcZ3^y=RqbCyaUpfCYUJdO?xe^31O_>UL<<=jyOly7IM%<tfMz;s3n>z3eD6Qs-qBVcx_KcTV%yjtV8>$P2SeeG=fts1n^Tc<+3Z^8Qe?*Aka2b8y2;g`#xFDu&1&;BGJ%p5f`9hXE*jo(`aU=4kg7a^Q~)VKMMt;ft7>+EI>K%hG}-@3fDjM51SzacLU|q+0fUjxe|hW!ilI}Z@N>l9LO1LR0ABZacw7=<5VsZx12v;|*Q}r%VgL<kYv$JF1~8oq4PBhsT@&rjK4F*U=8+dRKtsHO)kS?IGZ1I_$Lk?27^zdZJ9VEOZ_a)VY60Tn1qFSciLsZ5W*DMj*U)8AfB{&rl|cL=JtVScP>kBN6>EqbKzJXJFEAB92I$bFXQ2GE8?pAx;j-qI0BG#IMgl|dngb;D4`v5J(zr};V^P*mv38}8$8!YAIC>8L|9?g4pROnCPKzM9#-6uQwyWPF<#DXgrvaFPAE_C_C5axHkZB&nl2D;i&c=Kq08(?hZAU%?N^j!1L%fcV6f_pK<Tl==WbC~lClfe7WfElA5FfS#%qDuQ)u?!#pcgR7z>gNC!?Iheuv{mTPj1M=rCKcByLp~tk@3&i0M-Fx7r=;enwMbrts1!f>N6w|z2GsgFC(yS7FZRpxmI-GVQGos*`vM+$7FP5i;39`HU-7-QP5wF8*-wuaL;g=Mugh0nWPvp(GqAVg_@y#_J!0BXZ(9$2q2`BHFf83qhC;f)^j(s*<ackL7M7t0iZ31+ct~>eOuiD+(aK{=cOx*)vt%KqrN>K5d%D>>)$s7GeJ2;cDIXGLjulBRcC-f5q`2-6;eVk6=R_S5r=T`xYqXH!(ga%;ra6gb|QJ$=fGwJbs^;^Xe}QgJ-KYJ4@6L78Pp>mdH&pv<x#7=ZW#2z*aYg;Jm@PD^({#GmnObHz|dGFjp*7Yj;m-Aev}6LP80$d1(UhmjOE&qLX(yMUeHDiEnvSNm)$)piRKYccH-L?X6)fy{>Nc<T2Pc*3)v={Zt-<F3O?cz($aNm6-sdW(ZpXpddSeQUEmS|XK?jC&0=zpImA11JgJyQlVDPvN6P5I_aCy7TK<!uSR(6(MGtNPAo(a{NL3ivU&Uo$)XWIYa2BZ1@`7hO%gd)#-rEdRn(?{v1&#v>K_@;ay0uHBcWczViq_KYC)yGXDyq&vAQNXEg$>b5h{Fez<3h3efe0l-AXM-SL54S`V*@<(7}NB!*uk`VITAT`H+Rx0B4P@}C}`FJnA>Z*&9H1Sn;wnQ#p&;f8HYi$XM<aP4RLu#69diAKw6!BuAk~qSTG4`%3~$Tl!WbUQtTacmn-7x#XFZJZgzfoD*iU8FqhKo6B;BtL5#hHHpI}rhZT`mFKz~JupJO1AdlrzMN*79*F-)B$cl1RE3Dp}KO)9uv;-h!M{Z13-*ON$jv2L=P8ApAf5TMqj*U2{buLnS79T~eLdVqcUEO{ZK#3sPZ5(;sViUGQ`$>M}9~#j&s~o<2TokzqTsTw4jFiMPMh~$lT7e>%L<zFRi)y0lDKWdO4CJbTWI3%hCvX{!Q(GI?y2=0!zNtqXqoVtB43-R7o529c72dGTje6mCiRnAKbf!CH&%?=p`K2qMt#<`OCF)*qc%8PVOb1;SfsFZqd8ivzW(|r|WGip!5c3o$gJywBJHUh~h)y^Aex3elZM7-Sy|5sXgs+L6r_A}0zgtS#8O<;H2-;En-!Xt|0E9(l*+KQd2Cgx`j+|pLX7ol8nf;I^ND8<)4tZv3OgjRRa?Wy074rG7%EL8#lA$Q%w0XR%j~x=V8A4zUJ97*y5=Oa}T7~g!a+P;&aulQ%dHCFd4ej3g^^F}pyStR)yN;iEP1E;g@fJTCBii)gK2@b=7bu!LDxEr$z?~d&xLvLmV@|5!1?*978y$v7<p;pH@lNt9I!M~VFl)iO!G7r=?L=S1tz_@%`+}|PKkAa7f?_p>R}>WiE-JvKv9<NDa-B1k+5Xx*u*qpdN|BxsKEONY0z%AOf+T(XNT>v&ctikG<hhy#d*nT?q?Wjuc>Froe;l;O+WnszFLHEKhjxxwoOg^MK^}3CR8EZ2%l|F6a$X*Lb4|E&oFBDD!8P2}xjCY60)XK^Fm-i!_09TnY&FuOZzJej11|@1QK5RLuujDXeI?)&vkeS=Px<qC5Fr7%T8#)7?hFM4>)zQgri$?muaSywiI$J&7SeG6NMl-!OO@<nOj-oYW;&D?uN~dm#Fjy4g;jpRtD%4$i8)9=?o|V{w1z`fr*ULjGC_1FRMfOrU;jU>UhU6FD-$&gwxgjL_A4O@VH|W>(||m_`Deg;ck}NbqL4&W3^GncO>VMkGST(UC5LAJ=ZmR5(dJZKGEgkxgg+$L0{>B}C>l}@wq_Cq=6*J%s&n#fMm7BDJ!^*()BC}k#%+`{5M>Hd;61`c8Gq=3AC@gd<DHFtT-QL0WsmL$?~*tV9~!jZ(GV5gD6;76jtE`2`-~RF!5vs66li>S=HKg?^en!hB_f0E^zQ`zc^qp1xyjPrZD?3Y-)`_b;uy$Xw}j>(1Mlg)m5fCtew{=sK%(oQ<kOp$uGYRJ<(K-uqF3*_mFeTK!u|@tLKNiblfzL|0?Y+Rzv3$u<h{}w=+N17&%}~r#Ns4ZK?;I<+&nzHkG6TM_R#ol8Z(*(Gd8kkOJ|{m?&Cal`i-w&xnL^;;s6!0DqvMBuko@D<JWe6y!)KJa;N`B&RCt0l`XJ+uNN`W_kEwN_EG^UZn^FON`f$qogi4VTor_0^YyD(c#Ra1;D{lHc?O|U0_+Wss~X7T?9+9Gf&C^gp+#q}JrBA$*8+efi)&E+MxZ=GyMFjm(?2*!>r)5v5M#5Q0AVvaegaFDy1s2d=V{jg3lwP`9WU8<d3(^f3|Csz$nQE3*#gIwj*LMO$JxDmw4A%oW&El^GCr9|l{edmM9WyirB9z_60(*0E0PVNRltP_2yAu4l6@|LCvxS{A~Niwwl>}b>-YI(iJAYh0d!1LNAHGU!rSqy+SI6rOu9HIB$+VP*zc13Qbp4Net97#$?W7*37u7y4-}vQfNeSjq@e@)B84+V;7*394e<80PbNqp%_OOhkvOKciLb@$@~y2yTSF13h9}ikW-UK%isq*ZP{nzFoXGA?J0(@_L`YL1^?@1YLm1%&@d7CWGXtvK?(FXRxr@G8`P^pW&f>{&vQz1KyXU7BDYEl+=lI{-bIpt6q>kaS{cHZ3M?6482u$TV=hQg%CLeacgeY&N+kbb=3>%ymlqeZ?EPVYK*uBTs9{#%r8(UwN&wbZztc=aIZqVPx1p>FUpmKnyzyTrx1{4So6Cgh$$((I^&n95m5Fwk&@7@E%0yi}(b%m&|v=rIgnOD8F`+nUPJd_SHJNe%8#__$257GTsTyQE>`K2ks7g+|!7Ig0;zej)0uK(VHti6h3l|J_JUX9294VfRhNB<TXGVD)m=%7RHmi_v<ef-?=voGsw-t^mk_SfN*c#z3tGLe%V361}@SVOb#Rbu5*frCpLg*2o>#kGlzPiz(i3#6&p2cs@6<ztaujPRj*&5vVzo)ULcrNi;&EzKe+#@H_@rh;C#m;D|-e@I3Jri#z-!FT7@YhR0?xSMlR`(A7wp=-p0-CnoJBrudoG?<Wp^x3<8xyKK>j{msYR4%?j3IO>mj&(d~KGB!wobSD1A6nsfXS4e+okxS?XqBO6hM7@0XXc?{cc+GDXWv|5Y}c_FHgv7qzvRZ<-`rn|fB*pUnsbdyGB<T+QEY$b+Ybr7*y^Gpv6WgPOHZmHspX?a8%#}R>he94{x9mzFj!sVc;@VSpG$4WjrFA23fIkA`i^P0Ij%(7cwe7pZ8Q+OXrzuNt9kMg&Ba0_v1E{ol(xOjC+y-}<mS@tbNkQV_b&yTkr9!Rkzvu>t5Jz1kOj2a2fv>bEN~6Jk1hcL4@hJvUvpBzg|zlwgDpDQF-lko(8r>JqM$@@cxeG+g`^<Gqqs>$BiS~GLm=C#j)%ktnN^hq1cQi$@1$$;Id=G1Hp$NY-Ti~mUqXNH@}F$|&#^g=++y^XjipQ2I!gDXY;Whf-OJddgHQ7Ny9oOmbnhGTuRF?r4>}j0w|wU(U$#Hl&N=yFyYG+wq&o;5l>N~?*Ukew^#lRJ(nKIMz_86v0s#U9%cJ6IDLW^-J$Xl%Ws}*<RCzpGVKUQZH517!$p#a_EDOtTR++6Zm~GIF?O;}eIeVH|pkQ_q(MnUTX5!P+L-XO?4`Y}<TQLEBsGSWamf6n;IVBuOL>ED>ggI6$C80DbXgnr)R_A%dVtFuJGp=R^<{EqK9>fR!*a1I0yG1Q4qk$z<PtXH$xzK1dQ2<mU$8#Z&ih_)XoROsWR~=)kLFdvG&F9uHXV0M|m56a_+Zsb_T_AB>9bFKamy5|1%~@gMqme@$B*H=-AQw=TPKT<j#>RwfMUF}9x(^PXbQ4KFEp;sNY&Vgz%$yv~U=`L^Yj$!js51<rRuh$r69&)&K%xf%ASft6<zOwq(7?jA)yVU~I+#o}0}NP)JDo?T1I-8rjWG3XQx{VyMomP}#RUe&s;auJEX=|ttCNc5pk{?n0v2N*G>%0M4-*g~3?Rb6VyUHIZX9z=fN<~*5t3qlXOH(d04gt3WfM`Td%VLt8Y7R1V}b-YOhlLmvz{5W+d_1gKNfQ*rnaxQX6_l}fkw}{2DxSPcD>Fud~Y3HL>3bl7wwQ8N>S&5X^)vz5M{x$fp<I|o$2uoWfr`x6&j=Fq+kx9aTqlrLFYU89iz(r2KBP>_KyGmoLd<;zLUJpedA-;UTgi$J@~wR?2gg7bSGoG<R)Q1k1ic-?zP8|{iBQT{o`JfC(=3heczm2AHKtn&(WKEo9}k5Wd#io2mrg6pFii`Vw2tv@z#!+YrgFwR9Ho-F+syYe}3!?xf{AB+ZjUd2o$9A=+50DyM*nYY;H|5M+jfL7v+=g<9|zF?~k`P_aKw+!6x5+IQ_7-CYw*V00ME&VPxjWPQLgcVX_kb5jOi!7=^R<hp^SXN;@5`DhswaBps>4G&<U>DW=ij7?d<9-uriKuW;Y<bIW@-6dN|sCQ7}aPiyRa_rZN~+5N%y-c%QNhw5-19S&25jd7k+R)>^nFroUHhT)%4*@3YXBkFi}hZm-38@j*dY%wr)BV{b@&2p0}uvH_~9Cj4Cs|=U6W$L~~qDb;mqS5O0kS@}&Ub9bsYkf;LvX#`UsIuAUZj&o}dT(Lvnmlq#MGt1V%FQoSFd)UC7`t5NlPKk0PnD#KRI_qf3N|&-=-Aqd#?`*6`;&!ST`E6dr1^Ui{uN0R^b!4k{8UNQlHD%~vs^@1WYMv1x6dO@+UTr(;$k8c=F$F4uC`vbG^z6_qSY_AW$1cii*Qf9sQBJu|6Ucvo4Cn;mCY~0vReO=L(FnDZOa&R*HRd!h?Koq0#z#mvnou+<$}6>y{orlPtwM>t5q6zDQ7d|(UfVo9%YViTIl0hW+-JeOdK07&5dd$Qe$gYZ~dGqX15isYE#2jZdMx`ld@Q51`8IrHDF4K*u)ZHB$kAPYHaVEt9yCd)Lg9w`sINgc@mGs@~zQCYdsu_#chLsY6ki+Gn7o0J(nMb$>C5;PDjMv9c*WQ?lU`(T-BxG;7uq@0g({7H#rrGIdyI8P#R&`8p$BpTx@ou%Ixd$tPT6b?W@_z#qw-5b*9I%9shkS(nuQBP!-gqkTUQmnHn3F)e29Ra#|Q*qft@u@K`=`l_C3zK({7^+O+xhtVO=T*;`6QxUD9MWY&gVCMg>t4!f+2g=gMYWYTXdBQ;c}%p@xsGwJ@Sd->8)u@uDflgVTzMNt`LchN(lCUfeFL6i5L)cky^*>7_5rO{h+vo=(;xnP%zozpZuqE#&mZC;CNr^vGvDiX7@(X_h0R&}+(qLc|`qfai;9#3y3?l4M+A_2{eHef6g?U~(~lRG;xOwb80nXs!<^a+ciTGPr*IB2w%heDZjPKQbc8Bm}gA)=H9-!d7F-S}^iLxTy24%5zX*kx*xP(cP1cvr$!@YxTB$Tx}iW_c<$t5XqWG8}p16h)G%@=(+=VJPmWMU~>2OuVx^lnzB&o?V@mv9`iy=*YCWsK{itB7?y|lnEtLL1#sgP*glT6>GUqT&=IFLRVH$8!DRm6GW3E`Xo)%M#aX)RyHCVd$E+qgk8)zV+D-3b?n7wbraEzwXv9q+2GAIJs!=(uBr;XS=A-uLNx=60rq$R1$H-3fyV|Qax>fq+vngTephS*o}CCb0w5Rxdn^VXj}5`>Kpc8}kbx)y$T5unz)6T0@f+ZPo;&IAa50Ik9XvdE?cL!c+ymHw4hlwP0pal71CDqP{v1fE0?`_LFG4tI4A4Nv>j>fgKA^Edf%tath$i8~iw-ivGw>X2CQ?d=2p_l$l-X=nMZ$ZsgT@e#{{c4!a76UT4$KsI(SgH|0S92<LV^-NxB?Hi{T+bq;Q`1>hqQa(!GVR}7Km;FEwS^7*)68CF4UA@I+5<B5lIeC?3x`Ep)7YNd)a4GsyH|-^T=c>-G*oaX)~#LBz89_bMwAjB1Kc!4=5RhM4A(Gk-0@NJzEs3L8Eo>(onI9KHJGUTNR7gibYiJ*?iWCNkGds6;vB+M7y+WY`tX7DuqBWOiV(8tINc61#qU-;Db-P3B1Slci-0}@S(s37&Jc=3WZUs<ycsDw}ZnoB`BO$_obyilqH%OqQzjQ1)4xis!U{r&aOov0D-WrLD<=1FZk!Ab9Ud*M&6zK_F*AFornLA-!GImTN784VpR1|>(KBAq!<2Rc+8-*ulbB3JV5402?i9P3*Q`Ri~6NU*Xr&jaF8lwupCSXzyJa`fB+u45J)r|hx4pC?B(yBTa~|2kv|gyVcsE?sGV#3-W#*KiTa5nsKNxr*JBp{!JyB3WKyyR+n@j2yZ4qjx!SBF3JA??a{WGO?1vPiypMD~b3P&~V}|SYE&SH5F`W%^+)X`8wDAW1dhTv#Kmo(hjFv4Hjg+Ga_n4cBK8g%bPdA-Uz$i4L1$<kS&$5FPX~6<)(4I{EnNW6`>{x4#wf`@}G9x9K$1=~ce#($r6eUi%$YQZ%X8WaiY$ZcwLPODx^~&f;BxBOcZE9;5N1|_$dODz`P$=(HvXmK4P6hMXXzDNY@yw3xm@~62u~;mVi^qx}NK2wr!}3@l4bER&NIDL#hFhDOh+Q6y!{gyBNY_@gb77k95z7V1b3y7%=oucn99{Ax>X|Fj(U`iBBzaH%(acytDavNjgfK85jH$6fzd<h)>Y+$xeoCaPgTr}Fp*)l_XGHcTiXv<hsDY?7S86&Fpa=r<PyiqvkclG_c{msbArR-`KGfky6OPSANrGB1s=^@%hY(?g83G1CU?31M0DlPNRV2{-`A+q*nG@f+eZ2Ladg}XRkiBFjhEzN?R##7tE0q#F&7=q;MM9m&BD3bF0NfO{%NI)Z{+T}|NPAW`jextY*im3+E{XnHxX?YFU=Wmu?pJcO)4XGw9v>w}mz7OX$QYqIsDXC1hK+Bs!{%-l#n5mV@AWW@{A`<ttOZD#=>X=rMk!G)^$!Fz2uf@!9IkXo*U$9bsNeS%pT1LzcE3}*FoN`O#y;7~eU9{jj$cPVRoAGA+oBw^>g)a7oD|C#5(%Y8X6<WfcJhaI`hf@Bre~T|I>aj!BcfT{#s0mT8I+h(Cxw!{a#n;3jCo|%*&3Ek>qnw|>zA0?5Rb5gPi`ZNt+C0r*-+ONb<@E{q%84No;f~%70hP53bbAj`CP%SF3^oXWW+BiLr$?Rc~@z6-&;PPF6Br(#SmLB8CiMkz_Gk%O(NKPrW#d=VjFCbGX(rLc^2@|_@;pl26K8rTb-|!Rg>MPNuW4E=d3ct)h5LpTgzk5Gd9Z&?bA)OFv(Fhvg)3QI@<aSzH>nR>d(YT8VQmUgf@xY_*f(pm4HukpQgi1K8CT$%|12`LgTvKi?OQ1_7(hxt?Cd*7F-)d4kKK2YK<%#riqXe1+&5$DDp@rF?0$WA(-WTa8APP6-iHkh$F++I>LU$Nx>eE-a#zbkWiv}39*XVI(WT=0#@0?K5^2CQU{BSavn)`cCon(<NnP}TtYD%$x6a8b1jYF47IBvD#h@r?LFv`OPrjuy@SjP0@(>VtE~gpzId+nlP!^(G!(;bQTZBy;Yz`R^Hix`iD(dx&s?2|w5xj2!zHBD{%PGsD%u&CtxQ3zqoiM~RGT7c`Y|=l@)rNT|6!E$wSakze#8`;e1a)M>!mzmH-ks*E|4Z%cJ9H^mAaeX5p$79CKK9;4;teaI3fS`$zeD^PEXrm%bXlK_gXg_8wk#`X*Dsl3oxdmxC&&&c1GilhTLIqpj60ak79}X$$r|6ypa;eFP|qq+2bJ(J+nJ%&Mghk&g-q>T01St8l3hooFkV&{@9;xVOg-6w7C%CORm@(?%bB6D-0f!xto2Li+WMBs$s0reLgnL%MV$Hcfkyj%W?Z}E|ea<uN+vv?6vf-0(~x3M)<ek=QvT+Es)dwFw@+)m7qI*!*otxh5Oh6$8qHg!Gpr;pRhz~q$S>a&g}|_Qo|Nvm9xXG<!GZ5lGq6{cqPDM;IJ-DK4sFYyQ9OjSBsoOZ!&>-f=^@uMIw#g)KNTd8wHR6awTKcO&CfwAsjFM>e4b-vm3Uj7{}!}%Q2@d9Dq^-nQ=zrt>|hzR0F>YDTWRmE<Unj!c36Qop6&5gOGD3JPHb!(2K%r+_~y~m$>%wIo<q<PfM1k-kP~0j(Yf}9p43ilDF!w-iCa$NG&h3q)iZ?8((362I*vQ&$q_T@JkNVd)2o#uSUE^%H!LT_kG^IsPASBWIuWmjC{Q7cmR8k?knkC-DXS0_3KiGlW5T#cP>e4hs-Now2EPHKx3Hp*KvwExX!tAm#{s&_~A)-J_hLPs!Q(1(Lj51kbjm6@>UVowMmsba$0z#xGmYq(>uf33%q<B8)k~165s~AV>Bu`n5Ym)VK>80j;z~ZQ<|Qe03DEVVVLLfm23gEl{p?&$9|CE1RUs;>|IaG|AjfH;-mxZEt8kU>E6N&02)v@6(mayCH2|pLyVaq&)37=O$XhI9jwpM3w&Ze=aelin$aY27^ba#a0;1)Uem-mq!%l)vN<|-xepO~FFHV+k?z_Nl^UcKwSYn7Nku^#ob_PJA;K4TTIGQf=2k;ik$IyULGl!AS^{b?9Xi*DGs4GQ-wd~muQKvY?~Ep>FmOGMSNim((`!KDMktr$&UHVP#3K#<=pS>A5M$U4*j7yda7F!UM3EGC4V7B%s!|wiTLhR6Mk4=p-d=!beHL<k_4m_F3|vO(X@%H<xYUT}t&jn$wu$4&843y`QD5gj>7WQL#j>#ZV9$j<k|Ka2PT`#rG0Vj1a`i)B7(z-jm%G&HUz&`f>@!l}-Fr8_l3B`<0}63f&w|EPB_=IAfLWO1$>b|<G_A$E-%!pbzv5Kz!@&!@x)t8<^Td4D9suh^Qkv|xINhZKsZNlzjoo!Zdq|!I$wZ(?Ji8j*Jr?94gkc_F?IC?D971t)iG_B|iIgU+wpZCTREjDLt+Oy#Eu&cn9XbiZN=;%m1F)d|_kMR%6+jlrr(t8_|HR6RM%UViLw_wx)-b*>9<%!Xq&aE28BWkE98ZxqA378jj4IJVe9A)eii;}Gu3EYc-<1e9w=o3skvkMuTvS$gCmJM-V@$aOdRbF{WpH>xvNgB>yk7`FTt!G7(GmyxMSs4FA;6SsPWi?vrU;sc7s$_7pr}4b$ddUgfI6(juW~@S>AwDp{#9SKu_>GrLA|=PqRdx;O4rjTiP+NnS6zr$8nG#+22e9BFH!R{tH8rcD<{IXc$4PgXh0#zyS}*AG2H^!ege8(JQ5amup|EP;BK(!v2@*U?ZpJEStmFr6<J`sk9xjaG3hg4qyCK<F((S@<Hx2b85Ip*8JchbI#7ew0h5CW$UY}#0jnCTj0|ZR1pc#`E`SJ5$Gxcd;gt2{gHdYlzXMZ*o^p1*%U#V91P0S7A`0egNC|y0S_th#Las4;rx5bI+9{E*nG&ayph&?UEeU6^9S|`~hJ#Ah9vO9Ut7#@BxQEoZxi2)mizQYO-0JWV&1G^NtqFGO)#$c#$a241-EFW^Gc(Ih!7Dx4?`^1`?bC->*OHa9IA+H+pVhtvNUL#0oZWUXDdX}}WMZ!#&>w`M?kZ3Ute<w^X>?kcn^0^K`%w09kBn+Yc6XUBp^Qg0Fyw3%vvPQ{CsI~427wk|`Wte)jZe-(!*h^l-Z^|}GqSwH?ILw&TCifZ7ic}fuJUgF^=|>}%O!KVu_Z(eWIlU2Z~UN;-o_9~FZo1$w|qe@MxlDmI^X}(yq{aCr#IU@Etp=$P?O|`KrqteiF1}$KOJjSYI7*(Dyb2n$-Yg=G52%_c~Z}RUazEbTiIl)xPA*AHN`_Uuu0IIv3$S58F%bO!ky!x?M9*l0>IhBK&~pknR=~_@`%?ULB!m>C(>545^2pDTbfL85>vcUAw?M!x0{b18&UPc3&u;0YH<jNmIcn=MHS!-MXC5{-YD(}Y}Qn{MSTETQM&NhDc`Vb)f;+6C=pZBE-HoQppVlqS*M7Ys+0(K(gSu&xxOpRTqM6T$!U^LZZve>a31#x>U=C(Kdr9T6%xTq;v-xKAtmZj+W_N)m&XOzoV%=({e#d*vgn(*V;fDFdSz+IHyy&9pgEAn-d?FXcjC>>d5C!XiSZJ46iPKX_Kdk-3eq+yr<#d2gqkBkM)n>pyF=Hk@?uhN4_uGjkb{*gSN_nUqw%cDY-uC+C-E}zqPKYd10S}_0OS@a^&9!omMHOzMsg}3zKWGlaq9CtCEdev@fy#Hu2QN9!_mq6s3m!g{`W1Qbi2Ta)Rtyg45>?>T**|XE<uI<6$t2ie}Z3YQim(WSLz-ZsV1W`kzFMl0Tc%vrpBj0S1W@af7)Nrr5Qw#w9T@*DH&a!p@$RBt4MnvS|@7adw_6k6JIu{48L0v-`G-n9_Y+}-~d0D3jO)H&YaQAOTZYq+Xxafi~&O80hJ>lXzttIBt@BzVK@&BrJ6Zan+O0Q_w$rR=g@`cT>UulzN><_OhRk8+esqp#dvd=$3kH1qhVPkFAh+sbhvmx)0|l2jt^R;5*Z{ttYo)<8lfna<g}n^f=w6{EXz0t61x`1ki<gPnJguC-{x1!r5Kd5zF6X|yiUz`*wH=W(ITJD?PrxxULm|6hW6X6xwdHp>M+GzvQ*>Y4PQ2u^U=%L+!Mig9LVJn6lr<wnn=m_jP5z5Dl?-4$xHyWj#(8<J60`{pzuSx&^O2ww$e^@YMf!*IzX1$3ny&16eB^CTr`ag33*;rZt*;sbgF*c6YQltod{JP)}7baU>k9!Q<p4jUHK=sWM3l|nj}LQ4d8k@M|xLjCbDmA<{6Ph-ktatU8i0(Ree+15ousU0Fd9=Z`6`U)k1B|u3qwFInF2Cx4QBGGZwGeST3@a!X7IuK|q9A2j}D?T7MC)>72-Uwfv1_{MJmjBig9S;<+gx``TCW48c~<=`-$E^vRucJ>b{OIYOj_a`~F?S3)L+N0!o5@9?CLTqXH1laslRP5~Z1IErF%WZOG1GJnGs&-@3+9K19=I2IROewoGU{z+C}PjYD9(&GRhlZU`RE}e*nc$^JHfbFNji!DhD5n=QCj8HP`azUNFG#1Vr+zk#Av=|v<LJx`Jp`)&i+M_c$dk9XXy%itDsnb`AfTt+Di&;)k6zH6M43e@%eh0e|uFYQ$52BR;$4I!c*pK6iG(cTMcT*a3`_w~Oo9dTACpq`x0IgLCYIIf`JO;Of1LeAXa{ttl1Q-R?sE+W#0y)q93Ec~#!RX}>DggTS9|KNQBjYU^Om_;=(HfYoDCt)k)u7)9L@GYqYy7%=s3I-|q7t%;x2Hg@JKW~m6arA#cHwscVzif*?X-T;ig{%Fj;9oaeV0+*%gQOn+_icg52O=Ada-Od8Vk`2ZkIt7*1$ke18{6l=T}VE)C92Q0zoCL_a(4~9+3@jhc)>@(2*)>`N3^%DyXLlqpn<-p~Im8Vt&qo%v&@K&D89mBeDcT&k)S_P@>-fsr!M;QCehqY$d<c7G}0T767^6pToerWna({(Oy*HIs;x!_fcz?at1Yt^|&l|fWiLL!TP1adT=(cl^`|RY9rJx1gW|Ox_DvtP3VgPbp6B@e`N;49UxjMSI~2HJ$r#vi&zLZZOIa%epc7D|EzM#`-q~Q<gv?3*&fC-s^^-XG`gem?R=)dWvEv`l)C0(0Kp?wgZ3se1b!<^Ki9~AM@*cY#6>QPUwAEKN{rGALI(?nZJO+0Nih~V3AzFgE$1Gr7|OwSqQE_$EFX}s8|>hYWImv+p7o9@_*Lnko^Qg%P+X;-?p5}(C*9s~+)m4OpE79YB{N*t1iQ5-`?qT@Uf0-d3z_Qzv_Cv`ZxFHP!~Yg_tC=+e60G9q!3f*81Lz?aiYQ;N$&d}Z+O|f+r`6(OJ4hw@b}v607qScGi!g~-Tl;xh;WgU(MGLcqk(fr53H4WKjJY3&fSvuqc`C63M_Ju?=JvA}FOv8J!)FF`>=;LN4l{J9%mXy_A2tS~z=CW<w>Xe0e@2m*5F1TZU||;9&lzWs-ZuSy`u_Ze-cpQ1-15=9f#P{Oh*j<YRxo09zt@}eNEt4W(^QGNt~TT-oyt77DqRx@P(p>fPxAW%8iS}}qONg3F}sO(MbXd5)R8wTBQOgcV93n&O!oUkMnzmLsKIG)_rjOWMtb*k`H50B)cka8kr%jgp(&pRov?%wckpFhEn4hscjr|HDvoX6{X)~4wGBc8v-F+dcmo#jGS3=HAOr;-ZxLTL8%<`hx?a_>i&!G>AoCV;2Gwc5e>e*S<^nK98nVEd;V<DSES%KAg~XhDZ<UOe;N{_W>CMZHLm7$EgZ{~GvmYN1D7U(e3)r8!yFF3$07MKx-{^F?SW>IeGh7OPZ>Y5SL~&`vK}|X7qxDy<H<(s^V~$tRy0j^7MV(9NiDWI+4jH`lQ&DRZgZl)zGWItpRkYZQ6+gzJ2Cy}q_5u|j4w2}~ERLt&?d6!!q1LjVHsp=e!Lp23zs^|?2Ab+?%er>;9|8+Tx||}fLQ(xm`i6;5(d;5ScCeuLSx0s|?76$(X^`)Am0k+0CA9Lkn2fl@`PBTQ{v`7}OJ+khc4RAn!W(!plpZpLBF7ut5h+BLZE`N2dapDOW6>6}qngShn5}zFdaHE(oVu`2CyO?bd|ZVXNc6=>gPee^F%}_|>1!Z7pMYI!T^EL=g#&87iS)Rx8R%5l-R+PmQbbBBPv0t}3-!>NA6^}+Psr`&-Ti*IC)^6XKz>~!k@Bs4_`%PrW{ci2MVs~_vc*m~aA~!-P-vl3q^1tf88&fS&10WY>Z&#Ep_o7#b_Ge+TnL!U!1aJhGtG-E*H0RuRUPLJWdSJ`4=XnrR&obGcQ2JO!qpdZqa$cY8G<${@;$hanPi>49g$bk{My8*950eNyW@r3Wu|$@_)N=%#T5&00FBWsZUsJuyM~tx8Q+X<$eU49HoqkNL%=T<yqM%GQ*S;ma25JVk}#YqXw8!M6{gRufEon><b&#ot>)=&z&S%>l4eLYesg4<GkV4@m}1@V+|5ppjfW=wZb%v|R(wV0a94q9!bfJLbULvAs*t;Y`6y6dv+O988#Y}vnH5nTtdkdXhU|@&pR9J0L&{{AZ7M^W_7^|%uTBJ~uJ!dt$Xup&4PlyIJXJtPgO1M5e_!zrxr$!BxKKG+xFsDx5q+<rXg5sCZEM6$-aWxx;h8kNsW}Er)kT2c!w5edKFUfBQn&F~&CRy$Zzpr&u|i8sJ!D`d+1iC7K;J3Yb?fw>tk&~hQJ^{kh0z;=FF~E+P7lb3y*yP#7JHi+`07aP%-;2MIA;+4?#a|@`G%YP)`?uFVIb(!(MPxGtK0Ef5DZyJ`nesgj?Wb5Is)z4pQ}q%dX!kS8!l!ROu1!S@xt4ItUbsmgZFBI-m<0skn<~klHD7>72`p7<6}O8#=qtUWd-~EhHY||O&k$>;!g<JDu?-qA@ln=vBr=7LM@Y5H43V14jDW2I^K<6Nzp!X?_?#nYE&tMgBHy2QsS629MUh&QipZYu7R$k$(jumE&e(Itu4(#1?AW1WGna)$zs2cglE!k4?x$&&}7c<C|G<n1cz`cIYS~LhFx1DiJ;!sb%r0J2UM%H3qM;sc`1sx2LxR5GBy$<LI&7nx={`x@6CG>drj04o6YSzhC_#>nQGAs_JvuR$O_KkViXXOYw17Z7J(~aH3ZEs%Rs|94cdN5X@Pr>qTwz(-}5s~N|~T4j3@-nA@zdOTSmM_6em9|A3s(!T&ZNm+ISg^3X$Yn9eQBUOvLrv62^0M`Kw?}dP9ITGq@5DPO7Lh0xZHoxk^^S1~P1cA_p1XbvOosN=XMsU<d+V3*rzu)`wx0fCRvF;mJ0!61VIVJeJv!SDfRTbkG-12GT|6-axc7C0QKEQUH(AsYLOUnqeE^rIk;e*{Pl9s=jtpr~7KNKNfU!by)DtFZW89+U6$f&kGz~S|294F+tjS1V^duF}aFo;vnjyrB7UABV;ZeXo{L2zA^e}?tf6A?QZ`>jRQA=S7x3EwzXszMo7KJa%luj*kMUD0ZbJ-;Js}QK9LSz>2C*)+9FNVE?ivF!ch!aeMrh%5-!FBeBG=<1WixT`ZQAnQA0GC9kw=0znPZwZN%S@vnYM(i*-yoLNt#v|1(F0<wt;2a?QeW`ay|v9*Nkogr)zQTR^3iIc;*Ku{k>4d6Z;veR&CjWZKJvA%!TOL+Jh#yjT%QMJ%YoH?n{KO%z#Sk$kNqOXz*>p>gAFOjtV$lQ;9M6Q5wN#I$rX*IKHNKa8u@kB-pksLuLHP{1$dWZxXL^={?EaqMe#&VF^?5AXUMzEh8E63NH4$k{^83tto?e0Y-VN^+6V0GG5pVv?ga1r(6-w=O>5Tz9fH;#qOoN!T@`3gt`}l8fI&=IKa?yD&JiU4YWJR*RH=MBRL+Q>X(aVB6Q_wHNFJ>DODlMc#^*nu8z(#Q8=Fo%;Vzbceov7WENlzfujo?abD=$cxrN>QoToq?JCg8wG36BWUV}(w!9WsPsmIcbjMH*=7j<87|X5-^U@hOxh+Q-B*z#RQW~NMosWQoPBJ}#~!+}fc6JbgyC6uzBClahVYt4NI&7)^7mNH`={Maw)7N-)v+sn9zS=`Z?TCkFylkVrE*)wD^bC?uqHchO=#1dVD%%Gs*z7a`jB$%h|U-gx2_*<_k~6Y+pIHH_A0$MHvfW<&fGq7e>@pxolVfeu10e1Nr9b+L1R6xaVsUN)PW*Wq+l<*i#vNh!4IzjLl|6|Q7$CB(|D30|3MHbY#R=A4WWZEWuZQLqBYd<#2Lz1?o@a_3L%Y@IiD-PItWjW<j!i;pt15-u}YfRdWlN>bS0!HL)o%ULiVW|Si)34vC`27qz%V;<V9YY-dTnwYJj&lZYcZ@eN~NQ>g|oI?ZQCY%MU9Fx@&~cFtDnmxg&Fe@QaGTIHFry{Pz%?j$F4Jtjq=`<$(7ES}%?mP&Sj^JGmDANd+5Ff2UKG`l#)r`P)E7(ACKoYTBjZ4yNSQS5J=Hye08QJ*w5&KnC(9T5isR*Fypvn&##SL3129&M)agDv@~u3-iIOq_O^(Z4TKMM3Kf+j^UsRfw)kHT82HDJmh>e%$ow&nmoWlmm$M>#xOus55s#SYOCc=kGao2Uz5M!Va&>{h6FISgG|6xBrVT<N1lwWjwGhRNlY)CheMvdv3xd9h-Oj6kJ@XHOqq3SKFbKGoW2GDd+T(~lTUD&vE-4kGutFT5|fQ*!@LkzpRm>RZPBR*ihIOVp37Y15mQg*@#BKq9WixUWM_alF=>|>;lz|NLd2q)o@NMXP#G6cfxRmi&b=UEY$qmSlt9mT+N4T_2njz57pW&llqlfuq;Q#!t11Z6WHTyIK|ego|BmVEm2XBPlbp&9JXIYjs&@0-)U7u9`Zm4$jHA=8cfAYwgd}?z_Kowa#A=sf5c=?yw;maC?e-$;T<=C4Q7mEQQgMp?t_(*apuD6<fSYFx&nq6GUhjdbQVl>8>L8usN`1>z(i|N0S4JBLJ=S96X64R(5qP-(V;paFG&4QCc8nL;^Tk1Zh{;%k4!>DiLy}@eR9AQD0Ad@ecmHo^n#~;5#?)r+IbQjg4HHe00PkBO8$5Q_2MO|6_V|w4TXEM>daRkYtR~1u8D!3;l+>$ZYA$91`Dh^h-PS$6W;vX$vl`Go@@^6dD<;=Y5-%Rm$RGxZB1{PeU==sNu)^f-brl6Rm?}zrBAr$%lVV#k&9Yj$*T}Mprq|pGq&gd>6|K%zQiB}@`1wAHw-^1<l>rXKjU?+34{z%_AL|=m?w*av44F$SAuRb*QMY|C;yf6pYGDkO2x|o9R=q>lt8k-8BaduZu3qNnV-;L0p(yy00ukcvsQdjlS_r-jWf~-(kL>!fj}glsJEci&<VKylE7t*<Sg<TYlux15P(0b#5U4PgqQjI$_;^)*4+v7mTWGUz2y?F4v+VG^)$^Xc{)2tV`KAGmGO{p=iL)%uPAoQ7g!mb*r-R8xgi|1Lyc?6?b{IM0lL}iM{E<Uk*G(GxN@4NQi?c!=ibAd^KMoml^mRhAf!H?2Lz5eh2bE^4go)y%*(xv|0I4`9!wer>@(Zmbs;rL)v9<8-HA0CJJzq}}v5k#lRTV-uCmAB6tGtXm{8vUWId+d(kQrzT*M_swbSRjsj3Xs7;#xZS>VODym*}E}JgVnHnI^oTkU8j#p?$!P_F13scJ&gZ8t=KE4JI)gP#W!v*r3YO!Kq~c^CszTznfDig5x_>9ir*O3Hp``qBuOjrLTPTN)Q_?2F8LdD7TOGNDL@;V?ofm-4V$0<Y1+3*&a56=6B$$%RTM7)@6k=heB01miWZhgytB7Mrw#`+58o7iM5ZUgqoA*P=UZhvkzX>L{4ZT=7eRyT9VB=e!?$?I(<}G*5E^<H_!+!kReQ5AH_Bsi~<DaUe{&jgG6%#E{2Vi>{Hq;k*WGZt_7FttTWxh{4oJstK5ELCp81n<jjnj7X)wy`}*kM7k2`z;2L>OAF{hV)SHKu*fgdCNfMXZljBk|azM%jJs>%4KhkI|R4J?aZvva?Ni?F4khM3EI*5XIRR+AxRe9{CWJFZgazwWBON~aL&E&{xfov@!Aqa@--$Kxc>V5<<qWVM(N2KAQstVN2`okzEqUsVOs`VwGzHUOawYR8<UdA7P)?`%4k@$G@>xIGoMRnpyQO%SW)dm8aRhJ4hvzjVsF#@aXjV5W_r%$eIN|lWPgud4`siK8rM#A^Hoxl$;4Z2;4NeuarM?NLBy{X3Y5UfJt90WiKSYuCUXr#{V=h`13EFoS`YE$G9AlFw!Y;VRYl8dr@grju0p&=si4%uE|0#Takh%#&Qd4RUSLB*MTNs3KU&MUz<V$<}<SZR<0UC<OD2sc{8EbRapP5I^(`1*YNST3PQdn>gEvNLk3tB_&BpYoPv$Ul;VHT4}#x;C88nW$B9T{rp6g5Z=SVoZM3WJC=s*O%1*sGuIB<t+n7BR5zLiB;WxeVLJf@CTY-yo_%_>eN<YJb{j22qzF>@!Nqwpaj3&tYKBkfr{wN2N`y>hCDOw&q8*Tw9Bn@895=*D>?IslZPahM{Eu9f*{293uq@T_w&XJw@Gat|3aof?uDwQ7)m^qLW}!jp18y#e=HLh<Yj~n9gK6&t_0AMA--2WqY$@P5tvrFuRztu=M$Y_Zn3C65gB+N7|J~gKY>bOq12P8-XDt(DS5zDWh$p??%cBU#FFb{wyZ*0@<jRt(|S8FerFE@@4Eh}*{M>TTZ|q}CRsI%r0RS$-|#dc9eK6_<wnbU+AGo&xjv7Ml%zoKAh?7Db^Bjv;l4Zd%RmZ{^Sx^>pC)QlbCQWGA3lEqxr|6c@@_dG7e_kL?D|x@B~KIK!Yv89<VbGE&`^?!D(}izB;sLNH%sfxb-S0}P1H0qV4;>ephFJ}&9G0Na!zcd5z(6a9R$5MS7{n(u?;?}%MK=4tWcJqw}Px>C@gg$u}>UAI6AQyt04sifX8;@`p2Mo6WuXRdGixk&a)6%`U{M4#hrz>?`dILw`0eU7l8TqsP^#~z8*+P1R1H@Fw_=H0`XWRm{6)OOFAG`qgcO-@%X&-s$B3(6<A~q^U(r>pJ*!1e#s)61kLnlPiy(<CO%+g?fShtFjytmP&UW$&F9b7>4t1xf<^J|fAmotGSlD-xcEovmQ-PUwXJ=ju;tJ2BJ5^a2;ojCt|^|B$hffpTlm@ZsCdgjoS&Cz-AV<n*&x{ObQT9BYtrPk#aLV?5kd`B;vh|bVwVFPq<G6Dh2&+HM=UOgxOch#MfYvO$1ZqVB%~9Dqp_F|N8VZJ_7w|9SY2sVk@(Zb6Zs&fu-RGCZ_AlI4#;v4;@%<<nHGdWrJqJ9<uSAXqE;Zo4$@0_6?BT~K0tgOx)Yh{qQCp=ErBgXE1%D~dp;-@TCuv>b`_3IJ7t%!fk?usF(Cn(-NkVs^M6^*+D9w$R~B{kQF%Hsg|*~82FkOR-g6dh#>IPGMD|*+H<oC^6ndbnC>j7Z#A`1($&{$UuBFZhboAL9?L@LqE>I)%QAoEW3>l$%=^ILvr8<fH+{VNwY`pauWC9u)kk$2xe*n~-K*;nRIxaug!?qC9(_ebM4Z0bL>O0GD!?n{D9b|tP6~*w7{Zh6Ag7kPf&L1|G(K$p*L;3ky%~K>ZedYtcWh_pX1_asr$hcpaff+PZX^duGafGLwq(BFD(!s)sVuRL8#E4MIwn<>u0n=2efz(;M9dshOOT-mKRLTp~BtOnvg|YYqkdg_Q<f?mdw6@M1gn@4=e#)h`q*?(sZ!$Wn2TT(F<j1fJ;kW3=`!Wp>jcNg?b#jXBTb+!e$843)I*LX|b9<21%EwDI-~#3b>Rovi2)l+yy-sh8GbrectM6%jI%aQ>fhFwg=jQcOP^zErF3aU8M)Ym*bGM)#bSu4pof`?szd%la)gImgw*WJNgoE2H3J&d=YmEFA1ZLtKRPe-sjyA)@>G7uut6)G&ZTMg?sO1Ih5l$zDFTV7_5jqa{OWl{!OsPmj0ep?T1hSf#Db+wNSSI#i@1Recu5R#*KdvSb;01cYF6q(Z%q`m(7w+o>6U^kgr;QuWZi)J!7K9#40*PX^=svab@}QAJsX()c=7DCW@OtHKRKfgzPf;_kr;JPK22d*!%ma9skYfLY(eS3;pUpml?^O;Ah!kwHSCpWsOJ2H$m%WS_;Txzs0Fa)xd8nKbyLg~g7YMciOmESZ3&az8Iya63uds?35W;mS3l4~nSCpq8KJNFjBWHfClLE~EB4{Q$FnSW|dB$LA<9{*Xn#f3NlH9c@molvGw8lr6$C~L-m?#!w(1_XvRGHj2!?&lpiUigPhrOcG3#Tw%VIiI6al)MG3K3<EkPc9rPui@4fpC66)fJFR<V_iL%l0vgH}yPVlUBf{6-{iQaZb&{Vb$<p%<1;X$`T{&?fY<6KRsTl^WBcUd%DJonl}Sobou6Del})OEwZRflATz>Cm=Zm_jqfyu1nZ^wC#FE*{qb*sf9*&hBc%V)V>V_NJ;Dj-l)Kr1R$}@!8kyyqbM8VWx^JFN0AsHl0rbg^yHCDF6?5Kd1rP3R;p)_T3TH&fM?~yfa~9#*tfc_A4Ouffm6g0Xe&P5tF#8_wasqpFk|5(YeZ@g=y`r5PrjxPuKu&-LdnxkVaP*7BRLU!zDfYY_V|@^suDkb9+Itevh^59_IwSIPVO~K??L^<7d_=PbJ-)=)+Q;W2d_xkv6htB9X%F3Xh3bGo2i*l8VCb!<6QYa@o8nG_L=cs{;bT`qat;DC;Q<GLB*nA!WZ9($Jt7J;H^eTjYf={D*NH{74WGCg5KtjS*J_gZi+m*Nzo!SiP!Qho<leoFQd~G3D;su+u89A112K&Zo#Qb3+m$BAK^H1J`cPZF)0R}>}4(#vc%-DB=YQ1l;kKRI>>vmDMrWI+aEmw93u+^rixnKzKxJAMi{B4<=9hA+}q&O3L4f(VR!#W$rVjmBL9_7c^5&v1P|kGDlj;cgh>)i+c2$>H1r2X9t`>&FaMVJVXp5LZftW%<{@h?d_}zmL)wE6`7b>(cWU&pEv(xg;ruz122vdvTX^1!tikyUt2I7dN7%7aA}m2>+4wuu{spB+q8$^!gWxtgII|L(8V-J>9#aDn#(FY#$f4c1Na7MJ6PHUiBS?*^cjOSWtSdADH6b-EgY}E#Weu7R2Q+YRfbmCKjTck*wnD{(TngYeZYpuW#!B|u4Dj`-ob}%cHD2<WFEb{;Y|3rA4zeWciYA#|GhQB0Fi3+rV^T<+bpU*l^6?adEOHiAaj1jVYE40NaQTu);TlZQ!_Nq>mYUR1y1pduen<=tAF?I7w{awml!s<Mb}qX4M*dOWgkJ!RhvFN;A}pg^R%yIm09sNdHk;zm?c+6KjnQC=%m@_iOez-3$gb}06bhA(uBH~w7E6Qc(1;F}T5#PxC`YU_K4ol9&pP@sr>U3qn=+GKcv-N&>=vFym29@$E|YzSPhE0){1wf}OUNTklc!gO&_~0qZpn9AvjeBA9sLdeIRynD<W<h1FKWj)8=DKUlqOD{R)U&%e$b=d>f*Qfw=N4&ySl?>F1JQzVcBK{?e%LYPVcJ{3`n~RH9%+Ijl<KJUb_EScOmo4hQ~+8LMTNig^;zQ3Y}Hs&T--$fih3Yyd}6#K0PLsiv6RSyd&@Vw(gk;F?<$j!F<(YZEA4DdFHsz4<`cOi?yg}s-jp@I~9pdNqkr`%VoU)AU;3;4A3`A-~^xWYiv;E>Qmbs<F4%YoYb-!4R~t6iNh|uNk9fM&E1o_J>`tB8hN^ruCN4HlMH>cF)_|f?D>lVqu>nO7Wi^8nWh2Ghg?#j`Tdt6xpk6!S>hBwMU*d4B8}zO{PZLo6ubn$lhaRVDDaJ-qLvW0n46+8es9p+ctd&H6iNOs9@}A+ocguI<)y6mQ?hc$agF)C9qL!NfJ^a%kgOh0J7peCxd>@`2koAf^zF=AB3o9O+Q9FEBw<1FLu5rr%-AhDx;O%A>QxOkmx-D*z<L~+{P1#cORw|#_qH@yLD~f-jG2!^`8VR$>%6xdjP@Zne@^mJaQm#*STl$=xVFy<7F$N6DUlyHN;r&La}Wp#>qxCjwD_dL2wR^T73ajyEs}RasEhrLEIr5}%&>RKL{E&<j+6Tv{XK#WQCTdd>=U+KFXB(<GmZWJLukHnaJ1<E42r({Cr$Fmam;tJ&`kiI1^lTt#8e8B>@_)TV3M^5^04jkq~43y_+JC7d3+#H_XwDQKm#t`CVCR!(`n6J;}f0*D(w5Pu-47VcO+cm6An_6BjQh)X;1;rjs?9$IwZtB7U222P&KBBA;T(z1PNSPwJ~=&7&gN38a+<5Q@lYig_iiJ_?5lI9d=>!PELPfvc3}pPJgyHcaK5CeABkYdE+_3xyv;K{bA|snasP@v}opy#1~wB^shm4K$F13m4_xKaEwZS9FA{D?*?yRg3LoEK%i(RM@F}2Cn3N}fc>lo*8G|SE4SB+{BhrKdIyC}U<ckzm*a_sdwjA!ji0RyF*-_^M_N37U_;PW-VuEe$HZ>=ZKP8uGNccfSG;qC&oU-_AkOeTc1J2}0us$o$w=skTbLFE2U}8)0ml9bWk_u9e~5X_e$AgSvZ)$dnDPTKEWS**F4}cWA$V8BSNSxcqmg15Z0AAN)51c;z0}N*LzXUVpHn~XKnxC>dT`O3OzAsoXg<dNhJU3%a4_N^wTCsO%^C!xEBSv?_`_nPIm}KF155%<R#IfjX4|QD7m^_Z0M`}LHay6|bWA6ybwxaGehCk0!0<y4$J&~!E`n1P6b7{J1`NMsjDvV?S;_H=cAi?w%`q{v_r+{%yjcLz98gYJ9?Q71=ktEi_s6%+3)=PP>HXqSWNW=NOGj_><Day}0Kr2}=wR41EAoVLoIEb#OVLj|U5<7jtdrLqM&eWunO_h5?^iz90$bkOVwW4j5Cp3hK&(0YAKq9tefBb|*jj+|CJyv&4{ec&#iolhnhGEJpwRyDaD<}ea{wD5sD?H~vU*NPvB2|_FFPpGc4jC^czS#UG9S(ZXION#4_qHzM$(g>A7LeWuw8F_h?(}Jd7Ep{;@fB18-q;3@kD*+yNoJr-kOUv@2w{Z0U6l6cxyFxV@3h&P2aNprAFAJhjSJ6{_}fXswI}NX{=i;axaq4aA|0jaXQsdP&xp~f|40lxU0`v7b2u+y^0U)e87iJ!EBa=wF9~vPwh~}!wpD6W@!+hLf6P9_#We_VM2hr7M<u$Sp)IpzDcBvkccWHx$YQLoHrE~lN}_Qa`B7|sg;V>lLZpgE&B|5cX`g(3KnNBvb$O~;)(KH#(KX!k7A#EE$!iBxl8rhgUUdGFUzR3TnA~u*+O19%JlD?GT33iRFR3NS*P(VPezC*ZM%T!IotU18uz7RCa>!99k9=h)7(w$_@(znC%B+sQ%M1ES2WF(@Hffm=2&bIIHxl?T*bAhl=DfN=gf1E!hjrgL;;GqJG+z_rfzY37MQKKHM(n7r3Qqfh3n$L05PwY+Iq?jJaUE)d*OfYIa-rrGjF|=;2z>bv7)kr{w`)<`evHReE!)x2C%K4+%R=RfL#)^ttrEvKg)$^5Hmzm>Uqj{-&C)L1{;}~wiJ_Q6?5T~YOiNCmA?5@)H#xw^AZ!$pbA{Lpe{>0qst!mF;5@-2?C!`&fPCD!(2xU9gZLCB=re$R63(+acIgeX;Guj)D3v4tM2#!HoyuV$RE?=xURx$O)Up!Sg$$Q9>Mg5rxiU&vJS;{LJi@<I<`J?@I1{)7#d>Q9lEtb$>q`Tau(m)1Q7of{T5<++U*Su^zED-fH1~$psNIkTw~7uwxx&WKruevs4EvxwB_M(EsnB5rkCTFn>!Y>@Zm_4PgWPYn2;?1E^BL1fik^FVgp3-G`ef;<RW=`daXH><Uu86;$*)jW8(Hz(@|-X(|NR&Y(Lul8-|<kzI1t2RIXKLyfU8jCdBQMM0r6hdr7OBn=H$CaE>TiOSA0sCVY5=b4yD{#5Ksxn1Ke(w_Av&y%tO)S81Vt>6P<JUn5}6^9_vtvtYf((6R~JTv#-WKV0BRR5}ARt0z$3j={O;fNj1=I|->L|NRC7H&j4ownN$|6WpV{nYzEJ_1O&SjP?9-fDk~YoKEfre&>ycphe3qjA+bEebk>}T#4^4XbH}LziZm9U=RI%8RtHfGM<!Hjxcwwhb~mz8OVQX0T?+zU(crVDEg|FBsMrKhx)9Otl?@Doy_SmjPR-VwYS13Ywbb_tIk8%W*jK!Hth~3Rwr%^GB*t$eq1>#p{6~&*ps>LV4n&A=?a<x-^iw!8%|AcIju{R>prKjsf^9S{`7C=J-E$)Yg!#({fo<h>ikz~@~{klCr}d4K2K0f>1w1&kl-TYvJ7+|{n(18>Ai-8bPx()1C*_WT)~f5y)E7kQuI{4A90tFTxF=saN8$$xc?byefH$Lx7T+Ou=|GA&+Qo5N9R>g0R*}618bokQnO=w!FSbx%<a&bse(0^JeXaBFri-&kgT#z`M2h=mF>ucrX>K%C_sd?3)a1%ILMROLQlcED)8CFUYZxd`7tUVse}!yJ`L@;S`xx_fuL0wb=OT@r}t0w%ZW>Yxnn>|?CYuQbr49EH%~Y87^>l3_m?9I`o_L&*5JEURYCvZo@ECWC~2|FZ=>H3OC09c(Y7}m2;*Y^OB=M%CG7*y0!-FfS9(0_N9wj!Cv9ALjIx6RLCGe`HD5h<iI?xJQ{d0FR6$07_6`X9u+<fnp@K+6Zg-<mb1-ZJb^P+_V?aM`!W`TWCXqGoVb5V>+I1q=l}l@_f>icuE3zLb_rz|?_`A?>3cps;`0j~B0By;2@S^u&$)!c}VAfp(NQH+)11;HpY9w1eppcdghJjhYBt!lxj^^AC3#TvX(F#?bz-bv3=sozRm?V3Dp<(IHj9|Z^SZ`7ECuXF4DNIQk?Enh>i4|wZl1(nY;Z77PMN=DbB7;zm<uipiPaI$MvOwr3guzUEiVl#-Au4QhWV0z8JS$plIQ-&5?SWg*b}JJ$&y>XWc*9v7oJs*DD9D6#sn7zgE9!yLn^^@O7>2|&;Q>&nxM_g~My+#oR9{*Eeffcf=tbCW1&fPAou?qa-KpS=F5XYTFj-^)H_)?}fVN82Lu4WS&aZ;RTJ_cXWloExG^{-NBi!!+H%&<Azq%=4+$}@9{~LTibwqJ-Okc?uV$x9ghv*A8>lbdbUXpN7He4gYyhX<F7pFp>Ow}{q2JF5#VHr_~Al%w01EY_Ec`3xkU9h*?!>IBf5wvcGT-3owlw67S)ep8tnSF@He5FTaf=#hEWjT9Un@Jx>t06KwCV;u!NIhW6f!qkknqbv5+|<98OIKfV$M}U`awRdN%fDCvQbHSKhODFD<Y@-m;%&Ey&O49_hd`aB#0b~36DJZhc*G)y#Xh6WfEJ2U`T0#m<D{{)cW1lDwFb&GXnV*^AyXJ=k0QdOKkQbG`T3Az3RKa5U{6|Ff$&gHqPomesPA?n{CF`2jH}@XFdbW_Rf<2VE5n4>F@C73Y9f{i85M<8LG`*4+~MaIeWG8eiD4g=BT1kT%~7ZGDEhXp?<lQf-eE$(V`kYZ0Wj3NBE6MIJL~|cyoGLrj6zriOJrg^8R<85BYjFHi+e~hpo;e}@J~^}%HGk&-upC?g=Cq`t%>mP2dzN767Ezsah@03j;9BKBh+DMeW9DYo(}nxVHD3t`~$!@^WbPW&=3@fvO7{554~^6Z!ZYlAXe1l;bOQjPaN}C76=y^JAu=o2Aiy2_S>4_o9Va(K*SWfwbUVtBRC8x73UH`h0I=!Z0K!gX~Hz#`98V-UT+*;Z!Oki{^j)pp<9F+-!H9qBLNYz>bf?($ARx_0_h>KV_w(cl@$?DTzm;s4&luc7Zy{Ei1yWCd4*MDJ&U3Tyd8%i5cq4XwlQ?8x7>5aw<x{bNm>;la4)O#%*Z%2xYr+7A(yo|u^e6T&Vbx|MZeFBcP4fY30K)=HI5xhSWk%@L#XuK47}mm0>v4EMM9=ZKoPGOItqY<LN^i6KzI-wxsM|A^bYamrZXAv0c^^c4Hk%-1z{ikv4ZAEnaUWI&ACdO71;7<MM%xeqb>?zM;0|Js#J~8nxyx+svV{2y-_TKN7t5MqG2~dnZkOY!?MDNwtuu&)#l)FuZirq@--WHB+^=i?3!2v$6SnGV3hwAoIAISgbhX|A03#FJ#<kT69$6ux4l5|n$m4C(@AOw<04R22p;?yefa{leU6N+KG`~i@LF+JxU}M5_n-q~XuQ0Q?M5uWon5oOv8oU#-b`Zfpj9aeyJssMm|rym0ZW}{y4>2-CDbafTAUJC5QKy&RfbObj{t9mY(K{g6_X0qErz+$6?R5O7r>kS9a2@2^IoL!jY+P%zWwBOzWV7+1NJ1iAcc}{QgQi3nfy432#?4tMrMO3-SfJ@zyro|oCTB_yP>^!y<*}D)*O9}wXa0S)$_@LJy8Qq3|5yAJgoQ?>LO_C(l|8RR)0UsV2B^>yEjxeGAFW2X7NP*PTp>xYxtn-EMd<2nf^P>0TMlfDNfi;d`WT|V(ZQ-^jlv*u{ss<dl04{u-K89gGl7v)Z{i}e2UO-=y%J^=|+2-caDO%y1r!fgD}UW4C^{qV-5M>7u}0zBLIZP%3E1RI@J>F#dD&Z>W5!R9GUBL3(xXsfz(Ij*vS3Y(=>eTxlnMwR1bEsP$F+BV+MsrB1E)6Io3}Zk<!XC6fd?!0H^bLT#|`MhP@aRd}7;C$IXFBhT29%7R2}SaR5X2HF)lWID#YD_loQLfbL}OiSL8LWY9TO0wJszb_vv1N1>T$f+>KlXq-x)R1~1z%<nY+sU;lKOZC@jkz7bDI>lji6t8&~WEEF-B9qh($M%c)?+QrP<7@BBp*)Bx+e0!Bs4FBzOP*`CQ#R)-<-;;h6BRMCr8}_mcWRHNE6#8r_GK*2E)!^31#S^MV1i7icWP5ldv~R1lQ(cYrr$@%w8p<3V|GmbSlhvJfo3gCK7IhqtwrjUHuPrf0mP1m8XaJ1DMv(PVDA$>?H5;XLd!j{2gpaBJl!81fC9Xj=ZDHGH$jMyh<N7$vd%Fu3pT3?4=rp==YiY`sZOUMrN}`>l+J}wwi6^UXaPh;w;|{lq1lB*h*8^!2p*ubxxa~^P_iM-Iwt=9<3E^d#-J5KkJa|J1~W_#4tY&JMSy8jM%m%q;pDWgt*5TQHCBb1c0H9v#KVYz^YzqG<YOh$9Dd3<ZkzHwfP|n3J`sZ+if-ss1Z7?kCRg>hMDAF$a;9O5CDenE^6v*SmEvS+)D9n;SE*Xfyp#V&*b=D;kxfIIvf#~LT_VM5j<zg;mkwP*NQHM6`he^?Ge}{FU;}4hiZEu8IUULw+$2>pvTX=@NsW4SCM5Vp1rWfCOkr&)eHD;fE$m~GszSdJ?5Ah_pEpQ->eb0zISvMnW`}sEMPgE3Mccr}iYCvGklYZ?!PA<?9gk*8Am@NPn(=?}1^WRn4AnrxP;sfj<F=_E1H~RP%MiqP%-KQNnxXEI1#KsX0wk6vEZs**=gyCd#*eA?CYtiVO==i<UGfT(5O2z-jW22VR>Pw{b%-Vjmd=a5V!~nCn4BKzCGVZ`(mVVzy-5wTCgv2v#hl}zZn=N7OyMPG$u&*XNb@hZh=<-&7`gEi+cM0|4M)&%rcim<%8B&J5??7lRG1R6tJX~Rx+EHm3?fCC_%#C=&@9+!ZLUv*(&QW+M^cA5p6YwroE$du1ppD|zz!7tlM7d};a?<$R%NR*5GTBhs|55|*a8Tn(LT|rIIUhFI8oYF8Tm{ROPa+fMVhtA@GMqW`&q{#EBwwm1!7!cp2@GHM7V5iVVlnEN2K{Op{6Ho;BGwFu+$h+x^K(T?P8zju_n^8@BK4rD&IkuZhh8Fkv*b}OQmzrvo&oIlW>M?&#hOIsu@d|-^?-L2{)2SOb0_{ys}DFLjjPuBS^LW0iC^n(Q6F{8Yco#(8$YYTeHb^R&n0tCIZZr-g~Ow=rNUAHtqeKY)Udpb<|d=I8+OmA+w(Z+ZKT>Pr_^y*0NNH=Sne9CIz4u`0Z2lzxOy-%kNy$F4L)WEFcmMU#Xw|#$rTw8CNGT0*PzqY6ILxB{?(8w}&=~y>Oo^DLyTUW7e?oheGJK$PR89WzmdizD1J1O8p0XP}fnx$fQm*0zR(N%=I%*?Fe%<!Uj})dhcdS8p{X}eIa(R)q2^1=%4c0<L`ZYQRkBTVk^j{-yWQ;8O;MAGDZdC>6fT@jhQe-R>3vrSrV(A^k;IE6>FnVX#xi*JxVD~d34B^y8pddgWwTt-+1|8?OF!Hbp^}kEx+n*Q0NXgwoPt}aPLfo&uJ(z!<z!56EK*OpTLt4u7vN4IYN%@*d)*0^8z>U(Gsa$s2jT|VlqTx#o*B+=2cnLMLX}f{=IPOYu%<Rx*`S-^dM}-oNVIL*!~D8Tw0)Sjmovap~~N3AiZS}nTO(AYK6s2`uDW|>J=->ItPjZipris09}v=ou(`WP)+CdKpJFYv)9iKB(<gIfV|~~0}dfyNFK9nIf*_Ai9J$ZNXAI|=7Z$i+|74Q%-WJh|ADd=-V@Ew+7ScvSV?Gh)vt^dEQw_8&{vW5FYo#Id*%U96RQXyuvk6YgeN7F2}zNe|LCmT1c=m3Y439x^qYphglF6&4x0W<(M%Bf3{EH9BGS*qin%(XPM*B|Y{?KL;aQfkoBosK)6GV33Nj%nx|D`1C&Z6wB@tR;?G(zi*JU%qbZ>u2;LL>7zbPO)#!;|?1B@fr9f|04**n<=VjQ~Z&q~z0^8$<y3Ri8*q8_N#o<`J03a%CzCMtsr;fS5%zZ;}q2r+WZ<tx^6bX?wkE@h<Gby-*Y7Du))W`Y4RLY|fKGo(V_0+WdnEFc~n2V0D!7v}c=oV#$PmD+rJe9AvsQR#%(<bMDuISTHyj&sHTPwyb3^D371tSMbq9ml_6Fc|?+-VPr%X9fq)nF;Vaq6xtu6iA_I#624}TDkHWxmW<!qgK3S;*5((dCi3+{YKWY>zHGC?ic)jJ%OlxMrY?ph%Qva`Vs)97rg-N<xe{$3%!UeB>@FiRmsfQ`X&yo-2PG*vs;TeQqTZZw~Go1U#kRR1R}JA@F5D)p$1k%mN_g1&fi~@<*wdN;GvO5dxc3;5$8{l*%)flNQir92Nk?wsSh0SkeHcjohCA42qMKlBtHx~$N`urIUISmOjr4t5f5)^y~B31E}Hnv^OAlis11~ngqKOYWutf;m&K&`*|kRIMm?I?^y6C23}V4Mevttow*|p>b5ict<W(CBgVLl>R*HlYaNlJDT(dIiKl?^=U^`YDY~mP(QlNBmKOrj|Eo!7@k?{|&{>}D<07AOC)D`ATvuC7&7((z@oDC5J`&g0#+JbPGM}`d?25!OKYh;A3+9Nvt_!lHFrrQ;1hR_QDSzu9IT!&@Lfh?HGk_2dyGAjC8W*!WT60~8k!H%d0bM}Gj8KAKNWmW8Z27Z1GK!hzz!v~Iyx=@lDujy;*MIISUO!f@5;xG*Zk?2UZ{t>q^y)B~bbpg2Ff`y-nPMMMR-=(PmjXbLIVGaI`V7kHOZp-joVh|)d*DjcMelXe@1sXPL4r2C=6$=@d`M7bA#Ieszm+F#oX?S@mbLR8{4H_?Xy8JD}*VBAii9HAPo#US5VGQg+AVqjO6Vn`c2MYI0C_6c3LF<{Y?Qm2@&%{9SOD_BzCx-;B<5at7vMx6sNLoy)Re7u)>!Rr<<9cu3;;N$HDKk;6O#_wObFgo%3<lm603L`Q8fe7&X>PEurz33WE)aqRZP49n(4-UhtltZv_wg^-xC-B7C$OhSBfJDPOFPl6n0D`L?al{;^{L*YB3(8`0)C5taO&fGR<-a|u;3q5K{#hSA|au|gkh8{7<ZHx{UO7(7w()gyOWOI#TW9PbV*S?(fY-PXZJdd19=iAiAJ)6V9jV+vG8P24Ts5(jwK7#x?4@_K}T)*$jTbQrp4y8Y{JltfN0^lI^a6ZmR&2iAnZR(#WXM0SRi(eR8-c$2(llr7vY)U<;9PvQ)C4iE>^U*kko2VB-ijut^Pz94kIgO(gC7F<Xz;6bA$sr8!v{KsY@PMFJs&KW)U^A8i~RoVKZK%*ZWV0%rJ||MTs6LPA7dk)lBy?xlfLpW=d<D@{H57Vs<&<HyF}^k$qsNE_c%WbSkJ(HYb?#6-4@W{5|;x9V)+PnZIK7USIH(vl=MD#>^QgWzY_&!xlZy;^q<78$H7Pjd)zSx+4yY#A-pC*ntbi3E3hT12f<9+Xx04wYnxrF<Gx=$ux~gZKb3Jrj+HOB>>wCeTCz6-YX1$Bo_9t>Kz{7D>9aZXY->yzSb20zMW#gWC!d5mv=Q<scfMmMw*UCxy7tKcHmzpoDN4e9Xg?5of{Um5<}mIaHiP5Zn@r97gYI5_6?_vaxSo1j|SDCT~zQ*IP>Q0fpgAM5Vo|MD|?DV@0{KpiIo6kN9pxnt)xIuzKP7|iG(I7;-9OJv>};HyVcS_XD5g<agatb5KvaVo^eUh$oPY&hOul~Vw;4<Gu~L;#Yr9#1{OmOMjUK?j<(^T!F5-NwqoaySoc{yG?^9X*ML(Zid9<`#jB!tu!?>tuEsVLH;!|W&5wmWCW3?<a*4R!Y7^)ydb2rPlr6n{ON>XO*=T;Me4Y+B(OZz7EK99mxGI|eAd>Z;Shu{W>dTQjpa42}LgPXdw6sgfW?rz5mb&;00n2h<l*Z$g2?5lG_h+;AtrO3uS+><51}z>Zo`VO8=Fg)Q9PyVVNFSB3%s{{+5s_<WZcJ(>QnV0^C&3}pT3cgz2-nzCND?Vtsv%s|v*u=2vBbeMedCB2+V1iprcOT9bvdX0g;LdxOr+T_Nojt$LR_LfA}}U%ELlObh39!Q-QYoRY6Yw|*`62PJe6nlN9kP)7{B47JVYJ4;H0B3_tkJ@_e^LFz6|=sX|+&8OZfz}inV!ctEI*sAsWWt5AODl4PF;z?PO=Q_}gPbb(E(=FFuQe<vj0fa3(TD_lQA?N|aXR#80enbwb8%H?;Xp{A8pP`ZL`A0CgN=&c-N69RpyBm~#Abve3Mi>1J+JvmZzrTDv0*A2hqFU{?|>Aw#%gKYWa}XuC8~2-zKgvj!J#oqn3J-#eioV@k(#%6&i7%>7Ut-fPB{k+E0Ca7ZB=%)6NBN*|+zdyt+HhZ`sUX1qv%2NDb5k$=XhtIDYft>O81F_}FKEF}u%q>i||u0-l#jLQZ>ZBEZQ3z*3wsF_&UqSy`rdD3HwK~KYRrFns0RulxxZe>V$C62-c1Rq2u;q0izbWgDfqErLXNDx82P#A>U7r2u(JbAD_0Csx&Hiv@F#{~Yo1r@tPB|!zFc4mL7>IOxEG4+B+h;IWSi|_y2>jqDu#1oh_YzPshP(vO8wxzR$N%TwW;-4cT`HhX1&WkN|fAMfB_CBM%6o6a@d&zlh!bVGWY-9PF?R4{8^=!83tf9)nP^7%POyD<$SKZ+oUg*GRYLMWh`s=-M#D(Bgz4=;dfVJHn^-o(MdZnv*mzY;86GFrQx$u!VIRKg==u9`k0#=LXyL$XrU2o+oFd;I_4xzAEaIa9%@pG{NNKOKkb*<)h(llTF99AZted#2zPLH_@ux1d7Aq^SkpWN;>#=wX?F=i2#wmAL!%@wLX;8Xh={AIHliBsRO8EC%n75i)KNl64Z<aVPqlo_BAcda484|JkDgotQ@`@~Psma8o+8+;I;2*+ZAgpw8#mYi5%>S+>I8(Bm)Gg-v2zy!-v!+=m?w_^g^*Gu%BObH-3zjC>x?oG+|S-?IWT@yOm3afxFv^FzsclFE$a1e$e7}!NEdz>|EIiCA8!o6g)j^>pxT|}7&IeoAFgZFq{rz-}!-2q(OHrSEN6)G{05j(q7*7yBy8oA1!G$4wTLDNFmdVKihFCZ#0PNp7I#k=Gw2o4;*^+uIeWFxx*eLwF=6!9I>uHKQWjood<+6}`zP$PB?7zP}1k7XppZMSUIOso{sguNz-?C))`y2r+naOGTOV=gwZo}qt&Zv#yj0~lG;-D#s-C@6G=M<9D1_ggL3%*B(9J;rvmr=x=tz^<o54Zj*AS2nI1@Waka*-fiE;)SYw7eR2_4>eMEZWuh}a6Afx+rhOkgI@>D^9YHNXZsy{*&}Eo>h@#HwE=Ytrcw|`a)NJKg6P=bi2Haq@ioxHx_A>H<Pg`^5}I8SO^vF7mHPQgnx}fQ@9NFOZ3N2I4ac!xO(3IiPgAR0rOF~0bn~;!`;>vvsj_jIMAVVwypLUAT;v3W0gU{l6c!L=s=iR&i2|}n&S<CF_wsQp&!OBbEob3km1sG1Oxnf-N$wyRI}&nT@iypWBU6D`>PK@%Lj}TI%vzn}x!h3aGFaA7vT23h%M{KM@)?hL)KV3gF~r$lE1q7oH?W(OG?PTDA2DunA-AIlf^J8Dv`{winv|{a2%wPu`b_P3XS=C}Ys-I1jCDtpHAa%<+rps0&3SwZHcYZ5L@ZVg6Dgv~8b%K!epe>E{eGIb8Rh_*h!7ex-OJH(S>hpN7yiIvb|?<bS{^r+#7~n4t$r^?V99%N%Ft_M80NyXsr=_TUSbSLEEdGqGl*PqYbJi@^S+xa!<CGwT|B%EhKykpfPr>Qh%UJ~)>N-BEkSPdNF+AyYNv$gXQouHRm2=!6uCHh%a{a0PV82?Crzowq^?|dTZDuUW?AA%HW!vcYA|bvVnfQ5)p!ERfHp_5p`81WUZs2Y_Ey}n*iaY*s@K)G*|aH$+~A96pKqZ-vV-INwcA5qRM+(7rx~kqV|BV!VKxKkUp+nOZscuxFay>LeNOQQE&TZh%htt72W>+5Hx3)P1>?seIwIMH{Wzk6>eUA(;zXL_8Z;xp5)t#NL0uSo_`(0)e&TdE@{2wb+<az<ZMh(dY6m`=Z`}1N?Qo458w^ldP>_|+=BBU7*4>iNk6JmK0wLm-pE)}>YG)6L4LbRtFGoKh-Uvq`qe*Z~@FW--$qsh!7wCu6-&8+L<5z-Q5e9HgMcyb5AR%~j<Un=AVs&_X--u)+`TK3i3|=?fLCMkVqm61_=>3ukPKAzD6GHfLtOX|48<hr;kUPGy6q+z3`v*ot{XTR~UkeChgJegUSF%&Q*5FkCO2gv2xBMtSi{xO1c=q584|?2(4Css&MWkac-BwQK#}hKT91QQ1N@MBCvOR(K@e{~X7jbizwJ9LT8nhh&N4$+k?Vj3fRKTOiK(ctt53M~dOwwI-qwo=`?sYrgY#80+`N6SBW^Khku{oi~u42r4wa@b@@0bRu$3E0mPfLiYhnP&g`}~~e!_`oCt8RQ78w5-kQ%@C1gBXoT&dYt_Rj%?PmG>G4jl>Lho6xxRd0DbM8_0xc>}wlmeo}!5$Q}+bePi)Mosn}RQCFl5IRt`)tBK_Y@H0(%&sGth@qF-gu+qs7rZ`$R>h}99HO|F>y9ojCe-cP;NkR+Y_9z-$8^cb#zm~lMVzm*}`DSs822>>*ZIE_g3S$VYNw2->NNOW0a7!CABZVBcvxo>3;X}zUdSEyApqZd=Ru+R~cT$W?3Uc#K^|Y|J(E4LJNeM0sYbm!4PLaZYgHHv#27r2Zp?qcuh!}p3^tDZOKDCn-vIZES(d<hp>+GL4+g6TN{JDQc`|jTWftq4i6#j>zLm7sihYaUY7p{T)q}m;3%J4P;k(_2dY~A%v6y{%Ps=mnXa90At<Np*B#noHJydkV4F`;&3w83c2d$y8NKL`PG(ez_A;z9#1)(E|amQ*C@bof13gUS7ZGxk+2$bduXguKR{wHHG5@23Xa)t**#C%O_TB>4metzOR23L9uKnL;Z=7NMQM%UOhC8sM*M9Xo1-9XPNtzi5p3w*iG~B^I^5I0n?k!ma8!nfE}Jw#%~;*8~eA2v{6ndj}mqd4OgPK-PeC;mUd1tygg<%i=?19p&Z>A#Vn7^20g9Vh(-X2RZ?)iSD8d1?K<%&t1btiVyiBvq+*vp!BlC5GeG@P$H}Y`;7WaP3Ge2J+_wZ8Y)GhrK*)tC5Y_~MrTLG*$l^UAULugFbeopkxU2mYqTQIH5;%R!SWc*nl(5uVdW0f9AHBk^dihR2nQX3wzu6N90fK~ODl3XQKXcL{U|$9kwz2popC+_+W;uy*opphrFx-wT2qy?=n}K5Z(FSp7`(*~KDur5<f4nckzIqR+v{R(S8&oF9wALF_paQ=IgQ!s@TeSEJ|T7@rm+R%4hI+mn^R_(ZyKIPNHUIG4om^oyBt9M8ckDR^!?yIWDe1_@#Q0qN{+RGH=*w;53iQd^eex=JT1vs{#@_%8P1dksvZ`*dE(!q(d63A*M*G`qXGM~{xhUByu?Nmseo=xP07XRAA~GB=VL<ujy~X9AbG8OG<3GAb(Zdzw7#K4xqr=M^In3oLH@dqm$Z<@c6>dgoabZyWnB)=A0b#>D~ZrEYF_mtL&|MA=T^kxXRLJ+o)qFtuB(r-^G7|xu4lSblKMvigXQCeLqRWKpaPZjAu?z(V=2}_O8MH~hy>+^IBhDViU$?nqYabh5NqHYvq+}$f<O^r2?87Q6ee-jym<nep$fFPh{7U8WYa;3hG&EcPF(O;X@N)@w5(aieL^!bY@xs=gXfqs8vpn|3tBAnVciCR!q~cCo4O%Tpi+s$c5BW#2xnw|>(GNd!`IwikFU011fLdmXV-m%po61+xm_NJnEN&y08D@_h>OAN;wKYPWDIH7v;=-nW|I3TFU5{xrIl-MNt3*yYi~83#I9l~OCuRPgI(T?OY+kqw6`)q^<w-3i`=i%oux*6$IEhJ;jRQt#T0`kdn#9sVB+3==3PLvYb}gd{2!qtjXY3(;#_q_nPSBr4<k(<-!a-;o7{LvAQGmNT^r|Md4T60z=|-EWRoZ+9)5iwOJD+k89m;qA!>9^P^rcUxPV!UkP+iCm@qm*u@OyfGbz8ITHVIz$u-K8BoqvgnR<lz2o_NY6eTUhp&e`^7p9vG1+{c$Ak4~WbmJzBi<E`7gABUuO}h$GCIFD*vL>|UJwh%^th1AH!!)1?Epx%fdB`U*^5>R41rd+Fx04E&k}a)H2;{-pIUXrhhj4<Pn5wvg)UICtQ3GBtw^9>1$GDI~P=`33je4yVl*9ilL`^1ai}Dnbfna<VG9Z!wvQLNDapP*e4*xsHf`5Ucf&9yen6X<kC)c*()6TmGv~0B(vgVL7nWE^f7Pa<mZIV_KG;vTDT0|-85Gl^$=iccjMhPFtCgrM=|Mb6eJJ3-6dVGxe03DkM<Vp&J#6EH07%I$5Y%<oGXy%#9f=C(l92IJ6^hj|*B(+f=#<BDiqV6d^#iBSw;m1KmpRdSEujL_^(owI1G}7grj7D~9Aey>`p#eJqbDQPqz-9G}A-j<WGY}SP8;^ePvCmb~Ww;hL4r8Jil015!6k~N(>^Q2;LcR?RO{`w>S+9d3I2^%r`PN34%qynqu7!)*WQJMJD(Sjq#LTN<D$Q90g=q42c0$nGV4s;RMCE-Y_pB=pddUNdu#nPK2?QR&eAZSEW194$@KBr{a*cigN3gRZ3kBKm*%L0;K#0t{!9v4Nif}>ixUxs!oNCWqQKjg>+j)!LwX|MYlvmTsbS^st&}EVI3x3V`U?xKxOqKNsvKoAZSON@%%o`e5xS-9dI)Y7>{u?SX>Y3SK5Y!|UXyu`TaH?;ey{=aV7rcft+uRnfg^~c;nyTomkw$sW@9>Z?*v`h<qG>5I)C_67pHzKaWvWpMa6<$bFy|xHwWC_=FDAe#PLUizCW{iix!!b)<k86dAI_j9{3=n=+6h&00r4g{;U&X~YQv}k3`>|8pb4|eI_Rnqr761!t+V^ss0xZ|JoExwt+Nf&gAbEz&vgC{eGIlb;2W!{fUR}fe=q17a0Fhe7zA=3bU6|as!k%J&h?Ewp+uH&DliV+U5XVqu)1}W6;Au2C_p`^lMv}Pv=xLE+?2Gqh%&sCv9ci5;!+jx#Y#5UFDI$asFfZnJ&Z&3c>(0V)ILlY`LH3FW&IT8rxo&CG*)INK=(2L46!|=z2^ecpfAn)*T*QokNoPw*$e?Ky*}pCNHVh1%&Eoaz%mP1xm+5<evuA$n9oGI;43j1$xf0e*eNvw4>Ry-85;{<?fADTXXqdTO?6&aJTfp?Wq_7}kmOg}fES>ov1w+sjUK&M?wc^gxI!7Ih1$F!Nc&|hm<(#u_tK0YG&=byVblP&rsFb~B@AIR@F%v^27a#-Ms>*SOAXf?K8OV|KfPmj|1Y2e96vs4<9yg_A9!~UgQ)5C$~4*$RwROq_cK-Af|wCWjLCL8DP(DDh)2;^p?`7noJ!Z<Tm~=&_O#HIW=f_a555Y(vq+09kvQfxp0QYBt$7SPE!?u5TecHT>mupA<wLBnO`d2}+^f_jZqTEFx>MUCMhgto<~UJeT|%jRck1-F%ltHXic#oBeJ`P^FZmg^qoYC09#)<i9L$fi?`AJO_}F5Gf8!Q+9`tfz%442U17C3=QlH(uGbw45NWhSw>6>Z+5?~k*2%L3?tHDq((qflK9vt_ufe)Brn)m|9+vbkoa@<krjU3XRKE|@X$8uH)<s^2IidSmgG#vC)mizid_>};d5tbN9*$sr8V-lsEjTT**I`AKt$k`9RH1=Qx%m76;j4D5CIM;@~f4ue^oVq5Mh%3BYs{*DoQaZ8~<paLX&JWWc1phMPyPmsF<AU3%u*H&Wkx79yDnmGXoubR(A=`adZ^Zb2BsVJor;naNW&SW^zu{*jj?~?hU$d<8|Lv?W(S#lD19kL)2I9Q16fdTRslPrBNryv^CSq=7C-0iv6AdUU%Qeka^00=Xyb}_q@R3vZDL?*J0Ksl;^8=gP_W%RJxFTVkP$*PE;o9~l2|K|@V|PA_Q92T@&`@zpyF?tNiT4RD2oeS3)D~t9OF0|i51ylJ$3Wd|!4g4Hgx=@$wivR*5?QbSMi8aWn%i{in7wvhYftDrzVj_9x-41tTcGs(P=uXLO=EN#O818&6-IH_mO=zce*cgUV={nF|Bqm{NkM^cy3uI5*;z3MQXI^wyl8pz;@we?Q3Bd>&)_vQr>K;s^5wmShTa%^z6ztUH44s9tjT8y6k!|1i<LNGvf?Iq3;*pY!@R~J96lq5y}38GaVpA&lD@f%?EQ2;LF+S{LvUzx3}rIpY$-Hiot_k#GeKdhqVideY3<ON#Cq&2nGV|}kxcuajBt9W=-QpcN_ATMCFDR7LInoBufXZRUdto!48*uT*G|W!bPInzbC`b<o>SmoZhuANPoG>YX#A~QhRe)*9L9m37R3T<Hv@qR2;qc8p`A*iwD}V~U?99ndVvetsd^zC06K6arwis2?~?cAW5W^TG*O}R2Z(6fO2$QL^f!Pas%t4Y7Z11B7&tXPS`eYCoyPr7%7?<ob#<8oj4b64#Uq79wPc;ajGK0!`7~E70f3gbf*@{(CS*aAbr*jTZWP@B<v<K$UhfV!rARq#ptJX|P790*a7aBJ^41pnA+83;*&pv|BUV9Cc!Y%uczl`OOaOieA#9kNEqB*p1=G@2b(WhNfpx|#FTG5h2`x(z`!(wL`E>R!pH6=b&k6q_uSVriY*n?j54M(2qOkRo<Lx^fPD98udj6cwql1B%I6UANsg@CeUgs|{t~hWt1Zo17gVAb%Rs@S`;vNX}*rpBjhbz~UMoj|DH=5ME3KGr)XAc;pk3;s(_qI9*jMk&0X|}v-T{|rJ$??ZVfcM4n&h8h=nlV5EZ(DFL#K`3Pf9LhB!k<w0dZAr|J8*PGvA(yD%I^i)D-ptrXI;d3Tu1WNR9@vnaD7TY!nQLLr#)QyGW-KrVmO_mKx~j2(4x+`U0!R$+-dYjF>lTDF(>+yo=gT!fxtV6r;yUxk(RoK^~AvpBmo20%Vr$U7yW!`O)7>zd2O5H<iIYkSasO<&5rOTBZS-qIVN_2d#x*Ul)y6dTRBiv#djq92#c@igbs@`)^zs7k^j|_NgM`D%ys=x9tj~;;FSXk9~D*t5QI*H>cl|#>bKKsSy9?lQ;KKqy|1X<N{=>3_2P;_%p?>^zLD`f^f4F&8A?sCN_q;eHfs+$Vbun_3>oonXGPQuSmqsC`4gggH?QmwoAmjegRh8&`-?a;+`&HhA<&B+UVaUt2@W1_V=<ZTR+5lY#uVm3J$G2K>3Pj<cwv`u4#T%FWQ3ck;Eacv3Uy{S0VG}LSdr+bT7E%Y&6OVUBBCh?j^Hii#hf5rHrZX^g!r<`Q88tPw{JlJGG5ypUI*3|U**3<>7hXVhZ^>y<4?*r^&fC>yGYU*F*5YtI}o?#+#*mI_<8Mv20&2J*ufB?(ASxY*UGn+4Q=Zwkr*+W2hEc->8WS#n@e|>;bDiYVt<e7=~Qja>D7F~i;R(~k2?Z_aVV1DG!KVdJiKnhq6>9}ToFj!#qnj?pR-P-a&XE2XZ%FMSEIC9au)<pC__>_OkX)?J}R0d#;~bKb3lYCct=Kd0G8Vldgpd^1{T^Inbrh6n+DUSL=a(rp#>NarV@d?enVj`vquV^Vubs%$}5w3|5$<<<H(a)VJy>HF{w!gyEgF8nf>qk&@%p`<1&@0y$&f#NM5Xo*kQw-*ZMef!T%m(9U=&5yO3~3jg6@u5Z<XG9=qe^8UIIO3%MK7&e-w}ssVVMGU8$9$DXS@8LM(D1w3RDw~IGF9)cw?u>#c8AY21KBoz}fg!#?lMq)>;$N>Rq6LDSX>4O;CPCYFV*f5t&pMR>jCv`t8ZvPd0h%l2yZ4Sy+vyRB145XO^`Df0>lQ}FeV7?ek1#QcRU9}Y<mR7|y^6lJZ(BHOY@INs$@c(m9YQ=S^JNtWbsDN?cv`?Ec;o~Vi9lhE-Xe?t{^Heo0#Z=W&wb2$D_@A*|XuDUg^uIKR8}u_|Bh7Y}F&*Z->^=Vx3lVNb^^Cat7+V;T`aDC&2`P?C;D;RpFX|j&Rm*JfSS~LRdm%hd9=Zq~l8*{kZ%EafRd-A{E#LesJE+ee2e=3ld`qph-1lMt@*>A--=hglRx2Ggr>%bN&l|o;C7}gkq!;w{_)>d=#Q3u8Tu{hM`|H{&+MwPUm3jCUPiT=_Y)r!VZfrI@$-~IV@t}-2rZlIZ7B@7ZpXSx+B%_i}V9O6XNZ}bAC`@LWbMq4J(9uJk@4(2UCnRzKY3DMH>^l#uPz;8hif*C<M}nz^sRr!@U``w)K%j!^gG*a1dcyM9xD}a|TFT|p0bsX3Gp~OfT<Kb8TCJKJ9w_jzB?`;|VkDUIyNlT7LyZUm-haA2hMhZ~FpU1)1ww21;inB-?bX9)RSLeICUAVHwXvVUrZ&E;Q-$@UkfYBP#C{z@f>qDSk?C|%R+tg+gQTe94opCT+Y*JdMP+4)r>(L#poS>bHl4BVnvzCdRZ_G%%Z6=O*5774B%%-6*6iPKw66DqUShAFl#1Z*W>BQIT5@Xwb58Bw#0NgCrNy2cx-;~oD3@CLEPc3H<wst+$GLi=aV+9Dc!|2Amek7TZV!2Cs5sM1Bpy)mF4#~u1@scONc21T?3(3OS2JalhdGP_;I!HuE%rX&P{pH=jouxGU_yngso0*`VtIsw{@td^!`3ipKY+u~&xB|THa@NN1Mr4GbfjX|y3{NwK%x{rA3Sm2EFj8}W(}MinSKXr;(b*iI1n7b{5KM@7~I)T!%dKVE}kaFL1$@tEQ8QCe1<bacEKSQ=0SZ4*ms&fl96N%t`Uo`=D7)iw};>@lWPbM82j|JTvXl(T_9bKV(DyJ4NB`F<^gN!dHQUiBJ_M1Fj*t(meh2ftkz_BTORqu9L%%5<Kwwdet~WzK!I~BCLn_&&6SkYd-NcyhmODf4E-a<kU|oPB4f8e>eo&HRFEWUT_09(=>q`$sFwa>HEcoykXia9T6JN`$!y1l@l^|vbYhqhJIYBrI8Pju77+V;C-1Urvdsm+OdcYBBYuh-(hGCwv*63T<H3xFL)?8zk*jRR@(8<%)ny4A2Q4@N!k&*kCpi{W-F{newv1kOd<#3STOkYkz-`iv{C0Tm4~E$GTut+0UeH5%$psc<6T=)KpMO@AcVEb)-yL#Srv(592()B1D!*A-gDn?0Uy;)A%qK|Ar<qb_ENtZ~)F4UzW<V6USszD;VHk}?>n-|TArr86UXg<O*iz9_zMGr6nU%ppHIXRauEs*%ph8-W=q12AzA_&6pHLDBmOa%6aSU$)#=Z5)BJ}o#TJNBn&)%-skn&z_jXs;hkrnX3zjD>k4nna4G(qC^Nz8O9=m3jNk7<nye*j=?ari!l=Rre0-ruu{E5b6@JOD%LI;Qh@Hl88K5oY98<2}V7e^M*K@wvQ68d(@+@?KxqRuGRu3CbY|l^Z;_!%PZRM#(g78;6JW6&PN^qcm#dJL&YXlm{rwTfhkv(Rpw}-i>J#8HX@LHJn9Xl-K8kgA<nd0Z(WGfdHSnJaPw`5c*N?rU?E&pOOnJ(!(Qb&fP($pMhE7I#stHh#<DE?_mP(&^pd2nShz1$}Sh`jvT_j3q)q?yxR@WyBi9-@Vya5@?GK=HyvzBDs=KOEV0pn%LhXA&SV2%ID%R%tzW6bU0}klaSaZ|;xmEWSYC;nHq*_{bVNhHH={L40%dIDLg1~c29xim$P#C1hrM`eLuOdA5A=742YAg{@|!2<C#n{Xzvt`R{<_i|^6m~IhYj}!<5r!f=pt6uNy@<rpeH9F(C~vqVRUQHD`|u$yCt{&54RTvyqFCR{gyD)O>B&%7DH%aJ_`;nad61!p!P(MKnFBz=B@M`n$kyU?!40`GM-6iIf~|AV~)r_)BJeZeW@2f;5^rA9tH+zk>E4x+5k0IR3#YL6P|UvYJdGKC?=x92z(MP8J>gLcya~n6(7m}e@NaE=R^PV$oQZi@I#Qk!^t}tC<>fgWI$=}zyMgXfQFn9f<tU2X%+xR3w{o!B@Bu?9$AS#d(LH8qnA7>)rk6ur7*3J9?bR|1!Tc0#LaS7;sLTvV<btz7FG}HIdh~)tXK8=3jP7LACDY<$a7MKD;y0XtP5m$ZD!O(&pTsW!Hp1S(IC*~%)@S}owF&+&})R^3TfRgI*fSqVQ1^U`_h~yXGlK2-G;cY_LK%P14}hi;y}lqK#hSK(1BuNl+8?>Q5`Gy6Sr!OTvPl_>XUY3+3b|5rl~Q+!f=Db)A0I(wSGrND19`?YTHo;l)qnW(LiKSI@{=9v)exl<)hDw`5^3K5j^D#2Y%cC2;de=)9PXNQ6hG!USH#-VY|M_7al@Z+ROnpW6vy?mt^ygkI1imQOQyaB$fZzBRy6S3_qa2_Z%#6lPD2)PZv27ge|d1nTh@Zsekw~k&BLwFiY6nCg?sJPW-lqm1FesDF=?W-P=$oSH3GToZHaDSjXbymdi`J8xuxmA?HSb4ceqY9~WrqC0Gt#$IG_sMo7ee=-PG^n{U~;Q*kGydr1oG@fKP%)jM0c*lVLh!~{nK+Mo*_{^1Rpu_#Gs9`*|OK$7z8H(>iGQWmUGH`Klch2K|`%|f+g@TE?nGWTRj*ipv9)zTzF6yE?y6r!<oicDOKIo1IQyqegHwd|PVxfY)Y_+JB(n~Hskd=vVyFQXwIqe`T!$l_ire6(|v19Y<Mft7cGEJL_Kb_r0uAxlw&GXgZpN=m^;J(RB!AeZt`-cyqh=9vj$RGj*|3(c2^C{Du2!-STnUzK*aKN|<(f!1!I;nA*D;B<zev{jVS_6Y;}p59Yk)d~_W446FA97Fmb^zVkL>3YgMdYhgDIP@U^62Wb;^IXC@7A7pRUn0o-Ycvi|PDCLMM@XU(BvikC?q2VH*51Zj$St%66mP+O_Yl86nv_EAAkW_b**qxH1{SVdz)5^P9vhxR$a6B{1P(}SxV@6hjcD2buV`?jxr6KR?pw!!LkiMO&{H_Z<qyq14^6W+(KG?cigZbwa7h4dNKiGk)lN)(JaIBe-+B{Uy2lIO1DsT+3`?tXMRLGQ5L{->NG_3ANAnMC^cUxKYDS=%Gzfxp1yYUg%ueIY4i03PeHmuNb(2mK5(KY*R$03Sr||2b^b--^0|+t@N5QB0q_yK-9ly9ErA5NZo_OH^be~bof2QK4(%L`<gqx+Y@FFJf5l+&u&0RI)PV2Iu%E18?JOMUtm^APjb<DtyhNbcjJyli@vRyL@kZNm-#NPx6bO&Dt2&+VvQhQ4&rIbl2_BTB(NE{Z;<TQ-{iU5TGuOrWv0&@3Sj{eOgNyFH1VPcgvDOS+uK2utw(*)z*j3wiFj=_{xtZcO5K$6`Y94dEm??yF{Y1Y?uZXBz>^HcjoPCAJ5q14Wd@6u2bPp0%mu*T-G8yty2+e-;WP8Lv}rOR%j$aHVP=BslbyAc-?MdIqQ{e4~e^irOS3i!0-H(%dX<IGj5r1q<|hiU8oe&)5O<rvpmcm1ya-YhEB4eOh`4qxmguIZEN{MGjL&x%a*(yu!H{9^<L6BHx@;Q(xgKhX+Bi&pp+;R;l_H=8Wl=qY(QFz4MA`<1le%s9?dIa^+AQ5=L{hgJ^^!l@sct@J<}&0%mems+{2Cd@&6g_L|YS?)>mjzzR<u?-2@UXofFdFz<#u3t6I-TlAyI~r_PT%P{K{`Y1xt<~O2&q40_zSQ32jPU(LM#`+U(`sKLxbLgkg8Os1G|Q`VxAF2Yq4!;!a;VnHDFSh}`fD}am7(>17}I^LOJissiRACs>B-rgZQxCkkQm)1<MZ{sfhzPq=yW^2cO>zEdYzF2uhof5w0OX1eJm(Am?VfD4smHnxUx2{F7CxaLAVMK2t`<El0YlIR`l5XO5(j=aJ5=b)mIduuN)f<5gZ%etzG{A>-~;Z-}WzckWdsoq=EyR==x2X2P8ZI7e=67B0>O6iY)~MgQZr?QL6K{e~Y}YUuAkzO#cacpI0SLk@c>=b&cx0K^%_lsI*&dHG%?jAOH*u2L)w<xnMln0tRv72ecr{6blt(mdF{)G?*b4fD8}-41fRx00IE^hDbFkVbX~jH`L0DI}r62E03V>$^&t=bVQ5Nh;fqM@o4D<w{w;o!jP4M`|k|}F}9yra0$r1olIj8K}WUeb+I8T)gL{|`7gQlt&aqY@U)`g<6rc>sb(6tjTv5D?IQ;=n3K)?XA7>b0dlNmoU89x^|et2|3~b)hnWwdbOp~oJ(!m>keRuU--aO0T7v0kd|5?eD3Jf?gvNwrr@<9&(tJtV82g2Y9=4NgqMz;$OtYY9D!2`iiu+FUE-b=Mc#<4RBSu2R-WAX+NBrvd7EpkqSv*+E@M8wqv+&c0t_tx3eG2L$W2z`f57azLcL1h2{XN)hG_aYbnFz_D^JlxYyVC}Aae!3K514d&I*cQU0vE169n_oY$L9M^+mXXXMA*9Dm6HaZDI#}-%pI3cvZg_O(O6KkypSQ=c{3+w1QO4r*ruEVTSabVx9Xhg_fDD$3chMTu2FRZKx35%;%5eihYjfxS<J&gv-Hgq!|?-|a9w1gJ<T;oKGVx*u-@H-S993ckGT%E8H}85VfXLwdP-o(WgUV^nHK-<`QQ%%ROea6py;dfJpE>q(@=&fK%hs~BmV&eI!H;34UBx`ot7wTIqPb))>oT7oRY20`0M>r!L&-x15N7n&e>!5!DTl}*^@9Bz(>r_6kzwQkIO`L55gD;r4V>|v>ph8z2f=^Z+Aa@NTI8&9@K)%0~0-+)cxZip72e`&{bz1GPSMj5(bxVaN<oY?j3_r00lYwOnoy#Y}7lLlY*Q%(i6#~#w?e{Xf`$dxc)L+6CSzEf22!MsEaR6ij{42@HOT%=RRFJg?8t|6FlX}e$V`cfKagNFm$Lw;5Bz}$$||w4<%!Gl~JE{#g>_T&74YTn~L8_#8ilD%u0=BkH}7WN5MeSP#Th}9!o1LZjZ}YUZr7E%g$^vU&hqpF=RYw<Pmw(rcvUlZMt2t_8$AUxYLG;%_u_*gMR%5Hg-5ok<M^I66O}5IS4o{{S$?*VzCS|Sz7wSC2!WvEkQ9x=DL0~7(cqAcJ(r`3L%xZOX^lJCe@IFQ8KSmJ<DL2=4lJ(ds#$n_6Fwm*R-j4Kg`-pHrT;dARq}5osbW+S38vTNy%A79tojqYlMDN;D>DRKvhc<f`43Bkf&jhneKqUogO$zmT3TZBUVpa!3s+9+*}e#ia?9IhBFU!Ez;1OVSA+E_J+i^YEyIgV{>xowOI~b@GpnXZ>28HmG9O$+K7=BI_21VIK%l?7}|2ia~2qRcD<<UG_{f}7N*tpf{vTpv_MaxO!D!kPV^acO;PL9=6kJ`X>V01mi5Y-z*(y+Vge1nRUPFjZb(QD$SXTPRAX{gUd*kKW~B@>0P6>EP)7hszV6xaJ{u)+JF7QF(ln+AU=vNB7&>-fmz-~QpB`Uhu|zA-c8x-i{gNGzmqic~Kh@SBPaC{6OT6`hw*BTikpfQh(31^Qi`Ok8`J1tWZKgEE5Qr$2FirWLViiF9!=fNB$moJMjrSc#ac8OY2`3wgHZP8IQT~Eka-J2*m#*vkj$$0Gohi~WHit*-9Qj@|LS9&ey3~2$r~}b~zW^n!)ly0m0Nott8DF_}*xPO|{|d)?T<En(=)V@mHMTr8uiQkX49e+=a3I_yw-R!Ahv6P-!8>W92$X=mK=h{6`QElw_yr5;*ip9`_Y55#_9iJI9V#kdS>*R%yO#dl-Az4MS8$E<MM%94rVjMp2J!#FY+j=Feuo#|(~r#rL8;HS+i``k&k#?Tvpv=G*kdTzmJM)|YZGMZ*jB&SWq9wpe>{A?S$4&p4(;MtUP>L8{F&N1XJNo*7K37hrth^KNK@i_1%h#SGtrzD$;tj>AS0T%biS#>5$pXOuaM#(XtQ%Gc$+n#L*{i*6^TH7FaBqTpAfXqF8NUbwlw~2nx&F!T-lvt7IZ#G7vjDS6JU?;2AdF=K3W}XbJpA|)c)|=nC=JZ$oPFDyt<)is4g#y2?lrouX;fta(B*RRK8%>_@6ww>6)XRV3sTIttLkOyq6r{WvL|8_TO`v1uw2=c6Fd|U?Ct3%Sa%<wi$N81z}RxzaOzePkcG2*ftfuV5k$1YiTK`3|ar>7X8dpqfLyxR%^uP_sziPF<{gi#F!9=0@ZUTCoB$ZFY&Vk{Z4avv^KJ9F=dT?yzZKInTu<~b~Yvim>H2dif2-nS-fU?f%M%lQPTsf%lGNdO}uf{Lk)c}5m_`kX&;9??|K3}$`KQ(Cd<N8J}oDyBsJcf1O&K~stO3XZ`h95;1i6g6yT~p1*U|<rJmg5hpB?a)+2VaQ7#=iriUg}mSl7@&)0OXb0KtmkC+OdX1*-K3lu_lG%@p)k79F>4@g^OJGS0R_@lg*b;^koc!nGG+(HLdwR%oTkS#@K#;2!RM8;$&Vc60~UdT$W*=UrSssws_w!mtk38T|qgW*Di{-fl{S>4JtA=>*UOk6^V8;E`kQNL<cZ&OU}N^GtH0AdI3;JCE?>FvFUZLqQD!35f}Tc+MT%MPFE@Zy1k^2_b=z2t;wwbiwf9U1khL-x+$AQ1S}l&Ol1vQD!ER=u)lqH1ifNP_Z5QqR`G$%I&j+2cQAnjU%G64}v`5x-CZeON8hUUj}DmyyKO+@PvlM<mME#buV5cHS(bVp%_O+WiQ^d4LM!TeeST^${eWfDf5F+=azW%pi;bnO>exJ%F{=P7x4L7+v`KBe{SO>OP@Ce_^<4|AtXo{QUXZ)4(p=#phQ_#)Bz3xNe>CaD`HeG-P;!ozMQJ8ads&!t|w1^IKG%wg8NXCRn*oJX$&Oak=<dAd^fzq=r@$%(gR0zPV+fhEjOx;+MfAdNg+~Q$)F0f6in=d$|iarX*)MM|)TdD+D7E5-xRHg%;aMig(rP53U#tTqo3xLImq3#vc@y3mK;;ahhvoyv|eo$GdEodYRrDLz@!efFM)O$QgB!xl0Qom{0o&2!NXH-7a;5q8dE;9a9<vimIwOR_%-vXT)pI{y_WCtymh8_FtE-bOi{i5=x4Rv=%ZG1R}|4`83CW+qR6CC`sfeN-y>RO-*Rz9;0d}x%SG@9mk~BL|;BKik<Vx?)mF<&`bLj+h>xZPgp9P7t#;c4LqTHIgoYhAzXq~UOQ*f&r@6x95R;y(H7Uh5?jaYJiBr55KlXAqxsHB&1Kl^WuuV<)j@L0GM1DP-1bGY;UI0Eb7BI?3v!Qu^~Yn#>H>(uSG1C1vFPtP|4Px(Q7Xe5Ii$B2FHL+hP++aXJEf!;W?ow%%))gjAUlEbYVOF>8^(1WY*(?wD#umF5iz~sE!zmtEFsnCtkgG~FiPagUO?~?RB>$qVd|g}J;+XZB+O?bug6nb1E|#^RLyM$PRXD}_(ZBSi>3FPnSpe7LVPBM+nWQ2Z%YGmhLx5anZ}$J5`f3+;Idtiv4YS-`4&@j@F?KCL!@vbUr_^vf&Ij~e3zJe{tQmNgWgWDM8NoWl&uTqi_UU>Ddiow_9}A!&COK`e-7M4u^wRGDsZAY5xRM)(_#2rhtxt7#6XB-cW0Ij3%k4`?XXa$ikgu{pZ#x^-cDUQjeRVUq_?;(A0Snwq@upYEM_xm!Om+YAn*y^Zz#d}F7Z63avJdHVL!n4i&FF?UIxX8{eS=^x`;;_?)WP$i?1V~&JyS3xRW`r`O0tp(&zKIBWpiGSr0_U&J25~pVEpXcWUf=xDl(t>h~IaW1FM&e5hUV>d4?|jc>bM1lkDlt%k?F3&7sL)3IH{>Hjpl3AW$`+a_3+56Dq~VQME*QCYd+BWSs}7FS*bP`{MPm>XH0kmrro^yIQ-px~G`(<Ei&U1Z-|zhN+pK5_F9ZH?44IqdsU<q^b0_w^cyVzmN|E)&m(eG?L%yj<7{8NL@ooN6R&GRuxYmu5o?9(6Cfe;`SO6vk4p!Hz9x)}4+K3Q3K>z#+72Nb2`83G9Wgv1SBf1C7GwiH3#<BMR!VVsJ5GvF%`iIQpZ&dV*;<-y)YFuAOrQrL7}wWW$8nDB5m95}q#q7aib}mG>?Fi`#?qqhg5^5xBcA9};Zt+cGIl9v@<`WFl%Al4sPwicTd2@8}7byz6sXd|2=17hgA`ey<A=EU-Jxl)-9u2~rw1N4s-lRk7;R%L*^5)p(BAeC%0#7vALUl)j8%WTEz*ZY>b?Onpd)-Ex){p{}zl9alF>)0hG`39v`NiFHc{vhy>T8+OSz_fPP+HH55YU<*Gt+Qp>c47BA+O>a$rks*ong#{Bkb1kSDa6=i-%sY`sWGcXTL@8TVrGDL940g+jwz-x{+fAx`4{`*Zjh9y&yK*y9B4D4$!-{i7F0S5N{}~&X0Fx7bV`$G<2z&MX10u2jIvd&H<@8fsoW)+r=J1OGAb+A`AH4Zo*frHUFRrwLs#!GYQ{5zWXpInrG&T{Z-4LI<7|BaFV{H<^^l7xq$@pc=z(j&kesA8iuInlh=*QCyxe-|m*<H6Bh8(gXH_$}1OR^S+Lt5MuS8)%aP&zkfmn<VM<fUY!k3KEt7#6=|?r1lG=Zk$aF0{pXC!n9s1Tstj!c8tm6{J;tQ``pZkZ%%7r1Qi)@5^h{BwI^%DsvV1Fp%hs4mx5KNq8Y4h`?i1lz9&TrnikNWTmCoNZzXI_7My?IE;p+Af5>8#60?zLI=1sF`z3Ep4f1<*ssUtDp)(n7;pwrz|U$sHhoWkcmIsdN(V$|gZ#pLMz*c+f&Cv(Vm9F6x{6$E>X*c;VWQ+PIN?Ogg3T2pHn`A6MY_MF?m}H|Enr;?D8Ol=mlhZs7+(htfORD#6S!9C6myAhp$>5TgXSDhMzNDqi+Q*bJNJFANMxk-H@#HlQmK<+I%<Siaktg|ko@X+H~WUd%cAw}$Pg?F+ag^q4A7_!HY?cQtW^7p{oK%%KRA``dVzFqb6U*S|4ugo%&PtD3beD2p4b8hPed0Ui2FdF>F80^n9($Ha=?)TQN|{df@=ZCX={s+n8L}X{>L2^`ai0wHz=I#DkcW$?PdrSb<MVF2oC@MT{Gtl56{5qi>ZZ<-LZW$`r^&?7Fs`A?`nuvgs0fiU1ZQ9lM~tS)3_Fo`ps?oYoO~3#9u<8mcff2p=V!!cdNp-KZV1WuG((9B6ssB1`DK3I$)|5%^9OrQ!c_A<m<Tr2J3&VvsX%I4O1=v5=O#RJ5pWLm2OJEqSCk9_Hn35JBwl2&ZcB~{;+kL9$AEq02pOdO@qaL+6#&-!#E&ct1&fI*m&Y<lBF->Me{4=fge?tl=Rn?wrxtX-pGQfh5bMaD6cA?ht_;|Y#d$57rCO={?P^oMox=)>(7OAq@RFKl^PjA)o2*6N#N08gT=5Gs@cwgZl&3GPz?clTy6~RK?O8fga&ZTzKMM5%mvmSZ*}vhJn^c>8k_OZjml^*6oq!k)WPquH>b2k-P8DavOvFt;i#pVOb^8zext%ZD~bJ9=_arPyGH@ndJ`B*2<9sq@}2o;q>WW>-dj2af7>k0Zdf{rc^b;A9sN^TJHnRYR-Q$UG+WQlVkmCERU$wx6Pw8Bj7ttuKd!FQvWh7N*f|A6Ch0$}_+}<Zi<ytBbqP5;DQ0&|bu8%u4$!-AXxuy)*_tkrxq`w__P<AXHxHIm_W8XUj)n@Rmo{G#t?P8O$~j$;ciWkn?Ub1JtB~PV0$?rVvix?c9EK~dAwffn5%_JfGZK*iA`o*W^@fVNJ0GrYngJUVbe-G<d0aY?`_k-eE$G|aFHUjDC0n;0NC6yc9>=6(6evdm&-)j;*-N(<Kb>8h=YrEVcjaGBKibH$X&b%UK=6PEvY1)16(ts&1{|P4vs*(uy~6*SMR~>3Ar1ROG0%;yuJdMuB0qxX_KWWf)A!5;IU@`*sZk#~Vb{%M2Lf)(Cx^?<{DW+e-UPJ|<Gb0x4u*pLL`CUf<wQvj9T=b~s_Ka+1=xGG(arQ!T$V)J_pBtc<<AUBWTls5T?ADs6!yG702Fxt=NDL22ybC=Rr9tDHz6->I&n|&EQ2w+K7C0gvnviX-<5!r&^OE{>u8F3w3Z#7Y!4fA;S1a3tTEk+a_Tsf4%S$JsipOSPbOJ}V1n2$QB}jm{r8K<q*~6vGe3+h!mppC!5`NJDb(U*v!`A>VHb6poWsUGIN5_!9bWN?DJ4sql2>)wM69ryTk#<=1OuJ+5vVt=HtJIIgP@_|6WYeYGx-#R!xOlEm#=~V^Es(_ySV#Ux+v^lV@U#@uW^Qu0(2>n+b_P2=h!o^#UR5mCZp{f?jSN6l!W^VB?w>B>G!KPI#_f7)B?CAP`loCQAafZcb6X4rOE@hvBGV*n8|AQZ-aeMl3(#mLAb&<9q(MxoA(M3Vuc4ELd6NFuE9tN_s!-=QkxYu)B{|oKFhEsV}plZ+Hj_m6JR-xzwF`w4>a#T=C9c4VpPD*(}`d#bXR!orfG<gz!A61?TA5qv$k@q<$JqEEc!<{efh|U0sLPYv!YI`GZD?#*1v*fB2*>j2{nhO&#JXRpP(VWe@u)X*F$N%28bMJvQ6i=o6Z&}dCTPhK!3%1Zlu{gP<4fq^l_AB{D5y6M%>hrTI(wD{mtn2e#|+CVr>a=p)L@NKOhj?C<Yg_WeGq(H}H1P@BJ-1dUbHjqh6|)%dHYEVd@n0ds|akwNtT9quSrL>_whS=?A5U+Ce55VzSZ<oigug=CtV?_p`8LP7kYGRslEUeC~0$)$pt9vBMClC-&4ta+83xpBGAd@D>&);gu3`2xh5U1W_b1Xhkv*w8ZMMYqr=!FI_bu3q(Bm#S*sE;!sFCGssDUd|i+Y$BLh#JNODbnm6PYff9ixC>;gjt6H~akt;8#L31>ezFAc9^|b{ipwBH<5tW0tkar&xG~u2(KSex84{%;Jd|^M<T@IPX0@T5O;)D4hA@P2G;v3Bgb*=wCu3^+5p^Z!XV@Q0<L02vVEZMbpS3WKFrkXbCX`h2@dL-_J4L{$|8tL~OP9zROOy+;@w<I9%V_xz*aLcJxo?+fM;R!-UH+_s6m_>lP0GW_l&ayR(N8_-y72EA>Mxjv(aPwBM9iZbi6@-m73;~SVMJZwydFukZEzn3vNWr3IC`sG*D?5DnIuQr14;8ROG=<_(qA1wo={JxJs@>m~N6ldpxsmxZa3{^c$#K7~ds69j*butFL>CsKNxYZ|JYky1nKdK8Q{?W&A^J+-m!04b>Hg5!72YV~DWvQ3&1r>9R~Nn%eQ<j6v91);AX*>1YGLleX}nuGTGdR9d7b6gZ$E0@e|Qzj!jm+`x=7S2{2GM$`dI;>Cg^;C>hO)Invkj;i6r2u`V;=5C0+o|xN~ed7*yIlpvq>9-Wd|cUuN1!<;n1INmxWKAB^0%m&0^m1YWZY3nU`_MLW=5z<~zeS<5}pX5Cnw|JT86M4w5J3sfa?pZZI2DHx<jwfmfI>K!v~2ug*0G^PkF(wSsS3N3b_@PhKx5Mm!>GZHyr5{AAjE4WS8yya+=dS?QAhmz7}VhtS-ml5)url!rEhu;K-xy2*rz+SghVH|KgHEiOu^^ZGAVC3s5=cK)?&eEuR5Di__i8`GPLR^#4&hvEWuR*?GfjcYXhxbm5Q;%U_GR7Z)BqC{VB5;xerd)$CI5jA+^^9;oW>%}Xf>Mx&_CmtXcF^?inG-Y2R2vUHgde~2n|C6O*u*d{Fd+Bh4HW#yX3aIV`nyS9_Oj?VrHWiu<16=wbY80jsITnW&*~HT(^fIU^kZv?_m6|0+uUuFBwP0`Oimxyy%y1IA}i7AfE77hS~hzf%OtJq=0V?_TS6eK);f>k<Ii5<^F{-4Cx(EI1uXZmv#;Y=g8;r8sm>lf5=t6c;-&r1F!$EyB=#`j8g3p$f{DXT#><~i@8o}J5*_lu4!zt`Lx}_dO&4KW5j>Wp?e$EDjS%)|bpo5nA&WH!1DLv`TL4${oZ9*Y1*=wwc7g$WuC~aO|5Nq0pT}o&ne6>fa)Mx$_1Xw4Jc(t*n%<Vg&qo*aCIkw~`Q6i3gd1X#JUS@2d*5(=qczO%5}bH^&3nQw4!i&?fFnn_Sw^rQiS%S{w!#5RBgGQik&CW_T<nCJk9$lV?GU+8Qk%)H`4m|$;?<-e^8dn6kxN^3_zP>a87dPN>ewt_^+QyFp0_iOQ7_Ind$zxd;f>AOO8pK(b9}F=j!NF(oi{gc%jq*aTSQC)mabFXGeL+7J{(z)*6l~*U~V3apx~*@<T`eN1PhtFm`(82wv!VD!<!F3l|tlx0DHkyzkkx<R@*Sxj5^Fu7xS;SRPK0e^QP0dyp}!|@n!2&SV%JwOHk+C9OFgr^I}lPigs&QRg79ns7rMcO(!Q#@uDnve$Y}zy47J58^!VPn5kD|CCwl#&?Z)dTndsF6x{~ma`RrzaFs;r_BhTF1)4xrVz!`0Vhi3j^wbw_Y)>XR<w6w40^rsyp}i8vfB;qA@X0y*VHuC=5inBBSR4=8b$2i|6ocBNPUmx)jyS?FuI<yHWCer=@Od+viefI3bIAl>;+e<86qvbK0M%P<XSJkXaD;Gsy6KBO7n(4{b@MfDfR9wbv^OZD#0aCRTD{(iQf0ZS2$fPnuK_0U*Dz(={)bXUGu%s9LF48<3D%*6cmu#f=GFWiV2z<%u>i&@w&V988jCF#yy1c*x0IB)P&tid{4Ps@SMhV*FF~ef0YJfAhwOJF)8esl)=9X80`Sz-*)qJd#1K?Kx&ZLVnZ{jidu|Ng36o{>^t8V*!{6gnQFnG7dY8l>Ja7qm!pudc4M^)ZC~0z@qQcm{1`Y>reYV4<g@N;oQdD1{cIar6vi@9{)5Acdv|iO;#VCq?aSqL2!9gzRN+TwsT^U*ZX|U*rxL?}&S=DIc2$1bV7I|TKHJZ|MR(y*>=3*5Z7B$6Radl0X<WwZ|{qqp?PKhu{mo}WV8?YrxPrYI#U%hrJvAPv}DU@H5JTnylBNWvtb+nE7i<P&z%liDFKiPNlPtAGjNd)pRHM&;=SN7H20;q??NpGzyRt|Lk+59!j<T665c4b}B4=!anAfXsmBRDZZv68Nr?Nt2g&yUA>vlM{(AI#I;;v8n+%fQYT=BW*v{<rWLT6C(fEj?-9^+Tpz!W69-Y<MX?vLMGR;8G--3oGNRYQ$`0=n`a=1<7!9b`Q;Y0|$(lg`?iXemm?K+qtS~%WXl#(n3Jm^_Mj7pQ{Z2?qTSUhm8hd#M9m9Y=XVk2R(3lHl-GL!o%Drnx<+oB&a_UJ|l21+l|U4WelD(BFkN|c-@k@wSxKYLacL>Zl#MePD%pKqoafpig2xjXwF{Ru6@X|i~?vLnpgXtwxqU&hcu)_Mg5I*D}3}QV`1KNb$p?ovmvK?r-l`g-@J!Q+fl1un^S&>2<>+*y_w-W_Ts%GROr3@eC<YVr@lUtPx(MhKra;dt))!O1s`o>a+oib%KfD*9LOR(*&gQP9qSUjV9t!M)8P@MGu;T6TP5~MQwmtNASA}tj*Q&nhmA8%>;d4Z8?QwHaC5rf<ajNcjL=Z8a-}}v2Tng<uyVzJ%j96F0pF39!0sV6FPDJ|YKcjAzRW<UB#!21#i9%tff{jJ3gH6?apAXQ03GKpN-|ZLqVTC7aT^V<K-|Y<T|t5L21i3B#!?uNKkqe({lg=<Q5deGW182P+ucyn2XC<tZ(io6cH-l$qry3yNttY*tv*LV42>plQdu$6M8T7o;b$a<2!Vl!j6HWz;)C@pB%Q+koKY-jgmhFNMz<KWA{3VmjkJLjK?iA&qH<^iuV0TLiOM=g!48Bw`xnl*9*_jjwp>P-q_D`Jvb>c=b6}9ZUP8s=#wwT~))}3=3~@46=`l1zN6L2=4dfGc*8zQFqd{L)!}~tQ^l1JgrBt4U;7I4Oy3?EQA@>a7`qSr|Q?=VJ7~_xFh~xc*wxWG#(1qJ0&YON5YR2Vu4+)#>d}-|xR;?vJOMTlT@AhX%pua%Z&*xe)E1dQ?a-I$IX=MHje8sJz-R2sM;9*2+FlD}YfCAFkuHs&+F$)jtbF+k=ypC0p2*W|c5dTQcuXDkaDCU2N*Y|y7L(Jx_&w->T-$GqSL}yt-BTh%_!bkD4uD5D0!x6%n3&X9er=vzS5qMMPFF>skO7OtGMr&TNi|DRNk>l~K*)Res=M$XtTLLx0y+6~&N5@7iV`rafy8VSWvReVLba10tD$tdC3gHu`HrN}my1Tf+*yi$pyc;_LM4<fxF#v>m;+lfH-o%W00pRmb;8~<8#e?GL1`iznZ;5+Sg6aJI#cP_^0qET=7~*Zim#7;E4*?=QR+$qvk?MfNAcY@qtv8|PwrXxPdoQ1KCZg?bHz5r(K<+M(zM)nsJly&pO5KBQ*_vxA0RAK(ECne{Zs|oB87b-=l}8%&4w|z2Eq^(auS>9Yjz?s~T*d9iIU`EDKX4L<yYj(iP#eN)RXm2kz$8l1D9@a*W`bJ}=q$Ab;x>wUr%O8YW2Yk?&zvDG#QhU5M=5^mB-nEe!y{ksMU2aS!al&imLCR0E4C=D9_}&i^43GjW&kK2h7l2jEcEWlmcFfkQl4&guwtbx9bnv%>~-Wd<ieg;hv=RM30GwNF%n1V#(R)RyfLzu(br`;dVk6YARcRqRfrgM`?gkV)bxZ{E2-W_-V;La?mYX|<_r4!@Xt$<jxav_C_{LYh+f04nwR;VwL5W|sX~<xoRYL~n*bqTe3vjy?_iZ0qoc438*rs^a4ahqI|CzV&(knM5s?fE9&tz{t&PZP?L}KkBjEH-A4d)|UQwV^l;#pMcfU!H#>ar1GRiylz66Gc1^el^mLN+noiovd{kku#g92G*bGbXrrzrgTYicDth^hbXuvDH$&<6YZ>nhf}a*?m3hvFn(m&y;va%wPw(xpn@fr;y)JMJS6t~sZ+Dw`D{;Wee(`?*A15&)Bk=9gF@%m8g1Uh)+&%R!g!l*W*7hb7Skv^Hrqkf9IZni5R46{@yC52VWqbLK8ZM`~QP3UT;)T}Rwt8w-Cj6F4`w^2P$umHXWFf9P#njZyT7WS9(dImbeQ6olB`X`YZj1rHwc5vmD}+3vf4fEt=d5BT=W_h?Wb78Z-*91o2sK|xhyqh@CCL)(z1oSC6(6&axeT&E|4wNhM=o;S-03t^rfO^7+Lw(}0dj$=hvDz8x-ihvvaLqUy%Vvt<>rT@B$6nU>rDbi|Ur+mxoO`LGApZ_j}RWLiI>jJRlFX9W){Lg<Eq1%#p6z)&1;#0B(0%rfkhzK<Fu?ez@8Hm)hjXte7Y)hWC{U*=DF}V&}UnXhd#PFX+A<U|L?h)iRGW$v|gmO9CJjh2y5-aVD$;0`k-4@$QqDxg&)K9H6mF#hMC!-FK@Qm&n1^9L~KN8vx3x%RU7wH{XyZht15j(<*O5Ff`5|sg9Z4a>C`=O;bnFOHjx&(Bk99OL`^STKtrQ5`9#`H6pz2!=oo?T<`ML*<XYQ(^gp@{W6)!CX3^tYtl4H<AUBonz^+J5-pL$0+s;G;cVR)0{;RF_?&sN&&?4fi4mFq78m@tdHXCPZ+MVEC_{U|ZvwFyNVZgdEj(pGR!Na@t;z^~|8^WDz{;Z+TfRNiBMytlJrsYRL_LkV~)EYy+^<JKw8YhF?*3-8JC>PgxTa?rcWBWO(>N&2UI`vZDWU!m{7IF@XD=l{#4$;&f|1WsXu0+qp40x8PZ=s3wn2ubdh{K#r2_wF<<PJ1?&+PuYkA`7%w5NKskZSn=A(HMyXCpdPHg;-a!-?YXg`uwFoaI53~p+mLO6W46dQFzgYQihI)DdFZgrjDBb{z5&-7R_uz|cu%!`4M2Vw^3nK1SkzcYgs_=ad~D(N_$V_P>7%Bm+xw!wHs^aAH9YaVdz;je7Ws>>0Xfx)kuN6T&rKpY8z60@W1@i{ppCgu(Ve4+rQzg%U)^WSE?L<nFskgYt!!Jaau6QCvbAVSi80S7dOLxy>ybSH&7377QNMVmon_sZq`y*%6NS>p^nC#QJac8WZmrg?QdB8mMG!0#>R`^P|79YO*~%GVZ93cNzJg>Iv_*Lvj86)6JmPDUhA10(8Bs~gh%#f2t&QxgK-Wr;P!(xRHoyC#7K@X5-i(teVnz-SjXYpf13VT#8p_x36<C@=vOh;~F8}Nhg)XY2s#i&17th#X@9wH2`6T$uBQ~e4hM2<mLR!{wj6yoIQBRl6=n0Ovm$`*W^!);=lCT;?0CC$K{Qv*I8^?bA6P(&C*eQC)810x3&ro;Y%<N^esHpum^L(!(9SMd;nIUL~X?l}e$|O@}6H3w<%4MOd3RFc2r~#Y-gaIBLG#)0T8=(%iTvD_-YT9lnG^do!OE&q9he9p)1pZ}#dHKrchvfo-jOe4<=`m6Dz_pCk%w{&DSZUBQlZ-|IWp3z_b)Z-bo6?-na<=L5C}%62MnM>JcNw@od}&yARR>`PgON;+VnHnLsk>n&G#a;^%C0Uq#mv&&z|2W=(Y&9O_M}K0j!@(>D-Lryl9Apgl&#dg4!Y)43H~kyQOs=`Y1oNLtNIpJ79pH9DH}}}&!>ytG+XDkCuM@R$O0*aDOja_CPhalm%g%SPAD21ed_$EFfQ)WMddJDWh0J9)#Lflo-lJgn00f~w5qZV&cv)1MRVumLQ@R8C<-H(VkXoJTWovd!KQ2D*?3d{4%c&YBeadktwy8Cs5n&!)r>G%iJ47RNy_ZbS%L#<pXValW8>KHFK?t>tzs93Hrvvsrd71)qh(OA=i=F5JahY8=oTTEUqb25441z-LJ!fCill2L#12%@rENwMjH#J(cQc(Q(fkmh!6nm8R00YdL?bvzJ?l|fEZACBCm158S=l^%5~U{?QO8!|vIQB3K8bInIyze4q4nrIP^k4N|8|Q5(oos49>9l%g{)wLs~{C@N95@6;o*Nn!7UfNANN}te`RAvEJxg?1OwBfYcq_<jq*8_Q>QaIx0<ydUDIM=iE>Kk9g|2P1@&<1xL{q7L5AuD0jAcIi*(#4hfE#o>Z%Q-wce5kUzAQspbZ?-lD&-X{<U|YWjff@!7>q*ltp`w&uZyNS%ouzM0Q;!c6o4aW+1eUNYdsyH$4_Bv1>pBFlyVS9S|Eu5=c`OiZIfyC)&1c+qV6@ZGGF`rbl*s?|qw-3<Y|I-^W#Mw^+&uqGa_wNrSNU{3E&@BPzN=`TR<zxIcMZl@hA+0TQj~n`et$Q*W6;$;mY)?YPC2U7F;B)$~C#->)6c$$yem>WJMkMkH`{e1I_2DDWb01N+`?!6>&kA|Ryt*Y&0M!tD<c{!4EO*S9Ecl)y+_Yi;k6vuBSkrFvtQ!;<e%BXM9ukA4p-<ky|o_Nrq^8l8-5I}(XjRkX9pp>-$19(ADCBp$=C3`yFsIFnJ0>IO<p%6kVmRXU7dpt`K(F1m6oS4l5Nic@(jIs1^KM}+)S=hk5o#lp>qU1dx6=cwF*EWkhof9Dgng$OsUx1>TuAK!~)bBz9Rq`NzmkfVeU>F*<nO(G6wU$iEGKtLcmk5tRvArVP`?7tsyKmUfDV~lPc#+5NbqHnu<#i9JuzYD%{H40V#=^-TYM=1IE#J&=^K7q8h+l2Q#7<csE-fh5V&bhlDlhT0k^NG)}U%vm$6Wvu5y!?wgpkM}n`rbK)3oasr?CSBKr9)F&tD!qT*jQFT%X!h%HB=+_>q`|8A*!IHq_q#H=^RA+t^2!ZT#XBa-@l&^$L+;o4oB+mx>fj+3tV{1UqjTGq?P~g@O8xgy-(67trIN@nwv)tUIvc&q1+TAfLZcO36bEE)hP92gi|M}N58rymyzF!KjDFU?}cwURN2uvaD6p@er-3F*-cf6sw(uS4j{gW%I!&jsFKzxe(`w#)SSB4BMW73{CXvOhw_!RRRK{F?FK(@RSoiQ@~7e?(X@=|QRxg5p;b(6cUPMgS}|cnil7NW&ma?L_D-@fZueE}q9kZC`80W^_kdz3i83)9C6G$lgu`{QQ!4dM5=yJ7jjDIVsq=~56ZT6GAE5o1vxH0GlCFpYSb?sK>vO@bIZ;vGeUM_2wDIs$G82_d^l?=KMEr4qVc2Iv5foujwcEPw^*RSdj;)Rs(Wh#+p2mBh53n@ImmAtC3Q!W6`$a|HGB-rmCkV+@I@xk*a)J2r9AjlY-#{AxxVf>h!2!YVbT&{@Jqb6P>f-HwwyTOz9VcbNFTvQ%4_PNcXo7=gw23f1-Ht#a^*|{Z*@VWlmY*IHuzY$#`q{uzwWF5<7ZrAfDkZCu58n@R{v+h(I7eZOUqx$jIIjPs^UK%24t=@Rr9}B+5t}}7umEA<Pr^as=eJl87S4lT?DpmuCH7j<7RT54?%3orDKNZ0m-2nqSu_uei~n<eKI#<9)%T{H#1FEwM4~iv4EZ+9jhay%CT0hZkPZ{w8ddC(7+(XSx~MdIhjRo3b1(oD79tRc<KcKX9uBh@Q2PP&Aji-N(8CHt2jR#Rlwm}K83&{>zyJ&o3<jD603LW^{&w66xKuKtth!T8N!E{H3+!2T5iDxJf!HXvUKL+{R>`YWw6YjmQ-c1OgeR}ku0ou2ottmbxLT~Zdlh40<n9(KG14;>8g?p!`w=Fj52H=!hN=>wFX4)|WEtT}5;kb?y^B4*wMO$Ng_SVIN;)mpWkrP{{#hHjb2wN%chJ%=$gNEuos~HyWl*%pG2vV9!&G)|_l#EIvRw|Jyd>$qN9ypYbn3Ga82=pC17=e$(jb@pCpR)>6n65-N|#XqNFo!hyT$Ix<aD3Ob*sTlNmL6p0eYQgWv-~jNgN>l;ERdi*gl&<(jCT5rQ;J#V_T`Y3w4_4YP{IACOS5UI^6{pPutlR3^Hzk)BT){UG~bvDd90j3jRJ|w?>ogoi8&s`bJ}BbiMqu4a*w`t;inSfD^c^H>e=UJxu}<m*`hQLT|(Qic?S7;Jf3Ao2f3YB1BwZ5#bbM&ds3H--HPR?u6*z-k+1H*eGdA%(9+x1POJ<u#>Q)f#{Oj_)HbOzXm8pKY~Wn8*>j3E>TnMl=lo5b-yq|+^mP$J7Z;Xy@|&3_q-uxhO}hIvgT7RO{oOeRn2CZk2{`eFYYmTgUm+%t~rK2U>zwzLx+!`rCm<KQ<8)lK4HSUypa}vri=T+f;;n#VS7Ob7|^ybpWm6@A<y^V<f1Yr&`P`0tD7%1W{r5wnWH>|#QInCqP0SzxHj<OlBu69Fk(SQOS+z7)SSH_0OtUFHA?W7CW<J=6$n@SU=33nhJ2P8gmN7hw=q`#1y(aq4QppT$dF{DGVZFi=-HaGL1Ss<3|5UxUMJkB;#3_l#CZE!gka8n0z{#dAu1N4v-0eO|G0XAdgpaZT%mbeI6~ztokZupgUR%P{jp%!SZbP4;$Z@G&@+y+`*TU8_h^QI2`3MV-tbJElclY=8n)N*N-+%o*w_zQAjwOr_Sb`i93ME{fAp`EHMGEw!Im?URuZB!_oZ&<6#Aupl4ykTjsAEeDQpI4N%!#aLlTlRMY$^NbTzwMI7tL&vR|Nc_fAicp#O9d9aFo`)xmI+#QhZ!c&ii|mf>aQh<klX$F}DakSnet;}mG9*NbuFK-sS?;xsn+w-Ze8en0q=ORh$BA9rX05rx7Kpxeju)cpz}Eh`Mn0P+<&MTIXe)G=4yKVFpmUP`uBMgVBAV4;!p-?dzZYVqZBiBf4~nZ9(?WY!hJ_w%?573)f+%R%RXg=@<Y5;TYFt!%f;BZxnZ?};AZUh|}zR<9p!2;QwB_u;8as=I)#44{Zofw^Y=Oc7jPaD~s)701SK-5qwH;jP8DHRD6hEx~x=rk)I<(-Zj7X&XL>O*9%exk`Lq4X7|(7>nx_Za~Sx{`w@RHB^@}Wm&wjdmO4KvMo-Q_l7s*=6NyF-zWn$kE5(HfUjKuRU1u<{iy*nsK$dDfLw}3)=^|6N~Sx)nj-}J5mNGLf%n?CXS=QcOlYA`=cfuCj;iT5Kx9Cy&5#0#&eHyynI@2>Q0TOeOEXEC2)S&PC|L;Dm#VzAKNHfNN{mMlOIia)qB@SpCWQ(|73h5P>Y-Pzv<`;6D=frKi`XhvZc<|PsWnAYEeM%(9fN5!6$W@KgHL%@u!S|A$pr>WOTVr+>f4RlyE<g|OjIICqk&pB3S)^6{O%ZE3<j=^F!b^I-!-l=CZ47Ix&hzCr8iu8)H&q#3mZimdP6p<nc3qPCt(PVk;PUviTXwO+-iCuFMzK^U!5Pr=7)h^9}kt>NO2xQf{rwlNIr{8j>lTo>0v5TL@YGXz|hS2*9VOc*JT>8A#Wl<u;F)^2sZcK<h?G&^UJR95<uC5@Np*7ayeZ~zN2p_)jkoGH6j9~mz@ZpCR9>DDnc_XWopZ<ID@#~5IdLI;OwBHw{{7zqfA3O76wsjwAt7*{LE>BJO`}%>UFsq89}Q!aEo&4-efINS9rTdE2spCaysR7dK8Y`>UJO+?S;~NA~1Ql{pb5_J|qL5c!75AS$|d+g2nkEe+<zgCPL{7#j3I8o%O6STLx3A=m@5pYaBfkA6i%!;*`|q=Vlts*@k=CVIAq+k6ccEk_=uMKt)ct_-~1komR<&m^g<`(0q4#rB(6`flIl`S*_+9rm9BlagkLT0d^J%_!lW9>EmZo3{&`SaoCvq4Up49QmjofYuAIUAA3_;Dk;|<gxJOa`pzP`k-b|q<ssdoG=6R_?YQHwYTD+}hAHYuB8Ci>J;_A@?U@WX&kI(5=;vsBN6L0?XQxO?dAB|X<>vAIVb&ATN6dTdRR_vLi7X!=bwdlBSBPo+|0}sm4jbVW)(dkMXzZh5E}0grsv?&4n(!Q2{;{%`*X7^Kf%JeD99t*jK~nQvONNk8=zU|py4F8bWUo*6$qJ}MJMi>$SFU5BAu}5EVG2PZloCPOJ(X`B-4WVqAcLJNVgllZZQJ&Ii6fYFvTB8(Sd=69J%f!d2ZBVXU1|KA)oh4j`mk~iuc`kzWQ95M_7x5<1ABXFl`%}QQ3TlGmd|$pw-I>x{<>;4ne`5ED7xCm@Lk4tg2t7x$YZ+=kjS^<E+QuUxk3G8qt)v#<8hp8+8q{c89<%k0~Tg3>r!^|jIPpy9^}oujSHvH#hnmdGkUt)M+-B{a~fIkBbI#|^ptn|ODr>PV9L;Ybhbw%%Zi^%ksyTH3%D2hPFU)B9tl6)n*pkSpa}P=(N=64xl#`J9dk)?#~g3fa`3HTZb+$GKOK=a2Lcn`UK6Y=Wbz9ptQ^~nhV`?WW1RETG*{7aNA3Ty_W#IBxfEONpvr7Y1sv>KFD<JML|{uq>VfK+(7f0KIVMMrbPxJ(BoEQutcMj*3CnJq+Pq*Q=0#SrGZxT;t79U4dr46Xosm9$5zjfI#X8{nAW@1-@r%J*@JfUi0}zW`pZPD~RT=QKEchDh+IE-1k1KNbw;Fg5-7>ITAsN%{wf(eBBgX0S>U>#-817RfXKo53-MXz!$J9g)rNjJCGv{m@0DE<$LpFe7Qvc5)uLZZpGG%=6M(~X%3*#RJ8MiKHz;U`s40krpTy})DcsO(wS^#N~Q`CNV?@N=CFG17K3|Jn|HN(zkn*6)N`8sS@xS`KD<dnjU7aa~!E@gn{+D4>szn0}NEL~r<L0F})t>Nof1$Q7Ou>7=w#F#1h>|p0o$c6_~kTratbKB(9uJH)_4;7QpC#F_^=eDlhJ}9!v#T)s1FuQHq=R_fjn6X-uJ)S(FN+~OQ@csI=(?a;u$)*#iEcsW1&Lri;qCjok6yp#O)_*m5Z<ddP*=Zb`M$SkVR3aa-g<Rh|95E>vl_sCRyd%$iVk)BxIS^I9EROa94l-GRMRK4WH(`=(>0ZP#%m86DE#N;{JjBV%ljqahG0(;fraFXAF>;^6Y^P<YyPDUjv`N4s_1*|2f&wB{W-sSaerK1}`k9R|OMDdzcP=s7Om`JQxJ?j|^*)iGj5Y26xYQo{*azV-CgpJDQ+CR+DOG|I=stml#BQr_`{oRc#Y1rWN4b%XVq~4J&L}~8UI035csS_943lO6)Gvox)tBU;^GR3L*ESNqA)i@(Dv6bK@`x(r7udvt0hZR|(FK_&`15xKh*I6y>V|5HZdFS$-OqRl#w|&O47w9M&|-sx;Rl{V)*Xo*B$SVGg*UOMgZ!@Zsd$w<f|zQBIzUZYx1Gh{=-Uh_A2vu2Ff-9C#_&+4kxk>FldCg1oEulMOIHU2TzxewUVNAJiKrpAy8Yr219+Amo9D@+mEYi|jni|0O0sye6H2H5Gov_t2g71r;Nwa@>zkjHL%IGBe^Tge;na2@QaYfQalQen*?)|Pj9o}o=`5Y9)g{c~m%c|tS_n{0C8K?yvK3C>G!Aii3aZ;VS5}i8qP`aI^<&>o%{gvj03q8T6<?mb<kP4>Ji<3MZ?{~7K&4|?I#WZ)$rf5rZgwPsO@&#?=tQN7HRTRk8}%}olIqJ58;-qSjv?dnzpUmG4PXBB&x~cKnvJ!^;9cANgwNIR9UO{liNjCwy#v*8MS*XJx-GUNq;YfNMnl=*I3cyM8mWrsRi$;`A(WBW_odoL=uRkF#sSKuVeg={=u=!H0&DqN$orKw7ADyt(m*ofcKhXyVkOrVG0>2Dod}SZn+&h{aPg%<0NPDl#dW(r>;#n|tmKO}nLyf)m)>!~iCi88BKr-7yG~4B9AmY+yM$LtfqTd~Rbk8!Z#Ceh;+XZ9w7B5j-af}d%u`y(DTnjr+Cgm{VL?v`R~70PIlovtCi9M$3yZ8mP`@V{wfT2+_->=0{E=x@Dcj+EliYlCBuBz1vU-+2YN$cuafK00g6paK#vZ^8hZps6%;UmpvblOnA7;r+il}q-g#-UmQua9lX|{z+H5X<X{>szyFt#!<Xu+-l$}9+v2DL`lHONclSdn4fD>q;JK!!2U12?{x)8<Nx7Qwt2WNO2w%gU@Qkpml+_;fkSJ1?U-IM+<F!WL<-!?jMdl}rwduKLWEeI$f#9$IJw(?v<zUU0ZQk<Hf{*bjPjj>lw?Fac==4SitgWgPZkRaCqJ@%=+8!<PBL;T-)UIvK6-O7%sfH+rQakbu-I#vB^6pVhA^J!>KtvzIs{I=NK8B@kGDUe1O~bs2zY`}nV3%l;o^nYI`zRI6M@R<EF^YiR|$pi;}usyfkr@nSJ`R#78f7L_G)rkh~%G=EU&^J)bUR)3!i15GEL%&6qbI;{ajTR`SS$-&>4Zy$-49q_R2fx7eEP#N?KpoBVX3W*2+f!${&l&%!?RZFtlkK$mH_gwRv)iooS6)K%D8@I8!Ur?SGGp*ujaK;q=w^rDST6Ihl&!nxwBElVgP#Yg<*C{a<+0}a~p?#r=j5+xMXa50H;T>RvK_8V~9mid&IRXjIWUwT`A7M3Ce}Pdse_>SD{!RuedyvRt!F1Am@wgYq#Q_#Cw*y;P3L=GItnrOLntpcG)G3_qq>s`|u>XoqZguf!$;tW@yA{LjEKXk1q?UFLP&G}fG|LfH+^p*kYN+!Fli)X*u^$@v$S*4?1k8A-7LHK7+e68i{BcD)^>yTOyBxVzFK6Y&J3S-zdakd1BmZQ6#eq_K2U_0AagQpZN&$)okP~Hi!~DD|h`t?j7}pX5+D1{9(0^V?Z(oozmt1Vf0J6OSznnULq1NoYlZMa2kK15OTBqO^^doWPnz4{h%P~EEw`>AvpVW&q$*)Kj+M#YS4+v`2KKV7;>VT!mHbg?jQ{TZ}CLQJuZ#2$~Ok7Ois2GS|LR&Y9`L$vZgW02OY(|+sYd`0gd<02PvD#2_g%Q{o2@a<eGJ=9>{cnz2WrU_jm2^F8Szi3{L-v1-k4ml$ByuLto&dLn%br0K;E6PFdge%&L~~4?0}I2b`>J|omP<V|5gEpdfFEQV2s3p}1nmhI7SGSTsgavRU3^|Q@oAuUu6ECj9_Bu0*dV}h*nkjL-Bml>gDs8u2?p)2Elv4;U~eXrJZmlC@}ejeyJiX5l+o<SA9h$$>Na}-{SxHok|z0dtb8uxi|@$ze|`He6+#g9sBvyN&{1>Y`$Oje)1E3Qf<8SA9D|MoSjY#v5%^4b5r&y1;Z$udvSr;W<%ZnZwmd!!EC-7!76P_3OYz#=h+YFQ(6uto@H23sT!KH|$xW>08tfhkz%|KIegSy*j|-BvMkx~<Fgj}X!U3drzeXAeO1Z$vMItuCCgUSf!RCFw+d%z(Ac86-leogux$}Av+awqSi6EHUJkP<UhRgTCveqMX4m1-!>_qopTXW?uOiM~Sn6fZIHJ@&%XKh%e?46(3vG}EtsMKgzd<;EComVL^jBhR7j5^EOTGlz|J{>>ewU&yY+7_tI@|1Wl86hEXQgPvNLOK{CET4r`(=%C__WD3xA?cz5rNv@>P~kpqKIFAB(ZW)jGyX5XStTscny^bt+I1`n@E6S47K*p<DV0HYZUaFo)Bd8H9MxyXHTM-z--N*;c(P%I@|2u9l8K|xkV0jDw)N>u;evS6u}%DBa3VN~M?A$*`PSlHid90$4i55*L@E&s14QuHjh?cx;7BB7Z`E+_=!s6UE$=)_H9N~3Ln1s=ZzL}qSh~YNL_&34MARrMIeI7_|AMXO>E^{-e4LV<SZ(O#6Fi=vodl1BCRaI)MVS=IxF=az7T3Vw3R|TR7jD}qVQ^q@4FtV8jI1!G{_$ZE%TQs8V^CDi_Z&nzV=0O(k9gJkY>FK4J5a6>pkoIf9pral=)BDED|I4V8b@SO1FvEV`5SbQS1sTRcs*!rR0vcV6)>RIwIGRVhanv3*#Un*bf`s&n<#Ukpotp?LUT3+f;fm?;WXi|U!)ix|6~O4fY?1w4J8eD+tpvK=c4%dqX%Ry4DW(QtYqPVB#<I0O-hzB4speGa%ZzPrLcx;)w@|}<w=a!NlbmjNxuk}%H1;oLXV}H{IOuJ)}E#!hzsHl{&u`9e1L{+1^x!15+XLeQ1)L0X^)sq$(qQ{H^_3?(awDc^~8$BnUY;^fV)-=v3!>(OF)_7yR*Jx^17l*m?Kq)@V(Dp#b)LxUL>bR@eIA*1PF%?O@fU4*>5+RNw+E-$O|>}s`ZQ#J+t<DV@}q%kfW@)y7UDFZb0%^2v3@-hKk&#sM_o0Y*t}t39T?0Ss-9h+_RoXZL;|WUO#E*CV2hBw1C0-hM~`~0ztvnOEk*FASGG5+OHy1BD+oQzcODS4*~D+!kKM&n;RqqgUm?|qO>(50P5Q2#u4h|M%HzgDg~4zHZDWTs&AK1(|*1&tp{LI4TtfA3Uvr6+|7$IIYAU{!zmONjoz9zcx?PEVDtm01<wRq9T<(NubfZCX)5XX`9EM4DoX$tislpJzD((zT6t%jNXT$6Ex}?UR<ts%TuSquGq>_rtaXt@r;-3#zU1W2Bf$xoJ#B|?K0uBRGPrI|?{MD_Yq_EL5xS;8#;j9v8LU+GV9&c;DwpPd^NZ{PMYQbr`pf;myzt}>2IzL9L=*+m2WF1q2k?1WCIo1T+$~&4$l{8Zl!z)<DIyZZ_MB?h`4#{?4m5^l^iE|m_8}%auvy$a1@tZFcSv?383_tMInP$luWpHbeO>d=Y(s_wS3Mw&;uYnu*Q3&kpcSh(xcC%cxh*rj<66EK^fNYlpm3~yg?Si2)k|k2yN<e=T|~}`X@^5OMh1Orka(hNUCO%Z)WUUos#Sq26G1JY^3^p;ykLw5%5uwQ5{^JzRTsqZALRf5Ezhe?z|{9m!O|f-3?Z<IDIGp(AZ~~~UEI4ZH*JBn&QlC*z7^9;YZ#szUp%G&MPWSvZD&~H#^TAtdd8lrW=vas?A%~Mj3LScVK$(!>Y|agb%uL9d4vKHhJfHTm#9YmuyJ(!a2PD25wyHvg`G>sW?~BrWRn{=hC-ndqjmYXcHojhh~79A!Xwr`Lqc6`-=g^;!!j(ZLXP<ft~Xho3`)j?V)S`n3IFVoZ1`rFH<h<m+^_>{i$TkQ{IrBd2Zg4>PNs|t`9Q^*B-&dyGWeyNnzEIgYBhe?tSh>O?=E5sua5`aSR>Th%WKLWG~tjqd&IqI&PbU$h+L2dfE<DMAE?HQf4TN;_ACihCM{sfc1CvIyzulg`AuC%uB;0H33PAz$ZFUnlO1RY##(_$W{gOxIk`cWeUZwJw4jlfOz+ENdMkjRjyJUf`Mxp6q<gc&+u*EcIq)X}PhVZI?&{(176RSWYnVyoFO?T(7|hs7!lco4ClB7$fU=n+yz80lV=}+#@-UT5j&#CmkrU<*{DnZ>(&$bYScSUM+TKiDJ5*Rb3!7SY!d`0Aq*p&O2KDnSr{@V>&~UfQ=YwY!I>81B#q#^wCaptr1l0>2oF;N@tv&yvudIDEyq5Lzrybq!@L4fMyPJ#nHr8CsYlRr`16|zaYMxfIxo*}34K)3yoDWxp)$7%o;m-3-bJwl;08DwZY^j=OqrW?Yqy}^Q`5f5nK%m8!RQ}zS#IHBm;I57HI~5HNKp$Z$Z^0sb6={-GhS3E}v9_jg(-Bp~m>0#d<gYTv7Cdgm_U7wS6t1v>`tX-9ivC;0VajqlK^!@-0goTff+5gzJ%X*iVGZ1Exb<us=A|k_!gV@JFBq2FN#&4S0bWBQF<h17-#)E5H{!>CxF(wthyPTFz4(y{FzL%5rbM!0N+r6KI>m<97vlZEiAkrv+}O~AfG8)#AwPT%gd9K?m>b)-3fq&{^|bNjNCQwas>-R6N|pl4Ah%|)97rg1jVei(uxeNy;$+kRH*`vJ|GCIjesHI0IiC<(eL~ctu1g)6PAajQs*0+g2MEV9Y_{m%Joa-6yzb=0<M}U8&m5(E46R%>wBKP4AwtMW$UB2#;+eU<jMRex2&J#BToa}q)3n{~3k?Dg%a+a}kP=(2H}0dDxLMUIi`thqSI4;nQa+N)W(a63i(^{b-8%C1x-Ro_mzFJZSqKG&K3MX#Ut~5aVCxK!w2dmh(k@|F32bs0I!@<bU@{pxbpc0)8&P_ouSQNdM2PO2J5%enWYFpnJWsUW8IjouVB~u{O+%YT=IppHyuVS;EP*Spc?tAMvy+PU)dDf-Al!C9;o*^DTpIHfXXm6g_;MhMEx+P{!#Gr@3UFcw4O*#4;r4u|gl&_RqO_3{C`E$u5((#*zB34wGprgr{uWl9gC_u@uI^VB8ZA!Bn-nsX&mM{bKUOQe%9#+AZKo`Q;mk|dZH3+0S~1qTC`>}W)EH0V2vi4f5toixpEghVUg}UM=G0%wnJj^g4{j<$98twUw+vFh3M`mr+aJeS8D6|+Rc3p>Yn3iEwVXX4n{5Blf4B<8Zp93!!i05l1&&K{o`|%Luy=FEo5t;jPPNTnZf}svzhT3rw%u4Z^9E>%&G`fxU{FxIOE?tRFUyi^+nR+v=cySsWrV+dVds;2ioT*fXXL21N5oNyZ{Tib{lQq4`ogX`x+N73DAHLq$_B1C>G~7#Jx4@Y47XLprLXCo!Ja@r;<?rgGK~jh7;){M@*@qMr}?No6vO#-(A%Vt75=_+)NJy+A%<+VBN=8S49zWu^Oo6LHgFey&5ZUcN6Z~zD*(%B0ONeeg<9gpIomg^th-<d*ccdNsjHR#K<FHn@cJJ&!ZmpoZ&p%~6hvz?v&Xq_fS}16xt(45=WMUi`i^J0Oqk5f^&*)39wr3{g#m$d1wLxqu=arDX?BkD0KxH9Tp8dys%S74=+oF?BdlAO-H?pYj$CT~2}y%xhtYbZx3J7h@LsX@R5d{x9`xK!9<+ldMkf&Sq0;bwwl;6P+VL308q^Y{qlfEKq@049sfRMZdw4t=AGBS!xBpTzwKt9ndhYzfk3N}MSamSErBnBb2~dMZ=Cg*db(nANV&lAOv}CNMR6%_UMi`dwMZ^Fy5Da09o3>G|%qV#DBM4xkh^+tZU_a{7iYFztVdGQP(qR1BN_M8f#aI&0P|0cmfuZEYR%pt+6;bAf3=N6mf!Y(?^TUyFzuruqGf!6OFLDT75Y#H$;NOb9g1uagkcstujY(qoeQqYjS2^yee7C|00VQYd>hTg=VVM{Nw(I`%R-FxEMb*aS-v}th-`R;ZTCX`phIL&2%I*E61LlqUMo@%btfV7Zj#;Sm9nd75Xl{3g=_Apc<>H6~Uu=l1y2fQ}@W&<|zBp^Tz~c-{04?cLO&35C*g#Qfn@xn)q$nENaiE+H;DG7Sp{LD^-4s}wiCsY0zTN2A%&0ZgT6A3LT%w!l`0;+5LCuX01=#HPHZfk92DBs`hF`UN%!s&1d<~WR$!v8vEo@CW)BQX%E%KnrhOMF8$#PzrxjH3p7$8v{1A8(O3pUBg{M7<H_XaQc46K$JX3z7me&ACRA%tv$SkTM^z>FMozGH`}Kd3jm<CK8(Qe2-<Y7C<`N;41URXE8wPGp(^C)&cP_hr}wW4^IioFaW+LvlyJ9%h3dy)!5x1L2@zz=`@nOePs21xF|@U+~{|E{e$@`1`}Satv7FjdNB5-L?k9u=G&2GK*GFmK}0lEyGD65aNNQ^-W5sjl-j)(+{owj-)tsnPUkd7e{d5poWpt`n$?EXP`&?OW3@*&@RX43Exkd5?e}0V%-hWdFmBf7`I~QS+jetS(drDB9`Aa_KUGvbr2+s@CGgU_<w?0s{1DHoz|#921xP!6p@@hvCIotMz&`7@S;a=$X+QOVEqeSqAcQ5OXv*a@Pp5mD?wx@kVk-)Vzw;pT0kV+&H_^^a%qxtdk(NLlD-VYG-SXXhUUo5wCqg%ZB!gv6Q^k_KZ>v=r2c)Y2S>z&5zCj&_Nno+FHLcm-S}$6^H-i!-PE(G^wuRP#AQ1$a<xZx>bhtudxgmEA-K?DSSx0!Tkm68!KWX9g&q2Dg)_vd&Mq+C8V=AHdDkt^8i^a`@wqxBl{1<mDU8&c8dJ`+v|l}7EHlQYMKGXH7Vk`*Y?ETT|E0f_gb)L%EC=(hI&%-Xaz$omA<ie*kc)jitl)(ws4rSUwd+QT?J$sJKH>4MEI@%x1gBT9T$3D$G5E?l1{mhRln!1{KAaa6+leM`3swJM+2fnnt5m#dJO{tASklw{X0w;ix#oJZcotdIA@GlTmY{C?S{5!>H&lBTT61j78Y%8M#{m;yT)ZR|BE}(p(pkETT-mca%Dr<m2!t(NupTP|Z`n}<!$3iLkG9po7(Y+}E6AZUpeAD+fJk3&>knzwCO|g?{aVV07@u1!H?{h!OL+r-m}k8&kXi{b^<=9{h@sdIntPAY-C5@pUYY?u5_|T}fmHegcW&4sDLIKTPt?-gM1Hvb%p@T;0ufx=Y{{Yj;_L%JUneO8$aH`g%BF!++e=)&Q5L0Ib-S&yIfu+md>%WzR-qtEc=`*~D{$*7P-#H^zy90Nt8*AG;!8eUJ5xET&ckccU7Ad54EwW!^5ny^v7o}d-TXU{dmDsL*APOkVlaGGQNRnfDjN?$>Y5521j5u}>~JUHEHmEtzp_oWKy@wDr0LX{P0{;qFbqvV3-Wa2AefXeXB=|67tISO*|`8(Ky<0rbIftvvZ#+QS}G@rinny$yHue9xwF=8xv=-k+i^)@wI+^q{CA1eO2n!c*cL8bu!fdR9Yd%{MVzJ?QrP5nF0P&qtntvoR4sE#5|>k+zP-~8KuU7T(tuk2O-7|_pYYj3khFkJFrzE?E@uuAGcoGt@kFSV`kf;#37Y!8xc5zpTpig4-S}yHu?`LEPD`r+y8Gxw;-FOMy~%VX!-2R0vz_^~KN=^*$U>Lqd?6~dtbx#-Hmy^+C<deE-<V&~%F9w=K4h%E@^bwPzqp{{KUFsnB960jzk2qPVW>^>2m*OM^#~F~pQN{i{ha`*Y*Yxub@HcNyB?mtp?LF3E^qD<WSpff3DgsInXA-8DedAFS;8n*;%@16?exP#jRU)mPjeshE5Z%(+AGdvdEfmH3y=u!&dE6XHLtF|<unhd6$;0U3|e3+j$>p)1|fXsn2pSL@>$|JzQD2f(2bKy@zT}T3wz3&9@Ijj1)nkzKau8=C%?nS%Uo_EdnL*$u~{G@=^wt_KT}&vf@eX!0_-k!JWUN9nZYJi^R7uwB89-jw|K5~(w-*@gCf=xlS}@wKBe&@s~<IYqI6JEE7m}X0Ze&K+w)e0&kR7!F*b&22R~;h_7!mN9!{qoEP$E=Cz;yZ<bq{46=rxI(4rdxCc%X#jrZOSpW~_F9AMAkLSZKf_^=dmNH^IObMTH8%+UOtB%FB(o)tOi6x4!0XinRNY<ItmH8u&la)WS`CUVyW(vGDWHJ|q}x)q{ui5&3RL`SMD97niOP@*`E7jfeQ%4_NPXx*vyUIMQofm7*K3MmZ(9IR^EX_7K~0hYQ_*PY=DZRvYJZ7PCXaF}y9iTDPr2<89+!Zw+1c1QbjcqvFZR&*wAmjp90A`vEktT_3o5uVDfxLtsnF@E;S1pYR^jTF<ASLi>!QKgGKCa@N?7mf)nbN=!_F9Cbm#x8w~`Nk=5G$<bubQtze0mdj<ibc^XO|!0A*q`u-jj(p3ME6Ke@UO|!lvF?&nb~N?C!0)66;DF5Fa)5Fw1N@aJv7X7TM_xVdY<8V_A&`ER#WI)eP1+NE4*`IuQW)b&jDK>ncuJb&Ob~Ff0KgG=ThpJHfzuZ62i>{gsQ&nbO02O<33_WagWv$+UO?}$KXVw(>G{IT8{4!<1xxX@Vlq_+Xk_wN`g=lQ8CcPstqR5-~{{pM3sN)CnO#mwMPqv#%N{zK9lT%h5Rc2_F&<b?od7XpQ9kxMMD`FXaH{yfxL;?^A7tFM4=7Qq2FgSdL`cmy1Q&c{@lzq?S}uymwPLI5mskMsTZ<o|1w?#+fyc>I&;5YtR%LUa9JGl>NC*hk5rzA?=xdfujJ{#Kw@IL`R-ei4ZAcuTc?}uy}PsVH1d7hB19%BZvZTAVp#%KF)0XUfP3s`>nrWn=?1eJB%VfBc2i6AWDA}chD_AE18>n3rjcZjp|Y$;*E~7Zweh)<iCkh8`804>iocFj7~h*Ez#%ZUbDCg-5FA+D6{LYGeQZ3RnO2<hyPb@eTZwxC?WE5+%P%YseR6H!=tG);1utD1_H!q@yFe)UIm1`x5I>&*P<3{!>H>ZT2kgVsH7vm@*f}8W>^k`+i+b<~@>9XEq-H{#fZWrFkW=->K(adFC{Rdg4ry2tLwvwkxD-BM+(t%g>;1%;?70RM-a3Cr*4nHmLCxQ$D<7j?yH#&CeDQ}L{f1^cWD!alfKEsfyOu<1$aBzR16nKjyBbp5-rxLU^$UeStawzOq(etf{j=GpGz$IbtwHHfcJpV&)93HGs;?eWq9b;V22r&;cUayetQ;Xaq&f9g@+inonQUzhpAuO%cbI0GagGTPqszq8y)Z@h!8ni2uDsOSDSC9E#cBZ=jWC(asl$E1CFB2>jn?H>mBdw&OXi~WKpJiVA*(S3aH{Seo)WD?ICME6W;<<=hCYxZnT{nN;BtLjVVZX_%(RdU{UhDt;s(QZ%g9k(JP>({)&c^g;jp0+#DMsG2+pNU7=SkssD$RjUl67(Forv9|K{RBs+_=H(|jT?*E~krg-gl|LS*gZ#gI}bUEuLnm#azR;=lv8CN5JK6)6~HOiWgfMJEvqz7n_9ds#@kyQpdj`qAC8b<8MHgZpqOqw9n4X=xA}XO;nscNoqZ({A`o@(^A$UkhWB*n(9mp_{a7>DplY5UPnqMDl7@_@o|VoX@ox$245+$JiJ2Cm=!<dn_DzebOt!?n$79(hH%&d3l4Q-)$l9rn|2vlV^I21Ixl9AIs`4O{d91*r3%YL(b5HXdY@gY@NP2?`gr(wqgxpU;aZEeW0L6tOITs`=bpG4T^mSgN;_0<s*EMX(xIw!0!x!KoY8?H*?Bh7*t<!mFY35xGVrgL9G+g-zao?>pi(9LnYg?s(^88IsGf=Xd@;OX0{rm!I+tZQG>M8bXAXNipnyKSxq;*KumeJ!sxE#-mIscWr5UU)j`V(AX7nlNHv{=A<7sjY}E%*4+SR)69!7=-wrfiqUcLsV;jLX$?cg2{}~xafRmcrQz?@&v0}Q6i2xJv<e0T5)hc0*V8LVzyp4vyiieYmx=SUN+|Lm8F^w`K+K0r{>%95OJv0(8eTVylJ1U-pXAiAPuqY?io(U~^kQ=bUDCA!+=qq46RA(L6%FhEk&W3?7y*4@?Dx<tp7yGx$7yLqFrAl=ErJ;<T?B3X>sYs7-TG;b9Jjr2jMVSC1y0|wH3<d|+%o%PDG?y!sg+IWin}0b@@GFDsH^||SY}Q4!$$03QJiZgB-wj@eG{7C`2+7p)yfrTHN%9qbVuqer89e`91}`z+iNJ;_C~|Xe26dnl3fc*=LnM?(p4~|-X0<7V87_^jl*kJAhr*{_QUCUsObF0)QDiwrv~X3uMQfO332GsP(m7#wG77{wN!UHY-{|~>Mi=A!v(KMyWfk)3?Un?3kEXogChV02kqgEE-cY`XDgX>g0FB{K=b@}&%cwzKlNeV)D@G&<vh)j%EAOdQL_@PZ3OtF>|8IoY-H||}XPXqog@>%6dfv`MEIbmA|2%*JaBK=U-&U2roB69dK1<hg?OW4_(6*y+g=jdMCH(V{(oVb%Yu3V5i)uqXjh3|Q_q1<Fv-K-D^o(1Hi@ma}mtDaFeq8fN@OX-cz^_fUtSpd9tx6%qB{WK*L1J-J&92_-BDv^N8r5$ef{`}{9y>1nUJar$xolt<<I4CXw=t$jMWA#vjvStsOTRtB8q2NmXe*Lja8twbCk)OQ3d<e&E*11jZX1I|o4WE9BNj9E%t0rBakW;*>BG;6i}>rg*GXpRKa&_g-u(c^q6iHy98gh^ABnZ3)OL)hs9qv!DssM;#}QPaq>>%(!e9Y>gDsJ5x6X5C)d`5SU`ym#kZk%MA|HroTIy>PI-<zogj@7V(Ni2kjJwW`FCdZaqjH|PMe}nW$4vxMs!4WS-W{Rc7(Aou_MnEd1yQ2&Z0+_e=M=S(!GwVN4Na`Nq*JY67%52+PnrU&1O(8X&<i5sy~B6M@62_vi*Q&_ng5u?7NfAxcsh=+Mc^IsO?c1(G$fc6av6bTc1X-J3ev1x8u2c@b%N|9#QUP#c$KjpadWKnlqTn8N#{h2YRJKi6Si9?4GNsqj`j-bS%;;ioZBU8KHQ4K<s2<aGJz>H5+Ry*NaurO|0p_qaWV#vm8|aKz3Zk&b%Ffgg9)e7$T86qVaNdh%8`JcGsUsu9KAUr*cv0z?V&~%8o2Njo_a+_XI$YU2Cq6hjL<knAa9VR@aVl6mb7_zP5WSD@c8frqditR=F{Y%{67PMhb-1&l4(x(;RlO>R^L^aw(+x3RSs3bFiIpKHqqP{K}#Ak3d9PfF3K#`$o`!ig6-CHrAPPboPJEq>3!mb1|yRw^G04hh>qIGykv+(zOH`=DZ*WrIXwYmI>P62al1)3BN~owDkjl9Ng-hg|Cu#y8wmU8E<`|mf^=0(AK&gKNx11m+xU^^IwF&v{o<wnh7vTY6lf#yu0*?VLJtd(VZyi@XIVylZjz+GkK00!RHio;awmD_LtmpnM7IxLz(;nrdVbxE^WIf)424Pg2QWeFhT9srw(67bB&*dbO0`r$GN~a5?xo~ZIMnI}SJ8*jlu9ew%*hW95MjPvVR=f`t6>)qO-w<c#T88;bNaX~2`okw(&a2$sOT-})eOd6OdxTR$qU4mF%GBh^88kBXNhh#*ey|=LgvpoVgDM;Pn$J3sY`-KDZL;bzKpHTB>_N-YyCiC?&3%PkUekcuseE~>>}x$8A3JbYZ)QsV-xiM4-tu1xfdh^1h%>wMToVoz}l3IZJOO1)I_6_%)flWS(@}XDqLkry{il4b3mF(X4_b$4nUBd>$JJ-$nv0*(WKgd{YR;WPOIKoX13SF_x-Wt%>;OG<{_7aVfaE+UmDBV;4?YPT?lW1!~~r-)w>BcyM;0AY060ycY9$mJC!m);9Z`f41wH@O&Y;9JAEhtGa%ScROmJPg#@OZlpAh!cO?8uU<D66+>C6nW(gP6vPkd2$vM>ndlFu<Nd{^|@SY&45>w<*r-^Az%K7+qM@-3kLeX3jeU%JDw*^J%4PR?e@0wu!7f?xd6$W?;m(j45TumVjP&H=huG}}blegqrOnoOhDZzuM7b(vYmRat5#}5U^CJ30n@XZWz!)j3@eZ!G00EsBzmH*g_-SH%IN)yU1QTf^-9uQa|mQqtGZU|5%LbMO>&&pYL$EEGN7t}w&IvyQ*W!Sn#22+=9Mu9!V2&1?0Ni1GoDB!VK@Y%DkSk##If<@{<&{QEY|2?QMckcrT=7cU!xn^JQ?#ATUDn%!-L6u<1Ke!6RG%I8gwZn?0`*`gxxk!;UB<eC6Ab3#4yc1RU0NYX>%*vsHw}O3pR9)0O^<=UukZg}VGMhCev=hp${aGfevgLyW)uL?4RY{nc+aInd5_^#@lC1i8WRMD%<Si3GuZt;hfC$3QgcIi-?h0@ss_GPo#wb{|F^a=QdOhx9;D`{STa_J%xH_5)5PBRU^M%H@gu;@Vg+}Y_0`XCs$yr`w?RBqazO?MnxVej}P-5B*V~xUVVY#FO5d7^T$wmM9e}a~zPOg0)DKWC*Ic9M_eGe7*luugFSwOkTtdpeYQ+EJn=;b|y;nA10P#sd)!U(Fd3g59*%Eop<Cgk;fP#5UR{%k-*gqdex@u5HtzdT*j%%?8(k6J?LLr+3|{?^ImkCFz_dj;dd)Jj>JioV+!vR2=_4-k+lg;yL3zMd{V0J`EZ%NYpR@ut`eg{&BO$TYnZwQCRsmuJQvKYnO4OBMJMHHU5a@X~_*rO!=TaGW!a=5y&XNeW=#JbhnZgy!*?cD4^1KAUhRL4K6D9`0TWfoucnWL=z4(jV0XAU^#9_tmJqI8L~GIXh>_fePxj`KT$UDhB#F9k{XrzH3(WWkJYZW4uR{vy1hI4Pz>OYMg_pYZy&H4mjcJEvUZFbdDlQCohO}!#H)HuC+nw;~ydP+?UzHj@Q<7fTkq-8A;Gl#Ln2VP;qF2DA}lx(TcWW)g+0yqVz>grJUXv{|dOciWI5(2JH8>EU?#d^!urH;wnhvgwU~cY9nhGB2SW@8RSJbQA56wVen@Cj8p}peVc5COvg$EKM)wSEEchtTM3<{$z#k`$;twz=GNdbpd55)I+1f?56b;)jML6LomAa*sF6$0SfRV16S_pOT$H>D8pPEa&LSazwtu@FaM`I0k-S2vey=MbLU0;wwsZ$O^oNfRxt5LoM5f+V{n>@?vHrM>iSUmH7$e8_?o)k)r}ecjq00qT&eA&NR{Cba#wHVQRR!;+uJj)A@w@qp{>;0#5Q?;lG_wmbxe^j-j7MOj91WWld>xjvJA*^7AF{WGAp0g@ib3jDgba0;qDYulA0NtNkGQJx58{1VcgAuunvjCM`u+@symjS$r14i2lC+{W#NukeBD4dP4v%jx!elZHoFqPZ`7b4tFhSwwRWR<62?MlDFd7(J91?zy0R|}%h-1h(w|^;>8FBOw>?0$q9fgWZ@?L~USjSmA12<=(M^st<L_^#kc@M^;rj;^f>WYWsha|RX%L;dPL!&=l|9J9jbc-j;!tUy}<Fb`jPj=n$>v6zWrA*kN$RWaDmyZox0=+*!h3`#ankmT}>oGlL>F8!W{x07$nM}8P85|WlR#&opUpkZN7_4kWa^G1**+=#b8tq{sG2H{Hcl!k4G!P|wHP;S9b8h*G0zFJFiToxpr-e%ju#h%8sF4CI;wfld8&eUV_afl-{cEitiwYK`lashJtHxq0W&UVzNq|yre3;K5#UI^W4Ywc|6X^rzzo>^MrACKP^tRL`HfdWT&E<9{Mq+PEVthT{mI%_^_JySmZ7}8Tw%i=x!rDxhz4W5@)|VZuIth%TbAe%~pic?U*$258Tv>zB60YTZoNI=QdC&#1p%5e0|Jg}LYMU8Z{+y}H2NC2?G@TXKZ0_=Ro$@yQ5F2dzF2{|CW(cD1PDhSCB$3h8m|bDiMaNMgSvQPM&-J)ZE9`03jI*jIT@y=9x2=UJ&IE{LtGZf=UaF82YdAQz)#eY7s`w~~X*UtGD`RU^!1gx#zfYhOmYAyW6$6?@b`OX$QE`20Q=3(Tk!wQ2Z^jouSLRl51Q6gc{VuQc?ul1Kkmj(6Ue<>DU>>rEmFvkm>s(2zCu_qkWYd#{C^fY`=)^e3g+b>!1?22`HHco;JCgAzTjmlOk(F+K`mX0TaoV*CiV^S1dfZ1RK5E8PCg>c<mC?0<W-5%jT2A`WvEaW8g@4z9kx$W<dg~sly*D|S1>sY6W#W)R&>E7wZEih44Kdh?oQ5U`5f>zQ;R*R^-x7P7Gxjz*4Huv%Tr5(}+kKC0T(Vh0pm)C60%vhfDpIn_QwzX?q45*iMHK#`Fe&Cm#Q;;jY=!S3gZoJrYPPXDm9-|tGN`l66B|OZzPt<6;cm0?RP?uC*|t{CRwV#qi$t@adLGtsSe17h;K~|}@KG(hK|yvvJv*Tmqe9jH%+xn5zNH9Zu5^*Rs!@%|cvF_=yt90m<NFLg7Eu<fYIvDaKfG)!;bmUIYn)}eshQ=`G&X8meP{sR1#bl7&pqX(TRN+H4l;U(xVRRaJj@B{8uol<6^Gc##{uRTh;5!KLn_i&8;IQRW%c}`DZ1JGZz9d|(cLUE#szl4JwT|=U9eo7^Tu^S7*{k17S~F1W`l`qY`-F|F&Iu1T#2v1HPQfFoevQtfo0*O+4{gBmnpQnHFE_@jQkztu=-e@{$ikf_DJ6Uby)^f`^zfY@p!z)iz;lTVgx6zYEH>&imw`+3So+jFJ16z6%Ck)hs}~Tv)^Kv#`@ELS{Af|uq0m!&68)u4Mk^qGqDGIg&^q1JeRGfAk?9kEg-#*dcxm0oe&_zH<sbL`al(|=)q$}aZBDi*nQ`+TJY2a1;t&zz_<j&$40Tu750r~(duX>g#D}c8Le+|c2T^EsSmL+3Tk%<_+@_|TZkT??J*@(K8;wyynq2(@$>yL@G*9CB-l+%{cQR69+F5OgFa_a*b*0CeWdYI$N&uihNl0)2s*uVjDW7qE>?UPu;b1jHbnRpfP^zLu?6{1H|^Jpz^V*wwQ1O%|Arqyx+gT=3uI)j`C3WnsCyn@h74?pw`bzwVU&O=ngw8Y{=0t9QMxR)hrJEOrHH+eMoBeRLzwb1lc$%wGXx(^UsF?F|D2eS{O*ttqKq~?$aUIec@#VL>ZiaEw26y1%^*`#m-D60b80eq>`I$MOy97gex(SUPt(rLN=*RrVuufY+zsKVoji>+T&vn<98F)Q!c$FXBryBnoVW7q88v|=%S2!-*cc@)3Du!K3Et1>komG<IuYL53Ga9w5*Rt4eeU3X-GtTT6<~zJAp&o$m9H3fJjbocuNH<3MtGC?D2aX#ZN`2LIWfLJ5i0pUS}4Sb&f-JhZoXy$kPdwnp6P{^tmj0w+|9c&A)~#>@hHm5XF^bTU=-29hb(F+Xhs7wg&t?ykJ@DfJg?K8Z75Wh1A-yFFv~W?w0xub{mq*^#JU#{QwW-LB3c0O4!6G|0~0<7z6jZ?&L*66RNMs?xekG52@9x3U=>tD+ofEdSJA@yI@R`});gs{77KlCnkWl;P6sftDV0`w7%1@QU>zcr$}{gH>PNIVBn#czkp!X*01Zith)Gxw_ytLif;@u9sBe|4Odh0s<PRwN!^gYg8@VkYRYLFkzKj-Pkl&UCh2ViBzGVBn8gt2AC05A2d>>-8wo*c(WCq!hZLPO>cqNlC`lYk5;YYXQmghw!EV@hy!o${SAEUaiF`1x|W@3Ua^6R2KB2<FE54=Mw$uW?05dCC?4Ky)X<MnlFYZR`xeIyPu=ug``aTxzqLBL;_Bf_iWd9e8(3-PK+qB@JGK)x4u(vrC9{qpAlCGgqNh9Qe#$|b<x0g7=Tg4TkL_qzk8q>Rp_!nuuCzS>U6-d5S<c^)SZi%DR>|AIKXkx!gRnBX?i6!)_74PwuL+^n%rEjC>!VvnZvZ@!9SsqI8GSMrrdQ&o&zX%(UrerPSEq@3j*y;Oo$FLea{oFdy5D-jnpBNix5K~tYA`4^6=>Wn!ZyEkm!5zDpFV5f%lllhO2EsE_9I~4$sp{s2l$<X>9SRD5~1Vi}h-+g414B&oh1$<kA#UfYE&_x+M7k(hx8~lJpFGK%S0IOtYRu^kKWe;hk(cM;kIL|H*OtG7I4|5?RHroF|#AERW6R(klo+1X?q4EG6%0?95rBkP7(&jR)Az>|3<z;@z!_j@P0GIzz$um{rRNRsAZEnlbJfnWhJh+->F;H-)W!-yNEBo4VqV(>XdHx%}yIHBj8bw7T%Cj#Ygcw=NHat>MEx;-qZo9^di}5?Rk>M;>G4c!K8QGy~>wvoFUSlBFW*tfm1a4e4KM^(igISdYTlk$F1doE7TiYqYj&@DR1pu}Gy3`A8{Yd12F80D#;?f=uypTumCZ$ApHe-6t(#a@jF;=WuQcOA3iXhGrAm^qb54-!TMt$)$b~d32jQPic;<6#0HdHS#;o1TZ0B6UKZVtr1_vbIJrjf=L!JvBC>yN-mL^AhU^0-OpXJDYN8>qs6X+c<{_GCU>w@O1)xaBCa@<t#V_L%3x0-0U7SeoFP%+8?$EpBVWRb=ARpul->33yBl-8jLxbL~u|-2>v2z}{Owr@lx&7C*e>EZlAyPF0CNk2#z+$#tPECyR|axUzNjDD=j|7Q7~-8q-R+o{v=e0ix}i(ncdw|Im1W&kfD9Vep<XqJ^sxHA9C>Ix9?PA`i5;JGxnkO!aEau{doCAGW=RVgLaIm(Jd8t{PBsrY-{^PZJxoapwY%aq&wJRK)^YqK(YJx&yyCMy`8^!EVxstzXHQ`5r_8dx(;vP=rNCx^nCcS99=n4=|KYkdNaBVxsdrtDgBQc;jiPCjueT;QGLkeJC+A69k81r;2dsZ7dt4$NUOlnh9DnQAcpQ!vx!1TabAv+L8#@TlY=&mtYdFU&$n%zDy#<DF$%ltsR&`lMy%1sf;Lk8pkBAKBa$S9@BjphZVMZc_}|KG;1vP$y+jlp-0fKjlyGSx@{xby|JTrK77<!j39>QL3hi8iCzGg82SH2#Mg%zs0(A^dudc>W0>WzuO1yjlXqL2^<Mv4c6M)!UAfC8A$wyyZ4SdZM_?Pigtd$6Ij~_HwJ#A}ePehUe9+3=crDJT0bdfy9kKo7j;05j=bRo4xm61`mignGoq=t1<hPj-n;T-FIU&!<4fG0zj;kgSEkVlkgkxMR#<h(cGs#FKKC})!s|fwxb39y_X(IZ<ZB{|4b6hO`!}!!qw3RoR;vI!GdEO!CK`T^jjFkbATmiZgCZVCw2n?ZgVo~1|A!nMNqCU*#O}mW)hT{wMw}iJ^XIiuhsQ0x74FKj(^?KUaZ8;K;oQiai2;9Nxj$HAC0XDzO7w4i-2#xA*(}}`g<o}!cSNeeIfwmeMG6h#%{%o*!@JBg)3b-HmFj=qhS$tjp(oeqyP%g~x={un#!DeJpY3V@lpp1BkfHh(8@l)LCG^(m7NQ6o~jtCP3j)<UO-4yyDUf1&=pj9mtVF2Wa3G#1{sO@B(vW;Xi{c#GH(2LYKH=ckX+frK0{u8G7KSo|jFldWXC@Yz>bimqx+UQIL1)?_UF$URRDnwb|nS@>Ihe>RXMb~|P?hrx3tQU`bW7SfQ^bJ80lgfc>f96<K99eUWyIDRnV)7frhbg6cT>0ZK<PGAOxia9NwK^GiP5z9%WJQ`tm&}@t-YR*o>ydy^nPf(3PtX@&MPiX$2qncC(^Ni8urwU0IS8*j*T&+`HTjD2h&Q>baMHR_sSJ*7FtD%@{|gv?5ZVH8JlE5D%IxEyW^rHThH{CY3>VBZp+wT5wVCSsH4pUDjKUlt&W^-{G+aZUMGpw2{EDm|VXkbsEt$EBPB>yj46DC>=d@*PR;(xL&}+T_vfD`PL+C^cAaV;*!BxdJloG4tn}6wg1B1UJ=cKf{Y0==;!8cNRAk-(Z$$*0)p5D6x$T8UrRW2DL>_P!t3LNu4c+^*1@n}p7^(CA+XWc0(@?X4hOVD$S$5FcL7ybLSJPiF;g}b1}P7OF<6$y~q>!yY(Cs~Z1(#gq(o%X?X)!DhZP9_QB`oYYE0~g~U-T(kOQY06{KEl4r0sS_5tI-i0=_z^%H5Dcd{|$+3;yR3PP7|yeLP$4&PQMmacKL=tG&@&-;>e-93s45ltV0C;{>wXF(NuvD2q9y9VhA$gk;U7USr%81aA}M{9QBV&2L#twOQ8gnIZ!4eiO<CFtvFI_a-29?;2BSf6szu^&1(RZrj+IqBRgJo{rea~V&X!^JtBm1`&juyHg`~;FU#aR-HZ(s9SJ}`zzR8VYeWw0Ixig~?4H?g6mpXJBD?FI>3B++{bHjrRQm!_s;>sZuq->#`FLS|8l6ueZKLj_cLIo9mX<|4zy5zgO3rMiiwu>?T4@2TQYqh-_)Ms*2x7P0vTU?xmQ6(+QE%VXmI20zbP{D1gU-$k-$5%((rBmQ*OwMnb!zAYzZwJpC&R+8deVXUcv3?qXCVVQDeDW)vZmfHFOYchfjFN@TW~($Fuy{jqJXgU00!Va{1Js1V`<QQFX_epG2^<Z(y-2J2;%dn9tLG+2j}tuP;!vLxn0G-c@}pbn4NF}3o4!R7QR2ejVRgTW1O1Y%1OIG&bMI{p0pLfB*C2opn3Y;x=qQ~gNS35FLf7@JzuC<{%DY14Ph|$*I^!(4^o#nf-CNCH%0$>2N#+)IlbUPOPU+m3x;e)zU{F9qR}HwOmiKrRsxtGkfztKi0LuI`ZiO9x_5fvp>HQg^B>Md;i7@Mtz~VNV*s`VpuT7l&|S;ae+Cjubj+4@-YrPjoo~FL^04zD&}L2P$n@>S`=<=zE)w;^0x(K1t>yYf&Ksa1BnJ4bErFRwAHR#pk9+T%EUj0==hA-YJeF*nNT42Ol<<w+{ePy_z!UM6HPmh(R!tF1DSC&T<Mdk9`kT`6w_o21aq%D99ztc)pK@zu)=OY#ugdqXktR*x8uq6%EI6O1I7S6QfZW<hT?!9~1pw<kD2V5lH?ABg%DL%&;meBQf+O3d$@w;RcO>Mm>}ll21Iwi~nkc4&UUS_WqOQ(VfqYk=lS<`oJFGP6Y8@J3q)E@9V5H@(kL^Z4iKUeJ51+)kxf&@BVmOrx%{i_&l3mC$J4qKM^8-Z#aGe7Um>dfKXC_(N%z>**7z-w<(w|Q1akJV&4Y#UWzP3dXT#rKC%J97?I4gwWcS;;+TLFik4~VN)b&w6^XJlLw!sJjiNWD-VUpfzVr!z{!Xo41h;b3ZJl%NWPv2obk!{J&hSmN{lZQ&)N$Px$pFovTE_5rAAkSy539H9rWm#(Z4<aAW^O^1|e^Lad0VDnwvDWo4@JuZoZP(d<?@Y-^kCvxn!QBD09(lP~)Y=Lkzd@!ltwZ<zbNEh@->ojw=@1+Q*-iE@~bKH{4wi`i%4oWO40qOWi0y)<k^J8&@LSSRpl5iJ;7A6mP6cH2W%(3nuBw9R5HT|)!cuu27U~E6)c;q^tXWUR9#=oVhygC6*(~MX!c&#?+JG}o+ex{kl2PB*=GV>Nv_h(L3#lINA`b<{0gK{4HxKy2&qQ;UADhVnGu>F~ji7=>Tm29q&WCt^X>sKfRtQC(^i;$O?#Is(jnSMv>t=%$33~IN2bROSlQ~>fX`xE`>-hjr-(L^o<o;<3%qf#K?e*?F6Gjr{om$A)x4wm7{czt{RN>gwZ(8RhjS+{R?Sa07-3_zKcA-&ykbVXJ{wu*_p5tvIu9&)A$90EP@b4=};irrV#os}0dK_vVxe$O0nhcghFx0<L4jzr$utaikoJHK8_LNZ5=p(xy#y9U2%J~VrkYlsStX=D=sndPkgT_A#L<@M=a#xgil`3_u&e{ex*4U-{2ImY7Yp8(w`U$vQfGD`prNNcw`D^Tkt>vgs+iiJL^Pzy1)zyCNH)DNU6#A#I98dm<td_qv&f-#JR{1*uAp`_f2cIq;F|M^VURG2H{ehjd_<Sru)N9b9Smjat{g}WRMM6ZJ94Zq4N7H+Rb-|tp65?=fE-134K#AEG19G2+0b&54qBGL22nlM^)A{MLZ^=&mWmQXMwH9L#W3f`v#k>^PnUl0?wDM_!hmJ|hJ6I2kCo&4i8bYvbI3f{$zCW@WL-dd^V6=f8bTQ!ss_E!raeTbv4Dl|5vyi}p=mVhYcy#%w?6Mw^yB}foXov>33L2sN$MVEQtjQKU-PXERk!v)L_7AHUQouH91kYCX6iII3w)U4S*wB7AfOTK?d{v<#K_rGsRr!*P5g!MyPVlwV#A(_wy5WoRbS)uw11<~uO|CeG`9a&)JeL|Rfs9}^l#g)+d|0c3aIx!*mXc3mS`E~I!L66e6lYQ+#L&SJPQ9^GcN$@&!{}W*QJ}fxt)et{g;GCHBjm}X|b>Onr?U{(VB6c1R5~~Y#Tc2tgImhuy4AA*VX0%bz6MT>ul1KS|&<&-GvP?1%C5IlqB7$uVwf`5!`o6YFy`0#n1VsefKg{W+Pu#?Se<LyDrShSUo$yHY;1cjx%yaUUqxs^{<$Q4v{_JY&*@T21c^0(w^|Rn-pfD;MJX_*R(A@=TiD+Gv{HoQ@Nr|wbw#-{pRLquG^duH*?%EUkcA0>jamRNn(1*l|_ta@6`;vX(9AHC|*{E1YZi~G$Qjp2UQ2L3?0J$z}*eCB5DzoBTgfb&7OJg4194!u!!F>*Zed)HRMTg<4@*gBU^%n#pFw}?~Ic$ULKjos<jH#=o^-8M+=QLn5yhQ`dFntfUb@fC$VK41OoAeo)F}F<#q0)L`V!P(Hb}sfD&SlHn5Qgp3t^Q5BE{f=lWfq|AhwX)g3=YD>0N~=}k^9%4ZV0i{ffHr>(Fh@oegig>jGl-?Lm_CRm#99MLpH;YI5fFYo6PkW-X^dEzc?<A7WIEJce;+z!<2T100q@DAbdtyA}0N-{f&^%_f~EW>g4u>NYaLWpFZ!ZO((x<9Z)mMiRz%NS;*GoZN@EDE7MXwm6azaLWy7jpxhn_(t@fUJLOA`LhC(moG+k~4OE?;Cp67YN|T1s5D#0}1W;JvYSsZ_W-No~%c3v>Dluj1wB@M1oG4X$qMZ2i{}qjtc@*T}c^54g3?@1BPSkiIg-pxV^uA7IwI*3dbh+lwsL-HGfd!1le%1?k4<HKXF5q0rnR-2}A8vtOu}Uj_k$b00ckem4VrTHYH$eTs?9wf5>O7V%_6<t?!5aaeg)f~AVG^{{=8zueU6_&q?`qioQvWrlr*2!FeRA8(=~*MX8SiC+ACK3kz{M8;T_}+R2Eb4%b|^q%#4H%rAclL^?GY4QjZ8{Sh{=fg{Y^Hm6qm8V40SA71xKNQ0WxUg13+N>N89|2>M79LH{^|gQ~`T5m^oT-RUEZe7}ZT46aJek>!s^8GHhgTP=c8j{S{e7L!MGM+~PE#NmTTnT2|9S>nP9DTD84I`>@5EBlr9vxy4HTZ0!l>g`ZKSc@oM~Jq&F1w5~d6aFW91@#R*J;r51w{8}5tR;JQ8SEMdk?_9ui8Lu5N;JA%m0ekEQNE2O7KrggePa9iE*w>BEK}0|Ht4RGT&U%#$=#X^GG0|WJVYaO$ClBK%M8=_uRhZgatQmRW%#&Xt#jZck-kt}`JBaIu;{+%wq#Fn9ZVpGd*OQ8lJK`TdMlg!3A6-3IVQ%t^2V($e-RW5k^rtD6VDAsvJefy;K#P4I@=8BJpeW1<hWxpZS4#x*)LJ1xiHK7JdZoqX7j!Idp|);WB8xLRO~S90Z?X~TM!(tI0eq^)Z|<L#E~{Jf71ZEsUV&Nu-l({_2|VX=sQ1=?s1+#C{Fblg34j@HWM-V$eomML=0s@fJ~Jd2Tx%;1M(>wUp6Q0WY}DY`@N0aE#ue(F+;ujUL`Jf~{+$a1x;A1ks)WLbZ>y9{&?;4CXeeMiU%k)~kJz+M-?%~<Bo<~f1H!%k<2eeWWUuS77Gm*NHLIMsYn-?3u+>$Z!$V^Ee?G`VLK#MeZ}DEdBq!<P7`ASck-JCe$ag89X(E0rdIST8i7;cG#&9*O_VQ)5d=qcTmX^Acw|+<rQw9QjeA%f?>+!jTITV;_cYrhj0zQ}|LUq)cvV3kdi~RhppBo}rmEYy~Ty;R<;DI&4ENZbS+a#~Gu<h|{>l?)Hjq`1CLmi|VoDl;&%OsvHQep1Mlk~PvBoCjg^wKsxNUkSM&s3{*>MBR<S49E)|NX-2nDt1zwxXC+q-B6RL;#fsTT(nVA(!Mz4VnTNBmnq!v&5wh;e<9pAG*y&jE}j40#ueJLU6xQg1<vSfi8tBP3q^Wh+5Ym^<!aE?1Tgm*L?zPWb9qYBwuPmp-=u>H3Kxc*)zO<==tsW$@r>JS~{_E@51or5PWYU+C8DTsilia(Q*nz7UEbhR&?bG)&DvO3VeWCa4DQt#0a?{>fEWik}oe!zqNt_i^K$odAdsyk0@Ul?in;2HN0H5Fm}Hd6xMB{`~BLRcPL(#uYpH=$Y9&!pERwf0usw_cGVUfB%=!lnL7P$wEf}4&`9oDoee||`RN6{@?7U>cea-j8x=5u0fxje5m%0=jFSSl*r<oKtAZybei<(jy!A%KjcLxOSJAgB@bWJW@Rt2}@JvHdldJwi&hB6hv!ZV>HqtVK(fT(@;YOzOR}=Yh%keOG0Iut)okldH!&*kh*=7!bZm~TsJlnu=Sv@&U2RbghDnv9^jA&^2wrl_)KC{+jglewfbc183U*gOpFh?ie!3{aN>TFO+O1kkFPzmR)d`g4a_J~6c3Ze<N-});67&4;taKyfzZ(OEO(cojf7bQwQA13fmaxE-g2K)O4NmthXkU>-N+V{9xwtcc%?I~$rQ>aH4mO6C8On<3dC625^H0HLqaB0QdC6t$(zY++&_B$tQgUHrdzu$=damv)ySq3c#+l+O4n>EC(pNF72JHeFmg=2T1#+Y&w{Kc<$>cvqpCraY%IG7D2SFuB<6)X?Mfx#QyNH30#zGIT#97mU}>FKhfGf$i%{cU-&^aokN^U3fh!hmR(XaO#c?gV4q^!LNBKgJGMI93}mm0s~`?x(?XZa%FT)*Vzv9Esl^fX_X^4m_*#G{kR(40Y|QT}9P9CD2XvmBfv%?L<pGXDpDzSLvNC-dH8Xf}BADAoqAcor9tw*l9cA^=dS%?AoGGg%z{{L&J8cagmf69qY^u+8jzps{AhuO(@tHj~URI;dZD%27<5h4JAW=LuyiOdLzld?@sAtGWjoUE|j!qfJemp2x$P)gNc(7FtH?xdD^unA(WPY%1El&jY61IGtIiaHW(7^dCrrmsf%@@R0L~JpWs0RV`@w7o8*JoiP5>JSpIVOsW=A6i}ySmm}b0L!{OL^$cQMmucH7%;!=H1Nc>QfIS9Z4RU;sV{k_*b1vn-M@EsQ5NOfThHu9Z>@p3b20z2qxp!6lUz(Gphe{O=`Hr3ggM3DoaguSzoUc&l>RDr~xTLMn@b-Xpwf~>AJrgoVWM{-&Cd`p+%U2;!qU%%W!7Mfw!XI-N7fG&T^h|J$F5_Z7SqK`HLs%we<x`x*nUHY^v<Vkjxds91(!Rb>a2(Ln0`!Dek70BNXGRLhjGRK}2n|E|V-e>T3YYfvU!|jl_q|jRx-Nh6oqImD!bf8Tk0yfV#1m?}6x!8^v`)@)3Abbn$kX96AJ@8=AiWuBaI5{Iz;;4M9>N@_hJ-j{}(K^wxMcCwkF|{na3k4~LwhuC5pkOktIVVm9Z_3j}bOZqx>~2Bv$n%ppP0<(@9H!gSnMU1ug@ig(+fb^R`$aF$rc4B5Dhvcs=eIpZg^0XK4s&Zu6mq$}z!hB;t^!1^>8TV>!v}V&<UzS=SWVMXgZQMFAB%{F%5yzp_pUE1Rf>31#$LuvgCf(jz`|;&LQr|%4-YE@fwBu|PcFFI+RC#Iy?B~FC`wJ^YYm;gYs^rMbuO~<Ly9=0lZO&ndTwQzAD(GDw=!Mo7vqc;A`p*^rL~^B6|mB&si3=+l~03qBM;ALvYV}zvJ7Z$utgX_W3x+~li&(5f=fp7kHC@&DiO9IQ1OYvQZk#0RN(U-3RfeRpP4KcOd*Wyj`DbC6R}JD<JAj{??x{+xUeyNudqeOlG^oHQ44ffw<=JhrIdi52K#icMN@JwAVsOPx>$qUmp%Sn5PK_kCiWBkaOp**KC){Lv`UboMTAvr6erE6kM<a18fj`wx-EvfH5lP{%(7GVt`F+xQ>|->y|dWtbWN4|z)8V^NcmzWE~&$*7cN-PJq~AY#UU9YJ3-31LZW6M`>RkE_o+jR(od$On}fl>Yy=kB1D8F+)I3s$HhPCYe>b6soZLzWV!gkMqghA$#=fB)Z2JMLPqYM**EJnbhM6hJN53-$EnU$<+8ZL5PIJ-1KGh0d$pJ9VXy3xDo?#c^#{V7z2NO8zOUjYtb#l8=0b<AWN5ywFe6|=fbG)emMSACDyh{NY2G7e0Y(_AsKYoafgJwQ)FQ|ghFjdyCasdYZi{u$sY;ivg`V57g$F&xq@;)Pkiq)){2m>0~*95H+!)p!1#;SIhrJ=XPSj{-;r~}c&2Tx)JQ}$yX{|Q+KXyE0d@Pt~B0gT*7$(PvzoBOzGKJn<f@Bn{z#09PD93~n7xIAzl7$Ej{NL^OG<0znjmNXLbhc?0;WFnA1V`d*}S-Uy=XXbqu7xP?(dl7_Qazb6_ln<~;2Ap%Zq)C8b_$zu_IF)9)lzpq{3Gq*o4?zYw2Q`s9HFwuqinW0^98uL~*Br~g>MCnj|0*0y{W`Xo)$L#Pg$9L<oo4b?obJ{yOYRbZgN|-fi|#?jBZ02bh|u4CjSN^#qCrVn8kuA2Jk+BmO%6VwZ#ASyaSXfSmJgZ^yNM)A+Irj5DrRz4_I<=)>@gAd5i-v{##&q8@Wsk?4W3w~nL1J?8u);hUbF)$@ES|$j<V*Mm)m<}Med?pwr&qcuUJ7PzTYZ1!<Yub5ZAx4{FJAaFvKPqv8Tq?rwA!^4Np@sh}PZAv5fa5%W4?Bhhz6j%xEo|D=4#$M8$Un!Sb|d(FI@wwqmYmPY|Mo4wV$^7HB5q^7fxKs@{UqH6jGAoFP;LMBy_&b#=jH)+Pd^As*5e(!-u6`JdR9BA=(eQKs5o`9J}>&_N&$a^YpD(+xBfK+g~~2OwAd82!-$Idug*kDKgLRn09Jr_zK=^pJb8tX+c+Mc%b!FHeh`xXSLcBCB>0-5qSQ>Np+xI(ai^lb81Dg~eI<hwnquw2cJq85p+7!*||WU@M2B3iec*E>T}Rt)|D~;Mc!8VW&X1I^FpSfEf6MA|bQ293n`5($iO8|KRP6*wBF7rO+dRDQxEA5i8sZ!n)>mlADq1u4Onvy+(B32OIbPRT4q#LSb@mSQ^^DtH97cpJ~)IU2lYS!jRFOh0+qgcg`Mf(z?d4N!hqG#yyhSh4LW>hJ%i)|0dQ<u52xL*T>N0SUY!-*V}mc=F+kB%j&UR)=yL$1lyZ>wv%E@pCkjgS6QQre=K+^`4Fa^BUfaxJ`S1kA(+{2UbkOU9T+r>(ZNUtJQpNkNcm)l8;AiY`@U<z6w>$zx{Gdjkhm?SZ2EC=PnZVFLMtyNiTu5++K1<jjOQX$NdO%Z<fipIK!Vm<iMTOY6{3dON5EoW3-wz5NUB3ZLS+~MS`s&F&=Tn}Gw2VCFaHs?Qj+sm$IEV(SB?JX#Ux~8mI59`a&bA}q2$UiUMoZ>Dc?rf0t9^lT1VIoIq;II1CTbTAtU&5vkqS>7c&`a@5h?JgT^2-9|8$EBi#yN{cQluFQt?zrAW!=S7^4KiEJJ>QyR?x(E!i@uvu!L{vIeM#+YI?fcTz|Ph{wa)MfA05K^}OVN_f%GgMN^nMpIVrTf$9kU~ipfG+5q;b?4lbQIW@K<rD2!1X`??5`*RnE>r1Aw%m_A0EnS04`g%=}|gs6>Io9%d-9~%d)4GV?!3b5)u*;0wYs|YBJ$~tf)@M_|H<trOpojIajQ9uq&IZlwsMLM>W0+M#{&S3dZTw+VyIQgcR>}OdZPti4S%#ExtRAa^ZYcw6&6xdF9D5CrevYX6`Q&*0Y&qmaJwN0U8zP)9EnaQ6Ort(eP-5P52ah>=|P1BoNXlGlCA%*i-p*pPwDZj!o*(&yOWqa*`xHM<!tr8)YO(URH=m$COId1SF2iz1=14hr_WSkf+0Cj2=C;ZBgXG;Pby;y}NsvxdfjD=dfjri_4ax&?7rZBio6fgtU-{KOBTSndO9k+gUs#CvAk{V0lrtdg4QF3OAGb+5FRcIaNKIuK^ZPb`U|K+;CNh-yCK{MKIw}1Gn(dQv}=+C`LpX>4Y+KVJn0f!BW0v3f5wfD*~E>k;_2YU$LsbZ*@?<M%o8esB&#ZcNSwR9H};^X-fKn0Kv*El4=BHVb)nD&%~rsNja(8hU3$*Db-r7+ptr$wbt5e+324gVgDwh;^?!StfLPkjI!TR*nR-yB=iWSXq5<p0~<k`H<FRDv0?FeAWo|qR(T;IAd%M?Qym@}nuq+`nFwdYmum`Xrq$$wG!Vp=E}!l%?exo~Q}Se25~rgqD9eO!_KUNUyt6cX(jNw<q=Hdmkw2fd@$r7P`f&}x!Wd8_C6ua{NEBOBQucDncCS;1FDNG{A19#`PN{>#@iZnRk5dS&PZPjl20TsI&quVhauR5O7-&2ca3JLB(QG1zBUMQ_SD~+RBaF0dt=6<w$#kk*sZ`z8ZRCQ{u+wQP9owd=;;#4J0AI-MvdmEnoHL0K!DOuwuEOEPQgr32xYe{;Rn;TI=*+U?0+#NZnW@R_ah<Mv3ik8+_7UGddgJ!({X6czoW5-zUXnL|Y&sV;nPop+cxv|U9%Z=Ur2JyKlQ_qf*QjL(Zw-+5taN%ePXZJHqc8vz7?TJk!hkRoiIOZ#gZ&9yTZtw5DZownC2I!BHp?7GX2F)!yJ@dc3VRiEzfF@=VU=JyMwV&mY7;r4zOLgPWGhgd4H#id1vmZ$BSI37ePv_~IOsd({<aJ<K}c1WBMPbmGqASQ_rwrd*1ziV3bi>kr2kymV^$pS{`nC0_DL%uqU_tt!+{xxkX<&?O5rv8-I0#MToLTZ;G|=}Z_e~5NR5~O1ro#am$PaFrOaQZeR7=aB_@(hwf<OXl|YaXDiSUx(;9r7P(3@th6EKvr@+rv(`0O*to<jggsR=zXR5!%$1l3NEn;9E6U}Wzn=zU2JWH{soZKW86LLE<fx;YLAGq-ufd8>KE4a?b49XJXWw^<Xa`G3=r3s$xs&}&lR;&fh9tdqP-UKz%jcBKC?=5OD;C{3Wax_KCD)n}r#Z!^aQnAso^Wb7V@_0f;w^(YefIGKsB|#zJSVQti_)54W!|&+i`kiI2^S}#p%0|?IVts0)>NwuvArJ0U?~p<9lDOw0u=iE|is0J4N9m^(U;V*koV=;~KV(MDPX1hh@9_NBYf0oBFpgZpP80^><QShb*);M*UfNaPPkuigetm+;ZJOW=Mc`_i>leK`;-w?4G9Kmu-~D`?Ed$|as)(5KRm(6y1U_+mp7dHR>BOXDBqv@J)Q3O3F+E&V2K2f}cs$*A{O3M7O~kH|;lk*}i3igdL?@0>BJMr$e-`ET$jCz^-)46#Ck5yqDWvXIKeZI-`G_%~jM#$FRd63=@w~7ctPOBJp|;iEIj~lk@@eVoW<itfL1kiDZX@8D@!*H>KkFGw7}XYE4i0>F<D-SZW3>be%gTSJWcl9u!2;jzTn~+UzWm}3G}<PS2Al}3Z(rDRfpej&t%@UnqKY9J)L;ANk(!%@CC}WOlLl_=LKyxkXnean{9aQYwZ^vPn{-+Wt?Q%!FQQ+T*(pW1@%3~Q>gS;`3u!i8ugm}i?DbR)dnZr{^?Yu=%n6l8ISHLH;YC#sF-kkzLgQc63q&Q>w{q?y5VvW`{rgoM8}>avS_K^5?^*zC=Z8dTrN@+US;6o8$SyCLvkfemta|7VG8jko91S?Sn@iUD!U;3wcqr+Tnp6Dlp`{bV2}=$R;7!O3*cf}<5OkYdU-31)_O`QnRjz_f*t(V^CQCqCjQq&k7{gJyFL^wokXX0JVS)b_XBJ^ZaR?}oG0ENlj?&Qw%G%fqE@vOyUQeSjo0twxKa}*!qgs(L*SqpNfjhYbaHtbb&$oB;lLO##RA;DQ=MXmRZRLRl?q4>d{?r8$@`F9<uDurX$*;-HXt1>wQT0P(#%5#1cOs-}*Zv}ll?`mTTB|q?8Z^N|AUo_?j!S3&S0>xQRi)Os5>$R%en}uZ77b=%B5IwaIYgG%S7njC{9{5_{xte<gCGH79bj1D$B+z#k04}}qko3K{bVJir9z19b>qIZK!5jk8J4YV*=9l;@(BMLz}>S5hY~(*ufr?c@kMKb=>$q^WR+%cp5~#l_%x0}Nq-$V0(|cO9;HeP;RmHu3x<&*n#3Y(kt<oiP)qT=q%VW?)B6WV4&84Mz&UndHU+c!IsA<W*M%z&HWRnNX8tgJl_oOf%qc+MOu?Lxs_$C@$<W^UP*Kp1rF?*ZB-sJ8^jA#qXOFH{tJ?yP-hooP>;ZH2CV^B=au1Kz*KOab5#SlbK$VoZBXH@8p)5>S4U;+h{NN_$;1hOS6|l+oeN`*6`ez}CqrjV<s2J399*Ujz5S^-fSXs?>f&ev^$au4T>6i2w7j>T}*!?K921jQQe5q85tpq<$e@(;Brr*A!8dAV0rGlZKvY4V>!-tNAUAATA^;E&j|DdtM*p4*<Xs8Oj39_7gbRY`>QRyMk8D-IUsxPLUuPBqm*@u2n>r^rmby{Sg1YIg7=g4In4dfIdF_7^3qtfN@JbX4ey$hF@F)l!sxAHlAksC;0hBeV!3L8j$U#``a%m_Emmsi>^Y>X{QFcYidPnm=Yj4rfUGf?Ozg33cpP?nHnK7W?uX+Ku3u7j}|j`PjG3=$ooMXYn8v&0->z`v^{?=v7o;Vg_WKC^e01nkz5!Jowe(dh)T<lEPt1**+_Zujo|M5PMb2e7DL8MVgn2K;Qe9jx#my)N~kGz~pkt|s}iih>!>KP=y!hwY;<JrACP2g`8aO??4mOn*DwhYw{iFwjbs?p0Pxubtuzo=Vh;NVE~S?V15O3p+hYGom1Kkvz+CqB)A^fHh2FPVjlb3r)3oO;!oaG+gW)&x4Vld^Zjyt6vy?6U%!r2SyNsc|ou`j~~o=EzTa8L)l9o&@zLw7Eym^7MoBgi0m6xqJAX=CS4D-`9^eSafbfc;{4_c?#*8*OGM*!dkZxo2mU(itgk%Js)Lch70IgpBhB}yUr{yoAvDjE(Ar!E5me$m+Uug2Tu;_i1yy#0H{PNoawE`}k*2Brt))+9sv$`OizQyZWC!ZtLa6H@LkRy$;^7SocuCf=xUB*HijPYG&UF}UV{DTj&)SziCwt`bLwuyojUB}BC>4LN$lIGsH#j*fbx*)ZcJ*FvN<`Iap%@GBq;Tc7dB1d6*>hOE7^Utmes6U=!PQorRseqrsukAxOWF89VA3xPaYP1uzkBN!w|tA)j;o5{YWPJNxPC`8L2&}TE=XV;Srb12xrHP@2WRt^nulZQ3n;WUrAHc<7>d-3acC*$S*7AREE6XBQ!Il#nSebVq-qi?4{ALA$?vG8$&R_vq%vt}?sFG+5wrXL=<sOnd<;1@$Ign)cnA?Xk-1fuN|oWaC4JGeX4_34rMz%{**eYk0k#u3Sq4h$#;7<%>insIG&AF(0yb@*E5Y0hl6Gs9qyi<hMHBx9M(DV;eA&k&!z)k|WcSPDMk=zx<1AI#C9BWh7$I^?w@2lWAbQD_+KX{#p$&6(pgzi6Q0bdJ&xJC=O8x(yS|ie!WUEE?tKPC$LIQzT_^;o1&f7UrBhhQzvtKbDO!n<W_(dRyphWYkaU5GX6Z|%#q&Z-{WgE7fPT?#<9gEc%9&@V%AYXh<oSiY{oIVk7Xc?dg+j)g8HN?-Cb#g4;<hn_v(Spk9*lw)lR2}V+e-@$ETT7!Wn1-QnNj94JwSL{s2|sYWsMKYgBCotO;XsgH-C;N9i41IQ#?E0dMuMc`8`#YTBphRFW#&7esOEXZnBsjqux{%r0yzW;BPt+-LjV5c-yY3|`qo-Lq#sAvV#ty1CHG{D2cMl2SOa4T#!22kSrWAc;1aO-lKthE1PpHd{k|uRZ=AsK@0RYnC+q<CAdc<+2=WlhN-T^vFmdAwPy`b#jI>OA8LluAjXBMzZyud7dU?DYSa#Ot+LmyBzXW@=3-|N}Ve06DDYD#D;h+2|IMi$9l_1YT&XPcnIM<-AsMa%RNwVGR#kz`i0{_BMT^${`HS5$ds@WpjW{bB(Yv*4Fl7-GX6U2rYOtiu=IJpjs2U<o;(*<^-d~f_X?}D`Z@{(VM0LI6VIPqi?Hh${RKEyCLJz2~s!4fl8stM6}DZ+<Z94&z2%B$Ta`8xkg#KXEojN0P#uWyXZYHVn6DMV~p7|?YdwUIx_`IvDpdp_5kvtPbw)Dh)&oK%m8`~bJ`f~ZqTH=w=_uF!Qv*zU&NlwwQr^`1WvBzHBWJX-hSdzb9f@-eem9yP&R;*#U<=JScEy^aA^yN%}Q_KrP)$Kp%NaVuy#NC}Qfnt+g;crpFd<(=X@elOH4BF4DPun_Gl2a~h>wo)vp6r7+I(??*42FF44+LN<{TmI;*6thG$j}0k-{MzNhh|NBTq?RU3F!Er33SJA-3#4*)2VVqG9nh&2&25&h^FVmTyhPf<0ka-EeEZ4t1jSTxz~7|nW6_Jn<2E$&$rYUAvwIl7<|V{Su;v+D6w;KIZ4A7>n}eB+VQBL>x+Me1E1PbRzmMk3;*Y^p#Y5V8^hzziBRnv5!jadT!2=#<?t#0DrV<<=-h=IVdQR@}2^Q^zX@-<KSe%G9K&?1Nvqu6rvM#mr5TGO?jhbQre-rRpWl(QucBMJCAJ;@hX$7sNkQV9$w?1g*{waxrXrRgnJT$ZZ9f%2=7R466^&dL62M_D9QeRN{SCZ3H%fOZ&pmh-v6nwAA&zf9Dtt@aWGRsOE9)aOsUFs>b6V*-xyQ4m_SgvJT_>%)~3z;0gz*!{e)Y<8LMj!wUV)*c?P??Zm2KU`m*JRIa*{^mSp?CNk>EmdzJVSslGr+0gS)EcKYU>eY;a&_|4{zrt39H<1Th<gLv!4pQ;P6N%cCEsKJQ5s~(0;;}-bY>DOdj2=Ur3O;Glv2c>m4U%f-4Z0=7if0jBm39$>`@q)b#_FzBK5+lkrg@Ydu5Qs95Uc?_W6wuKkluEU1WsR+R82hBr@e<Cm$RT3&}19UA1uwj;|`oA+jN*yi1;DBd=&Ujli3xI59aWgFU5>jfs)+y7c;Y5_o5t<RPL<<0m$zgrwRzc_Nk=w~Z(j2{Cbn%(t+?b+93dBL!_NQw6Q^pwRdG3Utp+H;*;I(|@jEH{ScVU+}YXxJ-AygF#`L?sIg<kswttgrgL;3&T@k(c9X5)JwLr%)s^u(yL%nkUA;iZFQ=t{j(csMmHUU7omgFm5oTF!Ri!O;gm;D~U6;E>fr6EQV3gnG9xt!4!aLz!OtdwPOs>GRu@;%w|8e!4*IeWf{BH^`zyDKza49>p^_H4CM~GheQN-5+o}KWhcHWlG{zPlXSf`yxb;TW~+8%+%k$NcPRk+jcnae%G%}-mz={mJ?ppmgJ!}6l_TD^RBvK-?0x=%jF85_coQ?OA9^CbKc^a+Gf!O0*tz=T#YY$xi(QmWclc9c$#Lc4u_tPgW}xi|57?+Ixt7~+B4W&q;Zoli>`6nI9RhIz5l|7BA1zF;VKe`;P0=myb7Q~b26ttRP@zYdxC8evBMe8HwB|kW)_31o&&54lTMhN2O`Yp{4v*UY!xharmPB$M!6VgJYE0CGBM&0NH7+_4N-upFh2mP^9(-SXkci<N<!nm9Gw}s4^zE7ccmxfCRb7N?_tn$<OWD4nv~yT1**dA$`n4&c9ZyKOxele&#E&;9G3SbPZ^1mp%OyuAY%CjB)G>2vpoXos$xQ=w)m+0?{Nh@><sHU~I8UU^z3ORSaX@G-c#LUkU>PE8{o~0>5ms@NLE+#s#sun{iqcEf5vsobIi#n5N{()JakyGyW2kWPjcE(aS^vetJ0>z<+G~%Co-lf?$$?;IQ6e|uAZ5WVuxq|X!9;m^F%Fu^4<dstA6reZK)PIz%#de1M`iqYHOXTVoxx%!8_`TQ*z4TX))W%sY-%eQI<zrXQNSzb(6dp}9s-!Dqn=!LA7Qy8vVylWB}q`wx~?@>LsRC6+EMK8<0{BYD&jlh|GW7c9=?aObj`aSlS+JKx14p_8XTp_PkXQ@{9tVF(tQTC8efi8Kae6WFS`nkw3MO58_C>l&pPcWj~a$8!!SCnARn@hpV3mZ$F;jwFQR0?P~-Sk9(6|wMge(_Q2qh%Ggdg!mv>zdk9QbVBl+Xgx}1*@P`fb1ri5^pfIap!@bNnJ{D3<8oWEjqhiq?3`syzYrRc@0)549{+&CNUmt6UGTaAiW?;u4&rsdxqqXDYAG@xt>M}a~F6~OCZ0-@(jNXdIy0*i&8J!Aguqo!(cHzgp`T-nv>|F;o?4b%bL8f+nK3w4Yf=N@Gh0pzze$-rZ(`6StwYHnU@myGtdE3^kh?=K@tAv1={ZY>`hs)nL+(i8OxHpC9qDQH9brJ(09U&i)9DK;u&zw%OCq;n#myMqqZodv2FVi$lODajMj{fCC;h92;&=*ChbAFK5J)nP{ACSYxf3lIph4iR*08`%eA=;)0E^DU{>hw3{asU(Te?Hxk=uy2Acf9dJUb*&3*tq=Qf)$q&7JYxtzj6}+<mUlF#%o0!8n_PYhMp@0~GJ~1(a|$);F*~Q_mU6nBfozUNUFKo$?jTweB|4fhG)-=Q?^EZAv#Z3{$^ot*#rlVNQ<j;x$f`PtgJC5VxcNvVo|4nNNz9o9B1qyGX>N(@Pm8scZM^RcQn3N2fSy>h-ikI-4Ua$<B_KHf(Y4*gh-OaqJ(kAP65y=0;tM`Yxgh64HFmj9lokRMgB52l241a0|4YzU9%gtl`9wBFJlWmTT`5X`+R@6|;S8rQ4k*EM{_1SGur>ImM|WT8Im+3J5fKt5MUj%*$dbSxCMVu>AI{>4s&nO>`N?TIk@k9ovgb-TmFN++0+i=(EC3#ok+Xy~aqzf7lp+N$MZ;a_2PlAI+8uk3ObxTl03$#Nj03C)ptrdb1Y*?<S5kptj12`K29m|xOWiM1qwJ}h28ku68Y@{hNg$1xZs%7z5op=s44U0c*+mz^F$7A(5o_?jk=gAFg+qa1I4M35CO^jY0l0cxa__FPFke=vrj)WPGrH2**2>e90$ZT2<xP`HdIZ%W39MX&gA~;LbD6@@oN}4QQu`AiovdV09fb!ppzL?cz9dYAr|XQN&Yvqb)S>-9&OL9*p3FBGjw0Y;H<D9jg8h?!AZxEu`m2kd^dyGf$xJ^>Z8J_C5>$Sq^2X$qk!>zOExCHW+ndl$F*}L})byZ&+XlxFiFrwF6B+L&u;Z$N_|v{Lr*y^S#ST1}r80`vo$l$P`255^Sa#GQzw9u~)>AZEPGZzn>1&ksr(Ras%WQ_&m4Bg3=eQ}F&~GxJE#^dEI&e&Jy7R=|Y!>R)s+hu|y;T|I@e|mXAboPW2n{_n0?hG8ETYz%fo9}h+(h|Rkl!cWh9YVNIIGsZFpaSh2(nuXJIFsL{ht#AD{PaJ)ZyIl*@E=iEuHT>#lCFAFWrIu7K)j-So(mwP&=-68+`<pijY<?qt~ckL<aGBy7YVxoDEiZ%pO|@=)i4kZS`9f?ViqXWI4GlAWG%IIV2R4@nh^je}is+@00=EPn47u<%IC_3BsKb!<x1L1MXNkC`JgG$S^^p8#&irDd=r<-(zo2t+mFLOf~GGH0HNr(H<-3vso~!$527&uO|fIPcEu%Me;XJhFK-9lRhFVb^|@M+Sj^@MU81)|B}HAlbOW@24B_lJ>~k!NOZDPY&%16=ytCb)Ok-!H(-;Jg-VXIDZ`z6H^5M?LynhTY?|J0&ZHTe+bgO5xdr3t2H-)Mj;g2I`oNF&1*h^DdHk=}3$}+%E~C7c@5b0XZ2GM#T}LReWNi7qhAJ{uKz6De>4_o7AY1n{4ZVzn`|S79kH=NN1h@^*!bbkPxfw={4!dFsZ3Fl=rO`8FoYnho?gU^})ySvT_W#4Xy_w89D!`?EfS+`kc4%zY_Ds=guGGpRM)yb8KoKbhagC=X=nxZ-U7k6_*&elEYVvLX(7=AZ{k5-VK`=7~=KlZxP-?vfoRXa9AhsM_eR`25b0?UOo;HFE|2ur31&py>@Wk@#n}<fDAel(EVQ+Joo|`i2o%YPKaG6_Z%J9G}_V-_q3A%=>re&3=Eo(*iYkX<NTJ<E%pT@kcb-ZeF3b!zWYp?0Kzx}+;DlY2Kbfs#Q*QN?FpuWoVsVvNEMZ5|TIU$13Z9OU3`=3ZrOxYY`X8I*FUJxlpw8g=IG4#)l>x~MHue_YEQL)@?aS1(yi47kBjue_ZUjmm^Q6=X1z5~>w>-2>F^Mc%0#k+~QP5aR8yL7_zDR|OEfn-$h72NW!K4DWbWYEGfIJhg~rNuYt7%YXT`Q0cyV`_Yctdh-!1v%O?Om*{wrw>A0Nq74d;lQ@(TD*7g0OK%4I3irLM<u!bN}nPmzG$*Tkn}veCp>W|-dK#*Ek&LS0Vg<{e%~mgM8Ly({hV_WMnZ|X2Z~6vFDyW<2ru5m;9&>N*OxGcOa`q1zaMbxat|TYXkeuI**~-^!{V~J1niuBXbOudPN4~`<X|N}GgkX}{P9zS^?6C@JpyXs15#23ySj**+Mtt+MRLX;;xs|KeQCVyns@pAbFDF9eq?Or12?!blxxK%KT3iM0#j|$TN8KYT~XcicNE=KQ^pY=wxGHR+_-8p`N-PuY1+2U<h_{;b%Mem!>dTZ31LRWfuoK|kw!JsN|O5U(7we~fpISxfAB@$XwwBC<@l|ZzN|Dm=H~n0pTkRYsDF~GWF4z}rgRD~4`K|30j0DOlv_^LP<Ew<Q9uX0afGDQIALCjudnM^s@GIO+lfCSaZ~C&WjEkxmp|qbatUjp#+!-cyg?X^KH`LF$;pjX(nwueZJ}6}ao)^BL>O-3>UY$1)n4{^x3MU2RqF2bJnDihCaKLI7+3%j71`r)xXv20*D&pqviVPox!3F$b&K&W+EHkEi5oP52<$qrnv;QC$&DO+)Y8I|wCY?hj=iACdx3VN8mHaF2~^+_U#`HX!>w^ef~Q-}fhhVwLtN<zs`&P(c?8bS6d?<FO;;`^ppe-WzyoD*Wofz)&??*<EjCue!km`Il2V;kA?m={Zi(%^IxBnw^hZm|v=OY<9`lH!D7O)2&ylo&s2tjAk*&f687ao8Xrm^iv+b;iSD)osyWU%No)dZp8}J8FfTdWz+8b8MM&nQSeg!1<gSG*SnVy6$9Y)b+@aAw+*7tHAeAsev?0EvRfB@x*O|q53!3q;a^)Z<24hMIM6>v>jCPQi98yj1Mk@oI1lnsmXuCb>pBxw-(n)C?3lV=yKQ<U4A^d-=wk@kh`B9o6j?Uz#URQJR&7QQ&2W80Yj<XEH%!*puRAWuly{S|zzowTbhEu<pdb-xVM^92L7aZa+LiSN1iENwHc_e6tZ!HKjDQyWntN@)i@NC5|(e%|B1k)VSph_;Ioks?YBYFfumn=P#spL^6{{@f9)_4HN@>`6137~KqEV4Kg12q42}dw|N&_p!A91J89-*h0+%{j8ytR|KVKXcHmrz{TTpe<P-T{nUt?{}pceNch;z^NL}ML(<e3MlhL$87E!><$G__@CT7fXuMr02_ivj8M!DPE{$3~?bb$DL`JmHil%O)w@eUZXQmL3E9sG#^-)^+<<>q}{|&c>G_ZGljr{b&ITkVH)@#WNf{@H|3ZOoEtzGnRmVW@4nn=IS^v1yKbZF}l5<@2L3x^=T;v+n;Fk~bej{Oz#r9d?FA#rJ0vom_Uw*fLUq;md^?w?`!K6gV$+RrxLLIantaT6)l@Cf=+{OGf-HF2hj&m-et0~ZGl$9@c<P__o*BsAP}CtFy#@G_#U7R@4OmFkiX@K5-8d3h7yJ^Z^~>o>8MGM<uQEte1^yl+bd=?lrxY{rc>auRu8`w2ed^HHpd(dE3(@>0fT&Ke!#m+5G#M{1=48!lylT9Z7{AiDL}%j;-CpSNTD1z5&fY_fV(vDoSxAr}8Cg2r0yDOEI`3>&P%hFyT$m5{>b25s*DdMRd?Zh|dGU5rtK3b!0p<d%Q)V^F75(G?MRam+2oV<l)W0I0Xv7ZWa(A<FhphhbsS8`7ODpndp6wg?|7amKNQ0#P#O%O~?&CMNhY6TH;(i`+@X9SRy+qT;ki!*T>zm%mSUg?8;1SU9v~0E_y;)9ho5A7<l_4jw<q+egiCpU4EUg`cknblz&-Q!3$80Z$}3(Dx!u&^ra-L?kKJNzg;08r%rAC)uJRtBe)TrLXAs%yCkVp~PmiK=o4)IDM4MCwhB>I|8|2UuCczs_fT(Jb#v-egoX&qbBs1ztr&Xo>)@rkX##J!lkU?TwGARazNdiK#UL@+~skD@(<aTxkJ_Z3Y>D+*!n3r^fI@lcHZ)WQo4VEZF?Pgk)H;%En$v`ZHPNJBhHn0NwoWr#IRT6!p$OIQChzfJ;djLOXW_fdPWp5bb)OLn+GsH2E)!;w0#dFTHe`CpfdDyo?;|dg6c%fC&z<GavMLv{D3jvC+Mxm(QxJyLkn6%&3YwY5U*|;La)*Mx6gna1w`uBn}Gv)Pxg^3Pv-2Py&Tfam5`rE?7Lnr*u*P7o2omfA9Bs~tQh%BBoV}Eee0i8IC=qv6=R$|rq*-smc-N6%DuNR8HVGb-&=S9e2e)7jKC#}rqQtrPJ+j5qgt6!TcDk#9ngBNvcl_bh^Xn{EVyC5i?;g+mwzzd#D9N)s8S7fwukJ6Bn$Me2kD+6=V_^rxQ(EbUyp)Gn{Cl`x}`za!19PTgnfML0oI-^qZgjWddSMqZSXAz2y|14`Dut4df?JR-HP5j(jcOl7PYn7c}xyt)|qU6V>K^~Ej!{~Q+8T5B8>{69*1&_>cpVSt(NB8yQ@8xjx5T|;tgPMGbiR9iakg^(omV8yhRPI_IJSNfdv#A%C(+sSk~mTu6udwi}@@n)>zdDvTg<-U^rapB`><SJQ*C&8W9i(S@PiiId5WLw(x-8e0~=+86<o>yAU|9S9@uVfi9=7Vw*k5x?OM<>sgjEso!-yQT#}rUz3@?%Q(?*z=j8NHZ9>-U@p>R!%it@cAjQ8XiQ5BR6DFzP?m=bVPX2-OQHRO(8c!zyUffL2=RiOZG`EuL+R2YRaWn{Peqb3(4ds(GKeM#-%YYeD2lo0!MU3up5tL|2obuNZYY*F+8)DcBx2{T&D0uYej`UUn_#p2<1K{GyxKx4oV2k;D5ez+ft(3}1TD&-D`~G7fJ0#61d7C038-@N?K;FV3FFMN6VA*A{=-^)=O`mD%^@oK9ie?nuUL5y#5Oy*tbD&2S4}HlUO4QNyuR5N12y^P@Q9<@%jFxPCn=U#7Wf|*B0^#u(|6#`a#dn5ozGRbI`4BIGbfc0G$of1TKM!d7Euv!rEV$QodLca=5k-3jy-$57ilAm#RIw2cxoV3<FmDDhAEy8I04tppIL?bXk2GryT%Dc^Tc>S9$&CHuX+Orjn_EP*8$`fUa}*MmATGm<Q`Uj&zL85Q>D?RpTc_KKwg*7*etr%0jgW_Wz>}CtIGjqY{^P|3RR-hApPFFZ@NtvX&5tIOG-?F&%^vzfFOY{D^{aTDqmx<h++C2u9NOq_-xNev=vs1DW{%R5(=15AM?J=NTg>p2n!GN-U0P$VYqe%9Cu&(wEr@PqetrLm(KK8T0bPT`vc|3rw}o<(oVHknY?z89qQY2BDRPJ>XVxtBMpzqIa%o<tZ%d)imIm+5O|m43Fg^x{3XI#FGUIpn#R;@+$_p6k1hyXJ^0^?7j3OM@Z-l^LRc=2pQqi}2`kZ_dPfQ*M|M$DF)nHnms9qY`^0*~ckTXzev^YjE|3|S5@}$1`v+l)vcT5CB;55u;WP)GO#x*D1n3*#Gs++F1DWVFgZhtW-D-mFZDnM}eRB3b2YXcU9rMzQwX%UJrRu^D3}5s@)FK2EfsDtc0;K@;o2kyo;b-GX0f4Aa-ZgTMQwy&Z#{-Zg6QKP)f+H^)XSivW#&4gcM@%wXJ=Bsg66-qCeBJOsM_dIdRw<OeZc3vY$bSJ$!n7|fh^q|P_>sT89dM2+;JZZ+0Og!JrN^KV==!GGdE-k+)1Y|3mpJKyYVb8bGMQAg^Gb1w{?(|w;R|tnS8=D)aAUw)wQThrcHDq>)1bLEhMq}m)-Icp7*YeCs0#DQ)}Y|-T$Zlx09^9H<f6}(ua4eA<Y4zKDdqlCAnWZr&nVyA6I;)(&+4HX%#Z9=?%*T^j|8{WMVTe!@h!eY?fa+Lv2oPh&w69^Jpe+i-5BvanK<W(Po<v&=Da(g0OBql{vA>F1cXNcZ7f&HZ<8VEE)G-vrFb#lhmi{uv7sM*yWt1E??ADGvtt5XkqRta?aYIv!DvNfJ`pODig9tY)&OJ{XY~LEPj4wX^+IN^o9rnC0I;$U)3ZGM{RvX)nP6f`-dIO2U%%1ML5|)kT7ZqJ>~sDLl!S{u@VC7>(&;?pDYm{KpER7h!tm7xCSgQX6#g;W*(8qsRE>@iB^C1w#>wuH9=Zd1KfnW)Bk1Vhrmy3OOu^m)bFrf+w7<FX*|f+W_e~6(CMXs_-b4SPXqOzN5I$yBbw(FFyBRS62_4VkhB?Et`^?-(^x*<<hj=H)B^Ha56dgZ{T{Of@n5huA2yAJP*)UPFDakLx0aneWo-HKXwZ)?RRonw}&8rPgT`iE7T7!PtU}e@5vdiZMT^@wbv$Z$_tO}iFOmhvI7Q6NtpiBgJsFY$~`J<1_ugf4EP5oOI^V1qZj;hJBjIvmdHR6S<cJKMCdS|{Z0U?DS2R?(qc{n58%>)A`KeRVZ7r99F>OPC>uGY>G#*fx=O__9;yEz>W=7&UomOiu!q!dKAzO9J>epS*tp>yEct`UeCwA&Z)lzMvH9hyXHmfdzBVAy2h($MtW0(5r^Dp>1|ZBQ|z^xlZAh>C3<+^H{33*Ii0WY10oPYhY&z^5X-c;iY);|FNmQfH9;rWp5Oow8q{zD<#BUOWR#Q9RQKtD7xa*-m)z5-{967%5Zhg^Ptrfmhk}5N&GT@)<m?qUyvj5UGht;QRn7p}EKDJgX>xIAKDn@_Zh|XRw5S9i8cOQnze2%%h#0s~=W#GK1PK=jqe5=h~cIB7^xC5;XK(+dzRx(rvA44avhq9AHh3n=M0-12leJBR$=AgEO69dUTpM449}6&<!^un;(D~<=hkk31{?DL!GvuRjC;jB;J~|6ly{*paNS&EESN}j=7RM_?=>TxUYmktnO249ne7+o)NW4k$;S85-83a@XLey24;lzMS(?@IcP&$LA0VWh;e4>p{*v2nU?CQiE))?;`S)GZm54Hy^D@nub4XU(TkWg*b4wpaKTyG*zNqd><uWfbMX$p^xZgG&&QTQIMJ{XLsiIbInr!9<pW8_Hvm^oC&EjfBuC$RW$St=d4UWuoI)Z1i;s$+Lx%7Py$(bC8O~-E0F1Xt68o|E$qCq?v9Ic%!)Z<+Ix>^^c<1X%ediNRb)=ZuaM?4uDyyCo?+qb_WGCKhtCgupR&so>E9_3|-<{e}PD}K3|0f{qGQc@vm`N>TiG%uH$5aX#X@YiW#nglcu*yXyA?H-!CbPV`hnDAHC1KapfY7+=FKd<Lw@>We{RZxHG?5|c4*+#eYig&_%xRme_y~4+0Kq0X&jq|Mi;c2@Qa~@10<cM=$%{5}B5A3PNxL>F956gogvU{HWs9+KIF=`3^ZG^g%x017T|V)Kf{2`Z-cw5<sHXLEY;A5d?sj9j@#Z-j?z(21^xM|NLWk1M49<Glw#GoQ7zRd{*<RW1;32%KDCD5KjS8t{Hu5=qfXkc^m(=ez|KefOy%Ukr&}VaEU8<jin1z=6sdscIXuChRSmn9pO6&RDw#jdO6V=s_`<+ANe{kOeuPH7RUI3-6zbP{nU{ShwJNL}2d1Obz_x+D&)m5<<ENwKT9qoR*l`mm%G${SkadMM`1~a=r1sStXyNE9zFhE0MtOfw%B@U}!!1{T610jxS85px2u1d9tLrt@i-_9iuqd9D2xgesK%)z6Xxol|Rl`sNFi_gl5{3q6>M6cBwr8j9ZH%+-x1^E@oN82BtXM|ptTbayO-$ILW_YPTrfhFK|LR&S}3k1xDbSu%o4i)@vNh7vghqAAh$m4YJyN7@~Xx9+MKpZC(1<zRUJ73D5n}F7D7U{5Da6$m$KqZ&%VPR>Htm2*pTH@;}eR_D#*~2b-ym~YSCFrk0Q^C$0d!s5(Quqa7PONrbVmXp~Msi}0Z<*l#c*24uubMiKHftaP0Kv0i`b&@b{r&8uUQUMoP6xl-Kxiz;Vo1NA(~oRinWTK&&_(h=o>a_|pE_r%0-#Sl^Hj32#}&_fihSIh6r_70{CvCLujXqK77R!-9ufNNE)K-icV;)`!dk^ZFttx5#jufT2MD3Yvl1(1ct@=)qg`Tl`@Eob6eUE|dFtx+xTZ0C#b8y)hOkMH;kUSz6th2EiA~WdZQElx`bcrLZFlQU!W)$u0KT<D8+fG=Q@omOfe!1d7l&TxL+{oES%}2?WJtDis$NbgUNAz|K+H(OtZqkNykbQ#k2NRv^pK!by{>x?>&tU)X(uB2T#wDvI|xS$xU`)n(*e`N#96=AHj1hvCXNS~Xn+QUpETsaE`WSqO1rJXutr8F-Yu*bHz5e$vybUSW`a*A$|e=Uke0oxO())m)9b|CcosYH_AU2BjSfl1bK>ip^ob$_^4jkpAmcX_PZ6)YJ9h3I!wYmBn<Rxd5=2r11*7v%{-9v&Xuz&35{z6`Gk!-f_Qp#v64&lQoIK=mgis<%+(`&v5Sq^1TfvA>5!wS7CkqP&pP7pDbn=4GIgFd-9L8j_5fc7Ks3`K)y4pC0v6vrfaq{IbvS&GrWz7kUWks*R*lPaRNC*}g>PhqHD<--Vc4#{)wV%{FFdC{;sF3ralUs9<UP1h6xWo}e%07!<Q0_`i0zwsx!tV%1IXy|0PoztptJcV`B8<`DLZYWwW?>H9;WTJG3}^>qQVUke;lZdsxUBL0{ukyL$vOfF{R?x<EI;8WUs?XI1L57B<7$!7X!4xB8j#+{qN_9KIk=!&LV}<$n`I;bVK<-iD#R``6?F)#7PKmU*~akbzIJj8O=~+j|EXhCg*s<W_Jl9&MnO-YvpsD4Aedrg?OByuYRsYo{b~W~Xp|2zFi(?o0D}ct0Z$6l)O!{9O``W(Yvcb=tGJ5Wi?L^eD3g>@%0#ZsDlo5&rBE_Z1tbC10Mh{X8?t(1?RUr_`A8!xdS>3rJUAR$91OqlKwUJV4OLgy%q*|abrhEeS&s@81$|AlBU-h(Txrxs<E>0-9q-mov4UuME^o>lxs0*!e0#czN@Bv2m<=Y-U|BGWBoRQ7L^u=<BaDzR4h9hp7$J19@Vhd!AHC|*%r0X(BChH8EV*N1Go-MY0SY_XZOQ;7B$5dU4=B)p1GFp?G$f2g;&@`HvMMw%P{TeA0b_J|G9-A8DS%;&1QnPiVVJ~7RA3q+91;}EVp);{Xu+tk&~O^SQY5D#i7+e}Muf$}@W3z(gRy)70tE_Xu}D}TVF2{9M4(s{2?G-v7Z?U)fe8vm$-po$!2%7I3Jd}ZMr7eJ@xaJkSd;+_NW?<GVNjMw?_PUOr?&I|XyOmoKUSV%?&LA&IXpD|K5w)x(!@ugVi(EB9S_K@X+F-*Ol{G6+}mum6wh~MQ;ApG_nRi~ku1%rD65!mC!IC=KD*kWt=A3}qo!$-H{P=1(=(sh_iG-e{jBV3Tw|5KMMgBl=`wGAbuc3dc{oh-j1&{ktTu!%WBJeurT3_~>durETC@MwYqR4h=6WxG4mAmD?H1x_G(CC@&+cbunVKGS_sGc4^CA!sL;frDnx?P5wMlO5(V9uQGh4l+!mHhghODd<2QG7&p|qm4m1_=b6_Y7Pqh4dgdKO-N6)&B8Wx6_%a{e;TT*|w<(kw6DUTs)sX43L1=4Q)=X!tzWdQI7`KCQ0&wfo7-y_&O39ogv#Z;MxFmVqNrEz5gr?%{}9ACEu2=T2U_`CP7pwnm0tt2A1Lw|06>T^-xl7(CS`9@%vFur%?^Rz|k<n`$ko49{$r$@@EW-J!XPYOks1@XWv4^{s2-neBm5S1zi|^dVP=Xha~2jII=YnU^N}?QUXSo^&Z!N_u4nP3L;fhmNZP6B0N~g$j+wVF2K8=8O+yf&v7xAO#r-13^L*C_L;n@k}I=L>>wN2gt(k07C+Y%*Xap6vZsl$BVZ``>!&UZA3HzamJgMM|UIonI=n5=lhvSb=G`RQgNV9hPU*~WSUwlrtWZw>?nCpcX?GuRAwzD%en`IAV~2`car?ftV~nLSNbb8%{FyWx{k<juXv{VqRQh5?Mp1uE3@wP>>Pi$W`}j$EnTnPa?!7w*?W1fv$b~l@_RKIBaxv#%cXY~k};~$z5beM;$693WuHBdns{a-s@$7u$<%*okoc%H7+ZBfL;wI&kpK`7p~@rjpiC2!6jYFX)S!nElb(i<1B_uIDMSjxV;}?rSb$+@2BQE65P=9wR{%bjGyhpSYkw~*3g`)m2iVQD+s$Q=f$%W|sa2&cX4Www!S3<DJ1NKQ)VF)z9cO`dSw)w#tV-2s^K|w+*;0a2!zk_o+H^Q}yhzgwI$HMnQFEt_-H;=6NUj^;`;gnsW+%2eVs`-%dLFxd0i3g1w-;UR8hCrB8K(AQnh_dJh5O?;b6z_AlswN<8lqD_I~fe956uKo>rh#%HLWPjA1|zTY7xpL6$foWVFd>0JXI`OW2k9;@Rt7)#EG0P5;=Jyudbl3vRG?(s~YN1-{@$omtOU-scB$Xdhxt7^g_^9swaV^#tIc~_YN)#u}9xE0r<)M=v7yRTc~zsQo>T9mr`MUno0j2mN?<SRQtba*T|^So1lvPz+j)}zOwjNQrY$Lp8`5#gaG`fMIZvLWf$g=a6j1vxc9N;yO*7Sh4;Zr#=Os=jJKm<c#Ap3j(9OV^LXADHB6w;w3z&mGRst%+ye^iXnPL|<8X3#C~1n=mn{UKV6ZBc;qtp*D;o578)yrC{N)T<h;nY}3i+~HxT;}~7`*OcKC%>4md2X_lBV>lw_Bz{55F>g1eB=+K6iO$37CF8#iO@n>uJi_|I5l4S~)@4D?bgeMS281Jm>=+rsOv0X4DbN^T@CWeQ=PVNL!j=ClQfxwJSPjgJg?h4QbbQ;{MQQ`;+rpnu@zcDgG&OMSf<&hLMd%YH;1+D#G8~8SHflj6T0b;T?sw(<qs)A;u2OYh~+vn5xvd-)}jFDd(LoNfi~Nsap#g;mFU})9u4sFXy|_BUzlvCa`QozK=9W+mB5-WFDl&M)jYu=pwgBfS4`)SN92~XUih_IXmceB+eV%-Lh|OvM44{LV&ya@&NKzZ%5cDb9A4r;A9DlYb0k6+oXil&CE=O;<_c$|I^n*PwAF2N-biG-Yl*YtnMz@*khXAC@S(%@Q4wp4N9E??&>v^Ac&GT#5;OmNqPr$6HR1KKOwU(Kb-|Slue)DQ`$UK&~570Jm}Vjo;kWecrGMesiqj)VM}=u?TxsMoYBpVZ0Rs=C<nA}F|)J6CVJhM8pEPTVpY0}UCLI2)Sx7t=nbN<*DqK+S#A5BKN!buYeo$0%7<GBfxTNU;F!0fir%?-9dV8{o3t+Gos;u41;9BW(K7NVGkClBSIkian(<P3?XMq+Gh3T+0ww@*H0}Q%aq&{=9emA8R;H^0*>ct0uizKRu#HnSWDN?!l7EU+aFlfNvX|!L1bUrE_Z}~~?rJRq6A-A!5s+b+mr?>`yS0qoM3cO^jElPy1uGdK4zX^CAvS>kmk^gD?DF!EO1mg_Vxw&IF<LdqHr&37uzZ}oA*Or+G(LTI{Cn*8u8bYt;J*F%SPBjxlHJNqObV+6N7l<&9vU|}YUHPD!1z1L*M%(;&@@sq!a+J$vu<7LMXK+y{p{%7jl)PD{)>0te<l^8^_Ln1jHP{LTkPx;mwcJOY2|BJ`Nr$7oM-O3r%YGgR(g`}7g;GZZe6*jRk|qmxB#&|pvc4-aM%9~8eT{?UsTWV55dvzjakvas5*&wL`tzC*#BfsSTH+R!r(B%_+)IZttyDJtpeyQW#sT-LJ=5J#L#<$DL}%L<5|L8n37HI{Y`%IV`OG@(x@EZGz}xJgCg>Eci8d#^uZpgEphSkCH|vyQSS?gOZjV|%N_l!cd$4M4u}#DB(Bi|`)t}s@CJV63DYDDmHYnsJY#PUlNW^j-H7!xW}`7KFnS?cK1<y7%VoVJx;R{az$l{0E2JI(s$oJpNn56B|Gq>KYefl3*Mc86#zf^N$Gk&-QIzr`RgbKCe!(j)dBQ}r<ri^(J>rSyxunDu@vCqeDc{IGGMwWIAWLa%ut(1VkYQm!FBxJ-1ly)CDrfavH5R21bklpl)qDlL%m?f?EoGlF?<d6NLpB5AC!n+Ofnb{MGn1)lUYf$Y$znAxznKs2qe_5vF^$f5QYPmh`#L$uZ}c)O-~w1gB{Q^B+8~@xo!&o*SkR9Qv==~yQTakdoM~2NpwHyYV12a-F$cJsauq6q`S~lW&y#jT1zjp(yLR@EEvuIQV4Q&8P#e-W6!=qP!{v-tpV$09+KG<1bQ4zJlHSBN-jAoO<7Jm>U+VLeKn6WQiVKq5D3i3jxpf9NPu~`%y*D`dJO9BKvV6Vlrk6@iqXeRMLzcJ>_k1mLsW*3RkbX{98Q}!P3#O{24>P_bksLlYs5i-1iL>&9nxzEbjdj`ENVW8_`VN`Dja<|vPEZqrbc_RQoTc&}ceSQGIAJD}IH0$?Cap@huc9NKopn2d@0{=WYH~V*arE50rYhdmeu~TImNX3F{i5?~PREoeYxudH=hETjlAg~6WUBt3L<4AX&%Ou}ptI{Z%5}$k#~DbfbEDm{`jLj^j&y@e^7%6&57|PthK@G7U_qQZ_p#YbygAWpLzG^$l>(chx2)faO^r$E8D>t_jay<8-3#otj9(DvD`TFAqg=0ey7d|h4?Ny!+p~x4{OaOFV(ze_1sIePc1AQRF{}&9Mj5ivS~PqdVa6zxeZvsMdU$`2ZTFwub#QCVkC+9LK_;2|Knzdi8F9gqJ(QZ-3vH6PKQ0#56SAN5(q}uCZdDc%62@+wilVz*8c1-)W5+T<>~{8xAU`aFDOZ5S6r4Rh3z^~lLLZoZ|9$}W))ORc>bMk5PDtB~!+G1a9B%H?{lbYk_IeJ__5Y+!U>q_=)Y;qZgqn+jA1}XaXEgR>t{lE$<?g5c<TzcdAhR}4$rs#gXU2oKyFG0h`2Fn$P=bUPIqZN|dqGfENc4Xjlt5h*=mYUF+w!bmfGR@|yo;S2$0stiLfS9iMe_2S<i>a%a|$+|!rSPl+71mW-4|J#ZzeoiR7m3j{3&kM$dLrEN9c9Bpu~?JcoDUwyYEv?{VbuWnnG1O<wq2-N+@K6WdyI1d9ENuLg%!|-ULWWv`W3N3V1AbVWaSoKI3>6G-v<^*|d>Xd1rZAM6B)1UySSN@+Cjkdwe}y43MN)fQF|%v)T+wdq1}8N62+Ma{_xc2L-Y%fOu9RbtSOaMw^%5y2l-62~L{enX!>4Yx`evaxUxfVkO1t5v^-`H{V$1+}F*x-ZDps;*Z)UJSN&j9<hR~A>+odDitb?lk61BX98g^py-iGikHp-p<`#@vZuq{G};MnLlF<%xkufJ;oCq+{BN}}JfJE!{hKb8K~9YD=K!p%S-`yPEfyCPrK^L+i<PuHDr;feM=GY)r7M_-;S3eX;VS++PQ>(vJTg9SuJmBU`@K=d1AhbM(#5PX|4nr>wTGs8Lf`$>v?=KZHJ<Km=f%09KpMlAW-cd?atAWBV9#!FM7WA{yf@yf6emVhi#kdm-VEerwJD5eNFU<72?C)rl^Kr$Nd}=#w|f}9Xp8I7ElbS(NJ<e{=L^Xn67xn^w>8){E<rYvMHYg$RPUZwM7G;&)V$T8k*2jeQWbGv_W-2vC6;+)``>GzZ3K_>Q6%H7lNO%fz=B0D9HTE@X4WX<VulO3YH@)X0<kXn&^n%2-Xa0cjleZh$<>qq@SXzSJj`7wQIIlr>_c&Ao<#6!(KQa(RKZ&GW0H+O>=4><YL37By*a9cg{a4(#;MPCVw--rDOG}d>K`P`S#FbWopjMZTah??toc;IPJ@Qs6|5Y6JJf}|!@TJ`jB*CZrOZ{<!IQo+?5c<8qB>A;zQ%pJ3s7)K0$hyWakII8HpsNW*1QbKH(5+Zt-iU-TO)vHBHpy8Fe=$?W0`gRb!m|2E^nTrQRDg+yzw6n@glLqN#8*4L--NAZ?<iI{^E~o2SDzm-o8oyVPi93DySqFOzDH~Egu+q<lkKDSR!}kj>oPGW8e;jV|?s9;x{3wjmc`3`Hoo9veLW~fYvH#<*=T__a3LTj?fjy(NT?-4jzzClM@1uC8vd1{)RL2v#M%)DU`_iUNvcHQRpeW&8`E=2Z=*P<WkK}-Jxf5a}`Yv)_<MK(%xYr(cwl|?F*cI81^ew#R{8y2u3CCLy8a!SawK{l<K3p#P6l8JQYEPEb`%Psu7&Z%rT<_!3a;Y?od_i0heZ{Ruzzz9_|%LMv|oV(AW(q>C?E{I6T_h#>!G;km}*scSR-d4_@aNlne`mzFYZdwIsp4AgEC^Du;{@UQcx=;wm#-#DQ&q{P2SmYBDxRC`d*pkQAQT%tEbbUa;0Mpit9_`!$7tV!u74p5)v{wSytS%Xp*;9E$MpSfn9WI^@RSf#-`$0Op*x_D(J<n62uu1I5pVz<#d@TRm;{M2FOj?Y;J~502>$i6%k%`A6Z~9L+eNIJH2~jis_KobE<_tmD7MC&7oWs6T+B);8RDMR>CYNMk`lu)t_BZLY27Dc9nsF&N2AB%XI3qY<ZrJAw*(Ws6j^mIiSna6$P-|Hb8;@El%0xqYC0HuBJ~C3g=aX~qe3i6BY-Ck&&yu!VJ~qo8QE$ZIqDu=Y7*_zqqM&=pVoqfAt_^~G7^bp>iT(NEfrpEo|tVC9B`%G)VO&_Y?&&6O6u13Q$s;&;^P=NiMqk4rvq26;nVFIP4$pi(JKd8OKktX3APu1LeM{Hg`yIUed}$3Q^dbaPIZU{!WJVR(rV64<yTzgnmS&S-SIDKVnIR>b2qibj(w=nV_rK+iFd@CS{%EFVfu@rJ-Y51my=>4}05&$I2H2M22`FI7Y#^&Or`+{TqXiOW0=$c|`P7OwwD%j0iYcHkG5OB_+hI)rZmK&#e5N{m?|5BKw<TV&T-Hv&wmHJiFmcr#`mc1xVK=75oMH}&^stVH}R(>KP_KE^bSAny4bgP|;bFYZ`34Dnk_9*%JZTrmG}>Sju0tYGvvA`;L5R3kV@$j<*{z{<$)9fX5dyUr``Z-VZRqYeqGV;@&}0PDz;@lyxi!(Xf4H^`R46@Xz|Y1i3GE@kt5Izbju6RcCR;Tlvw1YHh>Chi5?U8B>Y(Qzd5fs=X9p@l^smpd?JKc(xx){gqRN;|Y$dy_z#bMg5eM36^VuyvM|U73eW%<Av<)B<2s&gRD1*HRKvIWU<DtDg_2Z_<3eQ(kI9kU)`@&4^P1EB4@pX|uN$OV|9lC2uwvKwX>r!!n9FjpbIoz;+A~xG3i0?AzmA%nB!1mc?Sru8jff2omTesdf@;-!YoxmWn#Dkx4e$C5q;SRW@SDi$ggb&|7;ItF1K*u~(vYBCHY5v0(|X;z>`RyF9<V(>>_<;TpRyl%oTnXHgy(9I7B;6-MDk2W8EJBj3H_!5%}*JDTfDvu`K>R41zFm0`@(qLGP*iBY7KjIZ+Ovd1fN1D(rR-e(rYmUy6xc6qb&j$08tllu;%M(v7q>TS{Z;y7Tl0W*nvGN+)WZd#c%@T?U<{-1be?DQBe{@4tIXv_kqpoYqr`xJ_CZ_%<K2tSt;yMVtfb9n9J(3?F8aGEQX7x2uU2(%yX8)bHrUYp+;^gM%d%?LdUy?6b+gY2CFKF2+LI$R8$cXjlM7=B_U_uikx)clx#bY<bi#xDYX*1|?=;n%>AeiQK}TZ{-H#XXN)Ifwom23nSvMSJMmK}`oXsJ|hW;LoIHFVBSYc4x?jy3R6gcLMt_hV4Yk>6~&-+6m?X?g{Ui^obleObUAN3a<DQPq84o1Y$NO0VMq=7nC86eYw0ASlmIbp~td~`o3y43KyKY%ylJ6EH!_@sM_tH&$_3JPtE*N{lkC7vmPCFq0w`UxOMD|j0*>d8>s18p}hc3X@~&`C5}d1V^e8tPfu-WnQN%!4^#61Cg#B6JiHW=qm-QcG99L^@*2>Q2QLiRE`)O-8BEKyGJc@_?uf8E%8WIk-bJ>m`0(WBW89013s`I(k(;Fp>*`30Pqmgt{-By;OZj^z*xup#C{YA{v*81CRYq6CHFa+$mJKay*<wAz^?E!tp=)#Lo}SkQ+(k6!hQFMe(c6LP&GJ&ujv+~VAY`z19Z>f`kBnz;J-w!6T<|2roS=W}iR*dG44JXFt8ln>XN5?gzW5C5Ly=K8)CC5w1o7T!v?1r1BE@*E@e|qbArU{b*0z;@a07+<>KoJkp_6iIJjb@3=#;<_JhSet&KwP@4SBOGsJiOHBnV3)5TKV_gf;O{Nj0o6vMh@Yl%$q52uEa1!V&I^dRQW<mc%I|%0b?=3jWAV5PprJJvY2B=Ia@~aGW7*VkUn{#!<vh{HfXuoT`nw-T=(cB#U}m|Lff(B5p5tvSPT4R28zyegD7%8+NM4mrvJ|N#<SO+@;wyEpSuTbVHM2HLyRPt;v*cG&YoHK17}E=heg{Nk?a?_<Z~LM)4w{!LsqWzbsjLyq?rIuh}3umSFf|uCnl@VMJumWxLEMzm%GUU3;-~$p|kk`kixKj4N85#RTzUZ$RJaO{MHjy99vtG@vZq7aZr|FFpuS<?H2)L}{9JcT1x>+cea_Lr5lMOsi%<;N{e9vg>X8?MZbz8~iR2DOl58ub;jm?7CqdJj49xs^@&wCu17Dea>FcC!%?f{~&nU_xcuyDD<BmpM4p{LHlrKsVGm4i>p$CW{k14%nVu9^2E(^>EUARSVV+T16LJkLXk>+OLL&m&{x_YTCZBzwGkcdIeCX6kY5QkyKbiS)oG<yTTu%zMg67gI+>=XPz@?<1R<`xnV7NRt_w$3sJAfin!sW6&)Jf!Z6Cu1iPG_;kjc&O1j=$B6@x@V!4X4ycx(ZbvO(uXqf2zJ%-3f|(39O)-Jb0p9ID!Ewlu@4_=?V9nLSnm0z$nF)~&v1e!IB2(Ldxj<_r2>YF&0@V9VX+LfWORK*M^<)%>i+M=u}9_-InbOgjvDD?>xpJ&)IGC)iGyq(g$qsc^!bT+LD66FAzfY@GhY^>g%ZMrJ5msN=G^!~w({_=US<0LB&#5>Aozh2WlN3bA{Z@hk_r|2)|mD||Hr2!f(iS=1=OrZ&+hD1wU65~r#zaM$aRNU}IWL&+F$;n(`=`kVK4r4)V_&6c+xSHP`0w2M!P)EVK<@1+yZMdhw52kiN?U9=nSi9}h!PEAtT!BuPNhUPHmRe~srW$Zz;TQQT{nT++d#E&daO~$_g<(Z!1t@cBpQHf-xSO{<}HQ!W$<XuY#J4qsOR?1_9{}DV%*R2>qlJys-k)&T*-6{h{1=AUQ0$CDKC`k-AuPg>pGH>#0ou3Pwch_9AHv^xjM1n@&tv0?#k=+p`Axg3Lh1npp)V;Fl=q-+Ee!~ODMyEFDjmH-$kGpwr&!reF->BV|gerrLRMVgPj)grXl<^q!urn7Y;KO<8VSh!$#$8W{FmnQ8GOCb<_^yl>t;li8M*8g@@+p@Ombzer2pVHh0fhC;OQeqAYm!4o!Y5seHUE!6uV%1%r+Kiwopenmj0t$nK(Kgd*rJAprf{iC#WlW;7tch5TQcd%fpmxXO@!c@@SFOnYh5NKEw$a1)qkt;$6vP4=(0O7RBJ4&Vk!}pun%7(Vs6po2olec@ScN{uFxYx7jha(sy<^eHQaPOk$3=u_6mapIg`<(BH{fpAu}XNd6cC0(iLFhQdR`4ieVw-?@Kqs?EE2~CuY=XYKrLOIeqy0QjH)}F)`p11XlX_v^|a73*R4{Av#vxST?#jfv>)_o)_SsAY@5v%W1i_Oi9J-vKcAeg_HZ*2sfvALbqSd;MN;*im#F<kux?Wpra;Y1ZL0RlT+nxIt~&R!#z%tK^~}nU#I;dnFMz*V~s?QSDj4{sQ>Z<c)J!E9OU89iBqYs)Qq(;JVFkuEoZ*~v2Ml3eGJLNhA|6weP1&?k}4-n@)KO`+)n8ogXXBk&2Y27cvjXtY&`pg**P3aGn-LiFdZ7KdbGRGlb~XDSkN}G0{w8k`9vlls*M<`=%y>W(Rb{<#dh@*NYuP{@zc(6yPr)s3?&*K(wlthY)OhWlqlAM)%Pj1De`p)oUOn#+6<Qv$W|Wb2)Z$uJiF9<D1l5(gp~NjkC}Odyten4$fzkg$Ci+vn^^?kKdHja)1-JcKxy{GIkL5^8M1_PtL7{4-I>PFATUsGBh!DW?hvd=Y`#2ZZ8&F;by?ARmS8fMgAGDyJHSmB*GDyt&zVj|eOCF++jsC|L!)YCYFr>UJ7+3!Ny@A<f+2W9fp%?mpn7I^I#SM9rn#MjZTube@__(5m6}}YGout;&Pm7N%eM_(m`5z4hI9aO9Pk12U@|sL%rBw8Nm0l0zWL-){Mpc6dFrET8H1X|_N29nr=DS~(mytzAF?^;Ll5(JgSEuSXeY)qk<fEqr(w_+I0CFy@qbA*U`OkD0zg0sqmWk56xtP{r0bIw2|3D#<aA%MM^7vE5K@Pq_uGz7sUPmy=awV}G@_XfLO5hwSvxhqH7QIr+!0L^7Qsx7bH)`=d)w_3r_2aZv&A40jCXVzNu!s0;?H{^nW!FR!Vx*?e9zoSQWY@pw`Js?wqpN;nWjfzECEt6aH7d$BT7`#bin=!Xt0OA-s8bp_Za`i>k$U@J$#f7Z|!n|I%O;IJ$^Q(fME>M@O|MrYOT;ibbM|{=Yg<Ay9n2n8ArUFAVJZGsuEwN9jY!x<`5gUh`jA*OmZQSQIMd|x@VRz3^y5Gck|$%P0g#a91WvI7Ard9nd0TtG&lZQ^Phkc^otJU6H19<-HZRDw>7v}ohyKA1^^5M_7B1+l_uUMObx03RnA_+ush4{6q<a5*=m(XQjciRSPWQw6&*xrmiNd?$A#Z&`)3?_n?srt6~YRaxU5$AKdgA%(FDk1e6O4%C^(^xzg9t9<kCLHPWW~2U*as<v~;jF7f(K@57EW2&D-MeV5anGB{BDQO!F3y;B+NJ3quIqDUr#A71H5V&iqORp*hGx`0!1(+6;pK<^<ixquhqqu#@1t5Mk!k0g+Y7QLSsqX=uU9QqdviSaF9$I-86`m!zx5>r-$pV-Pwa<=dDRxud2qdeoFtaVm%e##}4x%5SpWIT4Xoo0ARu6joU|c5@zQ<LdEWMVm2%^*OR9A`*g3K@B?#B6wMR8!U}~M&J&utMQpnqw>w&@S2zrcMw81aj6eQRo(_j8QmRvVa_uEf)^jgAyL|ad!HY()jP4ZN6T`e+I}S$#La6!szAR5+2mKWi+l8?xkh7ois%@j`Sjy};KvVz*PII93W7)^5xf{)3^=W8$Y)Y;I_rSyak249U-4t&aT5r@NZXj;w(mXd^^LBzj>@LKT(87*UE<ysCAN)V^#!st?0NmlVSjBfBH3EgA52@Umuyy0Z_MBd`p_tT)lMd~KApVnL_$SrbPz#9&Qz?N(@axx0~PvXr;UyEb}@Kp9b(A3I2o7hGgJqACP6G@CNuP$DGLy&Vcj)cYP}z0dsXUYzu9_wQXthgXPa5)EssI5--bD{#$RyND(mI(h=lTtMapxr+c^6X#Tm5PTxGZ&E76H-R5b$Qg@|5NgQ7n!K7+*Iw39>nw;+1X@}m5WJ0r09*DH5x5@;<m7jwR)hcs%D2Df*zv=Hzy^V~}>ES+lJDHXT&d7|o*mgWRHs?CzcH*KR3HejYd8ZU#|k=_P_xl^Kow@@XU-XptZtb`|zKt|mtLV|2~7y~Dl%1oV!dmX9Fl!$IU1$SgY1l;4Ytg!1+$rLSxbnfBj<ksA!e;9`%TF?;K((oxq!@gDjJyySJCAu=%m&%j&KFUddg+uuJ4WRoGEi36xOw!eHZ|1BBtY97bm27G^ZhZ5-Nf5@iBtP$yMM@0$>0flP$C2!OSB~-N+m<}d%ty0>ON%BZNQq(g2&-HwlmQ%X!xYhqK>jsP?s~cZvL6Xn{`A{s^kYc6uU$|<6*gdB8^|aKLD*=V(?xIvB+z}G&w<1tl%Kg??7vTc29qS3fdUrH;~dw!B4SP-%6aj|vqimhwT5`(?!vn8tKvm)tGf#STy=$Hd1tBiJURPZ=(#LFQp|6p&HSY*Hc{C$b*j2y?LkRmcDW;C?S{1jBMtz+rRC@@<S6z9F%PGmlOxV3_xc5LA?(7$TV<LDtsZ&c8;d8|BT{I~MkzED0=f1l*P)3#hbn`-hggYeW*+3|(QRvCH0`9?VArT6GYb=KQ+nvk(30(%6Eiuc>PNg1)EEFZH3hkTRgsechQo*QzUHb)-ONpEf6EGA$lGmVQW$+LlhZpEza<VJCQG-O5T|2yzLyVwGPdc<FB8Pl<uZL{u+TKu=J9SGBZWcZ9F5eP$fN*8{qJ9ZuaSi8TkEu^*nl&jhzL^;^sWU%V?}HcAn3}dv{(EP#A(ZCpvH1D$3EYBO<n;lrxnT>=)rnV191d=w7R1%nKew|fXCh12*sx)O`hItz!)r2yrImbny*Q>#_<2{EEtu3V&EwPe%cD9iN&_7{-!Ev5U-gScVxz$hWZr40z8vW7nERUqt+!!qfC>OM>WW(zw7H#$d}8GucsqEjb{uIME5jc;F*3GdR-XHv_bK<sB;wHnT_W7Gj(zK?n%PSLS8VzI72l)@Vq4?jMnr!33U`fH`)wm)y^>dpHdaqT&f8y7=_=i9IgI8B~wt07}mg4zd13OqIG{(Zq?ktBizkNfJ*8*mzcQnWMo4~OoN6Nlm-n;Lre<znn?lcv3b7q=i(5WyV^5mH@~2m3bMaJ#QG`)C_p#T9P|t8L67J|4R7eJ&I-esrWClqc(itd-2wo`VLQr>&`JUv=hth+gTtYoYttwVr;u|a6!5bPu+pAa@1tEUqtJX(U<SBnCz}!4No3bbKf&(#h3qM9(f&5)?wt(Dl!hmjUCPUXg5@f_$6o%E-7d^CWXVFs3!yNv^K(k|i**`f57bBsLc7yl(SK+dEi`&`($+7!?3XlNZ;6kxh?}Wnf4GBCzQ;AQ#tpQ^iDGC0?Y&XGluVIXM8fqi8{fydQ&8p@dfECR>QOrSth`jk3P8i&+Dg|LI1Y=e={nbZ)&(XtP@u2)#K|CeNeK?VZ&4*1N8e*c_-nA8iC{4R_HF^96Q_s@#thhI4oiB{y#E?dbMX%p-C(#MYrC5^DBte_fTk{#xZB?l=x^dqy%l<@ST|Jza^a1#J~aSWiHZJAW~|lj<3EMPh;?5k-_(<i%D4+G{3J>J5Z7VSM<h9SKocaE%>(~li&l_t%(iy+&j1VuTL1<kxo+cH1u?qX6+-pC!nE`<vBWCd(oZ3~tiqBk&tY_lsEJwfLPP7inS2UJ=N;(anIjqaKWsDKl5_VE6WwZ+M&hf4XHj$U(T0-OpF_yq*+^uCk1B`mp|j*6xbWXz==bLP&+?$Vv$?q8H9??<x{7w-8zvkBrBN;uyFkpuPMn|1C1sk7)}(rF^{L|0J;l2ie`g#yD{U5Mb`3ruq93-HSC5U6Ut8%y^>9^dH<O4({lwHv^ra$-OF1@Kz8C@4jc$eDA%x|~7*KrywXR@kcY;XIGeb8b-JJt)k5rsW1MT2d@rkJsST81Uh>JnZ{@|Ge>cP3t3Gj5=#Gr5XG9f}kPggl;QDd_W%?mxG;$rb%TX!C55?JRDC@JF*DNLbNWD}E1e2L}Q!wy==3*`;Vl3;(urkP(@1~DA#C^5;iNvVOdHy?fTMZHy%ECft|4_(PfPU)ErQrNHjwk43jdEMqzO`FK0u5#p<;rJk)TXeX9!{jubJeZzq7nG5316i759qG3GPBv9H+?u!<UPVP(DTz~uMvB2P(_yfyK?V#z`!pQU*kx*ek&c-48~MKsq;o$-8+gS7QqW_gv37CspAaLXoz-idc*=R(@3rtMO$&&Uf;caWWt2)};COq)h)KsoTkAmAiOj<MN|UqLvvZL!c<7nju0L8{ljw^Jkjb#4(AH*b?d0JU=ztK8T9K_%mo^=)s3=ZBy%GM=5AJ7a^_`>4eE#onKVgC<U_=d9Igc0`Nw4F@bP{E_TR6EO<ed$n@fYWzpL{$;R6u!Z2i#mDtf!6008PQEZ}K#_+`D{fi~04NEujRP#L;=W0ysvomUD(%>w*Lle=}Oe=w!Iob@0|yzqBMwRBLyHhYk-Pzf|^7G{x2Bpbt}jLOg4h=n&gfTm|H66sq$!!X6FN;aoN9cQ@HsqH5W<9zn6d<^OaXx$Vpi>HB;3L%eU(jI`0+>Yq;S|Gbq#VdEAGu>C!_inZVd?U3b*&<?YS;|&$hkMHv{X>YcZ?S{)9O&Q)NP&hB?;CduDfyd9-{3d+}Fw(Z(>{{k*1HNIkrE}ZBvq`<#kvSY>eDs-e&f!)VX-Iu&*We|49yY7Vxm&xeAMws=ZQd1*Al@ZQ?yRnsDC2Lsu-P%%TJI(7n(&Cr<RTNn7unTNjJXD>3viL(*xQL7s?_!XM%jfJfMi)+JL&0cH+j1A+$wg>N9=X=^1fOw3ZEmbMEU1&?CN>5i>g+#maeyx#hYH1HKxM$ps|*sURpM(qF6PjYN$UHUSLLCrS6OwQMVo>iNn^vT6d`g3Qyxw>66&f;H0kPh>ArP)bW)Le+lYEFj$R<zH5wl@ooH7>E4wqB@W}aroOD`R&5>tf||!?l$xM52U`5f{p&gy=!keE+P{y+Pq)v*2>nvSC%IW?-&cPAa@+l2Dlh~$ZWt;fAN?pQrON)fYR812!A+1`U}wf}G|gdYsA{0Md^ORHC*TG%tli;d(S&CV9wOySi)t5-@7F1-bCoY3IaBSOsZ9OkJdQG+rW<hsgpza|tWNn0n6~v}b<n;j$&E31F%Y3J<(}DjiRNb1^2Z+w^ccvSl4x%%qIVDQq%>${u*bS2P0#AaOWpL%o-GFtzGI*oDh$3x6Q209K(wh(EvZ!R`jCGjN1+))c<hY2fs@JG6^k=Ie1W0H1<qM=*xr`fkkT)wZGR{;Q^@L^V$k1=uPolW1O?-Yj2xkF<O?7%C}~%CR^`~McA=@^NVOQ;m1iNf$tYFN%ga4VA7a^X1hF*+$nKu6hF!+D4}$CXB}0)AdqzRMZj@tk<+Rg3RY^ZuzWZ)d;y*AgTTdh{E+8QEO`5Bh?~<+3hEDG&mneaelzx~xb_QQbP^D!{rn!pUS+C9sMtLLjeBR&?omII!iH1wG3FncLbNy$eCeRyspKC<8GB_1j+IwMD&Jw)N=V6;`qR%azw%HkGm#~%dQ1GJPyHHOkj5>Q@>~%<iJ^$~$0ldk<N^x(C+CD68flrt!J}2v9m&17~dlm5F7@l-Fk=hT<weDsE4vEOOcQm+TU<|!aC7@XdgH`AlRZN=2uab`Kn+blkX3@h9lSJ1Yd|s&Yog4@Y18WKk+O)8LQ_e*wkRa7CSgf3)dC7kiunKu09E-@KDw@0H=BsuzNel`dG3Ymsngeg496-?W=Ju~(g#miU87ve)Iv6*CLA(nG5D@MJ)A)qs0ZOPVmS<C+V?fPA%Os&u?Xf%nuHh1?V#w1(kiURXL`>qY>L5`LCNnG3;6-R<4`)<<2FxJ>nuF}RV)<*v#iFJ2Q&S$FSWCAT99Mc%sFiOqP55=;0W8k@5$bs1x{S85ax%;#64ybOW(Cc&&Kff^-pIQ?{ZAGq8RPAFJB5Y)uQ^stT^ly+Diq~tcuscoc64o^sh6duLnC-zLzJF4%ngXw!QC^Bv49r&@_S>s9)<!G^2_}oC!~#q9&`bCZgcFn=)R>3S+{NtewY3e2?LNyt7H3}3`AKCF2Nk}OKFG#`L4IWrvXDj<bZUS$5)+-U-SR~",563246),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",14554},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("traffic",function()
place({x=R.origin-640+4.6,y=0,z=1300,yaw=math.pi})frames(120)
local near=0 for _,a in ipairs(flow.cars)do if a.obj then near+=1 end end
report("traffic cars around",near,string.format("avg %.1f ms worst %.0f ms",total/count*1000,worst*1000))
end)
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
guard("arms",function()
VIEW=Vector2.new(844,390)local S=AR.state
local base=Vector3.new(R.origin-640+22,3.2,1460)local ch=onFoot(base)local hrp=ch.HumanoidRootPart
AR.setMode("touch")live_(.3)
local rs=RaycastParams.new()rs.FilterDescendantsInstances={ch}
local bad={}
for _,k in ipairs(module("Arms").ORDER)do
local w=H.WEAPONS[k]local t=hold_(k)
if not t then bad[#bad+1]=k.." no tool"continue end
player:SetAttribute("Wanted",0)ch.Humanoid.Health=100 local far=w.melee and 5 or 20 local d=dummy(base+Vector3.new(0,0,far),true)d.Humanoid.MaxHealth=1e5 d.Humanoid.Health=1e5
t:SetAttribute("Temp",0)t:SetAttribute("LockUntil",nil)t:SetAttribute("LoadingUntil",nil)
if not w.melee then local r=H.profile[me].ammo[k]if r then r.clip=w.mag r.stock=w.reserve t:SetAttribute("Rounds",w.mag)t:SetAttribute("Stock",w.reserve)end end
AR.lookUp()look(d.HumanoidRootPart.Position)street.shotAt=0 S.shown=nil
local n0=armsRemote.sent.fire or 0 local clip0=t:GetAttribute("Rounds")or 0 local hp0=d.Humanoid.Health local peak=0
local r=AR.rect.fire local o=finger(r.x,r.y)local t0=os.clock()while os.clock()-t0<1 do frames(1,1/60)peak=math.max(peak,S.pr)task.wait()end up(o)
local sent=(armsRemote.sent.fire or 0)-n0 local used=w.melee and sent or clip0-(t:GetAttribute("Rounds")or 0)live_(.35)local dealt=hp0-d.Humanoid.Health local settled=S.pr
local expect=math.min(w.mag or 99,math.floor(1/(w.rate*((w.auto or w.shells)and 1 or 1.2)+((w.auto or w.shells)and 0 or .05)))+1)
local re="-"
if not w.melee and k~="taser"then
if(t:GetAttribute("Rounds")or 0)>=t:GetAttribute("Mag")then t:SetAttribute("Rounds",0)H.profile[me].ammo[k].clip=0 end
street.reloadAt=0 AR.reload()task.wait(.05)local began=t:GetAttribute("LoadingUntil")~=nil frames(1)local ringOn=S.loadPart~=nil
if w.reload<2 then live_(w.reload+.25)re=(began and "starts"or "NO")..(ringOn and " ring"or " NORING").." → "..tostring(t:GetAttribute("Rounds")).."/"..w.mag else t.Parent=bp task.wait(.05)re=(began and "starts"or "NO").." cancelled by switch: "..tostring(t:GetAttribute("LoadingUntil")==nil)t.Parent=ch frames(2)end
end
street.aiming=true live_(.45)local fov=camera.FieldOfView local ads=S.ads street.aiming=false live_(.1)
report(string.format("%-9s sent %d used %d (about %d) damage %.0f kick %.1f° → %.2f° | reload %s | aim %.2f fov %.0f",k,sent,used,expect,dealt,math.deg(peak),math.deg(settled),re,ads,fov))
if used<1 or used>expect+2 then bad[#bad+1]=k.." rate"end if not w.taser and not w.arc and dealt<=0 then bad[#bad+1]=k.." no damage"end
d:Destroy()t.Parent=bp frames(1)
end
report("weapons with a problem",#bad,table.concat(bad,", "))
player:SetAttribute("Wanted",0)
hold_("rifle")live_(.2)local yaw0=street.yaw
local f=AR.rect.fire local a=finger(f.x,f.y)local b=finger(520,150)slide(b,560,150)slide(b,600,160)local y1=street.yaw slide(a,f.x+5,f.y)slide(a,f.x+45,f.y)local y2=street.yaw
report(string.format("two fingers: look finger turns %.1f°, the finger on FIRE turns %.1f°, firing %s",math.deg((y1-yaw0+math.pi)%(2*math.pi)-math.pi),math.deg((y2-y1+math.pi)%(2*math.pi)-math.pi),tostring(street.firing)))
up(b)report("look finger up: still firing",street.firing)up(a,true)frames(1)report("fire finger lost without an event: firing",street.firing)
a=finger(f.x,f.y)Input.WindowFocusReleased:Fire()report("application left: firing",street.firing,"touches",next(AR.touches)==nil and 0 or "LEFT")
a=finger(f.x,f.y)street.menu=true frames(2)report("menu open: firing",street.firing or street.scripted)street.menu=false up(a)frames(2)
a=finger(f.x,f.y)player:SetAttribute("OnFoot",false)frames(2)report("into the car: firing",street.firing,"touches",next(AR.touches)==nil and 0 or "LEFT","camera scripted",street.scripted)player:SetAttribute("OnFoot",true)frames(4)hold_("rifle")live_(.2)
local r=AR.rect.aim a=finger(r.x,r.y)up(a)local on=street.aiming a=finger(r.x,r.y)up(a)report("aim button toggles",on,"→",street.aiming)
r=AR.rect.crouch a=finger(r.x,r.y)up(a)live_(.5)report("crouch",S.crouch,"attribute",player:GetAttribute("Crouch"),"speed",ch.Humanoid.WalkSpeed,"hip",string.format("%.2f of %.2f",ch.Humanoid.HipHeight,S.hip))a=finger(r.x,r.y)up(a)live_(.3)
r=AR.rect.card local t=AR.held()t:SetAttribute("Rounds",3)H.profile[me].ammo.rifle.clip=3 street.reloadAt=0 a=finger(r.x,r.y)up(a)task.wait(.05)report("tap on the card reloads",t:GetAttribute("LoadingUntil")~=nil)
a=finger(r.x,r.y)live_(.4)report("card held: strip",AR.strip~=nil,"tiles",AR.strip and#AR.strip.tiles,"fits",AR.strip and string.format("%.0f %.0f of %d %d",AR.strip.tiles[#AR.strip.tiles].x+AR.strip.tiles[#AR.strip.tiles].w,AR.strip.tiles[#AR.strip.tiles].y+AR.strip.tiles[#AR.strip.tiles].h,AR.w,AR.h))up(a)AR.closeStrip()
a=finger(100,300)slide(a,102,225)report("stick pushed far: touch role",AR.touches[a]and AR.touches[a].kind)up(a)
t:SetAttribute("LoadingUntil",nil)
local function assist(wall,mode)AR.setMode(mode or "touch")local d=dummy(base+Vector3.new(0,0,45),true)local w if wall then w=Instance.new("Part")w.Anchored=true w.Size=Vector3.new(20,14,1)w.Position=base+Vector3.new(0,4,25)w.Parent=workspace end
look(d.HumanoidRootPart.Position+Vector3.new(0,.7,0))street.yaw+=math.rad(2.6)AR.lookUp()street.aiming=true frames(1)local slow=AR.slow local y=street.yaw local n=0 for q=1,60 do frames(1,1/60)if q%6==0 then AR.lookUp()end end
local g=math.deg(street.yaw-y)street.aiming=false d:Destroy()if w then w:Destroy()end AR.setMode("touch")return string.format("slow %.2f, pulled %.2f° in 1 s",slow or 1,g)end
report("aim assist, touch:",assist())report("behind a wall:",assist(true))report("mouse:",assist(false,"mouse"))AR.set.assist=0 report("switched off:",assist())AR.set.assist=1
look(base+Vector3.new(0,2,60))for _,q in ipairs({{"front",0,30},{"right",-30,0},{"behind",0,-30},{"left",30,0}})do local h0=ch.Humanoid.Health R.damagePlayer(player,ch.Humanoid,1,base+Vector3.new(q[2],1,q[3]))frames(2)report("hit from",q[1],"arc",string.format("%.0f°",(AR.arc.f.Rotation+180)%360-180),"health",h0,"→",ch.Humanoid.Health)task.wait(1.6)end ch.Humanoid.Health=100
local d=dummy(base+Vector3.new(0,0,30),true)d.Humanoid.MaxHealth=1e5 d.Humanoid.Health=1e5 local function lost()local x=1e5-d.Humanoid.Health d.Humanoid.Health=1e5 return x end
t=hold_("rifle")live_(.3)lost()local dir=Vector3.new(0,0,1)local org=hrp.Position+Vector3.new(0,1,0)local function full()local q=H.profile[me].ammo.rifle q.clip=30 q.stock=120 t:SetAttribute("LoadingUntil",nil)t:SetAttribute("Temp",0)t:SetAttribute("LockUntil",nil)task.wait(.3)end
full()for _=1,40 do armsRemote:FireServer("fire",org,dir,true,t)end task.wait(.05)report("40 shots in one moment: rounds used",30-H.profile[me].ammo.rifle.clip)
full()lost()armsRemote:FireServer("fire",org+Vector3.new(0,0,25),dir,true,t)task.wait(.05)report("origin 25 studs away: damage",lost())
full()armsRemote:FireServer("fire",org,Vector3.new(1,0,0),true,t,d.HumanoidRootPart,Vector3.zero)task.wait(.05)report("aim 90° aside with a claimed target: damage",lost())
local wl=Instance.new("Part")wl.Anchored=true wl.Size=Vector3.new(20,14,1)wl.Position=base+Vector3.new(0,4,15)wl.Parent=workspace full()armsRemote:FireServer("fire",org,dir,true,t,d.HumanoidRootPart,Vector3.zero)task.wait(.05)report("through a wall: damage",lost())wl:Destroy()
full()armsRemote:FireServer("fire",org,Vector3.new(0/0,0,1),true,t)armsRemote:FireServer("fire",org,dir,true,bp:FindFirstChildWhichIsA("Tool"))armsRemote:FireServer("prefs",1e9)armsRemote:FireServer("prefs","x")armsRemote:FireServer("fire")task.wait(.05)report("not a number, foreign tool, rubbish: damage",lost())
H.profile[me].owned.rifle=nil full()armsRemote:FireServer("fire",org,dir,true,t)task.wait(.05)report("weapon not owned: damage",lost())H.profile[me].owned.rifle=true
full()armsRemote:FireServer("fire",org,(d.HumanoidRootPart.Position+Vector3.new(1.0,0,0)-org).Unit,true,t,d.HumanoidRootPart,Vector3.zero)task.wait(.05)report("honest shot: damage",lost())do local q=RaycastParams.new()q.FilterDescendantsInstances={ch}local to=d.HumanoidRootPart.Position-org local h=workspace:Raycast(org,to*1.2,q)report("dummy",d.HumanoidRootPart.Position-org,d.Humanoid.Health,h and h.Instance:GetFullName(),h and h.Distance)end
d:Destroy()player:SetAttribute("Wanted",0)
AR.crouch(true)local cop=dummy(base+Vector3.new(4,0,20),true)cop:SetAttribute("Aim",true)AR.lookUp()for _=1,40 do AR.gestures(1/60)end
local function deg(m,p,j)local q=m:FindFirstChild(p)q=q and q:FindFirstChild(j)return q and string.format("%.0f°",math.deg((q.Transform:ToEulerAnglesXYZ())))or "none"end
report("crouch: hip",deg(ch,"LeftUpperLeg","LeftHip"),"knee",deg(ch,"LeftLowerLeg","LeftKnee"),"officer aims, arm",deg(cop,"RightUpperArm","RightShoulder"))AR.crouch(false)for _=1,60 do AR.gestures(1/60)end report("stands again: hip",deg(ch,"LeftUpperLeg","LeftHip"))cop:Destroy()
hold_("ak")local q=H.profile[me].ammo.ak q.clip=30 AR.held():SetAttribute("LoadingUntil",nil)local function cost(n)local t=os.clock()for k=1,n do AR.tick(1/60,true)AR.gestures(1/60)if k%20==0 then task.wait()t+=0 end end return(os.clock()-t)/n*1000 end
local t0,sum,n_=0,0,0 for k=1,300 do if k%6==0 then task.wait()end t0=os.clock()AR.tick(1/60,true)AR.gestures(1/60)sum+=os.clock()-t0 n_+=1 end local calm=sum/n_*1000 street.mouseFire=true sum,n_=0,0 for k=1,300 do if k%3==0 then task.wait()end t0=os.clock()AR.tick(1/60,true)sum+=os.clock()-t0 n_+=1 end street.mouseFire=false
report(string.format("module Arms per frame: %.2f ms, while firing %.2f ms",calm,sum/n_*1000))player:SetAttribute("Wanted",0)
do local ped for _,m in ipairs(ny:GetDescendants())do if m:IsA("Humanoid")and m.Parent:FindFirstChild("HumanoidRootPart")then ped=m.Parent break end end
if ped then local at=ped.HumanoidRootPart.Position local from=at+Vector3.new(0,0,-9)S.marks=0 armsRemote.OnClientEvent:Fire("volley",me.UserId,from,{{at+Vector3.new(0,0,9),false,false}},false,"pistol")frames(2)report("a shot at a pedestrian: kill mark",S.marks>0 and S.markKind)end end
local n=0 for _,m in ipairs(ny:GetDescendants())do if m:IsA("Humanoid")then n+=1 end end report("pedestrians in the scene",n)
if player:GetAttribute("OnFoot")then player:SetAttribute("OnFoot",false)frames(4)end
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
